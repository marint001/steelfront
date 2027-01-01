'use strict';
// ================= base defences the player buys and places =================
// Used by the Godot version only (godot/scripts/forts.gd has the rules). `FORT.items` is what can be built, `FORT.def` the new structures,
// `FORT.u` their names and weapons per country; tools/export_godot.mjs merges them into the exported tables.
// items: cost in supply (scaled with the army size), t seconds to build, tech = research id, up = what it can replace, flag = may also stand at a flag,
// g = group for the AI, r = the range shown on the map in metres, cap = how many of this type at a base and at a flag or bridge (City defence: no limit on air defences)
const FORT={
 items:{
  aaa:{cost:14,t:60,tech:'gun1',flag:1,g:'gun',r:2400,cap:[6,3],info:'Shoots at aircraft, not at missiles'},
  ciws:{cost:26,t:75,tech:'gun2',flag:1,g:'gun',r:2400,cap:[6,2],up:['aaa'],info:'Also shoots down missiles, cruise missiles, bombs, rockets'},
  msl:{cost:24,t:90,tech:'msl1',flag:1,g:'msl',r:24000,cap:[3,1],info:'Long range against aircraft, cannot stop missiles'},
  pd:{cost:30,t:90,tech:'msl2',flag:1,g:'msl',r:7000,cap:[3,2],up:['msl'],info:'Short range, stops aircraft and missiles'},
  sam:{cost:55,t:120,tech:'bat2',flag:1,g:'msl',r:40000,cap:[2,1],up:['msl'],info:'Long range, also stops missiles within 14 km'},
  abm:{cost:70,t:150,tech:'abm2',g:'abm',r:90000,cap:[1,0],info:'Stops ballistic missiles only'},
  rdo:{cost:14,t:60,tech:'',flag:1,g:'rad',r:30000,cap:[1,1],info:'Finds aircraft within 30 km, cruise missiles 20 km'},
  rdn:{cost:28,t:90,tech:'rad2',flag:1,g:'rad',r:60000,cap:[1,1],up:['rdo'],info:'Aircraft 60 km, cruise missiles 30 km, drones 9 km'},
  jmst:{cost:22,t:75,tech:'jms2',flag:1,g:'jam',r:2000,cap:[1,1],info:'Radio drones fail within 2 km'},
  // the watchtower: finds ground forces, so a side does not need spy drones everywhere. Ranges in godot/scripts/watch.gd
  wtow:{cost:30,t:75,tech:'wat1',flag:1,g:'wat',r:20000,cap:[1,1],info:'Sees vehicles within 20 km, soldiers 8 km, aircraft 25 km'},
  // against ground forces. near (weapons) = too close to fire
  mgp:{cost:6,t:30,tech:'',flag:1,g:'gnd',r:1900,cap:[6,3],info:'Stops soldiers, cars and carriers, slow against tanks'},
  atgm:{cost:16,t:45,tech:'atg1',flag:1,g:'gnd',r:4000,cap:[4,2],info:'Guided missiles that destroy tanks within 4 km'},
  mort:{cost:14,t:45,tech:'mor1',flag:1,g:'ind',r:7000,cap:[4,2],info:'Shells spotted ground forces within 7 km, over hills'},
  rkp:{cost:60,t:120,tech:'rkp1',g:'ind',r:20000,cap:[2,0],info:'Rockets at spotted ground forces, up to 20 km or more'},
  // a depot in the field: loads drone trucks and mends vehicles and helicopters around it, also at a flag that was taken
  dep:{cost:40,t:90,tech:'dep1',flag:1,g:'dep',r:260,cap:[1,1],info:'Loads drone trucks, repairs vehicles and helicopters near it'},
  // two helicopters land on it instead of hovering (godot/scripts/helipads.gd)
  hpad:{cost:16,t:60,tech:'pad1',flag:1,g:'pad',r:1500,cap:[3,2],info:'Two helicopters wait here on the ground and are repaired'},
  // launches light spy drones that look after themselves (godot/scripts/lite.gd, src/js/lite.js)
  dpad:{cost:10,t:40,tech:'lite',flag:1,g:'spy',r:14000,cap:[1,1],info:'Its spy drone watches enemies and artillery targets by itself'},
  rds:{cost:5,t:30,tech:'rds2',flag:1,g:'eye',r:3000,cap:[8,4],info:'Warns: drones 3-10 km, aircraft and incoming fire 8 km'},
  // most = so many for the whole side
  lab:{cost:110,t:180,tech:'',g:'lab',r:0,most:2,info:'One more research project at the same time. 2 at most'},
  // second runway of an airbase: it has one place there, stands from the start of the work and opens when `t` seconds of work are done (godot/scripts/forts.gd)
  strip:{cost:180,t:420,tech:'rwy2',g:'run',r:0,cap:[1,0],info:'Planes land here. The base takes half as many defences again'},
  // City defence only (godot/scripts/city.gd): make = supply a second, before the factor for the army size; cap as above
  mine:{cost:45,t:60,tech:'',g:'eco',r:0,cap:[3,2],make:.05,info:'Earns supply. The enemy goes for it'},
  fact:{cost:120,t:120,tech:'',g:'eco',r:0,cap:[1,1],make:.16,info:'Earns supply like three mines. The enemy goes for it'}},
 def:{
  aaa:{n:'',s:'AA GUN',hp:700,r:4.5,w:[],aux:true},msl:{n:'',s:'SAM',hp:1100,r:7,w:[],aux:true},
  rdo:{n:'',s:'RADAR',hp:900,r:6,w:[],aux:true},rdn:{n:'',s:'RADAR',hp:1300,r:7,w:[],aux:true},jmst:{n:'',s:'JAMMER',hp:900,r:6,w:[],aux:true},wtow:{n:'',s:'WATCHTOWER',hp:650,r:4.2,w:[],aux:true},mgp:{n:'',s:'MG POST',hp:300,r:2.6,w:[],aux:true},atgm:{n:'',s:'AT POST',hp:300,r:2.8,w:[],aux:true},mort:{n:'',s:'MORTAR',hp:420,r:3.4,w:[],aux:true},rkp:{n:'',s:'ROCKETS',hp:800,r:6.2,w:[],aux:true},rds:{n:'',s:'SMALL RADAR',hp:220,r:1.7,w:[],aux:true},dep:{n:'',s:'DEPOT',hp:900,r:6.5,w:[],aux:true},hpad:{n:'',s:'HELIPAD',hp:1500,r:20.5,w:[],aux:true},lab:{n:'',s:'RESEARCH',hp:2200,r:12,w:[],aux:true},mine:{n:'',s:'MINE',hp:1300,r:9,w:[],aux:true},fact:{n:'',s:'FACTORY',hp:2600,r:14,w:[],aux:true},strip:{n:'',s:'RUNWAY',hp:6000,r:22,w:[],aux:true}},
 u:{us:{aaa:{n:'M167 Vulcan Gun',w:['vads_t']},msl:{n:'HAWK Battery',w:['hawk']},rdo:{n:'AN/TPS-43 Radar'},rdn:{n:'Sentinel A4 Radar'},wtow:{n:'Watchtower, PPS-5 Radar'},mgp:{n:'M2 .50 Cal Post',w:['m2p']},atgm:{n:'TOW Missile Post',w:['tow2p']},mort:{n:'M120 Mortar Pit',w:['m120']},rkp:{n:'M26 Rocket Outpost',w:['m26p']},rds:{n:'RPS-42 Small Radar'},jmst:{n:'Jammer Station'},dep:{n:'Supply Depot'},hpad:{n:'Helipad'},lab:{n:'Research Centre'},mine:{n:'Mine'},fact:{n:'Factory'},strip:{n:'Second Runway'}},
  cn:{aaa:{n:'Type 74 Twin 37mm Gun',w:['g37_t']},msl:{n:'HQ-2 Battery',w:['hq2']},rdo:{n:'JY-8 Radar'},rdn:{n:'YLC-8E Radar'},wtow:{n:'Watchtower, Type 374 Radar'},mgp:{n:'QJZ-89 Gun Post',w:['qjzp']},atgm:{n:'HJ-8E Missile Post',w:['hj8p']},mort:{n:'Type 55 Mortar Pit',w:['pp55']},rkp:{n:'122mm Rocket Outpost',w:['r122p']},rds:{n:'SR72 Small Radar'},jmst:{n:'Jammer Station'},dep:{n:'Supply Depot'},hpad:{n:'Helipad'},lab:{n:'Research Centre'},mine:{n:'Mine'},fact:{n:'Factory'},strip:{n:'Second Runway'}},
  ru:{aaa:{n:'ZU-23-2 Gun',w:['zu23']},msl:{n:'S-75 Dvina Battery',w:['s75']},rdo:{n:'P-18 Radar'},rdn:{n:'Nebo-M Radar'},wtow:{n:'Watchtower, Kredo Radar'},mgp:{n:'Kord Gun Post',w:['kordp']},atgm:{n:'Kornet Missile Post',w:['kornp']},mort:{n:'2S12 Sani Mortar Pit',w:['sani']},rkp:{n:'Grad Rocket Outpost',w:['gradp']},rds:{n:'Repeynik Small Radar'},jmst:{n:'Pole-21 Jammer'},dep:{n:'Supply Depot'},hpad:{n:'Helipad'},lab:{n:'Research Centre'},mine:{n:'Mine'},fact:{n:'Factory'},strip:{n:'Second Runway'}}},
 w:{
  // posts against ground forces. mort = a high arc whose charge fits the distance (game.gd, `lob`)
  m2p:Object.assign({},W.m2,{rng:1900,spread:.002,mag:200}),qjzp:Object.assign({},W.qjz,{rng:1900,spread:.002,mag:200}),kordp:Object.assign({},W.kord,{rng:1900,spread:.002,mag:200}),
  tow2p:{n:'BGM-71E TOW 2A',k:'missile',dmg:900,dt:'at',splash:6,spd:300,rof:1,mag:1,rel:13,rng:3800,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'tow'},
  hj8p:{n:'HJ-8E missile',k:'missile',dmg:850,dt:'at',splash:6,spd:270,rof:1,mag:1,rel:12,rng:4000,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'hj8'},
  kornp:{n:'9M133 Kornet',k:'missile',dmg:1000,dt:'at',splash:6,spd:280,rof:1,mag:1,rel:14,rng:5000,lock:'ground',lockT:1.2,turn:1.8,snd:'launch',look:'kornet'},
  m120:{n:'120mm mortar M120',k:'shell',dmg:300,dt:'he',splash:19,spd:270,g:9.8,rof:6,mag:1,rel:0,rng:7200,near:250,spread:.004,snd:'arty',indirect:true,mort:true},
  pp55:{n:'120mm mortar Type 55',k:'shell',dmg:290,dt:'he',splash:19,spd:250,g:9.8,rof:5.6,mag:1,rel:0,rng:5700,near:250,spread:.005,snd:'arty',indirect:true,mort:true},
  sani:{n:'120mm mortar 2S12',k:'shell',dmg:310,dt:'he',splash:19,spd:268,g:9.8,rof:6,mag:1,rel:0,rng:7100,near:300,spread:.0045,snd:'arty',indirect:true,mort:true},
  m26p:Object.assign({},W.m26,{rel:26,near:2500,look:'m26'}),r122p:Object.assign({},W.r122c,{rel:40,near:2500,look:'r122c'}),gradp:Object.assign({},W.grad,{rel:40,near:2500,look:'grad'}),
  vads_t:Object.assign({},W.vads,{rng:2200}),g37_t:Object.assign({},W.g37,{rng:2600}),zu23:Object.assign({},W.azp23,{n:'Twin 23mm ZU-23-2',rof:.06,mag:100,rng:2400}),
  hawk:{n:'MIM-23 HAWK',k:'missile',dmg:600,dt:'he',splash:14,spd:850,rof:3,mag:3,rel:32,rng:24000,lock:'air',lockT:1.5,turn:2.1,snd:'launch'},
  hq2:{n:'HQ-2 missile',k:'missile',dmg:900,dt:'he',splash:20,spd:950,rof:5,mag:2,rel:36,rng:24000,lock:'air',lockT:1.5,turn:1.5,snd:'launch'},
  s75:{n:'S-75 missile',k:'missile',dmg:900,dt:'he',splash:20,spd:950,rof:5,mag:2,rel:36,rng:24000,lock:'air',lockT:1.5,turn:1.5,snd:'launch'}}};
{
const{M,sandbags,truckBits,lattice,container,aircon,rod,ball}=DETAIL.kit;
// gravel pad with a foot into the ground for slopes, and a broken ring of sandbags around it
function pit(g,m,R,n,skip,lo,rows=5){cyl(g,R+.6,R+.6,1.5,dm('plain',0x8a8268),0,-.65,0,'y',lo?10:28);for(let k=0;k<n;k++){if(skip.includes(k))continue;const a=(k+.5)/n*Math.PI*2,w=2*R*Math.tan(Math.PI/n);if(lo){const q=grp(g,Math.sin(a)*R,.1,Math.cos(a)*R);q.rotation.y=a;box(q,w,rows*.19,.4,m.sb,0,rows*.095,0);}else{const q=grp(g,0,.1,0);sandbags(q,Math.sin(a)*R,Math.cos(a)*R,a,w,m,rows);}}}
const crate=(g,m,x,y,z,k=0,s=1)=>cbox(g,.5*s,.4*s,1.1*s,m.bx[k],x,y+.2*s,z,.02);
function plate(p,m,x,y,z,w,h,ry=0){const q=grp(p,x,y,z);q.rotation.y=ry;box(q,w,h,.05,m,0,0,0);return q;}
// two spoked trailer wheels on an axle
function axle(p,m,x,z,r,lo){for(const s of[-1,1]){cyl(p,r,r,.22,dm('rubber',0x1d1d1b),s*x,r+.1,z,'x',lo?8:20);if(!lo){cyl(p,r*.6,r*.5,.05,m.st,s*(x+.12),r+.1,z,'x',14);cyl(p,r*.2,r*.18,.06,m.dk,s*(x+.15),r+.1,z,'x',8);}}if(!lo)rod(p,[-x,r+.1,z],[x,r+.1,z],.05,.05,m.dk,6);}
const team=t=>dm('team',TEAM[t].col);
// one missile standing on a rail, nose along +z, taken from detail_weapons.js
function round(p,k,lo,x,y,z){const g=DETAIL.wpn[k](lo).g;g.position.set(x,y,z);p.add(g);return g;}
const F={
 // watchtower: a mast or tower with a cabin, a camera head and a turning ground radar on top
 wtow(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),wh=dm('plain',0xcfd0c8),H=f==='cn'?22:24;pit(g,m,3.6,10,[4,5],lo,4);
  if(f==='cn'){cyl(g,1.25,1.7,H,m.wl,0,H/2,0,'y',lo?8:24);if(!lo){for(let k=0;k<5;k++)for(const s of[-1,1])box(g,.35,.7,.1,m.gl,s*.0,3+k*4,s*(1.68-k*.09));for(const y of[7,14,21])cyl(g,1.48-y*.012,1.5-y*.012,.18,m.tr,0,y,0,'y',24);box(g,1,2,.12,m.dr,0,1.1,1.68);}}
  else if(lo){for(const a of[-1,1])for(const b of[-1,1])rod(g,[a*1.3,.1,b*1.3],[a*.7,H,b*.7],.12,.1,m.st,4);}
  else{lattice(g,0,0,.1,H,2.5,1.35,9,m.st,.075);for(let k=0;k<22;k++)box(g,.42,.04,.04,m.gr,0,.8+k*1.05,1.22-k*.026);if(f==='us')for(let k=0;k<4;k++){const a=k*Math.PI/2+.785;rod(g,[Math.sin(a)*.8,H*.8,Math.cos(a)*.8],[Math.sin(a)*3.5,.1,Math.cos(a)*3.5],.018,.018,m.dk,4);}}
  // cabin with windows all round, a gallery and a roof
  const R=f==='cn'?2.1:1.6;if(f==='cn'){cyl(g,R,R-.5,.5,m.tr,0,H+.1,0,'y',lo?8:24);cyl(g,R,R,1.1,m.wl,0,H+.9,0,'y',lo?8:24);cyl(g,R-.06,R-.06,.9,m.gl,0,H+1.85,0,'y',lo?8:24);cyl(g,R+.35,R+.35,.22,m.tr,0,H+2.4,0,'y',lo?8:24);}
  else{cbox(g,R*2+.9,.16,R*2+.9,m.st,0,H+.05,0,.02);cbox(g,R*2,1.1,R*2,pt,0,H+.65,0,lo?.001:.04);box(g,R*2-.12,.95,R*2-.12,m.gl,0,H+1.65,0);cbox(g,R*2+.5,.18,R*2+.5,m.tr,0,H+2.25,0,.03);
   if(!lo){for(const a of[-1,1])for(const b of[-1,1]){box(g,.12,1,.12,pt,a*(R-.06),H+1.65,b*(R-.06));rod(g,[a*(R+.4),H+.1,b*(R+.4)],[a*(R+.4),H+1.1,b*(R+.4)],.03,.03,m.st,5);}for(const s of[-1,1]){rod(g,[-R-.4,H+1.1,s*(R+.4)],[R+.4,H+1.1,s*(R+.4)],.025,.025,m.st,5);rod(g,[s*(R+.4),H+1.1,-R-.4],[s*(R+.4),H+1.1,R+.4],.025,.025,m.st,5);}}}
  box(g,f==='cn'?1.6:R*2+.04,.28,f==='cn'?R*2+.04:R*2+.04,tm,0,H+.5,0);
  const d=grp(g,0,H+2.9,0);cyl(d,.16,.2,.8,m.gr,0,0,0,'y',lo?6:14);cbox(d,f==='ru'?1.9:1.5,f==='ru'?.6:.8,.28,wh,0,.65,.1,.04);if(!lo){box(d,f==='ru'?1.7:1.3,.04,.03,m.gr,0,.65,.25);cbox(d,.5,.4,.4,m.gr,0,.6,-.2,.03);}
  if(!lo){const c=grp(g,.9,H+2.75,.9);cyl(c,.05,.05,.5,m.st,0,0,0,'y',8);ball(c,.2,.2,.2,wh,0,.42,0,12,8);cyl(c,.1,.1,.04,m.gl,0,.42,.19,'z',12);cyl(g,.025,.012,3,m.gr,-1.1,H+3.9,-1.1,'y',5);ball(g,.09,.09,.09,m.rd,-1.1,H+5.4,-1.1,8,6);
   cbox(g,1.2,1.1,1.8,m.bx[1],-2.5,.7,-.9,.05);for(let k=0;k<4;k++)box(g,.04,.06,1.1,m.dk,-1.88,.45+k*.17,-.9);crate(g,m,2.4,.1,-1,0,1.1);crate(g,m,2.4,.54,-1,1,1.1);rod(g,[-1.9,.2,-.6],[-.9,.3,-.4],.04,.04,m.dk,5);}
  return{g,dish:d,camoScale:2};},
 // heavy machine gun behind sandbags: tripod, receiver, long barrel, ammunition box, shield
 mgp(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),gun=dm('metal',0x2b2d2c),br=dm('metal',0x9a7b3c);pit(g,m,2.1,8,[3,4],lo,5);
  const tu=grp(g,0,1.12,0);for(const a of[0,2.5,-2.5])rod(g,[0,1.05,0],[Math.sin(a)*.95,.12,Math.cos(a)*.95],.05,.04,pt,lo?4:8);cyl(g,.09,.11,.22,m.st,0,1.02,0,'y',lo?6:14);
  const pv=grp(tu,0,.1,0);cbox(pv,.15,.2,f==='us'?.72:.62,gun,0,0,-.1,.02);const L=f==='us'?1.15:1.25;cyl(pv,.027,.021,L,gun,0,.02,.26+L/2,'z',lo?5:12);
  if(f==='us')cyl(pv,.045,.045,.36,m.st,0,.02,.42,'z',lo?5:14);else cyl(pv,.036,.036,.3,m.st,0,-.05,.5,'z',lo?5:12);cyl(pv,.04,.032,f==='us'?.08:.2,gun,0,.02,.26+L,'z',lo?5:12);
  cbox(pv,.2,.26,.36,pt,-.24,-.04,.02,.02);const sh=grp(pv,0,.12,.34);for(const s of[-1,1]){const q=plate(sh,pt,s*.36,0,0,.5,.8,s*.25);if(!lo)box(q,.3,.07,.06,m.dk,0,.22,0);}box(sh,.26,.25,.05,pt,0,-.28,.05);
  if(!lo){for(let k=0;k<5;k++)cyl(pv,.012,.012,.13,br,-.13+k*.012,.07,.0+k*.03-.06,'x',6);for(const s of[-1,1])rod(pv,[s*.07,0,-.46],[s*.07,.13,-.5],.014,.014,m.dk,6);box(pv,.03,.07,.02,m.dk,0,.14,-.36);
   crate(g,m,-1.1,.1,-.9,0,.7);crate(g,m,-1.1,.38,-.9,1,.7);crate(g,m,1.15,.1,-.7,2,.7);}
  box(g,1.1,.12,.12,tm,0,1.08,2.1);const q=mz(pv,0,.02,.3+L);return{g,turret:tu,pivot:pv,mz:[q],camoScale:3};},
 // guided anti-tank missiles: launch tube with sight on a tripod, spare rounds in their tubes
 atgm(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),dk=dm('plain',P.dark),ol=dm('plain',f==='us'?0x59603f:f==='cn'?0x6d7560:0x4d5738);pit(g,m,2.3,8,[3,4],lo,4);
  const h=f==='ru'?.8:1.0,tu=grp(g,0,h,0);for(const a of[0,2.3,-2.3])rod(g,[0,h,0],[Math.sin(a)*1.0,.12,Math.cos(a)*1.0],.05,.04,pt,lo?4:8);cyl(g,.12,.14,.2,m.st,0,h-.06,0,'y',lo?6:16);
  const pv=grp(tu,0,.28,0),R=f==='us'?.115:f==='cn'?.085:.085,L=f==='us'?2.1:f==='cn'?1.55:1.3,y=f==='ru'?.24:.1;cyl(pv,R,R,L,ol,0,y,.15,'z',lo?6:20);
  if(!lo){for(const z of[-.42,.42])cyl(pv,R*1.12,R*1.12,.05,dk,0,y,.15+z*L,'z',20);cyl(pv,R*1.25,R*1.02,.14,dk,0,y,.15-L/2,'z',20);cyl(pv,R*.8,R*.8,.02,m.dk,0,y,.16+L/2,'z',16);}
  cbox(pv,.3,.34,.42,pt,f==='ru'?0:.28,f==='ru'?-.08:.06,.05,.03);box(pv,.18,.12,.03,m.gl,f==='ru'?0:.28,f==='ru'?-.04:.12,.27);cbox(pv,.26,.16,.5,dk,0,-.12,0,.02);
  if(!lo){rod(pv,[f==='ru'?-.1:.28,.02,-.16],[f==='ru'?-.1:.28,.02,-.34],.035,.03,m.dk,8);cbox(tu,.2,.2,.2,dk,-.22,.08,-.1,.02);}
  for(let k=0;k<(lo?1:3);k++)cyl(g,R,R,L*.95,ol,-1.35+k*R*2.15,.12+R,-.5,'z',lo?6:16);if(!lo){for(const z of[-.6,.5])box(g,.75,.05,.08,m.bx[1],-1.13,.13,-.5+z);crate(g,m,1.3,.1,-.8,0);crate(g,m,1.3,.5,-.8,1);}
  box(g,1.1,.12,.12,tm,0,.88,2.3);const q=mz(pv,0,y,.2+L/2);return{g,turret:tu,pivot:pv,mz:[q],camoScale:3};},
 // 120 mm mortar: base plate, tube, two legs with the elevation screw, rounds and crates in the pit
 mort(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),gun=dm('metal',0x343735),br=dm('metal',0x7d8060);pit(g,m,2.9,10,[4,5],lo,5);
  const tu=grp(g,0,.14,0);cyl(tu,.42,.5,.12,m.st,0,.04,-.35,'y',lo?8:24);if(!lo)for(let k=0;k<6;k++){const a=k*Math.PI/3;box(tu,.05,.08,.4,m.dk,Math.sin(a)*.25,.12,-.35+Math.cos(a)*.25);}
  const pv=grp(tu,0,.18,-.35),L=f==='us'?1.75:1.85;cyl(pv,.082,.09,L,gun,0,0,L/2,'z',lo?6:20);cyl(pv,.105,.1,.22,m.st,0,0,.14,'z',lo?6:18);if(!lo){cyl(pv,.095,.095,.06,m.st,0,0,L-.05,'z',20);cyl(pv,.066,.066,.02,m.dk,0,0,L+.002,'z',16);for(const z of[.95,1.2])cyl(pv,.1,.1,.08,pt,0,0,z,'z',18);}
  for(const s of[-1,1])rod(tu,[s*.06,1.22,.28],[s*.5,.02,.75],.035,.03,pt,lo?4:8);if(!lo){rod(tu,[-.3,.55,.53],[.3,.55,.53],.02,.02,m.st,6);rod(tu,[0,.6,.5],[0,1.25,.25],.03,.03,m.st,8);cbox(tu,.1,.12,.1,m.dk,-.17,1.2,.28,.01);}
  if(!lo){for(let k=0;k<7;k++){const x=-1.75+(k%4)*.2,z=-.9+(k>3?.25:0);cyl(g,.06,.06,.36,br,x,.42,z,'y',12);cyl(g,.012,.06,.16,br,x,.68,z,'y',10);cyl(g,.03,.05,.16,m.st,x,.16,z,'y',8);}crate(g,m,1.7,.1,-.9,0,1.1);crate(g,m,1.7,.54,-.9,1,1.1);crate(g,m,1.85,.1,.5,2,1);}else box(g,.8,.5,.5,m.bx[0],-1.5,.35,-.8);
  box(g,1.2,.12,.12,tm,0,1.08,2.9);const q=mz(pv,0,0,L+.05);return{g,turret:tu,pivot:pv,mz:[q],camoScale:3};},
 // rocket artillery without the truck: the launcher on a turntable bolted to the ground, a control cabin, spare rockets
 rkp(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),dk=dm('plain',P.dark),ho=dm('plain',0x141513);pit(g,m,5.6,12,[5,6],lo,4);
  cyl(g,1.9,2.0,.35,m.cn,0,.2,0,'y',lo?10:30);for(let k=0;k<4;k++){const a=k*Math.PI/2+.785;rod(g,[Math.sin(a)*1.2,.5,Math.cos(a)*1.2],[Math.sin(a)*2.9,.22,Math.cos(a)*2.9],.13,.1,pt,lo?4:8);if(!lo)cyl(g,.34,.34,.08,m.st,Math.sin(a)*2.9,.14,Math.cos(a)*2.9,'y',16);}
  const tu=grp(g,0,.4,0);cyl(tu,1.0,1.1,.35,m.st,0,.15,0,'y',lo?8:26);for(const s of[-1,1])prism(tu,[[-1.3,.3],[.7,.3],[-.5,1.45],[-1.1,1.45]],s*.85-.07,s*.85+.07,pt);box(tu,1.76,.14,.8,tm,0,.38,.5);
  const pv=grp(tu,0,1.35,-.75);let q;
  if(f==='us'){const L=4.2;for(const s of[-1,1]){cbox(pv,1.02,.86,L,pt,s*.55,.35,1.2,lo?.001:.03);if(!lo){for(let i=0;i<3;i++)for(let j=0;j<2;j++)cyl(pv,.135,.135,.03,ho,s*.55+(i-1)*.32,.15+j*.4,1.2+L/2,'z',16);for(let k=0;k<6;k++)box(pv,1.06,.9,.06,dk,s*.55,.35,-.7+k*.76);}}box(pv,2.2,.14,2.6,dk,0,-.14,.6);q=mz(pv,.55,.35,1.25+L/2);}
  else{const L=3.0,w=.155;cbox(pv,w*10+.1,.12,2.4,pt,0,-.12,.8,.02);
   if(lo)box(pv,w*10,w*4,L,pt,0,.28,.9);else{for(let i=0;i<10;i++)for(let j=0;j<4;j++){const x=(i-4.5)*w,y=.02+j*w;cyl(pv,.071,.071,L,pt,x,y,.9,'z',10);cyl(pv,.058,.058,.02,ho,x,y,.9+L/2+.002,'z',10);}for(const z of[-.45,.8,2.1])cbox(pv,w*10+.12,w*4+.08,.09,dk,0,.255,z,.01);}q=mz(pv,.07,.25,.95+L/2);}
  if(!lo){for(const s of[-1,1])rod(tu,[s*.45,.4,.45],[s*.45,1.3,.35],.07,.05,m.gr,8);
   if(f==='us'){cbox(g,1.02,.86,4.0,pt,-3.7,.55,-.4,.03);for(let i=0;i<3;i++)for(let j=0;j<2;j++)cyl(g,.135,.135,.03,ho,-3.7+(i-1)*.32,.35+j*.4,1.61,'z',16);}
   else for(let k=0;k<9;k++){const x=-4.1+(k%5)*.2,y=.24+(k>4?.18:0);cyl(g,.06,.06,2.6,dk,x+(k>4?.1:0),y,-.4,'z',10);cyl(g,.01,.06,.25,m.st,x+(k>4?.1:0),y,1.03,'z',10);}
   crate(g,m,-3.6,.1,2.6,1,1.2);crate(g,m,-2.7,.1,3,0,1.2);rod(g,[2.6,.2,-.9],[1.2,.3,-.4],.04,.04,m.dk,5);cbox(g,.06,1.3,.6,m.dk,2.72,1.1,-.6,.01);box(g,.05,.4,.7,m.gl,2.72,1.5,-1.6);cyl(g,.02,.012,2.6,m.dk,4.0,3.2,-2,'y',5);}
  cbox(g,1.7,1.9,2.6,pt,3.6,1.1,-1.2,lo?.001:.05);box(g,1.74,.22,2.64,tm,3.6,1.75,-1.2);return{g,turret:tu,pivot:pv,mz:[q],camoScale:2};},
 aaa(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),dk=dm('plain',P.dark),gun=dm('metal',0x2b2d2c),br=dm('metal',0x9a7b3c);pit(g,m,4.3,10,[4,5],lo);
  if(!lo){crate(g,m,-2.9,.1,-1.4);crate(g,m,-2.9,.1,-.2,1);crate(g,m,-2.85,.5,-.8,0);crate(g,m,2.8,.1,-1.6,2);cyl(g,.29,.29,.88,m.bx[0],2.9,.54,.2,'y',12);}
  const y0=.75,tu=grp(g,0,y0,0);let pv,q;
  // carriage
  if(f==='cn'){axle(g,m,.95,1.75,.38,lo);axle(g,m,.95,-1.75,.38,lo);box(g,.34,.24,4.2,pt,0,.5,0);box(g,4.2,.2,.3,pt,0,.48,0);if(!lo)for(const[x,z]of[[2.1,0],[-2.1,0],[0,2.3],[0,-2.3]]){cyl(g,.06,.06,.4,m.gr,x,.35,z,'y',8);cyl(g,.24,.24,.06,m.st,x,.13,z,'y',14);}}
  else{axle(g,m,1.05,-.35,.42,lo);const L=f==='us'?1.9:1.7;for(const[x,z]of[[1,1],[-1,1],[0,-1.25]]){rod(g,[0,.55,0],[x*L*.75,.3,z*L],.09,.07,pt,lo?4:8);if(!lo){cyl(g,.05,.05,.35,m.gr,x*L*.75,.3,z*L,'y',8);cyl(g,.22,.22,.06,m.st,x*L*.75,.13,z*L,'y',14);}}rod(g,[0,.5,1],[0,.35,2.6],.06,.05,pt,lo?4:8);}
  cyl(tu,.62,.68,.18,m.st,0,-.02,0,'y',lo?8:24);
  const seat=(x,z)=>{if(lo)return;cbox(tu,.42,.08,.42,dk,x,.32,z,.03);cbox(tu,.42,.45,.07,dk,x,.56,z-.22,.03);rod(tu,[x,.1,z],[x,.3,z],.04,.04,m.st,6);};
  const sight=(p,x,y,z)=>{if(lo)return;rod(p,[x,y-.35,z],[x,y,z],.025,.025,m.st,5);for(const r of[.09,.17]){const T=new THREE.Mesh(new THREE.TorusGeometry(r,.008,5,20),gun);T.position.set(x,y+.02,z);p.add(T);}};
  if(f==='us'){ // Vulcan: six barrels, big round magazine, small range radar
   cbox(tu,1.3,.25,1.5,pt,0,.16,-.1,.03);for(const s of[-1,1])cbox(tu,.12,.75,.75,pt,s*.46,.6,0,.03);cyl(tu,.36,.36,.75,pt,.85,.55,-.1,'x',lo?8:22);if(!lo){cyl(tu,.3,.3,.03,dk,1.24,.55,-.1,'x',22);tube(tu,[[-.3,.09,.05,.6,.62,3],[.1,.09,.05,.72,.4,3],[.35,.08,.05,.85,.18,3]],gun,10);}
   seat(-.1,-.65);cbox(tu,.5,.42,.4,pt,-.85,.5,.1,.04);const R=grp(tu,-.85,.95,.2);cyl(R,.1,.1,.3,m.st,0,-.05,0,'y',10);tube(R,[[.0,.08,.08,.1],[.06,.24,.24,.1],[.14,.3,.3,.1]],m.gr,lo?8:20);if(!lo)rod(R,[0,.1,.1],[0,.1,.34],.015,.015,dk,5);
   pv=grp(tu,0,.85,.05);cyl(pv,.14,.14,.7,gun,0,0,-.1,'z',lo?6:16);if(lo)cyl(pv,.1,.09,1.5,gun,0,0,.95,'z',6);else{for(let k=0;k<6;k++){const a=k*Math.PI/3;cyl(pv,.021,.018,1.5,gun,Math.cos(a)*.068,Math.sin(a)*.068,.98,'z',8);}for(const z of[.45,.95,1.45,1.68])cyl(pv,.098,.098,.05,m.st,0,0,z,'z',16);}sight(pv,-.25,.5,-.1);q=mz(pv,0,0,1.75);}
  else if(f==='cn'){ // twin 37 mm: long barrels with cone flash hiders, shield, clips on the feed trays
   cbox(tu,1.5,.16,2,pt,0,.16,-.2,.03);for(const s of[-1,1]){cbox(tu,.1,.8,1.0,pt,s*.42,.62,-.1,.03);seat(s*.95,-.35);const w=plate(tu,pt,s*.72,.85,.62,.75,1.15,s*.18);if(!lo){box(w,.2,.1,.07,m.gl,0,.2,.01);for(let k=0;k<4;k++)box(w,.03,1.1,.07,dk,-.3+k*.2,0,-.01);}if(!lo){cyl(tu,.17,.17,.03,m.st,s*.95,.62,.08,'z',14);cyl(tu,.015,.015,.14,m.dk,s*1.05,.62,.14,'z',6);}}
   pv=grp(tu,0,.95,.0);for(const s of[-1,1]){const x=s*.16;cbox(pv,.2,.26,1.3,gun,x,0,-.35,.03);cyl(pv,.075,.06,.9,gun,x,0,.75,'z',lo?6:14);cyl(pv,.045,.036,1.55,gun,x,0,1.95,'z',lo?6:12);cyl(pv,.045,.085,.3,gun,x,0,2.85,'z',lo?6:14);if(!lo){for(let k=0;k<7;k++)cyl(pv,.066,.066,.025,m.st,x,0,.5+k*.13,'z',12);for(let k=0;k<5;k++){cyl(pv,.02,.02,.3,br,x,.27,-.5+k*.055,'y',7);}box(pv,.08,.06,.34,m.st,x,.13,-.4);}}
   sight(pv,-.5,.42,-.1);sight(pv,.5,.42,-.1);q=mz(pv,0,0,3.05);}
  else{ // ZU-23-2: two barrels with ammunition boxes on the outside
   cbox(tu,.7,.14,1.5,pt,0,.13,-.2,.03);for(const s of[-1,1])cbox(tu,.07,.6,.65,pt,s*.2,.45,-.05,.02);seat(-.32,-.85);seat(.32,-.85);
   pv=grp(tu,0,.72,0);cbox(pv,.36,.2,.5,pt,0,-.02,-.1,.03);for(const s of[-1,1]){const x=s*.3;cbox(pv,.17,.22,1.0,gun,x,0,-.3,.02);cyl(pv,.036,.028,1.7,gun,x,0,1.05,'z',lo?6:12);cyl(pv,.04,.06,.22,gun,x,0,1.98,'z',lo?6:12);if(!lo){cyl(pv,.05,.05,.35,m.st,x,0,.35,'z',12);rod(pv,[x-.03,.09,.2],[x+.03,.09,.75],.012,.012,m.st,5);}
    cbox(pv,.34,.42,.62,pt,s*.62,-.02,-.12,.03);if(!lo){for(let k=0;k<5;k++)cyl(pv,.014,.014,.2,br,s*(.38+k*.045),.17,-.15,'z',6);box(pv,.04,.3,.64,dk,s*.62,-.02,-.12);}}
   sight(pv,-.1,.45,-.15);q=mz(pv,0,0,2.1);}
  box(tu,f==='cn'?1.52:.72,.1,.3,tm,0,.1,f==='cn'?-1.1:-.95);return{g,turret:tu,pivot:pv,mz:[q],camoScale:3};},
 msl(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),dk=dm('plain',P.dark);let q;
  if(f==='us'){pit(g,m,6.2,12,[5,6],lo);axle(g,m,1.3,-.4,.45,lo);cbox(g,1.5,.5,3,pt,0,.65,0,.05);for(const[x,z]of[[1.9,1.6],[-1.9,1.6],[1.9,-1.8],[-1.9,-1.8]]){rod(g,[x*.35,.6,z*.6],[x,.35,z],.08,.07,pt,lo?4:8);if(!lo){cyl(g,.05,.05,.4,m.gr,x,.3,z,'y',8);cyl(g,.25,.25,.06,m.st,x,.13,z,'y',14);}}
   const tu=grp(g,0,.95,0);cyl(tu,.75,.8,.35,m.st,0,.1,0,'y',lo?8:24);cbox(tu,1.1,.5,1.2,pt,0,.5,-.2,.05);box(tu,1.14,.14,1.0,tm,0,.5,-.2);const L=grp(tu,0,1.05,-.2);L.rotation.x=-.5;box(L,2.6,.14,.22,pt,0,0,.5);box(L,2.6,.14,.22,pt,0,0,-.7);
   for(const[x,y]of[[-1.15,0],[0,.42],[1.15,0]]){cbox(L,.16,.16,4.2,pt,x,y+.08,.1,.02);if(y)for(const z of[-.7,.5])box(L,.14,.4,.18,pt,0,.2,z);if(!lo)for(const z of[-1.3,1.4])box(L,.24,.1,.12,m.st,x,y+.19,z);round(L,'hawk',lo,x,y+.42,.35);}
   if(!lo){for(const s of[-1,1])rod(tu,[s*.4,.55,.5],[s*.4,1.6,.75],.07,.05,m.gr,8);
    // spare missiles on a pallet, the tracking radar
    }for(const[x,y]of lo?[[4.1,.45]]:[[3.75,.45],[4.45,.45]]){round(g,'hawk',lo,x,y,-.9);if(!lo)for(const z of[-2.2,.6])box(g,1.5,.16,.14,m.bx[1],4.1,.2,z);}
   const R=grp(g,-4,.1,-.5);axle(R,m,.8,-.1,.38,lo);cbox(R,1.4,.35,1.9,pt,0,.7,0,.04);cbox(R,.9,.8,.8,pt,0,1.25,-.1,.05);for(const s of[-1,1]){const d=grp(R,s*.62,2.0,.1);tube(d,[[0,.1,.1,0],[.1,.45,.45,0],[.26,.6,.6,0]],m.gr,lo?8:24);if(!lo){cyl(d,.02,.02,.4,dk,0,0,.3,'z',6);cyl(d,.06,.06,.05,dk,0,0,.5,'z',8);}}
   q=mz(L,0,.85,3.2);return{g,turret:tu,mz:[q],camoScale:1.5};}
  // S-75 and its Chinese copy: one long two-stage missile on a rail, earth wall, the guidance radar beside it
  pit(g,m,7.2,12,[5,6],lo,6);const tu=grp(g,0,.1,0);cyl(g,2.3,2.4,.3,m.st,0,.2,0,'y',lo?10:30);for(let k=0;k<4;k++){const a=k*Math.PI/2+.785;rod(g,[Math.cos(a)*1.4,.35,Math.sin(a)*1.4],[Math.cos(a)*3.4,.2,Math.sin(a)*3.4],.12,.09,pt,lo?4:8);if(!lo)cyl(g,.3,.3,.08,m.st,Math.cos(a)*3.4,.14,Math.sin(a)*3.4,'y',14);}
  cyl(tu,1.2,1.35,.5,pt,0,.5,0,'y',lo?8:26);for(const s of[-1,1])prism(tu,[[-1.6,.6],[1.2,.6],[.2,2.1],[-1.5,2.1]],s*.55-.08,s*.55+.08,pt);box(tu,1.3,.16,1.6,tm,0,.85,-.2);const L=grp(tu,0,2,-1.2);L.rotation.x=-.62;cbox(L,.5,.28,8.6,pt,0,0,2.4,.04);if(!lo){for(let k=0;k<9;k++)box(L,.54,.1,.12,dk,0,.0,-1.6+k*.98);for(const z of[.2,4.6])box(L,.3,.3,.14,m.st,0,.25,z);const pl=plate(L,m.st,0,.2,-2.9,1.6,1.5);pl.rotation.x=.5;}
  if(!lo)for(const s of[-1,1])rod(tu,[s*.35,.8,1.1],[s*.3,3.0,.9],.1,.08,m.gr,10);
  round(L,f==='cn'?'hq2':'s75',lo,0,.62,2.6);
  const R=grp(g,-5.2,.1,-1.6);R.rotation.y=.35;axle(R,m,1.05,-1.2,.45,lo);axle(R,m,1.05,1.2,.45,lo);cbox(R,2.1,1.7,3.4,pt,0,1.75,0,.08);if(!lo)for(let k=0;k<5;k++)box(R,.04,1.5,.08,dk,1.06,1.75,-1.4+k*.7);
  const A=grp(R,0,2.9,.6);cbox(A,.6,.7,.6,pt,0,0,0,.05);box(A,3.2,.35,.5,pt,-.2,.75,.35);const v=box(A,.35,3.2,.5,pt,1.55,.6,.35);v.rotation.z=.0;for(const s of[-1,1]){const d=grp(A,s*.75-.2,1.5,.2);tube(d,[[0,.08,.08,0],[.1,.38,.38,0],[.2,.5,.5,0]],m.gr,lo?8:20);}
  if(!lo){crate(g,m,4.6,.1,-2.2,0,1.6);crate(g,m,5.4,.1,-1.9,1,1.6);rod(g,[-4,.2,-1.4],[-2.2,.2,-.6],.04,.04,m.dk,5);}
  q=mz(L,0,.62,8.2);return{g,turret:tu,mz:[q],camoScale:1.5};},
 rdo(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),w=dm('metal',0xb9bdb4);pit(g,m,5.6,10,[4,5],lo,4);
  cbox(g,2.3,2.1,4.2,pt,2.4,1.55,-1.1,lo?.001:.05);box(g,2.34,.3,4.24,tm,2.4,2.3,-1.1);axle(g,m,2.9,-.9,.4,true);
  if(!lo){box(g,.05,1.7,.8,m.dk,1.23,1.4,-.4);aircon(g,2.4,2.6,-2,m,.7);for(let k=0;k<6;k++)box(g,.06,2,.08,pt,3.57,1.55,-2.9+k*.72);cbox(g,1.3,1.1,2,m.bx[1],-3.2,.7,-2.4,.05);cyl(g,.07,.07,.6,m.dk,-3.2,1.5,-3,'y',8);rod(g,[-2.6,.2,-2],[1.2,.25,-1.4],.04,.04,m.dk,5);}
  const b=grp(g,-1,0,.9);axle(b,m,1.1,-1,.42,lo);cbox(b,1.8,.3,3.2,pt,0,.75,0,.04);for(const s of[-1,1])for(const e of[-1,1]){rod(b,[s*.7,.7,e*1.2],[s*2.2,.3,e*1.7],.07,.06,pt,lo?4:8);if(!lo)cyl(b,.26,.26,.06,m.st,s*2.2,.14,e*1.7,'y',14);}
  const top=f==='ru'?5.4:3.4;if(lo)cyl(b,.3,.24,top-.8,m.st,0,(top+.8)/2,0,'y',6);else{lattice(b,0,0,.9,top,1.1,.6,f==='ru'?5:3,m.st,.05);}
  const d=grp(b,0,top+.4,0);cyl(d,.3,.3,.8,m.gr,0,-.2,0,'y',lo?6:14);
  if(f==='us'){ // rectangular reflector with a horn boom
   const n=lo?4:12;for(let k=0;k<n;k++){const a=(k/n-.5)*1.3,c=((k+1)/n-.5)*1.3,p=(x,y)=>[Math.sin(x)*4.6,y,4.6-Math.cos(x)*4.6];loft(d,[[p(a,-.2),p(c,-.2),p(c,3.6),p(a,3.6)],[p(a,-.2),p(c,-.2),p(c,3.6),p(a,3.6)].map(q=>[q[0],q[1],q[2]-.12])],w);}
   if(!lo){for(let k=0;k<7;k++)box(d,.06,3.9,.1,m.st,-2.4+k*.8,1.7,.1+Math.pow(Math.abs(k-3)/3,2)*.7-.22);for(const s of[-1,1])rod(d,[s*.6,-.1,0],[s*.15,.9,2.6],.06,.05,m.st,6);cbox(d,.35,1.9,.4,m.dk,0,1.6,2.7,.04);}}
  else if(f==='cn'){ // wide parabolic mesh dish
   const n=lo?5:14,J=lo?2:4,pt2=(a,b)=>{const x=(a-.5)*8,y=(b-.5)*3;return[x,y+1.4,.055*x*x+.1*y*y];};for(let i=0;i<n;i++)for(let j=0;j<J;j++){const L=[pt2(i/n,j/J),pt2((i+1)/n,j/J),pt2((i+1)/n,(j+1)/J),pt2(i/n,(j+1)/J)];loft(d,[L,L.map(v=>[v[0],v[1],v[2]-.08])],w);}
   if(!lo){for(let i=0;i<=n;i+=2)for(let j=0;j<4;j++)rod(d,pt2(i/n,j/4).map((v,k)=>k===2?v-.16:v),pt2(i/n,(j+1)/4).map((v,k)=>k===2?v-.16:v),.045,.045,m.st,4);rod(d,[0,-.1,.1],[0,.7,2.6],.07,.05,m.st,6);cbox(d,1,.5,.4,m.dk,0,.9,2.7,.04);}}
  else{ // P-18: two rows of eight Yagi aerials
   for(const y of[.2,2.2])box(d,9.4,.12,.12,m.st,0,y,0);for(let k=0;k<8;k++){const x=-4.4+k*1.257;if(lo){for(const y of[.2,2.2])box(d,.5,.05,2.2,w,x,y,1);continue;}rod(d,[x,.2,0],[x,2.2,0],.03,.03,m.st,4);for(const y of[.2,2.2]){cyl(d,.03,.025,2.4,w,x,y,.9,'z',6);for(const[z,l]of[[-.2,1.05],[.3,.95],[.8,.85],[1.4,.8],[2,.75]])cyl(d,.018,.018,l,w,x,y,z,'x',5);}}
   for(const s of[-1,1])rod(d,[s*.2,0,-.1],[s*2.4,2.2,0],.04,.04,m.st,5);}
  return{g,dish:d,camoScale:1.5};},
 rdn(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),dk=dm('plain',P.dark),w=dm('plain',0x9a9f92);pit(g,m,6.4,12,[5,6],lo,4);
  // a truck with a flat electronically scanned array on a mast, and a power unit
  const v=grp(g,0,.1,0),Ls=8.4;if(lo){box(v,2.6,1,Ls,dk,0,1,0);box(v,2.6,1.7,1.9,pt,0,2.1,3.3);}else{truckBits(v,m,1.2,f==='us'?[-3,-1.7,2.6]:[-3.2,-1.9,1.5,2.8],.55);box(v,1.1,.4,Ls,dk,0,.95,0);cbox(v,2.6,.22,Ls-2.2,pt,0,1.3,-1.1,.04);cbox(v,2.6,.9,2,pt,0,1.55,3.2,.08);cbox(v,2.4,.95,1.7,pt,0,2.4,3.1,.14);box(v,2,.6,.05,m.gl,0,2.42,3.94);for(const s of[-1,1]){box(v,.05,.55,.8,m.gl,s*1.21,2.4,3.2);cyl(v,.1,.1,.05,m.wh,s*.95,1.4,4.21,'z',12);for(const z of[-3.9,.4]){box(v,.9,.2,.25,m.st,s*1.6,.9,z);cyl(v,.06,.06,.8,m.gr,s*2,.45,z,'y',8);cyl(v,.26,.26,.06,m.st,s*2,.06,z,'y',14);}}cbox(v,2.2,1.4,1.3,pt,0,2.1,1.5,.05);for(let k=0;k<5;k++)box(v,1.6,.05,.03,m.dk,0,1.7+k*.18,2.17);}
  box(v,2.64,.24,1.32,tm,0,2.65,1.5);const top=f==='us'?3.2:4.2;cyl(v,.42,.36,top-1.2,m.gr,0,(top+1.4)/2,-1.7,'y',lo?7:18);
  const d=grp(v,0,top+.2,-1.7);cyl(d,.6,.6,.3,m.st,0,0,0,'y',lo?7:20);const q=grp(d,0,0,.35);q.rotation.x=-.16;const[W0,H0]=f==='us'?[3.4,3.0]:f==='cn'?[6.4,3.4]:[7.6,2.6];cbox(q,W0,H0,.45,pt,0,H0/2+.2,0,lo?.001:.05);box(q,W0-.24,H0-.24,.04,w,0,H0/2+.2,.24);
  if(!lo){const nx=Math.round(W0/.4),ny=Math.round(H0/.4);for(let k=1;k<nx;k++)box(q,.025,H0-.24,.03,pt,-W0/2+k*W0/nx,H0/2+.2,.262);for(let k=1;k<ny;k++)box(q,W0-.24,.025,.03,pt,0,.2+k*H0/ny,.262);cbox(q,W0*.4,H0*.5,.5,m.bx[0],0,H0*.45,-.45,.05);for(const s of[-1,1])rod(d,[s*.5,.1,-.4],[s*W0*.32,H0*.75,-.0],.07,.05,m.st,6);cbox(q,W0*.7,.2,.25,m.wh,0,H0+.35,.05,.04);
   cbox(g,1.7,1.5,3,m.bx[0],-4.2,.9,-.6,.05);for(let k=0;k<5;k++)box(g,.04,.07,2,m.dk,-3.33,.5+k*.2,-.6);cyl(g,.09,.09,.7,m.dk,-4.2,1.95,-1.6,'y',8);rod(g,[-3.4,.2,0],[-1.2,.25,-.4],.05,.05,m.dk,5);crate(g,m,4.4,.1,.6,0,1.4);crate(g,m,4.4,.1,2,1,1.4);}
  return{g,dish:d,camoScale:1.3};},
 jmst(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),wh=dm('plain',0xcfd0c8),bk=dm('plain',0x2b2e2c);pit(g,m,5.2,10,[4,5],lo,5);
  cbox(g,2.3,2.2,3.8,pt,2.1,1.6,-.8,lo?.001:.05);box(g,2.34,.3,3.84,tm,2.1,2.4,-.8);const H=f==='ru'?11:12;
  if(lo){cyl(g,.32,.2,H,m.st,-1.2,H/2,.3,'y',5);for(let k=0;k<3;k++){const a=k*2.09;box(g,.7,1.8,.3,wh,-1.2+Math.sin(a)*.7,H-1.4,.3+Math.cos(a)*.7);}return{g,camoScale:1.5};}
  aircon(g,2.1,2.7,-1.7,m,.7);box(g,.05,1.8,.8,m.dk,.93,1.4,-.2);for(let k=0;k<5;k++)box(g,.06,2.1,.08,pt,3.27,1.6,-2.4+k*.8);
  lattice(g,-1.2,.3,.1,H,1.3,.45,10,m.st,.055);cyl(g,.03,.015,2.4,m.gr,-1.2,H+1.2,.3,'y',5);ball(g,.12,.12,.12,m.rd,-1.2,H+.1,.3,8,6);
  for(let k=0;k<3;k++){const a=k*2.094,q=grp(g,-1.2,H-1.4,.3);q.rotation.y=a;cbox(q,.55,2,.2,wh,0,0,.75,.04);rod(q,[0,.6,.2],[0,.6,.7],.04,.04,m.st,5);rod(q,[0,-.6,.2],[0,-.6,.7],.04,.04,m.st,5);const r=grp(g,-1.2,H-4,.3);r.rotation.y=a+1.05;rod(r,[0,0,.2],[0,0,2.1],.035,.03,bk,6);for(let j=0;j<8;j++)cyl(r,.014,.014,1.35-j*.12,bk,0,0,.45+j*.21,'x',5);}
  for(let k=0;k<3;k++){const a=k*2.094+.5;rod(g,[-1.2+Math.sin(a)*.2,H*.72,.3+Math.cos(a)*.2],[-1.2+Math.sin(a)*4.2,.1,.3+Math.cos(a)*4.2],.018,.018,m.dk,4);}
  cbox(g,1.3,1.1,1.9,m.bx[1],-3.3,.7,-2.3,.05);for(let k=0;k<4;k++)box(g,1,.06,.04,m.dk,-3.3,.45+k*.17,-1.33);cyl(g,.07,.07,.6,m.dk,-3.3,1.5,-2.9,'y',8);rod(g,[-2.6,.2,-2],[1,.25,-1.2],.04,.04,m.dk,5);satd(g,2.1,2.7,.4,.55,.5,m);
  return{g,camoScale:1.5};},
 // research centre: laboratory block with a glass front, a second hall in the country's own style, test aerials on the roof, power and cooling behind it
 // supply depot: a tent roof over crates and drones in their boxes, fuel bladders, a fuel tank with its pump, a container, sandbags
 dep(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=team(t),pt=dm('paint',P.body),cv=dm('plain',f==='us'?0x8d8463:f==='cn'?0x66704e:0x5c6645),fb=dm('rubber',0x2f3429);
  cyl(g,8,8.2,1.5,dm('plain',0x8a8268),0,-.65,0,'y',lo?10:28);
  prism(g,[[-3.4,2.7],[3.4,2.7],[0,4.3]],-4.6,1.2,cv);box(g,5.8,.3,6.9,cv,-1.7,2.72,0);
  if(lo){box(g,4.4,1.3,4.6,m.bx[0],-1.7,.75,0);cyl(g,1,1,3.6,pt,4.4,1.35,-1.6,'z',8);box(g,2.4,2.4,5,m.bx[1],-6,1.3,-.2);return{g,dust:.5,camoScale:2};}
  for(const x of[-4.4,-1.7,1])for(const z of[-3.2,3.2]){cyl(g,.06,.06,2.7,m.st,x,1.4,z,'y',8);rod(g,[x,2.6,z],[x*1.04-.05,.1,z*1.38],.015,.015,m.dk,4);}
  for(let k=0;k<9;k++){const c=k%3,r=Math.floor(k/3);crate(g,m,-4+c*.75,.1+(r===2?.5:0),-2+(r%2)*1.5,k%3,1.25);}for(let k=0;k<3;k++){box(g,1.3,.12,1.3,m.bx[1],-.6+(k%2)*1.1,.17,-1.6+k*1.5);cbox(g,1.1,.8,1.1,cv,-.6+(k%2)*1.1,.63,-1.6+k*1.5,.06);}
  for(let k=0;k<2;k++){cbox(g,.8,.55,3,pt,-3.6+k*.95,.42,2,.03);for(const z of[.8,3.1])box(g,.84,.06,.1,m.dk,-3.6+k*.95,.7,z);}
  cyl(g,1,1,3.6,pt,4.4,1.45,-1.6,'z',26);for(const z of[-3,-1.6,-.2]){cyl(g,1.03,1.03,.06,m.st,4.4,1.45,z,'z',26);box(g,1.5,.6,.16,m.st,4.4,.4,z);}cyl(g,.24,.24,.18,m.st,4.4,2.5,-1.6,'y',14);cbox(g,.7,1.2,.5,m.ye,4.4,.7,1,.04);box(g,.4,.25,.03,m.gl,4.4,1,1.27);rod(g,[4.7,.9,1.2],[5.5,.2,2],.035,.035,m.dk,6);
  ball(g,1.3,.42,1.9,fb,4.2,.4,4,18,10);ball(g,1.3,.42,1.9,fb,1.4,.4,5,18,10);rod(g,[4.2,.3,2.4],[4.4,.3,1.2],.05,.05,m.dk,6);
  container(g,-6.2,-.4,.1,m.bx[1],m,0);sandbags(g,-1.5,7,0,4,m,3);sandbags(g,5.6,-4.4,.8,3,m,3);box(g,3,.3,.06,tm,-1.7,2.55,3.47);cyl(g,.03,.02,5,m.gr,1.4,2.6,-3.6,'y',6);
  return{g,dust:.5,camoScale:2};},
 // helipad: a slab for two helicopters with its marks, lamps along the edge, a fuel bladder, extinguishers and a windsock. Flat enough that nobody runs into it
 hpad(f,t,lo){const m=M(f),g=new THREE.Group(),tm=team(t),W=40,D=21,wp=dm('plain',0xc9c9bf),yl=dm('plain',0xc2a437),as=dm('plain',f==='us'?0x5b5d5b:f==='cn'?0x6b6c66:0x605e58),jt=dm('plain',0x45474a),Y=.16,fl=(w,d,c,x,z,y=Y)=>box(g,w,.03,d,c,x,y+.004,z);
  box(g,W,3.2,D,m.cn,0,Y-1.6,0);box(g,W+3,3.1,D+3,dm('plain',0x8a8268),0,-1.5,0);fl(W-1.2,D-1.2,as,0,0,Y+.004);
  for(const s of[-1,1]){const x=s*9.6,n=lo?16:48;if(!lo)for(const k of[-2,-1,1,2])fl(.05,D-1.4,jt,x+k*3.8,0,Y+.012);
   const ring=new THREE.Mesh(new THREE.RingGeometry(7.3,7.75,n),wp);ring.rotation.x=-Math.PI/2;ring.position.set(x,Y+.05,0);g.add(ring);if(f==='ru'){const q=new THREE.Mesh(new THREE.RingGeometry(6.5,6.68,n),yl);q.rotation.x=-Math.PI/2;q.position.set(x,Y+.05,0);g.add(q);}
   for(const k of[-1,1])fl(.75,5.2,wp,x+k*1.55,0,Y+.03);fl(2.4,.75,wp,x,0,Y+.03);}
  fl(.25,D-2,yl,0,0,Y+.03);for(const s of[-1,1]){fl(W-2,.22,wp,0,s*(D/2-1),Y+.03);fl(.22,D-2,wp,s*(W/2-1),0,Y+.03);}box(g,3.2,.04,.5,tm,0,Y+.05,D/2-1.7);
  if(lo)return{g,dust:.3,camoScale:2};
  for(let k=0;k<9;k++)for(const s of[-1,1]){const x=-W/2+.5+k*(W-1)/8;cyl(g,.09,.12,.16,m.ye,x,Y+.08,s*(D/2-.45),'y',8);ball(g,.07,.06,.07,dm('glass',0x2f8a4a),x,Y+.18,s*(D/2-.45),8,6);}
  // beside it: fuel, hoses, chocks, extinguishers, windsock
  const fb=dm('rubber',0x2f3429);ball(g,1.9,.4,1.2,fb,-5,.38,-D/2-.1,18,10);ball(g,1.9,.4,1.2,fb,5,.38,-D/2-.1,18,10);for(const s of[-1,1]){rod(g,[s*5,.3,-D/2+1],[s*2.2,Y+.06,-D/2+1.3],.05,.05,m.dk,6);cbox(g,.5,.7,.4,m.ye,s*2,Y+.36,-D/2+1.2,.03);for(const q of[-.16,.16])cyl(g,.1,.1,.6,m.rd,s*(W/2-1.6)+q,Y+.3,-D/2+.8,'y',10);crate(g,m,s*.7,Y,-D/2+1.1,1,.9);}
  rod(g,[W/2+.6,-.3,D/2+.4],[W/2+.6,5.4,D/2+.4],.06,.04,m.gr,8);for(let k=0;k<5;k++)cyl(g,.34-k*.045,.3-k*.045,.5,k%2?wp:dm('plain',0xd0642a),W/2+.95+k*.48,5.2-k*.1,D/2+.4,'x',12);
  return{g,dust:.3,camoScale:2};},
 lab(f,t,lo){const m=M(f),g=new THREE.Group(),tm=team(t),wl=m.wl,tr=m.tr,gl=m.gl;box(g,23,1.4,18.5,m.cn,0,-.58,0);
  const W0=f==='us'?13:f==='cn'?12:14,H0=f==='ru'?8.6:7.2,D0=7.6,x0=-3.4,z0=-2.2,fl=f==='ru'?3:2,fh=H0/fl,zf=z0+D0/2,xl=x0-W0/2;
  if(lo){box(g,W0,H0,D0,wl,x0,H0/2+.1,z0);for(let k=0;k<fl;k++)box(g,W0-1.4,fh*.45,.1,gl,x0,.1+fh*(k+.55),zf+.02);box(g,W0+.3,.5,D0+.3,tr,x0,H0+.2,z0);}
  else{cbox(g,W0,H0,D0,wl,x0,H0/2+.1,z0,.06);cbox(g,W0+.3,.5,D0+.3,tr,x0,H0+.2,z0,.05);box(g,W0-.5,.06,D0-.5,m.rf,x0,H0+.47,z0);
   for(let k=0;k<fl;k++){const y=.1+fh*(k+.55);for(const e of[-1,1]){const z=z0+e*D0/2;if(f==='us'){box(g,W0-1.2,fh*.5,.08,gl,x0,y,z);for(let j=0;j<=8;j++)box(g,.1,fh*.5,.16,tr,xl+.6+j*(W0-1.2)/8,y,z);}else{const n=f==='cn'?6:8;for(let j=0;j<n;j++){const x=xl+(j+.5)*W0/n;box(g,W0/n*.62,fh*.5,.08,gl,x,y,z);box(g,W0/n*.7,.1,.22,tr,x,y-fh*.28,z);box(g,.07,fh*.5,.12,tr,x,y,z);if(f==='ru')box(g,.28,fh,.2,tr,xl+j*W0/n+.02,.1+fh*(k+.5),z);}}}
    for(const e of[-1,1])for(const z of[-2.2,0,2.2])box(g,.08,fh*.45,1.2,gl,x0+e*W0/2,y,z0+z);if(k)box(g,W0+.12,.14,D0+.12,tr,x0,.1+fh*k,z0);}
   // entrance with a canopy, steps, a sign in the side's colour
   box(g,2.6,2.6,.12,gl,x0+1,1.45,zf+.06);box(g,.1,2.6,.2,tr,x0+1,1.45,zf+.08);cbox(g,4,.25,2.3,tr,x0+1,3,zf+1.1,.04);for(const s of[-1,1])cyl(g,.09,.09,2.9,m.st,x0+1+s*1.8,1.5,zf+2,'y',10);box(g,3.6,.18,1.4,m.c2,x0+1,.2,zf+.8);
   for(const[x,z]of[[-6.4,-3.8],[-4.2,-3.8],[-6.4,-.8]])aircon(g,x0+4+x*.6,H0+.5,z,m,.9);for(let k=0;k<4;k++)box(g,.7,.9,.7,m.gr,x0+W0/2-1-k*.9,H0+.9,z0-2.6);
   lattice(g,x0+W0/2-1.4,z0+1.6,H0+.4,H0+6.2,.9,.4,5,m.st,.05);for(let k=0;k<3;k++)box(g,.12,1.5,.4,m.wh,x0+W0/2-1.4+Math.sin(k*2.1)*.55,H0+5,z0+1.6+Math.cos(k*2.1)*.55);ball(g,.12,.12,.12,m.rd,x0+W0/2-1.4,H0+6.4,z0+1.6,8,6);
   satd(g,x0-W0/2+2,H0+.5,z0+1.8,1.3,.5,m);satd(g,x0-W0/2+4.6,H0+.5,z0+2.1,.9,-.4,m);}
  box(g,W0*.42,.75,.14,tm,x0-W0*.24,H0-.55,zf+.1);
  // the second hall: test hall with a radome (US), round tower (China), hall with a saw-tooth roof (Russia)
  const X=7.2,Z=-1.6;
  if(f==='us'){cbox(g,6,4.4,8.4,m.rf,X,2.3,Z,lo?.001:.06);cyl(g,1.9,1.9,.8,m.gr,X,4.8,Z-1,'y',lo?10:26);ball(g,2.5,2.5,2.5,m.wh,X,6.8,Z-1,lo?10:26,lo?7:18);if(!lo){box(g,3.4,3.2,.12,m.dr,X,1.75,Z+4.22);for(let k=0;k<6;k++)box(g,3.4,.05,.16,m.dk,X,.5+k*.55,Z+4.24);for(let k=0;k<7;k++)for(const s of[-1,1])box(g,.1,4.2,.16,m.gr,X+s*3.02,2.2,Z-3.9+k*1.3);}}
  else if(f==='cn'){cyl(g,3,3,7.6,wl,X,3.9,Z,'y',lo?12:36);cyl(g,3.3,3.3,.5,tr,X,7.8,Z,'y',lo?12:36);cyl(g,3.05,3.05,1.3,gl,X,5.8,Z,'y',lo?12:36);cyl(g,3.05,3.05,1.3,gl,X,2.6,Z,'y',lo?12:36);cyl(g,1,1,.6,m.gr,X,8.3,Z,'y',lo?8:18);ball(g,1.6,1.6,1.6,m.wh,X,9.6,Z,lo?10:24,lo?7:16);if(!lo)for(let k=0;k<18;k++){const a=k*Math.PI/9;for(const y of[5.8,2.6])box(g,.12,1.3,.12,tr,X+Math.sin(a)*3.05,y,Z+Math.cos(a)*3.05);}}
  else{cbox(g,6.4,4.4,9,m.wl,X,2.3,Z,lo?.001:.05);for(let k=0;k<3;k++){prism(g,[[Z-4.5+k*3,4.5],[Z-1.5+k*3,4.5],[Z-4.4+k*3,6.2]],X-3.2,X+3.2,m.rf);if(!lo){const w=box(g,5.8,1.2,.06,gl,X,5.3,Z-4.5+k*3);w.rotation.x=.05;}}if(!lo){box(g,3.2,3.2,.12,m.dr,X,1.75,Z+4.52);for(let k=0;k<5;k++)box(g,.08,3.2,.16,m.dk,X-1.3+k*.65,1.75,Z+4.54);for(let k=0;k<5;k++)box(g,.2,4.3,.24,tr,X+3.2,2.2,Z-4+k*2);}cyl(g,.45,.38,9,m.c2,X+2.2,4.6,Z-5.3,'y',lo?7:16);if(!lo)for(const y of[7.6,8.6])cyl(g,.45,.45,.35,m.rd,X+2.2,y,Z-5.3,'y',16);}
  if(!lo){cbox(g,1.5,2.6,2.4,wl,3.55,1.4,Z+.4,.04);container(g,-8.4,6.2,1.57,m.bx[0],m,.12);aircon(g,-3.6,.1,6.8,m,1);cbox(g,1.7,1.6,3,m.bx[1],8.6,.95,6.2,.05);for(let k=0;k<5;k++)box(g,.05,.08,2.2,m.dk,7.73,.6+k*.2,6.2);cyl(g,.09,.09,.8,m.dk,8.6,2.1,5.3,'y',8);
   crate(g,m,3.2,.12,6.6,0,1.4);crate(g,m,4.1,.12,6.8,1,1.4);cyl(g,.05,.05,6.5,m.gr,-10.6,3.3,3.4,'y',8);plate(g,tm,-9.9,6,3.4,1.4,.9);
   for(const s of[-1,1]){for(let k=0;k<6;k++)cyl(g,.05,.05,1.1,m.st,s*11.2,.65,-8+k*3.2,'y',6);rod(g,[s*11.2,1.1,-8],[s*11.2,1.1,8],.03,.03,m.st,4);}rod(g,[-11.2,1.1,-8.9],[11.2,1.1,-8.9],.03,.03,m.st,4);for(let k=0;k<8;k++)cyl(g,.05,.05,1.1,m.st,-11.2+k*3.2,.65,-8.9,'y',6);}
  return{g,camoScale:2};},
 // City defence: a mine with a winding tower, a belt and a heap of ore
 mine(f,t,lo){const m=M(f),g=new THREE.Group(),tm=team(t),or=dm('plain',0x5b4636),o2=dm('plain',0x6f5642);cyl(g,8.8,8.8,1.5,dm('plain',0x7d6f52),0,-.66,0,'y',lo?12:30);
  // shaft house and winding tower
  cbox(g,5,3.6,4.4,m.wl,-3.2,1.9,-2.6,lo?.001:.05);cbox(g,5.4,.3,4.8,m.rf,-3.2,3.85,-2.6,.04);
  for(const a of[-1,1])for(const b of[-1,1])rod(g,[-3.2+a*1.7,3.8,-2.6+b*1.4],[-3.2+a*.6,12,-2.6+b*.6],.16,.13,m.st,lo?4:8);
  for(const s of[-1,1])rod(g,[-3.2+s*1,.1,4.6],[-3.2+s*.5,11.6,-2],.17,.14,m.st,lo?4:8);cbox(g,2.4,.25,2.4,m.st,-3.2,12.1,-2.6,.03);
  if(lo)cyl(g,1.5,1.5,.25,m.dk,-3.2,13.4,-2.6,'x',10);
  else{for(const s of[-.45,.45]){const w=new THREE.Mesh(new THREE.TorusGeometry(1.4,.1,8,30),m.dk);w.rotation.y=Math.PI/2;w.position.set(-3.2+s,13.4,-2.6);g.add(w);for(let k=0;k<4;k++){const a=k*Math.PI/4;rod(g,[-3.2+s,13.4+Math.sin(a)*1.4,-2.6+Math.cos(a)*1.4],[-3.2+s,13.4-Math.sin(a)*1.4,-2.6-Math.cos(a)*1.4],.035,.035,m.dk,5);}rod(g,[-3.2+s,13.4,-4],[-3.2+s,3.8,-3.4],.03,.03,m.dk,4);}
   for(let k=1;k<5;k++){const y=3.8+k*1.65,q=1.7-k*.22,z=1.4-k*.16;for(const b of[-1,1])rod(g,[-3.2-q,y,-2.6+b*z],[-3.2+q,y,-2.6+b*z],.06,.06,m.st,5);for(const a of[-1,1])rod(g,[-3.2+a*q,y,-2.6-z],[-3.2+a*q,y,-2.6+z],.06,.06,m.st,5);rod(g,[-3.2-q,y,-2.6+z],[-3.2+q,y-1.65,-2.6+z],.05,.05,m.st,5);}
   box(g,1.8,2.2,.12,m.dr,-3.2,1.2,-.36);box(g,1.2,.8,.08,m.gl,-5,2.2,-.36);box(g,1.2,.8,.08,m.gl,-1.4,2.2,-.36);for(const x of[-4.4,-2])box(g,.08,2.8,.12,m.st,x,1.5,-.34);}
  // belt up to the heap
  rod(g,[-.6,1.6,-1.4],[4.2,5.8,1.6],.34,.34,m.gr,lo?4:6);if(!lo){for(const k of[.35,.8]){const x=-.6+4.8*k,y=1.6+4.2*k,z=-1.4+3*k;for(const s of[-.5,.5])rod(g,[x+s,.1,z-s*.6],[x,y,z],.06,.05,m.st,5);}cbox(g,1.1,.9,1.1,m.gr,4.3,5.9,1.7,.04);}
  cyl(g,3.4,.15,3.6,or,4.6,1.8,2.2,'y',lo?8:18);cyl(g,2.1,.12,2.1,o2,1.6,1.1,5.2,'y',lo?7:14);cyl(g,1.8,.12,1.7,or,5.4,.9,-3.4,'y',lo?7:14);
  if(!lo){container(g,-6.3,3.4,1.57,m.bx[0],m,.1);for(let k=0;k<3;k++){cbox(g,1.1,.8,1.6,m.dk,-1.2+k*0,.75,1.2+k*1.9,.05);cbox(g,.95,.25,1.4,or,-1.2,1.2,1.2+k*1.9,.05);for(const s of[-1,1])cyl(g,.2,.2,.08,m.st,-1.2+s*.5,.3,1.2+k*1.9,'x',10);}for(const s of[-.38,.38])rod(g,[-1.2+s,.13,0],[-1.2+s,.13,6.6],.05,.05,m.st,4);crate(g,m,-6.4,.1,.6,1);crate(g,m,-5.6,.1,.7,0);}
  box(g,3.4,.7,.14,tm,-3.2,3.1,-.33);return{g,camoScale:2};},
 // City defence: a hall with a saw-tooth roof, two chimneys and tanks
 fact(f,t,lo){const m=M(f),g=new THREE.Group(),tm=team(t);box(g,27,1.4,20,m.cn,0,-.58,0);
  const W=15,D=12,H=5.4,x=-4.4,z=-2.4;cbox(g,W,H,D,m.wl,x,H/2+.1,z,lo?.001:.05);
  for(let k=0;k<4;k++){const a=z-D/2+k*3;prism(g,[[a,H+.1],[a+3,H+.1],[a+.15,H+2.2]],x-W/2,x+W/2,m.rf);if(!lo){const w=box(g,W-1,1.5,.06,m.gl,x,H+1.1,a+.02);w.rotation.x=.07;}}
  if(!lo){for(const s of[-4.4,0]){box(g,3.4,3.9,.12,m.dr,x+s-1,2.1,z+D/2+.03);for(let k=0;k<6;k++)box(g,3.4,.06,.17,m.dk,x+s-1,.6+k*.6,z+D/2+.05);}for(let k=0;k<7;k++)box(g,.22,H,.26,m.tr,x-W/2+.2+k*(W-.4)/6,H/2+.1,z+D/2+.02);
   for(const s of[-1,1])for(let k=0;k<4;k++)box(g,.08,1.4,1.9,m.gl,x+s*W/2,3.5,z-4.4+k*2.9);aircon(g,x+5.4,.1,z+D/2+1.3,m,1);}
  // second building, chimneys, tanks, pipes
  cbox(g,6,8.2,7,m.wl,7.4,4.2,-4.6,lo?.001:.05);cbox(g,6.3,.4,7.3,m.tr,7.4,8.4,-4.6,.04);if(!lo)for(let k=0;k<3;k++)box(g,5,1,.08,m.gl,7.4,2.1+k*2.4,-1.08);
  for(const q of[[5.8,-9.1],[9,-9.1]]){cyl(g,.95,.7,17,m.c2,q[0],8.6,q[1],'y',lo?8:22);for(const y of lo?[15.4]:[13.4,15.4])cyl(g,.8,.77,.9,m.rd,q[0],y,q[1],'y',lo?8:22);if(!lo)cyl(g,1.1,1.1,.8,m.gr,q[0],.5,q[1],'y',18);}
  for(const q of[[5.6,2.4],[9.8,2.4]]){cyl(g,1.7,1.7,4.2,m.wh,q[0],2.2,q[1],'y',lo?10:26);if(!lo){cyl(g,1.7,.4,.6,m.wh,q[0],4.6,q[1],'y',26);for(const y of[1.2,3.2])cyl(g,1.73,1.73,.08,m.gr,q[0],y,q[1],'y',26);}}
  if(!lo){rod(g,[5.6,4.9,2.4],[5.6,4.9,-1.1],.14,.14,m.st,8);rod(g,[9.8,4.9,2.4],[9.8,4.9,-1.1],.14,.14,m.st,8);rod(g,[x+W/2,4.2,-4],[4.4,4.2,-4],.22,.22,m.st,10);container(g,-9.6,7.2,1.57,m.bx[0],m,.12);container(g,-3.2,7.4,1.57,m.bx[1],m,.12);for(let k=0;k<4;k++)crate(g,m,2.2+(k%2)*.8,.12,6.4+Math.floor(k/2)*1.3,k%3,1.2);
   for(const s of[-1,1]){for(let k=0;k<7;k++)cyl(g,.05,.05,1.3,m.st,s*13.2,.75,-9+k*3,'y',6);rod(g,[s*13.2,1.3,-9.6],[s*13.2,1.3,9.6],.03,.03,m.st,4);}}
  box(g,W*.5,.9,.14,tm,x,H-.7,z+D/2+.14);return{g,camoScale:2};},
 // a place where something is being built
 csite(f,t,lo){const m=M(f),g=new THREE.Group(),tm=team(t),wd=dm('plain',0x9b7a4c),ta=dm('plain',0x5f6a4a),ye=dm('plain',0xc9a127);cyl(g,5.6,5.6,1.5,dm('plain',0x7d6f52),0,-.66,0,'y',lo?10:26);
  if(lo){box(g,2.4,2.5,5,m.bx[0],-2.6,1.4,-1);box(g,2.6,1.2,2.6,ta,1.8,.8,1);return{g,dust:.6};}
  container(g,-3,-1.4,.1,m.bx[0],m,.1);for(let k=0;k<4;k++)box(g,2.6,.09,.24,wd,1.6,.17+k*.1,-3+k*.03);for(let k=0;k<5;k++)crate(g,m,2.6+(k%2)*.7,.1+(k>3?.42:0),-1+Math.floor(k/2)*1.2*(k>3?0:1),k%3);
  cbox(g,2.4,1.2,2.2,ta,.4,.72,1.6,.25);sandbags(g,1.5,4.2,.3,3,m,3);sandbags(g,-2.6,4,-.4,2.5,m,2);for(let k=0;k<8;k++){const a=k*Math.PI/4+.2,b=a+Math.PI/4;cyl(g,.04,.04,1.1,wd,Math.sin(a)*5.2,.6,Math.cos(a)*5.2,'y',6);if(k!==3)rod(g,[Math.sin(a)*5.2,1,Math.cos(a)*5.2],[Math.sin(b)*5.2,1,Math.cos(b)*5.2],.02,.02,ye,4);}
  rod(g,[-.6,.1,-3.2],[.6,3.6,-1.4],.06,.06,wd,6);rod(g,[1.8,.1,-3.2],[.6,3.6,-1.4],.06,.06,wd,6);rod(g,[.6,.1,.2],[.6,3.6,-1.4],.06,.06,wd,6);rod(g,[.6,3.5,-1.4],[.6,1.7,-1.4],.02,.02,m.dk,4);cbox(g,.6,.6,.6,m.bx[2],.6,1.5,-1.4,.04);box(g,1.4,.8,.05,tm,-1.2,1.5,5);for(const s of[-1,1])box(g,.07,1.6,.07,wd,-1.2+s*.6,.8,4.96);
  return{g,dust:.6};}};
function satd(p,x,y,z,r,ry,m){const g=grp(p,x,y,z);g.rotation.y=ry;cyl(g,.06,.05,r,m.gr,0,r/2,0,'y',8);const d=grp(g,0,r,0);d.rotation.x=-.6;tube(d,[[0,.08,.08,0],[r*.25,r*.75,r*.75,0],[r*.4,r,r,0]],m.wh,16);}
for(const f of['us','cn','ru'])for(const k in F)DETAIL[f][k]=(t,lo)=>Object.assign({dust:.3},F[k](f,t,lo));
}
