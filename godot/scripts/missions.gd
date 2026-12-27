extends RefCounted
# Strikes the commander orders with two clicks: artillery fires a salvo at a place or at a spotted enemy, aircraft attack it. The guns fire from where they
# stand and then go back to what they did before. Nothing here tells the player about an enemy that Blue has not spotted.
const TIME := 100.0    # seconds after which a gun gives up, for example a tank that has to defend itself
const LOAD := 20.0     # a weapon that is loaded within this time still takes part
const ROUNDS := {spg = 6, tank = 4, ship = 10} # shells of one salvo; launchers fire what they have loaded
const BAD := Color(1, .69, .66)
var g; var jobs := {}  # unit: {x, z, tgt, seen, i (weapon), n (rounds left), t, wait, shots, hold (its order while it fires), prev (its order before)}
func clear() -> void: jobs = {}

# ---------------- artillery ----------------
func far(u: Ent) -> float: # the longest reach, 0 for a unit that is no artillery
	var r := 0.0; for i in u.w.size(): if not u.w[i].base and not u.w[i].smart: r = maxf(r, g.art.gun(u, i).get("rng", 0.0))
	return r
func spare(u: Ent) -> bool: return not jobs.has(u) and (u.ord.is_empty() or u.ord.esc != null or (u.ord.tgt == null and u.ord.done >= 0 and not u.ord.ret))
func guns(sel: Array) -> Array: # the selected ones, or without a selection every free howitzer, rocket launcher and ship
	if not sel.is_empty(): return sel.filter(func(u): return g.cmd.selectable(u) and far(u) > 0)
	return g.live.filter(func(u): return g.cmd.selectable(u) and u.type != "tank" and u.kin != "crz" and far(u) > 0 and spare(u))
func weapon(u: Ent, d: float) -> int: # the smallest weapon that reaches, -1 out of range, -2 still loading
	var b := -1; var br := 1e18; var late := false
	for i in u.w.size():
		var w: Dictionary = g.art.gun(u, i); if w.is_empty() or u.w[i].base or w.smart or d > w.rng * .98 or d < w.near: continue
		if u.rel[i] > LOAD: late = true; continue
		if w.rng < br: br = w.rng; b = i
	return b if b >= 0 else -2 if late else -1
func place(at: Vector2) -> Vector3: var p: Vector3 = Map.local(at.x, at.y); p.y = maxf(0, Map.ghw(p)); return p
func dist(u: Ent, p: Vector3) -> float: return Vector2(p.x - u.pos.x, p.z - u.pos.z).length()
func in_range(at: Vector2, L: Array) -> int: # how many of these could fire there now
	var p := place(at); return L.filter(func(u): return dist(u, p) >= g.art.NEAR and weapon(u, dist(u, p)) >= 0).size()
func none(sel: Array) -> String: # why there is nobody to ask, "" when there is
	if not guns(sel).is_empty(): return ""
	if not sel.is_empty(): return "The selected units are no artillery. Click empty ground first, then all guns answer"
	return "All your artillery is busy" if g.live.any(func(u): return g.cmd.selectable(u) and u.type != "tank" and u.kin != "crz" and far(u) > 0) else g.opt.t("You have no artillery. Deploy some with {I}")
func artillery(at: Vector2, t: Ent, sel: Array) -> int: # t: an enemy the player sees, or null for the place itself
	for u in jobs.keys(): if not u.alive or u.in_v != null: jobs.erase(u)
	var no := none(sel); if no != "": g.hud.msg(no, BAD); return 0
	var p := place(at); var n := 0; var near: Ent = null; var nd := 1e18; var late := 0; var close := 0; var first := 1e9
	for u in guns(sel):
		var d := dist(u, p); if d < g.art.NEAR: close += 1; continue
		var i := weapon(u, d)
		if i == -2: late += 1; continue
		if i < 0:
			if d < nd: nd = d; near = u
			continue
		_begin(u, i, at, t); n += 1; first = minf(first, secs(u, i, p, t))
	if n > 0: g.hud.msg("%d unit%s%s, first hit in about %d s" % [n, " fires" if n == 1 else "s fire", " at " + t.d.n if t != null else "", ceili(first)])
	elif late > 0: g.hud.msg("Your artillery is reloading, try again soon", BAD)
	elif near != null: g.hud.msg("None in range. Nearest: %s, %s away, reaches %s" % [near.d.n, g.hud.km(nd), g.hud.km(far(near))], BAD)
	else: g.hud.msg("Too close for artillery, at least %s" % g.hud.km(g.art.NEAR), BAD)
	return n
func secs(u: Ent, i: int, p: Vector3, t: Ent = null) -> float: # until the first round lands
	var w: Dictionary = g.art.gun(u, i); if g.vol.fits(u, w) and g.vol.still(t): var n: int = g.vol.most(u, w, p); if n > 1: return 3.0 + g.vol.wait(u, w, p, n)
	return 3.0 + maxf(0, u.rel[i]) + _flight(u, w, p) + (3.0 if w.ballistic else 0.0)
func _flight(u: Ent, w: Dictionary, p: Vector3) -> float:
	if w.ballistic: return g.art.solve(w, u.center(), p).t
	if w.k == "missile": return dist(u, p) / w.spd + 5
	return dist(u, p) / maxf(1, w.spd * cos(g.ballistic(u.center(), p, w.spd, w.g)[1]))
func _begin(u: Ent, i: int, at: Vector2, t: Ent) -> void:
	var old: Dictionary = jobs.get(u, {}); var prev: Dictionary = old.prev if not old.is_empty() and is_same(u.ord, old.hold) else u.ord; var w: Dictionary = g.art.gun(u, i)
	var j := {x = at.x, z = at.y, tgt = t, seen = g.match_t, i = i, n = ROUNDS.get(u.type, 6) if w.k == "shell" else int(w.mag) if u.ammo[i] <= 0 else u.ammo[i], t = TIME, wait = randf_range(1.0, 2.5), shots = 0, hold = {}, prev = prev}; jobs[u] = j
	if u.dom != "ground": return # ships fire while they sail
	j.hold = g.tr.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); j.hold.done = g.match_t; u.ord = j.hold; u.rtb = false; u.tgt = null; u.far = null; g.pick_goal(u)
func order(u: Ent) -> Dictionary: # what it goes back to; this is what a saved game keeps
	return jobs[u].prev if jobs.has(u) and is_same(u.ord, jobs[u].hold) else u.ord
func sees(u: Ent, t: Ent) -> bool: return t.team != u.team and t.alive and g.fog.known(t, u.team) # does its side know where it is?
func quiet(u: Ent) -> bool: return jobs.has(u) and u.dom == "ground" and u.type != "tank" # it looks for no other target meanwhile
func over(u: Ent) -> void:
	var j: Dictionary = jobs[u]; jobs.erase(u); if u.dom != "ground": return
	if not is_same(u.ord, j.hold): # it got another order, or drives home damaged
		if u.ord.get("prev") != null and is_same(u.ord.prev, j.hold): u.ord.prev = j.prev
		return
	u.ord = j.prev
	if u.ord.is_empty(): g.tr.rethink(u)
	else: g.pick_goal(u)
func step(u: Ent, dt: float) -> void: # every step, after the unit has moved
	var j: Dictionary = jobs[u]; var w: Dictionary = g.art.gun(u, j.i); j.t -= dt; j.wait -= dt
	if u.dom == "ground" and not is_same(u.ord, j.hold): over(u); return
	if j.n <= 0 or j.t <= 0: over(u); return
	j.hold.done = g.match_t; var p := place(Vector2(j.x, j.z)); var t: Ent = j.tgt
	if t != null:
		if not t.alive and g.match_t - j.seen < 3: over(u); return # Blue saw it burn
		if sees(u, t): j.seen = g.match_t; j.x = t.pos.x + Map.ox; j.z = t.pos.z + Map.oz; p = t.center() + (t.vel * _flight(u, w, t.center()) if t.unit else Vector3.ZERO)
	if u.type == "tank":
		u.far = null; if u.tgt != null and u.tgt.alive and u.los: return # it has an enemy in front of it
	if u.dom == "ground": g.aim_at(u, p)
	if w.crz: g.crz.raise(u)
	if w.ballistic: u.up_el = g.art.elev(u, w, p); u.up_t = 5.0
	elif w.k == "shell" and u.dom == "ground": u.aim_pitch = g.ballistic(u.center(), p, w.spd, w.g)[1]
	if j.wait > 0 or (u.dom == "ground" and absf(u.speed) > 1) or not g.ready_w(u, j.i): return
	var sm: int = g.ext.slot(u) if t != null and g.ext.good(u, t) else -1 # guided shells first, when it has some and the enemy is worth them
	if sm >= 0:
		if g.fire(u, sm, t.center(), t): j.n -= 1; j.shots += 1
		return
	var ac: float = g.spt.aid(u, p, t if t != null and sees(u, t) else null) if w.k == "shell" or w.scatter > 0 else 1.0
	var e := 0.0 # the first shells are the least exact ones, then the crew corrects
	if w.k == "shell": e = minf(dist(u, p), 6000) * g.DF.spread * .8 * maxf(.25, 1.0 / (1 + .4 * j.shots)) * ac
	elif g.art.exact(w): e = g.art.SURE # guided: right on the place
	var tm: float = g.vol.next(u, w, p, t, j.n) # a modern howitzer: the first shells land together
	if g.fire(u, j.i, p + g.fx.rv(e) * Vector3(1, 0, 1), null, w if u.type == "tank" else {}, tm): j.n -= 1; j.shots += 1

# ---------------- aircraft ----------------
func planes(sel: Array, t: Ent) -> Array: # selected ones, or the nearest free ones; see support.gd
	var A: Array = sel.filter(func(u): return g.cmd.selectable(u) and u.cls == "air" and (g.fgt(u) or g.bmr(u) or u.type == "heli"))
	if not A.is_empty(): return A.filter(func(u): return g.sup_.armed(u, t) and not (u.dom == "jet" and u.op.get("st", "") in ["inb", "final", "in", "serve"]))
	return g.live.filter(func(u): return g.sup_.idle(u, t))
func air(at: Vector2, t: Ent, sel: Array) -> int:
	if g.city.closed(at): return 0
	var p := place(at); if t == null: t = g.sup_.target(p)
	var L := planes(sel, t); var mine := sel.any(func(u): return L.has(u))
	if L.is_empty(): g.hud.msg("The selected aircraft have no bombs or missiles left for this" if sel.any(func(u): return u.cls == "air") else "No free aircraft with weapons against ground targets", BAD); return 0
	L.sort_custom(func(a, b): return g.sup_.secs(a, p) < g.sup_.secs(b, p)); if not mine: L = L.slice(0, g.sup_.SEND)
	g.sup_.send(L, p, t); var s: float = g.sup_.secs(L[0], p)
	g.hud.msg("%d aircraft on the way, there in about %s · %s" % [L.size(), "%d s" % roundi(s) if s < 100 else "%d min" % ceili(s / 60), "target " + t.d.n if t != null else "no enemy seen yet"]); return L.size()
