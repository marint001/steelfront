extends RefCounted
# Helipads (g.pads): the defence "hpad" (src/js/detail_forts.js), built at a flag, a bridge or a base like any other (forts.gd). Two helicopters have room on one.
# A helicopter of either side that only waits, holds a place or guards a flag within NEAR metres of a free one lands there and stops its rotor, instead of hovering until it is
# needed. It takes off again by itself for an order, for an enemy it wants to fight and when somebody shoots at it. On the pad it is repaired, and loaded soldiers stay on board.
# Ent.pad: {} or {e: the pad, i: which half, st: "in", "down", "up", t: when it thinks again}
const NEAR := 1500.0  # metres from the place it waits at
const HALF := 9.6     # metres from the middle of the pad to the middle of each half
const FOOT := 1.6     # height of a helicopter's middle above its wheels, as in heli_move
const DECK := .16     # thickness of the concrete above the ground
const SPIN := 7.0     # seconds until the rotor stands still or turns fast enough
var g; var tops := []; var tt := 0.0 # tops: [x, z, y] of every pad, in world metres
func setup(game) -> void: g = game
func clear() -> void: tops = []; tt = 0.0
func update(dt: float) -> void:
	tt -= dt; if tt > 0: return
	tt = 2.0; _list()
func _list() -> void:
	tops = []
	for tm in 2: for e in all(tm): tops.append([e.pos.x + Map.ox, e.pos.z + Map.oz, e.pos.y + DECK])
func level(x: float, z: float, r: float) -> float: # the concrete lies on the highest ground under it
	var h := Map.height(x, z); for i in 8: h = maxf(h, Map.height(x + cos(i * PI / 4) * r, z + sin(i * PI / 4) * r))
	return h
func under(p: Vector3) -> float: # height of the ground or of a pad there
	var h := Map.ghw(p)
	for q in tops: if absf(q[0] - p.x - Map.ox) < 22 and absf(q[1] - p.z - Map.oz) < 22: h = maxf(h, q[2])
	return h
func all(tm: int) -> Array: # those that can be used
	var L := []
	for S in g.fort.places(tm): for e in S.structs: if e.type == "hpad" and e.alive and not e.out: L.append(e)
	return L
func at(e: Ent, i: int) -> Vector3: var d := Vector3(HALF * (1 if i else -1), DECK + FOOT, 0).rotated(Vector3.UP, e.yaw); return e.pos + d
func busy(e: Ent, i: int, u: Ent) -> bool:
	var q := at(e, i)
	for h in g.live:
		if h == u or not h.alive or h.dom != "heli" or h.team != e.team: continue
		if h.pad.get("e") == e and h.pad.i == i or Vector2(h.pos.x - q.x, h.pos.z - q.z).length() < 9 and h.pos.y < q.y + 12 or h.pad.is_empty() and h.goal != Vector3.INF and Vector2(h.goal.x - q.x, h.goal.z - q.z).length() < 6: return true
	return false
func spare(u: Ent, p: Vector3, r: float) -> Array: # the nearest free half within r metres of p: [pad, half], or []
	var b := []; var bd := r
	for e in all(u.team):
		var d := Vector2(e.pos.x - p.x, e.pos.z - p.z).length(); if d >= bd: continue
		for i in 2: if not busy(e, i, u): b = [e, i]; bd = d; break
	return b
func rest_at(u: Ent, S: Dictionary) -> Vector3: # where a helicopter that flies home to this base or flag lands, INF without a free pad
	if u.dom != "heli" or S.is_empty(): return Vector3.INF
	var q := spare(u, Map.local(S.x, S.z), g.fort.REACH if not S.has("post") else 400.0); return at(q[0], q[1]) if not q.is_empty() else Vector3.INF

func idle(u: Ent) -> bool: # nothing to do where it is
	if u.tgt != null and u.tgt.alive or u.quiet_t > g.match_t or not u.job.is_empty() or u.ride != null or g.mis.jobs.has(u) or g.pln.busy(u): return false
	if u.goal == Vector3.INF or Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() > NEAR * 2: return false
	if not u.ord.is_empty(): return u.ord.tgt == null and u.ord.get("esc") == null and u.ord.pat == 0 and not u.ord.has("trip") and not u.ord.has("lz") and not u.ord.has("lift") and not u.ord.has("board") and not (g.tr.seats(u) > 0 and not u.cargo.is_empty() and not u.ord.keep and not u.ord.stay)
	if u.rest > g.match_t: return true
	if g.tr.seats(u) > 0: return u.rtb and g.tr.picks(u) and g.tr.aims(u).is_empty() or g.autonomy(u.team) == 0 and g.hq.led(u.team)
	if u.rtb: return u.hp < u.d.hp
	return g.hq.led(u.team) and (g.autonomy(u.team) == 0 or g.autonomy(u.team) == 1 and not u.post.is_empty())
func turn(u: Ent, dt: float) -> void: u.swing = move_toward(u.swing, 1.0 if still(u) else 0.0, dt / SPIN) # Ent.swing: 0 the rotor turns, 1 it stands still
func step(u: Ent, dt: float) -> bool: # true: it is landing, waiting on a pad or taking off, nobody else moves it
	var K := u.pad; if u.swing > 0 or K.has("e"): turn(u, dt)
	if not K.has("e"):
		if g.match_t < K.get("t", 0.0) or tops.is_empty(): return false
		u.pad = {t = g.match_t + randf_range(2, 4)}
		if not idle(u): return false
		var q := spare(u, u.goal, NEAR); if q.is_empty(): return false
		u.pad = {e = q[0], i = q[1], st = "in", t = g.match_t + 2}; K = u.pad
	var e: Ent = K.e
	if not e.alive or e.out: u.pad = {t = g.match_t + 5}; return false
	if K.st != "up" and g.match_t >= K.t: K.t = g.match_t + 1.0; if not idle(u) or Vector2(u.goal.x - e.pos.x, u.goal.z - e.pos.z).length() > NEAR + 300: K.st = "up" if K.st == "down" else "off"
	if K.st == "off": u.pad = {t = g.match_t + 4}; return false # it was still in the air
	var p := at(e, K.i); var d := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z); var dd := d.length(); var h := u.pos.y - p.y
	match K.st:
		"in":
			var sp := 0.0 if dd < .4 else minf(u.d.spd * .8, dd * .4); var w := d / maxf(.1, dd) * sp; var f := minf(1, dt * (1.0 if dd > 60 else 1.8)); u.vel.x += (w.x - u.vel.x) * f; u.vel.z += (w.z - u.vel.z) * f
			var alt := p.y if dd < 5 else maxf(maxf(Map.ghw(u.pos + u.vel * 1.5), Map.ghw(u.pos + u.vel * 4)), maxf(Map.ghw(u.pos), p.y)) + (22.0 if dd < 300 else 50.0)
			u.vel.y = clampf((alt - u.pos.y) * .8, (-1.4 if h < 4 else -4.0) if h < 14 else -11.0, 14)
			if dd > 25: u.yaw += clampf(angle_difference(u.yaw, atan2(d.x, d.z)), -1.2 * dt, 1.2 * dt)
			else: u.yaw += clampf(angle_difference(u.yaw, e.yaw), -.8 * dt, .8 * dt)
			g.heli_move(u, dt); if u.alive and dd < 1.2 and h < .25: K.st = "down"; u.vel = Vector3.ZERO
		"down":
			u.pos = u.pos.lerp(p, minf(1, dt * 2)); u.vel = Vector3.ZERO; u.pitch = lerpf(u.pitch, 0, minf(1, dt * 2)); u.roll = lerpf(u.roll, 0, minf(1, dt * 2)); u.yaw += clampf(angle_difference(u.yaw, e.yaw), -.3 * dt, .3 * dt)
		"up": # first the rotor, then straight up
			if u.swing > .25: u.pos = p; return true
			u.vel.x *= 1 - minf(1, dt * 2); u.vel.z *= 1 - minf(1, dt * 2); u.vel.y += (9.0 - u.vel.y) * minf(1, dt); g.heli_move(u, dt); if h > 22: u.pad = {t = g.match_t + 6}
	return true
func still(u: Ent) -> bool: return u.pad.get("st", "") == "down" and not u.is_player # its rotor stops
func say(u: Ent) -> String: # for the list of units and Commander mode
	match u.pad.get("st", ""):
		"down": return "On the helipad" + (", being repaired" if u.hp < u.d.hp else "")
		"in": return "Landing on the helipad"
	return ""
