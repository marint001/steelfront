# Steel Front: where we are and what's next

Written 2026-12-24, last changed 2027-01-02 (0.34.0 and later work on the branch `cpp`). Read this together with `CLAUDE.md`, which has the architecture, conventions and commands.

## The largest bombs with a shock wave, slower repair and rebuilding (built 2027-01-02, branch `cpp`, not in an .exe yet)

The owner asked which plane suits the MOAB, whether "the shock waves of those blast" do damage, and said "the repair time of defense is too fast and the rebuild time too".

- **One for each country** (`giant.js`): GBU-43/B MOAB from the MC-130H Combat Talon II (new plane, only US, two at most, project `mc1302`), FOAB on the Tu-160 and the Norinco bomb on the H-6K (loadout `giant`, project `big2`). One bomb for each flight. What is published about FOAB and the Norinco bomb is thin: their numbers are partly estimates.
- Blast: 20,000, 18,000 and 15,000 damage, 200, 210 and 170 m. They burst above the ground: no crater, runways stay open.
- **Shock wave** (`shock.gd`, `wave`): runs on at 340 m/s to 520, 560 and 440 m. Full damage to soldiers, trucks and aircraft, .8 to light defences, about a tenth to tanks, ships and base buildings, a quarter behind a hill, nothing to the own side. Measured for the MOAB at 300 m: soldier 297 (dead), gun 261 of 700, tank 36. Only these three have one; any weapon can get `wave`.
- The MC-130H drops from 6,000 m (`drop`): from the usual height it needed 1,053 s to climb and get there from 45 km, now 272 s.
- The AI does not use them on vehicles, the strike planner does not choose them by itself, air defences can shoot them down.
- **Repair** (`repairs.gd`): at most twice the building time (`PART`, before about a third), 6 minutes at most, and work begins 30 s after the last hit everywhere (bought defences before 15 s).
- **Building again after a loss** (`forts.gd`): five times the building time, 5 to 15 minutes (before 2 to 5). Gun 120 s repair and 300 s wait, Patriot class 240 and 600, THAAD class 300 and 750. Both sides alike. Buildings of the base itself are unchanged: 6 minutes, never again once destroyed.
- The list of defences (F1 and README) has the column "Wait after loss"; planes that only the US has no longer stand under China and Russia in the README.
- Tests: `--test=giant --case=0..5` (wave, one flight for each country, rules, pictures), and `bombs`, `strike`, `runway`, `repair`, `forts`, `sets`, `loads`, `net`, `two`, `tree`, `tech`, `air`, `save`, `alarm`. `strike --case=4` failed 1 of 7 runs (known, chance).

## Every landing has its time (built 2027-01-01, branch `cpp`, not in an .exe yet, tested 2027-01-02)

The owner: "the plane going around is causing a lot of problems", time all landings instead, and "if there is a lot of plane trying to land prioritize landing aircraft".

- Before, a plane circled until nobody was within 2.6 km on the approach, so planes touched down about 35 s apart.
- Now `_sequence` in `airops.gd` gives every plane within 20 km of its base a touchdown time twice a second (`op.T`): 12 s after a fighter, 15 s after a heavy plane (`SPACE`), on a carrier 16 to 29 s by the place where the one before parks (`DECK_SPACE`). Who could be there first lands first; the player and badly damaged planes go before the others.
- A plane that is early flies slower or joins the line further out (`op.J`, up to 14 km). It waits only for the planes before it (`op.fr`), never for its own guess in `op.T`: that guess moves on while it circles, and a whole line once circled forever because of it.
- Landings first: from three planes on (`BUSY`) no gaps are left for takeoffs, unless somebody has waited at the runway for 150 s (`PATIENT`). With a second runway both go on at once. Catapults at the bow are not affected.
- A plane decides to go around only 320 m before the runway (heavy ones 500 m). Planes without a free place go to another base after 40 s (carrier 240 s).
- Two reasons to go around found by the tests and fixed on 2027-01-02: the next plane in line took the runway from the one just ahead of it, which then turned away over the runway (`_take`: a plane on `final` keeps its `rw`); and a fighter was cleared for takeoff 21 s before a landing and was still lining up when it came (now 25 s).
- Measured with `--test=approach --case=0..6`, twelve landing and twelve taking off: the last of twelve landed after 264 to 276 s (before the timing 521 to 629 s), six on a carrier after 217 s (US, before 313 s) and 249 s (Kuznetsov, before 383 s). Nobody went around or stayed in the circle in 18 runs.
- Tested with it: `deck`, `air`, `rush`, `runway`, `save`, `strike`, `flights`, `net`, `cargo`, `cargo2`, `cargo3`, `bombs`, `escort`, `airwar`, `transport`, `ports`, `pilot`, `keys`. Open, not caused by this work: `rush` 3 expects 80 supply in 20 s for Red without flags, but `brn.pay` leaves 85 % of it on Regular (68); ask the owner whether the 4 a second should be exempt. `strike` 4 fails in about 4 of 10 runs, with and without the two fixes. `net` 2 failed once (the guest fell behind) and passed four other times.

## All four catapults of a carrier, planes in line (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner: "can carrier launch be faster there is 4 catapult and why dont the plane line up and wait their turn".

- Before, the rules knew one launch line (`LAUNCH`) although the model has four catapults, and a launch locked the whole deck: the next plane left its place only when the one before it was rolling, and nobody could land meanwhile.
- `CATS` in `airops.gd`: the launch lines as painted in `detail_fleet.js`, 0 and 1 at the bow, 2 and 3 on the landing deck. The Kuznetsov has one line, its ski jump.
- Two lines of waiting planes: `FRONT` for the bow, `REAR` (behind the island) for the landing deck. `_deck_taxi` asks `_catapult` (is it its turn, which one is free) and `_queue` (which line). `op.cat`, `op.line`, `op.q`; only `cat` is saved.
- The bow works while others land; 2 and 3 only when nobody is closer than 2.1 km. They lie 10 m apart, so 2 always starts before 3, and both are filled together. Radar planes (`aew`) only use the bow.
- Who lands parks at the back first, so it does not cross the line for the bow. The AI may have 6 planes on a deck (before 3). The player's own yellow line still leads to catapult 0.
- Measured (`--test=deck --case=0..5`), twelve fighters: 41 s (before 179 s), Kuznetsov 111 s (before 146 s).

## G in the air: soldiers jump from helicopters too (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner asked for a way to drop units while flying. G already did it in transport planes, but nothing on the screen said so, and helicopters had to be below 9 m.

- Transport helicopters: G between 25 and 3,000 m drops everybody by parachute, one every 0.55 s (`GAP`). Below 9 m they get out as before; when the helicopter comes down during the drop, the rest gets out.
- G again stops a drop, in helicopters and planes. Nobody is dropped over water: refused at the start, a pause during the drop (`sea_below`).
- A passenger jumps with G from a helicopter as from a plane.
- `cargo.gd`: `no_drop(v)` says why nobody can jump (`least`, `LEAP`, `CLIMB`, `TOP`), `let_go` starts and stops, `_stick` drops one after the other, `line(u)` is the text over the ability buttons.
- Only for the player. Helicopters of the commander and the AI still land to unload.
- Tests: `--test=transport`, `cargo2`, `keys`. Looked at in pictures: the parachutes open and hang right; while the helicopter hovers, a soldier can touch the parachute of the one below.

## Stronger bombs, planes that bomb what is under them, a new F-35 (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner: the F-35 "just does not look right, try to copy as many angles as possible"; "why is JDAM so weak, those are 1000 lb bombs"; F-35s sent to a place or on patrol kept all bombs "and the target is just right down there".

- **Bombs by weight** (`NEWER.fix`, end of `newer.js`, both sides): 500 lb 1250 damage, 42 m; 1000 lb (the JDAM of the F-35) 2250 to 2450, 56 to 58 m, before 1050 and 26 m; 2000 lb (Mk 84) 4000, 74 m, before 1500 and 30 m; 1500 kg 5500, 88 m; GBU-57 9000, 80 m; FAB-3000 9000, 120 m. Small guided bombs and missiles are unchanged.
- Craters grow less than the blast (`rep.pit_`), and a bomb in the concrete costs a base at most `CONCRETE` (`game.gd`), so runway bombs still close a base without destroying it.
- **Planes find targets for bombs** (`bombs.gd`: `may`, `finds`, `worth`, `served`; asked by `pick_target`). Before, the distance was measured through the air and bombs counted only within 6 km, but planes cruise 6.5 to 11.6 km up: nothing was ever near enough. Now distance counts over the ground, a plane with a place or a patrol stays at bomb height and bombs what stands within 6 km of it: radars and air defence first, base buildings last. Targets that already have enough bombs on the way come last. A plane without an order uses its missiles first.
- **F-35A** (`detail_jets.js`): one smooth skin with one sharp edge (`hjSkin`), outlines from a three-view drawing, compared with nine photos.
- **F-22 and B-1B** (the owner: from the front "you can see where the body meets the wing"): `waBlend` in `detail_wings_a.js` lays a skin that leaves the body at its own slope and arrives flat on the wing. B-1B also got windows in their real shape (`waPane`), the small wings at the nose in their real place (4.1 to 5.4 m behind the tip, 28 degrees down), refuelling marks, a rounder nose and a flatter back.
- `tools/preview_model.mjs --view=x,y,z,angle,zoom/...` renders a model from the angle of a photo. Pictures of the F-35, B-1B and F-22: `dist/planes/index.html`.
- Glide bombs (StormBreaker, JDAM-ER and the like) follow the same rules. Before, a plane with them never chose a defence by itself: `pick_target` refused every building more than 4 km away unless the weapon fires over hills. Small ones are not used on the buildings of a base.
- Tests: `--test=bombs --case=6..8` (on patrol, where it was sent, without an order), `9` and `10` (F-22 with StormBreakers, F-35 with JDAM-ER), `repair`.
- Depends on chance, as often with the code from before: `loads2` (a base's SAM shoots down the Russian fighter, 3 of 9 runs now, 4 of 9 before), `rush --case=7` (F-22 against Su-35), `strike --case=4` (known).

## Onto the road and off it at a slant (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner: when vehicles change between "Straight on" and the road they should not turn hard left or right, but "go diagonal or a way that saves time and distance".

- `Map.route` begins and ends at the nearest point of the road, so everybody drove there at a right angle. Now `join` in `bridges.gd` picks the point further along that saves most, at both ends: a metre across country counts as 1.35 on the road (`ROUGH`), which gives about 40 degrees. The line must be dry, allowed and not too steep (`open_way`), and at most 2.5 times the shortest way to the road (`SLANT`).
- It is in `bri._way`, so units, the autopilot and the line on the map all use it. Driving itself and the C++ library are unchanged.
- Measured (`--test=ways --case=6`, 60 drives of 3 to 7 km, before and now side by side): turn onto the road 87 degrees before, 42 now; 339 s before, 294 s now; none slower.

## Flight and strike plan: the player picks who flies, soldiers from flags (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner: "let me pick what heli to go on that mission because you did not pick the nearest heli". Their saves had three transport helicopters 35 to 70 km apart; the window took two without showing which ones.

- Window F5 (`flight_view.gd`): a list of all free transport helicopters with place, distance, minutes to the first flag, soldiers on board and what they do now. A click in the list or on the map says who flies. "Take the nearest" goes back to the choice of the game.
- `flights.gd`: `hand` and `pick` = chosen by the player (`choose`, `toggle`, `count`), otherwise `spare()` in the order of arrival (`secs`, with the way to a base when it has to load first). `n` = 0: the first one, and a second one only within 15 km of it (`CLOSE`).
- Helicopters selected before the window opens are the ones picked. A plan without stops starts anew when the window opens.
- Only helicopters: transport planes cannot land at flags. Escorts are still chosen by the game, the nearest first.
- **Soldiers from flags** (the owner: helicopters "do not have to go all the way back to base", and "if there is no unit at that flag spawn them"). `source(u, M)`: the base or an own flag, whatever is less of a detour; a flag must save 3 km (`DETOUR`), must not be under attack (`prog`) or in reach of known air defence. There the soldiers within 300 m get in (`men_at`), all but the guards of the plan and, when the game chose the flag, those on Hold or Patrol; the rest is new and costs supply as at a base.
- A stop at an own flag has `load`: "Pick up" or "Leave guards" (button in the list). Pick up is the default for the first stop and where more soldiers stand than the guards. If the flag is lost on the way it is attacked like any other. `M.base` can be a flag (`flag(b)`), saved as its number.
- Only flight plans do this. Helicopters that act by themselves still fetch soldiers at a base.
- **Strike plan** (F6): ready planes are taken by distance to the first target (before: in the order of the list). Page "Planes at your bases" (`pools`, `send` in `strike.gd`): one row for each kind, loadout and base, with - and +. `pick` and `skip` of the plan; `sortie` sends both to the other PC.
- Tests: `--test=flights --case=7..9`, `--test=strike --case=10`. All cases of both pass, except `strike --case=4`, which depends on chance: 2 of 4 runs fail, with the code from before too (an S-400 and a gun stay although the window says that all should be destroyed).

## Endless matches, a Red that comes back, helipads, F/A-18E, F-35, swing wings (built 2027-01-01, branch `cpp`, not in an .exe yet)

The owner's endless match ended suddenly and its autosave was gone. They also asked for a better wing sweep of the B-1, an F-35 built to drawings like the F-22, the F-18, a helipad to build at flags, a Red that tries to get its flags back, and a Veteran AI trained with their own games, with the two other levels toned down.

- **Why the match ended:** the owner held all 32 flags, and when the last base building of Red fell, the rule "no flag and no base = beaten" ended the match. `save.finished()` then deleted its autosave. Now no autosave is deleted at the end, the window has "Keep playing" and "Load game", and a beaten side gets its bases back after 10 minutes (`RETURN`, `_endless`, `_again`, `go_on` in `game.gd`). A message counts down Red's last base buildings.
- **Why Red sat still:** a plane needed a flag to be placed, so without flags `ai_spawn` chose the same plane again and again and built nothing. Red had 7 units and 1,200 unused supply. Now it tries the next types (`TRIES`), and its limit without flags is at least 35 % of the full one (`LAST` in `tech.gd`); this fades out towards `HOME` flags, for both sides.
- **`brain.gd`** (`g.brn`), for an AI side only, in Capture points: `LEVEL` (what the three menu levels change), the playbook, and attacks in force (`push`): vehicles gather at the place from which the next flag is close, where vehicles can be built and most of them are already, then drive there together; new ones follow as the next wave. A Veteran always fights like that after 15 minutes, the others with fewer than 3 flags (`FEW`).
- **Playbook:** `data/playbook.json`, made from the owner's saved games by `npm run godot:learn` (`tools/learn_playbook.gd`, reads only): order of research, army mix, defences, all planes at one base. It is not machine learning: run it again after more matches (an hour or longer, Commander mode, with progression) and the Veteran follows the newer habits. So far it knows 2 matches (7 saves).
- **Measured** with the owner's save (32 to 0, fog and armies as they were, nobody commanding Blue): before, no attack. First version: the Veteran took a flag after 30 to 40 minutes and lost it again, because its limit fell from 45 to 12 with the first flag (fixed). Now columns of 11 to 16 vehicles with 10 to 12 tanks start within 2 minutes; the way is 45 to 54 km in a straight line and much longer by road. That run ended after 46 minutes, with the columns still on the road.
- **Helipad** (`hpad`, project `pad1`, `helipads.gd`, `g.pads`): at flags (2) and bases (3), 16 supply, room for two helicopters. Those that wait, hold or guard within 1.5 km land, stop the rotor and are repaired; an order, an enemy or a hit makes them take off. Red builds one at its bases. Cap, price and time are in `detail_forts.js`.
- **F/A-18E** (`f18`, project `f182` after the F-16, US only, also from carriers), **F-35A** new: both in `src/js/detail_jets.js`, built to three-view drawings. **B-1B and Tu-160:** the wing turns around its real pivot inside the glove, one continuous leading edge at every angle; the sweep follows the Mach number (`swept`) and takes 14 s.
- The wait before rebuilding (below) applies to Red too; `again --case=3` proves it for both sides.
- Test: `--test=again --case=0..5` (0 end of an endless match, 1 levels and playbook, 2 Red without flags, 3 waiting to rebuild, 4 helipad, 5 F/A-18E).

**Next:** a match played by hand on each level: are the attacks of a Veteran too strong or too weak, and does a helipad at every flag cost the right amount?

## Second runway, "Everything", waiting to rebuild (built 2026-12-31, branch `cpp`, not in an .exe yet)

The owner asked for a second runway, more defences at a base that has one, a button that builds everything ("even building an obsolete one, just so we have back up"), more C-RAM and Patriot to research after the runway, planes that wait on stands and not only in hangars, and a wait before a destroyed defence can be built again ("or else it's just endless shooting").

- **Second runway** (project `rwy2`; 180 supply, 7 minutes): a building of its own, type `strip`, one for each airbase, on a fixed place 240 m north of the first (gold in the window of key L). `Ent.todo` = seconds of work left. Everybody can see the stages (`fort.look`: earth, first concrete, paved with crosses, open). A crater costs 7 % of the work (`BOMBED`) and work stops until it is filled. It is never destroyed (`damage` keeps 5 %).
- Own defences that stood there are taken down with all the money back and put on the waiting list, so they are built elsewhere. The place is kept free from the start.
- **Traffic** (`airops.gd`, `op.rz`): landings go to runway 2, takeoffs use runway 1. When nobody taxis or rolls, planes land on both. If one is closed, everything uses the other. Whoever comes from runway 2 crosses runway 1 when nobody is on it (`_cross`, `_cross_ok`).
- **Red** builds one too and saves up for it. Generic AI targets skip it; bombers choose it through `rep.bomb_target` once that side knows it.
- **Limits** (`fort.cap`): half as many again (`WIDE` 1.5; the plan said double) at a base with a finished second runway. After `rwy2` the projects `gun3` (+4 C-RAM) and `bat3` (+2 missile batteries) count at every base (`MORE` in `tech.gd`).
- **"Everything"** (`SETS.all`): every researched type up to its limit, one of each first; not research centres, runways, mines or factories. Its orders (`low`) wait behind all others and leave 60 supply (`SPARE`). "Strong defence" is called "Strong guard" now, because the buttons became narrower.
- **Waiting to rebuild** (`fort.fell`, `hold`, `AGAIN`): 2 to 5 minutes for the same type at the same place, twice its building time, for both sides (since 2027-01-02: 5 to 15 minutes, five times its building time). Selling or replacing one costs no wait.
- **Stands:** a waiting plane stays on a stand while more than 5 small and 2 heavy ones are free (`KEEP`), else it goes into a hangar.
- The fence, the road and the watchtowers of all airbases moved north; the ground there is level now (`GROUND.air`, `FENCED.air` in the export).
- Test: `--test=runway --case=0..4` (0 work, limits and save; 1 to 3 traffic for each country; 4 "Everything", waiting, Red; 5 with `--load=` a copy of a saved game). Copies of three of the owner's saves load, get their runways and play on.

**Next:** a match played by hand, to see whether the prices (180, 140, 240), the wait and the limits feel right.

## Large test round, 2026-12-30 (branch `cpp`). START HERE

Steps 1 to 3 of "Paused on 2026-12-30" below, on the second PC (Ryzen 9 9900X, RX 9070 XT), from the source, up to eight parts at once (one copy needs 2 GB), `warm` and `temples --case=5` alone. Every part of the self-test was run, not only those in the list. All pass after these corrections:

- **`holding.gd`:** when there was nothing to wait for, a group of planes caused a script error twice a second if it formed in the first 25 s of a match (`H.go` was below 0 and looked like "not decided"). `native` and `sandbox` showed it.
- **Research window, page Air:** the SR-71 stood in the line from the F-15EX to the F-22. New places in `PAGES`.
- **`sto.barred`:** a B-1B that had fired its LRASM went on to the destroyer with its guided bombs, was hit twice (2,200 to 600) and turned back without dropping. A plane that came with missiles reaching further than 30 km (`WELL`) flies home for new ones again, as before. With shorter missiles it still goes on with guided bombs from high up. The owner confirmed it on 2026-12-30.
- **Accuracy of the bombs from high up, closed:** the way of every bomb passes within 0.1 m of its aim point. The 23 m were the outside of large buildings, where they go off. `bombs` measures that now and asks for 5 m, and that the target is damaged.
- Tests that did not fit the new rules: `sandbox` (a Chinook under China is a US one), `repair` (the B-2 starts high up, with a full load, and the base does not shoot), `aam --case=4` (planes with guided bombs climb to 11,600 m and slow down for them; a B-1B with other bombs for the old check), `rush --case=7` (the planes started 80 km apart and mostly never met).

**Found, not changed**

- F-22 against Su-35, flown by the AI: one against one 19 to 2, one against two 34 to 23. It wins the first shot, but then closes in to 4 km instead of staying away.
- A B-2 that starts low needs about 14 minutes to climb and drop (about 9 m/s). At a base near the front it circles for that long. Measured before its engines got stronger high up (below).
- Depends on chance: `weapons --case=7` (known), `posts --case=1` (machine gun post against a truck, 1 of 4 runs failed), `posts --case=0` (known), `loads3` ("us bomber with lrasm sinks a ship", 1 of 6 runs, with the code from before too).
- Run `board`, `news`, `alarm` and `temples` case by case: one case after the other in one copy fails, also before this work.
- `formation` crashed once while Godot was starting (access violation, nothing in the log), 4 repeats were fine.

- Heights: the owner asked for the B-2 and then for all planes to reach their real greatest height (done the same day). Before, heavy planes stayed level only up to about 75 % of `ceil` (B-2 11.1 km), fighters nearly all of it. `flyPull` in `src/js/flight.js` works out `fly.pull` for every plane during the export (it replaces `ceil` in the thrust rule only), so that each still climbs 4 m/s at `ceil`; it repeats the formulas of `thrust`, `drag`, `free_top` and `never_over`: change both. Planes without a line in `MACH` have `fly.lim`, the Mach number they never pass. `--test=flight` flies all 41 up there and prints `CEILING`. The cruising heights are the same as before; the B-2 drops guided bombs from the full 38,000 ft (before 34,000).
- Looks of the newest planes (the owner: they do not look like the real thing), compared with photos: F-22 (diamond nose, fins with the right outline, five-sided tailplanes, intake), SR-71 (body and flat edge blend), E-2D, KJ-600, Yak-44E, KJ-500 (light dish without a stripe, blunt noses, struts). New helpers in `detail_fleet.js`: `avBlade` (a propeller blade across the air; the old ones stood edge-on) and `avPan` (dish). Team bands on all planes are a third as wide (`avW`). `--test=gallery --fac=us --unit=f22 --sides` takes pictures from six sides. No photos of the KJ-600 and Yak-44 were found: those two are from general knowledge.
- F-22, B-2 and Chinook built again from three-view drawings (the owner, 2026-12-31: "does not look like the F22 at all"; build a model to match the angles of real photos). F-22: `biHull` in `detail_birds.js` is a body with a sharp edge along each side, top and belly as separate surfaces, the upper lip of the intake is that edge. B-2: real size now (52.4 × 21 m, it was 34 × 13), one height function `H(x, z)` for the skin, everything else lies on it; engine covers, intakes and exhausts are nets on top. Its hit sphere (`r`) stayed 16, only the camera is further away. Chinook: towers with `biTower` (rings one above the other). Compare a new model with a drawing from exactly above, the side and the front before finishing it.
- **Hangars for planes that wait** (the owner, 2026-12-31: "the B-1 keep circling the air base and not landing"). In their save two things were wrong. A base had 6 places for heavy planes (Russia 3), and planes of a strike plan keep theirs: 12 B-1B circled for 10 to 15 minutes. And after a missed approach a heavy plane could begin the next one too close and flying the wrong way, came out 31 m beside the runway every time and never landed.
  - Eleven open hangars east of the apron at every airbase (`BASE_YARD` and `hall` in `detail_bases.js`): 18 heavy planes and 12 fighters, with the stands 24 heavy ones (Russia 21) at one base. The place is chosen on the approach (`berth_for`; the owner: "before it lands it must know where it is going to park"): a plane that will wait drives straight from the runway into a hangar, pushed in backwards, and is mended and rearmed inside. Stands are for planes that fly again at once, and for new ones. Only a plane that is told to wait while it is on a stand moves over after 15 s, not while its strike is assembling. When no stand is free, everybody uses the hangars. On an order it comes out again; the first of 20 is in the air after about 1 to 3 minutes, the last after 5 to 8.
  - Two lanes, one in and one out, change with the direction of the runway. A new way south of the taxiway leads there from the stands. `_door`, `_corner` and `_first` in `airops.gd` keep planes apart. The player's own plane stays out of the hangars; taking over one that stands inside puts it in front.
  - A base without a free place counts as five times as far away, and whoever circles for 40 s flies to another one that has a place.
  - A fighter no longer lines up in front of a bomber that is already on its takeoff run.
  - `rush --case=8..11`: 20 planes in and out for each country, and for the other direction of the runway. A copy of the owner's save: all 24 B-1B down after 806 s, about one a minute at each base.
  - Found on the way: close-in guns never noticed rockets that fly at a bridge (`shield.gd`, a script error), corrected.
- **The defences window (L) slowed the game down** (the owner, 2026-12-31). It drew every defence of the side in every picture, also those far outside the map: in their save (1,606 defences at 91 places) 72 ms for a picture instead of 16. Now it draws only what is on the map, four times a second or when somebody moves it, ten times with a defence in hand; the list "Condition" draws only what is scrolled into view: about 17 ms. `--test=panel` measures it (alone, `--load=` for a copy of a saved game). Left: its lists take 6 ms four times a second (`_refresh`).
- **Bridges as targets** of planned missile attacks (F2) and strike plans (F6) (the owner, 2026-12-31). A click takes any bridge that stands, both carriageways when the road has two (44 places), and says "(yours)" for one of Blue's. A box in F6 takes only bridges the enemy holds or uses, after everything else in it. Bridges can be picked on maps up to 160 km wide, which are the ones that show them. Drone raids (F3) do not have them: kamikaze drones do no damage to bridges. `--test=strike --case=6..9`.
- Runway chevrons past both ends pointed away from the runway; on real ones they point at it. Turned round in `airbase` (`detail_bases.js`).
- F-15EX that did not get as high as the F-35 it escorted (the owner, 2026-12-31; seen in their save: F-35 at 11,600 m, F-15 stuck at 8,500 m, Mach .55). `ai_jet` pushes a plane down that is more than 1,500 m above its own cruising height (F-15 7,000 m), also when it follows or chases one that flies higher. Now it asks `awy.roof(u)`; true for all escorts, formations of strike plans and fighters after a high target. Two more things the save showed: an escort more than 4 km in front flew on at full power (30 km away), and escorts fell behind on the way up. `cvy.follow` is the one rule for escorts and formations now: speed before height, slow down in front, turn round when far in front; the escorted plane does not use its afterburner while they are within 15 km and catching up (`lane.slow`). `bmb.height` leaves the wheels out (the Su-25 and A-1 kept a lower height for the whole match when it was asked on the ground). Test: `bombs --case=5`.
- **Strike plan made easier** (the owner, 2026-12-31: "I select the area, and the game inputs the maximum amount of bombs to the targets, a B-1 with 128 cruise missiles split to multiple targets"). Window F6: a box on the map (button, or right mouse button at any time) takes everything known in it, defences first, no soldiers, up to 24 targets. `strike.gd`, "the game counts": picks one or two kinds of planes (cost, out of the air defence, exact weapons), their number, and shares out ALL they carry. By hand: everything, marked `own`; "As many planes as possible"; "Let the game choose" forgets it. Bombs left over when a target is gone go to those that still stand.
  - Losses are measured at Battambang (two guns, S-400, Tor): 48 JASSM did nothing, 64 destroyed 5 to 7 of 7, 72 to 128 all of it. 128 take about 12 minutes to fire (two magazines).
  - Fixed on the way: planes with only guided bombs dropped nothing in a strike (`sup_.armed` asks `can_hit`, which is false for bombs); planes with bombs now drop their whole share at once (`stk.quota` in `bmb.enough`). Before, six fell, two were shot down, and the port was repaired until they came back. Unguided bombs over a defended base still fail (0 of 7, 3 of 6 planes lost); the game never picks them there.
- (Explained by the two points above.) `--test=strike --case=0` fails about 1 in 3 runs ("both targets destroyed": six glide bombs leave the naval port with 450 to 700 of its strength). The version before these changes does the same (2 of 6). Not looked into yet.

**Loadouts** (asked by the owner for the B-1B): all six were already on the deploy page and in the respawn window, but "Land attack" was left out until it was researched. Now it stands there locked and says what it needs (`ld.locked`, `ld.needs`). A plane that exists keeps its loadout.

**Radar range of the AWACS on the maps** (asked by the owner, who sent it to the front because no map showed how far it sees): `faint` and `reach` in `watch.gd` (`g.eye_`). A faint blue circle around every own radar aircraft in the air on every map, a clear one with its kilometres when it is selected, and one at the mouse before it is sent or deployed. `--test=watch` also checks that the circle is what `_spot` finds.

**Saves:** copies of the three saves on this PC (minutes 3, 3 and 110) load and run on for two minutes. None of them has a plane on the ground, so the moved stands are still not checked with an old save.

**Next:** an old save with parked planes, then the version number, `build-exe.bat`, and a match played by hand.

## Paused on 2026-12-30 (branch `cpp`): airbases, new aircraft, bombing from high up, saves

The code for everything below is finished. The owner paused the testing to continue on another PC. **It was done there, see the section above; steps 1 to 3 below are finished, 4 partly.** The version is still 0.34.0 and there is no .exe with this yet (`build-exe.bat` makes one).

**What the owner asked for and what was built**

| Asked | Built | Where |
|---|---|---|
| Supply when all flags are lost | 4 a second (`RESCUE`) until the side holds a flag again, then the usual income. Before: 1.0 a second at 128 units | `tech.income` |
| Shorter landing roll, faster takeoffs | Braking 6.5 m/s² and nearer turn-offs; the next plane lines up while the one before it still rolls | `airops.gd` |
| About 20 fighters at one base, real aircraft on the stands | At least 20 places at every base, 17 to 19 stands and the hangars. Only planes that really exist stand there, no decoration | `BASE_STAND` in `detail_bases.js`, exported as `STAND` |
| Change the unit limit during a match | Settings, "This match" | `tech.resize` |
| Chinook, F-22, SR-71, "do not nerf them" | US only, real strengths. Research: Chinook after the modern UH-60, F-22 after F-35 and F-15EX, SR-71 after F-35 and the radar aircraft | `src/js/birds.js`, `detail_birds.js` |
| Guided bombs from 35,000 to 40,000 ft at Mach .95 to 1.5 | 38,000 ft, or as high as the plane gets with them. Mach .95, and 1.5 when air defence covers the target. Slow planes stay slower: B-2 .7 to .9, H-6K .6 to .75, Su-25 .8 | `bombs.gd` (`g.bmb`), `airway.gd`, `standoff.gd` |
| Holding pattern outside the enemy's radars | Two or more planes with the same target wait for each other, 150 s at most. Planes against radars and the F-15EX go first, the others about 25 s later. Strike plans have the new phases `hold` and `sead` | `holding.gd` (`g.hld`), `strike.gd` |
| F-15 jams missiles flying at allied jets | F-15EX: within 15 km, 40% for each missile, two helpers at most, only against radar missiles | `ecm` in `wings.js`, `war._help` |
| Saves must not replace each other | Every manual save is a new file, every match has one autosave of its own. The list scrolls and has Delete with a second click. Old saves stay in the list | `save.gd`, `hud.gd` |

**Tested:** `rush` cases 0 to 3 and 5 to 7, `bombs` cases 0 to 4, `slots`, `save`: all pass. Last run of `bombs`: every plane of the three countries drops from its height, with and without air defence, and 4 of 4 driving tanks are hit in each country. **Open: the rule for guided weapons is 5 m, but the test only asks for 25 m.** The median distance of a plane's bombs from the aim point was 5 m or less in 17 of 37 runs and 23 m in the worst one. Part of it can be the measurement (a bomb moves up to 15 m in one step of the test, and it may hit the side of a large building); not examined yet. The Tu-22M3 drops at Mach .93 where 1.5 is planned, it flies past once first.

Before the new aircraft, the bombing and the holding were written, these passed: `air`, `bases`, `settings`, `tech`, `tree`, `cargo`, `escort`, `native`, `keys`, `yard`, `command`, `repair`, `strike --case=0..2`.

**Next steps, in this order**

1. `strike --case=0..2` first: `strike.gd` got new phases and has not been tested since. Then the accuracy of the bombs from high up, see "Open" above.
2. Planes and rules around them: `flight`, `air`, `airwar`, `standoff`, `emcon`, `escort`, `convoy`, `aam`, `ways`, `flights`, `raid`, `plan`, `support`, `loads`, `loads2`, `loads3`, `weapons`, `drones`, `spy`, `cargo`, `transport`.
3. Everything else that was touched: `tree`, `tech`, `keys`, `settings`, `command`, `command2`, `yard`, `roster`, `bases`, `repair`, `details`, `shapes`, `hulls`, `gallery --fac=us`, `sandbox`, `limits`, `fast`, `far`, `net`, `two`, `native`, `battle`, `core`, and `warm` alone. Look at the How to play window (F1): its text grew.
4. The owner's save: **not tried yet** with this version. The format did not change (`VER` 3), so it should load. Load a copy, never the original, and look at parked planes: the stands moved.
5. Then the version number, `build-exe.bat`, and a match played by hand. Nobody has played with any of this yet.

**On the other PC:** get the branch `cpp`, then `npm install` and `npm run godot`. `tools/.godot` is not in git; for the C++ library run `node tools/get_cpp.mjs` and `node tools/build_native.mjs`. `godot/data` is in git and up to date, no export is needed. **Saved games are not in git:** copy the `.sav` files by hand from `%APPDATA%\Godot\app_userdata\Steel Front` to the same folder there. On the PC where this was written, the folder `backup-2026-12-30` in it holds a copy of the three saves from before this work.

## Tested on 2026-12-30 (branch `cpp`): sets of defences, strike plans, flights, marks behind a unit

Run from the source on the second PC (RTX 3050), three to six parts at once: `core`, `sets`, `forts --case=0`, `posts`, `strike`, `flights`, `yard`, `plan`, `news --case=9`, `command`, `command2`, `keys`, `settings`, `save`, `tech`, `guide`, `two`, `net` (case 4 with `--secs=300`), `native`, `battle`, `travel --case=0`, `convoy --case=0..4`, `escort`, `air`, `airwar`, `cargo` 1 to 3, `support`, `bases`, `flight`, `repair`, `pilot --case=0`. All pass after these corrections, except `posts --case=0`:

- The game did not load: `_set` in `fort_view.gd` is a name of Godot itself. Now `order_set`.
- Escorts turned back while the planes they protect still queued for the runway, for every escort order, not only strikes (`jet` in `convoy.gd` asks `waits` now).
- Older: planes on the approach dived under the ground when they had to turn round for it (6 of about 80, 3 crashed). They now turn to the side and never dive steeply (`_final` in `airops.gd`). 128 landings at all four airbases: none under the ground, none lost.
- The settings page "Mouse and keys" was too tall with F6 in it, it shrinks now. `sets` counted prices for an army of one unit (test corrected).
- `posts --case=0` ("the enemy builds them too") depends on chance, before this work too: 2 of 4 runs failed now, 1 of 4 on the code of the day before.
- `net --case=2` failed once beside two other pairs of copies (the guest was 38 s behind) and passed alone.

Still open: nobody has played with the new windows by hand; how long `fort_sets.view` takes for one place is not measured; whether a set with too little supply starves the purchase of units is not examined; not tried on an .exe.

## To start a new chat, paste this

> Read CLAUDE.md and docs/HANDOFF.md. We work on the Godot version. Progression and drones are built. Every unit and building has a detailed model, see "Detailed models". A side can use all three arsenals at once. 0.34.0 is finished. Read "Large test round, 2026-12-30" and go on with its next steps, then "Next to build".

## Next to build

- **Route lines** (the owner says theirs are green, which is right: move orders in Commander mode; not approved, ask first): the border on the map picture (255, 214, 70 in `paintMap`) and the route of a single player (`YEL` in `guide.gd`) have almost the same colour. In Commander mode the lines of more than 12 selected units, and of all others, are thin, straight and without a dark edge, they do not show the road (`trace` in `command.gd`).
- **Built on 2026-12-30: shader loading and the research window** (asked by the owner; not in an .exe yet, not tried by the owner yet):
  - **Shaders** (`warm.gd`, `g.wrm`): "Preparing the graphics" at the start draws one of every material behind a cover until nothing new is compiled (RTX 3050: 1.5 s the first time, 0.3 s later). It keeps the materials: a shader whose last material goes away has to be compiled again. It runs again when antialiasing, effects or shadows are changed. Longest picture with empty Godot caches, before / after: first enemy jet 169 / 7 ms, first damaged building 108 / 21 ms, first enemy tank 37 / 7 ms; no shader is compiled in the battle any more (`--test=warm`, alone). Also corrected: `opt.apply` set the shadow softness again at every change in the settings, and Godot then compiles all shaders anew. This may be the single late pictures early in a match, see the next point; not proved on the owner's PC.
  - **Research window** (`tech_view.gd`, `hud.treev`): pages Ground, Air, Sea, Drones, Defences, Strikes, cards in a tree with lines, solid background, needs from other pages on the card, the way to a project marked under the mouse. Opening it: longest picture 20 ms (script 4 ms), before about 30. Test: `tree`.
- **Stutter near the ground and while following a unit, although the counter shows 160 to 190 fps** (reported by the owner on 2026-12-29; Ryzen 9 9900X, RX 9070 XT, 2560 x 1440 at 200 Hz, V-sync on, limit 200, grass low). **Measured on 2026-12-30 on that PC with the owner's saved games. OPEN: the cause of the stutter the owner sees EARLY in a match, with about 30 units allowed, is not found.** What is explained is only large battles: a 200 Hz screen gives 5 ms for a picture and the game needs more there.
  - `--test=stutter` measures it (alone): `--load=save` opens a saved game (only reads it), `--ahead=12` lets it go on for 12 minutes, `--case=0` follows a vehicle, `2` moves the free camera, `--plain` times the untouched main loop, `--fps=`, `--sync=0`, `--grass=`, `--secs=`, `--csv=file` writes the movement of every picture.
  - The owner's save at minute 3: 5.00 ms, even. 12 minutes later (26 and 53 units): 192 fps, 133 of 1,536 pictures over 6 ms. Repeated later the same day: only 15 late, so it is close to the limit and depends on what else the PC does. The same with a limit of 100: all 798 on time. The autosave at minute 110 (85 and 55 units, 249 buildings): about 10 ms, from 7.5 to 21.
  - The time goes into the rules (5.5 to 6 ms in the large save), drawing on the graphics card takes 2 ms. Not guilty: terrain, roads, trees, grass, the follow camera (a vehicle moves the same distance in every picture, the height shakes by 0.4 mm).
  - **Start here next time (owner, 2026-12-30):** it stutters early in the game, with only some 30 units; they play a lot on this PC and do not remember it from before; the only thing they changed is the most units per side, now 256, and they do not believe that this is the cause. The measurements agree: their save played on to minute 24 with 64, 128 and 256 ran the same (26 own units each time, median 5.00 ms, 6 to 25 pictures of 6 to 9 ms). Not examined: single pictures of 20 to 30 ms, one to three in most runs, also early and with few units (the best suspect, nothing in the scripts explained the ones looked at); the .exe itself early in a match; real mouse and keys; other programs and the second screen; FreeSync; what the owner did in those minutes (which camera, which speed).
  - Army size matters only once the armies are full. Full armies, one minute into a new battle, pictures a second without / with the C++ library (`--size=`, one run each): 64 per side 152 / 195, 128 per side 116 / 141, 256 per side 73 / 96.
  - The .exe of 2026-12-29 has **no C++ library**: its tools were not on this PC, the build only printed a warning. Since 2026-12-30 they are in `tools/.godot/cpp`, so the next `build-exe.bat` puts it in. Large save, two runs each: 9.4 ms a picture without, 6.7 with it, 5.8 in a trial .exe. All cases of `native` pass on this PC, also `core`, `collide`, `battle`, `fog`.
  - Not caused by the work on C++: the same new battle (`--size=96`, two runs each, all without the library) takes 9.1 ms a picture in 0.28.0, 9.7 to 10.0 in 0.33.0, 9.4 to 9.6 now; the large save 12.0 in 0.33.0, 9.6 to 11.1 now. No .exe in `dist` on this PC ever had the library.
  - Corrected: the fog picture (`fog.update`) was made in one step twice a second, now spread over 0.4 s. Longest 1% of the rules in the large save: 11.1 -> 9.5 ms; the average is the same.
  - Left: `spotter.update` (about 1.5 ms twice a second), `fog.look` (up to 3 ms, ten buildings a step), and the average. Single pictures of 20 to 30 ms, one or two in a run, are not explained. Not known: whether FreeSync is on.
- **Howitzers fall short near their longest range** (found on 2026-12-27, older than 0.27.0, not corrected): `spd` and `g` do not reach `rng`. At 97% of the range the 2S35 lands 1,300 m short, the 2S3 320 m, the PLZ-05A 290 m, the others less than 30 m (`SIM` lines of `volley --case=2`).
- **Guided howitzer shells at a tank that drives** often land 5 to 9 m off, the rule is 5 m (`weapons --case=7`, "it follows one that drives"): 12 of 36 checks failed on 0.27.0, 7 of 36 on 0.28.0, so it is older. Standing tanks are hit within 5 m. Not examined yet.

Both lists of 2026-12-27 are in 0.29.0, the temples in 0.30.0 and 0.31.0. **In work: two players on a home network**, on the branch `two-player`, see "Plan: two commanders on one network" below: steps 1 to 3 are done and in 0.32.0. On 2026-12-28 the owner connected two devices, that works, but had no second player: how it runs late in a match on two real PCs is still open. After a long match ask for `user://network.txt` of both PCs. Other open ideas:

- **Reservoirs beside the temples:** the barays of Muang Tam (1.1 km, north of it), Sdok Kok Thom (370 m, at the end of the avenue) and Banteay Chhmar (1.6 km, east) are not on the map. A basin is one more line in `pads` and in `water` of `temples.js`, but this water is only drawn: it can be waded through and boats do not know it.

- **Houses in front of other weapons:** only the missile posts shoot over houses. Anti-tank guns, tanks and carriers with TOW or Kornet still hit houses in between; `Map.los` knows only the ground.
- **Research:** one project at the start, one more for each of two research centres, so three at most. The owner first believed it was four and wants to keep it for now.
- **Parts of the rules in C++** (GDExtension): built on 2026-12-28 on the branch `cpp`, which the owner wanted to be separate; not merged into `two-player` yet. 256 per side: 37 to 51 fps at 1x, 23 to 46 at 2x. Results, rules and open points (one crash without explanation): `docs/CPP.md`.
- **Still faster large battles:** what way 1 did not win, and why, is in the section about 0.26.0. Drawing on its own processor (`rendering/driver/threads/thread_model=2`) made a large battle 27.1 → 20.1 ms per picture, but Godot 4.8 crashes with it (`--test=emcon --case=2`, every time) and calls it experimental itself. Try it again with a newer Godot; it needs one line in `project.godot`.
- **Rare misses of guided rockets:** about one run in four of `weapons --case=1` has one ATACMS or GMLRS of 30 that lands 15 to 20 m off (median 1.3 m). 0.25.0 does the same. The owner's rule is 5 m. Perhaps a tree or a house in front of the random place stops it (`col.shot`); not examined yet.

## Where we are

| | Version | State |
|---|---|---|
| **Godot (main)** | 0.34.0, not built as an .exe yet; the newest one is `dist/SteelFront-Godot-0.33.0.exe`, from the branch `two-player` (older ones stay beside it; tags `v0.27.0`, `v0.28.0`) | Playable. All new work goes here |
| Electron | 0.4.0, `dist/SteelFront-0.4.0-portable.exe` | Playable, frozen. Still the source of the shared unit tables and models |

**The owner does not need Electron tests any more (2026-12-25).** Test only the Godot version.

0.34.0: about 160 parts and cases were run on 2026-12-28 from the source, seven at a time, `stepperf` alone. `weapons --case=1`, `alarm --case=2` and `travel --case=5` had waiting times or heights of the old speeds in them, corrected, they pass. `board` as a whole fails as before, its cases pass. `loads2` still depends on chance ("ru a2a destroys a jet": won 83 of 120 times, 74 of 120 on 0.33.0; a missile battery of Red near the place often shoots the plane down). Not run: `perf`, `lateperf` and the long match `net --case=4`.

0.33.0: about 160 parts and cases were run on 2026-12-28 from the source, six at a time, `perf`, `stepperf` and `net --case=4` alone. All pass. `limits`, `keys`, `board --case=2` and `travel` had numbers of the slower planes or old limits in them, corrected; `standoff` showed that planes flew too close to a silent radar and left the map while circling, corrected in the game; `far --case=1` passed when repeated (59 of 60 missiles instead of 60). `news` and `board` fail as a whole and pass case by case. Not run: `grass`, `trees`, `temples` (all but case 17), `lateperf`, `planeperf`, `modelperf`, `calmsim` and the long simulations. `stepperf --size=128`, two runs each: 0.32.1 6.7 and 7.5 ms, 0.33.0 7.8 and 7.0 ms, no difference that can be told from chance. Two players, 40 minutes of battle at 4x with both copies on one PC (170 units): the same on both, 20 to 33 kB a second, host 139 falling to 77 frames a second, guest 200.

0.32.0 (two players on a home network): the whole self-test (193 parts and cases) was run on 2026-12-27 before the last small changes. Two parts then failed now and then because of the test itself, both corrected: `forts` clicked beside the place it meant when the window is drawn smaller, `guide` let an enemy S-400 shoot at its helicopter. After that `forts`, `guide`, `command2`, `keys`, `settings` and `place` pass from the source, `core` and `net` cases 0 to 3 on the .exe (two copies on one PC, not yet two PCs). Long matches (`--case=4`, up to an hour of battle, 244 units): places, health, supply, research and fog stay the same on both PCs, 25 to 56 kB a second. In one of them the guest missed one lost drone: what came and went between two packets was never sent. `net._late` does that now and case 2 tests it; two more hours of battle had no difference, but that rare moment did not come up in them either. The game alone is as fast as before: 5.79 ms a step on the old code, 5.82 on the new, six pairs of `stepperf --size=128`.

Measured on 2026-12-27: air defences cover their neighbours, they never ask where a missile is going. One C-RAM stops 80% of single cruise missiles that pass 1.5 km beside it on the way to a flag 3 km further, 37% at 2.1 km; `pd` 60% at 2 km, `sam` 72% at 6 km. With the carrier's own defence off, one destroyer beside it stopped 16% of eight missiles at once, two 31%. **0.32.1 (asked by the owner):** close-in guns (C-RAM, also those of ships and of the vehicles that have them) now also start on a missile that already flew past to a neighbour, as long as it is in range (`_past` in `shield.gd`; what comes to their own place goes first by `OTHERS` = 2 s). Before, they only did within 500 m. One C-RAM, before and after: first seen 700 m behind it 0% → 45 to 62%; four at once for a flag 1.5 to 3 km behind it 50 to 54% → 63 to 69%; two for the flag and two for its own place 43% and 70% → 72% and 67%, four and four 18% and 43% → 36% and 38%. The missile batteries keep their old rule (2.5 km). Test: `alarm --case=0`.

0.31.0 (six more temples, marks on the maps): 38 parts and cases were run on 2026-12-27 from the source, `temples --case=5`, `perf`, `grass` and `trees` alone: map, bridges, roads, driving, saves, collisions, modes, settings and all cases of `temples`. All pass. `core` and `temples` cases 0, 16 and 17 pass on the .exe. A temple in full view costs 0.2 to 0.7 ms per picture.

0.30.0 (temples): 48 parts and cases were run on 2026-12-27 from the source, six at a time, `temples --case=5`, `grass`, `trees` and `perf` alone: everything about the map, bases, collisions, maps, driving, saves and modes. All pass; `weapons --case=1` when repeated (the rare miss, see "Next to build"). `fast` found no difference, but its limit for how many enemies are seen at all was too high (33 to 87 by chance, in 0.29.0 too), now 20. After the damage setting was added, 20 of these parts were run again and passed (`temples` with case 6). `core` and `temples` cases 0 and 6 pass on the .exe. Not run: weapons, drones, ships and aircraft, which did not change.

0.29.0: 170 parts and cases were run on 2026-12-27 from the source, at most six at once, `perf`, `stepperf`, `grass` and `trees` alone, and `core`, `tech` and `news` (cases 0, 3, 8) on the .exe. All pass except `weapons --case=7` (guided shells at a tank that drives, see "Next to build", older). `lite --case=0` (launch posts of the AI, chance) passed when repeated. `command2` and `loads` found an outdated number or a text that was too long, corrected. Not run: `lateperf`, `calmsim` and the long simulations (`techsim`, `citysim`): the satellite chain and faster columns may change the pace of a match a little. `stepperf`: 4.6 ms a step with 64 units per side.

0.28.0 (shells that land together): 30 parts and cases were run on 2026-12-27 from the source, six at a time: `volley`, `weapons` (all but case 3), `arty`, `arms`, `rockets`, `salvo`, `shield`, `keys`, `settings`, `save`, `battle`, `command`, `command2`, `losses`, `core`, `army`, `fast`, `far --case=0`, `tech`, `city`. All passed, `weapons --case=7` only when repeated, see "Next to build".

0.27.0 (units sorted into groups): only the parts that touch the unit lists or the order of the units were run on 2026-12-27, from the source: `board --case=2`, `army`, `roster`, `riders`, `tech`, `core`, `yard`, `special`, `sandbox`, `command`, `old_ru`. All passed at once.

0.26.0: every part of the self-test was run on 2026-12-27 from the source, 138 and 6 more cases, at most five at once, `perf`, `grass` and `trees` alone. 133 passed at once. `support` and `posts --case=2` asked who sees whom right after making a unit (new units now count from the next step, and the tests sort them in), `weapons --case=5` aimed at a base without buildings (test corrected), `loads2` depends on chance; all four passed when repeated. `board` and `alarm` pass case by case and fail as a whole, in 0.25.0 too. `convoy --case=0` failed in 0.25.0 too, for the same reason as `support`; corrected.

0.25.0: every part of the self-test was run on 2026-12-26 from the source, 141 with all cases, at most six at once, `perf`, `grass` and `trees` alone. 135 passed at once. `fresh` and `drones` found two faults of the drone trucks and `shield` an outdated test, all corrected and passed three times. `loads2` ("ru a2a destroys a jet", about one time in three, since 0.19.2), `lite --case=0` (launch posts of the AI) and `repair` (bombers) depend on chance and passed when repeated.

0.24.0: every part of the self-test was run on 2026-12-26 from the source, 137 with all cases, at most six at once, `perf`, `grass` and `trees` alone. 132 passed at once, the other five when repeated: `weapons --case=4` and `posts --case=1` sometimes stood behind a small rise (`_flat` in `test.gd` now looks for a free view), `support` passed a wrong value to `damage` when the tank had survived (corrected), `lite --case=0`, `guide` and `forts` depend on chance or on the mouse. `travel --case=4` has no checks.

0.23.0: every part of the self-test was run on 2026-12-26 from the source, about 120 with all cases, at most six at once, `perf`, `grass` and `trees` alone. All passed, two of them after a repeat. Those depend on a random piece of ground: `posts --case=1` (machine gun post, its bullets hit a rise in front of the target) fails about every second time, before 0.23.0 as well, and `guide` now and then. `squad --case=3` was a coin toss (the tank reached further than the carrier); it now starts at 1.7 km.

0.22.0: 75 parts of the self-test were run on 2026-12-26 from the source, 72 passed at once. `place` did not wait long enough on a busy computer (check corrected, passes). `posts --case=4` fails about one time in six, on 0.20.0 as well, because it picks a random place. `board` as before. `perf` 16.7 ms. On the .exe `core` and `travel` (cases 0, 3, 6) pass.

0.21.0: 64 parts of the self-test were run on 2026-12-26 from the source, those that failed were corrected and passed again, except `board`: run as a whole it fails three checks (deploy page, respawn page), on 0.20.0 as well, while its cases pass one by one. `core`, `convoy` (case 5), `squad` (case 2), `place`, `supply` and `raid` were also run on the .exe. Frame time as before. In `calmsim` units changed their goal 47 times instead of 23 (about 60 units, 15 minutes): one run each.

0.20.0: all parts of the self-test passed on 2026-12-26 from the source, some after a repeat (tests that depended on the frame rate or on chance were corrected), and `core`, `pilot`, `bridge` (case 1), `posts` (case 1) and `roster` on the .exe. `orders` on the .exe fails now and then: the test inside it leaves Red's S-400 standing, which shoots at the patrol; corrected in the source. Still open: `loads2` fails about one time in three ("ru a2a destroys a jet"), in 0.19.2 as well.

0.15.0: all 45 Godot parts passed on 2026-12-25 (43 together, `grass` and `perf` alone), run from the source. Before that run, `forts` failed half of the time because of a real fault in the AI (see `forts.no_room` below).

0.14.0: 41 of 42 Godot parts passed on 2026-12-25 (from the source, no .exe built yet); `guide` failed once under load (the autopilot helicopter was 37 m from its marker when time ran out) and passed three times when run again. `grass` and `perf` measure milliseconds, so run them alone: `grass` fails when other parts run beside it. Frame time on the second PC (RTX 3050): 16.7 ms median, about 6 ms of it on the graphics card. `repair` fails now and then, because the base defences sometimes shoot down every bomb the test drops; run it again before looking for a bug.

All Godot tests passed on 0.11.0 on 2026-12-25, 29 parts on the packaged .exe, and all 14 Electron parts. In the Electron smoke test, `transport` fails about one time in six ("passengers still in the fight"), also in the committed version, and `defence` fails about half the time, before 0.3.0 as well: it expects at least one of 20 howitzer shells to be intercepted, and often none is. Godot ran at about 145 fps with 64 units per side and 58 fps with 256 (60 before 0.11.0) on the owner's RTX 4070 laptop. The sound of the missile warning has never been checked by ear.

**In the Godot version now**

- The real Thailand–Cambodia border, 542 × 540 km and the sea south of it, 32 flags (three on islands), 5 bases per side, real roads
- Two roles: fight as one unit, or command the army against an AI commander
- Three modes: Capture points, Destroy infrastructure, Missile hunt
- US, Chinese and Russian arsenals, up to 30 unit types each, or all three mixed on one side (the default); transports; C-RAM, CIWS and SAM point defences
- Missile camera with steering, incoming-missile triangle and beeps
- Fog of war with last-seen contacts and local satellite recon
- Progression in Capture points, with Cold War equipment, research, growing unit limits and personal points
- Drones: quadcopters, FPV, fiber FPV, hunters, kamikaze trucks, spy drones, jammers and drone radars
- Aircraft that taxi, take off, land and rearm; radar aircraft (AWACS), aircraft carriers with destroyers as escort (button "Escort", right click on an own ship, or Q as a ship), and transport planes that land or drop vehicles and soldiers by parachute
- Research per country, research centres, loadouts, small radars, modern APCs
- Snipers with a scope, scouts with binoculars, jet kamikaze drones, ballistic missiles that dodge, launchers of Thailand and Cambodia
- Rivers, bridges that can be destroyed, defended and are rebuilt, supply roads; maps that zoom in to 100 m like a satellite picture
- Landing craft, river boats and sea drones; flags on Koh Chang, Koh Kut and Koh Kong island
- City defence and Sandbox
- Ships and bases that defend themselves against several threats at once, and planned missile attacks (F2)
- Target lock (Ctrl), data link, bomb sight and an autopilot that keeps course and height
- Posts against ground forces, watchtowers, and units that go for intruders by themselves
- Orders that stay, guards at captured flags, retiring and upgrading units, a list of new units, and a start where the player chooses the whole army
- Light spy drones that look after themselves, guided howitzer shells, observers who correct artillery, cruise missiles from the ground (0.23.0)
- Low flying that hides from radars, radars that switch off, attacks from far away, cruise missiles for bombers, several drop places for transport planes, a list of all defences (0.24.0)
- Warnings of cruise and ballistic missiles and a message about what they hit, details of enemy units, condition of all defences, limits for each type of defence, a road editor
- Saved games: every manual save is a new file, one autosave for each match (not in Missile hunt)

**Known weak spots**

- The new weapons, tank artillery, wrecks, takeoff and landing, carriers and transport planes were tuned by tests, not by a human player
- Jets on the way home: about half get back (none before 0.12.0). Those that are lost fall to enemy fighters
- AI jets close to the ground climb before they turn (`clear_of` in `game.gd`, also used in `airops.gd`): with realistic wide turns they flew into hills without it
- Jamming only breaks the lock of radar missiles; it does not blind radars. There is no laser guidance
- The new planes are above the triangle target up close (24,000 to 36,000); their shapes come from memory. The wings of the B-1B, Tu-160 and Su-17 swing with the speed; those of the Tu-22M3 do not yet. The satellite only reveals enemies, it does not guide missiles
- Fallen trees and ruined houses come back after loading a save; wrecks do not stop shots; fences and masts are not solid
- A save does not keep missiles, shells and small drones that are in the air
- Sounds are synthesized, not recorded
- AI allies rarely find a launcher in Missile hunt

## Decided by the owner

General: Godot is the main version. No new game modes for now, make the three deeper. Enemies stay hidden unless one of your own units sees them, and drones respect that too. Slow ground travel is fine and the map keeps its full size.

Answers of 2026-12-24:

| # | Question | Decision |
|---|---|---|
| 1 | Modes with progression | Capture points only |
| 2 | Reaching new technology | Spend supply on research, the player chooses what comes first |
| 3 | Early equipment | Older vehicles first, replaced by modern ones later |
| 4 | Match length | Two hours or more, with saving |
| 5 | Units per side | The player's own numbers, from 1 up to about 256, depending on the PC |
| 6 | Carry over between matches | No, every match starts fresh |
| 7 | Better equipment as one unit | Your side unlocks it, and you pay with points you earn yourself |
| 8 | Losing a flag or base | The unit limit drops, technology stays |
| 9 | Who flies FPV drones | The player and the AI |
| 10 | Long-range attack drones | A truck carries and launches them, then drives back to resupply |
| 11 | Stopping drones | Guns plus a jammer vehicle. Drones take damage when hit. Kamikaze drones can be shot down by bullets, missiles, planes and helicopters, but **not** jammed. Added later: radio FPV drones **can** be jammed; fiber FPV drones cannot, and are countered by radar and hunter drones. FPV and hunter drones are not counted as units: an operator flies them, and when one is lost the next one attacks |
| 12 | Spy drones | Several at once in different areas, and several types, from cheap quadcopters to large drones |
| 13 | Better models | Made in code |
| 14 | Order | Progression, then drones, then models |
| 15 | Look of the models | The M1A2 Abrams was approved ("it's nice"): all units in that style |
| 16 | Arsenals | Both countries can use US, Russian and Chinese equipment |
| 17 | Cold War air force | Limited at first, or behind research. Built as both |
| 18 | Tanks as artillery | Yes: when a scout has spotted a unit, a tank can aim at its marker and shoot over hills |
| 19 | Weapons | Every missile and bomb must be recognisable (AIM-9, AIM-120, LRASM, 1,000 lb JDAM, dumb bombs) |
| 20 | Bases | Realistic size; the naval base must touch the water |
| 21 | Research per country (2026-12-25) | Researching a US project does not unlock the Chinese or Russian one. Research centres allow more projects at once |
| 22 | Aircraft | They come out of hangars, taxi and take off from the runway; they never appear in the air. AWACS and aircraft carriers |
| 23 | Loadouts | Jets, bombers and ships: air to air, air to ground, SEAD, mixed |
| 24 | Small radars | Cheap ones that only warn: at a base (up to 8), at a flag (up to 4) and one on a ground vehicle, all researched and bought. They show drones and nearby aircraft and give an alert. They do not take defence places |
| 25 | Transport | Modern APCs next to the trucks, and transport planes that carry tanks and other vehicles between runways |

Answers of 2026-12-25 (0.12.0): build times, about 10 s for soldiers, 30 s for a tank and 60 to 90 s for large planes and ships, with a reserve that replaces losses. Chinese and Russian planes keep their red stars on either side. The owner also works on a second, slightly slower PC (i5-13400F, RTX 3050 with 4 GB): keep an eye on the frame rate.

Air update (0.13.0): the owner asked for realistic missiles: "please dont make the missile turn or motor burn unrealistic" (SM-2: 25 to 35 G at Mach 3.5 is 12 to 14 degrees per second). Keep it that way.

## The air war and rockets (0.13.0; `scripts/airwar.gd`, `arty.gd`, `src/js/wings.js`, `motors.js`; tests `--test=missiles`, `rockets`, `airwar`)

- **Missiles:** launched at 45 m/s plus the speed of the plane, full speed when the motor stops, then drag (thinner air above), gravity and hard turns slow them down. Turn rate = G x 9.81 / speed, less below 80% of full speed. Thrust vectoring and vertical launch turn them quickly while they are still slow. The proximity fuse works 5 m from the hit sphere. Long shots from the ground climb first. `--test=missiles` prints for every missile how many of four hit at 25, 50 and 85% of its range, and against a target that turns away with 7 G.
- **Rocket artillery:** `art.solve` finds elevation and drag so that the rocket lands on the aim point, `art.fly` flies it. Below the range of the lowest elevation it adds drag, like the brake rings on real rockets. Unguided ones get an error (`scatter`, 25 to 100% of it with distance, wider along the line of fire); guided ones correct on the way down. Launchers of Missile hunt use the same, with a longer burn when the city is far.
- **Flame and spin:** the flame is part of the model (`fire` meta, `models.gd`) and goes out with `p.trail`, so it always stops together with the smoke. Rockets that spin in reality turn around their long axis (`SPIN` in `motors.js`, turns a second, slower than real so that the eye can follow).
- **Turning radars:** a model part named `dish` turns (`sync` in `game.gd`: 6 turns a minute on radar aircraft, 13 on ships, 20 on vehicles; base radars 11, not while `out`). One per model. Test: "search radars turn" in `--test=watch`.
- **Artillery sight (B):** works for everything with `art.gun(u, i)`: howitzers, rocket launchers, tanks (HE round), ship guns and cruise missiles. The marker of the map is the target, an enemy right under the crosshair goes first.
- **Planes** turn with their real G (`PLANE_G`, 9 for modern fighters) and lose speed in hard turns; the AI pulls out of a dive in time for its speed and turn rate.
- **Defence of planes:** flares 78% against heat seekers, chaff 40% against radar missiles, jamming once per radar missile at 6 km with the chance `ew` of the plane. Tail guns (`tail`): B-52D, H-6, Tu-16 and Tu-22M3.

## City defence and Sandbox (0.17.0; `scripts/city.gd`, `sandbox.gd`; tests `--test=city`, `sandbox`, `citysim`)

**City defence**, the owner's rules: like Capture points, but the player only defends. Lost flags on the own side can be retaken, enemy land cannot be captured or entered, base defences have no limit while there is supply, and supply comes from mines and factories that cost supply and that the enemy attacks. Our own addition: win by holding out for 30 to 120 minutes (`S.hold`), lose when every city is gone.

- **Cities** are the flags of Blue's own country (`city.mine`), 14 on either side. Flags of the other country are only starting places of Red, neutral ones are out of play: ask `city.ok(P)`. Tickets are not used.
- **The border** is the country in `Map.cell & 7`. Ground units stop at it (`bars`), aircraft may cross 5 km (`AIR`), then the player has 10 seconds and AI jets turn back. Orders and air strikes beyond it are refused; shells, missiles and kamikaze drones may cross. `Map.route(..., ban)` keeps Blue off the enemy's roads.
- **Supply:** `city.income`. A mine costs 45 and earns 0.05 a second, a factory 120 and 0.16 (`make`, `cap` and group `eco` in `detail_forts.js`), both times the factor for the army size. At most 3 mines and 1 factory at a base, 2 and 1 at a city. A damaged one earns nothing. Red bombers, kamikaze trucks and a quarter of its vehicles near by go for them (`raid`, `bomb_target`, `strategic`).
- **Defences** stand within 2 km of a base and 1.2 km of a city (`TOWN`), every kind except research centres, without a limit (`FREE` in `forts.gd`). Red keeps the normal limits.
- **Red** may have 1, 1.3 or 1.6 units for each of Blue's, by difficulty (`RED`). Both limits grow until 60% of the time; Blue's falls with every lost city. Red gathers against one to three cities at a time (`update`, `push`): three quarters of its ground units start at the flag closest to them. Before that it was spread along the whole border and hardly attacked.
- "Full modern army" starts with all research done and with the ready-made base defences; progression is on in either case, because supply and defences need it.

**Sandbox**, the owner's rule: no winner, no limits, any unit of either side anywhere.

- Always seen as commander (the chosen role comes back in the menu). `sand.put` checks the ground only: dry land, deep enough water, inside the battlefield. At most 600 units (`MOST`).
- Units come from the window at the upper right (key I), 1 to 16 at once; defences belong to the nearest base of their side. "Red attacks" switches Red from holding still to fighting (`act`), "See all of Red" turns the fog off (`eye`).
- No reinforcements, no strikes by Red, supply and strikes are free. Saved like other matches.

**Tests of 0.17.0:** all 51 parts pass (3 of them speed tests, run alone). Frame time 16.5 ms on the owner's PC. AI against AI (`citysim`, 30 minutes), Red takes 0 to 3 of the 14 cities; no human has played either mode yet.

## What we agreed on 2026-12-26 after 0.23.0 (0.24.0)

All rules count for both sides. The page "Radars, airlift" of How to play (F1) explains them to the player.

**Radars and what hides from them** (`scripts/emcon.gd`, `g.emc`; test `emcon`, `--case=0..2`)

- **Flying low**: below 1,500 m over the ground a hill hides an aircraft from radars, ships and guns (`emc.view`, asked by `_spot`). Closer than 2.5 km it is seen anyway, from the air hills do not help. The HUD says "Seen by the enemy" or "Not seen".
- **Missiles that lose their radar**: `gr` in `src/js/motors.js` marks those guided from the ground to the end (HAWK, HQ-2, S-75, HQ-16, Tor, HQ-9B, 48N6), `act` those that find the target themselves for the last 9 km (PAC-3, AMRAAM). 2.5 s after the battery is destroyed, switched off, or nobody sees the target, the missile flies straight on.
- **Radars that switch off**: when an anti-radar missile comes, a radar goes silent with 55% (search radars) or 30% (batteries) for 30 to 60 s (`Ent.mute`): blind, its battery does not shoot, the missile mostly misses. Own radars do it by themselves, with a message; the button <Radars may switch off> in the defences window (L) and in the settings keeps them on.

**Stand-off attacks** (`scripts/standoff.gd`, `g.sto`; test `standoff`, `--case=0..4`)

- AI planes and planes of the commander with weapons that reach 11 km or more fire at 92% of the range (LRASM about 55 km), fly past at an angle until the magazine is empty, and turn away. Without missiles they go home and come back; while the next ones load they wait outside. Only where no known air defence covers the target do they go in with bombs.
- **Bombers in planned attacks (F2)**: `wing` and `_lead` in `plan.gd` let them fly to the launch point first and arrive with the ships' missiles. Fighters take part only when they are selected.
- **Cruise missiles against land targets**: JASSM-ER (B-1B, B-2), CJ-20 type (H-6K), Kh-101 (Tu-160), 150 km, loadout `land`, research project `land2`, 3 to 8 per plane. Bombers without it (Cold War ones) do not have them.
- A heavy plane whose target is straight behind it now makes a level turn (`fly` in `game.gd`); the B-1B and Tu-160 used to dive into the ground.

**Destroyers** reach 70 km/h (19.45 m/s): Arleigh Burke, Type 055, Gorshkov. Not realistic, the owner knows.

**Transport planes** (`cargo.gd`; test `cargo3`): see "Transport planes" below for room, loading and several drop places.

**The complete list of defences** (`tools/def_list.mjs`): made from the tables in `src/js` and the constants in `repairs.gd`, `tech.gd`, `forts.gd` and `alarm.gd`; the export stops when it cannot find one of them. It goes into `Map.meta.DEFS` (page "All defences" of How to play, button <Complete list> in the defences window; prices follow the size of the army in a match) and into the README. Never write these numbers by hand.

## Plan: two commanders on one network (steps 1 to 3 done, 0.32.0)

Discussed with the owner on 2026-12-27, started the same day on the branch `two-player`.

**How the network part works** (`net.gd`, window `net_view.gd`)
- Connection: Godot's `ENetConnection`, UDP port 47810, one guest, only addresses of a home network. The guest finds the host with a question to everybody at home on port 47811, or by typing the address. Nothing about the PC or the person is sent. Both must have the same version and the same `meta.json`.
- The host sends one packet every 0.1 s, in order and never lost: new units, places, changed fields, missiles, impacts, deaths, what belongs to the side, messages. The list of messages is at the top of `net.gd`. About 65 kB a second with 180 units and 40 missiles in the air; 0.5 ms a picture on the host, 0.05 ms on the guest.
- The guest builds the same bases from the host's settings and takes over the numbers of the buildings. He shows units 0.15 s late, so they move evenly (94 to 103% of their speed from picture to picture).
- An impact or a death is replayed on the guest with the same functions (`g.kill`, `evt`, `alm`), so his reports, event log and losses come from his own PC and respect his fog of war.
- **Pause** (rule told to the owner, 2026-12-27): both may stop the battle and let it go on, it waits while one of them has the menu or How to play open, only the host changes the speed.
- When the guest leaves, the computer takes over Red and the host can save again. When the host leaves, the guest gets a message and the menu.
- Not possible yet: saving, coming back, steering a unit, steering a missile as guest, other modes.
- Both PCs write `network.txt` in `%APPDATA%\Godot\app_userdata\Steel Front` (a line every 10 s: units, pictures a second, kB, delay).

Tested on 2026-12-27: the whole self-test after step 1 and after step 2, compared with the old code. The rules cost the same (`stepperf --size=128`: about 7 ms per step for the old code, the new code and with `--two`). These parts also fail now and then in the old code or on repeating, mostly because they pick a random place or shoot with spread: `convoy_2`, `news_1`, `news_5`, `weapons_4`, `weapons_7`, `emcon_2`, `lite_0`, `plan`, `loads2`, `special`, and the milliseconds of `temples_5` while other tests run. Repeat them on both versions before blaming a change.

**Decided by the owner:** the two players fight against each other first; both PCs are on the same home network; commander only is fine for the first version. Later the players should be able to choose their role, depending on the mode (for example the defender).

**PCs** (owner, 2026-12-27): one about as fast as the owner's (i7-13620H, RTX 4070 laptop), one with a Ryzen 9 9900X. The faster one should host.

**Still to ask:** Does an AI help each commander? Now each of them has his own Strict, Balanced and Free and his own auto-reinforce.

**Design**
- One PC hosts: it alone runs `step()`. The other one sends orders and draws what it is told. Running the same battle on both PCs would not work: the rules use random numbers in about 300 places and calculations on other processors, so the two would drift apart.
- The guest gets only what its side has spotted, so the fog of war cannot be cheated. Units in view several times a second, buildings, flags, supply, research and the event log when they change.
- The guest is Red (team 1) on the host. **On his own PC the sides are swapped when the data arrives**, so he sees himself as Blue, team 0: every window, map and message works there without changes, and only the host needs to know about two commanders. Send `team`, flag and bridge owners, `side`, the arsenals and every list by team swapped, and entity numbers (`Ent.id`) as the host has them. Supply, research, yard and spotting are kept per side already; the guest takes the place of Red's AI commander.
- The camera that follows missiles needs the projectiles of the own side and those it can see.
- Godot's own ENet is enough. Both need the same version of the game: compare it when joining. Windows asks once about the firewall.

**Steps**
1. **Done.** `hq.gd`: `g.me` is the side whose commander is at work, `as_(1, f)` runs f in Red's place with his own selection, setting, plans and so on. Windows keep team 0, see above. First idea: "Blue is me" becomes a variable: about 125 places outside the tests compare `team` with 0 or 1 or read `spotted[0]`, `sites[0]` or `sup[0]`, most of them in `command.gd`, `game.gd`, `alarm.gd` and `log.gd`. Decide for each one whether it means "my side" or really Blue. Alone it is always 0, so nothing may change. Test: command Red against an AI on one PC.
2. **Done.** `g.hq.ask(name, args)` in every function that gives an order, `g.hq.run(1, order)` carries it out on the host; an order for units of the other side or at an enemy the side does not know is refused. Set `g.hq.send` on the guest. Orders as data (move, attack, build, research, buy defences, strikes) that go through one place, for the own mouse and for the network.
3. **Done.** Host and join in the menu, sending the battle, Capture points with two commanders. Tested with two copies of the game on one PC (`--test=net`); the test on two PCs by the owner is still open.
4. **Next.** Destroy infrastructure, saving, coming back after a lost connection.
5. City defence (defender or attacker) and Missile hunt (hunter or launchers): the AI's side has no controls for a person there yet.
6. Fighting as one unit, and both together against the AI.

**Must not suffer:** the game alone. No network code runs without a second player, old saves keep loading, and the whole self-test of the Godot version runs after steps 1 and 2, because these touch the existing game. `stepperf --both` before and after for the speed.

## Ways around islands and other obstacles (branch `cpp`, after 0.34.0, no new version number yet)

Asked on 2026-12-28: units should find a way around, and a ship with an island in between should take the fastest way. Tests: `--test=ways --case=0..5`.

- **Ships and carriers.** `tools/sea_ways.mjs` (called by the export, also runs alone) writes `data/ways.bin`: every corner of the deep water and which corners see each other, once for destroyers and boats and once for carriers (10 m deep, 200 m around as well), in cells of 250 m: with 500 m the channel north of Koh Chang (9 m deep, for destroyers only) was closed. `nav.sea(a, b, k)` joins the start and the end to them and gets the shortest way; `k = 1` for carriers. All deep water is equally fast, so the shortest way is the fastest. Looking for one takes under 15 ms.
- Before, destroyers had a rough way (on average only .4 % longer, at most 8 %, but around Koh Chang 62 km instead of 52), but **carriers had none**: they steered straight at the goal and looked 1.2 km ahead. Now `ops.sail` follows `nav.next`, and the autopilot (K) steers carriers too.
- `nav.next` turns a little early when the next stretch is free and never goes back for a corner. Escorts take the sea route as soon as land is in between, not only from 5 km on.
- An order onto land or into shallow water goes to the nearest deep water (`nav.anchor`). The line on the maps and in the 3D view shows the real way of ships, also while the battle stands still.
- Carriers used to crawl near their port; now they really sail at 15 m/s. That showed two older mistakes, both corrected in `airops.gd`: planes missed the landing deck, which moves sideways (`side` in `_final`), and planes on the deck slid off it (`_carry`). A carrier without orders also got a new random goal every 35 s; now it gets there first (`cruise`). Destroyers without orders still change their goal that often.
- **Vehicles and soldiers.** The way around water and steep ground right ahead (`drive`) was dead code: `if free: break; turn` on one line, the turn belonged to the `if`. With something in the way across country 34 of 99 vehicles arrived, now 84 of 98. The same mistake was in `ai_ship` and `guard`; ships now use `nav.turn`, which tries both sides.
- **Units far away that froze** (older, since the far steps of 0.26.0): who gets its turn was decided by its place in the list, and when units came and went in every step the place moved along and the turn never came. Now nobody waits longer than three steps (`u.due` in `step`, `--test=ways --case=5`).
- Ships are calculated in every step. Only ground units, planes, helicopters and missiles far away are calculated every third step (`far_off`, `far_shot`).

## Flight plans, lighter fast forward (after 0.34.0, no new version number yet)

Asked on 2026-12-28. Tests: `flights --case=0..5`, `far --case=0..3`; measurements `lateperf`, `stepperf --air` (both alone).

- **Flight plans** (`scripts/flights.gd`, `g.flt`; window `flight_view.gd`, key F5 and a button in Commander mode): the owner's example was Battambang airbase, Pailin, then a flag nearby, or Koh Kong, then Koh Chang. Phases of a flight: `load` (every seat, soldiers with nothing to do within 300 m first, then new ones for supply; when none can be had it fetches idle soldiers within 15 km), `take` (fly, land, let out, wait until the flag is ours), `board`. Guards stay at each flag (0, 2, 4, 8), at the last one everybody. Below half of the seats it loads at a base before it flies on. When all soldiers are lost, or after 7 minutes of fighting, it fetches more, three times for one flag. Up to six flights at once.
- **Orders of a flight** have `trip` (number), `at` (stop) and `lz` (land there and stay on the ground, `airlift` in `transport.gd`). Any other order takes the helicopter out of the flight; one that flies home damaged (`ret`) comes back to it. It exists once for each commander, orders are `trip`, `trip_set`, `trip_stop` in `hq.gd`, the other PC gets `trips`. Saved.
- **Air defence:** Koh Chang lies 11 km from the missile battery at the harbour Laem Ngop, which shoots down every helicopter on the way. The window draws the air defence the side knows (`awy.danger`) and marks such stops red. It does not refuse the flight.
- **Distant planes and helicopters** (`far_air` in `game.gd`) are calculated every third step like vehicles: helicopters from 6 km from the camera, planes from 15 km, with nothing to shoot at and nothing after them. Travel times stay the same within 1%. Saves 0.7 of 11.6 ms per step with 128 units per side.
- **Fast forward** (`_run`, `paces`, `long` in `game.gd`): 4x used to mean four steps for every picture. Now one longer step where the PC is fast enough, up to 0.1 s for the commander and 0.05 s while controlling one unit; projectiles still move in steps of 0.05 s at most. `lateperf`, RTX 3050, 128 per side, 4x: 48 to 53 ms before, 20 ms now (about 20 and 49 pictures a second, really 4x). 256 per side: 109 ms before, 47 ms now (9 and 21 pictures a second), but the battle then runs only 2.1x as fast, before 1.8x: one step takes about 38 ms there, and when a second step would make a picture longer than 45 ms (`HEAVY`) it gives up speed instead. For more at 256 the rules themselves must get faster (C++, see "Next to build"). Quick guns keep their rate of fire with long steps (`each_dt` in `fire`). `--step=.1` runs the parts that use `sim()` with the longest step.
- **Tests on 2026-12-28, from the source, five at a time:** 62 parts and cases with the usual steps and 19 with `--step=.1`. All pass, some after a correction: `settings` (the page of keys was too tall), `wishes --case=3` (it looked at a distant helicopter one step too early). `special` (2 of 5 rifle shots hit) and `lite --case=0` (launch posts of the AI) failed once and passed when repeated. Not run: the rest of the suite, the .exe, and a flight plan of the second player on two real PCs.

- **Data link behind a unit** (asked on 2026-12-30): the follow camera of the commander (`cmd.fol`) drew marks only within 9 km. Now it uses `pil.link` like the player and the missile camera: 25 and 60 km, 40 and 80 km behind an aircraft. Who sees what is unchanged. Test: `news --case=9`.
- **Flights go with who is on board** (asked on 2026-12-30, one soldier is enough for an empty flag): `M.full` in `flights.gd` is off by default, the button changes it. Only helicopters without anybody load at a base first (`loads`, `_need`), and at a flag at least one soldier always flies on (`_keep`). Test: `flights --case=6`.
- **Strike plans** (asked on 2026-12-30; `scripts/strike.gd`, `g.stk`; window `strike_view.gd`, key F6): targets, planes, loadouts and escorts in one window. Phases `make`, `up`, `go`, `hit`, `home`, explained at the top of the file. Planes that stand at a base with the same type and loadout are used first, the others go through `yard.begin` with `stk` and `wing`; `yard.out` hands them over with `stk.join`. Orders have `stk` = number of the strike, any other order takes a plane out. Strikers steer by `stk.steer` and look for no target themselves (`stk.flies`), escorts use `cvy`. Weapons that `sto.pick` offers are dropped by `_drop`, everything else (JDAM, plain bombs) gets an ordinary attack order. Exists once for each commander, orders `sortie` and `sortie_stop`. Saved. Test: `strike --case=0..2`.
- **Sets of defences** (asked on 2026-12-30; `scripts/fort_sets.gd`, `g.fort.sets`; buttons in the window of key L): `SETS` says what belongs to Quick guard and Strong guard, for a flag and for a base, each entry with the types that will do, the best one first. Quick guard includes the launch post of the light spy drone (`dpad`) and, last, a supply depot (`dep`; both asked on 2026-12-30), left out until they are researched. `add` puts them on the waiting list `wait`; `update` finds one place per step in the formation (`LAY`, `ROLE`), builds at once what can be paid and the rest in the order of the list. Guns against vehicles compare up to 12 places, one per step, by `view`: how much of a fan of 100 degrees towards the enemy, up to 1 km, their shells reach past hills, houses and trees (`col.shot`); for missile posts only hills and what stands right in front count, they shoot over houses. The guns themselves still check only hills (`eye`) before they fire. `each` orders a set by itself for every flag that is taken. Test: `sets`.
- **Bridges as places for defences** (corrected on 2026-12-30, the owner reported that Quick guard did not work at a bridge): a road with two carriageways has two entries in `Map.br` a few metres apart. Bridges closer than `TWIN` (60 m) are one place now (`bri.posts`: `ids` its bridges, `also` the names of the others in old saves; ask `bri.post(n)`), 145 places for 189 bridges, and `fort.site_at` takes the nearest bridge. Before, 13 of the 61 bridges held in a test took no set, because everything was counted for the first of the two. `bri.sure` is false for some steps after loading, until it is known whose bridges they are: the waiting list waits for it. All 145 take the set, at 5 of them one or two defences find no room.

## Rocket sight, speed keys, C-RAM (after 0.34.0, no new version number yet)

Asked on 2026-12-28. Tests: `pilot --case=7`, `keys`, `alarm --case=0`; measurement `cramsim --case=0..3`.

- **C-RAM against cruise missiles** (`CRUISE` in `shield.gd`): 1.4 again. The owner: being slow is the weakness of a cruise missile, its strength is that it is fired from outside radars and countermeasures. Do not make up for a real weakness with a balance number. Stopped, one missile / four / eight at once, average of three distances: one C-RAM 99 / 89 / 59% of Tomahawks and 93 / 72 / 43% of JASSM; two C-RAMs 100 / 99 / 94% and 100 / 96 / 82%. The trucks and silos of an AI side together fire at most 6 in one salvo, at one target, then pause for 40 s (`MOST`, `REST` in `cruise.gd`). Ships are not counted in that: each one fires its own 4 and loads for 55 s.
- **Rocket sight** (`scripts/rockets.gd`, `g.rks`, key 5): rockets also carry the movement of the aircraft and fall a little, so they missed the crosshair by 5 to 80 m flying forward and by 60 to 370 m flying sideways. In the sight `solve` works out the launch direction: less than 1 m off the cross, before the spread of the rockets. Ring: spread and explosion. Diamond: where to aim at the locked enemy or the one near the cross (`lead`). Without the sight rockets fly as before, AI pilots too.
- **Keys:** 4 bomb sight (was B), 5 rocket sight, 1, 2, 3 normal, 2x, 4x speed (`cmd.fast`), + and - as before. Now also while the player controls one unit; a new unit always starts at normal speed. Groups of the commander are on 4 to 9. While following a missile 1 to 9 still pick from its list, + and - change the speed there.
- **Cost of the sights:** about 0.45 ms a picture for the bomb sight (also for the circle without it), 0.06 ms for the rocket sight. Both only move the one camera, nothing is drawn twice.

## Subsonic cruise missiles, planes against missiles, fast ways, road width (0.34.0)

Asked on 2026-12-28. Test: `aam --case=0..5`, roads: `roads`.

- **Why the Tomahawk of the silo flew so high:** `_hug` looked far ahead at 2,160 km/h and kept the height of the highest hill on the way, 260 m over the ground in the middle and often 960 m. Now `_skim` looks at the ground 5 times a second and stays at about 90 m (`SKIM`), 96 m in the middle, about 240 m at the highest point of a usual flight; `_dive` starts early enough for its speed. 900 test shots, also behind hills and from close by: all within 0.1 m.
- **Speeds** (`NEWER.fix` in `newer.js`): 250 m/s Tomahawk, CJ-10, CJ-20, Kh-101, silo; 265 Kalibr; 290 JASSM-ER; 305 LRASM; 240 Harpoon. 300 km take about 20 minutes. Supersonic anti-ship missiles are as before.
- **Stealth** (`stl`): JASSM-ER and LRASM .45, Kh-101 .6 of the usual distance for radars and missile batteries, half of that effect for close-in guns. Small radar 7.6 km (30 s), old radar 19.6 km (78 s), new radar 29.7 km (119 s) for a Tomahawk.
- **Balance (taken back on the same day, see "Rocket sight, speed keys, C-RAM"):** slower missiles are longer in the reach of guns, so `CRUISE` in `shield.gd` went from 1.4 to .5. Stopped, one missile and a salvo of four: one C-RAM 85% and 53% of Tomahawks (95% and 50% before), 78% and 38% of JASSM; two C-RAMs 98% and 80%, JASSM 85% and 68%; a missile battery 81% and 63%, JASSM 43% and 40%; both 100% and 87%, JASSM 89% and 52%.
- **Planes against missiles** (`aam.gd`): AIM-120, PL-15 and R-77M (`amm`). AI fighters shoot at cruise missiles, anti-ship missiles and glide bombs that their side sees or their own radar finds (20 km in front x `stl`), keep two missiles for aircraft, and without an order fly up to 40 km towards one, not into known air defence. Chance to destroy it on arrival: .8, .7, .6. Against a missile that comes at the plane: only from in front, the AI tries half of the time, .3. Of 60 such missiles 5 were stopped. The player locks one with Ctrl; the warning says when that is possible.
- **Fast ways:** the AI has climbed for speed since 0.33.0 (`awy.dash`). Now the autopilot (K) too: `hold.fast`, 3.5 km higher with the afterburner, slow again 20 km before the marker. An F-16 flies at 9.5 km and Mach 1.9.
- **Roads of the editor** were always 7 m wide. Now `_wide`: as wide as the widest road they join, 8.5 m when they join none. Also for roads made earlier, nothing is stored.
- **Speed:** the rules cost the same as in 0.33.0: 7.50 ms a step, before 7.48 (`stepperf --size=128`, six runs each in turn). Nothing of `aam.gd` runs while no such missile is in the air, otherwise twice a second.

## What the owner asked for after playing 0.32.1 (0.33.0)

List of 2026-12-28. Test: `wishes --case=0..7`.

- **Light spy drone and NASAMS:** before, 60% of all missiles that reached one failed. Now 30% for missiles with their own radar (`act` in `motors.js`, for example the AMRAAM of NASAMS), 60% for the others (`DUD`, `DUD_ACT`, `dud(w)` in `drones.gd`). Still one missile every 30 s, and only when nothing else is in the air.
- **Real top speeds high up:** table `MACH` in `src/js/flight.js` (`fly.mach`). `free_top(u)` changes the speed the drag is measured with, from the old top speed at the ground to the Mach number at 11 km; `never_over(u)` is the limit in a dive. `Ent.gs` and turns are as before. AI pilots now use the afterburner: `awy.dash(u, left)` on ways over 40 km (3.5 km higher, `HIGHER`), against aircraft further than 20 km, and escorts to keep up. Before they flew with 60% throttle. Measured over 347 km: F-16C Mach 1.98, F-15EX 2.46, Su-35S 2.22, J-20A 1.96, Tu-160M 2.11. The status line, the panel behind a unit and the deploy page show Mach.
- **Planes and silent radars:** a plane with an order against a radar that is switched off used to fly on to 15 km, and at the new speeds even closer. Now it circles at the edge of its missile's reach (`sto.waits`, `sto.reach`, `pick_target`). While circling it turns round before the edge of the map (`sto._free`, `EDGE` = 14 km); outside the map planes fly back at full power instead of climbing slowly.
- **Ships:** the AI helm sailed at 70% power, hence 49 of 70 km/h. Now full speed, 60% in sharp turns. `tr.pace(u)` keeps a ship with escorts at 97% of the slowest one, 85% while one is off station. Around a carrier the limit is its 54 km/h.
- **Artillery stays:** types in `REAR` (`transport.gd`: howitzers, rocket launchers, drone and cruise missile trucks) never choose a flag to take. `rear(u)` says who, `behind(u)` where to: Balanced stays or goes to the nearest own flag or base, Free moves howitzers and rocket launchers up to the own flag next to the enemy. Hold and orders as before. An empty drone truck without an order returns to where it stood.
- **Transport helicopters** wait `LINGER` = 240 s where they let soldiers out (`_linger`, `job.drop`), load them again when the flag is taken and another one lies more than 3 km away, and fly there. Only for a side that a person commands. Without an order those of Blue and of a commander fly only to flags their side does not hold (asked 2026-12-28, less risk of being shot down): `picks(u)` who, `worth(P, t)` which flags (in City defence also own cities under attack), `lift_goal` chooses and keeps one. Taken on the way: the next one; none left: home, waiting there with the soldiers. Orders of the player go anywhere. Red without a commander as before.
- **C-RAM and height:** `harms(p, ...)` in `shield.gd` works out where unguided rockets, shells, bombs and ballistic missiles land (again every second). Nothing of ours within the blast + 40 m (`WIDE`), or too low (`LOW`, seconds before the ground): no shot. Cruise and guided missiles, neighbours and missile batteries as before. Measured: 18 of 20 rockets that would hit are shot down, none that lands 760 m beside on open ground.
- **C-RAM limit** 6 at a base (was 4), 2 at a flag.
- **C-RAM test to watch** (`cram-test.bat`, `cram.gd`, `g.sand.cram`; test `cramshow`): a Sandbox on the same level ground every time, 1 to 6 C-RAMs and four trucks, red launchers 6 km away. Every projectile is counted once: shot down, hit (within its blast), missed, and of these ignored (no gun shot at it). Same rules as a match. Measured with 2 C-RAMs, one attack each: 80 Grad rockets, 20 shot down, 21 hit, 39 missed (26 ignored); 24 guided rockets, 23 shot down; 12 howitzer shells, 9 shot down, none hit.
- **List of missiles** (`shots.gd` = `g.sht`): own missiles in the air, grouped by weapon and place, keys 1 to 9 (again = next of the group), 0 = next page, click in Commander mode. Below it the small map around the missile with a line to its target. `sht.keydown` gets the keys first while a missile is followed.
- **Weapons behind a unit** (`hud.arms`, `w_state`): ammunition, loading time and speed in the panel of the camera behind a unit and in the missile view.
- **Wheel over a window or map** no longer moves the camera: `hud.keep_wheel(n)`; call it for every new window that scrolls.
- **R is no longer "Act freely"**, only the button does it.

## Six more temples and golden marks on the maps (0.31.0)

Asked on 2026-12-27: "add Ta Krabey and the other temples too", and a mark on the map to find them, "it doesn't have to be a base or a flag".

- **Ta Krabey (Ta Kwai)** on its ridge, a single unfinished tower that can be entered. **Ta Muen Tot** (chapel of a hospital, pond) and **Ta Muen** (rest house) beside Ta Muen Thom. **Muang Tam** (four ponds in the shape of an L inside serpents, five brick towers, the middle one fallen). **Sdok Kok Thom** (outer wall, moat in two halves, court with tower and libraries, avenue). **Banteay Chhmar** (870 m of moat, four causeways with gods and demons, 245 x 187 m of galleries with reliefs, towers with faces, Hall of the Dancers, four small temples around it).
- Places, sizes and directions are the outlines of OpenStreetMap; only Banteay Chhmar is straightened by 2 degrees. Models in `src/js/detail_temples_b.js`: `turn` (a part turned by quarters), `pool` (water inside a rim, material kind 3 in `stone.gdshader`), `faces` (tower with four faces), `relief` (gallery).
- Ponds inside walls stop everybody. The moat of Banteay Chhmar lies in lower ground (pads with `dy`) under a sheet of water (`water`, drawn with the river shader, `temple._water`): 0.9 m deep, soldiers and vehicles wade through, boats do not know it. The hill in the height data under this temple is made of tree tops, so its level ground is 8.7 m lower.
- **Golden marks:** `hud._temples` on every map, with names below 250 km; beside a flag that would cover it, and neighbours become one mark until the map is closer. A click takes the temple as the marker (`guide._click`), `guide.put` names places after it, so {K} goes there. The place of the mark is `temple.spot(A)`, the first part in the table.
- New temples go to the end of `TEMPLES`: saves keep the damage by the number of the part.
- Tests: `temples` cases 11 to 16 take pictures of them, 17 checks the marks, 0 walks through them.

## Khmer temples (0.30.0)

Asked on 2026-12-27: model the temples at places like Preah Vihear and Ta Muen Thom, and move a flag that stands on a temple a little away from it. Phanom Rung was added because its flag stood exactly on it.

- **Preah Vihear** on its ridge, 700 m from the long stair in the north to the sanctuary at the cliff: gateway V (the open pavilion of the banknotes), IV, III with its two palaces, II with the hall of pillars and two libraries, galleries, standing hall, fallen tower. The height map has the real ridge (120 m climb), so the temple follows it. **Ta Muen Thom:** main tower, two laterite towers, enclosure, stair towards Cambodia. **Phanom Rung:** 27 m tower, gallery with four gateways, avenue, serpent bridges and stairs to the east.
- Flags: Preah Vihear 170 m west and 400 m north of the old place (153 m from the avenue), Phanom Rung 130 m east and 200 m north. Ta Muen Thom stays, it was 164 m beside the temple already. Saves keep flags by name, so an old save has them at the new place; defences bought at the old place of these two flags stay where they were built.
- Table `src/js/temples.js` (parts, level pads, avenues, places without trees), models `src/js/detail_temples.js` (group `temple` in `detail.json`, walls and floors in `meta.TSOL`), game `scripts/temple.gd` (`world.temple`), stone `scripts/stone.gdshader`. Look at a model without Godot: `node tools/preview_model.mjs temple.pr_main --out=dir`.
- **Damage** (asked on the same day): Settings, page Screen, "Temples: Cannot be damaged / Can be damaged" (`opt.v.temple`, off as standard, may change during a match). `temple.hit` is called by `col.blast` and `col._hurt`. Every part has a plan of 2 m squares; a square that took 900 damage (three tank rounds, two 500 lb bombs) gets a height in `cut`. The shader lowers walls to it and drops what hangs over a passage (`up()` in `detail_temples.js`, UV.y + 8), `_boxes` cuts the walls for collisions the same way and `col.renew` works the tile out again on another thread. Rubble below 1 m stops nobody. Saved with the match, whole again in a new one.
- They are scenery: nobody owns them. Walls stop shells, vehicles and soldiers; doorways are really open, so soldiers walk in and shells fly through. Helicopters of the AI climb over them.
- The ground under a temple is drawn in 4 m pieces instead of 16 m (`world.fine`), or the hill would show through floors and stairs. `_mesh_h` and the grass know that.
- Cost: 0.1 to 0.4 ms per picture with a temple in full view (`temples --case=5`, alone). `temples --case=6` takes pictures of the damage.

## What the owner asked for after playing 0.28.0 (0.29.0)

Two lists of 2026-12-27. Tests: `news --case=0..9`, `drive --case=0..3`.

- **Endless mode** (`g.endless()`, `city.endless()`): "Endless" beside the points of Capture points (`S.pts = 0`) and the hours of City defence (`S.hold = 0`). No tickets; it ends when a side has no flag and no base left.
- **Event log** (`log.gd` = `g.evt`, `log_view.gd` = `hud.evts`, key F4, also on the end screen): missiles with launcher, target and result, losses of both sides, flags, bridges, research. It respects the fog: no unseen launcher, no enemy loss that Blue does not know. At most 800 entries, saved with the match. Write to it with `g.evt.note`.
- **Speed on roads:** vehicles in a group never drove faster than the slowest one drives off the road, because `convoy.gd` left out the quarter that roads give. Measured before: 100% of the time too slow in groups, 0% alone; now 0% in groups, alone, near the camera and with the player at the wheel.
- **Data link on the ground** (`LOW` in `pilot.gd`): it drew far units only when looking from the air. Now 25 km for ground units and ships and 60 km for aircraft from the ground, 40 and 80 km from the air.
- **Anti-tank missile posts shoot over houses** (`_above`, `lift`, `OVER` in `game.gd`): start 14 degrees up, up to 45 m above the line of sight, down on the target. Measured with posts at 9 flags and all three countries (`news --case=7`): flying straight 67 of 213 hit and 146 ended in houses and trees, now 200 hit.
- **Everybody out** (`bail` in `squad.gd`): soldiers leave a truck or carrier 7 s before a guided missile hits, on both sides and also with the player in it. After 4 quiet seconds they get in again (`ord.back` keeps the way of the vehicle), without a vehicle they walk on. From a helicopter or transport plane without flares left (or whose last flares did not help) they jump by parachute, above 25 m and not over water.
- **Satellite recon** needs three projects, shared by the side: `rkt` (space rocket), `sat` (spy satellite), `x` (launch). 390 supply and 13 minutes instead of 85 and 3. A save in which it was finished or running keeps it.
- **Radar aircraft:** E-3 200 km against aircraft and 160 km against ships, KJ-500 190 and 150, A-50U 180 and 150 (before 90 and 70). They never see ground units.
- **Small radar aircraft** (`aew`: E-2D, KJ-600, Yak-44E; `newer.js`): from a carrier or an airbase, about 105 to 130 km, project `aew2`.
- **Glide bombs** (`gbu62`, `ls6w`, `umpk`, loadout "Glide bombs"): the wings open half a second after the drop (`fold`, meta `wings`).
- **Anti-tank gun** (`atgun`, project `atn1`): T8 90 mm, Type 86 and MT-12 100 mm, 4 at a base and 2 at a flag, 2.2 to 2.5 km. A modern tank at 1,500 m takes a minute or more, old tanks and carriers less.
- **Guns of aircraft:** some 30 mm guns were weaker for each round than their calibre (`NEWER.fix`), corrected with the same damage per second. Rounds of 20 mm and more burst, now visibly; 12.7 mm no longer do.
- **Defences load again** after 5 quiet seconds (`CALM` in `cond.gd`). **A click on an own defence** opens its details (`intel.gd`).
- **Bridges** belong to the holder of the nearest flag within 15 km (`HELD`, `_owner` in `bridges.gd`).

## Shells that land together (0.28.0)

Asked for by the owner on 2026-12-27 (`scripts/volley.gd`, `g.vol`, `Ent.vol`; test `volley`). A modern howitzer fires up to 4 shells (`MOST`), the first on a high arc, each later one lower with a weaker charge, and all land in the same moment.

- **How:** any flight time between the low and the high arc has a charge that hits the place (`throw`). Each shell gets the time that is left until the common moment (`next`), so an uneven rate of fire does not matter. `fire(..., tm)` takes this time.
- **How many:** as many as fit between the shortest and the longest flight at the gun's rate of fire: 4 at 3 to 9 km, 2 or 3 near the longest range. The first volley waits only as long as it has to: Paladin at 7 km 30 s, 15 s for a usual shot.
- **Balance:** damage, rate of fire and miss of each shell stay the same (`throw` turns the shake of the gun into the same miss as on the low arc).
- **Who:** both sides, only at what stands still (`still`), only while the gun stands. Guns under orders and by themselves do it once for each target (`AGAIN`), then they fire shell by shell and the crew corrects. Never Cold War howitzers, tanks, ships or guided shells.
- **The player:** one press in the artillery sight fires them all, driving off ends it. Key Z turns it off and on.

## What the owner asked for after playing 0.25.0 (0.26.0)

0.25.0 stays available: git tag `v0.25.0` and `dist/SteelFront-Godot-0.25.0.exe`. Never overwrite either.

**Answers of the owner (2026-12-27):** rocket launchers fire at base buildings only when their side sees them, or on an order. Missiles may engage the light spy drone when it is the only threat, up to 10 to 15 km. Javelin, HJ-12 and Kornet of soldiers reload in 12 s. Research stays as it is. Smaller triangle on every flying rocket. Speed: way 1.

**Nobody fires at what his side has not found** (`fog.target(tm, e)` in `fog.gd`; test `unseen`, `--case=0..1`): `pick_target` checked only units, so launchers, howitzers and ships fired at hidden posts from up to 96 km. Now a defence has to be found, and any other base building has to be in sight (`fog.inview`, kept 8 s). Both sides. Orders always count. Planes, cruise missiles and kamikaze trucks still attack base buildings, whose places everybody knows. A plane with anti-radar missiles finds a radar that transmits within the range of its missile, unless a hill hides it (`_hears`). Losses of enemy defences that Blue never found are not announced.

**The light spy drone gets shot at** (`HEARS`, `FLAK`, `spy_`, `missile` in `drones.gd`; `calm`, `LITE` in `shield.gd`; test `spy`, `--case=0..8`, `--secs=`)

- Guns and anti-aircraft vehicles notice it at 4 km, missile batteries at 10 to 15 km. Guns shoot at it up to 3.5 km. A battery fires one missile at a time, and only when nothing else flies within 30 km. C-RAM keeps half of its magazine for missiles.
- 30 minutes of drones over a position, shot down of those that came: two guns 2 of 3, C-RAM 2 of 4, guns and a Stryker 3 of 8, the same with a drone radar 3 of 3, HAWK 7 of 8, Patriot 9 of 9. Near a missile battery one lives 14 to 73 s, so `lite.gd` now prefers places away from known batteries (`sams`) and does not return at once to where one was lost. FPV and kamikaze drones are as hard to stop as before.
- The player still cannot lock it with Ctrl.

**Losses** (`g.lost(e, by)`, `g.LOST`, `hud.losses`; test `losses`): the end screen and the pause screen show what both sides lost in seven rows (soldiers, vehicles, aircraft, ships, defences, buildings, drones), and "You yourself" below. During the match only the enemy losses Blue has seen. Saves from 0.25.0 start at 0.

**Soldiers on board** (`tr.men`, `wanted`, `squad`, `lack`, `Ent.men`; test `riders`): the deploy page (I) and the respawn window set how many soldiers start in a new truck, APC or transport helicopter, 0 to all seats, remembered per type and saved. Each costs supply when the transport starts; the game says how many got in when supply or the unit limit is too low. Helicopters fetch the same number each time, with 0 they wait at their base. The AI and automatic reinforcements keep 3, 8 and 7. Transport planes have no such choice.

**Reload times** (`rel` in `src/js`): RPGs 10 s, Javelin, HJ-12 and Kornet 12 s, missiles of carriers 20 to 24 s (two on the BTR-82A 36 s), T-90M 25 s, rocket launchers 20 to 46 s, their large missiles 50 to 58 s. Posts at bases, helicopters and the launchers of Thailand and Cambodia are unchanged; the rocket outposts copy their weapon but have their own `rel`.

**Smaller triangles** for rockets of launchers (`alm.salvo(w)`; test `salvo`): 3 on the maps, 3.5 in 3D. Cruise and ballistic missiles and the triangle on a missile that hunts the player are unchanged. The 3D view draws triangles only on enemy rockets, so on own salvos the change shows on the maps.

**Way 1: large battles run faster** (`_sort_big`, `_most`, `_spot`, `drive`, `ground_move`, `sync` in `game.gd`; tests `fast`, `stepperf`)

- Who sees whom: places and the longest possible view of everybody are in packed lists (`pp`, `pr`), and only those who are near enough are asked. Test `fast` compares both ways: exactly the same units are seen.
- Heights: a vehicle asked for the height of the ground up to ten times in each step. Now it remembers the place under it, its slope and the free way ahead (`Ent.at_x`, `nat`, `wa`).
- Without a switch, because nothing can differ: automatic defences are looked up once per unit (`Ent.prot`, `shd.crew`), soldiers look for enemies only in the squares near them.
- **Several processors were measured and left out**, as agreed for parts that win nothing. The packed lists made the search so cheap (250 units in 7 µs) that starting other processors costs more than it saves. Height lookups on 4 to 8 processors were only 2.4 times faster, and too few of them are left: half a millisecond at best.
- **The way back**: settings, page "Speed", "Large battles": "As before" (`fast`). In tests `--slow`; `stepperf --both` switches between the two ways in one battle, which is the only fair comparison, because two battles never run the same.
- Frames per second at 1x / 4x speed on the owner's PC, both versions measured on 2026-12-27, everything modern, 5 minutes into a battle (`lateperf`). Less than the 1.3 to 1.6 times that were estimated for way 1:

| Units per side | 0.25.0 | 0.26.0 |
|---|---|---|
| 64 | 137 / 45 | 159 / 56 |
| 128 | 73 / 20 | 74 / 24 |
| 256 | 37 / 10 | 43 / 12 |

- What is left is spread over many small parts (256 units, 12 ms for a step): vehicles 2.5, missiles and shells 1.0, jets 0.9, moving the models 0.7, automatic defence 0.6, choosing targets 0.5, helicopters 0.5, who sees whom 0.4. A lot more speed needs way 2 or 3: moving whole parts such as missiles or planes to packed lists and other processors, or rewriting the rules in C++ (perhaps 5 times, with a harder build and many new faults).
- `dronesim` and `techsim` give the same picture as 0.25.0: as many tanks lost to FPV drones, a match with progression ends after 60 to 67 minutes in the fast simulation.

## What the owner asked for after 0.24.0 (0.25.0)

**Large battles run faster, and the old way can be switched back on** (`step`, `upd_projs`, `far_off`, `far_shot`, `around` in `game.gd`; test `far`, `--case=0..1`, measurement `lateperf`)

- All rules of the battle run in `step()` on one processor core; only scenery, map pictures and collision tiles use others. With 24 threads that core is full while the computer shows about 5% load, and the graphics card waits for it (2 to 3 ms per frame, whatever the size of the battle). 4x speed does the whole work four times per frame.
- Now every third step only, with the time added up (`Ent.due`, `p.due`): ground units and buildings without a target, further than 3.5 km from the camera, not hit in the last 15 s and not part of a fire mission; guided missiles further than 9 km from the camera and with no enemy in reach (`big`, squares of 5 km). Everything else as before: shells, rockets on an arc, your own unit, whatever attacks you, aircraft.
- Choosing a target looks only through the squares near the unit (`around`), not through everybody.
- **The way back**: settings, Speed, "Units and missiles far away": "Every step" (`few`). In tests `--every`. The 0.24.0 .exe is still in `dist` as well.
- Frames per second at 1x / 4x speed, owner's PC (Ryzen with 24 threads, RX 9070 XT), in a window, everything modern, 5 minutes into a battle:

| Units per side | 0.24.0 | 0.25.0 "Every step" | 0.25.0 |
|---|---|---|---|
| 64 | 93 / 28 | 110 / 37 | 133 / 50 |
| 128 | 50 / 15 | 64 / 18 | 74 / 21 |
| 256 | 30 / 8 | 29 / 8 | 38 / 10 |

- Same results: 36 vehicles need 259 s on average both ways (half within 0.4%, the largest difference 4%), 60 cruise missiles all hit and need 125.6 and 125.5 s.
- Still true: below 20 fps the match runs slower than it should (`dt` is at most 0.05 s), so 4x speed with 256 per side is not 4x. More would need the rules on several cores, a large rebuild.

**Ways through bases and harbours** (`scripts/lanes.gd`, `g.lan`; test `yards`, `--case=0..2`): vehicles on their way to a transport plane used to get stuck behind the buildings. Each airbase and harbour now has a net of 4 m cells with the shortest way around its buildings, and vehicles drive slower in turns between them. All 180 test vehicles reach the plane in 0.9 to 1.0 times the direct way (before: up to 8 times, one never), all 42 leave the harbours within 63 s (136 before). Short trips take the road only when it is no great detour.

**New units wait** at their base or flag for 2 minutes (`Ent.rest`; setting "New units wait at their base or flag", 0 to 5 minutes; test `fresh`), only Blue in Commander mode and not under Strict, where they wait anyway. Any order ends it.

**Loading** (`Ent.back` in `drones.gd`; test `fresh`): only kamikaze drone trucks need a base or depot. An empty one goes to the nearest that works, loads for 60 s and returns to its place, also on hold. An attack order ends there: it stays loaded and waits (for attacks again and again there is the raid list, F3). Rocket launchers (14 to 40 s), howitzers, tanks and cruise missile trucks load where they stand.

**One table of keys** (`scripts/keys.gd`; test `keys`): H lists the keys of the unit you control, one line each, with its weapons by name; F1, "All keys" shows all of them, as one unit and as commander. Keys are bold and yellow everywhere, also in the hints. The old H list lacked Ctrl, L, F2, F3, Shift+K and Shift+P. In Commander mode H means hold, so there the page is under F1.

## What the owner asked for after playing 0.22.0 (0.23.0)

**Faults**

- **Roads near Sisophon and elsewhere** (`tools/road_fixes.mjs`, `src/data/road_fixes.json`; test `roads`). `roads.js` stays generated; the export applies 49 corrections to it (`link`, `cut`, `round`). `node tools/road_fixes.mjs --find` looks for dead ends that face each other and asks OpenStreetMap for the smaller roads between them. Such gaps: 85 before, 7 now, which have no road in OpenStreetMap either (two are the cliff of Preah Vihear). Sisophon: 2.3 km by road in the west (19.7 before), 4.4 km in the east (14.6). `Map._search` also kept a route for every pair of roads whatever the place on the road was, which could send a unit 12 km instead of 6; corrected.
- **Escorting carriers keep their soldiers** (`drive` in `game.gd`; test `weapons --case=0`): a carrier with `ord.esc` never unloads because it is close to its goal, only for a fight or by order.
- **Guided weapons land within 5 m** (`art.exact`, `art.SURE`, `_down`; test `weapons --case=1`, measurement `crzsim`): 54 shots with every guided missile, median 0.1 m, worst 0.3 m. Cruise missiles used to fly into the hill in front of a target: 124 of 150 shots at places behind a hill missed. Now `_dive` works out how steeply they have to come down and they climb in time; 0 of 300 missed (`crzsim --case=0`, anywhere, and `--case=1`, behind a hill).
- **No guided missiles at soldiers** (`sqd.waste`; test `weapons --case=2`): guns and rockets for them. An A-10 kills 7 to 12 of 15 soldiers (0 to 5 before).
- **C-RAM and cruise missiles** (`shield.gd`, `CRUISE`; test `alarm`, measurement `cramsim`): guns hit cruise missiles 1.4 times as well (.5 for a few hours in 0.34.0, then 1.4 again), guns of different buildings do not shoot at the same one, and a gun that a radar warned in time is already turned. One gun stops 90% of single missiles (65 to 77% before) and 43% of a salvo of four (about 30%); two guns about three quarters of a salvo, as before.
- **What hit a flag** (`scripts/alarm.gd`, `g.alm`; test `alarm`, `--case=0..3`): cruise and ballistic missiles are warned of with kind, number, place and seconds left; afterwards a message names the weapon, the place and what was lost, and an orange cross stays on the maps for 5 minutes. First warning of a cruise missile: small radar 7.3 km (12 s), old radar 19.5 km (33 s), new radar 29.5 km (49 s), without a radar 2.3 km (seconds at the old speed, see 0.34.0). Ballistic missiles 56 km (60 s). Ranges against aircraft are unchanged (`alm.REACH` is for missiles only).
- **Satellite pictures** show found enemy defences at flags and bridges as well.

**The orbital strike is gone** for both sides. A save from before loses it; a running project is paid back (`tech.unpack`). The Electron game still has it.

**Light spy drone** (`scripts/lite.gd`, `g.lit`, `src/js/lite.js`; test `lite`, `--case=0..5`)

- ScanEagle, ASN-15, ZALA 421-16E: 30 m/s, sees vehicles 4 km away, 20 minutes in the air, radio, never counted as a unit. Research "Light spy drone" after the quadcopter. Drone teams launch it, and the launch post (`dpad`, key L, 10 supply, one per base, flag or bridge).
- Nobody has to look after it. `_look` lists what matters (what the artillery shoots at first, then enemies seen in the last 10 minutes, then flags), `_think` gives every team or post the best place in reach, never two within 3 km, `_need` sends the drone home before the fuel is gone, and the next one leaves in time to take over (three drones each, `FRAMES`). `_dangers` holds jammers and guns the side knows of and the places where one was lost; they circle outside.
- Measured: a tank 6 km and one 11 km away, seen for 5 seconds by somebody else, were then watched for an hour without a gap (6 and 10 launches).
- It cannot be 40 km away and come back within 20 minutes: that is only how far the radio reaches. By itself it goes where it can stay for 3 minutes, about 14 km from home, further when it can land at another flag. A place the player gives may be 33 km away; from about 16 km on each drone is lost there and the crew needs 2 minutes for the next.
- The player may give it a place: Shift + P (marker or crosshair), button <Spy drone> in Commander mode. The same place again takes it back (`lit.marks`, saved).

**Medium spy drone**: 281 km/h on the way, 218 while it circles (`spy` in `drones.gd`), circle 1,150 m, test `lite --case=0`.

**Defences**

- **Limits** (`cap: [base, flag]` in `src/js/detail_forts.js`; test `limits`, `--case=0..1`): every type has its own, the common one is gone. Gun 6/3, C-RAM 6/2 (since 0.33.0), HAWK class 3/1, NASAMS class 3/2, Patriot class 2/1, THAAD class 1/0, radars 1/1 each, jammer 1/1. Bridges count as flags. City defence has no limits for Blue's air defences. Older saves with more keep them. Ask `fort.cap(S, ty)`, `full_of`, `air(ty)`, `endless(S)`.
- **Radars at flags**: old and new radar may stand there.
- **Condition at a glance** (`scripts/cond.gd`, `g.cnd`; test `glance`): button <Condition> in the defences window lists every base and flag with rounds or missiles left, loading time, health and repair time; bars under the marks on close maps and under the names in the battle.

**Details of an enemy** (`scripts/intel.gd`, `hud.intel`; test `details`): right click, or Alt + right click with units selected or as one unit on the big map. Only what Blue sees; it closes 6 seconds after the enemy is out of sight.

**Marks** (`hud.spot`, `alm.tri`; test `shapes`): a unit is a square, a defence an empty square, a missile a triangle. The triangle on incoming missiles is thinner, and arrows at the edge of the screen are open, so that they do not look like missiles.

**Road editor in the Sandbox** (`scripts/roads.gd`, `g.rfx`; test `roads`): Connect, Delete, Rounder, Take back. The corrections are in `user://road_fixes.json` and count in every mode; `node tools/road_fixes.mjs --take` moves them into the project. A new road over a river gets a bridge. It cannot join a road on a bridge.

**Fire correction** (`scripts/spotter.gd`, `g.spt`, `Ent.cor`; test `weapons --case=6`): `table(o)` is the one place that says who corrects and how well. Shares of the miss that are left: scout, spy drone or quadcopter 50/35/25%, watchtower 60/45/35%, others 75/60/50%. It starts again when the target moves 60 m, the gun 30 m, or nobody sees it. Howitzers at 6 km, median miss of salvo 1, 2, 3: about 200 m without an observer, 108/70/56 m with a scout, 112/77/57 m with a quadcopter. It replaces `scp.aid`.

**Guided shells** (`scripts/extras.gd`, `g.ext`, `src/js/extras.js`; test `weapons --case=7`): Excalibur, GP155, Krasnopol, four for 3 supply, modern howitzers, project `gsh2`. They hit within 5 m, also a tank that drives, and need an enemy the side sees. Nobody makes new ones on board.

**Anti-tank missile for carriers without one** (`g.ext`, `Ent.atm`; test `weapons --case=4`): 2 supply, buttons in the windows O and I and on the deploy screen, known with the project of the missile post (`atg1`). The AI fits it to 35% of its new carriers.

**Missiles against aircraft for attack helicopters** (test `weapons --case=3`): Stinger, TY-90, Igla-V. Right click fires them while an aircraft is locked, otherwise the anti-tank missile (`scp.buttons`).

**Cruise missiles from the ground** (`scripts/cruise.gd`, `g.crz`; test `weapons --case=5`): truck `crz` (11 supply, project `crz2`) and silo `silo` (70 supply, one per base, project `sil1`), 300 km, nothing closer than 8 km. They fire at bases, and at what their side has found and does not drive; the player aims them with F2 or an order. The AI fires at most 6 at once, 40 s apart.

## What the owner asked for after 0.21.0 (0.22.0)

**Cruising height** (`scripts/airway.gd`, `g.awy`; test `travel`, `--case=0..2`)

- Planes used to follow the ground 500 m above it, so height and nose went up and down with every hill. Now they climb to a height above the sea and stay there: 2 to 7 km, `CRUISE` in `src/js/flight.js` (`fly.cru`), at most 55% of their ceiling. Over high mountains `awy.level` goes up once and comes down only when it is worth it. Measured: within about 10 m, the nose moves less than 1 degree.
- They go down late: attack planes and bombers for the attack, transport planes for the drop (320 m), everybody for the landing (`awy.descent`). Bombers still drop from 600 m (`BOMB_H` in `game.gd`).
- `awy.slope` never asks a slow plane to climb: heavy planes got slow and stayed slow. Low down the ground ahead comes first. A plane sees as much ground from high up as before from low down (`_spot`).

**The way around air defence** (test `travel --case=3`)

- Planes and helicopters stay 1.5 km outside the reach of all missiles against aircraft that their side knows (`awy.danger`): buildings once found, vehicles and ships for 90 s after the last sight. With full armies the missile sites every base has from the start count as known. Whoever flies higher than a launcher reaches passes over it. Soldiers' missiles are left out.
- It stops as soon as the unit has a target. A target inside the reach is approached with as much of a bow as possible.
- `Ent.direct` sends a unit straight there: button <Straight on> in Commander mode, key I for the player's autopilot (`awy.straight`). Both sides' AI flies around.
- `awy.route` is A* over the corners around the circles in the way. It replaces the one in `cargo.gd`.

**Points at the start** (test `travel --case=6`): 1,000, 2,000, 3,000, 4,000 or any number from 100 to 20,000, for both sides (`S.pts`, menu row for Capture points only).

**Not done:** rockets that correct towards a moving target. Tried and taken out again, nothing of it is in the code.

## What the owner asked for after playing 0.20.0 (0.21.0)

**Soldiers who fight** (`scripts/squad.gd`, `g.sqd`; test `squad`, `--case=0..5`)

- Before: soldiers opened fire at 70% of the range, 280 m for the rockets of the Cold War, while a tank shoots at 1.6 km. They kept walking past what they could hit. Now they use the full range, stop when a weapon that works is in reach, and go for enemies within 1.3 km by themselves (`ord.hunt`, the interrupted order is in `ord.orig` and comes back). Never against Hold, a plain move order or Strict, except after they had to get out of a vehicle.
- A soldier who stands still and does not fire is seen from 55% of the distance (`STILL`, in `scope.veil`). No missiles at single soldiers.
- Carriers and trucks let their soldiers out when they meet the enemy (`contact`): 1.2 km, or as far as the soldiers' weapons reach. A carrier with a plain move order drives on.
- Modern carriers have an anti-tank missile: Stryker with Javelin (CROWS-J), Type 08 with HJ-73C, BTR with Kornet (in reality that is the BTR-87, not the 82A). The Cold War ones have none.

**Escorts and formations** (`scripts/convoy.gd`, `g.cvy`; test `convoy`, `--case=0..6`)

- `cvy.pair(u, v)` says who may protect whom: fighters any plane or helicopter; destroyers and river boats ships and landing craft; attack helicopters helicopters, vehicles and boats; vehicles vehicles. Order `ord.esc` as before. Ships still use `guard` in `transport.gd`, the others `cvy.near` and `cvy.jet`. An escort goes only for enemies near what it protects (`NEAR`).
- A destroyer whose place is too shallow waits in the nearest deep water (`cvy.deep`). River boats go all the way to the beach.
- The AI sends a fighter with bombers, transport planes and AWACS (`ord.auto`), at most a third of its fighters.
- Ground units that get one order together share `ord.grp`: speed of the slowest, whoever is ahead waits, column on roads, wedge, line or column across country and on arrival. Nobody waits for one who is more than 1.5 km behind or has stood still for 40 seconds.

**Defence window** (`fort_view.gd`; test `place`): satellite picture with houses, trees and base buildings; with a defence chosen, green and red show where it fits, worked out with the same `fort.why` as the click. `fort.aim(e)` says what a defence shoots at: a red line in the window, on the maps and in the 3D view. The number at a place counts air defences only; the tooltip says so.

**Supply** (test `supply`)

- Half the price of everything a side destroys (`PRIZE`), for both sides, and more income (`BASE`, `FLAG` in `tech.gd`). In `techsim` 29 to 31 of 39 projects are done after 60 minutes, 22 before.
- Supply depot (`dep` in `detail_forts.js`, project `dep1`): one at every base, flag and bridge. Loads kamikaze trucks and repairs vehicles and helicopters. Ask `fort.depot(team, u, r)`.
- Defences are repaired in 35% of their build time, starting 15 seconds after the last hit (other buildings 30). Kamikaze trucks load for 60 seconds, like a C-RAM.

**Drone raid** (`raid.gd`, `raid_view.gd`, key F3; test `raid`): a list of targets, one drone each in turn, until the player stops it; trucks load by themselves in between. A yellow circle on the maps shows how far the drones reach.

**Fog of war:** a defence that was seen once stays known (`g.fog.known(e)`, `find`, `look`), also in saves. Use `fog.known`, not `spotted`, for buildings.

**Smaller things:** satellite recon is placed on the big map (M, X, click). Helicopters and all transports drop flares by themselves. The units table shows two speeds, off and on the road; the player's vehicle now also gets the road speed without Shift.

**Ideas that came up:** guided rockets that correct towards a moving target in the last seconds; smoke grenades for carriers and tanks; recorded sounds.

## Soldiers into trucks, APCs and helicopters by order, speeds (0.20.0; `transport.gd`, `command.gd`; test `board`, `--case=0..2`)

Asked by the owner on 2026-12-26: they could not order infantry into a truck.

- **Commander**: right click on an own transport with soldiers selected (`_guard`, `aboard`), G or its button (`load_or_unload`: soldiers find the nearest transport within 5 km, an empty transport picks up soldiers within 2 km), or a click on it on the map of the list of units (`aimed`).
- `tr.call_up(soldiers, transports)` gives the transport a `job` with `seat` and an order with `lift`, the soldiers an order with `board`; `_load` runs four times a second. The transport drives to those more than 120 m away (`NEARBY`), group after group. Another order for the transport ends it (`call_off`). Loaded, its order has `full`: it waits and does not unload, a helicopter hovers.
- As the driver, G loads within 70 m as before and calls soldiers from 250 m.
- Fault corrected: in Strict, a loaded transport without orders let its soldiers out at once, so a new APC was empty.
- **Speed**: panel in the camera behind a unit (`_speed_tag`), in the text of one selected unit, and on the pages for deploying, respawning and research (`army_view.speed`: top speed, on roads for vehicles, with afterburner for jets; it repeats the factors of `drive`, `_player` and `fastest` in `game.gd`).

## The player as a pilot, target lock, data link (0.20.0; `scripts/pilot.gd`, `g.pil`; test `pilot`, `--case=0..6`)

Asked by the owner on 2026-12-25 after playing 0.19.2.

- **Lock**: Ctrl takes the enemy closest to the crosshair that Blue sees (`under`, `take`, `pin`), red box, for every kind of unit. Missiles, guided bombs, rockets and artillery go for it, and a weapon that flies to a point follows it (`_proj.mark`). A click on an enemy on the big map does the same (`guide.foe_at`). The fog of war still holds: a target nobody sees any more is lost.
- **Kamikaze truck and FPV drones**: the target is the lock, then the marker on the map, then the crosshair (`drone_aim`); the HUD names it.
- **Kamikaze drones do not track** (owner, 2026-12-26: they fly to a place chosen before the launch, they have navigation but no radar, and they are for bases and buildings). `px.tpt` is fixed in `launch`; for a moving target `drn.ahead` takes its speed and heading at that moment and the flight time (`eta`, within 1 s), for the player, the commander and the AI. `e.tgt` of such a drone only serves warnings. In a drone truck a click on the big map also picks buildings (`guide.foe_at`); the map shows the lock as a red box and the place as a yellow cross. Test `pilot`, cases 5 and 6.
- The propeller drone dives from 400 m instead of 700 m (`DIVE`): from 3.5 km, 88 instead of 84 of 89 arrive at random places near the flags, the others hit trees or hills; undefended buildings 14 of 14 before and after (`--test=kamsim`, `--dive=700`, `--jet`).
- **Flying**: the lever sets thrust, not speed, so turns and climbs cost speed; the plane banks before it turns; A and D roll. A half circle at full pull costs an F-4 about 280 km/h and an F-16 about the same. AI planes still use `fly` in `game.gd` with the same thrust and drag.
- **Autopilot**: K in the air keeps course and height (or flies to the marker), Shift+K flies home and lands. The old fault "autopilot off and the plane is on the ground" was an `else` bound to the wrong `if` in `airops._manual`.
- **Bomb sight**: line and circle where the bomb lands now, 4 looks through the sight, and with a locked target the bomb drops by itself while the button is held (`release`).
- **Data link** (`link`): own units and everything Blue has spotted, 40 km for ground, 80 km for aircraft, also while the camera follows a missile or drone.
- Guns of planes do twice the damage to armour from above (`STRAFE` in `motors.js`): an F-4 needs two good passes for a T-90M, one for a T-62.

## Rocket artillery falls faster (0.20.0; `tab`, `solve`, `heavy` in `scripts/arty.gd`; test `rockets`)

Rockets were slowed down by far too much air to make them land in time, so short shots floated down. Now a short shot means an earlier end of the motor, never more drag. Impact speeds: Grad about 370 m/s at 19 km (296 before) and 270 at 5 km (113 before), ATACMS 870 at 60 km, Iskander 1130 at 142 km. `sim` and `fly` must treat gravity in the same way, or rockets overshoot.

## Posts against ground forces, watchtower, intruders (0.20.0; `forts.gd`, `watch.gd`, `guard.gd`; test `posts`, `--case=0..4`)

Also asked by the owner. All of it needs research and supply, so it exists only where base defences do (progression, City defence, Sandbox).

- Four new defences for each country (`FORT` in `src/js/detail_forts.js`): machine gun post `mgp` (free of research), missile post `atgm` (TOW 2A, HJ-8E, Kornet; 4 to 5 km), 120 mm mortar pit `mort` (6 to 7 km) and rocket outpost `rkp` (M26, 122 mm, Grad; bases only). They have limits of their own (`cap`) and take no place of an air defence.
- A mortar (`mort` in its weapon) fires a high arc with a charge that fits the distance (`lob` in `game.gd`). `near` = too close to fire. Missiles of the `atgm` post fly a little above the line of sight, or they hit bumps in the ground.
- Watchtower `wtow`: ground radar and camera 26 m up. Vehicles 20 km, soldiers 8 km, aircraft 25 km (`TOWER` in `watch.gd`), with a line of sight, one at each base, flag and bridge. It is there so that the owner does not have to spend unit slots on spy drones.
- Small radar: kamikaze drones 10 km (was 3; the owner asked), and it warns of incoming rockets, shells, bombs and missiles that will come down near it (`_incoming`).
- Jammer: the chance to stop a drone at the edge of 2 km is three times higher; a line in the HUD says what the jammer does right now (`drn.jam_line`). Spy drones still only go blind (owner's rule).
- Intruders (`guard.gd`, `g.grd`): enemy ground units and helicopters that a side sees in its own country or within 9 km of its places get two units each (one for soft targets), the nearest that have no order and can hurt them. `Ent.ord.guard` marks that order. No more than 40% of the army; nobody under Strict; the player's orders always come first. Both sides do it.
- Vehicles could not drive onto many bridges because of the step at the ramp: see `REACH`, `_steep` in `game.gd` and `deck_y` in `map.gd`; test `bridge` drives over all 884 (332 failed before).

## Orders that stay, finding and replacing units, a start without units (0.20.0; `roster.gd` (`g.ros`), `command.gd`, `transport.gd`; tests `orders`, `roster`, measurement `calmsim`)

From the owner's own play: units on Balanced drove back and forth, Hold and Patrol were forgotten, new units could not be found, and nothing could be replaced.

- **Hold (H)** never ends by itself. **Patrol (Y)** keeps the unit in an area around where it is: soldiers 250 m, vehicles 600 m, boats 700 m, helicopters 2.5 km, ships 3 km, jets 9 km. Both last until another order (`ord.keep`, `ord.stay`, `ord.pat`).
- **Move orders** stay in force after arrival under Strict and Balanced. Before, they ended after two minutes and the unit left.
- **Balanced:** a unit without orders either guards the flag it is at (`Ent.post`, up to 3 guards per flag; at most a third of the army at the start, 60% once the flags it took itself are included, and a flag it took always gets one) or goes to another flag and stays with that choice.
- **Retire (Delete twice, or the button):** 60% of the price back near an own base or flag, 30% elsewhere, less when damaged. **Upgrade** swaps a Cold War unit near a base for what the side builds now and costs the difference.
- **Finding units:** new units carry a NEW mark for 45 seconds, a list beside the small map says where each came from and why (bought, auto-reinforce, reserve), Tab jumps from one to the next, and arrows at the edge of the screen point to selected units.
- **Start without units:** menu "Your army at the start: None, I choose it". The supply that army would have cost, plus 20; the battle starts paused with the deploy page open; for the first 10 minutes units are there at once. Auto-reinforce starts off.

## Off-road over the bridges (0.20.0; `scripts/bridges.gd`; test `across`)

A unit that goes straight across country looks for a bridge when a river or the sea is in the way, crosses it and goes on straight. Rivers that still have to be waded through, per 150 random trips: 7 to 2 (2.5 km), 46 to 9 (12 km), 190 to 39 (45 km). Those that are left have no bridge at a sensible distance.

## Escorts in formation (0.19.2; `formation`, `guard`, `pace` in `scripts/transport.gd`; test `formation`)

Asked for by the owner on 2026-12-25. Escorts form a ring around the ship they protect: one sails ahead, two left and right of the bow, three or more evenly around it, 1,200 m from a carrier and 900 m from a destroyer, wider with more than nine. Places are given out again when a ship joins or is lost or the escorted ship has turned by 23 degrees, always so that the ways together are shortest. On station a destroyer holds its place with the engine; ships push each other away below 380 m (600 m from a carrier). A ship steered by the AI slows to 55% for up to 7 minutes while its escorts catch up. Before, there were six fixed places, handed out by number. Tested with 1, 2, 3, 4, 6 and 10 escorts; the full suite passes (`perf` and `maps` aside, see 0.19.0). `guide` and `loads2` failed once each under load and passed four of four repeats.

## Where new ships appear (0.19.1; `ship_free`, `berth_free` in `scripts/airops.gd`; test `ports`)

Suggested by the owner on 2026-12-25. Destroyers used to appear within 300 m of one point without looking at other ships, so several stood inside each other (17 m apart in a measurement). Now both kinds take the free deep place nearest to the port, with open water on the way: destroyers in a circle of 2.5 km, 400 m from every other ship, carriers in 6 km, 700 m apart (`SHIP_ROOM`, `CV_ROOM`). At least 37 of each fit at a port. Landing craft and boats still appear close to the port, they load there. The full suite passes (`perf` and `maps` aside, see 0.19.0); `air` repairs the ports before each carrier and prints a NOTE when one was closed. A port that is out of action or has a closed quay starts no ship; the game says so.

## How aircraft fly (0.19.0; `src/js/flight.js`, `fly` in `scripts/game.gd`; test `flight`)

Asked for by the owner on 2026-12-25: every aircraft with the strengths and weaknesses of the real one, simplified where needed. Before, all planes sped up, climbed and lost speed in turns alike; only top speed and G limit differed.

- **Numbers per plane:** thrust to weight, share without afterburner, G it can hold, corner speed, ceiling, and a sentence each for strong and weak (deploy page, spawn menu, README). Real published figures, rounded; Chinese and new Russian planes are estimates.
- **Rules:** thrust falls with height, drag grows with speed and with the square of the G pulled, climbing costs speed. Pulling as hard as possible all the time ends slow, as in reality. Below 1.3 times the slowest speed the nose comes down instead of climbing on.
- **By themselves:** flaps (more lift and drag when slow), landing gear, air brake (when the throttle asks for much less speed). No keys for them; the owner only asked whether they exist.
- **Measured** (`--test=flight` prints all 36): F-16C holds 21 deg/s, MiG-29SMT 21, Su-35S 21, F-15EX 19, J-20A 16, F-35A and MiG-21bis 15, F-4E 15; climb 203 m/s (F-15EX) to 5 (C-130H); B-52D needs 47 s for a circle.
- **Helicopters:** `acc`, `turn`, `climb`, `side`. The Ka-52 turns and flies sideways best, the Mi-24D is fast but sluggish.
- **AI battles** (`airsim`, 15 minutes, US against Russia and China): jet losses as before, nobody flies into the ground.
- **Tests of 0.19.0:** all 54 parts pass except the frame times of `perf` and `maps` (46.7 ms, the same as the untouched 0.17.0 on that day). "berth for a carrier" in `air` failed 2 times in 14 for a reason not found yet, probably a port quay closed by missiles that lost their target; the test now prints the state of the ports when it happens.

## Automatic defence (0.18.0; `scripts/shield.gd`, `src/js/shield.js`; test `shield`, measurements `shipsim`)

Asked for by the owner on 2026-12-25: ships and bases engage several threats at once, all by themselves, also on the ship the player steers. Ships should be hard to sink, but not unbeatable.

- **Every weapon has its own target.** Close-in guns, machine guns, the main gun and each missile launcher pick separately, the threat that arrives first. Planes and slow drones may wait some seconds (`LATER`), small drones are left to the guns.
- **Magazines.** A close-in gun has 20 to 31 seconds of fire (`secs`, rounds divided by rate of fire), then loads for 60 seconds. It uses it in bursts: 3 seconds on one target leave the rest for the next. The owner insists on this.
- **Machine guns only on ships that really carry them** (owner). Arleigh Burke and Nimitz 25 mm and .50 cal, Gorshkov 14.5 mm, Type 051 twin 37 mm. None on Type 055, Fujian, Kuznetsov, Adams and Kashin. The positions in `who` must match the models.
- **Missiles.** `ch` targets at the same time: 4 for modern destroyers, 1 or 2 for Cold War ones. SM-2, SM-1, SM-6, Volna, ESSM and Kinzhal also hit ships (`surf`), up to 28 km and with half the damage. SM-6 is new on the Arleigh Burke and stops some ballistic missiles (`bal`).
- **Radar ranges did not change** (owner).
- **Hits on 12 destroyers, 9 modern and 3 old** (`shipsim`; the damage is for modern ones, which have 5,000 to 5,400 health): 5 kamikaze drones none, 12 about 1,800, 25 about 8,500 (sunk). Eight sea drones 2,300 to 3,900 (guns against boats weakened a little in 0.19.0, or no swarm got through). Eight anti-ship missiles about 1,000, sixteen about 4,200. Cold War ships are sunk by 12 kamikaze drones, 4 sea drones or 8 missiles.
- A destroyer costs 26 and a carrier 60 supply now (16 and 45 before).
- **Tests of 0.18.0:** all 53 parts pass, except the frame times of `perf` and `maps`: the PC showed only 21 frames a second that day, in the untouched 0.17.0 as well (46.8 ms in both). `bases` with `--shots` takes over 5 minutes, without it 8 seconds. `command`, `guide` and `collide` failed once under load and passed when repeated.

## Planned missile attacks (0.18.0; `scripts/plan.gd`, `plan_view.gd`; test `plan`)

- F2, or "Plan" in Commander mode: choose targets on the map and the number of missiles for each, then Launch. `g.pln.share()` spreads them over the units, `launch()` times them so that all arrive together. Ships, rocket launchers and soldiers and vehicles with guided missiles take part; as one unit, only that unit.
- While there is a list, the units keep these missiles (`keeps`); a launcher waiting for its moment stands still (`held`). Targets nobody sees are never followed.
- **Old fault found on the way:** cruise missiles on long flights flew into hills and passed over their target, because they aimed at a point far away and climbed too late. They now follow the ground (`_hug` in `game.gd`, `_skim` since 0.34.0) and fly straight at the target for the last 2.5 km.

## Drones against ships (0.17.0; `navy.gd`, test `navy2`, measurements `shipsim`)

The owner noticed on 2026-12-25 that drones hit destroyers too easily. Close-in guns and point-defence missiles only looked at missiles, bombs and shells, never at drones; the ship's radar saw a kamikaze drone at 5.4 km; AI ships fired cruise missiles at sea drones; the player's main gun did not lead a moving boat.

- Replaced in 0.18.0 by "Automatic defence"; `SEES` and `nav.gun` stay. In 0.17.0: a ship fights one drone at a time with its guns within 2 km (`GUNS`, `HIT`, `threat`), sees sea drones at 4, small drones at 4.5 and kamikaze drones at 9 km (`SEES`), and the main gun of the player aims ahead of the boat closest to the crosshair (`nav.gun`), not closer than 500 m.
- Hits on a destroyer, before and after: 5 kamikaze drones 39 and 15 of 60, 3 jet drones 31 and 18 of 36, 3 FPV drones 19 and 6 of 36. One sea drone alone 2 of 24, eight at once 13 of 48. Twelve kamikaze drones still damage a modern destroyer badly without sinking it. Cold War destroyers have 40% of that defence (`DECK`).

## Ranges of artillery (asked by the owner on 2026-12-25, not changed)

Tank guns, unguided rockets and the launchers of Thailand and Cambodia are close to their real range. Howitzers (9 to 14 km, real 17 to 40), GMLRS (40, real 70 and more), ATACMS (120, real up to 300), PHL-16 (60, real 280) and Iskander (150, real 500) are cut so that nobody shoots across the map. The AI fires at 70% of the range at most, and only at what its side sees. Suggested, waiting for the owner: GMLRS 70 km and howitzers 18 to 30 km, the long missiles stay cut.

## Boats and islands (0.16.0; `src/js/navy.js`, `detail_sea.js`, `scripts/navy.gd`; tests `--test=navy`, `navy2`)

- **Units.** `lcu` landing craft (`hold` 26: soldier 1, truck 4, tank 8; Cold War version 18), `rboat` river boat, `usv` sea drone (modern only, no tickets). A unit with `draft` is a boat: it sails up rivers and close to a beach. Destroyers and carriers stay in deep water. Boats use `nav.move`, `nav.sail` and `nav.goal`, never the code for ships.
- **The way.** `data/sea.bin` (from the export) has a byte for every 500 m: deep sea, or the land of an island flag. `nav.sea(a, b)` finds the shortest way around coasts (since the branch `cpp` with `data/ways.bin`), also for destroyers and the autopilot (K), which now steers ships and boats. A river is a line that boats follow; most rivers do not reach the sea, so a boat stays on its river.
- **Island flags** exist in Godot only (`ISLES` in `navy.js`; `isl` on the point). `nav.reach(u)` lists the flags a unit can drive to: use it instead of `g.points` for units on the ground. An island gets supplies while its owner has a working port. With progression on they start neutral. A flag on an island needs a beach that opens to the deep sea.
- **Landing.** `nav.call_up` brings units and craft together at the nearest beach, `nav.land` puts them ashore. The AI loads at its port (paid like other units), picks an island and lands there.
- **Sea drones.** Damage 2,800 to 3,100: two sink a destroyer. How ships defend themselves: see "Drones against ships".
- **Commander (`missions.gd`, `howto.gd`; test `command2`).** Follow camera (C), artillery and air strikes by button, off-road (`Ent.off`), the How to play window (F1). New unit types need a name in `SHORT` in `command.gd`.
- **Windows fit every screen:** open them with `hud.fit(box)`; it makes a window smaller when it would not fit.
- **Strict** also holds for kamikaze trucks now: they fired again by themselves after loading.
- **Tests of 0.16.0:** 48 parts, 37 passed in the first full run. It found windows that were too tall, a wrong starting place in a test and the truck above; all parts pass after the fixes. Frame time 16.5 ms on the owner's PC.
- **FPS limit.** Settings, Speed: a slider from 30 to 240 (right end: no limit) and a field for an exact number.

## Rivers, bridges and close maps (0.15.0; `scripts/bridges.gd`, `sat.gd`, `tools/build_rivers.mjs`, `carve_rivers.mjs`; tests `--test=rivers`, `maps`)

- **Data:** OpenStreetMap rivers with more than 60 km of river above them, 12 km within 40 km of a flag (with fewer, most flags had no river on their supply road). 267 rivers, 9,970 km, 189 bridges. Channels are at least 150 m wide because the height grid has a point every 100 m; narrower ones would have gaps. Bases, flags, road junctions and roads along a river stay dry.
- **Water:** each river has its own level that falls downstream, drawn as a sheet that reaches into the banks (`river.gdshader`). Ships stay at sea: the sea is y = 0, rivers lie higher.
- **Bridges:** strength 3,200 and more, 420 s to rebuild after 45 s without a hit. Both sides can break any bridge. The road search adds 4 km for a broken one. Crossing without a bridge: vehicles 1.3 m/s, soldiers 35%.
- **Supply:** the share of a flag falls with the detour from the nearest working base (20 km = nothing). 16 of 26 flags depend on at least one bridge; it takes 1 to 4 to halve a flag. The search runs one part per frame (5 ms).
- **Defences at bridges:** like at a flag (2 places, within 350 m), for bridges on the side's own supply roads (`bri.posts`).
- **Close maps:** below 60 km wide the ground is drawn with the colours of the terrain shader into a small picture per map; models are photographed from above once. Enemies nobody has spotted are never drawn.
- **AI and defences:** a place where nothing fits (steep ground at a bridge near Koh Kong) is left alone for 15 minutes (`forts.no_room`); before, the AI tried that one place for ever and stopped improving the others.
- **Sea (`tools/build_sea.mjs`, `tools/sea.mjs`, `--test=sea`):** 216 km of sea in the south, out to the maritime boundaries of Thailand and Cambodia (Maritime Boundaries Geodatabase; the area both claim is drawn as in that source, not decided by us). The Thai part of the Gulf west of 101.3 E is not on the map. Koh Rong, Koh Rong Samloem, Koh Tang, Poulo Wai and other islands are part of the battlefield; the mainland still ends 100 km from the border. The rows are added in the south and the origin stays, so roads, rivers and saves are unchanged. `Map.hz` is the distance to the northern edge, `Map.hs` to the southern one: use `Map.full`, `Map.mid` and `Map.hold` for map views. `Map.meta.SEA` holds places at sea; the AI uses only the first `SEA_N`, near the front.
- **Open:** flags on islands (the owner asked on 2026-12-25 whether one or two would make the sea useful; suggested: Koh Chang or Koh Kut, Koh Kong island, Koh Rong), river boats, sea drones, ships under bridges (asked by the owner on 2026-12-25); a sandbox mode (the owner asked whether there is one).

## Snipers, scouts, jet drones and local launchers (0.14.0; `scripts/scope.gd`, `src/js/special.js`; tests `--test=special`, `special2`)

- **Scope:** RMB held = first-person view, so the other weapons of these units are on LMB, E and C (`scp.buttons`, `scp.names`). The rifle is zeroed: the bullet lands where the cross points, moving targets still need a lead.
- **Hiding:** `hide` shortens the distance from which a sniper (0.3) or scout (0.45) is spotted, until 5 seconds after a shot (`Ent.loud`). AI snipers stop to shoot within 1 km; in the test they kill a standing rifleman at 700 m within 30 seconds about 8 times out of 12.
- **Scouts:** see 2.5 times further on the ground (`eyes`); within 4.5 km of the target they bring the spread of artillery down to 55%, for both sides and for the player.
- **Jet drones** follow the rules of the kamikaze trucks (guns and missiles stop them, jammers do not). Three per truck.
- **Dodging:** `jink` in G. While an interceptor is within about 4 seconds the missile weaves, above 1.5 km only, and its fins bring it back on course (about 15 m off at the end). Measured with 40 missiles: a THAAD needs 55 interceptors for 38 Iskanders, 47 for 40 ATACMS; a Patriot 97 for 25 Iskanders, 85 for 31 ATACMS.
- **Local launchers:** Thailand DTI-1G and D11A, Cambodia PHL-03 and RM-70, whatever arsenals the sides use. With progression they come with the modern rocket launcher (`mlrs2`) of any country.

## Build times and the reserve (`scripts/yard.gd`, test `--test=yard`)

- Supply is paid when the work starts. `TIME` has the seconds per type. The army at the start, squads and the vehicle the player deploys in are there at once. The AI plays by the same rules.
- The reserve holds 15% of the unit limit, at least 2. A lost unit is replaced at once by the newest one of its type. The deploy page has plus and minus buttons for it; minus gives the supply back.

## Finding the way (`scripts/guide.gd`, test `--test=guide`)

- **Air support** (`support.gd`, key P as one unit): the two nearest free planes or attack helicopters with weapons against ground targets fly to the crosshair. The nearest spotted enemy within 500 m becomes the target, otherwise they search the area. They are real units of the army, so without such aircraft nothing comes. 45 s between calls.
- **Radar and stealth per aircraft.** Others find an F-35 at 40% of the normal distance, a B-2 at 35%, J-20 50%, Su-57 60%, old bombers at 120 to 130%. Own radar: Su-57 32 km, F-35 and J-20 30 km, F-4 20 km, MiG-21 14 km, J-7 12 km. Within 4 km eyes find every plane. The numbers are chosen for the game.
- The F-35A model has a slimmer body and its real size, 15.7 m long (it was 18.8 m).
- M opens a map with a cursor; a click puts the marker, close to a flag or a base it snaps to it. `Map.route` gives the road, drawn on every map. The marker is saved, the autopilot is not.
- K: ground units drive with the same code as the AI (`g.drive`), helicopters fly 110 m above the ground, a passenger sends the vehicle he rides in, planes keep their own autopilot (`airops.gd`). Without a marker K picks the nearest flag to take. WASD takes over, and it gives up after 25 s without moving.
- The compass shows the hull (white triangle), flags, the marker and missiles that track the player. Signs: every flag within 25 km, and the nearest three that can be taken also at the edge of the screen. Both can be turned off in Settings, Screen.

## Grass, palms and trees (`scripts/grass.gd`, `world.gd`, tests `--test=grass` and `trees`)

- Grass is made by the graphics card: patches of 16 m share one mesh, the shader puts every blade on the ground and gives it the colour of the field. A small picture around the camera (`_mask`) keeps it off roads and buildings. It is only for the eye; nobody hides in it.
- Sugar palms stand in rows on the banks between the rice fields, coconut trees near houses and on shores. They can be knocked over like other trees.
- Trees and palms more than about 650 m away use a light model. Where they stand is worked out on another processor core while you travel.

## Hits on ships, and jets going home (test `--test=hulls`, `airsim`)

- Shells, missiles, bombs and blasts hit the real hull of ships and carriers (`g.touches`, `hull_hit`), tested against the light model.
- AI fighters keep two air missiles for the way home, climb to 3,800 m, use the afterburner and flares when chased, and healthy ones turn on the pursuer. AI jets fire one air missile at a time at each other.

## Build order

1. **Progression: built** (0.3.0), see below.
2. **Drones: built** (0.4.0), see below.
3. **Models in code: built** (0.6.0), see below.
4. **Turning wheels and tracks, wrecks, weapon models, tank artillery, real-size bases: built** (0.7.0), see below.
5. **Base damage and repair, AI bombers that bomb bases, collisions: built** (0.8.0), see below.
6. **Settings menu: built** (0.8.0), see below.
7. **Base defences you research, buy and place: built** (0.9.0), see below.
8. **Pause, list of units, deploy page, big map, Mac builds: built** (0.10.0), see below.
9. **Loadouts, research per country, research centres, taxi and takeoff, AWACS, carriers: built** (0.11.0), see "Weapons", "How progression works" and "Takeoff and landing".
10. **Small radars, modern APCs, squares around units, transport planes, finer planes: built** (0.11.0), see "Small radars", "Commanding", "Transport planes" and "Detailed models".
11. **Air update: new planes, realistic missiles, jamming, tail guns, artillery on a marker: built** (0.13.0), see "The air war and rockets".
12. **Snipers, scouts, jet drones, dodging ballistic missiles, launchers of Thailand and Cambodia: built** (0.14.0), see "Snipers, scouts, jet drones and local launchers".
13. **Boats, islands, rivers, How to play: built** (0.15.0 and 0.16.0), see "Boats and islands".
14. **City defence and Sandbox: built** (0.17.0), see "City defence and Sandbox".
15. **Defence against several threats at once, planned missile attacks: built** (0.18.0), see "Automatic defence" and "Planned missile attacks".
16. **Flight performance of every aircraft: built** (0.19.0), see "How aircraft fly". Asked for on 2026-12-25: engine power, climb, speed, turn and energy like the real ones, simplified, each with a clear strength and weakness. The owner also asked whether there are flaps, landing gear, brakes and throttle.
17. **The list of 2026-12-27: built** (0.26.0), see "What the owner asked for after playing 0.25.0".
18. Recorded sounds.

## How progression works

- Each side starts with its 5 bases, the 5 flags closest to them, infantry, transports and anti-aircraft guns. All other flags are neutral.
- **Unit limit:** the starting army depends on the bases still standing, the growth on flags. The full limit takes 15 of the 29 flags.
- **Supply** comes from flags. It pays for reinforcements and for research. AI reinforcements stop at half strength while a research project is waiting for supply.
- **Research** (U): projects belong to one country (`"us:tank2"`); researching a US tank does not unlock the Chinese or Russian one. One at a time with a queue, one more for each research centre (`lab`, at most 2). Costs follow the strength of the weapons, 0.75 to 1.3 times the old price: `node tools/compare_arsenals.mjs` prints the comparison. "Choose for me" hands it to the AI. Every role has a Cold War and a modern version; recon, cruise missiles and the orbital strike are projects too. Units already built stay as they are.
- **Aircraft** all need research. Until a side has modern jets or modern attack helicopters, only one in eight of its units may be an attack helicopter, jet or bomber; transport helicopters do not count (`air_max()` in `tech.gd`). This holds for the AI and for buying in Commander mode.
- **Points** (unit role only): earned by destroying enemies and by standing at a flag when it is taken. Vehicles cost points, infantry is free. Handing a vehicle back with J returns its worth.
- Costs and income scale with the chosen army size, so research takes about the same time with 16 or 256 units.
- What Red has researched is never shown.
- The menu can switch progression off ("Full modern army").

The numbers were tuned with AI against AI (`--test=techsim`), not with a human player. They are in `TREE`, `income()` and `limit()` in `godot/scripts/tech.gd`.

Two complete simulated matches (10 growing to 64 units) lasted 161 and 192 minutes, with all research done after about 140. The first half hour is slow: both sides mostly drive to the neutral flags.

Frame time on the owner's RTX 4070 laptop, full modern armies, median: 5 ms with 64 units per side, 8 ms with 128, 13 ms with 256 (about 79 fps). Commander mode at 4× speed runs the simulation four times per frame, so it will be slower with very large armies; this was not measured.

## All three arsenals on one side

"All" in the menu (`S.fb` / `S.fr` = `"mix"`, the default) gives a side US, Chinese and Russian equipment. A country picker in the deployment, Commander and research screens chooses what the player gets next; the AI picks at random for each unit, and bases take turns. Unit prices and the unit limit are shared by all three; research is done for each country. Every `Ent` keeps its own country in `fac`, also in saved games. Blue and Red can now have the same vehicle: Red's version is then desert tan.

## Level ground under bases

The export writes the level areas under bases, runways and flags to `meta.ZONES`. `Map.height()` and `shaders/terrain.gdshader` both apply them after adding the small terrain bumps, and must stay identical. Before 0.6.0 the bumps stuck through the runways. `--test=bases` checks that every building stands on level ground and takes pictures of all runways and ports. 

## How drones work

Rules in `godot/scripts/drones.gd`, numbers in `src/js/drones.js` (run the export after a change).

| Drone | Launched by | Stopped by |
|---|---|---|
| Recon quadcopter | Infantry, drone team | Jammer, guns, hunters |
| FPV (radio) | Drone team | Jammer, guns, hunters |
| Fiber FPV: slower, shorter range | Drone team | Guns, hunters. Never jammed |
| Hunter: rams other drones | Drone team, drone radar | Jammer, guns |
| Kamikaze, 150 km | Truck with 5, reloads at a base | Guns, missiles, planes, helicopters, hunters. Never jammed |
| Spy drones, medium and large | Airbase, counted as units | Anything that hits aircraft; blind within 4 km of a jammer |

- An operator flies one attack drone at a time. After a loss the next one is ready in 12 s (radio) or 20 s (fiber), until the magazine is empty. Kill the operator and the drone falls.
- Small drones are hard to see. A drone radar finds them within 9 km for its whole side and helps the guns near it. Jammers and radars transmit, so the enemy finds them from 8 km.
- Small drones cannot be locked by missiles. Half of the missiles that reach a kamikaze drone fail.

Balance, measured with `--test=dronesim`: one drone team against one tank for 3 minutes, at all 29 flags.

| Tank protected by | Radio FPV: tank health left | Fiber FPV: tank health left |
|---|---|---|
| Nothing | 51% | 64% |
| Two infantry | 55% | not measured |
| Jammer | 100% | 83% |
| Anti-aircraft vehicle | not measured | 81% |
| Drone radar with hunters | 92% | 89% |
| Radar and anti-aircraft vehicle | not measured | 93% |

Kamikaze drones against a base (0.15.0, 6 runs of 5 bases each, launched from 25 km at the same moment): five propeller drones per base, 3% get through; five jet drones, 28%; one jet drone alone, 10% (3 of 30); eight jet drones, 55% (3 runs on 0.14.0). Without reloading 23%, without failing fuses 24%, both within chance: what counts is how many arrive at once. `--case=k --jet --only --each=5 --noreload --nofail`.

## Detailed models

The owner chose models made in code. `src/js/detail.js` has the helpers and the M1A2, `detail_ground.js` the vehicles, `detail_air.js` aircraft, ships and drones, `detail_misc.js` soldiers and buildings; the export writes `godot/data/detail.bin`, `godot/scripts/models.gd` loads them and `godot/scripts/paint.gdshader` paints them. A unit without an entry in `DETAIL` keeps its simple model.

- Each model is built twice: full detail near the camera, a light version with the same outline beyond that. The distance grows with the size: 90 m for a soldier, 180 m for a tank, up to 2.5 km. The light version also casts the shadow.
- Camouflage, dust and grain come from the shader, so they cost no triangles. Each arsenal has its own camouflage colours in `DETAIL.camo`; Red turns desert tan when both sides use the same arsenal. Blue or red panels show the side.
- M1A2 Abrams: 22,816 triangles close, 1,344 far. The old model had about 150.

Frame time on the owner's RTX 4070 laptop (`--test=modelperf`, tanks parked in front of the camera): 128 detailed tanks add about 2.2 ms, that is 6.4 ms without tanks and 8.7 ms with them. In a full match with 256 units per side, all detailed models together cost about 0.6 ms (`--test=perf --size=256`, add `--simple` for the old ones). The 0.6.0 median there is 15.5 to 17.5 ms (about 60 fps), so the test sometimes misses its 16.7 ms limit (0.7.0: 17.3 and 17.8 ms fighting, 15.7 ms commanding); with 64 units per side it is 6.9 ms, the 144 Hz of the screen.

To check a model in two seconds while drawing it: `node tools/preview_model.mjs us.tank --out=dir`. In the game: `--test=gallery --fac=us --shots=dir` shows every model of a country and fails if one is missing; `--test=look --unit=tank --fac=us` shows one from all sides.

**Planes** (0.11.0, the owner loves them) have cockpits with seats and pilots behind clear canopies, panel lines, markings, hatches, pylons and engine details. `fine:1` on a model turns the panel lines on; they are drawn by `paint.gdshaderinc` and cost no triangles. `canopy.gdshader` draws the glass (paint kind `clear`). `--test=planeperf` parks 40 planes in front of the camera: they add 0.7 to 0.8 ms, about the same as the old models. Run it alone.

## Takeoff and landing (`scripts/airops.gd`, `g.ops`, test `--test=air`)

- Jets, bombers, radar aircraft and transport planes start at a hangar, taxi, wait for the runway and take off. They never appear in the air. `Ent.op` holds the step, `Ent.gnd` is true on the ground, where a plane is a soft target.
- They take two magazines of missiles and bombs along. When these are gone, or below 40% health, AI aircraft fly home, land, are mended and rearmed in 45 seconds and go again. The player flies by hand or presses K for the autopilot, for taxi and takeoff and for landing.
- A closed runway stops both. A side sends no new aircraft to a base with five on the ground.
- **Carriers** (`cv`) launch and land fighters. **Radar aircraft** (`awacs`) see aircraft at 90 km and ships at 70 km. At most two of each per side, fewer with a small unit limit (`ops` limits by `cap`), both need research. Models in `src/js/detail_fleet.js`.
- `--test=airsim` flies AI aircraft without the player.

## Transport planes (`scripts/cargo.gd`, `g.haul`, tests `--test=cargo`, `cargo2`, `cargo3`)

- Unit `cargo`: C-17A, Y-20A and Il-76MD (hold 18, 16, 16), Cold War C-130H, Y-8C and An-12BP (hold 7). Tables and models in `src/js/detail_cargo.js`. Weights are in `WT`: soldier 1, truck or APC 4, anti-air vehicle 5, tank, launcher or howitzer 8. So the modern ones carry two tanks or four carriers, the old ones no tank. Soldiers inside a carrier take no room of their own.
- **Commander:** select vehicles and soldiers, press P (Airlift), click the target. Within 2.3 km of an own airbase the plane lands there, anywhere else it drops them by parachute from 320 m. Vehicles drive to the plane from up to 30 km, soldiers walk from up to 3 km. While it loads, more can be sent to the same plane with P; its text shows the room left (`room`, `space`, `open`).
- **Several places in one flight:** P, Shift + click for each place, the last one without Shift. The load is shared out evenly (`_share`). A vehicle that gets P and one place while the plane still loads has its own (`Ent.spot`, world metres, saved). Places are flown to one after the other (`_stops`).
- **Player:** G as pilot loads, unloads or drops (120 to 3,000 m high, helicopters from 25 m), G again stops; G near a waiting plane boards it, G in the air jumps.
- `Ent.ride` is the plane somebody sits in, `Ent.job` what the plane is doing, `Ent.fall` a parachute drop. All three are saved.
- Planes route around long-range missile sites their side knows about (`route`). The AI fills and flies its own, neutral flags first. A commander's planes wait for orders unless set to act freely.
- Real tanks this heavy are not dropped by parachute; the game allows it on purpose.

## Wheels, tracks and wrecks

- `spinTag` and `linkTag` in `detail.js` mark what turns. The export numbers these parts in the uv and writes their centres to `spin`; `paint_move.gdshader` moves them close to the camera, from `Ent.way`, `turned` and `steer` (`_wheels()` in `game.gd`). The three paint shaders share `paint.gdshaderinc`.
- `scripts/wrecks.gd`: vehicles burn out with rust, dents and holes, tyres burn off the rims, and four in ten tanks lose their turret. Aircraft fall burning and leave a wreck where they crash, ships sink, buildings break off at a jagged height with rubble. A wreck stays 3 minutes, 70 at most. Test: `--test=wrecks`.

## Weapons

- `src/js/detail_weapons.js` has a model for every missile, rocket, bomb and shell (76). Small ones are drawn up to 2.2 times their size, so the missile camera can follow them. The export stops if a weapon has none.
- `src/js/arms.js` holds weapons that only Godot has: AIM-120 and R-77 on C for the F-35 and Su-57, four 1,000 lb GBU-32 instead of two GBU-31, and one anti-ship missile per modern bomber (LRASM, YJ-12, Kh-32). The AI uses those against ships only (`anti`).
- **Launchers:** a rocket launcher parks, raises its tubes to 49 degrees and only then fires, along the tubes. Launchers at bases, the vertical cells of ships and the launchers of Missile hunt also fire the way their tubes point. The export gives the direction of every muzzle (`mz[..][2]`). Test: `--test=arty`.
- **Loadouts** (`scripts/loads.gd`, tables in `src/js/loads.js`): jets, bombers and ships carry "mix" (their own weapon list) or another set. `Ent.kit` is the name, `u.w` holds the weapons, so never read weapons from `u.d.w` or by a fixed slot. A weapon with another number on board is a copy of the table entry, with `key` unchanged. The player's choice is in `g.ld.sel` by unit type; the AI picks by `ODDS`. Same price for all. `arm` weapons lock on radars only (`ld.emits`). `ld.bias` makes a flight prefer the targets it is loaded for. The models under the wings do not change. Tests: `--test=loads`, `loads2` (jets), `loads3` (bombers against ships).
- Guided missiles of jets and ships steer over hills on the way (`_over` in `game.gd`).
- **Tank artillery** (`scripts/arty.gd`): B turns the sight on. Every enemy that your side sees now, 0.7 to 8.5 km away (6 km for Cold War tanks), gets a marker; put the crosshair on it and fire. The round is made from the tank's own gun when the game starts: high explosive, about 60% of the damage, slower to reload, less accurate than a howitzer. AI tanks of both sides do it while they stand still without a direct target. In Commander mode K makes selected tanks carry out attack orders this way. Test: `--test=arty`.

## Commanding (`scripts/command.gd`, `scripts/army_view.gd`, test `--test=army`)

Built in 0.10.0 on the owner's requests.

- **Pause:** `g.still` stops `step()`, but the camera, selecting, orders, buying and strikes go on. Space or the Pause button in Commander mode. Esc still opens the pause screen, which stops everything.
- **List of units** (key O): every unit with its health, what it is doing (`cmd.doing`) and the nearest place (`cmd.place`), filters by type and state, and a map. Click rows, then click the map: a flag comes before the units around it, a seen enemy is attacked. It also works for the allies while playing as one unit; the battle then stands still while the window is open. Under Free such orders end two minutes after arrival.
- **Deploy page** (key I, or the button on the panel): choose a unit on the left, then click one of the green flags or bases (`cmd.starts`). `cmd.buy(type, place)` without a place takes the nearest one to the camera. Units stand in groups (Soldiers, Tanks and transport, ...) here, on the respawn screen and in the list of units: `GROUPS` in `game.gd`, which also sorts `g.ORDER` and `g.ALL`.
- **Lines:** the mouse on a unit shows the road it takes and what it is doing, in the 3D view and on every map; selected units show it all the time. Green is your order, red an attack, yellow a repair, pale blue its own decision. `cmd.dest(u)` never follows an enemy that nobody sees: it uses the last known place or shows nothing.
- **Big map** (key M in Commander mode): everything right of the panel, opens on all your units, with a line and a label ("Tanks > Pailin") for each one that is moving. `hud.draw_map` takes a rectangle of any shape; the span is its width.
- Units carry corner brackets with the name above and the distance below (`marks()` in `hud.gd`), as in the picture the owner put in `images/`: from the player, in Commander mode from the camera. Names never cover each other; the unit at the crosshair or mouse and selected units get theirs first. Only spotted enemies have one.

## Mac

`docs/MAC.md` is the guide for a friend with a Mac, with a prompt for Claude Code. `npm run godot:mac` builds on Windows: two ad-hoc signed apps (Apple chip and Intel, needs `macos.zip` from the export templates in `tools/.godot`) and a source package. On a Mac, `tools/mac.sh` downloads Godot, runs, tests and builds. The apps have never been run on a real Mac; their data passed `core` and `army` with the Windows Godot.

## Base defences (`scripts/forts.gd`, `scripts/fort_view.gd`, data and models `src/js/detail_forts.js`, test `--test=forts`)

Built in 0.9.0, agreed with the owner on 2026-12-25.

- With progression on, bases start with their buildings and a basic radar (25 km) only. "Full modern army", Destroy infrastructure and Missile hunt keep the complete defences and have no window. A game saved before 0.9.0 keeps its complete defences too.
- Key **L** (buttons on the deployment and Commander screens): a close-up map of one base or flag, the list of what can be built, and what stands there. Click to place; click a blue mark to replace it with something better, or to take it down for half its price. "Build for me" spends 20% of the supply income; it is on when fighting as one unit and off for a commander.

| Defence | Supply | Builds in | Research | At a flag | Does |
|---|---|---|---|---|---|
| Anti-aircraft gun `aaa` | 14 | 1:00 | `gun1` | yes | aircraft within about 2.4 km |
| C-RAM / CIWS `ciws` | 26 | 1:15 | `gun2` | yes | also missiles, bombs, rockets |
| HAWK / HQ-2 / S-75 `msl` | 24 | 1:30 | `msl1` | yes | aircraft within 24 km |
| NASAMS / HQ-16 / Tor `pd` | 30 | 1:30 | `msl2` | yes | aircraft and missiles within 7 km |
| Patriot / HQ-9B / S-400 `sam` | 55 | 2:00 | `bat2` | yes | aircraft within 40 km, missiles within 14 km |
| THAAD / HQ-19 / S-500 `abm` | 70 | 2:30 | `abm2` | no | ballistic missiles only |
| Old radar `rdo` | 14 | 1:00 | none | yes | aircraft within 30 km, cruise missiles 20 km |
| New radar `rdn` | 28 | 1:30 | `rad2` | yes | aircraft within 60 km, cruise missiles 30 km, drones 9 km |
| Jammer station `jmst` | 22 | 1:15 | `jms2` | yes | radio drones fail within 2 km |
| Small radar `rds` | 5 | 0:30 | `rds2` | yes | only warns |
| Cruise missile silo `silo` | 70 | 3:00 | `sil1` | no | four cruise missiles, 300 km |
| Drone post `dpad` | 10 | 0:40 | `lite` | yes | its light spy drone watches the area by itself |
| Research centre `lab` | 110 | 3:00 | none | no | one more research project at the same time, at most 2 |

- Prices grow with the army size (times 0.4 to 1.5). `rad2` also gives the radar stations of all bases their full 60 km. Replacing costs the new price less half the old one, and the old one works until the new one is ready.
- Limits: each type has its own (0.23.0, `cap` in `src/js/detail_forts.js`), counted within 2 km of a base and 350 m of a flag. A flag taken by the enemy takes its defences with it. The place must be dry, level, off roads and runways and clear of buildings; trees are cut down.
- They are damaged and repaired like other buildings, but never count as units, objectives or tickets (`e.built`, `e.aux`). Defences at flags stand in `fort.posts`, not in `g.sites`: use `fort.places(team)` to find all of them.
- The AI plans one defence at a time and saves up for it, near the enemy and at bases that were hit first. In two simulated matches (64 per side, 70 minutes) each side built 20 to 28, research and army growth kept their normal pace, and neither side lost a base.

## Small radars (`scripts/watch.gd`, test `--test=watch`)

Asked for by the owner: cheap, small, and only there to see what is coming.

- Fitted on a mast at a base or flag (window L), on any ground vehicle (button on the deploy page, or "Radar" for selected units in the unit list; 1 supply or point) and part of every C-RAM. Research `rds2`, after the recon quadcopter.
- Find drones within 3 km and aircraft within 8 km, warn with a beep, the direction and the distance, once per quiet spell of 45 s, and help guns and infantry nearby to hit drones. They never shoot. The AI fits about a third of its vehicles and builds masts too.
- The place on the roof comes from `roof()` in the export (`rp` in detail.json).
- Modern APCs (Stryker, Type 08, BTR-82A; type `apc`, research `apc2`): 8 soldiers, bought with a full squad.

## Collisions (`scripts/collide.gd`, tests `--test=collide` and `collsim`)

- Houses, trees, palms, base buildings and wrecks stop vehicles, soldiers, aircraft and ships. Tanks knock trees over and push wrecks away; a house falls after 650 damage (two tank rounds) and leaves rubble. Shots stop at walls. Helicopters may land on roofs.
- `world.scenery(tile)` places the scenery for the picture and for the collisions alike, seeded per 500 m tile, so an AI unit far from the camera meets the same house. Tiles are worked out on other threads. The boxes of base buildings are `BOX` in `meta.json`, cut out of the detailed models by `solids()` in the export.
- An AI unit that pushes against something for 14 s is let through for 5 s, so nobody stays stuck. In simulated matches ground units stood still about as often as before.
- Cost: about 0.7 ms per frame with 256 units per side.

## Walking soldiers

The legs are tagged in `detail_misc.js` (`legTag` in `detail.js`) and swing in `paint.gdshaderinc`, like wheels; `_legs` in `game.gd` gives the distance walked and the size of the stride. Only the detailed model walks, the light one far away does not.

## Settings (`scripts/settings.gd`, test `--test=settings`)

- Button in the main menu and the pause screen: graphics (four quality levels and every part by itself), sound, mouse and keys. Kept in `user://settings.cfg`; tests use their own file and the standard values. "High" is exactly the look before there were settings.
- A PC without a separate graphics card starts on Low the first time. Graphics card time on the owner's RTX 4070 laptop with 64 units per side (`--test=perf --quality=low`): Low about 1.0 ms, High 2.1, Ultra 2.7 to 5.4. On the second PC (RTX 3050, 0.12.0 with grass and palms): Low 1.7 ms, Medium 4.3, High 6.2, about 140 fps on all three because the processor needs about 7 ms. The processor of the laptop needs about 5 ms at every level, so on a PC with a slow processor fewer units help more than lower graphics.
- Keys: the code always asks for the standard key; `opt.phys()` / `opt.logic()` translate and `opt.t("{T} next")` writes the chosen key into a text. A key that is already used swaps places. Mouse buttons, digits, Esc, Enter, F11, + - and [ ] are fixed.
- Windows keeps settings and saves in `%APPDATA%\Godot\app_userdata\Steel Front`.

## Bases and how a match ends

- Capture points: 2,000 tickets each. The side with fewer flags loses them steadily; a lost unit costs 1, a lost building 15. Destroy infrastructure: all main buildings of one side. Missile hunt: all launchers, or three cities lost.
- A side can only get jets, bombers, attack helicopters and spy drones while it has an airbase, ships while it has a port, and tanks, artillery and other vehicles while it has a depot. Each side has two airbases. Aircraft already flying stay. A destroyed building is lost for the match (with progression on, a destroyed defence can be bought again); a damaged one is repaired, see below.
- **Real-size bases** (`src/js/detail_bases.js`): the four airbases have a 2,700 m runway, taxiways, aprons, shelters and support buildings inside a 3 km fence; both naval bases have a 580 m quay, two 240 m piers in 12 m of water and breakwaters. `BASES`, `PLACE`, `GROUND` and `FENCED` in `tools/export_godot.mjs` set where they stand, level the ground, dredge the harbour and build a road to each gate. The Electron game keeps its small bases. `--test=bases` checks them (`--fac=us,cn --base=Ubon --views=whole`). The 2D map does not draw them.
- Saved games from before 0.7.0 load, but units that stood at one of these six bases appear at its old place (not tested).
- A bomb anywhere on the paved area of an airbase or port damages it, at 25% away from the buildings (`RUNWAY` and `off_base()` in `game.gd`, areas in `BASE_FOOT`). Craters close a runway; destroying the base takes hits on its buildings.

### Damage and repair (`scripts/repairs.gd`, test `--test=repair`)

- Every hit on a building is remembered where it landed. It shows as a hole with soot (`hurt.gdshader`, at most 24 per building), smokes, and disappears when it is mended. Heavy weapons (12 m splash or more) leave craters in the ground for 10 minutes; those on a runway or quay stay until they are filled.
- **Out of action** below 50% health, working again from 65%: a depot sends no vehicles, an airbase no aircraft, a port no ships; a radar sees no further than any building; SAM, CIWS and other defences stop firing; nothing is repaired or reloaded there. Units only start from a base whose own building works.
- **Runway closed** by 3 craters, open again when 1 is left. Jets, bombers and spy drones cannot start; helicopters can. **Quay closed** by 4 craters, open again at 2: no ships and no salvo from the port.
- **Repair** starts 45 s after the last hit and mends one hit at a time, runway first: 75 s for a 2,000 lb crater, 10 minutes for a building that was almost gone. Without a working headquarters at a base that has one, it takes twice as long. New hits stop the work, so keeping a runway closed takes repeated attacks.
- The deployment and Commander screens give the reason and the time left; the maps cross out buildings that do not work. The missile camera says "runway closed".
- AI bombers now find targets themselves (`bomb_target()`): airbases first, then ports and depots, spotted armour close by. Before 0.8.0 they never dropped a bomb. Measured with `--test=techsim --modern` (64 per side, 24 minutes, two matches): one lost no building, the other five.
- Saves keep all hits and craters on runways.
