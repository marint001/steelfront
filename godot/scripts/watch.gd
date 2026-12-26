extends RefCounted
# Small radars: they shoot at nothing, they only warn. One on a mast is placed at a base or flag like a base defence ("rds" in forts.gd), a set of panels
# is fitted on a ground vehicle, and every C-RAM has one built in. Ent.radar marks all three. What they find is shown to the whole side (_spot in game.gd),
# guns next to one aim better at drones (cued in drones.gd), and the player hears about everything new that comes near.
const DRONE := 3000.0; const PLANE := 8000.0 # how far they see small drones and everything else that flies
const FAST := 10000.0 # kamikaze drones are bigger and higher than an FPV drone
const TOWER := {soft = 8000.0, armor = 20000.0, ship = 20000.0, air = 25000.0}; const TALL := 26.0 # the watchtower ("wtow" in forts.gd): how far it sees, and how high its radar stands
const COST := 1        # supply, or points as one unit, for the set on a vehicle
const QUIET := 45.0    # seconds before the same aircraft is reported again
const INC := 8000.0; const AGAIN := 25.0 # incoming rockets, shells, bombs and missiles: how far they are seen, and the pause between two warnings of one radar
var g; var inc := {}; var sets := [[], []]; var fitted: Array = []; var told := {}; var t := 0.0; var beep_t := 0.0; var want := false # want: the player orders new vehicles with one
var last := "" # the latest warning
func clear() -> void: inc = {}; sets = [[], []]; fitted = []; told = {}; t = 0.0; beep_t = 0.0; last = ""
func fits(ty: String) -> bool: return ty != "" and not g.kind(ty) in ["inf", "dradar"] and g.FAC.us.def.has(ty) and g.FAC.us.def[ty].dom == "ground"
func known(tm: int, f := "") -> bool: return not g.tech.on() or g.tech.has(tm, "rds2", f)
func can(u: Ent) -> bool: return u.unit and u.alive and not u.radar and fits(u.type) and known(u.team, u.fac)
func fit(u: Ent) -> void:
	if u.radar: return
	u.radar = true; fitted.append(u); var r = u.m.get("rp")
	if r == null: return
	var n: Node3D = Models.build(u.fac, "rset", u.team).root; var par: Node3D = u.m.turret if r[0] == "turret" else u.m.root; par.add_child(n); n.position = Vector3(r[1], r[2], r[3]); u.m.rset = n
func buy(L: Array) -> int: # the player fits it on units that are already there
	var k := 0; for u in L: if can(u) and g.sup[u.team] >= COST: g.sup[u.team] -= COST; fit(u); k += 1
	return k
func fresh(u: Ent, share := 1.0) -> void: # a new vehicle of a side that pays with supply
	if can(u) and g.sup[u.team] >= COST and randf() < share: g.sup[u.team] -= COST; fit(u)
func range_of(e: Ent) -> float: return FAST if e.type.begins_with("d_kam") else DRONE if e.dom == "drone" else PLANE * e.stealth
func tower(o: Ent, e: Ent) -> bool: # does this watchtower see it? Cars count as vehicles, only people are hard to find
	if o.out or e.dom == "drone": return false
	var r: float = TOWER[e.cls if e.cls != "soft" or e.kin == "inf" else "armor"] * (e.stealth if e.cls == "air" else g.scp.veil(e, false)); if o.pos.distance_squared_to(e.pos) > r * r: return false
	return e.cls == "air" or Map.los(o.pos + Vector3(0, TALL, 0), e.center() + Vector3(0, 1.5, 0))
func sees(o: Ent, e: Ent) -> bool: return o.radar and not o.out and o.in_v == null and (e.cls == "air" or e.dom == "drone")
func near(tm: int, p: Vector3) -> bool: return sets[tm].any(func(q): return q.alive and q.pos.distance_to(p) < DRONE)
func update(dt: float) -> void:
	t -= dt; beep_t -= dt
	if t > 0: return
	t = .5
	for u in fitted: if not u.alive and u.m.has("rset"): if is_instance_valid(u.m.rset): u.m.rset.queue_free()
	fitted = fitted.filter(func(u): return u.alive)
	for i in 2: sets[i] = g.live.filter(func(e): return e.radar and e.team == i and e.alive and not e.out and e.in_v == null)
	if sets[0].is_empty() or g.demo: return
	_incoming()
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
func _incoming() -> void: # what flies towards a small radar and will come down near it
	var H := {}
	for p in g.threats:
		if p.dead or p.team != 1 or p.w.k == "bullet": continue
		var v: Vector3 = p.vel; if v.length() < 30: continue
		for o in sets[0]:
			var d: Vector3 = o.pos - p.pos; var L := d.length(); if L > INC or inc.get(o, -1e9) + AGAIN > g.match_t: continue
			var flat := Vector2(d.x, d.z); var fv := Vector2(v.x, v.z); var miss := absf(flat.cross(fv.normalized())) if fv.length() > 20 else flat.length() # how far beside the radar it passes
			if p.tgt != null: miss = p.tgt.pos.distance_to(o.pos)
			elif p.get("tpt", null) is Vector3 and p.w.k == "missile": miss = p.tpt.distance_to(o.pos)
			if miss > 1200 or flat.dot(fv) < 0 and flat.length() > 600: continue
			var ty: String = "shells" if p.w.k == "shell" else "bombs" if p.w.k == "bomb" else "rockets" if p.w.k == "rocket" or p.w.scatter > 0 else "missile"
			if not H.has(o): H[o] = [ty, 0, L / v.length()]
			H[o][1] += 1; H[o][2] = minf(H[o][2], L / v.length())
	for o in H:
		inc[o] = g.match_t; for q in sets[0]: if q.pos.distance_to(o.pos) < 3000: inc[q] = g.match_t # one warning for one place
	var done := []
	for o in H:
		if done.any(func(q): return q.pos.distance_to(o.pos) < 3000): continue
		done.append(o); var s := "INCOMING %s at %s, %d seconds" % [H[o][0], "your vehicle" if o.is_player else g.cmd.place(o.pos.x + Map.ox, o.pos.z + Map.oz), maxi(1, roundi(H[o][2]))]; last = s; g.hud.feed(s, 1, "", 1, "")
		if g.state == "cmd" or (g.player != null and g.player.alive and g.player.pos.distance_to(o.pos) < 4000): g.hud.msg(s, Color(1, .5, .4)); g.fx.beep(1700)
func _warn(L: Array) -> void:
	L.sort_custom(func(a, b): return a[0] < b[0]); var e: Ent = L[0][1]; var o: Ent = L[0][2]; var dr: bool = e.dom == "drone"; var n: int = L.filter(func(q): return (q[1].dom == "drone") == dr).size()
	var d: Vector3 = e.pos - o.pos; var w: String = ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"][posmod(roundi(atan2(d.x, -d.z) / (PI / 4)), 8)]
	var s := "Radar, %s: %s %s to the %s" % ["your vehicle" if o.is_player else g.cmd.place(o.pos.x + Map.ox, o.pos.z + Map.oz), ("%d drones" % n if n > 1 else "drone") if dr else ("%d aircraft" % n if n > 1 else "aircraft"), g.hud.km(L[0][0]), w]
	last = s; g.hud.feed(s, 1, "", 1, "")
	if beep_t > 0 or not (g.state == "cmd" or (g.player != null and g.player.alive and g.player.pos.distance_to(o.pos) < 15000)): return
	beep_t = 10.0; g.hud.msg(s, Color(1, .8, .4)); g.fx.beep(950)
