'use strict';
// ================= carrier AWACS, glide bombs with wings that open, anti-tank guns, shells of cannons (Godot version only) =================
// Unused by the Electron game. Everything goes into `W`, `DR`, `LOADS`, `WINGS` and `FORT` like extras.js; tools/export_godot.mjs merges it. Models: detail_newer.js.
// How the planes fly is in flight.js, their G limits and the motors of the bombs in motors.js.
// ---------------- small AWACS (`aew`): fits on fighter places and on the deck of a carrier, so no `big` and r at most 12 ----------------
// E-2D: carriers of the US. KJ-600: the Fujian. Russia never got one: the Yak-44E was meant for the Ulyanovsk and stopped as a mock-up in 1993, here it was finished.
DR.ORDER.splice(DR.ORDER.indexOf('awacs')+1,0,'aew');DR.MIX.aew=.008;DR.NEED.aew='air';DR.COST.aew=10;
DR.def.aew={n:'Carrier AWACS',role:'Small radar aircraft, also from carriers: aircraft within 130 km, ships 110 km',cls:'air',hp:620,spd:135,minSpd:55,maxSpd:175,turnR:.5,r:9,cy:0,dom:'jet',w:[],alt:6000,orbit:6000,sight:0,radar:[130000,110000],most:2,tickets:3,flares:10,camD:50,camH:11};
Object.assign(DR.u.us,{aew:{n:'E-2D Hawkeye'}});
Object.assign(DR.u.cn,{aew:{n:'KJ-600',role:'Small radar aircraft, also from carriers: aircraft within 128 km, ships 108 km',hp:640,spd:140,maxSpd:183,radar:[128000,108000]}});
Object.assign(DR.u.ru,{aew:{n:'Yak-44E',role:'Small radar aircraft, also from carriers: aircraft within 124 km, ships 104 km',hp:660,spd:155,minSpd:60,maxSpd:200,radar:[124000,104000]}});
for(const f of['us','cn','ru'])WINGS.over[f].aew={ew:.25};
BUILD_DR.aew=t=>{const P=pal(t),g=grp();cy(g,1.1,1.1,11,P.air,0,0,.5,PI/2,0,10);cone(g,1.1,2.6,P.air,0,0,7.3,10);cone(g,1.1,4,P.air,0,.3,-7,10).rotation.x=-PI/2;flatShape([[0,2.6],[12.3,1.2],[12.3,-.2],[0,-1.2],[-12.3,-.2],[-12.3,1.2]],.3,P.air,g).position.y=1.2;bx(g,8,.16,1.8,P.air,0,1,-7.2);
 for(const s of[-1,1]){cy(g,.55,.4,6,P.air,s*3.4,.75,.8,PI/2,0,8);bx(g,.14,2.2,1.7,P.acc,s*4,1.6,-7.4);}const dish=grp(g,0,2.9,-.6);cy(dish,3.65,3.65,.8,0x3a3f45,0,0,0,0,0,16);return{g,dish,mz:[]};};
// ---------------- glide bombs ----------------
// wing: the bomb falls with folded wings and opens them (parts w1 and w2 of the model, angles in `fold`). It locks a target like the small glide bombs and has no motor.
Object.assign(W,{
 gbu62:{n:'GBU-62 JDAM-ER glide bomb',k:'missile',dmg:1050,dt:'he',splash:26,spd:290,rof:1.2,mag:4,rel:45,rng:45000,lock:'ground',lockT:1.2,turn:1.2,snd:'drop',wing:1},
 ls6w:{n:'LS-6 glide bomb, 500 kg',k:'missile',dmg:1400,dt:'he',splash:29,spd:280,rof:1.3,mag:4,rel:50,rng:43000,lock:'ground',lockT:1.3,turn:1.1,snd:'drop',wing:1},
 umpk:{n:'FAB-500 with UMPK wings',k:'missile',dmg:1500,dt:'he',splash:30,spd:270,rof:1.4,mag:4,rel:52,rng:40000,lock:'ground',lockT:1.4,turn:1,snd:'drop',wing:1}});
LOADS.names.glide='Glide bombs';LOADS.info.glide='Heavy bombs that open their wings and glide up to 40 km';
Object.assign(LOADS.sets.us.jet,{glide:[['gau22'],['aim9',2],['aim120',2],['gbu62',4]]});Object.assign(LOADS.sets.us.bomber,{glide:[['gbu62',16]]});
Object.assign(LOADS.sets.cn.jet,{glide:[['pl10',2],['pl15',2],['ls6w',4]]});Object.assign(LOADS.sets.cn.bomber,{glide:[['ls6w',10]]});
Object.assign(LOADS.sets.ru.jet,{glide:[['gsh30'],['r74',2],['r77',2],['umpk',4]]});Object.assign(LOADS.sets.ru.bomber,{glide:[['umpk',8]]});
Object.assign(WINGS.sets.us.cas,{glide:[['gau8'],['aim9',2],['gbu62',4]]});Object.assign(WINGS.sets.us.lfgt,{glide:[['m61a'],['aim9',2],['aim120',2],['gbu62',4]]});
Object.assign(WINGS.sets.us.hfgt,{glide:[['m61a'],['aim120x',4],['aim9',2],['gbu62',8]]});Object.assign(WINGS.sets.us.sbomb,{glide:[['gbu62',18]]});
Object.assign(WINGS.sets.cn.lfgt,{glide:[['g23x2'],['pl10',2],['pl15',2],['ls6w',2]]});Object.assign(WINGS.sets.cn.hfgt,{glide:[['gsh30'],['pl15x',4],['pl10',2],['ls6w',6]]});
Object.assign(WINGS.sets.cn.sbomb,{glide:[['ls6w',4]]}); // the JH-7A is a large fighter
Object.assign(WINGS.sets.ru.cas,{glide:[['gsh302'],['r60',2],['umpk',2]]});Object.assign(WINGS.sets.ru.hfgt,{glide:[['gsh30'],['r77x',4],['r74',2],['umpk',4]]});Object.assign(WINGS.sets.ru.sbomb,{glide:[['umpk',12]]});
// ---------------- anti-tank guns at bases and flags ----------------
Object.assign(FORT.w,{
 t8p:{n:'90mm gun T8',k:'shell',dmg:430,dt:'at',splash:4,spd:820,g:9.8,rof:5.4,mag:1,rel:0,rng:2200,spread:.0005,snd:'cannon'},
 p86p:{n:'100mm gun Type 86',k:'shell',dmg:490,dt:'at',splash:4,spd:1500,g:9.8,rof:6,mag:1,rel:0,rng:2400,spread:.0005,snd:'cannon'},
 mt12p:{n:'100mm gun MT-12',k:'shell',dmg:500,dt:'at',splash:4,spd:1575,g:9.8,rof:6,mag:1,rel:0,rng:2500,spread:.0005,snd:'cannon'}});
FORT.items=Object.fromEntries(Object.entries(FORT.items).flatMap(q=>q[0]==='atgm'?[['atgun',{cost:11,t:40,tech:'atn1',flag:1,g:'gnd',r:2400,cap:[4,2],info:'Armour-piercing shells against tanks and carriers within 2.2 to 2.5 km'}],q]:[q])); // stands in front of the missile post
FORT.def.atgun={n:'',s:'AT GUN',hp:420,r:3.6,w:[],aux:true};
FORT.u.us.atgun={n:'T8 90mm Anti-Tank Gun',w:['t8p']};FORT.u.cn.atgun={n:'Type 86 100mm Anti-Tank Gun',w:['p86p'],r:4};FORT.u.ru.atgun={n:'MT-12 Rapira 100mm Gun',w:['mt12p'],r:4};
// ---------------- cannons ----------------
// Corrections to weapons of other files, applied by the export last of all. Shells from 20 mm up explode where they hit (`splash`), 12.7 mm bullets do not.
// A larger calibre does more with one hit: those that did not got more damage a hit and a slower rate of fire, so damage a second and in a whole magazine stay as they were.
const NEWER={fix:{
 tail50:{splash:0},yakb:{splash:0},                 // .50 cal and 12.7 mm
 m230:{dmg:56,rof:.14,mag:72},g2a42:{dmg:60,rof:.156,mag:77}, // 30 mm of the Apache and the Ka-52
 z10g:{dmg:40,rof:.112,mag:80},g23p:{dmg:40,rof:.143,mag:70},tail23:{dmg:42,rof:.24,mag:40}, // 23 mm
 a72:{splash:2.5},mk38:{splash:2},zpt25:{splash:2},bm30:{splash:2.5}}};       // carriers and boats
// ---------------- cruise missiles: real speeds, and shapes that radars hardly see ----------------
// They fly slower than sound: Tomahawk, CJ-10, CJ-20 and Kh-101 Mach 0.74 (900 km/h), land-attack Kalibr Mach 0.8, JASSM 1,050 km/h, LRASM 1,100, Harpoon 865. Ranges and damage as before.
// stl: share of the normal distance at which radars find it and missile batteries can shoot at it (alarm.gd, shield.gd). 1 when left out
for(const k of['toma','toma_t','toma_s','cj10','cj10_t','cj10_s','kd20','mst'])NEWER.fix[k]={spd:250};
for(const k of['kalibr','kal_t','kal_s'])NEWER.fix[k]={spd:265};
Object.assign(NEWER.fix,{kh101:{spd:250,stl:.6},jassm:{spd:290,stl:.45},lrasm:{spd:305,stl:.45},harp:{spd:240}});
// ---------------- missiles of planes that can also hit missiles (godot/scripts/aam.gd): long range, with a radar of their own ----------------
for(const k of['aim120','aim120x','pl15','pl15x','r77','r77x'])NEWER.fix[k]={amm:true};
// ---------------- bombs: damage and blast by their weight (owner, 2027-01-01: "those are 1000 lb bombs, why is the blast radius so small") ----------------
// Before, a 1,000 lb JDAM (1,050 damage, 26 m) did not even destroy a tank it hit. Now one of that size destroys every tank it hits or misses by less than about 12 m, and trucks within 40 m.
// Glide bombs carry the same warheads. Small bombs against single targets (StormBreaker, TL-20, LS-250) stay as they are. Craters grow more slowly: pit() in godot/scripts/repairs.gd.
for(const[dmg,splash,L]of[
 [1250,42,['mk82','b52l','fab250c','b250','h6l','f250','t16l']], // 500 lb, 250 kg
 [2250,56,['gbu32','gbu62']],                                    // 1,000 lb
 [2450,58,['ls6','ls6w','kab500','fab500','umpk']],              // 500 kg
 [2900,58,['ls500']],[4000,74,['jdam','mk84']],                  // 2,000 lb
 [5500,88,['kab1500']],[9000,80,['gbu57']],[9000,120,['fab3000']]])for(const k of L)NEWER.fix[k]={...NEWER.fix[k],dmg,splash};
