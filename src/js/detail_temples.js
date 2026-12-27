'use strict';
// Khmer temples (src/js/temples.js): `DETAIL.temple.<part>(team, lo)`, front at +z, ground at y = 0. Floors are level with the ground, so that soldiers
// walk in and out; foundations go 3 m down. `sol` are the boxes that stop shells, vehicles and soldiers: [x, z, half width, half depth, 0, bottom, top].
// Kinds of surface for godot/scripts/stone.gdshader: plain = built of blocks, skin = carved, rubber = a single block, team = laterite.
// Walls and roofs are cut into pieces of at most 2.4 m, because stone.gdshader lowers the points of broken walls (temple.gd). `up` marks what hangs over a
// passage: it falls down as a whole.
DETAIL.temple={};
const TMP=(box0=>{
 const box=(p,w,h,d,m,x,y,z)=>{const M=new THREE.Mesh(new THREE.BoxGeometry(w,h,d,Math.ceil(w/2.4),1,Math.ceil(d/2.4)),m);M.position.set(x||0,y||0,z||0);p.add(M);return M;},up=M=>{M.userData.over=true;return M;};
 const F=3,ran=(a,b=0,c=0)=>{const s=Math.sin(a*12.9898+b*78.233+c*37.719)*43758.5453;return s-Math.floor(s);};
 const shade=(c,k)=>new THREE.Color(c).multiplyScalar(k).getHex();
 const STONE={grey:[0x827d75,0x8d877b,0x77726a],pink:[0xb08a76,0xba9682,0x9c7a69],late:[0x84543f,0x8e5d47,0x764a38],brick:[0x9b5b43,0xa66c52,0x86503c]};
 // a model under construction
 const begin=(lo,stone)=>{const root=new THREE.Group(),kind=stone==='late'?'team':'plain',c=STONE[stone];return{root,g:grp(root),lo,hi:!lo,sol:[],floor:[],no:['grey','pink','late','brick','water'].indexOf(stone),stone,st:dm(kind,c[0]),carve:dm('skin',c[1]),old:dm(kind,c[2]),loose:i=>dm('rubber',shade(c[i%3],.9+.05*(i%5))),dark:dm('skin',0x2a2622)};};
 const use=(T,stone)=>({...T,...(({st,carve,old,loose,dark,no})=>({st,carve,old,loose,dark,no,stone}))(begin(T.lo,stone))}); // the same model, another stone
 const end=T=>({g:T.root,sol:T.sol.map(q=>q.map(v=>+v.toFixed(2))),floor:T.floor});
 // a beam or wall from a0 to a1 along the axis ax, c is its place across
 const bar=(T,ax,a0,a1,c,th,y0,y1,m)=>ax==='x'?box(T.g,a1-a0,y1-y0,th,m,(a0+a1)/2,(y0+y1)/2,c):box(T.g,th,y1-y0,a1-a0,m,c,(y0+y1)/2,(a0+a1)/2);
 const solid=(T,ax,a0,a1,c,th,y0,y1)=>T.sol.push(ax==='x'?[(a0+a1)/2,c,(a1-a0)/2,th/2,0,y0,y1,T.no]:[c,(a0+a1)/2,th/2,(a1-a0)/2,0,y0,y1,T.no]);
 const at=(ax,a,c)=>ax==='x'?[a,c]:[c,a];
 // a wall with mouldings, doorways [[place, width, height]], windows with stone balusters every `win` metres and, if `ruin` > 0, a broken top
 function wall(T,ax,a0,a1,c,th,h,o={}){const m=o.m||T.st,D=(o.doors||[]).slice().sort((a,b)=>a[0]-b[0]);let p=a0;
  const seg=(u,v)=>{const L=v-u;if(L<.05)return;
   if(o.ruin){const n=Math.max(1,Math.round(L/2.1));for(let i=0;i<n;i++){const y=Math.max(.8,h-Math.round(o.ruin*h*ran(u+i,c,h)/.4)*.4);bar(T,ax,u+L*i/n,u+L*(i+1)/n,c,th,-F,y,m);solid(T,ax,u+L*i/n,u+L*(i+1)/n,c,th,-F,y);}if(T.hi)bar(T,ax,u,v,c,th+.34,-F,.42,m);return;}
   solid(T,ax,u,v,c,th,-F,h);const n=o.win&&L>2.2?Math.max(1,Math.floor(L/o.win)):0;
   if(T.hi&&n){const w=1.15,y0=1.05,y1=Math.min(2.2,h-.7);bar(T,ax,u,v,c,th,-F,y0,m);bar(T,ax,u,v,c,th,y1,h,m);let q=u;for(let i=0;i<n;i++){const x=u+L*(i+.5)/n;bar(T,ax,q,x-w/2,c,th,y0,y1,m);q=x+w/2;for(let k=0;k<5;k++){const[X,Z]=at(ax,x+(k-2)*.23,c);cyl(T.g,.075,.075,y1-y0,T.carve,X,(y0+y1)/2,Z,'y',6);}for(const s of[-1,1]){bar(T,ax,x-w/2-.14,x+w/2+.14,c+s*th/2,.12,y0-.16,y0,T.carve);bar(T,ax,x-w/2-.14,x+w/2+.14,c+s*th/2,.12,y1,y1+.16,T.carve);}}bar(T,ax,q,v,c,th,y0,y1,m);}
   else bar(T,ax,u,v,c,th,-F,h,m);
   if(T.hi){bar(T,ax,u,v,c,th+.42,-F,.32,m);bar(T,ax,u,v,c,th+.24,.32,.6,T.carve);bar(T,ax,u,v,c,th+.24,h-.5,h-.24,T.carve);bar(T,ax,u,v,c,th+.46,h-.24,h,m);}};
  for(const[d,w,dh=2.5]of D){seg(p,d-w/2);p=d+w/2;if(!o.ruin||ran(d,c)>.35){if(dh<h-.1){up(bar(T,ax,d-w/2,d+w/2,c,th,dh,Math.max(dh+.6,o.ruin?dh+.6:h),m));solid(T,ax,d-w/2,d+w/2,c,th,dh,h);}
    if(T.hi)for(const s of[-1,1]){for(const q of[-1,1]){bar(T,ax,d+q*(w/2+.17)-.17,d+q*(w/2+.17)+.17,c+s*th/2,.24,0,dh,T.carve);const[X,Z]=at(ax,d+q*(w/2+.5),c+s*(th/2+.1));cyl(T.g,.1,.1,dh,T.carve,X,dh/2,Z,'y',8);}up(bar(T,ax,d-w/2-.75,d+w/2+.75,c+s*(th/2+.06),.3,dh,dh+.62,T.carve));}}
   if(T.hi)bar(T,ax,d-w/2,d+w/2,c,th+.5,-F,.05,m);}
  seg(p,a1);}
 // roof of stone in the shape of a pointed arch, with a row of small spikes on the ridge
 const ARCH=[[-.5,0],[-.5,.14],[-.44,.42],[-.3,.74],[-.12,.95],[0,1]],arch=[...ARCH,...ARCH.slice(0,-1).reverse().map(q=>[-q[0],q[1]])];
 function vault(T,ax,a0,a1,c,w,y,h,m=T.old,spikes=true){const R=a=>arch.map(([u,v])=>ax==='x'?[a,y+v*h,c+u*w]:[c+u*w,y+v*h,a]);const N=Math.max(1,Math.ceil((a1-a0)/2.4));up(loft(T.g,Array.from({length:N+1},(_,i)=>R(a0+(a1-a0)*i/N)),m));solid(T,ax,a0,a1,c,w*.8,y,y+h*.7);
  if(T.hi){for(const s of[-1,1])up(bar(T,ax,a0,a1,c+s*w*.5,.16,y,y+.24,T.carve));if(spikes){const n=Math.round((a1-a0)/.7);for(let i=0;i<n;i++){const[X,Z]=at(ax,a0+(a1-a0)*(i+.5)/n,c);up(cyl(T.g,.13,.02,.55,T.carve,X,y+h+.2,Z,'y',4));}}}}
 // the carved gable over a doorway; it faces along ax. tri = the straight gables of Preah Vihear with their curled ends
 function gable(T,ax,a,c,w,y,h,tri){const O=tri?[[-.5,0],[-.5,.1],[0,1],[.5,.1],[.5,0]]:[[-.5,0],[-.5,.1],[-.41,.36],[-.27,.64],[-.12,.86],[0,1],[.12,.86],[.27,.64],[.41,.36],[.5,.1],[.5,0]];
  const slab=(k,d,m,dy=0)=>up(loft(T.g,[-d,d].map(t=>O.map(([u,v])=>ax==='z'?[c+u*w*k,y+dy+v*h*k,a+t]:[a+t,y+dy+v*h*k,c+u*w*k])),m));
  slab(1,.3,T.st);solid(T,ax==='z'?'x':'z',c-w*.3,c+w*.3,a,.6,y,y+h*.6);if(T.lo)return;slab(.8,.37,T.carve,h*.05);slab(.5,.44,T.carve,h*.07);
  for(const s of[-1,1])for(const[t,H]of[[.1,1.25],[.6,1.1],[1.1,.85]]){const u=c+s*(w*.5+Math.sin(t)*H*.42),v=y+.1+Math.cos(t)*H*.42,M=ax==='z'?cyl(T.g,.24,.05,H,T.carve,u,v,a,'y',5):cyl(T.g,.24,.05,H,T.carve,a,v,u,'y',5);up(M);if(ax==='z')M.rotation.z=-s*t;else M.rotation.x=s*t;}
  const n=Math.round(w/.55);for(let i=1;i<n;i++){const u=i/n-.5,e=O.findIndex(q=>q[0]>=u),A=O[e-1],B=O[e],v=A[1]+(B[1]-A[1])*(u-A[0])/(B[0]-A[0]),[X,Z]=ax==='z'?[c+u*w,a]:[a,c+u*w];up(cyl(T.g,.15,.02,.5,T.carve,X,y+v*h+.18,Z,'y',4));}}
 function pillar(T,x,z,w,h,y=0){box(T.g,w,h+F,w,T.st,x,(h-F)/2,z);T.sol.push([x,z,w/2,w/2,0,-F,h,T.no]);if(T.lo)return;box(T.g,w+.24,.35,w+.24,T.carve,x,.17,z);box(T.g,w+.12,.25,w+.12,T.carve,x,.47,z);box(T.g,w+.14,.22,w+.14,T.carve,x,h-.42,z);box(T.g,w+.3,.31,w+.3,T.carve,x,h-.155,z);}
 // two pillars, a beam and a gable in front of a doorway; s = side it looks to
 function front(T,ax,a,c,half,h,gh,tri,w=half*2+1.5){for(const s of[-1,1])pillar(T,...at(ax,a,c+s*half),.55,h);const o=ax==='x'?'z':'x';up(bar(T,o,c-half-.5,c+half+.5,a,.75,h,h+.55,T.carve));solid(T,o,c-half-.5,c+half+.5,a,.75,h,h+.55);gable(T,ax,a,c,w,h+.5,gh,tri);}
 // a hall along ax with doorways in both ends (and in the long sides)
 function hall(T,ax,a0,a1,c,w,h,o={}){const e=ax==='x'?'z':'x',th=o.th||.7;for(const s of[-1,1])wall(T,ax,a0,a1,c+s*w/2,th,h,{win:o.win,doors:(o.side||[]).map(q=>[q,1.6,2.4]),ruin:o.ruin});
  [a0,a1].forEach((a,i)=>{const k=o.ends===undefined?3:o.ends;if(k>=0)wall(T,e,c-w/2,c+w/2,a,th,h,{doors:k>>i&1?[[c,o.dw||1.7,2.5]]:[],ruin:o.ruin&&o.ruin*.6});if(o.gable)gable(T,ax,a,c,w+1.3,h,o.gable,o.tri);});
  if(ax==='x')pave(T,a0,c-w/2,a1,c+w/2,T.old,.09);else pave(T,c-w/2,a0,c+w/2,a1,T.old,.09);
  if(o.roof)vault(T,ax,a0-.2,a1+.2,c,w+th+.5,h,o.roof);}
 // the gateway of a temple, a cross of passages: middle, wings to both sides, porches to the front and back
 function gopura(T,o){const{x=0,z=0,c=3.2,wl=6,wd=2.2,pl=3.5,pw=1.9,h=4.4,hw=3.6,roof=1,dw=2,ends=true,tri=false,gh=2.6,win=2.4,ruin=0}=o,th=.8;pave(T,x-c-wl,z-Math.min(wd,c),x+c+wl,z+Math.min(wd,c),T.old,.11);pave(T,x-Math.min(pw+.6,c),z-c-pl-.6,x+Math.min(pw+.6,c),z+c+pl+.6,T.old,.13);
  for(const s of[-1,1]){wall(T,'x',x-c,x+c,z+s*c,th,h,{doors:[[x,dw,2.8]]});wall(T,'z',z-c,z+c,x+s*c,th,h,{doors:[[z,1.7,2.5]]});gable(T,'z',z+s*(c-.1),x,2*c+1.4,h,gh*1.25,tri);
   if(wl){for(const q of[-1,1])wall(T,'x',s>0?x+c:x-c-wl,s>0?x+c+wl:x-c,z+q*wd,.7,hw,{win,ruin});wall(T,'z',z-wd,z+wd,x+s*(c+wl),.7,hw,{doors:ends?[[z,1.6,2.4]]:[]});gable(T,'x',x+s*(c+wl),z,2*wd+1.3,hw,gh*.85,tri);
    if(roof)vault(T,'x',s>0?x+c:x-c-wl-.2,s>0?x+c+wl+.2:x-c,z,2*wd+1.2,hw,1.8);}
   if(pl){for(const q of[-1,1])wall(T,'z',s>0?z+c:z-c-pl+.6,s>0?z+c+pl-.6:z-c,x+q*pw,.6,hw,{win:pl>3?win:0,ruin});front(T,'z',z+s*(c+pl),x,pw,hw-.3,gh,tri);if(roof)vault(T,'z',s>0?z+c:z-c-pl,s>0?z+c+pl:z-c,x,2*pw+1.1,hw+.1,1.8);}}
  if(roof)vault(T,'z',z-c,z+c,x,2*c+1.2,h,2.7);}
 // a tower: a cella with stepped corners, tiers that get smaller, a lotus bud on top. doors: sides with a blind doorway (+z, -z, +x, -x)
 function tower(T,x,z,w,hb,ht,o={}){const n=o.n||5,N=o.tiers===undefined?n:o.tiers,L=T.lo,plan=(k,y0,y1,m)=>{const W=w*k,H=y1-y0,y=(y0+y1)/2;box(T.g,W,H,W*.56,m,x,y,z);box(T.g,W*.56,H,W,m,x,y,z);box(T.g,W*.8,H,W*.8,m,x,y,z);if(!L)box(T.g,W*.91,H,W*.69,m,x,y,z),box(T.g,W*.69,H,W*.91,m,x,y,z);};
  if(L){plan(1.12,-F,1,T.st);plan(1,1,hb,T.st);}else{plan(1.24,-F,.4,T.st);plan(1.17,.4,.75,T.carve);plan(1.1,.75,1.05,T.st);plan(1.04,1.05,1.3,T.carve);plan(.97,1.3,hb-1,T.st);plan(1.03,hb-1,hb-.7,T.carve);plan(1.09,hb-.7,hb-.35,T.st);plan(1.16,hb-.35,hb,T.carve);}
  T.sol.push([x,z,w/2,w*.42,0,-F,hb,T.no],[x,z,w*.42,w/2,0,-F,hb,T.no]);
  const K=i=>.97*(1-Math.pow((i+.35)/n,2)*.74),S=Array.from({length:n},(_,i)=>1-.11*i),sum=S.reduce((a,b)=>a+b,0);let y=hb;
  for(let i=0;i<N;i++){const t=ht*.84*S[i]/sum,k=K(i);if(L)plan(k,y,y+t,T.st);else{plan(k*.93,y,y+t*.7,T.st);plan(k*.97,y+t*.7,y+t*.86,T.carve);plan(k,y+t*.86,y+t,T.st);
    const a=w*k*.5;for(const[u,v]of[[0,1],[.33,.93],[-.33,.93],[.55,.8],[-.55,.8]])for(let q=0;q<4;q++){const c=[1,0,-1,0][q],s=[0,1,0,-1][q],X=(u*c+v*s)*a,Z=(-u*s+v*c)*a,big=u===0;const M=cyl(T.g,(big?.95:.56)*Math.sqrt(k)*w/10,.05,t*(big?1.12:.92),T.carve,x+X*.95,y+t*(big?.52:.44),z+Z*.95,'y',4);M.rotation.y=Math.PI/4;}}
   T.sol.push([x,z,w*k*.42,w*k*.42,0,y,y+t,T.no]);y+=t;}
  if(N===n){const r=w*K(n-1)*.36,q=ht*.16;if(L)cyl(T.g,r,.05,q,T.st,x,y+q/2,z,'y',6);else{cyl(T.g,r*1.12,r*1.2,q*.16,T.carve,x,y+q*.08,z,'y',16);cyl(T.g,r*.85,r*1.05,q*.2,T.st,x,y+q*.26,z,'y',16);cyl(T.g,r*1.05,r*.6,q*.26,T.carve,x,y+q*.49,z,'y',16);cyl(T.g,r*.6,.06,q*.42,T.carve,x,y+q*.8,z,'y',12);}}
  else heap(T,x,z,w*K(N)*.4,1.5,9,y,false);
  for(const[X,Z]of o.doors||[]){const ax=X?'x':'z',s=X+Z,c=X?z:x,a=(X?x:z)+s*w*.5,dw=w*.2,dh=Math.min(3.2,hb*.52),e=ax==='x'?'z':'x';for(const q of[-1,1])bar(T,e,c+q*(dw+.5)-.45,c+q*(dw+.5)+.45,a+s*.35,1.3,-F,dh+.3,T.st);bar(T,e,c-dw,c+dw,a+s*.02,.3,-F,dh,L?T.st:T.dark);if(!L)for(const q of[-.5,.5])bar(T,e,c+q*dw-dw*.4,c+q*dw+dw*.4,a+s*.14,.2,.1,dh-.15,T.carve);bar(T,e,c-dw-1.1,c+dw+1.1,a+s*.35,1.5,dh+.3,dh+1,T.carve);gable(T,ax,a+s*.6,c,dw*2+2.6,dh+1,hb*.42,o.tri);gable(T,ax,a-s*.1,c,dw*2+3.4,dh+1.7,hb*.5,o.tri);solid(T,e,c-dw-.95,c+dw+.95,a+s*.35,1.3,-F,dh+1);}}
 // blocks that fell down
 function heap(T,x,z,r,h,n,y=0,stop=true){if(T.lo)n=Math.min(n,7);for(let i=0;i<n;i++){const a=ran(i,x,z)*6.283,d=Math.sqrt(ran(i,z,7))*r,k=T.lo?1.7:1,q=box(T.g,(.7+ran(i,1)*1)*k,(.45+ran(i,2)*.45)*k,(.6+ran(i,3)*.6)*k,T.loose(i),x+Math.sin(a)*d,y+Math.max(.1,h*(1-d/r)*(.45+.55*ran(i,4))),z+Math.cos(a)*d);q.rotation.set((ran(i,5)-.5)*.8,ran(i,6)*6,(ran(i,8)-.5)*.8);}
  if(stop){if(h>1.6){const c=cyl(T.g,r*.9,r*.2,h*.7,T.old,x,h*.35-.1,z,'y',7);c.rotation.y=.4;}T.sol.push([x,z,r*.6,r*.6,0,-F,h*.75,T.no]);}}
 // naga balustrade: the body of the serpent on small blocks, its raised hood at one end or both (ends: 1 = at a0, 2 = at a1)
 function naga(T,ax,a0,a1,c,ends=3){bar(T,ax,a0,a1,c,.5,.42,.86,T.carve);solid(T,ax,a0,a1,c,.5,-F,.86);if(T.hi){const n=Math.max(2,Math.round((a1-a0)/2));for(let i=0;i<=n;i++){const a=a0+.35+(a1-a0-.7)*i/n;bar(T,ax,a-.3,a+.3,c,.42,-1,.42,T.st);}}else bar(T,ax,a0,a1,c,.3,-1,.42,T.st);
  const H=[[-.42,0],[-.62,.5],[-.74,1.05],[-.52,1.5],[-.2,1.75],[0,1.85],[.2,1.75],[.52,1.5],[.74,1.05],[.62,.5],[.42,0]];for(const[a,s,b]of[[a0,-1,1],[a1,1,2]]){if(!(ends&b))continue;const R=(t,k,m)=>loft(T.g,[-t,t].map(d=>H.map(([u,v])=>{const w=a+s*(.25+v*.16)+d;return ax==='x'?[w,.1+v*k,c+u*k]:[c+u*k,.1+v*k,w];})),m);R(.17,1,T.st);if(T.hi){R(.24,.78,T.carve);for(let i=-2;i<=2;i++){const[X,Z]=at(ax,a+s*.6,c+i*.24);cyl(T.g,.13,.05,.4,T.carve,X,1.72-Math.abs(i)*.16,Z,'y',6);}}T.sol.push(ax==='x'?[a+s*.3,c,.35,.6,0,-F,1.7,T.no]:[c,a+s*.3,.6,.35,0,-F,1.7,T.no]);}}
 const pave=(T,x0,z0,x1,z1,m=T.old,y=.05)=>{T.floor.push([(x0+x1)/2,(z0+z1)/2,(x1-x0)/2,(z1-z0)/2,T.no]);box0(T.g,x1-x0,F,z1-z0,m,(x0+x1)/2,y-F/2,(z0+z1)/2);};
 return{begin,use,end,wall,vault,gable,pillar,front,hall,gopura,tower,heap,naga,pave,bar,solid,ran,up};
})(box);

// ---------------- Preah Vihear ----------------
// The sanctuary at the cliff: galleries around a court, the hall still stands, the tower behind it fell down long ago
DETAIL.temple.pv_main=(t,lo)=>{const T=TMP.begin(lo,'grey'),{wall,gable,hall,gopura,tower,heap,pave,vault}=TMP;
 pave(T,-14.4,-19,14.4,18);
 for(const s of[-1,1]){wall(T,'z',-21,17.5,s*17.7,.8,3.2);wall(T,'z',-19,17.5,s*14.5,.7,3.2,{win:2.8,doors:[[-6,1.8,2.5],[9,1.8,2.5]]});vault(T,'z',-22.4,17.7,s*16.1,4.6,3.2,2.1);gable(T,'z',17.6,s*16.1,4.9,3.2,2.6,true);wall(T,'x',s>0?14.5:-17.7,s>0?17.7:-14.5,17.5,.7,3.2,{doors:[[s*16.1,1.6,2.4]]});gable(T,'z',-22.3,s*16.1,4.9,3.2,2.6,true);}
 wall(T,'x',-17.7,17.7,-21.8,.8,3.2);wall(T,'x',-14.5,14.5,-19,.7,3.2,{win:3,doors:[[0,1.8,2.5]]});vault(T,'x',-14,14,-20.4,4.4,3.2,2.1);
 gopura(T,{z:21,c:2.9,wl:9,wd:1.9,pl:3,pw:1.7,h:4.2,hw:3.4,roof:0,tri:true,ends:true});
 // hall
 hall(T,'z',1.5,11,0,8,4,{win:2.6,side:[6.2],roof:3.1,gable:3.6,tri:true,dw:2});TMP.front(T,'z',14,0,1.9,3.4,2.8,true);for(const s of[-1,1]){wall(T,'z',11,13.5,s*2,.6,3.5);TMP.front(T,'x',s*6.4,6.2,1.4,3,2.2,true);}vault(T,'z',11,13.9,0,5,3.5,1.9);
 // what is left of the tower
 tower(T,0,-6.5,8.4,4.4,14,{tiers:0,n:5,tri:true,doors:[[1,0],[-1,0],[0,-1]]});heap(T,3.6,-13,3.4,2.4,lo?7:46);heap(T,-5.5,-12.4,3,1.9,lo?6:34);heap(T,8.6,-4,2.4,1.5,lo?5:22);if(!lo)heap(T,0,-6.5,3.4,3,34,4.2,false);
 return TMP.end(T);};
// Gateway II, a hall of pillars behind it and two libraries
DETAIL.temple.pv_g2=(t,lo)=>{const T=TMP.begin(lo,'grey'),{hall,gopura,pillar,heap,wall,bar,solid,pave}=TMP;
 pave(T,-4,-19,4,8);gopura(T,{z:13,c:3,wl:9,wd:2,pl:3.4,pw:1.8,h:4.6,hw:3.7,roof:0,tri:true,gh:3});
 for(const s of[-1,1]){for(let i=0;i<8;i++){const z=-17+i*3;if(s>0&&(i===2||i===3)){if(!lo)heap(T,s*4.6,z,1.1,.7,7,0,false);continue;}pillar(T,s*4.4,z,.55,3.1);if(i<7&&!(s>0&&i>0&&i<4)){TMP.up(bar(T,'z',z-.3,z+3.3,s*4.4,.6,3.1,3.65,T.st));solid(T,'z',z-.3,z+3.3,s*4.4,.6,3.1,3.65);}}
  wall(T,'z',-19,7,s*7,.7,2.8,{win:3.2,doors:[[-6,2,2.4]],ruin:.35});hall(T,'z',-11,-2,s*14.5,5,3.4,{ends:2,gable:3,tri:true,roof:s<0?2.2:0,ruin:s<0?0:.3});}
 heap(T,14,-7,2.2,1.4,lo?5:24);return TMP.end(T);};
// Gateway III, the largest, with a palace of two halls on each side
DETAIL.temple.pv_g3=(t,lo)=>{const T=TMP.begin(lo,'grey'),{hall,gopura,heap,wall,gable}=TMP;
 TMP.pave(T,-3,-18,3,18);gopura(T,{z:3,c:4.2,wl:10,wd:2.7,pl:5.2,pw:2.3,h:5.4,hw:4.2,roof:0,tri:true,gh:3.6,dw:2.3});
 for(const s of[-1,1]){hall(T,'z',-15,12,s*29,6,3.8,{win:2.8,side:[-1.5],gable:3.3,tri:true,ruin:s<0?.18:0});const a=s>0?8:-25.6;hall(T,'x',a,a+17.6,-14,5.4,3.6,{win:2.8,side:[a+8.8],gable:3,tri:true,ruin:s>0?.22:0});TMP.front(T,'z',14.6,s*29,1.9,3.2,2.6,true);
  wall(T,'x',s>0?14.4:-26,s>0?26:-14.4,9,.7,2.4,{ruin:.5});}
 heap(T,18.5,-4,2.6,1.6,lo?6:26);heap(T,-20,1,2,1.2,lo?4:16);return TMP.end(T);};
// Gateway IV, known for its carved gable
DETAIL.temple.pv_g4=(t,lo)=>{const T=TMP.begin(lo,'grey');TMP.pave(T,-2.4,-13,2.4,13);TMP.gopura(T,{c:3.7,wl:5.4,wd:2.3,pl:5.4,pw:2.1,h:5,hw:3.9,roof:0,tri:true,gh:3.4,dw:2.2,ruin:.25});
 TMP.heap(T,8,-6.5,2,1.3,lo?5:20);TMP.heap(T,-7.4,7,1.7,1.1,lo?4:15);return TMP.end(T);};
// Gateway V: an open cross of pillars, on the banknotes of Cambodia
DETAIL.temple.pv_g5=(t,lo)=>{const T=TMP.begin(lo,'grey'),{pillar,bar,solid,gable,heap}=TMP,h=3.7;TMP.pave(T,-8.6,-3.4,8.6,3.4);TMP.pave(T,-3.4,-8.6,3.4,8.6);
 const beam=(ax,a,b,c)=>{TMP.up(bar(T,ax,a,b,c,.62,h,h+.6,T.st));solid(T,ax,a,b,c,.62,h,h+.6);};
 for(const s of[-1,1])for(const q of[-1,1]){for(const a of[2.6,5.1,7.7]){if(!(s>0&&q<0&&a===5.1))pillar(T,s*2.6,q*a,.6,h);if(a>3&&!(s<0&&q>0&&a===7.7))pillar(T,q*a,s*2.6,.6,h);}
  if(!(s>0&&q<0))beam('z',q>0?2.3:-8,q>0?8:-2.3,s*2.6);if(!(s<0&&q>0))beam('x',q>0?2.3:-8,q>0?8:-2.3,s*2.6);}
 for(const s of[-1,1]){beam('x',-2.9,2.9,s*7.7);gable(T,'z',s*7.7,0,7.4,h+.55,3.7,true);if(s<0){beam('z',-2.9,2.9,s*7.7);gable(T,'x',s*7.7,0,7,h+.55,3.4,true);}beam('x',-2.6,2.6,s*2.6);}
 gable(T,'z',2.6,0,6.6,h+.55,4.4,true);heap(T,8.6,3.4,1.8,1.1,lo?4:18);heap(T,3.6,-6,1.3,.7,lo?3:9);return TMP.end(T);};

// ---------------- Ta Muen Thom ----------------
DETAIL.temple.tm_main=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),{wall,hall,gopura,tower,heap,front,gable,vault}=TMP;
 TMP.pave(A,-16,-14,16,-3,A.old);TMP.pave(A,-3.4,-3,3.4,15.4,A.old);TMP.pave(A,-18,-1.6,18,1.6,A.old,.07);
 // enclosure of laterite, partly roofed
 gopura(T,{z:18.5,c:3.1,wl:7.5,wd:2.1,pl:3.2,pw:1.9,h:4.5,hw:3.6,roof:0,gh:2.8,dw:2.1});gopura(A,{z:-17.5,c:2.4,wl:3.2,wd:1.8,pl:1.8,pw:1.6,h:3.8,hw:3.1,roof:1,gh:2.1,dw:1.8});
 for(const s of[-1,1]){hall(A,'x',s>0?10.6:-21,s>0?21:-10.6,18.5,3.4,3,{win:2.8,ends:-1,ruin:s>0?.3:0,roof:s>0?0:1.7});hall(A,'x',s>0?5.6:-21,s>0?21:-5.6,-17.5,3.2,2.9,{ends:-1,ruin:s<0?.4:0,roof:s<0?0:1.6});
  wall(A,'z',-19.1,20.2,s*21.1,.9,3,{doors:[[0,2.2,2.5]],ruin:.22});wall(A,'z',-15.8,16.7,s*18,.7,3,{win:3,doors:[[0,2.2,2.5]],ruin:s>0?.45:.15});gable(T,'x',s*21.1,0,3.8,3,2,false);
  // side towers and the two halls in front of them
  tower(A,s*12,-9.5,5.6,4.3,7.4,{n:4,tiers:s>0?2:3,doors:[[0,1],[-s,0]]});hall(A,'z',4,14,s*12.6,4.6,3,{ends:1,win:3,ruin:s>0?.35:.1});}
 // the main tower with its hall
 tower(T,0,-6,7.6,5.6,11.5,{n:5,tiers:4,doors:[[1,0],[-1,0],[0,-1]]});hall(T,'z',-2,8,0,5.6,3.9,{win:2.4,side:[4.6],roof:2.6,gable:3});front(T,'z',10.6,0,1.7,3.2,2.4,false);
 heap(T,6.2,-12,2,1.2,lo?5:22);heap(A,-6.6,10.5,1.5,.9,lo?4:12);return TMP.end(T);};

// ---------------- Phanom Rung ----------------
DETAIL.temple.pr_main=(t,lo)=>{const T=TMP.begin(lo,'pink'),A=TMP.use(T,'late'),{wall,hall,gopura,tower,heap,front,gable,vault}=TMP;
 TMP.pave(A,-10.5,-19.5,10.5,3,A.old);TMP.pave(A,-3,3,3,38,A.old);TMP.pave(A,-29.5,-2.4,29.5,2.4,A.old,.07);TMP.pave(A,-2.4,-39,2.4,-19.5,A.old);
 // gallery with a gateway on every side and pavilions in the corners
 gopura(T,{z:42,c:3.7,wl:8,wd:2.3,pl:4.2,pw:2,h:4.8,hw:3.7,gh:2.9,dw:2.2});gopura(T,{z:-42,c:3.2,wl:6,wd:2.1,pl:3,pw:1.8,h:4.4,hw:3.5,gh:2.5});
 for(const s of[-1,1]){const B=s>0?T:A;hall(T,'x',s>0?11.7:-29.2,s>0?29.2:-11.7,42,3.6,3.1,{win:2.6,ends:-1,roof:1.8});hall(A,'x',s>0?9.2:-29.2,s>0?29.2:-9.2,-42,3.4,3,{win:3,ends:-1,roof:s<0?1.8:0,ruin:s>0?.3:0});
  for(const q of[-1,1]){hall(A,'z',q>0?4.6:-39.6,q>0?39.6:-4.6,s*31.5,3.4,3,{win:3,side:[q*22],ends:-1,roof:s*q>0?1.8:0,ruin:s*q>0?0:.25});
   hall(T,'x',s*31.5-2.6,s*31.5+2.6,q*42,5.2,3.5,{ends:0,roof:2.4,gable:2.6});}
  // gateways to the north and south, turned by a quarter
  hall(T,'z',-4.6,4.6,s*31.5,5,4,{win:2.6,side:[0],roof:2.4,gable:2.7,ends:3});front(T,'x',s*36.4,0,1.8,3.2,2.3,false);front(T,'x',s*27,0,1.8,3.2,2.3,false);for(const q of[-1,1])for(const u of[28.1,35.1])wall(T,'z',q*1.8-.3,q*1.8+.3,s*u,2,3.2,{});
  // libraries
  hall(A,'z',22,32,s*15.5,5.4,3.3,{ends:s>0?1:2,roof:s>0?2.2:0,ruin:s>0?0:.3,gable:s>0?2.6:0});}
 // the main tower, 27 m, porches on three sides, the hall towards the front
 tower(T,0,-8,10,7.2,19.8,{doors:[]});for(const[X,Z]of[[1,0],[-1,0],[0,-1]]){const ax=X?'x':'z',s=X+Z,c=X?-8:0,a=X?0:-8,p=a+s*4.4,q=a+s*8.2;for(const k of[-1,1])wall(T,ax,Math.min(p,q),Math.max(p,q),c+k*2.2,.8,3.9,{win:3});front(T,ax,a+s*9.6,c,2.1,3.5,2.6,false);vault(T,ax,Math.min(p,a+s*9.4),Math.max(p,a+s*9.4),c,5.4,3.9,2.1);gable(T,ax,a+s*7.6,c,6,4.4,3.4,false);gable(T,ax,a+s*5.4,c,6.6,5.4,3.9,false);}
 hall(T,'z',-3.4,1.4,0,5.2,4.4,{ends:0,side:[-.6],roof:2.7});hall(T,'z',1.4,12.4,0,8.4,4.6,{win:2.6,side:[7],roof:3.2,gable:3.8,ends:2,dw:2});front(T,'z',16,0,2,3.7,2.8,false);for(const s of[-1,1]){wall(T,'z',12.4,15.4,s*2.1,.7,3.8,{});front(T,'x',s*6.9,7,1.6,3.3,2.4,false);}vault(T,'z',12.4,15.9,0,5.2,3.9,2.1);gable(T,'z',12.6,0,7,5,3.6,false);
 // Prang Noi, never finished; the feet of two brick towers
 hall(T,'z',-24,-15,-15,8.4,5.4,{th:1.5,ends:2});gable(T,'z',-14.6,-15,6,3.6,2.8,false);for(const z of[-21,-12]){hall(A,'z',z-2.4,z+2.4,16,4.8,1.6,{th:1,ends:2,ruin:.3});}
 heap(T,-6,-27,2,1.1,lo?5:18);heap(A,20,-27,1.8,1,lo?4:14);return TMP.end(T);};
// crossing terrace with five-headed serpents, 8 m wide and 20 m long
DETAIL.temple.naga=(t,lo)=>{const T=TMP.begin(lo,'pink'),{naga}=TMP;TMP.pave(T,-4.2,-10,4.2,10);TMP.pave(T,-7,-4,7,4);
 for(const s of[-1,1]){naga(T,'z',4.2,10,s*4,2);naga(T,'z',-10,-4.2,s*4,1);naga(T,'z',-2.6,2.6,s*6.8,0);for(const q of[-1,1])naga(T,'x',s>0?4.2:-6.8,s>0?6.8:-4.2,q*3.9,s>0?2:1);}
 return TMP.end(T);};
// boundary post with a lotus bud, 1.6 m
DETAIL.temple.post=(t,lo)=>{const T=TMP.begin(lo,'pink'),g=T.g;box(g,.34,2.2,.34,T.carve,0,.1,0);if(!lo){box(g,.46,.16,.46,T.carve,0,.1,0);box(g,.44,.12,.44,T.carve,0,1.18,0);}cyl(g,.15,.26,.16,T.carve,0,1.3,0,'y',lo?4:8);cyl(g,.26,.02,.42,T.carve,0,1.58,0,'y',lo?4:8);T.sol.push([0,0,.17,.17,0,-1,1.5,T.no]);return TMP.end(T);};
