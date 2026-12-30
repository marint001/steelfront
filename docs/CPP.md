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
3. **Few, large calls.** Going from GDScript to C++ costs 0.1 to 0.2 us each time, a call back from C++ into GDScript much more. So C++ never calls script functions. It may read fields of `Ent` itself (28 ns each, measured in task B: cheaper than packing them in GDScript first), but never one that has a getter. One call for all units beats one call for each.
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
- `node tools/get_cpp.mjs` downloads these tools (fixed versions, the compiler with a checksum) into `tools/.godot/cpp`; `--check` only looks, `--help` prints the steps by hand. `build-exe.bat` checks first, asks before it downloads, and says at the end whether the C++ part is in the .exe. Only the PC that builds needs them, never the players.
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

Both parts joined, 2026-12-28, i5-13400F, RTX 3050, nothing else running. One step with 256 per side, five minutes into a battle: **10.6 ms in C++**, 16.2 ms in GDScript as it is now (`stepperf --cpp`), 20 to 26 ms before.

| `lateperf`, pictures per second | 1x | 2x | 4x |
|---|---|---|---|
| 256 per side before | 37 | 23 | 22, really 2.3x |
| 256 per side now | 51 | 46 | 33, really 3.3x |
| 128 per side before | 79 | 72 | 47 |
| 128 per side now | 91 | 87 | 69 |

**Tests:** about 110 parts and cases on the joined version, from the source, six at a time; `native 6`, `native 19`, `core`, `battle` and `collide` also on an exported .exe. `native --case=19` plays one battle in both ways with the same result to the last bit; `--case=6` lets other threads read the map while the main thread changes it.

- Found while testing and corrected: `SFUnits` shared its lists with the script and read past their end after `live.erase` (crash in `collide`). It keeps copies now. **Rule: C++ never keeps an Array of the script, always `duplicate()`.**
- **One crash not explained:** `losses` ended once within a second of starting, without any trace. Not seen again in 28 more runs of it and 60 plain starts, nor in some 200 other runs. If the game ever closes by itself while starting, look here first.
- Fail now and then, on the version before too: `far 0`, `air` (a carrier plane that does not come back in time: 1 of 10 before, 2 of 10 now), `travel 0` (1 of 10 before, 0 of 10 now), `weapons 7`, `unseen 1`. `maps` needs the PC for itself.
- An unknown part name reports PASS without testing anything.

**Found in the rules and corrected on 2026-12-28 (the owner said yes):** in `if _free(u, q): break; des += .6 * u.side` (`drive` and `ai_ship` in `game.gd`, `guard` in `transport.gd`) the last part belongs to the `if` and is never reached. So units do not look for a way around steep ground or water there, they only turned when they were stuck. Now they do, see "Ways around islands and other obstacles" in `docs/HANDOFF.md`. Not corrected: units never pushed each other apart, for the same reason.

### A, the ground

Class `SFMap`, one object `Map.nat`. 256 per side, five minutes into a battle, both ways in turn in the same battle (`stepperf --cpp --size=256 --warm=1200 --steps=400`, three times, with other work on the PC): **2.7 to 2.9 ms less for each step**, for example 12.7 instead of 15.4 ms.

| In C++ | before | now |
|---|---|---|
| `raw`, `height`, `gh`, `ghw`, `stand`, `river`, `wet`, `deck`, `open`, `cover`, `cell`, `in_bounds`, `bridge` | 0.3 to 2.0 us a call | 0.2 to 0.3 us, nearly all of it is the call itself |
| `los`, `_hug`, `_over`, `_skim`, `_dive`, `_steep`, the slope in `sync`: one call for all heights | `los` 10 us, `_hug` 9 us | 0.5 us |
| `ground_move`: `SFMap.drive` finds the new place, with `wade`, `open`, `_steep` and `stand` | 2.0 ms a step | 0.9 ms |
| `collide.shot`: `free_path` says "certainly nothing in the way", otherwise the script looks as before | 2.4 us | 1.3 us |
| `nearest_road`, `on_road`, `_search`, the points of `route`, `bridges.leg`, the search in `bridges._reach` | up to 27 ms for one search | 0.3 ms, a whole way with bridges 1.6 ms |

How C++ hears about changes. The object is made once and stays, `Map.cpp` (a plain bool) says which way is used, so a thread that is working out a tile never finds the object gone when the setting changes.
- `Map.ox`, `Map.oz` have setters. `Map.stands(B)` after every change of `B.up`; C++ counts the gaps of the roads itself. `lay_roads` ends with `_tell()`, which hands over all bridges and roads; the lists before stay until the next change, for threads that still read them.
- `collide.gd`: `_give(k)` after a tile is new or something in it fell, `add_box`, `drop_box`, `drop_tile`, `_tell()` for everything. `temple.gd` takes tiles out of `tiles` by itself: then the number of tiles differs, `free_path` answers "look yourself" until `update` has told it again.
- `ROADW`, `ROADCOST`, `GAP`, `FELL`, `TALL` and the sizes of tiles and cells stand in `sf_map.*` too: change both. The powers in `_hug` and `_skim` are handed over (`set_pows`), because `pow` of another library may round differently; sine and arc tangent are not used in C++ for the same reason.

Tried and taken out again: a sieve like `free_path` for `collide.ground` (0.03 ms a step, the time there goes into the bookkeeping before it) and for `collide._ray` (nothing, 13 calls a step). Not converted: `collide.room`, `_air`, `roof`, `heli` (hardly ever called), `_build` (runs on other threads), the rest of `sync` (1.0 ms, moves nodes; the table it made anew for every unit is a constant now).

Tests: `native --case=0..5`, 9 prints the microseconds of single calls. The same battle twice cannot be compared: already two battles in GDScript with the same seed differ from the first step on (what the menu battle and other threads left behind).

### B, the units

`SFUnits` (`sf_units.*`), used by `game.gd` (`nat`), `fog.gd`, `shield.gd` and `alarm.gd` (`g.nat`).

**Gain:** `stepperf --cpp --size=256 --warm=1200 --steps=600`, alone, three runs in turn with the version before: one step 16.0 ms before, **12.0 ms in C++** (11.7 to 12.3), 15.0 ms in GDScript (14.5 to 15.5, that is the gain for the Mac). Without task A.

**How C++ gets the data.** No mirror of the units is kept. Measured with 427 units: C++ reads one field of an `Ent` in 28 ns (one field of all of them 17 us, eight fields 99 us), but GDScript needs 36 to 65 us to pack a single field of all of them. So C++ reads the fields itself when it needs them, without calling any script function, and remembers only what never changes (`Info`, by instance id). Rule 3 above is wrong in this point; that calls are not free (0.2 us) is right. What it remembers for a while:

- four times a second `_sort_big` → `nat.sort`: places, sides, squares of 5 km. It answers whose longest view must be asked again (`see` or `radar` changed), the script tells it with `nat.most`.
- every step `_cells` → `nat.grid`: the squares of 800 m. It is still the Dictionary `grid`, so everybody else uses it as before. `nat.fits(grid)` says whether it is the one C++ made: tests and the second PC fill their own, then GDScript calculates.
- `nat.aim` before the projectiles move, `nat.sky` with each look of the defences (`shield._look`), `nat.eyes` with each look of the radars (`alarm._eyes`).
- `new_match` calls `nat_.clear()`. The setting may change in the middle of a match: `_native` sorts everything again.

**What is converted**, microseconds per call in the same battle (405 units, 103 projectiles):

| Function | GDScript | C++ | how often |
|---|---|---|---|
| who is far away (`far_off` of soldiers, vehicles, buildings) | 777 | 80 | every step |
| `_spot`, `fog._in_sight`: who could see it at all | 657 | 142 | every step |
| list of the living, is anybody dead | 291 | 141 | every step |
| soldiers at flags (`_capture`) | 134 | 25 | every step |
| `grid` | 162 | 134 | every step |
| whom a projectile may touch (`_step_proj`), without the checks that this saves in GDScript | 163 | 85 | every step |
| `_sort_big` | 579 | 109 | 4 times a second |
| `pick_target` of 16 units | 508 | 198 | about every step |
| `shield.update` when it looks around | 7780 | 1190 | 5 times a second |
| `alarm._eyes` and `_look` at 100 missiles | 5245 | 1465 | twice a second |

**Better in GDScript, for both ways (also the Mac):** `ai_weapon` with a table for each kind of unit and target (`_cat`, `_arms`; `Ent.w` and `Ent.cls` have setters that forget it); the longest view is remembered in the unit (`far_s`); `_proj_fx` sets the place of a model once instead of three times; the defences ask `state` and `_launcher` only when there is something to do; lists read into a variable before a loop.

**Tried and left out:**

- the dead in `spotted`: 11 us both ways.
- the next point of a way in `drive`: 0.7 instead of 1.3 us for a vehicle, 0.08 ms a step.
- packing the units in GDScript for C++: dearer than what it saves, see above.
- `ai_weapon` in C++: with the table it needs 2.5 us (0.3 ms a step), and the special cases (drones, planned attacks, defences, boats) would have to stay in GDScript anyway. Not tried.
- units that push each other apart: that loop never did anything (everything stood behind a `continue` on the same line), so it is gone. It cost 0.25 ms. If they should push each other, the old lines are in commit 38e5cdc.

**When the library changes:** `Native.API` is 2 since both parts were joined. A function that takes or answers something else later needs a higher number.

**Tests:** `native --case=10` lists, targets, spotting; `11` projectiles; `12` weapons against the rule as it was; `13` defences and warnings; `19` one battle of 128 on each side twice, 700 steps, in GDScript and in C++: after every step all units and projectiles are at the same place to the last bit, with the same health, target and timers. A battle only repeats when all timers start the same and no picture is drawn in between, see `_battle` in `test.gd`.

