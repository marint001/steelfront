'use strict';
// Detailed missiles, rockets, bombs and shells for the missile camera. Used by the Godot version only; helpers are in detail.js.
// `DETAIL.wpn.<weapon key>(lo)` -> {g, tail, camo, dust}: nose to +Z, origin in the middle of the length, real metres, as in flight.
// `tail` is the z of the nozzle for the flame, null when there is none. Every weapon is one spec in the table at the end:
//   S(length, motor burns in flight, {P, m, paint, fins, wraps, ...}). All places along the body are metres BEHIND THE NOSE TIP, angles are degrees: 0 = left, 90 = up.
{
const rad=Math.PI/180,TAU=Math.PI*2,V=(x,y,z)=>new THREE.Vector3(x,y,z);
// ---------------- colours ----------------
const sk=c=>dm('skin',c),pl=c=>dm('plain',c),me=c=>dm('metal',c),gl=c=>dm('glass',c);
const WHITE=sk(0xe2e4e0),LGREY=sk(0xa6adb0),GREY=sk(0x8d9497),MGREY=sk(0x6f777a),IVORY=sk(0xd9d3bd),RUGREY=sk(0xa9b0ab),RUGREEN=pl(0x55613f),OLIVE=pl(0x4d5337),OD=pl(0x3c412d),CNGREEN=pl(0x5b6a48),SAND=pl(0xb3a884),
 DARK=pl(0x1b1d1e),LINE=pl(0x5d6468),DLINE=pl(0x252a1e),USG=sk(0x959da1),GRID=sk(0x868d90),INK=pl(0x2f3436),YEL=pl(0xd6a51c),BRN=pl(0x6a3f1e),RED=pl(0xa82a1e),BLACK=pl(0x24272a),STEEL=me(0x8d9294),ALU=me(0xb4b8b8),GUN=me(0x4a4d4e),COP=me(0xb06a35),BRASS=me(0xb79245),SOOT=pl(0x121314),IRG=gl(0x2b3338),AMBER=gl(0x6a4a22),TV=gl(0x18242c);
// ---------------- outlines: points [distance from nose, radius, 1 = sharp corner] ----------------
const dome=(r,l,lo,s=0)=>{const n=lo?2:6,o=[];for(let i=0;i<=n;i++){const a=i/n*Math.PI/2;o.push([s+l*(1-Math.cos(a)),r*Math.sin(a)]);}return o;};
const ogive=(s0,r0,s1,r1,lo,k=1)=>{const n=lo?2:7,o=[],h=r1-r0,l=s1-s0,R=(h*h+l*l)/(2*h);for(let i=0;i<=n;i++){const x=l*i/n,t=Math.sqrt(R*R-(l-x)*(l-x))+h-R;o.push([s0+x,r0+t*k+h*x/l*(1-k)]);}return o;};
const clean=P=>P.filter((q,i)=>!i||Math.abs(q[0]-P[i-1][0])+Math.abs(q[1]-P[i-1][1])>1e-5);
// the same outline with as few points as possible, for the far version
const thin=(P,e)=>{const go=(a,b)=>{let k=-1,m=e;const A=P[a],C=P[b],l=Math.hypot(C[0]-A[0],C[1]-A[1])||1;for(let i=a+1;i<b;i++){const d=Math.abs((C[0]-A[0])*(A[1]-P[i][1])-(A[0]-P[i][0])*(C[1]-A[1]))/l;if(d>m){m=d;k=i;}}return k<0?[P[a]]:[...go(a,k),...go(k,b)];};return[...go(0,P.length-1),P[P.length-1]];};
// surface of revolution; a corner over 25 degrees or marked with 1 stays sharp, so long straight bodies are shaded cleanly
function segs(P,lo){const S=[];for(let i=0;i<P.length-1;i++){const[a,r]=P[i],[b,q]=P[i+1],l=Math.hypot(b-a,q-r);S.push({a,r,b,q,l,n:[(b-a)/l,(q-r)/l]});}
 const c=lo?.72:.905;S.forEach((s,i)=>{const j=(t,p)=>{if(!t||p[2]||t.n[0]*s.n[0]+t.n[1]*s.n[1]<c)return s.n;const x=t.n[0]*t.l+s.n[0]*s.l,y=t.n[1]*t.l+s.n[1]*s.l,L=Math.hypot(x,y);return[x/L,y/L];};s.A=j(S[i-1],P[i]);s.B=j(S[i+1],P[i+1]);});return S;}
function skin(p,S,H,m,seg){const v=[],n=[];for(const s of S)for(let j=0;j<seg;j++){const a=(j+.5)/seg*TAU,b=(j+1.5)/seg*TAU,at=(t,r,z,N)=>{v.push(Math.cos(t)*r,Math.sin(t)*r,H-z);n.push(Math.cos(t)*N[0],Math.sin(t)*N[0],N[1]);};
  if(s.r>1e-6){at(a,s.r,s.a,s.A);at(s.q>1e-6?a:(a+b)/2,s.q,s.b,s.B);at(b,s.r,s.a,s.A);}if(s.q>1e-6){at(s.r>1e-6?b:(a+b)/2,s.r,s.a,s.A);at(a,s.q,s.b,s.B);at(b,s.q,s.b,s.B);}}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(n,3));const M=new THREE.Mesh(g,m);p.add(M);return M;}
const rev=(B,P,m,seg)=>skin(B.g,segs(clean(P),B.lo),B.H,m,seg||B.seg);
// the body in its colours: paint = [[from, to, material], ...], later ones on top
function body(B,P,m,paint){const S=segs(P,B.lo),cut=[...new Set(paint.flatMap(q=>[q[0],q[1]]))].sort((a,b)=>a-b),by=new Map();for(const s of S){const c=[s.a,...cut.filter(x=>x>s.a+1e-5&&x<s.b-1e-5),s.b];for(let i=0;i<c.length-1;i++){const f=x=>(x-s.a)/((s.b-s.a)||1),mix=(a,b,t)=>a+(b-a)*t,u=f(c[i]),w=c.length===2?1:f(c[i+1]),mid=(c[i]+c[i+1])/2;let M=m;for(const q of paint)if(mid>=q[0]&&mid<=q[1])M=q[2];
   if(!by.has(M))by.set(M,[]);by.get(M).push({a:c[i],b:c[i+1],r:mix(s.r,s.q,u),q:mix(s.r,s.q,w),A:[mix(s.A[0],s.B[0],u),mix(s.A[1],s.B[1],u)],B:[mix(s.A[0],s.B[0],w),mix(s.A[1],s.B[1],w)]});}}
 for(const[M,L]of by)skin(B.g,L,B.H,M,B.seg);}
// n copies around the body: f(group, i) builds one with +x pointing away from the axis, z = 0 at the middle of the body
const each=(B,n,a0,f)=>{for(let i=0;i<n;i++){const q=grp(B.g);q.rotation.z=(a0+i*360/n)*rad;f(q,i);}};
// ---------------- parts ----------------
function flat(p,pts,t,m){const v=[],c=pts.length;for(const s of[1,-1])for(let j=1;j<c-1;j++)for(const k of(s>0)?[0,j,j+1]:[0,j+1,j])v.push(pts[k][0],s*t,pts[k][1]);const ar=pts.reduce((s,q,i)=>{const w=pts[(i+1)%c];return s+q[0]*w[1]-w[0]*q[1];},0);if(ar>0)for(let i=0;i<v.length;i+=9)for(let k=0;k<3;k++){const x=v[i+3+k];v[i+3+k]=v[i+6+k];v[i+6+k]=x;}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;}
// flat fins [count, first angle, tip radius, leading edge at root, at tip, trailing edge at tip, at root, {t thickness, m colour, r0 root radius, hub, hinge, y}]
function fins(B,[n,a0,rt,a,b,c,d,o={}]){const ch=d-a,r0=o.r0!==undefined?o.r0:Math.min(B.r(a+1e-4),B.r(d-1e-4),B.r((a+d)/2))*.86,t=o.t||Math.min(Math.max(ch*.045,B.R*.07),B.R*.14),m=o.m||B.m,Z=s=>B.H-s,pts=[[r0,Z(a)],[rt,Z(b)],...(c-b>1e-3?[[rt,Z(c)]]:[]),[r0,Z(d)]];
 each(B,n,a0,g=>{const y=o.y||0;if(B.lo){flat(g,pts,t*.35,m).position.y=y;return;}wing(g,pts,t,t*.45,m,0,y);const R=B.r((a+d)/2);
  if(o.hub){const h=typeof o.hub==='number'?o.hub:.5;cyl(g,Math.min(ch*.2,B.R*.3),Math.min(ch*.16,B.R*.24),B.R*.12,o.hm||GUN,R+B.R*.02,y,Z(a+ch*h),'x',14);}
  if(o.root)cbox(g,B.R*.12,t*2.2,ch*.94,o.rm||m,R+B.R*.02,y,Z(a+ch*.5),t*.3);
  if(o.hinge){const q=o.hinge,w=B.R*.03;const L=rt*.96-R*1.05,z0=Z(a+ch*q),z1=Z(b+(c-b)*q),M=box(g,Math.hypot(L,(z1-z0)),t*.92,w,LINE,(R*1.05+rt*.96)/2,y,(z0+z1)/2);M.rotation.y=-Math.atan2(z1-z0,L);}});}
// curved fins that spring out of a rocket's tube: [count, first angle, span, start, end, {sweep, m, bend}]
function wraps(B,[n,a0,h,a,d,o={}]){const R=B.r((a+d)/2),k=B.lo?1:5,cr=o.bend||R*1.5,t=o.t||Math.max(R*.06,.0014),m=o.m||B.m,sw=o.sweep||0,f=Math.asin(Math.min(.98,h/cr));each(B,n,a0,g=>{const at=i=>{const q=f*i/k;return[R*.96+Math.sin(q)*cr,cr*(1-Math.cos(q)),B.H-a-sw*i/k];};
  for(let i=0;i<k;i++){const A=at(i),C=at(i+1),z=B.H-d,e=q=>[[q[0],q[1]+t/2,q[2]],[q[0],q[1]+t/2,z],[q[0],q[1]-t/2,z],[q[0],q[1]-t/2,q[2]]];if(B.lo){const M=flat(g,[[0,A[2]],[Math.hypot(C[0]-A[0],C[1]-A[1]),C[2]],[Math.hypot(C[0]-A[0],C[1]-A[1]),z],[0,z]],t/2,m);M.position.set(A[0],A[1],0);M.rotation.z=Math.atan2(C[1]-A[1],C[0]-A[0]);}else loft(g,[e(A),e(C)],m);}
  if(!B.lo)cyl(g,t*1.6,t*1.6,d-a,GUN,R,0,B.H-(a+d)/2,'z',6);});}
// a piece of the skin: doors, windows, antennas, stencil lines
function patch(B,s0,s1,an,w,m,up=1,nd){const r0=B.r(s0),r1=B.r(s1),e=B.R*.006*up,f=w/2/Math.max(r0,r1),n=nd||Math.max(1,Math.ceil(f/.08)),v=[],N=[],sl=(r1-r0)/(s1-s0);for(let j=0;j<n;j++){const a=an*rad-f+2*f*j/n,b=a+2*f/n,at=(t,r,s)=>{v.push(Math.cos(t)*(r+e),Math.sin(t)*(r+e),B.H-s);N.push(Math.cos(t),Math.sin(t),sl);};at(a,r0,s0);at(a,r1,s1);at(b,r0,s0);at(b,r0,s0);at(a,r1,s1);at(b,r1,s1);}
 for(let i=0;i<N.length;i+=3){const l=Math.hypot(N[i],N[i+1],N[i+2]);N[i]/=l;N[i+1]/=l;N[i+2]/=l;}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(N,3));const M=new THREE.Mesh(g,m);B.g.add(M);return M;}
// stencil text seen from a few metres away: rows of small dark dashes
function stencil(B,s,an,rows=3,m=INK){const u=Math.min(B.R*.055,.012),L=[[5,3,6,2],[7,4,3],[3,6,2,4],[4,2,5]];for(let i=0;i<rows;i++){let z=s;for(const l of L[i%4]){patch(B,z,z+l*u*1.1,an+(i-(rows-1)/2)*-u*2.3/B.R/rad,u,m,1,1);z+=(l*1.1+1.1)*u;}}}
// cable tunnel along the skin with sloping ends
function race(B,[an,s0,s1,w,h,m]){const g=grp(B.g);g.rotation.z=(an-90)*rad;const r=Math.min(B.r(s0),B.r(s1),B.r((s0+s1)/2)),y=r*Math.cos(Math.min(1,w/2/r))-B.R*.01,H=Math.max(B.r(s0),B.r(s1))+h-y,e=(s,k,f)=>{const W=w/2*f,z=B.H-s;return[[W,y,z],[W,y+k*.6,z],[W*.6,y+k,z],[-W*.6,y+k,z],[-W,y+k*.6,z],[-W,y,z]];};const l=Math.min(h*3,(s1-s0)*.2);return loft(g,B.lo?[e(s0,H,1),e(s1,H,1)]:[e(s0,H*.25,.7),e(s0+l,H,1),e(s1-l,H,1),e(s1,H*.25,.7)],m||B.m);}
// rail hangers of missiles, lifting lugs of bombs
function hanger(B,s,an=90,k=1,m=GUN){const g=grp(B.g,0,0,B.H-s);g.rotation.z=(an-90)*rad;const r=B.r(s),u=B.R*.16*k;cbox(g,u*1.2,u*1.1,u*4,m,0,r+u*.35,0,u*.2);cbox(g,u*2.6,u*.45,u*4,m,0,r+u*1.05,0,u*.12);}
function lug(B,s,an=90,k=1){const g=grp(B.g,0,0,B.H-s);g.rotation.z=(an-90)*rad;const r=B.r(s),u=.028*k;cyl(g,u*1.3,u*1.1,u*.6,GUN,0,r+u*.1,0,'y',12);const M=new THREE.Mesh(new THREE.TorusGeometry(u,u*.32,6,10),GUN);M.rotation.y=Math.PI/2;M.position.y=r+u*.9;g.add(M);}
// nozzle in the tail: throat radius, depth, how far the bell sticks out
function nozzle(B,s,R,r,out=0,o={}){const x=o.x||0,y=o.y||0,g=grp(B.g,x,y,0),b={...B,g};if(B.lo){if(out>0)rev(b,[[s,R*.8],[s+out,R],[s+out,0]],SOOT,6);return;}const d=o.d||R*1.4;if(out>0)rev(b,[[s,r*1.15],[s+out*.45,R*.82],[s+out,R]],o.m||GUN,24);rev(b,[[s+out,R],[s+out,R*.9],[s+out-d*.45,R*.68],[s+out-d*.9,r]],SOOT,24);rev(b,[[s+out-d*.9,r],[s+out-d*.9,0]],SOOT,16);}
// air intake or fairing on the skin: raked mouth, blended into the body behind; w wide, h high
function scoop(B,an,s0,s1,w,h,o={}){const g=grp(B.g);g.rotation.z=(an-90)*rad;const r=B.r(s0+.01),y=r-(o.sink===undefined?B.R*.12:o.sink),rk=o.rake===undefined?h*.5:o.rake,m=o.m||B.m,q=(s,W,k,R)=>{const c=Math.min(W,k)*(o.round||.35),z=B.H-s,Y=t=>z-R*(t-0)/(h||1);return[[W/2,y],[W/2,y+k-c],[W/2-c,y+k],[c-W/2,y+k],[-W/2,y+k-c],[-W/2,y]].map(([a,b])=>[a,b,z+R*(1-(b-y)/k)]);};
 const T=o.tail===undefined?.35:o.tail,l=s1-s0;const thin4=a=>B.lo?[a[0],a[1],a[4],a[5]]:a;if(B.lo&&o.two)loft(g,[q(s0,w,h+r-y,-rk),q(s1,w,h+r-y,0)].map(thin4),m);else loft(g,[q(s0,w,h+r-y,-rk),q(s1-l*T,w*.98,h+r-y,0),q(s1,w*(o.pinch||.7),(h+r-y)*(o.low||.12)+.002,0)].map(thin4),m);
 const k=h+r-y,M=q(s0-.0015*(1+B.R*4),w*.86,k*.92,0).map(a=>[a[0],a[1],a[2]-rk*(1-(a[1]-y)/k)]);const v=[];for(const j of B.lo?[1,4]:[1,2,3,4])for(const a of B.lo?[M[0],M[j],M[j===1?4:5]]:[M[0],M[j],M[j+1]])v.push(...a);const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.computeVertexNormals();if(G.attributes.normal.getZ(0)<0){for(let i=0;i<v.length;i+=9)for(let c=0;c<3;c++){const x=v[i+3+c];v[i+3+c]=v[i+6+c];v[i+6+c]=x;}G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.computeVertexNormals();}g.add(new THREE.Mesh(G,SOOT));return g;}
// small bevelled wheel in the tip of a tail wing that keeps early missiles from rolling
function rollerons(B,n,a0,r,s,k=1){if(!B.lo)each(B,n,a0,g=>{const u=B.R*.42*k;cbox(g,u*.75,u*.34,u*1.5,GUN,r-u*.38,0,B.H-s,u*.06);cyl(g,u*.44,u*.44,u*.2,STEEL,r-u*.1,0,B.H-s-u*.2,'y',14);cyl(g,u*.14,u*.14,u*.42,BRASS,r-u*.1,0,B.H-s-u*.2,'y',8);});}
// grid fins: a frame with crossed plates, seen from the front
function lattice(B,n,a0,r0,r1,w,c,s,m,k=5){each(B,n,a0,g=>{const z=B.H-s-c/2,h=r1-r0,x=(r0+r1)/2,t=w*.014;if(B.lo){box(g,h,w,c,m,x,0,z);return;}for(const e of[-1,1]){box(g,h,t*1.6,c,m,x,e*w/2,z);box(g,t*1.6,w,c,m,x+e*h/2,0,z);}cbox(g,h*.25,w*.34,c*1.5,GUN,r0-h*.06,0,z,w*.03);
  const q=w/k,L=Math.ceil((h+w)/q);for(const d of[-1,1])for(let i=1;i<L;i++){const o=i*q-(w/2);/* line y = d*(X-o), X from 0 to h */const X0=Math.max(0,o-w/2),X1=Math.min(h,o+w/2);if(X1-X0<t*2)continue;const cx=(X0+X1)/2,M=box(g,(X1-X0)*Math.SQRT2,t,c*.86,m,r0+cx,d*(cx-o),z);M.rotation.z=d*Math.PI/4;}});}
const bolts=(B,s,n,a0=0,m=B.line,k=1)=>{const u=Math.min(B.R*.05*k,.012);for(let i=0;i<n;i++)patch(B,s,s+u,a0+i*360/n,u,m,1.2,1);};
// far version: fewer points and sides until every wide colour fits in about 150 triangles, then narrow bands while there is room
function farBody(P0,R,L,burn,o){const fixed=[...(o.fins||[]),...(o.wraps||[])].reduce((s,f)=>s+f[0]*4,0)+(o.lx||0),W=(o.paint||[]).map((q,i)=>[q,i]).filter(([q])=>q[2]!==LINE&&q[1]-q[0]>.012*L).sort((a,b)=>(b[0][1]-b[0][0])-(a[0][1]-a[0][0]));let out;
 for(const[e,seg]of[[.05,8],[.08,8],[.12,8],[.08,7],[.12,7],[.08,6],[.12,6],[.18,6]]){const P=thin(P0,R*e),cuts=[...new Set(P.map(q=>q[0]))],got=[];let left=Math.floor((146-fixed-(P[P.length-1][1]>.02*R?seg:0)+seg)/(seg*2))-P.length+1,ok=left>=0;
  for(const[q,i]of W){const c=q.slice(),n=[];for(const k of[0,1]){const s=cuts.find(x=>Math.abs(x-c[k])<.02*L);if(s!==undefined)c[k]=s;else n.push(c[k]);}if(c[1]<=c[0])continue;if(n.length>left){if(q[1]-q[0]>.07*L)ok=false;continue;}left-=n.length;cuts.push(...n);got.push([c,i]);}
  out={P,seg,paint:got.sort((a,b)=>a[1]-b[1]).map(g=>g[0])};if(ok)break;}return out;}
// ---------------- one weapon from its spec ----------------
// P(lo) outline, m colour, paint bands, seam joint lines, fins, wraps, race, scoop, hang [places], lug [places], win [[from,to,angle,width,material,count]],
// txt [[place,angle,rows]], bolt [[place,count]], noz [radius, throat, sticks out], x(B) anything else
const S=(L,burn,o)=>lo=>{let P=clean(o.P(lo));const R0=Math.max(...P.map(q=>q[1]));if(P[0][1]>(lo?R0*.15:1e-4)&&!o.open)P=[[P[0][0],0],...P];const F=lo?farBody(P,R0,L,burn,o):null;if(lo)P=F.P;const R=Math.max(...P.map(q=>q[1])),B={g:new THREE.Group(),L,H:L/2,R,lo,m:o.m,seg:lo?F.seg:R<.06?20:R<.2?26:32},C=o.m.color,ln=m=>m===LINE?B.line:m;B.line=C.r*.3+C.g*.6+C.b*.1<.46?DLINE:LINE;
 B.r=s=>{for(let i=0;i<P.length-1;i++)if(s<=P[i+1][0]&&P[i+1][0]>P[i][0])return P[i][1]+(P[i+1][1]-P[i][1])*Math.max(0,(s-P[i][0])/(P[i+1][0]-P[i][0]));return P[P.length-1][1];};
 const w=Math.max(R*.028,.0012),paint=[];if(!lo){for(const q of o.paint||[])paint.push([q[0],q[1],ln(q[2])]);for(const s of o.seam||[])paint.push([s-w/2,s+w/2,B.line]);}
 else paint.push(...F.paint);
 body(B,P,o.m,paint);
 const e=P[P.length-1];if(e[1]>1e-4){if(o.noz&&!lo){const q=o.noz;rev(B,[[e[0],e[1]],[e[0],q[2]?q[1]:q[0]]],o.back||GUN);nozzle(B,e[0],q[0],q[1],q[2]||0);}else{rev(B,[[e[0],e[1]],[e[0],0]],o.back||(burn?SOOT:o.m));if(o.noz&&o.noz[2]&&lo)nozzle(B,e[0],o.noz[0],o.noz[1],o.noz[2]);}}
 for(const f of o.fins||[])fins(B,f);for(const f of o.wraps||[])wraps(B,f);
 if(!lo){for(const r of o.race||[])race(B,r);for(const s of o.hang||[])hanger(B,s,90,o.hk||1);for(const s of o.lug||[])lug(B,s,90,o.lk||1);
  (o.win||[]).forEach(([a,b,an,wd,m,n],j)=>{for(let i=0;i<(n||1);i++)patch(B,a,b,an+i*360/(n||1),wd,ln(m||LINE),1+j*.6);});for(const[s,a,n]of o.txt||[])stencil(B,s,a,n,o.ink||INK);for(const[s,n]of o.bolt||[])bolts(B,s,n,6);}
 if(o.x)o.x(B);const T=o.noz?e[0]+(o.noz[2]||0):L;return{g:B.g,tail:burn?B.H-T:null,camo:undefined,dust:0};};

// ================= families that share an airframe =================
// Mk 80 low-drag bombs: pointed body, conical tail with four fins. L with fins, R radius
const MK=(L,R,o={})=>S(L,false,{m:OLIVE,P:lo=>[[0,.07*R*2],[.012*L,.19*R*2,1],...ogive(.03*L,.2*R*2,.36*L,R,lo),[.54*L,R],[.66*L,R*.9],[.755*L,R*.72,1],[.76*L,R*.7,1],[.985*L,R*.3],[L,R*.27]],
 paint:[[0,.03*L,ALU],[.105*L,.105*L+(o.band||.06),YEL],[.757*L,L,o.tail||OLIVE]],seam:[.757*L],fins:[[4,45,R*1.42,.765*L,.875*L,.985*L,.985*L,{t:R*.06,m:o.tail||OLIVE}]],lug:[.43*L-(o.lug||.178),.43*L+(o.lug||.178)],lk:o.lk||1,txt:[[.33*L,150,3],[.33*L,30,3],[.5*L,200,2]],ink:pl(0xc9c08a),
 x:B=>{if(B.lo)return;cyl(B.g,R*.1,R*.1,R*.25,ALU,0,0,B.H-.004,'z',10);patch(B,.415*L,.445*L,90,.06,GUN);each(B,4,45,g=>{cbox(g,R*.1,R*.16,.2*L,o.tail||OLIVE,B.r(.875*L)+R*.03,0,B.H-.875*L,R*.03);});bolts(B,.775*L,8,0,B.line,1.6);}});
// Soviet M-54 pattern: blunt nose with a ring on it, fins inside a ring tail
const FAB=(L,R,m,o={})=>S(L,false,{m,P:lo=>[[0,.33*R],[.012*L,.4*R],...ogive(.03*L,.45*R,.26*L,R,lo),[.62*L,R],[.72*L,R*.93],[L*.985,R*.3],[L,R*.26]],paint:[[0,.03*L,GUN],[.62*L-.004,.62*L+.004,LINE],...(o.paint||[])],lx:32+(o.lx||0),seam:[.26*L],lug:o.lug||[.42*L-.125,.42*L+.125],lk:o.lk||1,txt:[[.36*L,155,3],[.36*L,25,3]],ink:o.ink||INK,
 fins:[[4,o.a0===undefined?45:o.a0,R*(o.ring||.98),.71*L,.765*L,.985*L,.985*L,{t:R*.05,m:o.fm||m}]],
 x:B=>{const r=R*(o.ring||1),a=(o.r0||.80)*L,d=.985*L,t=R*.035,m2=o.fm||m;if(B.lo){rev(B,[[a,r],[d,r]],m2,8);rev(B,[[d,r-t],[a,r-t]],m2,8);}else rev(B,[[a,r-t/2,1],[a+t,r,1],[d,r,1],[d,r-t,1],[a+t,r-t,1],[a,r-t/2]],m2,36);
  // ballistic ring on the nose
  const b=.085*L,q=B.r(b);if(!B.lo)rev(B,[[b-.002,q*.98],[b,q*1.13,1],[b+.012,q*1.15,1],[b+.016*L+.02,B.r(b+.02*L+.02)]],m2);if(!B.lo){cyl(B.g,R*.16,R*.2,R*.2,BRASS,0,0,B.H,'z',14);cyl(B.g,R*.1,R*.1,R*.2,GUN,0,0,B.H-L-R*.06,'z',12);each(B,4,45,g=>box(g,R*.12,R*.14,.2*L,m2,B.r(.84*L)+R*.02,0,B.H-.85*L));}if(o.x)o.x(B);}});
// artillery rockets: tube with nose cone and curved fins
const RKT=(L,R,o)=>S(L,true,{m:o.m,P:lo=>[...(o.tip||[[0,R*.16],[R*.5,R*.34,1]]),...ogive(R*.5,R*.34,o.nl,R,lo,o.ok===undefined?1:o.ok),[o.nl,R],[L-R*.8,R,1],[L-R*.75,R*1.0,1],[L,R*.94]],noz:[R*.62,R*.3],...o});
// long-range air-defence missile without wings: cone and four tail fins
const wingless=(L,R,nl,o)=>S(L,true,{P:lo=>[[0,.012],...ogive(.0,.012,nl,R,lo,.55),[nl,R],[L-R*1.6,R],[L,R*.84]],noz:[R*.62,R*.26,.02],...o});

// ================= the weapons =================
DETAIL.wpn={
// ---------------- United States ----------------
// Javelin: glass heat seeker, eight thin wings in the middle, four small tail fins
jav:S(1.08,true,{m:OD,P:lo=>[...dome(.05,.045,lo),[.05,.0535,1],[.085,.0635,1],[1.0,.0635],[1.08,.055]],paint:[[0,.046,AMBER],[.046,.085,GUN],[.085,.3,BLACK],[.335,.36,YEL],[.93,.945,BRN]],seam:[.3,.47,.72],noz:[.042,.02],
 fins:[[8,22.5,.142,.5,.545,.62,.62,{t:.004,m:BLACK,root:1}],[4,45,.15,.94,.985,1.045,1.03,{t:.005,m:BLACK,hub:.5}]],win:[[.1,.16,45,.03,GUN,4],[.38,.44,90,.04,LINE]],txt:[[.36,160,3],[.36,20,3],[.78,160,2]],bolt:[[.31,8],[.73,8]],ink:pl(0xb8b28c),
 x:B=>{if(!B.lo)each(B,4,0,g=>box(g,.018,.022,.03,GUN,.05,0,-B.H-.002));}}),
// Stinger: pencil-thin, small nose fins, swept tail fins
stinger:S(1.52,true,{m:pl(0x6a6a4d),P:lo=>[...dome(.021,.02,lo),[.03,.026,1],[.115,.035,1],[1.45,.035],[1.52,.03]],paint:[[0,.02,TV],[.02,.115,ALU],[.2,.32,GUN],[.42,.445,YEL],[.66,.68,BRN]],seam:[.32,.5,.655,1.38],noz:[.023,.011],
 fins:[[4,45,.09,.235,.262,.285,.285,{t:.0035,m:ALU,hub:.6}],[4,45,.1,1.37,1.43,1.47,1.445,{t:.004,m:GUN,root:1}]],txt:[[.52,155,2],[.52,25,2]],bolt:[[.325,6],[.505,6]],race:[[90,.34,.64,.012,.003]]}),
// GMLRS: four movable nose fins behind the sharp tip, curved tail fins
gmlrs:S(3.94,true,{m:OLIVE,P:lo=>[[0,.018],[.02,.03],...ogive(.02,.03,.62,.1,lo,.6),[.72,.1135,1],[3.72,.1135],[3.94,.107]],paint:[[0,.06,ALU],[.62,.72,GUN],[.98,1.03,YEL],[2.02,2.06,BRN]],seam:[.4,.9,1.9,3.55],noz:[.075,.035],
 fins:[[4,45,.225,.46,.56,.62,.6,{t:.011,m:GUN,hub:.55}]],wraps:[[4,0,.15,3.6,3.92,{sweep:.09,m:GUN}]],win:[[.75,.86,0,.05,LINE,4]],txt:[[1.15,155,4],[1.15,25,4],[2.3,155,3]],bolt:[[.91,12],[1.91,12]],ink:pl(0xc9c08a),race:[[-90,2.0,3.5,.04,.012]]}),
// ATACMS: thick, short, sharp cone, four square tail fins
atacms:S(3.98,true,{m:sk(0xc9c7b8),P:lo=>[[0,.02],[.03,.045],...ogive(.03,.045,1.05,.305,lo,.55),[1.05,.305,1],[3.75,.305],[3.98,.27]],paint:[[0,.12,GUN],[.92,1.05,OLIVE],[1.2,1.27,YEL],[2.05,2.1,BRN],[3.32,3.98,OLIVE]],seam:[.55,1.05,2.0,3.32],noz:[.2,.09],
 fins:[[4,45,.6,3.44,3.62,3.88,3.88,{t:.032,m:OLIVE,hub:.55}]],race:[[90,1.1,3.3,.07,.03],[-90,1.1,3.3,.07,.03]],win:[[1.42,1.72,0,.22,LINE],[1.435,1.705,0,.205,sk(0xc9c7b8)],[3.38,3.42,45,.1,INK,4]],txt:[[1.4,150,4],[1.4,40,4],[2.4,150,4]],bolt:[[1.07,18],[3.3,18]]}),
// Hellfire: blunt glass nose, small front fins, broad square wings at the back
hellfire:S(1.63,true,{m:OD,P:lo=>[...dome(.062,.055,lo),[.07,.07,1],[.2,.089,1],[1.6,.089],[1.63,.082]],paint:[[0,.055,AMBER],[.055,.2,BLACK],[.45,.475,YEL],[.505,.52,YEL],[1.02,1.045,BRN]],seam:[.2,.42,.62,.98,1.5],noz:[.045,.02],
 fins:[[4,45,.128,.27,.335,.375,.375,{t:.008,m:BLACK,root:1}],[4,45,.163,1.12,1.24,1.58,1.58,{t:.012,m:BLACK,hinge:.8}]],hang:[.72,1.12],win:[[.09,.13,0,.03,GUN,4]],txt:[[.64,160,3],[.64,20,3],[.24,160,2]],bolt:[[.21,8],[.63,8],[1.49,8]],ink:pl(0xb8b28c),race:[[-90,.42,1.5,.03,.01]]}),
// Hydra 70: fuze, olive warhead, white motor tube, three curved fins
hydra:S(1.4,true,{m:WHITE,P:lo=>[[0,.006],[.012,.012],[.06,.02,1],...ogive(.06,.022,.24,.035,lo),[1.36,.035],[1.4,.031]],paint:[[0,.06,ALU],[.06,.415,OLIVE],[.19,.215,YEL],[1.22,1.245,BRN]],seam:[.33],noz:[.018,.009],wraps:[[3,90,.062,1.26,1.39,{sweep:.025,m:ALU}]],txt:[[.46,155,2],[.46,25,2],[.8,155,2],[.225,155,2]],bolt:[[.425,6]],x:B=>{if(!B.lo)each(B,3,30,g=>cyl(g,.007,.006,.012,SOOT,.022,0,-B.H-.004,'z',8));}}),
// AIM-9X: small fixed nose fins, long smooth body, small cropped tail fins, ring with thrust vanes
aim9:S(3.02,true,{m:USG,P:lo=>[...dome(.036,.04,lo),[.05,.043,1],[.3,.0635,1],[2.86,.0635],[2.87,.069,1],[3.02,.069]],paint:[[0,.041,IRG],[.041,.055,GUN],[.62,.66,MGREY],[.86,.885,YEL],[1.24,1.265,BRN],[2.87,3.02,MGREY]],seam:[.3,.62,.8,1.2,2.5],noz:[.054,.024],
 fins:[[4,45,.128,.47,.575,.62,.62,{t:.007,m:USG}],[4,45,.2225,2.555,2.73,2.83,2.815,{t:.012,m:USG,hub:.62}]],race:[[-90,.64,2.6,.03,.012],[90,2.3,2.56,.03,.01]],hang:[.98,1.55,2.3],hk:1.1,win:[[.7,.74,0,.03,INK,4]],txt:[[1.3,160,3],[1.3,20,3],[.9,20,2],[2.0,160,2]],bolt:[[.31,8],[.81,8],[1.21,8],[2.88,8]],
 x:B=>{if(B.lo)return;each(B,4,0,g=>{const q=cbox(g,.03,.004,.05,GUN,.034,0,-B.H+.02,.001);cbox(g,.012,.02,.045,GUN,.062,0,-B.H+.02,.002);});each(B,4,45,g=>cbox(g,.02,.03,.11,USG,.066,0,-B.H+.225,.005));}}),
// AIM-120: pointed white radome, four clipped wings half way, four tail fins
aim120:S(3.65,true,{m:USG,P:lo=>[[0,.006],[.012,.013],...ogive(.012,.013,.56,.089,lo,.85),[3.57,.089],[3.65,.08]],paint:[[0,.05,GUN],[.05,.56,WHITE],[1.28,1.31,YEL],[2.3,2.325,BRN]],seam:[.56,1.22,1.72,3.16],noz:[.05,.022,.012],
 fins:[[4,45,.223,1.74,1.98,2.06,2.09,{t:.011,m:USG,root:1}],[4,45,.224,3.24,3.42,3.52,3.49,{t:.013,m:USG,hub:.55}]],race:[[90,.6,1.7,.03,.006],[-90,1.75,3.2,.035,.01]],hang:[1.55,2.3],win:[[1.1,1.2,0,.045,INK,4],[.66,.74,0,.035,LINE,2]],txt:[[.75,160,3],[.75,20,3],[1.4,160,3],[1.4,20,3],[2.6,160,2]],bolt:[[.575,10],[1.235,10],[1.7,10],[3.175,10]]}),
// GBU-32 JDAM: olive Mk 83 body, grey strakes strapped around the middle, square grey guidance tail
jdam:S(3.04,false,{lx:16,m:OLIVE,P:lo=>[[0,.03],[.05,.045,1],...ogive(.06,.05,.95,.1785,lo),[1.7,.1785],[2.05,.168],[2.2,.158,1],[2.21,.165,1],[2.75,.125],[3.04,.105]],paint:[[0,.055,ALU],[.3,.36,YEL],[.42,.45,YEL],[1.0,1.05,MGREY],[1.5,1.55,MGREY],[2.21,3.04,GREY]],seam:[2.4,2.8],back:GUN,lug:[1.03,1.386],
 fins:[[4,45,.32,2.42,2.66,3.02,3.0,{t:.022,m:GREY,hinge:.55}]],txt:[[.62,155,3],[.62,25,3],[2.24,150,3],[2.24,30,3]],ink:pl(0xc9c08a),bolt:[[2.22,12]],
 x:B=>{const lo=B.lo;for(const a of[28,152,-28,-152]){const g=grp(B.g);g.rotation.z=a*rad;if(lo)flat(g,[[.16,B.H-.84],[.25,B.H-1.1],[.25,B.H-1.62],[.16,B.H-1.7]],.005,GREY);else{wing(g,[[.165,B.H-.84],[.25,B.H-1.1],[.25,B.H-1.6],[.165,B.H-1.7]],.014,.01,GREY);cbox(g,.014,.06,.88,GREY,.182,0,B.H-1.27,.004);}}
  if(lo)return;each(B,4,0,g=>{prism(g,[[B.H-2.24,-.05],[B.H-2.24,.05],[B.H-3.02,.05],[B.H-3.02,-.05]],.09,.155,GREY,.012);cyl(g,.03,.03,.03,GUN,.15,0,B.H-2.9,'x',10);});for(const s of[1.025,1.525])each(B,2,0,g=>cbox(g,.02,.05,.06,GUN,.182,0,B.H-s,.005));cyl(B.g,.05,.045,.05,GUN,0,0,-B.H-.01,'z',14);patch(B,2.28,2.4,90,.09,INK);}}),
mk84:MK(3.28,.2285,{band:.075,lug:.381,lk:1.4}),
// GBU-57: 14 tonnes of steel, long pointed body, four short wings, grid fins at the tail
gbu57:S(6.2,false,{m:sk(0xa4a9a8),P:lo=>[[0,.03],[.04,.06],...ogive(.04,.06,1.55,.4,lo,.9),[4.9,.4],[5.25,.36,1],[6.2,.33]],paint:[[0,.32,STEEL],[1.62,1.72,YEL],[1.8,1.85,YEL],[4.88,4.93,LINE],[5.25,6.2,GREY]],seam:[1.55,3.1,5.25,5.6],back:GUN,lx:48,
 fins:[[4,45,.78,2.55,3.0,3.75,3.95,{t:.045,m:GREY,root:1}]],race:[[90,3.55,5.5,.12,.05],[-90,1.7,5.0,.1,.035]],win:[[5.32,5.52,0,.2,LINE,4]],txt:[[1.95,155,4],[1.95,25,4],[4.1,155,4]],bolt:[[1.58,20],[4.95,20],[5.28,20]],x:B=>lattice(B,4,45,.4,.92,.62,.13,5.78,GRID,4)}),
// Tomahawk: blunt nose, straight thin wings, scoop below, four tail fins
toma:S(5.56,true,{lx:22,m:sk(0x9ca5a8),P:lo=>[...dome(.13,.09,lo),...ogive(.09,.13,.78,.26,lo),[4.85,.26],[5.56,.17]],paint:[[0,.16,MGREY],[1.02,1.07,YEL],[4.85,4.88,LINE]],seam:[.78,1.55,2.35,3.4,4.3],noz:[.11,.06],
 fins:[[2,0,1.335,2.5,2.56,2.86,2.9,{t:.035,r0:.1,y:-.02,hinge:.72,m:GREY}],[4,45,.52,4.92,5.1,5.36,5.36,{t:.022,m:GREY,hub:.6}]],race:[[90,.9,4.7,.07,.02]],win:[[1.2,1.5,-90,.22,INK],[1.21,1.49,-90,.2,MGREY],[1.75,2.2,90,.24,LINE],[1.765,2.185,90,.215,sk(0x9ca5a8)],[2.4,3.0,0,.12,INK,2]],txt:[[1.25,150,4],[1.25,30,4],[3.5,150,4],[3.5,30,4]],bolt:[[.8,16],[2.37,16],[4.32,16]],
 x:B=>{scoop(B,-90,3.45,4.75,.3,.13,{tail:.45});if(!B.lo)cbox(B.g,.34,.03,1.25,MGREY,0,-.258,B.H-4.1,.01);}}),
// SM-2: grey radome, long narrow wings along the body, large tail fins
// HAWK: slim body, four long delta wings to the tail with flaps behind them
hawk:S(5.08,true,{m:OD,P:lo=>[[0,.012],[.02,.02],...ogive(.02,.02,1.05,.185,lo,.85),[4.9,.185],[5.08,.165]],paint:[[0,.75,IVORY],[.75,.8,GUN],[1.5,1.56,YEL],[2.6,2.66,BRN]],seam:[1.05,1.7,2.5,4.6],noz:[.12,.05],
 fins:[[4,45,.6,1.95,4.15,4.62,4.62,{t:.03,m:LGREY,root:1}],[4,45,.6,4.66,4.66,5.0,5.0,{t:.026,m:LGREY}]],race:[[0,1.2,4.5,.045,.014]],txt:[[1.75,155,4],[1.75,25,4]],bolt:[[1.08,14],[1.72,14]]}),
// S-75 and HQ-2: slim missile with three sets of fins on a thick booster with large fins
s75:S(10.6,true,{m:IVORY,P:lo=>[[0,.012],[.03,.02],...ogive(.03,.02,1.5,.25,lo,.85),[7.5,.25],[7.95,.2,1],[8.05,.327,1],[10.35,.327],[10.6,.25]],paint:[[0,.45,GUN],[1.5,1.56,LINE],[3.0,3.08,YEL],[5.0,5.06,BRN],[8.05,10.6,RUGREEN]],seam:[1.5,2.4,4.2,6.3,8.4,10.1],noz:[.2,.1],
 fins:[[4,45,.45,1.62,1.9,2.05,2.0,{t:.02,m:LGREY}],[4,45,.85,4.2,5.75,6.05,6.0,{t:.035,m:LGREY,root:1}],[4,45,.5,7.0,7.3,7.5,7.48,{t:.022,m:LGREY,hub:.5}],[4,45,1.25,8.75,9.7,10.3,10.3,{t:.045,m:RUGREEN,root:1}]],race:[[90,2.1,6.9,.06,.02]],txt:[[2.6,155,5],[2.6,25,5]],bolt:[[1.52,18],[8.1,18]]}),
hq2:S(10.6,true,{m:WHITE,P:lo=>[[0,.012],[.03,.02],...ogive(.03,.02,1.5,.25,lo,.85),[7.5,.25],[7.95,.2,1],[8.05,.327,1],[10.35,.327],[10.6,.25]],paint:[[0,.45,GUN],[1.5,1.56,LINE],[3.0,3.08,YEL],[5.0,5.06,BRN],[8.05,10.6,CNGREEN]],seam:[1.5,2.4,4.2,6.3,8.4,10.1],noz:[.2,.1],
 fins:[[4,45,.45,1.62,1.9,2.05,2.0,{t:.02,m:LGREY}],[4,45,.85,4.2,5.75,6.05,6.0,{t:.035,m:LGREY,root:1}],[4,45,.5,7.0,7.3,7.5,7.48,{t:.022,m:LGREY,hub:.5}],[4,45,1.25,8.75,9.7,10.3,10.3,{t:.045,m:CNGREEN,root:1}]],race:[[90,2.1,6.9,.06,.02]],txt:[[2.6,155,5],[2.6,25,5]],bolt:[[1.52,18],[8.1,18]]}),
sm2:S(4.72,true,{m:WHITE,P:lo=>[[0,.012],[.02,.022],...ogive(.02,.022,.86,.1715,lo,.9),[4.58,.1715],[4.72,.155]],paint:[[0,.05,GUN],[.05,.7,MGREY],[1.42,1.46,YEL],[2.2,2.24,BRN],[4.05,4.1,LINE]],seam:[.7,1.0,1.7,2.15],noz:[.1,.045],
 fins:[[4,45,.28,2.0,2.62,4.0,4.0,{t:.016,m:LGREY,root:1}],[4,45,.54,4.12,4.38,4.6,4.6,{t:.026,m:LGREY,hub:.55}]],race:[[0,1.05,4.1,.04,.012],[180,1.05,4.1,.04,.012]],win:[[1.1,1.35,45,.06,INK,4],[.75,.95,0,.06,LINE,4]],txt:[[1.5,155,4],[1.5,30,4],[1.78,155,3]],bolt:[[.72,14],[1.02,14],[1.72,14],[4.55,14]]}),
// PAC-3 MSE: thin, tan radome, rings of tiny side thrusters behind the nose, short wings far back
pac3:S(5.2,true,{m:sk(0xb9b7a4),P:lo=>[[0,.012],[.02,.02],...ogive(.02,.02,.95,.1275,lo,.8),[1.55,.1275],[1.6,.145,1],[5.05,.145],[5.2,.13]],paint:[[0,.75,IVORY],[.95,1.32,sk(0x8f8f80)],[1.72,1.76,YEL],[2.35,2.39,BRN],[4.55,4.6,LINE]],seam:[.75,.95,1.32,2.3,3.7],noz:[.095,.04],
 fins:[[4,45,.3,3.1,3.55,3.95,4.0,{t:.016,m:LGREY,root:1}],[4,45,.42,4.66,4.92,5.04,5.0,{t:.022,m:LGREY,hub:.6}]],race:[[90,1.62,4.6,.05,.015]],txt:[[1.82,155,4],[1.82,30,4],[2.7,155,3]],bolt:[[1.62,14],[4.62,14]],
 x:B=>{if(!B.lo)for(let k=0;k<7;k++)for(let i=0;i<14;i++)patch(B,.985+k*.046,1.007+k*.046,(i+(k%2)/2)*360/14,.022,k%2?SOOT:INK,1.4,1);}}),
// M72 LAW rocket: slim cone, thin tube, six thin fins folded forward
law:S(.51,true,{m:OD,P:lo=>[[0,.009],[.01,.013,1],...ogive(.01,.014,.15,.033,lo,.4),[.215,.033],[.255,.024,1],[.49,.024],[.51,.018]],paint:[[0,.012,ALU],[.165,.18,YEL],[.255,.51,ALU],[.262,.275,BRN]],seam:[.215],noz:[.014,.007],fins:[[6,0,.105,.455,.4,.418,.492,{t:.0022,m:GUN,r0:.022}]],txt:[[.185,155,2],[.185,25,2]],ink:pl(0xc9c08a),x:B=>{if(!B.lo)each(B,6,0,g=>cbox(g,.006,.008,.03,GUN,.026,0,B.H-.478,.001));}}),
// M26: blunt fuze, no nose fins, curved tail fins
m26:RKT(3.94,.1135,{m:OLIVE,nl:.75,tip:[[0,.03],[.02,.036],[.05,.038,1]],paint:[[0,.06,ALU],[1.05,1.11,YEL],[1.95,1.99,BRN]],seam:[.75,1.9,3.5],wraps:[[4,45,.16,3.58,3.92,{sweep:.05,m:GUN}]],txt:[[1.2,155,4],[1.2,25,4],[2.3,155,3]],bolt:[[.77,10],[1.92,10]],ink:pl(0xc9c08a),race:[[-90,2.0,3.5,.03,.01]]}),
// TOW 2A: long probe on a blunt nose, large wings folded out in the middle, side nozzles
tow:S(1.51,true,{m:OLIVE,P:lo=>[[0,.013],[.012,.019,1],[.045,.019,1],[.047,.011,1],[.2,.011,1],[.202,.016,1],[.34,.016,1],[.345,.05,1],[.365,.068],[.4,.076,1],[1.47,.076],[1.51,.07]],paint:[[0,.345,STEEL],[.42,.445,YEL],[.93,.95,BRN],[.345,.4,BLACK]],seam:[.62,.9,1.12,1.4],back:BLACK,
 fins:[[4,45,.22,1.05,1.12,1.2,1.16,{t:.006,m:BLACK,root:1}],[4,0,.17,1.32,1.42,1.49,1.47,{t:.006,m:BLACK,hub:.5}]],txt:[[.65,155,3],[.65,25,3]],bolt:[[.41,8],[.63,8],[.91,8],[1.41,8]],ink:pl(0xc9c08a),
 x:B=>{if(B.lo)return;each(B,2,0,g=>{const q=cyl(g,.026,.02,.05,GUN,.07,0,B.H-.99,'x',14);q.rotation.y=.5;cyl(g,.018,.018,.006,SOOT,.092,0,B.H-1.003,'x',12).rotation.y=.5;});for(const s of[-1,1]){cyl(B.g,.02,.02,.03,GUN,s*.035,0,-B.H-.008,'z',12);}cyl(B.g,.016,.012,.02,gl(0xb03a1a),0,.04,-B.H-.006,'z',12);}}),
// early Sidewinder: sharp nose, double-delta nose fins, big tail wings with rollerons
aim9e:S(3.0,true,{m:WHITE,P:lo=>[...dome(.022,.024,lo),[.03,.028,1],...ogive(.03,.028,.4,.0635,lo,.7),[2.98,.0635],[3.0,.058]],paint:[[0,.025,IRG],[.025,.05,GUN],[.05,.64,LGREY],[.86,.89,YEL],[1.14,1.165,BRN]],seam:[.4,.64,.8,1.1],noz:[.045,.02],
 fins:[[4,45,.205,.41,.585,.605,.6,{t:.008,m:GUN,hub:.7}],[4,45,.28,2.42,2.66,2.985,2.96,{t:.01,m:WHITE}]],hang:[.98,1.42,2.45],txt:[[1.2,160,3],[1.2,20,3],[1.7,160,2]],bolt:[[.41,8],[.65,8],[.81,8],[1.11,8]],win:[[.7,.75,0,.025,INK,4]],x:B=>rollerons(B,4,45,.28,2.9)}),
mk82:MK(2.21,.1365,{band:.055}),
// SM-1: like the SM-2 but shorter, with an ivory radome and dark fins
sm1:S(4.48,true,{m:WHITE,P:lo=>[[0,.012],[.02,.022],...ogive(.02,.022,.78,.1715,lo,.9),[4.4,.1715],[4.48,.16]],paint:[[0,.62,IVORY],[.62,.66,GUN],[1.3,1.38,YEL],[1.95,2.03,BRN],[3.86,3.93,RED]],seam:[.95,1.55,1.9],noz:[.1,.045],
 fins:[[4,45,.27,1.86,2.3,3.8,3.8,{t:.016,m:WHITE,root:1}],[4,45,.52,3.95,4.16,4.42,4.42,{t:.026,m:MGREY,hub:.55}]],race:[[0,1.0,3.9,.04,.012],[180,1.0,3.9,.04,.012]],win:[[1.02,1.22,45,.06,INK,4]],txt:[[1.4,155,4],[1.4,30,4]],bolt:[[.68,14],[.97,14],[1.57,14]]}),
// Harpoon: round nose, four big wings, flush scoop below, four smaller tail fins
harp:S(3.84,true,{lx:22,m:WHITE,P:lo=>[...dome(.05,.04,lo),...ogive(.04,.05,.6,.1715,lo),[3.45,.1715],[3.84,.135]],paint:[[0,.44,GREY],[.44,.47,GUN],[1.02,1.07,YEL],[3.45,3.48,LINE],[3.48,3.84,LGREY]],seam:[.95,1.5,2.0,2.95],noz:[.085,.045],
 fins:[[4,45,.455,1.72,2.03,2.33,2.36,{t:.02,m:LGREY,root:1}],[4,45,.38,3.5,3.63,3.78,3.78,{t:.017,m:LGREY,hub:.55}]],hang:[1.3,2.06],race:[[90,1.0,1.25,.04,.012],[0,.5,1.65,.03,.01],[180,.5,1.65,.03,.01]],win:[[1.15,1.4,-90,.12,LINE],[.7,.85,0,.08,LINE,2]],txt:[[1.12,155,4],[1.12,30,4],[2.5,155,3],[2.5,30,3]],bolt:[[.5,14],[.97,14],[2.02,14],[2.97,14]],x:B=>scoop(B,-90,2.4,3.2,.16,.045,{tail:.6})}),

// ---------------- China ----------------
// HJ-12: green tube, glass nose, four swept wings in the middle and four tail fins
hj12:S(1.25,true,{m:CNGREEN,P:lo=>[...dome(.056,.06,lo),[.065,.0675,1],[1.2,.0675],[1.25,.06]],paint:[[0,.06,TV],[.06,.09,GUN],[.38,.4,YEL],[1.08,1.095,BRN]],seam:[.24,.5,.8],noz:[.042,.018],
 fins:[[4,45,.165,.56,.67,.73,.76,{t:.006,m:OD,root:1}],[4,45,.155,1.1,1.16,1.215,1.2,{t:.006,m:OD,hub:.5}]],race:[[90,.52,1.08,.025,.008]],win:[[.11,.17,45,.03,OD,4]],txt:[[.27,155,3],[.27,25,3],[.84,155,2]],bolt:[[.25,8],[.51,8],[.81,8]],ink:pl(0xd8d6c0)}),
// FN-16: the four-sided glass pyramid on the nose gives the family away
fn16:S(1.6,true,{lx:12,m:CNGREEN,P:lo=>[[.045,.024],[.06,.029,1],[.12,.036,1],[1.54,.036],[1.6,.031]],paint:[[.045,.12,ALU],[.2,.34,GUN],[.46,.48,YEL],[.7,.72,BRN]],seam:[.34,.52,.69],noz:[.024,.011],fins:[[4,45,.088,.24,.262,.285,.285,{t:.0035,m:ALU,hub:.5}],[4,45,.098,1.46,1.51,1.565,1.55,{t:.004,m:GUN,root:1}]],txt:[[.54,155,2],[.54,25,2]],bolt:[[.345,6],[.53,6]],race:[[90,.36,.68,.012,.003]],
 x:B=>{const q=(s,w)=>[[w,0],[0,w],[-w,0],[0,-w]].map(a=>[a[0],a[1],B.H-s]);loft(B.g,[q(0,.003),q(.052,.03)],TV);if(!B.lo){for(let i=0;i<4;i++){const a=i*Math.PI/2,A=V(Math.cos(a)*.003,Math.sin(a)*.003,B.H),C=V(Math.cos(a)*.031,Math.sin(a)*.031,B.H-.052),M=new THREE.Mesh(new THREE.CylinderGeometry(.0013,.0013,A.distanceTo(C),5),GUN);M.position.copy(A).add(C).multiplyScalar(.5);M.quaternion.setFromUnitVectors(V(0,1,0),C.sub(A).normalize());B.g.add(M);}rev(B,[[.044,.024],[.045,.032,1],[.06,.032,1],[.0605,.028]],GUN);}}}),
// PCL-191 370 mm: long thick rocket, nose fins, flat tail fins
phl:S(7.4,true,{m:CNGREEN,P:lo=>[[0,.02],[.03,.035],...ogive(.03,.035,1.35,.185,lo,.7),[7.1,.185],[7.4,.165]],paint:[[0,.14,GUN],[1.35,1.4,LINE],[1.62,1.7,YEL],[3.02,3.08,BRN],[6.62,7.4,OD]],seam:[.82,2.2,3.0,5.0],noz:[.12,.055],
 fins:[[4,45,.36,.95,1.13,1.24,1.22,{t:.018,m:OD,hub:.55}],[4,45,.48,6.72,6.98,7.28,7.28,{t:.022,m:OD,hub:.6}]],race:[[90,1.42,6.6,.05,.018],[-90,1.42,6.6,.05,.018]],win:[[.86,.93,0,.05,LINE,4]],txt:[[1.9,155,4],[1.9,30,4],[3.4,155,4]],bolt:[[1.42,16],[2.22,16],[6.64,16]],ink:pl(0xd8d6c0)}),
// 750 mm ballistic missile: two-angle nose cone, thick body, four swept tail fins
fd480:S(8.2,true,{m:CNGREEN,P:lo=>[[0,.02],[.04,.05],[1.15,.2,1],[2.55,.375,1],[7.75,.375],[8.2,.36]],paint:[[0,.2,GUN],[1.13,1.17,LINE],[1.17,2.5,sk(0xb8bcae)],[2.62,2.72,YEL],[3.7,3.77,BRN],[7.3,8.2,OD]],seam:[2.55,3.6,5.6],noz:[.25,.11],
 fins:[[4,45,.78,7.2,7.72,8.12,8.12,{t:.038,m:OD,hub:.68}]],race:[[90,2.6,7.25,.08,.03],[-90,2.6,7.25,.08,.03]],win:[[1.35,1.7,0,.16,LINE],[1.37,1.68,0,.14,sk(0xb8bcae)],[2.9,3.3,0,.3,LINE],[2.915,3.285,0,.28,CNGREEN]],txt:[[2.9,150,4],[2.9,40,4],[4.0,150,4]],bolt:[[2.57,20],[3.63,20],[7.27,20]],ink:pl(0xd8d6c0)}),
// AKD-10: like a slimmer Hellfire: clear dome, small front fins, swept wings at the back
akd10:S(1.77,true,{m:sk(0xc6cac6),P:lo=>[...dome(.07,.085,lo),[.095,.075,1],[.17,.085,1],[1.74,.085],[1.77,.078]],paint:[[0,.085,gl(0x54402a)],[.085,.17,GUN],[.42,.44,YEL],[1.08,1.1,BRN]],seam:[.17,.38,.7,1.05],noz:[.045,.02],
 fins:[[4,45,.14,.27,.36,.38,.36,{t:.007,m:GUN,hub:.6}],[4,45,.19,1.16,1.42,1.66,1.68,{t:.011,m:LGREY,hinge:.82}]],hang:[.78,1.18],race:[[-90,.4,1.6,.03,.01]],txt:[[.46,155,3],[.46,25,3],[.74,155,2]],bolt:[[.18,8],[.39,8],[.71,8],[1.06,8]]}),
r90:S(1.9,true,{m:sk(0xb9beb6),P:lo=>[[0,.008],[.015,.016],[.07,.025,1],...ogive(.07,.026,.34,.045,lo,.8),[1.85,.045],[1.9,.04]],paint:[[0,.07,BRASS],[.07,.58,CNGREEN],[.4,.425,YEL],[1.68,1.7,BRN]],seam:[.46],noz:[.026,.012],wraps:[[4,45,.075,1.72,1.88,{sweep:.03,m:ALU}]],txt:[[.64,155,2],[.64,25,2],[1.1,155,2]],bolt:[[.59,6]]}),
// PL-10: glass dome, long narrow strakes that lead to large swept tail fins
pl10:S(3.0,true,{m:sk(0xc9cecf),P:lo=>[...dome(.055,.055,lo),[.065,.062,1],[.38,.08,1],[2.9,.08],[2.91,.084,1],[3.0,.084]],paint:[[0,.056,IRG],[.056,.075,GUN],[.92,.95,YEL],[1.3,1.33,BRN],[2.91,3.0,MGREY]],seam:[.38,.72,1.26,2.42],noz:[.06,.026],
 fins:[[4,45,.128,.84,1.05,2.36,2.4,{t:.009,m:LGREY,root:1}],[4,45,.255,2.47,2.72,2.88,2.85,{t:.014,m:LGREY,hub:.6}]],race:[[-90,.4,2.5,.03,.01]],hang:[1.1,1.75,2.35],win:[[.6,.66,0,.035,INK,4]],txt:[[1.36,170,3],[1.36,10,3],[.42,160,2]],bolt:[[.39,8],[.73,8],[1.27,8],[2.43,8]],x:B=>{if(!B.lo)each(B,4,0,g=>{cbox(g,.034,.005,.05,GUN,.04,0,-B.H+.02,.001);cbox(g,.014,.022,.05,GUN,.074,0,-B.H+.02,.002);});}}),
// PL-15: long, thin white radome, very low clipped wings half way, cropped tail fins
pl15:S(4.0,true,{m:sk(0xced2d2),P:lo=>[[0,.006],[.012,.014],...ogive(.012,.014,.72,.1015,lo,.9),[3.9,.1015],[4.0,.088]],paint:[[0,.04,GUN],[.04,.72,WHITE],[1.5,1.54,YEL],[2.45,2.485,BRN],[.72,.76,GUN]],seam:[1.05,1.42,2.4,3.42],noz:[.062,.028],
 fins:[[4,45,.2,1.86,2.24,2.5,2.56,{t:.012,m:LGREY,root:1}],[4,45,.235,3.5,3.64,3.84,3.8,{t:.016,m:LGREY,hub:.5}]],race:[[90,.8,3.45,.035,.01],[-90,1.5,3.45,.035,.01]],hang:[1.7,2.65],win:[[1.16,1.32,0,.04,INK,4]],txt:[[.8,160,3],[.8,20,3],[1.6,160,3],[1.6,20,3]],bolt:[[.78,12],[1.07,12],[1.44,12],[3.44,12]]}),
// LS-6: round bomb under a wing box with long wings that swing out
ls6:S(3.4,false,{lx:20,m:sk(0xc3c8c6),P:lo=>[...dome(.06,.05,lo),...ogive(.05,.06,.8,.19,lo),[2.5,.19],[3.4,.12]],paint:[[0,.12,MGREY],[.92,.97,YEL],[2.5,2.53,LINE],[2.53,3.4,LGREY]],seam:[.8,2.2],back:GUN,fins:[[4,45,.38,2.82,3.05,3.32,3.32,{t:.02,m:LGREY,hub:.55}]],txt:[[1.05,155,4],[1.05,25,4],[2.2,155,3]],bolt:[[.82,14],[2.54,14]],
 x:B=>{const w=MGREY;for(const s of[-1,1]){const o=[[s*.03,B.H-1.32],[s*1.28,B.H-1.86],[s*1.28,B.H-2.02],[s*.03,B.H-1.6]];if(B.lo)flat(B.g,o,.01,w).position.y=.235;else{wing(B.g,o,.034,.014,w,0,.235);cyl(B.g,.075,.075,.06,GUN,s*.075,.235,B.H-1.47,'y',18);const f=box(B.g,.62,.024,.008,LINE,s*.8,.236,B.H-1.83);f.rotation.y=s*.35;}}
  prism(B.g,[[B.H-.95,.17],[B.H-1.08,.255],[B.H-2.15,.255],[B.H-2.4,.17]],-.1,.1,w,B.lo?0:.018);if(B.lo)return;box(B.g,.16,.006,.006,LINE,0,.256,B.H-1.3);box(B.g,.16,.006,.006,LINE,0,.256,B.H-1.7);for(const s of[1.15,1.95])for(const e of[-.07,.07])cyl(B.g,.008,.008,.006,GUN,e,.257,B.H-s,'y',6);for(const s of[1.2,1.72])lug({...B,r:()=>.255},s,90,.9);patch(B,.3,.4,90,.06,INK);}}),
// 250 kg low-drag bomb: slim, with four swept fins
fab250c:S(2.35,false,{m:sk(0x8c948d),P:lo=>[[0,.016],[.03,.03,1],...ogive(.04,.035,.85,.1495,lo),[1.25,.1495],...(lo?[]:[[1.55,.135],[1.8,.108]]),[2.35,.045]],paint:[[0,.04,BRASS],[.32,.36,YEL],[.42,.44,YEL]],seam:[.85,1.72],fins:[[4,45,.215,1.72,2.08,2.33,2.3,{t:.011,m:sk(0x7b837d)}]],lug:[.92,1.17],txt:[[.86,155,3],[.86,25,3]],x:B=>{if(B.lo)return;each(B,4,45,g=>cbox(g,.02,.022,.5,sk(0x7b837d),B.r(2.05)+.004,0,B.H-2.04,.004));cyl(B.g,.012,.008,.03,GUN,0,0,B.H,'z',8);}}),
// LS-500J: laser seeker on a neck, front fins, broad tail wings
ls500:S(3.46,false,{m:sk(0xa7aeac),P:lo=>[[.0,.05],[.02,.062],[.12,.066,1],[.15,.045,1],[.24,.05,1],[.27,.075,1],[.62,.085,1],...ogive(.64,.09,1.15,.19,lo),[2.45,.19],[2.75,.165,1],[3.46,.15]],paint:[[0,.27,BLACK],[.02,.12,GUN],[.27,.64,OLIVE],[1.22,1.27,YEL],[2.75,3.46,OLIVE]],seam:[1.15,2.45,2.95],back:GUN,lug:[1.55,1.906],lk:1.3,
 fins:[[4,45,.27,.36,.53,.6,.58,{t:.012,m:GUN,hub:.55}],[4,45,.52,2.74,3.08,3.42,3.42,{t:.02,m:GUN,root:1}]],txt:[[1.35,155,4],[1.35,25,4],[2.1,155,3]],bolt:[[.65,10],[1.17,14],[2.76,14]],
 x:B=>{if(B.lo)return;rev(B,[[.0,.05],[-.004,.03],[-.006,0]],gl(0x5a3c20));rev(B,[[.03,.066],[.03,.078,1],[.11,.078,1],[.11,.066]],STEEL);each(B,4,0,g=>box(g,.014,.006,.08,STEEL,.07,0,B.H-.07));}}),
// YJ-12: long needle nose, four square intakes that run back as ducts, clipped wings
yj12:S(6.3,true,{lx:56,m:WHITE,P:lo=>[[0,.015],[.03,.035],...ogive(.03,.035,2.3,.34,lo,.75),[5.7,.34],[6.3,.29]],paint:[[0,.62,MGREY],[.62,.66,GUN],[2.36,2.43,YEL],[5.35,5.4,LINE],[5.7,6.3,LGREY]],seam:[1.3,2.3],noz:[.2,.12],
 fins:[[4,0,.95,3.5,4.3,4.72,4.75,{t:.034,m:LGREY,root:1}],[4,0,.76,5.42,5.78,6.12,6.08,{t:.028,m:LGREY,hub:.6}]],win:[[.9,1.15,0,.12,LINE,4],[1.5,2.0,90,.2,LINE],[1.52,1.98,90,.18,WHITE]],txt:[[1.4,155,4],[1.4,25,4],[2.5,170,4]],bolt:[[1.33,14],[2.33,18]],
 x:B=>{for(const a of[45,135,225,315]){const g=scoop(B,a,2.5,5.9,.28,.22,{two:1,rake:-.2,tail:.18,low:.4,m:LGREY,round:.12});if(B.lo)continue;for(const s of[3.2,4.1,5.0])box(g,.305,.006,.012,LINE,0,.561,B.H-s);}}}),
// CJ-10: sharper nose than the Tomahawk, white, straight wings and a belly scoop
cj10:S(6.2,true,{lx:22,m:WHITE,P:lo=>[...dome(.05,.04,lo),...ogive(.04,.05,1.05,.26,lo,.95),[5.55,.26],[6.2,.18]],paint:[[0,.5,GREY],[.5,.53,GUN],[1.35,1.4,YEL],[5.2,5.25,RED],[5.55,5.58,LINE]],seam:[1.05,2.0,3.5,4.6],noz:[.12,.065],
 fins:[[2,0,1.3,2.72,2.86,3.1,3.18,{t:.036,r0:.1,m:LGREY,hinge:.72}],[4,45,.5,5.45,5.68,5.95,5.92,{t:.022,m:LGREY,hub:.6}]],race:[[90,1.1,5.4,.07,.022]],win:[[1.55,1.85,-90,.2,INK],[1.565,1.835,-90,.18,LGREY],[2.62,3.25,0,.1,INK,2]],txt:[[1.6,150,4],[1.6,30,4],[3.7,150,4],[3.7,30,4]],bolt:[[1.07,16],[2.02,16],[4.62,16]],x:B=>{scoop(B,-90,3.75,5.2,.32,.17,{tail:.4,rake:.05,round:.2});}}),
// HQ-9 family: no wings, cone and four tail fins; the naval one is white
hhq9:wingless(6.8,.235,1.75,{m:WHITE,paint:[[0,.07,GUN],[.07,1.2,LGREY],[1.75,1.8,GUN],[2.1,2.17,YEL],[2.95,3.0,BRN],[6.0,6.06,RED]],seam:[1.2,2.02,2.9,4.6],fins:[[4,45,.56,6.12,6.4,6.66,6.62,{t:.03,m:LGREY,hub:.55}]],race:[[90,1.82,6.0,.06,.02],[-90,1.82,6.0,.06,.02]],win:[[1.35,1.6,45,.07,INK,4],[2.3,2.55,0,.18,LINE],[2.312,2.538,0,.165,WHITE]],txt:[[2.35,155,4],[2.35,40,4],[3.2,155,4]],bolt:[[1.83,16],[2.92,16],[6.09,16]]}),
hq9:wingless(6.8,.235,1.75,{m:CNGREEN,paint:[[0,.07,GUN],[.07,1.2,SAND],[1.75,1.8,GUN],[2.1,2.17,YEL],[2.95,3.0,BRN]],seam:[1.2,2.02,2.9,4.6,6.05],fins:[[4,45,.56,6.12,6.4,6.66,6.62,{t:.03,m:OD,hub:.55}]],race:[[90,1.82,6.0,.06,.02],[-90,1.82,6.0,.06,.02]],win:[[1.35,1.6,45,.07,INK,4],[2.3,2.55,0,.18,LINE],[2.312,2.538,0,.165,CNGREEN]],txt:[[2.35,155,4],[2.35,40,4],[3.2,155,4]],bolt:[[1.83,16],[2.92,16],[6.09,16]],ink:pl(0xd8d6c0)}),
// HQ-16: long thin wings half the length of the body, control fins right behind
hq16:S(5.2,true,{m:sk(0xd4d6cc),P:lo=>[[0,.012],[.02,.022],...ogive(.02,.022,.95,.17,lo,.85),[5.05,.17],[5.2,.155]],paint:[[0,.75,IVORY],[.75,.79,GUN],[1.4,1.46,YEL],[2.3,2.36,BRN]],seam:[1.15,1.75,2.25],noz:[.1,.045],fins:[[4,45,.33,2.15,3.25,4.3,4.3,{t:.018,m:LGREY,root:1}],[4,45,.42,4.48,4.72,4.98,4.92,{t:.024,m:LGREY,hub:.55}]],race:[[90,1.2,4.45,.045,.014]],win:[[1.22,1.36,0,.06,INK,4]],txt:[[1.52,155,4],[1.52,30,4],[1.85,155,3]],bolt:[[.81,14],[1.17,14],[1.77,14],[4.4,14]]}),
rpg69:RPG({m:CNGREEN,r:.0425,cone:.19,L:.92,band:BRASS}),
r122c:RKT(2.87,.061,{m:CNGREEN,nl:.42,ok:.75,paint:[[0,.04,BRASS],[.03,.72,SAND],[.5,.53,YEL],[1.7,1.73,BRN]],seam:[.42,1.75],wraps:[[4,45,.085,2.62,2.86,{sweep:.03,m:GUN}]],txt:[[.8,155,3],[.8,25,3],[1.9,155,2]],bolt:[[.73,8],[1.76,8]],ink:pl(0xd8d6c0),x:B=>{if(!B.lo)each(B,6,0,g=>cyl(g,.012,.01,.012,SOOT,.028,0,-B.H-.004,'z',8));}}),
// HJ-8: ogive nose with a probe, large folding wings close to the tail
hj8:S(.98,true,{m:sk(0xa9ae9d),P:lo=>[[0,.007],[.008,.012],[.1,.012,1],[.105,.02,1],...ogive(.105,.021,.3,.059,lo),[.95,.059],[.98,.053]],paint:[[0,.105,BRASS],[.105,.3,OLIVE],[.36,.378,YEL],[.62,.635,BRN]],seam:[.3,.44,.6,.85],back:BLACK,noz:[.02,.012],fins:[[4,45,.16,.68,.79,.93,.93,{t:.005,m:OLIVE,root:1}]],txt:[[.46,155,3],[.46,25,3]],bolt:[[.31,8],[.45,8],[.86,8]],x:B=>{if(!B.lo)each(B,2,0,g=>{cyl(g,.014,.011,.03,GUN,.06,0,B.H-.64,'x',12).rotation.y=.5;cyl(g,.012,.012,.02,gl(0xb03a1a),.035,0,-B.H-.006,'z',10);});}}),
r57:SR(.9,.0285,{m:sk(0xb9beb6),wm:CNGREEN,n:4,span:.105}),
// PL-5: Sidewinder shape with plain triangular nose fins and slimmer tail wings
pl5:S(2.9,true,{m:WHITE,P:lo=>[...dome(.03,.034,lo),[.045,.036,1],...ogive(.045,.036,.36,.0635,lo,.6),[2.88,.0635],[2.9,.058]],paint:[[0,.035,IRG],[.035,.06,GUN],[.84,.87,RED],[1.12,1.145,BRN]],seam:[.36,.68,.8,1.08],noz:[.045,.02],fins:[[4,45,.225,.36,.655,.665,.66,{t:.008,m:LGREY,hub:.75}],[4,45,.31,2.3,2.7,2.84,2.8,{t:.01,m:WHITE}]],hang:[.95,1.4,2.35],win:[[.71,.76,0,.03,INK,4]],txt:[[1.2,160,3],[1.2,20,3]],bolt:[[.37,8],[.69,8],[.81,8],[1.09,8]],x:B=>rollerons(B,4,45,.31,2.76,.9)}),
b250:FAB(1.95,.15,sk(0x6d766c),{ring:1.16,a0:0,r0:.86,paint:[[.3,.33,YEL]],ink:pl(0xcfd2c4)}),
// HY-2 Silkworm: a small aeroplane: round nose, delta wings, three tail fins
hy2:STYX(7.0,.38,{m:sk(0xcdd3cf),span:1.2,nm:sk(0x8f9a95),wm:sk(0xbfc6c2),band:RED,belly:1}),
// HHQ-7: small, sharp, four nose fins and four tail wings
hhq7:S(2.93,true,{m:WHITE,P:lo=>[[0,.006],[.012,.014],...ogive(.012,.014,.42,.078,lo,.7),[2.85,.078],[2.93,.07]],paint:[[0,.26,MGREY],[.26,.28,GUN],[1.0,1.04,YEL],[1.32,1.35,BRN],[2.18,2.21,RED]],seam:[.62,.95,1.28],noz:[.05,.022],fins:[[4,45,.2,.42,.55,.6,.58,{t:.009,m:MGREY,hub:.6}],[4,45,.275,2.36,2.6,2.86,2.86,{t:.012,m:LGREY,root:1}]],race:[[90,.65,2.3,.03,.01],[-90,.65,2.3,.03,.01]],win:[[.7,.8,0,.035,INK,4]],txt:[[1.42,155,3],[1.42,25,3]],bolt:[[.64,8],[.97,8],[1.3,8],[2.24,8]]}),

// ---------------- Russia ----------------
// Kornet: folding fins on the blunt nose, nozzles in the side of the body, large rear wings
kornet:S(1.2,true,{m:RUGREEN,P:lo=>[[0,.024],[.012,.03],[.06,.034,1],...ogive(.06,.04,.24,.076,lo),[1.13,.076],[1.2,.064]],paint:[[0,.06,GUN],[.06,.2,OD],[.42,.44,YEL],[.7,.715,BRN]],seam:[.24,.45,.68,.94],back:BLACK,
 fins:[[2,0,.16,.1,.14,.185,.18,{t:.006,m:GUN,hub:.5}],[4,45,.23,.98,1.03,1.15,1.15,{t:.005,m:GUN,root:1}]],txt:[[.47,155,3],[.47,25,3]],bolt:[[.25,8],[.46,8],[.69,8],[.95,8]],ink:pl(0xd2d0b4),
 x:B=>{if(B.lo)return;each(B,2,90,g=>{cyl(g,.027,.02,.045,GUN,.07,0,B.H-.78,'x',14).rotation.y=.55;cyl(g,.019,.019,.006,SOOT,.09,0,B.H-.792,'x',12).rotation.y=.55;});cyl(B.g,.03,.03,.02,GUN,0,0,-B.H,'z',16);cyl(B.g,.022,.022,.006,gl(0x30505c),0,0,-B.H-.011,'z',14);}}),
// Refleks: short and fat, air inlet in the nose tip, two nose fins, five tail fins
refl:S(.69,true,{open:1,m:sk(0x8f9684),P:lo=>[[0,.018],[.006,.024],...ogive(.006,.024,.17,.0625,lo,.8),[.6,.0625],[.69,.05]],paint:[[0,.05,GUN],[.05,.17,OLIVE],[.245,.26,YEL],[.42,.433,BRN]],seam:[.17,.29,.4],noz:[.03,.016],fins:[[2,0,.125,.1,.135,.165,.165,{t:.005,m:GUN,hub:.55}],[5,90,.13,.6,.635,.68,.675,{t:.004,m:GUN,root:1}]],txt:[[.3,155,3],[.3,25,3]],bolt:[[.18,8],[.41,8]],
 x:B=>{if(B.lo)return;rev(B,[[.0,.018],[-.001,.012],[.02,.008],[.02,0]],SOOT);each(B,4,45,g=>{cyl(g,.012,.009,.02,GUN,.056,0,B.H-.5,'x',12).rotation.y=.6;cyl(g,.009,.009,.004,SOOT,.0665,0,B.H-.507,'x',10).rotation.y=.6;});}}),
// 57E6: thin dart in front of a booster that is twice as thick
p57:S(3.2,true,{m:RUGREEN,P:lo=>[[0,.004],[.01,.008],...ogive(.01,.008,.3,.038,lo,.6),[.31,.045,1],[1.2,.045,1],[1.3,.052,1],[1.45,.085,1],[3.12,.085],[3.2,.075]],paint:[[0,.31,STEEL],[.31,1.2,sk(0xa9ad9c)],[.52,.54,YEL],[1.2,1.45,GUN],[1.62,1.65,BRN]],seam:[.72,1.05,2.2],noz:[.055,.025],
 fins:[[4,45,.085,.36,.42,.45,.44,{t:.005,m:GUN,hub:.5}],[4,45,.1,1.0,1.08,1.17,1.17,{t:.005,m:GUN,root:1}],[4,45,.21,2.82,2.98,3.16,3.16,{t:.01,m:OD,root:1}]],race:[[90,1.5,2.8,.03,.01]],txt:[[1.75,155,3],[1.75,25,3],[.76,155,2]],bolt:[[1.46,10],[2.22,10],[3.1,10]],ink:pl(0xd2d0b4)}),
// 9M55 300 mm: long pointed nose, six curved tail fins
tornado:RKT(7.6,.15,{m:RUGREEN,nl:1.25,ok:.7,paint:[[0,.075,ALU],[1.9,1.95,YEL],[3.25,3.3,BRN],[1.25,1.29,LINE],[.075,1.25,OLIVE]],seam:[.7,2.35,3.2,5.4],wraps:[[6,0,.2,7.05,7.55,{sweep:.1,m:GUN}]],fins:[[4,45,.215,.8,.9,.97,.96,{t:.012,m:GUN,hub:.55}]],race:[[-90,3.3,7.0,.04,.013]],win:[[.55,.62,0,.05,LINE,4]],txt:[[1.4,155,4],[1.4,30,4],[3.6,155,4]],bolt:[[1.31,14],[2.37,14],[7.0,14]],ink:pl(0xd2d0b4)}),
// Iskander-M: smooth, without steps, the cone takes almost half the length
isk:S(7.3,true,{m:pl(0x59644c),P:lo=>[[0,.03],[.04,.06],...ogive(.04,.06,3.2,.43,lo,.55),[3.2,.43],[6.3,.46],[7.0,.455],[7.3,.43]],paint:[[0,.24,BLACK],[1.42,1.46,LINE],[6.55,7.3,OD]],seam:[.8,2.4,3.25,4.8,6.2],noz:[.27,.13],
 fins:[[4,45,.75,6.6,6.92,7.2,7.2,{t:.04,m:OD,hub:.55}]],race:[[90,3.0,6.45,.09,.03],[-90,3.0,6.45,.09,.03]],win:[[1.7,2.1,0,.22,LINE],[1.72,2.08,0,.2,pl(0x59644c)],[1.7,2.1,180,.22,LINE],[1.72,2.08,180,.2,pl(0x59644c)],[6.4,6.46,0,.09,INK,6]],txt:[[3.5,150,4],[3.5,40,4],[5.0,150,4]],bolt:[[2.43,18],[3.28,20],[4.83,20],[6.23,20]],ink:pl(0xd2d0b4),
 x:B=>{if(!B.lo)each(B,4,45,g=>{cbox(g,.05,.13,.16,GUN,.25,0,-B.H+.0,.02);});}}),
// Vikhr: very long and thin, folding nose fins, curved wings at the back
vikhr:S(2.8,true,{m:sk(0x8f9584),P:lo=>[[0,.012],[.015,.02],[.08,.026,1],...ogive(.08,.03,.46,.065,lo,.75),[1.42,.065],[1.46,.0625,1],[2.74,.0625],[2.8,.054]],paint:[[0,.08,GUN],[.08,.46,OLIVE],[.62,.65,YEL],[1.42,1.46,GUN],[1.5,1.52,BRN]],seam:[.46,.95,2.1],noz:[.036,.018],fins:[[4,0,.13,.3,.36,.4,.4,{t:.006,m:GUN,hub:.5}]],wraps:[[4,45,.12,2.36,2.72,{sweep:.12,m:GUN}]],txt:[[.7,155,3],[.7,25,3],[1.6,155,2]],bolt:[[.47,8],[.97,8],[2.12,8]],x:B=>{if(!B.lo)cyl(B.g,.014,.014,.012,gl(0x30505c),0,0,-B.H-.004,'z',12);}}),
s8:SR(1.57,.04,{m:sk(0x9ba39a),wm:OLIVE,n:6,span:.19,blunt:1}),
// R-73/74: vanes, then rudders, then tail wings with ailerons: three rows of fins at once
r74:S(2.93,true,{m:sk(0xd3d7d5),P:lo=>[...dome(.032,.035,lo),[.045,.04,1],...ogive(.045,.04,.48,.085,lo,.55),[2.82,.085],[2.93,.08]],paint:[[0,.035,IRG],[.035,.06,GUN],[.98,1.01,YEL],[1.32,1.35,BRN],[2.82,2.93,GUN]],seam:[.48,.76,.93,1.28,2.34],noz:[.055,.026],
 fins:[[4,45,.115,.27,.36,.39,.39,{t:.006,m:GUN,r0:.05}],[4,45,.19,.5,.655,.735,.73,{t:.01,m:LGREY,hub:.6}],[4,45,.255,2.38,2.62,2.8,2.78,{t:.013,m:LGREY,hinge:.7}]],race:[[90,.78,2.5,.03,.01],[-90,.78,2.5,.03,.01]],hang:[1.1,1.7,2.3],win:[[.82,.88,0,.03,INK,4]],txt:[[1.38,160,3],[1.38,20,3],[1.05,20,2]],bolt:[[.49,8],[.77,8],[.95,8],[1.3,8],[2.35,8]],
 x:B=>{if(B.lo)return;each(B,4,0,g=>{cbox(g,.03,.02,.012,GUN,.05,.0,-B.H-.004,.003);cyl(g,.006,.006,.05,GUN,.062,0,-B.H+.0,'z',6);});each(B,4,45,g=>cbox(g,.02,.026,.09,LGREY,B.r(.45)+.004,0,B.H-.45,.004));}}),
// R-77: long low wings and the famous grid fins
r77:S(3.6,true,{m:sk(0xced2d0),P:lo=>[[0,.007],[.014,.018],...ogive(.014,.018,.62,.1,lo),[3.52,.1],[3.6,.088]],paint:[[0,.04,GUN],[.04,.46,WHITE],[.46,.48,GUN],[1.2,1.235,YEL],[1.72,1.75,BRN]],seam:[.8,1.15,1.68,3.2],noz:[.06,.028],fins:[[4,45,.195,1.6,1.74,2.62,2.68,{t:.012,m:LGREY,root:1}]],race:[[90,.5,3.2,.035,.01]],hang:[1.42],lx:48,win:[[.95,1.07,0,.045,INK,4]],txt:[[1.28,160,3],[1.28,20,3]],bolt:[[.5,8]],x:B=>lattice(B,4,45,.115,.36,.235,.055,3.36,GRID,5)}),
// KAB-500S: smooth nose with satellite aerials, small nose fins, long wings along the back half
kab500:S(3.0,false,{m:sk(0xb9beb4),P:lo=>[...dome(.09,.06,lo),...ogive(.06,.09,.62,.2,lo),[2.5,.2],[2.62,.185,1],[3.0,.17]],paint:[[0,.32,IVORY],[.32,.345,GUN],[.78,.83,YEL],[2.62,3.0,MGREY]],seam:[.62,1.15,2.1],back:GUN,lug:[1.38,1.63],lk:1.3,
 fins:[[4,45,.3,.4,.52,.6,.6,{t:.014,m:MGREY,root:1}],[4,45,.375,1.75,2.15,2.86,2.86,{t:.02,m:MGREY,hinge:.8,root:1}]],win:[[.12,.2,45,.07,MGREY,4],[2.68,2.78,90,.1,INK]],race:[[0,.65,1.7,.05,.016],[180,.65,1.7,.05,.016]],txt:[[.88,155,4],[.88,25,4],[1.2,155,3]],bolt:[[.64,14],[1.17,14],[2.64,14]]}),
// FAB-500 M-62: long and pointed, with four swept fins
fab500:S(2.47,false,{m:sk(0x87918b),P:lo=>[[0,.024],[.03,.034],[.05,.036,1],...ogive(.06,.05,.92,.2,lo),[1.38,.2],...(lo?[]:[[1.62,.186],[1.88,.152]]),[2.35,.075],[2.47,.06]],paint:[[0,.055,BRASS],[.36,.4,YEL],[.92,.925,LINE],[1.84,1.85,LINE]],seam:[1.38],lug:[1.0,1.25],lk:1.4,fins:[[4,45,.285,1.8,2.15,2.44,2.4,{t:.014,m:sk(0x767f7a)}]],txt:[[.95,155,4],[.95,25,4]],x:B=>{if(B.lo)return;each(B,4,45,g=>cbox(g,.026,.03,.52,sk(0x767f7a),B.r(2.12)+.006,0,B.H-2.12,.005));cyl(B.g,.018,.012,.05,GUN,0,0,B.H,'z',10);patch(B,1.09,1.16,90,.08,GUN);}}),
// FAB-3000 with glide kit: blunt monster under a wing box, V tail on a frame
fab3000:FAB(3.6,.41,sk(0x7a837c),{lug:[],ring:1.0,r0:.86,lx:28,paint:[[.75,.82,YEL]],ink:pl(0xcfd2c4),
 x:B=>{const m=sk(0xa9aca4),lo=B.lo,y=.5;prism(B.g,[[B.H-.55,.4],[B.H-.72,.56],[B.H-1.95,.58],[B.H-2.35,.4]],-.17,.17,m,lo?0:.025);
  for(const s of[-1,1]){const o=[[s*.05,B.H-1.0],[s*1.65,B.H-1.36],[s*1.65,B.H-1.62],[s*.05,B.H-1.5]];if(lo)flat(B.g,o,.015,m).position.y=y;else{wing(B.g,o,.06,.025,m,0,y);const f=box(B.g,.8,.045,.01,LINE,s*1.1,y,B.H-1.49);f.rotation.y=s*.12;cyl(B.g,.12,.12,.1,GUN,s*.1,y,B.H-1.25,'y',18);}
   // tail frame with two fins
   const g=grp(B.g,s*.3,.35,B.H-3.3);g.rotation.z=s>0?.75:Math.PI-.75;const q=[[0,.22],[.55,-.08],[.55,-.28],[0,-.26]];if(lo)flat(g,q,.01,m);else{wing(g,q,.03,.014,m);const b=cbox(B.g,.07,.07,1.35,m,s*.28,.36,B.H-2.72,.012);b.rotation.y=-s*.03;}}
  if(lo)return;for(const s of[1.0,2.2]){rev(B,[[s,.412],[s,.424,1],[s+.07,.424,1],[s+.07,.412]],GUN);}cbox(B.g,.24,.16,.35,GUN,0,.42,B.H-2.95,.025);for(const s of[.95,1.72]){const q=lug({...B,r:()=>.575},s,90,2);}for(const s of[.8,1.9])for(const e of[-.12,.12])cyl(B.g,.014,.014,.01,GUN,e,.576,B.H-s,'y',8);box(B.g,.3,.006,.008,LINE,0,.572,B.H-1.45);}}),
// Kh-32 / Kh-22: size of a small fighter: white radome, big delta wings, swept tail, two-chamber rocket engine
kh32:S(11.6,true,{lx:32,m:sk(0xc5cac8),P:lo=>[[0,.03],[.05,.07],...ogive(.05,.07,2.7,.46,lo,.9),[10.3,.46],[11.1,.42],[11.3,.37]],paint:[[0,.16,GUN],[.16,1.9,WHITE],[1.9,1.95,GUN],[10.3,10.35,LINE],[10.35,11.3,MGREY]],seam:[2.7,4.1,6.2,8.2],back:GUN,
 fins:[[2,0,1.5,4.3,7.15,7.75,7.95,{t:.11,m:sk(0xb4bab8),hinge:.85,r0:.25}],[2,0,1.18,9.35,10.5,10.95,10.85,{t:.07,m:sk(0xb4bab8),r0:.2,hub:.6}],[1,90,1.3,9.0,10.35,10.85,10.8,{t:.07,m:sk(0xb4bab8),r0:.2,hinge:.75}],[1,-90,.95,9.7,10.45,10.85,10.8,{t:.06,m:sk(0xb4bab8),r0:.2}]],race:[[90,2.75,9.3,.2,.08],[-90,3.0,10.3,.24,.1],[25,8.1,10.3,.07,.03],[155,8.1,10.3,.07,.03]],
 win:[[2.9,3.5,-90,.4,LINE],[2.05,2.5,0,.3,LINE],[2.07,2.48,0,.27,sk(0xc5cac8)],[2.05,2.5,180,.3,LINE],[2.07,2.48,180,.27,sk(0xc5cac8)]],txt:[[3.0,155,4],[3.0,25,4],[8.4,155,4]],bolt:[[1.97,20],[2.73,22],[8.22,22]],x:B=>{nozzle(B,11.3,.17,.07,.3,{y:.17});nozzle(B,11.3,.12,.05,.22,{y:-.18});if(!B.lo)for(const s of[-1,1])cyl(B.g,.03,.03,.16,GUN,s*.22,.0,B.H-11.35,'z',8);}}),
// Kalibr: sharp dark nose, tapered wings half way, scoop below
kalibr:S(6.2,true,{lx:22,m:sk(0xd6d9d4),P:lo=>[[0,.02],[.02,.04],...ogive(.02,.04,1.15,.2665,lo,.8),[5.5,.2665],[6.2,.19]],paint:[[0,.42,MGREY],[.42,.45,GUN],[1.15,1.18,LINE],[1.4,1.45,YEL],[5.18,5.3,RED],[5.5,6.2,MGREY]],seam:[2.1,3.4,4.5],noz:[.125,.07],
 fins:[[2,0,1.54,2.7,2.86,3.12,3.26,{t:.036,r0:.1,m:LGREY,hinge:.72}],[4,45,.52,5.55,5.82,6.08,6.05,{t:.024,m:MGREY,hub:.6}]],race:[[90,1.2,5.45,.08,.025],[60,3.4,5.4,.04,.015]],win:[[1.6,2.0,-90,.25,LINE],[1.615,1.985,-90,.225,LGREY],[2.6,3.3,0,.1,INK,2]],txt:[[1.6,150,4],[1.6,30,4],[3.6,150,4]],bolt:[[1.2,16],[2.12,16],[4.52,16],[5.52,16]],x:B=>scoop(B,-90,3.7,5.0,.26,.15,{tail:.35,rake:.16,round:.45})}),
// 9M96: canards in front, thin body, big folding tail wings
redut:S(4.75,true,{m:sk(0xc8ccc4),P:lo=>[[0,.008],[.015,.018],...ogive(.015,.018,.78,.12,lo,.85),[4.62,.12],[4.75,.108]],paint:[[0,.55,IVORY],[.55,.57,GUN],[1.72,1.76,YEL],[2.2,2.24,BRN],[4.12,4.16,RED]],seam:[.78,1.24,1.65,2.15],noz:[.075,.035],fins:[[4,45,.24,.92,1.08,1.17,1.15,{t:.014,m:MGREY,hub:.6}],[4,45,.42,4.2,4.42,4.64,4.62,{t:.018,m:MGREY,root:1}]],race:[[90,1.28,4.1,.04,.014],[-90,1.28,4.1,.04,.014]],win:[[1.36,1.52,45,.05,INK,4]],txt:[[1.82,155,4],[1.82,30,4],[2.5,155,3]],bolt:[[.8,12],[1.26,12],[1.67,12],[4.18,12]],
 x:B=>{if(!B.lo)for(let i=0;i<24;i++)patch(B,1.56,1.6,i*15,.014,SOOT,1.4,1);}}),
// 48N6: thick, plain, four small fins right at the tail
s400m:wingless(7.5,.26,1.7,{m:pl(0x6b7657),paint:[[0,.08,GUN],[.08,1.15,IVORY],[1.15,1.19,GUN],[2.02,2.08,YEL],[3.02,3.08,BRN]],seam:[1.7,2.5,2.95,5.1,6.7],fins:[[4,45,.52,6.86,7.08,7.4,7.4,{t:.036,m:OD,hub:.5}]],race:[[90,1.75,6.8,.07,.024],[-90,1.75,6.8,.07,.024],[0,3.0,6.8,.04,.012],[180,3.0,6.8,.04,.012]],win:[[1.3,1.55,45,.08,INK,4],[2.15,2.42,0,.2,LINE],[2.165,2.405,0,.18,pl(0x6b7657)]],txt:[[2.15,155,4],[2.15,40,4],[3.3,155,4],[5.3,155,3]],bolt:[[1.73,18],[2.98,18],[6.73,18]],ink:pl(0xd2d0b4)}),
// 9M331 Tor: canards just behind the nose, rotating tail wings, gas jets for the turn-over
tor:S(2.9,true,{m:sk(0xa3aa9a),P:lo=>[[0,.012],[.015,.024],...ogive(.015,.024,.5,.1175,lo,.8),[2.78,.1175],[2.9,.1]],paint:[[0,.12,GUN],[.12,.5,OLIVE],[.92,.955,YEL],[1.35,1.38,BRN],[2.3,2.33,LINE]],seam:[.5,.78,1.3],noz:[.065,.03],fins:[[4,45,.27,.52,.65,.735,.735,{t:.014,m:MGREY,hub:.55}],[4,45,.325,2.36,2.55,2.8,2.8,{t:.016,m:MGREY,root:1}]],race:[[90,.82,2.28,.04,.014],[-90,.82,2.28,.04,.014]],win:[[1.02,1.16,0,.055,INK,4],[.4,.44,0,.03,SOOT,4]],txt:[[1.45,155,3],[1.45,30,3]],bolt:[[.8,12],[1.32,12],[2.34,12]]}),
rpg7:RPG({m:OLIVE,r:.0465,cone:.21,L:.93,band:ALU}),
grad:RKT(2.87,.061,{m:RUGREEN,nl:.5,ok:.95,paint:[[0,.035,BRASS],[.63,.66,YEL],[.66,1.12,OD],[1.78,1.81,BRN]],seam:[.5,.66,1.8],wraps:[[4,45,.085,2.6,2.86,{sweep:.0,m:GUN}]],txt:[[1.2,155,3],[1.2,25,3],[2.0,155,2]],bolt:[[.67,8],[1.82,8]],ink:pl(0xd2d0b4),x:B=>{if(!B.lo)each(B,6,0,g=>cyl(g,.012,.01,.012,SOOT,.028,0,-B.H-.004,'z',8));}}),
// Shturm: two folding nose fins, curved wings at the back
shturm:S(1.83,true,{m:sk(0xa4aa98),P:lo=>[[0,.022],[.01,.028],[.05,.032,1],...ogive(.05,.034,.3,.065,lo),[1.76,.065],[1.83,.056]],paint:[[0,.05,GUN],[.05,.3,RUGREEN],[.5,.52,YEL],[.84,.86,BRN]],seam:[.3,.56,.82,1.3],noz:[.034,.016],fins:[[2,0,.14,.17,.215,.25,.25,{t:.006,m:GUN,hub:.5}]],wraps:[[4,45,.12,1.4,1.74,{sweep:.08,m:RUGREEN}]],txt:[[.6,155,3],[.6,25,3],[.95,155,2]],bolt:[[.31,8],[.58,8],[.83,8],[1.32,8]],x:B=>{if(!B.lo)each(B,2,0,g=>cyl(g,.008,.008,.014,gl(0xb03a1a),.046,0,-B.H-.004,'z',10));}}),
s5:SR(.9,.0285,{m:sk(0x9ba39a),wm:OLIVE,n:8,span:.115}),
// R-13M: grey Sidewinder copy with clipped nose fins, tiny fixed vanes and broad tail wings
r13:S(2.83,true,{m:sk(0xb4bbb8),P:lo=>[...dome(.03,.03,lo),[.04,.035,1],[.36,.0635,1],[2.81,.0635],[2.83,.058]],paint:[[0,.031,IRG],[.031,.055,GUN],[.055,.36,sk(0x99a19e)],[.82,.85,RED],[1.1,1.125,BRN]],seam:[.36,.62,.78,1.06],noz:[.045,.02],fins:[[4,45,.075,.2,.25,.27,.27,{t:.004,m:GUN}],[4,45,.235,.4,.54,.6,.575,{t:.009,m:sk(0x99a19e),hub:.65}],[4,45,.315,2.3,2.52,2.8,2.8,{t:.01}]],hang:[.95,1.4,2.32],win:[[.67,.72,0,.03,INK,4]],txt:[[1.18,160,3],[1.18,20,3]],bolt:[[.37,8],[.63,8],[.79,8],[1.07,8]],x:B=>rollerons(B,4,45,.315,2.72)}),
f250:FAB(1.5,.1625,sk(0x7f8983),{r0:.84,paint:[[.24,.27,YEL]],ink:pl(0xcfd2c4)}),
// P-15 Termit: rounder and shorter than the HY-2, sea green
p15:STYX(5.8,.38,{m:sk(0x8d9c93),span:1.2,nm:sk(0x5f6b65),wm:sk(0x7f8e85),band:YEL}),
// V-600 second stage: nose fins, waist, huge clipped-delta wings
volna:S(4.1,true,{m:sk(0xc9cdc6),P:lo=>[[0,.01],[.015,.02],...ogive(.015,.02,.85,.15,lo,.8),[1.45,.15],[1.62,.1875,1],[3.95,.1875],[4.1,.15]],paint:[[0,.42,IVORY],[.42,.44,GUN],[1.45,1.62,MGREY],[1.95,2.0,YEL],[2.6,2.64,BRN],[3.95,4.1,GUN]],seam:[.85,1.2,2.55],noz:[.12,.055],fins:[[4,45,.33,.52,.78,.86,.84,{t:.014,m:MGREY,hub:.6}],[4,45,.62,2.35,3.05,3.78,3.82,{t:.026,m:sk(0xb8bdb6),hinge:.86,root:1}]],race:[[90,1.65,3.9,.05,.018],[-90,1.65,3.9,.05,.018]],win:[[.95,1.12,0,.06,INK,4]],txt:[[1.68,160,3],[1.68,20,3],[2.1,170,3]],bolt:[[.87,12],[1.22,12],[1.64,16],[2.57,16]]}),

// ---------------- shared ----------------
// generic interceptor: dark motor, white kill vehicle with a side window
icpt:S(4.5,true,{m:sk(0x5b666e),P:lo=>[[0,.01],[.02,.022],[.5,.075,1],[.95,.11,1],[1.62,.11,1],[1.76,.135,1],[4.38,.135],[4.5,.12]],paint:[[0,1.62,WHITE],[1.62,1.76,GUN],[2.0,2.05,YEL],[2.4,2.44,BRN],[4.0,4.06,LINE]],seam:[.5,.95,1.4,3.2],noz:[.09,.04],fins:[[4,45,.32,4.02,4.24,4.42,4.42,{t:.018,m:sk(0x4a545b),hub:.55}]],race:[[90,1.8,3.98,.045,.014],[-90,1.8,3.98,.045,.014]],win:[[.56,.88,-90,.09,TV],[1.08,1.13,0,.05,SOOT,4],[1.22,1.27,45,.03,SOOT,4]],txt:[[1.18,155,2],[2.12,155,4],[2.12,30,4]],bolt:[[.97,12],[1.42,12],[1.79,14],[3.22,14]]}),
// tungsten rod dropped from orbit
rod:S(6,false,{m:me(0x55585c),P:lo=>[[0,.012],[.04,.035],...ogive(.04,.035,1.1,.15,lo,.6),[5.85,.15],[6,.13]],paint:[[0,.45,me(0x3a3230)],[.45,.75,me(0x5e4a40)],[2.0,2.06,BRASS],[5.1,5.14,GUN]],seam:[1.1,1.6,3.0,4.4],fins:[[4,45,.34,5.2,5.62,5.94,5.94,{t:.022,m:me(0x44474a),root:1}]],bolt:[[1.62,14],[5.12,14]],txt:[[2.2,155,4],[2.2,25,4]],ink:pl(0xb8bcbc)}),
// tank dart without its sabot: thin rod with grooves and five swept fins
shell_ap:S(.75,false,{m:me(0x6a6d70),P:lo=>[[0,.0012],[.055,.0095],[.075,.0125,1],...(lo?[]:Array.from({length:14},(q,i)=>[[.2+i*.02,.0135,1],[.206+i*.02,.0115,1],[.214+i*.02,.0115,1],[.22+i*.02,.0135,1]]).flat()),[.63,.0135,1],[.66,.0155,1],[.735,.0155],[.75,.012]],paint:[[0,.075,ALU],[.2,.48,me(0x4b4d50)],[.63,.75,ALU]],fins:[[5,90,.058,.635,.712,.744,.744,{t:.0026,m:ALU,r0:.013}]],back:RED,seam:[.078]}),
// guided shell (Excalibur, GP155, Krasnopol): four small steering fins at the nose, six folded out at the tail
shell_gd:S(1.0,false,{m:OLIVE,P:lo=>[[0,.012],[.02,.02],[.05,.024,1],...ogive(.05,.026,.4,.0775,lo),[.94,.0775],[1.0,.066]],paint:[[0,.05,TV],[.05,.2,GUN],[.42,.45,YEL],[.74,.77,me(0x9a5a33)]],seam:[.2,.4,.7,.9],back:GUN,
 fins:[[4,45,.15,.24,.29,.33,.33,{t:.006,m:GUN,hub:.5}],[6,0,.16,.86,.93,.985,.985,{t:.006,m:MGREY,root:1}]],txt:[[.5,155,3],[.5,25,3]],bolt:[[.215,8],[.72,10]],ink:pl(0xc9c08a)}),
shell_he:SHELL(.8,.0775,{m:OLIVE,nl:.46,band:[.655,.69],fuze:.085,mark:YEL}),
shell_nav:SHELL(.62,.065,{m:sk(0x7a8084),nl:.36,band:[.5,.53],fuze:.07,mark:YEL,base:1}),
};
// LRASM: angular grey body without radar edges, swung-out wings, no round part anywhere
DETAIL.wpn.lrasm=lo=>{const L=4.27,H=L/2,g=new THREE.Group(),m=sk(0x858d91),d=sk(0x737b7f),e=sk(0x9aa2a5);
 // half section: top edge, shoulder, side corner, belly edge
 const q=(s,k,kz,yo)=>{const w=[[.115,.215],[.2,.17],[.275,-.045],[.215,-.2],[.12,-.215]].map(([x,y])=>[x*k,y*kz+yo,H-s]);return[...w,...w.slice().reverse().map(a=>[-a[0],a[1],a[2]])];};
 const N=[q(0,.05,.04,-.05),q(.12,.3,.23,-.042),q(.42,.62,.56,-.022),q(.85,.9,.87,-.005),q(1.2,1,1,0)],A=[q(3.35,1,1,0),q(4.1,.82,.72,.035),q(L,.74,.6,.045)];
 loft(g,lo?[N[0],N[2],N[4]]:N,e);loft(g,[N[4],A[0]],m);loft(g,lo?[A[0],A[2]]:A,d);
 const W=s=>[[s*.05,H-1.72],[s*1.3,H-2.28],[s*1.3,H-2.45],[s*.05,H-2.08]];
 for(const s of[-1,1]){const T=[[0,.13],[.36,-.12],[.36,-.25],[0,-.24]];if(lo){flat(g,W(s),.01,d).position.y=-.19;const f=grp(g,s*.18,.04,H-3.92);f.rotation.z=s>0?-.12:Math.PI+.12;flat(f,T,.008,d);}
  else{wing(g,W(s),.045,.016,d,0,-.19);const f=grp(g,s*.18,.04,H-3.92);f.rotation.z=s>0?-.12:Math.PI+.12;wing(f,T,.022,.01,d);cbox(g,.05,.05,.3,m,s*.215,.045,H-3.93,.012);cyl(g,.09,.09,.03,GUN,s*.1,-.215,H-1.92,'y',16);
   const l=box(g,.75,.04,.006,LINE,s*.8,-.19,H-2.19);l.rotation.y=s*.33;
   // sensor windows in the slanted nose sides, access doors on the flanks
   const n=grp(g,s*.196,.04,H-.62);n.rotation.set(0,s*.24,-s*-.33,'YXZ');
   box(g,.004,.004,2.0,LINE,s*.276,-.045,H-2.27);for(const z of[1.55,2.5,3.1]){const p=box(g,.004,.17,.006,LINE,s*.2385,.063,H-z);p.rotation.z=s*.335;const r=box(g,.004,.15,.006,LINE,s*.246,-.122,H-z);r.rotation.z=-s*.37;}
   for(const[z,w]of[[1.85,.16],[2.75,.22]]){const p=box(g,.005,.1,w,d,s*.238,.063,H-z);p.rotation.z=s*.335;}
   for(let i=0;i<3;i++)for(let k=0;k<4;k++){const p=box(g,.006,.009,[.05,.03,.06,.02][(i+k)%4],INK,s*(.2395-i*.0056+.0001),.063+i*.02-.02,H-2.12-k*.075);p.rotation.z=s*.335;p.position.x=s*(.2-(.063+i*.02-.02-.17)*.349+.0015);}}}
 // tail fin on top
 {const f=grp(g,0,.12,H-3.86);f.rotation.z=Math.PI/2;const T=[[0,.2],[.43,-.12],[.43,-.29],[0,-.3]];lo?flat(f,T,.01,d):wing(f,T,.026,.011,d);}
 if(!lo){// seams, seeker window, intake, lugs, exhaust slot
  for(const z of[1.2,1.98,2.95])box(g,.23,.004,.007,LINE,0,.2155,H-z);cbox(g,.17,.012,.5,d,0,.215,H-2.42,.004);for(const z of[1.62,2.38])lug({g,H,R:.2,r:()=>.215},z,90,1);
  for(const z of[1.35,2.6,3.2])box(g,.235,.004,.007,LINE,0,-.2155,H-z);
  loft(g,[[[.1,-.2,H-2.55],[-.1,-.2,H-2.55],[-.09,-.262,H-2.62],[.09,-.262,H-2.62]],[[.1,-.2,H-3.05],[-.1,-.2,H-3.05],[-.09,-.262,H-3.0],[.09,-.262,H-3.0]],[[.08,-.2,H-3.4],[-.08,-.2,H-3.4],[-.07,-.215,H-3.4],[.07,-.215,H-3.4]]],d);const i=box(g,.165,.055,.004,SOOT,0,-.232,H-2.579);i.rotation.x=-.84+Math.PI/2*0;
  // glass facets on the nose
  const face=(a,b,c,k,M)=>{const P=[a,b,c,k].map(x=>V(...x)),C=P[0].clone().add(P[1]).add(P[2]).add(P[3]).multiplyScalar(.25),n=P[1].clone().sub(P[0]).cross(P[2].clone().sub(P[0])).normalize(),o=n.dot(C.clone().sub(V(0,-.02,H-1.2)))<0?-1:1,Q=P.map(x=>x.clone().sub(C).multiplyScalar(.72).add(C).addScaledVector(n,o*.0025)),v=[];for(const t of o>0?[0,1,2,0,2,3]:[0,2,1,0,3,2])v.push(Q[t].x,Q[t].y,Q[t].z);const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.computeVertexNormals();g.add(new THREE.Mesh(G,M));};
  for(const[j,k]of[[1,2],[8,7]])face(N[1][j],N[2][j],N[2][k],N[1][k],TV);face(N[1][0],N[2][0],N[2][9],N[1][9],TV);for(const[j,k]of[[1,2],[8,7]])face(N[3][j],N[4][j],N[4][k],N[3][k],d);
  cbox(g,.24,.09,.02,SOOT,0,.03,-H-.004,.008);box(g,.012,.09,.03,GUN,0,.03,-H-.004);}
 return{g,tail:-H,camo:undefined,dust:0};};

// ---------------- families used in the table above (function declarations, so the order does not matter) ----------------
// RPG-7 pattern: fat double cone, thin tube, folded-out fins, small turbine at the end
function RPG(o){return S(o.L,true,{lx:24,m:o.m,P:lo=>[[0,.009],[.006,.012],[.03,.0135,1],...(lo?[[o.cone,o.r]]:[[o.cone*.93,o.r*.97]]),[o.cone,o.r,1],[o.cone+.025,o.r,1],[o.cone+.14,.0215,1],[o.cone+.3,.02,1],[o.cone+.305,.0165,1],[o.L-.045,.0165,1],[o.L-.044,.012,1],[o.L-.03,.012]],
 paint:[[0,.03,BRASS],[o.cone+.045,o.cone+.056,YEL],[o.cone+.14,o.cone+.3,GUN],[o.cone+.305,o.L,o.band]],seam:[o.cone+.14],txt:[[o.cone*.62,155,2],[o.cone*.62,25,2]],ink:pl(0xd2d0b4),fins:[[4,45,.14,o.L-.24,o.L-.09,o.L-.075,o.L-.2,{t:.0022,m:GUN,r0:.014}]],
 x:B=>{const L=o.L;if(B.lo){rev(B,[[L-.03,.03],[L,.03],[L,0]],GUN,6);return;}
  // six nozzles behind the warhead, spin turbine at the tail
  each(B,6,0,g=>{const q=cyl(g,.007,.0055,.022,GUN,.0245,0,B.H-o.cone-.155,'z',8);q.rotation.x=-Math.PI/2;q.rotation.z=0;});rev(B,[[o.cone+.135,.0225],[o.cone+.135,.026,1],[o.cone+.15,.026,1],[o.cone+.152,.02]],GUN);
  each(B,4,45,g=>cbox(g,.01,.008,.045,GUN,.018,0,B.H-(L-.215),.002));each(B,8,0,g=>{const f=box(g,.022,.0014,.02,ALU,.021,0,B.H-(L-.015));f.rotation.x=.6;});cyl(B.g,.011,.011,.03,GUN,0,0,B.H-(L-.015),'z',12);for(const s of[o.cone*.35,o.cone*.6])rev(B,[[s,B.r(s)+.0002],[s+.0015,B.r(s)+.0012],[s+.004,B.r(s+.004)+.0002]],LINE);}});}
// small aircraft rockets with straight fins that flip out behind the tube
function SR(L,R,o){return S(L,true,{m:o.m,P:lo=>[[0,R*(o.blunt?.3:.16)],[R*.3,R*(o.blunt?.42:.3)],[R*1.4,R*(o.blunt?.55:.5),1],...ogive(R*1.4,R*(o.blunt?.56:.52),R*(o.blunt?4.6:5.2),R,lo,.7),[L-R*2.6,R,1],[L-R*2.5,R*.82,1],[L,R*.74]],paint:[[0,R*1.4,BRASS],[R*1.4,L*.3,o.wm],[L*.17,L*.17+R*.6,YEL],[L*.8,L*.8+R*.5,BRN],[L-R*2.5,L,GUN]],seam:[L*.3+.01,L*.62],noz:[R*.5,R*.24],
 fins:[[o.n,0,o.span,L-R*2.2,L-R*2.2+(o.span-R)*.35,L-R*.6+(o.span-R)*.35,L-R*.2,{t:R*.09,m:ALU,r0:R*.7}]],txt:[[L*.34,155,2],[L*.34,25,2],[L*.64,155,2]],bolt:[[L*.3+.02,6]],x:B=>{if(!B.lo){each(B,o.n,0,g=>cbox(g,R*.3,R*.22,R*1.5,GUN,R*.8,0,B.H-L+R*1.3,R*.05));rev(B,[[R*2.2,R*.62],[R*2.2,R*.7,1],[R*2.5,R*.72,1],[R*2.6,R*.68]],GUN);}}});}
// P-15 and HY-2: round nose, delta wings, one fin up and two down, rocket engine in the tail
function STYX(L,R,o){return S(L,true,{lx:12,m:o.m,P:lo=>[...dome(R*.72,R*.62,lo),...ogive(R*.62,R*.72,L*.2,R,lo),[L*.62,R],[L*.8,R*.86],[L*.97,R*.56],[L*.985,R*.5]],paint:[[0,L*.105,o.nm],[L*.105,L*.112,GUN],[L*.235,L*.243,o.band],[L*.62,L*.624,LINE],[L*.94,L*.985,GUN]],seam:[L*.2,L*.34,L*.48,L*.74],back:GUN,noz:[R*.3,R*.12,L*.015+.05],
 fins:[[2,0,o.span,L*.36,L*.545,L*.6,L*.6,{t:.07,m:o.wm,hinge:.86,r0:R*.6,y:-R*.1}],[3,90,o.span*.72,L*.78,L*.905,L*.96,L*.955,{t:.045,m:o.wm,hinge:.74,r0:R*.45}]],race:[[90,L*.21,L*.79,.13,.05],[-90,L*.24,L*.7,.22,.05]],
 win:[[L*.255,L*.325,0,.3,LINE],[L*.2575,L*.3225,0,.27,o.m],[L*.255,L*.325,180,.3,LINE],[L*.2575,L*.3225,180,.27,o.m],[L*.64,L*.7,45,.25,LINE,4]],txt:[[L*.26,130,4],[L*.26,50,4],[L*.5,140,3]],bolt:[[L*.118,18],[L*.205,20],[L*.49,20],[L*.745,18]],hang:[L*.3,L*.5],hk:.7,
 x:B=>{if(B.lo)return;cyl(B.g,.018,.01,.45,GUN,0,R*.5,B.H-.02,'z',8);for(const s of[-1,1]){cyl(B.g,.012,.012,.3,GUN,s*(o.span-.02),-R*.1,B.H-L*.54,'z',6);cyl(B.g,.03,.03,.1,GUN,s*R*.33,-R*.15,B.H-L*.985,'z',10);}
  if(o.belly){prism(B.g,[[B.H-L*.42,-.3],[B.H-L*.45,-.47],[B.H-L*.66,-.47],[B.H-L*.72,-.3]],-.13,.13,o.wm,.03);}}});}
// gun shells: fuze, ogive, copper driving band with rifling marks, boat tail
function SHELL(L,R,o){return S(L,false,{m:o.m,P:lo=>[[0,.008],[.006,.012],[o.fuze*.9,.028,1],[o.fuze,.0285,1],...ogive(o.fuze,.029,o.nl,R,lo),[o.nl+.01,R,1],[o.band[0]-.001,R*.99,1],...(lo?[]:[[o.band[0],R*1.025,1],[o.band[1],R*1.025,1]]),[o.band[1]+.001,R*.98,1],[L-.09,R*.98],[L,R*(o.base?.95:.86)]],paint:[[0,.03,ALU],[.03,o.fuze,BRASS],[o.band[0],o.band[1],COP],[o.nl*.72,o.nl*.72+.018,o.mark],[o.nl,o.nl+.03,STEEL]],seam:[o.fuze+.003,L-.085],back:GUN,txt:[[o.nl+.05,155,4],[o.nl+.05,25,4],[o.nl*.8,90,2]],ink:o.mark,
 x:B=>{if(B.lo)return;for(let i=0;i<36;i++)patch({...B,r:()=>R*1.025},o.band[0]+.003,o.band[1]-.003,i*10,.0025,BRN,1,1);for(let i=0;i<10;i++)patch(B,o.fuze*.5,o.fuze*.85,i*36,.002,INK,2,1);rev(B,[[L,R*.6],[L+.003,R*.58],[L+.003,0]],STEEL);each(B,2,0,g=>cyl(g,.005,.005,.006,INK,R*.35,0,-B.H-.003,'z',8));}});}
// ================= weapons of the loadouts (src/js/loads.js) =================
Object.assign(DETAIL.wpn,{
// AARGM-ER: white nose, long low strakes along the body, four tail fins and no wings
harm:S(4.1,true,{m:USG,P:lo=>[[0,.012],[.02,.022],...ogive(.02,.022,.85,.146,lo,.8),[3.98,.146],[4.1,.13]],paint:[[0,.05,GUN],[.05,.85,WHITE],[.85,.88,GUN],[1.35,1.39,YEL],[2.05,2.09,BRN]],seam:[1.2,1.75,2.9,3.4],noz:[.1,.045],
 fins:[[2,0,.25,1.15,1.5,3.1,3.25,{t:.016,m:USG,root:1}],[4,45,.36,3.36,3.62,3.92,3.9,{t:.018,m:LGREY,hub:.6}]],race:[[-90,1.0,3.3,.05,.016]],hang:[1.6,2.4],txt:[[1.5,160,4],[1.5,20,4]],bolt:[[.9,12],[1.77,12],[3.42,12]]}),
// LD-10: body of the PL-12 with a radar seeker, four mid wings, four tail fins
ld10:S(3.93,true,{m:WHITE,P:lo=>[[0,.01],[.016,.02],...ogive(.016,.02,.66,.1015,lo,.8),[3.83,.1015],[3.93,.09]],paint:[[0,.04,GUN],[.04,.6,IVORY],[.66,.69,GUN],[1.16,1.2,YEL],[1.8,1.83,BRN]],seam:[1.0,1.6,2.9],noz:[.07,.03],
 fins:[[4,45,.31,1.72,2.02,2.3,2.32,{t:.014,m:LGREY,root:1}],[4,45,.3,3.32,3.58,3.74,3.72,{t:.014,m:LGREY,hub:.6}]],race:[[90,.8,3.2,.035,.01]],hang:[1.4,2.2],txt:[[1.3,160,3],[1.3,20,3]],bolt:[[.72,10],[1.62,10]]}),
// Kh-58UShK: thick, long nose, big wings in the middle and swept tail fins
kh58:S(4.2,true,{m:sk(0xced2d0),P:lo=>[[0,.014],[.02,.028],...ogive(.02,.028,1.05,.19,lo,.8),[4.05,.19],[4.2,.165]],paint:[[0,.06,GUN],[.06,.9,sk(0x8f9a95)],[1.05,1.08,GUN],[1.5,1.55,YEL],[2.4,2.44,BRN]],seam:[1.3,2.1,3.2],noz:[.13,.06],
 fins:[[4,45,.5,1.75,2.3,2.72,2.78,{t:.024,m:LGREY,root:1}],[4,45,.4,3.4,3.7,3.98,3.96,{t:.02,m:LGREY,hub:.6}]],race:[[90,1.2,3.9,.06,.02],[-90,1.2,3.9,.06,.02]],hang:[1.9,2.9],txt:[[1.62,160,4],[1.62,20,4]],bolt:[[1.1,14],[2.12,14],[3.22,14]]}),
// Shrike: short, four big triangular wings in the middle, small tail
shrike:S(3.05,true,{m:WHITE,P:lo=>[[0,.01],[.015,.02],...ogive(.015,.02,.48,.1,lo,.7),[2.97,.1],[3.05,.09]],paint:[[0,.03,GUN],[.03,.5,IVORY],[.5,.52,GUN],[.92,.96,YEL],[1.62,1.65,BRN]],seam:[.86,1.3,2.0],noz:[.07,.03],
 fins:[[4,45,.45,1.12,1.5,1.56,1.6,{t:.014,m:MGREY,root:1}],[4,45,.23,2.62,2.8,2.95,2.95,{t:.012,m:MGREY,hub:.6}]],hang:[1.35,2.1],txt:[[1.0,160,3],[1.0,20,3]],bolt:[[.55,10],[1.68,10]]}),
// StormBreaker: thin bomb with a glass nose and long swept wings
sdb2:S(1.76,false,{m:sk(0x8a9296),P:lo=>[...dome(.05,.05,lo),[.07,.06,1],...ogive(.07,.06,.34,.09,lo),[1.55,.09],[1.76,.07]],paint:[[0,.05,AMBER],[.05,.1,GUN],[.42,.45,YEL]],seam:[.36,1.2],back:GUN,
 fins:[[2,0,.84,.78,1.12,1.2,.92,{t:.01,m:MGREY,r0:.05}],[4,45,.2,1.48,1.62,1.73,1.73,{t:.008,m:MGREY,root:1}]],txt:[[.5,155,3],[.5,25,3]],bolt:[[.38,8]]}),
tl20:S(1.8,false,{m:sk(0xb4bab6),P:lo=>[...dome(.045,.04,lo),...ogive(.045,.045,.4,.09,lo),[1.58,.09],[1.8,.065]],paint:[[0,.045,AMBER],[.045,.12,GUN],[.46,.49,YEL]],seam:[.41,1.25],back:GUN,
 fins:[[2,0,.72,.8,1.0,1.1,1.0,{t:.01,m:LGREY,r0:.05}],[4,45,.19,1.5,1.62,1.76,1.76,{t:.008,m:LGREY,root:1}]],txt:[[.55,155,3],[.55,25,3]],bolt:[[.43,8]]}),
// Kh-38M: blunt nose, narrow long wings, folding tail fins
kh38:S(4.2,true,{m:sk(0xc3c9c4),P:lo=>[...dome(.09,.07,lo),...ogive(.07,.09,.72,.155,lo),[4.1,.155],[4.2,.14]],paint:[[0,.07,AMBER],[.07,.14,GUN],[1.02,1.07,YEL],[1.85,1.89,BRN]],seam:[.72,1.5,2.7,3.4],noz:[.1,.045],
 fins:[[4,45,.29,1.6,1.85,3.0,3.1,{t:.016,m:LGREY,root:1}],[4,45,.4,3.5,3.72,4.0,4.0,{t:.018,m:LGREY,hinge:.7}]],race:[[90,.9,3.4,.05,.016]],hang:[1.7,2.6],txt:[[1.15,160,4],[1.15,20,4]],bolt:[[.75,12],[1.53,12]]}),
// Maverick: thick, glass nose, long delta wings that end at the tail fins
agm65:S(2.49,true,{m:WHITE,P:lo=>[...dome(.1,.1,lo),[.12,.115,1],[.3,.1525,1],[2.4,.1525],[2.49,.14]],paint:[[0,.1,AMBER],[.1,.3,OD],[.7,.74,YEL],[1.3,1.34,BRN]],seam:[.3,.62,1.2,2.0],noz:[.09,.04],
 fins:[[4,45,.36,.85,1.95,2.08,2.1,{t:.016,m:WHITE,root:1}],[4,45,.3,2.16,2.24,2.4,2.4,{t:.014,m:MGREY,hub:.6}]],hang:[1.0,1.7],txt:[[.45,160,3],[.45,20,3]],bolt:[[.33,12],[1.23,12]]}),
// Sparrow: long, four triangular wings in the middle, four triangular tail fins
aim7:S(3.66,true,{m:WHITE,P:lo=>[[0,.008],[.014,.018],...ogive(.014,.018,.6,.1,lo,.75),[3.58,.1],[3.66,.09]],paint:[[0,.03,GUN],[.03,.55,IVORY],[.6,.62,GUN],[1.1,1.14,YEL],[2.2,2.24,BRN]],seam:[.95,1.42,2.1],noz:[.07,.03],
 fins:[[4,45,.51,1.42,1.78,1.82,1.86,{t:.014,m:WHITE,hub:.6}],[4,45,.4,3.08,3.44,3.5,3.52,{t:.014,m:WHITE,root:1}]],hang:[1.6,2.6],txt:[[.7,160,3],[.7,20,3]],bolt:[[.64,10],[1.4,10],[2.13,10]]}),
// R-60: tiny, small square nose fins in front of larger canards, wide tail wings
r60:S(2.09,true,{m:sk(0xc9cecb),P:lo=>[...dome(.024,.028,lo),...ogive(.03,.03,.24,.06,lo,.6),[2.04,.06],[2.09,.054]],paint:[[0,.026,IRG],[.026,.05,GUN],[.62,.65,YEL],[.9,.92,BRN]],seam:[.25,.55,.86],noz:[.042,.02],
 fins:[[4,45,.09,.12,.16,.18,.18,{t:.005,m:GUN,root:1}],[4,45,.15,.36,.5,.55,.55,{t:.008,m:LGREY,hub:.6}],[4,45,.2,1.45,1.78,1.98,1.98,{t:.01,m:LGREY,root:1}]],hang:[.9,1.4],txt:[[.7,160,2],[.7,20,2]],bolt:[[.27,6],[.57,6]]})});
DETAIL.wkit={S,ogive,dome,flat,patch,lug,each,GUN,LINE,DLINE,INK,YEL,MGREY,LGREY,GREY,OLIVE,sk,pl,lattice}; // for detail_newer.js and giant.js
}
