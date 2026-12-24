'use strict';
// ================= point defence: C-RAM, CIWS, SAMs against missiles, bombs and shells =================
// r = range (m), pk = chance per interceptor, mag/rel = shots and reload, strat = also takes ballistic missiles.
// Guns engage one target at a time, so a big enough salvo gets through.
const DEFENCE={
 ciws:{gun:{r:2400,mag:6,rel:4}},
 pd:{msl:{r:7000,every:2.5,pk:.5,mag:6,rel:18}},
 sam:{msl:{r:14000,every:4,pk:.5,mag:4,rel:24,strat:true}},
 abm:{msl:{r:90000,every:3,pk:1.3,mag:4,rel:30,strat:true,only:true}},
 ship:{gun:{r:2200,mag:5,rel:5},msl:{r:15000,every:3,pk:.5,mag:8,rel:24}},
 aa:{msl:{r:3500,every:1.8,pk:.42,mag:4,rel:12}},
};
let defT=0;const threats=[];
const isThreat=p=>!p.dead&&!p.itgt&&!p.cos&&(p.w.k==='missile'||p.w.k==='bomb'||p.w.k==='rocket'||(p.w.k==='shell'&&p.w.indirect))&&!(p.tgt&&p.tgt.cls==='air');
// chance modifier: ballistic missiles are hard, slow bombs are easy
const hardness=p=>p.w.strat&&p.w.ballistic?.42:p.w.k==='shell'?.8:p.w.k==='bomb'?1.15:1;
function shootDown(p,by){if(p.dead)return;p.dead=true;TS[by.team].intc=(TS[by.team].intc||0)+1;boomFx(p.pos.clone(),4,false);shotResult(p,'INTERCEPTED by '+by.def.n,null);
 if(!demo&&(p.owner&&p.owner.isPlayer||by.pos.distanceToSquared(camera.position)<2.5e7||(state==='cmd'&&p.w.strat)))feedText(`<span style="color:${TEAM[by.team].css}">${by.def.n}</span> shot down <span style="color:${TEAM[p.team].css}">${p.w.n}</span>`);}
function launchInterceptor(e,p,pk){const w=W.icpt,mp=new V3(e.pos.x,e.pos.y+(e.cy||0)+4,e.pos.z),dir=p.pos.clone().sub(mp).normalize();dir.y=Math.max(dir.y,.45);dir.normalize();
 const o={w,key:'icpt',team:e.team,owner:e,pos:mp,vel:dir.multiplyScalar(500),life:70,g:0,vis:'missile',trail:true,turn:w.turn,maxSpd:w.spd,spd:500,itgt:p,pk};o.mesh=getMesh('missile');o.mesh.position.copy(mp);projs.push(o);p.claim=(p.claim||0)+1;sfx('launch',mp,1);
 for(let k=0;k<6;k++)SMOKE.emit(mp.x,mp.y,mp.z,rand(-3,3),rand(0,3),rand(-3,3),1.6,1.5,4,.85,.85,.82,.55,2,1);}
// one interceptor in flight; returns true when it is finished
function updInterceptor(p,dt){const t=p.itgt;p.life-=dt;if(!t||t.dead||t.gone||p.life<=0){if(t&&!t.dead&&!t.gone)t.claim--;return true;}
 p.spd=Math.min(p.maxSpd,p.spd+1800*dt);const d=t.pos.distanceTo(p.pos),tgo=d/(p.spd+200);_a.copy(t.pos).addScaledVector(t.vel,tgo).sub(p.pos).normalize();_d.copy(p.vel).normalize();turnToward(_d,_a,p.turn*dt);p.vel.copy(_d).multiplyScalar(p.spd);
 _a.copy(p.pos);p.pos.addScaledVector(p.vel,dt);
 if(segDist2(_a,p.pos,t.pos)<60*60||d<(p.spd+t.vel.length())*dt*1.1){if(Math.random()<p.pk*hardness(t))shootDown(t,p.owner);else{t.claim--;boomFx(p.pos.clone(),3,false);}return true;}
 if(p.pos.y<getH(p.pos.x,p.pos.z)){t.claim--;return true;}
 return false;}
function tracer(e,p){const mp=new V3(),m=e.parts.mz&&e.parts.mz[0];if(m&&e.kind==='struct')m.getWorldPosition(mp);else mp.set(e.pos.x+rand(-3,3),e.pos.y+14,e.pos.z);
 const d=p.pos.distanceTo(mp),dir=p.pos.clone().addScaledVector(p.vel,d/1100).sub(mp).normalize();dir.x+=rand(-.012,.012);dir.y+=rand(-.012,.012);dir.z+=rand(-.012,.012);
 const o={w:W.phx,key:'phx',team:e.team,owner:e,pos:mp,vel:dir.multiplyScalar(1100),life:Math.min(2.4,d/1100+.25),g:0,vis:'tracer',cos:true};o.mesh=getMesh('tracer');projs.push(o);muzzleFx(mp,1.4);}
function updDefence(dt){defT-=dt;const scan=defT<=0;if(scan){defT=.2;threats.length=0;for(const p of projs)if(isThreat(p))threats.push(p);}
 if(!threats.length)return;
 for(const e of live){if(!e.alive)continue;const C=DEFENCE[e.type];if(!C)continue;const s=e.dfn||(e.dfn={ga:C.gun?C.gun.mag:0,gr:0,ma:C.msl?C.msl.mag:0,mr:0,mc:0});
  if(C.gun){if(s.gr>0){s.gr-=dt;if(s.gr<=0)s.ga=C.gun.mag;}
   if(scan||(s.gt&&(s.gt.dead||s.gt.gone))){s.gt=null;let bd=C.gun.r;for(const p of threats){if(p.team===e.team||p.dead||p.gone)continue;const d=p.pos.distanceTo(e.pos);if(d>=bd)continue;
     _a.copy(e.pos).sub(p.pos);if(d>500&&_a.dot(p.vel)<0)continue;bd=d;s.gt=p;}}
   if(s.gt&&s.gr<=0){const p=s.gt;if(e.parts.turret&&e.kind==='struct'){aimAt(e,p.pos);e.parts.turret.rotation.y=e.aimYaw-e.yaw;if(e.parts.pivot)e.parts.pivot.rotation.x=-clamp(e.aimPitch,-.2,1.5);}
    s.ga-=dt;if(s.ga<=0)s.gr=C.gun.rel;
    if(camera.position.distanceToSquared(e.pos)<3.6e7){s.tr=(s.tr||0)-dt;if(s.tr<=0){s.tr=.05;tracer(e,p);if(Math.random()<.35)sfx('c30',e.pos,.9);}}
    const d=p.pos.distanceTo(e.pos);if(Math.random()<dt*.6*hardness(p)*(1.25-d/C.gun.r))shootDown(p,e);}}
  if(C.msl){if(s.mc>0)s.mc-=dt;if(s.mr>0){s.mr-=dt;if(s.mr<=0)s.ma=C.msl.mag;}
   if(!scan||s.mc>0||s.mr>0)continue;const M=C.msl;let b=null,bd=M.r;
   for(const p of threats){if(p.team===e.team||p.dead||p.gone||p.w.k==='shell'||p.w.k==='rocket'||(p.claim||0)>=1)continue;const bal=p.w.strat&&p.w.ballistic;if(M.only&&!bal)continue;if(bal&&!M.strat)continue;
    const d=p.pos.distanceTo(e.pos);if(d>=bd||d<250)continue;_a.copy(e.pos).sub(p.pos);if(d>2500&&_a.dot(p.vel)<0)continue;
    if(p.pos.y-Math.max(0,hRaw(p.pos.x,p.pos.z))<600&&!losClear(e.pos.x,e.pos.y+12,e.pos.z,p.pos.x,p.pos.y,p.pos.z))continue;bd=d;b=p;}
   if(b){launchInterceptor(e,b,M.pk*(M.only||e.kind!=='struct'||stAlive(e.team,'radar')?1:.75));s.mc=M.every;if(--s.ma<=0)s.mr=M.rel;}}}}
