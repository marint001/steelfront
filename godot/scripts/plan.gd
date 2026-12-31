extends RefCounted
# Planned missile attacks (g.pln): pick targets, say how many missiles each one gets, then launch everything at once. The window is plan_view.gd (key F2).
# Cruise and anti-ship missiles of ships, cruise missiles of trucks and silos (cruise.gd), rocket launchers with guided rockets or ballistic missiles, and soldiers and vehicles with guided missiles take part.
# Planes with stand-off missiles (standoff.gd) take part too: all bombers, fighters only when they are selected. They fly to their launch point first, everything else waits for them.
# Commander: the selected units, or without a selection every one that has such missiles. As one unit: the unit you control. Enemies nobody sees are never followed.
const LEAD := 3.0         # seconds until the first launch
const RAISE := 9.0        # a rocket launcher needs these to stop and raise its tubes
const GIVE_UP := 45.0     # a missile that could not be fired for so long stays on board
const PATIENT := 300.0    # the same for a plane, which may have to fly around air defence
const MOST := 24          # missiles for one target
const BAD := Color(1, .69, .66)
var g; var tm := 0; var twin = null # the side it belongs to; the plans of the other commander when there are two, see hq.gd
var targets: Array = []; var jobs: Array = []; var held := {}; var together := true; var keep := true # targets: {e, x, z, n, w (weapon name, "" = any)}; jobs: {u, i, T, at}; held: rocket launchers that stand still for it, [its order, the order before]
func clear() -> void: targets = []; jobs = []; held = {}

# ---------------- who and what ----------------
func fits(u: Ent, i: int) -> bool: # a guided missile against the ground or ships
	var w: Dictionary = u.w[i]; if u.dom == "jet": return g.sto.far(w)
	return w.k == "missile" and not w.base and (w.guide == "point" and w.gl > 0 or w.lock == "ground") and (u.dom in ["sea", "ground"] or u.type == "silo")
func carries(u: Ent) -> bool:
	for i in u.w.size(): if fits(u, i): return true
	return false
func shooters() -> Array:
	if tm == 0 and g.state == "play" and g.player != null: return ([g.player] if g.player.alive and g.player.in_v == null and carries(g.player) else []) + g.crz.silos(tm)
	var S: Array = g.cmd.sel.filter(func(u): return g.cmd.selectable(u) and carries(u)); return S if not S.is_empty() else g.live.filter(func(u): return g.cmd.selectable(u) and not g.fgt(u) and carries(u)) + g.crz.silos(tm)
func ours() -> Array: return shooters()
func stock() -> Dictionary: # weapon name: [ready now, loading, units, range]
	var S := {}
	for u in shooters(): for i in u.w.size():
		if not fits(u, i): continue
		var w: Dictionary = u.w[i]; if not S.has(w.n): S[w.n] = [0, 0, 0, w.rng]
		S[w.n][2] += 1; if u.rel[i] > 0: S[w.n][1] += 1
		else: S[w.n][0] += u.ammo[i] - taken(u, i)
	return S
func taken(u: Ent, i: int) -> int: return jobs.filter(func(j): return j.u == u and j.i == i).size()
func keeps(u: Ent, w: Dictionary) -> bool: # the unit does not use this weapon on its own: the plan needs it
	if u.team != tm: return twin != null and twin.keeps(u, w)
	if targets.is_empty() and jobs.is_empty(): return false
	if w.k != "missile" or w.lock == "air" or u.dom in ["jet", "heli"]: return false
	return jobs.any(func(j): return j.u == u and u.w[j.i].n == w.n) or (keep and not targets.is_empty() and w.rng > 9000 and (w.guide == "point" or w.anti))
func sees(e: Ent) -> bool: return e.team != tm and e.alive and g.fog.known(e, tm) # does our side?
func busy(u: Ent) -> bool: return held.has(u) if u.team == tm else twin != null and twin.busy(u) # a launcher or a plane that waits for its moment; it looks for no other target
func flies(u: Ent) -> bool: return busy(u) and not job(u).is_empty()

# ---------------- the list of targets ----------------
func at(T: Dictionary) -> Vector3: # where it is, as far as Blue knows
	if T.e != null and T.e.alive and sees(T.e): T.x = T.e.pos.x + Map.ox; T.z = T.e.pos.z + Map.oz; return T.e.center()
	var p: Vector3 = Map.local(T.x, T.z); p.y = maxf(0, Map.ghw(p)); return p
func name_(T: Dictionary) -> String: return g.bri.title(T.e) if T.e != null and T.e.type == "bridge" else T.e.d.n if T.e != null else "Place near " + g.cmd.place(T.x, T.z).get_slice(",", 0)
func hits(T: Dictionary) -> int: # so many of the missile it gets destroy it, 0 for a place
	if T.e == null: return 0
	var w := {}; for q in _choices(T): if w.is_empty() or q[2].dmg > w.dmg: w = q[2]
	return clampi(ceili(T.e.d.hp / maxf(1, w.dmg * Map.meta.DMUL[w.dt][T.e.cls])), 1, MOST) if not w.is_empty() else 0
func add(x: float, z: float, e: Ent = null) -> Dictionary: # again on the same one: one missile more
	for T in targets: if (e != null and T.e == e) or (e == null and T.e == null and Vector2(T.x - x, T.z - z).length() < 60): more(T, 1); return T
	var T := {e = e, x = x, z = z, n = 1, w = ""}; targets.append(T); T.n = maxi(1, hits(T)) if e != null else 2; return T
func more(T: Dictionary, k: int) -> void:
	T.n = mini(MOST, T.n + k); if T.n <= 0: targets.erase(T)
func can(u: Ent, i: int, T: Dictionary) -> bool:
	if not fits(u, i): return false
	var w: Dictionary = u.w[i]; if T.w != "" and w.n != T.w: return false
	if T.e != null and not g.can_hit(w, T.e): return false
	if u.dom == "jet" and (T.e != null and T.e.unit and w.lock == "" or u.type == "cargo" or u.hp < u.d.hp * g.ops.HURT): return false
	if T.e == null and w.lock != "": return false
	var p := at(T); var d := Vector2(p.x - u.pos.x, p.z - u.pos.z).length(); if u.dom == "jet" and not u.is_player: return true # it flies there
	if d > w.rng * .98 or d < (g.art.NEAR if w.ballistic else maxf(150.0, w.near)): return false
	return w.guide == "point" or u.dom == "sea" or (T.e != null and g.eye(u, T.e)) # soldiers have to see it
func _choices(T: Dictionary) -> Array: # [unit, weapon number, weapon] of everything that reaches it
	var L := []; for u in shooters(): for i in u.w.size(): if can(u, i, T): L.append([u, i, u.w[i]])
	return L
func kinds(T: Dictionary) -> Array: # names of the weapons that could be used against it
	var keep_w: String = T.w; T.w = ""; var L := []; for q in _choices(T): if not L.has(q[2].n): L.append(q[2].n)
	T.w = keep_w; return L
func turn_kind(T: Dictionary) -> void: var L := [""] + kinds(T); T.w = L[(L.find(T.w) + 1) % L.size()]

# ---------------- sharing out ----------------
func share() -> Dictionary: # {L: launches [{u, i, T, fly}], got: missiles for every target, in the order of the list}
	var left := {}; var load := {}; var L := []; var got := []
	for T in targets:
		var C := _choices(T); var n := 0; var p := at(T); var big: bool = T.e == null or not T.e.unit or T.e.cls == "ship"
		while n < T.n:
			var best := []; var bs := 1e18
			for q in C:
				var u: Ent = q[0]; var k := "%d/%d" % [u.get_instance_id(), q[1]]; if not left.has(k): left[k] = 0 if u.rel[q[1]] > 0 else u.ammo[q[1]] - taken(u, q[1])
				if left[k] <= 0: continue
				var s: float = load.get(u, 0) * 3.0 + (0.0 if q[2].anti else 40.0 if T.e != null and T.e.cls == "ship" else 0.0) + (3000.0 / maxf(1, q[2].dmg) if big else q[2].dmg / 100.0) + q[2].rng / 1e5 + (25.0 if u.dom == "jet" else 0.0) # heavy ones for buildings and ships, light ones for vehicles; shared among all who can
				if s < bs: bs = s; best = q
			if best.is_empty(): break
			var b: Ent = best[0]; left["%d/%d" % [b.get_instance_id(), best[1]]] -= 1; load[b] = load.get(b, 0) + 1; L.append({u = b, i = best[1], T = T, fly = _fly(b, best[2], p)}); n += 1
		got.append(n)
	return {L = L, got = got}
func _fly(u: Ent, w: Dictionary, p: Vector3) -> float: # seconds in the air
	if w.ballistic: return g.art.solve(w, u.center(), p).t
	if u.dom == "jet": return minf(u.pos.distance_to(p), w.rng * NEARER) / w.spd + 6.0
	return u.pos.distance_to(p) / w.spd + (4.0 if w.vls or u.dom == "sea" else 1.0) + (maxf(0, w.burn) * .35)
const NEARER := .9        # share of the range at which planes launch
func _lead(u: Ent, i: int, p: Vector3) -> float: # seconds it needs before it can fire
	if u.dom != "jet": return RAISE if u.kin in ["mlrs", "crz"] else 0.0
	return maxf(0, Vector2(p.x - u.pos.x, p.z - u.pos.z).length() - u.w[i].rng * NEARER) * 1.12 / maxf(60, u.d.spd) + 60.0 + (75.0 if u.gnd else 0.0)
func wing(u: Ent) -> Vector3: # where a plane steers that waits for its moment: to the edge of the range, along it, and at the end with the nose to the target
	if u.team != tm: return twin.wing(u)
	var j := job(u); var w: Dictionary = u.w[j.i]; var p := at(j.T); var to := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z); var R: float = w.rng * NEARER; var left: float = j.at - g.match_t
	if to.length() > R * 1.04: u.throttle = 1.0; return g.awy.hold(u, g.awy.next(u, p) - u.pos)
	u.throttle = .6; return g.sto.away(u, p, R) if left > 15.0 else g.awy.hold(u, g.sto.aside(u, w, to))
func wish() -> Array: return targets.map(func(T): return [g.hq.num(T.e), T.x, T.z, T.n, T.w]) # the list as data
func launch() -> int:
	if not targets.is_empty() and g.hq.ask("plan", [wish(), together]): targets = []; return 0
	var S := share(); var L: Array = S.L; if L.is_empty(): g.hud.msg("Nothing to launch: no target is in reach, or the missiles are still loading" if not targets.is_empty() else "Choose targets first", BAD); return 0
	var by := {}; for q in L: if not by.has(q.u): by[q.u] = []
	for q in L: by[q.u].append(q)
	for u in by: # from the last launch back to the first, so that everything arrives together
		var A: Array = by[u]; A.sort_custom(func(a, b): return a.fly > b.fly); var t := 1e18
		for k in range(A.size() - 1, -1, -1):
			var q: Dictionary = A[k]; var gap: float = u.w[q.i].rof * (1.0 if u.is_player else g.DF.rof) + .1
			t = minf(-q.fly, t - gap); q.at = t if together else k * gap
	var t0 := 1e18; for q in L: t0 = minf(t0, q.at - _lead(q.u, q.i, at(q.T)))
	var end := 0.0; var names := {}
	for q in L: q.at += g.match_t + LEAD - t0; end = maxf(end, q.at + q.fly); names[q.T] = 1; jobs.append({u = q.u, i = q.i, T = q.T.duplicate(), at = q.at})
	jobs.sort_custom(func(a, b): return a.at < b.at); for u in by: _hold(u)
	for i in range(targets.size() - 1, -1, -1): targets[i].n -= S.got[i]
	targets = targets.filter(func(T): return T.n > 0); g.hud.msg("%d missiles at %d target%s, %s in about %s" % [L.size(), names.size(), "" if names.size() == 1 else "s", "all arrive" if together else "the last one arrives", _time(end - g.match_t)]); return L.size()
func _time(s: float) -> String: return "%d s" % ceili(s) if s < 100 else "%d min %02d s" % [int(s) / 60, int(s) % 60]
func cancel() -> int: # what is not in the air yet stays on board
	if g.hq.ask("plan_stop"): return 0
	var n := jobs.size(); jobs = []; for u in held.keys(): _free(u)
	return n
func _hold(u: Ent) -> void: # vehicles and soldiers stand still until they have fired
	if not u.dom in ["ground", "jet"] or u.is_player or held.has(u): return
	if u.dom == "jet": g.ops.recall(u); u.lk = 0; u.lane.erase("P")
	var h: Dictionary = g.tr.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); h.done = g.match_t; held[u] = [h, u.ord]; u.ord = h; u.rtb = false; u.tgt = null; g.pick_goal(u)
func _free(u: Ent) -> void:
	var h: Array = held[u]; held.erase(u); if not u.alive or not is_same(u.ord, h[0]): return
	u.ord = h[1]; if u.ord.is_empty(): g.tr.rethink(u)
	else: g.pick_goal(u)
func order(u: Ent) -> Dictionary: return twin.order(u) if u.team != tm and twin != null else held[u][1] if held.has(u) and is_same(u.ord, held[u][0]) else u.ord # what it goes back to, for saved games
func job(u: Ent) -> Dictionary:
	if u.team != tm: return twin.job(u) if twin != null else {}
	for j in jobs: if j.u == u: return j
	return {}

# ---------------- firing ----------------
func lay(u: Ent) -> void: # a launcher points at its next target
	if u.team != tm: twin.lay(u); return
	var j := job(u); if j.is_empty() or j.at - g.match_t > RAISE: return
	var p := at(j.T); g.aim_at(u, p); if u.kin == "crz": g.crz.raise(u)
	if u.kin == "mlrs": u.up_t = 5.0; u.up_el = g.art.elev(u, u.w[j.i], p)
func step(_dt: float) -> void: # every step of the battle
	if jobs.is_empty() and held.is_empty(): return
	var rest := []; var now := {}
	for j in jobs:
		var u: Ent = j.u; if not u.alive or u.in_v != null: continue
		if held.has(u) and not is_same(u.ord, held[u][0]): continue # it got another order
		if j.at > g.match_t: rest.append(j); continue
		if (j.T.e != null and not j.T.e.alive) or g.match_t - j.at > (PATIENT if u.dom == "jet" else GIVE_UP): continue # already destroyed, or no way to fire
		if now.has(u) or not _shoot(j): rest.append(j)
		now[u] = 1
	jobs = rest; for u in held.keys(): if not jobs.any(func(j): return j.u == u): _free(u)
func _shoot(j: Dictionary) -> bool:
	var u: Ent = j.u; var e: Ent = j.T.e; var w: Dictionary = u.w[j.i]; var p := at(j.T); if u.out or not g.ready_w(u, j.i): return false
	var see: bool = e != null and sees(e); if u.kin == "mlrs": lay(u); if absf(u.speed) > 1.5: return false
	if w.lock != "" and u.dom == "ground" and not see: return false
	if u.dom == "jet":
		var to := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z); if not u.op.is_empty() or to.length() > w.rng * .97 or Vector3(u.fwd.x, 0, u.fwd.z).angle_to(to) > g.sto.cone(w): return false
	if e != null and see and e.unit and w.lock == "": p += e.vel * _fly(u, w, p)
	elif e == null: p += g.fx.rv(g.art.SURE) * Vector3(1, 0, 1)
	return g.fire(u, j.i, p, e if see and w.lock != "" else null)

# ---------------- saved games: the targets, not what already waits to be launched ----------------
func pack(idx: Dictionary) -> Array: return targets.map(func(T): return [-2 if T.e == null else g.bri.SAVED if T.e.type == "bridge" else idx.get(T.e, -1), T.x, T.z, T.n, T.w])
func unpack(L: Array, ents: Array) -> void:
	targets = []; for q in L: if q[0] != -1: targets.append({e = ents[q[0]] if q[0] >= 0 else g.bri.at(q[1], q[2], 1 - tm) if q[0] == g.bri.SAVED else null, x = q[1], z = q[2], n = q[3], w = q[4]})
