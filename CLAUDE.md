# Steel Front: project handoff for Claude Code

Single-player 3D military sandbox, inspired by sandbox war games like Neo Warfare X but fully original. The player fights as Blue Force, alone or with AI allies, against a Red Force AI. Each side uses a US, Chinese or Russian arsenal. The player fights as one unit or commands the whole army (Commander mode). It ships as a native desktop app (Windows .exe) built with Electron around a Three.js game.

**Start here:** `docs/HANDOFF.md` has the current state, the owner's decisions, the plans for progression and drones, and the open questions.

## Goals from the owner (keep these in mind)

- A desktop game that runs on the owner's PC as an .exe. Not a browser game.
- Single player: "me vs AI" or "me + AI allies vs AI".
- Modes: capture points, destroy enemy infrastructure, and missile hunt (Godot only). No new modes for now; make these deeper.
- The normal mode needs progression: no latest technology and no full army at the start. Planned, not built.
- Drones wanted: recon, cheap FPV, long-range one-way attack, large spy drone. Planned, not built.
- US, Chinese and Russian arsenals: ground, transports, air defense, air force, navy, space, missiles, bombs, artillery. Keep unit and weapon data table-driven.
- Point defences (C-RAM, CIWS, SAMs) protect bases but are never counted as units or objectives.
- The owner loves following missiles, bombs and shells with the camera to see whether they hit.
- Commander mode: the owner commands one side in real time, an AI commands the other, and the owner's units may also decide for themselves.
- Slow ground travel is fine for the owner; do not shrink distances.
- **The Godot 4 version in `godot/` is the main one** (the owner prefers it). New modes and features go there; the Electron game stays as the source of the shared tables and models.
- Fog of war: never show an enemy unit that Blue has not spotted (`spotted[0]`), in any view, list or message.
- Big map: the entire Thailand–Cambodia border with 100 km on each side, real geography, fought over as one map (no sectors). The owner explicitly wants this full scale.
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
npm run godot:dist     # re-export its data, then dist/SteelFront-Godot-<version>.exe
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
src/js/core.js          helpers, settings `S`, tables `W` (weapons), `DMUL`, `DEF` (units), `ORDER`, `MIX`, `NEED`, `SDEF`, `TEAM`
src/js/factions.js      arsenals: weapon variants, `FAC` (per-faction overrides of `DEF`/`SDEF`), `unitDef(team,type)`, `strDef`, `COST`
src/js/map.js           data decode, `getH` (THE height function), `hRaw` (cheap), `inBounds`, `losClear`, `colorAt`, layout tables `FLAGS_DEF` / `SITES_DEF` (lat/lon)
src/js/render.js        renderer (logarithmic depth), sky, sun, view distance that grows with altitude
src/js/terrain.js       quadtree LOD terrain, water, streamed trees/palms/houses, map images
src/js/roads.js         road graph `RD`, `nearestRoad`, `roadRoute` (A*), `onRoad`, road surfaces, `drawRoads` for maps
src/js/models.js        `BUILD.<unit>(team)`, `BUILD_F.<faction>.<unit>`, `SBUILD.<structure>(team)`; use `buildUnit(type,team)`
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
tools/export_godot.mjs  writes godot/data (heights, cover, roads, models, all tables) from the Electron game
godot/                  the Godot 4.8 version, see below
legacy/                 the old single-file 4 km version, for reference
```

### Map facts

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

- `scripts/game.gd` match, weapons, AI, player, main loop; `command.gd` Commander mode; `transport.gd` boarding, supply, repairs, orders, strategy; `world.gd` terrain, roads, scenery; `hunt.gd` Missile hunt (launcher states, cities, search areas); `fog.gd` fog texture and last-seen contacts; `hud.gd`, `fx.gd`, `map.gd` (autoload `Map`), `models.gd` (autoload `Models`), `ent.gd`.
- Entity positions are local to a moving origin (`Map.ox`, `Map.oz`), shifted by `_origin()`. Anything stored for longer (orders, flags, paths) uses world metres.
- An `else` on its own line after an inline nested `if` binds to the innermost `if`. Write nested branches on separate lines.
- Self-test: `tools/.godot/Godot_v4.8-stable_win64_console.exe --path godot --windowed -- --test=core|transport|command|fog|hunt|battle|perf --shots=dir`. Parts can run at the same time, except `perf`. `huntsim` plays a hunt without the player, to tune its pace.
- `Ent.extra` marks units outside the normal army (launchers and their guards): not counted, not replaced. `Ent.stealth` scales how far away a unit is spotted.

## Testing

`tests/smoke.mjs` runs independent parts at once: `boot`, `units`, `units2`, `factions`, `missile` (the must-keep missile warning), `scenery`, `scenery2`, `defence`, `transport`, `shotcam`, `command`, `battle`, `cmdbattle`, `destroy`. Run one with `node tests/smoke.mjs battle`; add `--shots=dir` for screenshots. `tests/electron.mjs` checks the real app and takes an optional packaged .exe path.

## Known limitations / good next tasks

1. **Progression, drones, better models.** See `docs/HANDOFF.md`. The owner does not want more modes for now.
2. **AI pathfinding off the roads.** Long drives follow the road network; the last stretch is a straight line that only dodges water and steep steps.
3. **No collisions** with trees, houses or buildings. Aircraft fly through structures.
4. **Hit volumes are spheres.** Long ships and runways are approximated poorly.
5. **Graphics settings menu**: shadow quality, tree count, render scale, FOV, mouse sensitivity, volume, key rebinding. All of these are constants for now.
6. **Three.js upgrade** (r128 → current). Newer versions dropped the UMD build and changed colour management, so lighting will need retuning.
7. **More content.** More factions (add an entry to `FAC`), more maps (see `tools/build_map.py`), weather and night.
8. **Polish.** Real audio samples, damage states and smoke on damaged vehicles, ejecting from aircraft, entering and exiting vehicles as infantry, kill streak and score screen.
9. **Two engines.** Both versions are kept for now. Don't drop one without asking the owner first.
