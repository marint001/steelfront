extends RefCounted
# Corrections of the road map, and the road editor of the Sandbox (g.rfx).
# The corrections of the project are in src/data/road_fixes.json and already part of godot/data/roads.json. What the player changes here is kept in FILE, put on
# top when the game starts, and counts in every mode. `node tools/road_fixes.mjs --take` takes it over into the project; roads.json then lists its ids and the game
# leaves them out. The rules are the same as in tools/road_fixes.mjs: change both together.
#   {id, op = "link", cls, p = [x, z, x, z, ...]}  a new road. An end within SNAP of another road joins it there. Without cls, and always when the editor
#                                                  made it, it is as wide as the widest road it joins
#   {id, op = "cut", p = [x, z]}                   takes away the road that runs through p, from one junction to the next
#   {id, op = "round", p = [x, z]}                 makes the sharp bend at p rounder
const FILE := "user://road_fixes.json"
const SNAP := 60.0; const BEND := 90.0 # metres
const BAD := Color(1, .69, .66); const NEW := Color(1, .85, .4)

# ---------------- applying corrections ----------------
# N: junctions [x, z]. L: roads [junction, junction, class, [x, z, ...] from one to the other, made here?]. B: bridges as in rivers.json
static func read(path := FILE) -> Array:
	if not FileAccess.file_exists(path): return []
	var L = JSON.parse_string(FileAccess.get_file_as_string(path)); return L.filter(func(f): return f is Dictionary and f.has("op") and f.has("p") and f.has("id")) if L is Array else []
static func write(L: Array, path := FILE) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE); if f == null: return false
	f.store_string("[\n" + ",\n".join(L.map(func(q): return JSON.stringify(q))) + "\n]\n"); return true
static func _box(p: PackedFloat64Array) -> Rect2:
	var b := Rect2(p[0], p[1], 0, 0); for i in range(2, p.size(), 2): b = b.expand(Vector2(p[i], p[i + 1]))
	return b
static func _near(L: Array, x: float, z: float, r: float) -> Dictionary: # closest place on a road: {k, i = point after it, x, z, d}
	var b := {}; var bd := r
	for k in L.size():
		var E: Array = L[k]; if E.is_empty() or not E[5].grow(r).has_point(Vector2(x, z)): continue
		var p: PackedFloat64Array = E[3]
		for i in range(2, p.size(), 2):
			var dx := p[i] - p[i - 2]; var dz := p[i + 1] - p[i - 1]; var t := clampf(((x - p[i - 2]) * dx + (z - p[i - 1]) * dz) / maxf(1e-9, dx * dx + dz * dz), 0, 1); var px := p[i - 2] + dx * t; var pz := p[i - 1] + dz * t; var d := sqrt((px - x) * (px - x) + (pz - z) * (pz - z))
			if d < bd: bd = d; b = {k = k, i = i, x = px, z = pz, d = d}
	return b
static func _make(a: int, b: int, cls: int, p: PackedFloat64Array, new: bool) -> Array: return [a, b, cls, p, new, _box(p)]
static func _join(N: Array, L: Array, x: float, z: float, no := -1) -> int: # the junction at a place: one that is there, one that cuts a road in two, or an end that leads nowhere
	var used := {}; var n := -1; var bd := SNAP; for E in L: if not E.is_empty(): used[E[0]] = 1; used[E[1]] = 1
	for i in used: if i != no: var d := sqrt((N[i][0] - x) * (N[i][0] - x) + (N[i][1] - z) * (N[i][1] - z)); if d < bd: bd = d; n = i
	var b := _near(L, x, z, SNAP); if n >= 0 and bd <= (b.d if not b.is_empty() else 1e9) + 20: return n
	var q := [roundf(x), roundf(z)] if b.is_empty() else [roundf(b.x), roundf(b.z)]; N.append(q); var at := N.size() - 1; if b.is_empty(): return at
	var E: Array = L[b.k]; var p: PackedFloat64Array = E[3]; var p0 := p.slice(0, b.i); p0.append(q[0]); p0.append(q[1]); var p1 := PackedFloat64Array(q); p1.append_array(p.slice(b.i))
	L[b.k] = _make(E[0], at, E[2], p0, E[4]); L.append(_make(at, E[1], E[2], p1, E[4])); return at
static func curve(a: Vector2, m: Vector2, b: Vector2) -> Array: # from a over the corner m to b: [points before the middle, middle, points after]
	var s := m + (a - m).normalized() * minf(BEND, a.distance_to(m) * .48); var e := m + (b - m).normalized() * minf(BEND, b.distance_to(m) * .48)
	var f := func(t: float) -> Vector2: return (s * (1 - t) * (1 - t) + m * 2 * t * (1 - t) + e * t * t).round()
	return [[f.call(0.0), f.call(.17), f.call(.33)], f.call(.5), [f.call(.67), f.call(.83), f.call(1.0)]]
static func _wide(L: Array, a: int, b: int) -> int: # the class of a new road between two junctions: 0 is the widest. The editor used to make all of them narrow
	var c := 9; for E in L: if not E.is_empty() and (E[0] == a or E[1] == a or E[0] == b or E[1] == b): c = mini(c, E[2])
	return c if c < 9 else 1
static func _flat(L: Array) -> PackedFloat64Array:
	var o := PackedFloat64Array(); for v in L: o.append(v.x); o.append(v.y)
	return o
static func _round(N: Array, L: Array, x: float, z: float) -> bool:
	var n := -1; var bd := SNAP; for i in N.size(): var d := Vector2(N[i][0] - x, N[i][1] - z).length(); if d < bd: bd = d; n = i
	var vk := -1; var vi := 0
	for k in L.size():
		var E: Array = L[k]; if E.is_empty() or not E[5].grow(SNAP).has_point(Vector2(x, z)): continue
		for i in range(2, E[3].size() - 2, 2): var d := Vector2(E[3][i] - x, E[3][i + 1] - z).length(); if d < bd: bd = d; vk = k; vi = i
	if vk >= 0:
		var E: Array = L[vk]; var p: PackedFloat64Array = E[3]; var c := curve(Vector2(p[vi - 2], p[vi - 1]), Vector2(p[vi], p[vi + 1]), Vector2(p[vi + 2], p[vi + 3]))
		var o := p.slice(0, vi); o.append_array(_flat(c[0] + [c[1]] + c[2])); o.append_array(p.slice(vi + 2)); L[vk] = _make(E[0], E[1], E[2], o, E[4]); return true
	var K := range(L.size()).filter(func(k): return not L[k].is_empty() and (L[k][0] == n or L[k][1] == n)); if n < 0 or K.size() != 2 or K.any(func(k): return L[k][0] == L[k][1]): return false
	var W := K.map(func(k): var p: PackedFloat64Array = L[k][3]; return p if L[k][1] == n else _back(p)); var g0: PackedFloat64Array = W[0]; var g1: PackedFloat64Array = W[1]; var s0 := g0.size(); var s1 := g1.size()
	var c := curve(Vector2(g0[s0 - 4], g0[s0 - 3]), Vector2(g0[s0 - 2], g0[s0 - 1]), Vector2(g1[s1 - 4], g1[s1 - 3])); var after: Array = c[2].duplicate(); after.reverse(); N[n] = [c[1].x, c[1].y]
	for j in 2: var E: Array = L[K[j]]; var o: PackedFloat64Array = W[j].slice(0, W[j].size() - 2); o.append_array(_flat((c[0] if j == 0 else after) + [c[1]])); L[K[j]] = _make(E[0], E[1], E[2], o if E[1] == n else _back(o), E[4])
	return true
static func _back(p: PackedFloat64Array) -> PackedFloat64Array:
	var o := PackedFloat64Array(); for i in range(p.size() - 2, -1, -2): o.append(p[i]); o.append(p[i + 1])
	return o
static func apply(N: Array, L: Array, B: Array, fixes: Array) -> Array: # changes all three in place; returns the corrections that no longer fit
	var bad := []; var add := {}; for E in L: E.append(false); E.append(_box(E[3]))
	for f in fixes:
		match f.op:
			"link":
				var p := PackedFloat64Array(f.p); var s := p.size(); if s < 4: bad.append(f); continue
				var a := _join(N, L, p[0], p[1]); var b := _join(N, L, p[s - 2], p[s - 1], a); if a == b: bad.append(f); continue
				p[0] = N[a][0]; p[1] = N[a][1]; p[s - 2] = N[b][0]; p[s - 1] = N[b][1]; L.append(_make(a, b, _wide(L, a, b) if not f.has("cls") or str(f.id).begins_with("own") else int(f.cls), p, true))
			"cut":
				var b := _near(L, f.p[0], f.p[1], SNAP)
				if b.is_empty(): bad.append(f)
				else: L[b.k] = []
			"round": if not _round(N, L, f.p[0], f.p[1]): bad.append(f)
	var keep := L.filter(func(E): return not E.is_empty()); L.clear(); L.append_array(keep)
	# the bridges that were there: roads have new numbers now. Those of a road that was taken away go with it
	var at := {}; for k in L.size(): var p: PackedFloat64Array = L[k][3]; for i in range(2, p.size(), 2): at[Vector2i(roundi(p[i - 2]), roundi(p[i - 1]))] = at.get(Vector2i(roundi(p[i - 2]), roundi(p[i - 1])), []) + [[k, i / 2 - 1]]
	var old := B.duplicate(); B.clear()
	for q in old:
		var hit := []; for flip in 2: if hit.is_empty(): var a: Array = q.b if flip else q.a; var b: Array = q.a if flip else q.b; for w in at.get(Vector2i(roundi(a[0]), roundi(a[1])), []): var p: PackedFloat64Array = L[w[0]][3]; var i: int = w[1] * 2; if absf(p[i + 2] - b[0]) < 1 and absf(p[i + 3] - b[1]) < 1: hit = [w, a, b]
		if not hit.is_empty(): B.append({e = hit[0][0], i = hit[0][1], a = hit[1], b = hit[2], r = q.r})
	for k in L.size(): if L[k][4]: _cross(L, k, B)
	return bad
static func _wet(x: float, z: float) -> bool: var y := Map.river(x, z); return y > Map.NONE and Map.raw(x, z) < y + .4
static func _cross(L: Array, k: int, B: Array) -> void: # bridges where a new road crosses rivers, as in carve_rivers.mjs
	var p: PackedFloat64Array = L[k][3]; var cum := PackedFloat64Array([0.0]); var runs := []; var last := -1e9
	for i in range(2, p.size(), 2):
		var d := Vector2(p[i] - p[i - 2], p[i + 1] - p[i - 1]).length(); var n := maxi(1, ceili(d / 10.0)); var s0 := cum[-1]; cum.append(s0 + d)
		for j in n + 1:
			var t := float(j) / n; if not _wet(lerpf(p[i - 2], p[i], t), lerpf(p[i - 1], p[i + 1], t)): continue
			var s := s0 + d * t; if s - last < 70: runs[-1][1] = s
			else: runs.append([s, s])
			last = s
	if runs.is_empty(): return
	var at := func(s: float) -> Vector2: 
		for i in range(1, cum.size()): if cum[i] >= s: var t := (s - cum[i - 1]) / maxf(1e-6, cum[i] - cum[i - 1]); return Vector2(lerpf(p[i * 2 - 2], p[i * 2], t), lerpf(p[i * 2 - 1], p[i * 2 + 1], t))
		return Vector2(p[-2], p[-1])
	var len := cum[-1]; var o := PackedFloat64Array([p[0], p[1]]); var from := 0.0; var h := func(s: float) -> float: var q: Vector2 = at.call(s); return Map.raw(q.x, q.y)
	for r in runs:
		var s0 := maxf(1, r[0] - 18); var s1 := minf(len - 1, r[1] + 18)
		for i in 8: if s0 > 35 and absf(h.call(s0) - h.call(s0 - 20)) > 1: s0 -= 10
		for i in 8: if s1 < len - 35 and absf(h.call(s1) - h.call(s1 + 20)) > 1: s1 += 10
		s0 = maxf(s0, from + 1); var a: Vector2 = at.call(s0).round(); var b: Vector2 = at.call(s1).round(); if a.distance_to(b) < 25: continue
		for i in range(1, cum.size() - 1): if cum[i] > from + 1 and cum[i] < s0 - 1: o.append(p[i * 2]); o.append(p[i * 2 + 1])
		o.append_array(_flat([a, b])); from = s1; var m := (a + b) / 2; B.append({e = k, i = o.size() / 2 - 2, a = [a.x, a.y], b = [b.x, b.y], r = _river(m)})
	for i in range(1, cum.size() - 1): if cum[i] > from + 1: o.append(p[i * 2]); o.append(p[i * 2 + 1])
	o.append(p[-2]); o.append(p[-1]); L[k][3] = o
static func _river(m: Vector2) -> int: # number of the river that flows here
	var l = Map.vhash.get(Vector2i(floori(m.x / Map.RC), floori(m.y / Map.RC))); var b := 0; var bd := 1e18; if l == null: return 0
	for q in range(0, l.size(), 2): var p: PackedFloat64Array = Map.riv[l[q]].p; var i: int = l[q + 1] * 4; var d := Geometry2D.get_closest_point_to_segment(m, Vector2(p[i], p[i + 1]), Vector2(p[i + 4], p[i + 5])).distance_to(m); if d < bd: bd = d; b = l[q]
	return b

# ---------------- the editor ----------------
const TOOLS := {rlink = "Connect", rcut = "Delete", rbend = "Rounder"} # cmd.armed
var g; var pts: Array[Vector2] = []; var path := FILE # pts: the road that is being drawn
func hint() -> String:
	match g.cmd.armed:
		"rlink": return "New road: click where it starts" if pts.is_empty() else "Click on a road to join it, elsewhere for a bend, the last point again: it ends there · right click: %s" % ("take the last point back" if pts.size() > 1 else "cancel")
		"rcut": return "Click a road: it goes, up to the next junctions · right click: stop"
	return "Click a sharp bend: it gets rounder, more with every click · right click: stop"
func back() -> bool: # right click: true when it only took a point back
	if g.cmd.armed != "rlink" or pts.is_empty(): return false
	pts.pop_back(); return true
func why(a: Vector2, b: Vector2) -> String: # what is wrong with a straight piece of road, "" when nothing is
	var n := maxi(1, ceili(a.distance_to(b) / 50.0)); if a.distance_to(b) > 30000: return "Too far for one piece, add a bend"
	for i in n + 1:
		var q := a.lerp(b, float(i) / n); if not Map.in_bounds(Map.local(q.x, q.y)): return "Outside the battlefield"
		if Map.raw(q.x, q.y) < .6 and Map.river(q.x, q.y) == Map.NONE: return "No road through the sea or a lake"
	return ""
func click(w: Vector2, r: float) -> void: # r: how many metres off the mouse may be
	match g.cmd.armed:
		"rlink": _link(w, clampf(r, 30, 500))
		"rcut": _cut(w, clampf(r, 30, 500))
		"rbend": _bend(w, clampf(r, 40, 500))
func _no(s: String) -> void: g.hud.msg(s, BAD)
func _link(w: Vector2, r: float) -> void:
	if not pts.is_empty() and pts[-1].distance_to(w) < minf(r, 40) * .6:
		if pts.size() > 1: _add()
		return
	var R := Map.nearest_road(w.x, w.y, r); var q := w.round() if R.is_empty() else Vector2(R.x, R.z)
	if not R.is_empty() and Map.re[R.e].has("br") and Map.re[R.e].br.has(R.i): _no("Not on a bridge: join the road in front of it"); return
	if pts.is_empty(): pts = [q]; return
	var s := why(pts[-1], q); if s != "": _no(s); return
	if not R.is_empty() and q.distance_to(pts[0]) < 2 and pts.size() < 3: _no("This is where the road starts"); return
	pts.append(q); if not R.is_empty(): _add()
func _add() -> void:
	var p := []; for v in pts: p.append(roundi(v.x)); p.append(roundi(v.y))
	var L := 0.0; for i in range(1, pts.size()): L += pts[i].distance_to(pts[i - 1])
	var n := Map.br.size(); if change({op = "link", p = p}, _box(PackedFloat64Array(p)), "New road, %s" % g.hud.km(L)):
		var E: Dictionary = Map.re.filter(func(q): return q.get("own", false))[-1]; var b: int = Map.br.size() - n; g.hud.msg("New road, %s, %s m wide%s. Counts in every mode" % [g.hud.km(L), str(Map.ROADW[E.cls]).trim_suffix(".0"), ", %d bridge%s" % [b, "" if b == 1 else "s"] if b > 0 else ""], NEW)
	pts = []
func _cut(w: Vector2, r: float) -> void:
	var R := Map.nearest_road(w.x, w.y, r); if R.is_empty(): _no("No road there"); return
	var E: Dictionary = Map.re[R.e]; var m := _mid(E); change({op = "cut", p = [m.x, m.y]}, _box(E.p), "Road deleted, %s%s" % [g.hud.km(E.len), " with its bridge" if E.has("br") else ""])
func _mid(E: Dictionary) -> Vector2: # half way along it, where no other road is as near
	for i in range(1, E.cum.size()): if E.cum[i] >= E.len / 2: var t: float = (E.len / 2 - E.cum[i - 1]) / maxf(1e-6, E.cum[i] - E.cum[i - 1]); return Vector2(lerpf(E.p[i * 2 - 2], E.p[i * 2], t), lerpf(E.p[i * 2 - 1], E.p[i * 2 + 1], t))
	return Vector2(E.p[0], E.p[1])
func turn(E: Dictionary, i: int) -> float: # degrees a road turns at one of its points; at a junction of two roads, from one to the other. -1: no bend but a real junction or an end
	var p: PackedFloat64Array = E.p; var v := Vector2(p[i * 2], p[i * 2 + 1]); var A := []
	if i > 0: A.append(Vector2(p[i * 2 - 2], p[i * 2 - 1]))
	if i < p.size() / 2 - 1: A.append(Vector2(p[i * 2 + 2], p[i * 2 + 3]))
	if A.size() < 2:
		var K: PackedInt32Array = Map.radj[E.a if i == 0 else E.b]; if K.size() != 2: return -1.0
		var F: Dictionary = Map.re[K[0]]; if is_same(F, E): F = Map.re[K[1]]
		if is_same(F, E): return -1.0
		var q: PackedFloat64Array = F.p; var s := q.size(); A.append(Vector2(q[2], q[3]) if Vector2(q[0], q[1]).distance_to(v) < 1 else Vector2(q[s - 4], q[s - 3]))
	return rad_to_deg(absf((v - A[0]).angle_to(A[1] - v)))
func _bend(w: Vector2, r: float) -> void:
	var R := Map.nearest_road(w.x, w.y, r); if R.is_empty(): _no("No road there"); return
	var E: Dictionary = Map.re[R.e]; var b := -1; var bt := 0.0; var junction := false
	for i in E.p.size() / 2: # the sharpest one close to the mouse
		if Vector2(E.p[i * 2], E.p[i * 2 + 1]).distance_to(w) > maxf(r, 60): continue
		var a := turn(E, i); junction = junction or a < 0; if a > bt: bt = a; b = i
	if b < 0 or bt < 6: _no("A junction cannot be made rounder" if junction else "No bend there, or it is round enough"); return
	if E.has("br") and (E.br.has(b) or E.br.has(b - 1)): _no("The road runs straight over a bridge"); return
	var v := Vector2(E.p[b * 2], E.p[b * 2 + 1]); change({op = "round", p = [roundi(v.x), roundi(v.y)]}, Rect2(v, Vector2.ZERO).grow(150), "The bend of %d° is rounder now" % bt)
func change(f: Dictionary, box: Rect2, s: String) -> bool: # one more correction
	f.id = "own%d_%d" % [int(Time.get_unix_time_from_system()), Map.fixes.size()]; var L: Array = Map.fixes + [f]; var bad: Array = redo(L, box)
	if bad.has(f): redo(Map.fixes.filter(func(q): return q != f), box); _no("That does not work here"); return false
	if not write(L, path): _no("Could not be saved: " + error_string(FileAccess.get_open_error())); return false
	g.hud.msg(s + ". Counts in every mode", NEW); return true
func undo() -> void:
	if not pts.is_empty(): pts.pop_back(); return
	if Map.fixes.is_empty(): _no("Nothing to take back"); return
	var f: Dictionary = Map.fixes[-1]; var L: Array = Map.fixes.slice(0, -1); var P := PackedFloat64Array(f.p); redo(L, _box(P).grow(300), f.op == "cut"); write(L, path); g.hud.msg("Taken back: %s" % {link = "new road", cut = "deleted road", round = "rounder bend"}[f.op], NEW)
func redo(L: Array, box: Rect2, all := false) -> Array: # the whole network once more, and everything that was drawn or worked out from it. all: a road of unknown length comes back
	var W = g.world; var C = g.col # nobody may read the map meanwhile
	for k in W.plan: if W.plan[k][0] >= 0: WorkerThreadPool.wait_for_task_completion(W.plan[k][0])
	for k in C.wait.keys(): C.tile(k)
	for v in g.sat.tiles.values(): if v[0] >= 0: WorkerThreadPool.wait_for_task_completion(v[0]); v[0] = -1
	var broken: Array = g.bri.pack(); g.bri.wipe(); var bad: Array = Map.lay_roads(L); g.bri.clear(); g.bri.unpack(broken)
	W.plan = {}; box = box.grow(40); var here := func(t: Vector2i, T: float) -> bool: return all or Rect2(Vector2(t) * T, Vector2(T, T)).intersects(box, true)
	for q in [[W.roads, W.ROAD_T], [W.deco, W.DECO_T]]: for t in q[0].keys(): if here.call(t, q[1]): var o = q[0][t]; q[0].erase(t); if o != null and is_instance_valid(o): o.queue_free()
	for q in [C.tiles, C.gone, C.hurt]: for t in q.keys(): if here.call(t, C.T): q.erase(t)
	for t in g.sat.tiles.keys(): if here.call(t, 500.0): g.sat.tiles.erase(t)
	for V in g.sat.views.values(): for t in V.has.keys(): if here.call(t, 500.0): for n in V.has[t]: n.queue_free()
	for V in g.sat.views.values(): for t in V.has.keys(): if here.call(t, 500.0): V.has.erase(t); V.key = []
	if W.grass: W.grass.mask_t = 99.0
	for u in g.live: if u.unit and u.dom == "ground" and u.path.size() > 0: u.routed = false
	g.cmd.routes = {}; g.cmd.map_t = 0; return bad

# ---------------- looks ----------------
func _dots(o: CanvasItem, P: Array, m: Vector2) -> void:
	for i in P.size():
		var a: Vector2 = P[i]; var b: Vector2 = P[i + 1] if i + 1 < P.size() else m; if a == Vector2.INF or b == Vector2.INF: continue
		o.draw_line(a, b, Color(0, 0, 0, .7), 6, true); o.draw_line(a, b, NEW, 3, true); o.draw_circle(a, 5, Color.BLACK); o.draw_circle(a, 3.5, NEW)
func draw_map(o: CanvasItem, at: Callable, m: Vector2) -> void: # the new road on the commander's map
	if g.cmd.armed == "rlink" and not pts.is_empty(): _dots(o, pts.map(func(v): return at.call(v.x, v.y)), m)
func draw(o: CanvasItem, m: Vector2) -> void: # and on the ground
	if g.cmd.armed == "rlink" and not pts.is_empty(): _dots(o, pts.map(func(v): return g.hud.proj(Map.local(v.x, v.y, maxf(0, Map.height(v.x, v.y)) + 1))), m)
