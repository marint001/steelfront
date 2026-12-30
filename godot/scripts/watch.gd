extends RefCounted
# Small radars: they shoot at nothing, they only warn. One on a mast is placed at a base or flag like a base defence ("rds" in forts.gd), a set of panels
# is fitted on a ground vehicle, and every C-RAM has one built in. Ent.radar marks all three. What they find is shown to the whole side (_spot in game.gd),
# guns next to one aim better at drones (cued in drones.gd), and the player hears about everything new that comes near. Incoming missiles, bombs and shells: alarm.gd.
const DRONE := 3000.0; const PLANE := 8000.0 # how far they see small drones and everything else that flies
const FAST := 10000.0 # kamikaze drones are bigger and higher than an FPV drone
const TOWER := {soft = 8000.0, armor = 20000.0, ship = 20000.0, air = 25000.0}; const TALL := 26.0 # the watchtower ("wtow" in forts.gd): how far it sees, and how high its radar stands
const COST := 1        # supply, or points as one unit, for the set on a vehicle
const QUIET := 45.0    # seconds before the same aircraft is reported again
var g; var sets := [[], []]; var fitted: Array = []; var told := {}; var t := 0.0; var beep_t := 0.0; var want := false # want: the player orders new vehicles with one
var last := "" # the latest warning
func clear() -> void: sets = [[], []]; fitted = []; told = {}; t = 0.0; beep_t = 0.0; last = ""
func fits(ty: String) -> bool: return ty != "" and not g.kind(ty) in ["inf", "dradar"] and g.FAC.us.def.has(ty) and g.FAC.us.def[ty].dom == "ground"
func known(tm: int, f := "") -> bool: return not g.tech.on() or g.tech.has(tm, "rds2", f)
func can(u: Ent) -> bool: return u.unit and u.alive and not u.radar and fits(u.type) and known(u.team, u.fac)
func fit(u: Ent) -> void:
	if u.radar: return
	u.radar = true; fitted.append(u); var r = u.m.get("rp")
	if r == null: return
	var n: Node3D = Models.build(u.fac, "rset", u.team).root; var par: Node3D = u.m.turret if r[0] == "turret" else u.m.root; par.add_child(n); n.position = Vector3(r[1], r[2], r[3]); u.m.rset = n
func buy(L: Array) -> int: # the player fits it on units that are already there
	if g.hq.ask("radar"): return L.filter(can).size()
	var k := 0; for u in L: if can(u) and g.sup[u.team] >= COST: g.sup[u.team] -= COST; fit(u); k += 1
	return k
func fresh(u: Ent, share := 1.0) -> void: # a new vehicle of a side that pays with supply
	if can(u) and g.sup[u.team] >= COST and randf() < share: g.sup[u.team] -= COST; fit(u)
func range_of(e: Ent) -> float: return FAST if e.type.begins_with("d_kam") else DRONE if e.dom == "drone" else PLANE * e.stealth
func tower(o: Ent, e: Ent) -> bool: # does this watchtower see it? Cars count as vehicles, only people are hard to find
	if o.out or e.dom == "drone": return false
	var r: float = TOWER[e.cls if e.cls != "soft" or e.kin == "inf" else "armor"] * (e.stealth if e.cls == "air" else g.scp.veil(e, false)); if o.pos.distance_squared_to(e.pos) > r * r: return false
	return g.emc.view(o, e) if e.cls == "air" else Map.los(o.pos + Vector3(0, TALL, 0), e.center() + Vector3(0, 1.5, 0))
func sees(o: Ent, e: Ent) -> bool: return o.radar and not o.out and not g.emc.off(o) and o.in_v == null and (e.cls == "air" or e.dom == "drone")
func near(tm: int, p: Vector3) -> bool: return sets[tm].any(func(q): return q.alive and q.pos.distance_to(p) < DRONE)
func update(dt: float) -> void:
	t -= dt; beep_t -= dt
	if t > 0: return
	t = .5
	for u in fitted: if not u.alive and u.m.has("rset"): if is_instance_valid(u.m.rset): u.m.rset.queue_free()
	fitted = fitted.filter(func(u): return u.alive)
	for i in 2: sets[i] = g.live.filter(func(e): return e.radar and e.team == i and e.alive and not e.out and not g.emc.off(e) and e.in_v == null)
	if sets[0].is_empty() or g.demo: return
	var L := []
	for e in g.live:
		if e.team != 1 or not e.alive or (e.cls != "air" and e.dom != "drone") or g.spotted[0].get(e, 0.0) < g.match_t: continue
		var b: Ent = null; var bd := range_of(e)
		for o in sets[0]: var d: float = o.pos.distance_to(e.pos); if d < bd: bd = d; b = o
		if b == null: continue
		if told.get(e, -1e9) + QUIET < g.match_t: L.append([bd, e, b])
		told[e] = g.match_t
	for e in told.keys(): if not e.alive or told[e] + QUIET < g.match_t: told.erase(e)
	if not L.is_empty(): _warn(L)
func _warn(L: Array) -> void:
	L.sort_custom(func(a, b): return a[0] < b[0]); var e: Ent = L[0][1]; var o: Ent = L[0][2]; var dr: bool = e.dom == "drone"; var n: int = L.filter(func(q): return (q[1].dom == "drone") == dr).size()
	var d: Vector3 = e.pos - o.pos; var w: String = ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"][posmod(roundi(atan2(d.x, -d.z) / (PI / 4)), 8)]
	var s := "Radar, %s: %s %s to the %s" % ["your vehicle" if o.is_player else g.cmd.place(o.pos.x + Map.ox, o.pos.z + Map.oz), ("%d drones" % n if n > 1 else "drone") if dr else ("%d aircraft" % n if n > 1 else "aircraft"), g.hud.km(L[0][0]), w]
	last = s; g.hud.feed(s, 1, "", 1, "")
	if beep_t > 0 or not (g.state == "cmd" or (g.player != null and g.player.alive and g.player.pos.distance_to(o.pos) < 15000)): return
	beep_t = 10.0; g.hud.msg(s, Color(1, .8, .4)); g.fx.beep(950)

# ---------------- how far the radar aircraft see, on every map ----------------
const SEES := Color(.5, .85, 1)
func dish(d: Dictionary) -> Array: return d.get("radar", []) if d.get("radar", 0) is Array else [] # [aircraft, ships] in metres, [] for everything else
func faint(o: CanvasItem, r: Rect2, P: Callable, k: float) -> void: # all of our own in the air; on the ground their radar is off
	for u in g.live: if u.team == 0 and u.alive and u.unit and not u.gnd and not dish(u.d).is_empty(): var c: Vector2 = P.call(u.pos.x + Map.ox, u.pos.z + Map.oz); g.hud._ring(o, r, c, dish(u.d)[0] * k, Color(SEES, .95 if u.is_player else .4))
func reach(o: CanvasItem, r: Rect2, P: Callable, k: float, L: Array, mouse := Vector2.INF) -> void: # the chosen ones clearly, and at the mouse what the first of them would see from there
	var n := 0; var first: Dictionary = {}
	for u in L:
		if not u.alive or dish(u.d).is_empty(): continue
		if first.is_empty(): first = u.d
		if not u.gnd and n < 4: n += 1; _reach(o, r, P.call(u.pos.x + Map.ox, u.pos.z + Map.oz), k, u.d, .95, n == 1 and mouse == Vector2.INF)
	if not first.is_empty() and mouse != Vector2.INF: _reach(o, r, mouse, k, first, .7, true)
func _reach(o: CanvasItem, r: Rect2, c: Vector2, k: float, d: Dictionary, a: float, words: bool) -> void:
	var Q := dish(d); g.hud._ring(o, r, c, Q[0] * k, Color(SEES, a)); g.hud._ring(o, r, c, Q[1] * k, Color(SEES, a * .45)); if not words: return
	var open := r.grow_individual(-75, -84 if r.size.x > 900 else -22, -75, -40); var out := []
	for i in 2: # written on the circle where the map has room for it
		var s: String = "sees %s up to %s" % [["aircraft", "ships"][i], g.hud.km(Q[i])]; var put := false
		for j in 16: var p: Vector2 = c + Vector2.from_angle(-PI / 2 + (j + 1) / 2 * (TAU / 16) * (1 if j % 2 else -1)) * Q[i] * k + Vector2(0, -6 if i == 0 else 16); if open.has_point(p): g.hud.tx(p, s, 13, SEES, HORIZONTAL_ALIGNMENT_CENTER, 200, o); put = true; break
		if not put: out.append(s)
	if not out.is_empty(): g.hud.tx(r.position + Vector2(r.size.x / 2, r.size.y - 34), "Radar " + ", ".join(out), 13, SEES, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 20, o)
