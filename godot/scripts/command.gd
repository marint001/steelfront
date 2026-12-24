extends Control
# Commander mode: you run Blue from above while an AI commander runs Red. g.state is "cmd" while commanding and "play"
# while you control one unit yourself. auto: 0 strict, 1 balanced, 2 free (your AI commander fills the gaps).
const AUTON := [["Strict", "Units only do what you order. Without orders they hold and defend themselves."], ["Balanced", "Units follow orders first, then act on their own when finished or badly damaged."], ["Free", "Your AI commander runs the war and its strikes. Your orders still come first."]]
const SHORT := {inf = "Infantry", tank = "Tanks", spg = "Artillery", aa = "Air def.", mlrs = "Rockets", hmv = "Trucks", uh60 = "Airlift", heli = "Attack h.", jet = "Fighters", bomber = "Bombers", ship = "Ships"}
const STR := {z = "Orbital", x = "Recon", v = "Cruise"}
const SEL := Color(1, .89, .48)
var g; var h; var T
var x := 0.0; var z := 0.0; var y := 0.0; var d := 900.0; var yaw := 0.0; var pitch := -.8 # camera focus in world metres
var speed := 1; var sel: Array = []; var armed := ""; var auto := 1; var reinf := true; var groups := {}
var vc := Vector2.ZERO; var vspan := 90000.0; var big := false; var drag := {}; var ui_t := 0.0; var map_t := 0.0; var pings: Array = []; var gk := [KEY_NONE, 0]
var panel: PanelContainer; var tmap: Control; var bt := {}; var l_sel: Label; var l_sub: Label; var l_auto: Label; var l_sup: Label

func setup(game, hud, tr) -> void:
	g = game; h = hud; T = tr; set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = hud.theme; hide(); _panel()
	tmap = Control.new(); tmap.clip_contents = true; add_child(tmap); tmap.draw.connect(_draw_map); tmap.gui_input.connect(_map_input)

# ---------------- panel ----------------
func _b(par: Control, id: String, t: String, f: Callable, toggle := false) -> void:
	var b := Button.new(); b.text = t; b.focus_mode = FOCUS_NONE; b.toggle_mode = toggle; b.clip_text = true; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.custom_minimum_size.y = 28; b.add_theme_font_size_override("font_size", 14)
	for s in [["normal", Color(1, 1, 1, .08)], ["hover", Color(1, 1, 1, .2)], ["pressed", h.KH], ["hover_pressed", h.KH], ["disabled", Color(1, 1, 1, .03)]]: b.add_theme_stylebox_override(s[0], h._sb(s[1], 5, 4))
	for c in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(c, Color(.1, .1, .06))
	b.pressed.connect(func(): f.call(); ui_t = 0); par.add_child(b); bt[id] = b
func _grid(par: Control, n: int) -> GridContainer: var c := GridContainer.new(); c.columns = n; par.add_child(c); return c
func _wrap(t: Label) -> Label: t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 330; return t
func _panel() -> void:
	panel = PanelContainer.new(); panel.add_theme_stylebox_override("panel", h._sb(h.PANEL, 8, 12)); add_child(panel); panel.position = Vector2(14, 14); var v := VBoxContainer.new(); v.custom_minimum_size.x = 330; panel.add_child(v)
	l_sel = h._lab("", 20, h.INK); l_sel.clip_text = true; v.add_child(l_sel); l_sub = _wrap(h._lab("", 14)); l_sub.custom_minimum_size.y = 40; v.add_child(l_sub)
	var o := _grid(v, 3); _b(o, "hold", "H  Hold", hold); _b(o, "rel", "R  Act freely", release); _b(o, "home", "B  Base, repair", go_home); _b(o, "unl", "G  Unload", unload); _b(o, "pos", "Enter  Control", func(): if sel.size() == 1: possess(sel[0])); _b(o, "find", "F  Find", find)
	v.add_child(h._lab("When they have no orders", 14)); var a := _grid(v, 3)
	for i in 3: _b(a, "a%d" % i, AUTON[i][0], func(): set_auto(i), true)
	l_auto = _wrap(h._lab("", 13)); l_auto.custom_minimum_size.y = 36; v.add_child(l_auto)
	v.add_child(h._lab("Select in the map view", 14)); var ty := _grid(v, 4); _b(ty, "t*", "All", func(): pick_type("*"))
	for k in g.ORDER: _b(ty, "t" + k, SHORT[k], func(): pick_type(k))
	l_sup = h._lab("", 16, h.INK); v.add_child(l_sup); var by := _grid(v, 2)
	for k in g.ORDER: _b(by, "b" + k, k, func(): buy(k))
	_b(by, "reinf", "Auto-reinforce", func(): reinf = not reinf, true)
	v.add_child(h._lab("Strikes and game speed", 14)); var s := _grid(v, 3)
	for k in ["z", "x", "v"]: _b(s, "s" + k, STR[k], func(): arm(k), true)
	for k in [1, 2, 4]: _b(s, "x%d" % k, "%d×" % k, func(): speed = k, true)
func _refresh() -> void:
	var by := {}; var cnt := {}; var tot := 0
	for u in sel: by[u.type] = by.get(u.type, 0) + 1
	for e in g.live: if selectable(e): cnt[e.type] = cnt.get(e.type, 0) + 1; tot += 1
	if sel.is_empty(): l_sel.text = "Nothing selected"; l_sub.text = "Drag a box or click a unit, on the ground or on the map. Right-click gives orders."
	elif sel.size() == 1:
		var u: Ent = sel[0]; var o := u.ord; l_sel.text = u.d.n; var s := "Waiting for orders" if auto == 0 else "Acting on its own"
		if not o.is_empty(): s = "Returning to base" if o.ret else "Attacking " + o.tgt.d.n if o.tgt != null else "Holding" if o.done >= 0 else "Moving, %s to go" % h.km(Map.local(o.x, o.z, u.pos.y).distance_to(u.pos))
		l_sub.text = "%d%% health · %s%s" % [ceili(u.hp / u.d.hp * 100), s, " · %d on board" % u.cargo.size() if not u.cargo.is_empty() else ""]
	else: l_sel.text = "%d units" % sel.size(); l_sub.text = " · ".join(g.ORDER.filter(func(k): return by.has(k)).map(func(k): return "%d %s" % [by[k], SHORT[k]]))
	for k in ["hold", "rel", "home", "unl", "find"]: bt[k].disabled = sel.is_empty()
	bt.pos.disabled = sel.size() != 1; l_auto.text = AUTON[auto][1]; l_sup.text = "Supply %d · units %d/%d" % [int(g.sup[0]), T.team_count(0), g.cap(0)]
	for i in 3: bt["a%d" % i].set_pressed_no_signal(auto == i)
	for k in [1, 2, 4]: bt["x%d" % k].set_pressed_no_signal(speed == k)
	bt.reinf.set_pressed_no_signal(reinf); bt["t*"].text = "All %d" % tot
	for k in g.ORDER:
		bt["t" + k].text = "%s %d" % [SHORT[k], cnt.get(k, 0)]; bt["t" + k].disabled = not cnt.has(k)
		bt["b" + k].text = "%s  %d" % [g.udef(0, k).n, T.cost[k]]; bt["b" + k].disabled = not g.avail(0, k) or g.sup[0] < T.cost[k]
	for k in STR: bt["s" + k].text = "%s  %s%s" % [k.to_upper(), STR[k], "  %ds" % ceili(g.abil[k]) if g.abil[k] > 0 else ""]; bt["s" + k].set_pressed_no_signal(armed == k)

# ---------------- entering, leaving, direct control ----------------
func enter(first: bool) -> void:
	g.state = "cmd"; g.player = null; g.shot = null; armed = ""; drag = {}; ui_t = 0; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not first: return
	sel = []; groups = {}; speed = 1; big = false; var P: Dictionary = g.points[0]; var bn := -1
	for p in g.points:
		if p.owner != 0: continue
		var c: Vector3 = g.ppos(p); var n: int = g.live.filter(func(e): return selectable(e) and e.pos.distance_to(c) < 3000).size()
		if n > bn: bn = n; P = p
	yaw = g._face(0, g.ppos(P)); vspan = 90000.0; vc = Vector2(P.x, P.z); look(P.x, P.z, 600)
func look(wx: float, wz: float, dist := 0.0) -> void:
	x = clampf(wx, 200 - Map.hx, Map.hx - 200); z = clampf(wz, 200 - Map.hz, Map.hz - 200); y = maxf(0, Map.height(x, z))
	if dist > 0: d = dist
	if absf(x - vc.x) > vspan * .45 or absf(z - vc.y) > vspan * .45: vc = Vector2(x, z); _clamp_view()
func possess(u: Ent) -> void:
	if not selectable(u): return
	g._origin(u.pos.x + Map.ox, u.pos.z + Map.oz); g.shot = null; g.player = u; u.is_player = true; u.ord = {}; g.state = "play"; g.cam_yaw = u.yaw; g.cam_pitch = -.05 if u.dom == "jet" else -.12; g.zoom = 1; g.lock_c = null; g.lock_t = 0; g.out_t = 0
	h.big = false; h.span = 40000.0 if u.cls == "air" or u.type == "ship" else 10000.0; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; h.msg(u.d.n + " · J returns to command")
func unpossess() -> void:
	var u: Ent = g.player
	if u != null: u.is_player = false; u.ord = {}; u.tgt = null; T.rethink(u); look(u.pos.x + Map.ox, u.pos.z + Map.oz, maxf(d, 500))
	enter(false)
	if u != null and selectable(u): sel = [u]
func camera(dt: float) -> void:
	if not Input.is_key_pressed(KEY_CTRL) and dt > 0:
		var v: float = d * 1.1 * (2.6 if g.key(KEY_SHIFT) else 1.0) * dt; var f: float = clampf(g.ax(KEY_W, KEY_S) + g.ax(KEY_UP, KEY_DOWN), -1, 1); var r: float = clampf(g.ax(KEY_D, KEY_A) + g.ax(KEY_RIGHT, KEY_LEFT), -1, 1); yaw += g.ax(KEY_Q, KEY_E) * 1.4 * dt
		x = clampf(x + (sin(yaw) * f - cos(yaw) * r) * v, 200 - Map.hx, Map.hx - 200); z = clampf(z + (cos(yaw) * f + sin(yaw) * r) * v, 200 - Map.hz, Map.hz - 200)
	y = lerpf(y, maxf(0, Map.height(x, z)), minf(1, dt * 4)); var c: Vector3 = Map.local(x, z, y)
	if Vector2(c.x, c.z).length() > 4000: g._origin(x, z); c = Vector3(0, y, 0)
	var p: Vector3 = c - Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * d; p.y = maxf(p.y, Map.ghw(p) + 8); g.cam.position = p; g.cam_dir = (c - p).normalized()

# ---------------- selection and orders ----------------
func selectable(e: Ent) -> bool: return e.unit and e.team == 0 and e.alive and e.in_v == null
func seen(e: Ent) -> bool: return e.team == 1 and e.alive and (not e.unit or g.spotted[0].get(e, 0.0) >= g.match_t)
func add_sel(L: Array, keep: bool) -> void:
	if not keep: sel = []
	for e in L: if not sel.has(e): sel.append(e)
	ui_t = 0; map_t = 0
func _nearest(at: Vector2, f: Callable, r: float) -> Ent: # on screen
	var b: Ent = null; var bd := r
	for e in g.live:
		if not f.call(e): continue
		var q: Vector2 = h.proj(e.center())
		if q != Vector2.INF and q.distance_to(at) < bd: bd = q.distance_to(at); b = e
	return b
func _near_world(w: Vector2, f: Callable, r: float) -> Ent: # on the map
	var b: Ent = null; var bd := r
	for e in g.live:
		if not f.call(e): continue
		var q := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(w)
		if q < bd: bd = q; b = e
	return b
func _ground(at: Vector2) -> Vector2: # world x, z under the pointer
	var n: Vector3 = g.cam.project_ray_normal(at); var o: Vector3 = g.cam.position; var t: float = g.ground_ray(o, n, 90000); return Vector2.INF if t < 0 else Vector2(o.x + n.x * t + Map.ox, o.z + n.z * t + Map.oz)
func order(w: Vector2, tgt: Ent = null) -> int:
	var L := sel.filter(selectable); var side := ceili(sqrt(L.size())); var n := 0; var dry := false
	if L.is_empty(): return 0
	for i in L.size():
		var u: Ent = L[i]; var p := w; var gap := 16.0 if u.dom == "ground" else 500.0 if u.dom == "sea" else 70.0
		if tgt == null and L.size() > 1: p += Vector2(i % side - (side - 1) / 2.0, i / side - (side - 1) / 2.0) * gap
		if tgt == null and u.dom == "sea" and Map.height(p.x, p.y) > -8:
			var bd := 1e18; var c := p
			for q in Map.meta.SEA: var e := c.distance_squared_to(Vector2(q[0], q[1])); if e < bd: bd = e; p = Vector2(q[0], q[1])
		if tgt == null and u.dom == "ground" and (Map.height(p.x, p.y) < .4 or Map.cell(p.x, p.y) & 16 == 0): dry = true; continue
		u.ord = T.order_at(p.x, p.y, tgt); u.rtb = false; u.lk = 0; g.pick_goal(u); n += 1
	if n == 0: h.msg("Ground units cannot go there" if dry else "No unit can take that order", Color(1, .69, .66))
	else: pings.append([w, .6, Color(1, .33, .27) if tgt != null else Color(.62, .96, .62)])
	ui_t = 0; map_t = 0; return n
func hold() -> void:
	for u in sel: u.ord = T.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); u.ord.done = g.match_t; g.pick_goal(u)
	h.msg("Holding position")
func release() -> void:
	for u in sel: u.ord = {}; T.rethink(u)
	h.msg("Units decide for themselves" if auto > 0 else "Orders cleared. In Strict they wait for new ones")
func go_home() -> void:
	for u in sel:
		var b: Dictionary = T.home_base(u)
		if not b.is_empty(): var p: Vector3 = T.repair_point(u, b); u.ord = T.order_at(p.x + Map.ox, p.z + Map.oz, null, true); g.pick_goal(u)
	h.msg("Returning to base")
func unload() -> void:
	var n := 0; var high := false
	for u in sel:
		if u.cargo.is_empty(): continue
		if T.can_unload(u): n += T.unload_all(u)
		else: high = true
	h.msg("%d soldiers dismounted" % n if n > 0 else "Helicopters unload where you send them" if high else "No passengers in the selection")
func find() -> void: if not sel.is_empty(): look(sel[0].pos.x + Map.ox, sel[0].pos.z + Map.oz)
func set_auto(i: int) -> void:
	auto = i
	for u in g.live: if selectable(u) and u.ord.is_empty(): T.rethink(u)
func pick_type(k: String) -> void:
	var r := Rect2(vc - Vector2.ONE * vspan / 2, Vector2.ONE * vspan)
	add_sel(g.live.filter(func(u): return selectable(u) and (k == "*" or u.type == k) and r.has_point(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz))), g.key(KEY_SHIFT))
func arm(k: String) -> void:
	if g.abil[k] > 0: h.msg("%s ready in %d s" % [STR[k], ceili(g.abil[k])], Color(1, .69, .66)); return
	armed = "" if armed == k else k
	if armed != "": h.msg("Click the target on the map or the ground")
func _strike(w: Vector2) -> void: var k := armed; armed = ""; g.aim = Map.local(w.x, w.y, maxf(0, Map.height(w.x, w.y))); g.use_ability(k); ui_t = 0
func buy(ty: String) -> void:
	var bad := Color(1, .69, .66)
	if not g.avail(0, ty): h.msg("No building left to supply it", bad); return
	if T.team_count(0) >= g.cap(0) * 1.25: h.msg("Unit limit reached", bad); return
	if g.sup[0] < T.cost[ty]: h.msg("Needs %d supply" % T.cost[ty], bad); return
	var b := {}; var bd := 1e18
	for s in g.spawn_points(0): var q := Vector2(s.x - x, s.z - z).length(); if q < bd: bd = q; b = s
	if b.is_empty(): h.msg("No flag or base left to deploy at", bad); return
	var r: Array = g.spawn_pos(ty, 0, b)
	if r.is_empty(): h.msg("No place to deploy it", bad); return
	T.pay(0, ty); var u: Ent = g.make_unit(ty, 0, r[0], r[1])
	if T.seats(u) > 0: T.load_squad(u, T.squad_size(ty))
	add_sel([u], g.key(KEY_SHIFT)); h.msg("%s deployed%s" % [u.d.n, " at " + b.n if u.dom == "ground" or u.dom == "heli" else ""])

# ---------------- input ----------------
func _gui_input(e: InputEvent) -> void: # the 3D view
	if e is InputEventMouseMotion:
		if drag.is_empty(): return
		if drag.has("rot"):
			if g.shot != null: g.shot.oy -= e.relative.x * .004; g.shot.op = clampf(g.shot.op - e.relative.y * .004, -1.2, 1.2)
			else: yaw -= e.relative.x * .005; pitch = clampf(pitch - e.relative.y * .004, -1.45, -.18)
		elif e.position.distance_to(drag.a) > 8: drag.box = true
		drag.b = e.position; return
	if not e is InputEventMouseButton: return
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT: if g.shot == null: drag = {a = e.position, b = e.position}
			MOUSE_BUTTON_MIDDLE: drag = {rot = true, b = e.position}
			MOUSE_BUTTON_RIGHT:
				if g.shot != null: drag = {rot = true, b = e.position}; return
				var t := _nearest(e.position, seen, 26); var w := _ground(e.position) if t == null else Vector2(t.pos.x + Map.ox, t.pos.z + Map.oz)
				if w != Vector2.INF: order(w, t)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				var f := .85 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.18
				if g.shot != null: g.shot.d = clampf(g.shot.d * f, 6, 120)
				else: d = clampf(d * f, 40, 26000)
		return
	var D := drag; drag = {}
	if e.button_index != MOUSE_BUTTON_LEFT or not D.has("a"): return
	if D.has("box"):
		var r := Rect2(D.a, e.position - D.a).abs()
		add_sel(g.live.filter(func(u): return selectable(u) and u.pos.distance_to(g.cam.position) < maxf(6000, d * 5) and r.has_point(h.proj(u.center()))), e.shift_pressed); return
	if armed != "":
		var w := _ground(e.position)
		if w != Vector2.INF: _strike(w)
		return
	var u := _nearest(e.position, selectable, 26); add_sel([u] if u != null else [], e.shift_pressed)
func _to_world(p: Vector2) -> Vector2: return vc + (p / tmap.size - Vector2(.5, .5)) * vspan
func _clamp_view() -> void: var m := maxf(0, maxf(Map.hx, Map.hz) - vspan / 2); vc = vc.clamp(Vector2(-m, -m), Vector2(m, m)); map_t = 0
func _map_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if drag.has("pan"): vc -= e.relative / tmap.size * vspan; _clamp_view()
		elif drag.has("m") and e.position.distance_to(drag.m) > 8: drag.mbox = true
		if drag.has("m"): drag.n = e.position; map_t = 0
		return
	if not e is InputEventMouseButton: return
	var w := _to_world(e.position); var near := 9 * vspan / tmap.size.x
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT: drag = {m = e.position, n = e.position}
			MOUSE_BUTTON_MIDDLE: drag = {pan = true}
			MOUSE_BUTTON_RIGHT: var t := _near_world(w, seen, near); order(w if t == null else Vector2(t.pos.x + Map.ox, t.pos.z + Map.oz), t)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN: var n := clampf(vspan * (.8 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.25), 4000, 2 * maxf(Map.hx, Map.hz)); vc = w + (vc - w) * n / vspan; vspan = n; _clamp_view()
		return
	var D := drag; drag = {}; map_t = 0
	if e.button_index != MOUSE_BUTTON_LEFT or not D.has("m"): return
	if D.has("mbox"):
		var a := _to_world(D.m); var r := Rect2(a, w - a).abs(); add_sel(g.live.filter(func(u): return selectable(u) and r.has_point(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz))), e.shift_pressed); return
	if armed != "": _strike(w); return
	var u := _near_world(w, selectable, near)
	if u != null: add_sel([u], e.shift_pressed)
	else: look(w.x, w.y)
func keydown(k: Key) -> void:
	var ctrl := Input.is_key_pressed(KEY_CTRL)
	if k >= KEY_1 and k <= KEY_9:
		if ctrl: groups[k] = sel.duplicate(); h.msg("Group %d: %d units" % [k - KEY_0, sel.size()]); return
		var L: Array = groups.get(k, []).filter(selectable)
		if L.is_empty(): return
		add_sel(L, g.key(KEY_SHIFT)); var now := Time.get_ticks_msec()
		if gk[0] == k and now - gk[1] < 500: find()
		gk = [k, now]; return
	if ctrl: return
	match k:
		KEY_Z: arm("z")
		KEY_X: arm("x")
		KEY_V: arm("v")
		KEY_M: big = not big
		KEY_N: AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		KEY_EQUAL, KEY_KP_ADD: speed = mini(4, speed * 2)
		KEY_MINUS, KEY_KP_SUBTRACT: speed = maxi(1, speed / 2)
		KEY_F: find()
		KEY_H: hold()
		KEY_R: release()
		KEY_B: go_home()
		KEY_G: unload()
		KEY_ENTER, KEY_KP_ENTER: if sel.size() == 1: possess(sel[0])
	ui_t = 0

# ---------------- drawing ----------------
func _process(dt: float) -> void:
	if g == null: return
	visible = g.state == "cmd"
	if not visible: return
	if sel.any(func(e): return not selectable(e)): sel = sel.filter(selectable); ui_t = 0
	for p in pings: p[1] -= dt
	pings = pings.filter(func(p): return p[1] > 0); panel.visible = g.shot == null; tmap.visible = g.shot == null
	var s := minf(size.x - 420, size.y - 100) if big else 400.0; tmap.size = Vector2(s, s); tmap.position = Vector2(size.x - s - 14, size.y - s - 14)
	ui_t -= dt; map_t -= dt
	if ui_t <= 0: ui_t = .3; _refresh()
	if map_t <= 0: map_t = .1; tmap.queue_redraw()
	queue_redraw()
func _draw() -> void:
	if g == null or g.shot != null: return
	for p in g.points:
		var q: Vector2 = h.proj(g.ppos(p) + Vector3(0, 24, 0))
		if q != Vector2.INF and g.ppos(p).distance_to(g.cam.position) < 40000: h.tx(q, p.n, 14, g.TEAMCSS[p.owner].lightened(.35) if p.owner >= 0 else h.INK, HORIZONTAL_ALIGNMENT_CENTER, 300, self)
	for e in g.live:
		if not e.unit or not (e.team == 0 or seen(e)) or e.pos.distance_to(g.cam.position) > maxf(9000, d * 5): continue
		var q: Vector2 = h.proj(e.center() + Vector3(0, e.r + 2, 0))
		if q == Vector2.INF: continue
		draw_colored_polygon(PackedVector2Array([q + Vector2(0, 5), q + Vector2(-6, -6), q + Vector2(6, -6)]), g.TEAMCSS[e.team])
		if sel.has(e): draw_arc(q, 12, 0, TAU, 20, SEL, 2, true); draw_rect(Rect2(q.x - 14, q.y - 21, 28, 4), Color(0, 0, 0, .6)); draw_rect(Rect2(q.x - 14, q.y - 21, 28 * e.hp / e.d.hp, 4), Color(.5, .83, .42))
	h.draw_leads(self)
	for p in pings: var q: Vector2 = h.proj(Map.local(p[0].x, p[0].y, maxf(0, Map.height(p[0].x, p[0].y)))); if q != Vector2.INF: draw_arc(q, 10 + p[1] * 40, 0, TAU, 32, p[2], 2.5, true)
	if drag.has("box"): var r := Rect2(drag.a, drag.b - drag.a).abs(); draw_rect(r, Color(.62, .85, 1, .14)); draw_rect(r, Color(.62, .85, 1, .9), false, 1.5)
func _draw_map() -> void:
	var r := Rect2(Vector2.ZERO, tmap.size); h.draw_map(tmap, r, vc.x, vc.y, vspan, true); var k := tmap.size.x / vspan; var at := func(wx: float, wz: float) -> Vector2: return (Vector2(wx, wz) - vc) * k + tmap.size / 2
	for u in sel:
		var a: Vector2 = at.call(u.pos.x + Map.ox, u.pos.z + Map.oz)
		if not u.ord.is_empty() and u.ord.done < 0: var o: Dictionary = u.ord; tmap.draw_line(a, at.call(o.tgt.pos.x + Map.ox, o.tgt.pos.z + Map.oz) if o.tgt != null else at.call(o.x, o.z), Color(1, .43, .35, .75) if o.tgt != null else Color(.62, .96, .62, .6), 1.4, true)
		tmap.draw_arc(a, 6.5, 0, TAU, 16, SEL, 1.6, true)
	var c: Vector2 = at.call(x, z); var f := Vector2(sin(yaw), cos(yaw)); var s := Vector2(-f.y, f.x); tmap.draw_polyline(PackedVector2Array([c + f * 11 + s * 9, c, c + f * 11 - s * 9]), Color.WHITE, 1.8, true)
	if drag.has("mbox"): tmap.draw_rect(Rect2(drag.m, drag.n - drag.m).abs(), Color(.62, .85, 1, .9), false, 1.5)
