'use strict';
// ================= transport planes =================
// Used by the Godot version only: carry vehicles and soldiers between runways and drop them by parachute (godot/scripts/cargo.gd has the rules).
// `hold` = room for freight in the units of `wt` in cargo.gd: a soldier 1, a truck or carrier 4, an IFV 5, a tank or launcher 8.
DR.ORDER.push('cargo');DR.MIX.cargo=.02;DR.NEED.cargo='air';DR.COST.cargo=9;DR.COST_OLD={cargo:6};
DR.def.cargo={n:'Transport Plane',role:'Carries vehicles and soldiers, drops them by parachute',cls:'air',hp:1500,spd:195,minSpd:72,maxSpd:235,turnR:.4,r:14,cy:0,dom:'jet',w:[],alt:900,big:1,most:6,tickets:3,flares:16,hold:14,camD:80,camH:17};
Object.assign(DR.u.us,{cargo:{n:'C-17A Globemaster III',hold:18,hp:1700},cargo_old:{n:'C-130H Hercules',hold:7,spd:140,minSpd:58,maxSpd:165,r:13,hp:1000,camD:62,camH:13}});
Object.assign(DR.u.cn,{cargo:{n:'Y-20A',hold:16,hp:1550},cargo_old:{n:'Y-8C',hold:7,spd:140,minSpd:60,maxSpd:165,r:13,hp:950,camD:62,camH:13}});
Object.assign(DR.u.ru,{cargo:{n:'Il-76MD',hold:16,hp:1450},cargo_old:{n:'An-12BP',hold:7,spd:145,minSpd:60,maxSpd:170,r:13,hp:980,camD:62,camH:13}});
BUILD_DR.cargo_old=t=>BUILD_DR.cargo(t);
BUILD_DR.cargo=t=>{const P=pal(t),g=grp();cy(g,2.6,2.6,34,P.air,0,0,0,PI/2,0,12);cone(g,2.6,5,P.air,0,0,19.5,12);flatShape([[0,7],[23,-4],[23,-7],[0,-3],[-23,-7],[-23,-4]],.5,P.air,g).position.y=2.4;bx(g,.5,8,5,P.air,0,5,-17);bx(g,16,.4,3.4,P.air,0,9,-19);for(const s of[-1,1])for(const x of[7,13])cy(g,1,1,4.6,P.dark,s*x,.8,3,PI/2);bx(g,5.4,.1,1.4,P.acc,0,2.6,-9);return{g,mz:[]};};

// ---------------- shared parts ----------------
// turbofan in a pod: hollow intake with fan, cowling, core and cone; r radius, l length, thin = long narrow engine
function caPod(g,M,x,y,z,r,l,o={}){const q=grp(g,x,y,z),sk=o.m||M.lt;if(avLO){avRev(q,[[r*.6,-l*.5],[r,-l*.05],[r,l*.4],[r*.8,l*.5]],sk,0,0,0,20);cyl(q,r*.8,r*.8,.05,M.bk,0,0,l*.49,'z',8);return q;}
 const c=o.thin?-.5:-.12;avRev(q,[[r*(o.thin?.72:.8),l*c],[r*.97,l*.05],[r,l*.22],[r*.98,l*.4],[r*.9,l*.485],[r*.85,l*.5],[r*.8,l*.485],[r*.79,l*.4],[r*.8,l*.26]],sk,0,0,0,36);avRev(q,[[r*.9,l*.485],[r*.85,l*.5],[r*.8,l*.485]],M.st,0,0,.004,36);
 cyl(q,r*.79,r*.79,.03,M.bk,0,0,l*.24,'z',30);for(let k=0;k<22;k++){const a=k/22*Math.PI*2,b=box(q,r*.13,r*.56,.03,M.st,Math.cos(a)*r*.5,Math.sin(a)*r*.5,l*.27);b.rotation.set(0,.5,a-Math.PI/2,'ZXY');}avRev(q,[[r*.24,0],[r*.18,r*.22],[r*.07,r*.4],[0,r*.45]],M.dk,0,0,l*.26,16);
 if(!o.thin){avRev(q,[[r*.78,l*-.11],[r*.6,l*-.06]],M.bk,0,0,0,32);avRev(q,[[r*.36,-l*.42],[r*.5,-l*.26],[r*.58,-l*.08]],M.st,0,0,0,28);avRev(q,[[0,-l*.5],[r*.16,-l*.42],[r*.24,-l*.3]],M.bn,0,0,0,18);cyl(q,r*.34,r*.34,.03,M.bk,0,0,-l*.4,'z',18);}
 else{avRev(q,[[r*.52,-l*.5],[r*.7,-l*.5],[r*.72,-l*.49]],M.bn,0,0,0,30);avRev(q,[[0,-l*.52],[r*.2,-l*.44],[r*.3,-l*.36]],M.bn,0,0,0,18);cyl(q,r*.66,r*.66,.03,M.bk,0,0,-l*.45,'z',24);}
 for(const z of[-.02,.14,.34])cyl(q,r*1.004,r*1.004,.02,M.ln,0,0,l*z,'z',36);return q;}
// turboprop under a straight wing; the propeller comes back as a part of its own that turns about z
function caProp(g,M,x,y,z,o){const q=grp(g,x,y,z),{r,R,n,l}=o;avFus([[l*.42,r*.62,r*.62,0,0,2],[l*.38,r*.8,r*.86,-.02,0,2.2],[l*.1,r,r*1.12,-.03,0,2.4],[-l*.25,r*.86,r*.95,.02,0,2.3],[-l*.55,r*.35,r*.42,.1,0,2.2],[-l*.62,.05,.06,.12,0,2]],24).t(q,M.sk);
 if(o.chin){avFus([[l*.43,r*.42,r*.26,-r*.95,0,2.4],[l*.2,r*.55,r*.42,-r*.95,0,2.4],[-l*.12,r*.3,r*.2,-r*.8,0,2.2],[-l*.2,.04,.04,-r*.7,0,2]],18).t(q,M.sk);if(M.hi)avFace(q,M.bk,r*.7,r*.36,.03,0,-r*.96,l*.432,0);}
 else if(M.hi){avRev(q,[[r*.56,l*.415],[r*.62,l*.425],[r*.66,l*.41]],M.st,0,0,0,26);avC(q,r*.62,r*.5,l*.3,M.sk,0,-r*1.02,-l*.02,.08);avFace(q,M.bk,r*.5,r*.34,.03,0,-r*1.02,l*.132,0);}
 if(M.hi){for(const s of[-1,1]){const e=cyl(q,r*.2,r*.24,r*.7,M.bn,s*r*.86,r*.05,-l*.2,'z',12);e.rotation.y=s*.4;}for(const k of[.3,.12,-.1])cyl(q,r*1.02,r*1.02,.014,M.ln,0,-.02,l*k,'z',26);}
 const p=grp(q,0,0,l*.45),bl=dm('plain',0x24262a);avRev(p,[[r*.36,-.12],[r*.34,.2],[r*.2,.55],[0,.74]],o.sp||M.st,0,0,0,18);
 for(let k=0;k<n;k++){const b=grp(p,0,0,.12);b.rotation.z=k/n*Math.PI*2;const A=[0,r*.25,.1,-.1,.14],B=[0,R*.55,.2,-.2,.09],C=[0,R,.15,-.15,.03];const tw=(a,w)=>{const s=grp(b);return[a,w];};
  const f=(y,c,th,a)=>{const h=[];for(const[u,v]of[[.5,0],[.15,.5],[-.3,.4],[-.5,0],[-.3,-.25],[.15,-.3]])h.push([u*c*Math.cos(a)-v*th*Math.sin(a),y,u*c*Math.sin(a)+v*th*Math.cos(a)]);return h;};loft(b,[f(r*.25,.28,.16,1.15),f(R*.4,.5,.1,.85),f(R*.75,.52,.07,.6),f(R*.97,.44,.04,.48)],bl);if(M.hi)loft(b,[f(R*.9,.475,.056,.51),f(R*.972,.45,.05,.478)],M.yl);}
 return p;}
// row of cockpit windows: [z0, z1, from, to] in degrees over the top, mirrored when asked
const caWin=(g,F,M,L)=>{for(const[a,b,c,d,m]of L){F.b(g,a,b,M.gl,.02,c,d);if(m)F.b(g,a,b,M.gl,.02,180-d,180-c);}};
// round side windows, doors, ramp lines under the tail
function caSide(g,F,M,o){if(avLO)return;for(const s of[-1,1]){for(const z of o.win||[]){const p=F.pt(z,s>0?8:172,.01),q=cyl(g,.2,.2,.03,M.gl,p[0],p[1],p[2],'x',14);cyl(g,.25,.25,.016,M.ln,p[0]-s*.004,p[1],p[2],'x',14);}
  for(const[a,b]of o.door||[])avHatch(g,F,M,a,b,s>0?-32:178,s>0?2:212);const[r0,r1]=o.ramp;for(const a of[s>0?-52:232])F.b(g,r1,r0,M.ln,.008,a-.5,a+.5);avProbe(g,F,M,o.pr,s,.5);avWick(g,M,o.A,o.B,[.55,.68,.8,.92]);}
 F.b(g,o.ramp[0],o.ramp[0]+.03,M.ln,.008,-128,-52);F.b(g,(o.ramp[0]+o.ramp[1])/2,(o.ramp[0]+o.ramp[1])/2+.03,M.ln,.008,-128,-52);F.l(g,o.l,M.ln);for(const[z,h]of o.ant||[])avAnt(g,M,0,F.at(z)[3]+h/Math.abs(h)*F.at(z)[2],z,h);}

// ---------------- jets with a high swept wing and a T-tail ----------------
function caJet(M,F,K){const g=M.root,hi=M.hi,sk=M.sk,[R,Q,T]=K.wing;F.t(g,sk);
 // fairing over the wing and round the main wheels
 avFus(K.hump,26).t(g,sk);
 for(const s of[-1,1]){const S=a=>[s*a[0],...a.slice(1)];const A=S(R),B=S(Q),C=S(T);avW(g,M,A,B,sk,{fl:[.25,.98,.74],sl:.08});avW(g,M,B,C,sk,{tm:[.6,.71],fl:[.02,.95,.76],cut:[.02,.3,.58,.95],sl:.1});
  if(hi){for(const[P,D,L]of[[A,B,[.45,.85]],[B,C,[.12,.4,.62]]])for(const f of L){const q=avLerp(P,D,f);avFus([[1.7,.03,.05,0,0,2],[.8,.16,.24,0,0,2],[-.9,.13,.2,.02,0,2],[-1.9,.02,.03,.05,0,2]],10).t(grp(g,q[0],q[1]-.34,q[3]+.7),sk);}
   for(const f of[.18,.36,.54])avS(g,B,C,M.ln,f,f+.12,.42,.52,.006);avLamp(g,C[0],C[1],C[2]-.2,s>0?0x8a2020:0x1f7a3a,.11);}
  if(K.tip){avS(g,C,[C[0]+s*.75,C[1]+K.tip,C[2]-1.9,C[3]-.7,.1],sk);if(hi)avS(g,C,[C[0]+s*.75,C[1]+K.tip,C[2]-1.9,C[3]-.7,.1],M.tm,.55,.8,0,1,.012);}
  for(const[x,y,z]of K.eng){caPod(g,M,s*x,y,z,K.er,K.el,{thin:K.thin});const f=x<Q[0]?avLerp(R,Q,(x-R[0])/(Q[0]-R[0])):avLerp(Q,T,(x-Q[0])/(T[0]-Q[0]));avL(g,[[[s*x+.17,y+K.er*.7,z-K.el*.42],[s*x-.17,y+K.er*.7,z-K.el*.42],[s*x-.17,f[1],f[2]-3.8],[s*x+.17,f[1],f[2]-3.8]],[[s*x+.13,y+K.er*.75,z+K.el*.22],[s*x-.13,y+K.er*.75,z+K.el*.22],[s*x-.13,f[1]+.05,f[2]-.15],[s*x+.13,f[1]+.05,f[2]-.15]]],sk);}
  avFus(K.pod.map(q=>[q[0],q[1],q[2],q[3],s*q[4],2.3]),20).t(g,sk);
  avW(g,M,S(K.tp[0]),S(K.tp[1]),sk,{tm:[.7,.9],fl:[.06,.96,.72]});
  if(avFI){avInsig(g,K.f,K.f==='ru'||K.f==='cn'?avFinP(K.fin[0],K.fin[1],K.mk[0],K.mk[1],s):avSide(F,K.mk[1],10,s),K.mk[2],K.f==='us'&&0x59636b);avInsig(g,K.f,avWingP(B,C,6.5,-3.2),1.0,K.f==='us'&&0x59636b);avNum(g,K.no,avFinP(K.fin[0],K.fin[1],K.nm[0],K.nm[1],s),K.nm[2],dm('plain',K.nc||0x3a3f43));for(const q of[[A,B],[B,C]])avS(g,q[0],q[1],M.st,0,1,0,.014,.004);avWick(g,M,K.fin[0],K.fin[1],[.5,.7,.88]);}}
 avW(g,M,K.fin[0],K.fin[1],sk,{tm:[.62,.8],fl:[.05,.93,.72]});if(hi)avS(g,K.fin[0],K.fin[1],M.ln,.05,.93,.86,.867,.004);const e=K.fin[1];avFus([[e[2]+1.4,.04,.04,e[1],0,2],[e[2]+.4,.34,.32,e[1],0,2],[e[3]+.4,.36,.32,e[1],0,2],[e[3]-1.4,.04,.04,e[1],0,2]],16).t(g,sk);
 F.b(g,K.band,K.band+1.3,M.tm,.02,0,180);
 return{g,mz:[],canopy:M.can,panel:[2.2,.5,K.fr,.45],dust:0};}
DETAIL.us.cargo=(t,lo)=>{const M=avI(t,lo,{sk:0x8f979b,lt:0x9aa1a4,ln:0x656d72,fine:1}),g=M.root; // Boeing C-17A Globemaster III
 const F=avFus([[24.6,.1,.1,-1.35,0,2],[24.2,.95,.85,-1.3,0,2],[23.0,1.95,1.8,-.95,0,2],[21.0,2.85,2.75,-.42,0,2],[18.4,3.33,3.28,-.06,0,2.05],[15.4,3.43,3.42,0,0,2.05],[-6,3.43,3.42,0,0,2.05],[-11.5,3.05,2.75,.65,0,2.1],[-17,2.0,1.85,1.55,0,2.1],[-22,.85,.95,2.25,0,2],[-24.8,.12,.25,2.6,0,2]],40);
 caWin(g,F,M,[[21.9,23.0,71,89,1],[21.7,22.9,49,69,1],[21.3,22.4,28,47,1],[20.6,21.3,62,80,1]]);
 const K={f:'us',wing:[[2.2,3.15,8.8,-1.6,1.5],[8.6,2.95,5.4,-2.4,1.05],[25.2,1.95,-3.4,-6.0,.32]],tip:2.7,hump:[[11.5,.1,.1,2.9,0,2],[9.4,2.0,.9,2.95,0,2.2],[4,2.7,1.0,3.0,0,2.3],[-2,2.4,.9,3.0,0,2.2],[-6.5,.1,.1,2.9,0,2]],eng:[[7.8,.35,7.8],[14.2,-.1,4.6]],er:1.32,el:6.4,
  pod:[[6.5,.05,.1,-2.3,3.1],[4.6,.85,1.05,-2.45,3.1],[-6.4,.9,1.1,-2.45,3.1],[-9.4,.05,.1,-2.0,3.0]],fin:[[0,2.6,-13.0,-22.6,1.1],[0,12.2,-18.4,-24.6,.6]],tp:[[.1,12.3,-18.2,-23.8,.6],[9.9,12.0,-22.4,-25.2,.2]],mk:[0,-9.2,.75],nm:[5.0,-20.2,.62],no:'50141',band:-5.2,fr:3.4};
 caSide(g,F,M,{win:[13.2,9.8],door:[[15.6,17.0],[-6.6,-5.2]],ramp:[-7.5,-17],pr:22.4,A:K.wing[1],B:K.wing[2],l:[19.6,16.2,12.4,8.6,4.8,1,-2.8,-9.6,-13],ant:[[14,.6],[10.8,.45],[12,-.5],[2,-.45]]});
 const o=caJet(M,F,K);if(avFI)for(const s of[-1,1]){avBall(g,M,.32,s*2.4,-2.5,17.6);avS(g,[s*.95,.55,-16.6,-20.6,.2],[s*1.7,-.5,-18.2,-20.9,.08],M.sk);}return o;};
DETAIL.cn.cargo=(t,lo)=>{const M=avI(t,lo,{sk:0x9ba3a7,lt:0xa8aeb0,ln:0x6a7276,fine:1}),g=M.root; // Xi'an Y-20A
 const F=avFus([[22.0,.1,.1,-1.3,0,2],[21.6,.85,.75,-1.22,0,2],[20.4,1.75,1.6,-.9,0,2],[18.4,2.45,2.4,-.35,0,2.05],[16,2.75,2.8,-.02,0,2.1],[13,2.8,2.85,0,0,2.1],[-6,2.8,2.85,0,0,2.1],[-11,2.45,2.25,.6,0,2.1],[-16.2,1.5,1.45,1.4,0,2.1],[-20.6,.65,.75,1.95,0,2],[-22.8,.1,.2,2.2,0,2]],38);
 caWin(g,F,M,[[19.3,20.3,70,89,1],[19.1,20.2,47,68,1],[18.7,19.8,26,45,1]]);
 const K={f:'cn',wing:[[1.8,2.7,7.8,-1.6,1.3],[7.4,2.55,4.9,-2.2,.95],[22.5,1.5,-3.4,-5.9,.28]],tip:0,hump:[[10.6,.1,.1,2.5,0,2],[8.6,1.7,.8,2.55,0,2.2],[3.6,2.3,.95,2.6,0,2.3],[-2,2.0,.85,2.6,0,2.2],[-6.2,.1,.1,2.5,0,2]],eng:[[6.6,.3,6.2],[12.4,-.05,3.4]],er:.98,el:6.4,thin:1,
  pod:[[5.6,.05,.1,-1.9,2.6],[3.8,.8,.95,-2.05,2.6],[-5.4,.85,1.0,-2.05,2.6],[-8.4,.05,.1,-1.6,2.5]],fin:[[0,2.3,-11.6,-20.6,1.0],[0,11.0,-17.2,-22.8,.5]],tp:[[.1,11.1,-17.2,-22.0,.5],[8.6,10.8,-20.6,-23.2,.18]],mk:[5.6,-18.6,.9],nm:[3.6,-17.4,.62],nc:0xb23a2e,no:'11051',band:-4.8,fr:2.8};
 caSide(g,F,M,{win:[11.2,7.4,3.6],door:[[13.4,14.8],[-6.2,-4.8]],ramp:[-7.2,-15.6],pr:19.6,A:K.wing[1],B:K.wing[2],l:[17.4,15.2,11.6,8,4.4,.8,-2.6,-9,-12.4],ant:[[12.4,.6],[9.6,.45],[10,-.5],[1,-.4]]});return caJet(M,F,K);};
DETAIL.ru.cargo=(t,lo)=>{const M=avI(t,lo,{sk:0x9da3a2,lt:0xb2b5b1,ln:0x666c6c,fine:1}),g=M.root,hi=M.hi; // Ilyushin Il-76MD
 const F=avFus([[23.0,.1,.1,-1.0,0,2],[22.4,.9,.8,-.95,0,2],[20.6,1.7,1.7,-.5,0,2],[18.2,2.2,2.3,-.12,0,2.1],[14,2.4,2.5,0,0,2.1],[-7,2.4,2.5,0,0,2.1],[-12.5,2.0,2.0,.5,0,2.1],[-18,1.1,1.25,1.15,0,2],[-21.6,.65,.75,1.5,0,2],[-23.2,.55,.65,1.6,0,2]],38);
 caWin(g,F,M,[[18.5,19.7,67,89,1],[18.4,19.6,43,65,1],[18.0,19.2,23,41,1]]);
 // the navigator's glazed nose below, radar bulge behind it
 for(let k=0;k<(lo?1:3);k++)for(let a=-150;a<-30;a+=lo?120:24)F.b(g,[20.7,21.4,22.0][k],lo?22.5:[21.3,21.9,22.5][k],M.gl,.02,a+1.5,a+(lo?118:22.5));avFus([[19.6,.05,.05,-2.0,0,2],[18.4,1.1,.8,-2.05,0,2],[15.4,1.15,.85,-2.15,0,2],[13.4,.05,.05,-2.2,0,2]],22).t(g,M.dk);
 const K={f:'ru',wing:[[1.6,2.4,6.8,-2.4,1.25],[6.0,2.25,3.6,-3.0,.95],[25.2,.9,-6.2,-8.9,.28]],tip:0,hump:[[9.6,.1,.1,2.2,0,2],[7.6,1.4,.75,2.2,0,2.2],[3,1.9,.85,2.25,0,2.3],[-3,1.7,.75,2.25,0,2.2],[-7,.1,.1,2.2,0,2]],eng:[[6.4,.2,5.6],[10.9,-.05,3.7]],er:.95,el:6.2,thin:1,
  pod:[[4.4,.05,.1,-1.8,2.2],[2.8,.95,.85,-1.95,2.25],[-4.4,.95,.9,-1.95,2.25],[-7.2,.05,.1,-1.6,2.1]],fin:[[0,2.1,-12.0,-21.0,.95],[0,10.6,-18.2,-23.2,.5]],tp:[[.1,10.7,-18.0,-22.8,.5],[8.7,10.3,-21.6,-24.2,.18]],mk:[5.2,-19.0,.85],nm:[3.4,-17.6,.55],nc:0x8a3026,no:'78842',band:-5.6,fr:2.45};
 caSide(g,F,M,{win:[12.2,8.4,4.6],door:[[14.4,15.8]],ramp:[-8,-17],pr:19.0,A:K.wing[1],B:K.wing[2],l:[17,13.2,9.8,6.2,2.6,-1,-4.2,-10,-14],ant:[[12.6,.6],[9.4,.5],[8.6,-.5]]});
 // rear gunner's place with two cannons
 avFus([[-22.6,.62,.72,1.6,0,2.4],[-23.6,.6,.7,1.62,0,2.6],[-24.5,.42,.5,1.6,0,2.4]],20).t(g,M.sk);avFus([[-23.4,.63,.42,1.9,0,2.6],[-24.1,.54,.4,1.88,0,2.6]],18).t(g,M.gl);for(const s of[-1,1])avBar(g,[s*.14,1.4,-24.4],[s*.14,1.4,-25.4],hi?.04:.08,M.mt,1);return caJet(M,F,K);};

// ---------------- turboprops with a high straight wing ----------------
function caTurbo(M,F,K){const g=M.root,hi=M.hi,sk=M.sk,[Q,T]=K.wing,pr=[];avFus(K.hump,24).t(g,sk);
 for(const s of[-1,1]){const S=a=>[s*a[0],...a.slice(1)],A=[0,Q[1],Q[2],Q[3],Q[4]],B=S(Q),C=S(T);avW(g,M,A,B,sk,{fl:[.22,.98,.74],cut:[.22,.98]});avW(g,M,B,C,sk,{tm:[.62,.75],fl:[.02,.97,.76],cut:[.02,.3,.97],sl:.1});
  if(hi){avLamp(g,C[0],C[1],C[2]-.2,s>0?0x8a2020:0x1f7a3a,.1);avS(g,A,B,M.st,.2,1,0,.02,.004);avS(g,B,C,M.st,0,1,0,.03,.004);for(const f of[.1,.32])avS(g,B,C,M.ln,f,f+.13,.4,.5,.006);}
  for(const x of K.eng){const f=x<Q[0]?Q:avLerp(Q,T,(x-Q[0])/(T[0]-Q[0]));pr.push(caProp(g,M,s*x,f[1]-K.dn,f[2]+K.fw,K.pr));}
  if(K.tank){const f=avLerp(Q,T,(K.tank-Q[0])/(T[0]-Q[0]));avPy(g,sk,s*K.tank,f[1]-.1,f[1]-.75,f[2]-1.9,2.4,.18);avTank(g,M,.62,8.4,s*K.tank,f[1]-1.25,f[2]-.9,sk);}
  avFus(K.pod.map(q=>[q[0],q[1],q[2],q[3],s*q[4],2.4]),18).t(g,sk);avW(g,M,S(K.tp[0]),S(K.tp[1]),sk,{tm:[.7,.9],fl:[.08,.96,.68]});
  if(avFI){avInsig(g,K.f,K.f==='us'?avSide(F,K.mk[1],8,s):avFinP(K.fin[0],K.fin[1],K.mk[0],K.mk[1],s),K.mk[2]);if(K.f==='cn')avInsig(g,'cn',avSide(F,-6.2,6,s),.62);avInsig(g,K.f,avWingP(B,C,6.2,-1.2),.85);avNum(g,K.no,K.nm.length>3?avSide(F,K.nm[1],K.nm[0],s):avFinP(K.fin[0],K.fin[1],K.nm[0],K.nm[1],s),K.nm[2],dm('plain',K.nc));avWick(g,M,K.fin[0],K.fin[1],[.5,.7,.9]);}}
 avW(g,M,K.fin[0],K.fin[1],sk,{tm:[.66,.86],fl:[.06,.95,.7]});avS(g,K.dor[0],K.dor[1],sk);F.b(g,K.band,K.band+1.0,M.tm,.02,0,180);
 return{g,p1:pr[0],p2:pr[1],p3:pr[2],p4:pr[3],mz:[],canopy:M.can,panel:[1.7,.8,K.fr,.12],dust:0};}
DETAIL.us.cargo_old=(t,lo)=>caHerc(t,lo);
// so = MC-130H of the special forces: grey, radar nose and infrared camera below it, refuelling pods under the wings (giant.js)
function caHerc(t,lo,so){const M=avI(t,lo,so?{sk:0x6a7074,lt:0x777d80,ln:0x3c4144,fine:1}:{pt:0x7d6a49,lt:0xa9aba4,ln:0x3d3f30,fine:1}),g=M.root,hi=M.hi;if(!so)M.sk=M.pt; // Lockheed C-130H Hercules
 const F=avFus([[15.4,.1,.12,-1.05,0,2],[15.0,.6,.6,-1.0,0,2],[13.8,1.1,1.1,-.8,0,2],[12.6,1.55,1.6,-.45,0,2.1],[11.2,1.98,2.05,-.08,0,2.2],[9.4,2.15,2.15,0,0,2.3],[-5,2.15,2.15,0,0,2.3],[-9,1.7,1.65,.5,0,2.2],[-12.6,.95,1.0,1.15,0,2.1],[-14.4,.3,.4,1.55,0,2]],36);F.t(g,M.sk,-20,200);F.t(g,M.lt,200,340);
 avFus([[15.45,.11,.13,-1.05,0,2],[15.0,.62,.62,-1.0,0,2],[13.8,1.12,1.12,-.8,0,2],[13.7,.9,.9,-.8,0,2]],36).t(g,M.bk);
 caWin(g,F,M,[[11.9,12.7,71,89,1],[11.8,12.7,51,69,1],[11.5,12.4,31,49,1],[11.6,12.3,8,28,1],[12.6,13.1,24,44,1],[10.5,11.2,22,42,1]]);
 const K={f:'us',wing:[[5.4,2.2,3.0,-1.9,.78],[20.2,2.75,1.9,-.55,.28]],hump:[[5.0,.1,.1,2.0,0,2],[3.6,1.5,.5,2.0,0,2.3],[-1.6,1.6,.5,2.0,0,2.3],[-4,.1,.1,1.95,0,2]],eng:[5.0,10.2],dn:.05,fw:1.0,tank:7.6,pr:{r:.62,R:2.05,n:4,l:5.6,chin:1,sp:M.bk},pod:[[4.6,.05,.1,-1.5,1.95],[3.2,.62,.7,-1.55,2.0],[-2.8,.62,.7,-1.55,2.0],[-4.4,.05,.1,-1.4,1.9]],
  tp:[[.5,1.75,-9.4,-13.3,.42],[8.0,1.75,-10.6,-13.0,.18]],fin:[[0,1.6,-8.2,-13.8,.6],[0,8.8,-11.4,-14.2,.24]],dor:[[0,1.7,-4.6,-9.2,.3],[0,3.6,-8.6,-9.8,.25]],mk:[0,6.6,.6],nm:[4.4,-12.4,.5],nc:so?0x2c3033:0xb9bcb6,no:so?'70023':'41664',band:-4.4,fr:2.15};
 caSide(g,F,M,{win:[8.0,4.4],door:[[8.8,10],[-5.4,-4.2]],ramp:[-5.6,-11.4],pr:12.4,A:K.wing[0],B:K.wing[1],l:[11,8.6,6.2,3.4,.4,-2.6,-6.8,-9.8],ant:[[9.4,.5],[7.2,.4],[6,-.4]]});if(hi)for(const s of[-1,1])avBar(g,[s*.4,2.7,9],[s*2.4,2.0,-11.6],.012,M.bk);
 if(so){avFus([[16.3,.1,.1,-1.35,0,2],[15.8,.5,.48,-1.3,0,2],[14.6,.98,.9,-1.15,0,2],[13.2,1.25,1.1,-1.0,0,2],[12.0,.6,.5,-1.1,0,2]],30).t(g,M.bk);avBall(g,M,.36,0,-2.15,12.3);for(const s of[-1,1]){avPy(g,M.sk,s*14.2,2.35,1.75,.7,1.8,.16);avTank(g,M,.34,4.2,s*14.2,1.45,.5,M.sk);}}
 return caTurbo(M,F,K);}
function caAn12(t,lo,cn){const M=avI(t,lo,{sk:cn?0x9ba3a5:0x8d9596,lt:cn?0xb4b9b8:0xa9b2b5,ln:0x5f6769,fine:1}),g=M.root,hi=M.hi,sk=M.sk; // Antonov An-12BP, and the Chinese Y-8C with its longer nose
 const N=cn?[[17.6,.06,.06,-.72,0,2],[17.2,.42,.4,-.7,0,2],[16.0,.95,.92,-.58,0,2],[14.4,1.45,1.42,-.34,0,2]]:[[15.6,.35,.36,-.62,0,2],[15.3,.72,.72,-.58,0,2],[14.4,1.15,1.14,-.45,0,2],[13.4,1.5,1.5,-.28,0,2]];
 const F=avFus([...N,[11.8,1.88,1.92,-.04,0,2.1],[9.6,2.05,2.08,0,0,2.2],[-5.6,2.05,2.08,0,0,2.2],[-9.8,1.6,1.6,.45,0,2.2],[-14.0,.85,.95,1.1,0,2.1],[-17.0,.5,.62,1.4,0,2]],36);F.t(g,sk,cn?-24:-14,cn?204:194);F.t(g,M.lt,cn?204:194,cn?336:346);
 caWin(g,F,M,[[12.2,13.1,68,89,1],[12.1,13.0,45,66,1],[11.7,12.7,24,43,1],[10.7,11.4,26,42,1]]);
 // glazed nose of the navigator, radar bulge under it
 const n0=cn?15.0:13.9,n1=cn?17.2:15.3,c=lo?1:cn?4:3;for(let k=0;k<c;k++){const a0=n0+(n1-n0)*k/c,a1=n0+(n1-n0)*(k+1)/c;for(let a=0;a<360;a+=lo?90:36)if(k<c-1||a%72===0||lo)F.b(g,a0+.03,a1-.03,M.gl,.018,a+2,a+(lo?88:34));}if(!cn)cyl(g,.34,.34,.04,M.gl,0,-.62,15.62,'z',avN(20,8));
 avFus([[14.4,.05,.05,-1.55,0,2],[13.4,.85,.62,-1.65,0,2],[11.2,.95,.7,-1.75,0,2],[9.6,.05,.05,-1.9,0,2]],22).t(g,M.dk);
 const K={f:cn?'cn':'ru',wing:[[5.2,2.1,3.4,-1.9,.75],[19,1.35,1.2,-.9,.25]],hump:[[5.2,.1,.1,1.9,0,2],[3.8,1.5,.5,1.9,0,2.3],[-1.6,1.6,.5,1.9,0,2.3],[-4,.1,.1,1.85,0,2]],eng:[4.9,9.8],dn:.12,fw:.9,pr:{r:.6,R:2.2,n:4,l:6.0,sp:M.lt},pod:[[4.6,.05,.1,-1.45,1.85],[3.2,.72,.7,-1.5,1.9],[-3.4,.72,.7,-1.5,1.9],[-5.2,.05,.1,-1.35,1.8]],
  tp:[[.4,1.7,-12.2,-15.7,.4],[6.1,1.8,-13.6,-15.6,.16]],fin:[[0,1.7,-10.4,-16.4,.55],[0,7.8,-14.6,-17.2,.22]],dor:[[0,1.8,-5.0,-11.6,.3],[0,3.3,-10.8,-12.6,.25]],mk:[3.3,-14.4,.62],nm:cn?[4,8.0,.55,1]:[4,8.0,.62,1],nc:cn?0xb23a2e:0x8a3026,no:cn?'10254':'12',band:-4.6,fr:2.05};
 caSide(g,F,M,{win:[8.8,5.6,-3],door:[[9.4,10.6]],ramp:[-6,-13],pr:12.6,A:K.wing[0],B:K.wing[1],l:[10.2,7,4.6,1.8,-1,-3.8,-7.8,-11],ant:[[9,.5],[6.8,.4],[5.6,-.4]]});
 if(cn)avFus([[-16.8,.5,.62,1.4,0,2],[-17.8,.3,.4,1.46,0,2],[-18.6,.04,.06,1.5,0,2]],16).t(g,sk);else{avFus([[-16.8,.52,.64,1.4,0,2.4],[-17.8,.52,.62,1.42,0,2.6],[-18.5,.36,.44,1.4,0,2.4]],18).t(g,sk);avFus([[-17.0,.55,.4,1.72,0,2.6],[-18.2,.45,.34,1.7,0,2.6]],18).t(g,M.gl);for(const s of[-1,1])avBar(g,[s*.12,1.22,-18.4],[s*.12,1.22,-19.4],hi?.035:.08,M.mt,1);}
 if(hi)avBar(g,[0,2.9,9],[0,7.0,-14.8],.012,M.bk);return caTurbo(M,F,K);}
DETAIL.cn.cargo_old=(t,lo)=>caAn12(t,lo,true);DETAIL.ru.cargo_old=(t,lo)=>caAn12(t,lo,false);

// ---------------- parachute: open canopy with its lines, hangs 14 m above the load ---------------- (scaled by cargo.gd)
for(const f of['us','cn','ru'])DETAIL[f].chute=(t,lo)=>{const P=pal(t),g=grp(),n=lo?12:28,c=dm('skin',f==='us'?0x6f7558:f==='cn'?0x7a8468:0xc9c6b4),d=dm('skin',f==='us'?0x5e6449:f==='cn'?0x67715a:0xb6b2a0),tm=dm('team',P.acc),ln=dm('plain',0x9a978a),pr=[[.35,14.9],[1.6,14.75],[3.4,13.9],[4.6,12.5],[5.05,11.0],[4.85,10.1]];
 const L=[[],[],[]],pt=(k,i)=>{const a=k/n*Math.PI*2,r=pr[i][0]*(1-(k%2?.045:0));return[Math.cos(a)*r,pr[i][1],Math.sin(a)*r];};
 for(let k=0;k<n;k++)for(let i=0;i<pr.length-1;i++){const a=pt(k,i),b=pt(k+1,i),e=pt(k+1,i+1),h=pt(k,i+1),q=L[i===1?2:(k>>1)%2];q.push(...a,...b,...e,...a,...e,...h);q.push(...a,...e,...b,...a,...h,...e);}
 L.forEach((v,i)=>{const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.Float32BufferAttribute(v,3));G.computeVertexNormals();g.add(new THREE.Mesh(G,[c,d,tm][i]));});
 avLO=lo;avTHIN=0;for(let k=0;k<n;k+=lo?4:2)avBar(g,pt(k,pr.length-1),[Math.cos(k/n*Math.PI*2)*.12,1.2,Math.sin(k/n*Math.PI*2)*.12],lo?.03:.014,ln);avBar(g,[0,1.3,0],[0,0,0],.04,ln);avTHIN=.075;return{g,dust:0};};
// wheels, shown on the ground only: [height of the model above its wheels, legs...] like GEARS in detail_fleet.js
const CAGEAR={us:{cargo:[4.35,[17.6,-2.8,.55,2],[3.2,.6,-2.9,.62,3]],cargo_old:[2.95,[9.6,-1.8,.42,2],[1.95,.4,-1.7,.62,2]]},cn:{cargo:[3.75,[15.0,-2.4,.5,2],[2.7,.4,-2.4,.58,3]],cargo_old:[3.0,[9.0,-1.8,.4,2],[1.8,.2,-1.7,.56,2]]},ru:{cargo:[3.6,[16.0,-2.0,.52,2],[2.3,-.6,-2.2,.62,2]],cargo_old:[3.0,[9.0,-1.8,.4,2],[1.8,.2,-1.7,.56,2]]}};
if(typeof avGear!=='undefined')for(const f in CAGEAR)for(const ty in CAGEAR[f]){const F=DETAIL[f][ty],S=CAGEAR[f][ty];DETAIL[f][ty]=(t,lo)=>{const o=F(t,lo);o.gear=avGear(o.g,t,lo,S);o.gy=S[0];return o;};}
