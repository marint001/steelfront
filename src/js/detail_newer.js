'use strict';
// Detailed models of newer.js: carrier AWACS, glide bombs with wings that open, anti-tank guns. Used by the Godot version only. Helpers: detail_air.js (av...), detail_weapons.js (wkit), detail_misc.js (kit).
// ---------------- carrier AWACS ----------------
// two turboprops under a high wing, the dish on struts over it. c: {F fuselage rings, wn windows, W [root, tip] of half a wing, e [x, y, z] of an engine, pr propeller, ds dish [r, h, y, z]}
function nwHawk(M,c){const g=M.root,hi=M.hi,sk=M.sk,F=avFus(c.F,34);F.t(g,sk);if(c.rd)F.b(g,c.rd,c.F[0][0]-.01,c.rc||M.dk,.012,0,360);for(const[a,b,p,q]of c.wn){F.b(g,a,b,M.gl,.018,p,q);F.b(g,a,b,M.gl,.018,180-q,180-p);}
 const[A,B]=c.W;for(const s of[-1,1]){const a=[s*A[0],...A.slice(1)],b=[s*B[0],...B.slice(1)];avW(g,M,a,b,sk,{tm:[.7,.82],fl:[.3,.97,.74],cut:[.3,.62,.97],sl:.12});
  const[x,y,z]=c.e,N=grp(g,s*x,y,z);avFus([[3.7,.34,.36,0,0,2],[3.2,.48,.56,-.04,0,2.2],[1.2,.56,.7,-.06,0,2.4],[-1.4,.5,.62,0,0,2.4],[-3.2,.24,.3,.1,0,2.1],[-4.2,.05,.06,.14,0,2]],22).t(N,sk);
  if(hi){avC(N,.42,.26,.5,M.bk,0,-.62,3.0,.06);for(const k of[-1,1])avFus([[-2.0,.05,.05,-.02,k*.5,2],[-2.5,.14,.17,-.02,k*.52,2],[-3.3,.13,.16,0,k*.5,2]],12).t(N,M.bn);avBar(N,[0,.66,2.0],[0,.86,1.6],.02,M.st);} // intake and exhausts
  avRev(N,[[.35,0],[.29,.4],[.14,.75],[0,.9]],M.st,0,0,3.7,18);for(const[dz,n,d]of c.pr.rows)for(let k=0;k<n;k++)avBlade(N,k*2*Math.PI/n+s*.2,3.7+dz,c.pr.R,c.pr.w,Math.sign(d)*s,dm('plain',0x2b2a29),c.tip||c.lt2,c.pr.sw);
  if(hi){avLamp(g,s*B[0],B[1],B[2]-.2,s>0?0x8a2020:0x1f7a3a,.08);avWick(g,M,a,b,[.5,.7,.9]);avProbe(g,F,M,c.pb,s,.36);avS(g,a,b,M.ln,.34,.344,.05,.95,.006);avHatch(g,F,M,c.dr[0],c.dr[1],s>0?-30:176,s>0?4:210);
   for(let k=0;k<2;k++)F.b(g,c.dr[1]+.7-k*3.6,c.dr[1]+1.05-k*3.6,M.gl,.014,s>0?14:152,s>0?28:166);}}
 avW(g,M,[-.02,...A.slice(1)],[A[0],...A.slice(1)],sk);avW(g,M,[.02,...A.slice(1)],[-A[0],...A.slice(1)],sk);
 const[r,h,y,z]=c.ds;c.dish=avPan(g,M,r,h,0,y,z,c.dk||0xc3c7c6,c.cap);
 if(c.py)avS(g,[0,A[1]-.1,c.py[0],c.py[1],.5],[0,y-h*.3,c.py[2],c.py[3],.36],sk);else{const Y=A[1]+.12;for(const s of[-1,1]){for(const[z0,z1]of[[z+1.75,z+1.0],[z-1.3,z-1.0]]){avBar(g,[s*2.75,Y,z0],[s*2.6,y-h*.28,z1],.075,M.dk,1);avBar(g,[s*2.72,Y+.5,z0-.2*Math.sign(z0-z)],[s*.45,Y+.25,z0],.05,M.dk,1);avBar(g,[s*.55,Y,z0],[s*.95,y-h*.38,z1],.06,M.dk,1);}}avS(g,[0,Y-.2,z+.75,z-.75,.5],[0,y-h*.4,z+.4,z-.4,.42],sk);}
 return F;}
DETAIL.us.aew=(t,lo)=>{const M=avI(t,lo,{sk:0xb0b6b8,lt:0xc2c6c6,ln:0x6c7478,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Northrop Grumman E-2D: four fins on a bent tailplane, eight curved blades
 const c={F:[[8.72,.06,.06,-.46,0,2],[8.62,.3,.28,-.45,0,2],[8.35,.52,.5,-.42,0,2],[7.75,.8,.78,-.3,0,2],[7.2,.95,.98,-.14,0,2],[6.5,1.04,1.16,.02,0,2.05],[5.6,1.08,1.24,.08,0,2.1],[3.5,1.1,1.28,.1,0,2.2],[-2.2,1.1,1.28,.1,0,2.2],[-5.2,.82,.98,.3,0,2.1],[-7.8,.4,.5,.62,0,2],[-8.8,.08,.12,.76,0,2]],wn:[[6.6,7.3,48,87],[6.05,7.05,16,43]],rd:8.32,W:[[1.0,1.3,2.35,-1.65,.55],[12.28,1.55,1.05,-.45,.2]],e:[3.35,.72,1.0],pr:{R:2.06,w:.46,sw:.3,rows:[[.3,8,1]]},lt2:dm('plain',0x9a968c),ds:[3.66,.76,3.1,-.7],cap:.42,pb:6.9,dr:[3.6,4.6]},F=nwHawk(M,c);
 const T=[0,.86,-5.7,-8.0,.34],E=s=>[s*3.95,1.62,-6.3,-7.9,.18];for(const s of[-1,1]){avW(g,M,[s*.02,...T.slice(1)],E(s),sk,{fl:[.1,.95,.68],cut:[.1,.5,.95]});
  avW(g,M,[s*3.95,.42,-6.7,-7.9,.14],[s*3.95,1.62,-6.0,-7.95,.2],sk);avW(g,M,[s*3.95,1.62,-6.0,-7.95,.2],[s*3.95,3.05,-6.75,-8.05,.12],sk,{tm:[.45,.8],fl:[.05,.95,.66]});avW(g,M,[s*1.95,1.24,-6.0,-7.95,.18],[s*1.95,2.95,-6.75,-8.0,.11],sk,{fl:[.05,.95,.66]});
  if(avFI){avInsig(g,'us',avSide(F,-3.6,4,s),.5,0x59636b);avInsig(g,'us',avWingP([s*1.0,1.3,2.35,-1.65,.55],[s*12.28,1.55,1.05,-.45,.2],6.4,.35),.62,0x59636b);avNum(g,'601',avSide(F,5.4,2,s),.46,dm('plain',0x3a3f43));avNum(g,'165',avFinP([s*3.95,1.62,-6.0,-7.95,.2],[s*3.95,3.05,-6.75,-8.05,.12],.28,-7.0,s),.3,dm('plain',0x3a3f43));}}
 F.b(g,-4.65,-4.4,M.tm,.02,0,180);if(hi){F.l(g,[7.6,5.6,2.6,-.4,-2.6,-5.6],M.ln);avAnt(g,M,0,1.38,4.6,.45);avAnt(g,M,0,-1.18,3.2,-.4);avAnt(g,M,0,-1.18,.6,-.35);avBar(g,[0,-.55,-6.4],[0,-.95,-8.2],.05,M.dk);avBar(g,[-.0,-.95,-8.2],[0,-1.0,-8.5],.08,M.st);avC(g,.5,.16,1.4,M.ln,0,1.42,2.9,.05);} // tail hook, cooler on the roof
 return{g,dish:c.dish,mz:[],canopy:M.can,panel:[1.5,.5,1.24,.34],dust:0};};
DETAIL.cn.aew=(t,lo)=>{const M=avI(t,lo,{sk:0x9da6a9,lt:0xb2b8b9,ln:0x636c70,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Xi'an KJ-600: longer nose, straight fins, six broad blades
 const c={F:[[9.3,.06,.06,-.54,0,2],[9.18,.32,.3,-.53,0,2],[8.85,.56,.53,-.5,0,2],[8.15,.86,.84,-.36,0,2],[7.5,1.0,1.03,-.18,0,2.05],[6.7,1.1,1.2,0,0,2.1],[5.5,1.14,1.3,.08,0,2.2],[3.5,1.15,1.32,.1,0,2.3],[-2.4,1.15,1.32,.1,0,2.3],[-5.6,.84,1.0,.34,0,2.1],[-8.2,.4,.5,.68,0,2],[-9.2,.08,.12,.82,0,2]],wn:[[6.75,7.55,49,87],[6.2,7.25,17,45]],rd:8.8,rc:dm('plain',0x6d7473),W:[[1.05,1.34,2.45,-1.75,.58],[12.2,1.5,1.0,-.55,.22]],e:[3.5,.76,1.0],pr:{R:2.05,w:.52,sw:.24,rows:[[.3,6,.6]]},lt2:M.yl,ds:[3.75,.84,3.2,-.8],cap:.5,pb:7.1,dr:[3.5,4.6],dk:0xb9bfbf},F=nwHawk(M,c);
 for(const s of[-1,1]){const E=[s*4.05,1.42,-6.9,-8.5,.2];avW(g,M,[s*.02,.92,-6.1,-8.5,.36],E,sk,{fl:[.1,.95,.7],cut:[.1,.5,.95]});avW(g,M,[s*4.05,.36,-7.2,-8.5,.14],E,sk);avW(g,M,E,[s*4.05,3.25,-7.35,-8.6,.14],sk,{tm:[.45,.8],fl:[.05,.95,.68]});avW(g,M,[s*2.0,1.16,-6.6,-8.5,.2],[s*2.0,3.05,-7.3,-8.55,.12],sk,{fl:[.05,.95,.68]});
  if(avFI){avInsig(g,'cn',avSide(F,-3.4,4,s),.52);avInsig(g,'cn',avWingP([s*1.05,1.34,2.45,-1.75,.58],[s*12.2,1.5,1.0,-.55,.22],6.4,.3),.6);avNum(g,'7103',avSide(F,5.5,2,s),.44,dm('plain',0xb23a2e));}}
 F.b(g,-5.0,-4.75,M.tm,.02,0,180);if(hi){F.l(g,[7.9,5.5,2.4,-.6,-3.0,-6],M.ln);avAnt(g,M,0,1.42,4.7,.45);avAnt(g,M,0,-1.22,3,-.4);avAnt(g,M,0,-1.22,.4,-.35);avBall(g,M,.26,0,-.95,6.9);avBar(g,[0,-.5,-6.8],[0,-.95,-8.6],.05,M.dk);avBar(g,[0,-.95,-8.6],[0,-1.0,-8.9],.08,M.st);}
 return{g,dish:c.dish,mz:[],canopy:M.can,panel:[1.5,.55,1.28,.36],dust:0};};
DETAIL.ru.aew=(t,lo)=>{const M=avI(t,lo,{sk:0xa9b2b4,lt:0xbcc2c1,ln:0x687073,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Yakovlev Yak-44E: two fins, pairs of propfans that turn against each other, dish on a thick pylon
 const c={F:[[10.1,.06,.06,-.6,0,2],[9.96,.34,.32,-.59,0,2],[9.6,.6,.57,-.56,0,2],[8.8,.93,.9,-.4,0,2],[8.1,1.08,1.1,-.2,0,2.05],[7.2,1.17,1.28,-.01,0,2.1],[6.2,1.2,1.36,.06,0,2.2],[4,1.22,1.4,.08,0,2.2],[-3,1.22,1.4,.08,0,2.2],[-6.4,.9,1.05,.34,0,2.1],[-9.2,.42,.5,.7,0,2],[-10.3,.08,.12,.86,0,2]],wn:[[7.4,8.2,48,87],[6.85,7.9,16,44]],rd:9.5,rc:dm('plain',0xb9bcb6),W:[[1.1,1.4,2.7,-1.8,.6],[12.85,1.2,.7,-.9,.22]],e:[3.75,.72,1.5],pr:{R:2.1,w:.42,sw:.42,rows:[[.15,6,1.3],[.62,8,-1.3]]},tip:M.rd,ds:[3.65,.86,3.65,-1.6],py:[.8,-3.4,-.4,-2.9],pb:7.7,dr:[3.9,5.0]},F=nwHawk(M,c);
 for(const s of[-1,1]){const E=[s*4.3,1.36,-7.9,-9.6,.2];avW(g,M,[s*.02,1.0,-6.9,-9.4,.38],E,sk,{fl:[.1,.95,.7],cut:[.1,.95]});avW(g,M,[s*4.3,.5,-8.2,-9.6,.16],[s*4.3,1.36,-7.4,-9.7,.24],sk);avW(g,M,[s*4.3,1.36,-7.4,-9.7,.24],[s*4.3,4.2,-8.9,-10.2,.14],sk,{tm:[.5,.8],fl:[.05,.95,.68]});
  if(avFI){avInsig(g,'ru',avFinP([s*4.3,1.36,-7.4,-9.7,.24],[s*4.3,4.2,-8.9,-10.2,.14],.75,-8.7,s),.42);avInsig(g,'ru',avWingP([s*1.1,1.4,2.7,-1.8,.6],[s*12.85,1.2,.7,-.9,.22],6.6,.1),.62);avNum(g,'44',avSide(F,6.0,2,s),.6,dm('plain',0x2f4f8a));}}
 F.b(g,-5.75,-5.5,M.tm,.02,0,180);if(hi){F.l(g,[8.7,6.2,3,0,-3.2,-6.8],M.ln);avAnt(g,M,0,1.5,5.2,.5);avAnt(g,M,0,-1.32,3.4,-.4);avAnt(g,M,0,-1.32,.8,-.4);avBar(g,[0,-.5,-7.6],[0,-1.0,-9.6],.05,M.dk);avBar(g,[0,-1.0,-9.6],[0,-1.05,-9.9],.08,M.st);}
 return{g,dish:c.dish,mz:[],canopy:M.can,panel:[1.6,.55,1.36,.36],dust:0};};
{const G={us:[2.15,[6.4,-.7,.26,2],[3.35,-.55,.1,.44,1]],cn:[2.2,[6.6,-.8,.27,2],[3.5,-.6,.1,.45,1]],ru:[2.25,[7.4,-.85,.28,2],[3.75,-.3,.0,.46,1]]};
for(const f in G){const F=DETAIL[f].aew,S=G[f];DETAIL[f].aew=(t,lo)=>{const o=F(t,lo);o.gear=avGear(o.g,t,lo,S);o.gy=S[0];return o;};}}

// ---------------- glide bombs ---------------- (nose +z, middle of the length at 0; w1 = left wing, w2 = right wing, open; `fold` = angles about y that lay them along the back of the bomb)
{const{S,ogive,dome,flat,GUN,LINE,INK,YEL,MGREY,LGREY,sk}=DETAIL.wkit;
// hinge: [x, y, z]; o: half span, chord at root and tip, sweep back of the tip, thickness
function nwWings(m,lo,[x,y,z],o){const W=[1,-1].map(s=>{const w=grp(m.g,s*x,y-(s<0?o.t*1.15:0),z),P=[[0,o.c*.35],[s*o.L,o.c*.35-o.sw],[s*o.L,o.c*.35-o.sw-o.e],[0,-o.c*.65]];
  if(lo)flat(w,P,o.t*.35,o.m);else{wing(w,P,o.t,o.t*.4,o.m);cyl(w,o.c*.3,o.c*.3,o.t*1.3,GUN,0,0,0,'y',18);const f=box(w,o.L*.42,o.t*.75,.006,LINE,s*o.L*.68,0,o.c*.35-o.sw*.68-o.e*.72);f.rotation.y=s*Math.atan2(o.sw,o.L);}return w;});
 m.w1=W[0];m.w2=W[1];m.fold=[1.53,-1.53];return m;}
Object.assign(DETAIL.wpn,{
 // JDAM-ER: the bomb of the JDAM, smaller, with a slim wing box strapped on its back
 gbu62:lo=>{const b=DETAIL.wpn.jdam(lo).g;b.scale.setScalar(.8);const g=new THREE.Group();g.add(b);const m={g,tail:null,dust:0},k=sk(0x9aa2a4),R=.143,H=1.216;
  prism(g,[[.5,R*.8],[.38,R+.075],[-.62,R+.075],[-.78,R*.8]],-.075,.075,k,lo?0:.014);if(!lo){for(const z of[.24,-.48]){const M=new THREE.Mesh(new THREE.TorusGeometry(R+.004,.008,6,28),GUN);M.position.z=z;g.add(M);}for(const z of[.3,-.12,-.55])for(const s of[-1,1])cyl(g,.007,.007,.006,GUN,s*.055,R+.077,z,'y',6);box(g,.09,.004,.03,INK,0,R+.077,-.3);}
  return nwWings(m,lo,[.045,R+.1,.22],{L:1.12,c:.2,e:.13,sw:.12,t:.026,m:k});},
 // LS-6 with the long wings of the 500 kg version: smooth pale body, wing box, four tail fins
 ls6w:lo=>{const L=3.5,m=S(L,false,{lx:24,m:sk(0xc9cdc8),P:lo=>[...dome(.055,.05,lo),...ogive(.05,.055,.85,.19,lo),[2.55,.19],[3.5,.115]],paint:[[0,.13,MGREY],[.96,1.02,YEL],[2.55,2.58,LINE],[2.58,3.5,LGREY]],seam:[.86,2.2],back:GUN,fins:[[4,45,.4,2.9,3.14,3.42,3.42,{t:.02,m:LGREY,hub:.55}]],txt:[[1.12,155,4],[1.12,25,4],[2.24,155,3]],bolt:[[.88,14],[2.6,14]],
   x:B=>{prism(B.g,[[B.H-.95,.15],[B.H-1.1,.275],[B.H-2.3,.275],[B.H-2.6,.15]],-.115,.115,MGREY,B.lo?0:.02);if(!B.lo){for(const s of[1.16,1.6,2.2])for(const e of[-.085,.085])cyl(B.g,.009,.009,.006,GUN,e,.278,B.H-s,'y',6);}}})(lo);
  return nwWings(m,lo,[.07,.31,.42],{L:1.5,c:.27,e:.15,sw:.2,t:.034,m:sk(0xb4bab6)});},
 // FAB-500 M-62 with the UMPK kit: rough box with plain wings on the back, two fins on a tail frame
 umpk:lo=>{const b=DETAIL.wpn.fab500(lo).g,g=new THREE.Group();b.position.z=.12;g.add(b);const m={g,tail:null,dust:0},k=sk(0xaeb2aa),H=1.235;
  prism(g,[[.62,.17],[.5,.3],[-.55,.3],[-.75,.17]],-.12,.12,k,lo?0:.012);for(const s of[-1,1]){const q=[[0,.14],[s*.42,-.02],[s*.42,-.2],[0,-.16]],f=grp(g,s*.1,.26,-1.28);f.rotation.z=s*.6;if(lo){flat(f,q,.008,k);box(g,.045,.05,.95,k,s*.085,.25,-.98);}else{wing(f,q,.022,.012,k);cbox(g,.045,.05,.95,k,s*.085,.25,-.98,.008);}}
  if(!lo){for(const z of[.32,-.4]){const M=new THREE.Mesh(new THREE.TorusGeometry(.206,.01,6,28),GUN);M.position.z=z;g.add(M);}for(const s of[-1,1])for(let i=0;i<4;i++)cyl(g,.008,.008,.006,GUN,s*.09,.302,.4-i*.26,'y',6);cyl(g,.03,.03,.05,dm('glass',0x2b3338),0,.29,.5,'y',12);cbox(g,.14,.05,.2,GUN,0,.255,-1.3,.01);}
  return nwWings(m,lo,[.075,.335,.3],{L:1.18,c:.25,e:.19,sw:.1,t:.032,m:k});}});}

// ---------------- anti-tank guns ---------------- a towed gun behind its shield in a ring of sandbags, trails spread
{const{M:KM,sandbags,rod}=DETAIL.kit;
function gun(f,t,lo){const us=f==='us',cn=f==='cn',m=KM(f),P=pal(t),g=new THREE.Group(),tm=dm('team',TEAM[t].col),pt=dm('paint',P.body),dk=dm('plain',P.dark),st=dm('metal',0x50544f),gm=dm('metal',0x3a3e39),br=dm('metal',0xa8873f),R=us?3.6:3.7,n=lo?10:28;
 cyl(g,R+.7,R+.7,1.5,dm('plain',0x8a8268),0,-.65,0,'y',n);for(let k=0;k<12;k++){if(k===5||k===6)continue;const a=(k+.5)/12*Math.PI*2,w=2*R*Math.tan(Math.PI/12),low=k===0||k===11?3:4;if(lo){const q=grp(g,Math.sin(a)*R,.1,Math.cos(a)*R);q.rotation.y=a;box(q,w,low*.19,.4,m.sb,0,low*.095,0);}else sandbags(grp(g,0,.1,0),Math.sin(a)*R,Math.cos(a)*R,a,w,m,low);}
 // wheels, axle, spread trails with spades
 const wr=us?.5:.46,wx=us?1.02:1.0;for(const s of[-1,1]){cyl(g,wr,wr,.26,dm('rubber',0x1d1d1b),s*wx,.1+wr,.1,'x',lo?10:28);if(!lo){cyl(g,wr*.62,wr*.55,.06,pt,s*(wx+.13),.1+wr,.1,'x',20);cyl(g,wr*.22,wr*.18,.08,st,s*(wx+.16),.1+wr,.1,'x',12);for(let k=0;k<6;k++){const a=k*Math.PI/3;cyl(g,.022,.022,.03,st,s*(wx+.165),.1+wr+Math.sin(a)*wr*.4,.1+Math.cos(a)*wr*.4,'x',6);}}
  const E=[s*1.35,.24,us?-2.75:-3.05];rod(g,[s*.42,.52,-.1],E,.1,.085,pt,lo?4:10);const q=grp(g,...E);q.rotation.y=s*.42;box(q,.5,.34,.05,st,0,-.02,-.12);if(!lo){rod(g,[s*.62,.62,-.7],[s*.95,.5,-1.6],.022,.022,st,6);cbox(q,.16,.16,.4,pt,0,.06,.1,.02);rod(q,[0,.1,-.1],[0,.36,.05],.022,.022,st,6);}}
 cbox(g,1.7,.2,.26,pt,0,.1+wr,.1,lo?.001:.03);cyl(g,.36,.42,.16,st,0,.7,0,'y',lo?8:24);
 // upper carriage with the shield: turns; barrel, cradle and breech: go up and down
 const tu=grp(g,0,.78,0),ty=.44;for(const s of[-1,1])cbox(tu,.09,.62,.62,pt,s*.27,.3,-.05,lo?.001:.02);cbox(tu,.6,.1,.6,pt,0,.03,-.05,lo?.001:.02);
 const z=.5,sl=-.24,plate=(x,w,y,h,ry)=>{const q=grp(tu,x,y,z);q.rotation.order='YXZ';q.rotation.set(sl,ry,0);return[q,box(q,w,h,.035,pt,0,0,0)];};
 for(const s of[-1,1]){const w=us?.62:.72,[q]=plate(s*(.2+w/2),w,us?.52:.46,us?1.15:1.0,s*.1);if(!lo){for(let i=0;i<5;i++)for(const e of[-1,1])cyl(q,.014,.014,.05,dk,e*(w/2-.05),-.4+i*.2,0,'z',6);box(q,.05,.9,.05,dk,-s*.05,0,-.035);}
  const[k]=plate(s*(us?.98:1.08),.36,us?.44:.4,us?.86:.78,s*.55);k.position.z=z-.09;if(!lo){box(k,.03,.76,.05,dk,-s*.17,0,.012);if(cn||f==='ru'){for(let i=0;i<3;i++){const c=cyl(q,.12,.12,.036,pt,(i-1)*.23,.5,0,'z',16);c.rotation.x=Math.PI/2;}}}}
 plate(0,.42,us?.86:.82,us?.44:.34,0);plate(0,.42,.06,.4,0);if(!lo){const s=1;box(tu,.13,.11,.05,m.gl,-s*.36,us?.82:.76,z-.02).rotation.x=sl;}
 box(tu,us?1.3:1.5,.1,.03,tm,0,us?1.13:1.09,us?z-.15:z-.165).rotation.x=sl;
 const pv=grp(tu,0,ty,.0),L=us?3.75:cn?5.0:4.9,r0=us?.1:.105,r1=us?.066:.07;
 cbox(pv,.3,.32,us?.62:.72,gm,0,0,-.42,lo?.001:.035);cbox(pv,.3,.15,1.5,pt,0,-.17,.45,lo?.001:.03);cyl(pv,.07,.07,1.35,pt,0,.175,.45,'z',lo?6:16);cyl(pv,r0*1.35,r0*1.25,.9,gm,0,0,.3,'z',lo?7:20);cyl(pv,r0,r1,L-.7,gm,0,0,.7+(L-.7)/2,'z',lo?7:22);
 // muzzle brakes: two baffles (T8), a long slotted one (Type 86), the "salt shaker" of the Rapira
 if(us){for(const d of[0,.24])cyl(pv,.13,.115,.12,gm,0,0,L+.06+d,'z',lo?7:20);cyl(pv,.08,.08,.42,gm,0,0,L+.15,'z',lo?6:16);if(!lo)cyl(pv,.046,.046,.02,m.dk,0,0,L+.362,'z',14);}
 else{const l=cn?.62:.72;cyl(pv,.115,.115,l,gm,0,0,L+l/2-.05,'z',lo?7:22);if(!lo){for(let i=0;i<(cn?5:7);i++)for(let k=0;k<(cn?4:8);k++){const a=(k+.5)/(cn?4:8)*Math.PI*2,q=grp(pv,Math.cos(a)*.114,Math.sin(a)*.114,L+.06+i*(cn?.11:.085));q.rotation.z=a;if(cn)box(q,.01,.1,.05,m.dk,0,0,0);else cyl(q,.024,.024,.01,m.dk,0,0,0,'x',8);}cyl(pv,.052,.052,.02,m.dk,0,0,L+l-.045,'z',14);}}
 if(!lo){cbox(pv,.34,.2,.16,st,0,.02,-.68,.02);rod(pv,[.19,.06,-.6],[.32,.22,-.72],.018,.018,st,6);for(const s of[-1,1])cyl(pv,.09,.09,.09,st,s*.2,-.02,.02,'x',16);
  // sight, hand wheels, elevation arc
  rod(tu,[-.33,.35,-.1],[-.33,.86,-.12],.022,.022,st,6);cbox(tu,.1,.16,.2,m.dk,-.33,.92,-.1,.02);cyl(tu,.028,.022,.26,m.dk,-.33,.92,-.3,'z',10);for(const[x,y,zz,ax]of[[-.46,.2,-.34,'x'],[-.42,.02,-.42,'y']]){const T=new THREE.Mesh(new THREE.TorusGeometry(.13,.014,6,20),st);T.position.set(x,y,zz);if(ax==='x')T.rotation.y=Math.PI/2;else T.rotation.x=Math.PI/2;tu.add(T);}
  // rounds in open crates and spent cases
  for(const[x,zz,ry]of[[2.25,-1.0,.35],[2.2,.0,.1]]){const q=grp(g,x,.1,zz);q.rotation.y=ry;cbox(q,.62,.24,1.25,m.bx[0],0,.12,0,.02);for(let i=0;i<4;i++){cyl(q,.058,.05,.72,br,-.21+i*.14,.27,-.18,'z',12);cyl(q,.046,.01,.32,st,-.21+i*.14,.27,.34,'z',12);}}
  for(let i=0;i<3;i++){const c=cyl(g,.055,.05,.7,br,-1.9-i*.22,.16,-.9+i*.4,'z',12);c.rotation.z=i*.9;}cbox(g,.5,.4,1.0,m.bx[1],-2.35,.3,.35,.02);}
 else box(g,.7,.4,1.4,m.bx[0],2.2,.3,-.6);
 box(g,1.1,.12,.12,tm,0,.75,R+.12);const q=mz(pv,0,0,L+(us?.4:.7));return{g,turret:tu,pivot:pv,mz:[q],maxE:.35,camoScale:2.6,dust:.35};}
for(const f of['us','cn','ru'])DETAIL[f].atgun=(t,lo)=>gun(f,t,lo);
SBUILD.atgun=SBUILD.atgun||(t=>{const P=pal(t),g=grp();cy(g,4.2,4.2,.2,0x8a8268,0,.1,0);const tu=grp(g,0,.78,0);bx(tu,1.9,1.1,.06,P.body,0,.45,.5);const pv=grp(tu,0,.44,0);bx(pv,.3,.3,.8,P.dark,0,0,-.4);cy(pv,.08,.1,5,P.dark,0,0,2.5,PI/2,0,8);bx(g,1,.1,.1,P.acc,0,.75,3.8);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,5.2)]};});}
