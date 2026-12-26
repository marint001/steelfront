# Steel Front: project handoff for Claude Code

Single-player 3D military sandbox, inspired by sandbox war games like Neo Warfare X but fully original. The player fights as Blue Force, alone or with AI allies, against a Red Force AI. Each side uses a US, Chinese or Russian arsenal. The player fights as one unit or commands the whole army (Commander mode). It ships as a native desktop app (Windows .exe) built with Electron around a Three.js game.

**Start here:** `docs/HANDOFF.md` has the current state, the owner's decisions, how progression works, and the build order (recorded sounds are next).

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
- When a missile locks onto the player, show a triangle on the incoming missile and play a beeping warning. This is done; keep it working.

## Asked by the owner on 2026-12-26 after playing 0.22.0 (not built yet)

Causes come from reading the code, nothing has been run or changed. The owner answered the open questions the same day; the answers are in the items. Suggested order (the owner has not objected): faults 1 to 7, then 10 to 12, then the rest. When an item is built, move it to `docs/HANDOFF.md` and delete it here.

**Faults**

1. **An APC that escorts a tank drops its soldiers on the road.** `drive` in `game.gd` unloads a carrier within 90 m of its goal unless the order has `full`; an escort's goal is always right behind the tank. Soldiers stay in while `ord.esc` is set and get out only for a real fight (`sqd.contact`, which ignores escorts now) or by order.
2. **ATACMS and other guided missiles land tens of metres off.** On purpose until now: `missions.gd` adds up to 25 m to guided rockets fired at a place, `salvo` in `game.gd` 28 m to cruise missiles. Wanted: within 5 m for guided weapons; unguided rockets keep their spread.
3. **C-RAM does not stop cruise missiles.** It may shoot at them, but reaches 2.4 km and they fly 600 m/s: about 4 seconds, one target per gun, against salvos of four. Its radar warns only within 8 km (13 s). `rdo`, `rdn` and base radars never report missiles, only `rds`, C-RAM and vehicle radars do (`watch.gd`).
4. **A flag was wiped out and the player never learned by what.** Suspects: Red's orbital strike (item 12), a cruise salvo, or a ballistic missile. Wanted: a warning for cruise and ballistic missiles, and afterwards a message that says what hit, where, and what was lost.
5. **Satellite pictures show found enemy defences at bases only.** `draw_map` in `hud.gd` loops over `g.sites` for the photographs; use `g.fort.places(t)`. The diamonds (`_found`) already cover flags.
6. **Planes, above all the A-10, fire guided missiles at soldiers.** `ai_weapon` only lowers their value (x .3). Never at soldiers: guns and rockets for them, missiles for vehicles and buildings.
7. **Roads near Sisophon.** Two gaps in `roads.json`: 6.3 km west of the flag (nodes 898 and 899, 376 m apart, 19.7 km by road) and 7 to 8 km east (912 and 925, 1.4 km apart, 14.6 km by road). 62 dead ends on the whole map look like this. `roads.js` is generated: corrections go into a file of their own that the export applies.

**New**

8. **Details of an enemy unit:** type, role, health, weapons with ranges, speed. Right click when no unit is selected, Alt + right click when some are, because right click is their attack order. Only for units Blue sees.
9. **Marks: every unit is a square, every missile a triangle**, aircraft too (`link` in `pilot.gd` has triangles for aircraft and diamonds for enemies, `draw_map` in `hud.gd` triangles for aircraft). Own and enemy differ by colour. Slimmer triangle on incoming missiles (`hud.gd`, line width 3.2, outline 6).
10. **Radars at flags**, so that a flag gets time against cruise missiles: allow `rdo` and `rdn` there, let them find missiles and show those on the map. Today only the small radar may stand at a flag.
11. **No common limit on air defences** (8 at a base, 2 at a flag), a limit for each type instead. Agreed, base / flag: gun 6/3, C-RAM 4/2, HAWK class 3/1, NASAMS class 3/2, Patriot class 2/1, THAAD class 1/0, old radar 1/1, new radar 1/1, jammer 1/1. City defence stays without limits. AI (`WANT`, `_plan`) and window have to follow.
12. **Remove the orbital strike** for both sides, there is no counter to it: `use_ability`, `strike` and `_commander` in `game.gd`, `STRIKES` and `TREE` in `tech.gd`, `STR` and key Z in `command.gd`, HUD, How to play, tests. Old saves may have it researched or queued.
13. **Short-range air-to-air missiles for attack helicopters**, none has them: Stinger (AH-64), TY-90 (Z-10, Z-9W), Igla-V (Ka-52).
14. **Anti-tank missile as an add-on for carriers without one**, for a little supply, like the small radar (`watch.fit`). The Stryker has a Javelin already; the Cold War carriers have none.
15. **Cruise missiles from the ground: a truck and a silo**, both. Today only modern destroyers and the salvo (V) have them. Ballistic missiles exist: ATACMS on HIMARS, PHL-16, Iskander. The `tel` launcher is in Missile hunt only.
16. **Ammunition and condition of own defences at a glance**, at every flag and base: rounds or missiles left, reloading and for how long, health, out of action. Nothing shows the ammunition today; it is in `Ent.sh` (`guns[].left`, `rel`), `da` and `dr` (`shield.gd`, `line` does it for the player's ship) and `ammo`, `rel` of the other defences.
17. **Road editor in Sandbox**, so that the owner can correct roads found while playing: click to connect, delete, and make sharp bends rounder. Changes are kept in the corrections file of item 7 and apply to every mode.
18. **Fire correction:** whoever watches the target makes howitzers, mortars, tank artillery and unguided rockets more accurate, for both sides and the player. Agreed, share of the normal miss that is left at the first / second / third and later salvo: scout, spy drone (any size) or quadcopter 50 / 35 / 25%, watchtower 60 / 45 / 35%, other ground units and helicopters 75 / 60 / 50%, radar against aircraft no help. The best one counts. It must really see the target; when the target drives away or nobody sees it, correction starts again. Today only a scout within 4.5 km helps (`BETTER` .55 in `scope.gd`, `aid`), whether he sees the target or not. The share applies to all of the miss, the aiming error and the spread of the gun (`spread`, `scatter`). Calculated medians without help: 155 mm 50 m for the player, 82 m on a Commander order (sixth shell, 6 km); Grad 89 m and M26 73 m at full range.
19. **Guided 155 / 152 mm shells** for modern howitzers of both sides: Excalibur (US), GP155 (China), Krasnopol (Russia). Agreed: within 5 m, only at a target the side sees, researched, extra supply, only a few per howitzer (proposal: 4).
20. **Light spy drone without an airport**, faster than the quadcopter, a small fixed-wing one from a catapult. The drone team launches it once it is researched, and a launch post for it can be built at every base and flag (window L). It corrects artillery like item 18. Agreed: 30 m/s (quadcopter 18), up to 40 km away (6), sees 4 km (2.5), 20 minutes in the air (8), radio, so jammers stop it; not counted as a unit; research after the quadcopter; post 10 supply, one per base or flag, a lost drone is replaced after 2 minutes. Models: ScanEagle (US), ASN-15 (China), ZALA 421-16E (Russia), check them when building. **The owner does not want to look after it:** it takes off, watches its area, comes back and starts again by itself; it goes to where enemies or the targets of artillery are, keeps seen enemies in view, and stays away from known jammers and air defence. The player may give it a place, but never has to. Test that it really keeps an area watched. The medium and large spy drones (`uav`, `uavl`) still need an airbase.
21. **Medium spy drone faster** (`uav`): 280 km/h on the way, about 220 while it circles; now it flies 200 all the time, and the way from the airbase to the border takes too long. `spd` does not set this: `spy` in `drones.gd` always asks for throttle .6 between `minSpd` 35 and `maxSpd` 70. So `maxSpd` 78 and full throttle until it is near its goal. It has no entry in `flight.js`. Check that it keeps its circle (`orbit`).

**Decided against for now:** limited ammunition for defences (they keep refilling free in 24 to 60 s, `shield.js`), and smoke or active protection of vehicles against anti-tank missiles.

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
tools/spec_tables.mjs   writes the weapon tables in README.md; run it after the export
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
- Adding a unit: add `DEF` entry + `BUILD` model (muzzles in `mz`) + `ORDER`/`MIX`/`NEED`; the spawn menu, HUD and AI pick it up automatically. Adding a weapon: add a `W` entry and reference it from a unit's `w` list.
- Get definitions with `unitDef(team,type)` / `strDef(team,type)`, never `DEF[type]`, or the faction is ignored. Never hard-code a weapon key; use properties (`strat`, `vls`, `ballistic`, `lock`, `k`).
- Passengers have `u.in` set and are left out of `live`. Structures with `def.aux` are point defences: skip them wherever objectives, spawn points or tickets are counted.
- `state` is `menu|spawn|play|dead|end|cmd`. In `cmd` there is no `player`. `rethink(u)` makes a unit choose a new goal; setting `ai.gt=0` alone keeps a long drive going.
- Debug hook: `window.__game` exposes `state, ents, player, projs, deploy, startGame, step, fire, S, TS, POINTS`. Use it with Playwright for headless tests.

## Godot version

`godot/` is GDScript only and has the same modes, arsenals, transports and Commander mode as the Electron game. Unit, weapon, flag and model data are exported, never edited there: change `src/js`, then run `node tools/export_godot.mjs`. Rules (AI, damage, defence) are written twice; Godot-only features need no Electron copy.

- `scripts/game.gd` match, weapons, AI, player, main loop; `command.gd` Commander mode, the camera behind a unit (`cmd.fol`); `missions.gd` artillery and air strikes of the commander (`g.mis`, a unit that fires has a job there and gets its old order back); `howto.gd` the How to play window (F1, `hud.howto`): change its sentences when a rule or number changes; `transport.gd` boarding (by order: `call_up`), supply, repairs, orders, strategy; `world.gd` terrain, roads, scenery; `hunt.gd` Missile hunt (launcher states, cities, search areas); `city.gd` City defence (border, mines and factories, Red's attacks; `g.city`); `sandbox.gd` Sandbox (its window, placing and removing; `g.sand`); `tech.gd` progression (research tree, unit limit, supply income, player points); `save.gd` saved games; `drones.gd` drones, jammers, drone radars, spy drones; `fog.gd` fog texture and last-seen contacts; `wrecks.gd` burnt vehicles, crashing aircraft, ruins; `arty.gd` rocket launcher laying, the arc of rocket artillery, the artillery sight (B) on the map marker or a spotted enemy, tank artillery; `loads.gd` loadouts of jets, bombers and ships (`Ent.kit`); `collide.gd` collisions with scenery, bases and wrecks; `settings.gd` settings window, chosen keys; `repairs.gd` damage to bases, closed runways, repair, bomber targets; `forts.gd` base defences that are researched, bought and placed, `fort_view.gd` their window (key L); `watch.gd` small radars on masts and vehicles, watchtowers, warnings of incoming fire (`g.eye_`, `Ent.radar`); `airops.gd` taxi, takeoff, landing, carriers (`g.ops`, `Ent.op`, `Ent.gnd`); `cargo.gd` transport planes and parachutes (`g.haul`, `Ent.ride`, `Ent.job`, `Ent.fall`); `army_view.gd` list of units and deploy page (keys O and I); `yard.gd` build times and the reserve (`g.yard`); `guide.gd` marker, route, autopilot, compass and signs over flags (`g.guide`); `support.gd` air support for the player, key P (`g.sup_`); `airwar.gd` flares, chaff, jamming, tail guns (`g.war`); `scope.gd` scope and binoculars, hidden snipers, scouts who help artillery (`g.scp`); `navy.gd` boats, sea routes, landings, sea drones (`g.nav`); `shield.gd` automatic defence of ships and bases, every weapon with its own target (`g.shd`, `Ent.sh`); `pilot.gd` the player's target lock (Ctrl), flying, bomb sight, course autopilot and data link (`g.pil`); `squad.gd` soldiers who use their weapons, carriers that let them out (`g.sqd`, `ord.hunt`); `airway.gd` cruising height and the way around air defence (`g.awy`, `Ent.direct`, `Ent.lane`); `convoy.gd` escorts of planes, helicopters, boats and vehicles, formations on the ground (`g.cvy`, `ord.grp`); `raid.gd` kamikaze drones against a list of targets (`g.raid`), `raid_view.gd` their window (key F3); `guard.gd` units that go for enemies inside their own lines (`g.grd`, `Ent.ord.guard`); `roster.gd` new units, retire, upgrade, start without units (`g.ros`); `plan.gd` planned missile attacks (`g.pln`), `plan_view.gd` their window (key F2); `bridges.gd` bridges, slow crossing, supply roads (`g.bri`); `sat.gd` maps that are zoomed in (`g.sat`); `grass.gd` grass (`world.grass`); `hud.gd`, `fx.gd`, `map.gd` (autoload `Map`), `models.gd` (autoload `Models`; detailed models with a far version, painted by `paint.gdshaderinc`, with one shader for still parts, one for turning wheels, one for wrecks and one for cockpit glass), `ent.gd`.
- Read keys with `key(KEY_T)` or `_keydown`, turn the camera by `opt.look(relative)`, and write keys in texts as `opt.t("{T} next")`, or the player's own keys and mouse settings are ignored. A new key also goes into `KEYS` in `settings.gd`.
- Ask `rep.works(e, runway)` or `rep.supplies(team, type, spawn)` before using a building: a living one can be out of action (`e.out`) or have a closed runway or quay (`e.shut`). Pass `damage()` the place and the weapon when hitting buildings.
- Flags on islands have `isl`: units on the ground reach only `nav.reach(u)`, not all of `g.points`. Boats have `d.draft`: ask `nav.boat(u)`, `nav.floats(u, p)`; ships and boats sail along `nav.route`.
- A weapon that waits for a planned attack is not used otherwise: ask `pln.keeps(u, w)` and `pln.busy(u)`. Machine guns only on ships that really carry them, and radar ranges stay as they are (owner; the only change they asked for is the small radar, 10 km for kamikaze drones).
- Loop over `fort.places(team)`, not `sites`, to reach every building: defences at flags are not in `sites`. `e.built` marks a defence that was bought.
- A defence that was seen once stays known: ask `g.fog.known(e)`, never `spotted` alone, before showing an enemy building. Ask `g.cvy.pair(u, v)` who may escort whom and `fort.depot(team, u, r)` where trucks load and vehicles are repaired.
- `g.still` stops the battle while the player keeps giving orders: anything that must stand still belongs in `step()`. Show where a unit goes with `cmd.dest(u)` and `cmd.doing(u)`, which respect the fog of war.
- Rivers: the channel is in the heights, the water has its own level (`Map.river(x, z)`, `Map.NONE` where there is none; `Map.wet(p)`). `Map.gh` is the river bed: use `Map.stand(p)` for the feet or wheels of a unit (bridge deck, ground or floating), `Map.open(p)` for where it can go, `Map.ghw` for ground or water. Bridges are entries of `Map.br`, not entities; `bri.proxy(B, team)` is a stand-in where a weapon needs a target. Income counts `bri.flow(team)`, not flags.
- Entity positions are local to a moving origin (`Map.ox`, `Map.oz`), shifted by `_origin()`. Anything stored for longer (orders, flags, paths) uses world metres.
- An `else` on its own line after an inline nested `if` binds to the innermost `if`. Write nested branches on separate lines.
- Self-test: `tools/.godot/Godot_v4.8-stable_win64_console.exe --path godot --windowed -- --test=travel|squad|convoy|place|supply|raid|across|orders|roster|posts|pilot|bridge|shield|plan|flight|ports|formation|core|sea|yard|hulls|guide|support|grass|trees|missiles|rockets|airwar|escort|navy|navy2|special|special2|rivers|maps|watch|loads|loads2|loads3|transport|command|command2|army|fog|hunt|tech|old_us|old_cn|old_ru|drones|mixed|bases|repair|forts|settings|collide|wrecks|arty|arms|air|cargo|cargo2|save|city|sandbox|battle|perf --shots=dir`. `--size=256` sets the army size for `battle` and `perf`. `travel`, `squad`, `convoy`, `posts`, `pilot` and `bridge` have cases that can run at once (`--case=0..4`, `bridge` `0..3`). Parts can run at the same time, except `perf`, `planeperf` and `modelperf` (and the milliseconds of `grass` and `trees`). `huntsim`, `techsim` and `citysim` play a hunt, a progression match or a City defence without the player, to tune the pace; `shipsim` measures drones against destroyers (`--case=0..9`); `gallery` renders every model of a country (`--fac=`), `look` renders one unit from all sides (`--unit= --fac=`) and `modelperf` measures detailed models; `dronesim` measures drone balance (`--case=036k` picks cases, so they can run at once).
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
