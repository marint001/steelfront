extends RefCounted
# Loadouts of jets, bombers and ships. The tables are in src/js/loads.js; "mix" is the unit's own weapon list.
const KINDS := {jet = "Fighters", bomber = "Bombers", ship = "Ships", cas = "Attack planes", lfgt = "Light fighters", hfgt = "Heavy fighters", f22 = "F-22s", f18 = "F/A-18s", sbomb = "Supersonic bombers"}
const EMIT := ["radar", "sam", "ciws", "pd", "abm", "msl", "rdo", "rdn", "jmst", "aa", "dradar", "jam", "ship", "rds", "wtow"] # they radiate, so anti-radar missiles find them
const ODDS := {f22 = {mix = .7, a2g = .2, guided = .1}, f18 = {mix = .3, glide = .1, a2a = .25, a2g = .25, sead = .15, ship = .05}, cas = {mix = .55, glide = .3, a2g = .45}, lfgt = {mix = .3, glide = .15, a2a = .3, a2g = .25, sead = .15}, hfgt = {mix = .25, glide = .15, a2a = .5, a2g = .25}, sbomb = {mix = .35, glide = .2, bomb = .25, guided = .15, ship = .1, land = .25, giant = .12}, jet = {mix = .3, glide = .15, a2a = .3, a2g = .25, sead = .15}, bomber = {mix = .35, glide = .2, bomb = .25, guided = .15, ship = .1, land = .25, giant = .12}, ship = {mix = .5, air = .2, land = .15, ship = .15}} # what the AI picks
var g; var sel := {}; var made := {} # sel: what the player chose, by unit type
func table(ty: String, f: String, gen: int) -> Dictionary: return Map.meta.LOADS.sets.get(f, {}).get(ty + ("_old" if gen == 0 else ""), {})
func options(ty: String, f: String, gen: int) -> Array: var S := table(ty, f, gen); return [] if S.is_empty() else ["mix"] + S.keys()
func valid(ty: String, f: String, gen: int, k: String) -> String: return k if table(ty, f, gen).has(k) else "mix"
func ready(t: int, ty: String, f: String, gen: int) -> Array: return options(ty, f, gen).filter(func(k): return project(ty, k) == "" or g.tech.strike_ok(t, project(ty, k), f))
func project(ty: String, k: String) -> String: return g.tech.BIG if k == "giant" else g.sto.PROJECT if k == "land" and ty != "ship" else "" # cruise missiles of bombers and the largest bombs need research
func locked(ty: String) -> Array: var M := mine(ty); return options(ty, g.fac(g.me), maxi(0, g.tech.gen(g.me, ty))).filter(func(k): return not k in M) # exist, but need research first
func needs(ty: String) -> String: # what to research for them, "" when nothing is locked
	return "\n".join(locked(ty).map(func(k): return "%s (%s) needs research first: %s, page Strikes" % [title(k), text(ty, k), g.tech.title(g.me, project(ty, k), false)]))
func title(k: String) -> String: return Map.meta.LOADS.names.get(k, k)
func weapons(ty: String, f: String, gen: int, k: String, own: Array) -> Array: # own: the unit's normal weapons, used for "mix"
	var L: Array = table(ty, f, gen).get(k, []); if L.is_empty(): return own.map(func(q): return g.W[q])
	return L.map(func(q): return g.W[q[0]] if q.size() < 2 else _many(q[0], int(q[1])))
func _many(k: String, n: int) -> Dictionary: # the same weapon with another number on board; more of them take longer to reload
	var id := "%s*%d" % [k, n]
	if not made.has(id): var w: Dictionary = g.W[k].duplicate(); w.rel = w.rel * clampf(float(n) / maxf(1, w.mag), .5, 2.0); w.mag = n; made[id] = w
	return made[id]
func text(ty: String, k: String) -> String: # what the player gets, "4 × AIM-9X · 8 × AIM-120"
	var f: String = g.fac(g.me); var gen: int = maxi(0, g.tech.gen(g.me, ty)); var out := []
	for w in weapons(ty, f, gen, valid(ty, f, gen, k), g.udef(g.me, ty).w): out.append(w.n if w.k in ["bullet", "shell"] else "%d × %s" % [w.mag, w.n])
	return " · ".join(out)
func mine(ty: String) -> Array: return ready(g.me, ty, g.fac(g.me), maxi(0, g.tech.gen(g.me, ty))) # loadouts the player can choose for what the side builds now
func chosen(ty: String) -> String: var k: String = sel.get(ty, "mix"); return k if mine(ty).has(k) else "mix"
func for_ai(t: int, ty: String, f: String, gen: int) -> String:
	var O := ready(t, ty, f, gen); var sum := 0.0; if O.is_empty(): return "mix"
	if not g.live.any(func(e): return e.team != t and e.type in ["ship", "cv"]): O.erase("ship") # nothing to hunt
	for k in O: sum += ODDS[ty].get(k, 0.0)
	var r := randf() * sum
	for k in O: r -= ODDS[ty].get(k, 0.0); if r <= 0: return k
	return "mix"
# ---------------- what they are used against ----------------
func emits(e: Ent) -> bool: return (e.type in EMIT or e.cls == "ship") and not e.out and not g.emc.off(e)
func bombs(u: Ent) -> bool: return u.w.any(func(w): return w.k == "bomb")
func bias(u: Ent, e: Ent) -> float: # below 1: rather this target
	match u.kit:
		"sead": return .3 if emits(e) else 1.5
		"a2a": return .5 if e.cls == "air" else 2.0
		"a2g": return .6 if e.cls != "air" else 1.6
		"air": return .6 if e.cls == "air" else 1.0
		"land": return .5 if not e.unit else 1.0
		"ship": return .4 if e.cls == "ship" else 1.4
	return 1.0
func goal(u: Ent) -> Vector3: # where a SEAD flight or an anti-ship bomber goes when it has no target
	var best := Vector3.INF; var bd := 1e18
	if u.kit == "sead" and u.dom == "jet":
		for e in g.live: if not e.unit and e.team != u.team and emits(e): var d: float = e.pos.distance_to(u.pos) * randf_range(.7, 1.4); if d < bd: bd = d; best = e.pos
	elif u.kit == "ship" and g.bmr(u):
		var L: Array = Map.meta.SEA; for i in 12: var q: Array = L[randi() % int(Map.meta.SEA_N)]; var p := Map.local(q[0], q[1]); var d := p.distance_to(u.pos) * randf_range(.7, 1.4); if d < bd and d > 3000: bd = d; best = p
	return best
