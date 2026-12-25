# Steel Front on a Mac

You need macOS 13 or newer. The game was made on a Windows PC. The Mac version is built from the same files, but nobody has tried it on a real Mac yet, so you are the first.

## The quick way: unzip and play

1. Find out which chip you have: Apple menu > About This Mac. "Apple M1" or any other M chip is `arm64`, Intel is `x86_64`.
2. Unzip `SteelFront-Godot-<version>-mac-arm64.zip` (or `-x86_64.zip`) and open **Steel Front**.
3. The first time, macOS says it cannot check the app, because it is not from the App Store. Click **Done**, then go to System Settings > Privacy & Security, scroll down and click **Open Anyway**.

If macOS says the app is damaged, open Terminal, type `xattr -dr com.apple.quarantine ` (with the space at the end), drag the app into the window and press Enter.

If it plays well, you are done. The rest is for building it yourself, or for when something does not work.

## The other way: build it with Claude Code

1. Unzip `SteelFront-source-<version>.zip` and open a Terminal in the `SteelFront` folder.
2. Install Claude Code if you do not have it (https://claude.com/claude-code), start it in that folder with `claude`, and paste everything between the lines.

---

I want to play the game in this folder, Steel Front, on my Mac. Please build it for my Mac, check that it works and fix whatever does not.

**What it is.** A single-player 3D war game. The version I want is the Godot 4.8 one in `godot/` (GDScript only). The Electron game in `src/` is an older version that only supplies the data; leave it alone. Read `CLAUDE.md` first, then the parts of `docs/HANDOFF.md` you need. The game was developed on Windows with an NVIDIA card. The Mac export was made on Windows and has never been run on a Mac, so expect that something may need fixing.

**Do this, in this order:**

1. Tell me which chip, macOS version and memory I have, and how much disk space is free. It needs macOS 13 or newer. The build needs about 4 GB free for a while.
2. Run `bash tools/mac.sh test core`. The first time it downloads Godot 4.8 from Godot's official GitHub page, about 65 MB, and checks the checksum. A game window opens and plays by itself; that is the test.
3. If that passes, run `bash tools/mac.sh test settings army command forts transport hunt drones collide save air cargo`. Every part should say "passed". Look at the log in `dist/` for a part that does not. A test that fails once and passes when repeated is a timing problem, not a bug.
4. Run `bash tools/mac.sh build`. Tell me first that this downloads 1.35 GB once. It makes `dist/Steel Front.app`. The data in `godot/data` is ready: do not run `npm install`, `npm run godot:dist` or `tools/export_godot.mjs`.
5. Open the app and let me play for a few minutes. Ask me about the picture, the speed, the sound, the mouse and the keys.

**Check these on a Mac in particular:**

- **Picture:** Godot uses Metal on Apple chips and Vulkan through MoltenVK on Intel. Look for shader errors in the log, missing or black models, flickering ground, and wrong colours. The shaders are in `godot/shaders` and `godot/scripts/*.gdshader`.
- **Speed:** on a Mac without a separate graphics card the game starts with Low graphics. On an M-series chip try Medium or High in Settings, with "Show frame rate" on. If it is slow, lower "3D resolution" first, and choose fewer units per side in the menu: the units mostly load the processor. `bash tools/mac.sh test perf` measures it; run it alone.
- **Keys:** full screen is F11, which macOS may use for "Show Desktop". The Settings window has a full screen button as well. Ctrl+1 to 9 makes unit groups and may switch desktops in macOS. If keys are in the way, give the Mac its own keys in `godot/scripts/settings.gd` and `game.gd`, only when `OS.get_name() == "macOS"`.
- **Mouse:** the right mouse button gives orders. With a trackpad that is a two-finger click, and the middle button does not exist. If I have no mouse, tell me what is hard to do and suggest a fix.
- **Screen:** check that the menus fit and the text is sharp on a Retina screen.

**Rules:**

- Keep the game working on Windows: a fix for the Mac must not change it there.
- Do not change the balance, the map or the rules, and do not remove anything to make a test pass.
- Do not edit the files in `godot/data` by hand.
- Do not turn off Gatekeeper or other macOS security for the whole computer. My own build opens without it.
- Do not upload or publish anything.
- When you change something, run the test part that covers it again. At the end, write what you changed and why in `docs/MAC_CHANGES.md`, so I can send it back to my friend who makes the game.

Explain things to me in plain words, I may not be a programmer. When you are finished, tell me where the app is, how to start it, which graphics setting suits my Mac and what does not work yet.

---

## Good to know

- Your saved games and settings are in `~/Library/Application Support/Godot/app_userdata/Steel Front`.
- `bash tools/mac.sh run` plays straight from the source, without building.
- An app you build yourself opens on your own Mac without a warning. On somebody else's Mac it shows the warning from "The quick way".
