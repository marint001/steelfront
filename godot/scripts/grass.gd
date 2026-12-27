extends Node3D
# Grass around the camera: patches of 16 m that all share one mesh, the shader does the rest. Settings, Graphics: off, low, medium or high.
# It is only for the eye: nobody hides in it, and the rules do not know it.
const P := 16.0; const N := 32; const BLADES := 8; const REACH := [0.0, 34.0, 58.0, 88.0]; const TOP := 70.0 # from this height nobody sees it any more
const MASK := 512; const STEP := .5 # metres per pixel
var g; var world; var mat: ShaderMaterial; var mesh: ArrayMesh; var used: Array[MeshInstance3D] = []; var reach := 0.0; var last := Vector2i(1 << 30, 0); var mask_c := Vector2(1e9, 0); var mask_t := 0.0; var img: Image; var tex: ImageTexture
func setup(game, w) -> void:
	g = game; world = w; mat = ShaderMaterial.new(); mat.shader = load("res://shaders/grass.gdshader")
	for k in ["hmap", "cover", "noise_tex", "grain", "half_size", "zmask", "zlist"]: mat.set_shader_parameter(k, w.tmat.get_shader_parameter(k))
	mat.set_shader_parameter("map_r", w.R); mat.set_shader_parameter("map_w", w.R / (1 << w.max_k) / w.N); mat.set_shader_parameter("cell", P / N)
	img = Image.create(MASK, MASK, false, Image.FORMAT_L8); tex = ImageTexture.create_from_image(img); mat.set_shader_parameter("mask", tex)
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var c := P / N
	for i in N: for j in N: for b in BLADES: for q in [[-1.0, 0.0], [1.0, 0.0], [0.0, 1.0]]: v.append(Vector3(i * c, 0, j * c)); uv.append(Vector2(q[0], q[1])); u2.append(Vector2(b, 0))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_TEX_UV2] = u2; mesh = ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); mesh.surface_set_material(0, mat)
func level(n: int) -> void:
	if REACH[n] == reach: return
	reach = REACH[n]; visible = reach > 0; mat.set_shader_parameter("reach", reach); last = Vector2i(1 << 30, 0)
	var r := ceili(reach / P) + 1 if reach > 0 else -1; var want := (2 * r + 1) * (2 * r + 1) if reach > 0 else 0
	while used.size() > want: used.pop_back().queue_free()
	while used.size() < want: var o := MeshInstance3D.new(); o.mesh = mesh; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); used.append(o)
func update(c: Vector3, dt: float) -> void: # camera in world metres
	if reach <= 0: return
	visible = c.y - Map.raw(c.x, c.z) < TOP; if not visible: return
	var e := Vector2(c.x, c.z); mat.set_shader_parameter("eye", e); mask_t += dt
	if e.distance_to(mask_c) > 24 or mask_t > 4: _mask(e) # new buildings, too
	var t := Vector2i(floori(c.x / P), floori(c.z / P)); if t == last: return
	last = t; var r := ceili(reach / P) + 1; var i := 0
	for x in range(-r, r + 1): for z in range(-r, r + 1):
		var o := used[i]; i += 1; var q := t + Vector2i(x, z); var near := Vector2(maxf(0, absf(x) - 1), maxf(0, absf(z) - 1)).length() * P; o.visible = near < reach; if not o.visible: continue
		var lo := 1e9; var hi := -1e9
		for k in 9: var h := Map.height((q.x + (k % 3) * .5) * P, (q.y + (k / 3) * .5) * P); lo = minf(lo, h); hi = maxf(hi, h)
		o.position = Vector3(q.x * P, 0, q.y * P); o.custom_aabb = AABB(Vector3(-1, lo - 3, -1), Vector3(P + 2, hi - lo + 7, P + 2)); o.set_instance_shader_parameter("patch_at", Vector4(q.x * P, q.y * P, 4 if world.fine.has(world.piece((q.x + .5) * P, (q.y + .5) * P)) else 1, 0))
func _mask(e: Vector2) -> void: # where nothing grows
	mask_c = e; mask_t = 0; var side := MASK * STEP; var o := (e - Vector2(side, side) / 2).snapped(Vector2.ONE * STEP); var all := Rect2(o, Vector2(side, side)); img.fill(Color.BLACK)
	var dot := func(p: Vector2, r: float) -> void: img.fill_rect(Rect2i(Vector2i(((p - o - Vector2(r, r)) / STEP).round()), Vector2i.ONE * maxi(1, roundi(2 * r / STEP))), Color.WHITE)
	var seen := {}
	for i in range(floori(all.position.x / 500), floori(all.end.x / 500) + 1): for j in range(floori(all.position.y / 500), floori(all.end.y / 500) + 1):
		var l = Map.rhash.get(Vector2i(i, j)); if l == null: continue
		for q in range(0, l.size(), 2): seen[l[q] * 4096 + l[q + 1]] = 1
	for id in seen:
		var E: Dictionary = Map.re[id / 4096]; var i: int = (id % 4096) * 2; var a := Vector2(E.p[i], E.p[i + 1]); var b := Vector2(E.p[i + 2], E.p[i + 3]); var L := a.distance_to(b); if L < .5: continue
		var r: float = Map.ROADW[E.cls] * .5 + .3; var near := all.grow(r); var s := 0.0
		while s <= L: # a row of small squares along the road
			var p := a.lerp(b, s / L); if near.has_point(p): dot.call(p, r)
			else: s += maxf(0, Geometry2D.get_closest_point_to_segment(e, a, b).distance_to(p) - side * .75)
			s += 1.0
	for q in world.zones: if q[2] > 40 and q.size() == 4 and all.intersects(Rect2(q[0] - q[2], q[1] - q[3], 2 * q[2], 2 * q[3])): img.fill_rect(Rect2i(Vector2i((Vector2(q[0] - q[2], q[1] - q[3]) - o) / STEP), Vector2i(Vector2(q[2], q[3]) * 2 / STEP)), Color.WHITE)
	for i in range(floori(all.position.x / 500), floori(all.end.x / 500) + 1): for j in range(floori(all.position.y / 500), floori(all.end.y / 500) + 1): # floors and walls of the temples
		for m in world.temple.marks.get(Vector2i(i, j), []): var ex: float = absf(m[2] * m[4]) + absf(m[3] * m[5]); var ez: float = absf(m[2] * m[5]) + absf(m[3] * m[4]); img.fill_rect(Rect2i(Vector2i(((Vector2(i * 500 + m[0] - ex, j * 500 + m[1] - ez) - o) / STEP).round()), Vector2i((Vector2(ex, ez) * 2 / STEP).ceil())), Color.WHITE)
	for f in Map.meta.FLAGS: var p := Vector2(f.x, f.z); if all.grow(9).has_point(p): dot.call(p, 7.0)
	for x in g.live: if not x.unit: var p := Vector2(x.pos.x + Map.ox, x.pos.z + Map.oz); if all.grow(x.r).has_point(p): dot.call(p, minf(x.r, 60))
	tex.update(img); mat.set_shader_parameter("mask_at", Vector4(o.x, o.y, side, 0))
