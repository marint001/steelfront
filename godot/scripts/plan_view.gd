extends RefCounted
# The window for planned missile attacks (key F2, rules in plan.gd): a map where you click the targets, and the list with the number of missiles for each one.
const MAP := 640.0; const W := 560.0; const ROW := 46.0; const ROWS := 9
const GOLD := Color(1, .82, .3); const GOOD := Color(.62, .96, .62); const BAD := Color(1, .5, .42)
const X := {name = 38.0, less = 268.0, n = 292.0, more = 330.0, kind = 364.0, off = 532.0}
var h; var g; var P; var box: PanelContainer; var head: Label; var info: Label; var list: Control; var map: Control; var hint: Label; var go: Button; var stop: Button; var none: Button; var tog: Button; var keep: Button; var still_b: Button; var close_b: Button
var vc := Vector2.ZERO; var span := 0.0; var drag := {}; var mouse := Vector2.INF; var from := ""; var t := 0.0; var got: Array = []; var first := 0; var reach := 0.0; var S: Array = []; var spans := true # spans: can bridges be picked as targets?
func setup(hud) -> void:
	h = hud; g = h.g; P = g.pln; box = h._box("Plan a missile attack"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new(); v.add_child(top); head = h._lab("Plan a missile attack", 26, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head)
	still_b = h._btn("", func(): g.net.toggle(); t = 0); still_b.toggle_mode = true; top.add_child(still_b); close_b = h._btn("", close, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	var l := VBoxContainer.new(); l.custom_minimum_size.x = W; l.add_theme_constant_override("separation", 8); row.add_child(l)
	info = h._lab("", 15, h.INK); info.custom_minimum_size = Vector2(W, 84); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.add_child(info)
	list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W, ROW * ROWS); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); l.add_child(list)
	var a := HBoxContainer.new(); l.add_child(a); tog = h._btn("", func(): P.together = not P.together; t = 0); tog.toggle_mode = true; a.add_child(tog); keep = h._btn("", func(): P.keep = not P.keep; t = 0); keep.toggle_mode = true; a.add_child(keep)
	for b in [tog, keep]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 14)
	tog.tooltip_text = "The missiles start one after the other, so that all of them arrive at the same moment. That is hardest to stop"; keep.tooltip_text = "Your ships and launchers do not use up their long-range missiles on their own while targets are in this list"
	var b2 := HBoxContainer.new(); l.add_child(b2); go = h._btn("Launch", func(): P.launch(); t = 0, true); go.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b2.add_child(go); none = h._btn("Clear list", func(): P.targets.clear(); t = 0); b2.add_child(none); stop = h._btn("Stop launching", func(): h.msg("%d missiles stay on board" % P.cancel()); t = 0); b2.add_child(stop)
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 7); row.add_child(r)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); r.add_child(map)
	hint = h._lab("", 15, h.INK); hint.custom_minimum_size = Vector2(MAP, 24); hint.clip_text = true; r.add_child(hint)
func toggle() -> void:
	if box.visible: close()
	else: open()
func open() -> void:
	if not g.state in ["play", "cmd"]: return
	if P.ours().is_empty(): h.msg(_none(), P.BAD); return
	for q in [h.army, h.plan, h.raid, h.flights, h.strike, h.evts]: if q != self: q.close()
	if h.tech_box.visible: h.toggle_tech()
	if h.fort.box.visible: h.fort.toggle()
	from = g.state; drag = {}; first = 0; if from == "play": g.still = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_all(); close_b.text = g.opt.t("Close  " + _key()); box.show(); _refresh(); box.move_to_front(); h.fit(box)
func _none() -> String: return "Your unit has no guided missiles against ground targets or ships" if g.state == "play" else "None of these units has guided missiles against ground targets or ships" if not g.cmd.sel.is_empty() else "You have no ships, silos, launchers or soldiers with guided missiles"
func _key() -> String: return "{F2}"
func _word() -> String: return "missiles"
func close() -> void:
	if not box.visible: return
	box.hide(); drag = {}; if from == "play": g.still = false; if g.state == "play": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _all() -> void: # shows the shooters and what the longest missile reaches
	var L: Array = P.ours(); var r := Rect2(Vector2(L[0].pos.x + Map.ox, L[0].pos.z + Map.oz), Vector2.ZERO); var far := 0.0
	for u in L:
		r = r.expand(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); for i in u.w.size(): if P.fits(u, i): far = maxf(far, u.w[i].rng)
	vc = r.get_center(); span = clampf(maxf(r.size.x, r.size.y) * 1.1 + minf(far, 120000) * 2.1, 3000, Map.full); _clamp()
func tick(dt: float) -> void:
	if not box.visible: return
	if g.state != from: close(); return
	t -= dt; if t <= 0: t = .4; _refresh()
	map.queue_redraw()
func _refresh() -> void:
	S = P.shooters(); got = P.share().got; var A: Dictionary = P.stock(); var want := 0; var have := 0; for T in P.targets: want += T.n
	for n in got: have += n
	var parts := []; for k in A: parts.append("%s: %d ready%s, reaches %s" % [k, A[k][0], ", %d %s loading" % [A[k][1], "unit" if A[k][1] == 1 else "units"] if A[k][1] > 0 else "", h.km(A[k][3])])
	info.text = "%s\n%s" % ["Your %s" % S[0].d.n if from == "play" and S.size() == 1 else "%d %s take part" % [S.size(), "selected units" if g.cmd.sel.any(func(u): return S.has(u)) else "units"], "  ·  ".join(parts)] + ("  ·  Planes fly to where they can launch first" if from == "cmd" and S.any(func(u): return u.dom == "jet") else "")
	tog.text = "All arrive together" if P.together else "Each as soon as possible"; tog.set_pressed_no_signal(P.together); keep.text = "Missiles are kept for the plan" if P.keep else "Units may use them meanwhile"; keep.set_pressed_no_signal(P.keep)
	still_b.text = "Continue battle" if g.still else "Pause battle"; still_b.set_pressed_no_signal(g.still); still_b.visible = from == "cmd"
	go.text = "Launch %d missile%s" % [have, "" if have == 1 else "s"] if have > 0 else "Launch"; go.disabled = have == 0; none.disabled = P.targets.is_empty(); stop.visible = not P.jobs.is_empty(); stop.text = "Stop, %d not launched yet" % P.jobs.size()
	first = clampi(first, 0, maxi(0, P.targets.size() - ROWS)); list.queue_redraw()
	hint.text = "Click an enemy, a building, a bridge or a place to add it. Click again: one missile more, right click: one less."

# ---------------- list ----------------
func _draw_list() -> void:
	list.draw_rect(Rect2(Vector2.ZERO, list.size), Color(0, 0, 0, .3)); var f := func(x: float, y: float, s: String, sz: int, c: Color, w: float) -> void: list.draw_string(h.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, w, sz, c, TextServer.JUSTIFICATION_NONE)
	if P.targets.is_empty(): h.tx(Vector2(W / 2, 70), "No targets yet. Click them on the map.", 17, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, W, list)
	for r in mini(ROWS, P.targets.size() - first):
		var i := first + r; var T: Dictionary = P.targets[i]; var y := r * ROW; var n: int = got[i] if i < got.size() else 0; var c := GOOD if n >= T.n else GOLD if n > 0 else BAD
		list.draw_rect(Rect2(0, y, W, ROW - 2), Color(1, 1, 1, .05)); list.draw_circle(Vector2(18, y + 22), 11, Color(BAD, .8)); h.tx(Vector2(18, y + 27), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, list)
		f.call(X.name, y + 19, _cut(P.name_(T), 222, 15), 15, h.INK, 226.0); var need: int = P.hits(T)
		var no := "out of reach or loading" if n == 0 else "only %d ready" % n if n < T.n else ("all ready" if need == 0 else "all ready · about %d hit%s destroy it" % [need, "" if need == 1 else "s"]); f.call(X.name, y + 37, _cut(no, 222, 12), 12, c, 226.0)
		for q in [[X.less, "−"], [X.more, "+"]]: list.draw_rect(Rect2(q[0], y + 10, 24, 24), Color(1, 1, 1, .16)); h.tx(Vector2(q[0] + 12, y + 28), q[1], 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
		h.tx(Vector2(X.n + 19, y + 28), str(T.n), 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 38, list)
		list.draw_rect(Rect2(X.kind, y + 10, 160, 24), Color(1, 1, 1, .1)); f.call(X.kind + 8, y + 27, _cut(T.w if T.w != "" else "Any missile", 144, 13), 13, h.INK if T.w != "" else h.DIM, 146.0); h.tx(Vector2(X.off + 11, y + 28), "×", 20, BAD, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
	if P.targets.size() > ROWS: h.tx(Vector2(W - 8, ROW * ROWS - 6), "wheel: %d to %d of %d" % [first + 1, first + ROWS, P.targets.size()], 12, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200, list)
func _cut(s: String, w: float, sz: int) -> String:
	if h.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= w: return s
	while s.length() > 1 and h.font.get_string_size(s + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w: s = s.left(-1)
	return s + "…"
func check(c: Control, p: Vector2, on: bool) -> void: # a box that is ticked or not
	c.draw_rect(Rect2(p, Vector2(16, 16)), GOLD if on else Color(1, 1, 1, .5), on, -1.0 if on else 1.4); if on: c.draw_polyline(PackedVector2Array([p + Vector2(3.5, 8), p + Vector2(7, 12), p + Vector2(13, 4)]), Color(.1, .1, .06), 2.2, true)
func _list_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: first += 1; t = 0
	if e.button_index == MOUSE_BUTTON_WHEEL_UP: first -= 1; t = 0
	if e.button_index != MOUSE_BUTTON_LEFT: return
	var i := first + int(e.position.y / ROW); if i < 0 or i >= P.targets.size(): return
	var T: Dictionary = P.targets[i]; t = 0; _press(T, e.position.x, 5 if e.shift_pressed else 1)
func _press(T: Dictionary, x: float, k: int) -> void: # a click in the row of T
	if x >= X.off: P.targets.erase(T)
	elif x >= X.kind: P.turn_kind(T)
	elif x >= X.more: P.more(T, k)
	elif x >= X.less and x < X.less + 24: P.more(T, -k)
	elif x < X.less: vc = Vector2(T.x, T.z); _clamp()

# ---------------- map ----------------
func _at(p: Vector2) -> Vector2: return (p - vc) * MAP / span + Vector2.ONE * MAP / 2
func _world(p: Vector2) -> Vector2: return vc + (p - Vector2.ONE * MAP / 2) * span / MAP
func _clamp() -> void: vc = Map.hold(vc, span, span)
func _mark(p: Vector2) -> Dictionary: # the target whose sign is under the mouse
	for T in P.targets: if _at(Vector2(T.x, T.z)).distance_to(p) < 13: return T
	return {}
func _aimed(p: Vector2) -> Array: # [place, enemy or null, text]
	var w := _world(p); var e: Ent = g.cmd._near_world(w, func(q): return g.cmd.seen(q) and q.cls != "air", 10 * span / MAP)
	var B: Dictionary = g.bri.pick(w, 10 * span / MAP) if spans and span <= BR else {}; if e != null and not B.is_empty() and Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(w) <= B.d: B = {}
	if not B.is_empty(): var m: Vector2 = g.bri.mid(B.b); var x: Ent = g.bri.proxy(B.b, 1 - P.tm); return [m, x, g.bri.title(x) + (" (yours)" if g.bri.serves(B.b, P.tm) else "")]
	return [Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz), e, e.d.n] if e != null else [w, null, "This place"]
const BR := 160000.0 # metres: maps wider than this do not show bridges, see draw_map in bridges.gd
func _put(A: Array) -> void: # both carriageways of a bridge
	if A[1] == null or A[1].type != "bridge": P.add(A[0].x, A[0].y, A[1]); return
	for B in g.bri.pair(g.bri.of(A[1])): var m: Vector2 = g.bri.mid(B); P.add(m.x, m.y, g.bri.proxy(B, 1 - P.tm))
func click(p: Vector2, k: int) -> void: # k: 1 one missile more, -1 one less
	t = 0; var T := _mark(p); if not T.is_empty(): P.more(T, k); return
	if k < 0: return
	_put(_aimed(p)); first = 1 << 20
func _map_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		mouse = e.position; if drag.has("a") and (drag.has("on") or e.position.distance_to(drag.a) > 6): drag.on = true; vc -= e.relative * span / MAP; _clamp()
		return
	if not e is InputEventMouseButton: return
	mouse = e.position
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE: drag = {a = e.position}
			MOUSE_BUTTON_RIGHT: click(e.position, -1)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN: var w := _world(e.position); var n: float = g.sat.zoom(span, e.button_index == MOUSE_BUTTON_WHEEL_UP, Map.full); vc = w + (vc - w) * n / span; span = n; _clamp()
		return
	var D := drag; drag = {}
	if e.button_index == MOUSE_BUTTON_LEFT and D.has("a") and not D.has("on"): click(e.position, 1)
func _draw_map() -> void:
	var r := Rect2(0, 0, MAP, MAP); h.draw_map(map, r, vc.x, vc.y, span, true); var k := MAP / span
	for u in S:
		if not u.alive: continue
		var a := _at(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); map.draw_arc(a, 7, 0, TAU, 16, GOLD, 1.8, true)
		if S.size() <= 6: for i in u.w.size(): if P.fits(u, i) and u.w[i].rng * k < MAP * 2: map.draw_arc(a, u.w[i].rng * k, 0, TAU, 96, Color(GOLD, .35), 1.2, true)
	for i in P.targets.size():
		var T: Dictionary = P.targets[i]; var p := _at(Vector2(T.x, T.z)); var n: int = got[i] if i < got.size() else 0; var c := GOOD if n >= T.n else GOLD if n > 0 else BAD
		map.draw_circle(p, 12, Color(.5, .08, .05, .85)); map.draw_arc(p, 12, 0, TAU, 28, c, 2.2, true); h.tx(p + Vector2(0, 5), str(T.n), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, map); h.tx(p + Vector2(0, -17), str(i + 1), 12, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	for j in P.jobs: var a := _at(Vector2(j.u.pos.x + Map.ox, j.u.pos.z + Map.oz)); map.draw_line(a, _at(Vector2(j.T.x, j.T.z)), Color(BAD, .5), 1.2, true)
	if mouse != Vector2.INF and not drag.has("on"):
		var T := _mark(mouse); var A := _aimed(mouse); var q := _at(A[0]) if T.is_empty() else _at(Vector2(T.x, T.z)); map.draw_arc(q, 15, 0, TAU, 28, Color.WHITE, 1.8, true)
		h.tx(Vector2(clampf(q.x, 150, MAP - 150), q.y - 22 if q.y > 44 else q.y + 36), A[2] if T.is_empty() else "%s: %d %s" % [P.name_(T), T.n, _word()], 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 320, map)
	h.tx(Vector2(10, MAP - 10), "%s wide · wheel zoom · drag to move" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map)
