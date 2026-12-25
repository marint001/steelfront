'use strict';
// ================= arsenals =================
// Every faction fills the same unit roles. A faction entry only lists what differs from the base `DEF` / `SDEF`.
const wv=(base,o)=>Object.assign({},W[base],o);   // weapon variant
Object.assign(W,{
 // shared new weapons
 m2:{n:'M2 .50 cal',k:'bullet',dmg:24,dt:'cannon',spd:900,rof:.11,mag:100,rel:5,rng:1500,spread:.007,snd:'mg'},
 m134:{n:'M134 minigun',k:'bullet',dmg:14,dt:'small',spd:850,rof:.04,mag:300,rel:6,rng:1000,spread:.011,snd:'mg'},
 phx:{n:'20mm CIWS',k:'bullet',dmg:34,dt:'cannon',spd:1100,rof:.05,mag:120,rel:4,rng:2200,spread:.006,snd:'c30',airOnly:true},
 amraam:{n:'NASAMS AMRAAM',k:'missile',dmg:650,dt:'he',splash:9,spd:1000,rof:3,mag:6,rel:18,rng:20000,lock:'air',lockT:.6,turn:3.4,snd:'launch'},
 icpt:{n:'Interceptor',k:'missile',dmg:0,dt:'he',spd:1700,turn:7,rng:90000,snd:'launch'},
});
Object.assign(W.atacms,{strat:true,vls:true,ballistic:true});Object.assign(W.gmlrs,{vls:true,ballistic:true});Object.assign(W.toma,{strat:true});
Object.assign(W,{
 // China
 qbz:wv('m4',{n:'QBZ-191 rifle'}),hj12:wv('jav',{n:'HJ-12 AT missile',rng:3000}),
 zpt98:wv('m256',{n:'125mm ZPT-98 gun',dmg:720}),qjt:wv('coax',{n:'5.8mm coax MG'}),
 plz:wv('m284',{n:'155mm howitzer PLZ-05',rng:13000}),
 fn16:wv('stinger',{n:'FN-16 SAM',rng:4800}),g25:wv('xm914',{n:'25mm gatling',dmg:30,rof:.08,mag:120}),
 phl:wv('gmlrs',{n:'370mm guided rockets',dmg:900,splash:28,mag:4,spd:1100,rng:60000,rof:.9,rel:18}),fd480:wv('atacms',{n:'750mm ballistic missile',dmg:2500,rng:150000,rel:48}),
 qjz:wv('m2',{n:'QJZ-89 12.7mm'}),z20g:wv('m134',{n:'7.62mm door guns',rof:.07,mag:200}),
 z10g:wv('m230',{n:'23mm chain gun',dmg:32,rof:.09}),akd10:wv('hellfire',{n:'AKD-10 missiles'}),r90:wv('hydra',{n:'90mm rockets',dmg:230,mag:14}),
 pl10:wv('aim9',{n:'PL-10 dogfight missile'}),pl15:wv('aim9',{n:'PL-15 long-range missile',rng:40000,spd:1200,turn:2.4,mag:4,lockT:1.5,rel:22}),ls6:wv('jdam',{n:'LS-6 guided bomb',dmg:1600}),
 fab250c:wv('mk84',{n:'250 kg bombs',dmg:900,splash:22,mag:28,rof:.16}),ls500:wv('gbu57',{n:'LS-500J guided bomb',dmg:2600,splash:34,mag:4,rel:35}),
 hpj38:wv('mk45',{n:'130mm naval gun',dmg:480,splash:16}),cj10:wv('toma',{n:'CJ-10 cruise missile'}),hhq9:wv('sm2',{n:'HHQ-9B SAM'}),
 hq9:wv('pac3',{n:'HQ-9B missile',rng:45000}),ld2000:wv('phx',{n:'LD-2000 30mm CIWS',dmg:42,rof:.06}),hq16:wv('amraam',{n:'HQ-16 missile'}),
 // Russia
 ak12:wv('m4',{n:'AK-12 rifle',dmg:20}),kornet:wv('jav',{n:'Kornet AT missile',rng:4500,spd:280,loft:0,dmg:1000}),
 m2a46:wv('m256',{n:'125mm 2A46M gun'}),pkt:wv('coax',{n:'PKTM coax MG'}),refl:wv('hellfire',{n:'Refleks gun-launched missile',mag:2,rel:18,rng:5000,rof:4,dmg:820}),
 koal:wv('m284',{n:'152mm howitzer 2S35',rng:14000,rof:4.4}),
 p57:wv('stinger',{n:'57E6 SAM',rng:9000,spd:900,dmg:520,mag:6,rel:12}),g2a38:wv('xm914',{n:'Twin 30mm 2A38M',rof:.09,mag:100}),
 tornado:wv('gmlrs',{n:'300mm Tornado-S rockets',dmg:720,splash:26,mag:12,spd:1000,rof:.5,rel:24,rng:50000}),isk:wv('atacms',{n:'Iskander-M missile',dmg:2400,spd:1500,rng:150000,rel:46}),
 kord:wv('m2',{n:'Kord 12.7mm'}),mi8g:wv('m134',{n:'PKT door guns',rof:.07,mag:200}),
 g2a42:wv('m230',{n:'30mm 2A42 cannon',dmg:46,rof:.12}),vikhr:wv('hellfire',{n:'Vikhr missiles',rng:9000,spd:560,mag:12}),s8:wv('hydra',{n:'S-8 80mm rockets',dmg:200,mag:20}),
 gsh30:wv('gau22',{n:'30mm GSh-30-1',dmg:75,rof:.07,mag:120}),r74:wv('aim9',{n:'R-74 missile',turn:4.6,rng:14000}),kab500:wv('jdam',{n:'KAB-500S guided bomb',dmg:1500}),
 fab500:wv('mk84',{n:'FAB-500 bombs',dmg:1500,mag:18}),fab3000:wv('gbu57',{n:'FAB-3000 glide bomb',dmg:4800,splash:60,mag:2}),
 a192:wv('mk45',{n:'130mm A-192 gun',dmg:480,splash:16}),kalibr:wv('toma',{n:'Kalibr cruise missile'}),redut:wv('sm2',{n:'9M96 Redut SAM',rng:50000}),
 s400m:wv('pac3',{n:'48N6 missile',rng:55000}),palma:wv('phx',{n:'Palma 30mm CIWS',dmg:44,rof:.05}),tor:wv('amraam',{n:'Tor-M2 missile',rng:14000,mag:8}),
});
Object.assign(DEF,{
 hmv:{n:'Humvee',role:'Transport, 4 seats, .50 cal',cls:'armor',hp:420,spd:27,turn:1.3,r:3.2,cy:1.5,dom:'ground',w:['m2'],seats:4,wheels:1,camD:13,camH:4.5},
 uh60:{n:'UH-60 Black Hawk',role:'Transport helicopter, 10 seats',cls:'air',hp:800,spd:78,r:7,cy:0,dom:'heli',w:['m134'],seats:10,flares:12,camD:25,camH:7},
});
Object.assign(DEF.aa,{wheels:1});Object.assign(DEF.mlrs,{wheels:1});
ORDER.splice(0,ORDER.length,'inf','tank','spg','aa','mlrs','hmv','uh60','heli','jet','bomber','ship');
const KEYCH='1234567890-';
Object.assign(MIX,{inf:.27,tank:.18,aa:.07,spg:.06,mlrs:.05,hmv:.06,uh60:.04,heli:.08,jet:.11,bomber:.025,ship:.055});
Object.assign(NEED,{hmv:'depot',uh60:'air'});
// supply cost in Commander mode
// mobile ballistic missile launcher for the Missile hunt mode (Godot version); not in ORDER, so nobody can pick it
DEF.tel={n:'Typhon launcher',role:'Mobile ballistic missile launcher',cls:'armor',hp:900,spd:17,turn:.7,r:5.5,cy:2.2,dom:'ground',w:[],msl:'atacms',camD:24,camH:9,wheels:1};
const COST={tel:6,inf:1,tank:4,spg:4,aa:3,mlrs:5,hmv:2,uh60:4,heli:6,jet:8,bomber:14,ship:16};
// point defences: placed at every base, never counted as units or as objectives
Object.assign(SDEF,{
 ciws:{n:'C-RAM Centurion',s:'C-RAM',hp:900,r:5,w:['phx'],aux:true},
 pd:{n:'NASAMS',s:'NASAMS',hp:1400,r:6,w:['amraam'],aux:true},
 abm:{n:'THAAD',s:'THAAD',hp:2200,r:8,w:[],aux:true},
});
const FAC={
 us:{n:'United States',adj:'US',short:'US',pal:{body:0x4e5b3c,dark:0x343c29,air:0x7b838c,ship:0x8a9097},cruise:'Tomahawk',ciws:'Phalanx',u:{},s:{}},
 cn:{n:'China',adj:'Chinese',short:'China',pal:{body:0x5d6a52,dark:0x3a4236,air:0x858d95,ship:0x9aa2a8},cruise:'CJ-10',ciws:'Type 1130',
  u:{inf:{role:'QBZ-191 + HJ-12, can take flags',w:['qbz','hj12']},tank:{n:'Type 99A',w:['zpt98','qjt'],hp:1550,spd:18},spg:{n:'PLZ-05A',w:['plz','qjt']},aa:{n:'Type 625E',w:['fn16','g25']},
   mlrs:{n:'PHL-16',role:'370mm rockets and ballistic missile',w:['phl','fd480'],hp:700,spd:19},tel:{n:'DF-15 launcher',msl:'fd480'},hmv:{n:'Dongfeng Mengshi',role:'Transport, 4 seats, 12.7mm',w:['qjz']},uh60:{n:'Z-20',w:['z20g']},heli:{n:'Z-10ME',w:['z10g','akd10','r90'],hp:840},
   jet:{n:'J-20A',stealth:.5,air:30000,role:'Stealth air superiority fighter',w:['pl10','pl15','ls6'],spd:250,maxSpd:345,hp:740},bomber:{n:'H-6K',stealth:1.2,role:'Heavy bomber',w:['fab250c','ls500'],hp:2300,maxSpd:240},ship:{n:'Type 055 Destroyer',role:'130mm gun, CJ-10, HHQ-9',w:['hpj38','cj10','hhq9'],hp:5400}},
  s:{sam:{n:'HQ-9B Battery',w:['hq9']},ciws:{n:'LD-2000 CIWS',s:'CIWS',w:['ld2000']},pd:{n:'HQ-16',s:'HQ-16',w:['hq16']},abm:{n:'HQ-19',s:'HQ-19'}}},
 ru:{n:'Russia',adj:'Russian',short:'Russia',pal:{body:0x46523a,dark:0x2b3326,air:0x67717d,ship:0x7d868c},cruise:'Kalibr',ciws:'Palash',
  u:{inf:{role:'AK-12 + Kornet, can take flags',w:['ak12','kornet']},tank:{n:'T-90M',role:'Main battle tank with gun-launched missile',w:['m2a46','pkt','refl'],hp:1480,spd:16.5},spg:{n:'2S35 Koalitsiya-SV',role:'152mm self-propelled artillery',w:['koal','pkt']},
   aa:{n:'Pantsir-S1',role:'Missile and gun air defense',w:['p57','g2a38'],hp:650,spd:21},mlrs:{n:'Tornado-S / Iskander',role:'300mm rockets and ballistic missile',w:['tornado','isk'],spd:18},tel:{n:'Iskander launcher',msl:'isk'},hmv:{n:'GAZ Tigr',role:'Transport, 4 seats, 12.7mm',w:['kord'],hp:460},
   uh60:{n:'Mi-8AMTSh',w:['mi8g'],hp:880,spd:70},heli:{n:'Ka-52 Alligator',w:['g2a42','vikhr','s8'],hp:950,spd:84},jet:{n:'Su-57',stealth:.6,air:32000,role:'Stealth multirole fighter',w:['gsh30','r74','kab500'],turnR:1.42,spd:245,maxSpd:340},
   bomber:{n:'Tu-22M3',stealth:1.1,role:'Swing-wing bomber',w:['fab500','fab3000'],spd:230,maxSpd:320,turnR:.5,hp:2100},ship:{n:'Admiral Gorshkov',role:'130mm gun, Kalibr, Redut',w:['a192','kalibr','redut'],hp:4500,spd:17}},
  s:{sam:{n:'S-400 Battery',s:'S-400',w:['s400m']},ciws:{n:'Palma CIWS',s:'CIWS',w:['palma']},pd:{n:'Tor-M2',s:'TOR',w:['tor']},abm:{n:'S-500',s:'S-500'}}},
};
S.facB='us';S.facR='ru';S.role='fight';S.init=1;
TEAM[0].fac='us';TEAM[1].fac='ru';
for(const k in FAC){const F=FAC[k];F.def={};F.sdef={};for(const t in DEF)F.def[t]=Object.assign({},DEF[t],F.u[t]);for(const t in SDEF)F.sdef[t]=Object.assign({},SDEF[t],F.s[t]);}
const unitDef=(t,ty)=>FAC[TEAM[t].fac].def[ty];
const strDef=(t,ty)=>FAC[TEAM[t].fac].sdef[ty];
