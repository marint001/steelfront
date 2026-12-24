'use strict';
// ================= particles =================
class PSys{
 constructor(n,add){this.n=n;this.pos=new Float32Array(n*3);this.col=new Float32Array(n*3);this.alpha=new Float32Array(n);this.size=new Float32Array(n);
  this.vel=new Float32Array(n*3);this.life=new Float32Array(n);this.max=new Float32Array(n);this.s0=new Float32Array(n);this.s1=new Float32Array(n);this.a0=new Float32Array(n);this.drag=new Float32Array(n);this.grav=new Float32Array(n);this.c=0;
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(this.pos,3));g.setAttribute('pcol',new THREE.BufferAttribute(this.col,3));g.setAttribute('alpha',new THREE.BufferAttribute(this.alpha,1));g.setAttribute('size',new THREE.BufferAttribute(this.size,1));
  this.g=g;this.mat=new THREE.ShaderMaterial({uniforms:{sc:{value:600}},transparent:true,depthWrite:false,blending:add?THREE.AdditiveBlending:THREE.NormalBlending,
   vertexShader:'#include <common>\n#include <logdepthbuf_pars_vertex>\nattribute vec3 pcol;attribute float alpha;attribute float size;uniform float sc;varying vec3 vC;varying float vA;void main(){vC=pcol;vA=alpha;vec4 mv=modelViewMatrix*vec4(position,1.);gl_PointSize=clamp(size*sc/-mv.z,0.,256.);gl_Position=projectionMatrix*mv;\n#include <logdepthbuf_vertex>\n}',
   fragmentShader:'#include <logdepthbuf_pars_fragment>\nvarying vec3 vC;varying float vA;void main(){\n#include <logdepthbuf_fragment>\nvec2 c=gl_PointCoord-.5;float d=length(c);if(d>.5)discard;gl_FragColor=vec4(vC,vA*(1.-d*2.)*(1.-d*1.2));}'});
  this.pts=new THREE.Points(g,this.mat);this.pts.frustumCulled=false;scene.add(this.pts);}
 emit(x,y,z,vx,vy,vz,life,s0,s1,r,g,b,a,drag,grav){const i=this.c;this.c=(this.c+1)%this.n;const j=i*3;
  this.pos[j]=x;this.pos[j+1]=y;this.pos[j+2]=z;this.vel[j]=vx;this.vel[j+1]=vy;this.vel[j+2]=vz;this.col[j]=r;this.col[j+1]=g;this.col[j+2]=b;
  this.life[i]=life;this.max[i]=life;this.s0[i]=s0;this.s1[i]=s1;this.a0[i]=a;this.drag[i]=drag||0;this.grav[i]=grav||0;this.size[i]=s0;this.alpha[i]=a;}
 update(dt){for(let i=0;i<this.n;i++){if(this.life[i]<=0)continue;this.life[i]-=dt;const j=i*3;
  if(this.life[i]<=0){this.alpha[i]=0;continue;}
  const t=1-this.life[i]/this.max[i],dr=Math.max(0,1-this.drag[i]*dt);
  this.vel[j]*=dr;this.vel[j+1]=this.vel[j+1]*dr+this.grav[i]*dt;this.vel[j+2]*=dr;
  this.pos[j]+=this.vel[j]*dt;this.pos[j+1]+=this.vel[j+1]*dt;this.pos[j+2]+=this.vel[j+2]*dt;
  this.size[i]=this.s0[i]+(this.s1[i]-this.s0[i])*t;this.alpha[i]=this.a0[i]*(1-t);}
  const a=this.g.attributes;a.position.needsUpdate=a.alpha.needsUpdate=a.size.needsUpdate=a.pcol.needsUpdate=true;}
 clear(){this.life.fill(0);this.alpha.fill(0);}
}
const SMOKE=new PSys(6000,false),FIRE=new PSys(3500,true);
function boomFx(p,size,water){
 const cd=camera.position.distanceTo(p);if(cd>9000){sfx(size>14?'big':'boom',p,Math.min(1.6,.4+size/14));return;}
 const n=Math.min(40,8+size*1.6|0);
 for(let i=0;i<n;i++){const s=size*1.3;FIRE.emit(p.x,p.y+.5,p.z,rand(-s,s),rand(0,s*1.3),rand(-s,s),rand(.25,.7),size*.5,size*1.6,1,rand(.45,.75),.2,.9,3,0);}
 for(let i=0;i<n*.7;i++){const s=size*.6;
  if(water)SMOKE.emit(p.x,p.y,p.z,rand(-s,s),rand(size,size*3),rand(-s,s),rand(1,2),size*.6,size*1.6,.9,.95,1,.8,1,-18);
  else SMOKE.emit(p.x,p.y+1,p.z,rand(-s,s),rand(.5,s),rand(-s,s),rand(2,4.5),size*.7,size*2.8,.28,.27,.25,.55,1.2,1.5);}
 const f=flashes[flashIdx++%flashes.length];f.l.position.set(p.x,p.y+3,p.z);f.i0=Math.min(8,size*.6);f.l.intensity=f.i0;f.t=.25;f.l.distance=60+size*8;
 const d=camera.position.distanceTo(p);shake=Math.min(1.5,shake+size*14/(d+30));
 sfx(size>14?'big':'boom',p,Math.min(1.6,.4+size/14));
}
function muzzleFx(p,s){if(camera.position.distanceToSquared(p)>4e6)return;FIRE.emit(p.x,p.y,p.z,0,0,0,.06,s,s*1.6,1,.8,.4,1,0,0);}
function dustFx(p){if(camera.position.distanceToSquared(p)>4e6)return;for(let i=0;i<3;i++)SMOKE.emit(p.x,p.y+.3,p.z,rand(-1,1),rand(1,3),rand(-1,1),.8,.6,2,.55,.5,.4,.5,2,0);}

// ================= audio =================
let AC=null,noiseBuf=null,master=null,muted=false,sndCount=0;
function initAudio(){if(AC)return;try{AC=new(window.AudioContext||window.webkitAudioContext)();const n=AC.sampleRate*2;noiseBuf=AC.createBuffer(1,n,AC.sampleRate);const d=noiseBuf.getChannelData(0);for(let i=0;i<n;i++)d[i]=Math.random()*2-1;master=AC.createGain();master.gain.value=.5;master.connect(AC.destination);}catch(e){AC=null;}}
const SND={rifle:[3200,.07,.18,'lowpass'],mg:[2500,.07,.2,'lowpass'],c30:[1500,.12,.3,'lowpass'],cannon:[700,.5,.7,'lowpass'],arty:[500,.8,.8,'lowpass'],rocket:[1800,.35,.25,'bandpass'],launch:[1300,.9,.35,'bandpass'],drop:[900,.3,.12,'bandpass'],boom:[320,1.3,.9,'lowpass'],big:[180,2.4,1.3,'lowpass'],flare:[2400,.3,.12,'highpass']};
function sfx(type,pos,vm){if(!AC||muted||sndCount>8)return;const P=SND[type];if(!P)return;
 const d=pos?camera.position.distanceTo(pos):0;let v=P[2]*(vm||1)/(1+d/90);if(v<.015)return;sndCount++;
 try{const t=AC.currentTime,src=AC.createBufferSource();src.buffer=noiseBuf;const f=AC.createBiquadFilter();f.type=P[3];f.frequency.value=P[0]*(type==='big'||type==='boom'?1/(1+d/600):1);
 const g=AC.createGain();g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0005,t+P[1]);src.connect(f);f.connect(g);g.connect(master);src.start(t,Math.random()*1.2);src.stop(t+P[1]+.05);}catch(e){}}
