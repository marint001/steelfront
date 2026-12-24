'use strict';
// ================= player =================
function playerUpdate(dt){const u=player,d=u.def,cam=!!shotCam;
 if(d.dom==='ground'){
  if(u.type==='inf'){const f=(K.KeyW?1:0)-(K.KeyS?1:0),s=(K.KeyD?1:0)-(K.KeyA?1:0),sp=d.spd*(K.ShiftLeft||K.ShiftRight?1.7:1);
   const fx=Math.sin(camYaw),fz=Math.cos(camYaw);let mx=fx*f-fz*s,mzz=fz*f+fx*s;const l=Math.hypot(mx,mzz);if(l>0){mx/=l;mzz/=l;}
   u.vel.x=mx*sp;u.vel.z=mzz*sp;u.yaw=camYaw;if(K.Space&&u.pos.y<=getH(u.pos.x,u.pos.z)+.05)u.vy=7;groundMove(u,dt);}
  else{const tgt=K.KeyW?d.spd*(K.ShiftLeft?1.25:1):K.KeyS?-d.spd*.4:0;u.speed+=(tgt-u.speed)*Math.min(1,dt*1.2);u.yaw+=((K.KeyA?1:0)-(K.KeyD?1:0))*d.turn*dt*(u.speed<-.5?-1:1);
   u.vel.set(Math.sin(u.yaw)*u.speed,0,Math.cos(u.yaw)*u.speed);groundMove(u,dt);}
  aimAt(u,aimPt);const w0=W[d.w[0]];if(w0.k==='shell'){const mp=new V3();(u.parts.mz[0]).getWorldPosition(mp);u.aimPitch=ballistic(mp,aimPt,w0.spd,w0.g,w0.high).a;}
  if(u.type==='mlrs')u.aimPitch=Math.max(u.aimPitch,.6);}
 else if(d.dom==='heli'){const f=(K.KeyW?1:0)-(K.KeyS?1:0),s=(K.KeyD?1:0)-(K.KeyA?1:0),v=(K.Space?1:0)-(K.KeyC||K.ControlLeft?1:0);
  u.yaw+=clamp(angDiff(u.yaw,camYaw),-1.6*dt,1.6*dt);const fx=Math.sin(u.yaw),fz=Math.cos(u.yaw),sp=d.spd*(K.ShiftLeft?1.3:1);
  _a.set((fx*f-fz*s)*sp,v*18,(fz*f+fx*s)*sp);u.vel.x+=(_a.x-u.vel.x)*Math.min(1,dt*1.1);u.vel.z+=(_a.z-u.vel.z)*Math.min(1,dt*1.1);u.vel.y+=(_a.y-u.vel.y)*Math.min(1,dt*2);
  heliMove(u,dt);aimAt(u,aimPt);}
 else if(d.dom==='jet'){if(K.KeyW)u.throttle=Math.min(1,u.throttle+dt*.6);if(K.KeyS)u.throttle=Math.max(0,u.throttle-dt*.6);const tb=u.throttle;if(K.ShiftLeft)u.throttle=1.01;
  flyJet(u,cam?new V3(u.fwd.x,u.pos.y-Math.max(0,getH(u.pos.x+u.vel.x*4,u.pos.z+u.vel.z*4))<350?.3:.01,u.fwd.z).normalize():camDir.clone(),dt);if(K.ShiftLeft)u.throttle=tb;}
 else if(d.dom==='sea'){const tgt=K.KeyW?d.spd:K.KeyS?-d.spd*.3:u.speed*.995;u.speed+=(tgt-u.speed)*dt*.25;u.yaw+=((K.KeyA?1:0)-(K.KeyD?1:0))*d.turn*dt*clamp(Math.abs(u.speed)/6,.3,1);shipMove(u,dt);
  aimAt(u,aimPt);const mp=new V3();u.parts.mz[0].getWorldPosition(mp);u.aimPitch=ballistic(mp,aimPt,W[d.w[0]].spd,W[d.w[0]].g,false).a;}
 if(!u.alive)return;
 if(!inBounds(u.pos.x,u.pos.z)){outT+=dt;if(outT>10)kill(u,null);}else outT=0;
 syncMesh(u,dt);
 // lock-on (paused while the camera follows a shot)
 if(cam)return;
 const li=d.w.findIndex(k=>W[k].lock);
 if(li>=0){const w=W[d.w[li]],mr=Math.max(...d.w.map(k=>W[k].lock===w.lock?W[k].rng:0));let best=null,ba=d.dom==='jet'?.2:.11;
  for(const e of live){if(e.team===u.team)continue;if(w.lock==='air'?e.cls!=='air':e.cls==='air')continue;centerInto(e,_c);const dist=_c.distanceTo(u.pos);if(dist>mr)continue;
   _a.copy(_c).sub(camera.position).normalize();const an=_a.angleTo(camDir);if(an<ba){if(e.cls!=='air'&&!eyeLos(u,e))continue;ba=an;best=e;}}
  if(best&&best===lockCand)lockT+=dt;else{lockCand=best;lockT=0;}lockOK=!!best&&lockT>=w.lockT;}else{lockCand=null;lockOK=false;}
 // fire
 const btn=[mouse[0],mouse[2],K.KeyE];
 for(let i=0;i<d.w.length;i++){if(!btn[i])continue;const w=W[d.w[i]];let ap=aimPt;
  if(d.dom==='jet'&&w.k==='bullet')ap=u.pos.clone().addScaledVector(u.fwd,800);
  const t=w.lock&&lockOK&&lockCand&&lockCand.pos.distanceTo(u.pos)<=w.rng?lockCand:null;if(fire(u,i,ap,t)&&w.lock){lockT=0;}}
 if(K.KeyF&&u.flares>0&&u.flareCd<=0)dropFlares(u);}
const AIM_MAX=40000;
// distance along a ray to the ground or water, or null
function groundRay(o,d,max){let prev=0,t=2;for(let i=0;i<1400&&t<max;i++){const x=o.x+d.x*t,y=o.y+d.y*t,z=o.z+d.z*t;if(y<Math.max(getH(x,z),0)){let a=prev,b=t;for(let j=0;j<12;j++){const m=(a+b)/2;if(o.y+d.y*m<Math.max(getH(o.x+d.x*m,o.z+d.z*m),0))b=m;else a=m;}return b;}prev=t;t+=Math.max(2,t*.018);}return null;}
function computeAim(){const o=camera.position,d=camDir;let tHit=groundRay(o,d,AIM_MAX)||AIM_MAX;
 aimEnt=null;for(const e of live){if(e===player)continue;centerInto(e,_c);_a.copy(_c).sub(o);const tca=_a.dot(d);if(tca<0||tca>tHit)continue;const d2=_a.lengthSq()-tca*tca;if(d2<e.r*e.r){const th=tca-Math.sqrt(e.r*e.r-d2);if(th>0&&th<tHit){tHit=th;aimEnt=e;}}}
 aimPt.copy(o).addScaledVector(d,tHit);}
function onPlayerDeath(by){endShotCam();stats.deaths++;state='dead';deathT=3.2;$('deadby').textContent=by?`by ${nameOf(by)}`:'Crashed';$('dead').classList.remove('hide');}

// ---- deployment screen: pick a point on the map, then a unit ----
function openSpawn(){state='spawn';$('dead').classList.add('hide');$('spawn').classList.remove('hide');
 const pts=spawnPoints(0);if(!spawnSel||!pts.find(p=>p.n===spawnSel.n&&p.kind===spawnSel.kind)){
  // default: the point nearest the last position, else the most forward flag
  const ref=player?player.pos:null;let best=null,bd=1e18;
  for(const p of pts){let d;if(ref)d=(p.x-ref.x)**2+(p.z-ref.z)**2;else{const e=nearestFlag(p.x,p.z,f=>f.owner!==0);d=e?(e.pos.x-p.x)**2+(e.pos.z-p.z)**2:0;if(p.kind==='site')d*=4;}if(d<bd){bd=d;best=p;}}
  spawnSel=best;}
 renderSpawn();if(document.pointerLockElement)document.exitPointerLock();}
function spawnOk(ty){if(!avail(0,ty))return false;const d=DEF[ty];if(d.dom==='jet'||ty==='ship')return true;return!!spawnSel;}
function renderSpawn(){const sp=spawnSel;
 $('spawnAt').textContent=sp?(sp.kind==='flag'?'Flag: ':'Base: ')+sp.n:'No deployment point';
 $('units').innerHTML=ORDER.map((ty,i)=>{const d=unitDef(0,ty);let note='';if(!avail(0,ty))note='Unavailable: no '+strDef(0,NEED[ty]).n.toLowerCase()+' left';
  else if(d.dom==='jet'){const b=nearestSt(0,'air',sp||{x:0,z:0});note=b?'Takes off from '+(b.site?b.site.n:'airbase'):'';}else if(ty==='ship'){const b=nearestSt(0,'port',sp||{x:0,z:0});note=b?'Sails from '+(b.site?b.site.n:'port'):'';}
  return`<button class="uc" data-t="${ty}" ${spawnOk(ty)?'':'disabled'}><kbd>${KEYCH[i]}</kbd><b>${d.n}</b><small>${d.role}</small><small>${note}</small></button>`;}).join('');
 drawSpawnMap();}
function deploy(ty){if(!spawnOk(ty))return;const sp=spawnPos(ty,0,spawnSel);if(!sp)return;
 warmTerrain(sp.p.x,sp.p.y+30,sp.p.z,80);
 player=makeUnit(ty,0,sp.p,sp.yaw,true);camYaw=sp.yaw;miniSpan=DEF[ty].cls==="air"||ty==="ship"?40000:10000;camPitch=DEF[ty].dom==='jet'?-.05:-.12;lockT=0;lockCand=null;outT=0;
 $('spawn').classList.add('hide');state='play';initAudio();lockPtr();showMsg(player.def.n,'#eef2ea');
 if(player.def.seats&&S.allies&&loadSquad(player,squadSize(ty)))showMsg(`${player.def.n} · ${player.cargo.length} soldiers on board, G to unload`,'#a8d0ff');}
function redeploy(){if(!player||!player.alive)return;if(S.role==='command'){unpossess();return;}endShotCam();if(player.in){player.in.cargo.splice(player.in.cargo.indexOf(player),1);player.in=null;}if(player.cargo)unloadAll(player);player.alive=false;disposeMesh(player.mesh);player.gone=true;openSpawn();}

// ================= abilities =================
function strike(team,pt,owner){const g=Math.max(getH(pt.x,pt.z),0);const ring=new THREE.Mesh(new THREE.RingGeometry(52,58,48).rotateX(-PI/2),new THREE.MeshBasicMaterial({color:TEAM[team].col,transparent:true,opacity:.8,depthTest:false}));
 ring.position.set(pt.x,g+1,pt.z);ring.renderOrder=8;scene.add(ring);strikes.push({team,pt:new V3(pt.x,g,pt.z),t:4.5,ring,owner});
 if(team===1&&player&&player.alive&&player.pos.distanceTo(pt)<160)showMsg('Orbital strike incoming, move!','#ff7a6e');}
function updStrikes(dt){for(let i=strikes.length-1;i>=0;i--){const s=strikes[i];s.t-=dt;s.ring.material.opacity=.5+.4*Math.sin(s.t*10);
 if(s.t<=0){scene.remove(s.ring);s.ring.geometry.dispose();strikes.splice(i,1);const o={w:W.rod,key:'rod',team:s.team,owner:s.owner,pos:new V3(s.pt.x,s.pt.y+1400,s.pt.z),vel:new V3(0,-1400,0),life:5,g:0,vis:'rod',trail:true};o.mesh=getMesh('rod');projs.push(o);sfx('launch',s.pt,1.5);}}}
// launched from the team's destroyers if any are afloat, otherwise from its naval port
function tomaSalvo(team,pt,owner){const ships=live.filter(e=>e.team===team&&e.type==='ship');const port=nearestSt(team,'port',pt);if(!ships.length&&!port)return false;
 for(let k=0;k<4;k++){const L=ships.length?ships[k%ships.length]:port,ck=unitDef(team,'ship').w[1],CW=W[ck];const sp=new V3(L.pos.x+rand(-20,20),12,L.pos.z+rand(-20,20));
  const o={w:CW,key:ck,team,owner,pos:sp,vel:new V3(0,90,0),life:Math.max(60,sp.distanceTo(pt)/CW.spd*1.6),g:0,vis:'missile',trail:true,turn:1.1,maxSpd:CW.spd,spd:90,loft:.12,tpt:pt.clone().add(new V3(rand(-28,28),0,rand(-28,28)))};o.mesh=getMesh('missile');projs.push(o);}
 return true;}
function useAbility(k){if(!(state==='cmd'||(player&&state==='play'))||abCd[k]>0)return;
 if(k==='z'){strike(0,aimPt,player);showMsg('Orbital kinetic strike authorized','#a8d0ff');}
 else if(k==='x'){TS[0].recon=20;showMsg('Satellite recon: all enemies revealed','#a8d0ff');}
 else if(k==='v'){if(!tomaSalvo(0,aimPt,player)){showMsg('No warship or naval port left to launch from','#ffb0a8');return;}const L=live.find(e=>e.team===0&&e.type==='ship')||nearestSt(0,'port',aimPt);showMsg(`${ABIL.v.n} launched · ${fmtKm(L.pos.distanceTo(aimPt))} to target`,'#a8d0ff');}
 else if(k==='q'){if(!S.allies&&S.role!=='command'){showMsg('No AI allies in this mode','#ffb0a8');return;}const r=25000;TS[0].order={pt:aimPt.clone(),t:90,r};let n=0;
  for(const e of ents)if(e.kind==='unit'&&e.team===0&&!e.isPlayer&&e.alive&&!e.in&&e.def.dom!=='sea'&&e.pos.distanceTo(aimPt)<r){aiPickGoal(e);n++;}
  if(player.in){player.in.ai.ord={pt:aimPt.clone(),tgt:null,done:0};aiPickGoal(player.in);n++;}showMsg(n?`${n} allies within ${r/1000} km moving to marked position`:'No allies within 25 km of that point','#a8d0ff');}
 abCd[k]=ABIL[k].cd;}
function aiCommander(t,dt){const T=TS[t];T.orbT-=dt;T.tomT-=dt;T.reconT-=dt;
 if(T.reconT<=0){T.reconT=rand(70,110);T.recon=15;}
 const enemy=live.filter(e=>e.team!==t&&spotted[t].has(e)&&e.cls!=='air');if(!enemy.length)return;
 const choose=()=>{if(S.mode==='destroy'&&Math.random()<.5){const ss=enemy.filter(e=>e.kind==='struct');if(ss.length)return pick(ss).pos.clone();}
  let best=null,bn=-1;for(const e of enemy){if(e.kind==='struct')continue;let n=0;for(const f of enemy)if(f.pos.distanceToSquared(e.pos)<60*60)n++;if(e.isPlayer&&e.def.dom!=='sea')n+=.5;if(n>bn){bn=n;best=e;}}return best?best.pos.clone():null;};
 if(T.orbT<=0){T.orbT=rand(90,150)*(1.4-S.diff*.2);const p=choose();if(p)strike(t,p,null);}
 if(T.tomT<=0){T.tomT=rand(70,120)*(1.4-S.diff*.2);const p=choose();if(p)tomaSalvo(t,p,null);}}
