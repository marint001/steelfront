'use strict';
// ================= loadouts of jets, bombers and ships (Godot version only) =================
// Unused by the Electron game. `LOADS.w` are extra weapons, `LOADS.wpn` their models, `LOADS.sets.<faction>.<unit>` the loadouts next to "mix"
// (the unit's own weapon list): [weapon, how many]. Reload time grows with the number. `arm`: homes on radars only.
const LOADS={
 names:{mix:'Mixed',a2a:'Air to air',a2g:'Air to ground',sead:'SEAD',bomb:'Bombs',guided:'Guided bombs',ship:'Anti-ship',air:'Air defence',land:'Land attack'},
 info:{mix:'A bit of everything',a2a:'Hunts aircraft',a2g:'Against vehicles and buildings',sead:'Destroys radars and air defences',bomb:'As many bombs as it can carry',guided:'Few bombs, exact hits',ship:'Hunts ships',air:'Shields the area against aircraft',land:'Cruise missiles against bases'},
 w:{
  harm:{n:'AGM-88G AARGM-ER',k:'missile',dmg:900,dt:'he',splash:14,spd:1100,rof:1.5,mag:4,rel:50,rng:30000,lock:'ground',lockT:1.2,turn:2,snd:'launch',arm:true},
  ld10:{n:'LD-10 anti-radar missile',k:'missile',dmg:850,dt:'he',splash:13,spd:1150,rof:1.5,mag:4,rel:50,rng:28000,lock:'ground',lockT:1.2,turn:2,snd:'launch',arm:true},
  kh58:{n:'Kh-58UShK anti-radar missile',k:'missile',dmg:1000,dt:'he',splash:15,spd:1200,rof:1.5,mag:4,rel:55,rng:32000,lock:'ground',lockT:1.3,turn:1.8,snd:'launch',arm:true},
  shrike:{n:'AGM-45 Shrike',k:'missile',dmg:650,dt:'he',splash:12,spd:700,rof:1.5,mag:4,rel:50,rng:14000,lock:'ground',lockT:1.8,turn:1.4,snd:'launch',arm:true},
  sdb2:{n:'GBU-53/B StormBreaker',k:'missile',dmg:600,dt:'at',splash:7,spd:270,rof:.8,mag:8,rel:40,rng:12000,lock:'ground',lockT:.8,turn:1.8,snd:'drop'},
  tl20:{n:'TL-20 small guided bomb',k:'missile',dmg:600,dt:'at',splash:7,spd:270,rof:.8,mag:8,rel:40,rng:11500,lock:'ground',lockT:.8,turn:1.8,snd:'drop'},
  kh38:{n:'Kh-38M missile',k:'missile',dmg:1150,dt:'at',splash:11,spd:620,rof:1,mag:4,rel:40,rng:14000,lock:'ground',lockT:1,turn:2,snd:'launch'},
  agm65:{n:'AGM-65 Maverick',k:'missile',dmg:900,dt:'at',splash:8,spd:340,rof:1.2,mag:4,rel:35,rng:9000,lock:'ground',lockT:1.3,turn:2.2,snd:'launch'},
  aim7:{n:'AIM-7E Sparrow',k:'missile',dmg:560,dt:'he',splash:9,spd:1000,rof:1.2,mag:4,rel:25,rng:20000,lock:'air',lockT:1.8,turn:1.7,snd:'launch'},
  r60:{n:'R-60 missile',k:'missile',dmg:420,dt:'he',splash:6,spd:800,rof:.8,mag:4,rel:15,rng:6500,lock:'air',lockT:.8,turn:3.4,snd:'launch'},
  mst:{n:'Maritime Strike Tomahawk',k:'missile',dmg:1800,dt:'he',splash:22,spd:300,rof:2.5,mag:6,rel:70,rng:60000,lock:'ground',lockT:1.5,turn:1.2,vls:true,snd:'launch',anti:true,look:'toma'},
  yj18:{n:'YJ-18A anti-ship missile',k:'missile',dmg:1700,dt:'he',splash:20,spd:520,rof:2.5,mag:6,rel:70,rng:55000,lock:'ground',lockT:1.5,turn:1.2,vls:true,snd:'launch',anti:true,look:'cj10'},
  k54:{n:'3M-54 Kalibr anti-ship',k:'missile',dmg:1700,dt:'he',splash:20,spd:520,rof:2.5,mag:6,rel:70,rng:55000,lock:'ground',lockT:1.5,turn:1.2,vls:true,snd:'launch',anti:true,look:'kalibr'}},
 sets:{
  us:{jet:{a2a:[['gau22'],['aim9',4],['aim120',8]],a2g:[['gau22'],['aim9',2],['gbu32',6],['sdb2',8]],sead:[['gau22'],['aim9',2],['harm',4],['sdb2',4]]},
      jet_old:{a2a:[['m61a'],['aim9e',4],['aim7',4]],a2g:[['m61a'],['agm65',4],['mk82',12]],sead:[['m61a'],['aim9e',2],['shrike',4],['mk82',6]]},
      bomber:{bomb:[['mk84',28]],guided:[['gbu32',16],['gbu57',2]],ship:[['lrasm',8]]},
      ship:{air:[['mk45'],['sm2',10],['sm6',6]],land:[['mk45'],['toma',8],['sm2',2]],ship:[['mk45'],['mst',6],['sm2',2],['sm6',2]]},ship_old:{air:[['mk42'],['sm1',10]],ship:[['mk42'],['harp',8],['sm1',2]]}},
  cn:{jet:{a2a:[['pl10',4],['pl15',8]],a2g:[['pl10',2],['ls6',4],['tl20',8]],sead:[['pl10',2],['ld10',4],['tl20',4]]},
      jet_old:{a2a:[['g301'],['pl5',4]],a2g:[['g301'],['r57',32],['b250',4]]},
      bomber:{bomb:[['fab250c',44]],guided:[['ls500',12]],ship:[['yj12',6]]},
      ship:{air:[['hpj38'],['hhq9',14]],land:[['hpj38'],['cj10',8],['hhq9',2]],ship:[['hpj38'],['yj18',6],['hhq9',4]]},ship_old:{air:[['pj33'],['hhq7',16]],ship:[['pj33'],['hy2',6],['hhq7',4]]}},
  ru:{jet:{a2a:[['gsh30'],['r74',4],['r77',8]],a2g:[['gsh30'],['r74',2],['kab500',4],['kh38',4]],sead:[['gsh30'],['r74',2],['kh58',4],['kab500',2]]},
      jet_old:{a2a:[['g23l'],['r13',4],['r60',4]],a2g:[['g23l'],['s5',32],['f250',6]]},
      bomber:{bomb:[['fab500',28]],guided:[['fab3000',5]],ship:[['kh32',5]]},
      ship:{air:[['a192'],['redut',14]],land:[['a192'],['kalibr',8],['redut',2]],ship:[['a192'],['k54',6],['redut',4]]},ship_old:{air:[['ak726'],['volna',10]],ship:[['ak726'],['p15',8],['volna',2]]}}}};
