'use strict';
// ================= projectile camera =================
// T follows your latest missile, bomb, rocket or shell until it hits, Tab switches between shots, Y follows every shot automatically.
let shotCam=null,autoShot=false;
const followable=p=>!p.dead&&!p.cos&&p.w.k!=='bullet'&&p.w!==W.icpt;
function myShots(){return projs.filter(p=>followable(p)&&(state==='cmd'?p.team===0&&(p.w.k!=='shell'||p.w.indirect):p.owner&&(p.owner===player||p.owner.isPlayer)));}
function followShot(p){shotCam={p,oy:0,op:0,d:p.w.k==='shell'?10:p.w.k==='rod'?70:16,hold:0,at:null,txt:'',dir:p.vel.clone().normalize(),cp:null};if(state!=='cmd')K.KeyE=false;mouse=[false,false,false];$('sc').classList.remove('hide');}
function endShotCam(){if(!shotCam)return;shotCam=null;mouse=[false,false,false];$('sc').classList.add('hide');const c=state==='cmd'?{x:rts.x,y:800,z:rts.z}:player?player.pos:null;if(c)warmTerrain(c.x,c.y,c.z,45);}
function cycleShot(){const L=myShots();if(!L.length)return false;let i=shotCam?L.indexOf(shotCam.p):-1;
 if(!shotCam&&state==='cmd'&&rts.sel.size){const s=L.filter(p=>rts.sel.has(p.owner));if(s.length){followShot(s[s.length-1]);return true;}}
 i=i<0?L.length-1:(i-1+L.length)%L.length;followShot(L[i]);return true;}
function toggleShotCam(){if(shotCam){endShotCam();return;}if(!cycleShot())showMsg('No missile, bomb or shell of yours in the air','#ffb0a8');}
// called from impact / interception with what happened
function shotResult(p,txt,hit){if(p.owner&&p.owner.isPlayer&&p.w.k!=='bullet')stats.lastShot=txt;if(!shotCam||shotCam.p!==p||shotCam.at)return;shotCam.at=p.pos.clone();shotCam.hold=3;shotCam.txt=txt;shotCam.good=!!hit;}
function shotImpactText(p,pos,hit,dead,n){if(hit)return(hit.alive?'HIT ':'DESTROYED ')+hit.def.n+(n>1?` +${n-1} more`:'');if(n)return`SPLASH HIT · ${n} target${n>1?'s':''}`+(dead?`, ${dead} destroyed`:'');
 const a=p.tpt||null;return'MISS'+(a?` · landed ${fmtKm(Math.hypot(a.x-pos.x,a.z-pos.z))} from the aim point`:'');}
function shotMouse(dx,dy){const s=shotCam;if(!s)return;if(mouse[0]&&s.p.tpt&&!s.at&&(s.p.w.guide==='point')){ // steer: move the aim point across the ground
  const dist=s.p.tpt.distanceTo(s.p.pos),k=dist*.0011,y=Math.atan2(s.dir.x,s.dir.z)+s.oy,f=-dy*k*2,r=-dx*k;s.p.tpt.x+=Math.sin(y)*f+Math.cos(y)*r;s.p.tpt.z+=Math.cos(y)*f-Math.sin(y)*r;s.p.tpt.y=Math.max(0,getH(s.p.tpt.x,s.p.tpt.z));s.steer=1;}
 else{s.oy-=dx*.004;s.op=clamp(s.op-dy*.004,-1.2,1.2);}}
function updShotCam(dt){const s=shotCam,p=s.p;
 if(!s.at&&(p.dead||p.gone)){s.at=p.pos.clone();s.hold=2;s.txt=s.txt||'Lost';}
 if(s.at){s.hold-=dt;if(s.hold<=0){endShotCam();return false;}
  if(!s.cp){const sp=(p.w.splash||8),r=45+sp*2.6;s.cp=s.at.clone().addScaledVector(_d.set(-s.dir.x,0,-s.dir.z).normalize(),r);s.cp.y=Math.max(s.at.y+r*.5,getH(s.cp.x,s.cp.z)+6,6);}
  camera.position.lerp(s.cp,Math.min(1,dt*3));const g=Math.max(getH(camera.position.x,camera.position.z),0)+3;if(camera.position.y<g)camera.position.y=g;camera.lookAt(s.at);
 }else{const v=_d.copy(p.vel);if(v.lengthSq()>1)s.dir.lerp(v.normalize(),Math.min(1,dt*5)).normalize();
  const y=Math.atan2(s.dir.x,s.dir.z)+s.oy,pt=clamp(Math.asin(clamp(s.dir.y,-1,1))+s.op-.12,-1.5,1.4);_a.set(Math.sin(y)*Math.cos(pt),Math.sin(pt),Math.cos(y)*Math.cos(pt));
  camera.position.copy(p.pos).addScaledVector(_a,-s.d);camera.position.y+=s.d*.12;const g=Math.max(getH(camera.position.x,camera.position.z),0)+1.5;if(camera.position.y<g)camera.position.y=g;_a.add(camera.position);camera.lookAt(_a);}
 const tp=p.tgt?p.tgt.pos:p.tpt;$('sc').innerHTML=s.at?`<b style="color:${s.good?'#9df59d':'#ffb0a8'}">${s.txt}</b>`
  :`<b>${p.w.n}</b><span>${Math.round(p.vel.length()*3.6)} km/h · alt ${Math.round(p.pos.y-Math.max(0,hRaw(p.pos.x,p.pos.z)))} m${tp?' · '+fmtKm(p.pos.distanceTo(tp))+' to target':''}</span><small>T return · Tab next shot · wheel zoom${p.w.guide==='point'&&p.tpt?' · hold left mouse to steer':''}</small>`;
 return true;}
