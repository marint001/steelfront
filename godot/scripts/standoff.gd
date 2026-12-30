extends RefCounted
# Stand-off attacks (g.sto), the same for both sides: a plane whose missile reaches far fires near the end of that range and turns away. It waits outside until
# the next magazine is ready, and flies home when it has no such missile left for a target that air defence covers. Guided bombs from high up (bombs.gd) it still drops, unless those missiles reached further than WELL. With nothing around that shoots at planes it goes
# on with its bombs, as before. Planned attacks with planes are in plan.gd.
const FAR := 11000.0     # metres: missiles with this range count
const AT := .92          # share of the range at which it fires
const WELL := 30000.0    # metres: a plane that came with missiles of this range does not go in with its guided bombs afterwards
const FACING := .5       # radians the nose may be off when it fires; missiles with an engine that runs all the way may start much further to the side:
const WIDE := 1.25       # so the plane comes no closer while it empties its magazine
const SIDE := .95        # radians it flies past the target meanwhile
const PROJECT := "land2" # research: cruise missiles of bombers, loadout "land"
var g; var told := {}
func clear() -> void: told = {}
func far(w: Dictionary) -> bool: return w.k == "missile" and w.lock != "air" and w.rng >= FAR and not w.base
func land(w: Dictionary) -> bool: return far(w) and w.lock == "" # flies to a place: only against what stands still
func bases(u: Ent) -> float: # how far it reaches buildings with cruise missiles, 0 without any
	var r := 0.0
	if u.dom == "jet": for i in u.w.size(): if land(u.w[i]) and left(u, i) > 0: r = maxf(r, u.w[i].rng * AT)
	return r
func left(u: Ent, i: int) -> int: return u.ammo[i] if u.res.size() <= i else g.ops.left(u, i)
func suits(w: Dictionary, e: Ent) -> bool: return far(w) and (not e.unit if w.lock == "" else w.arm and e.type in g.ld.EMIT or g.can_hit(w, e)) # also a radar that is switched off now
func pick(u: Ent, e: Ent) -> int: # the best of them for this target that is still on board, -1 when there is none
	var b := -1; var bs := 0.0
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if not suits(w, e) or left(u, i) <= 0 or g.sqd.waste(u, w, e): continue
		var s: float = w.dmg * Map.meta.DMUL[w.dt][e.cls] * (1.0 if u.rel[i] <= 0 and u.ammo[i] > 0 else .2) * (2.0 if w.arm else 1.0); if s > bs: bs = s; b = i
	return b
func covered(tm: int, e: Ent) -> bool: # in reach of air defence this side knows
	var x := e.pos.x + Map.ox; var z := e.pos.z + Map.oz
	return g.awy.danger(tm, e.pos.y + 1500).any(func(q): return Vector2(q[0] - x, q[1] - z).length() < q[2])
func barred(u: Ent, e: Ent) -> bool: # it came with missiles for this and has none left: no closer
	if u.dom != "jet" or e.cls == "air": return false
	var had := false; var bombs: bool = g.bmb.pick(u, e) >= 0 # guided bombs from high up reach as far as the shorter missiles: with those it goes on
	for i in u.w.size(): if suits(u.w[i], e) and (not bombs or u.w[i].rng > WELL): had = true; if left(u, i) > 0: return false
	return had and covered(u.team, e)
func enough(u: Ent, e: Ent, w: Dictionary) -> bool: # what is on its way should do; ships and bases shoot some of them down
	var n := 0; var c := e.center(); for p in g.projs: if p.team == u.team and not p.dead and (p.tgt == e or p.w.k == "missile" and p.tgt == null and p.tpt != Vector3.INF and p.tpt.distance_squared_to(c) < 6400 and not e.unit): n += 1
	return n >= clampi(ceili(e.hp / maxf(1, w.dmg * Map.meta.DMUL[w.dt][e.cls])) * (3 if e.cls == "ship" else 1) + (0 if e.unit else 1), 1, 12)
func away(u: Ent, c: Vector3, R: float) -> Vector3: # out of reach of the target, then around it
	var o := Vector3(u.pos.x - c.x, 0, u.pos.z - c.z); var d := maxf(1, o.length()); o /= d; u.throttle = maxf(u.throttle, .85)
	return g.awy.hold(u, _past(u, o) + o * clampf((R * 1.05 - d) / (R * .04), -1.5, 4))
const EDGE := 14000.0    # metres before the edge of the map at which it turns round while it circles
func _past(u: Ent, o: Vector3) -> Vector3: # across, to the side it already flies to, or to the other one when the map ends there
	var s := o.rotated(Vector3.UP, PI / 2 if o.cross(u.fwd).y >= 0 else -PI / 2); return s if _free(u, s) or not _free(u, -s) else -s
func _free(u: Ent, s: Vector3) -> bool: var p := u.pos + s * EDGE; return Map.in_bounds(p) and not g.city.shut(u, p)
func cone(w: Dictionary) -> float: return WIDE if w.burn <= 0 and not w.glide else FACING
func aside(u: Ent, w: Dictionary, to: Vector3) -> Vector3: # the course while it fires
	if cone(w) == FACING: return to
	var o := to.normalized(); return o * cos(SIDE) + _past(u, o) * sin(SIDE)
func steer(u: Ent, e: Ent, c: Vector3, dt: float) -> Vector3: # where an AI pilot flies against a target on the ground; ZERO: this is nothing for such missiles
	var i := pick(u, e)
	if i < 0:
		if not barred(u, e): return Vector3.ZERO
		if (u.team == 0 or g.hq.two) and u.ord.get("tgt") == e and told.get(u, 0.0) < g.match_t: told[u] = g.match_t + 120; g.hq.msg(u.team, "%s has no missiles left for %s and flies home to rearm" % [u.d.n, e.d.n], Color(.7, .85, 1))
		g.ops.home(u); return away(u, c, 45000.0)
	var w: Dictionary = u.w[i]; var R: float = w.rng * AT; var to := Vector3(c.x - u.pos.x, 0, c.z - u.pos.z); var d := to.length()
	if u.rel[i] > 0 or u.ammo[i] <= 0 or not g.can_hit(w, e) or enough(u, e, w): u.lk = 0; return away(u, c, R)
	var bombs: bool = w.glide or g.bmb.pick(u, e) >= 0; var hot: bool = bombs and covered(u.team, e) # with guided bombs on board it comes at their speed
	if d > R: u.throttle = 1.2 if g.awy.dash(u, d - R) else g.bmb.pace(u, hot) if bombs and d < R + 40000 else 1.0; return g.awy.hold(u, g.awy.next(u, c) - u.pos)
	u.throttle = g.bmb.pace(u, hot) if bombs else .7
	if Vector3(u.fwd.x, 0, u.fwd.z).angle_to(to) < cone(w):
		u.lk += dt; if e.is_player: g.lock_w = .4
		if u.lk > w.get("lockT", 1.0) * 1.6 / g.DF.react: g.fire(u, i, c, e if w.lock != "" else null)
	return g.awy.hold(u, aside(u, w, to))
func waits(u: Ent, e: Ent) -> bool: # for the texts: it is outside and its missiles are loading or on their way
	if u.dom != "jet" or e.cls == "air": return false
	var i := pick(u, e); return i >= 0 and (u.rel[i] > 0 or u.ammo[i] <= 0 or not g.can_hit(u.w[i], e) or enough(u, e, u.w[i]))
func reach(u: Ent, e: Ent) -> float: # from here on it circles while the target cannot be hit, for example a radar that is switched off
	var i := pick(u, e); return u.w[i].rng * AT * 1.1 if i >= 0 else 0.0
func place(u: Ent, w: Dictionary, ap: Vector3) -> Vector3: # where the player's cruise missile goes: the locked unit, the marker on the map or the crosshair. INF: too far
	var p := ap; var m: Dictionary = g.guide.mark; if g.pil.pin == null and not m.is_empty(): p = Map.local(m.x, m.z); p.y = maxf(0, Map.ghw(p))
	var d := Vector2(p.x - u.pos.x, p.z - u.pos.z).length(); if d <= w.rng: return p
	if told.get(u, 0.0) < g.match_t: told[u] = g.match_t + 2; g.hud.msg("Out of range: %s away, %s reaches %s" % [g.hud.km(d), w.n, g.hud.km(w.rng)])
	return Vector3.INF
