'use strict';
// ================= markers & flags =================
function textSprite(txt,col,sz){const c=document.createElement('canvas');c.width=c.height=128;const g=c.getContext('2d');
 g.font='800 96px "Saira Semi Condensed",sans-serif';g.textAlign='center';g.textBaseline='middle';g.lineWidth=10;g.strokeStyle='rgba(0,0,0,.6)';g.strokeText(txt,64,68);g.fillStyle=col;g.fillText(txt,64,68);
 const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),sizeAttenuation:false,depthTest:false,transparent:true}));s.scale.setScalar(sz);s.renderOrder=10;return s;}
function labelSprite(txt){const c=document.createElement('canvas');c.width=512;c.height=96;const g=c.getContext('2d');
 g.font='700 58px "Saira Semi Condensed",sans-serif';g.textAlign='center';g.textBaseline='middle';g.lineWidth=9;g.strokeStyle='rgba(0,0,0,.65)';g.strokeText(txt,256,50);g.fillStyle='#fff';g.fillText(txt,256,50);
 const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),sizeAttenuation:false,depthTest:false,transparent:true,fog:false}));s.scale.set(.15,.028,1);s.renderOrder=10;return s;}
const MARKTEX=[0,1].map(t=>{const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d');g.fillStyle=TEAM[t].css;g.strokeStyle='rgba(0,0,0,.7)';g.lineWidth=5;g.beginPath();g.moveTo(32,56);g.lineTo(8,14);g.lineTo(56,14);g.closePath();g.stroke();g.fill();return new THREE.CanvasTexture(c);});

let POINTS=[];
function initPoints(){POINTS=FLAGS.map(F=>{const h=getH(F.x,F.z),pos=new V3(F.x,h,F.z);
 const ring=new THREE.Mesh(new THREE.RingGeometry(38,42,48).rotateX(-PI/2),new THREE.MeshBasicMaterial({color:0xdddddd,transparent:true,opacity:.6,depthWrite:false}));ring.position.set(F.x,h+.4,F.z);scene.add(ring);
 const pole=grp(scene,F.x,h,F.z);cy(pole,.2,.2,16,0xcccccc,0,8,0);const flag=bx(pole,4.4,2.6,.12,0xdddddd,2.3,14.6,0);
 const lab=labelSprite(F.n);lab.position.set(F.x,h+24,F.z);scene.add(lab);
 return{n:F.n,side:F.side,pos,ring,flag,lab,prog:0,owner:-1};});}
function nearestFlag(x,z,f){let b=null,bd=1e18;for(const P of POINTS){if(f&&!f(P))continue;const d=(P.pos.x-x)**2+(P.pos.z-z)**2;if(d<bd){bd=d;b=P;}}return b;}

// ================= game state =================
let ents=[],live=[],projs=[],strikes=[],wrecks=[];
let player=null,state='menu',paused=false,demo=true,shake=0,zoom=1;
let camYaw=0,camPitch=-.1;const camDir=new V3(0,0,1);
const aimPt=new V3();let aimEnt=null;
let lockCand=null,lockT=0,lockOK=false;
const K={};let mouse=[false,false,false];
const stats={kills:0,deaths:0,caps:0};
const TS=[{sites:[]},{sites:[]}];  // per team runtime
let spotted=[new Set(),new Set()],spotT=0,bleedT=0,hudT=0,miniT=0,deathT=0,outT=0,matchT=0;
let spawnSel=null;      // chosen deployment point {kind:'flag'|'site', n, x, z, P|site}
const ABIL={z:{n:'Orbital strike',cd:120},x:{n:'Satellite recon',cd:60},v:{n:'Tomahawk salvo',cd:90},q:{n:'Order allies',cd:5}};
let abCd={z:0,x:0,v:0,q:0};

function stAlive(t,type){for(const e of ents)if(e.kind==='struct'&&e.team===t&&e.type===type&&e.alive)return true;return false;}
function nearestSt(t,type,p){let b=null,bd=1e18;for(const e of ents){if(e.kind!=='struct'||e.team!==t||e.type!==type||!e.alive)continue;const d=(e.pos.x-p.x)**2+(e.pos.z-p.z)**2;if(d<bd){bd=d;b=e;}}return b;}
function centerInto(e,o){return o.set(e.pos.x,e.pos.y+(e.cy||0),e.pos.z);}
function center(e){return centerInto(e,new V3());}
function avail(t,ty){const n=NEED[ty];return !n||stAlive(t,n);}

function makeMarker(e){if(e.isPlayer)return;const s=new THREE.Sprite(new THREE.SpriteMaterial({map:MARKTEX[e.team],sizeAttenuation:false,depthTest:e.team!==0,transparent:true,fog:false}));s.scale.setScalar(.016);s.renderOrder=9;s.visible=false;scene.add(s);e.marker=s;}
function makeUnit(type,team,pos,yaw,isPlayer){
 const d=unitDef(team,type),m=buildUnit(type,team);m.g.traverse(o=>{if(o.isMesh)o.castShadow=true;});
 const u={kind:'unit',type,def:d,team,pos:pos.clone(),vel:new V3(),yaw,hp:d.hp,alive:true,r:d.r,cy:d.cy,cls:d.cls,mesh:m.g,parts:m,isPlayer:!!isPlayer,
  cool:d.w.map(()=>0),rel:d.w.map(()=>0),ammo:d.w.map(k=>W[k].mag),ai:{t:rand(0,.5),gt:0,tgt:null,lk:0,state:'hunt',st:0,stuck:0,last:pos.clone(),los:true},
  fwd:new V3(Math.sin(yaw),0,Math.cos(yaw)),speed:0,throttle:.6,flares:d.flares||0,flareCd:0,aimYaw:yaw,aimPitch:0,roll:0,pitch:0,vy:0,n:new V3(0,1,0),born:matchT};
 u.maxR=Math.max(800,...d.w.map(k=>aiRange(u,W[k])));
 if(d.dom==='jet'){u.speed=d.spd;u.vel.copy(u.fwd).multiplyScalar(u.speed);}
 scene.add(u.mesh);makeMarker(u);ents.push(u);syncMesh(u,0);return u;}
function makeStruct(type,t,x,z,yaw){const d=strDef(t,type),b=SBUILD[type](t),y=getH(x,z);b.g.position.set(x,y,z);b.g.rotation.y=yaw||0;scene.add(b.g);
 b.mz=b.mz||[];const e={kind:'struct',type,def:d,team:t,pos:new V3(x,y,z),vel:new V3(),hp:d.hp,alive:true,r:d.r,cy:d.r*.45,cls:'struct',mesh:b.g,parts:b,
  yaw:yaw||0,aimYaw:0,aimPitch:.7,cool:d.w.map(()=>0),rel:d.w.map(()=>0),ammo:d.w.map(k=>W[k].mag),ai:{t:0,tgt:null,lk:0,los:true},smokeT:0};
 e.maxR=Math.max(800,...d.w.map(k=>W[k].rng));
 if(type==='port'){const sx=Math.sin(e.yaw),sz=Math.cos(e.yaw);for(let r=250;r<4000;r+=100){const px=x+sx*r,pz=z+sz*r;if(getH(px,pz)<-9&&getH(px+40,pz)<-7&&getH(px-40,pz)<-7&&getH(px,pz+40)<-7&&getH(px,pz-40)<-7){e.shipPt={x:px,z:pz};break;}}
  if(!e.shipPt){const s=nearestSea(x,z);if(s)e.shipPt={x:s.x,z:s.z};}}
 makeMarker(e);ents.push(e);return e;}
function disposeMesh(m){scene.remove(m);m.traverse(o=>{if(o.isMesh&&o.geometry)o.geometry.dispose();});}

// where a team can deploy: flags it holds and its military sites that still stand
function spawnPoints(t){const L=[];for(const P of POINTS)if(P.owner===t)L.push({kind:'flag',n:P.n,x:P.pos.x,z:P.pos.z,P});
 for(const s of TS[t].sites)if(s.structs.some(e=>e.alive&&!e.def.aux))L.push({kind:'site',n:s.n,x:s.x,z:s.z,site:s});return L;}
function faceEnemy(t,x,z){const P=nearestFlag(x,z,f=>f.owner!==t);return P?Math.atan2(P.pos.x-x,P.pos.z-z):0;}
function spawnPos(ty,t,sp){const d=DEF[ty],ref=sp||{x:0,z:0};
 if(ty==='ship'){const port=nearestSt(t,'port',ref);if(!port||!port.shipPt)return null;
  for(let i=0;i<20;i++){const x=port.shipPt.x+rand(-300,300),z=port.shipPt.z+rand(-300,300);if(getH(x,z)<-8&&getH(x+50,z)<-6&&getH(x-50,z)<-6&&getH(x,z+50)<-6&&getH(x,z-50)<-6)return{p:new V3(x,0,z),yaw:port.yaw};}
  return{p:new V3(port.shipPt.x,0,port.shipPt.z),yaw:port.yaw};}
 if(d.dom==='jet'){const b=nearestSt(t,'air',ref);if(!b)return null;const yaw=faceEnemy(t,b.pos.x,b.pos.z);
  return{p:new V3(b.pos.x-Math.sin(yaw)*400+rand(-150,150),Math.max(b.pos.y,0)+450+rand(0,200),b.pos.z-Math.cos(yaw)*400+rand(-150,150)),yaw};}
 let cx=ref.x,cz=ref.z,r0=8,r1=26;
 if(sp&&sp.kind==='site'){const pref=ty==='inf'?['hq','depot','sam','air']:d.dom==='heli'?['air','depot','hq','sam']:['depot','hq','air','sam'];let e=null;
  for(const p of pref){e=sp.site.structs.find(q=>q.type===p&&q.alive);if(e)break;}e=e||sp.site.structs.find(q=>q.alive&&!q.def.aux)||sp.site.structs[0];
  if(e){cx=e.pos.x;cz=e.pos.z;r0=e.r+18;r1=e.r+55;}}
 let x=cx,z=cz;for(let i=0;i<30;i++){const a=rand(0,6.28),r=rand(r0,r1)+i*5;x=cx+Math.cos(a)*r;z=cz+Math.sin(a)*r;if(getH(x,z)>1&&inBounds(x,z))break;}
 const yaw=faceEnemy(t,x,z);
 if(d.dom==='heli')return{p:new V3(x,getH(x,z)+25,z),yaw};
 return{p:new V3(x,getH(x,z),z),yaw};}

// AI deployment: ground forces go mostly to the flags nearest the front line
function frontFlag(t){const own=POINTS.filter(p=>p.owner===t);if(!own.length)return null;const other=POINTS.filter(p=>p.owner!==t);if(!other.length)return pick(own);
 let tot=0;const w=own.map(p=>{let dm=1e18;for(const q of other)dm=Math.min(dm,(q.pos.x-p.pos.x)**2+(q.pos.z-p.pos.z)**2);const v=1/(1+dm/2.25e8);tot+=v;return v;});
 let r=Math.random()*tot;for(let i=0;i<own.length;i++){r-=w[i];if(r<=0)return own[i];}return own[own.length-1];}
function frontSite(t,ty){const need=NEED[ty];const L=TS[t].sites.filter(s=>s.structs.some(e=>e.alive&&!e.def.aux&&(!need||e.type===need||ty==='inf')));if(!L.length)return null;
 const other=POINTS.filter(p=>p.owner!==t);const sc=s=>{let dm=1e18;for(const q of other)dm=Math.min(dm,(q.pos.x-s.x)**2+(q.pos.z-s.z)**2);return dm;};
 L.sort((a,b)=>sc(a)-sc(b));return Math.random()<.7?L[0]:pick(L.slice(0,3));}
function aiSpawn(t){
 const cap=teamCap(t);let n=0;const counts={};for(const e of ents)if(e.kind==='unit'&&e.alive&&e.team===t&&!e.isPlayer){n++;counts[e.type]=(counts[e.type]||0)+1;}
 if(n>=cap)return;let best=null,bd=-1e9;
 const maxShip=Math.max(1,Math.round(cap*.05)),maxBomb=Math.max(1,Math.round(cap*.025));
 for(const ty of ORDER){if(!avail(t,ty))continue;if(ty==='ship'&&(counts.ship||0)>=maxShip)continue;if(ty==='bomber'&&(counts.bomber||0)>=maxBomb)continue;
  const def=MIX[ty]*cap-(counts[ty]||0)+rand(0,.4);if(def>bd){bd=def;best=ty;}}
 if(!best||!pay(t,best))return;const dom=DEF[best].dom;let sp=null;
 if(dom==='ground'||dom==='heli'){if(S.mode==='capture'&&dom==='ground'&&Math.random()<.65){const f=frontFlag(t);if(f)sp={kind:'flag',x:f.pos.x,z:f.pos.z,P:f};}
  if(!sp){const s=frontSite(t,best);if(s)sp={kind:'site',x:s.x,z:s.z,site:s};}}
 else{const f=frontFlag(t)||nearestFlag(0,0);if(f)sp={x:f.pos.x,z:f.pos.z};}
 const r=spawnPos(best,t,sp);if(r){const u=makeUnit(best,t,r.p,r.yaw,false);if(u.def.seats)loadSquad(u,squadSize(best));}}
function teamCap(t){if(demo||S.role==='command')return S.size;return t===1?S.size:(S.allies?Math.max(0,S.size-1):0);}
