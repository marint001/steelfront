'use strict';
// More Khmer temples (src/js/temples.js), made of the parts in detail_temples.js: Ta Krabey, Ta Muen and Ta Muen Tot, Muang Tam, Sdok Kok Thom, Banteay Chhmar.
// Outlines after OpenStreetMap. Front at +z (all of them look east, so yaw is about 90), ground at y = 0.
Object.assign(TMP,(()=>{
 const{bar,solid,ran,up,heap,vault,wall,pillar,gopura}=TMP,F=3;
 // the same T, but what fn builds is turned by q quarters around (x, z)
 const turn=(T,q,x,z,fn)=>{const a=q*Math.PI/2,c=Math.round(Math.cos(a)),s=Math.round(Math.sin(a)),S={...T,g:grp(T.g,x,0,z),sol:[],floor:[]};S.g.rotation.y=a;fn(S);
  for(const k of['sol','floor'])for(const b of S[k])T[k].push([x+b[0]*c+b[1]*s,z-b[0]*s+b[1]*c,...(q%2?[b[3],b[2]]:[b[2],b[3]]),...b.slice(4)]);};
 // water inside a stone rim. R: rectangles [x0, z0, x1, z1] of water, P: corners of the rim
 const pool=(T,R,P,o={})=>{const w=dm('glass',0x1c2a22),h=o.h||.55;for(const[x0,z0,x1,z1]of R){box(T.g,x1-x0,.4,z1-z0,w,(x0+x1)/2,-.04,(z0+z1)/2);T.floor.push([(x0+x1)/2,(z0+z1)/2,(x1-x0)/2,(z1-z0)/2,4]);T.sol.push([(x0+x1)/2,(z0+z1)/2,(x1-x0)/2,(z1-z0)/2,0,-F,.8,T.no]);}
  P.forEach((a,i)=>{const b=P[(i+1)%P.length],ax=Math.abs(a[0]-b[0])>.01?'x':'z',k=ax==='x'?0:1,p=Math.min(a[k],b[k]),q=Math.max(a[k],b[k]),c=a[1-k];
   bar(T,ax,p-.45,q+.45,c,.9,-F,h*.6,T.st);if(o.naga){TMP.naga(T,ax,p+.9,q-.9,c,o.naga);}else{bar(T,ax,p-.3,q+.3,c,.6,h*.6,h,T.old);solid(T,ax,p,q,c,.6,-F,.86);}});};
 // a cross-shaped storey that stands on something
 const storey=(T,x,z,w,y0,y1,m)=>{const H=y1-y0,y=(y0+y1)/2;for(const[a,b]of T.lo?[[1,.56],[.56,1],[.8,.8]]:[[1,.56],[.56,1],[.8,.8],[.91,.69],[.69,.91]])up(box(T.g,w*a,H,w*b,m,x,y,z));};
 // storeys that get smaller: L = [width, height] each; orn: with leaves of stone in front
 const steps=(T,x,z,y,L,orn,bud)=>{for(const[w,h]of L){storey(T,x,z,w*.94,y,y+h*.72,T.st);storey(T,x,z,w,y+h*.72,y+h,orn?T.carve:T.old);T.sol.push([x,z,w*.42,w*.42,0,y,y+h,T.no]);
   if(orn)for(const[u,v]of[[0,1],[.36,.92],[-.36,.92],[.58,.76],[-.58,.76]])for(let q=0;q<4;q++){const c=[1,0,-1,0][q],s=[0,1,0,-1][q],a=w*.5,M=up(cyl(T.g,u?w*.06:w*.1,.04,h*1.05,T.carve,x+(u*c+v*s)*a,y+h*.55,z+(v*c-u*s)*a,'y',4));M.rotation.y=Math.PI/4;}y+=h;}
  if(bud){const r=bud;up(cyl(T.g,r*1.1,r*1.2,r*.4,T.carve,x,y+r*.2,z,'y',T.lo?6:14));up(cyl(T.g,r,r*.55,r*.9,T.carve,x,y+r*.85,z,'y',T.lo?6:14));up(cyl(T.g,r*.55,.06,r,T.st,x,y+r*1.8,z,'y',T.lo?6:10));}return y;};
 // one of the calm faces of the time of Jayavarman VII: s high, the back on the wall at distance r from (x, z), a: where it looks
 const PRO=[[0,.17,.12],[.05,.27,.2],[.14,.36,.27],[.26,.42,.3],[.4,.455,.31],[.55,.47,.315],[.68,.47,.3],[.8,.45,.27]];
 const face=(T,x,z,r,a,y,s)=>{const g=grp(T.g,x,y,z);g.rotation.y=a;const n=T.lo?5:13,ring=(v,w,d)=>[...Array.from({length:n},(_,i)=>{const t=Math.PI*i/(n-1);return[Math.cos(t)*w*s,v*s,r+Math.pow(Math.sin(t),.8)*d*s];}),[-w*s,v*s,r-.7],[w*s,v*s,r-.7]];
  up(loft(g,PRO.map(p=>ring(...p)),T.st));const at=(u,v)=>{let i=1;while(i<PRO.length-1&&PRO[i][0]<v)i++;const A=PRO[i-1],B=PRO[i],k=(v-A[0])/(B[0]-A[0]),w=A[1]+(B[1]-A[1])*k,d=A[2]+(B[2]-A[2])*k;return r+Math.pow(Math.max(0,1-(u/w)*(u/w)),.4)*d*s;};
  up(loft(g,[[.36,.085,.1],[.4,.09,.13],[.5,.05,.07],[.62,.035,.02]].map(([v,w,d])=>[[-w*s,v*s,at(0,v)-.1*s],[-w*.5*s,v*s,at(0,v)+d*.7*s],[w*.5*s,v*s,at(0,v)+d*.7*s],[w*s,v*s,at(0,v)-.1*s]]),T.st));
  up(loft(g,[[.79,.47,.29],[.8,.5,.33],[.87,.5,.33],[.88,.46,.28],[.98,.36,.2]].map(p=>ring(...p)),T.carve));if(T.lo)return;
  const roll=(u0,v0,u1,v1,R,m,flat=.55)=>{const A=new THREE.Vector3(u0*s,v0*s,at(u0,v0)),B=new THREE.Vector3(u1*s,v1*s,at(u1,v1)),d=B.clone().sub(A),M=cyl(g,R*s,R*s,d.length()*1.06,m,0,0,0,'y',8);M.position.copy(A).add(B).multiplyScalar(.5);M.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),d.normalize());M.scale.z=flat+.3;up(M);};
  for(const q of[-1,1]){roll(0,.225,q*.13,.235,.03,T.st);roll(q*.13,.235,q*.23,.262,.02,T.st);roll(0,.283,q*.12,.29,.026,T.st);roll(q*.12,.29,q*.23,.266,.018,T.st); // lips with their smile
   roll(q*.09,.52,q*.2,.505,.026,T.st);roll(q*.2,.505,q*.32,.535,.02,T.st);roll(q*.1,.56,q*.21,.575,.03,T.st);roll(q*.21,.575,q*.33,.55,.022,T.st);roll(q*.04,.63,q*.19,.665,.02,T.carve);roll(q*.19,.665,q*.36,.63,.016,T.carve);
   up(box(g,.07*s,.4*s,.16*s,T.st,q*.48*s,.45*s,r+.02*s));up(box(g,.085*s,.12*s,.13*s,T.carve,q*.48*s,.21*s,r+.04*s));}
  for(let i=-3;i<=3;i++)up(cyl(g,.05*s,.012*s,.15*s,T.carve,i*.115*s,.94*s,at(i*.115,.8)-.03*s,'y',4));};
 // a tower with a face on each side, on top of a gateway. left: how many of its storeys still stand
 const faces=(T,x,z,w,y,s,left=3)=>{storey(T,x,z,w*1.1,y,y+.7,T.carve);storey(T,x,z,w,y+.7,y+s+1,T.st);T.sol.push([x,z,w*.46,w*.46,0,y,y+s+1,T.no]);for(let q=0;q<4;q++)face(T,x,z,w*.5-.1,q*Math.PI/2,y+.8,s);
  return steps(T,x,z,y+s+1,[[w*.98,w*.2],[w*.76,w*.17],[w*.52,w*.14]].slice(0,left),true,left>2?w*.2:0);};
 // a gallery along x with reliefs on its wall and pillars in front of it, much of it fallen; every stretch of about 12 m has its own fate
 const relief=(T,L,seed)=>{const n=Math.round(L/12),l=L/n;TMP.pave(T,-L/2,-1,L/2,4.4,T.old,.12);for(let i=0;i<n;i++){const a=-L/2+i*l,b=a+l,f=ran(i,seed,5);wall(T,'x',a,b,0,.95,f>.36?3.7:3.1,{m:T.carve,ruin:f>.36?0:.75,doors:i===n>>1?[[(a+b)/2,1.8,2.5]]:[]});
   for(let k=0;k<4;k++){const x=a+l*(k+.5)/4;if(f>.36||ran(i,k,seed)>.5)pillar(T,x,3.6,.5,2.9);}
   if(f>.36){up(bar(T,'x',a,b,3.6,.6,2.9,3.4,T.st));solid(T,'x',a,b,3.6,.6,2.9,3.4);}if(f>.62)vault(T,'x',a,b,1.8,4.9,3.55,2);
   if(f<=.36)heap(T,(a+b)/2,2+ran(i,3),2.6,1.8,T.lo?5:26);else if(f<.5)heap(T,b-2,5.2,1.7,1,T.lo?3:12,0,false);}};
 return{turn,pool,storey,steps,face,faces,relief};
})());

// ---------------- the pass of Ta Muen and Ta Krabey ----------------
// Ta Krabey (Ta Kwai): a single tower in the shape of a cross, never finished: its storeys are rough blocks without carving
DETAIL.temple.tk_main=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late');TMP.pave(A,-5.6,-5.6,5.6,5.6,A.old,.06);
 TMP.gopura(T,{c:2.6,wl:1.9,wd:1.45,pl:2,pw:1.35,h:5,hw:3.5,roof:1,dw:1.5,gh:2,win:0});for(const s of[-1,1])for(const q of[-1,1])TMP.bar(A,'x',s*2.6-1,s*2.6+1,q*2.6,2,-3,1.1,A.st);
 const y=TMP.steps(T,0,0,5,[[5.9,2.2],[5.2,1.9],[4.4,1.7],[3.5,1.5],[2.5,1.2]],false,0);if(!lo)TMP.heap(T,0,0,.9,.5,7,y,false);
 TMP.heap(T,7.4,-6,1.6,.9,lo?4:16);TMP.heap(T,-7,6.6,1.3,.7,lo?3:10,0,false);return TMP.end(T);};
// Ta Muen Tot: the chapel of a hospital from the time of Jayavarman VII, a tower in a wall of laterite and a pond outside
DETAIL.temple.tt_main=(t,lo)=>{const T=TMP.begin(lo,'late'),P=TMP.use(T,'pink'),{wall,hall,gopura,tower,heap,pool}=TMP;TMP.pave(T,-1.6,-2,1.6,14,T.old);
 gopura(T,{z:17,c:2.3,wl:3.2,wd:1.6,pl:1.7,pw:1.4,h:3.9,hw:3,dw:1.6,gh:2,win:2.4});for(const s of[-1,1]){wall(T,'x',s>0?5.6:-12,s>0?12:-5.6,17,.9,2.3,{ruin:s>0?.4:.1});wall(T,'z',-20,17.4,s*12,.9,2.3,{ruin:s>0?.15:.45});}wall(T,'x',-12.4,12.4,-20,.9,2.3,{ruin:.3});
 tower(T,0,-7,6,4.3,7.2,{n:4,tiers:3,doors:[[1,0],[-1,0],[0,-1]]});hall(T,'z',-3.8,2.6,0,3.8,3.2,{ends:2,win:2.6,roof:1.9,gable:2.2});TMP.front(P,'z',4,0,1.2,2.7,1.8,false);hall(T,'z',3,9,-7.4,4,2.7,{ends:1,ruin:.45});
 pool(T,[[15.4,8,26.6,17]],[[15,7.6],[27,7.6],[27,17.4],[15,17.4]]);heap(T,6.4,-14,1.7,.9,lo?4:16);return TMP.end(T);};
// Ta Muen: a rest house for pilgrims on the road from Angkor to Phimai, windows only to the south
DETAIL.temple.tr_main=(t,lo)=>{const T=TMP.begin(lo,'late'),{wall,gable,vault,tower,heap}=TMP;TMP.pave(T,-2.6,-3,2.6,9,T.old);wall(T,'z',-3,8.4,-2.4,1,3.3,{win:2.1});wall(T,'z',-3,8.4,2.4,1,3.3);wall(T,'x',-2.8,2.8,8.4,.9,3.3,{doors:[[0,1.5,2.4]]});
 vault(T,'z',-3,8.7,0,6,3.3,2.3);gable(T,'z',8.6,0,5.8,3.3,2.7,false);tower(T,0,-5.4,6.2,4.2,6.6,{n:4,tiers:4,doors:[[0,-1]]});heap(T,-5.4,4,1.3,.7,lo?3:10,0,false);return TMP.end(T);};

// ---------------- Muang Tam ----------------
// Outer wall with four gateways and the four ponds in the shape of an L, each inside the body of a five-headed serpent
DETAIL.temple.mt_wall=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),{wall,gopura,turn,pool}=TMP;
 const gate=(S,c,wl)=>gopura(S,{c,wl,wd:2.1,pl:2.8,pw:1.8,h:4.4,hw:3.5,roof:0,dw:2.1,gh:2.6});turn(T,0,0,60,S=>gate(S,3.4,7));turn(T,2,0,-60,S=>gate(S,2.9,4.5));turn(T,1,54,0,S=>gate(S,2.9,4.5));turn(T,3,-54,0,S=>gate(S,2.9,4.5));
 for(const s of[-1,1]){for(const q of[-1,1]){const g=q>0?10.6:7.6;wall(A,'x',s>0?g:-54.4,s>0?54.4:-g,q*60,.9,2.8);wall(A,'z',q>0?7.6:-60,q>0?60:-7.6,s*54,.9,2.8);
   const R=[[6.5,30.5,46,48],[28,8.5,46,30.5]].map(([a,b,c,d])=>[Math.min(s*a,s*c),Math.min(q*b,q*d),Math.max(s*a,s*c),Math.max(q*b,q*d)]);pool(T,R,[[6.5,30.5],[6.5,48],[46,48],[46,8.5],[28,8.5],[28,30.5]].map(([x,z])=>[s*x,q*z]),{naga:3});}
  TMP.pave(A,s>0?22:-51,-1.7,s>0?51:-22,1.7,A.old,.07);TMP.pave(A,-1.9,s>0?26:-57,1.9,s>0?56:-26,A.old,.07);}
 return TMP.end(T);};
// Five towers of brick on one platform, the middle one fell; gallery of sandstone with gateways, two libraries
DETAIL.temple.mt_main=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),B=TMP.use(T,'brick'),{wall,hall,gopura,tower,heap,turn,front}=TMP;TMP.pave(A,-18,-22,18,22,A.old,.07);
 turn(T,0,0,24,S=>gopura(TMP.use(S,'brick'),{c:2.9,wl:4.6,wd:1.9,pl:2,pw:1.6,h:4.4,hw:3.3,roof:0,gh:2.5,dw:1.9}));turn(T,2,0,-24,S=>gopura(S,{c:2.4,wl:2.6,wd:1.7,pl:1.4,pw:1.5,h:3.9,hw:3.1,roof:0,gh:2.1}));for(const s of[-1,1])turn(T,s>0?1:3,s*20.4,0,S=>gopura(S,{c:2.3,wl:2.4,wd:1.7,pl:1.3,pw:1.4,h:3.8,hw:3,roof:0,gh:2}));
 for(const s of[-1,1]){for(const q of[-1,1]){const g=q>0?7.6:5.1;hall(T,'x',s>0?g:-21.9,s>0?21.9:-g,q*24,3,2.8,{win:2.4,ends:-1,ruin:s*q<0?.3:0,roof:s*q>0&&q<0?1.5:0});hall(T,'z',q>0?4.8:-22.3,q>0?22.3:-4.8,s*20.4,3,2.8,{win:2.4,ends:-1,ruin:s*q>0?.25:0});}
  hall(B,'z',10.6,17,s*10,4.6,2.6,{ends:1,ruin:.4,th:.8});}
 for(const[h,m]of[[0,.9],[.5,.45],[1,0]])TMP.bar(A,'x',-13-m,13+m,-4.6,21+m*2,h?h-.5:-3,h+.1,h===.5?A.carve:A.st);A.sol.push([0,-4.6,13,10.5,0,-3,1.1,A.no]);
 for(const s of[-1,1]){tower(B,s*8,1,5.4,5.2,8.4,{n:4,tiers:4,doors:[[0,1],[s,0],[0,-1]]});tower(B,s*4.6,-9.6,5.2,5.2,7.9,{n:4,tiers:s>0?4:3,doors:[[0,1],[s,0],[0,-1]]});}
 tower(B,0,1.4,6.2,2.1,8,{n:4,tiers:0,doors:[]});heap(B,-3,8.6,1.8,.9,lo?4:16);return TMP.end(T);};

// ---------------- Sdok Kok Thom ----------------
// Outer wall of laterite, the large eastern gateway and the moat in two halves
DETAIL.temple.sk_wall=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),{wall,gopura,pool}=TMP;gopura(T,{z:64,c:3.5,wl:6.6,wd:2.3,pl:3.4,pw:1.9,h:4.9,hw:3.7,roof:1,dw:2.2,gh:2.9});
 wall(A,'x',-58.5,58.5,-65,1,2.6,{doors:[[0,2.4,2.6]],ruin:.12});for(const s of[-1,1]){wall(A,'x',s>0?10.3:-58.5,s>0?58.5:-10.3,64,1,2.6);wall(A,'z',-65,64,s*58.5,1,2.6,{ruin:s>0?.2:0});
  const m=(a,b)=>s>0?[a,b]:[-b,-a],R=(a,z0,b,z1)=>{const[x0,x1]=m(a,b);return[x0,z0,x1,z1];};pool(A,[R(34.8,-46,44,48),R(12,38.8,34.8,48),R(12,-46,34.8,-36.8)],[[12,38.8],[12,48],[44,48],[44,-46],[12,-46],[12,-36.8],[34.8,-36.8],[34.8,38.8]].map(([x,z])=>[s*x,z]));}
 TMP.pave(A,-3,25,3,58,A.old,.07);return TMP.end(T);};
// Court with gallery, main tower on its terrace, two libraries
DETAIL.temple.sk_main=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),{wall,hall,gopura,tower,heap,turn,front,bar}=TMP;TMP.pave(A,-16.4,-20,16.4,21,A.old,.07);
 gopura(T,{z:22.5,c:3.1,wl:6.2,wd:2,pl:2.8,pw:1.7,h:4.6,hw:3.5,roof:1,gh:2.7,dw:2});turn(T,2,0,-20.8,S=>gopura(S,{c:2.7,wl:6,wd:1.9,pl:2,pw:1.6,h:4,hw:3.2,roof:0,gh:2.3}));for(const s of[-1,1])turn(T,s>0?1:3,s*18.4,-5,S=>gopura(S,{c:2.7,wl:6,wd:1.9,pl:1.8,pw:1.6,h:4,hw:3.2,roof:s>0?1:0,gh:2.3}));
 for(const s of[-1,1]){hall(A,'x',s>0?9.4:-20.1,s>0?20.1:-9.4,22.5,3.4,2.9,{win:2.8,ends:-1,roof:s>0?1.6:0});hall(A,'x',s>0?8.8:-20.1,s>0?20.1:-8.8,-20.8,3.4,2.9,{win:2.8,ends:-1,ruin:s>0?.3:0});hall(A,'z',4,20.8,s*18.4,3.4,2.9,{win:2.8,ends:-1,roof:s<0?1.6:0,ruin:s>0?.2:0});hall(A,'z',-19.1,-13.8,s*18.4,3.4,2.9,{win:2.8,ends:-1});
  hall(T,'z',8.4,16.8,s*10.2,5,3.6,{ends:1,win:2.1,roof:s>0?2.3:0,gable:2.7,ruin:s>0?0:.12});for(const q of[-1,1])TMP.pillar(T,s*4.4,6.6+q*1.6+4,.4,1.5);}
 for(const[h,m]of[[0,1.4],[.6,.7],[1.2,0]])bar(A,'x',-6.6-m,6.6+m,-3,13.4+m*2,h?h-.6:-3,h+.1,h===.6?A.carve:A.st);A.sol.push([0,-3,6.8,6.9,0,-3,1.3,A.no]);
 tower(T,0,-3,9.4,7.4,13.6,{n:5,tiers:4,doors:[[1,0],[-1,0],[0,-1],[0,1]]});heap(T,8.6,-13.5,2.2,1.2,lo?5:20);return TMP.end(T);};

// ---------------- Banteay Chhmar ----------------
// Gateway in the middle of a side: passage under a tower with faces, smaller ones on both wings
DETAIL.temple.bc_gate=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.gopura(T,{c:3.6,wl:13,wd:2.4,pl:3.8,pw:2,h:5.4,hw:4.1,roof:1,dw:2.5,gh:3});TMP.faces(T,0,0,6.8,5.3,4.6,3);TMP.faces(T,-10.6,0,5,4.4,3.3,2);
 TMP.storey(T,10.6,0,5,4.4,6.4,T.st);TMP.heap(T,11.4,5.4,2.4,1.5,lo?5:26);TMP.heap(T,-6,-6.4,1.7,1,lo?4:14,0,false);return TMP.end(T);};
DETAIL.temple.bc_gal=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.relief(T,100,3);return TMP.end(T);};
DETAIL.temple.bc_gal2=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.relief(T,72,11);return TMP.end(T);};
DETAIL.temple.bc_corner=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.hall(T,'x',-4.4,4.4,0,8,3.9,{win:2.5,side:[0],gable:3,ends:3,roof:3});TMP.heap(T,6,5.4,2,1.2,lo?5:18);return TMP.end(T);};
// Three shrines one behind the other, joined by halls, towers with faces above them; to the sides galleries under their own stones
DETAIL.temple.bc_core=(t,lo)=>{const T=TMP.begin(lo,'grey'),{hall,gopura,faces,heap,storey}=TMP;TMP.pave(T,-13,-50,13,50,T.old,.06);
 for(const[z,w,y,s,n]of[[-34,6.4,5,4.2,2],[0,8,5.8,5.4,3],[34,6.4,5,4.2,3]]){gopura(T,{z,c:w*.5+.1,wl:4.6,wd:2,pl:3.2,pw:1.8,h:y,hw:3.8,roof:1,gh:2.7,dw:2});faces(T,0,z,w,y,s,n);}
 for(const s of[-1,1]){hall(T,'z',s>0?9:-26,s>0?26:-9,0,5,3.8,{win:2.6,side:[s*17.5],ends:-1,roof:s>0?2.4:0,ruin:s>0?0:.2});
  for(const q of[-1,1]){hall(T,'z',q>0?4:-46,q>0?46:-4,s*17,4.4,3.4,{win:3,side:[q*17,q*34],ends:-1,ruin:s*q>0?.55:.2,roof:s<0&&q>0?2:0});
   if(s*q>0){hall(T,'x',s*17-2.4,s*17+2.4,q*25,4.8,4,{win:0,side:[s*17]});faces(T,s*17,q*25,5,4,3.2,s>0?2:1);}else heap(T,s*15.5,q*26,3.4,2.4,lo?7:40);}
  hall(T,'x',s>0?7.5:-15,s>0?15:-7.5,0,4,3.4,{win:0,ends:-1,ruin:.3});heap(T,s*8.5,-20,2.6,1.7,lo?5:26);}
 heap(T,8.6,42,2.4,1.5,lo?5:24);heap(T,-8,12.5,2.2,1.3,lo?4:18);heap(T,-9.6,-41,2.8,1.9,lo?5:26);return TMP.end(T);};
// Hall of the Dancers: pillars in rows under a frieze, open to the sky
DETAIL.temple.bc_hall=(t,lo)=>{const T=TMP.begin(lo,'grey'),{wall,pillar,bar,solid,up,heap,front}=TMP;TMP.pave(T,-11,-13,11,13,T.old,.1);for(const s of[-1,1]){wall(T,'z',-13,13,s*11,.8,3.8,{win:3,doors:[[0,2,2.6]],ruin:s>0?.3:0});wall(T,'x',-11,11,s*13,.8,4.2,{doors:[[-6,1.8,2.5],[0,2.4,2.8],[6,1.8,2.5]],m:T.carve});front(T,'z',s*15.4,0,2,3.4,2.7,false);
  for(const c of[3,6.6]){for(let i=0;i<8;i++)if(TMP.ran(i,c,s)>.16)pillar(T,s*c,-10.8+i*3.08,.5,3.5);if(!(s>0&&c>4)){up(bar(T,'z',-12,12,s*c,.6,3.5,4.3,T.carve));solid(T,'z',-12,12,s*c,.6,3.5,4.3);}}}
 heap(T,7.8,6,2.2,1.4,lo?5:22);return TMP.end(T);};
DETAIL.temple.bc_lib=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.hall(T,'z',-5.5,5.5,0,6,4,{win:2.4,ends:2,gable:3,roof:2.6,dw:1.8});TMP.heap(T,4.8,-4.6,1.8,1.1,lo?4:16);return TMP.end(T);};
// Causeway over the moat: gods on one side and demons on the other hold a serpent, many have lost their heads
DETAIL.temple.bc_giants=(t,lo)=>{const T=TMP.begin(lo,'grey'),g=T.g,L=28;TMP.pave(T,-6.4,-L,6.4,L,T.old,.08);
 for(const s of[-1,1]){TMP.bar(T,'z',-L,L,s*6.3,1.8,-2.4,.2,T.st);T.sol.push([s*5.8,0,.8,L,0,-3,1.5,T.no]);TMP.naga(T,'z',L-3,L,s*5.2,2);
  const y=.95;TMP.bar(T,'z',-L+1,L-2,s*5.15,.42,y,y+.42,T.carve);const n=lo?12:23;for(let i=0;i<n;i++){const z=-L+1.6+i*(2*L-5)/(n-1),f=TMP.ran(i,s,3),x=s*6.1;if(f<.13)continue;
   box(g,1,.6,1.2,T.st,x,.4,z);const b=cyl(g,.34,.46,1,T.st,x,1.15,z,'y',lo?5:8);b.scale.z=1.25;if(!lo){for(const q of[-1,1]){box(g,.95,.24,.24,T.st,x-s*.45,1.25,z+q*.52);cyl(g,.2,.2,.3,T.st,x,1.55,z+q*.5,'y',6);}box(g,.7,.26,1.3,T.st,x-s*.35,.62,z);}
   if(f>.42){cyl(g,.24,.3,.5,T.st,x,1.92,z,'y',lo?5:9);cyl(g,.33,.27,.14,T.carve,x,2.16,z,'y',lo?5:9);cyl(g,.24,.05,.42,T.carve,x,2.42,z,'y',lo?4:8);}}}
 return TMP.end(T);};
// One of the small temples around it, a single tower with faces (Prasat Ta Prohm and others)
DETAIL.temple.bc_sat=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.gopura(T,{c:3.3,wl:3.4,wd:1.9,pl:3.4,pw:1.7,h:5,hw:3.7,roof:1,dw:2,gh:2.7,win:2.4});TMP.faces(T,0,0,6.4,4.9,4.4,3);TMP.heap(T,7,6,2,1.2,lo?5:20);TMP.heap(T,-6.4,-6.6,1.6,1,lo?4:14);return TMP.end(T);};
