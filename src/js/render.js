'use strict';
// ================= renderer & scene =================
// Logarithmic depth: the view reaches 90 km from a jet, the near plane stays at 0.5 m for infantry.
const renderer=new THREE.WebGLRenderer({antialias:true,powerPreference:'high-performance',logarithmicDepthBuffer:true});
renderer.setPixelRatio(Math.min(devicePixelRatio,1.5));
renderer.setSize(innerWidth,innerHeight);
renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;
$('app').appendChild(renderer.domElement);
const scene=new THREE.Scene();
const SKYCOL=0xa9c7dc;
scene.background=new THREE.Color(SKYCOL);
scene.fog=new THREE.Fog(SKYCOL,3000,14000);
const camera=new THREE.PerspectiveCamera(65,innerWidth/innerHeight,.5,16000);
let sky,fogFar=14000;
{const g=new THREE.SphereGeometry(1,32,16),cols=[],p=g.attributes.position,top=new THREE.Color(0x3f78b5),hor=new THREE.Color(SKYCOL);
 for(let i=0;i<p.count;i++){const c=hor.clone().lerp(top,clamp(p.getY(i)*2.2,0,1));cols.push(c.r,c.g,c.b);}
 g.setAttribute('color',new THREE.Float32BufferAttribute(cols,3));
 sky=new THREE.Mesh(g,new THREE.MeshBasicMaterial({vertexColors:true,side:THREE.BackSide,fog:false,depthWrite:false}));sky.renderOrder=-10;sky.frustumCulled=false;scene.add(sky);}
scene.add(new THREE.HemisphereLight(0xe4f0ff,0x56603f,.8));
const sun=new THREE.DirectionalLight(0xfff0d8,.95);
sun.castShadow=true;sun.shadow.mapSize.set(2048,2048);
{const c=sun.shadow.camera;c.left=-170;c.right=170;c.top=170;c.bottom=-170;c.near=10;c.far=1500;}
sun.shadow.bias=-.0006;scene.add(sun);scene.add(sun.target);
const SUNOFF=new V3(330,520,190);
const flashes=[];for(let i=0;i<4;i++){const l=new THREE.PointLight(0xffa040,0,160,2);scene.add(l);flashes.push({l,t:0,i0:0});}
let flashIdx=0;
// view distance grows with altitude
function updView(camY,groundY){const alt=Math.max(0,camY-Math.max(0,groundY));
 const f=clamp(14000+alt*20,14000,90000);fogFar+=(f-fogFar)*.08;
 scene.fog.far=fogFar;scene.fog.near=Math.min(3500+alt*4,fogFar*.35);
 const want=fogFar*1.04+500;if(Math.abs(camera.far-want)>want*.03){camera.far=want;camera.updateProjectionMatrix();}
 sky.scale.setScalar(fogFar*.98);}
