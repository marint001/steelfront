extends RefCounted
# What stands in the way: houses, trees and palms (world.gd scenery(), the same function that places the ones you see), the boxes of every base
# building (meta.json BOX, cut out of the detailed models by tools/export_godot.mjs) and burnt vehicles (wrecks.gd).
# Scenery is seeded per tile of 500 m and has nothing to do with the camera, so a tank on the other side of the map runs into the same house. Its
# places are worked out on another thread when somebody comes near and kept for the last MOST tiles. Everything here is in world metres.
# The walls of the temples (temple.gd) come last in a tile, from number nw on: temple.gd decides what breaks (renew() then works the tile out again), and what is over a doorway does not stop who walks through.
# An obstacle is 8 numbers: x, z, half width, half depth, cos, sin, bottom, top. A tree has its trunk radius as half width, -1 as half depth and its size as cos.
const T := 500.0; const C := 25.0; const N := 20 # tile, cell, cells along a tile
const M := 6.0        # an obstacle is listed in every cell it is this close to, so one look at one cell is enough
const MOST := 1600    # tiles kept
const TALL := 29.0    # no tree, house or temple is higher than this
const HOUSE := 650.0  # what a house takes before it falls down: two tank rounds
const FELL := 1.0     # smaller trees do not stop a shell
const RUIN := 4.0     # height of the walls of a destroyed building
const LET := 14.0     # seconds an AI unit pushes against something before it is let through
const WC := 32.0      # cell of the wreck list
class Tile: # start[c]..start[c + 1] are the obstacles of cell c in ids
	var o := PackedFloat32Array(); var start := PackedInt32Array(); var ids := PackedInt32Array(); var nt := 0; var np := 0; var nw := 0; var used := 0.0; var bad := false # bad: something in it fell
var g; var tiles := {}; var wait := {}; var old := {}; var redo := {}; var gone := {}; var hurt := {} # gone: tile: {obstacle: direction a tree fell in}, kept for the whole match
var bc := {}; var bt := {}; var bo := PackedFloat64Array(); var be: Array[Ent] = [] # base buildings: 25 m cell: numbers, tile: highest top, boxes, owners
var wk := {}; var wt := 0.0; var falls: Array = []; var clock := 0.0; var dims := {}; var stats := {crash = 0, touch = 0, let = 0, tree = 0, house = 0} # crashed aircraft, damaged helicopters, units let through
var hd := 0.0; var hs := 0; var hb := PackedFloat64Array(); var hk := Vector2i.ZERO; var hi := -1 # the last hit: distance, what (1 base, 2 scenery, 3 wreck), box, tile, number

# ---------------- the same tiles and boxes in C++ (SFMap, docs/CPP.md) ----------------
# C++ only answers "certainly nothing in the way", which is nearly always so. Whatever could be hit is worked out here, as without it.
var cpp := false; var told := false
func _init() -> void: Native.join(_native)
func _native(on: bool) -> void:
	if on and not told: told = true; _tell()
	cpp = on
func _tell() -> void: # everything new
	Map.nat.set_tiles(tiles); for k in tiles: _give(k)
	Map.nat.clear_boxes(); if be.is_empty(): return
	var L := []; for i in be.size(): L.append(PackedInt32Array())
	for k in bc: for n in bc[k]: L[n].append(k.x); L[n].append(k.y)
	for n in be.size(): Map.nat.add_box(bo.slice(n * 8, n * 8 + 8), L[n], bo[n * 8 + 7])
func _give(k: Vector2i) -> void: var t: Tile = tiles[k]; Map.nat.set_tile(k, t.o, t.start, t.ids, t.nw, t.used)

# ---------------- the obstacles ----------------
func clear() -> void:
	for k in wait: WorkerThreadPool.wait_for_task_completion(wait[k][0])
	for k in gone: if g.world.deco.get(k) != null: g.world.deco[k].queue_free(); g.world.deco.erase(k) # drawn again, as it was
	for k in redo: WorkerThreadPool.wait_for_task_completion(redo[k][0])
	wait = {}; old = {}; redo = {}; gone = {}; hurt = {}; bc = {}; bt = {}; bo = PackedFloat64Array(); be = []; wk = {}; falls = []; for k in stats: stats[k] = 0
	for k in tiles.keys(): if tiles[k].bad: tiles.erase(k) # something fell there in the last match
	if told: _tell()
func begin() -> void: # a new match: everybody appears at once, so the ground around the flags is worked out first, on all processors
	for P in g.points: for i in 4: ask(Vector2i(floori((P.x + (i & 1) * 360 - 180) / T), floori((P.z + (i >> 1) * 360 - 180) / T)))
	for k in wait.keys(): tile(k)
func add(e: Ent) -> void: # a new base building
	for b in Map.meta.get("BOX", {}).get(e.fac, {}).get(e.type, []):
		var p := Vector2(b[0], b[1]).rotated(-e.yaw); var x: float = e.pos.x + Map.ox + p.x; var z: float = e.pos.z + Map.oz + p.y; var yaw: float = e.yaw + b[4]; var c := cos(yaw); var s := sin(yaw); var n := be.size(); var B := PackedFloat64Array([x, z, b[2], b[3], c, s, e.pos.y + b[5], e.pos.y + b[6]]); var L := PackedInt32Array()
		bo.append_array(B); be.append(e)
		var ex: float = absf(b[2] * c) + absf(b[3] * s) + M; var ez: float = absf(b[2] * s) + absf(b[3] * c) + M
		for i in range(floori((x - ex) / C), floori((x + ex) / C) + 1): for j in range(floori((z - ez) / C), floori((z + ez) / C) + 1):
			if not _touch(bo, n * 8, (i + .5) * C, (j + .5) * C, C / 2 + M): continue
			var k := Vector2i(i, j); var t := Vector2i(floori(i / float(N)), floori(j / float(N))); bt[t] = maxf(bt.get(t, 0.0), e.pos.y + b[6])
			if not bc.has(k): bc[k] = PackedInt32Array()
			bc[k].append(n); L.append(i); L.append(j)
		if told: Map.nat.add_box(B, L, B[7])
func drop(e: Ent) -> void: # a building that is taken away
	for n in be.size(): if be[n] == e:
		bo[n * 8] = 1e12; if told: Map.nat.drop_box(n)
func fell(x: float, z: float, r: float) -> void: # clear a building site of trees
	for i in range(floori((x - r) / T), floori((x + r) / T) + 1): for j in range(floori((z - r) / T), floori((z + r) / T) + 1):
		var k := Vector2i(i, j); var t := tile(k)
		for q in t.o.size() / 8: if t.o[q * 8 + 6] < 1e8 and t.o[q * 8 + 3] < 0 and Vector2(t.o[q * 8] + i * T - x, t.o[q * 8 + 1] + j * T - z).length() < r + 1: fall(k, q, randf() * TAU)
func _touch(o, q: int, x: float, z: float, r: float) -> bool: # does a box reach into a square cell? a little generous
	var dx: float = x - o[q]; var dz: float = z - o[q + 1]; var k: float = r * (absf(o[q + 4]) + absf(o[q + 5])); return absf(dx * o[q + 4] - dz * o[q + 5]) < o[q + 2] + k and absf(dx * o[q + 5] + dz * o[q + 4]) < o[q + 3] + k
func _walls(k: Vector2i) -> PackedFloat32Array: return g.world.temple.by.get(k, PackedFloat32Array()) # asked before a tile goes to another thread, because walls can change
func _build(k: Vector2i, W: PackedFloat32Array) -> Tile: # runs on any thread: only reads the map
	var S: Dictionary = g.world.scenery(k); var t := Tile.new(); t.nt = S.tr.size(); t.np = S.pa.size() + S.co.size(); var x0 := k.x * T; var z0 := k.y * T; var cells := []; cells.resize(N * N)
	t.nw = t.nt + t.np + S.ho.size(); t.o.resize(t.nw * 8); t.o.append_array(W); var q := 0
	for L in [S.tr, S.pa, S.co, S.ho]:
		for X: Transform3D in L:
			var p := X.origin; var h := X.basis.y.length(); var o := [p.x, p.z, 0.0, -1.0, 0.0, 0.0, p.y, p.y]; var ex := M; var ez := M
			if is_same(L, S.ho): var a := X.basis.x; var w := a.length(); var d := X.basis.z.length(); o = [p.x, p.z, w / 2, d / 2, a.x / w, -a.z / w, p.y - 2, p.y + h * 1.2]; ex += absf(o[2] * o[4]) + absf(o[3] * o[5]); ez += absf(o[2] * o[5]) + absf(o[3] * o[4]) # the ridge is at 1.42, the eaves at .95
			elif is_same(L, S.tr): o[2] = X.basis.x.length() * .36; o[4] = X.basis.x.length(); o[7] = p.y + h * 5.4
			else: o[2] = h * .2; o[4] = h * .55; o[7] = p.y + h * 9
			for i in 8: t.o[q * 8 + i] = o[i]
			for i in range(maxi(0, int((p.x - ex) / C)), mini(N - 1, floori((p.x + ex) / C)) + 1): for j in range(maxi(0, int((p.z - ez) / C)), mini(N - 1, floori((p.z + ez) / C)) + 1):
				if o[3] > 0 and not _touch(o, 0, (i + .5) * C, (j + .5) * C, C / 2 + M): continue
				if cells[j * N + i] == null: cells[j * N + i] = []
				cells[j * N + i].append(q)
			q += 1
	for w in W.size() / 8:
		var i := w * 8; var ex := M + absf(W[i + 2] * W[i + 4]) + absf(W[i + 3] * W[i + 5]); var ez := M + absf(W[i + 2] * W[i + 5]) + absf(W[i + 3] * W[i + 4])
		for a in range(maxi(0, floori((W[i] - ex) / C)), mini(N - 1, floori((W[i] + ex) / C)) + 1): for b in range(maxi(0, floori((W[i + 1] - ez) / C)), mini(N - 1, floori((W[i + 1] + ez) / C)) + 1):
			if cells[b * N + a] == null: cells[b * N + a] = []
			cells[b * N + a].append(q)
		q += 1
	t.start.resize(N * N + 1)
	for i in N * N:
		t.start[i] = t.ids.size()
		if cells[i] != null: t.ids.append_array(PackedInt32Array(cells[i]))
	t.start[N * N] = t.ids.size(); return t
func _keep(k: Vector2i, t: Tile) -> Tile:
	tiles[k] = t; t.used = clock
	if gone.has(k): for i in gone[k]: _off(t, i)
	if told: _give(k)
	return t
func _off(t: Tile, i: int) -> void: t.o[i * 8 + 6] = 1e9; t.o[i * 8 + 7] = -1e9; t.bad = true
func ask(k: Vector2i) -> Tile: # the tile if it is there, otherwise it comes in a moment
	var t: Tile = tiles.get(k)
	if t != null or wait.has(k): return t
	var out := [null]; var W := _walls(k); wait[k] = [WorkerThreadPool.add_task(func() -> void: out[0] = _build(k, W)), out]; return null
func renew(k: Vector2i) -> void: old[k] = 1 # walls of a temple broke; until the tile is ready the old one counts
func _renew() -> void:
	for k in redo.keys(): if WorkerThreadPool.is_task_completed(redo[k][0]): WorkerThreadPool.wait_for_task_completion(redo[k][0]); _keep(k, redo[k][1][0]); redo.erase(k)
	for k in old.keys():
		if wait.has(k) or redo.has(k): continue
		old.erase(k); if not tiles.has(k): continue
		var out := [null]; var W := _walls(k); redo[k] = [WorkerThreadPool.add_task(func() -> void: out[0] = _build(k, W)), out]
func tile(k: Vector2i) -> Tile: # the tile right now
	var t: Tile = tiles.get(k)
	if t != null: return t
	if not wait.has(k): return _keep(k, _build(k, _walls(k)))
	WorkerThreadPool.wait_for_task_completion(wait[k][0]); t = wait[k][1][0]; wait.erase(k); return _keep(k, t)
func at(x: float, z: float) -> Vector2i: return Vector2i(floori(x / T), floori(z / T))
func update(dt: float) -> void:
	clock += dt; wt -= dt
	if not wait.is_empty(): for k in wait.keys(): if WorkerThreadPool.is_task_completed(wait[k][0]): tile(k)
	if not falls.is_empty(): _falling(dt)
	if not old.is_empty() or not redo.is_empty(): _renew()
	if told and not Map.nat.knows_tiles(): _tell() # temple.gd took one away
	if wt > 0: return
	wt = .5; _wrecks()
	if tiles.size() > MOST: # the ones nobody used for the longest time go; what fell there is in `gone`
		var K := tiles.keys(); if told: for k in K: tiles[k].used = maxf(tiles[k].used, Map.nat.tile_used(k))
		K.sort_custom(func(a, b): return tiles[a].used < tiles[b].used)
		for i in tiles.size() - MOST * 4 / 5: tiles.erase(K[i]); if told: Map.nat.drop_tile(K[i])

# ---------------- things that fall over ----------------
func _lay(X: Transform3D, a: float, k: float) -> Transform3D: # a tree on its way down in direction a, k from 0 to 1
	return Transform3D(Basis(Vector3(cos(a), 0, -sin(a)), k * 1.5) * X.basis, X.origin + Vector3(0, .15 * k, 0))
func _heap(n: Node3D, X: Transform3D, i: int) -> void: # what is left of a house: broken walls around a heap of rubble
	if Models.rubble == null: var b := BoxMesh.new(); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1.0; b.material = m; Models.rubble = b
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = Models.rubble; mm.instance_count = 78; var r := RandomNumberGenerator.new(); r.seed = i + 1; var w := X.basis.x.length(); var d := X.basis.z.length(); var B := X.basis.orthonormalized()
	for k in 78:
		var p: Vector3; var s: Vector3; var e := B; var c := r.randf_range(.3, .55)
		if k < 28: # the walls, side by side
			var f := (k % 7 + .5) / 7.0 - .5; var h := r.randf_range(.3, 2.3) * (1.3 if k % 7 in [0, 6] else .8); var side := k / 7; p = Vector3(f * w, h / 2, d / 2 * (1 if side else -1)) if side < 2 else Vector3(w / 2 * (1 if side == 2 else -1), h / 2, f * d); s = Vector3(w / 7, h, .3) if side < 2 else Vector3(.3, h, d / 7); c = r.randf_range(.5, .62)
		else: var q := pow(r.randf(), .8); var a := r.randf() * TAU; p = Vector3(cos(a) * w * .52 * q, (1 - q) * 1.0 + .15, sin(a) * d * .55 * q); s = Vector3(r.randf_range(.4, 2.2), r.randf_range(.15, .5), r.randf_range(.3, 1.3)); e = B * Basis.from_euler(Vector3(r.randf_range(-.4, .4), r.randf() * TAU, r.randf_range(-.4, .4)))
		mm.set_instance_transform(k, Transform3D(e * Basis.from_scale(s), X.origin + Vector3(0, .35, 0) + B * p)); mm.set_instance_color(k, Color(c * 1.1, c * .55, c * .42) if k >= 28 and k % 3 == 0 else Color(c, c * .95, c * .87)) # roof tiles
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.visibility_range_end = 1500; n.add_child(o)
func change(k: Vector2i, i: int, f := 1.0, n = null) -> void: # show it, if that tile is drawn
	if n == null: n = g.world.deco.get(k)
	if n == null or not n.has_meta("deco"): return
	var t: Tile = tiles.get(k); if t == null: return
	var S: Dictionary = n.get_meta("deco"); var a: float = gone[k][i]
	if i < t.nt: g.world.lay(S.tr, i, _lay(S.x.tr[i], a, f))
	elif i < t.nt + S.x.pa.size(): g.world.lay(S.pa, i - t.nt, _lay(S.x.pa[i - t.nt], a, f))
	elif i < t.nt + t.np: i -= t.nt + S.x.pa.size(); g.world.lay(S.co, i, _lay(S.x.co[i], a, f))
	else: i -= t.nt + t.np; S.ho.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), S.x.ho[i].origin)); _heap(n, S.x.ho[i], i)
func drawn(k: Vector2i, n: Node3D) -> void: # world.gd has just drawn this tile again
	if gone.has(k): tile(k); for i in gone[k]: change(k, i, 1.0, n)
func fall(k: Vector2i, i: int, a: float) -> void:
	if not gone.has(k): gone[k] = {}
	if gone[k].has(i): return
	gone[k][i] = a; var t := tile(k); var p := Map.local(k.x * T + t.o[i * 8], k.y * T + t.o[i * 8 + 1], t.o[i * 8 + 6]); var tree := t.o[i * 8 + 3] < 0; _off(t, i); if told: _give(k)
	stats["tree" if tree else "house"] += 1
	if not g.near_cam(p, 900): change(k, i); return
	if tree: falls.append([k, i, 0.0]); for n in 5: g.fx.emit(0, p + g.fx.rv(1), g.fx.rv(1.5) + Vector3(0, 1.5, 0), 2.2, .8, 3.2, Color(.5, .44, .33, .4), 1.2); return
	change(k, i); g.fx.sfx("boom", p, .7)
	for n in 26: g.fx.emit(0, p + g.fx.rv(6) * Vector3(1, .3, 1) + Vector3(0, 2, 0), g.fx.rv(3) + Vector3(0, 2, 0), randf_range(4, 9), 2, 8, Color(.5, .46, .4, .55), .9, .2)
func _falling(dt: float) -> void:
	for f in falls: f[2] = minf(1.0, f[2] + dt * (.6 + 2.6 * f[2])); change(f[0], f[1], f[2])
	falls = falls.filter(func(f): return f[2] < 1)
func _hurt(k: Vector2i, i: int, d: float, p: Vector3) -> void: # a house, or the wall of a temple hit at p
	if tiles.has(k) and i >= tiles[k].nw: g.world.temple.hit(p, d, 1.0, false); return
	var id := Vector3i(k.x, k.y, i); hurt[id] = hurt.get(id, 0.0) + d
	if hurt[id] > HOUSE: hurt.erase(id); fall(k, i, 0.0)
func blast(p: Dictionary) -> void: # a big explosion brings down houses and trees next to it
	var w: Dictionary = p.w; var r: float = w.splash; if r < 9 or p.pos.y > Map.gh(p.pos) + 30: return
	var x: float = p.pos.x + Map.ox; var z: float = p.pos.z + Map.oz; g.world.temple.hit(p.pos, w.dmg * Map.meta.DMUL[w.dt].struct, r, true)
	for i in range(floori((x - r) / T), floori((x + r) / T) + 1): for j in range(floori((z - r) / T), floori((z + r) / T) + 1):
		var k := Vector2i(i, j); var t := ask(k); if t == null: continue
		for q in t.nw:
			if t.o[q * 8 + 6] > 1e8: continue
			var dx := t.o[q * 8] + i * T - x; var dz := t.o[q * 8 + 1] + j * T - z; var d := sqrt(dx * dx + dz * dz)
			if t.o[q * 8 + 3] < 0:
				if d < r * .45: fall(k, q, atan2(dx, dz))
			elif d - t.o[q * 8 + 2] < r: _hurt(k, q, w.dmg * Map.meta.DMUL[w.dt].struct * clampf(1 - (d - t.o[q * 8 + 2]) / r, 0, 1), p.pos)

# ---------------- wrecks ----------------
func _wrecks() -> void:
	wk = {}
	for w in g.wr.list:
		if w.how != "burn" or not is_instance_valid(w.n) or not w.n is MeshInstance3D or w.n.mesh == null: continue
		var A: AABB = w.n.mesh.get_aabb(); var k := .45 if w.has("heli") else 1.0; var f: Vector3 = w.n.basis.z; var l := maxf(.01, Vector2(f.x, f.z).length()); var x: float = w.n.position.x + Map.ox; var z: float = w.n.position.z + Map.oz # of an aircraft only the middle counts
		var q := [PackedFloat64Array([x, z, A.size.x / 2 * k, A.size.z / 2 * k, f.z / l, f.x / l, w.n.position.y - 1, w.n.position.y + 2]), w]; var e: float = maxf(q[0][2], q[0][3]) + M
		for i in range(floori((x - e) / WC), floori((x + e) / WC) + 1): for j in range(floori((z - e) / WC), floori((z + e) / WC) + 1):
			if wk.has(Vector2i(i, j)): wk[Vector2i(i, j)].append(q)
			else: wk[Vector2i(i, j)] = [q]

# ---------------- ground units ----------------
func _size(u: Ent) -> void: # half width, how far the round ends are from the middle, and does it knock trees over
	var k := "%s/%s/%d" % [u.fac, u.type, u.gen]
	if not dims.has(k):
		var a: AABB = u.m.root.mesh.get_aabb() if u.m.root is MeshInstance3D and u.m.root.mesh != null else AABB(Vector3(-1.7, 0, -3.5), Vector3(3.4, 2, 7)); var w := clampf(a.size.x / 2, .5, 2.0); dims[k] = [.5, 0.0, false] if u.kin == "inf" else [w, maxf(0.0, minf(a.size.z / 2, 6.0) - w), u.m.get("tracked", false) or u.kin in ["tank", "spg", "mlrs", "tel", "kam"]]
	u.hw = dims[k][0]; u.hl = dims[k][1]; u.heavy = dims[k][2]
func ground(u: Ent, dt: float) -> void: # called after a move, when u.ct has run out: pushes the unit out of whatever it drove into
	var near: bool = u.is_player or g.near_cam(u.pos, 1500); var road := u.paved(); dt = maxf(dt, u.cd - u.ct); u.cd = 0.0 if near else .15 if road else .1; u.ct = u.cd # far from the camera a look now and then is enough
	var x := u.pos.x + Map.ox; var z := u.pos.z + Map.oz; if absf(x - u.cx) + absf(z - u.cz) < .02: return # parked
	if u.hw == 0: _size(u)
	var fx := sin(u.yaw); var fz := cos(u.yaw); var push := Vector3.ZERO; var reach := u.hw + u.hl; var n := 1 if u.hl == 0 else 2
	if cpp and u.thru <= 0 and (n == 1 or wk.is_empty() or not wk.has(Vector2i(floori(x / WC), floori(z / WC)))):
		var s: int = Map.nat.free_at(x, z, u.pos.y, u.hw, u.hl, near, near or not road, clock)
		if s > 0:
			if s == 2: u.ct = .05; u.cd = .05
			if u.bump > 0: u.bump = maxf(0, u.bump - dt * .5)
			u.cx = x; u.cz = z; return
	if u.thru > 0: u.thru -= dt
	var k := Vector2i(floori(x / T), floori(z / T)); var t: Tile = tiles.get(k)
	if t == null and (near or not road): t = ask(k) # nothing stands on a road, so nobody has to look
	if t != null:
		var lx := x - k.x * T; var lz := z - k.y * T; var c := mini(N - 1, int(lz / C)) * N + mini(N - 1, int(lx / C)); t.used = clock
		if near and t.start[c] == t.start[c + 1] and not bt.has(k): u.ct = .05; u.cd = .05 # open ground
		for q in range(t.start[c], t.start[c + 1]):
			var i := t.ids[q] * 8; var dx := lx - t.o[i]; var dz := lz - t.o[i + 1]
			if t.o[i + 3] < 0: # a tree: under the tracks it falls, a light vehicle has to squeeze past, soldiers walk around it
				if n == 1 or t.o[i + 6] > 1e8 or dx * dx + dz * dz > (reach + 1) * (reach + 1) or absf(dx * fz - dz * fx) > u.hw + t.o[i + 2] or absf(dx * fx + dz * fz) > reach + t.o[i + 2]: continue
				if u.heavy: fall(k, t.ids[q], u.yaw + (0.0 if u.speed >= 0 else PI) + randf_range(-.4, .4)); u.speed *= .7 if t.o[i + 4] >= FELL else .85
				else: u.speed = clampf(u.speed, -u.d.spd * .3, u.d.spd * .3)
			elif t.o[i + 6] < (1e8 if t.ids[q] < t.nw else u.pos.y + 2.5):
				var p := _out(t.o, i, lx, lz, fx, fz, u.hw, u.hl, n); if p != Vector3.ZERO: lx += p.x; lz += p.z; push += p
	if bt.has(k):
		for b in bc.get(Vector2i(floori(x / C), floori(z / C)), []):
			var i: int = b * 8; if bo[i + 6] > u.pos.y + 2.5 or bo[i + 7] < u.pos.y + .6: continue
			push += _out(bo, i, x + push.x, z + push.z, fx, fz, u.hw, u.hl, n)
	if u.thru > 0:
		if push != Vector3.ZERO: u.thru = maxf(u.thru, .3)
		u.cx = x; u.cz = z; return
	if n == 2 and not wk.is_empty():
		for q in wk.get(Vector2i(floori(x / WC), floori(z / WC)), []):
			var p := _out(q[0], 0, x + push.x, z + push.z, fx, fz, u.hw, u.hl, 2); if p == Vector3.ZERO: continue
			if u.heavy: _shove(q, p * -.9); u.speed = clampf(u.speed, -2.5, 2.5) # a tank pushes it aside, slowly
			else: push += p
	if push != Vector3.ZERO: _bump(u, push, fx, fz, dt); x += push.x; z += push.z; u.pos.x += push.x; u.pos.z += push.z
	elif u.bump > 0: u.bump = maxf(0, u.bump - dt * .5)
	u.cx = u.pos.x + Map.ox; u.cz = u.pos.z + Map.oz
func _out(o, i: int, x: float, z: float, fx: float, fz: float, r: float, hl: float, n: int) -> Vector3: # the shortest way out of a box for the front and the back end
	var c: float = o[i + 4]; var s: float = o[i + 5]; var ax: float = o[i + 2] + r; var az: float = o[i + 3] + r; var dx: float = x - o[i]; var dz: float = z - o[i + 1]
	if dx * dx + dz * dz > (ax + az + hl) * (ax + az + hl): return Vector3.ZERO
	var X := dx * c - dz * s; var Z := dx * s + dz * c; var FX := (fx * c - fz * s) * hl; var FZ := (fx * s + fz * c) * hl; var mx := 0.0; var mz := 0.0
	for e in n:
		var px := X + mx + (FX if e == 0 else -FX); var pz := Z + mz + (FZ if e == 0 else -FZ); var gx := ax - absf(px); var gz := az - absf(pz)
		if gx <= 0 or gz <= 0: continue
		if gx < gz: mx += gx if px > 0 else -gx
		else: mz += gz if pz > 0 else -gz
	return Vector3(mx * c + mz * s, 0, -mx * s + mz * c) if mx != 0 or mz != 0 else Vector3.ZERO
func _bump(u: Ent, p: Vector3, fx: float, fz: float, dt: float) -> void: # lose the speed that goes into the wall, turn along it
	var l := sqrt(p.x * p.x + p.z * p.z); var into := -(p.x * fx + p.z * fz) / l * signf(u.speed + .001); if into <= 0: return
	var top: float = u.d.spd * maxf(.12, 1 - into); u.speed = clampf(u.speed, -top, top); u.av_t = 0.0
	if u.hl > 0 and into < .97: u.yaw += (1.0 if p.x * fz - p.z * fx > 0 else -1.0) * minf(1.0, absf(u.speed) * .15 + .2) * into * dt * signf(u.speed + .001)
	if u.is_player: return
	if absf(u.cx - u.bx) + absf(u.cz - u.bz) > 7: u.bx = u.cx; u.bz = u.cz; u.bump = 0.0
	u.bump += dt; if u.bump > LET: u.bump = 0.0; u.thru = 5.0; stats.let += 1
func _shove(q: Array, d: Vector3) -> void:
	if not is_instance_valid(q[1].n): return # the wreck was cleared away meanwhile
	var n: Node3D = q[1].n
	var h := Map.gh(n.position); n.position += d; n.position.y += Map.gh(n.position) - h; q[0][0] += d.x; q[0][1] += d.z

# ---------------- steering: AI drivers go around what they would hit ----------------
func steer(u: Ent, des: float, far: float, road: bool) -> void: # des: where the driver wants to go, far: how far that is. Sets u.av, the way to turn to, INF for des; called when u.av_t has run out
	var near: bool = g.near_cam(u.pos, 1500); u.av_t = randf_range(.2, .3) if near else randf_range(.45, .6); u.av = INF
	if u.thru > 0 or u.speed < .3 and far < 5: return
	var x := u.pos.x + Map.ox; var z := u.pos.z + Map.oz; var k := at(x, z); if road and wk.is_empty() and not bt.has(k): return
	if u.hw == 0: _size(u)
	var D := minf(far, clampf(u.d.spd * 1.8, 12, 34)); var r := u.hw + .7; if not _ray(x, z, sin(des), cos(des), D, r, u, road): u.av_s *= .8; return
	var L := _ways(x, z, des, r + .5); if absf(u.av_s) > .3 and absf(L[0] - L[1]) < 1.6: L = [L[0], L[0]] if u.av_s < 0 else [L[1], L[1]] # stay on the side it began with
	elif absf(L[1]) < absf(L[0]): L = [L[1], L[0]]
	var first := hd; var pick: float = L[0]
	for w in L:
		var a: float = des + w; var q := Vector2(x + sin(a) * 14, z + cos(a) * 14)
		if Map.height(q.x, q.y) > .6 and not (_ray(x, z, sin(a), cos(a), minf(D, first + 6), r - .4, u, road)): pick = w; break
	u.av_s = 1.0 if pick > 0 else -1.0; u.av = des + pick
func _ways(x: float, z: float, des: float, r: float) -> Array: # past the left and the right corner of the box in hb, as turns from des
	var c := hb[4]; var s := hb[5]; var dx := x - hb[0]; var dz := z - hb[1]; var X := dx * c - dz * s; var Z := dx * s + dz * c; var hx := hb[2] + r; var hz := hb[3] + r; var lo := 9.0; var up := -9.0
	if absf(X) < hx + .1 and absf(Z) < hz + .1: # right at the wall: along it, a little away from it
		var side := absf(X) - hb[2] > absf(Z) - hb[3]; var nx := signf(X) if side else 0.0; var nz := 0.0 if side else signf(Z); var L := []
		for q in [-1.0, 1.0]: var wx: float = (nz * q if not side else 0.0) + nx * .25; var wz: float = (nx * q if side else 0.0) + nz * .25; L.append(angle_difference(des, atan2(wx * c + wz * s, -wx * s + wz * c)))
		L.sort(); return L
	for i in 4: var px := (hx if i & 1 else -hx) - X; var pz := (hz if i & 2 else -hz) - Z; var a := angle_difference(des, atan2(px * c + pz * s, -px * s + pz * c)); lo = minf(lo, a); up = maxf(up, a)
	return [lo, up]
func _ray(x: float, z: float, dx: float, dz: float, D: float, r: float, u: Ent, road := false) -> bool: # does a unit of this width hit a house, a building or a wreck within D? fills hd and hb
	hd = D; hs = 0; if cpp and (wk.is_empty() or u.heavy or u.hl <= 0) and Map.nat.free_ray(x, z, dx, dz, D, r, u.pos.y, road): return false
	var s := 5.0; var last := Vector2i(1 << 30, 0); var lw := last; var y := u.pos.y
	while true:
		var px := x + dx * minf(s, D); var pz := z + dz * minf(s, D); var k := Vector2i(floori(px / T), floori(pz / T)); var c := Vector2i(floori(px / C), floori(pz / C))
		if c != last:
			last = c
			if not road:
				var t := ask(k)
				if t != null: var i := (c.y - k.y * N) * N + c.x - k.x * N; for q in range(t.start[i], t.start[i + 1]): var o := t.ids[q] * 8; if t.o[o + 3] > 0 and t.o[o + 6] < (1e8 if t.ids[q] < t.nw else y + 2.5) and _slab(t.o, o, x - k.x * T, z - k.y * T, dx, dz, r): hs = 2; hb[0] += k.x * T; hb[1] += k.y * T
			if bt.has(k): for b in bc.get(c, []): if bo[b * 8 + 6] < y + 2.5 and bo[b * 8 + 7] > y + .6 and _slab(bo, b * 8, x, z, dx, dz, r): hs = 1
		if u.hl > 0 and not u.heavy and not wk.is_empty():
			var q := Vector2i(floori(px / WC), floori(pz / WC))
			if q != lw: lw = q; for w in wk.get(q, []): if _slab(w[0], 0, x, z, dx, dz, r): hs = 3
		if s >= D: return hs > 0
		s += 12.0
	return false
func _slab(o, i: int, x: float, z: float, dx: float, dz: float, r: float) -> bool: # a flat ray against a box that is r larger; keeps the nearest one
	var c: float = o[i + 4]; var s: float = o[i + 5]; var px: float = x - o[i]; var pz: float = z - o[i + 1]; var X := px * c - pz * s; var Z := px * s + pz * c; var U := dx * c - dz * s; var V := dx * s + dz * c; var hx: float = o[i + 2] + r; var hz: float = o[i + 3] + r
	var t0 := -1e9; var t1 := 1e9
	if absf(U) > 1e-6: var a := (-hx - X) / U; var b := (hx - X) / U; t0 = minf(a, b); t1 = maxf(a, b)
	elif absf(X) > hx: return false
	if absf(V) > 1e-6: var a := (-hz - Z) / V; var b := (hz - Z) / V; t0 = maxf(t0, minf(a, b)); t1 = minf(t1, maxf(a, b))
	elif absf(Z) > hz: return false
	if t0 >= t1 or t1 <= 0 or t0 >= hd: return false
	if t0 < 0 and (X * U if absf(X) - hx > absf(Z) - hz else Z * V) >= 0: return false # beside the wall already and not turned towards it
	hd = maxf(t0, 0); hb = PackedFloat64Array([o[i], o[i + 1], o[i + 2], o[i + 3], c, s, o[i + 6], o[i + 7]]); return true

# ---------------- free places ----------------
func room(p: Vector3, r: float, air := false) -> bool: # room for a unit; aircraft also want no trees and nothing overhead
	var x := p.x + Map.ox; var z := p.z + Map.oz; var y := Map.gh(p)
	for i in range(floori((x - r) / T), floori((x + r) / T) + 1): for j in range(floori((z - r) / T), floori((z + r) / T) + 1):
		var k := Vector2i(i, j); var t := ask(k); if t == null: continue
		var lx := x - i * T; var lz := z - j * T; var seen := {}
		for a in range(maxi(0, floori((lx - r) / C)), mini(N - 1, floori((lx + r) / C)) + 1): for b in range(maxi(0, floori((lz - r) / C)), mini(N - 1, floori((lz + r) / C)) + 1):
			for q in range(t.start[b * N + a], t.start[b * N + a + 1]):
				var o := t.ids[q] * 8; if t.o[o + 6] > (1e8 if air or t.ids[q] < t.nw else y + 2.5): continue
				if t.o[o + 3] < 0:
					if air and Vector2(lx - t.o[o], lz - t.o[o + 1]).length() < r + t.o[o + 4] * 2: return false
				elif _out(t.o, o, lx, lz, 0, 0, r, 0, 1) != Vector3.ZERO: return false
	var e := maxf(0, r - M) + .01
	for i in range(floori((x - e) / C), floori((x + e) / C) + 1): for j in range(floori((z - e) / C), floori((z + e) / C) + 1):
		for b in bc.get(Vector2i(i, j), []): if bo[b * 8 + 7] > y + .6 and (air or bo[b * 8 + 6] < y + 2.5) and _out(bo, b * 8, x, z, 0, 0, r, 0, 1) != Vector3.ZERO: return false
	return true
func open(p: Vector3, r: float, air := false) -> Vector3: # the nearest free place, or p itself when there is none
	if p == Vector3.INF or room(p, r, air): return p
	for i in range(1, 90): var a := i * 2.4; var q := p + Vector3(cos(a), 0, sin(a)) * (4.0 + i * 1.3); if Map.gh(q) > 1 and not Map.wet(q) and room(q, r, air): q.y = p.y - Map.gh(p) + Map.gh(q); return q
	return p
func goal(u: Ent) -> void: # nobody drives or lands inside a building
	if u.goal != Vector3.INF and u.dom != "sea": u.goal = open(u.goal, 14.0 if u.dom == "heli" else 3.5, u.dom == "heli")

# ---------------- shells, missiles and bombs ----------------
func shot(p: Dictionary, a: Vector3, b: Vector3, h: float) -> Vector3: # where this step's path meets something first, or INF. h: ground height at b
	if cpp and Map.nat.free_path(a, b, h, clock): hs = 0; hi = -1; return Vector3.INF
	var x := a.x + Map.ox; var z := a.z + Map.oz; var kb := Vector2i(floori((b.x + Map.ox) / T), floori((b.z + Map.oz) / T)); var ka := Vector2i(floori(x / T), floori(z / T)); var low := minf(a.y, b.y); var base: bool = (bt.has(kb) and low < bt[kb]) or (bt.has(ka) and low < bt[ka])
	hs = 0; hi = -1; if low > h + TALL and not base: return Vector3.INF
	var d := b - a; hd = 1.0; var n := ceili(sqrt(d.x * d.x + d.z * d.z) / 12.0); var last := Vector2i(1 << 30, 0); var own: bool = p.owner is Ent and not p.owner.unit or p.has("base"); var fat := 0.0 if p.w.k == "bullet" else .25
	for s in n + 1:
		var f := float(s) / maxi(n, 1); var px := x + d.x * f; var pz := z + d.z * f; var c := Vector2i(floori(px / C), floori(pz / C)); if c == last: continue
		last = c; var k := Vector2i(floori(px / T), floori(pz / T))
		if base: for q in bc.get(c, []): if not (own and be[q].team == p.team) and _cut(bo, q * 8, x, z, a.y, d, INF if be[q].alive else be[q].pos.y + RUIN): hs = 1; hi = q # a launcher in a base fires over its own roofs
		var t: Tile = tiles.get(k); if t == null: if low < h + TALL: ask(k)
		if t == null: continue
		t.used = clock
		var i := (c.y - k.y * N) * N + c.x - k.x * N; var lx := x - k.x * T; var lz := z - k.y * T
		for q in range(t.start[i], t.start[i + 1]):
			var o := t.ids[q] * 8; if t.o[o + 6] > 1e8 or t.o[o + 7] + 6 < low: continue
			if t.o[o + 3] < 0:
				if t.o[o + 4] < FELL: continue
				var tx := t.o[o] - lx; var tz := t.o[o + 1] - lz; var l := d.x * d.x + d.z * d.z; if l < .01: continue
				var m := clampf((tx * d.x + tz * d.z) / l, 0, 1); var y := a.y + d.y * m; var r := t.o[o + 2] + fat
				if m >= hd or m <= 0 or y > t.o[o + 7] or y < t.o[o + 6] - 1: continue
				tx -= d.x * m; tz -= d.z * m; if tx * tx + tz * tz < r * r: hd = m; hs = 2; hk = k; hi = t.ids[q]
			elif _cut(t.o, o, lx, lz, a.y, d, INF): hs = 2; hk = k; hi = t.ids[q]
	return a + d * hd if hs > 0 else Vector3.INF
func _cut(o, i: int, x: float, z: float, y: float, d: Vector3, ruin: float) -> bool: # a path that enters the box from outside; one that begins inside may leave, or a gun against a wall could not fire
	var c: float = o[i + 4]; var s: float = o[i + 5]; var px: float = x - o[i]; var pz: float = z - o[i + 1]; var t0 := 0.0; var t1 := hd; var top: float = minf(o[i + 7], ruin)
	var P := [px * c - pz * s, px * s + pz * c, y]; var V := [d.x * c - d.z * s, d.x * s + d.z * c, d.y]; var lo := [-o[i + 2], -o[i + 3], o[i + 6]]; var up := [o[i + 2], o[i + 3], top]
	for k in 3:
		if absf(V[k]) < 1e-6:
			if P[k] < lo[k] or P[k] > up[k]: return false
			continue
		var a: float = (lo[k] - P[k]) / V[k]; var b: float = (up[k] - P[k]) / V[k]; t0 = maxf(t0, minf(a, b)); t1 = minf(t1, maxf(a, b))
	if t0 <= 0 or t0 >= t1: return false
	hd = t0; return true
func strike(p: Dictionary) -> void: # the projectile has arrived at what shot() found
	if hs == 1: var e: Ent = be[hi]; g.impact(p, e if e.alive and e.team != p.team else null, "ground"); return
	var k := hk; var i := hi; var w: Dictionary = p.w; var t: Tile = tiles.get(k); g.impact(p, null, "ground"); if t == null or gone.get(k, {}).has(i): return
	if t.o[i * 8 + 3] < 0:
		if w.splash >= 4: fall(k, i, atan2(p.vel.x, p.vel.z))
	elif w.splash < 9: _hurt(k, i, w.dmg * Map.meta.DMUL[w.dt].struct, p.pos) # bigger ones are done in blast()
func ray(o: Vector3, d: Vector3, t: float, from: float) -> float: # the crosshair rests on a wall instead of the ground behind it
	var s := from
	while s < minf(t, 1500):
		var e := minf(minf(s + 60, t), 1500); var a := o + d * s; var b := o + d * e; var q := shot({owner = null, team = -1, w = {k = "bullet"}}, a, b, Map.gh(b)); if q != Vector3.INF: return o.distance_to(q)
		s = e
	return t

# ---------------- aircraft, drones, ships ----------------
func _air(p: Vector3, r: float) -> bool: # is an aircraft of this size in something? fills hs, hb
	var x := p.x + Map.ox; var z := p.z + Map.oz; var k := at(x, z); var c := Vector2i(floori(x / C), floori(z / C)); hs = 0
	if bt.has(k) and p.y < bt[k] + r:
		for b in bc.get(c, []):
			var i: int = b * 8; var top := bo[i + 7] if be[b].alive else minf(bo[i + 7], be[b].pos.y + RUIN); if p.y - r > top or p.y + r < bo[i + 6]: continue
			if _out(bo, i, x, z, 0, 0, r, 0, 1) != Vector3.ZERO: hs = 1; hi = b; hb = bo.slice(i, i + 8); hb[7] = top; return true
	var t := ask(k); if t == null: return false
	t.used = clock
	var n := (c.y - k.y * N) * N + c.x - k.x * N; var lx := x - k.x * T; var lz := z - k.y * T
	for q in range(t.start[n], t.start[n + 1]):
		var i := t.ids[q] * 8; if t.o[i + 6] > 1e8: continue
		if t.o[i + 3] < 0:
			var dx := lx - t.o[i]; var dz := lz - t.o[i + 1]; var s := t.o[i + 4] * 2.0 + r; if dx * dx + dz * dz > s * s or p.y - r > t.o[i + 7] + t.o[i + 4] * 2.5: continue
			hs = 3; hk = k; hi = t.ids[q]; hb = PackedFloat64Array([t.o[i] + k.x * T, t.o[i + 1] + k.y * T, .5, .5, 1, 0, t.o[i + 6], t.o[i + 7]]); return true
		elif p.y - r < t.o[i + 7] and (t.ids[q] < t.nw or p.y + r > t.o[i + 6]) and _out(t.o, i, lx, lz, 0, 0, r, 0, 1) != Vector3.ZERO: hs = 2; hk = k; hi = t.ids[q]; hb = PackedFloat64Array([t.o[i] + k.x * T, t.o[i + 1] + k.y * T, t.o[i + 2], t.o[i + 3], t.o[i + 4], t.o[i + 5], t.o[i + 6], t.o[i + 7]]); return true
	return false
func roof(p: Vector3) -> float: # the highest base building or temple over or under a point, -INF without one
	var x := p.x + Map.ox; var z := p.z + Map.oz; var h := -INF; var W = g.world.temple.by.get(at(x, z))
	if W != null: for i in range(0, W.size(), 8): if W[i + 7] > h and _out(W, i, x - floorf(x / T) * T, z - floorf(z / T) * T, 0, 0, 5.0, 0, 1) != Vector3.ZERO: h = W[i + 7]
	if not bt.has(at(x, z)): return h
	for b in bc.get(Vector2i(floori(x / C), floori(z / C)), []): if bo[b * 8 + 7] > h and _out(bo, b * 8, x, z, 0, 0, 5.0, 0, 1) != Vector3.ZERO: h = bo[b * 8 + 7]
	return h
func jet(u: Ent, dt: float) -> void: # only called close to the ground
	if _air(u.pos, 2.0) or _air(u.pos - u.vel * dt * .5, 2.0): _crash(u)
func _crash(u: Ent) -> void:
	if hs == 1 and be[hi].alive: g.damage(be[hi], 250, null, u.pos)
	elif hs == 2: _hurt(hk, hi, 900, u.pos)
	elif hs == 3: fall(hk, hi, atan2(u.vel.x, u.vel.z))
	stats.crash += 1; u.vel *= .25; g.kill(u, null)
func heli(u: Ent, dt: float) -> void: # only called close to the ground
	if not u.is_player: # the AI pilot sees buildings and wooded slopes coming, brakes and climbs over them
		var y := maxf(roof(u.pos + u.vel * 1.2), maxf(roof(u.pos + u.vel * 2.5), roof(u.pos))) + 7
		if u.vel.x * u.vel.x + u.vel.z * u.vel.z > 400: y = maxf(y, maxf(Map.ghw(u.pos), maxf(Map.ghw(u.pos + u.vel * .6), Map.ghw(u.pos + u.vel * 1.5))) + 18)
		if u.pos.y < y: u.vel.y = maxf(u.vel.y, 11); var f := 1 - minf(1, dt * (2.5 if u.pos.y < y - 5 else 1.0)); u.vel.x *= f; u.vel.z *= f
	u.bump = maxf(0, u.bump - dt); if not _air(u.pos, 2.6): return
	var v := u.vel.length(); var flat := Vector2(u.vel.x, u.vel.z).length()
	if hs < 3 and u.pos.y > hb[7] - .3 and flat < 9 and u.vel.y > -8: u.pos.y = maxf(u.pos.y, hb[7] + 1.6); u.vel.y = maxf(0, u.vel.y); return # down on a roof
	if hs == 3 and (not u.is_player and v < 15 or u.pos.y > hb[7] + 2.6 and v < 15): return # leaves
	if v > 15: _crash(u); return
	var c := hb[4]; var s := hb[5]; var o := _out(hb, 0, u.pos.x + Map.ox, u.pos.z + Map.oz, 0, 0, 2.6, 0, 1); if hs == 3: o = Vector3(u.pos.x + Map.ox - hb[0], 0, u.pos.z + Map.oz - hb[1]).normalized() * .4
	u.pos += o; u.vel = o.normalized() * 3 + Vector3(0, u.vel.y * .3, 0) # the rotor touches: thrown back, badly damaged
	if u.bump <= 0: u.bump = 1.2; stats.touch += 1; g.damage(u, u.d.hp * (.15 if hs == 3 else .35), null); g.fx.boom(u.pos, 3)
func drone(e: Ent, dt: float) -> bool: # flew into something: the warhead goes off there
	if e.pos.y > Map.ghw(e.pos) + TALL and not bt.has(at(e.pos.x + Map.ox, e.pos.z + Map.oz)): return false
	var q := shot({owner = null, team = e.team, w = {k = "bullet"}}, e.pos - e.vel * dt, e.pos, Map.gh(e.pos)); if q == Vector3.INF: return false
	var hit: Ent = be[hi] if hs == 1 and be[hi].alive and be[hi].team != e.team else null; if hs == 1 and be[hi].team == e.team: return false # its own base
	e.pos = q; if hs == 2 and tiles[hk].o[hi * 8 + 3] > 0: _hurt(hk, hi, e.wp.dmg * Map.meta.DMUL[e.wp.dt].struct, q)
	if e.wp.dmg > 0: g.drn.detonate(e, hit)
	else: g.drn.lose(e, "flew into a wall")
	return true
func ship(u: Ent, n: Vector3, f: Vector3, k := 1.0) -> bool: # would the hull at n touch a quay, a pier or a moored vessel?
	if bt.is_empty() or not (bt.has(Vector2i(floori((n.x + f.x * 60 + Map.ox) / T), floori((n.z + f.z * 60 + Map.oz) / T))) or bt.has(Vector2i(floori((n.x + Map.ox) / T), floori((n.z + Map.oz) / T)))): return false
	for s in [62.0, 48.0, 32.0, 16.0, 0.0, -16.0, -32.0, -48.0, -60.0]:
		var x: float = n.x + f.x * s * k + Map.ox; var z: float = n.z + f.z * s * k + Map.oz
		for b in bc.get(Vector2i(floori(x / C), floori(z / C)), []):
			var i: int = b * 8; if bo[i + 6] > 6 or bo[i + 7] < -1: continue
			var o := _out(bo, i, x, z, 0, 0, (5.0 if absf(s) > 40 else 8.0) * k, 0, 1); if o != Vector3.ZERO and o.dot(f) * u.speed < -.3 * o.length() * absf(u.speed): return true # it may always back away
	return false
