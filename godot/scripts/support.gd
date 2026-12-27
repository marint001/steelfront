extends RefCounted
# Air support for the player who fights as one unit (key P): the nearest free planes and attack helicopters of the side that carry something against ground targets
# are sent to the crosshair. They are real units of the army: they have to fly there, can be shot down and go home to rearm by themselves.
const WAIT := 45.0     # seconds between two calls
const SEND := 2        # aircraft per call
const NEAR := 500.0    # an enemy this close to the crosshair becomes the target, otherwise they search the area
const LONG := 360.0    # after this time they are free again
var g; var cd := 0.0; var out: Array = [] # [aircraft, seconds left, target]
func clear() -> void: cd = 0.0; out = []
func armed(u: Ent, t: Ent) -> bool: # something left that hurts what is on the ground
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if u.ammo[i] <= 0 or w.lock == "air" or not (w.k in ["bomb", "rocket"] or w.lock == "ground" or g.sto.land(w)) or t != null and t.unit and g.sto.land(w): continue
		if t == null or g.can_hit(w, t) and not g.sqd.waste(u, w, t): return true
	return false
func idle(u: Ent, t: Ent) -> bool:
	if not u.unit or not u.alive or u.team != g.me or u.is_player or u.extra or not (g.fgt(u) or g.bmr(u) or u.type == "heli") or not u.ord.is_empty() or u.hp < u.d.hp * .5: return false
	return armed(u, t) and not (u.dom == "jet" and u.op.get("st", "") in ["inb", "final", "in", "serve"])
func target(p: Vector3) -> Ent: # only what Blue has spotted
	var b: Ent = null; var bd := NEAR
	for e in g.live:
		if e.team == g.me or not e.alive or e.cls == "air" or e.dom == "drone" or not g.fog.known(e, g.me): continue
		var d: float = e.pos.distance_to(p); if d < bd: bd = d; b = e
	return b
func secs(u: Ent, p: Vector3) -> float: return u.pos.distance_to(p) / maxf(u.d.spd, 30.0) + (60.0 if u.gnd else 0.0)
func call_in(p: Vector3) -> int:
	if cd > 0: g.hud.msg("Air support can be called again in %d s" % ceili(cd), Color(1, .69, .66)); return 0
	if g.city.closed(Vector2(p.x + Map.ox, p.z + Map.oz)): return 0
	var t := target(p); var L: Array = g.live.filter(func(u): return idle(u, t))
	if L.is_empty(): g.hud.msg("No free aircraft with weapons against ground targets", Color(1, .69, .66)); return 0
	L.sort_custom(func(a, b): return secs(a, p) < secs(b, p)); L = L.slice(0, SEND)
	send(L, p, t); var s := secs(L[0], p); cd = WAIT; g.hud.msg("Air support: %d × %s, %s, there in about %s" % [L.size(), L[0].d.n, "target " + t.d.n if t != null else "searching the area", "%d s" % roundi(s) if s < 100 else "%d min" % ceili(s / 60)]); return L.size()
func send(L: Array, p: Vector3, t: Ent) -> void: # also the air strike of the commander, see missions.gd
	out = out.filter(func(q): return not L.has(q[0]))
	for u in L: u.ord = g.tr.order_at(p.x + Map.ox, p.z + Map.oz, t); u.rtb = false; u.lk = 0; g.ops.recall(u); g.pick_goal(u); out.append([u, LONG, t])
func update(dt: float) -> void:
	cd = maxf(0, cd - dt); if out.is_empty(): return
	var told := false
	for q in out:
		q[1] -= dt; var u: Ent = q[0]; var t: Ent = q[2]
		if t != null and not t.alive:
			q[1] = 0.0; if not told: g.hq.msg(u.team, "Air support: %s destroyed" % t.d.n); told = true
		if q[1] <= 0 and u.alive and not u.ord.is_empty() and u.ord.tgt == t: u.ord = {}; g.tr.rethink(u)
	out = out.filter(func(q): return q[1] > 0 and q[0].alive and not q[0].ord.is_empty())
