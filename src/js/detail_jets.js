'use strict';
// Detailed models: F-35A (type jet of the USA) and F/A-18E (f18, data in birds.js). Used by the Godot version only. Helpers: detail_air.js (av...), detail_wings_a.js (wa...), detail_fleet.js (avGear), detail_birds.js (bi...). Real metres. Every name here starts with hj.

// ---------------- F-35A Lightning II ---------------- 15.7 m long, 10.7 m wide, 4.4 m high; all weapons inside. Outlines from a three-view drawing
// points spread evenly along a line with corners
function hjRow(P,k){const L=P.slice(1).map((q,i)=>Math.hypot(...q.map((v,j)=>v-P[i][j]))),S=L.reduce((a,b)=>a+b,0);return Array.from({length:k+1},(_,i)=>{let d=S*i/k,j=0;while(j<L.length-1&&d>L[j])d-=L[j++];return avLerp(P[j],P[j+1],Math.min(1,d/L[j]));});}
// Skin through cross-sections. R: rows from the back to the front, each [z, P0..P9]: P0 top centre, P4 the sharp edge along the side, P5 to P8 side, lower corner and belly, P9 bottom centre, as [x,y] or [x,y,z] when the
// row is no flat cut (the lip of an intake). Every part is smooth, only the edge stays sharp. Angles as in biHull: 0 left edge, 90 top, 180 right edge, 270 belly
const HJ_E=4,HJ_N=9;
function hjSkin(R){const n=R.length,Z=R.map(r=>r[0]),C=j=>R.map(r=>{const p=r[j+1];return[r[0],p[0],p[1],p.length>2?p[2]:r[0]];}),cols=Array.from({length:HJ_N+1},(_,j)=>C(j));
 const sec=z=>cols.map(c=>biAt(c,z).slice(1)),
 on=(S,c)=>{c=Math.min(HJ_N,Math.max(0,c));const lo=c<=HJ_E?0:HJ_E,hi=c<=HJ_E?HJ_E:HJ_N,i=Math.min(hi-1,Math.floor(c)),u=c-i,a=S[i],b=S[i+1],m=q=>[-q[0],q[1],q[2]],pv=i>lo?S[i-1]:lo?null:m(S[1]),nx=i+2<=hi?S[i+2]:hi===HJ_N?m(S[HJ_N-1]):null,
  D=(p,q)=>Math.max(1e-6,Math.hypot(q[0]-p[0],q[1]-p[1])),h=D(a,b),T=(p,q,r)=>{const e=D(p,q),f=D(q,r);return[0,1].map(k=>((q[k]-p[k])/e*f+(r[k]-q[k])/f*e)/(e+f)*h);},dv=[b[0]-a[0],b[1]-a[1]],ta=pv?T(pv,a,b):null,tb=nx?T(a,b,nx):null,A=ta||(tb?dv.map((v,k)=>1.5*v-.5*tb[k]):dv),B=tb||(ta?dv.map((v,k)=>1.5*v-.5*ta[k]):dv),u2=u*u,u3=u2*u;
  return[0,1].map(k=>a[k]*(2*u3-3*u2+1)+A[k]*(u3-2*u2+u)+b[k]*(3*u2-2*u3)+B[k]*(u3-u2)).concat(a[2]+(b[2]-a[2])*u);},
 col=a=>{a=((a%360)+360)%360;const s=a>90&&a<270?-1:1,d=a<=90?HJ_E*(1-a/90)*1:0;return a<=180?[HJ_E-HJ_E*(a>90?180-a:a)/90,s]:[HJ_E+(HJ_N-HJ_E)*(a>270?360-a:a-180)/90,s];},
 P=(z,c,s,e=0)=>{const S=sec(z),p=on(S,c);if(!e)return[s*p[0],p[1],p[2]];const u=on(S,c-.06),v=on(S,c+.06),t=[v[0]-u[0],v[1]-u[1]],l=Math.hypot(...t)||1;return[s*(p[0]-t[1]/l*e),p[1]+t[0]/l*e,p[2]];},
 zs=(z0,z1,k)=>{const O=[z0];for(let i=0;i<n-1;i++)for(let q=0;q<k;q++){const z=Z[i]+(Z[i+1]-Z[i])*q/k;if(z>z0+.01&&z<z1-.01)O.push(z);}O.push(z1);return O;},
 net=(p,L,c0,c1,k,s,m,e)=>{const v=[],ix=[],w=k+1;for(const z of L){const S=e?null:sec(z);for(let j=0;j<=k;j++){const c=c0+(c1-c0)*j/k;if(e)v.push(...P(z,c,s,e));else{const q=on(S,c);v.push(s*q[0],q[1],q[2]);}}}
  for(let i=0;i<L.length-1;i++)for(let j=0;j<k;j++){const a=i*w+j,b=a+1,c=a+w,d=b+w;s>0?ix.push(a,c,d,a,d,b):ix.push(a,d,c,a,b,d);}
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);g.computeVertexNormals();
  // both halves meet at the centre line: there the normal points straight up or down
  const N=g.attributes.normal;for(let i=0;i<L.length;i++)for(const[j,c]of[[0,c0],[k,c1]])if(c<=.001||c>=HJ_N-.001){const q=i*w+j,y=N.getY(q),x=N.getZ(q),l=Math.hypot(x,y)||1;N.setXYZ(q,0,y/l,x/l);}
  const M=new THREE.Mesh(g,m);p.add(M);return M;};
 return{L:R.map(r=>[r[0]]),pt:(z,a,e=0)=>{const[c,s]=col(a);return P(z,c,s,e);},P,on:(z,c)=>on(sec(z),c),at:z=>{const S=sec(z);return[z,S[HJ_E][0],(S[0][1]-S[HJ_N][1])/2,(S[0][1]+S[HJ_N][1])/2,0,2];},
  t:(p,mt,mb)=>{const q=zs(Z[0],Z[n-1],avLO?1:5),a=avLO?4:14,b=avLO?5:18;for(const s of[-1,1]){net(p,q,0,HJ_E,a,s,mt,0);net(p,q,HJ_E,HJ_N,b,s,mb||mt,0);}},
  b:(p,z0,z1,m,e=.012,a0=0,a1=360)=>{if(avLO&&e<.012&&avTHIN)return null;const q=zs(z0,z1,avLO?1:5),E=avLO?e+.02:e;let r=null;for(const A of[0,90,180,270]){const u=Math.max(a0,A),v=Math.min(a1,A+90);if(v-u<.01)continue;const[c0,s]=col(u+.001),[c1]=col(v-.001),k=Math.max(1,Math.round((avLO?5:16)*(v-u)/90));r=net(p,q,Math.min(c0,c1),Math.max(c0,c1),k,s,m,E);}return r;},
  l:(p,Q,m,a0=0,a1=360)=>{if(!avLO)for(const z of Q)for(const A of[0,90,180,270]){const u=Math.max(a0,A),v=Math.min(a1,A+90);if(v-u<.01)continue;const[c0,s]=col(u+.001),[c1]=col(v-.001);net(p,[z,z+.016],Math.min(c0,c1),Math.max(c0,c1),16,s,m,.004);}}};}
DETAIL.us.jet=(t,lo)=>{const M=avI(t,lo,{pt:0x5b5a57,lt:0x676663,ln:0x474845,gl:0x2c261c,cg:0x3a3020,fine:1}),g=M.root,hi=M.hi,sk=M.pt;M.sk=sk;const ed=dm('skin',0x6e6d69),dg=dm('skin',0x8f908b),rd=dm('skin',0x666460),nd=dm('metal',0x3a3b3e),duct=dm('plain',0x4a4c4b),fl=dm('plain',0x8e9172);
 // nose and cockpit: an edge runs back along each side and widens towards the intakes
 const N=hjSkin([
  [2.1,[0,1.19],[.42,1.09],[.74,.8],[.9,.48],[.98,.14],[.8,-.2],[.6,-.55],[.5,-.62],[.3,-.66],[0,-.67]],
  [2.9,[0,1.23],[.41,1.12],[.73,.82],[.92,.5],[1.03,.15],[.85,-.2],[.62,-.54],[.5,-.62],[.28,-.66],[0,-.68]],
  [3.7,[0,1.06],[.37,.96],[.63,.72],[.78,.44],[.9,.11],[.76,-.2],[.55,-.49],[.44,-.56],[.24,-.61],[0,-.63]],
  [4.9,[0,.84],[.28,.77],[.49,.57],[.6,.33],[.69,.05],[.62,-.21],[.46,-.43],[.37,-.49],[.2,-.54],[0,-.56]],
  [6.0,[0,.57],[.2,.52],[.37,.37],[.48,.19],[.56,0],[.5,-.19],[.36,-.35],[.28,-.41],[.15,-.45],[0,-.47]],
  [7.0,[0,.28],[.16,.25],[.285,.17],[.375,.06],[.435,-.05],[.385,-.17],[.28,-.27],[.21,-.31],[.11,-.35],[0,-.36]],
  [7.55,[0,.1],[.08,.09],[.145,.045],[.185,-.01],[.21,-.07],[.185,-.13],[.135,-.19],[.1,-.215],[.05,-.23],[0,-.235]],
  [7.85,[0,-.06],[.002,-.061],[.004,-.064],[.005,-.067],[.006,-.07],[.005,-.073],[.004,-.076],[.003,-.078],[.002,-.079],[0,-.08]]]);
 // body: begins at the lip of the intakes. Shoulders slope down from the spine to the wing, flat sides lean in to the belly, the tail is round for the engine
 const B=hjSkin([
  [-5.5,[0,.73],[.35,.635],[.59,.4],[.68,.17],[.7,.03],[.67,-.17],[.55,-.41],[.45,-.51],[.24,-.63],[0,-.67]],
  [-4.4,[0,.87],[.44,.76],[.73,.5],[.97,.33],[1.3,.2],[1.08,-.16],[.86,-.56],[.72,-.69],[.4,-.81],[0,-.85]],
  [-3.4,[0,.93],[.47,.83],[.82,.59],[1.22,.38],[1.6,.22],[1.42,-.18],[1.13,-.71],[.96,-.86],[.5,-.98],[0,-1.01]],
  [-2.2,[0,.99],[.49,.9],[.91,.66],[1.36,.42],[1.74,.22],[1.62,-.2],[1.38,-.72],[1.2,-.86],[.65,-.94],[0,-.96]],
  [-.5,[0,1.09],[.49,.99],[.94,.73],[1.4,.45],[1.77,.22],[1.66,-.21],[1.46,-.7],[1.28,-.82],[.68,-.88],[0,-.89]],
  [1.0,[0,1.17],[.45,1.07],[.9,.76],[1.38,.45],[1.75,.22],[1.61,-.2],[1.43,-.67],[1.29,-.78],[.65,-.835],[0,-.84]],
  [2.0,[0,1.215],[.42,1.115],[.86,.77],[1.36,.43],[1.73,.21],[1.56,-.2],[1.39,-.62],[1.27,-.72],[.63,-.775],[0,-.78]],
  [2.9,[0,1.235,2.8],[.42,1.12,2.8],[.9,.6,2.8],[1.48,.3,3.55],[1.7,.2,3.1],[1.52,-.2,2.83],[1.37,-.55,2.58],[1.29,-.63,2.54],[.63,-.67,2.72],[0,-.69,2.8]]]);
 const F={L:N.L,at:z=>(z>2.75?N:B).at(z),pt:(z,a,e)=>(z>2.75?N:B).pt(z,a,e),b:(p,z0,...a)=>(z0>2.7?N:B).b(p,z0,...a),l:(p,Q,...a)=>{for(const z of Q)(z>2.75?N:B).l(p,[z],...a);}};N.t(g,sk);B.t(g,sk);
 avTri(g,Array.from({length:18},(_,i)=>[B.pt(-5.5,i*20),B.pt(-5.5,i*20+20),[0,.03,-5.5]]),nd,()=>[0,0,-1]);
 // the glass runs straight into the spine; one bow inside it
 {const C=avFus([[6.0,.02,.01,.56,0,2],[5.78,.2,.2,.54,0,2],[5.5,.36,.43,.53,0,2.05],[5.1,.5,.64,.57,0,2.15],[4.5,.58,.73,.63,0,2.15],[3.95,.54,.62,.71,0,2.15],[3.5,.37,.44,.85,0,2],[3.2,.17,.24,1.01,0,2],[3.02,.02,.02,1.21,0,2]],22);avPit(g,M,C,N,{seats:[4.5],hud:1,helmet:0x2c2f31,suit:0x4c5340});C.b(g,4.97,5.06,hi?M.dk:sk,hi?-.02:.012,0,180);}
 for(const s of[-1,1]){const X=q=>[s*q[0],q[1],q[2]];
  // mouth: lip of the body skin, closed along the nose; inside stands the bump that turns the slow air away
  {const k=avLO?1:4,R0=[];for(let c=2*k;c<=8*k;c++)R0.push(B.on(2.9,c/k));const n=R0.length,c=[1.18,-.16,2.9],inn=(q,f,dz)=>[c[0]+(q[0]-c[0])*f,c[1]+(q[1]-c[1])*f,q[2]-dz],ax=q=>[s*c[0]-q[0],c[1]-q[1],0],
   ring=(A,D,m,o)=>{const L=[];for(let i=0;i<n;i++){const j=(i+1)%n,a=X(A[i]),b=X(A[j]),d=X(D[j]),e=X(D[i]);L.push([a,b,d],[a,d,e]);}avTri(g,L,m,o);},R1=R0.map(q=>inn(q,.95,.01)),R2=R0.map(q=>inn(q,.93,.5)),R3=R0.map(q=>[...inn(q,.84,0).slice(0,2),1.5]);
   ring(R0,R1,ed,()=>[0,0,1]);ring(R1,R2,duct,ax);ring(R2,R3,M.bk,ax);avTri(g,R3.map((q,i)=>[X(q),X(R3[(i+1)%n]),X([c[0],c[1],1.5])]),M.bk,()=>[0,0,1]);}
  waC(()=>avFus([[4.35,.02,.04,-.08,s*.74,2],[3.9,.1,.24,-.1,s*.74,2],[3.3,.24,.4,-.12,s*.76,2],[2.7,.3,.44,-.14,s*.76,2],[2.1,.1,.3,-.16,s*.76,2]],20).t(g,sk));
  // blister over the front spar of the wing, doors of the bays
  waC(()=>{
   avFus([[.5,.05,.02,.4,s*1.36,2],[-.3,.2,.12,.37,s*1.33,2],[-1.3,.2,.12,.36,s*1.3,2],[-2.4,.05,.02,.35,s*1.28,2]],18).t(g,sk);avFus([[2.5,.1,.04,-.72,s*.72,2.4],[1.9,.4,.13,-.76,s*.76,2.8],[-.6,.44,.15,-.83,s*.78,2.8],[-2.2,.4,.13,-.84,s*.74,2.8],[-3.0,.1,.04,-.86,s*.68,2.4]],20).t(g,sk);});
  const A0=[s*1.3,.21,1.3,-4.62,.44],A1=[s*1.72,.21,.69,-4.62,.42],A=[s*2.26,.2,-.13,-4.51,.36],T=[s*5.3,.2,-2.1,-3.77,.1],C=[s*5.37,.2,-2.2,-3.74,.05];avS(g,A0,A1,sk);avS(g,A1,A,sk);avS(g,[s*1.5,-.05,.6,-4.75,.84],[s*2.34,.05,-.75,-4.55,.42],sk);avW(g,M,A,T,sk,{tm:[.84,.92],fl:[.02,.88,.76],cut:[.02,.88],sl:.14});avS(g,T,C,sk);
  const r0=[s*1.33,.1,-3.3,-6.1,.5],f0=[s*1.49,.5,-4.1,-6.22,.24],f1=[s*2.26,2.6,-5.75,-7.1,.07];avS(g,r0,f0,sk);avW(g,M,f0,f1,sk,{tm:[.72,.88],fl:[.06,.97,.66]});
  // booms beside the nozzle carry fins and tailplanes
  avFus([[-2.7,.06,.04,.2,s*1.34,2.4],[-3.4,.36,.2,.12,s*1.3,2.8],[-4.5,.47,.3,.05,s*1.22,3],[-5.5,.42,.26,.07,s*1.16,3],[-6.5,.27,.15,.14,s*1.12,2.8],[-7.3,.05,.04,.2,s*1.08,2.2]],20).t(g,sk);
  const H0=[s*1.0,.2,-5.7,-7.84,.2],H1=[s*2.2,.2,-5.31,-7.57,.16],H2=[s*3.66,.2,-6.41,-7.23,.05];avS(g,H0,H1,sk);avS(g,H1,H2,sk);
  if(hi){avLamp(g,s*5.36,.2,-2.7,s>0?0x8a2020:0x1f7a3a);}
  if(avFI){const U=a=>s>0?a:180-a,bk=(z0,z1,a,b,m,e=.005)=>F.b(g,z0,z1,m||M.bk,e,Math.min(U(a),U(b)),Math.max(U(a),U(b))),by=(z0,z1,a,b,m,e=.005)=>F.b(g,z0,z1,m,e,s>0?360-b:180+a,s>0?360-a:180+b);
   // lighter bands along the edges and around the panels, as on the real skin
   for(const[a,b,w]of[[A1,A,.045],[A,T,.055],[f0,f1,.06],[H1,H2,.08]])avS(g,a,b,ed,0,1,0,w,.003);avS(g,A,T,ed,.02,.88,.965,1,.003);avS(g,f0,f1,ed,0,1,.95,1,.003);avS(g,H1,H2,ed,0,1,.94,1,.003);avS(g,A,T,ed,.935,.95,.06,.95,.003);
   for(const z of[1.7,.75,-.5,-1.15,-1.9,-2.5,-3.1])bk(z,z+.08,41,60,ed,.012);for(const[z0,z1]of[[.75,1.78],[-1.07,-.5],[-2.42,-1.9]])bk(z0,z1,38.5,41.5,ed,.012);for(const[z0,z1]of[[-.5,.83],[-1.9,-1.07],[-3.1,-2.42]])bk(z0,z1,58.5,61,ed,.012);
   bk(2.72,2.86,24,44,M.ln);bk(.95,1.5,24,33,M.bk);bk(.3,.72,24,33,M.bk);
   by(.9,1.35,6,22,ed);by(.94,1.31,8,20,sk,.007);by(-1.2,-1.16,2,40,M.ln);by(1.6,1.63,2,40,M.ln);
   avInsig(g,'us',avWingP(A,T,1.75,-2.35),.27,0x454643);avInsig(g,'us',avSide(N,4.55,-16,s),.15,0x454643);avNum(g,'HL',avFinP(f0,f1,1.3,-6.05,s),.44,dg);avNum(g,'5197',avFinP(f0,f1,.85,-5.95,s),.19,dg);avNum(g,'5197',avSide(N,6.35,-14,s),.12,dg);
   N.b(g,5.1,5.75,fl,.006,s>0?351:183,s>0?357:189);avS(g,f0,f1,fl,.38,.66,.3,.34,.004);avS(g,A,T,fl,.3,.5,.28,.295,.004);avWick(g,M,A,T,[.5,.8,.97]);avWick(g,M,f0,f1,[.5,.9]);avWick(g,M,H1,H2,[.5,.9]);avProbe(g,N,M,6.75,s,.22);
   N.b(g,6.02,6.14,M.gl,.006,s>0?12:156,s>0?24:168);N.b(g,7.02,7.05,ed,.004,s>0?0:90,s>0?90:180);N.b(g,7.02,7.05,ed,.004,s>0?270:180,s>0?360:270);N.b(g,7.05,7.84,rd,.003,s>0?0:90,s>0?90:180);N.b(g,7.05,7.84,rd,.003,s>0?270:180,s>0?360:270);}}
 // gun in the left shoulder, sensor under the nose, nozzle with saw teeth
 waC(()=>avFus([[2.6,.05,.03,.55,1.1,2],[1.9,.26,.16,.52,1.1,2],[.6,.27,.16,.52,1.1,2],[-.8,.05,.03,.5,1.08,2]],20).t(g,sk));
 avL(g,[avQ(5.62,.05,.16,-.57,-.42),avQ(5.95,.12,.21,-.605,-.4),avQ(6.25,.08,.16,-.555,-.38),avQ(6.5,.02,.07,-.45,-.34)],hi?M.gl:M.bk);if(hi)for(const s of[-1,1])avBar(g,[s*.13,-.605,5.95],[s*.09,-.555,6.25],.01,ed);
 avNoz(g,M,.64,.44,.76,0,.03,-5.44,dm('metal',0x4b4d52),{saw:1,n:15});
 if(hi){for(let k=0;k<15;k++){const a=k*.41888;avBar(g,[Math.cos(a)*.66,Math.sin(a)*.66+.03,-5.46],[Math.cos(a+.2)*.655,Math.sin(a+.2)*.655+.03,-5.62],.02,M.mt);}
  // refuelling door behind the cockpit
  B.b(g,.62,1.72,ed,.005,79,101);B.b(g,.68,1.66,sk,.007,81,99);B.b(g,1.72,2.3,ed,.005,86,94);avAnt(g,M,0,-.95,-.9,-.14,M.ln);avLamp(g,0,.97,-2.6,0x8a2020,.035);}
 B.b(g,-4.6,-4.25,M.tm,lo?.12:.014,62,118);const gear=avGear(g,t,lo,[1.9,[4.6,-.55,.28,1],[1.55,-1.0,-.5,.42,1]],sk);
 return{g,gear,gy:1.9,mz:[mz(g,1.12,.58,2.6),mz(g,2.5,-.3,0),mz(g,0,-.95,0)],canopy:M.can,panel:[.96,0,1.25,.2],camo:[0x565552,0x605f5c],camoScale:.2,dust:0};};

// ---------------- F/A-18E Super Hornet ---------------- 18.3 m long, 13.6 m wide, 4.9 m high. Outlines from a three-view drawing
DETAIL.us.f18=(t,lo)=>{const M=avI(t,lo,{pt:0x6e777e,lt:0x868f95,ln:0x4c545a,gl:0x1f262a,cg:0x28302f,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const dg=dm('skin',0x454c52),ed=dm('skin',0x626b71);
 const F=avFus([[9.2,.02,.02,-.58,0,2],[8.75,.2,.22,-.54,0,2],[8.1,.35,.42,-.41,0,2],[7.4,.45,.58,-.31,0,2],[6.4,.5,.7,-.2,0,2.1],[5.2,.54,.76,-.16,0,2.2],[4,.6,.78,-.17,0,2.4],[2.6,.7,.8,-.2,0,2.7],[1.2,.78,.78,-.26,0,3]],34);F.t(g,sk,-8,188);F.t(g,lt,188,352);F.b(g,7.9,9.18,dm('skin',0x7f888e),.004);
 avCan(g,M,2.35,5.95,.5,.74,.44,{k:.46,F,fr:[5.05],seats:[4.35],hud:1,helmet:0x3a3d40,suit:0x4c5340});
 // body between the engines, back that falls from behind the canopy to the tail
 waC(()=>{avFus([[1.9,.7,.6,-.35,0,3.4],[.4,1.05,.72,-.5,0,4.5],[-1.5,1.15,.95,-.62,0,5],[-3,1.1,.85,-.5,0,4.5],[-5,.8,.55,-.28,0,3.6],[-6.9,.34,.3,-.06,0,3],[-7.7,.08,.12,-.02,0,2.4]],32).t(g,sk);avFus([[3.85,.05,.04,.42,0,2],[3.6,.24,.14,.45,0,2],[3.3,.32,.27,.54,0,2.1],[3.0,.36,.37,.62,0,2.2],[2.2,.46,.44,.52,0,2.4],[.6,.56,.46,.4,0,2.6],[-1.4,.52,.42,.32,0,2.6],[-3.8,.4,.3,.14,0,2.5],[-6.2,.2,.16,.12,0,2.3],[-7.2,.05,.05,.1,0,2]],26).t(g,sk);});
 for(const s of[-1,1]){
  // slanted box of the intake, duct into the round engine, nozzles side by side
  waC(()=>waDuct(g,M,[[.45,.44,.7,-.84,s*1.15,8],[-1.4,.5,.74,-.86,s*1.13,7],[-3,.56,.68,-.72,s*1.0,5],[-4.8,.58,.58,-.42,s*.74,3.2],[-6.4,.52,.5,-.12,s*.54,2.3],[-7.3,.48,.48,-.04,s*.51,2]],sk,{sl:.85,sx:-s*.25,deep:1.2,k:.92,run:2.0}));avNoz(g,M,.47,.34,.92,s*.5,-.04,-7.25,M.st,{n:12,two:M.bn});
  // the sharp leading edge root extension from beside the canopy to the wing
  const E=[[s*.42,.1,5.45,-3.6,.34],[s*.62,.1,5.0,-3.9,.3],[s*1.0,.1,3.98,-4.1,.26],[s*1.35,.1,3.0,-4.3,.28],[s*1.6,.1,2.1,-4.36,.32],[s*1.76,.1,1.2,-4.37,.35],[s*1.82,.1,.1,-4.37,.36]];for(let i=0;i<6;i++)avS(g,E[i],E[i+1],sk);
  // wing with the step in its leading edge where it folds, rail with a Sidewinder at the tip
  const A=E[6],K=[s*4.4,.07,-1.36,-4.24,.2],K1=[s*4.4,.07,-1.14,-4.24,.2],B=[s*6.1,.04,-2.02,-4.1,.1];avW(g,M,A,K,sk,{fl:[.02,.985,.74],cut:[.02,.985],sl:.11});avW(g,M,K1,B,sk,{tm:[.42,.58],fl:[.04,.97,.72],sl:.13});avBar(g,[s*6.18,.04,-1.3],[s*6.18,.04,-4.15],.06,lt);waSide(g,M,s*6.36,.03,-2.55);if(hi)avBar(g,[s*4.4,.08,-1.2],[s*4.4,.08,-4.2],.012,M.ln);
  // fins leaning out, all-moving tailplanes
  const f0=[s*1.02,.2,-3.45,-6.5,.24],f1=[s*1.86,2.6,-5.55,-6.95,.08];avW(g,M,f0,f1,sk,{tm:[.8,.93],fl:[.1,.62,.68]});waC(()=>avFus([[-2.9,.04,.04,.12,s*1.0,2],[-3.8,.18,.2,.1,s*1.0,2.2],[-6.2,.16,.18,.08,s*1.02,2.2],[-7.1,.04,.05,.06,s*1.02,2]],14).t(g,sk));
  const H0=[s*.96,-.1,-5.5,-7.72,.2],H1=[s*2.93,-.14,-7.24,-9.1,.09],H2=[s*3.4,-.15,-7.68,-8.87,.05];avS(g,H0,H1,sk);avS(g,H1,H2,sk);
  // pylons, turned out a little as on the real one: bomb, missiles for the ground and the air
  avPy(g,lt,s*2.55,-.04,-.48,-1.9,2.4,.13);waJdam(g,M,.19,3.0,s*2.55,-.7,-1.7,M.ol);avPy(g,lt,s*3.5,-.03,-.44,-2.2,2.2,.12);for(const a of[-.17,.17])waAmr(g,M,s*3.5+a,-.58,-1.8);avPy(g,lt,s*4.75,0,-.34,-2.5,1.7,.1);waAmr(g,M,s*4.75,-.45,-2.3);
  if(hi){waAmr(g,M,s*1.66,-1.0,-2.7);avC(g,.02,1.2,.03,M.ln,s*1.6,-.85,-.35,.004);for(let k=0;k<4;k++)avC(g,.34,.02,.05,M.bk,s*1.15,.24,.5-k*.12,.004);avLamp(g,s*6.18,.11,-2.3,s>0?0x8a2020:0x1f7a3a);}
  if(avFI){const fl=dm('plain',0xa9ad7c);waEdge(g,A,K,ed,.03,1);waEdge(g,K1,B,ed,.04,1);avS(g,f0,f1,ed,0,1,0,.05,.003);avInsig(g,'us',avWingP(K1,B,.55,-2.5),.32,0x50585e);avInsig(g,'us',avSide(F,2.1,4,s),.24,0x50585e);avNum(g,'AA',avFinP(f0,f1,1.35,-5.45,s),.42,dg);avNum(g,'100',avFinP(f0,f1,.85,-5.4,s),.2,dg);avNum(g,'100',avSide(F,7.35,8,s),.24,dg);
   F.b(g,6.2,6.9,fl,.006,s>0?-8:183,s>0?-3:188);avS(g,f0,f1,fl,.66,.84,.36,.41,.004);avWick(g,M,K1,B,[.3,.6,.9]);avWick(g,M,f0,f1,[.6,.9]);avWick(g,M,H0,H2,[.6,.95]);avProbe(g,F,M,7.9,s,.26);avHatch(g,F,M,5.6,6.6,s>0?-36:204,s>0?-12:216);avHatch(g,F,M,7.0,7.6,s>0?-30:186,s>0?-6:210);
   for(const f of[.35,.7])avS(g,A,K,M.ln,f,f+.003,.12,.74,.004);}}
 // gun on top of the nose, refuelling probe door, aerials, arrester hook
 if(hi){F.b(g,7.55,8.3,dg,.005,82,98);cyl(g,.05,.05,.03,M.bk,0,.02,8.34,'z',10);F.l(g,[7.88,6.9,3.1],M.ln);F.b(g,6.35,7.2,M.ln,.005,139,141);avAnt(g,M,0,-.9,5.0,-.2,M.ln);avAnt(g,M,0,-.97,3.4,-.16,M.ln);avAnt(g,M,0,.86,1.4,.2,M.ln);avBar(g,[0,-.9,-4.6],[0,-.52,-7.5],.045,M.st);avC(g,.14,.1,.2,M.st,0,-.5,-7.6,.02);avBar(g,[0,-.58,9.18],[0,-.58,9.3],.01,M.st,1);avLamp(g,0,.78,-1.2,0x8a2020,.04);
  waC(()=>avFus([[3.1,.05,.05,-1.12,-.7,2],[2.9,.15,.15,-1.12,-.72,2],[1.0,.15,.15,-1.18,-.74,2],[.7,.05,.05,-1.18,-.74,2]],12).t(g,lt));}
 const gear=avGear(g,t,lo,[2.3,[5.3,-.8,.28,2],[1.6,-2.3,-1.1,.4,1]]);
 return{g,gear,gy:2.3,mz:[mz(g,0,.1,8.5),mz(g,2.55,-.75,0),mz(g,3.5,-.6,.2),mz(g,6.36,.03,-1)],canopy:M.can,panel:[1.0,.4,1.1,.7],camo:[0x59626a,0x646d74],camoScale:.22,dust:0};};
