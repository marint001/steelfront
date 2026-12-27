extends RefCounted
# City defence (g.city): Blue holds the cities of its own country for a chosen time. Lost cities can be taken back, enemy land can neither be taken nor entered.
# Mines and factories (`make` in src/js/detail_forts.js) earn supply, and Red goes for them. There is no limit on air defences, see cap() in forts.gd.
# Flags of the other country are only places where Red starts; neutral ones are out of play. Red grows during the match, and so does Blue's own limit.
const TOWN := 1200.0      # metres around a city where defences, mines and factories may stand
const AIR := 5000.0       # aircraft may cross the border this far, a jet cannot turn on the spot
const GROW := .6          # both sides have their full unit limit after this part of the time
const RED := [1.0, 1.3, 1.6] # how many units Red may have for each one of Blue, by difficulty: whoever attacks needs more
const NEAR := 40000.0     # units join an attack on a city this close, others go for the nearest city
const HUNT := 25000.0     # from how far ground units of Red go for a mine or factory
const NO := "In City defence nobody crosses the border"
const BAD := Color(1, .69, .66)
var g; var warn := 0.0; var push := []; var push_t := 0.0 # the cities Red attacks right now, and for how long
func on() -> bool: return g.S.mode == "city" and not g.demo

# ---------------- cities ----------------
func mine(P: Dictionary) -> bool: return P.side == g.side(0)
func ok(P: Dictionary) -> bool: return not on() or mine(P) # is this flag fought over?
func towns() -> Array: return g.points.filter(mine)
func held() -> int: return towns().filter(func(p): return p.owner == 0).size()
func owner(P: Dictionary) -> int: return 0 if mine(P) else 1 if P.side == g.side(1) else -1 # at the start
func endless() -> bool: return int(g.S.hold) <= 0
func left() -> float: return INF if endless() else maxf(0, g.S.hold * 60.0 - g.match_t)
func check() -> void: # the end of the match
	if held() == 0: g.end_match(false)
	elif left() <= 0: g.end_match(true)

# ---------------- the border ----------------
func foe(x: float, z: float) -> bool: return Map.cell(x, z) & 7 == (1 if g.side(1) == "th" else 2)
func deep(x: float, z: float, m := 0.0) -> bool: # on enemy land, and further than m from the border
	if not foe(x, z): return false
	if m > 0: for i in 8: if not foe(x + cos(i * PI / 4) * m, z + sin(i * PI / 4) * m): return false
	return true
func shut(u: Ent, p: Vector3) -> bool: # a unit of Blue may not be there
	return u.team == 0 and on() and deep(p.x + Map.ox, p.z + Map.oz, AIR if u.cls == "air" else 0.0)
func bans(u: Ent, p: Vector3) -> bool: return shut(u, p) and not shut(u, u.pos) # steering: not over the border
func no(u: Ent, p: Vector3) -> bool: return u.team == 0 and on() and u.cls == "air" and deep(p.x + Map.ox, p.z + Map.oz, AIR) # a target too far on enemy land for an aircraft of Blue
func closed(w: Vector2) -> bool: # an air strike there is not possible: tells the player
	if not on() or not deep(w.x, w.y, AIR): return false
	g.hud.msg(NO, BAD); return true
func ban(t: int) -> int: return 0 if t != 0 or not on() else 1 if g.side(1) == "th" else 2 # the country whose roads a side keeps off
func bars(u: Ent, n: Vector3) -> bool: # a step across the border on the ground
	if u.team != 0 or not on() or not shut(u, n) or shut(u, u.pos): return false
	if u.is_player and warn < g.match_t: warn = g.match_t + 4; g.hud.msg("The border: in City defence you stay in your own country", BAD)
	return true

# ---------------- strength and supply ----------------
func grown() -> float: return clampf(g.match_t / ((120 if endless() else int(g.S.hold)) * 60.0 * GROW), 0, 1) # endless: as in a match of two hours, then it stays at the most
func limit(t: int) -> int:
	var b: float = maxf(.3, g.sites[t].filter(func(s): return s.structs.any(func(e): return e.alive and not e.aux)).size() / float(maxi(1, g.sites[t].size())))
	var first: int = g.S.start if g.S.prog else g.S.size; var n: float = lerpf(first, g.S.size, grown()) * b
	return maxi(1, roundi(n * RED[g.S.diff] if t == 1 else n * (.4 + .6 * held() / float(maxi(1, towns().size())))))
func works(t := 0) -> Array: # mines and factories that stand, working or not
	var L := []; for S in g.fort.places(t): for e in S.structs: if e.alive and e.built and g.fort.items()[e.type].has("make"): L.append(e)
	return L
func made() -> float: # what they earn a second, before the factor for the army size
	var s := 0.0; for e in works(): if not e.out: s += g.fort.items()[e.type].make
	return s
func income(t: int) -> float: return .3 + .04 * g.bri.flow(t) + (made() if t == 0 else .5 * grown())

# ---------------- what Red goes for ----------------
func clear() -> void: push = []; push_t = 0.0; warn = 0.0
func update(dt: float) -> void: # Red gathers against one to three cities at a time, mostly close ones, and then picks others
	push_t -= dt; if push_t > 0 and not push.is_empty() and push.all(func(p): return p.owner != 1): return
	var last := push; push = []; push_t = randf_range(360, 660); var L := []
	for p in towns():
		if p.owner == 1 or p.isl: continue
		var d: float = sqrt(g._near_flag(p.x, p.z, func(f): return f.owner == 1)[1]); L.append([(1 + pow(d / 14000, 2)) * randf_range(.3, 1.0) * (2.0 if last.has(p) else 1.0), p])
	L.sort_custom(func(a, b): return a[0] < b[0]); push = L.slice(0, clampi(roundi(g.tr.team_count(1) / 18.0), 1, 3)).map(func(q): return q[1])
func gather() -> Dictionary: # the place of Red closest to one of these cities: new ground units and helicopters start there
	if push.is_empty(): return {}
	var p: Dictionary = push.pick_random(); var f = g._near_flag(p.x, p.z, func(q): return q.owner == 1)[0]; return {} if f == null else {kind = "flag", n = f.n, x = f.x, z = f.z}
func wave(u: Ent) -> Array: # the attacked city closest to this unit, [] when all are too far
	var L := push.filter(func(p): return g.ppos(p).distance_to(u.pos) < NEAR); L.sort_custom(func(a, b): return g.ppos(a).distance_squared_to(u.pos) < g.ppos(b).distance_squared_to(u.pos)); return L.slice(0, 1)
func raid(u: Ent, r: float) -> Ent: # one of the mines and factories, mostly a close one
	var b: Ent = null; var bd := r
	for e in works(): var d: float = e.pos.distance_to(u.pos) * randf_range(.6, 1.0) * (.7 if e.type == "fact" else 1.0) * (1.6 if e.out else 1.0); if d < bd: bd = d; b = e
	return b
