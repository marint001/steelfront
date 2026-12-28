extends RefCounted
# The rocket sight of helicopters and planes (g.rks, key 5). Unguided rockets also carry the movement of the aircraft and fall a little, so they miss the
# usual crosshair. In the sight the launch direction is worked out: the rockets come down where the cross is. The camera sits in front of the nose and
# the wheel zooms. With an enemy near the cross or locked with Ctrl a diamond shows where to aim, ahead of one that moves.
# Costs nothing while it is off. While it is on: one short calculation a picture, and no second picture is drawn.
const LIFE := 6.0        # seconds a rocket flies (`fire` in game.gd)
const NEAR := .12        # radians around the cross in which an enemy gets the diamond
const ZOOM := [1.0, 8.0]
var g; var on := false; var mag := 2.5; var who: Ent = null
func clear() -> void: on = false; who = null
func gun(u: Ent) -> int: # the rockets, or -1
	if u == null or u.cls != "air": return -1
	for i in u.w.size(): if u.w[i].k == "rocket": return i
	return -1
func flies(u: Ent) -> bool: return u.op.is_empty() and not u.gnd and u.in_v == null
func active() -> bool: return on and g.shot == null and g.drn.fly == null and g.pil.eyes() and flies(g.player)
func toggle() -> void: # key 5
	var u: Ent = g.player
	if on: clear(); return
	if gun(u) < 0: g.hud.msg("No rockets on board"); return
	if not flies(u): g.hud.msg("Take off first"); return
	if g.pil.sight: g.pil.let_go(u)
	on = true; who = u; mag = 2.5; g.hud.msg("Rocket sight: the rockets land at the cross, wheel zooms, 5 back")
func update() -> void: if on and (not g.pil.eyes() or g.player != who or gun(who) < 0): clear()
func wheel(f: float) -> void: mag = clampf(mag / f, ZOOM[0], ZOOM[1])
func slow() -> float: return 1.0 / mag if active() else 1.0 # the mouse moves the picture as fast as without the sight
func view() -> bool: # the camera, false when the sight is off
	if not active(): return false
	var u: Ent = g.player; var c: Vector3 = u.center() + g.cam_dir * (u.r + 1.5); c.y = maxf(c.y, Map.ghw(c) + 1.2)
	g.cam.position = c; g.cam.fov = rad_to_deg(2 * atan(tan(deg_to_rad(g.opt.v.fov) / 2) / mag)); g.cam.look_at(c + g.cam_dir * 100); return true
func solve(u: Ent, w: Dictionary, p: Vector3) -> Dictionary: # at: where to point the tubes so that the rockets pass through p, t: seconds until then
	var a := u.center(); var q := p; var t: float = a.distance_to(p) / w.spd
	for i in 6: q = p - u.vel * t + Vector3(0, .5 * w.g * t * t, 0); t = a.distance_to(q) / w.spd
	return {at = q, t = t}
func point(u: Ent, w: Dictionary, p: Vector3) -> Vector3: return solve(u, w, p).at if w.k == "rocket" and active() else p # what `fire` gets
func target() -> Ent: # the locked enemy, else the one closest to the cross
	if g.pil.pin != null: return g.pil.pin
	var e: Ent = g.pil.under(); return e if e != null and (e.center() - g.cam.position).angle_to(g.cam_dir) < NEAR else null
func lead(u: Ent, w: Dictionary, e: Ent) -> Vector3: # where it will be when the rockets arrive
	var p := e.center()
	for i in 3: p = e.center() + e.vel * float(solve(u, w, p).t)
	return p
func draw(h: Control) -> void:
	if not active(): return
	var u: Ent = g.player; var w: Dictionary = u.w[gun(u)]; var mid: Vector2 = h.size / 2; var d: float = maxf(1, g.aim.distance_to(u.center())); var s := solve(u, w, g.aim); var far: bool = s.t > LIFE * .97; var e := target(); var hit := false
	var px: float = h.size.y / 2 / tan(deg_to_rad(g.cam.fov) / 2); var ring := clampf((w.spread + w.splash / d) * px, 9, h.size.y * .3); var reach: float = LIFE * .97 * (w.spd + u.vel.dot(g.cam_dir)) # ring: they spread and explode inside it
	if e != null and u.pos.distance_to(e.pos) < reach * 1.3:
		var c: Vector2 = h.proj(lead(u, w, e))
		if c != Vector2.INF:
			hit = not far and c.distance_to(mid) < ring; var col: Color = Color(.6, 1, .55) if hit else Color(1, .5, .2); var P := PackedVector2Array([c + Vector2(0, -10), c + Vector2(10, 0), c + Vector2(0, 10), c + Vector2(-10, 0), c + Vector2(0, -10)])
			h.draw_polyline(P, Color(0, 0, 0, .55), 4.5, true); h.draw_polyline(P, col, 2.2, true); var b: Vector2 = h.proj(e.center()); if b != Vector2.INF and b.distance_to(c) > 14: h.draw_dashed_line(b, c, Color(col, .8), 1.6, 6)
	var C: Color = Color(1, .45, .4) if far else Color(.6, 1, .55) if hit else h.KH
	for q in [[Color(0, 0, 0, .5), 4.0], [C, 2.0]]:
		h.draw_arc(mid, ring, 0, TAU, 48, q[0], q[1], true)
		for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: h.draw_line(mid + v * ring, mid + v * (ring + 26), q[0], q[1], true)
	h.draw_circle(mid, 2, C)
	h.tx(mid + Vector2(ring + 34, 5), "too far, they reach %s" % h.km(reach) if far else "%s  %.1f s%s" % [h.km(d), s.t, "  FIRE" if hit else ""], 15, C)
	h.tx(mid + Vector2(0, h.size.y * .33), "%s · put the cross on the diamond · wheel zoom %.1f× · 5 back" % [w.n, mag] if e != null else "%s · they land at the cross · wheel zoom %.1f× · 5 back" % [w.n, mag], 15, h.KH, HORIZONTAL_ALIGNMENT_CENTER, 1000)
