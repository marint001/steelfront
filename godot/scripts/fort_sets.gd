extends RefCounted
# Ready-made sets of base defences (g.fort.sets): one click in the defences window (fort_view.gd) orders a whole group for a base, flag or bridge.
# Everything ordered goes on a waiting list. A place is found for each of them, in a formation that faces the enemy: guns against vehicles in front, guns against
# aircraft at the sides, the watchtower next to the flag, mortars behind it, radars and missiles at the back. What the side can pay is built at once, the rest in
# the order of the list as soon as there is supply. forts.gd does the building, with the same prices, limits and rules as for a single defence.
# Each entry of a set names the types that will do, the best one first: the first that is researched is taken. What stands there already is not built twice.
const SETS := {
	quick = {n = "Quick guard", info = "Cheap: machine guns, anti-tank guns, anti-aircraft guns, a light spy drone, a watchtower and a supply depot",
		flag = [["mgp"], ["atgun", "atgm"], ["aaa", "ciws"], ["dpad"], ["wtow"], ["mgp"], ["atgun", "atgm"], ["dep"]],
		base = [["mgp"], ["atgun", "atgm"], ["aaa", "ciws"], ["dpad"], ["wtow"], ["mgp"], ["atgun", "atgm"], ["aaa", "ciws"], ["mgp"], ["rds"], ["dep"]]},
	strong = {n = "Strong guard", info = "Expensive: radar, air defence missiles, guns against missiles, anti-tank missiles, a mortar and a watchtower",
		flag = [["rdn", "rdo"], ["ciws", "aaa"], ["atgm", "atgun"], ["pd", "msl"], ["wtow"], ["mort"], ["atgm", "atgun"], ["sam", "msl"], ["ciws", "aaa"], ["mgp"], ["rds"]],
		base = [["rdn", "rdo"], ["ciws", "aaa"], ["atgm", "atgun"], ["pd", "msl"], ["wtow"], ["mort"], ["atgm", "atgun"], ["sam", "msl"], ["ciws", "aaa"], ["mgp"], ["pd", "msl"], ["atgm", "atgun"], ["mort"], ["ciws", "aaa"], ["sam", "msl"], ["rds"], ["mgp"]]},
	all = {n = "Everything", info = "As many as the place takes of every type you have researched, the old ones too, as a reserve. It fills up slowly: other orders and new units come first"}} # no list: see _all
const NOT := ["lab", "strip", "mine", "fact"] # not part of "Everything"
const SPARE := 60.0 # supply that "Everything" always leaves for other things (times tech.k())
const ROLE := {mgp = "front", atgun = "front", atgm = "front", aaa = "side", ciws = "side", rds = "side", wtow = "mid", mort = "rear"} # the others stand at the back
const LAY := {front = [130.0, [0, -50, 50, -95, 95, -20, 20]], side = [90.0, [-75, 75, 180, -130, 130, 30]], mid = [45.0, [160]], rear = [120.0, [160, -160]], back = [210.0, [180, -140, 140, -112, 112]]} # metres from the flag, degrees from the direction of the enemy
const EYE := 1.4; const FAN := [0, 15, -15, 30, -30, 50, -50]; const FAR := [120.0, 250.0, 500.0, 1000.0] # looking for a good view: height of a barrel, degrees from the enemy, metres
const LOOKS := 12; const GOOD := .9; const POOR := .4 # places compared for a gun against vehicles; so good is good enough; below this the player is told
var g; var wait := []; var each := ["", ""]; var own := {}; var t := 0.0 # wait: ordered, not begun: {t: side, ty, f: country, n: place, post: is it a flag, x, z (INF: no place yet), low: ordered with "Everything", tries, and while a gun looks for a good view: look, p, best, bv}; each: the set for every flag a side takes; own: who held the flags a second ago
func clear() -> void: wait = []; each = ["", ""]; own = {}; t = 0.0
func place(tm: int, n: String, post: bool) -> Dictionary: # {} when the side does not hold it (any more)
	if not post:
		for S in g.sites[tm]: if S.n == n and g.fort.stands(S): return S
		return {}
	for P in g.points: if P.n == n and P.owner == tm: return g.fort.post(tm, P)
	for P in g.bri.held(tm): if P.n == n: return g.fort.post(tm, P)
	return {}
func waits(tm: int, S := {}) -> Array: return wait.filter(func(q): return q.t == tm and (S.is_empty() or (q.n == S.n and q.post == S.has("post"))))
func bill(tm: int, key: String, S: Dictionary) -> Dictionary: # what one click would order here: {L: types, cost, no: types that must be researched first}
	var F = g.fort; var L := []; var no := []; var cost := 0; var spare := {}; var n := {}; var W := waits(tm, S)
	if S.has("post") and not F.site_at(tm, "mgp", S.x, S.z).has("post"): return {L = [], cost = 0, no = [], base = F.site_at(tm, "mgp", S.x, S.z).get("n", "")} # so close to a base that defences here belong to the base
	if key == "all": return _all(S, W, tm)
	for w in SETS[key]["flag" if S.has("post") else "base"]:
		var ty := ""
		for q in w: if F.listed(q) and F.fits(q, S) and F.maker(tm, q) != "": ty = q; break
		if ty == "":
			if not no.has(w[0]): no.append(w[0])
			continue
		if not n.has(ty): n[ty] = F.count(S, ty) + W.filter(func(q): return q.ty == ty).size(); spare[ty] = n[ty]
		if spare[ty] > 0: spare[ty] -= 1; continue # one stands there or is on its way
		if n[ty] >= F.cap(S, ty): continue
		n[ty] += 1; L.append(ty); cost += F.price(ty)
	return {L = L, cost = cost, no = no}
func _all(S: Dictionary, W: Array, tm: int) -> Dictionary: # one of each type first, then the second of each ... up to its limit
	var F = g.fort; var L := []; var no := []; var cost := 0; var left := {}
	for ty in F.items():
		if ty in NOT or not F.listed(ty) or not F.fits(ty, S): continue
		if F.maker(tm, ty) == "": no.append(ty); continue
		var most: int = F.cap(S, ty); if most == F.FREE: most = int(F.items()[ty].cap[0]) # City defence knows no limit
		var n: int = most - F.count(S, ty) - W.filter(func(q): return q.ty == ty).size(); if n > 0: left[ty] = n
	while not left.is_empty():
		for ty in left.keys():
			L.append(ty); cost += F.price(ty); left[ty] -= 1; if left[ty] <= 0: left.erase(ty)
	return {L = L, cost = cost, no = no}
func add(tm: int, key: String, S: Dictionary) -> int: # orders a set, returns how many defences; -1: sent to the other PC
	if not SETS.has(key) or S.is_empty() or not g.fort.on(): return 0
	if tm == g.me and g.hq.ask("fort_set", [key, S.n, S.has("post")]): return -1
	var L: Array = bill(tm, key, S).L
	for ty in L: wait.append(_row([tm, ty, g.fort.maker(tm, ty, g.fac(tm)), S.n, S.has("post"), INF, INF, key == "all"], tm))
	return L.size()
func stop(tm: int, S := {}) -> void: # S: only there, {}: everywhere. What is being built goes on
	if tm == g.me and g.hq.ask("fort_set_stop", [S.get("n", ""), S.has("post")]): return
	var W := waits(tm, S); wait = wait.filter(func(q): return not W.any(func(o): return is_same(o, q)))
func every(tm: int, key: String) -> void: # from now on for each flag this side takes, "" for none
	if tm == g.me: g.hq.ask("fort_each", [key])
	each[tm] = key if SETS.has(key) else ""

# ---------------- where ----------------
func _role(ty: String) -> String: return ROLE.get(ty, "back")
func _clash(q: Dictionary, p: Vector2) -> bool: # too close to something else on the list
	var R: Dictionary = g.FAC.us.sdef
	return wait.any(func(o): return not is_same(o, q) and o.x != INF and Vector2(o.x, o.z).distance_to(p) < R[o.ty].r + R[q.ty].r + g.fort.GAP)
func _size(S: Dictionary) -> float: # a base is much wider than a flag: how much further out everything stands
	if S.has("post"): return 1.0
	var far := 0.0
	for e in S.structs: if e.alive and not e.aux: far = maxf(far, Vector2(e.pos.x + Map.ox - S.x, e.pos.z + Map.oz - S.z).length())
	return clampf((far + 80) / 130, 1, 8)
func spot(q: Dictionary, S: Dictionary) -> Vector2: # its place in the formation, or as close to it as the ground allows
	var F = g.fort; var role := _role(q.ty); var A: Array = LAY[role][1]; var most: float = (F.area(S.post) if S.has("post") else F.REACH) - 8
	var i0: int = F.built(S).filter(func(e): return _role(e.type) == role).size() + F.jobs.filter(func(j): return j.old == null and is_same(j.S, S) and _role(j.ty) == role).size() + waits(q.t, S).filter(func(o): return o.x != INF and _role(o.ty) == role).size()
	var front: float = g._face(q.t, Map.local(S.x, S.z)); var far: float = LAY[role][0] * _size(S) * (1 + .3 * floorf(float(i0) / A.size()))
	for i in 70:
		var loose := minf((i + q.look * 4) / 30.0, 1.0); var a := front + deg_to_rad(A[i0 % A.size()]) + randf_range(-1, 1) * (.05 + loose * .9); var r := clampf(far * (1 + randf_range(-.5, .6) * loose), 26, most)
		var p := Vector2(S.x + sin(a) * r, S.z + cos(a) * r)
		if not _clash(q, p) and _good(q, S, p): return p
	for i in 3:
		var p: Vector2 = F.spot(q.t, q.ty, S, q.f)
		if p == Vector2.INF: break
		if not _clash(q, p): return p
	return Vector2.INF
func view(tm: int, p: Vector2, over := false) -> float: # over: a missile post, it shoots over houses (_above in game.gd), only those right in front count; how much a gun here can hit towards the enemy, 0 to 1: hills, houses, trees and walls stop its shells, its own base buildings do not (collide.gd)
	var a := Map.local(p.x, p.y, Map.height(p.x, p.y) + EYE); var front: float = g._face(tm, a); var n := 0
	for o in FAN:
		var dir := front + deg_to_rad(o)
		for d in FAR:
			var x: float = p.x + sin(dir) * d; var z: float = p.y + cos(dir) * d
			if not _free(tm, a, Map.local(x, z, maxf(0, Map.height(x, z)) + EYE), over): break
			n += 1
	return float(n) / (FAN.size() * FAR.size())
func _free(tm: int, a: Vector3, b: Vector3, over: bool) -> bool: # would a shell get there?
	var shell := {owner = null, team = tm, base = true, w = {k = "shell"}}; var L := a.distance_to(b); var k := ceili(L / 40); var was := a.lerp(b, 6 / L) # trees closer than that are cleared away
	for i in range(1, k + 1):
		var c := a.lerp(b, float(i) / k); var h := Map.gh(c)
		if (i < k and h > c.y - .2) or ((i == 1 or not over) and g.col.shot(shell, was, c, h) != Vector3.INF): return false
		was = c
	return true
func _houses(p: Vector2) -> bool: # are the houses in reach of its view worked out? Asks for them, other threads do it
	var all := true; var R: float = FAR[-1]; var T: float = g.col.T
	for i in range(floori((p.x - R) / T), floori((p.x + R) / T) + 1): for j in range(floori((p.y - R) / T), floori((p.y + R) / T) + 1): if g.col.ask(Vector2i(i, j)) == null: all = false
	return all
func _look(q: Dictionary, S: Dictionary) -> bool: # guns against vehicles compare places, one per step. True when q.p is the place, INF for none
	if q.p == Vector2.INF: q.p = spot(q, S)
	if q.p != Vector2.INF:
		if not _houses(q.p): return false
		var v := view(q.t, q.p, q.ty == "atgm"); if v > q.bv: q.bv = v; q.best = q.p
	q.look += 1; q.p = Vector2.INF
	if q.look < LOOKS and q.bv < GOOD: return false
	q.p = q.best; return true
func _good(q: Dictionary, S: Dictionary, p: Vector2) -> bool:
	var F = g.fort; if F.why(q.t, q.ty, p.x, p.y, false, q.f) != "": return false
	var s: Dictionary = F.site_at(q.t, q.ty, p.x, p.y); return s.n == S.n and s.has("post") == S.has("post") and F.why(q.t, q.ty, p.x, p.y, true, q.f) == "" # the last look waits for the houses, so only good places get it

# ---------------- building ----------------
func _drop(q: Dictionary, no_room := false) -> void:
	for i in wait.size(): if is_same(wait[i], q): wait.remove_at(i); break
	if no_room and (q.t == 0 or g.hq.two): g.hq.feed(q.t, "%s: no room for %s" % [q.n, g.FAC[q.f].sdef[q.ty].n])
func _begin(q: Dictionary) -> void: # it can be paid
	var F = g.fort; var S := place(q.t, q.n, q.post)
	if S.is_empty() or F.full_of(S, q.ty): _drop(q); return
	if F.hold(q.t, S, q.ty) > 0: return # one was just destroyed there
	if F.start(q.t, q.ty, q.x, q.z, null, q.f): _drop(q); return
	q.x = INF; q.z = INF; q.look = 0; q.p = Vector2.INF; q.best = Vector2.INF; q.bv = -1.0; q.tries += 1 # something else stands there now
	if q.tries > 2: _drop(q, true)
func update(dt: float) -> void: # called by forts.gd every step
	if not g.bri.sure: return # after loading: else what waits at a bridge would be dropped
	for q in wait:
		if q.x != INF: continue
		var S := place(q.t, q.n, q.post) # one place per step, looking for them takes a moment
		if S.is_empty(): _drop(q); break
		if g.fort.hold(q.t, S, q.ty) > 0: continue
		if _role(q.ty) != "front": q.p = spot(q, S)
		elif not _look(q, S): break # goes on in the next step
		var p: Vector2 = q.p
		if p == Vector2.INF: _drop(q, true); break
		if _role(q.ty) == "front" and q.bv < POOR and (q.t == 0 or g.hq.two): g.hq.feed(q.t, "%s: houses, trees or hills in front of the %s, no better place found" % [q.n, g.FAC[q.f].sdef[q.ty].n])
		q.x = p.x; q.z = p.y
		if g.sup[q.t] >= g.fort.price(q.ty) and not q.low: _begin(q) # the first time everything that can be paid is built, also when something dearer waits
		break
	t += dt; if t < 1: return
	t = 0.0; _flags(); wait = wait.filter(func(q): return not place(q.t, q.n, q.post).is_empty())
	for tm in 2: # after that in the order of the list, so that the dear ones get their turn
		var k: Dictionary = _first(tm); if k.is_empty(): continue
		if g.sup[tm] >= g.fort.price(k.ty) + (SPARE * g.tech.k() if k.low else 0.0): _begin(k)
func _first(tm: int) -> Dictionary: # whose turn it is; "Everything" comes after all other orders
	var b := {}
	for q in wait:
		if q.t != tm or q.x == INF or g.fort.hold(tm, place(tm, q.n, q.post), q.ty) > 0: continue
		if not q.low: return q
		if b.is_empty(): b = q
	return b
func _flags() -> void: # a flag was taken
	for P in g.points:
		var was: int = own.get(P.n, P.owner); own[P.n] = P.owner
		if was == P.owner or P.owner < 0 or each[P.owner] == "": continue
		var S: Dictionary = g.fort.post(P.owner, P); var B := bill(P.owner, each[P.owner], S)
		if add(P.owner, each[P.owner], S) > 0: g.hq.feed(P.owner, "%s: %s ordered, %d supply" % [P.n, SETS[each[P.owner]].n, B.cost])

# ---------------- saving, the other PC ----------------
func rows(L: Array) -> Array: return L.map(func(q): return [q.t, q.ty, q.f, q.n, q.post, q.x, q.z, q.low])
func _row(q: Array, tm: int) -> Dictionary: return {t = tm, ty = q[1], f = q[2], n = q[3], post = q[4], x = q[5], z = q[6], low = q.size() > 7 and q[7], tries = 0, look = 0, p = Vector2.INF, best = Vector2.INF, bv = -1.0}
func pack() -> Dictionary: return {wait = rows(wait), each = each.duplicate()}
func unpack(d: Dictionary) -> void: wait = d.get("wait", []).map(func(q): return _row(q, q[0])); each = d.get("each", ["", ""]).duplicate(); own = {}
func tell(tm: int) -> Array: return [each[tm], rows(waits(tm))]
func told(v: Array) -> void: each[0] = v[0]; wait = v[1].map(func(q): return _row(q, 0))
