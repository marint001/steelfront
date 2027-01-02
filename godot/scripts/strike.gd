extends RefCounted
# Strike plans (g.stk): one order for a whole attack from the air. The player marks the targets and says which planes with which loadout strike and which escort them.
# The game takes planes that stand ready at a base with that loadout and builds the others, waits until all of them are there, flies to the targets in formation,
# drops, and brings everybody home. The window is strike_view.gd (key F6).
# Phases of one strike M: make (planes are built and wait at the hangars), up (they take off and gather), go (in formation), hold (they circle outside the enemy's
# radars until everybody is there, holding.gd), sead (planes with anti-radar missiles go in first), go again with the escorts in front, hit (every plane drops), home.
# Weapons that reach far (standoff.gd) are dropped from here, for everything else a plane gets an ordinary attack order. Escorts use the rules of convoy.gd.
# Any other order of the player takes a plane out of its strike. Exists once for each commander, like flights.gd.
# The game counts by itself (plan): it shares out everything the planes carry among the targets (share), says how many planes that takes (count) and which ones (choose).
# What the player set by hand stays: `own` of a target (bombs), of a wing (number of planes) and of the plan (kinds of planes). `most` of the plan: as many planes as possible.
# Which planes: pick (must go) and skip (stay) are set by the player in the window, for the rest those nearest to the first target are used.
# target: {e, x, z, n = bombs it should get, sent, own, need = hits and losses, ok = is that enough}. wing: {ty, kit, n, esc, own}. The orders given here have stk = number of the strike.
const MOST := 4; const WINGS := 4; const EACH := 8; const TARGETS := 24; const BOMBS := 64 # strikes at once; kinds of planes in one, planes of each; targets; bombs for one target
const REACH := .9          # share of the range at which they drop
const CLOSE := 25000.0     # metres before the target at which planes without far-reaching weapons leave the formation
const GATHER := 9000.0     # metres from the base where they gather, on the way to the target
const VAN := 5000.0        # metres the escorts fly ahead after the holding pattern; those that jam stay with the others
const LATE := {make = 600.0, up = 600.0, hold = 120.0, sead = 180.0, hit = 900.0} # seconds after which it goes on with those who are there
const BAD := Color(1, .69, .66); const GOOD := Color(.62, .96, .62)
var g; var tm := 0; var twin = null
var runs: Array = []; var draft := {}; var cur := {}; var last := 0; var t := 0.0; var air_t := 0.0 # cur: what the window shows
var sig := 0 # what the last share was worked out from
var targets: Array: get = _targets
func _targets() -> Array: return cur.targets
func clear() -> void: sig = 0; runs = []; draft = _new(); cur = draft; last = 0; t = 0.0
func _new() -> Dictionary: return {no = 0, base = "", wings = [], targets = [], crew = [], wing = {}, aim = {}, st = "", t = 0.0, sent = 0, early = false, gx = 0.0, gz = 0.0, all = 0, held = false, H = {}, own = false, most = false, had = {}, pick = [], skip = []}
func name(M: Dictionary) -> String: return "Strike %d" % M.no
func tell(s: String, c := Color(.7, .85, 1)) -> void: g.hq.msg(tm, s, c)

# ---------------- the plan ----------------
func types(guard: bool) -> Array: # planes this side can have now
	return g.ORDER.filter(func(ty): return g.udef(tm, ty).dom == "jet" and g.tech.gen(tm, ty) >= 0 and (g.kind(ty) == "jet" or not guard and g.kind(ty) == "bomber") and not (guard and ty == "cas"))
func kits(ty: String) -> Array: var L: Array = g.ld.mine(ty); return L if not L.is_empty() else ["mix"]
func best_kit(ty: String, guard: bool) -> String:
	var L := kits(ty); for k in (["a2a"] if guard else ["glide", "a2g", "guided", "bomb"]): if L.has(k): return k
	return "mix"
func add_wing(guard: bool) -> void:
	if draft.wings.size() >= WINGS: return
	var L := types(guard); if L.is_empty(): return
	var ty: String = L[0]; for k in (["hfgt", "lfgt", "f18", "jet"] if guard else ["jet", "f18", "lfgt", "hfgt", "cas"]): if L.has(k): ty = k; break
	draft.wings.append({ty = ty, kit = best_kit(ty, guard), n = 2 if guard else 4, esc = guard, own = false})
func usual() -> void: # what a new plan starts with: four planes with bombs and two escorts
	draft.wings = draft.wings.filter(func(w): return types(w.esc).has(w.ty)); for w in draft.wings: if not kits(w.ty).has(w.kit): w.kit = best_kit(w.ty, w.esc)
	if draft.wings.is_empty(): add_wing(false); add_wing(true)
func arms(w: Dictionary) -> Array: return g.ld.weapons(w.ty, g.fac(tm), maxi(0, g.tech.gen(tm, w.ty)), w.kit, g.udef(tm, w.ty).w) # the weapons of one plane
func bomb(w: Dictionary) -> Dictionary: # its strongest weapon against the ground, {} for none
	var b := {}; for q in arms(w): if q.k in ["missile", "bomb"] and q.lock != "air" and not q.anti and not q.arm and (b.is_empty() or q.dmg > b.dmg): b = q
	if b.is_empty(): for q in arms(w): if q.k in ["missile", "bomb", "rocket"] and q.lock != "air": b = q
	return b
func fits(q: Dictionary, e: Ent) -> bool: # can this weapon be used against it?
	if not q.k in ["missile", "bomb"] or q.lock == "air" or q.arm or q.anti and e.cls != "ship": return false
	return true if q.k == "bomb" else not e.unit if g.sto.land(q) else g._fits(q, e)
func force(q: Dictionary, e: Ent) -> float: return q.dmg * Map.meta.DMUL[q.dt][e.cls]
func stock(M: Dictionary) -> Array: # [weapon, how many are on board with the second load they take along]
	var L := []
	for w in M.wings: if not w.esc and w.n > 0: for q in arms(w): if q.k in ["missile", "bomb"] and q.lock != "air" and not q.arm: L.append([q, int(q.mag) * g.ops.loads(q) * w.n])
	return L
func load_(M: Dictionary) -> int: # bombs and missiles all of them carry together, without those that fit none of the targets
	var n := 0; for q in stock(M): if M.targets.is_empty() and not q[0].anti or M.targets.any(func(T): return fits(q[0], T.e)): n += q[1]
	return n
func word(M: Dictionary) -> String: # what they carry
	var L := stock(M).map(func(q): return q[0]); return "bombs" if L.is_empty() or L.any(func(q): return q.k == "bomb" or q.glide) else "missiles"
func best(M: Dictionary, e: Ent) -> float: # what the strongest weapon on board does to it, 0: they have nothing for it
	var b := 0.0; for q in stock(M): if fits(q[0], e): b = maxf(b, force(q[0], e))
	return b
func hits(e: Ent) -> int: # so many of their strongest bomb destroy it, 0: none of them can
	var b := best(cur, e); return 0 if b <= 0 else mini(5, BOMBS) if e.type == "strip" else clampi(ceili(e.d.hp / b), 1, BOMBS) # three craters close a runway
func losses(L: Array) -> Dictionary: # {target: bombs the defences we know of may shoot down there}. Each defence is shared among the targets it covers
	var R := {}; for T in L: R[T.e] = 0.0
	for e in g.live:
		if e.team == tm or not e.alive or e.out or not g.fog.known(e, tm): continue
		var D: Dictionary = g.shd.table(e); if D.is_empty(): continue
		var n := 0.0; var r := 0.0
		for k in ["msl", "near"]: if D.has(k) and not D[k].has("only"): n += D[k].mag * D[k].pk * STOPS; r = maxf(r, D[k].r)
		for q in D.get("guns", []): var G: Dictionary = g.shd.gun(q[0]); if G.p > 0: n += GUN; r = maxf(r, G.r)
		if n <= 0: continue
		var C := L.filter(func(T): return T.e.pos.distance_to(e.pos) < r * .8); for T in C: R[T.e] += n / C.size()
	return R

# ---------------- the game counts ----------------
const STOPS := 4.0; const GUN := 12.0 # magazines a defence empties during one attack; bombs a gun stops. Measured at a base with two guns, an S-400 and a Tor: 40 to 45 cruise missiles; these numbers say 52
func _sig(R: Dictionary) -> int: return hash([draft.wings, draft.base, draft.own, draft.most, draft.pick.map(g.hq.num), draft.skip.map(g.hq.num), draft.targets.map(func(T): return [T.e.id, T.e.alive, T.n if T.own else -1, roundi(R[T.e])]), int(g.sup[tm] / 20), spare().size(), g.cap(tm) - g.tr.team_count(tm) - g.yard.coming(tm)])
func plan() -> void: # called by the window: works it out again when something has changed
	if draft.targets.is_empty(): sig = 0; return
	var R := losses(draft.targets); if _sig(R) == sig: return
	for T in draft.targets: T.loss = R[T.e]
	if not draft.own: choose()
	count(); share(draft); sig = _sig(R)
func share(M: Dictionary, enough := false) -> bool: # gives every target its bombs, all that are on board or only as many as it takes. True: enough for all that can be hit
	var L := stock(M); var Q := []
	for T in M.targets:
		var b := best(M, T.e); var F := []; for i in L.size(): if fits(L[i][0], T.e): F.append(i)
		T.need = minf(BOMBS, ceilf(T.e.d.hp / b) + maxf(1, T.get("loss", 0.0))) if b > 0 else 0.0; T.ok = false; if not T.own: T.n = 0
		if T.e.alive and b > 0: Q.append({T = T, F = F, b = b, w = 0.0, n = 0})
	var uses := []; for i in L.size(): uses.append(Q.filter(func(q): return i in q.F).size())
	for q in Q: q.F.sort_custom(func(a, b): return force(L[a][0], q.T.e) / uses[a] > force(L[b][0], q.T.e) / uses[b]) # first what fits few others and does much
	var open_ := Q.filter(func(q): return q.T.own) + Q.filter(func(q): return not q.T.own); var own := open_.filter(func(q): return q.T.own).size()
	while not open_.is_empty():
		var k := 0; if own == 0: for i in range(1, open_.size()): if open_[i].w / open_[i].T.need < open_[k].w / open_[k].T.need: k = i # the one that lacks most
		var q: Dictionary = open_[k]; var i := -1; for j in q.F: if L[j][1] > 0: i = j; break
		if i < 0 or q.n >= (q.T.n if q.T.own else BOMBS) or enough and not q.T.own and q.w >= q.T.need:
			open_.remove_at(k); if own > 0: own -= 1
		else: L[i][1] -= 1; q.n += 1; q.w += force(L[i][0], q.T.e) / q.b
	for q in Q: q.T.ok = q.w >= q.T.need - .01; if not q.T.own: q.T.n = q.n
	return Q.all(func(q): return q.T.ok)
func room() -> String: # why these planes are too many, "" when they are not
	var A: Array = crew(draft).make; if A.is_empty(): return ""
	if g.tr.team_count(tm) + g.yard.coming(tm) + A.size() > g.cap(tm) * 1.25: return "Not enough room: %d more planes are over the unit limit" % A.size()
	var c := cost(A); return "Needs %d supply, you have %d" % [c, int(g.sup[tm])] if c > g.sup[tm] else ""
func count() -> void: # as many planes as it takes, or as many as possible
	var W: Array = draft.wings.filter(func(w): return not w.esc and not w.own); if W.is_empty(): return
	for w in W: w.n = 0
	for i in W.size() * EACH:
		var all_ := share(draft, true); if all_ and not draft.most and W.all(func(w): return w.n > 0): return
		var L := W.filter(func(w): return w.n < EACH and (draft.most or w.n == 0 or arms(w).any(func(q): return draft.targets.any(func(T): return T.e.alive and not T.ok and fits(q, T.e))))); if L.is_empty(): return
		L.sort_custom(func(a, b): return a.n < b.n); L[0].n += 1
		if L[0].n > 1 and room() != "": L[0].n -= 1; return
func choose() -> void: # the kinds of planes: what costs least, reaches everything and stays out of the air defence
	var L: Array = draft.targets.filter(func(T): return T.e.alive); var E: Array = draft.wings.filter(func(w): return w.esc); var W := []
	for i in 2: # a second kind for what the first cannot hit
		var w := _cheapest(L); if w.is_empty(): break
		W.append(w); L = L.filter(func(T): return not arms(w).any(func(q): return fits(q, T.e))); if L.is_empty(): break
	if W.is_empty(): return
	for w in W: for o in draft.wings: if not o.esc and o.ty == w.ty and o.kit == w.kit: w.own = o.own; w.n = o.n
	draft.wings = W + E
func _cheapest(L: Array) -> Dictionary:
	var S := spare(); var D: Array = g.awy.danger(tm, 11000.0); var b := {}; var bs := 1e18; if L.is_empty(): return b
	var far := 0.0; for T in L: for q in D: if Vector2(q[0], q[1]).distance_to(Vector2(T.x, T.z)) < q[2]: far = maxf(far, q[2])
	for ty in types(false):
		if places(ty).is_empty() or g.tech.gen(tm, ty) < 0: continue
		for k in kits(ty):
			var w := {ty = ty, kit = k, n = 1, esc = false, own = false}; var A := arms(w); if A.any(func(q): return q.one): continue # the largest bombs only when the player picks them
			var no := 0; var planes := 0.0; var risk := 0.0; var blind := false
			for T in L:
				var q := {}; for x in A: if fits(x, T.e) and (q.is_empty() or force(x, T.e) * x.mag > force(q, T.e) * q.mag): q = x
				if q.is_empty(): no += 1; continue
				var r: float = q.rng * REACH if q.k == "missile" else 9000.0 # metres before the target at which it drops
				planes += (ceilf(T.e.d.hp / force(q, T.e)) + maxf(1, T.get("loss", 0.0))) / (q.mag * g.ops.loads(q)); risk = maxf(risk, 1.0 - .6 * r / far if r < far else 0.0); blind = blind or q.k == "bomb" and not g.bmb.guided(q)
			if no == L.size(): continue
			var n := ceili(planes); var have := S.filter(func(u): return u.type == ty and u.kit == k).size(); var s: float = maxi(0, mini(n, EACH) - have) * float(g.tech.price(tm, ty)) + n + no * 100.0 + maxi(0, n - EACH) * 60.0 + risk * 120.0 + (120.0 if blind else 0.0)
			if s < bs: bs = s; b = w
	return b
func inside(r: Rect2) -> Array: # what this side knows of in a part of the map: what shoots at planes first, then buildings, vehicles and ships, bridges. No soldiers, nothing that flies
	var L: Array = g.live.filter(func(e): return e.team == 1 - tm and e.cls != "air" and e.kin != "inf" and e.dom != "drone" and r.has_point(_w2(e)) and sees(e) and not (tm == 0 and g.city.on() and g.city.deep(e.pos.x + Map.ox, e.pos.z + Map.oz, g.city.AIR))); var rank := func(e: Ent) -> int: return 0 if g.awy.reach(e) > 0 or not g.shd.table(e).is_empty() else 2 if e.unit else 1
	var B := []; for b in Map.br: if b.up and r.has_point(g.bri.mid(b)) and g.bri.serves(b, 1 - tm) and not (tm == 0 and g.city.on() and g.city.deep(g.bri.mid(b).x, g.bri.mid(b).y, g.city.AIR)): B.append(g.bri.proxy(b, 1 - tm)) # the enemy's bridges come last
	L.sort_custom(func(a, b): var x: int = rank.call(a); var y: int = rank.call(b); return x < y or x == y and a.id < b.id); return L + B
func take(L: Array) -> int: # marks all of them; how many are new
	var n := 0
	for e in L:
		if draft.targets.any(func(T): return T.e == e): continue
		if draft.targets.size() >= TARGETS: g.hud.msg("No more than %d targets: %d are left out" % [TARGETS, L.filter(func(q): return not draft.targets.any(func(T): return T.e == q)).size()], BAD); break
		if not add(e.pos.x + Map.ox, e.pos.z + Map.oz, e).is_empty(): n += 1
	return n
func again() -> void: # the button: forget what was set by hand
	draft.own = false; draft.most = false; draft.pick = []; draft.skip = []; for w in draft.wings: w.own = false
	for T in draft.targets: T.own = false
	sig = 0
func add(x: float, z: float, e: Ent) -> Dictionary:
	for T in draft.targets: if T.e == e: more(T, 1); return T
	if draft.targets.size() >= TARGETS: g.hud.msg("No more than %d targets" % TARGETS, BAD); return {}
	if g.city.closed(Vector2(x, z)): return {}
	var T := {e = e, x = x, z = z, n = mini(BOMBS, hits(e) + 1), sent = 0, own = false, need = 0.0, ok = true}; draft.targets.append(T); return T # one more than needed: some are shot down
func more(T: Dictionary, k: int) -> void:
	T.n = mini(BOMBS, T.n + k); T.own = true; if T.n <= 0: draft.targets.erase(T)
func name_(T: Dictionary) -> String: return g.bri.title(T.e) if T.e != null and T.e.type == "bridge" else T.e.d.n + (", " + T.e.site.n if not T.e.unit and T.e.site is Dictionary and T.e.site.has("n") else "") if T.e != null else "Target"
func sees(e) -> bool: return e != null and e.alive and e.team != tm and g.fog.known(e, tm)
func places(ty: String) -> Array: return g.cmd.starts(ty) # airbases and carriers it can start from
func bases() -> Array: # names to choose from in the window
	var L := []; for w in draft.wings: for s in places(w.ty): if not L.has(s.n): L.append(s.n)
	return L
func place(M: Dictionary, ty: String) -> Dictionary: # the chosen base, or the nearest one to the first target
	var L := places(ty); var b := {}; var bd := 1e18; var c := Vector2(M.targets[0].x, M.targets[0].z) if not M.targets.is_empty() else Vector2(g.cmd.x, g.cmd.z)
	for s in L:
		if M.base != "" and s.n == M.base: return s
		var d: float = Vector2(s.x, s.z).distance_to(c); if d < bd: bd = d; b = s
	return b
func parked(u: Ent) -> bool: return u.gnd and absf(u.speed) < 2 and u.op.get("st", "") in ["park", "serve"]
func spare() -> Array: # planes that stand at a base with nothing to do
	return g.live.filter(func(u): return u.team == tm and u.unit and u.alive and u.dom == "jet" and (parked(u) or u.op.has("tow")) and not u.is_player and not u.extra and u.hp > u.d.hp * .5 and (u.ord.is_empty() or u.ord.get("parked", false) and not u.ord.has("stk")))
func crew(M: Dictionary) -> Dictionary: # {use: [[plane, wing number]], make: [[type, wing number]]}
	var S := spare().filter(func(u): return not M.skip.has(u)); var use := []; var make := []; var k := {}; var c := Vector2(M.targets[0].x, M.targets[0].z) if not M.targets.is_empty() else Vector2.INF
	for u in S: k[u] = (0.0 if M.pick.has(u) else 1e9) + (_w2(u).distance_to(c) if c != Vector2.INF else 0.0)
	S.sort_custom(func(a, b): return k[a] < k[b] or k[a] == k[b] and a.id < b.id)
	for i in M.wings.size():
		var w: Dictionary = M.wings[i]; var L := S.filter(func(u): return u.type == w.ty and u.kit == w.kit and u.gen == maxi(0, g.tech.gen(tm, w.ty)) and (M.base == "" or M.pick.has(u) or _at_base(u, M))).slice(0, w.n)
		for u in L: use.append([u, i]); S.erase(u)
		for j in w.n - L.size(): make.append([w.ty, i])
	return {use = use, make = make}
func can(u: Ent) -> bool: # does it fit into a strike?
	return u.gen == maxi(0, g.tech.gen(tm, u.type)) and types(_guards(u)).has(u.type)
func _guards(u: Ent) -> bool: return bomb({ty = u.type, kit = u.kit}).is_empty() # nothing against the ground on board: an escort
func pools() -> Array: # the planes that stand ready, those of one kind at one place together: {ty, kit, at, x, z, L = planes, go = how many of them fly, d = metres to the first target}
	var R := []; var U: Array = crew(draft).use.map(func(q): return q[0]); var P: Array = g.sites[tm].map(func(s): return [s.n, Vector2(s.x, s.z)]); var fit := {}
	for e in g.live: if e.team == tm and e.type == "cv" and e.alive: P.append([e.d.n, _w2(e)])
	for u in spare():
		var f := "%s|%s|%d" % [u.type, u.kit, u.gen]; if not fit.has(f): fit[f] = can(u)
		if not fit[f]: continue
		var b: Array = ["", Vector2.ZERO]; var bd := 1e18; for q in P: var d: float = q[1].distance_to(_w2(u)); if d < bd: bd = d; b = q
		var r := {}; for q in R: if q.ty == u.type and q.kit == u.kit and q.at == b[0]: r = q; break
		if r.is_empty(): r = {ty = u.type, kit = u.kit, at = b[0], x = b[1].x, z = b[1].y, L = [], go = 0, d = 0.0 if draft.targets.is_empty() else b[1].distance_to(Vector2(draft.targets[0].x, draft.targets[0].z))}; R.append(r)
		r.L.append(u); if U.has(u): r.go += 1
	R.sort_custom(func(a, b): return a.d < b.d or a.d == b.d and a.at + a.ty + a.kit < b.at + b.ty + b.kit); return R
func send(r: Dictionary, k: int) -> void: # k more planes of this group go, or k less
	for i in absi(k): if not (_send(r) if k > 0 else _stop(r)): return
func _send(r: Dictionary) -> bool:
	var A := crew(draft); var U: Array = A.use.map(func(q): return q[0]); var u: Ent = null; for q in r.L: if q.alive and not U.has(q): u = q; break
	if u == null: return false
	var w := {}; for i in draft.wings.size(): var q: Dictionary = draft.wings[i]; if q.ty == r.ty and q.kit == r.kit and (w.is_empty() or w.n >= EACH): w = q
	if w.is_empty(): # a new kind of plane, in the place of one that does not fly any more
		var esc_ := _guards(u); w = {ty = r.ty, kit = r.kit, n = 0, esc = esc_, own = true}; var at := -1; for i in draft.wings.size(): if draft.wings[i].n == 0 and (at < 0 or draft.wings[i].esc == esc_): at = i
		if at >= 0: draft.wings[at] = w
		elif draft.wings.size() < WINGS: draft.wings.append(w)
		else: g.hud.msg("No more than %d kinds of planes in one strike. Take one out first" % WINGS, BAD); return false
	var built: bool = A.make.any(func(q): return is_same(draft.wings[q[1]], w)) # it takes the place of one that would have to be built
	if not built and w.n >= EACH: g.hud.msg("No more than %d planes of one kind" % EACH, BAD); return false
	if not built: w.n += 1
	draft.skip.erase(u); draft.pick.append(u); w.own = true; draft.own = draft.own or not w.esc; return true
func _stop(r: Dictionary) -> bool:
	var q := []; for x in crew(draft).use: if r.L.has(x[0]): q = x
	if q.is_empty(): return false
	var w: Dictionary = draft.wings[q[1]]; draft.pick.erase(q[0]); draft.skip.append(q[0]); w.n -= 1; w.own = true; draft.own = draft.own or not w.esc; return true
func _at_base(u: Ent, M: Dictionary) -> bool: var b := place(M, u.type); return not b.is_empty() and Map.local(b.x, b.z).distance_to(u.pos) < 4000
func cost(L: Array) -> int: return L.reduce(func(n, q): return n + g.tech.price(tm, q[0]), 0) if g.tr.use_supply() else 0
func problem() -> String: # why it cannot start, "" when it can
	if runs.size() >= MOST: return "No more than %d strikes at once" % MOST
	if draft.targets.is_empty(): return "Mark at least one target on the map"
	if not draft.wings.any(func(w): return not w.esc and w.n > 0): return "Add planes that strike"
	for w in draft.wings: if not w.esc and w.n > 0 and not arms(w).any(func(q): return draft.targets.any(func(T): return fits(q, T.e))): return "%s with this loadout has nothing against these targets" % g.udef(tm, w.ty).n
	var A := crew(draft); var seen := {}
	for q in A.make:
		if seen.has(q[0]): continue
		seen[q[0]] = 1; var n: String = g.udef(tm, q[0]).n
		if g.tech.gen(tm, q[0]) < 0: return "%s: research it first" % n
		if place(draft, q[0]).is_empty(): return "%s: no airbase it can start from" % n
		var no: String = g.cmd.no_buy(q[0]); if no != "": return "%s: %s" % [n, no]
		var can: int = g.ops.most(tm, q[0]); if can < 999 and g.live.filter(func(u): return u.team == tm and u.type == q[0]).size() + A.make.filter(func(k): return k[0] == q[0]).size() > can: return "%s: only %d at a time" % [n, can]
	return room()
func spec(M: Dictionary) -> Array: return [M.base, M.wings.map(func(w): return [w.ty, w.kit, w.n, w.esc]), M.targets.map(func(T): return [g.hq.num(T.e), T.x, T.z, T.n, T.own]), M.pick.map(g.hq.num), M.skip.map(g.hq.num)]
func order(L: Array) -> bool: # from the PC of the second commander
	draft = _new(); cur = draft; draft.base = str(L[0])
	for q in L[1].slice(0, WINGS): if types(bool(q[3])).has(q[0]): draft.wings.append({ty = q[0], kit = q[1] if kits(q[0]).has(q[1]) else "mix", n = clampi(q[2], 0, EACH), esc = bool(q[3]), own = true})
	for q in L[2].slice(0, TARGETS): var e: Ent = g.hq.foe(q[0], q[1], q[2]); if e != null: var T := add(e.pos.x + Map.ox, e.pos.z + Map.oz, e); if not T.is_empty(): T.n = clampi(q[3], 1, BOMBS); T.own = q.size() > 4 and bool(q[4])
	if L.size() > 4: draft.pick = _mine_of(L[3]); draft.skip = _mine_of(L[4])
	return begin()
func _mine_of(L: Array) -> Array: return L.map(g.hq.own).filter(func(u): return u != null and u.dom == "jet")
func begin() -> bool:
	var no := problem(); if no != "": g.hud.msg(no, BAD); return false
	if g.hq.ask("sortie", [spec(draft)]): _next_plan(); return true
	var A := crew(draft); var M := draft; last += 1; M.no = last; M.st = "make"; M.t = 0.0; _next_plan(); cur = M; runs.append(M)
	var b0 := place(M, M.wings.filter(func(w): return not w.esc)[0].ty); var c := centre(M); var b := Vector2(b0.x, b0.z) if not b0.is_empty() else c; var p := b + (c - b).limit_length(minf(GATHER, b.distance_to(c) * .3))
	if g.awy.danger(tm).any(func(q): return Vector2(q[0], q[1]).distance_to(p) < q[2]): p = b # not where the enemy's missiles reach
	M.gx = p.x; M.gz = p.y
	for q in A.use: join(q[0], M.no, q[1])
	var n := 0; var why := ""
	for q in A.make:
		no = g.cmd.no_buy(q[0]); var s := place(M, q[0]); if no != "" or s.is_empty(): why = no if no != "" else "no base"; continue
		var now: bool = g.ros.instant(q[0]); var had: float = g.sup[tm]
		if not g.yard.begin(tm, q[0], g.fac(tm), M.wings[q[1]].kit, false, s.merged({stk = M.no, wing = q[1]})): why = "not enough supply"; continue
		n += 1; if now: g.yard.jobs[tm][-1].left = 0.0; g.ros.spent(had - g.sup[tm])
	M.all = A.use.size() + n; if M.all == 0: runs.erase(M); cur = draft; tell("%s cannot start: %s" % [name(M), why], BAD); return false
	tell("%s: %s%s%s. They wait until all are ready" % [name(M), "%d planes are being built" % n if n > 0 else "", ", " if n > 0 and not A.use.is_empty() else "", "%d stand ready" % A.use.size() if not A.use.is_empty() else ""])
	if n < A.make.size(): g.hq.feed(tm, "%s: %d planes less, %s" % [name(M), A.make.size() - n, why])
	return true
func _next_plan() -> void: var W: Array = draft.wings.duplicate(true); var o := draft; draft = _new(); draft.wings = W; draft.base = o.base; draft.own = o.own; draft.most = o.most; sig = 0; cur = draft # the same planes again, new targets
func halt(no: int) -> void: # the button: everybody flies home. What is still being built becomes an ordinary plane
	if g.hq.ask("sortie_stop", [no]): return
	for M in runs.duplicate(): if M.no == no and M.st != "home": tell("%s called off, the planes fly home" % name(M)); _phase(M, "home")

# ---------------- who belongs to it ----------------
func of(u: Ent) -> Dictionary:
	for M in runs: if M.wing.has(u): return M
	return {}
func join(u: Ent, no: int, wing: int) -> void: # also called by yard.gd when a plane for a strike is ready
	for M in runs: if M.no == no and M.st != "home": M.crew.append(u); M.wing[u] = clampi(wing, 0, M.wings.size() - 1); u.rest = 0.0; u.rtb = false; _stay(M, u); return
func esc(M: Dictionary, u: Ent) -> bool: return M.wings[M.wing[u]].esc
func _mine(M: Dictionary, x: float, z: float, tgt: Ent = null) -> Dictionary: # an order that belongs to this strike
	var o: Dictionary = g.tr.order_at(x, z, tgt); o.keep = true; o.stk = M.no; if tgt == null: o.done = g.match_t
	return o
func _stay(M: Dictionary, u: Ent) -> void: u.ord = _mine(M, u.pos.x + Map.ox, u.pos.z + Map.oz); u.ord.parked = true; g.pick_goal(u) # at the hangar
func _fly(M: Dictionary, u: Ent, x: float, z: float) -> void: # leaves the hangar; in the air steer() says where to
	if u.ord.get("stk", 0) == M.no and not u.ord.has("parked") and u.ord.tgt == null and u.ord.esc == null: u.ord.x = x; u.ord.z = z; return
	u.ord = _mine(M, x, z); u.tgt = null; u.lk = 0; g.pick_goal(u)
func _cover(M: Dictionary, u: Ent, v: Ent) -> void: # an escort protects v
	if u.ord.get("esc") != null: u.ord.van = VAN if M.held and M.st in ["go", "hit"] and not u.d.has("ecm") else 0.0
	if u.ord.get("esc") == v or u.op.get("st", "") in ["inb", "final", "in", "serve"]: return
	if g.tr.escort(u, v): u.ord.stk = M.no; u.ord.keep = true
func _home(M: Dictionary, u: Ent) -> void: # lands at the nearest base and stays there
	if not u.ord.get("parked", false) or u.ord.get("stk", 0) != M.no: _stay(M, u); u.tgt = null
	M.aim.erase(u); if u.op.is_empty() and not u.gnd: g.ops.home(u)
func _w2(u: Ent) -> Vector2: return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
func flying(u: Ent) -> bool: return not u.gnd and u.op.is_empty()
func strikers(M: Dictionary) -> Array: return M.crew.filter(func(u): return u.alive and not esc(M, u))
func lead(M: Dictionary) -> Ent: # the first one in the air
	for u in M.crew: if u.alive and flying(u) and not esc(M, u): return u
	return null
func coming(M: Dictionary) -> Array: return g.yard.jobs[tm].filter(func(j): return j.get("stk", 0) == M.no)
func open(T: Dictionary) -> bool: return T.e != null and T.e.alive and T.sent < T.n
func centre(M: Dictionary) -> Vector2: # where the formation flies: the first target that is left
	for T in M.targets: if open(T): return Vector2(T.x, T.z)
	return Vector2(M.targets[0].x, M.targets[0].z) if not M.targets.is_empty() else Vector2(M.gx, M.gz)

# ---------------- step by step ----------------
func step(dt: float) -> void: # every step of the battle
	if runs.is_empty(): return
	for M in runs: if M.st == "hit": for u in M.aim.keys(): _drop(M, u)
	air_t -= dt; if air_t <= 0: air_t = 1.0; for M in runs: if M.st in ["up", "go", "hit"]: for u in strikers(M): if flying(u): _defend(u)
	t -= dt; if t > 0: return
	t = .5; for M in runs.duplicate(): _tick(M, .5)
func _phase(M: Dictionary, st: String) -> void: M.st = st; M.t = 0.0; if st != "hit": M.aim = {}
func _tick(M: Dictionary, d: float) -> void:
	for u in M.crew.duplicate():
		if u.alive and not u.is_player and (u.ord.is_empty() or u.ord.get("stk", 0) == M.no): continue
		M.crew.erase(u); M.wing.erase(u); M.aim.erase(u); g.hq.feed(tm, "%s: %s %s" % [name(M), u.d.n, "left it, it has another order" if u.alive else "lost"])
	M.t += d; var C := coming(M); var S := strikers(M); var E: Array = M.crew.filter(func(u): return esc(M, u))
	for T in M.targets: if sees(T.e): T.x = T.e.pos.x + Map.ox; T.z = T.e.pos.z + Map.oz
	if S.is_empty() and M.st != "home" and (C.is_empty() or M.st != "make"): tell("%s is called off: no plane with bombs is left" % name(M), BAD); _phase(M, "home")
	var at := centre(M)
	match M.st:
		"make":
			for u in M.crew: if u.ord.is_empty(): _stay(M, u)
			if C.any(func(j): return j.has("late")): M.early = true # no free hangar for the next one: those who are ready wait in the air
			if M.early: for u in S: _fly(M, u, M.gx, M.gz)
			if M.early and not S.is_empty(): for u in E: _cover(M, u, _ward(S))
			if C.is_empty() or M.t > LATE.make and not S.is_empty(): _phase(M, "up"); tell("%s: %d planes take off" % [name(M), M.crew.size()])
		"up":
			for u in S: _fly(M, u, M.gx, M.gz)
			for u in E: _cover(M, u, _ward(S))
			var v := lead(M); if v == null: return
			if M.crew.all(func(u): return flying(u) and u.pos.distance_to(v.pos) < (1500 if S.has(u) else 5000)) or M.t > LATE.up: _phase(M, "go"); tell("%s: %d planes on the way to %s, %s" % [name(M), M.crew.filter(func(u): return not u.gnd).size(), g.cmd.place(at.x, at.y).get_slice(",", 0), g.hud.km(_w2(v).distance_to(at))])
		"go":
			for u in S: if not u.op.get("st", "") in ["inb", "final", "in", "serve"]: _fly(M, u, at.x, at.y)
			for u in E: _cover(M, u, _ward(S))
			if not M.targets.any(open): tell("%s: nothing left to hit, they fly home" % name(M)); _phase(M, "home"); return
			var v := lead(M); if v == null: if S.all(func(u): return u.op.get("st", "") in ["inb", "final", "in", "serve"]): _phase(M, "home")
			if v == null: return
			if _w2(v).distance_to(at) < _reach(S, at): _phase(M, "hit"); tell("%s: in range, they drop" % name(M)); return
			if not M.held:
				if M.H.is_empty(): M.H = _spot(M, v, S, at)
				if M.H.is_empty(): M.held = true
				elif _w2(v).distance_to(at) < M.H.d + g.hld.NEAR: _phase(M, "hold"); tell("%s: they wait for each other outside the enemy's radars" % name(M))
		"hold", "sead":
			if M.H.is_empty(): M.H = _spot(M, lead(M), S, at) if lead(M) != null else {}
			if M.H.is_empty(): M.held = true; _phase(M, "go"); return
			for u in S: if not u.op.get("st", "") in ["inb", "final", "in", "serve"] and (M.st == "hold" or u.ord.get("tgt") == null or not u.ord.tgt.alive or not _radar_left(u)): _fly(M, u, at.x, at.y)
			for u in E: _cover(M, u, _ward(S))
			if not M.targets.any(open): M.held = true; _phase(M, "go"); return
			if M.st == "hold":
				if not S.all(func(u): return not flying(u) or _w2(u).distance_to(M.H.at) < 14000) and M.t < LATE.hold or M.t < 10: return
				var n := _first(M, S, at); if n > 0: _phase(M, "sead"); tell("%s: %d plane%s with anti-radar missiles go%s in first" % [name(M), n, "" if n == 1 else "s", "es" if n == 1 else ""]); return
			elif M.t < LATE.sead and S.any(func(u): return flying(u) and u.ord.get("tgt") != null): return
			M.held = true; _phase(M, "go"); tell("%s: all together, they go in" % name(M))
		"hit":
			for u in E: _cover(M, u, _ward(S))
			var busy := false; _tally(M)
			for u in S:
				if not flying(u): busy = busy or u.op.get("st", "") in ["taxi", "roll", "climb"]; continue
				if _aim(M, u): busy = true
				else: _home(M, u)
			if not busy or M.t > LATE.hit: _phase(M, "home"); tell("%s: %d bombs dropped, they fly home" % [name(M), M.sent] if M.sent > 0 else "%s: the attack is over, they fly home" % name(M))
		"home":
			for u in S: _home(M, u)
			var A := S.filter(func(u): return not u.gnd and u.op.get("st", "") != "final")
			for u in E:
				if A.is_empty(): _home(M, u)
				else: _cover(M, u, A[0])
			if C.is_empty() and M.crew.all(parked): _over(M)
func _spot(M: Dictionary, v: Ent, S: Array, at: Vector2) -> Dictionary: # where they wait
	var st := 0.0; for u in S: st = maxf(st, u.stealth)
	return g.hld.place(tm, _w2(v), at, g.awy.cruise(v), st)
func _radar_left(u: Ent) -> bool: return range(u.w.size()).any(func(i): return u.w[i].arm and g.sto.left(u, i) > 0)
func _first(M: Dictionary, S: Array, at: Vector2) -> int: # planes with anti-radar missiles attack the air defence around the target. How many go
	var R: Array = g.awy.mem[tm].keys().filter(func(e): return e.alive and e.type in g.ld.EMIT and _w2(e).distance_to(at) < g.awy.mem[tm][e][2] + 15000); R.sort_custom(func(a, b): return _w2(a).distance_squared_to(at) < _w2(b).distance_squared_to(at)); var n := 0
	if R.is_empty(): return 0
	for u in S: if flying(u) and _radar_left(u): var e: Ent = R[n % R.size()]; u.ord = _mine(M, e.pos.x + Map.ox, e.pos.z + Map.oz, e); u.tgt = null; u.lk = 0; g.pick_goal(u); n += 1
	return n
func _ward(S: Array) -> Ent: # whom the escorts protect: the one in front, or the first one at the hangars
	for u in S: if flying(u): return u
	for u in S: if not u.gnd: return u
	return S[0]
func _reach(S: Array, at: Vector2) -> float: # metres before the target at which they leave the formation
	var r := 0.0
	for u in S: for T in cur_targets(u): var i: int = g.sto.pick(u, T.e); r = maxf(r, u.w[i].rng * REACH + 1500 if i >= 0 else CLOSE)
	return r if r > 0 else CLOSE
func cur_targets(u: Ent) -> Array: return of(u).targets.filter(open)
func _aim(M: Dictionary, u: Ent) -> bool: # its next target; false when there is nothing more to do for it
	var old: Dictionary = M.aim.get(u, {}); var o = u.ord.get("tgt"); if not old.is_empty() and open(old) and g.sto.pick(u, old.e) >= 0: return true
	M.aim.erase(u); if o != null and o.alive and _armed(u, o): # it is attacking, until that target has its share
		if not M.targets.any(func(T): return T.e == o and T.sent >= T.n) and not _falls(u, o) or not M.targets.any(func(T): return T.e != o and open(T) and sees(T.e) and _armed(u, T.e) and not _falls(u, T.e)): return true
	var b := {}; var bs := 1e18; var far := false
	for T in M.targets:
		if not open(T) or not sees(T.e): continue
		var f: bool = g.sto.pick(u, T.e) >= 0; if not f and (not _armed(u, T.e) or _falls(u, T.e)): continue
		var s: float = (T.sent + M.aim.values().filter(func(q): return is_same(q, T)).size() + M.crew.filter(func(q): return q.ord.get("tgt") == T.e).size()) / float(T.n); if s < bs: bs = s; b = T; far = f # shared out among all of them
	if b.is_empty(): # its share is dropped: what is left goes to those that still stand, not to those with a number set by hand
		for T in M.targets: if T.e != null and T.e.alive and not T.own and T.n < BOMBS and sees(T.e) and (g.sto.pick(u, T.e) >= 0 or _armed(u, T.e)) and T.sent / maxf(1, T.need) < bs: bs = T.sent / maxf(1, T.need); b = T
		if b.is_empty(): return false
		b.n = maxi(b.n, b.sent) + 1; far = g.sto.pick(u, b.e) >= 0
	if far: _fly(M, u, b.x, b.z); M.aim[u] = b
	else: u.ord = _mine(M, b.x, b.z, b.e); u.tgt = null; u.lk = 0; g.pick_goal(u)
	return true
func _bombs(u: Ent) -> int: # guided and other bombs that need an ordinary attack
	var n := 0; for i in u.w.size(): if u.w[i].k == "bomb": n += g.sto.left(u, i)
	return n
func _armed(u: Ent, e: Ent) -> bool: return e.cls != "air" and _bombs(u) > 0 or g.sup_.armed(u, e)
func quota(u: Ent, e: Ent) -> int: # its whole share falls in one attack: some are shot down, and a base is repaired while the planes come back. 0: no strike plan
	if not u.ord.has("stk"): return 0
	if u.team != tm: return twin.quota(u, e) if twin != null else 0
	var M := of(u); if not M.is_empty(): for T in M.targets: if T.e == e: return T.n
	return 0
func _falls(u: Ent, e: Ent) -> bool: # enough guided bombs are on their way to it already
	var i: int = g.bmb.pick(u, e); return i >= 0 and g.bmb.enough(u, e, u.w[i])
func _tally(M: Dictionary) -> void: # bombs dropped in ordinary attacks belong to the target too
	for u in strikers(M):
		var n := _bombs(u); var o = u.ord.get("tgt"); var had: int = M.had.get(u, n); M.had[u] = n; if n >= had or o == null: continue
		for T in M.targets: if T.e == o: T.sent += had - n; M.sent += had - n
func _drop(M: Dictionary, u: Ent) -> void:
	var T: Dictionary = M.aim[u]; if not u.alive or not flying(u) or not open(T) or not sees(T.e): return
	var e: Ent = T.e; var i: int = g.sto.pick(u, e); if i < 0 or not g.ready_w(u, i): return
	var w: Dictionary = u.w[i]; var p: Vector3 = e.center(); var to := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z)
	if to.length() > w.rng * .95 or Vector3(u.fwd.x, 0, u.fwd.z).angle_to(to) > g.sto.cone(w) or not g.can_hit(w, e): return
	if g.fire(u, i, p, e if w.lock != "" else null): T.sent += 1; M.sent += 1; _aim(M, u)
func _defend(u: Ent) -> void: # an air-to-air missile at an enemy in front of it, without leaving its course
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if w.k != "missile" or w.lock != "air" or not g.ready_w(u, i): continue
		for e in g.live:
			if e.team == tm or not e.unit or e.cls != "air" or g.spotted[tm].get(e, 0.0) < g.match_t: continue
			var d: Vector3 = e.center() - u.pos; if d.length() < w.rng * .6 and u.fwd.angle_to(d) < .6 and g.can_hit(w, e) and not g.shot_at(e, tm): g.fire(u, i, e.center(), e); return
func _over(M: Dictionary) -> void:
	runs.erase(M); if is_same(cur, M): cur = draft
	for u in M.crew: u.ord.erase("stk") # they stay at their hangar, ready for the next strike or another order
	var k: int = M.targets.filter(func(T): return not T.e.alive).size(); tell("%s is over: %d of %d targets destroyed, %d of %d planes are back" % [name(M), k, M.targets.size(), M.crew.size(), M.all], GOOD if k == M.targets.size() else Color(1, .9, .6))

# ---------------- flying ----------------
func flies(u: Ent) -> bool: # does it steer by the plan? Then it looks for no target by itself
	if not u.ord.has("stk") or u.ord.tgt != null or u.ord.esc != null: return false
	if u.team != tm: return twin != null and twin.flies(u)
	var M := of(u); return not M.is_empty() and M.st != "home" and not esc(M, u) and not u.ord.has("parked")
func first(u: Ent) -> Ent: # the plane its formation follows
	if u.team != tm: return twin.first(u) if twin != null else null
	var M := of(u); return null if M.is_empty() else lead(M)
func steer(u: Ent) -> Vector3: # called by ai_jet
	if u.team != tm: return twin.steer(u)
	var M := of(u)
	if M.st == "hit":
		var T: Dictionary = M.aim.get(u, {}); var i: int = g.sto.pick(u, T.e) if not T.is_empty() and T.e.alive else -1; u.throttle = .8
		if i < 0: return g.awy.hold(u, u.fwd)
		var w: Dictionary = u.w[i]; var p := Map.local(T.x, T.z); var to := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z); var R: float = w.rng * REACH
		if to.length() > R: u.throttle = 1.0; return g.awy.hold(u, g.awy.next(u, p) - u.pos)
		if u.rel[i] > 0 or u.ammo[i] <= 0: return g.sto.away(u, p, R)
		u.throttle = g.bmb.pace(u, false) if w.glide else .7; return g.awy.hold(u, g.sto.aside(u, w, to))
	if M.st in ["hold", "sead"] and not M.H.is_empty(): return g.hld.track(u, M.H, maxi(0, strikers(M).find(u)))
	var v := lead(M); if v != null and v != u: return _form(M, u, v)
	if M.st == "go": # the first one waits for the others
		var at := centre(M); var last_ := 0.0; for q in M.crew: if q != u and flying(q): last_ = maxf(last_, q.pos.distance_to(u.pos))
		u.throttle = .85 if last_ < 2500 else .6; return g.awy.hold(u, g.awy.next(u, Map.local(at.x, at.y)) - u.pos)
	u.throttle = .5; return _circle(u, Map.local(M.gx, M.gz), 3000.0)
func _circle(u: Ent, c: Vector3, r: float) -> Vector3:
	var q := Vector3(c.x - u.pos.x, 0, c.z - u.pos.z); var d := maxf(1, q.length()); q /= d; if d > r * 3: u.throttle = .9
	return g.awy.hold(u, (Vector3(q.z, 0, -q.x) + q * clampf((d - r) / 900, -1, 4)).normalized())
func _form(M: Dictionary, u: Ent, v: Ent) -> Vector3: # its place beside and behind the first one, like an escort (convoy.gd)
	var k: int = maxi(0, M.crew.filter(func(q): return q != v and q.alive and not esc(M, q)).find(u)); var s := 1.0 if k % 2 == 0 else -1.0; var row := k / 2 + 1
	var f := Vector3(v.fwd.x, 0, v.fwd.z).normalized(); var side := Vector3(f.z, 0, -f.x); var to := Vector3(v.pos.x - u.pos.x, 0, v.pos.z - u.pos.z) + side * s * 160.0 * row - f * 140.0 * row
	return g.cvy.follow(u, v, to, maxf(g.awy.with(u, v.pos.y - 30.0 * row), Map.ghw(u.pos) + 350) - u.pos.y)

# ---------------- for the windows ----------------
func say(u: Ent) -> Array: # for the list of units, [] when it has nothing to do with a strike
	if u.team != tm: return twin.say(u) if twin != null else []
	var M := of(u); if M.is_empty(): return []
	var n := name(M); if M.st == "make" and parked(u): var c := coming(M).size(); return ["%s, waits for %d more plane%s" % [n, c, "" if c == 1 else "s"] if c > 0 else "%s, ready" % n, "wait"]
	if not u.op.is_empty() or M.st == "home": return []
	if esc(M, u): return ["%s, escort" % n, "move"]
	if M.st in ["make", "up"]: return ["%s, gathers with the others" % n, "move"]
	if M.st in ["hold", "sead"]: return ["%s, waits outside the enemy's radars" % n, "wait"]
	var at := centre(M); return ["%s, %s" % [n, "attacks" if M.st == "hit" else "%s to the target" % g.hud.km(_w2(u).distance_to(at))], "fight" if M.st == "hit" else "move"]
func state(M: Dictionary) -> String: # one line for the window
	var S := strikers(M); var v := lead(M)
	match M.st:
		"make": var C := coming(M); var s := 0.0; for j in C: s = maxf(s, j.left); return "%d of %d planes are ready, the last one in %d s." % [M.crew.size(), M.crew.size() + C.size(), ceili(s)] if not C.is_empty() else "All planes are ready."
		"up": return "They take off and gather: %d of %d in the air." % [M.crew.filter(func(u): return not u.gnd).size(), M.crew.size()]
		"go": var at := centre(M); return "On the way in formation, %s left." % g.hud.km(_w2(v).distance_to(at)) if v != null else "On the way."
		"hold": return "They circle outside the enemy's radars until everybody is there."
		"sead": return "The planes with anti-radar missiles attack the air defence, the others wait outside."
		"hit": return "They attack: %d bombs dropped." % M.sent
	return "On the way home: %d of %d have landed." % [M.crew.filter(func(u): return u.gnd).size(), M.crew.size()] if not S.is_empty() else "On the way home."

# ---------------- saved games and the other PC. f: unit -> number, h: number -> unit or null ----------------
func pack(f: Callable) -> Array:
	return runs.map(func(M): return [M.no, M.base, M.wings.map(func(w): return [w.ty, w.kit, w.n, w.esc]), M.targets.map(func(T): return [g.bri.SAVED if T.e.type == "bridge" else f.call(T.e), snappedf(T.x, 1), snappedf(T.z, 1), T.n, T.sent, T.own, snappedf(T.need, .1)]), M.crew.map(func(u): return [f.call(u), M.wing[u]]), M.st, M.sent, M.early, M.gx, M.gz, M.all, last, M.held])
func unpack(L: Array, h: Callable) -> void:
	var no: int = cur.no; runs = []; if no > 0: cur = draft
	for q in L:
		var M := _new(); M.no = q[0]; M.base = q[1]; M.wings = q[2].map(func(w): return {ty = w[0], kit = w[1], n = w[2], esc = w[3], own = true}); M.st = q[5]; M.sent = q[6]; M.early = q[7]; M.gx = q[8]; M.gz = q[9]; M.all = q[10]; last = maxi(last, q[11]); M.held = q.size() > 12 and q[12]
		for T in q[3]: var e: Ent = g.bri.at(T[1], T[2], 1 - tm) if T[0] == g.bri.SAVED else h.call(T[0]); if e != null: M.targets.append({e = e, x = T[1], z = T[2], n = T[3], sent = T[4], own = T[5] if T.size() > 5 else true, need = T[6] if T.size() > 6 else 1.0, ok = true})
		for k in q[4]: var u: Ent = h.call(k[0]); if u != null: M.crew.append(u); M.wing[u] = k[1]
		runs.append(M); if M.no == no: cur = M
