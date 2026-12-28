# Rules in C++

Branch `cpp`, started 2026-12-28 from `two-player` (0.34.0 and the work after it). The owner wants a high frame rate late in a match with 256 units per side, also at 4x. The game, its rules and its looks do not change: only the slowest functions get a second version in C++.

## What was measured

`stepperf --size=256`, one step of the rules, five minutes into a battle (i5-13400F): 20 to 26 ms. Drawing needs another 3 to 8 ms per picture. The time is spread out, nothing takes more than 12%, so there is no single function to convert. Milliseconds per step:

| Part | now | after (estimate) | Task |
|---|---|---|---|
| Ground: `height`, `river`, `cover`, `stand`, `los`, `deck` (1,200 calls a step) | 3.2 | 0.4 | A |
| Driving: `ground_move`, `collide.ground`, `collide.shot`, placing the models (`sync`) | 2.4 | 1.1 | A |
| Who is far away, who is near whom: `far_off`, `far_air`, `far_shot`, `around`, `_sort_big`, `_spot`, `fog.look` | 2.0 | 0.5 | B |
| Choosing targets and weapons: `pick_target`, `ai_weapon`, `ai_shoot` | 1.8 | 0.7 | B |
| Projectiles: `upd_projs`, `_step_proj`, `_proj_fx` | 1.6 to 3.0 | 0.8 to 1.5 | B (their flight over the ground: A) |
| Automatic defences: `shield.gd`, `alarm.gd` | 1.5 to 2.0 | 0.6 | B |
| The loop in `step` itself, units pushing each other apart | 2.5 | 1.6 | B |
| Everything else, some 60 functions below 0.3 ms: planes, drones, ships, orders, supply | 5 to 6 | the same | stays GDScript |

So the aim is **a step of 13 ms instead of 21 (256 per side)**, about 1.6 times as fast. More would need the units themselves in C++, which means writing nearly all rules again; that is not planned.

## Rules for the C++ part

1. **Same answers.** GDScript calculates single numbers in 64 bits (`double`) and stores `Vector3`, `Vector2` in 32 bits (`float`). C++ does exactly the same, in the same order, so results are equal to the last bit. `Map.height` and the like are compared with `==`, not "almost". No fast-math.
2. **Optional.** The GDScript version stays beside it: for the Mac, for a missing library, to compare, and as the way back (setting "Rules in C++", `opt.v.cpp`; `--gdscript` in tests). Pattern: `var nat = null` (no type, or the script does not load without the library), `Native.join(func(on): nat = ... if on else null)`, and in the function `if nat != null: return nat.height(x, z)`. Make the object once and keep it, `join` may be called often.
3. **Few, large calls.** Going from GDScript to C++ costs 0.1 to 0.2 us each time, a call back from C++ into GDScript much more. So C++ never calls script functions and never reads fields of `Ent` one by one; it gets plain numbers or packed arrays. One call for all units beats one call for each.
4. **Chance** (`randf`) stays in GDScript, or the order of random numbers changes and a battle runs differently.
5. **Rules with many special cases stay in GDScript.** C++ may throw out candidates that are certainly impossible (too far, wrong side, dead); the final decision is made by the old code. It may never leave out one that the old code would have taken.
6. A conversion that saves less than about 0.1 ms per step is taken out again and noted below, it only costs upkeep.
7. Threads: `world.scenery()` and `collide._build` read the map from other threads. Reading functions of `SFMap` must not write anything, not even a cache.
8. When a rule changes later, both versions change, and `--test=native` finds it when one was forgotten.

## Files

- `native/src/register.cpp` one line for each class; `sf_info.h` the version, equal to `Native.API`.
- `native/src/sf_map.*` (class `SFMap`, task A), `native/src/sf_units.*` (class `SFUnits`, task B).
- `godot/scripts/native.gd` loads the library: it lies inside the .exe and is copied to `user://native/`, so the game stays one file. Tested with an exported .exe.
- `node tools/build_native.mjs` builds `godot/bin/steelfront.dll` (not in git) in seconds; the top of that file says which tools it needs. `build-exe.bat` calls it.
- `tools/profile_gd.py` measures which function needs how much.

## Tasks

**A, the ground** (branch `cpp-map`). Owns `sf_map.*`, `map.gd`, `collide.gd`, `bridges.gd`, and in `game.gd` only `ground_move`, `_steep`, `sync`, `_hug`, `_over`, `_skim`, `_dive`, `_above`. Tests: `native --case=0..9` (`native_map` in `test.gd`).
  1. `raw`, `noise`, `height`, `_ground`, `river`, `wet`, `bridge`/`deck`, `stand`, `open`, `ghw`, `cover`, `cell`, `in_bounds`, `los`.
  2. Loops over heights as one call: the ways of missiles over hills, the slope under a vehicle, `_steep`.
  3. `ground_move` with the houses of `collide.ground`, `collide.shot`, `_ray`.
  4. `nearest_road`, `on_road`, `_search`: rare, but one long search is a jerk in the picture.

**B, the units** (branch `cpp-units`). Owns `sf_units.*`, the rest of `game.gd`, `shield.gd`, `alarm.gd`, `fog.gd`, `ent.gd`. Tests: `native --case=10..19` (`native_units`).
  1. A mirror of all units in packed arrays, filled once a step or on change (measure which is cheaper): `far_off`, `far_shot`, `around`, `_sort_big`, the first sieve of `_spot`, units pushing each other apart.
  2. What a projectile meets on its way (`grid`, `seg_d2`), the loop of `upd_projs`.
  3. `pick_target`: candidates from C++; `ai_weapon`: range and damage from a table made once for each unit type.
  4. `shield.gd` and `alarm.gd`: which missiles are near enough to matter.

Then the main session merges both into `cpp`, tests and measures.

## When is it done

- `native` passes: every C++ function against its GDScript version, at tens of thousands of places (map edge, bridges, rivers, sea, temples, level ground included).
- The normal self-test parts give the same results with and without `--gdscript`.
- `stepperf --cpp` (both ways in turn in the same battle, alone) shows the gain, `lateperf` the frame rate. Before: 128 per side 75 / 68 / 49 fps at 1x / 2x / 4x; 256 per side 33 / 20 / 21 fps, where 4x really was 2.1x.

## Results

### A, the ground

### B, the units
