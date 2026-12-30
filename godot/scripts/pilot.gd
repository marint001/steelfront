extends RefCounted
# What the player needs to fly and to hit: the target lock (Ctrl), the feel of a plane, the autopilot that keeps course and height,
# the bomb sight (4) and the data link (everything your side sees, drawn far away as small marks).
# Only for the player: AI pilots use `fly` in game.gd. Thrust, drag and G limits are the same for both, from src/js/flight.js.
const REACH := 60000.0  # metres; a target further away cannot be locked
const CONE := .16       # radians around the crosshair in which Ctrl looks for a target
const LOST := 8.0       # seconds after the last sight of it until the lock is gone
const NOSE := 1.05      # radians between the nose of a plane and a target its missiles can still see
const LOW := {land = 25000.0, air = 60000.0, drone = 6000.0} # the same from the ground: a soldier, a vehicle, a ship
const FAR := {land = 40000.0, air = 80000.0, drone = 6000.0} # how far the data link draws units
const NEAR := 7000.0    # closer than this units get the usual square with a name
const BRAKE := 20000.0  # metres before the marker the autopilot is slow again after a fast way, high up with the afterburner
const LOWEST := 150.0   # metres above the ground the autopilot keeps
var g; var pin: Ent = null; var seen := 0.0; var why := ""; var ok := false # pin: the locked enemy; why: what keeps the missile from flying
var shown := 0; var hold := {}; var sight := false; var mag := 1.0; var stall := false; var bank := 0.0; var drop := {} # hold: {yaw, alt, v}; drop: where a bomb would land now
func clear() -> void: pin = null; hold = {}; bank = 0.0; stall = false; sight = false; drop = {}; why = ""; ok = false
func eyes() -> bool: return g.state == "play" and g.player != null and g.player.alive

# ---------------- target lock ----------------
func can_pin(e: Ent) -> bool: return e != null and e.alive and e.team == 1 and e.in_v == null and (g.demo or g.drn.known(e, 0) or (not e.unit and not e.aux))
func under() -> Ent: # the enemy your side sees that is closest to the crosshair
	var b: Ent = null; var bs := 1e9; var at: Vector3 = g.cam.position
	for e in g.live:
		if not can_pin(e) or g.drn.small(e): continue
		var c: Vector3 = e.center() - at; var L := c.length(); if L > REACH: continue
		var a := maxf(0, c.angle_to(g.cam_dir) - e.r / maxf(L, 1)); if a > CONE: continue
		var s := a * (1.0 + L / 60000) * (1.0 if e.unit else 1.4); if s < bs: bs = s; b = e
	return b
func key() -> void: # Ctrl: lock what is under the crosshair; again on the same one or on nothing: let go
	if g.aam.key(): return # a missile, see aam.gd
	var e := under()
	if e == null or e == pin:
		g.hud.msg("Lock off" if pin != null else "No enemy near the crosshair that your side can see"); pin = null; g.lock_c = null; g.lock_ok = false; return
	take(e)
func take(e: Ent) -> void: pin = e; seen = g.match_t; g.lock_t = 0.0; g.hud.msg("Locked: %s, %s" % [e.d.n, g.hud.km(e.pos.distance_to(g.player.pos))]); g.fx.beep(950)
func update(_dt: float) -> void: # every step
	if not eyes(): if pin != null or not hold.is_empty() or sight: clear()
	if pin == null: return
	if not pin.alive or pin.in_v != null: pin = null; g.lock_c = null; g.lock_ok = false; return
	if can_pin(pin): seen = g.match_t
	elif g.match_t - seen > LOST: g.hud.msg("Lock lost: nobody sees %s any more" % pin.d.n, Color(1, .69, .66)); pin = null; g.lock_c = null; g.lock_ok = false
func fits(u: Ent, w: Dictionary) -> String: # "" when this weapon can go for the locked enemy now, else what is missing
	var d := u.pos.distance_to(pin.pos)
	if not g.can_hit(w, pin): return "%s is not made for this target" % w.n
	var r: float = g.shd.SURF if w.surf and pin.cls == "ship" else w.rng
	if d > r: return "%s away, %s reaches %s" % [g.hud.km(d), w.n, g.hud.km(r)]
	var from: Vector3 = u.fwd if u.dom == "jet" else g.cam_dir
	if from.angle_to(pin.center() - u.pos) > (NOSE if u.dom == "jet" else .6): return "turn towards it"
	if pin.cls != "air" and not w.vls and not w.anti and not g.eye(u, pin): return "a hill is in the way"
	return ""
func lock(u: Ent, dt: float) -> bool: # instead of the lock under the crosshair; false without a locked enemy
	if pin == null: return false
	var best := {}; why = ""
	for w in u.w:
		if w.lock == "": continue
		var s := fits(u, w)
		if s == "": if best.is_empty() or w.lockT < best.lockT: best = w
		if s != "" and (why == "" or why.contains("not made")): why = s
	g.lock_c = pin; g.lock_t = g.lock_t + dt if not best.is_empty() else 0.0; g.lock_ok = not best.is_empty() and g.lock_t >= best.lockT
	if not best.is_empty(): why = ""
	return true
func blocks(u: Ent, w: Dictionary) -> bool: # a missile that locks is not wasted while it cannot reach the locked enemy
	if pin == null or w.lock == "" or not g.can_hit(w, pin): return false
	var s := fits(u, w); if s == "" and g.lock_ok: return false
	if g.art.hint < g.match_t: g.art.hint = g.match_t + 2; g.hud.msg("Not yet: " + (s if s != "" else "still locking on"), Color(1, .85, .5))
	return true
func lead(from: Vector3, v0: Vector3, sp: float) -> Vector3: # where to shoot so that a shell with this speed meets it
	var c := pin.center(); var t := 0.0
	for i in 4: t = (c + (pin.vel - v0) * t).distance_to(from) / sp
	return c + (pin.vel - v0) * t + Vector3(0, t * t, 0) # tracers fall with 2 m/s²
func point(u: Ent, i: int, ap: Vector3) -> Vector3: # where the weapon goes: the crosshair, unless an enemy is locked
	var w: Dictionary = u.w[i]
	if pin == null: return ap
	if u.dom == "jet" and w.k == "bullet" and pin.pos.distance_to(u.pos) < w.rng * 1.3: # the gun sight helps as long as the nose is almost there
		var p := lead(u.pos, u.vel, w.spd); return u.pos + (p - u.pos).normalized() * 800 if u.fwd.angle_to(p - u.pos) < .05 else ap
	if w.guide == "point" and u.kin != "mlrs" and u.kin != "kam" and pin.cls != "air": return pin.center()
	return ap

# ---------------- kamikaze drones and drones you fly ----------------
func drone_aim(u: Ent, ap: Vector3) -> Array: # where a kamikaze drone goes: [place, unit or null, words]. The lock comes first, then the marker on the map, then the crosshair
	if pin != null and pin.cls != "air": # a moving one: the place where it will be
		var p: Vector3 = g.drn.ahead(u, u.w[0], pin); var m := Vector2(p.x - pin.pos.x, p.z - pin.pos.z).length(); return [p, pin, pin.d.n + (" (%s ahead of it)" % g.hud.km(m) if m > 15 else "")]
	var m: Dictionary = g.guide.mark
	if not m.is_empty(): var p: Vector3 = Map.local(m.x, m.z); p.y = maxf(0, Map.ghw(p)); return [p, null, "the marker on the map" if m.n == "Marker" else m.n]
	return [ap, null, "the crosshair"]

# ---------------- flying ----------------
func roll_rate(u: Ent) -> float: return (2.8 if g.fgt(u) else 1.7 if g.kind(u.type) == "cas" else .55 if u.r > 14 else .9) * clampf(u.speed / u.d.fly.cor, .35, 1.1)
func throttle(u: Ent, f: float, burner: bool, dt: float) -> float: # what the engine gives in m/s2. The lever sets thrust, not speed: turning and climbing cost speed
	u.throttle = clampf(u.throttle + f * .6 * dt, 0, 1); var F: Dictionary = u.d.fly; u.burn = burner and F.dry < 1
	return g.thrust(u, true) if u.burn else g.thrust(u, false) * u.throttle
func fly(u: Ent, des: Vector3, push: float, stick: float, dt: float) -> void: # des: where the nose should go. The plane banks first, then pulls. stick: -1..1 rolls by hand
	var d := u.d; var G: float = g.GRAV; var most: float = g.turn_rate(u) * maxf(30, u.speed) / G; des = des.normalized()
	stall = u.speed < d.minSpd * 1.02 and not g.ops.wheels(u)
	if stall and des.y > -.08: des = Vector3(des.x, 0, des.z).normalized() * .997 + Vector3(0, -.08, 0) # the wings let go: the nose drops until the plane is fast enough
	if des.y > 0 and u.speed < d.minSpd * 1.3: # too slow to climb like this
		var lim := lerpf(clampf((push - g.drag(u, 1.0)) / G, .1, 1), 1.0, clampf((u.speed / d.minSpd - 1.05) / .25, 0, 1)); var fl := Vector2(des.x, des.z)
		if des.y > lim: fl = (fl.normalized() if fl.length() > .01 else Vector2(u.fwd.x, u.fwd.z).normalized()) * sqrt(1.0 - lim * lim); des = Vector3(fl.x, lim, fl.y)
	var left := Vector3.UP.cross(u.fwd).normalized(); var up0 := u.fwd.cross(left); var flat := sqrt(maxf(0, 1 - u.fwd.y * u.fwd.y)) # flat: what is left of gravity across the path
	var ang := u.fwd.angle_to(des); var e := des - u.fwd * des.dot(u.fwd); e = e.normalized() if e.length_squared() > 1e-10 else Vector3.ZERO
	var acc := e * minf(ang * 2.4 * u.speed, most * G * 1.05) + up0 * G * flat # what the wings have to do
	var lx := acc.dot(left); var lu := acc.dot(up0)
	if lu < .3 * G and ang < .3: lu = .3 * G # a small dive: push instead of rolling onto the back
	var want := atan2(-lx, lu); var rr := roll_rate(u)
	if stick != 0: bank = move_toward(bank, stick * rr, rr * 6 * dt)
	else: bank = move_toward(bank, clampf(angle_difference(u.roll, want) * 4.5, -rr, rr), rr * 6 * dt)
	u.roll = wrapf(u.roll + bank * dt, -PI, PI)
	var lift := up0 * cos(u.roll) - left * sin(u.roll); var n := clampf(acc.dot(lift) / G, -1.5, most) # G along the wings' own up
	u.nz = move_toward(u.nz, n, (14.0 if g.fgt(u) else 6.0) * dt); u.nz = minf(u.nz, most)
	var net := lift * u.nz * G - up0 * G * flat; var rest := e * minf(ang * 2.4 * u.speed, 1.2 * G) - net; net += (left * rest.dot(left)).limit_length(.5 * G) * clampf(1 - ang * 4, 0, 1) # the rudder takes out what is left
	u.gs = absf(u.nz); u.fwd += net / maxf(30, u.speed) * dt; u.fwd.y = clampf(u.fwd.y, -.97, .97); u.fwd = u.fwd.normalized()
	u.brk = 1.0 if u.throttle <= .01 and not u.burn and u.speed > d.minSpd * 1.25 else 0.0
	u.speed = clampf(u.speed + (push - g.drag(u, u.nz) - G * u.fwd.y - u.brk * 3.5) * dt, d.minSpd * .8, g.never_over(u))
	u.vel = u.fwd * u.speed; u.pos += u.vel * dt; u.yaw = atan2(u.fwd.x, u.fwd.z); u.aoa = lerpf(u.aoa, clampf(.02 + .035 * u.nz * pow(d.fly.cor / maxf(60, u.speed), 2) * 6 / maxf(3, d.g), -.05, .24), minf(1, dt * 5))
	if g.ops.touch(u): return
	var h := Map.ghw(u.pos)
	if u.pos.y < h + 2: u.pos.y = h + 1; g.kill(u, null)
	elif u.pos.y < h + 45: g.col.jet(u, dt)
func player(u: Ent, f: float, s: float, burner: bool, dt: float) -> void: # the player's plane in the air
	if not u.d.has("fly"): # spy drones: without numbers of their own in flight.js
		u.throttle = clampf(u.throttle + f * .6 * dt, 0, 1); var to: Vector3 = g.cam_dir if g.shot == null and g.drn.fly == null else Vector3(u.fwd.x, .05, u.fwd.z).normalized()
		if not hold.is_empty(): to = _course(u, f, s, dt)
		g.fly(u, to, dt); return
	if not hold.is_empty(): _hold(u, f, s, burner, dt); return
	var busy: bool = g.shot != null or g.drn.fly != null # looking elsewhere: straight and level, and away from the ground
	var des: Vector3 = Vector3(u.fwd.x, .3 if u.pos.y - Map.ghw(u.pos + u.vel * 4) < 350 else .01, u.fwd.z) if busy else g.cam_dir
	var push := throttle(u, f, burner, dt); if busy: push = maxf(push, minf(g.drag(u, 1.0) + 2.0, g.thrust(u, false)))
	fly(u, des, push, s, dt)

# ---------------- autopilot: keeps course and height ----------------
func key_hold() -> void: # K in the air
	var u: Ent = g.player
	if not hold.is_empty(): let_go(u); g.hud.msg("Autopilot off, you have control"); return
	start(u); g.hud.msg(g.opt.t("Autopilot: to the marker, %s, at %s · {I} %s" % (["straight", g.hud.km(hold.alt), "around air defence"] if g.awy.straight else ["around known air defence", g.hud.km(hold.alt), "straight"])) if hold.mark else "Autopilot: keeps course and height")
func start(u: Ent, mark: bool = not g.guide.mark.is_empty()) -> void:
	hold = {yaw = atan2(u.fwd.x, u.fwd.z), alt = maxf(maxf(u.pos.y, _floor(u)), minf(g.awy.cruise(u), Vector2(g.guide.mark.x - u.pos.x - Map.ox, g.guide.mark.z - u.pos.z - Map.oz).length() * .1) if mark else 0.0), v = clampf(u.speed, u.d.minSpd * 1.4, maxf(u.d.maxSpd, u.speed)), mark = mark, fast = mark and g.awy.dash(u, _left(u))}
	if hold.fast: hold.alt = maxf(hold.alt, g.awy.level(u))
func _left(u: Ent) -> float: return Vector2(g.guide.mark.x - u.pos.x - Map.ox, g.guide.mark.z - u.pos.z - Map.oz).length() - BRAKE # metres of a long way on which it may be fast
func let_go(u: Ent) -> void: # the view goes back to where the plane flies, so that it does not dive after the mouse
	hold = {}; sight = false; ahead(u)
func ahead(u: Ent) -> void: g.cam_yaw = atan2(u.fwd.x, u.fwd.z); g.cam_pitch = clampf(asin(clampf(u.fwd.y, -1, 1)), .02, .3); u.throttle = maxf(u.throttle, .7)
func _floor(u: Ent) -> float: # the lowest height that clears the hills ahead
	var h := 0.0
	for t in [0.0, 3.0, 6.0, 10.0, 15.0, 21.0, 28.0]: h = maxf(h, Map.ghw(u.pos + u.vel * t))
	return h + LOWEST
func _course(u: Ent, f: float, s: float, dt: float) -> Vector3: # A and D change the course, W and S the height
	var turn := s; if sight: turn = clampf(s, -1, 1) * .5
	hold.yaw = wrapf(hold.yaw - turn * .35 * dt, -PI, PI); hold.alt = clampf(hold.alt + f * 60 * dt, 100, u.d.fly.ceil * .9 if u.d.has("fly") else 6000.0)
	var m: Dictionary = g.guide.mark
	if hold.mark and m.is_empty(): hold.mark = false
	if s != 0: hold.mark = false
	if hold.get("fast", false) and (not hold.mark or f != 0 or not g.awy.dash(u, _left(u))): hold.fast = false; hold.v = u.d.maxSpd * .85; if hold.mark and f == 0: hold.alt = maxf(_floor(u), g.awy.cruise(u)) # down again to its cruising height
	if hold.mark: # to the marker on the map, then round it
		var to := Vector2(m.x - u.pos.x - Map.ox, m.z - u.pos.z - Map.oz); var near := to.length() < 3500; if not near: var W: Vector3 = g.awy.next(u, Map.local(m.x, m.z)); to = Vector2(W.x - u.pos.x, W.z - u.pos.z)
		hold.yaw = atan2(to.x, to.y) + (PI / 2.2 if near else 0.0)
	hold.alt = maxf(hold.alt, _floor(u)) # over a hill it climbs once and stays up there, instead of following the ground
	var y := clampf((hold.alt - u.pos.y) / maxf(300, u.speed * 6), -.2, .35 if g.fgt(u) else .15); var des := Vector3(sin(hold.yaw) * sqrt(1 - y * y), y, cos(hold.yaw) * sqrt(1 - y * y))
	var a := angle_difference(atan2(u.fwd.x, u.fwd.z), hold.yaw); if absf(a) > .5: var q := atan2(u.fwd.x, u.fwd.z) + signf(a) * .5; des = Vector3(sin(q) * sqrt(1 - y * y), y, cos(q) * sqrt(1 - y * y)) # an easy turn
	return des
func _hold(u: Ent, f: float, s: float, burner: bool, dt: float) -> void:
	var des := _course(u, f, s, dt); if hold.get("fast", false): burner = true; hold.v = g.never_over(u)
	elif burner: hold.v = maxf(u.d.maxSpd, u.speed + 40)
	var need: float = g.drag(u, u.nz) + g.GRAV * u.fwd.y + (hold.v - u.speed) * .5; u.burn = burner and u.d.fly.dry < 1; var top: float = g.thrust(u, u.burn); u.throttle = clampf(need / maxf(.1, top), .02 if u.speed < hold.v + 50 else 0.0, 1) # much too fast: the air brake
	fly(u, des, clampf(need, 0, top), 0, dt)

# ---------------- bomb sight ----------------
func bomb(u: Ent) -> int: # the bomb weapon that would be dropped, or -1
	for i in u.w.size(): if u.w[i].k == "bomb" and u.ammo[i] > 0: return i
	for i in u.w.size(): if u.w[i].k == "bomb": return i
	return -1
func impact(u: Ent) -> Dictionary: # where a bomb without guidance released now comes down: {at, t}
	var p := u.center(); var v := u.vel + Vector3(0, -3, 0); var t := 0.0; var dt := .1
	while t < 90:
		var a := p; v.y -= 9.8 * dt; p += v * dt; t += dt; var h := Map.ghw(p)
		if p.y < h: var b := a.y - Map.ghw(a); var k := clampf(b / maxf(.01, b + h - p.y), 0, 1); return {at = a.lerp(p, k), t = t - dt * (1 - k)}
	return {}
func toggle_sight() -> void: # 4 in a plane with bombs: straight down through the sight while the plane keeps course and height
	var u: Ent = g.player
	if sight: let_go(u); return
	if u.dom != "jet" or bomb(u) < 0: g.hud.msg("No bombs on board"); return
	if not u.op.is_empty(): g.hud.msg("Take off first"); return
	if hold.is_empty(): start(u, false)
	hold.mark = false
	sight = true; mag = 1.0; g.hud.msg(g.opt.t("Bomb sight: {A} {D} steer, {W} {S} height, wheel zooms, 4 back"))
func view() -> bool: # the camera of the bomb sight
	var u: Ent = g.player
	if not sight or not eyes() or u.dom != "jet" or not u.op.is_empty(): return false
	var c := u.pos - Vector3(0, u.r * .6 + 3, 0); var at: Vector3 = drop.at if not drop.is_empty() else u.pos + u.fwd * u.speed * 8 - Vector3(0, 800, 0); var dir := (at - c).normalized(); if dir.y > -.12: dir.y = -.12
	g.cam.position = c; g.cam_dir = dir.normalized(); g.cam.fov = clampf(38.0 / mag, 4, 60); g.cam.look_at(c + g.cam_dir * 100, Vector3(sin(u.yaw), 0, cos(u.yaw))); return true
func wheel(f: float) -> void: mag = clampf(mag / f, .7, 8)
func release(u: Ent, w: Dictionary) -> bool: # hold the button over a locked target: false until the right moment
	if pin == null or pin.cls == "air" or w.k != "bomb" or u.dom != "jet": return true
	var h := Vector2(u.fwd.x, u.fwd.z).normalized()
	if w.guide != "": # guided bombs need height and the target ahead
		return true
	drop = impact(u); if drop.is_empty(): return false # worked out here, not once a frame: at a low frame rate the bombs would come late
	var q := Vector2(pin.pos.x + pin.vel.x * drop.t - drop.at.x, pin.pos.z + pin.vel.z * drop.t - drop.at.z); var along := q.dot(h); var side := absf(q.dot(h.orthogonal()))
	if along < -80 or along > 12000: return true
	if along < u.speed * .06 + 8 and side < 25 + w.splash * 2: return true
	if g.art.hint < g.match_t: g.art.hint = g.match_t + 1.0; g.hud.msg("Hold: drops by itself in %d s" % ceili(along / maxf(40, u.speed)) if side < 60 else "Steer %s, the bombs would land %d m beside it" % ["left" if q.dot(Vector2(h.y, -h.x)) > 0 else "right", side], Color(1, .9, .55))
	return false

# ---------------- on the screen ----------------
const HOT := Color(1, .2, .16); const LINK := 5.0
func high(u: Ent) -> bool: return g.shot != null or g.drn.fly != null or (u != null and u.cls == "air") or (u != null and u.in_v != null and u.in_v.cls == "air") # looking from the air: the data link reaches further
func link(h: Control, o: CanvasItem, from: Vector3, at: Vector2, skip = null) -> Array: # small squares for far units, and the near ones that get the usual square
	var near := []; var pick: Ent = null; var best := 60.0; var L := []; var R: Dictionary = FAR if high(g.cmd.fol if g.state == "cmd" else g.player) else LOW
	for e in g.live:
		if e == skip or e == g.drn.fly or not e.alive: continue
		if e.team == 1 and not g.demo and (g.spotted[0].get(e, 0.0) < g.match_t if e.unit or e.aux else true): continue
		if not e.unit and e.team == 0: continue
		var d: float = e.pos.distance_to(g.cam.position); var near_: float = 2500.0 if e.dom == "drone" else 15000.0 if e.cls == "air" else NEAR
		if e.unit and d < near_: near.append(e); continue
		if d > (R.drone if e.dom == "drone" else R.air if e.cls == "air" else R.land): continue
		var c: Vector2 = h.proj(e.center()); if c == Vector2.INF: continue
		L.append([e, c]); var m := c.distance_to(at); if m < best: best = m; pick = e
	shown = L.size()
	for q in L:
		var e: Ent = q[0]; var c: Vector2 = q[1]; var col: Color = g.TEAMCSS[e.team].lightened(.2); var P := PackedVector2Array([c + Vector2(-LINK, -LINK), c + Vector2(LINK, -LINK), c + Vector2(LINK, LINK), c + Vector2(-LINK, LINK), c + Vector2(-LINK, -LINK)])
		o.draw_polyline(P, Color(0, 0, 0, .55), 3.5); o.draw_polyline(P, col, 1.6, true)
		if e == pick: h.tx(c + Vector2(0, -11), e.d.n, 13, col.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 300, o); h.tx(c + Vector2(0, 20), h.km(e.pos.distance_to(from)), 12, col.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 120, o)
	return near
func edge(h: Control, w: Vector3) -> Array: # [place on the screen, true when it had to be moved to the edge, direction]
	var S: Vector2 = h.size; var mid := S / 2; var c: Vector2 = h.proj(w); var lim := Vector2(mid.x - 70, mid.y - 150)
	if c != Vector2.INF and absf(c.x - mid.x) < lim.x and absf(c.y - mid.y) < lim.y: return [c, false, Vector2.ZERO]
	var v: Vector3 = g.cam.global_basis.inverse() * (w - g.cam.position); var q := Vector2(v.x, -v.y); if v.z > 0: q.y += absf(v.z) * .3
	if q.length() < .001: q = Vector2(0, 1)
	q = q.normalized(); return [mid + q * minf(lim.x / maxf(.001, absf(q.x)), lim.y / maxf(.001, absf(q.y))), true, q]
func _arrow(h: Control, c: Vector2, q: Vector2, col: Color) -> void: var n := q.orthogonal(); h.draw_polyline(PackedVector2Array([c + q * 15 + n * 9, c + q * 25, c + q * 15 - n * 9]), col, 3, true)
func ready_with(u: Ent) -> String: # the button and the weapon for the locked enemy
	for i in u.w.size(): if u.w[i].lock != "" and u.ammo[i] > 0 and fits(u, u.w[i]) == "": return "%s  %s" % [g.scp.names(u)[i], u.w[i].n]
	return ""
func draw(h: Control) -> void:
	var u: Ent = g.player; if u == null or not u.alive: return
	drop = {}
	if u.dom == "jet" and u.op.is_empty() and g.drn.fly == null: _draw_bomb(h, u)
	if pin == null: return
	var q := edge(h, pin.center()); var c: Vector2 = q[0]; var s := maxf(18, h.half(pin) + 6) if not q[1] else 12.0; var blink: bool = g.lock_ok and fmod(g.match_t, .4) < .2
	h.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2), Color(0, 0, 0, .5), false, 5); h.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2), HOT.lightened(.45) if blink else HOT, false, 2.6)
	if q[1]: _arrow(h, c, q[2], HOT)
	var has: bool = u.w.any(func(w): return w.lock != "" and g.can_hit(w, pin)); var gun := ready_with(u) if g.lock_ok else ""
	var tx: String = "FIRE  " + gun if gun != "" else "locking on" if has and why == "" and g.lock_t > 0 else why if has else ""
	var y := c.y + s + 17; h.tx(Vector2(c.x, c.y - s - 8), "%s  %s" % [pin.d.n, h.km(pin.pos.distance_to(u.pos))], 15, HOT.lightened(.5), HORIZONTAL_ALIGNMENT_CENTER, 400)
	if tx != "" and g.shot == null: h.tx(Vector2(c.x, y), tx, 14, Color(.7, 1, .7) if gun != "" else Color(1, .85, .6), HORIZONTAL_ALIGNMENT_CENTER, 420)
	h.draw_rect(Rect2(c.x - 20, c.y + s + 3, 40, 3), Color(0, 0, 0, .6)); h.draw_rect(Rect2(c.x - 20, c.y + s + 3, 40 * clampf(pin.hp / pin.d.hp, 0, 1), 3), Color(1, .55, .4))
	if u.dom == "jet" and not u.w.is_empty() and u.w[0].k == "bullet" and g.shot == null and pin.pos.distance_to(u.pos) < u.w[0].rng * 1.6: # gun sight: put the green circle on it
		var p: Vector2 = h.proj(u.pos + (lead(u.pos, u.vel, u.w[0].spd) - u.pos).normalized() * 600)
		if p != Vector2.INF: var near: bool = pin.pos.distance_to(u.pos) < u.w[0].rng; h.draw_arc(p, 14, 0, TAU, 28, Color(1, .5, .2) if near else Color(1, .8, .4, .6), 2.2, true); h.draw_circle(p, 2, Color(1, .5, .2)); h.tx(p + Vector2(20, 5), "GUN" if near else "gun: closer", 13, Color(1, .7, .4))
func _draw_bomb(h: Control, u: Ent) -> void:
	var i := bomb(u); if i < 0: return
	var w: Dictionary = u.w[i]; drop = impact(u); if drop.is_empty() or g.shot != null: return
	var YEL: Color = h.KH; var mid: Vector2 = h.size / 2; var on := false
	if pin != null and pin.cls != "air": on = Vector2(pin.pos.x - drop.at.x, pin.pos.z - drop.at.z).length() < w.splash + pin.r
	var col := Color(.6, 1, .55) if on else YEL
	if w.guide != "" and not sight and not g.bmr(u): return # those go to the crosshair or the locked enemy
	var q := edge(h, drop.at); var c: Vector2 = q[0]
	if q[1]: _arrow(h, c, q[2], col); h.draw_circle(c, 5, col); h.tx(c + Vector2(0, -14), "bombs land %s ahead" % h.km(Vector2(drop.at.x - u.pos.x, drop.at.z - u.pos.z).length()), 14, col, HORIZONTAL_ALIGNMENT_CENTER, 260); return
	var line := PackedVector2Array() # from the nose down to where it lands
	for k in 13: var a: Vector2 = h.proj((u.pos + u.fwd * 400).lerp(drop.at, k / 12.0)); if a != Vector2.INF: line.append(a)
	if line.size() > 1 and not sight: h.draw_polyline(line, Color(col, .55), 1.6, true)
	var ring := PackedVector2Array(); for k in 33: var a: Vector2 = h.proj(drop.at + Vector3(cos(k * TAU / 32), 0, sin(k * TAU / 32)) * maxf(8, w.splash) + Vector3(0, 1, 0)); if a != Vector2.INF: ring.append(a)
	if ring.size() > 2: h.draw_polyline(ring, Color(0, 0, 0, .5), 4, true); h.draw_polyline(ring, col, 2, true)
	h.draw_arc(c, 13, 0, TAU, 28, col, 2.5, true); h.draw_circle(c, 2.4, col); for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: h.draw_line(c + v * 13, c + v * (60 if sight else 22), col, 2, true)
	h.tx(c + Vector2(18, -16), "DROP" if on else "%.0f s" % drop.t, 15, col)
	if sight: h.tx(mid + Vector2(0, h.size.y * .33), g.opt.t("%s · %d km/h · %s high · {A} {D} steer · {W} {S} height · wheel zoom · 4 back" % [w.n, u.speed * 3.6, h.km(u.pos.y - Map.ghw(u.pos))]), 15, YEL, HORIZONTAL_ALIGNMENT_CENTER, 1000)
func hint(u: Ent) -> Array: # [large, small] while the autopilot keeps course and height
	if hold.is_empty() or u.dom != "jet" or not u.op.is_empty() or sight: return []
	var to: String = "to " + g.guide.mark.n if hold.mark and not g.guide.mark.is_empty() else "%03d°" % roundi(fposmod(rad_to_deg(atan2(sin(hold.yaw), -cos(hold.yaw))), 360))
	return ["Autopilot: %s, height %s, %s" % [to, g.hud.km(hold.alt), "high and fast with the afterburner" if hold.get("fast", false) else "%d km/h" % (hold.v * 3.6)], g.opt.t("{A} {D} course · {W} {S} height · the mouse only looks around · {K} off · Shift+{K} lands at base")]
