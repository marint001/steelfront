'use strict';
// Detailed models: jet kamikaze drones with their trucks, and the rocket launchers of Thailand (DTI-1G, D11A) and Cambodia (PHL-03, RM-70). Soldiers: detail_misc.js. Data: special.js
{
// ---------------- jet kamikaze drones, small turbojet instead of a propeller ----------------
function jetDrone(t,lo,f){const M=avI(t,lo,{sk:f==='us'?0x8a9094:f==='cn'?0x7d8488:0x44494d}),g=M.root,hi=M.hi,sk=M.sk;let F;
 if(f==='ru'){ // Geran-3: the delta of the Geran-2 with the engine in a pod on its back
  F=avFus([[2.0,.02,.02,-.02,0,2],[1.86,.09,.09,-.01,0,2],[1.5,.17,.17,0,0,2.1],[1.0,.21,.22,.01,0,2.2],[-.8,.21,.21,.02,0,2.4],[-1.5,.16,.16,.02,0,2.3]],24);F.t(g,sk);
  for(const s of[-1,1]){avS(g,[s*.12,0,1.45,-1.35,.16],[s*.42,0,.9,-1.38,.14],sk);avW(g,M,[s*.42,0,.9,-1.38,.14],[s*1.3,0,-.75,-1.52,.06],sk,{tm:[.5,.72],fl:[.05,.95,.82]});avW(g,M,[s*1.3,-.24,-.78,-1.54,.05],[s*1.3,.32,-1.08,-1.74,.035],sk,{tm:[.55,.9]});}
  avS(g,[0,.18,-.5,-1.2,.09],[0,.34,-.55,-1.2,.09],sk);const E=avFus([[-.25,.11,.11,.44,0,2],[-.4,.135,.135,.44,0,2],[-1.2,.135,.135,.44,0,2],[-1.65,.085,.085,.44,0,2]],20);E.t(g,M.mt);cyl(g,.088,.088,.02,M.bk,0,.44,-.24,'z',avN(16,7));cyl(g,.07,.07,.03,M.bn,0,.44,-1.66,'z',avN(16,7));F.b(g,-.5,-.25,M.tm,.008,30,150);}
 else if(f==='us'){ // Barracuda-500: slim body, straight wings that fold out, three tail fins, intake under the back
  F=avFus([[1.95,.02,.02,0,0,2],[1.8,.1,.09,0,0,2.2],[1.45,.17,.16,0,0,2.7],[.9,.2,.19,0,0,3.2],[-1.2,.2,.19,0,0,3.2],[-1.8,.12,.12,.02,0,2.4]],26);F.t(g,sk);
  for(const s of[-1,1]){avW(g,M,[s*.14,.17,.28,-.12,.05],[s*1.45,.19,-.1,-.36,.03],sk,{tm:[.62,.82],fl:[.3,.9,.76]});avW(g,M,[s*.1,-.02,-1.2,-1.6,.045],[s*.55,-.28,-1.42,-1.68,.025],sk,{});}avW(g,M,[0,.1,-1.15,-1.6,.05],[0,.62,-1.42,-1.7,.03],sk,{tm:[.45,.85]});
  avC(g,.2,.12,.5,M.dk,0,-.22,-.55,.03);cyl(g,.085,.085,.05,M.bn,0,.02,-1.81,'z',avN(16,7));F.b(g,.45,.75,M.tm,.008,20,160);if(hi)avBall(g,M,.055,0,-.18,1.3);}
 else{ // CS-500: flat body with chines, swept wings and two leaning fins
  F=avFus([[1.9,.03,.02,0,0,2],[1.6,.17,.08,0,0,2],[1.0,.28,.15,.01,0,2.1],[-.9,.3,.17,.02,0,2.2],[-1.55,.2,.12,.03,0,2.2]],26);F.t(g,sk);
  for(const s of[-1,1]){avW(g,M,[s*.2,.02,.75,-.95,.1],[s*1.35,.03,-.72,-1.25,.04],sk,{tm:[.55,.76],fl:[.2,.92,.8]});avW(g,M,[s*.2,.12,-.95,-1.5,.05],[s*.42,.52,-1.3,-1.66,.03],sk,{tm:[.5,.9]});}
  avC(g,.24,.1,.4,M.dk,0,.2,-.1,.03);cyl(g,.1,.1,.05,M.bn,0,.03,-1.56,'z',avN(16,7));F.b(g,-.1,.12,M.tm,.008,200,340);if(hi)avBall(g,M,.055,0,-.13,1.2);}
 if(hi)F.l(g,[1.4,.6,-.4],M.ln);return{g,mz:[],dust:0};}
for(const f of['us','cn','ru'])DETAIL[f].d_kamj=(t,lo)=>jetDrone(t,lo,f);
// three drones in launch boxes side by side, raised a little
function boxes(c,z,n,w,l,m){const{g,hi,mt,pt,tm,dk,cv}=c,q=grp(g,0,1.75,z);q.rotation.x=-.24;gvBig(c,q,n*w+.1,.12,l*.96,mt,0,-.06,0,.02);
 for(let k=0;k<n;k++){const x=(k-(n-1)/2)*w;gvBig(c,q,w-.06,w-.04,l,m,x,w/2,0,.04);if(hi){for(const e of[-1,1]){gvBig(c,q,w-.02,w,.08,mt,x,w/2,e*l*.32,.01);box(q,w-.16,w-.14,.02,dk,x,w/2,e*(l/2+.004));}cyl(q,.03,.03,.1,mt,x,w+.02,l*.2,'y',8);}else box(q,w-.16,w-.14,.02,dk,x,w/2,l/2+.01);}
 for(const s of[-1,1])cbox(q,.03,.36,1.1,tm,s*(n*w/2+.0),w*.5,.2,.005);cbox(q,1.2,.03,.5,tm,0,w-.0,.9,.005);cbox(q,1.2,.18,.03,tm,0,w*.5,-l/2-.02,.004);if(hi)for(const s of[-1,1]){const h=cyl(g,.07,.07,1.3,mt,s*.7,1.75,z+l*.28,'y',10);h.rotation.x=.35;}}
DETAIL.us.kamj=(t,lo)=>{const c=gv(t,lo),{g,hi}=c;gvFmtv(c,{F:3.9,B:-3.85,zs:[2.95,-1.7,-3.0]});gvBed(c,-3.8,1.6,1.24,1.15);gvArch(c,1.0,-3.6,-1.1,1.28,.44);boxes(c,-1.35,3,.8,4.5,c.cv2);if(hi)gvBox(c,g,1.8,.5,.4,0,1.55,1.4);return{g:c.root,mz:[mz(g,0,3.4,1.1)]};};
for(const f of['cn','ru'])DETAIL[f].kamj=(t,lo)=>{const c=gv(t,lo),{g}=c;gvCoe(c,{style:f,F:3.9,B:-3.85,zs:[2.95,-1.7,-3.0],top:f==='cn'?2.65:2.7,mid:.9});gvBed(c,-3.8,1.6,1.3,1.15);gvArch(c,1.0,-3.6,-1.1,1.32,.44);boxes(c,-1.35,3,.8,4.5,f==='cn'?c.pt:c.cv2);return{g:c.root,mz:[mz(g,0,3.4,1.1)]};};

// ---------------- launchers ----------------
function base(c,x=.95,l=2.7){const{g,hi,pt,mt,lo}=c,tu=grp(g,0,1.66,-2.4);cyl(tu,.95,1.0,.2,mt,0,0,0,'y',lo?10:26);gvBig(c,tu,x*2.1,.26,l,pt,0,.2,-.35,.03);for(const s of[-1,1]){gvBig(c,tu,.2,.42,.6,pt,s*x,.4,-1.35,.03);if(hi){const h=cyl(tu,.09,.09,1.6,mt,s*.5,.36,-.4,'z',12);h.rotation.x=1.47;}}return[tu,grp(tu,0,.4,-1.5)];}
const done=(c,tu,pv,y,z,y2=y,z2=z)=>({g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,y,z),mz(pv,0,y2,z2)],maxE:1.1});
// DTI-1G: four big square canisters, two on two, on an 8x8 truck
function dti(t,lo){const c=gv(t,lo),{g,hi,mt,tm,pt,dk}=c,z0=gvHeavy(c,{kind:'cn',F:5.1,B:-4.85,zs:[3.8,2.2,-1.95,-3.45]});gvBed(c,-4.8,z0-.6,1.52,1.4);gvJacks(c,-4.55);gvJacks(c,.6);if(hi)for(const s of[-1,1])gvBox(c,g,.5,.5,1.3,s*1.15,1.82,1.45,s);
 const[tu,pv]=base(c);gvBig(c,pv,2.1,.14,5.6,mt,0,.06,2.4,.02);
 for(const x of[-.5,.5])for(const y of[.58,1.5]){gvBig(c,pv,.92,.88,6.6,pt,x,y,2.75,.05);box(pv,.76,.72,.02,dk,x,y,6.06);if(hi){for(const z of[-.35,.9,2.2,3.5,4.8,5.9])gvBig(c,pv,.97,.93,.09,pt,x,y,z,.015);cbox(pv,.7,.66,.03,c.cv2,x,y,6.07,.02);cyl(pv,.1,.1,.04,mt,x,y,6.09,'z',12);box(pv,.76,.72,.02,dk,x,y,-.56);}}
 for(const s of[-1,1])cbox(pv,.03,.5,1.2,tm,s*.985,1.05,1.6,.005);cbox(pv,1.3,.03,.8,tm,0,1.985,1.5,.005);cbox(pv,1.2,.16,.03,tm,0,1.05,-.6,.004);return done(c,tu,pv,1.05,6.2);}
// D11A: Israeli launcher with two different boxes, ten 160 mm and four 306 mm rockets
function d11a(t,lo){const c=gv(t,lo),{g,hi,mt,tm,pt,cv2}=c,z0=gvHeavy(c,{kind:'mzkt',F:4.9,B:-4.7,zs:[3.6,2.0,-1.95,-3.45]});gvBed(c,-4.65,z0-.6,1.52,1.4);gvJacks(c,-4.4);gvJacks(c,.4);if(hi)for(const s of[-1,1])gvBox(c,g,.5,.5,1.0,s*1.15,1.82,1.1,s);
 const[tu,pv]=base(c);gvBig(c,pv,2.7,.14,4.4,mt,0,.08,2.0,.02);gvBig(c,pv,.1,1.0,3.6,mt,0,.62,1.9,.02);
 gvPod(c,pv,1.2,.95,-.3,3.9,-.68,.66,cv2,[...gvRow(4,.26).map(x=>[x,.28]),...gvRow(2,.52).map(x=>[x,0]),...gvRow(4,.26).map(x=>[x,-.28])],.1);gvPod(c,pv,1.2,.95,-.3,4.9,.68,.66,pt,[[-.27,.23],[.27,.23],[-.27,-.23],[.27,-.23]],.185);
 for(const s of[-1,1]){cbox(pv,.03,.36,1.1,tm,s*1.315,.7,1.6,.005);cbox(pv,.7,.03,.7,tm,s*.68,1.175,1.2,.005);}cbox(pv,1.2,.14,.03,tm,0,.2,-.36,.004);if(hi)for(const z of[.4,3.3])gvBig(c,pv,2.62,.06,.12,mt,0,1.17,z,.01);
 const m=mz(pv,-.68,.66,4.05),n=mz(pv,.68,.66,5.05);return{g:c.root,turret:tu,pivot:pv,mz:[m,n],maxE:1.1};}
// PHL-03: twelve open 300 mm tubes behind a wide cab
function phl3(t,lo){const c=gv(t,lo),{g,hi,mt,tm,pt,dk,cv}=c,z0=gvHeavy(c,{kind:'mzkt',F:5.05,B:-4.75,zs:[3.75,2.1,-1.95,-3.5]});gvBed(c,-4.7,z0-.6,1.52,1.4);gvJacks(c,-4.45);if(hi)for(const s of[-1,1])gvBox(c,g,.55,.55,1.3,s*1.12,1.84,1.3,s);
 const[tu,pv]=base(c,.98,2.6),T=[];for(const y of[.32,.72])for(const x of[-.87,-.45,.45,.87])T.push([x,y]);for(const x of[-.63,-.21,.21,.63])T.push([x,1.12]);
 for(const[x,y]of T){cyl(pv,.185,.185,5.5,pt,x,y,2.4,'z',lo?6:16);cyl(pv,.155,.155,.02,dk,x,y,5.155,'z',lo?6:14);if(hi){cyl(pv,.155,.155,.02,cv,x,y,-.355,'z',12);for(const z of[-.25,1.2,2.6,4.0,5.0])cyl(pv,.2,.2,.07,mt,x,y,z,'z',16);}}
 for(const z of[.3,2.2,4.1]){gvBig(c,pv,2.2,.12,.14,mt,0,.1,z,.02);for(const s of[-1,1])gvBig(c,pv,.08,.9,.14,pt,s*1.1,.5,z,.02);}for(const s of[-1,1])cbox(pv,.03,.36,1.1,tm,s*1.15,.52,1.25,.005);cbox(pv,1.3,.03,.7,tm,0,1.32,1.25,.005);cbox(pv,1.2,.14,.03,tm,0,.05,-.2,.004);return done(c,tu,pv,.72,5.3);}
// RM-70: armoured 8x8 truck with forty 122 mm tubes and forty more rockets behind the cab
function rm70(t,lo){const c=gv(t,lo),{g,hi,mt,tm,pt}=c,z0=gvHeavy(c,{kind:'cn',F:4.6,B:-4.4,zs:[3.3,1.75,-1.55,-3.1]});gvBed(c,-4.35,z0-.5,1.5,1.35);
 gvTubes(c,g,10,4,.205,.088,-.62,1.9,1.72,pt);for(const s of[-1,1])gvBig(c,g,.08,1.0,2.7,pt,s*1.14,2.0,.62,.02);gvBig(c,g,2.36,.06,2.7,pt,0,2.55,.62,.02);if(hi)for(const s of[-1,1])cbox(g,.03,.3,.8,tm,s*1.19,2.1,.7,.005);
 const tu=grp(g,0,1.6,-2.75);cyl(tu,.75,.82,.2,mt,0,.02,0,'y',lo?10:24);gvBig(c,tu,1.5,.16,1.7,pt,0,.18,-.2,.02);for(const s of[-1,1])gvBig(c,tu,.14,.4,.5,pt,s*.72,.36,-.85,.02);if(hi){const h=cyl(tu,.06,.06,1.0,mt,0,.32,-.2,'z',10);h.rotation.x=1.4;}
 const pv=grp(tu,0,.46,-.9);gvTubes(c,pv,10,4,.205,.088,-.15,2.85,.2,pt);gvBig(c,pv,1.9,.08,2.4,mt,0,.05,1.2,.01);for(const s of[-1,1])cbox(pv,.03,.34,.8,tm,s*1.05,.5,.75,.005);cbox(pv,1.2,.03,.6,tm,0,.96,.75,.005);cbox(pv,1.2,.14,.03,tm,0,.03,-.1,.004);const r=done(c,tu,pv,.5,3.0);r.maxE=.95;return r;}
for(const f of['us','cn','ru'])Object.assign(DETAIL[f],{dti,d11a,phl3,rm70});
}
