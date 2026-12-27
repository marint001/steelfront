'use strict';
// ================= Khmer temples along the border =================
// Used by the Godot version only: real landmarks, part of the scenery. Nobody owns them, their walls stop shells and vehicles
// and soldiers walk through the gateways. Models: detail_temples.js and detail_temples_b.js (front of every model at +z), placed by godot/scripts/temple.gd.
// Everything is in metres from the temple's origin (lat, lon), +x east, +z south like the map.
// parts: [model, x, z, yaw in degrees (0 = front to the south, 90 = east, 180 = north)]
// stone:  of the temple, 'grey' or 'pink' sandstone (serpents and posts are the same model in all of them)
// pads:  level ground [x, z, half width, half depth, soft edge, n, dy, 1]; it takes the height of the hill in its middle, or that of pad number n, plus dy; then 1 = the grass is not mown there. The models have foundations 3 m deep for the slopes
// ways:  [x0, z0, x1, z1, width, 'stair' | 'pave', distance between the boundary posts or 0, 'grey' | 'pink' | 'late' (laterite)], laid on the ground as it is
// keep:  no trees, houses or grass here [x, z, half width, half depth]
// The flag of a place stands beside its temple, never inside (FLAGS_DEF in map.js).
// water: basins [x0, z0, x1, z1, n, dy], their pads lie deeper and soldiers can wade through
// The sides of the moat around Banteay Chhmar with a gap for every causeway, and those of the pond around its Prasat Ta Prohm
const MOAT=[[-391,-353,-334,24],[-391,42,-334,456],[421,-353,479,24],[421,42,479,456],[-334,-353,11,-303],[29,-353,421,-303],[-334,393,11,456],[29,393,421,456]],
 RING=[[605,-38,627,59],[627,-38,711,-17],[627,37,711,59],[688,-17,711,3],[688,17,711,37]];
const TEMPLES=[
 // On the cliff of the Dangrek mountains, 800 m long from north to south: a long stair, then five gateways up the ridge to the sanctuary at the edge
 {n:'Prasat Preah Vihear',stone:'grey',lat:14.3915,lon:104.6802,
  parts:[['pv_main',-20,-28,180],['pv_g2',-20,-78,180],['pv_g3',-20,-142,180],['pv_g4',-20,-292,180],['pv_g5',-20,-588,180],['naga',-20,-616,180],['naga',-20,-180,180]],
  pads:[[-20,-28,23,29,16],[-20,-78,22,22,12],[-20,-142,36,24,14],[-20,-292,14,15,12],[-20,-588,11,11,10],[-20,-616,10,11,4],[-20,-180,10,11,4]],
  ways:[[-20,-191,-20,-277,8,'pave',5,'grey'],[-20,-307,-20,-576,8,'pave',5,'grey'],[-20,-628,-20,-704,8,'stair',0,'grey']],
  keep:[[-20,-90,42,96],[-20,-292,22,24],[-20,-440,9,140],[-20,-602,16,30],[-20,-666,9,42]]},
 // The biggest of the three temples at the Ta Muen pass; its front looks down to Cambodia
 {n:'Prasat Ta Muen Thom',stone:'pink',lat:14.3492,lon:103.2664,
  parts:[['tm_main',0,0,0]],pads:[[0,0,25,24,14]],
  ways:[[0,27,0,62,9,'stair',0,'late']],keep:[[0,0,30,30],[0,46,9,20]]},
 // On an extinct volcano, facing east: avenue, naga bridge, a stair of 52 m, terrace, then the tower inside its gallery
 {n:'Prasat Phanom Rung',stone:'pink',lat:14.5320,lon:102.9404,
  parts:[['pr_main',-10,0,90],['naga',56,0,90],['naga',131,0,90]],
  pads:[[-10,0,54,41,14],[56,0,13,10,8,0],[131,0,13,10,8]],
  ways:[[68,0,119,0,10,'stair',0,'late'],[143,0,303,0,7,'pave',4,'late']],
  keep:[[-10,0,54,42],[56,0,14,14],[94,0,28,10],[131,0,14,12],[223,0,82,8]]},
 // West of Ta Muen Thom, at the same pass: the chapel of a hospital and the rest house
 {n:'Prasat Ta Muen Tot',stone:'pink',lat:14.35407,lon:103.26154,
  parts:[['tt_main',0,2,94]],pads:[[4,-4,26,24,12]],ways:[[25,2,47,1,4,'pave',0,'late']],keep:[[3,-4,27,25],[36,2,12,5]]},
 {n:'Prasat Ta Muen',stone:'pink',lat:14.35585,lon:103.25863,
  parts:[['tr_main',0,0,104]],pads:[[0,0,12,8,10]],ways:[[10,2,24,5,4,'pave',0,'late']],keep:[[0,0,14,10],[18,4,9,5]]},
 // On the ridge between both countries, 12 km east of Ta Muen Thom
 {n:'Prasat Ta Krabey',stone:'pink',lat:14.35258,lon:103.37371,
  parts:[['tk_main',1,0,90]],pads:[[1,0,8,8,9]],ways:[[8,0,26,0,4,'stair',0,'late']],keep:[[1,0,12,11],[18,0,10,5]]},
 // At the foot of Phanom Rung, 11 degrees out of true east
 {n:'Prasat Muang Tam',stone:'pink',lat:14.4965,lon:102.9825,
  parts:[['mt_wall',-11.8,29.6,101.3],['mt_main',-11.8,29.6,101.3]],pads:[[-11.8,29.6,74,69,20]],
  ways:[[51,17.1,108,5.7,6,'pave',4,'late']],keep:[[-11.8,29.6,75,70],[80,11,32,12]]},
 // The inscription with the history of the Khmer kings was found here; the avenue leads to a reservoir
 {n:'Prasat Sdok Kok Thom',stone:'pink',lat:13.8437,lon:102.7375,
  parts:[['sk_wall',-18.5,17.5,90],['sk_main',-18.5,17.5,90]],pads:[[-18.5,17.5,72,62,22]],
  ways:[[53,17.5,205,17.5,8,'pave',5,'late']],keep:[[-18.5,17.5,73,63],[129,17.5,80,8]]},
 // The city of Jayavarman VII north of Thma Puok: 870 m of moat with four causeways, galleries of 245 x 187 m, towers with faces. Straightened by 2 degrees
 {n:'Banteay Chhmar',stone:'grey',lat:14.0712,lon:103.0997,
  parts:[['bc_core',8,33,90],['bc_hall',96,33,90],['bc_gate',142,33,90],['bc_gate',-102,33,270],['bc_gate',20,-60,180],['bc_gate',20,126,0],['bc_gal',-47,-60,180],['bc_gal',87,-60,180],['bc_gal',-47,126,0],['bc_gal',87,126,0],
   ['bc_gal2',142,-20,90],['bc_gal2',142,86,90],['bc_gal2',-102,-20,270],['bc_gal2',-102,86,270],['bc_corner',142,-60,90],['bc_corner',142,126,0],['bc_corner',-102,-60,180],['bc_corner',-102,126,270],
   ['bc_lib',112,4,270],['bc_lib',112,62,270],['bc_giants',450,33,90],['bc_giants',-362,33,270],['bc_giants',20,-328,180],['bc_giants',20,424,0],
   ['bc_sat',657,10,90],['bc_sat',-580,50,90],['bc_sat',0,-557,90],['bc_sat',33,771,90]],
  pads:[[44,51,438,408,70,undefined,-8.7,1],[657,10,56,51,20,undefined,0,1],[-580,50,15,15,14],[0,-557,15,15,14],[33,771,15,15,14],
   ...MOAT.map(([a,b,c,d])=>[(a+c)/2,(b+d)/2,(c-a)/2-3,(d-b)/2-3,6,0,-1.7,1]),...RING.map(([a,b,c,d])=>[(a+c)/2,(b+d)/2,(c-a)/2-3,(d-b)/2-3,6,1,-1.7,1])],
  water:[...MOAT.map(q=>[...q,0,-.8]),...RING.map(q=>[...q,1,-.8])],
  ways:[[151,33,421,33,8,'pave',0,'grey'],[-111,33,-333,33,8,'pave',0,'grey'],[20,135,20,395,8,'pave',0,'grey'],[20,-69,20,-299,8,'pave',0,'grey'],[480,33,596,33,8,'pave',5,'grey']],
  keep:[[20,-60,132,10],[20,126,132,10],[-102,33,10,100],[142,33,10,100],[8,33,60,24],[96,33,19,16],[112,33,9,40],[20,33,430,6],[20,33,6,425],[540,33,60,7],[657,10,54,49],[-580,50,14,14],[0,-557,14,14],[33,771,14,14],
   ...MOAT.map(([a,b,c,d])=>[(a+c)/2,(b+d)/2,(c-a)/2+3,(d-b)/2+3])]}];
