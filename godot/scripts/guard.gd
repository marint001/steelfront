extends RefCounted
# Intruders: enemy ground forces and helicopters that a side sees inside its own country, or close to a place it holds. Units that have nothing better to do
# drive or fly there and fight them, also when only a spy drone or a watchtower sees them. An order of the player always comes first: only units without
# one are sent, and none at all under Strict. The order made here has `guard` set (Ent.ord.guard); it ends when the enemy is dead or out of sight.
const EVERY := 3.0; const NEAR := 9000.0  # seconds between two looks; metres around a flag or base, on either side of the border
const FAR := {ground = 30000.0, heli = 60000.0, jet = 90000.0, inf = 4000.0} # how far away a unit may be to be sent
const PART := .4        # of the units that can fight on the ground, no more go
const LOST := 40.0      # seconds without seeing it before they give up
const SAY := 60.0
var g; var t := 0.0; var turn := 0; var seen := {}; var said := [-1e9, -1e9]; var last := "" # seen: enemy -> match time; last: the latest report, for tests
func clear() -> void: t = 0.0; turn = 0; seen = {}; said = [-1e9, -1e9]; last = ""
func home(tm: int, p: Vector3) -> bool: return Map.cell(p.x + Map.ox, p.z + Map.oz) & 7 == (1 if g.side(tm) == "th" else 2)
func dist(tm: int, p: Vector3) -> float: # metres to the nearest place the side holds
	var x := p.x + Map.ox; var z := p.z + Map.oz; var b := 1e18
	for q in g.points: if q.owner == tm: b = minf(b, Vector2(q.x - x, q.z - z).length_squared())
	for s in g.sites[tm]: if g.fort.stands(s): b = minf(b, Vector2(s.x - x, s.z - z).length_squared())
	return sqrt(b)
func danger(tm: int, e: Ent) -> bool: return e.alive and e.unit and e.team != tm and e.in_v == null and e.type != "tel" and not e.gnd and (e.dom == "ground" or e.dom == "heli") and g.drn.known(e, tm)
func fights(u: Ent, e: Ent) -> bool:
	if not (u.kin in ["tank", "hmv", "inf"] or u.type in ["apc", "heli", "cas", "scout", "snip"] or g.kind(u.type) in ["cas", "heli"]): return false
	return g.ai_weapon(u, e, 500.0, true, false) >= 0 and not (e.cls == "armor" and u.kin in ["hmv"] and u.type != "apc" and g.kind(u.type) != "apc")
func idle(u: Ent) -> bool: return u.unit and u.alive and not u.is_player and not u.extra and u.in_v == null and u.ride == null and u.fall.is_empty() and u.job.is_empty() and not u.rtb and u.ord.is_empty() and u.cargo.is_empty() and u.hp > u.d.hp * .5 and not (u.dom == "jet" and (u.gnd or not u.op.is_empty()))
func sent(tm: int, e: Ent) -> int: return g.live.filter(func(u): return u.team == tm and u.alive and u.ord.get("guard", false) and u.ord.tgt == e).size()
func update(dt: float) -> void:
	t -= dt; if t > 0 or g.hunt.on(): return
	t = EVERY / 2; turn = 1 - turn; look(turn)
func look(tm: int) -> void:
	for u in g.live: # who is sent and may stop
		if u.team != tm or not u.ord.get("guard", false): continue
		var e: Ent = u.ord.tgt; if danger(tm, e): seen[e] = g.match_t
		if not e.alive or g.match_t - seen.get(e, 0.0) > LOST or g.autonomy(tm) == 0 or not (home(tm, e.pos) or dist(tm, e.pos) < NEAR * 1.6): u.ord = {}; g.tr.rethink(u)
	for e in seen.keys(): if not e.alive or g.match_t - seen[e] > LOST * 2: seen.erase(e)
	if g.autonomy(tm) == 0: return
	var L := []; var out := 0; var army := 0
	for e in g.live:
		if e.team == tm: if e.unit and e.alive and e.dom in ["ground", "heli"] and not e.extra: army += 1; out += int(e.ord.get("guard", false))
		if not danger(tm, e): continue
		var d := dist(tm, e.pos); if d < NEAR or home(tm, e.pos): L.append([d, e])
	L.sort_custom(func(a, b): return a[0] < b[0]); var most := maxi(2, int(army * PART)); var went := []; var where := {}
	for q in L.slice(0, 12):
		var e: Ent = q[1]; var want := (2 if e.cls == "armor" else 1) - sent(tm, e)
		if want <= 0 or out >= most: continue
		var C := []
		for u in g.live:
			if u.team != tm or not idle(u) or not fights(u, e) or g.city.shut(u, e.pos): continue
			var d: float = u.pos.distance_to(e.pos); if d > FAR["inf" if u.kin == "inf" else u.dom]: continue
			if u.dom == "ground" and g.nav.isle(u.pos.x + Map.ox, u.pos.z + Map.oz) != g.nav.isle(e.pos.x + Map.ox, e.pos.z + Map.oz): continue
			C.append([d / maxf(5, u.d.spd) * (1.4 if u.tgt != null and u.tgt.alive else 1.0), u])
		C.sort_custom(func(a, b): return a[0] < b[0])
		for c in C.slice(0, want):
			if out >= most: break
			var u: Ent = c[1]; u.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz, e); u.ord.guard = true; u.post = {}; u.lk = 0; g.pick_goal(u); seen[e] = g.match_t; out += 1; went.append(u); where[g.cmd.place(e.pos.x + Map.ox, e.pos.z + Map.oz)] = true
	if tm != 0 and not g.hq.two or g.demo or went.is_empty() or g.match_t - said[tm] < SAY: return
	said[tm] = g.match_t; var s := "Enemy inside our lines near %s: %s" % [where.keys()[0], went[0].d.n + " goes there" if went.size() == 1 else "%d units go there" % went.size()]; g.hq.feed(tm, s); if tm == 0: last = s
