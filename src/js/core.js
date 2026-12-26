'use strict';
// ================= helpers =================
const V3=THREE.Vector3;
const $=id=>document.getElementById(id);
const rand=(a,b)=>a+Math.random()*(b-a);
const clamp=(v,a,b)=>v<a?a:v>b?b:v;
const lerp=(a,b,t)=>a+(b-a)*t;
const smooth=(e0,e1,x)=>{const t=clamp((x-e0)/(e1-e0),0,1);return t*t*(3-2*t);};
const angDiff=(a,b)=>{let d=b-a;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;return d;};
const pick=a=>a[Math.floor(Math.random()*a.length)];
const PI=Math.PI;
function hash(x,z){const h=Math.sin(x*127.1+z*311.7)*43758.5453;return h-Math.floor(h);}
function vnoise(x,z){const xi=Math.floor(x),zi=Math.floor(z),xf=x-xi,zf=z-zi,u=xf*xf*(3-2*xf),v=zf*zf*(3-2*zf);
 const a=hash(xi,zi),b=hash(xi+1,zi),c=hash(xi,zi+1),d=hash(xi+1,zi+1);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v;}
function fbm(x,z){let s=0,a=1,f=1,t=0;for(let i=0;i<5;i++){s+=vnoise(x*f,z*f)*a;t+=a;a*=.5;f*=2.03;}return s/t;}
// small deterministic RNG for streamed decoration
function rng32(seed){let a=seed>>>0;return()=>{a=(a+0x6D2B79F5)>>>0;let t=a;t=Math.imul(t^t>>>15,t|1);t^=t+Math.imul(t^t>>>7,t|61);return((t^t>>>14)>>>0)/4294967296;};}
const fmtKm=m=>m<1000?Math.round(m)+' m':(m/1000).toFixed(m<10000?1:0)+' km';

// ================= settings & data =================
// side: which country's side of the border the player (Blue) defends. Red gets the other one.
const S={mode:'capture',allies:1,size:64,diff:1,side:'th'};
const DIFFS=[{spread:.035,react:.6,rof:1.8,dmgIn:.6},{spread:.02,react:1,rof:1.3,dmgIn:1},{spread:.011,react:1.5,rof:1.05,dmgIn:1.3}];
let DIFF=DIFFS[1];

// Ranges are real-world scale on this map (metres). Long-range missiles fly faster than the real ones so strikes land in minutes.
const W={
 m4:{n:'M4 Carbine',k:'bullet',dmg:18,dt:'small',spd:700,rof:.11,mag:30,rel:2.2,rng:500,spread:.007,snd:'rifle'},
 jav:{n:'Javelin AT missile',k:'missile',dmg:900,dt:'at',splash:6,spd:190,rof:1,mag:1,rel:12,rng:2500,lock:'ground',lockT:1.2,turn:2.6,loft:.35,snd:'launch'},
 m256:{n:'120mm main gun',k:'shell',dmg:700,dt:'at',splash:6,spd:1400,g:9.8,rof:3.5,mag:1,rel:0,rng:3000,spread:.0015,snd:'cannon'},
 coax:{n:'M240 coax MG',k:'bullet',dmg:14,dt:'small',spd:800,rof:.08,mag:100,rel:4,rng:900,spread:.009,snd:'mg'},
 m284:{n:'155mm howitzer',k:'shell',dmg:600,dt:'he',splash:22,spd:520,g:22,rof:5,mag:1,rel:0,rng:12000,spread:.004,snd:'arty',indirect:true},
 stinger:{n:'Stinger SAM',k:'missile',dmg:450,dt:'he',splash:5,spd:650,rof:1.2,mag:4,rel:8,rng:4500,lock:'air',lockT:.8,turn:3.2,snd:'launch'},
 xm914:{n:'30mm cannon',k:'bullet',dmg:45,dt:'cannon',splash:2,spd:1000,rof:.15,mag:60,rel:4,rng:2000,spread:.005,snd:'c30'},
 gmlrs:{n:'GMLRS rockets',k:'missile',guide:'point',dmg:650,dt:'he',splash:24,spd:800,rof:.6,mag:6,rel:20,rng:40000,turn:1.5,loft:.45,snd:'launch'},
 atacms:{n:'ATACMS ballistic missile',k:'missile',guide:'point',dmg:2200,dt:'he',splash:40,spd:1300,rof:1,mag:1,rel:50,rng:120000,turn:1.3,loft:.6,snd:'launch'},
 m230:{n:'30mm chain gun',k:'bullet',dmg:40,dt:'cannon',splash:2,spd:800,rof:.1,mag:100,rel:5,rng:1500,spread:.008,snd:'c30'},
 hellfire:{n:'Hellfire missiles',k:'missile',dmg:900,dt:'at',splash:7,spd:420,rof:.8,mag:8,rel:20,rng:8000,lock:'ground',lockT:.8,turn:2.6,snd:'launch'},
 hydra:{n:'Hydra 70 rockets',k:'rocket',dmg:180,dt:'he',splash:9,spd:700,g:2,rof:.12,mag:19,rel:10,rng:4000,spread:.012,snd:'rocket'},
 gau22:{n:'25mm GAU-22 cannon',k:'bullet',dmg:55,dt:'cannon',splash:2,spd:1100,rof:.05,mag:180,rel:8,rng:1800,spread:.005,snd:'c30'},
 aim9:{n:'AIM-9X Sidewinder',k:'missile',dmg:650,dt:'he',splash:8,spd:900,rof:1,mag:4,rel:15,rng:15000,lock:'air',lockT:.9,turn:4,snd:'launch'},
 jdam:{n:'GBU-31 JDAM',k:'bomb',guide:'point',dmg:1800,dt:'he',splash:32,rof:1.2,mag:2,rel:20,turn:.7,rng:3000,snd:'drop'},
 mk84:{n:'Mk 84 bombs',k:'bomb',dmg:1500,dt:'he',splash:30,rof:.25,mag:16,rel:25,rng:3000,snd:'drop'},
 gbu57:{n:'GBU-57 bunker buster',k:'bomb',guide:'point',dmg:6000,dt:'he',splash:45,rof:3,mag:2,rel:45,turn:.6,rng:3000,snd:'drop'},
 mk45:{n:'5-inch naval gun',k:'shell',dmg:420,dt:'he',splash:14,spd:800,g:9.8,rof:2,mag:20,rel:6,rng:15000,spread:.003,snd:'cannon'},
 toma:{n:'Tomahawk cruise missile',k:'missile',guide:'point',dmg:2500,dt:'he',splash:38,spd:600,rof:2,mag:4,rel:55,rng:300000,turn:1.1,loft:.12,loftMax:300,snd:'launch'},
 sm2:{n:'SM-2 interceptor',k:'missile',dmg:800,dt:'he',splash:12,spd:1200,rof:2,mag:6,rel:20,rng:60000,lock:'air',lockT:.6,turn:3,snd:'launch'},
 pac3:{n:'Patriot PAC-3',k:'missile',dmg:900,dt:'he',splash:10,spd:1300,rof:4,mag:4,rel:12,rng:40000,lock:'air',lockT:.5,turn:3.5,snd:'launch'},
 rod:{n:'Kinetic rod',k:'rod',dmg:6000,dt:'he',splash:60,snd:'boom'},
};
const DMUL={small:{soft:1,armor:.03,air:.25,ship:.01,struct:.01},cannon:{soft:1,armor:.25,air:1,ship:.1,struct:.12},at:{soft:.6,armor:1.2,air:1,ship:.5,struct:.5},he:{soft:1,armor:1,air:1,ship:1,struct:1}};
// weapons that do not need line of sight: they arc over hills or fly to a point
const isIndirect=w=>!!(w.indirect||(w.k==='missile'&&w.guide==='point')||w.k==='bomb'||w.k==='rod');

const DEF={
 inf:{n:'Rifleman',role:'M4 carbine + Javelin, can take flags',cls:'soft',hp:120,spd:6.5,r:1.4,cy:1.1,dom:'ground',w:['m4','jav'],camD:6,camH:2.3},
 tank:{n:'M1A2 Abrams',role:'Main battle tank',cls:'armor',hp:1600,spd:17,turn:.9,r:4.6,cy:1.8,dom:'ground',w:['m256','coax'],camD:17,camH:6},
 spg:{n:'M109A7 Paladin',role:'155mm self-propelled artillery',cls:'armor',hp:900,spd:12,turn:.7,r:4.6,cy:1.8,dom:'ground',w:['m284','coax'],camD:20,camH:8},
 aa:{n:'M-SHORAD Stryker',role:'Mobile air defense',cls:'armor',hp:700,spd:22,turn:1,r:4.2,cy:1.8,dom:'ground',w:['stinger','xm914'],camD:16,camH:6},
 mlrs:{n:'M142 HIMARS',role:'Guided rockets and ATACMS',cls:'armor',hp:650,spd:20,turn:.8,r:4.6,cy:1.8,dom:'ground',w:['gmlrs','atacms'],camD:20,camH:8},
 heli:{n:'AH-64E Apache',role:'Attack helicopter',cls:'air',hp:900,spd:80,r:7,cy:0,dom:'heli',w:['m230','hellfire','hydra'],flares:12,camD:24,camH:6},
 jet:{n:'F-35A Lightning II',stealth:.4,air:30000,role:'Stealth multirole fighter',cls:'air',hp:700,spd:240,minSpd:90,maxSpd:330,turnR:1.3,r:8,cy:0,dom:'jet',w:['gau22','aim9','jdam'],flares:16,camD:32,camH:7},
 bomber:{n:'B-2 Spirit',stealth:.35,role:'Stealth strategic bomber',cls:'air',hp:2400,spd:200,minSpd:110,maxSpd:260,turnR:.45,r:16,cy:0,dom:'jet',w:['mk84','gbu57'],flares:20,camD:70,camH:16},
 ship:{n:'Arleigh Burke DDG',role:'Destroyer: gun, Tomahawk, SM-2',cls:'ship',hp:5000,spd:16,turn:.12,r:28,cy:4,dom:'sea',w:['mk45','toma','sm2'],camD:110,camH:35},
};
const ORDER=['inf','tank','spg','aa','mlrs','heli','jet','bomber','ship'];
const MIX={inf:.28,tank:.2,aa:.08,spg:.07,mlrs:.06,heli:.1,jet:.12,bomber:.03,ship:.06};
const NEED={tank:'depot',spg:'depot',aa:'depot',mlrs:'depot',heli:'air',jet:'air',bomber:'air',ship:'port'};
const SDEF={hq:{n:'Command HQ',s:'HQ',hp:9000,r:20,w:[]},depot:{n:'Vehicle Depot',s:'DEPOT',hp:5000,r:20,w:[]},air:{n:'Airbase',s:'AIR',hp:6000,r:22,w:[]},radar:{n:'Radar Station',s:'RADAR',hp:2500,r:10,w:[]},sam:{n:'Patriot Battery',s:'SAM',hp:4200,r:12,w:['pac3']},port:{n:'Naval Port',s:'PORT',hp:4500,r:20,w:[]}};
const TEAM=[{name:'Blue',css:'#4c9bff',col:0x3d8bff,side:'th'},{name:'Red',css:'#ff5546',col:0xff4b3e,side:'kh'}];
const SIDE_NAME={th:'Thai side',kh:'Cambodian side'};
const TICKETS=2000,BLEED_EVERY=5;
// how far each kind of thing is drawn (m)
const VIS={ground:6000,heli:20000,jet:30000,sea:30000,struct:15000};
