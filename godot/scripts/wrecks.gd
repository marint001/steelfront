extends RefCounted
# What is left of destroyed units and buildings. Vehicles burn out, tanks may lose their turret, aircraft fall burning and crash, ships sink.
const LIFE := 180.0; const MOST := 70 # seconds a wreck stays, and how many there are at once
var g; var list: Array = [] # {n node or null, pos (smoke only), t seconds left, age, how "burn|fall|sink|smoke", vel, spin, size, turret {n, vel, ax, w, rest}}
func clear() -> void:
	for w in list: _free(w)
	list = []
func shift(d: Vector3) -> void:
	for w in list:
		w.pos -= d; if is_instance_valid(w.n): w.n.position -= d
		if w.has("turret") and is_instance_valid(w.turret.n): w.turret.n.position -= d
func _free(w: Dictionary) -> void:
	if is_instance_valid(w.n): w.n.queue_free()
	if w.has("turret") and is_instance_valid(w.turret.n): w.turret.n.queue_free()
func _put(n, pos: Vector3, how: String, t: float, size: float) -> Dictionary:
	var w := {n = n, pos = pos, how = how, t = t, age = 0.0, size = size, vel = Vector3.ZERO, spin = 0.0}; list.append(w)
	if list.size() > MOST: _free(list[0]); list.remove_at(0)
	return w
func smoke(p: Vector3, t: float) -> void: _put(null, p, "smoke", t, 4.0)
func _paint(n: Node, m: Material) -> void:
	if n is GeometryInstance3D: n.material_override = m
	for c in n.get_children(): _paint(c, m)
func add(e: Ent) -> void:
	if not e.unit:
		var L := ruin(e); smoke(e.pos + Vector3(0, 3, 0), 150.0)
		if g.foot.has(e.type): for i in mini(6, L.size()): smoke(e.node.global_transform * Vector3(L[i].x, 2, L[i].z), 120.0) # fires all over the base
		return
	if e.kin == "inf" or (e.gnd and g.ops.on_ship(e)): e.node.queue_free(); return # from a carrier it goes overboard
	var n: Node3D = e.node; n.visible = true
	if e.d.has("ram"): n.queue_free(); return # nothing is left of a sea drone
	match e.cls if e.dom != "sea" else "ship":
		"air":
			_paint(n, Models.burn(false, .2, .68)); var w := _put(n, e.pos, "fall", LIFE, e.r); w.vel = e.vel + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)); w.spin = randf_range(1.6, 3.4) * (1 if randf() < .5 else -1); w.heli = e.dom == "heli"
		"ship": _paint(n, Models.burn(false, .25, .8)); var w := _put(n, e.pos, "sink", 100.0, e.r); w.spin = randf_range(.3, .6) * (1 if randf() < .5 else -1)
		_:
			var tyres: bool = e.m.has("move") and not e.m.tracked; _paint(n, Models.burn(tyres, .12, .72)); var w := _put(n, e.pos, "burn", LIFE, e.r)
			if tyres: n.position -= n.basis.y * .22; n.basis = n.basis * Basis.from_euler(Vector3(randf_range(-.03, .03), 0, randf_range(-.06, .06)))
			if e.m.has("pivot"): e.m.pivot.rotation.x = randf_range(.02, .1)
			if e.type == "tank" and e.m.has("turret") and randf() < .4: _blow_off(w, e)
			elif e.m.has("turret"): e.m.turret.rotation.y += randf_range(-.5, .5)
func _blow_off(w: Dictionary, e: Ent) -> void: # the ammunition goes up and throws the turret away
	var t: Node3D = e.m.turret; var x := t.global_transform; t.get_parent().remove_child(t); g.add_child(t); t.global_transform = x
	w.turret = {n = t, vel = Vector3(randf_range(-4, 4), randf_range(9, 14), randf_range(-4, 4)), ax = Vector3(randf_range(-1, 1), randf_range(-.4, .4), randf_range(-1, 1)).normalized(), w = randf_range(2.5, 5), rest = false, over = randf() < .55}
	g.fx.boom(e.pos + Vector3(0, 2, 0), 14)
func ruin(e: Ent) -> Array: # buildings break off at a jagged height, with rubble underneath
	var hi: Mesh = e.node.mesh; var h := 0.0; for c in [e.node] + e.node.find_children("*", "MeshInstance3D", true, false): if c.mesh: h = maxf(h, c.mesh.get_aabb().end.y)
	_paint(e.node, Models.burn(false, .3, .82, clampf(h * .3, 3.2, 9.0)))
	if hi == null or Models.simple: return []
	var big: bool = g.foot.has(e.type); var most := 700 if big else 170
	var a := hi.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var at := []
	for i in 12000 if big else 4000:
		var q := v[randi() % v.size()]; if q.y > 1.4: at.append(q)
		if at.size() >= most: break
	if at.is_empty(): return []
	if Models.rubble == null: var b := BoxMesh.new(); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1.0; b.material = m; Models.rubble = b
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = Models.rubble; mm.instance_count = at.size()
	for i in at.size():
		var s := pow(randf(), 2.2) * 1.9 + .25; var c := randf_range(.07, .3); var q: Vector3 = at[i]
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(g.fx.rv(3)).scaled_local(Vector3(s, s * randf_range(.25, .6), s * randf_range(.4, 1))), Vector3(q.x + randf_range(-1.6, 1.6), randf_range(0, .5), q.z + randf_range(-1.6, 1.6)))); mm.set_instance_color(i, Color(c, c * .95, c * .87))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.visibility_range_end = 4000 if big else 2500; e.node.add_child(o)
	return at
func update(dt: float) -> void:
	var gone := false
	for w in list:
		w.t -= dt; w.age += dt; var n = w.n; var p: Vector3 = n.position if is_instance_valid(n) else w.pos
		match w.how:
			"fall": _fall(w, dt)
			"sink":
				var k := clampf(w.age / 90.0, 0, 1); n.position.y = -pow(k, 2.0) * (w.size * .5 + 22.0); n.rotation.z = w.spin * smoothstep(0.0, .8, k); n.rotation.x = .22 * smoothstep(.2, 1.0, k)
		if w.has("turret") and not w.turret.rest: _turret(w.turret, dt)
		if w.t <= 0: gone = true; continue
		if n != null: n.visible = g.near_cam(p, 30000.0 if w.how == "fall" or w.how == "sink" else 7000.0)
		if not g.near_cam(p, 7000): continue
		var s := clampf(w.size / 4.0, .6, 3.0); var hot: bool = w.age < 45 or w.how == "sink"; var top := p + Vector3(randf_range(-.5, .5) * s, 1.6 * s, randf_range(-.5, .5) * s); if w.how == "sink": top = Vector3(p.x, maxf(p.y, 0) + 5, p.z) + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
		if w.how == "fall":
			g.fx.emit(0, p + g.fx.rv(1), g.fx.rv(1.5), 4.5, 1.4 * s, 5.0 * s, Color(.07, .065, .06, .6), .5, .3); g.fx.emit(1, p + g.fx.rv(1), w.vel * .8, .35, 1.6 * s, .5, Color(1, .5, .15, 1))
			continue
		if randf() < dt * (5.0 if hot else 2.0): g.fx.emit(0, top, Vector3(randf_range(-.5, .5), 3, randf_range(-.5, .5)), 6, 1.1 * s, 5.5 * s, Color(.06, .055, .05, .55 if hot else .3), .3, .4)
		if hot and randf() < dt * 9 and g.near_cam(p, 1500): g.fx.emit(1, top - Vector3(0, .5 * s, 0), Vector3(0, 1.8, 0), .7, .8 * s, .3, Color(1, .5, .14, .9), .2)
	if gone:
		for w in list: if w.t <= 0: _free(w)
		list = list.filter(func(w): return w.t > 0)
func _fall(w: Dictionary, dt: float) -> void:
	var n: Node3D = w.n; w.vel.y -= 9.8 * dt; w.vel *= 1.0 - (.25 if w.heli else .05) * dt; n.position += w.vel * dt
	if w.heli: n.rotate_y(w.spin * dt); n.rotate_object_local(Vector3.RIGHT, .12 * dt)
	else:
		var f: Vector3 = g.turn_to(n.basis.z.normalized(), w.vel.normalized(), .5 * dt); var x := n.basis.x - f * n.basis.x.dot(f); if x.length_squared() > .01: x = x.normalized(); n.basis = Basis(x, f.cross(x), f)
		n.rotate_object_local(Vector3(0, 0, 1), w.spin * dt)
	var h: float = Map.gh(n.position)
	if h < 0 and n.position.y < 0: n.position.y = 0; g.fx.boom(n.position, 12, true); w.t = 0; return
	if n.position.y > h + .5 or h < 0: return
	var yaw := atan2(n.basis.z.x, n.basis.z.z); var p := n.position; var e := 4.0; var up := Vector3(Map.gh(p - Vector3(e, 0, 0)) - Map.gh(p + Vector3(e, 0, 0)), 2 * e, Map.gh(p - Vector3(0, 0, e)) - Map.gh(p + Vector3(0, 0, e))).normalized()
	n.basis = Basis(Quaternion(Vector3.UP, up)) * Basis.from_euler(Vector3(randf_range(0, .12), yaw, randf_range(-.3, .3)), EULER_ORDER_YXZ); n.position.y = h - .25; _paint(n, Models.burn(false, .55, .6)); w.how = "burn"; w.age = 0.0; w.t = LIFE; g.fx.boom(p, 24 if w.size > 12 else 13)
func _turret(t: Dictionary, dt: float) -> void:
	var n: Node3D = t.n; t.vel.y -= 9.8 * dt; n.position += t.vel * dt; n.basis = Basis(t.ax, t.w * dt) * n.basis; var h: float = Map.gh(n.position)
	if t.vel.y > 0 or n.position.y > h + .8: return
	t.rest = true; var yaw := randf() * TAU; n.basis = (Basis(Vector3.UP, yaw) * Basis(Vector3(0, 0, 1), PI + randf_range(-.2, .2)) if t.over else Basis.from_euler(Vector3(randf_range(-.1, .1), yaw, randf_range(-.2, .2)))).scaled(n.basis.get_scale()); n.position.y = h + (.95 if t.over else -.1)
	if g.near_cam(n.position, 2000): g.fx.sfx("cannon", n.position, .5); for k in 6: g.fx.emit(0, n.position, g.fx.rv(2) + Vector3(0, 1, 0), 2, .8, 3, Color(.5, .45, .35, .5), 1.2)
