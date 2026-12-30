extends RefCounted
# Base defences in a match with progression: bases start with only their buildings, everything else is researched, paid for with supply and placed on the map.
# What can be built is in src/js/detail_forts.js (`FORT.items`). A defence stands within REACH of a base, most of them also at a flag the side holds.
# Every type has a limit of its own at a base and at a flag (`cap`), there is no common one. In City defence Blue's air defences have none.
# Everything built here has `built` and `aux` set, so it never counts as a unit, an objective or a ticket loss. It stands in the `structs` of its base,
# Research centres ("lab") are built the same way, at a base; each one that works lets the side research one more project at a time, see tech.gd.
# or of a "post" when it stands at a flag; posts are not bases, so only code that goes through places() finds them.
const REACH := 2000.0; const POST := 350.0 # metres around a base, around a flag
const AIR := ["gun", "msl", "abm", "rad", "jam"] # the groups that are air defences
const GAP := 6.0; const STEEP := 1.8       # metres between two of them; how uneven the ground may be
const SHARE := .25                         # part of its income that a side spends on defences when it builds by itself
const SEE := {radar = 60000.0, rdo = 30000.0, rdn = 60000.0}; const BASIC := 25000.0 # how far radars find aircraft; BASIC: base radars before "rad2"
const PAVED := {air = [0, 1, 2, 3, 4, 5], port = [0, 2, 3, 4, 5]} # the parts of a base's footprint (BASE_FOOT in detail_bases.js) that stay clear
const WANT := {gun = 3, msl = 3, rad = 1, jam = 1, abm = 1, eye = 3, eco = 2, gnd = 3, ind = 2, wat = 1, dep = 0, spy = 0, crz = 1}; const NEW := {ciws = 1.5, pd = 1.4, sam = 1.5, rdn = 1.4, dpad = 2.4}
var g; var jobs := []; var posts := [{}, {}]; var fund := [0.0, 0.0]; var auto := [true, true]; var plan := [{}, {}]; var full := false; var no_lab := [0.0, 0.0]; var t := 0.0; var now := 0.0 # full: an old saved game, whose bases have all their defences
var sets = load("res://scripts/fort_sets.gd").new() # ready-made groups of defences and their waiting list
func setup(game) -> void: g = game; sets.g = game
func on() -> bool: return g.tech.on()
func bare() -> bool: return on() and not full # bases without defences
func clear() -> void:
	for j in jobs: _unmark(j)
	jobs = []; said = 0.0; posts = [{}, {}]; fund = [0.0, 0.0]; plan = [{}, {}]; no_lab = [0.0, 0.0]; auto = [g.S.role != "command", true]; t = 0.0; sets.clear()
func shift(d: Vector3) -> void: for j in jobs: if is_instance_valid(j.node): j.node.position -= d
func items() -> Dictionary: return Map.meta.FORT
func places(tm: int) -> Array: return g.sites[tm] + posts[tm].values()
func built(S: Dictionary) -> Array: return S.structs.filter(func(e): return e.built and e.alive)
const FREE := 9999 # City defence: as many air defences as you can pay for
func endless(S: Dictionary) -> bool: return g.city.on() and S.get("tm", 1) == 0
func listed(ty: String) -> bool: return g.city.on() or not items()[ty].has("make") # mines and factories only in City defence
func area(P: Dictionary) -> float: return g.city.TOWN if g.city.on() and not P.has("id") else POST # around a flag or a bridge
func fits(ty: String, S: Dictionary) -> bool: return not S.has("post") or items()[ty].has("flag") or (g.city.on() and not S.post.has("id") and ty != "lab" and (air(ty) or items()[ty].get("cap", [1, 1])[1] > 0)) # may it stand at this place? In City defence a city takes everything a base does, but no research centre
func air(ty: String) -> bool: return items()[ty].g in AIR
func used(S: Dictionary) -> int: return built(S).filter(func(e): return air(e.type)).size() + jobs.filter(func(j): return j.old == null and air(j.ty) and is_same(j.S, S)).size() # air defences, also those being built
func count(S: Dictionary, ty: String) -> int: return built(S).filter(func(e): return e.type == ty).size() + jobs.filter(func(j): return j.ty == ty and is_same(j.S, S)).size()
func cap(S: Dictionary, ty: String) -> int: return FREE if air(ty) and endless(S) else int(items()[ty].cap[1 if S.has("post") else 0]) # the most of this type there
func groups(S: Dictionary) -> Dictionary: # what stands there: air defences and the rest
	var r := {air = used(S), own = 0}; for e in built(S): if not air(e.type): r.own += 1
	return r
func aim(e: Ent) -> Dictionary: # what one of these buildings is shooting at now: {n: its name, p: where, d: metres}, {} for nothing
	if not e.alive or e.out: return {}
	var x = null
	if not e.sh.is_empty():
		for q in e.sh.guns: if q.tgt != null: x = q.tgt; break
		if x == null: for o in e.sh.air: if not o.gone and not o.dead: x = o.itgt if o.itgt != null else o.tgt; if x != null: break
	if x == null and e.tgt != null and e.tgt.alive and not e.w.is_empty() and g.ai_weapon(e, e.tgt, e.tgt.pos.distance_to(e.pos), e.los, false) >= 0: x = e.tgt
	if x is Dictionary: return {n = x.w.n, p = x.pos, d = x.pos.distance_to(e.pos)} if not x.gone and not x.dead else {}
	return {n = x.d.n, p = x.center(), d = x.pos.distance_to(e.pos)} if x != null and x.alive else {}
func full_of(S: Dictionary, ty: String) -> bool: return items()[ty].has("cap") and count(S, ty) >= cap(S, ty)
func stands(S: Dictionary) -> bool: return S.has("post") or S.structs.any(func(e): return e.alive and not e.aux)
func known(tm: int, ty: String, f := "") -> bool: var id: String = items()[ty].tech; return id == "" or g.tech.has(tm, id, f) # f: country, else the one the side has picked
func maker(tm: int, ty: String, f := "") -> String: # a country that has it: f if it does, else any; "" when none
	var L: Array = g.tech.countries(tm).filter(func(q): return known(tm, ty, q)); return f if L.has(f) else L.pick_random() if not L.is_empty() else ""
func price(ty: String, old: Ent = null) -> int:
	var k := clampf(g.tech.k(), .4, 1.5); return maxi(1, roundi((items()[ty].cost - (items()[old.type].cost * .5 if old != null else 0.0)) * k))
func worth(e: Ent) -> int: return int(price(e.type) * .5 * e.hp / e.d.hp) # what you get back for taking it down
func serves(e: Ent, u: Ent) -> bool: # does this building repair and load vehicles? The ones of a base, and supply depots
	return e.alive and not e.out and e.type != "radar" and e.type != "sam" and (not e.aux or (e.type == "dep" and u.dom in ["ground", "heli"]))
func depot(tm: int, u: Ent, r: float) -> bool: # is one that works close enough to it?
	for S in places(tm): for e in S.structs: if serves(e, u) and Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length() < r: return true
	return false
func labs(tm: int, all := false) -> int: # research centres that work; all: also damaged ones and building sites
	var n := 0
	for S in g.sites[tm]: for e in S.structs: if e.type == "lab" and e.alive and (all or not e.out): n += 1
	if all: n += jobs.filter(func(j): return j.t == tm and j.ty == "lab").size()
	return mini(n, items().lab.most)
const LABS := [6, 13] # a side that decides everything by itself builds its research centres after so many finished projects
func saves(tm: int) -> bool: # it is saving up for one
	if not auto[tm] or not g.tech.auto[tm] or not on() or t < 1: return false
	var n := labs(tm, true); return n < LABS.size() and g.tech.count(tm) >= LABS[n] and g.tech.done[tm].size() < g.tech.all(tm).size() - 2 and t > no_lab[tm]
func job_of(e: Ent):
	for j in jobs: if j.old == e: return j
	return null
func ups(tm: int, e: Ent) -> Array: return items().keys().filter(func(ty): return e.type in items()[ty].get("up", []) and maker(tm, ty) != "" and fits(ty, e.site) and not full_of(e.site, ty))

# ---------------- where ----------------
func post(tm: int, P: Dictionary) -> Dictionary: return posts[tm][P.n] if posts[tm].has(P.n) else {n = P.n, x = P.x, z = P.z, structs = [], post = P, tm = tm}
func site_at(tm: int, ty: String, x: float, z: float) -> Dictionary:
	var b := {}; var bd := REACH
	for S in g.sites[tm]: var d := Vector2(S.x - x, S.z - z).length(); if d < bd and stands(S): bd = d; b = S
	if b.is_empty() and (items()[ty].has("flag") or g.city.on()): for P in g.points: if P.owner == tm and Vector2(P.x - x, P.z - z).length() < area(P) and fits(ty, {post = P}): return post(tm, P)
	if not b.is_empty() or not items()[ty].has("flag"): return b
	var q := {}; bd = POST
	for P in g.bri.held(tm): var d := Vector2(P.x - x, P.z - z).length(); if d < bd: bd = d; q = P # the nearest bridge, there can be several
	return b if q.is_empty() else post(tm, q)
func why(tm: int, ty: String, x: float, z: float, sure := false, f := "") -> String: # what is wrong with this place, "" when nothing is. sure: wait until the houses there are known
	if not known(tm, ty, f): return "Research it first"
	var S := site_at(tm, ty, x, z)
	if S.is_empty(): return "Only within 2 km of a base or 1.2 km of a city" if g.city.on() and ty != "lab" else "Too far from your bases, flags and bridges" if items()[ty].has("flag") else "Only within 2 km of a base"
	if items()[ty].has("most"):
		if labs(tm, true) >= items()[ty].most: return "You have %d research centres already, the most there can be" % items()[ty].most
	elif full_of(S, ty): return "%s has %d of these already, the most there can be" % [S.n, cap(S, ty)]
	var r: float = g.FAC.us.sdef[ty].r; var h := Map.height(x, z); var lo := h; var hi := h
	for i in 8: var q := Map.height(x + cos(i * PI / 4) * r, z + sin(i * PI / 4) * r); lo = minf(lo, q); hi = maxf(hi, q)
	if lo < 1.0: return "Too close to the water"
	if hi - lo > STEEP: return "The ground is too steep"
	if not Map.in_bounds(Map.local(x, z)): return "Outside the battlefield"
	if Map.river(x, z) > Map.height(x, z) - .5: return "Not in the river"
	if Map.on_road(x, z, r + 3): return "Too close to a road"
	if S.has("post") and Vector2(S.x - x, S.z - z).length() < 22: return "Too close to the flag"
	var p := Map.local(x, z, h)
	for e in S.structs:
		if not e.alive: continue
		if PAVED.has(e.type):
			var q: Vector3 = g.rep.local(e, p)
			for i in PAVED[e.type]: var R: Array = g.foot[e.type][i]; if q.x > R[0] - r and q.x < R[2] + r and q.z > R[1] - r and q.z < R[3] + r: return "Keep the runway and the taxiways clear" if e.type == "air" else "Keep the quay clear"
		elif Vector2(e.pos.x - p.x, e.pos.z - p.z).length() < e.r + r + GAP: return "Too close to the %s" % e.d.n
	for j in jobs: if j.old == null and Vector2(j.x - x, j.z - z).length() < g.FAC.us.sdef[j.ty].r + r + GAP: return "Too close to another building site"
	if sure: for i in 4: g.col.tile(Vector2i(floori((x + (i & 1) * r * 2 - r) / g.col.T), floori((z + (i >> 1) * r * 2 - r) / g.col.T)))
	if not g.col.room(p, r + 1): return "Something is in the way"
	return ""

# ---------------- building ----------------
func start(tm: int, ty: String, x: float, z: float, old: Ent = null, f := "") -> bool: # pays and begins; old: the defence it takes the place of
	var c := price(ty, old)
	if g.sup[tm] < c: return false
	if tm == g.me and g.hq.ask("fort", [ty, x, z, g.hq.num(old), f if f != "" else g.fac(tm)]): return true
	if old != null:
		if not old.alive or job_of(old) != null or not ty in ups(tm, old) or not known(tm, ty, f): return false
		x = old.pos.x + Map.ox; z = old.pos.z + Map.oz
	elif why(tm, ty, x, z, true, f) != "": return false
	var S: Dictionary = old.site if old != null else site_at(tm, ty, x, z); g.sup[tm] -= c
	if S.has("post"): posts[tm][S.n] = S
	for e in S.structs.duplicate(): if e.built and not e.alive and Vector2(e.pos.x + Map.ox - x, e.pos.z + Map.oz - z).length() < e.r + 14: _gone(e) # clear away the ruins
	var j := {ty = ty, t = tm, x = x, z = z, yaw = old.yaw if old != null else g._face(tm, Map.local(x, z)), f = f if f != "" else g.fac(tm), S = S, left = float(items()[ty].t), old = old, cost = c, node = null}
	jobs.append(j); if old == null: _mark(j)
	return true
func _mark(j: Dictionary) -> void:
	g.col.fell(j.x, j.z, g.FAC.us.sdef[j.ty].r + 2); j.node = Models.build(j.f, "csite", j.t).root; g.add_child(j.node); j.node.position = Map.local(j.x, j.z, Map.height(j.x, j.z)); j.node.rotation.y = j.yaw
func _unmark(j: Dictionary) -> void:
	if is_instance_valid(j.node): j.node.queue_free()
	j.node = null
func _forget(j: Dictionary) -> void:
	_unmark(j)
	for i in jobs.size(): if is_same(jobs[i], j): jobs.remove_at(i); return
func cancel(j: Dictionary) -> void:
	if g.hq.ask("fort_stop", [j.x, j.z]): return
	g.sup[j.t] = maxf(g.sup[j.t], minf(g.tech.storage(), g.sup[j.t] + j.cost * j.left / items()[j.ty].t)); _forget(j)
func sell(e: Ent) -> void:
	if not e.alive or not e.site.has("structs"): return # shot in the meantime
	if g.hq.ask("fort_sell", [e.id]): return
	var j = job_of(e); if j != null: cancel(j)
	g.sup[e.team] = maxf(g.sup[e.team], minf(g.tech.storage(), g.sup[e.team] + worth(e))); _gone(e)
func put(ty: String, tm: int, x: float, z: float, yaw: float, f: String, S: Dictionary) -> Ent:
	var e: Ent = g.make_struct(ty, tm, x, z, yaw, f); e.aux = true; e.built = true; e.site = S; S.structs.append(e); return e
func _gone(e: Ent) -> void: # taken away without a bang
	e.site.structs.erase(e); g.ents.erase(e); g.live.erase(e); g.col.drop(e); g.lan.changed(e.pos.x + Map.ox, e.pos.z + Map.oz); e.alive = false
	if is_instance_valid(e.node): e.node.queue_free()
	e.release()
func update(dt: float) -> void:
	if not on(): return
	t += dt; now += dt; var tick := now >= 1.0
	for j in jobs.duplicate():
		if j.old != null and not j.old.alive: j.old = null; _mark(j) # shot while it was being replaced: the crew goes on in its place
		if j.S.has("post") and j.S.post.owner == 1 - j.t: _forget(j); continue
		j.left -= dt
		if j.left > 0: continue
		var seen: bool = j.old != null and g.spotted[1 - j.t].get(j.old, 0.0) == INF
		if j.old != null: _gone(j.old)
		_forget(j); var e := put(j.ty, j.t, j.x, j.z, j.yaw, j.f, j.S); if seen: g.spotted[1 - j.t][e] = INF
		if j.t == 0 or g.hq.two: g.hq.feed(j.t, "%s: %s ready" % [j.S.n, e.d.n])
		if j.t == 0 or g.hq.two: g.hq.as_(j.t, func(): g.evt.note("work", "%s: %s ready" % [j.S.n, e.d.n], Vector2(j.x, j.z)))
	for tm in 2:
		for n in posts[tm].keys(): # a flag that falls takes its defences with it
			var S: Dictionary = posts[tm][n]
			if S.post.owner != 1 - tm: continue
			for e in built(S): g.kill(e, null)
			posts[tm].erase(n)
		if auto[tm]: fund[tm] = minf(fund[tm] + dt * SHARE * g.tech.income(tm), 220.0 * g.tech.k())
	sets.update(dt)
	if not tick: return
	for tm in 2:
		for S in places(tm):
			if S.has("heat"): S.heat *= exp(-now / 400)
			for e in S.structs: if e.type == "radar": e.see = SEE.radar if g.tech.any(tm, "rad2") else BASIC
		if auto[tm] and fmod(t + tm * 2.5, 5.0) < now: think(tm)
	now = 0.0
var said := 0.0
func hurt(e: Ent, amt: float) -> void: #  called for every hit on a building: the AI defends what gets attacked
	if not on(): return
	e.site.heat = e.site.get("heat", 0.0) + amt / 1500
	if e.team == 0 and e.alive and items().get(e.type, {}).has("make") and g.match_t > said: said = g.match_t + 30; g.hud.msg("%s under attack: %s" % [e.d.n, e.site.n], Color(1, .69, .66))

# ---------------- a side that builds by itself ----------------
func _build_lab(tm: int) -> void: # at the base furthest from the enemy that has room
	if g.sup[tm] < price("lab"): return
	var L: Array = g.sites[tm].filter(stands); var far := {}
	for i in L.size(): far[i] = g._near_flag(L[i].x, L[i].z, func(f): return f.owner == 1 - tm)[1]
	var I := range(L.size()); I.sort_custom(func(a, b): return far[a] > far[b])
	for i in I: var s := spot(tm, "lab", L[i]); if s != Vector2.INF and start(tm, "lab", s.x, s.y, null, g.any_fac(tm)): return
	no_lab[tm] = t + 300 # no room now, do not wait for it
var no_room := {} # places where the AI found no room, and until when it leaves them alone
func spot_key(tm: int, S: Dictionary, ty: String) -> String: return "%d %s %s %s" % [tm, S.n, S.has("post"), ty]
func think(tm: int) -> void:
	if saves(tm): _build_lab(tm)
	var P: Dictionary = plan[tm]
	if P.is_empty() or t > P.until or (P.old != null and not P.old.alive) or not stands(P.S) or (P.S.has("post") and P.S.post.owner != tm) or full_of(P.S, P.ty): P = _plan(tm); plan[tm] = P
	if P.is_empty(): return
	var c := price(P.ty, P.old)
	if fund[tm] < c or g.sup[tm] < c: return
	var ok := false
	if P.old != null: ok = start(tm, P.ty, 0, 0, P.old, maker(tm, P.ty, P.old.fac))
	else: var f: String = maker(tm, P.ty); var s := spot(tm, P.ty, P.S, f); ok = s != Vector2.INF and start(tm, P.ty, s.x, s.y, null, f)
	if ok: fund[tm] -= c
	elif P.old == null: no_room[spot_key(tm, P.S, P.ty)] = t + 900
	plan[tm] = {}
func _plan(tm: int) -> Dictionary:
	var b := {}; var bs := 0.0; var L: Array = g.sites[tm].filter(stands)
	for F in g.points: if F.owner == tm: L.append(post(tm, F))
	for F in g.bri.held(tm): L.append(post(tm, F))
	for S in L:
		var flag: bool = S.has("post"); var d := sqrt(g._near_flag(S.x, S.z, func(f): return f.owner != tm)[1]); if flag and d > 70000: continue
		var n := {}; for e in built(S): if e.type != "lab": var k: String = items()[e.type].g; n[k] = n.get(k, 0) + 1
		for j in jobs: if j.old == null and j.ty != "lab" and is_same(j.S, S): var k: String = items()[j.ty].g; n[k] = n.get(k, 0) + 1
		var v: float = (.35 if flag else 1.3 if S.structs.any(func(e): return e.alive and e.type in ["air", "port", "hq"]) else 1.0) * (.5 + 40000 / (40000 + d)) * (1 + minf(S.get("heat", 0.0), 3)); 
		for ty in items():
			if ty == "lab" or maker(tm, ty) == "" or not fits(ty, S) or (items()[ty].has("make") and (tm == 1 or not g.city.on())): continue
			var k: String = items()[ty].g; var c: int = n.get(k, 0); var w: int = (1 if flag and d < 40000 else 0) if k in ["dep", "spy"] else (2 if k == "gnd" else 1) if flag and (tm == 1 or not g.city.on()) else WANT[k] + (1 if k in ["gun", "msl"] and S.get("heat", 0.0) > 1 else 0); var s: float = v * NEW.get(ty, 1.0) * randf_range(.7, 1.3) * ({abm = .6, jam = .6, rad = .8, eye = .5, eco = 1.6, gnd = .9, ind = .6, wat = 1.1, crz = .5}.get(k, 1.0))
			if full_of(S, ty) or (k == "spy" and crowded(tm, S)): continue
			if c < w and s / (1 + c) > bs and no_room.get(spot_key(tm, S, ty), 0.0) <= t: bs = s / (1 + c); b = {ty = ty, S = S, old = null, until = t + 120}
			for e in built(S): if s * .8 > bs and e.type in items()[ty].get("up", []) and job_of(e) == null: bs = s * .8; b = {ty = ty, S = S, old = e, until = t + 120}
	return b
func crowded(tm: int, S: Dictionary) -> bool: # one drone watches 14 km around its post: the AI builds no second one close by, and six for a side
	var L := []; for e in g.live: if e.type == "dpad" and e.team == tm and e.alive: L.append(Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz))
	for j in jobs: if j.ty == "dpad" and j.t == tm: L.append(Vector2(j.S.x, j.S.z))
	return L.size() >= 6 or L.any(func(q): return q.distance_to(Vector2(S.x, S.z)) < 15000)
func spot(tm: int, ty: String, S: Dictionary, f := "") -> Vector2: # a free place near the buildings, guns closest
	var L: Array = S.structs.filter(func(e): return e.alive and not e.aux)
	for i in 60:
		var a := randf() * TAU; var c := Vector2(S.x, S.z); var r := randf_range(35, 120)
		if not L.is_empty(): var e: Ent = L[randi() % L.size()]; c = Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); r = e.r + randf_range(20, 90) + i * (3 if items()[ty].g == "gun" else 6) + (120 if PAVED.has(e.type) else 0)
		var p := c + Vector2.from_angle(a) * r; if why(tm, ty, p.x, p.y, false, f) != "" or why(tm, ty, p.x, p.y, true, f) != "": continue # the second look waits for the houses, so only good places get it
		var q := site_at(tm, ty, p.x, p.y); if q.n == S.n and q.has("post") == S.has("post"): return p
	return Vector2.INF

# ---------------- saving ----------------
func pack() -> Dictionary:
	var L := []; var J := []
	for tm in 2: for S in places(tm): for e in built(S): L.append([e.type, tm, e.fac, S.n, S.has("post"), e.pos.x + Map.ox, e.pos.z + Map.oz, e.yaw, e.hp, g.rep.pack(e)])
	for j in jobs: J.append([j.ty, j.t, j.f, j.S.n, j.S.has("post"), j.x, j.z, j.yaw, j.left, j.cost, j.old != null])
	return {built = L, jobs = J, fund = fund.duplicate(), auto = auto.duplicate(), full = full, sets = sets.pack()}
func _place(tm: int, n: String, flag: bool) -> Dictionary:
	if not flag: return g.sites[tm].filter(func(s): return s.n == n)[0]
	if g.bri.post(n) != null: n = g.bri.post(n).n # the second carriageway of a bridge had a place of its own once
	if not posts[tm].has(n): posts[tm][n] = post(tm, g.bri.post(n) if g.bri.post(n) != null else g.points.filter(func(p): return p.n == n)[0])
	return posts[tm][n]
func unpack(d: Dictionary) -> void:
	for q in d.built: var e := put(q[0], q[1], q[5], q[6], q[7], q[2], _place(q[1], q[3], q[4])); g.col.fell(q[5], q[6], e.r + 2); e.hp = q[8]; g.rep.unpack(e, q[9])
	for q in d.jobs:
		var S := _place(q[1], q[3], q[4]); var old: Ent = null
		if q[10]: for e in built(S): if Vector2(e.pos.x + Map.ox - q[5], e.pos.z + Map.oz - q[6]).length() < 1: old = e
		var j := {ty = q[0], t = q[1], f = q[2], S = S, x = q[5], z = q[6], yaw = q[7], left = q[8], cost = q[9], old = old, node = null}; jobs.append(j); if old == null: _mark(j)
	fund = d.fund; auto = d.auto; sets.unpack(d.get("sets", {}))
