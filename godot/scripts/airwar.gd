extends RefCounted
# How planes defend themselves: flares against missiles that see heat, chaff and jamming (EW) against radar missiles, and tail guns on bombers.
# Tables: `ew` (chance to break the lock of one radar missile) and `tail` [weapon, metres, half angle] in src/js/wings.js, `ir` / `rad` of a missile in src/js/motors.js.
const FLARE := .78     # chance that flares pull a heat seeker away
const CHAFF := .4      # the same for chaff and a radar missile
const EW_AT := 6000.0  # metres; every missile is jammed once, when it comes this close
var g; var guns := {}  # bomber: [seconds to the next shot, shots left, target]
func clear() -> void: guns = {}
func jam(p: Dictionary) -> void:
	var u: Ent = p.tgt; if not p.w.rad or u == null or not u.unit: return
	var by := u; if randf() >= u.d.get("ew", 0.0): by = _help(u); if by == null: return
	p.tgt = null; p.tpt = u.pos + u.vel * 3 + Vector3(randf_range(-1, 1), randf_range(-.4, .4), randf_range(-1, 1)) * 900; p.loft = 0.0
	if u.is_player: g.hud.msg("Missile jammed" if by == u else "%s jammed the missile" % by.d.n, Color(.62, .96, .62))
	elif by.is_player: g.hud.msg("You jammed a missile that flew at %s" % u.d.n, Color(.62, .96, .62))
	elif p.owner is Ent and p.owner.is_player: g.hud.msg("%s jammed your missile" % by.d.n, Color(1, .69, .66))
func _help(u: Ent) -> Ent: # a friendly plane near it with a strong jammer (`ecm` [metres, chance] in src/js/wings.js). Every one of them tries it once, two at most
	if u.dom != "jet": return null
	var n := 0
	for q in g.live:
		if q.team != u.team or q == u or q.dom != "jet" or not q.d.has("ecm") or not q.alive or q.gnd or q.pos.distance_squared_to(u.pos) > q.d.ecm[0] * q.d.ecm[0]: continue
		n += 1; if randf() < q.d.ecm[1]: return q
		if n >= 2: break
	return null
func behind(u: Ent, e: Ent, T: Array) -> bool: # inside the cone of the tail gun
	var c: Vector3 = e.center() - u.pos; return c.length() < T[1] and c.angle_to(-u.fwd) < T[2]
func update(dt: float) -> void:
	for u in g.live:
		if u.dom != "jet" or u.gnd or not u.d.has("tail"): continue
		if not guns.has(u): guns[u] = [randf(), 0, null]
		var G: Array = guns[u]; var T: Array = u.d.tail; var w: Dictionary = g.W[T[0]]; G[0] -= dt; if G[0] > 0: continue
		var e = G[2]
		if e == null or not is_instance_valid(e) or not e.alive or not behind(u, e, T):
			G[2] = null; G[0] = .5; for q in g.live: if q.team != u.team and q.cls == "air" and q.alive and not q.gnd and behind(u, q, T): G[2] = q; G[0] = .8; break # the gunner needs a moment to aim
			continue
		if G[1] <= 0: G[1] = int(w.mag)
		var from: Vector3 = u.pos - u.fwd * (u.r + 2); var d: float = from.distance_to(e.center()); var dir: Vector3 = (e.center() + (e.vel - u.vel) * d / w.spd - from).normalized()
		dir = (dir + g.fx.rv(w.spread)).normalized(); var o: Dictionary = g._proj(w, u, u.team, from, dir * w.spd + u.vel, "tracer", w.rng * 1.4 / w.spd); o.g = 2.0
		g.fx.muzzle(from, .8); g.fx.sfx(w.snd, from, .7); G[1] -= 1; G[0] = w.rof if G[1] > 0 else float(w.rel)
	for u in guns.keys(): if not is_instance_valid(u) or not u.alive: guns.erase(u)
