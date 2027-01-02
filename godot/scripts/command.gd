extends Control
# Commander mode: you run Blue from above while an AI commander runs Red. g.state is "cmd" while commanding and "play"
# while you control one unit yourself. auto: 0 strict, 1 balanced, 2 free (your AI commander fills the gaps).
const AUTON := [["Strict", "Units only do what you order. Without orders they hold and defend themselves."], ["Balanced", "Units stay where you send them. Without orders some guard the flag they are at, the others go and take the next one. Artillery stays at your flags and bases."], ["Free", "Your AI commander runs the war and its strikes. Your orders still come first."]]
const SHORT := {lcu = "Landing craft", rboat = "River boats", usv = "Sea drones", inf = "Infantry", tank = "Tanks", spg = "Artillery", aa = "Air def.", mlrs = "Rockets", hmv = "Trucks", apc = "APCs", uh60 = "Airlift", ch47 = "Chinooks", f22 = "F-22", f18 = "F/A-18", sr71 = "SR-71", mc130 = "MC-130", heli = "Attack h.", jet = "Fighters", bomber = "Bombers", ship = "Ships", fpv = "Drones", jam = "Jammers", dradar = "Radars", kam = "Kamikaze", uav = "Spy", aew = "Small AWACS", uavl = "Large spy", awacs = "AWACS", cv = "Carriers", cargo = "Transports", cas = "Attack pl.", lfgt = "Light f.", hfgt = "Heavy f.", sbomb = "Fast bomb.", snip = "Snipers", scout = "Scouts", crz = "Cruise m.", kamj = "Jet drones", dti = "DTI-1G", d11a = "D11A", phl3 = "PHL-03", rm70 = "RM-70"}
const STR := {x = "Recon", v = "Cruise"}
const FIRE := {art = "Artillery", air = "Air strike", spy = "Spy drone"}
const SEL := Color(1, .89, .48)
var g; var h; var T
var x := 0.0; var z := 0.0; var y := 0.0; var d := 900.0; var yaw := 0.0; var pitch := -.8 # camera focus in world metres
var speed := 1; var sel: Array = []; var armed := ""; var drops: Array = []; var auto := 1; var reinf := true; var groups := {}
var mouse_at := Vector2.INF; var hover: Ent = null; var tags := {}; var tag_t := 0.0; var small := [] # unit under the mouse; what is written next to the units on the big map; the small map's view while the big one is open
var routes := {}
var fol: Ent = null; var f_yaw := 0.0; var f_off := 0.0; var f_z := 1.0; var f_in := true; var was := [900.0, -.8] # the unit the camera follows, smoothed heading, turned by the player, zoom, on the small map; the view before that
var foe: Ent = null; var tip: PanelContainer; var tip_t := 0.0; var q_t := 0.0; var q_s := "" # enemy under the mouse; first hint; how many guns reach the mouse
var vc := Vector2.ZERO; var vspan := 90000.0; var big := false; var drag := {}; var ui_t := 0.0; var map_t := 0.0; var pings: Array = []; var gk := [KEY_NONE, 0]
var panel: PanelContainer; var tmap: Control; var bt := {}; var l_sel: Label; var l_sub: Label; var l_auto: Label; var l_sup: Label

func setup(game, hud, tr) -> void:
	g = game; h = hud; T = tr; set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = hud.theme; hide(); _panel()
	tmap = Control.new(); tmap.clip_contents = true; add_child(tmap); tmap.draw.connect(_draw_map); tmap.gui_input.connect(_map_input); g.sand.setup(h); g.ros.setup(self); mouse_force_pass_scroll_events = false; h.keep_wheel(self)

# ---------------- panel ----------------
func _b(par: Control, id: String, t: String, f: Callable, toggle := false) -> void:
	var b := Button.new(); b.text = t; b.focus_mode = FOCUS_NONE; b.toggle_mode = toggle; b.clip_text = true; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.custom_minimum_size.y = 28; b.add_theme_font_size_override("font_size", 14)
	for s in [["normal", Color(1, 1, 1, .08)], ["hover", Color(1, 1, 1, .2)], ["pressed", h.KH], ["hover_pressed", h.KH], ["disabled", Color(1, 1, 1, .03)]]: b.add_theme_stylebox_override(s[0], h._sb(s[1], 5, 4))
	for c in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(c, Color(.1, .1, .06))
	b.pressed.connect(func(): f.call(); ui_t = 0); par.add_child(b); bt[id] = b
func _grid(par: Control, n: int) -> GridContainer: var c := GridContainer.new(); c.columns = n; par.add_child(c); return c
func _wrap(t: Label) -> Label: t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 330; return t
func _panel() -> void:
	panel = PanelContainer.new(); panel.add_theme_stylebox_override("panel", h._sb(h.PANEL, 8, 12)); add_child(panel); panel.position = Vector2(14, 8); var v := VBoxContainer.new(); v.custom_minimum_size.x = 330; panel.add_child(v)
	l_sel = h._lab("", 20, h.INK); l_sel.clip_text = true; v.add_child(l_sel); l_sub = _wrap(h._lab("", 14)); l_sub.custom_minimum_size.y = 40; v.add_child(l_sub)
	var o := _grid(v, 3); _b(o, "hold", g.opt.t("{H}  Hold"), hold); _b(o, "pat", g.opt.t("{Y}  Patrol"), patrol, true); _b(o, "rel", "Act freely", release); _b(o, "home", g.opt.t("{B}  Base, repair"), go_home); _b(o, "unl", g.opt.t("{G}  Unload"), load_or_unload); _b(o, "pos", "Enter  Control", func(): if sel.size() == 1: possess(sel[0])); _b(o, "find", g.opt.t("{F}  Find"), find); _b(o, "shell", g.opt.t("{K}  Tanks shell"), shell); _b(o, "lift", g.opt.t("{P}  Airlift"), airlift, true); _b(o, "esc", "Escort", escort); bt.esc.toggle_mode = true; bt.esc.tooltip_text = "Protects another unit and stays with it. Fighters go with any plane or helicopter, destroyers and river boats with ships and landing craft, attack helicopters with helicopters, vehicles and boats, vehicles with vehicles. Select the escorts, press this and click the unit to protect. Or select a bomber, transport plane, carrier or landing craft alone: the two nearest free escorts come"; bt.lift.tooltip_text = "A transport plane takes the selected vehicles and soldiers from an airbase to where you click: by parachute, or to another airbase of yours"
	_b(o, "form", g.cvy.SHAPES[0], formation); bt.form.tooltip_text = "How ground units that get one order together drive: at the speed of the slowest, waiting for each other, in a column on roads and in this shape in open country and where they arrive. Press for the next shape"; _b(o, "fol", g.opt.t("{C}  Follow"), follow, true); _b(o, "off", "Straight on", offroad, true); _b(o, "ret", "Retire", retire); _b(o, "up", "Upgrade", upgrade); _b(o, "how", "F1  Help", func(): h.howto.open("Commander"))
	bt.unl.tooltip_text = "Load: selected soldiers get into the selected or the nearest truck, APC or transport helicopter, and a transport selected alone picks up the nearest soldiers. It comes to them when they are far away. You can also right-click a transport with soldiers selected. Unload: everybody gets out"
	bt.hold.tooltip_text = "They stay exactly here and shoot at what comes in range, until you give another order or press Act freely"; bt.pat.tooltip_text = "Then click a place: they keep moving around in the area there, fight what they meet and never leave it for good. Soldiers 250 m around it, vehicles 600 m, helicopters 2.5 km, ships 3 km, jets 9 km"
	bt.ret.tooltip_text = "Sends the selected units home for good and makes room for better ones. You get back 60% of the price next to a base or flag of yours, 30% elsewhere, less when they are damaged. Press twice"; bt.up.tooltip_text = "Hands in selected Cold War units whose modern type is researched and builds the modern one: you pay the difference. It starts at the nearest base or flag and takes over the order. Press twice"
	bt.fol.tooltip_text = "The camera flies behind the selected unit and stays with it. Middle mouse button turns it, wheel zooms. Press again to stop"; bt.off.tooltip_text = "Planes and helicopters: straight to the target, also past enemy missiles. Without it they stay 1.5 km outside the reach of all air defence you know of, until they fight. Ground units: straight to the target, not along the roads. The way is shorter, but on roads they drive a quarter faster, and rivers without a bridge are crossed very slowly. Press again for roads"
	v.add_child(h._lab("When they have no orders", 14)); var a := _grid(v, 3)
	for i in 3: _b(a, "a%d" % i, AUTON[i][0], func(): set_auto(i), true)
	l_auto = _wrap(h._lab("", 13)); l_auto.custom_minimum_size.y = 36; v.add_child(l_auto)
	v.add_child(h._lab("Select all of one kind, in the area the map shows", 14)); var ty := _grid(v, 4); _b(ty, "t*", "All", func(): pick_type("*")); bt["t*"].tooltip_text = "Selects every unit of yours inside the area of the map at the lower right. Zoom that map out with the wheel to get more of them"
	for k in g.ALL: _b(ty, "t" + k, SHORT[k], func(): pick_type(k)); bt["t" + k].add_theme_font_size_override("font_size", 12); bt["t" + k].custom_minimum_size.y = 24
	l_sup = h._lab("", 16, h.INK); v.add_child(l_sup); var by := _grid(v, 2); _b(by, "buy", g.opt.t("{I}  Deploy units"), func(): deploy()); bt.buy.tooltip_text = "Choose a unit, then click the flag or base where it should start. Building takes 10 to 90 seconds. Units in the reserve start at once and replace losses"
	_b(by, "reinf", "Auto-reinforce", func(): reinf = not reinf; g.hq.ask("reinf", [reinf]), true); bt.reinf.tooltip_text = "While this is on, new units are built by themselves with your supply until the army is complete. Turn it off to choose every unit yourself"; var tw := _grid(v, 3); _b(tw, "army", g.opt.t("{O}  Units"), func(): h.army.toggle()); _b(tw, "tech", g.opt.t("{U}  Research"), func(): h.toggle_tech()); _b(tw, "fort", g.opt.t("{L}  Defences"), func(): h.fort.toggle())
	v.add_child(h._lab("Strikes: press one, then click the target", 14)); var fi := _grid(v, 3)
	fi.columns = 4
	for k in ["art", "air"]: _b(fi, "s" + k, FIRE[k], func(): call_fire(k), true)
	_b(fi, "plan", g.opt.t("{F2}  Plan"), func(): h.plan.toggle()); bt.plan.tooltip_text = "Plan an attack with cruise missiles, anti-ship missiles, guided rockets and other missiles: choose the targets, say how many missiles each one gets, then launch everything together"
	_b(fi, "raid", g.opt.t("{F3}  Raid"), func(): h.raid.toggle()); bt.raid.tooltip_text = "Kamikaze drones against a list of targets: every target gets one drone in turn, again and again, until you stop it. The trucks load by themselves. The selected trucks take part, or all of them"
	_b(fi, "trip", g.opt.t("{F5}  Flight"), func(): h.flights.toggle()); bt.trip.tooltip_text = "Transport helicopters carry soldiers from flag to flag: click the flags in the order they should be taken. Empty ones load at a base first. They land, wait until the flag is taken, pick the soldiers up again and fly on"
	_b(fi, "sort", g.opt.t("{F6}  Strike"), func(): h.strike.toggle()); bt.sort.tooltip_text = "A whole attack from the air in one window: mark the targets, choose the planes, their loadout and the escorts. The planes are built, wait for each other, fly there in formation and come home"
	bt.sart.tooltip_text = "Your free howitzers, rocket launchers and ships in range fire a salvo at the place or enemy you click. With units selected only those fire, tanks too. Then they go back to what they did"
	bt.sair.tooltip_text = "The two nearest free planes or attack helicopters attack the enemy you click, or search around the place. With aircraft selected those are sent"
	var s := _grid(v, 3)
	for k in STR: _b(s, "s" + k, STR[k], func(): arm(k), true)
	_b(s, "sspy", FIRE.spy, func(): call_fire("spy"), true); bt.sspy.tooltip_text = "Light spy drones look after themselves: they go where enemies are and where your artillery shoots. Press this only to keep one over a place of your choice. Click the same place again and they choose for themselves"
	var sp := _grid(v, 4); _b(sp, "still", "Pause", func(): g.net.toggle(), true)
	bt.still.tooltip_text = "Stops the battle. You can still look around, give orders and buy units."
	for k in [1, 2, 4]: _b(sp, "x%d" % k, "%d×" % k, func(): if pace(k) and g.still: g.net.toggle(), true)
func pace(k: int) -> bool: # with two players only the PC that calculates the battle decides
	ui_t = 0; if g.net.guest: h.msg("Only the host changes the speed", Color(1, .69, .66)); return false
	speed = k; return true
func fast(i: int) -> void: # keys 1, 2, 3: normal, 2x, 4x
	if pace([1, 2, 4][i - 1]): if g.still and g.state == "cmd": g.net.toggle()
func faster(d_: int) -> void: pace(clampi(speed * 2 if d_ > 0 else speed / 2, 1, 4)) # + and -
func retire() -> void: h.msg(g.ros.press("retire")) # the button and Delete
func upgrade() -> void: h.msg(g.ros.press("up"))
func deploy() -> void: # the button and I
	if g.sand.on(): g.sand.toggle()
	else: h.army.toggle("new")
func keys_changed() -> void: # the player chose other keys
	for q in [["hold", "{H}  Hold"], ["pat", "{Y}  Patrol"], ["home", "{B}  Base, repair"], ["find", "{F}  Find"], ["shell", "{K}  Tanks shell"], ["lift", "{P}  Airlift"], ["tech", "{U}  Research"], ["fort", "{L}  Defences"], ["army", "{O}  Units"], ["buy", "{I}  Deploy units"], ["fol", "{C}  Follow"], ["plan", "{F2}  Plan"], ["raid", "{F3}  Raid"], ["trip", "{F5}  Flight"]]: bt[q[0]].text = g.opt.t(q[1])
func _refresh() -> void:
	var by := {}; var cnt := {}; var tot := 0
	for u in sel: by[u.type] = by.get(u.type, 0) + 1
	for e in g.live: if selectable(e): cnt[e.type] = cnt.get(e.type, 0) + 1; tot += 1
	if sel.is_empty(): l_sel.text = "Nothing selected"; l_sub.text = "Drag a box or click a unit, on the ground or on the map. Right-click gives orders."
	elif sel.size() == 1:
		var u: Ent = sel[0]; l_sel.text = u.d.n; var s: String = doing(u)[0]
		l_sub.text = "%d%% health · %d km/h · %s%s" % [ceili(u.hp / u.d.hp * 100), h.kmh(u), s, " · %d on board" % u.cargo.size() if not u.cargo.is_empty() else " · %d drones, reach %s" % [u.ammo[0], h.km(u.w[0].rng)] if u.kin == "kam" else " · " + g.lit.line(u) if u.type == "fpv" and g.lit.line(u) != "" else ""] + (" · off-road" if u.off else "")
	else: l_sel.text = "%d units" % sel.size(); l_sub.text = " · ".join(g.ORDER.filter(func(k): return by.has(k)).map(func(k): return "%d %s" % [by[k], SHORT[k]])) + (" · %d go off-road" % sel.filter(func(u): return u.off).size() if sel.any(func(u): return u.off) else "")
	bt.fol.disabled = sel.is_empty() and fol == null; bt.fol.set_pressed_no_signal(fol != null); var gr := sel.filter(func(u): return u.dom in ["ground", "jet", "heli"]); bt.off.disabled = gr.is_empty(); bt.off.set_pressed_no_signal(not gr.is_empty() and gr.all(func(u): return (u.off if u.dom == "ground" else u.direct)))
	for k in FIRE: bt["s" + k].set_pressed_no_signal(armed == k)
	for k in ["hold", "pat", "rel", "home", "unl", "find"]: bt[k].disabled = sel.is_empty()
	bt.unl.text = g.opt.t("{G}  Load" if wants_load() else "{G}  Unload")
	bt.esc.set_pressed_no_signal(armed == "escort"); bt.form.text = g.cvy.SHAPES[g.cvy.shape]; bt.pat.set_pressed_no_signal(armed == "patrol"); var old: Array = sel.filter(g.ros.modern)
	bt.ret.disabled = sel.is_empty(); bt.ret.text = "Sure? +%d" % g.ros.total(sel) if g.ros.ask == "retire" else "Retire"; bt.up.disabled = old.is_empty(); bt.up.text = "Sure? −%d" % g.ros.cost(old) if g.ros.ask == "up" else "Upgrade"
	bt.lift.disabled = sel.is_empty(); bt.lift.set_pressed_no_signal(armed == "lift"); bt.pos.disabled = sel.size() != 1 or g.hq.two or g.net.on; l_auto.text = AUTON[auto][1]; l_sup.text = "Supply %d · units %d/%d" % [int(g.sup[0]), T.team_count(0), g.cap(0)] + (" (+%d)" % g.yard.coming(0) if g.yard.coming(0) > 0 else "") + (" · +%.1f/s" % g.tech.income(0) if g.tech.on() else "")
	if g.ros.draft > 0: l_sup.text = "Starting supply %d · units %d/%d" % [int(g.sup[0]), T.team_count(0) + g.yard.coming(0), g.cap(0)]
	if g.sand.on(): l_sup.text = "Everything is free"
	bt.reinf.visible = not g.sand.on()
	for i in 3: bt["a%d" % i].set_pressed_no_signal(auto == i)
	for k in [1, 2, 4]: bt["x%d" % k].set_pressed_no_signal(speed == k and not g.still)
	bt.still.set_pressed_no_signal(g.still)
	bt.reinf.set_pressed_no_signal(reinf); bt.tech.visible = g.tech.on(); bt.fort.visible = g.fort.on(); bt["t*"].text = "All %d" % tot
	for k in g.ALL:
		var b: Button = bt["t" + k]; b.visible = cnt.has(k); if not b.visible: continue
		b.text = "%s %d" % [SHORT[k], cnt[k]]; b.tooltip_text = "%s: you have %d. Selects those inside the area of the map at the lower right, for example to send them all with one right click. Zoom the map out to get more of them. Shift adds them to the selection" % [g.udef(0, k).n, cnt[k]]
	for k in STR: bt["s" + k].text = "%s  %s%s" % [g.opt.t("{%s}" % k.to_upper()), STR[k], "  %ds" % ceili(g.abil[k]) if g.abil[k] > 0 else ""]; bt["s" + k].disabled = not g.tech.strike_ok(0, k); bt["s" + k].set_pressed_no_signal(armed == k)

# ---------------- entering, leaving, direct control ----------------
func enter(first: bool) -> void:
	g.state = "cmd"; g.player = null; g.shot = null; armed = ""; drag = {}; fol = null; ui_t = 0; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	h._pickers()
	if not first: return
	_tip()
	sel = []; groups = {}; speed = 1; g.still = false; big = false; small = []; routes = {}; hover = null; var P: Dictionary = g.points[0]; var bn := -1
	for p in g.points:
		if p.owner != 0: continue
		var c: Vector3 = g.ppos(p); var n: int = g.live.filter(func(e): return selectable(e) and e.pos.distance_to(c) < 3000).size()
		if n > bn: bn = n; P = p
	yaw = g._face(0, g.ppos(P)); vspan = 90000.0; vc = Vector2(P.x, P.z); look(P.x, P.z, 600)
func look(wx: float, wz: float, dist := 0.0) -> void:
	unfollow()
	x = clampf(wx, 200 - Map.hx, Map.hx - 200); z = clampf(wz, 200 - Map.hz, Map.hs - 200); y = maxf(0, Map.height(x, z))
	if dist > 0: d = dist
	if absf(x - vc.x) > vspan * .45 or absf(z - vc.y) > vh() * .45: vc = Vector2(x, z); _clamp_view()
func possess(u: Ent) -> void:
	if not selectable(u): return
	if g.hq.two or g.net.on: h.msg("With two commanders nobody steers a unit himself yet"); return
	unfollow(); g.ops.step_out(u); g.still = false; g._origin(u.pos.x + Map.ox, u.pos.z + Map.oz); g.shot = null; g.player = u; u.is_player = true; g.stats.me = true; u.ord = {}; g.state = "play"; speed = 1; g.cam_yaw = u.yaw; g.cam_pitch = -.05 if u.dom == "jet" else -.12; g.zoom = 1; g.lock_c = null; g.lock_t = 0; g.out_t = 0
	h.big = false; h.span = 40000.0 if u.cls == "air" or u.dom == "sea" or u.dom == "jet" else 10000.0; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; h.msg(u.d.n + " · J returns to command")
func unpossess() -> void:
	var u: Ent = g.player
	if u != null: u.is_player = false; u.ord = {}; u.tgt = null; if u.op.has("auto"): u.op.auto = true
	if u != null: T.rethink(u); look(u.pos.x + Map.ox, u.pos.z + Map.oz, maxf(d, 500))
	enter(false)
	if u != null and selectable(u): sel = [u]
func follow() -> void: # the button and C: the camera flies behind the first selected unit
	if fol != null: unfollow(); return
	if sel.is_empty(): h.msg("Select a unit first, then the camera can follow it"); return
	was = [d, pitch]; fol = sel[0]; f_off = 0.0; f_z = 1.0; f_yaw = _behind(fol); pitch = -.2; g.shot = null; set_big(false); f_in = true; ui_t = 0
func unfollow() -> void:
	if fol != null: fol = null; d = was[0]; pitch = was[1]; ui_t = 0
func _behind(u: Ent) -> float: return _heading(u) + (PI if g.ops.inside(u) else 0.0) # a plane in a hangar is seen from the front
func _heading(u: Ent) -> float: return atan2(u.fwd.x, u.fwd.z) if u.dom == "jet" and not u.gnd else u.yaw
func _ride(dt: float) -> Ent: # moves the camera with the unit, or with the vehicle it sits in. null when it is lost: then the view stays where it was
	var v := fol; while v.in_v != null: v = v.in_v
	if not fol.alive or not v.alive: h.msg("%s is lost" % fol.d.n, Color(1, .69, .66)); fol = null; pitch = minf(pitch, -.18); ui_t = 0; return null
	f_off += g.ax(KEY_Q, KEY_E) * 1.4 * dt; f_yaw += angle_difference(f_yaw, _behind(v)) * minf(1, dt * 3 * (0 if g.still else speed)); yaw = f_yaw + f_off
	x = v.pos.x + Map.ox; z = v.pos.z + Map.oz; y = v.pos.y + v.d.camH + v.cy * .5; d = v.d.camD * f_z
	var now := absf(x - vc.x) < vspan * .45 and absf(z - vc.y) < vh() * .45 # the small map goes along
	if f_in and not now and not big and not drag.has("pan"): vc = Vector2(x, z); _clamp_view(); now = true
	f_in = now; return v
func camera(dt: float) -> void:
	if fol != null and not Input.is_key_pressed(KEY_CTRL) and [KEY_W, KEY_S, KEY_A, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT].any(func(k): return g.key(k)): unfollow()
	var v: Ent = _ride(dt) if fol != null else null
	if v == null: _fly(dt)
	var c: Vector3 = Map.local(x, z, y)
	if Vector2(c.x, c.z).length() > 4000: g._origin(x, z); c = Vector3(0, y, 0)
	var p: Vector3 = c - Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * d; if v != null: p = g.ops.view(v, p)
	p.y = maxf(p.y, Map.ghw(p) + (8.0 if v == null else 1.5)); g.cam.position = p; g.cam_dir = (c - p).normalized()
func _fly(dt: float) -> void: # the free camera
	if not Input.is_key_pressed(KEY_CTRL) and dt > 0:
		var v: float = d * 1.1 * (2.6 if g.key(KEY_SHIFT) else 1.0) * dt; var f: float = clampf(g.ax(KEY_W, KEY_S) + g.ax(KEY_UP, KEY_DOWN), -1, 1); var r: float = clampf(g.ax(KEY_D, KEY_A) + g.ax(KEY_RIGHT, KEY_LEFT), -1, 1); yaw += g.ax(KEY_Q, KEY_E) * 1.4 * dt
		x = clampf(x + (sin(yaw) * f - cos(yaw) * r) * v, 200 - Map.hx, Map.hx - 200); z = clampf(z + (cos(yaw) * f + sin(yaw) * r) * v, 200 - Map.hz, Map.hs - 200)
	y = lerpf(y, maxf(0, Map.height(x, z)), minf(1, dt * 4))

# ---------------- selection and orders ----------------
func dest(u: Ent) -> Vector2: # where it is going in world metres, INF when it stays. Never follows an enemy nobody sees
	var o := u.ord; if u.op.get("st", "") in ["inb", "final"]: return Vector2(u.op.b.pos.x + Map.ox, u.op.b.pos.z + Map.oz)
	if not o.is_empty():
		if o.tgt != null:
			if seen(o.tgt): return Vector2(o.tgt.pos.x + Map.ox, o.tgt.pos.z + Map.oz)
			var c = g.fog.contacts.get(o.tgt); return Vector2(c[0], c[1]) if c != null else Vector2.INF
		if o.pat > 0: return T.spot(o)
		return Vector2(o.x, o.z) if o.done < 0 else Vector2.INF
	if u.goal == Vector3.INF or (g.autonomy(g.me) == 0 and not u.rtb) or Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() < 150: return Vector2.INF
	return Vector2(u.goal.x + Map.ox, u.goal.z + Map.oz)
func way(u: Ent, D: Vector2) -> PackedVector2Array: # from the unit to D, along the road it takes
	var a := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var L := PackedVector2Array([a]); var R := PackedFloat64Array(); var from := 0
	if u.dom in ["ground", "sea"] and u.routed: R = u.path; from = u.pi
	elif u.dom == "sea" and g.still:
		if not routes.has(u) or routes[u][0] != D: routes[u] = [D, g.nav.route(u, D)]
		R = routes[u][1]
	elif u.dom == "ground" and g.still: # it looks for its road when the battle goes on; show it already
		if not routes.has(u) or routes[u][0] != D: routes[u] = [D, g.bri.way(a, D, u.off or (u.kin == "inf" and a.distance_to(D) <= 2000), u.kin == "inf", g.city.ban(0))[0]]
		R = routes[u][1]
	if u.dom in ["jet", "heli"] and u.tgt == null: var W: PackedVector2Array = g.awy.path(u); if W.size() > 1 and W[-1].distance_to(D) < 4000: L.append_array(W.slice(0, -1))
	for i in range(from, R.size() - 1, 2): L.append(Vector2(R[i], R[i + 1]))
	L.append(D); return L
func tint(u: Ent) -> Color: return Color(.72, .84, 1) if u.ord.is_empty() else Color(1, .43, .35) if u.ord.tgt != null else Color(1, .85, .4) if u.ord.ret else Color(.62, .96, .62) # own decision, attack, repair, move
func trace(o: CanvasItem, at: Callable, u: Ent, strong: bool) -> void: # its way on a map
	var D := dest(u); if D == Vector2.INF: return
	if strong and not u.ord.is_empty() and u.ord.pat > 0: var m: Vector2 = at.call(u.ord.x, u.ord.z); var r := m.distance_to(at.call(u.ord.x + u.ord.pat, u.ord.z)); if r > 7: o.draw_arc(m, r, 0, TAU, 64, Color(tint(u), .7), 1.4, true)
	var c := tint(u); var P := PackedVector2Array(); for q in (way(u, D) if strong else PackedVector2Array([Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz), D])): P.append(at.call(q.x, q.y))
	o.draw_polyline(P, Color(c, .95 if strong else .4), 2.2 if strong else 1.0, true); o.draw_arc(P[-1], 6 if strong else 3, 0, TAU, 16, Color(c, .95 if strong else .5), 2.0 if strong else 1.0, true)
func tag(o: CanvasItem, p: Vector2, u: Ent, S: Vector2) -> void: # name and what it is doing, next to the mouse
	var s: String = doing(u)[0]; var w := maxf(h.font.get_string_size(u.d.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, h.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x) + 20; var q := Vector2(p.x + 18 if p.x + 18 + w < S.x else p.x - 12 - w, clampf(p.y - 50, 4, S.y - 50))
	o.draw_rect(Rect2(q, Vector2(w, 46)), Color(.03, .05, .04, .88)); h.tx(q + Vector2(10, 19), u.d.n, 16, h.INK, HORIZONTAL_ALIGNMENT_LEFT, -1, o); h.tx(q + Vector2(10, 38), s, 14, tint(u) if not u.ord.is_empty() else h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, o)
func _trace3(u: Ent, strong: bool) -> void: # its way over the ground in the 3D view
	var D := dest(u); if D == Vector2.INF: return
	var P := way(u, D); var c := Color(tint(u), .9 if strong else .5); var inv: Transform3D = g.cam.global_transform.affine_inverse(); var last := Vector3.INF; var far := maxf(8000, d * 8); var left := 300
	for i in range(1, P.size()):
		var a := P[i - 1]; var b := P[i]; var n := clampi(ceili(a.distance_to(b) / clampf(d * .3, 60, 1500)), 1, 60)
		for j in range(0 if i == 1 else 1, n + 1):
			var w := a.lerp(b, float(j) / n); var q: Vector3 = inv * Map.local(w.x, w.y, maxf(0, Map.height(w.x, w.y)) + 1.5); left -= 1
			if last != Vector3.INF and (last.z < -2 or q.z < -2) and minf(last.length(), q.length()) < far:
				var s := last; var e := q; if s.z > -2: s = s.lerp(e, (s.z + 2) / (s.z - e.z))
				if e.z > -2: e = e.lerp(s, (e.z + 2) / (e.z - s.z))
				var A: Vector2 = g.cam.unproject_position(g.cam.global_transform * s); var B: Vector2 = g.cam.unproject_position(g.cam.global_transform * e)
				if Rect2(Vector2.ZERO, size).grow(4000).has_point(A) and Rect2(Vector2.ZERO, size).grow(4000).has_point(B): draw_line(A, B, c, 3.0 if strong else 1.6, true)
			last = q
		if left < 0: return
	var end: Vector2 = h.proj(Map.local(D.x, D.y, maxf(0, Map.height(D.x, D.y)))); if end != Vector2.INF: draw_arc(end, 11, 0, TAU, 24, c, 2.5, true); h.tx(end + Vector2(0, 30), place(D.x, D.y), 14, c.lightened(.4), HORIZONTAL_ALIGNMENT_CENTER, 300, self)
func place(wx: float, wz: float) -> String: # the nearest flag or base, and how far it is
	var b := {}; var bd := 1e18
	for L in [g.points, g.sites[0], g.sites[1]]: for p in L: var q: float = (p.x - wx) * (p.x - wx) + (p.z - wz) * (p.z - wz); if q < bd: bd = q; b = p
	return b.n if bd < 1e6 else "%s, %s" % [b.n, h.km(sqrt(bd))]
func doing(u: Ent) -> Array: # [text, wait | move | fight]
	var hl: Array = g.haul.doing(u); if not hl.is_empty(): return hl
	var sk: Array = g.stk.say(u); if not sk.is_empty(): return sk
	if not u.op.is_empty(): return g.ops.doing(u)
	var pj: Dictionary = g.pln.job(u); if not pj.is_empty(): return ["Launching in %d s, planned attack" % maxi(0, ceili(pj.at - g.match_t)), "fight"]
	var rd: Array = g.raid.say(u); if not rd.is_empty(): return rd
	var fl: Array = g.flt.say(u); if not fl.is_empty(): return fl
	if g.mis.jobs.has(u): return ["Fire mission, %d rounds left" % g.mis.jobs[u].n, "fight"]
	if u.job.has("drop"): return ["Waits here for its soldiers or an order, then back to base in %d:%02d" % [maxi(0, int(u.job.drop - g.match_t)) / 60, maxi(0, int(u.job.drop - g.match_t)) % 60], "wait"]
	if u.job.has("seat"): return ["Picking up soldiers, %d of %d seats taken" % [u.cargo.size(), T.seats(u)], "move"]
	if u.ord.get("board") is Ent: return ["Going aboard " + u.ord.board.d.n, "move"]
	if u.ord.get("full", false): return ["Loaded, waiting for an order", "wait"]
	var o := u.ord; var au: int = g.autonomy(g.me); var foe: bool = u.tgt != null and u.tgt.alive and seen(u.tgt) and u.los and u.pos.distance_to(u.tgt.pos) < u.max_r
	if not o.is_empty():
		if o.esc != null: return ["Escorting " + o.esc.d.n, "move"]
		if o.ret: return ["Repairs at base" if o.done >= 0 else "Returning to base", "move"]
		if o.tgt != null and g.hld.say(u) != "": return ["%s: %s" % [o.tgt.d.n, g.hld.say(u)], "wait"]
		if o.tgt != null: return ["Outside the reach of %s, missiles loading or on their way" % o.tgt.d.n if g.sto.waits(u, o.tgt) else "Attacking " + o.tgt.d.n, "fight"]
		if o.pat > 0: return ["Patrol, fighting " + u.tgt.d.n if foe else "On patrol near " + place(o.x, o.z).get_slice(",", 0), "fight" if foe else "move"]
		if o.done < 0: return ["To %s, %s left" % [place(o.x, o.z).get_slice(",", 0), h.km(Vector2(u.pos.x + Map.ox - o.x, u.pos.z + Map.oz - o.z).length())], "move"]
		if g.pads.say(u) != "": return [g.pads.say(u), "wait"]
		var s := "Holding" if o.keep else "Guarding " + place(o.x, o.z).get_slice(",", 0) if T.lasts(o, u.team) else "Waiting there"; return [s + ", fighting" if foe else s, "fight" if foe else "wait"]
	if foe: return ["Fighting " + u.tgt.d.n, "fight"]
	if u.rtb and u.kin == "kam": # empty
		var to := ", then back to " + place(u.back.x, u.back.z).get_slice(",", 0) if not u.back.is_empty() else ""; return ["Loading drones, %d s%s" % [ceili(g.drn.RELOAD - u.wt), to], "wait"] if u.wt > 0 else ["Empty, to %s for new drones%s" % [T.home_base(u).get("n", "the base"), to], "move"]
	if g.pads.say(u) != "": return [g.pads.say(u), "wait" if u.pad.st == "down" else "move"]
	if u.rtb and u.men == 0 and u.cargo.is_empty() and u.dom == "heli" and u.pos.y - Map.ghw(u.pos) < 9: return ["Waiting at its base, it fetches nobody by itself", "wait"]
	if u.rtb and T.picks(u) and u.pos.y - Map.ghw(u.pos) < 9 and T.aims(u).is_empty(): return ["Waiting at its base, no flag to take", "wait"]
	if u.rtb: return ["Returning to base", "move"]
	if u.rest > g.match_t: return ["New, waits %d s for your order" % ceili(u.rest - g.match_t), "wait"]
	if au == 0: return ["Waiting for orders", "wait"]
	if au == 1 and not u.post.is_empty(): return ["Guarding " + u.post.n, "wait"]
	if T.rear(u) and u.goal != Vector3.INF: var c := place(u.goal.x + Map.ox, u.goal.z + Map.oz).get_slice(",", 0); return ["Stays near " + c, "wait"] if u.goal.distance_to(u.pos) < 80 else ["To " + c + ", stays there", "move"]
	if au == 1 and u.dom == "sea" and T.rests(u): return ["Keeping station", "wait"]
	return ["On its own, to " + u.goal_p.n if not u.goal_p.is_empty() else "Acting on its own", "move"]
func selectable(e: Ent) -> bool: return e.unit and e.dom != "drone" and e.team == g.me and e.alive and e.in_v == null and not e.is_player
func seen(e: Ent) -> bool: return e.team != g.me and e.alive and g.fog.known(e, g.me)
func add_sel(L: Array, keep: bool) -> void:
	if not keep: sel = []
	for e in L: if not sel.has(e): sel.append(e)
	if fol != null and not L.is_empty() and not sel.has(fol): fol = L[0]; f_yaw = _behind(fol); f_off = 0.0 # another unit was picked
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
func order(w: Vector2, tgt: Ent = null, beat := false) -> int: # beat: patrol around it
	if not sel.is_empty() and g.hq.ask("order", [w, g.hq.num(tgt), beat]): pings.append([w, .6, Color(1, .33, .27) if tgt != null else Color(.62, .96, .62)]); return sel.size()
	var L := sel.filter(selectable); var F: Dictionary = g.cvy.plan(L, w) if not beat else {}; var side := ceili(sqrt(L.size())); var n := 0; var dry := false; var empty := false; var isle := false; var shut := false
	if L.is_empty(): return 0
	for i in L.size():
		var u: Ent = L[i]; if u.type == "cargo" and u.cargo.is_empty(): empty = true; continue
		g.haul.leave_out(u); var p := w; var gap := 16.0 if u.dom == "ground" else 500.0 if u.dom == "sea" else 70.0
		if (tgt == null or u.cls == "air") and g.city.shut(u, Map.local(w.x, w.y)): shut = true; continue
		if tgt == null and L.size() > 1: p += Vector2(i % side - (side - 1) / 2.0, i / side - (side - 1) / 2.0) * gap
		if tgt == null and F.has(u): var fp: Vector2 = F[u][0]; if Map.height(fp.x, fp.y) >= .4 and Map.cell(fp.x, fp.y) & 16 and not Map.wet(Map.local(fp.x, fp.y)): p = fp
		if tgt == null and u.dom == "ground" and g.nav.isle(p.x, p.y) != g.nav.isle(u.pos.x + Map.ox, u.pos.z + Map.oz): isle = true; continue
		if tgt == null and u.dom == "sea" and not g.nav.boat(u): p = g.nav.anchor(u, p)
		if tgt == null and u.dom == "ground" and (Map.height(p.x, p.y) < .4 or Map.cell(p.x, p.y) & 16 == 0): dry = true; continue
		if beat: n += 1 if T.patrol(u, p) else 0; continue
		u.ord = T.order_at(p.x, p.y, tgt); u.ord.stay = true; if F.has(u): u.ord.grp = F[u][1]
		u.rtb = false; u.lk = 0; g.ops.recall(u); g.pick_goal(u); n += 1
	if n == 0: h.msg(g.opt.t("The plane is empty: select what it should carry, press {P}, then click where to") if empty else g.city.NO if shut else "Water in between: use a landing craft, a helicopter or a transport plane" if isle else "Ground units cannot go there" if dry else "No unit can take that order", Color(1, .69, .66))
	else: pings.append([w, .6, Color(1, .33, .27) if tgt != null else Color(.62, .96, .62)])
	ui_t = 0; map_t = 0; return n
func formation() -> void: g.cvy.shape = (g.cvy.shape + 1) % 4; g.hq.ask("shape", [g.cvy.shape]); h.msg("Ground units drive together: " + g.cvy.SHAPES[g.cvy.shape].to_lower() if g.cvy.shape < 3 else "Every ground unit drives by itself, at its own speed"); ui_t = 0
func escort() -> void: # the button: calls escorts for a carrier, bomber, transport ..., or the next click says whom the selected ones protect
	if armed == "escort": armed = ""; ui_t = 0; return
	var L := sel.filter(selectable); var A: Array = L.filter(g.cvy.able); var V: Array = L.filter(func(u): return not g.cvy.able(u) and u.kin != "inf")
	if L.is_empty(): h.msg("Select the escorts, or the unit they should protect", Color(1, .69, .66)); return
	if (A.is_empty() or not V.is_empty() or A.all(func(u): return u.type == "ship")) and g.hq.ask("escort"): return
	if not A.is_empty() and not V.is_empty(): # both are selected: shared out among them
		var n := 0; var k := 0
		for u in A: for i in V.size(): var v: Ent = V[(k + i) % V.size()]; if T.escort(u, v): n += 1; k += 1; break
		if n > 0: h.msg("%d escort%s on the way" % [n, "" if n == 1 else "s"]); ui_t = 0; map_t = 0; return
	if A.is_empty():
		for v in V: var k: int = T.call_escort(v, 2) if v.type == "cv" else g.cvy.call_up(v, 2); h.msg(g.cvy.say(v, k), Color.WHITE if k > 0 else Color(1, .69, .66))
		if V.is_empty(): h.msg("Soldiers do not escort: let them get into a carrier", Color(1, .69, .66))
		ui_t = 0; map_t = 0; return
	if A.all(func(u): return u.type == "ship"): # straight to the nearest carrier
		var C: Array = g.live.filter(func(e): return e.type == "cv" and e.team == g.me and e.alive); var n := 0
		for u in A: C.sort_custom(func(a, b): return a.pos.distance_squared_to(u.pos) < b.pos.distance_squared_to(u.pos)); if not C.is_empty() and T.escort(u, C[0]): n += 1
		if n > 0: h.msg("%d destroyer%s escorting" % [n, "" if n == 1 else "s"]); ui_t = 0; map_t = 0; return
	armed = "escort"; ui_t = 0; h.msg("Click the unit they should protect")
func _escort(v: Ent) -> void:
	armed = ""; ui_t = 0; map_t = 0; if v != null and g.hq.ask("cover", [v.id]): return
	var n := 0; if v != null: for u in sel: if selectable(u) and T.escort(u, v): n += 1
	h.msg("%d escort%s for %s" % [n, "" if n == 1 else "s", v.d.n] if n > 0 else "No unit of yours there" if v == null else "They cannot escort %s" % v.d.n, Color.WHITE if n > 0 else Color(1, .69, .66))
func wants_load() -> bool: # what G does: soldiers in the selection get in, a transport with soldiers lets them out, an empty one picks some up
	return sel.any(T.soldier) or (sel.any(T.lifts) and sel.all(func(u): return u.cargo.is_empty()))
func load_or_unload() -> void:
	if wants_load(): embark()
	else: unload()
const NEAR_T := 5000.0; const NEAR_S := 2000.0 # how far away transports and soldiers that are not selected may be
func embark() -> void:
	if g.hq.ask("embark"): return
	var S := sel.filter(T.soldier); var V := sel.filter(T.lifts); var near := func(a: Ent, L: Array) -> float: return L.reduce(func(m, q): return minf(m, T.far(a, q)), INF)
	if V.is_empty(): # the nearest transports, as many as it takes
		var A: Array = g.ents.filter(func(v): return v.team == g.me and not v.is_player and T.lifts(v) and T.room(v) > 0 and T.reachable(S[0], v) and near.call(v, S) < NEAR_T); A.sort_custom(func(a, b): return near.call(a, S) < near.call(b, S)); var k := S.size()
		for v in A: if k > 0: V.append(v); k -= T.room(v)
		if V.is_empty(): h.msg("No truck, APC or transport helicopter with a free seat within %s" % h.km(NEAR_T), Color(1, .69, .66)); return
	elif S.is_empty():
		S = g.ents.filter(func(u): return u.team == g.me and u.type == "inf" and T.soldier(u) and not u.ord.get("keep", false) and not u.ord.has("board") and near.call(u, V) < NEAR_S); S.sort_custom(func(a, b): return near.call(a, V) < near.call(b, V))
		if S.is_empty(): h.msg("No free soldiers within %s" % h.km(NEAR_S), Color(1, .69, .66)); return
		S = S.slice(0, V.reduce(func(m, v): return m + T.room(v), 0))
	aboard(S, V)
func aboard(S: Array, V: Array) -> int: # and says what happens
	if g.hq.ask("aboard", [V[0].id]): return S.size()
	var all: int = V.reduce(func(m, v): return m + maxi(0, T.room(v)), 0); var n: int = T.call_up(S, V); var nm: String = V[0].d.n if V.size() == 1 else "%d transports" % V.size()
	h.msg("%d soldier%s going aboard %s%s" % [n, "" if n == 1 else "s", nm, ", no seat for %d" % (S.size() - n) if n < S.size() else ""] if n > 0 else g.opt.t("%s: no free seat, {G} lets the soldiers out") % nm if all == 0 else "Water in between: use a helicopter or a landing craft", Color.WHITE if n > 0 else Color(1, .69, .66)); ui_t = 0; map_t = 0; return n
func _guard(f: Callable) -> bool: # right click on an own transport: soldiers get in; on an own ship: destroyers escort it, vehicles and soldiers board a landing craft. f finds the ship under the pointer
	if sel.any(T.soldier):
		var v: Ent = f.call(func(e): return e.team == 0 and T.lifts(e) and not e.is_player); if v != null: aboard(sel.filter(T.soldier), [v]); return true
	if sel.any(func(u): return selectable(u) and u.dom == "ground"):
		var b: Ent = f.call(func(e): return e.team == 0 and e.alive and g.nav.lander(e))
		if b != null:
			sail(b); return true
	var A := sel.filter(func(u): return selectable(u) and u.dom != "ground"); if A.is_empty(): return false
	var v: Ent = f.call(func(e): return e.team == 0 and e.alive and e.unit and e.dom != "ground" and not sel.has(e) and A.any(func(u): return g.cvy.pair(u, e))); if v == null: return false
	return cover(v) > 0
func sail(b: Ent) -> int: # the selected ones get on a landing craft
	if g.hq.ask("sail", [b.id]): return 1
	var k: int = g.nav.call_up(sel.filter(selectable), b); h.msg("%d unit%s going aboard %s" % [k, "" if k == 1 else "s", b.d.n] if k > 0 else "No room left on %s" % b.d.n if k == 0 else "No beach near them", Color.WHITE if k > 0 else Color(1, .69, .66)); ui_t = 0; map_t = 0; return k
func cover(v: Ent) -> int: # the selected ones protect it
	if g.hq.ask("cover", [v.id]): return 1
	var n := 0; for u in sel: if selectable(u) and T.escort(u, v): n += 1
	if n > 0: h.msg("%d escort%s for %s" % [n, "" if n == 1 else "s", v.d.n]); ui_t = 0; map_t = 0
	return n
func hold() -> void:
	if g.hq.ask("hold"): return
	for u in sel: T.hold(u)
	h.msg("Holding position until you give another order")
func patrol() -> void: # the button and Y: the next click says where
	if sel.is_empty(): h.msg("Select units first, then click the place they should patrol"); return
	armed = "" if armed == "patrol" else "patrol"; if armed != "": h.msg("Click the middle of the area they should patrol")
func _patrol(w: Vector2) -> void:
	armed = ""; var n := order(w, null, true); if n > 0: h.msg("%d unit%s on patrol near %s" % [n, "" if n == 1 else "s", place(w.x, w.y).get_slice(",", 0)])
func shell() -> void: # tanks that stop as soon as an ordered target is in artillery reach and shell it from there
	var L := sel.filter(func(u): return u.type == "tank"); if L.is_empty(): h.msg("Select tanks first"); return
	if g.hq.ask("shell"): return
	var v: bool = not L.all(func(u): return u.shell); for u in L: u.shell = v
	h.msg("%d tanks: attack orders are carried out as artillery" % L.size() if v else "%d tanks: attack orders are carried out directly" % L.size())
func release() -> void:
	if g.hq.ask("release"): return
	for u in sel: u.ord = {}; u.post = {}; T.rethink(u)
	h.msg("Units decide for themselves" if auto > 0 else "Orders cleared. In Strict they wait for new ones")
func go_home() -> void:
	if g.hq.ask("home"): return
	for u in sel:
		if u.dom == "jet":
			if u.op.is_empty(): u.ord = {}; g.ops.home(u)
			continue
		var b: Dictionary = T.home_base(u)
		if not b.is_empty(): var p: Vector3 = T.repair_point(u, b); u.ord = T.order_at(p.x + Map.ox, p.z + Map.oz, null, true); g.pick_goal(u)
	h.msg("Returning to base")
func unload() -> void:
	if g.hq.ask("unload"): return
	var n := 0; var high := false
	for u in sel:
		T.call_off(u); if u.cargo.is_empty(): continue
		if u.type == "cargo" and u.op.is_empty() and g.haul.agl(u) > 120: u.job = {out = 0.0, all = true}; n += u.cargo.size(); continue
		if T.can_unload(u): n += T.unload_all(u)
		else: high = true
	h.msg("%d units leave the transport" % n if n > 0 else "Helicopters unload where you send them" if high else "No passengers in the selection")
func offroad() -> void:
	if g.hq.ask("offroad"): return
	var A := sel.filter(func(u): return u.dom in ["jet", "heli"]); if not A.is_empty(): g.awy.turn_direct(A); map_t = 0
	var L := sel.filter(func(u): return u.dom == "ground"); if L.is_empty() and A.is_empty(): h.msg("Select aircraft or ground units first")
	if L.is_empty(): return
	var on: bool = not L.all(func(u): return u.off); routes = {}
	for u in L: u.off = on; u.routed = false; u.path = PackedFloat64Array() # it turns at once
	h.msg("%d unit%s: %s" % [L.size(), "" if L.size() == 1 else "s", "straight across country" if on else "by road"]); map_t = 0
func find() -> void: if not sel.is_empty(): look(sel[0].pos.x + Map.ox, sel[0].pos.z + Map.oz)
func set_auto(i: int) -> void:
	auto = i; if g.hq.ask("auto", [i]): return
	for u in g.live: if selectable(u) and u.ord.is_empty(): T.rethink(u)
func pick_type(k: String) -> void:
	var r := Rect2(vc - Vector2(vspan, vh()) / 2, Vector2(vspan, vh()))
	add_sel(g.live.filter(func(u): return selectable(u) and (k == "*" or u.type == k) and r.has_point(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz))), g.key(KEY_SHIFT))
	if sel.is_empty(): h.msg("None in the area the map shows. Zoom the map out with the wheel", Color(1, .69, .66))
func call_fire(k: String) -> void: # artillery or air strike: the next click says where
	if armed == k: armed = ""; return
	armed = ""; if k == "art": var no: String = g.mis.none(sel); if no != "": h.msg(no, Color(1, .69, .66)); return
	armed = k; h.msg("Click the target on the map or the ground")
func arm(k: String) -> void:
	if not g.tech.strike_ok(g.me, k): h.msg("%s has to be researched first (U)" % STR[k], Color(1, .69, .66)); return
	if g.abil[k] > 0: h.msg("%s ready in %d s" % [STR[k], ceili(g.abil[k])], Color(1, .69, .66)); return
	armed = "" if armed == k else k
	if armed != "": h.msg("Click the target on the map or the ground")
func disarm() -> bool: # right click
	if armed == "": return false
	if g.rfx.back(): return true
	armed = ""; ui_t = 0; map_t = 0; return true
func airlift() -> void: # the next click says where to
	if sel.is_empty(): h.msg("Select the vehicles and soldiers first"); return
	armed = "" if armed == "lift" else "lift"; drops = []; if armed != "": h.msg("Click where they should land: dry ground or one of your airbases. Shift + click for several places, a normal click for the last one")
func _lift(w: Vector2, more := false) -> void: # more: Shift is held, another place follows
	drops.append(w); ui_t = 0; map_t = 0; pings.append([w, .6, Color(.62, .85, 1)])
	if more: h.msg("Place %d. Shift + click for another one, a normal click for the last one" % drops.size()); return
	armed = ""; if not g.hq.ask("lift", [drops]): h.msg(g.haul.call_up(sel, drops))
	drops = []
func _strike(w: Vector2, t: Ent = null) -> void: # t: the enemy under the mouse
	if FIRE.has(armed):
		var q := armed; armed = ""; ui_t = 0; map_t = 0; if t != null: w = Vector2(t.pos.x + Map.ox, t.pos.z + Map.oz)
		if q == "spy":
			if g.hq.ask("spy", [w]) or g.lit.send(w): pings.append([w, .8, Color(.62, .85, 1)])
		elif g.hq.ask(q, [w, g.hq.num(t)]) or (g.mis.artillery(w, t, sel) if q == "art" else g.mis.air(w, t, sel)) > 0: pings.append([w, .8, Color(1, .33, .27)])
		return
	if armed == "lift": _lift(w, Input.is_key_pressed(KEY_SHIFT)); return
	if armed == "patrol": _patrol(w); return
	if armed == "escort": _escort(_near_world(w, func(e): return e.team == 0 and e.unit and e.alive and e.in_v == null and not sel.has(e), maxf(9 * vspan / tmap.size.x if tmap.get_rect().has_point(_mouse()) else 60.0, 60.0))); return
	if armed in g.sand.TOOLS: g.sand.click(w, 9 * vspan / tmap.size.x if tmap.get_rect().has_point(_mouse()) else maxf(15, d * .03)); return
	var k := armed; armed = ""; if g.hq.ask("strike", [k, w]): return
	g.aim = Map.local(w.x, w.y, maxf(0, Map.height(w.x, w.y))); g.use_ability(k); ui_t = 0
func starts(ty: String) -> Array: # the flags and bases where this unit can start now
	var need: String = {sea = "port", jet = "air"}.get(g.udef(g.me, ty).dom, "")
	return g.spawn_points(g.me).filter(func(s): return g.rep.supplies(g.me, ty, s) if need == "" else ty in g.ops.DECKED if s.kind == "cv" else s.kind == "site" and s.site.structs.any(func(e): return e.type == need and e.alive and g.rep.works(e, true)))
func no_buy(ty: String) -> String: # why it cannot be deployed now, "" when it can
	if g.tech.foreign(ty + "2", g.fac(g.me)): return "Only the US has it"
	if g.tech.gen(g.me, ty) < 0: return g.opt.t("Research it first, {U}")
	if not g.avail(g.me, ty): return g.rep.why(g.me, ty)
	if T.team_count(g.me) + g.yard.coming(g.me) >= g.cap(g.me) * 1.25: return "Unit limit reached"
	if g.yard.held(g.me, ty, g.fac(g.me)) > 0: return "" # one stands ready in the reserve
	if g.sup[g.me] < g.tech.price(g.me, ty): return "Needs %d supply" % g.tech.price(g.me, ty)
	if g.ops.full(g.me, ty) != "": return g.ops.full(g.me, ty)
	return _air(ty)
func _air(ty: String) -> String: # the small air forces of the Cold War
	var cnt := {}
	for e in g.ents: if e.unit and e.alive and e.team == g.me and not e.extra: cnt[e.type] = cnt.get(e.type, 0) + 1
	for k in g.tech.AIR: cnt[k] = cnt.get(k, 0) + g.yard.all(g.me, k)
	return "" if g.tech.air_ok(g.me, ty, cnt) else "Only %d combat aircraft until modern ones are researched" % g.tech.air_max(g.me)
func no_stock(ty: String) -> String: # why no more of it can be built for the reserve, "" when it can
	if g.tech.foreign(ty + "2", g.fac(g.me)): return "Only the US has it"
	if g.tech.gen(g.me, ty) < 0: return g.opt.t("Research it first, {U}")
	if not g.avail(g.me, ty): return g.rep.why(g.me, ty)
	if g.yard.full(g.me): return "The reserve is full, it holds %d units" % g.yard.room(g.me)
	if g.sup[g.me] < g.tech.price(g.me, ty): return "Needs %d supply" % g.tech.price(g.me, ty)
	return g.ops.full(g.me, ty) if g.ops.full(g.me, ty) != "" else _air(ty)
func reserve(ty: String) -> bool: # one more for the reserve
	var no := no_stock(ty); if no != "": h.msg(no, Color(1, .69, .66)); return false
	if g.hq.ask("reserve", [ty, g.hq.gets(ty)]): return true
	return g.yard.begin(g.me, ty, g.fac(g.me), g.ld.chosen(ty), g.eye_.want, _more(ty), true)
func _more(ty: String) -> Dictionary: return g.ext.mark(g.me, true).merged({men = T.wanted(ty)}) # what the player chose for it on the deploy page
var queued := false # the last buy() started building instead of deploying at once
func buy(ty: String, b := {}) -> Ent: # b: one of starts(ty); without it the one nearest to the camera. Returns the unit when one was ready in the reserve, else it has to be built first
	queued = false; T.lack = ""; var bad := Color(1, .69, .66); var no := no_buy(ty); if no != "": h.msg(no, bad); return null
	var L := starts(ty); var bd := 1e18
	if b.is_empty(): for s in L: var q := Vector2(s.x - x, s.z - z).length(); if q < bd: bd = q; b = s
	if b.is_empty() or not L.any(func(s): return s.n == b.n and s.kind == b.kind): h.msg("%s cannot start there" % g.udef(g.me, ty).n, bad); return null
	if g.hq.ask("buy", [ty, [b.n, b.kind], g.hq.gets(ty)]): queued = true; return null
	var now: bool = g.ros.instant(ty); var had: float = g.sup[g.me]
	if not g.yard.quick and not now and g.yard.held(g.me, ty, g.fac(g.me)) == 0:
		queued = g.yard.begin(g.me, ty, g.fac(g.me), g.ld.chosen(ty), g.eye_.want, b.merged(_more(ty))); h.msg("%s for %s, ready in %d s" % [g.udef(g.me, ty).n, b.n, g.yard.TIME[ty]]); return null
	var r: Array = g.spawn_pos(ty, g.me, b)
	if r.is_empty() and now: # it is there as soon as there is room
		queued = g.yard.begin(g.me, ty, g.fac(g.me), g.ld.chosen(ty), g.eye_.want, b.merged(_more(ty))); if queued: g.yard.jobs[g.me][-1].left = 0.0; g.yard.jobs[g.me][-1].late = true; g.ros.spent(had - g.sup[g.me]); h.msg("%s for %s, waits for a free place" % [g.udef(g.me, ty).n, b.n])
		return null
	if r.is_empty(): h.msg("No place to deploy it" if g.udef(g.me, ty).dom != "jet" else "Every place at the hangars is taken, wait for a takeoff", bad); return null
	var q: Dictionary = g.yard.take(g.me, ty, g.fac(g.me)); var kept := not q.is_empty(); if q.is_empty(): T.pay(g.me, ty); q = {gen = -1, kit = g.ld.chosen(ty), eye = g.eye_.want}.merged(g.ext.mark(g.me, true))
	var u: Ent = g.make_unit(ty, g.me, r[0], r[1], false, q.gen, g.fac(g.me), q.kit); if u.dom == "jet": g.ops.start(u, r)
	if g.still: g.live.append(u) # otherwise it only counts from the next step on
	if T.seats(u) > 0: u.men = T.wanted(ty); T.load_squad(u, u.men) # they get in and are paid now, also with one from the reserve
	if q.eye: g.eye_.fresh(u)
	g.ext.give(u, q)
	g.ros.spent(had - g.sup[g.me]); g.ros.note(u, "your order, from the reserve" if kept else "your order"); var keep := fol; add_sel([u], g.key(KEY_SHIFT) and g.me == 0); fol = keep; h.msg("%s deployed at %s" % [u.d.n, b.n] + ("" if T.lack == "" else ", " + T.lack)); return u

# ---------------- input ----------------
func _gui_input(e: InputEvent) -> void: # the 3D view
	if e is InputEventMouseMotion:
		if drag.is_empty(): return
		if drag.has("rot"):
			if g.shot != null: g.shot.oy -= g.opt.look(e.relative).x * .004; g.shot.op = clampf(g.shot.op - g.opt.look(e.relative).y * .004, -1.2, 1.2)
			elif fol != null: f_off -= g.opt.look(e.relative, false).x * .005; pitch = clampf(pitch - g.opt.look(e.relative, false).y * .004, -1.45, .35)
			else: yaw -= g.opt.look(e.relative, false).x * .005; pitch = clampf(pitch - g.opt.look(e.relative, false).y * .004, -1.45, -.18)
		elif e.position.distance_to(drag.a) > 8: drag.box = true
		drag.b = e.position; return
	if not e is InputEventMouseButton: return
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				if g.shot == null: drag = {a = e.position, b = e.position}
				else: g.sht.click(e.position)
			MOUSE_BUTTON_MIDDLE: drag = {rot = true, b = e.position}
			MOUSE_BUTTON_RIGHT:
				if g.shot != null: drag = {rot = true, b = e.position}; return
				if disarm() or _study(_nearest(e.position, h.intel.seen, 26), e.alt_pressed): return
				var t := _nearest(e.position, seen, 26); if t == null and _guard(func(q): return _nearest(e.position, q, 45)): return
				var w := _ground(e.position) if t == null else Vector2(t.pos.x + Map.ox, t.pos.z + Map.oz)
				if w != Vector2.INF: order(w, t)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				var f := .85 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.18
				if g.shot != null and g.sht.over_map(e.position, size): g.sht.zoom(f < 1)
				elif g.shot != null: g.shot.d = clampf(g.shot.d * f, 6, 120)
				elif fol != null: f_z = clampf(f_z * f, .4, 8)
				else: d = clampf(d * f, 40, 26000)
		return
	var D := drag; drag = {}
	if e.button_index != MOUSE_BUTTON_LEFT or not D.has("a"): return
	if D.has("box"):
		var r := Rect2(D.a, e.position - D.a).abs()
		add_sel(g.live.filter(func(u): return selectable(u) and u.pos.distance_to(g.cam.position) < maxf(6000, d * 5) and r.has_point(h.proj(u.center()))), e.shift_pressed); return
	if armed != "":
		var w := _ground(e.position)
		if w != Vector2.INF: _strike(w, _nearest(e.position, seen, 26))
		return
	var u := _nearest(e.position, selectable, 26); if u == null and _house(_nearest(e.position, h.intel.house, 30)): return
	add_sel([u] if u != null else [], e.shift_pressed)
func _house(e: Ent) -> bool: # left click on a building or defence of ours: its details, the selection stays
	if e == null: if h.intel.e != null and h.intel.e.team == 0: h.intel.close()
	return e != null and h.intel.open(e)
func _study(e: Ent, alt: bool) -> bool: # right click: details of an enemy instead of an order
	if not alt and not sel.is_empty(): return false
	if not h.intel.open(e): h.intel.close()
	return alt or sel.is_empty()
func _to_map(w: Vector2) -> Vector2: return (w - vc) * tmap.size.x / vspan + tmap.size / 2
func _to_world(p: Vector2) -> Vector2: return vc + (p - tmap.size / 2) * vspan / tmap.size.x
func vh() -> float: return vspan * tmap.size.y / maxf(1, tmap.size.x) # metres from top to bottom
func vmax() -> float: return Map.full * maxf(1, tmap.size.x / maxf(1, tmap.size.y))
func _clamp_view() -> void: vc = Map.hold(vc, vspan, vh()); map_t = 0
func _map_rect() -> void: # small in the corner, or everything right of the panel
	if big: tmap.position = Vector2(376, 8); tmap.size = Vector2(size.x - 384, size.y - 16)
	else: tmap.size = Vector2(400, 400); tmap.position = size - Vector2(414, 414)
func set_big(on: bool) -> void: # the big map opens on all your units, the small one keeps its own view
	if on == big: return
	big = on; _map_rect()
	if not on:
		if not small.is_empty(): vc = small[0]; vspan = small[1]; small = []
		_clamp_view(); return
	small = [vc, vspan]; var r := Rect2(); var any := false
	for u in g.live:
		if not selectable(u): continue
		var p := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); r = r.expand(p) if any else Rect2(p, Vector2.ZERO); any = true
	if any: vc = r.get_center(); vspan = clampf(maxf(r.size.x, r.size.y * tmap.size.x / tmap.size.y) * 1.2, 20000, vmax())
	tag_t = 0; _clamp_view()
func _map_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if drag.has("pan"): vc -= e.relative / tmap.size.x * vspan; _clamp_view()
		elif drag.has("m") and e.position.distance_to(drag.m) > 8: drag.mbox = true
		if drag.has("m"): drag.n = e.position; map_t = 0
		return
	if not e is InputEventMouseButton: return
	var w := _to_world(e.position); var near := 9 * vspan / tmap.size.x
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT: drag = {m = e.position, n = e.position}
			MOUSE_BUTTON_MIDDLE: drag = {pan = true}
			MOUSE_BUTTON_RIGHT:
				if disarm() or _study(_near_world(w, h.intel.seen, near), e.alt_pressed): return
				var t := _near_world(w, seen, near); if t != null or not _guard(func(q): return _near_world(w, q, minf(near, 600)) if sel.any(T.soldier) else _near_world(w, q, near)): order(w if t == null else Vector2(t.pos.x + Map.ox, t.pos.z + Map.oz), t)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN: var n: float = g.sat.zoom(vspan, e.button_index == MOUSE_BUTTON_WHEEL_UP, vmax()); vc = w + (vc - w) * n / vspan; vspan = n; _clamp_view()
		return
	var D := drag; drag = {}; map_t = 0
	if e.button_index != MOUSE_BUTTON_LEFT or not D.has("m"): return
	if D.has("mbox"):
		var a := _to_world(D.m); var r := Rect2(a, w - a).abs(); add_sel(g.live.filter(func(u): return selectable(u) and r.has_point(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz))), e.shift_pressed); return
	if armed != "": _strike(w, _near_world(w, seen, near)); return
	var u := _near_world(w, selectable, near)
	if u != null: add_sel([u], e.shift_pressed)
	elif near > CLOSE_UP or not _house(_near_world(w, h.intel.house, near)): look(w.x, w.y)
func keydown(k: Key) -> void:
	var ctrl := Input.is_key_pressed(KEY_CTRL)
	if k >= KEY_1 and k <= KEY_3:
		if ctrl: h.msg("Groups are on the keys 4 to 9, 1 to 3 change the speed")
		else: fast(k - KEY_0)
		return
	if k >= KEY_4 and k <= KEY_9:
		if ctrl: groups[k] = sel.duplicate(); h.msg("Group %d: %d units" % [k - KEY_0, sel.size()]); return
		var L: Array = groups.get(k, []).filter(selectable)
		if L.is_empty(): return
		add_sel(L, g.key(KEY_SHIFT)); var now := Time.get_ticks_msec()
		if gk[0] == k and now - gk[1] < 500: find()
		gk = [k, now]; return
	if ctrl: return
	match k:
		KEY_X: arm("x")
		KEY_V: arm("v")
		KEY_M: set_big(not big)
		KEY_N: AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		KEY_EQUAL, KEY_KP_ADD: faster(1)
		KEY_MINUS, KEY_KP_SUBTRACT: faster(-1)
		KEY_F: find()
		KEY_C: follow()
		KEY_SPACE: g.net.toggle()
		KEY_H: hold()
		KEY_Y: patrol()
		KEY_B: go_home()
		KEY_G: load_or_unload()
		KEY_K: shell()
		KEY_P: airlift()
		KEY_DELETE: retire()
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
	if tip != null: tip_t -= dt; tip.visible = tip_t > 0 and not big and g.shot == null
	g.sand.tick(dt); _map_rect(); g.ros.tick(dt); _hover(); if routes.size() > 0 and not g.still: routes = {}
	ui_t -= dt; map_t -= dt; tag_t -= dt
	if ui_t <= 0: ui_t = .3; _refresh()
	if map_t <= 0: map_t = .1 if armed == "" else 0.0; tmap.queue_redraw()
	queue_redraw()
func _mouse() -> Vector2: return get_local_mouse_position() if mouse_at == Vector2.INF else mouse_at
const CLOSE_UP := 250.0 # a click on the map means one building only when this many metres are 9 pixels, else it means the place
var bld: Ent = null # a building of ours under the mouse
func _hover() -> void: # which of your units is under the mouse
	hover = null; foe = null; bld = null; var p := _mouse()
	if g.shot != null or h.army.box.visible or h.plan.box.visible or h.raid.box.visible or h.flights.box.visible or h.strike.box.visible or h.evts.box.visible or h.tech_box.visible or h.fort.box.visible or not drag.is_empty() or panel.get_rect().has_point(p) or g.sand.over(p): return
	if tmap.get_rect().has_point(p):
		hover = _near_world(_to_world(p - tmap.position), selectable, 10 * vspan / tmap.size.x)
		if hover == null: foe = _near_world(_to_world(p - tmap.position), seen, 9 * vspan / tmap.size.x)
		if hover == null and foe == null and 9 * vspan / tmap.size.x <= CLOSE_UP: bld = _near_world(_to_world(p - tmap.position), h.intel.house, 9 * vspan / tmap.size.x)
	else:
		hover = _nearest(p, selectable, 30); if hover == null: foe = _nearest(p, seen, 26)
		if hover == null and foe == null: bld = _nearest(p, h.intel.house, 30)
func hint() -> String: # what the mouse does right now
	if armed in g.sand.TOOLS: return g.sand.hint()
	if armed == "patrol": return "Patrol: left click the middle of the area · right click cancels"
	if armed == "lift": return "Airlift: left click where they should land · Shift + click for several places · right click cancels"
	if armed == "escort": return "Escort: left click your unit they should protect · right click cancels"
	if armed != "": return "%s: left click the target · right click cancels" % (FIRE[armed] if FIRE.has(armed) else "Airlift" if armed == "lift" else STR[armed])
	if not drag.is_empty(): return ""
	if fol != null: return g.opt.t("Following %s · middle button turns the view · wheel zooms · {C} stops" % fol.d.n)
	if bld != null: return "Left click: details of %s" % bld.d.n + (" · right click: send %s there" % (sel[0].d.n if sel.size() == 1 else "%d units" % sel.size()) if not sel.is_empty() else "")
	if sel.is_empty(): return "Right click: details of %s" % foe.d.n if foe != null and h.intel.seen(foe) else "Left click a unit, or drag a box: select"
	if hover != null: return "Left click: select %s" % hover.d.n
	return "Right click: attack %s" % foe.d.n + (" · Alt + right click: details" if h.intel.seen(foe) else "") if foe != null else "Right click: send %s there · left click empty ground: select nothing" % (sel[0].d.n if sel.size() == 1 else "%d units" % sel.size())
func _aim_tag(o: CanvasItem, p: Vector2) -> void: # next to the mouse while a strike waits for its target
	if armed == "art" and Time.get_ticks_msec() > q_t:
		q_t = Time.get_ticks_msec() + 200; var m := _mouse(); var w := _to_world(m - tmap.position) if tmap.get_rect().has_point(m) else _ground(m); var L: Array = g.mis.guns(sel)
		q_s = "" if w == Vector2.INF else "%d of %d in range" % [g.mis.in_range(w, L), L.size()]
	if armed == "put" and Time.get_ticks_msec() > q_t: q_t = Time.get_ticks_msec() + 100; var m := _mouse(); var w := _to_world(m - tmap.position) if tmap.get_rect().has_point(m) else _ground(m); q_s = "" if w == Vector2.INF else g.sand.why(g.sand.pick, w.x, w.y)
	if armed == "put" and q_s == "": o.draw_circle(p, 6, g.TEAMCSS[g.sand.team]); o.draw_arc(p, 15, 0, TAU, 24, g.TEAMCSS[g.sand.team], 2, true); return
	if armed == "patrol": # the area
		var r := 15.0; for u in sel: if u.dom != "jet" or sel.size() == 1: r = maxf(r, T.beat_of(u) * tmap.size.x / vspan if o == tmap else 15.0)
		o.draw_circle(p, r, Color(.62, .96, .62, .12)); o.draw_arc(p, r, 0, TAU, 48, Color(.62, .96, .62), 2, true); return
	o.draw_arc(p, 15, 0, TAU, 24, Color(1, .45, .35), 2, true); for a in 4: var v := Vector2.from_angle(a * PI / 2); o.draw_line(p + v * 9, p + v * 21, Color(1, .45, .35), 2, true)
	if armed == "art" or armed == "put": h.tx(p + Vector2(0, 40), q_s, 15, Color(1, .8, .7), HORIZONTAL_ALIGNMENT_CENTER, 200, o)
func _tip() -> void: # once, the first time somebody commands
	if tip != null: tip.queue_free(); tip = null
	if not g.opt.v.tip: return
	g.opt.v.tip = false; g.opt.save_file(); tip_t = 40.0; tip = PanelContainer.new(); tip.add_theme_stylebox_override("panel", h._sb(Color(.035, .05, .04, .93), 10, 14)); add_child(tip); var v := HBoxContainer.new(); v.add_theme_constant_override("separation", 14); tip.add_child(v)
	v.add_child(h._lab("New here? One page shows how to give orders, call strikes and follow a unit. F1 opens it at any time.", 16, h.INK)); v.add_child(h._btn("Show me", func(): tip_t = 0; h.howto.open("Commander"), true)); v.add_child(h._btn("Close", func(): tip_t = 0))
	tip.reset_size(); tip.position = Vector2(maxf(360, (size.x - tip.size.x) / 2), 140)
func _draw() -> void:
	if g == null: return
	if g.shot != null: h.marks(self, g.pil.link(h, self, g.cam.position, size / 2), g.cam.position, size / 2); g.alm.draw(h, self); return # what your side sees, also from the missile
	if fol != null and not big: _speed_tag()
	if not big:
		for u in sel.slice(0, 40): if u != hover: _trace3(u, sel.size() <= 6)
		if hover != null: _trace3(hover, true)
	for p in g.points:
		var q: Vector2 = h.proj(g.ppos(p) + Vector3(0, 24, 0))
		if q != Vector2.INF and g.ppos(p).distance_to(g.cam.position) < 40000: h.tx(q, p.n, 14, g.TEAMCSS[p.owner].lightened(.35) if p.owner >= 0 else h.INK, HORIZONTAL_ALIGNMENT_CENTER, 300, self)
	var near := []; var ride: bool = fol != null and not big
	if ride: near = g.pil.link(h, self, g.cam.position, _mouse(), fol) # behind a unit: everything the side sees, far away as small squares. No marks on the unit itself, it fills the view
	else: near = g.live.filter(func(e): return e.unit and e != fol and (e.team == 0 or seen(e)) and e.pos.distance_to(g.cam.position) <= maxf(9000, d * 5))
	for e in near:
		if not sel.has(e): continue
		var q: Vector2 = h.proj(e.center()); if q == Vector2.INF: continue
		var s: float = h.half(e); h.square(self, q, s + 5, SEL); draw_rect(Rect2(q.x - 14, q.y - s - 12, 28, 4), Color(0, 0, 0, .6)); draw_rect(Rect2(q.x - 14, q.y - s - 12, 28 * e.hp / e.d.hp, 4), Color(.5, .83, .42))
	h.marks(self, near, g.cam.position, _mouse(), sel)
	if h.intel.e != null and h.intel.seen(h.intel.e): var q: Vector2 = h.proj(h.intel.e.center()); if q != Vector2.INF: h.intel.mark(self, q, h.half(h.intel.e) + 5)
	if not big: h.defences(self, g.cam.position, maxf(1500, d * 1.5)); g.alm.draw(h, self)
	if not big: g.ros.arrows(self)
	if not big: h.tx(Vector2(size.x / 2, 152 if g.hunt.on() else 130 if g.tech.on() else 110), hint(), 16, Color(.75, 1, .75) if armed == "patrol" else Color(1, .8, .7) if armed != "" else h.INK, HORIZONTAL_ALIGNMENT_CENTER, 900, self)
	if not big: g.rfx.draw(self, _mouse())
	if armed == "lift":
		for i in drops.size(): var e: Vector2 = h.proj(Map.local(drops[i].x, drops[i].y, maxf(0, Map.height(drops[i].x, drops[i].y)))); if e != Vector2.INF: draw_arc(e, 13, 0, TAU, 24, Color(.62, .85, 1), 2.4, true); h.tx(e + Vector2(0, 5), str(i + 1), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 24, self)
	if armed != "" and not tmap.get_rect().has_point(_mouse()) and not panel.get_rect().has_point(_mouse()) and not g.sand.over(_mouse()): _aim_tag(self, _mouse())
	h.draw_leads(self); if hover != null and not tmap.get_rect().has_point(_mouse()): tag(self, _mouse(), hover, size)
	if g.net.wait and not g.still: h.tx(Vector2(size.x / 2, size.y * .3), "WAITING", 34, h.KH, HORIZONTAL_ALIGNMENT_CENTER, 600, self); h.tx(Vector2(size.x / 2, size.y * .3 + 24), "The other player is loading the match or has the menu open", 15, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 600, self)
	if g.still: h.tx(Vector2(size.x / 2, size.y * .3), "PAUSED", 34, h.KH, HORIZONTAL_ALIGNMENT_CENTER, 600, self); h.tx(Vector2(size.x / 2, size.y * .3 + 24), g.opt.t("You can still give orders · {Space} continues"), 15, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 600, self)
	for p in pings: var q: Vector2 = h.proj(Map.local(p[0].x, p[0].y, maxf(0, Map.height(p[0].x, p[0].y)))); if q != Vector2.INF: draw_arc(q, 10 + p[1] * 40, 0, TAU, 32, p[2], 2.5, true)
	if drag.has("box"): var r := Rect2(drag.a, drag.b - drag.a).abs(); draw_rect(r, Color(.62, .85, 1, .14)); draw_rect(r, Color(.62, .85, 1, .9), false, 1.5)
func _speed_tag() -> void: # the camera behind a unit: what it is, how fast it goes and what it does
	var v := fol; while v.in_v != null: v = v.in_v
	var c := Vector2(size.x / 2, size.y - 92); draw_style_box(h._sb(h.PANEL), Rect2(c.x - 200, c.y, 400, 78)); var s := "%d km/h" % h.kmh(v)
	if v.cls == "air": s += "   ·   alt %d m" % maxf(0, v.pos.y - Map.ghw(v.pos))
	if v.dom == "jet" and g.mach(v) > .95: s += "   ·   Mach %.2f" % g.mach(v)
	h.arms(self, v, c.x, c.y - 6)
	h.tx(c + Vector2(0, 21), v.d.n, 16, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 390, self); h.tx(c + Vector2(0, 47), s, 22, Color(1, .85, .4), HORIZONTAL_ALIGNMENT_CENTER, 390, self); h.tx(c + Vector2(0, 67), doing(v)[0], 13, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, 390, self)
func _draw_map() -> void:
	var S := tmap.size; h.draw_map(tmap, Rect2(Vector2.ZERO, S), vc.x, vc.y, vspan, true); var k := S.x / vspan; var at := func(wx: float, wz: float) -> Vector2: return (Vector2(wx, wz) - vc) * k + S / 2
	if big: for u in g.live: if selectable(u) and u != hover and not sel.has(u): trace(tmap, at, u, false)
	for u in sel: if u != hover: trace(tmap, at, u, sel.size() <= 12); tmap.draw_arc(at.call(u.pos.x + Map.ox, u.pos.z + Map.oz), 6.5, 0, TAU, 16, SEL, 1.6, true)
	if hover != null: trace(tmap, at, hover, true); tmap.draw_arc(at.call(hover.pos.x + Map.ox, hover.pos.z + Map.oz), 8, 0, TAU, 20, Color.WHITE, 2, true)
	view_mark(tmap, at.call(x, z), yaw); g.ros.mark(tmap, at, S)
	if big: _labels(at, S)
	var mp := _mouse() - tmap.position; g.eye_.reach(tmap, Rect2(Vector2.ZERO, S), at, k, sel + ([hover] if hover != null and not sel.has(hover) else []), mp if hover == null and armed == "" and drag.is_empty() and Rect2(Vector2.ZERO, S).has_point(mp) else Vector2.INF)
	var rk := {} # how far the drones of the selected trucks reach
	for u in sel: if u.alive and u.kin == "kam": var c: Vector2 = at.call(u.pos.x + Map.ox, u.pos.z + Map.oz); var id := Vector2i(c / 14); if not rk.has(id) and rk.size() < 6: rk[id] = 1; h._ring(tmap, Rect2(Vector2.ZERO, S), c, u.w[0].rng * k, Color(1, .84, .3, .8)); if rk.size() == 1: h.tx(Vector2(S.x / 2, 20), "Yellow circle: drones reach %s" % h.km(u.w[0].rng), 13, Color(1, .84, .3), HORIZONTAL_ALIGNMENT_CENTER, 300, tmap)
	if armed == "lift": for i in drops.size(): var q := _to_map(drops[i]); tmap.draw_circle(q, 9, Color(.1, .3, .45, .9)); tmap.draw_arc(q, 9, 0, TAU, 20, Color(.62, .85, 1), 1.8, true); h.tx(q + Vector2(0, 5), str(i + 1), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 24, tmap)
	if armed == "art": # how far the guns reach
		var seen_ := {}
		for u in g.mis.guns(sel): var c: Vector2 = at.call(u.pos.x + Map.ox, u.pos.z + Map.oz); var r: float = g.mis.far(u) * k; var id := Vector3i(int(c.x / 12), int(c.y / 12), int(r)); if r < S.x * 3 and not seen_.has(id): seen_[id] = 1; tmap.draw_arc(c, r, 0, TAU, 96, Color(1, .55, .45, .55), 1.4, true)
	g.rfx.draw_map(tmap, at, _mouse() - tmap.position)
	if armed != "" and tmap.get_rect().has_point(_mouse()): _aim_tag(tmap, _mouse() - tmap.position)
	if drag.has("mbox"): tmap.draw_rect(Rect2(drag.m, drag.n - drag.m).abs(), Color(.62, .85, 1, .9), false, 1.5)
	var m := _mouse() - tmap.position; if hover != null and Rect2(Vector2.ZERO, S).has_point(m): tag(tmap, m, hover, S)
func view_mark(o: CanvasItem, c: Vector2, a: float) -> void: # the camera: an arrow that points where it looks, and what it sees
	var f := Vector2(sin(a), cos(a)); var s := Vector2(-f.y, f.x); o.draw_colored_polygon(PackedVector2Array([c, c + f * 46 + s * 26, c + f * 46 - s * 26]), Color(1, 1, 1, .2))
	var P := PackedVector2Array([c + f * 18, c - f * 7 + s * 7, c - f * 3, c - f * 7 - s * 7]); o.draw_colored_polygon(P, Color.WHITE); P.append(P[0]); o.draw_polyline(P, Color(0, 0, 0, .8), 1.2, true)
func _labels(at: Callable, S: Vector2) -> void: # what each unit is and where it goes, as far as there is room
	if tag_t <= 0:
		tag_t = .5; tags = {}
		for u in g.live: if selectable(u): var D := dest(u); tags[u] = SHORT[u.type] + (" > " + place(D.x, D.y).get_slice(",", 0) if D != Vector2.INF else "")
	var used := {}
	for p in g.points + g.sites[0] + g.sites[1]: var c: Vector2 = at.call(p.x, p.z); for i in 2: used[Vector2i(int(c.x / 70) + i, int(c.y / 15))] = 1 # names of the flags
	for go in [true, false]:
		for u in tags:
			if not selectable(u) or tags[u].contains(">") != go: continue
			var c: Vector2 = at.call(u.pos.x + Map.ox, u.pos.z + Map.oz); if not Rect2(Vector2.ZERO, S).has_point(c): continue
			var w: int = ceili((h.font.get_string_size(tags[u], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 8) / 70); var b := Vector2i(int(c.x / 70), int(c.y / 15)); var row := -1
			for q in 5: if not range(w + 1).any(func(i): return used.has(b + Vector2i(i, q))): row = q; break # beside it, or a few lines lower
			if row < 0: continue
			b.y += row; c.y += row * 15
			for i in w + 1: used[b + Vector2i(i, 0)] = 1
			h.tx(c + Vector2(8, 4), tags[u], 12, tint(u).lightened(.2) if go else h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, tmap)
	h.tx(Vector2(12, S.y - 12), hint() if armed != "" else g.opt.t("Click or drag a box to select · right-click sends them there, on an enemy without a selection: details · hover shows the way · wheel zoom, middle button moves · {M} closes"), 13, h.INK, HORIZONTAL_ALIGNMENT_LEFT, -1, tmap)
