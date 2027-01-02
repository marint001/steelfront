'use strict';
// ================= how every plane flies (Godot version only) =================
// Unused by the Electron game. Merged into the unit tables by tools/export_godot.mjs as `fly`; the rules are `thrust`, `turn_rate` and `fly` in godot/scripts/game.gd.
// Published figures for a clean plane with half its fuel, rounded; for Chinese and new Russian planes they are estimates. G limits are in motors.js, speeds in the unit tables.
// tw = thrust / weight with everything the engine gives, dry = share of it without afterburner (1 = has none), sus = G it can hold in a turn without losing speed,
// cor = corner speed in m/s (slowest speed at which it reaches its G limit), ceil = ceiling (m), pro / con = what it does better and worse than others.
const FLY_K=['tw','dry','sus','cor','ceil','pro','con'];
const FLY={
 us:{
  jet:[1.05,.63,5.5,190,15200,'hard to see, strong engine, sees far','loses speed in long turns, not the fastest'],
  lfgt:[1.1,.6,7.3,168,15200,'holds 9 G turns longest, climbs and speeds up fast','small radar, few missiles'],
  hfgt:[1.17,.6,6.9,182,18000,'fastest fighter, many missiles, far radar, jams missiles that fly at friendly planes within 15 km','big and easy to see'],
  cas:[.55,1,3.3,112,13600,'turns tightly at low speed, very tough','very slow, weak engines, no afterburner'],
  bomber:[.24,1,1.9,145,15200,'very hard to see, big load','slow to turn, climb and speed up'],
  sbomb:[.38,.55,2.1,190,15000,'fast at low height, big load','turns widely'],
  awacs:[.27,1,1.7,133,10600,'sees very far','cannot fight or turn away'],
  aew:[.36,1,2.1,92,10600,'sees far, starts from carriers','propellers: slow, cannot fight'],
  cargo:[.37,1,2,137,13700,'carries most','slow, easy target'],
  jet_old:[.88,.66,5.6,205,17000,'strong engines, climbs well, keeps its speed','heavy, needs high speed to turn'],
  bomber_old:[.25,1,1.7,145,14500,'very big load','easy to see, turns very widely'],
  cas_old:[.36,1,2.9,82,8700,'turns inside every jet, takes off quickly','propeller: slowest plane of all'],
  cargo_old:[.3,1,2,98,10000,'lands anywhere','slow, easy target'],
  f22:[1.3,.74,7.6,150,19800,'hardest to see, faster than sound without afterburner, nozzles that swivel, climbs best','no large bombs'],
  f18:[.95,.64,5.9,148,15200,'turns sharply when slow, starts from carriers, carries every kind of weapon','slower than other fighters, loses speed above 300 m/s'],
  sr71:[.74,.72,3,175,25900,'three times as fast as sound, flies above most missiles, sees a wide strip of land','no weapons, turns extremely widely, needs a long way to get fast'],
  mc130:[.3,1,2,98,10000,'drops the largest bomb there is, jams missiles','very slow, one bomb for each flight, needs escorts']},
 cn:{
  jet:[1.05,.62,5.9,185,18000,'hard to see, fast, sees far','big, average in long turns'],
  lfgt:[1.08,.6,6.4,155,17000,'very sharp first turn (delta wing)','loses speed quickly while turning'],
  hfgt:[1.03,.6,6.2,180,17300,'many missiles, far radar, fast','heavy, 8.5 G only, easy to see'],
  cas:[.92,.74,4.3,160,15800,'fast for an attack plane','small load, wide turns'],
  bomber:[.34,1,1.8,140,13000,'strong new engines, cruise missiles','easy to see, turns widely'],
  sbomb:[.88,.6,4.3,200,15600,'turns harder than other bombers, fast','smaller load, slow to climb when full'],
  awacs:[.28,1,1.7,105,9000,'sees very far','propellers: slow'],
  aew:[.35,1,2.1,92,10400,'sees far, starts from carriers','propellers: slow, cannot fight'],
  cargo:[.35,1,2.05,130,13000,'carries a lot, climbs better than an Il-76','slow, easy target'],
  jet_old:[.88,.7,5.1,188,17500,'small, hard to see, sharp first turn','loses speed quickly, short radar, 7 G'],
  bomber_old:[.29,1,1.8,143,12800,'big load','easy to see, turns widely'],
  cas_old:[.8,.75,4,164,15800,'fast at low height','small load, wide turns'],
  cargo_old:[.28,1,2,98,10400,'lands anywhere','slow, easy target']},
 ru:{
  jet:[1.1,.61,6.5,160,20000,'nozzles that swivel: sharp turns even when slow, hard to see','seen earlier than an F-35'],
  lfgt:[1.08,.61,7,162,17500,'climbs best, turns very well when slow','short range radar for a modern fighter, few missiles'],
  hfgt:[1.13,.61,6.7,158,18000,'nozzles that swivel, sharp turns when slow, farthest radar','big and easy to see'],
  cas:[.62,1,3.7,140,10000,'faster than an A-10, tough','6.5 G, no afterburner, wide turns'],
  bomber:[.52,.58,2,165,13300,'very fast','turns widely, easy to see'],
  sbomb:[.5,.56,1.9,190,15000,'fastest bomber, biggest load','turns widest of the fast bombers'],
  awacs:[.27,1,1.7,126,12000,'sees very far','cannot fight or turn away'],
  aew:[.38,1,2.1,100,12500,'sees far, faster than an E-2','propfans: loud, cannot fight'],
  cargo:[.32,1,2,137,12000,'carries a lot','slow, easy target'],
  jet_old:[.92,.68,5.4,186,17800,'fast climb, small, sharp first turn','loses speed quickly, short radar'],
  bomber_old:[.29,1,1.8,147,12800,'big load, tail guns','easy to see, turns widely'],
  cas_old:[.8,.7,4,178,14200,'very fast near the ground','wide turns, slow to regain speed'],
  cargo_old:[.28,1,2,101,10200,'lands anywhere','slow, easy target']}};
// Cruising height in metres above the sea, for the way to the target when nobody fights (godot/scripts/airway.gd). Lower than in reality, where jets cruise at 9 to 13 km.
const CRUISE={jet:6500,lfgt:6000,hfgt:7000,cas:2500,bomber:7000,sbomb:5500,awacs:6500,aew:5500,cargo:5000,f22:9000,f18:6500,sr71:24000,mc130:5000,jet_old:5500,bomber_old:6500,cas_old:3000,cargo_old:4000};
const CRUISE_F={us:{cas_old:2000},cn:{cas:3000},ru:{}}; // the A-1 has a propeller
// Top speed high up (11 km and more), with afterburner, as a Mach number: published figures. Near the ground the speeds in the unit tables count, the air is three times as dense there.
const MACH={us:{f22:2.25,f18:1.6,sr71:3.2,jet:1.6,lfgt:2,hfgt:2.5,sbomb:1.25,jet_old:2.2},cn:{jet:2,lfgt:1.8,hfgt:2,cas:1.12,sbomb:1.6,jet_old:2,cas_old:1.12},ru:{jet:2,lfgt:2.25,hfgt:2.25,bomber:1.88,sbomb:2.05,jet_old:2.05,cas_old:1.7}};
// Height in metres at which a plane gets to that Mach number, for those that need thinner air than 11 km. It also cruises there, at full speed (`hi`).
const HIGH={us:{sr71:24000}};
// Slower planes: the Mach number they never pass, also high up, where thin air alone would let them get faster.
const LIMIT={cas:.8,bomber:.95,awacs:.84,aew:.62,cargo:.85,bomber_old:.88,cas_old:.65,cargo_old:.62,mc130:.62},LIMIT_F={us:{cas:.72},cn:{bomber:.87,awacs:.62},ru:{}};
// The engines get weaker with the height. `pull` is the height that goes into that rule (`pulls` in game.gd) in place of `ceil`: worked out here for every plane, so that at its real ceiling it still climbs CLIMB m/s
// (owner, 2026-12-30: all planes shall reach their real greatest height). The same formulas as `thrust`, `drag`, `free_top` and `never_over` in game.gd: change both. The test `flight` flies every plane up there.
const CLIMB=4;
function flyPull(F,d){const top=d.maxSpd*(F.dry>=1?1:1.15),G=9.8,snd=y=>Math.sqrt(401.87*(288.15-.0065*Math.min(11000,Math.max(0,y)))),thin=y=>Math.min(1.3,Math.max(.3,Math.exp((2000-y)/9000))),vs=Math.min(F.cor*1.15,top*.85),y=F.ceil,T=F.hi||11000,a=Math.min(1.1,thin(y));
 const pulls=(P,h)=>Math.max(.1,1-.9*(h/P)**2),free=P=>{if(!F.mach)return top;const v=F.mach*snd(T),b=thin(T),one=(vs/v/F.sus)**2/b;return top+(v*Math.sqrt(b/Math.max(.05,pulls(P,T)-one))-top)*Math.min(1,y/T);},most=F.mach?F.mach*1.05*snd(y):Math.min(top*1.3,F.lim*snd(y));
 for(let P=F.ceil;P<F.ceil*4;P+=100){const f=free(P);for(let v=d.minSpd*1.3;v<=most;v+=2){const one=(1-(vs/top)**2)*(vs/v/F.sus)**2/a;if(F.tw*(pulls(P,y)-(v/f)**2*a-Math.min(one,.4*F.dry))*v>=CLIMB)return P;}}
 throw new Error('flight.js: '+(d.n||'a plane')+' never gets to '+F.ceil+' m');}
// Helicopters: acc = how fast it speeds up and stops, turn = how fast it turns on the spot, climb = m/s, side = share of its speed sideways and backwards (1 = as fast as forwards).
const HELI_K=['acc','turn','climb','side','pro','con'];
const HELI={
 us:{heli:[1.15,1.1,14,.55,'nimble, climbs well','slower than Russian ones'],uh60:[1,1,11,.5,'fast transport','light armour'],ch47:[.85,.95,11,.6,'carries 33 soldiers, faster than other transport helicopters, two rotors','very big target'],heli_old:[1.1,1.1,9,.5,'small and nimble','thin armour, climbs slowly'],uh60_old:[.8,.9,9,.45,'simple, cheap','slow']},
 cn:{heli:[1.1,1.1,12,.55,'light and nimble','less armour than an Apache'],uh60:[1,1,11,.5,'fast transport','light armour'],heli_old:[1.05,1.1,8,.5,'light, quite fast','no armour, climbs slowly'],uh60_old:[.6,.75,6,.4,'carries 8 soldiers','piston engine: slowest of all']},
 ru:{heli:[1.1,1.45,16,.75,'two rotors, no tail rotor: turns and flies sideways best, climbs best','big target'],uh60:[.85,.85,10,.45,'strong hull','heavy and slow to stop'],heli_old:[.75,.7,12.5,.35,'fast, armoured, carries heavy rockets','turns and stops slowly'],uh60_old:[.6,.75,6,.4,'carries 8 soldiers','piston engine: slowest of all']}};
for(const f in FLY)for(const k in FLY[f])FLY[f][k]=Object.fromEntries(FLY_K.map((q,i)=>[q,FLY[f][k][i]]));
for(const f in HELI)for(const k in HELI[f])FLY[f][k]=Object.fromEntries(HELI_K.map((q,i)=>[q,HELI[f][k][i]]));
for(const f in MACH)for(const k in MACH[f])FLY[f][k].mach=MACH[f][k];
for(const f in FLY)for(const k in LIMIT)if(FLY[f][k]&&!FLY[f][k].mach)FLY[f][k].lim=LIMIT_F[f][k]||LIMIT[k];
for(const f in HIGH)for(const k in HIGH[f])FLY[f][k].hi=HIGH[f][k];
for(const f in FLY)for(const k in CRUISE)if(FLY[f][k])FLY[f][k].cru=(CRUISE_F[f][k]||CRUISE[k]);
