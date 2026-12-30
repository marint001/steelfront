extends RefCounted
# The window of the event log (key F4, the entries are made in log.gd): the latest event first, and a map that shows where it was; for missiles also where they came from.
const W := 700.0; const ROW := 44.0; const ROWS := 14; const MAP := 616.0
const GOOD := Color(.62, .96, .62); const BAD := Color(1, .5, .42); const PLAIN := Color(.8, .82, .76)
const TABS := [["all", "All"], ["shot", "Missiles"], ["own", "Our losses"], ["foe", "Enemy losses"], ["land", "Flags, bases"]]
var h; var g; var box: PanelContainer; var list: Control; var map: Control; var hint: Label; var info: Label; var go: Button; var close_b: Button; var tabs := []
var kind := "all"; var L := []; var first := 0; var sel: Dictionary = {}; var vc := Vector2.ZERO; var span := 60000.0; var drag := {}; var from := ""; var no := -1; var t := 0.0
func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Event log"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new(); v.add_child(top); var head: Label = h._lab("Event log", 26, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head); close_b = h._btn("", close, true); top.add_child(close_b)
	var bar := HBoxContainer.new(); v.add_child(bar); var grp := ButtonGroup.new()
	for q in TABS: var b: Button = h._btn(q[1], func(): kind = q[0]; first = 0; no = -1; t = 0.0); b.toggle_mode = true; b.button_group = grp; b.button_pressed = q[0] == kind; bar.add_child(b); tabs.append(b)
	info = h._lab("", 14); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; bar.add_child(info)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W, ROW * ROWS); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); row.add_child(list)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); row.add_child(map)
	var end := HBoxContainer.new(); v.add_child(end); hint = h._lab("Click an event to see it on the map. The wheel moves the list, and zooms on the map.", 14); hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL; end.add_child(hint); go = h._btn("Go there", jump); end.add_child(go)
func toggle() -> void:
	if box.visible: close()
	else: open()
func open() -> void:
	if not g.state in ["play", "cmd", "spawn", "end"]: return
	for q in [h.army, h.plan, h.raid, h.flights, h.strike]: q.close()
	if h.tech_box.visible: h.toggle_tech()
	if h.fort.box.visible: h.fort.toggle()
	from = g.state; drag = {}; first = 0; no = -1; t = 0.0; sel = {}; if from == "play": g.still = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	close_b.text = g.opt.t("Close  {F4}"); _refresh(); show_(L[0] if not L.is_empty() else {}); box.show(); box.move_to_front(); h.fit(box)
func close() -> void:
	if not box.visible: return
	box.hide(); drag = {}; if from == "play": g.still = false; if g.state == "play" and not h.big: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func tick(dt: float) -> void:
	if not box.visible: return
	if g.state != from: close(); return
	t -= dt; if t <= 0: t = .4; if no != g.evt.no: _refresh()
	map.queue_redraw()
func _refresh() -> void:
	var at := L.size(); no = g.evt.no; L = g.evt.pick(kind); if first > 0 and L.size() > at and at > 0: first += L.size() - at # what you are reading stays where it is
	first = clampi(first, 0, maxi(0, L.size() - ROWS)); info.text = "%d event%s · the match is %s old" % [L.size(), "" if L.size() == 1 else "s", g.evt.clock(g.match_t)]; go.visible = from in ["play", "cmd"]; go.disabled = not sel.has("x"); list.queue_redraw()
func show_(E: Dictionary) -> void: # on the map
	sel = E; list.queue_redraw(); go.disabled = not E.has("x"); if not E.has("x"): return
	var a := Vector2(E.x, E.z); var r := Rect2(a, Vector2.ZERO); if E.has("fx"): r = r.expand(Vector2(E.fx, E.fz))
	span = clampf(maxf(r.size.x, r.size.y) * 1.35, 24000, Map.full); vc = r.get_center(); _clamp()
func jump() -> void: # the camera in Commander mode, the big map as one unit
	if not sel.has("x"): return
	var E := sel; close()
	if g.state == "cmd": g.cmd.look(E.x, E.z, 900.0)
	elif g.state == "play": g.guide.open_map(true); g.guide.view = Vector3(E.x, E.z, 30000.0); g.guide._hold()

# ---------------- list ----------------
func tint(E: Dictionary) -> Color:
	var tm: int = E.get("tm", -1); if E.k == "shot": return h.BLUE if tm == 0 else BAD
	return GOOD if tm == 0 else BAD if tm == 1 else PLAIN
func _draw_list() -> void:
	list.draw_rect(Rect2(Vector2.ZERO, list.size), Color(0, 0, 0, .3)); if L.is_empty(): h.tx(Vector2(W / 2, 70), "Nothing has happened yet.", 17, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, W, list)
	for r in mini(ROWS, L.size() - first):
		var E: Dictionary = L[first + r]; var y := r * ROW; var q: Array = g.evt.words(E); var c := tint(E); var on: bool = is_same(E, sel)
		list.draw_rect(Rect2(0, y, W, ROW - 2), Color(1, 1, 1, .16 if on else .05)); list.draw_rect(Rect2(0, y, 4, ROW - 2), c); h.tx(Vector2(62, y + 19), g.evt.clock(E.t), 14, h.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 54, list)
		h.tx(Vector2(74, y + 19 if q[1] != "" else y + 26), _cut(q[0], W - 96, 15), 15, h.INK, HORIZONTAL_ALIGNMENT_LEFT, -1, list); if q[1] != "": h.tx(Vector2(74, y + 36), _cut(q[1], W - 96, 12), 12, c.lerp(h.INK, .45), HORIZONTAL_ALIGNMENT_LEFT, -1, list)
	if L.size() > ROWS: var a := list.size.y; var s := maxf(24, a * ROWS / L.size()); list.draw_rect(Rect2(W - 6, 0, 6, a), Color(1, 1, 1, .08)); list.draw_rect(Rect2(W - 6, (a - s) * first / (L.size() - ROWS), 6, s), Color(1, 1, 1, .4))
func _cut(s: String, w: float, sz: int) -> String: return h.plan._cut(s, w, sz)
func _list_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: first += 3
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP: first -= 3
	elif e.button_index == MOUSE_BUTTON_LEFT: var i := first + int(e.position.y / ROW); if i >= 0 and i < L.size(): show_(L[i]); if e.double_click: jump(); return
	first = clampi(first, 0, maxi(0, L.size() - ROWS)); list.queue_redraw()

# ---------------- map ----------------
func _at(p: Vector2) -> Vector2: return (p - vc) * MAP / span + Vector2.ONE * MAP / 2
func _clamp() -> void: vc = Map.hold(vc, span, span)
func _map_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion: if drag.has("a"): vc -= e.relative * span / MAP; _clamp()
	if not e is InputEventMouseButton: return
	if not e.pressed: drag = {}; return
	if e.button_index == MOUSE_BUTTON_LEFT or e.button_index == MOUSE_BUTTON_MIDDLE: drag = {a = e.position}
	elif e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN: var w: Vector2 = vc + (e.position - Vector2.ONE * MAP / 2) * span / MAP; var n: float = g.sat.zoom(span, e.button_index == MOUSE_BUTTON_WHEEL_UP, Map.full); vc = w + (vc - w) * n / span; span = n; _clamp()
func _draw_map() -> void:
	var r := Rect2(0, 0, MAP, MAP); h.draw_map(map, r, vc.x, vc.y, span, true); if not sel.has("x"): return
	var c := tint(sel); var b := _at(Vector2(sel.x, sel.z))
	if sel.has("fx"):
		var a := _at(Vector2(sel.fx, sel.fz)); var P: PackedVector2Array = h.cut_line(r, a, b)
		if P.size() > 1: map.draw_line(P[0], P[1], Color(0, 0, 0, .7), 4.5, true); map.draw_line(P[0], P[1], c, 2.2, true)
		if a.distance_to(b) > 40: var d := (b - a).normalized(); var m := b - d * 16; var n := d.orthogonal() * 6; map.draw_colored_polygon(PackedVector2Array([b - d * 4, m + n, m - n]), c)
		map.draw_circle(a, 6, Color(0, 0, 0, .8)); map.draw_circle(a, 4, c); if a.distance_to(b) > 30: h.tx(a + Vector2(0, -12), "launched here" if sel.k == "shot" and (sel.tm == 0 or not sel.from.begins_with("an unseen")) else "first seen here" if sel.k == "shot" else "from here", 13, c.lightened(.4), HORIZONTAL_ALIGNMENT_CENTER, 200, map)
	map.draw_arc(b, 12, 0, TAU, 28, Color(0, 0, 0, .8), 5, true); map.draw_arc(b, 12, 0, TAU, 28, c, 2.4, true)
