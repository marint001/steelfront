'use strict';
// Detailed models of birds.js: F-22A, SR-71A, CH-47F. Used by the Godot version only. Helpers: detail_air.js (av...), detail_wings_a.js (wa...), detail_fleet.js (avGear). Real metres. Every name here starts with bi.

// ---------------- F-22A Raptor ---------------- 18.9 m long, 13.56 m wide, 5.08 m high; all weapons inside. Outlines from the three-view drawing
// values between the given stations, any number of them (monotone cubic, z rising)
function biAt(R,z){const n=R.length;if(z<=R[0][0])return R[0];if(z>=R[n-1][0])return R[n-1];let i=0;while(z>R[i+1][0])i++;const S=(j,k)=>(R[j+1][k]-R[j][k])/(R[j+1][0]-R[j][0]),T=(j,k)=>{if(!j)return S(0,k);if(j===n-1)return S(n-2,k);const a=S(j-1,k),b=S(j,k);return a*b<=0?0:2*a*b/(a+b);},h=R[i+1][0]-R[i][0],u=(z-R[i][0])/h,a=u*u*(3-2*u);
 return R[i].map((v,k)=>k?v*(1-a)+R[i+1][k]*a+h*u*(1-u)*((1-u)*T(i,k)-u*T(i+1,k)):z);}
// body with a sharp edge along each side. Station [z, half width and height of the edge, height of the top, x of the shoulder, its fullness, x of the lower corner, height of the belly, its fullness].
// T = top, N = belly of the nose, B = belly behind the intakes. Angles as in avFus: 0 left edge, 90 top, 180 right edge, 270 belly
function biHull(T,N,B,zb,n=13){const con=(a,c,b,w,t)=>{const p=(1-t)*(1-t),q=2*w*t*(1-t),r=t*t,s=p+q+r;return[(p*a[0]+q*c[0]+r*b[0])/s,(p*a[1]+q*c[1]+r*b[1])/s];},
 un=(q,t)=>con([q[1],q[2]],[q[6],q[7]],[0,q[7]],q[8],t),up=(q,t)=>con([q[1],q[2]],[q[4],q[3]],[0,q[3]],q[5],t),
 P2=(z,a)=>{a=((a%360)+360)%360;const top=a<=180,q=biAt(top?T:z>zb?N:B,z),d=top?(a>90?180-a:a)/90:(a>270?360-a:a-180)/90,s=(top?a>90:a<270)?-1:1,p=(top?up:un)(q,Math.min(1,d));return[s*p[0],p[1]];},
 pt=(z,a,e=0)=>{const p=P2(z,a);if(!e)return[p[0],p[1],z];const b=((a%360)+360)%360,L=b<=180?0:180,a0=Math.max(L,b-1.5),a1=Math.min(L+180,b+1.5),u=P2(z,a0+.001),v=P2(z,a1-.001),l=Math.hypot(v[0]-u[0],v[1]-u[1])||1;return[p[0]+(v[1]-u[1])/l*e,p[1]-(v[0]-u[0])/l*e,z];},
 zs=(z0,z1)=>{const O=[z0,z1];for(const R of[T,N,B])for(let i=0;i<R.length;i++){const z=R[i][0];if(z>z0&&z<z1)O.push(z);if(!avLO&&i<R.length-1&&R[i+1][0]-z>.5)for(let k=1;k<4;k++){const y=z+(R[i+1][0]-z)*k/4;if(y>z0&&y<z1)O.push(y);}}O.sort((a,b)=>a-b);return O.filter((z,i)=>!i||z-O[i-1]>.03||i===O.length-1);},
 skin=(p,z0,z1,a0,a1,m,e,k)=>{const Z=zs(z0,z1),v=[],ix=[],w=k+1;for(const z of Z)for(let j=0;j<w;j++)v.push(...pt(z,a0+(a1-a0)*Math.min(.99999,Math.max(.00001,j/k)),e));for(let i=0;i<Z.length-1;i++)for(let j=0;j<k;j++){const a=i*w+j,b=a+1,c=a+w,d=b+w;ix.push(a,b,d,a,d,c);}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;};
 const lo=T[0][0],hi=T[T.length-1][0];return{L:T,pt,at:z=>{const q=biAt(T,z),b=biAt(z>zb?N:B,z);return[z,q[1],(q[3]-b[7])/2,(q[3]+b[7])/2,0,2];},
  t:(p,mt,mb)=>{const k=avLO?6:n*2;skin(p,lo,hi,0,180,mt,0,k);skin(p,N[0][0],hi,180.001,359.999,mb,0,k);skin(p,B[0][0],zb,180.001,359.999,mb,0,k);},
  b:(p,z0,z1,m,e=.012,a0=0,a1=360)=>{if(avLO&&e<.012&&avTHIN)return null;return skin(p,z0,z1,a0,a1,m,avLO?e+.02:e,Math.max(2,Math.round((avLO?6:n*2)*(a1-a0)/180)));},
  l:(p,Z,m,a0=0,a1=360)=>{if(!avLO)for(const z of Z)skin(p,z,z+.016,a0,a1,m,.004,Math.max(2,Math.round(n*2*(a1-a0)/180)));}};}
// flat plate with an outline [x,z], its height from h(x,z), thickness d
function biPlate(p,O,h,d,m){const c=[0,1].map(k=>O.reduce((s,q)=>s+q[k],0)/O.length),P=(q,e)=>[q[0],h(q[0],q[1])+e,q[1]],T=[],U=[],E=[];O.forEach((a,i)=>{const b=O[(i+1)%O.length];T.push([P(a,d/2),P(b,d/2),P(c,d/2)]);U.push([P(a,-d/2),P(b,-d/2),P(c,-d/2)]);E.push([P(a,d/2),P(b,d/2),P(b,-d/2)],[P(a,d/2),P(b,-d/2),P(a,-d/2)]);});avTri(p,T,m,()=>[0,1,0]);avTri(p,U,m,()=>[0,-1,0]);avTri(p,E,m,q=>[q[0]-c[0],0,q[2]-c[1]]);}
// surface through rows of points of equal length, seen from the side out points to
function biNet(p,R,m,out){const T=[];for(let i=0;i<R.length-1;i++)for(let j=0;j<R[i].length-1;j++){const a=R[i][j],b=R[i][j+1],c=R[i+1][j+1],d=R[i+1][j];T.push([a,b,c],[a,c,d]);}return avTri(p,T,m,out,true);}
DETAIL.us.f22=(t,lo)=>{const M=avI(t,lo,{pt:0x767c81,lt:0x8b9195,ln:0x565c61,gl:0x54441f,cg:0x9a7c3a,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const ed=dm('skin',0x91979b),dg=dm('skin',0x4d5357),nz=dm('metal',0x55565a),nd=dm('metal',0x3a3b3e),duct=dm('plain',0x5a5f63);
 const F=biHull([[-6.6,1.86,-.02,.36,1.5,1.8,0,0,0],[-5,1.95,0,.5,1.5,1.5,0,0,0],[-3.5,2.02,.02,.57,1.48,1.3,0,0,0],[-1,2.14,.02,.59,1.48,1.15,0,0,0],[.94,2.2,.02,.64,1.48,1.1,0,0,0],[2.2,2.07,0,.74,1.4,1.05,0,0,0],[3.0,1.98,-.01,.89,1.35,1.0,0,0,0],[3.7,1.91,-.02,.94,1.2,.85,0,0,0],[3.78,1.84,-.02,.94,1.18,.85,0,0,0],[4.2,1.41,-.01,.86,1.0,1.1,0,0,0],[4.62,.99,0,.8,.82,1.4,0,0,0],[4.72,.93,0,.78,.79,1.4,0,0,0],[5.6,.88,-.06,.68,.72,1.4,0,0,0],[6.4,.8,-.13,.55,.58,1.1,0,0,0],[7.1,.7,-.2,.4,.42,.8,0,0,0],[8.0,.5,-.27,.17,.24,.65,0,0,0],[8.7,.31,-.31,-.06,.12,.65,0,0,0],[9.2,.13,-.33,-.23,.05,.7,0,0,0],[9.46,.01,-.34,-.33,.005,1,0,0,0]],
  [[1.6,.3,-.3,0,0,0,.2,-.9,1.2],[3,.56,-.12,0,0,0,.3,-1.04,1.2],[3.9,.84,-.02,0,0,0,.42,-1.05,1.15],[4.72,.93,0,0,0,0,.46,-1.04,1.1],[5.6,.88,-.06,0,0,0,.46,-1.0,1],[7.1,.7,-.2,0,0,0,.38,-.88,.9],[8.0,.5,-.27,0,0,0,.27,-.73,.85],[8.7,.31,-.31,0,0,0,.16,-.58,.85],[9.2,.13,-.33,0,0,0,.06,-.43,.9],[9.46,.01,-.34,0,0,0,.005,-.345,1]],
  [[-6.6,1.86,-.02,0,0,0,1.4,-.5,2.2],[-5,1.95,0,0,0,0,1.42,-.78,3],[-3.5,2.02,.02,0,0,0,1.42,-.96,3.6],[-1,2.14,.02,0,0,0,1.42,-1.04,4],[.94,2.2,.02,0,0,0,1.42,-1.05,4],[2.2,2.07,0,0,0,0,1.4,-1.05,4],[3.0,1.98,-.01,0,0,0,1.38,-1.04,4]],3.0);F.t(g,sk,sk);
 avTri(g,Array.from({length:12},(_,i)=>[F.pt(-6.6,i*30),F.pt(-6.6,i*30+30),[0,-.05,-6.6]]),nd,()=>[0,0,-1]);
 avCan(g,M,3.62,7.2,.56,.68,.54,{k:.44,p:2,F,fr:[],seats:[5.35],hud:1,helmet:0x3a3d40,suit:0x4c5340});
 for(const s of[-1,1]){const X=q=>[s*q[0],q[1],q[2]];
  // intake: a leaning parallelogram, raked in both directions. Its upper lip is the edge of the body
  const TI=[.99,-.01,4.62],TO=[1.91,-.03,3.7],BO=[1.36,-1.03,3.02],BI=[.5,-1.03,3.92],k=avLO?2:6,Lp=(a,b)=>Array.from({length:k+1},(_,i)=>avLerp(a,b,i/k)),hull=(t0,t1)=>Array.from({length:k+1},(_,i)=>{const p=F.pt(2.98,-90*(t0+(t1-t0)*i/k));return p;});
  const net=(P,Q,m,o)=>biNet(g,[P.map(X),avLerp([0],[1],0)&&P.map((p,i)=>X(avLerp(p,Q[i],.5))),Q.map(X)],m,()=>[s*o[0],o[1],o[2]]);
  const qT=Array.from({length:k+1},(_,i)=>F.pt(2.98-.0,-90*.5*i/k)),qB=Array.from({length:k+1},(_,i)=>F.pt(2.98,-90*(.5+.32*i/k)));
  net(Lp(TO,BO),qT,sk,[1,-.5,0]);net(Lp(BO,BI),qB,sk,[0,-1,0]);net(Lp(TI,BI),Lp([.7,-.1,2.6],[.3,-1,2.6]),sk,[-1,.3,.2]);
  const c=[0,1,2].map(i=>(TI[i]+TO[i]+BO[i]+BI[i])/4),inn=(q,f,dz)=>[c[0]+(q[0]-c[0])*f,c[1]+(q[1]-c[1])*f,q[2]-dz],R0=[TI,TO,BO,BI],ring=(A,B,m,o)=>{const T=[];for(let i=0;i<4;i++){const a=X(A[i]),b=X(A[(i+1)%4]),d=X(B[(i+1)%4]),e=X(B[i]);T.push([a,b,d],[a,d,e]);}avTri(g,T,m,o);},ax=q=>[s*c[0]-q[0],c[1]-q[1],.0];
  const R1=R0.map(q=>inn(q,.93,.0)),R2=R0.map(q=>inn(q,.9,.55)),R3=R0.map(q=>inn(q,.86,1.5));ring(R0,R1,ed,()=>[s*.5,0,1]);ring(R1,R2,duct,ax);ring(R2,R3,M.bk,ax);avTri(g,[[X(R3[0]),X(R3[1]),X(R3[2])],[X(R3[0]),X(R3[2]),X(R3[3])]],M.bk,()=>[0,0,1]);
  if(avFI){const O=.012,b=(p,q,u,v)=>{const f=(a,b,w)=>avLerp(a,b,w);avTri(g,[[f(p[0],p[1],u),f(q[0],q[1],u),f(q[0],q[1],v)],[f(p[0],p[1],u),f(q[0],q[1],v),f(p[0],p[1],v)]].map(T=>T.map(w=>X([w[0]+O,w[1]-O*.5,w[2]]))),ed,()=>[s,-.5,0]);};b([TO,F.pt(2.98,-.01)],[BO,F.pt(2.98,-45)],.0,.35);}
  // clipped diamond wing: leading edge 42 degrees, trailing edge swept forward 17
  const A=[s*1.85,.08,1.25,-6.52,.46],B=[s*5.93,-.12,-2.32,-5.14,.16],C=[s*6.78,-.16,-3.06,-4.35,.05];avW(g,M,A,B,sk,{fl:[.3,.985,.8],cut:[.3,.64,.985],sl:.1});avS(g,B,C,sk);avS(g,B,C,M.tm,.1,.3,0,1,lo?.03:.006);
  // the shoulders flow into the wing
  {const a=[1.85,...A.slice(1)],b=[5.93,...B.slice(1)],on=avOn(a,b),D=1.5,zl=d=>1.25-3.57*d/4.08,zr=d=>-6.52+1.38*d/4.08,sm=u=>{u=Math.min(1,Math.max(0,u));return u*u*(3-2*u);},R=[];
   for(const c of[.002,.01,.03,.06,.1,.16,.24,.33,.43,.54,.66,.78,.88,.96,.995]){const q=zl(D)+(zr(D)-zl(D))*c,z=1.15+(-6.5-1.15)*c,p=on(D,q,0,1),o=on(D-.05,zl(D-.05)+(zr(D-.05)-zl(D-.05))*c,0,1);const e=waOut(F,z,2+40*sm(c/.14)-22*sm((c-.7)/.3)),l=Math.hypot(...e.ta),v=p.map((k,i)=>k-e.a[i]),n=Math.hypot(...v),f=sm(c/.1);R.push({a:e.a,ta:v.map((k,i)=>k/n*(1-f)+e.ta[i]/l*f),b:p,tb:c<.1?v.map((k,i)=>k/n*(1-f)+[1,(p[1]-o[1])/(p[0]-o[0]),0][i]*f):[p[0]-o[0],p[1]-o[1],0]});}
   waBlend(g,R,sk,s,1);}
  // tall fins, 27 degrees outwards
  const f0=[s*1.58,.38,-3.55,-7.88,.3],f1=[s*3.0,2.98,-5.0,-6.32,.1];avW(g,M,f0,f1,sk,{tm:[.8,1],fl:[.1,.93,.7]});
  // booms that carry the tailplanes, cut off at a slant; tailplanes with five corners
  avL(g,[[-8.75,.06,.03,1.9],[-8.3,.14,.1,1.8],[-7.2,.25,.17,1.7],[-6.2,.3,.24,1.66],[-5.2,.3,.3,1.64]].map(([z,w,h,x])=>[[s*(x+w),-.05,z],[s*(x+w*.5),h-.05,z],[s*(x-w*.5),h-.05,z],[s*(x-w),-.05,z],[s*(x-w*.6),-h-.05,z],[s*(x+w*.6),-h-.05,z]]),sk);
  const H=[s*1.93,-.06,-6.5,-8.72,.2],H1=[s*2.9,-.07,-6.42,-9.46,.17],H2=[s*3.15,-.07,-6.5,-9.35,.16],K=[s*4.5,-.08,-7.74,-8.8,.05];avS(g,H,H1,sk);avS(g,H1,H2,sk);avS(g,H2,K,sk);
  // flat nozzles: an upper and a lower flap with cut corners, walls between them
  const P=[[s*.13,-6.45],[s*1.39,-6.45],[s*1.39,-7.08],[s*1.12,-7.5],[s*.42,-7.5],[s*.13,-7.08]];biPlate(g,P,(x,z)=>.31+(z+6.45)*.17,.06,nz);biPlate(g,P,(x,z)=>-.44-(z+6.45)*.24,.06,nz);for(const x of[.14,1.38])avTri(g,[[[s*x,.31,-6.45],[s*x,-.44,-6.45],[s*x,-.29,-7.08]],[[s*x,.31,-6.45],[s*x,-.29,-7.08],[s*x,.2,-7.08]]].flatMap(T=>[T,T.map(q=>[q[0]+(x>.5?.02:-.02)*s,q[1],q[2]])]),nd,()=>[x>.5?s:-s,0,0]);
  avTri(g,avRect(.16,-.42,1.36,.3).map(T=>T.map(q=>[s*q[0],q[1],-6.75])),M.bk,()=>[0,0,-1]);if(hi)for(const[v,y]of[[1,.345],[-1,-.475]])for(const z of[-6.62,-6.9])avBar(g,[s*.18,y+(v>0?.17:-.24)*(z+6.45),z],[s*1.34,y+(v>0?.17:-.24)*(z+6.45),z],.01,nd);
  if(avFI){for(const[a,b,w]of[[A,B,.055],[f0,f1,.07],[H,H1,.07],[H2,K,.09]])avS(g,a,b,ed,0,1,0,w,.003);avS(g,B,C,ed,0,1,0,.12,.003);avS(g,A,B,ed,.31,.98,.965,1,.003);avS(g,f0,f1,ed,0,1,.95,1,.003);avS(g,H1,H2,ed,0,1,.955,1,.003);avS(g,H2,K,ed,0,1,.93,1,.003);
   avInsig(g,'us',avWingP(A,B,2.5,-2.6),.4,0x4a5054);avInsig(g,'us',avSide(F,1.7,-20,s),.2,0x4a5054);avNum(g,'FF',avFinP(f0,f1,1.55,-5.75,s),.5,dg);avNum(g,'09181',avFinP(f0,f1,1.05,-5.8,s),.2,dg);avNum(g,'181',avSide(F,7.3,-14,s),.14,dg);
   const fl=dm('plain',0xa9ad7c);F.b(g,6.7,7.3,fl,.006,s>0?352:182,s>0?358:188);avS(g,f0,f1,fl,.36,.6,.4,.43,.004);avWick(g,M,A,B,[.5,.8,.97]);avWick(g,M,f0,f1,[.5,.9]);avProbe(g,F,M,8.3,s,.3);avLamp(g,s*6.76,-.16,-3.7,s>0?0x8a2020:0x1f7a3a);
   // side bay for the Sidewinder, dark slots and doors on the shoulders, seams of the wing
   const Q=(z,a)=>[z,s>0?-a:180+a];avZig(g,M,F,[Q(2.3,8),Q(-1.6,8),Q(-1.8,24),Q(-1.6,38),Q(2.3,38),Q(2.5,24),Q(2.3,8)]);avZig(g,M,F,[Q(2.4,24),Q(-1.7,24)]);
   const U=a=>s>0?a:180-a;const bk=(z0,z1,a,b)=>F.b(g,z0,z1,M.bk,.006,Math.min(U(a),U(b)),Math.max(U(a),U(b)));bk(1.95,2.55,58,70);bk(3.05,3.2,34,42);bk(2.6,2.75,26,34);
   for(const f of[.3,.64])avS(g,A,B,M.ln,f,f+.003,.1,.8,.004);avZig(g,M,F,[[-.2,U(50)],[-1,U(50)],[-1.1,U(62)],[-1,U(74)],[-.2,U(74)],[-.1,U(62)],[-.2,U(50)]]);}
  if(hi)avZig(g,M,F,[[2.2,270+s*3],[2.0,270+s*14],[2.2,270+s*26],[2.0,270+s*38],[-2.0,270+s*38],[-2.2,270+s*26],[-2.0,270+s*14],[-2.2,270+s*3],[2.2,270+s*3]]);}
 avL(g,[[[.07,-.1,-8.3],[-.07,-.1,-8.3],[-.07,.03,-8.3],[.07,.03,-8.3]],[[.12,-.34,-6.4],[-.12,-.34,-6.4],[-.12,.3,-6.4],[.12,.3,-6.4]]],sk);
 // lighter nose with a toothed edge, gun door in the right shoulder, refuelling door
 if(hi){const Z=[];for(let k=0;k<=24;k++)Z.push([k%2?8.02:7.78,k*15]);if(avFI){const T=[];for(let k=0;k<24;k++){const a=Z[k],b=Z[k+1],n=6;for(let i=0;i<n;i++){const u=i/n,v=(i+1)/n,p=(q,w)=>F.pt(q[0]+(9.44-q[0])*w,q[1],.005);T.push([p(a,u),p(b,u),p(b,v)],[p(a,u),p(b,v),p(a,v)]);}}avTri(g,T,lt,q=>[q[0],q[1]+.33,.1],true);}avZig(g,M,F,Z);
  F.b(g,1.3,2.0,M.ln,.005,148,152);F.b(g,7.55,7.68,M.gl,.006,72,108);avAnt(g,M,0,-1.0,4.6,-.14,M.ln);avHatch(g,F,M,-2.4,-1.5,82,98);avLamp(g,0,.6,-3.2,0x8a2020,.04);}
 const gear=avGear(g,t,lo,[2.0,[3.75,-.9,.3,1],[1.6,-2.3,-.7,.43,1]]);
 return{g,gear,gy:2.0,mz:[mz(g,-1.5,.5,2.2),mz(g,0,-1.1,.6),mz(g,1.95,-.5,1),mz(g,-1.95,-.5,1)],canopy:M.can,panel:[1.3,0,1.2,.45],camo:[0x565c60,0x646a6e],camoScale:.2,dust:0};};

// ---------------- SR-71A Blackbird ---------------- 32.7 m long, 16.9 m wide, 5.6 m high; titanium painted black
DETAIL.us.sr71=(t,lo)=>{const M=avI(t,lo,{sk:0x2b2e33,lt:0x2b2e33,ln:0x3a3f45,gl:0x14191f,cg:0x0c1014,fine:1}),g=M.root,hi=M.hi,sk=M.sk;const rd=dm('plain',0x7d2a24),wh=dm('plain',0xa9aca8),ti=dm('metal',0x4d4c49);
 const F=avFus([[16.3,.02,.02,-.02,0,2],[15.4,.2,.15,0,0,2],[13.8,.44,.4,.04,0,2],[12.2,.58,.62,.08,0,2],[10,.68,.8,.1,0,2],[6,.7,.84,.08,0,2],[0,.72,.84,.06,0,2],[-6,.82,.8,.06,0,2],[-10.5,.62,.6,.1,0,2],[-13.4,.38,.36,.14,0,2],[-15.6,.14,.14,.2,0,2],[-16.4,.03,.03,.22,0,2]],36);F.t(g,sk);
 // the flat edges along the body: a thin lens that grows from the nose into the wing
 const C=avFus([[16.32,.03,.02,-.04,0,1.4],[15.7,.36,.14,-.04,0,1.35],[14.6,.86,.29,-.06,0,1.3],[13,1.3,.44,-.08,0,1.3],[11,1.6,.54,-.09,0,1.3],[7,1.74,.58,-.1,0,1.3],[1,1.76,.56,-.09,0,1.3],[-2,1.95,.48,-.06,0,1.3],[-6,2.0,.36,-.04,0,1.3]],avLO?8:36);C.t(g,sk);
 avFus([[15.4,.3,.19,-.01,0,1.7],[13,.86,.5,.02,0,1.55],[10.6,1.1,.7,.04,0,1.5],[6,1.18,.76,.02,0,1.5],[0,1.18,.74,.01,0,1.5],[-5,1.1,.62,.02,0,1.5],[-9,.7,.5,.06,0,1.7]],avLO?8:32).t(g,sk); // the hollow between body and edge
 // two cockpits: glass in front, small side windows behind
 avCan(g,M,11.0,13.3,.4,.42,.58,{k:.46,F,fr:[12.35],seats:[11.95],helmet:0xc9c2a8,suit:0xb59a3a});
 const R=avFus([[11.2,.4,.42,.66,0,2.2],[10.3,.44,.54,.66,0,2.3],[9.3,.44,.5,.66,0,2.3],[7.6,.36,.34,.64,0,2.4],[4,.2,.16,.72,0,2.4],[0,.08,.06,.8,0,2]],22);R.t(g,sk);for(const[a,b]of[[18,56],[124,162]])R.b(g,9.75,10.7,M.gl,.012,a,b);
 for(const s of[-1,1]){
  // delta wing, rounded tips
  const A=[s*.2,-.02,2.65,-13.35,.5],N=[s*4.8,-.02,-5.55,-13.05,.36],B=[s*7.7,-.02,-10.55,-12.95,.12],T=[s*8.47,-.02,-12.05,-12.9,.04];avW(g,M,A,N,sk,{fl:[.24,.7,.9]});avW(g,M,N,B,sk,{fl:[.34,.98,.8],cut:[.34,.98]});avS(g,B,T,sk);
  // engine: spike, intake, long nacelle, wide nozzle with its petals
  const x=s*4.8,E=(p,m,seg)=>avRev(g,p,m,x,0,0,seg||32);E([[.86,-13.1],[.96,-11.6],[1.0,-9],[.98,-5.5],[.9,-3],[.82,-1.6],[.78,-1.6],[.76,-2.2]],sk);E([[.42,-3.4],[.52,-1.9],[.34,-1.1],[0,.05]],sk);cyl(g,.76,.76,.03,M.bk,x,0,-2.3,'z',avN(24,8));
  avNoz(g,M,.88,.72,1.5,x,0,-13.0,ti,{n:16});if(hi){for(const z of[-3.6,-6.4,-11.4])avRev(g,[[1.0,z-.01],[1.006,z],[1.0,z+.01]].map(q=>[q[0]*(z>-4?.94:1),q[1]]),M.ln,x,0,0,32);for(let k=0;k<12;k++){const a=k*Math.PI/6;avC(g,.2,.02,.34,M.bk,x+Math.cos(a)*.985,Math.sin(a)*.985,-4.7,.004).rotation.z=a+Math.PI/2;}}
  // all-moving fin on the nacelle, leaning in
  const f0=[s*4.8,.9,-8.3,-12.6,.3],f1=[s*4.12,3.35,-10.7,-12.75,.1];avL(g,[[-12.7,.06],[-12,.2],[-9,.2],[-7.8,.04]].map(([z,w])=>[[x+w,.8,z],[x-w,.8,z],[x-w*.7,1.02,z],[x+w*.7,1.02,z]]),sk);avW(g,M,f0,f1,sk,{tm:[.76,.92]});avS(g,[x,-.9,-10.6,-12.4,.08],[x,-1.25,-11.4,-12.4,.05],sk);
  if(avFI){avNum(g,'17972',avFinP(f0,f1,1.3,-11.5,s),.34,rd,.006);avInsig(g,'us',avWingP(N,B,1.3,-10.9),.5,0x7a2c28);avNum(g,'972',avSide(C,13.7,34,s),.18,rd);
   // red lines where nobody may step, wicks, lights, star tracker window
   avS(g,A,N,rd,.38,.78,.3,.302,.004);avS(g,A,N,rd,.38,.383,.3,.86,.004);avS(g,N,B,rd,.36,.95,.3,.304,.004);avWick(g,M,N,B,[.5,.7,.95]);avLamp(g,s*8.4,0,-12.2,s>0?0x8a2020:0x1f7a3a);
   for(const[z0,z1]of[[5.2,8.4],[1.2,4.6]])avBar(g,[s*.95,-.42,z0],[s*.95,-.42,z1],.008,M.ln);avHatch(g,F,M,3,5,s>0?40:120,s>0?60:140);}}
 if(hi){F.l(g,[14.2,8.4,2.4,-4,-9],M.ln);cyl(g,.2,.2,.02,M.gl,0,.915,7.4,'y',18);avBar(g,[0,-.02,16.25],[0,-.02,17.4],.022,wh);avAnt(g,M,0,-.78,4.2,-.2,M.ln);avBar(g,[.06,.2,-16.3],[.06,.2,-16.75],.05,M.st,1);F.b(g,6.1,6.14,rd,.006,30,150);F.b(g,1.6,1.64,rd,.006,30,150);}
 const gear=avGear(g,t,lo,[2.55,[8.8,-.7,.32,1],[2.55,-5.0,-.3,.36,1]]);if(!lo)for(const s of[-1,1])for(const e of[-.42,.42])avWheel(gear,M,s*2.55+e,-2.19,-5.0,.36,.26);
 return{g,gear,gy:2.55,mz:[],canopy:M.can,panel:[1.4,0,.7,.6],dust:0};};

// ---------------- CH-47F Chinook ---------------- body 15.7 m, two rotors of 18.3 m that turn against each other, 30 m over everything
// upright tower: levels [y, front, rear, half width, how far the front end is higher], fuller ring = squareness q
function biTower(p,L,m,q=2.6){const n=avLO?10:36,v=[],ix=[],S=[];const R=avLO?L:[];if(!avLO)for(let i=0;i<L.length-1;i++)for(let k=0;k<4;k++)R.push(biAt(L,L[i][0]+(L[i+1][0]-L[i][0])*k/4));if(!avLO)R.push(L[L.length-1]);
 for(const r of R)for(let j=0;j<n;j++){const a=j/n*2*Math.PI,c=Math.cos(a),s=Math.sin(a),f=w=>Math.sign(w)*Math.pow(Math.abs(w),2/q);v.push(f(s)*r[3],r[0]+f(c)*(r[4]||0),(r[1]+r[2])/2+f(c)*(r[1]-r[2])/2);}
 for(let i=0;i<R.length-1;i++)for(let j=0;j<n;j++){const k=(j+1)%n,a=i*n+j,b=i*n+k,c=a+n,d=b+n;ix.push(a,b,d,a,d,c);}const b=v.length/3,o=(R.length-1)*n;for(let j=0;j<n;j++)v.push(v[(o+j)*3],v[(o+j)*3+1],v[(o+j)*3+2]);for(let j=1;j<n-1;j++)ix.push(b,b+j,b+j+1);
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;}
DETAIL.us.ch47=(t,lo)=>{const M=avI(t,lo,{sk:0x4c5140,ln:0x2f3429,gl:0x141c22}),g=M.root,hi=M.hi,sk=M.sk,fr=dm('skin',0x3f4436);
 // body: short round nose below the windscreen, square cabin, rear end that rises to the ramp
 const F=avFus([[7.92,.12,.1,-.42,0,2.1],[7.8,.5,.36,-.44,0,2.2],[7.55,.84,.62,-.44,0,2.4],[7.25,1.04,.84,-.36,0,2.7],[6.95,1.14,1.06,-.16,0,3.1],[6.6,1.21,1.18,-.05,0,3.6],[6.1,1.25,1.24,-.01,0,4.4],[5.2,1.27,1.25,0,0,5.5],[-4.2,1.27,1.25,0,0,5.5],[-5.2,1.27,1.12,.13,0,5.2],[-6.6,1.24,.84,.41,0,4.6],[-7.4,1.14,.64,.6,0,4],[-7.8,.94,.5,.7,0,3.2],[-7.95,.7,.38,.74,0,2.8]],40);F.t(g,sk);
 // glass: windscreen in three parts, windows over it, tall side windows, big chin windows
 for(const[a,b]of[[52,82],[84,96],[98,128]])F.b(g,6.68,7.3,M.gl,.014,a,b);for(const s of[-1,1]){const w=(z0,z1,a,b,m=M.gl,e=.014)=>F.b(g,z0,z1,m,e,s>0?a:180-b,s>0?b:180-a);w(6.72,7.26,22,49);w(5.86,6.6,14,46);w(5.86,6.6,-24,10);w(6.7,7.5,-58,-20);w(6.0,6.5,56,76);if(hi){w(6.62,6.67,-24,128,sk,.03);w(5.8,5.85,-28,50,fr,.02);w(6.24,6.28,-24,46,sk,.03);}}
 // front tower: an oval drum over the cockpit that narrows upwards and carries the rotor on a round neck
 biTower(g,[[.85,7.0,3.7,.78],[1.2,6.92,4.02,.64],[1.5,6.84,4.16,.57],[1.85,6.78,4.24,.55,.06],[2.04,6.76,4.4,.54,.14]],sk,2.5);biTower(g,[[1.9,6.72,5.2,.46],[2.12,6.62,5.32,.46],[2.26,6.5,5.44,.42]],fr,2);
 // tunnel of the drive shaft, tall rear tower with a round front and a blunt end
 avFus([[4.3,.34,.24,1.22,0,3],[-3.4,.34,.24,1.22,0,3]],20).t(g,sk);
 biTower(g,[[.7,-2.75,-7.78,.8],[1.1,-3.05,-7.82,.66],[1.5,-3.4,-7.84,.6],[2.2,-3.85,-7.8,.55],[2.9,-4.3,-7.72,.51],[3.3,-4.75,-7.6,.47,-.02],[3.52,-5.1,-7.2,.42,0]],sk,3);biTower(g,[[3.45,-5.2,-6.75,.43],[3.72,-5.36,-6.56,.4]],fr,2);
 biTower(g,[[2.98,-4.34,-7.75,.52],[3.12,-4.5,-7.7,.505]],M.tm,3);
 for(const s of[-1,1]){
  // engine beside the tower: cone of the dust filter, round body, wide exhaust turned outwards
  const x=s*1.32,y=1.5;avRev(g,[[.36,-6.15],[.43,-5.8],[.46,-5.1],[.45,-4.55]],sk,x,y,0,24);avRev(g,[[.45,-4.55],[.56,-4.5],[.565,-4.38],[.5,-4.3],[.3,-3.86],[.12,-3.56],[0,-3.52]],fr,x,y,0,24);if(hi){for(const[r,z]of[[.47,-4.24],[.38,-4.03],[.27,-3.8]])avRev(g,[[r+.008,z-.02],[r+.02,z],[r+.002,z+.02]],M.ln,x,y,0,24);avRev(g,[[.466,-5.42],[.475,-5.4],[.466,-5.38]],M.ln,x,y,0,24);}
  const e=grp(g,x+s*.04,y,-6.15);e.rotation.y=-s*.2;avRev(e,[[.3,-.2],[.36,-.86],[.4,-.86],[.36,-.4],[.35,.12]],dm('metal',0x4e463e),0,0,0,22);cyl(e,.33,.33,.02,M.bk,0,0,-.5,'z',avN(18,7));avL(g,[[[s*.4,1.3,-5.9],[s*1.1,1.36,-5.9],[s*1.1,1.62,-5.9],[s*.4,1.66,-5.9]],[[s*.4,1.3,-4.8],[s*1.1,1.36,-4.8],[s*1.1,1.62,-4.8],[s*.4,1.66,-4.8]]],sk);
  // fuel tanks: half round, closed towards the front and the rear
  avFus([[4.25,.2,.2,-.8,s*1.15,2.6],[4.0,.5,.4,-.79,s*1.24,2.8],[3.5,.66,.48,-.77,s*1.28,3],[-4.3,.66,.48,-.77,s*1.28,3],[-5.0,.5,.36,-.7,s*1.22,2.8],[-5.35,.2,.18,-.6,s*1.14,2.6]],28).t(g,sk);
  // wheels: two together in front, one behind
  for(const a of lo?[0]:[-.19,.19])avWheel(g,M,s*1.6+a,-1.36,2.05,.34,.22);avBar(g,[s*1.6,-1.0,1.95],[s*1.6,-1.36,2.05],.075,M.st,1);avWheel(g,M,s*1.7,-1.36,-4.45,.34,.24);avBar(g,[s*1.55,-.95,-4.3],[s*1.55,-1.36,-4.45],.07,M.st,1);
  // round windows, seams, lights, dark screens in the front corners of the rear tower
  const zz=[2.85,.78,-1.3,-3.3];if(s>0)zz.unshift(4.75);for(let i=0;i<zz.length;i+=lo?2:1){const X=F.pt(zz[i],8)[0];cyl(g,.25,.25,.05,M.gl,s*(X+.005),.2,zz[i],'x',avN(20,6));if(hi){avRev(g,[[.25,-.02],[.31,-.02],[.31,.02],[.25,.03]],fr,0,0,0,24).rotation.set(0,s>0?0:0,s>0?-Math.PI/2:Math.PI/2);const r=g.children[g.children.length-1];r.position.set(s*X,.2,zz[i]);}}
  if(hi){for(const z of[2.4,.2,-2.0])avFus([[z,.664,.484,-.77,s*1.28,3],[z+.02,.664,.484,-.77,s*1.28,3]],28,true).t(g,M.ln);avLamp(g,s*1.29,.75,4.3,s>0?0x8a2020:0x1f7a3a,.06);
   for(let k=0;k<5;k++)avBar(g,[s*.38,1.5+k*.18,-3.52-k*.1],[s*.6,1.5+k*.18,-4.0-k*.1],.02,M.bk);avC(g,.12,.3,.34,M.dk,s*1.3,.62,-2.4,.02);avC(g,.14,.24,.3,M.ol,s*1.27,.3,-6.0,.02);avAnt(g,M,s*.7,1.22,-1.6,.34);avBar(g,[s*.42,.62,7.24],[s*.62,1.02,6.94],.018,M.dk);avBar(g,[s*.34,1.62,-7.84],[s*.34,2.6,-7.8],.012,M.ln);}}
 // crew door on the right behind the cockpit, loading ramp, hooks below, winch, aerials
 if(hi){for(const z of[5.35,4.35])box(g,.03,1.75,.03,M.ln,-1.27,-.05,z);box(g,.03,.03,1.0,M.ln,-1.265,.82,4.85);box(g,.03,.55,.6,M.gl,-1.262,.42,4.85);F.l(g,[5.6,3.4,1.3,-.9,-3.0,-5.0],M.ln);avBar(g,[-1.05,-.52,-6.5],[1.05,-.52,-6.5],.018,M.ln);for(const s of[-1,1])avBar(g,[s*1.1,-1.1,-4.7],[s*1.0,.1,-7.6],.022,M.ln);for(const z of[3,0,-3])avC(g,.12,.18,.2,M.mt,0,-1.32,z,.02);avBar(g,[-1.28,1.0,5.0],[-1.62,1.08,4.8],.05,M.mt,1);avBall(g,M,.2,0,-1.22,6.9);avAnt(g,M,0,1.44,-.6,.3);avAnt(g,M,0,1.44,1.8,.22);avAnt(g,M,0,-1.24,1.2,-.26);for(const s of[-1,1])avBar(g,[s*.45,-.3,7.75],[s*.45,-.3,8.45],.018,M.dk);avC(g,.05,.6,.05,M.st,.3,1.5,-1.2,.01);}
 F.b(g,-2.72,-2.5,M.tm,.014,8,172);
 cyl(g,.22,.24,.4,M.mt,0,2.3,5.97,'y',avN(14,6));cyl(g,.22,.24,.4,M.mt,0,3.72,-5.97,'y',avN(14,6));
 const o={damp:1,dr:.26},rotor=avRotor(g,M,0,2.5,5.97,18.29,3,.81,o),rotor2=avRotor(g,M,0,3.92,-5.97,18.29,3,.81,{...o,off:Math.PI/3});
 const G=avDoorGun(g,M,-1.42,.2,4.85,1.3,6);return{g,turret:G.turret,pivot:G.pivot,rotor,rotor2,mz:[G.m],maxE:.6,dust:.15};};
