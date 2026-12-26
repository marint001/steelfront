extends RefCounted
# The way through a base (g.lan). Drivers only look 30 m ahead (collide.gd steer): in front of a long row of hangars or stores they turned back and forth for ever.
# Every airbase and naval base has a net of 4 m cells with its buildings, the ones the player built and the water. `through` puts the places a vehicle has to
# drive past into its way, wherever a straight stretch of it (never a road) would run into a building. Everything is in world metres.
const CELL := 4.0
const TIGHT := 2.7       # half a vehicle and a little: closer to a wall than this nobody drives
const ROOMY := 7.0       # closer than this costs more, so the middle of a lane is taken where there is one
const RIM := 60.0        # metres around the buildings that belong to the net
const DEAR := 2.5
const LANE := 2          # in Ent.hard: the stretch leads through a base, drive exactly along it
var g; var Z := [] # nets: {r: Rect2, a: AStarGrid2D, w: Vector2i, fresh}
func clear() -> void: Z = []
func changed(x: float, z: float) -> void: for N in Z: if N.r.has_point(Vector2(x, z)): N.fresh = false # a building came or went
func begin() -> void: # the outlines; a net itself is made when somebody drives there
	Z = []
	for t in 2: for s in g.sites[t]: for e in s.structs:
		if not e.type in ["air", "port"]: continue
		var r := Rect2(); var c = g.col
		for n in c.be.size():
			if c.be[n] != e: continue
			var o: PackedFloat64Array = c.bo; var i: int = n * 8; var ex: float = absf(o[i + 2] * o[i + 4]) + absf(o[i + 3] * o[i + 5]); var ez: float = absf(o[i + 2] * o[i + 5]) + absf(o[i + 3] * o[i + 4]); var b := Rect2(o[i] - ex, o[i + 1] - ez, ex * 2, ez * 2); r = b if r.size == Vector2.ZERO else r.merge(b)
		if r.size != Vector2.ZERO: Z.append({r = r.grow(RIM), a = null, wet = null, fresh = false, wild = e.type == "port"})
func _make(N: Dictionary) -> void:
	var a := AStarGrid2D.new(); var r: Rect2 = N.r; a.region = Rect2i(0, 0, ceili(r.size.x / CELL), ceili(r.size.y / CELL)); a.cell_size = Vector2(CELL, CELL); a.offset = r.position + Vector2(CELL, CELL) / 2; a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; a.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE; a.update()
	var W := a.region.size
	if N.wet == null: # the water never changes
		N.wet = []; if N.wild: for i in W.x: for j in W.y: var p := a.offset + Vector2(i, j) * CELL; if not Map.open(Map.local(p.x, p.y)): N.wet.append(Vector2i(i, j))
	for q in N.wet: a.set_point_solid(q)
	var c = g.col; var o: PackedFloat64Array = c.bo
	for n in c.be.size():
		var i: int = n * 8; if o[i] > 1e11 or not r.has_point(Vector2(o[i], o[i + 1])): continue
		var y := Map.height(o[i], o[i + 1]); if o[i + 7] < y + .6 or o[i + 6] > y + 2.5: continue # flat, or overhead
		var ex: float = absf(o[i + 2] * o[i + 4]) + absf(o[i + 3] * o[i + 5]) + ROOMY; var ez: float = absf(o[i + 2] * o[i + 5]) + absf(o[i + 3] * o[i + 4]) + ROOMY; var A := cell(a, Vector2(o[i] - ex, o[i + 1] - ez)); var B := cell(a, Vector2(o[i] + ex, o[i + 1] + ez))
		for x in range(A.x, B.x + 1): for z in range(A.y, B.y + 1):
			var p := a.offset + Vector2(x, z) * CELL; var q := Vector2i(x, z)
			if c._touch(o, i, p.x, p.y, TIGHT): a.set_point_solid(q)
			elif c._touch(o, i, p.x, p.y, ROOMY): a.set_point_weight_scale(q, DEAR)
	N.a = a; N.fresh = true
func cell(a: AStarGrid2D, p: Vector2) -> Vector2i: var W := a.region.size; return Vector2i(clampi(roundi((p.x - a.offset.x) / CELL), 0, W.x - 1), clampi(roundi((p.y - a.offset.y) / CELL), 0, W.y - 1))
func _free(a: AStarGrid2D, q: Vector2i) -> Vector2i: # the nearest cell where a vehicle fits
	if not a.is_point_solid(q): return q
	for r in range(1, 16):
		var b := Vector2i(-1, -1); var bd := 1e9
		for i in range(-r, r + 1): for j in ([-r, r] if absi(i) < r else range(-r, r + 1)):
			var p := q + Vector2i(i, j); if a.is_in_boundsv(p) and not a.is_point_solid(p) and Vector2(i, j).length() < bd: bd = Vector2(i, j).length(); b = p
		if b.x >= 0: return b
	return Vector2i(-1, -1)
func _clear(a: AStarGrid2D, p: Vector2, q: Vector2, most: float) -> bool: # nothing in the way, and no closer to walls than `most` allows
	var n := maxi(1, ceili(p.distance_to(q) / (CELL * .5)))
	for i in n + 1: var c := cell(a, p.lerp(q, float(i) / n)); if a.is_point_solid(c) or a.get_point_weight_scale(c) > most: return false
	return true
func _cut(r: Rect2, p: Vector2, q: Vector2) -> Array: # the part of a stretch inside the net: [from, to] as shares, [] when it stays outside
	var t0 := 0.0; var t1 := 1.0; var d := q - p
	for k in 2:
		if absf(d[k]) < 1e-6:
			if p[k] < r.position[k] or p[k] > r.end[k]: return []
			continue
		var a := (r.position[k] - p[k]) / d[k]; var b := (r.end[k] - p[k]) / d[k]; t0 = maxf(t0, minf(a, b)); t1 = minf(t1, maxf(a, b))
	return [t0, t1] if t1 > t0 else []
func stretch(p: Vector2, q: Vector2) -> PackedVector2Array: # places to drive past between p and q, without both; empty when the straight line is free
	var out := PackedVector2Array(); var L := []
	for N in Z: var c := _cut(N.r, p, q); if not c.is_empty(): L.append([c[0], c[1], N])
	L.sort_custom(func(a, b): return a[0] < b[0])
	for c in L:
		var N: Dictionary = c[2]; if not N.fresh: _make(N)
		var a: AStarGrid2D = N.a; var s := p.lerp(q, c[0]); var e := p.lerp(q, c[1]); if _clear(a, s, e, INF): continue
		var A := _free(a, cell(a, s)); var B := _free(a, cell(a, e)); if A.x < 0 or B.x < 0: continue
		var P := a.get_point_path(A, B); if P.size() < 3: continue
		var i := 0; if c[0] > 0 or P[0].distance_to(s) > CELL: out.append(P[0]) # comes from outside, or stands against a wall
		while i < P.size() - 1: # as few corners as the walls allow
			var k := i + 1; var most := a.get_point_weight_scale(cell(a, P[i])); var step := 32
			while step > 0:
				var m := maxf(most, a.get_point_weight_scale(cell(a, P[mini(P.size() - 1, k + step)])))
				if k + step < P.size() and _clear(a, P[i], P[k + step], m): k += step
				else: step /= 2
			i = k; if i < P.size() - 1 or c[1] < 1 or P[i].distance_to(e) > CELL: out.append(P[i])
	return out
func through(a: Vector2, b: Vector2, W: Array) -> Array: # a way from bridges.gd [x z x z.., hard]: every stretch across country is led around the buildings of a base
	if Z.is_empty(): return W
	var P: PackedFloat64Array = W[0]; var H: PackedByteArray = W[1]; var p := PackedFloat64Array(); var h := PackedByteArray(); var last := a; var more := false
	for i in P.size() / 2 + 1:
		var end := i * 2 >= P.size(); var q := b if end else Vector2(P[i * 2], P[i * 2 + 1])
		if end or H[i] != 1: for v in stretch(last, q): p.append(v.x); p.append(v.y); h.append(LANE); more = true
		if not end: p.append(q.x); p.append(q.y); h.append(H[i])
		last = q
	return [p, h] if more else W
