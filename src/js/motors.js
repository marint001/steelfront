'use strict';
// ================= how missiles, bombs and planes really fly (Godot version only) =================
// Merged into the weapon and unit tables by tools/export_godot.mjs, used by _fly_missile, _guide_bomb and fly in godot/scripts/game.gd. Rounded from public figures.
// weapon: [G, burn, options]
//   G     most it can pull at full speed. Degrees per second = G x 562 / speed in m/s, so 30 G at 1,200 m/s is 14 a second. Slower missiles pull less (speed squared)
//   burn  seconds the motor runs. After that it coasts, slows down and leaves no smoke. 0 = an engine that runs all the way (cruise missiles)
//   t     thrust vectoring: turns hard while the motor burns, also when still slow. Everything launched straight up does that for the first moments
//   g     glides, no motor
//   j15   weaves with up to 15 G on its way down when an interceptor comes close (DF-15 and Iskander; ATACMS flies straight on)
//   gr    needs the radar of its battery until it hits: without it the target is lost (godot/scripts/emcon.gd)
//   act   the same, but its own radar takes over for the last 9 km
//   ir    finds heat: flares work well, jammers do not. Other missiles against aircraft use radar: chaff works less often, jammers can break their lock
const MOTORS={
 // against aircraft
 stinger:[20,3,'ir'],fn16:[20,3,'ir'],atas:[20,3,'ir'],ty90:[25,3,'ir'],iglav:[20,3,'ir'],aim9:[50,5,'ir t'],pl10:[50,5,'ir t'],r74:[45,5,'ir t'],aim9e:[16,2.5,'ir'],pl5:[18,2.5,'ir'],r13:[15,2.5,'ir'],r60:[30,3,'ir'],
 aim120:[35,8],aim120x:[35,8],aim120r:[35,8],pl15:[35,10],pl15x:[35,10],r77:[35,7],r77x:[35,7],aim7:[22,5],
 sm2:[30,9],sm6:[32,12],hhq9:[30,10],redut:[40,8,'t'],essm:[45,6,'t'],hhq10:[25,3,'ir'],kinzhal_n:[30,4,'t'],sm1:[25,8],hhq7:[25,3],volna:[12,6],
 pac3:[45,9,'t act'],hq9:[30,10,'gr'],s400m:[28,11,'gr'],amraam:[35,8,'act'],hq16:[28,8,'gr'],tor:[30,4,'t gr'],p57:[26,2.4],hawk:[18,6,'gr'],hq2:[10,22,'gr'],s75:[10,22,'gr'],icpt:[40,6,'t'],
 // against the ground and ships
 jav:[10,5,'t'],hj12:[10,5,'t'],kornet:[7,4],jav_v:[10,5,'t'],hj73:[6,2],korn_v:[7,4],refl:[9,5],hellfire:[13,2.8],akd10:[13,2.8],vikhr:[14,4],tow:[6,1.6],tow2p:[6,1.6],hj8:[6,1.8],hj8p:[6,2],kornp:[7,4],tow_a:[6,1.6],tow2_a:[6,1.6],hj73_a:[5,8],mal_a:[5,8],hj8_a:[6,2],kor_a:[7,4],shturm:[9,3],
 agm65:[14,4],agm65d:[14,4],kh29:[12,4],kh38:[14,5],harm:[20,8],ld10:[20,8],kh58:[16,10],shrike:[12,3],sdb2:[6,0,'g'],tl20:[6,0,'g'],ls250:[5,0,'g'],gbu62:[5,0,'g'],ls6w:[5,0,'g'],umpk:[4,0,'g'],
 harp:[8,0],hy2:[5,0],p15:[5,0],lrasm:[8,0],yj83:[8,0],mst:[8,0],yj18:[8,0],k54:[8,0],yj12:[13,0],kh32:[13,0],toma:[9,0],cj10:[9,0],kalibr:[9,0],toma_t:[9,0],toma_s:[9,0],cj10_t:[9,0],cj10_s:[9,0],kal_t:[9,0],kal_s:[9,0],jassm:[8,0],kd20:[8,0],kh101:[8,0],
 // rocket artillery flies a real arc
 grad:[0,2],gradp:[0,2],r122c:[0,2],r122p:[0,2],m26:[0,3],m26p:[0,3],gmlrs:[12,4],tornado:[12,5],phl:[12,5],atacms:[20,12],fd480:[20,12,'j10'],isk:[25,14,'j15'],
 dti302:[12,6],acc160:[10,3],extra306:[12,6],phl300:[8,5],rm122:[0,2],
 // guided bombs
 jdam:[5,0],gbu32:[5,0],ls6:[5,0],kab500:[5,0],ls500:[4,0],kab1500:[4,0],gbu57:[3,0],fab3000:[3,0],moab:[3,0],foab:[3,0],nbomb:[3,0]};
// planes: G at and above corner speed (about 70% of cruise); slower planes pull less
const PLANE_G={us:{jet:9,jet_old:7.3,bomber:2.2,bomber_old:2,cas:7.3,cas_old:6,lfgt:9,hfgt:9,sbomb:2.5,awacs:2,aew:2.5,cargo:2.4,cargo_old:2.6,f22:9,f18:7.5,sr71:3,mc130:2.6},
 cn:{jet:9,jet_old:7,bomber:2.2,bomber_old:2.2,cas:7,cas_old:7,lfgt:9,hfgt:8.5,sbomb:6.5,awacs:2,aew:2.5,cargo:2.4,cargo_old:2.4},
 ru:{jet:9,jet_old:7.5,bomber:2.5,bomber_old:2.2,cas:6.5,cas_old:7,lfgt:9,hfgt:9,sbomb:2.2,awacs:2,aew:2.5,cargo:2.4,cargo_old:2.4}};

// turns a second around the long axis, clockwise seen from behind. The real ones spin 5 to 35 times a second; faster than about 6 looks like standing still or turning backwards on a screen
// Unguided rockets spin to fly straight, small rolling-airframe missiles steer with one pair of fins while they roll. Everything not listed flies steady (GMLRS, ATACMS and all large missiles)
const SPIN={grad:5,gradp:5,r122c:5,r122p:5,rm122:5,phl300:2,m26:4,m26p:4,tornado:2,phl:1.5,hydra:6,s8:6,s5:6,r57:6,r90:6,stinger:4,fn16:4,atas:4,ty90:4,iglav:4,kor_a:3,hj8_a:3,hj73_a:5,mal_a:5,hhq10:4,kornet:3,kornp:3,korn_v:3,refl:3,vikhr:3,hj8:3,hj8p:3};
// Guns of planes hit tanks from above, where the armour is thin: damage to armour is multiplied by this. The GAU-8 fires armour-piercing rounds anyway (`dt` "at").
const STRAFE={m61a:2,m3x4:2,g23l:2,g23x2:2,gau22:2,g301:2,nr30:2,gsh30:2,gsh302:2};
