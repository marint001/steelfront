'use strict';
// ================= terrain: streamed quadtree LOD =================
// The map is a quadtree: root = whole map, leaves ~530 m with 32x32 cells (~16 m). Each frame the tree is
// walked from the camera; a node splits when the camera is close and all four children are built, so there
// are never holes. Skirts hide cracks between neighbours of different levels. Nodes are built a few per
// frame within a time budget and evicted when unused.
const TER={R:0,maxK:0,N:32,split:2.3,nodes:new Map(),queue:new Map(),shown:[],frame:0,mat:null,group:new THREE.Group(),budget:5};
let water=null;
const nkey=(k,i,j)=>(k*2048+i)*2048+j;
function nodeInMap(k,i,j){const s=TER.R/2**k,x0=-TER.R/2+i*s,z0=-TER.R/2+j*s;return!(x0>HX||z0>HZ||x0+s<-HX||z0+s<-HZ);}
function initTerrain(){
 TER.R=Math.max(2*HX,2*HZ);TER.maxK=Math.max(1,Math.round(Math.log2(TER.R/520)));
 TER.mat=new THREE.MeshLambertMaterial({vertexColors:true});
 scene.add(TER.group);
 const wg=new THREE.PlaneGeometry(1,1);wg.rotateX(-PI/2);
 water=new THREE.Mesh(wg,new THREE.MeshPhongMaterial({color:0x1f5f8b,transparent:true,opacity:.86,shininess:90,specular:0x88aacc}));
 water.frustumCulled=false;water.renderOrder=1;water.receiveShadow=true;scene.add(water);
 for(let k=0;k<=3;k++){const n=2**k;for(let i=0;i<n;i++)for(let j=0;j<n;j++)if(nodeInMap(k,i,j))buildNode(k,i,j);}
}
const _tc=new THREE.Color();
function buildNode(k,i,j){
 const N=TER.N,s=TER.R/2**k,st=s/N,x0=-TER.R/2+i*s,z0=-TER.R/2+j*s,M=N+3,N1=N+1;
 const hs=new Float32Array(M*M);
 for(let b=0;b<M;b++){const z=z0+(b-1)*st;for(let a=0;a<M;a++)hs[b*M+a]=getH(x0+(a-1)*st,z);}
 const nv=N1*N1,ne=4*N,tot=nv+ne;
 const pos=new Float32Array(tot*3),nor=new Float32Array(tot*3),col=new Uint8Array(tot*3);
 let hmin=1e9,hmax=-1e9;
 for(let b=0;b<=N;b++)for(let a=0;a<=N;a++){const v=(b*N1+a)*3,c=(b+1)*M+a+1,h=hs[c];
  const dx=hs[c-1]-hs[c+1],dz=hs[c-M]-hs[c+M],nl=Math.hypot(dx,2*st,dz);
  pos[v]=a*st;pos[v+1]=h;pos[v+2]=b*st;nor[v]=dx/nl;nor[v+1]=2*st/nl;nor[v+2]=dz/nl;
  colorAt(x0+a*st,z0+b*st,h,Math.hypot(dx,dz)/(2*st),st,_tc);col[v]=_tc.r*255;col[v+1]=_tc.g*255;col[v+2]=_tc.b*255;
  if(h<hmin)hmin=h;if(h>hmax)hmax=h;}
 // skirt ring under the perimeter
 const per=[];for(let a=0;a<N;a++)per.push(a);for(let b=0;b<N;b++)per.push(b*N1+N);for(let a=N;a>0;a--)per.push(N*N1+a);for(let b=N;b>0;b--)per.push(b*N1);
 const sk=4+st*.9;
 for(let p=0;p<ne;p++){const v=per[p]*3,w=(nv+p)*3;pos[w]=pos[v];pos[w+1]=pos[v+1]-sk;pos[w+2]=pos[v+2];nor[w]=nor[v];nor[w+1]=nor[v+1];nor[w+2]=nor[v+2];col[w]=col[v];col[w+1]=col[v+1];col[w+2]=col[v+2];}
 const idx=new Uint16Array(N*N*6+ne*12);let q=0;
 for(let b=0;b<N;b++)for(let a=0;a<N;a++){const i0=b*N1+a,i1=i0+1,i2=i0+N1,i3=i2+1;idx[q++]=i0;idx[q++]=i2;idx[q++]=i1;idx[q++]=i1;idx[q++]=i2;idx[q++]=i3;}
 for(let p=0;p<ne;p++){const v0=per[p],v1=per[(p+1)%ne],s0=nv+p,s1=nv+(p+1)%ne;
  idx[q++]=v0;idx[q++]=s0;idx[q++]=v1;idx[q++]=v1;idx[q++]=s0;idx[q++]=s1;idx[q++]=v0;idx[q++]=v1;idx[q++]=s0;idx[q++]=v1;idx[q++]=s1;idx[q++]=s0;}
 const g=new THREE.BufferGeometry();
 g.setAttribute('position',new THREE.BufferAttribute(pos,3));g.setAttribute('normal',new THREE.BufferAttribute(nor,3));g.setAttribute('color',new THREE.BufferAttribute(col,3,true));
 g.setIndex(new THREE.BufferAttribute(idx,1));
 g.boundingSphere=new THREE.Sphere(new V3(s/2,(hmin+hmax)/2,s/2),Math.hypot(s*.71,(hmax-hmin)/2+sk));
 const m=new THREE.Mesh(g,TER.mat);m.position.set(x0,0,z0);m.matrixAutoUpdate=false;m.updateMatrix();m.receiveShadow=true;m.visible=false;TER.group.add(m);
 const n={mesh:m,k,used:TER.frame};TER.nodes.set(nkey(k,i,j),n);return n;}
function wantNode(k,i,j,d){const key=nkey(k,i,j),q=TER.queue.get(key);if(!q||q.d>d)TER.queue.set(key,{k,i,j,d});}
function updTerrain(cx,cy,cz){
 const fr=++TER.frame,alt=Math.max(0,cy-Math.max(0,hRaw(cx,cz)))*.7,R=TER.R,far=fogFar*1.02;
 for(const n of TER.shown)n.mesh.visible=false;TER.shown.length=0;TER.queue.clear();
 const visit=(k,i,j)=>{const s=R/2**k,x0=-R/2+i*s,z0=-R/2+j*s;
  const dx=Math.max(x0-cx,0,cx-x0-s),dz=Math.max(z0-cz,0,cz-z0-s),d=Math.hypot(dx,dz,alt);
  if(d>far)return;
  if(k<TER.maxK&&d<s*TER.split){let ok=true;
   for(let c=0;c<4;c++){const ci=i*2+(c&1),cj=j*2+(c>>1);if(nodeInMap(k+1,ci,cj)&&!TER.nodes.has(nkey(k+1,ci,cj))){ok=false;wantNode(k+1,ci,cj,d);}}
   if(ok){for(let c=0;c<4;c++){const ci=i*2+(c&1),cj=j*2+(c>>1);if(nodeInMap(k+1,ci,cj))visit(k+1,ci,cj);}return;}}
  const n=TER.nodes.get(nkey(k,i,j));if(!n){wantNode(k,i,j,d);return;}
  n.mesh.visible=true;n.used=fr;TER.shown.push(n);};
 visit(0,0,0);
 if(TER.queue.size){const q=[...TER.queue.values()].sort((a,b)=>a.d-b.d),t0=performance.now();
  for(const e of q){if(performance.now()-t0>TER.budget)break;buildNode(e.k,e.i,e.j);}}
 if(TER.nodes.size>1600&&fr%60===0){for(const[key,n]of TER.nodes){if(n.k>3&&fr-n.used>900){TER.group.remove(n.mesh);n.mesh.geometry.dispose();TER.nodes.delete(key);}}}
 // water sheet clipped to the map rectangle
 const F=fogFar*1.1,wx0=Math.max(cx-F,-HX),wx1=Math.min(cx+F,HX),wz0=Math.max(cz-F,-HZ),wz1=Math.min(cz+F,HZ);
 water.visible=wx1>wx0&&wz1>wz0;water.position.set((wx0+wx1)/2,0,(wz0+wz1)/2);water.scale.set(Math.max(1,wx1-wx0),1,Math.max(1,wz1-wz0));}
// build terrain around a point before showing it (spawn, teleport)
function warmTerrain(x,y,z,ms){const b=TER.budget;TER.budget=ms||60;for(let i=0;i<12;i++){updTerrain(x,y,z);if(!TER.queue.size)break;}TER.budget=b;}

// ================= decoration: trees, palms, houses streamed in 500 m tiles =================
const DECO={T:500,R:2300,tiles:new Map(),cur:'',m:{},cap:{tree:26000,palm:5000,house:7000}};
const HOUSECOL=[0xe8e0d0,0xd9c7a8,0xc9b79a,0xf0ece2,0xb9a58a,0xd6d0c4];
const ROOFCOL=[0x9c4a32,0x7d3b2a,0x5e6a74,0x8a8f93,0xa65a3c,0x6b4a3a];
function initDeco(){
 const trunk=new THREE.CylinderGeometry(.3,.45,4.5,5).translate(0,2.25,0);
 const crown=new THREE.IcosahedronGeometry(3.4,0).scale(1,.8,1).translate(0,6.6,0);
 const ptrunk=new THREE.CylinderGeometry(.18,.28,9,5).translate(0,4.5,0);
 const pcrown=new THREE.ConeGeometry(3.2,1.5,7).translate(0,9.2,0);
 const wall=new THREE.BoxGeometry(1,1,1).translate(0,.5,0);
 const roof=new THREE.ConeGeometry(.74,.45,4).rotateY(PI/4).translate(0,1.22,0);
 const mk=(geo,col,n,shadow,colored)=>{const m=new THREE.InstancedMesh(geo,colored?new THREE.MeshLambertMaterial({color:0xffffff}):mat(col),n);m.count=0;m.frustumCulled=false;m.castShadow=shadow;m.receiveShadow=true;
  if(colored){m.instanceColor=new THREE.InstancedBufferAttribute(new Float32Array(n*3),3);}scene.add(m);return m;};
 const c=DECO.cap;
 DECO.m={trunk:mk(trunk,0x5a4630,c.tree,false),crown:mk(crown,0,c.tree,true,true),ptrunk:mk(ptrunk,0x7a6a50,c.palm,false),pcrown:mk(pcrown,0x3f6a2a,c.palm,true),
  wall:mk(wall,0,c.house,true,true),roof:mk(roof,0,c.house,true,true)};}
function genTile(tx,tz){
 const T=DECO.T,x0=tx*T,z0=tz*T,r=rng32((tx*73856093)^(tz*19349663)^0x5f3759df);
 const tr=[],pa=[],ho=[];
 const cx=x0+T/2,cz=z0+T/2,hc=hRaw(cx,cz);
 if(hc<-20)return{tr,pa,ho};
 for(let k=0;k<230;k++){const x=x0+r()*T,z=z0+r()*T,h=getH(x,z);if(h<2.5)continue;
  const sl=(Math.abs(hRaw(x+20,z)-hRaw(x-20,z))+Math.abs(hRaw(x,z+20)-hRaw(x,z-20)))/40;
  const f=forestAt(x,z,h,sl);if(r()>f*.95)continue;if(inZone(x,z,22)||urbanAt(x,z)>.45||onRoad(x,z,5))continue;
  tr.push(x,h-.3,z,.75+r()*.6,r()*6.28,r());}
 const u0=urbanAt(cx,cz),ham=vnoise(cx*.0011+4.4,cz*.0011-9.1)>.7&&hc<220;
 for(let k=0;k<16;k++){const x=x0+r()*T,z=z0+r()*T,h=getH(x,z);if(h<2||h>160)continue;if(forestAt(x,z,h,0)>.3||inZone(x,z,15)||urbanAt(x,z)>.7||onRoad(x,z,3))continue;if(r()<.45)pa.push(x,h-.2,z,.8+r()*.5,r()*6.28,0);}
 const nh=Math.round(u0*95)+(ham?14:0);
 for(let k=0;k<nh;k++){const x=x0+r()*T,z=z0+r()*T,uu=urbanAt(x,z);if(r()>uu+(ham?.35:0))continue;const h=getH(x,z);if(h<1.5||inZone(x,z,14)||onRoad(x,z,9))continue;
  if(Math.abs(hRaw(x+10,z)-hRaw(x-10,z))>5)continue;
  const big=uu>.75&&r()<.3;ho.push(x,h-.4,z,7+r()*7,big?7+r()*7:3.5+r()*2.5,6+r()*6,Math.round(r()*2)*PI/2+(r()-.5)*.2,Math.floor(r()*6));}
 return{tr,pa,ho};}
function writeInst(m,i,x,y,z,sx,sy,sz,rot){const a=m.instanceMatrix.array,o=i*16,c=Math.cos(rot),s=Math.sin(rot);
 a[o]=c*sx;a[o+1]=0;a[o+2]=-s*sx;a[o+3]=0;a[o+4]=0;a[o+5]=sy;a[o+6]=0;a[o+7]=0;a[o+8]=s*sz;a[o+9]=0;a[o+10]=c*sz;a[o+11]=0;a[o+12]=x;a[o+13]=y;a[o+14]=z;a[o+15]=1;}
function updDeco(cx,cy,cz){const D=DECO,M=D.m;
 const high=cy-Math.max(0,hRaw(cx,cz))>2500;
 for(const k in M)M[k].visible=!high;if(high)return;
 const T=D.T,tx=Math.floor(cx/T),tz=Math.floor(cz/T),key=tx+','+tz;if(key===D.cur)return;D.cur=key;
 const n=Math.ceil(D.R/T),list=[];
 for(let dz=-n;dz<=n;dz++)for(let dx=-n;dx<=n;dx++){const d=Math.hypot(dx,dz)*T;if(d>D.R+T*.7)continue;list.push([d,tx+dx,tz+dz]);}
 list.sort((a,b)=>a[0]-b[0]);
 let nt=0,np=0,nh=0;const c=D.cap,col=new THREE.Color();
 for(const[,ix,iz]of list){const k=ix+','+iz;let t=D.tiles.get(k);if(!t){t=genTile(ix,iz);D.tiles.set(k,t);}t.used=performance.now();
  for(let i=0;i<t.tr.length&&nt<c.tree;i+=6){const s=t.tr[i+3];writeInst(M.trunk,nt,t.tr[i],t.tr[i+1],t.tr[i+2],s,s*1.1,s,t.tr[i+4]);writeInst(M.crown,nt,t.tr[i],t.tr[i+1],t.tr[i+2],s,s*(.9+t.tr[i+5]*.35),s,t.tr[i+4]);
   col.setRGB(.17+t.tr[i+5]*.09,.3+t.tr[i+5]*.12,.12+t.tr[i+5]*.04);M.crown.setColorAt(nt,col);nt++;}
  for(let i=0;i<t.pa.length&&np<c.palm;i+=6){const s=t.pa[i+3];writeInst(M.ptrunk,np,t.pa[i],t.pa[i+1],t.pa[i+2],s,s,s,t.pa[i+4]);writeInst(M.pcrown,np,t.pa[i],t.pa[i+1],t.pa[i+2],s,s,s,t.pa[i+4]);np++;}
  for(let i=0;i<t.ho.length&&nh<c.house;i+=8){writeInst(M.wall,nh,t.ho[i],t.ho[i+1],t.ho[i+2],t.ho[i+3],t.ho[i+4],t.ho[i+5],t.ho[i+6]);writeInst(M.roof,nh,t.ho[i],t.ho[i+1],t.ho[i+2],t.ho[i+3],t.ho[i+4],t.ho[i+5],t.ho[i+6]);
   M.wall.setColorAt(nh,col.setHex(HOUSECOL[t.ho[i+7]]));M.roof.setColorAt(nh,col.setHex(ROOFCOL[(t.ho[i+7]+nh)%6]));nh++;}}
 M.trunk.count=M.crown.count=nt;M.ptrunk.count=M.pcrown.count=np;M.wall.count=M.roof.count=nh;
 for(const k in M){M[k].instanceMatrix.needsUpdate=true;if(M[k].instanceColor)M[k].instanceColor.needsUpdate=true;}
 if(D.tiles.size>500){const arr=[...D.tiles.entries()].sort((a,b)=>a[1].used-b[1].used);for(let i=0;i<arr.length-400;i++)D.tiles.delete(arr[i][0]);}}

// ================= map images (HUD) =================
let mapImg=null;               // whole map, one pixel per label cell (500 m)
const LOCAL={img:null,x:0,z:0,px:100,n:256};   // 25.6 km detail map around the player
function mapPixel(x,z,h,out){
 const code=cellCode(x,z);
 if(h<0){const d=clamp(-h/40,0,1);out.setRGB(.2-d*.08,.42-d*.14,.58-d*.12);}
 else{const e=clamp(h/900,0,1);out.setRGB(.4+e*.25,.5+e*.08,.27+e*.16);const u=urbanAt(x,z);if(u>.3)out.lerp(_cA.setRGB(.62,.58,.52),u*.6);}
 return code;}
function paintMap(canvas,x0,z0,px,n){const g=canvas.getContext('2d'),id=g.createImageData(n,n),c=new THREE.Color();
 for(let y=0;y<n;y++)for(let x=0;x<n;x++){const wx=x0+(x+.5)*px,wz=z0+(y+.5)*px,h=hRaw(wx,wz);
  const code=mapPixel(wx,wz,h,c);
  if(h>=0){const sh=1+(hRaw(wx-px,wz-px)-h)*.9/Math.sqrt(px);c.multiplyScalar(clamp(sh,.7,1.3));}
  let k=1;if(!(code&16))k=.45;
  const i=(y*n+x)*4;id.data[i]=c.r*255*k;id.data[i+1]=c.g*255*k;id.data[i+2]=c.b*255*k;id.data[i+3]=255;
  const cc=code&7,cr=cellCode(wx+px,wz)&7,cd=cellCode(wx,wz+px)&7;
  if(h>=0&&(cc===1||cc===2)&&((cr===1||cr===2)&&cr!==cc||(cd===1||cd===2)&&cd!==cc)){id.data[i]=255;id.data[i+1]=214;id.data[i+2]=70;}}
 g.putImageData(id,0,0);}
function buildMapImage(){mapImg=document.createElement('canvas');const n=Math.max(LW,LH);mapImg.width=mapImg.height=n;const px=Math.max(2*HX,HZ+HS)/n;paintMap(mapImg,-HX,-HZ,px,n);{const g=mapImg.getContext('2d'),w=Math.floor(2*HX/px),h=Math.floor((HZ+HS)/px);g.fillStyle='#0f171c';g.fillRect(w,0,n-w,n);g.fillRect(0,h,n,n-h);}drawRoads(mapImg.getContext('2d'),x=>(x+HX)/px,z=>(z+HZ)/px,-HX,HX,-HZ,HS,1,.7);}
function updLocalMap(x,z){const L=LOCAL,half=L.px*L.n/2;if(L.img&&Math.abs(x-L.x)<half*.4&&Math.abs(z-L.z)<half*.4)return;
 if(!L.img){L.img=document.createElement('canvas');L.img.width=L.img.height=L.n;}
 L.x=Math.round(x/L.px)*L.px;L.z=Math.round(z/L.px)*L.px;paintMap(L.img,L.x-half,L.z-half,L.px,L.n);}
