extends RefCounted
# Radars and what hides from them (g.emc), the same rules for both sides.
# Low flying: radars and eyes on the ground see an aircraft below TOP only when no hill is in between (`view`, asked by _spot in game.gd).
# Missiles from the ground that need a radar (src/js/motors.js: `gr` all the way, `act` until their own radar takes over) lose the target when their battery is
# destroyed, switched off, or nobody sees the target any more.
# Switching off: when an anti-radar missile comes, a radar sometimes goes silent for a while (Ent.mute): it is blind, its battery does not shoot, the missile flies to where it was.
const TOP := 1500.0     # metres above the ground; higher up nothing hides
const EYES := 2500.0    # so close it is seen anyway
const OWN := 9000.0     # from here on PAC-3 and AMRAAM find the target with their own radar
const GRACE := 2.5      # seconds without radar until a missile has lost its target
const EVERY := .5
const ODDS := {radar = .55, rdo = .55, rdn = .55, rds = .3, jmst = .4, sam = .3, pd = .3, msl = .3, abm = .3} # chance to switch off, once for every attack
const NOTICE := [15.0, 20000.0] # seconds before the hit, metres: this late the crew notices the missile
const OFF := [30.0, 60.0]; const AGAIN := 25.0 # seconds it stays off; seconds until the next attack counts as a new one
const MISS := [6.0, 45.0] # metres the missile lands from a radar that went silent
var g; var t := 0.0; var tried := {}
func clear() -> void: t = 0.0; tried = {}
func off(e: Ent) -> bool: return e.mute > g.match_t

# ---------------- hills ----------------
func clear_way(a: Vector3, b: Vector3) -> bool: # like Map.los, but close steps at both ends, where the hills count that hide somebody, also over 60 km
	var L := Vector2(b.x - a.x, b.z - a.z).length(); if L < 60: return true
	var s := 60.0; var st := 60.0
	while s < L * .5:
		for q in [1.0 - s / L, s / L]:
			var p := a.lerp(b, q); if Map.raw(p.x + Map.ox, p.z + Map.oz) + 1.5 > p.y: return false
		st = minf(st * 1.12, 900.0); s += st
	return true
func low(e: Ent) -> bool: return e.cls == "air" and e.dom != "drone" and not e.gnd and e.pos.y - Map.ghw(e.pos) < TOP
func view(o: Ent, e: Ent) -> bool: # o sees over the hills to the aircraft e
	if not low(e) or o.pos.distance_squared_to(e.pos) < EYES * EYES: return true
	return clear_way(o.pos + Vector3(0, g.alm.MAST.get(o.type, o.cy + 2.5), 0), e.center())
func beam(u: Ent) -> bool: return not u.unit and not u.w.is_empty() and (u.w[0].gr or u.w[0].act) # its missiles need its radar

# ---------------- missiles on their way ----------------
func lost(p: Dictionary) -> bool: # every step for a missile that follows an aircraft
	if g.match_t < p.get("em_t", 0.0): return false
	p.em_t = g.match_t + EVERY; var e: Ent = p.tgt; if p.w.act and p.pos.distance_to(e.pos) < OWN: return false
	var o = p.owner; var why := ""
	if not o is Ent or not o.alive or o.out: why = "its radar is destroyed"
	elif off(o): why = "its radar is switched off"
	elif g.spotted[p.team].get(e, 0.0) < g.match_t or not view(o, e): why = "their radar cannot see you"
	if why == "": p.em_n = 0.0; return false
	p.em_n = p.get("em_n", 0.0) + EVERY; if p.em_n < GRACE: return false
	if e.is_player: g.hud.msg("The missile lost you: " + why, Color(.62, .96, .62))
	return true

# ---------------- radars that switch off ----------------
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = .25
	for p in g.projs:
		if not p.w.arm or p.dead or p.tgt == null or not p.tgt.alive: continue
		var e: Ent = p.tgt; var d: float = p.pos.distance_to(e.pos)
		if off(e): _blind(p, e); continue
		if e.unit or not ODDS.has(e.type) or tried.get(e, -99.0) > g.match_t or d > NOTICE[1] or d / maxf(100, p.spd) > NOTICE[0] or ((e.team == 0 or g.hq.two) and not g.hq.set_(e.team, "mute")): continue
		tried[e] = g.match_t + AGAIN; if randf() < ODDS[e.type]: silent(e, p)
	for e in tried.keys(): if not e.alive or tried[e] < g.match_t - 60: tried.erase(e)
func silent(e: Ent, p := {}) -> void:
	e.mute = g.match_t + randf_range(OFF[0], OFF[1]); e.tgt = null
	if g.demo: return
	if e.team == 0 or g.hq.two: g.hq.msg(e.team, "%s: %s switched off for %d s, an anti-radar missile is coming" % [e.site.get("n", ""), e.d.n, roundi(e.mute - g.match_t)], Color(1, .85, .35))
	elif not p.is_empty() and p.owner is Ent and p.owner.is_player: g.hud.msg("The enemy switched the %s off. It is blind now" % e.d.n, Color(1, .85, .35))
func _blind(p: Dictionary, e: Ent) -> void: # it remembers the place, but not exactly
	p.tgt = null; p.mark = null; p.tpt = e.pos + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(MISS[0], MISS[1]); p.tpt.y = Map.ghw(p.tpt)
