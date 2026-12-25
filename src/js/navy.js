'use strict';
// ================= landing craft, river boats, sea drones and the island flags (Godot version only) =================
// Everything goes into `DR` and `W` like special.js; tools/export_godot.mjs merges it. Models: detail_sea.js. Rules: godot/scripts/navy.gd
// Fields the Godot rules read:
//   draft  metres of water it needs. Units with it may sail up rivers and close to the beach, everything else of the domain `sea` stays in deep water
//   hold   room for vehicles and soldiers, in the units of WT in cargo.gd (soldier 1, truck 4, tank 8)
//   deck   vehicle deck of a landing craft: from z, to z, height, width, and how far the ramp opens (radians)
//   ram    weapon that goes off when it runs into something: it is lost with the first hit
Object.assign(W,{
 usv_us:{n:'Sea drone warhead',k:'charge',dmg:2900,dt:'he',splash:22,spd:24,rof:1,mag:1,rel:0,rng:60000},
 m2twin:{n:'Twin .50 cal M2',k:'bullet',dmg:26,dt:'cannon',spd:890,rof:.09,mag:120,rel:5,rng:1900,spread:.0035,snd:'mg'},
 mk38:{n:'25mm Mk 38 gun',k:'bullet',dmg:60,dt:'cannon',spd:1100,rof:.3,mag:60,rel:5,rng:2500,spread:.002,snd:'c30'},
 zpt25:{n:'25mm twin gun',k:'bullet',dmg:55,dt:'cannon',spd:1050,rof:.26,mag:60,rel:5,rng:2400,spread:.0024,snd:'c30'},
 bm30:{n:'30mm boat gun',k:'bullet',dmg:64,dt:'cannon',spd:960,rof:.3,mag:60,rel:5,rng:2400,spread:.0024,snd:'c30'}});
W.usv_cn=Object.assign({},W.usv_us,{dmg:2800});W.usv_ru=Object.assign({},W.usv_us,{dmg:3100});
DR.ORDER.splice(DR.ORDER.indexOf('dti'),0,'lcu','rboat','usv'); // before the local launchers, which stay last
Object.assign(DR.MIX,{lcu:.012,rboat:.02,usv:.015});Object.assign(DR.NEED,{lcu:'port',usv:'port'});
Object.assign(DR.COST,{lcu:7,rboat:4,usv:4});Object.assign(DR.COST_OLD,{lcu:5,rboat:3});
Object.assign(DR.def,{
 lcu:{n:'Landing Craft',role:'Carries tanks, trucks and soldiers to a beach',cls:'ship',hp:1700,spd:16,turn:.22,r:15,cy:3,dom:'sea',draft:1.1,hold:26,w:[],camD:62,camH:22},
 rboat:{n:'River Boat',role:'Fast gun boat for rivers and coasts',cls:'armor',hp:520,spd:20,turn:.6,r:7,cy:1.7,dom:'sea',draft:.8,w:[],camD:27,camH:9},
 usv:{n:'Sea Drone',role:'Rams ships and explodes, hard to see',cls:'armor',hp:170,spd:24,turn:.7,r:3.4,cy:.7,dom:'sea',draft:.6,stealth:.2,w:[],tickets:0,camD:16,camH:5}});
Object.assign(DR.u.us,{lcu:{n:'LCU 1700 Landing Craft',deck:[.3,19,1.1,7.2,1.52],w:['m2']},lcu_old:{n:'LCM-8 Landing Craft',deck:[-4.3,9.1,.75,4.2,1.32],hp:1100,spd:11,r:12,hold:18,w:['m2']},rboat:{n:'Riverine Command Boat',w:['mk38','m2twin']},rboat_old:{n:'PBR Mk II',hp:340,spd:14,r:6,w:['m2twin']},usv:{n:'GARC Sea Drone',ram:'usv_us'}});
Object.assign(DR.u.cn,{lcu:{n:'Type 726 Landing Craft',deck:[-12.6,14.2,1.8,7.2,1.5],hp:1550,spd:19,w:['qjz']},lcu_old:{n:'Type 067 Landing Craft',deck:[-3.5,11.4,.8,4.1,1.25],hp:1100,spd:9,r:14,hold:18,w:['qjz']},rboat:{n:'Type 928 Patrol Boat',w:['zpt25','qjz']},rboat_old:{n:'Type 062 Gunboat',hp:560,spd:14,r:12,draft:1.2,w:['zpt25']},usv:{n:'JARI-type Sea Drone',ram:'usv_cn'}});
Object.assign(DR.u.ru,{lcu:{n:'Dyugon Landing Craft',deck:[-2.7,19.4,1.05,5.6,1.3],hp:1650,spd:17,w:['kord']},lcu_old:{n:'Ondatra Landing Craft',deck:[-3.5,10.1,.8,4.1,1.41],hp:1100,spd:9,r:12,hold:18,w:['kord']},rboat:{n:'Raptor Patrol Boat',w:['bm30','kord']},rboat_old:{n:'Shmel River Gunboat',hp:620,spd:11,r:12,draft:1,w:['bm30']},usv:{n:'Orkan Sea Drone',ram:'usv_ru'}});
// flags on islands, only in the Godot version: tools/export_godot.mjs sets GODOT. The first one lies near the Thai port, the last one near the Cambodian port, Koh Kut half way
const ISLES=['Koh Chang','Koh Kut','Koh Kong island'];
if(window.GODOT)FLAGS_DEF.push(['Koh Chang',12.0679,102.3817,'th'],['Koh Kut',11.6826,102.5209,'n'],['Koh Kong island',11.3796,102.9811,'kh']);
