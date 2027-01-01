extends RefCounted
# Flight plans (g.flt): transport helicopters that carry soldiers from flag to flag along a list of stops. The window is flight_view.gd (key F5).
# One flight M: takes off with the soldiers who are on board (only empty helicopters load at a base first; with `full` all of them until every seat is taken), flies to the next stop together, lands beside the flag, lets the soldiers out and waits on the
# ground until the flag is taken. Some soldiers stay as guards, the others get in again, and on it goes. When too few are left it fetches new ones first.
# Any order of the player takes a helicopter out of its flight. Exists once for each commander, like plan.gd and raid.gd.
# Who flies: the player picks them one by one (hand, pick), or the ones that arrive first go (n of them; 0: up to two that stand close together).
# Soldiers come from a base or an own flag, whatever is less of a detour (source). At a flag those who stand there get in, all but the guards of the plan; when they are
# too few or nobody is there, new ones appear as at a base and cost supply.
# A stop at an own flag with load = they pick up soldiers there (picks), otherwise they leave guards.
# stop: {p = flag or base, base, load, done, id, hold = seconds the flag is ours}. Orders given here have trip = number of the flight, at = id of the stop, lz = land there and stay.
const MOST := 6; const STOPS := 12; const TRIES := 3   # flights at once; stops in one; how often it fetches new soldiers for the same flag
const GUARD := [0, 2, 4, 8]; const ESC := [0, 2, 4]    # soldiers who stay at each flag; attack helicopters that come along
const SHORT := .5                                       # `full`: with less than this part of the seats taken it loads at a base before it flies on; otherwise only when nobody is left
const PATIENCE := 60.0; const FIGHT := 420.0; const BOARD := 240.0 # seconds: waiting for supply at a base, fighting before it fetches more, waiting for soldiers who come back
const LOOK := [300.0, 15000.0]                          # metres around a helicopter: soldiers with nothing to do get in there, or are fetched when no new ones can be had
const CLOSE := 15000.0; const AROUND := 300.0; const DETOUR := 3000.0; const LOADING := 45.0           # metres between two that go together without being asked; metres around a flag in which soldiers belong to it; a flag must be so much closer than the base; seconds at a base to get soldiers
const BAD := Color(1, .69, .66); const GOOD := Color(.62, .96, .62)
var g; var tm := 0; var twin = null
var runs: Array = []; var draft := {}; var cur := {}; var last := 0; var t := 0.0; var fill := false # cur: what the window shows; fill: the last choice of `full`, for the next plan
var targets: Array: get = _stops
func _stops() -> Array: return cur.stops
func clear() -> void: runs = []; draft = _new(); cur = draft; last = 0; t = 0.0
func _new() -> Dictionary: return {no = 0, n = 0, pick = [], hand = false, crew = [], stops = [], ids = 0, guard = 4, home = false, esc = 0, st = "", t = 0.0, men = [], base = {}, tries = 0, own = {}, full = fill}
func name(M: Dictionary) -> String: return "Flight %d" % M.no
func tell(s: String, c := Color(.7, .85, 1)) -> void: g.hq.msg(tm, s, c)

# ---------------- the plan ----------------
func of(u: Ent) -> Dictionary:
	for M in runs: if M.crew.has(u): return M
	return {}
func spare() -> Array: # helicopters that could fly, the one that gets to the first stop first at the top
	var L: Array = g.live.filter(func(u): return u.team == tm and u.dom == "heli" and g.tr.lifts(u) and not u.is_player and of(u).is_empty())
	var k := {}; for u in L: k[u] = secs(u, draft)
	L.sort_custom(func(a, b): return k[a] < k[b] or k[a] == k[b] and a.id < b.id); return L
func secs(u: Ent, M: Dictionary) -> float: # until it is at the first stop, with the way to a base when it has to load there first
	if M.stops.is_empty(): return _w2(u).distance_to(Vector2(g.cmd.x, g.cmd.z)) / u.d.spd # no flag yet: from where the commander looks
	var a := _w2(u); var s := 0.0; var p: Dictionary = M.stops[0].p
	if not first_loads(M) and loads(u, M): var b := source(u, M); if not b.is_empty(): var q := Vector2(b.x, b.z); s = a.distance_to(q) / u.d.spd + LOADING; a = q
	return s + a.distance_to(Vector2(p.x, p.z)) / u.d.spd
func crew() -> Array: # who flies the plan in the window
	if cur.no > 0: return cur.crew
	var L := spare(); if cur.hand: return L.filter(func(u): return cur.pick.has(u))
	return L.slice(0, cur.n) if cur.n > 0 else L.filter(func(u): return g.tr.far(u, L[0]) < CLOSE).slice(0, 2)
func choose(L: Array) -> void: draft.pick = L; draft.hand = true # the player says who flies
func toggle(u: Ent) -> void: # this one too, or not this one
	var L := crew(); if L.has(u): L.erase(u)
	else: L.append(u)
	choose(L)
func nearest() -> void: draft.n = crew().size(); draft.hand = false; draft.pick = [] # the game chooses again, as many as before
func count(k: int) -> void: # one more or less: the next nearest comes along, the one furthest away stays
	var L := crew(); if not draft.hand: draft.n = clampi(L.size() + k, 1, maxi(1, spare().size())); return
	if k < 0: L.pop_back()
	else: for u in spare(): if not L.has(u): L.append(u); break
	choose(L)
func add(p: Dictionary, base: bool) -> bool:
	if cur.stops.size() >= STOPS: g.hud.msg("No more than %d stops" % STOPS, BAD); return false
	if not cur.stops.is_empty() and is_same(cur.stops[-1].p, p): g.hud.msg("%s is the last stop already" % p.n); return false
	cur.ids += 1; cur.stops.append({p = p, base = base, load = not base and p.owner == tm and (cur.stops.is_empty() or not men_at(p, cur, true).is_empty()), done = false, id = cur.ids, hold = 0.0}); changed(); return true
func turn(s: Dictionary) -> void: s.load = not s.load; changed() # at an own flag: pick up soldiers, or leave some
func take_out(s: Dictionary) -> void: cur.stops.erase(s); changed()
func earlier(s: Dictionary) -> void: # one place up in the list
	var i: int = cur.stops.find(s); if i < 1 or s.done or cur.stops[i - 1].done: return
	cur.stops[i] = cur.stops[i - 1]; cur.stops[i - 1] = s; changed()
func changed() -> void: # a flight on its way follows the new list, on the other PC too
	if cur.no > 0: g.hq.ask("trip_set", [cur.no, spec(cur)])
func spec(M: Dictionary) -> Array: return [M.stops.map(func(s): return [s.base, _key(s.p, s.base), s.done, s.id, s.hold, s.load]), M.guard, M.home, M.esc, M.ids, M.full]
func read(M: Dictionary, L: Array) -> void:
	M.stops = []; for q in L[0].slice(0, STOPS): var p := _place(q[0], q[1]); if not p.is_empty(): M.stops.append({p = p, base = bool(q[0]), done = bool(q[2]), id = int(q[3]), hold = float(q[4]), load = q.size() > 5 and bool(q[5])})
	M.guard = clampi(L[1], 0, 8); M.home = bool(L[2]); M.esc = clampi(L[3], 0, 4); M.ids = int(L[4]); M.full = L.size() < 6 or bool(L[5]) # before 2026-12-30 they always filled up
func _key(p: Dictionary, base: bool): return p.n if base else g.points.find(p)
func _place(base: bool, k) -> Dictionary:
	if not base: return g.points[k] if k is int and k >= 0 and k < g.points.size() else {}
	for S in g.sites[tm]: if S.n == k: return S
	return {}
func set_(no: int, L: Array) -> void: for M in runs: if M.no == no: read(M, L) # from the PC of the second commander
func begin() -> bool:
	if draft.stops.is_empty(): g.hud.msg("Click the flags it should take on the map first", BAD); return false
	if runs.size() >= MOST: g.hud.msg("No more than %d flights at once" % MOST, BAD); return false
	cur = draft; var L := crew(); if L.is_empty(): g.hud.msg("No transport helicopter is free" if spare().is_empty() else "Pick the helicopters that should fly first", BAD); return false
	if g.hq.ask("trip", [L.map(g.hq.num), spec(draft)]): draft = _new(); cur = draft; return true
	var b := _base(L[0], draft); var fetch := L.any(loads.bind(draft)); if b.is_empty() and fetch: g.hud.msg("No base left to load soldiers at", BAD); return false
	var M := draft; last += 1; M.no = last; M.crew = L; M.pick = []; M.base = b; M.st = "load"; draft = _new(); cur = M; runs.append(M)
	for u in L: g.tr.call_off(u); u.job = {}; u.ord = {}; u.rtb = false; u.rest = 0.0
	if M.esc > 0: var n: int = g.cvy.call_up(L[0], M.esc); if n < M.esc: g.hq.feed(tm, "%s: %s" % [name(M), "%d of %d escorts are free" % [n, M.esc] if n > 0 else "no attack helicopter is free to come along"])
	if M.stops.any(risk): g.hq.feed(tm, "%s goes into enemy air defence" % name(M))
	tell("%s: %d helicopter%s, %d stop%s. %s" % [name(M), L.size(), "" if L.size() == 1 else "s", M.stops.size(), "" if M.stops.size() == 1 else "s", "Loading soldiers at %s" % b.get("n", "the base") if fetch else "On its way with %d soldier%s" % [_aboard(L), "" if _aboard(L) == 1 else "s"]]); return true
func loads(u: Ent, M: Dictionary) -> bool: # does it go to a base before the first flag?
	return u.cargo.size() < g.tr.seats(u) if M.full else u.cargo.is_empty()
func _need(M: Dictionary, u: Ent) -> int: # so many soldiers it wants on board while the flight loads
	if M.full: return g.tr.seats(u)
	var w := _own(M, u); var s := now(M)
	if not w.has("need"): var n: int = u.cargo.size(); var q: int = g.tr.squad(u); w.need = n if n > 0 and (s.is_empty() or not s.base and not picks(s)) else maxi(n, q if q > 0 else g.tr.seats(u)) # a base in the list: there it takes new ones
	return w.need
func _keep(M: Dictionary, A: Array) -> int: # who stays at a flag; without `full` at least one always flies on
	return M.guard if M.full else mini(M.guard, maxi(0, M.men.size() + _aboard(A) - 1))
func halt(no: int) -> void: # the button Stop: they hold where they are, the soldiers on the ground stay there
	if g.hq.ask("trip_stop", [no]): return
	for M in runs.duplicate(): if M.no == no: _over(M, false); tell("%s stopped. Its helicopters wait for your order" % name(M))

# ---------------- on the way ----------------
func step(dt: float) -> void: # every step of the battle
	t -= dt; if t > 0 or runs.is_empty(): return
	t = .5; for M in runs.duplicate(): _tick(M, .5)
func now(M: Dictionary) -> Dictionary: # the stop it is flying to
	for s in M.stops: if not s.done: return s
	return {}
func tag(o: Dictionary) -> int: # which flight an order belongs to, also below an order that will end by itself
	if o.is_empty(): return 0
	return o.trip if o.has("trip") else tag(o.prev) if o.ret else tag(o.get("orig", {})) if o.has("hunt") else 0
func away(u: Ent) -> bool: return u.ord.get("ret", false) # flies home for repairs and comes back
func _w2(u: Ent) -> Vector2: return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
func _own(M: Dictionary, u: Ent) -> Dictionary: # what one helicopter is doing at this stop: t = seconds on the ground, ask = how often it called soldiers, ok = loaded
	if not M.own.has(u): M.own[u] = {t = 0.0, ask = 0, ok = false, off = false, late = 0.0, no = []}
	return M.own[u]
func _down(u: Ent) -> bool: return u.pos.y - Map.ghw(u.pos) < 4 and u.vel.length() < 2 and _w2(u).distance_to(Vector2(u.ord.get("x", 1e9), u.ord.get("z", 1e9))) < 70
func _aboard(L: Array) -> int: return L.reduce(func(n, u): return n + u.cargo.size(), 0)
func _seats(L: Array) -> int: return L.reduce(func(n, u): return n + g.tr.seats(u), 0)
func _base(u: Ent, M: Dictionary) -> Dictionary: # where it loads: at the base or flag that comes next in the list, or where soldiers are close
	var s := now(M); return s.p if not s.is_empty() and (s.base or picks(s)) else source(u, M)
func flag(b: Dictionary) -> bool: return b.has("prog")
func picks(s: Dictionary) -> bool: return s.load and s.p.owner == tm # a flag that was lost in the meantime is taken like any other
func first_loads(M: Dictionary) -> bool: return not M.stops.is_empty() and (M.stops[0].base or picks(M.stops[0]))
func source(u: Ent, M: Dictionary) -> Dictionary: # where it gets soldiers: the base, or an own flag that is less of a detour. Not where the enemy is taking it or his air defence reaches
	var b: Dictionary = g.tr.home_base(u)
	var s := now(M); var a := _w2(u); var c := Vector2(s.p.x, s.p.z) if not s.is_empty() else a; var way := func(p: Dictionary) -> float: var q := Vector2(p.x, p.z); return a.distance_to(q) + q.distance_to(c)
	var bd: float = way.call(b) - DETOUR if not b.is_empty() else 1e18
	for P in g.points:
		if P.owner != tm or absf(P.prog) < .9 or not s.is_empty() and is_same(P, s.p): continue
		var d: float = way.call(P); if d < bd and not risk({p = P, done = false}): bd = d; b = P
	return b
var seen := [-1, -1.0]; var crowd := {} # when it was counted; flag -> soldiers there, the closest first
func men_at(P: Dictionary, M: Dictionary, all: bool) -> Array: # who can get in at this flag: all but the guards. all: also those the player told to hold or patrol, when the flag is in the list
	var now_ := [Engine.get_process_frames(), g.match_t]
	if now_ != seen: # once in every picture
		seen = now_; crowd = {}
		for q in g.live:
			if q.team != tm or not g.tr.soldier(q) or tag(q.ord) > 0 or q.ord.has("board") or q.ord.get("esc") != null or q.quiet_t > g.match_t: continue
			var w := _w2(q); var b := -1; var bd := AROUND; for i in g.points.size(): var p: Dictionary = g.points[i]; if p.owner == tm and absf(p.x - w.x) < bd: var d := Vector2(p.x, p.z).distance_to(w); if d < bd: bd = d; b = i
			if b < 0: continue
			if not crowd.has(b): crowd[b] = []
			crowd[b].append([bd, q])
		for b in crowd: crowd[b].sort_custom(func(x, y): return x[0] < y[0])
	var A: Array = crowd.get(_index(P), []).map(func(q): return q[1]); if all: return A.slice(M.guard)
	var F := A.filter(func(q): return not q.ord.get("keep", false) and q.ord.get("pat", 0.0) == 0); return F.slice(maxi(0, M.guard - (A.size() - F.size())))
func _index(P: Dictionary) -> int:
	for i in g.points.size(): if is_same(g.points[i], P): return i
	return -1
func _tick(M: Dictionary, d: float) -> void:
	for u in M.crew.duplicate():
		if u.alive and not u.is_player and u.in_v == null and (u.ord.is_empty() or tag(u.ord) == M.no or u.ord.get("lift", false) or u.ord.get("full", false)): continue
		M.crew.erase(u); M.own.erase(u); g.hq.feed(tm, "%s: %s %s" % [name(M), u.d.n, "left the flight, it has another order" if u.alive else "shot down"])
	M.men = M.men.filter(func(q): return q.alive and q.in_v == null and not q.is_player and (q.ord.is_empty() or tag(q.ord) == M.no))
	if M.crew.is_empty(): _over(M, false); tell("%s is over, no helicopter is left" % name(M), BAD); return
	var A: Array = M.crew.filter(func(u): return not away(u)); if A.is_empty(): return # all of them are being repaired
	M.t += d
	match M.st:
		"load": _load(M, A, d)
		"take": _take(M, A, d)
		"board": _board(M, A)
func _phase(M: Dictionary, st: String) -> void: M.st = st; M.t = 0.0; M.own = {}
# ---------------- loading ----------------
func _load(M: Dictionary, A: Array, d: float) -> void:
	if flag(M.base) and M.base.owner != tm: # lost on the way there
		var s0 := now(M); if not s0.is_empty() and is_same(s0.p, M.base): _phase(M, "take"); return
		M.base = {}; M.own = {}
	if M.base.is_empty(): M.base = _base(A[0], M); if M.base.is_empty(): _over(M, false); tell("%s gave up: no base left to load soldiers at" % name(M), BAD); return
	var ready_ := true; var fl := flag(M.base)
	for u in A:
		var w := _own(M, u); if w.ok: continue
		if fl and u.job.has("seat"): ready_ = false; continue # all who were called get in, also more than it needs
		var need := _need(M, u); var all_in: bool = fl and w.ask == 0 and u.cargo.size() < g.tr.seats(u) and is_same(_next(M), M.base) # the player sent it there for soldiers
		if not all_in and u.cargo.size() >= need: w.ok = true; continue
		ready_ = false; if u.job.has("seat"): continue # soldiers are on their way to it
		if w.ask >= 2: w.ok = true; continue # it fetched all who could be found
		_go(M, u, -2000 - _index(M.base) if fl else 0, Vector2(M.base.x, M.base.z), true); if not _down(u): continue
		w.t += d
		if w.ask == 0:
			if w.t > 1.5: w.ask = 1; g.tr.call_up(_there(M, u) if fl else _idle(u, LOOK[0], need), [u])
		elif w.t > 5.0:
			g.tr.load_squad(u, need - u.cargo.size()); w.lack = g.tr.lack
			if u.cargo.size() < need and (w.t > PATIENCE or g.tr.team_count(tm) >= g.cap(tm)): w.ask = 2; w.ok = g.tr.call_up(_idle(u, LOOK[1], need), [u]) == 0 # nobody new can be had: it fetches some who are out there already
	if not ready_: return
	var n := _aboard(A); var all := _seats(A); var s := now(M); if not s.is_empty() and (s.base or fl and is_same(s.p, M.base)): s.done = true; s = now(M)
	if n == 0: _over(M, false); tell("%s gave up: no soldiers to carry%s" % [name(M), _lack(M)], BAD); return
	_phase(M, "take"); if not s.is_empty(): tell("%s: %s, off to %s" % [name(M), "%d soldiers on board" % n if n >= all else "%d of %d seats taken%s" % [n, all, _lack(M)], s.p.n])
func _next(M: Dictionary) -> Dictionary: var s := now(M); return s.get("p", {})
func _there(M: Dictionary, u: Ent) -> Array: # who gets in at the flag, as many as fit
	seen = [-1, -1.0]; var L := men_at(M.base, M, is_same(_next(M), M.base)); L.sort_custom(func(a, b): return g.tr.far(a, u) < g.tr.far(b, u)); return L.slice(0, g.tr.seats(u) - u.cargo.size())
func _lack(M: Dictionary) -> String:
	for w in M.own.values(): var i: int = w.get("lack", "").rfind(", "); if i >= 0: return ", " + w.lack.substr(i + 2)
	return ""
func _idle(u: Ent, r: float, need: int) -> Array: # soldiers with nothing to do, as many as fit, close together
	var L: Array = g.live.filter(func(q): return q.team == tm and g.tr.soldier(q) and tag(q.ord) == 0 and (q.ord.is_empty() or q.ord.done >= 0 and not g.tr.lasts(q.ord, tm)) and not q.ord.has("board") and g.tr.far(q, u) < r and q.quiet_t < g.match_t)
	if L.is_empty(): return L
	L.sort_custom(func(a, b): return g.tr.far(a, u) < g.tr.far(b, u)); var c: Ent = L[0]; L = L.filter(func(q): return g.tr.far(q, c) < 1500); L.sort_custom(func(a, b): return g.tr.far(a, c) < g.tr.far(b, c)); return L.slice(0, need - u.cargo.size())
# ---------------- flying, landing, taking the flag ----------------
func _take(M: Dictionary, A: Array, d: float) -> void:
	var s := now(M); if s.is_empty(): _over(M, true); tell("%s is finished" % name(M), GOOD); return
	if s.base or picks(s): M.base = s.p; _phase(M, "load"); return
	var P: Dictionary = s.p; var c := Vector2(P.x, P.z); var ours: bool = P.owner == tm; var end: bool = M.stops[-1] == s
	if not g.city.ok(P): s.done = true; return
	if M.men.is_empty(): M.t = 0.0
	for u in A:
		var w := _own(M, u); if u.job.has("seat"): continue
		if u.cargo.is_empty() and u.quiet_t > g.match_t and _down(u): w.off = true # somebody shoots at it and it has nothing more to do here
		if w.off: _go(M, u, -s.id, c + (Vector2(M.base.x, M.base.z) - c).normalized() * 2500.0 if not M.base.is_empty() else _w2(u), false); continue
		_go(M, u, s.id, c, true); if u.cargo.is_empty() or not _down(u): continue
		w.t += d; if w.t > 1.5: _out(M, u, s, _keep(M, A) - M.men.size() if ours and not end else 99)
	for q in M.men: if q.ord.is_empty(): _hold(M, q, s) # its order ran out
	var n := _aboard(A); s.hold = s.hold + d if ours else 0.0
	if ours and (n == 0 if end and M.guard > 0 else M.men.size() >= _keep(M, A) or n == 0) and s.hold > (3.0 if not M.men.is_empty() else 0.0): _won(M, A, s, end); return
	if ours or n > 0 or M.crew.any(func(u): return away(u) and not u.cargo.is_empty()): return
	if M.men.is_empty() or M.t > FIGHT: _again(M, A, s)
func _out(M: Dictionary, u: Ent, s: Dictionary, most: int) -> void:
	var L: Array = u.cargo.duplicate().filter(func(q): return not q.is_player).slice(0, maxi(0, most))
	for k in L.size(): if g.tr.leave(L[k], k, L.size()): M.men.append(L[k]); _hold(M, L[k], s)
func _hold(M: Dictionary, q: Ent, s: Dictionary) -> void: # into the circle that counts for the flag
	var c: Vector3 = g.ppos(s.p); var at := c
	for i in 10: var a := randf() * TAU; var p := c + Vector3(cos(a), 0, sin(a)) * randf_range(5, 30); if Map.gh(p) > 1 and not Map.wet(p) and g.col.room(p, 1.0): at = p; break
	q.ord = g.tr.order_at(at.x + Map.ox, at.z + Map.oz); q.ord.stay = true; q.ord.trip = M.no; g.pick_goal(q)
func _won(M: Dictionary, A: Array, s: Dictionary, end: bool) -> void:
	s.done = true; M.tries = 0; var c: Vector3 = g.ppos(s.p); M.men.sort_custom(func(a, b): return a.pos.distance_squared_to(c) < b.pos.distance_squared_to(c)); var stay: Array = M.men if end else M.men.slice(0, _keep(M, A)); var go: Array = M.men.slice(stay.size())
	for q in stay: if q.ord.has("trip"): q.ord.erase("trip") # they are ordinary soldiers with an order to stay there
	M.men = []; var nx := now(M)
	if end or nx.is_empty(): _over(M, true); tell("%s is finished: %s is ours, %d soldiers stay there" % [name(M), s.p.n, stay.size()], GOOD); return
	g.tr.call_up(go, A); tell("%s: %s is ours%s. Next: %s" % [name(M), s.p.n, ", %d soldiers stay" % stay.size() if not stay.is_empty() else "", nx.p.n], GOOD); _phase(M, "board")
func _board(M: Dictionary, A: Array) -> void: # the others come back on board
	var W := A.filter(func(u): return u.job.has("seat")); if not W.is_empty() and M.t < BOARD: return
	for u in W: g.tr.call_off(u); u.ord = {}
	var s := now(M); if not s.is_empty() and not s.base and not picks(s) and (_aboard(A) < _seats(A) * SHORT if M.full else _aboard(A) == 0): M.base = source(A[0], M); _phase(M, "load"); tell("%s: only %d of %d seats taken, fetching more soldiers at %s" % [name(M), _aboard(A), _seats(A), M.base.get("n", "the base")]); return
	_phase(M, "take")
func _again(M: Dictionary, A: Array, s: Dictionary) -> void: # it was not enough: back for more
	M.tries += 1; if M.tries > TRIES: _over(M, false); tell("%s gave up: %s was too strong %d times" % [name(M), s.p.n, TRIES + 1], BAD); return
	M.base = source(A[0], M); _phase(M, "load"); tell("%s: %s still holds out, fetching more soldiers at %s" % [name(M), s.p.n, M.base.get("n", "the base")], BAD)
func _over(M: Dictionary, done: bool) -> void: # done: it worked, so they land or fly home; otherwise they wait in the air
	runs.erase(M); if is_same(cur, M): cur = draft
	for q in M.men: if q.ord.has("trip"): q.ord.erase("trip")
	for u in M.crew:
		if u.job.has("seat"): g.tr.call_off(u); u.ord = {}
		if away(u): u.ord.prev = {}; continue
		if M.home and done: var b: Dictionary = g.tr.home_base(u); if not b.is_empty(): _go(M, u, -1000, Vector2(b.x, b.z), true); u.ord.erase("trip"); continue
		if done and u.ord.get("lz", false): u.ord.erase("trip")
		else: g.tr.hold(u)
	for e in g.live: if e.ord.get("esc") != null and M.crew.has(e.ord.esc) and e.type == "heli": e.ord = {}; g.tr.rethink(e)
# ---------------- orders for the helicopters ----------------
func _go(M: Dictionary, u: Ent, at: int, c: Vector2, land: bool) -> void:
	if away(u): return
	var w := _own(M, u)
	if u.ord.get("trip", 0) == M.no and u.ord.at == at:
		if not land or _down(u) or _w2(u).distance_to(Vector2(u.ord.x, u.ord.z)) > 90: w.late = 0.0; return
		w.late += .5; if w.late < 40: return
		w.no.append(Vector2(u.ord.x, u.ord.z)); w.late = 0.0 # something is in the way there: another place
	var p := _pad(M, u, c) if land else c; u.job = {}; u.rtb = false; u.ord = g.tr.order_at(p.x, p.y); u.ord.trip = M.no; u.ord.at = at; u.ord.stay = true; if land: u.ord.lz = true
	g.pick_goal(u); w.t = 0.0
func _pad(M: Dictionary, u: Ent, c: Vector2) -> Vector2: # a free, level place next to the flag or base, on the side it comes from, apart from the others
	var a0 := (_w2(u) - c).angle(); var best := c; var bs := 1e18; var P: Array = M.crew.filter(func(e): return e != u and e.ord.get("lz", false)).map(func(e): return Vector2(e.ord.x, e.ord.z)) + _own(M, u).no
	for i in 60:
		var q := c + Vector2.from_angle(a0 + (i % 2 * 2 - 1) * ceilf(i % 12 / 2.0) * .5) * (58.0 + 34.0 * (i / 12)); var l: Vector3 = g.col.open(Map.local(q.x, q.y, maxf(0, Map.height(q.x, q.y))), 16.0, true); q = Vector2(l.x + Map.ox, l.z + Map.oz)
		if Map.gh(l) < 1.2 or Map.wet(l) or not Map.in_bounds(l) or P.any(func(o): return o.distance_to(q) < 32) or not g.col.room(l, 15.0, true): continue
		var slope := maxf(absf(Map.gh(l + Vector3(9, 0, 0)) - Map.gh(l - Vector3(9, 0, 0))), absf(Map.gh(l + Vector3(0, 0, 9)) - Map.gh(l - Vector3(0, 0, 9)))); var s := q.distance_to(c) + slope * 25; if s < bs: bs = s; best = q
	return best

# ---------------- for the windows ----------------
func say(u: Ent) -> Array: # for the list of units, [] when it has nothing to do with a flight
	if u.team != tm: return twin.say(u) if twin != null else []
	if u.kin == "inf":
		for M in runs: if M.men.has(u) and not u.ord.has("board"): return ["%s, at %s" % [name(M), now(M).p.n if not now(M).is_empty() else "the flag"], "fight"]
		return []
	var M := of(u); if M.is_empty() or away(u): return []
	var s := now(M); var n := "%s, " % name(M); var on := "%d of %d on board" % [u.cargo.size(), g.tr.seats(u)]; var left := Vector2(u.ord.get("x", _w2(u).x), u.ord.get("z", _w2(u).y)).distance_to(_w2(u))
	if u.job.has("seat"): return [n + "picking up soldiers, " + on, "move"]
	if M.st == "load": return [n + ("loading at %s, " % M.base.get("n", "the base") if left < 100 else "to %s for soldiers, " % M.base.get("n", "the base")) + on, "move"]
	if M.st == "board" or s.is_empty(): return [n + on, "wait"]
	return [n + ("to %s, %s left, %s" % [s.p.n, g.hud.km(left), on] if left > 100 else "waits at %s for its soldiers" % s.p.n), "move" if left > 100 else "wait"]
func how(M: Dictionary, s: Dictionary) -> Array: # [text, 0 to come, 1 now, 2 done] for a stop in the list
	if s.done: return ["loaded" if s.base or s.load else "ours" if s.p.owner == tm else "taken, but lost again", 2]
	if M.no == 0 or not is_same(now(M), s): return ["loads soldiers here" if s.base else _offer(M, s) if picks(s) else "ours already, only leaves guards" if s.p.owner == tm and M.guard > 0 else "ours already, flies on" if s.p.owner == tm else "held by nobody" if s.p.owner < 0 else "held by the enemy", 0]
	var L: Array = M.crew; var on := "%d of %d seats taken" % [_aboard(L), _seats(L)]
	if M.st == "load": return [("loading, " if s.base or is_same(M.base, s.p) else "first loading at %s, " % M.base.get("n", "the base")) + on, 1]
	if M.st == "board": return ["soldiers are getting in again, " + on, 1]
	if not M.men.is_empty(): return ["%d soldiers on the ground, %s" % [M.men.size(), "it is ours" if s.p.owner == tm else "taking it"], 1]
	var far := 1e9; for u in L: far = minf(far, _w2(u).distance_to(Vector2(s.p.x, s.p.z)))
	return ["on the way, %s left, %s" % [g.hud.km(far), on] if far < 1e8 else on, 1]
func _offer(M: Dictionary, s: Dictionary) -> String:
	var n := men_at(s.p, M, true).size(); return "picks up soldiers: %d of %d there get in" % [n, men_at(s.p, {guard = 0}, true).size()] if n > 0 else "new soldiers get in here"
func risk(s: Dictionary) -> bool: # in reach of an air defence this side knows about
	return not s.done and g.awy.danger(tm).any(func(q): return Vector2(q[0], q[1]).distance_to(Vector2(s.p.x, s.p.z)) < q[2])
func eta(L: Array, M: Dictionary) -> Array: # seconds of flying to every stop that is still to come
	if L.is_empty(): return []
	var a := Vector2.ZERO; var v := 1e9; for u in L: a += _w2(u) / L.size(); v = minf(v, u.d.spd)
	var out := []; var s := 0.0
	if M.no == 0 and not M.stops.is_empty() and not first_loads(M) and L.any(loads.bind(M)): var b := _base(L[0], M); if not b.is_empty(): var q := Vector2(b.x, b.z); s += a.distance_to(q) / v; a = q
	for e in M.stops: var q := Vector2(e.p.x, e.p.z); if e.done: out.append(-1.0)
	else: s += a.distance_to(q) / v; a = q; out.append(s)
	return out

# ---------------- saved games and the other PC. f: unit -> number, h: number -> unit or null ----------------
func pack(f: Callable) -> Array: return runs.map(func(M): return [M.no, M.crew.map(f), spec(M), M.st, M.men.map(f), M.base.get("n", ""), M.tries, last, _index(M.base)])
func unpack(L: Array, h: Callable) -> void:
	var no: int = cur.no; runs = []; if no > 0: cur = draft
	for q in L:
		var M := _new(); M.no = q[0]; M.crew = q[1].map(h).filter(func(u): return u != null); read(M, q[2]); M.st = q[3]; M.men = q[4].map(h).filter(func(u): return u != null); M.base = g.points[q[8]] if q.size() > 8 and q[8] >= 0 else _place(true, q[5]); M.tries = q[6]; last = maxi(last, q[7]); runs.append(M)
		if M.no == no: cur = M
