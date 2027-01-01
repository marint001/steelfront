extends RefCounted
# How good the AI commander of Red is (g.brn). Three things:
#   LEVEL     what the menu's Recruit, Regular and Veteran change about the commander. How well single soldiers aim is in DIFFS (game.gd), it is the same for both armies
#   playbook  the Veteran plays as the owner does: data/playbook.json, learned from his saved games by tools/learn_playbook.gd (npm run godot:learn): order of research,
#             mix of the army, defences at bases and flags, planes that all go for one base at a time
#   push      an attack in force: the units gather at one place and go for one flag together. A Veteran always does it, the others when they have lost nearly all their flags (FEW),
#             otherwise the few units that are left would arrive one by one
# Nothing of it runs for a side that a person commands, or outside Capture points except the levels.
const LEVEL := [ # pay: income; army: part of the unit limit; rest: seconds between two salvos of cruise missiles, most: missiles in one; calm: longer pauses between its strikes; fort: part of the income for defences
	{pay = .6, army = .7, rest = 150.0, most = 2, calm = 2.5, fort = .2},
	{pay = .85, army = .85, rest = 90.0, most = 4, calm = 1.5, fort = .25},
	{pay = 1.25, army = 1.0, rest = 40.0, most = 6, calm = 1.0, fort = .4}]
const PLAY := .65     # how much of the army mix comes from the playbook, the rest is the usual one
const EVERY := 4.0    # seconds between two looks
const NEAR := 1800.0  # metres around the gathering place, that counts as being there
const WAIT := 540.0; const LONG := 1500.0; const PACE := 7.0 # seconds: it gathers so long at most; an attack that did not succeed by LONG and a second for every PACE metres of the way is over
const FOOT := 9000.0  # soldiers do not walk further than that to an attack: they ride or go their own way
const RIDE := {inf = .05, hmv = .12, apc = .12, tank = .34} # the army of a side with hardly any flags: soldiers come in vehicles, the next flag is mostly 40 km away. Passengers count as units, so a few carriers are enough
const SHARE := .6     # part of the ground units that go along while the side still holds flags, the others guard
const LEAST := 5      # fewer do not attack; a small army needs a third of its units (least)
const LEFT := .34     # an attack with a smaller part of its units left is over, and the next one gathers
const BEGIN := 900.0  # a Veteran begins with it after so many seconds
const STAYS := ["crz", "kam", "fpv", "jam", "dradar", "snip", "scout", "mlrs", "spg"] # they help from behind
const FEW := 3        # with fewer flags a side puts everything into getting them back
const HERE := 10000.0; const THERE := 6.0 # metres: vehicles so close to a place count as being there; all of them are worth a way that is THERE * 9 km longer
const MARK := 720.0   # so long the planes of a Veteran go for the same base
var g; var t := 0.0; var book := {}; var push := [{}, {}]; var mark := [{}, {}] # push: {p: flag, from: {n, x, z}, go, until, n: how many began, men: {unit: true}}; mark: {s: base, until}
func setup(game) -> void:
	g = game; var s := FileAccess.get_file_as_string("res://data/playbook.json"); var d = JSON.parse_string(s) if s != "" else null; book = d if d is Dictionary else {}
func clear() -> void: push = [{}, {}]; mark = [{}, {}]; t = 0.0

# ---------------- levels ----------------
func ai(tm: int) -> bool: return tm == 1 and not g.demo and not g.hq.led(1) and not g.sand.on() # the commander the levels are about
func lev(tm: int) -> Dictionary: return LEVEL[g.S.diff] if ai(tm) else LEVEL[2]
func pay(tm: int) -> float: return LEVEL[g.S.diff].pay if ai(tm) else 1.0
func army(tm: int, n: int) -> int: return maxi(1, roundi(n * lev(tm).army)) if ai(tm) and n > 0 and g.S.mode in ["capture", "destroy"] else n # City defence has its own numbers
func calm(tm: int) -> float: return lev(tm).calm if ai(tm) else 1.0
func learned(tm: int) -> bool: return ai(tm) and int(g.S.diff) == 2 and not book.is_empty() and g.S.mode == "capture"

# ---------------- playbook ----------------
func mix(tm: int, ty: String) -> float: # the part of the army this type should be
	if RIDE.has(ty) and not g.demo and not g.hq.led(tm) and g.S.mode == "capture" and weak(tm): return RIDE[ty]
	var m: float = Map.meta.MIX[ty]; return m * (1 - PLAY) + float(book.mix.get(ty, 0.0)) * PLAY if learned(tm) else m
func study(tm: int) -> String: # the next project, "" when the playbook has none
	if not learned(tm): return ""
	var T = g.tech; var f: String = T.home(tm)
	for id in book.order:
		if not T.TREE.has(id) or T.foreign(id, f): continue
		var p: String = T.key(tm, id, f); if T.done[tm].has(p) or T.queue[tm].has(p): continue
		var need = Map.meta.NEED.get(id.left(-1)); if need != null and not g.st_alive(tm, need): continue
		var C: Array = T._chain(tm, p); if T.open(tm, C[0]): return C[0]
	return ""
func guard(tm: int, flag: bool, k: String) -> int: # how many defences of this group it wants at a flag or a base; -1: the usual number
	if not learned(tm): return -1
	var n := 0.0; var D: Dictionary = book.flag if flag else book.base
	for ty in D: if g.fort.items().has(ty) and g.fort.items()[ty].g == k: n += float(D[ty])
	return roundi(n)
func one_base(tm: int, s: Dictionary) -> float: # planes: how much closer the base seems that all of them go for
	if not learned(tm): return 1.0
	var M: Dictionary = mark[tm]
	if M.is_empty() or g.match_t > M.until or not g.fort.stands(M.s):
		var L: Array = g.sites[1 - tm].filter(func(q): return q.structs.any(func(e): return e.alive and not e.aux)); if L.is_empty(): return 1.0
		L.sort_custom(func(a, b): return _far(tm, a.x, a.z) < _far(tm, b.x, b.z)); M = {s = L[0] if randf() < .6 else L.pick_random(), until = g.match_t + MARK}; mark[tm] = M
	return .3 if is_same(M.s, s) else 1.0

# ---------------- attacks in force ----------------
func own(tm: int) -> Array: # where its ground units can gather
	return g.points.filter(func(p): return p.owner == tm and not p.isl) + g.sites[tm].filter(func(s): return s.structs.any(func(e): return e.alive and not e.aux))
func start(tm: int, ty: String) -> Dictionary: # a side that needs its flags back builds its vehicles where the attack gathers, {} when it cannot
	var P: Dictionary = push[tm]; if not P.has("from") or not weak(tm) or not pushes(tm): return {}
	for p in g.points: if p.n == P.from.n and p.owner == tm: return {kind = "flag", n = p.n, x = p.x, z = p.z}
	var need = Map.meta.NEED.get(ty)
	for s in g.sites[tm]: if s.n == P.from.n and s.structs.any(func(e): return e.alive and not e.aux and (need == null or e.type == need and g.rep.works(e) or g.kind(ty) == "inf")): return {kind = "site", n = s.n, x = s.x, z = s.z, site = s}
	return {}
func _far(tm: int, x: float, z: float) -> float:
	var b := 1e9; for q in own(tm): b = minf(b, Vector2(q.x - x, q.z - z).length())
	return b
func pushes(tm: int) -> bool:
	if g.demo or g.hq.led(tm) or g.S.mode != "capture" or g.sand.on(): return false
	return weak(tm) or learned(tm) and g.match_t > BEGIN
func weak(tm: int) -> bool: return g.tech.flags(tm) < FEW
func fit(u: Ent, tm: int) -> bool: return u.unit and u.alive and u.team == tm and u.dom == "ground" and u.in_v == null and not u.extra and not u.is_player and u.ord.is_empty() and not u.rtb and not u.kin in STAYS and not u.type in STAYS
func strength(tm: int, x: float, z: float) -> float: # what it knows about the enemy there
	var n := 0.0; var p := Map.local(x, z)
	for e in g.live: if e.team != tm and e.alive and e.pos.distance_squared_to(p) < 2.5e6 and (g.fog.known(e, tm) if not e.unit else g.spotted[tm].get(e, 0.0) >= g.match_t): n += 1.0 if e.unit or not e.type in ["rdn", "rds", "wtow", "dep", "jmst", "dpad", "lab", "hpad"] else .2
	return n
func _form(tm: int) -> void: # the next flag and where to gather: a short way, not too well defended, and most vehicles are there already
	var last: Dictionary = push[tm].get("p", {}); push[tm] = {}; var F := []
	for p in g.points: if p.owner != tm and not p.isl: F.append([p, strength(tm, p.x, p.z) * .25 + (3.0 if is_same(p, last) else 0.0) + randf() * 1.5])
	var V: Array = g.live.filter(func(u): return fit(u, tm) and u.kin != "inf").map(func(u): return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); var bs := 1e18; var P := {}; var b := {}
	for q in own(tm):
		var w := Vector2(q.x, q.z); var near := 0; for v in V: if v.distance_to(w) < HERE: near += 1
		var no := 0.0 if q.has("owner") or q.structs.any(func(e): return e.type == Map.meta.NEED.tank and e.alive and g.rep.works(e)) else THERE # no vehicles can be built there
		for f in F:
			var d := w.distance_to(Vector2(f[0].x, f[0].z)); var s: float = d / 9000 + f[1] - THERE * near / maxf(1, V.size()) + no; if d < 90000 and s < bs: bs = s; P = f[0]; b = q
	if not b.is_empty(): push[tm] = {p = P, from = {n = b.n, x = b.x, z = b.z}, go = false, until = g.match_t + WAIT, n = 0, men = {}}
func _join(tm: int) -> void: # who goes along: all of them, or those that are closest
	var P: Dictionary = push[tm]; var c := Map.local(P.from.x, P.from.z); var L: Array = g.live.filter(func(u): return fit(u, tm)); L.sort_custom(func(a, b): return a.pos.distance_squared_to(c) < b.pos.distance_squared_to(c))
	L = L.filter(func(u): return u.kin != "inf" or u.pos.distance_to(c) < FOOT)
	for u in L.slice(0, L.size() if weak(tm) else ceili(L.size() * SHARE)): if not P.men.has(u) and (weak(tm) or u.pos.distance_to(c) < 60000): P.men[u] = true; g.tr.rethink(u)
func least(tm: int) -> int: return clampi(ceili(g.cap(tm) / 3.0), 2, LEAST)
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = EVERY
	for tm in 2:
		if not pushes(tm): # on lines of their own, or `continue` belongs to the inner if
			if not push[tm].is_empty(): _end(tm)
			continue
		var P: Dictionary = push[tm]
		if P.is_empty() or P.p.owner == tm or not own(tm).any(func(q): return q.n == P.from.n) and not P.go: _end(tm); _form(tm); P = push[tm]; if P.is_empty(): continue
		for u in P.men.keys(): if not fit(u, tm): P.men.erase(u)
		if not P.go:
			_join(tm); var c := Map.local(P.from.x, P.from.z); var here: int = P.men.keys().filter(func(u): return Vector2(u.pos.x - c.x, u.pos.z - c.z).length() < NEAR).size(); var late: bool = g.match_t > P.until
			if here >= maxi(least(tm), ceili(P.men.size() * (.45 if late else .75))) or late and here >= maxi(2, least(tm) - 2): # the ones on the way follow
				P.go = true; _mount(P); P.n = P.men.size(); P.until = g.match_t + LONG + _long(P) / PACE; for u in P.men: g.tr.rethink(u)
			elif late: _end(tm); _form(tm) # perhaps another place is closer to the vehicles by now
		else:
			_follow(tm, P)
			if P.men.size() < maxi(1, ceili(P.n * LEFT)) or g.match_t > P.until: _end(tm); _form(tm)
func _follow(tm: int, P: Dictionary) -> void: # new units do not wait for the end of an attack that is under way: enough of them follow as the next wave
	if not weak(tm): return
	var c := Map.local(P.from.x, P.from.z); var L: Array = g.live.filter(func(u): return fit(u, tm) and not P.men.has(u) and u.pos.distance_to(c) < FOOT)
	if L.filter(func(u): return u.kin != "inf").size() < least(tm): return
	var W := {men = {}, p = P.p, from = P.from}; for u in L: W.men[u] = true
	_mount(W); for u in W.men: P.men[u] = true; g.tr.rethink(u)
	P.n = P.men.size(); P.until = g.match_t + LONG + _long(P) / PACE
func _long(P: Dictionary) -> float: return Vector2(P.p.x - P.from.x, P.p.z - P.from.z).length()
func _mount(P: Dictionary) -> void: # the soldiers get on; who finds no seat stays behind when it is far
	var V: Array = P.men.keys().filter(func(v): return g.tr.seats(v) > v.cargo.size())
	for u in P.men.keys():
		if u.kin != "inf": continue
		for v in V: if g.tr.seats(v) > v.cargo.size() and v.pos.distance_to(u.pos) < 900 and g.tr.board(u, v): break
		if u.in_v != null or _long(P) > FOOT: P.men.erase(u)
func _end(tm: int) -> void:
	var M: Array = push[tm].get("men", {}).keys(); push[tm] = {p = push[tm].p} if push[tm].has("p") else {}
	for u in M: if u.alive: g.tr.rethink(u)
	if not push[tm].is_empty() and not pushes(tm): push[tm] = {}
func leads(u: Ent) -> bool: # sets where this unit goes; false when it is not part of an attack
	var P: Dictionary = push[u.team]; if not P.has("men") or not P.men.has(u): return false
	u.goal_p = P.p if P.go else {}; var r := 30.0 if P.go else 260.0; var q: Vector3 = g.ppos(P.p) if P.go else Map.local(P.from.x, P.from.z); u.gt = 120.0
	var here := Vector2(u.goal.x - q.x, u.goal.z - q.z).length() < 420 if u.goal != Vector3.INF and not P.go else false; if here: return true # it stays where it stands
	u.goal = g.col.open(q + Vector3(randf_range(-r, r), 0, randf_range(-r, r)), 4.0) if not P.go else q + Vector3(randf_range(-r, r), 0, randf_range(-r, r)); return true
func ahead(tm: int, p: Vector3) -> float: # cruise missiles and guns prepare the attack: how much more a target near that flag is worth
	var P: Dictionary = push[tm]; return 3.0 if P.has("men") and Vector2(g.ppos(P.p).x - p.x, g.ppos(P.p).z - p.z).length() < 3000 else 1.0
