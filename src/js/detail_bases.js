'use strict';
// Detailed models: airbases and naval bases in real size, used by the Godot version only. They replace the small `air` and `port`
// of detail_misc.js. Helpers and conventions are in detail.js.
// Model origin = the structure's position: the main hangar with the control tower, or the port headquarters next to the quay cranes.
// Airbase: runway along x at z = -400, apron in front of the hangars, support area towards +z, gate at the +z side.
// Naval base: +z is the sea, quay face at z = 60, ground at y = 0, water at y = -3 (tools/export_godot.mjs shapes land and seabed to fit).
// Footprints [x0, z0, x1, z1] in model coordinates: runway, taxiway, apron, buildings, piers
const BASE_FOOT={
 strip:[[-1440,-30,1440,30]], // the second runway (`strip` below), origin in its middle
 air:[[-1440,-430,1440,-370],[-1350,-370,1350,-206],[-560,-206,560,-15],[-1250,-206,-560,-40],[560,-206,1250,-40],[-480,-22,480,40],[-500,40,700,250],[-1260,-20,-840,240],[744,-48,1480,186],[1250,-206,1344,-48]],
 port:[[-330,-20,330,62],[-420,-330,420,-20],[-184,60,-156,302],[156,60,184,302],[236,68,288,222],[-330,60,-250,105]]};
// Stands on the open apron, besides the places in front of the hangars (spots in godot/scripts/airops.gd): [x, z, large, way out [x, z]...]. Only real aircraft stand there.
// The first row (z = -140) rolls straight out, the second one between two stands of the first. Keep 14 m from every way of another stand. New ones go to the end, saved games count them.
const BASE_STAND={};for(const f of['us','cn','ru']){const L=BASE_STAND[f]=[],row=x=>L.push([x,-140,0,[x,-225]]);
 for(const x of[36,-36,100,-100,135,-135,189,-189,224,-224])row(x);if(f!=='ru')row(270);
 for(const s of[1,-1])L.push([s*36,-82,0,[s*72,-112],[s*72,-225]],[s*125,-88,0,[s*117.5,-106],[s*117.5,-225]],[s*206.5,-88,0,[s*206.5,-225]]);
 for(const[x,z]of{us:[[-520,-120],[-590,-120]],cn:[[330,-120],[395,-120]],ru:[[290,-118]]}[f])L.push([x,z,1,[x,-225]]);}
// The hangars where planes wait that have nothing to do, the same in every country, east of the apron (driven by godot/scripts/airops.gd). halls: [x, z of the middle, 1 = opens towards +z
// or -1, planes inside]: two large ones or six fighters each. at: the two ways between them and the taxiway, lane: the two lanes in front of them, one leads in and one out;
// which one depends on the direction of the runway, so nobody meets head-on. tow: the way from the stands, south of the taxiway. New halls go to the end, saved games count the places.
const BASE_YARD={at:[1262,1318],lane:[48,90],tow:-280,halls:[[1174,-13,1,2],[1294,151,-1,2],[1174,151,-1,2],[1054,-13,1,2],[1054,151,-1,2],[934,-13,1,2],[934,151,-1,2],[814,-13,1,2],[814,151,-1,2],[1406,-13,1,6],[1412,151,-1,6]]};
const yardPlaces=()=>BASE_YARD.halls.flatMap(([x,z,s,n])=>Array.from({length:n},(_,k)=>[x+(n===2?56*(k-.5):19*(k-2.5)),z,n===2?1:0,s]));
{
const V3=(x,y,z)=>new THREE.Vector3(x,y,z),PI=Math.PI;
const PG=new THREE.PlaneGeometry(1,1),PU=PG.clone();PU.rotateX(-PI/2);
// flat sheet facing up (w along x, d along z) and upright sheet facing +z: two triangles each
function fl(p,w,d,m,x,y,z,ry=0){const M=new THREE.Mesh(PU,m);M.scale.set(w,1,d);M.position.set(x,y,z);M.rotation.y=ry;p.add(M);return M;}
function up(p,w,h,m,x,y,z){const M=new THREE.Mesh(PG,m);M.scale.set(w,h,1);M.position.set(x,y,z);p.add(M);return M;}
function rod(p,a,b,r,m,n=4){const A=V3(...a),B=V3(...b),d=B.clone().sub(A),M=new THREE.Mesh(new THREE.CylinderGeometry(r,r,d.length(),n,1,true),m);M.position.copy(A).add(B).multiplyScalar(.5);M.quaternion.setFromUnitVectors(V3(0,1,0),d.normalize());p.add(M);return M;}
function pole(p,x,z,y0,y1,r,m,n=5){const M=new THREE.Mesh(new THREE.CylinderGeometry(r*.7,r,y1-y0,n,1,true),m);M.position.set(x,(y0+y1)/2,z);p.add(M);return M;}
function cone(p,x,y,z,r,h,m,n=4){const M=new THREE.Mesh(new THREE.ConeGeometry(r,h,n,1,true),m);M.position.set(x,y+h/2,z);p.add(M);return M;}
const at=(p,x,z,ry=0,y=0)=>{const g=grp(p,x,y,z);g.rotation.y=ry;return g;};
const rnd=s=>()=>(s=(s*16807)%2147483647)/2147483647;
const ST={us:{wall:0xb9a888,wall2:0xa8977a,trim:0x7b6a52,roof:0x86898a,roof2:0x6d5c4a,hall:0xb4b9b6,door:0x8f9797,rw:0x46494c,rw2:0x96948b,tx:0x5a5d5e,ap:0xa09e95,ap2:0x949289,has:0x9c9786,skin:0x7d8489,tank:0xd3d3c9},
 cn:{wall:0xd8d5ca,wall2:0xc9b79c,trim:0x8d9296,roof:0x3e668c,roof2:0x9b4a36,hall:0xcfd3d2,door:0x6d8296,rw:0x8b8d89,rw2:0x83857f,tx:0x7f817d,ap:0x989992,ap2:0x8d8e87,has:0x8b8a72,skin:0x79838a,tank:0xdadcd8},
 ru:{wall:0xa9a498,wall2:0xb39a7c,trim:0x6f7a72,roof:0x59675c,roof2:0x6b6f70,hall:0x77857a,door:0x55635a,rw:0x85857e,rw2:0x7b7b74,tx:0x7a7a72,ap:0x8d8c84,ap2:0x828179,has:0x6c7350,skin:0x74838e,tank:0xa7b0aa}};
const MT=f=>{const o={f},s=ST[f];for(const k in s)o[k]=dm('plain',s[k]);o.door=dm('metal',s.door);o.tank=dm('skin',s.tank);o.skin=dm('skin',s.skin);
 return Object.assign(o,{wh:dm('plain',0xe2e2da),ye:dm('plain',0xc9a127),rd:dm('plain',0xa5382a),or:dm('plain',0xc2682a),gl:dm('glass',0x22323c),dk:dm('plain',0x262722),bk:dm('rubber',0x1c1c1a),st:dm('metal',0x6e7472),gr:dm('metal',0x8f9492),cn:dm('plain',0x9b998f),c2:dm('plain',0x79786f),rd2:dm('plain',0x4b4c4a),
  gs:dm('plain',0x5d7038),gs2:dm('plain',0x53652f),dirt:dm('plain',0x8a7a58),bl:dm('plain',0x3a62a8),gn:dm('plain',0x3f8a4a),tyre:dm('plain',f==='us'?0x323436:0x676964),jt:dm('plain',f==='us'?0x3c3f41:0x6f706a),rock:dm('plain',0x77756b),rock2:dm('plain',0x615f57),wet:dm('plain',0x4a4c40),fence:dm('metal',0x8b9088)});};
// half round outline of a shelter or hangar roof, from right to left
const bow=(w,y,r,n)=>Array.from({length:n+1},(_,k)=>[Math.cos(k/n*PI)*w/2,y+Math.sin(k/n*PI)*r]);
const ext=(p,prof,z0,z1,m)=>loft(p,[prof.map(q=>[q[0],q[1],z0]),prof.map(q=>[q[0],q[1],z1])],m); // outline [x,y] pushed along z
// house or hall, front towards +z of its group. o: roof flat|gable|hip|arch, rows and cols of windows, wm wall, rm roof
function house(p,x,z,w,h,d,m,lo,o={}){const g=at(p,x,z,o.ry||0),wm=o.wm||m.wall,rm=o.rm||m.roof,rf=o.roof||'gable',k=lo?0:.5;
 box(g,w,h,d,wm,0,h/2,0);
 if(rf==='flat'){box(g,w+.5,.5,d+.5,rm,0,h+.2,0);if(!lo){for(let i=0;i<Math.floor(w/14)+1;i++){const X=-w/2+6+i*13;if(X<w/2-3)box(g,2.4,1.4,1.8,m.gr,X,h+1.1,-d*.2);}box(g,3,2.4,3,wm,w*.3,h+1.6,d*.15);}}
 else if(rf==='gable'){const r=o.rise||d*.2;loft(g,[[[-w/2-k,h,-d/2-k],[-w/2-k,h+r,0],[-w/2-k,h,d/2+k]],[[w/2+k,h,-d/2-k],[w/2+k,h+r,0],[w/2+k,h,d/2+k]]],rm);}
 else if(rf==='hip'){const r=o.rise||d*.24,a=w/2-d*.45;loft(g,[[[-w/2-k,h,-d/2-k],[w/2+k,h,-d/2-k],[w/2+k,h,d/2+k],[-w/2-k,h,d/2+k]],[[-a,h+r,-.1],[a,h+r,-.1],[a,h+r,.1],[-a,h+r,.1]]],rm);}
 if(!lo&&o.rows){const n=o.cols||Math.floor(w/3.4),fh=h/o.rows;for(const s of[0,1]){const F=grp(g,0,0,(s?-1:1)*(d/2+.04));F.rotation.y=s?PI:0;for(let r=0;r<o.rows;r++)for(let i=0;i<n;i++){const X=(i+.5)*w/n-w/2;if(!s&&!r&&i===n>>1){up(F,2.2,2.5,m.dk,X,1.25,.02);continue;}up(F,w/n*.5,fh*.48,m.gl,X,(r+.55)*fh,0);}
   for(let r=1;r<o.rows;r++)box(F,w+.1,.16,.12,m.trim,0,r*fh,0);}box(g,w+.3,.5,d+.3,m.c2,0,.25,0);box(g,4,.25,1.8,m.trim,(n%2?0:w/n/2),3,d/2+.9);}
 if(lo&&o.rows&&w>30)for(const s of[-1,1]){const q=up(g,w*.94,h*.3,m.gl,0,h*.6,s*(d/2+.1));if(s<0)q.rotation.y=PI;}
 return g;}
// aircraft hangar, doors towards -z (the apron). arched or gabled
function hangar(p,x,z,w,h,d,m,lo,o={}){const g=at(p,x,z,o.ry===undefined?PI:o.ry),ar=o.arch,n=lo?5:12,r=o.rise||(ar?h*.55:h*.28);
 box(g,w,h,d,o.wm||m.hall,0,h/2,0);const P=ar?bow(w+(lo?0:.6),h,r,n):[[w/2+.4,h],[0,h+r],[-w/2-.4,h]];ext(g,P,-d/2-(lo?0:.4),d/2+(lo?0:.4),o.rm||m.roof);
 up(g,w*.84,h*.94,lo?m.door:m.dk,0,h*.47,d/2+.06);
 if(lo)return g;
 const N=8,op=o.open||0;for(let i=0;i<N;i++){let X=-w*.42+(i+.5)*w*.84/N;if(op)X=(i<N/2?-1:1)*(w*.42-(i<N/2?i:N-1-i)*w*.84/N*(1-op)*.98-w*.84/N/2);box(g,w*.84/N-.12,h*.92,.22,m.door,X,h*.47,d/2+.3+(i%2)*.26);if(!op)up(g,w*.84/N*.7,h*.12,m.gl,X,h*.72,d/2+.44+(i%2)*.26);}
 box(g,w*1.02,.4,1,m.st,0,h*.95,d/2+.5);for(const s of[-1,1]){const S=grp(g,s*(w/2+.03),0,0);S.rotation.y=s*PI/2;for(let i=0;i<5;i++)up(S,d/5*.6,h*.16,m.gl,(i-2)*d/5,h*.72,.03);for(let i=0;i<6;i++)box(S,.35,h,.3,m.trim,(i-2.5)*d/5.2,h/2,.1);up(S,1.4,2.3,m.dk,d*.3,1.15,.05);}
 const Bk=grp(g,0,0,-d/2-.05);Bk.rotation.y=PI;for(let i=0;i<7;i++)up(Bk,w/7*.6,h*.16,m.gl,(i-3)*w/7,h*.72,0);
 if(ar)for(let i=1;i<6;i++){const zz=-d/2+i*d/6,q=bow(w+.9,h,r+.12,8);for(let j=0;j<8;j++)rod(g,[...q[j],zz],[...q[j+1],zz],.09,m.trim,3);}else for(const s of[-1,1])for(let i=0;i<4;i++)box(g,1.6,.7,1.6,m.st,s*w*.12,h+r*.8,-d/2+(i+.5)*d/4);
 return g;}
// a wide hangar without doors, 118 x 62 m, 20 m high: real planes stand inside. Opens towards +z of its group. The walls are thick enough to stop vehicles (solids in tools/export_godot.mjs)
function hall(p,x,z,ry,m,lo,tm,arch){const g=at(p,x,z,ry),w=118,d=62,h=20,r=arch?9:6,n=lo?5:14,P=arch?bow(w+.8,h,r,n):[[w/2+.4,h],[0,h+r],[-w/2-.4,h]];
 fl(g,w,d+3,m.cn,0,.1,0);for(const s of[-1,1])box(g,2.4,h,d,m.hall,s*(w/2-1.2),h/2,0);box(g,w,h,2.4,m.hall,0,h/2,-d/2+1.2);ext(g,P,-d/2-.4,d/2+.4,m.roof);box(g,w,1.5,1,tm,0,h-.75,d/2-.3);if(lo)return g;
 for(const s of[-1,1]){const S=grp(g,s*(w/2+.03),0,0);S.rotation.y=s*PI/2;for(let i=0;i<7;i++)up(S,d/7*.6,2.6,m.gl,(i-3)*d/7,14.5,.03);for(let i=0;i<8;i++)box(S,.4,h,.4,m.trim,(i-3.5)*d/7.3,h/2,.1);box(g,1,h,1.6,m.trim,s*(w/2-.5),h/2,d/2);}
 const B=grp(g,0,0,-d/2-.03);B.rotation.y=PI;for(let i=0;i<12;i++){up(B,w/12*.6,2.6,m.gl,(i-5.5)*w/12,14.5,.03);box(B,.4,h,.4,m.trim,(i-5.5)*w/12+w/24,h/2,.1);}
 for(let k=0;k<6;k++){const Z=-d/2+5+k*10.4;box(g,w-5,.5,.5,m.st,0,h-.5,Z);for(let i=0;i<5;i++)box(g,5,.18,.7,m.wh,(i-2)*22,h-.95,Z);}
 for(let k=0;k<7;k++){box(g,2.2,1.4,1.1,k%3?m.or:m.st,(k-3)*16+4,.8,-d/2+3.4);if(k%2)box(g,1.2,2.4,.9,m.bl,(k-3)*16-1,1.3,-d/2+3.2);}
 return g;}
// hardened aircraft shelter, opening towards +z of its group. American arch, Chinese earth-coloured vault, Russian one under a grass mound
function shelter(p,x,z,ry,m,lo,o={}){const g=at(p,x,z,ry),n=lo?5:9,ru=m.f==='ru',w=ru?21:23,L=34,h=9.2;ext(g,m.f==='cn'?[[w/2,0],[w/2,3.4],[w*.3,8],[-w*.3,8],[-w/2,3.4],[-w/2,0]]:bow(w,0,h,n),-L/2,L/2,m.has);
 if(ru)loft(g,[[[-w*.95,0,-L/2-8],[w*.95,0,-L/2-8],[w*.95,0,L/2-5],[-w*.95,0,L/2-5]],[[-w*.62,6.2,-L/2-3],[w*.62,6.2,-L/2-3],[w*.62,6.2,L/2-7],[-w*.62,6.2,L/2-7]],[[-w*.25,10.2,-L/2],[w*.25,10.2,-L/2],[w*.25,10.2,L/2-8],[-w*.25,10.2,L/2-8]]],m.gs2);
 const D=[[w*.4,0],[w*.4,4.4],[w*.22,7],[-w*.22,7],[-w*.4,4.4],[-w*.4,0]];if(lo){up(g,w*.7,6,m.dk,0,3,L/2+.1);return g;}ext(g,D,L/2-.4,L/2+.08,m.dk);
 for(const s of[-1,1]){const X=o.open?s*w*.62:s*w*.21;box(g,w*.4,7.2,.7,m.door,X,3.6,L/2+.8);for(let k=0;k<3;k++)box(g,w*.38,.2,.2,m.st,X,1.4+k*2.2,L/2+1.25);}box(g,w*2.1,.3,1.4,m.c2,0,.15,L/2+.8);
 if(m.f==='us'){for(const zz of[-L/2+.5,-L/6,L/6])for(let j=0,q=bow(w+.3,0,h+.12,8);j<8;j++)rod(g,[...q[j],zz],[...q[j+1],zz],.1,m.c2,3);box(g,5,5,3.4,m.has,0,2.5,-L/2-1.6);cylo(g,1.1,4,m.st,0,5.4,-L/2-2,6);}
 else{box(g,4,4,4,m.has,0,2,-L/2-(ru?9:2));if(!ru)for(const s of[-1,1])box(g,.6,5,3,m.has,s*(w/2+.2),2.5,L/2+1.8);}
 return g;}
function cylo(p,r,h,m,x,y,z,n=8,r2){const M=new THREE.Mesh(new THREE.CylinderGeometry(r2===undefined?r:r2,r,h,n,1),m);M.position.set(x,y+h/2,z);p.add(M);return M;}
function hcyl(p,r,l,m,x,y,z,ax='z',n=8){const M=new THREE.Mesh(new THREE.CylinderGeometry(r,r,l,n,1),m);M.position.set(x,y,z);if(ax==='z')M.rotation.x=PI/2;else M.rotation.z=PI/2;p.add(M);return M;}
// bund of earth: ridge along x
function berm(p,x,z,ry,l,w,h,m){const g=at(p,x,z,ry);return loft(g,[[[-l/2,0,-w/2],[l/2,0,-w/2],[l/2,0,w/2],[-l/2,0,w/2]],[[-l/2+w*.35,h,-w*.12],[l/2-w*.35,h,-w*.12],[l/2-w*.35,h,w*.12],[-l/2+w*.35,h,w*.12]]],m);}
function tankv(p,x,z,r,h,m,lo,c){cylo(p,r,h,c||m.tank,x,0,z,lo?7:16);if(lo)return;cone(p,x,h,z,r,r*.16,m.gr,16);for(let k=0;k<9;k++){const a=k*.24+1,b=a+.24;rod(p,[x+Math.cos(a)*(r+.5),k*h/9,z+Math.sin(a)*(r+.5)],[x+Math.cos(b)*(r+.5),(k+1)*h/9,z+Math.sin(b)*(r+.5)],.14,m.st,3);}hcyl(p,.16,r+3,m.st,x,.6,z+r+1.5,'z',5);}
function mast(p,x,z,h,m,lo,n=4){pole(p,x,z,0,h,.4,m.gr,lo?3:5);box(p,5.2,1.2,.5,m.st,x,h,z);if(!lo)for(const s of[-1,1])for(let k=0;k<n;k++)up(p,1,.9,m.wh,x-1.9+k*1.27,h,z+s*.27).rotation.y=s<0?PI:0;}
function flagp(p,x,z,h,tm,m,lo){pole(p,x,z,0,h,.12,m.wh,lo?3:6);if(lo){box(p,4.6,2.8,.08,tm,x+2.4,h-1.6,z);return;}let q=grp(p,x+.1,h-1.7,z);for(let k=0;k<4;k++){const s=grp(q,0,0,0);s.rotation.y=[.25,-.3,.28,-.2][k];box(s,1.2,2.6,.05,tm,.59,0,0);q=grp(s,1.18,0,0);}}
function lamp(p,x,z,ry,m){const g=at(p,x,z,ry);pole(g,0,0,0,8,.12,m.gr,4);box(g,.3,.15,1.6,m.st,0,8,.7);}
// ---- vehicles: a few boxes with wheels
function wheels(g,m,xs,zs,r){for(const z of zs)for(const s of[-1,1])hcyl(g,r,.4,m.bk,s*xs,r,z,'x',7);}
function truck(p,x,z,ry,m,c,kind='box'){const g=at(p,x,z,ry,.08);wheels(g,m,1.05,[-2.7,-1.5,2.4],.52);box(g,1.9,.3,7.4,m.dk,0,.9,0);cbox(g,2.4,1.9,1.9,c,0,2,2.8,.12);up(g,2,.8,m.gl,0,2.4,3.77);for(const s of[-1,1])up(g,1.2,.7,m.gl,s*1.22,2.4,2.9).rotation.y=s*PI/2;
 if(kind==='tank'){hcyl(g,1.15,5.2,c,0,2.2,-1.1,'z',10);box(g,.5,.2,5,m.gr,0,3.4,-1.1);}else if(kind==='flat')box(g,2.4,.25,5.2,m.st,0,1.25,-1.1);else if(kind==='fire'){box(g,2.4,1.9,5.2,m.rd,0,2.1,-1.1);box(g,.5,.35,5.6,m.wh,0,3.3,-.6);box(g,2.44,.3,5.2,m.wh,0,1.7,-1.1);}else ext(at(g,0,-1.1),[[1.2,1.2],[1.2,2.9],[.8,3.4],[-.8,3.4],[-1.2,2.9],[-1.2,1.2]],-2.6,2.6,c);return g;}
function car(p,x,z,ry,m,c){const g=at(p,x,z,ry,.08);box(g,1.8,.65,4.4,c,0,.65,0);loft(g,[[[-.85,.97,-1.6],[.85,.97,-1.6],[.85,.97,1.1],[-.85,.97,1.1]],[[-.7,1.5,-1.2],[.7,1.5,-1.2],[.7,1.5,.5],[-.7,1.5,.5]]],m.gl);box(g,1.84,.35,3.4,m.bk,0,.3,0);}
function bus(p,x,z,ry,m,c){const g=at(p,x,z,ry,.08);box(g,2.5,2.5,10.5,c,0,1.8,0);box(g,2.54,.9,9.6,m.gl,0,2.3,0);wheels(g,m,1.05,[-3.2,3.4],.5);}
function tree(p,x,z,s,m){pole(p,x,z,0,2.4*s,.22*s,m.dirt,4);const M=new THREE.Mesh(new THREE.IcosahedronGeometry(2.3*s,0),m.gs2);M.position.set(x,4.2*s,z);M.scale.y=1.15;p.add(M);}
// fence with three wires and posts: corners in order, gap = [x0,x1] left open on a side that runs along x at z
function fence(p,x0,z0,x1,z1,m,lo,gate,open){if(lo)return;const H=2.6,S=[[x0,z0,x1,z0],[x1,z0,x1,z1],[x0,z0,x0,z1],...(open?[]:[[x0,z1,x1,z1]])],seg=(a,b,c,d)=>{const L=Math.hypot(c-a,d-b),ry=Math.atan2(-(d-b),c-a),n=Math.round(L/24);for(const y of[.7,1.6,2.5])box(at(p,(a+c)/2,(b+d)/2,ry),L,.07,.07,m.fence,0,y,0);for(let k=0;k<=n;k++)pole(p,a+(c-a)*k/n,b+(d-b)*k/n,0,H+.4,.08,m.fence,3);};
 for(const[a,b,c,d]of S)if(gate&&b===d&&b===gate[2]){seg(a,b,gate[0],d);seg(gate[1],b,c,d);}else seg(a,b,c,d);}
function gatehouse(p,x,z,m,lo,tm){house(p,x-9,z,5,3.2,6,m,lo,{roof:'flat',wm:m.wall});if(lo)return;box(p,.35,.2,7,m.wh,x-4.5,1.1,z).rotation.y=PI/2;for(const s of[-1,1])box(p,1.4,3.4,1.4,m.wall,x+s*7+0,1.7,z+4);box(p,16,.9,.5,tm,x,4,z+4);for(let k=0;k<4;k++)box(p,2.6,.8,.5,m.cn,x+(k%2?3:-3),.4,z-8-k*5);}
const lot=(p,x,z,n,m,R,C)=>{fl(p,n*3+4,18,m.rd2,x,.055,z);for(let k=0;k<=n;k++)for(const s of[-1,1])fl(p,.15,5,m.wh,x-n*1.5+k*3,.09,z+s*6);for(let k=0;k<n;k++)for(const s of[-1,1])if(R()<.55)car(p,x-n*1.5+k*3+1.5,z+s*6,R()<.5?0:PI,m,C[Math.floor(R()*C.length)]);};
// block digits for the runway: strokes in a 2 x 4 box, up = +x
const DIG={1:[[1,0,1,4]],8:[[0,0,0,4],[2,0,2,4],[0,0,2,0],[0,2,2,2],[0,4,2,4]],3:[[2,0,2,4],[0,0,2,0],[.6,2,2,2],[0,4,2,4]],6:[[0,0,0,4],[2,0,2,2],[0,0,2,0],[0,2,2,2],[0,4,2,4]]};
function digits(p,s,x,z,dir,k,m,y){[...s].forEach((c,i)=>{const oz=(i-(s.length-1)/2)*3.4*k-k;for(const[a,b,c2,d]of DIG[c]){const u0=Math.min(b,d)*k*1.35-.45*k,u1=Math.max(b,d)*k*1.35+.45*k,v0=oz+Math.min(a,c2)*k-.4*k,v1=oz+Math.max(a,c2)*k+.4*k;fl(p,u1-u0,v1-v0,m,x+dir*(u0+u1)/2,y,z+dir*(v0+v1)/2);}});}

// a whole runway along x at z = RZ, 2700 x 45 m with overruns, marks and lights
function rway(g,m,f,lo,R,RZ){const HL=1350,us=f==='us',hi=!lo,yT=lo?.05:.1,yW=lo?.07:.12,yM=lo?.13:.17,yB=.145;
 fl(g,HL*2,45,m.rw,0,yW,RZ);fl(g,HL*2,61,m.jt,0,yT-.02,RZ);for(const s of[-1,1]){fl(g,us?300:120,45,m.rw2,s*(HL-(us?150:60)),yW+.012,RZ);fl(g,90,45,m.jt,s*(HL+45),yT,RZ);}
 for(const s of[-1,1])fl(g,HL*2-4,lo?1.6:.9,m.wh,0,yM,RZ+s*21.4);
 for(let k=-24;k<=24;k++)if(Math.abs(k)<23)fl(g,30,lo?1.4:.9,m.wh,k*50,yM,RZ);
 for(const s of[-1,1]){const n=lo?4:12;for(let k=0;k<n;k++)fl(g,32,lo?5.6:1.85,m.wh,s*(HL-24),yM,RZ+(k-(n-1)/2)*(lo?10.6:3.5));digits(g,s<0?'18':'36',s*(HL-52),RZ,-s,2.3,m.wh,yM);
  for(const q of[-1,1]){fl(g,46,8,m.wh,s*(HL-400),yM,RZ+q*11);if(hi)for(const[d,n]of[[150,3],[300,2],[550,2],[700,1]])for(let k=0;k<n;k++)fl(g,22.5,1.8,m.wh,s*(HL-d),yM,RZ+q*(7+k*3.4));}
  if(lo)continue;fl(g,2,45,m.wh,s*(HL-4),yM,RZ);
  // rubber in the touchdown zone, chevrons on the overrun (they point at the runway, as on real ones), threshold, runway end and approach lights
  for(let k=0;k<22;k++){const z=(R()-.5)*16,l=60+R()*260;fl(g,l,.5+R()*1.3,m.tyre,s*(HL-230-R()*330),yB+k*.0003,RZ+z);}
  for(let k=0;k<4;k++)for(const q of[-1,1])fl(g,26,1.2,m.ye,s*(HL+16+k*21),yT+.05,RZ+q*8.95,-q*s*.8);
  for(let k=0;k<15;k++){cone(g,s*(HL+1.5),yW,RZ+(k-7)*3.1,.3,.4,m.gn);cone(g,s*(HL+2.4),yW,RZ+(k-7)*3.1,.3,.4,m.rd);}for(let b=0;b<3;b++){const X=s*(HL+95+b*18);for(let k=0;k<(b===1?9:5);k++){pole(g,X,RZ+(k-(b===1?4:2))*2.4,0,1.2,.06,m.or,3);cone(g,X,1.2,RZ+(k-(b===1?4:2))*2.4,.3,.35,m.wh);}}
  for(let k=0;k<4;k++)box(g,1.2,.7,1,m.or,s*(HL-330),.5,RZ-s*(38+k*4.5));}
 if(hi){for(let k=0;k<=45;k++)for(const s of[-1,1])cone(g,-HL+k*60,yW,RZ+s*24.3,.3,.45,k<11||k>34?m.ye:m.wh);
  // slab joints and patches: concrete plates, or fresh asphalt
  if(!us)for(let k=1;k<108;k++)fl(g,.28,45,m.jt,-HL+k*25,yW+.012,RZ);if(!us)for(const q of[-2,-1,1,2])fl(g,HL*2,.25,m.jt,0,yW+.012,RZ+q*7.5);for(let k=0;k<26;k++)fl(g,20+R()*70,7.4,m.rw2,(R()-.5)*(HL*2-900),yW+.008,RZ+(Math.floor(R()*6)-2.5)*7.5);}
}
const LINKS={us:[-1338,-700,0,700,1338],cn:[-1338,-820,-280,280,820,1338],ru:[-1338,-450,0,450,1338]}; // ways between the runways, in line with the turn-offs of the first one
// The second runway (`strip`, godot/scripts/forts.gd): 240 m north of the first one, origin in its own middle, +z towards the base. stage 0: levelled earth, 1: gravel and the first
// concrete, 2: all paved but closed, with crosses at both ends and machines on it, 3: open.
function strip(f,t,lo,stage){const m=MT(f),g=new THREE.Group(),R=rnd(91+stage),hi=!lo,e=lo?1.2:.5,yT=lo?.05:.1,yW=lo?.07:.12,yM=lo?.13:.17,Z0=22.5,Z1=209.5,link=(w,mm,y,z0=Z0,z1=Z1)=>{for(const x of LINKS[f])fl(g,w,z1-z0,mm,x,y,(z0+z1)/2);};
 const machine=(x,z,ry,kind)=>{const q=at(g,x,z,ry,.1);if(lo){box(q,2.8,2.6,6,m.ye,0,1.4,0);return;}
  if(kind==='roller'){hcyl(q,1.05,2.4,m.st,0,1.05,2.3,'x',12);hcyl(q,.95,2.2,m.bk,0,.95,-1.9,'x',10);box(q,2.2,1,3.4,m.ye,0,1.6,-.6);}
  else if(kind==='paver'){box(q,6.4,1.5,3.4,m.ye,0,1.3,0);box(q,8.6,.7,1.3,m.st,0,.5,-2.6);box(q,3.2,1.1,2.2,m.st,0,1.2,2.8);for(const s of[-1,1])box(q,.7,1.1,3.8,m.bk,s*2.4,.6,0);}
  else{for(const s of[-1,1])box(q,.75,1.2,4.6,m.bk,s*1.25,.65,0);box(q,2.1,1.1,3.6,m.ye,0,1.7,.2);box(q,4,1.4,.35,m.st,0,.8,3.1);for(const s of[-1,1])box(q,.25,.3,2,m.ye,s*1.45,.8,2.2);}
  box(q,1.7,1.5,1.5,m.gl,0,2.9,-.7);box(q,2,.18,1.9,m.ye,0,3.7,-.7);};
 if(stage===3){rway(g,m,f,lo,R,0);link(24,m.tx,yT-.004);link(e,m.ye,yM-.02,12);
  for(const x of LINKS[f])for(const z of[66,174]){for(const q of[0,1.6])if(hi)fl(g,24,.45,m.ye,x,yM-.02,z+q);if(hi)for(const s of[-1,1])box(g,.25,1.1,2.6,m.rd,x+s*17,.8,z);}return{g,mz:[]};}
 fl(g,2790,64,m.dirt,0,.03,0);link(stage?28:20,m.dirt,.028,30,stage?Z1:120);
 if(hi)for(let k=0;k<70;k++)fl(g,14+R()*60,3+R()*9,k%3?m.has:m.cn,(R()-.5)*2650,.04+k*.0004,(R()-.5)*52,(R()-.5)*.25);
 if(stage===0){{const H=rnd(17);for(let k=0;k<18;k++)cone(g,-1280+k*150+H()*40,0,(k%2?-1:1)*(40+H()*8),7+H()*6,3+H()*3,m.dirt,lo?6:9);} // the same places in both versions: the light one casts the shadows
  if(hi)for(let k=0;k<=54;k++)for(const s of[-1,1])box(g,.12,1.1,.12,m.or,-1350+k*50,.55,s*31);
  for(const[x,z,a]of[[-1010,6,1.5],[-985,-9,1.7],[-420,3,1.57],[-392,16,1.4],[130,-8,-1.5],[640,8,1.6],[668,-7,1.5],[1120,2,-1.6]])machine(x,z,a,'dozer');}
 if(stage>=1){fl(g,2720,52,m.c2,0,.075,0);link(24,m.c2,.07);}
 if(stage===1){const x1=-150;fl(g,x1+1350,45,m.rw,(x1-1350)/2,yW,0);if(hi){for(let k=0;k<48;k++)fl(g,.28,45,m.jt,-1350+k*25,yW+.012,0);for(let k=0;k<12;k++)hcyl(g,.5,6,m.cn,60+k%6*1.2,k>5?1.5:.5,41,'z',8);}
  for(const z of[-15,0,15])machine(x1+6,z,-PI/2,'paver');for(const[x,z]of[[90,-12],[210,9],[520,-4],[800,13]])machine(x,z,1.57,'roller');}
 if(stage===2){fl(g,2700,61,m.jt,0,yT-.02,0);fl(g,2700,45,m.rw,0,yW,0);link(24,m.tx,yT-.004);if(hi&&f!=='us'){for(let k=1;k<108;k++)fl(g,.28,45,m.jt,-1350+k*25,yW+.012,0);}
  for(let k=-24;k<4;k++)fl(g,30,lo?1.4:.9,m.wh,k*50,yM,0);for(const s of[-1,1])for(const a of[-1,1])fl(g,60,5,m.ye,s*1240,yM+.01+a*.004,0,a*.7);
  machine(215,0,1.57,'roller');for(const[x,z]of[[-640,16],[420,-14],[980,12]])machine(x,z,1.57,'roller');}
 if(hi){for(const[x,z,k]of[[-700,44,'flat'],[-660,45,'box'],[-20,45,'flat'],[320,-44,'flat'],[355,-45,'tank'],[1010,44,'box']])truck(g,x,z,1.57,m,m.ye,k);for(let k=0;k<5;k++)box(g,3,2.6,7,k%2?m.wh:m.bl,-60+k*14,1.4,62);for(const x of LINKS[f])for(let k=-3;k<4;k++)box(g,2.4,.9,.4,k%2?m.rd:m.wh,x+k*3.2,.5,202);}
 return{g,mz:[]};}
// ================= airbase =================
function airbase(f,t,lo){const m=MT(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col),R=rnd(77),hi=!lo,HL=1350,RZ=-400,TZ=-225,us=f==='us',cn=f==='cn',ru=f==='ru';
 // heights: road < apron < taxiway < runway < marks; the light version lies a little lower because it casts the shadows of the close one
 const yR=.06,yA=lo?.03:.08,yT=lo?.05:.1,yW=lo?.07:.12,yM=lo?.13:.17,yB=.145,AX=us?400:cn?560:330;
 rway(g,m,f,lo,R,RZ);
 if(hi){
  for(let k=0;k<54;k++){const X=-HL+25+k*50;for(const s of[-1,1])if(Math.abs(X)>AX||s<0)cone(g,X,yT,TZ+s*12.4,.22,.4,m.bl);}}
 // ---- parallel taxiway and connectors
 fl(g,HL*2,23,m.tx,0,yT,TZ);fl(g,HL*2,lo?1.2:.5,m.ye,0,yM-.02,TZ);const CX=LINKS[f];
 for(const x of CX){fl(g,24,RZ+22.5-TZ+11,m.tx,x,yT-.004,(RZ+22.5+TZ-11)/2).scale.set(24,1,Math.abs(RZ+22.5-TZ+11));fl(g,lo?1.2:.5,-RZ+TZ-20,m.ye,x,yM-.02,(RZ+TZ)/2);if(hi){for(const q of[0,1.6])fl(g,24,.45,m.ye,x,yM-.02,RZ+66+q);for(const s of[-1,1]){box(g,.25,1.1,2.6,s<0?m.rd:m.ye,x+s*17,.8,RZ+68);}}}
 if(us)for(const s of[-1,1]){const q=fl(g,215,24,m.tx,s*330,yT-.008,(RZ+TZ)/2,0);q.rotation.y=s*.85;const l=fl(g,225,lo?1.2:.5,m.ye,s*330,yM-.02,(RZ+TZ)/2);l.rotation.y=s*.85;}
 // ---- apron: concrete plates, stands, floodlights
 fl(g,AX*2,196,m.ap,0,yA,-115.5);if(hi){for(let k=1;k<AX/20;k++)fl(g,.3,196,m.jt,-AX+k*40,yA+.02,-115.5);for(let k=1;k<5;k++)fl(g,AX*2,.3,m.jt,0,yA+.02,-213+k*39);for(let k=0;k<40;k++)fl(g,39.6,38.6,m.ap2,-AX+20+Math.floor(R()*AX/20)*40,yA+.012,-193.5+Math.floor(R()*5)*39);for(let k=0;k<26;k++)fl(g,1.5+R()*3,1+R()*3,m.jt,(R()-.5)*AX*1.8,yA+.03,-190+R()*120,R()*3);}
 fl(g,AX*2,lo?1.2:.5,m.ye,0,yM-.03,-178);for(const s of[-1,1])fl(g,lo?1.2:.5,34,m.ye,s*AX*.7,yM-.03,-198);
 if(hi)for(const[x,z,big,...w]of BASE_STAND[f]){const n=big?20:7;fl(g,n*2,.45,m.wh,x,yM-.03,z+(big?24:11));for(const q of[-1,1])fl(g,.25,big?34:18,m.wh,x+q*n,yM-.03,z+(big?7:2));let a=[x,z+(big?20:9)];for(const b of[[x,z],...w]){const dx=b[0]-a[0],dz=Math.max(b[1],-178)-a[1];fl(g,.45,Math.hypot(dx,dz),m.ye,a[0]+dx/2,yM-.03,a[1]+dz/2,Math.atan2(dx,dz));a=[b[0],Math.max(b[1],-178)];}}
 for(let k=0;k<(lo?4:8);k++)mast(g,(k-(lo?1.5:3.5))*(lo?AX*.55:AX*.27),-24+(Math.abs((k-(lo?1.5:3.5)))<1?-3:0),24,m,lo);
 // ---- main hangar and control tower at the origin
 hangar(g,0,0,52,10,36,m,lo,{arch:us||cn,open:hi?.8:0,rise:us?6:cn?5:4.2,wm:m.hall});box(g,52.6,1.3,.5,tm,0,10.2,-18.8);box(g,52.6,1.3,.5,tm,0,10.2,18.4);if(hi){for(const s of[-1,1])house(g,s*22,23,8,3.6,8,m,lo,{roof:'flat'});}
 tower(g,34,4,f,m,tm,lo);
 // ---- flight line
 for(const s of[-1,1])for(let k=0;k<3;k++){const x=s*(116+k*62);hangar(g,x,2,48,us?9:9.5,36,m,lo,{arch:us?k%2===0:cn,open:hi&&k===1?.6:0,wm:m.hall,rm:cn?m.roof:k===2?m.roof2:m.roof});if(hi&&k===1){const n=box(g,8,3,.2,tm,x,(us?9:9.5)*1.12,-17);n.scale.y=.5;}}
 hangar(g,326,-2,72,15,52,m,lo,{rise:4,rm:m.roof2,open:0});house(g,-316,4,34,6,18,m,lo,{ry:PI,roof:'flat',wm:m.rd,rows:0});if(hi){for(let k=0;k<4;k++)box(g,6,4.6,.3,m.wh,-328+k*8,2.4,-5.2);box(g,5,14,5,m.wall,-296,7,8);truck(g,-324,-17,PI,m,m.rd,'fire');truck(g,-312,-17,PI,m,m.rd,'fire');}
 house(g,-376,4,40,9,24,m,lo,{ry:PI,rows:2,wm:m.wall});
 // ---- the ground crews' vehicles: no parked aircraft here, the stands are for real ones (BASE_STAND)
 if(us){fl(g,230,186,m.ap,-515,yA-.01,-119);if(hi){fl(g,.5,186,m.ye,-520,yM-.03,-119);fl(g,.5,186,m.ye,-590,yM-.03,-119);}hangar(g,-530,-10,64,14,46,m,lo,{rise:5,arch:true});}
 if(hi){for(const[x,z,a,c,k]of[[98,-118,.4,m.gs2,'tank'],[-151,-112,-.2,m.tank,'tank'],[183,-108,.1,m.gs2,'flat'],[-239,-108,.1,m.gs2,'box'],[-95,-106,.2,m.tank,'tank'],[262,-60,1.5,m.gs2,'box'],[60,72,1.57,m.gs2,'box'],[-160,60,1.57,m.gs2,'box'],[-60,60,-1.57,m.tank,'tank']])truck(g,x,z,a,m,c,k);for(let k=0;k<10;k++)box(g,1.6,1,3,k%2?m.ye:m.st,[86,150,177,240,253][k%5]*s2(R),.6,-116-R()*8);bus(g,-20,72,1.57,m,m.wh);}
 // ---- dispersal: shelters and open pads
 const pad=(x,z,ry,w,l)=>{fl(at(g,x,z,ry),w,l,m.ap,0,yA-.02,0);};
 if(us){for(const s of[1]){fl(g,800,20,m.tx,820,yT-.006,-125);fl(g,800,lo?1.2:.5,m.ye,820,yM-.02,-125);for(const x of[1210])fl(g,20,90,m.tx,x,yT-.008,-170);for(let k=0;k<11;k++){const x=450+k*68,S=k%2===0;if(k===0)continue;pad(x,S?-160:-90,0,22,50);shelter(g,x,S?-178+0:-72,S?0:PI,m,lo,{open:k%3===1});}}}
 else if(cn){for(const s of[-1,1]){for(let k=0;k<6;k++){const x=s*(640+k*100);pad(x,-170,0,26,90);shelter(g,x,-122,PI,m,lo,{open:k%3===1});if(hi)berm(g,x+s*50,-135,PI/2,60,14,4.5,m.gs2);}}}
 else for(const s of[-1,1])for(let k=0;k<8;k++){const x=s*(410+k*104),a=PI+s*.5;pad(x,-176,a,26,84);const zz=-132,xx=x+s*Math.tan(.5)*-44*-1;if(k%2){shelter(g,xx,zz,a,m,lo,{open:k%4===1});}else{pad(xx,zz,a,42,42);if(hi)for(const[dx,dz,r,l]of[[-26,0,PI/2,44],[26,0,PI/2,44],[0,-26,0,52]])berm(at(g,xx,zz,a),dx,dz,r,l,11,4.2,m.gs2);}}
 // ---- hangars for planes that wait (BASE_YARD): two ways from the taxiway, two lanes, the way from the stands south of the taxiway
 {const Y=BASE_YARD,[a,b]=Y.at,[c,d]=Y.lane,e=lo?1.2:.5;fl(g,1930,23,m.tx,365,yT-.012,Y.tow);fl(g,1918,e,m.ye,359,yM-.02,Y.tow);fl(g,24,44,m.tx,b,yT-.014,-248);fl(g,e,55,m.ye,b,yM-.02,-252);
  fl(g,110,234,m.ap,(a+b)/2,yA+.004,-97);fl(g,726,102,m.ap,1111,yA,69);for(const x of[a,b])fl(g,e,(x===a?c:c)-TZ,m.ye,x,yM-.03,(c+TZ)/2);fl(g,e,d-c,m.ye,a,yM-.03,(c+d)/2);fl(g,e,d-c,m.ye,b,yM-.03,(c+d)/2);for(const z of Y.lane)fl(g,680,e,m.ye,1112,yM-.03,z);
  if(hi){for(let k=0;k<18;k++)fl(g,.3,102,m.jt,768+k*40,yA+.02,69);for(let k=1;k<3;k++)fl(g,726,.3,m.jt,1111,yA+.02,18+k*34);for(let k=0;k<5;k++)fl(g,110,.3,m.jt,(a+b)/2,yA+.02,-190+k*40);for(let k=0;k<22;k++)fl(g,39.6,33.6,m.ap2,788+Math.floor(R()*17)*40,yA+.012,35+Math.floor(R()*3)*34);}
  for(const[x,z,s]of Y.halls)hall(g,x,z,s>0?0:PI,m,lo,tm,!ru);if(hi)for(const[x,z,l,s]of yardPlaces()){const f=s>0?c:d;fl(g,.45,Math.abs(f-z),m.ye,x,yM-.03,(f+z)/2);fl(g,l?14:6,.45,m.wh,x,yM-.03,z+s*(l?27:11));}}
 // ---- bomb dump: earth-covered magazines, bunds, its own fence
 const B=grp(g,-1050,0,110);if(!lo){fl(B,380,9,m.rd2,0,yR,0);fl(B,9,190,m.rd2,-190,yR,5);fl(B,9,190,m.rd2,190,yR,5);fence(B,-205,-110,205,112,m,lo);}for(let r=0;r<2;r++)for(let k=0;k<5;k++){const q=at(B,-148+k*74,r?46:-46,r?PI:0);loft(q,[[[-21,0,-16],[21,0,-16],[21,0,17],[-21,0,17]],[[-8,6.6,-7],[8,6.6,-7],[8,6.6,16],[-8,6.6,16]]],m.gs2);if(hi){box(q,17,5.4,1,m.has,0,2.7,17.2);box(q,5.6,4,.3,m.door,0,2,17.8);for(const s of[-1,1])box(q,.7,3,9,m.has,s*9,1.5,21.5);fl(q,16,14,m.cn,0,yR-.015,25);pole(q,0,-4,6,8.6,.5,m.st,6);}else up(q,16,5,m.has,0,2.5,17.3);}
 if(hi){for(let k=0;k<14;k++)hcyl(B,.35,2.6,k%3?m.gs2:m.gr,-30+k%7*1.1,k>6?.95:.4,12,'z',6);truck(B,60,0,1.57,m,m.gs2,'flat');}
 // ---- fuel farm
 const U=grp(g,590,0,110);fl(U,176,130,m.dirt,0,yR-.02,0);for(let k=0;k<6;k++)if(!ru||k<3)tankv(U,-52+(k%3)*52,k<3?-28:28,k<3?14:11.5,k<3?12:10,m,lo);if(ru)for(let k=0;k<7;k++){hcyl(U,3,24,m.tank,-60+k*20,2.4,32,'z',lo?6:10);if(hi)for(const s of[-1,1])box(U,4,1.4,1.4,m.c2,-60+k*20,.7,32+s*8);}
 for(const[x,z,r,l]of[[0,-58,0,176],[0,58,0,176],[-84,0,PI/2,116],[84,0,PI/2,116]])if(us||cn)box(at(U,x,z,r),l,1.6,.7,m.cn,0,.8,0);else berm(U,x,z,r,l+8,7,2.2,m.gs2);if(hi){house(U,-60,-74,16,4,9,m,lo,{roof:'flat',rows:1});for(let k=0;k<3;k++){box(U,9,.35,5,m.st,-20+k*24,4.4,-76);for(const s of[-1,1])pole(U,-20+k*24+s*3.6,-76,0,4.4,.14,m.st,4);if(k!==1)truck(U,-20+k*24,-76,1.57,m,m.tank,'tank');}for(let k=0;k<3;k++)rod(U,[-70,1.4+k*.7,-50],[70,1.4+k*.7,-50],.22,m.gr,5);}
 // ---- support area: roads, wing headquarters, barracks, stores, motor pool, water tower
 for(const[x,z,w,d]of[[0,64,1360,9],[0,262,2960,7],[-1478,-227,7,985],[1478,-227,7,985],[0,-712,2960,6],[-138,163,8,198],[138,163,8,198],[-680,163,8,198],[700,163,8,198],[0,284,10,44],[300,163,7,198]])fl(g,w,d,m.rd2,x,lo?.02:yR,z);for(const x of[-210,215])fl(g,96,86,m.ap2,x,lo?.03:yR+.01,165);
 if(hi){for(let k=0;k<56;k++)fl(g,4,.2,m.wh,-670+k*24.4,yR+.035,64);
  // parade ground (or the headquarters) and motor pool (or the depot): open paved squares
  for(const x of[-210,215]){for(const s of[-1,1]){fl(g,92,.3,m.wh,x,yR+.05,165+s*41);fl(g,.3,82,m.wh,x+s*46,yR+.05,165);for(let k=0;k<12;k++)fl(g,.2,9,m.wh,x-44+k*8,yR+.05,165+s*36);}for(let k=0;k<6;k++)for(const s of[-1,1])if(R()<.6)truck(g,x-40+k*16,165+s*36,s<0?0:PI,m,m.gs2,k%2?'box':'flat');}
  // helicopter pads
  fl(g,9,150,m.rd2,-566,yR-.01,140);for(let k=0;k<3;k++){const z=92+k*52;fl(g,30,30,m.ap,-590,yA,z);for(const s of[-1,1]){fl(g,1.2,9,m.wh,-590+s*3,yM,z);fl(g,27,.5,m.ye,-590,yM,z+s*13.3);fl(g,.5,27,m.ye,-590+s*13.3,yM,z);}fl(g,5,1.2,m.wh,-590,yM,z);if(k)fl(g,14,8,m.ap,-572,yA-.005,z);}for(let k=0;k<7;k++)truck(g,428+k*9-20,146,0,m,k%3?m.gs2:m.dirt,k%2?'box':'flat');fl(g,96,24,m.rd2,436,yR-.02,146);
  const C=[m.wh,m.gr,m.dk,m.bl,m.rd,m.dirt];lot(g,-62,88,14,m,R,C);lot(g,70,88,12,m,R,C);lot(g,-420,40,16,m,R,C);
  for(let k=0;k<17;k++)lamp(g,-640+k*80,70,PI,m);for(let k=0;k<30;k++){const x=-122+(k%15)*17.4;tree(g,x,k<15?140:192,.8+R()*.5,m);}for(let k=0;k<14;k++)tree(g,-150-k*36,254,1+R()*.5,m);}
 const wr={roof:us?'flat':cn?'hip':'gable',rm:us?m.roof2:cn?m.roof2:m.roof};house(g,0,117,60,us?10:12,15,m,lo,{...wr,ry:PI,rows:3});house(g,-92,117,40,7,16,m,lo,{...wr,ry:PI,rows:2});house(g,92,117,40,7,16,m,lo,{...wr,ry:PI,rows:2});flagp(g,0,104,16,tm,m,lo);if(hi){box(g,60.4,.8,.2,tm,0,us?9.4:11.4,109.4);box(g,14,.5,5,m.trim,0,3.6,107.5);for(const s of[-1,1])pole(g,s*6,105.5,0,3.6,.3,m.wh,6);}
 for(let r=0;r<2;r++)for(let k=0;k<3;k++)house(g,(k-1)*82,164+r*52,56,ru?14:9,13,m,lo,{...wr,rows:ru?4:3,wm:ru?m.wall2:cn?m.wall:r?m.wall2:m.wall});
 for(let k=0;k<2;k++){house(g,430,60+k*42,64,7.5,22,m,lo,{roof:'gable',rm:k?m.roof2:m.roof,wm:m.hall});house(g,-430,96+k*42,58,7,20,m,lo,{roof:'gable',rm:m.roof2,wm:m.wall2,rows:1});if(hi)for(let q=0;q<4;q++)up(g,7,5,m.door,430-24+q*16,2.6,60+k*42+11.1);}
 {const x=-500,z=200;for(let k=0;k<(lo?1:4);k++)pole(g,lo?x:x+(k&1?3:-3),lo?z:z+(k&2?3:-3),0,22,lo?1.6:.4,m.st,lo?4:5);cylo(g,5.4,6,m.tank,x,22,z,lo?8:14);if(hi){cone(g,x,28,z,5.6,1.8,m.st,14);cylo(g,5.45,1,tm,x,24.5,z,14);}}
 if(ru||cn)for(const x of[-292,318]){cylo(g,1.4,ru?34:26,ru?m.rd:m.cn,x,0,232,lo?5:9,.9);house(g,x+14,232,18,7,12,m,lo,{roof:'flat',wm:m.wall2});}
 // ---- navigation: airfield radar, localizer, windsocks
 {const Q=at(g,-760,120);box(Q,9,4,7,m.wall,0,2,0);if(lo)box(Q,2.4,14,2.4,m.or,14,7,0);else{for(const a of[-1,1])for(const b of[-1,1])rod(Q,[14+a*2.6,0,b*2.6],[14+a*1.2,14,b*1.2],.16,m.or,4);for(let k=0;k<4;k++){const w=2.6-k*.42;for(const s of[-1,1]){rod(Q,[14-w,k*3.5,s*w],[14+w,k*3.5+3,s*w],.09,m.wh,3);rod(Q,[14+s*w,k*3.5,-w],[14+s*w,k*3.5+3,w],.09,m.wh,3);}}box(Q,4,.4,4,m.st,14,14,0);}const D=at(Q,14,0,.7,14.4);loft(D,[[[-5,.6,-.5],[5,.6,-.5],[5,3.6,-.9],[-5,3.6,-.9]],[[-5.4,.4,.3],[5.4,.4,.3],[5.4,3.9,.1],[-5.4,3.9,.1]]],m.or);
  if(hi){for(const s of[-1,1]){const L=s*(HL+132);for(let k=0;k<11;k++){pole(g,L,RZ+(k-5)*3.4,0,2.6,.07,m.or,3);box(g,2.4,.12,.12,m.or,L,2.2,RZ+(k-5)*3.4);}box(g,3,2.6,4,m.wh,L,1.3,RZ+34);const W=at(g,s*960,RZ-44,.6*s);pole(W,0,0,0,7,.1,m.wh,5);tube(W,[[.1,.5,.5,6.8],[1.8,.4,.4,6.6]],m.rd,8);tube(W,[[1.8,.4,.4,6.6],[3.6,.24,.24,6.2]],m.wh,8);box(g,3,2.6,3,m.or,s*(HL-300),1.3,RZ-70);pole(g,s*(HL-300)+4*s,RZ-70,0,12,.25,m.or,4);}}}
 // ---- fence and gate
 fence(g,-1490,-722,1490,290,m,lo,[-8,8,290]);gatehouse(g,0,282,m,lo,tm);if(ru&&hi)for(const s of[-1,1])for(let k=0;k<34;k++)box(g,5.8,2.6,.2,k%2?m.cn:m.c2,s*(16+k*6+12),1.3,288.6);
 if(hi)for(const[x,z]of[[-1470,276],[1470,276],[-1470,-704],[1470,-704],[-560,276],[560,276]]){for(const a of[-1,1])for(const b of[-1,1])rod(g,[x+a*1.8,0,z+b*1.8],[x+a*1.3,7,z+b*1.3],.14,m.st,4);box(g,3.6,2.2,3.6,m.wall2,x,8.1,z);box(g,3.7,.9,3.7,m.gl,x,8.5,z);cone(g,x,9.2,z,3.2,1.3,m.roof,4).rotation.y=PI/4;}
 return{g};}
const s2=R=>R()<.5?-1:1;
function tower(p,x,z,f,m,tm,lo){const T=at(p,x,z),H=f==='ru'?20:24,o=(r,y,n=8)=>Array.from({length:n},(_,k)=>[Math.cos((k+.5)*2*PI/n)*r,y,Math.sin((k+.5)*2*PI/n)*r]);
 if(lo){box(T,5,H,5,m.wall,0,H/2,0);box(T,8,3,8,m.gl,0,H+1.6,0);box(T,9,.7,9,m.roof,0,H+3.4,0);box(T,9,.8,9,tm,0,H-.4,0);return;}
 if(f==='ru'){box(T,7,H-6,7,m.wall,0,(H-6)/2,0);for(const s of[-1,1]){const S=grp(T,0,0,s*3.53);S.rotation.y=s<0?PI:0;for(let k=0;k<4;k++)for(const q of[-1,1])up(S,1.5,1.3,m.gl,q*1.7,2.2+k*3.3,.02);}box(T,9,5.4,9,m.wall2,0,H-3.4,0);for(let k=0;k<4;k++){const S=grp(T,0,0,0);S.rotation.y=k*PI/2;for(let i=0;i<4;i++)up(S,1.7,1.6,m.gl,-3.3+i*2.2,H-3,4.53);}}
 else{cbox(T,10,4,10,m.wall,0,2,0,.1);for(let k=0;k<4;k++){const S=grp(T,0,0,0);S.rotation.y=k*PI/2;for(let i=0;i<3;i++)up(S,1.6,1.3,m.gl,-3+i*3,2.3,5.04);}loft(T,[o(3.1,3.6),o(2.6,H-3)],m.wall);for(let k=0;k<6;k++)box(T,1,1.3,.1,m.gl,0,6.5+k*2.7,2.72-k*.06);loft(T,[o(2.6,H-3.4),o(4.6,H-1.4),o(4.6,H-.5)],m.trim);}
 loft(T,[o(4.95,H-.9),o(4.95,H)],tm);loft(T,[o(3.9,H),o(4.7,H+3)],m.gl);for(let k=0;k<8;k++){const a=o(3.95,H)[k],b=o(4.75,H+3)[k],c=o(5.1,H)[k],d=o(5.1,H)[(k+1)%8];rod(T,a,b,.1,m.wall,4);rod(T,c,[c[0],H+1.1,c[2]],.05,m.gr,3);rod(T,[c[0],H+1.1,c[2]],[d[0],H+1.1,d[2]],.05,m.gr,3);}
 loft(T,[o(5.2,H+3),o(5.2,H+3.4),o(3,H+4)],m.roof);for(const[a,b,h]of[[1.2,.6,5],[-1.4,-.5,3.6],[.2,-1.6,2.6]])pole(T,a,b,H+4,H+4+h,.09,m.gr,4);const r=at(T,0,0,.6,H+4);pole(r,0,0,0,1.2,.16,m.gr,6);cbox(r,3.4,.5,.4,m.wh,0,1.3,0,.08);}

// ================= naval base =================
const WL=-3; // water level
function boat(p,x,z,ry,L,m,o,lo){const g=at(p,x,z,ry,WL),w=L*(o.beam||.17)/2,h=L*(o.free||.07),c=o.c||m.skin,s=(k,W,Y0,Y1)=>[[-W,Y1,k],[-W*.8,Y0,k],[W*.8,Y0,k],[W,Y1,k]];
 loft(g,[s(-L/2,w*.9,-.6,h),s(-L*.1,w,-1,h),s(L*.22,w*.86,-1,h*1.15)],c);loft(g,[s(L*.22,w*.86,-1,h*1.15),[[-.15,h*1.6,L/2],[-.1,-.6,L*.44],[.1,-.6,L*.44],[.15,h*1.6,L/2]]],c);
 const D=o.kind;if(D==='tug'){box(g,w*1.3,2.6,L*.32,m.wh,0,h+1.3,L*.1);box(g,w,2.2,L*.16,m.wh,0,h+3.6,L*.12);box(g,w*1.04,.9,L*.165,m.gl,0,h+3.8,L*.12);cylo(g,.8,3.4,m.or,0,h+2.6,-L*.06,lo?5:8);}
 else if(D==='lc'){box(g,w*1.7,.3,L*.7,m.dk,0,h+.05,L*.1);for(const q of[-1,1])box(g,.6,1.8,L*.75,c,q*w*.86,h+.7,L*.06);box(g,w*1.2,3,L*.16,c,0,h+1.5,-L*.36);box(g,w*1.24,.8,L*.1,m.gl,0,h+2.4,-L*.33);if(!lo)truck(g,0,0,0,m,m.gs2,'box').position.y=h+.2;}
 else{box(g,w*1.3,L*.055,L*.4,c,0,h+L*.028,-L*.06);box(g,w*1.05,L*.05,L*.18,c,0,h+L*.08,L*.02);if(!lo){box(g,w*1.09,L*.02,L*.16,m.gl,0,h+L*.092,L*.035);pole(g,0,-L*.04,h+L*.1,h+L*.27,L*.007,m.gr,5);box(g,w*.7,L*.012,.3,m.gr,0,h+L*.19,-L*.04);cylo(g,L*.02,L*.022,m.wh,0,h+L*.2,-L*.04,8);cylo(g,w*.34,L*.03,c,0,h*1.1,L*.27,8);hcyl(g,L*.005,L*.09,m.dk,0,h*1.1+L*.024,L*.32,'z',5);for(const q of[-1,1])for(let k=0;k<2;k++){const b=box(g,L*.022,L*.022,L*.11,m.gr,q*w*.55,h+L*.03,-L*.33+k*.0);b.rotation.y=q*.35;b.position.z=-L*.34+k*L*.05;}}}
 return g;}
function sub(p,x,z,ry,f,m,lo){const g=at(p,x,z,ry,WL),b=dm('rubber',0x1d2022),L=f==='us'?104:f==='cn'?78:74;tube(g,[[-L/2,.2,.2,-.6],[-L*.36,2.6,2.7,-.8],[-L*.2,4.4,4.5,-1.5],[L*.36,4.4,4.5,-1.5],[L*.45,3.2,3.4,-1.7],[L/2,.6,.6,-1.9]],b,lo?6:12);const X=L*(f==='us'?.14:.08);tube(at(g,0,X),[[-5,.2,3.4,4.6,0,3],[-3.4,1.1,3.4,4.6,0,3],[2.4,1.3,3.4,4.6,0,3],[4.6,.3,3.4,4.6,0,3]],b,lo?6:10);loft(g,[[[-.2,2,-L*.44],[.2,2,-L*.44],[.2,2,-L*.49],[-.2,2,-L*.49]],[[-.15,-2,-L*.38],[.15,-2,-L*.38],[.15,-2,-L*.49],[-.15,-2,-L*.49]]],b);if(!lo){for(const q of[-.4,.3])pole(g,q,X-.5,7.6,10.6,.12,m.gr,5);if(f==='us')box(g,8,.25,1.6,b,0,5.4,X+.6);for(let k=0;k<5;k++)cylo(g,.5,.12,m.st,0,2.95,-L*.2+k*L*.1,7);}return g;}
function crane(p,x,z,ry,m,c,lo,s=1){const C=at(p,x,z,0);C.scale.setScalar(s);if(lo){box(C,1.6,20,1.6,c,0,10,0);box(C,8,1.4,7,c,0,9,0);const K=at(C,0,0,ry);box(K,3.4,4,6,c,0,14,-2);rod(K,[0,14,1],[0,28,24],.8,c,4);return;}
 for(const a of[-1,1])for(const b of[-1,1]){rod(C,[a*4.6,.6,b*3.6],[a*3,9,b*2.4],.42,c,6);box(C,1,1,2.6,m.dk,a*4.6,.5,b*3.6);}for(const b of[-1,1])rod(C,[-4.2,3,b*3.3],[4.2,3,b*3.3],.25,c,5);box(C,7.6,1.3,6.2,c,0,9.5,0);cylo(C,2.3,1,m.st,0,10.1,0,14);const K=at(C,0,0,ry,11);
 cbox(K,4,4.2,7,c,0,2.2,-2.4,.15);box(K,3.2,2,1.8,m.dk,0,1.6,-6.6);cbox(K,1.8,2.4,2.2,m.wh,1.9,2.6,2.2,.1);up(K,1.5,1.3,m.gl,1.9,2.9,3.33);for(const q of[-1,1]){rod(K,[q*1.3,4.2,-4],[q*.4,15,-1.6],.24,c,5);rod(K,[q*1.3,4.2,1],[q*.4,15,-1.6],.24,c,5);}box(K,1.6,.8,1.6,c,0,15,-1.6);
 const J=grp(K,0,3.4,1.6);J.rotation.x=-.72;const l=30;for(const[a,b]of[[-.9,-.6],[.9,-.6],[0,.8]])rod(J,[a,b,0],[a*.25,b*.3,l],.17,c,4);for(let k=0;k<10;k++){const u=1-k/10*.75,v=1-(k+1)/10*.75,Z=k*3,q=k%2?1:-1;rod(J,[q*.9*u,-.6*u,Z],[-q*.9*v,-.6*v,Z+3],.08,c,3);rod(J,[q*.9*u,-.6*u,Z],[0,.8*v,Z+3],.08,c,3);}
 const tip=[0,3.4+l*Math.sin(.72),1.6+l*Math.cos(.72)];rod(K,[0,15.3,-1.6],tip,.07,m.dk,3);rod(K,tip,[0,-2,tip[2]],.06,m.dk,3);cbox(K,.8,1.2,.6,m.ye,0,-2.4,tip[2],.08);}
function box40(p,x,z,ry,c,y=0,m,lo){const g=at(p,x,z,ry,y);box(g,2.44,2.6,12.1,c,0,1.3,0);if(!lo)for(const s of[-1,1]){const S=grp(g,s*1.235,1.3,0);S.rotation.y=s*PI/2;for(let k=0;k<6;k++)up(S,.5,2.2,m.dk,-5+k*2,0,0).scale.x=.12;}}
function portbase(f,t,lo){const m=MT(f),g=new THREE.Group(),tm=dm('team',TEAM[t].col),R=rnd(41),hi=!lo,cc=dm('metal',f==='us'?0xb9bdb8:f==='cn'?0xb4552e:0x4f7387),yA=lo?.03:.08,yM=lo?.12:.15,ru=f==='ru',cn=f==='cn',us=f==='us';
 // ---- quay: a solid wall from the seabed up, its top reaches back over the slope of the ground
 const QX0=-250,QX1=330,QW=QX1-QX0,QC=(QX0+QX1)/2;box(g,QW,15,48,m.cn,QC,-7.44,36);fl(g,QW,44,m.ap,QC,yA+.01,13);box(g,QW+.6,1,.8,m.c2,QC,-.3,60.2);box(g,QW+.2,1.7,.1,m.wet,QC,WL+.4,60.03);for(const s of[QX0,QX1])box(g,.1,1.7,48,m.wet,s+(s<0?-.03:.03),WL+.4,36);
 fl(g,QW,lo?1.2:.5,m.ye,QC,yM,58.6);for(const z of[40.4,47.6])fl(g,QW-20,lo?.8:.25,m.st,QC,yM,z);
 if(hi){for(let k=1;k<29;k++)fl(g,.25,82,m.jt,QX0+k*20,yA+.03,19);for(let k=0;k<30;k++){const x=QX0+10+k*19.4;cylo(g,.38,.7,m.dk,x,.06,59,6,.3);cylo(g,.5,.2,m.dk,x,.7,59,6);box(g,1.4,2.6,.8,m.bk,x+6,-1.7,60.7);}for(let k=0;k<8;k++)for(const q of[-.3,.3])box(g,.08,4,.1,m.st,QX0+40+k*72+q,-1.9,60.55);}
 // ---- finger piers on piles
 for(const X of[-170,170]){box(g,24,1.5,242,m.cn,X,-.68,181);if(lo)box(g,20,12,232,m.wet,X,-7.5,181);else for(let k=0;k<16;k++)for(const q of[-10,0,10])pole(g,X+q,70+k*15.2,-14,-1.3,.85,m.c2,6);
  for(const s of[-1,1]){fl(g,lo?1.2:.4,240,m.ye,X+s*11.3,yM,181);if(hi)for(let k=0;k<14;k++){const z=72+k*17;cylo(g,.36,.7,m.dk,X+s*11.4,.06,z,6,.3);hcyl(g,.75,2.4,m.bk,X+s*12.5,-1.7,z+7,'z',7);}}
  if(hi){for(let k=0;k<5;k++){pole(g,X,84+k*48,0,13,.22,m.gr,5);box(g,4,.4,.9,m.wh,X,13,84+k*48);}for(const q of[-.8,0,.8])rod(g,[X+q-4,.35,64],[X+q-4,.35,296],.18,q?m.gr:m.rd,4);for(let k=0;k<4;k++)box(g,2.2,1.8,3.4,k%2?m.gr:m.bl,X+4,1,96+k*52);}box(g,8,5,14,m.wall,X,2.5,284);box(g,8.6,.6,14.6,m.roof,X,5.2,284);if(hi)up(g,3,3,m.door,X,1.6,276.9).rotation.y=PI;}
 // ---- slipway and boat sheds at the western end, stone slopes on both sides
 prism(g,[[28,.1],[104,-8],[104,-13],[28,-13]],-314,-274,m.cn);if(hi){for(const x of[-304,-284])prism(g,[[28,.35],[104,-7.75],[104,-8],[28,.1]],x-.4,x+.4,m.st);for(let k=0;k<9;k++){const M=fl(g,40,.35,m.jt,-294,.1-k*.85+.06,30+k*8);M.rotation.x=.106;}}
 const rockw=(x0,x1,z)=>{prism(g,[[14,.15],[z,-8.5],[z,-13],[14,-13]],x0,x1,m.rock);if(hi)for(let k=0;k<(x1-x0)*.55;k++){const u=R(),M=new THREE.Mesh(new THREE.OctahedronGeometry(1.2+R()*1.3,0),R()<.5?m.rock:m.rock2);M.position.set(x0+R()*(x1-x0),.1-u*7,15+u*(z-15)*.86);M.rotation.set(R()*3,R()*3,R()*3);g.add(M);}};
 rockw(-486,-314,58);rockw(-274,QX0,58);rockw(QX1,456,58);
 // ---- breakwaters: rubble with a concrete crest, lights on the heads
 const mole=(P)=>{for(let i=0;i<P.length-1;i++){const[a,b]=P[i],[c,d]=P[i+1],L=Math.hypot(c-a,d-b),q=at(g,a,b,Math.atan2(c-a,d-b)),n=lo?1:Math.round(L/16);for(let k=0;k<n;k++){const z0=k*L/n-1,z1=(k+1)*L/n+1,j=()=>hi?(R()-.5)*2.4:0,r=z=>[[-22+j(),-14,z],[-5.5+j()*.5,-.2+j()*.2,z],[5.5+j()*.5,-.2+j()*.2,z],[22+j(),-14,z]];loft(q,[r(z0),r(z1)],k%2?m.rock:m.rock2);}
   box(q,5,1.2,L+3,m.c2,0,-.1,L/2);if(hi)for(let k=0;k<L*.9;k++){const s=s2(R),u=R(),M=new THREE.Mesh(new THREE.OctahedronGeometry(1.1+R()*1.5,0),R()<.5?m.rock:m.rock2);M.position.set(s*(5+u*9),-.2-u*7.2,R()*L);M.rotation.set(R()*3,R()*3,R()*3);q.add(M);}}
  const e=P[P.length-1];return e;};
 const light=(e,h,c)=>{const q=at(g,e[0],e[1]);loft(q,[ring(24,-14),ring(9,.1)],m.rock);cylo(q,6.5,1.6,m.cn,0,-.6,0,lo?6:12);cylo(q,2.1,h,m.wh,0,1,0,lo?6:12,1.4);for(const k of[.25,.7])cylo(q,2.1-k*.7+.06,h*.18,c,0,1+h*k,0,lo?6:12,2.1-(k+.18)*.7+.06);cylo(q,2.2,.3,m.dk,0,1+h,0,lo?6:12);cylo(q,1.1,1.8,m.gl,0,1.3+h,0,8);cone(q,0,3.1+h,0,1.6,1.1,c,8);};
 const ring=(r,y)=>Array.from({length:9},(_,k)=>[Math.cos(k*2*PI/9)*r,y,Math.sin(k*2*PI/9)*r]);
 light(mole([[-460,26],[-460,410],[-110,410]]),17,m.gn);light(mole([[430,26],[430,410],[110,410]]),9,m.rd);
 // ---- floating dry dock with a corvette on the blocks
 {const D=at(g,262,146);box(D,42,6,146,m.st,0,WL-1.4,0);for(const s of[-1,1]){box(D,5,15,132,cc,s*18.5,WL+8,0);if(hi){fl(D,4.4,130,m.dk,s*18.5,WL+15.55,0);for(let k=0;k<9;k++)box(D,.4,14,.8,m.st,s*15.9,WL+8,-60+k*15);for(const q of[-1,1])rod(D,[s*18.5+q*2.2,WL+16.5,-65],[s*18.5+q*2.2,WL+16.5,65],.07,m.gr,3);box(D,4,4,9,m.wh,s*18.5,WL+17.4,-52);up(D,3,1.2,m.gl,s*18.5,WL+18,-47.4);}}
  crane(D,18.5,20,-1.9,m,cc,lo,.55);D.children[D.children.length-1].position.y=WL+15.5;crane(D,-18.5,-18,1.2,m,cc,lo,.55);D.children[D.children.length-1].position.y=WL+15.5;
  const H=at(D,0,0,0,WL+2.6),red=dm('plain',0x7f3328),sk=dm('skin',0x8d959a),r=(z,w,y0,y1)=>[[-w,y1,z],[-w*.55,y0,z],[w*.55,y0,z],[w,y1,z]],q=(z,w,w2,y1,y2)=>[[-w2,y2,z],[-w,y1,z],[w,y1,z],[w2,y2,z]];
  loft(H,[r(-50,5,1.6,4),r(-10,6.4,0,4),r(26,5.4,0,4),r(50,.4,.8,4)],red);loft(H,[q(-50,5,5.4,4,8),q(-10,6.4,6.6,4,8),q(26,5.4,6.2,4,8.8),q(56,.3,.5,6,10)],sk);box(H,9,4,34,sk,0,10,-6);box(H,8,3.4,12,sk,0,13.4,6);if(hi){box(H,8.2,1,10,m.gl,0,13.8,7.4);rod(H,[0,15,2],[0,25,1],.5,sk,5);box(H,5,3,8,m.gr,0,13,-14);for(let k=0;k<10;k++)box(H,2.4,2,1.6,m.dirt,0,-1,-42+k*9);for(const s of[-1,1]){for(let k=0;k<7;k++)rod(H,[s*8.4,-1.8,-30+k*10],[s*8.4,10,-30+k*10],.1,m.ye,3);for(const y of[3,6.5,10])box(H,1.4,.15,62,m.dirt,s*8,y,0);}for(const s of[-1,1])hcyl(H,.35,8,m.st,s*2.4,.8,-50,'z',5);}else rod(H,[0,14,2],[0,25,1],.8,sk,3);
  if(hi)box(g,3,.3,16,m.st,262,.2,66);}
 // ---- moored craft
 const bt=dm('skin',us?0x8c959b:cn?0x9aa3a8:0x7f8b91);for(const[x,z,ry,L,k]of lo?[[-140,96,0,44,'pc'],[-140,150,0,44,'pc'],[-201,110,PI,52,'pc'],[-60,68,PI/2,30,'tug'],[52,69,-PI/2,48,'lc'],[198,250,0,40,'pc']]:[[-140,96,0,44,'pc'],[-140,150,0,44,'pc'],[-128,96,0,44,'pc'],[-201,110,PI,52,'pc'],[-196,170,PI,30,'tug'],[-60,68,PI/2,30,'tug'],[52,69,-PI/2,48,'lc'],[198,250,0,40,'pc']])boat(g,x,z,ry,L,m,{kind:k,c:k==='tug'?m.dk:bt,beam:k==='lc'?.24:k==='tug'?.28:.17},lo);
 sub(g,-194,242,0,f,m,lo);if(hi){box(g,1.6,.2,9,m.st,-154,-.3,101).rotation.y=PI/2;box(g,1.4,.2,7,m.st,-184.5,-.2,250).rotation.y=PI/2;}
 // ---- headquarters and main warehouse at the origin, cranes on the quay in front
 const wr={roof:us?'flat':cn?'hip':'gable',rm:us?m.roof2:cn?m.roof2:m.roof};house(g,-6,0,34,us?11:12,18,m,lo,{...wr,rows:3});box(g,34.4,1.1,18.4,tm,-6,us?10.4:11.3,0);if(lo){box(g,7,20,7,m.wall,16,10,0);box(g,8.4,3,8.4,m.gl,16,20.6,0);box(g,8.8,.6,8.8,m.roof,16,22.4,0);}
 else{cbox(g,8,18,8,m.wall,16,9,0,.1);for(let k=0;k<5;k++)for(const s of[-1,1])up(g,1.6,1.5,m.gl,16+s*1.8,3+k*3.2,4.05);const o=(r,y)=>Array.from({length:8},(_,k)=>[16+Math.cos((k+.5)*PI/4)*r,y,Math.sin((k+.5)*PI/4)*r]);loft(g,[o(5,18),o(6,19)],m.trim);loft(g,[o(5.2,19),o(5.7,21.8)],m.gl);loft(g,[o(6.4,21.8),o(6.4,22.3),o(4,22.9)],m.roof);pole(g,16,0,22.9,33,.3,m.gr,5);const D=at(g,16,0,.5,27);box(D,5,.9,.5,m.wh,0,0,.5);for(const y of[29.5,31.5])box(g,3,.12,.12,m.gr,16,y,0);for(const s of[-1,1]){box(g,8.2,3.6,.12,m.dk,-6+s*9,1.9,9.02);}}
 flagp(g,-26,12,17,tm,m,lo);crane(g,20,44,.35,m,cc,lo);crane(g,-88,44,-.5,m,cc,lo);crane(g,120,44,2.4,m,cc,lo);
 // ---- stores, workshops, boat sheds
 for(const s of[-1,1])for(let k=0;k<2;k++)house(g,s*136-(s<0?14:0),-14-k*40,68,9,26,m,lo,{roof:'gable',rm:k?m.roof2:m.roof,wm:s<0?m.hall:m.wall});if(hi)for(const s of[-1,1])for(let k=0;k<2;k++)for(let q=0;q<4;q++)up(g,8,5.6,m.door,s*136-(s<0?14:0)-25+q*16.6,2.9,-14-k*40+13.08);
 for(let k=0;k<2;k++)hangar(g,-306+k*30,-22,26,13,52,m,lo,{ry:0,rise:4,rm:cn?m.roof:m.roof2,open:hi&&k?.7:0});hangar(g,262,-34,54,20,60,m,lo,{ry:0,rise:5,rm:m.roof});house(g,310,-40,26,9,50,m,lo,{roof:'flat',wm:m.wall2,rows:2});
 if(hi)for(let k=0;k<2;k++)fl(g,.4,60,m.st,-306+k*30,yM,24);
 // containers on the quay, ammunition crates, pipes
 const cs=[m.rd,m.bl,m.gs2,m.or,m.gr,m.dirt];for(let r=0;r<(lo?3:4);r++)for(let k=0;k<(lo?3:7);k++){const n=lo?1:1+Math.floor(R()*3);for(let y=0;y<n;y++)box40(g,(lo?200:196)+k*(lo?7:3),(lo?8:4)+r*13.5-(lo?0:6),0,cs[Math.floor(R()*6)],y*2.6+.1,m,lo);}
 // ---- fuel depot
 const U=grp(g,330,0,-160);fl(U,120,120,m.dirt,0,.03,0);for(let k=0;k<4;k++)tankv(U,(k%2?28:-28),(k>1?28:-28),18,14,m,lo);for(const[x,z,r]of[[0,-58,0],[0,58,0],[-58,0,PI/2],[58,0,PI/2]])box(at(U,x,z,r),116,2,.8,m.cn,0,1,0);if(hi)for(const q of[0,.9,1.8])rod(g,[250+q,.7,-160],[250+q,.7,30],.25,m.gr,5);
 // ---- administration, barracks, roads, parking
 house(g,0,-126,56,us?12:13,16,m,lo,{...wr,rows:us?3:4});flagp(g,0,-112,16,tm,m,lo);for(let r=0;r<2;r++)for(const s of[-1,1])house(g,s*46,-182-r*46,56,ru?14:10,13,m,lo,{...wr,rows:ru?4:3,wm:r?m.wall2:m.wall});house(g,-340,-150,50,8,24,m,lo,{roof:'gable',rm:m.roof2,wm:m.wall2,rows:1});house(g,-340,-200,50,8,24,m,lo,{roof:'gable',rm:m.roof,wm:m.wall2,rows:1});
 {const x=118,z=-160;for(let k=0;k<(lo?1:4);k++)pole(g,lo?x:x+(k&1?3:-3),lo?z:z+(k&2?3:-3),0,22,lo?1.6:.4,m.st,lo?4:5);cylo(g,5.4,6,m.tank,x,22,z,lo?8:14);if(hi){cone(g,x,28,z,5.6,1.8,m.st,14);cylo(g,5.45,1,tm,x,24.5,z,14);}}
 for(const[x,z,w,d]of[[0,-88,760,9],[0,-205,9,234],[0,-300,760,8],[-95,-190,7,216],[95,-190,7,216],[-385,-160,7,290],[235,-190,7,216],[0,-46,9,84]])fl(g,w,d,m.rd2,x,lo?.02:.06,z);
 if(hi){for(let k=0;k<30;k++)fl(g,4,.2,m.wh,-365+k*25,.1,-88);
  const C=[m.wh,m.gr,m.dk,m.bl,m.rd,m.dirt];lot(g,-52,-104,10,m,R,C);lot(g,52,-104,10,m,R,C);for(const[x,z,a,c,k]of[[60,20,1.57,m.gs2,'box'],[-60,28,1.57,m.gs2,'flat'],[-120,24,-1.57,m.tank,'tank'],[160,26,1.57,m.gs2,'box'],[-170,90,0,m.gs2,'box'],[170,130,0,m.gs2,'flat'],[-40,-88,1.57,m.gs2,'box'],[120,-88,-1.57,m.gs2,'box'],[-166,200,PI,m.gs2,'tank']])truck(g,x,z,a,m,c,k);
  for(let k=0;k<16;k++)lamp(g,-360+k*48,-82,PI,m);for(let k=0;k<26;k++)tree(g,(k%2?1:-1)*(8+Math.floor(k/2)*7.2),-206+(k%4<2?0:46),.8+R()*.5,m);for(let k=0;k<8;k++)cbox(g,4,1.8,2,m.dirt,-226+k%4*5,1+(k>3?1.9:0),22,.05);}
 for(const x of lo?[-200,60,300]:[-230,-130,-40,70,150,300])mast(g,x,30,22,m,lo);
 fence(g,-440,-322,440,12,m,lo,[-8,8,-322],true);{const G=grp(g,0,0,-314);G.rotation.y=PI;gatehouse(G,0,0,m,lo,tm);}
 return{g};}
for(const f of['us','cn','ru']){DETAIL[f].air=(t,lo)=>Object.assign({dust:.04},airbase(f,t,lo));DETAIL[f].port=(t,lo)=>Object.assign({dust:.04},portbase(f,t,lo));['strip_a','strip_b','strip_c','strip'].forEach((k,i)=>{DETAIL[f][k]=(t,lo)=>Object.assign({dust:.04},strip(f,t,lo,i));});}
}
