extends RefCounted
# Rocket launchers raise their tubes before they fire, and tanks can shoot over hills like a howitzer at anything a friend has spotted.
const RAISE := .85; const LAY := .34; const TURN := .8 # launcher elevation (radians), raising and turning speed (radians a second)
const NEAR := 700.0 # metres; closer than this a tank shoots directly
const KH := Color(.94, .9, .55)
var g; var on := false; var tgt: Ent = null; var pt := Vector3.INF; var hint := 0.0 # the player's artillery sight
func setup(game) -> void: # an indirect HE round for every tank gun: a weaker charge, so that the low mount of the gun is enough
	g = game; var old := {}
	for f in g.FAC: for w in g.FAC[f].odef.tank.w: old[w] = true
	for k in g.W.keys():
		var w: Dictionary = g.W[k]
		if w.k != "shell" or w.dt != "at": continue
		var h := w.duplicate(); h.key = k + "_he"; h.n = w.n + ", HE over hills"; h.dt = "he"; h.indirect = true; h.g = 22.0; h.rng = 6000.0 if old.has(k) else 8500.0; h.dmg = roundf(w.dmg * .62); h.splash = 11.0 if old.has(k) else 13.0; h.rof = w.rof * 1.7; h.spread = .0022 if old.has(k) else .0014
		h.spd = sqrt(h.g * h.rng * 1.06 / sin(2 * .28)); g.W[h.key] = h
func he(u: Ent) -> Dictionary: return g.W.get(u.w[0].key + "_he", {}) if u.type == "tank" and not u.w.is_empty() else {}
func reach(u: Ent, e: Ent) -> bool: # may this tank shell that target? only what its side can see right now
	if e == null or not e.alive or e.team == u.team or e.cls == "air" or e.in_v != null: return false
	if e.unit and g.spotted[u.team].get(e, 0.0) < g.match_t: return false
	if not e.unit and e.aux: return false
	var d := e.pos.distance_to(u.pos); return d > NEAR and d < he(u).rng
func lead(u: Ent, e: Ent) -> Vector3: # where the target will be when the round lands
	var w := he(u); var c := e.center(); if not e.unit: return c
	for i in 2: c = e.center() + e.vel * flight(u, c)
	return c
func flight(u: Ent, p: Vector3) -> float: var w := he(u); var b: Array = g.ballistic(u.center(), p, w.spd, w.g); return Vector2(p.x - u.pos.x, p.z - u.pos.z).length() / maxf(1, w.spd * cos(b[1]))
func lay(u: Ent, p: Vector3) -> void: var w := he(u); g.aim_at(u, p); u.aim_pitch = g.ballistic(u.center(), p, w.spd, w.g)[1]

# ---------------- the player's tank ----------------
func toggle() -> void:
	if g.player == null or he(g.player).is_empty(): g.hud.msg("Only tanks have an artillery sight"); return
	on = not on; tgt = null; g.hud.msg("Artillery sight: put the crosshair on a marked enemy and fire" if on else "Artillery sight off")
func ready() -> bool: return on and g.player != null and g.player.alive and not he(g.player).is_empty()
func marks() -> Array: return g.live.filter(func(e): return reach(g.player, e)) if ready() else []
func aim() -> void: # the marked enemy closest to the crosshair
	tgt = null; pt = Vector3.INF; if not ready(): return
	var b := .12
	for e in marks():
		var a: float = (e.center() - g.cam.position).angle_to(g.cam_dir); if a < b: b = a; tgt = e
	if tgt != null: pt = lead(g.player, tgt); lay(g.player, pt)
func shoot() -> bool:
	if tgt == null:
		if hint < g.match_t: hint = g.match_t + 2; g.hud.msg("No spotted enemy at the crosshair · B leaves the artillery sight")
		return false
	return g.fire(g.player, 0, pt, null, he(g.player))

# ---------------- AI tanks: only while they stand still and have nothing to shoot at directly ----------------
func think(u: Ent) -> void:
	var w := he(u); if w.is_empty(): return
	var was := u.far; var o: Ent = u.ord.get("tgt"); var direct: bool = u.tgt != null and u.tgt.alive and g.ai_weapon(u, u.tgt, u.pos.distance_to(u.tgt.pos), u.los) >= 0
	if direct: u.far = null; return
	if o != null and reach(u, o): u.far = o
	elif not reach(u, u.far) or randf() < .03: u.far = _pick(u)
	if u.far != was: u.corr = 0
func _pick(u: Ent) -> Ent:
	var b: Ent = null; var bd: float = he(u).rng
	for e in g.spotted[u.team]:
		if e.cls == "soft" and e.type == "inf" or not reach(u, e): continue
		var d: float = e.pos.distance_to(u.pos) * randf_range(.8, 1.2) * (1.0 if e.speed < 3 else 2.0); if d < bd: bd = d; b = e
	return b
func waits(u: Ent) -> bool: return u.shell and u.far != null and u.ord.get("tgt") == u.far and reach(u, u.far) # told to shell this target: stay here
func tank(u: Ent, dt: float) -> void:
	if u.far == null or u.speed > 1.0 or not reach(u, u.far): return
	if u.tgt != null and u.tgt.alive and u.los: return
	var p := lead(u, u.far); lay(u, p); u.lk += dt
	if u.lk > 2.0 / g.DF.react and g.ready_w(u, 0): # the scout corrects the fire: every shot lands closer, down to a quarter of the first error
		g.fire(u, 0, p + g.fx.rv(minf(u.pos.distance_to(p), 6000) * g.DF.spread * 1.4 * maxf(.25, 1.0 / (1.0 + .4 * u.corr))) * Vector3(1, 0, 1), null, he(u)); u.corr += 1

# ---------------- rocket launchers ----------------
func want(u: Ent) -> float: return clampf(RAISE, 0, u.m.maxE) if u.up_t > 0 else 0.0
func raise(u: Ent, dt: float) -> void: # every step, seen or not
	u.up_t = maxf(0, u.up_t - dt); var to := angle_difference(u.yaw, u.aim_yaw) if u.up_t > 0 else 0.0
	u.lay = move_toward(u.lay, want(u), dt * LAY)
	if u.lay > .2 or u.up_t > 0: u.lay_yaw = angle_difference(0, u.lay_yaw + clampf(angle_difference(u.lay_yaw, to), -TURN * dt, TURN * dt)) if u.lay > .12 else u.lay_yaw
	else: u.lay_yaw = move_toward(u.lay_yaw, 0, TURN * dt)
func laid(u: Ent) -> bool: return u.up_t > 0 and absf(u.lay - want(u)) < .02 and absf(angle_difference(u.lay_yaw, angle_difference(u.yaw, u.aim_yaw))) < .05
func pose(u: Ent) -> void: # the tubes as they are now, also for a launcher nobody looks at
	u.node.position = u.pos; u.node.basis = Basis(Quaternion(Vector3.UP, u.up)) * Basis(Vector3.UP, u.yaw)
	if u.m.has("turret"): u.m.turret.rotation.y = u.lay_yaw
	if u.m.has("pivot"): u.m.pivot.rotation.x = -u.lay
func tube(z: Array) -> Vector3: return (z[0].global_basis * z[2]).normalized() # where the muzzle points

# ---------------- drawing ----------------
func draw(o: Control) -> void:
	if not ready(): return
	for e in marks():
		var c: Vector2 = o.proj(e.center()); if c == Vector2.INF: continue
		var s := maxf(11, o.half(e) * 1.5)
		var col := KH if e == tgt else Color(1, .55, .45, .9); o.draw_polyline(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0), c + Vector2(0, -s)]), col, 3.0 if e == tgt else 1.6, true)
		o.tx(c + Vector2(0, -s - 6), "%s  %s" % [e.d.n, o.km(e.pos.distance_to(g.player.pos))], 14, col, HORIZONTAL_ALIGNMENT_CENTER, 300)
	var mid: Vector2 = o.size / 2; o.draw_arc(mid, 46, 0, TAU, 48, KH, 2, true)
	o.tx(mid + Vector2(0, 74), "%s · %s · lands in %d s" % [tgt.d.n, o.km(tgt.pos.distance_to(g.player.pos)), ceili(flight(g.player, pt))] if tgt else "ARTILLERY SIGHT · %s to %s · needs a friend who sees the target" % [o.km(NEAR), o.km(he(g.player).rng)], 15, KH, HORIZONTAL_ALIGNMENT_CENTER, 700)
