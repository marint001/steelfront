extends RefCounted
# Escorts of every kind and formations on the ground (g.cvy). An escort has an order with `esc` (Ent.ord.esc), the unit it protects.
# Destroyers around a ship: transport.gd (guard, formation). Here: fighters beside planes, attack helicopters and boats beside what they protect, vehicles behind vehicles.
# Vehicles that get one order together share ord.grp: they drive at the speed of the slowest, wait for each other, go in a column on roads and side by side in open country.
const NEAR := {jet = 12000.0, heli = 3000.0, ground = 2500.0, sea = 9000.0} # how far from what it protects an escort goes for an enemy
const SHAPES := ["In a wedge", "In a line", "In a column", "Each alone"]
const LOST := 1500.0 # metres: nobody waits for one who is further behind
const AUTO := 900.0  # seconds the AI lets a fighter escort
var g; var shape := 0; var n_id := 1; var wait := 5.0
func clear() -> void: n_id = 1; wait = 5.0
# ---------------- who may escort whom ----------------
func pair(u: Ent, v: Ent) -> bool:
	if u == v or v == null or not u.unit or not v.unit or not u.alive or not v.alive or u.team != v.team or u.is_player or u.in_v != null or v.in_v != null or v.dom == "drone" or v.ord.get("esc") == u: return false
	if u.type == "ship" or u.type == "rboat": return v.dom == "sea" and not v.d.has("ram")
	if g.fgt(u): return v.dom == "jet" or v.dom == "heli"
	if u.type == "heli": return v.dom in ["heli", "ground"] or g.nav.boat(v) and not v.d.has("ram")
	return u.dom == "ground" and v.dom == "ground" and u.kin != "inf" and v.kin != "inf" and u.type != "tel"
func able(u: Ent) -> bool: return u.type in ["ship", "rboat", "heli"] or g.fgt(u) or u.dom == "ground" and u.kin != "inf" # is it one that protects others?
func all(v: Ent) -> Array: return g.live.filter(func(e): return e.alive and e.unit and e.ord.get("esc") == v)
func ready(u: Ent) -> bool: return able(u) and not u.is_player and not u.extra and u.hp > u.d.hp * .5 and (u.ord.is_empty() or u.ord.done >= 0 and not u.ord.ret and not u.ord.keep)
func call_up(v: Ent, n: int) -> int: # the nearest that fit and have nothing better to do. Returns how many protect it now
	var L: Array = g.live.filter(func(e): return e.team == v.team and e.dom != "ground" and ready(e) and pair(e, v) and not (e.type == "ship" and g.nav.on_river(v).size() > 0)); L.sort_custom(func(a, b): return a.pos.distance_squared_to(v.pos) < b.pos.distance_squared_to(v.pos)); var k := all(v).size()
	for e in L: if k < n and g.tr.escort(e, v): k += 1
	return k
func who(v: Ent) -> String: return "fighter or attack helicopter" if v.dom == "heli" else "fighter" if v.dom == "jet" else "destroyer or river boat" if g.nav.boat(v) else "destroyer" if v.dom == "sea" else "attack helicopter"
func say(v: Ent, k: int) -> String: return "%d escort%s for %s" % [k, "" if k == 1 else "s", v.d.n] if k > 0 else "No free %s" % who(v)
func hunts(u: Ent, e: Ent) -> bool: # may this escort go for that enemy?
	var v: Ent = u.ord.esc; return (u.dom != "jet" or e.cls == "air") and e.pos.distance_to(v.pos) < NEAR[u.dom]
# ---------------- where an escort goes ----------------
func rank(u: Ent) -> int: var v: Ent = u.ord.esc; var L := all(v).filter(func(e): return e.dom == u.dom); return L.find(u)
func spot(v: Ent, side: float, ahead: float) -> Vector3: return v.pos + Vector3(side, 0, ahead).rotated(Vector3.UP, v.yaw)
func near(u: Ent, dt: float) -> void: # helicopters, boats and vehicles: moves u.goal along
	var v: Ent = u.ord.esc; u.gt = 30; u.wt -= dt; if u.wt > 0 and u.goal != Vector3.INF: return
	u.wt = 1.5; var k := maxi(0, rank(u)); var s := 1.0 if k % 2 == 0 else -1.0; var row := k / 2; var moves := v.vel.length() > 1.5; var to: Vector3
	match u.dom:
		"heli": to = spot(v, s * (110 + row * 90), 40 - row * 90) + v.vel * 5
		"sea": to = spot(v, s * (v.r + 65 + row * 50), -20 - row * 90) + v.vel * 5
		_: to = spot(v, 0, -v.r - 16 - k * 20) if moves else spot(v, s * (v.r + 14), 4 - row * 18) # behind it on the move, beside it when it stands
	u.ord.x = v.pos.x + Map.ox; u.ord.z = v.pos.z + Map.oz; var far := u.pos.distance_to(to)
	if u.dom == "heli": u.goal = to; return
	if u.goal != Vector3.INF and u.goal.distance_to(to) < 12: return
	if u.dom == "ground" and not Map.open(to): to = v.pos
	u.goal = to
	if far < 350: u.path = PackedFloat64Array(); u.pi = 0; u.routed = true; return # straight there
	if u.dom == "ground": u.wt = 9.0
	u.routed = false
func jet(u: Ent) -> Vector3: # where a fighter steers with nothing to shoot at, and u.throttle. ord.van: metres in front of what it protects, in a strike plan
	var v: Ent = u.ord.esc; u.ord.x = v.pos.x + Map.ox; u.ord.z = v.pos.z + Map.oz; u.goal = v.pos; u.gt = 30
	if waits(u) and v.speed < 5 and u.op.is_empty() and g.ops.home(u): return u.fwd # both land; while it queues for the runway to take off, the escort circles
	var k := maxi(0, rank(u)); var s := 1.0 if k % 2 == 0 else -1.0; var q := Vector3(v.pos.x - u.pos.x, 0, v.pos.z - u.pos.z); var up: float = maxf(g.awy.with(u, v.pos.y + 90), Map.ghw(u.pos) + 350) - u.pos.y
	if v.gnd or v.speed < u.d.minSpd * 1.15: # it cannot fly that slowly: circles around it
		var r := 1400.0 + 250 * k; var d := q.length(); var a := q.normalized(); var tan_ := Vector3(a.z, 0, -a.x) * s; var des := (tan_ + a * clampf((d - r) / 500, -1, 3)).normalized(); des.y = clampf(up / 600, -.3, .4); u.throttle = .35 if d < r * 3 else .9; return des.normalized()
	var f := Vector3(v.fwd.x, 0, v.fwd.z).normalized(); var side := Vector3(f.z, 0, -f.x); var to := q + side * s * (220 + 160 * (k / 2)) - f * (120 + 160 * (k / 2) - float(u.ord.get("van", 0.0)))
	return follow(u, v, to, up)
func follow(u: Ent, v: Ent, to: Vector3, up: float) -> Vector3: # to its place `to` beside v, `up` metres higher, at the speed of v. Also for formations of a strike plan
	var f := Vector3(v.fwd.x, 0, v.fwd.z).normalized(); var side := Vector3(f.z, 0, -f.x); var along := to.dot(f); var off := to.length(); var want: float = maxf(v.speed + along * .06, v.speed * .7); var late := off > 4000 and along > 0; var over: bool = along < (-12000.0 if v.speed > u.d.minSpd * 2 else -4000.0) # far in front of it: slowing down is not enough
	if late: u.throttle = 1.2 if g.awy.dash(u, off) or v.speed > u.speed else .95
	elif over: u.throttle = .6 # it turns round
	else: u.throttle = clampf((want - u.d.minSpd) / (u.d.maxSpd - u.d.minSpd), 0, 1) if want < u.d.maxSpd or u.speed > want + 5 else 1.2 # with the afterburner next to a fast bomber
	var h := to.normalized() if off > 2500 and along > 0 or over else (f * maxf(700, along) + side * to.dot(side)).normalized(); var y := clampf(up / 500, -.35, .4)
	if late: # speed first, or it falls behind on the way up
		y = minf(y, maxf(.02, g.awy.climb(u))); if off < 15000 and not v.is_player: v.lane.slow = g.match_t + 1.0 # it does not run away from those who are nearly there
	h.y = y; return h.normalized()
func waits(u: Ent) -> bool: var v = u.ord.get("esc"); return v != null and v.alive and v.dom == "jet" and v.gnd and v.op.get("st", "park") in ["park", "serve", "in"] # both are still on the ground
func deep(u: Ent, v: Ent) -> Vector3: # a destroyer whose place is too shallow: as close as it gets to a landing craft at the beach
	if u.ord.get("deep_t", 0.0) > g.match_t: return Map.local(u.ord.dx, u.ord.dz)
	var b := u.pos; var bs := 1e18
	for r in [700.0, 1300.0, 2200.0, 3500.0, 5500.0, 8500.0, 13000.0]:
		for i in 16: var q: Vector3 = v.pos + Vector3(sin(i * TAU / 16), 0, cos(i * TAU / 16)) * r; var s: float = r * 2 + q.distance_to(u.pos) * .3; if s < bs and Map.in_bounds(q) and Map.gh(q) < -10 and Map.gh(q + (q - v.pos).normalized() * 250) < -10: bs = s; b = q
	u.ord.deep_t = g.match_t + 8; u.ord.dx = b.x + Map.ox; u.ord.dz = b.z + Map.oz; return b
# ---------------- formations on the ground ----------------
func fits(u: Ent) -> bool: return u.unit and u.dom == "ground" and u.alive and u.in_v == null and not u.is_player
func order(u: Ent) -> int: return 0 if u.type == "tank" else 1 if u.type in ["apc", "hmv"] else 2 if u.type == "aa" else 3
func places(n: int, gap: float) -> Array: # [to the side, ahead] of everybody, the front first
	var P := []
	for k in n:
		match shape:
			1: var row: int = k / 8; var i: int = k % 8; P.append(Vector2(ceilf(i / 2.0) * (1 if i % 2 else -1) * gap, -row * gap * 1.5))
			2: P.append(Vector2(0, -k * gap * 1.2))
			_: var row := k / 7; var i := k % 7; P.append(Vector2(ceilf(i / 2.0) * (1 if i % 2 else -1) * gap, -ceilf(i / 2.0) * gap * .7 - row * gap * 2.2))
	var m := Vector2.ZERO; for q in P: m += q / n
	return P.map(func(q): return q - m)
func plan(L: Array, w: Vector2) -> Dictionary: # unit -> [place in world metres, the group it belongs to]
	var out := {}; if shape == 3: return out
	for foot in [false, true]:
		var U: Array = L.filter(func(u): return fits(u) and (u.kin == "inf") == foot); if U.size() < 2: continue
		var c := Vector2.ZERO; for u in U: c += Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) / U.size()
		var a: float = atan2(w.x - c.x, w.y - c.y) if w.distance_to(c) > 40 else U[0].yaw; var P := places(U.size(), 9.0 if foot else 20.0); U.sort_custom(func(x, y): return order(x) < order(y))
		var me := U.map(func(u): return Vector2(u.pos.x + Map.ox - c.x, u.pos.z + Map.oz - c.y).rotated(a)); var better := true; var tries := 0
		while better and tries < 30: # nobody crosses the way of a neighbour of the same kind
			better = false; tries += 1
			for i in U.size(): for j in i:
				if order(U[i]) == order(U[j]) and me[i].distance_squared_to(P[i]) + me[j].distance_squared_to(P[j]) > me[i].distance_squared_to(P[j]) + me[j].distance_squared_to(P[i]) + 1: var x: Vector2 = P[i]; P[i] = P[j]; P[j] = x; better = true
		var G := {id = n_id, L = U, at = {}, yaw = a, t = 0.0, still = {}, cap = {}, side = {}, foot = foot}; n_id += 1
		for i in U.size(): G.at[U[i]] = P[i]; out[U[i]] = [w + P[i].rotated(-a) + (Vector2.ZERO if not foot or L.size() == U.size() else -Vector2(sin(a), cos(a)) * 45), G]
	return out
func left(u: Ent) -> float: # metres still to drive
	var x := u.pos.x + Map.ox; var z := u.pos.z + Map.oz; var s := 0.0
	for i in range(u.pi, u.path.size() - 1, 2): s += Vector2(u.path[i] - x, u.path[i + 1] - z).length(); x = u.path[i]; z = u.path[i + 1]
	return s + Vector2(u.goal.x + Map.ox - x, u.goal.z + Map.oz - z).length()
func grp(u: Ent) -> Dictionary: return u.ord.get("grp", {}) if u.ord.get("done", 0.0) < 0 else {}
func _tick(G: Dictionary) -> void: # once a second: who has to wait for whom
	G.t = g.match_t + 1.0; G.cap = {}; G.side = {}; var M := []; var road := false; var c := Vector2.ZERO
	for u in G.L:
		if not u.alive or u.in_v != null or u.is_player or u.goal == Vector3.INF or not is_same(grp(u), G): continue
		G.still[u] = G.still.get(u, 0) + 1 if absf(u.speed) < 1 else 0; if G.still[u] > 40: continue # it is fighting or stuck: the others go on
		M.append([left(u), u]); road = road or u.paved()
	if M.size() < 2: return
	M.sort_custom(func(a, b): return a[0] < b[0]); M = M.filter(func(q): return q[0] < M[0][0] + LOST); if M.size() < 2: return
	var slow := INF; for q in M: slow = minf(slow, q[1].d.spd); c += Vector2(q[1].pos.x, q[1].pos.z) / M.size()
	if road and not G.foot: slow *= 1.25 # as in drive() in game.gd: on a road everybody is faster, also in a column
	var last: float = M[-1][0]; var gap: float = 7.0 if G.foot else 28.0; var far := 0.0; if not road: for q in M: far = maxf(far, q[0] + G.at[q[1]].y)
	for i in M.size():
		var u: Ent = M[i][1]; var want: float = last - (M.size() - 1 - i) * gap if road else far - G.at[u].y # how far it should still have to go; less than that: it is ahead of its place
		G.cap[u] = slow * clampf(1.0 - (want - M[i][0] - 8) / 90, .3, 1) if want > M[i][0] - 2 else INF
		if not road and M[0][0] > 150: var o := Vector2(u.pos.x, u.pos.z) - c; G.side[u] = clampf((G.at[u].x - o.rotated(G.yaw).x) / 60, -.45, .45)
func pace(u: Ent, sp: float) -> float: # the speed it may drive
	var G := grp(u); if G.is_empty(): return sp
	if g.match_t >= G.t: _tick(G)
	return minf(sp, G.cap.get(u, INF))
func lean(u: Ent) -> float: var G := grp(u); return 0.0 if G.is_empty() else G.side.get(u, 0.0) # turns towards its place in the formation
# ---------------- the AI ----------------
func step(dt: float) -> void: # fighters go with bombers, transport planes and AWACS wherever the AI decides for itself
	wait -= dt; if wait > 0: return
	wait = 12.0
	for t in 2:
		for u in g.live: if u.team == t and u.ord.has("auto") and u.ord.esc != null and (g.match_t > u.ord.auto or u.ord.esc.gnd and not u.gnd): u.ord = {}; g.tr.rethink(u)
		if g.hq.led(t) and g.autonomy(t) < 2: continue
		var F: Array = g.live.filter(func(u): return u.team == t and u.dom == "jet" and g.fgt(u)); var busy := F.filter(func(u): return u.ord.get("esc") != null).size()
		for v in g.live:
			if v.team != t or v.dom != "jet" or not (g.bmr(v) or v.type == "cargo" or v.d.has("orbit") and not v.d.has("crew")) or v.gnd or v.is_player or not all(v).is_empty() or busy * 3 >= F.size(): continue
			var b: Ent = null; var bd := 60000.0; for u in F: if u.ord.is_empty() and ready(u) and not u.gnd and u.tgt == null and not u.rtb and pair(u, v): var d: float = u.pos.distance_to(v.pos); if d < bd: bd = d; b = u
			if b != null and g.tr.escort(b, v): b.ord.auto = g.match_t + AUTO; busy += 1
# ---------------- saving ----------------
func pack(u: Ent) -> Array: var G := grp(u); return [] if G.is_empty() else [G.id, G.at[u].x, G.at[u].y, G.yaw, G.foot]
func unpack(u: Ent, a: Array, got: Dictionary) -> void:
	if a.is_empty() or u.ord.is_empty(): return
	if not got.has(a[0]): got[a[0]] = {id = n_id, L = [], at = {}, yaw = a[3], t = 0.0, still = {}, cap = {}, side = {}, foot = a[4]}; n_id += 1
	var G: Dictionary = got[a[0]]; G.L.append(u); G.at[u] = Vector2(a[1], a[2]); u.ord.grp = G
