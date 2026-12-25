'use strict';
// ================= more aircraft: Chinese and Russian fighters and attack planes =================
// Used by the Godot version only. Conventions are in detail.js, helpers in detail_air.js; the types are in wings.js. Every name here starts with wb. Real sizes in metres.
// su-35s and j-16 (wbFlanker), mig-29smt, j-10c, q-5 and q-5l (wbFantan), jh-7a, su-25sm3, su-17m3; their wheels are at the end.
const wbHex=c=>dm('plain',c),wbFine=R=>{const L=avFine(R);return avLO?L:L.filter((q,i)=>i%2===0||i===L.length-1);}; // smooth rings, half as many as avFus takes
// small body with half the triangles
function wbFus(R,seg){const k=avFI;avFI=false;const F=avFus(R,seg);avFI=k;return F;}
// smooth air duct or engine pod: rings [z,halfWidth,halfHeight,centreY,centreX,squareness] like avFus, open mouth at the front with a round lip.
// o.rake = metres the top of the mouth lies further forward per metre of height, o.side = the same outwards, o.fade = length over which that fades, o.deep, o.up = material of what looks up
function wbDuct(g,R,m,md,o={}){const L=wbFine(R),n=avN(32,8),zf=L[L.length-1][0],K=L.map(q=>{const f=Math.max(0,1-(zf-q[0])/(o.fade||2)),e=2/q[5],r=[];for(let j=0;j<n;j++){const a=(j+.5)/n*Math.PI*2,c=Math.cos(a),s=Math.sin(a),x=Math.sign(c)*Math.pow(Math.abs(c),e)*q[1],y=Math.sign(s)*Math.pow(Math.abs(s),e)*q[2];r.push([q[4]+x,q[3]+y,q[0]+((o.rake||0)*y+(o.side||0)*x*Math.sign(q[4]||1))*f]);}return r;});
 const F=K[K.length-1],c=[0,1,2].map(i=>F.reduce((s,q)=>s+q[i],0)/n),k=o.k||.9,inn=(k,dz)=>F.map(q=>[c[0]+(q[0]-c[0])*k,c[1]+(q[1]-c[1])*k,q[2]+dz]);const D=avL(g,K,m,{smooth:1,c1:false});if(o.up)wbPart(g,D,o.up,q=>q.y>.12);avL(g,[F,inn((1+k)/2,.03)],m,{c0:false,c1:false});avL(g,[inn((1+k)/2,.03),inn(k,0)],m,{c0:false,c1:false});avL(g,[inn(k,0),inn(k*.93,-(o.deep||1.4))],md||dm('plain',0x15171a),{c0:false,smooth:1});}
// blended back (s=1) or belly (s=-1) of a fighter: rows [z, half width to the sharp edge, height of that edge, height of the hump, its width, thickness]
function wbBlend(g,S,m,s=1){const L=wbFine(S),n=avN(24,8),v=[],ix=[];for(const[z,e,y,H,w,t]of L)for(let j=0;j<=n;j++){const u=j/n*2-1,x=e*u;v.push(x,y+s*(H*Math.exp(-Math.pow(Math.abs(x/w),2.4))*(1-u*u*u*u)+t*(1-u*u)),z);}
 const w=n+1;for(let i=0;i<L.length-1;i++)for(let j=0;j<n;j++){const a=i*w+j,b=a+1,c=a+w,d=c+1;if(s>0)ix.push(a,c,d,a,d,b);else ix.push(a,d,c,a,b,d);}const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.setIndex(ix);G.computeVertexNormals();const M=new THREE.Mesh(G,m);g.add(M);return M;}
// gives the faces of the mesh o whose normal passes test(n) the material b
function wbPart(g,o,b,test){const G=o.geometry.index?o.geometry.toNonIndexed():o.geometry,P=G.attributes.position.array,N=G.attributes.normal.array,U=[[],[]],W=[[],[]],A=new THREE.Vector3(),B=new THREE.Vector3(),C=new THREE.Vector3();for(let i=0;i<P.length;i+=9){A.fromArray(P,i).applyMatrix4(o.matrixWorld);B.fromArray(P,i+3).applyMatrix4(o.matrixWorld);C.fromArray(P,i+6).applyMatrix4(o.matrixWorld);B.sub(A);C.sub(A);B.cross(C).normalize();const k=test(B)?1:0;for(let j=0;j<9;j++){U[k].push(P[i+j]);W[k].push(N[i+j]);}}
 if(!U[1].length)return;if(!U[0].length){o.material=b;return;}const mk=k=>{const H=new THREE.BufferGeometry();H.setAttribute('position',new THREE.Float32BufferAttribute(U[k],3));H.setAttribute('normal',new THREE.Float32BufferAttribute(W[k],3));return H;};o.geometry=mk(0);const c=new THREE.Mesh(mk(1),b);c.position.copy(o.position);c.quaternion.copy(o.quaternion);c.scale.copy(o.scale);o.parent.add(c);}
// paints everything of material a that looks down with material b (light undersides of wings)
function wbBelly(g,a,b,lim=-.35){g.updateMatrixWorld(true);const Q=[];g.traverse(o=>{if(o.isMesh&&o.material===a)Q.push(o);});for(const o of Q)wbPart(g,o,b,n=>n.y<lim);}
// missiles by name: [radius, length, colour, nose colour, fins]
const wbAAM={pl10:[.08,3.0,0xb9bcb6,0x3a3c3e,[[-.45,3.6,.24],[-.12,2.0,1.1]]],pl15:[.102,4.0,0xb9bcb6,0xd6d4c8,[[-.45,2.7,.26],[-.02,2.2,.34]]],r77:[.1,3.6,0xb4b8b6,0x8f9698,[[-.46,3.4,.07],[-.05,2.0,.95]]],r74:[.085,2.95,0xb4b8b6,0x34373a,[[-.44,3.2,.3],[.27,1.7,.12],[.33,2.9,.2]]],r60:[.065,2.1,0xb4b8b6,0x34373a,[[-.42,3.6,.3],[.33,2.4,.12]]],pl5:[.064,2.9,0xb9bcb6,0x3a3c3e,[[-.44,4.2,.42],[.32,3.4,.2]]]};
function wbMis(g,M,k,x,y,z){const q=wbAAM[k];avMs(g,M,q[0],q[1],x,y,z,dm('plain',q[2]),{f:q[4],nose:dm('plain',q[3])});if(avFI)avC(g,.07,.07,q[1]*.62,M.ln,x,y+q[0]+.035,z-.1,.01);}
// guided bomb or big missile: body m, seeker head, strakes and tail fins
function wbGbu(g,M,r,l,x,y,z,m,o={}){if(avLO){avRev(g,[[0,-l/2],[r,-l*.3],[r,l*.3],[0,l/2]],m,x,y,z,12);return;}avRev(g,[[r*.7,-l/2],[r,-l*.42],[r,l*.3],[r*.78,l*.41],[r*.6,l*.44]],m,x,y,z,16);avRev(g,[[r*.6,l*.44],[r*.55,l*.48],[r*.25,l*.5],[0,l*.505]],o.eye?M.gl:o.nose||M.dk,x,y,z,16);cyl(g,r*.68,r*.68,.02,M.bk,x,y,z-l/2-.004,'z',14);
 for(const[at,sp,ch]of o.f||[[-.42,3.2,.32],[.36,2.4,.14]])for(const a of[Math.PI/4,-Math.PI/4]){const b=box(g,r*sp*2,.022,ch,m,x,y,z+at*l);b.rotation.z=a;}cyl(g,r*1.015,r*1.015,.05,o.band||M.yl,x,y,z+l*.22,'z',16);}
// small things on a wing A-B on the side s: worn front edge, lamp at the tip, wicks, access panels
function wbTrim(g,M,A,B,s,ed,o={}){if(!avFI)return;avS(g,A,B,ed,o.r||0,1,0,.03,.003);avLamp(g,B[0],B[1],B[2]-.22,s>0?0x8a2020:0x1f7a3a);avWick(g,M,A,B,o.w||[.6,.75,.9]);for(const f of o.p||[.14,.3,.46])avS(g,A,B,M.ln,f,f+.1,.36,.365,.004);for(const f of o.p||[.14,.3,.46])avS(g,A,B,M.ln,f,f+.1,.55,.555,.004);}

// ---------------- Su-35S and J-16 ----------------
function wbFlanker(t,lo,cn){const M=avI(t,lo,cn?{sk:0x565c61,lt:0x666c71,ln:0x3a3f43,cg:0x3c3a30,fine:1}:{pt:0x60707b,lt:0x91a7b6,ln:0x3f4b55,cg:0x3a3c36,fine:1}),g=M.root,hi=M.hi,sk=cn?M.sk:M.pt;M.sk=sk;
 const rad=dm('skin',cn?0x757b7f:0x7d8a93),ed=dm('skin',cn?0x4a5055:0x4a5862),cap=dm('skin',cn?0x3b4044:0x39434b);
 // forward fuselage with the drooped nose, tail sting between the engines
 const F=avFus([[11.0,.02,.02,-.5,0,2],[10.4,.2,.2,-.46,0,2],[9.4,.42,.43,-.34,0,2],[8.2,.6,.63,-.2,0,2.05],[7,.72,.78,-.08,0,2.1],[5.6,.8,.88,.02,0,2.2],[4.2,.86,.86,.1,0,2.3],[2.4,.9,.74,.14,0,2.5],[0,.9,.52,.1,0,2.6],[-3,.72,.42,.06,0,2.5],[-6,.46,.36,.06,0,2.3],[-8.4,.3,.3,.06,0,2],[-10.3,.22,.24,.04,0,2],[-10.8,.17,.18,.04,0,2],[-10.9,.08,.09,.04,0,2]],22);
 if(cn)F.t(g,sk);else{F.t(g,sk,-14,194);F.t(g,M.lt,194,346);}F.b(g,9.35,10.97,rad,.006);
 // canopy: one seat (Su-35S), two (J-16)
 avCan(g,M,cn?3.0:3.9,7.35,.52,cn?.78:.72,.6,{fr:cn?[6.45,4.75]:[6.5],k:cn?.6:.55,F,seats:cn?[5.75,4.15]:[5.55],hud:1,helmet:cn?0xb4b6b0:0xc6c6bc,suit:cn?0x4a5a50:0x3f5360});
 // blended back with its hump, sharp curved root extensions; flat belly between the engine boxes
 const h=cn?[1.08,1.0,.86,.62]:[1.0,.88,.72,.52];wbBlend(g,[[5.9,.8,.1,.02,.5,.02],[5.3,.98,.1,.1,.5,.06],[4.5,1.3,.09,cn?.5:.75,.56,.1],[3.6,1.64,.07,h[0],.62,.14],[2.6,1.92,.05,h[0],.7,.17],[1.6,2.14,.03,h[1],.8,.18],[.4,2.3,.02,h[2],.92,.18],[-2.4,2.36,.02,h[3],.95,.17],[-5,2.36,.02,.34,.8,.14],[-7.0,2.3,.02,.2,.6,.1],[-7.5,2.26,.02,.1,.5,.03]],sk,1);
 wbBlend(g,[[5.9,.8,.09,.02,.5,.02],[4.5,1.3,.08,.3,.6,.05],[2.6,1.92,.04,.4,.7,.08],[.4,2.3,.01,.36,.9,.12],[-5,2.36,.01,.3,.8,.12],[-7.5,2.26,.01,.05,.5,.03]],M.lt,-1);
 for(const s of[-1,1]){
  // box intake raked back, round engine behind it, nozzle
  wbDuct(g,[[2.7,.62,.66,-.78,s*1.38,9],[1.4,.64,.68,-.78,s*1.38,7],[-1,.66,.68,-.7,s*1.38,4.5],[-3.4,.68,.68,-.5,s*1.36,2.8],[-5.6,.68,.68,-.34,s*1.34,2.1],[-7.0,.62,.62,-.3,s*1.33,2]],M.lt,M.bk,{rake:.62,fade:2.2,deep:2.2,up:sk});avFan(g,M,.46,s*1.38,-.74,.75,22);
  avNoz(g,M,.62,.5,1.75,s*1.33,-.3,-6.95,M.bn,{n:14,two:M.st});
  if(avFI){for(let k=0;k<6;k++)avC(g,.035,.05,.34,M.bk,s*2.03,-.5-k*.09,1.5-k*.05,.004);for(let k=0;k<5;k++)avC(g,.3,.018,.05,M.bk,s*1.4,-1.462,.8-k*.14,.004);}
  // wing, fins, tailplanes, booms that carry them, ventral fins
  const A=[s*2.12,.02,1.55,-4.9,.36],B=[s*7.2,.02,-3.1,-4.85,.1],f0=[s*2.2,.05,-3.4,-7.6,.26],f1=[s*2.24,3.5,-6.5,-8.05,.1],T0=[s*2.35,-.06,-5.3,-8.5,.2],T1=[s*4.95,-.06,-7.85,-9.35,.07];
  avW(g,M,A,B,sk,{tm:[.6,.72],fl:[.03,.95,.79],cut:[.03,.55,.95],sl:.12});avL(g,(lo?[[-8.5,.05,.05],[-6,.19,.24],[-2,.03,.05]]:[[-8.5,.05,.05],[-7.6,.16,.18],[-5.5,.19,.26],[-3.0,.12,.2],[-2,.03,.05]]).map(([z,w,k])=>[[s*(2.24+w),-.05,z],[s*2.24,-.05+k*.6,z],[s*(2.24-w),-.05,z],[s*2.24,-.05-k,z]]),sk);
  avW(g,M,T0,T1,sk);avW(g,M,f0,f1,sk,{tm:[.72,.9],fl:[.12,.7,.7]});avS(g,f0,f1,cap,.92,1,0,1,.005);if(hi)avS(g,[s*2.3,-.1,-5.0,-6.9,.1],[s*2.42,-1.0,-6.0,-7.1,.05],sk);
  // wingtip: jammer pods (Su-35S) or missiles on their rails (J-16)
  if(cn){if(hi)avC(g,.09,.12,2.6,sk,s*7.27,.02,-3.7);wbMis(g,M,'pl10',s*7.36,.02,-3.2);}else wbFus([[-1.7,.02,.02,.02,s*7.33,2],[-2.1,.1,.1,.02,s*7.33,2],[-2.5,.13,.13,.02,s*7.33,2],[-5.0,.13,.13,.02,s*7.33,2],[-5.4,.07,.07,.02,s*7.33,2]],14).t(g,M.lt);
  // stores: long-range missiles under the engines and wings, short-range outside, bombs or missiles on the inner pylon
  const lr=cn?'pl15':'r77';avPy(g,sk,s*5.7,-.02,-.3,-2.7,1.5);wbMis(g,M,cn?'pl10':'r74',s*5.7,-.42,-2.4);avPy(g,sk,s*4.6,-.05,-.36,-1.9,1.7);wbMis(g,M,lr,s*4.6,-.5,-1.6);avPy(g,sk,s*3.35,-.08,-.42,-1.1,2.2,.12);
  if(cn)wbGbu(g,M,.17,3.0,s*3.35,-.62,-.7,dm('plain',0x8b9092),{eye:1,f:[[-.42,3.0,.3],[.05,2.2,.5]]});else wbGbu(g,M,.19,4.2,s*3.35,-.63,-.6,dm('plain',0xaeb2b0),{nose:wbHex(0xc9c7ba),f:[[-.44,2.6,.36],[.0,2.2,.8]]});if(hi){avPy(g,sk,s*1.38,-1.44,-1.6,-.8,1.4);wbMis(g,M,lr,s*1.38,-1.73,-.9);}
  if(avFI){wbTrim(g,M,A,B,s,ed);wbTrim(g,M,f0,f1,s,ed,{w:[.4,.6,.8],p:[.2,.34]});avS(g,T0,T1,ed,0,1,0,.06,.003);avWick(g,M,T0,T1,[.6,.9]);const fl=wbHex(0xa9ad7c);
   avInsig(g,cn?'cn':'ru',avWingP(A,B,2.6,-2.9),cn?.3:.46);avInsig(g,cn?'cn':'ru',avFinP(f0,f1,1.75,-7.0,s),cn?.28:.38);
   const no=wbHex(cn?0x9aa0a4:0xa8332a);if(cn){avNum(g,'78274',avSide(F,8.0,4,s),.24,no);avNum(g,'74',avFinP(f0,f1,2.9,-7.45,s),.3,no);}else{avNum(g,'06',avSide(F,8.0,6,s),.42,no);avNum(g,'95',avFinP(f0,f1,.95,-6.3,s),.26,wbHex(0xc4c6c0));}
   F.b(g,7.3,7.9,fl,.006,s>0?-18:193,s>0?-13:198);avS(g,f0,f1,fl,.4,.62,.3,.34,.004);avProbe(g,F,M,8.6,s,.42);F.b(g,9.3,9.36,M.ln,.007,s>0?-60:90,s>0?90:240);
   for(const[z0,z1,a,b]of[[7.4,8.3,14,38],[6.5,7.3,-14,10],[4.6,5.4,-30,-6]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);for(const y of[.5,.75])avBar(g,[s*2.3,y,-3.8-y*.9],[s*2.3,y+.1,-6.3],.008,M.ln);
   // louvres on the root extension, panel lines along the back
   for(let k=0;k<7;k++)avC(g,.3,.02,.035,M.bk,s*1.62,.17,3.0-k*.09,.004);for(const x of[1.0,1.75])avBar(g,[s*x,x<1.2?.34:.21,-.4],[s*x,x<1.2?.26:.17,-5.0],.007,M.ln);avC(g,.05,.12,.3,M.dk,s*2.34,1.0,-7.72,.01);}
  if(hi)avBar(g,[s*.42,-.42,3.2],[s*.4,-.4,-3],.01,M.ln);}
 // search sensor right of the windscreen, gun port in the right root extension, cooling slots, parachute box on the sting
 if(hi){const x=cn?-.26:-.24,b=new THREE.Mesh(new THREE.SphereGeometry(.15,avN(16,6),avN(10,4)),M.gl);b.position.set(x,.59,7.62);g.add(b);if(hi)wbFus([[7.6,.14,.12,.54,x,2],[7.2,.16,.16,.56,x,2],[6.7,.08,.08,.56,x,2]],12).t(g,sk);}
 if(hi)wbFus([[5.0,.05,.05,.2,-.98,2],[4.6,.08,.08,.2,-1.0,2],[3.6,.05,.05,.18,-1.05,2]],10).t(g,sk);if(hi){avBar(g,[-.97,.2,5.25],[-.98,.2,4.9],.035,M.bk,1);avC(g,.02,.26,.8,M.st,-.835,.24,5.7,.004);
  F.l(g,[8.7,7.55,5.9],M.ln);avAnt(g,M,0,-.7,5.2,-.24);avAnt(g,M,0,-.32,1.6,-.24);avAnt(g,M,0,h[2]+.16,.6,.3,sk);avAnt(g,M,0,h[3]+.16,-2.2,.22);avLamp(g,0,.55,-3.4,0x8a2020,.05);
  for(const s of[-1,1])avHatch(g,F,M,-9.8,-8.6,s>0?20:120,s>0?60:160);F.b(g,-9.0,-8.96,M.ln,.005);for(let k=0;k<4;k++)avC(g,.36,.02,.04,M.bk,0,.42,-5.9-k*.1,.004);wbFus([[-8.0,.05,.05,.36,0,2],[-8.5,.12,.1,.36,0,2.4],[-9.4,.14,.1,.32,0,2.4],[-10.0,.05,.05,.26,0,2]],12).t(g,sk);}
 // jammer or data pod under the belly; retracted refuelling probe left of the canopy
 if(hi){F.b(g,6.5,8.2,M.ln,.005,cn?140:38,cn?141:39);F.b(g,6.5,8.2,M.ln,.005,cn?152:26,cn?153:27);}
 F.b(g,-7.9,-7.2,M.tm,.016);if(!cn)wbBelly(g,M.pt,M.lt);
 return{g,mz:[mz(g,-.97,.2,5.3),mz(g,4.6,-.5,0),mz(g,3.35,-.6,0),mz(g,5.7,-.42,0)],canopy:M.can,panel:[1.15,.6,1.0,.85],camo:cn?undefined:[0x46545f,0x7e8f9a],camoScale:.4,dust:0};}
DETAIL.ru.hfgt=(t,lo)=>wbFlanker(t,lo,false);
DETAIL.cn.hfgt=(t,lo)=>wbFlanker(t,lo,true);

// ---------------- MiG-29SMT ----------------
DETAIL.ru.lfgt=(t,lo)=>{const M=avI(t,lo,{pt:0x828d92,lt:0xa3b0b5,ln:0x4b5458,cg:0x34383a,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;const ed=dm('skin',0x626d73),rad=dm('skin',0x8f9698);
 const F=avFus([[8.25,.03,.03,-.3,0,2],[7.8,.17,.17,-.28,0,2],[7.0,.35,.36,-.21,0,2],[6.0,.52,.55,-.1,0,2.1],[4.9,.64,.7,.0,0,2.2],[3.8,.7,.76,.06,0,2.3],[2.4,.72,.68,.12,0,2.4],[.6,.7,.5,.14,0,2.5],[-2,.62,.4,.1,0,2.5],[-4.6,.46,.34,.06,0,2.4],[-6.4,.36,.26,.04,0,2.6],[-7.5,.3,.12,.03,0,3]],22);
 F.t(g,sk,-14,194);F.t(g,M.lt,194,346);F.b(g,6.75,8.24,rad,.006);avBar(g,[0,-.3,8.1],[0,-.3,8.62],.028,M.st,1);if(hi)avBar(g,[0,-.3,8.55],[0,-.3,8.9],.012,M.mt,1);
 avCan(g,M,2.75,5.75,.45,.62,.5,{fr:[5.0],k:.55,F,seats:[4.2],hud:1,helmet:0xc6c6bc,suit:0x3f5360});
 // blended back; the fat spine of this version carries fuel and runs from the canopy to the tail
 wbBlend(g,[[4.7,.62,.12,.02,.4,.02],[4.1,.92,.11,.12,.42,.06],[3.2,1.34,.09,.75,.46,.1],[2.2,1.66,.06,1.0,.52,.14],[1.0,1.84,.04,1.0,.58,.16],[-.6,1.9,.03,.92,.6,.16],[-3,1.9,.02,.72,.56,.15],[-5,1.88,.02,.5,.46,.12],[-6.6,1.8,.02,.3,.34,.08],[-7.1,1.74,.02,.2,.26,.03]],sk,1);
 wbBlend(g,[[4.7,.62,.11,.02,.4,.02],[3.2,1.34,.08,.26,.5,.05],[1.0,1.84,.03,.26,.6,.1],[-5,1.88,.01,.26,.6,.1],[-7.1,1.74,.01,.05,.3,.03]],M.lt,-1);
 for(const s of[-1,1]){
  // wedge intake under the root extension, round engine tunnel
  wbDuct(g,[[2.15,.5,.46,-.58,s*1.0,10],[1.0,.52,.5,-.6,s*1.0,7],[-1,.55,.56,-.52,s*.98,4],[-3,.57,.57,-.34,s*.94,2.6],[-5.2,.56,.56,-.22,s*.9,2.1],[-6.5,.5,.5,-.18,s*.88,2]],M.lt,M.bk,{rake:.85,fade:1.8,deep:1.8,up:sk});avFan(g,M,.38,s*1.0,-.56,.7,20);
  avNoz(g,M,.5,.41,1.35,s*.88,-.18,-6.45,M.bn,{n:14,two:M.st});
  const A=[s*1.75,.03,.85,-4.15,.3],B=[s*5.6,-.12,-2.65,-3.95,.08],f0=[s*1.72,.05,-3.2,-6.7,.24],f1=[s*2.02,2.75,-6.05,-7.45,.09],T0=[s*1.85,-.02,-4.9,-7.4,.17],T1=[s*3.9,-.1,-7.15,-8.35,.06];
  avW(g,M,A,B,sk,{tm:[.6,.73],fl:[.04,.95,.78],cut:[.04,.55,.95],sl:.12});avW(g,M,T0,T1,sk);avW(g,M,f0,f1,sk,{tm:[.66,.86],fl:[.12,.62,.72]});avS(g,f0,f1,rad,.9,1,0,1,.005);if(hi)avS(g,[s*1.68,.05,-1.0,-4.2,.14],[s*1.72,.42,-3.1,-4.2,.1],sk);
  avL(g,(lo?[[-7.4,.04,.05],[-5.2,.16,.2],[-3,.04,.05]]:[[-7.4,.04,.05],[-6.4,.14,.16],[-4.6,.16,.2],[-3,.04,.05]]).map(([z,w,k])=>[[s*(1.76+w),-.02,z],[s*1.76,-.02+k*.6,z],[s*(1.76-w),-.02,z],[s*1.76,-.02-k,z]]),sk);
  // stores: two short-range missiles outside, medium-range, guided bomb inside
  avPy(g,sk,s*4.75,-.12,-.32,-2.3,1.2);wbMis(g,M,'r74',s*4.75,-.42,-2.0);avPy(g,sk,s*3.75,-.12,-.36,-1.7,1.4);wbMis(g,M,'r77',s*3.75,-.49,-1.4);avPy(g,sk,s*2.75,-.1,-.38,-1.0,1.8,.12);wbGbu(g,M,.175,3.0,s*2.75,-.57,-.7,dm('plain',0x8a8f88),{eye:1,f:[[-.4,3.0,.5],[.28,2.0,.24]]});
  if(avFI){wbTrim(g,M,A,B,s,ed);wbTrim(g,M,f0,f1,s,ed,{w:[.45,.65,.85],p:[.2,.34]});avS(g,T0,T1,ed,0,1,0,.06,.003);avWick(g,M,T0,T1,[.6,.9]);const fl=wbHex(0xa9ad7c),no=wbHex(0xa8332a);
   avInsig(g,'ru',avWingP(A,B,1.9,-2.5),.36);avInsig(g,'ru',avFinP(f0,f1,1.35,-6.15,s),.3);avNum(g,'18',avSide(F,5.75,2,s),.36,no);F.b(g,6.55,6.6,M.ln,.007,s>0?-60:90,s>0?90:240);F.b(g,5.0,5.5,fl,.006,s>0?-24:199,s>0?-19:204);
   for(const[z0,z1,a,b]of[[5.8,6.4,14,40],[4.6,5.3,-12,10],[3.4,4.0,-34,-12]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);avProbe(g,F,M,6.4,s,.4);for(let k=0;k<6;k++)avC(g,.24,.018,.03,M.bk,s*1.42,.14,1.7-k*.085,.004);
   for(let k=0;k<5;k++)avC(g,.03,.045,.3,M.bk,s*1.535,-.4-k*.08,.9-k*.05,.004);for(const x of[.9,1.5])avBar(g,[s*x,x<1?.3:.17,-.6],[s*x,x<1?.22:.14,-4.6],.007,M.ln);avC(g,.05,.14,.26,M.dk,s*1.84,1.15,-7.05,.01);avBar(g,[s*.3,-.32,2.6],[s*.3,-.32,-2.4],.009,M.ln);}}
 // search sensor right of the windscreen, cannon in the left root, refuelling probe on the left, airbrake between the engines
 {const b=new THREE.Mesh(new THREE.SphereGeometry(.14,avN(16,6),avN(10,4)),M.gl);b.position.set(-.18,.42,5.85);g.add(b);if(hi)wbFus([[5.82,.12,.1,.38,-.18,2],[5.4,.14,.13,.42,-.18,2],[5.0,.06,.06,.42,-.18,2]],12).t(g,sk);}
 if(hi)wbFus([[4.3,.05,.05,.16,.8,2],[3.9,.09,.09,.17,.86,2],[2.9,.05,.05,.16,1.0,2]],10).t(g,sk);if(hi)wbFus([[5.55,.03,.04,.42,.5,2],[5.2,.09,.1,.42,.56,2],[3.4,.1,.12,.42,.62,2],[2.6,.03,.04,.4,.6,2]],12).t(g,sk);
 if(hi){avBar(g,[.8,.16,4.5],[.8,.16,4.2],.03,M.bk,1);avBar(g,[.49,.43,5.7],[.5,.42,5.4],.035,M.st,1);F.l(g,[5.95,4.55],M.ln);avAnt(g,M,0,-.66,4.2,-.2);avAnt(g,M,0,1.12,.6,.3);avAnt(g,M,0,.86,-2.6,.2);avLamp(g,0,1.18,1.4,0x8a2020,.05);avC(g,.42,.02,.9,M.ln,0,.17,-6.7,.005);for(let k=0;k<3;k++)avC(g,.2,.05,.05,M.bk,0,1.06-k*.04,-.8-k*.25,.004);}
 avPy(g,sk,0,-.35,-.62,-1.2,1.6,.14);avTank(g,M,.33,4.4,0,-.95,-1.2,M.lt);F.b(g,-6.1,-5.6,M.tm,.016,20,160);wbBelly(g,M.pt,M.lt);
 return{g,mz:[mz(g,.8,.16,4.6),mz(g,4.75,-.42,0),mz(g,2.75,-.55,0),mz(g,3.75,-.49,0)],canopy:M.can,panel:[1.0,.8,.86,.85],camo:[0x5f6a70,0x939da0],camoScale:.4,dust:0};};

// ---------------- J-10C ----------------
DETAIL.cn.lfgt=(t,lo)=>{const M=avI(t,lo,{sk:0x747b80,lt:0x858c90,ln:0x474d52,cg:0x3a3c36,fine:1}),g=M.root,hi=M.hi,sk=M.sk,ed=dm('skin',0x5f666b),rad=dm('skin',0x656c71),low=wbHex(0x50565b);
 const F=avFus([[8.3,.02,.02,-.12,0,2],[7.8,.17,.17,-.09,0,2],[7.0,.36,.36,-.02,0,2],[6.0,.52,.53,.06,0,2.05],[4.8,.63,.66,.12,0,2.1],[3.4,.71,.72,.12,0,2.2],[1.6,.8,.78,.06,0,2.5],[-1,.84,.8,.0,0,2.7],[-4,.8,.78,.0,0,2.5],[-6,.7,.72,.0,0,2.2],[-7.3,.6,.62,.0,0,2]],22);
 F.t(g,sk);F.b(g,6.7,8.28,rad,.006);
 // bubble canopy and the spine behind it
 avCan(g,M,2.35,5.95,.47,.72,.52,{fr:[],k:.56,F,seats:[4.35],hud:1,helmet:0xb4b6b0,suit:0x4a5a50});F.b(g,5.9,6.6,low,.007,62,118);wbFus([[3.3,.3,.3,.7,0,2.2],[2.4,.44,.4,.72,0,2.3],[1,.42,.34,.7,0,2.3],[-2,.34,.24,.68,0,2.3],[-5,.2,.18,.66,0,2.3],[-7.4,.12,.14,.6,0,2.2],[-7.9,.05,.07,.58,0,2]],18).t(g,sk);
 // chin intake standing on a bump, without a splitter plate
 wbDuct(g,[[4.0,.66,.36,-1.0,0,4],[3.2,.7,.42,-.98,0,4],[1.4,.78,.56,-.82,0,3.4],[-1,.8,.6,-.6,0,3],[-3.6,.72,.6,-.4,0,2.6],[-5.6,.5,.5,-.3,0,2.4]],sk,M.bk,{rake:.7,fade:1.6,deep:2,k:.92});wbFus([[4.6,.05,.04,-.6,0,2],[3.9,.38,.2,-.66,0,2.2],[3.0,.46,.26,-.7,0,2.2]],16).t(g,sk);avFan(g,M,.34,0,-.96,2.1,18);
 for(const s of[-1,1]){
  const A=[s*.78,-.3,.9,-6.05,.34],B=[s*2.3,-.33,-1.35,-6.05,.22],C=[s*4.86,-.38,-4.35,-6.0,.08],D0=[s*.66,.34,3.3,1.55,.13],D1=[s*2.65,.62,1.05,.4,.05];
  avW(g,M,A,B,sk,{fl:[.12,.98,.85],cut:[.12]});avW(g,M,B,C,sk,{tm:[.5,.68],fl:[.02,.94,.82],cut:[.02,.5,.94],sl:.12});avW(g,M,D0,D1,sk,{tm:[.68,.92]});
  // ventral fins, small dorsal strake blocks beside the nozzle
  avS(g,[s*.55,-.5,-4.9,-7.0,.1],[s*.95,-1.35,-6.0,-7.25,.05],sk);avL(g,[[-7.5,.05,.05],[-6.4,.16,.14],[-4,.14,.2]].map(([z,w,k])=>[[s*(.7+w),-.18,z],[s*.7,-.18+k,z],[s*(.7-w),-.18,z],[s*.7,-.18-k,z]]),sk);
  // missiles outside, guided bomb inside, long-range missiles between
  avPy(g,sk,s*4.1,-.38,-.55,-4.0,1.2);wbMis(g,M,'pl10',s*4.1,-.65,-3.7);avPy(g,sk,s*3.0,-.36,-.58,-3.2,1.5);wbMis(g,M,'pl15',s*3.0,-.71,-2.8);avPy(g,sk,s*1.95,-.36,-.6,-2.2,1.8,.12);wbGbu(g,M,.16,3.0,s*1.95,-.77,-1.9,dm('plain',0x8b9092),{f:[[-.42,3.0,.3],[.02,2.6,.7]]});
  if(avFI){wbTrim(g,M,A,B,s,ed,{w:[],p:[.4,.7]});wbTrim(g,M,B,C,s,ed);avS(g,D0,D1,ed,0,1,0,.07,.003);avInsig(g,'cn',avWingP(B,C,.75,-4.5),.32);avInsig(g,'cn',avSide(F,-2.4,18,s),.3);avNum(g,'74573',avSide(F,6.3,4,s),.22,wbHex(0xb9bcb6));
   F.b(g,5.4,5.9,wbHex(0xa9ad7c),.006,s>0?-24:199,s>0?-19:204);avProbe(g,F,M,7.1,s,.4);for(const[z0,z1,a,b]of[[5.9,6.6,-14,12],[4.7,5.6,-34,-8],[1.4,2.4,10,30],[-1.2,.2,14,34],[-4.6,-3.4,12,34]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);
   for(let k=0;k<5;k++)avC(g,.03,.05,.22,M.bk,s*.835,.2,-.4-k*.28,.004);avC(g,.05,.16,.3,M.dk,s*.6,.5,2.6,.01);avC(g,.1,.12,.9,low,s*.74,-.05,3.2,.03);}
  if(hi)avBar(g,[s*.62,-1.18,2.4],[s*.6,-.98,-2.6],.009,M.ln);}
 const f0=[0,.62,-2.7,-7.5,.26],f1=[0,3.7,-6.55,-8.25,.09];avW(g,M,f0,f1,sk,{tm:[.64,.84],fl:[.1,.62,.74]});avS(g,f0,f1,rad,.9,1,0,1,.005);avS(g,[0,.7,-1.3,-4.2,.12],[0,1.15,-3.2,-4.4,.1],sk);
 if(avFI){for(const s of[-1,1]){avNum(g,'73',avFinP(f0,f1,1.55,-6.75,s),.32,wbHex(0xb9bcb6));avS(g,f0,f1,wbHex(0xa9ad7c),.3,.5,.3,.34,.004);for(const f of[.2,.4])avS(g,f0,f1,M.ln,f,f+.12,.4,.405,.004);}wbTrim(g,M,f0,f1,1,ed,{w:[.4,.6,.8],p:[]});avC(g,.1,.12,.4,M.dk,0,3.3,-8.2,.02);}
 avNoz(g,M,.6,.47,1.25,0,0,-7.25,M.bn,{n:16,two:M.st});
 // refuelling probe on the right, sensor on the left, gun under the left side, targeting pod at the intake
 avBar(g,[-.5,.52,5.0],[-.62,.72,5.5],.035,sk,1);avBar(g,[-.62,.72,5.45],[-.62,.74,6.75],.04,M.st,1);if(hi){avRev(g,[[.055,-.1],[.065,.0],[.03,.12]],M.mt,-.62,.745,6.8,10);const b=new THREE.Mesh(new THREE.SphereGeometry(.13,16,10),M.gl);b.position.set(.2,.56,6.1);g.add(b);avAnt(g,M,0,1.05,.4,.3,sk);avAnt(g,M,0,-1.42,1.2,-.22);avAnt(g,M,0,-1.2,-1.2,-.2);avLamp(g,0,1.02,-.6,0x8a2020,.05);F.l(g,[3.6,.8,-1.6,-4.9],M.ln);avBar(g,[0,.02,8.28],[0,.02,8.4],.012,M.st);}
 avC(g,.24,.2,1.8,sk,.42,-1.36,1.6,.05);for(const a of[-1,1])avBar(g,[.42+a*.05,-1.38,2.4],[.42+a*.05,-1.38,2.95],.026,M.mt,1);
 avPy(g,sk,-.82,-.9,-1.12,2.6,.9);avRev(g,[[.08,-1.1],[.13,-.95],[.14,.6],[.12,.75]],low,-.84,-1.26,2.6,14);{const b=new THREE.Mesh(new THREE.SphereGeometry(.13,avN(14,6),avN(10,4)),M.gl);b.position.set(-.84,-1.26,3.36);g.add(b);}
 F.b(g,-6.6,-6.1,M.tm,.016,20,160);return{g,mz:[mz(g,.42,-1.38,3.0),mz(g,4.1,-.65,0),mz(g,1.95,-.77,0),mz(g,3.0,-.71,0)],canopy:M.can,panel:[.95,.6,.95,.85],dust:0};};

// ---------------- Q-5 and Q-5L ----------------
function wbFantan(t,lo,mod){const M=avI(t,lo,mod?{pt:0x717b80,lt:0x959ea2,ln:0x4c5458,cg:0x30363a,fine:1}:{sk:0x9da3a1,lt:0xaaafac,ln:0x6d7272,cg:0x30363a,fine:1}),g=M.root,hi=M.hi,sk=mod?M.pt:M.sk;M.sk=sk;const ed=mod?dm('skin',0x5f686d):M.st,rad=dm('skin',mod?0x575f64:0x9da3a1),red=wbHex(0xa83228);
 // pointed nose, narrow waist over the wing, two engines side by side
 const F=avFus([[7.42,.02,.02,-.08,0,2],[7.0,.15,.15,-.07,0,2],[6.2,.35,.36,-.04,0,2],[5.2,.55,.58,.0,0,2],[4.0,.68,.74,.04,0,2.1],[2.6,.74,.8,.04,0,2.2],[.8,.84,.78,.02,0,2.3],[-1.4,.86,.74,.0,0,2.5],[-3.8,.92,.68,.0,0,2.7],[-5.8,.9,.58,.0,0,2.8],[-7.0,.84,.5,.0,0,2.9]],24);
 if(mod){F.t(g,sk,-14,194);F.t(g,M.lt,194,346);}else F.t(g,sk);F.b(g,6.55,7.4,rad,.006);avBar(g,[0,-.08,7.35],[0,-.08,7.8],.02,M.st,1);
 avCan(g,M,2.45,5.15,.42,.64,.56,{fr:[4.3],k:.52,F,seats:[3.7],hud:1,helmet:0xc6c6bc,suit:0x4a5a50,head:0x3c4a4c});
 wbFus([[3.0,.3,.36,.7,0,2.3],[2.4,.36,.46,.7,0,2.4],[1,.34,.42,.64,0,2.4],[-1.6,.28,.34,.56,0,2.4],[-4.2,.18,.26,.5,0,2.3],[-6.4,.08,.1,.46,0,2]],18).t(g,sk);
 for(const s of[-1,1]){
  // intakes on the sides behind the cockpit
  wbDuct(g,[[3.05,.27,.5,.0,s*.95,3],[2.2,.32,.56,.0,s*.94,3],[.6,.4,.6,.0,s*.82,2.8],[-1.6,.34,.5,.0,s*.72,2.6],[-3.2,.2,.3,.0,s*.7,2.4]],sk,M.bk,{side:-.5,fade:1.2,deep:1.3,k:.86});avS(g,[s*.73,-.38,3.3,2.4,.04],[s*.73,.44,3.35,2.4,.04],sk);avFan(g,M,.26,s*.94,0,1.85,14);
  // swept wing with its tall fence, low tailplanes, nozzles
  const A=[s*.8,-.06,1.95,-2.25,.32],B=[s*4.85,-.2,-3.85,-5.25,.09],T0=[s*.7,-.02,-5.0,-6.95,.18],T1=[s*2.5,-.02,-7.0,-7.85,.06];
  avW(g,M,A,B,sk,{tm:[.62,.76],fl:[.05,.95,.78],cut:[.05,.5,.95]});avW(g,M,T0,T1,sk,{fl:[.1,.96,.72],cut:[.1]});avS(g,[s*2.75,-.1,-.85,-3.4,.04],[s*2.75,.26,-1.25,-3.3,.03],sk);avNoz(g,M,.41,.36,.55,s*.44,.0,-6.95,M.bn,{n:14});
  // cannon in the wing root
  avBar(g,[s*1.22,-.06,1.2],[s*1.22,-.06,2.15],.055,sk,1);if(hi)avBar(g,[s*1.22,-.06,2.1],[s*1.22,-.06,2.75],.028,M.mt,1);
  // stores on the pylons under the wing and at the sides of the body
  if(mod){avPy(g,sk,s*3.0,-.14,-.36,-1.7,1.4);wbGbu(g,M,.15,2.6,s*3.0,-.52,-1.5,dm('plain',0x8b9092),{eye:1,f:[[-.42,3.0,.3],[.02,2.4,.5]]});avPy(g,sk,s*4.05,-.18,-.34,-3.0,1.1);wbMis(g,M,'pl5',s*4.05,-.44,-2.6);avPy(g,sk,s*.66,-.6,-.84,-.6,1.3);avPod(g,M,.2,2.0,s*.66,-1.04,-.5,M.wh,7);}
  else{avPy(g,sk,s*3.0,-.14,-.36,-1.7,1.2);avPod(g,M,.19,1.9,s*3.0,-.55,-1.4,M.wh,19);avRev(g,[[.19,-.05],[.13,.2],[.03,.3]],M.wh,s*3.0,-.55,-.42,12);avPy(g,sk,s*3.85,-.16,-.36,-2.7,1.3);avTank(g,M,.24,3.6,s*3.85,-.6,-2.5,M.lt);for(const z of[.9,-1.5]){avPy(g,sk,s*.62,-.6,-.84,z,1.0);avBomb(g,M,.17,1.9,s*.62,-1.0,z,M.ol);}}
  if(avFI){wbTrim(g,M,A,B,s,ed);avS(g,T0,T1,ed,0,1,0,.03,.003);avWick(g,M,T0,T1,[.7]);avInsig(g,'cn',avWingP(A,B,1.02,-1.45),mod?.3:.36);if(!mod)avInsig(g,'cn',avWingP(A,B,1.02,-1.45,-1),.36);avInsig(g,'cn',avSide(F,-4.6,12,s),mod?.26:.34);avNum(g,mod?'30268':'11285',avSide(F,5.0,3,s),.3,mod?wbHex(0xc4c8c8):red);
   for(const[z0,z1,a,b]of[[5.5,6.2,8,34],[4.2,4.9,-34,-10],[-3.2,-2.2,14,34],[-5.6,-4.9,-24,-2]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);avProbe(g,F,M,6.0,s,.3);for(let k=0;k<4;k++)F.b(g,-6.5+k*.13,-6.44+k*.13,M.bk,.006,s>0?16:140,s>0?40:164);avC(g,.05,.14,.42,M.dk,s*.98,.42,-3.6,.01);F.b(g,-1.0,-.96,M.ln,.005,s>0?-40:130,s>0?50:220);avC(g,.03,.06,.6,M.bk,s*1.2,.12,1.6,.01);}
  if(hi)avBar(g,[s*.4,-.7,1.6],[s*.4,-.68,-3.0],.009,M.ln);}
 const f0=[0,.5,-3.0,-6.5,.24],f1=[0,2.62,-6.05,-7.35,.09];avW(g,M,f0,f1,sk,{tm:[.62,.82],fl:[.08,.72,.76]});avS(g,f0,f1,mod?rad:M.wh,.92,1,0,1,.005);avS(g,[0,.55,-1.6,-4.6,.12],[0,.98,-3.6,-4.8,.1],sk);avS(g,[0,-.45,-4.4,-6.8,.1],[0,-.86,-5.4,-6.7,.05],sk);
 if(avFI){for(const s of[-1,1]){avNum(g,mod?'68':'85',avFinP(f0,f1,.95,-5.85,s),.3,mod?wbHex(0xc4c8c8):red);for(const f of[.2,.42])avS(g,f0,f1,M.ln,f,f+.12,.4,.405,.004);}wbTrim(g,M,f0,f1,1,ed,{w:[.4,.6,.8],p:[]});avBar(g,[0,2.35,-6.0],[0,2.35,-5.7],.025,M.bk);}
 // targeting pod under the nose of the newer one
 if(mod){avPy(g,sk,0,-.6,-.8,4.3,.9,.12);avRev(g,[[.05,-.75],[.13,-.55],[.14,.5],[.13,.62]],M.dk,0,-.93,4.3,14);const b=new THREE.Mesh(new THREE.SphereGeometry(.13,avN(14,6),avN(10,4)),M.gl);b.position.set(0,-.93,4.95);g.add(b);if(hi){avC(g,.4,.12,.5,sk,0,.93,-.6,.03);avC(g,.12,.12,.4,M.dk,0,-.56,5.6,.03);}}
 if(hi){F.l(g,[5.45,3.4,1.2,-1.9,-4.2,-6.2],M.ln);avAnt(g,M,0,1.12,1.4,.32);avAnt(g,M,0,-.76,2.6,-.2);avAnt(g,M,0,-.7,-3.4,-.18);avLamp(g,0,1.0,-.2,0x8a2020,.05);avC(g,.3,.05,.6,M.ln,0,-.77,.4,.01);}
 F.b(g,-6.1,-5.7,M.tm,.016,20,160);if(mod)wbBelly(g,M.pt,M.lt);const G=[mz(g,1.22,-.06,2.8),mod?mz(g,3.0,-.52,0):mz(g,3.0,-.55,-.2),mz(g,mod?.66:.62,-1.04,mod?.6:0)];if(mod)G.push(mz(g,4.05,-.44,-1));
 return{g,mz:G,canopy:M.can,panel:[.9,1,.85,.95],camo:mod?[0x5a646a,0x8d979a]:undefined,camoScale:mod?.45:undefined,dust:0};}
DETAIL.cn.cas_old=(t,lo)=>wbFantan(t,lo,false);
DETAIL.cn.cas=(t,lo)=>wbFantan(t,lo,true);

// ---------------- JH-7A ----------------
DETAIL.cn.sbomb=(t,lo)=>{const M=avI(t,lo,{sk:0x5d7282,lt:0x9ca7ab,ln:0x36454f,cg:0x34383a,fine:1}),g=M.root,hi=M.hi,sk=M.sk,ed=dm('skin',0x4b5d6a),rad=dm('skin',0x465663);
 const F=avFus([[10.45,.03,.03,-.42,0,2],[9.9,.2,.2,-.38,0,2],[8.8,.45,.46,-.26,0,2],[7.6,.63,.68,-.12,0,2.1],[6.2,.76,.86,.0,0,2.2],[4.6,.84,.96,.04,0,2.3],[2.4,.92,.98,.02,0,2.6],[-1,1.1,.94,.0,0,3.2],[-5,1.22,.88,.0,0,3.4],[-7.8,1.14,.74,.02,0,3],[-9.6,1.02,.6,.04,0,2.8]],24);
 F.t(g,sk,-10,190);F.t(g,M.lt,190,350);F.b(g,8.9,10.43,rad,.006);avBar(g,[0,-.42,10.3],[0,-.42,11.1],.03,M.st,1);
 // two seats one behind the other under a framed canopy
 avCan(g,M,3.0,7.75,.52,.78,.58,{fr:[6.75,5.05,3.75],k:.56,p:2.6,F,seats:[5.95,4.3],hud:1,helmet:0xb4b6b0,suit:0x4a5a50});wbFus([[3.9,.36,.4,.78,0,2.3],[3.0,.48,.5,.76,0,2.5],[1,.5,.42,.74,0,2.7],[-2.4,.42,.32,.7,0,2.6],[-6,.26,.26,.62,0,2.4],[-9.4,.16,.18,.54,0,2.2],[-10.3,.05,.07,.5,0,2]],18).t(g,sk);
 for(const s of[-1,1]){
  // box intakes at the shoulders with a splitter plate
  wbDuct(g,[[4.1,.38,.62,.16,s*1.32,9],[2.6,.44,.68,.14,s*1.3,7],[0,.5,.72,.08,s*1.18,5],[-3,.46,.7,.02,s*1.0,4],[-6,.3,.5,.0,s*.95,3.2]],sk,M.bk,{rake:.22,side:-.45,fade:1.6,deep:1.8,k:.88});avS(g,[s*.93,-.5,5.0,3.2,.05],[s*.93,.86,5.2,3.2,.05],sk);avFan(g,M,.36,s*1.3,.15,2.3,18);
  avNoz(g,M,.55,.45,1.15,s*.56,.02,-9.5,M.bn,{n:16,two:M.st});
  // high wing with a tooth in the front edge, fence, low tailplanes, ventral fins
  const A=[s*1.45,.66,1.9,-3.7,.4],B=[s*4.35,.5,-1.45,-4.55,.24],B2=[s*4.35,.5,-1.15,-4.55,.24],C=[s*6.12,.4,-3.42,-5.1,.1],T0=[s*1.0,-.2,-7.4,-10.2,.22],T1=[s*3.7,-.3,-10.0,-11.2,.07];
  avW(g,M,A,B,sk,{fl:[.05,.98,.76],cut:[.05,.98],sl:.12});avW(g,M,B2,C,sk,{tm:[.3,.62],fl:[.04,.92,.74],cut:[.04,.92],sl:.12});avS(g,[s*4.35,.52,-1.1,-3.3,.05],[s*4.35,.82,-1.6,-3.1,.03],sk);avW(g,M,T0,T1,sk);avS(g,[s*.72,-.6,-6.3,-8.7,.12],[s*1.0,-1.5,-7.6,-8.8,.06],sk);
  // anti-ship missile, guided bomb, short-range missile at the tip, bombs at the sides of the belly
  const wy=wbHex(0xc3c6c2);avPy(g,sk,s*2.85,.54,.12,-1.1,2.4,.14);wbGbu(g,M,.18,5.2,s*2.85,-.08,-.4,wy,{nose:wbHex(0xb0a98c),f:[[-.38,2.9,.5],[.04,3.6,.7]],band:wbHex(0x8a2f24)});avPy(g,sk,s*4.9,.44,.14,-2.7,1.7,.12);wbGbu(g,M,.19,3.2,s*4.9,-.07,-2.3,dm('plain',0x8b9092),{eye:1,f:[[-.42,2.8,.36],[.02,2.4,.7]]});
  if(hi)avC(g,.08,.1,2.4,sk,s*6.16,.4,-4.05);wbMis(g,M,'pl5',s*6.24,.4,-3.7);for(const z of lo?[-.2]:[1.0,-1.3]){avPy(g,sk,s*.7,-.86,-1.06,z,1.1);avBomb(g,M,.16,1.95,s*.7,-1.2,z,M.ol);}
  if(avFI){wbTrim(g,M,A,B,s,ed);wbTrim(g,M,B2,C,s,ed,{w:[.3,.6,.9],p:[.7]});avS(g,T0,T1,ed,0,1,0,.05,.003);avWick(g,M,T0,T1,[.6,.9]);avInsig(g,'cn',avWingP(A,B,1.95,-2.6),.42);avInsig(g,'cn',avSide(F,-6.6,16,s),.36);avNum(g,'83426',avSide(F,8.0,2,s),.32,wbHex(0xc4c8c8));F.b(g,7.0,7.6,wbHex(0xa9ad7c),.006,s>0?-24:199,s>0?-19:204);
   avProbe(g,F,M,8.9,s,.42);for(const[z0,z1,a,b]of[[7.7,8.6,16,40],[6.3,7.3,-36,-10],[4.8,5.8,-36,-10],[-7.4,-6.0,-16,6],[-9.0,-7.8,16,44]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);for(let k=0;k<6;k++)avC(g,.03,.05,.36,M.bk,s*1.745,.32-k*.1,1.9,.004);for(let k=0;k<4;k++)F.b(g,-8.9+k*.16,-8.82+k*.16,M.bk,.006,s>0?20:135,s>0?45:160);}
  if(hi)avBar(g,[s*.5,-.95,3.6],[s*.5,-.88,-6],.01,M.ln);}
 const f0=[0,.75,-4.2,-9.5,.36],f1=[0,4.2,-9.0,-10.75,.12];avW(g,M,f0,f1,sk,{tm:[.62,.8],fl:[.06,.6,.76]});avS(g,f0,f1,rad,.92,1,0,1,.006);avS(g,[0,.9,-1.2,-6.4,.16],[0,1.45,-4.9,-6.6,.14],sk);
 if(avFI){for(const s of[-1,1]){avNum(g,'42',avFinP(f0,f1,1.5,-8.6,s),.5,wbHex(0xc4c8c8));avS(g,f0,f1,wbHex(0xa9ad7c),.38,.56,.3,.33,.004);for(const f of[.18,.36])avS(g,f0,f1,M.ln,f,f+.12,.4,.404,.004);}wbTrim(g,M,f0,f1,1,ed,{w:[.4,.6,.8,.95],p:[]});avC(g,.14,.18,.6,M.dk,0,3.3,-10.5,.03);avC(g,.14,.14,.4,M.dk,0,3.7,-8.4,.03);}
 // twin cannon under the right side, pod with sights, small fittings
 avC(g,.26,.22,1.8,M.lt,-.36,-.98,4.6,.05);for(const a of[-1,1])avBar(g,[-.36+a*.055,-1.0,5.4],[-.36+a*.055,-1.0,6.0],.028,M.mt,1);avPy(g,sk,.42,-.86,-1.06,3.9,.9);avRev(g,[[.06,-1.0],[.14,-.8],[.15,.7],[.13,.85],[0,.98]],M.dk,.42,-1.2,3.9,14);
 if(hi){F.l(g,[7.7,5.2,1.6,-1.8,-4.4,-7.6],M.ln);avAnt(g,M,0,1.18,1.6,.34);avAnt(g,M,0,1.0,-2.0,.26);avAnt(g,M,0,-.94,2.2,-.24);avAnt(g,M,0,-.9,-4.6,-.2);avLamp(g,0,1.18,.2,0x8a2020,.06);for(const s of[-1,1])avBar(g,[s*.2,-.4,10.7],[s*.05,-.42,10.7],.012,M.st);avBar(g,[-.44,.5,6.9],[-.5,.62,8.6],.035,M.st,1);avC(g,.5,.05,.9,M.ln,0,-.97,-.4,.01);}
 F.b(g,-8.9,-8.2,M.tm,.018,20,160);wbBelly(g,sk,M.lt);
 return{g,mz:[mz(g,.7,-1.3,0),mz(g,4.9,-.2,-1.5),mz(g,2.85,-.2,0)],canopy:M.can,panel:[1.15,1,1.15,.9],dust:0};};

// ---------------- Su-25SM3 ----------------
DETAIL.ru.cas=(t,lo)=>{const M=avI(t,lo,{pt:0x867f63,lt:0x86a3b5,ln:0x424536,cg:0x33393c,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;const ed=dm('skin',0x5e604a),red=wbHex(0xa8332a),ol=M.ol;
 // stout armoured body: chisel nose with the laser window, boom to the tail
 const F=avFus([[7.12,.2,.05,-.3,0,3],[6.95,.27,.16,-.26,0,2.8],[6.4,.38,.34,-.16,0,2.5],[5.6,.5,.55,-.04,0,2.4],[4.6,.6,.76,.06,0,2.4],[3.2,.68,.9,.1,0,2.6],[1,.72,.94,.1,0,3],[-1.8,.68,.88,.12,0,3],[-3.8,.5,.68,.24,0,2.6],[-5.6,.33,.46,.4,0,2.3],[-7.0,.22,.28,.48,0,2],[-7.6,.12,.16,.5,0,2]],24);
 F.t(g,sk,-12,192);F.t(g,M.lt,192,348);avL(g,[avQ(6.86,.2,.17,-.17,.02),avQ(7.05,.19,.17,-.25,-.17),avQ(7.14,.18,.16,-.29,-.25)],M.gl);
 // small canopy with thick frames, tall fairing behind the seat
 avCan(g,M,2.75,5.05,.46,.72,.62,{fr:[4.25],k:.5,p:2.4,F,seats:[3.7],hud:1,helmet:0xc6c6bc,suit:0x4d5638,head:0x3a3d34,m:sk});wbFus([[3.35,.28,.4,.82,0,2.4],[2.9,.4,.52,.8,0,2.5],[1.4,.42,.46,.8,0,2.6],[-1.6,.36,.36,.78,0,2.5],[-4.6,.22,.24,.72,0,2.3],[-6.4,.1,.12,.66,0,2]],18).t(g,sk);
 for(const s of[-1,1]){
  // engines along the sides of the body
  wbDuct(g,[[2.75,.42,.5,-.02,s*1.08,2.4],[1.6,.5,.58,-.02,s*1.06,2.4],[-1.2,.52,.58,-.02,s*1.0,2.3],[-3.0,.48,.5,-.08,s*.92,2.1],[-4.1,.41,.41,-.14,s*.88,2]],sk,M.bk,{side:-.4,rake:.12,fade:1.4,deep:1.5,k:.88});avFan(g,M,.36,s*1.07,0,1.2,18);avNoz(g,M,.39,.33,.5,s*.88,-.14,-4.05,M.bn,{n:14});if(hi)avS(g,[s*.68,-.4,3.2,2.0,.05],[s*.68,.5,3.2,2.0,.05],sk);
  // straight wing with a tooth in the front edge, brake pods at the tips
  const A=[s*1.2,.46,1.55,-1.95,.46],B=[s*4.0,.33,.45,-1.98,.34],B2=[s*4.0,.33,.62,-1.98,.34],C=[s*6.9,.19,-.68,-2.0,.2],T0=[s*.2,.5,-5.2,-7.05,.2],T1=[s*2.34,.7,-6.25,-7.4,.08];
  avW(g,M,A,B,sk,{fl:[.06,.97,.72],cut:[.06,.5,.97],sl:.12});avW(g,M,B2,C,sk,{tm:[.4,.68],fl:[.04,.95,.72],cut:[.04,.95],sl:.12});avW(g,M,T0,T1,sk,{tm:[.68,.92],fl:[.12,.95,.68]});
  const tp=wbFus([[.25,.04,.04,.17,s*7.02,2],[-.05,.13,.15,.17,s*7.02,2.4],[-.7,.17,.2,.17,s*7.02,2.8],[-1.8,.17,.19,.17,s*7.02,2.8],[-2.5,.13,.06,.17,s*7.02,2.6]],16);tp.t(g,sk);tp.b(g,-2.3,-1.0,M.ln,.004,s>0?-2:178,s>0?2:182);if(hi){for(const a of[86,266])tp.b(g,-1.1,-1.06,M.ln,.005,a-60,a+60);cyl(g,.09,.09,.03,M.gl,s*7.02,.05,-.35,'y',12);}
  // five pylons: R-60, rockets, Kh-29, rockets, bombs
  const Y=x=>.46-(x-1.2)*.047;for(const x of lo?[4.05,4.95]:[2.3,3.15,4.05,4.95,5.75])avPy(g,sk,s*x,Y(x)-.12,Y(x)-.46,-.15-x*.08,x>5.5?.9:1.5,.11);
  wbMis(g,M,'r60',s*5.75,Y(5.75)-.55,-.3);avPod(g,M,.25,2.5,s*4.95,Y(4.95)-.73,-.4,ol,19);wbGbu(g,M,.19,3.7,s*4.05,Y(4.05)-.67,-.15,wbHex(0xa9ada8),{eye:1,f:[[-.4,2.9,.42],[-.12,2.4,.8],[.37,1.8,.18]],band:M.yl});if(hi)avPod(g,M,.25,2.5,s*3.15,Y(3.15)-.73,-.1,ol,19);if(hi)avBomb(g,M,.19,2.2,s*2.3,Y(2.3)-.66,.1,ol);
  if(avFI){wbTrim(g,M,A,B,s,ed,{w:[],p:[.12,.55]});wbTrim(g,M,B2,C,s,ed,{p:[.15,.45]});avS(g,T0,T1,ed,0,1,0,.05,.003);avWick(g,M,T0,T1,[.6,.9]);avInsig(g,'ru',avWingP(A,B,1.7,-.65),.45);avNum(g,'08',avSide(F,5.55,2,s),.44,red);
   avProbe(g,F,M,6.3,s,.34);for(const[z0,z1,a,b]of[[4.9,5.9,-34,-8],[3.6,4.5,-30,-4],[-4.8,-3.9,-6,22],[-6.2,-5.3,0,36]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);for(let k=0;k<4;k++)avC(g,.3,.02,.05,M.bk,s*1.02,.53,-.9-k*.14,.004);for(let k=0;k<3;k++)avC(g,.03,.09,.3,M.bk,s*1.52,.0-k*.16,-1.0,.005);
   for(const z of[-5.4,-5.9])avC(g,.16,.16,.36,M.dk,s*.27,.86-(z+5.4)*-.05,z,.02);wbFus([[-6.0,.02,.02,.5,s*.36,2],[-6.3,.07,.07,.5,s*.36,2],[-7.1,.07,.07,.5,s*.36,2],[-7.3,.03,.03,.5,s*.36,2]],10).t(g,M.dk);avBar(g,[s*.72,.82,2.6],[s*.72,.4,2.6],.02,M.bk);}}
 // fin with jammer pods, twin cannon under the nose, two probes
 const f0=[0,.8,-3.7,-6.85,.28],f1=[0,2.85,-6.0,-7.25,.12];avW(g,M,f0,f1,sk,{tm:[.62,.82],fl:[.06,.88,.7]});avS(g,[0,.95,-2.2,-5.2,.12],[0,1.3,-4.0,-5.3,.1],sk);
 if(avFI){for(const s of[-1,1]){avInsig(g,'ru',avFinP(f0,f1,.8,-6.0,s),.34);for(const f of[.16,.4])avS(g,f0,f1,M.ln,f,f+.12,.3,.305,.004);}wbTrim(g,M,f0,f1,1,ed,{w:[.4,.6,.8,.95],p:[]});avC(g,.13,.16,.55,M.dk,0,2.72,-7.1,.03);}
 if(hi)avC(g,.24,.2,1.5,M.lt,.26,-.7,4.3,.05);for(const a of[-1,1])avBar(g,[.26+a*.05,-.7,4.9],[.26+a*.05,-.7,5.75],.03,M.mt,1);avBar(g,[-.2,-.02,6.7],[-.2,.04,7.85],.022,M.st,1);avBar(g,[.2,-.02,6.7],[.2,.04,7.45],.02,M.st,1);
 if(hi){avBar(g,[-.29,.03,7.5],[-.11,.03,7.5],.01,M.st);avBar(g,[-.2,-.06,7.6],[-.2,.12,7.6],.01,M.st);F.l(g,[6.3,5.0,3.1,.4,-1.4,-3.2,-5.0],M.ln);avAnt(g,M,0,1.24,1.0,.32);avAnt(g,M,0,1.12,-1.4,.22);avAnt(g,M,0,-.66,5.2,-.2);avAnt(g,M,0,-.84,-2.0,-.2);avLamp(g,0,1.24,.2,0x8a2020,.05);avC(g,.3,.12,.7,M.dk,0,-.72,5.0,.04);avBar(g,[-.52,.7,4.6],[-.62,.4,4.6],.015,M.mt);avLamp(g,0,.5,-7.65,0xc9ccc6,.05);}
 F.b(g,-5.3,-4.8,M.tm,.016,15,165);wbBelly(g,sk,M.lt);
 return{g,mz:[mz(g,.26,-.7,5.8),mz(g,4.05,-.35,0),mz(g,4.95,-.45,.9),mz(g,5.75,-.3,.5)],canopy:M.can,panel:[.9,1,.85,.35],camo:[0x505c42,0x505c42],camoScale:.55,dust:.05};};

// ---------------- Su-17M3 ----------------
DETAIL.ru.cas_old=(t,lo)=>{const M=avI(t,lo,{pt:0x87794f,lt:0x86a0ad,ln:0x44432c,cg:0x33393c,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;const ed=dm('skin',0x67603f),red=wbHex(0xa8332a),cone=dm('skin',0x3d6b4b);
 // tube with the air intake in the nose
 const F=avFus([[7.45,.54,.54,-.08,0,2],[6.7,.65,.67,-.06,0,2],[5.4,.76,.81,-.02,0,2],[3.8,.81,.88,.0,0,2.05],[1,.83,.9,.0,0,2.1],[-3,.82,.9,.0,0,2.1],[-5.6,.76,.82,.0,0,2],[-7.1,.65,.68,.0,0,2],[-7.7,.6,.62,.0,0,2]],24,true);
 F.t(g,sk,-14,194);F.t(g,M.lt,194,346);avRev(g,[[.545,-.2],[.54,-.08],[.5,.0],[.46,-.1],[.44,-.8]],M.st,0,-.08,7.52,28);cyl(g,.44,.44,.03,M.bk,0,-.08,6.8,'z',avN(20,8));avRev(g,[[.33,-.7],[.28,.05],[.09,.62],[.0,.7]],cone,0,-.08,7.4,20);if(hi)avRev(g,[[.095,.6],[.05,.69],[0,.705]],M.gl,0,-.08,7.4,12);
 // probes, canopy, the big spine from the canopy to the fin
 avBar(g,[-.3,.42,6.6],[-.3,.44,9.45],.03,M.st,1);avBar(g,[.3,.42,6.6],[.3,.44,8.5],.024,M.st,1);if(hi){for(const z of[8.6,8.9]){avBar(g,[-.4,.44,z],[-.2,.44,z],.012,M.st);avBar(g,[-.3,.34,z],[-.3,.54,z],.012,M.st);}}
 avCan(g,M,2.75,5.45,.44,.82,.64,{fr:[4.6,3.35],k:.52,p:2.3,F,seats:[3.95],hud:1,helmet:0xc6c6bc,suit:0x46545c,head:0x3c4a4c});wbFus([[3.4,.3,.5,.76,0,2.3],[2.7,.45,.64,.78,0,2.4],[1.2,.48,.62,.8,0,2.5],[-2.4,.44,.52,.8,0,2.5],[-5,.3,.36,.74,0,2.3],[-7.0,.13,.18,.62,0,2]],20).t(g,sk);
 const sw={};for(const s of[-1,1]){const W=waPan(g,sw,s,2.9,-1.9);
  // fixed inner wing with fences, outer panels half swept back, tailplanes
  const A=[s*.74,-.12,2.95,-3.35,.42],B=[s*3.1,-.15,-1.3,-3.6,.3],B2=[s*2.75,-.15,-1.05,-3.35,.27],C=[s*6.55,-.2,-4.75,-5.85,.09],T0=[s*.62,-.08,-5.75,-7.75,.2],T1=[s*2.95,-.08,-8.15,-9.2,.06];
  avW(g,M,A,B,sk,{fl:[.1,.94,.8],cut:[.1]});avS(W,[s*2.2,-.14,-1.2,-3.0,.24],B2,sk);avW(W,M,B2,C,sk,{tm:[.56,.72],fl:[.12,.95,.76],cut:[.12,.5,.95],sl:.14});avW(g,M,T0,T1,sk,{tm:[.7,.92]});avS(g,[s*3.1,-.3,-.75,-3.7,.06],[s*3.1,.24,-1.3,-3.55,.04],sk);avS(g,[s*2.15,-.05,.35,-1.6,.04],[s*2.15,.24,-.1,-1.5,.03],sk);avRev(g,[[.05,-.3],[.05,.5],[0,.75]],sk,s*2.95,-.08,-8.15,8);
  // cannon in the wing root
  avBar(g,[s*1.22,-.1,1.3],[s*1.22,-.1,2.7],.075,sk,1);avBar(g,[s*1.22,-.1,2.6],[s*1.22,-.1,3.4],.034,M.mt,1);if(hi){cyl(g,.05,.05,.16,M.mt,s*1.22,-.1,3.4,'z',10);avC(g,.02,.32,1.0,M.st,s*.81,.0,3.4,.004);}
  // rocket pods under the fences, bombs in tandem under the body, tank
  avPy(g,sk,s*3.1,-.26,-.48,-1.7,1.6,.12);avPod(g,M,.24,1.95,s*3.1,-.72,-1.4,wbHex(0x9aa19f),19);avRev(g,[[.24,-.02],[.2,.12],[.16,.13]],wbHex(0x9aa19f),s*3.1,-.72,-.42,16);for(const z of[1.5,-.9]){avPy(g,sk,s*.55,-.66,-.98,z,1.3,.12);avBomb(g,M,.17,2.1,s*.55,-1.15,z,M.ol);}
  if(avFI){wbTrim(g,M,A,B,s,ed,{w:[],p:[.2,.5]});wbTrim(W,M,B2,C,s,ed,{p:[.25,.4]});avS(g,T0,T1,ed,0,1,0,.04,.003);avWick(g,M,T0,T1,[.6,.85]);avInsig(g,'ru',avWingP(A,B,1.25,-1.6),.42);avInsig(W,'ru',avWingP(B2,C,1.4,-3.4,-1),.36);avNum(g,'31',avSide(F,5.75,8,s),.5,red);
   for(const[z0,z1,a,b]of[[6.0,6.7,-34,-8],[4.4,5.2,-30,-6],[2.0,3.0,14,34],[-3.6,-2.6,12,36],[-5.8,-4.9,-26,-4]])avHatch(g,F,M,z0,z1,s>0?a:180-b,s>0?b:180-a);avProbe(g,F,M,6.4,s,.3);for(let k=0;k<5;k++)F.b(g,-6.7+k*.15,-6.62+k*.15,M.bk,.006,s>0?14:138,s>0?42:166);avC(g,.12,.16,.6,sk,s*.86,.42,-4.6,.03);avC(g,.1,.12,.02,M.bk,s*.86,.42,-4.29,.003);for(const z of[6.95,6.65])F.b(g,z-.12,z,M.bk,.008,s>0?6:146,s>0?34:174);
   avC(g,.12,.1,.9,M.dk,s*.3,1.19,-1.6,.02);}
  if(hi)avBar(g,[s*.35,-.84,4.0],[s*.35,-.86,-3.6],.009,M.ln);}
 const f0=[0,.75,-3.7,-7.5,.3],f1=[0,3.02,-6.65,-8.1,.1];avW(g,M,f0,f1,sk,{tm:[.62,.84],fl:[.1,.62,.76]});avS(g,f0,f1,cone,.93,1,0,1,.005);avS(g,[0,1.05,-2.0,-5.2,.14],[0,1.45,-4.3,-5.4,.12],sk);avS(g,[0,-.7,-4.2,-6.9,.12],[0,-1.25,-5.4,-6.8,.06],M.lt);avNoz(g,M,.58,.48,.75,0,0,-7.62,M.bn,{n:18});
 if(avFI){for(const s of[-1,1]){avInsig(g,'ru',avFinP(f0,f1,.95,-6.7,s),.36);for(const f of[.2,.42])avS(g,f0,f1,M.ln,f,f+.12,.35,.355,.004);}wbTrim(g,M,f0,f1,1,ed,{w:[.4,.6,.8],p:[]});avC(g,.1,.12,.4,M.dk,0,2.6,-8.0,.02);avRev(g,[[.1,-.35],[.13,.3],[.1,.32]],sk,0,.98,-3.6,12);cyl(g,.095,.095,.02,M.bk,0,.98,-3.27,'z',12);}
 if(hi){F.l(g,[6.0,5.2,2.2,-.6,-2.2,-4.4,-6.8],M.ln);avAnt(g,M,0,1.4,.9,.32);avAnt(g,M,0,1.3,-2.0,.22);avAnt(g,M,0,-.84,4.6,-.22);avAnt(g,M,0,-.88,-2.4,-.2);avLamp(g,0,1.42,-.2,0x8a2020,.05);avC(g,.16,.12,.5,M.dk,0,-.78,5.9,.03);avC(g,.07,.09,.7,M.dk,0,1.45,2.6,.02);}
 F.b(g,-6.2,-5.75,M.tm,.016,15,165);wbBelly(g,sk,M.lt);
 return{g,...sw,sweep:[-.27,.31],mz:[mz(g,1.22,-.1,3.45),mz(g,3.1,-.72,-.2),mz(g,.55,-1.15,.5)],canopy:M.can,panel:[.95,1,.95,.95],camo:[0x4c5c3c,0x5b4b34],camoScale:.5,dust:.05};};

// ---------------- wheels ---------------- like GEARS in detail_fleet.js
const WBGEAR={cn:{cas:[1.9,[4.0,-.5,.27,1],[2.15,-1.9,-.15,.42,1]],cas_old:[1.9,[4.0,-.5,.27,1],[2.15,-1.9,-.15,.42,1]],sbomb:[2.35,[6.0,-.7,.34,2],[1.6,-2.4,-.5,.5,1]],lfgt:[2.0,[2.1,-1.35,.3,2],[1.15,-2.2,-.7,.4,1]],hfgt:[2.4,[4.7,-.6,.34,2],[2.1,-1.4,-.3,.52,1]]},ru:{cas:[1.95,[4.2,-.6,.33,1],[1.25,-1.1,-.4,.42,1]],cas_old:[2.1,[4.6,-.7,.33,1],[1.92,-1.35,-.2,.44,1]],lfgt:[1.95,[3.6,-.6,.28,2],[1.55,-1.0,-.2,.44,1]],hfgt:[2.4,[4.7,-.6,.34,2],[2.1,-1.4,-.3,.52,1]]}};
if(typeof avGear!=='undefined')for(const f in WBGEAR)for(const ty in WBGEAR[f]){const F=DETAIL[f][ty],S=WBGEAR[f][ty];DETAIL[f][ty]=(t,lo)=>{const o=F(t,lo);o.gear=avGear(o.g,t,lo,S);o.gy=S[0];return o;};}
