'use strict';
// ================= armoured carriers and small radars =================
// Used by the Godot version only. Modern 8 x 8 carriers (`DETAIL.<faction>.apc`) and the small radar that only warns: on a mast of its own
// (`DETAIL.<faction>.rds`) or as a set of panels on a vehicle or gun (`liPanels`). Shared vehicle parts (`gv...`) are in detail_ground.js.
// ---------------- the carrier as a unit: merged with the drones' tables, so the Electron game never sees it ----------------
W.a72=Object.assign({},W.m2,{n:'30mm 2A72 cannon',dmg:Math.round(W.m2.dmg*2.2),rof:W.m2.rof*2,mag:60,rng:1900});
// anti-tank missiles of the modern carriers: Javelin on the remote weapon station (CROWS-J), HJ-73C on the turret, Kornet in a box beside the turret
Object.assign(W,{jav_v:Object.assign({},W.jav,{n:'Javelin (CROWS-J)',rel:16,look:'jav'}),hj73:{n:'HJ-73C missile',k:'missile',dmg:750,dt:'at',splash:6,spd:220,rof:1,mag:1,rel:16,rng:3000,lock:'ground',lockT:1.3,turn:1.8,snd:'launch',look:'hj8'},korn_v:Object.assign({},W.kornet,{n:'9M133 Kornet',mag:2,rof:4,rel:26,rng:4500,look:'kornet'})});
DR.ORDER.unshift('apc');DR.MIX.apc=.045;DR.NEED.apc='depot';DR.COST.apc=4;
DR.def.apc={n:'Armoured Carrier',role:'Carries 8 soldiers, machine gun and anti-tank missile',cls:'armor',hp:600,spd:26,turn:1.1,r:4,cy:1.6,dom:'ground',w:['m2','jav_v'],seats:8,wheels:1,camD:15,camH:5.5};
Object.assign(DR.u.us,{apc:{n:'M1126 Stryker'}});Object.assign(DR.u.cn,{apc:{n:'Type 08 Carrier',w:['qjz','hj73']}});Object.assign(DR.u.ru,{apc:{n:'BTR-82A',role:'Carries 8 soldiers, 30mm cannon and Kornet missiles',w:['a72','korn_v'],hp:560}});
BUILD_DR.apc=t=>{const P=pal(t),g=grp();bx(g,2.7,1.2,6.7,P.body,0,1.4,0);wheels(g,1.13,[-1.95,-.75,1,2.2],.55);const tu=grp(g,0,2.1,.3),pv=grp(tu,0,.5,0);bx(tu,.9,.4,.9,P.dark,0,.2,0);cy(pv,.05,.05,1.4,BLK,0,0,.7,PI/2);bx(g,.8,.05,.8,P.acc,0,2.03,-2);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,1.5)],maxE:.9};};
// ---------------- small radar ----------------
// flat panels that look in every direction around a post of height h, k = size
function liPanels(c,p,x,y,z,f,h=.35,k=1){const{hi,mt,dk,un}=c,q=grp(p,x,y,z),wh=dm('plain',f==='us'?0xa39b7f:f==='cn'?0x8b9483:0x7f8a72),n=f==='us'?4:f==='cn'?3:4;
 cyl(q,.045*k,.04*k,h,mt,0,h/2,0,'y',hi?10:5);const w=f==='ru'?.34:.42,H=f==='cn'?.5:.36;
 for(let i=0;i<n;i++){const a=grp(q,0,h+H*k*.45,0);a.rotation.y=(i+.5)/n*Math.PI*2;const b=grp(a,0,0,(n===3?.17:.24)*k);b.rotation.x=-.16;gvBig(c,b,w*k,H*k,.075*k,wh,0,0,0,.014);
  if(hi){cbox(b,w*k*.86,H*k*.84,.012,dk,0,0,.04*k,.004);if(f==='ru')for(let j=0;j<4;j++)box(b,w*k*.8,.01,.01,wh,0,(j-1.5)*H*k*.2,.05*k);for(let j=0;j<4;j++)box(b,.012,H*k*.7,.04*k,un,(j-1.5)*w*k*.2,0,-.05*k);}}
 if(hi){cyl(q,.11*k,.13*k,.05*k,mt,0,h,0,'y',14);cyl(q,.05*k,.05*k,.16*k,un,0,h+H*k+.02,0,'y',10);cyl(q,.03*k,.012*k,.05*k,dm('glass',0xa8641c),0,h+H*k+.12*k,0,'y',8);}return q;}
// launch tubes beside the gun: n of them, L long, r thick, on a bracket. Returns the muzzle of the outer one
function liTubes(c,p,x,y,z,n,L,r,m){const{hi,mt,dk}=c;box(p,.05,.1,.3,mt,x-Math.sign(x)*(r+.05),y,z);for(let k=0;k<n;k++){const X=x+Math.sign(x)*k*r*2.25;cyl(p,r,r,L,m,X,y,z,'z',hi?18:6);if(hi){for(const e of[-1,1])cyl(p,r*1.14,r*1.14,.07,dk,X,y,z+e*(L/2-.05),'z',18);cyl(p,r*.82,r*.82,.02,mt,X,y,z+L/2+.002,'z',16);}}
 return mz(p,x+Math.sign(x)*(n-1)*r*2.25,y,z+L/2+.05);}
for(const f of['us','cn','ru']){
 DETAIL[f].rset=(t,lo)=>{const c=gv(t,lo,1);liPanels(c,c.g,0,-.03,0,f,.26,1);return{g:c.root,dust:.4};};
 DETAIL[f].rds=(t,lo)=>{const c=gv(t,lo,1),{g,hi,pt,tm,mt,dk,un,cv2}=c,H=3.6;
  if(hi)cyl(g,1.5,1.6,.06,dm('plain',0x6f6a55),0,.01,0,'y',26);cyl(g,.075,.055,H,mt,0,H/2,0,'y',hi?14:6);cyl(g,.2,.2,.08,un,0,.06,0,'y',hi?14:6);
  for(let i=0;i<3;i++){const a=i/3*Math.PI*2+.5,l=grp(g,0,0,0);l.rotation.y=a;const b=cyl(l,.03,.03,1.5,mt,0,.62,.45,'y',hi?8:4);b.rotation.x=-.72;if(hi){cyl(l,.14,.16,.04,un,0,.05,.95,'y',12);cbox(l,.3,.16,.22,cv2,0,.12,1.12,.05);cyl(l,.012,.012,2.6,dk,0,1.25,.62,'y',4).rotation.x=-.5;}}
  // power box with a solar panel, the side's colour on it
  gvBig(c,g,.75,.55,.5,pt,.95,.32,-.55,.03);cbox(g,.5,.24,.02,tm,.95,.36,-.29,.004);const s=grp(g,.95,.86,-.6);s.rotation.x=-.5;box(s,1.0,.03,.6,dm('glass',0x14202e),0,0,0);
  if(hi){for(let k=0;k<4;k++)box(s,.012,.035,.6,dm('metal',0x9aa0a0),-.375+k*.25,.002,0);for(const e of[-.35,.35])cyl(g,.015,.015,.3,mt,.95+e,.7,-.6,'y',5);cyl(g,.018,.018,.9,dk,.5,.05,-.3,'x',5);cbox(g,.26,.4,.16,cv2,0,1.5,.12,.02);box(g,.04,.05,.01,dm('glass',0x2f7a3a),.06,1.62,.205);}
  liPanels(c,g,0,H-.05,0,f,.2,1.5);
  // small camera under the panels: shows what the radar found
  const b=grp(g,.0,H-.35,.2);cbox(b,.16,.05,.24,mt,0,.12,-.05,.01);const e=new THREE.Mesh(new THREE.SphereGeometry(.11,hi?14:6,hi?10:4),un);b.add(e);if(hi)cyl(b,.05,.05,.03,c.gl,0,0,.1,'z',12);
  return{g:c.root};};}
// ---------------- carriers ----------------
// gun on the roof that turns and points: [turret, pivot]
function liGun(c,x,y,z,o={}){const{g,hi,pt,mt,gl,cv2}=c,tu=grp(g,x,y,z);cyl(tu,.3,.34,.1,pt,0,.05,0,'y',c.S);cyl(tu,.13,.16,.2,mt,0,.18,0,'y',hi?14:6);for(const s of[-1,1])gvBig(c,tu,.06,.32,.3,pt,s*.2,.4,0,.01);
 const pv=grp(tu,0,.5,.04);gvMG(c,pv,{len:o.len||1.15,nobox:1,r:o.r});gvBig(c,tu,.24,.26,.4,cv2,.37,.44,0,.02);gvBig(c,pv,.2,.22,.34,pt,-.36,.03,.06,.02);if(hi){box(pv,.14,.13,.02,gl,-.36,.04,.24);cbox(pv,.52,.04,.1,mt,-.1,-.06,0,.01);gvSmoke(c,tu,.42,.2,-.25,.7,.5,2,1);gvSmoke(c,tu,-.42,.2,-.25,-.7,.5,2,1);}
 return[tu,pv];}
// Stryker: RWS with a .50 cal in front, slat of kit on the sides, rear ramp
DETAIL.us.apc=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,cv2,cv}=c;gvW8(c,{F:3.35,B:-3.3,top:2.12,nose:1.75,lip:1.32,tw:1.12,hw:1.35,X:1.13,zs:[2.2,1.0,-.75,-1.95],r:.55,driver:.58,panels:[[1.1,.9],[-.35,1.2]],sz:-2.4,pz:-2.0});
 const[tu,pv]=liGun(c,-.15,2.12,.35);if(hi){gvHatch(c,g,-.62,2.11,-.55,.27,5,.08);for(const s of[-1,1]){gvBox(c,g,.24,.42,1.5,s*1.36,1.72,-1.2,s);gvRoll(c,g,s*1.36,2.03,-1.2,.1,1.2,s>0?cv:cv2,'z');gvAer(c,g,s*.95,2.12,-3.05,2.3);}gvJerry(c,g,-.55,1.2,-3.42,Math.PI);gvTools(c,g,.86,2.13,-1.0,1);}
 const q=liTubes(c,pv,.36,.14,.1,1,1.2,.075,dm('plain',0x59603f));return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.5),q],maxE:.9};};
// Type 08: flat sharp nose, raised cabin for the squad, gun behind a shield
DETAIL.cn.apc=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,gl,cv}=c,T=2.05;gvW8(c,{F:3.45,B:-3.35,top:T,nose:1.35,lip:1.22,tw:1.24,hw:1.37,X:1.14,zs:[2.3,1.05,-.75,-2.0],r:.55,driver:.62,panels:[[.7,1.0],[-.6,1.2]],sz:-2.45,pz:.3});
 loft(g,[mirror([[1.16,T-.02,.0],[1.16,T-.02,-3.3]]),mirror([[1.02,T+.3,-.25],[1.02,T+.3,-3.22]])],pt);cbox(g,.7,.03,.7,tm,0,T+.315,-2.6,.005);
 const[tu,pv]=liGun(c,-.1,T+.3,-.75,{len:1.3,r:.027});for(const s of[-1,1]){const q=cbox(tu,.5,.42,.03,pt,s*.36,.5,.3,.01);q.rotation.y=s*.45;}
 if(hi){gvHatch(c,g,.5,T+.29,-1.7,.27,4,.07);gvHatch(c,g,-.5,T+.29,-1.7,.27,0,.05);for(const s of[-1,1]){for(const z of[-1.2,-2.0,-2.8])gvPeri(c,g,s*1.0,T+.3,z,s*Math.PI/2);gvAer(c,g,s*.95,T+.3,-3.1,2.4);gvBox(c,g,.2,.3,1.1,s*1.42,1.62,-2.0,s);}gvRoll(c,g,0,T+.42,-3.0,.1,1.5,cv);}
 const q=liTubes(c,pv,.36,.16,.05,1,1.1,.085,dm('plain',0x6d7560));return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.65),q],maxE:.9};};
// BTR-82A: boat hull, door between the second and third wheels, 30 mm gun in a small turret
DETAIL.ru.apc=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb,un,gm,cv}=c,B=-3.6,F=3.85,T=2.12,zs=[2.35,1.0,-.75,-2.1];
 gvHullX(g,[[B,[.75,.95],[1.2,1.36],[.95,1.9]],[B+.3,[.9,.66],[1.42,1.36],[1.12,T]],[2.1,[.9,.66],[1.42,1.36],[1.12,T]],[2.8,[.88,.72],[1.36,1.36],[1.06,1.82]],[3.6,[.7,1.05],[1.05,1.32],[.9,1.46]],[F,[.5,1.18],[.8,1.3],[.65,1.38]]],pt);gvAxles(c,1.22,zs,.57,.38,{bare:1});
 for(const s of[-1,1]){const side=z=>gvSide(g,s,[1.42,1.36],[1.12,T],z);cbox(side(-1.6),1.0,.32,.03,tm,0,0,.012,.005);for(const[a,b]of[[3.0,.25],[-.05,-2.8]])gvBig(c,g,.36,.04,a-b,pt,s*1.4,1.3,(a+b)/2,.01);if(!hi)continue;
  for(const z of zs)box(g,.12,.12,.6,un,s*.96,.64,z);{const d=side(.12);cbox(d,.85,.62,.04,pt,0,0,.012,.012);box(d,.02,.6,.012,dk,0,0,.036);box(d,.2,.03,.04,mt,.18,0,.05);}for(const z of[.85,1.4,-.65]){const q=side(z);cyl(q,.08,.08,.05,pt,0,.12,.02,'z',12);cyl(q,.045,.045,.02,dk,0,.12,.05,'z',10);}
  gvLamp(c,g,s*.82,1.58,3.2,.085,1);gvHook(c,g,s*.45,1.0,3.62);gvHook(c,g,s*.5,.85,B+.08);gvTail(c,g,s*1.05,1.5,B-.02);cyl(g,.1,.1,1.5,mt,s*1.25,1.86,-2.75,'z',12);cyl(g,.07,.07,.3,dk,s*1.25,1.86,-3.6,'z',10);for(const z of[-3.2,-2.4])box(g,.05,.12,.22,mt,s*1.16,1.84,z);
  const f=gvOn(g,[2.8,1.82],[2.1,T],s*.52);cbox(f,.62,.44,.035,pt,0,.02,.015,.012);box(f,.46,.2,.02,gl,0,0,.035);gvAer(c,g,s*.9,T,-1.0,2.5);gvTools(c,g,s*.92,T+.01,-1.5,-s);}
 cbox(g,.6,.03,.6,tm,0,T+.018,-1.7,.005);cbox(g,.8,.12,.03,tm,0,1.66,B+.03,.004).rotation.x=-.3;
 if(hi){const f=gvOn(g,[3.6,1.46],[2.8,1.82]);cbox(f,1.6,.66,.035,pt,0,0,.02,.012);for(const s of[-1,1]){gvHatch(c,g,s*.55,T,1.75,.25,3,.05);cbox(g,.55,.04,.75,pt,s*.5,T+.02,-.75,.012);gvLouv(c,g,s*.5,T+.012,-2.75,.75,.9,9);}gvRoll(c,g,0,T+.13,-2.15,.12,1.5,cv);}
 const tu=grp(g,0,T,.75);cyl(tu,.82,.6,.4,pt,0,.19,0,'y',lo?10:26);cbox(tu,.4,.03,.3,tm,0,.41,-.3,.004);gvBig(c,tu,.34,.3,.4,pt,-.42,.5,.1,.03);if(hi){box(tu,.24,.16,.02,gl,-.42,.53,.31);gvHatch(c,tu,.32,.38,-.18,.22,3,.05);gvSmoke(c,tu,.0,.2,-.72,Math.PI,.5,6,1);}
 const pv=grp(tu,0,.58,.3);gvBig(c,pv,.3,.28,.75,pt,0,0,-.1,.04);gvBar(c,pv,[[.25,.8,.062],[.8,2.25,.036]],gm);if(hi){gvBar(c,pv,[[2.2,2.42,.052,.06]],gm);cyl(pv,.022,.022,.8,gm,.2,.02,.5,'z',8);cbox(pv,.2,.22,.4,mt,.24,0,-.05,.02);}
 const q=liTubes(c,pv,-.62,.12,.1,2,1.25,.09,dm('plain',0x4d5738));return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,0,2.45),q],maxE:.95};};
