extends RefCounted
# Light spy drones: small fixed-wing drones from a catapult (numbers and models in src/js/lite.js). A drone team launches them once they are researched,
# and so does a launch post (`dpad`, forts.gd) at a base, a flag or a bridge. Nobody has to look after them: they take off, circle over the place that matters
# most in reach, come back before the fuel is gone and start again; the next one leaves in time to take over. They go to enemies somebody sees or saw a
# moment ago, first of all to what the artillery shoots at, else over flags. They keep away from jammers and guns their side knows of, and from
# places where one was lost. `marks` are the places the player gave them. In the air they are drones like the others (drones.gd): radio, never counted as units.
const FRAMES := 3        # drones a team or post has: one watches, one flies home, one gets ready
const TURN := 60.0       # seconds until one that landed can start again; three times that when it landed somewhere else
const SPARE := 45.0      # seconds of fuel left when it lands
const WATCH := 180.0     # seconds it must be able to stay over a place, or it is too far
const APART := 3000.0    # two drones never watch places closer together than this
const MOST := 16         # in the air at the same time for each side
const FRESH := 600.0     # seconds a place stays interesting after the last sight of an enemy there, unless a drone finds nobody
const SAM := 9000.0      # metres to a missile battery
const BURNT := 420.0     # seconds they keep away from where one was lost
var g; var homes := {}; var marks: Array = [] # homes: {team or post: {rdy, wait, goal, mark}}; marks: world places of the player
var t := 0.0; var turn := 0; var seen := [{}, {}]; var bad := [[], []]; var burnt := [[], []]; var sams := [[], []]; var land := [[], []]; var cand := [[], []]
func setup(game) -> void: g = game
func clear() -> void: homes = {}; marks = []; t = 0.0; seen = [{}, {}]; bad = [[], []]; burnt = [[], []]; sams = [[], []]; land = [[], []]; cand = [[], []]
func w() -> Dictionary: return g.W.lite
static func at(e: Ent) -> Vector2: return Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz)
func keeps(u: Ent) -> bool: return (u.type == "fpv" and u.unit and u.in_v == null or u.type == "dpad" and not u.out) and u.alive # may it launch them?
func out(u: Ent) -> Array: return g.drn.list.filter(func(e): return e.alive and e.type == "d_lite" and e.own == u)
func on_way(u: Ent) -> Array: return out(u).filter(func(e): return e.lane.st == "go")

# ---------------- what a side knows ----------------
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = .75; turn = 1 - turn; var tm := turn # each side every 1.5 seconds
	for u in homes.keys(): if not u.alive: homes.erase(u)
	var L: Array = g.live.filter(func(u): return u.team == tm and keeps(u) and g.drn.can_use(tm, w(), u.fac))
	if L.is_empty() and not g.drn.list.any(func(e): return e.team == tm and e.type == "d_lite"): return
	_look(tm); _dangers(tm); land[tm] = L.map(at)
	for p in g.points: if p.owner == tm: land[tm].append(Vector2(p.x, p.z))
	for s in g.sites[tm]: if g.fort.stands(s): land[tm].append(Vector2(s.x, s.z))
	for u in L: if not homes.has(u): homes[u] = {rdy = [0.0, 0.0, 0.0], wait = 0.0, goal = {}, mark = null}
	if tm == 0 or g.hq.two: g.hq.as_(tm, _share.bind(L))
	for u in L: _think(u)
func _look(tm: int) -> void: # cand: [place, how much it matters]
	var S: Dictionary = seen[tm]; var now: float = g.match_t; var C := []
	for e in g.live:
		if e.team == tm or not e.unit or not e.alive or e.in_v != null or (e.dom != "ground" and e.dom != "sea") or not g.drn.known(e, tm): continue
		var p := at(e); var k := Vector2i(floori(p.x / 2500), floori(p.y / 2500)); var v: float = .7 if e.kin == "inf" else 1.2
		if S.has(k) and S[k][1] == now: S[k][2] = minf(S[k][2] + v * .25, 3.0)
		else: S[k] = [p, now, v]
	var D: Array = g.drn.list.filter(func(e): return e.alive and e.team == tm and e.type == "d_lite" and e.jam <= 0).map(at)
	for k in S.keys(): if now - S[k][1] > FRESH or (now - S[k][1] > 20 and D.any(func(q): return q.distance_to(S[k][0]) < 1500)): S.erase(k)
	for k in S: C.append([S[k][0], S[k][2] * (1 - .7 * (now - S[k][1]) / FRESH)])
	for u in g.live: # what the artillery shoots at comes first: somebody has to see where the shells land
		if u.team != tm or not u.alive or not (u.kin in ["spg", "mlrs"] or u.type in ["mort", "rkp"] or g.mis.jobs.has(u)): continue
		if g.mis.jobs.has(u): C.append([Vector2(g.mis.jobs[u].x, g.mis.jobs[u].z), 5.0])
		elif u.tgt != null and u.tgt.alive and u.tgt.cls != "air": C.append([at(u.tgt), 4.0])
	for p in g.points: C.append([Vector2(p.x, p.z), .12 if p.owner == tm else .4 if g.focus[tm].has(p) else .3])
	cand[tm] = C.filter(func(q): return tm == 1 or not g.city.on() or not g.city.deep(q[0].x, q[0].y, g.city.AIR))
func _dangers(tm: int) -> void: # bad: [x, z, metres to keep away]; sams: known missile batteries, places near them are worth less
	sams[tm] = g.live.filter(func(q): return q.team != tm and q.alive and not q.out and q.type in ["msl", "pd", "sam"] and (not q.aux or g.drn.known(q, tm))).map(at)
	var L := []; var now: float = g.match_t
	burnt[tm] = burnt[tm].filter(func(q): return q[3] > now)
	for q in g.live:
		if q.team == tm or not q.alive or q.out or q.cls == "air" or not g.drn.known(q, tm): continue
		var r := reach(q); if r <= 0: continue
		var p := at(q)
		if q.unit: burnt[tm] = burnt[tm].filter(func(b): return b[4] != q); burnt[tm].append([p.x, p.y, r, now + 90, q]) # a vehicle is remembered for a while after it was seen
		else: L.append([p.x, p.y, r])
	bad[tm] = L + burnt[tm]
func reach(q: Ent) -> float: # how far this enemy is dangerous to a small radio drone
	if q.type in ["jam", "jmst"]: return Map.meta.JAM.r + 300.0
	if q.type == "dradar": return 4600.0 if g.drn.can_use(q.team, g.W.hunter, q.fac) else 1800.0
	if q.dom == "sea" and not g.nav.boat(q): return 3200.0
	if q.unit and q.type != "aa": return 0.0
	var r := 0.0; for x in q.w: if x.k == "bullet": r = maxf(r, g.ai_range(q, x))
	if q.type in ["ciws", "aaa"]: r = maxf(r, 2400.0)
	return r + 200 if r > 0 else 0.0
func safe(tm: int, p: Vector2, from: Vector2) -> Vector2: # the nearest place to p where it can circle, or INF when it would not see p from there
	var q := p; var ring: float = g.FAC.us.def.d_lite.ring
	for i in 4:
		var ok := true
		for b in bad[tm]:
			var c := Vector2(b[0], b[1]); var r: float = b[2] + ring; var d := q.distance_to(c); if d >= r - 1: continue
			var v := (q - c) if d > 50 else (from - c); q = c + v.normalized() * r; ok = false
		if ok: break
	for b in bad[tm]: if q.distance_to(Vector2(b[0], b[1])) < b[2] + ring * .8: return Vector2.INF
	return q if q.distance_to(p) < 3700 else Vector2.INF
func stay(u: Ent, p: Vector2) -> float: # seconds a drone from u can circle over p and still get home
	var back := 1e9; for l in land[u.team]: back = minf(back, l.distance_to(p))
	return g.FAC.us.def.d_lite.bat - SPARE - (at(u).distance_to(p) * 1.05 + minf(back, at(u).distance_to(p)) * 1.05) / w().spd

# ---------------- what each team or post does ----------------
func _share(L: Array) -> void: # the places of the player go to the closest that can reach them
	for u in L: if homes[u].mark != null and not marks.has(homes[u].mark): homes[u].mark = null
	for m in marks:
		if L.any(func(u): return homes[u].mark != null and homes[u].mark == m): continue
		var F := L.filter(func(u): return homes[u].mark == null and at(u).distance_to(m) < far()); if F.is_empty(): continue
		F.sort_custom(func(a, b): return at(a).distance_to(m) < at(b).distance_to(m)); homes[F[0]].mark = m
func far() -> float: return minf(w().rng, (g.FAC.us.def.d_lite.bat - 90) * w().spd) # a place of the player may be so far that the drone does not come back
func _think(u: Ent) -> void:
	var H: Dictionary = homes[u]; var tm := u.team; var me := at(u); var G := {}
	if H.mark != null: var s := safe(tm, H.mark, me); G = {p = s if s != Vector2.INF else H.mark, on = H.mark, v = 9.0}
	else:
		var bs := .06
		for q in cand[tm]:
			var d: float = me.distance_to(q[0]); if d > 20000: continue
			var v: float = q[1] / (1 + pow(d / 9000, 2)); if not H.goal.is_empty() and H.goal.on.distance_to(q[0]) < APART: v *= 1.6 # stays with what it watches
			if v <= bs: continue
			var tl := stay(u, q[0]); if tl < WATCH: continue
			if sams[tm].any(func(b): return b.distance_to(q[0]) < SAM): v *= .4
			v *= clampf(tl / 500, .4, 1); if v <= bs or _taken(u, q[0]): continue
			var s := safe(tm, q[0], me); if s == Vector2.INF: continue
			bs = v; G = {p = s, on = q[0], v = v}
	H.goal = G
	if G.is_empty(): return
	var A := on_way(u); var fly_: float = me.distance_to(G.p) * 1.05 / w().spd
	if A.is_empty() or (A.size() == 1 and A[0].bat < _need(A[0]) + fly_ + 30): _launch(u, H)
func _taken(u: Ent, p: Vector2) -> bool: return homes.keys().any(func(o): return o != u and o.team == u.team and not homes[o].goal.is_empty() and homes[o].goal.on.distance_to(p) < APART) # somebody else watches it
func _launch(u: Ent, H: Dictionary) -> void:
	var now: float = g.match_t; if now < H.wait or g.drn.list.filter(func(e): return e.alive and e.team == u.team and e.type == "d_lite").size() >= MOST: return
	for i in FRAMES:
		if H.rdy[i] > now: continue
		var a := atan2(H.goal.p.x - at(u).x, H.goal.p.y - at(u).y); H.rdy[i] = INF
		var e: Ent = g.make_unit("d_lite", u.team, u.pos + Vector3(0, 4, 0), a, false, 1, u.fac); e.extra = true; e.own = u; e.wp = w(); e.bat = e.d.bat; e.stealth = e.d.stealth; e.speed = w().spd * .8; e.fwd = Vector3(sin(a) * .9, .4, cos(a) * .9).normalized(); e.vel = e.fwd * e.speed
		e.px = {w = w(), team = e.team, owner = u, pos = e.pos, vel = e.vel, tgt = null, tpt = e.pos, dead = false, gone = false, cos = false, itgt = null, city = null, off = Vector3.ZERO, drone = e}
		e.lane = {st = "go", i = i, t = 0.0, P = PackedVector2Array(), to = Vector2.INF}; g.drn.list.append(e); g.drn._count("d_lite", 0); return

# ---------------- flight ----------------
func _home(e: Ent) -> Vector2: # where it lands: with its own people, or the nearest flag, base or team of its side when that is much closer
	var p := at(e); var b := at(e.own); var bd := p.distance_to(b) * .7
	for l in land[e.team]: var d: float = l.distance_to(p); if d < bd: bd = d; b = l
	return b
func _need(e: Ent) -> float: return at(e).distance_to(_home(e)) * 1.1 / w().spd + SPARE
func fly(e: Ent, dt: float) -> void:
	var L := e.lane; var me := at(e); var H: Dictionary = homes.get(e.own, {}); e.t -= dt
	if e.t <= 0:
		e.t = randf_range(1.5, 2.5)
		if L.st == "go":
			var one: bool = not H.is_empty() and H.mark != null and stay(e.own, H.mark) < 60 # sent so far that it stays there
			if H.is_empty() or H.goal.is_empty() or (e.bat < _need(e) and not one): L.st = "home"
			else: L.to = H.goal.p
		if L.st == "home": L.to = _home(e)
		if L.t < g.match_t or L.P.is_empty() or L.P[-1].distance_to(L.to) > 400: L.t = g.match_t + 6; L.P = g.awy.route(me, L.to, bad[e.team])
	if L.to == Vector2.INF: L.to = me
	while L.P.size() > 1 and me.distance_to(L.P[0]) < 350: L.P.remove_at(0)
	var to: Vector2 = L.P[0] if not L.P.is_empty() else L.to; var d := me.distance_to(L.to); var ring: float = e.d.ring; var alt: float = e.d.alt
	if L.st == "home":
		alt = clampf(d * .22, 25, alt); if d < 70: _landed(e, H); return
	elif d < ring * 1.7: to = L.to + (me - L.to).normalized().rotated(.75) * ring
	e.px.tpt = Map.local(L.to.x, L.to.y); var gr := maxf(maxf(Map.ghw(e.pos), Map.ghw(e.pos + e.vel * 5)), Map.ghw(e.pos + e.vel * 14))
	var h := Vector3(to.x - me.x, 0, to.y - me.y).normalized(); h.y = clampf((gr + alt - e.pos.y) * .012, -.25, .3); g.drn._move(e, h, w().spd, dt)
func _landed(e: Ent, H: Dictionary) -> void:
	if not H.is_empty(): H.rdy[e.lane.i] = g.match_t + TURN * (1 if at(e).distance_to(at(e.own)) < 400 else 3)
	e.alive = false; e.hp = 0; e.px.dead = true; e.node.queue_free()
func gone(e: Ent) -> void: # shot down, jammed or out of fuel: the crew needs two minutes for the next one
	var H: Dictionary = homes.get(e.own, {}); if not H.is_empty() and e.lane.has("i"): H.rdy[e.lane.i] = g.match_t + w().prep; H.wait = g.match_t + w().prep
	if e.bat > 0 and e.own != null and e.own.alive: var p := at(e); burnt[e.team].append([p.x, p.y, 4500.0 if sams[e.team].any(func(b): return b.distance_to(p) < g.drn.SHOT) else Map.meta.JAM.r + 500.0, g.match_t + BURNT, null]) # whatever it was, not there again; missiles reach further

# ---------------- the player ----------------
func ready() -> bool: return homes.keys().any(func(u): return u.team == g.me and keeps(u))
func send(p: Vector2) -> bool: # watch this place; again at the same place: no longer
	for m in marks: if m.distance_to(p) < 1500: marks.erase(m); g.hud.msg("The light spy drones choose for themselves again" if marks.is_empty() else "They no longer watch that place"); return false
	if not g.tech.any(g.me, "lite") and g.tech.on(): g.hud.msg(g.opt.t("Light spy drone has to be researched first ({U})"), Color(1, .69, .66)); return false
	var L := homes.keys().filter(func(u): return u.team == g.me and keeps(u))
	if L.is_empty(): g.hud.msg("You need a drone team or a drone launch post", Color(1, .69, .66)); return false
	if g.city.closed(p): return false
	L.sort_custom(func(a, b): return at(a).distance_to(p) < at(b).distance_to(p)); var d := at(L[0]).distance_to(p)
	if d > far(): g.hud.msg("Too far: %s from your nearest team or post, a light spy drone reaches %s" % [g.hud.km(d), g.hud.km(far())], Color(1, .69, .66)); return false
	marks.append(p); if marks.size() > L.size(): marks.pop_front()
	_share(L); var s := stay(L[0], p); g.hud.msg("Light spy drone: watches there, first one in about %d min%s" % [maxi(1, ceili(d / w().spd / 60)), "" if s >= 60 else ". Too far to come back, each one is lost" ]); return true
func line(u: Ent) -> String: # what the drone of this team or post does
	if not g.drn.can_use(u.team, w(), u.fac): return ""
	var H: Dictionary = homes.get(u, {}); if H.is_empty(): return "Light spy drone ready"
	var A := on_way(u); if not A.is_empty(): var d := at(A[0]).distance_to(A[0].lane.to); return "Light spy drone %s, fuel for %d min" % ["watching %s away" % g.hud.km(at(u).distance_to(A[0].lane.to)) if d < 1800 else "on its way, %s to go" % g.hud.km(d), ceili(A[0].bat / 60)]
	if g.match_t < H.wait: return "Next light spy drone in %d s" % ceili(H.wait - g.match_t)
	return "Light spy drone ready, nothing to watch in reach" if H.goal.is_empty() else "Light spy drone is getting ready"
func draw_map(o: CanvasItem, r: Rect2, P: Callable) -> void: # the places the player gave them
	for m in marks:
		var c: Vector2 = P.call(m.x, m.y); if not r.has_point(c): continue
		for i in 8: o.draw_arc(c, 9, i * TAU / 8, i * TAU / 8 + .45, 4, Color(.62, .85, 1), 1.6, true)
		o.draw_circle(c, 1.8, Color(.62, .85, 1))
