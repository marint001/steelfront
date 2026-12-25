extends Node3D
# Everything fixed to the ground. This node sits at (-origin), so children use world coordinates.
const N := 32
const ROAD_T := 2000.0
const DECO_T := 500.0
var R := 0.0
var max_k := 10
var tiles: Array[MeshInstance3D] = []
var grid: ArrayMesh
var tmat: ShaderMaterial
var wmat: ShaderMaterial
var water: MeshInstance3D
var road_mat: StandardMaterial3D
var roads := {}
var deco := {}
var last := Vector3(1e9, 0, 0)
var tree_m: Mesh; var palm_m: Mesh; var house_m: Mesh
var noise_tex: ImageTexture
var grain: Texture2D
var zones: Array = []; var col
var air: Array[Rect2] = [] # airbases and naval bases: finer ground from further away, or it covers runways and quays

func setup() -> void:
	R = maxf(2 * Map.hx, 2 * Map.hz); max_k = roundi(log(R / 520.0) / log(2.0))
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
	_make_road_mat(); _make_deco()
	for s in Map.meta.SITES:
		for site in Map.meta.SITES[s]:
			for it in site["items"]: zones.append([float(it.x), float(it.z), 75.0, 75.0])
	for f in Map.meta.FLAGS: zones.append([float(f.x), float(f.z), 40.0, 40.0])
	for r in air: zones.append([r.get_center().x, r.get_center().y, r.size.x / 2, r.size.y / 2])
func _mown(q: PackedFloat64Array, i: int) -> float: # level area i belongs to: 1 = an airbase, 2 = a naval base, 0 = neither (or it is under water)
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

func update(cam_w: Vector3, far: float) -> void: # camera in world coordinates
	position = Vector3(-Map.ox, 0, -Map.oz)
	water.position = Vector3(snappedf(cam_w.x, 500), 0, snappedf(cam_w.z, 500)); wmat.set_shader_parameter("origin", Vector2(Map.ox, Map.oz))
	if cam_w.distance_to(last) > 25: last = cam_w; _lod(cam_w, far)
	_roads(cam_w); _deco(cam_w)
func _runway(x: float, z: float, s: float) -> bool: return air.any(func(r): return r.intersects(Rect2(x, z, s, s)))
func _lod(c: Vector3, far: float) -> void:
	var alt := maxf(0, c.y - maxf(0, Map.raw(c.x, c.z))) * .7; var n := 0; var st: Array = [[0, 0, 0]]
	while not st.is_empty():
		var t: Array = st.pop_back(); var k: int = t[0]; var s := R / (1 << k); var x0: float = -R / 2 + t[1] * s; var z0: float = -R / 2 + t[2] * s
		if x0 > Map.hx or z0 > Map.hz: continue
		var dx := maxf(maxf(x0 - c.x, 0), c.x - x0 - s); var dz := maxf(maxf(z0 - c.z, 0), c.z - z0 - s); var d := Vector3(dx, alt, dz).length()
		if d > far: continue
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
func _mesh_h(x: float, z: float) -> float: # height of the finest terrain triangles
	var st := R / (1 << max_k) / N; var fx := (x + R / 2) / st; var fz := (z + R / 2) / st; var ix := floorf(fx); var iz := floorf(fz); var tx := fx - ix; var tz := fz - iz
	var X := -R / 2 + ix * st; var Z := -R / 2 + iz * st; var h1 := Map.height(X + st, Z); var h2 := Map.height(X, Z + st)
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
			if L < .5: continue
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
func _miter(o: Vector2, d: Vector2, nn: Vector2) -> Vector2:
	var t := (o.normalized() + d); if t.length() < .3: return nn
	t = t.normalized(); var n := Vector2(t.y, -t.x); return n * minf(2.0, 1.0 / maxf(.4, n.dot(nn)))
func _stream(store: Dictionary, c: Vector3, T: float, rad: float, maker: Callable, per_frame: int) -> void:
	var n := ceili(rad / T); var g := Vector2i(floori(c.x / T), floori(c.z / T)); var want: Array = []
	for i in range(-n, n + 1): for j in range(-n, n + 1):
		var t := g + Vector2i(i, j); var d := Vector2(maxf(maxf(t.x * T - c.x, 0), c.x - t.x * T - T), maxf(maxf(t.y * T - c.z, 0), c.z - t.y * T - T)).length()
		if d <= rad and not store.has(t): want.append([d, t])
	want.sort_custom(func(a, b): return a[0] < b[0])
	for k in mini(per_frame, want.size()): store[want[k][1]] = maker.call(want[k][1])
	if want.is_empty() and store.size() > (2 * n + 1) * (2 * n + 1) * 1.3:
		for t in store.keys():
			if Vector2(t - g).length() * T > rad + T * 2:
				if store[t]: store[t].queue_free()
				store.erase(t)
func _roads(c: Vector3) -> void: _stream(roads, c, ROAD_T, 7000, _road_tile, 1)

# ---------------- trees, palms, houses ----------------
func _vmat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .95; m.metallic_specular = .15; return m
func _blob(st: SurfaceTool, c: Vector3, r: float, col: Color, rng: RandomNumberGenerator) -> void:
	var ring := 5; var seg := 8; var P := []
	for i in ring + 1:
		var row := []
		for j in seg: var a := PI * i / ring; var b := TAU * (j + .5 * (i % 2)) / seg; row.append(c + Vector3(sin(a) * cos(b), cos(a) * .78, sin(a) * sin(b)) * r * (.84 + .3 * rng.randf()))
		P.append(row)
	for i in ring: for j in seg:
		var k := (j + 1) % seg
		for q in [[P[i][j], P[i][k], P[i + 1][j]], [P[i][k], P[i + 1][k], P[i + 1][j]]]:
			for v in q: var y := clampf((v.y - c.y) / r * .5 + .5, 0, 1); st.set_color(col * lerpf(.5, 1.25, y)); st.set_normal((v - c).normalized()); st.add_vertex(v)
func _tube(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, col: Color) -> void:
	for j in 6:
		var u := Vector3(cos(TAU * j / 6), 0, sin(TAU * j / 6)); var v := Vector3(cos(TAU * (j + 1) / 6), 0, sin(TAU * (j + 1) / 6))
		for q in [[a + u * r0, b + u * r1, a + v * r0], [a + v * r0, b + u * r1, b + v * r1]]:
			for p in q: st.set_color(col); st.set_normal(u); st.add_vertex(p)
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
	tree_m = _finish(st, true); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _tube(st, Vector3.ZERO, Vector3(.4, 9, 0), .24, .16, Color(.45, .4, .32))
	for k in 9:
		var a := TAU * k / 9; var d := Vector3(cos(a), 0, sin(a)); var s := Vector3(-d.z, 0, d.x) * .38; var c := Vector3(.4, 9, 0); var p := [c, c + d * 1.7 + Vector3(0, .6, 0), c + d * 3.6 + Vector3(0, -.7, 0)]
		for i in 2:
			for v in [p[i] - s * (1.0 if i else .3), p[i] + s * (1.0 if i else .3), p[i + 1] + s * (.25 if i else 1.0), p[i] - s * (1.0 if i else .3), p[i + 1] + s * (.25 if i else 1.0), p[i + 1] - s * (.25 if i else 1.0)]: st.set_color(Color(.38, .52, .22)); st.set_normal(Vector3.UP); st.add_vertex(v)
	palm_m = _finish(st, true); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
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
func _mm(par: Node3D, me: Mesh, xf: Array, cols: Array) -> MultiMeshInstance3D:
	if xf.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = me; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i]); mm.set_instance_color(i, cols[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.visibility_range_end = tree_far; par.add_child(o); return o
var tree_far := 3200.0
func see(d: float) -> void: # from the settings
	if d == tree_far: return
	tree_far = d; for t in deco.values(): if is_instance_valid(t): for o in t.get_children(): if o is MultiMeshInstance3D: o.visibility_range_end = d
func _deco_tile(t: Vector2i) -> Node3D:
	var par := Node3D.new(); par.position = Vector3(t.x * DECO_T, 0, t.y * DECO_T); add_child(par); var q := scenery(t)
	par.set_meta("deco", {x = q, tr = _mm(par, tree_m, q.tr, q.tc), pa = _mm(par, palm_m, q.pa, q.pc), ho = _mm(par, house_m, q.ho, q.hc)}); col.drawn(t, par); return par
func scenery(t: Vector2i) -> Dictionary: # where the trees, palms and houses of a tile stand, the same every time: drawn here, run into in collide.gd. Also runs on other threads, so it only reads
	var x0 := t.x * DECO_T; var z0 := t.y * DECO_T; var cx := x0 + 250; var cz := z0 + 250; var tr := []; var tc := []; var pa := []; var pc := []; var ho := []; var hc := []; var out := {tr = tr, tc = tc, pa = pa, pc = pc, ho = ho, hc = hc}
	if Map.raw(cx, cz) < -15: return out
	var rng := RandomNumberGenerator.new(); rng.seed = hash(t)
	var f0 := (Map.cover(cx, cz, 0) + Map.cover(x0, z0, 0) + Map.cover(x0 + 500, z0 + 500, 0)) / 3; var u0 := Map.cover(cx, cz, 1)
	for k in int(40 + f0 * 420):
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T
		if rng.randf() > Map.cover(x, z, 0) + .06 or Map.cover(x, z, 1) > .45: continue
		var h := Map.height(x, z)
		if h < 2.5 or Map.on_road(x, z, 6) or in_zone(x, z, 5): continue
		var s := .8 + rng.randf() * .8; tr.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * (.9 + rng.randf() * .4), s)), Vector3(x - x0, h - .3, z - z0))); var g := .75 + rng.randf() * .5; tc.append(Color(g * (.9 + rng.randf() * .3), g, g * .9))
	for k in 14:
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T; var h := Map.height(x, z)
		if h < 2 or h > 160 or rng.randf() < .5 or Map.cover(x, z, 0) > .3 or Map.on_road(x, z, 3) or in_zone(x, z, 0): continue
		var s := .8 + rng.randf() * .5; pa.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x - x0, h - .2, z - z0))); pc.append(Color.WHITE)
	for k in roundi(u0 * 80) + (8 if hash(t * 7) % 9 == 0 else 0):
		var x := x0 + rng.randf() * DECO_T; var z := z0 + rng.randf() * DECO_T; var h := Map.height(x, z)
		if h < 1.5 or Map.on_road(x, z, 10) or in_zone(x, z, 0) or absf(Map.raw(x + 10, z) - Map.raw(x - 10, z)) > 5: continue
		var y := 3.5 + rng.randf() * 3 + (5.0 if u0 > .7 and rng.randf() < .25 else 0.0); ho.append(Transform3D(Basis(Vector3.UP, roundi(rng.randf() * 2) * PI / 2 + (rng.randf() - .5) * .2) * Basis.from_scale(Vector3(8 + rng.randf() * 7, y, 7 + rng.randf() * 5)), Vector3(x - x0, h - .4, z - z0)))
		hc.append([Color(.95, .9, .82), Color(.86, .78, .66), Color(.8, .85, .86), Color(1, .97, .92)][rng.randi() % 4])
	return out
func _deco(c: Vector3) -> void:
	if c.y - Map.raw(c.x, c.z) < 2600: _stream(deco, c, DECO_T, 2600, _deco_tile, 2)
