extends Node3D
# The Khmer temples on the map (src/js/temples.js, models in src/js/detail_temples.js and detail_temples_b.js). They are scenery:
# nobody owns them. With the setting `temple` shells and bombs break them (hit()), otherwise nothing does. `by` holds their walls for collide.gd, tile for tile of 500 m: x, z in the tile, half width, half depth, cos, sin,
# bottom, top. What is above a doorway has its bottom in the air, so soldiers walk through. `marks` is what the close maps draw (sat.gd).
# Damage: a plan of squares of 2 m for every part. A square that took HOLD breaks down to a height that is kept in `cut`; the shader lowers the walls to
# it, roofs and beams over it fall, the walls for collide.gd are cut the same way, and blocks lie around.
const CELL := 2.0; const HOLD := 900.0 # three tank rounds, two bombs of 500 lb
const T := 500.0; const FAR := 14000.0; const M := 6.0 # M as in collide.gd
const STONE := {grey = Color(.51, .49, .459), pink = Color(.69, .541, .463), late = Color(.518, .329, .247), brick = Color(.61, .36, .263), water = Color(.15, .2, .15)}
const TINT := {grey = Vector3(.74, .905, .99), pink = Vector3.ONE}
var world; var parts: Array = []; var ways: Array = []; var by := {}; var marks := {}; var mat: ShaderMaterial; var cache := {}; var close := 1.0; var g; var block: ArrayMesh; var open_: Shader; var wet: ShaderMaterial # wet: the water of moats

func setup(w) -> void: # places and walls; the models come when the camera is near enough
	world = w; mat = ShaderMaterial.new(); mat.shader = load("res://scripts/stone.gdshader")
	for A in Map.meta.get("TEMPLES", []):
		for q in A.parts:
			var x: float = A.x + q[1]; var z: float = A.z + q[2]; var yaw := deg_to_rad(q[3]); var y := Map.height(x, z); parts.append({k = q[0], x = x, y = y, z = z, yaw = yaw, stone = A.stone, n = null, sol = Map.meta.TSOL[q[0]].sol, box = {}, cut = PackedFloat32Array(), dmg = PackedFloat32Array(), m = null, rub = null}); _boxes(parts[-1])
			for b in Map.meta.TSOL[q[0]].floor: var p := Vector2(b[0], b[1]).rotated(-yaw); _mark(x + p.x, z + p.y, b[2], b[3], yaw, STONE[STONE.keys()[int(b[4])]] * .8, y)
			for b in Map.meta.TSOL[q[0]].sol: var p := Vector2(b[0], b[1]).rotated(-yaw); if b[6] > 1.2: _mark(x + p.x, z + p.y, b[2], b[3], yaw, STONE[STONE.keys()[int(b[7])]] * (.95 + b[6] * .012), y + b[6])
		for q in A.ways:
			var a := Vector2(A.x + q[0], A.z + q[1]); var b := Vector2(A.x + q[2], A.z + q[3]); var d := (b - a).normalized(); var r := Vector2(d.y, -d.x); var L := a.distance_to(b); var W := {a = a, b = b, w = float(q[4]), stair = q[5] == "stair", stone = q[7], posts = [], gone = {}, box = {}, n = null, mm = [], nodes = [], x = (a.x + b.x) / 2, z = (a.y + b.y) / 2, tint = A.stone}; ways.append(W)
			var n := ceili(L / 40.0); for i in n: var c := a + d * L * (i + .5) / n; _mark(c.x, c.y, W.w / 2, L / n / 2, atan2(d.x, d.y), STONE[W.stone] * .85, 0)
			if q[6] > 0: for i in int(L / q[6]) + 1: for s in [-1.0, 1.0]: var c: Vector2 = a + d * i * float(q[6]) + r * s * (W.w / 2 + .3); var y := Map.height(c.x, c.y); W.posts.append(Vector3(c.x, y, c.y))
			_stand(W)
		for q in A.get("water", []): _water(A.x + q[0], A.z + q[1], q[2], q[3], q[4])
		for q in A.keep: world.zones.append([A.x + q[0], A.z + q[1], float(q[2]), float(q[3]), 1])
	for q in parts + ways: for k in q.box: _join(k)
	for A in Map.meta.get("TEMPLES", []): for q in A.keep: # finer ground, or the hill would show through floors and stairs
		var p0: Vector2i = world.piece(A.x + q[0] - q[2], A.z + q[1] - q[3]); var p1: Vector2i = world.piece(A.x + q[0] + q[2], A.z + q[1] + q[3])
		for i in range(p0.x, p1.x + 1): for j in range(p0.y, p1.y + 1): world.fine[Vector2i(i, j)] = 1
	for k in marks: marks[k].sort_custom(func(a, b): return a[7] < b[7]) # roofs over floors
func _water(x: float, z: float, hw: float, hd: float, y: float) -> void: # a sheet that reaches into the banks, like that of rivers
	if wet == null: wet = world.rmat.duplicate(); wet.shader = Shader.new(); wet.shader.code = world.rmat.shader.code.replace("VERTEX += NORMAL * (UV.x - 35.0 * smoothstep(1500.0, 5000.0, d));", "")
	var pm := PlaneMesh.new(); pm.size = Vector2(hw, hd) * 2; pm.subdivide_width = int(hw / 25); pm.subdivide_depth = int(hd / 25); var o := MeshInstance3D.new(); o.mesh = pm; o.material_override = wet; o.position = Vector3(x, y, z); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visibility_range_end = FAR; add_child(o); _mark(x, z, hw, hd, 0, STONE.water, y)
func at(x: float, z: float, r: float) -> Dictionary: # the temple whose middle is within r of a place
	var b := {}; for A in Map.meta.TEMPLES: var d := spot(A).distance_to(Vector2(x, z)); if d < r: r = d; b = A
	return b
func spot(A: Dictionary) -> Vector2: return Vector2(A.x + A.parts[0][1], A.z + A.parts[0][2]) # where its marker is on the maps
func _boxes(q: Dictionary) -> void: # the walls of a part as they are now
	q.box = {}; for b in q.sol:
		if q.cut.is_empty(): _put(q, b[0], b[1], b[2], b[3], b[5], b[6]); continue
		var i0 := _cell(b[0] - b[2] - q.x0); var i1 := _cell(b[0] + b[2] - q.x0 - .01); var j0 := _cell(b[1] - b[3] - q.z0); var j1 := _cell(b[1] + b[3] - q.z0 - .01); var whole := true
		for j in range(j0, j1 + 1): for i in range(i0, i1 + 1): if q.cut[j * q.nx + i] < b[6]: whole = false
		if whole: _put(q, b[0], b[1], b[2], b[3], b[5], b[6]); continue
		for j in range(j0, j1 + 1): for i in range(i0, i1 + 1):
			var c: float = q.cut[j * q.nx + i]; var top := minf(b[6], c); if c < b[6] and b[5] > 0 or top < 1.0: continue # tracks and boots get over low rubble
			var xa := maxf(b[0] - b[2], q.x0 + i * CELL); var xb := minf(b[0] + b[2], q.x0 + (i + 1) * CELL); var za := maxf(b[1] - b[3], q.z0 + j * CELL); var zb := minf(b[1] + b[3], q.z0 + (j + 1) * CELL); _put(q, (xa + xb) / 2, (za + zb) / 2, (xb - xa) / 2, (zb - za) / 2, b[5], top)
func _cell(d: float) -> int: return floori(d / CELL)
func _put(q: Dictionary, x: float, z: float, hw: float, hd: float, y0: float, y1: float) -> void: var p := Vector2(x, z).rotated(-q.yaw); _solid(q.box, q.x + p.x, q.z + p.y, hw, hd, q.yaw, q.y + y0, q.y + y1)
func _stand(W: Dictionary) -> void: W.box = {}; for i in W.posts.size(): if not W.gone.has(i): var p: Vector3 = W.posts[i]; _solid(W.box, p.x, p.z, .17, .17, 0, p.y - 1, p.y + 1.5)
func _join(k: Vector2i) -> void: # all walls of a tile, for collide.gd
	var a := PackedFloat32Array(); for q in parts + ways: if q.box.has(k): a.append_array(q.box[k])
	by[k] = a
func _solid(D: Dictionary, x: float, z: float, hw: float, hd: float, yaw: float, y0: float, y1: float) -> void:
	var c := cos(yaw); var s := sin(yaw); var ex := absf(hw * c) + absf(hd * s) + M; var ez := absf(hw * s) + absf(hd * c) + M
	for i in range(floori((x - ex) / T), floori((x + ex) / T) + 1): for j in range(floori((z - ez) / T), floori((z + ez) / T) + 1):
		var k := Vector2i(i, j); if not D.has(k): D[k] = PackedFloat32Array()
		D[k].append_array(PackedFloat32Array([x - i * T, z - j * T, hw, hd, c, s, y0, y1]))
func _mark(x: float, z: float, hw: float, hd: float, yaw: float, col: Color, top: float) -> void:
	var k := Vector2i(floori(x / T), floori(z / T)); if not marks.has(k): marks[k] = []
	marks[k].append([x - k.x * T, z - k.y * T, hw, hd, cos(yaw), sin(yaw), col, top])

# ---------------- damage ----------------
func hit(p: Vector3, d: float, r: float, big: bool) -> void: # d at the point p, less further away when it is a big explosion
	if not g.opt.v.temple or d < 25: return
	var x := p.x + Map.ox; var z := p.z + Map.oz
	for q in parts: if absf(q.x - x) + absf(q.z - z) < 160 + r: _strike(q, Vector2(x - q.x, z - q.z).rotated(q.yaw), p.y - q.y, d, r, big)
	for W in ways:
		var n: int = W.gone.size(); if W.posts.is_empty() or Geometry2D.get_closest_point_to_segment(Vector2(x, z), W.a, W.b).distance_to(Vector2(x, z)) > r + 8: continue
		for i in W.posts.size(): if not W.gone.has(i) and absf(p.y - W.posts[i].y) < r + 3: var l := Vector2(W.posts[i].x - x, W.posts[i].z - z).length(); if l < r and d * (pow(1 - l / r, 2) if big else 1.0) > 150: W.gone[i] = 1
		if W.gone.size() > n: _posts(W); var K: Array = W.box.keys(); _stand(W); _tell(K)
func _strike(q: Dictionary, a: Vector2, y: float, d: float, r: float, big: bool) -> void: # a: place in the model
	if q.cut.is_empty(): _plan(q)
	var new := 0; for j in range(maxi(0, _cell(a.y - r - q.z0)), mini(q.nz - 1, _cell(a.y + r - q.z0)) + 1): for i in range(maxi(0, _cell(a.x - r - q.x0)), mini(q.nx - 1, _cell(a.x + r - q.x0)) + 1):
		var e := Vector2(a.x - clampf(a.x, q.x0 + i * CELL, q.x0 + (i + 1) * CELL), a.y - clampf(a.y, q.z0 + j * CELL, q.z0 + (j + 1) * CELL)).length(); if e >= r: continue
		var k: int = j * q.nx + i; if q.cut[k] < 1.0: continue
		q.dmg[k] += d * (pow(1 - e / r, 2) if big else 1.0); if q.dmg[k] < HOLD: continue
		var much: float = q.dmg[k] / HOLD; q.dmg[k] = 0.0; var h := maxf(.35, y - .8) + randf() * 1.1; if h < 6.5: h = .35 + randf() * 1.6 / (much * much) if q.cut[k] > 90 else .35 # only a tower breaks off high up; a wall that is hit under the roof comes down
		if h < q.cut[k]: q.cut[k] = h; new += int(q.what[k] > 0)
	if new == 0: return
	_show(q); var K: Array = q.box.keys(); _boxes(q); _tell(K)
	var p := Vector3(q.x - Map.ox, q.y + clampf(y, 0, 20), q.z - Map.oz); var o := a.rotated(-q.yaw); p.x += o.x; p.z += o.y; if not g.near_cam(p, 1200): return
	g.fx.sfx("boom", p, .5); for n in mini(8 + new * 2, 30): g.fx.emit(0, p + g.fx.rv(minf(r, 6)) * Vector3(1, .3, 1), g.fx.rv(3) + Vector3(0, 2, 0), randf_range(4, 9), 2, 8, Color(.42, .39, .34, .45), .9, .2)
func _tell(K: Array) -> void: for k in K: _join(k); g.col.renew(k)
func _plan(q: Dictionary) -> void: # the plan of squares, and which of them have walls
	var a := Vector2(1e9, 1e9); var b := -a; for s in q.sol: a = a.min(Vector2(s[0] - s[2], s[1] - s[3])); b = b.max(Vector2(s[0] + s[2], s[1] + s[3]))
	q.x0 = a.x - CELL * .5; q.z0 = a.y - CELL * .5; q.nx = _cell(b.x - q.x0) + 1; q.nz = _cell(b.y - q.z0) + 1; q.cut.resize(q.nx * q.nz); q.cut.fill(99.0); q.dmg.resize(q.cut.size()); q.dmg.fill(0.0); var W := PackedByteArray(); W.resize(q.cut.size()); q.what = W
	for s in q.sol: if s[6] > 1.0: for j in range(_cell(s[1] - s[3] - q.z0), _cell(s[1] + s[3] - q.z0) + 1): for i in range(_cell(s[0] - s[2] - q.x0), _cell(s[0] + s[2] - q.x0) + 1): q.what[j * q.nx + i] = int(s[7]) + 1
func _show(q: Dictionary) -> void: # the broken walls and the blocks that lie around
	if q.n == null: return # not built yet, _part() comes back here
	var im := Image.create_from_data(q.nx, q.nz, false, Image.FORMAT_RF, q.cut.to_byte_array()); if q.m == null: q.m = mat.duplicate(); q.m.shader = _open(); q.m.set_shader_parameter("grid", Vector4(q.x0, q.z0, CELL, 1.0)); for o in q.n: o.material_override = q.m
	q.m.set_shader_parameter("low", ImageTexture.create_from_image(im)); if q.rub != null: q.rub.queue_free()
	var X := []; for k in q.cut.size():
		if q.cut[k] > 90 or q.what[k] == 0: continue
		for n in 4:
			var f := func(s: int) -> float: return fposmod(sin(k * 12.99 + n * 78.23 + s * 37.7) * 43758.5, 1.0)
			X.append([Transform3D(Basis.from_euler(Vector3(f.call(1) - .5, f.call(2) * 6, f.call(3) - .5)) * Basis.from_scale(Vector3(.5 + f.call(4) * .9, .35 + f.call(5) * .4, .4 + f.call(6) * .6)), Vector3(q.x0 + (k % int(q.nx) + .5 + (f.call(7) - .5) * 2.4) * CELL, .15 + f.call(8) * .35, q.z0 + (k / int(q.nx) + .5 + (f.call(9) - .5) * 2.4) * CELL)), STONE[STONE.keys()[q.what[k] - 1]] * (.85 + .3 * f.call(10))])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = stone_block(); mm.instance_count = X.size(); for i in X.size(): mm.set_instance_transform(i, X[i][0]); mm.set_instance_color(i, X[i][1])
	q.rub = MultiMeshInstance3D.new(); q.rub.multimesh = mm; q.rub.material_override = mat; q.rub.position = Vector3(q.x, q.y, q.z); q.rub.rotation.y = q.yaw; q.rub.visibility_range_end = 1500; add_child(q.rub)
	if q.k == "naga": for o in q.n: o.set_instance_shader_parameter("tint", TINT[q.stone])
func stone_block() -> ArrayMesh: # a stone for the stone shader
	if block == null:
		var a := BoxMesh.new().get_mesh_arrays(); var n: int = a[Mesh.ARRAY_VERTEX].size(); var u := PackedVector2Array(); u.resize(n); u.fill(Vector2(1.5, 2)); a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TANGENT] = null; var c := PackedColorArray(); c.resize(n); c.fill(Color.WHITE); a[Mesh.ARRAY_COLOR] = c; block = ArrayMesh.new(); block.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return block
func _open() -> Shader: # the same stone, seen from both sides: broken roofs are hollow
	if open_ == null: open_ = Shader.new(); open_.code = mat.shader.code.replace("diffuse_lambert;", "diffuse_lambert, cull_disabled;")
	return open_
func _posts(W: Dictionary) -> void: for mm in W.mm: for i in W.gone: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -50, 0)))
func clear() -> void: # a new match: everything stands again
	for q in parts: if not q.cut.is_empty():
		q.cut = PackedFloat32Array(); q.m = null; if q.rub != null: q.rub.queue_free(); q.rub = null
		if q.n != null: for o in q.n: o.material_override = mat
		var K: Array = q.box.keys(); _boxes(q); for k in K: _join(k); g.col.tiles.erase(k)
	for W in ways: if not W.gone.is_empty():
		W.gone = {}; for o in W.nodes: o.queue_free()
		if W.n != null: W.n.queue_free(); W.n = null
		W.mm = []; W.nodes = []; _stand(W); for k in W.box: _join(k); g.col.tiles.erase(k)
func pack() -> Dictionary: # only what is broken
	var P := {}; for i in parts.size(): if parts[i].cut.size() > 0: P[i] = parts[i].cut.duplicate()
	var L := {}; for i in ways.size(): if not ways[i].gone.is_empty(): L[i] = ways[i].gone.duplicate()
	return {parts = P, posts = L}
func unpack(d: Dictionary) -> void:
	clear(); for i in d.get("parts", {}): var q: Dictionary = parts[i]; _plan(q); var K: Array = q.box.keys(); if d.parts[i].size() == q.cut.size(): q.cut = d.parts[i].duplicate(); _show(q); _boxes(q); for k in K: _join(k); g.col.tiles.erase(k)
	for i in d.get("posts", {}): var W: Dictionary = ways[i]; W.gone = d.posts[i].duplicate(); var K: Array = W.box.keys(); _posts(W); _stand(W); for k in K: _join(k); g.col.tiles.erase(k)

func update(c: Vector3) -> void: # one piece per frame, or it would be felt
	if wet: wet.set_shader_parameter("origin", Vector2(Map.ox, Map.oz))
	if close != Models.detail: close = Models.detail; for q in parts: if q.n != null: _reach(q)
	for q in parts: if q.n == null and Vector2(q.x - c.x, q.z - c.z).length() < FAR: _part(q); return
	for q in ways: if q.n == null and Vector2(q.x - c.x, q.z - c.z).length() < 3000: _way(q); return
func _pair(k: String) -> Array:
	if not cache.has(k): var N: Dictionary = Models.det.temple[k].nodes[0]; cache[k] = [Models._detail_mesh(N.hi), Models._detail_mesh(N.lo)]
	return cache[k]
func _part(q: Dictionary) -> void:
	q.n = []; for i in 2:
		var o := MeshInstance3D.new(); o.mesh = _pair(q.k)[i]; o.material_override = mat; o.position = Vector3(q.x, q.y, q.z); o.rotation.y = q.yaw; add_child(o); q.n.append(o)
		if q.k == "naga": o.set_instance_shader_parameter("tint", TINT[q.stone])
	q.n[1].visibility_range_end = FAR; _reach(q); if q.cut.size() > 0: _show(q)
func _reach(q: Dictionary) -> void: # full detail up to here; the far version throws no shadow, those end before that
	var r: float = clampf((320.0 + q.n[0].mesh.get_aabb().size.length() * 4) * close, 150, 2500); q.n[0].visibility_range_end = r; q.n[1].visibility_range_begin = r

# ---------------- avenues and stairs: laid on the ground as it is drawn ----------------
var pv: PackedVector3Array; var pn: PackedVector3Array; var pc: PackedColorArray; var pu: PackedVector2Array
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color, kind: float) -> void:
	for v in ([a, b, c, a, c, d] if (b - a).cross(c - a).dot(n) < 0 else [a, c, b, a, d, c]): pv.append(v); pn.append(n); pc.append(col); pu.append(Vector2(2, kind))
func _way(W: Dictionary) -> void:
	pv = PackedVector3Array(); pn = PackedVector3Array(); pc = PackedColorArray(); pu = PackedVector2Array()
	var o := Vector3(W.x, Map.height(W.x, W.z), W.z); var L: float = W.a.distance_to(W.b); var d: Vector2 = (W.b - W.a) / L; var r := Vector2(d.y, -d.x); var h: float = W.w / 2; var step := .55 if W.stair else 2.0; var n := ceili(L / step); var kind := 0.0 if W.stone == "late" else 5.0; var col: Color = STONE[W.stone]; var fw := Vector3(d.x, 0, d.y); var rt := Vector3(r.x, 0, r.y)
	var at := func(s: float, side: float) -> Vector3: var p: Vector2 = W.a + d * s + r * side; return Vector3(p.x, world._mesh_h(p.x, p.y), p.y) - o
	var last := INF
	for i in n:
		var s0 := L * i / n; var s1 := L * (i + 1) / n; var a: Vector3 = at.call(s0, -h); var b: Vector3 = at.call(s0, h); var c: Vector3 = at.call(s1, h); var e: Vector3 = at.call(s1, -h); var tone := col * (.93 + .14 * fposmod(i * .618, 1.0)); tone.a = 1
		if W.stair:
			var y := maxf(maxf(a.y, b.y), maxf(maxf(c.y, e.y), at.call((s0 + s1) / 2, 0.0).y)) + .06
			a.y = y; b.y = y; c.y = y; e.y = y; _quad(a, b, c, e, Vector3.UP, tone, kind)
			if last != INF and absf(last - y) > .01: var u := Vector3(0, last - y, 0); _quad(a, b, b + u, a + u, fw * (1.0 if last > y else -1.0), tone * .8, kind)
			last = y
		else: var u := Vector3(0, .08, 0); _quad(a + u, b + u, c + u, e + u, Vector3.UP, tone, kind)
		if W.stair and i % 4 != 0: continue
		var s2 := minf(L, s0 + (step * 4 if W.stair else step)); var hi := .5 if W.stair else .2 # low walls on both sides
		for q in [-1.0, 1.0]:
			var w := .7 if W.stair else .32; var i0: Vector3 = at.call(s0, q * h); var i1: Vector3 = at.call(s2, q * h); var y0 := i0.y + hi; var y1 := i1.y + hi; if W.stair: y0 = maxf(y0, y1); y1 = y0
			var A := Vector3(i0.x, y0, i0.z); var B := Vector3(i1.x, y1, i1.z); var out: Vector3 = rt * q * w; var dn := Vector3(0, -1.4, 0); _quad(A, B, B + out, A + out, Vector3.UP, tone, kind); _quad(A, B, B + dn, A + dn, -rt * q, tone, kind); _quad(A + out, B + out, B + out + dn, A + out + dn, rt * q, tone, kind)
			if W.stair: _quad(A, A + out, A + out + dn, A + dn, -fw, tone, kind); _quad(B, B + out, B + out + dn, B + dn, fw, tone, kind)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = pv; arr[Mesh.ARRAY_NORMAL] = pn; arr[Mesh.ARRAY_COLOR] = pc; arr[Mesh.ARRAY_TEX_UV] = pu; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var x := MeshInstance3D.new(); x.mesh = me; x.material_override = mat; x.position = o; x.visibility_range_end = 3000; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); W.n = x
	if W.posts.is_empty(): return
	_posts.call_deferred(W)
	for i in 2:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _pair("post")[i]; mm.instance_count = W.posts.size()
		for k in W.posts.size(): mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, fposmod(k * 2.4, .3) - .15), W.posts[k] - o))
		var y := MultiMeshInstance3D.new(); y.multimesh = mm; y.material_override = mat; y.position = o; y.set_instance_shader_parameter("tint", TINT[W.tint]); add_child(y); W.mm.append(mm); W.nodes.append(y)
		if i == 0: y.visibility_range_end = 300.0
		else: y.visibility_range_begin = 300.0; y.visibility_range_end = 2000.0; y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
