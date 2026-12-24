# Steel Front

Single-player 3D military sandbox. Blue Force (you, with or without AI allies) fights Red Force AI across the whole Thailand–Cambodia border: a 542 × 540 km map with 100 km playable on each side, built from real elevation data. You choose which side to defend and which arsenal each army uses: US, Chinese or Russian. Two modes: **Capture points** and **Destroy infrastructure**. Two roles: **fight** as one unit, or **command** the whole army in real time against an AI commander.

## Play

Double-click `SteelFront-0.4.0-portable.exe`. Windows may show a SmartScreen warning because the exe is unsigned: click **More info → Run anyway**.

The Godot version, `SteelFront-Godot-0.2.0.exe`, is the main one now: same map, arsenals and controls, and new features arrive there first. Only the Godot version has:

- **Missile hunt.** Hidden mobile launchers behind the front fire at six of your cities. Each launch marks a rough search area (orange circle). Get there, find the launcher and destroy it before it drives to a new hiding place. Destroy them all to win; lose three cities and you lose.
- **Fog of war.** Enemy units appear only while one of your own units sees them. Dark areas on the map are unwatched, hollow red circles show where a lost enemy was last seen, and satellite recon (X) reveals one area. Enemy bases are always known.

F11 toggles fullscreen. H shows controls in-game.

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

C-RAM, CIWS and SAM point defences guard every base and shoot at incoming missiles, bombs and shells. They do not count as units or objectives. Large salvos get through.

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
