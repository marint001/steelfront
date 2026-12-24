'use strict';
// ================= AI =================
function canHit(w,e){if(w.k==='rod'||(w.airOnly&&e.cls!=='air'))return false;
 if(w.lock==='air')return e.cls==='air';
 if(e.cls==='air')return w.k==='bullet'&&w.dt==='cannon';
 if(w.dt==='small')return e.cls==='soft';
 if(w.k==='bomb')return false;
 return true;}
function aiRange(u,w){return(w.rng||1000)*(u.kind==='struct'?1:u.def.dom==='ground'?.7:u.def.dom==='sea'?.6:.8)*(u.kind==='struct'&&!u.def.aux&&!stAlive(u.team,'radar')?.5:1);}
function aiCan(u,e,dist){const ws=u.def.w;for(let i=0;i<ws.length;i++){const w=W[ws[i]];if(canHit(w,e)&&dist<=aiRange(u,w))return true;}return false;}
function aiCanIndirect(u,e,dist){const ws=u.def.w;for(let i=0;i<ws.length;i++){const w=W[ws[i]];if(isIndirect(w)&&canHit(w,e)&&dist<=aiRange(u,w))return true;}return false;}
function aiWeapon(u,e,dist,los){let best=-1,be=0;const ws=u.def.w;for(let i=0;i<ws.length;i++){const w=W[ws[i]];if(!canHit(w,e)||dist>aiRange(u,w)||u.rel[i]>0||u.ammo[i]<=0)continue;if(!los&&!isIndirect(w))continue;
  let eff=w.dmg*DMUL[w.dt][e.cls];if(w.strat&&e.kind!=='struct'&&e.cls!=='ship')eff*=.2;if(w.k==='missile'&&e.cls==='soft')eff*=.3;if(eff>be){be=eff;best=i;}}return best;}
// both ends low (ground, sea, buildings): terrain can block the view
function needsLos(u,e){return e.cls!=='air'&&!(u.def&&(u.def.dom==='jet'||(u.def.dom==='heli'&&u.pos.y-getH(u.pos.x,u.pos.z)>120)));}
function eyeLos(u,e){return losClear(u.pos.x,u.pos.y+(u.cy||0)+2.5,u.pos.z,e.pos.x,e.pos.y+(e.cy||0)+1.2,e.pos.z);}
function aiPickTarget(u){const od=u.ai.ord;if(od&&od.tgt&&od.tgt.alive){const e=od.tgt,dist=e.pos.distanceTo(u.pos);if(aiCan(u,e,dist)||(u.type==='bomber'&&dist<30000)){const l=!needsLos(u,e)||eyeLos(u,e);if(l||aiCanIndirect(u,e,dist)){if(u.ai.tgt!==e)u.ai.lk=0;u.ai.tgt=e;u.ai.los=l;return;}}}
 const sp=spotted[u.team],cand=[],mr2=u.maxR*u.maxR;
 for(const e of live){if(e.team===u.team)continue;const dx=e.pos.x-u.pos.x,dz=e.pos.z-u.pos.z,dy=e.pos.y-u.pos.y,d2=dx*dx+dz*dz+dy*dy;if(d2>mr2)continue;
  const dist=Math.sqrt(d2);if(dist>700&&!sp.has(e))continue;
  if(e.kind==='struct'&&S.mode==='capture'&&dist>4000&&!aiCanIndirect(u,e,dist))continue;
  if(!aiCan(u,e,dist))continue;
  let s=dist;if(e.kind==='struct')s*=S.mode==='destroy'?.7:1.8;if(e===u.ai.tgt)s*=.8;cand.push([s,e,dist]);}
 cand.sort((a,b)=>a[0]-b[0]);let best=null,los=true;
 for(let i=0;i<cand.length&&i<5;i++){const e=cand[i][1],dist=cand[i][2];
  if(!needsLos(u,e)||eyeLos(u,e)){best=e;los=true;break;}
  if(aiCanIndirect(u,e,dist)){best=e;los=false;break;}}
 if(best!==u.ai.tgt)u.ai.lk=0;u.ai.tgt=best;u.ai.los=los;}
function pickSeaGoal(u){if(!SEA_PTS.length)return u.pos.clone();const es=TEAM[1-u.team].side;
 for(let i=0;i<40;i++){const p=pick(SEA_PTS);if(Math.hypot(p.x-u.pos.x,p.z-u.pos.z)>45000)continue;if(p.side!==es&&Math.random()<.6)continue;return new V3(p.x,0,p.z);}
 const p=nearestSea(u.pos.x,u.pos.z);return p?new V3(p.x,0,p.z):u.pos.clone();}
// forget the current goal and choose again (a plain timer expiry keeps a long drive going)
function rethink(u){u.ai.goal=null;u.ai.gt=0;}
function aiPickGoal(u){const a=u.ai,t=u.team,T=TS[t],o=a.ord;let g;a.goalP=null;a.path=undefined;
 if(o)g=(o.tgt?o.tgt.pos:o.pt).clone();
 else if(a.rtb&&u.def.seats){const b=homeBase(u);g=b?repairPt(u,b):u.pos.clone();}
 else if(autoOf(t)===0&&u.def.dom!=='jet')g=u.pos.clone();
 else if(u.def.dom==='sea')g=pickSeaGoal(u);
 else if(T.order&&T.order.t>0&&t===0&&!demo&&u.pos.distanceTo(T.order.pt)<T.order.r){g=T.order.pt.clone().add(new V3(rand(-30,30),0,rand(-30,30)));}
 else if(S.mode==='capture'){
  const d2=p=>(p.pos.x-u.pos.x)**2+(p.pos.z-u.pos.z)**2;
  const cand=POINTS.filter(p=>p.owner!==t).sort((p,q)=>d2(p)-d2(q));let P;
  const dfd=(T.defend||[]).filter(p=>p.owner===t&&d2(p)<4e8).sort((p,q)=>d2(p)-d2(q)),foc=(T.focus||[]).filter(p=>p.owner!==t&&d2(p)<6.4e9).sort((p,q)=>d2(p)-d2(q));
  if(dfd.length&&Math.random()<.35)P=dfd[0];else if(foc.length&&Math.random()<.6)P=foc[0];
  else if(cand.length&&Math.random()<.85)P=Math.random()<.7?cand[0]:pick(cand.slice(0,3));
  else{const own=POINTS.filter(p=>p.owner===t).sort((p,q)=>d2(p)-d2(q));P=own.length?pick(own.slice(0,2)):pick(POINTS);}
  a.goalP=P;g=P.pos.clone().add(new V3(rand(-25,25),0,rand(-25,25)));}
 else{const d2=e=>(e.pos.x-u.pos.x)**2+(e.pos.z-u.pos.z)**2;
  const es=ents.filter(e=>e.kind==='struct'&&!e.def.aux&&e.alive&&e.team!==t).sort((p,q)=>d2(p)-d2(q));
  const own=ents.filter(e=>e.kind==='struct'&&!e.def.aux&&e.alive&&e.team===t);
  if(!es.length||(Math.random()<.15&&own.length))g=pick(own.length?own:ents).pos.clone();else g=(Math.random()<.65?es[0]:pick(es.slice(0,3))).pos.clone();
  g.add(new V3(rand(-60,60),0,rand(-60,60)));}
 a.goal=g;a.goalC=g.clone();
 // infantry with a long way to go takes a seat in a friendly truck close by
 if(u.type==='inf'&&!u.in&&!o&&autoOf(t)&&g.distanceToSquared(u.pos)>2.5e6)for(const v of live)if(v.team===t&&!v.isPlayer&&v.def.seats&&v.def.dom==='ground'&&(v.cargo||[]).length<v.def.seats&&v.pos.distanceToSquared(u.pos)<1600&&boardUnit(u,v))break;}
// waypoints along the roads for long drives; worked out once per goal
function aiPath(u){const a=u.ai;if(a.path===undefined){a.path=u.def.dom==='ground'&&u.type!=='inf'||u.pos.distanceToSquared(a.goal)>4e6?roadRoute(u.pos.x,u.pos.z,a.goal.x,a.goal.z):null;a.pi=0;}return a.path;}
function aiShoot(u,dt){const a=u.ai,t=a.tgt;if(!t||!t.alive)return;centerInto(t,_c);const dist=_c.distanceTo(u.pos);const i=aiWeapon(u,t,dist,a.los!==false);if(i<0)return;const w=W[u.def.w[i]];
 a.lk+=dt;if(w.lock&&t.isPlayer)lockWarn=.4;if(w.lock&&a.lk<(w.lockT||.8)*1.6/DIFF.react)return;if(!ready(u,i))return;
 if(w.k==='bullet'){if(a.bp>0){a.bp-=dt;return;}a.bc=(a.bc||0)+1;if(a.bc>8){a.bc=0;a.bp=rand(.6,1.4);}}
 const ap=_c.clone();if(w.k==='bullet'||w.k==='shell'||w.k==='rocket')ap.addScaledVector(t.vel,dist/(w.spd||300)*(w.indirect?2.5:1));
 const err=Math.min(dist,6000)*DIFF.spread*(w.indirect?1.6:1)*(t.isPlayer?1.25:1);if(!w.lock){ap.x+=rand(-err,err);ap.y+=rand(-err,err)*.4;ap.z+=rand(-err,err);}
 fire(u,i,ap,w.lock?t:null);}
function aimAt(u,p){const o=u.pos;u.aimYaw=Math.atan2(p.x-o.x,p.z-o.z);u.aimPitch=Math.atan2(p.y-o.y-(u.cy||0)-1,Math.hypot(p.x-o.x,p.z-o.z));}
function aiGround(u,dt){const a=u.ai,d=u.def,t=a.tgt;let stop=false,slow=1;
 if(t&&t.alive){const dist=u.pos.distanceTo(t.pos);centerInto(t,_c);aimAt(u,_c);
  const i=aiWeapon(u,t,dist,a.los!==false);if(i>=0){const w=W[d.w[i]];if(w.k==='shell'){const b=ballistic(u.pos,_c,w.spd,w.g,w.high);u.aimPitch=b.a;}
   if(u.type==='spg'||u.type==='mlrs'||(u.type==='aa'&&t.cls==='air')||(u.type==='inf'&&dist<300))stop=true;if(u.type==='tank'&&dist<1800)slow=.35;}}
 else u.aimYaw=u.yaw,u.aimPitch=0;
 if(!a.goal)aiPickGoal(u);
 let dx=a.goal.x-u.pos.x,dz=a.goal.z-u.pos.z;const dd=Math.hypot(dx,dz);
 if(u.cargo&&u.cargo.length&&(dd<90||(!a.ord&&t&&t.alive&&t.cls!=='air'&&u.pos.distanceTo(t.pos)<600)))unloadAll(u,true);
 const path=aiPath(u);let road=false;
 if(path){const off=2.2;while(a.pi<path.length){const wx=path[a.pi],wz=path[a.pi+1],k=a.pi?a.pi-2:0,sx=wx-path[k],sz=wz-path[k+1],l=Math.hypot(sx,sz)||1;let ex=wx-u.pos.x+sz/l*off,ez=wz-u.pos.z-sx/l*off;const ed=Math.hypot(ex,ez);
   if(ed<14||(a.pi&&(ex*sx+ez*sz)/l<4&&ed<60)){a.pi+=2;continue;}
   // steer along the segment, not just at its end
   if(a.pi&&ed>45){const px=u.pos.x-path[k],pz=u.pos.z-path[k+1],s=Math.min(l,(px*sx+pz*sz)/l+35);if(s>0){ex=path[k]+sx/l*s+sz/l*off-u.pos.x;ez=path[k+1]+sz/l*s-sx/l*off-u.pos.z;}}dx=ex;dz=ez;road=a.pi>0;break;}
  if(a.pi>=path.length)a.path=null;}
 if(dd<14&&a.ord)stop=true;else if(dd<14&&autoOf(u.team)===0)stop=true;else if(dd<14){a.goal=a.goalC.clone().add(new V3(rand(-30,30),0,rand(-30,30)));}
 let des=Math.atan2(dx,dz);
 for(let k=0;k<7;k++){const px=u.pos.x+Math.sin(des)*16,pz=u.pos.z+Math.cos(des)*16,hp=getH(px,pz);if(hp>.8&&inBounds(px,pz)&&(u.type==='inf'||hp-u.pos.y<13))break;des+=.6*(a.side||(a.side=Math.random()<.5?1:-1));}
 let spd=stop?0:d.spd*slow*(dd<30?.45:1)*(road&&u.type!=='inf'?(d.wheels?1.35:1.12):1);
 if(u.type==='inf')u.yaw+=angDiff(u.yaw,des)*Math.min(1,dt*5);
 else{const df=angDiff(u.yaw,des);u.yaw+=clamp(df,-d.turn*dt,d.turn*dt);if(Math.abs(df)>1.2)spd*=.3;}
 u.speed+=(spd-u.speed)*Math.min(1,dt*1.5);u.vel.set(Math.sin(u.yaw)*u.speed,0,Math.cos(u.yaw)*u.speed);groundMove(u,dt);
 a.stuck+=dt;if(a.stuck>5){if(u.pos.distanceTo(a.last)<4&&!stop){if(a.path&&a.pi<a.path.length-4)a.pi+=2;else{a.path=null;if(Math.random()<.5&&!a.ord)aiPickGoal(u);}a.side=-a.side;}a.last.copy(u.pos);a.stuck=0;}}
function aiHeli(u,dt){if(u.def.seats)return aiAirlift(u,dt);const a=u.ai,d=u.def,t=a.tgt;if(!a.goal)aiPickGoal(u);
 let tx=a.goal.x,tz=a.goal.z,face=null,k=1;
 if(t&&t.alive){const hd=Math.hypot(t.pos.x-u.pos.x,t.pos.z-u.pos.z);if(hd<7000){face=Math.atan2(t.pos.x-u.pos.x,t.pos.z-u.pos.z);centerInto(t,_c);aimAt(u,_c);
  if(hd>4500){tx=t.pos.x;tz=t.pos.z;}else if(hd<1500){tx=u.pos.x*2-t.pos.x;tz=u.pos.z*2-t.pos.z;k=.6;}else{tx=u.pos.x+Math.cos(face)*60;tz=u.pos.z-Math.sin(face)*60;k=.3;}}}
 const dx=tx-u.pos.x,dz=tz-u.pos.z,dd=Math.hypot(dx,dz)||1;if(dd<20&&face===null)a.goal=a.goalC.clone().add(new V3(rand(-80,80),0,rand(-80,80)));
 const sp=Math.min(d.spd*k,dd*.8);_a.set(dx/dd*sp,0,dz/dd*sp);
 const alt=Math.max(getH(u.pos.x+u.vel.x*1.5,u.pos.z+u.vel.z*1.5),getH(u.pos.x+u.vel.x*4,u.pos.z+u.vel.z*4),getH(u.pos.x,u.pos.z),0)+60;
 u.vel.x+=(_a.x-u.vel.x)*Math.min(1,dt*.8);u.vel.z+=(_a.z-u.vel.z)*Math.min(1,dt*.8);u.vel.y=clamp((alt-u.pos.y)*.8,-12,18);
 const fy=face!==null?face:(sp>5?Math.atan2(dx,dz):u.yaw);u.yaw+=clamp(angDiff(u.yaw,fy),-1.2*dt,1.2*dt);heliMove(u,dt);}
function aiJet(u,dt){const a=u.ai,d=u.def,t=a.tgt;if(!a.goal)aiPickGoal(u);
 const gh=Math.max(getH(u.pos.x,u.pos.z),getH(u.pos.x+u.vel.x*4,u.pos.z+u.vel.z*4),0),alt=u.pos.y-gh;let des=null;u.throttle=.6;
 if(a.state==='egress'){a.st-=dt;des=new V3(a.ex,.4,a.ez).normalize();u.throttle=1;if(a.st<=0)a.state='hunt';}
 else if(t&&t.alive){centerInto(t,_c);const to=_c.clone().sub(u.pos),dist=to.length(),hd=Math.hypot(to.x,to.z);
  if(t.cls==='air'){const lead=_c.clone().addScaledVector(t.vel,Math.min(dist,3000)/900);des=lead.sub(u.pos).normalize();const ang=u.fwd.angleTo(des);u.throttle=.9;
   const mi=d.w.findIndex((k,i)=>W[k].lock==='air'&&dist<W[k].rng*.75&&ready(u,i));if(mi>=0&&ang<.3){a.lk+=dt;if(t.isPlayer)lockWarn=.4;if(a.lk>1.2/DIFF.react)fire(u,mi,_c,t);}
   if(W[d.w[0]].k==='bullet'&&ang<.08&&dist<900&&ready(u,0))fire(u,0,u.pos.clone().addScaledVector(u.fwd,600).add(new V3(rand(-4,4),rand(-4,4),rand(-4,4))),null);
   if(dist<150){a.state='egress';a.st=3;a.ex=u.fwd.x;a.ez=u.fwd.z;}}
  else if(u.type==='bomber'){des=new V3(_c.x,gh+600,_c.z).sub(u.pos);des.y=clamp((gh+600-u.pos.y)*.004,-.3,.3)*des.length();des.normalize();
   const fall=Math.sqrt(2*Math.max(alt,10)/9.8),ix=u.pos.x+u.vel.x*fall,iz=u.pos.z+u.vel.z*fall,miss=Math.hypot(ix-_c.x,iz-_c.z);
   if(miss<70&&ready(u,1))fire(u,1,_c,null);else if(miss<45)fire(u,0,_c,null);
   if(hd<60){a.state='egress';a.st=9;a.ex=u.fwd.x;a.ez=u.fwd.z;}}
  else{if(hd>1300)des=new V3(_c.x,gh+350,_c.z).sub(u.pos).normalize();else{des=to.clone().normalize();if(des.y>-.15&&alt>150)des.y-=.2;des.normalize();u.throttle=.55;
    if(hd<900&&alt>140&&ready(u,2)&&(t.kind==='struct'||t.cls==='armor'||t.cls==='ship'))fire(u,2,_c,null);
    if(W[d.w[0]].k==='bullet'&&u.fwd.angleTo(to.clone().normalize())<.07&&dist<900)fire(u,0,u.pos.clone().addScaledVector(u.fwd,600),null);
    if(dist<330||alt<140){a.state='egress';a.st=5;const h=new V3(to.x,0,to.z).normalize();a.ex=h.x;a.ez=h.z;}}}}
 else{_c.set(a.goal.x,gh+500,a.goal.z);des=_c.sub(u.pos).normalize();if(Math.hypot(a.goal.x-u.pos.x,a.goal.z-u.pos.z)<400)aiPickGoal(u);}
 if(!inBounds(u.pos.x,u.pos.z)){des=new V3(a.goal.x-u.pos.x,0,a.goal.z-u.pos.z).normalize();des.y=.1;}
 if(alt<150&&des.y<.25)des.y=.5;if(alt<80||u.pos.y<gh+80)des.set(des.x*.3,1,des.z*.3);
 if(u.pos.y>gh+3000)des.y=Math.min(des.y,-.2);
 if(missileOn(u)&&u.flares>0&&u.flareCd<=0&&Math.random()<dt*(1+S.diff))dropFlares(u);
 flyJet(u,des.normalize(),dt);}
function aiShip(u,dt){const a=u.ai,d=u.def,t=a.tgt;if(!a.goal)aiPickGoal(u);
 if(t&&t.alive){centerInto(t,_c);aimAt(u,_c);const i=aiWeapon(u,t,u.pos.distanceTo(t.pos),a.los!==false);if(i===0){const b=ballistic(u.pos,_c,W[d.w[0]].spd,W[d.w[0]].g,false);u.aimPitch=b.a;}}else u.aimYaw=u.yaw;
 const dx=a.goal.x-u.pos.x,dz=a.goal.z-u.pos.z;if(Math.hypot(dx,dz)<200)aiPickGoal(u);
 let des=Math.atan2(dx,dz);
 for(let k=0;k<7;k++){const px=u.pos.x+Math.sin(des)*160,pz=u.pos.z+Math.cos(des)*160;if(getH(px,pz)<-6&&inBounds(px,pz))break;des+=.5*(a.side||(a.side=Math.random()<.5?1:-1));}
 u.yaw+=clamp(angDiff(u.yaw,des),-d.turn*dt,d.turn*dt);u.speed+=(d.spd*.7-u.speed)*dt*.3;shipMove(u,dt);
 a.stuck+=dt;if(a.stuck>10){if(u.pos.distanceTo(a.last)<20){aiPickGoal(u);a.side=-(a.side||1);}a.last.copy(u.pos);a.stuck=0;}}
function missileOn(u){for(const p of projs)if(p.tgt===u&&p.pos.distanceToSquared(u.pos)<1500*1500)return true;return false;}
function dropFlares(u){u.flares--;u.flareCd=3;sfx('flare',u.pos,1);
 for(let k=0;k<8;k++)FIRE.emit(u.pos.x,u.pos.y-2,u.pos.z,u.vel.x*.3+rand(-25,25),rand(-15,5),u.vel.z*.3+rand(-25,25),2.5,2.2,1,1,.9,.6,1,.6,-8);
 const fp=u.pos.clone().add(new V3(rand(-30,30),-40,rand(-30,30)));for(const p of projs)if(p.tgt===u&&p.pos.distanceTo(u.pos)<1800&&Math.random()<.78){p.tgt=null;p.tpt=fp.clone();p.loft=0;}}
