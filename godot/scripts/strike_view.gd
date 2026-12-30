extends "res://scripts/plan_view.gd"
# The window for strike plans (key F6, rules in strike.gd): on the left the planes with their loadout, on the right the map where the targets are marked.
# Strikes on their way have a button at the top each and can be called off there.
const RN := 5; const WIDE := 60000.0 # targets shown at once; metres: on a map wider than this a click on an enemy base takes all its buildings
const SX := {name = 38.0, less = 392.0, n = 416.0, more = 454.0, off = 532.0}
var tabs: HBoxContainer; var rows: Array = []; var plus_s: Button; var plus_e: Button; var base_b: Button; var shown := []; var sig := ""
func setup(hud) -> void:
	h = hud; g = h.g; P = g.stk; box = h._box("Strike plan"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new(); v.add_child(top); head = h._lab("Strike plan", 26, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head)
	still_b = h._btn("", func(): g.net.toggle(); t = 0); still_b.toggle_mode = true; top.add_child(still_b); close_b = h._btn("", close, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	var l := VBoxContainer.new(); l.custom_minimum_size.x = W; l.add_theme_constant_override("separation", 6); row.add_child(l)
	tabs = HBoxContainer.new(); l.add_child(tabs)
	info = h._lab("", 15, h.INK); info.custom_minimum_size = Vector2(W, 66); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.add_child(info)
	for i in P.WINGS: rows.append(_row(l, i))
	var a := HBoxContainer.new(); l.add_child(a); plus_s = _small(a, "+ Strike planes", func(): P.add_wing(false); sig = ""; t = 0); plus_e = _small(a, "+ Escorts", func(): P.add_wing(true); sig = ""; t = 0); base_b = _small(a, "", _base); base_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; base_b.clip_text = true
	base_b.tooltip_text = "Where the planes start. Press for the next airbase or carrier"
	list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W, ROW * RN); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); l.add_child(list)
	var b2 := HBoxContainer.new(); l.add_child(b2); go = h._btn("Start the strike", _go, true); go.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b2.add_child(go); none = h._btn("Clear targets", func(): P.draft.targets.clear(); t = 0); b2.add_child(none)
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 7); row.add_child(r)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); r.add_child(map)
	hint = h._lab("", 15, h.INK); hint.custom_minimum_size = Vector2(MAP, 24); hint.clip_text = true; r.add_child(hint)
func _small(par: Control, s: String, f: Callable) -> Button: var b: Button = h._btn(s, f); b.add_theme_font_size_override("font_size", 14); par.add_child(b); return b
func _pick(par: Control, w: float, f: Callable) -> OptionButton:
	var b := OptionButton.new(); b.fit_to_longest_item = false; b.focus_mode = Control.FOCUS_NONE; b.clip_text = true; b.custom_minimum_size.x = w; b.add_theme_font_size_override("font_size", 14); par.add_child(b); b.item_selected.connect(f)
	for q in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(q, h._sb(Color(1, 1, 1, .2 if q in ["hover", "pressed"] else .08), 7, 9))
	return b
func _row(par: Control, i: int) -> Dictionary: # one kind of plane: how many, which, with what, and what for
	var q := HBoxContainer.new(); q.custom_minimum_size.y = 38; q.add_theme_constant_override("separation", 5); par.add_child(q); var R := {box = q, types = [], kits = []}
	R.less = _small(q, "−", _count.bind(i, -1)); R.num = h._lab("", 17, h.INK); R.num.custom_minimum_size.x = 24; R.num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; q.add_child(R.num); R.more = _small(q, "+", _count.bind(i, 1))
	R.ty = _pick(q, 186, func(k): var w: Dictionary = P.draft.wings[i]; w.ty = R.types[k]; w.kit = P.best_kit(w.ty, w.esc); sig = ""; t = 0)
	R.kit = _pick(q, 132, func(k): P.draft.wings[i].kit = R.kits[k]; sig = ""; t = 0)
	R.job = h._lab("", 14, h.KH); R.job.custom_minimum_size.x = 58; q.add_child(R.job); R.off = _small(q, "×", func(): P.draft.wings.remove_at(i); sig = ""; t = 0); return R
func _count(i: int, k: int) -> void: var w: Dictionary = P.draft.wings[i]; w.n = clampi(w.n + k, 1, P.EACH); t = 0
func _base() -> void: var L: Array = [""] + P.bases(); P.draft.base = L[(L.find(P.draft.base) + 1) % L.size()]; t = 0
func _go() -> void:
	if P.cur.no > 0: P.halt(P.cur.no)
	else: P.begin()
	first = 0; sig = ""; t = 0
func _show(M: Dictionary) -> void: P.cur = M; first = 0; sig = ""; t = 0
func _key() -> String: return "{F6}"
func _word() -> String: return "bombs"
func open() -> void:
	if g.state == "play": h.msg("Strikes are planned in Commander mode", P.BAD); return
	if g.state != "cmd": return
	P.usual(); if P.draft.wings.is_empty() and P.runs.is_empty(): h.msg("You have no combat planes yet" + (g.opt.t(". Research them first, {U}") if g.tech.on() else ""), P.BAD); return
	for q in [h.army, h.plan, h.raid, h.flights, h.evts]: q.close()
	if h.tech_box.visible: h.toggle_tech()
	if h.fort.box.visible: h.fort.toggle()
	from = g.state; drag = {}; first = 0; shown = []; sig = ""; if span <= 0: _all()
	close_b.text = g.opt.t("Close  " + _key()); box.show(); _refresh(); box.move_to_front(); h.fit(box)
func _all() -> void: vc = Map.mid; span = Map.full; _clamp()

# ---------------- what it shows ----------------
func _refresh() -> void:
	var M: Dictionary = P.cur; var plan: bool = M.no == 0; if plan: P.usual()
	var K: Array = [M.no] + P.runs.map(func(q): return q.no)
	if K != shown:
		shown = K; for c in tabs.get_children(): c.queue_free()
		for q in [P.draft] + P.runs: var b := _small(tabs, "New plan" if q.no == 0 else P.name(q), _show.bind(q)); b.toggle_mode = true; b.set_pressed_no_signal(is_same(q, M))
	_wings(M, plan); var no := ""
	if plan: no = _plan_text(M)
	else: info.add_theme_color_override("font_color", h.INK); info.text = "%s\n%d planes, %d escorts still with it." % [P.state(M), M.crew.size(), M.crew.filter(func(u): return P.esc(M, u)).size()]
	plus_s.disabled = not plan or M.wings.size() >= P.WINGS; plus_e.disabled = plus_s.disabled; base_b.disabled = not plan; var pl: Dictionary = P.place(M, M.wings[0].ty) if not M.wings.is_empty() else {}
	base_b.text = "From %s" % pl.get("n", "–") + (" (nearest)" if M.base == "" and not pl.is_empty() else "")
	still_b.text = "Continue battle" if g.still else "Pause battle"; still_b.set_pressed_no_signal(g.still)
	go.text = "Start the strike" if plan else "They fly home already" if M.st == "home" else "Call it off, fly home"; go.disabled = no != "" if plan else M.st == "home"; none.disabled = not plan or M.targets.is_empty()
	first = clampi(first, 0, maxi(0, M.targets.size() - RN)); list.queue_redraw()
	hint.text = "Click an enemy base, building, ship or vehicle. Again: one bomb more, right click: one less." if not _danger(M) else "Red circles: enemy air defence. Planes that must go in there will be shot at."
func _danger(M: Dictionary) -> bool: return M.targets.any(func(T): return g.awy.danger(P.tm).any(func(q): return Vector2(q[0], q[1]).distance_to(Vector2(T.x, T.z)) < q[2]))
func _plan_text(M: Dictionary) -> String: # writes what it takes; returns why it cannot start
	var no: String = P.problem(); var A: Dictionary = P.crew(M); var c: int = P.cost(A.make); var want := 0; for T in M.targets: want += T.n
	var have: int = P.load_(M); var secs := 0.0; for q in A.make: secs = maxf(secs, 0.0 if g.ros.instant(q[0]) else g.yard.TIME.get(q[0], 30.0))
	var s := "%d planes stand ready, %d will be built%s%s." % [A.use.size(), A.make.size(), " for %d of your %d supply" % [c, int(g.sup[P.tm])] if g.tr.use_supply() and not A.make.is_empty() else "", ", ready in about %d s" % ceili(secs) if secs > 0 else ""]
	s += "\nThey carry %d bombs with the reload, the targets need %d%s." % [have, want, "" if want <= have else ": add planes or take targets out"]
	info.text = s + ("\n" + no if no != "" else ""); info.add_theme_color_override("font_color", h.INK if no == "" and want <= have else P.BAD if not M.targets.is_empty() else h.INK); return no
func _wings(M: Dictionary, plan: bool) -> void:
	var now := str([M.no, M.wings.map(func(w): return [w.ty, w.kit, w.esc]), P.types(false)]); var fresh := now != sig; sig = now
	for i in rows.size():
		var R: Dictionary = rows[i]; R.box.modulate.a = 1.0 if i < M.wings.size() else 0.0; var on: bool = plan and i < M.wings.size() # an empty row keeps its place, so nothing jumps
		for k in ["less", "more", "ty", "kit", "off"]: R[k].disabled = not on; R[k].mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE
		if i >= M.wings.size(): continue
		var w: Dictionary = M.wings[i]; R.num.text = str(w.n); R.less.disabled = not on or w.n <= 1; R.more.disabled = not on or w.n >= P.EACH; if not fresh: continue
		R.job.text = "escort" if w.esc else "strike"; R.types = P.types(w.esc); if not R.types.has(w.ty): R.types = [w.ty] + R.types
		R.ty.clear(); for ty in R.types: R.ty.add_item(g.udef(P.tm, ty).n)
		R.ty.selected = R.types.find(w.ty); R.ty.tooltip_text = g.udef(P.tm, w.ty).n; R.kits = P.kits(w.ty); if not R.kits.has(w.kit): R.kits = [w.kit] + R.kits
		R.kit.clear(); for k in R.kits: R.kit.add_item(g.ld.title(k)); R.kit.set_item_tooltip(R.kit.item_count - 1, g.ld.text(w.ty, k))
		R.kit.selected = R.kits.find(w.kit); R.kit.tooltip_text = g.ld.text(w.ty, w.kit)

# ---------------- targets ----------------
func _left() -> int: return P.load_(P.cur) # bombs to share out, from the top of the list
func _draw_list() -> void:
	list.draw_rect(Rect2(Vector2.ZERO, list.size), Color(0, 0, 0, .3)); var f := func(x: float, y: float, s: String, sz: int, c: Color, w: float) -> void: list.draw_string(h.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, w, sz, c, TextServer.JUSTIFICATION_NONE)
	var M: Dictionary = P.cur; var plan: bool = M.no == 0; if M.targets.is_empty(): h.tx(Vector2(W / 2, 70), "No targets yet. Click them on the map.", 17, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, W, list)
	var have := _left(); for i in mini(first, M.targets.size()): have -= M.targets[i].n
	for r in mini(RN, M.targets.size() - first):
		var i := first + r; var T: Dictionary = M.targets[i]; var y := r * ROW; var gone: bool = not T.e.alive; var n := clampi(have, 0, T.n); have -= T.n
		list.draw_rect(Rect2(0, y, W, ROW - 2), Color(1, 1, 1, .05)); list.draw_circle(Vector2(18, y + 22), 11, Color(.4, .4, .4, .8) if gone else Color(BAD, .8)); h.tx(Vector2(18, y + 27), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, list)
		f.call(SX.name, y + 19, _cut(P.name_(T), 340, 15), 15, h.INK, 344.0); var need: int = P.hits(T.e) if plan else 0
		var s := "destroyed" if gone else "%d of %d bombs dropped" % [T.sent, T.n] if not plan else "not enough bombs on board" if n == 0 else "only %d bombs left for it" % n if n < T.n else "about %d hit%s destroy it" % [need, "" if need == 1 else "s"]
		f.call(SX.name, y + 37, _cut(s, 340, 12), 12, GOOD if gone or not plan or n >= T.n else GOLD if n > 0 else BAD, 344.0); h.tx(Vector2(SX.n + 19, y + 28), str(T.n), 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 38, list)
		if not plan: continue
		for q in [[SX.less, "−"], [SX.more, "+"]]: list.draw_rect(Rect2(q[0], y + 10, 24, 24), Color(1, 1, 1, .16)); h.tx(Vector2(q[0] + 12, y + 28), q[1], 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
		h.tx(Vector2(SX.off + 11, y + 28), "×", 20, BAD, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
	if M.targets.size() > RN: h.tx(Vector2(W - 8, ROW * RN - 6), "wheel: %d to %d of %d" % [first + 1, first + RN, M.targets.size()], 12, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200, list)
func _press(T: Dictionary, x: float, k: int) -> void: # a click in the row of T
	if x < SX.less: vc = Vector2(T.x, T.z); _clamp(); return
	if P.cur.no > 0: return
	if x >= SX.off: P.draft.targets.erase(T)
	elif x >= SX.more and x < SX.more + 24: P.more(T, k)
	elif x < SX.less + 24: P.more(T, -k)
func _site(p: Vector2) -> Dictionary: # the enemy base under the mouse, on a map that shows much of the country
	if span > WIDE: for s in g.sites[1]: if _at(Vector2(s.x, s.z)).distance_to(p) < 14 and s.structs.any(_whole): return s
	return {}
func _whole(e: Ent) -> bool: return e.alive and not e.aux
func click(p: Vector2, k: int) -> void:
	t = 0; if P.cur.no > 0: h.msg("%s is on its way. Press New plan for another one" % P.name(P.cur)); return
	var s := _site(p)
	if not s.is_empty():
		for e in s.structs:
			if not _whole(e): continue
			if k > 0: if not P.draft.targets.any(func(T): return T.e == e): P.add(e.pos.x + Map.ox, e.pos.z + Map.oz, e)
			if k < 0: P.draft.targets = P.draft.targets.filter(func(T): return T.e != e)
		first = 1 << 20; return
	var T := _mark(p); if not T.is_empty(): P.more(T, k); return
	if k < 0: return
	var A := _aimed(p); if A[1] == null: h.msg("Nothing your side knows of is there. Click an enemy base, building, ship or vehicle"); return
	P.add(A[0].x, A[0].y, A[1]); first = 1 << 20
func _draw_map() -> void:
	var r := Rect2(0, 0, MAP, MAP); h.draw_map(map, r, vc.x, vc.y, span, true)
	for q in g.awy.danger(P.tm): map.draw_circle(_at(Vector2(q[0], q[1])), q[2] * MAP / span, Color(BAD, .1)); map.draw_arc(_at(Vector2(q[0], q[1])), q[2] * MAP / span, 0, TAU, 96, Color(BAD, .6), 1.4, true) # air defence we know about
	for M in P.runs + ([P.cur] if P.cur.no == 0 else []):
		var here: bool = is_same(M, P.cur); var c := Vector2.INF
		for u in M.crew: if u.alive: map.draw_arc(_at(P._w2(u)), 7, 0, TAU, 16, Color(GOOD if P.esc(M, u) else GOLD, 1.0 if here else .4), 1.8, true)
		if M.no > 0: var v: Ent = P.lead(M); if v != null: c = P._w2(v)
		if c == Vector2.INF and not M.wings.is_empty(): var b: Dictionary = P.place(M, M.wings[0].ty); if not b.is_empty(): c = Vector2(b.x, b.z)
		if c != Vector2.INF and not M.targets.is_empty() and M.st != "home": map.draw_dashed_line(_at(c), _at(P.centre(M)), Color(GOLD, .8 if here else .3), 2.0, 8.0)
	for i in P.cur.targets.size():
		var T: Dictionary = P.cur.targets[i]; var p := _at(Vector2(T.x, T.z)); map.draw_circle(p, 12, Color(.5, .08, .05, .85) if T.e.alive else Color(.3, .3, .3, .85)); map.draw_arc(p, 12, 0, TAU, 28, GOLD, 2.2, true); h.tx(p + Vector2(0, 5), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	if mouse != Vector2.INF and not drag.has("on") and P.cur.no == 0:
		var s := _site(mouse); var T := _mark(mouse); var A := _aimed(mouse); var q := _at(Vector2(s.x, s.z)) if not s.is_empty() else _at(Vector2(T.x, T.z)) if not T.is_empty() else _at(A[0])
		var tx: String = "%s: all buildings" % s.n if not s.is_empty() else "%s: %d bombs" % [P.name_(T), T.n] if not T.is_empty() else A[2] if A[1] != null else ""
		if tx != "": map.draw_arc(q, 15, 0, TAU, 28, Color.WHITE, 1.8, true); h.tx(Vector2(clampf(q.x, 150, MAP - 150), q.y - 22 if q.y > 44 else q.y + 36), tx, 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 320, map)
	h.tx(Vector2(10, MAP - 10), "%s wide · wheel zoom · drag to move" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map)
