extends RefCounted
# How planes and helicopters travel when nobody is fighting: at a steady cruising height instead of up and down with the hills, and around the air defence
# their side knows of, 1.5 km outside its reach. `Ent.direct` sends one straight there instead. As soon as a unit has a target the rules in game.gd take over.
# Cruising heights are in src/js/flight.js (`cru`). Paths are in world metres.
const MARGIN := 1500.0   # metres kept from the edge of their reach
const CLEAR := 600.0     # metres above the highest ground ahead, for planes whose cruising height is not enough
const AHEAD := 75.0      # seconds of flight for which it looks at the ground
const MEMORY := 90.0     # seconds a vehicle or ship with missiles is remembered after the last sight of it
const CHECK := 4.0       # seconds between two looks at the way
const SIDES := 12        # corners around one site
var g; var mem := [{}, {}]; var mem_t := 0.0; var busy := false # mem: what each side knows, {Ent: [x, z, reach, height, until]}; busy: one new way per step is enough
var straight := false    # the player's autopilot, key I
func clear() -> void: mem = [{}, {}]; mem_t = 0.0; busy = false; straight = false

# ---------------- height ----------------
func cruise(u: Ent) -> float: return g.bmb.height(u) if g.bmb.high(u) else u.d.fly.hi if u.d.has("fly") and u.d.fly.has("hi") else minf(u.d.fly.cru, u.d.fly.ceil * .55) if u.d.has("fly") and u.d.fly.has("cru") else float(u.d.get("alt", 3000.0))
func level(u: Ent) -> float: # metres above the sea it holds now: its cruising height, higher over high mountains, and no change for every hill
	var L := u.lane; if L.get("ht", -1.0) > g.match_t: return L.h
	var top := 0.0; var v := Vector3(u.fwd.x, 0, u.fwd.z).normalized() * maxf(60, u.speed)
	for i in 16: var q := u.pos + v * AHEAD * i / 15; top = maxf(top, Map.ghw(q))
	var want := maxf(cruise(u) if L.get("fast", 0.0) < g.match_t else maxf(cruise(u), minf(cruise(u) + HIGHER, u.d.fly.ceil * .65)), top + CLEAR); var now: float = L.get("h", want)
	if want > now or want < now - 500: now = want # up at once, down only when it is worth it
	L.h = now; L.ht = g.match_t + 1.0; return now
func useful(u: Ent) -> float: return maxf(u.d.fly.ceil * .8, g.bmb.height(u)) if u.d.has("fly") else 6000.0 # up to here it still flies well: nobody follows another plane higher than that
func with(u: Ent, y: float) -> float: return minf(y, useful(u)) # the height at which it flies with a plane at the height y
func roof(u: Ent) -> float: # how high it has a reason to be: its own height, or that of the plane it protects, follows or is after
	var y := level(u); var v = u.ord.get("esc"); if v == null and g.stk.flies(u): v = g.stk.first(u)
	if v != null and v.alive and v.dom == "jet": y = maxf(y, with(u, v.pos.y + 90))
	if u.tgt != null and u.tgt.alive and u.tgt.cls == "air": y = maxf(y, with(u, u.tgt.pos.y))
	return y
const HIGHER := 3500.0 # metres above its cruising height a fast plane flies on a long way: only in thin air it gets really fast
func dash(u: Ent, left: float) -> bool: # left: metres until it has to be slow again. Planes that are faster than sound use the afterburner on a long way, and brake in time
	var ok: bool = u.d.has("fly") and u.d.fly.has("mach") and u.d.fly.dry < 1 and left > maxf(0, u.speed * u.speed - 9e4) / 13 + (8000.0 if u.speed > 350 else 40000.0)
	if u.lane.get("slow", -1.0) > g.match_t: ok = false # its escorts are still catching up (convoy.gd)
	if ok: u.lane.fast = g.match_t + 3.0
	else: u.lane.erase("fast")
	return ok
func climb(u: Ent) -> float: return (.22 if g.fgt(u) else .12) * clampf((u.speed / u.d.minSpd - 1.3) / .4, 0, 1) # speed first: a heavy plane that climbs too steeply gets slow and stays slow
func slope(u: Ent, to: float, down := .12) -> float: # how steeply the nose goes up or down to reach a height and then stay there
	var up := climb(u)
	if u.pos.y > 4000 and up > 0 and g.bmb.high(u): up *= clampf((g.mach(u) - .6) / .15, .05, 1) # on the way to the height for bombs it keeps the speed it needs there
	var y := clampf((to - u.pos.y) / maxf(900, u.speed * 11), -down, up); if u.pos.y > 2600: return y
	var gr := 0.0; for t in [0.0, 4.0, 9.0, 15.0]: gr = maxf(gr, Map.ghw(u.pos + u.vel * t)) # low down the ground comes first, as fast as the engines can
	return maxf(y, clampf((gr + 500 - u.pos.y) * .003, 0, .3)) if u.pos.y < gr + 500 else y
func hold(u: Ent, h: Vector3) -> Vector3: # along h at cruising height
	var y := slope(u, level(u)); h.y = 0; h = h.normalized() * sqrt(1 - y * y); h.y = y; return h
func descent(u: Ent, low: float, steep := .14) -> float: return maxf(0, u.pos.y - low) / steep # metres of way it needs to get down to that height

# ---------------- the air defence a side knows ----------------
func reach(e: Ent) -> float: # how far it shoots at aircraft; soldiers are left out, nobody plans a way around them
	var r := 0.0; if e.kin == "inf" or e.cls == "air": return r
	for w in e.w: if w.lock == "air" and w.k == "missile": r = maxf(r, g.ai_range(e, w))
	return r
func update() -> void: # once a step
	busy = false; if g.match_t < mem_t: return
	mem_t = g.match_t + 1.0
	for t in 2:
		var M: Dictionary = mem[t]; var sp: Dictionary = g.spotted[t]
		for e in M.keys(): if not e.alive or e.out or M[e][4] < g.match_t: M.erase(e)
		for e in g.live:
			if e.team == t or e.cls == "air" or e.out or e.w.is_empty() or not e.alive: continue
			var std: bool = not e.unit and not e.built and not g.S.prog and e.type in ["sam", "msl"] # with full armies everybody knows that bases have them; anything bought has to be found first
			if not std and sp.get(e, 0.0) < g.match_t: continue
			var r := reach(e); if r > 0: M[e] = [e.pos.x + Map.ox, e.pos.z + Map.oz, r, e.pos.y, INF if not e.unit else g.match_t + MEMORY]
func danger(team: int, y := 0.0) -> Array: # [x, z, reach on the ground] for somebody who flies at the height y
	var L := []
	for q in mem[team].values(): var dy := maxf(0, y - q[3]); if q[2] > dy: L.append([q[0], q[1], sqrt(q[2] * q[2] - dy * dy) + MARGIN])
	return L

# ---------------- the way around it ----------------
static func near(p: Vector2, a: Vector2, b: Vector2) -> float: return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
static func cuts(P: PackedVector2Array, C: Array) -> Array: # the circles that this way goes through
	return C.filter(func(k): return range(P.size() - 1).any(func(i): return near(k[0], P[i], P[i + 1]) < k[1]))
func route(a: Vector2, b: Vector2, D: Array) -> PackedVector2Array: # the shortest way outside all circles, as far as start and end allow. Without a, with b
	var C := []
	for q in D:
		var c := Vector2(q[0], q[1]); var r: float = minf(q[2], minf(c.distance_to(a), c.distance_to(b)) * .97) # it starts or ends inside: as much of a bow as possible
		if r > 1500: C.append([c, r])
	var P := PackedVector2Array([a, b]); var use := []
	for turn in 8: # only the circles in the way count, or a map full of launchers would take long
		var X := cuts(P, C).filter(func(k): return not use.has(k)); if X.is_empty(): break
		use.append_array(X); var N := _way(a, b, use); if N.is_empty(): break
		P = N
	P.remove_at(0); return P
func _way(a: Vector2, b: Vector2, C: Array) -> PackedVector2Array: # A* over the corners around the circles
	var N := PackedVector2Array([a, b])
	for k in C:
		for i in SIDES:
			var p: Vector2 = k[0] + Vector2.from_angle(TAU * i / SIDES) * (k[1] * 1.05 + 20)
			if Map.in_bounds(Map.local(p.x, p.y)) and C.all(func(o): return p.distance_to(o[0]) >= o[1]): N.append(p)
	var n := N.size(); var cost := PackedFloat64Array(); cost.resize(n); cost.fill(INF); cost[0] = 0; var from := PackedInt32Array(); from.resize(n); from.fill(-1); var open := {0: true}; var shut := {}
	while not open.is_empty():
		var i := -1; var bs := INF
		for q in open: var s := cost[q] + N[q].distance_to(b); if s < bs: bs = s; i = q
		if i == 1: break
		open.erase(i); shut[i] = true
		for j in n:
			if shut.has(j): continue
			var c := cost[i] + N[i].distance_to(N[j]); if c >= cost[j] - 1: continue
			var free_ := true
			for k in C: if near(k[0], N[i], N[j]) < k[1]: free_ = false; break
			if free_: cost[j] = c; from[j] = i; open[j] = true
	if from[1] < 0: return PackedVector2Array()
	var P := PackedVector2Array(); var m := 1
	while m >= 0: P.insert(0, N[m]); m = from[m]
	return P
func goes(u: Ent) -> bool: return not (straight if u.is_player else u.direct) and not (u.kit == "sead" and u.dom == "jet") # planes that hunt launchers do not run away from them
func next(u: Ent, T: Vector3) -> Vector3: # where to steer now to get to T
	if not goes(u): u.lane.erase("P"); return T
	var L := u.lane; var w := Vector2(T.x + Map.ox, T.z + Map.oz); var me := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var turn := 700.0 if u.dom == "heli" else 2000.0 if not u.d.has("crew") else maxf(2000, u.speed * u.speed / 90)
	var new: bool = not L.has("P") or L.P.is_empty() or L.P[-1].distance_to(w) > 3000
	if not new and L.t < g.match_t: # still good? Launchers move, and new ones are found
		L.t = g.match_t + CHECK * randf_range(.8, 1.2); var D := danger(u.team, _high(u)); new = D.size() < L.n
		if not new: var Q := PackedVector2Array([me]); Q.append_array(L.P.slice(L.i)); new = not cuts(Q, D.map(func(q): return [Vector2(q[0], q[1]), minf(q[2] - MARGIN * .5, minf(Vector2(q[0], q[1]).distance_to(me), Vector2(q[0], q[1]).distance_to(w)) * .95)])).is_empty()
	if new and not busy: busy = true; var D := danger(u.team, _high(u)); L.P = route(me, w, D); L.i = 0; L.n = D.size(); L.t = g.match_t + CHECK
	if not L.has("P") or L.P.is_empty(): return T
	while L.i < L.P.size() - 1 and me.distance_to(L.P[L.i]) < turn: L.i += 1
	return T if L.i >= L.P.size() - 1 else Map.local(L.P[L.i].x, L.P[L.i].y)
func _high(u: Ent) -> float: return u.pos.y if u.dom == "heli" else minf(level(u), u.pos.y + 1500)
func path(u: Ent) -> PackedVector2Array: return u.lane.P.slice(u.lane.i) if u.lane.has("P") and u.lane.P.size() > 0 and u.lane.i < u.lane.P.size() else PackedVector2Array() # for the maps
func turn_direct(L: Array) -> void: # the button of the commander
	var A := L.filter(func(u): return u.dom in ["jet", "heli"]); if A.is_empty(): g.hud.msg("Select planes or helicopters first"); return
	var on: bool = not A.all(func(u): return u.direct)
	for u in A: u.direct = on; u.lane.erase("P")
	g.hud.msg("%d aircraft: %s" % [A.size(), "straight to the target, also past enemy missiles" if on else "around the air defence you know of, 1.5 km outside its reach"])
