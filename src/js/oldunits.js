'use strict';
// ================= Cold War equipment =================
// The first generation of every role, used by the progression of the Godot version. The Electron game never fields these;
// they live here because this is where unit tables and models come from (tools/export_godot.mjs).
// `FAC[f].old` lists what differs from `DEF`, `FAC[f].odef` is the full definition, `buildOld(type,team)` the model.
// `scatter`: unguided rockets land this many metres (at most) around the aim point.
Object.assign(W,{
 // United States
 m16:wv('m4',{n:'M16A1 rifle',dmg:16,rng:450,spread:.009,mag:20}),
 law:{n:'M72 LAW',k:'rocket',dmg:420,dt:'at',splash:4,spd:300,g:1,rof:1,mag:1,rel:6,rng:400,spread:.006,snd:'rocket'},
 m68:wv('m256',{n:'105mm M68 gun',dmg:480,rng:2300,spd:1300,rof:4.5,spread:.0022}),
 m185:wv('m284',{n:'155mm howitzer M185',dmg:480,splash:20,spd:450,rng:9000,rof:7,spread:.006}),
 vads:wv('xm914',{n:'20mm Vulcan',dmg:26,rof:.06,mag:120,rng:1800,spread:.008}),
 m26:wv('gmlrs',{n:'M26 rockets',dmg:420,splash:26,mag:12,rof:.5,rel:26,rng:30000,scatter:140}),
 m197:wv('m230',{n:'20mm M197 cannon',dmg:26,rng:1300}),tow:wv('hellfire',{n:'TOW missiles',dmg:700,rng:3500,spd:280,rel:24,lockT:1.2,turn:1.8}),
 m60d:wv('m134',{n:'M60 door guns',rof:.09,mag:200}),
 m61a:wv('gau22',{n:'20mm M61 cannon',dmg:38,rng:1400}),aim9e:wv('aim9',{n:'AIM-9 Sidewinder',dmg:520,rng:7000,spd:750,turn:2.4,lockT:1.3}),
 mk82:wv('mk84',{n:'Mk 82 bombs',dmg:700,splash:20,rof:.25,mag:6,rel:20}),b52l:wv('mk84',{n:'Mk 82 bomb load',dmg:700,splash:20,rof:.12,mag:40,rel:35}),
 mk42:wv('mk45',{n:'5-inch Mk 42 gun',dmg:380,rng:13000,rof:2.4}),sm1:wv('sm2',{n:'SM-1 interceptor',dmg:650,rng:30000,spd:950,mag:4}),
 harp:{n:'Harpoon anti-ship missile',k:'missile',dmg:1300,dt:'he',splash:16,spd:300,rof:4,mag:4,rel:50,rng:30000,lock:'ground',lockT:1.5,turn:1.6,snd:'launch'},
});
Object.assign(W,{
 // China
 t56:wv('m16',{n:'Type 56 rifle',dmg:20,rof:.12,rng:400,spread:.01,mag:30}),rpg69:wv('law',{n:'Type 69 RPG',dmg:480,rel:5}),
 t69g:wv('m68',{n:'100mm Type 69 gun',dmg:440,rng:2200}),pl66:wv('m185',{n:'152mm howitzer PL-66',dmg:500,rng:9500}),
 g37:wv('xm914',{n:'Twin 37mm gun',dmg:48,rof:.14,mag:40,rng:2200}),r122c:wv('m26',{n:'122mm Type 81 rockets',dmg:260,splash:20,mag:40,rof:.22,rel:40,rng:18000,scatter:170}),
 t54g:wv('m2',{n:'Type 54 12.7mm'}),z5g:wv('m60d',{n:'12.7mm door gun',dmg:18,rof:.12}),
 g23p:wv('m197',{n:'23mm gun pods',dmg:28}),hj8:wv('tow',{n:'HJ-8 missiles',mag:4,rng:3200}),r57:wv('hydra',{n:'57mm rockets',dmg:110,mag:32}),
 g301:wv('gau22',{n:'30mm Type 30-1 cannon',dmg:60,rof:.08,mag:60,rng:1300}),pl5:wv('aim9e',{n:'PL-5 missile',mag:2,rel:12}),b250:wv('mk82',{n:'250 kg bombs',dmg:800,splash:21,mag:2,rel:14}),
 h6l:wv('b52l',{n:'250 kg bomb load',dmg:800,splash:21,mag:36}),
 pj33:wv('mk42',{n:'Twin 130mm gun',dmg:400,rof:2.1}),hy2:wv('harp',{n:'HY-2 anti-ship missile',dmg:1800,mag:3,turn:1.2,rng:35000}),hhq7:wv('sm1',{n:'HHQ-7 SAM',dmg:480,rng:12000,mag:8}),
});
Object.assign(W,{
 // Russia (some are variants of the Chinese entries above)
 akm:wv('t56',{n:'AKM rifle'}),rpg7:wv('law',{n:'RPG-7',dmg:500,rel:5}),
 u5ts:wv('m68',{n:'115mm U-5TS gun',dmg:500,spd:1450,rof:5}),d22:wv('m185',{n:'152mm howitzer D-22',dmg:500,rng:9800,rof:7.5}),
 azp23:wv('xm914',{n:'Quad 23mm AZP-23',dmg:22,rof:.045,mag:200,rng:1900,spread:.009}),grad:wv('r122c',{n:'122mm Grad rockets',rng:20000}),
 kpvt:wv('m2',{n:'KPVT 14.5mm',dmg:30,rof:.13}),mi4g:wv('m60d',{n:'12.7mm belly gun',dmg:18,rof:.12}),
 yakb:wv('m197',{n:'12.7mm YakB gun',dmg:18,rof:.05,mag:200}),shturm:wv('tow',{n:'Shturm missiles',rng:4500,spd:400,mag:4}),s5:wv('r57',{n:'S-5 57mm rockets',mag:64}),
 g23l:wv('gau22',{n:'23mm GSh-23L cannon',dmg:42,mag:100,rng:1300}),r13:wv('aim9e',{n:'R-13M missile'}),f250:wv('b250',{n:'FAB-250 bombs',mag:4}),
 t16l:wv('h6l',{n:'FAB-250 bomb load',mag:34}),
 ak726:wv('mk42',{n:'Twin 76mm AK-726',dmg:240,splash:10,rof:.9,rng:11000}),p15:wv('hy2',{n:'P-15 Termit missile',dmg:1700,mag:4,rng:32000}),volna:wv('sm1',{n:'M-1 Volna SAM',dmg:560,rng:15000}),
});
const COST_OLD={inf:1,tank:3,spg:3,aa:2,mlrs:3,hmv:1,uh60:3,heli:4,jet:5,bomber:9,ship:10};
FAC.us.old={inf:{n:'Rifleman, M16',role:'M16A1 + LAW rocket, can take flags',hp:110,w:['m16','law']},tank:{n:'M60A3 Patton',hp:1150,spd:13.5,turn:.8,w:['m68','coax']},spg:{n:'M109A3',hp:750,w:['m185','coax']},
 aa:{n:'M163 Vulcan',role:'20mm anti-aircraft gun',hp:480,spd:17,w:['vads'],wheels:0},mlrs:{n:'M270 MLRS',role:'Unguided 227mm rockets',hp:600,spd:16,w:['m26'],wheels:0},hmv:{n:'M113 APC',role:'Tracked transport, 8 seats, .50 cal',hp:480,spd:17,turn:1.1,seats:8,wheels:0},
 uh60:{n:'UH-1H Huey',role:'Transport helicopter, 8 seats',hp:600,spd:58,seats:8,w:['m60d']},heli:{n:'AH-1 Cobra',hp:680,spd:68,w:['m197','tow','hydra'],flares:8},
 jet:{n:'F-4E Phantom II',stealth:1.15,air:20000,role:'Fighter-bomber',hp:680,spd:230,minSpd:95,maxSpd:330,turnR:.95,flares:8,w:['m61a','aim9e','mk82']},bomber:{n:'B-52D Stratofortress',stealth:1.3,role:'Heavy bomber, unguided bombs',hp:2300,spd:205,minSpd:115,maxSpd:250,turnR:.32,r:19,camD:80,camH:18,w:['b52l']},
 ship:{n:'Charles F. Adams DDG',role:'Destroyer: gun, Harpoon, SM-1',hp:3600,spd:17,w:['mk42','harp','sm1']}};
FAC.cn.old={inf:{n:'Rifleman, Type 56',role:'Type 56 + Type 69 RPG, can take flags',hp:110,w:['t56','rpg69']},tank:{n:'Type 69-II',hp:1050,spd:14,turn:.85,w:['t69g','qjt']},spg:{n:'Type 83 SPG',role:'152mm self-propelled artillery',hp:720,w:['pl66','qjt']},
 aa:{n:'PGZ-88',role:'Twin 37mm anti-aircraft gun',hp:560,spd:14,w:['g37'],wheels:0},mlrs:{n:'Type 81 Rocket Truck',role:'Unguided 122mm rockets',hp:380,spd:21,w:['r122c']},hmv:{n:'Type 63 APC',role:'Tracked transport, 8 seats, 12.7mm',hp:460,spd:17,turn:1.1,seats:8,w:['t54g'],wheels:0},
 uh60:{n:'Z-5',role:'Transport helicopter, 8 seats',hp:620,spd:52,seats:8,w:['z5g']},heli:{n:'Z-9W',role:'Light attack helicopter',hp:600,spd:74,w:['g23p','hj8','r57'],flares:8},
 jet:{n:'J-7 II',stealth:.85,air:12000,role:'Light fighter',hp:540,spd:240,minSpd:95,maxSpd:335,turnR:1.1,r:7,flares:8,w:['g301','pl5','b250']},bomber:{n:'H-6A',stealth:1.2,role:'Bomber, unguided bombs',hp:1900,spd:205,minSpd:110,maxSpd:255,turnR:.42,w:['h6l']},
 ship:{n:'Type 051 Destroyer',role:'130mm guns, HY-2, HHQ-7',hp:3500,spd:17,w:['pj33','hy2','hhq7']}};
FAC.ru.old={inf:{n:'Rifleman, AKM',role:'AKM + RPG-7, can take flags',hp:110,w:['akm','rpg7']},tank:{n:'T-62',role:'Main battle tank',hp:1080,spd:14,turn:.85,w:['u5ts','pkt']},spg:{n:'2S3 Akatsiya',role:'152mm self-propelled artillery',hp:740,w:['d22','pkt']},
 aa:{n:'ZSU-23-4 Shilka',role:'Quad 23mm anti-aircraft gun',hp:480,spd:14,w:['azp23'],wheels:0},mlrs:{n:'BM-21 Grad',role:'Unguided 122mm rockets',hp:380,spd:21,w:['grad']},hmv:{n:'BTR-60PB',role:'Wheeled transport, 8 seats, 14.5mm',hp:440,spd:22,turn:1,seats:8,w:['kpvt']},
 uh60:{n:'Mi-4',role:'Transport helicopter, 8 seats',hp:620,spd:52,seats:8,w:['mi4g']},heli:{n:'Mi-24D Hind',hp:880,spd:84,w:['yakb','shturm','s5'],flares:8},
 jet:{n:'MiG-21bis',stealth:.85,air:14000,role:'Light fighter',hp:550,spd:245,minSpd:95,maxSpd:340,turnR:1.1,r:7,flares:8,w:['g23l','r13','f250']},bomber:{n:'Tu-16 Badger',stealth:1.2,role:'Bomber, unguided bombs',hp:1900,spd:210,minSpd:110,maxSpd:260,turnR:.42,w:['t16l']},
 ship:{n:'Kashin-class Destroyer',role:'76mm guns, Termit, Volna',hp:3300,spd:18,w:['ak726','p15','volna']}};
for(const k in FAC){const F=FAC[k];F.odef={};for(const t in F.old)F.odef[t]=Object.assign({},DEF[t],F.old[t]);}

// ================= models =================
const GUNM=0x2d3324,DARKG=0x26323c,BLK=0x222222;
function dome(p,r,c,x,y,z,sx,sy,sz){const m=new THREE.Mesh(new THREE.SphereGeometry(r,14,6,0,PI*2,0,PI/2),mat(c));m.position.set(x,y,z);m.scale.set(sx||1,sy||1,sz||1);m.castShadow=true;p.add(m);return m;}
function cone(p,r,h,c,x,y,z,seg){const m=new THREE.Mesh(new THREE.ConeGeometry(r,h,seg||10),mat(c));m.rotation.x=PI/2;m.position.set(x,y,z);m.castShadow=true;p.add(m);return m;}
// tracked chassis: sponsons, road wheels, sloped nose
function track(g,P,w,l,n,h){bx(g,w-1,h,l,P.body,0,h/2+.55,0);for(const s of[-1,1]){bx(g,.6,.28,l+.1,P.dark,s*(w/2-.3),1.05,0);bx(g,.56,.2,l-.6,0x1b1b1b,s*(w/2-.3),.12,0);for(let i=0;i<n;i++)cy(g,.4,.4,.5,0x31352c,s*(w/2-.3),.5,-l/2+.8+i*(l-1.6)/(n-1),0,PI/2,9);}
 const a=bx(g,w-1,.9,1.1,P.body,0,h/2+.45,l/2-.1);a.rotation.x=.75;}
function rotorOf(g,x,y,z,len,n,w){const r=grp(g,x,y,z);for(let k=0;k<n;k++){const b=bx(r,.42*(w||1),.07,len/2,0x1e1e1e,Math.sin(k*2*PI/n)*len/4,0,Math.cos(k*2*PI/n)*len/4);b.rotation.y=k*2*PI/n;}cy(g,.18,.22,.7,BLK,x,y-.3,z);return r;}
function tailRotor(g,x,y,z,d){const tr=grp(g,x,y,z);bx(tr,.06,d,.22,0x1e1e1e);bx(tr,.06,.22,d,0x1e1e1e);return tr;}
function skids(g,x,y,l){for(const s of[-1,1]){cy(g,.06,.06,l,BLK,s*x,y,.3,PI/2,0,6);for(const z of[-.9,1.5])bx(g,.08,.8,.08,BLK,s*x*.9,y+.4,z);}}
function rifleman(t,o){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(1.25);
 for(const s of[-1,1])bx(b,.2,.8,.26,P.dark,s*.14,.4,0);bx(b,.54,.66,.32,P.body,0,1.13,0);bx(b,.56,.12,.34,P.acc,0,.86,0);bx(b,.28,.28,.28,0xc9a27e,0,1.62,0);dome(b,.23,P.dark,0,1.7,0,1,.95,1.1);bx(b,.4,.45,.2,o.pack,0,1.2,-.26);
 cy(b,.05,.05,1,o.tube,-.24,1.45,-.1,PI/2,0,7);if(o.head)cone(b,.11,.42,0x4d5a3a,-.24,1.45,.55,7);
 const gun=grp(b,.2,1.28,.15);bx(gun,.06,.09,.55,BLK,0,0,.42);bx(gun,.07,.12,.34,o.wood,0,-.02,.02);bx(gun,.05,.22,.09,o.wood,0,-.15,.3);const m=mz(gun,0,0,.75);return{g,pivot:gun,mz:[m,m]};}
function oldTank(t,o){const P=pal(t),g=grp();track(g,P,o.w,o.l,o.n,o.h);bx(g,o.w-.2,.5,1.5,P.dark,0,o.h+.45,-o.l/2+1);
 const y=o.h+.58,tu=grp(g,0,y,o.tz);dome(tu,1.5,P.body,0,0,0,o.sx,o.sy,o.sz);cy(tu,1.35,1.45,.25,P.dark,0,-.05,0,0,0,14);if(o.bustle)bx(tu,2,.7,1.3,P.body,0,.45,-1.9);
 cy(tu,.36,.4,.3,P.dark,.55,1.5*o.sy*.82,-.3);bx(tu,1.5,.14,.55,P.acc,0,1.5*o.sy*.8,-1);cy(tu,.22,.22,.25,0x3c4038,-.75,.75,1.05,PI/2);
 const pv=grp(tu,0,.5,1.5*o.sz-.35);cy(pv,.1,.13,o.gl,GUNM,0,0,o.gl/2,PI/2);cy(pv,.17,.17,.75,GUNM,0,0,o.gl*o.ev,PI/2);const m=mz(pv,0,0,o.gl+.1);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:.35};}
function oldSpg(t,o){const P=pal(t),g=grp();track(g,P,3.4,o.l,o.n,1.15);const tu=grp(g,0,1.72,-.9);bx(tu,o.tw,1.35,o.tl,P.body,0,.68,0);const f=bx(tu,o.tw-.1,1.2,.9,P.body,0,.55,o.tl/2);f.rotation.x=-.5;bx(tu,o.tw+.02,.22,1,P.acc,0,1.15,-1);cy(tu,.38,.4,.3,P.dark,.6,1.5,.2);bx(tu,1.5,.7,.5,P.dark,0,.6,-o.tl/2-.2);
 const pv=grp(tu,0,.65,o.tl/2);cy(pv,.14,.19,o.gl,GUNM,0,0,o.gl/2,PI/2);cy(pv,.27,.27,.65,GUNM,0,0,o.gl-.1,PI/2);cy(pv,.26,.26,.6,GUNM,0,0,o.gl*.55,PI/2);const m=mz(pv,0,0,o.gl+.3);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:1.15};}
function gunAA(t,o){const P=pal(t),g=grp();if(o.apc)apcHull(g,P,4.9,5);else track(g,P,3.1,o.l,o.n,1);const tu=grp(g,0,o.apc?2.25:1.6,o.tz||0);
 if(o.apc){cy(tu,.95,1.05,.55,P.body,0,.2,0,0,0,12);bx(tu,.35,.35,.5,P.dark,.75,.65,.2);}else{bx(tu,2.5,1,2.7,P.body,0,.5,-.1);const f=bx(tu,2.4,.9,.8,P.body,0,.42,1.25);f.rotation.x=-.5;}
 bx(tu,o.apc?1.3:2.52,.16,.8,P.acc,0,o.apc?.42:.85,-.7);let dish=null;if(o.dish){bx(tu,.15,1.1,.15,P.dark,0,1.4,-1.2);cy(tu,.75,.6,.25,0xb9bdb6,0,2,-1.05,PI/2-.2,0,12);}
 const pv=grp(tu,0,.55,o.apc?.5:1.35);for(const q of o.guns)cy(pv,o.gr,o.gr*1.2,o.gl,BLK,q[0],q[1],o.gl/2,PI/2,0,7);if(o.apc)cy(pv,.2,.2,.7,P.dark,0,0,.1,PI/2);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,o.gl+.1)],maxE:1.4};}
function rocketTruck(t,o){const P=pal(t),g=grp();bx(g,2.3,.45,7.2,P.dark,0,1.15,0);bx(g,2.3,1.35,1.5,P.body,0,2.1,2);bx(g,2.1,.55,.08,0x203040,0,2.4,2.78);bx(g,1.5,.95,1.4,P.body,0,1.75,3.3);bx(g,2.32,.2,.9,P.acc,0,2.72,2);for(const s of[-1,1])bx(g,.5,.25,1.3,P.body,s*.98,1.4,3.2);wheels(g,1.05,[-2.7,-1.4,3],.58);
 const tu=grp(g,0,1.5,-1.9);cy(tu,.8,.9,.35,P.dark);const pv=grp(tu,0,.5,-1);for(let a=0;a<10;a++)for(let b=0;b<4;b++)cy(pv,.095,.095,3.1,o.tube||P.body,-1+a*.222,.12+b*.24,1.3,PI/2,0,6);bx(pv,2.3,.08,2.6,P.dark,0,-.04,1.3);const m=mz(pv,0,.5,3);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:.95};}
function apcHull(g,P,l,n){track(g,P,2.75,l,n,1.35);bx(g,2.7,.95,l-.5,P.body,0,1.65,-.2);const f=bx(g,2.66,1.2,.5,P.body,0,1.5,l/2-.25);f.rotation.x=-.65;bx(g,2.72,.16,.9,P.acc,0,1.8,-.9);}
function apcGun(g,P,y,z,shield,l){const tu=grp(g,0,y,z);if(shield)cy(tu,.62,.75,.5,P.body,0,.2,0,0,0,10);else{cy(tu,.42,.46,.25,P.dark);bx(tu,.9,.45,.08,P.dark,0,.4,.3);}const pv=grp(tu,0,.35,.35);cy(pv,.055,.07,l,BLK,0,0,l/2,PI/2,0,7);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,l+.1)],maxE:.9};}
function mi4(t){const P=pal(t),g=grp();bx(g,2,2.1,5.6,P.body,0,-.1,.3);dome(g,1.05,P.body,0,-1.15,3.1,1,2,1.3);bx(g,1.8,1,1.3,DARKG,0,1.2,2.1);bx(g,1.9,.75,2.6,P.body,0,1.25,.1);cy(g,.38,.75,6.6,P.body,0,.55,-5.6,PI/2);bx(g,.2,2.2,1,P.body,0,1.5,-8.7);bx(g,2.6,.1,.8,P.dark,0,.5,-7.4);bx(g,2.04,.35,1.2,P.acc,0,.1,-1.6);for(const s of[-1,1]){bx(g,.06,.45,2.6,0x14181a,s*1.01,.2,.4);cy(g,.36,.36,.25,BLK,s*.7,-1.35,2.6,0,PI/2);cy(g,.45,.45,.28,BLK,s*1.5,-1.25,-1.1,0,PI/2);bx(g,.1,1.2,.1,BLK,s*1.3,-.7,-1.1);}
 const rotor=rotorOf(g,0,2.35,.4,17,4),tr=tailRotor(g,.3,2.4,-8.9,2.9);const tu=grp(g,0,-1.35,1.6),pv=grp(tu);cy(pv,.07,.07,1.1,BLK,0,0,.55,PI/2);return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.2)],maxE:.6};}
function mig21(t,nose){const P=pal(t),g=grp();cy(g,.72,.78,11.4,P.air,0,0,-.6,PI/2,0,14);cy(g,.52,.72,1.4,P.air,0,0,5.8,PI/2,0,14);cone(g,.36,1.5,nose,0,0,6.9,12);bx(g,.62,.5,2,0x2a3946,0,.72,3.2);bx(g,.7,.55,5.4,P.air,0,.62,-.6);
 flatShape([[0,1.8],[3.7,-3.1],[3.7,-3.6],[0,-3.6],[-3.7,-3.6],[-3.7,-3.1]],.14,P.air,g);flatShape([[0,-4.3],[1.95,-6.1],[1.95,-6.7],[0,-6],[-1.95,-6.7],[-1.95,-6.1]],.12,P.air,g);
 const f=bx(g,.13,2.5,2,P.acc,0,1.75,-5.2);f.rotation.x=-.42;bx(g,.12,.6,1.3,P.dark,0,-.95,-4.4);cy(g,.6,.66,.6,BLK,0,0,-6.5,PI/2);for(const s of[-1,1])cy(g,.08,.08,2.5,0xd8d8d2,s*2.3,-.45,-1.2,PI/2,0,7);cy(g,.24,.24,3.6,P.dark,0,-1,-.4,PI/2);return{g,mz:[mz(g,.3,-.6,3.5),mz(g,2.3,-.5,0),mz(g,0,-1.3,0)]};}
function badger(t,glass){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(.8);cy(b,1.5,1.5,24,P.air,0,0,1,PI/2,0,14);cone(b,1.5,3.6,glass?0x33424e:P.air,0,0,14.8,12);const tl=cone(b,1.5,8,P.air,0,.3,-15,12);tl.rotation.x=-PI/2;bx(b,1.5,.8,1.8,DARKG,0,1.35,10.8);
 flatShape([[0,6],[4,3],[18,-7],[18,-9.4],[4,-3.4],[0,-3.4],[-4,-3.4],[-18,-9.4],[-18,-7],[-4,3]],.45,P.air,b);flatShape([[0,-12.5],[6,-16.5],[6,-18],[0,-15.5],[-6,-18],[-6,-16.5]],.28,P.air,b);const f=bx(b,.35,5.4,3.6,P.acc,0,3.7,-14.6);f.rotation.x=-.45;
 for(const s of[-1,1]){cy(b,1.05,1.2,9,P.dark,s*2.3,-.1,-.5,PI/2);cy(b,.7,.3,4.6,P.air,s*7.4,-.3,-4.2,PI/2);}return{g,mz:[mz(g,0,-2,0)]};}
// destroyer hull with a pointed bow, main deck at y=3
function hull(g,P,w,l){bx(g,w,5.4,l,P.ship,0,.3,-7);const c=new THREE.Mesh(new THREE.ConeGeometry(w*.707,17,4),mat(P.ship));c.rotation.set(PI/2,PI/4,0);c.scale.set(1,1,5.4/w);c.position.set(0,.3,l/2-7+8.5);c.castShadow=true;g.add(c);bx(g,w-.4,.25,l,0x5b6066,0,3.05,-7);}
function funnel(g,x,y,z,r,h){const m=cy(g,r*.85,r,h,0x60656b,x,y+h/2,z,-.12,0,12);cy(g,r*.88,r*.88,.8,BLK,x,y+h,z-.4,-.12,0,12);return m;}
function navalGun(g,P,y,z,n,back,s){const tu=grp(g,0,y,z);bx(tu,2.7*s,1.7*s,3.3*s,P.ship,0,.6,0);const f=bx(tu,2.6*s,1.3*s,1.1*s,P.ship,0,.45,1.7*s);f.rotation.x=-.45;const pv=grp(tu,0,.7,1.6*s);for(let i=0;i<n;i++)cy(pv,.13*s,.18*s,5.6*s,0x4a4f55,(i-(n-1)/2)*.75*s,0,2.8*s,PI/2);if(back)tu.rotation.y=PI;return{tu,pv,len:5.8*s};}
function mast(g,y,z,h){cy(g,.18,.4,h,0x555a60,0,y+h/2,z);for(const k of[.55,.8])bx(g,4.6*(1.3-k),.25,.25,0x555a60,0,y+h*k,z);bx(g,3.4,1.3,.3,0x4b5056,0,y+h*.68,z+.6);}
const BUILD_OLD={
 us:{inf:t=>rifleman(t,{pack:0x5a5f42,tube:0x48503c,wood:0x24241f}),
  tank:t=>oldTank(t,{w:3.6,l:6.9,n:6,h:1.35,tz:.2,sx:1.02,sy:.78,sz:1.25,bustle:true,gl:5,ev:.62}),
  spg:t=>oldSpg(t,{l:6.3,n:7,tw:3.05,tl:3.5,gl:5.2}),
  aa:t=>gunAA(t,{apc:true,tz:-.5,guns:[[0,.09],[.09,0],[-.09,0],[0,-.09],[.06,.06],[-.06,-.06]],gr:.04,gl:1.9}),
  mlrs(t){const P=pal(t),g=grp();track(g,P,3,6.9,6,.75);bx(g,2.7,1.5,1.8,P.body,0,2.1,2.4);const f=bx(g,2.5,.6,.1,0x203040,0,2.4,3.32);f.rotation.x=-.15;bx(g,2.72,.16,.8,P.acc,0,2.9,2.4);const tu=grp(g,0,1.5,-1.3);bx(tu,2,.4,2.2,P.dark);const pv=grp(tu,0,.4,-1.2);bx(pv,2.7,1.5,4,P.body,0,.75,1.3);for(let a=0;a<6;a++)for(let b=0;b<2;b++)cy(pv,.17,.17,.12,BLK,-1.05+a*.42,.45+b*.6,3.32,PI/2,0,8);const m=mz(pv,0,.75,3.5);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:1.05};},
  hmv(t){const P=pal(t),g=grp();apcHull(g,P,4.9,5);return apcGun(g,P,2.25,.3,false,1.6);},
  uh60(t){const P=pal(t),g=grp();bx(g,2.3,1.7,3.6,P.body,0,0,.4);bx(g,2.1,.75,1.5,P.body,0,-.45,2.8);const w=bx(g,2.05,1,1.5,DARKG,0,.3,2.6);w.rotation.x=.25;bx(g,1.3,.75,2.6,P.dark,0,1.15,-.2);cy(g,.22,.55,6.4,P.body,0,.45,-4.5,PI/2);const f=bx(g,.16,2,.9,P.body,0,1.3,-7.8);f.rotation.x=-.5;bx(g,2.6,.08,.6,P.dark,0,.5,-5.8);bx(g,2.34,1.1,1.5,0x14181a,0,.05,.3);bx(g,2.34,.25,.8,P.acc,0,.1,-1.1);skids(g,1.25,-1.5,4.2);
   const rotor=rotorOf(g,0,2.15,0,14.6,2,1.3),tr=tailRotor(g,.3,2.1,-8.1,2.5);const tu=grp(g,1.2,-.3,.9),pv=grp(tu);cy(pv,.06,.06,1.1,BLK,0,0,.55,PI/2);return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.2)],maxE:.6};},
  heli(t){const P=pal(t),g=grp();bx(g,.98,1.45,4.8,P.body,0,0,0);cone(g,.62,2,P.body,0,-.25,3.4,8);const c=bx(g,.86,.7,3.1,DARKG,0,.75,1.5);c.rotation.x=.14;bx(g,.95,.7,2.3,P.dark,0,1.05,-1.2);cy(g,.2,.45,6.2,P.body,0,.3,-5.3,PI/2);const f=bx(g,.14,1.9,.9,P.body,0,1.15,-8.5);f.rotation.x=-.5;bx(g,2.2,.08,.6,P.dark,0,.3,-6.2);bx(g,3.3,.12,.9,P.dark,0,-.1,-.2);for(const s of[-1,1]){cy(g,.24,.24,1.6,0x333333,s*1.05,-.4,0,PI/2);bx(g,.4,.5,1.3,0x3a4030,s*1.6,-.42,-.1);}bx(g,1,.28,1,P.acc,0,.25,-1.7);skids(g,.95,-1.45,3.4);
   const rotor=rotorOf(g,0,2,-.4,13.4,2,1.5),tr=tailRotor(g,.28,1.95,-8.8,2.5);const tu=grp(g,0,-.9,3),pv=grp(tu);cy(pv,.06,.06,1.2,BLK,0,0,.6,PI/2);return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.3),mz(g,1.6,-.4,.8),mz(g,-1.05,-.4,1)],maxE:.6};},
  jet(t){const P=pal(t),g=grp();bx(g,2.5,1.25,9.4,P.air,0,-.1,-1.4);cy(g,.55,.8,6,P.air,0,.15,5.2,PI/2,0,12);cone(g,.55,2.4,0x2b2f33,0,.15,9.4,12);bx(g,.8,.6,3.4,0x2a3946,0,.85,4.4);for(const s of[-1,1]){bx(g,.6,1.05,.12,BLK,s*1.12,-.05,3.34);cy(g,.55,.6,1.2,BLK,s*.62,-.35,-6.2,PI/2);const w=flatShape([[0,-3.4],[1.9*s,-4.2],[1.9*s,-5],[0,-4.2]],.16,P.air,g);w.position.set(s*3.6,0,.2);w.rotation.z=s*.32;const h=flatShape([[0,-6],[2.5*s,-7.8],[2.5*s,-8.6],[0,-8]],.14,P.air,g);h.position.y=.35;h.rotation.z=-s*.38;cy(g,.3,.3,4.4,P.dark,s*3.1,-.55,-1.6,PI/2);}
   flatShape([[0,1.6],[3.7,-3.1],[3.7,-4.1],[0,-4.6],[-3.7,-4.1],[-3.7,-3.1]],.18,P.air,g);const f=bx(g,.16,2,2.8,P.acc,0,1.4,-6.6);f.rotation.x=-.6;return{g,mz:[mz(g,0,-.4,8),mz(g,2.2,-.6,0),mz(g,0,-1.1,0)]};},
  bomber(t){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(.78);cy(b,1.6,1.6,34,P.air,0,0,0,PI/2,0,14);cone(b,1.6,4.6,0x30353a,0,-.1,19.2,12);const tl=cone(b,1.6,7,P.air,0,.3,-20.4,12);tl.rotation.x=-PI/2;bx(b,1.7,.8,2,DARKG,0,1.3,15.4);
   flatShape([[0,8],[27,-10],[27,-12],[0,1],[-27,-12],[-27,-10]],.5,P.air,b).position.y=1.3;flatShape([[0,-17],[8,-21.5],[8,-23],[0,-20.5],[-8,-23],[-8,-21.5]],.3,P.air,b);const f=bx(b,.4,7.5,4.4,P.acc,0,4.6,-19);f.rotation.x=-.35;for(const s of[-1,1])for(const q of[[9.5,.6],[17,-4.4]])for(const k of[-.65,.65])cy(b,.55,.6,4.4,P.dark,s*q[0]+k,-.2,q[1]+1.6,PI/2);return{g,mz:[mz(g,0,-2,0)]};},
  ship(t){const P=pal(t),g=grp();hull(g,P,10.5,72);bx(g,7.6,5,13,P.ship,0,5.6,8);bx(g,6.4,2.6,7,P.ship,0,9.4,9.5);bx(g,6.5,.9,.2,0x1e2830,0,9.9,13.05);bx(g,7.65,.6,13.05,P.acc,0,7.7,8);mast(g,10.6,6,13);funnel(g,0,3,-3,1.9,7);bx(g,6.5,3,15,P.ship,0,4.6,-13);funnel(g,0,5.5,-14,1.8,5.5);bx(g,3.4,1.2,3,0x4b5056,0,7.2,-20);const a=navalGun(g,P,3.4,24,1,false,1.15);navalGun(g,P,3.4,-26,1,true,1.15);
   bx(g,1.6,1.6,1.6,P.ship,0,4,-36);bx(g,.35,.5,4,0xe2e2dc,0,5.3,-35);bx(g,2.6,1,2.6,0x3a3f45,0,6.6,-8.4);return{g,turret:a.tu,pivot:a.pv,mz:[mz(a.pv,0,0,a.len),mz(g,0,7.5,-8.4),mz(g,0,6,-35)],maxE:.8};}},
 cn:{inf:t=>rifleman(t,{pack:0x6a6a48,tube:0x4a4f3c,wood:0x7a4a24,head:true}),
  tank:t=>oldTank(t,{w:3.27,l:6.3,n:5,h:1.02,tz:.55,sx:.95,sy:.62,sz:1.02,gl:5.3,ev:.92}),
  spg:t=>oldSpg(t,{l:6.8,n:6,tw:2.95,tl:3.2,gl:4.9}),
  aa:t=>gunAA(t,{l:6.2,n:6,guns:[[-.5,0],[.5,0]],gr:.075,gl:3}),
  mlrs:t=>rocketTruck(t,{}),
  hmv(t){const P=pal(t),g=grp();track(g,P,2.9,5.4,4,.95);bx(g,2.7,.6,4.4,P.body,0,1.55,-.4);const f=bx(g,2.66,.12,1.6,P.body,0,1.5,2.2);f.rotation.x=.42;bx(g,2.72,.14,.9,P.acc,0,1.75,-1.2);return apcGun(g,P,1.95,.2,false,1.6);},
  uh60:mi4,
  heli(t){const P=pal(t),g=grp();dome(g,1.05,P.body,0,-.15,2.2,.95,.8,1.9);dome(g,1.05,P.body,0,-.15,2.2,.95,-.7,1.9);bx(g,1.95,1.55,3.3,P.body,0,-.1,.4);const w=bx(g,1.7,.7,1.5,DARKG,0,.45,2.3);w.rotation.x=.35;bx(g,1.4,.7,3.4,P.body,0,.95,-.3);cy(g,.3,.7,5.6,P.body,0,.35,-4,PI/2);bx(g,.45,2.4,1.3,P.body,0,1,-7.2);cy(g,.55,.55,.5,BLK,0,.45,-7.1,0,PI/2,14);bx(g,2.8,.1,.7,P.dark,0,.3,-5.9);for(const s of[-1,1])bx(g,.1,.9,.8,P.body,s*1.4,.55,-6);bx(g,3.6,.12,.5,P.dark,0,-.5,.3);for(const s of[-1,1])cy(g,.25,.25,1.7,0x333333,s*1.75,-.55,.4,PI/2);bx(g,1.98,.28,1,P.acc,0,.1,-.9);
   const rotor=rotorOf(g,0,1.85,.1,12,4);const tu=grp(g,0,-.9,1.8),pv=grp(tu);cy(pv,.06,.06,1.1,BLK,.4,0,.5,PI/2);return{g,turret:tu,pivot:pv,rotor,mz:[mz(pv,.4,0,1.1),mz(g,1.75,-.55,1.4),mz(g,-1.75,-.55,1.4)],maxE:.5};},
  jet:t=>mig21(t,0x3d4a40),bomber:t=>badger(t,true),
  ship(t){const P=pal(t),g=grp();hull(g,P,10.2,76);bx(g,7,4.4,9,P.ship,0,5.3,10);bx(g,5.6,2.6,5,P.ship,0,8.7,11);bx(g,5.7,.8,.2,0x1e2830,0,9.2,13.55);bx(g,7.05,.6,9.05,P.acc,0,7.1,10);mast(g,9.9,8,13);funnel(g,0,3,2,1.8,6.5);funnel(g,0,3,-17,1.8,6.5);for(const z of[-6,-25]){bx(g,6.8,.8,5,0x4b5056,0,3.7,z);for(const s of[-1,0,1]){const c=cy(g,.95,.95,6.4,0x8b9297,s*2.1,5.4,z,PI/2+.22,0,10);c.castShadow=true;}}const a=navalGun(g,P,3.4,24,2,false,1.2);navalGun(g,P,3.4,-37,2,true,1.2);bx(g,2.6,1.8,2.4,0x4b5056,0,4.2,-31);
   return{g,turret:a.tu,pivot:a.pv,mz:[mz(a.pv,0,0,a.len),mz(g,0,6,-3),mz(g,0,5.6,-31)],maxE:.8};}},
 ru:{inf:t=>rifleman(t,{pack:0x55583c,tube:0x5b4a30,wood:0x6b3d1c,head:true}),
  tank:t=>oldTank(t,{w:3.35,l:6.7,n:5,h:1.05,tz:.35,sx:1.05,sy:.62,sz:1.05,gl:5.8,ev:.7}),
  spg:t=>oldSpg(t,{l:7.2,n:6,tw:3.05,tl:3.5,gl:4.6}),
  aa:t=>gunAA(t,{l:6,n:6,guns:[[-.42,.12],[.42,.12],[-.42,-.12],[.42,-.12]],gr:.05,gl:1.9,dish:true}),
  mlrs:t=>rocketTruck(t,{tube:0x4b5540}),
  hmv(t){const P=pal(t),g=grp();bx(g,2.7,.9,6.8,P.body,0,1.35,0);const a=bx(g,2.6,.12,1.5,P.body,0,1.6,3.8);a.rotation.x=.5;const b=bx(g,2.6,.12,1.6,P.body,0,1.05,3.8);b.rotation.x=-.5;bx(g,2.2,.55,5.4,P.body,0,2,-.4);for(const s of[-1,1])bx(g,.7,.3,.08,0x203040,s*.6,2.02,2.34);bx(g,2.72,.16,1,P.acc,0,1.6,-1.6);wheels(g,1.2,[-2.6,-1.1,.8,2.3],.55);return apcGun(g,P,2.3,1,true,1.8);},
  uh60:mi4,
  heli(t){const P=pal(t),g=grp();bx(g,1.7,1.9,5.6,P.body,0,0,-.6);bx(g,1.2,1.2,2.6,P.body,0,-.35,3.2);for(const q of[[.35,3.9],[.85,2.4]]){dome(g,.62,DARKG,0,q[0]-.1,q[1],.92,1.1,1.25);}bx(g,1.5,.8,3.6,P.dark,0,1.25,-.4);cy(g,.28,.7,6.4,P.body,0,.4,-6.4,PI/2);const f=bx(g,.18,2.6,1.2,P.body,0,1.5,-9.6);f.rotation.x=-.45;bx(g,3,.1,.8,P.dark,0,.4,-8.4);for(const s of[-1,1]){const w=bx(g,2.4,.16,1.3,P.dark,s*1.9,.05,-.8);w.rotation.z=-s*.24;cy(g,.27,.27,1.7,0x333333,s*1.9,-.45,-.6,PI/2);bx(g,.2,.35,1.5,0x3a4030,s*3,-.55,-.6);cy(g,.32,.32,.22,BLK,s*.95,-1.35,-1.6,0,PI/2);}cy(g,.28,.28,.3,BLK,0,-1.4,2.6,0,PI/2);bx(g,1.72,.32,1.2,P.acc,0,.35,-2.4);
   const rotor=rotorOf(g,0,2.2,-.4,16.5,5),tr=tailRotor(g,-.32,2.5,-10,3.2);const tu=grp(g,0,-1.05,4.1),pv=grp(tu);cy(pv,.09,.09,1.1,BLK,0,0,.55,PI/2);return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.2),mz(g,3,-.55,.5),mz(g,-1.9,-.45,.5)],maxE:.5};},
  jet:t=>mig21(t,0x3b6b4a),bomber:t=>badger(t,false),
  ship(t){const P=pal(t),g=grp();hull(g,P,10.4,80);bx(g,7.4,3.4,16,P.ship,0,4.8,8);bx(g,5.8,3,6,P.ship,0,8,11);bx(g,5.9,.8,.2,0x1e2830,0,8.7,14.05);bx(g,7.45,.6,16.05,P.acc,0,6.1,8);mast(g,9.4,7,12);for(const s of[-1,1]){const a=funnel(g,s*2,4,-1,1.4,6);a.rotation.z=-s*.2;const b=funnel(g,s*2,4,-16,1.4,6);b.rotation.z=-s*.2;}bx(g,6.6,2.4,22,P.ship,0,4.2,-14);mast(g,5.4,-8.5,11);
   const a=navalGun(g,P,3.4,28,2,false,.9);navalGun(g,P,3.4,-40,2,true,.9);for(const z of[20,-31]){cy(g,.5,.8,1.6,P.ship,0,5.4,z);for(const s of[-1,1])bx(g,.35,.4,4.4,0xe2e2dc,s*.8,6.6,z);}for(const s of[-1,1])for(const z of[-24,-28]){const c=bx(g,1.5,1.6,5.4,0x8b9297,s*4.2,4.6,z);c.rotation.x=.22;}return{g,turret:a.tu,pivot:a.pv,mz:[mz(a.pv,0,0,a.len),mz(g,4.2,6,-26),mz(g,0,7.4,20)],maxE:.8};}},
};
const buildOld=(ty,t)=>BUILD_OLD[TEAM[t].fac][ty](t);
