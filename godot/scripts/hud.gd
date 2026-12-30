extends Control
# HUD, menus and maps, drawn with the canvas API.
const BLUE := Color(.36, .65, 1); const RED := Color(1, .36, .3); const KH := Color(.84, .78, .56); const INK := Color(.93, .95, .92); const DIM := Color(.68, .72, .66); const PANEL := Color(.055, .08, .06, .78)
const Keys := preload("res://scripts/keys.gd")
var g; var font: Font; var bold: FontVariation; var map_tex: Texture2D; var span := 10000.0; var big := false; var help := false; var killer := ""; var block_fire := false
var msg_t := 0.0; var msg_s := ""; var msg_c := INK; var feeds: Array = []; var menu: Control; var spawn_box: Control; var pause_box: Control; var end_box: Control; var end_l: Label; var end_t: VBoxContainer; var pause_t: VBoxContainer; var spawn_n: Label; var sm_t := 0.0; var lic_box: PanelContainer; var spawn_l: Label; var unit_grid: GridContainer; var kit_row: GridContainer; var smap: Control; var sv := {x = 0.0, z = 0.0, span = 0.0}
var howto; var netv; var fort; var army; var plan; var raid; var flights; var strike; var intel; var evts; var fort_b: Button; var tech_box: PanelContainer; var tb := {}; var tech_l: Label; var tech_n: Label; var tech_a: Button; var tech_t := 0.0; var saves_box: PanelContainer; var save_b: Button; var tech_b: Button; var tech_c: Button
func keys_changed() -> void: # buttons that show a key
	tech_b.text = g.opt.t("Research  {U}"); tech_c.text = g.opt.t("Close  {U}"); fort_b.text = g.opt.t("Defences  {L}"); fort.keys_changed(); g.cmd.keys_changed()
func kmh(u: Ent) -> int: return roundi(absf(u.speed if u.dom == "sea" or (u.dom == "ground" and u.kin != "inf") else u.vel.length()) * 3.6)
func km(m: float) -> String: return "%d m" % roundi(m) if m < 1000 else "%.1f km" % (m / 1000) if m < 10000 else "%d km" % roundi(m / 1000)
func setup(game) -> void:
	g = game; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; font = load("res://data/font.woff2"); var im := Image.new(); im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://data/map.bin")); _paint_rivers(im); map_tex = ImageTexture.create_from_image(im); sv.span = 2 * maxf(Map.hx, Map.hz)
	bold = FontVariation.new(); bold.base_font = font; bold.variation_embolden = .8
	var th := Theme.new(); th.default_font = font; th.default_font_size = 18; theme = th; mm = Control.new(); mm.clip_contents = true; mm.mouse_filter = MOUSE_FILTER_IGNORE; mm.hide(); mm.draw.connect(func(): draw_map(mm, Rect2(Vector2.ZERO, mm.size), mm_c.x, mm_c.y, mm_s, true); if g.shot != null and not big: g.sht.mark(mm, mm_s)); add_child(mm); _menu(); _spawn(); _boxes(); _tech(); fort = load("res://scripts/fort_view.gd").new(); fort.setup(self); army = load("res://scripts/army_view.gd").new(); army.setup(self); plan = load("res://scripts/plan_view.gd").new(); plan.setup(self); raid = load("res://scripts/raid_view.gd").new(); raid.setup(self); flights = load("res://scripts/flight_view.gd").new(); flights.setup(self); strike = load("res://scripts/strike_view.gd").new(); strike.setup(self); intel = load("res://scripts/intel.gd").new(); intel.setup(self); evts = load("res://scripts/log_view.gd").new(); evts.setup(self); netv = load("res://scripts/net_view.gd").new(); netv.setup(self); howto = load("res://scripts/howto.gd").new(); add_child(howto); howto.setup(self); process_mode = PROCESS_MODE_ALWAYS; keep_wheel(self)
func keep_wheel(n: Node) -> void: # the wheel over a window or a map is only for that window: without this Godot hands it on to the game behind it, which zooms too
	for c in n.get_children():
		if not c is Control: continue
		if c is ScrollContainer: c.mouse_filter = MOUSE_FILTER_STOP
		if c.mouse_filter == MOUSE_FILTER_STOP: c.mouse_force_pass_scroll_events = false
		else: keep_wheel(c)
func _sb(c: Color, r := 8, pad := 12) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(pad); s.border_color = Color(1, 1, 1, .14); s.set_border_width_all(1); return s
func _btn(t: String, f: Callable, hot := false) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = FOCUS_NONE; b.add_theme_stylebox_override("normal", _sb(KH if hot else Color(1, 1, 1, .08), 7, 9)); b.add_theme_stylebox_override("hover", _sb(KH.lightened(.2) if hot else Color(1, 1, 1, .2), 7, 9)); b.add_theme_stylebox_override("pressed", _sb(KH, 7, 9)); b.add_theme_stylebox_override("disabled", _sb(Color(1, 1, 1, .03), 7, 9))
	b.add_theme_color_override("font_pressed_color", Color(.1, .1, .06)); if hot: for k in ["font_color", "font_hover_color"]: b.add_theme_color_override(k, Color(.1, .1, .06))
	b.pressed.connect(f); return b
func _lab(t: String, s := 16, c := DIM) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); return l
func _seg(par: Control, title: String, key: String, opts: Array, rows := false, done := Callable()) -> void: # rows: as many as it needs
	par.add_child(_lab(title, 14)); var h: Container = HFlowContainer.new() if rows else HBoxContainer.new(); par.add_child(h); var grp := ButtonGroup.new()
	for o in opts: var b := _btn(o[1], func(): g.S[key] = o[0]; if done.is_valid(): done.call()); b.toggle_mode = true; b.button_group = grp; b.button_pressed = str(g.S[key]) == str(o[0]); h.add_child(b)
var pickers := []
func country(par: Control, changed: Callable) -> void: # US, China or Russia: which equipment to look at and deploy, for a side that has all three
	var r := HBoxContainer.new(); par.add_child(r); var grp := ButtonGroup.new()
	for f in g.FACS:
		var b := _btn(g.FAC[f].n, func(): g.view[0] = f; _pickers(); changed.call()); b.toggle_mode = true; b.button_group = grp; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 14); b.set_meta("f", f); r.add_child(b)
	pickers.append(r); _pickers()
func _pickers() -> void:
	for r in pickers:
		r.visible = g.mixed(0)
		for b in r.get_children(): b.set_pressed_no_signal(b.get_meta("f") == g.view[0])
func _slide(par: Control, title: String, key: String, vals: Array) -> void:
	var l := _lab("%s: %d" % [title, g.S[key]], 14); par.add_child(l); var s := HSlider.new(); s.max_value = vals.size() - 1; s.focus_mode = FOCUS_NONE; s.custom_minimum_size.y = 22; var near := 0
	for i in vals.size(): if absi(vals[i] - int(g.S[key])) < absi(vals[near] - int(g.S[key])): near = i
	s.value = near
	s.value_changed.connect(func(x): g.S[key] = vals[int(x)]; l.text = "%s: %d" % [title, g.S[key]]); par.add_child(s)
var m_row := {} # parts of the menu that belong to some game modes only
func _mode_rows() -> void:
	if not m_row.has("start"): return # the menu is still being built
	m_row.empty.visible = g.S.role == "command" and g.S.mode != "sandbox"; m_row.hold.visible = g.S.mode == "city"; m_row.pts.visible = g.S.mode == "capture"; m_row.prog.visible = g.S.mode in ["capture", "city"]; m_row.start.visible = m_row.prog.visible
const PTS := [1000, 2000, 3000, 4000]
func _points(par: Control) -> void: # tickets of both sides at the start: four sizes, or any number
	par.add_child(_lab("Points per side at the start (more: longer match)", 14)); var r := HBoxContainer.new(); par.add_child(r); var grp := ButtonGroup.new(); var own := SpinBox.new(); own.min_value = 100; own.max_value = 20000; own.step = 100; own.value = int(g.S.pts) if int(g.S.pts) > 0 else 2000; own.custom_minimum_size.x = 120
	for n in PTS + [-1, 0]: # -1: endless, 0: a number of your own
		var b := _btn(comma(n) if n > 0 else "Endless" if n < 0 else "Custom", func(): own.visible = n == 0; g.S.pts = n if n > 0 else 0 if n < 0 else int(own.value)); b.toggle_mode = true; b.button_group = grp; b.button_pressed = n > 0 and n == int(g.S.pts) or n < 0 and int(g.S.pts) <= 0 or n == 0 and int(g.S.pts) > 0 and not PTS.has(int(g.S.pts)); b.tooltip_text = "No points. The match goes on until a side has no flag and no base left, or until you stop." if n < 0 else ""; r.add_child(b); if n == 0: own.visible = b.button_pressed; b.set_meta("own", own)
	own.value_changed.connect(func(x): g.S.pts = int(x)); r.add_child(own)
func comma(n: int) -> String: return "%d,%03d" % [n / 1000, n % 1000] if n >= 1000 else str(n)
func _menu() -> void:
	menu = PanelContainer.new(); menu.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .86), 0, 22)); add_child(menu); menu.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE); menu.custom_minimum_size.x = 664; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.alignment = BoxContainer.ALIGNMENT_CENTER; menu.add_child(v)
	v.add_child(_lab("Steel Front", 50, INK)); var s := _lab("The whole Thailand–Cambodia border and 100 km on each side, built from real elevation data. Version %s." % ProjectSettings.get_setting("application/config/version"), 16); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(s); var fc := [["mix", "All"], ["us", "US"], ["cn", "China"], ["ru", "Russia"]]
	var two := func() -> Array: var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 26); v.add_child(r); var a := VBoxContainer.new(); var b := VBoxContainer.new(); r.add_child(a); r.add_child(b); return [a, b]
	var ro: Array = two.call(); _seg(ro[0], "Your role", "role", [["fight", "Fight as one unit"], ["command", "Command the army"]], false, _mode_rows); _seg(ro[1], "Your army at the start", "empty", [[false, "Ready"], [true, "None, I choose it"]])
	var ar: Array = two.call(); _seg(ar[0], "Your arsenal", "fb", fc); _seg(ar[1], "Enemy arsenal", "fr", fc); _seg(v, "Game mode", "mode", [["capture", "Capture points"], ["destroy", "Destroy infrastructure"], ["hunt", "Missile hunt"], ["city", "City defence"], ["sandbox", "Sandbox"]], true, _mode_rows); var sd: Array = two.call(); _seg(sd[0], "Your side of the border", "side", [["th", "Thai"], ["kh", "Cambodian"]]); _seg(sd[1], "Difficulty", "diff", [[0, "Recruit"], [1, "Regular"], [2, "Veteran"]]); m_row = {empty = ro[1]}; for k in ["hold", "prog", "pts"]: m_row[k] = VBoxContainer.new(); m_row[k].add_theme_constant_override("separation", 4); v.add_child(m_row[k])
	_seg(m_row.hold, "Hold the cities for", "hold", [[30, "30 min"], [60, "1 hour"], [90, "1½ hours"], [120, "2 hours"], [0, "Endless"]]); _seg(m_row.prog, "Both sides start with", "prog", [[true, "Small force, Cold War equipment"], [false, "Full modern army"]]); var sl: Array = two.call(); for q in sl: q.custom_minimum_size.x = 285
	_points(m_row.pts); m_row.start = sl[1]; _slide(sl[1], "Units per side at the start", "start", [1, 2, 3, 5, 8, 10, 15, 20, 30, 40, 60, 80, 100]); _slide(sl[0], "Most units per side (above 128: fast PC)", "size", [1, 2, 4, 8, 16, 24, 32, 48, 64, 80, 96, 128, 160, 192, 256]); _mode_rows()
	var h := HBoxContainer.new(); h.add_child(_btn("  Start  ", func(): menu.hide(); g.start(), true)); h.add_child(_btn("Two players", func(): netv.open())); h.add_child(_btn("Load game", show_saves)); h.add_child(_btn("How to play", func(): howto.open("First steps"))); v.add_child(h); h.add_child(_btn("Settings", func(): g.opt.open())); h.add_child(_btn("Licences", func(): lic_box.show())); h.add_child(_btn("Quit", func(): get_tree().quit()))
	var c := _lab("Elevation: Mapzen Terrain Tiles (SRTM, ETOPO1 and others). Borders and lakes: Natural Earth. Sea areas: Flanders Marine Institute, marineregions.org, CC BY 4.0. Towns: GeoNames, CC BY 4.0. Roads and rivers: © OpenStreetMap contributors, ODbL. The conflict shown is fictional.", 12); c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(c)
const PER := 5 # units side by side on the respawn screen, after the name of their group
func _spawn() -> void:
	spawn_box = PanelContainer.new(); spawn_box.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .9), 12, 18)); add_child(spawn_box); spawn_box.hide(); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); spawn_box.add_child(h)
	smap = Control.new(); smap.custom_minimum_size = Vector2(660, 660); smap.clip_contents = true; smap.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(smap); smap.draw.connect(func(): draw_map(smap, Rect2(Vector2.ZERO, smap.size), sv.x, sv.z, sv.span, true, true)); smap.gui_input.connect(_smap_in); var v := VBoxContainer.new(); v.custom_minimum_size.x = 960; h.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top); var tl := _lab("Choose your deployment", 34, INK); tl.size_flags_horizontal = SIZE_EXPAND_FILL; top.add_child(tl); tech_b = _btn(g.opt.t("Research  {U}"), toggle_tech); top.add_child(tech_b); fort_b = _btn(g.opt.t("Defences  {L}"), func(): fort.toggle()); top.add_child(fort_b); spawn_l = _lab("", 20, Color(1, .82, .3)); v.add_child(spawn_l); country(v, show_spawn); unit_grid = GridContainer.new(); unit_grid.columns = PER + 1; v.add_child(unit_grid); kit_row = GridContainer.new(); kit_row.columns = 5; v.add_child(kit_row); var n := _lab("Click a blue flag or base on the map, then a unit. Scroll to zoom the map. Jets start at the hangars of the nearest airbase and ships at the nearest port.", 14); n.custom_minimum_size.x = 960; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(n)
	spawn_n = _lab("", 15, Color(1, .75, .4)); spawn_n.custom_minimum_size.x = 960; spawn_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(spawn_n)
func _paint_rivers(im: Image) -> void: # onto the picture of the whole country
	im.convert(Image.FORMAT_RGB8); var k := im.get_width() / Map.full; var s := im.get_size(); var c := Color(.26, .48, .62)
	for r in Map.riv:
		var p: PackedFloat64Array = r.p; var last := Vector2i(-9, -9)
		for i in range(0, p.size(), 4):
			var q := Vector2i(floori((p[i] + Map.hx) * k), floori((p[i + 1] + Map.hz) * k)); if q == last or q.x < 0 or q.y < 0 or q.x >= s.x - 1 or q.y >= s.y - 1: continue
			var n := maxi(absi(q.x - last.x), absi(q.y - last.y)) if last.x >= 0 else 1
			for j in range(1, n + 1): var v := q if n == 1 else Vector2i((Vector2(last).lerp(Vector2(q), float(j) / n)).round()); im.set_pixelv(v, im.get_pixelv(v).lerp(c, .8)); if p[i + 2] > 150: im.set_pixelv(v + Vector2i(1, 0), c); im.set_pixelv(v + Vector2i(0, 1), c)
			last = q
func _smap_in(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	var u: Vector2 = e.position / smap.size - Vector2(.5, .5); var wx: float = sv.x + u.x * sv.span; var wz: float = sv.z + u.y * sv.span; var f: float = Map.full
	if e.button_index == MOUSE_BUTTON_LEFT:
		var bd: float = pow(24 * sv.span / smap.size.x, 2)
		for p in g.spawn_points(0): var d: float = pow(p.x - wx, 2) + pow(p.z - wz, 2); if d < bd: bd = d; g.spawn_sel = p
		show_spawn()
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN: var n: float = g.sat.zoom(sv.span, e.button_index == MOUSE_BUTTON_WHEEL_UP, f); var q: float = n / sv.span; var c := Map.hold(Vector2(wx + (sv.x - wx) * q, wz + (sv.z - wz) * q), n, n); sv.x = c.x; sv.z = c.y; sv.span = n; smap.queue_redraw()
func show_spawn() -> void:
	spawn_n.visible = g.S.mode == "hunt" or g.tech.personal(); tech_b.visible = g.tech.on(); fort_b.visible = g.fort.on(); spawn_n.text = "You have %d points. Vehicles and aircraft cost points, riflemen are free. You earn points by destroying enemies and by taking flags yourself." % int(g.tech.pts) if g.S.mode != "hunt" else "%d hidden launchers are firing at your cities. You lose if 3 cities fall. Every launch marks a search area in orange: get there and find the launcher before it moves. Helicopters and jets search best." % g.hunt.left()
	_pickers(); spawn_box.show(); spawn_l.text = ({flag = "Flag: ", cv = "Carrier: "}.get(g.spawn_sel.get("kind", ""), "Base: ")) + g.spawn_sel.get("n", "none"); for c in unit_grid.get_children(): c.queue_free()
	var gr := ""; var col := 0
	for i in g.ORDER.size():
		var ty: String = g.ORDER[i]; var d: Dictionary = g.udef(0, ty); var G: String = g.group(ty)
		if G != gr or col == PER: # a new line, with the name of the group in front of its first one
			while gr != "" and col < PER: unit_grid.add_child(Control.new()); col += 1
			var l := _lab(G if G != gr else "", 14, KH); l.custom_minimum_size.x = 96; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_vertical = SIZE_SHRINK_CENTER; unit_grid.add_child(l); gr = G; col = 0
		col += 1; var b := _btn("%s  %s\n%s" % ["1234567890-"[i] if i < 11 else " ", d.n, army.speed(d)[0] + " · " + d.role if not g.tech.on() else "Research it first" if g.tech.gen(0, ty) < 0 else "%s · %d points · %s" % [army.speed(d)[0], g.tech.fee(ty), d.role] if g.tech.personal() and g.tech.fee(ty) > 0 else army.speed(d)[0] + " · " + d.role], func(): g.deploy(ty); if g.state == "play": spawn_box.hide()); b.disabled = not g.avail(0, ty) or not g.tech.can_pay(ty) or not g.rep.supplies(0, ty, g.spawn_sel); if g.tech.gen(0, ty) >= 0 and not g.rep.supplies(0, ty, g.spawn_sel): b.text = "%s  %s\n%s" % ["1234567890-"[i] if i < 11 else " ", d.n, g.rep.why(0, ty, g.spawn_sel)]
		b.tooltip_text = (d.role + "\n" + army.speed(d)[1] + "\n" + army.about(d)).strip_edges(); b.custom_minimum_size = Vector2(168, 54); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 14); b.clip_text = true; unit_grid.add_child(b)
	_kit_row(); smap.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame; fit(spawn_box)
func _kit_row() -> void: # loadouts of the jets, bombers and ships the player takes over
	for c in kit_row.get_children(): kit_row.remove_child(c); c.queue_free()
	for ty in g.ld.KINDS:
		var O: Array = g.ld.mine(ty); if O.is_empty() or not g.avail(0, ty): continue
		var b := OptionButton.new(); b.fit_to_longest_item = false; b.focus_mode = FOCUS_NONE; b.custom_minimum_size = Vector2(188, 38); b.clip_text = true; b.add_theme_font_size_override("font_size", 14); kit_row.add_child(b)
		for q in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(q, _sb(Color(1, 1, 1, .08 if q == "normal" else .2), 7, 9))
		for k in O: b.add_item("%s: %s" % [g.ld.KINDS[ty], g.ld.title(k)]); b.set_item_tooltip(b.item_count - 1, g.ld.text(ty, k))
		b.selected = O.find(g.ld.chosen(ty)); b.tooltip_text = g.ld.text(ty, g.ld.chosen(ty))
		b.item_selected.connect(func(i): g.ld.sel[ty] = O[i]; b.tooltip_text = g.ld.text(ty, O[i]))
	for ty in g.ORDER: # soldiers in the transport the player takes
		var most: int = g.tr.most(ty) if g.tech.gen(0, ty) >= 0 else 0; if most == 0 or not g.avail(0, ty): continue
		var b := OptionButton.new(); b.fit_to_longest_item = false; b.focus_mode = FOCUS_NONE; b.custom_minimum_size = Vector2(188, 38); b.clip_text = true; b.add_theme_font_size_override("font_size", 14); kit_row.add_child(b); var c: int = g.tech.price(0, "inf")
		for q in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(q, _sb(Color(1, 1, 1, .08 if q == "normal" else .2), 7, 9))
		for i in most + 1: b.add_item("%s: %s" % [{hmv = "Truck", apc = "APC", uh60 = "Heli"}.get(ty, g.cmd.SHORT[ty]), "no soldiers" if i == 0 else "%d soldier%s" % [i, "" if i == 1 else "s"]] + (" (+%d supply)" % (i * c) if g.tr.use_supply() and i > 0 else ""))
		b.selected = g.tr.wanted(ty); b.tooltip_text = "Soldiers on board when you take a %s" % g.udef(0, ty).n + (", each costs your side %d supply" % c if g.tr.use_supply() else ""); b.item_selected.connect(func(i): g.tr.choose(ty, i))
	if g.eye_.known(0): var c := _btn("", func(): g.eye_.want = not g.eye_.want; _kit_row()); c.clip_text = true; c.text = "Vehicles: %s" % ("with small radar" + (" (+1 point)" if g.tech.personal() else "") if g.eye_.want else "no small radar"); c.toggle_mode = true; c.set_pressed_no_signal(g.eye_.want); c.custom_minimum_size = Vector2(188, 38); c.add_theme_font_size_override("font_size", 14); c.tooltip_text = "Warns of drones within 3 km and aircraft within 8 km"; kit_row.add_child(c)
	for q in [["want", g.ext.known(0), "Carriers", "anti-tank missile", g.ext.COST, "For trucks and carriers that have none. It is on the next free button"], ["want_s", g.ext.ready(0), "Howitzers", "guided shells", g.ext.SET, "Four shells that hit within 5 m, only an enemy your side sees now"]]:
		if q[1]: var c := _btn("", func(): g.ext.set(q[0], not g.ext.get(q[0])); _kit_row()); c.clip_text = true; c.text = "%s: %s%s" % [q[2], "" if g.ext.get(q[0]) else "no ", q[3]] + (" (+%d)" % q[4] if g.ext.get(q[0]) and g.tech.personal() else ""); c.toggle_mode = true; c.set_pressed_no_signal(g.ext.get(q[0])); c.custom_minimum_size = Vector2(188, 38); c.add_theme_font_size_override("font_size", 14); c.tooltip_text = q[5]; kit_row.add_child(c)
func _boxes() -> void:
	pause_box = _box("Paused"); pause_box.get_child(0).add_child(_btn("Resume", toggle_pause, true)); save_b = _btn("Save game", func(): msg("Game saved" if g.save.write("save") else "Saving failed", INK); toggle_pause()); pause_box.get_child(0).add_child(save_b); pause_box.get_child(0).add_child(_btn("How to play  F1", func(): howto.open())); pause_box.get_child(0).add_child(_btn("Settings", func(): g.opt.open())); pause_box.get_child(0).add_child(_btn("Main menu", func(): g.save.autosave(); toggle_pause(); to_menu())); pause_box.get_child(0).add_child(_btn("Quit", func(): g.save.autosave(); get_tree().quit())); saves_box = _box("Saved games"); end_box = _box("Victory"); end_l = end_box.get_child(0).get_child(0); end_t = VBoxContainer.new(); end_box.get_child(0).add_child(end_t); end_box.get_child(0).add_child(_btn("Event log", func(): evts.open())); end_box.get_child(0).add_child(_btn("Main menu", to_menu, true)); pause_t = VBoxContainer.new(); pause_box.get_child(0).add_child(pause_t)
	lic_box = _box("Licences"); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(900, 560); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; var parts := PackedStringArray()
	for c in Engine.get_copyright_info(): for q in c.parts: parts.append("%s: © %s (%s)" % [c.name, ", ".join(q.copyright), q.license])
	var l := _lab("This game uses Godot Engine.\n\n%s\n\nLibraries inside Godot Engine\n%s\n\nFont\n%s" % [Engine.get_license_text(), "\n".join(parts), FileAccess.get_file_as_string("res://data/font-licence.txt")], 14); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 880; sc.add_child(l)
	lic_box.get_child(0).add_child(sc); lic_box.get_child(0).add_child(_btn("Close", func(): lic_box.hide(), true)); lic_box.set_anchors_and_offsets_preset(PRESET_CENTER)
func _box(t: String) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .93), 12, 28)); var v := VBoxContainer.new(); v.custom_minimum_size.x = 320; p.add_child(v); v.add_child(_lab(t, 40, INK)); add_child(p); p.set_anchors_and_offsets_preset(PRESET_CENTER); p.hide(); return p
func toggle_pause() -> void:
	g.opt.close(); var p := not get_tree().paused; get_tree().paused = p; pause_box.visible = p; save_b.disabled = not g.save.can(); save_b.text = "Save game" if g.S.mode != "hunt" else "Missile hunt cannot be saved"; if p: losses(pause_t, false); fit(pause_box)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if g.state == "play" and not p else Input.MOUSE_MODE_VISIBLE
func escape() -> void:
	if tech_box.visible: toggle_tech()
	elif big and not get_tree().paused: g.guide.open_map(false)
	elif fort.box.visible: fort.toggle()
	elif army.box.visible: army.close()
	elif plan.box.visible: plan.close()
	elif raid.box.visible: raid.close()
	elif flights.box.visible: flights.close()
	elif strike.box.visible: strike.close()
	elif evts.box.visible: evts.close()
	elif intel.box.visible: intel.close()
	else: toggle_pause()
func to_menu() -> void: # the menu is made again because a loaded game may have changed the settings
	g.net.close(); netv.box.hide(); g.sand.leave(); menu.free(); _menu(); move_child(menu, 0); tech_box.hide(); fort.box.hide(); army.close(); plan.close(); raid.close(); flights.close(); strike.close(); intel.close(); evts.close(); end_box.hide(); spawn_box.hide(); pause_box.hide(); g.new_match(true); g.state = "menu"; menu.show(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func end_text(win: bool) -> void: end_l.text = "%s\n%d min" % ["Victory" if win else "Defeat", int(g.match_t / 60)] + ("\n%d of %d launchers destroyed · %d of %d cities standing\n%d missiles fired, %d stopped" % [g.hunt.total - g.hunt.left(), g.hunt.total, g.hunt.standing(), g.hunt.cities.size(), g.hunt.fired, g.hunt.stopped] if g.hunt.on() else "\n%d of %d cities held" % [g.city.held(), g.city.towns().size()] if g.city.on() else ""); end_l.add_theme_font_size_override("font_size", 26); losses(end_t, true); spawn_box.hide(); tech_box.hide(); end_box.show(); fit(end_box)
func losses(v: VBoxContainer, all: bool) -> void: # table of what both sides lost, counted in g.lost. During the match (all = false) only the enemy losses Blue knows about
	for c in v.get_children(): v.remove_child(c); c.queue_free()
	var t := GridContainer.new(); t.columns = 3; t.add_theme_constant_override("h_separation", 30); t.add_theme_constant_override("v_separation", 1); v.add_child(t); var st: Dictionary = g.stats; var foe: Array = st.lost[1] if all else st.seen; var R := [["Lost", "Your army", "Enemy" if all else "Enemy, seen"]]
	for i in foe.size(): R.append([g.LOST[i], comma(st.lost[0][i]), comma(foe[i])])
	for r in R: for i in 3: var l := _lab(r[i], 17, INK if r != R[0] else [DIM, BLUE, RED][i]); l.size_flags_horizontal = SIZE_EXPAND_FILL; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if i else HORIZONTAL_ALIGNMENT_LEFT; t.add_child(l)
	if st.me or g.S.role == "fight" or g.player != null or st.kills + st.deaths > 0: v.add_child(_lab("You yourself: %d kill%s, %d death%s" % [st.kills, "" if st.kills == 1 else "s", st.deaths, "" if st.deaths == 1 else "s"], 17, INK))
func fit(b: Control) -> void: # in the middle of the screen, a little smaller when it would not fit
	b.reset_size(); b.scale = Vector2.ONE * minf(1, minf((size.x - 16) / b.size.x, (size.y - 16) / b.size.y)); b.position = (size - b.size * b.scale) / 2
func msg(t: String, c := INK) -> void:
	if g != null and g.me == 1: g.hq.note("msg", [t, c]); return # said while something runs for Red, see hq.gd
	msg_s = t; msg_c = c; msg_t = 2.6
func feed(a: String, ta: int, b: String, tb: int, verb := "▸") -> void: feeds.push_front([a, ta, b, tb, verb, 9.0]); feeds.resize(mini(feeds.size(), 6))
func _process(dt: float) -> void:
	msg_t -= dt; for f in feeds: f[5] -= dt
	feeds = feeds.filter(func(f): return f[5] > 0); if g and g.state == "spawn": if not spawn_box.visible: show_spawn()
	if g and g.state != "spawn" and spawn_box.visible: spawn_box.hide()
	sm_t -= dt; if spawn_box.visible and sm_t < 0: sm_t = .4; smap.queue_redraw()
	tech_t -= dt; if tech_box.visible and tech_t < 0: tech_t = .25; _tech_refresh()
	if g: fort.tick(dt); army.tick(dt); plan.tick(dt); raid.tick(dt); flights.tick(dt); strike.tick(dt); intel.tick(dt); evts.tick(dt); netv.tick(dt)
	if big and g and g.state != "play": big = false
	if big and not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	block_fire = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
func tx(p: Vector2, s: String, sz := 16, c := INK, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, ci: CanvasItem = null) -> void:
	var o: CanvasItem = ci if ci else self
	if al != HORIZONTAL_ALIGNMENT_LEFT: p.x -= w / 2 if al == HORIZONTAL_ALIGNMENT_CENTER else w
	o.draw_string_outline(font, p, s, al, w, sz, 5, Color(0, 0, 0, .65)); o.draw_string(font, p, s, al, w, sz, c)
func tk(p: Vector2, s: String, sz := 13, c := DIM, al := HORIZONTAL_ALIGNMENT_LEFT, ci: CanvasItem = null) -> void: # text with keys: "{K} research" shows the player's own key, bold and yellow
	var L := Keys.parts(g, s); var W := L.map(func(q): return (bold if q[1] else font).get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x); var o: CanvasItem = ci if ci else self
	if al != HORIZONTAL_ALIGNMENT_LEFT: p.x -= W.reduce(func(a, b): return a + b, 0.0) * (.5 if al == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
	for i in L.size():
		var f: Font = bold if L[i][1] else font; o.draw_string_outline(f, p, L[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 5, Color(0, 0, 0, .65)); o.draw_string(f, p, L[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Keys.KEY if L[i][1] else c); p.x += W[i]
func proj(p: Vector3) -> Vector2: # INF when it is not on the screen; far-off points cannot be drawn
	if g.cam.is_position_behind(p): return Vector2.INF
	var q: Vector2 = g.cam.unproject_position(p); return q if Rect2(Vector2.ZERO, size).grow(200).has_point(q) else Vector2.INF
func draw_roads(o: CanvasItem, r: Rect2, cx: float, cz: float, sp: float, w := 2.0) -> void:
	var k := r.size.x / sp; var P := func(x: float, z: float) -> Vector2: return r.position + Vector2((x - cx) * k, (z - cz) * k) + r.size / 2
	var seen := {}; var close := k > .25
	for i in range(floori((cx - sp / 2) / 500), ceili((cx + sp / 2) / 500)): for j in range(floori((cz - sp * r.size.y / r.size.x / 2) / 500), ceili((cz + sp * r.size.y / r.size.x / 2) / 500)): var l = Map.rhash.get(Vector2i(i, j)); if l != null: for q in range(0, l.size(), 2): seen[l[q] * 4096 + l[q + 1]] = 1
	for pass_ in (2 if close else 1): for id in seen:
		var E: Dictionary = Map.re[id / 4096]; var i: int = (id % 4096) * 2; if close and E.has("br") and E.br.has(i / 2): continue # a bridge
		var q := cut_line(r.grow(8), P.call(E.p[i], E.p[i + 1]), P.call(E.p[i + 2], E.p[i + 3])); if q.is_empty(): continue
		if close: var W: float = maxf(w * 1.6, Map.ROADW[E.cls] * k); o.draw_line(q[0], q[1], Color(.47, .42, .33) if pass_ == 0 else Color(.23, .23, .235), W if pass_ == 0 else W * .78, true); o.draw_circle(q[1], (W if pass_ == 0 else W * .78) / 2, Color(.47, .42, .33) if pass_ == 0 else Color(.23, .23, .235))
		else: o.draw_line(q[0], q[1], Color(1, .9, .65, .8) if E.cls == 0 else Color(.93, .92, .86, .5), w if E.cls == 0 else w * .6, true)
func cut_line(r: Rect2, a: Vector2, b: Vector2) -> PackedVector2Array: # the part of a line inside a rectangle
	var t0 := 0.0; var t1 := 1.0; var d := b - a; var e := r.end
	for i in 2:
		if absf(d[i]) < 1e-6:
			if a[i] < r.position[i] or a[i] > e[i]: return PackedVector2Array()
			continue
		var p := (r.position[i] - a[i]) / d[i]; var q := (e[i] - a[i]) / d[i]; t0 = maxf(t0, minf(p, q)); t1 = minf(t1, maxf(p, q))
	return PackedVector2Array([a + d * t0, a + d * t1]) if t0 < t1 else PackedVector2Array()
func _land(o: CanvasItem, r: Rect2, tex: Texture2D, cx: float, cz: float, k: float, corner: Vector2, full: float, c: Color) -> void: # the part of a picture of the whole map that lies in r
	var all := Rect2(r.position + r.size / 2 + (corner - Vector2(cx, cz)) * k, Vector2.ONE * full * k); var q := all.intersection(r); if q.has_area(): o.draw_texture_rect_region(tex, q, Rect2((q.position - all.position) / all.size * tex.get_size(), q.size / all.size * tex.get_size()), c)
func draw_map(o: CanvasItem, r: Rect2, cx: float, cz: float, sp: float, names: bool, sel := false) -> void: # centre and span in world metres
	var k := r.size.x / sp; o.draw_rect(r, Color(.06, .09, .11)); var sat: bool = sp < g.sat.FROM; if sat: o.draw_texture_rect(g.sat.ground(o, r.size, cx, cz, sp), Rect2(r.position, r.size.ceil()), false)
	else: _land(o, r, map_tex, cx, cz, k, Vector2(-Map.hx, -Map.hz), Map.full, Color.WHITE)
	var P := func(x: float, z: float) -> Vector2: return r.position + Vector2((x - cx) * k, (z - cz) * k) + r.size / 2
	if sp < 60000: draw_roads(o, r, cx, cz, sp)
	g.bri.draw_map(self, o, r, P, k, sp, names)
	if not g.demo: # fog of war, satellite pass, lost contacts
		_land(o, r, g.fog.tex, cx, cz, k, g.fog.corner, g.fog.n * g.fog.CELL, Color(1, 1, 1, .5))
		if g.recon[0].t > 0: _ring(o, r, P.call(g.recon[0].x, g.recon[0].z), g.recon[0].r * k, Color(.5, .9, 1, .9))
		for e in g.fog.contacts:
			if g.spotted[0].get(e, 0.0) >= g.match_t: continue
			var q: Array = g.fog.contacts[e]; var c: Vector2 = P.call(q[0], q[1]); if r.has_point(c): o.draw_arc(c, 3.6, 0, TAU, 10, Color(1, .5, .45, .85 * (1 - (g.match_t - q[2]) / g.fog.KEEP)), 1.4, true)
	if sat: for t in 2: for s in g.fort.places(t): for e in s.structs: # photographs of the buildings, at flags and bridges too; defences of the enemy only once somebody has seen them
		if e.alive and g.fog.known(e): var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.grow((1500.0 if g.foot.has(e.type) else 60.0) * k).has_point(q): g.sat.stamp(o, e, q, k, 22.0)
	for t in 2: for s in g.sites[t]:
		for e in s.structs:
			if not e.alive or e.aux or k >= .12: continue
			var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if not r.has_point(q): continue
			if g.foot.has(e.type): g.sat.sign_(o, e.type, q, g.TEAMCSS[t].darkened(.25))
			else: o.draw_rect(Rect2(q - Vector2(4, 4), Vector2(8, 8)), g.TEAMCSS[t]); o.draw_rect(Rect2(q - Vector2(4, 4), Vector2(8, 8)), Color.BLACK, false, 1)
		for e in s.structs: if e.alive and not e.aux: var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.has_point(q): if k >= .12 and names: tx(q + Vector2(0, -20), e.d.n, 12, g.TEAMCSS[t].lightened(.45), HORIZONTAL_ALIGNMENT_CENTER, 220, o)
		for e in s.structs: if e.alive and not e.aux: var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.has_point(q): if not g.rep.works(e, true): o.draw_line(q - Vector2(6, 6), q + Vector2(6, 6), Color(1, .8, .2), 2.5, true); o.draw_line(q + Vector2(-6, 6), q + Vector2(6, -6), Color(1, .8, .2), 2.5, true)
		var c: Vector2 = P.call(s.x, s.z); if names and r.grow(-10).has_point(c): tx(c + Vector2(9, 5), s.n, 13, g.TEAMCSS[t].lightened(.4), HORIZONTAL_ALIGNMENT_LEFT, -1, o)
	if sp < 60000 and not g.demo: for S in g.fort.places(0): for e in g.fort.built(S): var c: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.has_point(c): spot(o, c, 4.0, g.TEAMCSS[0].lightened(.3) if not e.out else Color(1, .8, .2), true); if k > .2: g.cnd.bars(o, c + Vector2(0, 8), 22, g.cnd.of(e))
	if sp < 60000 and not g.demo: for S in g.fort.places(0): for e in g.fort.built(S): var q: Dictionary = g.fort.aim(e); if not q.is_empty(): var L := cut_line(r, P.call(e.pos.x + Map.ox, e.pos.z + Map.oz), P.call(q.p.x + Map.ox, q.p.z + Map.oz)); if L.size() > 1: o.draw_line(L[0], L[1], Color(1, .35, .25, .85), 1.5, true)
	if not g.demo: for S in g.fort.places(1): for e in S.structs: if e.alive and e.aux and g.fog.known(e): _found(o, r, P.call(e.pos.x + Map.ox, e.pos.z + Map.oz), e, k, names)
	_temples(o, r, P, sp, names)
	for p in g.points:
		var c: Vector2 = P.call(p.x, p.z); if not r.has_point(c): continue
		if 42 * k > 12: o.draw_arc(c, 42 * k, 0, TAU, 48, g.TEAMCSS[p.owner] if p.owner >= 0 else Color(.85, .85, .85), 2.5, true)
		o.draw_circle(c, 8, Color.WHITE); o.draw_circle(c, 6, g.TEAMCSS[p.owner] if p.owner >= 0 else Color(.8, .8, .8)); if names: tx(c + Vector2(11, 5), p.n, 13, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, o)
	for e in g.live:
		if not e.unit or not e.alive or e.is_player or (e.team == 1 and g.spotted[0].get(e, 0.0) < g.match_t): continue
		var c: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if not r.has_point(c): continue
		var col: Color = g.TEAMCSS[e.team].lightened(.25)
		if sat and e.dom != "drone" and g.sat.stamp(o, e, c, k): square(o, c, maxf(8, e.r * k * 1.1), col, 1.5); continue
		spot(o, c, 1.6 if e.dom == "drone" else 3.6 if e.cls == "ship" else 3.0 if e.cls == "air" else 2.4, col)
	if g.hunt.on():
		for q in g.hunt.tracks: var c: Vector2 = P.call(q.x, q.z); _ring(o, r, c, maxf(9, q.r * k), g.hunt.ORANGE); if r.has_point(c): o.draw_circle(c, 2.5, g.hunt.ORANGE); if names: tx(c + Vector2(0, -maxf(9, q.r * k) - 5), "launch %s ago" % ("%d s" % (g.match_t - q.t0)), 12, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 160, o)
		for q in g.hunt.cities: var c: Vector2 = P.call(q.x, q.z); if r.grow(-8).has_point(c): o.draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 12)), Color(0, 0, 0, .7)); o.draw_rect(Rect2(c - Vector2(4, 4), Vector2(8, 8)), Color(.5, .83, .42) if q.hp > 50 else Color(.9, .76, .3) if q.hp > 0 else Color(.35, .33, .33)); if names: tx(c + Vector2(9, -5), q.n, 12, KH, HORIZONTAL_ALIGNMENT_LEFT, -1, o)
		for L in g.hunt.tels: if L.e.alive and g.spotted[0].get(L.e, 0.0) >= g.match_t: var c: Vector2 = P.call(L.e.pos.x + Map.ox, L.e.pos.z + Map.oz); if r.has_point(c): spot(o, c, 5.0, g.hunt.ORANGE)
	g.alm.draw_map(self, o, r, P, names); g.guide.draw_map(o, r, P); if not g.demo: g.lit.draw_map(o, r, P)
	if sel and not g.spawn_sel.is_empty(): o.draw_arc(P.call(g.spawn_sel.x, g.spawn_sel.z), 14, 0, TAU, 32, Color(1, .82, .3), 3, true)
	if sat and g.player and g.player.alive and k > .8: g.sat.stamp(o, g.player if g.player.in_v == null else g.player.in_v, P.call(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz), k)
	if g.player and g.player.alive: var c: Vector2 = P.call(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz); var f := Vector2(sin(g.cam_yaw), cos(g.cam_yaw)); var s := Vector2(-f.y, f.x); if r.grow(12).has_point(c): o.draw_colored_polygon(PackedVector2Array([c + f * 11, c - f * 7 + s * 7, c - f * 3, c - f * 7 - s * 7]), Color.WHITE)
	if intel.e != null and intel.seen(intel.e): var c: Vector2 = P.call(intel.e.pos.x + Map.ox, intel.e.pos.z + Map.oz); if r.has_point(c): intel.mark(o, c, 9)
	o.draw_rect(r, Color(1, 1, 1, .25), false, 1)
func _temples(o: CanvasItem, r: Rect2, P: Callable, sp: float, names: bool) -> void: # a golden dot with a small tower: places to visit, nobody owns them
	var L: Array = []; var F: Array = g.points.map(func(p): return P.call(p.x, p.z)); var T: Array = []; for A in Map.meta.TEMPLES:
		var q: Vector2 = g.world.temple.spot(A); var c: Vector2 = P.call(q.x, q.y); if not r.has_point(c): continue
		if F.any(func(p): return p.distance_to(c) < 14): c += Vector2(0, 15) # not under a flag
		if L.any(func(p): return p.distance_to(c) < 13): continue # neighbours: one mark until the map is closer
		L.append(c); o.draw_circle(c, 7.5, Color(.13, .09, .02, .9)); o.draw_circle(c, 6.3, GOLDEN)
		o.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(1.8, -1.6), c + Vector2(2.6, 1.4), c + Vector2(4, 1.4), c + Vector2(4, 3.4), c + Vector2(-4, 3.4), c + Vector2(-4, 1.4), c + Vector2(-2.6, 1.4), c + Vector2(-1.8, -1.6)]), Color(.2, .12, .02))
		if names and sp < 250000 and not T.any(func(p): return absf(p.y - c.y) < 14 and absf(p.x - c.x) < 125): T.append(c); tx(c + Vector2(0, 21), A.n, 12, GOLDEN, HORIZONTAL_ALIGNMENT_CENTER, 220, o)
const GOLDEN := Color(1, .78, .28)
func _found(o: CanvasItem, r: Rect2, c: Vector2, e: Ent, k: float, names: bool) -> void: # a defence of the enemy that one of ours has seen: it stays on every map
	if not r.has_point(c): return
	spot(o, c, 4.0 if k > .004 else 2.8, g.TEAMCSS[1].lightened(.3) if not e.out else Color(1, .8, .2), true)
	if names and k > .05: tx(c + Vector2(0, -10), e.d.n, 11, g.TEAMCSS[1].lightened(.45), HORIZONTAL_ALIGNMENT_CENTER, 200, o)
func spot(o: CanvasItem, c: Vector2, s: float, col: Color, hollow := false) -> void: # the mark of a unit on a map: always a square, blue ours, red theirs; hollow: a defence. Triangles are missiles (alarm.gd)
	o.draw_rect(Rect2(c - Vector2(s, s) - Vector2.ONE, Vector2(s, s) * 2 + Vector2(2, 2)), Color.BLACK); o.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2), col)
	if hollow: o.draw_rect(Rect2(c - Vector2(s, s) * .45, Vector2(s, s) * .9), Color(.05, .06, .05))
func _ring(o: CanvasItem, r: Rect2, c: Vector2, rad: float, col: Color) -> void: # a circle that stays inside the map
	var a := c + Vector2(rad, 0)
	for i in range(1, 49):
		var b := c + Vector2.from_angle(i * TAU / 48) * rad
		if r.has_point(a) and r.has_point(b): o.draw_line(a, b, col, 1.8, true)
		a = b
var labels := []     # places of the names written by marks(), so that they never cover each other
var _wide := {}
func half(e: Ent) -> float: # half the side of the square around a unit, in pixels
	return clampf(e.r * .8 * size.y * .5 / tan(deg_to_rad(g.cam.fov / 2)) / maxf(1, e.center().distance_to(g.cam.position)), 8, 120)
func square(o: CanvasItem, c: Vector2, s: float, col: Color, w := 2.0) -> void: # four corners with open sides
	var k := maxf(s * .56, 4)
	for q in [[Color(0, 0, 0, .45 * col.a), w + 2], [col, w]]: for v in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var p: Vector2 = c + v * s; o.draw_polyline(PackedVector2Array([p - Vector2(v.x * k, 0), p, p - Vector2(0, v.y * k)]), q[0], q[1])
func marks(o: CanvasItem, L: Array, from: Vector3, at: Vector2, picked := [], bare := []) -> void: # a square around every unit with its name and how far it is from a place; the one nearest to at and the picked ones get their name first
	var A := []; labels = []
	for e in L:
		var c := proj(e.center()); if c == Vector2.INF: continue
		var s := half(e); var sel: bool = picked.has(e); var col: Color = g.TEAMCSS[e.team].lightened(.15); square(o, c, s, Color(col, .95), 3.0 if sel else 2.0)
		if bare.has(e) or (e.extra and g.hunt.on() and g.hunt.tels.any(func(l): return l.e == e)): continue
		var m := c.distance_to(at); A.append([-1e6 if m < maxf(s, 30) else (0.0 if sel else 1e6) + e.pos.distance_to(from), e, c, s, col])
	A.sort_custom(func(a, b): return a[0] < b[0])
	for q in A:
		if labels.size() >= 60: break
		var n: String = q[1].d.n; if not _wide.has(n): _wide[n] = font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var c: Vector2 = q[2]; var s: float = q[3]; var up := 14.0 if picked.has(q[1]) else 5.0; var w: float = maxf(_wide[n], 46) + 8
		var a := Rect2(c.x - w / 2, c.y - s - up - 13, w, 16); var b := Rect2(c.x - 27, c.y + s + 2, 54, 16)
		if labels.any(func(r): return r.intersects(a) or r.intersects(b)): continue
		labels.append(a); labels.append(b); tx(Vector2(c.x, c.y - s - up), n, 14, q[4].lightened(.35), HORIZONTAL_ALIGNMENT_CENTER, 300, o); tx(Vector2(c.x, c.y + s + 15), km(q[1].pos.distance_to(from)), 13, q[4].lightened(.35), HORIZONTAL_ALIGNMENT_CENTER, 100, o)
func defences(o: CanvasItem, from: Vector3, far := 1500.0) -> void: # names of your own defences nearby, and what each one is shooting at, in the 3D view
	for S in g.fort.places(0):
		for e in g.fort.built(S):
			var d: float = e.pos.distance_to(from); if d > far * 4: continue
			var q: Dictionary = g.fort.aim(e); if q.is_empty() and d > far: continue
			var c := proj(e.center() + Vector3(0, e.r * .6 + 3, 0)); if c == Vector2.INF: continue
			var cd: Dictionary = g.cnd.of(e); var n: String = e.d.n + (" · " + cd.s if cd.out else " · loading %d s" % ceili(cd.load) if cd.load > 0 else ""); g.cnd.bars(o, c + Vector2(0, 5), 44, cd)
			tx(c, n if q.is_empty() else "%s ▸ %s, %s" % [n, q.n, km(q.d)], 13, Color(.75, .87, 1, .8) if q.is_empty() else Color(1, .62, .52), HORIZONTAL_ALIGNMENT_CENTER, 420, o)
			var b := proj(q.p) if not q.is_empty() else Vector2.INF; if b != Vector2.INF: o.draw_line(c + Vector2(0, 14), b, Color(1, .35, .25, .5), 1.5, true); o.draw_arc(b, 9, 0, TAU, 20, Color(1, .35, .25, .8), 1.5, true)
func draw_leads(o: CanvasItem) -> void: # launch areas, launchers in sight and cities, in the 3D view
	if not g.hunt.on(): return
	for q in g.hunt.tracks:
		var w: Vector3 = Map.local(q.x, q.z); w.y = Map.ghw(w) + 30; var c := proj(w)
		if c != Vector2.INF: tx(c, "SEARCH AREA  %s" % km(w.distance_to(g.cam.position)), 15, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 300, o)
	for L in g.hunt.tels:
		if not L.e.alive or g.spotted[0].get(L.e, 0.0) < g.match_t: continue
		var c := proj(L.e.center()); var s := half(L.e) + 5; var from: Vector3 = g.player.pos if g.state == "play" and g.player != null else g.cam.position
		if c != Vector2.INF: square(o, c, s, g.hunt.ORANGE, 3.0); tx(c - Vector2(0, s + 6), "LAUNCHER  %s" % km(L.e.pos.distance_to(from)), 15, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 300, o)
func _top() -> float: return 120.0 if g.hunt.on() else 96.0 if g.tech.on() else 76.0 # below the score
func _hunt_bar(mid: Vector2) -> void:
	draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); tx(Vector2(mid.x - 170, 40), str(g.hunt.left()), 26, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x - 170, 59), "launchers left", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	tx(Vector2(mid.x + 170, 40), "%d/%d" % [g.hunt.standing(), g.hunt.cities.size()], 26, BLUE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 59), "cities standing", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120); var n: int = g.hunt.cities.size()
	if g.state == "spawn": return # the deployment map shows them
	for i in n:
		var c: Dictionary = g.hunt.cities[i]; var x := mid.x + (i - n / 2.0) * 126; var s: int = g.hunt.inbound(c); draw_style_box(_sb(Color(.35, .08, .04, .85) if s >= 0 else PANEL, 6), Rect2(x + 2, 74, 122, 38))
		tx(Vector2(x + 10, 91), c.n.left(16), 13, INK if c.hp > 0 else DIM); draw_rect(Rect2(x + 10, 98, 72, 6), Color(1, 1, 1, .15)); draw_rect(Rect2(x + 10, 98, 72 * c.hp / 100, 6), Color(.5, .83, .42) if c.hp > 50 else RED)
		tx(Vector2(x + 117, 105), "%d s" % s if s >= 0 else "%d%%" % c.hp if c.hp > 0 else "lost", 13, Color(1, .6, .5) if s >= 0 or c.hp <= 0 else DIM, HORIZONTAL_ALIGNMENT_RIGHT, 40)
func _city_bar(mid: Vector2) -> void:
	draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); var T: Array = g.city.towns(); var no_end: bool = g.city.endless(); var s: int = int(g.match_t) if no_end else ceili(g.city.left()); var n := T.size()
	tx(Vector2(mid.x - 170, 40), "%d/%d" % [g.city.held(), n], 26, BLUE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x - 170, 59), "cities held", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	tx(Vector2(mid.x + 170, 40), "%d:%02d" % [s / 60, s % 60], 26, INK, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 59), "played, endless" if no_end else "left to hold", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	for i in n: draw_circle(Vector2(mid.x - (ceili(n / 2.0) - 1) * 7.5 + (i / 2) * 15, 32 + (i % 2) * 17), 5.5, g.TEAMCSS[T[i].owner] if T[i].owner >= 0 else Color(.6, .6, .6))
func _draw() -> void:
	if mm != null: mm.hide()
	if g == null or g.state == "menu": return
	var S := size; var mid := S / 2; var u: Ent = g.player; var nb: int = g.points.filter(func(p): return p.owner == 0).size(); var nr: int = g.points.filter(func(p): return p.owner == 1).size()
	if g.hunt.on(): _hunt_bar(mid)
	elif g.city.on(): _city_bar(mid)
	elif g.endless():
		draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); for t in 2: var x: float = mid.x + [-170, 170][t]; tx(Vector2(x, 40), str([nb, nr][t]), 26, [BLUE, RED][t], HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(x, 59), ["Blue flags", "Red flags"][t], 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	elif not g.sand.on(): draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); tx(Vector2(mid.x - 170, 40), str(maxi(0, g.tickets[0])), 26, BLUE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 40), str(maxi(0, g.tickets[1])), 26, RED, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x - 170, 59), "Blue · %d flags" % nb, 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 59), "Red · %d flags" % nr, 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	if not g.city.on() and not g.sand.on(): for i in g.points.size(): var p: Dictionary = g.points[i]; draw_circle(Vector2(mid.x - 105 + (i / 2) * 15, 32 + (i % 2) * 17), 5.5, g.TEAMCSS[p.owner] if p.owner >= 0 else Color(.6, .6, .6))
	if g.tech.on() and g.shot == null: tx(Vector2(mid.x, 88), g.tech.status(), 15, KH, HORIZONTAL_ALIGNMENT_CENTER, 900)
	if msg_t > 0: tx(Vector2(mid.x, maxf(S.y * .24, 200)), msg_s, clampi(int(32 * 960 / maxf(960, font.get_string_size(msg_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x)), 18, 32), Color(msg_c, minf(1, msg_t)), HORIZONTAL_ALIGNMENT_CENTER, 1000)
	if g.state == "dead": tx(Vector2(mid.x, mid.y - 20), "Destroyed", 44, RED, HORIZONTAL_ALIGNMENT_CENTER, 600); tx(Vector2(mid.x, mid.y + 14), "by " + killer, 20, INK, HORIZONTAL_ALIGNMENT_CENTER, 600)
	if not (g.state == "cmd" and g.cmd.big): for i in feeds.size(): var f: Array = feeds[i]; tx(Vector2(S.x - (444 if g.sand.box != null and g.sand.wide() and g.state == "cmd" else 14), 300 + i * 22), "%s %s %s" % [f[0], f[4], f[2]] if f[1] >= 0 else f[2] + " lost", 15, g.TEAMCSS[f[1]].lightened(.3) if f[1] >= 0 else g.TEAMCSS[f[3]].lightened(.3), HORIZONTAL_ALIGNMENT_RIGHT, 500)
	if g.state == "cmd":
		if g.shot != null: _shot_panel(mid)
		elif not g.cmd.big: tk(Vector2(mid.x, 130 if g.hunt.on() else 108 if g.tech.on() else 88), "{W} {A} {S} {D} move · {Q} {E} turn · <wheel> zoom · {T} follow a shot · {C} follow a unit · {M} map · {O} units · {I} deploy · {Space} stop the battle · {F1} all keys", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if g.state != "play" or u == null or not u.alive: return
	# markers
	var near := []
	near = g.pil.link(self, self, u.pos, mid, u)
	marks(self, near.filter(func(e): return e != g.pil.pin), u.pos, mid, [], g.art.marks())
	defences(self, u.pos); g.alm.draw(self, self); draw_leads(self); g.art.draw(self); g.pil.draw(self); g.rks.draw(self); g.aam.draw(self)
	if g.scp.on: g.scp.draw(self)
	var to: Array = g.guide.targets(); if g.opt.v.signs and g.shot == null and g.drn.fly == null: g.guide.signs(self, to)
	if g.opt.v.compass and g.shot == null and g.drn.fly == null: g.guide.compass(self, mid.x, _top(), to)
	if g.shot == null and g.drn.fly == null: var gl: String = g.guide.line(); if gl != "": tx(Vector2(mid.x, _top() + (62 if g.opt.v.compass else 16)), gl, 15, g.guide.YEL, HORIZONTAL_ALIGNMENT_CENTER, 900)
	if g.shot == null:
		var x0 := Color(1, 1, 1, 0.0 if g.scp.on or g.rks.active() else .9); draw_circle(mid, 1.6, x0); for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: draw_line(mid + v * 7, mid + v * 15, x0, 1.8, true)
		if g.hit_t > 0: for a in 4: var v := Vector2.from_angle(PI / 4 + a * PI / 2); draw_line(mid + v * 9, mid + v * 19, Color.WHITE, 2.5, true)
		if g.lock_c and g.lock_c != g.pil.pin: var c := proj(g.lock_c.center()); if c != Vector2.INF: var s := maxf(24, half(g.lock_c) + 5); draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2), RED if g.lock_ok else Color(1, .82, .3), false, 2.5)
		if u.dom == "jet" and g.drn.fly == null: var c := proj(u.pos + u.fwd * 600); if c != Vector2.INF: draw_arc(c, 8, 0, TAU, 20, Color(.6, .95, .6), 2, true)
	else:
		_shot_panel(mid)
	# a slim triangle on every missile that is tracking the player
	var inc: bool = false
	for p in g.projs:
		if p.tgt != u: continue
		inc = true; var c = g.cam.unproject_position(p.pos) if not g.cam.is_position_behind(p.pos) else mid - (g.cam.unproject_position(p.pos) - mid).normalized() * 5000; var ang := 0.0; var q: Vector2 = c - mid; var l := maxf(absf(q.x) / (mid.x * .92), absf(q.y) / (mid.y * .86)); if l > 1: c = mid + q / l; ang = q.angle() + PI / 2
		var tri := PackedVector2Array([Vector2(0, -19), Vector2(10, 12), Vector2(-10, 12), Vector2(0, -19)]); for i in 4: tri[i] = tri[i].rotated(ang) + c
		draw_polyline(tri, Color(0, 0, 0, .55), 3.6, true); draw_polyline(tri, Color(1, .23, .19), 1.8, true); tx(c + Vector2(0, 32), km(p.pos.distance_to(u.pos)), 14, Color(1, .45, .4), HORIZONTAL_ALIGNMENT_CENTER, 100)
	var fpv_in := false
	for e in g.drn.list: # attack drones coming for the player, once somebody has seen them
		if e.team == 0 or not e.alive or e.tgt != u or e.wp.dmg <= 0 or not g.drn.known(e, 0): continue
		fpv_in = true; var c := proj(e.pos); if c != Vector2.INF: square(self, c, 11, Color(1, .62, .2), 2.4); tx(c + Vector2(0, 30), km(e.pos.distance_to(u.pos)), 14, Color(1, .7, .4), HORIZONTAL_ALIGNMENT_CENTER, 100)
	var wn := ""
	if g.out_t > 0: wn = "%s · turn back %d" % ["ENEMY COUNTRY" if Map.in_bounds(u.pos) else "OUT OF BOUNDS", ceili(10 - g.out_t)]
	elif inc: wn = g.opt.t("MISSILE INBOUND · press {F} for flares" + (" · Ctrl locks it" if g.aam.helps(u) else "")) if u.d.get("flares", 0) > 0 else "MISSILE INBOUND"
	elif fpv_in: wn = "DRONE INBOUND"
	elif g.lock_w > 0: wn = "LOCK WARNING"
	elif g.pil.stall and u.dom == "jet" and u.op.is_empty(): wn = "STALL · nose down, more throttle"
	elif u.dom == "jet" and u.op.is_empty() and u.pos.y - Map.ghw(u.pos) < 90 and u.fwd.y < 0 and not g.ops.wheels(u) and g.pil.hold.is_empty(): wn = "PULL UP"
	if wn != "": tx(Vector2(mid.x, S.y * .33), wn, 24, RED, HORIZONTAL_ALIGNMENT_CENTER, 800)
	var ho: Array = g.ops.hint(u) if g.shot == null else []
	if not ho.is_empty(): tx(Vector2(mid.x, S.y - 118), ho[0], 21, Color(1, .85, .35), HORIZONTAL_ALIGNMENT_CENTER, 900); tx(Vector2(mid.x, S.y - 94), ho[1], 15, INK, HORIZONTAL_ALIGNMENT_CENTER, 1000)
	if g.dmg_t > 0: draw_rect(Rect2(Vector2.ZERO, S), Color(1, .1, .05, g.dmg_t * .6), false, 40)
	# unit, weapons, abilities
	draw_style_box(_sb(PANEL), Rect2(14, S.y - 100, 380, 86)); tx(Vector2(28, S.y - 72), u.d.n, 21); var hp: float = u.hp / u.d.hp; draw_rect(Rect2(28, S.y - 62, 352, 8), Color(1, 1, 1, .15)); draw_rect(Rect2(28, S.y - 62, 352 * hp, 8), Color(.5, .83, .42) if hp > .5 else Color(.9, .76, .3) if hp > .25 else RED)
	var st := "Speed %d km/h" % kmh(u); if u.dom == "jet" and g.mach(u) > .95: st += "  Mach %.2f" % g.mach(u)
	if u.cls == "air": st += "    Alt %d m    Flares %d" % [u.pos.y - Map.ghw(u.pos), u.flares]
	if u.cls == "air" and not u.gnd: st += "    Seen by the enemy" if g.spotted[1].get(u, 0.0) >= g.match_t else "    Not seen"
	if u.dom == "jet": st += "    Thr %d%%    %.1f G" % [u.throttle * 100, u.gs]
	if u.dom == "jet" and u.d.has("fly") and u.op.is_empty(): st += ("    AFTERBURNER" if u.burn else "    AIR BRAKE" if u.brk > .3 else "") + ("    GEAR" if g.ops.wheels(u) else "") + ("    FLAPS" if g.flaps(u) > .3 else "")
	if u.type in ["cargo", "lcu"]: st += "    Load %d/%d, %s" % [g.haul.used(u), g.haul.hold(u), g.haul.space(u)]
	if g.tr.seats(u) > 0: st += "    On board %d/%d" % [u.cargo.size(), g.tr.seats(u)]
	if u.in_v != null: st = "Riding in %s    %d km/h" % [u.in_v.d.n, kmh(u.in_v)]
	tx(Vector2(28, S.y - 28), st, 15, DIM); var n := u.w.size(); if n > 0: draw_style_box(_sb(PANEL), Rect2(S.x - 404, S.y - 26 - n * 26, 390, n * 26 + 12))
	if u.d.has("orbit"): tx(Vector2(S.x - 26, S.y - 28), "JAMMED, sees nothing" if u.jam > 0 else "shows enemies within " + km(u.d.sight) if not u.d.has("radar") else "shows aircraft within %s, ships within %s" % [km(u.d.radar[0]), km(u.d.radar[1])], 16, RED if u.jam > 0 else INK, HORIZONTAL_ALIGNMENT_RIGHT, 380)
	if u.dom == "sea": var dl: String = g.shd.line(u); if dl != "": tx(Vector2(S.x - 392, S.y - 4 - (n + 1) * 26), dl, 13, DIM)
	for i in n: var w: Dictionary = u.w[i]; var y := S.y - 4 - (n - i) * 26; tx(Vector2(S.x - 392, y), g.scp.names(u)[i], 13, KH); tx(Vector2(S.x - 350, y), g.art.gun(u, i).n if g.art.ready(i) else w.n, 16); tx(Vector2(S.x - 26, y), w_state(u, i), 15, DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	if g.cmd.speed > 1: tx(Vector2(mid.x, S.y - 70), "Fast forward %d× · 1 normal speed" % g.cmd.speed, 15, Color(1, .85, .35), HORIZONTAL_ALIGNMENT_CENTER, 500)
	var ab := [["X", "Satellite recon", "x"], ["V", "Cruise salvo", "v"], ["P", "Air support", "p"]]
	for i in 3: var r := Rect2(mid.x - 228 + i * 154, S.y - 62, 148, 48); draw_style_box(_sb(PANEL), r); var cd: float = g.abil[ab[i][2]] if i < 2 else g.sup_.cd; var lk: bool = i < 2 and not g.tech.strike_ok(0, ab[i][2]); tx(r.position + Vector2(74, 21), g.opt.t("{%s}  %s" % [ab[i][0], ab[i][1]]), 14, DIM if cd > 0 or lk else INK, HORIZONTAL_ALIGNMENT_CENTER, 146); tx(r.position + Vector2(74, 39), "not researched" if lk else "%ds" % ceili(cd) if cd > 0 else "ready", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 146)
	var wp := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); if g.drn.fly != null: _drone_panel(mid); wp = Vector2(g.drn.fly.pos.x + Map.ox, g.drn.fly.pos.z + Map.oz)
	if u.kin == "kam": tx(Vector2(S.x - 26, S.y - 36 - n * 26), g.opt.t("Range %s · LMB: drone to %s · RMB: nearest enemy base · {M} and click: pick a building" % [km(u.w[0].rng), g.pil.drone_aim(u, Vector3.ZERO)[2]]), 14, KH, HORIZONTAL_ALIGNMENT_RIGHT, 760)
	if u.dom == "heli" and n > 3: tx(Vector2(S.x - 26, S.y - 36 - n * 26), "RMB fires the %s while an aircraft is locked" % u.w[3].n, 14, KH, HORIZONTAL_ALIGNMENT_RIGHT, 390)
	if u.type == "jam": tx(Vector2(S.x - 26, S.y - 36 - n * 26), g.drn.jam_line(u), 14, KH, HORIZONTAL_ALIGNMENT_RIGHT, 620)
	if u.type == "fpv": tx(Vector2(S.x - 26, S.y - 36 - n * 26), g.lit.line(u), 14, KH, HORIZONTAL_ALIGNMENT_RIGHT, 620)
	if u.d.has("scope") and u.in_v == null: tx(Vector2(S.x - 26, S.y - 36 - n * 26), "Hold RMB: %s, wheel changes the magnification" % ("binoculars" if u.d.has("eyes") else "scope"), 14, KH, HORIZONTAL_ALIGNMENT_RIGHT, 390)
	if big:
		var r: Rect2 = g.guide.frame(); _show_map(r, Vector2(g.guide.view.x, g.guide.view.y), g.guide.view.z); var foot := 9.0; draw_style_box(_sb(PANEL, 6), Rect2(mid.x - 420, r.end.y + foot - 7, 840, 28)); tk(Vector2(mid.x, r.end.y + foot + 13), g.guide.foot(), 14, INK, HORIZONTAL_ALIGNMENT_CENTER)
	elif g.shot == null: _show_map(Rect2(S.x - 254, 14, 240, 240), wp, span); tx(Vector2(S.x - 248, 248), km(span) + " wide", 13)
	if g.shot != null and not help: pass # the list of missiles is there
	elif not help:
		tk(Vector2(16, 30), "{H} all keys · {T} missile camera · {M} map, marker · {K} autopilot · {O} units · {J} change unit · {F1} how to play · {Esc} pause", 13)
		if g.tech.on() or g.fort.on(): tk(Vector2(16, 48), " · ".join((["{U} research"] if g.tech.on() else []) + (["{L} base defences"] if g.fort.on() else [])), 13)
	else: Keys.draw(self, Keys.flying(g.drn.fly) if g.drn.fly != null else Keys.rows(g, u))
var mm: Control; var mm_c := Vector2.ZERO; var mm_s := 0.0
func _show_map(r: Rect2, c: Vector2, sp: float) -> void: mm.position = r.position; mm.size = r.size; mm_c = c; mm_s = sp; mm.show(); mm.queue_redraw()
func w_state(u: Ent, i: int) -> String: # ammunition and loading of one weapon
	var w: Dictionary = u.w[i]
	if w.k == "drone" and not g.drn.can_use(u.team, w, u.fac): return "research it first"
	if w.base and u.ammo[i] <= 0: return "loading %ds" % ceili(g.drn.RELOAD - u.wt) if u.wt > 0 else "empty, go to a base or depot"
	if w.k == "drone" and g.drn.busy(u, w) != null: return "in the air"
	if g.ops.empty(u, i): return "empty, land to rearm"
	if u.rel[i] > 0 and u.rel[i] < INF: return "reloading %.1fs" % u.rel[i] if u.rel[i] < 60 else "reloading %d:%02d" % [int(u.rel[i]) / 60, int(u.rel[i]) % 60]
	if w.k == "drone" and u.cool[i] > 0: return "next in %ds" % ceili(u.cool[i])
	if g.ops.stocked(u, i) and u.res.size() > i and u.res[i] > 0: return "%d + %d" % [u.ammo[i], u.res[i] * int(w.mag)]
	if w.rel > 0 or w.smart: return "%d/%d" % [u.ammo[i], w.mag]
	return "%.1fs" % u.cool[i] if u.cool[i] > 0 else "ready"
func arms(o: CanvasItem, u: Ent, x: float, low: float) -> float: # the weapons of a unit the camera follows: middle, lower edge. Returns the upper edge
	var n := u.w.size(); var ex := []; if u.d.get("flares", 0) > 0: ex.append("Flares %d" % u.flares)
	if g.tr.seats(u) > 0: ex.append("On board %d/%d" % [u.cargo.size(), g.tr.seats(u)])
	if u.dom == "sea": var dl: String = g.shd.line(u); if dl != "": ex.append(dl)
	if n == 0 and ex.is_empty(): return low
	var high := n * 24 + (22 if not ex.is_empty() else 0) + 12; var y := low - high; o.draw_style_box(_sb(PANEL), Rect2(x - 200, y, 400, high)); y += 4
	for i in n:
		var w: Dictionary = u.w[i]; y += 24; var part := 1.0 # what is left in the magazine, or how far it has loaded
		if u.rel[i] > 0: part = clampf(1 - u.rel[i] / maxf(.1, w.rel), 0, 1) if u.rel[i] < INF else 0.0
		elif w.mag > 0 and (w.rel > 0 or w.base): part = clampf(float(u.ammo[i]) / w.mag, 0, 1)
		tx(Vector2(x - 188, y - 7), w.n, 15, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, o); tx(Vector2(x + 188, y - 7), w_state(u, i), 14, DIM if u.rel[i] <= 0 else Color(1, .8, .4), HORIZONTAL_ALIGNMENT_RIGHT, 200, o)
		o.draw_rect(Rect2(x - 188, y - 3, 376, 3), Color(1, 1, 1, .12)); o.draw_rect(Rect2(x - 188, y - 3, 376 * part, 3), Color(1, .75, .3) if u.rel[i] > 0 else Color(.5, .83, .42))
	if not ex.is_empty(): tx(Vector2(x, y + 16), " · ".join(ex), 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 390, o)
	return low - high
func _shot_panel(mid: Vector2) -> void:
	if not big: var r: Rect2 = g.sht.frame(size); var sp: float = g.sht.span(); _show_map(r, g.sht.middle(), sp); tk(Vector2(r.position.x + 6, r.end.y + 16), "%s wide · {[} {]} zoom" % km(sp), 13)
	g.sht.draw(self, Vector2(14 if g.state == "cmd" or not help else 520, 14))
	if g.hunt.on(): draw_set_transform(Vector2(0, 40))
	var sh: Dictionary = g.shot; draw_style_box(_sb(PANEL), Rect2(mid.x - 260, 84, 520, 72))
	if sh.at != Vector3.INF: tx(Vector2(mid.x, 128), sh.txt, 22, Color(.62, .96, .62) if sh.good else Color(1, .7, .66), HORIZONTAL_ALIGNMENT_CENTER, 510)
	else: var p: Dictionary = sh.p; var t: Vector3 = p.tgt.pos if p.tgt else p.tpt; tx(Vector2(mid.x, 110), p.w.n, 21, INK, HORIZONTAL_ALIGNMENT_CENTER, 510); tx(Vector2(mid.x, 130), "%d km/h · alt %d m%s" % [p.vel.length() * 3.6, p.pos.y - Map.ghw(p.pos), (" · %s to target" % km(p.pos.distance_to(t)) if t != Vector3.INF else "") + (" · DODGING" if p.get("jk", -1.0) > g.match_t else "")], 15, INK, HORIZONTAL_ALIGNMENT_CENTER, 510); tk(Vector2(mid.x, 149), "{T} return · {Tab} next · {1} to {9} from the list" + ("" if g.net.guest else " · <hold left click> to steer guided weapons"), 13, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	draw_set_transform(Vector2.ZERO)

func _drone_panel(mid: Vector2) -> void: # picture and instruments of the drone the player flies
	var e: Ent = g.drn.fly; var far: float = e.pos.distance_to(g.player.pos) / (e.wp.rng * 1.15); var bad := clampf(maxf(e.jam * 1.6, (far - .8) * 4 if e.d.has("radio") else 0.0), 0, 1)
	for i in int(bad * 90): var y := randf() * size.y; var x := randf() * size.x; draw_rect(Rect2(x, y, randf_range(40, 500), randf_range(1, 5)), Color(1, 1, 1, randf_range(.08, .5) * bad))
	draw_rect(Rect2(mid - Vector2(size.x * .36, size.y * .32), Vector2(size.x * .72, size.y * .64)), Color(1, 1, 1, .16), false, 1.5)
	draw_style_box(_sb(PANEL), Rect2(mid.x - 260, size.y - 150, 520, 74)); tx(Vector2(mid.x, size.y - 124), e.d.n, 20, INK, HORIZONTAL_ALIGNMENT_CENTER, 510)
	var link: String = "cable %s of %s" % [km(e.pos.distance_to(g.player.pos)), km(e.wp.rng * 1.15)] if e.type == "d_fiber" else "signal %d%%" % (100 * (1 - maxf(bad, far * .5)))
	tx(Vector2(mid.x, size.y - 104), "%d km/h · alt %d m · battery %d%% · %s" % [e.vel.length() * 3.6, e.pos.y - Map.ghw(e.pos), 100 * e.bat / e.d.bat, link], 15, INK, HORIZONTAL_ALIGNMENT_CENTER, 510)
	tk(Vector2(mid.x, size.y - 85), "{W} {A} {S} {D} move · {Space} up · {C} down · {T} back to your unit" if e.type == "d_quad" else "Fly into the target · {W} {S} speed · {T} back to your unit", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if e.jam > 0: tx(Vector2(mid.x, mid.y - 120), "JAMMED · turn away", 26, RED, HORIZONTAL_ALIGNMENT_CENTER, 600)

# ---------------- research and saved games ----------------
func _tech() -> void:
	tech_box = _box("Research"); var v: VBoxContainer = tech_box.get_child(0); v.custom_minimum_size.x = 960; v.add_theme_constant_override("separation", 5); v.get_child(0).add_theme_font_size_override("font_size", 30)
	var h := HBoxContainer.new(); v.add_child(h); tech_l = _lab("", 16, INK); tech_l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(tech_l); tech_a = _btn("Choose for me", func(): g.tech.auto[0] = not g.tech.auto[0]; g.hq.ask("tech_auto", [g.tech.auto[0]]); tech_t = 0); tech_a.toggle_mode = true; h.add_child(tech_a); tech_c = _btn(g.opt.t("Close  {U}"), toggle_tech, true); h.add_child(tech_c); country(v, func(): tech_t = 0)
	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 18); v.add_child(cols); var gr := GridContainer.new(); gr.columns = 3; gr.add_theme_constant_override("v_separation", 2); cols.add_child(gr); var dc := VBoxContainer.new(); cols.add_child(dc); dc.add_child(_lab("Drones", 14)); var fc := VBoxContainer.new(); cols.add_child(fc); fc.add_child(_lab("Base defences", 14))
	for id in g.tech.WORKS: if not id in ["rds2", "sil1"]: _tech_btn(fc, id, 316)
	for id in ["quad", "lite", "fpv2", "fiber", "hunter", "jam2", "dradar2", "kam2", "kamj2", "uav2", "uavl2", "usv2", "rds2"]: _tech_btn(dc, id, 316)
	fc.add_child(_lab("More aircraft and carriers", 14)); for id in ["lfgt2", "hfgt2", "sbomb2", "awacs2", "aew2", "cv2"]: _tech_btn(fc, id, 316)
	for t in ["", "Cold War", "Modern"]: gr.add_child(_lab(t, 14))
	for ty in Map.meta.ORDER.slice(0, 11) + ["cas", "apc", "cargo", "snip", "scout", "lcu", "rboat"]:
		var l := _lab(g.cmd.SHORT[ty], 15); l.custom_minimum_size.x = 84; gr.add_child(l)
		for e in ["1", "2"]:
			if g.tech.TREE.has(ty + e): _tech_btn(gr, ty + e, 316)
			else: gr.add_child(_lab("", 14))
	dc.add_child(_lab("Strikes, cruise missiles, guided shells", 14))
	for id in ["rkt", "sat", "x", "v"]: _tech_btn(dc, id, 316)
	for id in ["crz2", "sil1", "gsh2", "land2"]: _tech_btn(dc, id, 316)
	tech_n = _lab("", 14); v.add_child(tech_n)
func _tech_btn(par: Control, id: String, w: float) -> void:
	var b := _btn("", func(): g.tech.toggle(id); tech_t = 0); par.add_theme_constant_override("v_separation" if par is GridContainer else "separation", 2); b.custom_minimum_size = Vector2(w, 33); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; b.add_theme_font_size_override("font_size", 13); par.add_child(b); tb[id] = b
	for s in ["normal", "hover", "pressed", "disabled"]: var q := _sb(Color(1, 1, 1, .2 if s == "hover" else .08), 6, 7); q.content_margin_top = 0; q.content_margin_bottom = 0; b.add_theme_stylebox_override(s, q)
	b.add_theme_constant_override("line_spacing", -6)
func _tech_refresh() -> void:
	var T = g.tech; tech_l.text = "Supply %d of %d, +%.1f per second   ·   unit limit %d of %d%s" % [g.sup[0], T.storage(), T.income(0), T.limit(0), g.S.size, "" if T.air_max(0) > 999 else "   ·   combat aircraft: %d, more with modern ones" % T.air_max(0)]; tech_a.set_pressed_no_signal(T.auto[0])
	var A: Array = T.active(0); var first: String = T.next(0); var most: int = 1 + g.fort.items().lab.most; var free: int = T.slots(0) - T.run[0].size(); var all: int = g.fort.labs(0, true); var W: Array = T.queue[0].filter(func(p): return T.run[0].has(p) and not A.has(p))
	var cnt := func(L: Array, f: String) -> int: return L.filter(func(p): return T.land(p) == f).size()
	for r in pickers: for b in r.get_children(): if tech_box.is_ancestor_of(b): var f: String = b.get_meta("f"); b.text = "%s · %d of %d done%s" % [g.FAC[f].n, cnt.call(T.done[0].keys(), f), cnt.call(T.all(0), f), " · %d running" % cnt.call(A, f) if cnt.call(A, f) > 0 else ""]
	tech_n.text = "Running: %s\nProjects at once: %d of %d. %s   Click a project to queue it, with everything it needs. Click again to take it out." % ["   ·   ".join(A.map(func(p): return "%s %d%%" % [T.title(0, p), T.progress(0, p) * 100]) + W.map(func(p): return T.title(0, p) + " waits")) if not T.run[0].is_empty() else "nothing" if first == "" else "nothing yet, %s waits for %d supply" % [T.title(0, first), T.cost(first)], T.slots(0), most, "" if T.slots(0) == most else "Repair your research centre to continue the others." if g.fort.labs(0) < all and g.fort.jobs.all(func(j): return j.t != 0 or j.ty != "lab") else "A research centre is being built." if g.fort.labs(0) < all else g.opt.t("For one more, build a research centre at a base ({L}).")]
	for ty in tb:
		var id: String = T.key(0, ty); var b: Button = tb[ty]; var i: int = T.queue[0].find(id); var sd: Dictionary = T.unit_of(ty); b.tooltip_text = ("%s\n%s\n" % [sd.role, army.speed(sd)[1]] if not sd.is_empty() else "") + T.compare(ty); var s: String; var c := INK; var bg := Color(1, 1, 1, .08); b.disabled = T.done[0].has(id)
		if b.disabled: s = "ready"; c = Color(.62, .9, .6); bg = Color(.3, .6, .3, .2)
		elif T.run[0].has(id): s = "%d%%, %s left" % [T.progress(0, id) * 100, _mins(T.run[0][id])] if A.has(id) else "%d%%, waits for a research centre" % (T.progress(0, id) * 100); c = KH; bg = Color(.84, .78, .56, .24 if A.has(id) else .12)
		else:
			s = "%d supply, %s" % [T.cost(id), _mins(T.TREE[ty][1])]
			if i >= 0: s = "waiting for %d supply" % T.cost(id) if id == first and free > 0 else "no. %d in line · %s" % [i + 1, s]; c = KH
			elif not T.open(0, id): s += " · needs " + T.title(0, T.needs(0, id).filter(func(r): return not T.done[0].has(r))[0], T.STRIKES.has(id)); c = DIM
		if not sd.is_empty(): s = "%s · %s" % [army.speed(sd)[0], s]
		b.text = "%s\n%s" % [T.title(0, id, false), s]; b.add_theme_color_override("font_color", c); b.add_theme_color_override("font_disabled_color", c)
		for q in ["normal", "disabled"]: b.get_theme_stylebox(q).bg_color = bg
func _mins(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]
func toggle_tech() -> void:
	army.close(); plan.close(); raid.close(); flights.close(); strike.close(); evts.close()
	if fort.box.visible: fort.toggle()
	tech_box.visible = not tech_box.visible
	if tech_box.visible: _pickers(); _tech_refresh(); tech_box.move_to_front(); fit(tech_box)
	if g.state == "play": Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if tech_box.visible else Input.MOUSE_MODE_CAPTURED
	elif g.state == "spawn": show_spawn()
func show_saves() -> void:
	var v: VBoxContainer = saves_box.get_child(0); var L: Array = g.save.list()
	for c in v.get_children().slice(1): v.remove_child(c); c.queue_free()
	for q in L: var b := _btn("%s\n%s" % [q[1], q[2]], load_save.bind(q[0])); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 15); v.add_child(b)
	if L.is_empty(): v.add_child(_lab("Nothing saved yet. Save from the pause screen (Esc). The game also saves by itself every five minutes."))
	v.add_child(_btn("Close", func(): saves_box.hide(), true)); saves_box.show(); saves_box.move_to_front(); saves_box.reset_size(); saves_box.position = (size - saves_box.size) / 2
func load_save(slot: String) -> void: # starts paused, so there is time to look around
	saves_box.hide()
	if not g.save.load_game(slot): return
	menu.hide()
	if g.state == "play" or g.state == "cmd": toggle_pause()
