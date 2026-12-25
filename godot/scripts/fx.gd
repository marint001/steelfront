extends Node3D
# Particles (one MultiMesh per kind, motion runs on the GPU), flash lights, sound.
var sm: Array = []; var time := 0.0; var run := 1.0; var lights: Array[OmniLight3D] = []; var li := 0; var shake := 0.0
var wav := {}; var players: Array[AudioStreamPlayer3D] = []; var pi := 0; var beeper: AudioStreamPlayer; var cam: Camera3D
func setup(grain: Texture2D, c: Camera3D) -> void:
	cam = c
	for i in 2:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var q := QuadMesh.new(); q.size = Vector2(2, 2); var m := ShaderMaterial.new(); m.shader = load(["res://shaders/puff.gdshader", "res://shaders/fire.gdshader"][i]); m.set_shader_parameter("grain", grain); q.material = m
		mm.mesh = q; mm.instance_count = [9000, 5000][i]; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.custom_aabb = AABB(Vector3.ONE * -2e5, Vector3.ONE * 4e5); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); sm.append({mm = mm, m = m, n = 0, o = o})
		for k in mm.instance_count: mm.set_instance_transform(k, Transform3D(Basis(Vector3.ZERO, Vector3(-99, .01, 0), Vector3.ZERO), Vector3.ZERO))
	for i in 5: var l := OmniLight3D.new(); l.light_color = Color(1, .65, .3); l.light_energy = 0; add_child(l); lights.append(l)
	for i in 28: var p := AudioStreamPlayer3D.new(); p.unit_size = 60; p.max_distance = 9000; p.attenuation_filter_cutoff_hz = 9000; add_child(p); players.append(p)
	var S := {rifle = [3200, .09, .5], mg = [2500, .09, .5], c30 = [1500, .16, .7], cannon = [700, .7, 1.0], arty = [450, 1.0, 1.0], rocket = [1800, .5, .6], launch = [1300, 1.3, .8], drop = [900, .4, .3], boom = [320, 1.8, 1.0], big = [170, 3.0, 1.0], flare = [4000, .4, .3]}
	for k in S: wav[k] = _noise(S[k][0], S[k][1], S[k][2])
	beeper = AudioStreamPlayer.new(); add_child(beeper)
	for f in [950, 1700, 2100]: wav[f] = _tone(f)
func _noise(cut: float, dur: float, vol: float) -> AudioStreamWAV:
	var n := int(dur * 22050); var b := PackedByteArray(); b.resize(n * 2); var y := 0.0; var y2 := 0.0; var a := 1.0 - exp(-TAU * cut / 22050.0)
	for i in n: y += a * (randf_range(-1, 1) - y); y2 += a * (y - y2); b.encode_s16(i * 2, int(clampf(y2 * exp(-5.5 * i / n) * vol * (3.2 if cut > 600 else 9.0), -1, 1) * 32000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050; w.data = b; return w
func _tone(f: float) -> AudioStreamWAV:
	var n := 1500; var b := PackedByteArray(); b.resize(n * 2)
	for i in n: b.encode_s16(i * 2, 6500 if fmod(i * f / 22050.0, 1.0) < .5 else -6500)
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050; w.data = b; return w
func sfx(k, p: Vector3, v := 1.0) -> void:
	if not wav.has(k) or p.distance_squared_to(cam.global_position) > 2.5e7: return
	var a := players[pi]; pi = (pi + 1) % players.size(); a.stream = wav[k]; a.global_position = p; a.volume_db = linear_to_db(v); a.pitch_scale = randf_range(.93, 1.07); a.play()
func beep(f: int) -> void: beeper.stream = wav[f]; beeper.play()
func _process(dt: float) -> void:
	time += dt * run
	for s in sm: s.m.set_shader_parameter("now", time)
	for l in lights: l.light_energy = maxf(0, l.light_energy - dt * l.light_energy * 9.0 - dt)
	shake = maxf(0, shake - dt * 3)
func shift(d: Vector3) -> void:
	for s in sm: s.o.position -= d
func emit(k: int, p: Vector3, v: Vector3, life: float, s0: float, s1: float, c: Color, drag := 0.0, grav := 0.0) -> void:
	var s: Dictionary = sm[k]; var i: int = s.n; s.n = (i + 1) % s.mm.instance_count
	s.mm.set_instance_transform(i, Transform3D(Basis(v, Vector3(time, life, s0), Vector3(s1, drag, grav)), p - s.o.position)); s.mm.set_instance_color(i, c)
func rv(s: float) -> Vector3: return Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s))
func boom(p: Vector3, size: float, water := false) -> void:
	var d := p.distance_to(cam.global_position); sfx("big" if size > 14 else "boom", p, minf(2.0, .5 + size / 12))
	if d > 12000: return
	var n := int(minf(46, 10 + size * 1.7))
	for i in n: var v := rv(size * 1.4); v.y = absf(v.y) * 1.2; emit(1, p + Vector3(0, .5, 0), v, randf_range(.25, .8), size * .35, size * 1.1, Color(1, randf_range(.35, .6), .12, .8), 3.0)
	for i in int(n * .8):
		var v := rv(size * .7); v.y = absf(v.y) + 1
		if water: emit(0, p, Vector3(v.x, randf_range(size, size * 3), v.z), randf_range(1, 2.4), size * .4, size * 1.2, Color(.8, .88, .92, .7), .6, -14)
		else: emit(0, p + Vector3(0, 1, 0), v, randf_range(2.5, 6), size * .5, size * 2.0, Color(.13, .12, .11, .6), 1.1, .5)
	for i in int(n * .5): emit(1, p, rv(size * 4) + Vector3(0, size * 2, 0), randf_range(.5, 1.3), .25, .05, Color(1, .6, .25, 1), .5, -12)
	var l := lights[li]; li = (li + 1) % lights.size(); l.position = p + Vector3(0, 3, 0); l.omni_range = 40 + size * 8; l.light_energy = minf(16, size * 1.6); shake = minf(1.6, shake + size * 14 / (d + 30))
func muzzle(p: Vector3, s: float) -> void:
	if p.distance_squared_to(cam.global_position) < 4e6: emit(1, p, Vector3.ZERO, .07, s * .5, s, Color(1, .7, .3, 1))
