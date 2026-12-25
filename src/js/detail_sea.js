'use strict';
// Detailed models: landing craft (`lcu`, `lcu_old`), river and patrol boats (`rboat`, `rboat_old`) and sea drones (`usv`). Conventions are in detail.js; the helpers av... are in
// detail_air.js. Every name here starts with sb. y = 0 is the waterline. Landing craft return the bow ramp as the part `w1`: it hinges at the front edge of the vehicle deck,
// rotation.x = 0 is closed and rotation.x = `open` lies on the beach. They also return `deck` = [z from, z to, y, width] of the free vehicle deck.
{
const sbTorus=(p,m,r,q,x,y,z,yaw=0)=>{const M=new THREE.Mesh(new THREE.TorusGeometry(r,q,6,12),m);M.position.set(x,y,z);M.rotation.y=yaw;p.add(M);return M;};
function sbI(t,lo,o={}){const M=avShipI(t,lo,{sk:o.sk,deck:o.deck});avTHIN=o.thin||.075;M.red=dm('plain',o.under||0x6a2c26);if(o.camo){M.sk=dm('paint',o.sk);M.deck=dm(o.dk2?'skin':'paint',o.deck||o.sk);}M.or=dm('plain',0xb4532a);return M;}
// hull of a fast boat through stations [z, half width at the deck, half width at the chine, deck height, chine height, keel height, how far the keel lies behind the deck edge]
function sbHull(g,M,S,o={}){if(avLO)S=S.filter((q,i)=>i!==1);const wl=o.wl===undefined?.12:o.wl,T=[],n=avLO?1:o.n||4;for(let i=0;i<S.length-1;i++)for(let k=0;k<n;k++){const u=k/n,A=S[Math.max(0,i-1)],B=S[i],C=S[i+1],D=S[Math.min(S.length-1,i+2)];
  T.push(B.map((v,j)=>!j||o.straight?v+(C[j]-v)*u:.5*(2*v+(C[j]-A[j])*u+(2*A[j]-5*v+4*C[j]-D[j])*u*u+(3*v-A[j]-3*C[j]+D[j])*u*u*u)));}T.push(S[S.length-1]);for(const q of T){q[1]=Math.max(.02,q[1]);q[2]=Math.max(.01,q[2]);}
 const half=(q,y)=>y>=q[4]?q[2]+(q[1]-q[2])*(y-q[4])/(q[3]-q[4]):q[2]*Math.max(0,(y-q[5])/(q[4]-q[5])),pt=(q,y,e=0)=>{y=Math.max(y,q[5]);return[half(q,y)+e,y,q[0]-q[6]*(q[3]-y)/(q[3]-q[5])];};
 const ring=(q,Y,e=0)=>{const L=Y.map(y=>pt(q,y,e));return[...L,...L.slice().reverse().map(a=>[-a[0],a[1],a[2]])];};
 avL(g,T.map(q=>ring(q,avLO?[q[5],wl]:[q[5],Math.min(q[4],wl),wl])),M.red);avL(g,T.map(q=>ring(q,[wl,Math.max(q[4],wl),q[3]])),M.sk);if(!avLO&&o.boot!==false)avL(g,T.map(q=>ring(q,[wl-.05,wl+.07],.012)),M.bk,{c1:T[T.length-1][5]<wl});
 const at=z=>{for(let i=0;i<T.length-1;i++)if(z<=T[i+1][0])return avLerp(T[i],T[i+1],Math.max(0,(z-T[i][0])/(T[i+1][0]-T[i][0])));return T[T.length-1];};
 if(o.deck!==false)avL(g,T.map(q=>{const w=Math.max(.01,q[1]-.07),y=q[3]+.025;return[[w,y,q[0]-.05],[-w,y,q[0]-.05],[-w,y-.08,q[0]-.05],[w,y-.08,q[0]-.05]];}),M.deck);
 return{at,y:z=>at(z)[3],w:z=>at(z)[1],x:(z,y)=>half(at(z),y),
  // strip on both sides of the hull between two heights below the deck edge, laid on the skin; far = also in the far version
  band:(z0,z1,a,b,m,e=.02,sl=0,far=true)=>{if(avLO&&!far)return;if(avLO)e=Math.max(e,.05);const k=avLO?3:Math.min(26,Math.max(6,Math.ceil((z1-z0)*1.6))),lv=!avLO&&b-a>.3?[0,.5,1]:[0,1];
   const on=(z,d)=>{let u=z,y=0;for(let i=0;i<9;i++){const q=at(u);y=q[3]-d;u=z+q[6]*d/(q[3]-q[5]);}return pt(at(u),y,e);};
   for(const s of[-1,1]){const R=[];for(let i=0;i<=k;i++){const P=lv.map(f=>on(z0+(z1-z0)*i/k+sl*f,a+(b-a)*f)).map(p=>[s*p[0],p[1],p[2]]);R.push([...P,...P.slice().reverse().map(p=>[p[0]-s*(e+.03),p[1],p[2]])]);}avL(g,R,m);}},
  rail:(z0,z1,h,step=1.2,inn=.1)=>{for(const s of[-1,1]){const n2=Math.max(1,Math.round((z1-z0)/step)),L=[];for(let i=0;i<=n2;i++){const q=at(z0+(z1-z0)*i/n2);L.push([s*Math.max(.02,q[1]-inn),q[3],q[0]]);}sbRail(g,M,L,h);}}};}
// guard rail along points
function sbRail(g,M,L,h=.9,r=.018,mid=1){if(avLO)return;L.forEach((a,i)=>{avBar(g,a,[a[0],a[1]+h,a[2]],r,M.dk);const b=L[i+1];if(b)for(const k of mid?[.5,1]:[1])avBar(g,[a[0],a[1]+h*k,a[2]],[b[0],b[1]+h*k,b[2]],r*.75,M.dk);});}
// open landing craft through stations [z, half width at the top, half width at the water, top of the side, keel, slope of the bow]; o.yd deck height, o.di half width of the vehicle deck
function sbCraft(g,M,S,o){const wl=.25,{yd,di}=o,off=(q,y)=>q[0]+q[5]*(y-yd),half=(q,y)=>y<=wl?q[2]:q[2]+(q[1]-q[2])*(y-wl)/(q[3]-wl),P=(q,L)=>L.map(([x,y])=>[x,y,off(q,y)]);
 for(const s of[-1,1])avL(g,S.map(q=>P(q,[[half(q,wl),wl],[half(q,yd),yd],[q[1],q[3]],[di,q[3]],[di,yd],[di,wl]].map(a=>[s*a[0],a[1]]))),M.sk);
 avL(g,S.map(q=>P(q,[[di,yd],[-di,yd],[-di,wl],[di,wl]])),M.deck);
 avL(g,S.map(q=>{const L=[[q[2],wl],[q[2]*.98,wl+(q[4]-wl)*.55],[q[2]*.8,q[4]]];return P(q,[...L,...L.slice().reverse().map(a=>[-a[0],a[1]])]);}),M.red);
 if(!avLO)avL(g,S.map(q=>P(q,[[half(q,wl-.06)+.012,wl-.06],[half(q,wl+.1)+.012,wl+.1],[-half(q,wl+.1)-.012,wl+.1],[-half(q,wl-.06)-.012,wl-.06]])),M.bk,{c1:false,c0:false});
 const at=z=>{for(let i=0;i<S.length-1;i++)if(z<=S[i+1][0])return avLerp(S[i],S[i+1],Math.max(0,(z-S[i][0])/(S[i+1][0]-S[i][0]||1)));return S[S.length-1];};
 return{at,x:(z,y)=>half(at(z),y),y:z=>at(z)[3],
  // solid part between the sides: engine room, after deck
  fill:(z0,z1,y,m)=>{box(g,di*2,y-yd+.1,z1-z0,M.sk,0,(y+yd)/2-.05,(z0+z1)/2);box(g,di*2-.1,.05,z1-z0-.1,m||M.deck,0,y+.02,(z0+z1)/2);},
  band:(z0,z1,y0,y1,m,e=.02,sl=0)=>{if(avLO)e=.04;const k=avLO?2:8,on=(z,y)=>{z=Math.max(z,S[0][0]+.01);let u=z;for(let i=0;i<9;i++)u=z-at(u)[5]*(y-yd);return[half(at(u),y)+e,y,z];};
   for(const s of[-1,1]){const R=[];for(let i=0;i<=k;i++){const P=[[y0,0],[y1,sl]].map(([y,d])=>on(z0+(z1-z0)*i/k+d,y)).map(p=>[s*p[0],p[1],p[2]]);R.push([...P,...P.slice().reverse().map(p=>[p[0]-s*(e+.03),p[1],p[2]])]);}avL(g,R,m);}},
  // frames on the inside, bollards and rubbing strakes
  ribs:(z0,z1,n,h=.12)=>{if(avLO)return;for(const s of[-1,1])for(let i=0;i<n;i++){const z=z0+(z1-z0)*i/(n-1),y=at(z)[3];box(g,h,y-yd,.1,M.sk,s*(di-h/2),(y+yd)/2,z);}},
  strake:(z0,z1,y,h=.16,d=.1)=>{if(avLO)return;for(const s of[-1,1]){const L=S.map(q=>q[0]).filter(z=>z>z0&&z<z1),Z=[z0,...L,z1];avL(g,Z.map(z=>{const q=at(z),x=half(q,y),zz=off(q,y);return[[s*(x-.03),y-h/2,zz],[s*(x+d),y-h/2,zz],[s*(x+d),y+h/2,zz],[s*(x-.03),y+h/2,zz]];}),M.dk);}},
  boll:L=>{if(!avLO)for(const z of L)for(const s of[-1,1])for(const d of[-.2,.2]){const q=at(z);cyl(g,.09,.09,.34,M.dk,s*((q[1]+di)/2),q[3]+.17,z+d,'y',8);cyl(g,.12,.12,.05,M.dk,s*((q[1]+di)/2),q[3]+.35,z+d,'y',8);}},
  tyres:(L,y)=>{if(!avLO)for(const z of L)for(const s of[-1,1])sbTorus(g,M.bk,.3,.12,s*(half(at(z),y)+.1),y,z,Math.PI/2);}};}
// bow ramp: w half width, h length of the plate, s slope of the bow. grid = open grating at the end, as long as that
function sbRamp(g,M,zh,yd,w,h,s,o={}){const r=grp(g,0,yd,zh+.03),q=grp(r,0,0,0),hi=!avLO;q.rotation.x=Math.atan(s);const hp=h-(o.grid||0),m=o.m||M.sk;avC(q,w*2,hp+.16,.16,m,0,hp/2-.08,.09,.03);
 if(hi){const n=o.n||6;for(let i=0;i<=n;i++)avC(q,.09,hp-.3,.1,m,(i/n-.5)*(w*2-.3),hp/2,.21,.02);for(const y of[.3,hp-.2])avC(q,w*2-.1,.12,.12,m,0,y,.2,.02);const k=Math.round(hp/.32);for(let i=1;i<k;i++)box(q,w*2-.5,.05,.04,M.dk,0,i*hp/k,-.005);
  for(const e of[-1,1]){cyl(r,.1,.1,.5,M.dk,e*w*.75,-.02,.06,'x',8);cyl(q,.09,.09,.24,M.dk,e*(w-.25),hp-.25,.32,'z',8);}cyl(r,.1,.1,.5,M.dk,0,-.02,.06,'x',8);}
 if(o.grid){if(hi){const n=12;for(let i=0;i<=n;i++)avBar(q,[(i/n-.5)*(w*2-.1),hp,.09],[(i/n-.5)*(w*2-.1),h,.09],.045,m);avC(q,w*2,.12,.14,m,0,h-.06,.09,.02);}else box(q,w*2,o.grid*.4,.12,m,0,h-o.grid*.2,.09);}
 if(o.tm)box(q,w*o.tm[0],o.tm[1],.03,M.tm,0,o.tm[2],o.tm[3]||.275);return{r,open:+(Math.PI/2-Math.atan(s)+(o.down||Math.asin(Math.min(.6,(yd+.35)/h)))).toFixed(3)};}
// ---------------- guns: all return {turret, pivot, m} ----------------
// machine guns on a pedestal; o.n barrels, o.len, o.h height of the gun, o.sh shield half width
function sbMG(p,M,x,y,z,o={}){const hi=!avLO,h=o.h||1.0,len=o.len||1.5,n=o.n||1,sp=o.sp||.3,tu=grp(p,x,y,z);if(avLO&&o.two){box(tu,.24,h,.24,M.dk,0,h/2,0);box(tu,.16,.16,len+.3,M.mt,0,h,len/2-.15);return{turret:tu,pivot:tu,m:mz(tu,0,h+.02,len)};}cyl(tu,.2,.1,h-.12,M.dk,0,(h-.12)/2,0,'y',avN(12,5));const pv=grp(tu,0,h,0);
 for(let i=0;i<n;i++){const X=(i-(n-1)/2)*sp;avC(pv,.13,.17,.75,M.mt,X,0,.05,.02);cyl(pv,.026,.022,len-.4,M.mt,X,.02,(len+.4)/2,'z',avN(8,4));if(hi){cyl(pv,.045,.045,(len-.4)*.45,M.mt,X,.02,.4+(len-.4)*.22,'z',8);cyl(pv,.036,.036,.09,M.mt,X,.02,len-.05,'z',8);avC(pv,.16,.2,.3,M.ol,X+(i||n===1?1:-1)*.17,.0,.05,.02);}}
 if(o.sh){for(const s of[-1,1]){const q=avC(pv,o.sh*.86,.62,.03,M.sk,s*(o.sh*.5+.03),.06,.42,.01);q.rotation.y=s*.28;}if(hi)avC(pv,.3,.1,.03,M.sk,0,.33,.44,.01);}
 if(hi){avBar(pv,[-.12,.02,-.38],[.12,.02,-.38],.018,M.dk);for(const s of[-1,1])avBar(pv,[s*.1,.0,-.38],[s*.1,.14,-.42],.02,M.dk);avC(tu,(n-1)*sp+.24,.08,.3,M.dk,0,h-.12,.05,.02);if(o.seat){avC(tu,.34,.05,.3,M.dk,0,h-.5,-.6,.01);avBar(tu,[0,h-.5,-.6],[0,.25,-.1],.03,M.dk);}}
 return{turret:tu,pivot:pv,m:mz(pv,0,.02,len)};}
// remote weapon station
function sbRws(p,M,x,y,z,o={}){const hi=!avLO,ped=o.ped||.15,len=o.len||1.75,tu=grp(p,x,y,z);cyl(tu,.34,.3,ped,M.sk,0,ped/2,0,'y',avN(18,6));avC(tu,.62,.14,.62,M.sk,0,ped+.07,0,.03);if(hi)for(const s of[-1,1])avC(tu,.1,.42,.4,M.sk,s*.27,ped+.33,0,.03);else box(tu,.2,.4,.3,M.sk,0,ped+.3,0);
 const pv=grp(tu,0,ped+.42,.02);avC(pv,.2,.22,.95,M.mt,0,0,.05,.03);cyl(pv,.032,.026,len-.5,M.mt,0,.02,(len+.5)/2,'z',avN(10,4));if(hi)avC(pv,.26,.3,.46,M.sk,.47,.04,0,.03);avC(pv,.26,.36,.42,M.sk,-.47,.1,0,.03);
 if(hi){cyl(pv,.055,.05,(len-.5)*.4,M.mt,0,.02,.5+(len-.5)*.2,'z',10);cyl(pv,.045,.045,.12,M.mt,0,.02,len-.06,'z',10);cyl(pv,.045,.045,.01,M.bk,0,.02,len+.004,'z',8);cyl(pv,.085,.085,.04,M.gl,-.47,.17,.215,'z',12);cyl(pv,.055,.055,.04,M.gl,-.47,-.0,.215,'z',10);avC(pv,.3,.05,.3,M.sk,-.47,.3,.07,.01);avBar(pv,[.32,.05,.05],[.12,.03,.05],.05,M.dk);cyl(tu,.14,.14,.05,M.dk,0,ped+.17,0,'y',10);}
 return{turret:tu,pivot:pv,m:mz(pv,0,.02,len)};}
// plate bent around the gun: points [x, y at the bottom, z] from right to left, leaning back
function sbShield(p,m,S){for(let i=0;i<S.length-1;i++){const f=q=>[[q[0],q[1],q[2]],[q[0]*.92,1.75,q[2]-.35],[q[0]*.92,1.75,q[2]-.4],[q[0],q[1],q[2]-.05]];loft(p,[f(S[i]),f(S[i+1])],m);}}
// open twin 37 mm mount with a shield
function sb37(p,M,x,y,z){const hi=!avLO,tu=grp(p,x,y,z);cyl(tu,1.0,1.05,.24,M.dk,0,.12,0,'y',avN(22,8));if(hi)cyl(tu,.5,.4,.5,M.sk,0,.48,0,'y',14);if(hi)for(const s of[-1,1])avC(tu,.12,.9,.95,M.sk,s*.44,.95,.05,.04);
 const S=[[-1.05,.35,.55],[-.6,.35,1.0],[.6,.35,1.0],[1.05,.35,.55]];sbShield(tu,M.sk,S);
 const pv=grp(tu,0,1.15,.2);for(const s of[-1,1]){avC(pv,.2,.26,1.5,M.mt,s*.2,0,-.1,.03);cyl(pv,.05,.036,2.5,M.mt,s*.2,.02,1.85,'z',avN(10,4));if(hi){cyl(pv,.075,.06,.8,M.mt,s*.2,.02,1.0,'z',10);avRev(pv,[[.04,2.95],[.085,3.2],[.06,3.2],[.02,3.0]],M.mt,s*.2,.02,0,10);avC(pv,.12,.34,.3,M.dk,s*.2,.28,-.15,.02);}}
 if(hi)for(const s of[-1,1]){avC(tu,.36,.06,.34,M.dk,s*.78,.62,-.45,.02);avC(tu,.36,.4,.06,M.dk,s*.78,.86,-.64,.02);avBar(tu,[s*.78,.2,-.3],[s*.78,.62,-.45],.05,M.dk);avBar(tu,[s*.62,1.2,.1],[s*.62,1.2,-.35],.03,M.dk);sbTorus(tu,M.dk,.13,.018,s*.66,1.05,-.1);avBar(tu,[s*1.0,.22,.4],[s*1.0,.22,-.9],.05,M.dk);}
 return{turret:tu,pivot:pv,m:mz(pv,0,.02,3.2)};}
// closed 25 mm turret, one gun over the other, and the PT-76 turret of the Shmel
function sb25(p,M,x,y,z){const hi=!avLO,tu=grp(p,x,y,z),e=(h,k)=>{const w=.92*k,f=1.05*k,b=-1.0*k,c=.34;return[[w-c,h,f],[w,h,f-c],[w,h,b+c],[w-c,h,b],[c-w,h,b],[-w,h,b+c],[-w,h,f-c],[c-w,h,f]];};if(hi)cyl(tu,.95,.95,.2,M.dk,0,.1,0,'y',20);else box(tu,1.3,.2,1.3,M.dk,0,.1,0);loft(tu,[e(.2,1),e(.95,1.02),e(1.45,.8)],M.sk);
 const pv=grp(tu,0,.78,.85);avC(pv,.3,.62,.5,M.sk,0,.05,.12,.05);for(const d of hi?[-.13,.2]:[.03]){cyl(pv,.04,.03,1.7,M.mt,0,d,1.1,'z',avN(10,4));if(hi){cyl(pv,.06,.055,.7,M.mt,0,d,.65,'z',10);cyl(pv,.05,.05,.12,M.mt,0,d,1.93,'z',8);}}
 if(hi){avC(tu,.6,.05,.6,M.sk,-.2,1.47,-.2,.02);avC(tu,.3,.2,.3,M.sk,.35,1.53,.1,.04);avC(tu,.22,.1,.04,M.gl,.35,1.55,.27,.01);for(const s of[-1,1]){avC(tu,.05,.5,.6,M.sk,s*.95,.72,-.25,.02);avBar(tu,[s*.98,.35,.4],[s*.98,1.0,.4],.02,M.dk);}}return{turret:tu,pivot:pv,m:mz(pv,0,.035,2.0)};}
function sb76(p,M,x,y,z){const hi=!avLO,tu=grp(p,x,y,z);if(hi)cyl(tu,1.28,1.32,.14,M.dk,0,.07,0,'y',26);const K=[[1.3,.14],[1.26,.3],[.84,.86],[.5,.9]],L=new THREE.Mesh(new THREE.LatheGeometry([...K,[.001,.9]].map(q=>new THREE.Vector2(q[0],q[1])),avN(26,9)),M.sk);tu.add(L);
 const pv=grp(tu,0,.5,.8);avC(pv,.62,.44,.5,M.sk,0,0,.16,.08);cyl(pv,.09,.065,3.0,M.st,0,0,1.85,'z',avN(14,5));cyl(pv,.095,.095,.44,M.st,0,0,3.42,'z',avN(12,5));
 if(hi){cyl(pv,.13,.1,.7,M.sk,0,0,.75,'z',14);cyl(pv,.12,.12,.4,M.st,0,0,2.35,'z',12);cyl(pv,.12,.12,.06,M.st,0,0,3.3,'z',12);cyl(pv,.12,.12,.06,M.st,0,0,3.52,'z',12);cyl(pv,.05,.05,.01,M.bk,0,0,3.645,'z',8);cyl(pv,.03,.03,.3,M.dk,.22,.02,.5,'z',6);cyl(tu,.46,.44,.06,M.sk,-.1,.93,-.25,'y',20);cyl(tu,.13,.13,.14,M.sk,.42,.88,.2,'y',8);avC(tu,.12,.08,.03,M.gl,.42,.93,.32,.01);for(const s of[-1,1]){avBar(tu,[s*1.12,.42,.35],[s*1.12,.42,-.35],.02,M.dk);avBar(tu,[s*1.12,.42,.35],[s*1.02,.42,.33],.02,M.dk);avBar(tu,[s*1.12,.42,-.35],[s*1.02,.42,-.33],.02,M.dk);}}
 return{turret:tu,pivot:pv,m:mz(pv,0,0,3.65)};}
// life ring, white raft canister lying along z or x, navigation radar bar, floodlight
const sbBuoy=(g,M,x,y,z,yaw)=>{if(!avLO)sbTorus(g,M.or,.3,.07,x,y,z,yaw);};
const sbRaft=(g,M,x,y,z,ax='z')=>{if(avLO)return;cyl(g,.27,.27,1.1,M.wh,x,y+.32,z,ax,10);for(const d of[-.3,.3])ax==='z'?cyl(g,.29,.29,.05,M.dk,x,y+.32,z+d,ax,8):cyl(g,.29,.29,.05,M.dk,x+d,y+.32,z,ax,8);avC(g,.45,.1,.45,M.dk,x,y+.05,z,.01);};
const sbNav=(g,M,x,y,z,w=1.3)=>{if(avLO){box(g,w,.14,.16,M.wh,x,y+.2,z);return;}cyl(g,.13,.16,.2,M.wh,x,y+.1,z,'y',12);avC(g,w,.12,.14,M.wh,x,y+.27,z,.03);};
const sbLight=(g,M,x,y,z,yaw=0)=>{if(avLO)return;const q=grp(g,x,y,z);q.rotation.y=yaw;avBar(q,[0,-.25,0],[0,0,0],.025,M.dk);cyl(q,.12,.15,.2,M.dk,0,.08,0,'z',12);cyl(q,.13,.13,.02,dm('glass',0xc9d2d4),0,.08,.11,'z',12);};
const sbWhip=(g,M,x,y,z,h,l=0)=>{if(!avLO)avBar(g,[x,y,z],[x+l*.3,y+h,z-l],.016,M.dk);};
// bridge windows; far away one dark band around the front
const sbWin=(g,M,B,y,h,side=2)=>{if(!avLO)return avWin(g,M,B,y,h,side);const e=.03,o=y=>{const w=B.hw(y)+e,b=B.zf(y)+e,a=b-B.cf-side,c=B.cf;return[[w-c,y,b],[w,y,b-c],[w,y,a],[-w,y,a],[-w,y,b-c],[c-w,y,b]];};loft(g,[o(y-h/2),o(y+h/2)],M.gl);};
// sensor ball standing on its neck; winch with a cable to the ramp
function sbBall(p,M,r,x,y,z,m){const b=new THREE.Mesh(new THREE.SphereGeometry(r,avN(16,6),avN(10,4)),m||M.dk);b.position.set(x,y+r*1.45,z);p.add(b);if(avLO)return;cyl(p,r*.75,r*.62,r*.75,m||M.dk,x,y+r*.36,z,'y',12);cyl(p,r*.42,r*.42,r*.2,M.gl,x,y+r*1.45,z+r*.88,'z',12);}
function sbWinch(g,M,x,y,z,x2,y2,z2){if(avLO)return;cyl(g,.17,.17,.34,M.dk,x,y+.2,z,'x',12);for(const s of[-1,1])avC(g,.06,.42,.42,M.sk,x+s*.2,y+.2,z,.02);avBar(g,[x,y+.36,z],[x2,y2,z2],.018,M.dk);}
// triangular bracket that holds up a bulwark: from (x0,y0) at the bottom to y1 against the wall at x1
const sbKnee=(g,m,x0,x1,y0,y1,z)=>{loft(g,[[[x0,y0,z-.04],[x1,y0,z-.04],[x1,y1,z-.04]],[[x0,y0,z+.04],[x1,y0,z+.04],[x1,y1,z+.04]]],m);};
const sbDone=(M,G,R,o)=>({g:M.root,turret:G.turret,pivot:G.pivot,...(R&&{w1:R.r,open:R.open}),mz:[G.m],maxE:1.1,dust:0,...o});

// ---------------- LCU 1700: pilot house on the right side, gate at the stern. `deck` is the part in front of the house; beside it the deck goes on to z -20.6 between x -1.6 and 3.6 ----------------
DETAIL.us.lcu=(t,lo)=>{const M=sbI(t,lo,{sk:0x828b91,deck:0x43484c,under:0x25282b}),g=M.root,hi=M.hi,sk=M.sk,yd=1.1,di=3.6,sl=.62;
 const H=sbCraft(g,M,[[-20.9,4.55,4.35,1.5,-.9,0],[-19,4.7,4.6,1.5,-1.3,0],[8,4.7,4.6,1.5,-1.3,0],[13,4.62,4.35,1.5,-1.2,sl*.35],[19.3,4.1,3.75,1.5,-.35,sl]],{yd,di});H.strake(-20.8,19.2,1.38,.2,.12);
 // high cheeks beside the ramp, bulwark on brackets
 for(const s of[-1,1]){avL(g,[[12.4,2.75],[13.4,3.25],[19.3,3.45]].map(([z,y])=>{const q=H.at(z),x=q[1],o=q[5];return[[s*x,1.5,z+o*.4],[s*(x-.05),y,z+o*(y-yd)],[s*di,y,z+o*(y-yd)],[s*di,1.5,z+o*.4]];}),sk);
  const z0=s>0?-20.8:.2;avL(g,[z0,13.0].map(z=>[[s*(di+.14),1.4,z],[s*(di+.14),2.7,z],[s*(di+.012),2.7,z],[s*(di+.012),1.4,z]]),sk);avC(g,.3,.08,12.4-z0,sk,s*(di+.1),2.72,(z0+12.4)/2,.02);
  if(hi){const n=Math.round((12.2-z0)/1.35);for(let i=0;i<=n;i++)sbKnee(g,sk,s*(di+.85),s*(di+.1),1.5,2.6,z0+.3+(12.0-z0-.3)*i/n);avBar(g,[s*4.1,3.62,14.2],[s*3.95,3.72,19.6],.09,M.dk,1);for(const z of[13.9,16.4])for(const d of[-.24,.24])cyl(g,.11,.11,.4,M.dk,s*4.05,3.5,z+d+1.2,'y',8);avC(g,.6,.45,.7,M.dk,s*3.95,3.6,20.1,.06);
   for(const z of[-14,-6,2,8])avC(g,.1,.32,.6,s>0||z>0?(z%4?M.or:M.yl):sk,s*(di-.06),2.15,z,.02);}}
 const R=sbRamp(g,M,19.3,yd,4.05,3.0,sl,{n:8});
 for(const s of[-1,1]){const K=z=>{const q=H.at(z),o=q[5],T=3.25+(z-13.4)/5.9*.2;return f=>{const y=1.5+(T-1.5)*f;return[s*(q[1]-.05*f),y,z+o*.4+(o*(T-yd)-o*.4)*f];};};avL(g,[14.1,16.2].map(z=>{const k=K(z),e=avLO?.05:.025,a=k(.2),b=k(.85);return[[a[0]+s*e,a[1],a[2]],[b[0]+s*e,b[1],b[2]],[b[0]-s*.03,b[1],b[2]],[a[0]-s*.03,a[1],a[2]]];}),M.tm);}
 // stern gate
 const G0=grp(g,0,yd,-20.85);avC(G0,di*2-.1,1.75,.16,M.ln2,0,.85,0,.03);if(hi)for(let i=0;i<13;i++)avC(G0,.1,1.6,.1,M.dk,-3.3+i*.55,.85,.12,.02);for(const s of[-1,1])avC(g,.7,1.9,1.1,sk,s*4.1,2.1,-20.2,.06);
 // house: engine and crew rooms along the side, pilot house with an open bridge on top
 const q=grp(g,-3.05,0,0),A=avBlk(q,sk,1.4,-19.2,0,1.05,3.55,{i:.02,rr:.02,rf:.02}),B=avBlk(q,sk,1.35,-3.9,-.1,3.55,5.5,{cf:.02,i:.03,rf:.05});sbWin(q,M,B,4.75,.55,2.2);
 for(const s of[-1,1])avC(q,.08,.95,3.7,sk,s*1.28,5.95,-2.0,.02);for(const z of[-.2,-3.82])avC(q,2.6,.95,.08,sk,0,5.95,z,.02);avC(q,2.4,.04,3.5,M.deck,0,5.53,-2,.01);avC(q,1.6,.04,1.6,M.tm,0,3.58,-6.4,.01);avC(q,1.9,.5,.04,M.tm,0,5.95,-.13,.01);
 avWall(q,M,A,[['d',-1.6,2.1],['d',-9,2.1],['d',-16.4,2.1],['v',-5,2.6,1.6,.9],['v',-12.4,2.6,1.8,.9],['p',-3.2,2.7],['p',-7.2,2.7],['p',-14.4,2.7],['l',-10.4]]);
 const top=3.55;avC(q,1.8,.9,2.6,sk,0,top+.45,-10.4,.08);avC(q,1.6,.6,1.4,M.ln2,0,top+.3,-13.6,.06);for(const s of[-1,1])cyl(q,.2,.2,1.3,M.bk,s*.5,top+.65,-15.6,'y',avN(14,5));
 if(hi){avC(q,1.0,.7,.9,M.wh,.1,top+.35,-17.6,.06);sbRail(q,M,[[-1.3,top,-4.1],[-1.3,top,-6.6],[-1.3,top,-9.1],[-1.3,top,-11.6],[-1.3,top,-14.1],[-1.3,top,-16.6],[-1.3,top,-19],[0,top,-19],[1.3,top,-19],[1.3,top,-16.6],[1.3,top,-14.1],[1.3,top,-11.6],[1.3,top,-9.1],[1.3,top,-6.6],[1.3,top,-4.1]],.95);for(const z of[-5.2,-7.8])sbRaft(q,M,-.85,top,z);
  avC(q,.9,.6,.5,M.dk,.2,5.9,-1.0,.05);avC(q,.45,.5,.45,M.dk,-.5,5.85,-2.6,.04);for(let i=0;i<6;i++)box(q,.5,.04,.06,M.dk,.7,3.75+i*.3,-3.98);sbBuoy(q,M,-.7,3.95,.03,0);sbBuoy(q,M,1.44,2.6,-6.2,Math.PI/2);sbLight(q,M,1.0,6.6,-.3);sbLight(q,M,-1.0,6.6,-.3);avC(q,.5,.5,.1,M.or,.5,2.5,.03,.03);}
 avBar(q,[0,3.5,-4.9],[0,9.3,-4.9],.1,sk,1);if(hi){for(const s of[-1,1])avBar(q,[s*.8,3.55,-5.6],[0,7,-4.9],.05,sk);avBar(q,[-1.2,8.0,-4.9],[1.2,8.0,-4.9],.04,sk);for(const s of[-1,1])avBar(q,[s*1.2,8,-4.9],[s*1.2,8.6,-4.9],.025,M.dk);avLamp(q,0,9.4,-4.9,0xd8dcd8,.09);}avC(q,.7,.06,.8,sk,0,7.2,-4.5,.02);sbNav(q,M,0,7.23,-4.4,1.6);sbWhip(q,M,1.1,5.5,-3.7,4.5,.3);sbWhip(q,M,-1.1,5.5,-3.7,4.5,.3);
 if(hi){for(let i=0;i<9;i++)for(const x of[-2.6,-.9,.8,2.5])if(x>-1.2||i>5)cyl(g,.1,.1,.02,M.bk,x,yd+.01,-18+i*4,'y',8);sbLight(g,M,4.2,3.3,-20.2,Math.PI);avBar(g,[3.95,1.5,-18.6],[3.95,5.4,-18.8],.05,M.dk);H.boll([-18.4,11]);}
 const G=sbMG(q,M,0,5.55,-1.75,{h:1.3,len:1.75,sh:.55});return sbDone(M,G,R,{deck:[.3,19.2,yd,7.2]});};

// ---------------- Type 726 air cushion craft ----------------
DETAIL.cn.lcu=(t,lo)=>{const M=sbI(t,lo,{sk:0x8a959b,deck:0x484f54}),g=M.root,hi=M.hi,sk=M.sk,yd=1.75,di=3.6,rb=M.rb;
 const out=(w,z0,z1,c,y)=>{const n=avN(6,2),L=[];for(const[sx,sz]of[[1,1],[1,-1],[-1,-1],[-1,1]])for(let i=0;i<=n;i++){let a=i/n*Math.PI/2;if(sx*sz<0)a=Math.PI/2-a;L.push([sx*(w-c+Math.sin(a)*c),y,(sz>0?z1-c:z0+c)+sz*Math.cos(a)*c]);}return L;};
 // skirt: fat upper bag with fingers below it
 loft(g,lo?[out(7.2,-14.4,14.6,3,-.5),out(8.35,-15.45,15.8,3.5,.95),out(7.7,-14.8,14.9,3.2,1.55)]:[out(7.0,-14.2,14.4,3,-.55),out(7.7,-14.9,15.1,3.2,.0),out(8.2,-15.3,15.6,3.4,.55),out(8.35,-15.45,15.8,3.5,.95),out(8.15,-15.2,15.5,3.4,1.35),out(7.7,-14.8,14.9,3.2,1.55)],rb);
 if(hi){const a=out(7.72,-14.92,15.12,3.2,.0),b=out(7.02,-14.2,14.42,3,-.5),c=out(8.24,-15.34,15.66,3.4,.6),sg=(p,k,n)=>{const q=[];for(let i=0;i<p.length;i++){const A=p[i],B=p[(i+1)%p.length],l=Math.hypot(A[0]-B[0],A[2]-B[2]),m=Math.max(1,Math.round(l/k));for(let j=0;j<m;j++)q.push([A[0]+(B[0]-A[0])*j/m,A[1],A[2]+(B[2]-A[2])*j/m]);}return q;};
  // the three outlines have the same corners: walk them together
  const N=a.length;for(let i=0;i<N;i++){const j=(i+1)%N,l=Math.hypot(a[i][0]-a[j][0],a[i][2]-a[j][2]),m=Math.max(1,Math.round(l/1.5));for(let k=0;k<m;k++){const f=k/m,P=[a,b,c].map(L=>avLerp(L[i],L[j],f));avBar(g,P[2],P[0],.05,M.bk);if(k%2===0)avBar(g,P[0],P[1],.045,M.bk);}}}
 loft(g,[out(7.75,-14.7,14.7,3.2,1.45),out(7.75,-14.7,14.7,3.2,yd)],sk);box(g,di*2,.05,27.1,M.deck,0,yd+.02,.9);if(hi){for(const x of[-1.8,1.8])avC(g,.12,.05,26.8,M.ln2,x,yd+.04,.9,.01);for(let i=0;i<5;i++)for(const x of[-2.9,0,2.9])cyl(g,.09,.09,.02,M.bk,x,yd+.05,-10+i*5,'y',6);}
 // side houses, cabins in front: the right one is the taller control cabin
 for(const s of[-1,1]){const q=grp(g,s*5.55,0,0),A=avBlk(q,sk,1.8,-10.2,8.0,yd,4.15,{cf:.3,cr:.3,i:.16,rf:.2,rr:.3}),h=s<0?5.75:5.2,B=avBlk(q,sk,1.75,4.4,10.4,yd,h,{cf:.75,cr:.15,i:.22,rf:.55,rr:.1});sbWin(q,M,B,h-.72,.68,2.6);
  avWall(q,M,A,[['v',-8.4,3.2,2.2,1.3],['v',-5.4,3.2,2.2,1.3],['d',-3,2.6],['v',-.9,3.3,1.8,1.1],['p',1.4,3.1]]);avWall(q,M,B,[['d',5.6,2.6],['l',4.9]]);
  avFace(q,M.tm,2.6,.75,.05,s*(B.hw(3.5)+.03),3.5,7.6,s*Math.PI/2,B.ps);avC(q,2.0,.05,1.5,M.tm,0,4.18,.6,.01);
  if(hi){sbBuoy(q,M,.4,3.0,10.32,0);sbLight(q,M,.9,h+.3,9.2);sbLight(q,M,-.9,h+.3,9.2);avC(q,1.2,.35,1.2,sk,0,h+.15,5.6,.05);sbRail(q,M,[[s*1.55,4.15,4.2],[s*1.55,4.15,1.6],[s*1.55,4.15,-1],[s*1.55,4.15,-3.6],[s*1.55,4.15,-6.2],[s*1.55,4.15,-8.8]],.8);}
  // bow thruster: turned duct behind the cabin; fan intakes and turbine exhausts
  if(hi)cyl(q,.95,.8,1.0,sk,0,4.6,2.6,'y',20);else box(q,1.3,1.0,1.3,sk,0,4.6,2.6);const th=grp(q,0,5.35,2.6);avRev(th,lo?[[0,-.72],[.78,.1],[.78,1.25],[0,.6]]:[[.0,-.75],[.45,-.7],[.72,-.35],[.8,.2],[.78,1.25],[.68,1.25],[.66,.5],[.0,.45]],sk,0,0,0,16);if(hi)for(const a of[-.34,0,.34])box(th,1.3,.04,.12,M.dk,0,a,1.1);
  if(hi)avC(q,2.5,.5,2.6,M.ln2,0,4.35,-2.4,.06);if(hi)for(let i=0;i<7;i++)avC(q,2.3,.06,.16,M.dk,0,4.62,-3.4+i*.33,.01);
  avC(q,2.2,.7,3.0,sk,0,4.45,-7.4,.1);cyl(q,.48,.52,1.0,M.bn,s*.75,4.9,-8.6,'z',avN(16,6));if(hi)cyl(q,.4,.4,.04,M.bk,s*.75,4.9,-9.12,'z',14);
  // ducted propeller with rudders
  const P=grp(q,-s*.35,4.2,-12.2);avRev(P,lo?[[2.1,-.6],[2.38,.2],[2.1,.55],[2.1,-.6]]:[[2.12,-.6],[2.2,-.65],[2.36,-.2],[2.4,.35],[2.28,.62],[2.12,.5],[2.06,.1],[2.12,-.6]],sk,0,0,0,28);avC(q,1.1,2.0,1.5,sk,-s*.35,2.6,-12.2,.1);
  if(hi){for(let k=0;k<4;k++){const a=k*Math.PI/2+.785;avBar(P,[Math.cos(a)*.2,Math.sin(a)*.2,-.42],[Math.cos(a)*2.12,Math.sin(a)*2.12,-.42],.05,M.dk);}for(let k=0;k<16;k++){const a=k*Math.PI/8;avBar(P,[Math.cos(a)*2.3,Math.sin(a)*2.3,.5],[Math.cos(a)*.35,Math.sin(a)*.35,.9],.014,M.dk);}for(const r of[1.45])for(let k=0;k<16;k++){const a=k*Math.PI/8,b=a+Math.PI/8,zz=.9-.4*(r-.35)/1.95;avBar(P,[Math.cos(a)*r,Math.sin(a)*r,zz],[Math.cos(b)*r,Math.sin(b)*r,zz],.014,M.dk);}}
  if(hi)cyl(P,.24,.24,1.9,sk,0,0,.55,'z',12);avC(P,.3,.3,3.2,sk,0,0,2.4,.05);for(const x of[-.85,.85])if(hi)avS(P,[x,-1.98,-.75,-1.9,.12],[x,1.98,-.75,-1.9,.12],sk);else box(P,.1,3.9,1.1,sk,x,0,-1.3);if(hi)for(const y of[-1.95,1.95])avBar(P,[-1.3,y,-.72],[1.3,y,-.72],.05,sk);
  const p=grp(P,0,0,0);if(lo)for(let k=0;k<3;k++)box(p,.34,3.9,.06,M.bk,0,0,0).rotation.z=k*Math.PI/3;else for(let k=0;k<6;k++){const e=grp(p,0,0,0);e.rotation.z=k*Math.PI/3;avS(e,[0,.2,.16,-.16,.1],[0,1.98,.2,-.12,.04],M.bk).rotation.y=.5;}if(hi)avRev(p,[[.3,-.25],[.3,.1],[.18,.35],[0,.42]],M.dk,0,0,0,12);M['p'+(s>0?1:2)]=p;}
 // mast on the control cabin
 {const q=grp(g,-5.55,5.9,5.8);avBar(q,[0,0,0],[0,2.9,-.3],.09,sk,1);if(hi){avBar(q,[-.9,1.9,-.2],[.9,1.9,-.2],.035,sk);for(const s of[-1,1])avBar(q,[s*.9,1.9,-.2],[s*.9,2.5,-.2],.02,M.dk);avDomeS(q,M.wh,.28,.55,.55,.3,.3);}avC(q,.5,.05,.7,sk,0,1.25,.2,.01);sbNav(q,M,0,1.28,.3,1.4);sbWhip(q,M,-1.2,0,-.6,4,.4);sbWhip(g,M,6.6,5.2,5.2,4,.4);}
 const R=sbRamp(g,M,14.45,yd+.045,3.45,2.9,.32,{n:7,down:.24});avC(g,di*2-.2,1.0,.14,sk,0,yd+.5,-13.4,.03);for(const s of[-1,1]){avL(g,[[10.0,3.3],[14.4,3.3]].map(([z,y])=>[[s*3.85,yd,z],[s*3.85,y,z+(z>12?.48:0)],[s*3.62,y,z+(z>12?.48:0)],[s*3.62,yd,z]]),sk);if(hi)avBar(g,[s*3.73,3.36,11.2],[s*3.4,4.1,15.05],.05,M.dk,1);}
 if(hi)for(const s of[-1,1]){sbRail(g,M,[[s*7.4,yd,10.6],[s*7.2,yd,12.0],[s*6.4,yd,13.4],[s*4.6,yd,14.3]],.85);for(const z of[-13.4,11.6])for(const d of[-.2,.2])cyl(g,.1,.1,.3,M.dk,s*7.0,yd+.15,z*.95+d,'y',8);}
 const G=sbMG(g,M,5.55,5.2,8.3,{h:.95,len:1.75,sh:.55});return sbDone(M,G,R,{p1:M.p1,p2:M.p2,deck:[-12.6,14.3,yd+.045,7.2]});};

// ---------------- Dyugon ----------------
DETAIL.ru.lcu=(t,lo)=>{const M=sbI(t,lo,{sk:0x8b959b,deck:0x4b5256,under:0x6e2d26}),g=M.root,hi=M.hi,sk=M.sk,yd=1.05,di=2.95,sl=.85;
 const H=sbCraft(g,M,[[-22.4,4.1,3.9,2.0,-.6,0],[-17.01,4.3,4.1,2.0,-1.1,0],[-17,4.3,4.1,3.1,-1.1,0],[4,4.3,4.1,3.1,-1.2,0],[12,4.25,3.8,3.15,-1.1,sl*.25],[19.6,3.75,3.1,3.35,-.2,sl]],{yd,di});H.strake(-22.3,19,1.35,.12,.08);
 H.fill(-22.35,-17,2.0,dm('skin',0x6b3630));H.fill(-17,-2.8,3.1);H.ribs(-1.6,17.4,14,.14);const R=sbRamp(g,M,19.6,yd,3.72,3.35,sl,{n:7});H.band(.6,3.2,1.7,2.95,M.tm,.02,.5);
 // black stern quarters
 H.band(-22.2,-11.6,.42,1.9,M.bk,.012,-1.2);
 const A=avBlk(g,sk,4.15,-16.4,-2.4,3.1,5.75,{cf:1.1,cr:.25,i:.42,rf:1.5,rr:.3});sbWin(g,M,A,4.95,.6,2.6);const y1=5.75;avC(g,7.2,.05,10.8,M.deck,0,y1+.01,-9.8,.01);
 avWall(g,M,A,[['d',-14.4,3.95],['v',-12.2,4.4,2.2,1.0],['p',-9.8,4.5],['p',-8.4,4.5],['p',-7.0,4.5],['l',-10.8]]);if(hi)for(const z of[-14.4])for(const s of[-1,1])avFace(g,M.ln,.8,1.5,.05,s*2,4.0,-16.4,Math.PI,0);
 // leaning mast, radar, dome
 {const q=grp(g,0,y1,-8.4);avL(q,[avQ(-1.3,1.0,.5,0,2.2,-2.0),avQ(1.2,1.0,.5,0,2.2,-.9)],sk);avBar(q,[0,2.0,-1.4],[0,4.9,-2.2],.13,sk,1);if(hi){for(const[y,w,z]of[[3.2,1.3,-1.7],[4.1,.8,-1.95]]){avBar(q,[-w,y,z],[w,y,z],.05,sk);for(const s of[-1,1])avBar(q,[s*w,y,z],[s*w,y+.5,z],.025,M.dk);}avDomeS(q,M.wh,.3,0,4.9,-2.2);avDomeS(q,M.wh,.34,-1.5,.75,-1.3,.5);avDomeS(q,M.wh,.34,1.5,.75,-1.3,.5);}avC(q,.7,.06,1.0,sk,0,2.6,-.7,.02);sbNav(q,M,0,2.63,-.4,1.8);}
 avC(g,2.4,.55,2.2,sk,0,y1+.27,-13.2,.08);avC(g,1.9,.05,1.7,M.tm,0,y1+.57,-13.2,.01);if(hi){for(const s of[-1,1]){avC(g,.9,.45,.9,M.ln2,s*2.4,y1+.22,-12.2,.05);sbRail(g,M,[[s*3.6,y1,-15.8],[s*3.6,y1,-13.4],[s*3.6,y1,-11],[s*3.6,y1,-8.6],[s*3.55,y1,-6.2]],.9);}sbRail(g,M,[[-3.6,y1,-15.8],[-1.2,y1,-15.8],[1.2,y1,-15.8],[3.6,y1,-15.8]],.9);}
 // rafts along the sides and at the stern, rails
 if(hi)for(const s of[-1,1]){for(let i=0;i<5;i++)sbRaft(g,M,s*3.62,3.12,-1.0+i*1.55);for(let i=0;i<3;i++)sbRaft(g,M,s*3.6,2.02,-21.6+i*1.4);sbRail(g,M,[[s*4.05,3.1,7.2],[s*4.05,3.1,9.2],[s*4.0,3.12,11.2],[s*3.95,3.2,13.6],[s*3.9,3.25,16]],.9);sbRail(g,M,[[s*4.0,2,-17.4],[s*4,2,-19.6],[s*3.95,2,-22.2]],.9);sbWinch(g,M,s*3.45,3.28,17.4,s*3.4,3.65,21.7);
   for(let i=0;i<6;i++){avC(g,.1,.4,.6,i%2?M.or:M.ln2,s*(di-.16),2.4,-.4+i*2.6,.02);}for(const z of[-13,-9,-5])avFace(g,M.gl,.3,.3,.05,s*(H.x(z,2.35)+.02),2.35,z,s*Math.PI/2,0,10);sbBuoy(g,M,s*(A.hw(4.4)+.08),4.4,-5.6,Math.PI/2);sbLight(g,M,s*1.8,y1+.3,-4.4);sbWhip(g,M,s*3.2,y1,-15.4,5.5,.8);}
 if(hi){sbRail(g,M,[[-3.9,2,-22.2],[-1.3,2,-22.2],[1.3,2,-22.2],[3.9,2,-22.2]],.9);avC(g,1.4,.3,1.4,M.dk,0,2.15,-19.4,.04);H.boll([18]);for(let i=0;i<6;i++)for(const x of[-2.2,0,2.2])cyl(g,.09,.09,.02,M.bk,x,yd+.01,-1.4+i*3.6,'y',8);}
 {const q=sbMG(g,M,-2.5,y1,-5.6,{h:1.05,len:2.1,sh:.6,seat:1,two:1});q.turret.name='second';}const G=sbMG(g,M,2.5,y1,-5.6,{h:1.05,len:2.1,sh:.6,seat:1});return sbDone(M,G,R,{deck:[-2.7,19.5,yd,5.6]});};

// ---------------- LCM-8 ----------------
DETAIL.us.lcu_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x5e6552,deck:0x3e4138,under:0x2a2c28}),g=M.root,hi=M.hi,sk=M.sk,yd=.75,di=2.2,sl=.78;
 const H=sbCraft(g,M,[[-11,3.1,2.95,2.0,-.9,0],[-4.6,3.2,3.05,2.0,-1.2,0],[5,3.2,3.05,2.05,-1.1,0],[7,3.15,2.95,2.4,-.95,sl*.5],[9.3,3.0,2.75,2.75,-.3,sl]],{yd,di});H.fill(-10.95,-4.4,2.0);H.ribs(-3.4,8.2,11,.1);H.strake(-10.9,8.8,1.72,.14,.1);H.strake(-10.9,8.6,.95,.1,.07);const R=sbRamp(g,M,9.3,yd,2.95,2.75,sl,{n:6});H.band(4.6,6.4,1.05,1.62,M.tm,.02,.25);
 const y=2.0,A=avBlk(g,sk,1.05,-8.9,-6.3,y,4.35,{cf:.12,i:.03,rf:.05});sbWin(g,M,A,3.75,.6,1.9);avC(g,2.5,.08,3.0,sk,0,4.4,-7.6,.03);avC(g,1.7,.05,1.2,M.tm,0,4.45,-8.35,.01);avFace(g,M.ln,.7,1.5,.05,0,3.0,-8.9,Math.PI,0);
 // engine room casing with hatches, exhausts
 avC(g,3.4,.45,1.5,sk,0,y+.22,-5.35,.06);if(hi){for(const s of[-1,1]){avC(g,.9,.07,.9,M.ln2,s*.95,y+.48,-5.35,.02);avC(g,.8,.07,.9,M.ln2,s*2.0,y+.06,-7.4,.02);cyl(g,.28,.28,.45,M.dk,s*2.1,y+.25,-9.6,'y',12);cyl(g,.36,.3,.12,M.dk,s*2.1,y+.53,-9.6,'y',12);avC(g,.6,.5,.8,M.ol,s*1.9,y+.27,-8.6,.05);
    sbRail(g,M,[[s*3.0,y,-4.7],[s*3.0,y,-6.7],[s*3.0,y,-8.8],[s*2.95,y,-10.8]],.95);cyl(g,.13,.13,.05,M.bk,s*(H.x(-9,1.3)+.01),1.3,-9,'x',10);avFace(g,M.dk,.34,.22,.05,s*(H.x(0,1.35)+.02),1.35,0,s*Math.PI/2);sbWinch(g,M,s*2.6,2.5,8.2,s*2.6,2.85,10.8);}
  sbRail(g,M,[[-2.95,y,-10.8],[-1,y,-10.8],[1,y,-10.8],[2.95,y,-10.8]],.95);sbBuoy(g,M,1.12,3.0,-8.3,Math.PI/2);sbBuoy(g,M,-1.12,3.0,-8.3,Math.PI/2);H.boll([-4.2,4.4]);H.tyres([-8,-2,3],1.35);sbLight(g,M,-.95,4.7,-6.4);sbLight(g,M,.95,4.7,-6.4);for(let i=0;i<4;i++)for(const x of[-1.5,0,1.5])cyl(g,.08,.08,.02,M.bk,x,yd+.01,-2.6+i*3.4,'y',8);}
 avBar(g,[0,4.4,-9.2],[0,7.2,-9.2],.08,sk,1);if(hi){avBar(g,[-.7,6.3,-9.2],[.7,6.3,-9.2],.03,sk);avBar(g,[0,2,-9.2],[0,4.4,-9.2],.08,sk,1);avLamp(g,0,7.26,-9.2,0xd8dcd8,.08);}sbNav(g,M,0,5.5,-9.0,1.1);if(hi)avC(g,.5,.06,.5,sk,0,5.48,-9.05,.01);sbWhip(g,M,1.0,4.4,-8.9,3.6,.4);sbWhip(g,M,-1.0,4.4,-8.9,3.6,.4);
 const G=sbMG(g,M,0,4.44,-7.0,{h:.85,len:1.65,sh:.5});return sbDone(M,G,R,{deck:[-4.3,9.2,yd,4.2]});};

// ---------------- Type 067 ----------------
DETAIL.cn.lcu_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x64767f,deck:0x4a5355,under:0x5e2d28}),g=M.root,hi=M.hi,sk=M.sk,yd=.8,di=2.05,sl=.8;
 const H=sbCraft(g,M,[[-14.2,2.45,2.2,1.7,-.4,0],[-11.5,2.8,2.6,1.65,-.95,0],[4,2.8,2.65,1.7,-1.1,0],[8.6,2.78,2.5,2.0,-.95,sl*.4],[11.6,2.6,2.3,2.45,-.2,sl]],{yd,di});H.fill(-14.15,-3.6,1.65);H.strake(-14.1,11,1.42,.14,.09);const R=sbRamp(g,M,11.6,yd,2.56,3.3,sl,{n:6,grid:1.0});H.band(1.6,3.8,.75,1.3,M.tm,.02,.25);
 // ribbed inner coaming along the hold
 for(const s of[-1,1]){avC(g,.1,.76,11.6,sk,s*(di+.062),1.91,2.2,.02);if(hi){for(let i=0;i<13;i++)sbKnee(g,sk,s*(di+.45),s*(di+.08),1.68,2.25,-3.2+i*.92);avBar(g,[s*(di+.1),2.32,-3.5],[s*(di+.1),2.32,8],.04,M.dk);}}
 const y=1.65,A=avBlk(g,sk,2.25,-11.2,-4.3,y,3.75,{cf:.15,i:.03,rf:.03,rr:.03}),B=avBlk(g,sk,1.75,-9.9,-6.3,3.75,5.7,{cf:.5,cr:.05,i:.12,rf:.22});sbWin(g,M,B,5.05,.55,1.9);avC(g,5.2,.08,8.6,sk,0,3.79,-7.9,.02);avWall(g,M,A,[['d',-5.4,2.55],['d',-7.6,2.55],['p',-6.5,2.95],['p',-9.2,2.95],['p',-10.2,2.95],['d',-10.7,2.55]]);avWall(g,M,B,[['d',-9.2,4.55],['p',-8.4,4.9]]);avC(g,2.6,.05,2.2,M.tm,0,5.72,-8.2,.01);
 // canvas awning over the after deck, lattice mast with platform, funnel boxes
 avC(g,4.6,.06,2.6,M.ol,0,3.75,-12.7,.02);if(hi){for(const s of[-1,1]){avBar(g,[s*2.2,1.65,-13.9],[s*2.2,3.75,-13.9],.035,M.dk);sbRail(g,M,[[s*2.65,y,-4.2],[s*2.68,y,-6.4],[s*2.68,y,-8.6],[s*2.68,y,-10.8],[s*2.6,y,-12.4],[s*2.4,y,-14.0]],.9);sbRail(g,M,[[s*2.5,3.83,-4],[s*2.5,3.83,-6],[s*2.5,3.83,-8],[s*2.5,3.83,-10],[s*2.5,3.83,-12]],.85);
    sbBuoy(g,M,s*(A.hw(2.7)+.08),2.75,-8.4,Math.PI/2);sbBuoy(g,M,s*(B.hw(4.6)+.08),4.6,-7.4,Math.PI/2);sbRaft(g,M,s*1.6,3.83,-11.2);sbWinch(g,M,s*2.35,2.1,9.6,s*2.35,2.62,13.0);sbRail(g,M,[[s*1.4,5.7,-6.7],[s*1.45,5.7,-8.2],[s*1.45,5.7,-9.7]],.75);}sbRail(g,M,[[-1.4,5.7,-6.7],[0,5.7,-6.7],[1.4,5.7,-6.7]],.75);
  sbRail(g,M,[[-2.4,y,-14],[0,y,-14],[2.4,y,-14]],.9);H.tyres([-11,-5,.2,6.4],1.05);H.boll([-13,8]);for(let i=0;i<4;i++)for(const x of[-1.4,1.4])cyl(g,.08,.08,.02,M.bk,x,yd+.01,-2.6+i*3.8,'y',8);avC(g,.9,.8,.8,M.or,1.0,4.2,-10.6,.04);}
 {const q=grp(g,0,5.7,-9.0);avLat(q,sk,0,0,0,3.0,.5,.25,4);avC(q,1.3,.06,1.3,sk,0,3.0,0,.01);if(hi)sbRail(q,M,[[.6,3,.6],[.6,3,-.6],[-.6,3,-.6],[-.6,3,.6],[.6,3,.6]],.5);sbNav(q,M,0,3.05,.2,1.4);avBar(q,[0,3,-.4],[0,5.2,-.4],.045,sk,1);if(hi){avBar(q,[-.9,4.2,-.4],[.9,4.2,-.4],.03,sk);avLamp(q,0,5.25,-.4,0xd8dcd8,.08);}sbLight(q,M,0,.6,2.0);sbWhip(q,M,1.2,0,0,4,.4);}
 const G=sbMG(g,M,0,3.83,-5.15,{h:1.0,len:2.0,n:2,sh:.6,seat:1});return sbDone(M,G,R,{deck:[-3.5,11.5,yd,4.1]});};

// ---------------- Ondatra ----------------
DETAIL.ru.lcu_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x7f898f,deck:0x4b5550,under:0x6a2c26}),g=M.root,hi=M.hi,sk=M.sk,yd=.8,di=2.05,sl=.62;
 const H=sbCraft(g,M,[[-12,2.5,2.1,1.75,-.2,0],[-10,2.9,2.6,1.65,-.95,0],[4,2.95,2.75,1.7,-1.1,0],[7.4,2.9,2.65,1.95,-1.0,sl*.45],[10.3,2.75,2.4,2.2,-.25,sl]],{yd,di});H.fill(-11.95,-3.6,1.65);H.strake(-11.9,9.6,1.45,.14,.1);const R=sbRamp(g,M,10.3,yd,2.7,3.0,sl,{n:6});H.band(1.2,3.4,.75,1.32,M.tm,.02,.25);
 // bulwark that rises towards the bow, ribs outside
 for(const s of[-1,1]){avL(g,[[-3.4,2.55,0],[4.8,2.7,0],[8.2,3.1,sl*.6],[10.3,3.75,sl]].map(([z,h,k])=>{const b=H.at(z)[3]-.16;return[[s*(di+.4),b,z+k*(b-yd)],[s*(di+.3),h,z+k*(h-yd)],[s*(di+.16),h,z+k*(h-yd)],[s*(di+.012),b,z+k*(b-yd)]];}),sk);if(hi)for(let i=0;i<13;i++){const z=-3.0+i*.95,b=H.at(z)[3];sbKnee(g,sk,s*(di+.75),s*(di+.32),b,b+.75,z);}}
 // engine casings beside the tall pilot house
 const y=1.65;for(const s of[-1,1])avL(g,[[-9.2,.7],[-8.6,1.1],[-5.4,1.1],[-4.4,.35]].map(([z,h])=>[[s*2.7,y,z],[s*2.55,y+h,z],[s*1.5,y+h,z],[s*1.5,y,z]]),sk);
 const A=avBlk(g,sk,1.5,-9.0,-4.9,y,5.35,{cf:.1,cr:.1,i:.06,rf:.08,rr:.06});sbWin(g,M,A,4.75,.62,1.9);avC(g,3.3,.1,4.4,sk,0,5.4,-6.95,.03);avC(g,1.7,.05,1.5,M.tm,0,5.46,-8.2,.01);avC(g,1.6,.85,1.7,sk,0,5.85,-8.0+.6,.1);avWall(g,M,A,[['d',-8.0,3.6],['v',-6.4,3.4,.9,.7]]);
 if(hi){for(const x of[-.75,.75]){avFace(g,M.ln,.7,.85,.05,x,3.4,-4.86,0,0);avFace(g,sk,.6,.75,.09,x,3.4,-4.86,0,0);}for(const s of[-1,1]){sbBuoy(g,M,s*1.62,3.6,-7.1,Math.PI/2);sbRail(g,M,[[s*2.75,y,-9.4],[s*2.6,y,-10.6],[s*2.4,y+.05,-11.8]],.95);sbLight(g,M,s*1.2,5.75,-5.2);sbWinch(g,M,s*2.45,1.95,8.6,s*2.55,3.3,11.7);cyl(g,.12,.12,.06,M.bk,s*(H.x(-8,1.0)+.02),1.0,-8,'x',10);}
  sbRail(g,M,[[-2.4,y+.05,-11.8],[0,y+.05,-11.8],[2.4,y+.05,-11.8]],.95);sbRail(g,M,[[-1.4,y,-4.1],[0,y,-4.1],[1.4,y,-4.1]],.95);avC(g,1.3,.5,.9,M.ln2,0,y+.27,-10.4,.05);H.boll([-10.6,6.2]);H.tyres([-6,-.2,5],1.0);for(let i=0;i<4;i++)for(const x of[-1.4,1.4])cyl(g,.08,.08,.02,M.bk,x,yd+.01,-2.6+i*3.6,'y',8);
  cyl(g,.35,.42,.5,sk,.0,6.5,-7.0,'y',14);}
 cyl(g,.42,.3,.35,M.ln2,0,6.8,-7.0,'y',avN(16,6));avBar(g,[0,6.2,-8.0],[0,9.6,-8.0],.07,sk,1);if(hi){avBar(g,[-1.1,8.6,-8],[1.1,8.6,-8],.035,sk);for(const x of[-1.1,1.1]){avBar(g,[x,8.6,-8],[x,8.0,-8],.02,M.dk);avC(g,.12,.5,.12,M.dk,x,8.95,-8,.02);}avLamp(g,0,9.66,-8,0xd8dcd8,.08);cyl(g,.26,.22,.2,M.dk,.75,6.55,-8.1,'z',14);cyl(g,.23,.23,.02,dm('glass',0xc9d2d4),.75,6.55,-7.99,'z',14);}sbWhip(g,M,-1.4,5.4,-5.2,5.5,.8);sbWhip(g,M,1.4,5.4,-8.9,4.2,.4);
 const G=sbMG(g,M,0,5.45,-5.7,{h:.85,len:1.7,sh:.5});return sbDone(M,G,R,{deck:[-3.5,10.2,yd,4.1]});};

// ---------------- Riverine Command Boat ----------------
DETAIL.us.rboat=(t,lo)=>{const M=sbI(t,lo,{sk:0x55603f,deck:0x4c5539,camo:1,under:0x1f211f,thin:.05}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-7.6,1.8,1.65,1.15,.1,-.55,0],[-4,1.9,1.75,1.17,.1,-.75,0],[1,1.9,1.72,1.25,.16,-.85,0],[4.6,1.75,1.4,1.38,.42,-.8,.3],[6.9,1.25,.85,1.5,.75,-.5,.9],[8.0,.78,.6,1.55,.9,-.1,1.5]]);
 // flat bow with the landing door in a rubber frame
 {const q=grp(g,0,0,7.98);const a=Math.atan2(1.5,1.65);for(const s of[-1,1])avBar(q,[s*.62,1.6,.05],[s*.46,.35,-1.08],.09,M.rb,1);avBar(q,[-.8,1.58,.05],[.8,1.58,.05],.1,M.rb,1);const d=grp(q,0,.98,-.47);d.rotation.x=a*.97;avC(d,.86,1.3,.08,M.dk,0,0,.03,.02);if(hi)for(const y of[-.4,0,.4])avC(d,.8,.06,.06,M.bk,0,y,.08,.01);}
 H.band(-7.4,5.2,.0,.16,M.rb,.05,0,false);H.band(-3.4,-1.0,.22,.72,M.tm,.02,.25);
 // deck house: low front part, wheel house, troop cabin
 const A=avBlk(g,sk,1.05,1.4,5.6,1.3,1.75,{cf:.3,i:.2,rf:.9,rr:0}),B=avBlk(g,sk,1.5,-2.2,2.2,1.15,2.75,{cf:.25,i:.18,rf:.75,rr:.05}),C=avBlk(g,sk,1.42,-5.6,-2.1,1.15,2.4,{cr:.1,i:.14,rr:.2});sbWin(g,M,B,2.32,.52,1.3);
 if(hi){for(const s of[-1,1]){avC(g,.8,.3,.9,sk,s*.95,1.45,2.55,.05);avFace(g,M.gl,.75,.4,.05,s*(B.hw(2.32)+.02),2.32,-.65,s*Math.PI/2,B.ps);avFace(g,M.ln,.75,1.25,.05,s*(B.hw(1.95)+.01),1.95,-1.6,s*Math.PI/2,B.ps);avFace(g,sk,.68,1.18,.07,s*(B.hw(1.95)+.01),1.95,-1.6,s*Math.PI/2,B.ps);for(const z of[-3.1,-4.1])avFace(g,M.gl,.55,.24,.05,s*(C.hw(1.95)+.02),1.95,z,s*Math.PI/2,C.ps);
   // fenders on ropes, stowage, rails, water jets
   for(const z of[-5.2,.8]){cyl(g,.17,.17,.75,M.rb,s*2.03,.75,z,'y',12);avBar(g,[s*1.95,1.1,z],[s*1.85,1.3,z],.015,M.dk);}sbRail(g,M,[[s*1.7,1.17,-3.2],[s*1.7,1.17,-4.6],[s*1.7,1.16,-6],[s*1.62,1.15,-7.3]],.7);avC(g,.7,.4,.6,M.ol,s*1.0,2.6,-4.9,.05);cyl(g,.27,.27,.4,M.dk,s*.75,.05,-7.75,'z',14);cyl(g,.2,.2,.02,M.bk,s*.75,.05,-7.96,'z',12);avC(g,.5,.16,.4,M.dk,s*.75,.35,-7.8,.03);}
  avC(g,.75,.06,2.2,M.ln,0,1.79,3.0,.02);avBar(g,[0,1.83,1.9],[0,1.83,4.2],.03,M.dk);for(const s of[-1,1]){avBar(g,[s*.3,1.72,3.6],[s*.75,2.75,1.65],.035,sk,1);}avBar(g,[-.75,2.78,1.62],[.75,2.78,1.62],.035,sk,1);avC(g,1.6,.02,.05,M.dk,0,1.36,5.7,.005);for(const s of[-1,1])cyl(g,.06,.06,.2,M.dk,s*.65,1.62,7.1,'y',8);}
 avC(g,1.7,.05,1.1,M.tm,0,2.43,-3.4,.01);
 // radar arch with the sensor ball
 for(const s of[-1,1])avBar(g,[s*1.15,2.35,-2.5],[s*.95,3.35,-2.75],.08,sk);avC(g,2.2,.1,.5,sk,0,3.38,-2.75,.03);if(hi){sbBall(g,M,.17,.8,3.42,-2.7,sk);avC(g,.34,.2,.3,M.dk,-.8,3.53,-2.7,.03);avC(g,.4,.12,.12,M.dk,0,3.5,-2.6,.02);avLamp(g,0,3.95,-2.8,0xd8dcd8,.05);avBar(g,[0,3.4,-2.8],[0,3.92,-2.8],.02,M.dk);cyl(g,.22,.24,.18,M.wh,.35,2.84,.7,'y',14);avC(g,.5,.12,.14,M.dk,-.95,2.85,1.2,.03);}
 for(const[x,z,h]of[[1.2,-2.6,2.8],[-1.2,-2.6,2.8],[1.1,-5.4,3.2],[-1.1,-5.4,3.2]])sbWhip(g,M,x,2.4,z,h,.15);
 const G=sbRws(g,M,0,2.74,-.8,{ped:.2,len:1.85});
 // gun at the stern, pointing back
 const q=grp(g,0,1.15,-6.7);q.rotation.y=Math.PI;const G2=sbMG(q,M,0,0,0,{h:1.05,len:1.6,sh:.45,two:1});return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,G2.m],maxE:.9,dust:0,camo:[0x7a6d4a,0x23261c],camoScale:.9};};

// ---------------- modern Chinese patrol boat, about 20 m, in the manner of the Type 928 family ----------------
DETAIL.cn.rboat=(t,lo)=>{const M=sbI(t,lo,{sk:0x61757f,deck:0x4c585e,camo:1,dk2:1,under:0x2a2d30,thin:.06}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-9.6,2.25,2.05,1.35,.05,-.6,0],[-4,2.45,2.2,1.4,.08,-.9,0],[1.5,2.42,2.05,1.55,.22,-1.0,0],[5.6,1.95,1.3,1.8,.55,-.95,.5],[8.4,1.0,.5,2.05,.95,-.5,1.6],[10.0,.06,.02,2.2,1.3,.3,2.6]]);
 H.band(-9.4,9.0,.0,.14,M.rb,.05,0,false);H.band(-2.6,.2,.3,.95,M.tm,.02,.35);H.rail(-9.3,-6.4,.8,1.1);H.rail(3.6,9.5,.75,1.1);
 // raised foredeck with the weapon station, large wheel house, after cabin
 const A=avBlk(g,sk,1.35,2.4,6.4,1.6,2.15,{cf:.5,i:.18,rf:.7,rr:0}),B=avBlk(g,sk,1.95,-3.4,3.0,1.4,3.55,{cf:.7,cr:.1,i:.32,rf:1.35,rr:.05}),C=avBlk(g,sk,1.75,-6.8,-3.3,1.38,2.7,{cr:.2,i:.2,rr:.3});sbWin(g,M,B,2.95,.62,3.4);
 avWall(g,M,C,[['v',-4.4,2.1,.9,.5],['v',-5.6,2.1,.9,.5]]);if(hi)for(const s of[-1,1]){avFace(g,M.ln,.75,1.5,.05,s*(B.hw(2.3)+.0),2.3,-2.8,s*Math.PI/2,B.ps);avFace(g,sk,.68,1.42,.07,s*(B.hw(2.3)+.0),2.3,-2.8,s*Math.PI/2,B.ps);for(const z of[-6.4,-3.6,1.6])  {cyl(g,.18,.18,.8,M.rb,s*(H.w(z)+.17),.85,z,'y',12);avBar(g,[s*(H.w(z)+.1),1.2,z],[s*(H.w(z)-.1),1.5,z],.015,M.dk);}
  cyl(g,.3,.3,.4,M.dk,s*.95,.1,-9.75,'z',14);cyl(g,.22,.22,.02,M.bk,s*.95,.1,-9.96,'z',12);avC(g,.9,.35,.9,M.ln2,s*.9,1.55,-7.8,.05);sbRaft(g,M,s*1.0,2.7,-4.6);sbBuoy(g,M,s*(C.hw(2.0)+.08),2.05,-6.4,Math.PI/2);cyl(g,.07,.07,.22,M.dk,s*.5,2.2,8.4,'y',8);for(let i=0;i<4;i++){const q=cyl(g,.06,.06,.34,M.dk,s*(1.35+.0),3.68,-1.2-i*.18,'y',8);q.rotation.z=-s*.5;}avFace(g,M.gl,.9,.3,.05,s*(A.hw(1.9)+.02),1.9,4.0,s*Math.PI/2,A.ps);}
 avC(g,2.2,.05,1.3,M.tm,0,3.58,-2.4,.01);if(hi){avC(g,1.0,.06,.8,M.ln,0,2.17,3.3,.02);avBar(g,[0,2.2,9.7],[0,3.3,9.8],.02,M.dk);avC(g,.7,.4,.5,M.dk,0,2.05,7.6,.05);}
 // mast leaning back with radar, optical sight and domes
 {const q=grp(g,0,3.55,-1.6);avL(q,[avQ(-.6,.75,.3,0,1.6,-1.0),avQ(.7,.75,.3,0,1.6,-.2)],sk);avC(q,1.9,.08,.4,sk,0,1.62,-.6,.02);avBar(q,[0,1.6,-.7],[0,3.0,-.9],.055,sk,1);sbNav(q,M,0,1.66,-.5,1.3);if(hi){sbBall(q,M,.2,0,.9,.62,M.wh);avC(q,.36,.08,.75,sk,0,.87,.4,.02);for(const s of[-1,1]){avDomeS(q,M.wh,.2,s*.8,1.85,-.6,.1);avBar(q,[s*.55,2.4,-.8],[0,2.4,-.8],.025,sk);avBar(q,[s*.55,2.4,-.8],[s*.55,2.8,-.8],.015,M.dk);}avLamp(q,0,3.05,-.9,0xd8dcd8,.06);}}
 for(const s of[-1,1]){sbWhip(g,M,s*1.4,3.5,-3.1,3.4,.4);sbLight(g,M,s*1.1,3.75,1.2);}
 const G=sbRws(g,M,0,2.14,4.55,{ped:.25,len:1.95}),q=grp(g,0,1.4,-8.7);q.rotation.y=Math.PI;const G2=sbMG(q,M,0,0,0,{h:1.05,len:1.6,sh:.5,two:1});return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,G2.m],maxE:.9,dust:0,camo:[0x8796a0,0x3b4c58],camoScale:.7};};

// ---------------- Raptor ----------------
DETAIL.ru.rboat=(t,lo)=>{const M=sbI(t,lo,{sk:0x55614a,deck:0x4b5542,camo:1,under:0x4a1f1b,thin:.05}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-8.3,1.9,1.75,1.05,.05,-.5,0],[-4,2.02,1.85,1.15,.1,-.75,0],[1.5,2.02,1.8,1.4,.25,-.9,0],[5,1.8,1.4,1.62,.6,-.85,.5],[7.4,1.3,.85,1.75,.95,-.5,1.4],[8.5,.95,.6,1.8,1.15,-.05,2.0]]);
 {const q=grp(g,0,0,8.48);avBar(q,[-1.0,1.72,.02],[1.0,1.72,.02],.14,M.rb,1);const d=grp(q,0,1.0,-.92);d.rotation.x=Math.atan2(2,1.85);avC(d,1.15,1.7,.08,M.ln,0,.05,.06,.02);if(hi)for(const x of[-.4,0,.4])avC(d,.06,1.6,.05,M.dk,x,.05,.11,.01);}
 H.band(-8.1,6.8,.0,.1,M.dk,.04,0,false);H.band(-4.2,-1.6,.2,.7,M.tm,.02,.3);
 // side walls lean inwards without a side deck: wheel house in front, long troop cabin that slopes down to the stern
 const A=avBlk(g,sk,1.72,.9,5.1,1.4,2.72,{cf:.35,i:.32,rf:1.15,rr:0}),L=[[-6.4,1.1,1.32],[-4.9,1.12,1.95],[-3.9,1.15,2.05],[.95,1.32,2.2]].map(([z,y0,y1])=>[[1.4-(z<-6?.0:.0),y1,z],[-1.4,y1,z],[-1.92,y0,z],[1.92,y0,z]]);avL(g,L,sk);sbWin(g,M,A,2.32,.5,1.1);
 for(const s of[-1,1]){avFace(g,M.gl,.8,.42,.05,s*(A.hw(2.32)+.02),2.32,1.7,s*Math.PI/2,A.ps);const q=grp(g,s*1.72,1.66,-1.3);q.rotation.set(0,s*Math.PI/2,0);const w=grp(q,0,0,0);w.rotation.x=-.52;avC(w,3.0,.26,.06,M.bk,0,.02,.0,.02);if(hi)for(let i=0;i<4;i++)avC(w,.66,.18,.05,M.gl,-1.1+i*.73,.02,.03,.01);}
 avC(g,1.7,.05,1.3,M.tm,0,2.08,-3.5,.01).rotation.x=-.03;
 if(hi){for(const s of[-1,1]){// bow rails, rafts, rails on the roof, stern gear and water jets
   sbRail(g,M,[[s*1.0,1.76,7.4],[s*1.3,1.72,6.6],[s*1.45,1.67,5.9]],.62);avBar(g,[s*1.0,2.38,7.4],[s*.85,1.8,8.0],.018,M.dk);for(const z of[-2.3,-3.5]){cyl(g,.2,.2,.8,M.ol,s*1.62,1.98,z,'z',12);for(const d of[-.22,.22])cyl(g,.21,.21,.04,M.dk,s*1.62,1.98,z+d,'z',12);}
   sbRail(g,M,[[s*1.3,2.18,.6],[s*1.3,2.14,-.7],[s*1.3,2.1,-2]],.6);sbRail(g,M,[[s*1.75,1.08,-6.6],[s*1.78,1.06,-7.4],[s*1.75,1.05,-8.2]],.75);cyl(g,.26,.26,.4,M.dk,s*.8,.0,-8.45,'z',14);cyl(g,.19,.19,.02,M.bk,s*.8,.0,-8.66,'z',12);avC(g,.9,.3,.7,M.ln2,s*.85,1.2,-7.0,.05);sbWhip(g,M,s*1.7,1.1,-6.5,5,1.4);sbWhip(g,M,s*1.2,2.05,-4.4,2.2,.3);avBar(g,[s*.9,2.72,3.6],[s*.9,2.95,3.6],.02,M.dk);cyl(g,.06,.06,.2,M.dk,s*.7,1.85,7.0,'y',8);}
  for(const z of[-5.3,-4.2])avC(g,1.7,.08,.7,M.ln2,0,z<-5?1.87:2.06,z,.02).rotation.x=z<-5?-.4:0;sbRail(g,M,[[-1.75,1.05,-8.2],[0,1.05,-8.2],[1.75,1.05,-8.2]],.75);sbBuoy(g,M,1.0,1.5,-8.24,0);avC(g,1.0,.05,1.2,M.ln,0,1.72,5.9,.02);avBar(g,[-.9,2.95,3.6],[.9,2.95,3.6],.02,M.dk);sbBall(g,M,.13,-.75,2.7,3.3,M.wh);sbLight(g,M,.7,3.0,3.4);avC(g,.5,.14,.2,M.wh,0,2.85,3.2,.03);}
 // mast behind the weapon station
 avC(g,.9,1.0,.7,sk,0,2.6,-1.4,.08);avBar(g,[0,3.0,-1.5],[0,4.5,-1.6],.07,sk,1);cyl(g,.32,.32,.2,M.wh,0,4.58,-1.6,'y',avN(16,6));if(hi){avBar(g,[-.6,3.9,-1.55],[.6,3.9,-1.55],.025,sk);for(const s of[-1,1])avBar(g,[s*.6,3.9,-1.55],[s*.6,4.4,-1.55],.018,M.dk);avLamp(g,0,4.75,-1.6,0xd8dcd8,.05);}
 const G=sbRws(g,M,0,2.18,.35,{ped:.85,len:2.0}),q=grp(g,0,1.08,-7.45);q.rotation.y=Math.PI;const G2=sbMG(q,M,0,0,0,{h:1.0,len:1.3,sh:.4,two:1});return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,G2.m],maxE:.9,dust:0,camo:[0x4b3d2c,0x8f978f],camoScale:.62};};

// ---------------- PBR Mark II ----------------
DETAIL.us.rboat_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x47513a,deck:0x3c4532,under:0x23261f,thin:.04}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-4.7,1.55,1.4,.78,.0,-.35,0],[-2,1.72,1.5,.85,.04,-.5,0],[1.2,1.68,1.35,1.0,.18,-.55,0],[3.2,1.2,.8,1.18,.42,-.45,.5],[4.5,.5,.22,1.3,.7,-.1,1.1],[5.0,.05,.02,1.35,.9,.25,1.5]],{wl:.08});
 H.band(-4.6,4.7,.0,.1,M.rb,.045,0,false);H.band(-3.9,-2.3,.18,.52,M.tm,.02,.15);H.rail(1.6,4.7,.42,.8);
 // sunk cockpit: dark floor between low coamings, engine covers aft
 for(const s of[-1,1])avC(g,.08,.34,3.4,sk,s*1.22,1.12,-.6,.02);avC(g,2.4,.34,.08,sk,0,1.2,1.12,.02);avC(g,2.36,.03,3.3,M.dk,0,.93,-.6,.01);avC(g,2.1,.42,1.2,sk,0,1.05,-2.55,.06);if(hi)for(const s of[-1,1]){avC(g,.85,.05,1.0,M.ln2,s*.52,1.28,-2.55,.02);avC(g,.7,.05,.12,M.dk,s*.52,1.31,-2.2,.01);}
 avC(g,1.3,.03,.8,M.tm,0,1.325,-2.75,.005);
 // coxswain's flat: ceramic armour plates, windscreen, awning on posts, radar
 avC(g,1.7,.75,.6,sk,.1,1.35,.55,.06);if(hi){for(const x of[-.5,.1,.7])avFace(g,M.gl,.52,.34,.03,x,1.92,.8,0,.3);avBar(g,[-.8,1.74,.84],[1.0,1.74,.84],.025,M.dk);avBar(g,[-.8,2.1,.74],[1.0,2.1,.74],.025,M.dk);sbTorus(g,M.dk,.18,.02,.5,1.72,.18);avC(g,.4,.5,.35,M.dk,.5,1.2,-.35,.04);avC(g,.4,.45,.08,M.dk,.5,1.6,-.52,.02);}
 for(const s of[-1,1])avC(g,.05,.95,1.5,M.ol,s*1.28,1.5,-.45,.015);avC(g,2.4,.05,2.3,M.ol,0,2.42,-.25,.02);for(const s of[-1,1])for(const z of[.8,-1.3])avBar(g,[s*1.12,.95,z],[s*1.12,2.42,z],avLO?.05:.028,M.dk);
 avBar(g,[-.35,2.42,-.9],[-.35,3.1,-.9],avLO?.055:.045,M.dk,1);avDomeS(g,M.dk,.36,-.35,3.28,-.9);if(hi){cyl(g,.37,.37,.1,M.dk,-.35,3.2,-.9,'y',16);avBar(g,[.6,2.42,-.9],[.6,3.0,-.9],.02,M.dk);avLamp(g,.6,3.05,-.9,0xd8dcd8,.05);avC(g,.3,.2,.2,M.dk,.2,2.55,.4,.03);sbLight(g,M,-.6,2.62,.7);
  // side gun, boxes, jets, stern rail
  avBar(g,[1.25,1.9,-1.15],[1.25,2.1,-1.15],.03,M.dk);avC(g,.6,.08,.12,M.mt,1.45,2.12,-1.15,.02);avBar(g,[1.7,2.14,-1.15],[2.3,2.14,-1.15],.02,M.mt,1);avC(g,.3,.25,.5,M.ol,-1.0,1.08,-1.7,.03);for(const s of[-1,1]){cyl(g,.2,.2,.3,M.dk,s*.6,-.05,-4.82,'z',12);cyl(g,.14,.14,.02,M.bk,s*.6,-.05,-4.98,'z',10);sbRail(g,M,[[s*1.6,.85,-2.6],[s*1.55,.8,-3.6],[s*1.45,.78,-4.6]],.5);cyl(g,.05,.05,.16,M.dk,s*.35,1.33,4.0,'y',8);}avC(g,.4,.2,.3,M.dk,0,1.3,4.0,.03);}
 sbWhip(g,M,1.0,2.4,-1.3,3.2,.3);sbWhip(g,M,-1.0,2.4,-1.3,3.2,.3);
 // twin .50 in the round tub on the foredeck
 cyl(g,.82,.86,.45,sk,0,1.28,2.35,'y',avN(22,8));const tu=grp(g,0,1.5,2.35),T=M.sk;cyl(tu,.74,.74,.1,M.dk,0,.03,0,'y',avN(20,8));avC(tu,1.0,.34,.08,T,0,.2,.6,.02);const pv=grp(tu,0,.5,.1);for(const s of[-1,1]){avC(pv,.13,.18,.8,M.mt,s*.2,0,.05,.02);cyl(pv,.03,.024,1.1,M.mt,s*.2,.02,.98,'z',avN(8,4));if(hi){cyl(pv,.046,.046,.55,M.mt,s*.2,.02,.7,'z',8);avC(pv,.16,.24,.34,M.ol,s*.4,-.02,.0,.02);avC(tu,.1,.4,.3,T,s*.52,.3,.1,.02);}}if(hi){avC(pv,.5,.06,.2,M.dk,0,-.12,.1,.01);sbTorus(pv,M.dk,.09,.012,0,.26,.35);avBar(pv,[0,.0,.35],[0,.18,.35],.012,M.dk);avC(tu,.4,.08,.3,M.dk,0,.12,-.5,.02);}
 const q=grp(g,0,.8,-4.0);q.rotation.y=Math.PI;const G2=sbMG(q,M,0,0,0,{h:1.0,len:1.5,sh:.42,two:1});return{g,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.55),G2.m],maxE:.9,dust:0};};

// ---------------- Type 062 gunboat ----------------
DETAIL.cn.rboat_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x8a969c,deck:0x54605a,under:0x6a2d27}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-19.3,2.3,2.15,1.6,.1,-.7,0],[-12,2.6,2.5,1.62,.1,-1.2,0],[-2,2.7,2.55,1.75,.15,-1.4,0],[7,2.55,2.1,2.1,.45,-1.45,.3],[13.5,1.75,1.0,2.6,.9,-1.4,1.2],[17.6,.7,.25,3.0,1.4,-.9,2.4],[19.5,.05,.02,3.2,1.9,.1,3.4]],{wl:.2});H.rail(-19.1,18.6,.85,1.6);H.band(-5.4,-2.6,.3,1.15,M.tm,.03,.4);H.band(-19.2,16,.0,.09,M.dk,.03,0,false);
 // bridge with an open top, chart house, engine casing with low funnel boxes
 const A=avBlk(g,sk,1.9,-.6,6.4,1.8,3.7,{cf:.6,cr:.1,i:.12,rf:.35,rr:.05}),B=avBlk(g,sk,1.6,1.6,5.4,3.7,5.2,{cf:.5,cr:.1,i:.1,rf:.25});sbWin(g,M,B,4.45,.5,1.8);avWall(g,M,A,[['d',.6,2.65],['p',2.2,3.0],['p',3.4,3.0],['p',4.6,3.0]]);avC(g,2.7,.05,3.0,M.deck,0,5.22,3.5,.01);for(const s of[-1,1])avC(g,.07,.55,3.1,sk,s*1.42,5.45,3.4,.02);avC(g,2.8,.55,.07,sk,0,5.45,4.95,.02);avC(g,2.4,.05,1.6,M.tm,0,3.73,.4,.01);
 const C=avBlk(g,sk,1.55,-9.2,-.7,1.7,2.75,{i:.08,rr:.1,rf:.02});avWall(g,M,C,[['v',-2.6,2.25,1.3,.5],['v',-5.0,2.25,1.3,.5],['v',-7.4,2.25,1.3,.5]]);if(hi)for(const s of[-1,1])avFace(g,M.bk,1.0,.35,.06,s*(H.x(-8,.75)+.02),.75,-8,s*Math.PI/2);
 // tripod mast with radar
 {const q=grp(g,0,3.7,.2);avBar(q,[0,0,.4],[0,6.0,-.1],.1,sk,1);for(const s of[-1,1])avBar(q,[s*.95,0,-.6],[0,4.2,.05],.075,sk,1);avC(q,.9,.06,1.1,sk,0,4.1,.6,.02);cyl(q,.5,.5,.35,M.wh,0,4.35,.7,'y',avN(16,6));if(hi){for(const[y,w]of[[4.9,1.2],[5.6,.7]]){avBar(q,[-w,y,0],[w,y,0],.03,sk);for(const s of[-1,1])avBar(q,[s*w,y,0],[s*w,y+.5,0],.018,M.dk);}avLamp(q,0,6.1,-.1,0xd8dcd8,.08);avBar(q,[0,5.8,-.05],[0,-.6,-17.5],.01,M.bk);}}
 if(hi){cyl(g,.17,.2,.75,M.ol,.0,5.6,3.4,'y',12);avC(g,.5,.3,.34,M.ol,0,6.05,3.45,.06);sbLight(g,M,1.1,5.95,4.7);sbLight(g,M,-1.1,5.95,4.7);for(const s of[-1,1]){sbBuoy(g,M,s*(A.hw(2.8)+.08),2.8,1.5,Math.PI/2);avC(g,.5,.55,.9,M.ln2,s*1.9,2.0,-10.4,.05);for(let i=0;i<4;i++)cyl(g,.22,.22,.7,M.dk,s*1.75,1.92,-16.0-i*.62,'x',12);avC(g,.6,.4,1.2,M.ol,s*2.1,2.0,5.0,.05);sbRaft(g,M,s*1.0,2.75,-1.6);for(const d of[-.2,.2])cyl(g,.09,.09,.32,M.dk,s*.6,2.95,15.4+d,'y',8);for(const z of[-13,-6.6,1,8])avFace(g,M.gl,.26,.26,.04,s*(H.x(z,1.2)+.02),1.2,z,s*Math.PI/2,0,8);avC(g,.12,.5,.45,M.dk,s*(H.x(15.6,2.2)+.05),2.2,15.0,.04);}cyl(g,.25,.3,.4,M.dk,0,3.0,14.2,'y',12);avBar(g,[0,3.1,18.8],[0,4.2,18.9],.025,M.dk);avBar(g,[0,1.6,-19.1],[0,2.8,-19.2],.025,M.dk);}
 sbWhip(g,M,1.3,3.7,-.4,4.2,.4);sbWhip(g,M,-1.3,3.7,-.4,4.2,.4);
 // twin 25 mm guns amidships, twin 37 mm in front and behind
 for(const[z,d]of[[-3.6,1],[-7.2,-1]]){if(hi)cyl(g,.7,.75,.25,M.dk,0,2.85,z,'y',avN(18,7));const q=grp(g,0,2.95,z);if(d<0)q.rotation.y=Math.PI;sbMG(q,M,0,0,0,{h:1.05,len:2.3,n:2,sp:.26,sh:.6,seat:1,two:1});}
 cyl(g,1.2,1.25,.2,sk,0,H.y(9.6)+.08,9.6,'y',avN(22,8));const G=sb37(g,M,0,H.y(9.6)+.17,9.6),q=grp(g,0,1.72,-13.2);q.rotation.y=Math.PI;const G2=sb37(q,M,0,0,0);return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,G2.m],maxE:1.2,dust:0};};

// ---------------- Shmel ----------------
DETAIL.ru.rboat_old=(t,lo)=>{const M=sbI(t,lo,{sk:0x868f94,deck:0x6b3f38,under:0x702f27}),g=M.root,hi=M.hi,sk=M.sk;
 const H=sbHull(g,M,[[-13.8,1.95,1.85,1.35,.15,-.45,0],[-8,2.1,2.05,1.38,.15,-.8,0],[1,2.15,2.05,1.45,.2,-.85,0],[7.5,2.0,1.6,1.6,.7,-.85,.3],[11.5,1.35,.75,1.75,1.05,-.7,1.0],[13.2,.7,.3,1.82,1.2,-.4,1.5],[13.9,.12,.05,1.85,1.3,-.1,1.7]],{wl:.2});H.rail(-13.6,13.2,.75,1.5);H.band(-3.6,-1.4,.2,.85,M.tm,.02,.3);H.band(-13.7,11,.0,.08,M.dk,.03,0,false);
 cyl(g,1.5,1.55,.25,sk,0,1.62,6.6,'y',avN(26,9));
 // armoured bridge in steps, director on top, lattice mast
 const y=1.4,A=avBlk(g,sk,1.75,-.6,4.3,y,3.15,{cf:.7,cr:.1,i:.2,rf:.55}),B=avBlk(g,sk,1.6,-1.9,1.8,3.1,4.0,{cf:.4,cr:.1,i:.15,rf:.2}),C=avBlk(g,sk,1.0,-1.3,.7,4.0,5.0,{cf:.25,cr:.15,i:.1,rf:.15}),D=avBlk(g,sk,1.55,-5.4,-.5,y,3.1,{cr:.15,i:.1,rr:.1});avWall(g,M,D,[['d',-1.6,2.3],['v',-3.2,2.4,.9,.6],['v',-4.5,2.4,.8,.6]]);
 for(const x of[-.75,.75]){avFace(g,M.ln2,.62,.62,.08,x,2.65,A.zf(2.65)+.01,0,A.pf);avFace(g,M.gl,.44,.44,.09,x,2.65,A.zf(2.65)+.02,0,A.pf);}for(const s of[-1,1]){avFace(g,M.ln2,.6,.55,.08,s*(A.hw(2.65)-.33),2.65,A.zf(2.65)-.33,s*Math.PI/4,.15);avFace(g,M.gl,.42,.38,.09,s*(A.hw(2.65)-.32),2.65,A.zf(2.65)-.32,s*Math.PI/4,.15);avFace(g,M.gl,.44,.44,.06,s*(A.hw(2.65)+.02),2.65,2.2,s*Math.PI/2,A.ps);}
 avC(g,1.8,.05,1.5,M.tm,0,3.13,-3.0,.01);if(hi){avFace(g,M.gl,1.1,.3,.05,0,4.6,C.zf(4.6)+.01,0,C.pf);for(const s of[-1,1]){sbBuoy(g,M,s*(B.hw(3.6)+.08),3.6,-.6,Math.PI/2);cyl(g,.2,.2,.2,M.dk,s*1.72,2.5,-.2,'x',12);avC(g,.35,.3,.35,M.dk,s*1.35,4.1,1.2,.04);avBar(g,[s*.4,1.62,10],[s*.3,1.7,12.4],.04,M.dk);for(const d of[-.18,.18]){cyl(g,.08,.08,.3,M.dk,s*1.2,1.8,10.2+d,'y',8);cyl(g,.08,.08,.3,M.dk,s*1.5,1.5,-12.4+d,'y',8);}for(const z of[-10,-4,1,6.4])avFace(g,M.gl,.24,.24,.04,s*(H.x(z,1.0)+.02),1.0,z,s*Math.PI/2,0,8);sbLight(g,M,s*1.1,3.4,3.0);}avC(g,.7,.4,.6,M.dk,0,1.9,10.8,.05);avBar(g,[0,1.8,13.2],[0,3.4,13.3],.03,M.dk);avBar(g,[0,1.35,-13.6],[0,2.7,-13.7],.025,M.dk);}
 avLat(g,sk,0,-2.4,3.1,5.3,.45,.35,3);avC(g,1.0,.06,1.0,sk,0,5.3,-2.3,.01);sbNav(g,M,0,5.33,-2.1,1.5);avBar(g,[0,4.0,-3.0],[0,8.4,-3.9],.08,sk,1);if(hi){avBar(g,[-1.0,7.4,-3.7],[1.0,7.4,-3.7],.035,sk);avBar(g,[-.5,8.0,-3.8],[.5,8.0,-3.8],.03,sk);for(const s of[-1,1]){avBar(g,[s*1,7.4,-3.7],[0,6.6,-3.5],.02,sk);avBar(g,[s*1,7.4,-3.7],[s*1,7.8,-3.7],.02,M.dk);}avLamp(g,0,8.5,-3.9,0xd8dcd8,.08);avBar(g,[0,7.8,-3.8],[0,3.4,13.3],.008,M.bk);}
 sbWhip(g,M,.7,5.0,.4,5.2,.1);sbWhip(g,M,-1.3,3.9,1.2,5.6,.1);
 // 17-tube rocket launcher on its casing
 avC(g,2.2,.75,1.8,sk,0,1.75,-6.5,.08);const m3=(()=>{const q=grp(g,0,2.15,-6.6);cyl(q,.45,.5,.3,M.dk,0,.12,0,'y',avN(16,6));for(const s of[-1,1])avC(q,.1,.6,.7,sk,s*.75,.5,-.1,.03);const e=grp(q,0,.7,-.1);e.rotation.x=-.18;avC(e,1.45,.72,1.0,M.ln2,0,.05,-.2,.04);if(hi){for(let r=0;r<3;r++)for(let i=0;i<(r===1?5:6);i++){const x=(i-(r===1?2:2.5))*.225,Y=.27-r*.22;cyl(e,.095,.095,1.7,M.dk,x,Y,.35,'z',10);cyl(e,.078,.078,.01,M.bk,x,Y,1.205,'z',8);cyl(e,.095,.095,.1,M.st,x,Y,1.16,'z',10);}avC(e,1.5,.08,.1,sk,0,-.32,.7,.01);avC(e,1.5,.08,.1,sk,0,.41,.7,.01);}else box(e,1.35,.62,1.6,M.dk,0,.05,.4);return mz(e,0,.05,1.25);})();
 cyl(g,1.05,1.1,.35,sk,0,1.55,-9.9,'y',avN(22,8));if(hi){avC(g,1.4,.5,1.0,sk,0,1.62,-12.0,.06);avC(g,.9,.4,.5,M.ol,1.2,1.6,-8.2,.05);avC(g,.9,.4,.5,M.ol,-1.2,1.6,-8.2,.05);}
 const q=grp(g,0,1.72,-9.9);q.rotation.y=Math.PI;const G2=sb25(q,M,0,0,0),G=sb76(g,M,0,1.72,6.6);return{g,turret:G.turret,pivot:G.pivot,mz:[G.m,G2.m,m3],maxE:.52,dust:0};};

// ---------------- sea drones ----------------
function sbMast(g,M,z,y,h,o={}){avBar(g,[0,y,z],[0,y+h,z],avLO?.04:.03,M.dk,1);if(avLO){box(g,.16,.18,.18,M.dk,0,y+h+.08,z);return;}const q=grp(g,0,y+h,z);avC(q,.2,.06,.2,M.dk,0,.02,0,.01);sbBall(q,M,.095,0,.04,0,M.dk);}
DETAIL.us.usv=(t,lo)=>{const M=sbI(t,lo,{sk:0x7f8a90,deck:0x6b757b,under:0x2b2e31,thin:.03}),g=M.root,hi=M.hi,sk=M.sk; // like the GARC: blunt wedge with a flat raised back and a folding mast
 const H=sbHull(g,M,[[-2.45,.72,.66,.34,.06,-.24,0],[-.8,.78,.72,.38,.08,-.3,0],[.9,.74,.62,.42,.12,-.32,.05],[2.0,.5,.32,.46,.2,-.24,.3],[2.6,.16,.08,.48,.28,-.05,.5]],{wl:.07,n:3});H.band(-2.35,2.05,-.01,.06,M.rb,.045,0,false);H.band(-1.1,-.3,.08,.24,M.tm,.012,.08);
 const A=avBlk(g,sk,.56,-2.1,1.5,.36,.62,{cf:.25,cr:.08,i:.14,rf:.6,rr:.1});avC(g,.6,.02,.6,M.tm,0,.63,-.1,.004);if(hi){avC(g,.62,.03,.7,M.ln,0,.63,-1.4,.01);avC(g,.5,.03,.5,M.ln2,0,.64,-1.4,.01);for(const s of[-1,1]){avFace(g,M.dk,.5,.1,.03,s*(A.hw(.5)+.005),.5,-1.4,s*Math.PI/2,A.ps);cyl(g,.03,.03,.08,M.dk,s*.35,.5,1.75,'y',6);avBar(g,[s*.25,.62,-1.95],[s*.12,1.35,-1.95],.02,M.dk);}cyl(g,.13,.13,.2,M.dk,0,-.02,-2.55,'z',12);cyl(g,.09,.09,.02,M.bk,0,-.02,-2.66,'z',10);avBar(g,[-.14,1.35,-1.95],[.14,1.35,-1.95],.02,M.dk);avC(g,.22,.06,.22,M.wh,0,1.4,-1.95,.02);avFace(g,M.gl,.2,.08,.03,0,.52,1.22,0,1.1);}
 sbMast(g,M,-.75,.6,.62);sbWhip(g,M,.4,.55,-1.9,1.1,.1);sbWhip(g,M,-.4,.55,-1.9,1.1,.1);return{g,mz:[],dust:0};};
DETAIL.cn.usv=(t,lo)=>{const M=sbI(t,lo,{sk:0x5c6a72,deck:0x4b575e,under:0x23272a,thin:.03}),g=M.root,hi=M.hi,sk=M.sk; // long sharp bow, streamlined hump with the electronics, sensor fin
 const H=sbHull(g,M,[[-2.7,.66,.6,.3,.04,-.22,0],[-1,.74,.68,.33,.06,-.28,0],[.8,.66,.52,.38,.12,-.3,.1],[2.1,.36,.2,.44,.22,-.18,.4],[3.0,.03,.01,.5,.34,.05,.8]],{wl:.07,n:3});H.band(.3,1.2,.06,.22,M.tm,.012,.1);H.band(-2.6,2.7,-.005,.035,M.dk,.015,0,false);
 avFus([[1.7,.03,.02,.4,0,2],[1.2,.2,.1,.4,0,2],[.3,.38,.24,.38,0,2.2],[-1.0,.42,.28,.36,0,2.4],[-2.0,.34,.18,.34,0,2.4],[-2.4,.25,.1,.33,0,2.4]],20).t(g,sk);avC(g,.42,.02,.5,M.tm,0,.645,-1.05,.004);
 avL(g,[avQ(-1.75,.09,.045,.5,1.25,-1.85),avQ(-1.35,.05,.02,.5,1.25,-1.65)],sk);avC(g,.62,.04,.12,sk,0,1.26,-1.76,.01);if(hi){for(const s of[-1,1]){cyl(g,.05,.05,.07,M.wh,s*.25,1.31,-1.76,'y',10);cyl(g,.12,.12,.2,M.dk,s*.28,-.04,-2.78,'z',12);cyl(g,.08,.08,.02,M.bk,s*.28,-.04,-2.89,'z',10);avFace(g,M.dk,.36,.08,.03,s*.42,.42,-1.3,s*Math.PI/2,.3);}avC(g,.16,.02,.3,M.ln,0,.5,1.95-.5,.005);cyl(g,.04,.04,.1,M.dk,0,.5,2.6,'y',8);}
 sbMast(g,M,-.35,.6,.4);sbWhip(g,M,.2,1.27,-1.8,.8,.1);sbWhip(g,M,-.2,1.27,-1.8,.8,.1);return{g,mz:[],dust:0};};
DETAIL.ru.usv=(t,lo)=>{const M=sbI(t,lo,{sk:0x363c3b,deck:0x2e3433,under:0x1d2020,thin:.03}),g=M.root,hi=M.hi,sk=M.sk; // flat black boat with a square hatch, a satellite panel and contact fuses on the bow
 const H=sbHull(g,M,[[-2.8,.62,.56,.26,.02,-.2,0],[-.6,.68,.62,.28,.04,-.26,0],[1.4,.58,.42,.32,.1,-.26,.1],[2.4,.3,.16,.36,.18,-.12,.35],[2.85,.08,.03,.38,.24,.02,.5]],{wl:.06,n:3});H.band(-2.7,2.5,-.005,.03,M.rb,.02,0,false);H.band(-1.7,-.9,.05,.18,M.tm,.012,.08);
 avBlk(g,sk,.42,-1.5,1.2,.27,.42,{cf:.12,cr:.05,i:.08,rf:.3,rr:.1});avBlk(g,sk,.36,-2.6,-1.55,.26,.55,{cf:.08,cr:.05,i:.06,rf:.12,rr:.06});avC(g,.42,.02,.42,M.tm,0,.43,.4,.004);
 {const q=grp(g,0,.6,-2.08);q.rotation.x=-.18;avC(q,.44,.05,.56,M.wh,0,.03,0,.015);}if(hi){avC(g,.5,.03,.6,M.ln,0,.43,-.5,.008);for(const x of[-.18,.18])for(const z of[-.72,-.28])cyl(g,.02,.02,.03,M.st,x,.45,z,'y',6);for(const s of[-1,0,1]){avBar(g,[s*.12,.3,2.6],[s*.17,.34,3.0],.022,M.dk,1);cyl(g,.045,.02,.08,M.rd,s*.175,.345,3.03,'z',8);}cyl(g,.05,.05,.5,M.dk,0,-.16,-2.95,'z',8);avC(g,.05,.34,.2,M.dk,0,-.1,-2.95,.01);cyl(g,.13,.13,.05,M.st,0,-.2,-3.15,'z',10);for(const s of[-1,1])avBar(g,[s*.26,.42,-1.4],[0,.9,-1.2],.014,M.dk);}
 sbMast(g,M,-1.2,.42,.62);sbWhip(g,M,.28,.52,-2.5,1.3,.15);sbWhip(g,M,-.28,.52,-2.5,1.3,.15);return{g,mz:[],dust:0};};

// ---------------- simple models (small, far away) ----------------
BUILD_DR.lcu=t=>{const P=pal(t),g=grp();bx(g,8,1.8,38,P.ship,0,.1,-1);for(const s of[-1,1])bx(g,.8,1.8,38,P.ship,s*3.9,1.9,-1);const r=bx(g,8,3,.3,P.ship,0,2,19.2);r.rotation.x=.55;bx(g,7,2,8,P.ship,0,2,-14);bx(g,4,2.4,4,P.ship,0,4.2,-12);bx(g,3.6,.6,.1,0x203040,0,4.6,-9.95);bx(g,8.4,.6,2.4,P.acc,0,1.9,10);bx(g,6.4,.1,24,0x3c4146,0,1.05,3);
 const tu=grp(g,0,5.4,-11.5),pv=grp(tu,0,.9,0);cy(tu,.12,.18,.8,P.dark,0,.4,0,0,0,6);cy(pv,.05,.05,1.6,0x23262a,0,0,.8,Math.PI/2,0,5);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,1.7)],maxE:1.1};};
// the scale must sit inside the root: the export drops a scale of the root itself
const sbScale=(m,k)=>{const g=grp();g.add(m.g);m.g.scale.setScalar(k);return{...m,g};};
BUILD_DR.lcu_old=t=>sbScale(BUILD_DR.lcu(t),.62);
BUILD_DR.rboat=t=>{const P=pal(t),g=grp();bx(g,3.8,1.7,12,P.ship,0,.4,-2);const b=bx(g,2.7,1.5,2.7,P.ship,0,.6,4);b.rotation.y=Math.PI/4;b.scale.z=1;bx(g,2.8,1.4,5.5,P.ship,0,1.9,-1);bx(g,2.5,.5,.1,0x203040,0,2.2,1.8);bx(g,2.9,.3,1.6,P.acc,0,2.5,-2.4);cy(g,.07,.07,2,P.dark,0,3.4,-2.6,0,0,5);
 const tu=grp(g,0,2.6,.2),pv=grp(tu,0,.5,0);bx(tu,.7,.5,.7,P.dark,0,.25,0);cy(pv,.05,.05,1.6,0x23262a,0,0,.9,Math.PI/2,0,5);return{g,turret:tu,pivot:pv,mz:[mz(pv,0,0,1.7),mz(g,0,2.1,-7.5)],maxE:.9};};
BUILD_DR.rboat_old=t=>sbScale(BUILD_DR.rboat(t),1.5);
BUILD_DR.usv=t=>{const P=pal(t),g=grp();bx(g,1.3,.5,3.8,0x5c666c,0,.1,-.7);const b=bx(g,.92,.45,.92,0x5c666c,0,.12,1.3);b.rotation.y=Math.PI/4;bx(g,.8,.25,2,0x4a5358,0,.45,-1);bx(g,.6,.04,.6,P.acc,0,.6,-.8);cy(g,.03,.03,.8,0x23262a,0,.95,-1.4,0,0,4);return{g,mz:[]};};
}
