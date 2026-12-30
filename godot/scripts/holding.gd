extends RefCounted
# Holding patterns (g.hld), the same for both sides: planes that attack the same target wait for each other in a racetrack, just before the enemy's radars and missiles
# reach them. When all are there, those against radars and those that jam go in first, the others LEAD seconds later. One plane alone does not wait.
# Strike plans (strike.gd) use the same place and the same racetrack.
const LEG := 9000.0      # metres: straight part of the racetrack
const WIDE := 5000.0     # between its two sides
const BACK := 6000.0     # metres in front of the first circle
const NEAR := 4000.0     # it begins to circle this far before the place
const WAIT := 150.0      # seconds after the first one has arrived
const LEAD := 25.0
const LATE := 90000.0    # metres: nobody waits for one that is further away
const STACK := 250.0     # metres of height between two planes
const EVERY := .5
var g; var t := 0.0; var runs := [{}, {}]; var hold := {} # runs: for each side {target: {at, ax, d, t0, go, seen}}; hold: {plane: [run, number]}
func clear() -> void: t = 0.0; runs = [{}, {}]; hold = {}
func _w(u: Ent) -> Vector2: return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
func early(u: Ent) -> bool: return u.d.has("ecm") or range(u.w.size()).any(func(i): return u.w[i].arm and g.sto.left(u, i) > 0) # against radars, or jams for the others

# ---------------- where ----------------
func zones(tm: int, y: float, st: float, radars := true) -> Array: # [x, z, metres]: the air defence and the radars this side knows. st: how far away this plane is spotted, 1 = normal
	var Z: Array = g.awy.danger(tm, y); if not radars: return Z
	for s in g.fort.places(1 - tm):
		for e in s.structs: if e.alive and not e.out and e.see > 8000 and not g.emc.off(e) and g.fog.known(e, tm): Z.append([e.pos.x + Map.ox, e.pos.z + Map.oz, minf(60000, e.see) * minf(1, st)])
	return Z
func _in(Z: Array, p: Vector2) -> bool: return Z.any(func(q): return Vector2(q[0], q[1]).distance_squared_to(p) < q[2] * q[2])
func place(tm: int, a: Vector2, b: Vector2, y: float, st: float) -> Dictionary: # for planes that fly from a to b: {at, ax, d}, {} when there is nothing to wait for
	for radars in [true, false]: # already in reach of their radars: then at least outside their missiles
		var Z := zones(tm, y, st, radars); if not _in(Z, b): return {}
		if _in(Z, a): continue
		var L := a.distance_to(b); var s := 0.0; while s < L and not _in(Z, a.lerp(b, s / L)): s += 1500.0
		var at := a.lerp(b, maxf(0, s - 1500.0 - BACK) / L); return {at = at, ax = (b - a).normalized(), d = at.distance_to(b)}
	return {}

# ---------------- the racetrack ----------------
func track(u: Ent, H: Dictionary, k: int) -> Vector3: # where to steer; u.throttle
	var f: Vector2 = H.ax; var side := f.orthogonal(); var me: Vector2 = _w(u) - H.at; var L := u.lane; var x := me.dot(side); var out: bool = L.get("leg", false)
	if out and x > LEG / 2: out = false
	elif not out and x < -LEG / 2: out = true
	L.leg = out; var s := 1.0 if out else -1.0; var lane := f * (0.0 if out else -WIDE) # across the way in, so nobody comes closer while he waits
	var to: Vector2 = side * s * (LEG / 2 + 3500) + lane - me; if me.length() > LEG * 1.5: to = side * s * LEG * .3 + lane - me
	u.throttle = .5 if me.length() < LEG * 2 else .9; var des: Vector3 = g.awy.hold(u, Vector3(to.x, 0, to.y)); des.y = clampf(des.y + (k % 6) * STACK / maxf(900, u.speed * 11), -.2, .2); return des.normalized()

# ---------------- planes with an ordinary order, and the AI's ----------------
func aim(u: Ent) -> Ent: # what it is going to attack on the ground
	var e = u.ord.get("tgt"); if e == null: e = u.tgt
	return e if e != null and e.alive and e.team != u.team and e.cls != "air" else null
func fits(u: Ent) -> bool: return u.dom == "jet" and u.unit and u.alive and not u.is_player and u.team >= 0 and not u.rtb and not u.direct and u.ord.get("esc") == null and not g.pln.busy(u) and not g.stk.flies(u) and (g.fgt(u) or g.bmr(u)) and u.hp > u.d.hp * .4 and u.op.get("st", "") in ["", "taxi", "roll", "climb"]
func waits(u: Ent) -> bool: return hold.has(u) and (u.tgt == null or u.tgt.cls != "air")
func steer(u: Ent) -> Vector3: return track(u, hold[u][0], hold[u][1])
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = EVERY; hold = {}; var G := [{}, {}]
	for u in g.live:
		if u.dom != "jet" or not fits(u): continue
		var e := aim(u); if e == null: continue
		if G[u.team].has(e): G[u.team][e].append(u)
		else: G[u.team][e] = [u]
	for tm in 2:
		for e in runs[tm].keys(): if not e.alive or not G[tm].has(e) and runs[tm][e].seen < g.match_t - 60: runs[tm].erase(e)
		for e in G[tm]: _group(tm, e, G[tm][e])
func _group(tm: int, e: Ent, L: Array) -> void:
	var c := _w(e); var R: Dictionary = runs[tm]
	if not R.has(e):
		if L.size() < 2: return
		var F: Array = L.filter(func(u): return u.op.is_empty() and not u.gnd); if F.is_empty(): return
		var first: Ent = F[0]; var st := 0.0; for u in F: st = maxf(st, u.stealth); if _w(u).distance_squared_to(c) < _w(first).distance_squared_to(c): first = u
		var H := place(tm, _w(first), c, g.awy.cruise(first), st); H.t0 = -1.0; H.go = -1.0; R[e] = H; H.seen = g.match_t
	var H: Dictionary = R[e]; H.seen = g.match_t; if not H.has("at") or H.go >= 0 and g.match_t >= H.go + LEAD: return # nothing to wait for, or they are on their way
	var here := L.filter(func(u): return u.op.is_empty() and _w(u).distance_to(c) < H.d + NEAR); if here.is_empty(): return
	if H.t0 < 0: H.t0 = g.match_t
	if H.go < 0:
		var far := L.filter(func(u): return not here.has(u) and _w(u).distance_to(H.at) < LATE)
		if far.is_empty() or g.match_t - H.t0 > WAIT: H.go = g.match_t if here.any(early) and not here.all(early) else maxf(0, g.match_t - LEAD); if g.hq.led(tm) and here.size() > 1: g.hq.feed(tm, "%d planes are together and attack %s%s" % [here.size(), e.d.n, ", those against radars first" if H.go == g.match_t else ""])
	var k := 0
	for u in here: if _w(u).distance_to(c) > H.d - 12000 and (H.go < 0 or not early(u) and g.match_t < H.go + LEAD): hold[u] = [H, k]; k += 1 # who is through already does not turn back
func say(u: Ent) -> String: return "waits for the others outside their radars" if waits(u) and u.op.is_empty() else ""
