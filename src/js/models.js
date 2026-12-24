'use strict';
// ================= materials & model helpers =================
const matCache={};
function mat(c){return matCache[c]||(matCache[c]=new THREE.MeshLambertMaterial({color:c}));}
const WRECK=new THREE.MeshLambertMaterial({color:0x1d1c1a});
function grp(p,x,y,z){const g=new THREE.Group();g.position.set(x||0,y||0,z||0);if(p)p.add(g);return g;}
function bx(p,w,h,d,c,x,y,z){const m=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),mat(c));m.position.set(x||0,y||0,z||0);m.castShadow=true;p.add(m);return m;}
function cy(p,rt,rb,h,c,x,y,z,rx,rz,seg){const m=new THREE.Mesh(new THREE.CylinderGeometry(rt,rb,h,seg||10),mat(c));m.position.set(x||0,y||0,z||0);m.rotation.set(rx||0,0,rz||0);m.castShadow=true;p.add(m);return m;}
function mz(p,x,y,z){const o=new THREE.Object3D();o.position.set(x,y,z);p.add(o);return o;}
function flatShape(pts,depth,c,p){const s=new THREE.Shape();s.moveTo(pts[0][0],pts[0][1]);for(let i=1;i<pts.length;i++)s.lineTo(pts[i][0],pts[i][1]);
 const g=new THREE.ExtrudeGeometry(s,{depth,bevelEnabled:false});g.rotateX(Math.PI/2);const m=new THREE.Mesh(g,mat(c));m.castShadow=true;p.add(m);return m;}
// hull colours come from the faction, accent stripes from the team; Red goes desert tan when both sides use the same arsenal
function pal(t){const P=Object.assign({acc:TEAM[t].col},FAC[TEAM[t].fac].pal);if(t===1&&TEAM[0].fac===TEAM[1].fac){P.body=0xa08c63;P.dark=0x6e6045;}return P;}
const BUILD={
 inf(t){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(1.25);
  bx(b,.5,.8,.3,P.dark,0,.4,0);bx(b,.6,.7,.38,P.body,0,1.15,0);bx(b,.62,.14,.4,P.acc,0,.86,0);bx(b,.3,.3,.3,0xc9a27e,0,1.65,0);bx(b,.36,.16,.38,P.dark,0,1.85,0);
  bx(b,.14,.14,1.1,0x48503c,-.22,1.35,-.12);
  const gun=grp(b,.2,1.28,.15);bx(gun,.08,.1,.8,0x222222,0,0,.3);const m=mz(gun,0,0,.75);
  return{g,pivot:gun,mz:[m,m]};},
 tank(t){const P=pal(t),g=grp();
  bx(g,3.7,1.1,7.8,P.body,0,1.25,0);bx(g,.8,1.1,7.6,P.dark,1.75,.6,0);bx(g,.8,1.1,7.6,P.dark,-1.75,.6,0);bx(g,3.4,.5,1.4,P.dark,0,1.4,3.9);
  const tu=grp(g,0,2.25,-.3);bx(tu,3.1,.95,4.4,P.body,0,0,0);bx(tu,3.12,.2,1.6,P.acc,0,.3,-1.4);bx(tu,.5,.4,.6,0x2a2a2a,.8,.65,-.8);
  const pv=grp(tu,0,.1,2.1);cy(pv,.13,.17,5.4,0x2d3324,0,0,2.7,PI/2);const m=mz(pv,0,0,5.5);
  return{g,turret:tu,pivot:pv,mz:[m,m],maxE:.35};},
 spg(t){const P=pal(t),g=grp();
  bx(g,3.5,1.2,7,P.body,0,1.3,0);bx(g,.8,1.1,6.9,P.dark,1.7,.6,0);bx(g,.8,1.1,6.9,P.dark,-1.7,.6,0);
  const tu=grp(g,0,2.6,-.8);bx(tu,3.2,1.7,4.6,P.body,0,0,0);bx(tu,3.22,.25,1.2,P.acc,0,.6,-1.5);
  const pv=grp(tu,0,.2,2.3);cy(pv,.17,.22,7.2,0x2d3324,0,0,3.6,PI/2);cy(pv,.3,.3,.8,0x2d3324,0,0,7);const m=mz(pv,0,0,7.4);
  return{g,turret:tu,pivot:pv,mz:[m,m],maxE:1.2};},
 aa(t){const P=pal(t),g=grp();
  bx(g,2.9,1.6,7,P.body,0,1.7,0);for(const z of[-2.5,-.9,.9,2.5])for(const s of[-1,1])cy(g,.6,.6,.5,0x222222,s*1.45,.6,z,0,PI/2);
  const tu=grp(g,0,2.8,.4);bx(tu,1.6,.8,1.8,P.body);bx(tu,1.62,.15,1.82,P.acc,0,.45,0);
  const pv=grp(tu,0,.3,0);bx(pv,.6,.6,1.5,P.dark,1.1,0,.2);bx(pv,.6,.6,1.5,P.dark,-1.1,0,.2);cy(pv,.07,.07,2,0x222222,0,-.1,1.1,PI/2);
  const m1=mz(pv,1.1,0,1),m2=mz(pv,0,-.1,2.2);return{g,turret:tu,pivot:pv,mz:[m1,m2],maxE:1.3};},
 mlrs(t){const P=pal(t),g=grp();
  bx(g,2.5,.6,7.4,P.dark,0,1.1,0);bx(g,2.5,2,2,P.body,0,2.2,2.6);bx(g,2.2,.6,.1,0x203040,0,2.6,3.62);
  for(const z of[-2.6,-1.2,2.6])for(const s of[-1,1])cy(g,.6,.6,.45,0x222222,s*1.2,.6,z,0,PI/2);
  const tu=grp(g,0,1.6,-1.6);bx(tu,1.6,.4,1.6,P.dark);const pv=grp(tu,0,.4,-.6);bx(pv,2.2,1.2,4.2,P.body,0,.6,1.4);bx(pv,2.22,.2,2,P.acc,0,1.25,1.4);
  const m=mz(pv,0,.6,3.6);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:1.1};},
 heli(t){const P=pal(t),g=grp();
  bx(g,1.4,1.7,6,P.body,0,0,.5);bx(g,1.1,1.1,1.8,0x26323c,0,.35,3.9);bx(g,.55,.6,7,P.body,0,.4,-5.5);bx(g,.15,2.3,1.3,P.body,0,1.3,-8.8);
  bx(g,4.4,.15,1.2,P.dark,0,-.1,.4);bx(g,.4,.45,1.7,0x333333,2,-.5,.6);bx(g,.4,.45,1.7,0x333333,-2,-.5,.6);bx(g,1.42,.35,1.4,P.acc,0,.35,-1.5);
  bx(g,3,.1,.7,P.dark,0,.6,-8.3);
  const rotor=grp(g,0,1.5,.5);bx(rotor,14,.08,.45,0x1e1e1e);bx(rotor,.45,.08,14,0x1e1e1e);cy(g,.3,.3,.6,0x222222,0,1.2,.5);
  const tr=grp(g,.3,1.3,-8.9);bx(tr,.06,2.6,.25,0x1e1e1e);bx(tr,.06,.25,2.6,0x1e1e1e);
  const tu=grp(g,0,-1,3.7);const pv=grp(tu);cy(pv,.07,.07,1.4,0x222222,0,0,.7,PI/2);
  const m=mz(pv,0,0,1.5),mL=mz(g,2,-.5,1.5),mR=mz(g,-2,-.5,1.5);
  return{g,turret:tu,pivot:pv,rotor,tr,mz:[m,mL,mR],maxE:.6};},
 jet(t){const P=pal(t),g=grp();
  cy(g,.9,1.1,14,P.air,0,0,0,PI/2);const nose=new THREE.Mesh(new THREE.ConeGeometry(.9,3.6,10),mat(P.air));nose.rotation.x=PI/2;nose.position.z=8.8;nose.castShadow=true;g.add(nose);
  bx(g,.9,.7,3,0x2a3946,0,.8,4);
  flatShape([[0,2],[6.6,-3.4],[6.6,-4.6],[0,-4.8],[-6.6,-4.6],[-6.6,-3.4]],.25,P.air,g);
  flatShape([[0,-4.5],[3.2,-7.4],[3.2,-8],[0,-7.8],[-3.2,-8],[-3.2,-7.4]],.2,P.air,g);
  const f1=bx(g,.15,2.3,2.2,P.acc,1.1,1.4,-6.2),f2=bx(g,.15,2.3,2.2,P.acc,-1.1,1.4,-6.2);f1.rotation.z=-.35;f2.rotation.z=.35;
  cy(g,.8,.8,.6,0x222222,0,0,-7.2,PI/2);
  return{g,mz:[mz(g,.8,.4,7),mz(g,3,-.5,0),mz(g,0,-1,0)]};},
 bomber(t){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(.65);
  flatShape([[0,10],[26,-4],[22,-7.5],[15,-4],[8,-7.5],[0,-5],[-8,-7.5],[-15,-4],[-22,-7.5],[-26,-4]],1.4,0x2b2f36,b);
  bx(b,6,1.6,10,0x30353d,0,.8,1);bx(b,2.4,.6,1.6,0x1b2530,0,1.7,4);bx(b,10,.1,1.2,P.acc,0,.1,-3);
  return{g,mz:[mz(g,0,-1.5,0),mz(g,0,-1.5,0)]};},
 ship(t){const P=pal(t),g=grp();
  bx(g,11,6,76,P.ship,0,0,-6);const bow=new THREE.Mesh(new THREE.ConeGeometry(7.8,16,4),mat(P.ship));bow.rotation.set(PI/2,PI/4,0);bow.scale.set(1,1,.77);bow.position.set(0,0,40);bow.castShadow=true;g.add(bow);
  bx(g,10.6,.3,76,0x5b6066,0,3.1,-6);
  bx(g,8,7,16,P.ship,0,6.5,8);bx(g,8.1,1,1,0x1e2830,0,8.5,16);bx(g,8.1,.7,16.1,P.acc,0,10.2,8);
  cy(g,.4,.6,14,0x555a60,0,16,6);bx(g,6,.4,.4,0x555a60,0,20,6);bx(g,3,4,4,0x60656b,0,7,-4);bx(g,9,4,12,P.ship,0,5,-22);
  bx(g,5,.6,4,0x3a3f45,0,3.5,20);bx(g,5,.6,4,0x3a3f45,0,3.5,-14);
  const tu=grp(g,0,4,28);bx(tu,3,1.8,4,P.ship);const pv=grp(tu,0,.4,1.6);cy(pv,.25,.32,7,0x4a4f55,0,0,3.5,PI/2);
  return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,7.2),mz(g,0,4.5,20),mz(g,0,4.5,-14)],maxE:.8};},
};
const SBUILD={
 hq(t){const P=pal(t),g=grp();bx(g,30,12,22,0x8d8f86,0,6,0);bx(g,18,6,14,0x7b7d74,0,15,0);bx(g,30.2,1,22.2,P.acc,0,12.2,0);cy(g,.3,.3,16,0x444444,6,26,0);
  cy(g,.2,.2,12,0xdddddd,-11,18,8);bx(g,4,2.4,.1,P.acc,-9,22.5,8);for(let i=-2;i<=2;i++)bx(g,2.5,2,.2,0x24303a,i*5.5,6,11.05);return{g};},
 depot(t){const P=pal(t),g=grp();for(const z of[-10,10]){bx(g,28,9,15,0x868a7d,0,4.5,z);bx(g,28.2,1.2,15.2,0x5e6157,0,9.4,z);bx(g,8,6,.2,0x3b3d37,4,3,z+7.55);}
  bx(g,28.4,.8,1,P.acc,0,8,17.6);bx(g,5,2,9,P.body,-20,1,0);bx(g,5,2,9,P.body,-26,1,0);return{g};},
 air(t){const P=pal(t),g=grp();bx(g,36,12,28,0x8a8d84,0,6,0);bx(g,36.2,2,28.2,0x5f625a,0,12.5,0);bx(g,24,10,.3,0x3a3c38,0,5,14.1);bx(g,36.4,1,1,P.acc,0,11,14.2);
  const rw=new THREE.Mesh(new THREE.BoxGeometry(300,.4,30),mat(0x3b3d3f));rw.position.set(60,.1,-40);rw.receiveShadow=true;g.add(rw);
  for(let i=-5;i<=5;i++){const d=new THREE.Mesh(new THREE.BoxGeometry(10,.45,1),mat(0xe8e8e0));d.position.set(60+i*25,.12,-40);g.add(d);}
  cy(g,2,2.4,16,0x8d8f86,26,8,-14);bx(g,6,3,6,0x2b3a46,26,17,-14);return{g};},
 radar(t){const P=pal(t),g=grp();bx(g,12,1,12,0x75776f,0,.5,0);cy(g,1.2,2.4,16,0x8d8f86,0,8,0,0,0,6);const dish=grp(g,0,17,0);bx(dish,11,4.5,.6,0xe6e8e2,0,0,0);bx(dish,1,1,3,0x555555,0,0,-1.5);bx(g,12.1,.4,12.1,P.acc,0,1.1,0);return{g,dish};},
 sam(t){const P=pal(t),g=grp();bx(g,22,1,16,0x75776f,0,.5,0);bx(g,22.2,.3,16.2,P.acc,0,1.1,0);const tu=grp(g,0,1,0);
  for(const x of[-5,5]){bx(tu,3,2.4,7,P.body,x,2.2,-1);const L=grp(tu,x,3.6,0);L.rotation.x=-.75;bx(L,2.8,2.2,6.5,P.dark,0,0,2);}
  bx(g,4,3,4,P.body,0,2.5,6);return{g,turret:tu,mz:[mz(tu,5,7,4)]};},
 port(t){const P=pal(t),g=grp();bx(g,24,10,16,0x868a7d,0,5,0);bx(g,24.2,1,16.2,P.acc,0,10.3,0);bx(g,14,2,70,0x6b6d66,0,1,45);
  cy(g,.8,.8,24,0xc8a23a,6,12,30);bx(g,1,1,22,0xc8a23a,6,24,38);return{g};},
};

// ---- transports and faction-specific shapes ----
function wheels(g,xs,zs,r){for(const z of zs)for(const s of[-1,1])cy(g,r,r,.45,0x1f1f1f,s*xs,r,z,0,PI/2);}
Object.assign(BUILD,{
 hmv(t){const P=pal(t),g=grp();bx(g,2.2,.8,4.9,P.body,0,1.1,0);bx(g,2.1,.9,2.4,P.body,0,1.9,-.5);bx(g,2.12,.5,1.9,0x23303a,0,2,-.4);bx(g,2.22,.18,1,P.acc,0,1.45,1.7);wheels(g,1.05,[-1.6,1.6],.55);
  const tu=grp(g,0,2.5,-.4);bx(tu,.9,.35,.9,P.dark);const pv=grp(tu,0,.35,.3);cy(pv,.06,.06,1.6,0x222222,0,0,.8,PI/2);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,1.7)],maxE:.9};},
 uh60(t){const P=pal(t),g=grp();bx(g,2.5,2.1,6.6,P.body,0,0,.6);bx(g,2.1,1.5,1.7,0x26323c,0,.1,4.6);bx(g,.8,.8,7,P.body,0,.5,-6);bx(g,.2,2.6,1.4,P.body,0,1.5,-9.4);bx(g,4,.12,1,P.dark,0,.5,-9);bx(g,1.8,.6,3,P.dark,0,1.35,.8);bx(g,2.54,.4,1.2,P.acc,0,.3,-1.8);
  bx(g,2.54,1.2,1.8,0x14181a,0,-.1,.9);for(const s of[-1,1])cy(g,.4,.4,.3,0x222222,s*1.3,-1.3,2.4,0,PI/2);
  const rotor=grp(g,0,2,.8);bx(rotor,16,.08,.5,0x1e1e1e);bx(rotor,.5,.08,16,0x1e1e1e);const tr=grp(g,.35,2.2,-9.6);bx(tr,.06,3,.25,0x1e1e1e);bx(tr,.06,.25,3,0x1e1e1e);
  const tu=grp(g,1.3,-.2,1.6),pv=grp(tu);cy(pv,.08,.08,1.2,0x222222,0,0,.6,PI/2);return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.3)],maxE:.6};},
});
function eastTank(t,cn){const P=pal(t),g=grp();bx(g,3.5,.95,7.2,P.body,0,1.1,0);for(const s of[-1,1])bx(g,.75,1,7,P.dark,s*1.6,.55,0);bx(g,3.3,.4,1.2,P.dark,0,1.25,3.6);
 const tu=grp(g,0,1.9,.1);if(cn){bx(tu,2.9,.8,3,P.body,0,0,-.6);const a=bx(tu,2.1,.7,2.1,P.body,0,0,1);a.rotation.y=PI/4;}else{cy(tu,1.35,1.7,.8,P.body,0,0,0,0,0,8);for(const s of[-1,1]){const w=bx(tu,.9,.6,1.6,P.dark,s*.95,0,1.1);w.rotation.y=-s*.5;}bx(tu,2.6,.6,1,P.dark,0,0,-1.7);}
 bx(tu,1.8,.2,.8,P.acc,0,.5,-.9);bx(tu,.5,.45,.5,0x2a2a2a,-.7,.65,-.2);const pv=grp(tu,0,.05,1.5);cy(pv,.12,.16,5.8,0x2d3324,0,0,2.9,PI/2);cy(pv,.22,.22,.7,0x2d3324,0,0,2.6,PI/2);const m=mz(pv,0,0,5.9);return{g,turret:tu,pivot:pv,mz:[m,m,m],maxE:.3};}
function bigLauncher(t,cn){const P=pal(t),g=grp();bx(g,2.8,.7,10.4,P.dark,0,1.3,0);bx(g,2.8,1.9,2.2,P.body,0,2.4,4.3);bx(g,2.5,.7,.1,0x203040,0,2.8,5.42);wheels(g,1.3,[-3.8,-2.5,2,3.4],.68);
 const tu=grp(g,0,1.8,-2.6);bx(tu,2,.5,2,P.dark);const pv=grp(tu,0,.4,-1.6);if(cn){for(const s of[-1,1])bx(pv,1.25,1.5,6,P.body,s*.68,.9,2.4);}else for(let a=0;a<4;a++)for(let b=0;b<3;b++)cy(pv,.27,.27,6.4,P.body,-.9+a*.6,.45+b*.6,2.4,PI/2,0,7);
 bx(pv,2.7,.2,1,P.acc,0,1.85,2);const m=mz(pv,0,.9,5.7);return{g,turret:tu,pivot:pv,mz:[m,m],maxE:1.1};}
BUILD.tel=t=>{const P=pal(t),g=grp();bx(g,3,.8,13.4,P.dark,0,1.6,0);bx(g,3,2,2.6,P.body,0,2.9,5.6);bx(g,2.7,.8,.1,0x203040,0,3.3,6.92);bx(g,3.02,.3,1.2,P.acc,0,3.5,5.2);for(const s of[-1,1])bx(g,.4,.9,8,P.body,s*1.35,2.4,-1.6);wheels(g,1.4,[-5.4,-3.9,-1.1,2.5,4.6],.78);
 const pv=grp(g,0,2.4,-6);bx(pv,2.2,.4,3,P.dark,0,.1,1.6);cy(pv,.8,.8,9.4,P.body,0,1,4.9,PI/2,0,12);cy(pv,.12,.8,1.6,P.dark,0,1,10.4,PI/2,0,12);cy(pv,.83,.83,.5,P.acc,0,1,3,PI/2,0,12);const m=mz(pv,0,1,11.2);return{g,pivot:pv,mz:[m,m],maxE:1.5};};
const BUILD_F={
 cn:{tank:t=>eastTank(t,true),mlrs:t=>bigLauncher(t,true),
  jet(t){const P=pal(t),g=grp();bx(g,2.6,1.3,14,P.air,0,0,-.5);const n=new THREE.Mesh(new THREE.ConeGeometry(1.05,5,8),mat(P.air));n.rotation.x=PI/2;n.position.z=9;n.castShadow=true;g.add(n);bx(g,1,.8,3.4,0x2a3946,0,.9,4.8);
   flatShape([[0,1],[7,-5],[7,-6.4],[0,-6.4],[-7,-6.4],[-7,-5]],.25,P.air,g);flatShape([[0,6],[3.9,3.4],[3.9,2.6],[0,3.6],[-3.9,2.6],[-3.9,3.4]],.18,P.air,g);
   for(const s of[-1,1]){const f=bx(g,.15,2,2,P.acc,s*1.5,1.4,-6.4);f.rotation.z=-s*.42;cy(g,.65,.65,.8,0x222222,s*.75,0,-7.8,PI/2);}return{g,mz:[mz(g,1,-.5,3),mz(g,0,-1,2),mz(g,0,-1,0)]};},
  bomber(t){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(.8);cy(b,1.7,1.7,32,P.air,0,0,0,PI/2);const n=new THREE.Mesh(new THREE.ConeGeometry(1.7,4.5,10),mat(0x30353a));n.rotation.x=PI/2;n.position.z=18;b.add(n);
   flatShape([[0,5],[18,-7],[18,-9.5],[0,-3],[-18,-9.5],[-18,-7]],.5,P.air,b);flatShape([[0,-12],[6,-16],[6,-17.5],[0,-16],[-6,-17.5],[-6,-16]],.3,P.air,b);bx(b,.4,6,4,P.acc,0,4,-14.5);for(const s of[-1,1])cy(b,1.1,1.2,11,P.dark,s*2.6,-.1,-1,PI/2);
   return{g,mz:[mz(g,0,-2,0),mz(g,0,-2,0)]};}},
 ru:{tank:t=>eastTank(t,false),mlrs:t=>bigLauncher(t,false),
  aa(t){const P=pal(t),g=grp();bx(g,2.8,.7,9.2,P.dark,0,1.3,0);bx(g,2.8,1.9,2.2,P.body,0,2.4,3.6);bx(g,2.5,.7,.1,0x203040,0,2.8,4.72);wheels(g,1.3,[-3.4,-2.1,1.4,2.8],.66);
   const tu=grp(g,0,2.4,-1.4);bx(tu,1.7,1.7,2,P.body,0,.6,0);bx(tu,1.72,.2,2.02,P.acc,0,1.2,0);bx(tu,1.5,1,.2,0xb9bdb6,0,2,-.6);const pv=grp(tu,0,.8,0);for(const s of[-1,1]){for(let a=0;a<2;a++)for(let b=0;b<3;b++)cy(pv,.13,.13,3,P.dark,s*(1.5+a*.32),.1+b*.32,.4,PI/2,0,6);cy(pv,.08,.08,2.6,0x222222,s*1.05,-.3,1.2,PI/2);}
   return{g,turret:tu,pivot:pv,mz:[mz(pv,1.6,.4,2),mz(pv,1.05,-.3,2.6)],maxE:1.3};},
  heli(t){const P=pal(t),g=grp();bx(g,1.8,1.9,7,P.body,0,0,.6);bx(g,1.6,1.2,2,0x26323c,0,.4,4.2);bx(g,.8,.8,5,P.body,0,.3,-4.8);bx(g,5,.15,1.3,P.dark,0,-.1,.2);for(const s of[-1,1]){bx(g,.5,.5,1.8,0x333333,s*2.2,-.5,.4);bx(g,.15,2,1.4,P.body,s*1.6,.6,-6.9);}bx(g,3.3,.12,1,P.dark,0,.3,-6.9);bx(g,1.82,.35,1.4,P.acc,0,.4,-1.6);
   const rotor=grp(g,0,1.7,.5);bx(rotor,14,.07,.45,0x1e1e1e);const r2=bx(rotor,14,.07,.45,0x1e1e1e,0,1.1,0);r2.rotation.y=PI/2;cy(g,.2,.2,2,0x222222,0,2,.5);const tu=grp(g,.7,-.8,2.4),pv=grp(tu);cy(pv,.08,.08,2,0x222222,0,0,1,PI/2);
   return{g,turret:tu,pivot:pv,rotor,mz:[mz(pv,0,0,2.1),mz(g,2.2,-.5,1.6),mz(g,-2.2,-.5,1.6)],maxE:.6};},
  jet(t){const P=pal(t),g=grp();bx(g,3.8,.8,12,P.air,0,0,-1);bx(g,1.4,1.2,7,P.air,0,.2,4);const n=new THREE.Mesh(new THREE.ConeGeometry(.8,4,8),mat(P.air));n.rotation.x=PI/2;n.position.z=9.4;n.castShadow=true;g.add(n);bx(g,.9,.7,3,0x2a3946,0,1,4.4);
   flatShape([[0,5],[2.6,2.5],[7.2,-4],[7.2,-5],[0,-5],[-7.2,-5],[-7.2,-4],[-2.6,2.5]],.25,P.air,g);flatShape([[0,-5],[4.4,-8],[4.4,-8.8],[0,-7.6],[-4.4,-8.8],[-4.4,-8]],.2,P.air,g);
   for(const s of[-1,1]){const f=bx(g,.15,2,2,P.acc,s*2,1.2,-6);f.rotation.z=-s*.45;cy(g,.7,.7,2,0x222222,s*1.3,-.1,-7.6,PI/2);}return{g,mz:[mz(g,.8,.3,7),mz(g,3,-.5,0),mz(g,0,-1,0)]};},
  bomber(t){const P=pal(t),g=grp(),b=grp(g);b.scale.setScalar(.8);bx(b,3.4,2.4,24,P.air,0,0,-3);const n=new THREE.Mesh(new THREE.ConeGeometry(1.5,11,8),mat(P.air));n.rotation.x=PI/2;n.position.z=14;n.castShadow=true;b.add(n);
   flatShape([[0,4],[4,-1],[15,-9],[15,-11],[4,-7],[0,-8],[-4,-7],[-15,-11],[-15,-9],[-4,-1]],.45,P.air,b);flatShape([[0,-10],[6,-15],[6,-16.5],[0,-15],[-6,-16.5],[-6,-15]],.3,P.air,b);bx(b,.4,6,5,P.acc,0,4,-12.5);for(const s of[-1,1])cy(b,.95,.95,2,0x222222,s*1,0,-15.6,PI/2);
   return{g,mz:[mz(g,0,-2,0),mz(g,0,-2,0)]};},
  uh60(t){const P=pal(t),g=grp();cy(g,1.5,1.5,8,P.body,0,0,.6,PI/2);bx(g,2.1,1.3,1.5,0x26323c,0,.2,4.6);cy(g,.45,.8,8,P.body,0,.5,-7,PI/2);bx(g,.2,2.6,1.4,P.body,0,1.6,-10.6);bx(g,1.8,.9,3.6,P.dark,0,1.7,.6);bx(g,3.04,.4,1.2,P.acc,0,0,-2);for(const s of[-1,1]){cy(g,.4,.4,3.4,P.dark,s*1.8,-.6,.2,PI/2);cy(g,.4,.4,.3,0x222222,s*1.6,-1.5,-.8,0,PI/2);}
   const rotor=grp(g,0,2.4,.6);for(let k=0;k<3;k++){const m=bx(rotor,19,.08,.5,0x1e1e1e);m.rotation.y=k*PI/3;}const tr=grp(g,.35,2.6,-10.8);bx(tr,.06,3.4,.25,0x1e1e1e);bx(tr,.06,.25,3.4,0x1e1e1e);const tu=grp(g,1.6,-.2,1.8),pv=grp(tu);cy(pv,.08,.08,1.2,0x222222,0,0,.6,PI/2);
   return{g,turret:tu,pivot:pv,rotor,tr,mz:[mz(pv,0,0,1.3)],maxE:.6};}},
};
const buildUnit=(ty,t)=>((BUILD_F[TEAM[t].fac]||{})[ty]||BUILD[ty])(t);
// ---- point defences ----
Object.assign(SBUILD,{
 ciws(t){const P=pal(t),g=grp();bx(g,3,1,7,P.dark,0,.9,0);wheels(g,1.4,[-2.4,2.4],.5);const tu=grp(g,0,1.5,0);bx(tu,1.8,1.6,1.6,P.body,0,.8,0);bx(tu,1.82,.25,1.62,P.acc,0,1.2,0);cy(tu,.75,.75,1.9,0xe4e6e0,0,2.6,0);const pv=grp(tu,0,1.3,.6);cy(pv,.17,.17,2.4,0x222222,0,0,1.2,PI/2);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,2.5)]};},
 pd(t){const P=pal(t),g=grp();bx(g,3,1,8,P.dark,0,1,0);wheels(g,1.4,[-2.8,-1.4,2.6],.55);const tu=grp(g,0,1.6,-.6);bx(tu,1.4,.6,1.4,P.dark);const L=grp(tu,0,.6,-1);L.rotation.x=-.6;for(let a=-1;a<=1;a++)for(let b=0;b<2;b++)bx(L,.75,.75,4.2,P.body,a*.85,.4+b*.85,1.6);bx(L,2.6,.2,.6,P.acc,0,1.75,1);return{g,turret:tu,mz:[mz(tu,0,3,2)]};},
 abm(t){const P=pal(t),g=grp();bx(g,3.4,1.2,12,P.dark,0,1.2,0);bx(g,3.2,2.2,2.4,P.body,0,2.6,5);wheels(g,1.6,[-4.6,-3.2,-1.8,3,4.6],.7);const tu=grp(g,0,2,-3);const L=grp(tu,0,.4,-1);L.rotation.x=-1;for(let a=0;a<4;a++)for(let b=0;b<2;b++)cy(L,.38,.38,7,P.body,-1.2+a*.8,.4+b*.8,3,PI/2);bx(L,3.4,.2,.8,P.acc,0,1.7,3);return{g,turret:tu,mz:[mz(tu,0,6,1)]};},
});
