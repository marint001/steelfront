'use strict';
// ================= detailed models =================
// Used by the Godot version only. `DETAIL.<faction>.<unit>(team, lo)` builds one unit twice: lo=false close up, lo=true for
// far away (same outline, a few hundred triangles). tools/export_godot.mjs writes both to godot/data/detail.bin and
// godot/scripts/models.gd switches between them by distance. A unit without an entry here keeps its simple model.
// Sizes are real metres; the finished model is scaled by `K` to fit the soldiers. +x is the vehicle's left, +z the front.
// Paint is one flat colour here: camouflage, dust and grain come from the shader godot/scripts/paint.gdshader.
// Entries: `DETAIL.us.tank`, Cold War units `DETAIL.us.tank_old`, structures and drones by their own name. A builder returns what the
// simple builder returns (same moving parts, same number of muzzles) and may add `camo:[a,b]`, `camoScale` (4 = small spots), `dust` (0..1) and `panel` (panel lines of aircraft, see paint.gdshaderinc).
// Shared helpers and the Abrams are here; the rest is in detail_ground.js, detail_air.js and detail_misc.js.
// `node tools/preview_model.mjs us.tank` draws a model from all sides and checks it, without Godot.
// kinds: team = the side's colour, paint = camouflaged, skin = one smooth colour (aircraft, ships), clear = canopy glass one can look through (only inside a group returned as `canopy`), plain = matt single colour
const DKIND={team:0,metal:1,rubber:2,glass:3,paint:4,plain:5,skin:6,clear:7};
const dmats={};
function dm(kind,c){const k=kind+c;if(!dmats[k]){dmats[k]=new THREE.MeshLambertMaterial({color:c});dmats[k].userData.kind=DKIND[kind];}return dmats[k];}
// a solid through several outlines with the same number of points; faces are turned away from the middle, so keep it convex
function loft(p,rings,m){const v=[],n=rings[0].length,o=new THREE.Vector3(),V=a=>new THREE.Vector3(a[0],a[1],a[2]),R=rings.map(r=>r.map(V));let q=0;for(const r of R)for(const a of r){o.add(a);q++;}o.multiplyScalar(1/q);
 const tri=(a,b,c)=>{const u=b.clone().sub(a).cross(c.clone().sub(a));if(u.lengthSq()<1e-12)return;const mid=a.clone().add(b).add(c).multiplyScalar(1/3).sub(o);const L=u.dot(mid)<0?[a,c,b]:[a,b,c];for(const x of L)v.push(x.x,x.y,x.z);};
 for(let i=0;i<R.length-1;i++)for(let j=0;j<n;j++){const k=(j+1)%n;tri(R[i][j],R[i][k],R[i+1][k]);tri(R[i][j],R[i+1][k],R[i+1][j]);}
 for(const r of[R[0],R[R.length-1]]){for(let j=1;j<n-1;j++)tri(r[0],r[j],r[j+1]);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.computeVertexNormals();const M=new THREE.Mesh(g,m);p.add(M);return M;}
// side view outline [[z,y],...] pushed out from x0 to x1, with a bevel of b on both ends
function prism(p,prof,x0,x1,m,b){const cz=prof.reduce((s,q)=>s+q[0],0)/prof.length,cyy=prof.reduce((s,q)=>s+q[1],0)/prof.length,at=(x,k)=>prof.map(([z,y])=>[x,y+Math.sign(cyy-y)*k,z+Math.sign(cz-z)*k]);
 return loft(p,b?[at(x0,b),at(x0+b,0),at(x1-b,0),at(x1,b)]:[at(x0,0),at(x1,0)],m);}
// round or oval body through rings along z: [[z,halfWidth,halfHeight,centreY,centreX?,squareness?],...]; squareness 2 = ellipse, 4+ = rounded box
function tube(p,R,m,seg=20,smooth=true){const v=[],ix=[],g=new THREE.BufferGeometry();const at=(q,j)=>{const a=j/seg*Math.PI*2,e=2/(q[5]||2),c=Math.cos(a),s=Math.sin(a);return[(q[4]||0)+Math.sign(c)*Math.pow(Math.abs(c),e)*q[1],(q[3]||0)+Math.sign(s)*Math.pow(Math.abs(s),e)*q[2],q[0]];};
 const L=R[0][0]<R[R.length-1][0]?R:R.slice().reverse();for(const q of L)for(let j=0;j<seg;j++)v.push(...at(q,j));
 for(let i=0;i<L.length-1;i++)for(let j=0;j<seg;j++){const k=(j+1)%seg,a=i*seg+j,b=i*seg+k,c=a+seg,d=b+seg;ix.push(a,b,d,a,d,c);}
 for(const[q,o]of[[L[0],1],[L[L.length-1],0]]){if(q[1]<.002)continue;const b=v.length/3;for(let j=0;j<seg;j++)v.push(...at(q,j));for(let j=1;j<seg-1;j++)o?ix.push(b,b+j+1,b+j):ix.push(b,b+j,b+j+1);}
 g.setAttribute('position',new THREE.Float32BufferAttribute(v,3));g.setIndex(ix);let G=g;if(!smooth)G=g.toNonIndexed();G.computeVertexNormals();const M=new THREE.Mesh(G,m);p.add(M);return M;}
// wing, tail or fin: outline seen from above [[x,z],...] in order around the edge, thickness t0 at the root (x nearest 0) and t1 at the tip,
// with a sharp edge. Convex outlines only. Stand it up with rotation.z for fins.
function wing(p,pts,t0,t1,m,x=0,y=0,z=0){const mx=pts.reduce((s,q)=>s+q[0],0)/pts.length,mz2=pts.reduce((s,q)=>s+q[1],0)/pts.length,w=Math.max(...pts.map(q=>Math.abs(q[0])))||1,ch=pts.map(([X,Z])=>[X+(mx-X)*.06,Z+(mz2-Z)*.16,(t0+(t1-t0)*Math.abs(X)/w)/2]);
 const M=loft(p,[ch.map(q=>[q[0],q[2],q[1]]),pts.map(q=>[q[0],0,q[1]]),ch.map(q=>[q[0],-q[2],q[1]])],m);M.position.set(x,y,z);return M;}
function box(p,w,h,d,m,x,y,z){const M=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);M.position.set(x||0,y||0,z||0);p.add(M);return M;}
// box with bevelled edges: the bevels catch the light
function cbox(p,w,h,d,m,x,y,z,b=.025){const a=w/2,c=d/2,f=k=>{const X=a-k,Z=c-k;return[[X-b,Z],[X,Z-b],[X,b-Z],[X-b,-Z],[b-X,-Z],[-X,b-Z],[-X,Z-b],[b-X,Z]];},r=(k,Y)=>f(k).map(q=>[q[0],Y,q[1]]);
 const M=loft(p,[r(b,-h/2),r(0,-h/2+b),r(0,h/2-b),r(b,h/2)],m);M.position.set(x||0,y||0,z||0);return M;}
// cylinder along an axis; r2 is the radius at the far end
function cyl(p,r1,r2,l,m,x,y,z,ax='y',seg=16){const M=new THREE.Mesh(new THREE.CylinderGeometry(r2,r1,l,seg),m);M.position.set(x,y,z);if(ax==='z')M.rotation.x=Math.PI/2;if(ax==='x')M.rotation.z=-Math.PI/2;p.add(M);return M;}
// the path of a track around its wheels: convex outline of circles [z,y,r], as evenly spaced [z,y,angle]
function trackPath(C,step){const P=[];for(const[z,y,r]of C)for(let i=0;i<48;i++){const a=i/48*Math.PI*2;P.push([z+Math.cos(a)*r,y+Math.sin(a)*r]);}P.sort((a,b)=>a[0]-b[0]||a[1]-b[1]);
 const half=L=>{const h=[];for(const q of L){while(h.length>1){const a=h[h.length-2],b=h[h.length-1];if((b[0]-a[0])*(q[1]-a[1])-(b[1]-a[1])*(q[0]-a[0])<=0)h.pop();else break;}h.push(q);}h.pop();return h;};
 const H=[...half(P),...half(P.slice().reverse())];if(!step)return H;let len=0;const S=H.map((a,i)=>{const b=H[(i+1)%H.length],l=Math.hypot(b[0]-a[0],b[1]-a[1]);len+=l;return l;});const n=Math.round(len/step),out=[];let i=0,s=0;
 for(let k=0;k<n;k++){const d=k*len/n;while(s+S[i]<d){s+=S[i];i++;}const a=H[i],b=H[(i+1)%H.length],t=(d-s)/S[i];out.push([a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,Math.atan2(b[1]-a[1],b[0]-a[0])]);}return out;}
// what turns when the vehicle drives (moved by the shader, see paint.gdshaderinc): the parts added to p since child n0 are one wheel around the
// x axis through (x,y,z) with radius r; the parts of a track link slide to the link before it. Turned parts (a spare wheel) are left alone.
function spinTag(p,n0,x,y,z,r,steer=0){const s={p,x,y,z,r,steer};for(const c of p.children.slice(n0))c.traverse(o=>{o.userData.spin=s;});}
// a walking leg: everything from child n0 on hangs on the hip (y,z); with a knee it also bends there. rest: how far forward the leg stands in the model, in radians
function legTag(p,n0,hip,rest,phase,knee){const s={p,x:0,y:hip[0],z:hip[1],leg:true,rest,phase,knee};for(const c of p.children.slice(n0))c.traverse(o=>{o.userData.spin=s;});}
function linkTag(p,x,L){const len=L.reduce((s,q,i)=>{const b=L[(i+1)%L.length];return s+Math.hypot(b[0]-q[0],b[1]-q[1]);},0);return(l,i)=>{const s={p,x,y:L[i][1],z:L[i][0],a:L[i][2],prev:L[(i+L.length-1)%L.length],step:len/L.length};l.traverse(o=>{o.userData.spin=s;});};}
const mirror=L=>[...L,...L.slice().reverse().map(q=>[-q[0],q[1],q[2]])]; // left half of an outline -> whole outline

const DETAIL={camo:{us:[0x4a3a2a,0x22241d]},us:{},cn:{},ru:{}}; // camo: the two colours painted over the body colour

// ---------------- M1A2 Abrams ----------------
DETAIL.us.tank=(t,lo)=>{
 const P=pal(t),root=new THREE.Group(),K=1.08,g=grp(root);g.scale.setScalar(K);
 const pt=dm('paint',P.body),tm=dm('team',P.acc),mt=dm('metal',0x3b3d3a),st=dm('metal',0x484a45),dk=dm('plain',0x14150f),rb=dm('rubber',0x1d1d1b),tr=dm('rubber',0x34322d),gl=dm('glass',0x1b2a33),cv=dm('plain',0x59583f),cv2=dm('plain',0x3f4632),wd=dm('plain',0x6b5a3c);
 const S=lo?8:18,hi=!lo;
 // --- hull: tub between the tracks, upper hull with the long flat front plate, raised engine deck
 prism(g,[[-3.55,.52],[-3.78,.85],[-3.78,1.1],[3.2,1.1],[3.58,.94],[2.95,.47],[-3.2,.47]],-1.08,1.08,pt);
 prism(g,[[-3.82,1.04],[-3.82,1.5],[1.55,1.45],[3.74,1.1],[3.74,1.02]],-1.74,1.74,pt,hi?.035:0);
 cbox(g,3.0,.12,1.9,pt,0,1.54,-2.8,lo?.001:.03);
 const W=[];for(let i=0;i<7;i++)W.push(2.36-i*.77);const circ=[[3.13,.74,.33],[W[0],.36,.35],[W[6],.36,.35],[-3.16,.74,.33]];
 for(const s of[-1,1]){const x=s*1.42;
  if(lo){prism(g,trackPath(circ).filter((q,i)=>i%5===0),x-.31,x+.31,tr);for(const z of W)cyl(g,.3,.3,.06,pt,s*1.75,.36,z,'x',8);prism(g,[[3.4,.7],[3.4,1.42],[-3.45,1.42],[-3.45,.95],[-2.6,.66]],s*1.76-.03,s*1.76+.03,pt);continue;}
  // running gear: seven double road wheels, idler in front, toothed sprocket at the back
  for(const z of W){const n0=g.children.length;cyl(g,.32,.32,.2,rb,x+s*.19,.36,z,'x',22);cyl(g,.32,.32,.2,rb,x-s*.19,.36,z,'x',10);cyl(g,.25,.25,.02,pt,x+s*.295,.36,z,'x',18);cyl(g,.2,.13,.05,pt,x+s*.325,.36,z,'x',14);cyl(g,.09,.07,.07,mt,x+s*.37,.36,z,'x',10);
   for(let k=0;k<8;k++){const a=k*Math.PI/4;box(g,.02,.03,.03,mt,x+s*.31,.36+Math.sin(a)*.215,z+Math.cos(a)*.215);}
   spinTag(g,n0,x,.36,z,.35);const arm=box(g,.1,.12,.5,mt,s*1.1,.5,z+.2);arm.rotation.x=.45;}
  let n0=g.children.length;cyl(g,.29,.29,.5,pt,x,.74,3.13,'x',20);cyl(g,.12,.09,.08,mt,x+s*.28,.74,3.13,'x',10);spinTag(g,n0,x,.74,3.13,.33);n0=g.children.length;
  cyl(g,.27,.27,.52,mt,x,.74,-3.16,'x',20);cyl(g,.14,.1,.1,pt,x+s*.3,.74,-3.16,'x',12);for(const e of[-.24,.24])for(let k=0;k<11;k++){const a=k/11*Math.PI*2,q=box(g,.05,.1,.07,st,x+e,.74+Math.sin(a)*.31,-3.16+Math.cos(a)*.31);q.rotation.x=-a+Math.PI/2;}
  spinTag(g,n0,x,.74,-3.16,.33);
  // track links; pads and guide horns only where they can be seen
  const T=trackPath(circ,.165),tag=linkTag(g,x,T);for(const[i,[z,y,a]]of T.entries()){const l=grp(g,x,y,z);l.rotation.x=-a;box(l,.64,.045,.125,tr);if(y<.98)box(l,.54,.03,.09,rb,0,-.035);if(Math.abs(z)>2.7&&y<1.03)box(l,.05,.1,.06,st,0,.06);tag(l,i);}
  // side skirts: seven plates, the first two are thick armour
  for(let i=0;i<7;i++){const z=2.9-i*.965,th=i<2?.085:.045,last=i===6,h=last?.44:.74,yy=last?1.18:1.03;cbox(g,th,h,.945,pt,s*(1.755+th/2),yy,z,.015);
   for(const e of[-.38,.38])for(const f of last?[.12]:[-.27,.27])cyl(g,.02,.02,.02,mt,s*(1.755+th),yy+f,z+e,'x',5);box(g,.03,.05,.3,mt,s*1.79,1.41,z);}
  cbox(g,.14,.05,6.75,pt,s*1.71,1.43,.0,.015);
  cbox(g,.66,.035,.24,pt,s*1.42,1.055,3.82,.01).rotation.x=.25;box(g,.62,.3,.025,rb,s*1.42,.88,3.93);box(g,.62,.4,.025,rb,s*1.42,.86,-3.9);
 }
 cbox(g,.62,.03,.5,tm,1.2,1.612,-2.5,.005);
 if(hi){
  // front plate: driver's hatch with periscopes, headlights with guards, tow eyes, spare cable, weld seams
  const f=grp(g,0,1.452,1.55);f.rotation.x=.158;cbox(f,.82,.05,.62,pt,0,.02,.52,.02);cbox(f,.5,.04,.4,pt,0,.06,.45,.015);for(const[x,r]of[[-.24,.35],[0,0],[.24,-.35]]){const q=cbox(f,.2,.09,.1,pt,x,.07,.86,.012);q.rotation.y=-r;const w=box(f,.15,.05,.02,gl,x-Math.sin(r)*.052,.08,.86+Math.cos(r)*.052);w.rotation.y=-r;}
  box(f,.02,.012,2.1,dk,.62,.0,1.05);box(f,.02,.012,2.1,dk,-.62,.0,1.05);box(f,3.3,.012,.02,dk,0,0,.12);cbox(f,2.9,.06,.05,pt,0,.03,1.25,.01);
  for(const s of[-1,1]){cbox(f,.42,.14,.16,pt,s*1.2,.08,1.62,.02);for(const e of[-.1,.1])cyl(f,.065,.065,.04,dm('glass',0xc9d2d4),s*1.2+e,.09,1.71,'z',12);for(const e of[-.24,0,.24])box(f,.02,.2,.02,mt,s*1.2+e,.1,1.79);box(f,.52,.02,.02,mt,s*1.2,.2,1.79);
   for(const z of[3.62])for(const e of[.62]){cbox(g,.09,.2,.2,st,s*e,.86,z-.05,.02);cyl(g,.05,.05,.13,dk,s*e,.86,z,'x',8);}cyl(f,.02,.02,1.5,st,s*1.55,.03,.75,'z',6);
   cyl(g,.11,.11,.03,pt,s*1.35,1.51,-1.35,'y',12);cbox(g,.3,.05,.3,pt,s*1.42,1.5,.9,.01);box(g,.02,.01,2.6,dk,s*1.12,1.482,-.2);}
  // engine deck: access doors and grilles
  for(const s of[-1,1]){box(g,1.15,.02,.62,dk,s*.72,1.6,-3.35);for(let k=0;k<9;k++){const q=box(g,1.15,.012,.055,pt,s*.72,1.615,-3.62+k*.068);q.rotation.x=.5;}box(g,.03,.03,.66,pt,s*.72,1.615,-3.35);cbox(g,.95,.03,.72,pt,s*.55,1.605,-2.42,.01);for(const e of[-.3,.3])box(g,.12,.03,.03,mt,s*.55+e,1.63,-2.1);}
  box(g,3.02,.012,.02,dk,0,1.605,-2.9);
  // back plate: exhaust grille, lights, tow hooks, crew telephone
  box(g,2.7,.36,.02,dk,0,1.28,-3.825);for(let k=0;k<6;k++){const q=box(g,2.7,.02,.06,pt,0,1.13+k*.06,-3.85);q.rotation.x=-.5;}for(const x of[-1.35,-.45,.45,1.35])box(g,.05,.38,.07,pt,x,1.28,-3.85);
  for(const s of[-1,1]){cbox(g,.2,.12,.07,pt,s*1.58,1.32,-3.85,.015);box(g,.07,.06,.02,dm('glass',0x7a1712),s*1.62,1.32,-3.89);box(g,.05,.06,.02,dm('glass',0xc9d2d4),s*1.54,1.32,-3.89);cbox(g,.09,.2,.16,st,s*.62,.82,-3.8,.02);cbox(g,.5,.3,.03,pt,s*.72,.78,-3.76,.01);}
  cbox(g,.16,.22,.1,pt,1.28,.92,-3.82,.015);cyl(g,.09,.09,.14,st,0,.72,-3.82,'z',10);
  for(const s of[-1,1])cyl(g,.024,.024,3.4,st,s*1.6,1.52,-1.0,'z',6);
 }
 // --- turret
 const tu=grp(g,0,1.5,-.1);cyl(tu,1.1,1.1,.12,mt,0,.04,0,'y',lo?10:28);
 const A=[[.45,.14,2.02],[1.55,.14,1.38],[1.74,.14,.92],[1.74,.14,-1.0],[1.5,.14,-2.6]],B=[[.5,.7,1.72],[1.34,.76,1.16],[1.47,.79,.78],[1.47,.82,-1.0],[1.3,.82,-2.52]],inn=(L,k,y)=>L.map(q=>[q[0]-k,q[1]+y,q[2]-Math.sign(q[2])*k]);
 loft(tu,(lo?[A,B]:[inn(A,.12,-.08),A,B,inn(B,.05,.035)]).map(mirror),pt);
 const R=.84; // roof height
 for(const s of[-1,1]){cbox(tu,.03,.26,.8,tm,s*1.66,.44,-1.55,.005).rotation.z=s*.38;}
 cbox(tu,1.5,.03,.5,tm,0,R+.035,-2.2,.005);
 cbox(tu,.6,.34,.72,pt,-.78,R+.14,.98,lo?.001:.03); // gunner's sight
 cyl(tu,.45,.45,.1,pt,-.62,R+.05,0,'y',S);cyl(tu,.4,.4,.08,pt,.66,R+.04,-.05,'y',S);
 if(lo){cbox(tu,2.5,.42,.6,cv2,0,.42,-2.95,.001);cbox(tu,.3,.3,.3,mt,-.62,R+.3,.1,.001);cyl(tu,.18,.18,.4,pt,.64,R+.2,.78,'y',8);}
 else{
  for(const x of[-.92,-.64]){box(tu,.22,.18,.02,gl,x,R+.16,1.345);}cbox(tu,.64,.04,.2,pt,-.78,R+.33,1.33,.01);box(tu,.02,.24,.12,pt,-.78,R+.15,1.38);cbox(tu,.3,.1,.4,pt,-.78,R+.36,.85,.02);
  // commander's sight
  cyl(tu,.23,.23,.1,pt,.64,R+.05,.8);cyl(tu,.18,.18,.3,pt,.64,R+.24,.8);cyl(tu,.18,.12,.05,pt,.64,R+.415,.8);box(tu,.2,.17,.04,gl,.64,R+.27,.965);cbox(tu,.27,.24,.05,pt,.64,R+.27,.95,.02);box(tu,.19,.16,.02,gl,.64,R+.27,.982);
  // hatches with periscopes
  for(let k=0;k<8;k++){const a=k*Math.PI/4+.39,q=grp(tu,-.62+Math.sin(a)*.4,R+.12,Math.cos(a)*.4);q.rotation.y=a;cbox(q,.17,.1,.1,pt,0,0,0,.012);box(q,.12,.055,.02,gl,0,.01,.05);}
  cyl(tu,.3,.27,.06,pt,-.62,R+.15,0,'y',20);box(tu,.16,.03,.03,mt,-.62,R+.2,.08);cyl(tu,.31,.28,.05,pt,.66,R+.105,-.05,'y',20);box(tu,.16,.03,.03,mt,.66,R+.15,.05);cbox(tu,.2,.1,.12,pt,.66,R+.11,.3,.015);box(tu,.14,.05,.02,gl,.66,R+.12,.365);for(const x of[-.62,.66])cbox(tu,.24,.06,.1,mt,x,R+.1,-.44,.01);
  // remote .50 cal behind the commander's sight, loader's M240 with shield
  const w=grp(tu,-.62,R+.2,-.62);cyl(w,.13,.13,.16,pt,0,.02,0);cbox(w,.34,.1,.34,pt,0,.13,0,.02);cbox(w,.05,.26,.28,pt,.16,.27,.02,.01);cbox(w,.05,.26,.28,pt,-.16,.27,.02,.01);cbox(w,.13,.15,.62,mt,0,.36,.05,.015);cyl(w,.034,.034,.5,mt,0,.37,.6,'z',10);cyl(w,.02,.02,.5,mt,0,.37,1.05,'z',8);cbox(w,.2,.18,.3,cv2,.29,.32,.02,.015);cbox(w,.18,.18,.3,pt,-.3,.36,.12,.02);box(w,.12,.11,.02,gl,-.3,.37,.275);
  const l=grp(tu,.66,R+.2,.42);cyl(l,.03,.03,.24,mt,0,0,0,'y',8);cbox(l,.08,.12,.5,mt,0,.15,.05,.01);cyl(l,.016,.016,.55,mt,0,.17,.55,'z',8);cbox(l,.14,.13,.18,cv2,.13,.13,.05,.01);for(const s of[-1,1]){const q=cbox(l,.3,.34,.025,pt,s*.24,.19,.22,.008);q.rotation.y=s*.35;}
  // roof: ammunition blow-off panels, seams, lifting eyes, wind sensor, aerials
  for(const x of[-.86,0,.86]){cbox(tu,.78,.03,.95,pt,x,R+.02,-1.55,.01);for(const a of[-.32,.32])for(const b of[-.4,0,.4])box(tu,.03,.02,.03,mt,x+a,R+.04,-1.55+b);}
  box(tu,2.7,.01,.02,dk,0,R+.02,-1.0);box(tu,.02,.01,1.6,dk,0,R+.017,.1);
  for(const s of[-1,1]){for(const z of[.95,-2.35]){const e=new THREE.Mesh(new THREE.TorusGeometry(.055,.016,5,8),st);e.position.set(s*1.2,R+.03,z);tu.add(e);}
   cyl(tu,.05,.04,.16,mt,s*1.12,R+.1,-2.4,'y',8);cyl(tu,.014,.006,2.6,dk,s*1.12,R+1.45,-2.4,'y',5);
   // smoke grenade launchers, stowage boxes, handrails
   const q=grp(tu,s*1.58,.5,.55);q.rotation.set(-.35,s*.8,0,'YXZ');cbox(q,.42,.3,.08,pt,0,0,0,.015);for(let k=0;k<6;k++){cyl(q,.052,.052,.22,mt,(k%3-1)*.13,k<3?-.075:.075,.13,'z',10);cyl(q,.04,.04,.01,dk,(k%3-1)*.13,k<3?-.075:.075,.242,'z',8);}
   const b=cbox(tu,.2,.4,1.15,pt,s*1.67,.42,-.42,.025);b.rotation.z=s*.38;for(const e of[-.3,.3]){const h=box(tu,.03,.07,.05,mt,s*1.765,.45,-.42+e);h.rotation.z=s*.38;}
   for(const[y,o]of[[.68,0]]){cyl(tu,.013,.013,.9,mt,s*(1.62-o),y,-1.55,'z',5);for(const z of[-1.98,-1.55,-1.12])box(tu,.1,.02,.02,mt,s*(1.57-o),y,z);}}
  cyl(tu,.02,.02,.5,mt,0,R+.25,-2.42,'y',6);cyl(tu,.045,.045,.09,mt,0,R+.53,-2.42,'y',8);
  // bustle rack with the crew's kit
  const r=grp(tu,0,.2,-2.62);cbox(r,2.7,.03,.72,mt,0,0,-.36,.01);for(const y of[.2,.42,.62]){cyl(r,.015,.015,2.7,mt,0,y,-.71,'x',5);for(const s of[-1,1])cyl(r,.015,.015,.7,mt,s*1.35,y,-.36,'z',5);}for(let k=0;k<10;k++)cyl(r,.013,.013,.62,mt,-1.35+k*.3,.31,-.71,'y',5);for(const s of[-1,1])cyl(r,.013,.013,.62,mt,s*1.35,.31,-.36,'y',5);
  for(const[x,y,a,c]of[[-.75,.5,.15,cv],[.15,.52,.14,cv2],[-.3,.3,.13,wd]]){cyl(r,a,a,1.0,c,x,y,-.36,'x',12);for(const e of[-.28,.28])cyl(r,a+.008,a+.008,.04,dk,x+e,y,-.36,'x',12);}
  cbox(r,.75,.32,.5,cv,-.85,.18,-.36,.07);cbox(r,.55,.3,.48,cv2,-.1,.17,-.37,.06);cbox(r,.36,.4,.18,cv2,.45,.22,-.55,.03);cbox(r,.36,.4,.18,cv2,.45,.22,-.3,.03);cbox(r,.5,.46,.55,pt,1.0,.25,-.36,.03);for(let k=0;k<5;k++)box(r,.36,.02,.02,dk,1.0,.12+k*.06,-.64);
  cbox(tu,1.0,.09,.02,tm,0,.62,-3.36,.004);
 }
 // --- gun: moves up and down with its shield
 const pv=grp(tu,0,.42,1.5),e=(z,w,h)=>[[w,-h,z],[w,h,z],[-w,h,z],[-w,-h,z]];
 loft(pv,[e(.1,.43,.3),e(.62,.42,.29),e(.92,.27,.2)],pt);
 cyl(pv,.13,.125,1.1,pt,0,0,1.4,'z',lo?6:20);cyl(pv,.105,.1,1.75,pt,0,0,3.45,'z',lo?6:20);cyl(pv,.16,.16,.5,pt,0,0,2.2,'z',lo?6:20);
 if(hi){cyl(pv,.19,.16,.12,pt,0,0,.96,'z',20);cyl(pv,.125,.16,.12,pt,0,0,1.89,'z',20);cyl(pv,.16,.105,.14,pt,0,0,2.52,'z',20);for(const z of[1.25,1.6,2.95,3.5,4.0])cyl(pv,z<2?.138:.113,z<2?.138:.113,.03,mt,0,0,z,'z',18);cyl(pv,.115,.115,.12,mt,0,0,4.32,'z',18);cbox(pv,.07,.06,.14,mt,0,.14,4.28,.01);cyl(pv,.062,.062,.012,dk,0,0,4.382,'z',14);
  cyl(pv,.045,.045,.04,dk,-.3,.06,.8,'z',8);for(const s of[-1,1])for(const y of[-.2,.2])cyl(pv,.025,.025,.03,mt,s*.34,y,.63,'z',6);box(pv,.84,.02,.5,dk,0,.302,.36);}
 return{g:root,turret:tu,pivot:pv,mz:[mz(pv,0,0,4.45),mz(pv,-.3,.06,.95)],maxE:.35};
};
