'use strict';
// ================= transports: boarding, cargo, supply runs, repairs =================
const seatsOf=v=>v.def.seats||0;
function boardUnit(u,v){if(u.in||!v.alive||!seatsOf(v)||v.team!==u.team||(v.cargo||(v.cargo=[])).length>=seatsOf(v))return false;
 v.cargo.push(u);u.in=v;u.pos.copy(v.pos);u.vel.set(0,0,0);u.mesh.visible=false;if(u.marker)u.marker.visible=false;u.ai.tgt=null;return true;}
function dropPos(v,k,n){for(let i=0;i<8;i++){const a=v.yaw+PI+(n>1?(k/(n-1)-.5)*2.6:0)+i*.8,r=v.r+3+(i>3?4:0),x=v.pos.x+Math.sin(a)*r,z=v.pos.z+Math.cos(a)*r;if(getH(x,z)>.3)return new V3(x,getH(x,z),z);}return null;}
const canUnload=v=>v.def.dom!=='heli'||v.pos.y-Math.max(0,getH(v.pos.x,v.pos.z))<9;
function leaveUnit(u,k,n){const v=u.in;if(!v)return false;const p=dropPos(v,k||0,n||1);if(!p)return false;v.cargo.splice(v.cargo.indexOf(u),1);u.in=null;u.pos.copy(p);u.yaw=v.yaw;u.vy=0;u.ai.goal=null;u.ai.gt=0;syncMesh(u,0);return true;}
function unloadAll(v,keepPlayer){const c=(v.cargo||[]).slice();let n=0;c.forEach((u,k)=>{if(keepPlayer&&u.isPlayer)return;if(leaveUnit(u,k,c.length)){n++;if(v.ai.ord&&!v.ai.ord.tgt)u.ai.ord=Object.assign({},v.ai.ord,{ret:false,done:0});}});return n;}
// fill a new transport with fresh infantry
// (the player's own transport may go over the unit limit)
function loadSquad(v,want){let n=0;for(let i=0;i<want;i++){if(teamCount(v.team)>=teamCap(v.team)+(v.isPlayer?want:0)||!pay(v.team,'inf'))break;if(!boardUnit(makeUnit('inf',v.team,v.pos,v.yaw,false),v))break;n++;}return n;}
const squadSize=ty=>ty==='uh60'?7:3;
function teamCount(t){let n=0;for(const e of ents)if(e.kind==='unit'&&e.alive&&e.team===t&&!e.isPlayer)n++;return n;}
// supply only exists in Commander mode; both sides pay
const useSupply=()=>S.role==='command'&&!demo;
function pay(t,ty){if(!useSupply())return true;if(TS[t].sup<COST[ty])return false;TS[t].sup-=COST[ty];return true;}
// keep passengers with their vehicle
function updCargo(){for(const v of live)if(v.cargo&&v.cargo.length)for(const c of v.cargo){c.pos.copy(v.pos);c.vel.copy(v.vel);}}
function homeBase(u){let b=null,bd=1e18;for(const s of TS[u.team].sites){if(!s.structs.some(e=>e.alive&&!e.def.aux))continue;const d=(s.x-u.pos.x)**2+(s.z-u.pos.z)**2;if(d<bd){bd=d;b=s;}}return b;}
// AI Black Hawks: carry infantry to the goal, land, unload, fly home for the next squad
function aiAirlift(u,dt){const a=u.ai,d=u.def,full=u.cargo&&u.cargo.length>0;
 const free=a.ord||autoOf(u.team)>0;if(!full&&!a.rtb&&!a.ord&&free){a.rtb=true;a.goal=null;}if(!a.goal)aiPickGoal(u);
 const dx=a.goal.x-u.pos.x,dz=a.goal.z-u.pos.z,dd=Math.hypot(dx,dz)||1,gh=Math.max(getH(u.pos.x,u.pos.z),0),land=dd<150&&free&&(full||a.rtb),h=u.pos.y-gh;
 const sp=dd<6?0:Math.min(d.spd,dd*.35);
 u.vel.x+=(dx/dd*sp-u.vel.x)*Math.min(1,dt*.9);u.vel.z+=(dz/dd*sp-u.vel.z)*Math.min(1,dt*.9);
 const alt=land&&dd<40?gh:Math.max(getH(u.pos.x+u.vel.x*1.5,u.pos.z+u.vel.z*1.5),getH(u.pos.x+u.vel.x*4,u.pos.z+u.vel.z*4),gh)+(land?25:55);
 u.vel.y=clamp((alt-u.pos.y)*.8,h<12?-4:-12,18);if(sp>4)u.yaw+=clamp(angDiff(u.yaw,Math.atan2(dx,dz)),-1.2*dt,1.2*dt);
 const t=a.tgt;if(t&&t.alive){centerInto(t,_c);aimAt(u,_c);}
 heliMove(u,dt);
 if(land&&dd<40&&h<3.5){a.wt=(a.wt||0)+dt;
  if(full&&!a.rtb){if(a.wt>1.5){unloadAll(u,true);a.wt=0;if(a.ord&&autoOf(u.team)>0)a.ord=null;if(!a.ord){a.rtb=true;aiPickGoal(u);}}}
  else if(a.rtb&&a.wt>10){a.wt=0;if(loadSquad(u,squadSize('uh60'))){a.rtb=false;aiPickGoal(u);}}}
 else a.wt=0;}
// vehicles, aircraft and ships near a friendly base or port are repaired
function updRepair(dt){for(const e of live){if(e.kind!=='unit'||e.hp>=e.def.hp)continue;const r=e.def.dom==='sea'?4500:e.cls==='air'?900:260;
  for(const s of live){if(s.kind!=='struct'||s.team!==e.team||s.def.aux||s.type==='radar'||s.type==='sam')continue;if(e.def.dom==='sea'&&s.type!=='port')continue;const dx=s.pos.x-e.pos.x,dz=s.pos.z-e.pos.z;if(dx*dx+dz*dz<r*r){e.hp=Math.min(e.def.hp,e.hp+e.def.hp*.025*dt);break;}}}}
// G: get in, get out, load or unload, depending on what the player is
function playerBoard(){const u=player;if(!u||!u.alive)return;
 if(u.in){if(!canUnload(u.in)){showMsg('Too high to get out','#ffb0a8');return;}if(leaveUnit(u)){camYaw=u.yaw;camPitch=-.1;showMsg('Dismounted','#eef2ea');}return;}
 if(seatsOf(u)){const c=u.cargo||[];if(c.length){if(!canUnload(u)){showMsg('Too high to unload, land first','#ffb0a8');return;}showMsg(unloadAll(u)+' soldiers dismounted','#a8d0ff');return;}
  let n=0;const near=live.filter(e=>e.team===u.team&&e.type==='inf'&&!e.in&&e.pos.distanceToSquared(u.pos)<70*70).sort((a,b)=>a.pos.distanceToSquared(u.pos)-b.pos.distanceToSquared(u.pos));
  for(const e of near)if(boardUnit(e,u))n++;showMsg(n?`${n} soldiers on board, G to unload`:'No friendly infantry within 70 m',n?'#a8d0ff':'#ffb0a8');return;}
 if(u.type!=='inf'){return;}
 let b=null,bd=20;for(const e of live){if(e.team!==u.team||!seatsOf(e)||(e.cargo||[]).length>=seatsOf(e))continue;const d=e.pos.distanceTo(u.pos)-e.r;if(d<bd){bd=d;b=e;}}
 if(b&&boardUnit(u,b)){lockCand=null;lockOK=false;showMsg(`Riding in ${b.def.n} · Q sends it to your crosshair · G gets out`,'#a8d0ff');}else showMsg('No friendly transport with a free seat nearby','#ffb0a8');}
