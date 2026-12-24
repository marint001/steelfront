# Steel Front: where we are and what's next

Written 2026-12-24. Read this together with `CLAUDE.md`, which has the architecture, conventions and commands.

## To start a new chat, paste this

> Read CLAUDE.md and docs/HANDOFF.md. We work on the Godot version. My answers to the open questions are: (paste answers, for example 1A 2B 3A). Update the document with my decisions first, then propose a build order before you write code.

## Where we are

| | Version | State |
|---|---|---|
| **Godot (main)** | 0.2.0, `dist/SteelFront-Godot-0.2.0.exe` | Playable. All new work goes here |
| Electron | 0.4.0, `dist/SteelFront-0.4.0-portable.exe` | Playable, frozen. Still the source of the shared unit tables and models |

All automated tests passed on both versions on 2026-12-24. Godot ran at about 145 fps with 64 units per side on the owner's RTX 4070 laptop. The sound of the missile warning has never been checked by ear.

**In the Godot version now**

- The real Thailand–Cambodia border, 542 × 540 km, 29 flags, 5 bases per side, real roads
- Two roles: fight as one unit, or command the army against an AI commander
- Three modes: Capture points, Destroy infrastructure, Missile hunt
- US, Chinese and Russian arsenals, 11 unit types each; transports; C-RAM, CIWS and SAM point defences
- Missile camera with steering, incoming-missile triangle and beeps
- Fog of war with last-seen contacts and local satellite recon

**Known weak spots**

- Unit models are simple, see "Model polish" below
- No collisions with trees, houses or buildings
- No settings menu (graphics, volume, mouse, keys) and no saved games
- Sounds are synthesized, not recorded
- AI allies rarely find a launcher in Missile hunt

## Decided by the owner

- Godot is the main version.
- **No new game modes for now.** Keep the three we have and make them deeper.
- The normal mode needs **progression**: you do not start with the latest technology, and you do not start with the maximum number of units.
- Add **drones**: recon drones, cheap FPV drones, long-range one-way attack (kamikaze) drones, and a large spy drone.
- Enemies stay hidden unless one of your own units sees them. Drones have to respect that too.
- Slow ground travel is fine. The map keeps its full size.

## Proposal 1: progression

Not decided yet. This is a starting point for the questions below.

- **Start small.** Each side begins with a few units, basic infantry and light vehicles. Today the match starts with the army already at its limit.
- **Unit limit grows** with the flags and bases you hold.
- **Supply buys units.** It already exists in Commander mode: flags produce it, units cost it.
- **Technology levels unlock equipment.** For example:

| Level | Opens |
|---|---|
| 1 | Infantry, trucks, light air defence, small recon drones |
| 2 | Tanks, artillery, transport helicopters, FPV drones |
| 3 | Attack helicopters, fighters, rocket artillery, long-range attack drones |
| 4 | Stealth jets, bombers, destroyers, ballistic missiles, large spy drone, orbital strike |

- **Both sides progress**, and fog of war hides how far the enemy has got.
- **Lost buildings matter.** An airbase or depot could be needed to keep its technology.

Each arsenal has only one generation of every unit today. If early levels should use older vehicles, those are new units with new models.

## Proposal 2: drones

| Drone | Job | How it could work with what exists |
|---|---|---|
| Small recon drone | Cheap eyes for infantry | Short range and flight time, reveals enemies through fog of war |
| FPV drone | Cheap attack on vehicles | Fly it yourself with the missile camera; the AI uses them too. Short range |
| Long-range attack drone | Cheap strikes on bases, in groups | Slow and easy to shoot down alone, overwhelms air defence in numbers |
| Large spy drone | Wide view from high altitude | Very large sight radius, expensive, a target for SAMs and fighters |

Consequences to plan for:

- Air defence needs a cheap answer to drones, otherwise expensive missiles are wasted on them. Guns and jamming are the obvious ones.
- In Missile hunt, a spy drone makes launchers much easier to find, so it has to be limited or vulnerable there.
- Many drones at once cost processor time. Measure before choosing swarm sizes.

## Proposal 3: model polish

The models look simple because they were built quickly from boxes and cylinders, not because of performance. They have 72 to 760 triangles each (soldier 84, tank 124 to 220, fighter about 190). Several thousand per vehicle should be fine on a modern graphics card, with simpler versions far away. Moving every unit and running the AI is the larger cost. This has not been measured with detailed models yet.

- **Option A: better models made in code.** Sloped armour, tracks, wheels, hatches, camouflage, panel lines. Keeps one consistent style and needs no licences.
- **Option B: ready-made 3D models** with licences that allow use in the game. More realistic, but styles vary and every licence has to be checked and credited.
- **Option C: a mix.** Bought or free models for the units seen up close, code-made for the rest.

Try one tank first, compare the look and the frame rate, then do the others.

## Questions for the owner

The first choice is the recommendation.

**Progression**

1. Which modes get progression? **A** Capture points only. **B** Capture points and Destroy infrastructure. **C** All three.
2. How do you reach new technology? **A** You spend supply on research and choose what comes first. **B** It unlocks by itself over time. **C** Holding certain flags or bases unlocks it.
3. What do you fight with early on? **A** The same modern units, with the strong ones locked. **B** Older vehicles first, replaced by modern ones later. More work, because they need new models.
4. How long should a full match take? **A** 45 to 60 minutes. **B** About 30 minutes. **C** Two hours or more, with saving.
5. How many units at the start, and at most? **A** 10 growing to 64. **B** 5 growing to 100. **C** Your own numbers.
6. Does progress carry over between matches? **A** No, every match starts fresh. **B** Yes, you earn permanent unlocks.
7. When you fight as one unit, how do you get better equipment? **A** Your side unlocks it, and you also pay with points you earn yourself. **B** Only your side's level counts. **C** Only your own points count.
8. If you lose a flag or base, do you lose what it gave you? **A** The unit limit drops, but technology stays. **B** You lose both. **C** You lose nothing.

**Drones**

9. Who controls FPV drones? **A** You can fly them yourself, and the AI uses them too. **B** Only the AI flies them. **C** Only you.
10. How do long-range attack drones launch? **A** From a truck you have to protect. **B** From any base. **C** As an ability with a cooldown, like the cruise missile salvo.
11. How do you counter drones? **A** Guns, plus a jammer vehicle. **B** Guns only. **C** Existing air defence, unchanged.
12. The large spy drone: **A** one at a time, expensive, can be shot down. **B** Several. **C** A timed ability that cannot be shot down.

**Look**

13. Which model option: **A** code-made, **B** ready-made, or **C** a mix?
14. What comes first? **A** Progression, then drones, then models. **B** Drones first. **C** Models first.

## Suggested order

1. The owner answers the questions, and the decisions are written here.
2. Progression, because drones need a place in it.
3. Drones, starting with the small recon drone and the FPV drone.
4. One detailed tank as a test, then the other models.
5. Settings menu, collisions, recorded sounds.
