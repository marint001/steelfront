'use strict';
// ================= more aircraft: attack planes, light and heavy fighters, supersonic bombers =================
// Used by the Godot version only, like detail_fleet.js: the types go into `DR` and tools/export_godot.mjs merges them. Models: detail_wings_a.js and detail_wings_b.js.
// cas = attack plane (Cold War and modern), lfgt = light fighter, hfgt = heavy fighter, sbomb = supersonic bomber (modern only).
// Fields the Godot rules read (godot/scripts/airwar.gd):
//   kind  "jet" = flies, is based and takes loadouts like a fighter, "bomber" = like a bomber. Rules ask `g.fgt(u)` and `g.bmr(u)`, never the type name
//   ew    chance that this aircraft jams a radar-guided missile coming at it, once per missile
//   tail  tail gun: weapon, metres, half angle in radians behind the tail; fires by itself
//   cruise speed the AI keeps when it is not in a hurry; maxSpd is with afterburner (faster than 340 m/s = supersonic)
//   stealth, air: see game.gd _spot
DR.ORDER.push('cas','lfgt','hfgt','sbomb');
Object.assign(DR.MIX,{cas:.035,lfgt:.035,hfgt:.02,sbomb:.01,jet:.07});Object.assign(DR.NEED,{cas:'air',lfgt:'air',hfgt:'air',sbomb:'air'});
Object.assign(DR.COST,{cas:6,lfgt:7,hfgt:10,sbomb:17});Object.assign(DR.COST_OLD,{cas:4});
DR.def.cas={n:'Attack Plane',role:'Slow and tough, destroys vehicles',cls:'air',kind:'jet',hp:1150,spd:135,minSpd:62,maxSpd:195,turnR:1.05,r:8,cy:0,dom:'jet',w:[],flares:20,stealth:1.1,air:8000,camD:32,camH:7};
DR.def.lfgt={n:'Light Fighter',role:'Agile multirole fighter',cls:'air',kind:'jet',hp:600,spd:240,minSpd:88,maxSpd:400,turnR:1.4,r:7,cy:0,dom:'jet',w:[],flares:14,stealth:.9,air:24000,ew:.2,camD:31,camH:7};
DR.def.hfgt={n:'Heavy Fighter',role:'Fast fighter with many missiles',cls:'air',kind:'jet',hp:820,spd:250,minSpd:92,maxSpd:420,turnR:1.25,r:9,cy:0,dom:'jet',w:[],flares:20,stealth:1.2,air:34000,ew:.35,camD:36,camH:8};
DR.def.sbomb={n:'Supersonic Bomber',role:'Fast swing-wing bomber',cls:'air',kind:'bomber',hp:2200,spd:270,minSpd:115,maxSpd:430,turnR:.42,r:18,cy:0,dom:'jet',w:[],big:1,flares:24,stealth:.9,air:15000,ew:.35,camD:78,camH:17};
Object.assign(DR.u.us,{
 cas:{n:'A-10C Thunderbolt II',w:['gau8','agm65d','hydra','aim9']},
 cas_old:{n:'A-1H Skyraider',role:'Propeller attack plane with a heavy load',hp:760,spd:95,minSpd:45,maxSpd:145,turnR:1.1,flares:0,air:4000,r:7,w:['m3x4','hydra','mk82']},
 lfgt:{n:'F-16C Fighting Falcon',w:['m61a','aim9','gbu32','aim120']},
 hfgt:{n:'F-15EX Eagle II',hp:860,ecm:[15000,.4],maxSpd:430,w:['m61a','aim120x','sdb2','aim9']},
 sbomb:{n:'B-1B Lancer',stealth:.75,maxSpd:410,w:['mk84','gbu32','lrasm']}});
Object.assign(DR.u.cn,{
 cas:{n:'Q-5L Fantan',hp:880,spd:190,minSpd:80,maxSpd:300,turnR:1,w:['g23x2','ls250','r90','pl5']},
 cas_old:{n:'Q-5 Fantan',role:'Low-flying attack jet',hp:760,spd:185,minSpd:80,maxSpd:300,turnR:.95,flares:8,air:4000,r:7,w:['g23x2','r57','b250']},
 lfgt:{n:'J-10C',maxSpd:395,w:['g23x2','pl10','ls6','pl15']},
 hfgt:{n:'J-16',w:['gsh30','pl15x','tl20','pl10']},
 sbomb:{n:'JH-7A Flying Leopard',role:'Supersonic fighter-bomber',hp:1300,spd:245,minSpd:98,maxSpd:405,turnR:.75,r:11,stealth:1.15,big:0,camD:44,camH:10,w:['fab250c','ls500','yj83']}});
Object.assign(DR.u.ru,{
 cas:{n:'Su-25SM3',hp:1080,spd:165,minSpd:70,maxSpd:262,turnR:1,w:['gsh302','kh29','s8','r60']},
 cas_old:{n:'Su-17M3 Fitter',role:'Swing-wing attack jet',hp:720,spd:215,minSpd:85,maxSpd:365,turnR:.9,flares:8,air:5000,r:9,w:['nr30','s5','f250']},
 lfgt:{n:'MiG-29SMT',maxSpd:405,w:['gsh30','r74','kab500','r77']},
 hfgt:{n:'Su-35S',turnR:1.45,maxSpd:415,ew:.4,air:36000,w:['gsh30','r77x','kh38','r74']},
 sbomb:{n:'Tu-160M',hp:2600,maxSpd:450,r:24,stealth:1,camD:92,camH:20,w:['fab500','kab1500','kh32']}});
const WINGS={
 // weapons only these planes carry
 w:{
  gau8:Object.assign({},W.gau22,{n:'30mm GAU-8 Avenger',dmg:105,dt:'at',rof:.045,mag:200,rel:9,rng:2200,spread:.006,splash:1.5}),
  m3x4:Object.assign({},W.gau22,{n:'Four 20mm M3 cannons',dmg:40,rof:.05,mag:200,rel:9,rng:1200}),
  g23x2:Object.assign({},W.gau22,{n:'Two 23mm cannons',dmg:44,rof:.05,mag:120,rel:9,rng:1300}),
  gsh302:Object.assign({},W.gau22,{n:'30mm GSh-30-2',dmg:82,rof:.045,mag:125,rel:9,rng:1700}),
  nr30:Object.assign({},W.gau22,{n:'Two 30mm NR-30',dmg:70,rof:.07,mag:80,rel:10,rng:1300}),
  agm65d:{n:'AGM-65 Maverick',k:'missile',dmg:1050,dt:'at',splash:8,spd:340,rof:1.1,mag:6,rel:32,rng:12000,lock:'ground',lockT:1,turn:2.2,snd:'launch',look:'agm65'},
  kh29:{n:'Kh-29L missile',k:'missile',dmg:1300,dt:'at',splash:12,spd:400,rof:1.3,mag:4,rel:34,rng:10000,lock:'ground',lockT:1.1,turn:2,snd:'launch',look:'kh38'},
  ls250:{n:'LS-250 guided bomb',k:'missile',dmg:900,dt:'at',splash:11,spd:270,rof:1.1,mag:4,rel:32,rng:9000,lock:'ground',lockT:1,turn:1.8,snd:'drop',look:'tl20'},
  aim120x:Object.assign({},W.aim9,{n:'AIM-120D AMRAAM',dmg:620,spd:1200,rng:38000,turn:2.4,mag:8,rel:36,lockT:1.4,rof:.8,look:'aim120'}),
  pl15x:Object.assign({},W.aim9,{n:'PL-15 long-range missile',spd:1200,rng:40000,turn:2.4,mag:6,rel:32,lockT:1.4,rof:.8,look:'pl15'}),
  r77x:Object.assign({},W.aim9,{n:'R-77M missile',spd:1200,rng:38000,turn:2.4,mag:6,rel:32,lockT:1.4,rof:.8,look:'r77'}),
  yj83:{n:'YJ-83K anti-ship missile',k:'missile',dmg:1300,dt:'he',splash:17,spd:320,rof:2,mag:2,rel:50,rng:45000,lock:'ground',lockT:1.6,turn:1.3,snd:'launch',anti:true,look:'yj12'},
  kab1500:{n:'KAB-1500 guided bomb',k:'bomb',guide:'point',dmg:3000,dt:'he',splash:38,rof:1,mag:6,rel:40,turn:.65,rng:3000,snd:'drop',look:'kab500'},
  tail50:Object.assign({},W.gau22,{n:'Quad .50 tail gun',dmg:16,dt:'cannon',rof:.12,mag:80,rel:5,rng:1100,spread:.02,snd:'mg'}),
  tail23:Object.assign({},W.gau22,{n:'Twin 23mm tail gun',dmg:28,dt:'cannon',rof:.16,mag:60,rel:5,rng:1300,spread:.02})},
 // loadouts, like LOADS.sets
 sets:{
  us:{cas:{a2g:[['gau8'],['agm65d',4],['sdb2',8],['aim9',2]]},lfgt:{a2a:[['m61a'],['aim9',4],['aim120',6]],a2g:[['m61a'],['aim9',2],['gbu32',4],['agm65',6]],sead:[['m61a'],['aim9',2],['harm',4],['sdb2',4]]},
   hfgt:{a2a:[['m61a'],['aim120x',12],['aim9',4]],a2g:[['m61a'],['aim120x',4],['sdb2',16],['gbu32',4]]},sbomb:{bomb:[['mk84',40]],guided:[['gbu32',24]],ship:[['lrasm',12]]}},
  cn:{cas:{a2g:[['g23x2'],['tl20',8],['ls250',4],['pl5',2]]},lfgt:{a2a:[['g23x2'],['pl10',4],['pl15',6]],a2g:[['g23x2'],['pl10',2],['ls6',4],['tl20',4]],sead:[['g23x2'],['pl10',2],['ld10',4],['tl20',4]]},
   hfgt:{a2a:[['gsh30'],['pl15x',10],['pl10',4]],a2g:[['gsh30'],['pl15x',4],['tl20',12],['ls6',4]]},sbomb:{bomb:[['fab250c',30]],guided:[['ls500',6]],ship:[['yj83',4]]}},
  ru:{cas:{a2g:[['gsh302'],['kh29',4],['kab500',4],['r60',2]]},lfgt:{a2a:[['gsh30'],['r74',4],['r77',6]],a2g:[['gsh30'],['r74',2],['kab500',4],['s8',40]],sead:[['gsh30'],['r74',2],['kh58',2],['kab500',2]]},
   hfgt:{a2a:[['gsh30'],['r77x',10],['r74',4]],a2g:[['gsh30'],['r77x',4],['kh38',6],['kab500',4]]},sbomb:{bomb:[['fab500',45]],guided:[['kab1500',8]],ship:[['kh32',6]]}}},
 // changes to older types that only Godot gets: real top speeds with afterburner, jamming, tail guns
 over:{
  us:{awacs:{ew:.3},jet:{maxSpd:390,ew:.4},bomber:{ew:.25},jet_old:{maxSpd:385},bomber_old:{ew:.3,tail:['tail50',1000,.6]}},
  cn:{awacs:{ew:.3},jet:{maxSpd:415,ew:.35},bomber:{ew:.2,tail:['tail23',1200,.6]},jet_old:{maxSpd:375},bomber_old:{tail:['tail23',1200,.6]}},
  ru:{awacs:{ew:.3},jet:{maxSpd:415,ew:.35},bomber:{maxSpd:420,ew:.3,tail:['tail23',1200,.6]},jet_old:{maxSpd:385},bomber_old:{tail:['tail23',1200,.6]}}}};
// ---------------- simple models (small, far away) ----------------
function wgPlane(P,g,L,S,w,o={}){cy(g,w,w,L*.62,P.air,0,0,-L*.05,PI/2,0,10);cone(g,w,L*.2,P.air,0,0,L*.36,10);flatShape([[0,L*.2],[S/2,o.sw===undefined?-L*.18:o.sw],[S/2,(o.sw===undefined?-L*.18:o.sw)-L*.08],[0,-L*.24],[-S/2,(o.sw===undefined?-L*.18:o.sw)-L*.08],[-S/2,o.sw===undefined?-L*.18:o.sw]],.2,P.air,g);
 bx(g,S*.42,.14,L*.1,P.air,0,o.ty||0,-L*.42);for(const x of o.fins||[0])bx(g,.14,L*.16,L*.13,P.acc,x,L*.1,-L*.4);bx(g,w*1.1,w*.6,L*.12,0x203040,0,w*.75,L*.2);}
BUILD_DR.cas=t=>{const P=pal(t),g=grp();wgPlane(P,g,16,17,.75,{sw:0,fins:[-2.6,2.6]});for(const s of[-1,1])cy(g,.7,.6,2.6,P.dark,s*1.4,1.2,-3.2,PI/2);return{g,mz:[mz(g,0,-.4,7.5),mz(g,3,-.8,0),mz(g,4.5,-.8,0),mz(g,6,-.7,0)]};};
BUILD_DR.cas_old=t=>{const P=pal(t),g=grp();wgPlane(P,g,12,15,.8,{sw:.4});return{g,mz:[mz(g,2.5,0,2),mz(g,3,-.8,0),mz(g,0,-1,0)]};};
BUILD_DR.lfgt=t=>{const P=pal(t),g=grp();wgPlane(P,g,15,10,.75);return{g,mz:[mz(g,.6,.4,5),mz(g,3,-.5,0),mz(g,0,-1,0),mz(g,2,-.7,0)]};};
BUILD_DR.hfgt=t=>{const P=pal(t),g=grp();wgPlane(P,g,20,13.5,1.1,{fins:[-1.8,1.8]});return{g,mz:[mz(g,1,.4,6),mz(g,3,-.7,0),mz(g,0,-1,0),mz(g,4,-.6,0)]};};
BUILD_DR.sbomb=t=>{const P=pal(t),g=grp();wgPlane(P,g,46,42,1.9,{sw:-2});for(const s of[-1,1])bx(g,2.6,1.6,9,P.dark,s*4,-1.2,-7);return{g,mz:[mz(g,0,-2,3),mz(g,0,-2,0),mz(g,0,-2,-3)]};};
