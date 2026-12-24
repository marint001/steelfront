'use strict';
// ================= movement =================
function groundMove(u,dt){const inf=u.type==='inf';const nx=u.pos.x+u.vel.x*dt,nz=u.pos.z+u.vel.z*dt,h=getH(nx,nz);
 if(h>(inf?-.6:.4)&&Math.abs(nx)<HX-60&&Math.abs(nz)<HZ-60){
  if(!inf){const h0=getH(u.pos.x,u.pos.z),sl=(h-h0)/(Math.hypot(nx-u.pos.x,nz-u.pos.z)||1);if(sl>.9){u.speed*=.5;}else{u.pos.x=nx;u.pos.z=nz;}}else{u.pos.x=nx;u.pos.z=nz;}}
 else{u.speed=0;}
 const g=getH(u.pos.x,u.pos.z);
 if(inf){u.vy-=22*dt;u.pos.y+=u.vy*dt;if(u.pos.y<=g){u.pos.y=g;u.vy=0;}}else u.pos.y=g;
 u.vel.y=0;}
function heliMove(u,dt){u.pos.addScaledVector(u.vel,dt);const g=Math.max(getH(u.pos.x,u.pos.z),0)+1.6;if(u.pos.y<g){u.pos.y=g;if(u.vel.y<-14&&!u.isPlayer)damage(u,200,null,-1);u.vel.y=Math.max(0,u.vel.y);}
 u.pos.y=Math.min(u.pos.y,4000);u.pos.x=clamp(u.pos.x,-HX+100,HX-100);u.pos.z=clamp(u.pos.z,-HZ+100,HZ-100);
 const f=u.vel.x*Math.sin(u.yaw)+u.vel.z*Math.cos(u.yaw),r=-u.vel.x*Math.cos(u.yaw)+u.vel.z*Math.sin(u.yaw);
 u.pitch=lerp(u.pitch,clamp(f/u.def.spd*.32,-.35,.35),dt*3);u.roll=lerp(u.roll,clamp(r/u.def.spd*.4,-.4,.4),dt*3);}
function flyJet(u,des,dt){const d=u.def,ph=Math.atan2(u.fwd.x,u.fwd.z);
 turnToward(u.fwd,des,d.turnR*dt*clamp(u.speed/d.spd,.5,1.2));
 const hl=Math.hypot(u.fwd.x,u.fwd.z)||1e-6,ny=clamp(u.fwd.y,-.97,.97),k=Math.sqrt(1-ny*ny)/hl;u.fwd.set(u.fwd.x*k,ny,u.fwd.z*k);
 const ts=lerp(d.minSpd,d.maxSpd,clamp(u.throttle,0,1))*(u.throttle>1?1.15:1);u.speed+=(ts-u.speed)*dt*.5-u.fwd.y*9.8*dt*.6;u.speed=clamp(u.speed,d.minSpd*.8,d.maxSpd*1.2);
 u.vel.copy(u.fwd).multiplyScalar(u.speed);u.pos.addScaledVector(u.vel,dt);
 const yr=angDiff(ph,Math.atan2(u.fwd.x,u.fwd.z))/Math.max(dt,1e-3);u.roll=lerp(u.roll,clamp(-yr*1.4,-1.3,1.3),Math.min(1,dt*3));
 const g=getH(u.pos.x,u.pos.z);if(u.pos.y<g+2||(u.pos.y<1&&g<0)){u.pos.y=Math.max(g,0)+1;kill(u,null);}}
function shipMove(u,dt){const nx=u.pos.x+Math.sin(u.yaw)*u.speed*dt,nz=u.pos.z+Math.cos(u.yaw)*u.speed*dt;
 const fx=nx+Math.sin(u.yaw)*45*Math.sign(u.speed||1),fz=nz+Math.cos(u.yaw)*45*Math.sign(u.speed||1);
 if(getH(fx,fz)<-5&&getH(nx,nz)<-5&&Math.abs(nx)<HX-100&&Math.abs(nz)<HZ-100){u.pos.x=nx;u.pos.z=nz;}else u.speed*=.5;
 u.vel.set(Math.sin(u.yaw)*u.speed,0,Math.cos(u.yaw)*u.speed);u.pos.y=0;}
function orientFwd(obj,f,roll){_x.crossVectors(_up,f);if(_x.lengthSq()<1e-6)_x.set(1,0,0);_x.normalize();_y.crossVectors(f,_x).normalize();_m4.makeBasis(_x,_y,f);obj.quaternion.setFromRotationMatrix(_m4);_q.setFromAxisAngle(_zA,roll);obj.quaternion.multiply(_q);}
function syncMesh(u,dt){const m=u.mesh,P=u.parts,d=u.def;m.position.copy(u.pos);
 if(d.dom==='ground'){if(u.type==='inf'){m.rotation.set(0,u.yaw,0);}else{normalAt(u.pos.x,u.pos.z,_a);u.n.lerp(_a,Math.min(1,dt*6+.01)).normalize();_q.setFromUnitVectors(_up,u.n);_q2.setFromAxisAngle(_up,u.yaw);m.quaternion.copy(_q).multiply(_q2);}}
 else if(d.dom==='heli'){m.rotation.order='YXZ';m.rotation.set(u.pitch,u.yaw,u.roll);if(P.rotor)P.rotor.rotation.y+=dt*28;if(P.tr)P.tr.rotation.x+=dt*40;}
 else if(d.dom==='jet')orientFwd(m,u.fwd,u.roll);
 else if(d.dom==='sea'){m.rotation.set(Math.sin(matchT*.6+u.pos.x)*.012,u.yaw,Math.sin(matchT*.8)*.02);m.position.y=Math.sin(matchT*.7)*.3;}
 if(P.turret)P.turret.rotation.y=d.dom==='jet'?0:angDiff(u.yaw,u.aimYaw);
 if(P.pivot)P.pivot.rotation.x=-clamp(u.aimPitch,-.25,P.maxE||1.2);
 if(u.marker)u.marker.position.set(u.pos.x,u.pos.y+(u.cy||0)+u.r+3,u.pos.z);}
