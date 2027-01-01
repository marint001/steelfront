extends "res://scripts/plan_view.gd"
# The window for flight plans (key F5, rules in flights.gd): click flags and own bases on the map in the order the helicopters fly there.
# Above the stops is the list of the helicopters: a click there or on the map says which ones fly.
# Flights on their way have a button at the top each; their list can still be changed.
const RN := 4; const WN := 4; const WROW := 38.0 # stops and helicopters shown at once; height of a helicopter in the list
const FX := {name = 38.0, eta = 398.0, up = 500.0, off = 532.0, turn = 284.0}
var tabs: HBoxContainer; var less: Button; var plus: Button; var num: Label; var esc_b: Button; var guard_b: Button; var home_b: Button; var full_b: Button; var shown := []; var times := []
var who: Control; var near_b: Button; var fl: Array = []; var wf := 0; var over: Ent = null # the helicopters in the list, the first one shown, the one under the mouse
func setup(hud) -> void:
	h = hud; g = h.g; P = g.flt; box = h._box("Flight plan"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new(); v.add_child(top); head = h._lab("Flight plan", 26, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head)
	still_b = h._btn("", func(): g.net.toggle(); t = 0); still_b.toggle_mode = true; top.add_child(still_b); close_b = h._btn("", close, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	var l := VBoxContainer.new(); l.custom_minimum_size.x = W; l.add_theme_constant_override("separation", 8); row.add_child(l)
	tabs = HBoxContainer.new(); l.add_child(tabs)
	info = h._lab("", 15, h.INK); info.custom_minimum_size = Vector2(W, 66); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.add_child(info)
	var a := HBoxContainer.new(); l.add_child(a); less = h._btn("−", func(): _count(-1)); a.add_child(less); num = h._lab("", 15, h.INK); num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; num.size_flags_horizontal = Control.SIZE_EXPAND_FILL; a.add_child(num); plus = h._btn("+", func(): _count(1)); a.add_child(plus)
	near_b = h._btn("Take the nearest", func(): P.nearest(); t = 0); near_b.add_theme_font_size_override("font_size", 14); near_b.tooltip_text = "The game chooses again: those that get to the first stop first"; a.add_child(near_b)
	esc_b = h._btn("", func(): P.cur.esc = _turn(P.ESC, P.cur.esc); t = 0); esc_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; esc_b.add_theme_font_size_override("font_size", 14); esc_b.tooltip_text = "Attack helicopters that are free fly along and fight what comes near"; a.add_child(esc_b)
	who = Control.new(); who.clip_contents = true; who.custom_minimum_size = Vector2(W, WROW * WN); who.draw.connect(_draw_who); who.gui_input.connect(_who_input); who.mouse_exited.connect(func(): over = null; who.queue_redraw()); l.add_child(who)
	list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W, ROW * RN); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); l.add_child(list)
	var b := HBoxContainer.new(); l.add_child(b); guard_b = h._btn("", func(): P.cur.guard = _turn(P.GUARD, P.cur.guard); P.changed(); t = 0); home_b = h._btn("", func(): P.cur.home = not P.cur.home; P.changed(); t = 0)
	for q in [guard_b, home_b]: q.size_flags_horizontal = Control.SIZE_EXPAND_FILL; q.add_theme_font_size_override("font_size", 14); b.add_child(q)
	guard_b.tooltip_text = "So many soldiers stay at every flag, the others fly on. At the last flag all of them stay"; home_b.tooltip_text = "What the helicopters do after the last flag"
	full_b = h._btn("", func(): P.cur.full = not P.cur.full; P.fill = P.cur.full; P.changed(); t = 0); full_b.add_theme_font_size_override("font_size", 14); l.add_child(full_b)
	full_b.tooltip_text = "One soldier is enough to take a flag that nobody defends. Helicopters without anybody on board first load at the nearest base, or at a flag of yours on the way: soldiers who stand there, or new ones"
	var b2 := HBoxContainer.new(); l.add_child(b2); go = h._btn("Start", _go, true); go.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b2.add_child(go); none = h._btn("Clear list", func(): P.cur.stops = P.cur.stops.filter(func(s): return s.done); P.changed(); t = 0); b2.add_child(none)
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 7); row.add_child(r)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); r.add_child(map)
	hint = h._lab("", 15, h.INK); hint.custom_minimum_size = Vector2(MAP, 24); hint.clip_text = true; r.add_child(hint)
func open() -> void:
	if g.state == "play": h.msg("Flight plans are made in Commander mode", P.BAD); return
	if g.state != "cmd": return
	if P.runs.is_empty() and P.spare().is_empty(): h.msg("You have no transport helicopter. Deploy some first", P.BAD); return
	for q in [h.army, h.plan, h.raid, h.strike, h.evts]: q.close()
	if h.tech_box.visible: h.toggle_tech()
	if h.fort.box.visible: h.fort.toggle()
	var F: Array = P.spare(); var K: Array = g.cmd.sel.filter(func(u): return F.has(u))
	if not K.is_empty(): P.choose(K); P.cur = P.draft
	elif P.draft.stops.is_empty(): P.draft.hand = false; P.draft.pick = []; P.draft.n = 0 # a new plan
	from = g.state; drag = {}; first = 0; wf = 0; over = null; shown = []; _all(); close_b.text = g.opt.t("Close  {F5}"); box.show(); _refresh(); box.move_to_front(); h.fit(box)
static func _turn(L: Array, x): return L[(L.find(x) + 1) % L.size()]
func _count(k: int) -> void: P.count(k); t = 0
func _toggle(u: Ent) -> void: # a click on a helicopter
	t = 0; if P.cur.no == 0: P.toggle(u)
	else: vc = P._w2(u); _clamp()
func _go() -> void:
	if P.cur.no > 0: P.halt(P.cur.no)
	else: P.begin()
	first = 0; t = 0
func _show(M: Dictionary) -> void: P.cur = M; first = 0; wf = 0; over = null; t = 0
func _all() -> void: # the helicopters, the stops and some country around them
	var L: Array = (P.spare() if P.cur.no == 0 and P.targets.is_empty() else P.crew()).map(P._w2) + P.targets.map(func(s): return Vector2(s.p.x, s.p.z)); if L.is_empty(): vc = Map.mid; span = Map.full; _clamp(); return
	var r := Rect2(L[0], Vector2.ZERO); for q in L: r = r.expand(q)
	vc = r.get_center(); span = clampf(maxf(r.size.x, r.size.y) * 1.3, 160000, Map.full); _clamp()
func _refresh() -> void:
	var M: Dictionary = P.cur; S = P.crew().filter(func(u): return u.alive); times = P.eta(S, M); var plan: bool = M.no == 0; fl = P.spare() if plan else S.duplicate(); wf = clampi(wf, 0, maxi(0, fl.size() - WN)); who.queue_redraw()
	var K: Array = [M.no] + P.runs.map(func(q): return q.no)
	if K != shown:
		shown = K; for c in tabs.get_children(): c.queue_free()
		for q in [P.draft] + P.runs: var b: Button = h._btn("New plan" if q.no == 0 else P.name(q), _show.bind(q)); b.add_theme_font_size_override("font_size", 14); b.toggle_mode = true; b.set_pressed_no_signal(is_same(q, M)); tabs.add_child(b)
	var seats: int = P._seats(S); var on: int = P._aboard(S)
	if S.is_empty() and not fl.is_empty(): info.text = "Click the helicopters that should fly, in the list or on the map."
	elif S.is_empty(): info.text = "No transport helicopter is free. Deploy one, or wait for a flight to finish."
	elif plan: info.text = "%d %s, %d seats, %d soldiers on board now. %s" % [S.size(), "helicopters" if S.size() > 1 else "helicopter", seats, on, "Every seat is taken." if on >= seats else "%s at %s first%s." % ["They fill every seat" if M.full else "Those without soldiers load" if on > 0 else "They load", _where(M), ". New soldiers cost supply" if g.tr.use_supply() else ""] if S.any(P.loads.bind(M)) else "They fly straight to the first stop."]
	else: info.text = "%d helicopter%s, %d of %d seats taken%s." % [S.size(), "" if S.size() == 1 else "s", on, seats, ", %d soldiers on the ground" % M.men.size() if not M.men.is_empty() else ""]
	num.text = "%d of %d helicopters" % [S.size(), fl.size()] if plan else "%d helicopter%s" % [S.size(), "" if S.size() == 1 else "s"]
	less.visible = plan; plus.visible = plan; near_b.visible = plan; near_b.disabled = not M.hand; less.disabled = S.size() <= 1; plus.disabled = S.size() >= fl.size(); esc_b.disabled = not plan
	esc_b.text = "No escort" if M.esc == 0 else "%d attack helicopters come along" % M.esc; guard_b.text = "Nobody stays at the flags" if M.guard == 0 else "%d soldiers stay at each flag" % M.guard; home_b.text = "At the end: fly home" if M.home else "At the end: wait at the last flag"
	full_b.text = "Fill every seat first" if M.full else "Fly with the soldiers who are on board"
	still_b.text = "Continue battle" if g.still else "Pause battle"; still_b.set_pressed_no_signal(g.still)
	go.text = "Start the flight" if plan else "Stop this flight"; go.disabled = plan and (S.is_empty() or P.targets.is_empty()); none.disabled = P.targets.all(func(s): return s.done)
	first = clampi(first, 0, maxi(0, P.targets.size() - RN)); list.queue_redraw(); hint.text = "Click flags and your own bases in the order they should fly there. Right click: not that one." if not P.targets.any(P.risk) else "Red circles: enemy air defence. Destroy it first, or many of them will not come back."
func _where(M: Dictionary) -> String: var b: Dictionary = P._base(S[0], M); return b.get("n", "a base")
func _draw_who() -> void: # the helicopters, the one that arrives first at the top
	who.draw_rect(Rect2(Vector2.ZERO, who.size), Color(0, 0, 0, .3)); var M: Dictionary = P.cur; var plan: bool = M.no == 0; var R: Font = h.font
	for r in mini(WN, fl.size() - wf):
		var u: Ent = fl[wf + r]; if not u.alive: continue
		var y := r * WROW; var on := S.has(u); var q: Vector2 = P._w2(u); who.draw_rect(Rect2(0, y, W, WROW - 2), Color(GOLD, .16) if on and plan else Color(1, 1, 1, .05)); if u == over: who.draw_rect(Rect2(0, y, W, WROW - 2), Color(1, 1, 1, .35), false, 1.0)
		if plan: check(who, Vector2(10, y + 10), on)
		who.draw_string(R, Vector2(FX.name, y + 16), _cut("%s · %s" % [u.d.n, g.cmd.place(q.x, q.y)], 370, 14), HORIZONTAL_ALIGNMENT_LEFT, 374, 14, h.INK)
		var s := "%d of %d on board" % [u.cargo.size(), g.tr.seats(u)]
		if plan and not M.stops.is_empty() and not P.first_loads(M) and P.loads(u, M): s += ", loads at %s first" % P._base(u, M).get("n", "a base")
		if not plan or not u.ord.is_empty(): s = "%s · %s" % [s, g.cmd.doing(u)[0]] if plan else str(g.cmd.doing(u)[0])
		who.draw_string(R, Vector2(FX.name, y + 31), _cut(s, 370, 12), HORIZONTAL_ALIGNMENT_LEFT, 374, 12, GOLD if on else h.DIM)
		if plan and not M.stops.is_empty():
			var d := q.distance_to(Vector2(M.stops[0].p.x, M.stops[0].p.z)); var e: float = P.secs(u, M); h.tx(Vector2(W - 10, y + 16), h.km(d), 14, h.INK, HORIZONTAL_ALIGNMENT_RIGHT, 130, who); h.tx(Vector2(W - 10, y + 31), "there in %d:%02d min" % [int(e) / 60, int(e) % 60], 12, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 130, who)
	if fl.size() > WN: var k := WROW * WN; who.draw_rect(Rect2(W - 4, k * wf / fl.size(), 4, k * WN / fl.size()), Color(1, 1, 1, .4)) # the wheel shows the others
func _who_at(p: Vector2) -> Ent: var i := wf + int(p.y / WROW); return fl[i] if p.y >= 0 and p.y < WROW * WN and i < fl.size() and fl[i].alive else null
func _who_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion: var u := _who_at(e.position); if u != over: over = u; who.queue_redraw()
	if not (e is InputEventMouseButton and e.pressed): return
	if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]: wf = clampi(wf + (1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), 0, maxi(0, fl.size() - WN)); over = _who_at(e.position); who.queue_redraw(); return
	var u := _who_at(e.position); if u == null: return
	if e.button_index == MOUSE_BUTTON_LEFT: _toggle(u)
	elif e.button_index == MOUSE_BUTTON_RIGHT: vc = P._w2(u); _clamp()
func _draw_list() -> void:
	list.draw_rect(Rect2(Vector2.ZERO, list.size), Color(0, 0, 0, .3)); var f := func(x: float, y: float, s: String, sz: int, c: Color, w: float) -> void: list.draw_string(h.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, w, sz, c, TextServer.JUSTIFICATION_NONE)
	if P.targets.is_empty(): h.tx(Vector2(W / 2, 70), "No stops yet. Click a flag on the map.", 17, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, W, list)
	for r in mini(RN, P.targets.size() - first):
		var i := first + r; var s: Dictionary = P.targets[i]; var y := r * ROW; var H: Array = P.how(P.cur, s); var c: Color = [h.DIM, GOLD, GOOD][H[1]]
		list.draw_rect(Rect2(0, y, W, ROW - 2), Color(1, .82, .3, .16) if H[1] == 1 else Color(1, 1, 1, .05)); list.draw_circle(Vector2(18, y + 22), 11, _color(s)); h.tx(Vector2(18, y + 27), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, list)
		var own := _own(s); var wd := 238.0 if own else 350.0; f.call(FX.name, y + 19, _cut(s.p.n, wd, 15), 15, h.INK, wd + 4); var bad: bool = P.risk(s); f.call(FX.name, y + 37, _cut(H[0] + (" · enemy air defence reaches it" if bad else ""), wd, 12), 12, BAD if bad else c, wd + 4)
		if own: list.draw_rect(Rect2(FX.turn, y + 10, 108, 24), Color(GOLD, .3) if s.load else Color(1, 1, 1, .16)); h.tx(Vector2(FX.turn + 54, y + 27), "Pick up" if s.load else "Leave guards", 13, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 104, list)
		if i < times.size() and times[i] >= 0: f.call(FX.eta, y + 28, "in %d:%02d min" % [int(times[i]) / 60, int(times[i]) % 60], 13, h.DIM, 100.0)
		if i > 0 and not s.done and not P.targets[i - 1].done: list.draw_rect(Rect2(FX.up, y + 10, 24, 24), Color(1, 1, 1, .16)); h.tx(Vector2(FX.up + 12, y + 28), "↑", 16, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
		h.tx(Vector2(FX.off + 11, y + 28), "×", 20, BAD, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
	if P.targets.size() > RN: h.tx(Vector2(W - 8, ROW * RN - 6), "wheel: %d to %d of %d" % [first + 1, first + RN, P.targets.size()], 12, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200, list)
func _color(s: Dictionary) -> Color: return Color(.2, .55, .95, .9) if s.base or s.p.get("owner", -1) == 0 else Color(.85, .25, .2, .9) if s.p.owner == 1 else Color(.5, .5, .5, .9)
func _own(s: Dictionary) -> bool: return not s.base and not s.done and s.p.owner == P.tm # there the button says what they do
func _press(s: Dictionary, x: float, _k: int) -> void:
	if x >= FX.off: P.take_out(s)
	elif _own(s) and x >= FX.turn and x < FX.turn + 108: P.turn(s)
	elif x >= FX.up and x < FX.up + 24: P.earlier(s)
	elif x < FX.up: vc = Vector2(s.p.x, s.p.z); _clamp()
func _near(p: Vector2) -> Array: # [flag or base, is it a base] under the mouse
	var B := []; var bd := 20.0
	for q in g.points: if g.city.ok(q): var d := _at(Vector2(q.x, q.z)).distance_to(p); if d < bd: bd = d; B = [q, false]
	for q in g.sites[0]: if q.structs.any(func(e): return e.alive and not e.aux): var d := _at(Vector2(q.x, q.z)).distance_to(p); if d < bd: bd = d; B = [q, true]
	return B
func _ours(p: Dictionary) -> String: var n: int = P.men_at(p, {guard = 0}, true).size(); return "yours" + (", %d soldier%s there, %d can get in" % [n, "" if n == 1 else "s", P.men_at(p, P.cur, true).size()] if n > 0 else "")
func _flier(p: Vector2) -> Ent: # a helicopter under the mouse that could fly; flags and bases come first
	var b: Ent = null; var bd := 12.0
	if P.cur.no == 0: for u in fl: if u.alive: var d := _at(P._w2(u)).distance_to(p); if d < bd: bd = d; b = u
	return b
func click(p: Vector2, k: int) -> void:
	t = 0; var B := _near(p)
	if k < 0: for i in range(P.targets.size() - 1, -1, -1): if _at(Vector2(P.targets[i].p.x, P.targets[i].p.z)).distance_to(p) < 20: P.take_out(P.targets[i]); return
	if k < 0: return
	if B.is_empty(): var u := _flier(p); if u != null: _toggle(u)
	else: h.msg("Click a flag, one of your bases or a helicopter")
	if B.is_empty(): return
	if P.add(B[0], B[1]): first = 1 << 20
func _draw_map() -> void:
	var r := Rect2(0, 0, MAP, MAP); h.draw_map(map, r, vc.x, vc.y, span, true)
	for q in g.awy.danger(0): map.draw_circle(_at(Vector2(q[0], q[1])), q[2] * MAP / span, Color(BAD, .1)); map.draw_arc(_at(Vector2(q[0], q[1])), q[2] * MAP / span, 0, TAU, 96, Color(BAD, .6), 1.4, true) # air defence we know about
	if P.cur.no == 0: for u in fl: if u.alive and not S.has(u): map.draw_arc(_at(P._w2(u)), 6, 0, TAU, 16, Color(.75, .88, 1, .9), 1.6, true) # these could fly too
	if over != null and over.alive: map.draw_arc(_at(P._w2(over)), 13, 0, TAU, 24, Color.WHITE, 2.0, true)
	for M in P.runs + ([P.cur] if P.cur.no == 0 else []):
		var here: bool = is_same(M, P.cur); var L: Array = M.crew if M.no > 0 else S; var c := Vector2.ZERO; var n := 0; for u in L: if u.alive: c += P._w2(u); n += 1; map.draw_arc(_at(P._w2(u)), 7, 0, TAU, 16, GOLD if here else Color(GOLD, .4), 1.8, true)
		if n == 0: continue
		var a := _at(c / n)
		if M.no == 0 and not M.stops.is_empty() and not P.first_loads(M) and L.any(P.loads.bind(M)): var b: Dictionary = P._base(L[0], M); if not b.is_empty(): var q := _at(Vector2(b.x, b.z)); map.draw_dashed_line(a, q, Color(GOLD, .7), 2.0, 8.0); a = q
		for s in M.stops: if not s.done: var q := _at(Vector2(s.p.x, s.p.z)); map.draw_line(a, q, GOLD if here else Color(GOLD, .35), 2.0, true); a = q
	for i in P.targets.size():
		var s: Dictionary = P.targets[i]; var p := _at(Vector2(s.p.x, s.p.z)); map.draw_circle(p, 11, _color(s)); map.draw_arc(p, 11, 0, TAU, 28, GOOD if s.done else GOLD, 2.0, true); h.tx(p + Vector2(0, 5), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	if mouse != Vector2.INF and not drag.has("on"):
		var B := _near(mouse); if not B.is_empty(): var q := _at(Vector2(B[0].x, B[0].z)); map.draw_arc(q, 16, 0, TAU, 28, Color.WHITE, 1.8, true); h.tx(Vector2(clampf(q.x, 150, MAP - 150), q.y - 22 if q.y > 44 else q.y + 36), "%s, %s" % [B[0].n, "your base" if B[1] else _ours(B[0]) if B[0].owner == 0 else "held by nobody" if B[0].owner < 0 else "held by the enemy"], 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 320, map)
		else: var u := _flier(mouse); if u != null: var q := _at(P._w2(u)); map.draw_arc(q, 13, 0, TAU, 24, Color.WHITE, 2.0, true); h.tx(Vector2(clampf(q.x, 150, MAP - 150), q.y - 20 if q.y > 44 else q.y + 34), "%s: %s" % [u.d.n, "stays here" if S.has(u) else "flies too"], 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 320, map)
	h.tx(Vector2(10, MAP - 10), "%s wide · wheel zoom · drag to move" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map)
