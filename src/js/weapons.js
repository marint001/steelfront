'use strict';
// ================= weapons =================
function ballistic(from,to,v,g,high){const dx=to.x-from.x,dz=to.z-from.z,d=Math.max(1,Math.hypot(dx,dz)),h=to.y-from.y,v2=v*v,disc=v2*v2-g*(g*d*d+2*h*v2);
 let a;if(disc<0)a=PI/4;else{const s=Math.sqrt(disc);a=Math.atan((v2+(high?s:-s))/(g*d));}
 const c=Math.cos(a);return{v:new V3(dx/d*v*c,v*Math.sin(a),dz/d*v*c),a};}
function ready(u,i){return u.cool[i]<=0&&u.rel[i]<=0&&u.ammo[i]>0;}
const GEO={tracer:new THREE.BoxGeometry(.18,.18,7),shell:new THREE.SphereGeometry(.4,6,4),missile:new THREE.CylinderGeometry(.22,.28,2.8,6).rotateX(PI/2),bomb:new THREE.CylinderGeometry(.45,.45,3.2,8).rotateX(PI/2),rod:new THREE.CylinderGeometry(.7,.7,40,6).rotateX(PI/2)};
const PMAT={tracer:new THREE.MeshBasicMaterial({color:0xffd27a}),shell:new THREE.MeshBasicMaterial({color:0xffb060}),missile:new THREE.MeshLambertMaterial({color:0xe2e2dc}),bomb:new THREE.MeshLambertMaterial({color:0x3c4148}),rod:new THREE.MeshBasicMaterial({color:0xfff4d0})};
const pool={};
function getMesh(k){const a=pool[k]||(pool[k]=[]);const m=a.pop()||new THREE.Mesh(GEO[k],PMAT[k]);scene.add(m);return m;}
function freeMesh(k,m){scene.remove(m);(pool[k]||(pool[k]=[])).push(m);}
function fire(u,i,ap,tgt){
 const key=u.def.w[i],w=W[key];if(!w||!ready(u,i))return false;
 const mo=u.parts.mz&&(u.parts.mz[i]||u.parts.mz[0]);const mp=new V3();if(mo)mo.getWorldPosition(mp);else mp.copy(u.pos);
 const sm=u.isPlayer?1:1.6,dom=u.def.dom,air=dom==='jet'||dom==='heli';
 const o={w,key,team:u.team,owner:u,pos:mp,vel:new V3(),life:10,g:0};
 const dir=ap.clone().sub(mp).normalize();
 if(w.k==='bullet'){const s=w.spread*sm;dir.x+=rand(-s,s);dir.y+=rand(-s,s);dir.z+=rand(-s,s);dir.normalize();o.vel.copy(dir).multiplyScalar(w.spd);if(air)o.vel.add(u.vel);o.vis='tracer';o.life=w.rng*1.4/w.spd;o.g=2;muzzleFx(mp,w.dt==='small'?.5:1.2);}
 else if(w.k==='shell'){const b=ballistic(mp,ap,w.spd,w.g,w.high);o.vel=b.v;const j=w.spd*w.spread*sm;o.vel.x+=rand(-j,j);o.vel.y+=rand(-j,j);o.vel.z+=rand(-j,j);o.g=w.g;o.vis='shell';o.life=60;muzzleFx(mp,3);
  for(let k=0;k<5;k++)SMOKE.emit(mp.x,mp.y,mp.z,dir.x*8+rand(-2,2),rand(0,3),dir.z*8+rand(-2,2),1.5,1.5,5,.75,.73,.7,.5,2,1);}
 else if(w.k==='rocket'){const s=w.spread*sm;dir.x+=rand(-s,s);dir.y+=rand(-s,s);dir.z+=rand(-s,s);dir.normalize();o.vel.copy(dir).multiplyScalar(w.spd);if(air)o.vel.add(u.vel);o.g=w.g;o.vis='missile';o.life=6;o.trail=true;}
 else if(w.k==='missile'){o.vis='missile';o.trail=true;o.life=Math.max(w.guide==='point'?45:14,(w.rng||1000)/w.spd*1.6);o.turn=w.turn;o.maxSpd=w.spd;o.loft=w.loft||0;
  if(tgt)o.tgt=tgt;else if(w.lock!=='air')o.tpt=ap.clone();
  let ld;if(dom==='jet')ld=u.fwd.clone();else if(o.loft>0){const h=new V3(ap.x-mp.x,0,ap.z-mp.z).normalize();ld=(dom==='sea'||w.vls)?new V3(h.x*.25,1,h.z*.25).normalize():h.multiplyScalar(.7).add(new V3(0,1,0)).normalize();}
  else if(u.kind==='struct')ld=new V3(0,1,0).add(dir).normalize();else ld=dir.clone();
  o.spd=w.spd*.35;o.vel.copy(ld).multiplyScalar(o.spd);if(air){o.vel.add(u.vel);o.spd=o.vel.length();}
  for(let k=0;k<6;k++)SMOKE.emit(mp.x,mp.y,mp.z,rand(-3,3),rand(0,3),rand(-3,3),1.6,1.5,4,.8,.8,.78,.55,2,1);}
 else if(w.k==='bomb'){o.vis='bomb';o.vel.copy(u.vel);o.vel.y-=3;o.g=9.8;o.life=60;if(w.guide==='point'){o.tpt=ap.clone();o.turn=w.turn;o.gbomb=true;}}
 o.mesh=getMesh(o.vis);o.mesh.position.copy(o.pos);projs.push(o);if(u.isPlayer&&autoShot&&!shotCam&&w.k!=='bullet')followShot(o);
 u.cool[i]=w.rof*(u.isPlayer?1:DIFF.rof);if(w.rel>0){u.ammo[i]--;if(u.ammo[i]<=0)u.rel[i]=w.rel;}
 sfx(w.snd,mp,u.isPlayer?1:.8);return true;}
function weaponTick(u,dt){for(let i=0;i<u.cool.length;i++){u.cool[i]-=dt;if(u.rel[i]>0){u.rel[i]-=dt;if(u.rel[i]<=0)u.ammo[i]=W[u.def.w[i]].mag;}}}

const _a=new V3(),_c=new V3(),_d=new V3(),_q=new THREE.Quaternion(),_q2=new THREE.Quaternion(),_up=new V3(0,1,0),_x=new V3(),_y=new V3(),_m4=new THREE.Matrix4(),_zA=new V3(0,0,1),_t=new V3();
function turnToward(dir,des,maxA){const a=dir.angleTo(des);if(a<1e-5)return dir;if(a>maxA){_q.setFromUnitVectors(dir,des);_q2.identity();_q2.slerp(_q,maxA/a);dir.applyQuaternion(_q2);}else dir.copy(des);return dir.normalize();}
function segDist2(a,b,c){const abx=b.x-a.x,aby=b.y-a.y,abz=b.z-a.z,l=abx*abx+aby*aby+abz*abz;let t=l>0?((c.x-a.x)*abx+(c.y-a.y)*aby+(c.z-a.z)*abz)/l:0;t=clamp(t,0,1);
 const x=a.x+abx*t-c.x,y=a.y+aby*t-c.y,z=a.z+abz*t-c.z;return x*x+y*y+z*z;}
function removeProj(i){const p=projs[i];p.gone=true;freeMesh(p.vis,p.mesh);projs.splice(i,1);}
function updProjs(dt){
 for(let i=projs.length-1;i>=0;i--){const p=projs[i];if(p.dead){removeProj(i);continue;}
  if(p.itgt){if(updInterceptor(p,dt)){removeProj(i);continue;}projFx(p,dt);continue;}
  p.life-=dt;if(p.cos){if(p.life<=0){removeProj(i);continue;}p.pos.addScaledVector(p.vel,dt);projFx(p,dt);continue;}
  if(p.w.k==='missile'){
   let tp=null;if(p.tgt){if(!p.tgt.alive)p.tgt=null;else{centerInto(p.tgt,_c);const tgo=_c.distanceTo(p.pos)/Math.max(p.spd,50);tp=_t.copy(_c).addScaledVector(p.tgt.vel,tgo*.8);
     if(p.tgt.isPlayer)missileWarn=.3;if(_c.distanceTo(p.pos)<p.tgt.r+4){impact(p,p.pos,p.tgt,'air');removeProj(i);continue;}}}
   if(!tp&&p.tpt){tp=_t.copy(p.tpt);const dh=Math.hypot(tp.x-p.pos.x,tp.z-p.pos.z);if(p.loft)tp.y+=Math.min(dh*p.loft,p.w.loftMax||Math.max(500,dh*.22));
    if(dh>2500){const ah=Math.max(hRaw(p.pos.x+p.vel.x*2.5,p.pos.z+p.vel.z*2.5),hRaw(p.pos.x,p.pos.z),0);if(tp.y<ah+220)tp.y=ah+220;}}
   p.spd=Math.min(p.maxSpd,p.spd+p.maxSpd*1.3*dt);_d.copy(p.vel).normalize();
   if(tp){_a.copy(tp).sub(p.pos).normalize();turnToward(_d,_a,p.turn*dt);}
   p.vel.copy(_d).multiplyScalar(p.spd);
  }else if(p.gbomb&&p.tpt){const sp=p.vel.length();_d.copy(p.vel).normalize();_a.copy(p.tpt).sub(p.pos).normalize();turnToward(_d,_a,p.turn*dt);p.vel.copy(_d).multiplyScalar(sp);}
  if(p.g)p.vel.y-=p.g*dt;
  _a.copy(p.pos);p.pos.addScaledVector(p.vel,dt);
  let hit=null;const sl=p.vel.length()*dt;
  for(const e of live){if(e.team===p.team||e===p.owner)continue;const qx=e.pos.x-p.pos.x,qz=e.pos.z-p.pos.z;if(qx*qx+qz*qz>(sl+e.r+60)**2)continue;centerInto(e,_c);const rr=e.r+sl;if(_c.distanceToSquared(p.pos)>rr*rr*1.5+100)continue;if(segDist2(_a,p.pos,_c)<e.r*e.r){hit=e;break;}}
  if(hit){impact(p,p.pos,hit,'unit');removeProj(i);continue;}
  const gh=getH(p.pos.x,p.pos.z);
  if(p.pos.y<gh){p.pos.y=gh+.5;impact(p,p.pos,null,'ground');removeProj(i);continue;}
  if(p.pos.y<0&&gh<0){p.pos.y=.5;impact(p,p.pos,null,'water');removeProj(i);continue;}
  if(p.life<=0||Math.abs(p.pos.x)>HX+5000||Math.abs(p.pos.z)>HZ+5000||p.pos.y>40000){if(p.w.splash&&p.w.k!=='bullet')impact(p,p.pos,null,'air');removeProj(i);continue;}
  projFx(p,dt);
 }}
function projFx(p,dt){p.mesh.position.copy(p.pos);_a.copy(p.pos).add(p.vel);p.mesh.lookAt(_a);
  if(p.trail){p.tt=(p.tt||0)-dt;if(p.tt<=0&&camera.position.distanceToSquared(p.pos)<5e7){p.tt=.03;SMOKE.emit(p.pos.x,p.pos.y,p.pos.z,rand(-.5,.5),rand(0,.6),rand(-.5,.5),p.w.k==='rocket'?.9:2.2,1.2,4.5,.82,.82,.8,.45,.8,.5);FIRE.emit(p.pos.x,p.pos.y,p.pos.z,0,0,0,.08,1.6,.6,1,.7,.3,1,0,0);}}}
function impact(p,pos,hit,surf){const w=p.w,big=w.k!=='bullet';let n=0,dead=0;
 if(hit)damage(hit,w.dmg*DMUL[w.dt][hit.cls],p.owner,p.team);
 if(w.splash&&w.splash>3){[n,dead]=splash(pos,w,p.owner,p.team,hit);boomFx(pos,w.splash*.6,surf==='water');}
 else{if(w.splash)splash(pos,w,p.owner,p.team,hit);
  if(camera.position.distanceToSquared(pos)<450*450){if(surf==='ground')dustFx(pos);else if(surf==='water')for(let k=0;k<3;k++)SMOKE.emit(pos.x,.3,pos.z,rand(-1,1),rand(3,7),rand(-1,1),.8,.6,2,.9,.95,1,.7,1,-12);
   else if(hit)FIRE.emit(pos.x,pos.y,pos.z,rand(-3,3),rand(0,3),rand(-3,3),.15,.8,.3,1,.8,.4,1,0,0);}}
 if(big&&(shotCam||p.owner&&p.owner.isPlayer))shotResult(p,shotImpactText(p,pos,hit,dead,n+(hit?1:0)),hit||n);}
function splash(pos,w,owner,team,skip){let n=0,k=0;for(const e of live){if(e===skip||e.team===team||!e.alive)continue;centerInto(e,_c);const d=_c.distanceTo(pos)-e.r*.6;if(d>=w.splash)continue;
 const f=clamp(1-d/w.splash,0,1);damage(e,w.dmg*f*.85*DMUL[w.dt][e.cls],owner,team);n++;if(!e.alive)k++;}return[n,k];}
let hitT=0,dmgT=0,missileWarn=0,lockWarn=0,beepT=0;
function beep(f,dur,v){if(!AC||muted)return;try{const t=AC.currentTime,o=AC.createOscillator(),g=AC.createGain();o.type='square';o.frequency.value=f;g.gain.setValueAtTime(v||.1,t);g.gain.setValueAtTime(0,t+dur);o.connect(g);g.connect(master);o.start(t);o.stop(t+dur+.02);}catch(e){}}
function damage(e,amt,owner,team){if(!e.alive||amt<=0)return;if(e.isPlayer)amt*=DIFF.dmgIn;e.hp-=amt;e.lastBy=owner;
 if(owner&&owner.isPlayer&&e.team!==owner.team)hitT=.12;if(e.isPlayer)dmgT=Math.min(1,dmgT+amt/e.def.hp*2+.15);
 if(e.kind==='struct'&&!e.def.aux&&e.team===0&&!demo&&e.hp<e.def.hp*.5&&!e.warned){e.warned=1;showMsg(e.def.n+' under heavy attack','#ffb0a8');}
 if(e.hp<=0)kill(e,owner);}
function nameOf(e){if(!e)return'Unknown';return e.def.n+(e.isPlayer?' (You)':'');}
function feed(by,e){if(demo)return;
 if(e.kind==='unit'&&!e.isPlayer&&!(by&&by.isPlayer)&&player&&e.pos.distanceToSquared(player.pos)>2.25e8)return; // only nearby fights
 const d=document.createElement('div');
 d.innerHTML=by?`<span style="color:${TEAM[by.team].css}">${nameOf(by)}</span> ▸ <span style="color:${TEAM[e.team].css}">${nameOf(e)}</span>`:`<span style="color:${TEAM[e.team].css}">${nameOf(e)}</span> ${e.cls==='air'?'crashed':'lost to a strike'}`;
 const f=$('feed');f.prepend(d);while(f.children.length>6)f.lastChild.remove();setTimeout(()=>d.remove(),9000);}
function kill(e,by){if(!e.alive)return;e.alive=false;e.hp=0;if(e.cargo){for(const c of e.cargo.splice(0)){c.in=null;c.pos.copy(e.pos);kill(c,by);}}centerInto(e,_c);
 const big=e.kind==='struct'||e.cls==='ship'||e.type==='bomber';boomFx(_c.clone(),big?24:e.cls==='soft'?1.5:e.cls==='air'?10:8,false);
 if(e.marker){scene.remove(e.marker);e.marker=null;}
 if(e.kind==='unit'){if(e.cls==='soft'||e.cls==='air'){disposeMesh(e.mesh);e.gone=true;}else{e.mesh.traverse(o=>{if(o.isMesh)o.material=WRECK;});wrecks.push({e,t:25});}
  if(S.mode==='capture'&&!demo)TS[e.team].tickets-=1;}
 else{e.mesh.traverse(o=>{if(o.isMesh&&o.geometry.parameters&&o.geometry.parameters.height>.5)o.material=WRECK;});e.mesh.scale.y=.45;
  if(S.mode==='capture'&&!demo&&!e.def.aux)TS[e.team].tickets-=15;if(!demo)showMsg(`${TEAM[e.team].name} ${e.def.n} destroyed`,TEAM[e.team].css);}
 feed(by,e);
 if(by&&by.isPlayer&&e.team!==by.team){stats.kills++;}
 if(e.isPlayer)onPlayerDeath(by);}
