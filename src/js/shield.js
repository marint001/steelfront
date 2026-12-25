'use strict';
// ================= automatic defence of ships and bases (Godot version only) =================
// Unused by the Electron game. The rules are in godot/scripts/shield.gd. Every gun and every launcher below picks its own target.
// guns: r = range (m), secs = seconds of fire in the magazine (rounds / rate of fire), rel = seconds to load it again.
//   p = chance a second to stop a missile, bomb or shell close by; q = the same against [sea drone, small drone, kamikaze drone]; dps = damage a second to aircraft and boats.
//   Machine guns have p 0. Only ships that carry them in reality have them: Arleigh Burke and Nimitz 25 mm and .50 cal, Gorshkov 14.5 mm, Type 051 twin 37 mm.
//   Type 055, Fujian and Kuznetsov have close-in guns only, Charles F. Adams and Kashin nothing but their main guns.
// msl: r = range, ch = targets at the same time, every = seconds between two launches, pk = chance to hit, mag / rel = missiles ready and seconds to load again,
//   bal = share of pk against ballistic missiles (none: cannot), need = only with this weapon on board, only = ballistic missiles only.
const SHIELD={
 guns:{
  phx:{n:'Phalanx',r:2200,secs:21,rel:60,p:.5,q:[.07,.1,.13],dps:150,snd:'c30'},          // 1,550 rounds at 4,500 a minute
  pj11:{n:'H/PJ-11',r:2500,secs:20,rel:60,p:.62,q:[.09,.12,.17],dps:200,snd:'c30'},       // 11 barrels, about 10,000 a minute
  palash:{n:'Palash',r:2500,secs:20,rel:60,p:.52,q:[.07,.1,.14],dps:170,snd:'c30'},      // two six-barrel guns, 10,000 a minute
  ak630:{n:'AK-630',r:2300,secs:26,rel:60,p:.45,q:[.065,.09,.12],dps:140,snd:'c30'},      // 2,000 rounds at 4,600 a minute
  cram:{n:'C-RAM Centurion',r:2400,secs:31,rel:60,p:.55,q:[.04,.1,.14],dps:130,snd:'c30'}, // 1,550 rounds at 3,000 a minute
  ld2000:{n:'LD-2000',r:2500,secs:24,rel:60,p:.57,q:[.04,.1,.15],dps:150,snd:'c30'},
  palma:{n:'Palma',r:2500,secs:20,rel:60,p:.57,q:[.04,.1,.15],dps:170,snd:'c30'},
  mk38:{n:'25 mm Mk 38',r:2400,secs:52,rel:30,p:0,q:[.045,.02,.02],dps:45,snd:'c30'},
  m2:{n:'.50 cal',r:1500,secs:35,rel:20,p:0,q:[.022,.02,.012],dps:14,snd:'mg'},
  mtpu:{n:'14.5 mm MTPU',r:1800,secs:35,rel:20,p:0,q:[.035,.02,.016],dps:22,snd:'mg'},
  aa37:{n:'twin 37 mm',r:2600,secs:40,rel:30,p:0,q:[.03,.014,.022],dps:35,snd:'c30'}},
 // [gun, x, y, z in the model, direction in degrees (0 = bow, 90 = left)]
 who:{
  ship:{us:{guns:[['phx',0,7.6,16.9,0],['phx',0,8.1,-25.7,180],['mk38',3.5,7.3,-1.6,90],['mk38',-3.5,7.3,-1.6,270],['m2',4.2,7.4,12.6,60],['m2',-4.2,7.4,12.6,300],['m2',4.3,7.9,-25.6,130],['m2',-4.3,7.9,-25.6,230]],msl:{r:15000,ch:4,every:1.4,pk:.5,mag:10,rel:60,bal:.6,need:'sm6'}},
        cn:{guns:[['pj11',0,8.1,17.2,0]],msl:{r:15000,ch:4,every:1.4,pk:.5,mag:10,rel:60,bal:.35},near:{w:'hhq10',r:6000,ch:2,every:1.2,pk:.5,mag:8,rel:60,at:[0,8.5,-24.4]}},
        ru:{guns:[['palash',4,7.8,-18.3,60],['palash',-4,7.8,-18.3,300],['mtpu',4.1,7.6,-24.6,110],['mtpu',-4.1,7.6,-24.6,250]],msl:{r:15000,ch:4,every:1.4,pk:.5,mag:12,rel:60,bal:.35}}},
  ship_old:{us:{guns:[],msl:{r:15000,ch:2,every:4,pk:.25,mag:8,rel:40}},cn:{guns:[['aa37',3.1,6.2,4.6,60],['aa37',-3.1,6.2,4.6,300],['aa37',2.9,6.2,-22,120],['aa37',-2.9,6.2,-22,240]],msl:{r:10000,ch:1,every:3,pk:.25,mag:8,rel:40}},ru:{guns:[],msl:{r:13000,ch:2,every:4,pk:.25,mag:8,rel:40}}},
  cv:{us:{guns:'phx',msl:{r:14000,ch:4,every:1.4,pk:.5,mag:16,rel:60}},cn:{guns:'pj11',msl:{r:9000,ch:4,every:1.2,pk:.5,mag:18,rel:60}},ru:{guns:'ak630',msl:{r:12000,ch:4,every:1.4,pk:.5,mag:16,rel:60}}},
  ciws:{us:{guns:[['cram']]},cn:{guns:[['ld2000']]},ru:{guns:[['palma']]}},
  pd:{all:{msl:{r:7000,ch:3,every:1.6,pk:.5,mag:8,rel:24}}},
  sam:{all:{msl:{r:14000,ch:3,every:2.4,pk:.5,mag:6,rel:32,bal:1}}},
  abm:{all:{msl:{r:90000,ch:2,every:2.5,pk:1.3,mag:4,rel:30,bal:1,only:true}}},
  aa:{all:{msl:{r:3500,ch:2,every:1.4,pk:.42,mag:4,rel:12}}}},
 w:{sm6:Object.assign({},W.sm2,{n:'SM-6',dmg:850,rng:80000,mag:4,rel:32,look:'sm2'})}};
for(const f of['us','cn','ru']){const C=SHIELD.who.cv[f],k=C.guns,Y=18.6;C.guns=[[k,-35.5,Y,84.4,320],[k,31,Y,68.4,40],[k,27.5,Y,-148.4,140],[k,-34.6,Y,-150.4,220]];}
Object.assign(SHIELD.who.cv.us,{guns:[...SHIELD.who.cv.us.guns,['mk38',32.6,17,69,60],['mk38',-36,17,-151,240],['m2',-36.6,17,79,270],['m2',-36.6,17,-145,270],['m2',28.6,17,-149,120],['m2',32.6,17,63,90]]});
for(const t in SHIELD.who)for(const f of['us','cn','ru'])if(!SHIELD.who[t][f])SHIELD.who[t][f]=SHIELD.who[t].all;
for(const t in SHIELD.who)delete SHIELD.who[t].all;
for(const k of['sm2','sm1','sm6','volna','essm','kinzhal_n'])(SHIELD.w[k]||W[k]).surf=true; // these can also be fired at ships, with a small warhead
Object.assign(DR.COST,{ship:26,cv:60});
