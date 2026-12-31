extends "res://scripts/plan_view.gd"
# The window for drone raids (key F3, rules in raid.gd): the same map as for missile attacks, and a list the drones work through again and again.
var speed_b: Button
const RX := {name = 38.0, less = 300.0, n = 324.0, more = 362.0, sent = 396.0, off = 532.0}
func setup(hud) -> void:
	spans = false; h = hud; g = h.g; P = g.raid; box = h._box("Drone raid"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new(); v.add_child(top); head = h._lab("Drone raid", 26, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head)
	still_b = h._btn("", func(): g.net.toggle(); t = 0); still_b.toggle_mode = true; top.add_child(still_b); close_b = h._btn("", close, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	var l := VBoxContainer.new(); l.custom_minimum_size.x = W; l.add_theme_constant_override("separation", 8); row.add_child(l)
	info = h._lab("", 15, h.INK); info.custom_minimum_size = Vector2(W, 84); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.add_child(info)
	list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W, ROW * ROWS); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); l.add_child(list)
	speed_b = h._btn("", func(): P.pace = (P.pace + 1) % P.PACE.size(); P.next = 0.0; t = 0); speed_b.add_theme_font_size_override("font_size", 14); speed_b.tooltip_text = "Many drones at once are harder to stop. A slow stream keeps the enemy busy for longer"; l.add_child(speed_b)
	var b2 := HBoxContainer.new(); l.add_child(b2); go = h._btn("Start", _go, true); go.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b2.add_child(go); none = h._btn("Clear list", func(): P.halt(); P.targets.clear(); t = 0); b2.add_child(none)
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 7); row.add_child(r)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); r.add_child(map)
	hint = h._lab("", 15, h.INK); hint.custom_minimum_size = Vector2(MAP, 24); hint.clip_text = true; r.add_child(hint)
func _go() -> void:
	if P.on: P.halt("Drone raid stopped")
	else: P.begin()
	t = 0
func _none() -> String: return "Only a kamikaze drone truck can do this" if g.state == "play" else "None of the selected units is a kamikaze drone truck" if not g.cmd.sel.is_empty() else "You have no kamikaze drone trucks"
func _key() -> String: return "{F3}"
func _all() -> void: S = P.ours(); super()
func _refresh() -> void:
	S = P.ours(); got = []; for T in P.targets: got.append(T.n if P.reach(T) > 0 else 0)
	var n: int = S.size(); var load := S.filter(func(u): return u.ammo[0] <= 0).size(); var far := 0.0; for u in S: far = maxf(far, u.w[0].rng)
	info.text = "%s\n%s" % ["Your %s, %d drones on board" % [S[0].d.n, S[0].ammo[0]] if from == "play" and n > 0 else "%d truck%s take part, %d drones on board%s" % [n, "" if n == 1 else "s", P.ready(), ", %d loading" % load if load > 0 else ""], "Range %s. One drone for each target in turn, then again from the top until you stop it. Empty trucks load at a base or supply depot (%d s) and come back by themselves." % [h.km(far), int(g.drn.RELOAD)]]
	speed_b.text = "As fast as the trucks can" if P.pace == 0 else "One drone every %d seconds" % int(P.PACE[P.pace])
	still_b.text = "Continue battle" if g.still else "Pause battle"; still_b.set_pressed_no_signal(g.still); still_b.visible = from == "cmd"
	go.text = "Stop the raid" if P.on else "Start the raid"; go.disabled = P.targets.is_empty() and not P.on; none.disabled = P.targets.is_empty()
	first = clampi(first, 0, maxi(0, P.targets.size() - ROWS)); list.queue_redraw()
	hint.text = "Click an enemy, a building or a place to add it. Click it again for one drone more in every round."
func _draw_list() -> void:
	list.draw_rect(Rect2(Vector2.ZERO, list.size), Color(0, 0, 0, .3)); var f := func(x: float, y: float, s: String, sz: int, c: Color, w: float) -> void: list.draw_string(h.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, w, sz, c, TextServer.JUSTIFICATION_NONE)
	if P.targets.is_empty(): h.tx(Vector2(W / 2, 70), "No targets yet. Click them on the map.", 17, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, W, list)
	for r in mini(ROWS, P.targets.size() - first):
		var i := first + r; var T: Dictionary = P.targets[i]; var y := r * ROW; var ok: bool = i < got.size() and got[i] > 0; var now: bool = P.on and i == P.turn
		list.draw_rect(Rect2(0, y, W, ROW - 2), Color(1, .82, .3, .16) if now else Color(1, 1, 1, .05)); list.draw_circle(Vector2(18, y + 22), 11, Color(BAD, .8)); h.tx(Vector2(18, y + 27), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, list)
		f.call(RX.name, y + 19, _cut(P.name_(T), 254, 15), 15, h.INK, 258.0); var need: int = P.hits(T)
		f.call(RX.name, y + 37, _cut(("in range" if need == 0 else "in range · about %d hit%s destroy it" % [need, "" if need == 1 else "s"]) if ok else "out of range, the trucks drive closer" if from == "cmd" else "out of range", 254, 12), 12, GOOD if ok else BAD, 258.0)
		for q in [[RX.less, "−"], [RX.more, "+"]]: list.draw_rect(Rect2(q[0], y + 10, 24, 24), Color(1, 1, 1, .16)); h.tx(Vector2(q[0] + 12, y + 28), q[1], 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
		h.tx(Vector2(RX.n + 19, y + 28), str(T.n), 18, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 38, list); f.call(RX.sent, y + 27, "%d sent, %d hit" % [T.sent, T.hit], 13, h.INK if T.sent > 0 else h.DIM, 132.0); h.tx(Vector2(RX.off + 11, y + 28), "×", 20, BAD, HORIZONTAL_ALIGNMENT_CENTER, 24, list)
	if P.targets.size() > ROWS: h.tx(Vector2(W - 8, ROW * ROWS - 6), "wheel: %d to %d of %d" % [first + 1, first + ROWS, P.targets.size()], 12, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200, list)
func _press(T: Dictionary, x: float, k: int) -> void:
	if x >= RX.off: P.targets.erase(T); P.turn = 0
	elif x >= RX.more and x < RX.more + 24: P.more(T, k)
	elif x >= RX.less and x < RX.less + 24: P.more(T, -k)
	elif x < RX.less: vc = Vector2(T.x, T.z); _clamp()
func _word() -> String: return "drones a round"
