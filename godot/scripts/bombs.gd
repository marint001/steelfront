extends RefCounted
# Guided bombs from high up (g.bmb), the same for both sides: planes that carry them climb to about 38,000 feet for the attack, or as high as they can with them,
# and drop at Mach .95. Where air defence covers the target, planes that are faster than sound come at Mach 1.5: the bombs fly further and there is less time to shoot at them.
# Glide bombs (standoff.gd) are dropped from the same height. Unguided bombs are dropped from low height as before (ai_jet in game.gd).
const TOP := 11600.0   # metres: 38,000 feet
const SLOW := .95; const FAST := 1.5 # Mach numbers at the release
const LOWEST := .75    # share of the height it should have; below that it flies on and climbs first
const FACING := .3     # radians the target may be off the nose
const RUN := 90000.0   # metres before the target at which it goes for it
const NEAR := .3       # share of the reach: closer than that it flies past and comes back
const LOOK := 45000.0  # metres along the ground at which it still keeps a target it found by itself: it needs room for the run
const EASY := 4500.0   # metres above a target without air defence from which it also drops, when nobody ordered the attack: no long climb for one truck
const BASE := 6000.0   # metres around the place it was sent to in which it also bombs the buildings of a base
const LATER := 12000.0 # metres added to the distance of such a target when it chooses: enemy aircraft that are not far away come first
var g; var hs := {}    # hs: height for each kind of plane
func clear() -> void: hs = {}
func guided(w: Dictionary) -> bool: return w.k == "bomb" and w.guide != ""
func giant(u: Ent) -> bool: return u.w.any(func(w): return w.one) # it carries the largest bomb: only for defences and buildings, unless it is ordered to hit a vehicle
func glides(w: Dictionary) -> bool: return w.k == "missile" and w.glide and w.lock != "air"
func pick(u: Ent, e: Ent) -> int: # the best guided bomb for it that is still on board, -1 without one
	var b := -1; var bs := 0.0; if u.dom != "jet" or e.cls == "air": return b
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if not guided(w) or g.sto.left(u, i) <= 0: continue
		var s: float = w.dmg * Map.meta.DMUL[w.dt][e.cls] * (1.0 if u.rel[i] <= 0 and u.ammo[i] > 0 else .2); if s > bs: bs = s; b = i
	return b
func high(u: Ent) -> bool: # is it on the way to drop some? airway.gd takes the height from here
	if u.dom != "jet" or u.is_player or u.rtb or not u.d.has("fly"): return false
	var e = u.ord.get("tgt") if u.ord.get("tgt") != null else u.tgt; var plan: bool = g.stk.flies(u)
	if not plan and (e == null or not e.alive) and placed(u) and may(u): return true # on patrol, or at the place it was sent to: ready for what it finds there
	if not plan and (e == null or not e.alive or e.cls == "air" or u.ord.get("esc") != null): return false
	for i in u.w.size(): if (guided(u.w[i]) or glides(u.w[i]) and (plan or g.can_hit(u.w[i], e))) and g.sto.left(u, i) > 0: return true
	return false
# What a plane with guided or glide bombs finds by itself: on patrol, at the place it was sent to, or without an order (owner, 2027-01-01: F-35s on patrol flew over defences with full bays).
# The rules in pick_target measure the distance through the air, and a plane at 7 to 11 km is never closer than that to anything on the ground.
func placed(u: Ent) -> bool: return not u.ord.is_empty() and u.ord.tgt == null and u.ord.get("esc") == null and not u.ord.ret and not u.ord.get("parked", false) and not u.ord.has("stk")
func may(u: Ent) -> bool:
	if u.dom != "jet" or u.is_player or u.gnd or u.rtb or not u.op.is_empty() or not u.ord.is_empty() and not placed(u): return false
	for i in u.w.size(): if (guided(u.w[i]) or glides(u.w[i])) and g.sto.left(u, i) > 0: return true
	return false
func finds(u: Ent, e: Ent) -> bool: # only for a plane that may(): vehicles and defences its side sees or knows; the buildings of a base only where the player sent it
	if e.cls == "air" or e.cls == "ship" or e.kin == "inf" or e.dom == "drone" or e.type == "strip" or e.unit and giant(u): return false
	var on: bool = placed(u); if not on and (not e.unit and not e.aux or g.sto.pick(u, e) >= 0): return false # without an order its missiles come first, with their own rules
	if pick(u, e) < 0 and (g.sto.pick(u, e) < 0 or not e.unit and not e.aux and u.w[g.sto.pick(u, e)].dt != "he"): return false # small glide bombs are not for the buildings of a base
	var d := Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length(); var mine: bool = e == u.tgt; if d > (LOOK if mine else g.tr.PATCH if not on else LOOK): return false
	if (e.unit or e.aux) and not g.fog.target(u.team, e): return false
	return not on or Vector2(e.pos.x + Map.ox - u.ord.x, e.pos.z + Map.oz - u.ord.z).length() < (g.tr.PATCH if e.unit or e.aux else BASE) + u.ord.pat
func worth(u: Ent, e: Ent, d: float) -> float: # the lower, the sooner. Radars and what shoots at planes come before other defences and vehicles, those before the buildings of a base
	return (d + LATER + (0.0 if e.unit or e.aux else 30000.0)) * (.5 if e == u.tgt else 1.0) * (.8 if not e.out and (e.see > 8000 or g.awy.reach(e) > 0) else 1.0)
func served(u: Ent, e: Ent) -> bool: # those on their way will do: the next target
	var i := pick(u, e); if i >= 0: return enough(u, e, u.w[i])
	i = g.sto.pick(u, e); return i < 0 or g.sto.enough(u, e, u.w[i])
func early(u: Ent) -> Ent: # the target of its order, long before the pilot could see it: bombs from this height need a long run
	var e: Ent = u.ord.tgt; return e if e.alive and e.team != u.team and pick(u, e) >= 0 and g.fog.known(e, u.team) and u.pos.distance_squared_to(e.pos) < RUN * RUN else null
func height(u: Ent) -> float: # TOP, or where the engines of this kind still carry it at a good speed
	var k := "%s/%s/%d" % [u.type, u.fac, u.gen]; if hs.has(k): return hs[k]
	var v0 := u.speed; var y0 := u.pos.y; var h: float = u.d.get("drop", TOP); var gear: float = .08 * u.d.fly.tw * g.GRAV if g.ops.wheels(u) else 0.0 # it may be asked on the ground
	while h > 3000: # as if it flew there now
		u.pos.y = h; u.speed = minf(.8 * g.sound(h), u.d.maxSpd * .92); if g.thrust(u, u.d.fly.dry < 1) > g.drag(u, 1.0) - gear + .1: break
		h -= 200
	u.speed = v0; u.pos.y = y0; hs[k] = h; return h
func mach(u: Ent, hot: bool) -> float: return minf(FAST, u.d.fly.mach * .93) if hot and u.d.fly.has("mach") and u.d.fly.mach > 1.2 and u.d.fly.dry < 1 else SLOW
func pace(u: Ent, hot: bool) -> float: # the throttle that brings it to that Mach number
	var m := mach(u, hot); var v: float = m * g.sound(u.pos.y); if v > u.d.maxSpd * .98 or m > 1: return 1.2 if u.speed < v and u.d.fly.dry < 1 else 1.0
	return clampf((v - u.d.minSpd) / (u.d.maxSpd - u.d.minSpd), .3, 1)
func reach(u: Ent, c: Vector3) -> float: # metres before the target at which a bomb gets there without needing its wings
	var vy := minf(u.vel.y, 0) - 3; return Vector2(u.vel.x, u.vel.z).length() * (vy + sqrt(vy * vy + 19.6 * maxf(1, u.pos.y - c.y))) / 9.8
func life(y: float) -> float: return 60.0 + maxf(0, y) / 250.0 # seconds a bomb may fall
func enough(u: Ent, e: Ent, w: Dictionary) -> bool: # those on their way should do
	var n := 0; var c := e.center(); for p in g.projs: if p.team == u.team and not p.dead and (p.gb and (p.mark == e or p.tpt.distance_squared_to(c) < 1e4 and not e.unit) or p.tgt == e): n += 1
	return n >= maxi(g.stk.quota(u, e), clampi(ceili(e.hp / maxf(1, w.dmg * Map.meta.DMUL[w.dt][e.cls])) * (3 if e.cls == "ship" else 1) + (0 if e.unit else 1), 1, 12))
func steer(u: Ent, e: Ent, c: Vector3) -> Vector3: # where an AI pilot flies against a target on the ground; ZERO: it has no such bombs
	var i := pick(u, e); var L := u.lane
	if i < 0:
		if not u.w.any(guided) or not g.sto.covered(u.team, e): return Vector3.ZERO
		g.ops.home(u); return g.sto.away(u, c, 45000.0) # it does not go down to the guns with what is left
	var w: Dictionary = u.w[i]; var to := Vector3(c.x - u.pos.x, 0, c.z - u.pos.z); var d := to.length(); var hot: bool = g.sto.covered(u.team, e); var R := reach(u, c); var up: bool = u.pos.y - c.y > (height(u) * LOWEST if hot or u.ord.get("tgt") != null else minf(EASY, height(u) * LOWEST))
	if u.rel[i] > 0 or u.ammo[i] <= 0 or enough(u, e, w): u.lk = 0; L.erase("over"); return g.sto.away(u, c, 45000.0 if hot else 26000.0)
	if d < R * NEAR or not up and d < 16000: L.over = true
	elif d > (R * 1.5 if up else 34000.0): L.erase("over")
	if L.has("over"): u.throttle = 1.0; return g.awy.hold(u, u.fwd if d < 4000 else -to) # straight on, then back with room for the run
	u.throttle = 1.2 if d > R + 40000 and g.awy.dash(u, d - R - 25000) else pace(u, hot)
	if d <= R and up and Vector3(u.fwd.x, 0, u.fwd.z).angle_to(to) < FACING:
		if g.ready_w(u, i) and g.fire(u, i, c, null) and e.unit: var p: Dictionary = g.projs[-1]; if p.gb and p.owner == u: p.mark = e # the crew keeps its laser on what may drive away
	return g.awy.hold(u, (g.awy.next(u, c) - u.pos) if d > R * 1.3 else to)
func say(u: Ent) -> String: # for the texts, "" when it carries none
	return "drops guided bombs from %d ft" % (roundi(height(u) * 3.2808 / 1000) * 1000) if u.dom == "jet" and u.d.has("fly") and u.w.any(func(w): return guided(w) or glides(w)) else ""
