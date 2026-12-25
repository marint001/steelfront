extends RefCounted
# Missile hunt: Red hides mobile launchers behind the front. They come out, fire at Blue's cities, then drive to a new
# hiding place. Every launch gives away a rough area. Blue wins when all launchers are gone, loses with three cities.
const CITIES := {th = ["Ubon Ratchathani", "Si Sa Ket", "Surin", "Buri Ram", "Sa Kaeo", "Chanthaburi"], kh = ["Battambang", "Sisophon", "Samraong", "Tbeng Meanchey", "Pailin", "Koh Kong"]}
const LOSE := 3
const HIT_R := 1500.0
const ORANGE := Color(1, .62, .2)
var g; var cities: Array = []; var tels: Array = []; var tracks: Array = []; var total := 0; var stopped := 0; var fired := 0; var landed := 0; var late: Array = []
func on() -> bool: return g.S.mode == "hunt" and not g.demo
func clear() -> void: cities = []; tels = []; tracks = []; total = 0; stopped = 0; fired = 0; landed = 0
func left() -> int: return tels.filter(func(L): return L.e.alive).size()
func standing() -> int: return cities.filter(func(c): return c.hp > 0).size()
func wait() -> float: return randf_range(120, 190) * [1.4, 1.0, .75][g.S.diff]

func begin() -> void:
	clear()
	for n in CITIES[g.side(0)]: for t in Map.meta.TOWNS: if t.n == n: cities.append({n = n, x = float(t.x), z = float(t.z), hp = 100.0}); break
	total = clampi(roundi(g.S.size / 16.0) + 2, 3, 8)
	for i in total:
		var s := _far_spot()
		if s == Vector2.INF: continue
		var e: Ent = g.make_unit("tel", 1, _at(s), randf() * TAU, false, -1, g.any_fac(1)); var a: Ent = g.make_unit("aa", 1, _at(s + Vector2(45, 30)), randf() * TAU, false, -1, e.fac)
		for u in [e, a]: u.extra = true
		var L := {e = e, guard = a, st = "hide", t = 50.0 + i * 45.0 + randf() * 20, spot = s, hp = e.hp, since = 0.0}
		tels.append(L); _send(L, s)
	total = tels.size()
func _at(s: Vector2) -> Vector3: return Map.local(s.x, s.y, Map.height(s.x, s.y))
func _send(L: Dictionary, s: Vector2) -> void:
	L.spot = s; L.since = g.match_t; L.e.ord = g.tr.order_at(s.x, s.y); g.pick_goal(L.e)
	if L.guard.alive: L.guard.ord = g.tr.order_at(s.x + 45, s.y + 30); g.pick_goal(L.guard)
func _ok(s: Vector2, wood: bool) -> bool: # flat, dry, on Red's side, near a road, away from flags
	var c := Map.cell(s.x, s.y)
	if c & 16 == 0 or c & 7 != (1 if g.side(1) == "th" else 2): return false
	var h := Map.height(s.x, s.y)
	if h < 2: return false
	for d in [Vector2(30, 0), Vector2(-30, 0), Vector2(0, 30), Vector2(0, -30)]: var q: float = Map.height(s.x + d.x, s.y + d.y); if absf(q - h) > 6 or q < 1: return false
	if wood and Map.cover(s.x, s.y, 0) < .35: return false
	for p in g.points: if Vector2(p.x, p.z).distance_to(s) < 6000: return false
	return not Map.nearest_road(s.x, s.y, 1500).is_empty()
func _far_spot() -> Vector2:
	for i in 900:
		var s := Vector2(randf_range(-Map.hx, Map.hx), randf_range(-Map.hz, Map.hz)); var gap := 60000.0 if i < 300 else 35000.0 if i < 600 else 12000.0
		if not _ok(s, i < 600) or tels.any(func(L): return L.spot.distance_to(s) < gap): continue
		if g.points.any(func(p): return p.owner == 0 and Vector2(p.x, p.z).distance_to(s) < 13000): continue
		if cities.any(func(c): return Vector2(c.x, c.z).distance_to(s) < 220000): return s
	return Vector2.INF
func _next_spot(from: Vector2) -> Vector2:
	for i in 80:
		var a := randf() * TAU; var s := from + Vector2(cos(a), sin(a)) * randf_range(2000, 6000)
		if _ok(s, i < 40): return s
	return from

func update(dt: float) -> void:
	for L in tels:
		var e: Ent = L.e
		if not e.alive: continue
		L.t -= dt; var spooked: bool = e.hp < L.hp - 1; L.hp = e.hp; e.stealth = .35 if L.st == "hide" else 1.0
		match L.st:
			"hide":
				if spooked: _move(L)
				elif L.t <= 0: L.st = "erect"; L.t = 18.0
			"erect":
				e.erect = 1.48 * clampf(1 - L.t / 15.0, 0, 1)
				if L.t <= 0: _launch(L); L.st = "pack"; L.t = 15.0
			"pack":
				e.erect = 1.48 * clampf(L.t / 12.0, 0, 1)
				if L.t <= 0: e.erect = 0; _move(L)
			"move":
				var d := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(L.spot)
				if d < 60 or g.match_t - L.since > 700: # arrived, or stuck: hide right there
					if d >= 60: _send(L, Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz))
					L.st = "hide"; L.t = wait()
	tracks = tracks.filter(func(q): return g.match_t - q.t0 < 240)
func _move(L: Dictionary) -> void: L.st = "move"; _send(L, _next_spot(Vector2(L.e.pos.x + Map.ox, L.e.pos.z + Map.oz)))
func _launch(L: Dictionary) -> void:
	var e: Ent = L.e; var at := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); var C := cities.filter(func(c): return c.hp > 0 and Vector2(c.x, c.z).distance_to(at) < 260000)
	if C.is_empty(): return
	C.sort_custom(func(a, b): return Vector2(a.x, a.z).distance_to(at) < Vector2(b.x, b.z).distance_to(at)); var c: Dictionary = C[0] if randf() < .5 else C[randi() % C.size()]
	var w: Dictionary = g.W[e.d.msl].duplicate(); w.loftMax = 26000.0; var z: Array = e.m.mz[0]; e.node.position = e.pos; e.node.basis = Basis(Quaternion(Vector3.UP, e.up)) * Basis(Vector3.UP, e.yaw); e.m.pivot.rotation.x = -e.erect; var mp: Vector3 = z[0].global_transform * z[1]
	var to: Vector3 = Map.local(c.x + randf_range(-350, 350), c.z + randf_range(-350, 350)); to.y = Map.ghw(to); var d := to.distance_to(mp)
	var p: Dictionary = g._proj(w, e, 1, mp, g.art.tube(z) * 80, "missile", d * 1.6 / w.spd + 90); p.trail = true; p.turn = w.turn; p.mx = w.spd; p.spd = 80.0; p.loft = w.loft; p.tpt = to; p.city = c; fired += 1; p.born = g.match_t; p.eta = eta(p)
	g.fx.boom(e.pos, 5); g.fx.sfx("launch", mp)
	for k in 14: g.fx.emit(0, e.pos + Vector3(0, 1, 0), g.fx.rv(9) + Vector3(0, 2, 0), 5, 2, 9, Color(.85, .83, .78, .6), 1.4, .5)
	# the flash is seen from space; a radar or an aircraft in range narrows the area down
	var near: bool = g.live.any(func(u): return u.team == 0 and (u.type == "radar" or u.dom == "jet" or u.dom == "sea") and u.pos.distance_to(e.pos) < 60000)
	var r := 1800.0 if near else 3500.0; var a := randf() * TAU; var o := at + Vector2(cos(a), sin(a)) * r * sqrt(randf()) * .85
	tracks.append({x = o.x, z = o.y, r = r, t0 = g.match_t, city = c.n}); g.hud.msg("LAUNCH DETECTED · %s in %d s" % [c.n, eta(p)], ORANGE); g.fx.beep(950)
func eta(p: Dictionary) -> int: return ceili(p.pos.distance_to(p.tpt) * 1.12 / p.mx)
func inbound(c: Dictionary) -> int: # seconds until the next missile, or -1
	var b := -1
	for p in g.projs: if p.city == c and not p.dead: var s := eta(p); if b < 0 or s < b: b = s
	return b
func arrived(p: Dictionary) -> void:
	var c: Dictionary = p.city; p.city = null; var q: Vector3 = Map.local(c.x, c.z, p.pos.y)
	if q.distance_to(p.pos) > HIT_R or c.hp <= 0: return
	if p.has("born"): late.append(int(g.match_t - p.born - p.eta))
	c.hp = maxf(0, c.hp - 25); landed += 1; g.fx.boom(p.pos, 34)
	g.wr.smoke(p.pos, 120.0)
	g.hud.msg("%s HAS FALLEN" % c.n.to_upper() if c.hp <= 0 else "%s hit · %d%% left" % [c.n, c.hp], g.TEAMCSS[1])
	if cities.size() - standing() >= LOSE and g.state != "end": g.end_match(false)
func intercepted(p: Dictionary, by: Ent) -> void: stopped += 1; g.hud.msg("%s stopped the missile for %s" % [by.d.n, p.city.n], g.TEAMCSS[0]); p.city = null
func killed(e: Ent, by) -> void:
	for L in tels: if L.e == e: g.hud.msg("LAUNCHER DESTROYED%s · %d left" % [" by you" if by and by.is_player else "", left()], Color(.62, .96, .62))
	if left() == 0 and g.state != "end": g.end_match(true)
# somewhere for Blue's own AI to look, or INF
func lead(u: Ent) -> Vector3:
	if tracks.is_empty() or u.dom == "sea" or g.tr.seats(u) > 0: return Vector3.INF
	var b: Dictionary = {}; var bd := 1e18
	for q in tracks: var d: float = Map.local(q.x, q.z).distance_to(u.pos); if d < bd: bd = d; b = q
	if bd > (15000.0 if u.dom == "ground" else 90000.0): return Vector3.INF
	var a := randf() * TAU; var p: Vector3 = Map.local(b.x + cos(a) * b.r * randf(), b.z + sin(a) * b.r * randf()); p.y = Map.ghw(p); return p
