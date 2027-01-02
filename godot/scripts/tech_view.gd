extends RefCounted
# The research window (key U): one page for each kind of equipment, the projects as cards in a tree. A line leads from what is needed
# to what it opens; what comes from another page is written on the card. The rules are in tech.gd. New project: a place in PAGES, or it cannot be seen (--test=tree).
const W := 300.0; const H := 62.0; const GX := 54.0; const GY := 5.0; const ROWS := 9
const PAGES := { # project: column, row. Needs stand to the left, or two rows above
	"Ground": {snip1 = [0, 0], snip2 = [2, 0], inf1 = [0, 1], inf2 = [1, 1], scout1 = [0, 2], scout2 = [2, 2], tank1 = [0, 3], tank2 = [1, 3], aa1 = [0, 4], aa2 = [1, 4], hmv1 = [0, 5], hmv2 = [1, 5], apc2 = [2, 5], spg1 = [1, 6], mlrs1 = [2, 6], mlrs2 = [3, 6], spg2 = [2, 7]},
	"Air": {uh601 = [0, 3], heli1 = [1, 0], heli2 = [2, 0], uh602 = [1, 1], ch472 = [2, 1], cargo1 = [1, 2], cargo2 = [2, 2], cas1 = [1, 3], cas2 = [2, 3], jet1 = [1, 5], jet2 = [2, 4], bomber1 = [2, 5], lfgt2 = [2, 6], awacs2 = [2, 7], aew2 = [2, 8], bomber2 = [3, 0], sbomb2 = [3, 4], hfgt2 = [3, 5], f182 = [3, 3], f222 = [3, 7], sr712 = [3, 8], mc1302 = [3, 2]},
	"Sea": {lcu1 = [0, 0], lcu2 = [1, 0], rboat1 = [0, 2], rboat2 = [1, 2], usv2 = [1, 3], ship1 = [0, 5], ship2 = [1, 5], cv2 = [2, 5]},
	"Drones": {quad = [0, 3], lite = [1, 0], uav2 = [1, 1], uavl2 = [2, 1], fpv2 = [1, 3], fiber = [2, 2], hunter = [2, 3], kam2 = [2, 4], kamj2 = [3, 4], jam2 = [1, 6], dradar2 = [2, 6]},
	"Defences": {gun1 = [0, 0], msl1 = [1, 0], rad2 = [2, 0], msl2 = [2, 2], gun2 = [1, 2], bat2 = [2, 4], abm2 = [3, 4], bat3 = [3, 5], rwy2 = [2, 6], gun3 = [3, 6], wat1 = [0, 3], pad1 = [0, 2], atg1 = [0, 4], atn1 = [0, 5], mor1 = [0, 6], rkp1 = [1, 6], dep1 = [1, 3], jms2 = [1, 4], rds2 = [1, 5]},
	"Strikes": {rkt = [0, 0], sat = [1, 0], x = [2, 0], v = [0, 2], crz2 = [0, 3], sil1 = [1, 3], gsh2 = [0, 5], land2 = [0, 6], big2 = [0, 7]}}
const LOOK := {done = [Color(.1, .17, .11), Color(.45, .72, .45, .55)], run = [Color(.24, .22, .13), Color(.84, .78, .56, .95)], line = [Color(.17, .16, .11), Color(.84, .78, .56, .5)], open = [Color(.13, .165, .14), Color(1, 1, 1, .3)], shut = [Color(.065, .085, .07), Color(1, 1, 1, .09)]}
var h; var g; var box: PanelContainer; var page := "Ground"; var tb := {}; var lab := {}; var bar := {}; var tabs := {}; var area: Control; var style := {}; var over := ""; var head: Label; var foot: Label; var auto_b: Button; var close_b: Button

func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Research"); var solid: StyleBoxFlat = h._sb(Color(.035, .05, .04), 12, 24); box.add_theme_stylebox_override("panel", solid)
	var v: VBoxContainer = box.get_child(0); v.add_theme_constant_override("separation", 8); var top := HBoxContainer.new(); top.add_theme_constant_override("separation", 10); var name_: Label = v.get_child(0); v.remove_child(name_); name_.add_theme_font_size_override("font_size", 30); v.add_child(top); top.add_child(name_)
	head = h._lab("", 16, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(head)
	auto_b = h._btn("Choose for me", func(): g.tech.auto[0] = not g.tech.auto[0]; g.hq.ask("tech_auto", [g.tech.auto[0]]); h.tech_t = 0); auto_b.toggle_mode = true; top.add_child(auto_b); close_b = h._btn("", h.toggle_tech, true); top.add_child(close_b)
	h.country(v, func(): h.tech_t = 0)
	var row := HBoxContainer.new(); v.add_child(row); var grp := ButtonGroup.new()
	for p in PAGES: var b: Button = h._btn(p, func(): go(p)); b.toggle_mode = true; b.button_group = grp; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b); tabs[p] = b
	for k in LOOK: for hot in [false, true]: var s: StyleBoxFlat = h._sb(LOOK[k][0].lightened(.1) if hot else LOOK[k][0], 7, 0); s.border_color = LOOK[k][1]; s.set_border_width_all(2 if k == "run" else 1); style[k + ("+" if hot else "")] = s
	area = Control.new(); area.custom_minimum_size = Vector2(4 * W + 3 * GX, ROWS * (H + GY) - GY); area.draw.connect(_draw); v.add_child(area)
	for p in PAGES: for id in PAGES[p]: _card(p, id)
	foot = h._lab("", 14); foot.custom_minimum_size = Vector2(area.custom_minimum_size.x, 44); foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(foot); keys_changed()
func keys_changed() -> void: close_b.text = g.opt.t("Close  {U}") if g.opt else "Close"
func _at(p: String, id: String) -> Vector2: var q: Array = PAGES[p][id]; return Vector2(q[0] * (W + GX), q[1] * (H + GY))
func _card(p: String, id: String) -> void: # the name and what kind of thing it is, below it numbers, below that what another page has to give first
	if not g.tech.TREE.has(id): return
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.position = _at(p, id); b.size = Vector2(W, H); b.clip_contents = true; b.pressed.connect(func(): g.tech.toggle(id); h.tech_t = 0); b.mouse_entered.connect(func(): over = id; area.queue_redraw()); b.mouse_exited.connect(func(): if over == id: over = ""; area.queue_redraw())
	area.add_child(b); tb[id] = b; b.visible = p == page; var v := VBoxContainer.new(); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", -5); b.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 10; v.offset_right = -10
	var r := HBoxContainer.new(); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(r); var L := [h._lab("", 16, h.INK), h._lab(kind(id), 13), h._lab("", 13), h._lab("", 12, Color(.9, .74, .5))]; r.add_child(L[0]); r.add_child(L[1]); v.add_child(L[2]); v.add_child(L[3]); L[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in [0, 2, 3]: L[i].clip_text = true; L[i].text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var c := ColorRect.new(); c.color = h.KH; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c); c.position = Vector2(0, H - 4); c.size = Vector2(0, 4); bar[id] = c; lab[id] = L
const KIND := {inf = "Infantry", hmv = "Truck", aa = "Air defence", tank = "Tank", spg = "Howitzer", mlrs = "Rocket launcher", apc = "Troop carrier", snip = "Sniper", scout = "Scouts", uh60 = "Transport heli", ch47 = "Heavy transport", f22 = "Stealth fighter", f18 = "Navy fighter", sr71 = "Spy plane", mc130 = "MOAB carrier", heli = "Attack heli", jet = "Fighter", bomber = "Bomber", cas = "Attack plane", lfgt = "Light fighter", hfgt = "Heavy fighter", sbomb = "Fast bomber", cargo = "Transport plane", awacs = "Radar aircraft", aew = "Small radar aircraft", ship = "Destroyer", cv = "Carrier", lcu = "Landing craft", rboat = "River boat", usv = "Sea drone"}
func kind(id: String) -> String: return "+%d a base" % g.tech.MORE[id][1] if g.tech.MORE.has(id) else KIND.get(id.left(-1), "") + (", old" if id.ends_with("1") and KIND.has(id.left(-1)) else "")
func page_of(id: String) -> String:
	for p in PAGES: if PAGES[p].has(id): return p
	return ""
func go(p: String) -> void:
	page = p; over = ""; for q in PAGES: for id in PAGES[q]: if tb.has(id): tb[id].visible = q == p
	refresh()
func toggle() -> void: # opens on the page where something is going on
	box.visible = not box.visible; if not box.visible: return
	var T = g.tech; var A: Array = T.active(0); var id: String = A[0] if not A.is_empty() else T.next(0); if id != "": page = page_of(T.ident(id))
	h._pickers(); go(page); box.move_to_front(); h.fit(box)

# ---------------- what it shows ----------------
func refresh() -> void:
	var T = g.tech; auto_b.set_pressed_no_signal(T.auto[0]); for p in tabs: tabs[p].set_pressed_no_signal(p == page)
	head.text = "Supply %d of %d, +%.1f per second   ·   unit limit %d of %d%s" % [g.sup[0], T.storage(), T.income(0), T.limit(0), g.S.size, "" if T.air_max(0) > 999 else "   ·   combat aircraft: %d, more with modern ones" % T.air_max(0)]
	var A: Array = T.active(0); var first: String = T.next(0); var free: int = T.slots(0) - T.run[0].size(); var Q: Array = T.queue[0]
	var cnt := func(L: Array, f: String) -> int: return L.filter(func(p): return T.land(p) == f).size()
	for r in h.pickers: for b in r.get_children(): if box.is_ancestor_of(b): var f: String = b.get_meta("f"); b.text = "%s · %d of %d done%s" % [g.FAC[f].n, cnt.call(T.done[0].keys(), f), cnt.call(T.all(0), f), " · %d running" % cnt.call(A, f) if cnt.call(A, f) > 0 else ""]
	for p in PAGES: var K: Array = PAGES[p].keys().filter(func(id): return not T.foreign(id, g.fac(0))).map(func(id): return T.key(0, id)); tabs[p].text = "%s  %d/%d%s" % [p, K.filter(func(q): return T.done[0].has(q)).size(), K.size(), "  ·  running" if K.any(func(q): return A.has(q)) else ""]
	for ty in PAGES[page]:
		tb[ty].visible = not T.foreign(ty, g.fac(0)); if not tb[ty].visible: continue
		var id: String = T.key(0, ty); var i := Q.find(id); var L: Array = lab[ty]; var s: String; var st: String; var far := ""; var c: Color = h.INK; var sd: Dictionary = T.unit_of(ty); var miss: Array = T.needs(0, id).filter(func(r): return not T.done[0].has(r)); tb[ty].disabled = T.done[0].has(id)
		if tb[ty].disabled: s = "ready"; st = "done"; c = Color(.66, .9, .64)
		elif T.run[0].has(id): st = "run" if A.has(id) else "line"; c = h.KH; s = "%d%%, %s left" % [T.progress(0, id) * 100, h._mins(T.run[0][id])] if A.has(id) else "%d%%, waits for a research centre" % (T.progress(0, id) * 100)
		else:
			s = "%d supply, %s" % [T.cost(id), h._mins(T.TREE[ty][1])]; st = "line" if i >= 0 else "open" if miss.is_empty() else "shut"
			if i >= 0: s = "waiting for %d supply" % T.cost(id) if id == first and free > 0 else "no. %d in line · %s" % [i + 1, s]; c = h.KH
			elif not miss.is_empty(): c = h.DIM
			var O := miss.filter(func(r): return page_of(T.ident(r)) != page); if not O.is_empty(): far = "needs " + ", ".join(O.map(func(r): return "%s (%s)" % [T.title(0, r, T.STRIKES.has(id)), page_of(T.ident(r))]))
		if not sd.is_empty(): s = "%s · %s" % [h.army.speed(sd)[0], s]
		L[0].text = T.title(0, id, false); L[2].text = s; L[3].text = far; L[3].visible = far != ""; bar[ty].size.x = W * T.progress(0, id)
		if tb[ty].get_meta("st", "") != st: tb[ty].set_meta("st", st); L[0].add_theme_color_override("font_color", c); L[2].add_theme_color_override("font_color", c if st != "open" else h.DIM); for q in ["normal", "disabled", "pressed", "hover"]: tb[ty].add_theme_stylebox_override(q, style[st + ("+" if q == "hover" else "")])
		tb[ty].tooltip_text = _tip(ty, id, sd)
	foot.text = _foot(A, first, Q); area.queue_redraw()
func _tip(ty: String, id: String, sd: Dictionary) -> String:
	var T = g.tech; var s: String = T.title(0, id, false) + "\n"; if not sd.is_empty(): s += "%s\n%s\n" % [sd.role, h.army.speed(sd)[1]]
	if T.MORE.has(ty): s += "%d more of them at every base, for all your bases\n" % T.MORE[ty][1]
	if ty == "rwy2": s += "Build it at an airbase, in the defences window. Planes land on it, and the base takes half as many defences again\n"
	s += T.compare(ty); if T.done[0].has(id) or T.queue[0].has(id): return s
	var C: Array = T._chain(0, id, []); C.pop_back(); if C.is_empty(): return s
	return s + "\nNeeds first: %s. Together %d supply" % [", ".join(C.map(func(p): return T.title(0, p, T.STRIKES.has(id)))), C.reduce(func(n, p): return n + T.cost(p), T.cost(id))]
func _foot(A: Array, first: String, Q: Array) -> String:
	var T = g.tech; var most: int = 1 + g.fort.items().lab.most; var all: int = g.fort.labs(0, true); var P: Array = T.run[0].keys().filter(func(p): return not A.has(p)); var N := Q.filter(func(p): return not T.run[0].has(p))
	var a: String = "Running: " + ("   ·   ".join(A.map(func(p): return "%s %d%%" % [T.title(0, p), T.progress(0, p) * 100]) + P.map(func(p): return T.title(0, p) + " waits")) if not T.run[0].is_empty() else "nothing" if first == "" else "nothing yet, %s waits for %d supply" % [T.title(0, first), T.cost(first)])
	if not N.is_empty(): a += "      In line: " + ", ".join(N.slice(0, 5).map(func(p): return T.title(0, p))) + (" and %d more" % (N.size() - 5) if N.size() > 5 else "")
	return a + "\nProjects at once: %d of %d. %s   Click a project to queue it, with everything it needs. Click again to take it out." % [T.slots(0), most, "" if T.slots(0) == most else "Repair your research centre to continue the others." if g.fort.labs(0) < all and g.fort.jobs.all(func(j): return j.t != 0 or j.ty != "lab") else "A research centre is being built." if g.fort.labs(0) < all else g.opt.t("For one more, build a research centre at a base ({L}).")]

# ---------------- the lines ----------------
func lines(p: String) -> Array: # [from, to] on this page, without those that a longer way shows already
	var R := []; var TR: Dictionary = g.tech.TREE; var deep := func(me: Callable, id: String, r: String) -> bool: return TR[id][2].any(func(q): return q == r or me.call(me, q, r))
	for id in PAGES[p]:
		for r in TR[id][2]: if PAGES[p].has(r) and not TR[id][2].any(func(q): return q != r and PAGES[p].has(q) and deep.call(deep, q, r)): R.append([r, id])
	return R
func _wanted() -> Dictionary: # the project under the mouse and all it needs
	var S := {}; var L := [over] if over != "" else []
	while not L.is_empty(): var id: String = L.pop_back(); S[id] = 1; L.append_array(g.tech.TREE[id][2])
	return S
func _draw() -> void:
	var T = g.tech; var S := _wanted(); var E := lines(page); E.sort_custom(func(a, b): return int(S.has(a[1])) < int(S.has(b[1]))) # the marked ones last, on top
	for q in E:
		if T.foreign(q[0], g.fac(0)) or T.foreign(q[1], g.fac(0)): continue
		var on: bool = S.has(q[1]); var a := _at(page, q[0]); var b := _at(page, q[1]); var P: PackedVector2Array; var w := 3.0 if on else 2.0
		var c: Color = h.INK if on else Color(.45, .72, .45) if T.done[0].has(T.key(0, q[0])) else Color(.84, .78, .56, .8) if T.queue[0].has(T.key(0, q[0])) else Color(.42, .47, .43)
		if a.x == b.x: P = [a + Vector2(W / 2, H), b + Vector2(W / 2, -3)]
		else: var x := b.x - GX / 2; P = [a + Vector2(W, H / 2), Vector2(x, a.y + H / 2), Vector2(x, b.y + H / 2), b + Vector2(-3, H / 2)]
		var e := P[-1]; var d := (e - P[-2]).normalized(); var n := d.orthogonal() * 6; area.draw_polyline(P, c, w); area.draw_colored_polygon([e + d * 3, e - d * 7 + n, e - d * 7 - n], c)
