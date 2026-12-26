extends RefCounted
# Snipers and scouts: looking through a rifle scope or binoculars (hold the right mouse button), staying hidden, and scouts who correct artillery fire.
# Data: `scope`, `hide` and `eyes` in src/js/special.js. A unit with a scope fires with LMB, E and C, because RMB is the scope.
const EYE := 2.05    # metres above the ground
const LOUD := 5.0    # seconds a shot gives a hidden soldier away
const NEAR := 4500.0 # metres; a scout this close to the target corrects the artillery
const BETTER := .55  # what is left of the spread of artillery then
var g; var on := false; var mag := 6.0; var scouts := [[], []]; var t := 0.0
func can(u: Ent) -> bool: return u != null and u.alive and u.in_v == null and u.d.has("scope") and u.fall.is_empty()
func look() -> void: # every frame, before the camera moves
	var was := on; on = can(g.player) and g.state == "play" and g.shot == null and g.drn.fly == null and not g.hud.block_fire and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if on: mag = clampf(mag, 2, g.player.d.scope); g.cam.fov = rad_to_deg(2 * atan(tan(deg_to_rad(g.opt.v.fov) / 2) / mag)); g.player.node.visible = false
	elif was: g.cam.fov = g.opt.v.fov
func view() -> void: var p: Vector3 = g.player.pos + Vector3(0, EYE, 0); p.y = maxf(p.y, Map.ghw(p) + 1.2); g.cam.position = p
func wheel(f: float) -> void: mag = clampf(mag / f, 2, g.player.d.scope)
func slow() -> float: return 1.3 / mag if on else 1.0 # the mouse moves the picture as fast as without the scope
func buttons(u: Ent, b: Array) -> Array: return [b[0], b[2], b[3], false] if u.d.has("scope") else b
func names(u: Ent) -> Array: var e: String = g.opt.t("{E}"); var c: String = g.opt.t("{C}"); return ["LMB", e, c, ""] if u.d.has("scope") else ["LMB", "RMB", e, c]
func zero(u: Ent, w: Dictionary, d: float) -> float: return d / w.spd / w.spd if u.d.has("scope") else 0.0 # raises the rifle so that the bullet lands where the scope points (bullets fall with 2 m/s²)

func veil(e: Ent, eyes := true) -> float: return 1.0 if e.loud >= g.match_t else e.d.hide if e.d.has("hide") else g.sqd.STILL if eyes and e.kin == "inf" and absf(e.speed) < .5 and (not e.is_player or Vector2(e.vel.x, e.vel.z).length() < .5) else 1.0 # how much closer others have to come to see him
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = .5; for i in 2: scouts[i] = g.live.filter(func(e): return e.team == i and e.d.has("eyes"))
func watched(tm: int, p: Vector3) -> bool: return scouts[tm].any(func(e): return e.alive and e.in_v == null and e.pos.distance_squared_to(p) < NEAR * NEAR)
func aid(tm: int, p: Vector3) -> float: return BETTER if watched(tm, p) else 1.0

func draw(o: Control) -> void:
	var u: Ent = g.player; var S: Vector2 = o.size; var m := S / 2; var R := S.y * .43; var far := S.length(); var ink := Color(0, 0, 0, .9); var glass: bool = u.d.has("eyes")
	o.draw_arc(m, R + far / 2, 0, TAU, 128, Color.BLACK, far); o.draw_arc(m, R, 0, TAU, 128, Color(0, 0, 0, .55), 10, true)
	if glass: # binoculars: a cross with a scale
		for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: o.draw_line(m + v * 8, m + v * 60, ink, 1.6, true)
		for i in range(-4, 5): if i != 0: o.draw_line(m + Vector2(i * 34, -7), m + Vector2(i * 34, 7), ink, 1.4, true)
	else: # thin cross with dots, thick posts
		for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1)]: o.draw_line(m + v * 5, m + v * R, ink, 1.3, true); o.draw_line(m + v * R * .55, m + v * R, ink, 5, true); for i in range(1, 5): o.draw_circle(m + v * R * .11 * i, 2.4, ink)
		o.draw_circle(m, 1.4, Color(1, .15, .1))
	var at: float = g.aim.distance_to(g.cam.position); var e := under(); var s := "%s · %.0f×" % [o.km(at) if at < 20000 else "---", mag]
	if e != null: s = "%s · %s" % [e.d.n, s]
	o.tx(m + Vector2(0, R * .82), s, 17, Color(1, .95, .7), HORIZONTAL_ALIGNMENT_CENTER, 600)
	if u.d.has("hide") and u.loud >= g.match_t: o.tx(m + Vector2(0, R * .82 + 20), "Your shot can be seen", 14, Color(1, .62, .5), HORIZONTAL_ALIGNMENT_CENTER, 400)
func under() -> Ent: # the spotted enemy at the crosshair, if nothing stands in front of him
	var b: Ent = null; var ba := .012; var at: float = g.aim.distance_to(g.cam.position)
	for e in g.live:
		if e.team == 0 or not e.alive or not g.fog.known(e): continue
		var c: Vector3 = e.center() - g.cam.position; if c.length() > at + 30 and at < 20000: continue
		var a := c.angle_to(g.cam_dir); if a < maxf(ba, e.r / maxf(1, c.length())): b = e; ba = minf(ba, a)
	return b
