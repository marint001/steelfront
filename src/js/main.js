'use strict';
// ================= camera =================
let cineA=0;
function cineSpot(){if(state==='spawn'&&spawnSel)return{x:spawnSel.x,z:spawnSel.z,r:420,h:190};
 const P=POINTS.find(p=>p.n==='Preah Vihear')||POINTS[0];return{x:P.pos.x,z:P.pos.z,r:1500,h:420};}
function updCamera(dt){
 if(shotCam&&updShotCam(dt)){sky.position.copy(camera.position);sun.target.position.copy(shotCam.p.pos);sun.position.copy(shotCam.p.pos).add(SUNOFF);return;}
 if(state==='cmd')cmdCamera(dt);
 else if(player&&player.alive&&(state==='play'||paused)){const R=player.in||player,d=R.def;camDir.set(Math.sin(camYaw)*Math.cos(camPitch),Math.sin(camPitch),Math.cos(camYaw)*Math.cos(camPitch));
  _c.copy(R.pos);_c.y+=d.camH+(R.cy||0)*.5;if(R.type==='inf'){_c.x+=-Math.cos(camYaw)*.9;_c.z+=Math.sin(camYaw)*.9;}
  const cp=_c.clone().addScaledVector(camDir,-d.camD*zoom);const g=Math.max(getH(cp.x,cp.z),0)+1.5;if(cp.y<g)cp.y=g;camera.position.copy(cp);}
 else if((state==='dead'||state==='end')&&player){cineA+=dt*.3;const x=player.pos.x+Math.sin(cineA)*60,z=player.pos.z+Math.cos(cineA)*60;camera.position.set(x,Math.max(player.pos.y,getH(player.pos.x,player.pos.z),getH(x,z),0)+40,z);
  camDir.copy(player.pos).sub(camera.position).normalize();}
 else{cineA+=dt*.04;const c=cineSpot(),x=c.x+Math.sin(cineA)*c.r,z=c.z+Math.cos(cineA)*c.r,g=Math.max(getH(c.x,c.z),0),y=Math.max(g+c.h,getH(x,z)+80);
  camera.position.set(x,y,z);camDir.set(c.x-x,g-y,c.z-z).normalize();}
 if(shake>0){camera.position.x+=rand(-1,1)*shake;camera.position.y+=rand(-1,1)*shake;shake=Math.max(0,shake-dt*3);}
 _a.copy(camera.position).add(camDir);camera.lookAt(_a);sky.position.copy(camera.position);
 const f=state==='cmd'?_c.set(rts.x,rts.y,rts.z):player&&player.alive?player.pos:camera.position;sun.target.position.copy(f);sun.position.copy(f).add(SUNOFF);}
// everything that streams with the camera
function updWorldView(){const c=camera.position;TER.budget=shotCam?10:5;updView(c.y,hRaw(c.x,c.z));updTerrain(c.x,c.y,c.z);updDeco(c.x,c.y,c.z);updRoads(c.x,c.y,c.z);updVisibility();}

// ================= main loop =================
let last=performance.now();
function loop(now){requestAnimationFrame(loop);let dt=Math.min(.05,(now-last)/1000);last=now;sndCount=0;
 if(paused)dt=0;
 if(dt>0&&state!=='end'){const n=S.role==='command'&&state==='cmd'?rts.speed:1;for(let i=0;i<n&&state!=='end';i++)step(dt);}
 else if(state==='end'){SMOKE.update(dt||.016);FIRE.update(dt||.016);}
 updCamera(dt);updWorldView();
 if(player&&player.alive&&state==='play'&&!shotCam)computeAim();
 renderer.render(scene,camera);
 rwr(dt);if(state!=='menu'){updMarkers();hudT-=dt||.016;if(hudT<=0){hudT=.1;updHud();}miniT-=dt||.016;if(miniT<=0){miniT=bigMap?.4:.12;drawMini();}}}
function step(dt){matchT+=dt;live=ents.filter(e=>e.alive&&!e.in);updCargo();
 for(const t of[0,1]){TS[t].spawnT-=dt;if(TS[t].spawnT<=0){TS[t].spawnT=Math.min(2.5,40/S.size);if(t||S.role!=='command'||demo||rts.reinf)aiSpawn(t);}TS[t].sup=Math.min(150,TS[t].sup+dt*S.size/64*(.5+.04*POINTS.filter(p=>p.owner===t).length)*(t?[.8,1,1.25][S.diff]:1));if(TS[t].recon>0)TS[t].recon-=dt;if(TS[t].order&&TS[t].order.t>0)TS[t].order.t-=dt;
  if(t===1||demo||(state==='cmd'&&rts.auto===2))aiCommander(t,dt);TS[t].stT=(TS[t].stT||0)-dt;if(TS[t].stT<=0){TS[t].stT=rand(14,20);updStrategy(t);}}
 spotT-=dt;if(spotT<=0){spotT=.5;updSpotting();updRepair(.5);}
 for(const k in abCd)abCd[k]=Math.max(0,abCd[k]-dt);
 missileWarn=Math.max(0,missileWarn-dt);hitT-=dt;dmgT=Math.max(0,dmgT-dt*.8);
 for(const u of live){if(!u.alive)continue;weaponTick(u,dt);if(u.flareCd>0)u.flareCd-=dt;
  if(u.isPlayer){if(state==='play')playerUpdate(dt);continue;}
  const a=u.ai;a.t-=dt;if(a.t<=0){a.t=rand(.4,.8)/DIFF.react;aiPickTarget(u);if(u.kind==='unit')unitThink(u);}
  if(u.kind==='struct'){if(u.parts.turret&&a.tgt&&!(u.dfn&&u.dfn.gt)){aimAt(u,a.tgt.pos);u.parts.turret.rotation.y=Math.atan2(a.tgt.pos.x-u.pos.x,a.tgt.pos.z-u.pos.z);}if(u.def.w.length)aiShoot(u,dt);if(u.parts.dish)u.parts.dish.rotation.y+=dt*1.2;continue;}
  a.gt-=dt;if(a.gt<=0){const keep=a.goal&&!a.ord&&!a.rtb&&u.def.dom==='ground'&&a.goalP&&a.goalP.owner!==u.team&&u.pos.distanceToSquared(a.goal)>250000;if(!keep&&!(a.ord&&a.goal&&!a.ord.tgt))aiPickGoal(u);else if(a.ord&&a.ord.tgt)a.goal.copy(a.ord.tgt.pos);a.gt=rand(25,45);}
  const dom=u.def.dom;if(dom==='ground')aiGround(u,dt);else if(dom==='heli')aiHeli(u,dt);else if(dom==='jet')aiJet(u,dt);else aiShip(u,dt);
  if(!u.alive)continue;syncMesh(u,dt);if(dom!=='jet')aiShoot(u,dt);}
 // keep ground units from overlapping
 const G=live.filter(e=>e.kind==='unit'&&e.def.dom==='ground');
 for(let i=0;i<G.length;i++){const a=G[i];for(let j=i+1;j<G.length;j++){const b=G[j],dx=b.pos.x-a.pos.x;if(dx>12||dx<-12)continue;
  const dz=b.pos.z-a.pos.z,d2=dx*dx+dz*dz,r=a.r+b.r;if(d2<r*r&&d2>1e-4){const d=Math.sqrt(d2),p=(r-d)/2/d;a.pos.x-=dx*p;a.pos.z-=dz*p;b.pos.x+=dx*p;b.pos.z+=dz*p;}}}
 updDefence(dt);updProjs(dt);updStrikes(dt);SMOKE.update(dt);FIRE.update(dt);
 for(const f of flashes){if(f.t>0){f.t-=dt;f.l.intensity=Math.max(0,f.i0*f.t/.25);}}
 const near=p=>camera.position.distanceToSquared(p)<6.4e7;
 for(let i=wrecks.length-1;i>=0;i--){const w=wrecks[i];w.t-=dt;if(Math.random()<dt*6&&near(w.e.pos))SMOKE.emit(w.e.pos.x,w.e.pos.y+3,w.e.pos.z,rand(-.5,.5),rand(2,4),rand(-.5,.5),4,2,8,.16,.15,.14,.5,.3,.5);
  if(w.e.cls==='ship')w.e.mesh.position.y-=dt*.6;if(w.t<=0){disposeMesh(w.e.mesh);w.e.gone=true;wrecks.splice(i,1);}}
 for(const e of ents)if(e.kind==='struct'&&!e.alive&&Math.random()<dt*8&&near(e.pos))SMOKE.emit(e.pos.x+rand(-8,8),e.pos.y+6,e.pos.z+rand(-8,8),rand(-.5,.5),rand(3,6),rand(-.5,.5),6,4,14,.14,.13,.12,.5,.2,.6);
 if(ents.length>200)ents=ents.filter(e=>e.kind==='struct'||e.alive||!e.gone);
 // player / win logic
 if(state==='dead'){deathT-=dt;if(deathT<=0){if(S.role==='command')enterCmd(false);else openSpawn();}}
 updCapture(dt);
 if(!demo&&state!=='end'){if(S.mode==='destroy')for(const t of[0,1])if(!ents.some(e=>e.kind==='struct'&&!e.def.aux&&e.team===t&&e.alive)){endMatch(t===1);break;}
  if(state==='spawn'&&Math.random()<dt)renderSpawn();}}

// ================= input =================
let noLock=false;
function lockPtr(){if(noLock)return;try{const p=renderer.domElement.requestPointerLock();if(p&&p.catch)p.catch(()=>{noLock=true;});}catch(e){noLock=true;}}
document.addEventListener('pointerlockerror',()=>{noLock=true;});
document.addEventListener('pointerlockchange',()=>{if(!document.pointerLockElement&&state==='play'&&!noLock){paused=true;$('pause').classList.remove('hide');}});
renderer.domElement.addEventListener('mousedown',e=>{initAudio();if(state==='play'&&!document.pointerLockElement&&!noLock){lockPtr();return;}mouse[e.button]=true;});
addEventListener('mouseup',e=>{mouse[e.button]=false;});
addEventListener('contextmenu',e=>e.preventDefault());
addEventListener('mousemove',e=>{if(shotCam&&!paused){shotMouse(e.movementX,e.movementY);return;}if(state!=='play'||paused)return;if(!document.pointerLockElement&&!noLock)return;const s=.0022*(zoom<1?.6:1);camYaw-=e.movementX*s;camPitch=clamp(camPitch-e.movementY*s,-1.45,1.2);});
addEventListener('wheel',e=>{if(shotCam){shotCam.d=clamp(shotCam.d*(e.deltaY>0?1.15:.87),6,120);return;}if(state==='play')zoom=clamp(zoom*(e.deltaY>0?1.12:.89),.45,2.5);},{passive:true});
addEventListener('keydown',e=>{K[e.code]=true;if(['Space','Tab'].includes(e.code))e.preventDefault();
 if(state==='spawn'){const n=KEYCH.indexOf(e.key);if(n>=0&&n<ORDER.length)deploy(ORDER[n]);return;}
 if(paused){if(e.code==='Escape'&&state==='cmd'&&!e.repeat){paused=false;$('pause').classList.add('hide');}return;}
 if(state==='play'||state==='cmd'){if(e.code==='KeyT'){toggleShotCam();return;}if(e.code==='Tab'){if(shotCam)cycleShot();return;}if(e.code==='Escape'&&shotCam&&state==='cmd'){endShotCam();return;}}
 if(state==='cmd'){if(!e.repeat)cmdKey(e);return;}
 if(state!=='play')return;
 if(e.code==='KeyG'&&!e.repeat)playerBoard();
 if(e.code==='KeyY'){autoShot=!autoShot;showMsg(autoShot?'Camera follows every shot: on':'Camera follows every shot: off','#eef2ea');}
 if(e.code==='KeyH')$('help').classList.toggle('hide');
 if(e.code==='KeyM')setBigMap(!bigMap);
 if(e.code==='BracketLeft')miniSpan=clamp(miniSpan*1.5,2500,200000);
 if(e.code==='BracketRight')miniSpan=clamp(miniSpan/1.5,2500,200000);
 if(e.code==='KeyJ'){redeploy();return;}
 if(e.code==='KeyR'&&player){for(let i=0;i<player.def.w.length;i++){const w=W[player.def.w[i]];if(w.rel>0&&player.ammo[i]<w.mag&&player.rel[i]<=0)player.rel[i]=w.rel;}}
 if(e.code==='KeyN')muted=!muted;
 if(shotCam)return;const ab={KeyZ:'z',KeyX:'x',KeyV:'v',KeyQ:'q'}[e.code];if(ab)useAbility(ab);});
addEventListener('keyup',e=>{K[e.code]=false;});
addEventListener('blur',()=>{for(const k in K)K[k]=false;mouse=[false,false,false];});
addEventListener('resize',()=>{renderer.setSize(innerWidth,innerHeight);camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();setPS();});
function setPS(){const v=innerHeight*renderer.getPixelRatio()/(2*Math.tan(camera.fov*PI/360));SMOKE.mat.uniforms.sc.value=FIRE.mat.uniforms.sc.value=v;}setPS();
function bindSeg(id,key,num){const el=$(id);const r=()=>el.querySelectorAll('button').forEach(b=>b.classList.toggle('on',String(S[key])===b.dataset.v));
 el.addEventListener('click',e=>{const b=e.target.closest('button');if(!b)return;S[key]=num?+b.dataset.v:b.dataset.v;r();try{localStorage.setItem('sf.settings2',JSON.stringify(S));}catch(e){}});r();return r;}
$('start').onclick=()=>{initAudio();startGame();};
$('units').addEventListener('click',e=>{const b=e.target.closest('.uc');if(b&&!b.disabled)deploy(b.dataset.t);});
const unpause=()=>{paused=false;$('pause').classList.add('hide');if(state==='play')lockPtr();};
$('resume').onclick=e=>{e.stopPropagation();unpause();};
$('pause').addEventListener('click',e=>{if(e.target===$('pause'))unpause();});
$('quit').onclick=()=>toMenu();$('menu2').onclick=()=>toMenu();$('again').onclick=()=>startGame();

// ================= boot =================
async function boot(){
 try{Object.assign(S,JSON.parse(localStorage.getItem('sf.settings2')||'{}'));}catch(e){}
 for(const[id,key,num]of[['o-role','role'],['o-facb','facB'],['o-facr','facR'],['o-mode','mode'],['o-side','side'],['o-allies','allies',1],['o-size','size',1],['o-diff','diff',1]])bindSeg(id,key,num);
 await loadMap();loadRoads();initRoads();try{await document.fonts.load('700 58px "Saira Semi Condensed"');}catch(e){}
 buildLayout();initTerrain();initDeco();initPoints();buildMapImage();
 newMatch(true);updCamera(0);const c=camera.position;warmTerrain(c.x,c.y,c.z,60);
 $('loading').classList.add('hide');last=performance.now();requestAnimationFrame(loop);window.__game.ready=true;}
window.__game={get paused(){return paused;},ready:false,error:null,fire,deploy,startGame,step,geo,getH,inBounds,S,TER,DECO,
 get camYaw(){return camYaw;},set camYaw(v){camYaw=v;},set camPitch(v){camPitch=v;},get state(){return state;},get ents(){return ents;},get live(){return live;},get player(){return player;},get projs(){return projs;},
 get TS(){return TS;},get POINTS(){return POINTS;},get SITES(){return SITES;},get SEA(){return SEA_PTS.length;},spawnPoints,get spawnSel(){return spawnSel;},set spawnSel(v){spawnSel=v;},redeploy,setBigMap,renderer,RD,rts,FAC,W,DEF,ORDER,geoRoad:nearestRoad,roadRoute,unitDef,giveOrder,setSel,possess,unpossess,playerBoard,toggleShotCam,boardUnit,unloadAll,updDefence,makeUnit,POINT:()=>aimPt,useAbility,get shotCam(){return shotCam;},stats,followShot,lookAtPt,cmdBuy,projs_:()=>projs};
boot().catch(e=>{console.error(e);window.__game.error=String(e);$('loadt').textContent='Could not load the map: '+e.message;});
