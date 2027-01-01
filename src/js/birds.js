'use strict';
// ================= aircraft that only the US have: F-22A, F/A-18E, SR-71A, CH-47F (Godot version only) =================
// Unused by the Electron game. The types go into `DR` like wings.js, tools/export_godot.mjs merges them. Models: detail_birds.js, detail_jets.js. How they fly: flight.js and motors.js.
// Real performance, without anything taken away to make them fair (owner, 2026-12-30): the other countries have no answer to them, and that is wanted.
//   only  the one country that has it. `udef`, `make_unit` and `tech.gen` in Godot know it, and the export gives the other countries the same entry, so nothing looks for a missing one
//   crew  a spy plane with people on board: it flies at full speed, passes over the place instead of circling, and jammers of drones do nothing to it
// The SR-71 has no weapons. Swath of its cameras and radar: it mapped 260,000 square km an hour at Mach 3.2, that is about 40 km to each side.
DR.ORDER.push('ch47','f22','f18','sr71');
Object.assign(DR.MIX,{ch47:.012,f22:.02,f18:.025,sr71:.006});Object.assign(DR.NEED,{ch47:'air',f22:'air',f18:'air',sr71:'air'});Object.assign(DR.COST,{ch47:7,f22:13,f18:8,sr71:16});
DR.def.ch47={n:'CH-47F Chinook',only:'us',kind:'uh60',role:'Heavy transport helicopter, 33 seats',cls:'air',hp:1500,spd:87,r:10,cy:0,dom:'heli',w:['m134'],seats:33,flares:16,camD:36,camH:10};
DR.def.f22={n:'F-22A Raptor',only:'us',role:'Stealth air superiority fighter, faster than sound without afterburner',cls:'air',kind:'jet',hp:780,spd:290,minSpd:84,maxSpd:430,turnR:1.6,r:8.5,cy:0,dom:'jet',w:['m61a','aim120r','aim9'],flares:20,stealth:.28,air:38000,ew:.45,camD:34,camH:7};
DR.def.f18={n:'F/A-18E Super Hornet',only:'us',role:'Navy fighter for every task, also starts from carriers',cls:'air',kind:'jet',hp:760,spd:240,minSpd:74,maxSpd:390,turnR:1.35,r:8,cy:0,dom:'jet',w:['m61a','aim9','aim120','gbu32'],flares:18,stealth:.85,air:30000,ew:.35,camD:34,camH:7};
DR.def.sr71={n:'SR-71A Blackbird',only:'us',role:'Spy plane at Mach 3.2, 24 km up: sees vehicles 45 km to each side',cls:'air',hp:900,spd:260,minSpd:105,maxSpd:310,turnR:.5,r:13,cy:0,dom:'jet',w:[],big:1,crew:1,alt:24000,orbit:20000,sight:45000,stealth:.8,ew:.6,flares:0,tickets:3,camD:56,camH:12};
for(const f of['us','cn','ru'])for(const t of['ch47','f22','f18','sr71'])DR.u[f][t]={};
// six AMRAAM and two Sidewinder inside the body; with bombs two AMRAAM make room for eight small ones or two JDAM
WINGS.w.aim120r=Object.assign({},WINGS.w.aim120x,{mag:6,rel:30});NEWER.fix.aim120r={amm:true};
WINGS.sets.us.f22={a2g:[['m61a'],['aim120x',2],['sdb2',8],['aim9',2]],guided:[['m61a'],['aim120x',2],['gbu32',2],['aim9',2]]};
// twelve places for weapons: also anti-radar and anti-ship missiles
WINGS.sets.us.f18={a2a:[['m61a'],['aim9',2],['aim120',10]],a2g:[['m61a'],['aim9',2],['gbu32',4],['agm65',6]],sead:[['m61a'],['aim9',2],['harm',4],['aim120',2]],ship:[['m61a'],['aim9',2],['aim120',2],['lrasm',2]]};
// ---------------- simple models (far away in the menu pictures and when the detailed ones are off) ----------------
BUILD_DR.f22=t=>{const P=pal(t),g=grp();wgPlane(P,g,18.9,13.5,1.2,{sw:-2,fins:[-2.2,2.2]});return{g,mz:[mz(g,-1.2,.6,2.6),mz(g,0,-1,.6),mz(g,1.9,-.5,1),mz(g,-1.9,-.5,1)]};};
BUILD_DR.f18=t=>{const P=pal(t),g=grp();wgPlane(P,g,18.3,13,1,{sw:-2.2,fins:[-1.5,1.5]});return{g,mz:[mz(g,0,.1,8.5),mz(g,2.5,-.7,0),mz(g,3.5,-.6,.2),mz(g,6.3,0,-1)]};};
BUILD_DR.sr71=t=>{const P=pal(t),g=grp();cy(g,.85,.85,22,0x1a1d22,0,0,-1,PI/2,0,10);cone(g,.85,7,0x1a1d22,0,0,13,10);flatShape([[0,1],[8.4,-12],[8.4,-13],[0,-13],[-8.4,-13],[-8.4,-12]],.3,0x1a1d22,g);for(const s of[-1,1]){cy(g,.95,.95,11,0x1a1d22,s*4.8,0,-7.5,PI/2,0,10);bx(g,.2,2.4,3.4,P.acc,s*4.6,1.7,-10.6);}return{g,mz:[]};};
BUILD_DR.ch47=t=>{const P=pal(t),g=grp();bx(g,2.7,2.5,13,P.body,0,0,0);bx(g,2.2,1.6,1.8,0x26323c,0,-.1,7);bx(g,1,1.2,2.6,P.body,0,1.6,5.8);bx(g,1,2.4,3.6,P.body,0,2.2,-5.9);bx(g,2.74,.4,1.2,P.acc,0,.4,-2.6);for(const s of[-1,1])bx(g,.8,.8,8.4,P.dark,s*1.6,-.8,0);
 const rot=(y,z,o)=>{const r=grp(g,0,y,z);for(let k=0;k<3;k++){const b=bx(r,.6,.06,9.1,0x26272a,0,0,0),a=k*2.0944+o;b.rotation.y=a;b.position.set(Math.sin(a)*4.55,0,Math.cos(a)*4.55);}return r;};const rotor=rot(2.4,5.97,0),rotor2=rot(3.8,-5.97,Math.PI/3);const tu=grp(g,-1.5,.2,4.6),pv=grp(tu);return{g,turret:tu,pivot:pv,rotor,rotor2,mz:[mz(pv,0,0,1.3)],maxE:.6};};
