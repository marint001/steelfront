extends RefCounted
# Cruise missiles from the ground (g.crz): a truck (unit "crz") that stays near its base and raises its tubes before it fires, and a silo (building "silo" in
# forts.gd) at a base. Both fire by themselves only at what their side knows and what does not drive away: bases, defences that were found, parked guns and
# launchers. Several of them take the same target, so that it gets enough missiles at once. The player aims them with the plan (plan.gd), as commander also by
# an order to attack. Data: src/js/extras.js, weapons with `crz`.
const RAISE := .26    # radians a second
const EVERY := 3.0    # seconds between two looks for a target
const MOST := 6       # missiles in one salvo. How long an AI waits after one and how many it fires at most: LEVEL in brain.gd
const VALUE := {hq = 1.5, air = 1.6, port = 1.2, depot = 1.3, radar = 1.1, sam = 1.4, abm = 1.4, pd = 1.1, silo = 2.2, rkp = 1.3, rdn = 1.1, spg = .9, mlrs = 1.2, crz = 1.8, kam = 1.2, aa = .8, jam = .6, dradar = .7} # what a missile is worth there; everything else .7
const SHIELDS := ["ciws", "msl", "pd", "sam", "abm"]
var g; var t := 1.0; var rest := [0.0, 0.0]; var jobs := {} # unit: {e, n: missiles still to fire at it, until}
func clear() -> void: jobs = {}; rest = [60.0, 60.0]; t = 1.0
func one(u: Ent) -> bool: return u.kin == "crz" or (not u.unit and u.type == "silo")
func silos(tm: int) -> Array: return g.live.filter(func(e): return e.type == "silo" and e.team == tm and e.alive and not e.out)

# ---------------- the truck ----------------
func raise(u: Ent) -> void: u.up_t = 5.0
func step(u: Ent, dt: float) -> void: u.up_t = maxf(0, u.up_t - dt); u.lay = move_toward(u.lay, u.m.maxE if u.up_t > 0 and absf(u.speed) < 1.5 else 0.0, dt * RAISE)
func laid(u: Ent) -> bool: return not u.unit or (absf(u.speed) < 1.5 and u.lay > u.m.maxE - .05)
func near(u: Ent, w: Dictionary, p: Vector3) -> bool: # too close: it needs some kilometres to come down to its height
	if Vector2(p.x - u.pos.x, p.z - u.pos.z).length() >= w.near: return false
	if u.is_player: g.ext.say("Too close: %s needs at least %s" % [w.n, g.hud.km(w.near)])
	return true
func pose(u: Ent) -> void: if u.m.has("pivot"): u.m.pivot.rotation.x = -u.lay
func stays(u: Ent) -> bool: # it does not drive on now: the tubes are up, it has something to fire at, or its ordered target is in reach
	if jobs.has(u) or u.lay > .1: return true
	var o: Ent = u.ord.get("tgt"); return o != null and o.alive and in_reach(u, o)

# ---------------- targets ----------------
func in_reach(u: Ent, e: Ent) -> bool:
	if u.w.is_empty(): return false
	var d := Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length(); return d > u.w[0].near and d < u.w[0].rng * .98
func knows(tm: int, e: Ent) -> bool: return not (e.unit or e.aux) or g.spotted[tm].get(e, 0.0) >= g.match_t # fog of war: bases are on every map, everything else has to be found
func need(w: Dictionary, e: Ent) -> int: return clampi(ceili(e.hp / maxf(1, w.dmg * Map.meta.DMUL[w.dt][e.cls])), 1, MOST) # hits that destroy it
func coming(tm: int, e: Ent) -> int: # missiles that are on the way there
	var n := 0; for p in g.projs: if p.team == tm and not p.dead and p.w.strat and p.w.guide == "point" and p.tpt.distance_to(e.center()) < 60: n += 1
	return n
func worth(tm: int, u: Ent, e: Ent) -> float: # 0: not for a cruise missile
	if e.team == tm or not e.alive or e.cls in ["air", "ship"] or e.dom in ["drone", "sea"] or e.in_v != null or e.type in ["tel", "strip"]: return 0.0
	if e.unit and (not VALUE.has(e.kin) or absf(e.speed) > .5) or not knows(tm, e) or not in_reach(u, e) or g.city.no(u, e.pos): return 0.0
	if not e.unit and not e.aux and not g.rep.works(e, true): return .15
	return VALUE.get(e.kin, VALUE.get(e.type, .7)) * (1.4 if g.city.on() and tm == 1 and g.fort.items().get(e.type, {}).has("make") else 1.0)
func pick(tm: int, L: Array) -> Ent:
	var b: Ent = null; var bs := 0.0; var u: Ent = L[0]; var D: Array = g.live.filter(func(e): return e.team != tm and SHIELDS.has(e.type) and knows(tm, e) and not e.out) # air defence it knows of
	for e in g.live:
		if e.team == tm: continue
		var s := worth(tm, u, e); if s <= 0: continue
		s *= g.brn.ahead(tm, e.pos) * randf_range(.6, 1.4) / (1 + e.pos.distance_to(u.pos) / 150000) / (1 + .5 * D.filter(func(q): return q.pos.distance_to(e.pos) < 5000 and q != e).size()); if s > bs and coming(tm, e) == 0: bs = s; b = e
	return b
func idle(u: Ent) -> bool: return u.alive and not u.is_player and not u.out and u.in_v == null and not u.w.is_empty() and u.rel[0] <= 0 and u.ammo[0] > 0 and not u.rtb and not jobs.has(u) and not g.pln.busy(u) and not g.pln.keeps(u, u.w[0]) and not g.mis.jobs.has(u) and (not u.unit or absf(u.speed) < 1.5)
func update(dt: float) -> void:
	for u in g.live: if u.kin == "crz": step(u, dt)
	for u in jobs.keys(): _fire(u)
	for i in 2: rest[i] -= dt
	t -= dt; if t > 0: return
	t = EVERY
	for tm in 2:
		var A: Array = g.live.filter(func(u): return u.team == tm and one(u) and idle(u)); if A.is_empty(): continue
		for u in A.duplicate(): # an order comes first
			var o: Ent = u.ord.get("tgt") if u.unit else null; if o == null: continue
			A.erase(u); if o.alive and knows(tm, o) and in_reach(u, o) and coming(tm, o) < need(u.w[0], o): jobs[u] = {e = o, n = u.ammo[0], until = g.match_t + 60}
		A = A.filter(func(u): return not u.unit or u.ord.is_empty() or u.ord.done >= 0)
		if A.is_empty() or rest[tm] > 0 or g.autonomy(tm) == 0: continue
		A.shuffle(); var e := pick(tm, A); if e == null: continue
		var n := mini(g.brn.lev(tm).most, need(A[0].w[0], e) + 2); rest[tm] = g.brn.lev(tm).rest # two more, because some are shot down
		for u in A:
			if n <= 0: break
			if not in_reach(u, e): continue
			var k := mini(n, u.ammo[0]); n -= k; jobs[u] = {e = e, n = k, until = g.match_t + 60}
func _fire(u: Ent) -> void:
	var j: Dictionary = jobs[u]; var e: Ent = j.e
	if not u.alive or u.out or u.is_player or j.n <= 0 or u.w.is_empty() or u.rel[0] > 0 or not e.alive or g.match_t > j.until or not knows(u.team, e) or g.pln.busy(u): jobs.erase(u); return
	if u.unit: g.aim_at(u, e.center()); raise(u)
	if g.ready_w(u, 0) and laid(u) and g.fire(u, 0, e.center() + g.fx.rv(g.art.SURE) * Vector3(1, 0, 1), null): j.n -= 1
