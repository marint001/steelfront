extends RefCounted
# Planes that shoot down missiles (g.aam), the same rules for both sides. Only missiles with `amm` can (src/js/newer.js: AIM-120, PL-15, R-77), at
# 1. cruise missiles, anti-ship missiles and glide bombs that their side sees, or that the plane finds with its own radar in front of it (OWN),
# 2. a missile that comes at the plane itself, from in front only: hard to hit.
# AI pilots do both, and fighters without an order fly towards the first kind. The player locks a missile with Ctrl (`pin`) and fires as usual.
# A projectile that is after another one has `itgt`, those of planes also `hunt`: they fly like every missile (_fly_missile), not like the interceptors of shield.gd.
# Nothing here runs while no such missile is in the air, and otherwise only every STEP seconds.
const STEP := .5
const CONE := .9          # radians the nose may be off
const AT := .6            # share of its range at which an AI pilot fires
const KEEP := 2           # an AI pilot keeps so many missiles for aircraft
const OWN := 20000.0      # metres: a radar in the nose finds a cruise missile, less with `stl`
const CHASE := 40000.0    # metres a fighter without an order flies towards it
const PAIR := 2           # so many fighters for one missile
const SELF := [2500.0, 14000.0] # metres: when a pilot fires at a missile that comes at him
const TRY := .5           # chance that an AI pilot thinks of it, once for each missile
const PK := {cruise = .8, ship = .7, bomb = .6, own = .3} # chance that it destroys it when it gets there
const FUSE := 22.0        # metres
const LOCK := .6          # seconds the player needs
const LOST := 8.0
var g; var t := 0.0; var chase := {}; var next = null; var pin = null; var pin_t := 0.0; var pin_seen := 0.0; var hint := 0.0 # chase: {fighter: missile}; next: what the missile that is being fired goes for; pin: the player's lock
func clear() -> void: t = 0.0; chase = {}; next = null; pin = null

func worth(p: Dictionary) -> bool: return not p.dead and not p.gone and p.city == null and (p.w.k == "missile") and g.alm.kind(p.w) in ["cruise", "ship", "bomb"]
func arm(u: Ent) -> int: # its missile for this, -1 without one that is loaded
	for i in u.w.size(): if u.w[i].amm and u.ammo[i] > 0 and u.rel[i] <= 0: return i
	return -1
func up(u: Ent) -> bool: return u.dom == "jet" and u.alive and not u.gnd and u.op.is_empty()
func lead(u: Ent, p: Dictionary) -> Vector3: return p.pos + p.vel * (p.pos.distance_to(u.pos) / 1000.0)
func ahead(u: Ent, p: Dictionary) -> bool: return u.fwd.angle_to(lead(u, p) - u.pos) < CONE
func update(dt: float) -> void:
	if pin != null: _hold()
	t -= dt; if t > 0: return
	t = STEP; chase = {}; var T := [[], []]; var I := {}
	for p in g.threats: if worth(p): T[1 - p.team].append(p); p.after = 0
	for p in g.projs:
		if p.tgt == null or p.tgt.dom != "jet" or p.itgt != null or p.w.k != "missile" or p.dead: continue
		if I.has(p.tgt): I[p.tgt].append(p)
		else: I[p.tgt] = [p]
	if T[0].is_empty() and T[1].is_empty() and I.is_empty(): return
	for u: Ent in g.live:
		if u.dom != "jet" or not up(u): continue
		var i := arm(u); if i < 0: continue
		if I.has(u) and not u.is_player: _self(u, i, I[u])
		if not T[u.team].is_empty(): _hunt(u, i, T[u.team])
func _hunt(u: Ent, i: int, L: Array) -> void:
	var w: Dictionary = u.w[i]; var b = null; var bs := CHASE * CHASE
	for p in L:
		var d2: float = p.pos.distance_squared_to(u.pos); if d2 > bs: continue
		if not g.alm.seen(p): # its own radar
			if d2 > pow(OWN * p.w.stl, 2) or not ahead(u, p) or not Map.los(u.pos, p.pos): continue
			p.seen = g.match_t + STEP * 3; if not p.has("since"): p.since = g.match_t
		if p.get("shot_at", 0) == 0 and p.after < PAIR: bs = d2; b = p
	if b == null or u.is_player or (u.tgt != null and u.tgt.cls == "air") or g.ops.left(u, i) <= KEEP or g.pln.busy(u): return
	if bs < pow(w.rng * AT, 2) and ahead(u, b) and Map.los(u.pos, b.pos): shoot(u, i, b)
	elif u.tgt == null and free_to(u) and not g.city.shut(u, b.pos) and _safe(u, b.pos): chase[u] = b; b.after += 1
func _safe(u: Ent, c: Vector3) -> bool: var x := c.x + Map.ox; var z := c.z + Map.oz; return not g.awy.danger(u.team, u.pos.y).any(func(q): return Vector2(q[0] - x, q[1] - z).length() < q[2]) # not over air defence it knows of
func free_to(u: Ent) -> bool: return g.fgt(u) and g.autonomy(u.team) > 0 and (u.ord.is_empty() or u.ord.get("guard", false))
func _self(u: Ent, i: int, L: Array) -> void:
	for p in L:
		var d: float = p.pos.distance_to(u.pos); if p.has("tried") or d < SELF[0] or d > SELF[1] or not ahead(u, p): continue
		p.tried = true; if randf() < TRY: shoot(u, i, p); return
func steer(u: Ent) -> Vector3: # towards the missile it is after, at its cruising height
	var p: Dictionary = chase[u]; var to := lead(u, p) - u.pos; u.throttle = 1.2 if g.awy.dash(u, to.length() - 20000) else 1.0; return g.awy.hold(u, to)

# ---------------- the shot ----------------
func shoot(u: Ent, i: int, p: Dictionary) -> bool:
	next = p; var ok: bool = g.fire(u, i, lead(u, p), null); next = null; if ok: p.shot_at = p.get("shot_at", 0) + 1
	return ok
func _done(p: Dictionary, s: String, good := false) -> bool:
	p.itgt.shot_at = maxi(0, p.itgt.get("shot_at", 1) - 1); g.shot_result(p, s, good); if p.owner is Ent and p.owner.is_player and s != "": g.hud.msg("%s: %s" % [p.w.n, s.to_lower()], Color(.62, .96, .62) if good else Color(1, .85, .5))
	return false
func _meet(p: Dictionary, q: Dictionary) -> Vector3: # where they meet. Not g._meet: the other missile may be the faster one
	var r: Vector3 = q.pos - p.pos; var d := maxf(1, r.length()); var s: float = maxf(p.spd, p.mx * .7 if p.age < p.w.burn else 60.0); return q.pos + q.vel * minf(d / maxf(60, s - q.vel.dot(r) / d), 60)
func step(p: Dictionary, dt: float) -> bool: # false = finished
	var q: Dictionary = p.itgt
	if q.dead or q.gone: return _done(p, "TARGET GONE")
	if p.life <= 0: return _done(p, "MISS")
	q.hot = g.match_t + .5 # calculated every step from now on, see far_shot
	var a: Vector3 = p.pos - q.pos; g._fly_missile(p, _meet(p, q), dt); p.pos += p.vel * dt; var b: Vector3 = p.pos - q.pos - q.vel * dt
	var d := Geometry3D.get_closest_point_to_segment(Vector3.ZERO, a, b).length()
	if d < FUSE:
		var k: String = "own" if q.tgt != null and q.tgt.cls == "air" else g.alm.kind(q.w)
		if randf() < PK.get(k, PK.own): _done(p, "MISSILE SHOT DOWN", true); g.shoot_down(q, p.owner); return false
		g.fx.boom(p.pos, 3); return _done(p, "MISS")
	if d > p.pck + 300: return _done(p, "MISS") # flew past
	p.pck = minf(p.pck, d); return p.pos.y > Map.gh(p.pos) or _done(p, "MISS")

# ---------------- the player's lock ----------------
func able() -> bool: var u: Ent = g.player; return g.pil.eyes() and up(u) and u.w.any(func(w): return w.amm)
func known(p: Dictionary) -> bool: return p.tgt == g.player and p.w.k == "missile" or worth(p) and (g.alm.seen(p) or g.demo)
func _angle(at: Vector3) -> float: return g.cam_dir.angle_to(at - g.cam.position)
func key() -> bool: # Ctrl: true when it was about a missile. One that comes at the player goes first, otherwise what is closest to the crosshair
	if not able(): pin = null; return false
	var b = null; var bs: float = g.pil.CONE
	for p in g.projs:
		if p.team == g.player.team or p.dead or p.gone or p.itgt != null or not known(p): continue
		var a := _angle(p.pos) * (.3 if p.tgt == g.player else 1.0); if a < bs: bs = a; b = p
	if b != null and b.tgt != g.player: var e: Ent = g.pil.under(); if e != null and _angle(e.center()) < bs: b = null
	if b == null: pin = null; return false
	if pin != null and is_same(b, pin): pin = null; g.hud.msg("Lock off")
	else: pin = b; pin_t = g.match_t; pin_seen = g.match_t; g.pil.pin = null; g.lock_c = null; g.lock_ok = false; g.fx.beep(950); g.hud.msg("Locked: %s, %s" % [b.w.n, g.hud.km(b.pos.distance_to(g.player.pos))])
	return true
func _hold() -> void:
	if not able() or pin.dead or pin.gone: pin = null; return
	if known(pin): pin_seen = g.match_t
	elif g.match_t - pin_seen > LOST: pin = null; g.hud.msg("Lock lost: nobody sees the missile any more", Color(1, .69, .66))
func why(u: Ent, w: Dictionary) -> String: # what is missing, "" when it can be fired
	var d: float = pin.pos.distance_to(u.pos)
	if d > w.rng: return "%s away, %s reaches %s" % [g.hud.km(d), w.n, g.hud.km(w.rng)]
	if not ahead(u, pin): return "turn towards it"
	if pin.get("shot_at", 0) > 0: return "one missile is on its way"
	return "locking on" if g.match_t - pin_t < LOCK else ""
func takes(u: Ent, i: int) -> bool: # the player pressed the button of weapon i: true when it was meant for the locked missile
	if pin == null or not u.w[i].amm: return false
	if not g.ready_w(u, i): return true
	var s := why(u, u.w[i]); if s == "": shoot(u, i, pin)
	elif hint < g.match_t: hint = g.match_t + 2; g.hud.msg("Not yet: " + s, Color(1, .85, .5))
	return true
func helps(u: Ent) -> bool: return pin == null and able() and arm(u) >= 0 and g.projs.any(func(p): return p.tgt == u and p.itgt == null and ahead(u, p)) # for the warning
func draw(h: Control) -> void:
	if pin == null or g.player == null: return
	var u: Ent = g.player; var q: Array = g.pil.edge(h, pin.pos); var c: Vector2 = q[0]; var RED: Color = g.pil.HOT; var i := arm(u); var s: String = why(u, u.w[i]) if i >= 0 else "loading"
	for v in [[Color(0, 0, 0, .5), 5.0], [RED.lightened(.45) if s == "" and fmod(g.match_t, .4) < .2 else RED, 2.6]]: h.draw_polyline(PackedVector2Array([c + Vector2(0, -20), c + Vector2(20, 0), c + Vector2(0, 20), c + Vector2(-20, 0), c + Vector2(0, -20)]), v[0], v[1], true)
	if q[1]: g.pil._arrow(h, c, q[2], RED)
	h.tx(c + Vector2(0, -28), "%s  %s" % [pin.w.n, h.km(pin.pos.distance_to(u.pos))], 15, RED.lightened(.5), HORIZONTAL_ALIGNMENT_CENTER, 400)
	if g.shot == null: h.tx(c + Vector2(0, 50), "FIRE  %s  %s" % [g.scp.names(u)[i], u.w[i].n] if s == "" else s, 14, Color(.7, 1, .7) if s == "" else Color(1, .85, .6), HORIZONTAL_ALIGNMENT_CENTER, 420)
