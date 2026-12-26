extends RefCounted
# The window where the player builds base defences (key L): a close-up map of one base or flag, the list of what can be built, and what stands there.
const BLUE := Color(.36, .68, 1); const BAD := Color(1, .42, .36); const GOOD := Color(.55, .95, .55); const GOLD := Color(1, .82, .3)
const LETTER := {gun = "G", msl = "M", rad = "R", jam = "J", abm = "B", lab = "L", eye = "S", eco = "P", gnd = "T", ind = "A", wat = "W"}
var h; var g; var box: PanelContainer; var map: Control; var head: Label; var sel_l: Label; var hint: Label; var list: GridContainer; var acts: HBoxContainer; var btn := {}; var auto_b: Button; var close_b: Button
var S := {}; var span := 4400.0; var c := Vector2.ZERO; var armed := ""; var pick = null; var mouse := Vector2.INF; var t := 0.0; var ground: ImageTexture; var seen := []; var sig := "" # S: the base or flag in view; pick: a built defence or a building site
func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Base defences"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new(); v.add_child(top); var tl: Label = h._lab("Base defences", 30, h.INK); top.add_child(tl); head = h._lab("", 16, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(head)
	auto_b = h._btn("Build for me", func(): g.fort.auto[0] = not g.fort.auto[0]; t = 0); auto_b.toggle_mode = true; auto_b.tooltip_text = "Your side spends a quarter of its supply income on defences by itself"; top.add_child(auto_b); close_b = h._btn("", toggle, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	map = Control.new(); map.custom_minimum_size = Vector2(700, 700); map.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; map.clip_contents = true; map.draw.connect(_draw); map.gui_input.connect(_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); row.add_child(map)
	var r := VBoxContainer.new(); r.custom_minimum_size.x = 700; r.add_theme_constant_override("separation", 5); row.add_child(r)
	list = GridContainer.new(); list.columns = 5; r.add_child(list); h.country(r, func(): t = 0)
	var gr := GridContainer.new(); gr.columns = 2; r.add_child(gr)
	for ty in Map.meta.FORT:
		var b: Button = h._btn("", func(): arm(ty)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; b.custom_minimum_size = Vector2(348, 48); b.add_theme_font_size_override("font_size", 13); gr.add_child(b); btn[ty] = b
		for s in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(s, h._sb(Color(1, 1, 1, .2 if s == "hover" else .08), 6, 5))
	sel_l = h._lab("", 15, h.INK); sel_l.custom_minimum_size = Vector2(640, 22); sel_l.clip_text = true; r.add_child(sel_l); acts = HBoxContainer.new(); acts.custom_minimum_size.y = 34; r.add_child(acts)
	hint = h._lab("", 14); hint.custom_minimum_size = Vector2(640, 40); hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; r.add_child(hint); keys_changed()
func keys_changed() -> void: close_b.text = g.opt.t("Close  {L}") if g.opt != null else "Close"
func toggle() -> void:
	if not box.visible and not g.fort.on(): return
	box.visible = not box.visible; armed = ""; pick = null
	if box.visible:
		h.army.close(); h.plan.close(); if h.tech_box.visible: h.tech_box.hide()
		h._pickers(); show(_first()); _refresh(); box.move_to_front(); h.fit(box)
	else: S = {}
	if g.state == "play": Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if box.visible else Input.MOUSE_MODE_CAPTURED
	elif g.state == "spawn": h.show_spawn()
func _all() -> Array: return g.sites[0].filter(g.fort.stands) + (g.points.filter(func(p): return p.owner == 0) + g.bri.held(0)).map(func(p): return g.fort.post(0, p)) # bases first
func _first() -> Dictionary: # where the player is, or the last place they looked at
	var L := _all(); var b := {}; var bd := 1e18; var p := Vector2(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz) if g.player != null and g.player.alive else Vector2(g.cmd.x, g.cmd.z) if g.state == "cmd" else Vector2(g.spawn_sel.get("x", 0.0), g.spawn_sel.get("z", 0.0))
	for s in L: var d: float = p.distance_squared_to(Vector2(s.x, s.z)) * (1.0 if not s.has("post") else 4.0); if d < bd: bd = d; b = s
	return b
func show(s: Dictionary) -> void:
	S = s; pick = null; mouse = Vector2.INF; t = 0
	if S.is_empty(): return
	c = Vector2(S.x, S.z); span = g.fort.area(S.post) * 2.4 if S.has("post") else g.fort.REACH * 2.15
	if armed != "" and not g.fort.fits(armed, S): armed = ""
	_ground()
func _ground() -> void: # the land around it, drawn from the heights: water, slopes that are too steep, fields, forest
	var n := 140; var im := Image.create(n, n, false, Image.FORMAT_RGB8); var H := PackedFloat32Array(); H.resize((n + 1) * (n + 1)); var k := span / n; var x0 := c.x - span / 2; var z0 := c.y - span / 2
	for j in n + 1: for i in n + 1: H[j * (n + 1) + i] = Map.height(x0 + i * k, z0 + j * k)
	for j in n: for i in n:
		var a := H[j * (n + 1) + i]; var dx := (H[j * (n + 1) + i + 1] - a) / k; var dz := (H[(j + 1) * (n + 1) + i] - a) / k; var col := Color(.33, .37, .24)
		if a < 1: col = Color(.12, .24, .36)
		else: col = col.lerp(Color(.17, .26, .15), Map.cover(x0 + i * k, z0 + j * k, 0)) * clampf(1 - dx * 2.5 - dz * 2.5, .6, 1.4)
		if a >= 1 and sqrt(dx * dx + dz * dz) > .2: col = col.lerp(Color(.5, .26, .2), .5)
		col.a = 1; im.set_pixel(i, j, col)
	ground = ImageTexture.create_from_image(im)
func at(x: float, z: float) -> Vector2: return (Vector2(x, z) - c) * map.size.x / span + map.size / 2
func spot(p: Vector2) -> Vector2: return (p - map.size / 2) * span / map.size.x + c
func arm(ty: String) -> void: armed = "" if armed == ty else ty; pick = null; t = 0

# ---------------- list and buttons ----------------
func tick(dt: float) -> void:
	if not box.visible: return
	if not g.state in ["play", "cmd", "spawn"] or not g.fort.on(): box.hide(); return
	t -= dt
	if t <= 0: t = .25; _refresh()
	map.queue_redraw()
func _refresh() -> void:
	var F = g.fort; var L := _all()
	if not L.any(func(s): return s.n == S.get("n", "") and s.has("post") == S.has("post")): show(L[0] if not L.is_empty() else {})
	elif S.has("post"): S = F.post(0, S.post)
	if pick is Ent and not pick.alive: pick = null
	if pick is Dictionary and not F.jobs.any(func(j): return is_same(j, pick)): pick = null
	head.text = "Supply %d, +%.1f per second   ·   %s: %s" % [g.sup[0], g.tech.income(0), S.get("n", "no base left"), F.places_of(S).replace("/", " of ") if not S.is_empty() else "0"] + ("   ·   %d mines and factories: +%.1f" % [g.city.works().size(), g.city.made() * g.tech.k()] if g.city.on() else ""); auto_b.set_pressed_no_signal(F.auto[0])
	var s2 := "" # the list of places is only made again when it changes
	for s in L: s2 += "%s %s%s|" % [s.n, F.places_of(s), is_same(s, S) or (s.n == S.n and s.has("post") == S.has("post"))]
	if s2 != sig:
		sig = s2
		for q in list.get_children(): list.remove_child(q); q.queue_free()
		for s in L:
			var b: Button = h._btn("%s %s" % [s.n, F.places_of(s)], show.bind(s), s.n == S.n and s.has("post") == S.has("post")); b.custom_minimum_size = Vector2(124, 25); b.clip_text = true; b.tooltip_text = "%s: %s" % ["Bridge" if s.has("post") and s.post.has("id") else "Flag" if s.has("post") else "Base", s.n]; b.add_theme_font_size_override("font_size", 12); list.add_child(b)
			for q in ["normal", "hover", "pressed"]: var sb: StyleBoxFlat = b.get_theme_stylebox(q).duplicate(); sb.set_content_margin_all(3); b.add_theme_stylebox_override(q, sb)
	for ty in btn:
		btn[ty].visible = F.listed(ty); if not F.listed(ty): continue
		var I: Dictionary = F.items()[ty]; var d: Dictionary = g.FAC[g.fac(0)].sdef[ty]; var b: Button = btn[ty]; var kn: bool = F.known(0, ty); var here: bool = F.fits(ty, S); var pr: int = F.price(ty); var no: String = g.opt.t("research it first, {U}") if not kn else ("only at a base" if ty == "lab" else "not at a bridge") if not here and g.city.on() else "not at a flag" if not here else ""
		b.text = "%s    %s\n%s" % [d.n, no if no != "" else "%d supply, %s%s" % [pr, h._mins(I.t), " · %d of %d here" % [F.count(S, ty), F.cap(S, ty)] if I.has("cap") and not S.is_empty() else ""], I.info]; b.tooltip_text = I.info; b.disabled = not kn or not here or S.is_empty(); var col: Color = h.DIM if b.disabled else BAD.lightened(.3) if g.sup[0] < pr else h.INK; b.add_theme_color_override("font_color", col); b.add_theme_color_override("font_disabled_color", h.DIM); b.get_theme_stylebox("normal").bg_color = Color(.84, .78, .56, .34) if armed == ty else Color(1, 1, 1, .08)
	for q in acts.get_children(): acts.remove_child(q); q.queue_free()
	if pick is Ent:
		var e: Ent = pick; var j = F.job_of(e); sel_l.text = "%s · %d%% health%s" % [e.d.n, ceili(e.hp / e.d.hp * 100), " · being replaced, %s left" % h._mins(j.left) if j != null else " · out of action, %s" % g.rep.mins(g.rep.eta(e)) if e.out else ""]
		if j == null: for ty in F.ups(0, e): var f: String = F.maker(0, ty, g.fac(0) if F.known(0, ty) else e.fac); _act("Replace with %s (%d)" % [g.FAC[f].sdef[ty].n, F.price(ty, e)], func(): if not F.start(0, ty, 0, 0, e, f): g.hud.msg("Not enough supply", BAD))
		else: _act("Stop the work", func(): F.cancel(j))
		_act("Take down (+%d)" % F.worth(e), func(): F.sell(e); pick = null)
	elif pick is Dictionary: var j: Dictionary = pick; sel_l.text = "Building %s · %s left" % [g.FAC[j.f].sdef[j.ty].n, h._mins(j.left)]; _act("Cancel, money back", func(): F.cancel(j); pick = null)
	else: sel_l.text = ""
	hint.text = "Click on the map to build it. Right-click to stop." if armed != "" else "Pick a defence and click on the map, or click a blue mark to replace it or take it down. Defences are not units and cost no tickets. A flag or bridge that is lost takes its defences with it."
func _act(s: String, f: Callable) -> void: var b: Button = h._btn(s, func(): f.call(); t = 0); b.add_theme_font_size_override("font_size", 14); acts.add_child(b)

# ---------------- map ----------------
func _near(p: Vector2): # what the player clicked on
	var b = null; var bd := 16.0
	for e in g.fort.built(S): var d := at(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(p); if d < bd: bd = d; b = e
	for j in g.fort.jobs: if j.t == 0 and j.old == null: var d := at(j.x, j.z).distance_to(p); if d < bd: bd = d; b = j
	return b
func _input(e: InputEvent) -> void:
	if S.is_empty(): return
	if e is InputEventMouseMotion: mouse = e.position; return
	if not (e is InputEventMouseButton and e.pressed): return
	mouse = e.position; t = 0; var w := spot(e.position)
	match e.button_index:
		MOUSE_BUTTON_RIGHT: armed = ""; pick = null
		MOUSE_BUTTON_LEFT:
			if armed == "": pick = _near(e.position); return
			var no: String = g.fort.why(0, armed, w.x, w.y, true); if no == "" and g.sup[0] < g.fort.price(armed): no = "Not enough supply"
			if no != "": h.msg(no, BAD); return
			g.fort.start(0, armed, w.x, w.y); g.fx.beep(950)
			if g.sup[0] < g.fort.price(armed): armed = ""
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var full: float = g.fort.area(S.post) * 2.4 if S.has("post") else g.fort.REACH * 2.15; var n := clampf(span * (.75 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.334), 300, full); c = w + (c - w) * n / span; span = n
			var m := (full - n) / 2; c = c.clamp(Vector2(S.x - m, S.z - m), Vector2(S.x + m, S.z + m)); _ground()
func _poly(e: Ent, R: Array, col: Color) -> void: # [x0, z0, x1, z1] in model coordinates
	var P := PackedVector2Array(); for q in [[0, 1], [2, 1], [2, 3], [0, 3]]: var w: Vector3 = g.rep.world(e, Vector3(R[q[0]], 0, R[q[1]])); P.append(at(w.x + Map.ox, w.z + Map.oz))
	map.draw_colored_polygon(P, col)
func _draw() -> void:
	var r := Rect2(Vector2.ZERO, map.size); map.draw_rect(r, Color(.06, .09, .11))
	if S.is_empty() or ground == null: return
	var F = g.fort; var k := map.size.x / span; map.draw_texture_rect(ground, r, false); h.draw_roads(map, r, c.x, c.y, span, maxf(2, 8 * k)); g.bri.draw_map(h, map, r, at, k, span, false); var flag: bool = S.has("post"); var tags := []
	map.draw_arc(at(S.x, S.z), (F.area(S.post) if flag else F.REACH) * k, 0, TAU, 96, Color(1, 1, 1, .35), 1.5, true)
	for T in g.sites: for s in T: for e in s.structs:
		if not r.grow(2000 * k).has_point(at(e.pos.x + Map.ox, e.pos.z + Map.oz)) or e.built: continue
		if F.PAVED.has(e.type): for i in F.PAVED[e.type]: _poly(e, g.foot[e.type][i], Color(.42, .43, .42))
		for b in Map.meta.BOX.get(e.fac, {}).get(e.type, []):
			var P := PackedVector2Array(); var yaw: float = e.yaw + b[4]; var o := Vector2(b[0], b[1]).rotated(-e.yaw); for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: var v := Vector2(q[0] * maxf(b[2], 1.2 / k), q[1] * maxf(b[3], 1.2 / k)).rotated(-yaw); P.append(at(e.pos.x + Map.ox + o.x + v.x, e.pos.z + Map.oz + o.y + v.y))
			map.draw_colored_polygon(P, Color(.78, .77, .72) if e.alive else Color(.16, .14, .13))
		if not e.aux: tags.append([at(e.pos.x + Map.ox, e.pos.z + Map.oz), e.d.n + ("" if e.alive else " (destroyed)")])
	for q in tags: h.tx(q[0] + Vector2(0, -12), q[1], 12, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 200, map)
	if flag: map.draw_circle(at(S.x, S.z), 7, Color.WHITE); map.draw_circle(at(S.x, S.z), 5, g.TEAMCSS[0]); h.tx(at(S.x, S.z) + Vector2(0, -12), S.n, 13, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 200, map)
	for s in F.places(0): for e in F.built(s): _mark(at(e.pos.x + Map.ox, e.pos.z + Map.oz), e.type, BLUE if not e.out else GOLD, is_same(e, pick), e.r * k); if is_same(e, pick): _range(at(e.pos.x + Map.ox, e.pos.z + Map.oz), e.type, k)
	for j in F.jobs: if j.t == 0: var p := at(j.x, j.z); _mark(p, j.ty, Color(.75, .75, .7), pick is Dictionary and is_same(j, pick), 0); map.draw_arc(p, 14, -PI / 2, -PI / 2 + TAU * (1 - j.left / F.items()[j.ty].t), 32, GOLD, 3, true)
	if armed != "" and mouse != Vector2.INF:
		var w := spot(mouse); var no: String = F.why(0, armed, w.x, w.y); if no == "" and g.sup[0] < F.price(armed): no = "Needs %d supply" % F.price(armed)
		_range(mouse, armed, k); _mark(mouse, armed, GOOD if no == "" else BAD, false, g.FAC.us.sdef[armed].r * k); if no != "": h.tx(mouse + Vector2(0, 32), no, 15, BAD.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 400, map)
	h.tx(Vector2(10, map.size.y - 10), "%s wide · wheel zoom" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map); map.draw_rect(r, Color(1, 1, 1, .25), false, 1)
func _range(p: Vector2, ty: String, k: float) -> void: map.draw_arc(p, minf(g.fort.items()[ty].r * k, 4000), 0, TAU, 128, Color(1, .9, .5, .5), 1.5, true)
func _mark(p: Vector2, ty: String, col: Color, on: bool, r: float) -> void:
	if r > 11: map.draw_arc(p, r, 0, TAU, 32, col, 1.5, true)
	map.draw_circle(p, 10, Color(0, 0, 0, .75)); map.draw_circle(p, 8.5, col); h.tx(p + Vector2(0, 5), LETTER[g.fort.items()[ty].g], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	if on: map.draw_arc(p, 15, 0, TAU, 32, GOLD, 2.5, true)
