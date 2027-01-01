'use strict';
// Detailed models: attack planes, fighters and supersonic bombers, first half (the other half is detail_wings_b.js).
// Types and simple models are in wings.js, helpers av* in detail_air.js, ca* in detail_cargo.js. Every name here starts with wa.

// ---------------- shared parts ----------------
// draws less fine: for bodies that are partly hidden
const waC=f=>{const a=avFI;avFI=false;f();avFI=a;};
// smooth hollow duct through rings like those of avFus; the mouth is dark. o.sl = metres the lip moves forward per metre of height, o.sx = the same per metre to the left
function waDuct(p,M,R,m,o={}){const L=avFine(R),n=avLO?8:avFI?32:24,q1=L[L.length-1],u=o.run||1.6;const ring=(q,k,dz)=>{const f=Math.max(0,1-(q1[0]-q[0])/u),P=[];for(let j=0;j<n;j++){const a=(j+.5)/n*Math.PI*2,e=2/q[5],c=Math.cos(a),s=Math.sin(a),x=Math.sign(c)*Math.pow(Math.abs(c),e)*q[1]*k,y=Math.sign(s)*Math.pow(Math.abs(s),e)*q[2]*k;P.push([q[4]+x,q[3]+y,q[0]+dz+f*(y*(o.sl||0)+x*(o.sx||0))]);}return P;};
 avL(p,L.map(q=>ring(q,1,0)),m,{smooth:true,c1:false});const k=o.k||.9,i=ring(q1,k,.02);avL(p,[ring(q1,1,0),i],o.lip||m,{c0:false,c1:false});avL(p,[i,ring(q1,k*.95,-(o.deep||1))],M.bk,{c0:false});}
// markings on big aircraft: a little further off the skin
const waUp=(P,k=3)=>(u,v,e)=>P(u,v,e*k);
// lighter missile than avMs: a few planes carry a dozen of them
function waMs(p,M,r,l,x,y,z,m,o){if(avLO){avMs(p,M,r,l,x,y,z,m,o);return;}avRev(p,[[0,-l/2],[r*.85,-l/2],[r,-l/2+.06],[r,l/2-r*3.4],[r*.66,l/2-r*1.1],[0,l/2]],m,x,y,z,8);avRev(p,[[r*.79,l/2-r*1.6],[r*.68,l/2-r*1.05],[0,l/2+.02]],o.nose,x,y,z,8);for(const[at,sp,ch]of o.f)for(const a of[.785,-.785]){const b=box(p,r*sp*2,.014,ch,m,x,y,z+at*l);b.rotation.z=a;}if(o.band)cyl(p,r*1.03,r*1.03,.05,o.band,x,y,z+l*.2,'z',8);}
// guided bomb with strakes and a tail kit, Maverick, Sidewinder, AMRAAM: x,y,z of the middle
function waJdam(g,M,r,l,x,y,z,m){avBomb(g,M,r,l,x,y,z,m);if(avLO)return;cyl(g,r*.8,r*.62,l*.3,M.ln,x,y,z-l*.36,'z',12);for(const a of[.785,-.785]){const b=box(g,r*3.1,.016,l*.13,M.ln,x,y,z-l*.44);b.rotation.z=a;}for(const s of[-1,1])avS(g,[x+s*r*.8,y,z+l*.2,z-l*.2,.02],[x+s*r*1.35,y,z+l*.1,z-l*.2,.012],m);}
const waMav=(g,M,x,y,z)=>{waMs(g,M,.152,2.45,x,y,z,M.wh,{f:[[-.27,2.35,.75],[-.43,2.1,.2]],nose:M.gl});};
const waSide=(g,M,x,y,z,m)=>waMs(g,M,.066,2.95,x,y,z,m||M.wh,{f:[[-.43,3.1,.45],[.33,2.6,.24]],nose:M.dk,band:M.yl});
const waAmr=(g,M,x,y,z,m)=>waMs(g,M,.09,3.62,x,y,z,m||M.wh,{f:[[-.44,2.5,.34],[.05,2.4,.32]],nose:M.lt,band:M.yl});
// both faces of a coloured strip along the front (and rear) edge of a wing
const waEdge=(g,A,B,m,c=.035,r=.96)=>{avS(g,A,B,m,0,1,0,c,.003);if(r<1)avS(g,A,B,m,0,1,r,1,.003);};

// ---------------- F-16C Fighting Falcon ----------------
DETAIL.us.lfgt=(t,lo)=>{const M=avI(t,lo,{pt:0x69727a,lt:0x959da2,ln:0x454d53,gl:0x2c281c,cg:0x4e4326,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const dg=dm('skin',0x4c555b),nose=dm('skin',0x80898e);
 const F=avFus([[7.42,.02,.02,-.2,0,2],[7.0,.13,.13,-.19,0,2],[6.3,.28,.28,-.15,0,2],[5.6,.4,.4,-.1,0,2],[4.6,.55,.52,-.03,0,2.1],[3.2,.68,.6,.03,0,2.3],[1.4,.8,.62,.05,0,2.6],[-1,.86,.66,.02,0,2.9],[-3.2,.82,.68,0,0,2.6],[-5,.7,.67,0,0,2.2],[-6.15,.62,.62,0,0,2]],34);
 F.t(g,sk,-12,192);F.t(g,lt,192,348);F.b(g,5.55,7.41,nose,.004);
 // intake under the cockpit with its splitter, duct running back into the belly
 waDuct(g,M,[[2.75,.7,.31,-1.0,0,2.7],[1.6,.74,.38,-.95,0,2.7],[0,.8,.5,-.76,0,2.6],[-2,.76,.55,-.52,0,2.4],[-4,.62,.5,-.25,0,2.2],[-5.2,.45,.4,-.1,0,2]],lt,{sl:.5,deep:1.5,k:.92});avL(g,[avQ(.4,.4,.4,-.7,-.5),avQ(2.1,.3,.34,-.69,-.5),avQ(2.75,.03,.04,-.68,-.5)],lt);
 avCan(g,M,.55,5.02,.5,.88,.4,{k:.54,F,fr:[1.95],seats:[3.35],hud:1,helmet:0x3a3d40,suit:0x4c5340});
 // spine from the canopy to the fin, parachute housing at its foot
 waC(()=>{avFus([[2.0,.36,.3,.58,0,2.2],[1.2,.44,.4,.56,0,2.3],[-.4,.42,.38,.56,0,2.4],[-2.4,.3,.3,.58,0,2.4],[-4,.2,.24,.62,0,2.4],[-6.0,.17,.22,.7,0,2.6],[-6.75,.13,.16,.74,0,2.4]],24).t(g,sk);});if(hi)cyl(g,.09,.09,.03,M.dk,0,.74,-6.76,'z',12);
 const f0=[0,.7,-2.5,-6.3,.24],f1=[0,3.12,-5.2,-6.85,.08];avW(g,M,f0,f1,sk,{tm:[.8,.93],fl:[.1,.74,.74]});avS(g,[0,.7,-1.2,-4,.12],[0,1.18,-3.0,-4,.08],sk);
 for(const s of[-1,1]){
  // strake growing out of the nose, wing blended into the body, flat shelf beside the engine
  avS(g,[s*.45,.04,3.7,-3.6,.2],[s*.86,.03,2.35,-3.6,.18],sk);avS(g,[s*.86,.03,2.35,-3.6,.18],[s*1.2,.02,1.1,-3.7,.16],sk);avS(g,[s*1.2,.02,1.1,-3.7,.16],[s*1.52,.01,-.44,-3.8,.15],sk);avS(g,[s*.5,.02,1.2,-4.6,.56],[s*1.35,.01,.2,-4.3,.22],sk);
  const A=[s*.95,0,.04,-4.2,.22],B=[s*4.66,0,-3.08,-4.18,.06];avW(g,M,A,B,sk,{tm:[.62,.76],fl:[.12,.74,.79],cut:[.12,.74],sl:.12});
  waC(()=>{avFus([[-2.8,.2,.1,0,s*.86,3],[-4.2,.3,.15,0,s*.88,3.4],[-6.1,.26,.13,0,s*.9,3.4],[-6.9,.2,.05,0,s*.9,3]],16).t(g,sk);});if(hi)for(const u of[-1,1])avS(g,[s*.72,u*.145,-5.9,-6.8,.02],[s*1.1,u*.13,-5.9,-6.8,.02],M.ln,0,1,0,.02,.004);
  // tailplanes hang down a little, fins under the tail
  const H=[s*1.1,-.02,-4.95,-7.1,.16],K=[s*2.79,-.3,-6.3,-7.3,.05];avW(g,M,H,K,sk);avS(g,[s*.42,-.5,-3.3,-4.8,.08],[s*.78,-1.22,-3.9,-4.75,.04],lt);
  // rail with a Sidewinder on the wing tip; AMRAAM, guided bomb, pylons
  avC(g,.09,.1,2.4,sk,s*4.71,0,-3.25);waSide(g,M,s*4.84,0,-3.0);avPy(g,sk,s*3.75,-.04,-.3,-3.0,1.7,.09);waAmr(g,M,s*3.75,-.42,-2.75);avPy(g,sk,s*2.6,-.05,-.42,-2.4,2.5,.12);waJdam(g,M,.19,3.0,s*2.6,-.64,-2.1,M.ol);
  if(avFI){waEdge(g,A,B,dg,.03,1);avS(g,f0,f1,dg,0,1,0,.05,.003);avInsig(g,'us',avWingP(A,B,1.45,-2.5),.36,0x4c545a);avInsig(g,'us',avSide(F,-.9,14,s),.22,0x4c545a);avNum(g,'AF',avFinP(f0,f1,1.45,-5.75,s),.42,dg);avNum(g,'86301',avFinP(f0,f1,.95,-5.35,s),.18,dg);avNum(g,'301',avSide(F,5.1,-4,s),.15,dg);
   const fl=dm('plain',0xa9ad7c);F.b(g,3.7,4.3,fl,.006,s>0?-24:200,s>0?-20:204);avS(g,f0,f1,fl,.55,.72,.4,.44,.004);avWick(g,M,A,B,[.5,.75,.95]);avWick(g,M,f0,f1,[.6,.8,.95]);avWick(g,M,H,K,[.6,.9]);avProbe(g,F,M,6.4,s,.3);
   for(const[z,w]of[[-1.2,1.2],[-2.9,1.1],[-4.5,.9]])avHatch(g,F,M,z,z+w,s>0?28:136,s>0?44:152);avHatch(g,F,M,5.1,5.6,s>0?-6:160,s>0?20:186);avLamp(g,s*4.72,.07,-2.0,s>0?0x8a2020:0x1f7a3a);avLamp(g,s*.72,-1.1,2.3,s>0?0x8a2020:0x1f7a3a,.04);
   for(const f of[.2,.42,.62])avS(g,A,B,M.ln,f,f+.004,.12,.79,.004);avBar(g,[s*.6,-.72,-2.2],[s*.55,-.6,-4.4],.012,M.ln);}}
 // gun port on the left strake, slots round it, targeting pod beside the intake, centreline tank, radar warning bumps
 avFus([[2.9,.05,.05,.3,.72,2],[2.4,.09,.1,.3,.76,2],[.9,.05,.05,.34,.78,2]],10).t(g,sk);if(hi){avC(g,.05,.1,.5,M.bk,.8,.3,2.45,.01);for(let k=0;k<4;k++)avC(g,.03,.12,.03,M.bk,.79,.36,1.9-k*.12,.004);}
 avFus([[2.3,.1,.1,-1.22,-.86,2],[2.0,.16,.16,-1.22,-.86,2],[.4,.16,.16,-1.2,-.86,2],[0,.05,.05,-1.18,-.86,2]],14).t(g,lt);if(hi){avC(g,.2,.17,.12,M.gl,-.86,-1.22,2.28,.05);avBar(g,[-.8,-1.05,1.2],[-.68,-.95,1.2],.05,lt);}
 avPy(g,lt,0,-1.1,-1.4,-.9,2.2,.14);avTank(g,M,.33,5.2,0,-1.62,-.7,lt);if(hi)for(const a of[.785,-.785]){const b=box(g,.95,.02,.5,lt,0,-1.62,-2.8);b.rotation.z=a;}
 avNoz(g,M,.62,.47,1.0,0,0,-6.1,M.bn,{n:16,two:M.st});
 if(hi){avBar(g,[0,-.2,7.4],[0,-.2,7.64],.014,M.st,1);F.l(g,[5.54,1.0,-1.9,-4.6,-5.5],M.ln);avAnt(g,M,0,.98,-.6,.22,M.ln);avAnt(g,M,0,-1.28,1.9,-.18,M.ln);avAnt(g,M,0,-.32,5.9,-.14,M.ln);for(let k=0;k<4;k++)avC(g,.02,.09,.2,M.ln,-.15+k*.1,.36+(k%3?.02:0),5.15,.004);F.b(g,.2,.7,M.bk,.004,84,96);avHatch(g,F,M,-.6,.1,82,98);avLamp(g,0,3.1,-6.7,0xb0b4b0,.04);avFus([[-6.5,.05,.05,2.72,0,2],[-7.0,.06,.07,2.72,0,2]],8).t(g,sk);}
 return{g,mz:[mz(g,.8,.3,2.8),mz(g,4.84,0,-1.4),mz(g,2.6,-.64,-.6),mz(g,3.75,-.42,-.9)],canopy:M.can,panel:[.85,.5,.92,.8],camo:[0x5d666d,0x747d84],camoScale:.3,dust:0};};

// ---------------- A-10C Thunderbolt II ----------------
DETAIL.us.cas=(t,lo)=>{const M=avI(t,lo,{pt:0x7a8389,lt:0x99a1a6,ln:0x4e565c,gl:0x18262e,cg:0x22333a,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const dg=dm('skin',0x4f585e);
 const F=avFus([[7.5,.16,.18,-.34,0,2],[7.36,.29,.31,-.32,0,2],[6.9,.42,.46,-.24,0,2.1],[6.0,.53,.62,-.12,0,2.3],[4.8,.59,.76,-.04,0,2.6],[2.8,.62,.84,.02,0,3],[-1,.62,.82,.04,0,3.2],[-3.6,.56,.64,.14,0,2.8],[-5.8,.4,.42,.3,0,2.4],[-7.3,.2,.24,.4,0,2.2],[-7.75,.05,.08,.42,0,2]],32);F.t(g,sk,-14,194);F.t(g,lt,194,346);
 // the seven-barrel gun reaches out of the nose, a little to the left of the middle
 cyl(g,.21,.2,.3,M.mt,.05,-.44,7.42,'z',avN(24,8));if(lo)cyl(g,.15,.15,.6,M.mt,.05,-.44,7.8,'z',7);else{for(let k=0;k<7;k++){const a=k*Math.PI*2/7,x=.05+Math.cos(a)*.105,y=-.44+Math.sin(a)*.105;cyl(g,.034,.034,.7,M.st,x,y,7.78,'z',10);cyl(g,.02,.02,.02,M.bk,x,y,8.13,'z',8);}for(const z of[7.66,8.0])cyl(g,.155,.155,.04,M.mt,.05,-.44,z,'z',20);cyl(g,.04,.04,.6,M.mt,.05,-.44,7.75,'z',8);F.b(g,6.7,7.49,dg,.004,200,340);}
 avCan(g,M,2.7,6.05,.5,.92,.42,{k:.56,F,fr:[5.05],seats:[4.35],hud:1,helmet:0x3a3d40,suit:0x4c5340});waC(()=>{avFus([[3.6,.3,.34,.6,0,2.2],[2.9,.44,.42,.56,0,2.4],[1.2,.42,.38,.54,0,2.6],[-1.6,.3,.26,.56,0,2.6],[-4.4,.12,.12,.62,0,2.4]],22).t(g,sk);});
 for(const s of[-1,1]){
  // straight wing: level middle part, outer part bent up, tips curled down
  const Z=[s*.4,-.42,1.95,-1.15,.5],A=[s*2.95,-.42,1.95,-1.15,.46],B=[s*8.35,.26,1.42,-.72,.26],C=[s*8.75,.02,1.1,-.68,.1];avW(g,M,Z,A,sk,{fl:[.12,.97,.74]});avW(g,M,A,B,sk,{tm:[.66,.76],fl:[.03,.97,.76],cut:[.03,.42,.45,.97]});avS(g,B,C,sk);
  // pods for the main wheels, the tyre shows below
  waC(()=>{avFus([[3.0,.04,.05,-.62,s*2.62,2],[2.6,.2,.22,-.64,s*2.62,2.2],[1.5,.29,.38,-.74,s*2.62,2.4],[-.2,.29,.38,-.76,s*2.62,2.4],[-1.0,.2,.26,-.68,s*2.62,2.2],[-1.6,.04,.05,-.6,s*2.62,2]],20).t(g,lt);});if(hi)cyl(g,.36,.36,.2,M.rb,s*2.62,-.84,-.35,'x',20);
  // round engine pods high on the rear body, tilted, with fan, core and pylon
  const q=grp(g,s*1.5,1.16,-2.75);q.rotation.x=.09;if(lo){avRev(q,[[.52,-1.75],[.74,-.4],[.77,1.1],[.64,1.75]],sk,0,0,0,20);cyl(q,.62,.62,.04,M.bk,0,0,1.76,'z',8);cyl(q,.5,.5,.04,M.bk,0,0,-1.76,'z',8);}
  else{avRev(q,[[.56,-1.5],[.66,-1.1],[.75,-.3],[.78,.6],[.77,1.2],[.71,1.62],[.655,1.72],[.6,1.68],[.57,1.4],[.58,.9]],sk,0,0,0,36);avRev(q,[[.71,1.625],[.655,1.725],[.6,1.685]],M.st,0,0,.004,36);cyl(q,.575,.575,.03,M.bk,0,0,.92,'z',30);avFan(q,M,.57,0,0,1.05,24);
   avRev(q,[[.55,-1.2],[.53,-1.5],[.56,-1.5]],M.dk,0,0,0,32);cyl(q,.55,.55,.02,M.bk,0,0,-1.15,'z',30);avRev(q,[[.28,-2.0],[.36,-1.7],[.42,-1.15]],M.bn,0,0,0,26);cyl(q,.27,.27,.02,M.bk,0,0,-1.94,'z',20);avRev(q,[[0,-2.2],[.1,-2.05],[.16,-1.9]],M.bn,0,0,0,14);for(const z of[-.6,.3,1.25])cyl(q,z<0?.735:.782,z<0?.735:.782,.016,M.ln,0,0,z,'z',36);avLamp(q,0,-.75,.2,0xb0b4b0,.04);}
  avS(g,[s*.35,.62,-1.4,-4.0,.3],[s*1.0,.98,-1.5,-3.9,.26],sk);
  // tailplane with the fins at its ends
  const H=[s*.1,.4,-5.65,-7.55,.24],K=[s*2.72,.4,-5.85,-7.55,.2],f0=[s*2.78,-.42,-5.85,-7.72,.1],f1=[s*2.78,.42,-5.6,-7.95,.19],f2=[s*2.78,2.18,-6.1,-8.0,.13],f3=[s*2.78,2.42,-6.5,-7.9,.07];avW(g,M,H,K,sk,{fl:[.12,.97,.66]});avS(g,f0,f1,sk);avW(g,M,f1,f2,sk,{tm:[.68,.9],fl:[.0,.98,.68]});avS(g,f2,f3,sk);
  // stores: three Mavericks, rocket pod, bomb, two Sidewinders on the left and a jammer pod on the right
  avPy(g,sk,s*3.75,-.42,-.78,.5,2.0,.12);for(const[a,b]of lo?[[0,-.3]]:[[0,-.5],[-.34,-.16],[.34,-.16]])waMav(g,M,s*3.75+a,-.82+b,.75);if(hi)avC(g,.3,.2,1.4,lt,s*3.75,-.86,.5,.04);
  avPy(g,sk,s*4.95,-.28,-.62,.5,1.6,.12);avPod(g,M,.21,1.9,s*4.95,-.84,.7,M.ol,7);avPy(g,sk,s*1.6,-.55,-.86,.4,1.8,.12);avBomb(g,M,.137,2.2,s*1.6,-1.0,.5,M.ol);
  avPy(g,sk,s*6.25,-.12,-.44,.4,1.3,.1);if(s>0)for(const a of[-.22,.22]){avC(g,.06,.07,1.7,sk,6.25+a*.6,-.44,.5);waSide(g,M,6.25+a,-.5,.8);}else waC(()=>{avFus([[2.0,.03,.04,-.68,-6.25,2],[1.7,.13,.17,-.68,-6.25,2.6],[-.9,.13,.17,-.68,-6.25,2.6],[-1.1,.05,.06,-.68,-6.25,2]],14).t(g,M.ol);});
  if(avFI){waEdge(g,A,B,dg,.03,1);avInsig(g,'us',avWingP(A,B,2.3,.35),.42,0x565f65);avInsig(g,'us',avSide(F,-3.6,4,s),.26,0x565f65);avNum(g,'AF',avFinP(f1,f2,.88,-7.05,s),.46,dg);avNum(g,'80221',avFinP(f1,f2,.35,-6.95,s),.2,dg);avNum(g,'221',avSide(F,6.35,-2,s),.18,dg);
   const fl=dm('plain',0xa9ad7c);F.b(g,1.9,2.6,fl,.006,s>0?20:154,s>0?26:160);avS(g,f1,f2,fl,.3,.6,.3,.34,.004);avWick(g,M,A,B,[.6,.8,.95]);avWick(g,M,f1,f2,[.3,.9]);for(const[z,w,a,b]of[[.2,1.4,8,30],[-2.6,1.2,2,22],[3.0,1.2,-10,14],[5.1,.7,-14,10]])avHatch(g,F,M,z,z+w,s>0?a:180-b,s>0?b:180-a);avLamp(g,s*8.6,.2,1.2,s>0?0x8a2020:0x1f7a3a);
   for(const f of[.18,.36,.54])avS(g,A,B,M.ln,f,f+.003,.05,.75,.004);const e=grp(g,s*3.0,-.42,1.95);for(let k=0;k<5;k++){const v=avLerp(A,B,.05+k*.012);box(e,.012,.04,.16,M.ln,v[0]-s*3,v[1]+.42,v[2]-2.0);}}
  if(hi)avBar(g,[s*8.5,.18,1.4],[s*8.5,.18,1.62],.012,M.st);}
 // refuelling door in front of the windscreen, sensor pod, aerials, painted false canopy below
 if(hi){F.b(g,6.45,6.95,M.ln,.005,80,100);F.b(g,6.5,6.9,lt,.007,82,98);avBar(g,[-.45,-.62,5.9],[-.6,-.86,5.9],.05,sk);avRev(g,[[.05,-.5],[.1,-.35],[.1,.35],[.06,.44]],lt,-.62,-.92,5.95,14);cyl(g,.06,.06,.03,M.gl,-.62,-.92,6.39,'z',10);F.b(g,3.3,5.5,dg,.004,247,293);F.l(g,[6.7,2.7,.2,-2.4,-4.8,-6.6],M.ln);avAnt(g,M,0,.92,.4,.34,M.ln);avAnt(g,M,0,.84,-1.4,.24,M.ln);avAnt(g,M,0,-.76,-2.2,-.3,M.ln);avBar(g,[-.3,-.1,7.3],[-.34,-.08,7.85],.014,M.st,1);avLamp(g,0,.5,-7.75,0xb0b4b0,.05);avC(g,.44,.06,1.0,lt,0,-.8,.4,.02);}
 return{g,mz:[mz(g,.05,-.44,8.15),mz(g,3.75,-1.3,2),mz(g,4.95,-.84,1.7),mz(g,6.25,-.5,2.3)],canopy:M.can,panel:[.95,.6,.9,.15],camo:[0x6b747a,0x858e94],camoScale:.3,dust:.05};};

// ---------------- A-1H Skyraider ----------------
// propeller of its own: turns about z; hub, wide blades with yellow tips
function waProp(g,M,x,y,z,R,n,sp){const p=grp(g,x,y,z),bl=dm('plain',0x24262a);avRev(p,[[.2,-.2],[.21,.05],[.16,.24],[.09,.34],[0,.37]],sp||M.st,0,0,0,18);
 for(let k=0;k<n;k++){const b=grp(p);b.rotation.z=k/n*Math.PI*2+.4;const f=(y,c,th,a)=>[[.5,0],[.15,.5],[-.3,.4],[-.5,0],[-.3,-.25],[.15,-.3]].map(([u,v])=>[u*c*Math.cos(a)-v*th*Math.sin(a),y,u*c*Math.sin(a)+v*th*Math.cos(a)]);loft(b,[f(.12,.14,.13,1.2),f(R*.25,.24,.11,1.0),f(R*.5,.38,.07,.75),f(R*.8,.4,.045,.5),f(R,.32,.025,.42)],bl);if(M.hi){cyl(b,.075,.075,.22,M.mt,0,.2,0,'y',10);loft(b,[f(R*.93,.365,.056,.448),f(R*1.003,.335,.045,.42)],M.yl);}}return p;}
DETAIL.us.cas_old=(t,lo)=>{const M=avI(t,lo,{pt:0x7d6a49,lt:0xa9aba4,ln:0x3d3f30,gl:0x18262e,cg:0x22333a,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const w=dm('plain',0xc9ccc6);
 const F=avFus([[3.9,.68,.72,0,0,2],[3.2,.67,.8,.0,0,2.2],[1.9,.62,.9,.02,0,2.4],[0,.58,.88,.04,0,2.5],[-1.8,.46,.72,.1,0,2.4],[-3.6,.3,.5,.18,0,2.3],[-5.0,.15,.3,.27,0,2.2],[-5.55,.05,.14,.32,0,2]],32);F.t(g,sk,-28,208);F.t(g,lt,208,332);
 // cowling of the big radial engine: open mouth with the cylinders, gills, exhausts, black anti-glare paint
 if(lo){avRev(g,[[.78,-.75],[.78,.35],[.66,.62]],sk,0,0,4.45,20);cyl(g,.62,.62,.04,M.bk,0,0,5.08,'z',8);}
 else{avRev(g,[[.75,-.62],[.785,-.3],[.79,.2],[.76,.45],[.69,.6],[.62,.63],[.56,.56],[.55,.2],[.55,-.2]],sk,0,0,4.45,44);cyl(g,.55,.55,.03,M.bk,0,0,4.3,'z',30);for(let k=0;k<9;k++){const a=k*Math.PI*2/9,c=cyl(g,.1,.1,.34,M.mt,Math.cos(a)*.35,Math.sin(a)*.35,4.62,'y',10);c.rotation.z=a-Math.PI/2;for(const u of[-.06,.04])cyl(c,.115,.115,.02,M.st,0,u,0,'y',10);}avRev(g,[[.24,-.1],[.24,.12],[.14,.3],[.1,.42]],M.st,0,0,4.6,20);
  cyl(g,.735,.735,.3,M.bk,0,0,3.72,'z',36);for(let k=0;k<18;k++){const a=(k+.5)/18*Math.PI*2;if(Math.sin(a)<-.75)continue;const b=box(g,.2,.02,.34,sk,Math.cos(a)*.765,Math.sin(a)*.765,3.7);b.rotation.set(0,0,a-Math.PI/2);b.rotateX(-.12);}for(const s of[-1,1])for(let k=0;k<3;k++){const e=cyl(g,.075,.085,.3,M.bn,s*(.69-k*.03),-.2-k*.17,3.52-k*.06,'z',10);e.rotation.y=-s*.35;}
  const q=grp(g,0,0,4.45),v=[];for(let k=0;k<10;k++){const a=(50+k*8)*Math.PI/180,b=a+8*Math.PI/180,P=(r,e,z)=>[Math.cos(e)*r,Math.sin(e)*r,z];const Z=[[.76,-.6],[.79,-.3],[.795,.2],[.766,.45],[.697,.6]];for(let i=0;i<4;i++){const A=P(Z[i][0],a,Z[i][1]),B=P(Z[i][0],b,Z[i][1]),C=P(Z[i+1][0],b,Z[i+1][1]),D=P(Z[i+1][0],a,Z[i+1][1]);v.push([A,B,C],[A,C,D]);}}avTri(q,v,M.bk,o=>[o[0],o[1],0]);F.b(g,2.5,3.89,M.bk,.006,54,126);cyl(g,.772,.772,.02,M.ln,0,0,4.12,'z',40);for(const s of[-1,1])F.b(g,.6,3.0,dm('skin',0x4a4334),.004,s>0?-24:190,s>0?-10:204);}
 const p1=waProp(g,M,0,0,5.35,2.055,4);
 avCan(g,M,-.75,2.35,.44,.72,.78,{k:.6,F,fr:[1.62],seats:[.95],hud:1,helmet:0xc4c4bc,suit:0x4d5638,head:0x5a6040});waC(()=>{avFus([[.3,.3,.34,.88,0,2.2],[-.5,.34,.34,.82,0,2.3],[-2.0,.22,.24,.7,0,2.3],[-3.6,.1,.12,.62,0,2.2]],20).t(g,sk);});
 for(const s of[-1,1]){
  // straight wing on the lower body, outer part folds; four cannons
  const A=[s*.35,-.62,2.75,-.75,.52],B=[s*2.75,-.56,2.5,-.45,.42],C=[s*7.3,-.1,1.95,.2,.2],D=[s*7.62,-.06,1.6,.42,.07];avW(g,M,A,B,sk,{fl:[.12,.97,.76]});avW(g,M,B,C,sk,{tm:[.7,.8],fl:[.03,.98,.76],cut:[.03,.5,.98]});avS(g,C,D,sk);if(hi)avS(g,A,B,M.ln,.985,1,0,1,.006);
  for(const x of[2.35,3.15]){const q=x<2.75?avLerp(A,B,.83):avLerp(B,C,.09);cyl(g,.05,.045,.7,M.mt,s*x,q[1],q[2]+.2,'z',avN(12,5));if(hi){cyl(g,.028,.028,.5,M.st,s*x,q[1],q[2]+.72,'z',10);cyl(g,.045,.045,.1,M.mt,s*x,q[1],q[2]+.92,'z',10);avRev(g,[[.09,-.1],[.1,.0],[.06,.2]],sk,s*x,q[1],q[2]-.04,14);}}
  // tail
  const H=[s*.1,.5,-3.95,-5.45,.2],K=[s*2.95,.5,-4.45,-5.35,.09];avW(g,M,H,K,sk,{tm:[.7,.9],fl:[.1,.97,.62]});
  // fat bomb and rocket pod inside, six smaller loads outside
  avPy(g,sk,s*1.75,-.6,-1.02,.95,2.0,.12);avBomb(g,M,.23,2.6,s*1.75,-1.25,1.1,M.ol);
  for(let k=0;k<6;k+=lo?2.5:1){const x=3.6+k*.56,v=avLerp(B,C,(x-2.75)/4.55);avPy(g,sk,s*x,v[1]-.08,v[1]-.32,v[2]-.85,.6,.07);if(k===1||k===4||k===2.5)avPod(g,M,.2,1.45,s*x,v[1]-.54,v[2]-.7,M.ol,19);else avBomb(g,M,.137,1.7,s*x,v[1]-.47,v[2]-.7,M.ol);}
  if(avFI){const f0=[0,.7,-3.75,-5.7,.2],f1=[0,2.5,-4.75,-5.8,.1];avInsig(g,'us',avWingP(B,C,2.05,1.25),.42);avInsig(g,'us',avSide(F,-2.2,6,s),.3);avNum(g,'AF',avFinP(f0,f1,1.02,-5.15,s),.3,w);avNum(g,'39665',avFinP(f0,f1,.62,-4.95,s),.17,w);avNum(g,'665',avSide(F,3.1,-6,s),.26,w);avWick(g,M,B,C,[.6,.9]);
   for(const[z,h,a,b]of[[.4,1.0,-6,18],[2.2,.8,-4,26]])avHatch(g,F,M,z,z+h,s>0?a:180-b,s>0?b:180-a);avLamp(g,s*7.55,-.05,1.45,s>0?0x8a2020:0x1f7a3a);for(const f of[.2,.4,.6])avS(g,B,C,M.ln,f,f+.004,.05,.75,.004);avHatch(g,F,M,-1.25,-.55,s>0?-26:172,s>0?-8:206);avS(g,B,C,M.st,.0,.12,0,.02,.004);}}
 // fin with its rudder, fillet, arrester hook, belly tank, aerials
 const f0=[0,.55,-3.7,-5.72,.22],f1=[0,2.45,-4.72,-5.85,.11];avW(g,M,f0,f1,sk,{tm:[.7,.9],fl:[.06,.98,.56]});avS(g,f1,[0,2.68,-5.02,-5.8,.05],sk);avS(g,[0,.6,-2.2,-4.2,.1],[0,1.05,-3.7,-4.4,.08],sk);
 avPy(g,lt,0,-.8,-1.1,.7,1.8,.14);avTank(g,M,.33,4.4,0,-1.36,.9,lt);if(hi){for(const a of[.785,-.785]){const b=box(g,.9,.02,.4,lt,0,-1.36,-.95);b.rotation.z=a;}avBar(g,[0,-.3,-3.6],[0,-.16,-5.4],.04,M.st);avC(g,.05,.1,.2,M.st,0,-.16,-5.45,.01);F.l(g,[3.0,1.75,-1.0,-2.9,-4.5],M.ln);avBar(g,[0,1.5,-.9],[0,2.6,-5.2],.007,M.bk);avAnt(g,M,0,.98,-1.4,.5,M.ln);avAnt(g,M,0,-.72,-1.6,-.24,M.ln);avBar(g,[-7.2,-.1,1.9],[-7.2,-.1,2.35],.012,M.st);
  // oil cooler mouth under the cowling
  avFace(g,M.bk,.5,.16,.03,0,-.74,3.92,0);}
 return{g,p1,mz:[mz(g,2.35,-.57,3.5),mz(g,4.16,-.95,2.2),mz(g,0,-1.3,.9)],canopy:M.can,panel:[.8,1,.85,.12],camo:[0x40502f,0x55603a],camoScale:.4,dust:.06};};

// ---------------- F-15EX Eagle II ----------------
DETAIL.us.hfgt=(t,lo)=>{const M=avI(t,lo,{pt:0x565f65,lt:0x5f686e,ln:0x363d42,gl:0x1b2226,cg:0x28302f,fine:1}),g=M.root,hi=M.hi,sk=M.pt,lt=M.lt;M.sk=sk;const dg=dm('skin',0x3a4147),lg=dm('skin',0x757e84);
 const F=avFus([[9.68,.02,.02,-.3,0,2],[9.1,.2,.2,-.27,0,2],[8.0,.44,.44,-.18,0,2],[6.6,.62,.65,-.06,0,2.1],[5.0,.7,.78,0,0,2.3],[3.2,.74,.76,.02,0,2.6],[1,.8,.62,.05,0,3],[-1.5,.8,.5,.08,0,3]],34);F.t(g,sk,-14,194);F.t(g,lt,194,346);F.b(g,7.75,9.66,lg,.004);
 avCan(g,M,1.75,6.45,.52,1.0,.5,{k:.52,F,fr:[5.4,2.25],seats:[4.75,3.35],hud:1,helmet:0x3a3d40,suit:0x4c5340});
 // wide flat body between the intakes, back behind the canopy with the big air brake, tail between the engines
 waC(()=>{avFus([[2.6,.66,.42,.1,0,3.5],[1.7,.84,.5,.1,0,4.5],[.6,1.24,.52,.1,0,4.5],[-1.5,1.4,.5,.12,0,5],[-4.5,1.3,.42,.12,0,4.5],[-6.8,.6,.3,.08,0,3],[-7.9,.12,.12,.04,0,2.4]],32).t(g,sk);avFus([[2.9,.38,.4,.62,0,2.3],[2.0,.5,.42,.54,0,2.5],[.4,.56,.3,.52,0,2.8],[-2.6,.4,.16,.54,0,2.8],[-4.6,.1,.05,.52,0,2.4]],24).t(g,sk);});
 for(const s of[-1,1]){
  // wedge intake, upper lip well ahead of the lower one; the duct turns into the round engine
  waC(()=>waDuct(g,M,[[3.15,.43,.74,-.1,s*1.3,8],[1.4,.46,.8,-.12,s*1.32,8],[-.4,.5,.74,-.08,s*1.3,7],[-3.2,.62,.6,-.04,s*1.12,4],[-5.6,.64,.62,0,s*.84,2.5],[-7.35,.6,.6,0,s*.69,2]],sk,{sl:.85,deep:1.1,k:.92,run:2.0}));if(hi){avC(g,.16,1.0,1.3,lt,s*.75,-.1,2.7,.03);for(let k=0;k<5;k++)avC(g,.4,.02,.05,M.bk,s*1.3,.7,1.9-k*.12,.004);avC(g,.02,1.3,.03,M.ln,s*1.785,-.12,1.75,.004);}
  avNoz(g,M,.59,.44,1.3,s*.69,0,-7.3,M.st,{n:12,two:M.bn});
  // wing with raked tips
  const A=[s*1.65,.26,1.8,-4.75,.38],B=[s*6.1,.16,-2.62,-5.0,.13],C=[s*6.52,.15,-3.85,-5.05,.06];avW(g,M,A,B,sk,{tm:[.62,.75],fl:[.08,.95,.78],cut:[.08,.5,.95],sl:.07});avS(g,B,C,sk);
  // tail booms with fins and tailplanes
  waC(()=>{avFus([[-2.8,.05,.05,.06,s*1.66,3],[-4.4,.2,.24,.04,s*1.7,3.2],[-7.6,.2,.17,.02,s*1.7,3.2],[-8.75,.1,.07,0,s*1.7,2.6]],16).t(g,sk);});const f0=[s*1.72,.1,-4.15,-7.6,.26],f1=[s*1.72,3.22,-6.6,-7.95,.1];avW(g,M,f0,f1,sk,{tm:[.7,.86],fl:[.12,.62,.72]});avRev(g,[[.02,-1.05],[.07,-.9],[.085,.5],[.05,.8],[0,.9]],sk,s*1.72,3.26,-7.1,12);
  const H=[s*1.86,.02,-6.1,-8.95,.2],H1=[s*2.75,.02,-7.0,-9.2,.14],K=[s*4.3,.02,-8.5,-9.77,.05];avW(g,M,H,H1,sk);avW(g,M,[H1[0],H1[1],-6.75,H1[3],.14],K,sk,{tm:[.62,.86]});
  // conformal tank along the side with two missiles on its edge
  waC(()=>{avFus([[3.0,.03,.12,-.12,s*1.8,2.4],[2.3,.15,.4,-.16,s*1.9,3],[1.2,.3,.54,-.2,s*1.88,3.2],[.2,.36,.56,-.22,s*1.86,3.4],[-3.0,.36,.52,-.2,s*1.84,3.4],[-4.8,.2,.3,-.12,s*1.76,3],[-6.0,.04,.06,-.05,s*1.7,2.4]],20).t(g,sk);});for(const z of[1.0,-2.7]){avPy(g,sk,s*2.06,-.6,-.84,z,1.4,.1);waAmr(g,M,s*2.06,-.94,z);}
  // inner pylon: AMRAAM pair below, Sidewinders on its sides; outer pylon: one more pair
  avPy(g,sk,s*3.35,.12,-.62,-1.2,3.2,.15);if(hi)avC(g,.5,.12,2.2,lt,s*3.35,-.66,-1.0,.03);for(const a of[-.2,.2])waAmr(g,M,s*3.35+a,-.82,-.7);if(hi)for(const a of[-1,1]){avC(g,.1,.08,2.2,lt,s*3.35+a*.12,-.2,-.9,.02);waSide(g,M,s*3.35+a*.25,-.2,-.6);}
  avPy(g,sk,s*5.15,.1,-.3,-2.7,1.8,.1);waAmr(g,M,s*5.15,-.4,-2.3);
  // sensor pods under the intakes
  if(hi)waC(()=>{avPy(g,lt,s*1.25,-.8,-1.02,1.1,.8,.12);avFus([[2.3,.08,.08,-1.16,s*1.25,2],[2.05,.17,.17,-1.16,s*1.25,2],[.3,.17,.17,-1.15,s*1.25,2],[-.2,.05,.05,-1.12,s*1.25,2]],14).t(g,lt);});if(hi)avC(g,.2,.18,.14,M.gl,s*1.25,-1.16,2.24,.05);
  if(avFI){waEdge(g,A,B,dg,.025,1);avS(g,f0,f1,dg,0,1,0,.045,.003);avInsig(g,'us',avWingP(A,B,1.7,-2.4),.45,0x343b40);avInsig(g,'us',avSide(F,6.9,-4,s),.2,0x343b40);avNum(g,'AF',avFinP(f0,f1,1.75,-7.15,s),.5,lg);avNum(g,'20008',avFinP(f0,f1,1.2,-6.9,s),.22,lg);avNum(g,'08',avSide(F,7.45,-2,s),.2,lg);
   const fl=dm('plain',0xa9ad7c);F.b(g,5.9,6.6,fl,.006,s>0?12:163,s>0?17:168);avS(g,f0,f1,fl,.5,.64,.36,.4,.004);avWick(g,M,A,B,[.5,.7,.9]);avWick(g,M,f0,f1,[.5,.7]);avWick(g,M,H1,K,[.5,.85]);avProbe(g,F,M,8.3,s,.34);
   for(const f of[.2,.4,.58])avS(g,A,B,M.ln,f,f+.003,.08,.78,.004);avLamp(g,s*6.35,.16,-3.2,s>0?0x8a2020:0x1f7a3a);avHatch(g,F,M,4.4,5.6,s>0?-22:176,s>0?4:202);
   avBar(g,[s*.55,.74,-3.2],[s*.4,.5,-6.0],.01,M.ln);}}
 // gun in the right wing root, air brake outline, rack with small glide bombs, aerials
 if(hi){avFus([[2.5,.1,.08,.5,-1.62,2],[1.9,.16,.13,.48,-1.62,2],[.4,.1,.06,.46,-1.62,2]],14).t(g,sk);cyl(g,.05,.05,.04,M.bk,-1.62,.5,2.51,'z',12);
  for(const s of[-1,1])avBar(g,[s*.42,.79,.9],[s*.36,.7,-2.4],.01,M.ln);avBar(g,[-.42,.79,.9],[.42,.79,.9],.01,M.ln);avBar(g,[-.36,.7,-2.4],[.36,.7,-2.4],.01,M.ln);F.l(g,[7.74,6.55,3.0],M.ln);avAnt(g,M,0,-.72,5.6,-.22,M.ln);avAnt(g,M,0,-.72,3.6,-.2,M.ln);avAnt(g,M,0,.72,-2.9,.2,M.ln);avBar(g,[0,-.3,9.6],[0,-.3,9.78],.012,M.st,1);avBar(g,[0,-.42,-5.4],[0,-.3,-8.0],.05,M.st);avC(g,.9,.02,.7,M.ln,0,-.4,-.2,.004);}
 avPy(g,lt,0,-.35,-.8,-.6,2.4,.16);avC(g,.4,.14,2.6,lt,0,-.84,-.6,.03);if(hi)for(const a of[-.17,.17])for(const b of[0,1])waMs(g,M,.095,1.75,a,-1.0,.35-b*1.9,M.ol,{f:[[-.42,2.4,.22]],nose:M.dk});
 return{g,mz:[mz(g,-1.62,.5,2.7),mz(g,3.35,-.82,1.2),mz(g,0,-1.05,.6),mz(g,3.6,-.2,1)],canopy:M.can,panel:[1.0,.5,1.1,.75],camo:[0x4d565c,0x5e676d],camoScale:.25,dust:0};};

// ---------------- B-1B Lancer ----------------
// skin that flows from a body into a wing without a corner. Q: rows from the front to the back on the left side, each {a, ta, b, tb}: point on the body and the way its skin runs on from there, point on the wing and the way the skin arrives there;
// up = 1 above, -1 below; s = side; ln: rows (numbers, also broken ones) that get a panel line
function waBlend(p,Q,m,s,up,ln,lm){const k=avLO?3:12,on=(q,u)=>{const L=Math.hypot(...q.b.map((v,i)=>v-q.a[i])),n=t=>{const l=Math.hypot(...t)||1;return t.map(v=>v/l*L);},A=n(q.ta),B=n(q.tb),u2=u*u,u3=u2*u;return[0,1,2].map(i=>(q.a[i]*(2*u3-3*u2+1)+A[i]*(u3-2*u2+u)+q.b[i]*(3*u2-2*u3)+B[i]*(u3-u2))*(i?1:s));},
 R=avLO?Q.filter((q,i)=>i%3===0||i===Q.length-1):Q,T=[];for(let i=0;i<R.length-1;i++)for(let j=0;j<k;j++){const a=on(R[i],j/k),b=on(R[i],(j+1)/k),c=on(R[i+1],(j+1)/k),d=on(R[i+1],j/k);T.push([a,b,c],[a,c,d]);}
 avTri(p,T,m,()=>[s*.5,up,0],true);
 if(!avLO)for(const f of ln||[]){const i=Math.min(Q.length-2,Math.floor(f)),O=[];for(let j=0;j<k;j++){const g=(u,d)=>{const a=on(Q[i],u),b=on(Q[i+1],u),w=f-i+d/Math.max(.05,Math.abs(a[2]-b[2]));return a.map((v,x)=>v+(b[x]-v)*w+(x===1?up*.007:x?0:s*.002));};const a=g(j/k,0),b=g((j+1)/k,0),c=g((j+1)/k,.018),d=g(j/k,.018);O.push([a,b,c],[a,c,d]);}avTri(p,O,lm,()=>[s*.5,up,0]);}}
// flat shape with corners [z, angle] laid on the skin of F, for windows that are no rectangles
function waPane(p,F,Q,m,e){const c=[0,1].map(k=>Q.reduce((s,q)=>s+q[k],0)/Q.length),n=avLO?1:5,T=[],P=(a,b,u,v)=>F.pt(c[0]+(a[0]-c[0])*u+(b[0]-a[0])*v,c[1]+(a[1]-c[1])*u+(b[1]-a[1])*v,e);
 Q.forEach((a,i)=>{const b=Q[(i+1)%Q.length];for(let j=0;j<n;j++)for(let k=0;k<=j;k++){T.push([P(a,b,j/n,k/n),P(a,b,(j+1)/n,k/n),P(a,b,(j+1)/n,(k+1)/n)]);if(k<j)T.push([P(a,b,j/n,k/n),P(a,b,(j+1)/n,(k+1)/n),P(a,b,j/n,(k+1)/n)]);}});
 const o=F.pt(c[0],c[1],1),i=F.pt(c[0],c[1],0);avTri(p,T,m,()=>o.map((v,k)=>v-i[k]),true);}
// row ends: F at z and the angle a (0 = side, 90 = top, -90 = bottom), running on outwards
const waOut=(F,z,a)=>{const e=a<0?-1:1,p=F.pt(z,a),q=F.pt(z,a+e*1.5);return{a:p,ta:[p[0]-q[0],p[1]-q[1],0]};};
// a wing that swings: a part of its own (w1 on the +x side, w2 on the other) that turns around the pivot x, z. `sweep` of a model: angles fully forward and fully back, from the drawn position. The root runs on inside the body, so no gap opens
const waPan=(g,o,s,x,z)=>{const q=grp(g,s*x,0,z);o[s>0?'w1':'w2']=q;return grp(q,-s*x,0,-z);};
DETAIL.us.sbomb=(t,lo)=>{const M=avI(t,lo,{sk:0x495157,lt:0x50585e,ln:0x2c3237,gl:0x12171a,fine:1}),g=M.root,hi=M.hi,sk=M.sk,lt=M.lt;const dg=dm('skin',0x363d42),lg=dm('plain',0x272c30);
 const F=avFus([[22.3,.05,.06,-.8,0,2],[22.1,.22,.23,-.79,0,2],[21.3,.52,.53,-.72,0,2],[19.7,.9,.94,-.48,0,2],[17.8,1.18,1.32,-.12,0,2],[15.6,1.38,1.66,.08,0,2.1],[12,1.48,1.7,.08,0,2.2],[6,1.56,1.56,0,0,2.5],[-2,1.62,1.42,0,0,2.7],[-8,1.46,1.34,.1,0,2.5],[-13,1.1,1.2,.3,0,2.3],[-17.5,.64,.84,.6,0,2.1],[-20.6,.24,.34,.85,0,2],[-21.6,.04,.07,.9,0,2]],38);F.t(g,sk);F.b(g,20.4,22.28,dm('skin',0x3f464b),.006);
 // two large panes in front, one at each side, a small one above it; light frames around them. Refuelling door and its white marks
 for(const s of[-1,1])for(const Q of[[[18.3,89],[18.2,68],[17.55,49],[17.0,56],[16.95,89]],[[17.4,46],[16.9,52],[16.1,50],[16.1,32],[16.95,31]],[[16.82,57],[16.82,72],[16.35,70],[16.4,58]]]){const q=(k)=>{const c=[0,1].map(j=>Q.reduce((a,v)=>a+v[j],0)/Q.length);return Q.map(v=>{const z=c[0]+(v[0]-c[0])*k,a=v[1]>88?(k>1?89.9:88.9):c[1]+(v[1]-c[1])*k;return[z,s>0?a:180-a];});};if(hi)waPane(g,F,q(1.09),lt,.012);waPane(g,F,q(1),M.gl,lo?.04:.02);}
 if(hi){const w=dm('plain',0xb4b8b6);F.b(g,18.75,19.25,w,.008,84,96);F.b(g,18.82,19.18,M.ln,.012,86.5,93.5);F.b(g,19.25,20.3,w,.008,89,91);for(const[z,a]of[[20.26,52],[19.9,38],[19.55,28]])F.b(g,z,z+.05,w,.008,90-a,90+a);}
 const sw={};for(const s of[-1,1]){const W=waPan(g,sw,s,3.64,-1.07);
  // Outlines from the three-view drawing. The fixed inner wing ends where the front edges of the spread wing (15 degrees) and of the swept one (67.5) cross, so its edge runs on into the swept wing in one line; it covers the round root of the wing at every angle
  const G0=[s*.7,.1,14.2,-12.6,.9],G1=[s*1.7,.08,9.9,-11.6,.55],G2=[s*3.0,.05,5.5,-10.9,.5],G3=[s*4.3,.02,2.6,-10.3,.66],G4=[s*5.24,.0,.62,-9.5,.8];for(const[a,b]of[[G0,G1],[G1,G2],[G2,G3],[G3,G4]])avS(g,a,b,sk);
  // the body flows into it: along the front edge, across, and back along the rear edge
  {const E=[[.7,14.2],[1.7,9.9],[3.0,5.5],[4.3,2.6],[5.24,.62]],H=[[.7,-12.6],[1.7,-11.6],[3.0,-10.9],[4.3,-10.3],[5.24,-9.5]],zx=(L,x)=>{let i=0;while(i<3&&x>L[i+1][0])i++;return avLerp(L[i],L[i+1],(x-L[i][0])/(L[i+1][0]-L[i][0]))[1];},yx=x=>.1-(x-.7)*.022,W1=5.22,sm=u=>{u=Math.min(1,Math.max(0,u));return u*u*(3-2*u);},top=[],bot=[],
   P=[[G0,G1],[G1,G2],[G2,G3],[G3,G4]].map(([a,b])=>[a,b].map(q=>[Math.abs(q[0]),...q.slice(1)])),on=(x,z,d)=>{const[a,b]=P.find(q=>x<=q[1][0])||P[3];return avOn(a,b)(x-a[0],z,0,d);};
   for(let i=0;i<=12;i++){const x=1.5+(W1-1.5)*i/12,z=zx(E,x),w=sm(i/8);top.push({...waOut(F,z+.3*(1-i/12),3+43*w),b:[x,yx(x),z],tb:[1,-.32,0]});bot.push({...waOut(F,z+.3*(1-i/12),-3-47*w),b:[x,yx(x)-.01,z],tb:[1,.25,0]});}
   for(let i=1;i<=14;i++){const z=.62-(i<4?[0,.12,.4,.9][i]:.9+(i-3)*.83);top.push({...waOut(F,z,46),b:on(W1,z,1),tb:[1,-.02,0]});}
   for(let i=1;i<=8;i++){const x=W1-(W1-1.45)*i/8,z=zx(H,x);top.push({...waOut(F,z,46-40*sm(i/8)),b:[x,yx(x)+.02,z+.02],tb:[1,-.2,0]});}
   for(let i=1;i<=10;i++){const z=.62-i*1.1,x=W1-(W1-2.62)*sm(i/3);bot.push({...waOut(F,z,-50),b:on(x,z,-1),tb:[1,.05,0]});}
   waBlend(g,top,sk,s,1,[3,6,9.5,16,20,24],M.ln);waBlend(g,bot,sk,s,-1,[3,6],M.ln);}
  // the wing, drawn spread: root of radius 2.05 around the pivot, straight edges, cut tip
  const A=[s*4.15,.0,.92,-4.85,.82],B=[s*20.45,-.12,-3.3,-6.02,.2],C=[s*20.9,-.12,-3.85,-6.05,.08];avS(W,[s*2.1,.0,.3,-3.3,.6],[s*2.9,.0,.84,-4.3,.78],sk);avS(W,[s*2.9,.0,.84,-4.3,.78],A,sk);avW(W,M,A,B,sk,{tm:[.72,.82],fl:[.14,.97,.76],cut:[.14,.36,.58,.97],sl:.1});avS(W,B,C,sk);
  // box with two engines: slanted mouth with a wall in the middle, two long nozzles
  waDuct(g,M,[[-.9,1.32,.82,-1.1,s*3.95,7],[-3.5,1.4,.98,-1.12,s*3.95,6],[-7.5,1.4,.95,-1.02,s*3.95,5],[-10.2,1.36,.74,-.92,s*3.95,3.6]],sk,{sl:.55,sx:-s*.35,deep:2.6,k:.93,run:2.4});if(hi)avC(g,.1,1.5,2.6,sk,s*3.95,-1.1,-2.3,.03);
  for(const a of[-.66,.66]){avNoz(g,M,.64,.5,1.7,s*3.95+a,-.92,-10.0,M.st,{n:14,two:M.bn});if(hi)avRev(g,[[.6,-.5],[.67,0],[.66,.7]],sk,s*3.95+a,-.92,-9.9,30);}
  // vanes on the nose, tailplane part way up the fin
  {const p=F.pt(17.5,-30),q=[p[0]-.16,p[1]+.085];avS(g,[s*q[0],q[1],18.2,16.92,.13],[s*(q[0]+.96),q[1]-.5,16.98,16.66,.045],sk);} // the small wings below the cockpit: swept back, pointing down 28 degrees
 const H=[s*.12,2.75,-15.4,-20.4,.55],K=[s*6.83,2.75,-20.7,-22.2,.16];avW(g,M,H,K,sk,{tm:[.66,.84],fl:[.05,.98,.8]});
  if(hi){avLamp(W,s*20.85,-.12,-4.2,s>0?0x8a2020:0x1f7a3a,.09);avS(W,A,B,M.st,0,1,0,.016,.004);for(const f of[.34,.58])avS(W,A,B,M.ln,f,f+.1,.44,.54,.006);
   const f0=[0,1.1,-12.6,-20.0,.8],f1=[0,7.05,-19.2,-22.0,.28];avInsig(g,'us',waUp(avSide(F,12.6,8,s)),.55,0x2e353a);avInsig(W,'us',waUp(avWingP(A,B,8.2,-3.0)),.8,0x2e353a);avNum(g,'AF',waUp(avFinP(f0,f1,3.5,-20.1,s)),.95,lg);avNum(g,'60140',waUp(avFinP(f0,f1,2.55,-19.5,s)),.42,lg);avNum(g,'140',avSide(F,15.0,-6,s),.42,lg);
   avWick(W,M,A,B,[.66,.76,.86,.96]);avWick(g,M,f0,f1,[.5,.7,.9]);avWick(g,M,H,K,[.6,.9]);avProbe(g,F,M,20.0,s,.5);avHatch(g,F,M,10,11.4,s>0?50:112,s>0?68:130);for(const z of[4,1,-2,-5,-10])avHatch(g,F,M,z,z+1.8,s>0?48:114,s>0?66:132);
   for(const a of[s>0?-66:246])F.b(g,-9.6,10.6,M.ln,.008,a-.35,a+.35);for(let k=0;k<4;k++)avC(g,.02,.3,.42,M.bk,s*5.352,-.95,-3.2-k*.6,.004);}}
 // fin, bullet where the tailplane crosses it, dorsal line, tail cone with aerials
 avW(g,M,[0,1.1,-12.6,-20.0,.8],[0,7.05,-19.2,-22.0,.28],sk,{tm:[.76,.9],fl:[.36,.96,.76]});avFus([[-14.0,.05,.05,2.75,0,2],[-15.4,.26,.24,2.75,0,2],[-19.6,.3,.26,2.75,0,2],[-21.4,.05,.06,2.75,0,2]],16).t(g,sk);waC(()=>{avFus([[9,.05,.05,1.5,0,2],[7,.5,.16,1.45,0,2],[-6,.5,.18,1.32,0,2],[-12.4,.2,.14,1.4,0,2]],20).t(g,sk);});
 F.b(g,14.4,15.2,M.tm,lo?.12:.02,28,152);if(hi){F.l(g,[20.38,15.7,11.6,7.8,3.2,-1.2,-6.4,-11,-15.6],M.ln);for(const z of[10.6,5.4,.3,-4.8,-9.6])F.b(g,z,z+.03,M.ln,.008,-114,-66);avAnt(g,M,0,1.76,11.4,.4,M.ln);avAnt(g,M,0,-1.6,12.4,-.36,M.ln);avAnt(g,M,0,-1.58,-11.0,-.0,M.ln);avC(g,.7,.24,1.2,lt,0,-1.5,14.4,.06);}
 return{g,...sw,sweep:[0,.916],mz:[mz(g,0,-1.9,8),mz(g,0,-1.8,2.8),mz(g,0,-1.7,-7)],canopy:M.can,panel:[1.8,.6,1.7,.75],dust:0};};

// ---------------- Tu-160M ----------------
DETAIL.ru.sbomb=(t,lo)=>{const M=avI(t,lo,{sk:0xc6c9c6,lt:0xbcc0be,ln:0x858b8c,gl:0x12171a,fine:1}),g=M.root,hi=M.hi,sk=M.sk,lt=M.lt;const dg=dm('skin',0xa4a9a8),gy=dm('skin',0x8b9192);
 const F=avFus([[27.0,.04,.05,-1.15,0,2],[25.6,.4,.38,-1.04,0,2],[23.4,.8,.82,-.76,0,2],[21.2,1.08,1.26,-.38,0,2],[19.0,1.26,1.56,-.08,0,2],[15,1.38,1.62,0,0,2.1],[7,1.52,1.46,0,0,2.4],[-1,1.66,1.3,0,0,2.7],[-9,1.6,1.22,.08,0,2.6],[-16,1.2,1.1,.32,0,2.4],[-21.5,.68,.74,.58,0,2.1],[-25.4,.22,.26,.74,0,2],[-27.1,.03,.04,.78,0,2]],38);F.t(g,sk);F.b(g,23.6,26.98,lt,.006);
 caWin(g,F,M,[[20.0,21.0,70,89,1],[19.9,20.95,48,68,1],[19.4,20.6,27,46,1],[18.5,19.2,30,44,1]]);
 const sw={};for(const s of[-1,1]){const W=waPan(g,sw,s,5.93,-1.03);
  // slim blended body, long curved root that ends where the front edges of the spread wing (20 degrees) and of the swept one (64) cross, see the B-1B; round root of radius 2.3 around the pivot, the wing is drawn spread
  const G0=[s*.7,.1,16.5,-16.5,1.9],G1=[s*1.7,.08,12.8,-13.6,1.65],G2=[s*3.0,.06,9.2,-11.8,1.45],G3=[s*5.0,.03,5.3,-9.8,1.24],G4=[s*7.6,0,.8,-7.4,1.02];avS(g,G0,G1,sk);avS(g,G1,G2,sk);avS(g,G2,G3,sk);avS(g,G3,G4,sk);
  const A=[s*6.73,0,1.12,-5.5,.84],B=[s*27.3,-.3,-6.55,-9.1,.2],C=[s*27.85,-.3,-7.3,-9.15,.08];avS(W,[s*4.2,0,.5,-4.0,.6],[s*5.1,0,1.1,-4.9,.8],sk);avS(W,[s*5.1,0,1.1,-4.9,.8],A,sk);avS(W,B,C,sk);avW(W,M,A,B,sk,{tm:[.7,.79],fl:[.04,.95,.76],cut:[.04,.36,.6,.95],sl:.1});
  // two engines side by side far back; mouth with a sharp vertical wedge ahead of it
  waDuct(g,M,[[-1.6,1.7,.92,-1.22,s*4.55,7],[-5,1.78,1.08,-1.24,s*4.55,6],[-11,1.74,1.02,-1.1,s*4.55,5],[-15.8,1.66,.86,-.95,s*4.55,3.6]],sk,{sl:.35,deep:3,k:.94,run:2.4});for(const u of[-1,1])avL(g,[[[s*4.55+u*.3,-.5,-3.4],[s*4.55,-.5,-3.4],[s*4.55,-2.02,-3.4],[s*4.55+u*.3,-2.02,-3.4]],[[s*4.55+u*.02,-.4,.2],[s*4.55,-.4,.2],[s*4.55,-1.9,-.6],[s*4.55+u*.02,-1.9,-.6]]],sk);
  for(const a of[-.79,.79]){avNoz(g,M,.76,.6,2.0,s*4.55+a,-.95,-15.7,M.st,{n:18,two:M.bn});if(hi)avRev(g,[[.72,-.5],[.79,-.1],[.78,.3]],dg,s*4.55+a,-.95,-15.5,28);}
  const H=[s*.12,3.3,-18.4,-24.1,.5],K=[s*6.63,3.3,-23.5,-25.4,.15];avW(g,M,H,K,sk,{tm:[.66,.84]});
  if(hi){const f0=[0,3.4,-18.0,-24.9,.56],f1=[0,8.6,-22.9,-26.1,.26],r=dm('plain',0xa8382c);avLamp(W,s*27.8,-.3,-7.6,s>0?0x8a2020:0x1f7a3a,.1);waEdge(W,A,B,gy,.02,1);waEdge(g,H,K,gy,.02,1);avS(g,f0,f1,gy,0,1,0,.03,.004);avInsig(W,'ru',waUp(avWingP(A,B,9.5,-4.9)),.95);avInsig(g,'ru',waUp(avFinP(f0,f1,2.4,-23.4,s)),.8);avNum(g,'12',waUp(avSide(F,16.6,-4,s)),.8,r);avNum(g,'12',waUp(avFinP(f0,f1,1.0,-22.8,s)),.55,r);
   for(const f of[.3,.56])avS(W,A,B,M.ln,f,f+.09,.46,.56,.006);avWick(W,M,A,B,[.62,.72,.82,.92]);avWick(g,M,f0,f1,[.4,.6,.8]);avProbe(g,F,M,23.0,s,.6);avHatch(g,F,M,17.4,18.4,s>0?-20:172,s>0?8:200);for(const z of[13,9.6,5,1.4,-2.4,-6,-12])avHatch(g,F,M,z,z+1.9,s>0?48:114,s>0?66:132);
   F.b(g,-9.4,10.8,M.ln,.008,s>0?-66.3:245.7,s>0?-65.7:246.3);for(let k=0;k<5;k++)avC(g,.02,.34,.5,M.dk,s*6.335,-1.0,-4.6-k*.7,.004);for(let k=0;k<3;k++)avC(g,.5,.03,.3,M.dk,s*4.55+(k-1)*.9,-.02,-11.8,.004);}}
 // fixed foot of the fin, gap, all-moving upper fin, bullet at the crossing, spine
 const g0=[0,1.0,-13.8,-24.0,.95],g1=[0,3.26,-17.5,-24.7,.64];avS(g,g0,g1,sk);avS(g,[0,3.24,-17.7,-24.6,.5],[0,3.42,-17.9,-24.6,.5],M.dk);avW(g,M,[0,3.4,-17.7,-24.9,.62],[0,8.6,-22.9,-26.1,.26],sk,{tm:[.72,.87]});avFus([[-16.4,.05,.05,3.3,0,2],[-18.2,.3,.26,3.3,0,2],[-23.4,.34,.3,3.3,0,2],[-26.2,.04,.05,3.3,0,2]],16).t(g,sk);waC(()=>{avFus([[14,.05,.05,1.45,0,2],[11.6,.4,.2,1.42,0,2.4],[-6,.44,.26,1.22,0,2.4],[-14,.24,.2,1.3,0,2.2]],20).t(g,sk);});
 F.b(g,15.0,15.9,M.tm,lo?.12:.02,28,152);if(hi){F.b(g,21.05,23.2,gy,.008,72,108);F.l(g,[23.5,18.7,14.4,10.9,6.8,2.6,-1.6,-9.6,-14.5,-19],M.ln);for(const z of[10.8,5.8,.7,-4.4,-9.4])F.b(g,z,z+.035,M.ln,.008,-114,-66);avBar(g,[0,-1.15,26.9],[0,-1.15,27.35],.02,M.dk,1);avAnt(g,M,0,1.62,12.8,.45,gy);avAnt(g,M,0,-1.62,14.2,-.4,gy);avC(g,.6,.2,.9,M.gl,0,-1.42,19.6,.06);cyl(g,.1,.1,.03,M.dk,0,.78,-27.0,'z',10);}
 return{g,...sw,sweep:[0,.77],mz:[mz(g,0,-1.9,7),mz(g,0,-1.8,1),mz(g,0,-1.7,-6)],canopy:M.can,panel:[2.1,.6,1.75,.7],dust:0};};

// ---------------- wheels, shown on the ground only ---------------- (like CAGEAR in detail_cargo.js)
const WAGEAR={us:{hfgt:[2.3,[4.2,-.7,.3,1],[1.38,-1.6,-.5,.45,1]],sbomb:[3.2,[13.6,-1.4,.45,2],[1.9,-3.4,-1.2,.58,2]],lfgt:[1.95,[1.3,-1.2,.23,1],[1.18,-1.9,-.05,.34,1]],cas:[2.05,[4.7,-.5,.31,1],[2.62,-.35,-.8,.46,1]],cas_old:[2.1,[-4.3,.0,.18,1],[2.15,1.5,-.6,.4,1]]},ru:{sbomb:[4.3,[15.6,-1.4,.54,2],[2.0,-4.6,-1.1,.62,3]]}};
if(typeof avGear!=='undefined')for(const f in WAGEAR)for(const ty in WAGEAR[f]){const F=DETAIL[f][ty],S=WAGEAR[f][ty];DETAIL[f][ty]=(t,lo)=>{const o=F(t,lo);o.gear=avGear(o.g,t,lo,S);o.gy=S[0];return o;};}
