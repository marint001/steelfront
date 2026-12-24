'use strict';
// ================= roads: network, routing, surfaces =================
// src/data/roads.js (built by tools/build_map.py from OpenStreetMap): junction graph with simplified polylines.
const RD={n:[],e:[],adj:[],hash:new Map(),C:500,cache:new Map(),T:2000,tiles:new Map(),mat:null};
const ROADW=[11,8.5,7],ROADCOST=[1,1.08,1.2];   // width and routing cost by class: trunk, primary, secondary
const rkey=(a,b)=>(a+4000)*16384+(b+4000);
function loadRoads(){const D=window.SF_ROADS;if(!D){console.warn('Road data missing');return;}
 RD.n=D.nodes;RD.adj=D.nodes.map(()=>[]);
 D.edges.forEach((E,k)=>{const[a,b,cls,,ds]=E,p=[D.nodes[a][0],D.nodes[a][1]];let x=p[0],z=p[1];
  for(let i=0;i<ds.length;i+=2){x+=ds[i];z+=ds[i+1];p.push(x,z);}p.push(D.nodes[b][0],D.nodes[b][1]);
  const m=p.length/2,cum=new Float32Array(m);let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(let i=0;i<m;i++){const px=p[i*2],pz=p[i*2+1];if(i)cum[i]=cum[i-1]+Math.hypot(px-p[i*2-2],pz-p[i*2-1]);x0=Math.min(x0,px);x1=Math.max(x1,px);z0=Math.min(z0,pz);z1=Math.max(z1,pz);
   if(i){const qx=p[i*2-2],qz=p[i*2-1],C=RD.C,g=25,n=Math.ceil(Math.hypot(px-qx,pz-qz)/200),seen=new Set();
    for(let s=0;s<=n;s++){const sx=qx+(px-qx)*s/n,sz=qz+(pz-qz)*s/n;for(let cx=Math.floor((sx-g-100)/C);cx<=Math.floor((sx+g+100)/C);cx++)for(let cz=Math.floor((sz-g-100)/C);cz<=Math.floor((sz+g+100)/C);cz++)seen.add(rkey(cx,cz));}
    for(const c of seen){let l=RD.hash.get(c);if(!l)RD.hash.set(c,l=[]);l.push(k,i-1);}}}
  RD.e.push({a,b,cls,len:cum[m-1],p,cum,x0,x1,z0,z1});RD.adj[a].push(k);RD.adj[b].push(k);});}
// closest road point: {e,i,x,z,d,s} (s = distance along the edge from its node a)
function nearestRoad(x,z,maxR){const C=RD.C,gx=Math.floor(x/C),gz=Math.floor(z/C),n=Math.ceil(maxR/C);let b=null,bd=maxR;
 for(let r=0;r<=n;r++){if(b&&bd<(r-1)*C)break;
  for(let i=-r;i<=r;i++)for(let j=-r;j<=r;j++){if(Math.max(Math.abs(i),Math.abs(j))!==r)continue;const l=RD.hash.get(rkey(gx+i,gz+j));if(!l)continue;
   for(let q=0;q<l.length;q+=2){const E=RD.e[l[q]],o=l[q+1]*2,ax=E.p[o],az=E.p[o+1],dx=E.p[o+2]-ax,dz=E.p[o+3]-az,L=dx*dx+dz*dz,t=L?clamp(((x-ax)*dx+(z-az)*dz)/L,0,1):0,px=ax+dx*t,pz=az+dz*t,d=Math.hypot(px-x,pz-z);
    if(d<bd){bd=d;b={e:l[q],i:l[q+1],x:px,z:pz,d,s:E.cum[l[q+1]]+Math.sqrt(L)*t};}}}}
 return b;}
function onRoad(x,z,m){const l=RD.hash.get(rkey(Math.floor(x/RD.C),Math.floor(z/RD.C)));if(!l)return false;
 for(let q=0;q<l.length;q+=2){const E=RD.e[l[q]],o=l[q+1]*2,ax=E.p[o],az=E.p[o+1],dx=E.p[o+2]-ax,dz=E.p[o+3]-az,L=dx*dx+dz*dz,t=L?clamp(((x-ax)*dx+(z-az)*dz)/L,0,1):0,r=ROADW[E.cls]/2+m,ex=ax+dx*t-x,ez=az+dz*t-z;if(ex*ex+ez*ez<r*r)return true;}return false;}
// A* over the junctions, from edge A to edge B; returns [[node,edgeUsedToReachIt],...]
function roadSearch(A,B){const key=A.e*8192+B.e;const hit=RD.cache.get(key);if(hit!==undefined)return hit;
 const N=RD.n.length,g=new Float64Array(N).fill(1e18),prev=new Int32Array(N).fill(-1),pe=new Int32Array(N).fill(-1),done=new Uint8Array(N),heap=[];
 const EA=RD.e[A.e],EB=RD.e[B.e],h=n=>Math.hypot(RD.n[n][0]-B.x,RD.n[n][1]-B.z);
 const push=(n,f)=>{let i=heap.length;heap.push([f,n]);while(i){const p=(i-1)>>1;if(heap[p][0]<=heap[i][0])break;[heap[p],heap[i]]=[heap[i],heap[p]];i=p;}};
 const pop=()=>{const r=heap[0],l=heap.pop();if(heap.length){heap[0]=l;let i=0;for(;;){let c=2*i+1;if(c>=heap.length)break;if(c+1<heap.length&&heap[c+1][0]<heap[c][0])c++;if(heap[i][0]<=heap[c][0])break;[heap[i],heap[c]]=[heap[c],heap[i]];i=c;}}return r;};
 g[EA.a]=A.s;push(EA.a,A.s+h(EA.a));if(EA.len-A.s<g[EA.b]){g[EA.b]=EA.len-A.s;push(EA.b,g[EA.b]+h(EA.b));}
 let goal=-1,gc=1e18;
 while(heap.length){const[f,n]=pop();if(f>=gc)break;if(done[n])continue;done[n]=1;
  if(n===EB.a&&g[n]+B.s<gc){gc=g[n]+B.s;goal=n;}if(n===EB.b&&g[n]+EB.len-B.s<gc){gc=g[n]+EB.len-B.s;goal=n;}
  for(const k of RD.adj[n]){const E=RD.e[k],m=E.a===n?E.b:E.a,c=g[n]+E.len*ROADCOST[E.cls];if(c<g[m]){g[m]=c;prev[m]=n;pe[m]=k;push(m,c+h(m));}}}
 let out=null;if(goal>=0){out=[];for(let n=goal;n>=0;n=prev[n])out.push([n,pe[n]]);out.reverse();}
 if(RD.cache.size>4000)RD.cache.clear();RD.cache.set(key,out);return out;}
function edgeSlice(E,s0,s1,out){const m=E.cum.length;if(s1>=s0){for(let i=0;i<m;i++)if(E.cum[i]>s0+1&&E.cum[i]<s1-1)out.push(E.p[i*2],E.p[i*2+1]);}
 else for(let i=m-1;i>=0;i--)if(E.cum[i]<s0-1&&E.cum[i]>s1+1)out.push(E.p[i*2],E.p[i*2+1]);}
// flat [x,z,x,z,...] along the roads, or null when driving straight is better
function roadRoute(x0,z0,x1,z1){const D=Math.hypot(x1-x0,z1-z0);if(D<900||!RD.e.length)return null;
 const lim=Math.min(12000,D*.6),A=nearestRoad(x0,z0,lim),B=A&&nearestRoad(x1,z1,lim);if(!B||A.d+B.d>D*.8)return null;
 const out=[A.x,A.z],EA=RD.e[A.e],EB=RD.e[B.e];
 if(A.e===B.e)edgeSlice(EA,A.s,B.s,out);
 else{const P=roadSearch(A,B);if(!P)return null;
  edgeSlice(EA,A.s,P[0][0]===EA.a?0:EA.len,out);out.push(...RD.n[P[0][0]]);
  for(let i=1;i<P.length;i++){const E=RD.e[P[i][1]],fw=E.a===P[i-1][0];edgeSlice(E,fw?0:E.len,fw?E.len:0,out);out.push(...RD.n[P[i][0]]);}
  const last=P[P.length-1][0];edgeSlice(EB,last===EB.a?0:EB.len,B.s,out);}
 out.push(B.x,B.z);let L=A.d+B.d;for(let i=2;i<out.length;i+=2)L+=Math.hypot(out[i]-out[i-2],out[i+1]-out[i-1]);
 return L>D*4+5000?null:out;}

// ---- surfaces, built in 2 km tiles around the camera ----
// height of the finest terrain mesh (not getH), so the road lies exactly on what is drawn
function meshH(x,z){const st=TER.R/2**TER.maxK/TER.N,o=-TER.R/2,fx=(x-o)/st,fz=(z-o)/st,ix=Math.floor(fx),iz=Math.floor(fz),tx=fx-ix,tz=fz-iz,X=o+ix*st,Z=o+iz*st,h1=getH(X+st,Z),h2=getH(X,Z+st);
 if(tx+tz<=1){const h0=getH(X,Z);return h0+(h1-h0)*tx+(h2-h0)*tz;}const h3=getH(X+st,Z+st);return h3+(h2-h3)*(1-tx)+(h1-h3)*(1-tz);}
function initRoads(){const c=document.createElement('canvas');c.width=64;c.height=128;const g=c.getContext('2d');g.fillStyle='#3d3d3c';g.fillRect(0,0,64,128);
 for(let i=0;i<500;i++){g.fillStyle=`rgba(${Math.random()<.5?'30,30,30':'110,108,100'},.25)`;g.fillRect(Math.random()*64,Math.random()*128,2,2);}
 g.fillStyle='#7a6f58';g.fillRect(0,0,5,128);g.fillRect(59,0,5,128);g.fillStyle='#8f8f88';g.fillRect(8,0,1,128);g.fillRect(55,0,1,128);g.fillStyle='#b5ad80';g.fillRect(31,0,2,60);
 const t=new THREE.CanvasTexture(c);t.wrapT=THREE.RepeatWrapping;t.anisotropy=renderer.capabilities.getMaxAnisotropy();
 RD.mat=new THREE.MeshLambertMaterial({map:t});
 // logarithmic depth ignores polygonOffset, so pull the road towards the camera in the shader instead
 RD.mat.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <logdepthbuf_fragment>',THREE.ShaderChunk.logdepthbuf_fragment.replace('log2( vFragDepth )','log2( vFragDepth * ( 1.0 - min( .04, .004 + vFragDepth * .00002 ) ) )'));};}
function buildRoadTile(tx,tz){const T=RD.T,x0=tx*T,z0=tz*T,pos=[],uv=[],idx=[],seen=new Set();let base=0;
 for(let cx=Math.floor(x0/RD.C);cx<(x0+T)/RD.C;cx++)for(let cz=Math.floor(z0/RD.C);cz<(z0+T)/RD.C;cz++){const l=RD.hash.get(rkey(cx,cz));if(!l)continue;
  for(let q=0;q<l.length;q+=2){const id=l[q]*4096+l[q+1];if(seen.has(id))continue;seen.add(id);
   const E=RD.e[l[q]],i=l[q+1],p=E.p,m=p.length/2,ax=p[i*2],az=p[i*2+1],bx_=p[i*2+2],bz=p[i*2+3],L=Math.hypot(bx_-ax,bz-az);if(L<.5)continue;
   const dx=(bx_-ax)/L,dz=(bz-az)/L,w=ROADW[E.cls]/2,n=Math.ceil(L/14);
   const mit=(j)=>{if(j<=0||j>=m-1)return[dz,-dx];let ux=p[j*2]-p[j*2-2],uz=p[j*2+1]-p[j*2-1],vx=p[j*2+2]-p[j*2],vz=p[j*2+3]-p[j*2+1];const a=Math.hypot(ux,uz)||1,b=Math.hypot(vx,vz)||1;ux=ux/a+vx/b;uz=uz/a+vz/b;const c=Math.hypot(ux,uz);if(c<.3)return[dz,-dx];const nx=uz/c,nz=-ux/c,k=Math.min(2,1/Math.max(.4,nx*dz-nz*dx));return[nx*k,nz*k];};
   const na=mit(i),nb=mit(i+1);let run=false;
   for(let s=0;s<n;s++){const mx=ax+dx*L*(s+.5)/n,mz_=az+dz*L*(s+.5)/n;if(mx<x0||mx>=x0+T||mz_<z0||mz_>=z0+T){run=false;continue;}
    for(let k=run?1:0;k<2;k++){const t=(s+k)/n,px=ax+dx*L*t,pz=az+dz*L*t,N=s+k===0?na:s+k===n?nb:[dz,-dx],v=(E.cum[i]+L*t)/18;
     for(const sd of[1,-1]){const X=px+N[0]*w*sd,Z=pz+N[1]*w*sd;pos.push(X-x0,Math.max(meshH(X,Z),.5)+.12,Z-z0);uv.push(sd>0?0:1,v);}base+=2;}
    idx.push(base-4,base-3,base-2,base-2,base-3,base-1);run=true;}}}
 if(!idx.length)return null;
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
 const nor=new Float32Array(pos.length);for(let i=1;i<nor.length;i+=3)nor[i]=1;g.setAttribute('normal',new THREE.BufferAttribute(nor,3));g.setIndex(idx);g.computeBoundingSphere();
 const m=new THREE.Mesh(g,RD.mat);m.position.set(x0,0,z0);m.receiveShadow=true;scene.add(m);return m;}
function updRoads(cx,cy,cz){const T=RD.T,alt=cy-Math.max(0,hRaw(cx,cz)),R=clamp(4500+alt*2.5,4500,15000),n=Math.ceil(R/T),tx=Math.floor(cx/T),tz=Math.floor(cz/T),now=performance.now();let want=null,wd=1e9;
 for(const t of RD.tiles.values())if(t.m)t.m.visible=false;
 for(let i=-n;i<=n;i++)for(let j=-n;j<=n;j++){const ix=tx+i,iz=tz+j,d=Math.hypot(Math.max(ix*T-cx,0,cx-ix*T-T),Math.max(iz*T-cz,0,cz-iz*T-T));if(d>R)continue;const t=RD.tiles.get(rkey(ix,iz));if(!t){if(d<wd){wd=d;want=[ix,iz];}continue;}t.u=now;if(t.m)t.m.visible=true;}
 if(want)RD.tiles.set(rkey(want[0],want[1]),{m:buildRoadTile(want[0],want[1]),u:now});
 if(RD.tiles.size>420){const a=[...RD.tiles.entries()].sort((p,q)=>p[1].u-q[1].u);for(let i=0;i<120;i++){const t=a[i][1];if(t.m){scene.remove(t.m);t.m.geometry.dispose();}RD.tiles.delete(a[i][0]);}}}
// roads on the 2D maps; X,Y map world metres to pixels
function drawRoads(g,X,Y,x0,x1,z0,z1,maxCls,k){for(let c=maxCls;c>=0;c--){g.beginPath();for(const E of RD.e){if(E.cls!==c||E.x1<x0||E.x0>x1||E.z1<z0||E.z0>z1)continue;const p=E.p;g.moveTo(X(p[0]),Y(p[1]));for(let i=2;i<p.length;i+=2)g.lineTo(X(p[i]),Y(p[i+1]));}
  g.strokeStyle=c===0?'rgba(255,226,160,.85)':c===1?'rgba(240,236,220,.6)':'rgba(230,230,220,.38)';g.lineWidth=(c===0?1.6:c===1?1.1:.8)*k;g.stroke();}}
