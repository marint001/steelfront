extends Control
# HUD, menus and maps, drawn with the canvas API.
const BLUE := Color(.36, .65, 1); const RED := Color(1, .36, .3); const KH := Color(.84, .78, .56); const INK := Color(.93, .95, .92); const DIM := Color(.68, .72, .66); const PANEL := Color(.055, .08, .06, .78)
var g; var font: Font; var map_tex: Texture2D; var span := 10000.0; var big := false; var help := false; var killer := ""; var block_fire := false
var msg_t := 0.0; var msg_s := ""; var msg_c := INK; var feeds: Array = []; var menu: Control; var spawn_box: Control; var pause_box: Control; var end_box: Control; var end_l: Label; var spawn_n: Label; var sm_t := 0.0; var lic_box: PanelContainer; var spawn_l: Label; var unit_grid: GridContainer; var smap: Control; var sv := {x = 0.0, z = 0.0, span = 0.0}
func km(m: float) -> String: return "%d m" % roundi(m) if m < 1000 else "%.1f km" % (m / 1000) if m < 10000 else "%d km" % roundi(m / 1000)
func setup(game) -> void:
	g = game; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; font = load("res://data/font.woff2"); var im := Image.new(); im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://data/map.bin")); map_tex = ImageTexture.create_from_image(im); sv.span = 2 * maxf(Map.hx, Map.hz)
	var th := Theme.new(); th.default_font = font; th.default_font_size = 18; theme = th; _menu(); _spawn(); _boxes(); process_mode = PROCESS_MODE_ALWAYS
func _sb(c: Color, r := 8, pad := 12) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(pad); s.border_color = Color(1, 1, 1, .14); s.set_border_width_all(1); return s
func _btn(t: String, f: Callable, hot := false) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = FOCUS_NONE; b.add_theme_stylebox_override("normal", _sb(KH if hot else Color(1, 1, 1, .08), 7, 9)); b.add_theme_stylebox_override("hover", _sb(KH.lightened(.2) if hot else Color(1, 1, 1, .2), 7, 9)); b.add_theme_stylebox_override("pressed", _sb(KH, 7, 9)); b.add_theme_stylebox_override("disabled", _sb(Color(1, 1, 1, .03), 7, 9))
	b.add_theme_color_override("font_pressed_color", Color(.1, .1, .06)); if hot: for k in ["font_color", "font_hover_color"]: b.add_theme_color_override(k, Color(.1, .1, .06))
	b.pressed.connect(f); return b
func _lab(t: String, s := 16, c := DIM) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); return l
func _seg(par: Control, title: String, key: String, opts: Array) -> void:
	par.add_child(_lab(title, 14)); var h := HBoxContainer.new(); par.add_child(h); var grp := ButtonGroup.new()
	for o in opts: var b := _btn(o[1], func(): g.S[key] = o[0]); b.toggle_mode = true; b.button_group = grp; b.button_pressed = str(g.S[key]) == str(o[0]); h.add_child(b)
func _menu() -> void:
	menu = PanelContainer.new(); menu.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .86), 0, 32)); add_child(menu); menu.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE); menu.custom_minimum_size.x = 560; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.alignment = BoxContainer.ALIGNMENT_CENTER; menu.add_child(v)
	v.add_child(_lab("Steel Front", 58, INK)); var s := _lab("The whole Thailand–Cambodia border and 100 km on each side, built from real elevation data. Godot version 0.2.", 16); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(s); var fc := [["us", "US"], ["cn", "China"], ["ru", "Russia"]]
	_seg(v, "Your role", "role", [["fight", "Fight as one unit"], ["command", "Command the army"]]); _seg(v, "Your arsenal", "fb", fc); _seg(v, "Enemy arsenal", "fr", fc); _seg(v, "Game mode", "mode", [["capture", "Capture points"], ["destroy", "Destroy infrastructure"], ["hunt", "Missile hunt"]]); _seg(v, "Your side of the border", "side", [["th", "Thai side"], ["kh", "Cambodian side"]]); _seg(v, "Units per side", "size", [[32, "32"], [64, "64"], [96, "96"]]); _seg(v, "Difficulty", "diff", [[0, "Recruit"], [1, "Regular"], [2, "Veteran"]])
	var h := HBoxContainer.new(); h.add_child(_btn("  Start  ", func(): menu.hide(); g.start(), true)); h.add_child(_btn("Licences", func(): lic_box.show())); h.add_child(_btn("Quit", func(): get_tree().quit())); v.add_child(h)
	var c := _lab("Elevation: Mapzen Terrain Tiles (SRTM, ETOPO1 and others). Borders and lakes: Natural Earth. Towns: GeoNames, CC BY 4.0. Roads: © OpenStreetMap contributors, ODbL. The conflict shown is fictional.", 12); c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(c)
func _spawn() -> void:
	spawn_box = PanelContainer.new(); spawn_box.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .9), 12, 18)); add_child(spawn_box); spawn_box.hide(); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); spawn_box.add_child(h)
	smap = Control.new(); smap.custom_minimum_size = Vector2(660, 660); smap.clip_contents = true; smap.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(smap); smap.draw.connect(func(): draw_map(smap, Rect2(Vector2.ZERO, smap.size), sv.x, sv.z, sv.span, true, true)); smap.gui_input.connect(_smap_in); var v := VBoxContainer.new(); v.custom_minimum_size.x = 520; h.add_child(v)
	v.add_child(_lab("Choose your deployment", 34, INK)); spawn_l = _lab("", 20, Color(1, .82, .3)); v.add_child(spawn_l); unit_grid = GridContainer.new(); unit_grid.columns = 2; v.add_child(unit_grid); var n := _lab("Click a blue flag or base on the map, then a unit. Scroll to zoom the map. Jets and ships start from the nearest airbase or port.", 14); n.custom_minimum_size.x = 520; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(n)
	spawn_n = _lab("", 15, Color(1, .75, .4)); spawn_n.custom_minimum_size.x = 520; spawn_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(spawn_n)
func _smap_in(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	var u: Vector2 = e.position / smap.size - Vector2(.5, .5); var wx: float = sv.x + u.x * sv.span; var wz: float = sv.z + u.y * sv.span; var f := 2 * maxf(Map.hx, Map.hz)
	if e.button_index == MOUSE_BUTTON_LEFT:
		var bd: float = pow(24 * sv.span / smap.size.x, 2)
		for p in g.spawn_points(0): var d: float = pow(p.x - wx, 2) + pow(p.z - wz, 2); if d < bd: bd = d; g.spawn_sel = p
		show_spawn()
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN: var n := clampf(sv.span * (.8 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.25), f / 14, f); var q: float = n / sv.span; var m := (f - n) / 2; sv.x = clampf(wx + (sv.x - wx) * q, -m, m); sv.z = clampf(wz + (sv.z - wz) * q, -m, m); sv.span = n; smap.queue_redraw()
func show_spawn() -> void:
	spawn_n.visible = g.S.mode == "hunt"; spawn_n.text = "%d hidden launchers are firing at your cities. You lose if 3 cities fall. Every launch marks a search area in orange: get there and find the launcher before it moves. Helicopters and jets search best." % g.hunt.left()
	spawn_box.show(); spawn_l.text = ("Flag: " if g.spawn_sel.get("kind", "") == "flag" else "Base: ") + g.spawn_sel.get("n", "none"); for c in unit_grid.get_children(): c.queue_free()
	for i in g.ORDER.size():
		var ty: String = g.ORDER[i]; var d: Dictionary = g.udef(0, ty); var b := _btn("%s  %s\n%s" % ["1234567890-"[i], d.n, d.role], func(): g.deploy(ty); if g.state == "play": spawn_box.hide()); b.disabled = not g.avail(0, ty); b.custom_minimum_size = Vector2(255, 62); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 14); b.clip_text = true; unit_grid.add_child(b)
	smap.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame; spawn_box.reset_size(); spawn_box.position = (size - spawn_box.size) / 2
func _boxes() -> void:
	pause_box = _box("Paused"); pause_box.get_child(0).add_child(_btn("Resume", toggle_pause, true)); pause_box.get_child(0).add_child(_btn("Main menu", func(): toggle_pause(); to_menu())); end_box = _box("Victory"); end_l = end_box.get_child(0).get_child(0); end_box.get_child(0).add_child(_btn("Main menu", to_menu, true))
	lic_box = _box("Licences"); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(900, 560); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; var parts := PackedStringArray()
	for c in Engine.get_copyright_info(): for q in c.parts: parts.append("%s: © %s (%s)" % [c.name, ", ".join(q.copyright), q.license])
	var l := _lab("This game uses Godot Engine.\n\n%s\n\nLibraries inside Godot Engine\n%s\n\nFont\n%s" % [Engine.get_license_text(), "\n".join(parts), FileAccess.get_file_as_string("res://data/font-licence.txt")], 14); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 880; sc.add_child(l)
	lic_box.get_child(0).add_child(sc); lic_box.get_child(0).add_child(_btn("Close", func(): lic_box.hide(), true)); lic_box.set_anchors_and_offsets_preset(PRESET_CENTER)
func _box(t: String) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _sb(Color(.035, .05, .04, .93), 12, 28)); var v := VBoxContainer.new(); v.custom_minimum_size.x = 320; p.add_child(v); v.add_child(_lab(t, 40, INK)); add_child(p); p.set_anchors_and_offsets_preset(PRESET_CENTER); p.hide(); return p
func toggle_pause() -> void: var p := not get_tree().paused; get_tree().paused = p; pause_box.visible = p; pause_box.position = (size - pause_box.size) / 2; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if g.state == "play" and not p else Input.MOUSE_MODE_VISIBLE
func to_menu() -> void: end_box.hide(); spawn_box.hide(); pause_box.hide(); g.new_match(true); g.state = "menu"; menu.show(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func end_text(win: bool) -> void: end_l.text = "%s\n%d min · %d kills · %d deaths" % ["Victory" if win else "Defeat", int(g.match_t / 60), g.stats.kills, g.stats.deaths] + ("\n%d of %d launchers destroyed · %d of %d cities standing\n%d missiles fired, %d stopped" % [g.hunt.total - g.hunt.left(), g.hunt.total, g.hunt.standing(), g.hunt.cities.size(), g.hunt.fired, g.hunt.stopped] if g.hunt.on() else ""); end_l.add_theme_font_size_override("font_size", 26); end_box.reset_size(); spawn_box.hide(); end_box.show(); end_box.position = (size - end_box.size) / 2
func msg(t: String, c := INK) -> void: msg_s = t; msg_c = c; msg_t = 2.6
func feed(a: String, ta: int, b: String, tb: int, verb := "▸") -> void: feeds.push_front([a, ta, b, tb, verb, 9.0]); feeds.resize(mini(feeds.size(), 6))
func _process(dt: float) -> void:
	msg_t -= dt; for f in feeds: f[5] -= dt
	feeds = feeds.filter(func(f): return f[5] > 0); if g and g.state == "spawn": if not spawn_box.visible: show_spawn()
	if g and g.state == "play" and spawn_box.visible: spawn_box.hide()
	sm_t -= dt; if spawn_box.visible and sm_t < 0: sm_t = .4; smap.queue_redraw()
	block_fire = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
func tx(p: Vector2, s: String, sz := 16, c := INK, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, ci: CanvasItem = null) -> void:
	var o: CanvasItem = ci if ci else self
	if al != HORIZONTAL_ALIGNMENT_LEFT: p.x -= w / 2 if al == HORIZONTAL_ALIGNMENT_CENTER else w
	o.draw_string_outline(font, p, s, al, w, sz, 5, Color(0, 0, 0, .65)); o.draw_string(font, p, s, al, w, sz, c)
func proj(p: Vector3) -> Vector2: # INF when it is not on the screen; far-off points cannot be drawn
	if g.cam.is_position_behind(p): return Vector2.INF
	var q: Vector2 = g.cam.unproject_position(p); return q if Rect2(Vector2.ZERO, size).grow(200).has_point(q) else Vector2.INF
func draw_map(o: CanvasItem, r: Rect2, cx: float, cz: float, sp: float, names: bool, sel := false) -> void: # centre and span in world metres
	var k := r.size.x / sp; var full := 2 * maxf(Map.hx, Map.hz); o.draw_rect(r, Color(.06, .09, .11)); var a := Vector2((cx - sp / 2 + Map.hx) / full, (cz - sp / 2 + Map.hz) / full) * map_tex.get_size(); o.draw_texture_rect_region(map_tex, r, Rect2(a, Vector2.ONE * sp / full * map_tex.get_size().x))
	var P := func(x: float, z: float) -> Vector2: return r.position + Vector2((x - cx) * k, (z - cz) * k) + r.size / 2
	if sp < 60000:
		var seen := {}
		for i in range(floori((cx - sp / 2) / 500), ceili((cx + sp / 2) / 500)): for j in range(floori((cz - sp / 2) / 500), ceili((cz + sp / 2) / 500)): var l = Map.rhash.get(Vector2i(i, j)); if l != null: for q in range(0, l.size(), 2): seen[l[q] * 4096 + l[q + 1]] = 1
		for id in seen: var E: Dictionary = Map.re[id / 4096]; var i: int = (id % 4096) * 2; var p0: Vector2 = P.call(E.p[i], E.p[i + 1]); var p1: Vector2 = P.call(E.p[i + 2], E.p[i + 3]); if r.has_point(p0) and r.has_point(p1): o.draw_line(p0, p1, Color(1, .9, .65, .8) if E.cls == 0 else Color(.93, .92, .86, .5), 2.0 if E.cls == 0 else 1.2, true)
	if not g.demo: # fog of war, satellite pass, lost contacts
		o.draw_texture_rect_region(g.fog.tex, r, Rect2((Vector2(cx, cz) - Vector2.ONE * (sp / 2 - g.fog.full / 2)) / g.fog.CELL, Vector2.ONE * sp / g.fog.CELL), Color(1, 1, 1, .5))
		if g.recon[0].t > 0: _ring(o, r, P.call(g.recon[0].x, g.recon[0].z), g.recon[0].r * k, Color(.5, .9, 1, .9))
		for e in g.fog.contacts:
			if g.spotted[0].get(e, 0.0) >= g.match_t: continue
			var q: Array = g.fog.contacts[e]; var c: Vector2 = P.call(q[0], q[1]); if r.has_point(c): o.draw_arc(c, 3.6, 0, TAU, 10, Color(1, .5, .45, .85 * (1 - (g.match_t - q[2]) / g.fog.KEEP)), 1.4, true)
	for t in 2: for s in g.sites[t]:
		for e in s.structs: if e.alive and not e.aux: var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.has_point(q): o.draw_rect(Rect2(q - Vector2(4, 4), Vector2(8, 8)), g.TEAMCSS[t]); o.draw_rect(Rect2(q - Vector2(4, 4), Vector2(8, 8)), Color.BLACK, false, 1)
		var c: Vector2 = P.call(s.x, s.z); if names and r.grow(-10).has_point(c): tx(c + Vector2(9, 5), s.n, 13, g.TEAMCSS[t].lightened(.4), HORIZONTAL_ALIGNMENT_LEFT, -1, o)
	for p in g.points:
		var c: Vector2 = P.call(p.x, p.z); if not r.has_point(c): continue
		o.draw_circle(c, 8, Color.WHITE); o.draw_circle(c, 6, g.TEAMCSS[p.owner] if p.owner >= 0 else Color(.8, .8, .8)); if names: tx(c + Vector2(11, 5), p.n, 13, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, o)
	for e in g.live:
		if not e.unit or not e.alive or e.is_player or (e.team == 1 and g.spotted[0].get(e, 0.0) < g.match_t): continue
		var c: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if not r.has_point(c): continue
		var col: Color = g.TEAMCSS[e.team].lightened(.25); if e.cls == "air": o.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 5), c + Vector2(-5, 5)]), col)
		else: o.draw_circle(c, 4.5 if e.cls == "ship" else 3.2, Color.BLACK); o.draw_circle(c, 3.5 if e.cls == "ship" else 2.4, col)
	if g.hunt.on():
		for q in g.hunt.tracks: var c: Vector2 = P.call(q.x, q.z); _ring(o, r, c, maxf(9, q.r * k), g.hunt.ORANGE); if r.has_point(c): o.draw_circle(c, 2.5, g.hunt.ORANGE); if names: tx(c + Vector2(0, -maxf(9, q.r * k) - 5), "launch %s ago" % ("%d s" % (g.match_t - q.t0)), 12, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 160, o)
		for q in g.hunt.cities: var c: Vector2 = P.call(q.x, q.z); if r.grow(-8).has_point(c): o.draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 12)), Color(0, 0, 0, .7)); o.draw_rect(Rect2(c - Vector2(4, 4), Vector2(8, 8)), Color(.5, .83, .42) if q.hp > 50 else Color(.9, .76, .3) if q.hp > 0 else Color(.35, .33, .33)); if names: tx(c + Vector2(9, -5), q.n, 12, KH, HORIZONTAL_ALIGNMENT_LEFT, -1, o)
		for L in g.hunt.tels: if L.e.alive and g.spotted[0].get(L.e, 0.0) >= g.match_t: var c: Vector2 = P.call(L.e.pos.x + Map.ox, L.e.pos.z + Map.oz); if r.has_point(c): o.draw_circle(c, 7, Color.BLACK); o.draw_circle(c, 5.5, g.hunt.ORANGE)
	if sel and not g.spawn_sel.is_empty(): o.draw_arc(P.call(g.spawn_sel.x, g.spawn_sel.z), 14, 0, TAU, 32, Color(1, .82, .3), 3, true)
	if g.player and g.player.alive: var c: Vector2 = P.call(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz); var f := Vector2(sin(g.cam_yaw), cos(g.cam_yaw)); var s := Vector2(-f.y, f.x); o.draw_colored_polygon(PackedVector2Array([c + f * 11, c - f * 7 + s * 7, c - f * 3, c - f * 7 - s * 7]), Color.WHITE)
	o.draw_rect(r, Color(1, 1, 1, .25), false, 1)
func _ring(o: CanvasItem, r: Rect2, c: Vector2, rad: float, col: Color) -> void: # a circle that stays inside the map
	var a := c + Vector2(rad, 0)
	for i in range(1, 49):
		var b := c + Vector2.from_angle(i * TAU / 48) * rad
		if r.has_point(a) and r.has_point(b): o.draw_line(a, b, col, 1.8, true)
		a = b
func draw_leads(o: CanvasItem) -> void: # launch areas, launchers in sight and cities, in the 3D view
	if not g.hunt.on(): return
	for q in g.hunt.tracks:
		var w: Vector3 = Map.local(q.x, q.z); w.y = Map.ghw(w) + 30; var c := proj(w)
		if c != Vector2.INF: tx(c, "SEARCH AREA  %s" % km(w.distance_to(g.cam.position)), 15, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 300, o)
	for L in g.hunt.tels:
		if not L.e.alive or g.spotted[0].get(L.e, 0.0) < g.match_t: continue
		var c := proj(L.e.center() + Vector3(0, 9, 0))
		if c != Vector2.INF: o.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 9), c + Vector2(-9, -8), c + Vector2(9, -8)]), g.hunt.ORANGE); tx(c - Vector2(0, 14), "LAUNCHER  %s" % km(L.e.pos.distance_to(g.cam.position)), 15, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 300, o)
func _hunt_bar(mid: Vector2) -> void:
	draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); tx(Vector2(mid.x - 170, 40), str(g.hunt.left()), 26, g.hunt.ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x - 170, 59), "launchers left", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	tx(Vector2(mid.x + 170, 40), "%d/%d" % [g.hunt.standing(), g.hunt.cities.size()], 26, BLUE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 59), "cities standing", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120); var n: int = g.hunt.cities.size()
	if g.state == "spawn": return # the deployment map shows them
	for i in n:
		var c: Dictionary = g.hunt.cities[i]; var x := mid.x + (i - n / 2.0) * 126; var s: int = g.hunt.inbound(c); draw_style_box(_sb(Color(.35, .08, .04, .85) if s >= 0 else PANEL, 6), Rect2(x + 2, 74, 122, 38))
		tx(Vector2(x + 10, 91), c.n.left(16), 13, INK if c.hp > 0 else DIM); draw_rect(Rect2(x + 10, 98, 72, 6), Color(1, 1, 1, .15)); draw_rect(Rect2(x + 10, 98, 72 * c.hp / 100, 6), Color(.5, .83, .42) if c.hp > 50 else RED)
		tx(Vector2(x + 117, 105), "%d s" % s if s >= 0 else "%d%%" % c.hp if c.hp > 0 else "lost", 13, Color(1, .6, .5) if s >= 0 or c.hp <= 0 else DIM, HORIZONTAL_ALIGNMENT_RIGHT, 40)
func _draw() -> void:
	if g == null or g.state == "menu": return
	var S := size; var mid := S / 2; var u: Ent = g.player; var nb: int = g.points.filter(func(p): return p.owner == 0).size(); var nr: int = g.points.filter(func(p): return p.owner == 1).size()
	if g.hunt.on(): _hunt_bar(mid)
	else: draw_style_box(_sb(PANEL), Rect2(mid.x - 230, 12, 460, 56)); tx(Vector2(mid.x - 170, 40), str(maxi(0, g.tickets[0])), 26, BLUE, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 40), str(maxi(0, g.tickets[1])), 26, RED, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x - 170, 59), "Blue · %d flags" % nb, 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120); tx(Vector2(mid.x + 170, 59), "Red · %d flags" % nr, 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 120)
	for i in g.points.size(): var p: Dictionary = g.points[i]; draw_circle(Vector2(mid.x - 105 + (i / 2) * 15, 32 + (i % 2) * 17), 5.5, g.TEAMCSS[p.owner] if p.owner >= 0 else Color(.6, .6, .6))
	if msg_t > 0: tx(Vector2(mid.x, S.y * .24), msg_s, 32, Color(msg_c, minf(1, msg_t)), HORIZONTAL_ALIGNMENT_CENTER, 1000)
	if g.state == "dead": tx(Vector2(mid.x, mid.y - 20), "Destroyed", 44, RED, HORIZONTAL_ALIGNMENT_CENTER, 600); tx(Vector2(mid.x, mid.y + 14), "by " + killer, 20, INK, HORIZONTAL_ALIGNMENT_CENTER, 600)
	if not (g.state == "cmd" and g.cmd.big): for i in feeds.size(): var f: Array = feeds[i]; tx(Vector2(S.x - 14, 300 + i * 22), "%s %s %s" % [f[0], f[4], f[2]] if f[1] >= 0 else f[2] + " lost", 15, g.TEAMCSS[f[1]].lightened(.3) if f[1] >= 0 else g.TEAMCSS[f[3]].lightened(.3), HORIZONTAL_ALIGNMENT_RIGHT, 500)
	if g.state == "cmd":
		if g.shot != null: _shot_panel(mid)
		else: tx(Vector2(mid.x, 130 if g.hunt.on() else 88), "WASD move · Q E turn · wheel zoom · middle drag tilt · right-click orders · Ctrl+1-9 groups · T follow a shot · M map", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 900)
	if g.state != "play" or u == null or not u.alive: return
	# markers
	for e in g.live:
		if not e.unit or not e.alive or e == u or (e.team == 1 and g.spotted[0].get(e, 0.0) < g.match_t): continue
		var d: float = e.pos.distance_to(g.cam.position); if d > (15000 if e.cls == "air" else 7000): continue
		var c := proj(e.center() + Vector3(0, e.r + 3, 0)); if c != Vector2.INF: draw_colored_polygon(PackedVector2Array([c + Vector2(0, 5), c + Vector2(-5, -5), c + Vector2(5, -5)]), Color(g.TEAMCSS[e.team], .9))
	draw_leads(self)
	for p in g.points: var w: Vector3 = g.ppos(p) + Vector3(0, 24, 0); var d: float = w.distance_to(g.cam.position); if d < 25000 and d > 60: var c := proj(w); if c != Vector2.INF: tx(c, "%s  %s" % [p.n, km(d)], 14, g.TEAMCSS[p.owner].lightened(.35) if p.owner >= 0 else INK, HORIZONTAL_ALIGNMENT_CENTER, 300)
	if g.shot == null:
		draw_circle(mid, 1.6, Color.WHITE); for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: draw_line(mid + v * 7, mid + v * 15, Color(1, 1, 1, .9), 1.8, true)
		if g.hit_t > 0: for a in 4: var v := Vector2.from_angle(PI / 4 + a * PI / 2); draw_line(mid + v * 9, mid + v * 19, Color.WHITE, 2.5, true)
		if g.lock_c: var c := proj(g.lock_c.center()); if c != Vector2.INF: draw_rect(Rect2(c - Vector2(24, 24), Vector2(48, 48)), RED if g.lock_ok else Color(1, .82, .3), false, 2.5)
		if u.dom == "jet": var c := proj(u.pos + u.fwd * 600); if c != Vector2.INF: draw_arc(c, 8, 0, TAU, 20, Color(.6, .95, .6), 2, true)
		if u.type == "bomber": var p := u.pos; var v := u.vel; for i in 400: v.y -= .98; p += v * .1; if p.y < Map.ghw(p): var c := proj(p); if c != Vector2.INF: draw_arc(c, 11, 0, TAU, 24, KH, 2.5, true); break
	else:
		_shot_panel(mid)
	# a triangle on every missile that is tracking the player
	var inc: bool = false
	for p in g.projs:
		if p.tgt != u: continue
		inc = true; var c = g.cam.unproject_position(p.pos) if not g.cam.is_position_behind(p.pos) else mid - (g.cam.unproject_position(p.pos) - mid).normalized() * 5000; var ang := 0.0; var q: Vector2 = c - mid; var l := maxf(absf(q.x) / (mid.x * .92), absf(q.y) / (mid.y * .86)); if l > 1: c = mid + q / l; ang = q.angle() + PI / 2
		var tri := PackedVector2Array([Vector2(0, -17), Vector2(16, 13), Vector2(-16, 13), Vector2(0, -17)]); for i in 4: tri[i] = tri[i].rotated(ang) + c
		draw_polyline(tri, Color(0, 0, 0, .6), 6, true); draw_polyline(tri, Color(1, .23, .19), 3.2, true); tx(c + Vector2(0, 32), km(p.pos.distance_to(u.pos)), 14, Color(1, .45, .4), HORIZONTAL_ALIGNMENT_CENTER, 100)
	var wn := ""
	if g.out_t > 0: wn = "OUT OF BOUNDS · turn back %d" % ceili(10 - g.out_t)
	elif inc: wn = "MISSILE INBOUND · press F for flares" if u.d.get("flares", 0) > 0 else "MISSILE INBOUND"
	elif g.lock_w > 0: wn = "LOCK WARNING"
	elif u.dom == "jet" and u.pos.y - Map.ghw(u.pos) < 90 and u.fwd.y < 0: wn = "PULL UP"
	if wn != "": tx(Vector2(mid.x, S.y * .33), wn, 24, RED, HORIZONTAL_ALIGNMENT_CENTER, 800)
	if g.dmg_t > 0: draw_rect(Rect2(Vector2.ZERO, S), Color(1, .1, .05, g.dmg_t * .6), false, 40)
	# unit, weapons, abilities
	draw_style_box(_sb(PANEL), Rect2(14, S.y - 100, 380, 86)); tx(Vector2(28, S.y - 72), u.d.n, 21); var hp: float = u.hp / u.d.hp; draw_rect(Rect2(28, S.y - 62, 352, 8), Color(1, 1, 1, .15)); draw_rect(Rect2(28, S.y - 62, 352 * hp, 8), Color(.5, .83, .42) if hp > .5 else Color(.9, .76, .3) if hp > .25 else RED)
	var st := "Speed %d km/h" % (absf(u.speed if u.dom == "sea" or (u.dom == "ground" and u.type != "inf") else u.vel.length()) * 3.6); if u.cls == "air": st += "    Alt %d m    Flares %d" % [u.pos.y - Map.ghw(u.pos), u.flares]
	if u.dom == "jet": st += "    Thr %d%%" % (u.throttle * 100)
	if g.tr.seats(u) > 0: st += "    On board %d/%d" % [u.cargo.size(), g.tr.seats(u)]
	if u.in_v != null: st = "Riding in " + u.in_v.d.n
	tx(Vector2(28, S.y - 28), st, 15, DIM); var n := u.w.size(); draw_style_box(_sb(PANEL), Rect2(S.x - 404, S.y - 26 - n * 26, 390, n * 26 + 12))
	for i in n: var w: Dictionary = u.w[i]; var y := S.y - 4 - (n - i) * 26; tx(Vector2(S.x - 392, y), ["LMB", "RMB", "E"][i], 13, KH); tx(Vector2(S.x - 350, y), w.n, 16); tx(Vector2(S.x - 26, y), "reloading %.1fs" % u.rel[i] if u.rel[i] > 0 else "%d/%d" % [u.ammo[i], w.mag] if w.rel > 0 else "%.1fs" % u.cool[i] if u.cool[i] > 0 else "ready", 15, DIM, HORIZONTAL_ALIGNMENT_RIGHT, 140)
	var ab := [["Z", "Orbital strike", "z"], ["X", "Satellite recon", "x"], ["V", "Cruise salvo", "v"]]
	for i in 3: var r := Rect2(mid.x - 228 + i * 154, S.y - 62, 148, 48); draw_style_box(_sb(PANEL), r); var cd: float = g.abil[ab[i][2]]; tx(r.position + Vector2(74, 21), ab[i][0] + "  " + ab[i][1], 14, DIM if cd > 0 else INK, HORIZONTAL_ALIGNMENT_CENTER, 146); tx(r.position + Vector2(74, 39), "%ds" % ceili(cd) if cd > 0 else "ready", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 146)
	var wp := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
	if big: var s := minf(S.x, S.y) - 60; draw_map(self, Rect2(mid - Vector2(s, s) / 2, Vector2(s, s)), 0, 0, 2 * maxf(Map.hx, Map.hz), true)
	else: draw_map(self, Rect2(S.x - 254, 14, 240, 240), wp.x, wp.y, span, true); tx(Vector2(S.x - 248, 248), km(span) + " wide", 13)
	if not help: tx(Vector2(16, 30), "H controls · T missile camera · M map · J redeploy · Esc pause", 13, DIM)
	else:
		draw_style_box(_sb(PANEL), Rect2(14, 12, 430, 256)); var i := 0
		for l in ["WASD move or drive · mouse aims · LMB / RMB / E fire", "Infantry: Shift sprint, Space jump", "Helicopters: Space up, C down", "Jets fly where you look · W/S throttle · Shift afterburner", "T camera on your missile, bomb or shell · Tab next · Y always", "While following: hold left mouse to steer guided weapons", "F flares · R reload · wheel zoom · N mute", "Z orbital strike · X satellite recon · V cruise missile salvo", "G get in or out, load or unload · Q send allies to crosshair", "M full map · [ ] minimap zoom · J redeploy · F11 fullscreen"]: tx(Vector2(28, 38 + i * 24), l, 15); i += 1
func _shot_panel(mid: Vector2) -> void:
	if g.hunt.on(): draw_set_transform(Vector2(0, 40))
	var sh: Dictionary = g.shot; draw_style_box(_sb(PANEL), Rect2(mid.x - 260, 84, 520, 72))
	if sh.at != Vector3.INF: tx(Vector2(mid.x, 128), sh.txt, 22, Color(.62, .96, .62) if sh.good else Color(1, .7, .66), HORIZONTAL_ALIGNMENT_CENTER, 510)
	else: var p: Dictionary = sh.p; var t: Vector3 = p.tgt.pos if p.tgt else p.tpt; tx(Vector2(mid.x, 110), p.w.n, 21, INK, HORIZONTAL_ALIGNMENT_CENTER, 510); tx(Vector2(mid.x, 130), "%d km/h · alt %d m%s" % [p.vel.length() * 3.6, p.pos.y - Map.ghw(p.pos), " · %s to target" % km(p.pos.distance_to(t)) if t != Vector3.INF else ""], 15, INK, HORIZONTAL_ALIGNMENT_CENTER, 510); tx(Vector2(mid.x, 149), "T return · Tab next shot · hold left mouse to steer guided weapons", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 510)
	draw_set_transform(Vector2.ZERO)
