'use strict';
// ================= Commander mode =================
// You run one side from above while an AI commander runs the other. state==='cmd' while commanding, 'play' while you
// control one unit yourself. auto: 0 strict (units wait for orders), 1 balanced, 2 free (your AI commander fills the gaps).
const rts={x:0,z:0,y:0,d:900,yaw:0,pitch:-.8,speed:1,sel:new Set(),armed:null,auto:1,reinf:true,groups:{},view:{cx:0,cz:0,span:60000},drag:null,ui:0};
const autoOf=t=>t===0&&S.role==='command'&&!demo?rts.auto:2;
const AUTON=[['Strict','Units only do what you order. Without orders they hold and defend themselves.'],['Balanced','Units follow your orders first, then act on their own when finished or badly damaged.'],['Free','Your AI commander runs the war and its strikes. Your orders still come first.']];

function enterCmd(first){state='cmd';player=null;rts.armed=null;$('spawn').classList.add('hide');$('dead').classList.add('hide');$('hud').classList.add('cmd');
 if(first){rts.sel.clear();rts.groups={};rts.speed=1;let P=POINTS[0],bn=-1;for(const p of POINTS){if(p.owner!==0)continue;let n=0;for(const e of live)if(selectable(e)&&e.pos.distanceToSquared(p.pos)<9e6)n++;if(n>bn){bn=n;P=p;}}rts.yaw=faceEnemy(0,P.pos.x,P.pos.z);lookAtPt(P.pos.x,P.pos.z,600);rts.view={cx:P.pos.x,cz:P.pos.z,span:90000};}
 if(document.pointerLockElement)document.exitPointerLock();setBigMap(false);drawCmdUi();}
function leaveCmd(){$('hud').classList.remove('cmd');$('selbox').style.display='none';rts.drag=null;}
function lookAtPt(x,z,d){rts.x=clamp(x,-HX+200,HX-200);rts.z=clamp(z,-HZ+200,HZ-200);if(d)rts.d=d;rts.y=Math.max(0,getH(rts.x,rts.z));{const v=rts.view,h=v.span*.45;if(Math.abs(rts.x-v.cx)>h||Math.abs(rts.z-v.cz)>h){v.cx=rts.x;v.cz=rts.z;clampView();}}cmdCamera(0);warmTerrain(camera.position.x,camera.position.y,camera.position.z,60);}
function cmdCamera(dt){const sh=K.ShiftLeft?2.6:1,v=rts.d*1.1*sh*dt;let f=(K.KeyW||K.ArrowUp?1:0)-(K.KeyS||K.ArrowDown?1:0),r=(K.KeyD||K.ArrowRight?1:0)-(K.KeyA||K.ArrowLeft?1:0);if(K.ControlLeft)f=r=0;
 rts.yaw+=((K.KeyQ?1:0)-(K.KeyE?1:0))*1.4*dt;const s=Math.sin(rts.yaw),c=Math.cos(rts.yaw);
 rts.x=clamp(rts.x+(s*f-c*r)*v,-HX+200,HX-200);rts.z=clamp(rts.z+(c*f+s*r)*v,-HZ+200,HZ-200);
 const g=Math.max(0,getH(rts.x,rts.z));rts.y=dt?lerp(rts.y,g,Math.min(1,dt*4)):g;const cp=Math.cos(rts.pitch),sp=Math.sin(rts.pitch);
 camera.position.set(rts.x-s*cp*rts.d,rts.y-sp*rts.d,rts.z-c*cp*rts.d);const h=Math.max(0,getH(camera.position.x,camera.position.z))+8;if(camera.position.y<h)camera.position.y=h;
 camDir.set(rts.x-camera.position.x,rts.y-camera.position.y,rts.z-camera.position.z).normalize();}

// ---- selection ----
const selectable=e=>e.kind==='unit'&&e.team===0&&e.alive&&!e.in;
function setSel(L,add){if(!add)rts.sel.clear();for(const e of L)rts.sel.add(e);drawCmdUi();}
function pruneSel(){let ch=false;for(const e of rts.sel)if(!selectable(e)){rts.sel.delete(e);ch=true;}if(ch)drawCmdUi();}
function screenOf(e,o){centerInto(e,o).project(camera);return o.z<1;}
function pickAt(px,py,f){let b=null,bd=26*26;const o=new V3();for(const e of live){if(!f(e)||!screenOf(e,o))continue;const x=(o.x*.5+.5)*innerWidth-px,y=(-o.y*.5+.5)*innerHeight-py,d=x*x+y*y;if(d<bd){bd=d;b=e;}}return b;}
function rayAt(px,py){const d=new V3(px/innerWidth*2-1,-(py/innerHeight*2-1),.5).unproject(camera).sub(camera.position).normalize(),t=groundRay(camera.position,d,90000);return t===null?null:camera.position.clone().addScaledVector(d,t);}
function inView(e){const v=rts.view,h=v.span/2;return Math.abs(e.pos.x-v.cx)<h&&Math.abs(e.pos.z-v.cz)<h;}

// ---- orders ----
function giveOrder(pt,tgt){const L=[...rts.sel].filter(selectable);if(!L.length)return 0;let n=0,i=0,dry=0;const side=Math.ceil(Math.sqrt(L.length));
 for(const u of L){let p=pt.clone();const gap=u.def.dom==='ground'?16:u.def.dom==='sea'?500:70;if(!tgt&&L.length>1){p.x+=(i%side-(side-1)/2)*gap;p.z+=(Math.floor(i/side)-(side-1)/2)*gap;}i++;
  if(u.def.dom==='sea'&&!tgt&&getH(p.x,p.z)>-8){const s=nearestSea(p.x,p.z);if(!s)continue;p=new V3(s.x,0,s.z);}
  if(u.def.dom==='ground'&&!tgt&&(getH(p.x,p.z)<.4||!inBounds(p.x,p.z))){dry++;continue;}
  p.y=Math.max(0,getH(p.x,p.z));u.ai.ord={pt:p,tgt:tgt||null,done:0};u.ai.rtb=false;u.ai.lk=0;aiPickGoal(u);u.ai.gt=30;n++;}
 if(!n)showMsg(dry?'Ground units cannot go there':'No unit can take that order','#ffb0a8');
 else orderFx(pt,tgt?0xff5546:0x9df59d);drawCmdUi();return n;}
function orderFx(pt,col){const r=new THREE.Mesh(new THREE.RingGeometry(.8,1,40).rotateX(-PI/2),new THREE.MeshBasicMaterial({color:col,transparent:true,depthTest:false}));r.position.set(pt.x,Math.max(0,getH(pt.x,pt.z))+1,pt.z);r.renderOrder=8;const t0=performance.now(),s=rts.d*.05;scene.add(r);
 const f=()=>{const t=(performance.now()-t0)/600;if(t>=1){scene.remove(r);r.geometry.dispose();r.material.dispose();return;}r.scale.setScalar(s*(1.4-t));r.material.opacity=1-t;requestAnimationFrame(f);};f();}
function ordHold(){for(const u of rts.sel){u.ai.ord={pt:u.pos.clone(),tgt:null,done:0};aiPickGoal(u);}showMsg('Holding position','#eef2ea');drawCmdUi();}
function ordRelease(){for(const u of rts.sel){u.ai.ord=null;aiPickGoal(u);}showMsg('Units decide for themselves','#eef2ea');drawCmdUi();}
function ordHome(){for(const u of rts.sel){const b=homeBase(u);if(b){u.ai.ord={pt:repairPt(u,b),tgt:null,ret:true,done:0};aiPickGoal(u);}}showMsg('Returning to base','#eef2ea');drawCmdUi();}
function ordUnload(){let n=0,hi=0;for(const u of rts.sel)if(u.cargo&&u.cargo.length){if(canUnload(u))n+=unloadAll(u);else hi++;}showMsg(n?n+' soldiers dismounted':hi?'Helicopters unload where you send them':'No passengers in the selection',n?'#a8d0ff':'#ffb0a8');drawCmdUi();}
function repairPt(u,b){if(u.def.dom==='sea'){const p=nearestSt(u.team,'port',u.pos);if(p&&p.shipPt)return new V3(p.shipPt.x,0,p.shipPt.z);}
 const s=b.structs.find(e=>e.alive&&!e.def.aux&&e.type!=='radar'&&e.type!=='sam')||b.structs.find(e=>e.alive)||b,x=(s.pos?s.pos.x:s.x)+rand(-60,60),z=(s.pos?s.pos.z:s.z)+rand(60,90);return new V3(x,Math.max(0,getH(x,z)),z);}

// ---- units thinking for themselves (both sides in Commander mode) ----
function unitThink(u){if(!useSupply())return;const a=u.ai,o=a.ord,au=autoOf(u.team);
 if(o&&o.tgt&&!o.tgt.alive){a.ord=null;rethink(u);}
 else if(o&&!o.tgt){const near=u.def.dom==='ground'?60:u.def.dom==='sea'?700:u.def.dom==='heli'?250:900;if(!o.done&&Math.hypot(o.pt.x-u.pos.x,o.pt.z-u.pos.z)<near)o.done=matchT;
  if(o.ret&&u.hp>=u.def.hp*.95&&o.done){a.ord=o.prev||null;rethink(u);}
  else if(o.done&&!o.ret&&au&&matchT-o.done>(au===2?25:120)){a.ord=null;rethink(u);}}
 // pull back to repair
 if(au&&u.type!=='inf'&&u.def.dom!=='jet'&&u.hp<u.def.hp*.35&&!(a.ord&&a.ord.ret)&&!a.noRet){const b=homeBase(u);if(b){const far=Math.hypot(b.x-u.pos.x,b.z-u.pos.z);if(far>45000&&u.def.dom==='ground'){a.noRet=true;return;}
   a.ord={pt:repairPt(u,b),tgt:null,ret:true,done:0,prev:a.ord&&!a.ord.ret?a.ord:null};aiPickGoal(u);
   if(u.team===0&&state==='cmd')feedText(`<span style="color:${TEAM[0].css}">${u.def.n}</span> badly damaged, pulling back to ${b.n}`);}}}

// ---- strategist: both sides choose which flags to concentrate on ----
function updStrategy(t){const T=TS[t];if(!POINTS.length)return;const pw=(P,tm,r)=>{let n=0;for(const e of live)if(e.kind==='unit'&&e.team===tm&&e.def.dom!=='sea'){const dx=e.pos.x-P.pos.x,dz=e.pos.z-P.pos.z;if(dx*dx+dz*dz<r*r)n+=COST[e.type];}return n;};
 const own=POINTS.filter(p=>p.owner===t),L=[];T.defend=own.filter(P=>pw(P,1-t,4000)>1.5*Math.max(1,pw(P,t,2500)*.6));
 for(const P of POINTS){if(P.owner===t)continue;let dm=1e9;for(const q of own)dm=Math.min(dm,q.pos.distanceTo(P.pos));for(const s of T.sites)dm=Math.min(dm,Math.hypot(s.x-P.pos.x,s.z-P.pos.z));
  L.push([dm/9000+pw(P,1-t,7000)*.16-pw(P,t,14000)*.1-(P.owner<0?1.2:0)+rand(0,1.2),P]);}
 L.sort((a,b)=>a[0]-b[0]);const n=clamp(Math.round(teamCap(t)/22),2,6),old=T.focus||[];T.focus=L.slice(0,n).map(x=>x[1]);
 if(t===0&&state==='cmd'&&rts.auto===2)for(const P of T.focus)if(!old.includes(P)&&P.n!==T.said){T.said=P.n;feedText(`<span style="color:${TEAM[0].css}">Your AI commander</span> is moving on ${P.n}`);break;}}

// ---- strikes and reinforcements ----
function cmdArm(k){if(k==='x'){useAbility('x');rts.armed=null;}else if(abCd[k]>0)showMsg(`${ABIL[k].n} ready in ${Math.ceil(abCd[k])} s`,'#ffb0a8');else{rts.armed=rts.armed===k?null:k;if(rts.armed)showMsg('Click the target on the map or the ground','#a8d0ff');}drawCmdUi();}
function cmdBuy(ty){if(!avail(0,ty)){showMsg('No '+strDef(0,NEED[ty]).n.toLowerCase()+' left to supply it','#ffb0a8');return;}if(teamCount(0)>=teamCap(0)*1.25){showMsg('Unit limit reached','#ffb0a8');return;}
 if(TS[0].sup<COST[ty]){showMsg(`Needs ${COST[ty]} supply`,'#ffb0a8');return;}
 let b=null,bd=1e18;for(const s of spawnPoints(0)){const d=(s.x-rts.x)**2+(s.z-rts.z)**2;if(d<bd){bd=d;b=s;}}
 const r=spawnPos(ty,0,b);if(!r){showMsg('No place to deploy it','#ffb0a8');return;}pay(0,ty);const u=makeUnit(ty,0,r.p,r.yaw,false);if(u.def.seats)loadSquad(u,squadSize(ty));setSel([u],K.ShiftLeft);
 showMsg(`${u.def.n} deployed at ${b&&u.def.dom!=='jet'&&ty!=='ship'?b.n:(nearestSt(0,NEED[ty],r.p)||{site:{n:'base'}}).site.n}`,'#eef2ea');}
// take direct control of one unit, J gives it back
function possess(u){if(!u||!selectable(u))return;leaveCmd();endShotCam();player=u;u.isPlayer=true;if(u.marker){scene.remove(u.marker);u.marker=null;}state='play';camYaw=u.yaw;camPitch=u.def.dom==='jet'?-.05:-.12;zoom=1;lockCand=null;lockT=0;outT=0;miniSpan=u.def.cls==='air'||u.type==='ship'?40000:10000;setBigMap(false);
 u.ai.ord=null;warmTerrain(u.pos.x,u.pos.y+20,u.pos.z,80);initAudio();lockPtr();showMsg(u.def.n+' · J returns to command','#eef2ea');}
function unpossess(){const u=player;if(!u)return;endShotCam();u.isPlayer=false;u.ai.ord=null;u.ai.goal=null;u.ai.tgt=null;if(u.alive){makeMarker(u);lookAtPt(u.pos.x,u.pos.z,Math.max(rts.d,500));}enterCmd(false);if(u.alive&&!u.in)setSel([u]);}

// ---- panel ----
function drawCmdUi(){if(state!=='cmd')return;const L=[...rts.sel],by={};for(const u of L)by[u.type]=(by[u.type]||0)+1;
 let h;if(!L.length)h='<p class="dimt">Nothing selected. Drag a box or click a unit, on the ground or on the map. Right-click gives orders.</p>';
 else if(L.length===1){const u=L[0],o=u.ai.ord;h=`<h3>${u.def.n}</h3><div class="bar"><b style="width:${u.hp/u.def.hp*100}%"></b></div><p class="dimt">${o?(o.ret?'Returning to base':o.tgt?'Attacking '+o.tgt.def.n:o.done?'Holding':'Moving, '+fmtKm(Math.hypot(o.pt.x-u.pos.x,o.pt.z-u.pos.z))+' to go'):rts.auto?'Acting on its own':'Waiting for orders'}${u.cargo&&u.cargo.length?` · ${u.cargo.length} on board`:''}</p>`;}
 else h=`<h3>${L.length} units</h3><p class="dimt">${ORDER.filter(t=>by[t]).map(t=>`${by[t]} ${unitDef(0,t).n}`).join(' · ')}</p>`;
 if(L.length)h+=`<div class="cb"><button data-o="hold"><kbd>H</kbd> Hold</button><button data-o="rel"><kbd>R</kbd> Act freely</button><button data-o="home"><kbd>B</kbd> Return to base</button><button data-o="unl"><kbd>G</kbd> Unload</button>${L.length===1?'<button data-o="pos"><kbd>↵</kbd> Take control</button>':''}</div>`;
 $('cselb').innerHTML=h;
 const cnt={};let tot=0;for(const e of live)if(selectable(e)){cnt[e.type]=(cnt[e.type]||0)+1;tot++;}
 $('ctypes').innerHTML=`<button data-t="*">All ${tot}</button>`+ORDER.filter(t=>cnt[t]).map(t=>`<button data-t="${t}" title="Select every ${unitDef(0,t).n} in the map view">${SHORT[t]} ${cnt[t]}</button>`).join('');
 $('csup').innerHTML=`Supply <b>${Math.floor(TS[0].sup||0)}</b> · units <b>${teamCount(0)}</b>/${teamCap(0)}`;
 $('cbuy').innerHTML=ORDER.map(t=>`<button data-b="${t}" ${avail(0,t)&&TS[0].sup>=COST[t]?'':'class="off"'}>${unitDef(0,t).n}<em>${COST[t]}</em></button>`).join('');
 $('cauto').innerHTML=AUTON.map((a,i)=>`<button data-a="${i}" class="${rts.auto===i?'on':''}" title="${a[1]}">${a[0]}</button>`).join('');$('cautod').textContent=AUTON[rts.auto][1];
 $('cmisc').innerHTML=`<button data-m="reinf" class="${rts.reinf?'on':''}">Auto-reinforce</button>${[1,2,4].map(s=>`<button data-m="s${s}" class="${rts.speed===s?'on':''}">${s}×</button>`).join('')}`;
 $('cstr').innerHTML=['z','x','v'].map(k=>`<button data-k="${k}" class="${rts.armed===k?'on':abCd[k]>0?'off':''}"><kbd>${k.toUpperCase()}</kbd> ${ABIL[k].n}${abCd[k]>0?' '+Math.ceil(abCd[k])+'s':''}</button>`).join('');}
const SHORT={inf:'Infantry',tank:'Tanks',spg:'Artillery',aa:'Air defense',mlrs:'Rockets',hmv:'Trucks',uh60:'Transport heli',heli:'Attack heli',jet:'Fighters',bomber:'Bombers',ship:'Ships'};
function cmdDo(o){if(o==='pos'){if(rts.sel.size===1)possess([...rts.sel][0]);return;}({hold:ordHold,rel:ordRelease,home:ordHome,unl:ordUnload})[o]();}
$('cmd').addEventListener('mousedown',e=>e.stopPropagation());
$('cmd').addEventListener('click',e=>{const b=e.target.closest('button');if(!b||state!=='cmd')return;const d=b.dataset;b.blur();
 if(d.o)cmdDo(d.o);else if(d.b)cmdBuy(d.b);else if(d.k)cmdArm(d.k);else if(d.a){rts.auto=+d.a;for(const u of live)if(selectable(u)&&!u.ai.ord)rethink(u);drawCmdUi();}
 else if(d.m){if(d.m==='reinf')rts.reinf=!rts.reinf;else rts.speed=+d.m.slice(1);drawCmdUi();}
 else if(d.t)setSel(live.filter(u=>selectable(u)&&(d.t==='*'||u.type===d.t)&&inView(u)),e.shiftKey);});

// ---- mouse: 3D view and tactical map ----
function mapWorld(e){const r=mini.getBoundingClientRect(),v=rts.view;return{x:v.cx+((e.clientX-r.left)/r.width-.5)*v.span,z:v.cz+((e.clientY-r.top)/r.height-.5)*v.span,mpp:v.span/r.width};}
function cmdClick(pt,tgt,e){if(rts.armed&&pt){const k=rts.armed;rts.armed=null;aimPt.copy(pt);aimPt.y=Math.max(0,getH(pt.x,pt.z));useAbility(k);drawCmdUi();return true;}return false;}
renderer.domElement.addEventListener('mousedown',e=>{if(state!=='cmd'||paused||shotCam)return;if(e.button===0)rts.drag={x:e.clientX,y:e.clientY,on:'view'};else if(e.button===1){e.preventDefault();rts.drag={rot:true};}
 else if(e.button===2){const t=pickAt(e.clientX,e.clientY,u=>u.team===1&&(u.kind==='struct'||spotted[0].has(u)));if(t)giveOrder(t.pos.clone(),t);else{const p=rayAt(e.clientX,e.clientY);if(p)giveOrder(p,null);}}});
mini.addEventListener('mousedown',e=>{if(state!=='cmd'||paused)return;e.stopPropagation();const w=mapWorld(e);
 if(e.button===0)rts.drag={x:e.clientX,y:e.clientY,on:'map',w};else if(e.button===1){e.preventDefault();rts.drag={pan:true};}
 else if(e.button===2){let t=null,bd=(9*w.mpp)**2;for(const u of live){if(u.team!==1||!(u.kind==='struct'||spotted[0].has(u)))continue;const d=(u.pos.x-w.x)**2+(u.pos.z-w.z)**2;if(d<bd){bd=d;t=u;}}giveOrder(t?t.pos.clone():new V3(w.x,0,w.z),t);}});
addEventListener('mousemove',e=>{const D=rts.drag;if(state!=='cmd'||!D)return;if(D.rot){rts.yaw-=e.movementX*.005;rts.pitch=clamp(rts.pitch-e.movementY*.004,-1.45,-.18);return;}
 if(D.pan){const r=mini.getBoundingClientRect(),v=rts.view;v.cx-=e.movementX/r.width*v.span;v.cz-=e.movementY/r.height*v.span;clampView();miniT=0;return;}
 const w=Math.abs(e.clientX-D.x),h=Math.abs(e.clientY-D.y);if(w+h>8)D.box=true;if(D.box){const b=$('selbox').style;b.display='block';b.left=Math.min(D.x,e.clientX)+'px';b.top=Math.min(D.y,e.clientY)+'px';b.width=w+'px';b.height=h+'px';}});
addEventListener('mouseup',e=>{const D=rts.drag;rts.drag=null;if(state!=='cmd'||!D||e.button!==0||!D.on)return;$('selbox').style.display='none';const o=new V3(),add=e.shiftKey;
 if(D.on==='map'){const w=mapWorld(e);if(!D.box){if(cmdClick(new V3(w.x,0,w.z)))return;let b=null,bd=(9*w.mpp)**2;for(const u of live){if(!selectable(u))continue;const d=(u.pos.x-w.x)**2+(u.pos.z-w.z)**2;if(d<bd){bd=d;b=u;}}if(b)setSel([b],add);else lookAtPt(w.x,w.z);return;}
  const x0=Math.min(w.x,D.w.x),x1=Math.max(w.x,D.w.x),z0=Math.min(w.z,D.w.z),z1=Math.max(w.z,D.w.z);setSel(live.filter(u=>selectable(u)&&u.pos.x>=x0&&u.pos.x<=x1&&u.pos.z>=z0&&u.pos.z<=z1),add);return;}
 if(!D.box){if(rts.armed){const p=rayAt(e.clientX,e.clientY);if(p)cmdClick(p);return;}const u=pickAt(e.clientX,e.clientY,selectable);setSel(u?[u]:[],add);return;}
 const x0=Math.min(D.x,e.clientX),x1=Math.max(D.x,e.clientX),y0=Math.min(D.y,e.clientY),y1=Math.max(D.y,e.clientY);
 setSel(live.filter(u=>{if(!selectable(u)||u.pos.distanceTo(camera.position)>Math.max(6000,rts.d*5)||!screenOf(u,o))return false;const x=(o.x*.5+.5)*innerWidth,y=(-o.y*.5+.5)*innerHeight;return x>=x0&&x<=x1&&y>=y0&&y<=y1;}),add);});
function clampView(){const v=rts.view,f=FULLSPAN(),m=Math.max(0,(f-v.span)/2);v.cx=clamp(v.cx,-m,m);v.cz=clamp(v.cz,-m,m);}
mini.addEventListener('wheel',e=>{if(state!=='cmd')return;e.preventDefault();e.stopPropagation();const w=mapWorld(e),v=rts.view,n=clamp(v.span*(e.deltaY>0?1.25:.8),4000,FULLSPAN()),q=n/v.span;v.cx=w.x+(v.cx-w.x)*q;v.cz=w.z+(v.cz-w.z)*q;v.span=n;clampView();miniT=0;},{passive:false});
renderer.domElement.addEventListener('wheel',e=>{if(state==='cmd'&&!shotCam)rts.d=clamp(rts.d*(e.deltaY>0?1.18:.85),40,26000);},{passive:true});
function cmdKey(e){const c=e.code;
 if(c==='Escape'){if(rts.armed){rts.armed=null;drawCmdUi();}else if(bigMap)setBigMap(false);else{paused=true;$('pause').classList.remove('hide');}return;}
 const n=/^Digit([1-9])$/.exec(c);if(n){e.preventDefault();if(e.ctrlKey){rts.groups[n[1]]=[...rts.sel];showMsg(`Group ${n[1]}: ${rts.sel.size} units`,'#eef2ea');}else{const g=(rts.groups[n[1]]||[]).filter(selectable);if(g.length){setSel(g,e.shiftKey);if(matchT-(rts.gk||-9)<.5&&rts.gn===n[1])lookAtPt(g[0].pos.x,g[0].pos.z);rts.gk=matchT;rts.gn=n[1];}}return;}
 if(e.ctrlKey)return;
 const k={KeyZ:'z',KeyX:'x',KeyV:'v'}[c];if(k)return cmdArm(k);
 if(c==='KeyM')setBigMap(!bigMap);else if(c==='KeyF'&&rts.sel.size){const u=[...rts.sel][0];lookAtPt(u.pos.x,u.pos.z);}
 else if(c==='Equal'||c==='NumpadAdd'){rts.speed=Math.min(4,rts.speed*2);drawCmdUi();}else if(c==='Minus'||c==='NumpadSubtract'){rts.speed=Math.max(1,rts.speed/2);drawCmdUi();}
 else if(c==='KeyN')muted=!muted;
 else if(rts.sel.size){if(c==='KeyH')ordHold();else if(c==='KeyR')ordRelease();else if(c==='KeyB')ordHome();else if(c==='KeyG')ordUnload();else if(c==='Enter'&&rts.sel.size===1){e.preventDefault();possess([...rts.sel][0]);}}}
// drawn on top of the tactical map
function drawCmdMap(g,X,Y,k){g.lineWidth=1.4*k;for(const u of rts.sel){const x=X(u.pos.x),y=Y(u.pos.z),o=u.ai.ord;if(o&&!o.done){const q=o.tgt?o.tgt.pos:o.pt;g.strokeStyle=o.tgt?'rgba(255,110,90,.75)':'rgba(157,245,157,.6)';g.beginPath();g.moveTo(x,y);g.lineTo(X(q.x),Y(q.z));g.stroke();}
  g.strokeStyle='#ffe27a';g.beginPath();g.arc(x,y,6.5*k,0,7);g.stroke();}
 g.save();g.translate(X(rts.x),Y(rts.z));g.rotate(-rts.yaw+PI);g.strokeStyle='#fff';g.lineWidth=1.6*k;g.beginPath();g.moveTo(-9*k,-10*k);g.lineTo(0,3*k);g.lineTo(9*k,-10*k);g.stroke();g.restore();}
