extends RefCounted
# Building units takes time, and finished ones can wait in a reserve. Supply is paid when the work starts.
# A unit from the reserve is there at once: when one of the same type is lost it takes its place by itself, and a commander can deploy it by hand.
# Only what replaces and reinforces the army goes through here: the army at the start of a match, soldiers that come with a transport and the vehicle
# the player deploys in (paid with points) are there at once. Both sides play by the same rules.
const TIME := {inf = 10.0, hmv = 15.0, fpv = 15.0, apc = 20.0, aa = 25.0, jam = 25.0, dradar = 25.0, tank = 30.0, spg = 30.0, kam = 30.0, uav = 30.0, mlrs = 35.0, uh60 = 35.0, ch47 = 45.0, f22 = 65.0, f18 = 45.0, sr71 = 90.0, mc130 = 80.0, heli = 45.0, jet = 45.0, cas = 40.0, lfgt = 40.0, hfgt = 55.0, sbomb = 80.0, cargo = 60.0, uavl = 60.0, bomber = 75.0, ship = 80.0, awacs = 90.0, aew = 60.0, cv = 90.0, snip = 15.0, scout = 12.0, kamj = 40.0, crz = 45.0, dti = 45.0, d11a = 45.0, phl3 = 40.0, rm70 = 30.0, lcu = 40.0, rboat = 25.0, usv = 25.0}
const SHARE := .15     # the reserve holds this part of the unit limit, at least 2
var g
var jobs := [[], []]   # {ty, f, gen, kit, eye, atm, gsh, men, paid, left, hold (for the reserve), n, kind, x, z}: n is the place a commander chose, x and z where it is in world metres
var stock := [[], []]  # {ty, f, gen, kit, eye, atm, gsh, men, paid}; atm, gsh: anti-tank missile, guided shells (extras.gd); men: soldiers on board, -1 = the usual number (transport.gd)
var quick := false     # tests: everything is ready at once
func clear() -> void: jobs = [[], []]; stock = [[], []]

# ---------------- counting ----------------
func coming(t: int, ty := "") -> int: return jobs[t].filter(func(j): return not j.hold and (ty == "" or j.ty == ty)).size() # units that will join the army
func held(t: int, ty := "", f := "") -> int: return stock[t].filter(func(q): return (ty == "" or q.ty == ty) and (f == "" or q.f == f)).size()
func making(t: int, ty := "", f := "") -> int: return jobs[t].filter(func(j): return j.hold and (ty == "" or j.ty == ty) and (f == "" or j.f == f)).size() # for the reserve
func room(t: int) -> int: return maxi(2, roundi(g.tech.limit(t) * SHARE))
func full(t: int) -> bool: return held(t) + making(t) >= room(t)
func all(t: int, ty: String) -> int: return coming(t, ty) + held(t, ty) + making(t, ty)

# ---------------- ordering ----------------
func begin(t: int, ty: String, f: String, kit: String, eye: bool, at := {}, hold := false) -> bool: # at: {n, kind, x, z}; false when there is not enough supply
	var pr: int = g.tech.price(t, ty, f) if g.tr.use_supply() else 0
	if not g.tr.pay(t, ty, f): return false
	jobs[t].append({ty = ty, f = f, gen = maxi(0, g.tech.gen(t, ty, f)), kit = kit, eye = eye, atm = at.get("atm", false), gsh = at.get("gsh", false), men = at.get("men", -1), paid = pr, left = 0.0 if quick else TIME.get(ty, 30.0), hold = hold, n = at.get("n", ""), kind = at.get("kind", ""), x = at.get("x", 0.0), z = at.get("z", 0.0), why = at.get("why", "your order" if at.has("n") else "auto-reinforce"), ord = at.get("ord", {}), stk = at.get("stk", 0), wing = at.get("wing", 0)}); return true
func take(t: int, ty: String, f := "") -> Dictionary: # out of the reserve, the newest equipment first; {} when there is none
	var b := {}
	for q in stock[t]: if q.ty == ty and (f == "" or q.f == f) and (b.is_empty() or q.gen > b.gen): b = q
	if not b.is_empty(): for i in stock[t].size(): if is_same(stock[t][i], b): stock[t].remove_at(i); break
	return b
func send(t: int, q: Dictionary, at := {}) -> void: # a finished unit joins the army
	var j := q.duplicate(); j.merge({left = 0.0, hold = false, n = at.get("n", ""), kind = at.get("kind", ""), x = at.get("x", 0.0), z = at.get("z", 0.0), why = at.get("why", "auto-reinforce, from the reserve")}, true); jobs[t].append(j)
func cancel(t: int, ty: String, f: String) -> bool: # one less in the reserve: what is not finished first. The supply comes back
	if t == g.me and g.hq.ask("cancel", [ty, f]): return true
	var b := {}
	for j in jobs[t]: if j.hold and j.ty == ty and j.f == f and (b.is_empty() or j.left > b.left): b = j
	if not b.is_empty(): for i in jobs[t].size(): if is_same(jobs[t][i], b): jobs[t].remove_at(i); break
	if b.is_empty(): b = take(t, ty, f)
	if b.is_empty(): return false
	g.sup[t] = maxf(g.sup[t], minf(g.tech.storage() if g.tech.on() else 150.0, g.sup[t] + b.paid)); return true
func lost(e: Ent) -> void: # one of the army is gone: the reserve sends the same type
	if e.extra or g.demo or g.net.guest or not TIME.has(e.type) or (e.is_player and g.S.role == "fight"): return
	var q := take(e.team, e.type); if q.is_empty(): return
	send(e.team, q, {x = e.pos.x + Map.ox, z = e.pos.z + Map.oz, why = "replaces a loss, from the reserve"})
	if e.team == 0 or g.hq.two: g.hq.feed(e.team, "%s from the reserve replaces a lost one" % g.udef(e.team, q.ty, q.gen, q.f).n)
func keep(t: int) -> void: # the AI builds a reserve while its army is complete and supply is left over
	if not g.tr.use_supply() or g.tech.saving(t) or full(t) or (g.hq.led(t) and g.hq.auto(t) < 2): return
	var best := ""; var bd := 0.0
	for ty in g.ALL:
		if g.ops.most(t, ty) < 999 or not g.avail(t, ty, g.tech.maker(t, ty)): continue
		var d: float = Map.meta.MIX[ty] * room(t) - held(t, ty) - making(t, ty) + randf() * .8; if d > bd: bd = d; best = ty
	if best == "": return
	var f: String = g.tech.maker(t, best); if g.sup[t] < g.tech.price(t, best, f) * 2: return
	begin(t, best, f, g.ld.for_ai(t, best, f, maxi(0, g.tech.gen(t, best, f))), false, g.ext.mark(t, false), true)

# ---------------- every step ----------------
func update(dt: float) -> void:
	for t in 2:
		if jobs[t].is_empty(): continue
		var left := []; var now: Array = jobs[t]; jobs[t] = [] # squads and radars are paid while a unit starts
		for j in now:
			j.left -= dt
			if j.left > 0: left.append(j)
			elif j.hold: stock[t].append({ty = j.ty, f = j.f, gen = j.gen, kit = j.kit, eye = j.eye, atm = j.get("atm", false), gsh = j.get("gsh", false), men = j.get("men", -1), paid = j.paid}); _say(t, "%s is ready in the reserve" % g.udef(t, j.ty, j.gen, j.f).n)
			elif out(t, j) == null: j.left = 2.0; j.late = true; left.append(j) # no place for it now, asks again soon
		jobs[t] = left + jobs[t]
func _say(t: int, s: String) -> void: if g.hq.here(t): g.hq.feed(t, s)
func start_at(t: int, j: Dictionary) -> Dictionary: # where it joins: the place the commander chose, else the nearest one to that; the AI decides when it is ready
	if not g.hq.led(t) or (j.x == 0.0 and j.z == 0.0): return g.ai_place(t, j.ty)
	var b := {}; var bd := 1e18
	for s in g.hq.as_(t, g.cmd.starts.bind(j.ty)): var d: float = 0.0 if s.n == j.n and s.kind == j.kind else 1.0 + Vector2(s.x - j.x, s.z - j.z).length(); if d < bd: bd = d; b = s
	return b
func out(t: int, j: Dictionary) -> Ent: # it leaves the works; null when it cannot start anywhere now
	if not g.rep.supplies(t, j.ty, {}): return null
	var sp := start_at(t, j); if sp.is_empty(): return null
	var ai: bool = not g.hq.led(t) or j.n == ""; var r: Array = g.spawn_pos(j.ty, t, sp, ai)
	if r.is_empty(): return null
	var u: Ent = g.make_unit(j.ty, t, r[0], r[1], false, j.gen, j.f, j.kit); if u.dom == "jet": g.ops.start(u, r)
	if g.still: g.live.append(u) # otherwise it only counts from the next step on
	var few := ""
	if g.tr.seats(u) > 0: u.men = j.get("men", -1); g.tr.load_squad(u, g.tr.squad(u)); few = g.tr.lack if u.men >= 0 else ""
	if not g.demo and j.eye: g.eye_.fresh(u)
	if not g.demo: g.ext.give(u, j)
	if g.hq.led(t): g.hq.as_(t, g.ros.note.bind(u, j.get("why", "your order")))
	if j.get("stk", 0) > 0 and g.hq.led(t): g.hq.as_(t, func(): g.stk.join(u, j.stk, j.wing)) # it was built for a strike, see strike.gd
	var o: Dictionary = j.get("ord", {})
	if not o.is_empty():
		u.ord = g.tr.order_at(o.x, o.z); u.ord.keep = o.keep; u.ord.stay = o.stay; u.ord.pat = o.pat; if u.op.is_empty(): g.pick_goal(u)
	elif g.hq.led(t) and g.autonomy(t) > 0 and g.hq.set_(t, "rest") > 0: u.rest = g.match_t + g.hq.set_(t, "rest"); g.tr.rethink(u) # it waits here first, the commander may have plans for it
	if j.n != "": _say(t, "%s ready at %s" % [u.d.n, sp.get("n", "the front")])
	if few != "": _say(t, "%s: %s" % [u.d.n, few])
	return u

# ---------------- words and saving ----------------
func line() -> String: # what Blue is building, for the deploy page
	var by := {}
	for j in jobs[0]:
		var k: String = g.udef(0, j.ty, j.gen, j.f).n + (" (reserve)" if j.hold else ""); if not by.has(k): by[k] = [0, 1e9, false]
		by[k][0] += 1; by[k][1] = minf(by[k][1], j.left); by[k][2] = by[k][2] or j.has("late")
	if by.is_empty(): return "Nothing is being built"
	return "Building: " + " · ".join(by.keys().map(func(k): return "%s%s %s" % ["%d × " % by[k][0] if by[k][0] > 1 else "", k, "waits for a place" if by[k][2] else "%d s" % ceili(maxf(0, by[k][1]))]))
func pack() -> Dictionary: return {jobs = jobs.duplicate(true), stock = stock.duplicate(true)}
func unpack(d: Dictionary) -> void: if not d.is_empty(): jobs = d.jobs.duplicate(true); stock = d.stock.duplicate(true)
