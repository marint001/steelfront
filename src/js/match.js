'use strict';
// ================= match =================
function clearMatch(){for(const e of ents){if(!e.gone)disposeMesh(e.mesh);if(e.marker)scene.remove(e.marker);}ents=[];live=[];
 for(let i=projs.length-1;i>=0;i--)removeProj(i);for(const s of strikes){scene.remove(s.ring);}strikes=[];wrecks=[];SMOKE.clear();FIRE.clear();shotCam=null;$('sc').classList.add('hide');leaveCmd();rts.sel.clear();player=null;spawnSel=null;$('feed').innerHTML='';}
function newMatch(isDemo){clearMatch();demo=isDemo;DIFF=DIFFS[S.diff];matchT=0;
 TEAM[0].side=S.side;TEAM[1].side=S.side==='th'?'kh':'th';
 TEAM[0].fac=S.facB;TEAM[1].fac=S.facR;ABIL.v.n=FAC[S.facB].cruise+' salvo';
 for(const t of[0,1]){
  TS[t]={sup:0,intc:0,focus:[],defend:[],tickets:S.mode==='capture'?TICKETS:0,spawnT:0,orbT:rand(60,100),tomT:rand(40,80),reconT:rand(30,60),recon:0,order:null,sites:[]};
  for(const s of SITES[TEAM[t].side]){const site={n:s.n,x:s.x,z:s.z,structs:[]};TS[t].sites.push(site);
   for(const it of s.items){const e=makeStruct(it.ty,t,it.x,it.z,it.yaw);e.site=site;site.structs.push(e);}}}
 POINTS.forEach(p=>{p.owner=p.side===TEAM[0].side?0:p.side===TEAM[1].side?1:-1;p.prog=p.owner===0?1:p.owner===1?-1:0;});
 abCd={z:20,x:0,v:30,q:0};stats.kills=stats.deaths=stats.caps=0;bleedT=0;
 for(const t of[0,1]){TS[t].sup=1e6;updStrategy(t);for(let k=0;k<teamCap(t);k++)aiSpawn(t);TS[t].sup=20;}}
function startGame(){newMatch(false);$('menu').classList.add('hide');$('end').classList.add('hide');$('hud').classList.remove('hide');buildTop();if(S.role==='command'){live=ents.filter(e=>e.alive&&!e.in);enterCmd(true);showMsg(`You command the ${FAC[S.facB].adj} army on the ${SIDE_NAME[S.side]}`,'#a8d0ff');}else openSpawn();}
function toMenu(){newMatch(true);state='menu';paused=false;['spawn','pause','dead','end','hud'].forEach(i=>$(i).classList.add('hide'));$('menu').classList.remove('hide');if(document.pointerLockElement)document.exitPointerLock();}
function endMatch(win){endShotCam();leaveCmd();state='end';$('endt').textContent=win?'Victory':'Defeat';$('endt').style.color=win?'var(--blue)':'var(--red)';
 $('ends').textContent=`${S.mode==='capture'?'Capture points':'Destroy infrastructure'} · ${SIDE_NAME[TEAM[0].side]} · ${Math.floor(matchT/60)} min · ${stats.kills} kills · ${stats.deaths} deaths · ${stats.caps} flags taken`;
 $('end').classList.remove('hide');$('spawn').classList.add('hide');$('dead').classList.add('hide');if(document.pointerLockElement)document.exitPointerLock();}
function updCapture(dt){for(const P of POINTS){let b=0,r=0;for(const e of live){if(e.kind!=='unit'||e.def.dom!=='ground')continue;const dx=e.pos.x-P.pos.x,dz=e.pos.z-P.pos.z;if(dx*dx+dz*dz<42*42){if(e.team===0)b++;else r++;}}
 const df=b-r;if(df)P.prog=clamp(P.prog+Math.sign(df)*Math.min(Math.abs(df),4)*.12*dt,-1,1);
 const old=P.owner;if(P.owner===0&&P.prog<=0)P.owner=-1;if(P.owner===1&&P.prog>=0)P.owner=-1;if(P.prog>=1)P.owner=0;if(P.prog<=-1)P.owner=1;
 if(old!==P.owner&&!demo){if(P.owner>=0)showMsg(`${TEAM[P.owner].name} captured ${P.n}`,TEAM[P.owner].css);else showMsg(`${P.n} neutralized`,'#ddd');if(P.owner===0&&player&&player.alive&&player.pos.distanceTo(P.pos)<50)stats.caps++;
  feedText(`<span style="color:${P.owner>=0?TEAM[P.owner].css:'#ddd'}">${P.owner>=0?TEAM[P.owner].name+' took':'Lost'} ${P.n}</span>`);
  for(const e of live)if(e.kind==='unit'&&!e.isPlayer&&e.def.dom!=='sea'&&e.pos.distanceToSquared(P.pos)<4e8&&Math.random()<.5)e.ai.gt=0;}
 const col=P.owner===0?TEAM[0].col:P.owner===1?TEAM[1].col:0xdddddd;P.ring.material.color.setHex(col);P.flag.material=mat(col);P.flag.position.y=4+10.6*Math.abs(P.prog);}
 if(demo||S.mode!=='capture')return;bleedT+=dt;if(bleedT>BLEED_EVERY){bleedT=0;const nb=POINTS.filter(p=>p.owner===0).length,nr=POINTS.filter(p=>p.owner===1).length;if(nb>nr)TS[1].tickets-=nb-nr;if(nr>nb)TS[0].tickets-=nr-nb;}
 if(TS[0].tickets<=0)endMatch(false);else if(TS[1].tickets<=0)endMatch(true);}
// what each team knows about. Ground observers need line of sight; radars see aircraft far away.
function spotRange(o,e){
 if(o.kind==='struct'){if(o.type==='radar')return e.cls==='air'?60000:3000;return e.cls==='air'?8000:2000;}
 const od=o.def.dom;
 if(od==='sea')return e.cls==='air'?45000:e.cls==='ship'?40000:12000;
 if(od==='jet')return e.cls==='air'?25000:e.cls==='ship'?30000:7000;
 if(od==='heli')return e.cls==='air'?10000:6000;
 let r=e.cls==='air'?9000:e.cls==='ship'?15000:e.kind==='struct'?6000:3000;if(e.cls==='soft')r*=.6;return r;}
function updSpotting(){spotted=[new Set(),new Set()];for(const t of[0,1]){const sp=spotted[t],obs=live.filter(e=>e.team===t);const all=TS[t].recon>0;
 for(const e of live){if(e.team===t)continue;if(all||e.kind==='struct'){sp.add(e);continue;}
  for(const o of obs){const r=spotRange(o,e),dx=o.pos.x-e.pos.x,dz=o.pos.z-e.pos.z;if(dx*dx+dz*dz>r*r)continue;
   if(needsLos(o,e)&&!(o.type==='radar'&&e.cls==='air')&&!eyeLos(o,e))continue;sp.add(e);break;}}}}
