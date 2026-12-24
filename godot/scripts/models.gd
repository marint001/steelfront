extends Node
# Unit and structure models exported from the original game (data/models.json).
const TEAMCOL := [Color(.24, .55, 1.0), Color(1.0, .29, .24)]
var src: Dictionary
var cache := {}
var mat: StandardMaterial3D
var wreck: StandardMaterial3D
func _ready() -> void:
	src = JSON.parse_string(FileAccess.get_file_as_string("res://data/models.json"))
	mat = StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = .62; mat.metallic = .1; mat.metallic_specular = .4
	wreck = StandardMaterial3D.new(); wreck.albedo_color = Color(.045, .042, .04); wreck.roughness = 1.0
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
# {root, turret, pivot, rotor, tr, dish, mz:[[node, Vector3]], maxE}
func build(fac: String, type: String, team: int, tan := false) -> Dictionary:
	var S: Dictionary = src[fac][type]; var key := "%s/%s/%d/%s" % [fac, type, team, tan]
	if not cache.has(key): cache[key] = S.nodes.map(func(n): return _mesh(n, team, tan))
	var out := {maxE = S.maxE, mz = []}; var by := {}
	for i in S.nodes.size():
		var n: Dictionary = S.nodes[i]; var o := MeshInstance3D.new(); o.mesh = cache[key][i]; var e: Array = n.m
		o.transform = Transform3D(Basis(Vector3(e[0], e[1], e[2]), Vector3(e[4], e[5], e[6]), Vector3(e[8], e[9], e[10])), Vector3(e[12], e[13], e[14]))
		by[n.name] = o
		if n.parent == null: out.root = o
		else: by[n.parent].add_child(o); out[n.name] = o
	for m in S.mz: out.mz.append([by[m.node], Vector3(m.p[0], m.p[1], m.p[2])])
	return out
