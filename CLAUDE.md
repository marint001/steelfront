# Steel Front: project handoff for Claude Code

Single-player 3D military sandbox, inspired by sandbox war games like Neo Warfare X but fully original. The player fights as Blue Force, alone or with AI allies, against a Red Force AI. Each side uses a US, Chinese or Russian arsenal. The player fights as one unit or commands the whole army (Commander mode). It ships as a native desktop app (Windows .exe) built with Electron around a Three.js game.

**Start here:** `docs/HANDOFF.md` has the current state, the owner's decisions, how progression works, and the build order (open ideas: "Next to build" at its top).

## Goals from the owner (keep these in mind)

- A desktop game that runs on the owner's PC as an .exe. Not a browser game.
- Single player: "me vs AI" or "me + AI allies vs AI".
- Modes: capture points, destroy enemy infrastructure, and in Godot only missile hunt, city defence and sandbox (0.17.0; rules in `docs/HANDOFF.md`).
- Capture points has progression (Godot only): Cold War equipment and a small army first, research the player chooses, matches of two hours or more with saving. Built in 0.3.0.
- Drones (Godot only, built in 0.4.0): quadcopters to large spy drones, radio and fiber FPV, hunters, kamikaze drones from a truck, jammer and drone radar. Jammers never stop fiber or kamikaze drones. Kamikaze drones never track a target: the place is fixed at the launch, for a moving target where it will be (`drn.ahead`). Drones flown by an operator are not counted as units. Rules and balance in `docs/HANDOFF.md`.
- US, Chinese and Russian arsenals: ground, transports, air defense, air force, navy, space, missiles, bombs, artillery. Keep unit and weapon data table-driven.
- Point defences (C-RAM, CIWS, SAMs) protect bases but are never counted as units or objectives. With progression on, bases start without them and the player researches, buys and places them (Godot only, built in 0.9.0).
- The owner loves following missiles, bombs and shells with the camera to see whether they hit.
- Bases also need defences against ground forces (asked 2026-12-25, built in 0.20.0): machine gun post, anti-tank missile post, mortar pit, rocket outpost without a truck, and a watchtower that sees ground units and aircraft far away and is not counted as a unit, because the map is big and the army small.
- Units must not wander about without a reason: they guard the base they took or go to another one, and they keep Hold and Patrol. Enemies that anybody (also a spy drone) sees inside our lines must be answered.
- Planes should fly like in Ace Combat 7 or War Thunder: a turn costs speed.
- Commander mode: the owner commands one side in real time, an AI commands the other, and the owner's units may also decide for themselves.
- Slow ground travel is fine for the owner; do not shrink distances.
- **The Godot 4 version in `godot/` is the main one** (the owner prefers it). New modes and features go there; the Electron game stays as the source of the shared tables and models.
- Fog of war: never show an enemy unit that Blue has not spotted (`spotted[0]`), in any view, list or message.
- Big map: the entire Thailand–Cambodia border with 100 km on each side, real geography, fought over as one map (no sectors). The owner explicitly wants this full scale.
- Own defences keep refilling free: the owner decided against limited ammunition for them, and against smoke or active protection of vehicles against anti-tank missiles (2026-12-26).
- Guided weapons land within 5 m, unguided ones keep their spread. Planes never fire guided missiles at soldiers. No orbital strike in Godot (removed in 0.23.0).
- Radars, missiles and hills (built in 0.24.0, both sides): low flying hides from radars, a missile guided from the ground loses its target with its radar, radars sometimes switch off for anti-radar missiles. Planes with far-reaching missiles fire near the end of their range and stay out of the air defence.
- Two commanders against each other on a home network, commander only at first. The owner said to start on 2026-12-27; it is built on the branch `two-player`. Steps 1 to 3 of the plan in `docs/HANDOFF.md` are done (0.32.0): host and join in the menu, Capture points with two commanders. Both players may pause, only the host changes the speed. The game alone must not change.
- When a missile locks onto the player, show a triangle on the incoming missile and play a beeping warning. This is done; keep it working.

## Run and build

```bash
npm install            # Electron + electron-builder (dev deps)
npm start              # run the game in a desktop window (F11 fullscreen, F12 devtools)
npm run dist:win       # dist/SteelFront-<version>-portable.exe (single portable exe)
npm run dist:win-zip   # zipped folder with "Steel Front.exe"
npm run dist:mac / dist:linux
npm test               # headless smoke test, parts run in parallel (needs Chrome or Edge)
npm run test:app       # launches the real Electron app, reports frame time
npm run godot          # run the Godot version (editor kept in tools/.godot, see tools/build_godot.mjs)
npm run godot:dist     # re-export its data, then dist/SteelFront-Godot-<version>.exe (the owner double-clicks build-exe.bat for this)
npm run godot:mac      # on Windows: the two Mac apps and a source package for somebody with a Mac (docs/MAC.md); on a Mac use tools/mac.sh
npm run map            # rebuild src/data/map.js from public data (Python + numpy, scipy, pillow)
```

Building the Windows target works from Linux, macOS and Windows. `signAndEditExecutable: false` means no code signing, so Windows SmartScreen will warn on first run ("More info" → "Run anyway"). To give the .exe its icon and version info, build on Windows or install wine, then remove that flag.

There is no bundler or build step for the game itself. `src/index.html` loads the classic scripts in `src/js/` in order (they share one global scope, so avoid duplicate top-level names), `src/vendor/three.min.js` (Three.js r128, UMD, global `THREE`) and local fonts from `src/vendor/fonts/`. Everything runs offline.

## Layout

```
main.js                 Electron main process: window, F11 fullscreen, F12 devtools
src/index.html          HTML/CSS for HUD and menus, script tags in load order
src/data/map.js         GENERATED map data (~23 MB). Never edit or read it whole
src/data/roads.js       GENERATED road graph from OpenStreetMap
src/data/road_fixes.json corrections to roads.js (link, cut, round), applied by the export; tools/road_fixes.mjs finds gaps (`--find`) and takes over what was changed in the road editor (`--take`)
src/data/rivers.js      GENERATED rivers from OpenStreetMap (`node tools/build_rivers.mjs`; cache in tools/.cache). Unused by the Electron game
src/data/sea.js         GENERATED sea south of map.js (`node tools/build_sea.mjs`). Unused by the Electron game
src/js/core.js          helpers, settings `S`, tables `W` (weapons), `DMUL`, `DEF` (units), `ORDER`, `MIX`, `NEED`, `SDEF`, `TEAM`
src/js/factions.js      arsenals: weapon variants, `FAC` (per-faction overrides of `DEF`/`SDEF`), `unitDef(team,type)`, `strDef`, `COST`
src/js/map.js           data decode, `getH` (THE height function), `hRaw` (cheap), `inBounds`, `losClear`, `colorAt`, layout tables `FLAGS_DEF` / `SITES_DEF` (lat/lon)
src/js/render.js        renderer (logarithmic depth), sky, sun, view distance that grows with altitude
src/js/terrain.js       quadtree LOD terrain, water, streamed trees/palms/houses, map images
src/js/roads.js         road graph `RD`, `nearestRoad`, `roadRoute` (A*), `onRoad`, road surfaces, `drawRoads` for maps
src/js/models.js        `BUILD.<unit>(team)`, `BUILD_F.<faction>.<unit>`, `SBUILD.<structure>(team)`; use `buildUnit(type,team)`
src/js/oldunits.js      Cold War units for the Godot progression: weapons, `FAC[f].old`/`odef`, `COST_OLD`, `buildOld(type,team)`. Unused by the Electron game
src/js/drones.js        drone weapons, units and models in `DR`, merged by the export. Unused by the Electron game
src/js/detail*.js       detailed models `DETAIL.<faction>.<unit>(team, lo)`, close-up and far version: detail.js helpers and M1A2, _ground, _air (also ships, drones), _misc (soldiers, buildings), _bases (airbases and ports in real size), _weapons (`DETAIL.wpn`, every missile, bomb and shell), _forts (`FORT`: base defences the player buys, with prices, weapons and models). _lift (APCs, small radars), _fleet (AWACS, carriers), _cargo (transport planes). Unused by the Electron game
src/js/loads.js         loadouts of jets, bombers and ships and their extra weapons (`LOADS`), merged by the export. Unused by the Electron game
src/js/arms.js          weapons and loadouts only Godot has (`ARMS`), merged by the export
src/js/wings.js         attack planes, light and heavy fighters, supersonic bombers (`cas`, `lfgt`, `hfgt`, `sbomb`), their weapons and loadouts, jamming (`ew`) and tail guns (`tail`) of all planes, merged by the export; models in detail_wings_a.js and _b.js. Unused by the Electron game
src/js/special.js       snipers, scouts, jet drone trucks and the launchers of Thailand and Cambodia (fields `kind`, `scope`, `hide`, `eyes`, `side`, `jink`), merged by the export; models in detail_special.js, soldiers in detail_misc.js. Unused by the Electron game
src/js/navy.js          landing craft, river boats, sea drones (`draft`, `hold`, `ram`) and the island flags (`ISLES`), merged by the export; models in detail_sea.js. Unused by the Electron game
src/js/shield.js        close-in guns, machine guns and defence missiles of ships and bases (`SHIELD`), SM-6, merged by the export; gun positions must match the models. Unused by the Electron game
src/js/lite.js          light spy drones and their launch post, merged by the export with their models. Unused by the Electron game
src/js/extras.js        missiles for helicopters and carriers, guided shells, cruise missile truck and silo, merged by the export; models in detail_extras.js. Unused by the Electron game
src/js/newer.js         small radar aircraft (`aew`), glide bombs with wings, anti-tank guns (`FORT.atgun`), corrections to guns of aircraft (`NEWER.fix`), merged by the export; models in detail_newer.js. Unused by the Electron game
src/js/temples.js       Khmer temples on the map: places, parts, level ground, avenues (`TEMPLES`), exported; models in detail_temples.js and detail_temples_b.js (`DETAIL.temple`, helpers `TMP`, walls in `sol`). Unused by the Electron game
src/js/flight.js        how every plane and helicopter flies (`FLY`: thrust to weight, afterburner, G it can hold, corner speed, ceiling, strengths), merged by the export as `fly`. Unused by the Electron game
src/js/motors.js        real G limits, burn times and seekers of every missile and guided bomb (`MOTORS`), G limits of planes (`PLANE_G`). The export stops when a missile has no entry
src/js/fx.js            particles (`SMOKE`, `FIRE`), audio
src/js/world.js         game state, flags, `makeUnit`, `makeStruct`, `spawnPoints`, `spawnPos`, `aiSpawn`
src/js/weapons.js       `fire`, `updProjs`, `impact`, `splash`, `damage`, `kill`
src/js/defence.js       `DEFENCE` table, interception by guns and interceptor missiles (`updDefence`)
src/js/transport.js     boarding (`u.in`, `v.cargo`), airlift AI, supply `pay`, repairs near bases
src/js/shotcam.js       projectile camera (`shotCam`), steering, hit/miss result
src/js/command.js       Commander mode: `rts` state, orders (`u.ai.ord`), `unitThink`, `updStrategy`, `possess`
src/js/ai.js, movement.js, player.js (player, deployment, abilities), match.js (match, capture, spotting)
src/js/hud.js           HUD, incoming-missile triangles (`updMissileMarks`), RWR beeps (`rwr`), minimap / full map / deployment map
src/js/main.js          camera, main loop, `step(dt)`, input, async `boot()`
tools/build_map.py      downloads and bakes the map; cache in tools/.cache
tools/preview_model.mjs renders detailed models from all sides without Godot: `node tools/preview_model.mjs us.tank cn.jet_old --out=dir`
tools/spec_tables.mjs   writes the weapon and defence tables in README.md; run it after the export
tools/def_list.mjs      all base and flag defences with every number, for the game and the README
tools/sea_ways.mjs      used by the export, also alone: the net of the shortest sea ways (godot/data/ways.bin)
tools/carve_rivers.mjs  used by the export: cuts the rivers into the height grid, sets water levels, finds the bridges (godot/data/rivers.json)
tools/export_godot.mjs  writes godot/data (heights, cover, roads, models, all tables) from the Electron game
godot/                  the Godot 4.8 version, see below
legacy/                 the old single-file 4 km version, for reference
```

### Map facts

- In Godot the sea goes 216 km further south, to the maritime boundaries of both countries (`src/data/sea.js`, made by `tools/build_sea.mjs`, joined in the export by `tools/sea.mjs`): the origin is no longer the centre. Use `Map.hs` for the southern edge and `Map.full`, `Map.mid`, `Map.hold()` for map views.
- 542 × 540 km, 100 m height samples in quarter metres, 500 m label grid (country, water, in-bounds bits). +x east, +z south. `geo(lat,lon)` converts.
- Water is always y = 0; lakes and sea are carved below 0 by the build script. Flat coastal land is exactly 1.0 m.
- Anything that needs `getH` must run after `loadMap()` (inside `boot()`), not at script load.
- The player picks a side (`S.side`); `TEAM[t].side` is `'th'` or `'kh'`. There is no left/right mirroring.
- Terrain nodes build within a per-frame budget (`TER.budget`); call `warmTerrain` before teleporting the camera.

## Core conventions

- World units are metres. +Y is up. Models face **+Z**. Heading `yaw` means forward = `(sin yaw, 0, cos yaw)`; A/left turns increase yaw.
- Team 0 = Blue (player), team 1 = Red. Each defends the country side in `TEAM[t].side`.
- Entities are plain objects in `ents`. `live` is rebuilt every `step` and holds the alive ones. Units: `kind:'unit'`; buildings: `kind:'struct'`. Common fields: `team, pos, vel, hp, r` (hit sphere), `cy` (hit-sphere centre height), `cls` (`soft|armor|air|ship|struct`), `def`, `parts`, `cool/rel/ammo` per weapon, `ai`.
- Unit domains (`def.dom`): `ground`, `heli`, `jet`, `sea`. Each has its own movement, AI and camera behaviour.
- Weapon kinds (`W[x].k`): `bullet`, `shell` (auto-solved ballistic arc to the crosshair; `indirect:true` for howitzers, which ignore line of sight), `rocket`, `missile` (`lock:'air'|'ground'` homing, or `guide:'point'` to the aim point, `loft` for top-attack/arcing), `bomb` (`guide:'point'` = JDAM), `rod` (orbital).
- Damage = `w.dmg * DMUL[w.dt][target.cls]`. Splash falls off linearly over `w.splash`.
- Weapon buttons: LMB = weapon 0, RMB = weapon 1, E = weapon 2.
- Adding a unit: add `DEF` entry + `BUILD` model (muzzles in `mz`) + `ORDER`/`MIX`/`NEED`; the spawn menu, HUD and AI pick it up automatically. In Godot also add it to a group in `GROUPS` (`game.gd`), or it stands under "Others". Adding a weapon: add a `W` entry and reference it from a unit's `w` list.
- Get definitions with `unitDef(team,type)` / `strDef(team,type)`, never `DEF[type]`, or the faction is ignored. Never hard-code a weapon key; use properties (`strat`, `vls`, `ballistic`, `lock`, `k`).
- Passengers have `u.in` set and are left out of `live`. Structures with `def.aux` are point defences: skip them wherever objectives, spawn points or tickets are counted.
- `state` is `menu|spawn|play|dead|end|cmd`. In `cmd` there is no `player`. `rethink(u)` makes a unit choose a new goal; setting `ai.gt=0` alone keeps a long drive going.
- Debug hook: `window.__game` exposes `state, ents, player, projs, deploy, startGame, step, fire, S, TS, POINTS`. Use it with Playwright for headless tests.

## Godot version

`godot/` is GDScript only and has the same modes, arsenals, transports and Commander mode as the Electron game. Unit, weapon, flag and model data are exported, never edited there: change `src/js`, then run `node tools/export_godot.mjs`. Rules (AI, damage, defence) are written twice; Godot-only features need no Electron copy.

- `scripts/game.gd` match, weapons, AI, player, main loop; `command.gd` Commander mode, the camera behind a unit (`cmd.fol`); `missions.gd` artillery and air strikes of the commander (`g.mis`, a unit that fires has a job there and gets its old order back); `howto.gd` the How to play window (F1, `hud.howto`): change its sentences when a rule or number changes; `transport.gd` boarding (by order: `call_up`), supply, repairs, orders, strategy; `world.gd` terrain, roads, scenery; `hunt.gd` Missile hunt (launcher states, cities, search areas); `city.gd` City defence (border, mines and factories, Red's attacks; `g.city`); `sandbox.gd` Sandbox (its window, placing and removing; `g.sand`); `cram.gd` C-RAM test to watch (`g.sand.cram`, started by `cram-test.bat` with `--show=cram`); `tech.gd` progression (research tree, unit limit, supply income, player points); `save.gd` saved games; `drones.gd` drones, jammers, drone radars, spy drones; `fog.gd` fog texture and last-seen contacts; `wrecks.gd` burnt vehicles, crashing aircraft, ruins; `arty.gd` rocket launcher laying, the arc of rocket artillery, the artillery sight (B) on the map marker or a spotted enemy, tank artillery; `loads.gd` loadouts of jets, bombers and ships (`Ent.kit`); `collide.gd` collisions with scenery, bases and wrecks; `settings.gd` settings window, chosen keys; `repairs.gd` damage to bases, closed runways, repair, bomber targets; `forts.gd` base defences that are researched, bought and placed, `fort_view.gd` their window (key L); `watch.gd` small radars on masts and vehicles, watchtowers, warnings of incoming fire (`g.eye_`, `Ent.radar`); `airops.gd` taxi, takeoff, landing, carriers (`g.ops`, `Ent.op`, `Ent.gnd`); `cargo.gd` transport planes and parachutes (`g.haul`, `Ent.ride`, `Ent.job`, `Ent.fall`); `army_view.gd` list of units and deploy page (keys O and I); `yard.gd` build times and the reserve (`g.yard`); `guide.gd` marker, route, autopilot, compass and signs over flags (`g.guide`); `support.gd` air support for the player, key P (`g.sup_`); `airwar.gd` flares, chaff, jamming, tail guns (`g.war`); `scope.gd` scope and binoculars, hidden snipers, scouts who help artillery (`g.scp`); `navy.gd` boats, sea routes, landings, sea drones (`g.nav`); `shield.gd` automatic defence of ships and bases, every weapon with its own target (`g.shd`, `Ent.sh`); `rockets.gd` the rocket sight of helicopters and planes (key 5, `g.rks`); `pilot.gd` the player's target lock (Ctrl), flying, bomb sight (key 4), course autopilot and data link (`g.pil`); `squad.gd` soldiers who use their weapons, carriers that let them out (`g.sqd`, `ord.hunt`); `airway.gd` cruising height and the way around air defence (`g.awy`, `Ent.direct`, `Ent.lane`); `convoy.gd` escorts of planes, helicopters, boats and vehicles, formations on the ground (`g.cvy`, `ord.grp`); `raid.gd` kamikaze drones against a list of targets (`g.raid`), `raid_view.gd` their window (key F3); `flights.gd` flight plans: transport helicopters from flag to flag (`g.flt`, order fields `trip`, `at`, `lz`), `flight_view.gd` their window (key F5); `guard.gd` units that go for enemies inside their own lines (`g.grd`, `Ent.ord.guard`); `roster.gd` new units, retire, upgrade, start without units (`g.ros`); `plan.gd` planned missile attacks (`g.pln`), `plan_view.gd` their window (key F2); `bridges.gd` bridges, slow crossing, supply roads (`g.bri`); `sat.gd` maps that are zoomed in (`g.sat`); `lite.gd` light spy drones that look after themselves (`g.lit`); `roads.gd` corrections to the roads and the editor in the Sandbox (`g.rfx`); `alarm.gd` warnings of cruise and ballistic missiles, what hit and what was lost (`g.alm`); `cond.gd` ammunition and condition of own defences (`g.cnd`); `intel.gd` details of an enemy unit (`hud.intel`); `extras.gd` anti-tank launchers on carriers and guided shells (`g.ext`, `Ent.atm`); `cruise.gd` cruise missile truck and silo (`g.crz`); `emcon.gd` hills that hide aircraft, missiles that lose their radar, radars that switch off (`g.emc`, `Ent.mute`); `standoff.gd` attacks from far away and land-attack missiles of bombers (`g.sto`, project `land2`); `spotter.gd` fire correction (`g.spt`, `Ent.cor`); `volley.gd` howitzer shells that land together (`g.vol`, `Ent.vol`); `hq.gd` who commands a side, orders as data for a second commander (`g.hq`, `g.me`, `Ent.id`); `net.gd` two PCs (`g.net`), `net_view.gd` its window (`hud.netv`); `log.gd` event log (`g.evt`), `log_view.gd` its window (`hud.evts`, key F4); `aam.gd` planes that shoot down missiles, the player's lock on a missile (`g.aam`, project field `hunt`); `shots.gd` list of missiles in the missile view and its small map (`g.sht`); `grass.gd` grass (`world.grass`); `temple.gd` the temples (`world.temple`), scenery that shells break only with the setting `temple` (`hit`, `cut`), painted by `stone.gdshader`; `hud.gd`, `fx.gd`, `map.gd` (autoload `Map`), `models.gd` (autoload `Models`; detailed models with a far version, painted by `paint.gdshaderinc`, with one shader for still parts, one for turning wheels, one for wrecks and one for cockpit glass), `ent.gd`.
- Obstacles of a scenery tile from number `nw` on are temple walls: `temple.hit` breaks them, not `fall`, and their bottom counts (a beam over a doorway does not stop anybody). Near temples the drawn ground is finer (`world.fine`): ask `world._mesh_h`. A flag never stands on a temple. New temples go to the end of `TEMPLES` (saves count the parts), `temple.spot(A)` is the place of the golden mark on the maps, and the water of ponds and moats is only drawn (`Map.wet` does not know it).
- Artillery, drone and cruise missile trucks (`tr.rear(u)`) never go to take a flag: `tr.behind(u)` says where they wait. A transport helicopter that let soldiers out has `job.drop` (`tr._linger`), leave its goal alone. Without an order it never flies to a flag of its own side (owner; `tr.picks`, `worth`, `lift_goal`).
- `shd.harms` decides whether a C-RAM shoots at something unguided: where it lands and how high it still is. It is asked only by close-in guns.
- The top speed of a plane depends on its height: ask `g.mach(u)`, `g.free_top(u)` and `g.never_over(u)`; Mach numbers are in `MACH` (`flight.js`). `awy.dash(u, left)` says whether an AI pilot uses the afterburner on the way.
- A new window that scrolls needs `hud.keep_wheel(node)`, or the wheel also zooms the camera.
- `keys.gd` is the one table of all keys, one line each: H (`Keys.rows`, only what the unit can use), the page "All keys" (F1) and, through `hud.tk`, every hint with `{K}` or `<Left click>` (bold and yellow). A new key goes there, into `KEYS` in `settings.gd` and into its handler; `--test=keys` compares the three.
- `lanes.gd` (`g.lan`): ways between the buildings of airbases and harbours, a net of 4 m cells per base (`through`, called by `bri.way`; `LANE` in `Ent.hard`). Tell it with `lan.changed(x, z)` when a building appears or goes.
- `Ent.rest` = match time until which a new unit waits for an order (`yard.out`, setting `rest`); `Ent.back` = the order an empty drone truck returns to after loading (`drones.gd`).
- Far steps (setting `few`, back to the old way with "Every step", in tests `--every`): `step()` calculates ground units for which `far_off(u)` is true and missiles for which `far_shot(p)` is true only every third step, with the time added up in `Ent.due` and `p.due`. Planes and helicopters too, further away (`far_air`). So rules must use `dt`, never count steps, and a step may be 0.1 s long: fast forward takes longer steps before it takes more (`_run`, `paces`), `--step=.1` tests that, and far units then get 0.2 s. `damage()` ends it for 15 s (`Ent.quiet_t`). Use `g.around(team, p, r)` instead of going through all of `live` for what is near.
- Packed lists (setting `fast`, back with "As before", in tests `--slow`): four times a second `_sort_big` writes the places and the longest view of everybody into `pp` and `pr`; `_spot` asks only who is near enough. `_most(o)` must never be less than what `_spot` can find: a new way of seeing goes into both, and `--test=fast` compares them. A unit made in a test is in `around` only after `g.big_t = 0.0`. Compare speeds with `--test=stepperf --both`, never with two battles. No drawing on its own processor (`thread_model=2`): Godot 4.8 crashes.
- Ask `g.fog.target(tm, e)` before a unit chooses a building or defence by itself; orders do not need it. The light spy drone is `drn.spy_(e)`: `drn.missile` says whether a battery may spend a missile on it, `shd.calm(e)` whether anything else is in the air.
- Losses of both sides are counted in `g.lost(e, by)` (`g.stats.lost`, rows in `g.LOST`), called by `kill` and by `drn.lose`. `g.stats.seen` holds only the losses of Red that Blue knows about: before the end of a match show only that one. Whatever takes a unit away without a death must not go through `kill`; a drone or sea drone that did its work passes `used`.
- How many soldiers a transport takes: ask `tr.squad(v)` for a unit and `tr.wanted(type)` for what the player chose, never `squad_size` alone (that is the usual number, for the AI). `Ent.men` and `men` in yard jobs: -1 = usual. `tr.lack` says why the last `load_squad` was not complete.
- Endless matches: ask `g.endless()` or `g.city.endless()` before using tickets or the time that is left. A bridge belongs to the holder of the nearest flag (`bri._owner`). What the player may want to read later goes to `g.evt.note(...)`, never anything Blue does not know.
- `ord.back` = the order somebody gets back after jumping out because of a missile (`sqd.bail`): keep it when you replace such an order. Missiles with `rise` climb over houses (`_above`).
- Strikes and the satellite chain (`rkt`, `sat`, `x`) are in `tech.STRIKES`: one project for the whole side.
- `alm.salvo(w)`: rockets of launchers, which have smaller triangles. The rocket outposts copy their weapon but have their own `rel`.
- Read keys with `key(KEY_T)` or `_keydown`, turn the camera by `opt.look(relative)`, and write keys in texts as `opt.t("{T} next")`, or the player's own keys and mouse settings are ignored. A new key also goes into `KEYS` in `settings.gd`.
- Ask `rep.works(e, runway)` or `rep.supplies(team, type, spawn)` before using a building: a living one can be out of action (`e.out`) or have a closed runway or quay (`e.shut`). Pass `damage()` the place and the weapon when hitting buildings.
- Flags on islands have `isl`: units on the ground reach only `nav.reach(u)`, not all of `g.points`. Boats have `d.draft`: ask `nav.boat(u)`, `nav.floats(u, p)`; ships, carriers and boats sail along `nav.route`: the shortest way over the corners in `data/ways.bin` (`tools/sea_ways.mjs`, run it after `sea.bin` or the heights changed; the export does). `nav.anchor(u, q)`: the nearest place where a destroyer or carrier can go, `nav.free_way(a, b, k)`: open water in between, `k` = 1 for carriers. Never put `x` after `if c: break; x` on one line, it belongs to the `if`.
- A weapon that waits for a planned attack is not used otherwise: ask `pln.keeps(u, w)` and `pln.busy(u)`. Machine guns only on ships that really carry them, and radar ranges stay as they are (owner; they asked only for the small radar, 10 km for kamikaze drones, and in 0.29.0 for the radar aircraft).
- Loop over `fort.places(team)`, not `sites`, to reach every building: defences at flags are not in `sites`. `e.built` marks a defence that was bought.
- Every type of defence has its own limit (`cap: [base, flag]` in `detail_forts.js`): ask `fort.cap(S, ty)`, `full_of`, `endless(S)`. A new item needs `cap`, and a new group a letter in `LETTER` (`fort_view.gd`) and an entry in `WANT` (`forts.gd`).
- Cruise missiles are subsonic (owner, 2026-12-28): `spd` 240 to 305 m/s in `NEWER.fix`, flown by `_skim` (about `SKIM` = 90 m over the ground) and `_dive` in `game.gd`. `stl` of a weapon = share of the usual distance at which radars and defences find it (`alarm.gd`, `shield.gd`, `aam.gd`), `amm` = an air-to-air missile that can shoot down missiles. `p.itgt` with `p.hunt` is flown by `aam.step`, without it by the interceptors of `shield.gd`. `--test=aam --case=0..5`; tests that wait for a cruise missile must allow 4 s for each km.
- New roads get their width from the roads they join (`_wide` in `roads.gd`, the same rule in `tools/road_fixes.mjs`): change both.
- Who corrects artillery fire is decided only in `spt.table`. Guided weapons: `art.exact(w)`; never add a miss to them. Ask `sqd.waste(u, w, e)` before a guided missile goes to a soldier. `--test=crzsim --case=0..1` measures cruise missiles over real ground.
- Ask `g.emc.off(e)` whether a radar or battery is silent, and `g.emc.view(o, e)` whether hills hide an aircraft. A new missile from the ground needs `gr` or `act` in `motors.js` if it depends on a radar. Planes ask `g.sto` before they fly to a target; `Ent.spot` is the own drop place of a passenger.
- The list of defences (`Map.meta.DEFS`, README) is made by `tools/def_list.mjs` from the tables; run the export and `node tools/spec_tables.mjs` after changing a defence.
- `alm.REACH` says how far radars warn of missiles; it changes nothing about aircraft. A new unit type needs a line in `ROLE` (`intel.gd`).
- A defence that was seen once stays known: ask `g.fog.known(e)`, never `spotted` alone, before showing an enemy building. Ask `g.cvy.pair(u, v)` who may escort whom and `fort.depot(team, u, r)` where trucks load and vehicles are repaired.
- `g.still` stops the battle while the player keeps giving orders: anything that must stand still belongs in `step()`. Show where a unit goes with `cmd.dest(u)` and `cmd.doing(u)`, which respect the fog of war.
- Rivers: the channel is in the heights, the water has its own level (`Map.river(x, z)`, `Map.NONE` where there is none; `Map.wet(p)`). `Map.gh` is the river bed: use `Map.stand(p)` for the feet or wheels of a unit (bridge deck, ground or floating), `Map.open(p)` for where it can go, `Map.ghw` for ground or water. Bridges are entries of `Map.br`, not entities; `bri.proxy(B, team)` is a stand-in where a weapon needs a target. Income counts `bri.flow(team)`, not flags.
- Entity positions are local to a moving origin (`Map.ox`, `Map.oz`), shifted by `_origin()`. Anything stored for longer (orders, flags, paths) uses world metres.
- C++ (`docs/CPP.md`, branch `cpp`): the slowest rules exist a second time in `native/src`, optional, with exactly the same answers. Change both versions of a rule, build with `node tools/build_native.mjs` (its tools: `node tools/get_cpp.mjs`, offered by `build-exe.bat`), compare with `--test=native`; `--gdscript` runs any test without the library, `--test=stepperf --cpp` compares the speed. C++ never keeps an Array of a script without `duplicate()`; use `if Map.cpp: Map.nat....`, tell it about bridges with `Map.stands(B)`.
- An `else` on its own line after an inline nested `if` binds to the innermost `if`. Write nested branches on separate lines.
- Self-test: `tools/.godot/Godot_v4.8-stable_win64_console.exe --path godot --windowed -- --test=ways|flights|net|aam|wishes|cramshow|temples|news|drive|weapons|volley|yards|far|fast|unseen|spy|losses|salvo|riders|fresh|keys|emcon|standoff|lite|roads|alarm|limits|glance|details|shapes|travel|squad|convoy|place|supply|raid|across|orders|roster|posts|pilot|bridge|shield|plan|flight|ports|formation|core|sea|yard|hulls|guide|support|grass|trees|missiles|rockets|airwar|escort|navy|navy2|special|special2|rivers|maps|watch|loads|loads2|loads3|transport|command|command2|army|fog|hunt|tech|old_us|old_cn|old_ru|drones|mixed|bases|repair|forts|settings|collide|wrecks|arty|arms|air|cargo|cargo2|cargo3|save|city|sandbox|battle|perf --shots=dir`. `--size=256` sets the army size for `battle` and `perf`. `travel`, `squad`, `convoy`, `posts`, `pilot`, `bridge`, `lite`, `alarm` and `limits`, `emcon` and `standoff` have cases that can run at once (`--case=0..4`, `wishes` `0..7`, `aam` `0..5`, `temples` `0..4`, `6`, `11..17` and `5` alone, `news` `0..9`, `ways` `0..5`, `drive` `0..3`, `emcon` and `yards` `0..2`, `far` `0..3`, `flights` `0..5`, `bridge` and `alarm` `0..3`, `unseen` `0..1`, `spy` `0..8`, `lite` `0..5`, `weapons` `0..9`, `volley` `0..3`, `limits` `0..1`, `two` `0..4`, `net` `0..4`). Parts can run at the same time, except `perf`, `lateperf`, `planeperf` and `modelperf` (and the milliseconds of `grass` and `trees`). `huntsim`, `techsim` and `citysim` play a hunt, a progression match or a City defence without the player, to tune the pace; `shipsim` measures drones against destroyers (`--case=0..9`); `gallery` renders every model of a country (`--fac=`), `look` renders one unit from all sides (`--unit= --fac=`) and `modelperf` measures detailed models; `stepperf` measures the rules alone (alone; `--warm=`, `--steps=`, `--both`); `lateperf` measures the frame rate 5 minutes into a battle (alone; `--size=`, `--every` for the old way); `stutter` finds single late pictures while the camera travels (alone; `--load=save` reads a saved game, `--ahead=` minutes, `--plain`); `dronesim` measures drone balance (`--case=036k` picks cases, so they can run at once).
- Planes that travel ask `g.awy`: `next(u, T)` where to steer, `hold(u, h)` at cruising height, `descent(u, low)` when to go down. Never steer by the ground under them, or the nose goes up and down with every hill. `awy.danger(team)` holds only what that side has found.
- Hold (H), Patrol (Y) and move orders last until the player gives another one (`ord.keep`, `ord.stay`, `ord.pat`); `Ent.post` is the flag a Balanced unit guards. Never end an order on a timer except under Free. `--test=calmsim` measures how often units change their mind.
- `Ent.off` sends a ground unit straight across country instead of along the roads (button in Commander mode, key I for the autopilot).
- Loop over flags with `g.city.ok(p)` wherever a side chooses one: in City defence only Blue's own cities are fought over. Before sending Blue somewhere ask `g.city.shut(u, p)` (units), `g.city.no(u, p)` (targets of aircraft) or `g.city.closed(w)` (tells the player), and give `Map.route` the country to keep out of, `g.city.ban(team)`. `tech.on()` is always true there, `tech.personal()` and small starts depend on `S.prog`.
- New units during a match go through `yard.begin` (they take time), never straight through `make_unit`. Ships and carriers are hit on their real hull: use `g.touches(e, a, b)`, not the sphere.
- `shaders/land.gdshaderinc` has the height and colour of the ground for terrain and grass; `map.gd` has the same height for the rules. Change both. `world.scenery()` runs on other threads and must only read.
- New aircraft of the domain `jet` go through `g.ops`, never straight into the air. Research projects belong to one country (`"us:tank2"`).
- A drone in the air is an `Ent` with `dom` `"drone"`, `own` (operator), `wp` (its weapon) and `px`, a stand-in for a projectile that the missile camera follows. It has `extra` set and must never cost tickets or count as a unit.
- `stealth` (how far away others spot it, 1 = normal) and `air` (own radar range against aircraft in metres, 25 km if left out) sit in the unit tables of `src/js`; `_spot` in `game.gd` uses them. `--test=airsim --fb=us --fr=ru --secs=2000` fights a battle between two countries and prints the jets each side lost.
- `Ent.gen` is the equipment generation (0 Cold War, 1 modern). A unit type keeps its role name (`tank`) in both. Get definitions with `udef(team,type)` (what the side builds now) or `udef(team,type,gen)`, prices with `tech.price(team,type)`, and ask `tech.gen()` / `tech.strike_ok()` before letting a side use something.
- Missiles must stay realistic (owner, 2026-12-25): turning is limited by G and speed (`missile_rate`), the motor burns for seconds and then the missile coasts (`_fly_missile`), rocket artillery flies an arc (`art.launch`, `art.fly`). Never give a projectile a free turn rate; put the numbers in `src/js/motors.js`. Planes use `turn_rate(u)`.
- Planes obey thrust, drag and weight (`thrust`, `drag`, `fly` in `game.gd`, numbers in `src/js/flight.js`): the throttle only asks for a speed. `u.gs`, `u.brk`, `u.burn` and `flaps(u)` are for the HUD. Every plane must be able to speed up from `minSpd * .8` in level flight, or the AI gets stuck; `--test=flight` checks that and prints what each one can do.
- Several unit types are fighters or bombers: ask `g.fgt(u)`, `g.bmr(u)` or `g.kind(type)`, never `u.type == "jet"`.
- What the player aims at comes from `g.pil` (`pin`, `point`, `drone_aim`), not from the crosshair alone; a projectile with `mark` follows the locked unit. A function named `free` cannot exist in a script.
- Two commanders (`hq.gd`, `g.hq`): never write `team == 0 and commanding()`. Ask `g.hq.led(t)` (a person commands side t), `g.hq.here(t)` (and hears its reports), `g.autonomy(t)`, `g.hq.reinf(t)`, `g.hq.set_(t, "rest")`, and tell a side something with `g.hq.msg(t, s)` or `g.hq.feed(t, s)`. In functions that give or check orders the own side is `g.me`, not 0; windows and maps keep 0. State that belongs to one commander goes into `OWN` and `begin()`. A new order asks `g.hq.ask(name, args)` first and gets a line in `_run`. `pln`, `raid` and `flt` exist once for each commander (`tm`, `twin`). `--test=two --case=0..4`.
- Two PCs (`net.gd`, `g.net`): the host calculates everything, the guest never runs `step()`; `g.net.play` moves what he was told. On the guest's PC the sides are swapped, he is team 0 there too. What the host tells passes `knows(e)` or `wants(p)` first (fog of war): never send anything else about the enemy. A new field of `Ent` that a window or a model shows goes into `DET` (and `FOE` if an enemy shows it openly), a new thing of the whole side into `_state` and `_side`. Hooks in `fire`, `impact`, `damage`, `kill`, `drones.gd` and `log.gd` ask `g.net.live` first. Pause with `g.net.toggle()`, never `g.still = not g.still`; set the speed with `cmd.pace(k)`. `burst` and `flag_news` in `game.gd` are used by both PCs. `--test=net --case=0..4` starts a second copy by itself (two copies for each case; 4 is a long match, `--secs=`); the log of a real match is `user://network.txt`.
- Ask `u.kin` (`"inf"`, `"mlrs"`, `"kam"`), not `u.type`, for what a unit does: snipers and scouts are soldiers, the DTI-1G is a rocket launcher. `g.ALL` has every unit type, `g.ORDER` only those Blue can have: the local launchers (`side` in the tables) belong to the army that fights for that country, `tech.gen` returns -1 for the other one.
- New state that must survive a save goes into `save.gd` (`pack` and `load_game`); raise `VER` when the format changes. Tests turn saving off (`save.enabled`) so they never touch real saves.
- A side may use all three arsenals (`S.fb`/`S.fr` = `"mix"`): use `e.fac` for an existing unit and `fac(t)` (the player's picked country) or `any_fac(t)` (random, for the AI) for a new one. Never assume one country per team.
- An order with `esc` (`Ent.ord.esc`) keeps a ship in formation around another ship (`tr.escort`, `call_escort`, `guard`, `formation` in `transport.gd`). Swing wings: a plane model returns `sweep` [spread, swept] and the parts `w1`, `w2` (`waPan` in `detail_wings_a.js`); `sync` in `game.gd` turns them with the speed.
- `Ent.extra` marks units outside the normal army (launchers and their guards): not counted, not replaced. `Ent.stealth` scales how far away a unit is spotted.

## Testing

**The owner no longer needs Electron tests (2026-12-25): do not run `npm test` or `npm run test:app`. Test the Godot version only (see its self-test above).** `src/js` stays the source of the exported tables and models. What follows is for reference.

`tests/smoke.mjs` runs independent parts at once: `boot`, `units`, `units2`, `factions`, `missile` (the must-keep missile warning), `scenery`, `scenery2`, `defence`, `transport`, `shotcam`, `command`, `battle`, `cmdbattle`, `destroy`. Run one with `node tests/smoke.mjs battle`; add `--shots=dir` for screenshots. `tests/electron.mjs` checks the real app and takes an optional packaged .exe path.

## Known limitations / good next tasks

1. **Recorded sounds**, and longer artillery ranges if the owner agrees, see `docs/HANDOFF.md`.
2. **AI pathfinding off the roads.** Long drives follow the road network; the last stretch is a straight line that only dodges water and steep steps.
3. **Collisions** exist in the Godot version only (`collide.gd`).
4. **Hit volumes are spheres.** Long ships and runways are approximated poorly.
5. **Settings** exist in the Godot version only (`settings.gd`); the Electron game still has constants.
6. **Three.js upgrade** (r128 → current). Newer versions dropped the UMD build and changed colour management, so lighting will need retuning.
7. **More content.** More factions (add an entry to `FAC`), more maps (see `tools/build_map.py`), weather and night.
8. **Polish.** Real audio samples, damage states and smoke on damaged vehicles, ejecting from aircraft, entering and exiting vehicles as infantry, kill streak and score screen.
9. **Two engines.** Both versions are kept for now. Don't drop one without asking the owner first.
