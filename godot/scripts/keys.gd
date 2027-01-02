extends RefCounted
# Every key and what it does, one line each: the list on H (only what the unit you control can use) and the page "All keys" of the How to play window.
# A new key goes in here, into KEYS in settings.gd and into its handler; --test=command2 compares the three.
# [keys, what it does, who can use it]. Who: "" everybody, or words out of WHO. {K} becomes the key the player chose.
const WHO := {inf = "Soldier", gnd = "Vehicle", spg = "Modern howitzer", heli = "Helicopter", jet = "Plane", sea = "Ship, boat", drone = "Flying a drone", shot = "Following a shot", cmd = "From Commander mode"}
const UNIT := [
["Move", [
["{W} {A} {S} {D}", "move or drive", "inf gnd sea"],
["{W} {A} {S} {D}", "fly in that direction", "heli"],
["{W} {S}", "engine power, {S} is also the wheel brake", "jet"],
["{A} {D}", "roll. The plane flies where you look", "jet"],
["{Shift}", "run", "inf"],
["{Shift}", "afterburner", "jet"],
["{Space}", "jump", "inf"],
["{Space}", "climb", "heli"],
["{C}", "go down", "heli"],
["{G}", "get in or out, load or unload", "inf gnd sea"],
["{G}", "load or unload, in the air: drop by parachute", "heli jet"],
["{K}", "go to your marker by itself, on and off", "gnd heli sea"],
["{K}", "take off, or autopilot on and off", "jet"],
["{Shift} + {K}", "fly home and land", "jet"],
["{I}", "autopilot by road or straight across", "gnd"],
["{I}", "autopilot around air defence or straight", "jet"],
["{J}", "change your unit", "inf gnd heli jet sea"],
["{J}", "give the unit back to the army", "cmd"]]],
["Fight", [
["<Left click>", "first weapon", "w"],
["<Right click>", "second weapon. Sniper, scout: look closer", "w"],
["{E}", "third weapon", "w"],
["{C}", "fourth weapon. Not in a helicopter", "w"],
["{Ctrl}", "lock the enemy or missile under the crosshair", ""],
["{R}", "reload now", ""],
["{F}", "flares and chaff", "heli jet"],
["{B}", "artillery sight", "gnd sea"],
["{Z}", "in that sight: shells land together, on and off", "spg"],
["{4} {5}", "bomb sight, rocket sight", "jet"],
["{5}", "rocket sight", "heli"],
["{Q}", "send your allies to the crosshair", "inf gnd heli"],
["{Q}", "call two escorts", "jet sea"],
["{P}", "air support at the crosshair", ""],
["{Shift} + {P}", "light spy drone to the marker or crosshair", ""],
["{X}", "satellite: shows all enemies in 25 km", ""],
["{V}", "cruise missile strike", ""],
["{F2}", "plan a missile attack", ""],
["{F3}", "drone raid: list of targets", ""]]],
["Look", [
["<Wheel>", "zoom", ""],
["{T}", "camera on your missile, bomb or shell", ""],
["{Tab}", "the next one", "shot"],
["{1} to {9}, {0}", "pick one from the list, next page", "shot"],
["<Hold left click>", "steer a guided weapon", "shot"],
["{Y}", "follow every shot, on and off", ""],
["{T}", "back to your unit", "drone"],
["{M}", "big map. Click it: marker", ""],
["{[} {]}", "small map: wider or closer", ""],
["{1} {2} {3} {+} {-}", "time: normal, 2×, 4×, faster, slower", ""]]],
["Windows", [
["{O}", "list of your units", ""],
["{L}", "base defences", ""],
["{U}", "research", ""],
["{F4}", "event log: missiles, losses, flags", ""],
["{H}", "this list of keys", ""],
["{F1}", "how to play, all keys", ""],
["{N}", "sound off and on", ""],
["{F11}", "full screen", ""],
["{Esc}", "pause, save, settings", ""]]]]
const ARMY := [
["Mouse", [
["<Left click>", "select a unit, or drag a box around several. On your own defence or building: its details", ""],
["<Shift + left click>", "add units to those you selected", ""],
["<Right click>", "go there, attack it, or get in", ""],
["<Alt + right click>", "details of an enemy", ""],
["<Wheel>", "zoom", ""],
["<Middle button>", "hold it: turn and tilt the camera", ""]]],
["Look", [
["{W} {A} {S} {D}", "move the camera, the arrow keys do it too", ""],
["{Shift}", "move the camera faster", ""],
["{Q} {E}", "turn the camera", ""],
["{F}", "jump to the selected unit", ""],
["{C}", "follow the selected unit, on and off", ""],
["{Tab}", "jump through your newest units", ""],
["{T}", "camera on the last missile or shell, {Tab} next", ""],
["{1} to {9}", "behind a missile: pick one from the list, or click it", ""],
["{M}", "big map", ""]]],
["Orders", [
["{H}", "hold: stay exactly there", ""],
["{Y}", "patrol, then click the area", ""],
["{B}", "go to a base and repair", ""],
["{G}", "load soldiers or let them out", ""],
["{P}", "airlift, then click where they land", ""],
["{K}", "tanks: shell from far away, or attack directly", ""],
["{Enter}", "control the selected unit yourself", ""],
["{Delete}", "send units home for good, press it twice", ""],
["{X}", "satellite, then click the place", ""],
["{V}", "cruise missile strike, then click the target", ""],
["{F2}", "plan a missile attack", ""],
["{F3}", "drone raid: list of targets", ""],
["{F5}", "flight plan: helicopters take flag after flag", ""],
["{F6}", "strike plan: planes, escorts and targets", ""]]],
["Groups and time", [
["{Ctrl} + {4} to {9}", "keep the selected units as a group", ""],
["{4} to {9}", "select that group, twice: jump there", ""],
["{Space}", "stop the battle, you can still give orders", ""],
["{1} {2} {3} {+} {-}", "time: normal, 2×, 4×, faster, slower", ""]]],
["Windows", [
["{I}", "deploy new units", ""],
["{O}", "list of your units", ""],
["{L}", "base defences", ""],
["{U}", "research", ""],
["{F4}", "event log: missiles, losses, flags", ""],
["{F1}", "how to play, all keys", ""],
["{N}", "sound off and on", ""],
["{F11}", "full screen", ""],
["{Esc}", "cancel, close, pause, save, settings", ""]]]]
const KEY := Color(.94, .86, .55)

static func role(g, u: Ent) -> String: return "inf" if u.kin == "inf" else "gnd" if u.dom == "ground" else u.dom
static func rows(g, u: Ent) -> Array: # the list on H
	var L := []; var me := role(g, u); var names: Array = g.scp.names(u); var mouse := {LMB = "<Left click>", RMB = "<Right click>"}
	for s in UNIT:
		if s[0] == "Fight":
			for i in mini(4, u.w.size()): L.append([mouse.get(names[i], "{%s}" % names[i]) if names[i] != "" else "–", u.w[i].n + (", at a locked aircraft" if me == "heli" and i == 3 else "")])
			if u.d.has("scope"): L.append(["<Right click>", "hold it to look closer, wheel: magnification"])
			if u.d.has("ram"): L.append(["<Left click>", "set it off"])
		for r in s[1]:
			var W: PackedStringArray = r[2].split(" ", false)
			if "w" in W or r[0] == "{U}" and not g.tech.on() or r[0] == "{L}" and not g.fort.on() or r[0] == "{R}" and u.w.is_empty() or r[0] == "{5}" and g.rks.gun(u) < 0 or r[0] == "{K}" and me == "sea" and u.type == "cv": continue
			if r[0] == "{J}" and (W[0] == "cmd") != (g.S.role == "command"): continue
			if W.is_empty() or me in W or "spg" in W and u.type == "spg" and u.gen == 1 or r[0] == "{J}" or "shot" in W: L.append([r[0], ("while following: " if "shot" in W else "") + r[1]])
		L.append([])
	L.pop_back(); return L
static func flying(e: Ent) -> Array: # while you steer a drone
	return [["<Mouse>", "steer" if e.type != "d_quad" else "look around"], ["{W} {A} {S} {D}", "move"] if e.type == "d_quad" else ["{W} {S}", "faster, slower"], ["{Space}", "up"] if e.type == "d_quad" else ["{Shift}", "full speed, uses more battery"], ["{C}", "down"] if e.type == "d_quad" else [], ["{T}", "back to your unit"], ["{H}", "this list of keys"]].filter(func(r): return not r.is_empty())
static func draw(h, L: Array) -> void: # upper left corner
	var y := 0.0; for r in L: y += 7.0 if r.is_empty() else 20.0
	h.draw_style_box(h._sb(h.PANEL), Rect2(14, 12, 496, y + 16)); y = 34.0
	for r in L:
		if r.is_empty(): y += 7; continue
		h.tk(Vector2(26, y), r[0], 14); h.tk(Vector2(156, y), r[1], 14, h.INK); y += 20
static func parts(g, s: String) -> Array: # [text, is a key] for "{K} research · <Left click> fires"
	var L := []; var i := 0; var o := ""
	while i < s.length():
		var e := s.find("}" if s[i] == "{" else ">", i + 1) if s[i] in ["{", "<"] else -1
		if e < 0: o += s[i]; i += 1; continue
		if o != "": L.append([o, false]); o = ""
		var q := s.substr(i, e - i + 1); L.append([(g.opt.t(q).trim_prefix("{").trim_suffix("}") if s[i] == "{" else q.substr(1, q.length() - 2)), true]); i = e + 1
	if o != "": L.append([o, false])
	return L
