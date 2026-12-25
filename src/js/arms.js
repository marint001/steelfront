'use strict';
// ================= extra weapons of the Godot version =================
// Unused by the Electron game. `ARMS.w` are added to the weapon table and `ARMS.units.<faction>.<unit>` replaces that unit's weapon list when
// tools/export_godot.mjs writes the tables. `anti`: the AI uses it against ships only. `look`: which model in detail_weapons.js, if not its own key.
const ARMS={
 w:{
  aim120:{n:'AIM-120D AMRAAM',k:'missile',dmg:620,dt:'he',splash:8,spd:1200,rof:1,mag:4,rel:22,rng:38000,lock:'air',lockT:1.5,turn:2.4,snd:'launch'},
  r77:{n:'R-77M missile',k:'missile',dmg:650,dt:'he',splash:8,spd:1200,rof:1,mag:4,rel:22,rng:38000,lock:'air',lockT:1.5,turn:2.4,snd:'launch'},
  gbu32:{n:'GBU-32 JDAM, 1,000 lb',k:'bomb',guide:'point',dmg:1050,dt:'he',splash:26,rof:.7,mag:4,rel:24,turn:.8,rng:3000,snd:'drop',look:'jdam'},
  lrasm:{n:'AGM-158C LRASM',k:'missile',dmg:1700,dt:'he',splash:20,spd:330,rof:2,mag:2,rel:60,rng:60000,lock:'ground',lockT:1.8,turn:1.4,snd:'launch',anti:true},
  yj12:{n:'YJ-12 anti-ship missile',k:'missile',dmg:1700,dt:'he',splash:20,spd:900,rof:2,mag:2,rel:65,rng:55000,lock:'ground',lockT:1.8,turn:1.2,snd:'launch',anti:true},
  kh32:{n:'Kh-32 anti-ship missile',k:'missile',dmg:1900,dt:'he',splash:22,spd:1000,rof:2,mag:2,rel:70,rng:60000,lock:'ground',lockT:1.8,turn:1.1,snd:'launch',anti:true}},
 look:{b52l:'mk82',h6l:'b250',t16l:'f250',amraam:'aim120'},
 units:{us:{ship:['mk45','toma','sm2','sm6'],jet:['gau22','aim9','gbu32','aim120'],bomber:['mk84','gbu57','lrasm']},cn:{bomber:['fab250c','ls500','yj12']},ru:{jet:['gsh30','r74','kab500','r77'],bomber:['fab500','fab3000','kh32']}}};
