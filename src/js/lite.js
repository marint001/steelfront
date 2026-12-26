'use strict';
// ================= light spy drones =================
// Used by the Godot version only: godot/scripts/lite.gd has the rules, this file the numbers and the models. A small fixed-wing drone that a
// drone team or a launch post (`dpad`, in FORT) sends up from a catapult. It is a drone in the air (`dom` 'drone') and never counts as a unit.
//   weapon: spd metres a second, rng how far the radio reaches, prep seconds until a lost one is replaced
//   unit: bat seconds in the air, sight metres to a vehicle, alt metres above the ground, ring the circle over its place
// ScanEagle 3.1 m span, 1.6 m long; ASN-15 3.0 m, 1.8 m; ZALA 421-16E 2.8 m, a flying wing
W.lite={n:'Light spy drone',k:'drone',drone:'d_lite',grp:'lite',tech:'lite',prep:120,rof:2,mag:3,rel:60,dmg:0,dt:'small',spd:30,rng:40000};
DR.def.d_lite={n:'Light spy drone',role:'',cls:'air',hp:14,r:1.3,cy:0,dom:'drone',w:[],turn:.55,alt:700,bat:1200,sight:4000,ring:900,stealth:.09,radio:1,camD:7,camH:2};
DR.COST.d_lite=0;
Object.assign(DR.u.us,{d_lite:{n:'ScanEagle'}});Object.assign(DR.u.cn,{d_lite:{n:'ASN-15'}});Object.assign(DR.u.ru,{d_lite:{n:'ZALA 421-16E'}});
FORT.def.dpad={n:'',s:'DRONE POST',hp:320,r:4.4,w:[],aux:true};
FORT.u.us.dpad={n:'ScanEagle Launch Post'};FORT.u.cn.dpad={n:'ASN-15 Launch Post'};FORT.u.ru.dpad={n:'ZALA Launch Post'};
BUILD_DR.d_lite=t=>{const P=pal(t),g=grp();cy(g,.1,.1,1.4,0xa9aeb0,0,0,0,PI/2,0,8);bx(g,3,.04,.24,0xa9aeb0,0,.06,0);bx(g,.4,.05,.2,P.acc,.9,.07,0);return{g,mz:[]};};
{
const{M:KM,sandbags,rod}=DETAIL.kit;
function liteBody(t,lo,f){const M=avI(t,lo,{thin:0,sk:f==='us'?0x9aa0a2:f==='cn'?0xb4b9b4:0x9da5a4}),g=M.root,hi=M.hi,sk=M.sk;
 const prop=(z,r,y=0)=>{cyl(g,.022,.016,.06,M.dk,0,y,z,'z',avN(10,5));for(const s of[-1,1])avS(g,[0,y,z-.01,z-.05,.014],[s*r,y+s*r*.3,z-.015,z-.035,.006],M.bk);};
 if(f==='us'){ // swept wing with winglets, no tail, camera ball under the nose, propeller at the back
  const F=avFus([[.62,.02,.02,-.01,0,2],[.56,.07,.075,-.01,0,2],[.4,.09,.095,0,0,2.2],[-.5,.09,.095,0,0,2.2],[-.8,.07,.075,.01,0,2],[-.9,.045,.045,.01,0,2]],22);F.t(g,sk);
  for(const s of[-1,1]){avW(g,M,[s*.06,.05,.02,-.24,.035],[s*1.52,.09,-.46,-.62,.016],sk,{tm:[.62,.8],fl:[.4,.94,.76],cut:[.4,.94]});avW(g,M,[s*1.52,.07,-.45,-.64,.014],[s*1.55,.34,-.6,-.72,.008],sk);}
  avBall(g,M,.075,0,-.07,.55);prop(-.93,.2,.01);if(hi){F.b(g,-.3,-.24,M.ln,.002);avBar(g,[0,.09,.2],[0,.17,.18],.006,M.dk);avBar(g,[.03,.02,.6],[.03,.02,.76],.006,M.st);avLamp(g,1.5,.1,-.5,0x8a2020,.012);avLamp(g,-1.5,.1,-.5,0x1f7a3a,.012);}}
 else if(f==='cn'){ // high straight wing, slim boom, T-tail, engine on top of the wing in front
  const F=avFus([[.8,.02,.02,0,0,2],[.72,.07,.08,0,0,2.6],[.5,.09,.11,0,0,3],[-.15,.085,.1,0,0,3],[-.35,.045,.05,.03,0,2.4],[-1.0,.025,.028,.04,0,2]],20);F.t(g,sk);avC(g,.06,.09,.34,sk,0,.13,.12,.01);
  for(const s of[-1,1]){avW(g,M,[0,.19,.28,-.04,.035],[s*.85,.19,.28,-.04,.032],sk,{fl:[.1,.96,.76]});avW(g,M,[s*.85,.19,.28,-.04,.032],[s*1.5,.26,.22,-.03,.016],sk,{tm:[.2,.55]});avW(g,M,[0,.36,-.8,-1.02,.018],[s*.34,.36,-.84,-1.02,.012],sk);}
  avW(g,M,[0,.05,-.72,-1.02,.02],[0,.36,-.8,-1.02,.014],sk);cyl(g,.03,.035,.12,M.dk,0,.27,.2,'z',avN(12,6));for(const s of[-1,1])avS(g,[0,.27,.285,.255,.014],[s*.17,.27+s*.05,.28,.262,.006],M.bk);avBall(g,M,.05,0,-.12,.42);
  if(hi){F.b(g,.1,.13,M.ln,.002);avBar(g,[0,.36,-.9],[0,.05,-1.0],.004,M.dk);cyl(g,.02,.02,.05,M.st,.045,.27,.2,'x',8);for(const s of[-1,1])avBar(g,[s*.07,-.1,.2],[s*.12,-.16,-.2],.01,M.dk);}}
 else{ // flying wing: a thick middle that runs into swept wings with upright tips
  const F=avFus([[.42,.03,.02,0,0,2],[.34,.12,.07,0,0,2.2],[.1,.17,.1,.01,0,2.2],[-.25,.14,.08,.01,0,2.2],[-.42,.05,.04,.01,0,2]],22);F.t(g,sk);
  for(const s of[-1,1]){avS(g,[s*.05,.0,.3,-.4,.1],[s*.3,.01,.1,-.34,.05],sk);avW(g,M,[s*.3,.01,.1,-.34,.05],[s*1.38,.05,-.38,-.62,.018],sk,{tm:[.55,.75],fl:[.2,.92,.78],cut:[.2,.92]});avW(g,M,[s*1.38,.05,-.37,-.63,.016],[s*1.41,.3,-.52,-.68,.008],sk);}
  avBall(g,M,.055,0,-.1,.2);prop(-.45,.17,.01);if(hi){F.b(g,-.1,-.07,M.ln,.002);avC(g,.12,.012,.2,M.ln,0,.105,.05,.004);cyl(g,.012,.012,.02,M.gl,0,.02,.42,'z',8);avBar(g,[.05,.1,-.1],[.05,.17,-.12],.005,M.dk);}}
 return{g,mz:[],dust:0};}
// launch post: the drone on its catapult, a control tent with the antenna, the next drone in its box, the net or hook that catches them
function post(f,t,lo){const m=KM(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),ca=dm('plain',f==='cn'?0x6d7455:f==='us'?0x8f8668:0x5d6648),dk=dm('plain',0x2a2d2b);
 cyl(g,4.9,4.9,1.5,dm('plain',0x8a8268),0,-.66,0,'y',lo?10:28);if(lo)box(g,3.4,.8,.4,m.sb,0,.4,-4.1);else for(const k of[-1,0,1])sandbags(g,Math.sin(Math.PI+k*.62)*4.2,Math.cos(Math.PI+k*.62)*4.2,Math.PI+k*.62,2.3,m,4);
 // catapult: a rail that points up over the front, on a small trailer
 const R=grp(g,1.5,.95,-.6);R.rotation.x=-.3;for(const s of[-1,1])cbox(R,.07,.12,4.4,m.st,s*.17,0,1.0,lo?.001:.01);for(let k=0;k<(lo?2:9);k++)box(R,.34,.05,.05,m.st,0,-.02,-1.1+k*(lo?4:.52));cbox(R,.42,.1,.4,tm,0,.02,-1.1,.01);cbox(R,.3,.08,.5,dk,0,.1,-.4,.01);
 {const d=liteBody(t,lo,f).g;d.position.set(0,.36,-.4);R.add(d);}rod(R,[0,.1,-.4],[0,.28,-.4],.03,.03,dk,lo?4:6);
 cbox(g,.9,.35,1.5,pt,1.5,.6,-.9,lo?.001:.03);for(const s of[-1,1]){cyl(g,.36,.36,.18,dm('rubber',0x1d1d1b),1.5+s*.6,.38,-.9,'x',lo?8:20);if(!lo)cyl(g,.2,.18,.04,m.st,1.5+s*.71,.38,-.9,'x',12);}rod(g,[1.5,.1,2.0],[1.5,1.55,1.7],.04,.04,m.st,lo?4:8);if(!lo){for(const s of[-1,1])rod(g,[1.5,1.2,1.75],[1.5+s*.6,.1,2.2],.03,.03,m.st,6);rod(g,[1.5,.5,-1.6],[1.5,.3,-2.6],.04,.03,m.st,6);cyl(g,.09,.09,.7,m.gr,1.95,.95,-.7,'z',12);}
 // tent for the crew
 {const q=grp(g,-2.0,.09,-.6);q.rotation.y=.12;const A=new THREE.Shape([[-1.25,0],[-1.15,1.25],[0,2.0],[1.15,1.25],[1.25,0]].map(p=>new THREE.Vector2(...p))),G=new THREE.ExtrudeGeometry(A,{depth:3,bevelEnabled:false});G.translate(0,0,-1.5);q.add(new THREE.Mesh(G,ca));box(q,1.0,1.45,.04,dk,0,.72,1.51);cbox(q,2.3,.04,.9,tm,0,1.62,0,.005).visible=false;if(!lo){for(const s of[-1,1]){const w=box(q,.05,1.4,.5,ca,s*.62,.72,1.72);w.rotation.y=s*.5;for(const z of[-1.6,1.6])rod(q,[s*1.15,1.25,z],[s*2.0,0,z*1.1],.012,.012,m.dk,4);}cbox(q,.8,.05,.55,m.st,0,.72,.9,.01);cbox(q,.42,.3,.04,m.gl,0,.92,.78,.01);}const F=box(q,1.5,.05,1.1,tm,-.57,1.66,0);F.rotation.z=.576;const E=box(q,1.5,.05,1.1,tm,.57,1.66,0);E.rotation.z=-.576;E.scale.x=F.scale.x=.8;}
 // antenna mast
 rod(g,[-3.4,.1,1.6],[-3.4,5.6,1.6],.05,.035,m.gr,lo?4:8);cbox(g,.5,.7,.1,m.wh,-3.4,5.1,1.7,.02);if(!lo){for(let k=0;k<3;k++){const a=k*2.094;rod(g,[-3.4,3.6,1.6],[-3.4+Math.sin(a)*1.5,.1,1.6+Math.cos(a)*1.5],.01,.01,m.dk,4);}cyl(g,.02,.012,1.4,m.dk,-3.4,6.2,1.6,'y',5);
  // the next drone in its long box, fuel, tool cases
  cbox(g,.55,.42,1.9,m.bx[1],3.4,.32,.6,.03);cbox(g,.55,.42,1.9,m.bx[0],3.4,.76,.6,.03);cbox(g,.5,.4,.7,m.bx[2],3.35,.3,-1.0,.03);for(let k=0;k<3;k++)cbox(g,.18,.42,.32,m.rd,2.7+k*.24,.32,-2.6,.03);}
 if(f==='us'){rod(g,[-1.2,.1,3.4],[-1.2,lo?6:6,3.4],.07,.05,m.st,lo?4:8);rod(g,[-1.2,5.8,3.4],[.6,5.8,3.4],.035,.035,m.st,lo?4:6);rod(g,[.6,5.8,3.4],[.6,.2,3.4],.012,.012,m.dk,4);if(!lo)for(const a of[.6,2.6,4.7])rod(g,[-1.2,3.2,3.4],[-1.2+Math.sin(a)*1.3,.1,3.4+Math.cos(a)*1.3*.7],.012,.012,m.dk,4);}
 return{g,mz:[],camoScale:3,dust:.3};}
for(const f of['us','cn','ru']){DETAIL[f].d_lite=(t,lo)=>liteBody(t,lo,f);DETAIL[f].dpad=(t,lo)=>post(f,t,lo);}
SBUILD.dpad=SBUILD.dpad||(t=>{const g=grp();cy(g,4.9,4.9,.2,0x8a8268,0,.1,0);bx(g,2.5,1.8,3,0x5d6648,-2,1,-.6);bx(g,.4,.1,4.4,0x555a60,1.5,1.3,.4);return{g,mz:[]};});
}
