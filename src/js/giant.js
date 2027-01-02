'use strict';
// ================= the largest bombs: MOAB with its MC-130H, the Russian FOAB, Norinco's large bomb (Godot version only) =================
// Unused by the Electron game. Everything goes into `W`, `DR`, `LOADS` and `WINGS` like birds.js; tools/export_godot.mjs merges it. G limits: motors.js, how the MC-130H flies: flight.js.
//   one    an aircraft takes a single one along, no second load (airops.gd). Planes do not spend it on a vehicle by themselves (bombs.gd)
//   above  explodes just above the ground: no crater, so it does not close a runway (repairs.gd)
//   drop   (planes) height for bombs in metres, where it is lower than for the others: the MC-130H would climb for a quarter of an hour
//   wave   [metres, damage]: the shock wave, on top of the blast. It runs outwards at the speed of sound and gets weaker with the distance (godot/scripts/shock.gd)
// GBU-43/B: 9.8 t, 8.5 t of explosive, known in detail. FOAB (2007, about 7 t, Russia claims four times the force) and the Chinese bomb (2019) were only shown in films: their numbers are estimates.
Object.assign(W,{
 moab:{n:'GBU-43/B MOAB',k:'bomb',guide:'point',dmg:20000,dt:'he',splash:200,rof:3,mag:1,rel:90,turn:.5,rng:3000,snd:'drop',one:1,above:1,wave:[520,700]},
 foab:{n:'FOAB thermobaric bomb',k:'bomb',guide:'point',dmg:18000,dt:'he',splash:210,rof:3,mag:1,rel:90,turn:.5,rng:3000,snd:'drop',one:1,above:1,wave:[560,750]},
 nbomb:{n:'Norinco large bomb',k:'bomb',guide:'point',dmg:15000,dt:'he',splash:170,rof:3,mag:1,rel:90,turn:.5,rng:3000,snd:'drop',one:1,above:1,wave:[440,600]}});
LOADS.names.giant='Largest bomb';LOADS.info.giant='One bomb that clears a whole flag or the defences around a base';
Object.assign(LOADS.sets.cn.bomber,{giant:[['nbomb',1]]});Object.assign(WINGS.sets.ru.sbomb,{giant:[['foab',1]]});
const GIANT={big:{cn:'nbomb',ru:'foab'}}; // what the project big2 gives (tech.gd); the US researches the plane instead
DR.ORDER.push('mc130');DR.MIX.mc130=.006;DR.NEED.mc130='air';DR.COST.mc130=15;
DR.def.mc130={n:'MC-130H Combat Talon II',only:'us',kind:'bomber',role:'Drops the MOAB out of its ramp, one for each flight',cls:'air',hp:1100,spd:140,minSpd:58,maxSpd:165,turnR:.4,r:13,cy:0,dom:'jet',w:['moab'],big:1,drop:6000,most:2,tickets:3,flares:30,stealth:1,air:8000,ew:.35,camD:62,camH:13};
for(const f of['us','cn','ru'])DR.u[f].mc130={};
BUILD_DR.mc130=t=>{const m=BUILD_DR.cargo(t);m.mz=[mz(m.g,0,-2,-10)];return m;};
// ---------------- models ----------------
DETAIL.us.mc130=(t,lo)=>{const m=caHerc(t,lo,1);m.mz=[mz(m.g,0,-1.6,-10.5)];return m;};
{const{S,ogive,each,GUN,LINE,INK,YEL,MGREY,GREY,OLIVE,sk,pl,lattice}=DETAIL.wkit;
// MOAB: green body, long pointed nose, two long wings at the middle, grid fins at the tail
DETAIL.wpn.moab=S(9.17,false,{lx:40,m:OLIVE,P:lo=>[[0,.04],[.05,.1],...ogive(.05,.1,2.3,.515,lo,.85),[6.7,.515],[7.3,.44,1],[9.17,.42]],paint:[[0,.16,GUN],[2.45,2.56,YEL],[7.3,9.17,GREY]],seam:[2.3,3.9,5.4,7.3,8.1],back:GUN,ink:pl(0xd8d6c0),
 fins:[[2,0,1.25,3.5,4.1,5.7,5.9,{t:.07,m:GREY,root:1}]],race:[[90,2.7,6.6,.16,.06],[-90,2.7,6.6,.16,.06]],win:[[7.5,7.8,0,.26,LINE,4]],txt:[[2.8,155,4],[2.8,25,4],[6.0,155,4]],bolt:[[2.34,24],[6.75,24],[7.34,24]],x:B=>lattice(B,4,45,.5,1.2,.95,.16,8.55,GREY,5)});
// FOAB: blunt barrel with a box of four broad fins
DETAIL.wpn.foab=S(7,false,{lx:36,m:sk(0x6d7565),P:lo=>[[0,.2],[.08,.34],...ogive(.08,.34,1.3,.56,lo,.8),[5.1,.56],[6.0,.42,1],[7,.36]],paint:[[0,.1,GUN],[1.55,1.66,pl(0x9a2c22)],[5.1,5.15,LINE]],seam:[1.3,2.9,5.1],back:GUN,lug:[2.3,3.3],lk:1.8,ink:pl(0xd8d6c0),
 fins:[[4,45,1.05,5.0,5.6,6.85,6.85,{t:.05,m:MGREY,root:1}]],txt:[[2.0,155,4],[2.0,25,4]],bolt:[[1.36,22],[5.16,22]]});
// Norinco: smaller, sand-coloured, round nose, four fins
DETAIL.wpn.nbomb=S(5.6,false,{lx:34,m:sk(0xb9a36a),P:lo=>[[0,.1],[.06,.2],...ogive(.06,.2,1.2,.48,lo,.8),[4.1,.48],[4.8,.36,1],[5.6,.32]],paint:[[0,.1,GUN],[1.35,1.44,pl(0x9a2c22)],[4.8,5.6,MGREY]],seam:[1.2,2.6,4.1],back:GUN,lug:[1.9,2.7],lk:1.6,
 fins:[[4,45,.9,4.0,4.5,5.45,5.45,{t:.045,m:MGREY,root:1}]],txt:[[1.7,155,4],[1.7,25,4]],bolt:[[1.26,20],[4.16,20]]});}
