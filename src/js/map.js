'use strict';
// ================= map data =================
// src/data/map.js (built by tools/build_map.py) defines window.SF_MAP. Heights are a 100 m grid,
// stored as zlib-compressed row deltas in quarter metres. +x = east, +z = south, origin = map centre.
let HX=0,HZ=0,HS=0,MW=0,MH=0,MC=100,MHQ=.25,LW=0,LH=0,LC=500,MAPM=null;
let HGT=null,CODE=null,DIST=null,URB=null;
let TOWNS=[];

async function inflateB64(b64){
 const res=await fetch('data:application/octet-stream;base64,'+b64);
 const ds=res.body.pipeThrough(new DecompressionStream('deflate'));
 return new Uint8Array(await new Response(ds).arrayBuffer());}
async function loadMap(){
 const D=window.SF_MAP;if(!D)throw new Error('Map data (src/data/map.js) is missing. Run: python tools/build_map.py');
 const m=MAPM=D.meta;HX=m.halfX;HZ=m.halfZ;MW=m.w;MH=m.h;MC=m.cell;HS=(MH-1)*MC-HZ;MHQ=m.hq;LW=m.lw;LH=m.lh;LC=m.lcell;
 const[hb,cb,db]=await Promise.all([inflateB64(D.h),inflateB64(D.code),inflateB64(D.dist)]);
 const d=new Int16Array(hb.buffer,0,MW*MH);HGT=new Int16Array(MW*MH);
 for(let z=0;z<MH;z++){let acc=0;const o=z*MW;for(let x=0;x<MW;x++){acc+=d[o+x];HGT[o+x]=acc;}}
 CODE=cb;DIST=db;
 TOWNS=D.towns.map(t=>({n:t[0],x:t[1],z:t[2],pop:t[3],cc:t[4],r:260+Math.sqrt(t[3])*3.2}));
 // urban weight grid (LC cells) used for terrain colour and houses
 URB=new Float32Array(LW*LH);
 for(const t of TOWNS){const r=t.r*1.4,gx0=Math.floor((t.x-r+HX)/LC),gx1=Math.floor((t.x+r+HX)/LC),gz0=Math.floor((t.z-r+HZ)/LC),gz1=Math.floor((t.z+r+HZ)/LC);
  for(let gz=Math.max(0,gz0);gz<=Math.min(LH-1,gz1);gz++)for(let gx=Math.max(0,gx0);gx<=Math.min(LW-1,gx1);gx++){
   const cx=-HX+(gx+.5)*LC,cz=-HZ+(gz+.5)*LC,dd=Math.hypot(cx-t.x,cz-t.z);const w=1-smooth(t.r*.35,r,dd);const i=gz*LW+gx;if(w>URB[i])URB[i]=w;}}
}
function geo(lat,lon){return{x:(lon-MAPM.lon0)*MAPM.mx,z:(MAPM.lat0-lat)*MAPM.mz};}
function toLatLon(x,z){return{lat:MAPM.lat0-z/MAPM.mz,lon:MAPM.lon0+x/MAPM.mx};}

// bilinear height straight from the elevation grid (no detail, no zones). Cheap: used for LOS and maps.
function hRaw(x,z){let fx=(x+HX)/MC,fz=(z+HZ)/MC;fx=fx<0?0:fx>MW-1.001?MW-1.001:fx;fz=fz<0?0:fz>MH-1.001?MH-1.001:fz;
 const ix=fx|0,iz=fz|0,tx=fx-ix,tz=fz-iz,i=iz*MW+ix,a=HGT[i],b=HGT[i+1],c=HGT[i+MW],d=HGT[i+MW+1];
 return(a+(b-a)*tx+(c-a)*tz+(a-b-c+d)*tx*tz)*MHQ;}
// small-scale relief on land so the 100 m data does not look like a smooth sheet up close
function detailH(x,z,h){if(h<1.2)return 0;const w=smooth(1.2,7,h);
 const n=vnoise(x*.0061+31.7,z*.0061-12.3)*.62+vnoise(x*.0137-7.1,z*.0137+3.3)*.38;return(n-.5)*w*(3.4+Math.min(h*.006,5));}
// THE height function: everything that touches the ground uses this
function getH(x,z){const h=hRaw(x,z);return zoneBlend(x,z,h+detailH(x,z,h));}
function normalAt(x,z,o){const e=3;return o.set(getH(x-e,z)-getH(x+e,z),2*e,getH(x,z-e)-getH(x,z+e)).normalize();}

function cellCode(x,z){const gx=Math.floor((x+HX)/LC),gz=Math.floor((z+HZ)/LC);if(gx<0||gz<0||gx>=LW||gz>=LH)return 0;return CODE[gz*LW+gx];}
function inBounds(x,z){return(cellCode(x,z)&16)!==0;}
function countryAt(x,z){return cellCode(x,z)&7;}         // 1 Thailand, 2 Cambodia, 3 Laos, 4 Vietnam
function sideAt(x,z){const c=countryAt(x,z);return c===1?'th':c===2?'kh':null;}
function borderKm(x,z){const gx=Math.floor((x+HX)/LC),gz=Math.floor((z+HZ)/LC);if(gx<0||gz<0||gx>=LW||gz>=LH)return 255;return DIST[gz*LW+gx];}
function urbanAt(x,z){const gx=Math.floor((x+HX)/LC),gz=Math.floor((z+HZ)/LC);if(gx<0||gz<0||gx>=LW||gz>=LH)return 0;return URB[gz*LW+gx];}

// ---- flattened zones (bases, flags, ports), bucketed for speed ----
const ZONES=[];let ZB=new Map();const ZBS=2000;
const zkey=(bx,bz)=>(bx+2000)*8192+(bz+2000);
function addZone(Z){ZONES.push(Z);const r=Math.max(Z.hw,Z.hd)+Z.f;
 for(let bx=Math.floor((Z.x-r)/ZBS);bx<=Math.floor((Z.x+r)/ZBS);bx++)for(let bz=Math.floor((Z.z-r)/ZBS);bz<=Math.floor((Z.z+r)/ZBS);bz++){const k=zkey(bx,bz);let a=ZB.get(k);if(!a)ZB.set(k,a=[]);a.push(Z);}}
function zoneBlend(x,z,h){const a=ZB.get(zkey(Math.floor(x/ZBS),Math.floor(z/ZBS)));if(!a)return h;
 for(const Z of a){const dx=Math.max(Math.abs(x-Z.x)-Z.hw,0),dz=Math.max(Math.abs(z-Z.z)-Z.hd,0),d=Math.hypot(dx,dz);if(d<Z.f)h=lerp(h,Z.h,1-smooth(0,Z.f,d));}return h;}
function inZone(x,z,m){const a=ZB.get(zkey(Math.floor(x/ZBS),Math.floor(z/ZBS)));if(!a)return null;
 for(const Z of a){if(Math.abs(x-Z.x)<Z.hw+m&&Math.abs(z-Z.z)<Z.hd+m)return Z;}return null;}

// ---- land cover (shared by terrain colour and trees) ----
function forestAt(x,z,h,sl){if(h<2.5)return 0;
 const n=vnoise(x*.00042+5.1,z*.00042-2.7)*.6+vnoise(x*.0021-3.3,z*.0021+8.8)*.4;
 const thr=.63-smooth(35,320,h)*.42-Math.min(sl*1.2,.25)+urbanAt(x,z)*.5;
 return clamp((n-thr)*6,0,1);}
const _cA=new THREE.Color(),_cB=new THREE.Color();
const FIELD=[[.31,.39,.19],[.38,.41,.22],[.42,.37,.25],[.29,.37,.27],[.34,.42,.2],[.44,.41,.27]];
function colorAt(x,z,h,sl,step,out){
 if(h<-.4){const d=clamp(-h/30,0,1);return out.setRGB(.52-d*.2,.5-d*.18,.38-d*.1);}
 if(h<2.2&&sl<.25)return out.setRGB(.62,.57,.43);
 const n=vnoise(x*.03,z*.03),f=forestAt(x,z,h,sl);
 if(step<48){const fi=Math.floor(hash(Math.floor(x/150+vnoise(x*.004,z*.004)*.8),Math.floor(z/115))*FIELD.length);const c=FIELD[fi];_cA.setRGB(c[0]+n*.05,c[1]+n*.05,c[2]+n*.03);}
 else _cA.setRGB(.385,.42,.245);
 _cB.setRGB(.16+n*.05,.29+n*.06,.12+n*.03);
 out.copy(_cA).lerp(_cB,f);
 if(h>650)out.lerp(_cA.setRGB(.24,.3,.2),smooth(650,1300,h)*.6);
 const u=urbanAt(x,z);if(u>0)out.lerp(_cA.setRGB(.55+n*.05,.5+n*.05,.44),u*.55);
 if(sl>.55)out.lerp(_cA.setRGB(.47,.43,.36),smooth(.55,1.1,sl));
 const Z=inZone(x,z,0);
 if(Z){if(Z.base)out.setRGB(.42+n*.05,.42+n*.05,.38);else if(Z.pt)out.setRGB(.52,.44,.31);}
 return out;}

// ================= real-world layout =================
// The flags of Phanom Rung, Ta Muen Thom and Preah Vihear stand 160 to 430 m beside the temples (temples.js).
// Flags along the border. side = who holds it at the start ('n' = neutral border temple / crossing).
const FLAGS_DEF=[
 ['Hat Lek',11.6557,102.9070,'th'],['Koh Kong',11.6153,102.9838,'kh'],['Trat',12.2436,102.5151,'th'],['Bo Rai',12.5728,102.5371,'th'],
 ['Pailin',12.8490,102.6093,'kh'],['Pong Nam Ron',12.9046,102.2640,'th'],['Kamrieng',13.0881,102.4907,'kh'],['Khlong Hat',13.4513,102.2992,'th'],['Phnum Proek',13.2235,102.3955,'kh'],['Sampov Lun',13.4319,102.3757,'kh'],
 ['Aranyaprathet',13.6928,102.5013,'th'],['Poipet',13.6577,102.5634,'kh'],['Sisophon',13.5859,102.9737,'kh'],['Ta Phraya',14.0053,102.8051,'th'],
 ['Thma Puok',13.9399,103.0531,'kh'],['Phanom Rung',14.5338,102.9416,'th'],['Banteay Ampil',14.2366,103.1295,'kh'],['Ta Muen Thom',14.3506,103.2669,'n'],['Samraong',14.1817,103.5176,'kh'],
 ['Kap Choeng',14.4749,103.5944,'th'],['Sangkha',14.6362,103.8528,'th'],['Chong Sa-ngam',14.3423,104.0648,'n'],['Anlong Veng',14.2322,104.0811,'kh'],
 ['Phu Sing',14.5474,104.1317,'th'],['Trapeang Prasat',14.1869,104.3553,'kh'],['Preah Vihear',14.3951,104.6786,'n'],['Kantharalak',14.6406,104.6499,'th'],
 ['Choam Ksant',14.2154,104.9412,'kh'],['Nam Khun',14.5839,104.9248,'th'],
];
// Military sites on each side. Structures are laid out around the site point.
const SITES_DEF={
 th:[{n:'Sa Kaeo',lat:13.79,lon:102.03,st:['hq','depot','sam']},{n:'Surin',lat:14.85,lon:103.45,st:['depot','radar','sam']},
     {n:'Ubon',lat:15.2513,lon:104.8702,st:['air','radar','sam']},{n:'Chanthaburi',lat:12.60,lon:102.1167,st:['air','depot','sam']},
     {n:'Laem Ngop',lat:12.1703,lon:102.3928,st:['port','sam']}],
 kh:[{n:'Battambang',lat:13.0957,lon:103.2246,st:['hq','air','sam']},{n:'Sisophon',lat:13.56,lon:103.02,st:['depot','radar','sam']},
     {n:'Samraong',lat:14.15,lon:103.56,st:['depot','sam']},{n:'Tbeng Meanchey',lat:13.79,lon:104.95,st:['air','radar','sam','depot']},
     {n:'Koh Kong',lat:11.58,lon:103.00,st:['port','sam']}],
};
const SOFF={ciws:[150,130],pd:[-190,150],abm:[130,-260],ciws2:[-40,-240],hq:[0,0],depot:[300,-60],air:[-260,-420],radar:[-120,360],sam:[330,280]};
let FLAGS=[],SITES={th:[],kh:[]},SEA_PTS=[];

function findShore(x0,z0){let best=null,bd=1e18;
 for(let r=0;r<=20000;r+=150)for(let a=0;a<(r?Math.ceil(r/60):1);a++){const ang=a/(r?Math.ceil(r/60):1)*PI*2,x=x0+Math.cos(ang)*r,z=z0+Math.sin(ang)*r;
  if(hRaw(x,z)<.8||hRaw(x,z)>25)continue;
  for(let k=0;k<16;k++){const b=k/16*PI*2,sx=Math.sin(b),sz=Math.cos(b);if(hRaw(x+sx*150,z+sz*150)<-1.2&&hRaw(x+sx*600,z+sz*600)<-2.5&&hRaw(x+sx*1600,z+sz*1600)<-7&&hRaw(x+sx*2600,z+sz*2600)<-9){const d=r;if(d<bd){bd=d;best={x,z,yaw:b};}break;}}
  if(best&&r>bd+600)return best;}
 return best;}
function buildLayout(){
 FLAGS=FLAGS_DEF.map(([n,lat,lon,side])=>{const p=geo(lat,lon);return{n,x:p.x,z:p.z,side};});
 for(const F of FLAGS){F.h=Math.max(1.8,hRaw(F.x,F.z)+detailH(F.x,F.z,hRaw(F.x,F.z)));addZone({x:F.x,z:F.z,hw:28,hd:28,f:45,h:F.h,pt:1});}
 for(const side of['th','kh']){SITES[side]=SITES_DEF[side].map(sd=>{const c=geo(sd.lat,sd.lon),items=[];
  const air=sd.st.includes('air')||sd.st.includes('hq');let port=null;
  for(const slot of[...sd.st,'ciws','pd',...(air?['abm','ciws2']:[])]){const ty=slot==='ciws2'?'ciws':slot;
   if(ty==='port'){const s=findShore(c.x,c.z);if(!s){console.warn('no shore for port',sd.n);continue;}
    const h=Math.max(2.2,hRaw(s.x,s.z));addZone({x:s.x,z:s.z,hw:30,hd:30,f:40,h,base:1});items.push({ty,x:s.x,z:s.z,yaw:s.yaw});port=s;continue;}
   const o=SOFF[slot],q=port&&SDEF[ty].aux?ty==='pd'?[120,-150]:[-75,-80]:null;   // port defences sit inland of the quay
   const x=q?port.x+Math.sin(port.yaw)*q[1]+Math.cos(port.yaw)*q[0]:c.x+o[0],z=q?port.z+Math.cos(port.yaw)*q[1]-Math.sin(port.yaw)*q[0]:c.z+o[1];const h=Math.max(2.5,hRaw(x,z));
   if(ty==='air'){addZone({x:x+60,z:z-30,hw:190,hd:75,f:90,h,base:1});}
   else{const m=SDEF[ty].aux?8:28;addZone({x,z,hw:SDEF[ty].r+m,hd:SDEF[ty].r+m,f:SDEF[ty].aux?30:70,h,base:1});}
   items.push({ty,x,z,yaw:0});}
  return{n:sd.n,side,x:c.x,z:c.z,items};});}
 // deep-water points for ships
 SEA_PTS=[];for(let z=-HZ;z<HS;z+=1500)for(let x=-HX;x<HX;x+=1500){if(hRaw(x,z)<-10&&inBounds(x,z)&&hRaw(x+300,z)<-8&&hRaw(x-300,z)<-8&&hRaw(x,z+300)<-8&&hRaw(x,z-300)<-8)SEA_PTS.push({x,z,side:sideAt(x,z)});}
}
function nearestSea(x,z,maxD){let b=null,bd=(maxD||1e9)**2;for(const p of SEA_PTS){const d=(p.x-x)**2+(p.z-z)**2;if(d<bd){bd=d;b=p;}}return b;}
// line of sight over the terrain (raw heights: cheap, slightly generous)
function losClear(ax,ay,az,bx,by,bz){const dx=bx-ax,dz=bz-az,d=Math.hypot(dx,dz);if(d<60)return true;const n=Math.min(80,Math.ceil(d/45));
 for(let i=1;i<n;i++){const t=i/n;if(hRaw(ax+dx*t,az+dz*t)+1.5>ay+(by-ay)*t)return false;}return true;}
