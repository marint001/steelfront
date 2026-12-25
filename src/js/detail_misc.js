'use strict';
// Detailed models: soldiers and buildings. Helpers and conventions are in detail.js.
{
const V3=(x,y,z)=>new THREE.Vector3(x,y,z);
// a rod or limb between two points
function rod(p,a,b,r1,r2,m,seg=8){const A=V3(...a),B=V3(...b),d=B.clone().sub(A),M=new THREE.Mesh(new THREE.CylinderGeometry(r2,r1,d.length(),seg),m);M.position.copy(A).add(B).multiplyScalar(.5);M.quaternion.setFromUnitVectors(V3(0,1,0),d.normalize());p.add(M);return M;}
function ball(p,rx,ry,rz,m,x,y,z,a=10,b=7,cut=Math.PI){const M=new THREE.Mesh(new THREE.SphereGeometry(1,a,b,0,Math.PI*2,0,cut),m);M.scale.set(rx,ry,rz);M.position.set(x,y,z);p.add(M);return M;}
// upright body through rings [y,halfWidth,halfDepth,centreZ?,squareness?]
function column(p,R,m,seg=14){const M=tube(p,R.map(r=>[r[0],r[1],r[2],-(r[3]||0),0,r[4]||2.6]),m,seg)||p.children[p.children.length-1];M.rotation.x=-Math.PI/2;return M;}

// ================= soldiers =================
const GUN={ // l: barrel end, mag: straight or curved, hg: hand guard, st: stock
 m4:{hg:0x35352f,st:0x25261f,mag:0x4a4636,opt:true,laser:true},
 qbz:{hg:0x2b2d28,st:0x23251f,mag:0x2a2c26,curve:.25,opt:true},
 ak12:{hg:0x262723,st:0x232420,mag:0x2a2723,curve:.5,opt:true},
 m16:{hg:0x20211e,st:0x20211e,mag:0x3a3b38,carry:true},
 t56:{hg:0x7a4322,st:0x7a4322,mag:0x34332f,curve:.6,bay:true},
 akm:{hg:0x6b3a1c,st:0x6b3a1c,mag:0x3a3530,curve:.6},
 // sniper rifles: sn = long barrel with a big scope and a bipod
 m2010:{hg:0x6d6249,st:0x6d6249,mag:0x2b2b28,sn:.3},qbu202:{hg:0x3c4034,st:0x3c4034,mag:0x2b2b28,sn:.32},sv98:{hg:0x4a4f38,st:0x4a4f38,mag:0x2b2b28,sn:.28},m21:{hg:0x5b3b22,st:0x5b3b22,mag:0x2b2b28,sn:.18},svd:{hg:0x6b3a1c,st:0x6b3a1c,mag:0x34332f,curve:.25,sn:.24}};
function rifle(p,o,lo){const mt=dm('metal',0x262724),hg=dm('plain',o.hg),st=dm('plain',o.st),mg=dm('metal',o.mag);
 if(lo){box(p,.05,.09,.9,mt,0,0,.25);return;}
 cbox(p,.045,.075,.27,mt,0,0,.06,.008);cbox(p,.055,.065,.24,hg,0,.008,.32,.012);cyl(p,.0125,.011,.32,mt,0,.012,.58,'z',8);cyl(p,.018,.018,.05,mt,0,.012,.735,'z',8);cyl(p,.009,.009,.2,mt,0,.036,.42,'z',6);
 const g=cbox(p,.032,.11,.045,st,0,-.085,-.03,.008);g.rotation.x=.3;box(p,.012,.012,.08,mt,0,-.056,.035);
 prism(p,[[-.08,.03],[-.34,.02],[-.35,-.1],[-.31,-.1],[-.2,-.035],[-.08,-.03]],-.02,.02,st,.004);
 if(o.curve){for(let k=0;k<4;k++){const a=k*o.curve*.33,q=cbox(p,.026,.06,.06,mg,0,-.06-k*.047,.125+k*k*o.curve*.018,.005);q.rotation.x=-a;}}else{const q=cbox(p,.026,.17,.06,mg,0,-.11,.125,.005);q.rotation.x=-.12;}
 if(o.sn){cyl(p,.0135,.0115,o.sn+.05,mt,0,.012,.73+o.sn/2,'z',8);cyl(p,.021,.021,.09,mt,0,.012,.76+o.sn,'z',8);cyl(p,.017,.017,.26,mt,0,.088,.1,'z',10);cyl(p,.028,.019,.08,mt,0,.088,.26,'z',12);cyl(p,.022,.022,.06,mt,0,.088,-.05,'z',10);cyl(p,.024,.024,.004,dm('glass',0x3a4a5a),0,.088,.302,'z',10);for(const z of[.04,.16])box(p,.02,.04,.025,mt,0,.06,z);for(const s of[-1,1])rod(p,[s*.012,-.015,.42],[s*.03,-.03,.66],.006,.005,mt,5);}
 else if(o.opt){box(p,.022,.012,.36,mt,0,.045,.16);cbox(p,.045,.055,.09,mt,0,.082,.09,.012);cyl(p,.019,.019,.004,dm('glass',0x3a5a52),0,.084,.137,'z',10);cbox(p,.035,.03,.06,mt,0,.066,.38,.006);cbox(p,.03,.085,.035,st,0,-.06,.34,.008);}
 else{box(p,.008,.045,.012,mt,0,.055,.66);box(p,.02,.018,.03,mt,0,.05,.17);}
 if(o.carry){box(p,.016,.016,.2,mt,0,.092,.05);for(const z of[-.04,.13])box(p,.016,.06,.02,mt,0,.062,z);}
 if(o.bay)cyl(p,.006,.006,.24,dm('metal',0x8a8c88),0,-.018,.55,'z',5);
 if(o.laser)cbox(p,.025,.025,.06,dm('plain',0x5a5240),-.035,.02,.37,.005);
}
function soldier(t,lo,o){const P=pal(t),g=new THREE.Group(),b=grp(g);b.scale.setScalar(1.25);
 const cl=dm('paint',P.body),kit=dm('plain',t===1&&TEAM[0].fac===TEAM[1].fac?0x7d6c4a:o.kit),dk=dm('plain',o.dark),bt=dm('plain',o.boot),tm=dm('team',P.acc),face=dm('plain',o.face),mt=dm('metal',0x2b2c29),gl=dm('plain',o.glove);
 const gun=grp(b,.13,1.36,.22),G=GUN[o.gun];rifle(gun,G,lo);
 if(lo){for(const s of[-1,1])rod(b,[s*.1,.95,0],[s*.13,.02,s*-.14],.1,.07,cl,4);box(b,.42,.62,.27,kit,0,1.22,0);box(b,.44,.1,.29,tm,0,.93,0);rod(b,[-.24,1.46,0],[.1,1.33,.5],.07,.05,cl,4);rod(b,[.25,1.46,0],[.15,1.28,.2],.07,.06,cl,4);cyl(b,.09,.09,.2,face,0,1.63,.02,'y',5);cyl(b,.15,.12,.17,cl,0,1.77,0,'y',6);box(b,.34,.42,.17,dk,0,1.24,-.22);rod(b,[-.27,1.0,-.22],[-.12,1.75,-.27],.05,.05,mt,4);const m=mz(gun,0,0,.75);return{g,pivot:gun,mz:[m,m],camoScale:4,dust:.35};}
 // legs: left foot forward, knees slightly bent
 for(const[s,f]of[[-1,.17],[1,-.15]]){const hip=[s*.095,.94,0],kn=[s*.125,.52,f*.55+.05],an=[s*.13,.12,f],up=[.94,0],rest=Math.atan2(f,.82),ph=s<0?0:Math.PI;let n0=b.children.length;
  rod(b,an,kn,.055,.078,cl,12);ball(b,.066,.05,.07,cl,s*.13,.17,f+.005);
  tube(b,[[f-.085,.035,.05,.055],[f-.05,.048,.06,.06],[f+.03,.05,.062,.062],[f+.12,.052,.035,.037],[f+.185,.04,.026,.03],[f+.205,.015,.015,.028]].map(q=>[q[0],q[1],q[2],q[3],s*.13]),bt,10);cyl(b,.053,.056,.14,bt,s*.13,.13,f,'y',10);box(b,.1,.02,.3,dk,s*.13,.01,f+.055);
  if(o.pads){const q=cbox(b,.12,.15,.05,kit,kn[0],kn[1],kn[2]+.07,.018);q.rotation.x=.12;}legTag(b,n0,up,rest,ph,[kn[1],kn[2]]);n0=b.children.length;
  rod(b,kn,hip,.08,.108,cl,12);ball(b,.082,.085,.085,cl,...kn);cbox(b,.045,.15,.13,cl,s*.205,.74,f*.25+.01,.012);legTag(b,n0,up,rest,ph);}
 // hips, belt, trunk
 column(b,[[.84,.13,.1],[.92,.18,.125],[1.02,.17,.115],[1.2,.185,.12],[1.38,.205,.125],[1.5,.17,.1],[1.545,.075,.07]],cl,16);cyl(b,.06,.055,.1,face,0,1.57,.005,'y',10);
 column(b,[[.96,.187,.13],[1.01,.187,.13]],dk,16);cbox(b,.05,.04,.02,mt,0,.985,.132,.005);
 // team colour: armbands, a patch on the pack and a band on the helmet
 if(o.vest){column(b,[[1.06,.185,.135,0,3],[1.1,.205,.155,0,3.4],[1.36,.205,.158,0,3.4],[1.46,.15,.135,0,3]],kit,16);for(const s of[-1,1])cbox(b,.075,.03,.24,kit,s*.125,1.505,0,.012);
  for(let k=-1;k<=1;k++){cbox(b,.085,.15,.045,kit,k*.095,1.15,.175,.012);box(b,.02,.06,.01,dk,k*.095,1.2,.2);}for(let k=0;k<3;k++)box(b,.3,.012,.008,dk,0,1.27+k*.04,.158);cbox(b,.07,.14,.05,dk,-.13,1.36,.165,.01);rod(b,[-.14,1.42,.165],[-.17,1.72,.12],.005,.003,dk,4);cbox(b,.1,.06,.02,tm,.06,1.37,.165,.004);
  for(const s of[-1,1])cbox(b,.05,.16,.12,kit,s*.215,1.13,.03,.014);}
 else{for(const s of[-1,1]){rod(b,[s*.12,1.02,.125],[s*.12,1.49,.1],.02,.02,kit,5);rod(b,[s*.12,1.49,.1],[s*.1,1.5,-.12],.02,.02,kit,5);cbox(b,.1,.14,.055,kit,s*.115,1.0,.15,.014);}
  if(o.chest)for(let k=-1;k<=1;k++){cbox(b,.09,.21,.05,kit,k*.1,1.2,.145,.014);box(b,.085,.06,.012,dk,k*.1,1.27,.173);cyl(b,.01,.01,.02,mt,k*.1,1.24,.18,'z',5);}cbox(b,.06,.13,.09,dk,-.2,.95,.04,.02);cyl(b,.055,.055,.15,kit,.19,.93,-.08,'y',10);}
 // arms: the hands hold the rifle and move with it
 const sh=s=>[s*.225,1.455,0];
 for(const[s,el,ha]of[[-1,[-.24,1.2,.21],[.11,1.36,.56]],[1,[.32,1.18,.07],[.15,1.275,.2]]]){ball(b,.075,.08,.078,cl,...sh(s));rod(b,el,sh(s),.052,.072,cl,12);ball(b,.056,.056,.056,cl,...el);
  const L=q=>[q[0]-.13,q[1]-1.36,q[2]-.22];rod(gun,L(ha),L(el),.034,.052,cl,10);ball(gun,.036,.042,.055,gl,...L([ha[0]+(s<0?.02:0),ha[1]-(s<0?.03:0),ha[2]+.02]),8,6);if(s<0)for(let k=0;k<3;k++)cbox(gun,.018,.05,.018,gl,.035,.005,.3+k*.022,.004);
  const a=sh(s).map((v,i)=>v+(el[i]-v)*.38),c=sh(s).map((v,i)=>v+(el[i]-v)*.62);rod(b,a,c,.071,.067,tm,12);if(o.pads)ball(b,.062,.062,.05,kit,el[0],el[1],el[2]-.02,8,6);}
 // head
 const h=grp(b,0,1.69,.015);h.rotation.y=-.08;ball(h,.078,.105,.092,face,0,0,0,14,10);cbox(h,.022,.035,.03,face,0,-.012,.095,.008);cbox(h,.09,.05,.05,face,0,-.075,.045,.018);for(const s of[-1,1]){ball(h,.014,.026,.018,face,s*.08,-.01,-.005,6,5);box(h,.022,.008,.004,dm('plain',0x2a1e16),s*.03,.012,.089);box(h,.03,.006,.006,dm('plain',0x2a1e16),s*.03,.03,.089);}box(h,.035,.006,.004,dm('plain',0x8a5a48),0,-.052,.09);
 const hm=o.cap?cl:o.cover?cl:kit;
 if(o.helmet==='high'){ // modern high-cut helmet with headset and night vision mount
  ball(h,.112,.12,.132,hm,0,.03,-.008,18,10,1.75);cbox(h,.2,.03,.03,hm,0,.028,.1,.01);for(const s of[-1,1]){cyl(h,.04,.04,.035,dk,s*.098,-.012,0,'x',12);box(h,.014,.022,.13,dk,s*.112,.045,-.01);rod(h,[s*.1,.01,.05],[s*.03,-.1,.06],.005,.005,dk,4);}
  cbox(h,.045,.045,.025,dk,0,.085,.118,.006);for(const s of[-1,1])cyl(h,.017,.019,.06,dk,s*.026,.135,.125,'z',8);cbox(h,.05,.035,.03,dk,0,.12,.105,.006);cbox(h,.07,.05,.04,dk,0,.06,-.137,.01);rod(h,[-.09,-.03,.04],[-.03,-.065,.095],.005,.005,dk,4);}
 else if(o.helmet==='round'){ball(h,.122,.13,.142,hm,0,.02,-.005,18,10,1.72);for(const s of[-1,1])ball(h,.03,.055,.06,hm,s*.1,-.01,-.015,8,6);const q=cbox(h,.17,.05,.03,dk,0,.075,.13,.012);q.rotation.x=-.45;const w=cbox(h,.15,.036,.01,dm('glass',0x2a3a40),0,.082,.145,.004);w.rotation.x=-.45;for(const s of[-1,1])rod(h,[s*.09,-.02,.03],[s*.02,-.115,.05],.005,.005,dk,4);}
 else if(o.helmet==='pot'){ball(h,.128,.135,.15,hm,0,.02,0,18,10,1.62);const r=cyl(h,.142,.13,.022,hm,0,.012,.004,'y',18);r.scale.z=1.14;for(const s of[-1,1])rod(h,[s*.09,-.0,.03],[s*.02,-.115,.05],.005,.005,dk,4);}
 else if(o.cap){const c=cyl(h,.1,.112,.075,cl,0,.075,-.005,'y',16);c.scale.z=1.15;cbox(h,.15,.012,.09,cl,0,.045,.125,.005);const st=cyl(h,.013,.013,.006,dm('plain',0xb02018),0,.085,.118,'z',5);st.rotation.y=.3;}
 {const r=cyl(h,o.cap?.103:.13,o.cap?.106:.128,.022,tm,0,o.cap?.055:.045,o.cap?-.005:-.005,'y',18);r.scale.z=o.cap?1.15:o.helmet==='high'?1.02:1.13;if(o.helmet==='high')r.scale.x=.88;}
 // pack with bedroll, bottle, patch
 const k=grp(b,0,1.22,-.2);cbox(k,.32,.4,.16,dk,0,.02,-.03,.045);cbox(k,.24,.16,.07,dk,0,-.06,-.13,.025);cbox(k,.3,.09,.19,dk,0,.2,-.035,.03);for(const s of[-1,1]){cbox(k,.06,.19,.11,dk,s*.18,-.05,-.03,.02);box(k,.018,.36,.008,kit,s*.08,.05,-.115);}cbox(k,.15,.07,.01,tm,0,.14,-.13,.003);cyl(k,.06,.06,.36,kit,0,-.21,-.03,'x',12);for(const e of[-.1,.1])cyl(k,.063,.063,.02,dk,e,-.21,-.03,'x',12);
 // the rocket or missile launcher on the back
 const L=grp(b,-.1,1.32,-.36);L.rotation.set(0,0,.42);const lt=dm('plain',o.tube);
 if(o.at==='missile'){cyl(L,.062,.062,.95,lt,0,0,0,'y',14);for(const e of[-.49,.49])cyl(L,.08,.08,.09,dk,0,e,0,'y',14);cbox(L,.1,.17,.12,lt,.1,.06,-.01,.02);cyl(L,.028,.028,.02,dm('glass',0x25353c),.1,.1,-.075,'z',10);box(L,.012,.6,.012,dk,0,0,-.065);}
 else if(o.at==='law'){cyl(L,.042,.042,.66,lt,0,0,0,'y',12);for(const e of[-.33,.33])cyl(L,.047,.047,.04,dk,0,e,0,'y',12);box(L,.02,.12,.02,dk,.0,.1,-.045);}
 else if(o.at==='radio'){L.position.set(.06,1.36,-.33);L.rotation.set(0,0,0);cbox(L,.2,.3,.1,lt,0,0,0,.02);box(L,.14,.05,.01,dk,0,.1,-.055);cyl(L,.006,.004,.8,dk,.07,.55,0,'y',5);
  cbox(b,.13,.06,.09,dk,0,1.33,.2,.015);for(const s of[-1,1])cyl(b,.026,.03,.09,dk,s*.036,1.33,.25,'z',10);rod(b,[-.05,1.35,.19],[-.1,1.5,.06],.005,.005,dk,4);rod(b,[.05,1.35,.19],[.1,1.5,.06],.005,.005,dk,4);}
 else if(o.at==='ghillie'){ // strips of cloth and leaves over head, shoulders and back
  const cs=[dm('plain',0x5a5a34),dm('plain',0x474c2a),dm('plain',0x74683f)];let q=7;const R=()=>(q=(q*16807)%2147483647)/2147483647;ball(b,.15,.15,.165,cl,0,1.75,-.015,12,8,1.9);for(const s of[-1,1])ball(b,.12,.07,.12,cl,s*.17,1.5,-.02,8,5);
  for(let i=0;i<150;i++){const top=i<45,a=top?.5+R()*5.28:.9+R()*4.48,h=top?1.66+R()*.2:.98+R()*.56,w=top?.15-Math.max(0,h-1.76)*.7:h>1.4?.23-(h-1.4)*.5:.24,dp=top?w:w*.72+(Math.cos(a)<0?.16*-Math.cos(a):0),x=Math.sin(a)*w,z=Math.cos(a)*dp;const s=box(b,.02+R()*.02,.07+R()*.09,.008,cs[i%3],x,h,z);s.rotation.set(R()*.5-.25,a,R()*.9-.45);}}
 else{cyl(L,.024,.024,.85,mt,0,-.05,0,'y',10);cyl(L,.05,.026,.1,mt,0,-.5,0,'y',12);cyl(L,.034,.034,.26,dm('plain',o.wood),0,-.05,0,'y',10);cbox(L,.03,.1,.04,dm('plain',o.wood),.0,.12,-.05,.008);cyl(L,.022,.055,.1,dm('plain',0x55603c),0,.42,0,'y',12);cyl(L,.055,.008,.2,dm('plain',0x55603c),0,.57,0,'y',12);}
 const m=mz(gun,0,.01,.77+(G.sn?G.sn+.03:0));return{g,pivot:gun,mz:[m,m],camoScale:4,dust:.35};}
const SO={
 us:[{gun:'m4',vest:1,pads:1,helmet:'high',cover:1,at:'missile',tube:0x4b5238,kit:0x7a6f50,dark:0x3f3b2b,boot:0x7a6445,glove:0x4a4334,face:0xb98a68},{gun:'m16',helmet:'pot',cover:1,at:'law',tube:0x4a5434,kit:0x4e5434,dark:0x3c4229,boot:0x1f1d1a,glove:0xb98a68,face:0xb98a68}],
 cn:[{gun:'qbz',vest:1,pads:1,helmet:'high',cover:1,at:'missile',tube:0x4a5140,kit:0x5b5d43,dark:0x35372a,boot:0x4d3f2c,glove:0x33332a,face:0xc79a72},{gun:'t56',chest:1,helmet:'cap',cap:1,at:'rpg',wood:0x6b4a2c,tube:0x4a4f3c,kit:0x77704b,dark:0x5b5f3c,boot:0x2c3524,glove:0xc79a72,face:0xc79a72}],
 ru:[{gun:'ak12',vest:1,pads:1,helmet:'round',cover:1,at:'missile',tube:0x485238,kit:0x565b3e,dark:0x33362a,boot:0x25221d,glove:0x2a2b25,face:0xc09276},{gun:'akm',chest:0,helmet:'pot',at:'rpg',wood:0x5b3a20,tube:0x5b4a30,kit:0x5a5c3c,dark:0x6c6444,boot:0x1c1a18,glove:0xc09276,face:0xc09276}]};
for(const f of['us','cn','ru']){DETAIL[f].inf=(t,lo)=>soldier(t,lo,SO[f][0]);DETAIL[f].inf_old=(t,lo)=>soldier(t,lo,SO[f][1]);}
// sniper with net and long rifle, scout with binoculars and radio (special.js)
for(const[f,n,o]of[['us','m2010','m21'],['cn','qbu202','svd'],['ru','sv98','svd']]){DETAIL[f].snip=(t,lo)=>soldier(t,lo,{...SO[f][0],gun:n,at:'ghillie',vest:0,helmet:'cap',cap:1});DETAIL[f].snip_old=(t,lo)=>soldier(t,lo,{...SO[f][1],gun:o,at:'ghillie',chest:0,helmet:'cap',cap:1});
 DETAIL[f].scout=(t,lo)=>soldier(t,lo,{...SO[f][0],at:'radio',tube:0x3c4232});DETAIL[f].scout_old=(t,lo)=>soldier(t,lo,{...SO[f][1],at:'radio',tube:0x4a5036});}

// ================= buildings =================
// Each country builds in its own way: walls, trim and roofs. Foundations go 1.5 m into the ground for slopes.
const ST={
 us:{wall:0xb3a684,trim:0x857a5e,roof:0x6d6a5c,door:0x5c6048,conc:0x9b988c,steel:0x5a5f55,box:[0x6b7048,0x9a8a62,0x59604a]},
 cn:{wall:0xc4c5bb,trim:0x7f9188,roof:0x4f6670,door:0x4a6472,conc:0x9fa19a,steel:0x5f6a6c,box:[0x3f6b58,0x7d8a82,0x4d6070]},
 ru:{wall:0xb9a878,trim:0xd2cdbc,roof:0x55694f,door:0x4b5a42,conc:0x8e8d84,steel:0x565b52,box:[0x4a5a3a,0x6d5f45,0x5b6a58]}};
const M=f=>{const q=ST[f];return{f,wl:dm('plain',q.wall),tr:dm('plain',q.trim),rf:dm('plain',q.roof),dr:dm('metal',q.door),cn:dm('plain',q.conc),c2:dm('plain',0x77766d),st:dm('metal',q.steel),dk:dm('plain',0x24251f),gl:dm('glass',0x22323c),wh:dm('plain',0xd9d8cf),ye:dm('plain',0xc29a2c),rd:dm('plain',0xa03428),gr:dm('metal',0x8b8f8d),sb:dm('plain',0x9c8c66),bx:q.box.map(c=>dm('metal',c))};};
const slab=(p,w,d,m,x=0,z=0,y=.0,h=1.5)=>box(p,w,h,d,m,x,y-h/2,z);
// a wall face looking along +z of its own group: rows and columns of framed windows
function windows(p,m,w,y0,rows,n,rh,ww,wh,skip=[]){for(let r=0;r<rows;r++)for(let k=0;k<n;k++){if(r===0&&skip.includes(k))continue;const x=(k+.5)*w/n-w/2,y=y0+r*rh;box(p,ww+.24,wh+.24,.1,m.tr,x,y,.03);box(p,ww,wh,.06,m.gl,x,y,.07);box(p,.07,wh,.05,m.tr,x,y,.1);box(p,ww+.5,.12,.28,m.tr,x,y-wh/2-.14,.12);}}
const side=(p,x,z,ry)=>{const g=grp(p,x,0,z);g.rotation.y=ry;return g;};
function parapet(p,w,d,y,m,x=0,z=0,h=.7,t=.3){for(const s of[-1,1]){box(p,w,h,t,m,x,y+h/2,z+s*(d-t)/2);box(p,t,h,d-2*t,m,x+s*(w-t)/2,y+h/2,z);}}
// four-legged lattice mast from y0 to y1
function lattice(p,x,z,y0,y1,w0,w1,n,m,r=.06){const at=(k,i)=>{const t=k/n,w=(w0+(w1-w0)*t)/2;return[x+(i&2?-1:1)*w,y0+(y1-y0)*t,z+((i+1)&2?-1:1)*w];};
 for(let i=0;i<4;i++){rod(p,at(0,i),at(n,i),r,r*.8,m,5);for(let k=0;k<n;k++){const a=at(k,i),b=at(k+1,(i+1)%4);rod(p,k%2?at(k,(i+1)%4):a,k%2?at(k+1,i):b,r*.55,r*.55,m,4);if(k)rod(p,a,at(k,(i+1)%4),r*.55,r*.55,m,4);}}}
function flag(p,x,z,y0,h,tm,m){cyl(p,.09,.06,h,m.wh,x,y0+h/2,z,'y',8);ball(p,.14,.14,.14,m.ye,x,y0+h,z,8,6);let q=grp(p,x+.08,y0+h-1.3,z);for(let k=0;k<4;k++){const a=[.25,-.3,.28,-.2][k],s=grp(q,0,0,0);s.rotation.y=a;box(s,.95,2,.05,tm,.47,0,0);q=grp(s,.93,0,0);}}
function aircon(p,x,y,z,m,s=1){const g=grp(p,x,y,z);g.scale.setScalar(s);cbox(g,2,1.1,1.4,m.gr,0,.6,0,.05);cyl(g,.5,.5,.08,m.dk,0,1.17,0,'y',14);for(let k=0;k<5;k++)box(g,1.7,.05,.04,m.dk,0,.3+k*.16,.71);for(const e of[-.8,.8])box(g,.15,.12,1.4,m.dk,e,.05,0);}
function satdish(p,x,y,z,r,ry,m){const g=grp(p,x,y,z);g.rotation.y=ry;cyl(g,.12,.1,r*1.1,m.gr,0,r*.55,0,'y',8);const d=grp(g,0,r*1.1,0);d.rotation.x=-.7;tube(d,[[-.05,.1*r,.1*r,0],[.05*r,.45*r,.45*r,0],[.2*r,.8*r,.8*r,0],[.36*r,r,r,0]],m.wh,18);const k=cyl(d,r*.93,r*.93,.02,m.gr,0,0,.36*r,'z',18);k.material=dm('plain',0xb7b8b0);for(let i=0;i<3;i++){const a=i*2.09;rod(d,[Math.cos(a)*r*.8,Math.sin(a)*r*.8,.36*r],[0,0,r*.95],.03,.03,m.dk,4);}box(d,.18,.18,.2,m.dk,0,0,r*.95);}
function container(p,x,z,ry,c,m,y=0){const g=grp(p,x,y,z);g.rotation.y=ry;box(g,2.44,2.5,6.06,c,0,1.3,0);for(let k=0;k<13;k++)for(const s of[-1,1])box(g,.06,2.2,.2,c,s*1.24,1.3,-2.75+k*.458);for(const s of[-1,1])for(const e of[-3.0,3.0])box(g,.16,2.6,.16,c,s*1.18,1.3,e);for(const e of[-.6,.6]){box(g,1.1,2.25,.05,c,e,1.3,3.04);for(const q of[-.25,.25])cyl(g,.025,.025,2.3,m.gr,e+q,1.3,3.1,'y',5);}}
function tent(p,x,z,ry,l,c,m){const g=side(p,x,z,ry);prism(grp(g),[[-2,0],[-2.05,1.5],[0,2.9],[2.05,1.5],[2,0]],-l/2,l/2,c);box(g,.04,1.9,1.1,m.dk,l/2+.01,.95,0);for(const s of[-1,1])for(let k=0;k<4;k++)rod(g,[-l/2+k*l/3,1.5,s*2.05],[-l/2+k*l/3,0,s*3.1],.02,.02,m.dk,3);}
function sandbags(p,x,z,ry,w,m,rows=4){const g=side(p,x,z,ry);for(let r=0;r<rows;r++){const n=Math.floor(w/.62);for(let k=0;k<n-(r%2);k++)cbox(g,.58,.2,.36,m.sb,(k-(n-1-(r%2))/2)*.62,.1+r*.19,0,.07);}}
function door(p,m,x,w,h,z=.05,n=8){box(p,w+.5,h+.3,.14,m.tr,x,h/2+.1,z);box(p,w,h,.14,m.dr,x,h/2,z+.04);for(let k=1;k<n;k++)box(p,w,.05,.05,m.dk,x,k*h/n,z+.12);}
function stairs(p,x,z,w,n,h,m){for(let k=0;k<n;k++)box(p,w,h*(k+1),.35,m.cn,x,h*(k+1)/2,z-k*.35);}
function truckBits(p,m,xs,zs,r){for(const z of zs)for(const s of[-1,1]){cyl(p,r,r,.42,dm('rubber',0x1d1d1b),s*xs,r,z,'x',18);cyl(p,r*.55,r*.5,.06,m.st,s*(xs+.22),r,z,'x',12);cyl(p,r*.2,r*.18,.08,m.dk,s*(xs+.26),r,z,'x',8);}}
function low(p,L,m){for(const[w,h,d,x,y,z,c]of L)box(p,w,h,d,m[c],x,y,z);}
const SB={
 hq(f,t,lo){const m=M(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col);
  slab(g,33,26,m.cn,0,.5,.25,1.75);box(g,30,12,22,m.wl,0,6,0);box(g,18,6,14,m.wl,0,15,0);box(g,30.3,.9,22.3,tm,0,11.9,0);
  if(lo){for(let r=0;r<3;r++)box(g,30.1,1.5,22.1,m.gl,0,2.4+r*3.4,0);low(g,[[30.4,.4,22.4,0,12.3,0,'rf'],[18.1,2,14.1,0,15.4,0,'gl'],[18.6,.5,14.6,0,18.1,0,'rf'],[.7,16,.7,6,26,0,'st']],m);box(g,3.7,2,.1,tm,-9,22,8);return{g};}
  for(const y of[4.05,7.45])box(g,30.25,.35,22.25,m.tr,0,y,0);
  const F=side(g,0,11,0),B=side(g,0,-11,Math.PI),L=side(g,-15,0,-Math.PI/2),R=side(g,15,0,Math.PI/2);
  windows(F,m,30,2.3,3,9,3.4,1.7,1.7,[3,4,5]);windows(B,m,30,2.3,3,9,3.4,1.7,1.7,[1]);for(const q of[L,R])windows(q,m,22,2.3,3,6,3.4,1.7,1.7);door(B,m,-10,2.4,2.8,.05,5);
  // entrance
  const E=grp(g,0,0,11);stairs(E,0,4.6,9,3,.18,m);box(E,9,.5,3.2,m.cn,0,.25,2.1);box(E,5.4,3,.16,m.tr,0,2,.08);for(const s of[-1,1]){box(E,1.15,2.6,.1,m.gl,s*.62,1.85,.18);box(E,.8,2.6,.1,m.gl,s*1.95,1.85,.18);cyl(E,.03,.03,.8,m.gr,s*.15,1.8,.28,'y',6);}
  if(f==='cn'){for(const x of[-3.9,-1.4,1.4,3.9])cyl(E,.32,.3,7.2,m.wh,x,4.1,3.2,'y',14);box(E,10.2,.9,4.6,m.wh,0,8.1,1.9);box(E,10.6,.25,5,m.rf,0,8.6,1.9);const s=cyl(E,.8,.8,.1,m.rd,0,8.1,4.26,'z',5);s.rotation.z=0;for(const e of[-1,1])cbox(E,.9,1.1,.9,m.cn,e*5.4,.55,4.4,.1);}
  else if(f==='ru'){for(const x of[-3.6,3.6])box(E,.8,3.6,.8,m.wh,x,1.8,3.3);box(E,8.6,.5,4.2,m.wh,0,3.8,1.8);loft(E,[[[-4.4,4.05,3.95],[4.4,4.05,3.95],[4.4,4.05,-.05],[-4.4,4.05,-.05]],[[-.5,5.6,1.9],[.5,5.6,1.9],[.5,5.6,-.05],[-.5,5.6,-.05]]],m.rf);const s=cyl(E,.55,.55,.12,m.rd,0,7.6,.12,'z',5);}
  else{for(const x of[-3.8,3.8])cbox(E,.6,3.3,.6,m.tr,x,1.65,3.4,.05);cbox(E,9,.45,4.4,m.tr,0,3.5,1.9,.06);box(E,5,.7,.1,m.dk,0,4.2,3.9);for(const s of[-1,1])for(let k=0;k<4;k++){const q=grp(g,s*(6.8+k*2.05),0,15.2);loft(q,[[[-1,0,-.75],[1,0,-.75],[1,0,.75],[-1,0,.75]],[[-1,.35,-.7],[1,.35,-.7],[1,.35,.7],[-1,.35,.7]],[[-1,.7,-.18],[1,.7,-.18],[1,.7,.18],[-1,.7,.18]],[[-1,3.2,-.12],[1,3.2,-.12],[1,3.2,.12],[-1,3.2,.12]]].map(r=>r.map(v=>[v[0]*.98,v[1],v[2]])),m.cn);}}
  // main roof
  parapet(g,30,22,12.3,m.tr);box(g,29,.1,21,m.rf,0,12.32,0);for(const[x,z,s]of[[-12,-7,1.3],[-12,-3,1.3],[12,-7,1.3],[12,3,1]])aircon(g,x,12.35,z,m,s);satdish(g,12,12.4,-1.5,1.5,.6,m);satdish(g,-12.2,12.4,2,1.1,-.5,m);
  // upper block
  windows(side(g,0,7,0),m,18,15.2,1,7,3,1.7,2.2);windows(side(g,0,-7,Math.PI),m,18,15.2,1,7,3,1.7,2.2);for(const s of[-1,1])windows(side(g,s*9,0,s*Math.PI/2),m,14,15.2,1,5,3,1.7,2.2);
  if(f==='us'){box(g,18.6,.5,14.6,m.tr,0,18.2,0);parapet(g,18,14,18.4,m.tr,0,0,.5);}else if(f==='cn'){loft(g,[[[-10.2,18,-8.2],[10.2,18,-8.2],[10.2,18,8.2],[-10.2,18,8.2]],[[-9.4,18.7,-7.4],[9.4,18.7,-7.4],[9.4,18.7,7.4],[-9.4,18.7,7.4]],[[-6,20.4,-1.2],[6,20.4,-1.2],[6,20.4,1.2],[-6,20.4,1.2]]],m.rf);box(g,12.6,.35,.35,m.tr,0,20.5,0);}
  else loft(g,[[[-9.6,18,-7.6],[9.6,18,-7.6],[9.6,18,7.6],[-9.6,18,7.6]],[[-9.6,18.3,-7.6],[9.6,18.3,-7.6],[9.6,18.3,7.6],[-9.6,18.3,7.6]],[[-5.4,20.3,-.4],[5.4,20.3,-.4],[5.4,20.3,.4],[-5.4,20.3,.4]]],m.rf);
  lattice(g,6,0,18.2,33,1.5,.5,8,m.st,.07);cyl(g,.04,.02,3,m.gr,6,34.3,0,'y',5);for(const[y,a]of[[25,.4],[27.5,2.4],[30,4.2]]){const q=grp(g,6,y,0);q.rotation.y=a;cyl(q,.55,.55,.3,m.wh,0,0,.8,'z',14);}for(const y of[26.3,31])for(let k=0;k<3;k++){const q=grp(g,6,y,0);q.rotation.y=k*2.09+.5;cbox(q,.28,1.7,.14,m.wh,0,0,.7,.03);}ball(g,.16,.16,.16,m.rd,6,33.1,0,8,6);
  flag(g,-9,8,12.3,12,tm,m);flag(g,-6.5,17.4,0,9,tm,m);flag(g,6.5,17.4,0,9,tm,m);
  // pipes, a generator and sandbagged posts at the corners
  for(const s of[-1,1])for(const z of[-10.6,10.6])cyl(g,.09,.09,12,m.gr,s*15.12,6,z,'y',6);cbox(g,2.2,2.2,4.4,m.bx[0],17.6,1.3,-6,.08);cyl(g,.12,.12,1,m.dk,17.6,2.9,-7,'y',8);for(let k=0;k<6;k++)box(g,.05,.08,2,m.dk,16.48,.8+k*.2,-5.6);
  for(const s of[-1,1]){sandbags(g,s*11.5,18.4,0,4,m,5);sandbags(g,s*13.4,17.3,Math.PI/2,2.4,m,5);}
  return{g};},
 depot(f,t,lo){const m=M(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col),arch=f==='us';slab(g,46,37,m.cn,-7,0,.12,1.62);
  const n=lo?6:18,arc=(rx,ry,y)=>{const a=[];for(let k=0;k<=n;k++){const q=k/n*Math.PI;a.push([Math.cos(q)*rx,y+Math.sin(q)*ry]);}return a;};
  for(const z of[-10,10]){const h=grp(g,0,0,z);
   if(arch){prism(h,arc(7.5,6.2,3.4).concat([[-7.5,0],[7.5,0]]),-14,14,m.rf);if(!lo)for(let k=0;k<=14;k++){const x=-13.9+k*1.985,P=arc(7.6,6.3,3.4);for(let i=0;i<n;i++)rod(h,[x,P[i][1],P[i][0]],[x,P[i+1][1],P[i+1][0]],.09,.09,m.gr,4);}}
   else{box(h,28,7,15,m.wl,0,3.5,0);prism(h,[[7.9,6.9],[7.9,7.15],[0,9.7],[-7.9,7.15],[-7.9,6.9]],-14.5,14.5,m.rf);if(!lo)for(let k=0;k<=19;k++)for(const s of[-1,1])rod(h,[-14.3+k*1.505,7.2,s*7.9],[-14.3+k*1.505,9.74,0],.05,.05,m.rf,4);}
   if(lo){box(h,.1,5.5,8,m.dr,14.05,2.8,0);box(h,8,5.8,.2,m.dr,4,2.9,arch?7.45:7.5);continue;}
   // big doors at both ends and on the long side
   for(const s of[-1,1]){const E=side(h,s*14,0,s*Math.PI/2);door(E,m,0,7,5.6,.05,12);for(const e of[-5.4,5.4]){box(E,1.5,1.1,.1,m.tr,e,2.6,.04);box(E,1.3,.9,.1,m.gl,e,2.6,.07);}cyl(E,.5,.5,.12,m.dk,0,7.5,.05,'z',14);for(let k=0;k<4;k++)box(E,.9,.05,.08,m.gr,0,7.2+k*.2,.1);box(E,.7,.35,.4,m.wh,0,6.35,.25);}
   const S=side(h,0,z>0?7.5:-7.5,z>0?0:Math.PI);if(arch){box(S,9.2,6.4,1.2,m.wl,4,3.2,-.35);box(S,9.8,.3,1.7,m.tr,4,6.5,-.2);}const D=grp(S,0,0,arch?.25:0);door(D,m,4,8,5.8,.05,12);door(D,m,-7,1.2,2.3,.02,3);if(arch){box(S,2.2,3,.9,m.wl,-7,1.5,-.25);}for(let k=0;k<3;k++){box(S,1.5,1,.12,m.tr,-12.5+k*3.2+(k>1?2.6:0),4.4,arch?-.35:.04);box(S,1.3,.8,.14,m.gl,-12.5+k*3.2+(k>1?2.6:0),4.4,arch?-.33:.06);}
   for(let k=0;k<3;k++){const x=-9+k*9;cyl(h,.55,.55,.5,m.gr,x,arch?9.75:9.9,0,'y',12);cyl(h,.8,.1,.35,m.gr,x,arch?10.15:10.3,0,'y',12);}}
  box(g,28.4,.8,.5,tm,0,arch?6.9:6.5,17.75);
  if(lo){low(g,[[2.5,2.6,6,-20,1.3,-3,'st'],[2.5,2.6,6,-26,1.3,-3,'st'],[2.5,5,6,-23,2.5,10,'dr'],[3,3,8,-23,2,-12,'gr']],m);return{g};}
  // yard: containers, a fuel tank, crates, a crane frame
  container(g,-19.5,-2,0,m.bx[0],m);container(g,-22.4,-2,0,m.bx[1],m);container(g,-22.4,-2,0,m.bx[2],m,2.62);container(g,-26,-1,.12,m.bx[0],m);container(g,-24,10,Math.PI/2,m.bx[1],m);container(g,-24,13,Math.PI/2,m.bx[2],m);
  const T=grp(g,-23,0,-12);cyl(T,1.5,1.5,8,m.wh,0,2.3,0,'x',20);for(const s of[-1,1]){ball(T,.5,1.5,1.5,m.wh,s*4,2.3,0,14,10);box(T,.5,1.6,2.4,m.cn,s*2.6,.8,0);cyl(T,1.52,1.52,.12,m.gr,s*2.6,2.3,0,'x',20);}cyl(T,.35,.35,.4,m.gr,0,3.9,0,'y',12);box(T,.9,1.5,.6,m.rd,0,.85,2.8);box(T,.6,.4,.02,m.dk,0,1.2,3.11);rod(T,[0,1.3,1.4],[0,1.0,2.5],.05,.05,m.dk,5);parapet(T,12,6.6,0,m.cn,0,0,.6,.25);
  for(let k=0;k<7;k++){const q=cbox(g,1.2,.9,1.6,k%2?m.sb:m.bx[k%3],-16.8+(k%3)*1.4,.57+(k>5?.92:0),5+Math.floor(k/3)*1.9*(k>5?0:1),.03);}for(let k=0;k<8;k++)cyl(g,.3,.3,.9,k%3?m.bx[0]:m.rd,-29+(k%4)*.68,.57,5+Math.floor(k/4)*.7,'y',12);
  for(const z of[-17.5,17.5])for(const x of[-28.5,14.5]){cyl(g,.12,.08,8,m.gr,x,4,z,'y',6);box(g,.9,.18,.4,m.wh,x,8,z);}
  return{g};},
 air(f,t,lo){const m=M(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col),as=dm('plain',0x3b3d3f),as2=dm('plain',0x4b4d4d),mk=dm('plain',0xe0e0d6),arch=f==='us';
  // runway, taxiway and apron
  box(g,300,1.4,30,as,60,-.4,-40);box(g,18,1.35,20,as2,0,-.4,-20);box(g,12,1.35,14,as2,150,-.4,-20);box(g,166,1.35,10,as2,73,-.4,-18);box(g,46,1.35,18,as2,0,-.4,22);
  for(let i=-5;i<=5;i++)box(g,12,.06,.9,mk,60+i*20,.31,-40);for(const s of[-1,1]){box(g,296,.06,.5,mk,60,.31,-40+s*13.8);for(let k=0;k<(lo?0:8);k++)box(g,14,.06,1.3,mk,60+s*138,.31,-40+(k-3.5)*3.1);if(!lo)for(const q of[-1,1])box(g,16,.06,3,mk,60+s*105,.31,-40+q*5);}
  box(g,36,8,28,m.wl,0,4,0);const n=lo?6:16,P=[[14.4,7.9],...(arch?Array.from({length:n+1},(_,k)=>[Math.cos(k/n*Math.PI)*14.2,8+Math.sin(k/n*Math.PI)*4.9]):[[14.4,8.4],[0,13]]),...(arch?[]:[[-14.4,8.4]]),[-14.4,7.9]];
  prism(g,P,-18.3,18.3,m.rf);box(g,24,7,.4,m.dr,0,3.7,14.1);box(g,36.4,.9,.8,tm,0,7.9,14.5);
  const T=grp(g,26,0,-14);
  if(lo){box(T,5,16,5,m.wl,0,8,0);box(T,7,2.6,7,m.gl,0,17.4,0);box(T,8,.5,8,m.rf,0,18.9,0);return{g};}
  if(!arch)for(let k=0;k<=18;k++)for(const s of[-1,1])rod(g,[-18+k*2,8.45,s*14.4],[-18+k*2,13.05,0],.07,.07,m.rf,4);else for(let k=0;k<=18;k++)for(let i=0;i<n;i++){const a=i/n*Math.PI,b=(i+1)/n*Math.PI;rod(g,[-18+k*2,8.02+Math.sin(a)*4.95,Math.cos(a)*14.25],[-18+k*2,8.02+Math.sin(b)*4.95,Math.cos(b)*14.25],.07,.07,m.gr,4);}
  // sliding doors with rails and windows
  for(let k=0;k<8;k++){const x=-10.5+k*3;box(g,2.9,6.9,.2,m.dr,x,3.65,14.35+(k%2)*.22);box(g,2.2,.9,.06,m.gl,x,5.7,14.49+(k%2)*.22);for(let r=0;r<3;r++)box(g,2.7,.08,.08,m.dk,x,1.4+r*1.5,14.5+(k%2)*.22);}box(g,33,.3,.9,m.st,0,7.3,14.5);
  for(const s of[-1,1]){const S=side(g,s*18,0,s*Math.PI/2);windows(S,m,28,5.2,1,7,3,2.4,1.4);door(S,m,-9,1.3,2.4,.04,3);for(let k=0;k<8;k++)box(S,.35,7.9,.3,m.tr,-13.8+k*3.94,4,.1);}const Bk=side(g,0,-14,Math.PI);windows(Bk,m,36,5.2,1,9,3,2.4,1.4);
  // control tower
  slab(T,11,11,m.cn,0,0,.15,1.6);box(T,9,3.6,8,m.wl,0,1.8,0);box(T,9.4,.35,8.4,m.tr,0,3.7,0);windows(side(T,0,4,0),m,9,2,1,4,3,1.3,1.2);const o=(r,y)=>Array.from({length:8},(_,k)=>[Math.cos((k+.5)*Math.PI/4)*r,y,Math.sin((k+.5)*Math.PI/4)*r]);
  loft(T,[o(2.6,3.6),o(2.2,14)],m.wl);loft(T,[o(2.2,14),o(3.9,15.3),o(3.9,15.9)],m.tr);loft(T,[o(3.2,15.9),o(3.75,18.3)],m.gl);loft(T,[o(4.3,18.3),o(4.3,18.65),o(2.6,19.2)],m.rf);for(const q of[0,1,2,3,4,5,6,7]){const a=o(3.24,15.9)[q],b=o(3.8,18.3)[q],c=o(4.3,16)[q],d=o(4.3,16)[(q+1)%8];rod(T,a,b,.08,.08,m.tr,4);rod(T,[c[0]*.9,15.9,c[2]*.9],[c[0],17,c[2]],.03,.03,m.gr,4);rod(T,[c[0],17,c[2]],[d[0],17,d[2]],.03,.03,m.gr,4);box(T,.7,1,.08,m.gl,0,5.5+q*1.05,q<8?2.45-q*.03:0);}
  cyl(T,.05,.03,4,m.gr,.8,21,.4,'y',5);cyl(T,.05,.03,3,m.gr,-.9,20.6,-.5,'y',5);const rb=grp(T,0,19.2,0);cyl(rb,.1,.1,.8,m.gr,0,.4,0,'y',8);cbox(rb,2.6,.4,.3,m.wh,0,.95,0,.05);
  // lights along the runway, parked fuel truck, windsock
  for(let k=0;k<=14;k++)for(const s of[-1,1])cbox(g,.3,.3,.3,k===0||k===14?m.rd:mk,-85+k*20.7,.42,-40+s*15.4,.05);
  const W=grp(g,-32,0,-22);cyl(W,.08,.06,6,m.wh,0,3,0,'y',6);const w=grp(W,0,5.9,0);w.rotation.y=.6;tube(w,[[0,.45,.45,0],[1.6,.33,.33,-.15]],m.rd,10);tube(w,[[1.6,.33,.33,-.15],[3,.2,.2,-.5]],m.wh,10);
  const K=grp(g,-24,0,16);K.rotation.y=.5;truckBits(K,m,1.05,[-2.6,-1.3,2.2],.5);box(K,2,.3,7.4,m.dk,0,.95,0);cbox(K,2.3,1.9,1.8,m.bx[0],0,2,2.8,.12);box(K,2,.7,.06,m.gl,0,2.5,3.72);tube(K,[[-3.8,.9,.7,1.95,0,3],[-3.6,1.15,.85,1.95,0,3],[1.5,1.15,.85,1.95,0,3],[1.7,.9,.7,1.95,0,3]],m.bx[0],16);
  flag(g,-21,16,0,10,tm,m);for(const x of[-8,0,8])aircon(g,x,0,-16.2,m);
  return{g};},
 radar(f,t,lo){const m=M(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col);slab(g,12,12,m.cn,0,0,1,2.5);box(g,12.15,.3,12.15,tm,0,.75,0);
  if(lo){box(g,2.6,15.4,2.6,m.st,0,8.5,0);box(g,2.6,2.4,4.4,m.bx[0],3.9,2.2,1.5);}
  else{lattice(g,0,0,1,15,4.4,2.4,7,m.st,.13);box(g,3.6,.25,3.6,m.st,0,15.05,0);for(const s of[-1,1])for(const[a,b]of[[[-1.8,s*1.8],[1.8,s*1.8]],[[s*1.8,-1.8],[s*1.8,1.8]]]){for(const y of[15.6,16.1])rod(g,[a[0],y,a[1]],[b[0],y,b[1]],.03,.03,m.gr,4);for(const k of[0,.5])rod(g,[a[0]+(b[0]-a[0])*k,15.1,a[1]+(b[1]-a[1])*k],[a[0]+(b[0]-a[0])*k,16.1,a[1]+(b[1]-a[1])*k],.03,.03,m.gr,4);}
   cyl(g,.8,.6,1.5,m.gr,0,15.9,0,'y',16);for(const s of[-1,1])rod(g,[s*.25,1,2.35],[s*.25,15,1.35],.03,.03,m.gr,4);for(let k=0;k<28;k++)box(g,.5,.03,.03,m.gr,0,1.4+k*.5,2.32-k*.0355);
   const C=grp(g,3.9,1,1);cbox(C,2.6,2.5,5,m.bx[0],0,1.4,0,.05);for(let k=0;k<9;k++)box(C,.05,2.2,.1,m.bx[0],1.32,1.4,-2.2+k*.55);box(C,.06,2,1,m.dk,-1.31,1.2,1.2);aircon(C,0,2.65,-1.2,m,.8);cbox(g,1.8,1.6,3,m.bx[1],-4.2,1.85,-2.5,.06);cyl(g,.1,.1,.8,m.dk,-4.2,3,-3.4,'y',8);for(let k=0;k<5;k++)box(g,1.4,.07,.04,m.dk,-4.2,1.4+k*.2,-.98);rod(g,[-3.5,1.1,-1.4],[-1.8,1.1,-.5],.06,.06,m.dk,5);
   for(let k=0;k<20;k++){const s=k%4,q=(k>>2)*2.8-5.6,x=s<2?q:(s===2?5.8:-5.8),z=s<2?(s?5.8:-5.8):q;cyl(g,.035,.035,1.5,m.gr,x,1.75,z,'y',5);}for(const y of[1.7,2.4])for(const s of[-1,1]){if(s<0||y<0)cyl(g,.02,.02,11.6,m.gr,0,y,s*5.8,'x',4);cyl(g,.02,.02,11.6,m.gr,s*5.8,y,0,'z',4);}}
  const d=grp(g,0,17,0),w=dm('metal',0xc4c7bf);
  if(f==='us'){ // flat electronically scanned panel
   const q=grp(d,0,.35,0);q.rotation.x=-.12;cbox(q,10.6,4.9,.5,w,0,0,.2,lo?.001:.08);if(!lo){box(q,10.1,4.4,.04,dm('plain',0x9a9d92),0,0,.47);for(let k=0;k<13;k++)box(q,.05,4.4,.05,w,-4.8+k*.8,0,.49);for(let k=0;k<5;k++)box(q,10.1,.05,.05,w,0,-1.8+k*.9,.49);for(const s of[-1,1]){for(const y of[-1.6,0,1.6])rod(q,[s*4.6,y,-.05],[s*.8,y*.4,-1.3],.07,.07,m.st,5);}cbox(q,2.4,1.8,1.3,m.bx[0],0,-.6,-.8,.05);box(q,8,.35,.3,m.gr,0,2.75,.2);}}
  else if(f==='cn'){ // curved reflector with feed horn
   const n=lo?6:16,pt=(a,b)=>{const x=(a-.5)*11,y=(b-.5)*4.8;return[x,y+.4,.045*x*x+.09*y*y-.4];};for(let i=0;i<n;i++)for(let j=0;j<(lo?2:4);j++){const J=lo?2:4,a=pt(i/n,j/J),b=pt((i+1)/n,j/J),c=pt((i+1)/n,(j+1)/J),e=pt(i/n,(j+1)/J),bk=v=>[v[0],v[1],v[2]-.09];loft(d,[[a,b,c,e],[a,b,c,e].map(bk)],w);}
   if(!lo){for(let i=0;i<=n;i+=2)for(let j=0;j<4;j++)rod(d,pt(i/n,j/4).map((v,k)=>k===2?v-.2:v),pt(i/n,(j+1)/4).map((v,k)=>k===2?v-.2:v),.06,.06,m.st,4);for(let i=0;i<n;i++)for(const j of[.15,.85])rod(d,pt(i/n,j).map((v,k)=>k===2?v-.3:v),pt((i+1)/n,j).map((v,k)=>k===2?v-.3:v),.06,.06,m.st,4);for(const s of[-1,1])rod(d,[s*1.4,-1.9,0],[0,-.6,3.9],.08,.06,m.st,6);cbox(d,1.4,.8,.7,m.dk,0,-.4,3.9,.06);cbox(d,2.2,1.4,1.3,m.bx[0],0,-.6,-1.2,.06);}else rod(d,[0,-1.8,0],[0,-.5,3.9],.12,.12,m.st,4);}
  else{ // long-wave array of dipoles on a frame
   for(const y of[-1.5,.4,2.3])box(d,11,.14,.14,m.st,0,y,0);for(let k=0;k<(lo?4:7);k++){const x=-5.4+k*(lo?3.6:1.8);box(d,.12,3.9,.12,m.st,x,.4,0);}
   if(lo)box(d,10.8,3.6,.05,w,0,.4,.8);else{for(let k=0;k<7;k++)for(const y of[-1.5,.4,2.3]){const x=-5.4+k*1.8;cyl(d,.05,.04,2.3,w,x,y,1.1,'z',6);for(const[z,l]of[[.35,1.5],[.9,1.3],[1.5,1.15],[2.1,1.0]])cyl(d,.03,.03,l,w,x,y,z,'y',5);}for(const s of[-1,1])for(const y of[-1.5,2.3])rod(d,[s*5.2,y,-.05],[0,-.2,-1.5],.05,.05,m.st,5);cbox(d,1.8,1.4,1.2,m.bx[0],0,-.6,-1.1,.06);}}
  cyl(d,.5,.5,1.6,m.gr,0,-.6,-.5,'y',lo?6:12);return{g,dish:d};},
 sam(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),dk=dm('plain',P.dark),rb=dm('rubber',0x1d1d1b);slab(g,22,16,m.cn,0,0,1,2.5);box(g,22.15,.3,16.15,tm,0,.75,0);
  const tu=grp(g,0,1,0),mzs=[];
  for(const x of[-5,5]){const v=grp(tu,x,0,-1);
   if(lo)box(v,2.6,1.1,8.4,pt,0,1.1,0);else{truckBits(v,m,1.15,f==='us'?[-3.4,-2.2]:[-3.6,-2.3,1.8,3.1],.55);box(v,1.1,.45,9,dk,0,.95,0);cbox(v,2.6,.3,8.6,pt,0,1.3,0,.04);for(const z of[-3.2,3.4])for(const s of[-1,1]){box(v,.9,.2,.25,m.st,s*1.6,.75,z);cyl(v,.07,.07,.7,m.gr,s*1.95,.4,z,'y',8);cyl(v,.25,.25,.06,m.st,s*1.95,.05,z,'y',12);}cbox(v,2.2,1.2,1.3,pt,0,2,3.5,.06);for(let k=0;k<5;k++)box(v,1.7,.06,.03,m.dk,0,1.7+k*.15,4.17);cyl(v,.9,.9,.2,m.st,0,1.5,-1,'y',20);cbox(v,.8,.5,.8,m.bx[1],-.7,1.7,1.9,.04);}
   const L=grp(v,0,2.2,-2.4);
   if(f==='us'){L.rotation.x=-.75;for(const a of[-1,1])for(const b of[0,1]){cbox(L,1.22,1.12,6.4,pt,a*.64,.2+b*1.18,2.6,lo?.001:.05);if(!lo){box(L,1.0,.9,.05,m.dk,a*.64,.2+b*1.18,5.81);for(let k=0;k<5;k++)cbox(L,1.28,1.18,.08,pt,a*.64,.2+b*1.18,-.3+k*1.45,.03);}}if(!lo){for(const s of[-1,1]){rod(v,[s*.6,1.6,.4],[s*.6,3.7,-.9],.09,.07,m.gr,8);}box(L,2.4,.2,6,m.st,0,-.45,2.6);cbox(L,.8,.4,.02,tm,.64,1.4,5.84,.003);}mzs.push(mz(L,0,.8,6.2));}
   else{L.rotation.x=-1.32;const D=f==='cn'?.46:.5;for(const a of[-1,1])for(const b of[0,1]){cyl(L,D,D,7.4,pt,a*.56,.15+b*1.08,3,'z',lo?7:20);if(!lo){for(const z of[-.5,1.2,2.9,4.6,6.2])cyl(L,D+.05,D+.05,.13,dk,a*.56,.15+b*1.08,z,'z',20);cyl(L,D-.02,D*.8,.12,f==='cn'?m.rd:m.gr,a*.56,.15+b*1.08,6.75,'z',20);}}if(!lo){box(L,1.7,.18,6.4,m.st,0,-.45,2.8);for(const z of[.2,2.4,4.6])box(L,2.2,.1,.18,m.st,0,-.42,z);for(const s of[-1,1])rod(v,[s*.5,1.5,1.6],[s*.5,5.2,-2.2],.1,.08,m.gr,8);}mzs.push(mz(L,0,.7,6.9));}}
  // radar vehicle
  const R=grp(tu,0,0,5);if(lo){box(R,2.8,1.6,5,pt,0,1.4,0);const q=box(R,3,3.2,.5,pt,0,3.6,.4);q.rotation.x=-.4;}
  else{truckBits(R,m,1.2,[-1.8,-.5,1.7],.55);box(R,1.2,.4,5.4,dk,0,.95,0);cbox(R,2.8,1.5,3.2,pt,0,1.9,-1,.06);cbox(R,2.6,1.7,1.5,pt,0,1.95,1.75,.12);box(R,2.2,.7,.05,m.gl,0,2.35,2.51);const q=grp(R,0,3.7,-.4);q.rotation.x=-.4;cbox(q,2.9,3,.5,pt,0,.3,.2,.06);if(f==='us'){cyl(q,1.2,1.2,.06,m.gr,0,.55,.47,'z',28);for(let k=0;k<5;k++)cyl(q,.16,.16,.05,m.gr,-1.0+k*.5,-.92,.47,'z',10);}else{cbox(q,2.5,2.6,.05,dm('plain',0x8d9484),0,.3,.46,.01);for(let k=0;k<8;k++){box(q,2.5,.025,.03,dk,0,-.85+k*.33,.49);box(q,.025,2.6,.03,dk,-1.1+k*.315,.3,.49);}rod(q,[-.9,-1.2,.5],[0,.1,2],.05,.04,dk,5);rod(q,[.9,-1.2,.5],[0,.1,2],.05,.04,dk,5);cbox(q,.5,.4,.4,dk,0,.1,2,.04);}box(R,1.5,.1,.03,tm,0,1.5,2.53);}
  if(!lo){sandbags(g,-9.4,6.9,0,3,m,5);for(const s of[-1,1])for(let k=0;k<4;k++){const c=cbox(g,1.2,1.35,1.2,m.sb,s*10.2,1.6,-6.6+k*1.3,.08);}for(const[a,b]of[[[-4,1.05,3],[-1.2,1.05,5]],[[4,1.05,3],[1.2,1.05,5]]])rod(g,a,b,.05,.05,m.dk,5);cbox(g,1.6,1.4,2.2,m.bx[0],8.6,1.7,5.6,.05);}
  mzs.length=1;return{g,turret:tu,mz:mzs};},
 port(f,t,lo){const m=M(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col),or=dm('metal',f==='ru'?0x5d7e8c:f==='cn'?0xb5502c:0xc8a23a);slab(g,28,24,m.cn,0,1,.12,1.62);
  if(f==='us')box(g,24,10,16,m.wl,0,5,0);else{box(g,24,8.4,16,m.wl,0,4.2,0);prism(g,[[8.4,8.2],[8.4,8.6],[0,10.9],[-8.4,8.6],[-8.4,8.2]],-12.5,12.5,m.rf);}box(g,24.25,.7,16.25,tm,0,7.8,0);
  box(g,14,.9,70,m.cn,0,1.55,45);const C=grp(g,6,0,30);
  if(lo){for(const z of[14,30,46,62,78])box(g,13,8,1.2,m.c2,0,-2.4,z);box(C,1.3,22,1.3,or,-3,13,0);box(C,2,2.6,3,or,-3,22,0);box(C,1.2,1.2,22,or,-3,24,8);box(g,24.1,2,16.1,m.gl,0,5,0);low(g,[[2.5,5,6,-4.5,4.6,60,'dr'],[2.5,2.6,6,4.6,3.3,64,'rd']],m);return{g};}
  if(f==='us')parapet(g,24,16,10,m.tr);else for(let k=0;k<=12;k++)for(const s of[-1,1])rod(g,[-12+k*2,8.65,s*8.4],[-12+k*2,10.95,0],.06,.06,m.rf,4);
  const F=side(g,0,8,0),B=side(g,0,-8,Math.PI);windows(F,m,24,5.6,1,7,3,2,1.5);windows(B,m,24,2.4,2,7,3.2,2,1.5);door(F,m,-5,4.4,4,.05,9);door(F,m,5,4.4,4,.05,9);for(const s of[-1,1]){const S=side(g,s*12,0,s*Math.PI/2);windows(S,m,16,2.4,2,5,3.2,1.8,1.5);cyl(g,.08,.08,8.4,m.gr,s*12.1,4.2,7.6,'y',6);}if(f==='us')for(const x of[-7,0,7])aircon(g,x,10,-3,m,1.2);satdish(g,8,f==='us'?10:9.2,4,1.1,.4,m);cyl(g,.07,.04,6,m.gr,-9,12.6,3,'y',5);
  // pier on piles, with fenders, bollards, rails, ladders and lamps
  for(let k=0;k<12;k++){const z=13+k*6;for(const x of[-5.8,-2,2,5.8])cyl(g,.45,.45,8,m.c2,x,-2.7,z,'y',10);box(g,13.4,.7,.9,m.c2,0,.9,z);for(const s of[-1,1]){cyl(g,.42,.42,1.3,dm('rubber',0x1d1d1b),s*7.15,.9,z,'z',12);cyl(g,.2,.16,.45,m.dk,s*6.4,2.2,z+3,'y',10);cyl(g,.26,.26,.12,m.dk,s*6.4,2.45,z+3,'y',10);}}
  for(const x of[-1.7,1.4])box(g,.12,.1,69,m.st,x+1.5,2.04,45);for(const s of[-1,1])box(g,.35,.22,70,m.ye,s*6.85,2.1,45);for(const z of[20,42,76]){cyl(g,.1,.07,7,m.gr,-6.5,5.4,z,'y',6);box(g,1.2,.15,.35,m.wh,-6,8.9,z);}
  // portal crane
  C.position.x=1.35;for(const s of[-1,1])for(const e of[-1,1]){rod(C,[s*1.55,2.4,e*3],[s*1.2,11,e*1.3],.28,.22,or,8);cbox(C,.5,.6,1.5,m.dk,s*1.55,2.35,e*3,.05);}for(const s of[-1,1])rod(C,[s*1.45,5,-2.5],[s*1.45,5,2.5],.14,.14,or,6);for(const e of[-1,1])rod(C,[-1.45,5,e*2.45],[1.45,5,e*2.45],.14,.14,or,6);cyl(C,1.7,1.7,.6,m.st,0,11.2,0,'y',20);
  const K=grp(C,0,11.5,0);K.rotation.y=.28;cbox(K,3,3.2,5.4,or,0,1.7,-1.6,.1);for(const s of[-1,1])for(let k=0;k<3;k++)box(K,.06,1,1,m.gl,s*1.51,2,-3.4+k*1.5);cbox(K,1.3,1.9,1.5,m.wh,1.1,1.6,1.9,.1);box(K,1.1,1.1,.05,m.gl,1.1,1.9,2.67);cbox(K,2.6,1.6,1.4,m.dk,0,1.2,-4.9,.08);for(const s of[-1,1])rod(K,[s*.9,3.2,-2.6],[0,11.5,-1.4],.16,.12,or,6);rod(K,[0,3.2,.8],[0,11.5,-1.4],.16,.12,or,6);
  const jb=grp(K,0,3,1.2);jb.rotation.x=-.52;const jl=22;for(const[a,b]of[[-.7,-.5],[.7,-.5],[0,.6]])rod(jb,[a,b,0],[a*.25,b*.3,jl],.12,.07,or,6);for(let k=0;k<11;k++){const q=1-k/11*.75,q2=1-(k+1)/11*.75,z=k*2,s=k%2?1:-1;rod(jb,[s*.7*q,-.5*q,z],[-s*.7*q2,-.5*q2,z+2],.05,.05,or,4);rod(jb,[s*.7*q,-.5*q,z],[0,.6*q2,z+2],.05,.05,or,4);rod(jb,[-s*.7*q,-.5*q,z],[0,.6*q2,z+2],.05,.05,or,4);}
  const tip=[0,3+22*Math.sin(.52),1.2+22*Math.cos(.52)];rod(K,[0,11.5,-1.4],tip,.04,.04,m.dk,4);rod(K,tip,[0,-4.5,tip[2]],.035,.035,m.dk,4);cbox(K,.5,.8,.35,m.ye,0,-4.6,tip[2],.06);cyl(K,.1,.1,.5,m.dk,0,-5.2,tip[2],'y',8);
  // cargo
  container(g,-4.6,57,0,m.bx[0],m,2);container(g,-4.6,57,0,m.bx[1],m,4.62);container(g,-4.6,64,0,m.bx[2],m,2);container(g,4.9,66,0,m.rd,m,2);container(g,-10,14.6,Math.PI/2,m.bx[1],m,.1);for(let k=0;k<5;k++)cbox(g,1.2,1,1.2,m.sb,4.4+(k%2)*1.35,2.5+(k>3?1:0),52+Math.floor(k/2)*1.4*(k>3?0:1),.03);flag(g,10.5,11,0,10,tm,m);
  return{g};},
 ciws(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),dk=dm('plain',P.dark),wh=dm('plain',0xd6d8d0),mt=dm('metal',0x2c2e2c),ship=f==='ru';
  if(lo&&ship){slab(g,6.4,6.4,m.cn,0,0,.45,1.95);cyl(g,1.7,1.5,1,m.st,0,.95,0,'y',10);}
  else if(lo){box(g,2.9,.8,f==='cn'?8.4:7,pt,0,1,0);if(f==='cn')box(g,2.6,1.6,1.6,pt,0,2,4.4);}
  else if(ship){slab(g,6.4,6.4,m.cn,0,0,.45,1.95);cyl(g,1.7,1.5,1,m.st,0,.95,0,'y',24);for(let k=0;k<12;k++){const a=k*Math.PI/6;cyl(g,.06,.06,.08,m.gr,Math.cos(a)*1.85,.48,Math.sin(a)*1.85,'y',6);}cyl(g,1.95,1.95,.1,m.st,0,.45,0,'y',24);for(const s of[-1,1]){sandbags(g,s*3,0,Math.PI/2,5,m,5);}cbox(g,1.2,1.3,.7,m.bx[0],2,1.1,-2.4,.05);rod(g,[2,.55,-2],[.8,.55,-1],.05,.05,m.dk,5);}
  else{truckBits(g,m,1.28,f==='cn'?[-3,-1.7,.9,3.6]:[-2.7,-1.45],.52);box(g,1.1,.45,f==='cn'?9:7.6,dk,0,.85,f==='cn'?.6:0);cbox(g,2.9,.28,7,pt,0,1.22,0,.04);for(const z of[-3.2,2.6])for(const s of[-1,1]){box(g,.8,.18,.22,m.st,s*1.75,.85,z);cyl(g,.06,.06,.8,m.gr,s*2.1,.45,z,'y',8);cyl(g,.24,.24,.06,m.st,s*2.1,.05,z,'y',12);}
   if(f==='cn'){cbox(g,2.6,1.8,1.7,pt,0,1.95,4.4,.12);box(g,2.2,.7,.05,m.gl,0,2.4,5.26);for(const s of[-1,1]){box(g,.05,.65,.8,m.gl,s*1.3,2.4,4.5);cyl(g,.1,.1,.05,wh,s*.95,1.35,5.27,'z',10);}box(g,1.8,.12,.06,tm,0,1.65,5.27);}else{cbox(g,1.9,1.2,1.1,pt,0,1.95,2.7,.06);for(let k=0;k<5;k++)box(g,1.5,.05,.03,m.dk,0,1.6+k*.16,3.27);rod(g,[.5,.8,3.6],[0,.6,5],.07,.07,m.st,6);rod(g,[-.5,.8,3.6],[0,.6,5],.07,.07,m.st,6);}
   cbox(g,1,.8,.8,m.bx[0],-.85,1.75,-3,.04);}
  const tu=grp(g,0,1.5,0);
  if(f==='us'){cyl(tu,.95,.95,.2,wh,0,0,0,'y',lo?8:24);for(const s of[-1,1])cbox(tu,.28,1.6,1.1,wh,s*.72,.85,0,lo?.001:.06);cyl(tu,.62,.62,1.4,wh,0,2.4,0,'y',lo?8:24);ball(tu,.62,.6,.62,wh,0,3.1,0,lo?8:24,lo?4:10,Math.PI/2);cyl(tu,.64,.64,.2,tm,0,1.85,0,'y',lo?8:24);if(!lo){cyl(tu,.64,.64,.05,m.gr,0,3.08,0,'y',24);cbox(tu,.4,.5,.5,wh,.95,1.5,.1,.04);cyl(tu,.1,.1,.1,m.gl,.95,1.55,.38,'z',12);for(const s of[-1,1])for(const y of[.4,.8,1.2])box(tu,.02,.06,.7,m.gr,s*.87,y,0);}}
  else if(f==='cn'){cbox(tu,2.1,1.5,2,pt,0,.8,-.2,lo?.001:.1);cbox(tu,1.4,.9,.9,pt,0,1.95,-.5,lo?.001:.06);box(tu,2.14,.2,2.04,tm,0,1.2,-.2);if(!lo){cyl(tu,.5,.5,.12,wh,.0,2.1,.02,'z',20);cyl(tu,.42,.3,.06,m.gr,0,2.1,.09,'z',20);cyl(tu,.1,.1,.4,m.gr,0,2.6,-.6,'y',10);cbox(tu,1.7,.35,.22,wh,0,2.9,-.6,.04);cbox(tu,.4,.4,.5,pt,.85,1.8,.3,.04);cyl(tu,.13,.13,.04,m.gl,.85,1.8,.57,'z',12);for(const s of[-1,1])cbox(tu,.35,.9,1.2,pt,s*1.2,.75,-.3,.06);}}
  else{cyl(tu,.9,1.05,.4,wh,0,.1,0,'y',lo?8:24);cbox(tu,1.2,1.7,1.3,wh,0,1.1,-.2,lo?.001:.12);box(tu,1.24,.18,1.34,tm,0,1.35,-.2);if(!lo){ball(tu,.42,.42,.42,wh,0,2.35,-.1,18,12);cyl(tu,.2,.2,.05,m.gl,0,2.35,.32,'z',16);cyl(tu,.09,.09,.05,m.gl,.22,2.2,.26,'z',10);cbox(tu,.5,.3,.4,wh,0,2.0,-.1,.04);}for(const s of[-1,1])for(const e of[0,1])cyl(tu,.13,.13,2.4,pt,s*(1.35+e*.34),1.75,.2,'z',lo?5:14);if(!lo)for(const s of[-1,1])box(tu,.9,.12,.3,wh,s*1,1.55,.1);}
  const pv=grp(tu,0,1.3,.6),gun=(x,y)=>{cyl(pv,.17,.17,lo?2.3:.7,mt,x,y,lo?1.2:.25,'z',lo?6:14);if(lo)return;for(let k=0;k<6;k++){const a=k*Math.PI/3;cyl(pv,.032,.028,1.9,mt,x+Math.cos(a)*.1,y+Math.sin(a)*.1,1.5,'z',7);}for(const z of[1.1,1.75,2.35])cyl(pv,.145,.145,.06,mt,x,y,z,'z',14);cyl(pv,.2,.2,.25,mt,x,y,-.05,'z',14);};
  if(ship){for(const s of[-1,1])gun(s*.85,0);if(!lo)cyl(pv,.12,.12,1.7,wh,0,0,-.1,'x',12);}else gun(0,0);if(!lo&&f==='us')cyl(pv,.34,.34,.7,wh,0,-.35,-.6,'x',18);
  return{g,turret:tu,pivot:pv,mz:[mz(pv,ship?.85:0,0,2.5)],camoScale:1.6};},
 pd(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),dk=dm('plain',P.dark);
  if(f==='ru'){ // Tor: tracked, launcher turret with its own radars
   const cr=[[3.4,.72,.32],[2.5,.38,.35],[-2.7,.38,.35],[-3.5,.72,.32]],tr=dm('rubber',0x34322d);prism(g,[[-3.7,.6],[-3.8,1.5],[3,1.5],[3.8,1.05],[3.2,.5]],-1.05,1.05,pt);prism(g,[[-3.85,1.1],[-3.85,1.65],[2.7,1.65],[3.85,1.2],[3.85,1.1]],-1.65,1.65,pt,lo?0:.04);
   for(const s of[-1,1]){if(lo){prism(g,trackPath(cr).filter((q,i)=>i%5===0),s*1.35-.27,s*1.35+.27,tr);continue;}for(let k=0;k<7;k++){const z=2.5-k*.867;cyl(g,.35,.35,.4,dm('rubber',0x1d1d1b),s*1.36,.38,z,'x',20);cyl(g,.26,.22,.05,pt,s*1.58,.38,z,'x',16);cyl(g,.09,.07,.06,m.st,s*1.62,.38,z,'x',8);}for(const z of[3.4,-3.5])cyl(g,.27,.27,.44,m.st,s*1.36,.72,z,'x',14);for(const[z,y,a]of trackPath(cr,.18)){const l=grp(g,s*1.36,y,z);l.rotation.x=-a;box(l,.54,.05,.14,tr);}box(g,.04,.35,7,pt,s*1.67,1.15,-.1);}
   if(!lo){for(const s of[-1,1]){cbox(g,.3,.18,.12,pt,s*1.2,1.5,3.3,.02);cyl(g,.07,.07,.03,m.wh,s*1.2,1.5,3.37,'z',10);}cbox(g,.8,.06,.6,pt,-.7,1.68,2.4,.02);for(let k=0;k<6;k++)box(g,1.4,.04,.06,m.dk,.4,1.67,-3.5+k*.13);}}
  else{const L=f==='cn'?9.4:7.6;if(lo){box(g,2.6,.8,L,dk,0,1.05,0);box(g,2.6,1.7,1.8,pt,0,2,L/2-.9);}else{truckBits(g,m,1.22,f==='cn'?[-3.7,-2.4,1.9,3.2]:[-2.7,-1.4,2.6],.58);box(g,1.1,.45,L,dk,0,1,0);cbox(g,2.7,.2,L-2.2,pt,0,1.36,-1.1,.04);const z=L/2-.9;cbox(g,2.7,.9,1.9,pt,0,1.6,z,.08);cbox(g,2.5,.95,1.6,pt,0,2.45,z-.1,.14);box(g,2.1,.6,.05,m.gl,0,2.45,z+.72);for(const s of[-1,1]){box(g,.05,.55,.8,m.gl,s*1.26,2.45,z-.05);cyl(g,.11,.11,.05,m.wh,s*1,1.45,z+.96,'z',12);rod(g,[s*1.3,2.2,z+.6],[s*1.65,2.4,z+.75],.02,.02,m.dk,4);cbox(g,.06,.4,.2,m.dk,s*1.66,2.4,z+.75,.01);cbox(g,.4,.6,1.2,pt,s*1.2,.95,.8,.05);}box(g,2,.35,.05,m.dk,0,1.45,z+.96);cbox(g,2.6,.18,.15,m.dk,0,.95,z+1,.03);box(g,1.4,.1,.06,tm,0,1.95,z+.97);}}
  const tu=grp(g,0,1.6,-.6);let q;
  if(f==='ru'){cbox(tu,2.3,1.5,2.7,pt,0,.8,-.1,lo?.001:.1);const R=grp(tu,0,1.55,1.1);if(lo){box(R,1.4,1.3,.4,dk,0,0,.3);box(tu,2.4,1,.3,dk,0,2.2,-1);}else{cbox(R,1.5,1.4,.35,pt,0,-.05,.3,.08);cyl(R,.6,.6,.05,dm('plain',0x9aa08e),0,-.05,.5,'z',24);for(let k=0;k<5;k++)box(R,1.1,.02,.02,dk,0,-.45+k*.2,.54);cbox(tu,.9,.5,1.2,pt,0,1.7,-.9,.05);cyl(tu,.14,.14,.4,m.st,0,2.05,-1,'y',10);const S=grp(tu,0,2.7,-1);S.rotation.y=.5;cbox(S,2.5,.9,.16,pt,0,0,0,.03);for(let k=0;k<6;k++)box(S,2.4,.03,.05,m.gr,0,-.38+k*.15,.1);for(const s of[-1,1]){cbox(tu,.3,.9,1.7,pt,s*1.28,.85,-.2,.06);cyl(tu,.012,.008,1.8,m.dk,s*1.0,2.4,-1.3,'y',4);}for(let k=0;k<8;k++)cbox(tu,.42,.04,.5,dk,(k%4-1.5)*.5,1.57,.1+(k>3?.55:0)-.45,.01);cbox(tu,.24,.3,.3,pt,.85,1.75,.95,.03);box(tu,.18,.2,.02,m.gl,.85,1.77,1.11);}box(tu,2.34,.2,.8,tm,0,1.15,-.9);q=mz(tu,0,2,0);}
  else{cyl(tu,.8,.8,.3,m.st,0,.05,0,'y',lo?8:22);const L=grp(tu,0,.55,-1.3);L.rotation.x=f==='cn'?-1.1:-.6;
   if(f==='us'){for(let a=-1;a<=1;a++)for(let b=0;b<2;b++){cbox(L,.62,.68,3.9,pt,a*.7,.35+b*.76,1.6,lo?.001:.04);if(!lo){box(L,.5,.56,.03,m.dk,a*.7,.35+b*.76,3.56);for(const z of[.2,1.6,3])cbox(L,.67,.73,.07,pt,a*.7,.35+b*.76,z,.02);}}box(L,2.2,.14,3.6,m.st,0,-.08,1.6);box(L,2.14,.1,.5,tm,0,1.5,1.2);q=mz(L,0,.75,3.8);}
   else{for(let a=0;a<3;a++)for(let b=0;b<2;b++){cyl(L,.3,.3,5,pt,-.7+a*.7,.3+b*.7,2,'z',lo?6:16);if(!lo){for(const z of[-.3,1.2,2.7,4.2])cyl(L,.335,.335,.09,dk,-.7+a*.7,.3+b*.7,z,'z',16);cyl(L,.28,.22,.08,m.rd,-.7+a*.7,.3+b*.7,4.54,'z',16);}}box(L,2,.14,4.4,m.st,0,-.1,2);box(L,2.1,.1,.5,tm,0,1.35,1);q=mz(L,0,.65,4.7);}
   if(!lo){for(const s of[-1,1])rod(tu,[s*.5,.2,.9],[s*.5,1.5,-.5+(f==='cn'?-.2:.4)],.07,.06,m.gr,8);cbox(tu,.6,.5,.7,pt,-.95,.4,.6,.04);}}
  return{g,turret:tu,mz:[q],camoScale:1.3};},
 abm(f,t,lo){const m=M(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),dk=dm('plain',P.dark);
  if(lo){box(g,3,.9,12.4,dk,0,1.2,0);box(g,3,2.1,2.4,pt,0,2.5,5);}
  else{truckBits(g,m,1.4,f==='us'?[-4.8,-3.4,3,4.5]:[-4.9,-3.5,-1.9,2,3.4,4.8],.72);box(g,1.3,.55,12.6,dk,0,1.25,0);cbox(g,3.1,.22,9.6,pt,0,1.7,-1.5,.04);
   cbox(g,3.1,1.2,2.5,pt,0,2.15,5.05,.12);cbox(g,2.9,1.05,2.1,pt,0,3.2,4.9,.18);for(const s of[-1,1]){const w=box(g,1.2,.7,.05,m.gl,s*.66,3.2,5.97);box(g,.05,.65,.8,m.gl,s*1.46,3.2,5.2);cyl(g,.13,.13,.05,m.wh,s*1.2,1.95,6.32,'z',12);box(g,.35,.08,.5,m.st,s*1.45,1.3,5.6);cbox(g,.5,.8,1.8,pt,s*1.35,1.2,.4,.06);cyl(g,.35,.35,1.3,m.gr,s*1.35,1.15,-1.0+(f==='us'?0:.9),'z',14);cbox(g,.07,.55,.25,m.dk,s*1.8,3.2,5.9,.01);rod(g,[s*1.45,3.3,5.8],[s*1.8,3.4,5.9],.025,.025,m.dk,4);for(const z of[-5.6,1.6]){box(g,.8,.22,.28,m.st,s*1.75,1.3,z);cyl(g,.09,.09,1,m.gr,s*2.1,.75,z,'y',8);cyl(g,.32,.32,.07,m.st,s*2.1,.18,z,'y',14);}}
   box(g,2.4,.4,.05,m.dk,0,1.95,6.32);cbox(g,3.1,.24,.2,m.dk,0,1.4,6.35,.04);cbox(g,2.8,1.3,1.3,pt,0,2.4,3.0,.06);for(let k=0;k<6;k++)box(g,2.2,.06,.03,m.dk,0,1.95+k*.17,3.67);box(g,1.8,.12,.05,tm,0,2.35,6.33);cyl(g,.02,.012,2.4,m.dk,-1.2,4.8,4.2,'y',4);}
  const tu=grp(g,0,2,-3),L=grp(tu,0,.4,-1);let q;
  if(f==='us'){L.rotation.x=-1;for(let a=0;a<4;a++)for(let b=0;b<2;b++){cyl(L,.36,.36,6.6,pt,-1.17+a*.78,.4+b*.78,2.9,'z',lo?6:18);if(!lo){for(const z of[-.2,1.4,3,4.6,6])cyl(L,.385,.385,.09,dk,-1.17+a*.78,.4+b*.78,z,'z',18);cyl(L,.34,.28,.08,m.gr,-1.17+a*.78,.4+b*.78,6.24,'z',18);}}box(L,3.2,.18,6.2,m.st,0,-.08,2.9);box(L,3.24,.1,.8,tm,0,1.6,3);q=mz(L,0,.8,6.4);}
  else{L.rotation.x=f==='cn'?-1.15:-1.35;const D=f==='cn'?.62:.6;for(const a of[-1,1])for(const b of f==='cn'?[0]:[0,1]){const y=.55+b*1.28,x=a*.68;cyl(L,D,D,f==='cn'?8.6:8.2,pt,x,y,3.5,'z',lo?8:24);if(!lo){for(const z of[-.4,1.2,2.8,4.4,6,7.2])cyl(L,D+.05,D+.05,.15,dk,x,y,z,'z',24);cyl(L,D-.02,D*.7,.2,m.gr,x,y,f==='cn'?7.9:7.7,'z',24);}}box(L,2.4,.2,7.4,m.st,0,-.15,3.4);box(L,2.5,.12,.8,tm,0,f==='cn'?1.2:2.5,3);q=mz(L,0,.9,8.2);}
  if(!lo){for(const s of[-1,1])rod(tu,[s*.7,-.1,2.4],[s*.7,3.4,f==='us'?.9:-.2],.13,.1,m.gr,10);box(tu,2.6,.25,1.4,m.st,0,-.1,-.9);cbox(tu,.7,.6,1,pt,1.1,.2,1,.05);}
  return{g,turret:tu,mz:[q]};}};
DETAIL.kit={M,sandbags,truckBits,lattice,container,aircon,rod,ball}; // for detail_forts.js
for(const f of['us','cn','ru'])for(const k in SB)DETAIL[f][k]=(t,lo)=>Object.assign({dust:SDEF[k].aux?.25:.04},SB[k](f,t,lo));
}
