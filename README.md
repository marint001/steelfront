# Steel Front

Single-player 3D military sandbox. Blue Force (you, with or without AI allies) fights Red Force AI across the whole Thailand–Cambodia border: a 542 × 540 km map with 100 km playable on each side, built from real elevation data. You choose which side to defend and which arsenal each army uses: US, Chinese or Russian. Two modes: **Capture points** and **Destroy infrastructure**. Two roles: **fight** as one unit, or **command** the whole army in real time against an AI commander.

## Play

Double-click `SteelFront-0.4.0-portable.exe`. Windows may show a SmartScreen warning because the exe is unsigned: click **More info → Run anyway**.

The Godot version, `SteelFront-Godot-0.11.0.exe`, is the main one now: same map, arsenals and controls, and new features arrive there first. Only the Godot version has:

- **Progression in Capture points.** You start with a few units and Cold War equipment, on a map where most flags are neutral. Press U to choose what your side researches with its supply: tanks, helicopters, jets, ships, their modern replacements, and the strikes. More flags mean more supply and a higher unit limit; lost flags and bases lower the limit, but you keep the technology. All aircraft need research, and combat aircraft stay few until you have modern jets or attack helicopters. When you fight as one unit you also pay for vehicles with points, earned by destroying enemies and taking flags. You choose the army sizes in the menu, from 1 to 256 units per side.
- **All arsenals on one side.** Choose "All" in the menu and your side can use US, Chinese and Russian equipment together; pick the country above the unit list.
- **Detailed models** for every soldier, vehicle, aircraft, ship, drone and building.
- **Tanks as artillery.** When a friend has spotted an enemy, press B, put the crosshair on its marker and shoot over the hills.
- **Recognisable weapons.** Every missile, rocket and bomb has its own model, and the missile camera shows it from close by.
- **Solid world.** Houses, trees, buildings and wrecks stop vehicles, aircraft and shells. Tanks knock trees over, and two tank rounds bring a house down.
- **Real airbases and naval bases**, with a 2.7 km runway and a harbour with piers. Bomb them: three heavy craters close a runway until engineers have filled them, a badly damaged building stops working until it is repaired, and a side without an airbase gets no new jets, bombers or attack helicopters.
- **Base defences you build.** With progression on, bases start with only a basic radar. Press L to buy guns, missile batteries, radars and jammers and place them around your bases (8 each) and flags (2 each). Research unlocks better ones. The enemy does the same.
- **Command screens.** Space pauses the battle while you give orders. O lists all your units, what they do and where they are; click some, then click the map to send them. I deploys new units at the flag or base you choose. M opens a big map with a line to where every unit is going.
- **Real flying.** Planes come out of a hangar, taxi, take off from the runway and land again to rearm. Fighters also fly from aircraft carriers, and radar aircraft see far behind the front.
- **Transport planes.** Select units in Commander mode, press P and click a place: the plane lands at your airbases and drops tanks, trucks and soldiers by parachute anywhere else.
- **Loadouts.** Choose air to air, air to ground, SEAD or mixed for fighters, and similar sets for bombers and ships.
- **Small radars** at bases, flags and on vehicles warn you of drones and aircraft nearby.
- **Wrecks.** Vehicles burn out, aircraft crash, ships sink and buildings collapse.
- **Drones.** A drone team flies FPV drones into tanks, by radio (left click) or on a fiber cable (right click), sends hunter drones after enemy drones (E) and looks around with a quadcopter (C). Infantry carry a quadcopter too (E). When a drone is lost, the next one follows. Jammers stop radio drones but not fiber or kamikaze drones; drone radars, hunters and guns stop those. Kamikaze trucks launch five drones up to 150 km (left click: crosshair, right click: nearest enemy base) and reload at a base. Spy drones watch large areas.
- **Saved games.** Save from the pause screen (Esc) and continue with Load game in the menu. The game also saves by itself every five minutes and when you quit. Missile hunt cannot be saved.
- **Missile hunt.** Hidden mobile launchers behind the front fire at six of your cities. Each launch marks a rough search area (orange circle). Get there, find the launcher and destroy it before it drives to a new hiding place. Destroy them all to win; lose three cities and you lose.
- **Fog of war.** Enemy units appear only while one of your own units sees them. Dark areas on the map are unwatched, hollow red circles show where a lost enemy was last seen, and satellite recon (X) reveals one area. Enemy bases are always known.

F11 toggles fullscreen. H shows controls in-game. The Godot version has a settings menu (main menu and pause screen) for graphics, sound, mouse speed and your own keys.

## Controls

| Action | Keys |
|---|---|
| Move / drive | WASD |
| Aim / look | Mouse |
| Fire weapons 1 / 2 / 3 | Left click / Right click / E |
| Infantry sprint, jump | Shift, Space |
| Helicopter up / down | Space / C |
| Jet throttle, afterburner | W/S, Shift (the jet flies where you look) |
| Flares | F |
| Reload | R |
| Orbital strike / Satellite recon / Cruise missile salvo / Order allies | Z / X / V / Q |
| Full map, minimap zoom, redeploy, mute, pause | M, [ and ], J, N, Esc |
| Missile camera: follow your missile, bomb or shell; next one; follow every shot | T, Tab, Y |
| Steer a point-guided missile while following it | Hold left mouse and move |
| Transports: get in or out, load or unload infantry | G |
| Tank as artillery (Godot) | B, then crosshair on a marked enemy and left mouse; Commander mode: K for selected tanks |
| Long-range air missile (Godot) | C in the F-35 and Su-57 |
| Takeoff and landing by autopilot (Godot) | K in a plane |
| Transport plane (Godot) | G loads, unloads or drops as pilot, boards or jumps as passenger; Commander mode: P for selected units |
| Fly a drone (Godot) | Mouse steers, W/S speed; quadcopter WASD, Space and C; T back to your unit |
| Deployment map | Click a flag or base you hold, scroll to zoom |

### Commander mode

| Action | Input |
|---|---|
| Select | Click or drag a box, on the ground or on the map; the type buttons select all of one kind in the map view |
| Move / attack | Right-click the ground, the map or an enemy |
| Camera | WASD pan, Q/E turn, wheel zoom, middle-drag tilt, click the map to jump |
| Hold, act freely, return to base, unload | H, R, B, G |
| Control one unit yourself, give it back | Enter, J |
| Groups | Ctrl+1–9 to set, 1–9 to select |
| Strikes | Z, X, V, then click the target |
| Speed | + and - (1×, 2×, 4×) |

**Unit freedom** sets how much your units decide themselves. *Strict*: only your orders. *Balanced*: your orders first, then their own judgement. *Free*: your AI commander runs the war and you step in when you want. In all but Strict, damaged units pull back to a base for repairs.

C-RAM, CIWS and SAM point defences guard every base and shoot at incoming missiles, bombs and shells (with progression on in the Godot version, you build them yourself). They do not count as units or objectives. Large salvos get through.

When an enemy missile is tracking you, a red triangle marks each missile on screen (or at the screen edge pointing to it) with its distance, and a warning beep speeds up as it gets closer. A slower tone means an enemy is locking on.

## Develop

```bash
npm install
npm start          # run
npm run dist:win   # build the Windows exe into dist/
npm test           # headless smoke test (needs Chrome or Edge)
npm run test:app   # start the real app and measure frame time
npm run godot      # run the Godot version (see tools/build_godot.mjs for what it needs)
npm run godot:dist # build the Godot exe into dist/
```

See `CLAUDE.md` for the architecture and next steps.

## Data credits

Elevation: Mapzen Terrain Tiles (SRTM, ETOPO1 and others). Borders and lakes: Natural Earth. Towns: GeoNames (CC BY 4.0). Roads: © OpenStreetMap contributors (ODbL). The conflict shown is fictional.
