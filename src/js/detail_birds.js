'use strict';
// Detailed models of birds.js: F-22A, SR-71A, CH-47F. Used by the Godot version only. Helpers: detail_air.js (av...), detail_wings_a.js (wa...), detail_fleet.js (avGear). Real metres. Every name here starts with bi.

// ---------------- F-22A Raptor ---------------- 18.9 m long, 13.56 m wide, 5.08 m high; all weapons inside
DETAIL.us.f22=(t,lo)=>{const M=avI(t,lo,{pt:0x6c757c,lt:0x8b949a,ln:0x474e54,gl:0x3a3019,cg:0x5e4a1e,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const ed=dm('skin',0x868f95),dg=dm('skin',0x50585e),nz=dm('plain',0x43474a);
 const F=avFus([[9.46,.02,.02,-.14,0,2],[8.9,.22,.18,-.12,0,2],[7.9,.5,.4,-.04,0,2.05],[6.6,.8,.62,.06,0,2.1],[5.2,1.0,.78,.1,0,2.4],[3.4,1.2,.84,.08,0,2.8],[1.4,1.42,.84,.05,0,3.2],[-1.8,1.5,.78,.02,0,3.6],[-4.6,1.4,.66,0,0,3.6],[-6.5,1.28,.52,0,0,3.6]],36);F.t(g,sk,-12,192);F.t(g,lt,192,348);
 avCan(g,M,3.3,7.35,.56,.82,.5,{k:.52,F,fr:[],seats:[5.45],hud:1,helmet:0x3a3d40,suit:0x4c5340});waC(()=>{avFus([[3.8,.54,.42,.66,0,2.4],[2.6,.62,.36,.62,0,2.6],[.4,.6,.24,.62,0,2.8],[-3,.36,.12,.62,0,2.8]],22).t(g,sk);});
 for(const s of[-1,1]){
  // sharp edge of the nose, running back into the lip of the intake
  avS(g,[s*.1,-.1,9.2,8.6,.05],[s*.86,.0,6.5,5.2,.1],sk);avS(g,[s*.86,.0,6.5,4.0,.1],[s*1.2,.06,5.0,4.0,.08],sk);
  const P=(z,a,b,c)=>avSec(s,z,[[.8,b],[a*.86,b*.92],[a,.06],[a*.82,-c*.94],[.8,-c]]);
  avDuct(g,[P(-6.6,1.66,.42,.42),P(-4,1.98,.6,.62),P(-.5,2.05,.68,.74),P(2.2,1.95,.7,.78),avSec(s,4.5,[[.98,.68],[1.5,.6],[1.74,.08],[1.42,-.62],[.98,-.72]],[.5,.1,-.42,-.15,.35])],sk,M.bk,.88,1.1);if(hi)avC(g,.05,1.2,1.1,lt,s*1.05,-.02,4.3,.02);
  // clipped diamond wing
  const A=[s*1.9,.12,2.5,-5.0,.42],B=[s*6.42,.06,-1.75,-3.72,.12],C=[s*6.78,.05,-2.35,-3.5,.05];avW(g,M,A,B,sk,{tm:[.6,.72],fl:[.06,.96,.8],cut:[.06,.52,.96],sl:.09});avS(g,B,C,sk);
  // leaning fins, boom beside the nozzle, tailplane
  const f0=[s*1.78,.45,-2.9,-6.95,.26],f1=[s*3.02,2.92,-5.55,-7.35,.08];avW(g,M,f0,f1,sk,{tm:[.72,.9],fl:[.1,.9,.72]});
  avL(g,[[-8.5,.06,.05],[-7.4,.26,.16],[-4.6,.36,.34]].map(([z,w,h])=>[[s*(1.68+w),.0,z],[s*1.68,h,z],[s*(1.68-w),.0,z],[s*1.68,-h,z]]),sk);
  const H=[s*1.95,.0,-5.9,-8.6,.2],K=[s*4.4,.0,-7.95,-9.35,.06];avW(g,M,H,K,sk);
  // flat nozzle: two wedges with sawtooth ends that swing up and down
  for(const v of[-1,1]){avL(g,[[[s*.72+.5,v*.13,-8.55],[s*.72-.5,v*.13,-8.55],[s*.72-.5,v*.17,-8.55],[s*.72+.5,v*.17,-8.55]],[[s*.72+.6,v*.24,-7.3],[s*.72-.6,v*.24,-7.3],[s*.72-.6,v*.42,-7.3],[s*.72+.6,v*.42,-7.3]],[[s*.72+.62,v*.3,-6.3],[s*.72-.62,v*.3,-6.3],[s*.72-.62,v*.5,-6.3],[s*.72+.62,v*.5,-6.3]]],nz);
   if(hi)avTri(g,[[[s*.72-.5,v*.15,-8.54],[s*.72,v*.12,-8.95],[s*.72+.5,v*.15,-8.54]]],M.st,()=>[0,v,0]);}
  avC(g,1.1,.42,.05,M.bk,s*.72,0,-7.0,.01);for(const e of[-1,1])avL(g,[[[s*.72+e*.56,-.13,-8.1],[s*.72+e*.62,-.13,-8.1],[s*.72+e*.62,.13,-8.1],[s*.72+e*.56,.13,-8.1]],[[s*.72+e*.56,-.42,-6.4],[s*.72+e*.64,-.42,-6.4],[s*.72+e*.64,.42,-6.4],[s*.72+e*.56,.42,-6.4]]],dg);
  if(avFI){waEdge(g,A,B,ed,.03,.965);avS(g,f0,f1,ed,0,1,0,.05,.003);avS(g,f0,f1,ed,0,1,.94,1,.003);avS(g,H,K,ed,0,1,0,.06,.003);avS(g,H,K,ed,0,1,.94,1,.003);
   avInsig(g,'us',avWingP(A,B,1.9,-2.0),.36,0x4a5258);avInsig(g,'us',avSide(F,3.0,-24,s),.2,0x4a5258);avNum(g,'FF',avFinP(f0,f1,1.75,-6.3,s),.42,dg);avNum(g,'09181',avFinP(f0,f1,1.2,-5.9,s),.18,dg);avNum(g,'181',avSide(F,7.6,-2,s),.15,dg);
   const fl=dm('plain',0xa9ad7c);F.b(g,7.5,8.1,fl,.006,s>0?6:169,s>0?11:174);avS(g,f0,f1,fl,.34,.6,.4,.44,.004);avWick(g,M,A,B,[.6,.8,.95]);avWick(g,M,f0,f1,[.5,.9]);avProbe(g,F,M,8.4,s,.3);avLamp(g,s*6.74,.06,-2.5,s>0?0x8a2020:0x1f7a3a);
   // side bay for the Sidewinder, large bay below
   const q=(z,y)=>[s*(1.72+.012-Math.abs(y+.32)*.5),y,z];avBar(g,q(2.6,-.12),q(-1.2,-.12),.008,M.ln);avBar(g,q(2.6,-.52),q(-1.2,-.52),.008,M.ln);
   for(const f of[.22,.42,.62])avS(g,A,B,M.ln,f,f+.003,.09,.8,.004);}
  if(hi){avZig(g,M,F,[[2.6,270+s*4],[2.3,270+s*18],[2.6,270+s*34],[-1.8,270+s*34],[-2.1,270+s*18],[-1.8,270+s*4],[2.6,270+s*4]]);}}
 avL(g,[[[.1,-.2,-7.9],[-.1,-.2,-7.9],[-.1,.2,-7.9],[.1,.2,-7.9]],[[.14,-.46,-6.2],[-.14,-.46,-6.2],[-.14,.46,-6.2],[.14,.46,-6.2]]],sk);
 // door over the gun in the right shoulder, sensors, refuelling door
 if(hi){avC(g,.34,.02,.9,M.ln,-1.45,.74,1.6,.004);F.b(g,7.95,8.15,M.gl,.008,60,120);F.l(g,[8.75,7.45],ed);avAnt(g,M,0,-.78,3.6,-.16,M.ln);avHatch(g,F,M,-2.6,-1.7,80,100);avLamp(g,0,.8,-3.2,0x8a2020,.04);avZig(g,M,F,[[7.9,0],[7.6,30],[7.9,60],[7.6,90],[7.9,120],[7.6,150],[7.9,180]]);}
 const gear=avGear(g,t,lo,[2.0,[5.2,-.6,.27,1],[1.55,-1.7,-.5,.42,1]]);
 return{g,gear,gy:2.0,mz:[mz(g,-1.45,.7,2.4),mz(g,0,-1,.6),mz(g,1.9,-.5,1),mz(g,-1.9,-.5,1)],canopy:M.can,panel:[1,0,1.2,.75],camo:[0x565f66,0x7c858b],camoScale:.22,dust:0};};

// ---------------- SR-71A Blackbird ---------------- 32.7 m long, 16.9 m wide, 5.6 m high; titanium painted black
DETAIL.us.sr71=(t,lo)=>{const M=avI(t,lo,{sk:0x1b1e23,lt:0x1b1e23,ln:0x32373d,gl:0x3b4650,cg:0x39434c,fine:1}),g=M.root,hi=M.hi,sk=M.sk;const rd=dm('plain',0x7d2a24),wh=dm('plain',0xa9aca8),ti=dm('metal',0x4d4c49);
 const F=avFus([[16.3,.02,.02,-.02,0,2],[15.4,.2,.15,0,0,2],[13.8,.5,.4,.04,0,2],[12.2,.7,.62,.08,0,2],[10,.8,.8,.1,0,2],[6,.84,.84,.08,0,2],[0,.84,.84,.06,0,2],[-6,.82,.8,.06,0,2],[-10.5,.62,.6,.1,0,2],[-13.4,.38,.36,.14,0,2],[-15.6,.14,.14,.2,0,2],[-16.4,.03,.03,.22,0,2]],36);F.t(g,sk);
 // the flat edges along the body: a thin lens that grows from the nose into the wing
 const C=avFus([[16.32,.03,.02,-.04,0,1.3],[15.2,.42,.12,-.06,0,1.25],[13.4,.98,.24,-.1,0,1.2],[11,1.42,.34,-.12,0,1.2],[7,1.62,.4,-.14,0,1.2],[1,1.7,.42,-.12,0,1.2],[-2,1.95,.4,-.08,0,1.2],[-6,2.0,.34,-.04,0,1.3]],avLO?8:28);C.t(g,sk);
 // two cockpits: glass in front, small side windows behind
 avCan(g,M,11.05,13.35,.42,.52,.6,{k:.5,F,fr:[12.4],seats:[11.95],helmet:0xc9c2a8,suit:0xb59a3a});
 const R=avFus([[11.2,.4,.42,.66,0,2.2],[10.3,.44,.54,.66,0,2.3],[9.3,.44,.5,.66,0,2.3],[7.6,.36,.34,.64,0,2.4],[4,.2,.16,.72,0,2.4],[0,.08,.06,.8,0,2]],22);R.t(g,sk);for(const[a,b]of[[18,56],[124,162]])R.b(g,9.75,10.7,M.gl,.012,a,b);
 for(const s of[-1,1]){
  // delta wing, rounded tips
  const A=[s*.2,-.02,2.65,-13.35,.5],N=[s*4.8,-.02,-5.55,-13.05,.36],B=[s*7.7,-.02,-10.55,-12.95,.12],T=[s*8.47,-.02,-12.05,-12.9,.04];avW(g,M,A,N,sk,{fl:[.24,.7,.9]});avW(g,M,N,B,sk,{fl:[.34,.98,.8],cut:[.34,.98]});avS(g,B,T,sk);
  // engine: spike, intake, long nacelle, wide nozzle with its petals
  const x=s*4.8,E=(p,m,seg)=>avRev(g,p,m,x,0,0,seg||32);E([[.86,-13.1],[.96,-11.6],[1.0,-9],[.98,-5.5],[.9,-3],[.82,-1.6],[.78,-1.6],[.76,-2.2]],sk);E([[.42,-3.4],[.52,-1.9],[.34,-1.1],[0,.05]],sk);cyl(g,.76,.76,.03,M.bk,x,0,-2.3,'z',avN(24,8));
  avNoz(g,M,.88,.72,1.5,x,0,-13.0,ti,{n:16});if(hi){for(const z of[-3.6,-6.4,-11.4])avRev(g,[[1.0,z-.01],[1.006,z],[1.0,z+.01]].map(q=>[q[0]*(z>-4?.94:1),q[1]]),M.ln,x,0,0,32);for(let k=0;k<12;k++){const a=k*Math.PI/6;avC(g,.2,.02,.34,M.bk,x+Math.cos(a)*.985,Math.sin(a)*.985,-4.7,.004).rotation.z=a+Math.PI/2;}}
  // all-moving fin on the nacelle, leaning in
  const f0=[s*4.8,.9,-8.3,-12.6,.3],f1=[s*4.12,3.35,-10.7,-12.75,.1];avL(g,[[-12.7,.06],[-12,.2],[-9,.2],[-7.8,.04]].map(([z,w])=>[[x+w,.8,z],[x-w,.8,z],[x-w*.7,1.02,z],[x+w*.7,1.02,z]]),sk);avW(g,M,f0,f1,sk,{tm:[.76,.92]});avS(g,[x,-.9,-10.6,-12.4,.08],[x,-1.25,-11.4,-12.4,.05],sk);
  if(avFI){avNum(g,'17972',avFinP(f0,f1,1.3,-11.5,s),.34,rd,.006);avInsig(g,'us',avWingP(N,B,1.3,-10.9),.5,0x7a2c28);avNum(g,'972',avSide(F,14.0,24,s),.16,rd);
   // red lines where nobody may step, wicks, lights, star tracker window
   avS(g,A,N,rd,.38,.78,.3,.302,.004);avS(g,A,N,rd,.38,.383,.3,.86,.004);avS(g,N,B,rd,.36,.95,.3,.304,.004);avWick(g,M,N,B,[.5,.7,.95]);avLamp(g,s*8.4,0,-12.2,s>0?0x8a2020:0x1f7a3a);
   for(const[z0,z1]of[[5.2,8.4],[1.2,4.6]])avBar(g,[s*.95,-.42,z0],[s*.95,-.42,z1],.008,M.ln);avHatch(g,F,M,3,5,s>0?40:120,s>0?60:140);}}
 if(hi){F.l(g,[14.2,8.4,2.4,-4,-9],M.ln);cyl(g,.2,.2,.02,M.gl,0,.915,7.4,'y',18);avBar(g,[0,-.02,16.25],[0,-.02,17.4],.022,wh);avAnt(g,M,0,-.78,4.2,-.2,M.ln);avBar(g,[.06,.2,-16.3],[.06,.2,-16.75],.05,M.st,1);F.b(g,6.1,6.14,rd,.006,30,150);F.b(g,1.6,1.64,rd,.006,30,150);}
 const gear=avGear(g,t,lo,[2.55,[8.8,-.7,.32,1],[2.55,-5.0,-.3,.36,1]]);if(!lo)for(const s of[-1,1])for(const e of[-.42,.42])avWheel(gear,M,s*2.55+e,-2.19,-5.0,.36,.26);
 return{g,gear,gy:2.55,mz:[],canopy:M.can,panel:[1.4,0,.7,.6],dust:0};};

// ---------------- CH-47F Chinook ---------------- body 15.5 m, two rotors of 18.3 m that turn against each other, 30 m over everything
DETAIL.us.ch47=(t,lo)=>{const M=avI(t,lo,{sk:0x434a39,ln:0x2a2f26}),g=M.root,hi=M.hi,sk=M.sk;
 const F=avFus([[7.75,.2,.2,-.5,0,2.4],[7.5,.62,.52,-.42,0,2.6],[7.0,.98,.86,-.26,0,3],[6.2,1.2,1.14,-.1,0,3.8],[5.2,1.32,1.25,0,0,5.5],[4,1.36,1.27,0,0,7],[-4.4,1.36,1.27,0,0,7],[-5.8,1.34,1.04,.24,0,6],[-7.2,1.28,.76,.54,0,5.5],[-7.75,1.2,.62,.68,0,5]],36);F.t(g,sk);
 // cockpit glass: windscreen, side and chin windows
 for(const[a,b]of[[36,64],[68,112],[116,144]])F.b(g,6.3,7.12,M.gl,.014,a,b);for(const[a,b]of[[4,32],[148,176]]){F.b(g,6.3,7.0,M.gl,.014,a,b);F.b(g,5.42,6.18,M.gl,.014,a,b);}for(const[a,b]of[[-58,-26],[206,238]])F.b(g,6.55,7.3,M.gl,.014,a,b);
 // front pylon, drive shaft tunnel, tall rear pylon
 avFus([[7.3,.12,.08,1.02,0,2.4],[6.9,.4,.4,1.2,0,2.6],[6.1,.56,.72,1.34,0,3],[5.1,.56,.7,1.36,0,3],[4.1,.42,.42,1.36,0,3],[3.4,.3,.26,1.36,0,3]],26).t(g,sk);avFus([[3.6,.3,.24,1.36,0,4],[-4.4,.3,.24,1.36,0,4]],20).t(g,sk);
 avS(g,[0,1.0,-3.4,-8.0,1.5],[0,2.35,-4.2,-7.9,1.3],sk);avS(g,[0,2.35,-4.2,-7.9,1.3],[0,3.35,-5.1,-7.3,.9],sk);avS(g,[0,2.35,-4.2,-7.9,1.3],[0,3.35,-5.1,-7.3,.9],M.tm,.3,.62,0,1,.014);if(hi){for(const y of[1.7,2.3])box(g,1.0,.03,.5,M.bk,0,y,-7.55);for(const s of[-1,1])for(let k=0;k<4;k++)box(g,.02,.05,.8,M.bk,s*.68,1.75+k*.14,-6.3);}
 for(const s of[-1,1]){
  // engine pod with its round dust screen and turned exhaust
  avRev(g,[[.36,-1.6],[.44,-1.1],[.46,.4],[.4,.95],[.33,1.05]],sk,s*1.42,1.62,-5.6,20);avRev(g,[[.33,0],[.42,.18],[.4,.48],[.24,.7],[0,.78]],M.dk,s*1.42,1.62,-4.6,18);const e=grp(g,s*1.46,1.64,-7.3);e.rotation.y=-s*.28;cyl(e,.36,.3,.7,M.bn,0,0,0,'z',avN(14,6));cyl(e,.3,.3,.02,M.bk,0,0,-.36,'z',avN(14,6));avBar(g,[s*.5,1.5,-5.4],[s*1.1,1.6,-5.4],.16,sk,1);
  // fuel tanks along the sides, wheels
  avFus([[4.5,.08,.16,-.78,s*1.5,3],[4.0,.38,.4,-.78,s*1.5,3.4],[-4.6,.38,.4,-.78,s*1.5,3.4],[-5.3,.1,.18,-.72,s*1.5,3]],20).t(g,sk);
  for(const a of lo?[0]:[-.17,.17])avWheel(g,M,s*1.62+a,-1.36,3.7,.34,.22);avBar(g,[s*1.62,-.9,3.6],[s*1.62,-1.36,3.7],.07,M.st,1);avWheel(g,M,s*1.72,-1.36,-3.9,.34,.24);avBar(g,[s*1.72,-.9,-3.75],[s*1.72,-1.36,-3.9],.07,M.st,1);
  // round cabin windows, seams of the tanks, lights, exhaust stain
  for(let i=0;i<(lo?2:5);i++){const z=3.0-i*1.35*(lo?3:1);cyl(g,.21,.21,.05,M.gl,s*1.352,.36,z,'x',avN(16,6));if(hi)cyl(g,.26,.26,.03,M.ln,s*1.35,.36,z,'x',16);}
  if(hi){for(const z of[2.6,.8,-1.0,-2.8])box(g,.02,.7,.03,M.ln,s*1.885,-.78,z);avLamp(g,s*1.4,.7,4.6,s>0?0x8a2020:0x1f7a3a,.06);avC(g,.12,.3,.34,M.dk,s*1.4,.62,-3.4,.02);avC(g,.16,.26,.3,M.ol,s*1.38,.2,-6.2,.02);avBar(g,[s*.5,.86,6.9],[s*.62,1.4,6.0],.018,M.dk);avAnt(g,M,s*.7,1.25,-1.6,.34);}}
 // crew door on the right behind the cockpit, loading ramp, hooks below, winch
 if(hi){for(const z of[5.05,4.15])box(g,.03,1.7,.03,M.ln,-1.355,-.12,z);box(g,.03,.03,.9,M.ln,-1.36,.72,4.6);F.l(g,[5.35,3.4,.2,-3.2,-5.4],M.ln);box(g,2.1,.03,.03,M.ln,0,-.62,-6.15);for(const s of[-1,1])avBar(g,[s*1.06,-1.05,-4.9],[s*1.02,.12,-7.76],.022,M.ln);for(const z of[3,0,-3])avC(g,.12,.18,.2,M.mt,0,-1.34,z,.02);avBar(g,[-1.38,1.0,4.9],[-1.7,1.05,4.6],.05,M.mt,1);avBall(g,M,.2,0,-.98,7.0);avAnt(g,M,0,1.6,-.6,.3);avAnt(g,M,0,1.6,1.8,.22);avAnt(g,M,0,-1.27,1.2,-.26);avBar(g,[.2,-.6,7.7],[.2,-.6,8.5],.02,M.dk);avBar(g,[-.2,-.6,7.7],[-.2,-.6,8.5],.02,M.dk);}
 avHeliTeam(g,M,F,-3.7,.7);
 cyl(g,.24,.2,.6,M.mt,0,2.12,5.97,'y',avN(14,6));cyl(g,.24,.22,.6,M.mt,0,3.45,-5.97,'y',avN(14,6));
 const o={damp:1,dr:.26},rotor=avRotor(g,M,0,2.45,5.97,18.29,3,.81,o),rotor2=avRotor(g,M,0,3.85,-5.97,18.29,3,.81,{...o,off:Math.PI/3});
 const G=avDoorGun(g,M,-1.5,.12,4.6,1.3,6);return{g,turret:G.turret,pivot:G.pivot,rotor,rotor2,mz:[G.m],maxE:.6,dust:.15};};
