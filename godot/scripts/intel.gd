extends RefCounted
# What we know about a unit or defence (g.hud.intel): what it is, what it is for, health, speed, weapons with their ranges. Of the enemy only what Blue sees at this moment.
# Our own buildings and defences: left click in Commander mode, with their ammunition and what they are shooting at. Our own units: right click like an enemy.
# Commander mode: right click on an enemy with nothing selected, Alt + right click with units selected (a plain right click is then the attack order), in the 3D view and on both maps.
# As one unit: Alt + right click on the big map.
const ROLE := {inf = "Soldiers. Take flags, dangerous to vehicles close by", snip = "Sniper. Hides and shoots soldiers from far away", scout = "Scout. Finds targets for artillery and aircraft", tank = "Main battle tank. Strong against everything on the ground",
	spg = "Artillery. Shells spotted targets from far away, weak close by", aa = "Air defence vehicle. Shoots at aircraft, drones and missiles", mlrs = "Rocket launcher. Hits large areas and bases from very far away", hmv = "Light car with a machine gun. Fast, thin armour",
	apc = "Armoured carrier. Brings soldiers to the front and supports them", uh60 = "Transport helicopter. Carries soldiers and light vehicles", heli = "Attack helicopter. Hunts vehicles", jet = "Fighter. Hunts aircraft and drops guided bombs", lfgt = "Light fighter. Hunts aircraft",
	hfgt = "Heavy fighter. Hunts aircraft from far away", f22 = "Stealth fighter. Hunts aircraft that do not see it", f18 = "Navy fighter for every task: aircraft, vehicles, radars and ships", mc130 = "Carries one MOAB. Its blast reaches 200 m, the shock wave 520 m. Slow, shoot it down before it drops", sr71 = "Spy plane. Three times as fast as sound, shows everything below its way", ch47 = "Heavy transport helicopter. Carries 33 soldiers", cas = "Attack plane. Hunts vehicles, slow and tough", bomber = "Bomber. Destroys bases, flags and ships", sbomb = "Supersonic bomber. Destroys bases and ships", cargo = "Transport plane. Drops soldiers and vehicles", awacs = "Radar plane. Finds aircraft, missiles and ships from very far away", aew = "Small radar plane of a carrier. Finds aircraft, missiles and ships from far away",
	ship = "Destroyer. Cruise missiles, a gun and strong air defence", cv = "Aircraft carrier. Its jets start and land there", lcu = "Landing craft. Brings vehicles ashore", rboat = "River boat. Supports from the water", usv = "Sea drone. Explodes when it hits a ship",
	fpv = "Drone team. Flies small attack drones into vehicles", jam = "Jammer. Radio drones fail around it", dradar = "Drone radar. Finds drones and sends hunters", kam = "Kamikaze drone truck. Attacks bases from far away", kamj = "Jet drone truck. Attacks bases with fast drones", uav = "Spy drone. Sees what is below it", uavl = "Large spy drone. Sees far from high up",
	tel = "Ballistic missile launcher. Fires at cities", d_fpv = "Attack drone. Flies into a vehicle or soldiers", d_fiber = "Attack drone on a glass fiber, cannot be jammed", d_hunt = "Hunter drone. Rams other drones", d_quad = "Small spy drone", d_lite = "Small spy drone from a catapult. Circles high up and shows your units to its artillery", d_kam = "Kamikaze drone. Flies into a building or vehicle", d_kamj = "Fast kamikaze drone with a jet engine", radar = "Base radar. Finds aircraft and missiles", crz = "Cruise missile truck. Hits bases and standing targets from very far away", silo = "Cruise missile silo. Hits bases and standing targets from very far away"}
const CARRY := {us = "American", cn = "Chinese", ru = "Russian", th = "Thai", kh = "Cambodian"}
const HOLD := 6.0 # seconds the window stays after the enemy is out of sight
var g; var h; var box: PanelContainer; var name_l: Label; var role_l: Label; var hp_l: Label; var bar: ProgressBar; var rows: Label; var e: Ent = null; var t := 0.0; var gone := 0.0
func setup(hud) -> void:
	h = hud; g = h.g; box = PanelContainer.new(); box.add_theme_stylebox_override("panel", h._sb(Color(.035, .05, .04, .94), 10, 12)); box.hide(); h.add_child(box); var v := VBoxContainer.new(); v.custom_minimum_size.x = 374; v.add_theme_constant_override("separation", 4); box.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top); name_l = h._lab("", 20, Color(1, .62, .55)); name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; name_l.clip_text = true; top.add_child(name_l); var b: Button = h._btn("Close", close); b.add_theme_font_size_override("font_size", 13); top.add_child(b)
	for q in ["normal", "hover", "pressed"]: var sb: StyleBoxFlat = b.get_theme_stylebox(q).duplicate(); sb.set_content_margin_all(4); b.add_theme_stylebox_override(q, sb)
	role_l = _line(v, h.INK); bar = ProgressBar.new(); bar.show_percentage = false; bar.max_value = 1; bar.step = .001; bar.custom_minimum_size.y = 8; bar.add_theme_stylebox_override("background", h._sb(Color(1, 1, 1, .15), 3, 0)); bar.add_theme_stylebox_override("fill", h._sb(Color(1, .45, .38), 3, 0)); v.add_child(bar); hp_l = _line(v, h.INK); rows = _line(v, Color(.86, .88, .8))
func _line(v: Control, c: Color) -> Label: var l: Label = h._lab("", 14, c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 374; v.add_child(l); return l
func ours(u: Ent) -> bool: return u.team == 0 and u.alive and u.in_v == null and u.dom != "drone" and not u.is_player
func house(u: Ent) -> bool: return ours(u) and not u.unit # a building or defence of ours: one click shows it
func seen(u: Ent) -> bool: return ours(u) or u.team == 1 and u.alive and u.in_v == null and g.spotted[0].get(u, 0.0) >= g.match_t # fog of war
func open(u: Ent) -> bool:
	if u == null or not seen(u): return false
	e = u; gone = 0.0; t = 0.0; box.show(); tick(0.0); g.fx.beep(950); return true
func close() -> void: e = null; box.hide()
func tick(dt: float) -> void:
	if e == null: return
	if not g.state in ["cmd", "play"] or (g.state == "play" and not h.big): close(); return
	t -= dt
	if t > 0: return
	t = .25; var ok := seen(e)
	if ok: gone = 0.0; _fill()
	else:
		gone += .25; hp_l.text = "Destroyed" if not e.alive else "It went aboard a transport" if e.team == 0 else "Out of sight. This is what we saw last"
		if not e.alive: bar.value = 0
		if gone > HOLD: close(); return
	box.reset_size(); var S: Vector2 = h.size; box.position = Vector2(S.x - box.size.x - 14, 100) if g.state == "cmd" else Vector2(14, 100)
func role(u: Ent) -> String: return ROLE.get(u.type, ROLE.get(u.kin, "")) if u.unit or u.type == "radar" else str(g.fort.items()[u.type].info) if g.fort.items().has(u.type) else "Building of a base"
func against(w: Dictionary) -> String: # what a weapon is for
	if w.k == "drone": return "drone"
	if w.get("arm", false): return "against radars"
	if w.anti: return "against ships"
	if w.lock == "air" or w.airOnly: return "against aircraft"
	if w.k == "bullet": return "against soldiers and cars" if w.dt == "small" else "against vehicles and aircraft"
	return "against ground and ships"
func weapons(u: Ent) -> Array: # [name, what for, range in metres, 0 = from above]
	var L := []
	for w in u.w: L.append([w.n, against(w), 0.0 if w.k == "bomb" else float(w.rng)])
	var T: Dictionary = g.shd.table(u)
	if not T.get("guns", []).is_empty() and not u.w.any(func(w): return w.k == "bullet"): L.append([g.shd.gun(T.guns[0][0]).n, "against missiles and drones", float(g.shd.gun(T.guns[0][0]).r)])
	for k in ["msl", "near"]: if T.has(k): L.append(["Defence missiles" if k == "msl" else "Short-range missiles", "against ballistic missiles" if T[k].get("only", false) else "against missiles", float(T[k].r)])
	return L
func _fill() -> void:
	var own := e.team == 0; name_l.text = e.d.n; name_l.add_theme_color_override("font_color", Color(.6, .82, 1) if own else Color(1, .62, .55)); (bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = Color(.5, .85, .42) if own else Color(1, .45, .38); role_l.text = "%s · %s" % [CARRY.get(e.d.get("side", e.fac), ""), role(e)]
	var k := clampf(e.hp / e.d.hp, 0, 1); bar.value = k; hp_l.text = "%d%% health (%d of %d)%s" % [ceili(k * 100), ceili(e.hp), e.d.hp, " · out of action" if e.out else ""]; var L := []
	if own and not e.unit:
		var c: Dictionary = g.cnd.of(e); var s := str(c.s); L.append(s.left(1).to_upper() + s.substr(1)); var at: Dictionary = g.fort.aim(e)
		if not at.is_empty(): L.append("Shoots at: %s, %s away" % [at.n, h.km(at.d)])
	elif own: L.append(g.cmd.doing(e)[0])
	if e.unit:
		var v := e; while v.in_v != null: v = v.in_v
		var top: String = h.army.speed(e.d)[0]; L.append("Speed: %d km/h now%s" % [h.kmh(v), ", at most %s" % top.get_slice("/ ", 1) if top != "" else ""] + (" · %d m high" % maxf(0, v.pos.y - Map.ghw(v.pos)) if e.cls == "air" else ""))
	L.append(("At %s" % e.site.n) if own and not e.unit and e.site.has("n") else "Near %s" % g.cmd.place(e.pos.x + Map.ox, e.pos.z + Map.oz)); var b: Ent = null; var bd := 1e18
	if not own: for u in g.live: if u.unit and u.team == 0 and u.dom != "drone" and u.in_v == null: var q: float = u.pos.distance_squared_to(e.pos); if q < bd: bd = q; b = u
	if b != null: L.append("%s from your nearest unit, %s" % [h.km(sqrt(bd)), b.d.n])
	var W := weapons(e); L.append("" if W.is_empty() else "Weapons:"); if W.is_empty(): L[-1] = "No weapons"
	for w in W: L.append("  %s: %s, %s" % [w[0], h.km(w[2]) if w[2] > 0 else "dropped from above", w[1]])
	if e.d.has("radar"): L.append("Its radar finds aircraft within %s" % h.km(e.d.radar[0]) + (" and ships within %s" % h.km(e.d.radar[1]) if e.d.radar.size() > 1 and e.d.radar[1] > 0 else ""))
	elif e.type in ["rdo", "rdn", "radar"]: L.append("It finds aircraft within %s" % h.km(e.see))
	if e.d.has("fly"): L.append(h.army.about(e.d))
	rows.text = "\n".join(L)
func mark(o: CanvasItem, c: Vector2, r: float) -> void: # the unit in the window, on maps and in the 3D view
	h.square(o, c, r, Color(1, .82, .3), 2.4)
