extends RefCounted
# Bridges over the rivers (Map.br) and the supplies that cross them. A flag only brings supplies while trucks can reach it from a base of its owner: a detour costs a part,
# no way at all costs everything. Bombs, missiles and shells of both sides break bridges, engineers rebuild them. Vehicles can cross a river without a bridge, but very slowly.
const FIX := 420.0      # seconds to rebuild a bridge
const QUIET := 45.0     # seconds without a hit before the engineers start
const DETOUR := 20000.0 # metres of detour that cost a flag all its supplies
const NEAR := 7000.0    # from here on a bridge is drawn
const TOUGH := 3200.0   # strength of a short one: two heavy bombs
const RED := Color(1, .66, .6); const GREEN := Color(.62, .96, .62)
var g; var nodes := {}; var t := 0.0; var mat: StandardMaterial3D; var proxies := {}; var share := {}; var feed := [{}, {}]; var base := [{}, {}]; var jobs: Array = []; var sig := ""; var told := {}; var hint := 0.0; var full := true; var sure := false # sure: it is worked out whose bridges they are, some steps after the start or after loading
func wipe() -> void: # nothing here may point to a bridge or road any more: they get new numbers
	for k in nodes: if is_instance_valid(nodes[k]): nodes[k].queue_free()
	for k in proxies: proxies[k].alive = false; proxies[k].release()
	nodes = {}; proxies = {}; roads = {}; legs = {}; _now = [[], []]; share = {}; feed = [{}, {}]; base = [{}, {}]; jobs = []; sig = ""; told = {}; hint = 0.0; full = true; sure = false; t = 1.0
func clear() -> void:
	wipe()
	for B in Map.br: B.up = true; B.hp = most(B); B.quiet = 1e9; B.fix = 0.0; Map.re[B.e].gap = 0; Map.stands(B)
	Map.rcache.clear(); posts = []; _posts()
func most(B: Dictionary) -> float: return TOUGH + minf(2400, B.L * 6)
func river_name(B: Dictionary) -> String: return Map.riv[B.r].n
func name_of(B: Dictionary) -> String: return "Bridge over the " + river_name(B) if river_name(B) != "" else "River bridge"
func mid(B: Dictionary) -> Vector2: return (B.a + B.b) / 2
func where(B: Dictionary) -> Vector3: var m := mid(B); return Map.local(m.x, m.y, Map.deck_y(B, B.L / 2))
const TWIN := 60.0 # metres: bridges this close are the two carriageways of one road, one place for defences
var posts := [] # one per bridge, like a flag where defences can stand: {n, x, z, owner, ids: its bridges, also: names of the others in old saved games}. It belongs to the side that holds the flag next to it
func held(tm: int) -> Array: return posts.filter(func(P): return P.owner == tm)
func post(n: String):
	for P in posts: if P.n == n or P.also.has(n): return P
	return null
func _posts() -> void:
	var seen := {}
	for B in Map.br:
		var m := mid(B); var n := "River"; var bd := 1e18
		for p in g.points: var d := Vector2(p.x - m.x, p.z - m.y).length(); if d < bd: bd = d; n = p.n
		seen[n] = seen.get(n, 0) + 1; var s := "%s bridge%s" % [n, " %d" % seen[n] if seen[n] > 1 else ""]; var T := posts.filter(func(P): return Vector2(P.x - m.x, P.z - m.y).length() < TWIN) # the numbers stay as they were, saved games know them
		if T.is_empty(): posts.append({n = s, x = m.x, z = m.y, owner = -1, id = B.id, ids = [B.id], also = []})
		else: T[0].ids.append(B.id); T[0].also.append(s)
const HELD := 15000.0 # a bridge this close to a flag belongs to the side that holds the flag (owner, 2026-12-27)
func flag(P: Dictionary) -> Dictionary: # the flag whose bridge this is, {} when none is near
	var b := {}; var bd := HELD
	for p in g.points: if g.city.ok(p) or p.owner >= 0: var d := Vector2(p.x - P.x, p.z - P.z).length(); if d < bd: bd = d; b = p
	return b
func _owners() -> void: # the flag next to it decides; a bridge far from all flags belongs to the side whose supplies cross it
	for P in posts:
		var o: int = P.owner; _owner(P); if o >= 0 and P.owner >= 0 and P.owner != o: g.evt.note("land", "%s now belongs to %s" % [P.n, ["Blue", "Red"][P.owner]], Vector2(P.x, P.z), P.owner)
func _owner(P: Dictionary) -> void:
	var f := flag(P)
	if not f.is_empty() and f.owner >= 0: P.owner = f.owner; P.by = true; return
	if P.get("by", false) and not f.is_empty(): return # the flag is being fought over: nothing changes until somebody holds it again
	var a: bool = P.ids.any(func(i): return feed[0].has(i)); var b: bool = P.ids.any(func(i): return feed[1].has(i))
	if a != b: P.owner = 0 if a else 1
	elif a: var F = g._near_flag(P.x, P.z, func(q): return q.owner >= 0)[0]; P.owner = F.owner if F != null else -1
func place(B: Dictionary) -> String: # "near Surin"
	var m := mid(B); var n := ""; var bd := 40000.0
	for p in g.points: var d := Vector2(p.x - m.x, p.z - m.y).length(); if d < bd: bd = d; n = p.n
	return " near " + n if n != "" else ""

# ---------------- crossing ----------------
func wade(u: Ent) -> float: # how fast a unit on the ground gets on: 1 = as usual
	var x: float = u.pos.x + Map.ox; var z: float = u.pos.z + Map.oz; var y := Map.river(x, z)
	if y == Map.NONE or y - Map.height(x, z) < .9 or Map.deck(u.pos) > Map.NONE: return 1.0
	if u.is_player and hint < g.match_t: hint = g.match_t + 40; g.hud.msg("Crossing a river without a bridge is very slow")
	return .35 if u.kin == "inf" else clampf(1.3 / maxf(.1, absf(u.speed)), .1, 1.0)

# ---------------- finding a way ----------------
# Map.route() only knows roads. Everything next to them is planned here: straight on where the ground is dry, over standing bridges where a river lies in between.
const FORD := {wheels = 10000.0, feet = 2500.0} # metres of detour that are better than crossing a river without a bridge
const RAMP := 25.0      # a driver lines up this far in front of a bridge
const SHORT := 4000.0    # so close a road is only taken when it is no great detour
const WIDEST := 600000.0 # metres of ground looked at for one way, so that a long one does not stop the game
var legs := {}; var deep := {}; var looked := 0.0 # legs between two bridges, they never change; whether a stretch of river has to be forded
func lead(u: Ent) -> void: # finds the way to u.goal
	var a := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var b := Vector2(u.goal.x + Map.ox, u.goal.z + Map.oz); var foot := u.kin == "inf"
	var q := way(a, b, u.off or (foot and a.distance_to(b) <= 2000), foot, g.city.ban(u.team)); u.routed = true; u.pi = 0; u.path = q[0]; u.hard = q[1]
func way(a: Vector2, b: Vector2, off: bool, foot := false, ban := 0) -> Array: return g.lan.through(a, b, _way(a, b, off, foot, ban)) # around the buildings of bases as well
func _way(a: Vector2, b: Vector2, off: bool, foot := false, ban := 0) -> Array: # [x, z, x, z ..., for each point: 1 = the stretch that leads there is a road or a bridge]. Nothing: straight on. off: across country
	var ford: float = FORD.feet if foot else FORD.wheels; var X := []
	if off: X = across(a, b, ford, ban); if X[1] == 0: return X[2]
	var R := Map.route(a.x, a.y, b.x, b.y, ban)
	if R.is_empty(): return X[2] if off else across(a, b, ford, ban)[2]
	if not plain: R = _back(join(b, _back(join(a, R, foot, ban)), foot, ban)) # onto the road and off it again at a slant
	var n := R.size(); var r0 := Vector2(R[0], R[1]); var r1 := Vector2(R[n - 2], R[n - 1]); var A := across(a, r0, ford, ban); var B := across(r1, b, ford, ban)
	if off or a.distance_to(b) < SHORT or A[1] > 0 or B[1] > 0 or not A[2][0].is_empty() or not B[2][0].is_empty(): # is the road worth the trouble of getting to it?
		var c: float = A[0] + B[0]; for i in range(2, n, 2): c += Vector2(R[i] - R[i - 2], R[i + 1] - R[i - 1]).length()
		if not off: X = across(a, b, ford, ban)
		if X[0] < c * (1.0 if off else .8): return X[2]
	var H := PackedByteArray(); H.resize(n / 2); H.fill(1); H[0] = 0
	return [A[2][0] + R + B[2][0], A[2][1] + H + B[2][1]]
# Map.route() begins and ends at the nearest point of the road: a vehicle would drive there at a right angle and turn hard. It is quicker to head for a point further along.
const ROUGH := {wheels = 1.35, feet = 1.1} # a metre across country costs as much as this many on a road (1.25 times the speed there, and it is never quite straight). It gives a slant of about 40 degrees
const SLANT := 2.5; const STEEP := .45    # never further across country than so many times the shortest way to the road; rise per metre that is too much
var plain := false                         # for tests: as it was before
func join(a: Vector2, R: PackedFloat64Array, foot := false, ban := 0) -> PackedFloat64Array: # the same road, but from the point where somebody at a gets on it best
	var d0 := a.distance_to(Vector2(R[0], R[1])); if d0 < 25: return R
	var k: float = ROUGH.feet if foot else ROUGH.wheels; var gap := clampf(d0 / 8, 15, 150); var s := 0.0; var C := []; var p := Vector2(R[0], R[1])
	for i in range(2, R.size(), 2):
		var q := Vector2(R[i], R[i + 1]); var l := p.distance_to(q); var n := maxi(1, ceili(l / gap))
		for j in range(1, n + 1):
			var c := p.lerp(q, float(j) / n); var d := a.distance_to(c); var won := (d0 - d) * k + s + l * j / n # metres of road it saves
			if won > 5 and d < d0 * SLANT: C.append([won, c, i, j == n])
		s += l; p = q; if s > d0 * SLANT * 2: break
	C.sort_custom(func(x, y): return x[0] > y[0]); var no := []
	for c in C:
		if no.any(func(q): return q.distance_to(c[1]) < gap * 2.5): continue
		if open_way(a, c[1], ban): return (PackedFloat64Array() if c[3] else PackedFloat64Array([c[1].x, c[1].y])) + R.slice(c[2])
		no.append(c[1]); if no.size() >= 6: break
	return R
func open_way(a: Vector2, b: Vector2, ban := 0) -> bool: # dry, not steep and allowed
	if leg(a, b, ban) != Vector2.ZERO: return false
	var n := ceili(a.distance_to(b) / 40.0); var was := Map.height(a.x, a.y); var most := a.distance_to(b) / n * STEEP
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n); var y := Map.height(q.x, q.y); if absf(y - was) > most: return false
		was = y
	return true
func _back(R: PackedFloat64Array) -> PackedFloat64Array: # the other way round
	var L := PackedFloat64Array(); for i in range(R.size() - 2, -1, -2): L.append(R[i]); L.append(R[i + 1])
	return L
func _ends(B: Dictionary) -> Array: # where a driver lines up on both sides
	if not B.has("ends"):
		B.ends = []
		for q in [[B.a, -B.d], [B.b, B.d]]:
			var p: Vector2 = q[0]
			for s in [RAMP, 15.0, 7.0]: var c: Vector2 = q[0] + q[1] * s; if Map.raw(c.x, c.y) > .6 and Map.river(c.x, c.y) < Map.height(c.x, c.y) + .5: p = c; break
			B.ends.append(p)
	return B.ends
func across(a: Vector2, b: Vector2, ford: float, ban := 0) -> Array: # [what it costs in metres, rivers to ford (and seas), way as in way()]
	var D := a.distance_to(b); var none := [PackedFloat64Array(), PackedByteArray()]; looked = 0.0; var c0 := leg(a, b, ban); if c0 == Vector2.ZERO: return [D, 0, none]
	var P: Array[Vector2] = [a, b]; var id: Array[int] = [-1, -1]; var far := D * 1.6 + 10000.0 # two places per bridge
	for B in Map.br:
		if not B.up: continue
		var E := _ends(B); if a.distance_to(E[0]) + b.distance_to(E[0]) < far: P.append(E[0]); P.append(E[1]); id.append(B.id); id.append(B.id)
	var F := PackedFloat64Array(); var Q := []; var done := {}; var most := D + c0.x * ford + c0.y; var stop := most # the direct way is the one to beat
	var rest := PackedFloat64Array(); for p in P: rest.append(p.distance_to(b))
	var push := func(f: float, it: Array) -> void: var i := F.bsearch(-f); F.insert(i, -f); Q.insert(i, it) # the cheapest one is the last
	var onward := func(it: Array) -> void: # the best place after this one that nobody has looked at yet
		var N: PackedVector2Array = it[5]; while it[6] < N.size() and done.has(int(N[it[6]].y)): it[6] += 1
		if it[6] < N.size() and N[it[6]].x < stop: var m := int(N[it[6]].y); push.call(N[it[6]].x, [it[0] + P[it[1]].distance_to(P[m]), m, it, false, it[4], null, 0]); it[6] += 1
	push.call(D, [0.0, 0, null, true, 0, null, 0]) # [cost up to here, place, item before it, sure, rivers forded, places after it, how many of them are done]
	while not Q.is_empty():
		var f: float = -F[-1]; var it: Array = Q.pop_back(); F.resize(F.size() - 1); var n: int = it[1]; if f > stop: break
		var sure: bool = it[3]; if not sure: onward.call(it[2])
		if done.has(n): continue
		if not sure: # so far only a straight line: look at the ground now
			var c := _between(P, id, it[2][1], n, ban); it[3] = true; if looked > WIDEST: break
			if c != Vector2.ZERO: it[0] += c.x * ford + c.y; it[4] += int(c.x) + (1000 if c.y >= 1e6 else 0); push.call(it[0] + rest[n], it); continue
		done[n] = 1
		if n == 1: return [it[0], it[4], _line(P, id, it)]
		if n > 1: var m := n ^ 1; if not done.has(m): var g1: float = it[0] + P[n].distance_to(P[m]); push.call(g1 + rest[m], [g1, m, it, true, it[4], null, 0])
		var c0_: Vector2 = P[n]; var g0: float = it[0]; var N := PackedVector2Array(); for m in range(1, P.size()): var h := g0 + c0_.distance_to(P[m]) + rest[m]; if h < stop: N.append(Vector2(h, m))
		N.sort(); it[5] = N; onward.call(it)
	return [most, int(c0.x) + (1000 if c0.y >= 1e6 else 0), none]
func _between(P: Array[Vector2], id: Array[int], i: int, j: int, ban: int) -> Vector2:
	if i < 2 or j < 2 or ban > 0: return leg(P[i], P[j], ban)
	var x := id[i] * 2 + (i & 1); var y := id[j] * 2 + (j & 1); var k := mini(x, y) * 8192 + maxi(x, y)
	if not legs.has(k): legs[k] = leg(P[i], P[j])
	return legs[k]
func _line(P: Array[Vector2], id: Array[int], it: Array) -> Array:
	var L := PackedFloat64Array(); var H := PackedByteArray(); var N := []; var at = it; while at != null: N.push_front(at[1]); at = at[2]
	for i in range(1, N.size() - 1):
		var n: int = N[i]; var over: bool = i > 1 and N[i - 1] == n ^ 1; var B: Dictionary = Map.br[id[n]]
		if over: for q in ([B.a, B.b] if n & 1 else [B.b, B.a]): L.append(q.x); L.append(q.y); H.append(1)
		L.append(P[n].x); L.append(P[n].y); H.append(1 if over else 0)
	return [L, H]
func leg(a: Vector2, b: Vector2, ban := 0) -> Vector2: # straight from a to b: rivers to ford, and metres to add for water and for land it must not enter
	var D := a.distance_to(b); if D < 1: return Vector2.ZERO
	looked += D; if Map.cpp: return Map.nat.leg(a, b, ban)
	var n := ceili(D / 100.0); var sea := 0; var worst := 0; var bad := 0; var hit := {}; var step := D / n
	for i in n + 1:
		var q := a.lerp(b, float(i) / n); if Map.raw(q.x, q.y) < .6 and Map.river(q.x, q.y) == Map.NONE: sea += 1; worst = maxi(worst, sea)
		else: sea = 0
		if ban > 0 and i % 5 == 0 and Map.cell(q.x, q.y) & 7 == ban: bad += 1
	var R: float = Map.RC; var x := floori(a.x / R); var z := floori(a.y / R); var ex := floori(b.x / R); var ez := floori(b.y / R); var d := b - a; var sx := 1 if d.x > 0 else -1; var sz := 1 if d.y > 0 else -1 # every 500 m cell the line touches
	var tx := ((x + (1 if sx > 0 else 0)) * R - a.x) / d.x if absf(d.x) > 1e-6 else 1e18; var tz := ((z + (1 if sz > 0 else 0)) * R - a.y) / d.y if absf(d.y) > 1e-6 else 1e18; var ax := R / maxf(1e-9, absf(d.x)); var az := R / maxf(1e-9, absf(d.y))
	for guard in 4000:
		var i := Map._vc(x * R + 1, z * R + 1)
		if i >= 0 and Map.vmask[i] & 1:
			var l: PackedInt32Array = Map.vhash[Vector2i(x, z)]
			for o in range(0, l.size(), 2):
				var k := Vector2i(l[o], l[o + 1]); if hit.has(k): continue
				var p: PackedFloat64Array = Map.riv[k.x].p; var s := k.y * 4; if Geometry2D.segment_intersects_segment(a, b, Vector2(p[s], p[s + 1]), Vector2(p[s + 4], p[s + 5])) != null and _deep(k, p, s): hit[k] = 1
		if x == ex and z == ez: break
		if tx < tz: x += sx; tx += ax
		else: z += sz; tz += az
	return Vector2(hit.size(), (1e6 if worst * step > 250 else 0.0) + bad * 5 * step * 12)
func _deep(k: Vector2i, p: PackedFloat64Array, s: int) -> bool: # a brook is no obstacle
	if not deep.has(k): var x := (p[s] + p[s + 4]) / 2; var z := (p[s + 1] + p[s + 5]) / 2; deep[k] = (p[s + 3] + p[s + 7]) / 2 - Map.height(x, z) >= .9
	return deep[k]

# ---------------- hits ----------------
func _box(B: Dictionary, o: Vector3, d: Vector3, mx: float) -> float: # how far along the ray the bridge is hit, -1 = not at all
	var a := Map.local(B.a.x, B.a.y, B.ya); var f := Vector3(B.d.x, (B.yb - B.ya) / B.L, B.d.y); var q := o - a; var s := Vector3(-B.d.y, 0, B.d.x)
	var O := Vector3(q.x * B.d.x + q.z * B.d.y, 0, q.dot(s)); var V := Vector3(d.x * B.d.x + d.z * B.d.y, 0, d.dot(s)); O.y = q.y - O.x * f.y; V.y = d.y - V.x * f.y
	var top: float = .25 + minf(3.0, B.L * .012) * .8; var lo := Vector3(0, -1.6, -B.w - .8); var hi := Vector3(B.L, top + .4, B.w + .8); var t0 := 0.0; var t1 := mx
	for i in 3:
		if absf(V[i]) < 1e-6:
			if O[i] < lo[i] or O[i] > hi[i]: return -1.0
			continue
		var p := (lo[i] - O[i]) / V[i]; var r := (hi[i] - O[i]) / V[i]; t0 = maxf(t0, minf(p, r)); t1 = minf(t1, maxf(p, r))
	return t0 if t0 <= t1 else -1.0
func ray(o: Vector3, d: Vector3, mx: float) -> float: # the crosshair stops at bridges
	for k in nodes: var B: Dictionary = Map.br[k]; if B.up: var h := _box(B, o, d, mx); if h >= 0 and h < mx: mx = h
	return mx
func shot(a: Vector3, b: Vector3) -> Dictionary: # {b = bridge, at = place} when something flying from a to b runs into one
	if Map.cpp and not Map.nat.by_bridge(b): return {}
	var i := Map._vc(b.x + Map.ox, b.z + Map.oz); if i < 0 or Map.vmask[i] & 2 == 0: return {}
	for k in Map.bhash[Vector2i(floori((b.x + Map.ox) / 500.0), floori((b.z + Map.oz) / 500.0))]:
		var B: Dictionary = Map.br[k]; if not B.up or b.y > maxf(B.ya, B.yb) + 60: continue
		var h := _box(B, a, b - a, 1.0); if h >= 0: return {b = B, at = a.lerp(b, h)}
	return {}
func gap(B: Dictionary, p: Vector3) -> float: # metres from an explosion to the bridge
	var q = Vector2(p.x + Map.ox, p.z + Map.oz) - B.a; var s := clampf(q.dot(B.d), 0, B.L); return Vector3(maxf(0, absf(q.dot(B.d) - s)), p.y - Map.deck_y(B, s), maxf(0, absf(q.cross(B.d)) - B.w)).length()
func blast(p: Vector3, w: Dictionary, by, direct := {}) -> void: # an explosion, no matter whose
	if w.dt != "he" and w.dt != "at" or w.splash < 5: return
	var x := p.x + Map.ox; var z := p.z + Map.oz; var i := Map._vc(x, z); if i < 0 or Map.vmask[i] & 2 == 0: return
	for k in Map.bhash[Vector2i(floori(x / 500.0), floori(z / 500.0))]:
		var B: Dictionary = Map.br[k]; if not B.up: continue
		var f: float = 1.0 if not direct.is_empty() and direct.id == B.id else clampf(1 - gap(B, p) / w.splash, 0, 1) * .85
		if f > 0: hurt(B, w.dmg * Map.meta.DMUL[w.dt].struct * f, by)
func hurt(B: Dictionary, amt: float, by) -> void:
	if not B.up: return
	B.hp -= amt; B.quiet = 0.0; if by and by.is_player: g.hit_t = .12; g.rep.note = "%s at %d%%" % [name_of(B), maxi(0, 100 * B.hp / most(B))]
	if B.hp <= 0: fall(B, by)
func fall(B: Dictionary, by = null) -> void:
	for u in g.live: # whoever is on it goes down with it
		if u.unit and u.dom == "ground" and u.pos.distance_to(where(B)) < B.L: var q := Map.bridge(u.pos.x + Map.ox, u.pos.z + Map.oz); if not q.is_empty() and q.id == B.id and Map.deck(u.pos) > Map.NONE: g.damage(u, u.d.hp * .6, by)
	_down(B); var c := where(B); g.fx.boom(c, 26); for k in 3: g.fx.boom(c + Vector3(B.d.x, 0, B.d.y) * randf_range(-.3, .3) * B.L, 12, true)
	if by and by.team == 0 or feed[0].has(B.id) or g.near_cam(c, 15000): g.evt.note("land", "%s%s destroyed%s" % [name_of(B), place(B), " by " + g.evt.who(by) if by is Ent else ""], mid(B), 1 if feed[0].has(B.id) else 0)
	if by and by.is_player: g.rep.note = "bridge destroyed"; if g.tech.on() and feed[1].has(B.id): g.tech.reward(proxy(B, 1))
	if not g.demo and (by and by.team == 0 or feed[0].has(B.id) or g.near_cam(c, 15000)): g.hud.msg("%s%s destroyed" % [name_of(B), place(B)], RED if feed[0].has(B.id) and not feed[1].has(B.id) else GREEN)
	for i in 2: if proxies.has(B.id * 2 + i): proxies[B.id * 2 + i].alive = false
func _down(B: Dictionary) -> void: B.up = false; B.hp = 0.0; B.fix = FIX; Map.re[B.e].gap += 1; Map.stands(B); _changed(B)
func _changed(B: Dictionary) -> void:
	Map.rcache.clear(); if nodes.has(B.id): nodes[B.id].queue_free(); nodes.erase(B.id)
	recount(); for u in g.live: if u.unit and u.dom == "ground" and u.path.size() > 0 and u.pi < u.path.size(): u.routed = false # everybody looks for a new way
func mend(B: Dictionary) -> void:
	B.up = true; B.hp = most(B); Map.re[B.e].gap -= 1; Map.stands(B); for i in 2: proxies.erase(B.id * 2 + i)
	_changed(B)
	if not g.demo and (feed[0].has(B.id) or feed[1].has(B.id)): g.hud.msg("%s%s rebuilt" % [name_of(B), place(B)], GREEN); g.evt.note("land", "%s%s rebuilt" % [name_of(B), place(B)], mid(B), -1)
func proxy(B: Dictionary, team: int) -> Ent: # stands in for a bridge where a weapon or a pilot needs a target. team: the side it is a target of the other one for, each has its own
	var k: int = B.id * 2 + team
	if not proxies.has(k): var n := Ent.new(); n.id = -10 - B.id; n.unit = false; n.type = "bridge"; n.cls = "struct"; n.dom = "struct"; n.aux = true; n.d = {n = name_of(B), hp = most(B), cost = 8}; n.alive = B.up; n.team = team; n.r = 8.0; n.cy = 0.0; n.site = {n = place(B).strip_edges()} if place(B) != "" else {}; n.px = {}; proxies[k] = n
	var e: Ent = proxies[k]; e.hp = B.hp; e.pos = where(B); return e
func of(e: Ent) -> Dictionary:
	for k in proxies: if proxies[k] == e: return Map.br[k / 2]
	return {}
func shift() -> void: for k in proxies: proxies[k].pos = where(Map.br[k / 2]) # the origin moved
# ---------------- targets of planned attacks (plan.gd, strike.gd): any bridge that stands, everybody knows where they are ----------------
const SAVED := -3 # instead of the number of a unit: a bridge, found again by its place
func title(e: Ent) -> String: # "Bridge near Surin, Mun River": the lists cut off the end
	var B := of(e); return e.d.n if B.is_empty() or not e.site.has("n") else "Bridge " + e.site.n + (", " + river_name(B) if river_name(B) != "" else "")
func at(x: float, z: float, team: int) -> Ent: # the target for a bridge in a saved game or in an order from the other PC
	for B in Map.br: var m := mid(B); if absf(m.x - x) < 2 and absf(m.y - z) < 2: return proxy(B, team)
	return null
func pick(w: Vector2, r: float) -> Dictionary: # {b = the standing bridge nearest to a place on the map, d = metres}, {} when none is within r
	var R := {}
	for B in Map.br: if B.up: var d: float = Geometry2D.get_closest_point_to_segment(w, B.a, B.b).distance_to(w); if d < r: r = d; R = {b = B, d = d}
	return R
func pair(B: Dictionary) -> Array: # with the second carriageway of the same road: supplies stop only when both are down
	for P in posts: if P.ids.has(B.id): return P.ids.map(func(i): return Map.br[i]).filter(func(q): return q.up)
	return [B]
func serves(B: Dictionary, team: int) -> bool: return feed[team].has(B.id) or posts.any(func(P): return P.owner == team and P.ids.has(B.id)) # it belongs to this side, or its supplies cross it
func target(u: Ent) -> Array: # [cost, bridge] for bombers: one that feeds the other side
	var L := []
	for k in feed[1 - u.team]: var B: Dictionary = Map.br[k]; if B.up: var d := where(B).distance_to(u.pos); if d < 60000: L.append([d * (1.5 - .2 * mini(4, feed[1 - u.team][k])) * randf_range(.7, 1.4), k])
	if L.is_empty(): return []
	L.sort_custom(func(a, b): return a[0] < b[0]); return [L[0][0], proxy(Map.br[L[0][1]], 1 - u.team)]

# ---------------- supplies ----------------
func flow(team: int) -> float: # how many flags' worth of supplies arrive
	var s := 0.0; for p in g.points: if p.owner == team: s += share.get(p.n, 1.0)
	return s
func recount() -> void:
	jobs = []; for k in 2: if base[k].is_empty() or full: jobs.append([k, true]); base[k] = {}
	full = false; for k in 2: jobs.append([k, false])
func _sign() -> String: # changes when a base stops working or a flag changes hands
	var s := ""
	for k in 2: for S in g.sites[k]: s += "1" if source(S) else "0"
	s += " "; for p in g.points: s += str(p.owner)
	return s
func source(S: Dictionary) -> bool: return S.structs.any(func(e): return e.type in ["depot", "hq", "air", "port"] and e.alive and not e.out)
func _free(E: Dictionary, s0: float, s1: float, all: bool) -> bool: # no broken bridge on this part of a road
	if all or E.get("gap", 0) == 0: return true
	for i in E.br: var B: Dictionary = Map.br[E.br[i]]; if not B.up and B.s1 > minf(s0, s1) and B.s0 < maxf(s0, s1): return false
	return true
func _reach(team: int, all: bool) -> Array: # [metres from the nearest base to every road junction, the road that leads there]. all: as if every bridge stood
	var n: int = Map.rn.size(); var D := PackedFloat64Array(); D.resize(n); D.fill(1e18); var via := PackedInt32Array(); via.resize(n); via.fill(-1); var bk := {}; var top := 0; var from := PackedFloat64Array()
	for S in g.sites[team]:
		if not source(S): continue
		var R := Map.nearest_road(S.x, S.z, 12000); if R.is_empty(): continue
		var E: Dictionary = Map.re[R.e]
		for q in [[E.a, R.s, 0.0], [E.b, E.len - R.s, E.len]]:
			if Map.cpp and _free(E, R.s, q[2], all): from.append(q[0]); from.append(q[1]); continue
			if q[1] < D[q[0]] and _free(E, R.s, q[2], all): D[q[0]] = q[1]; var b := int(q[1] / 2000); top = maxi(top, b); if not bk.has(b): bk[b] = []
			if q[1] == D[q[0]]: bk[int(q[1] / 2000)].append(q[0])
	if Map.cpp: return Map.nat.reach(from, all)
	var i := 0
	while i <= top: # in steps of 2 km from the nearest to the farthest
		while bk.has(i) and not bk[i].is_empty():
			var a: int = bk[i].pop_back(); var d := D[a]
			if int(d / 2000) != i: continue
			for k in Map.radj[a]:
				var E: Dictionary = Map.re[k]; if not all and E.get("gap", 0) > 0: continue
				var m: int = E.b if E.a == a else E.a; var c: float = d + E.len; if c >= D[m]: continue
				D[m] = c; via[m] = k; var b := int(c / 2000); top = maxi(top, b)
				if not bk.has(b): bk[b] = []
				bk[b].append(m)
		i += 1
	return [D, via]
func _to(q: Array, R: Dictionary, all: bool) -> Array: # [metres to a place on a road, junction before it]
	if R.is_empty() or q.is_empty(): return [1e18, -1]
	var E: Dictionary = Map.re[R.e]; var a: float = q[0][E.a] + R.s if _free(E, 0, R.s, all) else 1e18; var b: float = q[0][E.b] + E.len - R.s if _free(E, R.s, E.len, all) else 1e18
	return [a, E.a] if a <= b else [b, E.b]
var roads := {} # flag: the nearest place on a road
func _shares(now: Array) -> void:
	var was := share.duplicate(); share = {}; feed = [{}, {}]
	for p in g.points:
		if p.owner < 0: continue
		if p.isl: share[p.n] = 1.0 if g.near_st(p.owner, "port", g.ppos(p), true) != null else 0.0; continue # ships bring the supplies of an island
		if not roads.has(p.n): roads[p.n] = Map.nearest_road(p.x, p.z, 6000)
		var R: Dictionary = roads[p.n]; if R.is_empty(): share[p.n] = 1.0; continue
		var t0: float = _to(base[p.owner], R, true)[0]; var w := _to(now[p.owner], R, false); share[p.n] = clampf(1 - (w[0] - t0) / DETOUR, 0, 1) if w[0] < 1e17 else 1.0 if t0 > 1e17 else 0.0
		if w[0] < 1e17: # the bridges its trucks use
			var E: Dictionary = Map.re[R.e]; var k: int = R.e; var n: int = w[1]; var F: Dictionary = feed[p.owner]
			for i in E.get("br", {}): var B: Dictionary = Map.br[E.br[i]]; if (B.s1 < R.s) == (n == E.a): F[B.id] = F.get(B.id, 0) + 1
			for guard in 3000: # back to the base
				k = now[p.owner][1][n]; if k < 0: break
				E = Map.re[k]; for i in E.get("br", {}): F[E.br[i]] = F.get(E.br[i], 0) + 1
				n = E.b if E.a == n else E.a
		if g.demo or p.owner != 0: continue
		var s: float = share[p.n]; var o: float = was.get(p.n, 1.0)
		if s < .05 and o >= .05: g.hud.msg("%s is cut off: no supplies arrive" % p.n, RED); g.evt.note("land", "%s is cut off: no supplies arrive" % p.n, Vector2(p.x, p.z), 1)
		elif s < o - .1: g.hud.msg("%s: supply trucks take a detour, %d%% arrives" % [p.n, 100 * s], RED)
		elif s > .95 and o < .5: g.hud.msg("Supplies reach %s again" % p.n, GREEN); g.evt.note("land", "Supplies reach %s again" % p.n, Vector2(p.x, p.z))
	_owners(); sure = true
var _now := [[], []]
func cut(p: Dictionary) -> bool: return share.get(p.n, 1.0) < .05
func update(dt: float) -> void:
	for k in proxies: proxies[k].pos = where(Map.br[k / 2]); proxies[k].hp = Map.br[k / 2].hp
	if not jobs.is_empty(): # one search per frame, so that nothing stutters
		var j: Array = jobs.pop_front(); var r := _reach(j[0], j[1])
		if j[1]: base[j[0]] = r
		else: _now[j[0]] = r
		if jobs.is_empty(): _shares(_now)
	t += dt; if t < 1: return
	var s := _sign(); if s != sig: full = full or s.get_slice(" ", 0) != sig.get_slice(" ", 0); sig = s; recount()
	for B in Map.br:
		if B.up and B.hp >= most(B): continue
		B.quiet += t; if B.quiet < QUIET: continue
		if B.up: B.hp = minf(most(B), B.hp + most(B) * t / FIX)
		else:
			B.fix -= t; if B.fix <= 0: mend(B)
	t = 0; _draw()

# ---------------- looks ----------------
func _draw() -> void:
	var c := Vector2(g.cam.position.x + Map.ox, g.cam.position.z + Map.oz)
	for B in Map.br:
		var d := mid(B).distance_to(c)
		if d < NEAR and not nodes.has(B.id): nodes[B.id] = _build(B)
		elif d > NEAR * 1.3 and nodes.has(B.id): nodes[B.id].queue_free(); nodes.erase(B.id)
func _build(B: Dictionary) -> Node3D: # concrete on pillars, long ones with a steel frame; z runs along the bridge
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var con := Color(.60, .585, .55); var dark := Color(.155, .155, .16); var steel := Color(.36, .43, .41); var w: float = B.w + .5; var L: float = B.L
	var bed := func(z: float) -> float: return Map.height(B.a.x + B.d.x * z, B.a.y + B.d.y * z) - B.ya - 2.0
	var y := func(z: float) -> float: return Map.deck_y(B, z) - B.ya
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
		for v in [a, b, c, a, c, d]: st.set_color(col); st.set_normal(n); st.add_vertex(v)
	var beam := func(a: Vector3, b: Vector3, r: float, h: float, col: Color) -> void: # a box from a to b, r wide to each side, h high
		var f := (b - a).normalized(); var s := (Vector3.UP.cross(f) if absf(f.y) < .95 else Vector3.RIGHT).normalized(); var u := f.cross(s).normalized(); s *= r; u *= h / 2
		quad.call(a + u - s, a + u + s, b + u + s, b + u - s, u.normalized(), col * 1.05); quad.call(a - u - s, a - u + s, b - u + s, b - u - s, -u.normalized(), col * .6)
		for k in [1.0, -1.0]: quad.call(a + s * k - u, a + s * k + u, b + s * k + u, b + s * k - u, s.normalized() * k, col * .85)
		quad.call(a - s - u, a - s + u, a + s + u, a + s - u, -f, col * .8); quad.call(b - s - u, b - s + u, b + s + u, b + s - u, f, col * .8)
	var slab := func(a: Vector3, b: Vector3, seed_: int) -> void:
		beam.call(a - Vector3(0, .65, 0), b - Vector3(0, .65, 0), w, 1.1, con); var up := Vector3(0, .012, 0); var s := Vector3(w - .7, 0, 0)
		quad.call(a - s + up, a + s + up, b + s + up, b - s + up, Vector3.UP, dark)
		if seed_ % 2 == 0: var c := Vector3(.09, 0, 0); quad.call(a - c + up * 2, a + c + up * 2, b + c + up * 2, b - c + up * 2, Vector3.UP, Color(.72, .67, .45))
		for k in [1.0, -1.0]: var e := Vector3(k * (w - .2), 0, 0); beam.call(a + e + Vector3(0, .1, 0), b + e + Vector3(0, .1, 0), .2, .45, con); beam.call(a + e + Vector3(0, 1.0, 0), b + e + Vector3(0, 1.0, 0), .05, .09, steel); beam.call(a + e, a + e + Vector3(0, 1.0, 0), .06, .12, steel)
	var n := maxi(3, roundi(L / 8.0)); var gone := Vector2(.34, .68) if not B.up else Vector2(2, 2)
	for i in n:
		var z0 := L * i / n; var z1 := L * (i + 1) / n; var f := (i + .5) / n; if f > gone.x and f < gone.y: continue
		slab.call(Vector3(0, y.call(z0), z0), Vector3(0, y.call(z1), z1), i)
	var np := maxi(1, roundi(L / 32.0) - 1)
	for i in np:
		var z := L * (i + 1) / (np + 1); var f := z / L; var low: bool = f > gone.x and f < gone.y; var top: float = y.call(z) - 1.1; var b: float = bed.call(z); if low: top = b + (top - b) * (.45 + .2 * (i % 2))
		for k in [1.0, -1.0]: beam.call(Vector3(k * w * .58, b, z), Vector3(k * w * .58, top, z), .75, 1.3, con * .92)
		if not low: beam.call(Vector3(-w * .9, top - .4, z), Vector3(w * .9, top - .4, z), .8, 1.0, con)
	if L > 130 and B.up: # the frame over the middle
		var q0 := L * .2; var q1 := L * .8; var m := maxi(4, roundi((q1 - q0) / 14.0))
		for k in [1.0, -1.0]:
			var X: float = k * (w + .15); var last := Vector3.INF
			for i in m + 1:
				var z := lerpf(q0, q1, float(i) / m); var p := Vector3(X, y.call(z), z); var u := p + Vector3(0, 6.8, 0) if i > 0 and i < m else p; if i > 0 and i < m: beam.call(p, u, .16, .3, steel)
				if last != Vector3.INF: beam.call(last, u, .2, .4, steel); if i > 1 and i < m: beam.call(last if i % 2 else last - Vector3(0, 6.8, 0), p if i % 2 else u, .12, .24, steel)
				last = u
		for i in range(1, m): var z := lerpf(q0, q1, float(i) / m); var h: float = y.call(z) + 6.8; beam.call(Vector3(-w - .15, h, z), Vector3(w + .15, h, z), .14, .28, steel)
	if not B.up: # the pieces hang into the water
		var za: float = L * gone.x; var zb: float = L * gone.y; var d: float = (zb - za) * .42
		slab.call(Vector3(0, y.call(za), za), Vector3(.6, lerpf(y.call(za), bed.call(za + d), .8), za + d), 0); slab.call(Vector3(0, y.call(zb), zb), Vector3(-1.4, lerpf(y.call(zb), bed.call(zb - d), .95), zb - d * .9), 1)
	if mat == null: mat = StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = .9; mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var o := MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = mat; o.position = Vector3(B.a.x, B.ya, B.a.y); o.rotation.y = atan2(B.d.x, B.d.y); g.world.add_child(o); return o

# ---------------- maps ----------------
func draw_map(h, o: CanvasItem, r: Rect2, P: Callable, k: float, sp: float, names: bool) -> void:
	if sp > 160000: return
	for B in Map.br:
		var m := mid(B); var c: Vector2 = P.call(m.x, m.y); if not r.grow(-4).has_point(c): continue
		var q: Vector2 = B.d * maxf(B.L * k / 2, 5.0); var s := Vector2(-B.d.y, B.d.x); var w := maxf(2.0 * B.w * k, 3.0); var col := Color(.93, .92, .88)
		if feed[1].has(B.id): col = Color(1, .62, .3)
		elif feed[0].has(B.id): col = Color(.55, .8, 1)
		if k < .35:
			for i in [1.0, -1.0]: o.draw_line(c - q + s * i * (w / 2 + 1), c + q + s * i * (w / 2 + 1), Color.BLACK, 3.0); o.draw_line(c - q + s * i * (w / 2 + 1), c + q + s * i * (w / 2 + 1), col, 1.6)
		elif B.up: o.draw_line(c - q, c + q, Color(.62, .6, .56), w); o.draw_line(c - q, c + q, Color(.24, .24, .25), w * .78); for i in [1.0, -1.0]: o.draw_line(c - q + s * i * w / 2, c + q + s * i * w / 2, col, 1.5)
		else: o.draw_line(c - q, c - q * .3, Color(.62, .6, .56), w); o.draw_line(c + q * .3, c + q, Color(.62, .6, .56), w)
		if not B.up: for v in [Vector2(5, 5), Vector2(5, -5)]: o.draw_line(c - v, c + v, Color.BLACK, 4.5); o.draw_line(c - v, c + v, Color(1, .35, .3), 2.5)
		if names and sp < 45000: h.tx(c + Vector2(9, -7), name_of(B) if B.up and B.hp >= most(B) * .99 else "%s · %d%%" % [name_of(B), 100 * B.hp / most(B)] if B.up else "Destroyed · back in %d min" % ceili((B.fix + maxf(0, QUIET - B.quiet)) / 60), 12, Color(.9, .92, .95) if B.up else RED, HORIZONTAL_ALIGNMENT_LEFT, -1, o)

# ---------------- saving ----------------
func pack() -> Array: return Map.br.filter(func(B): return B.hp < most(B)).map(func(B): return [B.a.x, B.a.y, B.hp, B.up, B.fix, B.quiet])
func unpack(L: Array) -> void:
	for q in L: for B in Map.br: if absf(B.a.x - q[0]) < 2 and absf(B.a.y - q[1]) < 2: B.hp = q[2]; B.quiet = q[5]; if not q[3]: _down(B); B.fix = q[4]; break
