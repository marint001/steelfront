extends Node
# The "How to play" window: main menu, pause screen, Commander panel and F1 anywhere. The battle stands still while it is open.
# Each page is a list of lines; "# " begins a heading. {K} becomes the key the player chose, <Left click> a mouse button or a button on the screen.
# Every sentence describes what the game does: when a rule or a number changes, change it here too.
const PAGES := {
"First steps": [
"# What you do",
"You are Blue. Red is the computer. Choose in the main menu: <Fight as one unit> or <Command the army>.",
"Capture points: take flags and keep them. Each side starts with 2,000 tickets, or as many points as you choose in the menu. The side with fewer flags loses tickets all the time, and lost units cost tickets too. The side with no tickets left loses.",
"<Endless> in the main menu: no tickets and no time limit. The match goes on until one side has lost all its flags and bases. Then <Keep playing> goes on with the same match: the beaten side has its bases back after 10 minutes. The autosave stays, too. City defence has it as well.",
"Enemy level: <Recruit> and <Regular> have a smaller army, less supply and fewer cruise missiles. <Veteran> has more supply, researches, builds and attacks the way you did in your own saved games, and sends its units together. A Red Force that has lost nearly all its flags gathers its vehicles and comes to take them back.",
"Destroy infrastructure: destroy every building of all enemy bases. Missile hunt: find the hidden launchers before 3 of your cities fall.",
"City defence and Sandbox have their own page here.",
"# Take a flag",
"Stand inside the ring at the flag, 42 m around it (for a flag on an island you need a boat or an aircraft). Only soldiers and ground vehicles count, and the side with more of them wins.",
"One unit alone needs about 8 seconds for a grey flag and 17 seconds for a red one. Four or more units need about 2 and 4 seconds.",
"# Find your way",
"{M} opens the big map. <Left click> on it sets a marker, <Right click> removes it. {K} drives or flies there by itself. Press {W} {A} {S} or {D} to take over.",
"{I} changes how the autopilot drives: along the roads, or straight across country. In a plane: around the enemy air defence your side knows, or straight through.",
"# Good to know",
"{J} changes your unit. You can do it in the middle of a lost fight, it does not count as a death.",
"{T} follows your missile, bomb or shell with the camera. All that are in the air stand in a list on the left: press the number beside one to follow it, the same number again for the next of that kind, {0} for more. {[} and {]} zoom the small map below. {H} shows the keys of the unit you control. The page <All keys> has every one of them. {Esc} pauses, saves, shows the losses of both sides and opens the settings. There you can choose your own keys.",
"You see an enemy only while one of your own units sees it.",
"{F4} opens the event log: every missile with where it came from and what it was aimed at, what was destroyed on both sides, flags and research. Click an event to see it on the map. Where an unseen launcher stands is not in it, only where the missile was first seen."],
"All keys": [],
"City defence, Sandbox": [
"# City defence",
"You hold every city of your own country and Red comes for them. You win when the time is up, and you lose when no city is left. You can take lost cities back.",
"Nobody of yours goes into the enemy country: ground units stop at the border, aircraft must turn back 5 km behind it. Shells and missiles may cross it.",
"{L} opens the defences window. Build at your bases and up to 1.2 km from your cities. There is no limit, only the price.",
"# Mines and factories",
"They cost supply and then earn it for the rest of the match. A mine has paid for itself after 15 minutes, a factory after 13.",
"Up to 3 mines and 1 factory stand at a base, 2 mines and 1 factory at a city. Red bombs them, so put guns and missiles beside them. A damaged one earns nothing until it is repaired.",
"Red becomes stronger until 60% of the time has passed. Your own limit grows with it, but it shrinks with every city you lose.",
"# Sandbox",
"Nobody wins and everything is free. Choose a side, a country and a unit in the window at the upper right, then <Left click> the ground or the map. {I} opens and closes the window.",
"Red units stay where you put them until you press <Red attacks>. <Remove> takes single units and defences away, <Clear Blue> and <Clear Red> all units of a side.",
"<Connect>, <Delete> and <Rounder> correct the roads. Click where a new road starts, where it bends, and the road it should join. A river gets a bridge. <Take back> undoes the last change. The roads stay like that in every mode.",
"Stop the battle with {Space}, build up both sides, then let it run. A sandbox can be saved like any other match.",
"# Two players",
"<Two players> in the main menu: two commanders against each other, each on a PC of the same home network. One hosts, best the faster PC, and the settings of its menu count. The other one joins. Both need the same version of the game.",
"Both of you can stop the battle and let it go on, and it also waits while one of you has the menu open. Only the host changes the speed. Capture points only for now, without saving, and nobody steers a unit himself. When one of you leaves, the host plays on against the computer."],
"Soldier, vehicles": [
"# Move and shoot",
"{W} {A} {S} {D} move, the mouse aims. A soldier runs with {Shift} and jumps with {Space}.",
"<Left click>, <Right click> and {E} each fire one weapon. The list at the lower right shows which weapon is on which button.",
"# Hit a tank or a helicopter with a missile",
"Put the crosshair on the enemy and press {Ctrl}: it gets a red box and stays your target, also when you look away. Fire when the box says it is locked. {Ctrl} on another enemy changes the target, {Ctrl} on nothing lets it go.",
"Without {Ctrl}, keep the crosshair on the enemy until the square around it turns red. You can also click a red mark on the big map ({M}).",
"A red triangle and fast beeps mean: a missile is coming at you. Drive behind a hill or a building. Triangles are always missiles, squares are units: blue ones yours, red ones the enemy's.",
"# Sniper and scout",
"Hold <Right click> to look through the scope or the binoculars. The wheel changes the magnification. A scout who sees the target makes your artillery shoot much straighter.",
"# An anti-tank missile for trucks and carriers",
"Trucks and carriers without one can get an anti-tank missile for 2 supply: choose it on the deploy page, or select them in the units window ({O}) and press <Anti-tank missile>. With research on it comes with the missile post. It fires one missile, then loads for 20 to 24 seconds, and reaches 3 to 4.5 km.",
"# Ride and carry",
"{G} gets you into a transport or out of it. As the driver, {G} lets your soldiers out. With an empty vehicle it loads soldiers near you and calls those within 250 m: wait until they are in. How many soldiers are in a truck, APC or helicopter you take is up to you: choose it below the units when you deploy.",
"Flying a transport helicopter or transport plane, {G} in the air drops everybody by parachute, one after the other. Press {G} again to stop. A helicopter must be higher than 25 m, a plane higher than 120 m, and both below 3000 m and over land. Below 9 m the soldiers simply get out of a helicopter. If you ride along, {G} makes you jump.",
"When a guided missile comes at a truck or carrier, its soldiers jump out 7 seconds before it hits. When nothing more comes they get in again, and without a vehicle they walk on. From a helicopter that has no flares left they jump with parachutes, if it is higher than 25 m and over land.",
"{Q} sends your allies to the place under your crosshair.",
"# Roads, rivers and temples",
"Vehicles drive a quarter faster on roads, that is the second speed in the units table. A river without a bridge can be crossed, but only very slowly.",
"Nine old Khmer temples stand where they are in reality, from Preah Vihear to Banteay Chhmar. Golden dots with a small tower show them on every map: <Left click> one and press {K} to go there. Nobody owns them. Their walls stop shells, and soldiers can walk in through the doorways. In the settings, page Screen, you choose whether the temples can be damaged."],
"Aircraft": [
"# Planes",
"The plane flies where you look and rolls into the turn by itself. {A} and {D} roll it. {W} and {S} change the engine power, {Shift} is the afterburner. Attack planes and most bombers have none.",
"A hard turn costs speed, and a slow plane turns badly. Ease off or use the afterburner to get speed back. The top speed needs thin air and time: fly above 9 km with the afterburner for two to three minutes. An F-16 then reaches Mach 2, near the ground only about Mach 1.3. The line below your health shows how many G you pull.",
"Flaps come out when you are slow, the landing gear for takeoff and landing, and the air brake when you hold {S}. You press nothing for them. On the ground {S} is the wheel brake.",
"Every plane is different: the deploy page says what each one is good and bad at.",
"{K} on the ground: the plane rolls to the runway and takes off by itself. {K} in the air: the autopilot keeps the course and height you have now, or climbs to cruising height (2 to 7 km, it depends on the plane) and flies to your marker on the map, 1.5 km outside the reach of enemy missiles you know of. When the marker is more than about 60 km away, a plane that is faster than sound climbs 3.5 km higher and uses the afterburner, and slows down and comes down again before it gets there. {I} changes to the straight way. {K} again or {W} {A} {S} {D}: you fly on from there.",
"{Shift} and {K} together: fly home and land.",
"Marks on the screen and on the map also show what your other units see, up to 40 km away, aircraft up to 80 km. On the ground it is 25 and 60 km.",
"# Special aircraft of the US",
"F-22 Raptor: the fighter that is hardest to see, faster than sound without the afterburner. SR-71 Blackbird: a spy plane without weapons. It flies at Mach 3 and 24 km height over the place you send it to, again and again, and shows what stands there. It turns extremely widely. CH-47 Chinook: 33 soldiers in one helicopter. All three have to be researched, and only the US has them. So is the F/A-18E Super Hornet: it costs less than an F-35, carries bombs, missiles against radars and ships, and starts from airbases and carriers.",
"# Helicopters",
"{Space} climbs, {C} goes down, {W} {A} {S} {D} fly in that direction.",
"Most attack helicopters carry missiles against aircraft. Lock an aircraft and <Right click> fires them. With a ground target locked, <Right click> fires the anti-tank missile as always.",
"# Rockets of helicopters and planes",
"{5} opens the rocket sight. The rockets land at the cross, also while you fly sideways or dive, and inside the ring they spread. Without the sight they also carry the movement of your aircraft and miss the crosshair.",
"Near an enemy a diamond shows where to aim, ahead of one that drives. Put the cross on it and fire when it turns green. A red cross means too far, rockets reach about 4 km. The <Wheel> zooms.",
"# Bombs and missiles",
"The line and the circle on the ground show where a bomb would land now. {4} opens the bomb sight: you look down through it, the wheel zooms.",
"Lock a target with {Ctrl} and hold the button of the bomb: it drops by itself at the right moment.",
"Guided bombs (JDAM and others): you fly the plane yourself, as one unit or with {Enter} as commander. Choose bombs as weapons when you deploy, lock the target with {Ctrl}, fly towards it and hold the button. The bomb steers to the target, also when it moves.",
"As commander you do not need to fly: select planes and <Right click> the target, they drop their bombs by themselves.",
"Glide bombs (<Glide bombs> on the deploy page) open their wings after the drop and reach much further, the higher and faster you fly.",
"The largest bombs: the US researches the MC-130H (page Air), which drops the MOAB out of its ramp. China and Russia research their bomb on the page Strikes and choose <Largest bomb> for the H-6K or the Tu-160M. One bomb for each flight. The blast reaches 170 to 210 m. After it comes a shock wave out to 440 to 560 m: it hurts soldiers, trucks, aircraft and defences, tanks and large buildings hardly at all, and hills hold most of it back. They explode above the ground, so a runway stays open. Guns and missiles can shoot the bomb down and the plane is slow: destroy the air defence first.",
"AI pilots with guided bombs climb to about 38,000 feet and drop at Mach .95 to 1.5, faster where air defence covers the target. Bombers and attack planes with weak engines fly as high as they can. Bombs without guidance are still dropped low. Planes that you send to a place or on patrol look for targets there by themselves: vehicles, ships, defences and, last, buildings, 6 km around the place or the patrol.",
"Guided weapons: lock the target with {Ctrl}, or keep the crosshair on it until the square is red, then fire.",
"# When a missile comes",
"{F} drops flares and chaff. Turn hard at the same time. Transport helicopters and transport planes drop them by themselves.",
"The F-15EX also jams radar missiles that fly at friendly planes within 15 km: four in ten, on top of what the attacked plane can do itself. Keep one near your bombers. It does nothing against heat seekers.",
"With AIM-120, PL-15 or R-77 on board you can shoot at the missile itself: turn towards it, press {Ctrl} with the crosshair near its triangle and fire. That works about three times in ten, so use flares as well.",
"# Shooting down cruise missiles",
"The same three missiles stop cruise missiles, anti-ship missiles and glide bombs, eight times in ten. {Ctrl} on the red triangle locks it, then fire when the text under it says so. Your radar finds a cruise missile in front of you 20 km away, a stealthy one at 9 to 12 km.",
"AI fighters do this by themselves. Those without an order fly towards cruise missiles your side sees, and they keep two missiles for aircraft.",
"# Out of weapons",
"Guns load again by themselves. Missiles and bombs do not: press {Shift} and {K} to land at an airbase or a carrier. After 45 seconds you are repaired and full again, {K} takes off."],
"Ships": [
"# Sail and shoot",
"{W} and {S} change the speed, {A} and {D} turn. <Left click>, <Right click> and {E} fire. Weapons load again by themselves, without a limit.",
"{B} opens the artillery sight: the gun aims at your marker on the map, or at a spotted enemy under the crosshair.",
"# Protection",
"{Q} calls the two nearest free destroyers. They stay beside you and shoot at what attacks you.",
"As commander, select a carrier or landing craft and press <Escort>. Or select destroyers or river boats and <Right click> the ship they should protect.",
"They form a ring around that ship by themselves and keep it while it sails and turns. When one is lost the others close the gap. A carrier slows down until they have caught up.",
"A ship defends itself, you press nothing. Every gun and missile launcher picks its own target, the one that arrives first: missiles, bombs, drones, planes and boats. The line above your weapons shows how many seconds of fire the close-in guns have left.",
"A close-in gun fires 20 to 35 seconds in all, in short bursts, then it loads for a minute. That is when a ship is weak: many drones or missiles at the same time still get through. Cold War ships stop only one or two.",
"SM-2 and SM-6 also hit ships up to 28 km away, with half the damage. SM-6 reaches planes further out and stops some ballistic missiles.",
"Carriers have their own guns and missiles against aircraft and missiles, but destroyers reach further.",
"# Boats",
"Landing craft: {G} at your port or a beach loads units that stand near. {K} sails to your marker. {G} at a beach puts everybody ashore. Tanks can only reach an island this way.",
"River boats sail on the sea and on rivers, also under bridges.",
"Sea drone: steer it into a ship, or <Left click> to set it off. Ships shoot at it, so send several.",
"# Repair",
"A damaged ship is repaired within 4.5 km of your own port."],
"Drones, jammers": [
"# Kamikaze drones (drone truck)",
"Choose the target before you fire. The first one of these counts: the enemy you locked with {Ctrl} or with a click on the big map, then your marker on the map, then the place under your crosshair. The line above your weapons names it.",
"<Left click> sends a drone there. It has no radar or camera: it flies to that place and nothing changes it on the way. <Right click> sends it to the nearest enemy base.",
"They are made for bases and buildings: open the big map with {M}, zoom in on an enemy base and click the building. A red box marks it, then <Left click> fires.",
"Against a moving enemy the drone is sent to where it will be if it keeps its speed and direction, a yellow cross on the map. If it turns or stops, the drone misses, so fire from close by.",
"The yellow circle on the map shows how far your drones reach: 150 km.",
"Raid: {F3} opens a list of targets. Every target gets one drone in turn, again and again until you stop it. The trucks load by themselves. As commander you can also <Right click> an enemy or a building.",
"# Small drones (soldiers, drone team)",
"The recon quadcopter shows enemies. An FPV drone flies where you look, or by itself to the enemy you locked with {Ctrl}. {T} goes back to your unit.",
"# Light spy drone (drone team, launch post)",
"It looks after itself. Research it, then every drone team launches one, and you can build a launch post at each base, flag and bridge ({L}). It flies to enemies and to what your artillery shoots at, circles there, comes home before its 20 minutes are over and starts again. The next one takes over in time.",
"It sees vehicles 4 km away and helps your artillery to hit. It keeps away from jammers and guns you know of. Guns shoot at it within 3.5 km, and a missile battery fires at it when nothing else is in the air, so it lives only a minute or so near one. When one is lost, the next one starts after 2 minutes.",
"You never have to, but you can give it a place: {Shift} + {P} sends one to your marker or to the crosshair, as commander press Spy drone and click. The same place again: it chooses for itself.",
"# Jammer",
"It is always on, you press nothing. FPV drones, hunters, quadcopters and light spy drones lose their radio within 2 km and fall after some seconds, sooner when they are close.",
"Big spy drones are flown by satellite: they do not fall. Within 4 km of a jammer they see nothing. Shoot them down with air defence or fighters.",
"Fiber drones and kamikaze drones cannot be jammed: use guns, hunter drones and missiles.",
"# Who sees what",
"Spy drones see vehicles 4 km (light), 8 km (medium) or 15 km (large) away, scouts 7 km. A watchtower sees 20 km and is not counted as a unit, so build those first.",
"The radar aircraft sees aircraft and ships, never what is on the ground: the large one from an airbase aircraft at 180 to 200 km and ships at 150 to 160 km, the small one, also from a carrier, 125 to 130 and 105 to 110 km. Stealth planes only much closer.",
"Every map shows its reach as a blue circle. Select it and move the mouse over a map: the circle shows what it would see from there. Keep it far behind the front, 80 km is enough: it still sees more than 100 km into the enemy's land. On the ground its radar is off."],
"Artillery, strikes": [
"# You are the gun (howitzer, rocket launcher, tank, ship)",
"1. Press {M} and <Left click> the target on the map. This sets a marker.   2. Press {M} again to close the map.   3. Press {B} and fire.",
"The game aims for you. It shows the distance, the flight time and whether the target is in range. You can also aim at a spotted enemy.",
"# Fire correction",
"Howitzers, mortars, tanks over hills and unguided rockets miss much less when one of your units watches the target. Rocket launchers and howitzers choose only targets by themselves that your side has found or sees; an order always counts. A scout, a spy drone or a quadcopter leaves half of the miss at the first salvo, a third at the second and a quarter from the third on. A watchtower leaves 60, 45 and 35%, other ground units and helicopters 75, 60 and 50%.",
"The best observer counts, and he must really see it. When the target drives away or nobody sees it, the correction starts again. The artillery sight shows who corrects.",
"# Shells that land together",
"A modern howitzer fires up to four shells on different arcs, the first one highest, and all of them hit at the same moment. The first hit comes later than usual, but nobody is warned. It works on targets that stand still, with fewer shells near the longest range.",
"In the artillery sight press the trigger once and stand still, the gun fires them all. {Z} turns it off and on. Under orders, and by themselves, guns begin with such a volley, Red's too.",
"# Guided shells",
"Modern howitzers can carry four guided shells for 3 supply ({O}, <Guided shells>). They hit within 5 m and follow a target that drives, but only an enemy your side sees. {E} fires one at the enemy you locked with {Ctrl}. With research on they are a project of their own.",
"# You are the commander",
"<Artillery>: press the button, then <Left click> an enemy or a place, on the ground or on the map. All free guns in range fire a salvo.",
"To use only some of them, select them first. Tanks fire only when they are selected.",
"<Air strike>: press the button, then <Left click> the target. The two nearest free aircraft fly there. Or select aircraft first, then those go.",
"<Right click> or {Esc} cancels a strike that you have not placed yet.",
"# Plan a missile attack",
"{F2} opens the plan. Click enemies, buildings, bridges or places on the map, and choose with - and + how many missiles each one gets. Then press <Launch>: the missiles start one after the other and arrive together.",
"Ships, trucks and silos with cruise missiles, rocket launchers with guided rockets and soldiers with guided missiles take part: the units you selected, or all of them. It also works when you control one ship or one launcher.",
"# Flight plan: helicopters take one flag after the other",
"{F5} opens it. Click the flags on the map in the order they should be taken. The list shows all your free transport helicopters, with the place, the distance and the minutes to the first flag. Click the ones that should fly, in the list or on the map, or select them before you open the window. If you choose nobody, the one that arrives first goes, and a second one if it is close by. <Take the nearest> goes back to that. Your own bases and flags can be stops too. At a base they load new soldiers. At a flag of yours the button in the list says what they do: <Pick up> soldiers, or <Leave guards>.",
"They fly with the soldiers who are on board, and one is enough for a flag nobody defends. Only empty helicopters fetch soldiers first, at a base or at a flag of yours, whatever is closer. At a flag the soldiers who stand there get in, except the guards. If there are too few or none, new ones appear there and cost supply. <Fly with the soldiers who are on board> changes to filling every seat first. They fly together, land beside the flag and wait on the ground until the soldiers have taken it. Some soldiers stay as guards, the others get in again and fly on. If too few are left, the helicopters fetch new ones first.",
"Red circles show enemy air defence you know about. A flight that goes in there will lose helicopters: destroy the battery first. Any other order takes a helicopter out of its flight.",
"# Strike plan: a whole attack from the air",
"{F6} opens it, as commander. Press <Select an area> and draw a box on the map (or draw it with the right mouse button): every building, defence, vehicle and ship your side knows of in it becomes a target, and every bridge the enemy uses. You can also click single targets, any bridge too, or an enemy base for everything there. Then press <Start the strike>.",
"The game counts for you: it picks the planes and how many it takes, and shares out all their bombs and missiles among the targets. It knows how many hits each target needs and how many the defences there may shoot down. What nobody has found yet cannot be counted, so send a spy drone first.",
"You can change all of it: other planes, another loadout, more or fewer planes, more or fewer bombs for one target. The rest is shared out again. <As many planes as possible> takes up to eight of each kind: eight B-1B with <Land attack> bring 128 cruise missiles. <Let the game choose> goes back to what the game picked. Cruise missiles hit only what stands still, not vehicles and ships.",
"Planes that stand ready at a base with that loadout are used first, the nearest to the target, the others are built. The page <Planes at your bases> shows them by base: with - and + you say how many fly from where. When all are ready they take off, gather, fly to the target in formation, drop, fly home and wait on a stand or in a hangar for the next strike. Any other order takes a plane out of it.",
"Before the enemy's radars reach them they circle until everybody is there. Then planes with the loadout <SEAD> go in first and attack the air defence around the target, the others follow with the escorts in front. Two or more planes that you or the AI send to the same target wait for each other in the same way.",
"# Cruise missiles from the ground",
"The cruise missile truck stays near your base, raises its tubes and fires up to 300 km. The silo is built at a base ({L}), one at each. Both fire by themselves at enemy bases and at defences and launchers your side has found, or you aim them with {F2}. Nothing closer than 8 km. They fly 90 m above the ground at about 900 km/h: 300 km take 20 minutes.",
"# Big strikes, for both",
"The satellite needs three projects: the rocket, the satellite and the launch.",
"{X} satellite: shows all enemies in 25 km for 20 seconds, {V} cruise missiles. Each one needs time before you can use it again.",
"As one unit: open the big map with {M}, press the key and <Left click> the place. With the map closed they go to your crosshair at once. As commander, press the key and then <Left click> the target.",
"{P} as one unit: air support. Two free aircraft of your side attack what is under your crosshair."],
"Commander": [
"# Give orders",
"<Left click> a unit, or drag a box around several. You can do it on the ground and on the map.",
"<Right click> the ground or the map: they go there. <Right click> an enemy: they attack it.",
"Details of an enemy (type, health, speed, weapons and how far they reach): <Right click> it with nothing selected, or {Alt} and <Right click> at any time. As one unit do that on the big map. You only see details of what your side sees now.",
"Soldiers and transports: select soldiers and <Right click> your truck, APC or transport helicopter, and they get in. It comes to them when they are far away. Then <Right click> where it should let them out. {G} does the same with the nearest transport. New transports bring soldiers with them: <Soldiers on board> on the deploy page ({I}) sets how many, from 0 to all seats, and each costs supply when the transport starts. A transport helicopter also fetches this many each time; with 0 it waits at its base. {G} lets them out.",
"To take an island: select units and <Right click> a landing craft to load them. Then select the craft and <Right click> a beach.",
"{H} hold: they stay exactly there until you give another order or press the button <Act freely>. {Y} patrol, then <Left click> a place: they keep moving around in that area.",
"{B} go to a base and repair, {G} load soldiers or let them out. {Enter} lets you control one unit yourself, {J} gives it back.",
"The buttons with names (Tanks 12, Infantry 20) select all units of that kind inside the area that the small map shows. {Tab} jumps through your newest units.",
"Artillery and air strikes have their own page here: <Artillery, strikes>.",
"{Ctrl} and a number from {4} to {9} keep the selected units as a group. The number alone selects them again.",
"# Camera",
"{W} {A} {S} {D} move, {Q} {E} turn, the <Wheel> zooms, the <Middle button> tilts. <Left click> on the map jumps there.",
"{C} follows the selected unit from behind. The <Middle button> turns the view. {C} again, {F}, or {W} {A} {S} {D} stops it. The panel shows its speed, its weapons, how much is left and how long they load.",
"Behind a unit you see marks for everything your whole side sees, not only this unit: 25 km away, aircraft 60 km, and from a plane or helicopter 40 and 80 km. An enemy without a mark is one that nobody of yours sees now.",
"{T} follows a missile of your side. Choose another one in the list on the left, with its number or with <Left click>.",
"# Roads",
"Ground units that get one order together stay together: in a column on the road, then in the shape on the button <In a wedge>. <Straight on> sends them straight to the target instead, over a bridge when a river is in the way and one is within reach.",
"# Escort",
"Select the escorts, press <Escort> and <Left click> the unit they should protect (soldiers in an escorting carrier stay in until there is a fight): fighters for planes and helicopters, destroyers and river boats for ships and landing craft, vehicles for vehicles. With a bomber or transport plane selected, <Escort> calls two fighters.",
"# Enemies inside your lines",
"When your side sees an enemy in your country or within 9 km of your flags and bases, the nearest free units drive or fly there. Units with an order from you stay, and with <Strict> nobody goes.",
"# When they have no orders",
"<Strict>: they wait for you. <Balanced>: some guard the flag they have just taken, the others go and take the next one. <Free>: the computer leads the army and you help.",
"Howitzers, rocket launchers and trucks with drones or cruise missiles never go to take a flag. They stay at your flag or base. With <Free> they also move up to your flag nearest to the enemy. {H} keeps them where they are in any case.",
"A transport helicopter waits up to 4 minutes where it let its soldiers out. When they have taken the flag, it takes them to the next one. By itself it never flies to a flag you already hold: when one is taken on the way it turns to another, and when none is left it waits at its base with the soldiers. Your own order sends it anywhere.",
"# Time",
"{Space} stops the battle. You can still look around and give orders. {1} is normal speed, {2} twice and {3} four times as fast, also while you control one unit yourself. {+} and {-} do the same. While you follow a missile the numbers choose from the list of missiles, so use {+} and {-} there."],
"Ammo, repair, supply": [
"# Ammunition",
"Soldiers, vehicles, helicopters and ships load again by themselves, without a limit. {R} loads early. You need no supply trucks.",
"Planes: only the guns load by themselves. For missiles and bombs they land at an airbase or a carrier for 45 seconds.",
"Defences at bases, flags and bridges load again as soon as nothing has threatened them for 5 seconds.",
"Only kamikaze drone trucks must drive back, and as commander they do it by themselves: an empty one goes to the nearest base or supply depot, loads for 60 seconds within 260 m of it and returns to its place, also on hold. You can build depots at flags and bridges ({L}).",
"# Repair",
"Ground units are repaired within 260 m of a working building of your base or a supply depot, helicopters within 900 m, ships within 4.5 km of your port. A full repair takes 40 seconds.",
"Helipad: research it, then build it at a flag or a base ({L}). Two helicopters have room on it. Those that wait or hold a place within 1.5 km land there by themselves, stop their rotor and are repaired. An order, an enemy or a hit makes them take off.",
"In Commander mode vehicles, helicopters and ships with less than 35% health go back by themselves, but not with <Strict>.",
"# Supply",
"Supply is the money of your side. It pays for new units, and with research on also for research and base defences.",
"It comes by itself. Every flag you hold brings more, but only if its road to one of your bases is open. A broken bridge can cut it off. A bridge belongs to whoever holds the nearest flag within 15 km.",
"With research on, you also get half the price of every enemy unit and building your side destroys. So does Red.",
"A side without any flag gets 4 supply a second until it takes one back, so that it can recover.",
"As one unit in a match without research you do not need supply.",
"The most units per side can be changed during a match: Settings, page <This match>. It counts for both sides, and more units also mean more supply.",
"# Saved games",
"{Esc} and <Save game> writes a new file every time. Every match also has its own autosave, written every five minutes and when you quit. No save replaces another: delete old ones in the list under <Load game>."],
"Bases, research": [
"# Research (Capture points with a small force)",
"{U} opens the research window. You start with old equipment and choose what comes next. Projects cost supply and take a few minutes. A line leads from what is needed to what it opens. Click a project to queue it with everything it needs, hold the mouse over it to see the way.",
"As one unit you also have your own points. You get them for destroyed enemies and for flags you take yourself. Better vehicles cost points.",
"# Base defences",
"{L} opens the defences window. Research a gun or a missile first, then buy it and place it at a base, a flag or a bridge: green on the map means it fits, red means something is in the way. A red line shows what a defence is shooting at. <Condition> lists health and ammunition of all of them. <Left click> one of your defences on the ground or on the map to see what it is, its range, health and ammunition.",
"<Quick guard> and <Strong guard> order a whole set for the place on the map, in a formation that faces the enemy. <Quick guard> also has the launch post of a light spy drone and a supply depot, once they are researched. Machine guns and anti-tank guns look for the place with the fewest houses, trees and hills in front of them, anti-tank missiles for one without hills, because they fly over houses. What you cannot pay now is built as soon as there is supply (gold rings), <Stop> takes it off the list. <New flags> orders a set by itself for every flag you take.",
"Radars: a missile battery sees aircraft only within 8 km by itself, whatever its range is. Build a radar next to it, or have one nearby: what one radar, plane or watchtower finds, all your batteries can shoot at.",
"Every kind of defence has a limit of its own: a base takes 6 guns, 6 C-RAM and 3 missile batteries, a flag or bridge about half. Radars may stand at flags too. An airbase with a second runway takes half as many again, and research after it adds 4 C-RAM and 2 missile batteries at every base.",
"A defence that was destroyed cannot be built again at the same place straight away: you wait five to fifteen minutes, longer for the expensive ones. Then you pay and build it from the start. The button shows the time that is left. The enemy waits too.",
"<Second runway>: research it, then click its button in the window of {L} and the gold strip at your airbase. The work takes 7 minutes, bombs set it back and craters stop it. When it is open, planes land there while others take off from the first one, and the base goes on flying when one of the two is closed. The enemy builds one too.",
"<Everything> in the same window orders every kind of defence you have researched, as many as the place takes, old ones too, as a reserve. It is built last, after your other orders, and always leaves you some supply.",
"An enemy defence that one of your units has seen stays on your map until it is destroyed.",
"Guns and missiles against aircraft also shoot at missiles, bombs, shells and drones, each at its own target. Many targets at the same time can still get through.",
"Against ground forces: machine gun post (soldiers, cars), anti-tank gun (tanks and carriers, 2.2 to 2.5 km, only what it sees over open ground), missile post (tanks, 4 km, its missile climbs over houses and comes down on the target), mortar pit (7 km, over hills) and rocket outpost (20 km or more, only at bases). Mortars and rockets need somebody who sees the target.",
"Watchtower: sees vehicles within 20 km, soldiers 8 km and aircraft 25 km. One at every base, flag and bridge, and it is not counted as a unit. Hills hide what is behind them.",
"Small radar: warns of small drones within 3 km, kamikaze drones 10 km, aircraft, rockets, shells and missiles 8 km. It does not see ground forces.",
"# Missiles at your bases and flags",
"Radars also find missiles. Cruise missiles fly low, so a base radar sees them at 15 km, the old radar at 20 km and the new one at 30 km, and hills hide them. Ballistic missiles are seen further away. The map shows a red triangle, the place it flies to and the seconds left. On maps a square is a unit, a hollow square a defence, blue is yours and red the enemy's.",
"Cruise missiles are slow, so guns hit them well: one C-RAM stops nearly every single one and most of four that come together, but only about half of eight. Two C-RAMs stop most of eight. The strength of a cruise missile is its range: fire it from outside enemy radar and air defence, many at once.",
"JASSM-ER, LRASM and Kh-101 are hard to see: radars find them, and missile batteries reach them, only at about half the distance. A salvo of them gets through much more often.",
"A C-RAM works out where a rocket, shell or bomb will land. It does not shoot when that is on open ground, or when the thing is already too low to be stopped. What arrives first is shot at first.",
"Defences also help their neighbours: a C-RAM at a bridge shoots at missiles on their way to the flag, as long as they are in its range.",
"Afterwards a message says what hit you, where, and what you lost. An orange cross stays on the map for 5 minutes.",
"# New units (Commander)",
"{I} opens the page to deploy units. Choose a unit, then the flag or base where it starts. Building takes 10 to 90 seconds.",
"A new unit waits 2 minutes at its base or flag for your order, then it decides for itself. The settings change that time.",
"Units in the reserve are ready at once. <Auto-reinforce> builds new units by itself with your supply. Turn it off to choose every unit yourself.",
"To choose your whole army, set <Your army at the start> to none in the main menu: you get the supply instead, and units are there at once for the first 10 minutes.",
"<Retire> ({Delete}, press it twice) sends the selected units home: 60% of the price back near a base or flag of yours, 30% elsewhere. <Upgrade> swaps an old unit for the modern one when it is researched, you pay the difference.",
"# Damaged buildings",
"A badly damaged building stops working. Planes cannot use a runway with too many craters. Repairs start 30 seconds after the last hit. Mending a base defence that is almost destroyed takes twice as long as building it, 6 minutes at most. One that is destroyed is gone: a new one has to wait 5 to 15 minutes.",
"Broken bridges are rebuilt too. That takes about 7 minutes."],
"Radars, airlift": [
"# Fly low",
"Below 1,500 m over the ground hills hide a plane or helicopter from radars, ships and guns. Closer than 2.5 km they see it anyway. The line below your health says <Seen by the enemy> or <Not seen>. The same is true for Red.",
"# Missiles that need a radar",
"HAWK, HQ-2, S-75, HQ-16, Tor, HQ-9B and S-400 guide their missiles to the end. When the radar of the battery is destroyed or switched off, or you hide behind a hill, the missile loses you after 2.5 seconds. Patriot and NASAMS missiles find you by themselves for the last 9 km.",
"# Radars that switch off",
"Anti-radar missiles (loadout <SEAD>) are the best way to destroy radars and missile batteries. Sometimes the crew switches the radar off for 30 to 60 seconds: the missile then mostly misses, but the battery is blind and cannot shoot. Yours do it too. <Radars may switch off> in the defences window ({L}) or the settings keeps them on.",
"# Attack from far away",
"Commander: <Right click> a ship, a base or a battery. Planes whose missiles reach 11 km or more fire near the end of the range, turn away and wait outside until the next ones are loaded. Without missiles they fly home, rearm and come back. Only when no air defence you know of covers the target do they go in with bombs.",
"Bombers also carry cruise missiles against buildings, 150 km: JASSM-ER, CJ-20 or Kh-101, loadout <Land attack>, after research. {F2} plans an attack with bombers and ships together: the bombers fly to their launch point first. At the controls such a missile flies to the unit you locked, or to your marker on the map.",
"# Transport planes (Commander)",
"Select vehicles and soldiers near an airbase, press {P}, then <Left click> where they should land. A modern plane takes 2 tanks or 4 carriers, and soldiers inside a carrier need no room of their own. As long as it loads you can send more: the text of the plane says how much room is left.",
"Several places in one flight: hold {Shift} and <Left click> each place, and click the last one without {Shift}. The load is shared out evenly. To choose who goes where, select a vehicle, press {P} and click its own place, as long as the plane has not left."],
"All defences": [
"Prices and research are for the size of your army. <Repair> is the longest time, for one that is almost destroyed. It begins 30 seconds after the last hit. <Wait after loss>: how long nobody can build this kind again at the same place after one was destroyed. The buildings of a base never come back.",
"Below half its health a building stops working, above 65% it works again. Ammunition fills up again for nothing. City defence has no limit on air defences."]}
var g; var h; var box: PanelContainer; var tab := "First steps"; var was := false; var mouse := Input.MOUSE_MODE_VISIBLE
func setup(hud) -> void:
	h = hud; g = hud.g; process_mode = PROCESS_MODE_ALWAYS; box = h._box("How to play"); box.add_theme_stylebox_override("panel", h._sb(Color(.035, .05, .04, .98), 12, 28)); box.get_child(0).custom_minimum_size.x = 1180
func open(page := "") -> void:
	if page != "": tab = page
	if not box.visible: was = get_tree().paused; mouse = Input.mouse_mode
	get_tree().paused = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _show(); box.show(); box.move_to_front()
func close() -> void:
	if box.visible: box.hide(); get_tree().paused = was; Input.mouse_mode = mouse
func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or g.opt.box.visible: return
	var k: int = e.physical_keycode
	if k == KEY_F1:
		if box.visible: close()
		else: open("Commander" if g.state == "cmd" and tab == "First steps" else "")
	elif not box.visible or k == KEY_F11: return
	elif k == KEY_ESCAPE: close()
	elif k in [KEY_LEFT, KEY_RIGHT]: var L := PAGES.keys(); tab = L[posmod(L.find(tab) + (1 if k == KEY_RIGHT else -1), L.size())]; _show()
	get_viewport().set_input_as_handled() # the game gets no keys while the window is open
func rich(s: String) -> String: # keys and buttons bold and yellow
	return "".join(h.Keys.parts(g, s).map(func(q): return "[b][color=#%s]%s[/color][/b]" % [h.Keys.KEY.to_html(false), q[0].replace("[", "[lb]")] if q[1] else q[0]))
func _show() -> void:
	var c: VBoxContainer = box.get_child(0)
	while c.get_child_count() > 1: var o := c.get_child(1); c.remove_child(o); o.queue_free()
	c.add_theme_constant_override("separation", 10); var tabs := HBoxContainer.new(); c.add_child(tabs)
	for n in PAGES: var b: Button = h._btn(n, func(): tab = n; _show()); b.toggle_mode = true; b.set_pressed_no_signal(n == tab); b.add_theme_font_size_override("font_size", 16); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tabs.add_child(b)
	var v := VBoxContainer.new(); v.custom_minimum_size.y = 590; v.add_theme_constant_override("separation", 5); c.add_child(v)
	for s in PAGES[tab]: v.add_child(h._lab(s.substr(2), 20, h.KH) if s.begins_with("# ") else _text(s, 1436, 17))
	if tab == ALL: _defences(v)
	if tab == KEYS: _keys(v)
	var f := HBoxContainer.new(); c.add_child(f); f.add_child(h._btn("Close", close, true)); f.add_child(h._lab("The battle stands still while you read. F1 opens and closes this window, the arrow keys turn the page.", 14))
	_center()
func _text(s: String, w: float, sz: int) -> RichTextLabel:
	var l := RichTextLabel.new(); l.bbcode_enabled = true; l.fit_content = true; l.scroll_active = false; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.custom_minimum_size.x = w; l.add_theme_font_override("bold_font", h.bold)
	for k in ["normal_font_size", "bold_font_size"]: l.add_theme_font_size_override(k, sz)
	l.add_theme_color_override("default_color", h.INK); l.text = rich(s); return l
var army := -1 # the page with all keys: 0 as one unit, 1 as the commander, -1 what you are now
func _keys(v: VBoxContainer) -> void: # one line for each key, from keys.gd
	var now: int = army if army >= 0 else int(g.state == "cmd" or g.state == "menu" and g.S.role == "command")
	var top := HBoxContainer.new(); v.add_child(top); for i in 2: var b: Button = h._btn(["As one unit", "As the commander"][i], func(): army = i; _show()); b.toggle_mode = true; b.set_pressed_no_signal(i == now); top.add_child(b)
	var o := HBoxContainer.new(); o.add_theme_constant_override("separation", 22); v.add_child(o); var c: VBoxContainer = null; var n := 0
	for s in [h.Keys.UNIT, h.Keys.ARMY][now]:
		if c == null or n + s[1].size() > 18: c = VBoxContainer.new(); c.add_theme_constant_override("separation", 1); o.add_child(c); n = 0 # three columns
		c.add_child(h._lab(s[0], 19, h.KH)); n += s[1].size()
		for r in s[1]:
			var who := ", ".join(Array(r[2].split(" ", false)).filter(func(q): return h.Keys.WHO.has(q)).map(func(q): return h.Keys.WHO[q])); who = "" if who.count(",") > 3 else who.left(1) + who.substr(1).replace(", V", ", v").replace(", H", ", h").replace(", P", ", p").replace(", S", ", s")
			var q := HBoxContainer.new(); q.add_theme_constant_override("separation", 6); c.add_child(q); q.add_child(_text(r[0], 122, 16)); q.add_child(_text((who + ": " if who != "" else "") + r[1], 344, 16))
const KEYS := "All keys"
const ALL := "All defences"
const HEAD := ["Defence", "Shoots at, or what it does", "Range", "Ammunition", "Reload", "Damage", "Health", "Supply", "Limit base / flag", "Research", "Build", "Repair", "Wait after loss"]
const WIDE := [170, 285, 92, 105, 118, 165, 52, 52, 76, 100, 62, 62, 62]
var land := ""
func _secs(s: float) -> String: return "%s s" % String.num(s, 1).trim_suffix(".0") if s < 100 else ("%d min" % roundi(s / 60) if int(s) % 60 == 0 else "%d min %02d s" % [int(s) / 60, int(s) % 60])
func rows(f: String) -> Array: # the same list as in README.md (tools/def_list.mjs), with the prices of this match
	var R := []; var live: bool = g.state in ["play", "cmd", "spawn"] and g.fort.on()
	for d in Map.meta.DEFS[f]:
		var cost: String = "–" if d.own else str(g.fort.price(d.ty) if live else int(d.cost)); var tech := "–" if d.own else "none" if d.tech == "" else "%d, %s" % [g.tech.cost(f + ":" + d.tech) if live else int(d.tcost), _secs(d.tsecs)]
		var tail := [str(int(d.hp)), cost, "–" if d.own else "%d / %d" % [d.base, d.flag], tech, "–" if d.own else _secs(d.build), _secs(d.fix), "never" if d.own else _secs(d.again) if d.again > 0 else "–"]; var n := 0
		for a in d.arms: R.append([d.n if n == 0 else a.n, g.opt.t(a.at), a.reach, a.ammo, a.load, a.dmg] + (tail if n == 0 else ["", "", "", "", "", "", ""])); n += 1
		if n == 0: R.append([d.n, g.opt.t(d.what), "", "", "", ""] + tail)
	return R
func _defences(v: VBoxContainer) -> void:
	if land == "": land = g.fac(0)
	var top := HBoxContainer.new(); v.add_child(top); for f in g.FACS: var b: Button = h._btn(g.FAC[f].n, func(): land = f; _show()); b.toggle_mode = true; b.set_pressed_no_signal(f == land); top.add_child(b)
	var sum := 0; for w in WIDE: sum += w + 8
	var hd := HBoxContainer.new(); hd.add_theme_constant_override("separation", 8); v.add_child(hd); for i in HEAD.size(): hd.add_child(_cell(HEAD[i], WIDE[i], h.KH))
	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(sum + 14, 470); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc); var L := VBoxContainer.new(); L.add_theme_constant_override("separation", 0); sc.add_child(L); var k := 0
	for r in rows(land):
		if r[6] != "": k += 1
		var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(1, 1, 1, .07 if k % 2 == 0 else .0); sb.content_margin_top = 3; sb.content_margin_bottom = 3; p.add_theme_stylebox_override("panel", sb); L.add_child(p)
		var o := HBoxContainer.new(); o.add_theme_constant_override("separation", 8); p.add_child(o); for i in r.size(): o.add_child(_cell(r[i], WIDE[i], h.INK if i > 0 or r[6] != "" else h.DIM))
func _cell(s: String, w: float, c: Color) -> Label: var l: Label = h._lab(s, 13, c); l.custom_minimum_size.x = w; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; return l
func _center() -> void: # the texts know their height one frame later
	for i in 2:
		h.fit(box); await get_tree().process_frame
