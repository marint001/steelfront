'use strict';
// Detailed models of extras.js: cruise missile trucks and silos, the anti-tank missile that is fitted on a carrier (`tset`, Cold War `tset0`), the guided shell. Helpers: detail_ground.js, detail_forts.js
{
const{M,sandbags,aircon,rod,ball}=DETAIL.kit;
// ---------------- trucks: the load tips up around its rear end, like the launchers of the missile hunt ----------------
DETAIL.us.crz=(t,lo)=>DETAIL.us.tel(t,lo); // Typhon: four big cells on a semi-trailer
// CJ-10: eight wheels, three round canisters side by side
DETAIL.cn.crz=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,dk,cv}=c,z0=gvHeavy(c,{kind:'cn',F:5.9,B:-5.6,zs:[4.65,3.1,-2.5,-4.05]});gvBed(c,-5.6,z0-.6,1.5,1.42);gvJacks(c,-5.35);gvJacks(c,.8);if(hi)for(const s of[-1,1]){gvBox(c,g,.5,.5,1.5,s*1.16,1.82,1.9,s);gvBox(c,g,.42,.42,1.2,s*1.18,1.1,.3,s);}
 const pv=grp(g,0,1.95,-5.1),L=7.6;gvBig(c,pv,2.5,.18,L-.6,mt,0,-.02,3.5,.02);if(hi)for(const s of[-1,1]){const h=cyl(g,.1,.1,2.4,mt,s*.5,1.78,-2.4,'z',12);h.rotation.x=1.5;gvBar(c,grp(pv,s*1.22,.14,0),[[.2,7,.035]],mt);}
 for(const x of[-.84,0,.84]){cyl(pv,.38,.38,L,pt,x,.5,L/2-.2,'z',lo?8:26);cyl(pv,.33,.33,.03,dk,x,.5,L-.195,'z',lo?8:22);if(hi){tube(pv,[[L-.2,.42,.42,.5],[L-.12,.42,.42,.5],[L-.04,.32,.32,.5]].map(q=>[q[0],q[1],q[2],q[3]]),mt,24).position.x=x;cyl(pv,.4,.4,.06,mt,x,.5,-.2,'z',22);cyl(pv,.12,.12,.08,dk,x,.5,-.26,'z',12);for(let k=0;k<6;k++)cyl(pv,.405,.405,.09,mt,x,.5,.5+k*1.28,'z',26);}}
 for(const z of[.9,3.4,5.9])gvBig(c,pv,2.56,.16,.2,mt,0,.12,z,.02);for(const s of[-1,1])cbox(pv,.03,.34,1.0,tm,s*1.235,.5,2.2,.005);cbox(pv,.5,.03,1.0,tm,0,.905,2.2,.005);cbox(pv,1.2,.14,.03,tm,0,.02,-.42,.004);
 const m=mz(pv,0,.5,L+.2);return{g:c.root,pivot:pv,mz:[m],maxE:1.5};};
// Kalibr-M: heavy MZKT chassis, four square canisters, two on two, under a frame
DETAIL.ru.crz=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,dk,cv2,un}=c,z0=gvHeavy(c,{kind:'mzkt',F:6.1,B:-5.8,zs:[4.75,3.05,-2.6,-4.3]});gvBed(c,-5.8,z0-.3,1.5,1.45,un);gvJacks(c,-5.55);gvJacks(c,.9);if(hi)for(const s of[-1,1])gvBox(c,g,.5,.7,1.4,s*1.15,1.95,2.2,s);
 const pv=grp(g,0,1.95,-5.3),L=7.7;gvBig(c,pv,2.1,.2,L-.6,mt,0,-.02,3.5,.02);if(hi)for(const s of[-1,1]){const h=cyl(g,.1,.1,2.4,mt,s*.45,1.78,-2.5,'z',12);h.rotation.x=1.5;}
 for(const s of[-1,1])for(const e of[0,1]){gvBig(c,pv,.92,.84,L,pt,s*.49,.56+e*.9,L/2-.2,.05);cbox(pv,.74,.66,.03,hi?cv2:dk,s*.49,.56+e*.9,L-.19,.03);if(hi){cyl(pv,.16,.16,.05,mt,s*.49,.56+e*.9,L-.17,'z',16);cbox(pv,.7,.62,.04,mt,s*.49,.56+e*.9,-.21,.02);cyl(pv,.09,.09,.1,dk,s*.49,.56+e*.9,-.26,'z',10);}}
 for(let k=0;k<(lo?3:7);k++)gvBig(c,pv,1.98,1.86,.1,mt,0,1.0,.3+k*(lo?2.9:1.08),.02);if(hi)for(const s of[-1,1])for(let k=0;k<3;k++)gvBar(c,grp(pv,s*1.0,1.0,.4+k*2.4),[[0,1.6,.04]],un);
 for(const s of[-1,1])cbox(pv,.03,.44,1.0,tm,s*.995,1.0,2.0,.005);cbox(pv,1.1,.03,.9,tm,0,1.945,2.0,.005);cbox(pv,1.1,.16,.03,tm,0,1.0,-.24,.004);
 const m=mz(pv,0,1.0,L+.2);return{g:c.root,pivot:pv,mz:[m],maxE:1.5};};
// ---------------- silo: a concrete slab with the hatch open, service building, vents, fence ----------------
const conc=dm('plain',0x9a978a),con2=dm('plain',0x7f7c70),hole=dm('plain',0x0f100e);
function silo(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),wh=dm('plain',0xcfd0c8);cyl(g,8.4,8.6,1.6,dm('plain',0x8a8268),0,-.7,0,'y',lo?12:32);
 cbox(g,9.4,.9,8,conc,0,.4,0,lo?.001:.12);cbox(g,6.4,.5,6,con2,-.6,1.0,0,lo?.001:.1);const up=(x,z)=>{const o=mz(g,x,2.2,z);o.rotation.x=-Math.PI/2;return o;},Q=[];
 if(f==='us'){ // four armoured cells, two hatches open
  for(const s of[-1,1])for(const e of[-1,1]){const x=-.6+s*1.25,z=e*1.25;cbox(g,2.0,.26,2.0,m.st,x,1.34,z,lo?.001:.04);box(g,1.5,.02,1.5,hole,x,1.48,z);const h=grp(g,x-s*0,1.5,z-.86);h.rotation.x=e>0?-1.75:0;cbox(h,1.8,.2,1.75,pt,0,.1,.88,lo?.001:.05);box(h,1.0,.02,.5,tm,0,.21,.9);if(!lo){for(const b of[-.6,.6])cyl(h,.08,.08,.34,m.gr,b,.02,0,'x',10);for(let k=0;k<4;k++)cbox(h,.1,.08,1.5,m.st,-.6+k*.4,-.02,.88,.02);if(e>0)rod(g,[x+.55,1.4,z-.2],[x+.55,2.7,z-1.0],.06,.05,m.gr,8);}if(e>0)Q.push(up(x,z));}
  }
 else{ // one round shaft: a lid that slides away (China) or a heavy domed lid on a hinge (Russia)
  cyl(g,2.5,2.6,.34,m.st,-.6,1.36,0,'y',lo?14:36);cyl(g,2.02,2.02,.02,hole,-.6,1.545,0,'y',lo?14:32);if(!lo){for(let k=0;k<12;k++){const a=k*Math.PI/6;cbox(g,.24,.14,.24,m.gr,-.6+Math.sin(a)*2.27,1.56,Math.cos(a)*2.27,.03);}for(let k=0;k<4;k++){const a=k*Math.PI/2+.785;cyl(g,.36,.36,.05,wh,-.6+Math.sin(a)*1.0,1.56,Math.cos(a)*1.0,'y',18);cyl(g,.1,.1,.06,m.rd,-.6+Math.sin(a)*1.0,1.57,Math.cos(a)*1.0,'y',10);}}
  if(f==='cn'){for(const s of[-1,1])cbox(g,.22,.2,8.6,m.st,-.6+s*2.2,1.36,-2.2,lo?.001:.03);cbox(g,5.0,.55,4.6,conc,-.6,1.75,-4.7,lo?.001:.1);cbox(g,5.1,.2,4.7,pt,-.6,2.1,-4.7,lo?.001:.05);box(g,1.6,.02,1.6,tm,-.6,2.21,-4.7);if(!lo)for(const s of[-1,1])for(const z of[-6.4,-3])cyl(g,.22,.22,.18,m.dk,-.6+s*2.2,1.45,z,'x',14);}
  else{const h=grp(g,-.6,1.55,-2.7);h.rotation.x=-1.35;const q=grp(h,0,.1,2.7);cyl(q,2.45,2.5,.5,pt,0,.2,0,'y',lo?14:34);cyl(q,1.5,2.4,.4,pt,0,.64,0,'y',lo?14:34);cyl(q,1.2,1.2,.03,tm,0,.86,0,'y',lo?12:28);cyl(q,1.95,1.95,.2,m.st,0,-.1,0,'y',lo?12:28);if(!lo){for(let k=0;k<8;k++){const a=k*Math.PI/4;cbox(q,.16,.3,.5,m.gr,Math.sin(a)*2.3,.1,Math.cos(a)*2.3,.03).rotation.y=a;}for(const s of[-1,1])cyl(h,.2,.2,.7,m.gr,s*1.1,0,0,'x',14);}for(const s of[-1,1])rod(g,[-.6+s*1.6,1.3,-.9],[-.6+s*1.6,3.6,-2.6],.12,.09,m.st,lo?4:10);}
  Q.push(up(-.6,0));}
 // service building, stairs, vents, warning stripes, aerial, floodlights, fence posts
 const X=4.9;cbox(g,2.2,2.3,3.2,m.wl,X+.5,1.25,2.2,lo?.001:.05);cbox(g,2.5,.2,3.5,m.tr,X+.5,2.48,2.2,lo?.001:.03);box(g,2.24,.3,3.24,tm,X+.5,2.1,2.2);
 if(!lo){box(g,.06,1.8,.9,m.dr,X-.62,1.05,2.4);box(g,.05,.5,.8,m.gl,X-.62,1.6,1.3);aircon(g,X+.5,2.6,1.6,m,.7);for(const z of[-1.2,-2.6]){cyl(g,.34,.34,1.3,m.gr,X,1.2,z,'y',16);cyl(g,.5,.5,.18,m.gr,X,1.95,z,'y',16);}
  for(let k=0;k<14;k++)box(g,.32,.012,.16,k%2?m.ye:m.dk,-4.4+k*.6,.862,3.85);for(let k=0;k<5;k++)cbox(g,1.2,.16,.3,con2,-5.2-k*.0,.1+k*.17,2.2+k*.0+k*.28,.02);cyl(g,.05,.03,5,m.gr,X+1.3,4.6,3.4,'y',8);ball(g,.1,.1,.1,m.rd,X+1.3,7.1,3.4,8,6);
  for(const[x,z]of[[-5.8,-4.6],[5.4,-4.8]]){cyl(g,.07,.06,4.4,m.gr,x,2.2,z,'y',8);for(const s of[-1,1])cbox(g,.4,.26,.2,wh,x+s*.3,4.3,z,.03);}
  for(let k=0;k<16;k++){const a=k*Math.PI/8;cyl(g,.05,.05,1.9,m.st,Math.sin(a)*8.1,1,Math.cos(a)*8.1,'y',6);const b=a+Math.PI/8;if(k!==1)for(const y of[.7,1.25,1.8])rod(g,[Math.sin(a)*8.1,y,Math.cos(a)*8.1],[Math.sin(b)*8.1,y,Math.cos(b)*8.1],.012,.012,m.st,3);}sandbags(g,2.6,6.4,.2,4,m,3);sandbags(g,-3.4,6.2,-.35,4,m,3);}
 return{g,mz:Q,camoScale:2,dust:.3};}
// ---------------- anti-tank missile on the roof of a carrier; it turns to the target by itself, muzzle along +z ----------------
function mount(f,old,t,lo){const c=gv(t,lo,1),{g,hi,mt,dk,gl,un}=c,ol=dm('plain',f==='us'?0x59603f:f==='cn'?0x6d7560:0x4d5738),y=.5;cyl(g,.16,.2,.06,mt,0,.02,0,'y',hi?16:6);cyl(g,.06,.08,.46,mt,0,.25,0,'y',hi?12:5);if(!old||f==='us')gvBig(c,g,.12,.1,.2,mt,0,y,0,.02);
 if(old&&f!=='us'){ // a rail with a small winged missile and the gunner's periscope
  gvBig(c,g,.07,.07,.9,mt,0,y,.1,.01);const q=DETAIL.wpn.hj8(lo).g;q.position.set(0,y+.13,.2);g.add(q);for(const z of[-.15,.35])gvBig(c,g,.05,.08,.06,mt,0,y+.05,z,.01);gvBig(c,g,.16,.3,.16,ol,-.28,y+.02,-.12,.02);if(hi){box(g,.1,.08,.01,gl,-.28,y+.1,-.035);cyl(g,.012,.012,.3,mt,-.14,y,-.12,'x',6);}
  return{g:c.root,mz:[mz(g,0,y+.13,.8)],dust:.4};}
 const L=f==='us'?1.75:f==='cn'?1.5:1.3,r=f==='us'?.105:f==='cn'?.085:.09;cyl(g,r,r,L,ol,0,y+.12,.15,'z',hi?18:6);cyl(g,r*.84,r*.84,.02,dk,0,y+.12,.15+L/2+.002,'z',hi?16:6);if(hi){for(const e of[-1,1])cyl(g,r*1.18,r*1.18,.07,un,0,y+.12,.15+e*(L/2-.05),'z',18);if(f==='us')cyl(g,r*1.3,r*1.3,.5,ol,0,y+.12,-.35,'z',18);cyl(g,r*.84,r*.84,.02,dk,0,y+.12,.15-L/2-.002,'z',16);}
 gvBig(c,g,.2,.24,.34,un,-r-.13,y+.12,.05,.03);if(hi){box(g,.13,.14,.01,gl,-r-.13,y+.14,.225);cbox(g,.1,.1,.2,mt,-r-.13,y+.02,-.18,.02);for(const s of[-1,1])cyl(g,.014,.014,.3,mt,s*.09,y-.06,-.2,'z',6);}
 return{g:c.root,mz:[mz(g,0,y+.12,.2+L/2)],dust:.4};}
for(const f of['us','cn','ru']){DETAIL[f].silo=(t,lo)=>silo(f,t,lo);DETAIL[f].tset=(t,lo)=>mount(f,false,t,lo);DETAIL[f].tset0=(t,lo)=>mount(f,true,t,lo);}
}
