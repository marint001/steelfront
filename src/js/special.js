'use strict';
// ================= sniper, scout, jet drone trucks and the rocket launchers of the two countries of the map =================
// Used by the Godot version only, like wings.js: everything goes into `DR` and `W`, tools/export_godot.mjs merges it. Models: detail_special.js, soldiers in detail_misc.js.
// Fields the Godot rules read:
//   kind   "inf" = walks, boards and behaves like a soldier, "kam" = truck with one-way drones, "mlrs" = rocket launcher. Rules ask `e.kin`, not `e.type`
//   scope  looks through a scope or binoculars with the right mouse button, magnified so many times; his other weapons move to E and C
//   hide   how much harder he is to see while he has not fired for some seconds (times `stealth`)
//   eyes   sees enemies on the ground so many times further than others
//   side   only the army of this country ("th", "kh") has it, whatever its arsenal is; comes with the modern rocket launcher (tech.gd, LOCAL)
//   jink   (weapon) sideways G of a ballistic missile that dodges interceptors on its way down, see motors.js
Object.assign(W,{
 m2010:{n:'M2010 sniper rifle',k:'bullet',dmg:150,dt:'small',spd:900,rof:1.7,mag:5,rel:3.4,rng:1300,spread:.0004,snd:'c30'},
 qbu202:{n:'QBU-202 sniper rifle',k:'bullet',dmg:155,dt:'small',spd:880,rof:1.8,mag:5,rel:3.4,rng:1250,spread:.0004,snd:'c30'},
 sv98:{n:'SV-98M sniper rifle',k:'bullet',dmg:155,dt:'small',spd:870,rof:1.8,mag:10,rel:4,rng:1200,spread:.00045,snd:'c30'},
 m21:{n:'M21 sniper rifle',k:'bullet',dmg:95,dt:'small',spd:850,rof:.8,mag:20,rel:3,rng:850,spread:.0008,snd:'c30'},
 t79s:{n:'Type 79 sniper rifle',k:'bullet',dmg:95,dt:'small',spd:830,rof:.8,mag:10,rel:2.8,rng:850,spread:.0009,snd:'c30'},
 svd:{n:'SVD Dragunov',k:'bullet',dmg:95,dt:'small',spd:830,rof:.8,mag:10,rel:2.6,rng:900,spread:.0008,snd:'c30'},
 kamj_us:{n:'Barracuda-500 jet drone',k:'drone',drone:'d_kamj',guide:'point',base:true,rof:3,mag:3,rel:60,dmg:620,dt:'he',splash:15,spd:200,rng:150000},
 dti302:{n:'DTI-1G 302mm guided rocket',k:'missile',guide:'point',dmg:1500,dt:'he',splash:34,spd:1300,rof:3,mag:4,rel:75,rng:150000,turn:1.4,loft:.5,snd:'launch',vls:true,ballistic:true,look:'phl'},
 acc160:{n:'Accular 160mm guided rockets',k:'missile',guide:'point',dmg:480,dt:'he',splash:19,spd:800,rof:.8,mag:10,rel:26,rng:40000,turn:1.5,loft:.45,snd:'launch',vls:true,ballistic:true,look:'gmlrs'},
 extra306:{n:'EXTRA 306mm guided rockets',k:'missile',guide:'point',dmg:1250,dt:'he',splash:30,spd:1300,rof:2,mag:4,rel:65,rng:150000,turn:1.4,loft:.5,snd:'launch',vls:true,ballistic:true,look:'tornado'},
 phl300:{n:'300mm PHL-03 rockets',k:'missile',guide:'point',dmg:780,dt:'he',splash:28,spd:1050,rof:.8,mag:12,rel:42,rng:110000,turn:1.5,loft:.45,snd:'launch',vls:true,ballistic:true,scatter:70,look:'tornado'},
 rm122:Object.assign({},W.grad,{n:'122mm RM-70 rockets',rel:22,key:undefined,look:'grad'})});
delete W.rm122.key;
W.kamj_cn=Object.assign({},W.kamj_us,{n:'CS-500 jet drone',spd:165,dmg:680});W.kamj_ru=Object.assign({},W.kamj_us,{n:'Geran-3 jet drone',spd:150,dmg:760,splash:16});
DR.ORDER.push('snip','scout','kamj','dti','d11a','phl3','rm70'); // the four launchers stay last: a side only sees its own two
Object.assign(DR.MIX,{inf:.24,snip:.02,scout:.025,kam:.015,kamj:.015,dti:.012,d11a:.012,phl3:.012,rm70:.012});
Object.assign(DR.NEED,{kamj:'depot',dti:'depot',d11a:'depot',phl3:'depot',rm70:'depot'});
Object.assign(DR.COST,{snip:2,scout:2,kamj:8,dti:9,d11a:9,phl3:8,rm70:4,d_kamj:1});Object.assign(DR.COST_OLD,{snip:2,scout:1});
Object.assign(DR.def,{
 snip:{n:'Sniper',role:'Hits soldiers far away, hard to see',cls:'soft',kind:'inf',hp:100,spd:6,r:1.4,cy:1.1,dom:'ground',w:[],scope:10,hide:.3,camD:6,camH:2.3},
 scout:{n:'Scout',role:'Sees 2.5 times further, helps artillery to aim',cls:'soft',kind:'inf',hp:105,spd:8,r:1.4,cy:1.1,dom:'ground',w:[],scope:7,hide:.45,eyes:2.5,camD:6,camH:2.3},
 kamj:{n:'Jet Drone Truck',role:'3 fast kamikaze drones with a jet engine',cls:'armor',kind:'kam',hp:420,spd:20,turn:.8,r:4.8,cy:1.8,dom:'ground',camD:20,camH:8},
 d_kamj:{n:'Jet kamikaze drone',role:'',cls:'air',hp:45,r:2,cy:0,dom:'drone',w:[],turn:.36,alt:110,bat:1300,stealth:.15,lockable:1,camD:13,camH:3},
 dti:{n:'DTI-1G',role:'Thai 302mm guided rockets, 150 km',cls:'armor',kind:'mlrs',side:'th',hp:660,spd:18,turn:.75,r:5.4,cy:1.9,dom:'ground',w:['dti302'],camD:22,camH:9},
 d11a:{n:'D11A',role:'Thai launcher: 160mm and 306mm rockets',cls:'armor',kind:'mlrs',side:'th',hp:660,spd:21,turn:.8,r:5.2,cy:1.9,dom:'ground',w:['acc160','extra306'],camD:22,camH:9},
 phl3:{n:'PHL-03',role:'Cambodian 300mm rockets, 110 km',cls:'armor',kind:'mlrs',side:'kh',hp:660,spd:18,turn:.75,r:5.4,cy:1.9,dom:'ground',w:['phl300'],camD:22,camH:9},
 rm70:{n:'RM-70',role:'Cambodian armoured truck, 40 rockets, loads fast',cls:'armor',kind:'mlrs',side:'kh',hp:640,spd:20,turn:.8,r:5,cy:1.9,dom:'ground',w:['rm122'],camD:20,camH:8}});
Object.assign(DR.u.us,{snip:{w:['m2010']},snip_old:{n:'Sniper, M21',hp:95,w:['m21']},scout:{w:['m4','quad']},scout_old:{n:'Scout, M16',hp:100,w:['m16','quad']},kamj:{n:'Barracuda-500 Launcher',w:['kamj_us']},d_kamj:{n:'Barracuda-500'}});
Object.assign(DR.u.cn,{snip:{w:['qbu202']},snip_old:{n:'Sniper, Type 79',hp:95,w:['t79s']},scout:{w:['qbz','quad']},scout_old:{n:'Scout, Type 56',hp:100,w:['t56','quad']},kamj:{n:'CS-500 Drone Truck',w:['kamj_cn']},d_kamj:{n:'CS-500 drone'}});
Object.assign(DR.u.ru,{snip:{w:['sv98']},snip_old:{n:'Sniper, SVD',hp:95,w:['svd']},scout:{w:['ak12','quad']},scout_old:{n:'Scout, AKM',hp:100,w:['akm','quad']},kamj:{n:'Geran-3 Drone Truck',w:['kamj_ru']},d_kamj:{n:'Geran-3 drone'}});
// ---------------- simple models (small, far away) ----------------
BUILD_DR.snip=t=>rifleman(t,{pack:0x55583c,tube:0x3a3f2c,wood:0x3a3528});BUILD_DR.scout=t=>rifleman(t,{pack:0x4a5038,tube:0x2f3330,wood:0x24241f});
BUILD_DR.d_kamj=t=>{const P=pal(t),g=grp();cy(g,.2,.22,3,0x8b8f8a,0,0,0,PI/2,0,8);cone(g,.2,.5,0x4a4f55,0,0,1.75,8);bx(g,2.6,.05,.4,0x8b8f8a,0,.1,-.1);for(const s of[-1,1])bx(g,.05,.5,.35,P.acc,s*.25,.25,-1.35);return{g,mz:[]};};
BUILD_DR.kamj=t=>{const P=pal(t),g=grp();cabTruck(g,P,8.4);for(let k=0;k<3;k++){const c=bx(g,.75,.75,4.6,P.dark,(k-1)*.82,2,-1.7);c.rotation.x=-.2;}return{g,mz:[mz(g,0,3.2,1)]};};
for(const[k,n,m]of[['dti',2,2],['d11a',2,1],['phl3',4,3],['rm70',6,3]])BUILD_DR[k]=t=>{const P=pal(t),g=grp();bx(g,2.8,.7,10,P.dark,0,1.3,0);bx(g,2.8,1.8,2.2,P.body,0,2.4,4);bx(g,2.5,.7,.1,0x203040,0,2.8,5.12);wheels(g,1.3,[-3.8,-2.5,2,3.4],.68);
 const tu=grp(g,0,1.9,-2.4),pv=grp(tu,0,.4,-1.5);for(let a=0;a<n;a++)for(let b=0;b<m;b++)bx(pv,2.4/n-.06,1.2/m-.05,5,P.body,(a-(n-1)/2)*2.4/n,.4+b*1.2/m,2.2);bx(pv,1.2,.05,.8,P.acc,0,1.4,1.2);const q=mz(pv,0,.7,4.9);return{g,turret:tu,pivot:pv,mz:[q,q],maxE:1.1};};
