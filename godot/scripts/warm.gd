extends CanvasLayer
# The first time something new is drawn, the graphics card has to get its shader ready, and that picture comes late: the first
# enemy jet cost 170 ms, the first damaged building 110 ms. So one of every kind is drawn once behind a cover, at the start of the
# game and again when a setting changes how everything is drawn. The driver keeps the result: from the second start on it takes a moment.
# Something with a new shader, or a new StandardMaterial with other flags, belongs into _things(). `--test=warm` measures what is still missing.
const LEAST := 12     # pictures at least
const CALM := 8       # and so many in a row without a new shader
const MOST := 20.0    # seconds, then the game starts anyway
const KINDS := [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]
var g; var on := false; var key := []; var stage: Node3D; var back: ColorRect; var note: Label; var took := 0.0; var made := 0; var keep := {} # keep: a shader whose last material goes away is forgotten and has to be made ready again

func setup(game) -> void:
	g = game; layer = 100; back = ColorRect.new(); back.color = Color(.066, .086, .059); back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); back.theme = g.hud.theme; add_child(back)
	var v := VBoxContainer.new(); back.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH
	for q in [["Steel Front", 60, g.hud.INK], ["Preparing the graphics", 20, g.hud.DIM]]: note = g.hud._lab(q[0], q[1], q[2]); note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(note)
	hide()
func count() -> Array: return KINDS.map(func(k): return RenderingServer.get_rendering_info(k)) # shaders made ready so far, by the reason
func _sum() -> int: return count().reduce(func(a, b): return a + b, 0)
func looks() -> Array: return [g.opt.v.aa, g.opt.v.fx, g.opt.v.shadow] # settings that need other versions of the shaders
func check() -> void: if not on and not key.is_empty() and key != looks(): begin() # after a change in the settings
func begin() -> void:
	if on: return
	key = looks(); on = true; show(); var t0 := Time.get_ticks_msec(); var was := _sum()
	for i in 2: await get_tree().process_frame # the cover first
	stage = Node3D.new(); g.cam.add_child(stage); _things(); var n := 0; var calm := 0; var last := _sum()
	while (n < LEAST or calm < CALM) and Time.get_ticks_msec() - t0 < MOST * 1000:
		for l in g.fx.lights: l.position = stage.to_global(Vector3(0, 6, -40)); l.omni_range = 80; l.light_energy = 2.0
		await get_tree().process_frame; n += 1; var s := _sum(); calm = calm + 1 if s == last else 0; last = s; note.text = "Preparing the graphics" + ".".repeat(1 + int((Time.get_ticks_msec() - t0) / 400.0) % 3)
	_keep(stage); stage.queue_free(); for l in g.fx.lights: l.light_energy = 0
	on = false; hide(); took = (Time.get_ticks_msec() - t0) / 1000.0; made = _sum() - was
	check() # a setting may have changed in the meantime

func _keep(n: Node) -> void:
	if n is GeometryInstance3D:
		if n.material_override != null: keep[n.material_override] = 1
		if n is MeshInstance3D and n.mesh != null: for i in n.mesh.get_surface_count(): var m: Material = n.mesh.surface_get_material(i); if m != null: keep[m] = 1
	for c in n.get_children(): _keep(c)
func _put(o: Node3D, x: float, y := 0.0, z := -60.0) -> Node3D:
	if o.get_parent() != null: o.get_parent().remove_child(o)
	stage.add_child(o); o.position = Vector3(x, y, z); return o
func _box(m: Material) -> MeshInstance3D: var b := BoxMesh.new(); var o := MeshInstance3D.new(); o.mesh = b; o.material_override = m; return o
func _things() -> void: # one of every material, on the kind of mesh it is used for. Smoke and fire, the ground, water and trees are there from the start
	for q in [["us", "tank", -20.0], ["us", "jet", 0.0], ["ru", "heli", 20.0], ["cn", "inf", 8.0], ["us", "ship", -60.0]]: _put(Models.build(q[0], q[1], 0).root, q[2])
	var b: Dictionary = Models.build("us", "air", 0); _put(b.root, 60, 0, -200); Models.hurt(b, [{x = 0.0, y = 1.0, z = 0.0, r = 3.0, run = false}])
	for q in [["tank", true, 1e6], ["air", false, 5.0]]: var w: Dictionary = Models.build("us", q[0], 1); g.wr._paint(w.root, Models.burn(q[1], .2, .5, q[2])); _put(w.root, -30, 10, -120)
	for k in ["tracer", "aim120", "shell_ap"]: _put(g._pnode(k), 5, 5) # game.gd keeps them in a pool, this one is thrown away
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = Models.brick(); mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY); mm.set_instance_color(0, Color.GRAY); var r := MultiMeshInstance3D.new(); r.multimesh = mm; _put(r, 10, 8)
	if g.rep.pit == null: g.rep.pit = g.rep._pit_mesh()
	var pit := MeshInstance3D.new(); pit.mesh = g.rep.pit; _put(pit, 12, 8)
	var line: MeshInstance3D = g.ops.new_line(); var M: ImmediateMesh = line.mesh; M.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); for p in [Vector3.ZERO, Vector3.UP, Vector3.RIGHT, Vector3(1, 1, 0)]: M.surface_add_vertex(p)
	M.surface_end(); _put(line, 14, 8)
	var T = g.world.temple; var s := MultiMesh.new(); s.transform_format = MultiMesh.TRANSFORM_3D; s.use_colors = true; s.mesh = T.stone_block(); s.instance_count = 1; s.set_instance_transform(0, Transform3D.IDENTITY); s.set_instance_color(0, Color.GRAY); var o := MultiMeshInstance3D.new(); o.multimesh = s; o.material_override = T.mat; _put(o, 16, 8)
	var cut: ShaderMaterial = T.mat.duplicate(); cut.shader = T._open(); var c := MeshInstance3D.new(); c.mesh = T.stone_block(); c.material_override = cut; _put(c, 18, 8)
