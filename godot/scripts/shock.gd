extends RefCounted
# The shock wave of the largest bombs (g.shk), the same for both sides. A weapon has it with `wave` = [metres, damage] (src/js/giant.js), on top of its blast.
# It runs outwards at the speed of sound, so those further away are hit later, and does less the further it gets. Soldiers, trucks, aircraft and light defences
# suffer most, tanks, ships and the large buildings of a base hardly anything. Who stands behind a hill gets a quarter. Like every blast it does nothing to one's own side.
const SPEED := 340.0
const HURT := {soft = 1.0, air = 1.0, armor = .12, ship = .1, struct = .12}; const LIGHT := .8 # share of the damage by kind of target; LIGHT: defences
const SHADE := .25     # behind a hill
const ABOVE := 40.0    # metres over the ground where it starts when it is asked what a hill hides
const SEEN := 9000.0   # metres from the camera at which the ring of dust is drawn
var g; var L: Array = [] # {x, y, z in world metres, r how far it is, w, team, own, hurt: false on the PC of a guest, who is told what was hit}
func clear() -> void: L = []
func chute(p: Dictionary) -> void: # the MOAB is pulled out of the ramp on a sled by a parachute, which falls away after a few seconds
	var c: Node3D = Models.build("us", "chute", p.team).root; p.node.add_child(c); c.rotation.x = -PI / 2; c.scale = Vector3(.2, .8, .2); var t := c.create_tween(); t.tween_property(c, "scale", Vector3(.9, 1, .9), .8); t.tween_interval(2.0); t.tween_property(c, "scale", Vector3(.05, 1, .05), .5); t.tween_callback(c.queue_free)
func start(p: Dictionary) -> void: # called by g.burst
	if p.w.wave.is_empty(): return
	if g.near_cam(p.pos, 12000): _cloud(p.pos, p.w.splash)
	L.append({x = p.pos.x + Map.ox, y = p.pos.y, z = p.pos.z + Map.oz, r = 0.0, w = p.w, team = p.team, own = p.get("owner")})
func update(dt: float, hurt := true) -> void:
	if L.is_empty(): return
	for q in L:
		var R: float = q.w.wave[0]; var r0: float = q.r; q.r = minf(R, r0 + SPEED * dt); var c := Map.local(q.x, q.z, q.y)
		if hurt: _hit(q, c, r0)
		if g.near_cam(c, SEEN): _dust(c, r0, q.r, R)
	L = L.filter(func(q): return q.r < q.w.wave[0])
func force(e: Ent, w: Dictionary, d: float) -> float: # damage at this distance in the open
	return w.wave[1] * clampf(1 - d / w.wave[0], 0, 1) * (LIGHT if not e.unit and e.aux else HURT[e.cls])
func _hit(q: Dictionary, c: Vector3, r0: float) -> void: # everybody it has reached since the last time
	for e: Ent in g.live.duplicate():
		if e.team == q.team or not e.alive: continue
		var d: float = maxf(0, g.gap(e, c)); if d >= q.r or d < r0 or d >= q.w.wave[0]: continue
		var a := force(e, q.w, d); if d > 60 and not Map.los(c + Vector3(0, ABOVE, 0), e.center() + Vector3(0, 2, 0)): a *= SHADE
		g.damage(e, a, q.own, Vector3.INF, {})
func _dust(c: Vector3, r0: float, r1: float, R: float) -> void: # a ring that runs over the ground
	var n := 30; var k := 1 - r1 / R; var turn := randf() * TAU
	for i in n:
		var a := turn + TAU * i / n; var o := Vector3(cos(a), 0, sin(a)); var p := c + o * randf_range(r0, r1); p.y = Map.ghw(p) + 2
		g.fx.emit(0, p, o * 150 + Vector3(0, randf_range(2, 9), 0), randf_range(.3, .6), 9, 26, Color(.62, .57, .48, .1 + .32 * k), 1.5, .3)
func _cloud(c: Vector3, s: float) -> void: # the smoke that stands over the place for half a minute: a stem and a cap that climb
	for i in 46:
		var cap: bool = i % 3 > 0; var o := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * s * (.3 if cap else .12); var y := s * (randf_range(.5, .9) if cap else randf_range(0, .6)); var g0 := randf_range(.2, .32)
		g.fx.emit(0, c + o + Vector3(0, y, 0), o * .12 + Vector3(0, s * (.09 if cap else .05), 0), randf_range(16, 30), s * .22, s * (.55 if cap else .3), Color(g0, g0 * .93, g0 * .85, .55), .12, .4)
