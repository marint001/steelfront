extends Node3D
# Everything fixed to the ground. This node sits at (-origin), so children use world coordinates.
const N := 32
const ROAD_T := 2000.0
const DECO_T := 500.0
var R := 0.0; var C0 := 0.0 # side of the square of terrain, and its north-western corner
var max_k := 10
var tiles: Array[MeshInstance3D] = []
var grid: ArrayMesh
var tmat: ShaderMaterial
var wmat: ShaderMaterial
var water: MeshInstance3D
var road_mat: StandardMaterial3D
var roads := {}
var rivers := {}
var rmat: ShaderMaterial
var deco := {}
var last := Vector3(1e9, 0, 0)
var tree_m: Mesh; var palm_m: Mesh; var house_m: Mesh; var coco_m: Mesh; var tree_l: Mesh; var palm_l: Mesh # _l: light versions for far away
var noise_tex: ImageTexture
var grain: Texture2D
var zones: Array = []; var col; var grass; var temple; var fine := {} # fine: pieces of the finest level that are cut twice more, because a temple stands there
var air: Array[Rect2] = [] # airbases and naval bases: finer ground from further away, or it covers runways and quays

func setup() -> void:
	R = maxf(2 * Map.hx, 2 * Map.hz); max_k = roundi(log(R / 520.0) / log(2.0)); C0 = -R / 2; while C0 + R < maxf(Map.hx, Map.hs): R *= 2; max_k += 1 # twice as large and one level more: the pieces stay the same size
	var ni := Image.create_from_data(256, 256, false, Image.FORMAT_R8, Map.nb); noise_tex = ImageTexture.create_from_image(ni)
	var fn := FastNoiseLite.new(); fn.frequency = .035; fn.fractal_octaves = 5; fn.seed = 3
	var gi := fn.get_seamless_image(512, 512); gi.generate_mipmaps(); grain = ImageTexture.create_from_image(gi)
	tmat = ShaderMaterial.new(); tmat.shader = load("res://shaders/terrain.gdshader")
	tmat.set_shader_parameter("hmap", ImageTexture.create_from_image(Image.create_from_data(Map.gw, Map.ghh, false, Image.FORMAT_RG8, Map.hb)))
	tmat.set_shader_parameter("cover", ImageTexture.create_from_image(Image.create_from_data(int(Map.meta.cw), int(Map.meta.ch), false, Image.FORMAT_RG8, Map.cov)))
	tmat.set_shader_parameter("noise_tex", noise_tex); tmat.set_shader_parameter("grain", grain); tmat.set_shader_parameter("half_size", Vector2(Map.hx, Map.hz))
	for q in Map.meta.BASES: air.append(Rect2(q[0], q[1], q[2] - q[0], q[3] - q[1]).grow(30))
	var cells := PackedByteArray(); cells.resize(Map.zmask.size() * 4); var list := PackedFloat32Array() # level ground for the shader
	for c in Map.zcell:
		var q: PackedFloat64Array = Map.zcell[c]; var at := list.size() / 8; cells[c * 4] = at & 255; cells[c * 4 + 1] = at >> 8; cells[c * 4 + 2] = q.size() / 6
		for i in range(0, q.size(), 6): list.append_array(PackedFloat32Array([q[i], q[i + 1], q[i + 2], q[i + 3], q[i + 4], q[i + 5], _mown(q, i), 0]))
	tmat.set_shader_parameter("zmask", ImageTexture.create_from_image(Image.create_from_data(Map.zw, Map.zmask.size() / Map.zw, false, Image.FORMAT_RGBA8, cells)))
	tmat.set_shader_parameter("zlist", ImageTexture.create_from_image(Image.create_from_data(2, list.size() / 8, false, Image.FORMAT_RGBAF, list.to_byte_array())))
	_make_grid()
	wmat = ShaderMaterial.new(); wmat.shader = load("res://shaders/water.gdshader"); wmat.set_shader_parameter("grain", grain)
	water = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200000, 200000); pm.subdivide_width = 40; pm.subdivide_depth = 40; water.mesh = pm; water.material_override = wmat; water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(water)
	rmat = ShaderMaterial.new(); rmat.shader = load("res://shaders/river.gdshader"); rmat.set_shader_parameter("grain", grain)
	_make_road_mat(); _make_deco()
	for s in Map.meta.SITES:
		for site in Map.meta.SITES[s]:
			for it in site["items"]: zones.append([float(it.x), float(it.z), 75.0, 75.0])
	for f in Map.meta.FLAGS: zones.append([float(f.x), float(f.z), 40.0, 40.0])
	for r in air: zones.append([r.get_center().x, r.get_center().y, r.size.x / 2, r.size.y / 2])
	temple = load("res://scripts/temple.gd").new(); add_child(temple); temple.setup(self)
func _mown(q: PackedFloat64Array, i: int) -> float: # level area i belongs to: 1 = an airbase or a temple, 2 = a naval base, 0 = neither (or it is under water)
	for A in Map.meta.get("TEMPLES", []): for p in A.pads: if absf(q[i] - p[0]) < .1 and absf(q[i + 1] - p[1]) < .1: return 1.0
	if q[i + 4] > 1: for b in Map.meta.BASES: if q[i + 2] > 100 and q[i] > b[0] and q[i] < b[2] and q[i + 1] > b[1] and q[i + 1] < b[3]: return b[4]
	return 0.0
func _make_grid() -> void:
	var v := PackedVector3Array(); var idx := PackedInt32Array(); var n1 := N + 1
	for b in n1: for a in n1: v.append(Vector3(float(a) / N, 0, float(b) / N))
	for b in N: for a in N:
		var i := b * n1 + a; idx.append_array([i, i + 1, i + n1, i + 1, i + n1 + 1, i + n1])
	var per := PackedInt32Array()
	for a in N: per.append(a)
	for b in N: per.append(b * n1 + N)
	for a in range(N, 0, -1): per.append(N * n1 + a)
	for b in range(N, 0, -1): per.append(b * n1)
	var s0 := v.size()
	for p in per: v.append(v[p] + Vector3(0, 1, 0))
	for i in per.size():
		var j := (i + 1) % per.size(); idx.append_array([per[i], s0 + i, per[j], per[j], s0 + i, s0 + j, per[i], per[j], s0 + i, per[j], s0 + j, s0 + i])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = idx
	grid = ArrayMesh.new(); grid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); grid.surface_set_material(0, tmat)
func in_zone(x: float, z: float, m: float) -> bool:
	for q in zones:
		if absf(x - q[0]) < q[2] + m and absf(z - q[1]) < q[3] + m: return true
	return false

func update(cam_w: Vector3, far: float, dt := .02) -> void: # camera in world coordinates
	position = Vector3(-Map.ox, 0, -Map.oz)
	water.position = Vector3(snappedf(cam_w.x, 500), 0, snappedf(cam_w.z, 500)); wmat.set_shader_parameter("origin", Vector2(Map.ox, Map.oz))
	if cam_w.distance_to(last) > 25: last = cam_w; _lod(cam_w, far)
	_roads(cam_w); rmat.set_shader_parameter("origin", Vector2(Map.ox, Map.oz)); _stream(rivers, cam_w, RIVER_T, far * .8, _river_tile, 1); _deco(cam_w); temple.update(cam_w); if grass: grass.update(cam_w, dt)
func _runway(x: float, z: float, s: float) -> bool: return air.any(func(r): return r.intersects(Rect2(x, z, s, s)))
func _lod(c: Vector3, far: float) -> void:
	var alt := maxf(0, c.y - maxf(0, Map.raw(c.x, c.z))) * .7; var n := 0; var st: Array = [[0, 0, 0]]
	while not st.is_empty():
		var t: Array = st.pop_back(); var k: int = t[0]; var s := R / (1 << k); var x0: float = C0 + t[1] * s; var z0: float = C0 + t[2] * s
		if x0 > Map.hx or z0 > Map.hs: continue
		var dx := maxf(maxf(x0 - c.x, 0), c.x - x0 - s); var dz := maxf(maxf(z0 - c.z, 0), c.z - z0 - s); var d := Vector3(dx, alt, dz).length()
		if d > far: continue
		if k >= max_k and k < max_k + 2 and d < s * 2.6 and fine.has(Vector2i(t[1] >> (k - max_k), t[2] >> (k - max_k))):
			for q in 4: st.append([k + 1, t[1] * 2 + (q & 1), t[2] * 2 + (q >> 1)])
			continue
		if k < max_k and (d < s * 2.6 or (d < 16000 and s > 1500 and _runway(x0, z0, s)) or (d < s * 12 and _runway(x0, z0, s))):
			for q in 4: st.append([k + 1, t[1] * 2 + (q & 1), t[2] * 2 + (q >> 1)])
			continue
		if n >= tiles.size():
			var m := MeshInstance3D.new(); m.mesh = grid; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); tiles.append(m)
		var o := tiles[n]; n += 1; o.visible = true; o.position = Vector3(x0, 0, z0); o.custom_aabb = AABB(Vector3(0, -1400, 0), Vector3(s, 3300, s)); o.set_instance_shader_parameter("tile", Vector4(x0, z0, s, s / N))
	for i in range(n, tiles.size()): tiles[i].visible = false

# ---------------- road surfaces ----------------
func _make_road_mat() -> void:
	var im := Image.create(64, 128, true, Image.FORMAT_RGB8); var rng := RandomNumberGenerator.new(); rng.seed = 5
	for y in 128: for x in 64:
		var c := Color(.2, .2, .2) * (.85 + .3 * rng.randf())
		if x < 6 or x > 57: c = Color(.42, .37, .28) * (.85 + .3 * rng.randf())
		elif x == 8 or x == 55: c = Color(.6, .6, .56)
		elif (x == 31 or x == 32) and y < 60: c = Color(.72, .67, .45)
		im.set_pixel(x, y, c)
	im.generate_mipmaps(); road_mat = StandardMaterial3D.new(); road_mat.albedo_texture = ImageTexture.create_from_image(im); road_mat.roughness = .9; road_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
func piece(x: float, z: float) -> Vector2i: var s := R / (1 << max_k); return Vector2i(floori((x - C0) / s), floori((z - C0) / s))
func _mesh_h(x: float, z: float) -> float: # height of the finest terrain triangles
	var st := R / (1 << max_k) / N; if fine.has(piece(x, z)): st /= 4
	var fx := (x - C0) / st; var fz := (z - C0) / st; var ix := floorf(fx); var iz := floorf(fz); var tx := fx - ix; var tz := fz - iz
	var X := C0 + ix * st; var Z := C0 + iz * st; var h1 := Map.height(X + st, Z); var h2 := Map.height(X, Z + st)
	if tx + tz <= 1: var h0 := Map.height(X, Z); return h0 + (h1 - h0) * tx + (h2 - h0) * tz
	var h3 := Map.height(X + st, Z + st); return h3 + (h2 - h3) * (1 - tx) + (h1 - h3) * (1 - tz)
func _road_tile(t: Vector2i) -> Node3D:
	var x0 := t.x * ROAD_T; var z0 := t.y * ROAD_T; var pos := PackedVector3Array(); var uv := PackedVector2Array(); var nor := PackedVector3Array(); var idx := PackedInt32Array(); var seen := {}
	for cx in range(t.x * 4, t.x * 4 + 4): for cz in range(t.y * 4, t.y * 4 + 4):
		var l = Map.rhash.get(Vector2i(cx, cz))
		if l == null: continue
		for q in range(0, l.size(), 2):
			var id: int = l[q] * 4096 + l[q + 1]
			if seen.has(id): continue
			seen[id] = 1
			var E: Dictionary = Map.re[l[q]]; var i: int = l[q + 1]; var p: PackedFloat64Array = E.p; var a := Vector2(p[i * 2], p[i * 2 + 1]); var b := Vector2(p[i * 2 + 2], p[i * 2 + 3]); var L := a.distance_to(b)
			if L < .5 or E.has("br") and E.br.has(i): continue # bridges.gd draws those
			var d := (b - a) / L; var w: float = Map.ROADW[E.cls] * .5; var n := ceili(L / 14.0); var m := p.size() / 2; var nn := Vector2(d.y, -d.x); var na := nn; var nb_ := nn
			if i > 0: na = _miter(a - Vector2(p[i * 2 - 2], p[i * 2 - 1]), d, nn)
			if i < m - 2: nb_ = _miter(Vector2(p[i * 2 + 4], p[i * 2 + 5]) - b, d, nn)
			var run := false
			for s in n:
				var c := a + d * L * (s + .5) / n
				if c.x < x0 or c.x >= x0 + ROAD_T or c.y < z0 or c.y >= z0 + ROAD_T or air.any(func(r): return r.grow(-32).has_point(c)): run = false; continue
				for k in range(1 if run else 0, 2):
					var f := float(s + k) / n; var P := a + d * L * f; var Q := na if s + k == 0 else nb_ if s + k == n else nn
					for sd in [1.0, -1.0]:
						var X: Vector2 = P + Q * w * sd; pos.append(Vector3(X.x - x0, maxf(_mesh_h(X.x, X.y), .5) + .14, X.y - z0)); uv.append(Vector2(0 if sd > 0 else 1, (E.cum[i] + L * f) / 18.0)); nor.append(Vector3.UP)
				var e := pos.size(); idx.append_array([e - 4, e - 2, e - 3, e - 2, e - 1, e - 3]); run = true
	if idx.is_empty(): return null
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = nor; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var o := MeshInstance3D.new(); o.mesh = me; road_mat.cull_mode = BaseMaterial3D.CULL_DISABLED; o.material_override = road_mat; o.position = Vector3(x0, 0, z0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); return o
const RIVER_T := 16000.0
func _river_tile(t: Vector2i) -> Node3D: # the water of rivers: a sheet at its own height that reaches into the banks. Where a river is as low as the sea, the sea is its water
	var x0 := t.x * RIVER_T; var z0 := t.y * RIVER_T; var box := Rect2(x0, z0, RIVER_T, RIVER_T); var pos := PackedVector3Array(); var uv := PackedVector2Array(); var nor := PackedVector3Array(); var idx := PackedInt32Array()
	for q in river_parts(box):
		var e := pos.size()
		for i in 2: for sd in [1.0, -1.0]: var n: Vector2 = q[3 + i]; pos.append(Vector3(q[i].x - x0, q[5 + i], q[i].y - z0)); nor.append(Vector3(n.x * sd, 0, n.y * sd)); uv.append(Vector2(q[7 + i], q[9]))
		idx.append_array([e, e + 2, e + 1, e + 2, e + 3, e + 1])
	if idx.is_empty(): return null
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = nor; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var o := MeshInstance3D.new(); o.mesh = me; o.material_override = rmat; o.position = Vector3(x0, 0, z0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.extra_cull_margin = 900; add_child(o); return o
func river_parts(box: Rect2, sea := false) -> Array: # stretches of river that begin in the box: [from, to, -, side at from, side at to, level, level, half width, half width, river]
	var seen := {}; var L := []
	for i in range(floori(box.position.x / 500), floori(box.end.x / 500) + 1): for j in range(floori(box.position.y / 500), floori(box.end.y / 500) + 1):
		var l = Map.vhash.get(Vector2i(i, j)); if l != null: for q in range(0, l.size(), 2): seen[l[q] * 65536 + l[q + 1]] = 1
	for id in seen:
		var r: int = id / 65536; var p: PackedFloat64Array = Map.riv[r].p; var k: int = (id % 65536) * 4; var a := Vector2(p[k], p[k + 1]); var b := Vector2(p[k + 4], p[k + 5]); if not box.has_point(a) or a.is_equal_approx(b) or not sea and p[k + 3] < .2 and p[k + 7] < .2: continue
		var d := (b - a).normalized(); var n := Vector2(d.y, -d.x); var na := n; var nb_ := n
		if k > 0: na = _miter(a - Vector2(p[k - 4], p[k - 3]), d, n)
		if k + 8 < p.size(): var e := (Vector2(p[k + 8], p[k + 9]) - b).normalized(); nb_ = _miter(b - a, e, Vector2(e.y, -e.x))
		L.append([a, b, 0, na, nb_, p[k + 3], p[k + 7], p[k + 2], p[k + 6], r])
	return L
func _miter(o: Vector2, d: Vector2, nn: Vector2) -> Vector2:
	var t := (o.normalized() + d); if t.length() < .3: return nn
	t = t.normalized(); var n := Vector2(t.y, -t.x); return n * minf(2.0, 1.0 / maxf(.4, n.dot(nn)))
func _stream(store: Dictionary, c: Vector3, T: float, rad: float, maker: Callable, per_frame: int, ready_to := Callable()) -> void: # ready_to: whether what the tile needs has been worked out
	var n := ceili(rad / T); var g := Vector2i(floori(c.x / T), floori(c.z / T)); var want: Array = []
	for i in range(-n, n + 1): for j in range(-n, n + 1):
		var t := g + Vector2i(i, j); var d := Vector2(maxf(maxf(t.x * T - c.x, 0), c.x - t.x * T - T), maxf(maxf(t.y * T - c.z, 0), c.z - t.y * T - T)).length()
		if d <= rad and not store.has(t): want.append([d, t])
	want.sort_custom(func(a, b): return a[0] < b[0])
	var n1 := 0
	for k in mini(per_frame * 4 if ready_to.is_valid() else per_frame, want.size()):
		if n1 >= per_frame: break
		if ready_to.is_valid() and not ready_to.call(want[k][1]): continue
		store[want[k][1]] = maker.call(want[k][1]); n1 += 1
	if want.is_empty() and store.size() > (2 * n + 1) * (2 * n + 1) * 1.3:
		for t in store.keys():
			if Vector2(t - g).length() * T > rad + T * 2:
				if store[t]: store[t].queue_free()
				store.erase(t)
func _roads(c: Vector3) -> void: _stream(roads, c, ROAD_T, 7000, _road_tile, 1)

# ---------------- trees, palms, houses ----------------
func _vmat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .95; m.metallic_specular = .15; return m
func _blob(st: SurfaceTool, c: Vector3, r: float, col: Color, rng: RandomNumberGenerator, ring := 5, seg := 8) -> void:
	var P := []
	for i in ring + 1:
		var row := []
		for j in seg: var a := PI * i / ring; var b := TAU * (j + .5 * (i % 2)) / seg; row.append(c + Vector3(sin(a) * cos(b), cos(a) * .78, sin(a) * sin(b)) * r * (.84 + .3 * rng.randf()))
		P.append(row)
	for i in ring: for j in seg:
		var k := (j + 1) % seg
		for q in [[P[i][j], P[i][k], P[i + 1][j]], [P[i][k], P[i + 1][k], P[i + 1][j]]]:
			for v in q: var y := clampf((v.y - c.y) / r * .5 + .5, 0, 1); st.set_color(col * lerpf(.5, 1.25, y)); st.set_normal((v - c).normalized()); st.add_vertex(v)
func _tube(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, n := 6) -> void:
	for j in n:
		var u := Vector3(cos(TAU * j / n), 0, sin(TAU * j / n)); var v := Vector3(cos(TAU * (j + 1) / n), 0, sin(TAU * (j + 1) / n))
		for q in [[a + u * r0, b + u * r1, a + v * r0], [a + v * r0, b + u * r1, b + v * r1]]:
			for p in q: st.set_color(col); st.set_normal(u); st.add_vertex(p)
func _fan(st: SurfaceTool, c: Vector3, d: Vector3, r: float, w: float, col: Color) -> void: # a round leaf of a sugar palm on its stalk: d = where it points
	var s := d.cross(Vector3.UP).normalized(); var n := s.cross(d).normalized(); if n.y < 0: n = -n
	var o := c + d * r * .3; var L := []
	for i in 6: var a := (i / 5.0 - .5) * 3.4; L.append(o + (d * cos(a) + s * sin(a)) * r * w * (1.0 if i % 2 else .84) + n * (-.12 if i % 2 else .1) * r)
	for i in 5: for v in [o, L[i], L[i + 1]]: st.set_color(col * (.72 if v == o else 1.12)); st.set_normal((n + (v - c).normalized() * .8).normalized()); st.add_vertex(v)
func _frond(st: SurfaceTool, c: Vector3, a: float, up: float, len: float, col: Color) -> void: # a leaf of a coconut tree: it rises and hangs down at the end, both halves fold down
	var d := Vector3(cos(a), 0, sin(a)); var s := Vector3(-d.z, 0, d.x); var P := []
	for i in 5: var t := i / 4.0; P.append([c + d * len * t * (1 - .16 * t) + Vector3(0, len * (up * t - (.35 + up * .75) * t * t), 0), [.12, .62, .74, .5, .04][i]])
	for i in 4: for k in [-1.0, 1.0]:
		var p0: Vector3 = P[i][0]; var p1: Vector3 = P[i + 1][0]; var q0: Vector3 = p0 + s * k * P[i][1] - Vector3(0, P[i][1] * .55, 0); var q1: Vector3 = p1 + s * k * P[i + 1][1] - Vector3(0, P[i + 1][1] * .55, 0); var n: Vector3 = (Vector3.UP + s * k * .5 + d * .3 * t_(i)).normalized()
		for v in [p0, p1, q0, q0, p1, q1]: st.set_color(col * (.8 if v == q0 or v == q1 else 1.15)); st.set_normal(n); st.add_vertex(v)
func t_(i: int) -> float: return i / 4.0
func _finish(st: SurfaceTool, two_sided := false) -> Mesh:
	var m := _vmat(); m.cull_mode = BaseMaterial3D.CULL_DISABLED if two_sided else BaseMaterial3D.CULL_BACK
	# wind every triangle to face its normals: Godot flips the normal of back faces, which would light them from below
	var a := st.commit_to_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	for i in range(0, v.size(), 3):
		if (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).dot(n[i] + n[i + 1] + n[i + 2]) >= 0: continue
		var tv := v[i + 1]; v[i + 1] = v[i + 2]; v[i + 2] = tv; var tn := n[i + 1]; n[i + 1] = n[i + 2]; n[i + 2] = tn; var tc := c[i + 1]; c[i + 1] = c[i + 2]; c[i + 2] = tc
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); me.surface_set_material(0, m); return me
func _make_deco() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 11; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tube(st, Vector3.ZERO, Vector3(0, 5, 0), .38, .22, Color(.36, .28, .2))
	for q in [[0, 6.6, 0, 3.0], [1.7, 5.7, .8, 2.1], [-1.4, 5.9, -1.2, 2.2], [.2, 8.4, -.3, 2.0]]: _blob(st, Vector3(q[0], q[1], q[2]), q[3], Color(.31, .45, .19), rng)
	tree_m = _finish(st, true); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _tube(st, Vector3.ZERO, Vector3(0, 5, 0), .38, .22, Color(.36, .28, .2), 3)
	for q in [[.1, 6.9, 0, 3.0], [.9, 5.6, .5, 2.4], [-1.2, 5.8, -.9, 2.4]]: _blob(st, Vector3(q[0], q[1], q[2]), q[3], Color(.31, .45, .19), rng, 3, 5)
	tree_l = _finish(st, true)
	# the sugar palm of the rice fields: a straight dark trunk, a ball of round leaves, dry ones hanging under it
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var tc := Color(.40, .37, .33); _tube(st, Vector3.ZERO, Vector3(0, .9, 0), .36, .26, tc); _tube(st, Vector3(0, .9, 0), Vector3(.12, 9.6, 0), .26, .2, tc); var top := Vector3(.12, 9.7, 0)
	for k in 9: var a := TAU * k / 9; _fan(st, top - Vector3(0, .25, 0), Vector3(cos(a), -1.15 - .4 * (k % 2), sin(a)).normalized(), 1.7, .6, Color(.46, .38, .24))
	for q in [[9, -.25, 2.5, 0.0], [8, .45, 2.5, .35], [5, 1.4, 2.4, .1]]: for k in int(q[0]): var a: float = TAU * k / q[0] + q[3]; _fan(st, top, Vector3(cos(a), q[1], sin(a)).normalized(), q[2], .62, Color(.36, .50, .22) * (.9 + .25 * rng.randf()))
	palm_m = _finish(st, true)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _tube(st, Vector3.ZERO, Vector3(.12, 9.6, 0), .3, .2, tc, 3); _blob(st, top + Vector3(0, .1, 0), 2.7, Color(.33, .46, .2), rng, 3, 6); palm_l = _finish(st, true)
	# the coconut tree of villages and beaches: a thin leaning trunk, long hanging leaves
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var bend := [Vector3.ZERO, Vector3(.35, 1.6, 0), Vector3(1.0, 4.4, .1), Vector3(1.45, 7.4, .15), Vector3(1.6, 10.2, .15)]
	for i in 4: _tube(st, bend[i], bend[i + 1], [.33, .22, .18, .16][i], [.22, .18, .16, .13][i], Color(.47, .43, .37) * (.92 + .1 * (i % 2)))
	for k in 13: _frond(st, bend[4], TAU * k / 13 + .25 * (k % 3), [.75, .38, .12][k % 3], 4.3 - .3 * (k % 2), Color(.33, .47, .17) * (.9 + .25 * rng.randf()))
	for k in 5: var a := TAU * k / 5; _blob(st, bend[4] + Vector3(cos(a) * .32, -.35, sin(a) * .32), .2, Color(.52, .50, .2) if k % 2 else Color(.36, .46, .18), rng, 2, 5)
	coco_m = _finish(st, true); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(a, b, c, d, col): var n: Vector3 = (c - a).cross(b - a).normalized(); for v in [a, b, c, a, c, d]: st.set_color(col); st.set_normal(n); st.add_vertex(v)
	var w := Color.WHITE; var x := .5; var win := Color(.25, .3, .34)
	for s in [[Vector3(-x, 0, x), Vector3(x, 0, x)], [Vector3(x, 0, x), Vector3(x, 0, -x)], [Vector3(x, 0, -x), Vector3(-x, 0, -x)], [Vector3(-x, 0, -x), Vector3(-x, 0, x)]]:
		var a: Vector3 = s[0]; var b: Vector3 = s[1]; var u := Vector3.UP; quad.call(a, a + u, b + u, b, w)
		var o := (b - a).cross(u).normalized() * -.012
		if o.dot(a + b) < 0: o = -o
		for f in [.18, .62]: quad.call(a.lerp(b, f) + u * .38 + o, a.lerp(b, f) + u * .72 + o, a.lerp(b, f + .2) + u * .72 + o, a.lerp(b, f + .2) + u * .38 + o, win)
	var e := .6; var rc := Color(.62, .3, .22); var r0 := Vector3(-e, 1.42, 0); var r1 := Vector3(e, 1.42, 0)
	quad.call(Vector3(-e, .95, e), r0, r1, Vector3(e, .95, e), rc); quad.call(Vector3(e, .95, -e), r1, r0, Vector3(-e, .95, -e), rc)
	for sx in [-x, x]:
		for v in [Vector3(sx, 1, x), Vector3(sx, 1.38, 0), Vector3(sx, 1, -x)]: st.set_color(w); st.set_normal(Vector3(signf(sx), 0, 0)); st.add_vertex(v)
	house_m = _finish(st, true)
const NEAR := 650.0 # from here to the middle of a tile its trees are the light ones
func _mm(par: Node3D, me: Mesh, xf: Array, cols: Array, light: Mesh = null) -> MultiMeshInstance3D:
	if xf.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = me; mm.instance_count = xf.size()
	var B := PackedFloat32Array(); B.resize(xf.size() * 16); var n := 0 # all at once, and never read back: that would make the game wait for the graphics
	for i in xf.size():
		var T: Transform3D = xf[i]; var b := T.basis; var q := T.origin; var c: Color = cols[i]
		B[n] = b.x.x; B[n + 1] = b.y.x; B[n + 2] = b.z.x; B[n + 3] = q.x; B[n + 4] = b.x.y; B[n + 5] = b.y.y; B[n + 6] = b.z.y; B[n + 7] = q.y; B[n + 8] = b.x.z; B[n + 9] = b.y.z; B[n + 10] = b.z.z; B[n + 11] = q.z; B[n + 12] = c.r; B[n + 13] = c.g; B[n + 14] = c.b; B[n + 15] = c.a; n += 16
	mm.buffer = B
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.visibility_range_end = tree_far; par.add_child(o); if light == null: return o
	var m2 := MultiMesh.new(); m2.transform_format = MultiMesh.TRANSFORM_3D; m2.use_colors = true; m2.mesh = light; m2.instance_count = xf.size(); m2.buffer = B; var o2 := MultiMeshInstance3D.new(); o2.multimesh = m2; o2.visibility_range_begin = NEAR; o2.visibility_range_end = tree_far; o.visibility_range_end = minf(NEAR, tree_far); par.add_child(o2); o.set_meta("light", o2); return o
func lay(o: MultiMeshInstance3D, i: int, X: Transform3D) -> void: # a tree falls over
	o.multimesh.set_instance_transform(i, X); if o.has_meta("light"): o.get_meta("light").multimesh.set_instance_transform(i, X)
var tree_far := 3200.0
func see(d: float) -> void: # from the settings
	if d == tree_far: return
	tree_far = d; for t in deco.values(): if is_instance_valid(t): for o in t.get_children(): if o is MultiMeshInstance3D: o.visibility_range_end = minf(NEAR, d) if o.has_meta("light") else d
var plan := {} # tile: [task, [scenery]], worked out on another processor so that driving and flying stay smooth
func _planted(t: Vector2i) -> bool:
	if plan.has(t):
		if plan[t][0] >= 0 and WorkerThreadPool.is_task_completed(plan[t][0]): WorkerThreadPool.wait_for_task_completion(plan[t][0]); plan[t][0] = -1
		return plan[t][0] < 0
	if plan.size() > 40: for k in plan.keys(): if plan[k][0] < 0: plan.erase(k) # places we have left behind
	var out := [null]; plan[t] = [WorkerThreadPool.add_task(func() -> void: out[0] = scenery(t)), out]; return false
func _exit_tree() -> void: for k in plan: if plan[k][0] >= 0: WorkerThreadPool.wait_for_task_completion(plan[k][0])
func _deco_tile(t: Vector2i) -> Node3D:
	var par := Node3D.new(); par.position = Vector3(t.x * DECO_T, 0, t.y * DECO_T); add_child(par); var q: Dictionary = plan[t][1][0] if plan.has(t) else scenery(t); plan.erase(t)
	par.set_meta("deco", {x = q, tr = _mm(par, tree_m, q.tr, q.tc, tree_l), pa = _mm(par, palm_m, q.pa, q.pc, palm_l), co = _mm(par, coco_m, q.co, q.cc, palm_l), ho = _mm(par, house_m, q.ho, q.hc)}); col.drawn(t, par); return par
func scenery(t: Vector2i) -> Dictionary: # where the trees, palms and houses of a tile stand, the same every time: drawn here, run into in collide.gd. Also runs on other threads, so it only reads
	var x0 := t.x * DECO_T; var z0 := t.y * DECO_T; var cx := x0 + 250; var cz := z0 + 250; var tr := []; var tc := []; var pa := []; var pc := []; var ho := []; var hc := []; var co := []; var cc := []; var out := {tr = tr, tc = tc, pa = pa, pc = pc, ho = ho, hc = hc, co = co, cc = cc}
	if Map.raw(cx, cz) < -15: return out
	var rng := RandomNumberGenerator.new(); rng.seed = hash(t)
	var f0 := (Map.cover(cx, cz, 0) + Map.cover(x0, z0, 0) + Map.cover(x0 + 500, z0 + 500, 0)) / 3; var u0 := Map.cover(cx, cz, 1)
	for k in int(40 + f0 * 420):
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T
		if rng.randf() > Map.cover(x, z, 0) + .06 or Map.cover(x, z, 1) > .45: continue
		var h := Map.height(x, z)
		if h < 2.5 or Map.river(x, z) > h - .5 or Map.on_road(x, z, 6) or in_zone(x, z, 5): continue
		var s := .8 + rng.randf() * .8; tr.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * (.9 + rng.randf() * .4), s)), Vector3(x - x0, h - .3, z - z0))); var g := .75 + rng.randf() * .5; tc.append(Color(g * (.9 + rng.randf() * .3), g, g * .9))
	for k in 14:
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T; var h := Map.height(x, z)
		if h < 2 or h > 160 or rng.randf() < .5 or Map.cover(x, z, 0) > .3 or Map.river(x, z) > h - .4 or Map.on_road(x, z, 3) or in_zone(x, z, 0): continue
		var s := .8 + rng.randf() * .5; pa.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x - x0, h - .2, z - z0))); pc.append(Color.WHITE)
	for k in roundi(u0 * 80) + (8 if hash(t * 7) % 9 == 0 else 0):
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T; var h := Map.height(x, z)
		if h < 1.5 or Map.river(x, z) > h - .8 or Map.on_road(x, z, 10) or in_zone(x, z, 0) or absf(Map.raw(x + 10, z) - Map.raw(x - 10, z)) > 5: continue
		var y := 3.5 + rng.randf() * 3 + (5.0 if u0 > .7 and rng.randf() < .25 else 0.0); ho.append(Transform3D(Basis(Vector3.UP, roundi(rng.randf() * 2) * PI / 2 + (rng.randf() - .5) * .2) * Basis.from_scale(Vector3(8 + rng.randf() * 7, y, 7 + rng.randf() * 5)), Vector3(x - x0, h - .4, z - z0)))
		hc.append([Color(.95, .9, .82), Color(.86, .78, .66), Color(.8, .85, .86), Color(1, .97, .92)][rng.randi() % 4])
	var r2 := RandomNumberGenerator.new(); r2.seed = hash(t) + 1 # of its own, so that houses and trees stay where they were
	var palm := func(L: Array, C: Array, x: float, z: float, top: float, s0: float) -> void:
		var h := Map.height(x, z)
		if h < 1.4 or h > top or Map.cover(x, z, 0) > .45 or Map.river(x, z) > h - .4 or Map.on_road(x, z, 4) or in_zone(x, z, 0) or ho.any(func(H): return absf(H.origin.x - x + x0) < 9.5 and absf(H.origin.z - z + z0) < 9.5): return
		var s := s0 * (.82 + r2.randf() * .42); L.append(Transform3D(Basis(Vector3.UP, r2.randf() * TAU).scaled(Vector3(s, s * (.9 + r2.randf() * .25), s)), Vector3(x - x0, h - .2, z - z0))); var g := .85 + r2.randf() * .3; C.append(Color(g * (.95 + r2.randf() * .15), g, g * .95))
	for i in range(ceili(z0 / 115.0), ceili((z0 + DECO_T) / 115.0)): # rows of sugar palms on the banks between the rice fields, see land() in land.gdshaderinc
		if r2.randf() > .5 * (1 - f0) * (1 - u0 * .6): continue
		var x := x0 + r2.randf() * 400
		for k in 3 + r2.randi() % 6: palm.call(pa, pc, x, i * 115.0 + r2.randf_range(-1.6, 1.6), 160, 1.0); x += 9 + r2.randf() * 13
	for H in ho.duplicate(): if r2.randf() < .55: var a := r2.randf() * TAU; var d := 11 + r2.randf() * 6; palm.call(co, cc, H.origin.x + x0 + cos(a) * d, H.origin.z + z0 + sin(a) * d, 120, .95)
	if Map.raw(cx, cz) < 25 and (Map.raw(cx, cz) < 1.5 or [Vector2(420, 0), Vector2(-420, 0), Vector2(0, 420), Vector2(0, -420)].any(func(v): return Map.raw(cx + v.x, cz + v.y) < .5)): # beaches and lake shores
		for k in 46:
			var x := x0 + r2.randf() * DECO_T; var z := z0 + r2.randf() * DECO_T; if Map.raw(x, z) < 1.2: continue
			if [Vector2(110, 0), Vector2(-110, 0), Vector2(0, 110), Vector2(0, -110)].any(func(v): return Map.raw(x + v.x, z + v.y) < .3): palm.call(co, cc, x, z, 12, 1.05)
	return out
func _deco(c: Vector3) -> void:
	if c.y - Map.raw(c.x, c.z) < 2600: _stream(deco, c, DECO_T, 2600, _deco_tile, 2, _planted)
