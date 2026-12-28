extends RefCounted
# Boats (g.nav): the way over the sea and along rivers, landing craft, river boats and sea drones. Tables: src/js/navy.js, models: src/js/detail_sea.js.
# d.draft marks what may sail up rivers and close to a beach. Destroyers and aircraft carriers use only the sea routes, carriers in deeper water.
# data/sea.bin has one byte for every 500 m: 0 nothing, 1 deep sea, 2 + n land of island n (meta.SEAG.isles). Made by tools/export_godot.mjs.
# data/ways.bin (tools/sea_ways.mjs) has the corners of all coasts and islands and which of them see each other, for ships and for carriers (nets): the shortest way (sea) turns only there.
# Rivers are polylines (Map.riv: x, z, half width, water level); a boat stays on its river, and gets to the sea only where one really reaches it.
# Ent.path, routed and pi work like for vehicles. Ent.ord.board: the landing craft a vehicle or soldier is going to; Ent.job on the craft: {wait, t} while it waits for them.
const C := 500.0; const F := 250.0; const NEAR := 130.0      # how close they come to a landing craft to board
const LOADING := 12.0                       # seconds at the port
const SEES := [4000.0, 4500.0, 9000.0]      # radar of a ship against sea drones, small drones and kamikaze drones
const CLOSE := 500.0                       # nearer than this the big gun of a ship cannot follow a sea drone
const FUSE := .3                            # share of the missiles of a ship that fail against a kamikaze drone
const LAY := 2.0                            # a sea drone is small and fast: the AI lays its guns that much worse
const UP := Vector3(0, 2.5, 0) # where the bow of a sea drone meets a hull
var g; var nets: Array = []; var cells := PackedByteArray(); var w := 0; var h := 0; var x0 := 0.0; var z0 := 0.0; var isles: Array = []
var mouths := {}                            # river: true when it flows into the deep sea
var t := 0.0; var was := {}

func setup(game) -> void:
	g = game; var G: Dictionary = Map.meta.SEAG; w = int(G.w); h = int(G.h); x0 = G.x; z0 = G.z; isles = G.isles
	cells = Map._bytes("sea.bin").decompress(w * h, FileAccess.COMPRESSION_DEFLATE)
	var B: PackedByteArray = Map._bytes("ways.bin").decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE); var o := 16; nets = []
	for k in 2:
		var c := B.decode_s32(k * 8); var m := B.decode_s32(k * 8 + 4); var N := {k = k, room = B.slice(o, o + w * h * 4)}; o += w * h * 4
		N.at = PackedVector2Array(); for s in B.slice(o, o + c * 4).to_int32_array(): N.at.append(_fine(s))
		o += c * 4; N.first = B.slice(o, o + c * 4 + 4).to_int32_array(); o += c * 4 + 4; N.to = B.slice(o, o + m * 2); o += (m * 2 + 3) / 4 * 4; nets.append(N)

# ---------------- where ----------------
func boat(u: Ent) -> bool: return u.dom == "sea" and u.d.has("draft")
func lander(u: Ent) -> bool: return u.type == "lcu"
func wd(p: Vector3) -> Vector2: return Vector2(p.x + Map.ox, p.z + Map.oz)
func cell(x: float, z: float) -> int:
	var i := floori((x - x0) / C); var j := floori((z - z0) / C); return cells[j * w + i] if i >= 0 and j >= 0 and i < w and j < h else 0
func isle(x: float, z: float) -> String: # name of the island flag whose island this is, "" on the mainland
	var c := cell(x, z)
	if c < 2: for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]: # its beaches
		c = cell(x + d.x * C, z + d.y * C); if c >= 2: break
	return isles[c - 2] if c >= 2 else ""
func reach(u: Ent) -> Array: # the flags a unit on the ground can drive or walk to
	if u.dom != "ground": return g.points
	var q := wd(u.pos); var s := isle(q.x, q.y); return g.points.filter(func(p): return p.n == s if s != "" else not p.isl)
func depth(x: float, z: float) -> float: return maxf(0.0, Map.river(x, z)) - Map.height(x, z)
func level(p: Vector3) -> float: return maxf(0.0, Map.river(p.x + Map.ox, p.z + Map.oz))
func floats(u: Ent, p: Vector3) -> bool: return depth(p.x + Map.ox, p.z + Map.oz) > u.d.draft
func riv_at(q: Vector2, r: float) -> Array: # [river, point of it, metres] nearest within r metres, or []
	var b := []; var bd := r * r; var n := ceili(r / Map.RC); var cx := floori(q.x / Map.RC); var cz := floori(q.y / Map.RC)
	for i in range(-n, n + 1): for j in range(-n, n + 1):
		var l = Map.vhash.get(Vector2i(cx + i, cz + j)); if l == null: continue
		for k in range(0, l.size(), 2):
			var p: PackedFloat64Array = Map.riv[l[k]].p; var o: int = l[k + 1] * 4; var d := Vector2(p[o], p[o + 1]).distance_squared_to(q); if d < bd: bd = d; b = [l[k], l[k + 1], 0.0]
	if not b.is_empty(): b[2] = sqrt(bd)
	return b
func riv_pt(k: int, i: int) -> Vector2: var p: PackedFloat64Array = Map.riv[k].p; return Vector2(p[i * 4], p[i * 4 + 1])
func riv_n(k: int) -> int: return Map.riv[k].p.size() / 4
func mouth(k: int) -> bool: # can a boat get from the end of this river to the open sea?
	if not mouths.has(k):
		var e := riv_pt(k, riv_n(k) - 1); var s := _snap(e, 6); var ok = s.x >= 0 and Map.riv[k].p[-1] < .3
		if ok:
			var to := _mid(s); var n := ceili(e.distance_to(to) / 50)
			for i in n + 1: var q := e.lerp(to, float(i) / n); if depth(q.x, q.y) < .9: ok = false; break
		mouths[k] = ok
	return mouths[k]
func on_river(u: Ent) -> Array: # [river, point] while it is on one
	var q := wd(u.pos); if Map.river(q.x, q.y) == Map.NONE or cell(q.x, q.y) == 1: return []
	return riv_at(q, 900.0)

# ---------------- the way ----------------
func _mid(c: Vector2i) -> Vector2: return Vector2(x0 + (c.x + .5) * C, z0 + (c.y + .5) * C)
func _fine(s: int) -> Vector2: return Vector2(x0 + (s % (w * 2) + .5) * F, z0 + (s / (w * 2) + .5) * F) # the middle of a cell of the nets, which are 250 m
func _fcell(q: Vector2) -> int: return floori((q.y - z0) / F) * w * 2 + floori((q.x - x0) / F)
func _snap(q: Vector2, r: int) -> Vector2i: # the nearest cell of deep sea, (-1, -1) when there is none
	var a := Vector2i(floori((q.x - x0) / C), floori((q.y - z0) / C)); var b := Vector2i(-1, -1); var bd := 1e18
	for i in range(maxi(0, a.x - r), mini(w, a.x + r + 1)): for j in range(maxi(0, a.y - r), mini(h, a.y + r + 1)):
		if cells[j * w + i] == 1: var d := _mid(Vector2i(i, j)).distance_squared_to(q); if d < bd: bd = d; b = Vector2i(i, j)
	return b
func sea(a: Vector2, b: Vector2, k := 0, top := 0.0) -> PackedFloat64Array: # the shortest way around coasts and islands, for a carrier with k = 1. Ends at b, or at the deep water nearest to it. top: height of the ground over which it can still float, 0 = as usual
	var out := PackedFloat64Array(); var p := _off(a, k, top); var q := _off(b, k, top); if p == Vector2.INF or q == Vector2.INF or q != b and _fcell(p) == _fcell(q): return out # already there: only the last stretch is left
	if p != a: out.append(p.x); out.append(p.y)
	if not free_way(p, q, k): for c in _around(p, q, nets[k]): out.append(c.x); out.append(c.y)
	out.append(q.x); out.append(q.y); return out
func _around(a: Vector2, b: Vector2, N: Dictionary) -> PackedVector2Array: # the corners between a and b. They are tried in the order of how long the way over them can be at best (A*)
	var P: PackedVector2Array = N.at; var n := P.size(); var way := PackedVector2Array(); var from := PackedInt32Array(); from.resize(n); from.fill(-1); var len := PackedFloat32Array(); len.resize(n); len.fill(INF); var done := PackedByteArray(); done.resize(n)
	var open := PackedVector2Array(); open.resize(n); for i in n: open[i] = Vector2(-(a.distance_to(P[i]) + P[i].distance_to(b)), i) # the best at the end; from n on: a way there is known, below: nobody has looked yet
	open.sort()
	while not open.is_empty():
		var i := int(open[-1].y); open.remove_at(open.size() - 1); var c := i % n; if done[c]: continue
		if i < n: # straight from the start
			var d := a.distance_to(P[c]); if d >= len[c] or not free_way(a, P[c], N.k): continue
			len[c] = d; from[c] = -1
		done[c] = 1; var o := P[c]
		if free_way(o, b, N.k): # nothing left can be shorter
			while c >= 0: way.append(P[c]); c = from[c]
			way.reverse(); return way
		var l := len[c]; var to: PackedByteArray = N.to
		for e in range(N.first[c], N.first[c + 1]):
			var j := to.decode_u16(e * 2); if done[j]: continue
			var d := l + o.distance_to(P[j]); if d < len[j]: len[j] = d; from[j] = c; var x := Vector2(-(d + P[j].distance_to(b)), j + n); open.insert(open.bsearch(x), x)
	return way
func free_way(a: Vector2, b: Vector2, k := 0) -> bool: # deep water all the way? Long steps where the coast is far. The same as in tools/sea_ways.mjs
	var R: PackedByteArray = nets[k].room; var l := a.distance_to(b); var s := 0.0; var dx := (b.x - a.x) / maxf(l, .001); var dz := (b.y - a.y) / maxf(l, .001); var ax := a.x - x0; var az := a.y - z0
	while true:
		var x := ax + dx * s; var z := az + dz * s; if x < 0 or z < 0 or x >= w * C or z >= h * C: return false
		var d := R[int(z / F) * w * 2 + int(x / F)]; if d == 0: return false
		if s >= l: return true
		s = minf(l, s + maxf(100.0, (d - 1) * F))
	return false
func room(q: Vector2, k := 0) -> int: # cells to the nearest shallow place, 0 = too shallow here
	return nets[k].room[_fcell(q)] if q.x >= x0 and q.y >= z0 and q.x < x0 + w * C and q.y < z0 + h * C else 0
func _off(q: Vector2, k: int, top := 0.0) -> Vector2: # q itself in deep water, else the nearest deep water, if possible with an open way there
	if room(q, k) > 0: return q
	var R: PackedByteArray = nets[k].room; var a := Vector2i(floori((q.x - x0) / F), floori((q.y - z0) / F)); if top == 0: top = -9.2 if k else -5.5
	for r in [28, 120]:
		var L := PackedVector2Array()
		for j in range(maxi(0, a.y - r), mini(h * 2, a.y + r + 1)): for i in range(maxi(0, a.x - r), mini(w * 2, a.x + r + 1)): if R[j * w * 2 + i]: L.append(Vector2(_fine(j * w * 2 + i).distance_squared_to(q), j * w * 2 + i))
		if L.is_empty(): continue
		L.sort()
		for i in mini(L.size(), 80): var m := _fine(int(L[i].y)); if _deep_line(q, m, top): return m
		return _fine(int(L[0].y))
	return Vector2.INF
func _deep_line(a: Vector2, b: Vector2, top: float) -> bool: # a short stretch in shallow water: the ground is lower than top everywhere
	var n := ceili(a.distance_to(b) / 50); for i in range(0, n + 1): var q := a.lerp(b, float(i) / maxi(1, n)); if Map.height(q.x, q.y) > top: return false
	return true
func anchor(u: Ent, q: Vector2) -> Vector2: # the place nearest to q where a destroyer or carrier can go
	var k := int(u.type == "cv"); if room(q, k) > 0: return q
	var m := _off(q, k); if m != Vector2.INF: return q if Map.height(q.x, q.y) < -8 and _deep_line(q, m, -9.2 if k else -5.5) and (k == 0 or g.ops.deep(Map.local(q.x, q.y))) else m
	var bd := 1e18; for s in Map.meta.SEA: var c := Vector2(s[0], s[1]); var e := c.distance_squared_to(q); if e < bd and room(c, k) > 0: bd = e; m = c # a click far inland
	return m if m != Vector2.INF else wd(u.pos)
func turn(u: Ent, des: float) -> float: # around shallows close ahead, first on one side, then on the other. Nothing free: straight on
	for k in 9: var a := des + ((k + 1) / 2) * .35 * (u.side if k % 2 else -u.side); var p := u.pos + Vector3(sin(a), 0, cos(a)) * 160; if Map.gh(p) < -6 and Map.in_bounds(p): return a
	return des
func _along(k: int, i: int, j: int) -> PackedFloat64Array: # down or up the river
	var out := PackedFloat64Array(); var s := 1 if j >= i else -1; var a := i
	while a != j: a += s; var q := riv_pt(k, a); out.append(q.x); out.append(q.y)
	return out
func route(u: Ent, b: Vector2) -> PackedFloat64Array:
	var a := wd(u.pos); if not boat(u): return sea(a, b, int(u.type == "cv")) if a.distance_to(b) > 700 else PackedFloat64Array()
	var A := on_river(u); var B := [] if cell(b.x, b.y) == 1 or Map.river(b.x, b.y) == Map.NONE else riv_at(b, 900.0)
	if not A.is_empty() and not B.is_empty() and A[0] == B[0]: return _along(A[0], A[1], B[1])
	var out := PackedFloat64Array()
	if not A.is_empty(): var e := riv_n(A[0]) - 1; out.append_array(_along(A[0], A[1], e)); a = riv_pt(A[0], e)
	var to := riv_pt(B[0], riv_n(B[0]) - 1) if not B.is_empty() else b
	var d := a.distance_to(to); if d > 700 and (d > 4000 or not _deep_line(a, to, -u.d.draft - .1)): out.append_array(sea(a, to, 0, -u.d.draft - .1))
	if not B.is_empty(): out.append_array(_along(B[0], riv_n(B[0]) - 1, B[1]))
	return out
func next(u: Ent) -> Vector3: # where to steer now
	if not u.routed: u.routed = true; u.pi = 0; u.path = route(u, wd(u.goal))
	var riv := boat(u) and Map.river(u.pos.x + Map.ox, u.pos.z + Map.oz) > Map.NONE; var near := 45.0 if riv else 120.0; var me := wd(u.pos); var k := int(u.type == "cv")
	while u.pi < u.path.size():
		var q := Vector2(u.path[u.pi], u.path[u.pi + 1]); var d := q.distance_to(me); var end := u.pi + 2 >= u.path.size()
		if d > near: # not there yet. A ship turns a little earlier when nothing is in the way, and never goes back for a corner it has passed
			if riv or d > (900.0 if k else 400.0): return Map.local(q.x, q.y)
			var to := wd(u.goal) if end else Vector2(u.path[u.pi + 2], u.path[u.pi + 3]); var past := u.pi > 0 and (me - q).dot(q - Vector2(u.path[u.pi - 2], u.path[u.pi - 1])) > 0
			if not past and (end or not free_way(me, to, k)): return Map.local(q.x, q.y)
		u.pi += 2
	return u.goal
func fit(u: Ent, q: Vector2) -> Vector2: # the place nearest to q that this boat can sail to
	var A := on_river(u)
	if not A.is_empty() and (not mouth(A[0]) or cell(q.x, q.y) != 1):
		var b := A[1] as int; var bd := 1e18; for i in riv_n(A[0]): var d := riv_pt(A[0], i).distance_squared_to(q); if d < bd: bd = d; b = i
		if sqrt(bd) < 6000 or not mouth(A[0]): return riv_pt(A[0], b)
	if cell(q.x, q.y) == 1: return q
	if A.is_empty() or mouth(A[0]):
		var R := riv_at(q, 1500.0); if not lander(u) and not R.is_empty() and mouth(R[0]): return riv_pt(R[0], R[1])
		if lander(u) and Map.height(q.x, q.y) > .3 or depth(q.x, q.y) > 0: var s := shore(u, q); if s != Vector2.INF: return s
	var c := _snap(q, 60); return _mid(c) if c.x >= 0 else wd(u.pos)
func shore(u: Ent, q: Vector2) -> Vector2: # the water at the beach nearest to q, with an open way to the deep sea
	for r in range(0, 6000, 50):
		for k in maxi(1, mini(48, r / 25)):
			var a: float = TAU * k / maxi(1, mini(48, r / 25)); var p := q + Vector2(sin(a), cos(a)) * r; var dp := depth(p.x, p.y); if dp < u.d.draft + .2 or dp > 4 or Map.river(p.x, p.y) > Map.NONE: continue
			var s := _snap(p, 7); if s.x < 0: continue
			var to := _mid(s); var n := ceili(p.distance_to(to) / 40); var ok := true
			for i in range(1, n + 1): var c := p.lerp(to, float(i) / n); if depth(c.x, c.y) < u.d.draft + .1: ok = false; break
			if ok: return p
	return Vector2.INF

# ---------------- sailing ----------------
func move(u: Ent, dt: float) -> void: # instead of ship_move
	var f := Vector3(sin(u.yaw), 0, cos(u.yaw)); var n: Vector3 = u.pos + f * u.speed * dt; var stuck := not floats(u, u.pos)
	if (stuck or floats(u, n) and floats(u, n + f * u.r * .45 * signf(u.speed))) and Map.in_bounds(n) and not g.col.ship(u, n, f, u.r / 28.0): u.pos.x = n.x; u.pos.z = n.z
	else: u.speed *= .3
	var y := level(u.pos); u.vel = f * u.speed; u.pos.y = y if absf(y - u.pos.y) > 3 else move_toward(u.pos.y, y, dt * 1.5)
func sail(u: Ent, dt: float) -> void: # the AI at the helm
	if u.ord.get("esc") != null: g.cvy.near(u, dt)
	if u.goal == Vector3.INF: g.pick_goal(u)
	if u.tgt and u.tgt.alive: g.aim_at(u, u.tgt.center())
	else: u.aim_yaw = u.yaw; u.aim_pitch = 0
	var ram: Ent = u.ord.tgt if not u.ord.is_empty() and u.ord.tgt != null else u.tgt if u.d.has("ram") and (u.ord.is_empty() or u.tgt != null and u.tgt.pos.distance_to(u.goal) < 2500) else null # on hold only what comes close
	if u.d.has("ram") and ram != null and ram.alive: # straight at it once it is close
		var d := Vector2(ram.pos.x - u.pos.x, ram.pos.z - u.pos.z).length(); u.goal = ram.pos + ram.vel * clampf(d / 25, 0, 20); u.gt = 30; u.wt -= dt
		if d < 1200: u.path = PackedFloat64Array(); u.pi = 0; u.routed = true
		elif u.wt <= 0: u.wt = 15; u.routed = false
	var end := Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length(); var q := next(u); var last := u.pi >= u.path.size()
	var stay: bool = last and end < (25.0 if lander(u) else 60.0) and not (u.d.has("ram") and ram != null)
	if stay and u.ord.is_empty() and not lander(u) and (not g.hq.led(u.team) or g.autonomy(u.team) == 2): u.wt += dt; if u.wt > 20: u.wt = 0; g.pick_goal(u)
	var des := atan2(q.x - u.pos.x, q.z - u.pos.z); var look := maxf(30, u.r * 3)
	if not (last and lander(u) and end < 150): for k in 9: # around shallows, first on one side, then on the other
		var a := des + ((k + 1) / 2) * .35 * (u.side if k % 2 else -u.side); var p := u.pos + Vector3(sin(a), 0, cos(a)) * look; if floats(u, p) and Map.in_bounds(p): des = a; break
	var df := angle_difference(u.yaw, des); u.yaw += clampf(df, -u.d.turn * dt, u.d.turn * dt)
	var sp: float = 0.0 if stay else u.d.spd * (.35 if absf(df) > .9 else 1.0) * (clampf(end / 90, .2, 1) if last and not u.d.has("ram") else 1.0)
	u.speed += (sp - u.speed) * minf(1, dt * .5); move(u, dt); u.stuck += dt
	if u.stuck > 8:
		if not stay and u.pos.distance_to(u.last) < 12: u.side = -u.side; u.routed = false; u.speed = -4
		u.last = u.pos; u.stuck = 0
func helm(u: Ent, dt: float, stop: bool) -> void: # the player's autopilot, for destroyers and carriers too
	if u.type == "cv": g.ops.sail(u, dt); return
	var q := next(u); var des := atan2(q.x - u.pos.x, q.z - u.pos.z)
	if not boat(u): des = turn(u, des)
	else: for k in 9: var a := des + ((k + 1) / 2) * .35 * (u.side if k % 2 else -u.side); var p := u.pos + Vector3(sin(a), 0, cos(a)) * maxf(30, u.r * 3); if floats(u, p) and Map.in_bounds(p): des = a; break
	var df := angle_difference(u.yaw, des); u.yaw += clampf(df, -u.d.turn * dt, u.d.turn * dt); var end := Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length()
	u.speed += ((0.0 if stop else u.d.spd * (.35 if absf(df) > .9 else 1.0) * clampf(end / 90, .25, 1)) - u.speed) * minf(1, dt * .4); g.ship_move(u, dt); u.stuck += dt
	if u.stuck > 8: if not stop and u.pos.distance_to(u.last) < 12: u.side = -u.side
	if u.stuck > 8: u.last = u.pos; u.stuck = 0
func goal(u: Ent) -> void: # what a boat without orders does
	var hp: Ent = g.near_st(u.team, "port", u.pos)
	if lander(u):
		if u.cargo.is_empty() or u.rtb: u.goal = hp.ship_pt if hp != null and hp.ship_pt != Vector3.INF else u.pos; return
		var P := target(u); if P.is_empty(): u.goal = u.pos; return
		u.goal_p = P; var s := shore(u, Vector2(P.x, P.z)); u.goal = Map.local(s.x, s.y) if s != Vector2.INF else u.pos; return
	if u.rtb and hp != null and hp.ship_pt != Vector3.INF and on_river(u).is_empty(): u.goal = hp.ship_pt; return
	if u.d.has("ram"):
		var v := prey(u); u.tgt = v; if v != null: u.goal = v.pos; return
		if hp != null and hp.ship_pt != Vector3.INF: # waits near the port
			for i in 20: var p := hp.ship_pt + Vector3(randf_range(-2500, 2500), 0, randf_range(-2500, 2500)); var q := wd(p); if cell(q.x, q.y) == 1: u.goal = p; return
		u.goal = u.pos; return
	var A := on_river(u); var b := wd(u.pos); var bd := 1e18
	if not A.is_empty(): # up and down the river, more often towards flags the enemy has or attacks
		for i in 8:
			var k := clampi(A[1] + roundi(randf_range(-1, 1) * 160), 0, riv_n(A[0]) - 1); var q := riv_pt(A[0], k); var d: float = 9e3
			for p in g.points: if g.city.ok(p) and (p.owner != u.team or g.defend[u.team].has(p)): d = minf(d, q.distance_to(Vector2(p.x, p.z)))
			d *= randf_range(.6, 1.4); if d < bd: bd = d; b = q
	else:
		for i in 60:
			var q: Array = Map.meta.SEA[randi() % int(Map.meta.SEA_N)]; var c := Vector2(q[0], q[1]); if c.distance_to(wd(u.pos)) > 30000: continue
			var d := 40000.0; for p in g.points: if p.isl and g.city.ok(p): d = minf(d, c.distance_to(Vector2(p.x, p.z)) * (1.0 if p.owner != u.team else 1.6))
			d *= randf_range(.5, 1.5); if d < bd: bd = d; b = c
	u.goal = Map.local(b.x, b.y)
func prey(u: Ent) -> Ent: # the ship a sea drone goes for: expensive and close
	var b: Ent = null; var bd := 70000.0
	for e in g.live:
		if e.team == u.team or not e.alive or e.dom != "sea" or e.d.has("ram") or g.spotted[u.team].get(e, 0.0) < g.match_t: continue
		var q := wd(e.pos); if boat(e) and cell(q.x, q.y) != 1: continue
		var d: float = e.pos.distance_to(u.pos) * {cv = .5, ship = .7, lcu = 1.0}.get(e.type, 1.8); if d < bd: bd = d; b = e
	return b

# ---------------- landing craft ----------------
func target(u: Ent) -> Dictionary: # the island flag the AI lands at
	var b := {}; var bd := 1e18
	for p in g.points:
		if not p.isl or not g.city.ok(p) or (p.owner == u.team and not g.defend[u.team].has(p)): continue
		var d: float = wd(u.pos).distance_to(Vector2(p.x, p.z)) * randf_range(.8, 1.25); if d < bd: bd = d; b = p
	return b
func port_of(u: Ent) -> Ent: # its own port when it lies there
	var e: Ent = g.near_st(u.team, "port", u.pos, true); return e if e != null and e.ship_pt != Vector3.INF and e.ship_pt.distance_to(u.pos) < 900 else null
func fill(v: Ent) -> void: # the port sends what fits: a vehicle or two and soldiers, paid like everything else
	var K: Array = ["tank", "apc", "hmv", "aa"].filter(func(ty): return g.avail(v.team, ty, v.fac)); K.shuffle()
	for ty in K.slice(0, 2):
		if g.haul.WT[ty] > g.haul.hold(v) - g.haul.used(v) - 6 or g.tr.team_count(v.team) >= g.cap(v.team) + (2 if v.is_player else 0) or not g.tr.pay(v.team, ty, v.fac): continue
		g.haul.stow(g.make_unit(ty, v.team, v.pos, v.yaw, false, -1, v.fac), v)
	for i in mini(8, g.haul.hold(v) - g.haul.used(v)):
		if g.tr.team_count(v.team) >= g.cap(v.team) + (8 if v.is_player else 0) or not g.tr.pay(v.team, "inf", v.fac): break
		if not g.haul.stow(g.make_unit("inf", v.team, v.pos, v.yaw, false, -1, v.fac), v): break
func dry(v: Ent, taken: Array) -> Vector3: # a free place on the beach, or INF. Ahead of the ramp first
	for r in range(int(v.r) + 6, 260, 9):
		for a in [0.0, .3, -.3, .6, -.6, .95, -.95, 1.4, -1.4, 2.0, -2.0, 2.7, -2.7]:
			var y: float = v.yaw + a; var p := v.pos + Vector3(sin(y), 0, cos(y)) * r; var gr := Map.gh(p); if gr < .7 or Map.wet(p) or not g.col.room(p, 3.0): continue
			if taken.any(func(q): return q.distance_to(p) < 9) or g.live.any(func(e): return e.dom == "ground" and e.in_v == null and Vector2(e.pos.x - p.x, e.pos.z - p.z).length() < e.r + 3): continue
			p.y = gr; return p
	return Vector3.INF
func land(v: Ent, keep := false) -> int: # everybody off
	var n := 0; var taken := []; var go = {} if v.ord.is_empty() or v.ord.tgt != null else g.tr.order_at(v.ord.x, v.ord.z)
	for u in v.cargo.duplicate():
		if keep and u.is_player: continue
		var p := dry(v, taken); if p == Vector3.INF: break
		v.cargo.erase(u); u.in_v = null; u.pos = p; u.last = p; u.yaw = v.yaw; u.vy = 0; u.speed = 0; u.vel = Vector3.ZERO; u.node.visible = true; u.goal = Vector3.INF; u.gt = 0; u.routed = false; taken.append(p); n += 1
		if not go.is_empty() and Map.height(go.x, go.z) > .4 and not u.is_player: u.ord = go.duplicate()
		g.sync(u, 0)
	return n
func call_up(L: Array, v: Ent) -> int: # these units are to board that landing craft: they meet at the beach nearest to them
	var U: Array = L.filter(func(u): return u != v and u.dom == "ground" and g.haul.can_ride(u)); if U.is_empty(): return 0
	U.sort_custom(func(a, b): return g.haul.weight(a) > g.haul.weight(b)); var c := Vector2.ZERO; for u in U: c += wd(u.pos) / U.size()
	var s := shore(v, c); if s == Vector2.INF: return -1
	var room: int = g.haul.hold(v) - g.haul.used(v); var W := []; var to := s
	for r in range(0, 400, 10): # the dry side of the beach
		for k in 16: var q := s + Vector2(sin(k * TAU / 16), cos(k * TAU / 16)) * r; if Map.height(q.x, q.y) > .8: to = q; break
		if to != s: break
	for u in U:
		var n: int = g.haul.weight(u); if n > room: continue
		room -= n; g.haul.leave_out(u); u.rtb = false; u.ord = g.tr.order_at(to.x, to.y); u.ord.board = v; g.pick_goal(u); W.append(u)
	if W.is_empty(): return 0
	v.ord = g.tr.order_at(s.x, s.y); v.rtb = false; v.job = {wait = W, t = 0.0}; g.pick_goal(v); return W.size()
func _craft(v: Ent, dt: float) -> void: # every quarter of a second
	if v.job.has("wait"):
		v.job.t += dt; v.job.wait = v.job.wait.filter(func(u): return u.alive and u.in_v == null and u.ord.get("board") == v)
		for u in v.job.wait: if u.pos.distance_to(v.pos) < NEAR + v.r: g.haul.stow(u, v)
		if v.job.wait.is_empty() or v.job.t > 900 or (not v.ord.is_empty() and v.ord.tgt != null):
			v.job = {}; if g.hq.here(v.team): g.hq.msg(v.team, "%s loaded: %s · right-click a beach to land there" % [v.d.n, g.haul.what(v.cargo)] if not v.cargo.is_empty() else "%s: nobody came on board" % v.d.n)
		return
	if v.is_player: return
	var there := v.goal != Vector3.INF and Vector2(v.goal.x - v.pos.x, v.goal.z - v.pos.z).length() < 70 and absf(v.speed) < 3
	if not v.cargo.is_empty() and not v.rtb:
		var beach: bool = Map.height(v.ord.x, v.ord.z) > .3 if not v.ord.is_empty() else not v.goal_p.is_empty()
		if there and beach:
			var P := v.goal_p; var L := v.cargo.duplicate(); land(v, true)
			if v.cargo.is_empty() and v.ord.is_empty(): v.goal = Vector3.INF; v.gt = 0; for u in L: if not P.is_empty(): u.goal_p = P
		return
	if v.ord.is_empty() and g.autonomy(v.team) > 0 and there and port_of(v) != null and not target(v).is_empty():
		v.rtb = false; v.wt += dt; if v.wt > LOADING: v.wt = 0; fill(v); if not v.cargo.is_empty(): g.pick_goal(v)

# ---------------- sea drones ----------------
func blow(u: Ent, hit: Ent = null) -> void: # the drone goes off
	if not u.alive: return
	var W: Dictionary = g.W[u.d.ram]; var me := u.is_player; var tx := "Nothing hit"
	u.hp = 0; var by: Ent = u
	if hit != null: g.damage(hit, W.dmg * Map.meta.DMUL[W.dt][hit.cls], by, u.pos, W); tx = ("HIT " if hit.alive else "DESTROYED ") + hit.d.n
	var r: Array = g.splash(u.pos, W, by, u.team, hit); g.bri.blast(u.pos, W, by)
	if hit == null and r[0] > 0: tx = "SPLASH HIT · %d target%s" % [r[0], "s" if r[0] > 1 else ""]
	g.fx.boom(u.pos + Vector3(0, 1, 0), 22); if me or g.hq.here(u.team): g.hq.msg(u.team, ("Sea drone: " if not me else "") + tx, Color(.62, .96, .62) if tx != "Nothing hit" else Color(1, .69, .66))
	count[u.team] += 1; if hit != null: hits[u.team] += 1
	g.kill(u, null, true)
var count := [0, 0]; var hits := [0, 0]
func _ram(u: Ent) -> void: # every step: has it run into something?
	var a: Vector3 = was.get(u, u.pos); was[u] = u.pos
	for e in g.live:
		if e.team == u.team or not e.alive or e.cls == "air" or absf(e.pos.x - u.pos.x) > 220 or absf(e.pos.z - u.pos.z) > 220: continue
		if e.dom == "sea" and (g.touches(e, a + UP, u.pos + UP, e.r) if g.hulled(e) else e.pos.distance_to(u.pos) < e.r + u.r * .6): blow(u, e); return
	var o: Ent = null if u.is_player or u.ord.is_empty() else u.ord.tgt
	if o != null and o.alive and o.dom != "sea" and Vector2(o.pos.x - u.pos.x, o.pos.z - u.pos.z).length() < o.r + 18: blow(u, null) # a bridge or a quay
func step(u: Ent, dt: float) -> bool: # from the main loop, before a unit does anything. True when it is gone
	if u.d.has("ram"): _ram(u)
	if lander(u) and u.alive and u.d.has("deck") and g.near_cam(u.pos, 2500): _show(u, dt)
	return not u.alive
func _show(u: Ent, dt: float) -> void: # the ramp, and what stands on the deck
	var D: Array = u.d.deck; var bow: Vector3 = u.pos + Vector3(sin(u.yaw), 0, cos(u.yaw)) * (u.r * 1.4 + 12); var q := wd(bow)
	u.swing = move_toward(u.swing, 1.0 if absf(u.speed) < 3 and (u.job.has("wait") or depth(q.x, q.y) < 1.6) else 0.0, dt / 4); if u.m.has("w1"): u.m.w1.rotation.x = u.swing * D[4]
	var z: float = D[1]; var k := 0; var X: Transform3D = u.node.transform; var L: Array = u.cargo.filter(func(c): return c.kin != "inf") + u.cargo.filter(func(c): return c.kin == "inf")
	for c in L:
		var p := Vector3.ZERO; var fits: bool; var men: int = maxi(2, int(D[3] / 1.2))
		if c.kin != "inf": var l: float = c.r * 1.75 + .4; z -= l; fits = z > D[0] - .6; p = Vector3(0, D[2], z + l / 2)
		else: fits = z - 1.0 - (k / men) * 1.1 > D[0]; p = Vector3((k % men - (men - 1) / 2.0) * 1.15, D[2], z - .8 - (k / men) * 1.1); k += 1
		c.node.visible = fits and not c.is_player; if fits: c.node.transform = Transform3D(X.basis, X * p)
func threat(e: Ent) -> bool: return e.dom == "drone" and e.wp.dmg > 0 or e.d.has("ram") # a drone that explodes: in the air or on the water
func radar(e: Ent) -> float: # how far away the radar of a ship finds drones, whatever their stealth
	return SEES[0] if e.d.has("ram") else 0.0 if e.dom != "drone" else SEES[1] if g.drn.small(e) else SEES[2]
func gun(u: Ent, w: Dictionary, ap: Vector3) -> Vector3: # the fire control of the player's ship: leads the enemy ship or boat closest to the crosshair
	var b: Ent = null; var ba := .035
	for e in g.live:
		if e.team == u.team or not e.alive or e.dom != "sea" or g.spotted[u.team].get(e, 0.0) < g.match_t or e.pos.distance_to(u.pos) > w.rng: continue
		var a: float = (e.center() - g.cam.position).angle_to(g.cam_dir); if a < ba: ba = a; b = e
	if b == null: return ap
	var p: Vector3 = b.center(); for i in 3: p = b.center() + b.vel * (p.distance_to(u.pos) / w.spd * 1.02)
	return p

# ---------------- the player ----------------
func hint(u: Ent) -> String: # shown when the player takes one over
	return " · steer it into a ship, or left click to set it off" if u.d.has("ram") else g.opt.t(" · {G} loads here, and lands them at a beach · {K} autopilot") if lander(u) else g.opt.t(" · {K} autopilot") if u.dom == "sea" and u.type != "cv" else ""
func trigger(u: Ent) -> void: # left button in a sea drone
	if u.d.has("ram"): blow(u, null)
func key_g(u: Ent) -> bool: # G: load and unload a landing craft, or go aboard. False when this is not about boats
	if lander(u) and u.in_v == null:
		if absf(u.speed) > 4: g.tr.say("Slow down first", true); return true
		if not u.cargo.is_empty() and port_of(u) == null:
			var s: String = g.haul.what(u.cargo); var n := land(u); g.tr.say("%s landed" % s if u.cargo.is_empty() else "%d landed, no room for the others" % n if n > 0 else "Too far from a beach: sail on until the bow touches it", n == 0); return true
		var N: Array = g.live.filter(func(e): return e != u and e.team == u.team and not e.is_player and e.dom == "ground" and g.haul.can_ride(e) and e.pos.distance_to(u.pos) < 260); N.sort_custom(func(a, b): return g.haul.weight(a) > g.haul.weight(b))
		for e in N: g.haul.stow(e, u)
		if port_of(u) != null and g.haul.used(u) < g.haul.hold(u) - 6: fill(u)
		g.tr.say(g.opt.t("On board: %s · {G} at a beach lands them") % g.haul.what(u.cargo) if not u.cargo.is_empty() else "Nobody near enough: load at your own port or a beach", u.cargo.is_empty()); return true
	if u.dom != "ground": return false
	if u.in_v != null:
		var v := u.in_v; if not lander(v): return false
		var p := dry(v, []); if p == Vector3.INF: g.tr.say("Too far from a beach to get off", true); return true
		v.cargo.erase(u); u.in_v = null; u.pos = p; u.last = p; u.yaw = v.yaw; u.speed = 0; u.vy = 0; u.node.visible = true; g.sync(u, 0); g.cam_yaw = u.yaw; g.cam_pitch = -.1; g.tr.say("Ashore"); return true
	for e in g.live: if lander(e) and e.team == u.team and e.pos.distance_to(u.pos) < e.r + 60 and g.haul.stow(u, e): g.lock_c = null; g.lock_ok = false; g.tr.say("On board %s · Q sends it to your crosshair · G gets off at a beach" % e.d.n); return true
	return false
func spawn(ty: String, tm: int, sp: Dictionary) -> Array: # [place, heading] of a new boat, [] where there is no water for it
	var ref := Map.local(sp.x, sp.z) if not sp.is_empty() else Vector3.ZERO; var d: Dictionary = g.udef(tm, ty); var p: Ent = g.near_st(tm, "port", ref, true); var far := p.pos.distance_to(ref) if p != null else 1e9
	if ty == "rboat" and not sp.is_empty() and far > 9000:
		var R := riv_at(Vector2(sp.x, sp.z), 5000.0); if R.is_empty(): return []
		for i in 40:
			var k := clampi(R[1] + randi_range(-3 - i, 3 + i), 0, riv_n(R[0]) - 2); var q := riv_pt(R[0], k); var a := riv_pt(R[0], k + 1) - q; if depth(q.x, q.y) < d.draft + .5: continue
			var c := Map.local(q.x, q.y, maxf(0, Map.river(q.x, q.y))); if g.live.any(func(e): return e.dom == "sea" and e.pos.distance_to(c) < 40): continue
			return [c, atan2(a.x, a.y)]
		return []
	if p == null or p.ship_pt == Vector3.INF: return []
	for i in 30:
		var c := p.ship_pt + Vector3(randf_range(-320, 320), 0, randf_range(-320, 320)); if Map.gh(c) > -4 or g.live.any(func(e): return e.dom == "sea" and e.pos.distance_to(c) < e.r + 45): continue
		return [Vector3(c.x, 0, c.z), p.yaw]
	return [p.ship_pt, p.yaw]
func where(tm: int, ty: String) -> Dictionary: # where the AI starts one
	if ty != "rboat": var f: Dictionary = g._front_flag(tm); return {x = f.x, z = f.z} if not f.is_empty() else {}
	var L: Array = g.points.filter(func(p): return p.owner == tm and not p.isl and not riv_at(Vector2(p.x, p.z), 5000.0).is_empty())
	if L.is_empty() or randf() < .3: var e: Ent = g.near_st(tm, "port", Vector3.ZERO, true); if e != null: var q := wd(e.pos); return {x = q.x, z = q.y}
	if L.is_empty(): return {}
	var P: Dictionary = L.pick_random(); return {kind = "flag", n = P.n, x = P.x, z = P.z}
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = .25
	for u in was.keys(): if not u.alive: was.erase(u)
	for v in g.live: if v.alive and lander(v): _craft(v, .25)
func clear() -> void: was = {}; count = [0, 0]; hits = [0, 0]
