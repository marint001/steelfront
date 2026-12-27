extends RefCounted
# Rocket launchers raise their tubes before they fire and their rockets fly a real arc. Tanks can shoot over hills like a howitzer at anything a friend has spotted.
# The artillery sight (B) lays the gun of the player on the marker of the map or on a spotted enemy.
const RAISE := .85; const FLAT := .3; const LAY := .34; const TURN := .8 # launcher elevation (radians), raising and turning speed (radians a second)
const DODGE := 1500.0 # metres above the target; lower down a ballistic missile flies straight at it
const NEAR := 700.0 # metres; closer than this a tank shoots directly
const SURE := 2.0 # metres left and right of the aim point: what a guided weapon misses by
const KH := Color(.94, .9, .55)
var g; var on := false; var tgt: Ent = null; var pt := Vector3.INF; var hint := 0.0; var sel := 0; var tof := 0.0; var old_ := [] # the player's artillery sight
func setup(game) -> void: # an indirect HE round for every tank gun: a weaker charge, so that the low mount of the gun is enough
	g = game; var old := {}
	for f in g.FAC: for w in g.FAC[f].odef.tank.w: old[w] = true
	for k in g.W.keys():
		var w: Dictionary = g.W[k]
		if w.k != "shell" or w.dt != "at": continue
		var h := w.duplicate(); h.key = k + "_he"; h.n = w.n + ", HE over hills"; h.dt = "he"; h.indirect = true; h.g = 22.0; h.rng = 6000.0 if old.has(k) else 8500.0; h.dmg = roundf(w.dmg * .62); h.splash = 11.0 if old.has(k) else 13.0; h.rof = w.rof * 1.7; h.spread = .0022 if old.has(k) else .0014
		h.spd = sqrt(h.g * h.rng * 1.06 / sin(2 * .28)); g.W[h.key] = h
func exact(w: Dictionary) -> bool: return w.k == "missile" and w.guide == "point" and w.scatter <= 0 # guided to a place; unguided rockets have `scatter`
func he(u: Ent) -> Dictionary: return g.W.get(u.w[0].key + "_he", {}) if u.type == "tank" and not u.w.is_empty() else {}
func reach(u: Ent, e: Ent) -> bool: # may this tank shell that target? only what its side can see right now
	if e == null or not e.alive or e.team == u.team or e.cls == "air" or e.in_v != null: return false
	if e.unit and g.spotted[u.team].get(e, 0.0) < g.match_t: return false
	if not e.unit and e.aux: return false
	var d := e.pos.distance_to(u.pos); return d > NEAR and d < far(u)
func far(u: Ent) -> float: # the longest reach of its artillery
	var r := 0.0; for i in u.w.size(): r = maxf(r, gun(u, i).get("rng", 0.0))
	return r
func gun(u: Ent, i: int) -> Dictionary: # what this weapon fires over the hills, or {}
	if u.type == "tank": return he(u) if i == 0 else {}
	if i >= u.w.size() or not u.dom in ["ground", "sea"]: return {}
	var w: Dictionary = u.w[i]; return w if w.k == "shell" and (w.indirect or u.dom == "sea") or w.k == "missile" and w.guide == "point" else {}
func lead(u: Ent, e: Ent) -> Vector3: # where the target will be when the round lands
	var c := e.center(); if not e.unit: return c
	for i in 2: c = e.center() + e.vel * flight(u, c)
	return c
func flight(u: Ent, p: Vector3) -> float: # seconds
	var i := sel if u == g.player else 0; var w := gun(u, i); if w.is_empty(): return 0.0
	if w.ballistic: return solve(w, u.center(), p).t
	if w.k == "missile": return u.pos.distance_to(p) / w.spd + 5
	var b: Array = g.ballistic(u.center(), p, w.spd, w.g); return Vector2(p.x - u.pos.x, p.z - u.pos.z).length() / maxf(1, w.spd * cos(b[1]))
func lay(u: Ent, p: Vector3) -> void:
	var w := gun(u, sel if u == g.player else 0); g.aim_at(u, p); if w.is_empty(): return
	if w.ballistic: u.up_el = elev(u, w, p); return
	if w.k == "shell": u.aim_pitch = g.ballistic(u.center(), p, w.spd, w.g)[1]

# ---------------- the player's sight ----------------
func toggle() -> void:
	if g.player == null or far(g.player) <= 0: g.hud.msg("Only tanks, artillery and ships have an artillery sight"); return
	on = not on; tgt = null; pt = Vector3.INF; sel = 0; old_ = []; g.hud.msg(g.opt.t("Artillery sight off" if not on else "Artillery sight: the gun is on your marker, just fire" if not g.guide.mark.is_empty() else "Artillery sight: set a marker on the map ({M}) or aim at a spotted enemy"))
func ready(i := 0) -> bool: return on and g.player != null and g.player.alive and not gun(g.player, i).is_empty()
func works() -> bool: return on and g.player != null and g.player.alive and far(g.player) > 0
func marks() -> Array: return g.live.filter(func(e): return reach(g.player, e)) if works() else []
func aim() -> void: # the marked enemy closest to the crosshair, or the marker on the map
	tgt = null; pt = Vector3.INF; if not works(): return
	var m := Vector3.INF; var b := .12
	if not g.guide.mark.is_empty(): m = Map.local(g.guide.mark.x, g.guide.mark.z); m.y = maxf(0, Map.ghw(m)); b = .03 # with a marker an enemy has to be right under the crosshair
	for e in marks():
		var a: float = (e.center() - g.cam.position).angle_to(g.cam_dir); if a < b: b = a; tgt = e
	pt = lead(g.player, tgt) if tgt != null else m
	if g.pil.pin != null and reach(g.player, g.pil.pin): tgt = g.pil.pin; pt = lead(g.player, tgt) # the locked enemy comes first
	if pt == Vector3.INF: return
	lay(g.player, pt); var now := [g.player, sel, tgt, roundf(g.player.pos.distance_to(pt) / 25)]
	if now != old_: old_ = now; tof = flight(g.player, pt)
	if g.vol.busy(g.player): tof = g.player.vol.land - g.match_t; old_ = []
	elif g.vol.ready(g.player, tgt): var n: int = g.vol.most(g.player, g.player.w[0], pt); tof = g.vol.wait(g.player, g.player.w[0], pt, n) if n > 1 else flight(g.player, pt); old_ = []
func say(s: String) -> bool:
	if hint < g.match_t: hint = g.match_t + 2; g.hud.msg(s)
	return false
func shoot(i := 0) -> bool:
	var u: Ent = g.player; sel = i
	if pt == Vector3.INF: return say(g.opt.t("No target: set a marker on the map ({M}) or aim at a spotted enemy"))
	var w := gun(u, i); var d := u.pos.distance_to(pt); lay(u, pt)
	if d > w.rng: return say("Out of range: %s away, %s reaches %s" % [g.hud.km(d), w.n, g.hud.km(w.rng)])
	if d < maxf(NEAR, w.near): return say("Too close for indirect fire")
	if u.kin == "mlrs" and not laid(u): u.up_t = 5.0; return say("Raising the launcher") if absf(u.lay - want(u)) > .1 else false
	if w.indirect or w.scatter > 0: g.spt.aid(u, pt, tgt)
	if g.vol.fits(u, w):
		if g.vol.busy(u): return false # the rest of the volley leaves by itself
		if g.vol.ready(u, tgt) and g.vol.begin(u, i, tgt.center() if tgt != null else pt, tgt): return true
	return g.fire(u, i, pt, null, w if u.type == "tank" else {})

# ---------------- rockets that fly an arc: the motor burns for a few seconds, then they fall like a thrown stone ----------------
var tabs := {} # weapon: {k: drag, r: distance for every elevation}
const ELS := 12
static func air(y: float) -> float: return exp(-maxf(y, 0) / 9000)
func sim(w: Dictionary, mx: float, el: float, k: float, y0: float, y1: float) -> Vector2: # distance and time until it comes down to the height y1
	var p := Vector2(0, y0); var c := Vector2(cos(el), sin(el)); var v := c * 45.0; var t := 0.0; var a: float = (mx - 45.0) / maxf(w.burn, .5); var dt := .1 if w.burn < 5 else .2
	while t < 600:
		if t < w.burn: v = c * maxf(30, v.length() + (a - g.GRAV * c.y) * dt) # the fins hold the course while the motor burns, as in fly()
		else:
			v /= 1 + v.length() * k * air(p.y) * dt; v.y -= g.GRAV * dt
			if t < w.burn + 12: dt = .2
		p += v * dt; t += dt
		if v.y < 0 and p.y < y1: var o := (y1 - p.y) / maxf(1, -v.y); return Vector2(p.x - v.x * o, t - o)
	return Vector2(p.x, t)
func heavy(w: Dictionary) -> float: # how fast it falls at last in the thick air near the ground, m/s: long and heavy rockets are slowed down the least
	return 1500.0 if w.burn >= 11 else 1100.0 if w.rng >= 100000 else 700.0 if w.rng >= 40000 else 480.0
func tab(w: Dictionary) -> Dictionary: # drag and speed when the motor stops, so that it just reaches its range, then the distance for every elevation
	if tabs.has(w.n): return tabs[w.n]
	var far_ := func(mx: float, k: float) -> bool: return maxf(sim(w, mx, RAISE, k, 100, 100).x, sim(w, mx, .72, k, 100, 100).x) > w.rng * 1.03
	var k: float = g.GRAV / heavy(w) / heavy(w); var mx: float = w.spd; var lo := 0.0; var hi := k
	if far_.call(mx, k): # it would fly too far: the motor is weaker, the air is not thicker
		lo = 200.0; hi = mx
		for i in 16:
			mx = (lo + hi) / 2
			if far_.call(mx, k): hi = mx
			else: lo = mx
	else:
		for i in 16:
			k = (lo + hi) / 2
			if far_.call(mx, k): lo = k
			else: hi = k
	var T := {k = k, mx = mx, r = []}; for i in ELS: T.r.append(sim(w, mx, lerpf(FLAT, RAISE, i / (ELS - 1.0)), k, 100, 100).x)
	tabs[w.n] = T; return T
func guess(w: Dictionary, d: float) -> float: # elevation for a distance
	var r: Array = tab(w).r; if d <= r[0]: return FLAT
	for i in range(1, ELS):
		if r[i] >= d: return lerpf(FLAT, RAISE, (i - 1 + (d - r[i - 1]) / (r[i] - r[i - 1])) / (ELS - 1.0))
		if r[i] <= r[i - 1]: break
	return RAISE
func elev(_u: Ent, w: Dictionary, p: Vector3) -> float: return guess(w, Vector2(p.x - _u.pos.x, p.z - _u.pos.z).length()) if w.ballistic else RAISE
func solve(w: Dictionary, a: Vector3, b: Vector3, up := 0.0) -> Dictionary: # {el, k, mx, t}: how to throw it from a to b; up: at least this steep, with a weaker motor
	var d := Vector2(b.x - a.x, b.z - a.z).length(); var T := tab(w); var k: float = T.k; var mx: float = T.mx; var el := maxf(guess(w, d), up); var s := sim(w, mx, el, k, a.y, b.y)
	if (el <= FLAT or up > 0) and s.x > d: # too close for the whole motor: it stops earlier. Never more drag instead, or the rocket floats down
		var lo := 60.0; var hi := mx
		for i in 14:
			mx = (lo + hi) / 2; s = sim(w, mx, el, k, a.y, b.y)
			if s.x > d: hi = mx
			else: lo = mx
		return {el = el, k = k, mx = mx, t = s.y}
	if d > w.rng * 1.02: # only the big missiles of the hunt: they burn until they are fast enough
		el = .7; k = 0.0; var lo := mx * .8; var hi := mx * 3
		for i in 14:
			mx = (lo + hi) / 2; s = sim(w, mx, el, k, a.y, b.y)
			if s.x > d: hi = mx
			else: lo = mx
		return {el = el, k = k, mx = mx, t = s.y}
	for i in 3:
		if absf(s.x - d) < 20: break
		var s2 := sim(w, mx, el + .01, k, a.y, b.y); var dd := (s2.x - s.x) / .01; if absf(dd) < d * .15: break # near the longest range the elevation changes nothing
		el = clampf(el + clampf((d - s.x) / dd, -.12, .12), .12, RAISE + .05); s = sim(w, mx, el, k, a.y, b.y)
	return {el = el, k = k, mx = mx, t = s.y}
func masked(w: Dictionary, s: Dictionary, a: Vector3, b: Vector3) -> bool: # does a hill stand in the way of this arc?
	var h := Vector3(b.x - a.x, 0, b.z - a.z); var L := maxf(1, h.length()); h /= L; var p := Vector2(0, a.y); var c := Vector2(cos(s.el), sin(s.el)); var v := c * 45.0; var t := 0.0
	while t < s.t:
		if t < w.burn: v = c * maxf(30, v.length() + ((s.mx - 45.0) / maxf(w.burn, .5) - g.GRAV * c.y) * .2)
		else: v /= 1 + v.length() * s.k * air(p.y) * .2; v.y -= g.GRAV * .2
		p += v * .2; t += .2; if p.x > L - 150: return false
		if p.x > 150 and p.y < 4500 and p.y < Map.ghw(a + h * p.x) + 15: return true
	return false
func launch(p: Dictionary, tube_: Vector3) -> void:
	var s := solve(p.w, p.pos, p.tpt)
	for up in [.55, RAISE]: if s.el < up - .05 and masked(p.w, s, p.pos, p.tpt): s = solve(p.w, p.pos, p.tpt, up) # over the hill
	var h := Vector3(p.tpt.x - p.pos.x, 0, p.tpt.z - p.pos.z).normalized()
	p.arc = true; p.k = s.k; p.mx = s.mx; p.tof = s.t; p.life = s.t * 1.3 + 15; p.dir = h * cos(s.el) + Vector3.UP * sin(s.el); p.loft = 0.0; p.vel = tube_ * maxf(45.0, p.vel.length())
func fly(p: Dictionary, dt: float) -> void:
	var w: Dictionary = p.w; p.age += dt; p.trail = p.age < w.burn; p.tip = false
	if p.trail: # straight along the rail, then onto the exact course
		var v: Vector3 = g.turn_to(p.vel.normalized(), p.dir, .5 * dt); p.vel = v * minf(p.mx, p.vel.length() + (p.mx - 45.0) / w.burn * dt)
	else:
		p.vel /= 1 + p.vel.length() * p.k * air(p.pos.y) * dt
		if p.vel.y < 0: # coming down. Guided ones steer to the aim point with their fins; for the others this only takes out rounding, the spread is already in tpt
			var hgt: float = maxf(0, p.pos.y - p.tpt.y); var t: float = (p.vel.y + sqrt(p.vel.y * p.vel.y + 2 * g.GRAV * hgt)) / g.GRAV; var e := Vector3(p.tpt.x - p.pos.x - p.vel.x * t, 0, p.tpt.z - p.pos.z - p.vel.z * t); p.vel += (e * 2.4 / maxf(.16, t * t)).limit_length((maxf(w.gl, 2.0) if w.gl > 0 else 2.0) * g.GRAV) * dt
			if p.jk > g.match_t and hgt > DODGE and t > 3: p.vel += Vector3(-p.vel.z, 0, p.vel.x).normalized() * (w.jink * g.GRAV * sin(p.age * TAU / 2.4) * dt) # weaves while an interceptor is close; the fins bring it back on course
	p.vel.y -= g.GRAV * dt; p.spd = p.vel.length()

# ---------------- AI tanks: only while they stand still and have nothing to shoot at directly ----------------
func think(u: Ent) -> void:
	var w := he(u); if w.is_empty(): return
	var o: Ent = u.ord.get("tgt"); var direct: bool = u.tgt != null and u.tgt.alive and g.ai_weapon(u, u.tgt, u.pos.distance_to(u.tgt.pos), u.los) >= 0
	if direct: u.far = null; return
	if o != null and reach(u, o): u.far = o
	elif not reach(u, u.far) or randf() < .03: u.far = _pick(u)
func _pick(u: Ent) -> Ent:
	var b: Ent = null; var bd: float = he(u).rng
	for e in g.spotted[u.team]:
		if e.cls == "soft" and e.kin == "inf" or not reach(u, e): continue
		var d: float = e.pos.distance_to(u.pos) * randf_range(.8, 1.2) * (1.0 if e.speed < 3 else 2.0); if d < bd: bd = d; b = e
	return b
func waits(u: Ent) -> bool: return u.shell and u.far != null and u.ord.get("tgt") == u.far and reach(u, u.far) # told to shell this target: stay here
func tank(u: Ent, dt: float) -> void:
	if u.far == null or u.speed > 1.0 or not reach(u, u.far): return
	if u.tgt != null and u.tgt.alive and u.los: return
	var p := lead(u, u.far); lay(u, p); u.lk += dt
	if u.lk > 2.0 / g.DF.react and g.ready_w(u, 0): # whoever watches the target corrects the fire, see spotter.gd
		g.fire(u, 0, p + g.fx.rv(minf(u.pos.distance_to(p), 6000) * g.DF.spread * 1.4 * g.spt.aid(u, p, u.far)) * Vector3(1, 0, 1), u.far, he(u))

# ---------------- rocket launchers ----------------
func want(u: Ent) -> float: return clampf(u.up_el, 0, u.m.maxE) if u.up_t > 0 else 0.0
func raise(u: Ent, dt: float) -> void: # every step, seen or not
	u.up_t = maxf(0, u.up_t - dt); var to := angle_difference(u.yaw, u.aim_yaw) if u.up_t > 0 else 0.0
	u.lay = move_toward(u.lay, want(u), dt * LAY)
	if u.lay > .2 or u.up_t > 0: u.lay_yaw = angle_difference(0, u.lay_yaw + clampf(angle_difference(u.lay_yaw, to), -TURN * dt, TURN * dt)) if u.lay > .12 else u.lay_yaw
	else: u.lay_yaw = move_toward(u.lay_yaw, 0, TURN * dt)
func laid(u: Ent) -> bool: return u.up_t > 0 and absf(u.lay - want(u)) < .05 and absf(angle_difference(u.lay_yaw, angle_difference(u.yaw, u.aim_yaw))) < .05
func pose(u: Ent) -> void: # the tubes as they are now, also for a launcher nobody looks at
	u.node.position = u.pos; u.node.basis = Basis(Quaternion(Vector3.UP, u.up)) * Basis(Vector3.UP, u.yaw)
	if u.m.has("turret"): u.m.turret.rotation.y = u.lay_yaw
	if u.m.has("pivot"): u.m.pivot.rotation.x = -u.lay
func tube(z: Array) -> Vector3: return (z[0].global_basis * z[2]).normalized() # where the muzzle points

# ---------------- drawing ----------------
func draw(o: Control) -> void:
	if not works(): return
	for e in marks():
		var c: Vector2 = o.proj(e.center()); if c == Vector2.INF: continue
		var s := maxf(11, o.half(e) * 1.5)
		var col := KH if e == tgt else Color(1, .55, .45, .9); o.square(o, c, s, col, 3.0 if e == tgt else 1.6)
		o.tx(c + Vector2(0, -s - 6), "%s  %s" % [e.d.n, o.km(e.pos.distance_to(g.player.pos))], 14, col, HORIZONTAL_ALIGNMENT_CENTER, 300)
	var mid: Vector2 = o.size / 2; o.draw_arc(mid, 46, 0, TAU, 48, KH, 2, true)
	if pt == Vector3.INF: o.tx(mid + Vector2(0, 74), g.opt.t("ARTILLERY SIGHT · up to %s · marker on the map ({M}) or crosshair on a spotted enemy" % o.km(far(g.player))), 15, KH, HORIZONTAL_ALIGNMENT_CENTER, 800); return
	var d: float = pt.distance_to(g.player.pos); o.tx(mid + Vector2(0, 74), "%s · %s · lands in %d s" % [tgt.d.n if tgt else "On the marker", o.km(d), ceili(tof)], 15, KH, HORIZONTAL_ALIGNMENT_CENTER, 700); var y := 94.0
	for i in g.player.w.size():
		var w := gun(g.player, i); if w.is_empty(): continue
		o.tx(mid + Vector2(0, y), "%s  %s: %s" % [["LMB", "RMB", g.opt.t("{E}"), g.opt.t("{C}")][i], w.n, "in range" if d <= w.rng else "%s too far" % o.km(d - w.rng)], 14, Color(.7, .95, .7) if d <= w.rng else Color(1, .62, .55), HORIZONTAL_ALIGNMENT_CENTER, 700); y += 18
	var vl: String = g.vol.line(g.player, pt, tgt); if vl != "": o.tx(mid + Vector2(0, y), vl, 14, KH, HORIZONTAL_ALIGNMENT_CENTER, 800); y += 18
	var sw := gun(g.player, sel); if sw.get("indirect", false) and not sw.get("smart", false) or sw.get("scatter", 0.0) > 0: o.tx(mid + Vector2(0, y), g.spt.line(g.player, pt, tgt), 14, KH, HORIZONTAL_ALIGNMENT_CENTER, 800)
func draw_map(o: CanvasItem, r: Rect2, P: Callable) -> void: # how far the guns reach
	if not works(): return
	var x: float = g.player.pos.x + Map.ox; var z: float = g.player.pos.z + Map.oz; var c: Vector2 = P.call(x, z); var S := {}
	for i in g.player.w.size(): var w := gun(g.player, i); if not w.is_empty(): S[w.rng] = true
	for q in S:
		var L := PackedVector2Array(); var n: float = c.distance_to(P.call(x + q, z)); if n > r.size.x * 4: continue
		for i in 97: L.append(c + Vector2.from_angle(i * TAU / 96) * n)
		for s in Geometry2D.intersect_polyline_with_polygon(L, PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)])): if s.size() > 1: o.draw_polyline(s, Color(KH, .8), 1.6, true)
