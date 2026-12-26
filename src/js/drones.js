'use strict';
// ================= drones =================
// Used by the Godot version only (godot/scripts/drones.gd has the rules). Kept out of ORDER and FAC[f].def, so the Electron
// game never sees them; tools/export_godot.mjs merges `DR` into the exported tables.
// Weapons of kind 'drone' launch a drone: `drone` = its type, `grp` = an operator flies one drone per group at a time,
// `prep` = seconds before the next one after a loss, `tech` = research it needs, `base` = reloads only at a base.
Object.assign(W,{
 fpv:{n:'FPV drone',k:'drone',drone:'d_fpv',grp:'attack',prep:12,rof:2,mag:6,rel:60,dmg:700,dt:'at',splash:4,spd:38,rng:7000},
 fiber:{n:'Fiber FPV drone',k:'drone',drone:'d_fiber',grp:'attack',tech:'fiber',prep:20,rof:2,mag:3,rel:90,dmg:650,dt:'at',splash:4,spd:31,rng:5000},
 hunter:{n:'Hunter drone',k:'drone',drone:'d_hunt',grp:'hunter',tech:'hunter',prep:40,rof:2,mag:4,rel:45,dmg:0,dt:'small',spd:70,rng:4000},
 quad:{n:'Recon quadcopter',k:'drone',drone:'d_quad',grp:'quad',tech:'quad',prep:40,rof:2,mag:2,rel:120,dmg:0,dt:'small',spd:18,rng:6000},
 kam_us:{n:'LUCAS kamikaze drone',k:'drone',drone:'d_kam',guide:'point',base:true,rof:2.5,mag:5,rel:60,dmg:700,dt:'he',splash:16,spd:75,rng:150000},
});
W.kam_cn=Object.assign({},W.kam_us,{n:'ASN-301 kamikaze drone'});W.kam_ru=Object.assign({},W.kam_us,{n:'Geran-2 kamikaze drone'});
const DR={
 // army units
 ORDER:['fpv','jam','dradar','kam','uav','uavl'],
 MIX:{fpv:.06,jam:.03,dradar:.03,kam:.025,uav:.03,uavl:.015},NEED:{jam:'depot',dradar:'depot',kam:'depot',uav:'air',uavl:'air'},
 COST:{fpv:3,jam:4,dradar:4,kam:6,uav:4,uavl:10,d_fpv:0,d_fiber:0,d_hunt:0,d_quad:0,d_kam:1},
 JAM:{r:2000,wide:4000}, // small drones crash inside r, spy drones are blind inside wide
 def:{
  fpv:{n:'Drone Team',role:'FPV, fiber FPV, hunter and recon drones',cls:'soft',hp:260,spd:25,turn:1.2,r:3.2,cy:1.5,dom:'ground',w:['fpv','fiber','hunter','quad'],camD:14,camH:5},
  jam:{n:'Drone Jammer',role:'Stops radio drones within 2 km',cls:'armor',hp:520,spd:21,turn:1,r:4,cy:1.8,dom:'ground',camD:16,camH:6},
  dradar:{n:'Drone Radar',role:'Finds drones within 9 km, sends hunters',cls:'armor',hp:480,spd:21,turn:1,r:4,cy:1.8,dom:'ground',camD:16,camH:6},
  kam:{n:'Kamikaze Drone Truck',role:'5 kamikaze drones, reloads at a base',cls:'armor',hp:420,spd:20,turn:.8,r:4.8,cy:1.8,dom:'ground',camD:20,camH:8},
  uav:{n:'Spy Drone',role:'Medium spy drone, sees 8 km',cls:'air',hp:140,spd:61,minSpd:35,maxSpd:78,turnR:.5,r:3.2,cy:0,dom:'jet',w:[],alt:1800,orbit:1500,sight:8000,stealth:.5,camD:18,camH:4},
  uavl:{n:'Large Spy Drone',role:'High-flying spy drone, sees 15 km',cls:'air',hp:380,spd:110,minSpd:70,maxSpd:140,turnR:.35,r:9,cy:0,dom:'jet',w:[],alt:4500,orbit:3000,sight:15000,stealth:.9,camD:45,camH:10},
  // the drones themselves: never counted as units
  d_fpv:{n:'FPV drone',role:'',cls:'air',hp:8,r:1,cy:0,dom:'drone',w:[],turn:2.2,alt:45,bat:240,sight:700,stealth:.06,radio:1,pk:.65,camD:4,camH:1},
  d_fiber:{n:'Fiber FPV drone',role:'',cls:'air',hp:8,r:1,cy:0,dom:'drone',w:[],turn:1.7,alt:35,bat:260,sight:700,stealth:.06,pk:.8,camD:4,camH:1},
  d_hunt:{n:'Hunter drone',role:'',cls:'air',hp:8,r:1,cy:0,dom:'drone',w:[],turn:3,alt:60,bat:110,sight:300,stealth:.06,radio:1,pk:.3,camD:4,camH:1},
  d_quad:{n:'Recon quadcopter',role:'',cls:'air',hp:8,r:1,cy:0,dom:'drone',w:[],turn:2,alt:120,bat:480,sight:2500,stealth:.05,radio:1,camD:4,camH:1},
  d_kam:{n:'Kamikaze drone',role:'',cls:'air',hp:55,r:2.2,cy:0,dom:'drone',w:[],turn:.9,alt:90,bat:2600,stealth:.12,lockable:1,camD:12,camH:3},
 },
 u:{us:{jam:{n:'TEWS Stryker Jammer',w:['m2']},dradar:{n:'M-LIDS Drone Radar',w:['m2','hunter']},kam:{n:'LUCAS Drone Truck',w:['kam_us']},uav:{n:'RQ-7 Shadow'},uavl:{n:'RQ-4 Global Hawk'},d_kam:{n:'LUCAS drone'}},
  cn:{jam:{n:'EW Jammer Truck',w:['qjz']},dradar:{n:'Drone Radar Truck',w:['qjz','hunter']},kam:{n:'ASN-301 Drone Truck',w:['kam_cn']},uav:{n:'ASN-209'},uavl:{n:'WZ-7 Soaring Dragon'},d_kam:{n:'ASN-301 drone'}},
  ru:{jam:{n:'R-330Zh Zhitel Jammer',w:['kord']},dradar:{n:'Garmoshka Drone Radar',w:['kord','hunter']},kam:{n:'Geran-2 Drone Truck',w:['kam_ru']},uav:{n:'Orlan-10'},uavl:{n:'Orion'},d_kam:{n:'Geran-2 drone'}}},
};
// definitions of one arsenal for the export; infantry also gets the quadcopter
function droneDefs(f,old){const o={};for(const t in DR.def)if(!old)o[t]=Object.assign({},DR.def[t],DR.u[f][t]);else if(DR.u[f][t+'_old'])o[t]=Object.assign({},DR.def[t],DR.u[f][t+'_old']);const i=old?FAC[f].odef.inf:FAC[f].def.inf;o.inf=Object.assign({},i,{w:[...i.w,'quad']});return o;}

// ================= models =================
function quadBody(g,P,s,body,arm){bx(g,.34*s,.16*s,.5*s,body,0,0,0);for(const a of[-1,1])for(const b of[-1,1]){const m=bx(g,.07*s,.05*s,.62*s,arm,a*.24*s,.02*s,b*.27*s);m.rotation.y=a*b*.72;cy(g,.06*s,.06*s,.12*s,BLK,a*.46*s,.08*s,b*.46*s,0,0,6);cy(g,.27*s,.27*s,.015*s,0x3a3f45,a*.46*s,.15*s,b*.46*s,0,0,10);}}
function pickup(g,P){bx(g,2,.55,5,P.dark,0,.85,0);bx(g,1.95,.5,1.4,P.body,0,1.25,1.75);bx(g,1.9,1.05,1.7,P.body,0,1.65,.35);bx(g,1.92,.42,1.3,0x203040,0,1.85,.4);bx(g,1.98,.5,2.1,P.body,0,1.25,-1.4);wheels(g,.95,[-1.6,1.65],.48);bx(g,1.97,.14,.8,P.acc,0,2.2,.3);}
function cabTruck(g,P,l){bx(g,2.5,.5,l,P.dark,0,1.1,0);bx(g,2.5,1.7,1.9,P.body,0,2.1,l/2-1);bx(g,2.2,.6,.1,0x203040,0,2.5,l/2-.03);bx(g,2.52,.16,.8,P.acc,0,3,l/2-1);wheels(g,1.15,[-l/2+1,-l/2+2.3,l/2-1.1],.58);}
const BUILD_DR={
 fpv(t){const P=pal(t),g=grp();pickup(g,P);bx(g,1.5,.5,1.2,0x2f3630,0,1.7,-1.5);cy(g,.03,.03,2.6,BLK,.8,2.9,-.5,0,0,5);bx(g,.7,.06,.4,0x3c4650,-.4,1.98,-1.2);const q=grp(g,0,2.1,-1.7);quadBody(q,P,1,0x33383c,BLK);return{g,mz:[mz(g,0,3,-1.6)]};},
 jam(t){const P=pal(t),g=grp();cabTruck(g,P,7);bx(g,2.4,1.5,3.6,P.body,0,2.1,-1.4);const tu=grp(g,0,2.95,-1.6);cy(tu,.16,.2,2.4,0x555a60,0,1.1,0);for(let k=0;k<3;k++){const p=bx(tu,.9,1.1,.12,0xb9bdb6,Math.sin(k*2.094)*.55,2.3,Math.cos(k*2.094)*.55);p.rotation.y=k*2.094;}for(const s of[-1,1])cy(g,.04,.04,3.2,BLK,s*1,4.3,-2.9,0,0,5);const pv=grp(g,.6,3.2,2.4);cy(pv,.05,.05,1.3,BLK,0,.1,.6,PI/2);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,.1,1.3)],maxE:1};},
 dradar(t){const P=pal(t),g=grp();cabTruck(g,P,7);bx(g,2.4,1.1,3.4,P.body,0,1.9,-1.4);const dish=grp(g,0,3.4,-1.6);cy(g,.22,.3,1.3,0x555a60,0,2.9,-1.6);bx(dish,2.3,1.5,.22,0xd7dad2,0,.6,.2);bx(dish,2,.12,.3,0x555a60,0,-.2,0);for(const s of[-1,1])bx(g,.7,.4,.9,0x2f3630,s*.7,2.6,-.2);const pv=grp(g,-.6,3.2,2.4);cy(pv,.05,.05,1.3,BLK,0,.1,.6,PI/2);return{g,dish,pivot:pv,mz:[mz(pv,0,.1,1.3),mz(g,0,3.2,-.2)],maxE:1};},
 kam(t){const P=pal(t),g=grp();cabTruck(g,P,8.4);for(let k=0;k<5;k++){const c=grp(g,0,1.75+k*.42,-1.5);c.rotation.x=-.16;bx(c,2.4,.07,4.4,P.dark);if(k<5){const d=grp(c,0,.2,0);kamBody(d,P,.62);}}for(const s of[-1,1])for(const z of[-3.3,.3])bx(g,.12,2.4,.12,P.dark,s*1.2,2.5,z);return{g,mz:[mz(g,0,4.2,1)]};},
 uav(t){const P=pal(t),g=grp();cy(g,.32,.38,3,P.air,0,0,.2,PI/2,0,10);cone(g,.32,.7,P.air,0,0,2,10);bx(g,6.2,.09,.7,P.air,0,.25,.1);for(const s of[-1,1]){bx(g,.08,.08,2.6,P.air,s*.8,.1,-1.8);const f=bx(g,.07,.75,.5,P.acc,s*.55,.3,-3);f.rotation.z=s*.6;}dome(g,.2,BLK,0,-.35,1.1,1,-1,1);cy(g,.55,.55,.03,0x3a3f45,0,0,-1.4,PI/2,0,10);return{g,mz:[]};},
 uavl(t){const P=pal(t),g=grp();cy(g,.75,.8,8.6,P.air,0,0,0,PI/2,0,14);dome(g,1,P.air,0,.2,3,.85,1,2);cone(g,.75,1.6,P.air,0,0,5.1,14);flatShape([[0,1],[17,-1.4],[17,-2.1],[0,-.9],[-17,-2.1],[-17,-1.4]],.16,P.air,g);cy(g,.55,.6,3,P.dark,0,.95,-2.6,PI/2,0,12);for(const s of[-1,1]){const f=bx(g,.12,2.4,1.2,P.acc,s*.9,.9,-4);f.rotation.z=-s*.75;}dome(g,.35,BLK,0,-.65,2.6,1,-1,1);return{g,mz:[]};},
 d_fpv(t){const P=pal(t),g=grp();quadBody(g,P,1,0x2a2d30,BLK);cy(g,.07,.07,.5,0x6b6f45,0,-.14,.15,PI/2,0,8);cone(g,.07,.2,0x6b6f45,0,-.14,.5,8);bx(g,.1,.06,.1,P.acc,0,.11,-.15);return{g,mz:[]};},
 d_fiber(t){const P=pal(t),g=grp();quadBody(g,P,1.15,0x2a2d30,BLK);cy(g,.13,.13,.42,0xd8d2b8,0,-.2,-.12,PI/2,0,10);cone(g,.08,.35,0x6b6f45,0,-.08,.45,8);bx(g,.1,.06,.1,P.acc,0,.13,-.15);return{g,mz:[]};},
 d_hunt(t){const P=pal(t),g=grp();cy(g,.11,.14,.8,0x3b4148,0,0,0,PI/2,0,8);cone(g,.11,.3,0x9a3b2a,0,0,.55,8);for(let k=0;k<4;k++){const a=k*PI/2+PI/4,m=bx(g,.3,.03,.2,BLK,Math.cos(a)*.24,Math.sin(a)*.24,-.1);m.rotation.z=a;}bx(g,.08,.05,.2,P.acc,0,.14,-.1);return{g,mz:[]};},
 d_quad(t){const P=pal(t),g=grp();quadBody(g,P,.9,0x9a9f9c,0x6b7075);dome(g,.09,BLK,0,-.07,.2,1,-1,1);bx(g,.1,.06,.1,P.acc,0,.1,-.12);return{g,mz:[]};},
 d_kam(t){const P=pal(t),g=grp();kamBody(g,P,1);return{g,mz:[]};},
};
function kamBody(g,P,s){flatShape([[0,1.75*s],[.32*s,1*s],[1.25*s,-1.2*s],[1.25*s,-1.6*s],[-1.25*s,-1.6*s],[-1.25*s,-1.2*s],[-.32*s,1*s]],.12*s,0xc9ccc4,g);cy(g,.2*s,.24*s,2.9*s,0xc9ccc4,0,0,.1*s,PI/2,0,8);cone(g,.2*s,.5*s,0x4a4f55,0,0,1.8*s,8);for(const k of[-1,1])bx(g,.06*s,.7*s,.4*s,P.acc,k*1.25*s,0,-1.4*s);cy(g,.34*s,.34*s,.03*s,0x3a3f45,0,0,-1.75*s,PI/2,0,8);}
const buildDrone=(ty,t)=>BUILD_DR[ty](t);
