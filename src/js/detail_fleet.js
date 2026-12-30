'use strict';
// ================= AWACS, aircraft carriers and landing gear =================
// Used by the Godot version only: the new units go into the tables of drones.js (`DR`), which tools/export_godot.mjs merges, so the Electron game
// never sees them. godot/scripts/airops.gd has the rules: deck height, launch line, arresting wires and parking places there must fit avCarrier() here.
// `radar` = [aircraft, ships] an AWACS finds, in metres. `big` = parks on the large places of an airbase. `most` = how many one side may have.
DR.ORDER.push('awacs','cv');
Object.assign(DR.MIX,{awacs:.01,cv:.008});Object.assign(DR.NEED,{awacs:'air',cv:'port'});Object.assign(DR.COST,{awacs:16,cv:45});
DR.def.uavl.big=1;
DR.def.awacs={n:'AWACS',role:'Radar aircraft: finds aircraft within 200 km, ships 160 km',cls:'air',hp:1000,spd:190,minSpd:95,maxSpd:235,turnR:.35,r:14,cy:0,dom:'jet',w:[],alt:6500,orbit:7000,sight:0,radar:[200000,160000],big:1,most:2,tickets:4,flares:12,camD:75,camH:16};
DR.def.cv={n:'Aircraft Carrier',role:'Floating airbase: launches and lands fighters',cls:'ship',hp:16000,spd:15,turn:.045,r:62,cy:10,dom:'sea',w:[],most:2,tickets:10,camD:330,camH:90};
Object.assign(DR.u.us,{awacs:{n:'E-3 Sentry'},cv:{n:'Nimitz-class Carrier',w:['essm']}});
Object.assign(DR.u.cn,{awacs:{n:'KJ-500',role:'Radar aircraft: finds aircraft within 190 km, ships 150 km',radar:[190000,150000],spd:150,minSpd:75,maxSpd:180},cv:{n:'Fujian Carrier',hp:15000,w:['hhq10']}});
Object.assign(DR.u.ru,{awacs:{n:'A-50U',role:'Radar aircraft: finds aircraft within 180 km, ships 150 km',radar:[180000,150000],spd:180},cv:{n:'Admiral Kuznetsov',hp:13500,w:['kinzhal_n']}});
W.essm=Object.assign({},W.sm2,{n:'RIM-162 ESSM',rng:27000,mag:8,rel:20,dmg:560,look:'sm2'});W.hhq10=Object.assign({},W.hhq9,{n:'HHQ-10',rng:12000,mag:12,rel:18,dmg:480,look:'hhq9'});W.kinzhal_n=Object.assign({},W.redut,{n:'3K95 Kinzhal',rng:15000,mag:8,rel:18,dmg:520,look:'redut'});
DR.DEFENCE={cv:{gun:{r:2600,mag:7,rel:4},msl:{r:12000,every:2,pk:.5,mag:12,rel:20}}};

// ---------------- simple models ----------------
BUILD_DR.awacs=t=>{const P=pal(t),g=grp();cy(g,1.9,1.9,34,P.air,0,0,0,PI/2,0,12);cone(g,1.9,5,P.air,0,0,19.5,12);flatShape([[0,6],[21,-8],[21,-11],[0,-3],[-21,-11],[-21,-8]],.4,P.air,g);bx(g,.4,7,5,P.air,0,4,-16);bx(g,14,.3,3,P.air,0,1,-16);const dish=grp(g,0,6,-6);cy(dish,4.6,4.6,1.4,0x3a3f45,0,0,0,0,0,18);bx(g,.5,4,1.5,P.air,0,3.6,-6);return{g,dish,mz:[]};};
BUILD_DR.cv=t=>{const P=pal(t),g=grp();bx(g,40,16,300,P.ship,0,8,0);bx(g,72,3,300,0x3c4146,0,17.6,0);bx(g,9,16,34,P.ship,-31,27,-31);bx(g,9.2,2,20,P.acc,-31,33,-31);return{g,mz:[mz(g,-30,20.5,-140)]};};

// ---------------- landing gear ----------------
// [height of the model above its wheels, nose leg [z, top, wheel radius, wheels], main legs [x, z, top, wheel radius, wheels along z], more legs...]
const GEARS={us:{jet:[1.72,[4.5,-.4,.27,1],[1.3,-1.35,-.25,.4,1]],jet_old:[2.25,[6.0,-.6,.32,2],[2.6,-1.4,-.4,.48,1]],bomber:[2.7,[8.3,-.6,.42,2],[6.0,-.8,-.55,.56,2]],bomber_old:[2.75,[8.6,-1.1,.6,2],[1.1,-5.4,-1.1,.62,2],[17.6,-7.0,.35,.32,1]],uav:[.78,[1.66,-.25,.12,1],[.54,-.55,-.25,.13,1]],uavl:[1.75,[3.6,-.4,.3,1],[1.9,-.7,-.3,.36,1]],awacs:[3.7,[15.5,-1.5,.5,2],[3.3,-1.2,-1.0,.6,2]]},
 cn:{jet:[2.0,[6.2,-.5,.3,2],[1.75,-1.8,-.3,.47,1]],jet_old:[2.05,[3.9,-.5,.26,1],[1.35,-1.1,-.2,.4,1]],bomber:[2.75,[9.2,-1.0,.5,2],[5.9,-3.4,-.4,.52,2]],bomber_old:[2.75,[9.4,-1.0,.5,2],[5.9,-3.4,-.4,.52,2]],uav:[.78,[1.66,-.25,.12,1],[.54,-.55,-.25,.13,1]],uavl:[1.75,[3.6,-.4,.3,1],[1.6,-.9,-.3,.36,1]],awacs:[3.1,[11.8,-1.5,.45,2],[2.2,-.6,-1.6,.6,2]]},
 ru:{jet:[2.05,[5.2,-.3,.32,2],[2.35,-1.9,-.3,.5,1]],jet_old:[2.05,[3.9,-.5,.26,1],[1.35,-1.1,-.2,.4,1]],bomber:[2.6,[8.8,-.9,.5,2],[2.7,-3.2,-.5,.55,2]],bomber_old:[2.75,[9.4,-1.0,.5,2],[5.9,-3.4,-.4,.52,2]],uav:[.78,[1.4,-.28,.12,1],[.5,-.5,-.28,.13,1]],uavl:[1.85,[3.6,-.5,.3,1],[1.5,-.8,-.4,.36,1]],awacs:[3.6,[16.4,-1.9,.55,2],[2.6,-.8,-1.9,.62,2]]}};
function avGear(root,t,lo,S){const M=avI(t,lo),g=grp(root),H=S[0];const leg=(x,z,y,r,n,pair)=>{const b=-H+r;avBar(g,[x,y,z],[x,b+(n>1?r*.7:0),z],Math.max(.05,r*.2),M.wh,1);if(!lo){avBar(g,[x,y,z+r*2.2],[x,b+r*1.2,z+.05],Math.max(.03,r*.1),M.st);avC(g,.04,Math.max(.2,(y-b)*.55),r*2.2,M.wh,x+(x>=0?1:-1)*r*.9,(y*1.1+b)/2+.1,z,.01);}
  for(let k=0;k<n;k++){const zz=z+(k-(n-1)/2)*r*2.3;if(n>1&&!lo)avBar(g,[x,b+r*.35,z],[x,b,zz],.07,M.st);for(const s of pair?[-1,1]:[0])avWheel(g,M,x+s*r*.55,b,zz,r,r*.6);}};
 const N=S[1];leg(0,N[0],N[1],N[2],1,N[3]>1);for(const q of S.slice(2))for(const s of[-1,1])leg(s*q[0],q[1],q[2],q[3],q[4],q[4]>1);return g;}

// ---------------- AWACS ----------------
function avDisc(g,M,r,h,x,y,z,tm){const d=grp(g,x,y,z),n=avN(40,14),m=dm('skin',0x4b5157),B=new THREE.Mesh(new THREE.LatheGeometry([[0,-h/2],[r*.62,-h/2],[r*.9,-h*.3],[r,0],[r*.9,h*.3],[r*.62,h/2],[0,h/2]].map(q=>new THREE.Vector2(Math.max(q[0],.001),q[1])),n),m);d.add(B);
 for(const s of[-1,1])box(d,r*1.94,.05,r*.24,M.wh,0,s*h*.5,0);return d;}
// propeller blade that stands across the air as real ones do: t = its angle, z = hub, R = radius, w = greatest width, d = way it turns, sw = how far the tip bends back, m2 = colour of the tip
function avBlade(p,t,z,R,w,d,m,m2,sw=0){const S=(avLO?[[.12,.5,58,0],[.6,1,38,0],[1,.72,26,1]]:[[.12,.5,62,0],[.3,.8,52,-.25],[.55,1,40,-.2],[.78,.98,33,.25],[.93,.86,29,.72],[1,.6,27,1]]).map(([f,k,b,s])=>{const r=f*R,c=w*k/2,B=b*Math.PI/180,h=w*.09*(1.25-f),o=d*(-s*sw),ca=Math.cos(t),sa=Math.sin(t),P=(u,n)=>{const q=d*(u*Math.cos(B)-n*Math.sin(B))+o,y=u*Math.sin(B)+n*Math.cos(B);return[ca*r-sa*q,sa*r+ca*q,z+y];};return[P(c,0),P(c*.4,h),P(-c*.5,h*.8),P(-c,0),P(-c*.5,-h*.4),P(c*.4,-h*.4)];});
 for(let i=0;i<S.length-1;i++)loft(p,[S[i],S[i+1]],m2&&!avLO&&i===S.length-2?m2:m);} // piece by piece: loft turns faces away from the middle of what it gets
// flat round dish without a stripe: light, sharp rim, a cap in the middle
function avPan(g,M,r,h,x,y,z,c,cap){const d=grp(g,x,y,z),n=avN(48,14),m=dm('skin',c),L=(q,m)=>{const B=new THREE.Mesh(new THREE.LatheGeometry(q.map(a=>new THREE.Vector2(Math.max(a[0],.001),a[1])),n),m);d.add(B);};L([[0,-h/2],[r*.3,-h*.47],[r*.7,-h*.3],[r*.95,-h*.1],[r,0],[r*.95,h*.1],[r*.7,h*.3],[r*.3,h*.47],[0,h/2]],m);
 if(!avLO){L([[r*.3,h*.47+.004],[r*.31,h*.475+.012],[r*.32,h*.46+.004]],M.ln);L([[r*.94,h*.11+.004],[r*.955,h*.11+.01],[r*.97,h*.08+.004]],M.ln);}if(cap)L([[cap,h*.45],[cap*.8,h*.5+cap*.25],[cap*.3,h*.5+cap*.45],[0,h*.5+cap*.5]],m);return d;}
function avPod4(g,M,x,y,z,r,l,m){avRev(g,[[r*.62,-l*.5],[r*.86,-l*.28],[r,l*.1],[r*.98,l*.4],[r*.86,l*.5],[r*.8,l*.44]],m,x,y,z,20);cyl(g,r*.82,r*.82,.03,M.bk,x,y,z+l*.42,'z',avN(16,7));avRev(g,[[r*.3,-.1],[r*.18,.25],[0,.5]],M.st,x,y,z+l*.42,10);avNoz(g,M,r*.6,r*.5,r*.7,x,y,z-l*.48,M.bn);}
DETAIL.us.awacs=(t,lo)=>{const M=avI(t,lo,{sk:0xa9aeb0,lt:0xb9bdbd,ln:0x6b7276,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Boeing 707 with a turning radar dish
 const F=avFus([[22.6,.05,.05,-.5,0,2],[22.1,.62,.6,-.45,0,2],[20.8,1.25,1.3,-.25,0,2],[18.6,1.72,1.86,-.02,0,2],[15,1.88,2.1,.08,0,2],[-8,1.88,2.1,.08,0,2],[-13,1.6,1.75,.35,0,2],[-18.5,.85,1.0,.95,0,2],[-22.4,.25,.35,1.35,0,2]],36);F.t(g,sk);
 for(const[a,b]of[[48,67],[69,89],[91,111],[113,132]])F.b(g,18.9,19.9,M.gl,.02,a,b);for(const[a,b]of[[24,45],[135,156]])F.b(g,18.5,19.6,M.gl,.02,a,b);
 for(const s of[-1,1]){avW(g,M,[s*1.5,-.95,8.0,-3.2,1.3],[s*8.4,-.45,2.4,-4.4,.8],sk);avW(g,M,[s*8.4,-.45,2.4,-4.4,.8],[s*22.2,.75,-8.6,-11.0,.25],sk,{tm:[.62,.74],fl:[.04,.95,.76],cut:[.04,.36,.62,.95],sl:.12});
  for(const[x,z,y]of[[8.3,5.0,-2.1],[14.0,.6,-1.5]]){avPod4(g,M,s*x,y,z,.86,4.8,M.lt);avPy(g,sk,s*x,y+.6,y+1.75,z-2.4,4.2,.22);}
  avW(g,M,[s*.7,1.2,-16.2,-20.4,.5],[s*6.9,1.6,-20.4,-22.4,.18],sk,{tm:[.68,.9],fl:[.08,.95,.74]});avL(g,[-4.4,-7.6].map(z=>[[s*1.5,1.6,z+1.1],[s*1.15,1.6,z],[s*1.5,1.6,z-1.1]]).flatMap(q=>[q]).slice(0,1).concat([[[s*.95,5.4,-5.0],[s*.7,5.4,-6.0],[s*.95,5.4,-7.0]]]),sk);
  if(hi){avLamp(g,s*22.2,.75,-8.8,s>0?0x8a2020:0x1f7a3a,.1);for(let k=0;k<4;k++)F.b(g,12-k*6.4,12.9-k*6.4,M.gl,.02,s>0?14:152,s>0?28:166);F.b(g,14.2,15.4,M.ln,.012,s>0?-14:172,s>0?30:194);}}
 avW(g,M,[0,1.7,-13.6,-20.6,.6],[0,9.0,-19.6,-22.4,.22],sk,{tm:[.6,.82],fl:[.08,.95,.74]});avS(g,[0,1.9,-9.5,-15,.3],[0,3.0,-14.2,-15.6,.26],sk);
 const dish=avDisc(g,M,4.6,1.8,0,6.2,-6.0,M.tm);F.b(g,-11.6,-10.4,M.tm,.02,0,180);if(hi){F.l(g,[17,13.4,8.6,3,-3.4,-8,-13,-17],M.ln);avAnt(g,M,0,2.1,11,.7);avAnt(g,M,0,2.1,5,.6);avAnt(g,M,0,-2.0,6,-.6);avAnt(g,M,0,-2.0,10,-.5);avFus([[6,.05,.05,-1.9,0,2],[5,.7,.4,-1.95,0,2],[0,.7,.4,-1.95,0,2],[-1.4,.05,.05,-1.9,0,2]],14).t(g,M.lt);}
 if(avFI)for(const s of[-1,1]){avInsig(g,'us',avSide(F,-9,6,s),.6,0x59636b);avInsig(g,'us',avWingP([s*8.4,-.45,2.4,-4.4,.8],[s*22.2,.75,-8.6,-11.0,.25],5,-3.6),.8,0x59636b);avNum(g,'80138',avFinP([0,1.7,-13.6,-20.6,.6],[0,9.0,-19.6,-22.4,.22],3.0,-18.4,s),.6,dm('plain',0x3a3f43));avProbe(g,F,M,19.6,s,.45);avWick(g,M,[s*8.4,-.45,2.4,-4.4,.8],[s*22.2,.75,-8.6,-11.0,.25],[.6,.75,.9]);avHatch(g,F,M,16.0,17.2,s>0?-28:178,s>0?2:208);}
 return{g,dish,mz:[],canopy:M.can,panel:[2.1, 0.6, 2.0, 0.5],dust:0};};
DETAIL.cn.awacs=(t,lo)=>{const M=avI(t,lo,{sk:0x9aa2a6,lt:0xaeb4b6,ln:0x626a6e,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Shaanxi Y-9 with four propellers
 const F=avFus([[17.6,.06,.06,-.7,0,2],[17.0,.8,.7,-.65,0,2],[15.4,1.45,1.4,-.35,0,2.1],[13.2,1.85,1.95,-.05,0,2.2],[10,2.0,2.1,0,0,2.3],[-6,2.0,2.1,0,0,2.3],[-10.6,1.5,1.55,.55,0,2.2],[-15.2,.75,.8,1.25,0,2],[-18.2,.2,.25,1.6,0,2]],34);F.t(g,sk);
 for(const[a,b]of[[44,65],[67,89],[91,113],[115,136]])F.b(g,13.7,14.9,M.gl,.02,a,b);for(const[a,b]of[[20,41],[139,160]])F.b(g,13.2,14.6,M.gl,.02,a,b);
 avW(g,M,[-.1,2.0,3.6,-1.6,.9],[2,2.0,3.6,-1.6,.9],sk);avW(g,M,[.1,2.0,3.6,-1.6,.9],[-2,2.0,3.6,-1.6,.9],sk);
 for(const s of[-1,1]){avW(g,M,[s*1.6,2.0,3.6,-1.6,.85],[s*19,2.2,1.6,-1.0,.25],sk,{tm:[.66,.77],fl:[.12,.96,.74],cut:[.12,.4,.64,.96],sl:.12});
  for(const[x,z]of[[4.9,4.1],[9.9,3.7]]){avFus([[2.7,.36,.36,0,0,2],[2.2,.52,.6,-.02,0,2.2],[-1,.58,.7,0,0,2.4],[-4.2,.3,.36,.12,0,2.2],[-5.4,.05,.06,.18,0,2]],20).t(grp(g,s*x,1.75,z),sk);avRev(g,[[.36,0],[.3,.4],[.0,.85]],M.st,s*x,1.75,z+2.7,14);{const N=grp(g,s*x,1.75,z+2.95);for(let k=0;k<6;k++)avBlade(N,k*Math.PI/3+x,0,2.0,.42,1,M.bk,M.yl,.16);}if(hi)avC(g,.3,.34,.8,M.bk,s*x,.98,z-.6,.05);}
  avW(g,M,[s*.5,1.7,-13.4,-16.8,.4],[s*6.2,1.8,-14.6,-16.6,.16],sk,{tm:[.68,.9],fl:[.1,.95,.72]});avFus([[2.6,.05,.1,-1.6,s*1.95],[1.6,.55,.62,-1.6,s*1.95],[-2.8,.55,.62,-1.6,s*1.95],[-4.2,.05,.1,-1.5,s*1.95]],16).t(g,sk);avW(g,M,[s*1.7,1.0,8.6,7.0,.12],[s*2.5,1.1,8.2,7.2,.06],sk);if(hi){avLamp(g,s*19,2.2,1.4,s>0?0x8a2020:0x1f7a3a,.1);F.b(g,9.6,10.8,M.ln,.012,s>0?-20:166,s>0?26:200);avC(g,.12,.9,3.4,M.ln,s*2.02,.3,-3.6,.03);}}
 avW(g,M,[0,2.0,-11.4,-17.4,.55],[0,8.2,-15.6,-17.9,.22],sk,{tm:[.62,.84],fl:[.06,.95,.72]});avS(g,[0,2.0,-5.4,-12.4,.4],[0,3.2,-11.6,-13.2,.3],sk);avL(g,[[[.42,1.9,-1.9],[-.42,1.9,-1.9],[-.42,1.9,-6.4],[.42,1.9,-6.4]],[[.3,4.6,-2.8],[-.3,4.6,-2.8],[-.3,4.6,-5.4],[.3,4.6,-5.4]]],sk);
 const dish=avPan(g,M,3.9,1.5,0,5.2,-4.1,0xa9b0b2,.9);F.b(g,-9.4,-8.4,M.tm,.02,0,180);if(hi){F.l(g,[12.6,9,5.2,-5,-8,-12.6],M.ln);avAnt(g,M,0,2.1,8.4,.5);avAnt(g,M,0,-2.05,4.6,-.5);avBall(g,M,.34,0,-1.75,12.6);avFus([[-17.8,.3,.3,1.6,0,2],[-18.8,.34,.34,1.6,0,2],[-19.5,.05,.05,1.6,0,2]],14).t(g,M.dk);}
 if(avFI)for(const s of[-1,1]){avInsig(g,'cn',avFinP([0,2.0,-11.4,-17.4,.55],[0,8.2,-15.6,-17.9,.22],3.0,-15.4,s),.7);avInsig(g,'cn',avWingP([s*1.6,2.0,3.6,-1.6,.85],[s*19,2.2,1.6,-1.0,.25],11.6,.6),.8);avNum(g,'30173',avSide(F,8.4,2,s),.5,dm('plain',0xb23a2e));avProbe(g,F,M,14.4,s,.45);avWick(g,M,[s*1.6,2.0,3.6,-1.6,.85],[s*19,2.2,1.6,-1.0,.25],[.6,.75,.9]);avHatch(g,F,M,11.2,12.3,s>0?-28:178,s>0?2:208);}
 return{g,dish,mz:[],canopy:M.can,panel:[1.8, 0.7, 2.05, 0.12],dust:0};};
DETAIL.ru.awacs=(t,lo)=>{const M=avI(t,lo,{sk:0xa2a7a6,lt:0xb5b8b4,ln:0x666c6c,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Ilyushin Il-76 with a turning radar dish
 const F=avFus([[23.0,.1,.1,-1.0,0,2],[22.4,.9,.8,-.95,0,2],[20.6,1.7,1.7,-.5,0,2],[18.2,2.2,2.3,-.12,0,2.1],[14,2.4,2.5,0,0,2.1],[-7,2.4,2.5,0,0,2.1],[-13,1.9,2.0,.5,0,2.1],[-18.6,1.0,1.15,1.2,0,2],[-22.0,.4,.5,1.6,0,2]],36);F.t(g,sk);
 for(const[a,b]of[[40,63],[65,89],[91,115],[117,140]])F.b(g,18.4,19.7,M.gl,.02,a,b);avFus([[18.8,.05,.05,-2.2,0,2],[17.6,1.0,.6,-2.2,0,2],[14.4,1.0,.6,-2.3,0,2],[13,.05,.05,-2.3,0,2]],18).t(g,M.dk);
 for(const s of[-1,1]){avW(g,M,[s*.1,2.35,6.4,-2.4,1.3],[s*6.0,2.2,3.0,-3.0,.95],sk);avW(g,M,[s*6.0,2.2,3.0,-3.0,.95],[s*25,.9,-6.4,-9.0,.28],sk,{tm:[.62,.73],fl:[.05,.96,.75],cut:[.05,.36,.62,.96],sl:.13});
  for(const[x,z,y]of[[6.4,5.4,.6],[10.8,3.4,.35]]){avPod4(g,M,s*x,y,z,.95,5.6,M.lt);avPy(g,sk,s*x,y+.7,y+1.7,z-2.6,4.8,.26);}
  avFus([[4.4,.05,.1,-2.0,s*2.2],[2.8,.9,.75,-2.0,s*2.2],[-4,.9,.75,-2.0,s*2.2],[-6.4,.05,.1,-1.9,s*2.2]],18).t(g,sk);avW(g,M,[0,8.9,-18.4,-22.6,.5],[s*8.6,8.5,-22.0,-24.2,.18],sk,{tm:[.68,.9],fl:[.06,.95,.72]});
  avL(g,[[[s*1.7,2.2,-6.6],[s*1.35,2.2,-8.0],[s*1.7,2.2,-9.4]],[[s*1.05,6.2,-7.0],[s*.75,6.2,-8.1],[s*1.05,6.2,-9.2]]],sk);if(hi){avLamp(g,s*25,.9,-6.6,s>0?0x8a2020:0x1f7a3a,.1);F.b(g,12.4,13.7,M.ln,.012,s>0?-20:166,s>0?24:200);avW(g,M,[s*1.15,-.1,-14.2,-17.8,.16],[s*2.7,-1.0,-15.6,-18,.06],sk);}}
 avW(g,M,[0,2.1,-13.6,-21.4,.8],[0,9.0,-18.6,-22.8,.42],sk,{tm:[.5,.74],fl:[.06,.93,.74]});avS(g,[0,2.4,-9.6,-15,.4],[0,3.6,-14,-15.6,.3],sk);avFus([[-17.6,.05,.05,9.0,0,2],[-18.8,.36,.36,9.0,0,2],[-23.6,.3,.3,8.9,0,2],[-24.8,.04,.04,8.9,0,2]],14).t(g,sk);
 const dish=avDisc(g,M,5.2,2.0,0,7.1,-8.1,M.tm);F.b(g,-12.2,-11.2,M.tm,.02,0,180);if(hi){F.l(g,[17,12,6.8,1,-4.6,-7.4,-13,-17.6],M.ln);avAnt(g,M,0,2.5,11,.7);avAnt(g,M,0,2.5,8.8,.5);avAnt(g,M,0,-2.5,3,-.6);}
 if(avFI)for(const s of[-1,1]){avInsig(g,'ru',avFinP([0,2.1,-13.6,-21.4,.8],[0,9.0,-18.6,-22.8,.42],4.6,-19.6,s),.8);avInsig(g,'ru',avWingP([s*6.0,2.2,3.0,-3.0,.95],[s*25,.9,-6.4,-9.0,.28],7,-3.0),.9);avNum(g,'41',avSide(F,15.4,4,s),.8,dm('plain',0x8a3026));avProbe(g,F,M,19.2,s,.5);avWick(g,M,[s*6.0,2.2,3.0,-3.0,.95],[s*25,.9,-6.4,-9.0,.28],[.6,.75,.9]);avHatch(g,F,M,16,17.2,s>0?-28:178,s>0?2:208);}
 return{g,dish,mz:[],canopy:M.can,panel:[2.1, 0.6, 2.45, 0.45],dust:0};};

// ---------------- aircraft carriers ---------------- (waterline at y=0, starboard = -x)
// flight deck from stations [z, starboard edge, port edge], front to back; `top` gives the height at z (ski jump)
function avDeck(g,S,top,th,m,ms){const Z=[];for(let i=0;i<S.length-1;i++){const a=S[i],b=S[i+1],n=Math.max(1,Math.round((a[0]-b[0])/(top(a[0])>top(b[0])+.05?5:60)));for(let k=0;k<n;k++)Z.push(avLerp(a,b,k/n));}Z.push(S[S.length-1]);
 const v=[],q=(L,a,b,c,d)=>L.push(...a,...b,...c,...a,...c,...d),up=[],si=[],low=(p,s)=>[p[0]-s*2.6,p[1]-th,p[2]];
 for(let i=0;i<Z.length-1;i++){const A=Z[i],B=Z[i+1],a=[A[1],top(A[0]),A[0]],b=[A[2],top(A[0]),A[0]],c=[B[2],top(B[0]),B[0]],d=[B[1],top(B[0]),B[0]];q(up,a,b,c,d);q(si,b,low(b,1),low(c,1),c);q(si,d,low(d,-1),low(a,-1),a);q(si,low(d,-1),low(c,1),low(b,1),low(a,-1));}
 for(const[e,s]of[[Z[0],1],[Z[Z.length-1],-1]]){const a=[e[1],top(e[0]),e[0]],b=[e[2],top(e[0]),e[0]];if(s>0)q(si,b,a,low(a,-1),low(b,1));else q(si,a,b,low(b,1),low(a,-1));}
 for(const[L,mm]of[[up,m],[si,ms]]){const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(L,3));G.computeVertexNormals();g.add(new THREE.Mesh(G,mm));}}
function avCarrier(t,lo,f){const M=avShipI(t,lo,{sk:f==='us'?0x828a90:f==='cn'?0x939ba1:0x7b8489}),g=M.root,hi=M.hi,sk=M.sk,us=f==='us',cn=f==='cn',ru=f==='ru',Y=us?19.6:cn?19.2:17.4,top=z=>Y+(ru?6.2*Math.pow(Math.min(1,Math.max(0,(z-100)/50)),1.7):0);
 const HS=us?[[-160,17,15.5,16],[-140,20,19.5,16],[-60,21,20.4,16],[40,21,20.4,16],[90,19,16,16],[125,14.5,9.5,16],[148,10,3.6,16],[161,7,.6,16]]:cn?[[-152,17,15.5,15.6],[-134,19.6,19,15.6],[-60,20.4,19.6,15.6],[40,20.4,19.6,15.6],[86,18.6,15.6,15.6],[118,14,9.2,15.6],[140,9.8,3.4,15.6],[153,6.6,.6,15.6]]:[[-147,17,15,14],[-130,19,18,14],[-60,19.4,18.4,14],[30,19.4,18.4,14],[78,17.6,14.6,14],[110,13,8.6,14],[132,9.6,3.2,14],[147,6.4,.5,15.4]];
 avHull(g,M,HS,{rake:9});const dk=dm('skin',us?0x3f4447:cn?0x4a5053:0x4b4b48);
 const S=us?[[166,-16,16],[120,-21,21],[88,-30,22.5],[70,-38,23],[60,-38,23.5],[53,-38,34],[44,-38,39],[-60,-38,39],[-120,-38,29],[-140,-36,26],[-166,-33,22]]:cn?[[162,-17,17],[115,-23,22],[85,-31,23],[66,-38,24],[56,-38,25],[48,-38,35],[40,-38,39],[-60,-38,39],[-118,-38,30],[-160,-33,24]]:[[152,-13,13],[126,-17,17],[100,-24,21],[78,-33,23],[60,-37,24],[46,-38,31],[38,-38,38],[-60,-38,38],[-116,-37,31],[-154,-31,26]];
 avDeck(g,S,top,us?3.6:3.4,dk,sk);const y0=lo?.2:.07;
 // lines on the deck
 const L=(x0,z0,x1,z1,w,m,dy=0)=>{const n=ru&&Math.max(z0,z1)>100?avN(12,5):1;for(let k=0;k<n;k++){const a=[x0+(x1-x0)*k/n,z0+(z1-z0)*k/n],b=[x0+(x1-x0)*(k+1)/n,z0+(z1-z0)*(k+1)/n],h0=top(a[1])+y0+dy,h1=top(b[1])+y0+dy,l=Math.hypot(b[0]-a[0],b[1]-a[1],h1-h0),q=box(g,lo?Math.max(w,1):w,.04,l+.05,m,(a[0]+b[0])/2,(h0+h1)/2,(a[1]+b[1])/2);q.rotation.order='YXZ';q.rotation.y=Math.atan2(b[0]-a[0],b[1]-a[1]);q.rotation.x=-Math.asin((h1-h0)/l);}};
 const A=.157,hx=Math.sin(A),hz=Math.cos(A),T=(d,o)=>[-5+hx*d+hz*o,-112+hz*d-hx*o],W2=M.wh,E=us?158:cn?153:150,B0=us?-52:cn?-46:-40;for(const o of[-12.5,12.5])L(...T(B0,o),...T(E-(o<0?-14:16),o),.9,W2);for(let d=B0;d<E-8;d+=12)L(...T(d,0),...T(d+7,0),.7,W2);L(...T(B0+2,-12.5),...T(B0+2,12.5),1.1,W2);
 if(hi){for(const d of[-6,6,18,30]){L(...T(d,-14),...T(d,14),.14,M.bk,.06);for(const o of[-14.6,14.6]){const p=T(d,o);avC(g,.8,.25,.8,M.ye||M.yl,p[0],Y+.12,p[1],.05);}}L(...T(B0+4,-17),...T(118,-17),.35,M.rd,.01);
  for(let k=0;k<30;k++){const p=T(-14+k*3.1+(k*37%7),(k*53%9)-4.5);L(p[0],p[1],p[0]+hx*9,p[1]+hz*9,.5,M.bk,-.03);}}
 // catapults or the runway to the ski jump
 if(!ru){for(const[x0,z0,x1,z1]of[[8,56,8,us?162:158],[-12.5,58,-9,us?162:158],...[14,24].map((o,i)=>[...T(74-i*6,o-11),...T(154-i*30,o-9)])]){L(x0,z0,x1,z1,.5,M.st,.03);if(hi){L(x0-1.1,z0,x1-1.1,z1,.16,W2);L(x0+1.1,z0,x1+1.1,z1,.16,W2);}const a=Math.atan2(x1-x0,z1-z0),J=grp(g,x0-Math.sin(a)*11,Y,z0-Math.cos(a)*11);J.rotation.y=a;const p=box(J,10,.25,4.4,M.ln2,0,.1,0);if(hi)for(let k=0;k<5;k++)box(J,.1,.3,4.4,M.bk,-4+k*2,.12,0);}}
 else{L(0,-22,0,149,.7,W2);for(const s of[-1,1]){L(s*11,-66,0+s*.6,-22,.5,W2);L(s*7,20,s*7,149,.3,W2);}for(const s of[-1,0,1])box(g,9,.25,4,M.ln2,s*11,Y+.1,s?-78:-34);}
 // lifts, parking lines on the right
 for(const[x,z,w,l]of us?[[-32,58,12,20],[-32,30,12,20],[-32,-66,12,20],[32,-86,11,20]]:cn?[[-32,40,12,18],[-32,-68,12,18]]:[[-31.6,36,12,16],[-31.6,-70,12,16]])for(const[a,b,c,d]of[[x-w/2,z-l/2,x+w/2,z-l/2],[x-w/2,z+l/2,x+w/2,z+l/2],[x-w/2,z-l/2,x-w/2,z+l/2],[x+w/2,z-l/2,x+w/2,z+l/2]])L(a,b,c,d,.4,lo?W2:M.yl);
 if(hi)for(const z of[12,34,-74,-95,-116]){L(-34,z,-20,z,.25,W2);L(-20,z,-12,z+8,.25,M.yl);}
 // edge: nets, galleries, boats, lights
 if(hi){for(const s of[-1,1])for(let i=0;i<S.length-1;i++){const a=S[i],b=S[i+1],k=s<0?1:2;if(a[0]>100&&ru)continue;const l=Math.hypot(a[0]-b[0],a[k]-b[k]);if(l<9)continue;const n=Math.round(l/7);for(let j=0;j<n;j++){const p=avLerp(a,b,(j+.5)/n);avC(g,1.5,.1,l/n*.94,M.dk,p[k]+s*.75,Y-.25,p[0],.02);}}
  for(const s of[-1,1])for(let k=0;k<13;k++){const z=-134+k*18;avC(g,1.4,1.6,7,M.dk,s*20.7,11.6,z,.1);if(k%3===1)avRhib(g,M,s*22.6,11.4,z+7);for(let i=0;i<4;i++)avFace(g,M.bk,.7,.7,.05,s*20.75,7.4,z+i*4,s*Math.PI/2,0,8);}
  for(const[x,z]of[[-27,-104],[-24,48],[-16,-60],[20,-40]]){const q=grp(g,x,Y,z);q.rotation.y=z;avC(q,1.6,.7,3.2,M.yl,0,.6,0,.08);avC(q,.8,.5,.8,M.dk,.2,1.1,-.7,.05);for(const a of[-1,1])for(const b of[-1,1])avWheel(q,M,a*.75,.3,b*1.05,.3,.25);}}
 // island on the right side
 const I=grp(g,-31.4,Y,-31),k=us?1:cn?1.1:1.35,zr=-15*k,zf=15*k;const A1=avBlk(I,sk,4.6,zr,zf,-.2,8.5,{cf:1.4,cr:1.2,i:.2,rf:.3}),A2=avBlk(I,sk,4.3,zr+3,zf-2,8.5,13.2,{cf:1.5,cr:1.2,i:.35,rf:.5}),A3=avBlk(I,sk,3.8,zr+(ru?6:9),zf-3.4,13.2,16.6,{cf:1.4,cr:1.0,i:.3,rf:.5});avWin(I,M,A2,11.9,1.1,8);avWin(I,M,A3,15.4,1.1,6);
 for(const s of[-1,1])avFace(I,M.tm,14,2.2,.08,s*(A1.hw(6.4)+.03),6.4,0,s*Math.PI/2,A1.ps);avWall(I,M,A1,[['d',zf-6,1.2],['d',zr+5,1.2],['v',2,3.4,3,1.6],['v',-6,3.4,3,1.6],['l',7],['p',9,4],['p',6,4],['p',-9,4]]);avWall(I,M,A2,[['v',-3,10.6,2.4,1.2],['l',-6]]);
 let dish=null;if(us){avLat(I,sk,0,-1,16.6,31,1.7,.7,7);avGrid(I,M.st,0,16.6,7,6.4,3.2);avDomeS(I,M.wh,1.2,-1.6,17.8,-5.6,.6);for(const[y,w]of[[23,5],[27,3.6]])avBar(I,[-w,y,-1],[w,y,-1],.12,sk);avC(I,2.4,2.4,.4,M.ln2,0,28.4,.1,.05);const K=avLat(I,sk,0,-19,-.2,22,1.4,.7,6);dish=avGrid(I,M.st,0,22,-19,7,2.6);}
 else if(cn){const Q=avBlk(I,sk,3.0,-6,7,16.6,24.5,{cf:1.6,cr:1.6,i:1.2,rf:1.4,rr:1.4});for(const s of[-1,1])for(const d of[1,-1])avFace(I,M.ln2,2.4,2.8,.1,s*(Q.hw(19.4)-.7),19.4,d>0?Q.zf(19.4)-.7:Q.zr(19.4)+.7,s*(d>0?1:3)*Math.PI/4,.16);avBar(I,[0,24.4,.5],[0,31,.5],.3,sk,1);for(const y of[26,28.4])avBar(I,[-2.8,y,.5],[2.8,y,.5],.11,sk);avDomeS(I,M.wh,1.0,0,25.4,3.2,.5);}
 else{const Q=avBlk(I,sk,3.3,-9,8,16.6,22,{cf:1.4,cr:1.2,i:.6,rf:.8,rr:.7});for(const s of[-1,1])for(const d of[1,-1])avFace(I,M.ln2,2.8,3.4,.1,s*(Q.hw(19)-.65),19,d>0?Q.zf(19)-.65:Q.zr(19)+.65,s*(d>0?1:3)*Math.PI/4,.12);cyl(I,2.6,2.6,5,M.wh,0,24.6,-3,'y',avN(22,8));avBar(I,[0,27,-3],[0,33,-3],.26,sk,1);for(const y of[29,31])avBar(I,[-2.6,y,-3],[2.6,y,-3],.1,sk);const N=grp(I,0,0,-4);avFun(N,M,3.0,-14,-7,13,21);}
 if(hi){for(const s of[-1,1])for(let i=0;i<9;i++){const z=zr+4+i*(zf-zr-8)/8;avBar(I,[s*(A1.hw(8.4)+.05),8.6,z],[s*(A1.hw(8.4)+.05),9.6,z],.03,M.dk);}avWhip(I,M,[[3.2,16.6,-6,5],[3.4,13.2,-11,6]]);avC(I,2.2,1.4,2.2,sk,1.4,17.2,4.6,.1);}
 // guns and launchers on the galleries at the corners
 for(const[x,z,d]of[[-35.5,82,1],[31,66,1],[27.5,-146,-1],[-34.6,-148,-1]]){avC(g,7,1,8,sk,x*.97,Y-4,z,.15);avC(g,5,3,6,sk,x*.86,Y-5.8,z,.2);const q=grp(g,x,Y-3.5,z);q.scale.setScalar(1.35);avCiw(q,M,0,0,0,d,us);}
 if(us)avDeckGuns(g,M,[['mk38',32.6,Y-3.5,69,60],['mk38',-36,Y-3.5,-151,240],['m2',-36.6,Y-3.5,79,270],['m2',-36.6,Y-3.5,-145,270],['m2',28.6,Y-3.5,-149,120],['m2',32.6,Y-3.5,63,90]]);
 for(const[x,z]of[[-36.5,-128],[33.5,60]]){avC(g,6,1,7,sk,x*.97,Y-4,z,.15);const q=grp(g,x,Y-2.2,z);q.rotation.set(-.5,x<0?-Math.PI/2:Math.PI/2,0,'YXZ');avC(q,2.6,2.2,2.8,M.ln2,0,.2,0,.08);if(hi)for(let a=0;a<4;a++)for(let b=0;b<2;b++)avFace(q,M.bk,.5,.8,.05,-.95+a*.63,-.25+b*.95,1.42,0);}
 return{g,dish,mz:[mz(g,-36.5,Y+1,-128)],dust:0};}
for(const f of['us','cn','ru'])DETAIL[f].cv=(t,lo)=>avCarrier(t,lo,f);

// wheels for everything that lands: shown on the ground only, see `gear` in models.gd
for(const f in GEARS)for(const ty in GEARS[f]){const F=DETAIL[f][ty],S=GEARS[f][ty];DETAIL[f][ty]=(t,lo)=>{const o=F(t,lo);o.gear=avGear(o.g,t,lo,S);o.gy=S[0];return o;};}
