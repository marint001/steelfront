'use strict';
// Detailed models: aircraft, helicopters, ships and drones in the air. Conventions are in detail.js. Every name here starts with av.
let avLO=false,avFI=false,avTHIN=.075; // building the light version; struts thinner than avTHIN are left out of it
// materials of one model
function avI(t,lo,o={}){avLO=lo;avFI=!lo&&!!o.fine;avTHIN=o.thin===undefined?.075:o.thin;const P=pal(t);const root=new THREE.Group();return{P,hi:!lo,root,can:o.fine?grp(root):null,cg:dm('clear',o.cg||0x1c2a30),tm:dm('team',P.acc),sk:dm('skin',o.sk||P.air),pt:dm('paint',o.pt||P.body),lt:dm('skin',o.lt||0x98a2a6),ln:dm('skin',o.ln||0x4c5257),
 bk:dm('plain',0x15171a),dk:dm('plain',0x2a2d30),mt:dm('metal',0x3a3c3c),st:dm('metal',0x565a5a),bn:dm('metal',0x4a4138),rb:dm('rubber',0x1b1b1a),gl:dm('glass',o.gl||0x18262e),wh:dm('plain',0xb9bcb6),yl:dm('plain',0xa88a2c),rd:dm('plain',0x8a2f24),ol:dm('plain',0x474d38)};}
const avN=(a,b)=>avLO?b:a;
function avC(p,w,h,d,m,x,y,z,b=.03){return avLO?box(p,w,h,d,m,x,y,z):cbox(p,w,h,d,m,x,y,z,Math.min(b,w*.3,h*.3,d*.3));}
// bar between two points
function avBar(p,a,b,r,m,round){if(avLO&&r<avTHIN)return null;const A=new THREE.Vector3(...a),B=new THREE.Vector3(...b),d=B.clone().sub(A),l=d.length();const M=new THREE.Mesh(round?new THREE.CylinderGeometry(r,r,l,avN(8,5)):new THREE.BoxGeometry(r*2,l,r*2),m);
 M.position.copy(A).addScaledVector(d,.5);M.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),d.normalize());p.add(M);return M;}
// surface through outlines of equal point count, ordered by z (rear first); shapes may be hollow or bent, only the end caps must be convex
function avL(p,R,m,o={}){const n=R[0].length,A=R[o.ref||0];let s=0;for(let i=0;i<n;i++){const a=A[i],b=A[(i+1)%n];s+=a[0]*b[1]-b[0]*a[1];}const Q=s<0?R.map(r=>r.slice().reverse()):R,v=[],ix=[];for(const r of Q)for(const a of r)v.push(...a);
 for(let i=0;i<Q.length-1;i++)for(let j=0;j<n;j++){const k=(j+1)%n,a=i*n+j,b=i*n+k,c=a+n,d=b+n;ix.push(a,b,d,a,d,c);}
 const cap=(r,back)=>{const b=v.length/3;for(const a of r)v.push(...a);for(let j=1;j<n-1;j++)back?ix.push(b,b+j+1,b+j):ix.push(b,b+j,b+j+1);};if(o.c0!==false)cap(Q[0],1);if(o.c1!==false)cap(Q[Q.length-1],0);
 let g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);if(!o.smooth)g=g.toNonIndexed();g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;}
// box-like section: wide at the bottom (wb), narrow at the top (wt)
const avQ=(z,wb,wt,y0,y1,z1)=>[[wt,y1,z1===undefined?z:z1],[-wt,y1,z1===undefined?z:z1],[-wb,y0,z],[wb,y0,z]];
// air duct: body through R (rear first), hollow dark mouth at the front
function avDuct(p,R,m,md,k=.86,deep=1){const F=R[R.length-1],c=[0,1,2].map(i=>F.reduce((s,q)=>s+q[i],0)/F.length),inn=(k,dz)=>F.map(q=>[c[0]+(q[0]-c[0])*k,c[1]+(q[1]-c[1])*k,q[2]+dz]);avL(p,R,m,{c1:false});avL(p,[F,inn(k,.02)],m,{c0:false,c1:false});avL(p,[inn(k,.02),inn(k*.94,-deep)],md,{c0:false});}
// body of revolution along z; profile [[radius,z],...] with growing z is an outer surface, falling z an inner one
function avRev(p,pr,m,x=0,y=0,z=0,seg=16){const M=new THREE.Mesh(new THREE.LatheGeometry(pr.map(q=>new THREE.Vector2(Math.max(q[0],.0001),q[1])),avLO?Math.max(6,Math.round(seg*.36)):seg),m);M.rotation.x=Math.PI/2;M.position.set(x,y,z);p.add(M);return M;}
const avDish=(p,pr,m,x,y,z,seg)=>avLO?cyl(p,pr[1][0]*.5,pr[2][0],.25,m,x,y,z+.12,'z',7):avRev(p,pr,m,x,y,z,seg);
const avLerp=(a,b,f)=>a.map((v,i)=>v+((b[i]===undefined?v:b[i])-v)*f);
// smooth rings between the given ones (monotone cubic)
function avFine(R){const L=(R[0][0]<R[R.length-1][0]?R:R.slice().reverse()).map(q=>[q[0],q[1],q[2],q[3]||0,q[4]||0,q[5]||2]);if(avLO){const w=Math.max(...L.map(q=>q[1]))*.07;for(let i=1;i<L.length-1;){const e=avLerp(L[i-1],L[i+1],(L[i][0]-L[i-1][0])/(L[i+1][0]-L[i-1][0]||1));if([1,2,3,4].every(k=>Math.abs(e[k]-L[i][k])<w))L.splice(i,1);else i++;}return L;}const n=L.length,T=[];
 for(let i=0;i<n;i++)T.push(L[i].map((v,k)=>{if(!k)return 1;const a=i?(v-L[i-1][k])/(L[i][0]-L[i-1][0]||1):null,b=i<n-1?(L[i+1][k]-v)/(L[i+1][0]-L[i][0]||1):null;if(a===null)return b;if(b===null)return a;return a*b<=0?0:2*a*b/(a+b);}));
 const O=[];for(let i=0;i<n-1;i++){const h=L[i+1][0]-L[i][0],c=h<.02?1:avFI?6:4;for(let s=0;s<c;s++){const u=s/c,u2=u*u,u3=u2*u;O.push(L[i].map((v,k)=>k?v*(2*u3-3*u2+1)+T[i][k]*h*(u3-2*u2+u)+L[i+1][k]*(3*u2-2*u3)+T[i+1][k]*h*(u3-u2):v+h*u));}}O.push(L[n-1]);return O;}
// fuselage: rings [z,halfWidth,halfHeight,centreY,centreX,squareness]; t = skin (or only an arc of it, degrees from the left side over the top), b = patch on the skin
function avFus(R,seg=28,open=false){ // open: no lid at the front
 if(avFI)seg=Math.round(seg*1.35/2)*2;const L=avFine(R),sg=avLO?8:seg;const pt=(q,a,e)=>{const k=2/q[5],c=Math.cos(a),s=Math.sin(a);return[q[4]+Math.sign(c)*Math.pow(Math.abs(c),k)*(q[1]+e),q[3]+Math.sign(s)*Math.pow(Math.abs(s),k)*(q[2]+e),q[0]];};
 const at=z=>{if(z<=L[0][0])return L[0].slice();for(let i=0;i<L.length-1;i++)if(z<=L[i+1][0])return avLerp(L[i],L[i+1],(z-L[i][0])/(L[i+1][0]-L[i][0]||1));return L[L.length-1].slice();};
 const skin=(p,Q,m,e,a0,a1,n)=>{const full=a1-a0>=359.9,v=[],ix=[],w=n+1;for(const q of Q)for(let j=0;j<w;j++)v.push(...pt(q,(a0+(a1-a0)*j/n)*Math.PI/180,e));
  for(let i=0;i<Q.length-1;i++)for(let j=0;j<n;j++){const k=full?(j+1)%n:j+1,a=i*w+j,b=i*w+k,c=a+w,d=b+w;ix.push(a,b,d,a,d,c);}
  if(!e)for(const[q,bk]of[[Q[0],1],[Q[Q.length-1],0]]){if(q[1]<.02||open&&!bk)continue;const b=v.length/3;for(let j=0;j<w;j++)v.push(...pt(q,(a0+(a1-a0)*j/n)*Math.PI/180,0));for(let j=1;j<n;j++)bk?ix.push(b,b+j+1,b+j):ix.push(b,b+j,b+j+1);}
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;};
 return{L,at,pt:(z,a,e=0)=>pt(at(z),a*Math.PI/180,e),
  t:(p,m,a0=0,a1=360)=>skin(p,L,m,0,a0,a1,Math.max(2,Math.round(sg*(a1-a0)/360))),
  b:(p,z0,z1,m,e=.012,a0=0,a1=360)=>{const Q=[at(z0),...L.filter(q=>q[0]>z0+.01&&q[0]<z1-.01),at(z1)];if(avLO&&e<.012&&avTHIN)return null;return skin(p,Q,m,avLO?e+(avTHIN?.02:.004):e,a0,a1,Math.max(a1-a0>40?3:1,Math.round((avLO?sg:seg)*(a1-a0)/360)));},
  // panel lines
  l:(p,Z,m,a0=0,a1=360)=>{if(!avLO)for(const z of Z)skin(p,[at(z),at(z+.018)],m,.005,a0,a1,Math.round(seg*(a1-a0)/360));}};}
// wing, tail, fin or rotor blade between two sections [x,y,z of the front edge,z of the rear edge,thickness]; f0..f1 = part of the span, c0..c1 = part of the depth, e = raised
const avF1=[[0,0],[.05,.5],[.25,1],[.6,.85],[1,.05]],avF2=[[0,0],[.3,1],[1,.05]];
function avS(p,a,b,m,f0=0,f1=1,c0=0,c1=1,e=0){if(avFI)return avSm(p,a,b,m,f0,f1,c0,c1,e);const F=avLO?avF2:avF1,hh=c=>{for(let i=0;i<F.length-1;i++)if(c<=F[i+1][0])return F[i][1]+(F[i+1][1]-F[i][1])*(c-F[i][0])/(F[i+1][0]-F[i][0]);return F[F.length-1][1];};
 const dx=b[0]-a[0],dy=b[1]-a[1],L=Math.hypot(dx,dy)||1,nx=-dy/L,ny=dx/L,C=[c0,...F.map(q=>q[0]).filter(c=>c>c0+.001&&c<c1-.001),c1];
 const ring=f=>{const q=avLerp(a,b,f),P=(c,s)=>{const h=(hh(c)*q[4]/2+e)*s;return[q[0]+nx*h,q[1]+ny*h,q[2]+(q[3]-q[2])*c];};return[...C.map(c=>P(c,1)),...C.slice().reverse().map(c=>P(c,-1))];};return loft(p,[ring(f0),ring(f1)],m);}
// a wing with hinge lines, flap gaps and a team band; a,b as in avS
function avW(p,M,a,b,m,o={}){avS(p,a,b,m);if(o.tm)avS(p,a,b,M.tm,(o.tm[0]+o.tm[1])/2-(o.tm[1]-o.tm[0])/6,(o.tm[0]+o.tm[1])/2+(o.tm[1]-o.tm[0])/6,0,1,avLO?(avTHIN?.03:.012):avTHIN?.014:.006);if(avLO)return;if(o.fl){const[f0,f1,c]=o.fl;avS(p,a,b,M.ln,f0,f1,c,c+.012,.004);for(const f of o.cut||[f0,f1])avS(p,a,b,M.ln,f-.002,f+.002,c,.985,.004);}if(o.sl)avS(p,a,b,M.ln,.05,.95,o.sl,o.sl+.01,.004);}
function avWheel(p,M,x,y,z,r,w){if(avLO){cyl(p,r,r,w,M.rb,x,y,z,'x',7);return;}cyl(p,r,r,w*.7,M.rb,x,y,z,'x',18);cyl(p,r*.88,r*.88,w,M.rb,x,y,z,'x',18);cyl(p,r*.5,r*.5,w+.04,M.st,x,y,z,'x',10);}
// main rotor: n blades with cuffs, hub, pitch links; turns about its y axis
function avRotor(g,M,x,y,z,D,n,c,o={}){const r=grp(g,x,y,z),bl=dm('plain',0x26272a);avBlades(r,M,0,D,n,c,o,bl);if(o.y2)avBlades(r,M,o.y2,D,n,c,{...o,off:Math.PI/n},bl);
 cyl(r,.09,.09,(o.y2||0)+.5,M.st,0,(o.y2||0)/2-.1,0,'y',avN(10,5));return r;}
function avBlades(r,M,y,D,n,c,o,bl){for(let k=0;k<n;k++){const q=grp(r,0,y,0);q.rotation.y=k*Math.PI*2/n+(o.off||0);const a=[avLO?.1:D*.085,.02,c*.5,-c*.5,.06],b=[D/2,-(o.dr===undefined?.18:o.dr),c*.5,-c*.5,.03],e=[D/2,b[1]-.02,c*.1,-c*.5,.02];
  if(o.tip){const m=avLerp(a,b,.93);avS(q,a,m,bl);avS(q,m,[D/2,b[1],-c*.05,-c*.55,.02],bl);}else avS(q,a,b,bl);if(avLO)continue;avS(q,a,b,M.yl,.9,.92,0,1,.004);
  box(q,D*.07,.07,.14,M.mt,D*.055,.02,0);box(q,.16,.11,.22,M.mt,D*.09,.02,0);avBar(q,[.32,-.02,.16],[.2,-.42,.14],.018,M.st);if(o.damp)avBar(q,[.2,.06,-.12],[D*.085,.05,-.16],.03,M.st);}
 cyl(r,.24,.2,.16,M.mt,0,y+.02,0,'y',avN(14,6));if(!avLO){cyl(r,.14,.1,.16,M.mt,0,y+.17,0,'y',12);if(!y)cyl(r,.26,.26,.05,M.st,0,-.42,0,'y',14);}}
// tail rotor, turns about its x axis
function avTr(g,M,x,y,z,D,n,c,o={}){const r=grp(g,x,y,z),bl=dm('plain',0x26272a);for(let k=0;k<n;k++){const q=grp(r,(o.sp||0)*(k%2?1:-1),0,0);q.rotation.x=o.an?o.an[k]:k*Math.PI*2/n;const a=[0,D*.1,c/2,-c/2,.05],b=[0,D/2,c/2,-c/2,.025];avS(q,a,b,bl);if(!avLO){avS(q,a,b,M.yl,.86,.92,0,1,.003);box(q,.05,D*.12,.08,M.mt,0,D*.06,0);}}cyl(r,.12,.09,.28,M.mt,0,0,0,'x',avN(10,5));return r;}
// missile along +z with fins
function avMs(p,M,r,l,x,y,z,m,o={}){if(avLO){cyl(p,r,r*.5,l,m,x,y,z,'z',5);return;}avRev(p,[[r*.8,-l/2],[r,-l/2+.05],[r,l/2-r*3.2],[r*.72,l/2-r*1.2],[r*.25,l/2-r*.15],[0,l/2]],m,x,y,z,10);cyl(p,r*.7,r*.7,.02,M.bk,x,y,z-l/2-.005,'z',8);
 if(o.nose)avRev(p,[[r*.77,l/2-r*1.25],[r*.3,l/2-r*.1],[0,l/2+.02]],o.nose,x,y,z,10);const f=o.f||[[-.42,2.6,.3]];for(const[at,sp,ch]of f)for(const a of[Math.PI/4,-Math.PI/4]){const b=box(p,r*sp*2,.014,ch,m,x,y,z+at*l);b.rotation.z=a;}if(o.band)cyl(p,r*1.02,r*1.02,.05,o.band,x,y,z+l*.2,'z',10);}
// rocket pod with open tubes
function avPod(p,M,r,l,x,y,z,m,n=7){cyl(p,r,r,l,m,x,y,z,'z',avN(16,7));if(avLO)return;cyl(p,r*.92,r*.92,.02,M.bk,x,y,z+l/2+.006,'z',16);const q=[[0,0]];for(let i=0;i<6;i++)q.push([Math.cos(i*1.047)*r*.5,Math.sin(i*1.047)*r*.5]);if(n>7)for(let i=0;i<12;i++)q.push([Math.cos(i*.5236)*r*.8,Math.sin(i*.5236)*r*.8]);for(const c of q)cyl(p,r*(n>7?.13:.2),r*(n>7?.13:.2),.05,M.st,x+c[0],y+c[1],z+l/2+.02,'z',6);cyl(p,r*.8,r*.6,.1,M.mt,x,y,z-l/2-.04,'z',12);}
// pylon from a wing down to a store
function avPy(p,m,x,y0,y1,z,l,w=.1){avL(p,[[[x+w/2,y0,z-l/2],[x-w/2,y0,z-l/2],[x-w/2,y1,z-l*.36],[x+w/2,y1,z-l*.36]],[[x+w/2,y0,z+l/2],[x-w/2,y0,z+l/2],[x-w/2,y1,z+l*.3],[x+w/2,y1,z+l*.3]]],m);}
// jet nozzle at z (its front), pointing back
function avNoz(p,M,r1,r2,l,x,y,z,m,o){if(avFI)return avNozF(p,M,r1,r2,l,x,y,z,m,o);const N=avN(20,7);avRev(p,[[r2*.86,-l*.35],[r2*.8,-l*.75],[r2*.9,-l],[r2,-l],[(r1+r2)*.53,-l*.45],[r1,0]],m||M.bn,x,y,z,N/(avLO?.36:1));cyl(p,r2*.86,r2*.86,.02,M.bk,x,y,z-l*.38,'z',N);if(avLO)return;for(let k=0;k<12;k++){const a=k*Math.PI/6;avBar(p,[x+Math.cos(a)*r1*1.0,y+Math.sin(a)*r1*1.0,z-.03],[x+Math.cos(a)*(r2+.012),y+Math.sin(a)*(r2+.012),z-l+.02],.013,M.mt);}}
// bubble canopy; returns the shape so frames can be laid on it
function avCan(p,M,z0,z1,w,h,y,o={}){const R=[],n=avN(8,5),k=o.k||.42;for(let i=0;i<=n;i++){const u=i/n,d=u<k?(k-u)/k:(u-k)/(1-k),f=Math.pow(Math.max(0,1-Math.pow(d,o.p||2.1)),.62);R.push([z0+(z1-z0)*u,Math.max(.015,w*Math.pow(f,.8)),Math.max(.01,h*f),y,0,2.1]);}const F=avFus(R,20);if(o.F)avPit(p,M,F,o.F,o);else F.t(p,M.gl);for(const z of o.fr||[])F.b(p,z-.045,z+.045,o.m||M.sk,.012,0,180);return F;}
// aerials, lights, small probes
function avAnt(p,M,x,y,z,h,m){if(avLO)return;avS(p,[x,y,z+.12,z-.1,.03],[x,y+h,z-.02,z-.13,.015],m||M.dk);}
function avLamp(p,x,y,z,c,r=.05){if(avLO)return;const m=new THREE.Mesh(new THREE.SphereGeometry(r,6,4),dm('glass',c));m.position.set(x,y,z);p.add(m);}
// turreted sensor ball
function avBall(p,M,r,x,y,z,m){const b=new THREE.Mesh(new THREE.SphereGeometry(r,avN(16,6),avN(10,4)),m||M.dk);b.position.set(x,y,z);p.add(b);if(avLO)return;cyl(p,r*.75,r*.75,r*.6,m||M.dk,x,y+r*.9,z,'y',12);cyl(p,r*.42,r*.42,.03,M.gl,x+r*.3,y,z+r*.88,'z',10);cyl(p,r*.25,r*.25,.03,M.gl,x-r*.42,y+r*.1,z+r*.84,'z',8);}

// ---------------- fine work for aircraft ---------------- (avI with fine:1, close up only)
// wing section with a round front edge and smooth shading; same arguments as avS
const avF3=[[0,0],[.008,.2],[.03,.4],[.08,.64],[.16,.85],[.28,.98],[.4,1],[.55,.91],[.72,.63],[.88,.29],[1,.05]];
const avH=c=>{const F=avLO?avF2:avFI?avF3:avF1;for(let i=0;i<F.length-1;i++)if(c<=F[i+1][0])return F[i][1]+(F[i+1][1]-F[i][1])*(c-F[i][0])/(F[i+1][0]-F[i][0]);return F[F.length-1][1];};
// loose triangles [a,b,c], turned so that they face along out(middle)
function avTri(p,T,m,out,smooth){const v=[];for(const[a,b,c]of T){const u=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],w=[c[0]-a[0],c[1]-a[1],c[2]-a[2]],n=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]],o=out([(a[0]+b[0]+c[0])/3,(a[1]+b[1]+c[1])/3,(a[2]+b[2]+c[2])/3]),s=n[0]*o[0]+n[1]*o[1]+n[2]*o[2];if(Math.hypot(...n)<1e-9)continue;v.push(...a,...(s<0?[...c,...b]:[...b,...c]));}
 if(!v.length)return null;const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.computeVertexNormals();if(smooth)avSoft(g);const M=new THREE.Mesh(g,m);p.add(M);return M;}
// smooth normals: corners at the same place share the average
function avSoft(g){const P=g.attributes.position.array,N=g.attributes.normal.array,K=new Map(),k=i=>`${Math.round(P[i]*2000)},${Math.round(P[i+1]*2000)},${Math.round(P[i+2]*2000)}`;for(let i=0;i<P.length;i+=3){const q=K.get(k(i))||[0,0,0];q[0]+=N[i];q[1]+=N[i+1];q[2]+=N[i+2];K.set(k(i),q);}
 for(let i=0;i<P.length;i+=3){const q=K.get(k(i)),l=Math.hypot(...q)||1;N[i]=q[0]/l;N[i+1]=q[1]/l;N[i+2]=q[2]/l;}}
function avSm(p,a,b,m,f0,f1,c0,c1,e){const dx=b[0]-a[0],dy=b[1]-a[1],L=Math.hypot(dx,dy)||1,nx=-dy/L,ny=dx/L,C=[c0,...avF3.map(q=>q[0]).filter(c=>c>c0+.001&&c<c1-.001),c1];
 const P=(f,c,s)=>{const q=avLerp(a,b,f),h=(avH(c)*q[4]/2+e)*s;return[q[0]+nx*h,q[1]+ny*h,q[2]+(q[3]-q[2])*c];},up=[],dn=[],ed=[];
 for(let i=0;i<C.length-1;i++)for(const[s,T]of[[1,up],[-1,dn]]){const A=P(f0,C[i],s),B=P(f1,C[i],s),D=P(f0,C[i+1],s),E=P(f1,C[i+1],s);T.push([A,B,E],[A,E,D]);}
 const round=c0<.001&&!e,g=grp(p);if(round)avTri(g,[...up,...dn],m,q=>{const f=((q[0]-a[0])*dx+(q[1]-a[1])*dy)/L/L,o=avLerp(a,b,f),s=(q[0]-o[0])*nx+(q[1]-o[1])*ny;return[nx*s,ny*s,0];},true);
 else{avTri(g,up,m,()=>[nx,ny,0],true);avTri(g,dn,m,()=>[-nx,-ny,0],true);const A=P(f0,c0,1),B=P(f1,c0,1),D=P(f0,c0,-1),E=P(f1,c0,-1);avTri(g,[[A,B,E],[A,E,D]],m,()=>[0,0,1]);}
 {const A=P(f0,c1,1),B=P(f1,c1,1),D=P(f0,c1,-1),E=P(f1,c1,-1);avTri(g,[[A,B,E],[A,E,D]],m,()=>[0,0,-1]);}
 for(const[f,s]of[[f0,-1],[f1,1]])for(let i=0;i<C.length-1;i++){const A=P(f,C[i],1),B=P(f,C[i+1],1),D=P(f,C[i],-1),E=P(f,C[i+1],-1);ed.push([[A,B,E],s],[[A,E,D],s]);}
 for(const s of[-1,1])avTri(g,ed.filter(q=>q[1]===s).map(q=>q[0]),m,()=>[dx*s,dy*s,0]);return g;}
// a place on a wing or fin: d metres from its root, z, e above the skin on the side s
function avOn(a,b){const dx=b[0]-a[0],dy=b[1]-a[1],L=Math.hypot(dx,dy)||1;return(d,z,e,s)=>{const q=avLerp(a,b,d/L),c=Math.min(1,Math.max(0,(z-q[2])/(q[3]-q[2]))),h=(avH(c)*q[4]/2+e)*s;return[q[0]-dy/L*h,q[1]+dx/L*h,z];};}
// flat drawings on a curved surface. P(u,v,e): u to the right and v up as somebody outside sees it, in metres
function avDraw(p,T,P,m,e,n=2){const O=[],cut=(a,b,c,k)=>{if(!k){O.push([P(...a,e),P(...b,e),P(...c,e)]);return;}const h=(x,y)=>[(x[0]+y[0])/2,(x[1]+y[1])/2],d=h(a,b),f=h(b,c),g=h(c,a);cut(a,d,g,k-1);cut(d,b,f,k-1);cut(g,f,c,k-1);cut(d,f,g,k-1);};for(const t of T)cut(...t,n);
 const o=P(0,0,1),i=P(0,0,0);avTri(p,O,m,()=>[o[0]-i[0],o[1]-i[1],o[2]-i[2]]);}
const avStar=(r,x=0,y=0)=>{const T=[],q=(k,l)=>[x+Math.sin(k*Math.PI/5)*l,y+Math.cos(k*Math.PI/5)*l];for(let k=0;k<10;k+=2)T.push([[x,y],q(k-1,r*.382),q(k,r)],[[x,y],q(k,r),q(k+1,r*.382)]);return T;};
const avRect=(x0,y0,x1,y1)=>[[[x0,y0],[x1,y0],[x1,y1]],[[x0,y0],[x1,y1],[x0,y1]]];
const avDiscT=(r,n=20)=>{const T=[];for(let k=0;k<n;k++){const a=k/n*2*Math.PI,b=(k+1)/n*2*Math.PI;T.push([[0,0],[Math.cos(a)*r,Math.sin(a)*r],[Math.cos(b)*r,Math.sin(b)*r]]);}return T;};
// national markings: us, low = the grey ones of today; cn; ru
function avInsig(p,f,P,r,low){if(!avFI)return;const c=x=>dm('skin',x);if(f==='us'){const d=c(low||0x24304e),w=c(low?0x969da2:0xc9ccc8);for(const s of[-1,1])avDraw(p,avRect(s>0?r*.8:-r*2,-r*.3,s>0?r*2:-r*.8,r*.3),P,d,.006,1);avDraw(p,avDiscT(r),P,d,.007,1);avDraw(p,avStar(r*.95),P,w,.01,1);if(!low)for(const s of[-1,1]){avDraw(p,avRect(s>0?r*.98:-r*1.92,-r*.22,s>0?r*1.92:-r*.98,r*.22),P,w,.01,1);avDraw(p,avRect(s>0?r*.98:-r*1.92,-r*.07,s>0?r*1.92:-r*.98,r*.07),P,c(0x8a2a28),.013,1);}}
 else if(f==='cn'){const y=c(0xc8a640),d=c(0xa02a24);for(const s of[-1,1]){avDraw(p,avRect(s>0?r*.3:-r*1.75,-r*.3,s>0?r*1.75:-r*.3,r*.3),P,y,.006,1);avDraw(p,avRect(s>0?r*.3:-r*1.69,-r*.22,s>0?r*1.69:-r*.3,r*.22),P,d,.009,1);}avDraw(p,avStar(r*1.12),P,y,.011,1);avDraw(p,avStar(r*.96),P,d,.014,1);}
 else{avDraw(p,avStar(r*1.24),P,c(0x9a2a26),.006,1);avDraw(p,avStar(r*1.14),P,c(0xc9ccc8),.009,1);avDraw(p,avStar(r*.98),P,c(0x9a2a26),.012,1);}}
// numbers and letters out of strokes, h = height
const avGl={0:'abcdef',1:'bc',2:'abged',3:'abgcd',4:'fgbc',5:'afgcd',6:'afgedc',7:'abc',8:'abcdefg',9:'gfabcd',A:'efabcg',F:'aefg',H:'fegbc',L:'fed',C:'afed',E:'afged',J:'bcd',P:'feabg',U:'fedcb'};
function avNum(p,s,P,h,m,e=.008){if(!avFI)return;const w=h*.5,t=h*.13,st=h*.72,x0=-(s.length*st-(st-w))/2,Q={a:[0,h-t,w,h],g:[0,h/2-t/2,w,h/2+t/2],d:[0,0,w,t],f:[0,h/2,t,h],e:[0,0,t,h/2],b:[w-t,h/2,w,h],c:[w-t,0,w,h/2]},T=[];[...s].forEach((c,i)=>{for(const k of avGl[c]||''){const q=Q[k],x=x0+i*st;T.push(...avRect(x+q[0],q[1]-h/2,x+q[2],q[3]-h/2));}});avDraw(p,T,P,m,e,1);}
// on the side of a fuselage F at z, a degrees above the middle; s = 1 left, -1 right
const avSide=(F,z,a,s)=>{const q=F.at(z),r=(q[1]+q[2])/2;return(u,v,e)=>F.pt(z-s*u,s>0?a+v/r*57.3:180-a-v/r*57.3,e);};
const avFinP=(a,b,d,z,s)=>{const O=avOn(a,b),k=(a[1]-b[1])<0?-1:1;return(u,v,e)=>O(d+v,z-s*u,e,s*k);};
const avWingP=(a,b,d,z,up=1)=>{const O=avOn(a,b),k=Math.sign(b[0]-a[0]);return(u,v,e)=>O(d+u*k*up,z+v,e,k*up);};
// cuts what f(x,y,z)<0 out of the surfaces in p so far
function avCut(p,f){for(const o of p.children){if(!o.isMesh)continue;o.updateMatrix();const g=o.geometry.index?o.geometry.toNonIndexed():o.geometry,P=g.attributes.position.array,N=g.attributes.normal.array,v=[],n=[],w=new THREE.Vector3();let hit=false;
  for(let i=0;i<P.length;i+=9){const Q=[0,3,6].map(k=>{const a=[P[i+k],P[i+k+1],P[i+k+2]];w.set(...a).applyMatrix4(o.matrix);return{a,n:[N[i+k],N[i+k+1],N[i+k+2]],f:f(w.x,w.y,w.z)};}),add=L=>{for(let k=1;k<L.length-1;k++)for(const q of[L[0],L[k],L[k+1]]){v.push(...q.a);n.push(...q.n);}};
   if(Q.every(q=>q.f>=0)){add(Q);continue;}hit=true;if(Q.every(q=>q.f<0))continue;const L=[];for(let k=0;k<3;k++){const A=Q[k],B=Q[(k+1)%3];if(A.f>=0)L.push(A);if(A.f<0!==B.f<0){const t=A.f/(A.f-B.f);L.push({a:avLerp(A.a,B.a,t),n:avLerp(A.n,B.n,t)});}}add(L);}
  if(hit){const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.setAttribute('normal',new THREE.Float32BufferAttribute(n,3));o.geometry=G;}}}
// ejection seat with a pilot, y = top of the helmet
function avPilot(p,M,y,z,o={}){const q=grp(p,0,y-.15,z),su=dm('plain',o.suit||0x4a5038),hl=dm('plain',o.helmet||0xa9aaa4),st=dm('plain',0x23262a);
 const S=grp(q,0,-.34,-.2);S.rotation.x=-.26;avC(S,.44,.98,.12,st,0,-.12,-.06,.03);avC(S,.34,.26,.16,o.head?dm('plain',o.head):st,0,.36,-.02,.04);for(const s of[-1,1]){avC(S,.05,.86,.2,M.mt,s*.23,-.16,.0,.015);avBar(S,[s*.1,.47,.075],[s*.1,.5,-.05],.012,M.yl);avBar(S,[s*.12,.18,.09],[s*.1,-.34,.17],.022,dm('plain',0x6b6a52));}
 avC(q,.4,.12,.5,st,0,-.86,.1,.03);avRev(q,[[.12,-.2],[.2,-.12],[.215,.05],[.18,.2],[.09,.28]],su,0,-.42,0,14).rotation.set(0,0,0);for(const s of[-1,1]){const a=[s*.21,-.28,-.02],e=[s*.27,-.58,.14],h=[s*.17,-.62,.42];avBar(q,a,e,.058,su,1);avBar(q,e,h,.048,su,1);avBar(q,h,[s*.15,-.61,.5],.04,st,1);avBar(q,[s*.1,-.78,.1],[s*.13,-.72,.56],.085,su,1);}
 const b=new THREE.Mesh(new THREE.SphereGeometry(.15,14,10),hl);b.scale.set(.92,1.02,1.12);q.add(b);avFus([[.182,.02,.02,.015,0,2],[.165,.1,.055,.015,0,2],[.09,.145,.075,.02,0,2.2],[.02,.142,.07,.03,0,2.2]],14).t(q,dm('glass',0x1a1a14));avC(q,.11,.11,.09,M.dk,0,-.1,.13,.02);avBar(q,[0,-.14,.16],[.1,-.42,.16],.018,M.dk,1);}
// cockpit under a canopy C standing on the fuselage F: the skin is cut open, glass goes to the group that is drawn transparent. o.seats = z of the heads
function avPit(g,M,C,F,o={}){if(!avFI){C.t(g,M.gl);return;}
 const I=(x,y,z)=>{const q=C.at(z);if(z<C.L[0][0]||z>C.L[C.L.length-1][0])return 1;return Math.hypot(x/Math.max(q[1],.01),(y-q[3])/Math.max(q[2],.01))-.955+(y<q[3]-.05?9:0);};avCut(g,(x,y,z)=>I(x,y,z));C.t(M.can,M.cg);
 const z0=C.L[0][0],z1=C.L[C.L.length-1][0],E=[],n=30;for(let i=0;i<=n;i++){const z=z0+(z1-z0)*i/n;let a=90,b=0;if(I(...F.pt(z,90))>=0)continue;for(let k=0;k<22;k++){const c=(a+b)/2;if(I(...F.pt(z,c))<0)a=c;else b=c;}const q=F.pt(z,a);E.push(q);}
 if(E.length<4)return;const dk=dm('plain',0x1b1d1f),gy=dm('plain',0x34383a),T=[],W=q=>[-q[0],q[1],q[2]],fl=q=>[q[0]*.92,Math.max(q[1]-.95,F.at(q[2])[3]-F.at(q[2])[2]+.12),q[2]];
 for(let i=0;i<E.length-1;i++){const a=E[i],b=E[i+1];T.push([a,b,fl(b)],[a,fl(b),fl(a)],[W(a),W(b),W(fl(b))],[W(a),W(fl(b)),W(fl(a))],[fl(a),fl(b),W(fl(b))],[fl(a),W(fl(b)),W(fl(a))]);}for(const q of[E[0],E[E.length-1]])T.push([q,W(q),fl(q)],[W(q),W(fl(q)),fl(q)]);
 const m=[0,E.reduce((s,q)=>s+q[1],0)/E.length-.4,(z0+z1)/2];avTri(g,T,gy,q=>[m[0]-q[0],m[1]-q[1],(m[2]-q[2])*.3]);
 for(let i=0;i<E.length-1;i++)for(const s of[1,-1]){const a=E[i],b=E[i+1];avBar(g,[s*a[0],a[1]+.005,a[2]],[s*b[0],b[1]+.005,b[2]],.022,o.rim||M.dk);}
 const at=z=>{let b=E[0];for(const q of E)if(Math.abs(q[2]-z)<Math.abs(b[2]-z))b=q;return b;};
 for(const z of o.seats){const q=C.at(z),e=at(z),w=Math.max(.2,e[0]);avPilot(g,M,q[3]+q[2]-.1,z,o);
  // consoles, instrument panel with its hood and screens, stick
  for(const s of[-1,1]){avC(g,.17,.3,1.0,dk,s*(w-.1),e[1]-.42,z+.12,.02);for(let k=0;k<5;k++)avC(g,.05,.02,.05,k%2?M.st:M.yl,s*(w-.12)+(k%2?.03:-.03),e[1]-.262,z-.2+k*.14,.005);}
  const f=at(z+.86),v=Math.max(.16,f[0]);const y=Math.max(f[1]+.02,Math.min(f[1]+.1,q[3]+q[2]-.42));avL(g,[avQ(z+.72,v*.9,v*.78,f[1]-.5,y),avQ(z+.9,v*.92,v*.6,f[1]-.45,y+.02),avQ(z+1.12,v*.6,v*.3,f[1]-.35,y-.05)],dk);const sc=dm('glass',0x21485a);for(const s of[-1,1])avC(g,v*.62,.2,.02,sc,s*v*.38,y-.17,z+.715,.004);avC(g,.12,.1,.02,sc,0,y-.36,z+.715,.004);avBar(g,[0,e[1]-.85,z+.36],[0,e[1]-.55,z+.4],.022,dk,1);
  if(o.hud&&z===o.seats[0]){avC(g,.2,.05,.16,dk,0,y+.02,z+.84,.01);for(const s of[-1,1])avBar(g,[s*.09,y,z+.84],[s*.085,y+.19,z+.78],.007,dk);const h=box(M.can,.17,.17,.008,M.cg,0,y+.13,z+.8);h.rotation.x=.35;}}
 return E;}
// round jet pipe with petals, liner and flame holder; saw = pointed petals
function avNozF(p,M,r1,r2,l,x,y,z,m,o={}){const q=grp(p,x,y,z),n=o.n||16,A=k=>k/n*2*Math.PI,mt=m||M.bn,li=dm('metal',0x57504a);avRev(q,[[r1*1.03,-.12],[r1*1.045,-.02],[r1,.04]],M.mt,0,0,0,48);
 for(let k=0;k<n;k++){const a=A(k)+.012,b=A(k+1)-.012,c=(a+b)/2,R=(r,g2,zz)=>[Math.cos(g2)*r,Math.sin(g2)*r,zz],z1=-l*.45,r=(r1+r2)*.515,T=[];const col=(g2)=>[R(r1,g2,-.06),R(r,g2,z1),R(r2,g2,-l)],P=[col(a),col(c),col(b)];for(let i=0;i<2;i++)for(let j=0;j<2;j++)T.push([P[i][j],P[i+1][j],P[i+1][j+1]],[P[i][j],P[i+1][j+1],P[i][j+1]]);
  if(o.saw)T.push([R(r2,a,-l),R(r2*.985,c,-l-r2*.24),R(r2,b,-l)]);avTri(q,T,k%2&&o.two?o.two:mt,s=>[s[0],s[1],0]);avTri(q,T.map(t=>t.map(s=>[s[0]*.965,s[1]*.965,s[2]+.002])),li,s=>[-s[0],-s[1],0]);avBar(q,R(r1*.99,a-.012,-.06),R(r2*.99,a-.012,-l*.98),.012,M.dk);}
 avRev(q,[[r2*.8,-l*.12],[r2*.8,-l*.12]],M.bk,0,0,0,24);cyl(q,r2*.93,r2*.93,.02,M.bk,0,0,-l*.16,'z',28);for(const f of[.38,.66]){const t=new THREE.Mesh(new THREE.TorusGeometry(r2*f,.022,6,28),li);t.position.z=-l*.24;q.add(t);}for(let k=0;k<8;k++){const a=k*Math.PI/4;avBar(q,[Math.cos(a)*r2*.12,Math.sin(a)*r2*.12,-l*.23],[Math.cos(a)*r2*.9,Math.sin(a)*r2*.9,-l*.23],.013,li);}avRev(q,[[0,-l*.42],[r2*.1,-l*.3],[r2*.16,-l*.16]],li,0,0,0,14);return q;}
// fan of a jet engine seen through its intake
function avFan(p,M,r,x,y,z,n=20){if(!avFI)return;const q=grp(p,x,y,z);for(let k=0;k<n;k++){const b=box(q,r*.2,r*.8,.02,M.st,0,0,0),a=k/n*2*Math.PI;b.position.set(Math.cos(a)*r*.58,Math.sin(a)*r*.58,0);b.rotation.set(0,0,a-Math.PI/2);b.rotateY(.6);}avRev(q,[[r*.26,-.05],[r*.2,.14],[0,.3]],M.mt,0,0,0,14);}
// small things: static wicks at a rear edge, vortex generators, formation light strip, access panel outline, flush intake
function avWick(p,M,a,b,F){if(!avFI)return;for(const f of F){const q=avLerp(a,b,f);avBar(p,[q[0],q[1],q[3]+.01],[q[0],q[1],q[3]-.16],.006,M.bk);}}
function avProbe(p,F,M,z,s,l=.36){if(!avFI)return;const a=F.pt(z,s>0?-32:212);avBar(p,a,[a[0]+s*.09,a[1]-.03,a[2]+.04],.02,M.st);avBar(p,[a[0]+s*.09,a[1]-.03,a[2]],[a[0]+s*.09,a[1]-.03,a[2]+l],.016,M.st,1);}
function avHatch(p,F,M,z0,z1,a0,a1,m){if(!avFI)return;F.b(p,z0,z0+.014,m||M.ln,.004,a0,a1);F.b(p,z1-.014,z1,m||M.ln,.004,a0,a1);const w=1;for(const a of[a0,a1])F.b(p,z0,z1,m||M.ln,.004,a-w*.4,a+w*.4);}

// ---------------- helicopters ----------------
// door gun on a pintle: turret + pivot
function avDoorGun(root,M,x,y,z,l,n){const tu=grp(root,x,y,z);cyl(tu,.05,.06,.34,M.mt,0,-.2,0,'y',avN(8,5));const pv=grp(tu);avC(pv,.15,.17,.5,M.mt,0,0,.02);if(n>1){for(let k=0;k<n;k++)cyl(pv,.022,.022,l-.3,M.st,Math.cos(k*6.283/n)*.055,Math.sin(k*6.283/n)*.055,.3+(l-.3)/2,'z',5);if(!avLO)for(const z of[.55,l-.12])cyl(pv,.085,.085,.05,M.mt,0,0,z,'z',10);}else cyl(pv,.032,.028,l-.2,M.st,0,0,.2+(l-.2)/2,'z',avN(8,5));
 if(!avLO){box(pv,.16,.2,.26,M.ol,.17,-.02,.05);for(const s of[-1,1])box(pv,.03,.16,.04,M.bk,s*.05,-.02,-.3);}return{turret:tu,pivot:pv,m:mz(pv,0,0,l)};}
function avHeliTeam(g,M,F,z,w=.7){F.b(g,z-w/2,z+w/2,M.tm,.014);}
// UH-60 family: UH-60M (US) and Z-20 (China)
function avHawk(t,lo,cn){const M=avI(t,lo,{sk:cn?0x3f4640:0x434a39,ln:0x2a2f26}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[4.55,.12,.1,-.62,0,2.4],[4.42,.42,.3,-.6,0,2.6],[4.0,.78,.52,-.5,0,3],[3.4,.98,.74,-.34,0,3.6],[2.7,1.1,.92,-.2,0,4.5],[2,1.16,.98,-.16,0,6],[-1.7,1.16,.98,-.16,0,6],[-2.7,.98,.82,-.02,0,4.5],[-3.7,.62,.6,.2,0,3],[-5,.44,.46,.34,0,2.6],[-8.3,.27,.33,.52,0,2.6],[-9.3,.14,.22,.6,0,2.4]],36);F.t(g,sk);
 // cockpit glass: windscreen, side windows, chin windows
 for(const[a,b]of[[40,86],[94,140]])F.b(g,2.75,3.62,M.gl,.014,a,b);for(const[a,b]of[[8,34],[146,172]]){F.b(g,2.82,3.5,M.gl,.014,a,b);F.b(g,2.05,2.72,M.gl,.014,a,b);}for(const[a,b]of[[-62,-28],[208,242]])F.b(g,3.45,4.05,M.gl,.014,a,b);
 // engine deck, engines, exhausts
 const D=avFus([[2.5,.3,.05,.78,0,4],[2.2,.6,.22,.92,0,4],[1.4,.78,.42,1.0,0,5],[-1.9,.72,.42,1.04,0,5],[-3.2,.42,.22,.92,0,4],[-4,.15,.06,.8,0,4]],24);D.t(g,sk);
 for(const s of[-1,1]){avRev(g,[[.2,-1.5],[.3,-1.35],[.36,-.6],[.36,1.0],[.31,1.25],[.26,1.25],[.22,1.0]],sk,s*.92,1.08,-.35,16);cyl(g,.23,.23,.03,M.bk,s*.92,1.08,.72,'z',avN(12,5));if(hi)avRev(g,[[.02,-.1],[.12,.1],[0,.36]],M.st,s*.92,1.08,.72,10);
  avC(g,.62,.5,.95,M.dk,s*1.02,1.0,-1.95);if(hi)for(let i=0;i<4;i++)box(g,.03,.4,.1,M.bk,s*1.335,1.0,-2.28+i*.2);
  // cabin door with windows, step, wheels
  if(hi){for(const z of[1.72,.05])box(g,.02,1.7,.03,M.ln,s*1.165,-.1,z);box(g,.03,.05,3.1,M.ln,s*1.165,.72,.1);for(const z of[1.2,.55])avC(g,.03,.55,.5,M.gl,s*1.16,.22,z,.01);avC(g,.03,.42,.46,M.gl,s*1.16,.22,-.6,.01);box(g,.1,.05,1.5,M.dk,s*1.2,-1.12,1);}else box(g,.03,.5,1.9,M.gl,s*1.17,.22,.3);
  avBar(g,[s*1.05,-.75,2.35],[s*1.42,-1.2,2.1],.07,sk,1);avBar(g,[s*1.12,-.2,2.0],[s*1.4,-1.1,2.1],.05,sk,1);avWheel(g,M,s*1.5,-1.32,2.1,.38,.24);
  // stabilator
  avW(g,M,[s*.1,.5,-8.95,-9.95,.12],[s*2.15,.5,-9.05,-9.85,.07],sk,{tm:[.72,.98]});if(hi){avLamp(g,s*1.18,.1,2.6,s>0?0x8a2020:0x1f7a3a);avBar(g,[s*.35,.95,-3.6],[s*.35,.95,-4.4],.03,M.ln);}}
 // tail pylon with the tail rotor leaning over
 avW(g,M,[0,.45,-7.95,-9.55,.3],[0,2.5,-9.15,-10.05,.16],sk,{tm:[.62,.8]});avBar(g,[0,2.2,-9.62],[.24,2.2,-9.6],.14,sk,1);avBar(g,[0,.25,-7.9],[0,-1.0,-8.35],.06,sk,1);avWheel(g,M,0,-1.15,-8.4,.22,.16);
 avHeliTeam(g,M,F,-5.8,.75);
 if(hi){F.l(g,[2.0,-1.7,-3.7],M.ln);avBall(g,M,.2,0,-1.0,4.15);avAnt(g,M,0,.8,-4.6,.32);avAnt(g,M,0,-1.5,-.6,.3);for(let i=0;i<4;i++)avBar(g,[.42,.62-i*.02,-4.4-i*.8],[.4,.85-i*.02,-4.4-i*.8],.015,M.dk);avBar(g,[.42,.85,-4.4],[.4,.79,-6.8],.015,M.dk);for(const s of[-1,1])avC(g,.18,.3,.32,M.ol,s*.5,.25,-4.7);avBar(g,[0,1.42,2.0],[0,1.72,2.3],.03,M.bk);avBar(g,[.12,.55,3.5],[.45,.35,3.62],.015,M.bk);avBar(g,[-.12,.55,3.5],[-.45,.35,3.62],.015,M.bk);cyl(g,.4,.3,.3,sk,0,1.5,.8,'y',14);
  if(cn){avC(g,.5,.26,.7,sk,0,1.55,-1.4);avBar(g,[-.5,-.7,3.9],[-.5,-.7,5.2],.02,M.dk);}else{avBar(g,[-.55,-.95,2.6],[-.55,-.95,5.6],.045,sk,1);avC(g,.3,.2,.3,M.dk,.3,.62,2.6);}}
 cyl(g,.16,.14,.6,M.mt,0,1.65,.8,'y',avN(12,5));const rotor=avRotor(g,M,0,2,.8,16,cn?5:4,.5,{tip:1,damp:1}),tr=avTr(g,M,.35,2.2,-9.6,3,4,.24,{an:[0,Math.PI,1.2,1.2+Math.PI]});
 const G=avDoorGun(g,M,1.3,-.2,1.6,1.3,6);return{g,turret:G.turret,pivot:G.pivot,rotor,tr,mz:[G.m],maxE:.6,dust:.15};}
DETAIL.us.uh60=(t,lo)=>avHawk(t,lo,false);
DETAIL.cn.uh60=(t,lo)=>avHawk(t,lo,true);
// attack helicopter shared parts: stepped flat canopy, stub wings with stores
function avTandem(g,M,Q){avL(g,Q.map(q=>avQ(q[0],q[1],q[2],q[3],q[4])),M.gl);if(avLO)return;for(const q of Q)if(q[5]!==0){const e=.02;avBar(g,[-q[2]-e,q[4]+e,q[0]],[q[2]+e,q[4]+e,q[0]],.028,M.sk);for(const s of[-1,1])avBar(g,[s*(q[1]+e),q[3],q[0]],[s*(q[2]+e),q[4]+e,q[0]],.028,M.sk);}for(let i=0;i<Q.length-1;i++)for(const s of[-1,1])avBar(g,[s*(Q[i][2]+.015),Q[i][4]+.015,Q[i][0]],[s*(Q[i+1][2]+.015),Q[i+1][4]+.015,Q[i+1][0]],.028,M.sk);}
function avHellfire(g,M,x,y,z,ms,r=.09,l=1.55){if(avLO){for(const b of[0,1])box(g,.5,.16,l*.9,ms,x,y-.06-b*.28,z);return;}avBar(g,[x,y+.12,z-.5],[x,y+.12,z+.4],.045,M.dk);for(const a of[-1,1])for(const b of[0,1]){if(!avLO)box(g,.05,.05,1.2,M.dk,x+a*.13,y+.05-b*.3,z);avMs(g,M,r,l,x+a*.18,y-.06-b*.28,z,ms,{f:[[-.4,2,.24],[.1,1.5,.14]],nose:M.gl,band:M.yl});}}
// two or four tubes with short-range missiles against aircraft at the tip of a stub wing (weapon 4, see extras.js)
function avSam(g,M,x,y,z,L,r,rows,m){const hi=M.hi;avC(g,.05,.1+rows*r*2,.7,M.dk,x,y,z);for(const s of[-1,1])for(let k=0;k<rows;k++){const X=x+s*(r+.03),Y=y+(k-(rows-1)/2)*r*2.3;cyl(g,r,r,L,m,X,Y,z+.1,'z',avN(14,6));if(hi){for(const e of[-1,1])cyl(g,r*1.16,r*1.16,.06,M.dk,X,Y,z+.1+e*(L/2-.05),'z',14);cyl(g,r*.8,r*.8,.02,M.gl,X,Y,z+.1+L/2+.002,'z',12);}}}
DETAIL.us.heli=(t,lo)=>{const M=avI(t,lo,{sk:0x454b39,ln:0x2a2f24}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[4.7,.16,.18,-.42,0,3],[4.5,.36,.34,-.36,0,3.4],[3.8,.46,.46,-.28,0,4],[2.6,.52,.6,-.18,0,4.5],[1.2,.56,.78,-.02,0,4.5],[-1.2,.58,.82,.04,0,4],[-2.7,.48,.64,.12,0,3.4],[-4,.31,.42,.24,0,3],[-6.5,.22,.32,.34,0,3],[-8.4,.17,.26,.42,0,3],[-9.2,.08,.16,.46,0,3]],28);F.t(g,sk);
 avTandem(g,M,[[.35,.44,.3,.6,1.12],[1.1,.47,.34,.5,1.3],[2.05,.47,.32,.4,1.2],[2.2,.47,.32,.3,.82],[3.3,.45,.28,.12,.66],[4.0,.38,.3,.02,.06,0]]);
 // doghouse, engines with their black-hole exhausts
 const D=avFus([[.6,.2,.1,1.0,0,4],[.3,.34,.36,1.02,0,4],[-1.6,.36,.42,1.0,0,4],[-3.2,.2,.24,.76,0,4],[-4.2,.05,.06,.6,0,4]],20);D.t(g,sk);
 for(const s of[-1,1]){avL(g,[[-2.0,.24,.3],[-1.5,.34,.4],[.1,.34,.4],[.45,.26,.3]].map(([z,w,h])=>[[s*.92+w*.7,.78+h,z],[s*.92-w*.7,.78+h,z],[s*.92-w,.78,z],[s*.92-w*.7,.78-h,z],[s*.92+w*.7,.78-h,z],[s*.92+w,.78,z]]),sk);cyl(g,.2,.2,.03,M.bk,s*.92,.78,.46,'z',avN(12,5));if(hi)avRev(g,[[.12,-.02],[.08,.12],[0,.2]],M.mt,s*.92,.78,.46,10);
  avL(g,[[[s*1.02,.62,-2.75],[s*.78,.62,-2.75],[s*.78,.98,-2.75],[s*1.02,.98,-2.75]],[[s*1.12,.5,-1.9],[s*.66,.5,-1.9],[s*.66,1.06,-1.9],[s*1.12,1.06,-1.9]]],M.dk);if(hi)for(const y of[.7,.8,.9])box(g,.24,.03,.02,M.bk,s*.9,y,-2.76);
  // avionics bays along the nose, steps
  avL(g,[[-.6,.1,.1],[-.2,.24,.3],[3.0,.24,.3],[3.7,.08,.1]].map(([z,w,h])=>[[s*(.5+w),-.42+h*.8,z],[s*.42,-.42+h,z],[s*.42,-.42-h,z],[s*(.5+w),-.42-h*.8,z]]),sk);if(hi){for(const z of[.6,1.5,2.4])box(g,.02,.5,.02,M.ln,s*.75,-.42,z);box(g,.07,.03,.4,M.dk,s*.78,-.76,1.1);}
  // stub wing and stores
  avW(g,M,[s*.5,-.02,.75,-.35,.2],[s*2.45,.02,.6,-.3,.13],sk,{tm:[.86,1],fl:[.1,.8,.72]});avPy(g,sk,s*1.35,0,-.2,.15,.7);avPy(g,sk,s*2.05,0,-.2,.15,.7);
  if(s>0){avHellfire(g,M,s*2.05,-.36,.25,M.ol);avPod(g,M,.22,1.6,s*1.35,-.42,.3,M.ol,19);}else{avPod(g,M,.22,1.6,s*2.05,-.42,.3,M.ol,19);avHellfire(g,M,s*1.35,-.36,.25,M.ol);}
  avSam(g,M,s*2.62,-.02,.15,1.6,.055,1,M.ol);
  avBar(g,[s*.55,-.65,2.1],[s*.98,-1.1,1.75],.06,sk,1);avBar(g,[s*.55,-.3,1.7],[s*.95,-1.0,1.72],.045,sk,1);avWheel(g,M,s*1.06,-1.2,1.72,.33,.2);
  avW(g,M,[s*.08,.2,-8.75,-9.55,.1],[s*1.6,.2,-8.9,-9.5,.06],sk,{fl:[.05,.95,.7]});if(hi){avLamp(g,s*2.48,.02,.4,s>0?0x8a2020:0x1f7a3a);avC(g,.12,.2,.3,M.ol,s*.3,.36,-7.2);avBar(g,[s*.46,1.0,.9],[s*.6,1.25,1.0],.02,M.bk);}}
 avW(g,M,[0,.35,-7.9,-9.05,.24],[0,2.15,-8.85,-9.6,.13],sk,{tm:[.62,.9],fl:[.1,.6,.72]});avBar(g,[0,1.3,-9],[.28,1.3,-8.95],.12,sk,1);avBar(g,[0,.2,-8.3],[0,-.75,-8.75],.05,sk,1);avWheel(g,M,0,-.85,-8.8,.18,.13);avHeliTeam(g,M,F,-5.6,.7);
 // sights in the nose
 cyl(g,.2,.2,.42,M.dk,0,-.42,4.75,'y',avN(14,6));for(const s of[-1,1])avC(g,.24,.34,.4,M.dk,s*.24,-.46,4.82);avC(g,.3,.2,.34,M.dk,0,-.06,4.72);if(hi){box(g,.16,.2,.02,M.gl,.25,-.44,5.03);cyl(g,.08,.08,.02,M.gl,-.25,-.44,5.03,'z',10);cyl(g,.07,.07,.02,M.gl,0,-.06,4.9,'z',10);F.l(g,[1.2,-1.2,-2.7,-4],M.ln);avAnt(g,M,0,.6,-5,.3);avAnt(g,M,0,-.75,-1.6,-.25);avBar(g,[0,-.1,4.4],[0,.2,4.75],.02,M.bk);}
 // radar dome over the rotor (does not turn)
 cyl(g,.15,.13,.75,M.mt,0,1.25,.5,'y',avN(12,5));cyl(g,.06,.06,.9,M.mt,0,1.95,.5,'y',avN(8,5));{const q=grp(g,0,2.42,.5);q.rotation.x=-Math.PI/2;avRev(q,[[.2,-.18],[.46,-.14],[.54,0],[.5,.14],[.2,.24],[0,.25]],M.dk,0,0,0,20);}
 const rotor=avRotor(g,M,0,1.5,.5,14,4,.5,{tip:1,damp:1}),tr=avTr(g,M,.3,1.3,-8.9,2.6,4,.22,{an:[0,Math.PI,1.05,1.05+Math.PI]});
 const tu=grp(g,0,-1,3.7),pv=grp(tu);avC(tu,.34,.2,.44,M.mt,0,.2,-.1);avBar(tu,[-.17,.1,0],[-.17,-.06,.05],.04,M.mt);avBar(tu,[.17,.1,0],[.17,-.06,.05],.04,M.mt);avC(pv,.2,.2,.7,M.mt,0,0,-.05);cyl(pv,.045,.04,1.2,M.st,0,0,.88,'z',avN(10,5));if(hi){cyl(pv,.06,.06,.12,M.mt,0,0,1.42,'z',8);cyl(pv,.09,.09,.3,M.mt,0,0,.42,'z',10);box(tu,.1,.14,.5,M.mt,.22,.08,-.3);}
 return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.5),mz(g,2,-.5,1.5),mz(g,-2,-.5,1.5),mz(g,2.68,-.02,1.15)],maxE:.6,dust:.15};};
DETAIL.cn.heli=(t,lo)=>{const M=avI(t,lo,{sk:0x434c49,ln:0x282e2c}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[4.75,.1,.12,-.5,0,3],[4.4,.34,.34,-.42,0,3],[3.6,.46,.5,-.3,0,3],[2.4,.54,.66,-.16,0,3],[1,.58,.82,0,0,3],[-1.2,.6,.86,.06,0,3],[-2.8,.5,.66,.16,0,2.8],[-4.2,.32,.42,.28,0,2.6],[-6.6,.22,.3,.38,0,2.6],[-8.4,.16,.24,.46,0,2.6],[-9.1,.06,.12,.5,0,2.6]],28);F.t(g,sk);
 avTandem(g,M,[[.2,.4,.2,.66,1.06],[.9,.48,.3,.56,1.34],[1.9,.48,.28,.42,1.26],[2.4,.47,.27,.34,1.02],[3.3,.42,.22,.16,.66],[4.05,.32,.26,.0,.05,0]]);
 const D=avFus([[.5,.18,.1,1.06,0,3],[.1,.4,.4,1.06,0,3],[-1.8,.42,.46,1.02,0,3],[-3.4,.22,.24,.8,0,3],[-4.4,.05,.05,.66,0,3]],20);D.t(g,sk);
 for(const s of[-1,1]){avRev(g,[[.17,-1.5],[.27,-1.3],[.36,-.5],[.36,.5],[.3,.85],[.25,.85],[.2,.6]],sk,s*.82,.92,-.5,16);cyl(g,.22,.22,.03,M.bk,s*.82,.92,.24,'z',avN(12,5));if(hi)avRev(g,[[.16,-.1],[.13,.12],[0,.3]],M.dk,s*.82,.92,.2,12);const e=grp(g,s*.98,1.0,-1.95);e.rotation.y=-s*.5;e.rotation.x=.3;cyl(e,.2,.17,.8,M.bn,0,0,0,'z',avN(12,5));cyl(e,.16,.16,.02,M.bk,0,0,-.41,'z',avN(12,5));
  avL(g,[[-.4,.06,.08],[.1,.18,.26],[2.6,.18,.26],[3.3,.05,.08]].map(([z,w,h])=>[[s*(.5+w),-.45+h*.6,z],[s*.42,-.45+h,z],[s*.42,-.45-h,z],[s*(.5+w),-.45-h*.6,z]]),sk);
  avW(g,M,[s*.5,-.02,.75,-.3,.2],[s*2.5,-.12,.6,-.25,.12],sk,{tm:[.86,1],fl:[.1,.8,.72]});avPy(g,sk,s*1.35,-.05,-.24,.15,.7);avPy(g,sk,s*2.05,-.08,-.26,.15,.7);
  if(s>0){avHellfire(g,M,2.05,-.42,.25,M.wh,.085,1.7);avPod(g,M,.24,1.7,1.35,-.48,.3,M.ol,7);}else{avPod(g,M,.24,1.7,-2.05,-.5,.3,M.ol,7);avHellfire(g,M,-1.35,-.4,.25,M.wh,.085,1.7);}
  avSam(g,M,s*2.68,-.14,.1,1.9,.06,2,M.wh);
  avBar(g,[s*.55,-.6,2.0],[s*1.02,-1.12,1.85],.06,sk,1);avBar(g,[s*.55,-.2,1.6],[s*1.0,-1.05,1.8],.045,sk,1);avWheel(g,M,s*1.1,-1.2,1.85,.31,.2);avW(g,M,[s*.08,.45,-7.6,-8.4,.1],[s*1.5,.45,-7.75,-8.35,.06],sk);avS(g,[s*1.5,.05,-7.6,-8.5,.07],[s*1.5,1.0,-7.95,-8.6,.05],sk);if(hi){avC(g,.12,.26,.3,M.dk,s*.62,.35,-1.9);avLamp(g,s*2.53,-.12,.35,s>0?0x8a2020:0x1f7a3a);}}
 avW(g,M,[0,.4,-7.9,-9.05,.24],[0,2.15,-8.95,-9.65,.12],sk,{tm:[.62,.9],fl:[.1,.6,.72]});avBar(g,[0,1.3,-9],[.28,1.3,-8.95],.12,sk,1);avBar(g,[0,.25,-8.2],[0,-.6,-8.7],.05,sk,1);avWheel(g,M,0,-.7,-8.75,.18,.13);avHeliTeam(g,M,F,-5.6,.7);
 avBall(g,M,.27,0,-.42,4.92,M.dk);if(hi){avC(g,.24,.2,.3,M.dk,0,-.02,4.55);cyl(g,.07,.07,.02,M.gl,0,-.02,4.71,'z',10);F.l(g,[1,-1.2,-2.8,-4.2],M.ln);avAnt(g,M,0,.68,-5,.3);avAnt(g,M,0,-.8,-1.6,-.25);avBar(g,[0,.1,4.2],[0,.45,4.45],.02,M.bk);}
 cyl(g,.15,.13,.6,M.mt,0,1.25,.5,'y',avN(12,5));const rotor=avRotor(g,M,0,1.5,.5,14,5,.46,{tip:1,damp:1}),tr=avTr(g,M,.3,1.3,-8.9,2.6,4,.22,{an:[0,Math.PI,.8,.8+Math.PI]});
 const tu=grp(g,0,-1,3.7),pv=grp(tu);cyl(tu,.2,.24,.24,M.mt,0,.2,-.1,'y',avN(14,6));avC(pv,.22,.22,.6,M.mt,0,0,0);cyl(pv,.042,.036,1.2,M.st,0,0,.88,'z',avN(10,5));if(hi){cyl(pv,.055,.055,.14,M.mt,0,0,1.4,'z',8);box(tu,.12,.16,.4,M.mt,.2,.08,-.2);}
 return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.5),mz(g,2,-.5,1.5),mz(g,-2,-.5,1.5),mz(g,2.76,-.1,1.25)],maxE:.6,dust:.15};};
DETAIL.ru.heli=(t,lo)=>{const M=avI(t,lo,{pt:0x4a523e,lt:0x7d8f98,ln:0x2b3028}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.9,.06,.08,-.42,0,2.4],[4.6,.36,.32,-.4,0,2.4],[4,.62,.5,-.32,0,2.8],[3,.84,.66,-.2,0,3.4],[1.6,.9,.78,-.08,0,4],[-1,.84,.8,-.02,0,4],[-2.6,.62,.66,.08,0,3.4],[-4.2,.4,.48,.2,0,2.8],[-6.4,.24,.34,.34,0,2.6],[-7.4,.1,.2,.4,0,2.4]],32);F.t(g,sk,-15,195);F.t(g,M.lt,195,345);
 // side-by-side cockpit
 avL(g,[avQ(.7,.62,.4,.55,1.0),avQ(1.3,.8,.6,.45,1.32),avQ(2.2,.84,.62,.38,1.3),avQ(3.1,.78,.5,.24,.86),avQ(3.7,.66,.52,.1,.2)],M.gl);if(hi){const e=.02;for(const[z,wb,wt,y0,y1]of[[1.3,.8,.6,.45,1.32],[2.2,.84,.62,.38,1.3],[3.1,.78,.5,.24,.86]]){avBar(g,[-wt,y1+e,z],[wt,y1+e,z],.03,sk);for(const s of[-1,1])avBar(g,[s*(wb+e),y0,z],[s*(wt+e),y1+e,z],.03,sk);}avBar(g,[0,1.33,2.2],[0,.88,3.1],.03,sk);avBar(g,[0,.88,3.1],[0,.22,3.7],.03,sk);for(const s of[-1,1]){avBar(g,[s*.62,1.32,2.2],[s*.52,.88,3.1],.03,sk);avBar(g,[s*.62,1.34,1.3],[s*.64,1.32,2.2],.03,sk);}}
 avC(g,1.0,.1,.9,sk,0,1.33,1.75);
 const D=avFus([[.9,.3,.12,1.15,0,3],[.4,.42,.42,1.05,0,3],[-1.6,.42,.44,1.0,0,3],[-3.2,.22,.24,.74,0,3],[-4.4,.06,.05,.62,0,3]],20);D.t(g,sk);
 for(const s of[-1,1]){avRev(g,[[.2,-1.7],[.3,-1.5],[.38,-.6],[.38,.7],[.33,1.0],[.27,1.0],[.22,.8]],sk,s*.86,.86,-.5,16);avRev(g,[[.2,.0],[.3,.12],[.24,.36],[0,.5]],M.dk,s*.86,.86,.4,14);const e=grp(g,s*1.0,.86,-2.05);e.rotation.y=-s*.55;cyl(e,.24,.2,.7,M.bn,0,0,0,'z',avN(12,5));cyl(e,.2,.2,.02,M.bk,0,0,-.36,'z',avN(12,5));
  avW(g,M,[s*.75,.12,.55,-.55,.22],[s*3.1,-.02,.4,-.4,.13],sk,{tm:[.8,.93],fl:[.1,.75,.72]});avRev(g,[[.05,-.8],[.13,-.6],[.13,.5],[.06,.75],[0,.8]],sk,s*3.15,-.03,0,10);avPy(g,sk,s*1.55,.05,-.2,0,.7);avPy(g,sk,s*2.3,.02,-.2,0,.7);
  if(s>0)for(const b of[0,1])for(const a of[-1,0,1]){cyl(g,.085,.085,2.2,M.ol,s*2.3+a*.2,-.3-b*.2,.35,'z',avN(10,5));if(hi){cyl(g,.07,.07,.02,M.rd,s*2.3+a*.2,-.3-b*.2,1.46,'z',8);cyl(g,.07,.07,.02,M.bk,s*2.3+a*.2,-.3-b*.2,-.76,'z',8);}}else avPod(g,M,.28,1.9,s*2.3,-.46,.35,M.ol,19);
  if(s>0)avPod(g,M,.28,1.9,s*1.55,-.46,.35,M.ol,19);else avPod(g,M,.22,1.7,s*1.55,-.4,.35,M.ol,7);
  avPy(g,sk,s*2.95,-.05,-.2,0,.5);avSam(g,M,s*2.95,-.4,.2,1.85,.06,2,M.ol);
  // tail plane with end fins
  avW(g,M,[s*.15,.42,-6.0,-6.9,.1],[s*1.75,.42,-6.1,-6.85,.07],sk,{fl:[.1,.95,.7]});avS(g,[s*1.75,-.1,-5.85,-6.95,.07],[s*1.75,1.15,-6.35,-7.1,.05],sk);avS(g,[s*1.75,-.1,-5.85,-6.95,.07],[s*1.75,1.15,-6.35,-7.1,.05],M.tm,.72,.97,0,1,.012);
  avBar(g,[s*.6,-.5,-1.1],[s*.95,-.95,-1.2],.06,M.lt,1);avWheel(g,M,s*1.02,-1.0,-1.2,.32,.2);if(hi){avLamp(g,s*3.16,-.03,.78,s>0?0x8a2020:0x1f7a3a,.06);avC(g,.14,.24,.6,M.dk,s*.5,.2,-3.6);}}
 avBar(g,[0,-.7,3.0],[0,-1.05,3.1],.05,M.lt,1);avWheel(g,M,0,-1.08,3.1,.2,.24);
 avW(g,M,[0,.45,-5.3,-7.0,.22],[0,1.75,-6.5,-7.4,.12],sk,{tm:[.45,.9],fl:[.05,.4,.7]});avHeliTeam(g,M,F,-4.6,.6);
 // radar nose, sensor ball
 avRev(g,[[.36,-.1],[.3,.1],[.16,.3],[0,.38]],M.dk,0,-.4,4.6,18);avBall(g,M,.26,0,-.9,3.95);avBall(g,M,.15,0,.12,4.35);
 if(hi){F.l(g,[1.6,-1,-2.6],M.ln);avAnt(g,M,0,.75,-4.4,.3);avBar(g,[.45,-.2,4.5],[.45,-.2,5.3],.018,M.dk);avBar(g,[-.45,-.2,4.5],[-.45,-.2,5.3],.018,M.dk);for(const s of[-1,1])box(g,.02,.9,.03,M.ln,s*.93,.0,1.0);}
 cyl(g,.18,.16,.55,M.mt,0,1.5,.5,'y',avN(12,5));const rotor=avRotor(g,M,0,1.7,.5,14,3,.52,{y2:1.1,tip:1,dr:.12});
 const tu=grp(g,.7,-.8,2.4),pv=grp(tu);avC(tu,.3,.3,.9,M.mt,0,.16,.05);avC(pv,.2,.24,1.0,M.mt,.04,0,.1);cyl(pv,.05,.042,1.5,M.st,0,0,1.33,'z',avN(10,5));if(hi){cyl(pv,.075,.075,.22,M.mt,0,0,1.98,'z',8);box(tu,.16,.34,.6,M.dk,.18,.0,-.1);}
 return{g,turret:tu,pivot:pv,rotor,mz:[mz(pv,0,0,2.1),mz(g,2.2,-.5,1.6),mz(g,-2.2,-.5,1.6),mz(g,3.02,-.4,1.3)],maxE:.6,camo:[0x6f6a50,0x343b30],camoScale:.8,dust:.15};};
DETAIL.ru.uh60=(t,lo)=>{const M=avI(t,lo,{pt:0x4d5a44,lt:0x7f929b,ln:0x2e3529}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.7,.3,.3,-.3,0,2.2],[4.45,.7,.68,-.24,0,2.2],[3.9,1.04,.98,-.12,0,2.2],[3.1,1.24,1.18,-.03,0,2.3],[2.2,1.3,1.25,0,0,2.4],[-2.2,1.3,1.25,0,0,2.4],[-3.4,1.12,1.06,.16,0,2.3],[-4.6,.62,.62,.6,0,2.1],[-5.6,.42,.46,.74,0,2],[-10,.24,.28,.95,0,2],[-10.6,.1,.14,1.0,0,2]],40);F.t(g,sk,-18,198);F.t(g,M.lt,198,342);
 // glazed nose
 for(const[a,b]of[[34,62],[66,88],[92,114],[118,146]])F.b(g,3.35,4.25,M.gl,.014,a,b);for(const[a,b]of[[4,30],[150,176]]){F.b(g,3.5,4.2,M.gl,.014,a,b);F.b(g,2.75,3.42,M.gl,.014,a,b);}for(const[a,b]of[[-58,-34],[-30,-4],[184,210],[214,238]])F.b(g,3.7,4.4,M.gl,.014,a,b);
 // engines with dust filters, gearbox housing, exhausts at the sides
 const D=avFus([[2.7,.5,.2,1.4,0,3.4],[2.4,.68,.38,1.45,0,3.4],[-1.6,.68,.46,1.48,0,3.4],[-3.4,.4,.3,1.3,0,3],[-5,.1,.08,1.1,0,3]],24);D.t(g,sk);
 for(const s of[-1,1]){avRev(g,[[.3,-.05],[.33,.1],[.33,.3],[.24,.52],[0,.62]],M.dk,s*.36,1.48,2.6,16);cyl(g,.24,.2,.5,M.bn,s*.82,1.5,-.5,'x',avN(12,5));cyl(g,.17,.17,.02,M.bk,s*1.08,1.5,-.5,'x',avN(10,6));
  // round windows, fuel tanks, stub pylons with pods
  for(let i=0;i<(lo?2:5);i++){const z=1.9-i*.85*(lo?3:1);cyl(g,.24,.24,.06,M.gl,s*1.24,.32,z,'x',avN(14,6));if(hi)cyl(g,.29,.29,.04,M.ln,s*1.235,.32,z,'x',14);}
  avFus([[1.4,.1,.14,-.62,s*1.38,2.6],[1.1,.3,.42,-.6,s*1.38,2.6],[-1.4,.3,.42,-.6,s*1.38,2.6],[-1.75,.08,.14,-.6,s*1.38,2.6]],18).t(g,sk);
  avBar(g,[s*1.3,-.3,.9],[s*2.75,-.2,.9],.06,sk,1);avBar(g,[s*1.3,-.3,-.3],[s*2.75,-.2,-.3],.06,sk,1);avBar(g,[s*1.1,-1.0,.3],[s*2.6,-.25,.3],.045,sk,1);for(const x of[2.05,2.68]){avPod(g,M,.25,1.8,s*x,-.55,.3,M.ol,19);if(hi)box(g,.08,.12,1.2,sk,s*x,-.27,.3);}
  avBar(g,[s*1.0,-.9,-2.5],[s*1.7,-1.35,-2.6],.07,M.lt,1);avBar(g,[s*1.2,.1,-2.4],[s*1.68,-1.3,-2.6],.05,M.lt,1);avWheel(g,M,s*1.78,-1.42,-2.6,.44,.26);avW(g,M,[s*.2,.9,-9.0,-9.75,.12],[s*1.6,.9,-9.15,-9.7,.07],sk,{tm:[.7,.97]});if(hi){avC(g,.14,.4,.5,M.dk,s*.6,.75,-4.9);avLamp(g,s*1.32,.3,3.0,s>0?0x8a2020:0x1f7a3a);box(g,.03,1.5,.03,M.ln,s*1.31,-.05,2.55);}}
 // rear clamshell doors, sliding door
 if(hi){F.l(g,[2.2,-2.2,-3.4,-5.6],M.ln);F.b(g,-3.3,-2.3,M.ln,.01,268.5,271.5);for(const z of[1.65,.75])box(g,.03,1.5,.03,M.ln,1.31,-.1,z);}
 avBar(g,[0,-1,3.4],[0,-1.45,3.5],.07,M.lt,1);for(const s of[-1,1])avWheel(g,M,s*.18,-1.55,3.5,.32,.16);
 avW(g,M,[0,.8,-9.6,-11.0,.34],[0,2.75,-10.6,-11.45,.2],sk,{tm:[.5,.78]});avBar(g,[0,2.6,-10.9],[.3,2.6,-10.82],.16,sk,1);avBar(g,[0,.8,-9.4],[0,.05,-10.1],.04,M.lt,1);avHeliTeam(g,M,F,-7.2,.8);
 if(hi){avBall(g,M,.2,.0,-1.2,4.0);avAnt(g,M,0,1.2,-6.4,.35);avAnt(g,M,0,-1.25,-.6,-.3);avBar(g,[.3,-.4,4.6],[.3,-.4,5.5],.02,M.dk);avBar(g,[-.3,-.4,4.6],[-.3,-.4,5.5],.02,M.dk);avC(g,.5,.3,.9,sk,0,1.98,-1.5);avC(g,.35,.3,.35,M.dk,.0,1.95,2.0);}
 cyl(g,.2,.17,.7,M.mt,0,2.05,.6,'y',avN(12,5));const rotor=avRotor(g,M,0,2.4,.6,19,5,.52,{damp:1,dr:.3}),tr=avTr(g,M,.35,2.6,-10.8,3.4,3,.27);
 const G=avDoorGun(g,M,1.6,-.2,1.8,1.3,1);avBar(g,[1.2,-.36,1.8],[1.6,-.36,1.8],.05,M.mt);return{g,turret:G.turret,pivot:G.pivot,rotor,tr,mz:[G.m],maxE:.6,camo:[0x6d6648,0x343d31],camoScale:.6,dust:.15};};
// ---------------- Cold War helicopters ----------------
function avSkids(g,M,x,y,z0,z1,m){for(const s of[-1,1]){avBar(g,[s*x,y,z0],[s*x,y,z1],.055,m,1);avBar(g,[s*x,y,z1],[s*x,y+.22,z1+.4],.055,m,1);for(const z of[z0+(z1-z0)*.2,z0+(z1-z0)*.75]){avBar(g,[s*x,y,z],[s*x*.72,y+.45,z],.045,m,1);avBar(g,[s*x*.72,y+.45,z],[0,y+.62,z],.045,m,1);}}}
DETAIL.us.uh60_old=(t,lo)=>{const M=avI(t,lo,{sk:0x484f38,ln:0x2c3123}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[3.8,.03,.03,-.64,0,2.2],[3.74,.24,.18,-.62,0,2.2],[3.5,.6,.42,-.52,0,2.3],[3.0,.92,.72,-.34,0,2.6],[2.3,1.12,.98,-.14,0,3],[1.4,1.18,1.04,-.08,0,3.8],[-1.2,1.18,1.04,-.08,0,3.8],[-2.2,.9,.8,.08,0,3],[-3.1,.5,.52,.28,0,2.4],[-4.2,.38,.4,.38,0,2.2],[-7.6,.2,.24,.6,0,2.2],[-8.1,.1,.16,.66,0,2.2]],36);F.t(g,sk);
 for(const[a,b]of[[32,86],[94,148]])F.b(g,2.12,3.05,M.gl,.014,a,b);for(const[a,b]of[[2,28],[152,178]]){F.b(g,2.25,2.85,M.gl,.014,a,b);F.b(g,1.5,2.12,M.gl,.014,a,b);}for(const[a,b]of[[-60,-22],[202,240]])F.b(g,2.75,3.35,M.gl,.014,a,b);for(const[a,b]of[[50,84],[96,130]])F.b(g,1.5,1.98,dm('glass',0x24423a),.012,a,b);
 // engine deck and exhaust
 const D=avFus([[1.2,.2,.08,.96,0,3],[.9,.5,.36,1.05,0,3.4],[-.6,.5,.44,1.08,0,3.4],[-1.5,.44,.36,1.06,0,3],[-2.9,.24,.2,.98,0,2.4]],22);D.t(g,sk);avNoz(g,M,.24,.22,.8,0,1.02,-2.6);
 for(const s of[-1,1]){avC(g,.12,.3,.5,M.bk,s*.5,1.08,.4);if(hi)for(let i=0;i<4;i++)box(g,.03,.3,.03,sk,s*.565,1.08,.24+i*.11);
  // big open door with seats' dark inside, door slid back
  avC(g,.04,1.35,1.75,M.bk,s*1.17,-.12,.35,.01);avC(g,.05,1.42,1.2,sk,s*1.215,-.1,-1.05,.01);avC(g,.03,.5,.42,M.gl,s*1.24,.2,-.78,.01);if(hi){avC(g,.03,.5,.42,M.gl,s*1.24,.2,-1.32,.01);box(g,.03,.04,3.0,M.ln,s*1.2,.66,-.3);box(g,.04,.3,1.5,M.ol,s*1.18,-.55,.35);avLamp(g,s*1.2,.55,1.35,s>0?0x8a2020:0x1f7a3a);avC(g,.1,.03,.5,M.dk,s*1.3,-.98,1.9);}
  avW(g,M,[s*.1,.55,-5.75,-6.4,.1],[s*1.35,.55,-5.85,-6.35,.06],sk,{tm:[.68,.97]});}
 avSkids(g,M,1.25,-1.52,-1.5,2.4,M.sk);
 avW(g,M,[0,.5,-7.1,-8.05,.26],[0,2.35,-8.1,-8.65,.14],sk,{tm:[.55,.78]});avBar(g,[0,2.1,-8.2],[.26,2.1,-8.15],.12,sk,1);avBar(g,[0,.45,-7.9],[0,.05,-8.7],.025,M.dk);avHeliTeam(g,M,F,-4.9,.7);
 if(hi){F.l(g,[1.4,-1.25,-3.1],M.ln);avBar(g,[0,.2,3.4],[0,.45,3.9],.02,M.dk);avAnt(g,M,0,.72,-4,.4);avAnt(g,M,.3,1.4,-.9,.35);avBar(g,[.25,.88,-3.4],[.2,.92,-7.3],.04,sk);avBar(g,[-.35,.55,2.9],[-.05,.35,3.05],.014,M.bk);avBar(g,[.35,.55,2.9],[.05,.35,3.05],.014,M.bk);avBall(g,M,.1,0,-1.18,2.4);}
 cyl(g,.09,.08,.9,M.mt,0,1.8,0,'y',avN(12,5));const rotor=avRotor(g,M,0,2.15,0,14.6,2,.56,{dr:.1});if(hi)avBar(rotor,[0,.28,-1.35],[0,.28,1.35],.035,M.mt);
 const tr=avTr(g,M,.3,2.1,-8.1,2.5,2,.24),G=avDoorGun(g,M,1.2,-.3,.9,1.2,1);avBar(g,[.95,-.5,.9],[1.2,-.48,.9],.05,M.mt);
 return{g,turret:G.turret,pivot:G.pivot,rotor,tr,mz:[G.m],maxE:.6,dust:.25};};
DETAIL.us.heli_old=(t,lo)=>{const M=avI(t,lo,{pt:0x4b5539,ln:0x2b3022}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.55,.06,.08,-.5,0,2.4],[4.3,.26,.26,-.46,0,2.6],[3.5,.42,.42,-.38,0,3],[2.4,.47,.56,-.26,0,3.4],[1,.49,.72,-.1,0,3.8],[-1.4,.52,.78,-.02,0,3.4],[-2.6,.42,.6,.1,0,3],[-3.6,.3,.42,.24,0,2.4],[-7.8,.15,.22,.44,0,2.2],[-8.5,.07,.12,.5,0,2.2]],28);F.t(g,sk);
 // long narrow canopy, two seats in steps
 const C=avFus([[3.75,.1,.06,-.06,0,2.4],[3.3,.34,.36,-.02,0,2.6],[2.4,.42,.66,.06,0,2.8],[1.5,.44,.92,.12,0,2.8],[.7,.42,.98,.12,0,2.8],[.1,.34,.8,.12,0,2.8]],22);C.t(g,M.gl);for(const z of[2.95,2.1,1.25,.45])C.b(g,z-.04,z+.04,sk,.014,-5,185);C.b(g,.12,3.4,sk,.012,86,94);
 const D=avFus([[.5,.2,.2,.95,0,3],[0,.36,.5,.92,0,3],[-1.6,.42,.5,.92,0,3],[-2.6,.36,.4,.92,0,2.6],[-3.0,.3,.3,.94,0,2.4]],22);D.t(g,sk);avNoz(g,M,.29,.26,.7,0,.96,-2.95);
 for(const s of[-1,1]){avC(g,.14,.32,.5,M.bk,s*.42,.85,-.3);if(hi)for(let i=0;i<3;i++)box(g,.04,.3,.03,sk,s*.49,.85,-.42+i*.13);
  avW(g,M,[s*.45,-.06,.35,-.55,.18],[s*1.72,-.06,.15,-.45,.1],sk,{tm:[.86,1]});avPy(g,sk,s*1.05,-.1,-.2,-.1,.6);avPy(g,sk,s*1.55,-.1,-.2,-.1,.6);
  if(s>0){avPod(g,M,.2,1.5,1.05,-.4,0,M.ol,7);for(const a of[-1,1])for(const b of[0,1]){avBar(g,[1.6+a*.13,-.32-b*.26,-.75],[1.6+a*.13,-.32-b*.26,.7],.105,M.ol,1);if(hi)cyl(g,.085,.085,.02,M.bk,1.6+a*.13,-.32-b*.26,.71,'z',8);}}else{avPod(g,M,.24,1.7,-1.05,-.44,0,M.ol,19);avPod(g,M,.2,1.5,-1.55,-.4,0,M.ol,7);}
  avW(g,M,[s*.1,.42,-5.7,-6.35,.09],[s*1.1,.42,-5.8,-6.3,.06],sk);if(hi)avLamp(g,s*.5,.2,-1.6,s>0?0x8a2020:0x1f7a3a);}
 avSkids(g,M,.95,-1.48,-1.2,1.9,M.sk);
 avW(g,M,[0,.42,-7.6,-8.7,.22],[0,2.15,-8.75,-9.3,.12],sk,{tm:[.45,.72]});avBar(g,[0,1.95,-8.9],[.26,1.95,-8.85],.11,sk,1);avBar(g,[0,.4,-8.3],[0,.0,-9.0],.025,M.dk);avHeliTeam(g,M,F,-5.0,.6);
 // telescopic sight in the nose
 cyl(g,.17,.17,.3,M.dk,0,-.5,4.35,'y',avN(14,6));cyl(g,.13,.13,.24,M.dk,0,-.5,4.55,'z',avN(12,5));if(hi){cyl(g,.1,.1,.02,M.gl,0,-.5,4.68,'z',12);F.l(g,[1,-1.4,-3.6],M.ln);avBar(g,[0,-.1,4.1],[0,.1,4.6],.018,M.dk);avAnt(g,M,0,.72,-4.6,.3);avBar(g,[.18,.72,-3.7],[.14,.74,-7.6],.035,sk);}
 cyl(g,.09,.08,.8,M.mt,0,1.65,-.4,'y',avN(12,5));const rotor=avRotor(g,M,0,2,-.4,13.4,2,.66,{dr:.1}),tr=avTr(g,M,.28,1.95,-8.8,2.5,2,.24);
 const tu=grp(g,0,-.9,3),pv=grp(tu);cyl(tu,.2,.27,.3,M.mt,0,.12,0,'y',avN(16,6));avC(pv,.17,.17,.4,M.mt,0,0,.1);for(let k=0;k<(lo?1:3);k++){const a=k*2.094;cyl(pv,lo?.05:.025,lo?.05:.025,1,M.st,lo?0:Math.cos(a)*.045,lo?0:Math.sin(a)*.045,.8,'z',6);}if(hi)for(const z of[.55,1.2])cyl(pv,.075,.075,.05,M.mt,0,0,z,'z',10);
 return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.3),mz(g,1.6,-.4,.8),mz(g,-1.05,-.4,1)],maxE:.6,camo:[0x6d5c3e,0x363d2b],camoScale:.7,dust:.25};};
// Mi-4 / Z-5: engine in the nose, pilots on top of it, gun under the belly
function avMi4(t,lo,cn){const M=avI(t,lo,{pt:cn?0x5c6a4a:0x515e42,lt:0x7f929b,ln:0x323a2a}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.3,.4,.42,-.3,0,2],[4.1,.72,.72,-.3,0,2],[3.5,.98,.98,-.24,0,2.1],[2.6,1.06,1.12,-.1,0,2.4],[1.4,1.08,1.16,-.04,0,3.2],[-1.6,1.08,1.16,-.04,0,3.2],[-2.8,.98,1.0,.06,0,2.8],[-3.8,.66,.72,.34,0,2.4],[-4.8,.42,.5,.52,0,2.1],[-8.2,.24,.28,.72,0,2],[-8.8,.12,.16,.76,0,2]],36);F.t(g,sk,-20,200);F.t(g,M.lt,200,340);
 // engine cooling opening in the nose
 cyl(g,.36,.36,.03,M.bk,0,-.3,4.31,'z',avN(20,8));if(hi){for(let k=0;k<7;k++){const a=k*Math.PI/7;avBar(g,[Math.cos(a)*.38,-.3+Math.sin(a)*.38,4.34],[-Math.cos(a)*.38,-.3-Math.sin(a)*.38,4.34],.012,M.st);}}
 // raised cockpit
 const C=avFus([[3.55,.3,.1,.62,0,2.6],[3.2,.72,.42,.78,0,2.8],[2.6,.88,.66,.86,0,3],[1.9,.9,.72,.88,0,3.2],[1.3,.84,.66,.9,0,3.2]],26);C.t(g,sk);for(const[a,b]of[[30,58],[62,88],[92,118],[122,150]])C.b(g,2.6,3.3,M.gl,.014,a,b);for(const[a,b]of[[2,28],[152,178]]){C.b(g,2.62,3.12,M.gl,.014,a,b);C.b(g,1.95,2.54,M.gl,.014,a,b);}
 const D=avFus([[1.6,.7,.6,1.0,0,3],[.9,.74,.66,1.12,0,3],[-.4,.62,.6,1.14,0,3],[-1.8,.4,.4,1.0,0,2.6],[-3.2,.1,.1,.86,0,2.4]],22);D.t(g,sk);
 for(const s of[-1,1]){for(let i=0;i<(lo?2:4);i++){const z=1.0-i*.8*(lo?2:1);cyl(g,.2,.2,.05,M.gl,s*1.07,.22,z,'x',avN(14,6));if(hi)cyl(g,.25,.25,.03,M.ln,s*1.07,.22,z,'x',14);}
  avC(g,.05,.12,.7,M.bn,s*1.02,-.35,2.7);if(hi)avLamp(g,s*1.1,.1,2.0,s>0?0x8a2020:0x1f7a3a);avBar(g,[s*.6,-1.0,2.8],[s*.72,-1.3,2.85],.05,M.lt,1);avWheel(g,M,s*.76,-1.4,2.85,.28,.16);
  avBar(g,[s*1.0,.4,-1.2],[s*1.5,-1.2,-1.3],.05,M.lt,1);avBar(g,[s*.9,-.95,-1.0],[s*1.5,-1.2,-1.3],.06,M.lt,1);avWheel(g,M,s*1.6,-1.24,-1.3,.43,.2);avW(g,M,[s*.15,.75,-6.9,-7.6,.1],[s*1.45,.75,-7.0,-7.55,.06],sk,{tm:[.68,.97]});}
 // gunner's gondola
 avFus([[1.45,.16,.1,-1.28,0,2.6],[1.1,.34,.22,-1.28,0,2.6],[-.6,.34,.22,-1.26,0,2.6],[-1.4,.1,.08,-1.18,0,2.6]],18).t(g,M.lt);if(hi)avC(g,.6,.16,.5,M.gl,0,-1.3,.85,.04);
 avW(g,M,[0,.65,-7.8,-9.0,.28],[0,2.55,-8.75,-9.45,.16],sk,{tm:[.5,.78]});avBar(g,[0,2.4,-8.95],[.28,2.4,-8.9],.14,sk,1);avBar(g,[0,.55,-8.2],[0,.0,-8.8],.03,M.dk);avHeliTeam(g,M,F,-5.9,.75);
 if(hi){F.l(g,[2.5,-1.6,-2.8,-4.8],M.ln);for(const z of[-1.7,-.75])box(g,.03,1.4,.03,M.ln,1.09,-.1,z);avAnt(g,M,0,1.0,-5.2,.35);avBar(g,[0,1.45,1.4],[0,1.0,-8.4],.01,M.bk);avBar(g,[.8,.2,3.3],[.8,.2,4.6],.018,M.dk);}
 cyl(g,.2,.15,.6,M.mt,0,2.0,.4,'y',avN(12,5));const rotor=avRotor(g,M,0,2.35,.4,17,4,.5,{damp:1,dr:.3}),tr=avTr(g,M,.3,2.4,-8.9,2.9,3,.24);
 const tu=grp(g,0,-1.35,1.6),pv=grp(tu);cyl(tu,.13,.13,.12,M.mt,0,.02,0,'y',avN(10,5));cyl(pv,.04,.03,1.1,M.st,0,0,.6,'z',avN(8,5));if(hi){box(pv,.1,.12,.4,M.mt,0,0,0);cyl(pv,.045,.045,.4,M.mt,0,0,.4,'z',8);}
 return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.2)],maxE:.6,camo:cn?[0x4b573c,0x66724f]:[0x5f5c40,0x3c4733],camoScale:.6,dust:.3};}
DETAIL.cn.uh60_old=(t,lo)=>avMi4(t,lo,true);
DETAIL.ru.uh60_old=(t,lo)=>avMi4(t,lo,false);
DETAIL.cn.heli_old=(t,lo)=>{const M=avI(t,lo,{pt:0x55613f,ln:0x30382a}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.7,.08,.06,-.42,0,2.2],[4.35,.42,.32,-.38,0,2.3],[3.6,.78,.6,-.24,0,2.5],[2.6,.96,.82,-.06,0,2.8],[1.4,1.0,.92,.0,0,3.2],[-.8,1.0,.9,.02,0,3.2],[-2,.8,.72,.14,0,2.8],[-3.2,.46,.48,.3,0,2.4],[-5.8,.28,.34,.42,0,2.2],[-6.4,.26,.4,.46,0,2.2],[-7.0,.22,.4,.5,0,2.2]],34);F.t(g,sk);
 for(const[a,b]of[[34,87],[93,146]])F.b(g,2.5,3.6,M.gl,.014,a,b);for(const[a,b]of[[2,30],[150,178]]){F.b(g,2.45,3.25,M.gl,.014,a,b);F.b(g,1.35,2.3,M.gl,.014,a,b);F.b(g,.1,1.15,M.gl,.014,a,b);}for(const[a,b]of[[-50,-16],[196,230]])F.b(g,3.35,3.95,M.gl,.014,a,b);
 const D=avFus([[1.6,.3,.06,.86,0,3],[1.2,.6,.34,.94,0,3.2],[-1.4,.62,.4,.96,0,3.2],[-2.6,.42,.3,.84,0,2.8],[-3.6,.1,.06,.7,0,2.4]],24);D.t(g,sk);
 for(const s of[-1,1]){avC(g,.06,.3,.6,M.bk,s*.62,1.0,.4);const e=grp(g,s*.3,1.1,-2.3);e.rotation.x=.25;e.rotation.y=-s*.2;cyl(e,.2,.18,.7,M.bn,0,0,0,'z',avN(12,5));cyl(e,.15,.15,.02,M.bk,0,0,-.36,'z',avN(12,5));
  // weapon beam: missiles left, rocket pod right
  avBar(g,[s*.8,-.5,.3],[s*2.2,-.42,.3],.06,M.dk);avSam(g,M,s*2.22,-.28,.2,1.8,.055,1,M.wh);avPod(g,M,.23,1.6,s*1.4,-.62,.35,M.ol,s>0?7:19);for(const b of[0,1]){avBar(g,[s*1.88,-.5-b*.28,-.6],[s*1.88,-.5-b*.28,1.1],.115,M.ol,1);if(hi)cyl(g,.1,.1,.02,M.rd,s*1.88,-.5-b*.28,1.11,'z',8);}
  avW(g,M,[s*.2,.4,-5.6,-6.35,.1],[s*1.5,.4,-5.7,-6.3,.07],sk);avS(g,[s*1.5,.0,-5.45,-6.4,.07],[s*1.5,1.1,-5.95,-6.6,.05],sk);avS(g,[s*1.5,.0,-5.45,-6.4,.07],[s*1.5,1.1,-5.95,-6.6,.05],M.tm,.68,.96,0,1,.012);
  if(hi){F.b(g,2.36,2.39,M.ln,.012,-40,40);F.b(g,1.23,1.26,M.ln,.012,-40,40);F.b(g,2.36,2.39,M.ln,.012,140,220);F.b(g,1.23,1.26,M.ln,.012,140,220);avLamp(g,s*1.02,.0,-1.0,s>0?0x8a2020:0x1f7a3a);}}
 // tail with the fan inside the fin
 avRev(g,[[.6,-.2],[.72,-.14],[.72,.14],[.6,.2],[.6,-.2]],sk,0,.45,-7.1,avN(22,18)).rotation.set(0,0,-Math.PI/2);cyl(g,.61,.61,.2,M.bk,0,.45,-7.1,'x',avN(20,9));if(hi){for(const s of[-1,1]){for(let k=0;k<10;k++){const a=k*.628;avBar(g,[s*.12,.45+Math.cos(a)*.12,-7.1+Math.sin(a)*.12],[s*.12,.45+Math.cos(a)*.57,-7.1+Math.sin(a)*.57],.03,M.st);}cyl(g,.16,.16,.3,M.mt,0,.45,-7.1,'x',12);}}
 avW(g,M,[0,.95,-6.75,-7.75,.3],[0,2.4,-7.5,-8.1,.16],sk,{tm:[.45,.9]});avS(g,[0,-.1,-6.9,-7.5,.2],[0,-.5,-7.2,-7.6,.12],sk);avHeliTeam(g,M,F,-4.5,.6);
 avBall(g,M,.17,.0,1.06,1.7);if(hi){F.l(g,[-.8,-2,-3.2],M.ln);avAnt(g,M,0,.78,-4.0,.3);avBar(g,[0,-.6,4.3],[0,-.6,5.1],.018,M.dk);}
 cyl(g,.14,.12,.5,M.mt,0,1.55,.1,'y',avN(12,5));const rotor=avRotor(g,M,0,1.85,.1,12,4,.42,{tip:1});
 const tu=grp(g,0,-.9,1.8),pv=grp(tu);avC(tu,.9,.1,.3,M.dk,0,.02,-.1);avC(pv,.18,.2,.9,M.mt,.4,0,-.05);cyl(pv,.035,.03,.8,M.st,.4,0,.72,'z',avN(8,5));if(hi)cyl(pv,.05,.05,.12,M.mt,.4,0,1.04,'z',8);
 return{g,turret:tu,pivot:pv,rotor,mz:[mz(pv,.4,0,1.1),mz(g,1.75,-.55,1.4),mz(g,-1.75,-.55,1.4),mz(g,2.28,-.28,1.25)],maxE:.5,camo:[0x6e6446,0x39442f],camoScale:.7,dust:.25};};
DETAIL.ru.heli_old=(t,lo)=>{const M=avI(t,lo,{pt:0x7d7350,lt:0x7f97a2,ln:0x3a3a2a}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[4.9,.12,.12,-.55,0,2.4],[4.65,.36,.36,-.52,0,2.5],[3.9,.5,.58,-.44,0,3],[2.8,.58,.74,-.34,0,3.4],[1.8,.72,.86,-.16,0,3.8],[.9,.86,.98,-.02,0,4],[-2,.86,.98,.02,0,4],[-3.2,.62,.78,.16,0,3.2],[-4.4,.4,.5,.34,0,2.6],[-9,.2,.28,.62,0,2.4],[-9.7,.08,.16,.68,0,2.4]],34);F.t(g,sk,-24,204);F.t(g,M.lt,204,336);
 // two bubble canopies: gunner in front and low, pilot behind and high
 for(const[z0,z1,h,y]of[[2.95,4.6,.72,.05],[1.35,3.05,.92,.42]]){const C=avCan(g,M,z0,z1,.5,h,y,{k:.5,p:2.6});C.b(g,z1-.72,z1-.64,sk,.014,0,180);C.b(g,z0+.45,z0+.52,sk,.014,0,180);if(hi){C.b(g,z1-.66,z1-.12,sk,.012,60,64);C.b(g,z1-.66,z1-.12,sk,.012,116,120);}avC(g,.84,.12,z1-z0-.35,sk,0,y-.02,(z0+z1)/2,.04);}
 const D=avFus([[1.6,.4,.16,1.0,0,3],[1.2,.58,.4,1.12,0,3.2],[-1.6,.58,.46,1.14,0,3.2],[-3.2,.36,.3,.98,0,2.8],[-4.6,.08,.08,.8,0,2.4]],24);D.t(g,sk);
 for(const s of[-1,1]){avRev(g,[[.27,-.1],[.29,.1],[.24,.36],[.12,.5],[0,.53]],M.dk,s*.3,1.18,1.55,14);cyl(g,.2,.17,.5,M.bn,s*.72,1.18,-1.1,'x',avN(12,5));cyl(g,.14,.14,.02,M.bk,s*.98,1.18,-1.1,'x',avN(10,5));
  // drooping stub wings: rocket pods inside, missiles at the end
  avW(g,M,[s*.75,.35,.0,-1.35,.22],[s*3.0,-.38,-.25,-1.2,.13],sk,{tm:[.62,.82],fl:[.05,.6,.74]});avS(g,[s*3.02,-.3,-.15,-1.2,.07],[s*3.02,-.82,-.25,-1.1,.06],sk);for(const a of[-1,1]){const x=s*3.02+a*.16;avMs(g,M,.09,1.8,x,-.72,-.6,M.ol,{f:[[-.35,2,.3]],nose:M.dk});avBar(g,[s*3.02,-.72,-.6],[x,-.72,-.6],.04,M.dk);}
  avPy(g,sk,s*1.35,.12,-.16,-.6,.8);avPy(g,sk,s*2.0,-.08,-.3,-.6,.8);avPod(g,M,.25,1.8,s*1.35,-.38,-.55,M.ol,19);avPod(g,M,.25,1.8,s*2.0,-.52,-.55,M.ol,19);
  // cabin windows, gear, steps
  if(hi){for(let i=0;i<3;i++)avC(g,.03,.36,.3,M.gl,s*.87,.3,.85-i*.5,.01);box(g,.03,1.3,.03,M.ln,s*.87,-.05,1.12);box(g,.03,1.3,.03,M.ln,s*.87,-.05,-.36);box(g,.03,.03,1.5,M.ln,s*.87,-.0,.38);avLamp(g,s*3.02,-.32,-.12,s>0?0x8a2020:0x1f7a3a);}else box(g,.03,.36,1.3,M.gl,s*.87,.3,.35);
  avBar(g,[s*.6,-.7,-2.0],[s*1.0,-1.2,-1.8],.06,M.lt,1);avWheel(g,M,s*1.05,-1.3,-1.8,.38,.22);avW(g,M,[s*.12,.55,-8.0,-8.95,.12],[s*1.65,.55,-8.15,-8.9,.07],sk,{tm:[.7,.97]});}
 avBar(g,[0,-1.0,2.5],[0,-1.35,2.6],.06,M.lt,1);for(const s of[-1,1])avWheel(g,M,s*.14,-1.42,2.6,.26,.13);
 avW(g,M,[0,.55,-8.6,-10.0,.3],[0,2.65,-9.75,-10.6,.17],sk,{tm:[.5,.78]});avBar(g,[0,2.5,-10.05],[-.28,2.5,-10],.15,sk,1);avBar(g,[0,.45,-9.2],[0,-.3,-9.9],.04,M.lt,1);avHeliTeam(g,M,F,-6.3,.75);
 if(hi){F.l(g,[1.8,-2,-3.2,-4.4],M.ln);avBar(g,[.42,-.1,4.2],[.42,.0,5.9],.022,M.dk);avBar(g,[.42,0,5.6],[.42,.16,5.6],.014,M.dk);avAnt(g,M,0,.95,-5.2,.35);avC(g,.2,.26,.7,M.dk,-.32,-1.0,3.9);avC(g,.16,.2,.5,M.dk,.32,-1.0,3.7);for(const s of[-1,1])avC(g,.14,.3,.5,M.dk,s*.44,.4,-4.6);avC(g,.4,.22,.8,sk,0,1.6,-1.6);}
 cyl(g,.18,.16,.6,M.mt,0,1.85,-.4,'y',avN(12,5));const rotor=avRotor(g,M,0,2.2,-.4,16.5,5,.5,{damp:1,dr:.3}),tr=avTr(g,M,-.32,2.5,-10,3.2,3,.26);
 const tu=grp(g,0,-1.05,4.1),pv=grp(tu);cyl(tu,.18,.24,.26,M.mt,0,.1,0,'y',avN(14,6));cyl(pv,.1,.1,.4,M.mt,0,0,.12,'z',avN(12,5));for(let k=0;k<(lo?1:4);k++){const a=k*Math.PI/2+.78;cyl(pv,lo?.06:.024,lo?.06:.024,.85,M.st,lo?0:Math.cos(a)*.045,lo?0:Math.sin(a)*.045,.72,'z',5);}if(hi)cyl(pv,.08,.08,.05,M.mt,0,0,1.1,'z',10);
 return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.2),mz(g,3,-.55,.5),mz(g,-1.9,-.45,.5)],maxE:.5,camo:[0x47563a,0x333c2c],camoScale:.6,dust:.2};};
// ---------------- jets ----------------
// zigzag line on a surface: points on the fuselage [z,angle]
function avZig(g,M,F,Q){if(avLO)return;for(let i=0;i<Q.length-1;i++){const n=Math.max(1,Math.round(Math.abs(Q[i+1][1]-Q[i][1])/12));for(let k=0;k<n;k++){const a=avLerp(Q[i],Q[i+1],k/n),b=avLerp(Q[i],Q[i+1],(k+1)/n);avBar(g,F.pt(a[0],a[1],.002),F.pt(b[0],b[1],.002),.008,M.ln);}}}
// side section of an air intake body, outside corner points given as [x,y] on the left side
const avSec=(s,z,P,dz)=>P.map(([x,y],i)=>[s*x,y,z+(dz?dz[i]:0)]);
DETAIL.us.jet=(t,lo)=>{const M=avI(t,lo,{sk:0x6a7178,ln:0x4b5157,gl:0x2c2a20,cg:0x5a4c26,fine:1}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[10.6,.02,.02,-.1,0,2],[10.0,.24,.2,-.08,0,2.1],[8.8,.6,.48,0,0,2.3],[7.4,.86,.7,.08,0,2.5],[5.6,.98,.82,.1,0,2.7],[4,1.08,.82,.08,0,2.8],[2,1.18,.82,.06,0,3],[-2,1.18,.8,.03,0,3],[-4.6,1.04,.8,0,0,2.7],[-6.4,.94,.8,0,0,2.3],[-6.8,.92,.8,0,0,2.2]],36);F.t(g,sk);
 avCan(g,M,4.5,8.1,.55,.68,.52,{fr:[6.9],k:.55,F,seats:[6.2],helmet:0x3a3d40,suit:0x4c5340});avRev(g,[[.0,-.1],[.0,.0]],sk);avFus([[4.9,.5,.5,.62,0,2.4],[3.6,.66,.42,.62,0,2.6],[1,.6,.3,.68,0,2.6],[-2,.3,.12,.76,0,2.4]],20).t(g,sk);
 for(const s of[-1,1]){
  // diverterless intake with its bump, shoulder running back to the tail
  const P=(z,a,b,c)=>avSec(s,z,[[.6,b],[a*.86,b*.9],[a,.02],[a*.84,-c*.92],[.6,-c]]);
  avDuct(g,[P(-6.2,1.18,.28,.36),P(-4.2,1.38,.42,.52),P(-1,1.54,.5,.66),P(2,1.56,.52,.7),avSec(s,4.55,[[.7,.5],[1.26,.44],[1.44,.0],[1.22,-.54],[.7,-.64]],[.35,0,-.25,.1,.4])],sk,M.bk,.88,.7);avFus([[5.4,.03,.06,-.06,s*.94],[4.6,.18,.34,-.06,s*.92],[3.8,.22,.4,-.06,s*.94]],12).t(g,sk);
  avW(g,M,[s*1.36,.08,2.7,-3.9,.4],[s*6.6,.1,-1.75,-3.35,.1],sk,{tm:[.56,.68],fl:[.06,.95,.78],cut:[.06,.5,.95],sl:.1});
  avS(g,[s*1.0,.26,4.2,2.2,.12],[s*1.5,.1,2.6,1.6,.1],sk);if(avFI){const A=[s*1.36,.08,2.7,-3.9,.4],B=[s*6.6,.1,-1.75,-3.35,.1],f0=[s*1.08,.45,-3.4,-6.1,.26],f1=[s*2.35,2.5,-5.7,-7.1,.08],ed=dm('skin',0x596067),fl=dm('plain',0xa9ad7c);
   // darker edges, national marking, tail code, formation lights, sensor windows, bay doors, wicks
   avS(g,A,B,ed,.0,1,0,.045,.003);avS(g,A,B,ed,.0,1,.955,1,.003);avS(g,f0,f1,ed,0,1,0,.06,.003);avS(g,f0,f1,ed,0,1,.93,1,.003);avS(g,[s*1.28,-.02,-4.9,-7.4,.2],[s*3.95,-.02,-6.9,-8.2,.06],ed,0,1,0,.07,.003);
   avInsig(g,'us',avWingP(A,B,1.7,-1.5),.34,0x555c62);avInsig(g,'us',avSide(F,3.7,14,s),.2,0x555c62);avNum(g,'AF',avFinP(f0,f1,1.35,-5.9,s),.3,ed);avNum(g,'524',avFinP(f0,f1,.95,-5.6,s),.16,ed);avNum(g,'24',avSide(F,8.6,2,s),.16,ed);
   F.b(g,7.9,8.5,fl,.006,s>0?8:167,s>0?13:172);avS(g,f0,f1,fl,.3,.62,.42,.47,.004);F.b(g,8.75,8.95,M.gl,.008,s>0?22:148,s>0?32:158);F.b(g,3.95,4.15,M.gl,.008,s>0?52:118,s>0?62:128);avWick(g,M,A,B,[.55,.7,.85,.97]);avWick(g,M,f0,f1,[.4,.7,.95]);
   for(const[z0,z1]of[[-3.4,-1.6],[-1.4,-.2]])avHatch(g,F,M,z0,z1,s>0?24:140,s>0?40:156);avProbe(g,F,M,9.0,s);for(const z of[1.4,-2.2])avC(g,.09,.07,.24,sk,s*.95,.72,z,.02);}
  // tail booms, stabilators, leaning fins
  avL(g,[[-7.5,.06,.05],[-6.6,.14,.14],[-3.6,.2,.28]].map(([z,w,h])=>[[s*(1.26+w),.0+h*.4,z],[s*1.26,h,z],[s*(1.26-w),.0,z],[s*1.26,-h,z]]),sk);avW(g,M,[s*1.28,-.02,-4.9,-7.4,.2],[s*3.95,-.02,-6.9,-8.2,.06],sk);
  avW(g,M,[s*1.08,.45,-3.4,-6.1,.26],[s*2.35,2.5,-5.7,-7.1,.08],sk,{tm:[.7,.9],fl:[.08,.68,.68]});
  if(hi){avLamp(g,s*6.6,.1,-1.9,s>0?0x8a2020:0x1f7a3a);avZig(g,M,F,[[3.4,270+s*14],[3.1,270+s*24],[3.4,270+s*36],[-1.4,270+s*36],[-1.7,270+s*24],[-1.4,270+s*14],[3.4,270+s*14]]);avBar(g,[s*3.4,-.12,.2],[s*3.4,-.12,-2.4],.05,sk);avS(g,[s*5.1,.0,-1,-2.6,.08],[s*5.1,-.14,-1.2,-2.4,.05],sk);}}
 // gun fairing on the left, sensor under the nose, nozzle
 avFus([[6.9,.04,.04,.4,.76,2],[6.2,.15,.15,.4,.8,2],[4.6,.19,.17,.42,.9,2],[3.2,.08,.08,.46,.96,2]],12).t(g,sk);if(hi)cyl(g,.05,.05,.03,M.bk,.76,.4,6.92,'z',8);
 avL(g,[avQ(7.5,.05,.2,-.62,-.4),avQ(8.0,.14,.24,-.72,-.4),avQ(8.5,.1,.2,-.62,-.36),avQ(8.9,.02,.1,-.42,-.3)],hi?M.gl:M.bk);
 avNoz(g,M,.84,.68,1.3,0,0,-6.7,M.bn,{saw:1,n:15});if(avFI){const F2=[[1.6,72,108],[-1.4,75,105]];for(const[z,a,b]of F2)avHatch(g,F,M,z,z+.9,a,b);avLamp(g,0,.92,-1.0,0x8a2020,.04);}if(hi){F.l(g,[9.2,3.2,-3.2],M.ln);F.b(g,4.35,4.37,M.ln,.006,0,180);for(let k=0;k<14;k++){const a=k*.4488;avBar(g,[Math.cos(a)*.86,Math.sin(a)*.86,-6.72],[Math.cos(a+.22)*.86,Math.sin(a+.22)*.86,-6.9],.02,M.mt);}avZig(g,M,F,[[8.9,0],[8.7,30],[8.9,60],[8.7,90],[8.9,120],[8.7,150],[8.9,180]]);avAnt(g,M,0,-.8,.0,-.18,M.ln);}
 F.b(g,-5.6,-5.1,M.tm,.016,40,140);const G=new THREE.Group();G.add(g);g.scale.setScalar(.835); // drawn 18.8 m long, the real F-35A is 15.7 m
 return{g:G,mz:[mz(g,.8,.4,7),mz(g,3,-.5,0),mz(g,0,-1,0)],canopy:M.can,panel:[.96,0,1.25,.7],dust:0};};
DETAIL.cn.jet=(t,lo)=>{const M=avI(t,lo,{pt:0x59626b,lt:0x7d868d,ln:0x3c434a,gl:0x2b271a,cg:0x54481f,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[11.5,.02,.02,-.1,0,2],[10.8,.22,.16,-.08,0,2.1],[9.4,.54,.4,0,0,2.3],[8,.8,.62,.08,0,2.5],[6.2,.98,.8,.1,0,2.8],[4,1.2,.86,.08,0,3.2],[1,1.5,.88,.05,0,3.6],[-3,1.56,.84,.02,0,3.6],[-5.6,1.4,.72,0,0,3.4],[-7.2,1.2,.6,0,0,3]],36);F.t(g,sk,-10,190);F.t(g,M.lt,190,350);
 avCan(g,M,5.3,9.0,.54,.68,.44,{fr:[],k:.55,F,seats:[7.1],hud:1,helmet:0xb4b6b0,suit:0x4a5a50});avFus([[5.8,.5,.46,.6,0,2.4],[4.4,.6,.4,.6,0,2.6],[1,.5,.28,.68,0,2.6],[-3,.24,.12,.76,0,2.4]],20).t(g,sk);
 for(const s of[-1,1]){const P=(z,a,b,c)=>avSec(s,z,[[.6,b],[a*.88,b*.9],[a,.05],[a*.82,-c*.94],[.6,-c]]);
  avDuct(g,[P(-6.6,1.5,.4,.5),P(-3,1.8,.62,.78),P(2,1.86,.64,.84),avSec(s,5.6,[[.8,.52],[1.4,.48],[1.58,.05],[1.28,-.66],[.8,-.74]],[.4,0,-.3,.1,.45])],sk,M.bk,.88,.7);avFus([[6.5,.03,.06,-.06,s*1.0],[5.6,.18,.36,-.06,s*.98],[4.6,.22,.44,-.06,s*1.0]],12).t(g,sk);
  avW(g,M,[s*1.5,.42,5.2,3.4,.14],[s*3.9,.72,3.2,2.45,.05],sk,{tm:[.6,.85]});avS(g,[s*1.2,.36,5.6,2.4,.1],[s*1.7,.42,4.9,2.4,.08],sk);avS(g,[s*1.5,.2,3.6,1.0,.12],[s*1.9,.1,2.4,.6,.1],sk);
  avW(g,M,[s*1.7,.08,2.2,-5.2,.44],[s*7,.02,-3.3,-4.7,.09],sk,{tm:[.56,.68],fl:[.05,.95,.82],cut:[.05,.5,.95],sl:.08});
  avL(g,[[-7.8,.08,.06],[-6.6,.2,.2],[-4,.24,.3]].map(([z,w,h])=>[[s*(1.55+w),.0,z],[s*1.55,h,z],[s*(1.55-w),.0,z],[s*1.55,-h,z]]),sk);avW(g,M,[s*1.55,.2,-4.7,-7.2,.22],[s*2.35,2.1,-6.3,-7.7,.08],sk,{tm:[.62,.88]});avS(g,[s*1.55,-.2,-5.0,-6.8,.14],[s*1.85,-1.0,-5.8,-6.8,.06],sk);
  avNoz(g,M,.62,.5,1.1,s*.66,0,-7.1,M.bn,{saw:1,n:12});if(avFI){const A=[s*1.7,.08,2.2,-5.2,.44],B=[s*7,.02,-3.3,-4.7,.09],f0=[s*1.55,.2,-4.7,-7.2,.22],f1=[s*2.35,2.1,-6.3,-7.7,.08],ed=dm('skin',0x4a525a),y=dm('plain',0xb89a3a),fl=dm('plain',0xa9ad7c);
   avS(g,A,B,ed,0,1,0,.035,.003);avS(g,A,B,ed,0,1,.96,1,.003);avS(g,f0,f1,ed,0,1,0,.06,.003);avS(g,[s*1.5,.42,5.2,3.4,.14],[s*3.9,.72,3.2,2.45,.05],ed,0,1,0,.09,.003);
   avInsig(g,'cn',avWingP(A,B,2.2,-3.1),.4);avInsig(g,'cn',avFinP(f0,f1,.85,-6.2,s),.26);avNum(g,'78231',avSide(F,9.2,6,s),.22,y);avS(g,f0,f1,fl,.35,.6,.36,.41,.004);F.b(g,8.9,9.4,fl,.006,s>0?-16:191,s>0?-11:196);avWick(g,M,A,B,[.6,.75,.9]);avWick(g,M,f0,f1,[.5,.9]);
   F.b(g,10.0,10.2,M.gl,.008,s>0?20:150,s>0?30:160);F.b(g,4.7,4.9,M.gl,.008,s>0?52:118,s>0?62:128);for(const[z0,z1]of[[-3.0,-1.2],[-.9,.6],[-5.2,-3.6]])avHatch(g,F,M,z0,z1,s>0?26:138,s>0?42:154);avProbe(g,F,M,10.0,s);avL(g,[avQ(-.6,.05,.1,-1.0,-.8),avQ(1.2,.05,.1,-1.0,-.8)].map(r=>r.map(q=>[q[0]+s*.62,q[1],q[2]])),M.lt);}if(hi){avLamp(g,s*7,.02,-3.5,s>0?0x8a2020:0x1f7a3a);avZig(g,M,F,[[3.2,270+s*12],[2.9,270+s*24],[3.2,270+s*38],[-1.8,270+s*38],[-2.1,270+s*24],[-1.8,270+s*12],[3.2,270+s*12]]);for(const x of[3.4,5.1])avS(g,[s*x,.0,-1.4-x*.3,-3.6,.08],[s*x,-.14,-1.7-x*.3,-3.4,.05],sk);}}
 avL(g,[avQ(8.4,.05,.18,-.56,-.36),avQ(8.9,.12,.2,-.62,-.34),avQ(9.4,.08,.16,-.5,-.3),avQ(9.7,.02,.08,-.36,-.26)],hi?M.gl:M.bk);
 if(hi){F.l(g,[9.7,3.6,-3.4,-6.2],M.ln);avZig(g,M,F,[[9.6,0],[9.4,30],[9.6,60],[9.4,90],[9.6,120],[9.4,150],[9.6,180]]);avBar(g,[0,.3,-7.0],[0,.0,-7.7],.1,sk);avAnt(g,M,0,-.78,.4,-.18,M.ln);}
 F.b(g,-6.4,-5.9,M.tm,.016,30,150);return{g,mz:[mz(g,1,-.5,3),mz(g,0,-1,2),mz(g,0,-1,0)],canopy:M.can,panel:[1.2,0,1.62,.8],camo:[0x444c55,0x6e777f],camoScale:.4,dust:0};};
DETAIL.ru.jet=(t,lo)=>{const M=avI(t,lo,{pt:0x5b6872,lt:0x8fa1ad,ln:0x3d4750,gl:0x2c2718,cg:0x4e4326,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[11.4,.02,.02,-.02,0,2],[10.6,.24,.2,0,0,2.1],[9.2,.56,.46,.06,0,2.3],[7.6,.78,.66,.12,0,2.4],[5.6,.92,.74,.16,0,2.6],[3.4,1.0,.66,.2,0,2.8],[0,1.05,.5,.22,0,3],[-4,.8,.36,.18,0,3],[-7.4,.3,.2,.12,0,2.4],[-8.8,.06,.06,.08,0,2]],32);F.t(g,sk,-12,192);F.t(g,M.lt,192,348);
 avCan(g,M,4.9,8.3,.5,.66,.52,{fr:[7.1],k:.55,F,seats:[6.3],hud:1,helmet:0xc6c6bc,suit:0x3f5360});avFus([[5.4,.44,.44,.66,0,2.4],[4,.52,.36,.68,0,2.6],[1,.44,.24,.66,0,2.6],[-3,.2,.1,.56,0,2.4]],20).t(g,sk);
 for(const s of[-1,1]){
  // flat body between the engines, forward root extensions, engine boxes hanging below
  avS(g,[s*.4,.16,5.8,-5.6,.5],[s*2.0,.14,4.0,-5.2,.34],sk);avS(g,[s*1.3,.14,5.0,3.2,.12],[s*2.35,.12,3.3,2.6,.1],sk);
  const P=(z,h,w)=>avSec(s,z,[[1.42-w,.12],[1.42+w,.12],[1.42+w*1.02,-h*.6],[1.42+w*.8,-h],[1.42-w*.8,-h],[1.42-w*1.02,-h*.6]]);
  avDuct(g,[P(-5.8,.5,.5),P(-3,.72,.62),P(1,.82,.64),avSec(s,4.0,[[.86,.1],[2.02,.1],[2.02,-.42],[1.86,-.78],[1.0,-.78],[.86,-.42]],[.5,.1,-.2,-.35,-.1,.2])],M.lt,M.bk,.88,.7);avFus([[-1.5,.5,.3,.12,s*1.42],[-4,.62,.52,.0,s*1.42],[-6.0,.6,.58,-.06,s*1.42]],20).t(g,sk);
  avW(g,M,[s*2.0,.12,3.0,-4.6,.4],[s*7.2,.12,-2.7,-4.3,.09],sk,{tm:[.56,.68],fl:[.05,.95,.8],cut:[.05,.5,.95],sl:.1});avW(g,M,[s*2.0,.08,-4.9,-7.4,.2],[s*4.4,.08,-7.1,-8.4,.06],sk);
  avW(g,M,[s*1.95,.24,-3.9,-6.3,.22],[s*2.85,2.0,-5.9,-7.1,.08],sk,{tm:[.62,.88]});avL(g,[[-7.2,.05,.05],[-6,.12,.16],[-3.4,.16,.24]].map(([z,w,h])=>[[s*(2.0+w),.05,z],[s*2.0,.05+h,z],[s*(2.0-w),.05,z],[s*2.0,.05-h,z]]),sk);
  avNoz(g,M,.58,.46,1.25,s*1.42,-.06,-5.95,M.st,{n:16,two:M.bn});if(avFI){const A=[s*2.0,.12,3.0,-4.6,.4],B=[s*7.2,.12,-2.7,-4.3,.09],f0=[s*1.95,.24,-3.9,-6.3,.22],f1=[s*2.85,2.0,-5.9,-7.1,.08],ed=dm('skin',0x47535d),w=dm('plain',0xc4c6c0),fl=dm('plain',0xa9ad7c);
   avS(g,A,B,ed,0,1,0,.035,.003);avS(g,f0,f1,ed,0,1,0,.06,.003);avS(g,f0,f1,M.bk,.93,1,0,1,.004);avInsig(g,'ru',avWingP(A,B,1.9,-2.4),.42);avInsig(g,'ru',avFinP(f0,f1,.75,-5.6,s),.26);avNum(g,'054',avSide(F,8.7,4,s),.32,w);
   avWick(g,M,A,B,[.6,.75,.9]);avWick(g,M,f0,f1,[.5,.9]);F.b(g,8.9,9.5,fl,.006,s>0?-8:183,s>0?-3:188);for(const z of[-3.2,-1.6,0])avHatch(g,F,M,z,z+1.2,s>0?26:140,s>0?40:154);F.b(g,9.3,9.9,M.ln,.007,s>0?-6:172,s>0?8:186);for(let k=0;k<5;k++)avS(g,A,B,M.ln,.02+k*.05,.022+k*.05,.05,.6,.003);
   for(let k=0;k<6;k++)avC(g,.05,.02,.3,M.bk,s*(1.2+k*.09),.42,2.6,.004);}avFus([[1.6,.05,.05,-.1,s*2.9],[.8,.2,.18,-.1,s*2.9],[-2.2,.2,.18,-.1,s*2.9],[-3,.05,.05,-.05,s*2.9]],12).t(g,M.lt);
  if(hi){avLamp(g,s*7.2,.12,-2.9,s>0?0x8a2020:0x1f7a3a);avBar(g,[s*.55,-.16,4.6],[s*.5,-.16,-2.5],.01,M.ln);}}
 // search sensor in front of the windscreen, gun port, tail sting
 {const b=new THREE.Mesh(new THREE.SphereGeometry(.17,avN(14,6),avN(10,4)),M.gl);b.position.set(.22,.7,8.15);g.add(b);}avBar(g,[.74,.3,7],[.62,.32,6],.05,M.bk);
 if(hi){F.l(g,[9.7,4.2,-1.4,-5],M.ln);avZig(g,M,F,[[9.6,0],[9.4,30],[9.6,60],[9.4,90],[9.6,120],[9.4,150],[9.6,180]]);for(const z of[3.2,-.6]){avBar(g,[-.62,-.42,z],[0,-.5,z-.3],.01,M.ln);avBar(g,[0,-.5,z-.3],[.62,-.42,z],.01,M.ln);}for(const s of[-1,1])avBar(g,[s*.25,-.1,10.4],[s*.4,-.12,10.3],.025,M.dk);}
 F.b(g,-6.2,-5.6,M.tm,.016,20,160);return{g,mz:[mz(g,.8,.3,7),mz(g,3,-.5,0),mz(g,0,-1,0)],canopy:M.can,panel:[1.05,.5,1.0,.8],camo:[0x46525c,0x77868f],camoScale:.45,dust:0};};
// drop tank
const avTank=(g,M,r,l,x,y,z,m)=>avLO?avRev(g,[[0,-l/2],[r,-l*.15],[r,l*.15],[0,l/2]],m,x,y,z,14):avRev(g,[[.02,-l/2],[r*.6,-l*.36],[r,-l*.2],[r,l*.18],[r*.65,l*.36],[0,l/2]],m,x,y,z,14);
// bomb
function avBomb(g,M,r,l,x,y,z,m){if(avLO){avRev(g,[[0,-l/2],[r,0],[0,l/2]],m,x,y,z,10);return;}avRev(g,[[r*.35,-l/2],[r*.8,-l*.22],[r,0],[r*.9,l*.2],[r*.45,l*.42],[0,l/2]],m,x,y,z,10);if(avLO)return;for(const a of[.785,-.785]){const b=box(g,r*2.4,.015,l*.18,m,x,y,z-l*.42);b.rotation.z=a;}cyl(g,r*.92,r*.92,.03,M.yl,x,y,z+l*.2,'z',10);}
DETAIL.us.jet_old=(t,lo)=>{const M=avI(t,lo,{pt:0x7d6a49,lt:0xa9aba4,ln:0x3d3f30,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[9.0,.4,.46,.08,0,2],[8,.56,.62,.06,0,2.1],[6.6,.7,.78,.08,0,2.2],[5,.84,.84,.1,0,2.4],[3,1.0,.8,.05,0,2.8],[0,1.22,.76,0,0,3.2],[-3,1.2,.74,0,0,3.2],[-5,.95,.66,.1,0,2.8],[-6.6,.5,.5,.24,0,2.4],[-8.2,.2,.3,.34,0,2.2],[-8.7,.1,.16,.36,0,2]],34);F.t(g,sk,-20,200);F.t(g,M.lt,200,340);
 // black radar nose with the gun underneath
 avRev(g,[[.42,-.02],[.4,.3],[.28,1.0],[.12,1.45],[.0,1.6]],M.bk,0,.1,9.0,22);avFus([[8.9,.13,.13,-.34,0,2],[7.9,.2,.2,-.4,0,2],[6.6,.18,.16,-.56,0,2],[5.6,.05,.05,-.6,0,2]],14).t(g,M.lt);if(hi)cyl(g,.08,.08,.03,M.bk,0,-.34,8.91,'z',10);
 // two-seat canopy with frames
 const C=avFus([[7.5,.12,.06,.62,0,2.2],[6.9,.4,.42,.64,0,2.3],[6.2,.5,.62,.68,0,2.4],[4.6,.52,.68,.74,0,2.4],[3.4,.46,.56,.8,0,2.4],[2.9,.4,.44,.82,0,2.4]],22);avPit(g,M,C,F,{seats:[5.9,4.45],hud:1,helmet:0xc4c4bc,suit:0x4d5638,head:0x5a6040});for(const z of[6.85,5.65,5.0,3.75])C.b(g,z-.06,z+.06,sk,.014,0,180);C.b(g,3.0,3.75,sk,.012,0,180);
 avFus([[3.1,.42,.46,.8,0,2.4],[1,.44,.36,.74,0,2.6],[-3,.3,.26,.66,0,2.6],[-6,.12,.14,.62,0,2.4]],18).t(g,sk);
 for(const s of[-1,1]){const P=(z,a,b,c)=>avSec(s,z,[[.7,b],[a*.9,b],[a,b*.5],[a,-c*.6],[a*.86,-c],[.7,-c]]);
  avDuct(g,[P(-6.0,1.1,.3,.5),P(-3.4,1.36,.42,.72),P(0,1.42,.5,.78),avSec(s,3.6,[[.98,.5],[1.34,.48],[1.44,.26],[1.44,-.38],[1.32,-.6],[.98,-.6]])],sk,M.bk,.84,.8);avS(g,[s*.98,-.55,4.4,3.0,.06],[s*.98,.55,4.5,3.0,.06],sk);
  // wings bent up at the tips, tailplanes bent down
  avW(g,M,[s*1.2,-.42,2.1,-3.6,.34],[s*3.75,-.34,-1.6,-3.9,.16],sk,{fl:[.06,.98,.8],cut:[.06,.6,.98]});avW(g,M,[s*3.75,-.34,-1.35,-3.9,.16],[s*5.5,.28,-3.15,-4.45,.07],sk,{tm:[.45,.85]});
  avW(g,M,[s*.35,.36,-5.7,-7.6,.18],[s*2.75,-.62,-7.6,-8.6,.07],sk,{tm:[.72,.96]});avNoz(g,M,.52,.44,.95,s*.62,-.32,-5.75,M.bn,{n:18});if(avFI){const A=[s*1.2,-.42,2.1,-3.6,.34],B=[s*3.75,-.34,-1.6,-3.9,.16],w=dm('plain',0xc9ccc6),T0=[s*.35,.36,-5.7,-7.6,.18],T1=[s*2.75,-.62,-7.6,-8.6,.07];
   avInsig(g,'us',avWingP([s*1.2,-.42,2.1,-3.6,.34],B,1.5,-1.9),.42);{const P=(u,v,e)=>[s*(1.425+e),.02+v,1.2-s*u];avInsig(g,'us',P,.36);avDraw(g,avRect(-.35,.52,.35,.6),P,w,.006,1);}avS(g,T0,T1,dm('metal',0x9a978e),0,.42,0,1,.004);avS(g,A,B,M.st,0,.98,0,.02,.004);avWick(g,M,A,B,[.8]);
   avHatch(g,F,M,6.0,7.0,s>0?2:160,s>0?20:178);avHatch(g,F,M,-2.4,-1.0,s>0?30:136,s>0?44:150);F.b(g,5.2,5.32,M.yl,.006,s>0?6:168,s>0?12:174);for(let k=0;k<7;k++)avBar(g,[s*(.99),-.42+k*.14,3.62],[s*1.0,-.42+k*.14,4.1],.012,M.bk);for(let k=0;k<4;k++)avC(g,.03,.05,.5,M.bk,s*1.2,-.5-k*.02,-4.6+k*.16,.004);avFan(g,M,.34,s*1.18,-.06,2.5,16);avBar(g,[s*1.44,.2,-1.0],[s*1.44,.2,-3.0],.012,M.ln);}
  // tanks outside, Sidewinders on the inner pylon, Sparrows under the body
  avPy(g,sk,s*3.75,-.36,-.62,-1.8,1.6);avTank(g,M,.32,5.4,s*3.75,-.92,-1.3,M.lt);avPy(g,sk,s*2.2,-.4,-.72,-.6,1.4);for(const a of[-1,1])avMs(g,M,.08,2.7,s*2.2+a*.22,-.66,-.3,M.wh,{f:[[-.42,3,.4],[.32,2.4,.22]],nose:M.dk});
  if(hi){avLamp(g,s*5.5,.28,-3.3,s>0?0x8a2020:0x1f7a3a);avMs(g,M,.1,3.2,s*.62,-.74,-2.4,M.wh,{f:[[.05,2.6,.4],[-.42,2,.3]]});avC(g,.05,.3,.6,M.ln,s*1.43,.0,-2.5);}}
 for(const[x,y]of[[0,-1.05],[-.3,-1.25],[.3,-1.25]])avBomb(g,M,.17,1.9,x,y,.3,M.ol);avC(g,.22,.26,1.6,sk,0,-.86,.2);
 avW(g,M,[0,.6,-4.2,-7.8,.26],[0,2.95,-7.4,-8.7,.1],sk,{tm:[.62,.88],fl:[.1,.6,.74]});avS(g,[0,.7,-1.6,-5,.14],[0,1.15,-4.6,-5.4,.12],sk);if(hi){avBar(g,[0,2.75,-7.2],[0,2.75,-6.6],.03,M.wh);F.l(g,[7.8,5.2,2.2,-2.6,-5.2],M.ln);avAnt(g,M,0,1.18,.6,.3);for(const s of[-1,1]){const f0=[0,.6,-4.2,-7.8,.26],f1=[0,2.95,-7.4,-8.7,.1],w=dm('plain',0xc9ccc6);avNum(g,'JJ',avFinP(f0,f1,1.35,-7.55,s),.42,w);avNum(g,'67300',avFinP(f0,f1,.85,-7.1,s),.17,w);avWick(g,M,f0,f1,[.6,.8,.95]);}F.b(g,-6.4,-5.2,M.st,.01,215,325);avBar(g,[0,-.5,-5.6],[0,-.3,-8.4],.05,M.wh);}
 F.b(g,-5.2,-4.7,M.tm,.016,20,160);return{g,mz:[mz(g,0,-.4,8),mz(g,2.2,-.6,0),mz(g,0,-1.1,0)],canopy:M.can,panel:[.95,1,1.05,.9],camo:[0x40502f,0x55603a],camoScale:.35,dust:.05};};
// MiG-21bis / J-7 II
function avMig(t,lo,cn){const M=avI(t,lo,{pt:cn?0xa3a8a8:0x7c7a58,lt:cn?0xa3a8a8:0x8ba3b2,ln:cn?0x6b7070:0x46472f,fine:1}),g=M.root,hi=M.hi,sk=cn?M.lt:M.pt;M.sk=sk;
 const F=avFus([[6.35,.46,.46,0,0,2],[5.6,.55,.56,0,0,2],[4.4,.63,.66,0,0,2],[3,.7,.74,0,0,2.1],[0,.74,.78,0,0,2.1],[-3,.74,.76,0,0,2.1],[-5.2,.66,.68,0,0,2],[-6.3,.56,.58,0,0,2]],32);if(cn)F.t(g,sk);else{F.t(g,sk,-12,192);F.t(g,M.lt,192,348);}
 // intake ring, shock cone, probe
 avRev(g,[[.36,-.7],[.38,-.1],[.42,.0],[.47,-.1],[.465,-.2]],cn?M.st:sk,0,0,6.42,26);cyl(g,.36,.36,.03,M.bk,0,0,5.75,'z',avN(20,8));avRev(g,[[.3,-.7],[.26,.0],[.0,.72]],dm('skin',cn?0x4a5a48:0x3d6b4b),0,0,6.35,20);avBar(g,[.16,.44,5.6],[.16,.5,7.7],.022,M.st);if(hi)for(const s of[-1,1]){avBar(g,[.16-.09,.49,7.1],[.16+.09,.49,7.1],.01,M.st);}
 // canopy, spine
 const C=avFus([[4.7,.1,.05,.52,0,2.2],[4.2,.34,.34,.52,0,2.3],[3.4,.42,.5,.56,0,2.3],[2.5,.42,.5,.6,0,2.3],[2.0,.38,.44,.62,0,2.3]],20);avPit(g,M,C,F,{seats:[2.95],hud:1,helmet:0xc6c6bc,suit:cn?0x4a5a50:0x46545c,head:0x3c4a4c});C.b(g,3.88,4.0,sk,.014,0,180);if(cn)C.b(g,2.0,2.2,sk,.014,0,180);
 avFus([[2.15,.4,.46,.62,0,2.4],[1,.4,cn?.3:.46,.66,0,2.4],[-2,.32,cn?.24:.42,.66,0,2.4],[-4.6,.2,.24,.62,0,2.4],[-5.6,.1,.1,.6,0,2.4]],18).t(g,sk);
 for(const s of[-1,1]){avW(g,M,[s*.65,-.06,1.7,-3.35,.26],[s*3.7,-.12,-3.0,-3.5,.05],sk,{tm:[.52,.68],fl:[.08,.92,.86],cut:[.08,.5,.92]});avW(g,M,[s*.5,-.06,-4.4,-6.1,.16],[s*1.95,-.06,-6.0,-6.75,.05],sk,{tm:[.7,.95]});
  avPy(g,sk,s*2.3,-.12,-.36,-1.5,.9);avMs(g,M,.075,2.7,s*2.3,-.45,-1.1,M.wh,{f:[[-.42,3.4,.4],[.36,2.6,.2]],nose:M.dk});if(!cn||hi){avPy(g,sk,s*1.55,-.1,-.34,-1.2,.9);if(cn)avBomb(g,M,.17,1.9,s*1.55,-.52,-.9,M.ol);else avBomb(g,M,.17,1.9,s*1.55,-.52,-.9,M.lt);}
  if(hi){avLamp(g,s*3.68,-.12,-3.05,s>0?0x8a2020:0x1f7a3a,.04);if(avFI){const A=[s*.65,-.06,1.7,-3.35,.26],B=[s*3.7,-.12,-3.0,-3.5,.05],f0=[0,.55,-3.4,-6.0,.22],f1=[0,3.05,-6.1,-7.0,.08],r=dm('plain',cn?0xa03028:0xb0382c);
   avInsig(g,cn?'cn':'ru',avWingP(A,B,1.05,-2.3),.32);avInsig(g,cn?'cn':'ru',avWingP(A,B,1.05,-2.3,-1),.32);avInsig(g,cn?'cn':'ru',cn?avSide(F,-1.9,30,s):avFinP(f0,f1,1.55,-5.85,s),.3);avNum(g,cn?'10371':'47',avSide(F,cn?4.6:4.0,cn?22:18,s),cn?.24:.42,r);
   avS(g,[s*2.55,-.02,-.9,-2.9,.04],[s*2.55,.12,-1.15,-2.75,.03],sk);avS(g,A,B,M.st,0,1,0,.02,.003);avWick(g,M,A,B,[.95]);avHatch(g,F,M,.6,1.6,s>0?16:146,s>0?34:164);avHatch(g,F,M,-3.6,-2.2,s>0?-30:192,s>0?-12:210);F.b(g,-.9,.1,M.ln,.005,s>0?-40:210,s>0?-39:211);for(let k=0;k<4;k++)F.b(g,-4.6+k*.18,-4.52+k*.18,M.bk,.006,s>0?20:142,s>0?38:160);}F.b(g,4.62,4.86,M.bk,.012,s>0?-14:166,s>0?16:194);avC(g,.04,.18,.5,M.ln,s*.73,-.1,2.4,.01);}}
 // gun pack and belly tank
 avC(g,.36,.24,1.9,sk,0,-.72,1.6);for(const s of(cn?[1]:[-1,1]))avBar(g,[s*.12,-.8,2.4],[s*.12,-.8,3.3],.03,M.mt,1);avPy(g,sk,0,-.7,-.95,-.5,1.3);avTank(g,M,.24,3.9,0,-1.08,-.3,M.lt);
 avW(g,M,[0,.55,-3.4,-6.0,.22],[0,3.05,-6.1,-7.0,.08],sk,{tm:[.5,.8],fl:[.1,.6,.76]});avS(g,[0,.6,-1.7,-3.9,.12],[0,1.1,-3.5,-4.2,.1],sk);avS(g,[0,-.6,-3.6,-5.8,.1],[0,-1.2,-4.6,-5.6,.05],sk);avNoz(g,M,.52,.42,.6,0,0,-6.2,M.bn,{n:20});
 if(hi){avRev(g,[[.09,-.6],[.1,.4],[.03,.6]],sk,0,.72,-6.2,10);F.l(g,[5.2,1.9,-1.2,-3.9,-5.4],M.ln);avBar(g,[0,2.9,-6.0],[0,2.9,-5.7],.03,M.bk);avAnt(g,M,0,-.66,4.0,-.2);avAnt(g,M,0,1.05,.2,.25);}
 F.b(g,-5.0,-4.6,M.tm,.016,15,165);return{g,mz:[mz(g,.3,-.6,3.5),mz(g,2.3,-.5,0),mz(g,0,-1.3,0)],camo:cn?undefined:[0x4c5c3c,0x5f4e36],camoScale:cn?undefined:.6,canopy:M.can,panel:[.8,1,.86,.9],dust:cn?0:.05};}
DETAIL.cn.jet_old=(t,lo)=>avMig(t,lo,true);
DETAIL.ru.jet_old=(t,lo)=>avMig(t,lo,false);
// ---------------- bombers ----------------
// B-2A: 52.4 m wide, 21 m long. One height for every place [x,z] of the top and the belly; outline, cockpit, engines and doors from the three-view drawing.
// Every edge runs along one of the two front edges, so the rear is a row of teeth
DETAIL.us.bomber=(t,lo)=>{const M=avI(t,lo,{sk:0x43484e,ln:0x2d3236,gl:0x12171b,fine:1}),g=M.root,hi=M.hi,sk=M.sk,fi=avFI,wl=dm('skin',0x737a80);
 const Z=10.3,S=[[0,10.3,-10.33,.8,.5],[2.4,8.63,-8.7,.62,.5],[4.08,7.46,-7.57,.6,.5],[7.2,5.3,-9.47,.58,.48],[9,4.05,-8.14,.5,.42],[13.62,.83,-4.74,.36,.28],[22.27,-5.18,-10.73,.2,.14],[26.2,-7.9,-7.95,.03,.03]];
 const sm=u=>{u=Math.min(1,Math.max(0,u));return u*u*(3-2*u);},E=x=>{const a=Math.min(Math.abs(x),26.2);for(let i=0;i<S.length-1;i++)if(a<=S[i+1][0])return avLerp(S[i],S[i+1],(a-S[i][0])/(S[i+1][0]-S[i][0]));},
  top=[[-20.7,0,2.6],[-18,.42,2.9],[-15,.95,3.1],[-12,1.4,3.2],[-9.5,1.68,3.2],[-5,1.74,3.1],[-3.9,1.64,2.85],[-2.75,1.24,2.55],[-1.9,.78,2.3],[-1.35,.44,2.1],[-.6,.14,1.7],[0,0,1.2]],
  bel=[[0,0],[.03,.24],[.08,.62],[.14,1.05],[.22,1.36],[.6,1.32],[.8,.72],[1,.02]],px=(a,b,p)=>Math.pow(Math.pow(Math.max(a,0),p)+Math.pow(Math.max(b,0),p),1/p),
  H=(x,z,up)=>{const q=E(x),a=Math.abs(x),c=Math.min(1,Math.max(0,(q[1]-z)/Math.max(.01,q[1]-q[2]))),w=avH(c);if(!up)return -px(w*q[4],biAt(bel,c)[1]*(1-sm((a-1)/9.5)),2.2);const T=biAt(top,z-Z);return px(w*q[3],T[1]*sm((q[1]-z)/.7)*sm((z-q[2])/1.6+.05)*(1-sm((a/T[2]-.15)/.85)),2.6);};
 const net=(X,V,P,m,up)=>{const T=[];for(let i=0;i<X.length-1;i++)for(let k=0;k<V.length-1;k++){const a=P(X[i],V[k]),b=P(X[i+1],V[k]),c=P(X[i+1],V[k+1]),d=P(X[i],V[k+1]);T.push([a,b,c],[a,c,d]);}return avTri(g,T,m,up===undefined?()=>[0,1,0]:typeof up==='function'?up:()=>[0,up,0],true);},
  sp=(a,b,n)=>Array.from({length:n+1},(_,i)=>a+(b-a)*i/n);
 // skin: columns closer together in the middle, rows closer at the front edge
 for(const up of[1,-1]){const X=[],K=fi?(up>0?[34,10,14]:[16,8,10]):lo?[5,2,1]:[14,6,6],zn=fi?(up>0?46:26):lo?7:18;X.push(...sp(0,7.2,K[0]),...sp(7.2,13.62,K[1]).slice(1),...sp(13.62,26.2,K[2]).slice(1));for(const q of S)if(!X.some(x=>Math.abs(x-q[0])<.02))X.push(q[0]);X.sort((a,b)=>a-b);const A=X.slice(1).reverse().map(x=>-x).concat(X);net(A,sp(0,1,zn).map(u=>u*(.45+.55*u)),(x,v)=>{const q=E(x),z=q[1]+(q[2]-q[1])*v;return[x,H(x,z,up>0),z];},sk,up);}
 const on=(x,z,e=.012,up=1)=>[x,H(x,z,up>0)+(up>0?e:-e),z],line=(L,m,r=.012,up=1)=>{if(!fi)return;for(let i=0;i<L.length-1;i++){const p=L[i],q=L[i+1],n=Math.max(1,Math.round(Math.hypot(p[0]-q[0],p[1]-q[1])/.6));for(let k=0;k<n;k++)avBar(g,on(...avLerp(p,q,k/n),r*.6,up),on(...avLerp(p,q,(k+1)/n),r*.6,up),r,m);}},
  saw=(a,b,n,h)=>{const O=[];for(let k=0;k<=n*2;k++){const q=avLerp(a,b,k/n/2);O.push(k%2?[q[0]+h[0],q[1]+h[1]]:q);}return O;};
 // windscreen: two large panes in front, two that go round the sides, narrow frames
 {const O=[[.0,1.38],[.5,1.46],[.93,1.78],[1.27,2.4],[1.5,3.15],[1.62,4.25]],I=[[.0,2.72],[.42,2.76],[.74,2.9],[.95,3.2],[1.1,3.66],[1.17,4.25]],at=(L,u)=>{const i=Math.min(4,Math.floor(u));return avLerp(L[i],L[i+1],u-i);};
  const pane=(s,u0,u1,v0,v1,m,e)=>net(sp(u0,u1,fi?12:3),sp(v0,v1,fi?6:2),(u,v)=>{const a=at(O,u),b=at(I,u),q=avLerp(a,b,v);return on(s*q[0],Z-q[1],e);},m);
  for(const s of[-1,1]){pane(s,0,5,-.07,1.07,M.dk,lo?.02:.012);pane(s,.12,2.32,.05,.95,M.gl,lo?.04:.024);pane(s,2.55,4.85,.05,.95,M.gl,lo?.04:.024);}}
 for(const s of[-1,1]){const xc=4.12,w=1.62,tri=x=>{const u=Math.min(3.999,Math.max(0,(x-xc+w)/(w*2)*4));return 1-Math.abs(u%2-1);},lip=x=>4.35+.55*tri(x),aft=x=>-5.35+.95*(1-Math.abs(x-xc)/w),
   hE=v=>.71-.43*sm((v-.14)/.62),cov=(u,v,e=0)=>{const x=xc+u*w*(1+.02*v),z=lip(x)+(aft(x)-lip(x))*v,k=Math.min(1,v*3.2),a=Math.pow(Math.max(0,1-Math.pow(Math.abs(u),2.6)),.62),b=1-sm((Math.abs(u)-.12)/.88);return[s*x,H(x,z,1)+hE(v)*(a*(1-k)+(a*.2+b*.8)*k)*(1-.1*(1-k)*Math.exp(-u*u/.012))+e,z];};
  // engine under a smooth cover: wide black mouth with a toothed lip, black gap at the end, dark trough to the rear edge
  const U=sp(-1,1,fi?32:lo?6:16),V=[0,.03,.07,.12,.18,.25,.33,.42,.5,.58,.66,.74,.82,.9,1];net(U,lo?[0,.3,.65,1]:V,cov,sk);
  net(U,[0,.03,.08,.16],(u,v)=>{const p=cov(u,v,-.075),f=H(p[0],p[2],1)+.012;return[p[0],Math.max(f,p[1]),p[2]];},M.bk,-1);net(U,[0,1],(u,v)=>{const p=cov(u,0),f=H(p[0],p[2],1)+.012;return[p[0],Math.max(f,p[1]-.08*v),p[2]-v*.01];},wl,()=>[0,0,1]);
  net(U,[0,1],(u,v)=>{const p=cov(u,.15),f=H(p[0],p[2],1);return[p[0],f+(p[1]-f)*v,p[2]];},M.bk,()=>[0,0,1]);net(U,[-.03,.03,.09,.16],(u,v)=>{const p=cov(u,v);return[p[0],H(p[0],p[2],1)+(lo?.03:.014),p[2]];},M.bk);
  net(U,[0,1],(u,v)=>{const p=cov(u,1),f=H(p[0],p[2],1);return[p[0],f+(p[1]-f)*v,p[2]];},M.bk,()=>[0,0,-1]);
  const ex=dm('plain',0x1a1b1d),e2=dm('plain',0x2b2c2d);for(const[a,b,m]of[[0,.5,ex],[.5,1,e2]])net(sp(-.94,.94,lo?4:16),sp(a,b,lo?1:5),(u,v)=>{const x=xc+u*w*.92,z=aft(x)+(E(x)[2]+.12-aft(x))*v;return on(s*x,z,lo?.03:.014);},m);
  if(fi){for(const q of[-.94,-.32,.32,.94]){const x=xc+q*w*.92,P=k=>on(s*x,aft(x)+(E(x)[2]+.2-aft(x))*k,.02);for(let k=0;k<4;k++)avBar(g,P(k/4),P((k+1)/4),.022,sk);}
   const X=s;line(saw([X*2.55,4.72],[X*5.7,4.72],4,[0,.3]),wl,.011);line([[X*2.6,-1.2],[X*2.6,-1.2]],wl);
   // light lines round the places nobody may step on, seams of the elevons, toothed panels, doors on the engines
   line([[X*8.12,3.4],[X*7.3,2.2],[X*7.3,-1.75],[X*5.95,-2.95],[X*5.95,-7.3]],wl);line([[X*21.7,-7.7],[X*12.98,-1.62],[X*6.2,-6.4]],wl);line([[X*8.6,2.7],[X*20.6,-5.65]],wl);line([[X*21.9,-7.95],[X*13.0,-1.95],[X*6.1,-6.8]],M.ln,.014);
   for(const[x,z]of[[16.2,-4.0],[19,-5.9],[9.7,-4.2]]){const o=x<13?-1:1;line([[X*x,z],[X*(x+o*1.55),z-2.3]],M.ln,.012);}line(saw([X*21.9,-7.95],[X*23.2,-6.35],3,[X*.12,.12]),M.ln);
   for(const x of[4,8,12,16,20,24]){const z=E(x)[1];line([[X*x,z-.08],[X*(x-.55),z-.75]],M.ln,.01);}line([[X*2.4,7.65],[X*8,3.7],[X*16,-1.9],[X*24.6,-7.85]],M.ln,.01);
   for(const[a,b]of[[-3.1,-2.1],[.6,1.0]]){line([[X*4.12+X*.0-1.1,a],[X*4.12+1.1,a]],M.ln,.01);}line([[X*7.05,1.0],[X*5.9,1.0],[X*5.9,.7],[X*7.05,.7],[X*7.05,1.0]],wl);line([[X*6.1,-1.0],[X*6.1,-2.0],[X*5.8,-2.3]],wl);
   avInsig(g,'us',(u,v,e)=>on(X*17.2+u,-4.15+v,e+.004),.42,0x3b4146);avNum(g,'21066',(u,v,e)=>on(X*1.35+v*X,-3.2+X*u,e+.004),.3,wl);avLamp(g,s*25.9,.03,-8.0,s>0?0x8a2020:0x1f7a3a);
   // belly: weapon bays, wheel doors and engine doors, all with toothed ends
   const door=(x0,x1,z0,z1)=>line([...saw([X*x0,z0],[X*x1,z0],Math.max(2,Math.round((x1-x0)/.4)),[0,.16]),...saw([X*x1,z1],[X*x0,z1],Math.max(2,Math.round((x1-x0)/.4)),[0,-.16]),[X*x0,z0]],M.ln,.013,-1);door(.06,1.2,4.4,-2.4);door(1.2,2.35,4.3,-2.3);door(2.5,3.7,3.8,-2.2);door(3.7,5.1,3.3,-2.1);line([[X*5.1,3.3],[X*6.8,2.0],[X*6.8,-1.2],[X*5.1,-2.1]],M.ln,.013,-1);door(.0,.62,8.7,5.6);line([[X*8,3.7],[X*16,-1.9],[X*24.6,-7.85]],M.ln,.01,-1);line([[X*21.9,-7.95],[X*13.0,-1.95],[X*6.1,-6.8]],M.ln,.014,-1);}
  // the colour of the side: a narrow band near the tip
  net(sp(23.2,23.75,lo?1:3),sp(0,1,lo?3:12),(x,v)=>{const q=E(x);return on(s*x,q[1]+(q[2]-q[1])*v,lo?.05:.01);},M.tm);net(sp(23.2,23.75,lo?1:3),sp(0,1,lo?3:12),(x,v)=>{const q=E(x);return on(s*x,q[1]+(q[2]-q[1])*v,lo?.05:.01,-1);},M.tm,-1);}
 // refuelling door, star tracker, escape hatches, seams across the back
 if(fi){const q=(x0,x1,z0,z1,m,e)=>net(sp(x0,x1,3),sp(z0,z1,3),(x,z)=>on(x,z,e),m);q(-.32,-.95,5.2,4.6,M.ln,.008);q(-.18,.18,3.0,1.6,M.ln,.008);q(-.13,.13,2.85,1.75,M.dk,.014);for(const s of[-1,1]){line([[s*.12,6.9],[s*.75,6.9],[s*.75,5.7],[s*.12,5.7],[s*.12,6.9]],wl,.01);line([[s*.22,1.0],[s*.22,-7.3]],M.ln,.008);line([[s*2.2,-7.9],[s*.0,-7.9]],M.ln,.012);for(const z of[-1.2,-4,-6])line([[s*.55,z],[s*.7,z-.18],[s*.55,z-.36],[s*.4,z-.18],[s*.55,z]],M.ln,.008);for(const x of[.35,1.0])q(s*x-.13,s*x+.13,9.05-.6*x,8.95-.6*x,M.bn,.008);}line(saw([-2.3,4.9],[2.3,4.9],6,[0,.16]),M.ln,.01);}
 return{g,mz:[mz(g,0,-1.6,1),mz(g,0,-1.6,1)],canopy:M.can,panel:[1.8,0,0,.6],dust:0};};
// wing glass strips of a glazed nose
// Tu-16 family: H-6K (new nose, big fans, cruise missiles), H-6A and Tu-16 (glazed nose, gun turrets)
function avBadger(t,lo,kind){const k6=kind==='k',M=avI(t,lo,{sk:k6?0x7a838b:kind==='a'?0xa9aeae:0x9da3a5,lt:k6?0x9aa2a7:0xbfc3c1,ln:0x5b6267,fine:1}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([...(k6?[[16.0,.03,.03,-.3,0,2],[15.6,.3,.3,-.28,0,2],[14.6,.72,.74,-.2,0,2],[13.2,1.04,1.08,-.08,0,2]]:[[13.9,.3,.32,-.3,0,2],[13.6,.62,.64,-.28,0,2],[12.9,.92,.94,-.18,0,2]]),[11.6,1.18,1.24,0,0,2],[9,1.25,1.3,0,0,2],[-4,1.25,1.28,0,0,2],[-8,1.05,1.08,.12,0,2],[-12,.62,.66,.36,0,2],[-14.0,.34,.38,.46,0,2],[-14.3,.2,.24,.46,0,2]],36);F.t(g,sk,-20,200);F.t(g,M.lt,200,340);
 // cockpit windows
 for(const[a,b]of[[44,66],[68,89],[91,112],[114,136]])F.b(g,10.7,11.55,M.gl,.016,a,b);for(const[a,b]of[[22,41],[139,158]]){F.b(g,10.5,11.35,M.gl,.016,a,b);F.b(g,9.6,10.3,M.gl,.016,a,b);}
 if(!k6){// bomb aimer's glazed nose and the radar bulge below
  for(let i=0;i<(lo?1:3);i++){const z=[13.0,13.36,13.62][i],e=lo?13.84:[13.32,13.58,13.84][i];for(let a=0;a<360;a+=lo?90:36)if(a<200||a>330||!lo)F.b(g,z,e,M.gl,.014,a+2,a+(lo?88:34));}
  cyl(g,.29,.29,.03,M.gl,0,-.3,13.91,'z',avN(18,8));avFus([[11.6,.05,.05,-1.15,0,2],[11.0,.6,.42,-1.15,0,2],[10,.72,.5,-1.15,0,2],[9,.6,.42,-1.12,0,2],[8.3,.05,.05,-1.1,0,2]],22).t(g,M.dk);}
 else{avFus([[16.1,.03,.03,-.3,0,2],[15.62,.36,.36,-.28,0,2],[14.6,.75,.77,-.2,0,2],[14.5,.6,.6,-.2,0,2]],36).t(g,M.dk);avBall(g,M,.26,0,-1.2,12.2);avFus([[-12.6,.2,.2,.42,0,2],[-14.1,.3,.3,.46,0,2],[-15,.2,.2,.46,0,2],[-15.3,.04,.04,.46,0,2]],16).t(g,M.dk);}
 for(const s of[-1,1]){
  // engines in the wing roots
  const r=k6?1.06:.86,E=avFus([[5.2,r*.92,r*.98,0,s*1.9],[4.2,r*1.04,r*1.06,0,s*1.92],[0,r*.98,r*1.02,0,s*1.95],[-3.5,r*.78,r*.8,.05,s*2.0],[-5.0,r*.62,r*.64,.08,s*2.1]],26,hi);E.t(g,sk);avRev(g,[[r*.76,-.9],[r*.82,-.1],[r*.88,.12],[r*.98,.0]],sk,s*1.9,0,5.24,24);cyl(g,r*.8,r*.8,.03,M.bk,s*1.9,0,4.75,'z',avN(20,8));if(hi){for(let k=0;k<16;k++){const a=k*.3927;avBar(g,[s*1.9+Math.cos(a)*r*.2,Math.sin(a)*r*.2,4.8],[s*1.9+Math.cos(a)*r*.76,Math.sin(a)*r*.76,4.8],.025,M.st);}avRev(g,[[r*.26,-.1],[r*.18,.2],[0,.42]],M.st,s*1.9,0,4.8,14);}else cyl(g,r*.9,r*.9,.04,M.bk,s*1.9,0,5.26,'z',8);avNoz(g,M,r*.6,r*.52,.6,s*2.1,.08,-4.85,M.bn);
  // swept wing in two parts, landing gear pods, fences
  avW(g,M,[s*1.6,.05,4.6,-3.4,.75],[s*4.6,-.02,1.6,-3.7,.5],sk);avW(g,M,[s*4.6,-.02,1.6,-3.7,.5],[s*14.4,-.35,-5.6,-7.6,.14],sk,{tm:[.62,.74],fl:[.04,.96,.76],cut:[.04,.36,.6,.96],sl:.09});avFus([[-1.2,.06,.06,-.2,s*5.9],[-2.4,.42,.42,-.22,s*5.9],[-4.8,.48,.46,-.15,s*5.9],[-6.6,.24,.26,-.08,s*5.9],[-7.4,.03,.03,-.05,s*5.9]],18).t(g,sk);
  if(avFI){const A=[s*4.6,-.02,1.6,-3.7,.5],B=[s*14.4,-.35,-5.6,-7.6,.14],f0=[0,1.0,-9.2,-13.3,.42],f1=[0,5.55,-12.6,-14.6,.16],cn=kind!=='t',r=dm('plain',cn?0xa03028:0xa8382c);avInsig(g,cn?'cn':'ru',avWingP(A,B,4.5,-3.7),.68);avInsig(g,cn?'cn':'ru',cn?avSide(F,-8.0,8,s):avFinP(f0,f1,2.1,-13.0,s),.6);avNum(g,k6?'41073':cn?'50671':'53',avSide(F,k6?8.0:7.6,-2,s),k6?.5:.62,r);avWick(g,M,A,B,[.62,.72,.82,.92]);avWick(g,M,f0,f1,[.5,.7,.9]);
   avS(g,A,B,M.st,0,1,0,.02,.004);F.b(g,6.4,7.6,M.ln,.006,s>0?-6:171,s>0?-5.4:171.6);avHatch(g,F,M,7.0,8.0,s>0?20:142,s>0?38:160);avHatch(g,F,M,-6.2,-5.0,s>0?-30:192,s>0?-12:210);for(let k=0;k<4;k++)avFus([[-.2,.02,.05,0,0,2],[-.8,.09,.13,0,0,2],[-2.4,.08,.11,0,0,2],[-3.0,.02,.03,0,0,2]],8).t(grp(g,s*(6.8+k*2.2),-.2-k*.07,-1.6-k*1.45),sk);if(!k6)for(let k=0;k<5;k++)F.b(g,12.9+k*.18,12.94+k*.18,sk,.02,s>0?0:110,s>0?70:180);}
  if(hi)for(const x of[7.4,10.4]){const f=(x-4.6)/9.8;avS(g,[s*x,-.05-f*.3,1.6-7.2*f,-3.7-3.9*f+.2,.03],[s*x,.22-f*.3,1.3-7.2*f,-3.7-3.9*f+.4,.02],sk);}
  avW(g,M,[s*.3,.55,-10.0,-12.9,.3],[s*4.8,.55,-13.2,-14.5,.1],sk,{tm:[.68,.92],fl:[.08,.95,.72]});
  if(k6)for(const x of[3.4,5.0+2,9.4]){const y=-.15-(x-4.6)*.03,z=1.4-(x-3.4)*.72;avPy(g,sk,s*x,y,y-.55,z-1.1,2.2,.14);avMs(g,M,.3,5,s*x,y-.85,z-1.3,M.wh,{f:[[-.4,2.2,.5]],nose:M.lt});if(hi)box(g,1.5,.03,.45,M.wh,s*x,y-.85,z-1.3);}
  if(hi){avLamp(g,s*14.4,-.35,-5.7,s>0?0x8a2020:0x1f7a3a,.08);if(!k6){avC(g,.3,.4,.6,M.gl,s*.82,.45,-12.1,.05);}}}
 avW(g,M,[0,1.0,-9.2,-13.3,.42],[0,5.55,-12.6,-14.6,.16],sk,{tm:[.62,.84],fl:[.08,.95,.76]});avS(g,[0,1.1,-6,-10,.2],[0,1.75,-9.4,-10.4,.18],sk);
 if(!k6){// gun turrets: top, belly, tail
  for(const[y,z,q]of[[1.28,7.4,1],[-1.28,-7.4,-1]]){const b=new THREE.Mesh(new THREE.SphereGeometry(.42,avN(16,6),avN(8,4)),sk);b.position.set(0,y,z);b.scale.y=.7;g.add(b);if(hi)for(const s of[-1,1])avBar(g,[s*.12,y+q*.14,z-.2],[s*.12,y+q*.2,z-1.3],.03,M.mt,1);}
  avFus([[-13.8,.34,.34,.46,0,2.4],[-14.6,.32,.34,.46,0,2.6],[-14.95,.2,.24,.44,0,2.4]],16).t(g,M.gl);for(const s of[-1,1])avBar(g,[s*.1,.4,-14.8],[s*.1,.4,-15.6],hi?.035:.08,M.mt,1);}
 F.b(g,-6.4,-5.5,M.tm,.018,0,180);if(hi){F.l(g,[12.2,8.6,5.4,2.2,-1.4,-4.6,-9.2],M.ln);for(const s of[-1,1])avBar(g,[s*.55,-1.2,3.4],[s*.55,-1.2,-3.0],.012,M.ln);for(const z of[3.4,-3])avBar(g,[-.55,-1.2,z],[.55,-1.2,z],.012,M.ln);avBar(g,[0,2.0,9],[0,1.25,9],.03,M.dk);avBar(g,[0,2.0,9],[0,4.9,-12.4],.012,M.bk);avAnt(g,M,0,1.25,6,.4);avAnt(g,M,0,-1.28,5.6,-.35);}
 const m=mz(g,0,-2,0);return{g,mz:k6?[m,mz(g,0,-2,0)]:[m],canopy:M.can,panel:[1.7,.9,1.4,.75],dust:0};}
DETAIL.cn.bomber=(t,lo)=>avBadger(t,lo,'k');
DETAIL.cn.bomber_old=(t,lo)=>avBadger(t,lo,'a');
DETAIL.ru.bomber_old=(t,lo)=>avBadger(t,lo,'t');
DETAIL.ru.bomber=(t,lo)=>{const M=avI(t,lo,{sk:0x79858d,lt:0xa2a9a9,ln:0x4d575e,fine:1}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[15.6,.02,.02,-.55,0,2],[14.4,.26,.24,-.48,0,2],[12.6,.6,.58,-.3,0,2],[10.6,.88,.92,-.08,0,2.1],[8.4,1.02,1.08,.02,0,2.2],[5,1.1,1.08,0,0,2.6],[1,1.2,1.0,0,0,3],[-4,1.3,.95,0,0,3.2],[-9,1.25,.9,.05,0,3],[-12.0,1.0,.78,.1,0,2.6]],36);F.t(g,sk,-15,195);F.t(g,M.lt,195,345);avFus([[15.62,.03,.03,-.55,0,2],[14.4,.28,.26,-.48,0,2],[12.9,.57,.55,-.33,0,2],[12.8,.4,.4,-.33,0,2]],36).t(g,M.lt);
 for(const[a,b]of[[50,69],[71,89],[91,109],[111,130]])F.b(g,9.9,10.75,M.gl,.016,a,b);for(const[a,b]of[[24,46],[134,156]]){F.b(g,9.6,10.4,M.gl,.016,a,b);F.b(g,8.4,9.2,M.gl,.016,a,b);}
 for(const s of[-1,1]){
  // big wedge intakes and long ducts
  const P=(z,a,b,c)=>avSec(s,z,[[.7,b],[a*.93,b],[a,b*.8],[a,-c*.8],[a*.93,-c],[.7,-c]]);avDuct(g,[P(-11.6,1.45,.62,.6),P(-7,1.75,.8,.84),P(0,1.86,.86,.95),avSec(s,5.6,[[1.12,.84],[1.76,.82],[1.84,.68],[1.84,-.74],[1.74,-.92],[1.12,-.94]],[.5,.45,.3,-.7,-.85,-.8])],sk,M.bk,.88,1.1);if(hi)for(let i=0;i<4;i++)avC(g,.04,.42,.34,M.bk,s*1.865,.3,2.4-i*.46,.01);
  // fixed inner wing, swept outer wing
  avW(g,M,[s*1.5,.2,3.4,-5.0,.7],[s*4.6,.15,-.9,-5.0,.46],sk);avW(g,M,[s*4.3,.15,-.6,-4.9,.42],[s*12,-.05,-6.8,-8.7,.12],sk,{tm:[.6,.73],fl:[.06,.95,.76],cut:[.06,.4,.95],sl:.1});avS(g,[s*4.55,.0,-.9,-5.0,.1],[s*4.55,.6,-1.6,-4.6,.06],sk);
  avW(g,M,[s*1.3,.05,-8.4,-12.0,.3],[s*5.0,.05,-11.6,-13.3,.1],sk,{tm:[.66,.9]});avNoz(g,M,.72,.62,1.2,s*.78,.05,-11.7,M.bn,{n:18,two:M.st});if(avFI){const A=[s*4.3,.15,-.6,-4.9,.42],B=[s*12,-.05,-6.8,-8.7,.12],f0=[0,.9,-6.6,-12.2,.4],f1=[0,5.5,-11.2,-13.1,.14],r=dm('plain',0xa8382c),w=dm('plain',0xc9ccc8);avInsig(g,'ru',avWingP(A,B,2.6,-4.6),.62);avInsig(g,'ru',avFinP(f0,f1,2.1,-11.2,s),.52);avNum(g,'24',avSide(F,7.4,-8,s),.62,r);avNum(g,'94142',avFinP(f0,f1,1.1,-10.4,s),.3,w);avFan(g,M,.6,s*1.3,0,4.3,22);
   avWick(g,M,A,B,[.6,.72,.84,.95]);avWick(g,M,f0,f1,[.5,.7,.9]);avS(g,A,B,M.st,0,1,0,.02,.004);avS(g,[s*1.5,.2,3.4,-5.0,.7],[s*4.6,.15,-.9,-5.0,.46],M.st,0,1,0,.012,.004);avHatch(g,F,M,6.4,7.6,s>0?22:140,s>0?40:158);for(const z of[-3,-5.4,-7.6])avHatch(g,F,M,z,z+1.6,s>0?50:112,s>0?68:130);avS(g,[s*4.55,.62,-1.6,-4.6,.05],[s*4.55,.66,-1.7,-4.5,.04],M.dk);avProbe(g,F,M,12.6,s,.5);}
  avPy(g,sk,s*3.2,.0,-.5,-1.6,2.6,.16);for(const a of[-1,1])avBomb(g,M,.24,2.6,s*3.2+a*.27,-.72,-1.5,M.ol);if(hi){avLamp(g,s*12,-.05,-7,s>0?0x8a2020:0x1f7a3a,.08);avBar(g,[s*.5,-.95,2.6],[s*.5,-.9,-4.8],.012,M.ln);}}
 avW(g,M,[0,.9,-6.6,-12.2,.4],[0,5.5,-11.2,-13.1,.14],sk,{tm:[.62,.84],fl:[.1,.6,.78]});avS(g,[0,.9,-2.0,-8,.3],[0,1.7,-7.0,-8.4,.26],sk);
 // tail gun under the fin, refuelling probe housing, sight
 avFus([[-11.4,.22,.26,1.2,0,2.2],[-12.6,.3,.32,1.2,0,2.4],[-13.1,.2,.2,1.18,0,2.2]],16).t(g,sk);avBar(g,[0,1.16,-13],[0,1.16,-13.9],hi?.05:.08,M.mt,1);if(hi){F.l(g,[11.8,8,5.2,1.8,-2,-6,-9.6],M.ln);avC(g,.5,.24,.7,M.gl,0,-.98,8.9,.05);avAnt(g,M,0,1.05,6.6,.4);avAnt(g,M,0,-1.05,6,-.3);avBar(g,[0,-.4,14.9],[0,-.4,16.1],.02,M.dk);}
 F.b(g,3.2,4.0,M.tm,.018,20,160);return{g,mz:[mz(g,0,-2,0),mz(g,0,-2,0)],canopy:M.can,panel:[1.6,.9,1.3,.8],dust:0};};
DETAIL.us.bomber_old=(t,lo)=>{const M=avI(t,lo,{pt:0x74674a,lt:0x26282a,ln:0x35372a,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;
 const F=avFus([[16.6,.05,.05,-.34,0,2],[16.1,.5,.5,-.3,0,2],[15.1,.88,.96,-.14,0,2.2],[13.6,1.06,1.26,.08,0,2.6],[11.4,1.12,1.4,.1,0,3],[-5,1.12,1.38,.1,0,3],[-10,.92,1.16,.22,0,2.8],[-14.5,.62,.8,.42,0,2.6],[-17.4,.4,.52,.52,0,2.4],[-18.3,.3,.36,.5,0,2.4]],36);F.t(g,sk,0,180);F.t(g,M.lt,180,360);avFus([[16.62,.06,.06,-.34,0,2],[16.1,.52,.52,-.3,0,2],[15.4,.8,.86,-.18,0,2.1],[15.3,.6,.6,-.18,0,2]],36).t(g,M.bk);
 for(const[a,b]of[[46,66],[68,89],[91,112],[114,134]])F.b(g,13.2,13.95,M.gl,.018,a,b);for(const[a,b]of[[26,43],[137,154]]){F.b(g,13.1,13.75,M.gl,.018,a,b);F.b(g,12.4,12.95,M.gl,.018,a,b);}
 for(const s of[-1,1]){
  // long flexible wing on the shoulders
  const A=[s*.9,1.15,6.4,-1.6,.85],B=[s*8.2,1.05,.6,-4.7,.5],C=[s*21,.55,-8.4,-10.4,.14];avW(g,M,A,B,sk,{fl:[.12,.95,.76]});avW(g,M,B,C,sk,{tm:[.6,.7],fl:[.03,.92,.78],cut:[.03,.3,.6,.92]});if(hi)for(const f of[.1,.25,.4,.55]){const q=avLerp(B,C,f);avBar(g,[q[0],q[1]+.2,q[2]-1.2],[q[0],q[1]+.12,q[3]+.6],.02,M.dk);}
  // four pods with two engines each
  for(const[x,z,y]of[[7.4,2.4,-.2],[13.2,-1.6,-.42]]){for(const a of[-.52,.52]){if(lo){cyl(g,.34,.5,3.6,M.lt,s*x+a,y,z-.4,'z',7);continue;}avRev(g,[[.3,-2.2],[.4,-1.6],[.5,-.3],[.5,1.0],[.43,1.45],[.36,1.4],[.34,.8]],M.lt,s*x+a,y,z,16);cyl(g,.37,.37,.03,M.bk,s*x+a,y,z+1.2,'z',avN(14,6));if(hi)avRev(g,[[.16,-.1],[.1,.1],[0,.24]],M.st,s*x+a,y,z+1.2,10);avRev(g,[[.24,-.5],[.27,-.6],[.31,0]],M.bn,s*x+a,y,z-2.1,12);}
   avC(g,.7,.6,2.4,M.lt,s*x,y,z-.4,.1);avL(g,[[[s*x+.09,y+.2,z-2.4],[s*x-.09,y+.2,z-2.4],[s*x-.09,y+1.35,z-4.2],[s*x+.09,y+1.35,z-4.2]],[[s*x+.09,y+.35,z+.9],[s*x-.09,y+.35,z+.9],[s*x-.09,y+1.3,z-1.8],[s*x+.09,y+1.3,z-1.8]]],sk);}
  avTank(g,M,.42,4.6,s*17.2,.28,-6.6,M.lt);avPy(g,sk,s*17.2,.72,.4,-6.9,1.6,.12);avW(g,M,[s*.4,.55,-13.6,-17.4,.34],[s*6.4,.55,-16.8,-18.4,.1],sk,{tm:[.72,.93],fl:[.08,.95,.8]});
  if(avFI){const f0=[0,1.1,-12.6,-17.8,.46],f1=[0,6.8,-15.6,-18.3,.16],w=dm('plain',0xc9ccc6);avInsig(g,'us',avWingP(B,C,5.7,-4.5),.8);avInsig(g,'us',avSide(F,-6.8,24,s),.6);avNum(g,'80604',avFinP(f0,f1,3.1,-16.6,s),.62,w);avWick(g,M,B,C,[.5,.6,.7,.8,.9,.97]);avWick(g,M,f0,f1,[.4,.6,.8,.95]);avS(g,B,C,M.st,0,1,0,.015,.004);avS(g,A,B,M.st,.1,1,0,.015,.004);
   avHatch(g,F,M,8.4,10.0,s>0?8:150,s>0?30:172);avHatch(g,F,M,-9,-7.6,s>0?-20:178,s>0?2:200);for(let k=0;k<14;k++)F.b(g,-1.8-k*.5,-1.76-k*.5,M.ln,.012,s>0?-30:186,s>0?-6:210);for(let k=0;k<6;k++){const q=avLerp(B,C,.08+k*.05);avS(g,[q[0],q[1]+.16,q[2]-2.6,q[2]-3.1,.03],[q[0],q[1]+.75,q[2]-2.7,q[2]-3.1,.02],sk);}F.b(g,14.4,14.75,M.gl,.018,s>0?-20:186,s>0?-6:200);}
  // bombs on the inner pylons
  avPy(g,sk,s*4.4,.95,.35,1.2,3.2,.14);if(hi)for(const z of[2.3,.4])for(const[a,b]of[[-.26,-.02],[.26,-.02],[0,-.36]])avBomb(g,M,.2,1.8,s*4.4+a,.22+b,z,M.ol);else box(g,.8,.6,3.6,M.ol,s*4.4,.05,1.3);
  if(hi)avLamp(g,s*21,.55,-8.6,s>0?0x8a2020:0x1f7a3a,.09);}
 avW(g,M,[0,1.1,-12.6,-17.8,.46],[0,6.8,-15.6,-18.3,.16],sk,{tm:[.66,.84],fl:[.06,.96,.82]});avS(g,[0,1.3,-9.5,-14,.22],[0,1.9,-13.0,-14.4,.2],sk);
 avFus([[-18.1,.3,.34,.5,0,2.4],[-18.7,.24,.28,.5,0,2.4]],14).t(g,M.dk);if(hi)for(const a of[-.1,.1])for(const b of[-.09,.09])avBar(g,[a,.5+b,-18.6],[a,.5+b,-19.3],.022,M.mt);
 F.b(g,-8.4,-7.5,M.tm,.02,0,180);if(hi){F.l(g,[14.6,11.6,8,4.4,.6,-3.4,-6.4,-11.6],M.ln);for(const s of[-1,1])avBar(g,[s*.62,-1.27,4],[s*.62,-1.27,-4],.014,M.ln);avAnt(g,M,0,1.5,10.4,.4);avAnt(g,M,0,1.5,8.6,.3);avFus([[15.0,.05,.05,-.9,0,2],[14.6,.24,.2,-.95,0,2],[14.0,.24,.2,-1.05,0,2],[13.4,.05,.05,-1.1,0,2]],12).t(g,M.lt);avC(g,.3,.3,.5,M.gl,0,-1.25,12.2,.06);}
 return{g,mz:[mz(g,0,-2,0)],canopy:M.can,panel:[1.9,1,1.45,.75],camo:[0x3f4e2e,0x545c38],camoScale:.28,dust:.05};};
// ---------------- ships ---------------- (waterline at y=0)
// hull through stations [z, half width at the deck, half width at the water, deck height]
function avHull(g,M,S,o={}){const T=[];{const F=S.slice().sort((a,b)=>a[0]-b[0]);const n=avLO?1:4;for(let i=0;i<F.length-1;i++)for(let k=0;k<n;k++){const u=k/n,A=F[Math.max(0,i-1)],B=F[i],C=F[i+1],D=F[Math.min(F.length-1,i+2)];T.push(B.map((v,j)=>j?Math.max(.02,.5*(2*v+(C[j]-A[j])*u+(2*A[j]-5*v+4*C[j]-D[j])*u*u+(3*v-A[j]-3*C[j]+D[j])*u*u*u)):v+(C[j]-v)*u));}T.push(F[F.length-1]);}
 const zb=T[T.length-1][0],half=(q,y)=>y<=0?q[2]*Math.sqrt(Math.max(0,1-Math.pow(-y/3.6,2.4))):q[2]+(q[1]-q[2])*Math.pow(Math.min(1,y/q[3]),avLO?1:1.25),off=(q,y)=>q[0]>zb-14?-(q[0]-zb+14)/14*(o.rake||4)*(1-y/q[3]):0;
 const ring=(q,Y)=>{const L=Y.map(y=>[half(q,y),y,q[0]+off(q,y)]);return[...L,...L.slice().reverse().map(a=>[-a[0],a[1],a[2]])];};const wl=.4;
 avL(g,T.map(q=>ring(q,[-3,-1.8,-.6,wl])),dm('plain',o.under||0x5a2a24));avL(g,T.map(q=>ring(q,avLO?[wl,q[3]]:[wl,wl+(q[3]-wl)*.35,wl+(q[3]-wl)*.7,q[3]])),M.sk);if(!avLO)avL(g,T.map(q=>ring(q,[wl-.12,wl+.16]).map(a=>[a[0]+Math.sign(a[0])*.012,a[1],a[2]])),M.bk);
 const at=z=>{for(let i=0;i<T.length-1;i++)if(z<=T[i+1][0])return avLerp(T[i],T[i+1],Math.max(0,(z-T[i][0])/(T[i+1][0]-T[i][0])));return T[T.length-1];};
 const dk=M.deck;avL(g,T.map(q=>{const w=Math.max(.01,q[1]-.14);return[[w,q[3]+.03,q[0]-.1],[-w,q[3]+.03,q[0]-.1],[-w,q[3]-.1,q[0]-.1],[w,q[3]-.1,q[0]-.1]];}),dk);
 const H={at,y:z=>at(z)[3],w:z=>at(z)[1],
  // stripe on both sides of the hull
  band:(z0,z1,y0,m,sl=0)=>{for(const s of[-1,1]){const n=avLO?1:4,R=[];for(let i=0;i<=n;i++){const z=z0+(z1-z0)*i/n,q=at(z),e=avLO?.05:.025,P=[];for(const y of[y0,(y0+q[3])/2,q[3]-.05]){const zz=z+sl*(y-y0),Q=at(zz);P.push([s*(half(Q,y)+e),y,zz+off(Q,y)]);}R.push([...P,...P.slice().reverse().map(a=>[a[0]-s*.08,a[1],a[2]])]);}avL(g,R,m);}},
  rail:(z0,z1,h=.62)=>{if(avLO)return;const n=Math.round((z1-z0)/1.7);for(const s of[-1,1]){let P=null;for(let i=0;i<=n;i++){const z=z0+(z1-z0)*i/n,q=at(z),a=[s*(q[1]-.1),q[3],z];avBar(g,a,[a[0],a[1]+h,a[2]],.018,M.dk);if(P)for(const k of[.5,1])avBar(g,[P[0],P[1]+h*k,P[2]],[a[0],a[1]+h*k,a[2]],.012,M.dk);P=a;}}}};
 if(!avLO){// anchors, bollards, hawse fittings, breakwater
  for(const s of[-1,1]){const q=at(zb-9);avC(g,.16,.7,.6,M.dk,s*(half(q,2.9)+.02),2.9,q[0]+off(q,2.9),.04);for(const z of[zb-7,zb-16,-6,-26,T[0][0]+3]){const w=at(z);for(const d of[-.22,.22])cyl(g,.1,.1,.34,M.dk,s*(w[1]-.5),w[3]+.18,z+d,'y',8);}}
  cyl(g,.3,.34,.4,M.dk,.5,at(zb-8.5)[3]+.2,zb-8.5,'y',12);cyl(g,.3,.34,.4,M.dk,-.5,at(zb-8.5)[3]+.2,zb-8.5,'y',12);for(const s of[-1,1])avBar(g,[s*.5,at(zb-8)[3]+.08,zb-8.4],[s*.35,at(zb-4)[3]+.08,zb-4.5],.05,M.dk);avBar(g,[0,at(zb-.8)[3],zb-.8],[0,at(zb-.8)[3]+1.6,zb-.7],.03,M.dk);avBar(g,[0,at(T[0][0])[3],T[0][0]+.3],[0,at(T[0][0])[3]+1.8,T[0][0]-.1],.03,M.dk);}
 return H;}
// deckhouse with sloping walls: outline with cut corners in front (cf) and behind (cr); returns the wall position at a height
function avBlk(g,m,hw,zr,zf,y0,y1,o={}){const{cf=.02,cr=.02,i=.2,rf=.2,rr=.15}=o,oct=(h,a,b,y)=>[[h-cf,y,b],[h,y,b-cf],[h,y,a+cr],[h-cr,y,a],[cr-h,y,a],[-h,y,a+cr],[-h,y,b-cf],[cf-h,y,b]];loft(g,[oct(hw,zr,zf,y0),oct(hw-i,zr+rr,zf-rf,y1)],m);
 const k=y=>(y-y0)/(y1-y0);return{y0,y1,cf,cr,hw:y=>hw-i*k(y),zf:y=>zf-rf*k(y),zr:y=>zr+rr*k(y),pf:Math.atan2(rf,y1-y0),ps:Math.atan2(i,y1-y0)};}
// flat panel on a wall: yaw = direction it faces, pitch = lean back
function avFace(g,m,w,h,d,x,y,z,yaw,pitch=0,seg=0){const M=seg?new THREE.Mesh(new THREE.CylinderGeometry(1,1,1,seg),m):new THREE.Mesh(new THREE.BoxGeometry(1,1,1),m);const q=grp(g,x,y,z);q.rotation.set(-pitch,yaw,0,'YXZ');if(seg){M.rotation.set(Math.PI/2,Math.PI/seg,0,'XYZ');M.scale.set(w/2/Math.cos(Math.PI/seg),d,h/2/Math.cos(Math.PI/seg));}else M.scale.set(w,h,d);q.add(M);return q;}
// row of bridge windows around the front of a deckhouse
function avWin(g,M,B,y,h,side=2){const e=.02,hw=B.hw(y),zf=B.zf(y),c=B.cf,fw=(hw-c)*2;const put=(w,x,z,yaw,p,n)=>{const q=avFace(g,M.gl,w-.12,h,.05,x,y,z,yaw,p);if(!avLO)for(let i=1;i<n;i++)box(q,.05,h+.04,.08,M.sk,-(w-.12)/2+(w-.12)*i/n,0,0);};
 if(fw>.4)put(fw,0,zf+e,0,B.pf,Math.max(2,Math.round(fw/.8)));for(const s of[-1,1]){if(c>.3)put(c*1.414,s*(hw-c/2+e*.7),zf-c/2+e*.7,s*Math.PI/4,(B.pf+B.ps)/2*.75,Math.max(2,Math.round(c*1.4/.8)));if(side)put(side,s*(hw+e),zf-c-side/2,s*Math.PI/2,B.ps,Math.max(2,Math.round(side/.8)));}}
// doors, vents, pipes and ladders on the side walls
function avWall(g,M,B,L){if(avLO)return;for(const[k,z,y,w,h]of L)for(const s of[-1,1]){const x=s*(B.hw(y)+.02),yaw=s*Math.PI/2;if(k==='d'){avFace(g,M.ln,.62,1.2,.05,x,y,z,yaw,B.ps);avFace(g,M.sk,.52,1.08,.08,x,y,z,yaw,B.ps);}if(k==='v'){const q=avFace(g,M.dk,w||1.2,h||.8,.05,x,y,z,yaw,B.ps);for(let i=0;i<4;i++)box(q,w||1.2,.05,.1,M.sk,0,-(h||.8)*.36+i*(h||.8)*.24,0);}if(k==='l')for(let i=0;i<7;i++)avFace(g,M.dk,.4,.03,.12,x,B.y0+(B.y1-B.y0)*(i+.5)/7,z,yaw,0);if(k==='p')avFace(g,M.gl,.24,.24,.05,x,y,z,yaw,B.ps,8);}}
// hatches of a vertical launcher
function avVls(g,M,x,y,z,nx,nz,s=.56){avC(g,nx*s+.4,.34,nz*s+.4,M.dk,x,y,z,.05);if(avLO)return;for(let a=0;a<nx;a++)for(let b=0;b<nz;b++)box(g,s*.84,.1,s*.84,M.ln2,x+(a-(nx-1)/2)*s,y+.2,z+(b-(nz-1)/2)*s);}
function avDomeS(g,m,r,x,y,z,ped){const b=new THREE.Mesh(new THREE.SphereGeometry(r,avN(14,6),avN(9,4)),m);b.position.set(x,y,z);g.add(b);if(ped)cyl(g,r*.5,r*.6,ped,m,x,y-r*.8-ped/2+.1,z,'y',avN(10,5));}
// close-in gun: white dome (Phalanx) or grey box
function avCiw(g,M,x,y,z,dir,white){const q=grp(g,x,y,z);if(dir<0)q.rotation.y=Math.PI;avC(q,1.1,.5,1.1,M.sk,0,.25,0,.06);if(white){avC(q,.8,.9,.7,M.sk,0,.9,0,.06);cyl(q,.38,.38,.8,M.wh,0,1.65,-.05,'y',avN(14,6));avDomeS(q,M.wh,.38,0,2.05,-.05);cyl(q,.12,.12,1.3,M.mt,0,1.02,.9,'z',avN(10,5));}else{avC(q,1.0,1.0,1.0,M.sk,0,1.0,0,.14);avBar(q,[0,1.02,.4],[0,1.06,1.9],.13,M.mt,1);avC(q,.7,.5,.5,M.sk,0,1.75,-.1,.08);if(!avLO){avFace(q,M.gl,.3,.3,.06,.2,1.8,.17,0,0,8);avFace(q,M.dk,.34,.34,.06,-.16,1.8,.17,0,0,8);}}}
// rubber boat in its cradle
function avRhib(g,M,x,y,z){avFus([[2.0,.06,.06,.12,0,2],[1.5,.42,.2,.04,0,2.4],[.6,.62,.24,0,0,2.6],[-1.7,.62,.24,0,0,2.6]],14).t(grp(g,x,y,z),M.dk);if(avLO)return;avC(g,.8,.1,2.4,M.rd,x,y+.24,z-.3);avC(g,.4,.5,.4,M.sk,x,y+.45,z-.4);for(const d of[-1,1])avC(g,1.2,.2,.12,M.sk,x,y-.3,z+d*.9);avBar(g,[x*.75,y-.4,z+1.3],[x*.75,y+1.5,z+1.3],.07,M.sk);avBar(g,[x*.75,y+1.5,z+1.3],[x*1.08,y+1.5,z+.6],.06,M.sk);}
const avRafts=(g,M,x,y,z,n)=>{if(!avLO)for(const s of[-1,1])for(let i=0;i<n;i++){cyl(g,.22,.22,.8,M.wh,s*x,y+.3,z-i*.95,'z',10);box(g,.4,.14,.5,M.dk,s*x,y+.06,z-i*.95);}};
// helicopter deck markings
function avPad(g,M,H,z0,z1){const y=(H.y(z0)+H.y(z1))/2+.05,z=(z0+z1)/2,w=Math.min(H.w(z0),H.w(z1))-.7,m=M.wh;const L=(x0,za,x1,zb)=>{const l=Math.hypot(x1-x0,zb-za),b=box(g,.14,.03,l,m,(x0+x1)/2,y,(za+zb)/2);b.rotation.y=Math.atan2(x1-x0,zb-za);};L(-w,z0+.5,-w,z1-.5);L(w,z0+.5,w,z1-.5);L(-w,z1-.5,w,z1-.5);L(-w,z0+.5,w,z0+.5);L(0,z0+.5,0,z1-.5);if(avLO)return;const r=w*.62;for(let i=0;i<20;i++){const a=i*Math.PI/10,b=a+Math.PI/10;L(Math.cos(a)*r,z+Math.sin(a)*r,Math.cos(b)*r,z+Math.sin(b)*r);}for(const s of[-1,1])for(let i=0;i<6;i++){const zz=z0+1+(z1-z0-2)*i/5,q=H.w(zz);avBar(g,[s*q,y-.05,zz],[s*(q+.75),y+.1,zz],.02,M.dk);}for(const s of[-1,1]){for(const k of[0,.35,.72])avBar(g,[s*(H.w(z0+1)+k),y-.03+k*.16,z0+1],[s*(H.w(z1-1)+k),y-.03+k*.16,z1-1],.014,M.dk);}}
// sloped funnel with pipes on top
function avFun(g,M,hw,zr,zf,y0,y1,o={}){const B=avBlk(g,M.sk,hw,zr,zf,y0,y1,{cf:.4,cr:.4,i:o.i||.45,rf:o.rf||.8,rr:o.rr||.1});avBlk(g,M.bk,B.hw(y1)+.02,B.zr(y1)-.02,B.zf(y1)+.02,y1-.5,y1+.12,{cf:.4,cr:.4,i:.06,rf:.06,rr:.06});if(!avLO){const n=o.n||2,l=B.zf(y1)-B.zr(y1);for(const s of(B.hw(y1)>.9?[-1,1]:[0]))for(let i=0;i<n;i++)avRev(grp(g,0,0,0),[[.3,0],[.32,.5],[.24,.5],[.22,.1]],M.bk,0,0,0,10).position.set(0,0,0);let k=0;const L=g.children.slice(-(B.hw(y1)>.9?2:1)*n);for(const s of(B.hw(y1)>.9?[-1,1]:[0]))for(let i=0;i<n;i++){const q=L[k++];q.position.set(s*B.hw(y1)*.48,y1+.05,B.zr(y1)+l*(i+.5)/n);q.rotation.x=-Math.PI/2;}for(const s of[-1,1])for(let i=0;i<2;i++){const y=y0+(y1-y0)*(.35+.28*i),q=avFace(g,M.dk,(zf-zr)*.5,.7,.05,s*(B.hw(y)+.02),y,(B.zf(y)+B.zr(y))/2,s*Math.PI/2,B.ps);for(let j=0;j<4;j++)box(q,(zf-zr)*.5,.05,.1,M.sk,0,-.27+j*.18,0);}}return B;}
// lattice mast
function avLat(g,m,x,z,y0,y1,w0,w1,n,lz=0){const P=(k,a,b)=>{const w=w0+(w1-w0)*k;return[x+a*w,y0+(y1-y0)*k,z+b*w+lz*k];};const C=[[1,1],[1,-1],[-1,-1],[-1,1]];if(avLO){avBar(g,[x,y0,z],[x,y1,z+lz],(w0+w1)*.4,m);return;}for(const[a,b]of C)avBar(g,P(0,a,b),P(1,a,b),.06,m);for(let i=0;i<n;i++)for(let c=0;c<4;c++){const A=C[c],B=C[(c+1)%4];avBar(g,P(i/n,...A),P((i+1)/n,...B),.028,m);avBar(g,P(i/n,...B),P((i+1)/n,...A),.028,m);avBar(g,P((i+1)/n,...A),P((i+1)/n,...B),.03,m);}}
// open grid radar aerial, slightly hollow
function avGrid(g,m,x,y,z,w,h,o={}){const q=grp(g,x,y,z);q.rotation.y=o.yaw||0;if(avLO){box(q,w,h,.12,m,0,h/2+.2,0);return q;}const X=a=>a*w/2,Z=a=>a*a*w*.09;for(let i=0;i<=6;i++){const a=i/3-1;avBar(q,[X(a),.2,Z(a)],[X(a),.2+h,Z(a)+.05],.022,m);}for(let j=0;j<=5;j++)for(let i=0;i<4;i++){const a=i/2-1,b=a+.5;avBar(q,[X(a),.2+h*j/5,Z(a)],[X(b),.2+h*j/5,Z(b)],.02,m);}avBar(q,[0,.1,-.05],[0,.2+h*.5,w*.4],.03,m);avBar(q,[0,.2+h*.5,w*.4],[0,.3+h*.5,w*.4],.09,m);cyl(q,.14,.18,.3,m,0,.05,0,'y',10);return q;}
// dish that lights up targets for missiles
function avIll(g,M,x,y,z,r,dir=1){const q=grp(g,x,y,z);if(dir<0)q.rotation.y=Math.PI;cyl(q,r*.45,r*.55,r*1.1,M.sk,0,r*.5,0,'y',avN(12,5));avC(q,r*.9,r*.7,r*.8,M.sk,0,r*1.35,-.1,.05);const e=grp(q,0,r*1.4,r*.2);e.rotation.x=-.25;avDish(e,[[.05,0],[r*.6,.08],[r,.3],[r*.97,.34],[r*.55,.14],[0,.06]],M.wh,0,0,0,18);if(!avLO)avBar(e,[0,0,.05],[0,0,r*.95],.04,M.dk);}
const avWhip=(g,M,L)=>{if(!avLO)for(const[x,y,z,h]of L)for(const s of x?[-1,1]:[1])avBar(g,[s*x,y,z],[s*(x+h*.12),y+h,z-.1*h],.02,M.dk);};
// ship's gun: turret + pivot at the given place, barrel reaching to len
function avGun(root,M,x,y,z,py,pz,len,o={}){const tu=grp(root,x,y,z),hi=!avLO;const w=o.w||1.5;cyl(tu,w*.95,w*1.0,.4,M.dk,0,-.35,0,'y',avN(24,8));
 if(o.kind==='st'){const Q=o.pts||[[-2.0,-.2],[-2.1,.55],[-1.2,1.75],[.9,1.75],[2.0,.55],[1.85,-.2]];prism(tu,Q,-w,w,M.sk,hi?.42:.001);if(hi){avC(tu,.6,.08,.6,M.dk,.4,1.78,-.4);avBar(tu,[-w*.55,1.75,-.6],[-w*.55,2.1,-.6],.05,M.dk);}}
 else{const h=o.h||1.8;const p=[[-w*1.2,-.2],[-w*1.28,h*.55],[-w*.9,h*.86],[w*.55,h*.86],[w*1.12,h*.4],[w*1.15,-.2]];prism(tu,p,-w,w,M.sk,hi?.16:0);if(hi){avC(tu,.7,.3,.8,M.sk,w*.5,h*.95,-.3,.08);avC(tu,.3,.16,.05,M.gl,w*.5,h*.98,.12,.02);for(const s of[-1,1]){avFace(tu,M.ln,.7,1.0,.05,s*(w+.01),h*.35,-w*.4,s*Math.PI/2);for(let i=0;i<4;i++)avBar(tu,[s*(w+.06),.05+i*.35,-w*.95],[s*(w+.06),.05+i*.35,-w*.75],.02,M.dk);}cyl(tu,.16,.16,.3,M.dk,-w*.5,h*.95,.2,'y',8);}}
 const pv=grp(tu,0,py,pz),n=o.n||1,sp=o.sp||.7,r=o.r||.13;for(let i=0;i<n;i++){const X=(i-(n-1)/2)*sp;if(o.kind==='st')avL(pv,[[[X+.34,.36,-.4],[X-.34,.36,-.4],[X-.34,-.34,-.4],[X+.34,-.34,-.4]],[[X+.2,.2,1.1],[X-.2,.2,1.1],[X-.2,-.2,1.1],[X+.2,-.2,1.1]]],M.sk);else cyl(pv,r*2.4,r*1.7,.9,M.dk,X,0,.2,'z',avN(12,6));cyl(pv,r*1.2,r*.85,len-.35,M.st,X,0,(len-.35)/2,'z',avN(14,6));if(hi){cyl(pv,r*1.5,r*1.45,1.4,M.sk,X,0,1.3,'z',14);cyl(pv,r*1.12,r*1.12,.28,M.st,X,0,len-.32,'z',12);cyl(pv,r*.6,r*.6,.02,M.bk,X,0,len-.17,'z',8);}}
 return{turret:tu,pivot:pv,m:mz(pv,0,0,len)};}
function avShipI(t,lo,o={}){const P=pal(t),M=avI(t,lo,{sk:o.sk||P.ship,ln:0x59616a});M.deck=dm('skin',o.deck||0x565c61);M.ln2=dm('skin',0x747c82);M.root.name='ship';return M;}
const avS1=[[-44,4.7,4.3,3.1],[-34,5.2,4.9,3.12],[-18,5.5,5.3,3.15],[2,5.55,5.3,3.2],[14,5.4,4.7,3.3],[25,4.8,3.5,3.5],[34,3.7,2.1,3.85],[41,2.3,.95,4.25],[46,.95,.25,4.6],[48,.1,.03,4.8]];
DETAIL.us.ship=(t,lo)=>{const M=avShipI(t,lo),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS1);H.rail(-43.5,46);H.band(31,33.4,1.0,M.tm,-.35);
 // forward deckhouse with radar faces on the corners, pilot house
 const A=avBlk(g,sk,5.0,-.5,17.7,3.2,6.4,{cf:3.2,cr:.4,i:.35,rf:.4}),B=avBlk(g,sk,4.6,1.2,14.6,6.4,10.0,{cf:3.0,cr:2.4,i:.7,rf:.9,rr:.6}),C=avBlk(g,sk,3.6,5.0,13.2,10.0,11.7,{cf:1.6,cr:.3,i:.25,rf:.3});avWin(g,M,C,11.0,.6,2.6);
 for(const s of[-1,1]){for(const[z,yaw,c]of[[1,Math.PI/4,3.0],[-1,Math.PI*3/4,2.4]]){const y=8.2,hw=B.hw(y),zz=z>0?B.zf(y)-c/2:B.zr(y)+c/2;avFace(g,M.ln,2.4,2.4,.06,s*(hw-c/2+.03),y,zz+z*.03,s*yaw,.2,8);avFace(g,dm('skin',0x9aa1a5),2.1,2.1,.1,s*(hw-c/2+.03),y,zz+z*.03,s*yaw,.2,8);}
  avFace(g,M.tm,7.5,.7,.05,s*(A.hw(5.7)+.03),5.7,6,s*Math.PI/2,A.ps);
  avRhib(g,M,s>0?4.6:-4.6,4.5,-4.6);}
 avWall(g,M,A,[['d',11.2,3.95],['d',1.2,3.95],['v',4,4.2,1.6,.8],['l',.2],['p',8.6,4.6],['p',7.4,4.6]]);avWall(g,M,B,[['d',7.2,7.1],['v',5,8.6],['l',4]]);
 // mast leaning back on three legs
 const T=(z,y)=>[0,y,z];avBar(g,T(6.8,11.6),T(3.4,21.5),.26,sk,1);if(hi){for(const s of[-1,1])avBar(g,[s*1.5,11.6,4.2],[0,17.6,4.6],.14,sk,1);avBar(g,[0,21.4,3.4],[0,23,3.2],.05,M.dk);for(const[y,w,z]of[[15.2,2.3,5.5],[17.2,3.1,4.85],[19.0,2.2,4.2]]){avBar(g,[-w,y,z],[w,y,z],.08,sk);for(const s of[-1,1]){avBar(g,[s*w,y,z],[0,y-1,z],.035,sk);avBar(g,[s*w,y,z],[s*w,y+.7,z],.04,M.dk);cyl(g,.12,.12,.3,M.wh,s*w*.6,y+.22,z,'y',8);}}avC(g,1.9,.14,.2,M.wh,0,14.0,6.8,.04);avBar(g,[0,13.3,6.2],[0,14,6.8],.08,sk);avDomeS(g,M.wh,.42,0,20.0,3.4);for(const[a,b]of[[17.2,3],[19,2.1]])for(const s of[-1,1])avBar(g,[s*b,a,4.6],[s*3.0,10.2,2.4],.01,M.bk);}else for(const[y,w]of[[17.2,3.1],[14.6,2]])box(g,w*2,.2,.2,sk,0,y,4.9);
 // funnels, midship house, boats
 const D=avBlk(g,sk,4.0,-14.5,-.4,3.2,6.2,{cf:.1,cr:.1,i:.3});avFun(g,M,2.6,-6.2,-.4,6.2,12.6);avFun(g,M,2.5,-14.2,-9.0,6.2,11.8);avWall(g,M,D,[['d',-8.4,3.95],['v',-10.6,4.6,2,1],['v',-13,4.6,1.4,1],['p',-1.6,4.8]]);
 if(hi){avC(g,2.2,.9,2.2,sk,0,6.6,-7.6,.1);for(const s of[-1,1])for(const d of[0,1])avBar(g,[s*(.6+d*.6),6.9,-8.4],[s*(1.6+d*.6),7.6,-6.4],.24,M.ln2,1);}
 // aft launcher, hangar with two doors, guidance dishes, Phalanx
 const E=avBlk(g,sk,4.9,-26.4,-14.3,3.1,6.9,{cf:.3,cr:.2,i:.3,rf:.1});avVls(g,M,0,3.62,20,8,4,.62);avVls(g,M,0,7.0,-17.0,8,6,.6);for(const s of[-1,1]){avFace(g,M.ln,3.2,2.9,.06,s*2.2,4.7,E.zr(4.7)-.02,Math.PI,E.pf);if(hi)for(let i=0;i<6;i++)avFace(g,M.ln2,3.0,.06,.1,s*2.2,3.6+i*.44,E.zr(3.6+i*.44)-.03,Math.PI);}avWall(g,M,E,[['d',-24.6,3.95],['v',-20,5,1.6,1],['l',-15.6]]);
 avC(g,2.4,1.1,2.4,sk,0,7.4,-21.8,.1);avIll(g,M,0,7.9,-21.6,.8,-1);avIll(g,M,0,11.7,9.2,.72);avCiw(g,M,0,6.9,-24.6,-1,true);avC(g,1.6,.06,1.6,M.tm,-3.0,6.93,-22.5);avC(g,1.6,.06,1.6,M.tm,3.0,6.93,-22.5);
 avCiw(g,M,0,6.4,15.95,1,true);avRafts(g,M,4.55,6.9,-15.6,5);avRafts(g,M,3.9,6.2,-9.4,4);avPad(g,M,H,-43.4,-27);if(hi){for(const s of[-1,1]){avDomeS(g,M.wh,.55,s*3.0,10.9,3.2,.5);avDomeS(g,M.wh,.35,s*2.9,12.3,6.0,.3);avC(g,.7,.8,.7,sk,s*4.2,6.8,1.6,.08);for(const k of[0,1,2])avBar(g,[s*4.3,4.0+k*.45,-12+k*.1],[s*5.2,4.0+k*.45,-9.6],.17,M.ln2,1);}}
 avDeckGuns(g,M,[['mk38',3.5,6.2,-1.6,90],['mk38',-3.5,6.2,-1.6,270],['m2',4.2,6.4,12.6,60],['m2',-4.2,6.4,12.6,300],['m2',4.3,6.9,-25.6,130],['m2',-4.3,6.9,-25.6,230]]);avWhip(g,M,[[3.4,11.7,5.6,3.6],[4.4,6.9,-24.2,4.5],[2.0,12.4,-1.2,2.6],[4.5,6.4,12,3]]);
 const G=avGun(g,M,0,4,28,.4,1.6,7.2,{kind:'st'});return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,0,4.5,20),mz(g,0,4.5,-14)],maxE:.8,dust:0};};
DETAIL.cn.ship=(t,lo)=>{const M=avShipI(t,lo,{sk:0x959da3}),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS1.map(q=>[q[0],q[1],q[2],q[3]+(q[0]>20?.35:q[0]>10?.15:0)]));H.rail(-43.5,-27);H.rail(16,46);H.band(33,35.4,1.0,M.tm,-.35);
 // one smooth deckhouse from side to side, bridge with radar faces, enclosed mast
 const A=avBlk(g,sk,5.45,-2,17.2,3.2,7.0,{cf:3.8,cr:.3,i:.75,rf:.8}),B=avBlk(g,sk,4.7,1.6,14.2,7.0,11.2,{cf:3.3,cr:2.6,i:.9,rf:1.1,rr:.8}),C=avBlk(g,sk,3.5,3.6,11.8,11.2,12.6,{cf:2.0,cr:1.2,i:.3,rf:.35,rr:.3});avWin(g,M,B,10.4,.62,2.4);
 for(const s of[-1,1])for(const[z,yaw,c]of[[1,Math.PI/4,3.3],[-1,Math.PI*3/4,2.6]]){const y=8.6,hw=B.hw(y),zz=z>0?B.zf(y)-c/2:B.zr(y)+c/2;avFace(g,M.ln,2.6,2.2,.06,s*(hw-c/2+.03),y,zz+z*.03,s*yaw,.24);avFace(g,dm('skin',0xa9b0b4),2.36,1.96,.1,s*(hw-c/2+.03),y,zz+z*.03,s*yaw,.24);}
 const K=avBlk(g,sk,2.5,4.4,9.8,12.6,18.6,{cf:1.5,cr:1.5,i:1.0,rf:1.1,rr:1.1});for(const s of[-1,1])for(const d of[1,-1]){avFace(g,M.ln2,1.3,1.3,.08,s*(K.hw(14.4)-.72),14.4,d>0?K.zf(14.4)-.72:K.zr(14.4)+.72,s*(d>0?1:3)*Math.PI/4,.17);if(hi)avFace(g,M.dk,.7,.7,.08,s*(K.hw(16.6)-.73),16.6,d>0?K.zf(16.6)-.73:K.zr(16.6)+.73,s*(d>0?1:3)*Math.PI/4,.17);}
 avBar(g,[0,18.5,7.1],[0,21.4,7.1],.14,sk,1);avDomeS(g,M.wh,.5,0,19.2,7.1);if(hi){avBar(g,[-2.4,17.6,7.1],[2.4,17.6,7.1],.1,sk);for(const s of[-1,1]){avBar(g,[s*2.4,17.6,7.1],[s*2.4,18.6,7.1],.05,M.dk);avBar(g,[s*1.4,17.6,7.1],[s*1.4,18.3,7.1],.05,M.dk);}avBar(g,[0,21.3,7.1],[0,23,7.1],.04,M.dk);avC(g,2.0,.14,.2,M.wh,0,13.2,10.6,.04);avBar(g,[0,12.6,10.6],[0,13.1,10.6],.1,sk);}
 avWall(g,M,A,[['d',9,4.0],['d',.6,4.0],['v',4.4,5.2,2,1],['v',2,5.2,1.4,1],['p',7.6,5.2],['p',6.6,5.2]]);avWall(g,M,B,[['d',7,7.8],['v',5.4,9.2]]);
 // team stripe on the house, funnel, boat bays
 for(const s of[-1,1]){avFace(g,M.tm,8.5,.7,.05,s*(A.hw(6.2)+.03),6.2,5,s*Math.PI/2,A.ps);}
 const D=avBlk(g,sk,5.1,-14.6,-1.8,3.2,6.6,{cf:.1,cr:.1,i:.55,rf:.1});for(const s of[-1,1])if(hi){avFace(g,M.dk,4.2,1.6,.05,s*(D.hw(4.7)+.02),4.7,-6.4,s*Math.PI/2,D.ps);for(let i=0;i<5;i++)avFace(g,sk,.1,1.6,.1,s*(D.hw(4.7)+.02),4.7,-8.1+i*.85,s*Math.PI/2,D.ps);avFace(g,M.ln2,2.6,1.4,.06,s*(D.hw(4.7)+.02),4.7,-11.4,s*Math.PI/2,D.ps);}
 avFun(g,M,3.1,-12.6,-3.6,6.6,12.4,{i:1.0,rf:1.6,rr:.8,n:3});avVls(g,M,0,3.8,20.3,8,8,.62);const E=avBlk(g,sk,5.1,-26.6,-14.5,3.1,7.2,{cf:.2,cr:.2,i:.6,rf:.1});avVls(g,M,0,7.3,-16.9,8,6,.6);
 for(const s of[-1,1]){avFace(g,M.ln,3.3,3.0,.06,s*2.25,4.75,E.zr(4.75)-.02,Math.PI,.04);if(hi)for(let i=0;i<6;i++)avFace(g,M.ln2,3.1,.06,.1,s*2.25,3.6+i*.46,E.zr(3.6+i*.46)-.03,Math.PI);avC(g,1.5,.06,1.5,M.tm,s*3.2,7.23,-22);}
 avWall(g,M,E,[['d',-24.8,4.0],['v',-20,5,1.8,1]]);
 // 24-tube short range missile launcher on the hangar, 11-barrel gun before the bridge
 avC(g,1.4,.6,1.4,sk,0,7.5,-23.4,.08);{const q=grp(g,0,8.5,-23.4);q.rotation.set(-.25,Math.PI,0,'YXZ');avC(q,2.0,1.3,1.7,sk,0,0,0,.1);if(hi)for(let a=0;a<6;a++)for(let b=0;b<4;b++)cyl(q,.12,.12,.04,M.dk,-.72+a*.29,-.42+b*.28,.86,'z',6);}
 avCiw(g,M,0,7.0,15.3,1,false);avPad(g,M,H,-43.4,-27.2);avRafts(g,M,4.4,7.2,-15.4,5);avRafts(g,M,4.35,6.6,-2.6,3);
 if(hi)for(const s of[-1,1]){avDomeS(g,M.wh,.6,s*3.2,7.7,-13.4,.4);avDomeS(g,M.wh,.42,s*2.6,13.1,5.2,.3);for(let i=0;i<3;i++)for(let j=0;j<4;j++)cyl(g,.1,.1,.7,M.dk,s*(4.3+j*.0)-s*i*.26,7.5+j*.0,-.6-j*.3,'y',6);}
 avWhip(g,M,[[3.0,12.6,4.4,3.4],[4.5,7.2,-25.8,4.5],[2.2,12.4,-5,2.4]]);
 const G=avGun(g,M,0,4,28,.4,1.6,7.2,{kind:'st',w:1.7,pts:[[-2.2,-.2],[-2.3,.6],[-1.0,1.95],[.5,1.95],[2.2,.6],[2.0,-.2]]});return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,0,4.5,20),mz(g,0,4.5,-14)],maxE:.8,dust:0};};
DETAIL.ru.ship=(t,lo)=>{const M=avShipI(t,lo,{sk:0x7f8a91,deck:0x6b3f33}),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS1.map(q=>[q[0],q[1]*.97,q[2]*.97,q[3]+(q[0]>16?.25:0)]));H.rail(-43.5,46);H.band(32,34.4,1.0,M.tm,-.35);
 const A=avBlk(g,sk,5.3,-1.5,13.6,3.2,6.8,{cf:2.8,cr:.3,i:.7,rf:.9}),B=avBlk(g,sk,4.5,2.4,12.6,6.8,9.8,{cf:2.6,cr:1.4,i:.5,rf:.7,rr:.4});avWin(g,M,B,9.05,.6,3.0);
 // tall pointed tower with four large radar faces and a rotating radar on top
 const K=avBlk(g,sk,3.3,2.6,9.4,9.8,16.8,{cf:2.0,cr:2.0,i:1.5,rf:1.6,rr:1.6});for(const s of[-1,1])for(const d of[1,-1]){const y=12.6,c=2.0;avFace(g,M.ln,2.4,2.8,.06,s*(K.hw(y)-c/2+.03),y,(d>0?K.zf(y)-c/2:K.zr(y)+c/2)+d*.03,s*(d>0?1:3)*Math.PI/4,.22);avFace(g,dm('skin',0x98a2a7),2.16,2.56,.1,s*(K.hw(y)-c/2+.03),y,(d>0?K.zf(y)-c/2:K.zr(y)+c/2)+d*.03,s*(d>0?1:3)*Math.PI/4,.22);}
 cyl(g,.8,.7,1.2,sk,0,17.2,6,'y',avN(16,6));const dish=grp(g,0,18.7,6);{const q=grp(dish,0,0,0);q.rotation.x=-.2;avC(q,3.4,1.5,.35,M.ln2,0,0,.1,.1);if(hi)for(let i=0;i<5;i++)box(q,3.3,.04,.42,M.dk,0,-.6+i*.3,.1);}if(hi)cyl(g,.16,.2,.8,M.dk,0,17.9,5.8,'y',10);
 {const w=grp(g,0,0,0);avBar(w,[0,16.6,4.2],[0,22.4,3.6],.13,sk,1);if(hi){for(const[y,l]of[[18.4,2.0],[20.2,1.5]]){avBar(w,[-l,y,4],[l,y,4],.07,sk);for(const s of[-1,1])avBar(w,[s*l,y,4],[s*l,y+.8,4],.035,M.dk);}avBar(w,[0,22.3,3.6],[0,23.2,3.5],.03,M.dk);}}
 for(const s of[-1,1])avFace(g,M.tm,7.5,.7,.05,s*(A.hw(6.0)+.03),6.0,4.6,s*Math.PI/2,A.ps);avWall(g,M,A,[['d',8.6,4.0],['d',.2,4.0],['v',3,4.8,1.8,1],['p',7,5.0],['p',6,5.0]]);avWall(g,M,B,[['d',5.4,7.6]]);
 const D=avBlk(g,sk,4.8,-14,-1.4,3.2,6.4,{cf:.1,cr:.1,i:.6,rf:.1});avFun(g,M,3.0,-12.4,-4.4,6.4,11.4,{i:.8,rf:1.4,rr:.6,n:3});if(hi)for(const s of[-1,1]){avFace(g,M.dk,3.6,1.5,.05,s*(D.hw(4.6)+.02),4.6,-5.6,s*Math.PI/2,D.ps);for(let i=0;i<5;i++)avFace(g,sk,.1,1.5,.1,s*(D.hw(4.6)+.02),4.6,-7.1+i*.75,s*Math.PI/2,D.ps);avFace(g,M.ln2,2.4,1.3,.06,s*(D.hw(4.6)+.02),4.6,-10.8,s*Math.PI/2,D.ps);}
 // launchers: Redut and the raised Kalibr block in front, Redut behind the funnel
 avVls(g,M,0,3.75,23.2,8,4,.5);{const q=avBlk(g,sk,2.9,15.2,20.4,3.3,4.6,{cf:.3,cr:.3,i:.25,rf:.25});avVls(g,M,0,4.65,17.8,4,5,.78);}const E=avBlk(g,sk,4.9,-26.2,-13.8,3.1,6.6,{cf:.2,cr:.2,i:.5,rf:.1});avVls(g,M,0,6.7,-15.6,8,4,.5);
 avFace(g,M.ln,4.6,2.8,.06,0,4.6,E.zr(4.6)-.02,Math.PI,.04);if(hi)for(let i=0;i<6;i++)avFace(g,M.ln2,4.4,.06,.1,0,3.5+i*.44,E.zr(3.5+i*.44)-.03,Math.PI);avWall(g,M,E,[['d',-24.4,4.0],['l',-14.6],['v',-22,5,1.4,.9]]);
 // Palash guns left and right of the hangar, targeting radar, decoys
 for(const s of[-1,1]){const q=grp(g,s*4.0,6.6,-20);cyl(q,.6,.7,.6,sk,0,.3,0,'y',avN(14,6));avC(q,.7,1.3,.8,sk,0,1.2,0,.1);avDomeS(q,M.dk,.28,0,2.05,0);for(const a of[-1,1]){avBar(q,[a*.62,1.2,-.4],[a*.62,1.24,1.7],.14,M.mt,1);if(hi)for(const b of[0,1])avBar(q,[a*.62,1.62+b*.3,-.7],[a*.62,1.62+b*.3,1.1],.13,M.ln2,1);}avC(g,1.5,.06,1.5,M.tm,s*2.0,6.63,-23.6);}
 avIll(g,M,0,9.8,10.9,.55);avPad(g,M,H,-43.4,-26.8);avRafts(g,M,4.3,6.4,-2.2,3);avRafts(g,M,2.6,6.6,-18.6,3);if(hi)for(const s of[-1,1]){avDomeS(g,M.wh,.5,s*3.4,7.3,.6,.4);avDomeS(g,M.wh,.4,s*2.8,10.5,3.2,.3);avC(g,.9,.9,.9,sk,s*3.4,7.0,-13,.1);}
 avDeckGuns(g,M,[['mtpu',4.1,6.6,-24.6,110],['mtpu',-4.1,6.6,-24.6,250]]);avWhip(g,M,[[3.6,9.8,3.4,3.6],[4.3,6.6,-22.6,4.5],[2.2,11.4,-5.4,2.4]]);
 const G=avGun(g,M,0,4,28,.4,1.6,7.2,{kind:'st',w:1.45,pts:[[-2.0,-.2],[-1.9,.5],[-1.3,1.9],[-.2,1.9],[2.2,.5],[2.1,-.2]]});return{g,dish,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,0,4.5,20),mz(g,0,4.5,-14)],maxE:.8,dust:0};};
// ---------------- Cold War ships ----------------
// twin rail launcher with missiles
function avRails(g,M,x,y,z,dir,o={}){const q=grp(g,x,y,z);if(dir<0)q.rotation.y=Math.PI;cyl(q,.75,.85,.5,M.sk,0,.05,0,'y',avN(18,7));avC(q,.5,1.1,.7,M.sk,0,.7,0,.08);const e=grp(q,0,1.35,0);e.rotation.x=-(o.el||.12);const S=o.one?[0]:[-.62,.62];for(const s of S){avC(e,.16,.2,3.0,M.dk,s,0,.4);avMs(e,M,.2,o.l||4.2,s,-.34,.6,M.wh,{f:[[-.4,2.6,.6],[.05,2,.7]],nose:M.dk});}if(!o.one)avC(e,1.4,.24,.5,M.sk,0,0,-.1,.06);}
// box of launch tubes, aimed up and out
function avTubes(g,M,x,y,z,yaw,el,nx,ny,r,l,m){const q=grp(g,x,y,z);q.rotation.set(-el,yaw,0,'YXZ');for(let a=0;a<nx;a++)for(let b=0;b<ny;b++){const X=(a-(nx-1)/2)*r*2.15,Y=b*r*2.15;cyl(q,r,r,l,m,X,Y,0,'z',avN(16,7));if(!avLO){cyl(q,r*.92,r*.92,.04,M.ln2,X,Y,l/2+.02,'z',16);for(const k of[-.32,.32])cyl(q,r*1.06,r*1.06,.12,M.dk,X,Y,l*k,'z',14);}}return q;}
// torpedo tubes in a bundle
const avTorp=(g,M,x,y,z,n,l=3.2)=>{if(avLO){avC(g,.9,.6,l,M.ln2,x,y+.6,z);return;}cyl(g,.45,.5,.5,M.dk,x,y+.2,z,'y',12);for(let i=0;i<n;i++){const X=x+(i-(n-1)/2)*.38;cyl(g,.17,.17,l,M.ln2,X,y+.62,z,'z',10);cyl(g,.18,.18,.08,M.rd,X,y+.62,z+l/2,'z',10);}};
// round funnel with a cap, leaning back
function avPipe(g,M,x,y,z,r,h,lean=.12,tilt=0,sq=1){const q=grp(g,x,y,z);q.rotation.set(-lean,0,-tilt);const S=avN(20,8);const b=cyl(q,r*1.06,r*.94,h,M.sk,0,h/2,0,'y',S),c=cyl(q,r*.98,r*.96,h*.16,M.bk,0,h*.94,0,'y',S);b.scale.z=c.scale.z=sq;if(avLO)return q;const k=cyl(q,r*1.02,r*1.02,.1,M.dk,0,h*.85,0,'y',S);k.scale.z=sq;for(const s of[-1,1]){avBar(q,[s*r*.3,.2,r*sq+.12],[s*r*.3,h+.5,r*sq*.9+.12],.07,M.dk,1);for(let i=0;i<5;i++)avBar(q,[s*r*.98,h*(.2+i*.12),-.2],[s*r*.98+s*.06,h*(.2+i*.12),.2],.02,M.dk);}cyl(q,r*.8,r*.8,.05,M.bk,0,h*1.02,0,'y',S);return q;}
// yardarms with small aerials
function avYards(g,M,x,z,L){if(avLO){for(const[y,w]of L.slice(0,1))box(g,w*2,.16,.16,M.sk,x,y,z);return;}for(const[y,w]of L){avBar(g,[x-w,y,z],[x+w,y,z],.06,M.sk);for(const s of[-1,1]){avBar(g,[x+s*w,y,z],[x+s*w,y+.8,z],.03,M.dk);avBar(g,[x+s*w*.55,y,z],[x+s*w*.55,y-.5,z],.03,M.dk);avBar(g,[x+s*w,y,z],[x,y-.9,z],.025,M.sk);}}}
// light guns on the deck: [kind, x, y, z, direction in degrees], the same places as in shield.js
function avDeckGuns(g,M,L){for(const[k,x,y,z,a]of L){const q=grp(g,x,y,z);q.rotation.y=a*Math.PI/180;if(k==='mk38'){cyl(q,.42,.5,.45,M.sk,0,.2,0,'y',avN(16,6));avC(q,.75,.6,1.15,M.sk,0,.72,-.05,.08);avBar(q,[0,.8,.4],[0,.86,2.6],avLO?.09:.05,M.mt,1);if(!avLO){avC(q,.3,.34,.4,M.dk,.5,.9,.1,.04);avBar(q,[0,.8,.45],[0,.83,1.3],.08,M.mt,1);}}else{cyl(q,.1,.2,1.0,M.dk,0,.5,0,'y',avN(12,5));avC(q,.15,.19,.8,M.mt,0,1.1,.05,.02);avBar(q,[0,1.12,.4],[0,1.12,1.65],avLO?.05:.028,M.mt);if(!avLO){avC(q,.17,.2,.3,M.dk,.18,1.1,.05,.02);for(const s of[-1,1]){const e=avC(q,.44,.62,.03,M.sk,s*.28,1.16,.42,.01);e.rotation.y=s*.28;}}}}}
// open gun mount for short range defence
function avAAgun(g,M,x,y,z,dir){const q=grp(g,x,y,z);if(dir<0)q.rotation.y=Math.PI;cyl(q,.55,.6,.3,M.dk,0,.1,0,'y',avN(14,6));avC(q,.8,.7,.8,M.sk,0,.6,0,.1);for(const s of[-1,1])avBar(q,[s*.18,.75,.3],[s*.18,1.05,1.7],avLO?.08:.045,M.mt,1);}
const avS0=(w,z0,z1)=>[[z0,w*.8,w*.72,3.0],[z0+8,w*.93,w*.86,3.02],[-14,w,w*.96,3.05],[2,w,w*.95,3.1],[14,w*.96,w*.84,3.15],[z1-20,w*.82,w*.58,3.35],[z1-11,w*.58,w*.3,3.7],[z1-4.5,w*.26,w*.08,4.15],[z1-1.2,w*.08,.04,4.45],[z1,.08,.03,4.6]];
DETAIL.us.ship_old=(t,lo)=>{const M=avShipI(t,lo,{deck:0x4a5057}),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS0(5.25,-43,46),{rake:3.4});H.rail(-42.5,44);H.band(29.5,31.7,1.0,M.tm,-.3);
 // bridge house in steps
 const A=avBlk(g,sk,4.5,-1,15.2,3.0,5.8,{cf:.8,cr:.1,i:.05,rf:.1}),B=avBlk(g,sk,3.9,2,14.4,5.8,8.3,{cf:.9,cr:.1,i:.06,rf:.1}),C=avBlk(g,sk,3.4,4.4,13.4,8.3,10.3,{cf:1.1,cr:.1,i:.08,rf:.1});avWin(g,M,C,9.55,.6,2.8);for(const s of[-1,1]){avC(g,1.4,.1,2,M.deck,s*4.0,8.4,11.6);if(hi)for(const z of[10.7,11.6,12.5])avBar(g,[s*4.65,8.4,z],[s*4.65,9.2,z],.03,sk);if(hi)avBar(g,[s*4.65,9.2,10.7],[s*4.65,9.2,12.5],.03,sk);avFace(g,M.tm,9,.6,.05,s*(B.hw(7.7)+.03),7.7,7.4,s*Math.PI/2,0);}
 avWall(g,M,A,[['d',12,3.75],['d',3,3.75],['p',9.4,4.6],['p',8.2,4.6],['p',7,4.6],['v',.6,4.6],['l',5]]);avWall(g,M,B,[['d',5,6.5],['p',12.4,7.0],['p',11.4,7.0],['l',3.4]]);
 // gun director with dish on the bridge, tripod mast with the search radar
 cyl(g,.8,.9,.7,sk,0,10.6,10,'y',avN(16,6));avC(g,2.0,1.3,1.5,sk,0,11.6,10,.12);{const e=grp(g,0,12.4,10.6);e.rotation.x=-.12;avDish(e,[[.05,0],[.5,.06],[.95,.3],[.9,.34],[.5,.14],[0,.06]],M.wh,0,0,0,18);}
 avBar(g,[0,8.3,5.6],[0,21.4,5.4],.24,sk,1);for(const s of[-1,1])avBar(g,[s*1.7,8.3,3.2],[0,16.4,5.3],.16,sk,1);avGrid(g,M.dk,0,18.0,6.0,3.6,1.3);avC(g,1.1,.14,1.5,sk,0,18,5.7);avYards(g,M,0,5.4,[[16.2,3.0],[19.9,1.7]]);if(hi){avBar(g,[0,21.3,5.4],[0,23.4,5.3],.04,M.dk);avC(g,1.6,.14,.2,M.wh,0,14.4,6.4);avBar(g,[0,14.2,5.5],[0,14.3,6.4],.07,sk);avDomeS(g,M.wh,.3,0,21.5,5.4);}
 // funnels, launcher box for Harpoon between them, second mast with the 3D radar on the aft funnel
 avPipe(g,M,0,5.6,-3.2,1.85,5.6,.14,0,1.45);const D=avBlk(g,sk,4.1,-20.6,-1,3.0,5.6,{cf:.1,cr:.1,i:.05,rr:.05});avPipe(g,M,0,5.4,-14.2,1.75,4.9,.14,0,1.4);
 {const q=grp(g,0,6.9,-8.4);cyl(q,.9,1.0,.7,sk,0,-1.0,0,'y',avN(16,6));q.rotation.x=-.12;for(let a=0;a<4;a++){avC(q,.62,1.5,2.6,sk,-1.02+a*.68,0,0,.06);if(hi)for(const y of[-.36,.36])avC(q,.5,.6,.06,M.ln2,-1.02+a*.68,y,1.32,.02);}}
 avLat(g,sk,0,-17.6,5.4,13.6,.7,.35,5);const dish=grp(g,0,13.7,-17.6);{const q=grp(dish,0,0,0);q.rotation.x=-.2;avC(q,3.0,2.4,.18,M.dk,0,1.4,.1,.03);if(hi)for(let i=0;i<7;i++)box(q,2.9,.05,.26,M.ln2,0,.4+i*.34,.1);cyl(q,.3,.35,.5,sk,0,.0,0,'y',12);}
 avWall(g,M,D,[['d',-2.4,3.75],['v',-5,4.4,1.8,.9],['v',-11,4.4,1.8,.9],['d',-17.6,3.75],['p',-15,4.5],['p',-14,4.5]]);for(const s of[-1,1]){avTorp(g,M,s*4.55,3.05,-6.4,3,2.8);avRhib(g,M,s*4.6,4.6,-12.2);}
 // missile directors, aft gun, Tartar launcher on its drum
 const E=avBlk(g,sk,3.2,-24.4,-19.6,3.0,6.2,{cf:.1,cr:.1,i:.05});avIll(g,M,0,6.2,-20.8,1.0,-1);avIll(g,M,0,7.2,-23.2,.95,-1);avC(g,1.6,1.1,1.6,sk,0,6.7,-23.2,.06);avWall(g,M,E,[['d',-22,3.75]]);
 {const q=grp(g,0,0,-26-2);q.rotation.y=Math.PI;const G2=avGun(q,M,0,3.45,0,.7,1.75,6.4,{w:1.45,h:1.9,r:.12});G2.pivot.rotation.x=-.05;}cyl(g,2.0,2.1,1.0,sk,0,3.5,-36,'y',avN(26,9));avRails(g,M,0,4.1,-36,-1,{one:1,el:.35,l:3.6});avRafts(g,M,3.95,5.62,-1.8,3);avRafts(g,M,3.95,5.62,-16,3);
 avC(g,1.5,.06,2.4,M.tm,0,3.12,-40.6);avWhip(g,M,[[2.8,10.3,6.4,3.4],[3.6,5.6,-19.4,4],[1.2,10.6,-3.6,2]]);
 const G=avGun(g,M,0,3.4,24,.7,1.8,6.7,{w:1.45,h:1.9,r:.12});cyl(g,1.5,1.6,.6,sk,0,3.3,24,'y',avN(24,8));return{g,dish,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,0,7.5,-8.4),mz(g,0,6,-35)],maxE:.8,dust:.1};};
DETAIL.cn.ship_old=(t,lo)=>{const M=avShipI(t,lo,{deck:0x4c5a52}),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS0(5.1,-45.6,48),{rake:3.8});H.rail(-45,46);H.band(33,35.2,1.0,M.tm,-.3);
 const A=avBlk(g,sk,4.2,4.4,16.6,3.0,5.6,{cf:1.2,cr:.1,i:.05,rf:.15}),B=avBlk(g,sk,3.6,5.6,15.2,5.6,7.7,{cf:1.2,cr:.1,i:.06,rf:.15}),C=avBlk(g,sk,3.0,7.6,14.4,7.7,9.6,{cf:1.0,cr:.1,i:.08,rf:.15});avWin(g,M,C,8.9,.6,2.4);
 for(const s of[-1,1]){avFace(g,M.tm,7.5,.6,.05,s*(B.hw(7.1)+.03),7.1,10,s*Math.PI/2,0);avC(g,1.2,.1,1.8,M.deck,s*3.5,7.75,12.4);if(hi){for(const z of[11.6,12.4,13.2])avBar(g,[s*4.05,7.75,z],[s*4.05,8.5,z],.03,sk);avBar(g,[s*4.05,8.5,11.6],[s*4.05,8.5,13.2],.03,sk);}}
 avWall(g,M,A,[['d',13,3.75],['d',6,3.75],['p',11.4,4.5],['p',10.2,4.5],['p',9,4.5],['l',7]]);avWall(g,M,B,[['d',7,6.4],['p',13.2,6.8],['p',12.2,6.8]]);
 // gun director, lattice mast with search radars
 cyl(g,.7,.8,.6,sk,0,9.8,12.2,'y',avN(16,6));avC(g,2.4,1.1,1.5,sk,0,10.7,12.2,.12);{const e=grp(g,0,11.3,12.9);avDish(e,[[.05,0],[.45,.06],[.75,.26],[.7,.3],[.4,.12],[0,.06]],M.wh,0,0,0,16);}
 avLat(g,sk,0,7.4,7.6,18.6,1.0,.4,7);avGrid(g,M.dk,0,18.7,7.4,4.2,1.5);cyl(g,.35,.4,.4,sk,0,18.7,7.4,'y',avN(10,5));avYards(g,M,0,7.4,[[16.0,2.9],[13.6,2.2]]);if(hi){avBar(g,[0,18.6,6.8],[0,22.4,6.6],.05,M.dk);avC(g,1.8,.14,.2,M.wh,0,14.4,8.5);avBar(g,[0,14.2,7.6],[0,14.3,8.5],.07,sk);avDomeS(g,M.wh,.32,.9,16.4,7.4);avDomeS(g,M.wh,.32,-.9,16.4,7.4);}else avBar(g,[0,18.6,6.8],[0,22.4,6.6],.09,M.dk);
 const D=avBlk(g,sk,3.6,-3.2,4.4,3.0,5.2,{cf:.1,cr:.1,i:.05}),E=avBlk(g,sk,3.6,-22.0,-10.2,3.0,5.2,{cf:.1,cr:.1,i:.05});avPipe(g,M,0,5.0,1.6,1.7,5.2,.15,0,1.45);avPipe(g,M,0,5.0,-16.6,1.7,5.2,.15,0,1.45);avLat(g,sk,0,-12.2,5.2,13,.6,.3,5);const dish=avGrid(g,M.dk,0,13.0,-12.2,2.6,1.1);
 avWall(g,M,D,[['d',3.4,3.75],['v',.6,4.2,1.8,.9]]);avWall(g,M,E,[['d',-11.2,3.75],['v',-15,4.2,1.8,.9],['v',-18,4.2,1.8,.9],['p',-20.6,4.3]]);
 // two swivelling triple missile boxes
 for(const[z,yaw]of[[-6.7,0],[-26,Math.PI]]){cyl(g,1.9,2.0,.5,M.dk,0,3.25,z,'y',avN(24,8));const q=avTubes(g,M,0,4.75,z,yaw,.24,3,1,.98,6.4,M.sk);avC(q,5.8,.3,3.4,sk,0,-1.05,0,.05);if(hi)for(const s of[-1,1])avBar(q,[s*3.1,-1,-1.4],[s*3.1,-1,1.4],.05,M.dk);}
 // eight-cell missile launcher, aft twin gun, light guns, depth charge rails
 cyl(g,1.1,1.25,.8,sk,0,3.4,-32,'y',avN(20,7));{const q=grp(g,0,4.8,-32);q.rotation.set(-.18,Math.PI,0,'YXZ');avC(q,2.7,1.5,2.6,sk,0,0,0,.08);if(hi)for(let a=0;a<4;a++)for(let b=0;b<2;b++)avC(q,.56,.6,.06,M.ln2,-.98+a*.65,-.35+b*.7,1.32,.02);cyl(q,.4,.4,.5,M.wh,0,1.0,0,'y',avN(14,6));}
 {const q=grp(g,0,0,-39);q.rotation.y=Math.PI;const G2=avGun(q,M,0,3.4,0,.7,1.9,5.6,{w:1.6,h:1.8,n:2,sp:.8,r:.1});G2.pivot.rotation.x=-.05;}
 for(const s of[-1,1]){avAAgun(g,M,s*3.1,5.2,3.4,1);avAAgun(g,M,s*2.9,5.2,-20.8,-1);avRhib(g,M,s*4.4,4.6,-14.5);}avRafts(g,M,3.4,5.2,-1.2,2);avRafts(g,M,3.4,5.6,7,2);
 avC(g,1.5,.06,2.2,M.tm,0,3.12,-43.4);avWhip(g,M,[[2.6,9.6,8.4,3.4],[3.2,5.2,-21.4,4],[1.2,10.2,1,2]]);
 const G=avGun(g,M,0,3.4,24,.7,1.9,7.0,{w:1.6,h:1.8,n:2,sp:.8,r:.1});cyl(g,1.6,1.7,.6,sk,0,3.3,24,'y',avN(24,8));return{g,dish,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,0,6,-3),mz(g,0,5.6,-31)],maxE:.8,dust:.1};};
DETAIL.ru.ship_old=(t,lo)=>{const M=avShipI(t,lo,{deck:0x6a3e33}),g=M.root,hi=M.hi,sk=M.sk,H=avHull(g,M,avS0(5.2,-47,50),{rake:4});H.rail(-46.5,48);H.band(35.5,37.7,1.0,M.tm,-.3);
 const A=avBlk(g,sk,4.4,-20,16.4,3.0,5.4,{cf:1.0,cr:.1,i:.05,rf:.15}),B=avBlk(g,sk,3.7,5.6,15.0,5.4,7.6,{cf:1.0,cr:.1,i:.08,rf:.2}),C=avBlk(g,sk,3.0,7.4,14.0,7.6,9.5,{cf:1.0,cr:.1,i:.1,rf:.2});avWin(g,M,C,8.85,.6,2.6);
 for(const s of[-1,1])avFace(g,M.tm,7.5,.6,.05,s*(B.hw(6.9)+.03),6.9,10,s*Math.PI/2,B.ps);
 avWall(g,M,A,[['d',12.6,3.75],['d',4,3.75],['p',10.6,4.4],['p',9.4,4.4],['p',8.2,4.4],['v',-1,4.2,1.8,.9],['v',-9,4.2,1.8,.9],['v',-15.6,4.2,1.8,.9],['d',-12,3.75],['l',6]]);avWall(g,M,B,[['d',7,6.2]]);
 // four funnels in pairs, leaning outwards
 for(const s of[-1,1]){avPipe(g,M,s*2.0,5.2,-.4,1.25,4.9,.14,s*.2,1.3);avPipe(g,M,s*2.0,5.2,-14.6,1.25,4.9,.14,s*.2,1.3);}
 // two lattice masts with big search radars, missile directors in front of and behind them
 avLat(g,sk,0,6.4,7.4,16.8,1.1,.45,6);avGrid(g,M.dk,0,16.9,6.4,3.8,1.6);cyl(g,.35,.4,.4,sk,0,16.9,6.4,'y',avN(10,5));avYards(g,M,0,6.4,[[14.2,2.7],[11.8,2.2]]);avLat(g,sk,0,-7.4,5.2,15.4,1.0,.45,6);const dish=avGrid(g,M.dk,0,15.5,-7.4,4.6,1.4,{yaw:Math.PI});cyl(g,.35,.4,.4,sk,0,15.5,-7.4,'y',avN(10,5));avYards(g,M,0,-7.4,[[12.6,2.4]]);avBar(g,[0,16.8,5.8],[0,21.3,5.6],avN(.05,.09),M.dk);
 for(const[y,z,d]of[[9.5,11.4,1],[5.4,-18.4,-1]]){const q=grp(g,0,y,z);if(d<0)q.rotation.y=Math.PI;cyl(q,.8,.9,.6,sk,0,.2,0,'y',avN(16,6));avC(q,2.2,1.0,1.1,sk,0,.95,0,.12);for(const[x,yy,r]of[[-.7,1.0,.55],[.7,1.0,.55],[0,2.0,.5]]){const e=grp(q,x,yy,.6);avDish(e,[[.05,0],[r*.6,.06],[r,.24],[r*.95,.28],[r*.55,.12],[0,.05]],M.wh,0,0,0,16);}if(hi)avBar(q,[0,1.2,.2],[0,2,.5],.12,sk);}
 // launchers fore and aft on their drums, aft twin gun
 for(const[z,d]of[[20,1],[-28,-1]]){cyl(g,1.7,1.9,1.9,sk,0,4.1,z,'y',avN(24,8));avRails(g,M,0,5.2,z,d,{el:.14,l:4.2});}
 {const q=grp(g,0,0,-37);q.rotation.y=Math.PI;const G2=avGun(q,M,0,3.4,0,.7,1.4,5,{w:1.35,h:1.5,n:2,sp:.55,r:.075});G2.pivot.rotation.x=-.06;}cyl(g,1.4,1.5,.6,sk,0,3.3,-37,'y',avN(24,8));
 // Termit missile boxes at the stern quarters, torpedo tubes, rocket launchers. No light guns: the first ships of the class had none
 for(const s of[-1,1]){for(const z of[-24.2,-31.4]){const q=avTubes(g,M,s*4.0,4.6,z,Math.PI-s*.06,.2,1,1,.78,5.4,M.sk);if(hi)avC(q,1.0,.9,1.0,sk,0,-1.05,.6,.05);}avRhib(g,M,s*4.55,4.7,2.6);cyl(g,.5,.5,.5,sk,s*2.6,5.7,15.0,'y',avN(12,5));if(hi)for(let i=0;i<6;i++){const a=i*Math.PI/3;avBar(g,[s*2.6+Math.cos(a)*.3,6.2+Math.sin(a)*.3,14.4],[s*2.6+Math.cos(a)*.3,6.45+Math.sin(a)*.3,15.8],.1,M.dk,1);}}
 avTorp(g,M,0,5.4,-3.8,5,4.2);avRafts(g,M,4.1,5.42,-4.6,4);avPad(g,M,H,-46.4,-41);avC(g,1.5,.06,2.0,M.tm,0,5.44,-17+.6);avWhip(g,M,[[2.6,9.5,8,3.4],[3.8,5.4,-19.4,4]]);
 const G=avGun(g,M,0,3.4,28,.7,1.4,5.3,{w:1.35,h:1.5,n:2,sp:.55,r:.075});cyl(g,1.4,1.5,.6,sk,0,3.3,28,'y',avN(24,8));return{g,dish,turret:G.turret,pivot:G.pivot,mz:[G.m,mz(g,4.2,6,-26),mz(g,0,7.4,20)],maxE:.8,dust:.1};};
// ---------------- drones ----------------
function avUav(t,lo,f){const M=avI(t,lo,{fine:1,thin:0,sk:f==='us'?0x8a9196:f==='cn'?0x9ba19c:0x868f92}),g=M.root,hi=M.hi,sk=M.sk;
 if(f==='ru'){// Orlan-10: high wing on a pole, engine in the nose, single tail boom
  const F=avFus([[2.2,.1,.1,.02,0,2],[1.95,.24,.24,.0,0,2.2],[1.2,.3,.34,0,0,2.8],[-.4,.28,.32,0,0,2.8],[-1.2,.16,.18,.06,0,2.4],[-1.6,.08,.08,.1,0,2],[-3.1,.05,.05,.12,0,2]],22);F.t(g,sk);avBlk(g,sk,.12,-.3,.5,.28,.52,{i:.02,rf:.1,rr:.05});
  for(const s of[-1,1]){avW(g,M,[0,.52,.62,-.28,.11],[s*2.4,.56,.5,-.2,.08],sk,{fl:[.4,.96,.74]});avW(g,M,[s*2.4,.56,.5,-.2,.08],[s*3.1,.72,.2,-.22,.04],sk,{tm:[.2,.85]});avW(g,M,[0,.12,-2.6,-3.1,.05],[s*.85,.12,-2.75,-3.1,.03],sk);avBar(g,[s*.24,.1,1.5],[s*.42,-.05,1.4],.05,M.dk,1);}
  avW(g,M,[0,.1,-2.55,-3.15,.05],[0,.85,-2.85,-3.2,.03],sk,{tm:[.45,.92]});cyl(g,.12,.09,.16,M.dk,0,.02,2.24,'z',avN(12,6));for(const s of[-1,1])avS(g,[0,.02+s*.04,2.33,2.29,.05],[s*.05,.02+s*.5,2.33,2.3,.02],M.bk);if(hi){cyl(g,.16,.16,.2,M.mt,.2,.12,1.85,'x',10);avBar(g,[-.2,.0,1.8],[-.36,-.12,1.2],.05,M.bn,1);}
  avBall(g,M,.17,0,-.42,.9);F.b(g,-1.0,-.7,M.tm,.01);if(hi){F.l(g,[1.7,.7,-.3],M.ln);for(const z of[.2,-.2])avBar(g,[0,-.32,z],[0,-.5,z-.05],.015,M.dk);avLamp(g,0,.315,-.6,0x8a2020,.03);}return{g,mz:[],dust:0};}
 // RQ-7 and ASN-209: engine pushing at the back, twin tail booms
 const cn=f==='cn',F=avFus([[cn?2.35:2.3,.03,.03,-.04,0,2],[2.1,.17,.16,-.03,0,2.2],[1.6,.28,.29,0,0,2.6],[.9,.32,.36,.02,0,cn?2.2:3.2],[-.6,.32,.36,.02,0,cn?2.2:3.2],[-1.1,.25,.26,.03,0,2.4],[-1.25,.18,.18,.03,0,2]],24);F.t(g,sk);
 for(const s of[-1,1]){avW(g,M,[s*.2,.27,.52,-.3,.12],[s*3.1,cn?.33:.29,cn?.3:.44,-.26,.06],sk,{tm:[.72,.86],fl:[.34,.96,.74]});const x=s*.82;avBar(g,[x,.2,.1],[x,.16,-3.05],.045,sk,1);if(!cn)avW(g,M,[x,.14,-2.7,-3.2,.05],[s*.06,.78,-2.78,-3.2,.04],sk,{tm:[.25,.95]});else{avW(g,M,[x,-.05,-2.6,-3.2,.05],[x,.68,-2.8,-3.2,.04],sk,{tm:[.5,.95]});}
  if(hi){avBar(g,[s*.2,-.28,-.5],[s*.52,-.58,-.55],.02,M.dk);cyl(g,.08,.08,.05,M.rb,s*.54,-.56,-.55,'x',12);cyl(g,.09,.09,.14,M.mt,s*.2,.14,-1.0,'x',10);avLamp(g,s*3.1,.3,.2,s>0?0x8a2020:0x1f7a3a,.03);}}
 if(cn)avW(g,M,[-.82,.62,-2.75,-3.15,.05],[.82,.62,-2.75,-3.15,.05],sk);
 if(hi){avBar(g,[0,-.28,1.6],[0,-.56,1.65],.02,M.dk);cyl(g,.07,.07,.05,M.rb,0,-.54,1.66,'x',12);F.l(g,[1.9,1.0,-.2,-.9],M.ln);cyl(g,.03,.03,.3,M.bn,.16,.3,-1.05,'z',8);avC(g,.2,.12,.3,M.dk,0,.4,-.7);avBar(g,[0,.38,.4],[0,.62,.36],.012,M.dk);avBar(g,[.12,-.02,2.05],[.12,-.02,2.4],.012,M.st);}
 cyl(g,.1,.07,.22,M.dk,0,.03,-1.36,'z',avN(12,6));for(const s of[-1,1])avS(g,[0,.03,-1.38,-1.44,.05],[s*.5,.12*s+.03,-1.39,-1.43,.02],M.bk);avBall(g,M,.19,0,-.42,1.05);F.b(g,-.55,-.2,M.tm,.01);return{g,mz:[],dust:0};}
function avUavl(t,lo,f){const M=avI(t,lo,{fine:1,sk:f==='us'?0x8d949a:f==='cn'?0x8f979c:0x7f898f,lt:0xa9afb2}),g=M.root,hi=M.hi,sk=M.sk;
 if(f==='ru'){// Orion: straight wing, propeller behind, V tail
  const F=avFus([[5.8,.04,.04,.02,0,2],[5.4,.34,.34,.06,0,2],[4.4,.62,.68,.1,0,2.2],[3,.72,.8,.06,0,2.4],[0,.66,.66,.04,0,2.6],[-2.4,.5,.5,.1,0,2.4],[-3.8,.42,.42,.14,0,2.2],[-4.2,.3,.3,.14,0,2]],30);F.t(g,sk,-10,190);F.t(g,M.lt,190,350);
  for(const s of[-1,1]){avW(g,M,[0,.52,.7,-1.3,.36],[s*8,.58,.45,-1.0,.22],sk,{fl:[.1,.98,.76],cut:[.1,.5,.98],sl:.1});avW(g,M,[s*8,.58,.45,-1.0,.22],[s*16.8,.72,.0,-.75,.07],sk,{tm:[.62,.76],fl:[.03,.95,.76]});avW(g,M,[s*.2,.3,-2.7,-3.9,.14],[s*1.9,2.1,-3.5,-4.4,.06],sk,{tm:[.55,.9],fl:[.1,.95,.7]});avPy(g,sk,s*3.0,.5,.1,-.2,.8,.08);avMs(g,M,.11,1.8,s*3.0,-.04,-.1,M.ol,{f:[[-.38,2.6,.24]],nose:M.gl});if(hi){avLamp(g,s*16.8,.72,-.1,s>0?0x8a2020:0x1f7a3a,.06);avC(g,.1,.24,.5,M.bk,s*.46,.34,-3.0,.02);}}
  cyl(g,.2,.12,.4,M.dk,0,.14,-4.35,'z',avN(14,6));for(let k=0;k<3;k++){const a=k*2.094+.4;avS(g,[0,.14,-4.36,-4.48,.08],[Math.cos(a)*.95,.14+Math.sin(a)*.95,-4.38,-4.46,.03],M.bk);}avBall(g,M,.34,0,-.9,3.2);F.b(g,-2.0,-1.4,M.tm,.014);if(hi){F.l(g,[5,3.6,1.4,-1],M.ln);avAnt(g,M,0,.72,1.8,.3);avAnt(g,M,0,-.66,-.6,-.25);avBar(g,[.2,.1,5.3],[.2,.1,6.0],.02,M.st);F.b(g,1.6,3.0,M.ln,.006,60,62);F.b(g,1.6,3.0,M.ln,.006,118,120);}return{g,mz:[],dust:0};}
 const cn=f==='cn';// Global Hawk; Soaring Dragon has a joined rear wing
 const F=avFus([[5.9,.05,.05,.0,0,2],[5.6,.36,.36,.06,0,2],[4.8,.66,.82,.22,0,2],[3.6,.8,1.04,.3,0,2],[2.2,.78,.9,.18,0,2.2],[0,.74,.72,.04,0,2.4],[-2.4,.64,.6,.04,0,2.4],[-4.2,.34,.34,.12,0,2.2],[-4.6,.2,.2,.14,0,2]],32);F.t(g,sk,-10,190);F.t(g,M.lt,190,350);
 // engine on the back
 const E=avFus([[-.7,.46,.4,.98,0,2.2],[-1.3,.58,.54,1.02,0,2.2],[-2.8,.56,.52,1.0,0,2.2],[-4.0,.42,.38,.92,0,2.2]],24,hi);E.t(g,sk);if(hi)cyl(g,.44,.44,.03,M.bk,0,.98,-1.1,'z',18);else cyl(g,.4,.4,.03,M.bk,0,.98,-.69,'z',7);avNoz(g,M,.38,.32,.5,0,.92,-3.95,M.bn);avBlk(g,sk,.36,-3.6,-1.2,.3,.8,{i:.0});
 for(const s of[-1,1]){if(!cn){avW(g,M,[s*.3,-.3,.9,-1.0,.36],[s*17,.15,-1.5,-2.2,.07],sk,{tm:[.6,.7],fl:[.08,.95,.76],cut:[.08,.4,.95],sl:.1});avW(g,M,[s*.3,.3,-2.9,-4.3,.16],[s*1.75,1.75,-3.8,-4.6,.07],sk,{tm:[.5,.92],fl:[.1,.92,.72]});avFus([[.5,.04,.04,-.32,s*5],[.1,.16,.15,-.32,s*5],[-1.2,.16,.15,-.3,s*5],[-1.8,.04,.04,-.2,s*5]],12).t(g,M.lt);}
  else{avW(g,M,[s*.3,-.35,1.8,.3,.32],[s*9.2,.05,-1.9,-2.8,.16],sk,{fl:[.1,.96,.74],sl:.1});avW(g,M,[s*9.2,.05,-1.9,-2.8,.16],[s*16.4,-.05,-3.2,-3.9,.06],sk,{tm:[.45,.62]});avW(g,M,[0,1.7,-3.2,-4.5,.16],[s*9.2,.1,-2.6,-3.3,.12],sk,{tm:[.12,.26]});avS(g,[s*9.2,-.02,-1.9,-3.2,.08],[s*9.2,.2,-2.2,-3.35,.07],sk);}
  if(hi){avLamp(g,s*(cn?16.4:17),cn?-.05:.15,cn?-3.3:-1.7,s>0?0x8a2020:0x1f7a3a,.06);}}
 if(cn)avW(g,M,[0,.5,-2.6,-4.4,.24],[0,1.78,-3.3,-4.6,.14],sk,{tm:[.62,.94]});avBall(g,M,.36,0,-.72,3.0);F.b(g,1.2,1.8,M.tm,.014,20,160);
 if(hi){F.l(g,[5.0,3.0,.4,-2.0,-3.6],M.ln);avFus([[1.9,.05,.04,-.62,0,2],[1.4,.42,.2,-.6,0,2],[-1.6,.42,.2,-.56,0,2],[-2.2,.05,.04,-.5,0,2]],16).t(g,M.lt);avAnt(g,M,0,-.72,-1.9,-.3);avAnt(g,M,0,.78,.2,.3);avBar(g,[.3,-.05,5.4],[.36,-.05,6.0],.02,M.st);}
 return{g,mz:[],dust:0};}
// four-armed drone: K = size, motors at +-.46
function avQuad(g,M,K,fr,o={}){const hi=M.hi,a=.46*K;for(const s of[-1,1])for(const d of[-1,1]){const x=s*a,z=d*a;avBar(g,[s*.05*K,0,d*.07*K],[x,0,z],.014*K+(avLO?.004:0),fr);if(hi)cyl(g,.04*K,.04*K,.08*K,M.mt,x,.035*K,z,'y',12);const y=.085*K,q=grp(g,x,y,z);q.rotation.y=s*d*.7+x;if(!hi)box(q,.52*K,.012,.04*K,o.pr||M.bk);else for(const e of[-1,1])avS(q,[0,.0,.02*K,-.02*K,.012*K],[e*.26*K,.012*K,.012*K,-.022*K,.006*K],o.pr||M.bk);if(hi){cyl(g,.05*K,.05*K,.012*K,M.st,x,.07*K,z,'y',12);cyl(g,.012*K,.012*K,.04*K,M.st,x,.1*K,z,'y',8);avBar(g,[s*.1*K,.016*K,d*.12*K],[x*.9,.016*K,z*.9],.005*K,o.wire||M.rd);if(o.feet)avBar(g,[x*.98,-.01,z*.98],[x*1.04,-.16*K,z*1.04],.012*K,fr);}}}
const avRound=(g,M,x,y,z,l,r)=>{const m=M.ol;avRev(g,[[r*.55,-l*.5],[r*.6,-l*.2],[r,-l*.05],[r,l*.12],[r*.25,l*.42],[r*.2,l*.5],[0,l*.5]],m,x,y,z,16);if(!avLO){cyl(g,r*1.02,r*1.02,.012,M.yl,x,y,z+l*.05,'z',14);cyl(g,r*.24,r*.24,.03,M.st,x,y,z+l*.5,'z',8);}};
function avFpv(t,lo,fiber){const M=avI(t,lo,{thin:0}),g=M.root,hi=M.hi,K=fiber?1.15:1,fr=dm('plain',0x1f2123);avQuad(g,M,K,fr,{pr:dm('plain',fiber?0x23262a:0x4d5a2c)});avC(g,.13*K,.018,.34*K,fr,0,-.02*K,0,.005);avC(g,.13*K,.018,.32*K,fr,0,.05*K,0,.005);
 avC(g,.1*K,.075*K,.22*K,M.dk,0,.1*K,-.03,.014);avC(g,.108*K,.03*K,.05*K,M.tm,0,.13*K,-.08*K,.008);avC(g,.3*K,.012,.06*K,M.tm,0,.062*K,-.13*K,.004);
 if(hi){const c=grp(g,0,.05*K,.19*K);c.rotation.x=-.45;avC(c,.07*K,.07*K,.05*K,M.dk,0,0,0,.01);cyl(c,.025*K,.022*K,.05*K,M.gl,0,0,.04*K,'z',avN(12,5));}
 if(hi){for(const s of[-1,1])for(const z of[-.13,.13])cyl(g,.009,.009,.07*K,M.st,s*.05*K,.015*K,z*K,'y',8);avBar(g,[.02,.1*K,.02*K],[.05,.03*K,.12*K],.008,M.rd);avBar(g,[-.02,.1*K,.02*K],[-.05,.03*K,.12*K],.008,M.bk);avC(g,.05*K,.03*K,.05*K,M.rd,.02,.01*K,-.12*K,.006);for(const z of[-.1,.04])avC(g,.115*K,.085*K,.02,M.bk,0,.1*K,z*K,.004);}
 if(fiber){avRound(g,M,0,-.09*K,.27*K,.62,.075);cyl(g,.135,.135,.36,dm('plain',0xb9b39a),0,-.2,-.14,'z',avN(20,8));if(hi)cyl(g,.145,.145,.03,M.dk,0,-.2,.05,'z',20);avRev(g,[[.03,-.2],[.145,-.05],[.145,0]],M.dk,0,-.2,-.31,18);if(hi){avBar(g,[0,-.2,-.5],[.02,-.24,-.8],.004,M.wh);for(const z of[-.24,-.02])avBar(g,[0,-.07,z],[0,.0,z],.02,fr);for(const s of[-1,1])avBar(g,[s*.13,-.2,-.14],[s*.06,-.02,-.14],.012,fr);}}
 else{avRound(g,M,0,-.125,.14,.76,.07);if(hi){for(const z of[-.03,.1])avC(g,.16,.02,.02,M.bk,0,-.05,z,.004);avBar(g,[.03,.1,-.14],[.07,.27,-.2],.007,M.bk);cyl(g,.018,.018,.03,M.rd,.07,.275,-.2,'y',8);avBar(g,[-.03,.06,-.16],[-.12,.2,-.22],.004,M.bk);}}
 return{g,mz:[],dust:0};}
function avHunt(t,lo){const M=avI(t,lo,{thin:0,sk:0x3f464d}),g=M.root,hi=M.hi;
 // bullet-shaped interceptor: four fins with a motor at each tip
 const F=avFus([[.7,.01,.01,0,0,2],[.6,.06,.06,0,0,2],[.44,.105,.105,0,0,2],[.2,.13,.13,0,0,2],[-.2,.13,.13,0,0,2],[-.42,.085,.085,0,0,2]],26);F.t(g,M.sk);F.b(g,.44,.5,M.gl,.004,30,150);F.b(g,-.06,.04,M.tm,.005);F.b(g,.6,.69,dm('plain',0x9a3b2a),.004);if(hi)F.l(g,[.3,.12,-.2],M.ln);
 for(let k=0;k<4;k++){const q=grp(g);q.rotation.z=k*Math.PI/2+Math.PI/4;avS(q,[.08,0,.02,-.26,.03],[.27,0,-.1,-.24,.018],M.sk);cyl(q,.028,.034,.17,M.mt,.28,0,-.15,'z',avN(12,4));if(hi)avRev(q,[[.034,0],[.02,.04],[0,.055]],M.mt,.28,0,-.065,10);if(hi)for(const e of[-1,1])avS(q,[.28,e*.012,-.245,-.26,.02],[.28+e*.03,e*.14,-.247,-.257,.008],M.bk);if(hi){avS(q,[.08,0,.02,-.26,.03],[.27,0,-.1,-.24,.018],M.tm,.55,.75,0,1,.003);avBar(q,[.09,0,-.24],[.13,0,-.42],.01,M.dk);}}
 cyl(g,.05,.05,.03,M.bk,0,0,-.43,'z',avN(12,5));return{g,mz:[],dust:0};}
function avQuadcopter(t,lo){const M=avI(t,lo,{thin:0,sk:0x8f9493}),g=M.root,hi=M.hi,K=.9;avQuad(g,M,K,M.sk,{pr:dm('plain',0x5a6064),feet:1,wire:M.dk});
 const F=avFus([[.27,.03,.02,.0,0,2.4],[.22,.085,.05,.0,0,2.8],[.05,.105,.07,.01,0,3],[-.2,.095,.065,.01,0,3],[-.27,.05,.035,.0,0,2.6]],24);F.t(g,M.sk);avC(g,.11,.025,.2,M.dk,0,.082,-.11,.01);F.b(g,-.02,.04,M.tm,.004,20,160);avC(g,.09,.014,.05,M.tm,0,.098,-.13,.004);
 // camera on its gimbal
 {const b=new THREE.Mesh(new THREE.SphereGeometry(.058,avN(16,6),avN(10,4)),M.dk);b.position.set(0,-.085,.2);g.add(b);}if(hi){avC(g,.03,.07,.05,M.sk,.068,-.06,.19,.008);avC(g,.12,.02,.06,M.sk,0,-.03,.19,.006);cyl(g,.03,.028,.03,M.gl,0,-.085,.25,'z',14);cyl(g,.012,.012,.02,M.gl,.03,-.07,.245,'z',8);for(const s of[-1,1]){cyl(g,.014,.014,.012,M.gl,s*.05,.005,.255,'z',8);avLamp(g,s*.41,.02,.41,s>0?0x8a2020:0x1f7a3a,.013);cyl(g,.016,.016,.01,M.gl,s*.04,-.058,-.05,'y',8);}avC(g,.05,.03,.04,M.dk,0,-.055,-.2,.006);}
 return{g,mz:[],dust:0};}
function avKam(t,lo,f){const M=avI(t,lo,{sk:f==='us'?0x8b8f8a:f==='cn'?0x8e948f:0x4c5054}),g=M.root,hi=M.hi,sk=M.sk;
 // delta wing with the body running through it, fins at the tips, propeller behind
 const F=avFus([[2.08,.01,.01,-.02,0,2],[1.95,.07,.07,-.01,0,2],[1.6,.15,.15,0,0,2.1],[1.1,.2,.21,.02,0,2.2],[-.6,.21,.21,.02,0,2.4],[-1.35,.17,.17,.02,0,2.3],[-1.55,.1,.1,.02,0,2]],24);F.t(g,sk);
 for(const s of[-1,1]){avS(g,[s*.12,0,1.5,-1.35,.16],[s*.42,0,.95,-1.38,.14],sk);avW(g,M,[s*.42,0,.95,-1.38,.14],[s*1.25,0,-.72,-1.5,.06],sk,{tm:[.5,.72],fl:[.05,.95,.82],cut:[.05,.5,.95]});avW(g,M,[s*1.25,-.26,-.75,-1.52,.05],[s*1.25,.32,-1.05,-1.72,.035],sk,{tm:[.6,.9]});if(hi){cyl(g,.06,.06,.16,M.mt,s*.14,.1,-1.42,'x',10);for(let i=0;i<4;i++)cyl(g,.07,.07,.012,M.st,s*(.09+i*.035),.1,-1.42,'x',10);avBar(g,[s*.14,.04,-1.5],[s*.2,-.02,-1.72],.018,M.bn,1);}}
 F.b(g,-.5,-.25,M.tm,.008,30,150);cyl(g,.05,.03,.14,M.dk,0,.02,-1.62,'z',avN(12,5));for(const s of[-1,1])avS(g,[0,.02,-1.64,-1.7,.03],[s*.36,.02+s*.1,-1.65,-1.68,.01],M.bk);
 if(hi){F.l(g,[1.62,1.0,.2,-.9],M.ln);if(f!=='ru'){avBall(g,M,.07,0,-.18,1.35);avC(g,.16,.05,.3,M.dk,0,.24,-.2,.015);}else{for(const s of[-1,1])cyl(g,.035,.035,.02,M.wh,s*.1,.235,-.1,'y',10);cyl(g,.035,.035,.02,M.wh,0,.24,-.35,'y',10);}avBar(g,[.05,.0,1.9],[.05,0,2.12],.008,M.st);avBar(g,[0,.2,-.7],[0,.36,-.75],.008,M.dk);avC(g,.06,.1,.3,M.dk,0,-.2,-1.0,.01);}
 return{g,mz:[],dust:0};}
for(const f of['us','cn','ru'])Object.assign(DETAIL[f],{uav:(t,lo)=>avUav(t,lo,f),uavl:(t,lo)=>avUavl(t,lo,f),d_fpv:(t,lo)=>avFpv(t,lo,false),d_fiber:(t,lo)=>avFpv(t,lo,true),d_hunt:avHunt,d_quad:avQuadcopter,d_kam:(t,lo)=>avKam(t,lo,f)});
// panel lines for the helicopters and spy drones, which have no fine cockpit
for(const f of['us','cn','ru'])for(const[ty,p]of[['uh60',[1,1,1.25,.1]],['heli',[.9,1,1.1,.1]],['uh60_old',[1,1,1.25,.1]],['heli_old',[.9,1,1.1,.1]],['uavl',[1,.4,.95,.2]],['uav',[.5,.5,.35,.2]]]){const F=DETAIL[f][ty];if(F)DETAIL[f][ty]=(t,lo)=>({panel:p,...F(t,lo)});}
