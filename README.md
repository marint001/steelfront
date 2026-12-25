# Steel Front

Single-player 3D military sandbox. Blue Force (you, with or without AI allies) fights Red Force AI across the whole Thailand–Cambodia border: a 542 × 540 km map with 100 km playable on each side, built from real elevation data. You choose which side to defend and which arsenal each army uses: US, Chinese or Russian. Two modes: **Capture points** and **Destroy infrastructure**. Two roles: **fight** as one unit, or **command** the whole army in real time against an AI commander.

## Play

Double-click `SteelFront-0.4.0-portable.exe`. Windows may show a SmartScreen warning because the exe is unsigned: click **More info → Run anyway**.

The Godot version, `SteelFront-Godot-0.12.0.exe`, is the main one now: same map, arsenals and controls, and new features arrive there first. Only the Godot version has:

- **Progression in Capture points.** You start with a few units and Cold War equipment, on a map where most flags are neutral. Press U to choose what your side researches with its supply: tanks, helicopters, jets, ships, their modern replacements, and the strikes. More flags mean more supply and a higher unit limit; lost flags and bases lower the limit, but you keep the technology. All aircraft need research, and combat aircraft stay few until you have modern jets or attack helicopters. When you fight as one unit you also pay for vehicles with points, earned by destroying enemies and taking flags. You choose the army sizes in the menu, from 1 to 256 units per side.
- **Finding your way.** A compass at the top of the screen, signs with the real name, owner and distance over the capture points, and a marker you put on the map (M, then click) with the route to it. Press K and your vehicle or helicopter goes there by itself, by road, while you look around and shoot.
- **Air support.** Press P and the nearest free planes or attack helicopters of your side attack what is at your crosshair.
- **Radar and stealth.** An F-35, J-20, Su-57 or B-2 is found much later than an old plane, and every fighter has its own radar range (see the aircraft table below).
- **Build times and a reserve.** New units take 10 seconds (soldiers) to 90 seconds (large planes and carriers) to build. In Commander mode you can build some in advance on the deploy page (I): when a unit is lost, one of the same type from the reserve takes its place at once.
- **Living countryside.** Grass, sugar palms between the rice fields, coconut trees in villages and on beaches, and soldiers whose legs move.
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

F11 toggles fullscreen. H shows controls in-game. The Godot version has a settings menu (main menu and pause screen) for graphics (quality, grass, view distance, shadows and more), what is on the screen (frame rate, compass, signs), sound, mouse speed and your own keys.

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
| Full map, minimap zoom, change your unit, mute, pause | M, [ and ], J, N, Esc |
| Put a marker on the map (Godot) | M, then click; right click removes it, drag moves the map, wheel zooms |
| Drive or fly to the marker by itself (Godot) | K; any of WASD takes over. Without a marker it goes to the nearest flag you can take |
| Missile camera: follow your missile, bomb or shell; next one; follow every shot | T, Tab, Y |
| Steer a point-guided missile while following it | Hold left mouse and move |
| Call air support to the crosshair (Godot) | P |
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

## Weapons

These are the numbers the game uses, not official data. How to read them:

- **Turn in G** is how hard a weapon can turn at top speed (bombs: at 900 km/h). Missiles in the game turn much harder than real ones: a real short-range air missile manages roughly 40 to 60 G, a real fighter about 9 G.
- **Damage** is before armour. Rifle and machine gun bullets do almost nothing to tanks and ships, cannon shells a quarter to tanks, anti-tank weapons 20% more to tanks and half to ships and buildings. Bombs and other high explosive do full damage to everything.
- **Blast radius** is how far the explosion reaches. Damage falls to zero at its edge.
- **Range** is the longest shot. The computer fires at 60 to 80% of it.
- **Flares** (F) draw off most missiles within 1.8 km.

<!-- weapons:start, made by tools/spec_tables.mjs -->

### Air-to-air and surface-to-air missiles

| Weapon | Range | Top speed | Damage | Blast radius | Turn rate | Turn in G | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|---|---|
| SM-2 interceptor | 60 km | 4320 km/h | 800 | 12 m | 172°/s | 367 G | Locks aircraft | 6, 20 s | US: Arleigh Burke DDG |
| HHQ-9B SAM | 60 km | 4320 km/h | 800 | 12 m | 172°/s | 367 G | Locks aircraft | 6, 20 s | China: Type 055 Destroyer |
| 48N6 missile | 55 km | 4680 km/h | 900 | 10 m | 201°/s | 464 G | Locks aircraft | 4, 12 s | Russia: S-400 Battery |
| 9M96 Redut SAM | 50 km | 4320 km/h | 800 | 12 m | 172°/s | 367 G | Locks aircraft | 6, 20 s | Russia: Admiral Gorshkov |
| HQ-9B missile | 45 km | 4680 km/h | 900 | 10 m | 201°/s | 464 G | Locks aircraft | 4, 12 s | China: HQ-9B Battery |
| Patriot PAC-3 | 40 km | 4680 km/h | 900 | 10 m | 201°/s | 464 G | Locks aircraft | 4, 12 s | US: Patriot Battery |
| PL-15 long-range missile | 40 km | 4320 km/h | 650 | 8 m | 138°/s | 294 G | Locks aircraft | 4, 22 s | China: J-20A |
| R-77M missile | 38 km | 4320 km/h | 650 | 8 m | 138°/s | 294 G | Locks aircraft | 4, 22 s | Russia: Su-57 |
| AIM-120D AMRAAM | 38 km | 4320 km/h | 620 | 8 m | 138°/s | 294 G | Locks aircraft | 4, 22 s | US: F-35A Lightning II |
| SM-1 interceptor | 30 km | 3420 km/h | 650 | 12 m | 172°/s | 291 G | Locks aircraft | 4, 20 s | US: Charles F. Adams DDG |
| RIM-162 ESSM | 27 km | 4320 km/h | 560 | 12 m | 172°/s | 367 G | Locks aircraft | 8, 20 s | US: Nimitz-class Carrier |
| HQ-2 missile | 24 km | 3420 km/h | 900 | 20 m | 86°/s | 145 G | Locks aircraft | 2, 36 s | China: HQ-2 Battery |
| S-75 missile | 24 km | 3420 km/h | 900 | 20 m | 86°/s | 145 G | Locks aircraft | 2, 36 s | Russia: S-75 Dvina Battery |
| MIM-23 HAWK | 24 km | 3060 km/h | 600 | 14 m | 120°/s | 182 G | Locks aircraft | 3, 32 s | US: HAWK Battery |
| NASAMS AMRAAM | 20 km | 3600 km/h | 650 | 9 m | 195°/s | 347 G | Locks aircraft | 6, 18 s | US: NASAMS |
| HQ-16 missile | 20 km | 3600 km/h | 650 | 9 m | 195°/s | 347 G | Locks aircraft | 6, 18 s | China: HQ-16 |
| AIM-7E Sparrow | 20 km | 3600 km/h | 560 | 9 m | 97°/s | 173 G | Locks aircraft | 4, 25 s | US: F-4E Phantom II |
| AIM-9X Sidewinder | 15 km | 3240 km/h | 650 | 8 m | 229°/s | 367 G | Locks aircraft | 4, 15 s | US: F-35A Lightning II |
| PL-10 dogfight missile | 15 km | 3240 km/h | 650 | 8 m | 229°/s | 367 G | Locks aircraft | 4, 15 s | China: J-20A |
| M-1 Volna SAM | 15 km | 3420 km/h | 560 | 12 m | 172°/s | 291 G | Locks aircraft | 4, 20 s | Russia: Kashin-class Destroyer |
| 3K95 Kinzhal | 15 km | 4320 km/h | 520 | 12 m | 172°/s | 367 G | Locks aircraft | 8, 18 s | Russia: Admiral Kuznetsov |
| R-74 missile | 14 km | 3240 km/h | 650 | 8 m | 264°/s | 422 G | Locks aircraft | 4, 15 s | Russia: Su-57 |
| Tor-M2 missile | 14 km | 3600 km/h | 650 | 9 m | 195°/s | 347 G | Locks aircraft | 8, 18 s | Russia: Tor-M2 |
| HHQ-7 SAM | 12 km | 3420 km/h | 480 | 12 m | 172°/s | 291 G | Locks aircraft | 8, 20 s | China: Type 051 Destroyer |
| HHQ-10 | 12 km | 4320 km/h | 480 | 12 m | 172°/s | 367 G | Locks aircraft | 12, 18 s | China: Fujian Carrier |
| 57E6 SAM | 9 km | 3240 km/h | 520 | 5 m | 183°/s | 294 G | Locks aircraft | 6, 12 s | Russia: Pantsir-S1 |
| AIM-9 Sidewinder | 7 km | 2700 km/h | 520 | 8 m | 138°/s | 183 G | Locks aircraft | 4, 15 s | US: F-4E Phantom II |
| PL-5 missile | 7 km | 2700 km/h | 520 | 8 m | 138°/s | 183 G | Locks aircraft | 2, 12 s | China: J-7 II |
| R-13M missile | 7 km | 2700 km/h | 520 | 8 m | 138°/s | 183 G | Locks aircraft | 4, 15 s | Russia: MiG-21bis |
| R-60 missile | 6.5 km | 2880 km/h | 420 | 6 m | 195°/s | 277 G | Locks aircraft | 4, 15 s | Russia: MiG-21bis |
| FN-16 SAM | 4.8 km | 2340 km/h | 450 | 5 m | 183°/s | 212 G | Locks aircraft | 4, 8 s | China: Type 625E |
| Stinger SAM | 4.5 km | 2340 km/h | 450 | 5 m | 183°/s | 212 G | Locks aircraft | 4, 8 s | US: M-SHORAD Stryker |

### Anti-tank, air-to-ground and anti-ship missiles

| Weapon | Range | Top speed | Damage | Blast radius | Turn rate | Turn in G | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|---|---|
| Kh-32 anti-ship missile | 60 km | 3600 km/h | 1900 | 22 m | 63°/s | 112 G | Locks ships and buildings | 2, 70 s | Russia: Tu-22M3 |
| Maritime Strike Tomahawk | 60 km | 1080 km/h | 1800 | 22 m | 69°/s | 37 G | Locks ships and buildings | 6, 70 s | US: Arleigh Burke DDG |
| AGM-158C LRASM | 60 km | 1188 km/h | 1700 | 20 m | 80°/s | 47 G | Locks ships and buildings | 2, 60 s | US: B-2 Spirit |
| YJ-12 anti-ship missile | 55 km | 3240 km/h | 1700 | 20 m | 69°/s | 110 G | Locks ships and buildings | 2, 65 s | China: H-6K |
| YJ-18A anti-ship missile | 55 km | 1872 km/h | 1700 | 20 m | 69°/s | 64 G | Locks ships and buildings | 6, 70 s | China: Type 055 Destroyer |
| 3M-54 Kalibr anti-ship | 55 km | 1872 km/h | 1700 | 20 m | 69°/s | 64 G | Locks ships and buildings | 6, 70 s | Russia: Admiral Gorshkov |
| HY-2 anti-ship missile | 35 km | 1080 km/h | 1800 | 16 m | 69°/s | 37 G | Locks ground targets | 3, 50 s | China: Type 051 Destroyer |
| P-15 Termit missile | 32 km | 1080 km/h | 1700 | 16 m | 69°/s | 37 G | Locks ground targets | 4, 50 s | Russia: Kashin-class Destroyer |
| Kh-58UShK anti-radar missile | 32 km | 4320 km/h | 1000 | 15 m | 103°/s | 220 G | Homes on radars | 4, 55 s | Russia: Su-57 |
| Harpoon anti-ship missile | 30 km | 1080 km/h | 1300 | 16 m | 92°/s | 49 G | Locks ground targets | 4, 50 s | US: Charles F. Adams DDG |
| AGM-88G AARGM-ER | 30 km | 3960 km/h | 900 | 14 m | 115°/s | 224 G | Homes on radars | 4, 50 s | US: F-35A Lightning II |
| LD-10 anti-radar missile | 28 km | 4140 km/h | 850 | 13 m | 115°/s | 234 G | Homes on radars | 4, 50 s | China: J-20A |
| Kh-38M missile | 14 km | 2232 km/h | 1150 | 11 m | 115°/s | 126 G | Locks ground targets | 4, 40 s | Russia: Su-57 |
| AGM-45 Shrike | 14 km | 2520 km/h | 650 | 12 m | 80°/s | 100 G | Homes on radars | 4, 50 s | US: F-4E Phantom II |
| GBU-53/B StormBreaker | 12 km | 972 km/h | 600 | 7 m | 103°/s | 50 G | Locks ground targets | 8, 40 s | US: F-35A Lightning II |
| TL-20 small guided bomb | 11.5 km | 972 km/h | 600 | 7 m | 103°/s | 50 G | Locks ground targets | 8, 40 s | China: J-20A |
| Vikhr missiles | 9 km | 2016 km/h | 900 | 7 m | 149°/s | 148 G | Locks ground targets | 12, 20 s | Russia: Ka-52 Alligator |
| AGM-65 Maverick | 9 km | 1224 km/h | 900 | 8 m | 126°/s | 76 G | Locks ground targets | 4, 35 s | US: F-4E Phantom II |
| Hellfire missiles | 8 km | 1512 km/h | 900 | 7 m | 149°/s | 111 G | Locks ground targets | 8, 20 s | US: AH-64E Apache |
| AKD-10 missiles | 8 km | 1512 km/h | 900 | 7 m | 149°/s | 111 G | Locks ground targets | 8, 20 s | China: Z-10ME |
| Refleks gun-launched missile | 5 km | 1512 km/h | 820 | 7 m | 149°/s | 111 G | Locks ground targets | 2, 18 s | Russia: T-90M |
| Kornet AT missile | 4.5 km | 1008 km/h | 1000 | 6 m | 149°/s | 74 G | Locks ground targets | 1, 7 s | Russia: Rifleman |
| Shturm missiles | 4.5 km | 1440 km/h | 700 | 7 m | 103°/s | 73 G | Locks ground targets | 4, 24 s | Russia: Mi-24D Hind |
| TOW missiles | 3.5 km | 1008 km/h | 700 | 7 m | 103°/s | 51 G | Locks ground targets | 8, 24 s | US: AH-1 Cobra |
| HJ-8 missiles | 3.2 km | 1008 km/h | 700 | 7 m | 103°/s | 51 G | Locks ground targets | 4, 24 s | China: Z-9W |
| HJ-12 AT missile | 3 km | 684 km/h | 900 | 6 m | 149°/s | 50 G | Locks ground targets | 1, 7 s | China: Rifleman |
| Javelin AT missile | 2.5 km | 684 km/h | 900 | 6 m | 149°/s | 50 G | Locks ground targets | 1, 7 s | US: Rifleman |

### Cruise missiles, ballistic missiles and guided rockets

| Weapon | Range | Top speed | Damage | Blast radius | Turn rate | Turn in G | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|---|---|
| Tomahawk cruise missile | 300 km | 2160 km/h | 2500 | 38 m | 63°/s | 67 G | Flies to the point you aim at | 4, 55 s | US: Arleigh Burke DDG |
| CJ-10 cruise missile | 300 km | 2160 km/h | 2500 | 38 m | 63°/s | 67 G | Flies to the point you aim at | 4, 55 s | China: Type 055 Destroyer |
| Kalibr cruise missile | 300 km | 2160 km/h | 2500 | 38 m | 63°/s | 67 G | Flies to the point you aim at | 4, 55 s | Russia: Admiral Gorshkov |
| 750mm ballistic missile | 150 km | 4680 km/h | 2500 | 40 m | 74°/s | 172 G | Flies to the point you aim at | 1, 48 s | China: PHL-16 |
| Iskander-M missile | 150 km | 5400 km/h | 2400 | 40 m | 74°/s | 199 G | Flies to the point you aim at | 1, 46 s | Russia: Tornado-S / Iskander |
| ATACMS ballistic missile | 120 km | 4680 km/h | 2200 | 40 m | 74°/s | 172 G | Flies to the point you aim at | 1, 40 s | US: M142 HIMARS |
| 370mm guided rockets | 60 km | 2880 km/h | 900 | 28 m | 86°/s | 122 G | Flies to the point you aim at | 4, 18 s | China: PHL-16 |
| 300mm Tornado-S rockets | 50 km | 2880 km/h | 720 | 26 m | 86°/s | 122 G | Flies to the point you aim at | 12, 24 s | Russia: Tornado-S / Iskander |
| GMLRS rockets | 40 km | 2880 km/h | 650 | 24 m | 86°/s | 122 G | Flies to the point you aim at | 6, 14 s | US: M142 HIMARS |
| M26 rockets | 30 km | 2880 km/h | 420 | 26 m | 86°/s | 122 G | Flies to the point you aim at | 12, 26 s | US: M270 MLRS |
| 122mm Grad rockets | 20 km | 2880 km/h | 260 | 20 m | 86°/s | 122 G | Flies to the point you aim at | 40, 40 s | Russia: BM-21 Grad |
| 122mm Type 81 rockets | 18 km | 2880 km/h | 260 | 20 m | 86°/s | 122 G | Flies to the point you aim at | 40, 40 s | China: Type 81 Rocket Truck |

### Bombs

| Weapon | Range | Damage | Blast radius | Turn rate | Turn in G | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|---|
| GBU-57 bunker buster | 3 km | 6000 | 45 m | 34°/s | 15 G | Flies to the point you aim at | 2, 45 s | US: B-2 Spirit |
| FAB-3000 glide bomb | 3 km | 4800 | 60 m | 34°/s | 15 G | Flies to the point you aim at | 2, 45 s | Russia: Tu-22M3 |
| LS-500J guided bomb | 3 km | 2600 | 34 m | 34°/s | 15 G | Flies to the point you aim at | 4, 35 s | China: H-6K |
| LS-6 guided bomb | 3 km | 1600 | 32 m | 40°/s | 18 G | Flies to the point you aim at | 2, 20 s | China: J-20A |
| Mk 84 bombs | 3 km | 1500 | 30 m | – | falls free | Unguided | 16, 25 s | US: B-2 Spirit |
| KAB-500S guided bomb | 3 km | 1500 | 32 m | 40°/s | 18 G | Flies to the point you aim at | 2, 20 s | Russia: Su-57 |
| FAB-500 bombs | 3 km | 1500 | 30 m | – | falls free | Unguided | 18, 25 s | Russia: Tu-22M3 |
| GBU-32 JDAM, 1,000 lb | 3 km | 1050 | 26 m | 46°/s | 20 G | Flies to the point you aim at | 4, 24 s | US: F-35A Lightning II, B-2 Spirit |
| 250 kg bombs | 3 km | 900 | 22 m | – | falls free | Unguided | 28, 25 s | China: H-6K |
| 250 kg bombs | 3 km | 800 | 21 m | – | falls free | Unguided | 2, 14 s | China: J-7 II |
| 250 kg bomb load | 3 km | 800 | 21 m | – | falls free | Unguided | 36, 35 s | China: H-6A |
| FAB-250 bombs | 3 km | 800 | 21 m | – | falls free | Unguided | 4, 14 s | Russia: MiG-21bis |
| FAB-250 bomb load | 3 km | 800 | 21 m | – | falls free | Unguided | 34, 35 s | Russia: Tu-16 Badger |
| Mk 82 bombs | 3 km | 700 | 20 m | – | falls free | Unguided | 6, 20 s | US: F-4E Phantom II |
| Mk 82 bomb load | 3 km | 700 | 20 m | – | falls free | Unguided | 40, 35 s | US: B-52D Stratofortress |

### Drones

| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|
| LUCAS kamikaze drone | 150 km | 270 km/h | 700 | 16 m | Flies to the point you aim at | 5, 45 s | US: LUCAS Drone Truck |
| ASN-301 kamikaze drone | 150 km | 270 km/h | 700 | 16 m | Flies to the point you aim at | 5, 45 s | China: ASN-301 Drone Truck |
| Geran-2 kamikaze drone | 150 km | 270 km/h | 700 | 16 m | Flies to the point you aim at | 5, 45 s | Russia: Geran-2 Drone Truck |
| FPV drone | 7 km | 137 km/h | 700 | 4 m | Flown by hand | 6, 60 s | US: Drone Team; China: Drone Team; Russia: Drone Team |
| Recon quadcopter | 6 km | 65 km/h | 0 | – | Flown by hand | 2, 120 s | US: Rifleman, Drone Team, Rifleman, M16; China: Rifleman, Drone Team, Rifleman, Type 56; Russia: Rifleman, Drone Team, Rifleman, AKM |
| Fiber FPV drone | 5 km | 112 km/h | 650 | 4 m | Flown by hand on a cable | 3, 90 s | US: Drone Team; China: Drone Team; Russia: Drone Team |
| Hunter drone | 4 km | 252 km/h | 0 | – | Flown by hand | 4, 45 s | US: Drone Team, M-LIDS Drone Radar; China: Drone Team, Drone Radar Truck; Russia: Drone Team, Garmoshka Drone Radar |

### Tank guns and artillery

| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|
| 130mm naval gun | 15 km | 2880 km/h | 480 | 16 m | Unguided | 20, 6 s | China: Type 055 Destroyer |
| 130mm A-192 gun | 15 km | 2880 km/h | 480 | 16 m | Unguided | 20, 6 s | Russia: Admiral Gorshkov |
| 5-inch naval gun | 15 km | 2880 km/h | 420 | 14 m | Unguided | 20, 6 s | US: Arleigh Burke DDG |
| 152mm howitzer 2S35 | 14 km | 1872 km/h | 600 | 22 m | Arcs over hills | 1, one every 4.4 s | Russia: 2S35 Koalitsiya-SV |
| 155mm howitzer PLZ-05 | 13 km | 1872 km/h | 600 | 22 m | Arcs over hills | 1, one every 5 s | China: PLZ-05A |
| Twin 130mm gun | 13 km | 2880 km/h | 400 | 14 m | Unguided | 20, 6 s | China: Type 051 Destroyer |
| 5-inch Mk 42 gun | 13 km | 2880 km/h | 380 | 14 m | Unguided | 20, 6 s | US: Charles F. Adams DDG |
| 155mm howitzer | 12 km | 1872 km/h | 600 | 22 m | Arcs over hills | 1, one every 5 s | US: M109A7 Paladin |
| Twin 76mm AK-726 | 11 km | 2880 km/h | 240 | 10 m | Unguided | 20, 6 s | Russia: Kashin-class Destroyer |
| 152mm howitzer D-22 | 9.8 km | 1620 km/h | 500 | 20 m | Arcs over hills | 1, one every 7.5 s | Russia: 2S3 Akatsiya |
| 152mm howitzer PL-66 | 9.5 km | 1620 km/h | 500 | 20 m | Arcs over hills | 1, one every 7 s | China: Type 83 SPG |
| 155mm howitzer M185 | 9 km | 1620 km/h | 480 | 20 m | Arcs over hills | 1, one every 7 s | US: M109A3 |
| 125mm ZPT-98 gun | 3 km | 5040 km/h | 720 | 6 m | Unguided | 1, one every 3.5 s | China: Type 99A |
| 120mm main gun | 3 km | 5040 km/h | 700 | 6 m | Unguided | 1, one every 3.5 s | US: M1A2 Abrams |
| 125mm 2A46M gun | 3 km | 5040 km/h | 700 | 6 m | Unguided | 1, one every 3.5 s | Russia: T-90M |
| 115mm U-5TS gun | 2.3 km | 5220 km/h | 500 | 6 m | Unguided | 1, one every 5 s | Russia: T-62 |
| 105mm M68 gun | 2.3 km | 4680 km/h | 480 | 6 m | Unguided | 1, one every 4.5 s | US: M60A3 Patton |
| 100mm Type 69 gun | 2.2 km | 4680 km/h | 440 | 6 m | Unguided | 1, one every 4.5 s | China: Type 69-II |

### Unguided rockets

| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|
| 90mm rockets | 4 km | 2520 km/h | 230 | 9 m | Unguided | 14, 10 s | China: Z-10ME |
| S-8 80mm rockets | 4 km | 2520 km/h | 200 | 9 m | Unguided | 20, 10 s | Russia: Ka-52 Alligator |
| Hydra 70 rockets | 4 km | 2520 km/h | 180 | 9 m | Unguided | 19, 10 s | US: AH-64E Apache, AH-1 Cobra |
| 57mm rockets | 4 km | 2520 km/h | 110 | 9 m | Unguided | 32, 10 s | China: Z-9W, J-7 II |
| S-5 57mm rockets | 4 km | 2520 km/h | 110 | 9 m | Unguided | 64, 10 s | Russia: Mi-24D Hind, MiG-21bis |
| RPG-7 | 400 m | 1080 km/h | 500 | 4 m | Unguided | 1, 5 s | Russia: Rifleman, AKM |
| Type 69 RPG | 400 m | 1080 km/h | 480 | 4 m | Unguided | 1, 5 s | China: Rifleman, Type 56 |
| M72 LAW | 400 m | 1080 km/h | 420 | 4 m | Unguided | 1, 6 s | US: Rifleman, M16 |

### Machine guns and cannons

| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|
| Twin 37mm gun | 2.6 km | 3600 km/h | 48 | 2 m | Unguided | 40, 4 s | China: Type 74 Twin 37mm Gun |
| Twin 23mm ZU-23-2 | 2.4 km | 3600 km/h | 22 | 2 m | Unguided | 100, 4 s | Russia: ZU-23-2 Gun |
| Twin 37mm gun | 2.2 km | 3600 km/h | 48 | 2 m | Unguided | 40, 4 s | China: PGZ-88 |
| Palma 30mm CIWS | 2.2 km | 3960 km/h | 44 | – | Unguided | 120, 4 s | Russia: Palma CIWS |
| LD-2000 30mm CIWS | 2.2 km | 3960 km/h | 42 | – | Unguided | 120, 4 s | China: LD-2000 CIWS |
| 20mm CIWS | 2.2 km | 3960 km/h | 34 | – | Unguided | 120, 4 s | US: C-RAM Centurion |
| 20mm Vulcan | 2.2 km | 3600 km/h | 26 | 2 m | Unguided | 120, 4 s | US: M167 Vulcan Gun |
| 30mm cannon | 2 km | 3600 km/h | 45 | 2 m | Unguided | 60, 4 s | US: M-SHORAD Stryker |
| Twin 30mm 2A38M | 2 km | 3600 km/h | 45 | 2 m | Unguided | 100, 4 s | Russia: Pantsir-S1 |
| 25mm gatling | 2 km | 3600 km/h | 30 | 2 m | Unguided | 120, 4 s | China: Type 625E |
| 30mm 2A72 cannon | 1.9 km | 3240 km/h | 53 | – | Unguided | 60, 5 s | Russia: BTR-82A |
| Quad 23mm AZP-23 | 1.9 km | 3600 km/h | 22 | 2 m | Unguided | 200, 4 s | Russia: ZSU-23-4 Shilka |
| 30mm GSh-30-1 | 1.8 km | 3960 km/h | 75 | 2 m | Unguided | 120, 8 s | Russia: Su-57 |
| 25mm GAU-22 cannon | 1.8 km | 3960 km/h | 55 | 2 m | Unguided | 180, 8 s | US: F-35A Lightning II |
| 20mm Vulcan | 1.8 km | 3600 km/h | 26 | 2 m | Unguided | 120, 4 s | US: M163 Vulcan |
| 30mm 2A42 cannon | 1.5 km | 2880 km/h | 46 | 2 m | Unguided | 100, 5 s | Russia: Ka-52 Alligator |
| 30mm chain gun | 1.5 km | 2880 km/h | 40 | 2 m | Unguided | 100, 5 s | US: AH-64E Apache |
| 23mm chain gun | 1.5 km | 2880 km/h | 32 | 2 m | Unguided | 100, 5 s | China: Z-10ME |
| KPVT 14.5mm | 1.5 km | 3240 km/h | 30 | – | Unguided | 100, 5 s | Russia: BTR-60PB |
| M2 .50 cal | 1.5 km | 3240 km/h | 24 | – | Unguided | 100, 5 s | US: Humvee, TEWS Stryker Jammer, M-LIDS Drone Radar, M1126 Stryker, M113 APC |
| QJZ-89 12.7mm | 1.5 km | 3240 km/h | 24 | – | Unguided | 100, 5 s | China: Dongfeng Mengshi, EW Jammer Truck, Drone Radar Truck, Type 08 Carrier |
| Kord 12.7mm | 1.5 km | 3240 km/h | 24 | – | Unguided | 100, 5 s | Russia: GAZ Tigr, R-330Zh Zhitel Jammer, Garmoshka Drone Radar |
| Type 54 12.7mm | 1.5 km | 3240 km/h | 24 | – | Unguided | 100, 5 s | China: Type 63 APC |
| 20mm M61 cannon | 1.4 km | 3960 km/h | 38 | 2 m | Unguided | 180, 8 s | US: F-4E Phantom II |
| 30mm Type 30-1 cannon | 1.3 km | 3960 km/h | 60 | 2 m | Unguided | 60, 8 s | China: J-7 II |
| 23mm GSh-23L cannon | 1.3 km | 3960 km/h | 42 | 2 m | Unguided | 100, 8 s | Russia: MiG-21bis |
| 23mm gun pods | 1.3 km | 2880 km/h | 28 | 2 m | Unguided | 100, 5 s | China: Z-9W |
| 20mm M197 cannon | 1.3 km | 2880 km/h | 26 | 2 m | Unguided | 100, 5 s | US: AH-1 Cobra |
| 12.7mm YakB gun | 1.3 km | 2880 km/h | 18 | 2 m | Unguided | 200, 5 s | Russia: Mi-24D Hind |
| 12.7mm door gun | 1 km | 3060 km/h | 18 | – | Unguided | 200, 6 s | China: Z-5 |
| 12.7mm belly gun | 1 km | 3060 km/h | 18 | – | Unguided | 200, 6 s | Russia: Mi-4 |
| M134 minigun | 1 km | 3060 km/h | 14 | – | Unguided | 300, 6 s | US: UH-60 Black Hawk |
| 7.62mm door guns | 1 km | 3060 km/h | 14 | – | Unguided | 200, 6 s | China: Z-20 |
| PKT door guns | 1 km | 3060 km/h | 14 | – | Unguided | 200, 6 s | Russia: Mi-8AMTSh |
| M60 door guns | 1 km | 3060 km/h | 14 | – | Unguided | 200, 6 s | US: UH-1H Huey |
| M240 coax MG | 900 m | 2880 km/h | 14 | – | Unguided | 100, 4 s | US: M1A2 Abrams, M109A7 Paladin, M60A3 Patton, M109A3 |
| 5.8mm coax MG | 900 m | 2880 km/h | 14 | – | Unguided | 100, 4 s | China: Type 99A, PLZ-05A, Type 69-II, Type 83 SPG |
| PKTM coax MG | 900 m | 2880 km/h | 14 | – | Unguided | 100, 4 s | Russia: T-90M, 2S35 Koalitsiya-SV, T-62, 2S3 Akatsiya |
| AK-12 rifle | 500 m | 2520 km/h | 20 | – | Unguided | 30, 2.2 s | Russia: Rifleman |
| M4 Carbine | 500 m | 2520 km/h | 18 | – | Unguided | 30, 2.2 s | US: Rifleman |
| QBZ-191 rifle | 500 m | 2520 km/h | 18 | – | Unguided | 30, 2.2 s | China: Rifleman |
| M16A1 rifle | 450 m | 2520 km/h | 16 | – | Unguided | 20, 2.2 s | US: Rifleman, M16 |
| Type 56 rifle | 400 m | 2520 km/h | 20 | – | Unguided | 30, 2.2 s | China: Rifleman, Type 56 |
| AKM rifle | 400 m | 2520 km/h | 20 | – | Unguided | 30, 2.2 s | Russia: Rifleman, AKM |

### Orbital strike

| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |
|---|---|---|---|---|---|---|---|
| Kinetic rod | – | – | 6000 | 60 m | Unguided | 1 | US: Orbital strike (Z), every side |

### Aircraft

| Aircraft | Country | Health | Top speed | Turn rate | Turn in G | Own radar sees aircraft | Others see it |
|---|---|---|---|---|---|---|---|
| F-35A Lightning II | US | 700 | 1188 km/h | 74°/s | 32 G | 30 km | from 40% of the normal distance |
| B-2 Spirit | US | 2400 | 936 km/h | 26°/s | 9 G | 25 km | from 35% of the normal distance |
| F-4E Phantom II | US | 680 | 1188 km/h | 54°/s | 22 G | 20 km | from 115% of the normal distance |
| B-52D Stratofortress | US | 2300 | 900 km/h | 18°/s | 7 G | 25 km | from 130% of the normal distance |
| J-20A | China | 740 | 1242 km/h | 74°/s | 33 G | 30 km | from 50% of the normal distance |
| H-6K | China | 2300 | 864 km/h | 26°/s | 9 G | 25 km | from 120% of the normal distance |
| J-7 II | China | 540 | 1206 km/h | 63°/s | 27 G | 12 km | from 85% of the normal distance |
| H-6A | China | 1900 | 918 km/h | 24°/s | 9 G | 25 km | from 120% of the normal distance |
| Su-57 | Russia | 700 | 1224 km/h | 81°/s | 35 G | 32 km | from 60% of the normal distance |
| Tu-22M3 | Russia | 2100 | 1152 km/h | 29°/s | 12 G | 25 km | from 110% of the normal distance |
| MiG-21bis | Russia | 550 | 1224 km/h | 63°/s | 27 G | 14 km | from 85% of the normal distance |
| Tu-16 Badger | Russia | 1900 | 936 km/h | 24°/s | 9 G | 25 km | from 120% of the normal distance |

<!-- weapons:end -->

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
