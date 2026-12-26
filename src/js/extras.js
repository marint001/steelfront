'use strict';
// ================= air-to-air missiles for helicopters, add-on missiles, guided shells, cruise missiles from the ground (Godot version only) =================
// Everything goes into `W`, `DR`, `ARMS`, `WINGS` and `FORT` like special.js; tools/export_godot.mjs merges it. Models: detail_extras.js, helicopters in detail_air.js.
// Rules: godot/scripts/extras.gd (add-on missile launcher, guided shells) and godot/scripts/cruise.gd (truck and silo).
// Fields the Godot rules read:
//   smart  guided shell: steers to its target on the way down, only fired at something the side sees
//   crz    cruise missile from the ground: fired at a place the side knows about, not used by the AI like a normal weapon
//   addon  per country [Cold War, modern]: what is fitted on a carrier without an anti-tank missile
Object.assign(W,{
 // short-range missiles against aircraft at the tips of the stub wings
 atas:Object.assign({},W.stinger,{n:'AIM-92 Stinger',mag:2,rel:30,rng:4800,look:'stinger'}),
 ty90:Object.assign({},W.stinger,{n:'TY-90 missile',mag:4,rel:36,rng:6000,dmg:480,look:'fn16'}),
 iglav:Object.assign({},W.stinger,{n:'9M39 Igla-V',mag:4,rel:36,rng:5200,look:'fn16'}),
 // one launcher on the roof of a carrier. Cold War: slow missiles that the gunner steers
 tow_a:{n:'BGM-71A TOW launcher',k:'missile',dmg:650,dt:'at',splash:5,spd:280,rof:1,mag:1,rel:18,rng:3000,near:65,lock:'ground',lockT:1.4,turn:1.6,snd:'launch',look:'tow'},
 hj73_a:{n:'HJ-73 launcher',k:'missile',dmg:600,dt:'at',splash:5,spd:120,rof:1,mag:1,rel:16,rng:3000,near:400,lock:'ground',lockT:1.6,turn:1.3,snd:'launch',look:'hj8'},
 mal_a:{n:'9M14P Malyutka launcher',k:'missile',dmg:620,dt:'at',splash:5,spd:120,rof:1,mag:1,rel:16,rng:3000,near:400,lock:'ground',lockT:1.6,turn:1.3,snd:'launch',look:'hj8'},
 tow2_a:{n:'TOW 2A launcher',k:'missile',dmg:900,dt:'at',splash:6,spd:300,rof:1,mag:1,rel:16,rng:3750,near:65,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'tow'},
 hj8_a:{n:'HJ-8E launcher',k:'missile',dmg:850,dt:'at',splash:6,spd:270,rof:1,mag:1,rel:15,rng:4000,near:100,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'hj8'},
 kor_a:{n:'Kornet launcher',k:'missile',dmg:1000,dt:'at',splash:6,spd:280,rof:1,mag:1,rel:18,rng:4500,near:100,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'kornet'},
 // guided shells: fired by the gun the howitzer has, so range and speed are those of its normal shell
 excal:Object.assign({},W.m284,{n:'M982 Excalibur shell',mag:4,rof:8,spread:0,smart:true,look:'shell_gd'}),
 gp155:Object.assign({},W.plz,{key:'gp155',n:'GP155 guided shell',mag:4,rof:8,spread:0,smart:true,look:'shell_gd'}),
 krasn:Object.assign({},W.koal,{key:'krasn',n:'Krasnopol guided shell',mag:4,rof:8,spread:0,smart:true,look:'shell_gd'}),
 // cruise missiles on a truck (_t) and in a silo (_s)
 toma_t:Object.assign({},W.toma,{n:'Tomahawk (Typhon)',mag:4,rof:5,rel:130,vls:true,crz:true,near:8000,look:'toma'}),
 cj10_t:Object.assign({},W.toma,{n:'CJ-10 cruise missile',dmg:2700,mag:3,rof:5,rel:105,vls:true,crz:true,near:8000,look:'cj10'}),
 kal_t:Object.assign({},W.toma,{n:'Kalibr-M cruise missile',mag:4,rof:5,rel:130,vls:true,crz:true,near:8000,look:'kalibr'})});
for(const k of['excal','gp155','krasn','toma_t','cj10_t','kal_t'])delete W[k].key;
W.toma_s=Object.assign({},W.toma_t,{n:'Tomahawk (silo)',rel:95});W.cj10_s=Object.assign({},W.cj10_t,{n:'CJ-10 (silo)',mag:4,rel:105});W.kal_s=Object.assign({},W.kal_t,{n:'Kalibr (silo)',rel:95});
const EXTRAS={addon:{us:['tow_a','tow2_a'],cn:['hj73_a','hj8_a'],ru:['mal_a','kor_a']},smart:{us:'excal',cn:'gp155',ru:'krasn'}};
// the truck
DR.ORDER.splice(DR.ORDER.indexOf('dti'),0,'crz');DR.MIX.crz=.01;DR.NEED.crz='depot';DR.COST.crz=11;
DR.def.crz={n:'Cruise Missile Truck',role:'Cruise missiles against bases, 300 km',cls:'armor',hp:620,spd:17,turn:.7,r:5.6,cy:2,dom:'ground',w:[],camD:24,camH:9};
Object.assign(DR.u.us,{crz:{n:'Typhon Launcher',w:['toma_t']}});Object.assign(DR.u.cn,{crz:{n:'CJ-10 Launcher',w:['cj10_t'],spd:18}});Object.assign(DR.u.ru,{crz:{n:'Kalibr-M Launcher',w:['kal_t'],hp:640}});
BUILD_DR.crz=t=>{const P=pal(t),g=grp();bx(g,2.8,.7,11,P.dark,0,1.3,0);bx(g,2.8,1.8,2.2,P.body,0,2.4,4.4);bx(g,2.5,.7,.1,0x203040,0,2.8,5.52);wheels(g,1.3,[-4,-2.7,2,3.6],.68);const pv=grp(g,0,2,-4.6);bx(pv,2,1.6,7,P.body,0,.9,3.4);bx(pv,1.2,.05,.8,P.acc,0,1.72,1.6);const q=mz(pv,0,.9,7);return{g,pivot:pv,mz:[q],maxE:1.4};};
// cruise missiles of bombers against buildings: loadout "land", project "land2" (godot/scripts/standoff.gd)
Object.assign(W,{
 jassm:Object.assign({},W.toma,{n:'AGM-158B JASSM-ER',dmg:2200,splash:32,spd:330,mag:6,rel:60,rng:150000,near:6000,look:'lrasm'}),
 kd20:Object.assign({},W.toma,{n:'CJ-20 cruise missile',dmg:2700,spd:300,mag:3,rel:60,rng:150000,near:6000,look:'cj10'}),
 kh101:Object.assign({},W.toma,{n:'Kh-101 cruise missile',dmg:2500,spd:310,mag:6,rel:60,rng:150000,near:6000,look:'kalibr'})});
for(const k of['jassm','kd20','kh101'])delete W[k].key;
LOADS.sets.us.bomber.land=[['jassm',6]];WINGS.sets.us.sbomb.land=[['jassm',8]];LOADS.sets.cn.bomber.land=[['kd20',3]];WINGS.sets.ru.sbomb.land=[['kh101',6]];
EXTRAS.land={us:'jassm',cn:'kd20',ru:'kh101'};
// the silo
FORT.items.silo={cost:70,t:180,tech:'sil1',g:'crz',r:300000,cap:[1,0],info:'Four cruise missiles, 300 km, aimed with {F2} or fired by the AI'};
FORT.def.silo={n:'',s:'SILO',hp:2600,r:7,w:[],aux:true};
FORT.u.us.silo={n:'Tomahawk Silo',w:['toma_s']};FORT.u.cn.silo={n:'CJ-10 Silo',w:['cj10_s']};FORT.u.ru.silo={n:'Kalibr Silo',w:['kal_s']};
// modern destroyers: 70 km/h
for(const f of['us','cn','ru'])WINGS.over[f].ship={...(WINGS.over[f].ship||{}),spd:19.45};
// helicopters: the missile is weapon 4
ARMS.units.us.heli=['m230','hellfire','hydra','atas'];ARMS.units.cn.heli=['z10g','akd10','r90','ty90'];ARMS.units.ru.heli=['g2a42','vikhr','s8','iglav'];
WINGS.over.cn.heli_old={...(WINGS.over.cn.heli_old||{}),w:['g23p','hj8','r57','ty90']};
