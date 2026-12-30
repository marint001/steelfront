extends Node
# Settings: graphics, sound, mouse and keys, kept in user://settings.cfg. "High" is the look the game was made with.
# Keys: the code everywhere asks for the standard key (KEY_T = missile camera). phys() and logic() translate to and from the key the player chose,
# and t("{T} next") writes the chosen key into a text.
const STD := {full = false, vsync = true, fps = 0, scale = 100, aa = 1, shadow = 3, trees = 3200, detail = 100, fx = true, fov = 65, view = 100, grass = 2, show = true, compass = true, signs = true, vol = 100, beep = 100, sens = 100, inv = false, mute = true, temple = false, rest = 120, few = true, fast = true, cpp = true, tip = true} # tip: the commander has not seen the first hint yet
const PRESETS := {low = {scale = 70, aa = 0, shadow = 1, trees = 1200, detail = 40, fx = false, view = 60, grass = 0}, medium = {scale = 85, aa = 1, shadow = 2, trees = 2000, detail = 70, fx = true, view = 80, grass = 1}, high = {scale = 100, aa = 1, shadow = 3, trees = 3200, detail = 100, fx = true, view = 100, grass = 2}, ultra = {scale = 100, aa = 2, shadow = 4, trees = 3200, detail = 160, fx = true, view = 130, grass = 3}}
const SHADOW := [[], [2048, 300, 0], [4096, 450, 1], [4096, 700, 2], [8192, 1200, 3]] # atlas size, distance in metres, softness
const KEYS := [
	["Moving", [[KEY_W, "Forward, more throttle"], [KEY_S, "Back, less throttle"], [KEY_A, "Left"], [KEY_D, "Right"], [KEY_SHIFT, "Sprint, afterburner"], [KEY_SPACE, "Jump, climb. Commander: pause"], [KEY_C, "Down, weapon 4. Commander: follow"], [KEY_G, "Get in or out, unload"], [KEY_I, "Off-road. Commander: deploy"], [KEY_P, "Air support, Shift: spy drone. Commander: airlift"], [KEY_F5, "Flight plan"]]],
	["Fighting", [[KEY_E, "Third weapon"], [KEY_R, "Reload"], [KEY_F, "Flares"], [KEY_B, "Artillery sight"], [KEY_Z, "Shells land together, in the sight"], [KEY_Q, "Send allies"], [KEY_O, "List of units"], [KEY_F2, "Plan a missile attack"], [KEY_F3, "Drone raid"], [KEY_F6, "Strike plan"], [KEY_X, "Satellite recon"], [KEY_V, "Cruise missile salvo"]]],
	["Camera and screens", [[KEY_T, "Missile camera"], [KEY_TAB, "Next missile. Commander: newest unit"], [KEY_Y, "Follow every shot. Commander: patrol"], [KEY_M, "Map"], [KEY_U, "Research"], [KEY_L, "Base defences"], [KEY_J, "Redeploy"], [KEY_H, "Show controls"], [KEY_F4, "Event log"], [KEY_N, "Mute"], [KEY_K, "Autopilot, Shift: go home. Commander: tanks shell"]]]]
const FIXED := [KEY_DELETE, KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_F1, KEY_F11, KEY_CTRL, KEY_ALT, KEY_META, KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_MINUS, KEY_EQUAL, KEY_BRACKETLEFT, KEY_BRACKETRIGHT]
var g; var v := STD.duplicate(); var file := "user://settings.cfg"; var to := {}; var from := {}; var texts := {}; var box: PanelContainer; var body: VBoxContainer; var tab := "Graphics"; var wait := 0; var fps_l: Label; var fps_t := 0.0; var note := ""; var soft := -1
func setup(game, read: bool) -> void:
	g = game; process_mode = PROCESS_MODE_ALWAYS; std_keys()
	if not read: file = "user://settings_test.cfg"
	elif not load_file() and RenderingServer.get_video_adapter_type() in [RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, RenderingDevice.DEVICE_TYPE_CPU]: v.merge(PRESETS.low, true) # first start on a PC without a graphics card
	box = g.hud._box("Settings"); box.get_child(0).custom_minimum_size.x = 900; fps_l = g.hud._lab("", 14, Color(.7, 1, .7)); g.hud.add_child(fps_l); fps_l.set_anchors_preset(Control.PRESET_CENTER_TOP); fps_l.offset_left = -326; fps_l.offset_right = -250; fps_l.offset_top = 36; fps_l.offset_bottom = 56; fps_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; g.hud.keys_changed(); apply()

# ---------------- file ----------------
func load_file() -> bool:
	var c := ConfigFile.new(); if c.load(file) != OK: return false
	for k in STD: # wrong types and values out of range fall back to the standard
		var x = c.get_value("settings", k, STD[k]); if typeof(x) == typeof(STD[k]): v[k] = x
	v.scale = clampi(v.scale, 50, 100); v.aa = clampi(v.aa, 0, 3); v.shadow = clampi(v.shadow, 0, 4); v.trees = clampi(v.trees, 600, 3200); v.detail = clampi(v.detail, 20, 200); v.fov = clampi(v.fov, 50, 100); v.vol = clampi(v.vol, 0, 100); v.beep = clampi(v.beep, 0, 100); v.sens = clampi(v.sens, 10, 400); v.fps = maxi(v.fps, 0); if v.fps > 0: v.fps = clampi(v.fps, 30, 1000)
	v.view = clampi(v.view, 50, 150); v.grass = clampi(v.grass, 0, 3)
	if not c.has_section_key("settings", "grass"): # a file from before 0.12: grass and view distance follow the quality it had
		for p in PRESETS: if PRESETS[p].keys().all(func(k): return k in ["view", "grass"] or v[k] == PRESETS[p][k]): v.view = PRESETS[p].view; v.grass = PRESETS[p].grass
	std_keys()
	for k in to.keys(): var x = c.get_value("keys", str(k), k); if x is int and x > 0 and not x in FIXED: bind(k, x)
	return true
func save_file() -> void:
	var c := ConfigFile.new(); for k in v: c.set_value("settings", k, v[k])
	for k in to: if to[k] != k: c.set_value("keys", str(k), to[k])
	c.save(file)

# ---------------- keys ----------------
func std_keys() -> void:
	to = {}; for s in KEYS: for q in s[1]: to[int(q[0])] = int(q[0])
	_turn()
func _turn() -> void: from = {}; texts = {}; for k in to: from[to[k]] = k
func bind(k: int, p: int) -> int: # the standard key k is now p; whatever used p gets the old key of k, returned here
	var other: int = from.get(p, 0); if other == k: return 0
	if other != 0: to[other] = to[k]
	to[k] = p; _turn(); return other
func phys(k: int) -> int: return to.get(k, k)
func logic(p: int) -> int: return from.get(p, KEY_NONE if to.has(p) else p)
func nm(k: int) -> String: # the name on the player's own keyboard
	var p := phys(k); var q := DisplayServer.keyboard_get_keycode_from_physical(p as Key) if DisplayServer.get_name() != "headless" else p; return OS.get_keycode_string((q if q != 0 else p) as Key)
func t(s: String) -> String:
	if not texts.has(s):
		var o := s; for k in to: o = o.replace("{%s}" % OS.get_keycode_string(k as Key), nm(k))
		texts[s] = o
	return texts[s]
func look(r: Vector2, flip := true) -> Vector2: return Vector2(r.x, -r.y if v.inv and flip else r.y) * v.sens / 100.0

# ---------------- use them ----------------
func apply() -> void:
	var vp := get_viewport(); var full := DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN
	if full != v.full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.full else DisplayServer.WINDOW_MODE_MAXIMIZED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED); Engine.max_fps = v.fps
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if v.scale < 100 else Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = v.scale / 100.0; vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X][v.aa]
	g.sun.shadow_enabled = v.shadow > 0
	if v.shadow > 0: var q: Array = SHADOW[v.shadow]; RenderingServer.directional_shadow_atlas_set_size(q[0], true); g.sun.directional_shadow_max_distance = q[1]
	if v.shadow > 0 and SHADOW[v.shadow][2] != soft: soft = SHADOW[v.shadow][2]; RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][soft]) # only a new value: every call makes the graphics card get all shaders ready again
	g.env.ssao_enabled = v.fx; g.env.glow_enabled = v.fx; g.world.see(v.trees); if g.world.grass: g.world.grass.level(v.grass)
	g.cam.fov = v.fov; if g.wrm != null: g.wrm.check()
	Native.use(v.cpp)
	if Models.detail != v.detail / 100.0: Models.detail = v.detail / 100.0; for e in g.ents: if e.alive: Models.reach(e.m)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v.vol / 100.0, .0001))); g.fx.beeper.volume_db = linear_to_db(maxf(v.beep / 100.0, .0001)); fps_l.visible = v.show
func put(k: String, x) -> void: v[k] = x; apply(); save_file(); show_box()
func full_screen() -> void: v.full = not v.full; apply(); save_file()
func preset() -> String:
	for p in PRESETS: if PRESETS[p].keys().all(func(k): return v[k] == PRESETS[p][k]): return p
	return ""
func _process(dt: float) -> void:
	if not v.show: return
	fps_t -= dt; if fps_t < 0: fps_t = .5; fps_l.text = "%d fps" % Engine.get_frames_per_second()
func _input(e: InputEvent) -> void:
	if not box.visible or not (e is InputEventKey and e.pressed and not e.echo): return
	if wait == 0 and e.physical_keycode != KEY_ESCAPE and get_viewport().gui_get_focus_owner() is LineEdit: return # typing a number
	get_viewport().set_input_as_handled(); var k: int = e.physical_keycode
	if wait == 0:
		if k == KEY_ESCAPE: close()
		return
	if k == KEY_ESCAPE: wait = 0; note = ""
	elif k in FIXED: note = "%s cannot be used, choose another key" % OS.get_keycode_string(k as Key)
	else:
		var o := bind(wait, k); wait = 0; note = "" if o == 0 else "%s was in use: \"%s\" is now %s" % [OS.get_keycode_string(k as Key), label(o), nm(o)]; save_file(); g.hud.keys_changed()
	show_box()
func label(k: int) -> String:
	for s in KEYS: for q in s[1]: if q[0] == k: return q[1]
	return ""

# ---------------- the window ----------------
func open() -> void: wait = 0; note = ""; show_box(); box.show(); box.move_to_front()
func close() -> void: wait = 0; box.hide()
func _row(title: String, info := "") -> HBoxContainer:
	var h := HBoxContainer.new(); body.add_child(h); var l: Label = g.hud._lab(title, 17, g.hud.INK); l.custom_minimum_size.x = 270; h.add_child(l)
	if info != "": l.tooltip_text = info; l.mouse_filter = Control.MOUSE_FILTER_STOP
	return h
func _pick(title: String, k: String, opts: Array, info := "") -> void:
	var h := _row(title, info); for o in opts: var b: Button = g.hud._btn(o[1], func(): put(k, o[0])); b.toggle_mode = true; b.set_pressed_no_signal(v[k] == o[0]); h.add_child(b)
func _slide(title: String, k: String, a: int, b: int, step: int, unit: String) -> void:
	var h := _row(title); var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = step; s.value = v[k]; s.focus_mode = Control.FOCUS_NONE; s.custom_minimum_size = Vector2(420, 34); h.add_child(s); var l: Label = g.hud._lab("%d%s" % [v[k], unit], 17, g.hud.INK); h.add_child(l)
	s.value_changed.connect(func(x): v[k] = int(x); l.text = "%d%s" % [x, unit]; apply()); s.drag_ended.connect(func(_c): save_file())
const FAST := 245 # right end of the slider: no limit. A number that is typed may go up to 1000
func _limit() -> void: # frame rate limit: a slider, and a field for an exact number
	var h := _row("FPS limit", "The most frames per second the game draws. Less keeps the PC cooler and quieter. With V-sync on it never goes above what your screen can show."); var s := HSlider.new(); s.min_value = 30; s.max_value = FAST; s.step = 5; s.value = FAST if v.fps == 0 else mini(v.fps, FAST - 5); s.focus_mode = Control.FOCUS_NONE; s.custom_minimum_size = Vector2(300, 34); h.add_child(s)
	var e := LineEdit.new(); e.name = "FpsField"; e.text = str(v.fps) if v.fps > 0 else ""; e.placeholder_text = "No limit"; e.max_length = 4; e.custom_minimum_size = Vector2(110, 34); e.alignment = HORIZONTAL_ALIGNMENT_CENTER; e.add_theme_font_size_override("font_size", 17); h.add_child(e); h.add_child(g.hud._lab("fps, or type a number", 14))
	s.value_changed.connect(func(x): v.fps = 0 if x >= FAST else int(x); e.text = str(v.fps) if v.fps > 0 else ""; Engine.max_fps = v.fps); s.drag_ended.connect(func(_c): save_file())
	var typed := func(_t = ""): v.fps = clampi(int(e.text), 30, 1000) if int(e.text) > 0 else 0; e.text = str(v.fps) if v.fps > 0 else ""; s.set_value_no_signal(FAST if v.fps == 0 else mini(v.fps, FAST - 5)); Engine.max_fps = v.fps; save_file()
	e.text_submitted.connect(func(_t): typed.call(); e.release_focus()); e.focus_exited.connect(typed)
func _match() -> void: # what can be changed while a match runs. It is saved with the match, not with the settings
	var T = g.tech; var L: Array = T.SIZES; var h := _row("Most units per side", "For you and the enemy."); var s := HSlider.new(); s.name = "SizeSlider"; s.max_value = L.size() - 1; s.focus_mode = Control.FOCUS_NONE; s.custom_minimum_size = Vector2(420, 34); h.add_child(s); var l: Label = g.hud._lab("", 17, g.hud.INK); h.add_child(l); var info: Label = g.hud._lab("", 16); info.custom_minimum_size.x = 880; info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; body.add_child(info)
	var near := 0; for i in L.size(): if absi(L[i] - int(g.S.size)) < absi(L[near] - int(g.S.size)): near = i
	var say := func() -> void:
		l.text = str(g.S.size); info.text = "This is the unit limit now: %d for you, %d for the enemy." % [T.limit(0), T.limit(1)] if not T.on() else "You may have %d units now. All %d need more flags: the limit grows with the flags and bases you hold." % [T.limit(0), g.S.size] if T.limit(0) < g.S.size else "You may have %d units now." % T.limit(0)
		info.text += "\nIt counts for both sides and is saved with this match." + (" Income, storage and the prices of research grow with it, the prices of units stay the same." if T.on() else "") + " Nobody loses units when you lower it.\nMore than 128 units per side needs a fast PC."
	s.value = near; say.call(); s.value_changed.connect(func(x): T.resize(L[int(x)]); say.call())
func _standard() -> void:
	var tip: bool = v.tip; v = STD.duplicate(); v.tip = tip; std_keys(); note = ""; apply(); save_file(); g.hud.keys_changed(); show_box()
func show_box() -> void:
	var c: VBoxContainer = box.get_child(0); while c.get_child_count() > 1: var o := c.get_child(1); c.remove_child(o); o.queue_free()
	c.add_theme_constant_override("separation", 10); var tabs := HBoxContainer.new(); c.add_child(tabs)
	var pages := ["Graphics", "Speed", "Screen", "Sound", "Mouse and keys"]; if g.tech.can_size(): pages.push_front("This match")
	if not tab in pages: tab = "Graphics"
	for n in pages: var b: Button = g.hud._btn(n, func(): tab = n; wait = 0; note = ""; show_box()); b.toggle_mode = true; b.set_pressed_no_signal(tab == n); b.custom_minimum_size.x = 150 if pages.size() < 6 else 140; tabs.add_child(b)
	body = VBoxContainer.new(); body.custom_minimum_size.y = 560; body.add_theme_constant_override("separation", 6); c.add_child(body)
	if tab == "This match": _match()
	elif tab == "Graphics":
		var h := _row("Quality"); var now := preset()
		for p in PRESETS: var b: Button = g.hud._btn(p.capitalize(), func(): v.merge(PRESETS[p], true); apply(); save_file(); show_box()); b.toggle_mode = true; b.set_pressed_no_signal(p == now); h.add_child(b)
		if now == "": h.add_child(g.hud._lab("your own mix", 15))
		_pick("3D resolution", "scale", [[50, "50%"], [70, "70%"], [85, "85%"], [100, "Full"]], "Helps most on a slow graphics card. Text stays sharp.")
		_pick("Shadows", "shadow", [[0, "Off"], [1, "Low"], [2, "Medium"], [3, "High"], [4, "Ultra"]]); _pick("View distance", "view", [[60, "Near"], [80, "Medium"], [100, "Far"], [130, "Very far"]], "How far you see land. More when you fly high."); _pick("Grass", "grass", [[0, "Off"], [1, "Low"], [2, "Medium"], [3, "High"]], "Grass around you. Costs a little speed."); _pick("Trees and houses up to", "trees", [[1200, "1.2 km"], [2000, "2 km"], [3200, "3.2 km"]]); _pick("Model detail", "detail", [[40, "Low"], [70, "Medium"], [100, "High"], [160, "Ultra"]], "How far away vehicles keep their full detail")
		_pick("Smooth edges", "aa", [[0, "Off"], [1, "2x"], [2, "4x"], [3, "8x"]]); _pick("Soft shading and glow", "fx", [[false, "Off"], [true, "On"]])
	elif tab == "Speed":
		_pick("Units and missiles far away", "few", [[true, "Every third step"], [false, "Every step"]], "Faster battles: vehicles, planes, helicopters and missiles. Speeds, travel times and hits stay the same. If something far away looks wrong, choose Every step: that is how it was before.")
		_pick("Large battles", "fast", [[true, "Fast calculation"], [false, "As before"]], "Fast remembers who is where and how high the ground is instead of asking again and again. Both ways follow the same rules. If units behave strangely, choose As before.")
		if Native.there(): _pick("Rules in C++", "cpp", [[true, "Fast library"], [false, "GDScript"]], "The slowest rules also exist in C++, with the same answers. If something behaves strangely, choose GDScript: that is how it was before.")
		_limit()
	elif tab == "Screen":
		_slide("Field of view", "fov", 50, 100, 1, "°")
		_pick("Window", "full", [[false, "Window"], [true, "Full screen"]]); _pick("Wait for the screen (V-sync)", "vsync", [[false, "Off"], [true, "On"]], "Stops the picture from tearing"); _pick("Show frame rate (fps)", "show", [[false, "Off"], [true, "On"]], "Small, at the top left")
		_pick("Compass", "compass", [[false, "Off"], [true, "On"]]); _pick("Signs over capture points", "signs", [[false, "Off"], [true, "On"]], "Name, owner and distance. The nearest ones you can take also show at the edge of the screen.")
		_pick("New units wait at their base or flag", "rest", [[0, "No"], [60, "1 min"], [120, "2 min"], [300, "5 min"]], "Commander mode: so long a new unit waits for your order before it decides for itself. It defends itself meanwhile.")
		_pick("Your radars and missiles", "mute", [[true, "Switch off by themselves"], [false, "Always on"]], "When an anti-radar missile comes, a radar sometimes switches off for 30 to 60 seconds so that the missile misses. It is blind that long.")
		_pick("Temples", "temple", [[false, "Cannot be damaged"], [true, "Can be damaged"]], "The nine Khmer temples on the map. When they can be damaged, shells and bombs break their walls piece by piece and roofs fall in. You may change it during a match; what is broken stays broken until the next one.")
	elif tab == "Sound": _slide("Everything", "vol", 0, 100, 5, "%"); _slide("Warning beeps", "beep", 0, 100, 5, "%")
	else:
		_slide("Mouse speed", "sens", 10, 300, 5, "%"); _pick("Mouse up and down", "inv", [[false, "Normal"], [true, "Reversed"]]); body.add_child(g.hud._lab("Click a key, then press the new one. Esc cancels." if note == "" else note, 15, g.hud.KH)); var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 26); body.add_child(cols)
		for s in KEYS:
			var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 2); cols.add_child(col); col.add_child(g.hud._lab(s[0], 15))
			for q in s[1]:
				var k: int = q[0]; var h := HBoxContainer.new(); col.add_child(h); var l: Label = g.hud._lab(q[1], 15, g.hud.INK); l.custom_minimum_size.x = 190; h.add_child(l)
				var b: Button = g.hud._btn("..." if wait == k else nm(k), func(): wait = k; note = "Press the new key for \"%s\"" % q[1]; show_box(), wait == k); b.custom_minimum_size.x = 96; b.add_theme_font_size_override("font_size", 15); h.add_child(b)
	var f := HBoxContainer.new(); c.add_child(f); f.add_child(g.hud._btn("Close", close, true)); f.add_child(g.hud._btn("Everything back to standard", _standard))
	g.hud.fit(box) # the page with the keys is taller than a small screen
