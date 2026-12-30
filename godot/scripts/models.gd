extends Node
# Unit and structure models exported from the original game (data/models.json). Units with a detailed model (src/js/detail.js,
# data/detail.bin) use that one instead: full detail near the camera, a light version beyond. The distance grows with the size: 180 m for a tank.
const FAR := 28.0 # times the radius
var detail := 1.0 # from the settings
func reach(m: Dictionary) -> void: # how far a model keeps its full detail
	for q in m.get("lod", []): var far: float = clampf(q[3] * detail, 40, 4000); q[0].visibility_range_end = far; q[1].visibility_range_begin = far; q[2].visibility_range_end = far; if m.has("near"): m.near = far
const TEAMCOL := [Color(.24, .55, 1.0), Color(1.0, .29, .24)]
var src: Dictionary; var det: Dictionary; var raw: PackedByteArray; var paints := {}; var simple := false # simple: ignore the detailed models, to compare
var cache := {}
var mat: StandardMaterial3D
var burnt := {}; var rubble: Mesh; var glass: ShaderMaterial
func _ready() -> void:
	src = JSON.parse_string(FileAccess.get_file_as_string("res://data/models.json"))
	var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/detail.json")); det = D.models; raw = FileAccess.get_file_as_bytes("res://data/detail.bin").decompress(int(D.size), FileAccess.COMPRESSION_DEFLATE)
	mat = StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = .62; mat.metallic = .1; mat.metallic_specular = .4
func _mesh(n: Dictionary, team: int, tan: bool) -> ArrayMesh:
	var v := Marshalls.base64_to_raw(n.v).to_float32_array()
	if v.is_empty(): return null
	var nn := Marshalls.base64_to_raw(n.n).to_float32_array(); var c := Marshalls.base64_to_raw(n.c).to_float32_array()
	var pv := PackedVector3Array(); var pn := PackedVector3Array(); var pc := PackedColorArray(); var cnt := v.size() / 3
	pv.resize(cnt); pn.resize(cnt); pc.resize(cnt)
	for i in cnt:
		pv[i] = Vector3(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]); pn[i] = Vector3(nn[i * 3], nn[i * 3 + 1], nn[i * 3 + 2])
		if c[i * 4 + 3] < .5: pc[i] = TEAMCOL[team]
		else: pc[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2]) * (Color(1.9, 1.55, 1.25) if tan else Color(1.25, 1.25, 1.25))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = pv; a[Mesh.ARRAY_NORMAL] = pn; a[Mesh.ARRAY_COLOR] = pc
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, mat); return m
func _detail_mesh(q: Array) -> ArrayMesh: # q = [byte offset, vertices]: positions, normals, colours, uv one after the other
	var at := int(q[0]); var n := int(q[1])
	if n == 0: return null
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = raw.slice(at, at + n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = raw.slice(at + n * 12, at + n * 24).to_vector3_array(); a[Mesh.ARRAY_COLOR] = raw.slice(at + n * 24, at + n * 40).to_color_array(); a[Mesh.ARRAY_TEX_UV] = raw.slice(at + n * 40, at + n * 48).to_vector2_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _paint(S: Dictionary, team: int, tan: bool, moving := false) -> ShaderMaterial:
	var camo: Array = S.camo; var pan: Array = S.get("panel", [0, 0, 0, 0]); var key: String = "%s/%s/%s/%d/%s/%s" % [camo, S.scale, S.dust, team, tan, pan] + (S.spin.left(400).md5_text() + str(S.spin.length()) if moving else "")
	if not paints.has(key):
		var m := ShaderMaterial.new(); m.shader = load("res://scripts/paint_move.gdshader" if moving else "res://scripts/paint.gdshader"); m.set_shader_parameter("team", TEAMCOL[team]); m.set_shader_parameter("spots", S.scale); m.set_shader_parameter("dusty", S.dust); m.set_shader_parameter("panel", Vector4(pan[0], pan[1], pan[2], pan[3]))
		m.set_shader_parameter("camo_a", Color(.47, .36, .24) if tan else Color.hex(int(camo[0]) * 256 + 255)); m.set_shader_parameter("camo_b", Color.hex(int(camo[1]) * 256 + 255)); m.set_shader_parameter("amount_b", 0.0 if tan else 1.0)
		if tan: m.set_shader_parameter("tint", Vector3(1.95, 1.5, 1.35))
		if moving: var b := Marshalls.base64_to_raw(S.spin); m.set_shader_parameter("spin", ImageTexture.create_from_image(Image.create_from_data(b.size() / 32, 2, false, Image.FORMAT_RGBAF, b)))
		paints[key] = m
	return paints[key]
# holes and soot where a building was hit, see repairs.gd; without hits it gets its own paint back
func hurt(m: Dictionary, hits: Array) -> void:
	if not m.has("skin"): return
	if hits.is_empty(): for q in m.skin: q.material_override = m.paint
	if hits.is_empty(): return
	if not m.has("hurt"): m.hurt = m.paint.duplicate(); m.hurt.shader = load("res://scripts/hurt.gdshader")
	var a := PackedVector4Array(); for h in hits.slice(0, 24): a.append(Vector4(h.x, h.y, h.z, 0.0 if h.run else h.r)) # a runway gets a crater of its own
	var n := a.size(); a.resize(24); m.hurt.set_shader_parameter("hits", a); m.hurt.set_shader_parameter("n_hits", n)
	for q in m.skin: q.material_override = m.hurt
func brick() -> Mesh: # a piece of a broken house, coloured one by one in a MultiMesh
	if rubble == null: var b := BoxMesh.new(); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1.0; b.material = m; rubble = b
	return rubble
# burnt out, see wrecks.gd. tyres: they burn off the rims; cut: buildings break off around this height
func burn(tyres: bool, dent: float, holes: float, cut := 1e6) -> ShaderMaterial:
	var key: Array = [tyres, dent, holes, roundi(cut), randi() % 4]
	if not burnt.has(key):
		var m := ShaderMaterial.new(); m.shader = load("res://scripts/wreck.gdshader"); m.set_shader_parameter("tyres", 0.0 if tyres else 1.0); m.set_shader_parameter("dent", dent); m.set_shader_parameter("holes", holes); m.set_shader_parameter("cut", cut); m.set_shader_parameter("seed", Vector3(key[4] * 13.7, key[4] * 5.3, key[4] * 9.1)); burnt[key] = m
	return burnt[key]
# a missile, bomb or shell with its nose at +z, see src/js/detail_weapons.js. Small ones are drawn up to twice their size, or nobody could follow them.
var flame: Mesh
func wsize(k: String) -> float: return clampf(2.4 / det.wpn[k].len, 1.0, 2.2)
func wlen(k: String) -> float: return det.wpn[k].len * wsize(k) if det.wpn.has(k) else 3.0
func wtail(k: String) -> float: # where the engine ends, in metres behind the middle
	if not det.wpn.has(k): return 2.0
	var t = det.wpn[k].tail; return (-float(t) if t != null else det.wpn[k].len / 2) * wsize(k)
func weapon(k: String, burning: bool) -> Node3D:
	var S: Dictionary = det.wpn[k]; var key := "wpn/" + k; var h := Node3D.new(); var s := wsize(k)
	if not cache.has(key): cache[key] = [_detail_mesh(S.nodes[0].hi), _detail_mesh(S.nodes[0].lo)]
	for i in 2:
		var o := MeshInstance3D.new(); o.mesh = cache[key][i]; o.material_override = _paint(S, 0, false); o.scale = Vector3.ONE * s; h.add_child(o)
		if i == 0: o.visibility_range_end = 70.0
		else: o.visibility_range_begin = 70.0; o.visibility_range_end = 6000.0; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if S.has("fold"): # glide bombs: wings that open after the release, see _proj_fx in game.gd
		var W := []; h.set_meta("wings", W)
		for n in range(1, S.nodes.size()):
			var N: Dictionary = S.nodes[n]; var kn := "%s/%d" % [key, n]; if not cache.has(kn): cache[kn] = [_detail_mesh(N.hi), _detail_mesh(N.lo)]
			var arm := Node3D.new(); arm.position = Vector3(N.m[12], N.m[13], N.m[14]) * s; arm.rotation.y = S.fold[n - 1]; h.add_child(arm); W.append([arm, float(S.fold[n - 1])])
			for i in 2:
				var o := MeshInstance3D.new(); o.mesh = cache[kn][i]; o.material_override = _paint(S, 0, false); o.scale = Vector3.ONE * s; arm.add_child(o)
				if i == 0: o.visibility_range_end = 70.0
				else: o.visibility_range_begin = 70.0; o.visibility_range_end = 6000.0; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if burning and S.tail != null:
		if flame == null:
			var c := CylinderMesh.new(); c.top_radius = .5; c.bottom_radius = .02; c.height = 1; c.radial_segments = 10; c.rings = 1; c.cap_top = false; c.cap_bottom = false; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, .62, .25, .8); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_receive_shadows = true; c.material = m; flame = c
		var d: float = clampf(S.len * .07, .1, .55) * s
		var fire := []; h.set_meta("fire", fire) # game.gd puts it out when the motor stops
		for q in [[1.0, 5.0], [.55, 2.6]]: # a wide orange cone around a short bright one
			var o := MeshInstance3D.new(); o.mesh = flame; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.rotation.x = PI / 2; o.scale = Vector3(d * q[0] * 1.5, d * q[1], d * q[0] * 1.5); o.position.z = float(S.tail) * s - d * q[1] / 2; o.visibility_range_end = 3000; h.add_child(o); fire.append(o)
	return h
# {root, turret, pivot, rotor, tr, dish, mz:[[node, position, direction]], maxE}
func build(fac: String, type: String, team: int, tan := false) -> Dictionary:
	var rich: bool = det[fac].has(type) and not (simple and src[fac].has(type)); var S: Dictionary = det[fac][type] if rich else src[fac][type]; var key := "%s/%s" % [fac, type] if rich else "%s/%s/%d/%s" % [fac, type, team, tan]
	if rich and not cache.has(key): cache[key] = S.nodes.map(func(n): return [_detail_mesh(n.hi), _detail_mesh(n.lo)])
	if not cache.has(key): cache[key] = S.nodes.map(func(n): return _mesh(n, team, tan))
	var out := {maxE = S.maxE, mz = [], gy = S.get("gy", 1.0)}; var by := {}; if S.has("rp"): out.rp = S.rp
	if S.has("rp2"): out.rp2 = S.rp2 # a second place on the roof, for the anti-tank missile (extras.gd)
	if S.has("sweep"): out.sweep = S.sweep # wings that swing, parts w1 and w2
	for i in S.nodes.size():
		var n: Dictionary = S.nodes[i]; var o := MeshInstance3D.new()
		if rich:
			var base: float = clampf(S.r * FAR, 90, 2500); var far: float = clampf(base * detail, 40, 4000); var l := MeshInstance3D.new(); o.mesh = cache[key][i][0]; l.mesh = cache[key][i][1]; o.visibility_range_end = far; l.visibility_range_begin = far; o.visibility_range_end_margin = 8; l.visibility_range_begin_margin = 8
			var sh := MeshInstance3D.new(); sh.mesh = l.mesh; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; sh.visibility_range_end = far; sh.visibility_range_end_margin = 8; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # the light version casts the shadow, that saves two thirds of the triangles
			for q in [o, l, sh]: q.material_override = _paint(S, team, tan)
			if n.name == "canopy":
				if glass == null: glass = ShaderMaterial.new(); glass.shader = load("res://scripts/canopy.gdshader")
				o.material_override = glass
			if i == 0: out.skin = [o, l, sh]; out.paint = o.material_override
			if i == 0 and S.has("spin"): o.material_override = _paint(S, team, tan, true); o.set_instance_shader_parameter("roll", Vector4.ZERO); out.move = o; out.near = far; out.tracked = S.get("tracked", false)
			o.add_child(l); o.add_child(sh); if not out.has("lod"): out.lod = []
			out.lod.append([o, l, sh, base])
		else: o.mesh = cache[key][i]
		var e: Array = n.m
		o.transform = Transform3D(Basis(Vector3(e[0], e[1], e[2]), Vector3(e[4], e[5], e[6]), Vector3(e[8], e[9], e[10])), Vector3(e[12], e[13], e[14]))
		by[n.name] = o
		if n.parent == null: out.root = o
		else: by[n.parent].add_child(o); out[n.name] = o
	for m in S.mz: out.mz.append([by[m.node], Vector3(m.p[0], m.p[1], m.p[2]), Vector3(m.d[0], m.d[1], m.d[2])])
	return out
