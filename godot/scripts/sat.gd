extends RefCounted
# Maps that are zoomed in look like a satellite picture: the ground in its real colours, rivers, houses and trees where they stand, and bases, units and ships
# as photographs of their own models from above. Each map has a small picture of its own that is only drawn again when it moves.
const FROM := 60000.0  # metres: maps wider than this show the picture of the whole country
const HOUSES := 3500.0 # from here on houses and trees
const LEAST := 100.0   # nobody can zoom in further
var g; var views := {}; var tiles := {}; var tops := {}; var busy := {} # tops: [picture, metres it is wide]; busy: photographs being taken
var circle: ArrayMesh; var square: ArrayMesh
func clear() -> void:
	for k in views: views[k].vp.queue_free()
	for t in tiles: if tiles[t][0] >= 0: WorkerThreadPool.wait_for_task_completion(tiles[t][0])
	views = {}; tiles = {}
func zoom(n: float, inward: bool, most: float) -> float: return clampf(n * (.72 if inward else 1.39), LEAST, most) # one click of the wheel

# ---------------- ground ----------------
func _mat(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(path); for k in ["hmap", "cover", "noise_tex", "grain", "half_size", "zmask", "zlist"]: m.set_shader_parameter(k, g.world.tmat.get_shader_parameter(k))
	return m
func ground(o: CanvasItem, size: Vector2, cx: float, cz: float, sp: float, houses := HOUSES) -> Texture2D: # the picture for one map
	var id := o.get_instance_id(); var px := Vector2i(size.ceil()); var c := Vector2(cx, cz)
	if not views.has(id):
		var vp := SubViewport.new(); vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; g.add_child(vp); var land := ColorRect.new(); land.material = _mat("res://shaders/sat.gdshader"); vp.add_child(land)
		var all := Node2D.new(); vp.add_child(all); var water := MeshInstance2D.new(); water.material = _mat("res://shaders/sat_river.gdshader"); all.add_child(water); var things := Node2D.new(); all.add_child(things); views[id] = {vp = vp, land = land, all = all, water = water, things = things, box = Rect2(), key = [], has = {}}
	var V: Dictionary = views[id]; var k := size.x / sp; var area := size / k; var see := Rect2(c - area / 2, area); var fresh := false
	if not V.box.encloses(see): # the rivers around here
		V.box = see.grow(sp * .6); var o0: Vector2 = V.box.position; V.org = o0; V.water.mesh = _rivers(V.box.grow(300), o0); V.water.material.set_shader_parameter("from", o0); fresh = true
		for t in V.has: for n in V.has[t]: n.queue_free()
		V.has = {}
	if sp <= houses: fresh = _things(V, see) or fresh
	V.things.visible = sp <= houses
	var key := [c, sp, px, sp <= houses]
	if key != V.key or fresh:
		V.key = key; V.vp.size = px; V.land.size = px; var m: ShaderMaterial = V.land.material; m.set_shader_parameter("at", c); m.set_shader_parameter("area", Vector2(px) / k); m.set_shader_parameter("m", 1 / k); V.water.material.set_shader_parameter("m", 1 / k); V.all.position = Vector2(px) / 2 + (V.org - c) * k; V.all.scale = Vector2.ONE * k; V.vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	return V.vp.get_texture()
func _rivers(box: Rect2, o: Vector2) -> ArrayMesh:
	var L: Array = g.world.river_parts(box, true); if L.is_empty(): return null
	var v := PackedVector2Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array()
	for q in L:
		var e := v.size(); for i in 2: for sd in [1.0, -1.0]: v.append(q[i] - o + q[3 + i] * q[7 + i] * sd); uv.append(Vector2(q[5 + i], 0))
		idx.append_array([e, e + 2, e + 1, e + 2, e + 3, e + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

# ---------------- houses and trees ----------------
func _things(V: Dictionary, see: Rect2) -> bool: # true when something was added. They are worked out on other processors, like those in the landscape
	var new := false; var T := 500.0; var running := 0; var want := {}
	for t in tiles: if tiles[t][0] >= 0: running += 1
	for i in range(floori(see.position.x / T), floori(see.end.x / T) + 1): for j in range(floori(see.position.y / T), floori(see.end.y / T) + 1):
		var t := Vector2i(i, j); want[t] = 1; if V.has.has(t): continue
		if not tiles.has(t):
			if running < 4: running += 1; var out := [null]; tiles[t] = [WorkerThreadPool.add_task(func() -> void: out[0] = g.world.scenery(t)), out]
			continue
		if tiles[t][0] >= 0:
			if not WorkerThreadPool.is_task_completed(tiles[t][0]): continue
			WorkerThreadPool.wait_for_task_completion(tiles[t][0]); tiles[t][0] = -1
		V.has[t] = _tile(V, t, tiles[t][1][0]); new = true
	if tiles.size() > 200: for t in tiles.keys(): if tiles[t][0] < 0 and not want.has(t): tiles.erase(t)
	return new
func _tile(V: Dictionary, t: Vector2i, q: Dictionary) -> Array:
	if circle == null: circle = _disc(7); square = _disc(4)
	var at: Vector2 = Vector2(t) * 500.0 - V.org; var L := []
	for s in [["ho", "hc", 1.0, Color(.62, .32, .24)], ["tr", "tc", 3.4, Color(.17, .27, .11)], ["pa", "pc", 2.5, Color(.25, .36, .14)], ["co", "cc", 3.4, Color(.24, .37, .12)]]: # houses, trees, sugar palms, coconut trees
		var xf: Array = q[s[0]]; if xf.is_empty(): continue
		for shade in 2:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_2D; mm.use_colors = true; mm.mesh = square if s[0] == "ho" else circle; mm.instance_count = xf.size()
			for i in xf.size():
				var X: Transform3D = xf[i]; var b := X.basis; var p := at + Vector2(X.origin.x, X.origin.z) + (Vector2(2.0, 2.0) if shade == 0 else Vector2.ZERO)
				mm.set_instance_transform_2d(i, Transform2D(Vector2(b.x.x, b.x.z) * s[2], Vector2(b.z.x, b.z.z) * s[2], p)); mm.set_instance_color(i, Color(.04, .06, .03, .45) if shade == 0 else s[3] * q[s[1]][i] * (.85 + .3 * fposmod(X.origin.x * 7.3, 1.0)))
			var o := MultiMeshInstance2D.new(); o.multimesh = mm; V.things.add_child(o); L.append(o)
	var W: Array = g.world.temple.marks.get(t, []) # temples: floors, walls, roofs
	if not W.is_empty():
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_2D; mm.use_colors = true; mm.mesh = square; mm.instance_count = W.size()
		for i in W.size(): var w: Array = W[i]; mm.set_instance_transform_2d(i, Transform2D(Vector2(w[4], -w[5]) * w[2] * 2, Vector2(w[5], w[4]) * w[3] * 2, at + Vector2(w[0], w[1]))); mm.set_instance_color(i, w[6])
		var o := MultiMeshInstance2D.new(); o.multimesh = mm; V.things.add_child(o); L.append(o)
	return L
func _disc(n: int) -> ArrayMesh:
	var v := PackedVector2Array(); var r := .7071 if n == 4 else 1.0; for i in n: v.append(Vector2.from_angle(TAU * (i + .5) / n) * r)
	var idx := PackedInt32Array(); for i in range(1, n - 1): idx.append_array([0, i, i + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_INDEX] = idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

# ---------------- photographs from above ----------------
func top(e: Ent) -> Array: # [picture, metres it is wide], or [] while it is being taken
	var k := "%s/%s/%d/%d" % [e.fac, g.fort.look(e), e.gen if e.unit else 1, e.team]
	if tops.has(k): return tops[k]
	if not busy.has(k) and busy.size() < 2: busy[k] = 1; _photo(k, e)
	return []
func _photo(k: String, e: Ent) -> void:
	var m: Dictionary = Models.build(e.fac, g.fort.look(e) + ("_old" if e.unit and e.gen == 0 else ""), e.team, e.team == 1 and (g.mixed(0) or g.S.fb == e.fac)); var root: Node3D = m.root
	var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; g.add_child(vp); vp.add_child(root)
	if m.has("lod"): for q in m.lod: q[0].visibility_range_end = 0.0; q[0].visibility_range_end_margin = 0.0; q[1].visible = false; q[2].visible = false # the detailed version, whatever the distance
	var box := AABB(); for n in root.find_children("*", "MeshInstance3D", true, false) + [root]:
		if n is MeshInstance3D and n.mesh != null and n.visible: var b: AABB = root.global_transform.affine_inverse() * n.global_transform * n.mesh.get_aabb(); box = b if box.size == Vector3.ZERO else box.merge(b)
	var w := 2 * maxf(maxf(absf(box.position.x), absf(box.end.x)), maxf(absf(box.position.z), absf(box.end.z))) * 1.02; vp.size = Vector2i.ONE * (1600 if w > 400 else 512 if w > 60 else 256)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = w; c.near = .1; c.far = box.size.y + 40; c.position = Vector3(0, box.end.y + 10, 0); c.rotation = Vector3(-PI / 2, 0, 0); vp.add_child(c)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0, 0, 0, 0); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(.75, .8, .9); env.ambient_light_energy = .75; c.environment = env
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, 45, 0); sun.light_energy = 1.25; sun.shadow_enabled = false; vp.add_child(sun); vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await g.get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not is_instance_valid(vp): return
	var im := vp.get_texture().get_image(); im.generate_mipmaps(); tops[k] = [ImageTexture.create_from_image(im), w]; busy.erase(k); vp.queue_free()
func stamp(o: CanvasItem, e: Ent, c: Vector2, k: float, least := 16.0) -> bool: # puts the photograph on the map when it is large enough to see something
	if not g.foot.has(e.type) and e.r * 2 * k < least * .5: return false
	var t := top(e); if t.is_empty() or t[1] * k < least: return false
	var s: float = t[1] * k; o.draw_set_transform(c, -e.yaw); o.draw_texture_rect(t[0], Rect2(-s / 2, -s / 2, s, s), false); o.draw_set_transform(Vector2.ZERO); return true

# ---------------- signs for airports and harbours ----------------
func sign_(o: CanvasItem, ty: String, c: Vector2, col: Color) -> void:
	var b := Rect2(c - Vector2(10, 10), Vector2(20, 20)); o.draw_rect(b.grow(1.5), Color(0, 0, 0, .75)); o.draw_rect(b, col); var W := Color.WHITE
	if ty == "air":
		o.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(1.6, -5), c + Vector2(1.6, -1.5), c + Vector2(8, 3), c + Vector2(8, 4.8), c + Vector2(1.6, 2.6), c + Vector2(1.2, 5.6), c + Vector2(3.4, 7.4), c + Vector2(3.4, 8.4), c + Vector2(0, 7.6), c + Vector2(-3.4, 8.4), c + Vector2(-3.4, 7.4), c + Vector2(-1.2, 5.6), c + Vector2(-1.6, 2.6), c + Vector2(-8, 4.8), c + Vector2(-8, 3), c + Vector2(-1.6, -1.5), c + Vector2(-1.6, -5)]), W)
	else:
		o.draw_arc(c + Vector2(0, -5.8), 1.9, 0, TAU, 12, W, 1.5, true); o.draw_line(c + Vector2(0, -4), c + Vector2(0, 7.5), W, 1.8, true); o.draw_line(c + Vector2(-3.6, -1.8), c + Vector2(3.6, -1.8), W, 1.8, true); o.draw_arc(c + Vector2(0, .8), 6.6, .3, PI - .3, 14, W, 1.8, true)
