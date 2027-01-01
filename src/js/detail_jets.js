'use strict';
// Detailed models: F-35A (type jet of the USA) and F/A-18E (f18, data in birds.js). Used by the Godot version only. Helpers: detail_air.js (av...), detail_wings_a.js (wa...), detail_fleet.js (avGear), detail_birds.js (bi...). Real metres. Every name here starts with hj.

// ---------------- F-35A Lightning II ---------------- 15.7 m long, 10.7 m wide, 4.4 m high; all weapons inside. Outlines from a three-view drawing
// points spread evenly along a line with corners
function hjRow(P,k){const L=P.slice(1).map((q,i)=>Math.hypot(...q.map((v,j)=>v-P[i][j]))),S=L.reduce((a,b)=>a+b,0);return Array.from({length:k+1},(_,i)=>{let d=S*i/k,j=0;while(j<L.length-1&&d>L[j])d-=L[j++];return avLerp(P[j],P[j+1],Math.min(1,d/L[j]));});}
DETAIL.us.jet=(t,lo)=>{const M=avI(t,lo,{pt:0x6a7178,lt:0x747b82,ln:0x4b5157,gl:0x4a3c1e,cg:0x8a6c36,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const ed=dm('skin',0x7f868b),dg=dm('skin',0x484e54),nd=dm('metal',0x3a3b3e),duct=dm('plain',0x565c61);
 const Z=[0,0,0],T=[[-5.5,.98,0,.5,.8,1.3],[-4.1,1.3,0,.9,.85,1.4],[-2,1.7,.05,.98,.8,1.4],[-.25,1.76,.06,1.03,.75,1.4],[1.47,1.72,.08,1.1,.72,1.4],[2.5,1.69,.1,1.15,.7,1.4],[2.56,1.03,.13,1.15,.66,1.3],[3.19,.99,.14,1.1,.62,1.3],[4,.82,.12,.95,.56,1.2],[4.68,.68,.1,.8,.5,1.1],[5.37,.58,.07,.68,.42,1],[6.06,.5,.03,.52,.34,.9],[6.82,.4,-.02,.34,.25,.8],[7.4,.25,-.05,.14,.14,.7],[7.75,.08,-.07,-.01,.04,.7],[7.85,.01,-.07,-.065,.005,1]].map(q=>[...q,...Z]);
 const un=(z,w,y,x,b,f)=>[z,w,y,0,0,0,x,b,f],F=biHull(T,[un(1.6,.45,-.2,.3,-.7,1.2),un(3,.85,.12,.5,-.7,1.2),un(4,.82,.12,.5,-.66,1.1),un(5.26,.6,.07,.36,-.6,1.1),un(6.2,.49,.03,.3,-.55,1),un(6.82,.4,-.02,.22,-.45,1),un(7.4,.25,-.05,.12,-.28,1),un(7.75,.08,-.07,.04,-.13,1),un(7.85,.01,-.07,.005,-.075,1)],
  [un(-5.5,.98,0,.7,-.55,1.6),un(-4.66,1.2,0,.95,-.83,2),un(-3.5,1.45,.02,1.15,-1.08,2.6),un(-1.6,1.7,.05,1.3,-.92,3.5),un(1.5,1.72,.08,1.32,-.9,3.5),un(2.5,1.69,.1,1.3,-.83,3.5)],2.5);F.t(g,sk,sk);
 avTri(g,Array.from({length:16},(_,i)=>[F.pt(-5.5,i*22.5),F.pt(-5.5,i*22.5+22.5),[0,-.03,-5.5]]),nd,()=>[0,0,-1]);
 avCan(g,M,3.2,6.06,.5,.66,.6,{k:.52,p:2,F,fr:[4.91],seats:[4.45],hud:1,helmet:0x3a3d40,suit:0x4c5340});
 for(const s of[-1,1]){const X=q=>[s*q[0],q[1],q[2]];
  // intake without a splitter: its foremost point is the upper outer corner, the edge runs from there back to the body and down. Inside stands the bump that turns the slow air away
  const TI=[.93,.42,3.2],TT=[1.47,.2,3.62],TO=[1.68,.07,3.33],BO=[1.25,-.74,2.86],BI=[.62,-.74,3.1],k=avLO?3:8,at=a=>F.pt(2.48,a),cv=(a,b)=>Array.from({length:k+1},(_,i)=>at(a+(b-a)*i/k));
  const net=(P,Q,o)=>biNet(g,[P.map(X),P.map((p,i)=>X(avLerp(p,Q[i],.5))),Q.map(X)],sk,()=>[s*o[0],o[1],o[2]]);
  net(hjRow([TI,TT,TO],k),cv(56,.01),[.5,1,0]);net(hjRow([TO,BO],k),cv(-.01,-46),[1,-.4,0]);net(hjRow([BO,BI],k),cv(-46,-72),[0,-1,0]);
  const R0=[TI,TT,TO,BO,BI],n=R0.length,c=[0,1,2].map(i=>R0.reduce((a,q)=>a+q[i],0)/n),inn=(q,f,dz)=>[c[0]+(q[0]-c[0])*f,c[1]+(q[1]-c[1])*f,q[2]-dz],ring=(A,B,m,o)=>{const L=[];for(let i=0;i<n;i++){const a=X(A[i]),b=X(A[(i+1)%n]),d=X(B[(i+1)%n]),e=X(B[i]);L.push([a,b,d],[a,d,e]);}avTri(g,L,m,o);},ax=q=>[s*c[0]-q[0],c[1]-q[1],0];
  const R1=R0.map(q=>inn(q,.94,0)),R2=R0.map(q=>inn(q,.92,.5)),R3=R0.map(q=>inn(q,.86,1.3));ring(R0,R1,ed,()=>[s*.3,0,1]);ring(R1,R2,duct,ax);ring(R2,R3,M.bk,ax);avTri(g,[[0,1,2],[0,2,3],[0,3,4]].map(q=>q.map(i=>X(R3[i]))),M.bk,()=>[0,0,1]);
  waC(()=>avFus([[4.5,.02,.04,-.12,s*.7,2],[4.0,.1,.26,-.14,s*.72,2],[3.4,.22,.42,-.15,s*.74,2],[2.8,.28,.46,-.17,s*.74,2],[2.2,.1,.3,-.18,s*.74,2]],20).t(g,sk));
  // shoulder line from the intake back to the fin
  waC(()=>avFus([[2.7,.05,.03,.28,s*1.36,2],[1.9,.2,.16,.3,s*1.36,2],[-.6,.18,.14,.34,s*1.36,2],[-2.2,.04,.04,.34,s*1.36,2]],16).t(g,sk));
  const A0=[s*1.66,.07,1.5,-4.5,.42],A=[s*2.13,.07,-.03,-4.46,.4],B=[s*5.3,.06,-2.1,-3.7,.1],C=[s*5.36,.06,-2.2,-3.68,.05];avS(g,A0,A,sk);avW(g,M,A,B,sk,{tm:[.84,.92],fl:[.02,.86,.74],cut:[.02,.86],sl:.15});avS(g,B,C,sk);
  const f0=[s*1.47,.35,-3.55,-6.1,.26],f1=[s*2.25,2.35,-5.55,-6.98,.08];avW(g,M,f0,f1,sk,{tm:[.7,.88],fl:[.06,.97,.66]});avS(g,[s*1.4,.1,-3.2,-5.9,.5],f0,sk);
  // booms beside the nozzle with the tailplanes
  avL(g,[[-7,.06,.05,1.25],[-6.2,.3,.14,1.3],[-5,.5,.28,1.33],[-3.6,.5,.45,1.25]].map(([z,w,h,x])=>[[s*(x+w),-.02,z],[s*(x+w*.5),h-.02,z],[s*(x-w*.5),h-.02,z],[s*(x-w),-.02,z],[s*(x-w*.6),-h-.02,z],[s*(x+w*.6),-h-.02,z]]),sk);
  const H0=[s*1.0,-.02,-5.5,-7.76,.18],H1=[s*2.07,-.02,-5.22,-7.5,.17],H2=[s*3.64,-.02,-6.21,-7.09,.05];avS(g,H0,H1,sk);avS(g,H1,H2,sk);
  if(hi){avLamp(g,s*5.34,.07,-2.7,s>0?0x8a2020:0x1f7a3a);for(const q of[[[3.0,270+s*4],[2.75,270+s*14],[3.0,270+s*26]],[[1.3,270+s*6],[1.05,270+s*20],[1.3,270+s*34],[1.05,270+s*46],[-2.5,270+s*46],[-2.75,270+s*34],[-2.5,270+s*20],[-2.75,270+s*6],[1.3,270+s*6]],[[1.05,270+s*26],[-2.6,270+s*26]],[[-2.9,270+s*40],[-4.2,270+s*40]]])avZig(g,M,F,q);}
  if(avFI){const fl=dm('plain',0xa9ad7c),U=a=>s>0?a:180-a,bk=(z0,z1,a,b,m)=>F.b(g,z0,z1,m||M.bk,.006,Math.min(U(a),U(b)),Math.max(U(a),U(b)));
   // lighter edges, markings, formation lights, sensor windows, doors, wicks
   for(const[a,b,w]of[[A0,A,.05],[A,B,.06],[f0,f1,.07],[H1,H2,.1]])avS(g,a,b,ed,0,1,0,w,.003);avS(g,A,B,ed,.02,.86,.96,1,.003);avS(g,f0,f1,ed,0,1,.94,1,.003);avS(g,H1,H2,ed,0,1,.93,1,.003);avS(g,A,B,M.ln,.86,.863,.06,.74,.004);
   avInsig(g,'us',avWingP(A,B,1.85,-2.3),.27,0x50575d);avInsig(g,'us',avSide(F,4.85,-14,s),.19,0x50575d);avNum(g,'HL',avFinP(f0,f1,1.35,-6.0,s),.4,dg);avNum(g,'5197',avFinP(f0,f1,.9,-5.85,s),.18,dg);avNum(g,'197',avSide(F,6.6,-10,s),.13,dg);
   F.b(g,5.25,5.95,fl,.006,s>0?352:182,s>0?358:188);avS(g,f0,f1,fl,.34,.6,.42,.45,.004);avS(g,A,B,fl,.25,.45,.3,.315,.004);avWick(g,M,A,B,[.5,.8,.97]);avWick(g,M,f0,f1,[.5,.9]);avWick(g,M,H1,H2,[.5,.9]);avProbe(g,F,M,6.7,s,.22);
   bk(6.02,6.16,10,22,M.gl);bk(2.9,3.02,28,38,M.gl);bk(1.1,1.5,38,46,M.ln);bk(.4,.9,38,46,M.ln);avHatch(g,F,M,-1.9,-1.1,Math.min(U(40),U(52)),Math.max(U(40),U(52)));avHatch(g,F,M,4.3,5.0,s>0?-34:200,s>0?-20:214);
   avZig(g,M,F,[[-3.0,U(30)],[-3.15,U(50)],[-3.0,U(70)],[-3.15,U(90)]]);avZig(g,M,F,[[2.5,U(64)],[1.6,U(72)],[.5,U(74)]]);}}
 // gun in the left shoulder, sensor under the nose, nozzle with saw teeth
 waC(()=>avFus([[2.5,.03,.03,.6,1.0,2],[1.9,.13,.12,.6,1.02,2],[.4,.13,.12,.62,1.02,2],[-.5,.03,.03,.66,1.0,2]],14).t(g,sk));if(hi)F.b(g,2.3,2.34,M.ln,.006,38,50);
 avL(g,[avQ(5.72,.05,.16,-.64,-.5),avQ(6.05,.16,.22,-.76,-.48),avQ(6.4,.1,.17,-.68,-.42),avQ(6.66,.02,.08,-.52,-.38)],hi?M.gl:M.bk);if(hi)for(const s of[-1,1])avBar(g,[s*.17,-.75,6.04],[s*.11,-.67,6.4],.01,ed);
 avNoz(g,M,.64,.44,.74,0,-.03,-5.44,dm('metal',0x4b4d52),{saw:1,n:15});
 if(hi){F.l(g,[2.44,-.9],M.ln,0,180);const Q=[];for(let k=0;k<=24;k++)Q.push([k%2?6.72:6.56,k*15]);avZig(g,M,F,Q);for(let k=0;k<15;k++){const a=k*.41888;avBar(g,[Math.cos(a)*.66,Math.sin(a)*.66-.03,-5.46],[Math.cos(a+.2)*.655,Math.sin(a+.2)*.655-.03,-5.62],.02,M.mt);}
  avBar(g,[0,.9,2.9],[0,1.16,1.5],.05,sk);avHatch(g,F,M,-.25,.65,84,96);for(const x of[-1,1])avBar(g,[x*.2,1.1,1.3],[x*.1,1.09,.7],.008,M.ln);avAnt(g,M,0,-.9,-.6,-.14,M.ln);avLamp(g,0,.965,-2.6,0x8a2020,.035);}
 F.b(g,-4.6,-4.2,M.tm,lo?.12:.014,48,132);const gear=avGear(g,t,lo,[1.9,[4.6,-.55,.28,1],[1.55,-1.0,-.5,.42,1]]);
 return{g,gear,gy:1.9,mz:[mz(g,1.02,.62,2.6),mz(g,2.5,-.4,0),mz(g,0,-.95,0)],canopy:M.can,panel:[.96,0,1.25,.7],camo:[0x555c63,0x5f666d],camoScale:.2,dust:0};};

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
