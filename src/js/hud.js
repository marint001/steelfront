'use strict';
// ================= HUD =================
let msgTO=0;function showMsg(t,c){const m=$('msg');m.textContent=t;m.style.color=c||'#fff';m.classList.add('on');clearTimeout(msgTO);msgTO=setTimeout(()=>m.classList.remove('on'),2200);}
function feedText(html){if(demo)return;const d=document.createElement('div');d.innerHTML=html;const f=$('feed');f.prepend(d);while(f.children.length>6)f.lastChild.remove();setTimeout(()=>d.remove(),9000);}
function buildTop(){$('top').innerHTML=S.mode==='capture'?`<div class="tk b"><span id="tkB"></span><small>Blue · <b id="nfB"></b> flags</small></div><div class="dots">${POINTS.map((p,i)=>`<i id="fl${i}"></i>`).join('')}</div><div class="tk r"><span id="tkR"></span><small>Red · <b id="nfR"></b> flags</small></div>`
 :`<div class="tk b"><div class="sc" id="scB"></div><small>Blue infrastructure</small></div><div class="tk r"><div class="sc" id="scR"></div><small>Red infrastructure</small></div>`;}
function updHud(){
 if(S.mode==='capture'){$('tkB').textContent=Math.max(0,TS[0].tickets);$('tkR').textContent=Math.max(0,TS[1].tickets);let nb=0,nr=0;
  POINTS.forEach((P,i)=>{if(P.owner===0)nb++;else if(P.owner===1)nr++;const f=$('fl'+i);if(f){f.style.background=P.owner===0?TEAM[0].css:P.owner===1?TEAM[1].css:'#999';f.style.opacity=.45+.55*Math.abs(P.prog);}});
  $('nfB').textContent=nb;$('nfR').textContent=nr;}
 else for(const t of[0,1]){const el=$(t?'scR':'scB');el.innerHTML=ents.filter(e=>e.kind==='struct'&&!e.def.aux&&e.team===t).map(e=>`<span style="background:${e.alive?TEAM[t].css:'#3a3a3a'};color:${e.alive?'#0d1117':'#888'};${e.alive?'':'text-decoration:line-through'}">${e.def.s}</span>`).join('');}
 const u=player;if(state==='cmd'){pruneSel();drawCmdUi();const near=nearestFlag(rts.x,rts.z);$('where').textContent=near?`${near.n} ${fmtKm(Math.hypot(near.pos.x-rts.x,near.pos.z-rts.z))}`:'';return;}
 if(u&&u.alive){const near=nearestFlag(u.pos.x,u.pos.z);$('where').textContent=near?`${near.n} ${fmtKm(Math.hypot(near.pos.x-u.pos.x,near.pos.z-u.pos.z))} · border ${borderKm(u.pos.x,u.pos.z)} km`:'';}
 if(u&&u.alive){const d=u.def;$('uname').textContent=u.in?'Riding in '+u.in.def.n:d.n;const hp=u.hp/d.hp;$('uhp').style.width=hp*100+'%';$('uhp').style.background=hp>.5?'#7fd36b':hp>.25?'#e6c24a':'#ff5546';
  const sp=Math.round((d.dom==='ground'||d.dom==='sea'?Math.abs(u.speed):u.vel.length())*3.6);let s=`<span>Speed <b>${sp}</b> km/h</span>`;
  if(d.cls==='air')s+=`<span>Alt <b>${Math.round(u.pos.y-Math.max(0,getH(u.pos.x,u.pos.z)))}</b> m</span><span>Flares <b>${u.flares}</b></span>`;
  if(d.dom==='jet')s+=`<span>Thr <b>${Math.round(u.throttle*100)}%</b></span>`;if(d.seats)s+=`<span>On board <b>${(u.cargo||[]).length}/${d.seats}</b></span>`;$('ustat').innerHTML=s;
  const keys=['LMB','RMB','E'];$('weap').innerHTML=d.w.map((k,i)=>{const w=W[k];const st=u.rel[i]>0?`reloading ${u.rel[i].toFixed(1)}s`:w.rel>0?`${u.ammo[i]}/${w.mag}`:u.cool[i]>0?u.cool[i].toFixed(1)+'s':'ready';
   return`<div class="wr"><kbd>${keys[i]}</kbd><span>${w.n}${w.lock?` <em>lock ${w.lock}</em>`:w.guide==='point'?' <em>guided to crosshair</em>':''}</span><em>${st}</em></div>`;}).join('');}
 $('abil').innerHTML=Object.keys(ABIL).map(k=>`<div class="ab ${abCd[k]>0?'cd':''}"><kbd>${k.toUpperCase()}</kbd> ${ABIL[k].n}<div>${abCd[k]>0?Math.ceil(abCd[k])+'s':'ready'}</div></div>`).join('');}
function placeMk(el,p,show){if(!show){el.classList.add('hide');return;}_a.copy(p).project(camera);if(_a.z>1){el.classList.add('hide');return;}el.classList.remove('hide');
 el.style.transform=`translate(${(_a.x*.5+.5)*innerWidth}px,${(-_a.y*.5+.5)*innerHeight}px)`;}
function updMarkers(){const u=player,ok=u&&u.alive&&state==='play'&&!shotCam;
 $('xh').style.display=ok?'':'none';
 if(ok&&lockCand){centerInto(lockCand,_c);placeMk($('lock'),_c,true);$('lock').classList.toggle('ok',lockOK);}else placeMk($('lock'),null,false);
 if(ok&&u.def.dom==='jet'){placeMk($('gunx'),_c.copy(u.pos).addScaledVector(u.fwd,600),true);}else placeMk($('gunx'),null,false);
 let imp=null;if(ok&&u.type==='bomber'){const p=u.pos.clone(),v=u.vel.clone();for(let i=0;i<500;i++){v.y-=9.8*.07;p.addScaledVector(v,.07);if(p.y<Math.max(getH(p.x,p.z),0)){imp=p;break;}}}
 placeMk($('imp'),imp,!!imp);
 updMissileMarks(ok);let w='';if(ok){if(outT>0)w=`OUT OF BOUNDS · turn back ${Math.ceil(10-outT)}`;else if(missileWarn>0)w='MISSILE INBOUND · press F for flares';else if(lockWarn>0)w='LOCK WARNING';else if(u.def.dom==='jet'&&u.pos.y-Math.max(0,getH(u.pos.x,u.pos.z))<90&&u.fwd.y<0)w='PULL UP';}
 $('warn').textContent=w;$('hit').classList.toggle('on',hitT>0);$('vig').style.opacity=dmgT;}
function updMissileMarks(ok){const u=player,inc=ok?projs.filter(p=>p.tgt===u):[],box=$('mw');
 while(box.children.length<inc.length){const d=document.createElement('div');d.className='mw';d.innerHTML='<svg viewBox="0 0 36 32"><path d="M18 3L33 29H3Z"/></svg><span></span>';box.appendChild(d);}
 for(let i=0;i<box.children.length;i++){const el=box.children[i];if(i>=inc.length){el.style.display='none';continue;}el.style.display='';const p=inc[i];
  _a.copy(p.pos).applyMatrix4(camera.matrixWorldInverse);const behind=_a.z>0;_c.copy(p.pos).project(camera);let x=_c.x,y=_c.y,rot=0;if(behind){x=-x;y=-y;if(Math.abs(x)+Math.abs(y)<1e-3)y=-1;}
  if(behind||Math.abs(x)>.92||Math.abs(y)>.86){const l=Math.max(Math.abs(x)/.92,Math.abs(y)/.86)||1;x/=l;y/=l;rot=Math.atan2(x,y);}
  el.style.transform=`translate(${(x*.5+.5)*innerWidth}px,${(-y*.5+.5)*innerHeight}px)`;el.firstChild.style.transform=rot?`rotate(${rot}rad)`:'';el.lastChild.textContent=fmtKm(p.pos.distanceTo(u.pos));}
 return inc;}
function rwr(dt){if(state!=='play'||paused||!player||!player.alive){return;}lockWarn=Math.max(0,lockWarn-dt);beepT-=dt;
 let near=1e9;for(const p of projs)if(p.tgt===player)near=Math.min(near,p.pos.distanceTo(player.pos));
 if(beepT>0)return;if(near<1e9){beep(near<400?2100:1700,.06,.12);beepT=clamp(near/1600,.07,.5);}else if(lockWarn>0){beep(950,.12,.08);beepT=.55;}}

// ================= maps: minimap, full map (M), deployment map =================
const mini=$('mini'),mg=mini.getContext('2d');
let miniSpan=10000,bigMap=false;               // metres shown across the minimap
const FULLSPAN=()=>Math.max(2*HX,2*HZ);
function drawMapView(g,Wd,cx,cz,span,o){
 const sc=Wd/span,X=x=>(x-cx)*sc+Wd/2,Y=z=>(z-cz)*sc+Wd/2,full=FULLSPAN(),on=(x,y,m)=>x>-m&&y>-m&&x<Wd+m&&y<Wd+m;
 g.fillStyle='#10181c';g.fillRect(0,0,Wd,Wd);
 g.drawImage(mapImg,X(-HX),Y(-HZ),full*sc,full*sc);
 if(span<60000&&LOCAL.img){const h=LOCAL.px*LOCAL.n/2;g.drawImage(LOCAL.img,X(LOCAL.x-h),Y(LOCAL.z-h),2*h*sc,2*h*sc);}
 const k=o.k||1;if(span<170000)drawRoads(g,X,Y,cx-span/2,cx+span/2,cz-span/2,cz+span/2,2,span<40000?1.6*k:k);
 for(const e of ents){if(e.kind!=='struct')continue;const x=X(e.pos.x),y=Y(e.pos.z);if(!on(x,y,8))continue;const r=(span>200000?3:4.5)*k*(e.def.aux?.5:1);if(e.def.aux&&span>60000)continue;g.fillStyle=e.alive?TEAM[e.team].css:'#444';g.fillRect(x-r,y-r,2*r,2*r);g.lineWidth=1;g.strokeStyle='#000';g.strokeRect(x-r,y-r,2*r,2*r);}
 for(const p of POINTS){const x=X(p.pos.x),y=Y(p.pos.z);if(!on(x,y,12))continue;g.beginPath();g.arc(x,y,6.5*k,0,7);g.fillStyle=p.owner===0?TEAM[0].css:p.owner===1?TEAM[1].css:'#ddd';g.fill();g.lineWidth=2;g.strokeStyle='#fff';g.stroke();}
 const sp=spotted[0];
 if(o.units)for(const e of live){if(e.kind!=='unit'||e.isPlayer)continue;if(e.team===1&&!sp.has(e))continue;const x=X(e.pos.x),y=Y(e.pos.z);if(!on(x,y,8))continue;const cm=state==='cmd';g.fillStyle=cm?(e.team?'#ff8f80':'#8fd0ff'):TEAM[e.team].css;g.strokeStyle='#000';g.lineWidth=cm?1.5:1;const r=(cm?(bigMap?3.4:3):span>200000?2:3)*k;
  g.beginPath();if(e.cls==='air'){g.moveTo(x,y-r*1.7);g.lineTo(x+r*1.4,y+r*1.3);g.lineTo(x-r*1.4,y+r*1.3);g.closePath();}else g.arc(x,y,e.cls==='ship'?r*1.7:r,0,7);g.fill();g.stroke();}
 for(const s of strikes){g.strokeStyle=TEAM[s.team].css;g.lineWidth=2;g.beginPath();g.arc(X(s.pt.x),Y(s.pt.z),58*sc+3,0,7);g.stroke();}
 const od=TS[0].order;if(o.units&&od&&od.t>0){const x=X(od.pt.x),y=Y(od.pt.z);g.strokeStyle='#fff';g.lineWidth=2;g.beginPath();g.moveTo(x-6,y-6);g.lineTo(x+6,y+6);g.moveTo(x+6,y-6);g.lineTo(x-6,y+6);g.stroke();}
 if(o.sel){const x=X(o.sel.x),y=Y(o.sel.z);g.strokeStyle='#ffd24a';g.lineWidth=3;g.beginPath();g.arc(x,y,12*k,0,7);g.stroke();}
 // names, skipping any that would overlap one already drawn
 if(o.names){const boxes=[],fs=Math.round(12*k);g.font=`600 ${fs}px "Saira Semi Condensed",sans-serif`;g.textAlign='left';g.textBaseline='middle';
  const lab=(n,x,z,css)=>{const px=X(x)+10*k,py=Y(z);if(!on(px,py,0))return;const w=g.measureText(n).width;
   for(const[bx,by]of[[px,py],[px-w-20*k,py],[px-w/2-10*k,py-14*k],[px-w/2-10*k,py+14*k]]){if(bx<0||bx+w>Wd||boxes.some(b=>bx<b[0]+b[2]&&bx+w>b[0]&&Math.abs(by-b[1])<fs))continue;boxes.push([bx,by,w]);g.lineWidth=3;g.strokeStyle='rgba(0,0,0,.8)';g.strokeText(n,bx,by);g.fillStyle=css;g.fillText(n,bx,by);return;}};
  // Commander mode: friendly / known enemy units around each place
  const cnt=(x,z)=>{if(state!=='cmd')return'';let a=0,b=0;for(const e of live){if(e.kind!=='unit'||e.def.dom!=='ground')continue;const dx=e.pos.x-x,dz=e.pos.z-z;if(dx*dx+dz*dz>9e6)continue;if(e.team===0)a++;else if(sp.has(e))b++;}return(a?'  ▲'+a:'')+(b?'  ▼'+b:'');};
  if(o.sel)lab(o.sel.n,o.sel.x,o.sel.z,'#ffd24a');
  for(const p of POINTS)if(!o.sel||p.n!==o.sel.n)lab(p.n+cnt(p.pos.x,p.pos.z),p.pos.x,p.pos.z,'#fff');
  for(const t of[0,1])for(const s of TS[t].sites)if(!o.sel||s.n!==o.sel.n)lab(s.n+cnt(s.x,s.z),s.x,s.z,t?'#ffb3ab':'#a9ceff');}
 if(o.me){const x=X(o.me.x),y=Y(o.me.z);g.save();g.translate(x,y);g.rotate(-camYaw+PI);g.fillStyle='#fff';g.strokeStyle='#000';g.lineWidth=1;g.beginPath();g.moveTo(0,-8*k);g.lineTo(6*k,7*k);g.lineTo(0,3*k);g.lineTo(-6*k,7*k);g.closePath();g.fill();g.stroke();g.restore();}
 return{sc,X,Y};}
function setBigMap(v){if(state==='cmd'&&v!==bigMap){if(v){rts.small=Object.assign({},rts.view);rts.view={cx:0,cz:0,span:FULLSPAN()};}else if(rts.small)rts.view=rts.small;}bigMap=v;mini.classList.toggle('big',v);mini.width=mini.height=v?1100:state==='cmd'?640:420;miniT=0;}
function drawMini(){const p=player&&player.alive?player.pos:camera.position;
 if(state==='cmd'){const v=rts.view;drawCmdMap(mg,...Object.values(drawMapView(mg,mini.width,v.cx,v.cz,v.span,{units:true,names:true,k:1.3})).slice(1),1.3);return;}
 if(bigMap){drawMapView(mg,mini.width,0,0,FULLSPAN(),{units:true,names:true,me:p,k:1.5});return;}
 if(miniSpan<60000)updLocalMap(p.x,p.z);
 drawMapView(mg,mini.width,p.x,p.z,miniSpan,{units:true,names:true,me:p,k:1.7});
 mg.font='600 20px "Saira Semi Condensed",sans-serif';mg.textAlign='left';mg.textBaseline='bottom';mg.lineWidth=4;mg.strokeStyle='rgba(0,0,0,.8)';const s=fmtKm(miniSpan)+' wide';mg.strokeText(s,8,414);mg.fillStyle='#fff';mg.fillText(s,8,414);}
// deployment map: wheel zooms, click picks a flag or base you hold
const smap=$('smap'),sg=smap.getContext('2d');let sview={cx:0,cz:0,span:0};
function drawSpawnMap(){if(!sview.span)sview.span=FULLSPAN();drawMapView(sg,smap.width,sview.cx,sview.cz,sview.span,{units:true,names:true,sel:spawnSel,k:1.5});}
function smapWorld(e){const r=smap.getBoundingClientRect(),u=(e.clientX-r.left)/r.width-.5,v=(e.clientY-r.top)/r.height-.5;return{x:sview.cx+u*sview.span,z:sview.cz+v*sview.span,mpp:sview.span/r.width};}
smap.addEventListener('click',e=>{const w=smapWorld(e);let b=null,bd=(22*w.mpp)**2;for(const p of spawnPoints(0)){const d=(p.x-w.x)**2+(p.z-w.z)**2;if(d<bd){bd=d;b=p;}}if(b){spawnSel=b;renderSpawn();}});
smap.addEventListener('wheel',e=>{e.preventDefault();const w=smapWorld(e),f=FULLSPAN(),n=clamp(sview.span*(e.deltaY>0?1.25:.8),f/12,f),q=n/sview.span;
 sview.cx=w.x+(sview.cx-w.x)*q;sview.cz=w.z+(sview.cz-w.z)*q;sview.span=n;const m=(f-n)/2;sview.cx=clamp(sview.cx,-m,m);sview.cz=clamp(sview.cz,-m,m);drawSpawnMap();},{passive:false});

// draw only what is close enough to see
function updVisibility(){const c=camera.position,sp=spotted[0];
 for(const e of ents){if(e.gone)continue;if(e.in){e.mesh.visible=false;if(e.marker)e.marker.visible=false;continue;}const d=e.pos.distanceTo(c),v=state==='cmd'?20000:e.kind==='struct'?VIS.struct:VIS[e.def.dom];e.mesh.visible=d<v;
  if(e.marker&&state==='cmd'){const s=rts.sel.has(e);e.marker.material.color.setHex(s?0xffe27a:0xffffff);e.marker.scale.setScalar(s?.026:.016);}
  if(e.marker)e.marker.visible=state!=='menu'&&d<(state==='cmd'?60000:e.cls==='air'?15000:e.kind==='struct'?12000:8000)&&(e.team===0||sp.has(e));}
 for(const P of POINTS){const d=P.pos.distanceTo(c);P.lab.visible=state!=='menu'&&d<25000&&d>60;P.ring.visible=P.flag.visible=d<8000;}}
