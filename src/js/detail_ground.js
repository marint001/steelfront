'use strict';
// Detailed models: ground vehicles. Helpers and conventions are in detail.js. Everything shared here starts with `gv`.
DETAIL.camo.cn=[0x8d8a68,0x2c3a2b];DETAIL.camo.ru=[0x6f6242,0x1c201a];
// ---------------- building blocks ----------------
// one build: materials, the scaled group `g` to build in, `hi`/`lo` and the number of sides `S` for round parts
function gv(t,lo,K=1.08){const P=pal(t),root=new THREE.Group(),g=grp(root);g.scale.setScalar(K);
 return{P,root,g,lo,hi:!lo,S:lo?8:18,pt:dm('paint',P.body),tm:dm('team',P.acc),mt:dm('metal',0x3b3d3a),st:dm('metal',0x484a45),gm:dm('metal',0x2b2d2c),dk:dm('plain',0x14150f),rb:dm('rubber',0x1d1d1b),tr:dm('rubber',0x34322d),
  gl:dm('glass',0x1b2a33),lamp:dm('glass',0xc9d2d4),red:dm('glass',0x7a1712),org:dm('glass',0xa8641c),cv:dm('plain',0x59583f),cv2:dm('plain',0x3f4632),wd:dm('plain',0x6b5a3c),un:dm('plain',0x23251f)};}
const gvBig=(c,p,w,h,d,m,x,y,z,b=.03)=>c.lo?box(p,w,h,d,m,x,y,z):cbox(p,w,h,d,m,x,y,z,b);
// a group lying on a sloped plate that runs from [z,y] to [z,y]: local y goes up the plate, local z points out of it
function gvOn(p,a,b,x=0){const q=grp(p,x,(a[1]+b[1])/2,(a[0]+b[0])/2);q.rotation.x=Math.atan2(b[0]-a[0],b[1]-a[1]);q.len=Math.hypot(b[0]-a[0],b[1]-a[1]);return q;}
// the same on a side plate from [x,y] to [x,y] (x positive), s = side; local x runs along the vehicle
function gvSide(p,s,a,b,z=0){const q=grp(p,s*(a[0]+b[0])/2,(a[1]+b[1])/2,z);q.rotation.set(Math.atan2(b[0]-a[0],b[1]-a[1]),s*Math.PI/2,0,'YXZ');q.len=Math.hypot(b[0]-a[0],b[1]-a[1]);return q;}
const gvBack=(p,x,y,z)=>{const q=grp(p,x,y,z);q.rotation.y=Math.PI;return q;};
// round part turned around the x axis from a profile [[x,r],...]
function gvLathe(p,prof,m,x,y,z,s=1,seg=20){const v=[],ix=[],n=prof.length;for(const[X,r]of prof)for(let j=0;j<=seg;j++){const a=j/seg*Math.PI*2;v.push(X*s,Math.sin(a)*r,Math.cos(a)*r);}
 for(let i=0;i<n-1;i++)for(let j=0;j<seg;j++){const a=i*(seg+1)+j,b=a+1,c=a+seg+1,d=c+1;s>0?ix.push(a,d,b,a,c,d):ix.push(a,b,d,a,d,c);}
 let g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);g=g.toNonIndexed();g.computeVertexNormals();
 // smooth around, hard edges along the profile
 const P=g.attributes.position,N=g.attributes.normal;for(let i=0;i<P.count;i++){const l=Math.hypot(N.getY(i),N.getZ(i)),r=Math.hypot(P.getY(i),P.getZ(i));if(l>.05&&r>1e-4){const k=Math.sign(N.getY(i)*P.getY(i)+N.getZ(i)*P.getZ(i))||1;N.setXYZ(i,N.getX(i),P.getY(i)/r*l*k,P.getZ(i)/r*l*k);}}
 const M=new THREE.Mesh(g,m);M.position.set(x,y,z);p.add(M);return M;}
// barrel along z from pieces [z0,z1,r0,r1?]
function gvBar(c,p,L,m,seg){for(const[a,b,r,q]of L)cyl(p,r,q===undefined?r:q,b-a,m,0,0,(a+b)/2,'z',seg||(c.lo?6:18));}

// ---------------- running gear ----------------
// tracks: X centre, w width, wz road wheels (front to back), r radius, idl/spr = [z,y,r], rol = return rollers z, kind of wheel
function gvTracks(c,o){const{g,lo,pt,mt,st,rb,tr,dk}=c,{X,w,wz,r,front,back,rol=[],kind='disc',step=.155,toothFront}=o,y=r+.045,n=wz.length,rp=r+.03;
 const circ=[front,[wz[0],y,rp],[wz[n-1],y,rp],back],top=Math.min(front[1]+front[2],back[1]+back[2]);
 for(const s of[-1,1]){const x=s*X;
  if(lo){prism(g,trackPath(circ).filter((q,i)=>i%5===0),x-w/2,x+w/2,tr);for(const z of wz)cyl(g,r*.86,r*.86,.05,pt,x+s*(w/2+.01),y,z,'x',8);continue;}
  const e=w*.31,ow=w*.3;
  for(const z of wz){const n0=g.children.length;cyl(g,r,r,ow,rb,x+s*e,y,z,'x',22);cyl(g,r,r,ow,rb,x-s*e,y,z,'x',10);const f=x+s*(e+ow/2);
   cyl(g,r*.8,r*.8,.02,kind==='star'?dk:pt,f+s*.005,y,z,'x',18);
   if(kind==='star'){for(let k=0;k<5;k++){const a=k*Math.PI*.4+.3,q=box(g,.035,r*.62,r*.26,pt,f+s*.02,y+Math.cos(a)*r*.46,z+Math.sin(a)*r*.46);q.rotation.x=a;}gvLathe(g,[[-.01,r*.84],[.03,r*.84],[.03,r*.72],[.005,r*.7]],pt,f,y,z,s,18);}
   else{cyl(g,r*.62,r*.42,.05,pt,f+s*.03,y,z,'x',14);const h=kind==='hole'?6:8;for(let k=0;k<h;k++){const a=k/h*Math.PI*2;kind==='hole'?cyl(g,r*.1,r*.1,.012,dk,f+s*.018,y+Math.sin(a)*r*.68,z+Math.cos(a)*r*.68,'x',8):box(g,.02,.028,.028,mt,f+s*.02,y+Math.sin(a)*r*.7,z+Math.cos(a)*r*.7);}}
   cyl(g,r*.27,r*.2,.08,mt,f+s*.06,y,z,'x',10);spinTag(g,n0,x,y,z,rp);const arm=box(g,.1,.11,r*1.5,mt,s*(X-w/2-.04),y+.13,z+r*.6);arm.rotation.x=.45;}
  for(const[C,tooth]of[[front,!!toothFront],[back,!toothFront]]){const[z,yy,R]=C,q=R-.05,n0=g.children.length;
   if(!tooth){cyl(g,q,q,w*.8,pt,x,yy,z,'x',18);cyl(g,q*.8,q*.5,.05,pt,x+s*w*.42,yy,z,'x',14);cyl(g,q*.3,q*.25,.08,mt,x+s*w*.46,yy,z,'x',10);}
   else{cyl(g,q*.86,q*.86,w*.86,mt,x,yy,z,'x',18);cyl(g,q*.5,q*.4,.1,pt,x+s*w*.47,yy,z,'x',12);for(const e of[-w*.38,w*.38])for(let k=0;k<11;k++){const a=k/11*Math.PI*2,b=box(g,.045,.1,.07,st,x+e,yy+Math.sin(a)*q,z+Math.cos(a)*q);b.rotation.x=-a+Math.PI/2;}}
   spinTag(g,n0,x,yy,z,R);}
  for(const z of rol){const n0=g.children.length;cyl(g,.1,.1,w*.5,rb,x,top-.13,z,'x',10);spinTag(g,n0,x,top-.13,z,.1);}
  const T=trackPath(circ,step),tag=linkTag(g,x,T);for(const[i,[z,yy,a]]of T.entries()){const l=grp(g,x,yy,z);l.rotation.x=-a;box(l,w,.045,step*.78,tr);if(yy<.95||Math.abs(z)>Math.abs(wz[0])+.3)box(l,w*.86,.03,step*.5,c.rb,0,-.035);if(Math.abs(z)>Math.abs(wz[0])+.2&&yy<top-.08)box(l,.05,.09,.06,st,0,.06);tag(l,i);}
 }}
// tyres on both sides at z positions. rim: plain colour of the wheel; lug = tread blocks
function gvWheel(c,p,x,y,z,r,w,s,o={}){const{lo,pt,rb,mt,dk}=c;if(lo){cyl(p,r,r,w,rb,x,y,z,'x',10);cyl(p,r*.56,r*.56,.02,pt,x+s*(w/2+.005),y,z,'x',8);return;}
 const h=w/2,rm=r*(o.rim||.56);gvLathe(p,[[-h,rm],[-h,r*.9],[-h*.72,r*.985],[h*.72,r*.985],[h*.97,r*.9],[h,r*.74],[h*.94,rm]],rb,x,y,z,s,24);
 gvLathe(p,[[h*.95,rm+.012],[h*.98,rm*.94],[h*.45,rm*.8],[h*.4,rm*.55],[h*.75,rm*.44],[h*.78,0]],pt,x,y,z,s,16);cyl(p,rm*.27,rm*.22,h*.5,mt,x+s*h*.9,y,z,'x',10);
 for(let k=0;k<8;k++){const a=k*Math.PI/4;cyl(p,.017,.017,.025,mt,x+s*h*.5,y+Math.sin(a)*rm*.62,z+Math.cos(a)*rm*.62,'x',5);}
 cyl(p,rm,rm,.02,c.un,x-s*h*.6,y,z,'x',16);if(o.bald)return;const n=Math.round(r*27);for(let k=0;k<n;k++)for(const e of[-1,1]){const a=(k+(e>0?.5:0))/n*Math.PI*2,b=box(p,h*.86,.035,Math.PI*r/n*.95,rb,x+e*h*.46,y+Math.sin(a)*r*.985,z+Math.cos(a)*r*.985);b.rotation.set(-a+Math.PI/2,0,0);}}
function gvAxles(c,X,zs,r,w,o={}){const far=Math.max(...zs.map(Math.abs));for(const z of zs){for(const s of[-1,1]){const n0=c.g.children.length;gvWheel(c,c.g,s*X,r,z,r,w,s,o);spinTag(c.g,n0,s*X,r,z,r,z>far*.25?1:0);}if(c.hi&&!o.bare){cyl(c.g,.07,.07,X*2-w,c.un,0,r,z,'x',8);const q=new THREE.Mesh(new THREE.SphereGeometry(.2,10,8),c.un);q.position.set(0,r,z);c.g.add(q);for(const s of[-1,1])box(c.g,.09,.08,1.0,c.un,s*(X-w/2-.16),r+.13,z);}}}
// ladder frame of a truck
function gvFrame(c,z0,z1,y,o={}){const{g,un,hi}=c,h=o.h||.24,x=o.x||.42,l=z1-z0,m=(z0+z1)/2;if(!hi){box(g,x*2+.1,h,l,un,0,y,m);return;}for(const s of[-1,1]){box(g,.05,h,l,un,s*x,y,m);for(const e of[-1,1])box(g,.09,.02,l,un,s*(x-.02),y+e*h/2,m);}for(let z=z0+.3;z<z1;z+=1.1)box(g,x*2,h*.6,.08,un,0,y,z);cyl(g,.05,.05,l*.75,un,0,y-.2,m,'z',8);
 box(g,2.3,.12,.1,un,0,y-.05,z0);for(const s of[-1,1]){box(g,.3,.1,.05,un,s*.95,y-.05,z0-.07);gvTail(c,g,s*.95,y-.05,z0-.1);cbox(g,.1,.12,.14,c.st,s*.42,y,z0-.08,.015);}}

// ---------------- small parts, only close up unless they shape the outline ----------------
function gvTail(c,p,x,y,z){if(c.lo)return;box(p,.08,.07,.02,c.red,x-.05,y,z);box(p,.06,.07,.02,c.org,x+.04,y,z);}
function gvLamp(c,p,x,y,z,r=.075,guard){if(c.lo)return;cyl(p,r+.02,r+.02,.1,c.pt,x,y,z,'z',14);cyl(p,r,r,.02,c.lamp,x,y,z+.055,'z',14);if(guard){for(const e of[-1,1])box(p,.018,.26,.018,c.mt,x+e*(r+.05),y+.02,z+.12);box(p,.02+r*2+.1,.018,.018,c.mt,x,y+.14,z+.12);for(const e of[-1,1])box(p,.018,.018,.14,c.mt,x+e*(r+.05),y+.14,z+.06);}}
function gvPeri(c,p,x,y,z,a=0,w=.17){if(c.lo)return;const q=grp(p,x,y,z);q.rotation.y=a;cbox(q,w,.1,.1,c.pt,0,.03,0,.012);box(q,w*.72,.055,.02,c.gl,0,.04,.05);}
// round hatch or cupola; n = periscopes around it
function gvHatch(c,p,x,y,z,r=.3,n=0,h=.1){const{pt,mt,hi}=c;cyl(p,r*1.28,r*1.24,h,pt,x,y+h/2,z,'y',c.S);if(!hi)return;for(let k=0;k<n;k++){const a=(k+.5)/n*Math.PI*2;gvPeri(c,p,x+Math.sin(a)*r*1.18,y+h*.55,z+Math.cos(a)*r*1.18,a,Math.min(.17,r*.6));}
 cyl(p,r,r*.88,.05,pt,x,y+h+.025,z,'y',20);box(p,r*.55,.025,.03,mt,x,y+h+.065,z+r*.3);cbox(p,r*.8,.05,.09,mt,x,y+h*.8,z-r*1.18,.01);}
// machine gun along +z from its trunnion. kind: heavy (12.7/14.5) or light
function gvMG(c,p,o={}){const{gm,cv2,hi}=c,l=o.len||1.1,R=o.r||.024;if(!hi){box(p,.1,.13,.6,gm,0,0,0);cyl(p,R*1.3,R*1.3,l,gm,0,.02,.3+l/2,'z',5);if(!o.nobox)box(p,.2,.18,.28,cv2,.2,-.03,.05);return;}
 cbox(p,.1,.13,.52,gm,0,0,.04,.012);cbox(p,.12,.05,.3,gm,0,.075,.02,.01);cyl(p,R*1.7,R*1.7,l*.32,gm,0,.02,.3+l*.16,'z',12);for(let k=0;k<4;k++)cyl(p,R*1.9,R*1.9,.014,c.dk,0,.02,.36+k*l*.075,'z',10);cyl(p,R,R*.86,l*.7,gm,0,.02,.3+l*.65,'z',10);cyl(p,R*1.5,R*1.7,.1,gm,0,.02,.3+l-.05,'z',10);cyl(p,R*.8,R*.8,.008,c.dk,0,.02,.3+l+.003,'z',8);
 for(const s of[-1,1])cyl(p,.014,.014,.13,c.dk,s*.055,.0,-.27,'y',6);box(p,.13,.02,.02,gm,0,.05,-.25);box(p,.02,.05,.02,gm,0,.12,.24);
 if(!o.nobox){cbox(p,.17,.19,.3,cv2,.19,-.04,.05,.012);box(p,.09,.03,.1,dm('metal',0x7a6230),.09,.05,.05);}}
function gvSmoke(c,p,x,y,z,ry,rx,cols,rows,o={}){const{pt,mt,dk}=c,dx=o.dx||.125,q=grp(p,x,y,z);q.rotation.set(-rx,ry,0,'YXZ');if(c.lo){box(q,cols*dx,rows*.13,.25,pt);return;}cbox(q,cols*dx+.04,rows*.13+.05,.06,pt,0,0,0,.012);
 for(let a=0;a<cols;a++)for(let b=0;b<rows;b++){const X=(a-(cols-1)/2)*dx,Y=(b-(rows-1)/2)*.14;cyl(q,.047,.047,o.l||.24,mt,X,Y,.13,'z',10);cyl(q,.036,.036,.01,dk,X,Y,.13+(o.l||.24)/2+.002,'z',8);}}
function gvAer(c,p,x,y,z,h=2.4){if(c.lo)return;cyl(p,.05,.04,.14,c.mt,x,y+.07,z,'y',8);cyl(p,.014,.006,h,c.dk,x,y+.14+h/2,z,'y',5);}
function gvLouv(c,p,x,y,z,w,d,n){const{dk,pt}=c;box(p,w,.02,d,dk,x,y,z);if(c.lo)return;for(let k=0;k<n;k++){const q=box(p,w,.012,d/n*.8,pt,x,y+.015,z-d/2+(k+.5)*d/n);q.rotation.x=.5;}for(const e of[-1,0,1])box(p,.03,.03,d+.03,pt,x+e*w/2,y+.015,z);}
// upright grille facing +z
function gvGrille(c,p,x,y,z,w,h,n){box(p,w,h,.02,c.dk,x,y,z);if(c.lo)return;for(let k=0;k<n;k++){const q=box(p,w,h/n*.7,.012,c.pt,x,y-h/2+(k+.5)*h/n,z+.018);q.rotation.x=.5;}for(const e of[-1,1])box(p,.04,h+.04,.04,c.pt,x+e*w/2,y,z+.012);}
function gvHook(c,p,x,y,z){if(c.lo)return;cbox(p,.09,.2,.16,c.st,x,y,z,.02);const e=new THREE.Mesh(new THREE.TorusGeometry(.06,.02,5,9),c.st);e.position.set(x,y-.03,z+Math.sign(z)*.1);e.rotation.y=Math.PI/2;p.add(e);}
function gvTools(c,p,x,y,z,s=1){if(c.lo)return;cyl(p,.018,.018,1.25,c.wd,x,y+.03,z,'z',6);cbox(p,.18,.03,.26,c.mt,x,y+.03,z+.72,.01);cyl(p,.016,.016,1.4,c.mt,x+s*.12,y+.03,z-.1,'z',6);for(const e of[-.4,.4])box(p,.28,.03,.04,c.mt,x+s*.05,y+.045,z+e);}
function gvCable(c,p,x,y,z,l){if(c.lo)return;cyl(p,.024,.024,l,c.st,x,y,z,'z',6);for(const e of[-1,1])cbox(p,.09,.05,.16,c.st,x,y,z+e*l/2,.012);}
const gvRoll=(c,p,x,y,z,r,l,m,ax='x')=>{cyl(p,r,r,l,m,x,y,z,ax,c.lo?6:12);if(c.hi)for(const e of[-.28,.28])cyl(p,r+.008,r+.008,.04,c.dk,x+(ax==='x'?e*l:0),y,z+(ax==='z'?e*l:0),ax,12);};
const gvJerry=(c,p,x,y,z,a=0)=>{if(c.lo)return;const q=grp(p,x,y,z);q.rotation.y=a;cbox(q,.34,.44,.17,c.cv2,0,.22,0,.03);box(q,.2,.05,.05,c.cv2,0,.46,0);for(const e of[-.6,.6]){const b=box(q,.03,.38,.01,c.dk,0,.22,.088);b.rotation.z=e;}};
// open rack with the crew's kit behind a turret; x,y,z = middle of its front edge at the bottom
function gvRack(c,p,x,y,z,w,h,d,full=1){const{mt,cv,cv2,pt,wd}=c;if(c.lo){box(p,w*.96,h*.8,d*.8,cv2,x,y+h*.4,z-d/2);return;}const r=grp(p,x,y,z);cbox(r,w,.03,d,mt,0,0,-d/2,.01);for(const Y of[h*.5,h]){cyl(r,.014,.014,w,mt,0,Y,-d,'x',5);for(const s of[-1,1])cyl(r,.014,.014,d,mt,s*w/2,Y,-d/2,'z',5);}
 const n=Math.round(w/.32);for(let k=0;k<=n;k++)cyl(r,.012,.012,h,mt,-w/2+k*w/n,h/2,-d,'y',5);for(const s of[-1,1])cyl(r,.012,.012,h,mt,s*w/2,h/2,-d*.5,'y',5);
 if(!full)return;const q=Math.min(d*.42,h*.36,.17);gvRoll(c,r,-w*.22,h*.36+q,-d/2,q,w*.42,cv);gvRoll(c,r,w*.2,h*.3+q,-d/2,q*.9,w*.36,cv2);cbox(r,w*.3,h*.5,d*.7,cv2,-w*.3,h*.25,-d/2,.05);cbox(r,w*.22,h*.6,d*.75,pt,w*.36,h*.3,-d/2,.03);cbox(r,w*.2,h*.45,d*.6,wd,w*.06,h*.23,-d/2,.02);}
// stowage box with a lid and catches; s = side the front faces
function gvBox(c,p,w,h,d,x,y,z,s=0){gvBig(c,p,w,h,d,c.pt,x,y,z,.02);if(c.lo)return;box(p,w+.008,.012,d+.008,c.dk,x,y+h*.28,z);if(s)for(const e of[-.3,.3])box(p,.025,.07,.05,c.mt,x+s*w/2,y+h*.26,z+e*d);else for(const e of[-.3,.3])box(p,.05,.07,.025,c.mt,x+e*w,y+h*.26,z-d/2);}
// turret shell through outlines of its left half
const gvShell=(p,L,m)=>loft(p,L.map(mirror),m);
// cage of bars: from [x,z] to [x,z], upright
function gvCage(c,p,a,b,y0,y1,n=6){const l=Math.hypot(b[0]-a[0],b[1]-a[1]),q=grp(p,(a[0]+b[0])/2,0,(a[1]+b[1])/2);q.rotation.y=Math.atan2(-(b[1]-a[1]),b[0]-a[0]);if(c.lo){box(q,l,(y1-y0)*.9,.02,c.un,0,(y0+y1)/2,0);return;}for(let k=0;k<n;k++)box(q,l,.018,.05,c.un,0,y0+(y1-y0)*k/(n-1),0);const m=Math.max(1,Math.round(l/.5));for(let k=0;k<=m;k++)box(q,.025,y1-y0+.03,.03,c.un,-l/2+k*l/m,(y0+y1)/2,0);}

// ---------------- tanks ----------------
// heavy machine gun on a remote mount
function gvRws(c,p,x,y,z,o={}){const{pt,mt,gl,hi}=c,w=grp(p,x,y,z);cyl(w,.15,.13,.18,pt,0,.09,0,'y',c.S);if(!hi){box(w,.4,.3,.5,mt,0,.33,.05);cyl(w,.03,.03,1,mt,0,.38,.8,'z',5);return w;}cbox(w,.36,.09,.34,pt,0,.2,0,.02);for(const s of[-1,1])cbox(w,.05,.26,.28,pt,s*.16,.33,.02,.01);const q=grp(w,0,.42,.05);gvMG(c,q,{len:1.0,nobox:1});cbox(w,.22,.24,.36,c.cv2,.31,.36,.0,.015);cbox(w,.19,.2,.32,pt,-.31,.42,.1,.02);box(w,.13,.12,.02,gl,-.31,.43,.265);return w;}

DETAIL.cn.tank=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb}=c;
 prism(g,[[-3.4,.52],[-3.6,.85],[-3.6,1.12],[2.7,1.12],[3.5,.92],[2.9,.48]],-1.12,1.12,pt);
 prism(g,[[-3.66,1.08],[-3.62,1.5],[1.35,1.46],[3.5,1.04],[3.52,.96]],-1.72,1.72,pt,hi?.03:0);
 gvTracks(c,{X:1.42,w:.6,wz:[2.3,1.42,.54,-.34,-1.22,-2.1],r:.335,front:[3.0,.72,.3],back:[-2.95,.74,.33],rol:[1.6,0,-1.6],kind:'hole'});
 for(const s of[-1,1]){if(lo){prism(g,[[3.2,.72],[3.2,1.36],[-3.4,1.42],[-3.4,.85]],s*1.77-.03,s*1.77+.03,pt);continue;}
  for(let i=0;i<8;i++){const z=2.75-i*.8,f=i<4;cbox(g,f?.1:.04,f?.6:.66,.78,pt,s*(1.755+(f?.05:.02)),1.08,z,.02);if(f){box(g,.012,.012,.7,dk,s*1.857,1.08,z);for(const a of[-.18,.18])for(const b of[-.25,.25])cyl(g,.02,.02,.015,mt,s*1.86,1.08+a,z+b,'x',5);}}
  cbox(g,.62,.04,.62,pt,s*1.42,1.1,3.42,.012).rotation.x=.2;box(g,.6,.3,.025,rb,s*1.42,.92,3.72);box(g,.6,.4,.025,rb,s*1.42,.9,-3.6);
  gvBox(c,g,.42,.2,1.3,s*1.48,1.58,-1.9,s);gvBox(c,g,.42,.2,1.0,s*1.48,1.58,-.6,s);}
 gvBig(c,g,2.3,.12,1.55,pt,0,1.54,-2.75);cbox(g,.62,.03,.5,tm,1.3,1.70,-2.0,.005);
 if(hi){const f=gvOn(g,[3.5,1.04],[1.35,1.46]);// front plate faced with armour blocks in a V
  for(const s of[-1,1])for(let r=0;r<3;r++)for(let k=0;k<2;k++)cbox(f,.62,.46,.06,pt,s*(.36+k*.66),-.62+r*.5,.03,.015).rotation.z=s*.12;
  cbox(f,.6,.36,.07,pt,0,.95,.03,.02);for(const x of[-.18,.18])gvPeri(c,g,x,1.47,1.25);
  for(const s of[-1,1]){const l=grp(g,s*1.42,1.2,3.0);gvLamp(c,l,-.1,.06,.1,.07,1);gvLamp(c,l,.12,.06,.1,.05);gvHook(c,g,s*.62,.8,3.3);gvHook(c,g,s*.62,.85,-3.55);gvTail(c,g,s*1.55,1.32,-3.68);gvLouv(c,g,s*.58,1.61,-3.05,.95,.8,9);cbox(g,.95,.04,.55,pt,s*.55,1.61,-2.3,.012);}
  gvCable(c,g,1.12,1.53,-.9,2.2);gvCable(c,g,-1.12,1.53,-.9,2.2);const b=gvBack(g,0,1.3,-3.65);gvGrille(c,b,-.75,0,.02,1.1,.28,5);gvGrille(c,b,.75,0,.02,1.1,.28,5);gvRoll(c,g,0,.98,-3.78,.12,2.3,c.wd);
  for(const s of[-1,1])cyl(g,.2,.2,.75,pt,s*.9,1.36,-3.9,'x',14);}
 // turret: arrow-shaped front armour, long bustle, grenade launchers
 const tu=grp(g,0,1.5,.05);cyl(tu,1.08,1.08,.1,mt,0,.03,0,'y',lo?10:26);const R=.8;
 const A=[[.5,.1,1.35],[1.42,.1,.95],[1.6,.1,.4],[1.6,.1,-1.1],[1.3,.1,-2.05]],B=[[.5,.7,1.15],[1.2,.74,.8],[1.36,R,.3],[1.36,R,-1.1],[1.15,R,-2.0]];gvShell(tu,[A,B],pt);
 for(const s of[-1,1]){loft(tu,[[[.46,.14,1.3],[.52,.2,2.0],[1.68,.2,.62],[1.55,.14,.1]],[[.46,.42,1.3],[.5,.42,2.22],[1.78,.44,.75],[1.6,.44,.1]],[[.46,.76,1.05],[.52,.66,1.85],[1.6,.7,.52],[1.36,.8,.05]]].map(r=>r.map(q=>[s*q[0],q[1],q[2]])),pt);
  if(hi)for(const k of[.33,.66]){const X=.5+1.12*k,Z=1.92-1.36*k,q=box(tu,.02,.02,.5,dk,s*(X-.06),.73,Z-.25);q.rotation.x=.1;}
  cbox(tu,.03,.26,.75,tm,s*1.56,.46,-1.25,.005).rotation.z=s*.33;gvSmoke(c,tu,s*1.6,.5,-.45,s*1.05,.35,3,2);
  if(hi){gvBox(c,tu,.14,.3,.5,s*1.56,.45,-.12,s);cyl(tu,.013,.013,1.1,mt,s*1.5,.74,-1.35,'z',5);gvAer(c,tu,s*1.0,R,-1.85);const e=new THREE.Mesh(new THREE.TorusGeometry(.055,.016,5,8),st);e.position.set(s*1.1,R+.02,.35);tu.add(e);}}
 cbox(tu,1.2,.03,.45,tm,0,R+.02,-1.72,.005);gvRack(c,tu,0,.18,-2.05,2.4,.55,.62);if(hi)cbox(tu,.9,.09,.02,tm,0,.5,-2.7,.004);
 gvHatch(c,tu,-.58,R,-.35,.31,8,.14);gvHatch(c,tu,.6,R,-.3,.29,3,.07);
 // sights: gunner's box, commander's independent sight, laser beacon
 gvBig(c,tu,.55,.36,.62,pt,-.62,R+.15,.55);cyl(tu,.2,.2,.42,pt,.52,R+.2,.42,'y',c.S);gvBig(c,tu,.36,.3,.36,pt,0,R+.15,-1.1,.04);
 if(hi){box(tu,.4,.2,.02,gl,-.62,R+.18,.865);cbox(tu,.6,.03,.16,pt,-.62,R+.34,.9,.01);cbox(tu,.3,.26,.06,pt,.52,R+.25,.6,.02);box(tu,.21,.17,.02,gl,.52,R+.25,.636);cyl(tu,.21,.13,.05,pt,.52,R+.435,.42);box(tu,.24,.16,.02,gl,0,R+.17,-.915);for(const e of[-1,1])cbox(tu,.06,.12,.12,mt,e*.24,R+.1,-1.1,.01);box(tu,2.5,.01,.02,dk,0,R+.004,-1.45);cyl(tu,.02,.02,.45,mt,.75,R+.22,-1.75,'y',6);cyl(tu,.05,.05,.08,mt,.75,R+.48,-1.75,'y',8);}
 {const w=grp(tu,-.58,R+.36,-.1);if(hi)cyl(w,.03,.03,.24,mt,0,-.12,0,'y',8);gvMG(c,w,{len:1.15});}
 const pv=grp(tu,0,.42,1.3);{const e=(z,w,h)=>[[w,-h,z],[w,h,z],[-w,h,z],[-w,-h,z]];loft(pv,[e(0,.42,.27),e(.5,.4,.25),e(.85,.24,.18)],pt);}
 gvBar(c,pv,[[.8,2.2,.13,.12],[2.2,2.8,.165],[2.8,5.35,.115,.1]],pt);if(hi){gvBar(c,pv,[[2.12,2.2,.125,.165],[2.8,2.9,.165,.115],[5.27,5.39,.112]],pt);for(const z of[1.3,1.75,3.3,3.9,4.5])gvBar(c,pv,[[z,z+.03,z<2?.137:.122]],mt);cyl(pv,.062,.062,.012,dk,0,0,5.392,'z',14);cbox(pv,.07,.06,.14,mt,0,.13,5.25,.01);cyl(pv,.04,.04,.04,dk,-.28,.05,.72,"z",8);}
 const a=mz(pv,0,0,5.45);return{g:c.root,turret:tu,pivot:pv,mz:[a,mz(pv,-.28,.05,.85),a],maxE:.3};};

DETAIL.ru.tank=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb}=c;
 prism(g,[[-3.2,.5],[-3.42,.8],[-3.42,1.08],[2.6,1.08],[3.38,.86],[2.8,.46]],-1.08,1.08,pt);
 prism(g,[[-3.45,1.02],[-3.4,1.4],[1.2,1.38],[3.4,.96],[3.42,.88]],-1.68,1.68,pt,hi?.03:0);
 gvTracks(c,{X:1.4,w:.58,wz:[2.22,1.36,.5,-.34,-1.16,-1.98],r:.355,front:[2.92,.72,.27],back:[-2.82,.74,.32],rol:[1.5,0,-1.5],kind:'disc'});
 for(const s of[-1,1]){if(lo){prism(g,[[2.95,.62],[2.95,1.32],[-2.9,1.36],[-2.9,.72]],s*1.74-.04,s*1.74+.04,pt);gvCage(c,g,[s*1.76,-2.3],[s*1.76,-3.35],.72,1.36);continue;}
  // side armour: soft blocks in front, rubber skirt, cage over the engine
  for(let i=0;i<4;i++){const z=2.5-i*.98;cbox(g,.13,.66,.95,pt,s*1.76,1.0,z,.03);for(const a of[-.16,.12])box(g,.012,.012,.86,dk,s*1.827,1.0+a,z);for(const b of[-.36,.36])box(g,.02,.5,.04,c.cv2,s*1.828,1.0,z+b);}
  cbox(g,.04,.58,.95,rb,s*1.72,1.02,-1.42,.01);gvCage(c,g,[s*1.8,-1.95],[s*1.8,-3.4],.7,1.4,7);for(const z of[-2.1,-3.2])box(g,.12,.04,.05,mt,s*1.75,1.3,z);
  cbox(g,.6,.035,.6,pt,s*1.4,1.02,3.3,.012).rotation.x=.24;box(g,.58,.32,.025,rb,s*1.4,.82,3.58);box(g,.58,.36,.025,rb,s*1.4,.84,-3.42);gvBox(c,g,.44,.22,1.15,s*1.44,1.5,-.9,s);gvBox(c,g,.44,.22,1.15,s*1.44,1.5,-2.15,s);}
 gvBig(c,g,2.1,.1,1.5,pt,0,1.43,-2.6);cbox(g,.62,.03,.5,tm,1.4,1.63,-2.15,.005);
 if(hi){const f=gvOn(g,[3.4,.96],[1.2,1.38]);for(let r=0;r<3;r++)for(let k=0;k<4;k++)cbox(f,.6,.5,.09,pt,(k-1.5)*.64,-.66+r*.54,.04,.022);
  cbox(f,.55,.3,.07,pt,0,.98,.03,.02);gvPeri(c,g,0,1.4,1.12);cbox(g,2.0,.24,.05,pt,0,.72,3.16,.012).rotation.x=.75;
  for(const s of[-1,1]){const l=grp(g,s*1.4,1.1,2.85);gvLamp(c,l,0,.08,.1,.075,1);gvHook(c,g,s*.7,.72,3.12);gvHook(c,g,s*.7,.82,-3.38);gvTail(c,g,s*1.5,1.24,-3.47);gvLouv(c,g,s*.52,1.49,-3.0,.9,.62,8);cbox(g,.9,.035,.6,pt,s*.5,1.485,-2.3,.012);}
  gvRoll(c,g,0,1.2,-3.6,.13,2.7,c.wd);cyl(g,.11,.11,2.0,pt,0,.92,-3.55,'x',12);gvCable(c,g,1.1,1.42,-.4,2);gvCable(c,g,-1.1,1.42,-.4,2);}
 // turret: low and round, wedge blocks of reactive armour, armoured bustle behind
 const tu=grp(g,0,1.4,.2);cyl(tu,1.05,1.05,.1,mt,0,.03,0,'y',lo?10:26);const R=.72;
 gvShell(tu,[[[.5,.08,1.3],[1.05,.08,1.05],[1.42,.08,.45],[1.42,.08,-.55],[1.0,.08,-1.35]],[[.48,.46,1.2],[1.0,.5,.95],[1.36,.52,.4],[1.36,.52,-.55],[.98,.52,-1.32]],[[.4,.66,.85],[.8,R,.6],[1.02,R,.2],[1.02,R,-.55],[.8,R,-1.25]]],pt);
 for(const s of[-1,1]){// two rows of wedges fanned around the front
  const W=[[.72,1.42,.18],[1.2,1.12,.55],[1.52,.62,.95]];for(const[x,z,a]of W){const q=grp(tu,s*x,.3,z);q.rotation.y=s*a;loft(q,[[[-.27,-.2,-.25],[.27,-.2,-.25],[.27,-.2,.1],[-.27,-.2,.1]],[[-.27,.02,-.3],[.27,.02,-.3],[.27,.02,.42],[-.27,.02,.42]],[[-.25,.34,-.5],[.25,.34,-.5],[.25,.3,-.22],[-.25,.3,-.22]]],pt);if(hi)box(q,.5,.012,.02,dk,0,.2,.12);}
  gvBig(c,tu,.24,.42,.95,pt,s*1.42,.34,-.12,.03);cbox(tu,.03,.26,.8,tm,s*1.42,.36,-1.98,.005);gvSmoke(c,tu,s*1.5,.42,-.78,s*.75,.4,3,2);
  gvBig(c,tu,.26,.4,.7,pt,s*1.28,.3,-1.15,.03);if(hi){box(tu,.012,.012,.85,dk,s*1.545,.4,-.12);gvAer(c,tu,s*1.1,.6,-2.35,2.2);gvCage(c,tu,[s*1.62,-1.5],[s*1.62,-2.6],.02,.6,5);}}
 gvBig(c,tu,2.76,.56,1.15,pt,0,.34,-1.95,.05);cbox(tu,1.2,.03,.45,tm,0,.635,-2.0,.005);gvCage(c,tu,[-1.6,-2.72],[1.6,-2.72],-.05,.62,6);
 if(hi){cbox(tu,.9,.09,.02,tm,0,.3,-2.76,.004);for(const x of[-.7,.7])cbox(tu,1.1,.03,.9,pt,x*1.05,.63,-1.95,.01);for(const s of[-1,1])box(tu,.04,.04,.2,mt,s*1.0,.4,-2.62);}
 gvHatch(c,tu,-.52,R,-.3,.31,7,.16);gvHatch(c,tu,.55,R,-.25,.29,2,.08);
 gvBig(c,tu,.5,.34,.55,pt,.5,R+.12,.5,.03);cyl(tu,.17,.17,.34,pt,-.45,R+.16,.38,'y',c.S);
 if(hi){box(tu,.32,.18,.02,gl,.5,R+.14,.785);cbox(tu,.54,.03,.15,pt,.5,R+.3,.82,.01);cbox(tu,.28,.24,.05,pt,-.45,R+.24,.53,.02);box(tu,.19,.15,.02,gl,-.45,R+.24,.562);cyl(tu,.18,.12,.04,pt,-.45,R+.35,.38);cyl(tu,.02,.02,.5,mt,.2,R+.22,-1.15,'y',6);cyl(tu,.05,.05,.08,mt,.2,R+.5,-1.15,'y',8);gvPeri(c,tu,.55,R+.06,.12);}
 gvRws(c,tu,-.52,R+.2,-.55);
 const pv=grp(tu,0,.34,1.12);{const e=(z,w,h)=>[[w,-h,z],[w,h,z],[-w,h,z],[-w,-h,z]];loft(pv,[e(0,.4,.24),e(.42,.36,.22),e(.7,.2,.17)],pt);}
 gvBar(c,pv,[[.6,2.9,.125,.12],[2.9,3.5,.165],[3.5,5.4,.11,.1]],pt);if(hi){gvBar(c,pv,[[2.82,2.9,.12,.165],[3.5,3.6,.165,.11],[5.32,5.44,.112]],pt);for(const z of[1.1,1.7,2.3,4.0,4.6])gvBar(c,pv,[[z,z+.03,z<2.8?.135:.118]],mt);cyl(pv,.062,.062,.012,dk,0,0,5.442,'z',14);cyl(pv,.04,.04,.04,dk,-.26,.04,.6,'z',8);cbox(pv,.07,.06,.14,mt,0,.13,5.3,.01);}
 const a=mz(pv,0,0,5.5);return{g:c.root,turret:tu,pivot:pv,mz:[a,mz(pv,-.26,.04,.75),a],maxE:.3};};
// smooth cast turret: rings [y,halfWidth,halfLength,centreZ,squareness?] from bottom to top
function gvDome(c,p,L,m){const M=tube(p,L.map(q=>[q[0],q[1],q[2],-(q[3]||0),0,q[4]||2]),m,c.lo?10:28);M.rotation.x=-Math.PI/2;return M;}
// end of a howitzer barrel, r = barrel radius, z = where the brake starts
function gvBrake(c,p,z,r,kind){const{pt,mt,dk,hi}=c;if(!hi){cyl(p,r*1.7,r*1.7,.6,pt,0,0,z+.3,'z',6);return z+.62;}
 if(kind==='pepper'){cyl(p,r*1.15,r*1.45,.1,pt,0,0,z+.05,'z',18);cyl(p,r*1.45,r*1.45,.85,pt,0,0,z+.52,'z',18);for(let k=0;k<6;k++)for(const s of[-1,1])box(p,.02,r*1.5,.05,dk,s*r*1.44,0,z+.2+k*.125);cyl(p,r*.8,r*.8,.01,dk,0,0,z+.951,'z',14);return z+.97;}
 if(kind==='double'){cyl(p,r*1.1,r*1.1,.6,pt,0,0,z+.3,'z',14);for(const e of[.12,.42]){cbox(p,r*4.2,r*2.3,.12,pt,0,0,z+e,.03);for(const s of[-1,1])cbox(p,r*.5,r*2.1,.2,pt,s*r*1.9,0,z+e-.06,.015);}cyl(p,r*.8,r*.8,.01,dk,0,0,z+.602,'z',14);return z+.63;}
 cyl(p,r*1.1,r*1.75,.12,pt,0,0,z+.06,'z',18);cyl(p,r*1.75,r*1.75,.52,pt,0,0,z+.38,'z',18);for(const s of[-1,1])for(const e of[.26,.48])box(p,.03,r*2.1,.13,dk,s*r*1.72,0,z+e);cyl(p,r*1.75,r*1.4,.08,pt,0,0,z+.68,'z',18);cyl(p,r*.8,r*.8,.01,dk,0,0,z+.722,'z',14);return z+.74;}
const gvQuad=(z,w,h,y=0)=>[[w,y-h,z],[w,y+h,z],[-w,y+h,z],[-w,y-h,z]];

// ---------------- self-propelled guns ----------------
function gvSpg(t,lo,o){const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb}=c,{F,B,nose,top,hw,tw,X}=o; // F/B front and back end, nose = z where the front plate meets the roof, top = roof height
 prism(g,[[B+.2,.5],[B,.8],[B,1.12],[F-.4,1.12],[F-.02,.95],[F-.5,.46]],-(X-tw/2-.03),X-tw/2-.03,pt);
 prism(g,[[B,1.08],[B+.02,top],[nose,top],[F,o.lip||1.12],[F,1.02]],-hw,hw,pt,hi?.03:0);gvTracks(c,Object.assign({X,w:tw},o.tr));
 cbox(g,.62,.03,.5,tm,-hw+.42,top+.018,nose-.35,.005);
 for(const s of[-1,1]){if(o.skirt){const[a,b,y0,y1]=o.skirt;if(lo)prism(g,[[a,y0],[a,y1],[b,y1],[b,y0]],s*(hw+.03)-.02,s*(hw+.03)+.02,pt);else{const n=Math.round((a-b)/1.05);for(let k=0;k<n;k++)cbox(g,.045,y1-y0,(a-b)/n-.03,pt,s*(hw+.025),(y0+y1)/2,a-(k+.5)*(a-b)/n,.012);}}
  if(!hi)continue;box(g,tw,.28,.025,rb,s*X,.93,F+.05);box(g,tw,.34,.025,rb,s*X,.9,B-.03);cbox(g,tw+.04,.035,.3,pt,s*X,1.08,F-.03,.01);gvHook(c,g,s*.6,.76,F-.2);gvHook(c,g,s*.6,.82,B+.02);gvTail(c,g,s*(hw-.2),top-.18,B-.02);gvLamp(c,g,s*(hw-.3),(o.lip||1.12)+.16,F-.06,.075,1);
  gvTools(c,g,s*(hw-.18),top+.01,nose-1.1,-s);}
 if(hi){const f=gvOn(g,[F,o.lip||1.12],[nose,top]);cbox(f,.72,.62*f.len,.045,pt,-.35,0,.02,.015);box(f,.02,f.len*.9,.012,dk,.3,0,.004);cbox(f,1.9,.05,.05,pt,0,-f.len*.38,.03,.01);
  const hx=o.driver||.75;gvHatch(c,g,hx,top,nose-.32,.28,3,.05);gvLouv(c,g,-.5,top+.012,nose-.38,.8,.6,7);
  // gun travel lock on the nose
  if(o.lock)for(const s of[-1,1]){const q=box(f,.06,.75,.06,mt,s*.16,-.12,.12);q.rotation.z=s*.3;q.rotation.x=.12;}
  const b=gvBack(g,0,(top+1.0)/2,B);cbox(b,1.0,top-1.0,.05,pt,0,.02,.02,.015);box(b,.2,.03,.04,mt,.25,.05,.06);box(b,1.04,.012,.03,dk,0,-.12,.04);for(const s of[-1,1])cbox(b,.4,.42,.2,pt,s*(hw-.42),.05,.1,.02);gvCable(c,g,hw-.42,top+.03,-.2,1.5);}
 const tu=grp(g,0,top,o.tz);cyl(tu,1.12,1.12,.12,mt,0,0,0,'y',lo?10:26);gvShell(tu,o.shell,pt);const R=o.R;
 for(const s of[-1,1]){const a=o.side;const q=gvSide(tu,s,a[0],a[1],o.panelZ);cbox(q,.85,.3,.03,tm,0,.12*0+.05,.012,.005);}
 cbox(tu,1.3,.03,.5,tm,0,R+.018,o.roofZ,.005);if(hi){const b=o.rear;cbox(tu,.9,.1,.03,tm,b[0]||0,b[1],b[2],.004);}
 const pv=grp(tu,0,o.gy,o.gz),r=o.r;loft(pv,[gvQuad(-.1,o.mw,o.mh),gvQuad(.35,o.mw*.92,o.mh*.9),gvQuad(.75,r*2.1,r*2)],pt);
 gvBar(c,pv,[[.6,o.gl*.42,r*1.35,r*1.2],[o.gl*.42,o.gl,r*1.12,r]],pt);if(o.ev){const[a,b,q]=o.ev;gvBar(c,pv,[[a,b,q]],pt);if(hi)gvBar(c,pv,[[a-.12,a,r*1.1,q],[b,b+.12,q,r*1.05]],pt);}
 if(hi){gvBar(c,pv,[[o.gl*.42-.05,o.gl*.42+.05,r*1.45]],mt);for(const s of[-1,1])cyl(pv,.055,.055,1.1,mt,s*r*1.7,r*1.5,.75,'z',8);}
 const e=gvBrake(c,pv,o.gl,r,o.brake),m=mz(pv,0,0,e+.05);if(hi)cyl(pv,.035,.035,.05,dk,-o.mw*.6,o.mh*.5,.38,'z',8);
 o.kit(c,tu,pv,R);return{g:c.root,turret:tu,pivot:pv,mz:[m,mz(pv,-o.mw*.6,o.mh*.5,.5)],maxE:o.maxE};}

DETAIL.us.spg=(t,lo)=>gvSpg(t,lo,{F:3.3,B:-3.15,nose:1.95,top:1.62,lip:1.18,hw:1.78,tw:.46,X:1.52,driver:1.0,lock:1,skirt:[2.9,-2.9,.92,1.3],
 tr:{wz:[2.05,1.3,.56,-.18,-.92,-1.66,-2.4],r:.3,front:[2.85,.72,.28],back:[-2.95,.62,.24],toothFront:1},
 tz:-.95,R:1.36,shell:[[[.62,.06,1.85],[1.35,.06,1.5],[1.7,.06,.7],[1.7,.06,-1.75],[1.55,.06,-2.2]],[[.55,1.28,1.2],[1.15,1.32,.95],[1.48,1.36,.4],[1.48,1.36,-1.75],[1.4,1.36,-2.15]]],side:[[1.7,.06],[1.48,1.36]],panelZ:-1.2,roofZ:-1.75,rear:[0,1.18,-2.2],
 gy:.62,gz:1.55,mw:.5,mh:.42,r:.115,gl:5.0,ev:[3.4,4.1,.17],brake:'m109',maxE:1.2,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,cv,cv2}=c;
  gvHatch(c,tu,-.72,R,-.1,.32,8,.16);gvHatch(c,tu,.7,R,-.2,.33,0,.05);const w=grp(tu,-.72,R+.38,.1);if(hi)cyl(w,.03,.03,.26,mt,0,-.13,0,'y',8);gvMG(c,w,{len:1.15});
  gvBig(c,tu,.42,.3,.5,pt,-.85,R+.08,.62,.03);if(hi){box(tu,.28,.16,.02,gl,-.85,R+.12,.875);}
  gvRack(c,tu,0,.3,-2.2,2.8,.7,.55);for(const s of[-1,1]){gvBox(c,tu,.2,.5,.9,s*1.72,.62,.05,s);if(hi){const q=gvSide(tu,s,[1.7,.06],[1.48,1.36],-.6);cbox(q,.62,.95,.035,pt,s>0?.1:-.1,0,.012,.012);box(q,.18,.03,.04,mt,.1,.05,.05);gvAer(c,tu,s*1.25,R,-1.95,2.4);cyl(tu,.014,.014,1.6,mt,s*1.56,1.2,-1.1,'z',5);}}
  if(hi){gvRoll(c,tu,.4,R+.12,-1.05,.13,1.1,cv);for(const x of[-.9,0,.9])box(tu,.03,.03,.5,mt,x,R+.02,-1.2);const q=cbox(pv,.8,.12,.35,pt,0,.42,.05,.03);}}});
DETAIL.cn.spg=(t,lo)=>gvSpg(t,lo,{F:3.35,B:-3.35,nose:1.7,top:1.6,lip:1.12,hw:1.7,tw:.48,X:1.42,driver:.85,lock:1,skirt:[2.95,-2.95,.86,1.4],
 tr:{wz:[2.1,1.25,.4,-.45,-1.3,-2.15],r:.33,front:[2.95,.74,.29],back:[-2.95,.66,.26],toothFront:1,kind:'hole',rol:[1.4,-1]},
 tz:-1.0,R:1.42,shell:[[[.62,.06,1.75],[1.3,.06,1.6],[1.62,.06,.9],[1.62,.06,-1.8],[1.5,.06,-2.15]],[[.6,.75,1.7],[1.25,.75,1.52],[1.6,.8,.8],[1.6,.8,-1.8],[1.48,.8,-2.15]],[[.5,1.36,.95],[1.05,1.38,.8],[1.4,1.42,.35],[1.4,1.42,-1.8],[1.3,1.42,-2.1]]],side:[[1.6,.8],[1.4,1.42]],panelZ:-1.35,roofZ:-1.65,rear:[0,.95,-2.16],
 gy:.58,gz:1.62,mw:.42,mh:.4,r:.11,gl:5.95,ev:[2.9,3.6,.175],brake:'double',maxE:1.2,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,cv2}=c;
  gvHatch(c,tu,-.65,R,-.3,.32,7,.16);gvHatch(c,tu,.7,R,-.35,.32,2,.06);const w=grp(tu,-.65,R+.38,-.05);if(hi)cyl(w,.03,.03,.26,mt,0,-.13,0,'y',8);gvMG(c,w,{len:1.1});if(hi)for(const s of[-1,1])cbox(w,.26,.3,.025,pt,s*.23,.04,.28,.008).rotation.y=s*.35;
  gvBig(c,tu,.36,.34,.4,pt,.72,R+.12,.3,.03);if(hi)box(tu,.24,.18,.02,gl,.72,R+.15,.51);for(const s of[-1,1]){gvSmoke(c,tu,s*1.42,1.02,.95,s*.5,.45,4,1);if(hi){const q=gvSide(tu,s,[1.62,.06],[1.6,.8],-.35);cbox(q,.7,.66,.035,pt,0,0,.012,.012);box(q,.2,.03,.04,mt,.12,.05,.05);gvAer(c,tu,s*1.15,R,-1.95,2.4);gvBox(c,tu,.16,.42,1.0,s*1.68,.4,-1.4,s);}}
  gvRack(c,tu,0,.1,-2.15,2.5,.6,.5);if(hi){gvBar(c,pv,[[1.0,1.9,.03]],mt);cbox(tu,.8,.05,.8,pt,0,R+.02,-1.0,.015);for(const z of[-.6,.4])box(tu,2.4,.012,.02,dk,0,R+.004,z-.4);}}});
DETAIL.ru.spg=(t,lo)=>gvSpg(t,lo,{F:3.4,B:-3.4,nose:1.45,top:1.46,lip:1.0,hw:1.68,tw:.56,X:1.4,driver:.01,skirt:[2.9,-2.9,.76,1.32],
 tr:{wz:[2.22,1.36,.5,-.34,-1.16,-1.98],r:.355,front:[2.92,.72,.27],back:[-2.85,.74,.32],rol:[1.5,0,-1.5]},
 tz:-.9,R:1.5,shell:[[[.55,.06,2.0],[1.15,.06,1.75],[1.66,.06,.7],[1.66,.06,-1.9],[1.35,.06,-2.35]],[[.52,.6,1.9],[1.1,.65,1.65],[1.62,.7,.6],[1.62,.7,-1.9],[1.35,.7,-2.35]],[[.4,1.42,.75],[.85,1.46,.55],[1.22,1.5,.1],[1.22,1.5,-1.9],[1.1,1.5,-2.25]]],side:[[1.62,.7],[1.22,1.5]],panelZ:-1.3,roofZ:-1.8,rear:[0,1.0,-2.36],
 gy:.6,gz:1.75,mw:.42,mh:.42,r:.115,gl:6.1,ev:[3.3,3.9,.17],brake:'pepper',maxE:1.2,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi}=c;
  // armoured sleeve and recoil cylinders around the thick rear part of the gun
  gvBar(c,pv,[[.5,2.1,.21,.19]],pt);if(hi){for(const y of[-.24,.24])cyl(pv,.07,.07,1.5,pt,0,y,1.1,'z',12);gvBar(c,pv,[[2.05,2.13,.21]],mt);}
  gvHatch(c,tu,-.55,R,-.5,.3,6,.12);gvHatch(c,tu,.55,R,-.6,.3,0,.05);gvRws(c,tu,-.5,R+.1,.02);gvBig(c,tu,.4,.36,.45,pt,.55,R+.12,.05,.03);if(hi){box(tu,.27,.2,.02,gl,.55,R+.16,.285);cyl(tu,.14,.14,.3,pt,0,R+.13,-1.15,'y',14);}
  for(const s of[-1,1]){gvSmoke(c,tu,s*1.5,.86,.75,s*.6,.4,4,1);if(hi){const q=gvSide(tu,s,[1.66,.06],[1.62,.7],-.3);cbox(q,.75,.58,.035,pt,0,0,.012,.012);gvBox(c,tu,.14,.44,1.3,s*1.72,.36,-1.35,s);gvAer(c,tu,s*.95,R,-2.1,2.4);box(tu,.02,.012,2.0,dk,s*.8,R+.003,-1.0);}}
  gvCage(c,tu,[-1.3,-2.75],[1.3,-2.75],.05,.75,6);if(hi)for(const s of[-1,1])for(const y of[.1,.7])box(tu,.03,.03,.42,c.un,s*1.2,y,-2.55);gvBig(c,tu,2.2,.55,.3,pt,0,.4,-2.48,.03);}});
DETAIL.us.spg_old=(t,lo)=>gvSpg(t,lo,{F:3.05,B:-3.0,nose:1.75,top:1.6,lip:1.12,hw:1.56,tw:.38,X:1.36,driver:.85,lock:1,
 tr:{wz:[1.95,1.23,.51,-.21,-.93,-1.65,-2.37],r:.3,front:[2.65,.72,.27],back:[-2.8,.6,.22],toothFront:1},
 tz:-.95,R:1.28,shell:[[[.7,.06,1.6],[1.1,.06,1.45],[1.5,.06,.8],[1.5,.06,-1.6],[1.35,.06,-1.95]],[[.6,1.2,1.05],[.95,1.24,.9],[1.28,1.28,.45],[1.28,1.28,-1.6],[1.18,1.28,-1.9]]],side:[[1.5,.06],[1.28,1.28]],panelZ:-1.1,roofZ:-1.5,rear:[0,1.05,-1.96],
 gy:.6,gz:1.35,mw:.45,mh:.36,r:.11,gl:4.45,ev:[3.2,3.85,.17],brake:'m109',maxE:1.15,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,cv}=c;
  gvHatch(c,tu,-.6,R,-.1,.33,7,.18);gvHatch(c,tu,.65,R,-.2,.32,0,.05);const w=grp(tu,-.6,R+.4,.15);if(hi)cyl(w,.03,.03,.26,mt,0,-.13,0,'y',8);gvMG(c,w,{len:1.15});
  for(const s of[-1,1]){gvBox(c,tu,.32,.62,.62,s*1.05,.55,-2.22);if(hi){const q=gvSide(tu,s,[1.5,.06],[1.28,1.28],-.35);cbox(q,.65,.9,.035,pt,0,0,.012,.012);box(q,.18,.03,.04,mt,.1,.05,.05);cyl(tu,.014,.014,1.2,mt,s*1.4,1.05,-1.1,'z',5);}}
  gvBig(c,tu,1.4,.5,.4,pt,0,.45,-2.12,.03);if(hi){gvAer(c,tu,1.0,R,-1.7,2.4);gvRoll(c,tu,0,R+.1,-1.05,.12,1.3,cv);cbox(tu,.3,.18,.3,pt,-.85,R+.05,.5,.03);box(tu,.2,.1,.02,gl,-.85,R+.07,.655);}}});
DETAIL.cn.spg_old=(t,lo)=>gvSpg(t,lo,{F:3.25,B:-3.3,nose:1.55,top:1.6,lip:1.1,hw:1.6,tw:.46,X:1.35,driver:.8,lock:1,
 tr:{wz:[2.05,1.2,.35,-.5,-1.35,-2.2],r:.33,front:[2.85,.74,.29],back:[-2.95,.64,.25],toothFront:1,kind:'hole',rol:[1.4,-.2,-1.8]},
 tz:-1.15,R:1.3,shell:[[[.65,.06,1.45],[1.05,.06,1.4],[1.42,.06,.95],[1.42,.06,-1.6],[1.2,.06,-1.75]],[[.6,1.24,1.15],[.95,1.26,1.05],[1.24,1.3,.7],[1.24,1.3,-1.55],[1.1,1.3,-1.7]]],side:[[1.42,.06],[1.24,1.3]],panelZ:-1.1,roofZ:-1.3,rear:[0,1.0,-1.74],
 gy:.55,gz:1.3,mw:.45,mh:.36,r:.105,gl:4.1,ev:[2.5,3.1,.16],brake:'double',maxE:1.15,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,cv2}=c;
  gvHatch(c,tu,-.6,R,-.15,.32,6,.2);gvHatch(c,tu,.6,R,-.2,.32,1,.06);const w=grp(tu,.6,R+.34,.1);if(hi)cyl(w,.03,.03,.26,mt,0,-.13,0,'y',8);gvMG(c,w,{len:1.05});
  for(const s of[-1,1]){if(hi){const q=gvSide(tu,s,[1.42,.06],[1.24,1.3],-.3);cbox(q,.6,.8,.035,pt,0,0,.012,.012);box(q,.18,.03,.04,mt,.1,.05,.05);for(let k=0;k<3;k++)cyl(tu,.013,.013,.3,mt,s*(1.4-k*.035),.4+k*.25,.3,'z',5);gvJerry(c,tu,s*.95,.35,-1.9);}cyl(tu,.18,.18,.8,pt,s*.62,.95-.35,-1.95,'x',c.S);}
  if(hi){cbox(tu,.3,.2,.3,pt,-.8,R+.08,.5,.03);box(tu,.2,.12,.02,gl,-.8,R+.1,.655);gvAer(c,tu,1.0,R,-1.4,2.4);gvLamp(c,tu,.9,.95,1.2,.09);}}});
DETAIL.ru.spg_old=(t,lo)=>gvSpg(t,lo,{F:3.5,B:-3.4,nose:1.75,top:1.62,lip:1.05,hw:1.6,tw:.48,X:1.35,driver:.8,
 tr:{wz:[2.2,1.38,.5,-.55,-1.4,-2.25],r:.335,front:[3.0,.74,.3],back:[-3.0,.66,.26],toothFront:1,rol:[1.6,.2,-1.0,-2.0]},
 tz:-1.05,R:1.18,shell:[[[.55,.06,1.75],[1.1,.06,1.5],[1.5,.06,.7],[1.5,.06,-1.5],[1.15,.06,-2.0]],[[.52,.5,1.75],[1.05,.5,1.45],[1.46,.55,.65],[1.46,.55,-1.5],[1.1,.55,-1.98]],[[.42,1.1,.95],[.85,1.14,.75],[1.12,1.18,.35],[1.12,1.18,-1.4],[.9,1.18,-1.8]]],side:[[1.46,.55],[1.12,1.18]],panelZ:-.95,roofZ:-1.45,rear:[0,.75,-2.05],
 gy:.5,gz:1.65,mw:.38,mh:.34,r:.105,gl:3.75,ev:[2.35,2.95,.165],brake:'double',maxE:1.15,kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,wd}=c;
  gvHatch(c,tu,-.55,R,-.35,.33,6,.24);gvHatch(c,tu,.55,R,-.4,.3,0,.05);const w=grp(tu,-.55,R+.42,-.05);if(hi)cyl(w,.03,.03,.2,mt,0,-.1,0,'y',8);gvMG(c,w,{len:.75,r:.014,nobox:!hi});if(hi)gvLamp(c,tu,-.95,R+.2,-.1,.1);
  gvBig(c,tu,.3,.24,.35,pt,.5,R+.08,.35,.03);if(hi){box(tu,.2,.14,.02,gl,.5,R+.1,.535);gvAer(c,tu,.8,R,-1.5,2.4);}for(const s of[-1,1])if(hi){const q=gvSide(tu,s,[1.5,.06],[1.46,.55],-.2);cbox(q,.7,.44,.035,pt,0,0,.012,.012);for(let k=0;k<2;k++)cyl(tu,.013,.013,.6,mt,s*(1.36-k*.08),.75+k*.15,.1,'z',5);}
  gvBig(c,tu,1.5,.4,.3,pt,0,.35,-2.08,.03);if(hi)gvRoll(c,tu,0,.68,-2.12,.1,1.5,c.cv);}});

// ---------------- Cold War tanks ----------------
DETAIL.us.tank_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb,cv,cv2}=c;
 // boat-shaped cast hull, wide fenders full of boxes
 tube(g,[[-3.3,.95,.36,1.05,0,4],[-3.1,1.05,.42,1.0,0,4],[1.7,1.05,.44,.95,0,4],[2.8,1.0,.34,.98,0,3.2],[3.25,.8,.2,1.02,0,2.8],[3.42,.5,.08,1.04,0,2.4]],pt,lo?10:24);
 prism(g,[[-3.35,1.2],[-3.35,1.52],[-1.2,1.52],[1.1,1.5],[1.3,1.2]],-1.12,1.12,pt,hi?.03:0);
 gvTracks(c,{X:1.44,w:.7,wz:[2.15,1.35,.55,-.25,-1.05,-1.85],r:.335,front:[2.95,.76,.32],back:[-2.85,.76,.3],rol:[1.5,0,-1.5]});
 for(const s of[-1,1]){gvBig(c,g,.72,.05,6.4,pt,s*1.44,1.2,-.05,.012);const q=gvBig(c,g,.72,.04,.5,pt,s*1.44,1.1,3.3,.01);q.rotation.x=.45;gvBox(c,g,.5,.3,1.5,s*1.5,1.38,-.6,s);gvBox(c,g,.5,.3,1.0,s*1.5,1.38,.8,s);gvBox(c,g,.5,.3,1.1,s*1.5,1.38,-2.2,s);
  if(hi){box(g,.68,.3,.025,rb,s*1.44,1.0,-3.28);for(const z of[1.9,.1,-1.4,-2.9]){const b=box(g,.55,.03,.04,pt,s*1.4,1.13,z);}const l=grp(g,s*.86,1.25,2.75);gvLamp(c,l,0,.08,.08,.08,1);gvLamp(c,l,-s*.2,.05,.08,.05);gvHook(c,g,s*.55,.75,3.05);gvHook(c,g,s*.55,.82,-3.25);gvTail(c,g,s*.98,1.38,-3.36);}}
 cbox(g,.5,.03,.5,tm,1.5,1.55,-2.2,.005);
 if(hi){gvHatch(c,g,0,1.41,1.75,.3,3,.06);for(const s of[-1,1])gvLouv(c,g,s*.5,1.53,-2.35,.9,1.7,13);const b=gvBack(g,0,1.2,-3.36);for(const s of[-1,1]){gvGrille(c,b,s*.48,.02,.02,.85,.52,7);}cbox(b,.1,.55,.06,pt,0,.02,.02,.01);gvTools(c,g,1.0,1.52,-.2,-1);}
 // turret: long and narrow in front, bulging sides, basket behind
 const tu=grp(g,0,1.52,.2);cyl(tu,1.1,1.1,.14,pt,0,0,0,'y',lo?10:26);const R=.86;
 gvDome(c,tu,[[.05,1.08,1.45,.05,2.3],[.28,1.36,1.85,-.1,2.3],[.5,1.3,1.8,-.15,2.3],[.7,1.08,1.6,-.25,2.4],[.82,.8,1.3,-.35,2.5],[R,.5,.95,-.4,2.5]],pt);
 for(const s of[-1,1]){loft(tu,[[[.1,.12,1.2],[.6,.12,1.0],[.6,.6,.85],[.1,.62,1.0]],[[.1,.18,1.85],[.42,.18,1.75],[.4,.55,1.55],[.1,.58,1.6]]].map(r=>r.map(q=>[s*q[0],q[1],q[2]])),pt);
  cbox(tu,.03,.26,.8,tm,s*1.295,.45,-.75,.005).rotation.set(0,s*.28,s*.24,'YXZ');gvSmoke(c,tu,s*1.32,.42,.5,s*.9,.4,3,2);if(hi){const a=cyl(tu,.013,.013,.7,mt,s*1.36,.62,-.15,'z',5);gvAer(c,tu,s*.75,.72,-1.65,2.4);}}
 cbox(tu,.95,.03,.42,tm,.25,R+.0,-1.35,.005).rotation.x=-.12;gvRack(c,tu,0,.22,-1.75,2.0,.45,.6);if(hi)cbox(tu,.8,.09,.02,tm,0,.5,-2.38,.004);
 // commander's own small turret with the .50 cal
 const cu=grp(tu,-.55,R-.06,-.15);gvDome(c,cu,[[0,.5,.55,0],[.18,.52,.58,.02],[.38,.44,.5,.02],[.46,.3,.34,0]],pt);cbox(cu,.24,.24,.35,pt,0,.24,.5,.03);if(hi){for(let k=0;k<7;k++){const a=.9+k*.75;const q=grp(cu,Math.sin(a)*.5,.2,Math.cos(a)*.54);q.rotation.y=a;box(q,.2,.09,.02,gl,0,0,.03);}cyl(cu,.24,.22,.05,pt,0,.47,-.05,'y',16);cbox(cu,.16,.12,.2,pt,.1,.42,.42,.02);}{const m=grp(cu,0,.26,.62);gvMG(c,m,{len:1.0,nobox:1});}
 gvHatch(c,tu,.55,R-.08,-.25,.29,1,.08);if(hi){for(const s of[-1,1]){const b=cyl(tu,.13,.16,.14,pt,s*.98,.68,.35,'x',12);box(tu,.02,.14,.14,gl,s*1.06,.68,.35);}const l=grp(tu,.55,R+.28,.1);cyl(l,.02,.02,.24,mt,0,-.12,0,'y',6);gvMG(c,l,{len:.65,r:.013});}
 const pv=grp(tu,0,.38,1.35);tube(pv,[[0,.6,.3,0,0,4],[.3,.58,.3,0,0,3.4],[.5,.42,.24,0,0,3],[.7,.2,.18,0]],pt,lo?8:20);
 gvBar(c,pv,[[.55,2.3,.115,.105],[2.3,2.9,.16],[2.9,4.55,.098,.092]],pt);if(hi){gvBar(c,pv,[[2.2,2.3,.105,.16],[2.9,3.0,.16,.1],[4.4,4.6,.115]],pt);for(const z of[1.0,1.6,3.4,3.9])gvBar(c,pv,[[z,z+.03,.122]],mt);cyl(pv,.055,.055,.012,dk,0,0,4.605,'z',14);cyl(pv,.035,.035,.05,dk,-.32,.03,.5,'z',8);}
 gvBig(c,pv,.56,.5,.4,pt,0,.55,.35,.05);if(hi){box(pv,.46,.4,.02,gl,0,.55,.555);for(const s of[-1,1])box(pv,.04,.3,.1,mt,s*.2,.3,.3);}
 const m=mz(pv,0,0,4.7);return{g:c.root,turret:tu,pivot:pv,mz:[m,mz(pv,-.32,.03,.6)],maxE:.35};};
// the T-54 family: Type 69-II and T-62
function gvEastHull(c,o){const{g,lo,hi,pt,tm,mt,st,dk,gl,rb}=c,{F,B}=o;
 prism(g,[[B+.25,.45],[B,.75],[B-.05,1.12],[F-.85,1.12],[F,.82],[F-.55,.45]],-1.02,1.02,pt);prism(g,[[B-.05,1.05],[B-.02,1.34],[o.nose,1.34],[F-.02,.86],[F-.1,.8]],-1.05,1.05,pt,hi?.02:0);
 gvTracks(c,{X:1.34,w:.56,wz:o.wz,r:.4,front:[F-.42,.74,.29],back:[B+.42,.72,.31],kind:'star'});
 for(const s of[-1,1]){gvBig(c,g,.62,.04,F-B-.5,pt,s*1.35,1.16,(F+B)/2,.01);const q=gvBig(c,g,.62,.04,.42,pt,s*1.35,1.06,F-.12,.01);q.rotation.x=.55;
  if(hi)box(g,.6,.24,.025,rb,s*1.35,.98,B+.18);if(o.skirt){if(lo)box(g,.03,.42,F-B-.9,pt,s*1.66,.96,(F+B)/2);else for(let k=0;k<5;k++)cbox(g,.03,.42,(F-B-.9)/5-.03,k===4?rb:pt,s*1.665,.96,F-.45-(k+.5)*(F-B-.9)/5,.008);}
  // fuel cells on the right, tool boxes on the left
  for(let k=0;k<3;k++)gvBox(c,g,.48,.18,s<0?1.2:1.0,s*1.36,1.27,F-1.75-k*1.4,s);gvCable(c,g,s*1.08,1.36,-.6,2.2);
  if(hi){gvHook(c,g,s*.55,.68,F-.12);gvHook(c,g,s*.55,.8,B-.02);gvTail(c,g,s*1.4,1.24,B+.3);cbox(g,.03,.1,.9,mt,s*1.64,1.2,-.2,.01);}
  if(o.drums){const z=B-.32;cyl(g,.27,.27,.95,pt,s*.55,1.32,z,'x',lo?8:18);if(hi)for(const e of[-.36,0,.36])cyl(g,.28,.28,.03,mt,s*.55+e,1.32,z,'x',18);box(g,.05,.05,.5,mt,s*.55,1.05,z+.05);}}
 cbox(g,.42,.03,.8,tm,1.36,1.375,F-3.1,.005);
 if(hi){const f=gvOn(g,[F-.02,.86],[o.nose,1.34]);cbox(f,1.9,.05,.05,pt,0,-.1,.05,.01);for(const s of[-1,1]){const e=box(f,.95,.09,.03,pt,s*.42,-.16,.05);e.rotation.z=-s*.25;}const l=grp(g,-.72,1.18,F-.75);gvLamp(c,l,-.1,.06,.06,.08,1);gvLamp(c,l,.12,.06,.06,.08,1);gvHatch(c,g,.5,1.34,o.nose-.35,.27,2,.05);
  gvLouv(c,g,0,1.35,B+.55,1.7,.55,7);cbox(g,1.6,.035,.8,pt,0,1.35,B+1.35,.012);for(const s of[-1,1])box(g,.1,.03,.04,mt,s*.5,1.39,B+1.7);gvRoll(c,g,0,.98,B-.18,.1,2.1,c.wd);}}
function gvEast(t,lo,o){const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb}=c;gvEastHull(c,o);
 const tu=grp(g,0,1.34,o.tz);cyl(tu,1.02,1.02,.1,mt,0,.01,0,'y',lo?10:26);gvDome(c,tu,o.dome,pt);const R=o.R;
 for(const s of[-1,1])cbox(tu,.03,.24,.75,tm,s*(o.px),.36,-.42,.005).rotation.set(0,s*.31,s*.46,'YXZ');
 {const q=cbox(tu,.85,.03,.4,tm,0,o.ry,o.rz,.005);q.rotation.x=-o.ra;}
 const mw=o.mw||.32,pv=grp(tu,0,.36,o.gz),r=o.r;tube(pv,[[-.15,mw,.24,0,0,3],[.15,mw*.85,.2,0,0,3],[.4,.17,.16,0]],pt,lo?8:18);gvBar(c,pv,[[.2,o.ev[0],r*1.2,r*1.08],[o.ev[0],o.ev[1],r*1.6],[o.ev[1],o.gl,r*1.05,r]],pt);
 if(hi){gvBar(c,pv,[[o.ev[0]-.1,o.ev[0],r*1.08,r*1.6],[o.ev[1],o.ev[1]+.1,r*1.6,r*1.05]],pt);cyl(pv,r*.62,r*.62,.012,dk,0,0,o.gl+.002,'z',14);cyl(pv,.03,.03,.05,dk,-mw*.7,.04,.16,'z',8);}
 o.kit(c,tu,pv,R);const m=mz(pv,0,0,o.gl+.08);return{g:c.root,turret:tu,pivot:pv,mz:[m,mz(pv,-mw*.7,.04,.3)],maxE:.35};}
DETAIL.cn.tank_old=(t,lo)=>gvEast(t,lo,{F:3.12,B:-3.0,nose:1.75,wz:[2.0,1.0,.12,-.76,-1.64],tz:.45,skirt:1,R:.82,px:1.05,ry:.62,rz:-1.0,ra:.5,
 dome:[[.04,1.08,1.25,0,2.2],[.2,1.16,1.34,0,2.2],[.42,1.05,1.2,-.03,2.2],[.62,.82,.95,-.08,2.2],[.76,.52,.62,-.1],[.82,.2,.25,-.1]],gz:1.2,r:.09,ev:[4.0,4.5],gl:4.75,
 kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,rb}=c;gvHatch(c,tu,.42,R-.16,-.15,.28,5,.14);gvHatch(c,tu,-.45,R-.16,-.2,.27,1,.14);const w=grp(tu,-.45,R+.28,.05);if(hi)cyl(w,.03,.03,.3,mt,0,-.15,0,'y',8);gvMG(c,w,{len:1.1});
  gvBig(c,pv,.34,.2,.42,pt,0,.3,.25,.03);if(hi){for(const e of[-.08,.08])cyl(pv,.05,.05,.02,gl,e,.3,.465,'z',12);gvLamp(c,tu,.62,.55,1.05,.12);}
  for(const s of[-1,1]){gvSmoke(c,tu,s*1.12,.34,.35,s*.95,.4,4,1);if(hi)gvAer(c,tu,s*.6,.6,-.95,2.3);}gvRack(c,tu,0,.1,-1.18,1.7,.42,.42);gvCage(c,tu,[.85,-1.55],[1.3,-.95],.1,.5,4);gvCage(c,tu,[-.85,-1.55],[-1.3,-.95],.1,.5,4);}});
DETAIL.ru.tank_old=(t,lo)=>gvEast(t,lo,{F:3.3,B:-3.1,nose:1.85,wz:[2.15,1.32,.49,-.55,-1.62],tz:.25,drums:1,R:.86,px:1.17,ry:.7,rz:-.92,ra:.5,
 dome:[[.04,1.16,1.24,0],[.18,1.28,1.36,0],[.4,1.2,1.28,0],[.62,.95,1.02,-.03],[.78,.62,.68,-.06],[.86,.25,.28,-.06]],gz:1.22,r:.1,ev:[2.75,3.35],gl:5.2,
 kit(c,tu,pv,R){const{pt,mt,gl,dk,hi,cv}=c;gvHatch(c,tu,.45,R-.14,-.1,.29,4,.14);gvHatch(c,tu,-.48,R-.14,-.15,.28,1,.14);const w=grp(tu,-.48,R+.3,.05);if(hi)cyl(w,.03,.03,.3,mt,0,-.15,0,'y',8);gvMG(c,w,{len:1.15});
  // infrared searchlights beside the gun and on the commander's hatch
  const l=grp(pv,-.52,.32,.25);cyl(l,.2,.2,.2,pt,0,0,0,'z',c.S);if(hi){cyl(l,.17,.17,.02,c.red,0,0,.105,'z',16);box(l,.34,.06,.12,mt,.2,-.05,-.05);gvLamp(c,tu,.45,R+.12,.28,.08);
   for(const s of[-1,1]){const a=cyl(tu,.013,.013,.6,mt,s*1.2,.5,.1,'z',5);gvAer(c,tu,s*.7,.6,-.85,2.3);}gvRoll(c,tu,0,.42,-1.38,.13,1.5,cv);}}});

// ---------------- armoured carriers and air defence guns ----------------
// hull through cross sections along z: [[z,[x,y],[x,y],...],...], left half from bottom to top
const gvHullX=(p,L,m)=>loft(p,L.map(([z,...q])=>mirror(q.map(([x,y])=>[x,y,z]))),m);
// several barrels in a ring (Gatling gun)
function gvGat(c,p,x,y,z,l,n,R,r){const{gm,mt}=c;if(c.lo){cyl(p,R+r,R+r,l,gm,x,y,z+l/2,'z',6);return;}for(let k=0;k<n;k++){const a=k/n*Math.PI*2;cyl(p,r,r,l,gm,x+Math.cos(a)*R,y+Math.sin(a)*R,z+l/2,'z',8);cyl(p,r*.65,r*.65,.008,c.dk,x+Math.cos(a)*R,y+Math.sin(a)*R,z+l+.003,'z',8);}for(const k of[.12,.5,.9])cyl(p,R+r*1.15,R+r*1.15,.04,mt,x,y,z+l*k,'z',16);cyl(p,R*.5,R*.5,l*.8,gm,x,y,z+l*.4,'z',8);}
// electro-optical head
function gvEye(c,p,x,y,z,w=.4,h=.36,d=.4){gvBig(c,p,w,h,d,c.pt,x,y+h/2,z,.04);if(c.lo)return;box(p,w*.42,h*.5,.02,c.gl,x-w*.2,y+h*.52,z+d/2+.006);cyl(p,w*.14,w*.14,.03,c.gl,x+w*.24,y+h*.62,z+d/2,'z',12);cyl(p,w*.09,w*.09,.03,c.gl,x+w*.24,y+h*.28,z+d/2,'z',10);cbox(p,w+.04,.025,.12,c.pt,x,y+h+.01,z+d/2+.02,.008);}
// 8x8 armoured hull, shared by the American and Chinese carriers
function gvW8(c,o){const{g,lo,hi,pt,tm,mt,st,dk,gl,rb,un}=c,{F,B,top,nose,tw,hw,X,zs,r}=o;
 prism(g,[[B+.15,.62],[B+.1,1.15],[F-.2,1.15],[F-.1,.95],[F-.75,.55]],-.82,.82,pt);
 gvHullX(g,[[B,[1.0,1.1],[hw-.04,1.2],[tw,top-.03]],[B+.1,[1.0,1.08],[hw,1.18],[tw,top]],[nose,[1.0,1.08],[hw,1.18],[tw,top]],[F-.12,[.95,1.0],[hw-.18,1.12],[hw-.22,o.lip]],[F,[.9,1.02],[hw-.3,1.12],[hw-.3,o.lip-.06]]],pt);
 gvAxles(c,X,zs,r,.36,{bare:1});cbox(g,.55,.03,.6,tm,-.55,top+.018,o.pz===undefined?B+.7:o.pz,.005);
 for(const s of[-1,1]){const side=z=>gvSide(g,s,[hw,1.18],[tw,top],z);{const q=side(o.sz||-1.9);cbox(q,.95,.32,.03,tm,0,.02,.012,.005);}
  if(!hi)continue;for(const z of zs){cyl(g,.06,.06,.5,un,s*.75,r,z,'x',8);const a=box(g,.1,.1,.6,un,s*.86,r+.12,z+.15);a.rotation.x=.4;}
  for(const[z,w]of o.panels){const q=side(z);cbox(q,w,(top-1.18)*.78,.035,pt,0,0,.01,.012);for(const e of[-.42,.42])box(q,.04,.1,.03,mt,e*w,.18,.03);}
  const f=gvOn(g,[F-.12,o.lip],[nose,top],s*(hw-.42));gvLamp(c,g,s*(hw-.42),o.lip+.06,F-.13,.075,1);gvHook(c,g,s*.55,.85,F-.12);gvHook(c,g,s*.55,.85,B-.02);gvTail(c,g,s*(tw-.06),1.62,B-.03);box(g,.4,.3,.02,rb,s*(X),.95,B-.02);
  const m=grp(g,s*(tw+.1),top-.12,nose+.25);cyl(m,.012,.012,.4,mt,0,.15,0,'y',5);cbox(m,.16,.24,.05,mt,s*.05,.36,0,.015);
  gvCable(c,g,s*(tw-.22),top+.04,-.3,1.8);}
 if(hi){const f=gvOn(g,[F-.12,o.lip],[nose,top]);cbox(f,1.5,f.len*.42,.03,pt,0,-f.len*.18,.01,.012);box(f,.02,f.len*.9,.012,dk,-.1,0,.003);gvHatch(c,g,o.driver,top-.02,nose-.25,.27,3,.07);gvLouv(c,g,-o.driver,top+.01,nose-.45,.75,.7,8);cyl(g,.07,.07,.35,mt,-tw+.02,top+.05,nose-1.1,'z',10);
  const b=gvBack(g,0,1.45,B);cbox(b,1.4,1.0,.05,pt,0,-.02,.02,.015);box(b,.02,.9,.012,dk,.45,0,.05);for(const e of[-1,1])cbox(b,.16,.1,.08,mt,e*.6,-.46,.05,.01);cbox(b,.24,.26,.14,c.cv2,.62,.1,.1,.02);for(const e of[-.38,.38]){cbox(g,.66,.04,1.0,pt,e*1.0+.0,top+.018,B+1.55,.012);box(g,.16,.03,.04,mt,e,top+.05,B+1.2);}}}
DETAIL.us.aa=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,gm,cv2}=c;gvW8(c,{F:3.35,B:-3.25,top:1.98,nose:1.75,lip:1.3,tw:1.1,hw:1.34,X:1.13,zs:[2.2,1.0,-.75,-1.95],r:.53,driver:.55,panels:[[1.1,.9],[-.4,1.2]],sz:-2.35,pz:-2.75});
 // flat radar panels on the corners of the roof
 for(const s of[-1,1])for(const[z,a]of[[1.45,.6],[-2.95,2.5]]){const q=grp(g,s*.98,2.2,z);q.rotation.set(-.2,s*a,0,'YXZ');gvBig(c,q,.42,.42,.1,mt,0,0,0,.02);if(hi){cbox(q,.36,.36,.02,dk,0,0,.055,.01);box(q,.06,.24,.06,mt,0,-.24,-.03);}}
 const tu=grp(g,0,1.98,.25);cyl(tu,.78,.82,.14,pt,0,.06,0,'y',lo?10:26);gvShell(tu,[[[.4,.12,.62],[.55,.12,.4],[.55,.12,-.6],[.3,.12,-.85]],[[.34,.5,.42],[.44,.5,.3],[.44,.5,-.5],[.26,.5,-.72]]],pt);
 for(const s of[-1,1]){gvBig(c,tu,.12,.62,.42,pt,s*.44,.62,0,.03);gvSmoke(c,tu,s*.62,.25,.35,s*.5,.45,2,2);}cbox(tu,.5,.03,.35,tm,0,.52,-.45,.005);{const b=cbox(tu,.42,.12,.02,tm,0,.34,-.8,.004);b.rotation.x=.55;}
 gvEye(c,tu,-.2,.92,-.12,.34,.3,.34);if(hi)gvAer(c,tu,.2,.5,-.62,1.9);cyl(tu,.06,.06,.42,mt,-.2,.75,-.12,'y',lo?5:10);
 // pivot: 30 mm gun in the middle, four Stingers on the left, two Hellfires on the right
 const pv=grp(tu,0,.78,0);cyl(pv,.11,.11,1.7,mt,0,0,0,'x',lo?6:12);gvBig(c,pv,.3,.3,.9,pt,0,-.02,.15,.03);gvBar(c,pv,[[.55,1.0,.062],[1.0,1.95,.034]],gm);if(hi){gvBar(c,pv,[[1.95,2.12,.052],[.95,1.02,.05,.034]],gm);cyl(pv,.022,.022,.01,dk,0,0,2.123,'z',10);cyl(pv,.02,.02,.6,gm,-.2,.1,.75,'z',8);}
 gvBig(c,pv,.46,.46,1.5,pt,1.02,.02,.12,.03);gvBig(c,pv,.44,.3,1.65,cv2,-1.0,-.02,.1,.03);
 if(hi){for(const a of[-.11,.11])for(const b of[-.11,.11]){cyl(pv,.085,.085,.02,dk,1.02+a,.02+b,.875,'z',14);cyl(pv,.05,.02,.05,c.cv,1.02+a,.02+b,.885,'z',10);}cbox(pv,.48,.02,.5,mt,1.02,.26,-.1,.005);for(const a of[-.11,.11]){cyl(pv,.09,.09,.02,dk,-1.0+a,-.02,.93,'z',14);cyl(pv,.075,.03,.07,gl,-1.0+a,-.02,.95,'z',12);}for(const s of[-1,1])cbox(pv,.12,.2,.3,mt,s*.78,0,0,.02);}
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,1.02,.02,1.0),mz(pv,0,0,2.2)],maxE:1.3};};
DETAIL.cn.aa=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,gm,cv2}=c;gvW8(c,{F:3.4,B:-3.3,top:2.05,nose:1.35,lip:1.22,tw:1.24,hw:1.36,X:1.13,zs:[2.3,1.05,-.75,-2.0],r:.55,driver:.6,panels:[[.7,1.0],[-.6,1.2]],sz:-2.4,pz:-2.7});
 const tu=grp(g,0,2.05,-.1);cyl(tu,.95,1.0,.12,mt,0,.05,0,'y',lo?10:26);gvShell(tu,[[[.35,.1,1.15],[.8,.1,.85],[1.0,.1,.2],[1.0,.1,-1.0],[.75,.1,-1.3]],[[.3,.68,.85],[.62,.7,.65],[.78,.72,.15],[.78,.72,-.95],[.6,.72,-1.2]]],pt);
 for(const s of[-1,1]){cbox(tu,.03,.26,.6,tm,s*.9,.42,-.62,.005).rotation.z=s*.34;gvSmoke(c,tu,s*.86,.32,.58,s*.7,.4,3,1);}cbox(tu,.7,.03,.4,tm,0,.74,-.35,.005);
 // search radar on a column behind, tracking radar and sight in front
 cyl(tu,.12,.1,.5,mt,0,.95,-.9,'y',lo?6:14);const dish=grp(tu,0,1.35,-.9);{const q=grp(dish,0,0,0);q.rotation.x=-.12;gvBig(c,q,1.3,.5,.14,pt,0,0,0,.03);if(hi){cbox(q,1.2,.42,.02,c.cv,0,0,.08,.01);for(let k=1;k<6;k++)box(q,.012,.42,.012,dk,-.6+k*.2,0,.092);cbox(q,.5,.2,.12,mt,0,0,-.12,.02);}}
 {const q=cbox(tu,.5,.09,.02,tm,0,.45,-1.29,.004);q.rotation.x=.2;}gvEye(c,tu,.38,.72,.3,.42,.34,.4);if(hi){const q=grp(tu,-.35,.95,.35);cyl(q,.26,.2,.12,pt,0,0,0,'z',18);cyl(q,.24,.24,.01,c.cv,0,0,.066,'z',18);box(q,.1,.3,.1,mt,0,-.2,-.05);gvAer(c,tu,-.62,.72,-1.2,2);gvHatch(c,tu,-.35,.71,-.3,.25,3,.06);}
 const pv=grp(tu,0,.45,.35);cyl(pv,.12,.12,2.4,mt,0,0,0,'x',lo?6:12);
 // six-barrelled 25 mm gun on the right of the turret front, four missiles on its left side
 gvBig(c,pv,.42,.4,.9,pt,0,0,.45,.04);gvGat(c,pv,0,0,.85,1.35,6,.075,.026);if(hi)cyl(pv,.13,.13,.2,mt,0,0,.92,'z',16);
 for(const s of[-1,1]){gvBig(c,pv,.14,.36,.5,pt,s*1.02,.02,0,.02);for(const e of[-.11,.11]){cyl(pv,.09,.09,1.55,cv2,s*1.2,.05+e,.18,'z',lo?6:16);if(hi){cyl(pv,.1,.1,.06,pt,s*1.2,.05+e,.93,'z',16);cyl(pv,.075,.075,.01,dk,s*1.2,.05+e,.962,'z',14);cyl(pv,.1,.1,.06,pt,s*1.2,.05+e,-.55,'z',16);}}if(hi)for(const z of[-.2,.5])cbox(pv,.03,.46,.06,mt,s*1.2,.05,z,.005);}
 return{g:c.root,dish,turret:tu,pivot:pv,mz:[mz(pv,1.2,.05,1.05),mz(pv,0,0,2.3)],maxE:1.3};};

// M113 family
function gvM113(c,o={}){const{g,lo,hi,pt,tm,mt,st,dk,gl,rb}=c,B=-2.45,F=2.35,T=1.86;
 prism(g,[[B+.15,.42],[B,.8],[B,1.1],[F-.1,1.1],[F,.85],[F-.5,.42]],-.92,.92,pt);prism(g,[[B,1.0],[B,T],[1.55,T],[F,1.12],[F+.02,1.0]],-1.34,1.34,pt,hi?.025:0);
 gvTracks(c,{X:1.13,w:.38,wz:[1.62,.95,.28,-.39,-1.06],r:.3,front:[2.1,.62,.24],back:[-1.75,.56,.24],toothFront:1,step:.15});
 for(const s of[-1,1]){if(lo)box(g,.02,.3,4.2,rb,s*1.345,.98,-.05);else{cbox(g,.02,.32,4.3,rb,s*1.35,.98,-.05,.005);for(let k=0;k<7;k++)box(g,.02,.04,.06,mt,s*1.365,1.1,-1.95+k*.63);cbox(g,.34,.03,.3,pt,s*1.13,1.02,F+.1,.008);}
  cbox(g,.03,.34,.95,tm,s*1.35,1.5,-1.2,.005);if(!hi)continue;gvLamp(c,g,s*1.08,1.22,F-.02,.075,1);gvHook(c,g,s*.5,.66,F-.18);gvHook(c,g,s*.5,.72,B-.02);gvTail(c,g,s*1.2,1.6,B-.02);gvCable(c,g,s*1.2,T+.03,-.6,1.6);
  for(let k=0;k<2;k++)cyl(g,.013,.013,.5,mt,s*1.36,1.68,.75-k*.8,'z',5);}
 if(hi){const f=gvOn(g,[F,1.12],[1.55,T]);cbox(f,2.3,f.len*.62,.05,pt,0,-.06,.02,.015);for(const x of[-.7,0,.7])box(f,.04,f.len*.62,.03,pt,x,-.06,.055);for(const s of[-1,1])box(f,.06,.1,.06,mt,s*.9,-.36,.06);gvHatch(c,g,.62,T,1.2,.27,4,.06);gvLouv(c,g,-.6,T+.01,1.1,.75,.6,7);gvLouv(c,g,-.6,T+.01,.4,.75,.4,5);
  const b=gvBack(g,0,1.2,B);cbox(b,2.0,1.15,.05,pt,0,-.02,.02,.015);cbox(b,.62,.95,.04,pt,.45,0,.055,.015);box(b,.16,.03,.04,mt,.62,.05,.09);for(const e of[-1,1])cbox(b,.2,.1,.08,mt,e*.75,-.58,.05,.01);for(const e of[-1,1]){gvBox(c,g,.42,.5,.22,e*1.1,1.4,B-.12);}}
 cbox(g,.6,.03,.6,tm,o.px===undefined?.85:o.px,T+.018,-1.95,.005);cbox(g,.7,.12,.03,tm,0,1.72,B-.02,.004);return T;}
DETAIL.us.hmv_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,mt,gl}=c,T=gvM113(c);if(hi){cbox(g,1.35,.04,1.05,pt,0,T+.02,-1.25,.015);for(const e of[-.3,.3])box(g,.25,.03,.04,mt,e,T+.05,-1.7);cyl(g,.14,.14,.16,pt,-.75,T+.08,-1.0,'y',14);gvJerry(c,g,-1.0,T,-2.2);gvRoll(c,g,.0,T+.12,-2.15,.1,1.0,c.cv);gvAer(c,g,-1.15,T,-.3,2.6);}
 const tu=grp(g,0,T,.2);gvHatch(c,tu,0,0,0,.36,5,.18);cyl(tu,.05,.05,.3,mt,0,.32,.38,'y',lo?5:10);if(hi)box(tu,.12,.05,.3,mt,0,.22,.32);
 const pv=grp(tu,0,.46,.38);gvMG(c,pv,{len:1.15});for(const s of[-1,1]){const q=gvBig(c,pv,.42,.46,.03,pt,s*.3,.06,.24,.008);q.rotation.y=s*.4;}return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.5)],maxE:.9};};
DETAIL.us.aa_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,gm,cv2}=c,T=gvM113(c,{px:.9});if(hi)gvAer(c,g,-1.15,T,.4,2.6);
 const tu=grp(g,0,T,-.45);cyl(tu,1.0,1.02,.14,mt,0,.06,0,'y',lo?10:26);
 // open tub: armour ring with an opening in front, seat and sight inside
 for(const s of[-1,1]){const a=[[.42,.85],[.86,.45],[.95,-.2],[.72,-.78],[.02,-.92]];for(let k=0;k<4;k++){const[x0,z0]=a[k],[x1,z1]=a[k+1],l=Math.hypot(x1-x0,z1-z0),q=grp(tu,s*(x0+x1)/2,.42,(z0+z1)/2);q.rotation.y=s*Math.atan2(-(z1-z0),x1-x0);gvBig(c,q,l+.02,.62,.05,pt,0,0,0,.012);}cbox(tu,.03,.24,.45,tm,s*.96,.45,.12,.005).rotation.y=s*.12;}
 cbox(tu,.5,.12,.03,tm,0,.55,-.93,.004);gvBig(c,tu,.5,.12,.5,cv2,0,.3,-.55,.03);if(hi){cbox(tu,.46,.5,.08,cv2,0,.55,-.78,.03);cyl(tu,.28,.28,.5,cv2,.52,.42,-.3,'z',18);}
 // small radar dish on the right
 {const q=grp(tu,-.82,.9,.35);cyl(q,.33,.12,.16,pt,0,.05,0,'z',c.S).rotation.x=-Math.PI/2;if(hi){cyl(q,.31,.31,.01,c.cv,0,.05,.085,'z',18);cyl(q,.03,.03,.22,mt,0,.05,.18,'z',8);}box(q,.12,.5,.12,mt,0,-.3,-.05);}
 const pv=grp(tu,0,.62,.3);gvBig(c,pv,.42,.38,.7,pt,0,0,-.05,.04);cyl(pv,.17,.17,.4,gm,0,0,.45,'z',lo?8:18);gvGat(c,pv,0,0,.6,1.35,6,.085,.024);if(hi){cyl(pv,.09,.09,1.7,mt,0,0,0,'x',12);cbox(pv,.16,.2,.24,pt,.28,.34,-.1,.02);box(pv,.12,.12,.02,gl,.28,.36,.03);}else cyl(pv,.09,.09,1.7,mt,0,0,0,'x',6);
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,0,2.05)],maxE:1.4};};
DETAIL.cn.hmv_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb}=c,B=-2.6,F=2.6,T=1.62;
 prism(g,[[B+.2,.42],[B,.85],[B,1.05],[F-.4,1.05],[F-.05,.8],[F-.6,.42]],-1.0,1.0,pt);prism(g,[[B,.98],[B+.12,T],[1.0,T],[F,.92],[F,.82]],-1.42,1.42,pt,hi?.03:0);
 gvTracks(c,{X:1.2,w:.4,wz:[1.6,.6,-.4,-1.4],r:.36,front:[2.2,.62,.25],back:[-2.15,.58,.25],toothFront:1,kind:'hole',rol:[1.1,.1,-.9]});
 for(const s of[-1,1]){cbox(g,.03,.3,.95,tm,s*1.43,1.32,-1.4,.005);if(!hi)continue;box(g,.36,.24,.025,rb,s*1.2,.88,F+.02);gvLamp(c,g,s*1.05,1.08,F-.2,.075,1);gvHook(c,g,s*.5,.6,F-.28);gvHook(c,g,s*.5,.7,B-.02);gvTail(c,g,s*1.25,1.3,B+.02);gvTools(c,g,s*1.2,T+.01,-.7,-s);for(const z of[.5,-.3]){const q=gvSide(g,s,[1.42,1.15],[1.42,1.45],z);cbox(q,.22,.2,.05,pt,0,.05,.02,.015);box(q,.12,.05,.02,gl,0,.07,.05);}for(let k=0;k<5;k++)box(g,.03,.05,.3,mt,s*1.43,1.05,1.7-k*.9);}
 cbox(g,.6,.03,.6,tm,.8,T+.018,-1.95,.005);cbox(g,.7,.12,.03,tm,0,1.42,B+.04,.004);
 if(hi){const f=gvOn(g,[F,.92],[1.0,T]);cbox(f,2.0,.5,.035,pt,0,-.55,.02,.012);box(f,2.7,.012,.02,dk,0,.1,.003);gvHatch(c,g,.7,T,.75,.27,3,.06);gvHatch(c,g,-.7,T,.7,.27,2,.08);cbox(g,1.5,.04,1.1,pt,0,T+.02,-1.25,.015);box(g,.02,.05,1.05,dk,0,T+.02,-1.25);gvLouv(c,g,-.95,T+.01,.05,.55,.8,8);const b=gvBack(g,0,1.15,B+.04);b.rotation.x=0;cbox(b,1.0,.72,.05,pt,0,0,.02,.015);box(b,.2,.03,.04,mt,.3,.05,.06);gvAer(c,g,-1.2,T,-.5,2.5);gvRoll(c,g,0,T+.11,-2.2,.1,1.3,c.cv);}
 const tu=grp(g,0,T,.15);gvHatch(c,tu,0,0,0,.34,4,.12);cyl(tu,.05,.05,.45,mt,0,.32,.38,'y',lo?5:10);if(hi)box(tu,.12,.05,.3,mt,0,.14,.3);const pv=grp(tu,0,.55,.38);gvMG(c,pv,{len:1.15});for(const s of[-1,1]){const q=gvBig(c,pv,.34,.4,.025,pt,s*.23,.05,.24,.008);q.rotation.y=s*.25;}
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.5)],maxE:.9};};
DETAIL.ru.hmv_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb,un}=c,B=-3.35,F=3.75,T=2.02;
 // boat hull with a pointed nose, sides leaning in
 gvHullX(g,[[B,[.7,.85],[1.2,1.3],[.92,1.85]],[B+.35,[.9,.62],[1.38,1.3],[1.05,T]],[2.1,[.9,.62],[1.38,1.3],[1.05,T]],[2.75,[.88,.68],[1.32,1.3],[1.0,1.72]],[3.5,[.7,.98],[1.0,1.25],[.85,1.4]],[F,[.5,1.12],[.75,1.24],[.6,1.32]]],pt);
 const zs=[2.2,.98,-.55,-1.9];gvAxles(c,1.2,zs,.54,.34,{bare:1});
 for(const s of[-1,1]){const side=(z,w,h)=>{const q=gvSide(g,s,[1.38,1.3],[1.05,T],z);return q;};cbox(side(-.95),1.0,.3,.03,tm,0,0,.012,.005);
  for(const[a,b]of[[2.85,.3],[.05,-2.6]])gvBig(c,g,.34,.04,a-b,pt,s*1.36,1.24,(a+b)/2,.01);if(!hi)continue;for(const z of zs){box(g,.12,.12,.55,un,s*.95,.6,z);}
  const d=side(.15);cbox(d,.8,.5,.035,pt,0,0,.01,.012);box(d,.18,.03,.04,mt,.15,0,.05);for(const z of[.75,1.2]){const q=side(z);cyl(q,.07,.07,.05,pt,0,.1,.02,'z',12);cyl(q,.04,.04,.02,dk,0,.1,.05,'z',10);}
  gvLamp(c,g,s*.78,1.5,3.1,.085,1);gvHook(c,g,s*.45,.95,3.55);gvHook(c,g,s*.5,.8,B+.1);gvTail(c,g,s*1.05,1.42,B-.02);const e=cyl(g,.09,.09,1.4,mt,s*1.18,1.68,-2.55,'z',12);cyl(g,.06,.06,.3,dk,s*1.18,1.68,-3.3,'z',10);gvTools(c,g,s*.86,T+.01,-.5,-s);
  // front vision flaps, raised, with a window below
  const f=gvOn(g,[2.75,1.72],[2.1,T],s*.5);cbox(f,.6,.42,.035,pt,0,.02,.015,.012);box(f,.44,.22,.02,gl,0,0,.035);const l=cbox(f,.62,.04,.3,pt,0,.2,.14,.01);l.rotation.x=.2;}
 cbox(g,.6,.03,.6,tm,0,T+.018,-1.35,.005);cbox(g,.8,.12,.03,tm,0,1.62,B+.03,.004).rotation.x=-.3;
 if(hi){const f=gvOn(g,[3.5,1.4],[2.75,1.72]);cbox(f,1.5,.62,.035,pt,0,0,.02,.012);for(const s of[-.6,.6])gvHatch(c,g,s*.9,T,1.75,.24,2,.05);for(const s of[-1,1]){cbox(g,.55,.04,.7,pt,s*.5,T+.02,-.6,.012);gvLouv(c,g,s*.5,T+.012,-2.35,.75,.85,9);}gvAer(c,g,.85,T,1.4,2.6);gvRoll(c,g,0,T+.12,-1.85,.11,1.4,c.cv);const b=gvBack(g,0,1.2,B+.02);cyl(b,.24,.24,.1,mt,0,-.1,.04,'z',16);}
 const tu=grp(g,0,T,.95);cyl(tu,.74,.5,.42,pt,0,.2,0,'y',lo?10:26);cyl(tu,.5,.42,.05,pt,0,.435,0,'y',lo?10:26);const pv=grp(tu,0,.26,.45);gvBig(c,pv,.42,.26,.36,pt,0,0,.06,.05);gvBar(c,pv,[[.2,1.05,.055],[1.05,1.75,.027]],c.gm);
 if(hi){for(let k=0;k<5;k++)gvBar(c,pv,[[.35+k*.14,.37+k*.14,.06]],dk);gvBar(c,pv,[[1.7,1.82,.045,.055]],c.gm);cyl(pv,.018,.018,.5,c.gm,-.16,.02,.42,'z',8);gvPeri(c,tu,.25,.42,.2);cyl(tu,.1,.1,.1,pt,-.28,.45,.12,'y',12);for(const s of[-1,1]){const e=new THREE.Mesh(new THREE.TorusGeometry(.05,.014,5,8),st);e.position.set(s*.42,.44,-.15);tu.add(e);}cyl(tu,.013,.013,.5,mt,.62,.3,-.2,'z',5);}
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,0,1.9)],maxE:.9};};
DETAIL.cn.aa_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,gm,cv,cv2}=c;gvEastHull(c,{F:3.05,B:-3.0,nose:1.7,wz:[2.0,1.05,.15,-.73,-1.62]});
 // large welded turret with twin 37 mm guns
 const tu=grp(g,0,1.34,.05);cyl(tu,1.05,1.05,.1,mt,0,.01,0,'y',lo?10:26);gvShell(tu,[[[.75,.06,1.35],[1.25,.06,.95],[1.4,.06,.3],[1.4,.06,-1.2],[1.15,.06,-1.6]],[[.72,.55,1.2],[1.2,.58,.85],[1.36,.6,.25],[1.36,.6,-1.2],[1.12,.6,-1.58]],[[.62,.98,.65],[.95,1.0,.45],[1.08,1.02,.1],[1.08,1.02,-1.15],[.95,1.02,-1.45]]],pt);
 for(const s of[-1,1]){const q=gvSide(tu,s,[1.36,.6],[1.08,1.02],-.6);cbox(q,.9,.3,.03,tm,0,0,.012,.005);if(hi){const d=gvSide(tu,s,[1.4,.06],[1.36,.6],.0);cbox(d,.7,.46,.035,pt,0,0,.01,.012);box(d,.18,.03,.04,mt,.1,.05,.05);gvBox(c,tu,.16,.34,.8,s*1.44,.32,-.85,s);gvAer(c,tu,s*.85,1.0,-1.3,2.3);}gvSmoke(c,tu,s*1.3,.72,.62,s*.7,.45,3,1);}
 cbox(tu,1.2,.03,.45,tm,0,1.04,-1.1,.005);cbox(tu,.8,.1,.03,tm,0,.75,-1.55,.004).rotation.x=.3;gvBig(c,tu,1.8,.4,.35,pt,0,.3,-1.72,.03);gvHatch(c,tu,-.5,1.0,-.35,.3,6,.14);gvHatch(c,tu,.5,1.0,-.4,.3,2,.07);gvEye(c,tu,0,1.0,.2,.6,.3,.42);
 const pv=grp(tu,0,.5,.85);gvBig(c,pv,1.25,.44,.5,pt,0,0,.2,.05);for(const s of[-1,1]){const q=grp(pv,s*.45,0,0);cyl(q,.13,.11,.7,pt,0,0,.65,'z',lo?6:16);gvBar(c,q,[[.95,2.95,.062,.05]],gm);if(hi){gvBar(c,q,[[2.9,3.15,.06,.1]],gm);cyl(q,.05,.05,.01,dk,0,0,3.152,'z',12);for(let k=0;k<6;k++)gvBar(c,q,[[1.05+k*.09,1.08+k*.09,.078]],mt);}else gvBar(c,q,[[2.9,3.15,.09]],gm);}
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,0,3.25)],maxE:1.4};};
DETAIL.ru.aa_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,gm,rb,cv}=c,B=-3.1,F=3.05,T=1.42;
 prism(g,[[B+.2,.42],[B,.8],[B,1.1],[F-.5,1.1],[F,.8],[F-.55,.42]],-1.02,1.02,pt);prism(g,[[B,1.05],[B+.05,T],[1.75,T],[F-.02,.88],[F-.05,.78]],-1.5,1.5,pt,hi?.03:0);
 gvTracks(c,{X:1.27,w:.38,wz:[2.05,1.25,.45,-.35,-1.15,-1.95],r:.33,front:[2.7,.7,.26],back:[-2.65,.7,.27],kind:'hole'});
 for(const s of[-1,1]){if(hi){gvLamp(c,g,s*1.2,1.1,F-.32,.08,1);gvHook(c,g,s*.55,.66,F-.2);gvHook(c,g,s*.55,.75,B-.02);gvTail(c,g,s*1.3,1.25,B-.02);box(g,.36,.26,.025,rb,s*1.27,.82,F+.03);box(g,.36,.3,.025,rb,s*1.27,.88,B-.02);gvTools(c,g,s*1.32,T+.01,.8,-s);gvCable(c,g,s*1.3,T+.03,-1.5,1.7);}gvBox(c,g,.02,.28,1.4,s*1.51,1.25,-1.3);}
 cbox(g,.4,.03,.6,tm,1.0,T+.018,-2.05,.005);if(hi){const f=gvOn(g,[F-.02,.88],[1.75,T]);cbox(f,2.0,.045,.05,pt,0,-.2,.03,.01);cbox(f,.7,.5,.04,pt,.6,.32,.015,.012);gvHatch(c,g,.6,T,1.45,.26,3,.05);gvLouv(c,g,-.55,T+.012,-2.6,1.2,.6,7);gvLouv(c,g,.45,T+.012,-2.75,.7,.35,4);const b=gvBack(g,0,1.15,B);cbox(b,1.2,.4,.04,pt,0,0,.02,.012);}
 // wide flat turret, radar dish on its arm behind
 const tu=grp(g,0,T,.0);cyl(tu,1.15,1.15,.1,mt,0,.01,0,'y',lo?10:26);gvShell(tu,[[[1.0,.06,1.35],[1.5,.06,1.0],[1.56,.06,.4],[1.56,.06,-1.35],[1.3,.06,-1.7]],[[.98,.5,1.25],[1.42,.52,.9],[1.48,.54,.35],[1.48,.54,-1.35],[1.25,.54,-1.68]],[[.9,.78,.85],[1.15,.8,.7],[1.22,.82,.3],[1.22,.82,-1.25],[1.05,.82,-1.5]]],pt);
 for(const s of[-1,1]){const q=gvSide(tu,s,[1.56,.06],[1.48,.54],-.75);cbox(q,.95,.3,.03,tm,0,.02,.012,.005);if(hi){const d=gvSide(tu,s,[1.56,.06],[1.48,.54],.2);cbox(d,.6,.4,.035,pt,0,0,.01,.012);for(let k=0;k<4;k++)box(d,.5,.02,.02,dk,0,-.12+k*.08,.035);gvAer(c,tu,s*1.0,.8,-1.35,2.2);}}
 cbox(tu,1.1,.03,.4,tm,0,.84,-.35,.005);cbox(tu,.8,.12,.03,tm,0,.32,-1.71,.004);gvHatch(c,tu,-.6,.8,.1,.3,6,.14);if(hi){gvHatch(c,tu,.6,.8,.1,.28,1,.06);gvLamp(c,tu,-1.0,.95,.25,.09);cyl(tu,.13,.13,.18,pt,.1,.9,.3,'y',14);}
 for(const s of[-1,1]){const a=gvBig(c,tu,.1,.75,.16,pt,s*.24,1.15,-1.15,.02);a.rotation.x=-.12;}{const q=grp(tu,0,1.72,-.98);q.rotation.x=-.12;cyl(q,.22,.62,.22,pt,0,0,.02,'z',lo?10:28);cyl(q,.62,.62,.05,pt,0,0,.15,'z',lo?10:28);if(hi){cyl(q,.58,.3,.09,c.cv,0,0,.136,'z',26);cyl(q,.58,.58,.004,dm('metal',0x55594f),0,0,.178,'z',26);cyl(q,.03,.03,.35,mt,0,0,.32,'z',8);cyl(q,.09,.07,.06,mt,0,0,.5,'z',12);gvBig(c,q,.45,.4,.35,pt,0,0,-.2,.04);}else gvBig(c,q,.45,.4,.35,pt,0,0,-.2);}
 const pv=grp(tu,0,.42,1.0);gvBig(c,pv,1.2,.52,.5,pt,0,.02,.2,.05);for(const x of[-.36,.36])for(const y of[-.13,.15]){const q=grp(pv,x,y,.4);gvBar(c,q,[[0,1.25,.058]],gm);gvBar(c,q,[[1.25,1.75,.026]],gm);if(hi){gvBar(c,q,[[1.7,1.95,.03,.06]],gm);cyl(q,.03,.03,.01,dk,0,0,1.952,'z',10);for(let k=0;k<4;k++)gvBar(c,q,[[.1+k*.35,.13+k*.35,.066]],mt);cyl(q,.012,.012,1.2,mt,.07,0,.6,'z',5);}else gvBar(c,q,[[1.75,1.95,.05]],gm);}
 return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,0,2.45)],maxE:1.4};};
DETAIL.us.mlrs_old=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,st,dk,gl,rb,cv2}=c,B=-3.25,F=3.3;
 prism(g,[[B+.2,.45],[B,.8],[B,1.12],[F-.3,1.12],[F-.05,.9],[F-.55,.45]],-1.05,1.05,pt);prism(g,[[B,1.05],[B,1.38],[F,1.3],[F+.02,1.05]],-1.46,1.46,pt,hi?.025:0);
 gvTracks(c,{X:1.24,w:.46,wz:[2.0,1.2,.4,-.4,-1.2,-2.0],r:.31,front:[2.8,.72,.28],back:[-2.8,.62,.25],toothFront:1,rol:[1.2,-1.0]});
 // cab: armoured box with small windows and shutters
 const C=[[1.15,1.3],[1.15,2.52],[2.7,2.52],[3.18,1.95],[3.3,1.3]];prism(g,C,-1.36,1.36,pt,hi?.04:0);{const f=gvOn(g,[3.18,1.95],[2.7,2.52]);for(const x of[-.85,0,.85]){gvBig(c,f,.72,.5,.03,pt,x,.02,.015,.012);box(f,.6,.36,.02,gl,x,.0,.03);if(hi)for(let k=0;k<3;k++)box(f,.6,.02,.05,pt,x,-.12+k*.12,.045);}}
 for(const s of[-1,1]){for(const z of[2.35,1.6]){box(g,.02,.34,.5,gl,s*1.365,2.2,z);if(hi){cbox(g,.02,.44,.6,pt,s*1.36,2.2,z,.008);}}
  cbox(g,.03,.32,.9,tm,s*1.37,1.68,2.0,.005);if(!hi)continue;box(g,.01,1.05,.02,dk,s*1.366,1.9,2.72);box(g,.01,1.05,.02,dk,s*1.366,1.9,1.28);box(g,.03,.04,.14,mt,s*1.38,1.9,1.4);const m=grp(g,s*1.55,2.2,2.85);cbox(m,.2,.36,.06,mt,0,0,0,.02);cyl(m,.014,.014,.3,mt,-s*.1,.2,-.05,'x',5);gvLamp(c,g,s*1.15,1.5,3.24,.08,1);gvHook(c,g,s*.55,.75,F-.18);gvHook(c,g,s*.55,.8,B-.02);gvTail(c,g,s*1.2,1.25,B-.02);
  box(g,.44,.26,.025,rb,s*1.24,.92,F+.04);box(g,.44,.3,.025,rb,s*1.24,.9,B-.03);for(let k=0;k<4;k++)gvBox(c,g,.03,.24,.95,s*1.46,1.2,-2.4+k*1.05);box(g,.3,.03,.12,mt,s*1.4,1.0,1.9);}
 cbox(g,1.2,.03,.5,tm,0,2.54,1.7,.005);if(hi){const f=gvOn(g,[3.3,1.3],[3.18,1.95]);gvGrille(c,f,0,.0,.02,1.5,.36,6);gvHatch(c,g,-.7,2.52,2.25,.26,0,.05);gvAer(c,g,1.15,2.52,1.3,2.4);gvLouv(c,g,.6,2.53,2.3,.7,.5,6);for(const s of[-1,1])box(g,.3,.05,.5,mt,s*.9,1.42,-2.9);}
 // launcher: turntable, cage and two boxes of six rockets
 const tu=grp(g,0,1.38,-1.2);cyl(tu,.85,.9,.2,mt,0,.06,0,'y',lo?10:26);gvBig(c,tu,1.9,.2,2.3,pt,0,.22,-.15,.03);const pv=grp(tu,0,.38,-1.6);if(hi)for(const s of[-1,1]){cbox(tu,.18,.3,.3,mt,s*.9,.3,-1.55,.03);const h=cyl(tu,.07,.07,1.1,mt,s*.6,.32,-.75,'z',10);h.rotation.x=1.45;}
 for(const s of[-1,1]){gvBig(c,pv,.09,.98,3.75,pt,s*1.34,.55,1.75,.02);gvBig(c,pv,1.18,.86,3.7,cv2,s*.64,.52,1.78,.02);if(hi)for(let k=0;k<5;k++)box(pv,.03,.8,.05,mt,s*1.395,.55,.2+k*.78);}
 gvBig(c,pv,2.76,.07,3.75,pt,0,1.02,1.75,.02);gvBig(c,pv,2.76,.07,3.75,pt,0,.05,1.75,.02);cbox(pv,1.4,.03,.6,tm,0,1.065,.9,.005);for(const s of[-1,1])cbox(pv,.03,.34,1.0,tm,s*1.4,.55,.75,.005);cbox(pv,1.2,.14,.03,tm,0,1.0,-.14,.004);
 for(const s of[-1,1])for(let a=0;a<3;a++)for(let b=0;b<2;b++){const x=s*.64+(a-1)*.37,y=.33+b*.39;cyl(pv,.165,.165,.03,lo?dk:mt,x,y,3.635,'z',lo?8:18);if(hi){cyl(pv,.145,.145,.02,c.cv,x,y,3.65,'z',18);cyl(pv,.145,.145,.02,dk,x,y,-.075,'z',12);}}
 if(hi){for(const s of[-1,1]){cbox(pv,.12,.12,.5,mt,s*1.0,1.1,3.2,.02);box(pv,.03,.9,.03,mt,s*.03,.54,3.66);}for(const z of[.35,2.6])box(pv,2.7,.03,.08,mt,0,1.07,z);}
 const m=mz(pv,0,.52,3.8);return{g:c.root,turret:tu,pivot:pv,mz:[m,m],maxE:1.05};};

// ---------------- trucks ----------------
// cab from a side outline. ws = windscreen from bottom to top [[z,y],[z,y]], win = side windows, doors = [z0,z1,y0,y1]
function gvCab(c,p,o){const{hi,pt,gl,dk,mt,rb,un}=c,{prof,hw,ws,panes=2,win=[],doors=[],x=0}=o;prism(p,prof,x-hw,x+hw,pt,hi?o.bev||.05:0);
 const f=gvOn(p,ws[0],ws[1],x),w=(hw*2-.16)/panes,ar=o.armour?.13:.06;for(let k=0;k<panes;k++){const X=(k-(panes-1)/2)*w;if(hi)cbox(f,w-.02,f.len-.02,.03,o.armour?pt:rb,X,0,.004,.01);box(f,w-ar,f.len-ar-.02,.02,gl,X,0,.018);if(hi&&k%2===0){const q=box(f,.015,f.len*.6,.015,dk,X+w*.1,-f.len*.16,.035);q.rotation.z=.5;}}
 for(const s of[-1,1]){const X=x+s*hw;for(const L of win){if(hi){const cz=L.reduce((a,q)=>a+q[0],0)/L.length,cy=L.reduce((a,q)=>a+q[1],0)/L.length;prism(p,L.map(([z,y])=>[z+Math.sign(z-cz)*.035,y+Math.sign(y-cy)*.035]),X-s*.02,X+s*.012,o.armour?pt:rb);}prism(p,L,X-s*.02,X+s*.02,gl);}
  if(!hi)continue;for(const[z0,z1,y0,y1]of doors){for(const z of[z0,z1])box(p,.012,y1-y0,.018,dk,X,(y0+y1)/2,z);box(p,.012,.018,z1-z0,dk,X,y0,(z0+z1)/2);box(p,.03,.035,.14,mt,X+s*.015,y0+(y1-y0)*.42,z0+.16);for(const e of[.18,.4])box(p,.025,.07,.03,mt,X+s*.01,y0+(y1-y0)*e,z1-.01);if(o.step!==0){box(p,.2,.03,z1-z0-.2,mt,X-s*.08,y0-.22,(z0+z1)/2);for(const e of[-.3,.3])box(p,.03,.22,.03,mt,X-s*.08,y0-.11,(z0+z1)/2+e*(z1-z0-.2));}}
  if(o.mirror){const[mzz,my]=o.mirror,m=grp(p,X+s*.2,my,mzz);cbox(m,.2,.38,.07,un,0,0,0,.02);cbox(m,.18,.16,.06,un,0,-.3,0,.015);for(const e of[-.14,.14])cyl(m,.012,.012,.24,mt,-s*.1,e,-.02,'x',5);}}
 if(hi&&o.markers){const[mzz,my]=o.markers;for(let k=-1;k<=1;k++)box(p,.1,.045,.05,c.org,x+k*.22,my,mzz);}
 return f;}
// bumper with lamps, hooks and a number of steps
function gvBumper(c,x0,y,z,w,o={}){const{g,hi,pt,mt,un}=c;gvBig(c,g,w,o.h||.3,.16,o.m||pt,x0,y,z,.03);if(!hi)return;for(const s of[-1,1]){const X=x0+s*(w/2-.24);if(o.lamps!==0){cbox(g,.34,.2,.05,un,X,y+.02,z+.08,.02);cyl(g,.075,.075,.03,c.lamp,X+s*.05,y+.02,z+.105,'z',14);box(g,.07,.1,.03,c.org,X-s*.1,y+.02,z+.1);}gvHook(c,g,x0+s*w*.2,y-.06,z+.12);}}
// wheel arch over one wheel or two; front/back flaps
function gvArch(c,X,z0,z1,y,w){const{g,hi,pt,rb}=c;for(const s of[-1,1]){gvBig(c,g,w,.04,z1-z0,pt,s*X,y,(z0+z1)/2,.01);if(!hi)continue;for(const[z,a]of[[z1+.1,.75],[z0-.1,-.75]]){const q=box(g,w,.04,.3,pt,s*X,y-.09,z);q.rotation.x=a;}box(g,w,.3,.02,rb,s*X,y-.38,z0-.2);}}
// fuel tanks, boxes and the spare wheel between the axles
function gvTank(c,s,x,y,z,r,l){const{g,pt,mt}=c;cyl(g,r,r,l,pt,s*x,y,z,'z',c.lo?8:18);if(c.hi){for(const e of[-.32,.32])cyl(g,r+.01,r+.01,.05,mt,s*x,y,z+e*l,'z',18);cyl(g,.05,.05,.06,mt,s*x,y+r,z+l*.3,'y',10);}}
function gvBed(c,z0,z1,y,hw,m){const{g,hi,un}=c;gvBig(c,g,hw*2,.09,z1-z0,m||c.pt,0,y,(z0+z1)/2,.02);if(hi)for(let z=z0+.25;z<z1;z+=.55)box(g,hw*2-.1,.1,.06,un,0,y-.08,z);}

// FMTV truck with the armoured cab: HIMARS and the American drone vehicles
function gvFmtv(c,o={}){const{g,hi,pt,un,mt,dk}=c,F=o.F||3.35,B=o.B||-3.35,z0=F-1.75;gvFrame(c,B,F-.3,.98,{h:.26});gvAxles(c,.98,o.zs||[F-.95,-1.1,-2.4],.59,.4);
 const f=gvCab(c,g,{hw:1.2,prof:[[z0,1.15],[z0,2.72],[F-.72,2.72],[F-.12,2.02],[F,1.45],[F-.05,1.1]],ws:[[F-.13,2.03],[F-.68,2.68]],armour:1,win:[[[z0+.28,2.02],[z0+.28,2.5],[F-.78,2.5],[F-.5,2.02]]],doors:[[z0+.12,F-.42,1.22,2.62]],mirror:[F-.35,2.25],markers:[F-.85,2.75]});
 gvBumper(c,0,1.12,F-.02,2.4,{h:.34});{const q=gvOn(g,[F,1.45],[F-.12,2.02]);gvGrille(c,q,0,-.02,.02,1.1,.36,5);}gvArch(c,1.0,F-1.35,F-.5,1.24,.46);
 cbox(g,o.gun?.8:.5,.03,.5,c.tm,o.gun?.5:0,2.74,z0+.5,.005);if(hi){if(!o.gun)gvHatch(c,g,.5,2.7,z0+.7,.27,0,.06);gvAer(c,g,-1.05,2.7,z0+.15,2.0);const e=cyl(g,.08,.08,1.7,mt,-1.02,2.1,z0-.16,'y',12);cyl(g,.09,.09,.9,un,-1.02,2.2,z0-.16,'y',12);gvTank(c,1,1.0,.95,z0-1.35,.25,.95);gvBox(c,g,.42,.45,.8,-1.0,.98,z0-1.4,-1);}return z0;}
// launcher box with tubes shown in front and behind; tubes = [[x,y],...]
function gvPod(c,p,w,h,z0,z1,x,y,m,tubes,r){const{hi,mt,dk,cv}=c;gvBig(c,p,w,h,z1-z0,m,x,y,(z0+z1)/2,.03);for(const[a,b]of tubes){cyl(p,r,r,.03,hi?mt:dk,x+a,y+b,z1+.01,'z',c.lo?8:18);if(hi){cyl(p,r*.88,r*.88,.02,cv,x+a,y+b,z1+.02,'z',18);cyl(p,r*.88,r*.88,.02,dk,x+a,y+b,z0-.005,'z',12);}}if(hi)for(let k=1;k<5;k++)gvBig(c,p,w+.05,h+.05,.05,m,x,y,z0+(z1-z0)*k/5,.012);}
DETAIL.us.mlrs=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk,cv2}=c;gvFmtv(c);gvBed(c,-3.3,1.2,1.22,1.05);gvArch(c,1.0,-3.0,-.55,1.3,.46);if(hi){gvBox(c,g,2.0,.55,.4,0,1.55,1.25);for(const s of[-1,1])cbox(g,.2,.7,.25,mt,s*.75,.85,-3.35,.03);}
 const tu=grp(g,0,1.4,-1.5);cyl(tu,.8,.85,.2,mt,0,.0,0,'y',lo?10:24);gvBig(c,tu,1.6,.24,2.2,pt,0,.2,-.3,.03);for(const s of[-1,1])gvBig(c,tu,.16,.42,.6,pt,s*.82,.42,-1.1,.03);
 const pv=grp(tu,0,.42,-1.2);if(hi)for(const s of[-1,1]){const h=cyl(tu,.07,.07,1.3,mt,s*.45,.4,-.45,'z',10);h.rotation.x=1.46;}
 // cage around the box of six rockets
 for(const s of[-1,1])gvBig(c,pv,.09,.98,3.7,pt,s*1.08,.62,1.55,.02);gvBig(c,pv,2.24,.08,3.7,pt,0,1.12,1.55,.02);gvBig(c,pv,2.24,.1,3.7,pt,0,.12,1.55,.02);const T=[];for(let a=0;a<3;a++)for(let b=0;b<2;b++)T.push([(a-1)*.4,(b-.5)*.42]);gvPod(c,pv,1.3,.86,-.35,3.55,0,.62,cv2,T,.17);
 for(const s of[-1,1]){gvBig(c,pv,.36,.7,3.2,pt,s*.86,.62,1.5,.02);cbox(pv,.03,.34,1.0,tm,s*1.135,.62,.75,.005);}cbox(pv,1.2,.03,.6,tm,0,1.165,.8,.005);cbox(pv,1.2,.14,.03,tm,0,1.09,-.33,.004);if(hi){for(const s of[-1,1])cbox(pv,.1,.12,.5,mt,s*.8,1.2,3.1,.02);for(const z of[-.12,1.5,2.35,3.2])for(const s of[-1,1])box(pv,.03,.85,.05,mt,s*1.135,.62,z);}
 const m=mz(pv,0,.62,3.75);return{g:c.root,turret:tu,pivot:pv,mz:[m,m],maxE:1.1};};

// heavy 8x8 carriers. kind: 'cn' low wide cab, 'maz' cab on the left with the engine beside it, 'mzkt' wide cab with a sloping front
function gvHeavy(c,o){const{g,hi,pt,un,mt,dk,tm}=c,{F,B,zs,kind}=o,r=.64,H=1.45;gvFrame(c,B,F-.6,1.12,{h:.34,x:.46});gvAxles(c,1.2,zs,r,.46);let z0;
 if(kind==='maz'){z0=F-2.35;const pr=[[F-2.3,1.2],[F-2.3,2.5],[F-.95,2.5],[F-.18,1.85],[F,1.3],[F-.1,1.0]];gvCab(c,g,{x:.92,hw:.55,prof:pr,ws:[[F-.2,1.88],[F-.92,2.46]],panes:1,win:[[[F-1.95,1.85],[F-1.95,2.36],[F-1.05,2.36],[F-.55,1.85]]],doors:[[F-2.05,F-.6,1.25,2.45]],mirror:[F-.4,2.15]});
  // engine hood beside the cab, lower nose joining both
  prism(g,[[F-2.3,1.2],[F-2.3,2.05],[F-.7,2.05],[F-.12,1.7],[F-.02,1.3],[F-.1,1.0]],-1.46,.36,pt,hi?.04:0);{const q=gvOn(g,[F-.02,1.3],[F-.12,1.7],-.55);gvGrille(c,q,0,0,.02,1.3,.34,5);}if(hi){gvLouv(c,g,-.55,2.06,F-1.5,1.4,1.0,9);cyl(g,.12,.12,1.0,mt,-1.2,2.35,F-2.45,'y',12);gvAer(c,g,1.3,2.5,F-2.1,2.2);gvHatch(c,g,.92,2.48,F-1.55,.26,0,.05);}
  gvBumper(c,0,1.05,F+.02,2.95,{h:.36});cbox(g,.7,.03,.6,tm,-.55,hi?2.105:2.07,F-2.0,.005);}
 else{const mzk=kind==='mzkt',top=mzk?2.75:2.62;z0=F-(mzk?2.5:2.15);gvCab(c,g,{hw:1.42,prof:mzk?[[z0,1.15],[z0,top],[F-1.05,top],[F-.18,1.92],[F,1.4],[F-.12,1.0]]:[[z0,1.15],[z0,top],[F-.75,top],[F-.02,1.8],[F-.02,1.3],[F-.12,1.0]],ws:mzk?[[F-.2,1.94],[F-1.02,top-.04]]:[[F-.05,1.84],[F-.72,top-.04]],panes:2,win:mzk?[[[z0+1.0,1.95],[z0+1.0,2.55],[F-1.0,2.55],[F-.45,1.95]],[[z0+.2,1.95],[z0+.2,2.55],[z0+.8,2.55],[z0+.8,1.95]]]:[[[z0+.45,1.85],[z0+.45,2.45],[F-.75,2.45],[F-.32,1.85]]],doors:[mzk?[z0+.9,F-.5,1.25,2.68]:[z0+.35,F-.25,1.25,2.55]],mirror:[F-.3,2.2],markers:[F-(mzk?1.15:.85),top+.03]});
  {const q=gvOn(g,mzk?[F,1.4]:[F-.02,1.3],mzk?[F-.18,1.92]:[F-.02,1.8]);gvGrille(c,q,0,0,.02,1.3,.34,5);}gvBumper(c,0,1.05,F+.02,2.9,{h:.36});cbox(g,.9,.03,.55,tm,0,top+.02,z0+.6,.005);
  if(hi){gvHatch(c,g,.75,top-.02,z0+1.05,.26,0,.05);gvAer(c,g,-1.25,top,z0+.2,2.2);gvBox(c,g,2.4,.75,.5,0,1.7,z0-.3);cyl(g,.11,.11,1.5,mt,-1.2,2.0,z0-.72,'y',12);}}
 for(let i=0;i<zs.length;i+=2){const a=zs[i],b=zs[i+1];gvArch(c,1.22,b-.5,a+.5,H,.52);}
 if(hi&&zs.length>3)for(const s of[-1,1]){const m=(zs[1]+zs[2])/2,l=zs[1]-zs[2]-1.5;if(l>.3)s>0?gvTank(c,1,1.18,.98,m,.3,l):gvBox(c,g,.5,.55,l,-1.18,1.0,m,-1);}return z0;}
const gvRow=(n,d)=>Array.from({length:n},(_,k)=>(k-(n-1)/2)*d);
// jacks that steady the launcher, folded up
function gvJacks(c,z,x=1.25){if(c.lo)return;for(const s of[-1,1]){cbox(c.g,.2,.7,.22,c.mt,s*x,1.15,z,.03);cyl(c.g,.16,.16,.06,c.st,s*x,.76,z,'y',12);}}
DETAIL.cn.mlrs=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,cv2}=c;const z0=gvHeavy(c,{kind:'cn',F:4.95,B:-4.75,zs:[3.65,2.05,-1.95,-3.45]});gvBed(c,-4.7,z0-.6,1.52,1.4);gvJacks(c,-4.45);gvJacks(c,.6);if(hi)for(const s of[-1,1])gvBox(c,g,.5,.5,1.3,s*1.15,1.82,1.35,s);
 const tu=grp(g,0,1.66,-2.4);cyl(tu,.95,1.0,.2,mt,0,0,0,'y',lo?10:26);gvBig(c,tu,2.0,.26,2.7,pt,0,.2,-.4,.03);for(const s of[-1,1]){gvBig(c,tu,.2,.42,.6,pt,s*.95,.4,-1.35,.03);if(hi){const h=cyl(tu,.09,.09,1.6,mt,s*.5,.36,-.4,'z',12);h.rotation.x=1.47;}}
 // two boxes of five big rockets
 const pv=grp(tu,0,.4,-1.5);gvBig(c,pv,2.5,.14,4.6,mt,0,.1,2.1,.02);const T=[...gvRow(3,.38).map(x=>[x,.2]),...gvRow(2,.38).map(x=>[x,-.2])];
 for(const s of[-1,1]){gvPod(c,pv,1.24,.98,-.3,5.1,s*.67,.7,cv2,T,.175);cbox(pv,.03,.36,1.1,tm,s*1.325,.72,1.85,.005);cbox(pv,.7,.03,.7,tm,s*.67,1.235,1.3,.005);}cbox(pv,1.4,.14,.03,tm,0,.2,-.34,.004);if(hi)for(const z of[.6,2.6,4.4])gvBig(c,pv,2.6,.06,.12,mt,0,1.25,z,.01);
 const m=mz(pv,0,.7,5.25);return{g:c.root,turret:tu,pivot:pv,mz:[m,m],maxE:1.1};};
DETAIL.ru.mlrs=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,dk,cv}=c;const z0=gvHeavy(c,{kind:'maz',F:5.05,B:-4.75,zs:[3.75,1.95,-1.95,-3.55]});gvBed(c,-4.7,z0+.0,1.52,1.4);gvJacks(c,-4.45);
 // second cabin for the crew behind the engine
 gvBig(c,g,2.7,1.0,1.2,pt,0,2.02,1.95,.05);if(hi){for(const s of[-1,1]){box(g,.02,.34,.5,c.gl,s*1.355,2.2,2.1);box(g,.012,.85,.02,dk,s*1.352,2.0,1.7);box(g,.03,.04,.14,mt,s*1.36,1.95,1.8);}gvBox(c,g,2.4,.3,.4,0,1.72,1.05);}
 const tu=grp(g,0,1.66,-2.4);cyl(tu,.95,1.0,.2,mt,0,0,0,'y',lo?10:26);gvBig(c,tu,2.1,.26,2.6,pt,0,.2,-.3,.03);for(const s of[-1,1]){gvBig(c,tu,.2,.42,.6,pt,s*.98,.4,-1.35,.03);if(hi){const h=cyl(tu,.09,.09,1.6,mt,s*.5,.36,-.4,'z',12);h.rotation.x=1.47;}}
 // twelve open tubes: four, four, and two groups of two on top
 const pv=grp(tu,0,.4,-1.5);const T=[];for(const y of[.32,.72])for(const x of[-.87,-.45,.45,.87])T.push([x,y]);for(const x of[-.63,-.21,.21,.63])T.push([x,1.12]);
 for(const[x,y]of T){cyl(pv,.185,.185,5.4,pt,x,y,2.35,'z',lo?6:16);if(hi){cyl(pv,.155,.155,.02,dk,x,y,5.045,'z',14);cyl(pv,.155,.155,.02,cv,x,y,-.355,'z',12);for(const z of[-.25,2.4,4.9])cyl(pv,.2,.2,.07,mt,x,y,z,'z',16);}else cyl(pv,.15,.15,.02,dk,x,y,5.05,'z',6);}
 for(const z of[.3,2.2,4.1]){gvBig(c,pv,2.2,.12,.14,mt,0,.1,z,.02);for(const s of[-1,1])gvBig(c,pv,.08,.9,.14,pt,s*1.1,.5,z,.02);}for(const s of[-1,1])cbox(pv,.03,.36,1.1,tm,s*1.15,.52,1.25,.005);cbox(pv,1.3,.03,.7,tm,0,1.32,1.25,.005);cbox(pv,1.2,.14,.03,tm,0,.05,-.2,.004);cbox(g,1.2,.14,.03,tm,0,1.52,-4.72,.004);
 const m=mz(pv,0,.72,5.2);return{g:c.root,turret:tu,pivot:pv,mz:[m,m],maxE:1.1};};
// truck with its engine in front: Ural and similar. boxy = the squarer Chinese kind
function gvBonnet(c,o={}){const{g,hi,pt,un,mt,dk}=c,b=o.boxy;gvFrame(c,-3.35,3.3,1.0,{h:.24});gvAxles(c,.98,[2.62,-1.35,-2.6],.58,.38);
 gvCab(c,g,{hw:1.12,prof:[[.6,1.15],[.6,2.45],[.75,2.55],[b?1.75:1.55,2.55],[1.92,2.0],[1.92,1.15]],ws:[[1.93,1.98],[b?1.76:1.57,2.52]],panes:2,win:[[[.85,1.95],[.85,2.4],[1.5,2.4],[1.68,1.95]]],doors:[[.72,1.8,1.2,2.45]],mirror:[1.95,2.2]});
 const h=b?.72:.56;gvHullX(g,[[1.88,[h+.06,1.1],[h+.06,1.75],[h-.1,1.96]],[3.3,[h-.04,1.1],[h-.04,1.6],[h-.16,1.78]]],pt);
 for(const s of[-1,1]){const X=s*.86;prism(g,b?[[1.9,1.2],[1.95,1.5],[3.4,1.48],[3.5,1.15],[3.35,1.12]]:[[1.9,1.18],[2.1,1.46],[3.05,1.48],[3.45,1.28],[3.5,1.1]],X-.29,X+.29,pt,hi?.03:0);if(!hi)continue;box(g,.5,.28,.02,c.rb,X,1.0,1.86);
  cyl(g,.12,.12,.12,pt,s*.88,b?1.34:1.3,3.46,'z',16);cyl(g,.1,.1,.02,c.lamp,s*.88,b?1.34:1.3,3.525,'z',16);box(g,.09,.06,.05,c.org,s*1.0,1.5,3.2);const v=gvSide(g,s,[h+.02,1.3],[h+.02,1.6],2.6);for(let k=0;k<5;k++)box(v,.05,.26,.02,dk,-.4+k*.2,0,.0);}
 gvGrille(c,g,0,1.4,3.31,h*2-.2,.5,b?6:9);gvBumper(c,0,1.0,3.62,2.3,{h:.24,lamps:0});if(hi){box(g,.02,.02,1.35,dk,0,1.885,2.6).rotation.x=.13;for(const s of[-1,1])box(g,.1,.06,.5,un,s*.42,1.0,3.4);gvAer(c,g,1.0,2.5,.7,1.8);}
 cbox(g,.9,.03,.5,c.tm,0,2.565,1.15,.005);
 // spare wheel upright behind the cab, tank and boxes
 gvWheel(c,g,-.35,1.95,.28,.56,.32,1);gvTank(c,1,.95,.95,.0,.26,.9);if(hi)gvBox(c,g,.42,.42,.8,-.95,.98,-.05,-1);gvArch(c,.98,-3.15,-.8,1.32,.44);return .5;}
// bundle of rocket tubes: n columns, m rows
function gvTubes(c,p,n,m,d,r,z0,z1,y0,mat){const{lo,dk,mt}=c,w=(n-1)*d;if(lo){box(p,w+r*2,(m-1)*d+r*2,z1-z0,mat,0,y0+(m-1)*d/2,(z0+z1)/2);for(let a=0;a<n;a++)for(let b=0;b<m;b++){const q=new THREE.Mesh(new THREE.PlaneGeometry(r*1.6,r*1.6),dk);q.position.set(-w/2+a*d,y0+b*d,z1+.01);p.add(q);}return;}
 for(let a=0;a<n;a++)for(let b=0;b<m;b++){const x=-w/2+a*d,y=y0+b*d;cyl(p,r,r,z1-z0,mat,x,y,(z0+z1)/2,'z',10);cyl(p,r*.82,r*.82,.012,dk,x,y,z1+.003,'z',10);cyl(p,r*.82,r*.82,.012,dk,x,y,z0-.003,'z',8);}
 for(const z of[z0+.12,(z0+z1)/2,z1-.15]){box(p,w+r*2+.08,.05,.07,mt,0,y0-r-.02,z);box(p,w+r*2+.08,.05,.07,mt,0,y0+(m-1)*d+r+.02,z);for(const s of[-1,1])box(p,.05,(m-1)*d+r*2+.1,.07,mt,s*(w/2+r+.03),y0+(m-1)*d/2,z);}}
function gvGrad(t,lo,o){const c=gv(t,lo),{g,hi,pt,tm,mt}=c;gvBonnet(c,o);gvBed(c,-3.3,-.5,1.3,1.08);
 const tu=grp(g,0,1.39,-1.76);cyl(tu,.72,.8,.2,mt,0,.02,0,'y',lo?10:24);gvBig(c,tu,1.5,.16,1.7,pt,0,.18,-.2,.02);for(const s of[-1,1]){gvBig(c,tu,.14,.4,.5,pt,s*.72,.36,-.85,.02);}if(hi){const h=cyl(tu,.06,.06,1.0,mt,0,.32,-.2,'z',10);h.rotation.x=1.4;cbox(tu,.3,.4,.3,pt,.95,.38,.35,.03);cyl(tu,.05,.05,.2,mt,.95,.66,.35,'y',8);}
 const pv=grp(tu,0,.46,-.9);gvTubes(c,pv,10,4,.205,.088,-.15,2.85,.2,pt);gvBig(c,pv,1.9,.08,2.4,mt,0,.05,1.2,.01);for(const s of[-1,1])cbox(pv,.03,.34,.8,tm,s*1.05,.5,.75,.005);cbox(pv,1.2,.03,.6,tm,0,.96,.75,.005);cbox(pv,1.2,.14,.03,tm,0,.03,-.1,.004);
 const m=mz(pv,0,.5,3.0);return{g:c.root,turret:tu,pivot:pv,mz:[m,m],maxE:.95};}
DETAIL.cn.mlrs_old=(t,lo)=>gvGrad(t,lo,{boxy:1});DETAIL.ru.mlrs_old=(t,lo)=>gvGrad(t,lo,{});

// light armoured cars and pickups. y: hood back/front, roof; z: base and top of the windscreen, end of the roof
function gvCar(c,o){const{g,hi,lo,pt,un,mt,dk,gl,rb}=c,{F,B,r,X,w,zs,hw,h0,h1,roof,w0,w1,rz,rb0,belt,low}=o,[a,b]=zs,A=r+.13,ar=r*2+.07,iw=X-w/2-.03;
 gvAxles(c,X,zs,r,w,{rim:o.rim});
 prism(g,[[b+A,low],[b+A,belt],[a-A,belt],[a-A,low]],-hw,hw,pt,hi?.02:0);prism(g,[[a-A-.02,ar-.04],[a-A-.02,h0],[F-.12,h1],[F,h1-.18],[F,ar-.04]],-hw,hw,pt,hi?.035:0);{const y=o.bed||belt+.02;prism(g,[[B,ar-.04],[B,y],[b+A+.02,y],[b+A+.02,ar-.04]],-hw,hw,pt,hi?.02:0);}
 prism(g,[[a-A-.05,low],[a-A-.05,ar],[F-.04,ar],[F-.04,low+.08]],-iw,iw,pt);prism(g,[[B+.05,low+.1],[B+.05,ar],[b+A+.05,ar],[b+A+.05,low]],-iw,iw,un);
 for(const s of[-1,1]){if(hi)for(const z of zs){for(let k=0;k<7;k++){const q=(k/6)*Math.PI,e=box(g,.05,.04,.3*r/.47,o.flare?rb:pt,s*(hw+.015),r+Math.sin(q)*(r+.09),z+Math.cos(q)*(r+.09));e.rotation.x=-q-Math.PI/2;}}}
 gvCab(c,g,{hw:o.cw,prof:[[rb0,belt],[rz,roof],[w1,roof],[w0,h0],[w0,belt]],ws:[[w0,h0+.01],[w1,roof-.02]],panes:o.panes||2,armour:o.armour,win:o.win,doors:[],mirror:[w0-.12,h0+.18],bev:o.armour?.04:.07});
 for(const s of[-1,1])if(hi){for(const[z0,z1]of o.doors){for(const z of[z0,z1])box(g,.012,roof-low-.2,.016,dk,s*(hw+.001),(belt+low)/2,z).scale.y=(belt-low)/(roof-low-.2);for(const z of[z0,z1])box(g,.012,roof-belt-.06,.014,dk,s*(o.cw+.001),(roof+belt)/2,z);box(g,.03,.035,.13,mt,s*(hw+.012),belt-.06,z0+.14);if(o.armour)cbox(g,.035,belt-low-.1,z1-z0-.06,pt,s*(hw+.012),(belt+low)/2,(z0+z1)/2,.012);}
  gvTail(c,g,s*(hw-.12),belt-.1,B-.012);if(!o.lamp)gvLamp(c,g,s*(hw-.22),h1-.3,F-.02,.09);else{cbox(g,.34,.12,.04,un,s*(hw-.26),h1-.24,F+.01,.01);for(const e of[-.08,.08])cyl(g,.045,.045,.02,c.lamp,s*(hw-.26)+e,h1-.24,F+.035,'z',12);}box(g,.08,.06,.03,c.org,s*(hw-.05),h1-.3,F-.02);}}
const gvMk=(c,o)=>{const{g,hi,pt,mt,un,tm,dk}=c;gvCar(c,o);cbox(g,.9,.03,.42,tm,0,o.roof+.012,o.rz+.32,.005);for(const s of[-1,1])cbox(g,.03,.26,.75,tm,s*(o.hw+(o.armour?.036:.012)),(o.belt+o.low)/2+.02,o.pz,.005);cbox(g,.7,.12,.03,tm,o.tx||0,o.belt-.12,o.B-.012,.004);};
// gun ring with armour plates around the gunner
function gvRing(c,o,shield){const{g,hi,pt,mt,gl}=c,tu=grp(g,0,o.roof,o.tz);cyl(tu,.52,.54,.1,pt,0,.04,0,'y',c.S);if(hi){cyl(tu,.44,.44,.02,c.dk,0,.1,0,'y',20);}
 const L=shield;for(const s of[-1,1]){const q=grp(tu,s*.34,.36,.44);q.rotation.y=s*.42;gvBig(c,q,.46,.56,.035,pt,0,0,0,.01);if(hi)box(q,.2,.12,.045,gl,s*.05,.14,0);if(L>1){const e=gvBig(c,tu,.035,.52,.72,pt,s*.56,.34,-.02,.01);if(hi)box(tu,.045,.12,.24,gl,s*.56,.48,.02);}if(L>2){const b=grp(tu,s*.36,.34,-.46);b.rotation.y=-s*.42;gvBig(c,b,.44,.52,.035,pt,0,0,0,.01);}}
 const pv=grp(tu,0,.44,.34);cyl(tu,.04,.04,.36,mt,0,.26,.34,'y',c.lo?5:10);gvMG(c,pv,{len:1.15});return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.5)],maxE:.9};}
DETAIL.us.hmv=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,mt,un,dk}=c,o={F:2.32,B:-2.32,r:.47,X:.94,w:.32,zs:[1.5,-1.5],hw:1.08,cw:1.0,h0:1.36,h1:1.22,roof:1.86,w0:.72,w1:.42,rz:-1.05,rb0:-1.15,belt:1.16,low:.58,armour:1,tz:-.2,pz:-.42,
  doors:[[-.16,.72],[-.9,-.2]],win:[[[-.04,1.28],[-.04,1.72],[.34,1.72],[.56,1.28]],[[-.82,1.28],[-.82,1.72],[-.3,1.72],[-.3,1.28]]]};gvMk(c,o);
 prism(g,[[-2.3,1.16],[-2.28,1.3],[-1.05,1.86],[-1.05,1.16]],-1.0,1.0,pt,hi?.04:0);{const q=gvOn(g,[2.32,.95],[2.31,1.2]);box(g,1.1,.3,.02,dk,0,1.0,2.315);if(hi)for(let k=0;k<8;k++)box(g,.07,.3,.03,pt,-.49+k*.14,1.0,2.325);}
 if(hi){const f=gvOn(g,[2.2,1.22],[.9,1.36]);gvLouv(c,g,0,1.315,1.35,.8,.5,6);for(const s of[-1,1])box(f,.02,1.2,.012,dk,s*.72,0,.003);cyl(g,.07,.07,.95,mt,-1.0,1.7,.85,'y',10);cyl(g,.1,.1,.2,un,-1.0,2.2,.85,'y',12);
  const b=gvOn(g,[-1.1,1.84],[-2.26,1.32]);cbox(b,1.5,.95,.035,pt,0,0,-.012,.012).rotation.y=0;gvAer(c,g,.95,1.3,-2.15,2.3);gvAer(c,g,-.95,1.3,-2.15,2.3);gvJerry(c,g,.0,.7,-2.42,0);for(const s of[-1,1])box(g,.1,.05,1.5,mt,s*1.02,.55,.0);}
 gvBumper(c,0,.68,2.4,1.9,{h:.2,lamps:0});gvBumper(c,0,.68,-2.4,1.9,{h:.16,lamps:0,m:un});return gvRing(c,o,3);};
DETAIL.cn.hmv=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,mt,un,dk}=c,o={F:2.45,B:-2.4,r:.5,X:.97,w:.33,zs:[1.62,-1.5],hw:1.12,cw:1.06,h0:1.5,h1:1.4,roof:2.02,w0:.85,w1:.5,rz:-1.2,rb0:-1.28,belt:1.28,low:.64,armour:1,lamp:1,tz:-.25,pz:-.42,flare:1,
  doors:[[-.12,.86],[-.92,-.16]],win:[[[0,1.42],[0,1.86],[.42,1.86],[.68,1.42]],[[-.84,1.42],[-.84,1.86],[-.26,1.86],[-.26,1.42]]]};gvMk(c,o);
 // load box behind the crew cabin, high square hood
 gvBig(c,g,2.0,.55,1.08,pt,0,1.55,-1.84,.05);gvGrille(c,g,0,1.12,2.46,.95,.3,5);if(hi){const f=gvOn(g,[2.33,1.4],[.99,1.5]);cbox(f,1.2,1.0,.05,pt,0,0,.01,.02);gvLouv(c,g,0,1.51,1.75,.6,.4,5);for(const s of[-1,1]){box(g,.012,.4,.9,dk,s*1.002,1.55,-1.84);gvAer(c,g,s*.9,1.82,-2.2,2.3);cyl(g,.02,.02,1.0,mt,s*.85,2.05,-.55,'z',6);}
  gvJerry(c,g,.6,1.82,-1.7,0);gvRoll(c,g,-.25,1.95,-1.8,.13,1.0,c.cv);cyl(g,.07,.07,.9,mt,-1.1,1.85,.95,'y',10);cbox(g,.2,.14,.24,mt,-1.1,2.32,.98,.02);cyl(g,.05,.05,1.5,mt,0,1.5,2.52,'x',8).position.y=.98;}
 gvBumper(c,0,.76,2.52,2.1,{h:.3,lamps:0});gvBumper(c,0,.72,-2.46,2.0,{h:.18,lamps:0,m:un});return gvRing(c,o,2);};
DETAIL.ru.hmv=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,mt,un,dk,st}=c,o={F:2.42,B:-2.4,r:.5,X:.95,w:.33,zs:[1.52,-1.42],hw:1.1,cw:1.02,h0:1.42,h1:1.32,roof:2.02,w0:.82,w1:.6,rz:-2.28,rb0:-2.36,belt:1.24,low:.62,armour:1,tz:-.45,pz:-.4,tx:-.62,
  doors:[[-.08,.84],[-.88,-.12]],win:[[[.04,1.4],[.04,1.86],[.52,1.86],[.7,1.4]],[[-.8,1.4],[-.8,1.86],[-.2,1.86],[-.2,1.4]],[[-1.75,1.5],[-1.75,1.82],[-1.15,1.82],[-1.15,1.5]]]};gvMk(c,o);
 gvGrille(c,g,0,1.06,2.43,.9,.34,6);{const q=grp(g,.25,1.4,-2.55);q.rotation.y=Math.PI/2;gvWheel(c,q,0,0,0,.46,.28,1);}
 if(hi){const f=gvOn(g,[2.3,1.32],[.95,1.42]);cbox(f,1.3,.95,.04,pt,0,.05,.01,.015);for(const s of[-1,1]){gvLouv(c,g,s*.38,1.4,1.6,.45,.45,5);cyl(g,.022,.022,2.2,mt,s*.9,2.07,-1.0,'z',6);gvAer(c,g,s*.85,2.02,-2.15,2.1);const q=gvSide(g,s,[1.02,1.4],[1.02,1.9],-1.45);cyl(q,.05,.05,.03,dk,0,-.1,.02,'z',10);}
  // two-part roof hatch laid open, winch
  for(const s of[-1,1]){const q=cbox(g,.06,.42,.8,pt,s*.7,2.2,-.45,.015);q.rotation.z=-s*.35;}cbox(g,.5,.2,.2,st,0,.78,2.62,.03);cyl(g,.05,.05,.9,mt,-1.05,1.7,.92,'y',10);}
 gvBumper(c,0,.78,2.5,2.05,{h:.24,lamps:0});gvBumper(c,-.0,.72,-2.44,1.9,{h:.16,lamps:0,m:un});return gvRing(c,o,1);};

// modern truck with the cab above the engine. style: 'hemtt' American tractor, 'cn' or 'ru' (KamAZ)
function gvCoe(c,o){const{g,hi,pt,un,mt,dk}=c,{F,B,zs,style}=o,top=o.top||2.75,hw=1.2,z0=F-1.8,H=style==='hemtt';gvFrame(c,B,F-.3,1.02,{h:.28});gvAxles(c,.99,zs,.6,.4);
 gvCab(c,g,{hw:H?1.24:hw,prof:H?[[z0,1.2],[z0,top],[F-.62,top],[F-.36,2.0],[F-.02,1.75],[F,1.2]]:[[z0,1.15],[z0,top],[F-.42,top],[F-.06,1.85],[F,1.15]],ws:H?[[F-.37,2.03],[F-.6,top-.05]]:[[F-.07,1.88],[F-.4,top-.05]],panes:H?2:1,win:[[[z0+.5,1.9],[z0+.5,2.5],[F-.58,2.5],[F-.38,1.9]]],doors:[[z0+.38,F-.28,1.25,2.64]],mirror:[F-.22,2.25],markers:[F-.55,top+.03],bev:style==='cn'?.09:.05});
 if(style==='cn'){gvGrille(c,g,0,1.52,F+.0,1.5,.42,5);}else if(style==='ru'){gvGrille(c,g,0,1.62,F-.02,1.9,.2,3);gvGrille(c,g,0,1.34,F+.005,1.5,.18,2);}else gvGrille(c,g,0,1.45,F+.0,1.2,.36,5);
 gvBumper(c,0,1.0,F+.04,2.4,{h:.34});gvArch(c,1.0,zs[0]-(o.twin?2.1:.6),zs[0]+.55,1.28,.46);cbox(g,.8,.03,.5,c.tm,o.tx||0,top+.012,z0+.36,.005);
 if(hi){if(!o.gun)gvHatch(c,g,.5,top-.02,z0+.95,.26,0,.05);gvAer(c,g,-1.05,top,z0+.15,2.0);cyl(g,.08,.08,1.5,mt,-1.0,2.0,z0-.18,'y',12);cyl(g,.1,.1,.8,un,-1.0,2.0,z0-.18,'y',12);}
 if(o.mid){gvTank(c,1,1.0,.95,o.mid,.27,.95);if(hi)gvBox(c,g,.44,.46,.9,-1.0,.98,o.mid,-1);}return z0;}
// box body (shelter) on a truck
function gvShelter(c,z0,z1,y0,y1,hw=1.15){const{g,hi,pt,dk,mt,tm}=c,m=(z0+z1)/2,h=y1-y0;gvBig(c,g,hw*2,h,z1-z0,pt,0,(y0+y1)/2,m,.05);for(const s of[-1,1]){cbox(g,.03,.34,1.0,tm,s*(hw+.012),y0+h*.6,z0+.75,.005);if(!hi)continue;for(const e of[.05,.95])box(g,.03,h-.1,.07,pt,s*(hw+.01),(y0+y1)/2,z0+(z1-z0)*e);const v=gvSide(g,s,[hw,y0+.2],[hw,y1-.15],z1-.65);gvBig(c,v,.7,.45,.06,pt,0,.15,.02,.015);for(let k=0;k<4;k++)box(v,.6,.03,.02,dk,0,.02+k*.09,.055);for(let k=0;k<3;k++)box(g,.03,.05,z1-z0-.2,pt,s*(hw+.008),y0+.08+k*(h-.16)/2,m);}
 cbox(g,1.0,.03,.6,tm,0,y1+.012,z0+.4,.005);cbox(g,.8,.14,.03,tm,0,y1-.16,z0-.012,.004);if(hi){const b=gvBack(g,0,(y0+y1)/2,z0);cbox(b,.85,h-.35,.04,pt,0,-.06,.015,.012);box(b,.05,.25,.05,mt,.3,-.05,.05);box(b,.5,.03,.3,mt,0,-h/2-.35,.05);for(const e of[-.2,.2])box(b,.03,.35,.03,mt,e,-h/2-.18,.05);}}
// machine gun on a ring on a roof
function gvRoofGun(c,x,y,z,yp){const{g,mt,pt}=c;cyl(g,.4,.42,.08,pt,x,y+.03,z-.35,'y',c.S);if(c.hi)cyl(g,.32,.32,.02,c.dk,x,y+.08,z-.35,'y',18);cyl(g,.04,.05,yp-y,mt,x,(y+yp)/2,z,'y',c.lo?5:10);const pv=grp(g,x,yp,z);gvMG(c,pv,{len:1.1});if(c.hi)for(const s of[-1,1])cbox(pv,.26,.36,.025,pt,s*.23,.05,.22,.008).rotation.y=s*.3;return pv;}

DETAIL.ru.aa=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk,gl,gm,cv}=c;gvCoe(c,{style:'ru',F:4.4,B:-4.2,zs:[3.45,2.1,-1.75,-3.05],twin:1,top:2.7});gvBed(c,-4.15,2.4,1.4,1.2);gvArch(c,1.0,-3.65,-1.15,1.42,.46);gvJacks(c,-4.1,1.05);gvJacks(c,.9,1.12);
 gvBig(c,g,2.2,.8,1.3,pt,0,1.82,1.6,.05);if(hi)for(const s of[-1,1]){const q=gvSide(g,s,[1.1,1.5],[1.1,2.15],1.6);for(let k=0;k<6;k++)box(q,1.0,.03,.03,dk,0,-.2+k*.08,.012);}for(const s of[-1,1]){gvBox(c,g,.46,.5,1.5,s*.98,1.02,.0,s);cbox(g,.03,.3,1.0,tm,s*1.215,.98,.0,.005);}gvBig(c,g,1.9,.62,2.0,pt,0,1.74,-1.3,.05);
 // turret: narrow tower, tracking radar in front, flat search radar on top
 const tu=grp(g,0,2.05,-1.3);cyl(tu,.95,1.0,.16,mt,0,.04,0,'y',lo?10:26);gvShell(tu,[[[.4,.12,1.05],[.78,.12,.7],[.82,.12,-.8],[.6,.12,-1.15]],[[.38,.8,.95],[.7,.85,.6],[.76,.9,-.8],[.55,.9,-1.1]],[[.3,1.3,.45],[.55,1.35,.3],[.6,1.38,-.75],[.45,1.38,-1.0]]],pt);
 {const q=grp(tu,0,1.05,.95);q.rotation.x=-.12;cyl(q,.42,.46,.2,pt,0,0,0,'z',lo?10:26);if(hi){cyl(q,.41,.41,.02,cv,0,0,.105,'z',26);for(const s of[-1,1]){box(q,.6,.012,.012,dk,0,s*.13,.12);box(q,.012,.6,.012,dk,s*.13,0,.12);}}}
 cyl(tu,.14,.16,.35,mt,0,1.5,-.6,'y',lo?6:14);const dish=grp(tu,0,2.0,-.6);{const q=grp(dish,0,0,0);q.rotation.x=-.15;gvBig(c,q,1.7,.75,.16,pt,0,0,0,.04);if(hi){cbox(q,1.58,.64,.02,cv,0,0,.09,.01);for(let k=1;k<8;k++)box(q,.012,.64,.012,dk,-.79+k*.2,0,.102);gvBig(c,q,.7,.35,.14,mt,0,0,-.14,.02);}cbox(q,.9,.2,.02,tm,0,.2,-.09,.004);}
 for(const s of[-1,1])cbox(tu,.03,.32,.7,tm,s*.83,.42,-.35,.005);gvEye(c,tu,-.55,1.36,.05,.3,.3,.35);if(hi){gvAer(c,tu,.5,1.34,.32,2);gvHatch(c,tu,.32,1.36,.0,.22,2,.05);}
 const pv=grp(tu,0,.76,0);cyl(pv,.16,.16,2.5,mt,0,0,0,'x',lo?6:14);for(const s of[-1,1]){gvBig(c,pv,.26,.7,1.0,pt,s*1.0,.05,.05,.04);
  // twin 30 mm gun below, six missile tubes outside
  for(const e of[-.09,.09]){gvBar(c,grp(pv,s*1.0+e,-.32,0),[[-.6,.7,.075],[.7,2.35,.045,.04]],gm);if(hi)gvBar(c,grp(pv,s*1.0+e,-.32,0),[[2.25,2.5,.06],[1.2,1.28,.06]],gm);}
  for(let a=0;a<2;a++)for(let b=0;b<3;b++){const x=s*(1.32+a*.23),y=.42-b*.23;cyl(pv,.1,.1,3.1,pt,x,y,.45,'z',lo?6:14);if(hi){cyl(pv,.112,.112,.08,mt,x,y,1.96,'z',14);cyl(pv,.09,.09,.02,cv,x,y,2.0,'z',14);cyl(pv,.112,.112,.08,mt,x,y,-1.06,'z',14);cyl(pv,.08,.08,.02,dk,x,y,-1.102,'z',12);}}
  if(hi)for(const z of[-.6,.4,1.4])cbox(pv,.52,.76,.06,mt,s*1.43,.19,z,.01);}
 return{g:c.root,dish,turret:tu,pivot:pv,mz:[mz(pv,1.43,.2,2.1),mz(pv,1.0,-.32,2.6)],maxE:1.3};};

// ---------------- ballistic and cruise missile launchers: the whole load tips up around its rear end ----------------
DETAIL.us.tel=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk,cv2,rb}=c;
 // tractor, then the long trailer with four big launch cells
 gvCoe(c,{style:'hemtt',F:6.45,B:-.7,zs:[5.45,4.0,1.35,.0],twin:1,top:2.65,mid:2.7});gvArch(c,1.0,-.6,1.95,1.32,.46);gvAxles(c,.99,[-3.3,-4.45,-5.6],.52,.4,{bald:1});gvArch(c,1.0,-6.15,-2.75,1.16,.46);
 for(const s of[-1,1]){gvBig(c,g,.18,.4,9.0,pt,s*.52,1.55,-1.7,.02);if(hi){cbox(g,.18,.9,.2,mt,s*.95,1.0,-1.7,.03);cyl(g,.16,.16,.06,c.st,s*.95,.52,-1.7,'y',12);gvBox(c,g,.42,.5,1.1,s*.98,1.12,-2.3,s);box(g,.4,.35,.02,rb,s*.99,.62,-6.3);gvTail(c,g,s*.95,1.3,-6.25);}}
 gvBed(c,-6.2,2.8,1.78,1.05);gvBig(c,g,2.1,.8,.9,pt,0,2.2,3.75,.04);if(hi){const q=gvSide(g,1,[1.05,1.85],[1.05,2.55],3.75);for(let k=0;k<6;k++)box(q,.7,.03,.03,dk,0,-.2+k*.08,.012);cbox(g,.4,.35,.7,pt,.4,1.98,-6.0,.03);}
 const pv=grp(g,0,2.05,-5.56);gvBig(c,pv,2.3,.16,8.4,mt,0,-.1,3.9,.02);if(hi){for(const s of[-1,1]){cbox(pv,.12,.5,.4,mt,s*.9,-.05,.0,.03);const h=cyl(g,.1,.1,2.6,mt,s*.35,1.86,-2.3,'z',12);h.rotation.x=1.52;}}
 for(const s of[-1,1])for(const e of[0,1]){gvBig(c,pv,1.02,.96,8.3,cv2,s*.55,.5+e*1.0,3.9,.03);cbox(pv,.94,.88,.03,hi?mt:dk,s*.55,.5+e*1.0,8.07,.01);cbox(pv,.8,.74,.03,c.cv,s*.55,.5+e*1.0,8.09,.03);if(hi){box(pv,.02,.74,.02,dk,s*.55,.5+e,8.11);box(pv,.8,.02,.02,dk,s*.55,.5+e,8.11);}}
 if(hi)for(let k=0;k<7;k++){const z=.2+k*1.22;cbox(pv,2.26,2.06,.1,pt,0,1.0,z,.02);}else for(const z of[.2,3.9,7.5])box(pv,2.26,2.06,.12,pt,0,1.0,z);
 for(const s of[-1,1])cbox(pv,.03,.5,1.0,tm,s*1.085,1.0,2.05,.005);cbox(pv,1.2,.03,.9,tm,0,2.0,2.04,.005);cbox(pv,1.2,.2,.03,tm,0,1.8,-.27,.004);
 const m=mz(pv,0,1.0,8.4);return{g:c.root,pivot:pv,mz:[m,m],maxE:1.5};};
// ballistic missile along +z: r radius, l length, n = length of the nose
function gvMissile(c,p,x,y,z,r,l,n,m,fin){const{lo,dk,mt}=c,q=grp(p,x,y,z),R=[[0,r*.92,r*.92,0],[.06,r,r,0],[l-n,r,r,0],[l-n*.6,r*.78,r*.78,0],[l-n*.25,r*.42,r*.42,0],[l,r*.04,r*.04,0]];tube(q,R,m,lo?8:24);if(!lo){for(const k of[.18,.42,.66])cyl(q,r+.006,r+.006,.03,dk,0,0,l*k,'z',24);cyl(q,r*.6,r*.75,.1,dk,0,0,-.03,'z',16);}
 for(let k=0;k<4;k++){const a=k*Math.PI/2+Math.PI/4,f=grp(q,0,0,0);f.rotation.z=a;wing(f,[[r*.95,.75],[r+fin,.35],[r+fin,.05],[r*.95,.05]],.05,.025,m);}return q;}
DETAIL.cn.tel=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk}=c,ms=dm('skin',0x6f7a63);const z0=gvHeavy(c,{kind:'cn',F:6.3,B:-6.0,zs:[5.05,3.5,-2.75,-4.3]});gvBed(c,-6.0,z0-.6,1.5,1.42);gvJacks(c,-5.75);gvJacks(c,.7);
 for(const s of[-1,1]){gvBig(c,g,.55,.55,4.6,pt,s*1.14,1.85,-.2,.04);if(hi){for(let k=0;k<4;k++){const v=gvSide(g,s,[1.415,1.62],[1.415,2.08],-1.95+k*1.15);cbox(v,1.0,.42,.03,pt,0,0,.01,.01);for(const e of[-.3,.3])box(v,.06,.08,.03,mt,e,.16,.03);}gvBox(c,g,.5,.4,1.4,s*1.12,1.78,-4.0,s);}cbox(g,.03,.32,1.1,tm,s*1.44,1.86,-.95,.005);}
 cbox(g,1.2,.16,.03,tm,0,1.62,-6.02,.004);
 // cradle beam with the missile on top
 const pv=grp(g,0,2.2,-5.56);gvBig(c,pv,.8,.22,8.2,pt,0,.02,3.85,.03);for(const z of[.35,2.6,5.0,7.2]){for(const s of[-1,1]){const q=gvBig(c,pv,.1,.62,.3,pt,s*.5,.42,z,.02);q.rotation.z=-s*.25;}gvBig(c,pv,1.0,.12,.3,pt,0,.14,z,.02);}gvBig(c,pv,1.3,.14,.5,mt,0,.0,-.25,.02);if(hi){for(const s of[-1,1]){const h=cyl(g,.1,.1,2.4,mt,s*.45,1.95,-2.4,'z',12);h.rotation.x=1.5;gvBar(c,grp(pv,s*.35,.18,0),[[.2,7.6,.03]],mt);}}
 gvMissile(c,pv,0,.72,.2,.5,9.1,2.6,ms,.45);if(hi)for(const z of[2.6,5.0]){const q=new THREE.Mesh(new THREE.TorusGeometry(.52,.03,6,24),mt);q.position.set(0,.72,z);pv.add(q);}cbox(pv,.5,.03,1.0,tm,0,1.225,1.6,.005);
 const m=mz(pv,0,.72,9.5);return{g:c.root,pivot:pv,mz:[m,m],maxE:1.5};};
DETAIL.ru.tel=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk}=c,ms=dm('skin',0x5c6650);const z0=gvHeavy(c,{kind:'mzkt',F:6.35,B:-6.0,zs:[4.95,3.2,-2.7,-4.45]});gvBed(c,-6.0,z0-.2,1.5,1.46,un);gvJacks(c,-5.8);gvJacks(c,.9);
 // long body, roof doors folded out: one missile raised by the arm, the other in store
 gvBig(c,g,2.9,1.35,1.3,pt,0,2.15,2.95,.06);for(const s of[-1,1]){gvBig(c,g,.1,1.28,8.1,pt,s*1.4,2.14,-1.75,.03);const d=gvBig(c,g,.06,.55,7.8,pt,s*1.53,3.03,-1.8,.02);d.rotation.z=-s*.5;cbox(g,.03,.38,1.2,tm,s*1.462,2.35,-.4,.005);
  if(hi){for(let k=0;k<7;k++){box(g,.03,1.2,.06,pt,s*1.46,2.14,-5.6+k*1.25);}for(let k=0;k<3;k++){const v=gvSide(g,s,[1.45,1.62],[1.45,2.05],-4.95+k*2.5);cbox(v,1.1,.4,.03,pt,0,0,.012,.01);for(const e of[-.35,.35])box(v,.06,.08,.03,mt,e,.14,.03);}for(const z of[-5.2,-1.8,1.6]){const a=cyl(g,.03,.03,.5,mt,s*1.5,2.8,z,'y',6);a.rotation.z=-s*.35;}const q=gvSide(g,s,[1.45,1.9],[1.45,2.6],2.95);for(let k=0;k<6;k++)box(q,.8,.035,.03,dk,0,-.22+k*.09,.012);}}
 gvBig(c,g,2.8,.7,.1,pt,0,1.85,-5.8,.03);cbox(g,1.2,.18,.03,tm,0,1.98,-5.865,.004);cbox(g,1.2,.03,.7,tm,0,2.84,2.95,.005);gvBig(c,g,.12,.5,7.6,un,0,1.75,-1.8,.02);
 gvMissile(c,g,-.68,2.25,-5.3,.46,7.2,2.7,ms,.12);
 const pv=grp(g,0,2.05,-5.56);gvBig(c,pv,.5,.18,6.4,pt,.68,-.32,3.2,.02);gvBig(c,pv,1.3,.2,.3,mt,.35,-.3,-.1,.02);for(const z of[.8,2.9,4.6])gvBig(c,pv,1.0,.16,.22,mt,.68,-.2,z,.02);if(hi)for(const z of[.8,4.2]){const q=new THREE.Mesh(new THREE.TorusGeometry(.48,.03,6,24),mt);q.position.set(.68,.2,z);pv.add(q);}
 gvMissile(c,pv,.68,.2,.2,.46,7.2,2.7,ms,.12);const m=mz(pv,.68,.2,7.5);return{g:c.root,pivot:pv,mz:[m,m],maxE:1.5};};

// ---------------- drone vehicles ----------------
// small four-rotor drone; load = 'rocket' (radio), 'spool' (glass fibre) or none
function gvCopter(c,p,x,y,z,k=1,load){const{un,mt,dk,cv}=c,q=grp(p,x,y,z);q.scale.setScalar(k);box(q,.13,.07,.3,un,0,0,0);box(q,.09,.06,.18,dk,0,.06,-.02);for(const s of[-1,1]){const a=box(q,.035,.02,.62,un,0,.01,0);a.rotation.y=s*.8;}for(const a of[-1,1])for(const b of[-1,1]){if(c.hi)cyl(q,.028,.028,.06,mt,a*.22,.04,b*.215,'y',8);const r=box(q,.27,.008,.028,dk,a*.22,.08,b*.215);r.rotation.y=a*b*.6+.4;}
 if(c.lo)return;box(q,.05,.05,.04,c.gl,0,.03,.165);if(load==='rocket'){cyl(q,.045,.045,.22,dm('plain',0x5b6038),0,-.075,.06,'z',10);cyl(q,.045,.004,.14,dm('plain',0x5b6038),0,-.075,.24,'z',10);}else if(load==='spool'){cyl(q,.075,.095,.24,dm('plain',0xb9b39a),0,-.11,-.04,'z',14);cyl(q,.045,.045,.16,dm('plain',0x5b6038),0,-.06,.14,'z',8);}}
// telescopic mast
function gvMast(c,p,h,r){for(const[a,b,k]of[[0,.45,1],[.42,.75,.78],[.72,1,.56]])cyl(p,r*k,r*k,h*(b-a),c.mt,0,h*(a+b)/2,0,'y',c.lo?6:14);if(c.hi)for(const e of[.45,.75])cyl(p,r*1.25,r*1.25,.06,c.un,0,h*e,0,'y',14);}
function gvPickup(t,lo,k){const c=gv(t,lo),{g,hi,pt,tm,mt,un,dk,cv,cv2,gl}=c,ru=k==='ru',cn=k==='cn',o={F:2.5,B:-2.55,r:.41,X:.8,w:.28,zs:[1.62,-1.48],hw:.95,cw:.85,h0:ru?1.2:1.17,h1:ru?1.14:1.04,roof:ru?1.86:1.78,w0:.92,w1:ru?.62:cn?.42:.32,rz:-.66,rb0:-.72,belt:1.08,low:.5,bed:.88,lamp:!ru,flare:cn,
  doors:[[.02,.9],[-.68,-.02]],win:[[[.1,1.2],[.1,1.64],[ru?.62:.42,1.64],[.74,1.2]],[[-.6,1.2],[-.6,1.64],[.0,1.64],[.0,1.2]]]};
 gvCar(c,o);const T=o.roof;cbox(g,.8,.03,.55,tm,0,T+.012,-.2,.005);for(const s of[-1,1]){cbox(g,.03,.24,.7,tm,s*.965,.78,.1,.005);gvBig(c,g,.07,.36,1.82,pt,s*.915,1.02,-1.62,.02);if(hi)box(g,.1,.03,1.82,un,s*.915,1.21,-1.62);}
 gvBig(c,g,1.86,.36,.07,pt,0,1.02,-2.52,.02);cbox(g,1.0,.2,.03,tm,-.2,1.03,-2.565,.005);gvBig(c,g,1.8,.36,.05,pt,0,1.02,-.76,.01);gvGrille(c,g,0,ru?.92:.88,2.505,ru?1.1:1.15,ru?.22:.26,ru?3:5);gvBumper(c,0,.62,2.58,1.8,{h:.2,lamps:0,m:un});gvBumper(c,0,.6,-2.62,1.7,{h:.14,lamps:0,m:un});
 if(hi){const f=gvOn(g,[2.38,o.h1],[1.05,o.h0]);for(const s of[-1,1])box(f,.02,1.1,.014,dk,s*.5,0,.004);gvJerry(c,g,.68,.9,-1.05,Math.PI/2);
  if(ru){gvWheel(c,g,0,1.32,-.62-.33,.38,.24,1);for(const s of[-1,1])for(const z of[.5,-.5])cyl(g,.02,.02,.4,un,s*.8,T+.2,z,'y',6);}else{for(const z of[.2,-.5])box(g,1.55,.04,.05,un,0,T+.07,z);for(const s of[-1,1])box(g,.05,.05,1.0,un,s*.72,T+.07,-.15);}if(cn)cyl(g,.05,.05,.95,mt,-.93,1.5,.95,'y',10);else if(!ru){box(g,1.1,.08,.1,un,0,T+.13,.25);for(let e=0;e<5;e++)box(g,.16,.05,.02,c.lamp,-.4+e*.2,T+.13,.305);}}
 // frame over the load bed with the drones on top, workplace with screens below
 const Y=1.66;for(const s of[-1,1])for(const z of[-.95,-2.4])cyl(g,.025,.025,Y-.9,un,s*.82,(Y+.9)/2,z,'y',c.lo?4:8);gvBig(c,g,1.8,.05,1.6,pt,0,Y,-1.68,.01);for(const[x,z,l]of[[-.5,-1.3,'rocket'],[.42,-1.3,'rocket'],[-.5,-2.05,'spool'],[.42,-2.05,'spool']])gvCopter(c,g,x,Y+.17,z,1.05,l);
 gvBig(c,g,.6,.42,.5,cv2,-.5,1.1,-2.1,.03);gvBig(c,g,.55,.35,.5,cv,.2,1.07,-2.15,.03);if(hi){for(const e of[0,.4]){const q=cbox(g,.36,.26,.03,un,-.55+e,1.42,-1.75,.01);q.rotation.x=.25;box(q,.31,.21,.01,gl,0,0,-.018);}cbox(g,.5,.34,.4,un,.55,1.06,-1.5,.03);for(let e=0;e<4;e++)box(g,.4,.02,.02,dk,.55,.98+e*.06,-1.705);}
 // two launch tubes for the hunting drones
 for(const e of[0,1]){const q=grp(g,.78-e*.24,1.2,-2.68);q.rotation.x=-1.4;cyl(q,.09,.09,.9,cv2,0,0,.1,'z',c.lo?6:14);if(hi){cyl(q,.1,.1,.05,mt,0,0,.53,'z',14);cyl(q,.075,.075,.01,dk,0,0,.556,'z',12);}}
 // antenna mast behind the cab
 const m=grp(g,.72,.9,-.92);gvMast(c,m,2.55,.055);for(const[y,a]of[[2.35,0],[2.35,Math.PI]]){const q=grp(m,0,y,0);q.rotation.y=a+.4;gvBig(c,q,.34,.4,.07,cv,0,0,.12,.015);}if(hi){for(const e of[-.18,.18])cyl(m,.014,.014,.6,dk,e,2.8,0,'y',6);box(m,.42,.03,.03,un,0,2.5,0);}else cyl(m,.03,.03,.5,dk,0,2.75,0,'y',4);if(hi)gvAer(c,g,-.8,T,-.55,1.7);
 return{g:c.root,mz:[mz(g,0,2.78,-1.5)]};}
DETAIL.us.fpv=(t,lo)=>gvPickup(t,lo,'us');DETAIL.cn.fpv=(t,lo)=>gvPickup(t,lo,'cn');DETAIL.ru.fpv=(t,lo)=>gvPickup(t,lo,'ru');

// jammer: aerials on a turning mast. y = roof, h = mast height
function gvJamMast(c,y,z,h,k){const{g,hi,pt,mt,un,dk,cv,cv2,tm}=c,tu=grp(g,0,y,z);cyl(tu,.34,.4,.16,mt,0,.06,0,'y',c.S);gvMast(c,tu,h,.13);
 if(k==='us'){for(let i=0;i<3;i++){const q=grp(tu,Math.sin(i*2.094)*.3,h-.35,Math.cos(i*2.094)*.3);q.rotation.y=i*2.094;gvBig(c,q,.62,1.15,.16,cv2,0,0,.06,.03);if(hi){cbox(q,.52,1.02,.03,cv,0,0,.15,.01);box(q,.12,.1,.3,mt,0,.0,-.1);}}cyl(tu,.16,.16,.5,cv,0,h+.45,0,'y',c.lo?6:16);cyl(tu,.17,.06,.12,cv,0,h+.76,0,'y',c.lo?6:16);}
 else if(k==='cn'){for(const s of[-1,1]){const q=grp(tu,s*.62,h-.15,0);gvBig(c,q,1.0,1.0,.16,cv2,0,0,0,.03);if(hi){for(const f of[-1,1])for(let a=0;a<4;a++)for(let b=0;b<4;b++)cbox(q,.18,.18,.03,cv,-.34+a*.227,-.34+b*.227,f*.09,.01);}}gvBig(c,tu,2.0,.1,.12,mt,0,h-.1,-.12,.02);gvBig(c,tu,.5,.45,.45,pt,0,h-.85,0,.04);for(const s of[-1,1])cyl(tu,.035,.035,1.0,dk,s*.62,h+.85,0,'y',c.lo?4:8);}
 else{gvBig(c,tu,1.7,.08,.08,mt,0,h-.55,0,.015);for(const s of[-1,1]){const q=grp(tu,s*.8,h-.35,0);// log-periodic aerials: a boom with rods that get shorter
   cyl(q,.03,.03,1.5,mt,0,0,.35,'z',c.lo?4:8);for(let a=0;a<(c.lo?4:8);a++){const l=.95-a*(c.lo?.2:.1);box(q,.022,l,.022,mt,0,0,-.35+a*(c.lo?.45:.2));}gvBig(c,q,.2,.24,.2,pt,0,0,-.3,.02);}cyl(tu,.2,.2,.75,cv,0,h+.32,0,'y',c.lo?6:18);cyl(tu,.2,.08,.12,cv,0,h+.755,0,'y',c.lo?6:18);if(hi)for(const y of[.1,.5])cyl(tu,.21,.21,.03,un,0,h+y,0,'y',18);}
 cbox(tu,.45,.26,.03,tm,0,h*.42,-.15,.005);cbox(tu,.45,.26,.03,tm,0,h*.42,.15,.005);return tu;}
DETAIL.us.jam=(t,lo)=>{const c=gv(t,lo),{g,hi,pt,mt,cv,cv2}=c;gvW8(c,{F:3.35,B:-3.25,top:1.98,nose:1.75,lip:1.3,tw:1.1,hw:1.34,X:1.13,zs:[2.2,1.0,-.75,-1.95],r:.53,driver:.6,panels:[[1.1,.9],[-.4,1.2]],sz:-2.35,pz:.15});
 gvBig(c,g,.7,.42,1.5,pt,-.68,2.18,-1.7,.03);gvBig(c,g,.55,.42,1.0,pt,.78,2.18,-2.3,.03);if(hi){for(let k=0;k<6;k++)box(g,.5,.02,.03,c.dk,-.68,2.4,-2.2+k*.12);for(const s of[-1,1])gvAer(c,g,s*1.0,2.0,-3.0,2.6);gvAer(c,g,1.0,2.0,-.9,2.0);}
 const tu=gvJamMast(c,1.98,-1.48,2.55,'us'),pv=gvRoofGun(c,-.15,1.98,1.15,2.5);return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.45)],maxE:1};};
DETAIL.cn.jam=(t,lo)=>{const c=gv(t,lo),{g,hi,pt}=c;const z0=gvCoe(c,{style:'cn',F:3.35,B:-3.3,zs:[2.4,-1.1,-2.4],top:2.6,gun:1,tx:-.55,mid:.75});gvBed(c,-3.25,1.2,1.3,1.1);gvArch(c,1.0,-3.0,-.5,1.3,.44);gvShelter(c,-3.2,1.1,1.36,2.42,1.15);if(hi){for(const s of[-1,1])gvAer(c,g,s*1.0,2.42,-2.95,2.8);gvBig(c,g,1.4,.25,.7,pt,0,2.52,.45,.03);gvLouv(c,g,0,2.655,.45,1.1,.5,6);}
 const tu=gvJamMast(c,2.42,-1.48,2.2,'cn'),pv=gvRoofGun(c,.5,2.6,2.45,2.98);return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.45)],maxE:1};};
DETAIL.ru.jam=(t,lo)=>{const c=gv(t,lo),{g,hi,pt}=c;gvBonnet(c,{});gvBed(c,-3.3,-.15,1.3,1.1);gvShelter(c,-3.3,-.2,1.36,2.42,1.15);if(hi){for(const s of[-1,1])gvAer(c,g,s*1.0,2.42,-3.1,2.8);gvAer(c,g,-1.0,2.42,-.4,2.4);gvBig(c,g,.7,.28,.7,pt,-.65,2.54,-.7,.03);}
 const tu=gvJamMast(c,2.42,-1.65,2.2,'ru'),pv=gvRoofGun(c,.5,2.55,1.55,2.93);return{g:c.root,turret:tu,pivot:pv,mz:[mz(pv,0,.02,1.45)],maxE:1};};

// drone radar: turning head on a short column, box of hunting drones behind the cab
function gvRadar(c,y,z,k){const{g,hi,pt,mt,un,dk,cv,tm}=c;cyl(g,.26,.34,.9,mt,0,y-.45,z,'y',c.S);const d=grp(g,0,y,z);cyl(d,.34,.34,.14,un,0,.02,0,'y',c.S);
 const face=(q,w,h,nx,ny)=>{gvBig(c,q,w,h,.2,pt,0,0,0,.035);cbox(q,w-.12,h-.12,.025,hi?cv:cv,0,0,.105,.008);if(hi){for(let a=1;a<nx;a++)box(q,.012,h-.12,.01,dk,-(w-.12)/2+a*(w-.12)/nx,0,.12);for(let b=1;b<ny;b++)box(q,w-.12,.012,.01,dk,0,-(h-.12)/2+b*(h-.12)/ny,.12);}};
 if(k==='us'){const q=grp(d,0,.72,.14);q.rotation.x=-.16;face(q,1.5,1.25,6,5);gvBig(c,q,1.0,.8,.3,pt,0,-.05,-.22,.04);if(hi){for(let e=0;e<5;e++)box(q,.8,.03,.03,dk,0,-.3+e*.12,-.38);}cbox(q,.7,.2,.03,tm,0,.25,-.385,.004);for(const s of[-1,1])gvBig(c,d,.1,.7,.22,mt,s*.62,.35,-.02,.02);}
 else if(k==='cn'){for(const f of[0,Math.PI]){const h=grp(d,0,0,0);h.rotation.y=f;const q=grp(h,0,.75,.3);q.rotation.x=-.2;face(q,1.9,.95,8,3);}gvBig(c,d,1.0,.9,.36,pt,0,.55,0,.03);cbox(d,1.0,.03,.3,tm,0,1.26,0,.005);cyl(d,.03,.03,.5,mt,0,1.45,0,'y',c.lo?4:8);}
 else{for(let i=0;i<4;i++){const h=grp(d,0,0,0);h.rotation.y=i*Math.PI/2+Math.PI/4;for(const b of[0,1]){const q=grp(h,0,.42+b*.66,.46);face(q,.78,.62,4,3);}}gvBig(c,d,.62,1.4,.62,un,0,.75,0,.02);cbox(d,.6,.03,.6,tm,0,1.46,0,.005);cyl(d,.14,.14,.18,mt,0,1.56,0,'y',c.S);}
 return d;}
// upright tubes the hunting drones are shot from
function gvHunters(c,x,y,z,n=3,m=2){const{g,hi,cv2,mt,dk,cv}=c;const q=grp(g,x,y,z);q.rotation.x=-Math.PI/2+.22;gvBig(c,q,n*.27+.1,m*.27+.1,.85,cv2,0,0,0,.03);for(let a=0;a<n;a++)for(let b=0;b<m;b++){const X=(a-(n-1)/2)*.27,Y=(b-(m-1)/2)*.27;cyl(q,.115,.115,.05,hi?mt:dk,X,Y,.44,'z',c.lo?6:14);if(hi)cyl(q,.095,.095,.02,cv,X,Y,.46,'z',14);}}
DETAIL.us.dradar=(t,lo)=>{const c=gv(t,lo),{g,hi,pt}=c;gvFmtv(c,{F:3.35,B:-3.3,zs:[2.4,-1.9],gun:1});gvBed(c,-3.25,1.2,1.24,1.08);gvArch(c,1.0,-2.5,-1.3,1.28,.44);gvShelter(c,-3.2,-.45,1.29,2.25,1.08);if(hi){cbox(g,.6,.5,.5,pt,.65,1.55,1.0,.03);cbox(g,1.9,.45,.3,pt,0,1.52,-.2,.03);}
 gvHunters(c,-.2,1.75,.45,4,2);const d=gvRadar(c,3.15,-1.48,'us'),pv=gvRoofGun(c,-.55,2.72,2.3,3.08);return{g:c.root,dish:d,pivot:pv,mz:[mz(pv,0,.02,1.45),mz(g,-.2,2.5,.35)],maxE:1};};
DETAIL.cn.dradar=(t,lo)=>{const c=gv(t,lo),{g,hi,pt}=c;gvCoe(c,{style:'cn',F:3.35,B:-3.3,zs:[2.4,-1.1,-2.4],top:2.6,gun:1,tx:.55,mid:.75});gvBed(c,-3.25,1.2,1.3,1.1);gvArch(c,1.0,-3.0,-.5,1.3,.44);gvShelter(c,-3.2,-.55,1.36,2.25,1.12);gvJacks(c,-3.1,1.1);if(hi)gvBox(c,g,2.0,.4,.35,0,1.55,1.0);
 gvHunters(c,0,1.8,.25,5,2);const d=gvRadar(c,3.15,-1.7,'cn'),pv=gvRoofGun(c,-.5,2.6,2.45,2.98);return{g:c.root,dish:d,pivot:pv,mz:[mz(pv,0,.02,1.45),mz(g,0,2.55,.15)],maxE:1};};
DETAIL.ru.dradar=(t,lo)=>{const c=gv(t,lo),{g,hi,pt}=c;gvCoe(c,{style:'ru',F:3.35,B:-3.3,zs:[2.4,-1.1,-2.4],top:2.6,gun:1,tx:.55,mid:.75});gvBed(c,-3.25,1.2,1.3,1.1);gvArch(c,1.0,-3.0,-.5,1.3,.44);gvShelter(c,-3.2,-.7,1.36,2.2,1.12);if(hi){gvBox(c,g,.8,.6,.8,.65,1.65,.7);gvWheel(c,g,.62,1.85,-.2,.55,.3,1);}
 gvHunters(c,-.45,1.8,.35,3,2);const d=gvRadar(c,3.1,-1.7,'ru'),pv=gvRoofGun(c,-.5,2.6,2.45,2.98);return{g:c.root,dish:d,pivot:pv,mz:[mz(pv,0,.02,1.45),mz(g,-.45,2.55,.25)],maxE:1};};

// long-range one-way drone, delta wing with fins at the tips and a propeller behind
function gvDelta(c,p,x,y,z,k,col){const{hi,lo,dk,un,mt,tm}=c,q=grp(p,x,y,z),m=dm('skin',col),W=k==='cn'?1.12:k==='us'?1.02:1.14;
 wing(q,[[0,k==='us'?1.0:1.25],[W,-1.05],[W,-1.42],[-W,-1.42],[-W,-1.05]],.16,.16,m);tube(q,[[-1.5,.13,.13,.03,0,2.4],[-.9,.18,.18,.04,0,2.4],[.9,.18,.18,.03,0,2.2],[1.45,.13,.13,.02],[1.7,.03,.03,.01]],m,lo?6:14);
 for(const s of[-1,1]){const f=box(q,.03,.42,.36,m,s*W,.02,-1.24);box(q,.034,.16,.36,tm,s*W,.15,-1.24);}if(lo)return;cyl(q,.1,.12,.2,un,0,.03,-1.58,'z',10);const pr=box(q,.62,.05,.02,dk,0,.03,-1.7);pr.rotation.z=.4;for(const s of[-1,1])box(q,W*.8,.012,.02,dk,s*W*.5,.045,-1.2);cyl(q,.183,.183,.02,dk,0,.03,1.0,'z',14);}
// rack of five on a truck
function gvKamRack(c,k,col){const{g,hi,pt,mt,un,tm,cv2}=c,N=5,D=.4,y0=1.62;
 for(let i=0;i<N;i++){const q=grp(g,0,y0+i*D,-1.45);q.rotation.x=-.13;for(const s of[-1,1]){gvBig(c,q,.08,.07,3.5,pt,s*.62,-.13,0,.01);if(hi)box(q,.05,.05,3.4,mt,s*.2,-.13,0);}if(hi)for(const z of[-1.6,0,1.6])box(q,2.36,.05,.07,pt,0,-.15,z);gvDelta(c,q,0,.06,-.05,k,col);}
 for(const s of[-1,1])for(const z of[-3.15,.25]){gvBig(c,g,.1,2.35,.12,pt,s*1.24,2.45,z,.02);}for(const z of[-3.15,.25])gvBig(c,g,2.56,.1,.12,pt,0,3.66,z,.02);for(const s of[-1,1]){gvBig(c,g,.1,.1,3.5,pt,s*1.24,3.66,-1.45,.02);if(hi){for(const e of[-1,1]){const l=Math.hypot(3.3,2.1),b=box(g,.04,.05,l,mt,s*1.25,2.5,-1.45);b.rotation.x=e*Math.atan2(2.1,3.3);}cbox(g,.06,.06,3.4,pt,s*1.24,2.5,-1.45,.01);}
  cbox(g,.03,.34,1.1,tm,s*1.3,1.62,-1.45,.005);}cbox(g,1.2,.2,.03,tm,0,3.6,-3.225,.005);cbox(g,1.0,.03,.3,tm,0,3.725,.25,.005);
 if(k==='cn'){for(const s of[-1,1])gvBig(c,g,.05,1.0,3.3,pt,s*1.27,3.12,-1.45,.01);}else if(k==='us'&&hi){for(const s of[-1,1])cyl(g,.06,.06,1.7,mt,s*.9,1.7,.6,'y',10).rotation.x=.5;}}
DETAIL.us.kam=(t,lo)=>{const c=gv(t,lo),{g,hi}=c;gvFmtv(c,{F:3.9,B:-3.85,zs:[2.95,-1.7,-3.0]});gvBed(c,-3.8,1.6,1.24,1.15);gvArch(c,1.0,-3.6,-1.1,1.28,.44);gvKamRack(c,'us',0x7f8583);if(hi)gvBox(c,g,1.8,.6,.5,0,1.6,1.25);return{g:c.root,mz:[mz(g,0,3.9,.9)]};};
DETAIL.cn.kam=(t,lo)=>{const c=gv(t,lo),{g,hi}=c;gvCoe(c,{style:'cn',F:3.9,B:-3.85,zs:[2.95,-1.7,-3.0],top:2.65,mid:.9});gvBed(c,-3.8,1.6,1.3,1.15);gvArch(c,1.0,-3.6,-1.1,1.32,.44);gvKamRack(c,'cn',0x8f9282);if(hi)gvBox(c,g,1.8,.6,.5,0,1.65,1.25);return{g:c.root,mz:[mz(g,0,3.9,.9)]};};
DETAIL.ru.kam=(t,lo)=>{const c=gv(t,lo),{g,hi}=c;gvCoe(c,{style:'ru',F:3.9,B:-3.85,zs:[2.95,-1.7,-3.0],top:2.7,mid:.9});gvBed(c,-3.8,1.6,1.3,1.15);gvArch(c,1.0,-3.6,-1.1,1.32,.44);gvKamRack(c,'ru',0x3c4042);if(hi){gvWheel(c,g,.35,1.9,1.35,.56,.32,1);gvBox(c,g,.7,.7,.5,-.6,1.7,1.3);}return{g:c.root,mz:[mz(g,0,3.9,.9)]};};
