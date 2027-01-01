extends RefCounted
# Drones, jammers, drone radars, kamikaze trucks and spy drones. Data: src/js/drones.js.
# A drone in the air is an Ent with dom "drone": it can be seen and shot, but `extra` keeps it out of the unit count and the
# tickets, because the operator is the unit. An operator flies one drone of each group at a time; when it is lost the next
# one follows after `prep` seconds, until the magazine is empty.
#   radio drones (FPV, hunter, quadcopter) crash near an enemy jammer, spy drones go blind there
#   fiber and kamikaze drones cannot be jammed: guns, hunter drones and (kamikaze only) missiles stop them
#   kamikaze drones fly to a place chosen before the launch and nothing changes it afterwards: no radar, no camera. For a moving target
#   `ahead` works out where it will be if it keeps its speed and heading; if it turns or stops, the drone misses
#   small drones are hard to see; a drone radar shows them to its whole side and makes guns near it aim better
const GUNNERS := ["aa", "dradar", "jam"] # vehicles that look for drones; others only shoot at close ones
const RADAR := 9000.0
const LOUD := 8000.0   # jammers and radars transmit, so the enemy finds them from this far
var FUSE_MISS := .5  # share of missiles that fail against a kamikaze drone
var DIVE := {d_kam = 400.0, d_kamj = 700.0} # metres before its place a kamikaze drone starts to dive. Later is steeper, so fewer end in a tree (`--test=kamsim`); the jet turns too wide for that
# The light spy drone is small and flies 700 m high. Radars of the air defence find it far away, gun crews hear it. Guns shoot at it further than at anything else, but
# rarely hit; a missile goes up only when nothing else is in the air around the battery, one at a time.
const HEARS := {aa = 4000.0, aaa = 4000.0, ciws = 4000.0, msl = 10000.0, rdo = 10000.0, pd = 12000.0, radar = 12000.0, sam = 15000.0, dradar = 15000.0, rdn = 15000.0} # metres at which these find it, when no hill is in between
const FLAK := 3500.0   # how far guns shoot at it
const WILD := .026     # and how badly: metres beside it for every metre of distance
const SHOT := 15000.0  # how far missiles go for it
const PAUSE := 30.0    # seconds between two missiles at the same one
const DUD := .6        # share of them that fail: such a drone is small and made of plastic
const DUD_ACT := .3    # the same for missiles with their own radar, such as the AMRAAM of the NASAMS: it looks from close by
func dud(w: Dictionary) -> float: return DUD_ACT if w.act else DUD
const RELOAD := 60.0   # seconds at a base to load a kamikaze truck
var g; var list: Array[Ent] = []; var fly: Ent = null; var t := 0.0; var jams := [[], []]; var radars := [[], []]; var warn := 0.0
var shots := {} # light spy drone: when the last missile was fired at it
var stats := {} # type: [launched, hits, jammed, shot or hunted], both sides together
func clear() -> void: shots = {}; list = []; fly = null; jams = [[], []]; radars = [[], []]; stats = {}
func _count(ty: String, i: int) -> void:
	if not stats.has(ty): stats[ty] = [0, 0, 0, 0]
	stats[ty][i] += 1
func is_drone(e: Ent) -> bool: return e.dom == "drone"
func small(e: Ent) -> bool: return e.dom == "drone" and not e.d.has("lockable")
func can_use(tm: int, w: Dictionary, f := "") -> bool: return w.tech == "" or g.tech.strike_ok(tm, w.tech, f) # f: country of the operator
func busy(u: Ent, w: Dictionary) -> Ent: # the drone this operator already has in the air
	if w.grp == "": return null
	for e in list: if e.alive and e.own == u and e.wp.grp == w.grp: return e
	return null
func ready(u: Ent, w: Dictionary) -> bool: return can_use(u.team, w, u.fac) and busy(u, w) == null
func known(e: Ent, tm: int) -> bool: return g.spotted[tm].get(e, 0.0) >= g.match_t

# ---------------- launching ----------------
func launch(u: Ent, w: Dictionary, ap: Vector3, tgt: Ent) -> bool:
	if not can_use(u.team, w, u.fac):
		if u.is_player: g.hud.msg("%s has to be researched first (U)" % w.n, Color(1, .69, .66))
		return false
	var b := busy(u, w)
	if b != null:
		if u.is_player and w.grp != "hunter": take(b)
		return false
	if u.is_player and w.grp == "hunter":
		tgt = prey(u, w.rng)
		if tgt == null: g.hud.msg("No enemy drone detected within %s" % g.hud.km(w.rng), Color(1, .69, .66)); return false
	if w.base:
		if tgt != null: ap = ahead(u, w, tgt)
		if u.is_player and Vector2(ap.x - u.pos.x, ap.z - u.pos.z).length() > w.rng: g.hud.msg("Too far: %s away, the drone reaches %s" % [g.hud.km(ap.distance_to(u.pos)), g.hud.km(w.rng)], Color(1, .69, .66)); return false
	var e: Ent = g.make_unit(w.drone, u.team, u.pos + Vector3(0, 3.5, 0), u.aim_yaw, false, 1, u.fac); e.extra = true; e.own = u; e.wp = w; e.tgt = tgt; e.bat = e.d.bat; e.stealth = e.d.stealth; e.speed = w.spd * .4; e.fwd = Vector3(sin(e.yaw) * .8, .6, cos(e.yaw) * .8).normalized(); e.vel = e.fwd * e.speed
	e.px = {w = w, team = e.team, owner = u, pos = e.pos, vel = e.vel, tgt = null, tpt = ap, dead = false, gone = false, cos = false, itgt = null, city = null, off = Vector3.ZERO, drone = e}
	list.append(e); _count(e.type, 0)
	if u.is_player and w.grp in ["attack", "quad"]: take(e)
	elif u.is_player and w.drone == "d_hunt": g.hud.msg("Hunter drone after %s" % tgt.d.n)
	return true
func eta(u: Ent, w: Dictionary, p: Vector3) -> float: # seconds a kamikaze drone needs from the truck to p: the turn after the launch, the way there, the faster dive at the end
	var d := Vector2(p.x - u.pos.x, p.z - u.pos.z).length(); var a := absf(angle_difference(u.aim_yaw, atan2(p.x - u.pos.x, p.z - u.pos.z)))
	var dv: float = DIVE[w.drone]; return maxf(0, d - dv) / w.spd + minf(d, dv) / (w.spd * 1.25) + (a - sin(a)) * .65 / g.udef(u.team, w.drone, 1, u.fac).turn + .6 # it turns while it is still slow: measured, test `pilot` case 5
func ahead(u: Ent, w: Dictionary, e: Ent) -> Vector3: # where e will be when the drone arrives, judged by its speed and heading now
	if not e.unit or Vector2(e.vel.x, e.vel.z).length() < 1: return e.center()
	var v := Vector3(e.vel.x, 0, e.vel.z); var p := e.pos
	for i in 8: p = e.pos + v * eta(u, w, p)
	if e.dom != "sea": p.y = Map.stand(p)
	return p + Vector3(0, e.cy, 0)
func take(e: Ent) -> void: # fly it yourself
	fly = e; g.shot = null; g.cam_yaw = atan2(e.fwd.x, e.fwd.z); g.cam_pitch = 0.0; g.lock_c = null; e.throttle = .7
	g.hud.msg("%s · T back to your unit" % e.d.n)
func drop() -> void: # back to the operator, the drone goes on by itself
	if fly == null: return
	if fly.alive: fly.px.tpt = fly.pos + Vector3(fly.fwd.x, 0, fly.fwd.z) * 300; fly.node.visible = true
	if fly.alive and g.pil.pin != null and g.pil.pin.cls != "air" and fly.wp.grp == "attack": fly.tgt = g.pil.pin; fly.px.tpt = fly.tgt.center(); g.hud.msg("The drone goes for %s by itself" % fly.tgt.d.n) # locked with Ctrl
	fly = null
	if g.player != null: g.cam_yaw = g.player.yaw; g.cam_pitch = -.12
func prey(u: Ent, r: float) -> Ent: # nearest detected enemy drone nobody hunts yet
	var b: Ent = null; var bd := r
	for e in list:
		if e.team == u.team or not e.alive or not known(e, u.team) or list.any(func(h): return h.alive and h.type == "d_hunt" and h.tgt == e): continue
		var d := e.pos.distance_to(u.pos)
		if d < bd: bd = d; b = e
	return b

# ---------------- jamming and radar ----------------
func update(dt: float) -> void:
	t -= dt; warn = maxf(0, warn - dt); list = list.filter(func(e): return e.alive)
	for u in g.live: if u.kin == "kam": _reload(u, dt)
	if t > 0: return
	t = .25
	for i in 2: jams[i] = g.live.filter(func(e): return (e.type == "jam" or (e.type == "jmst" and not e.out and not g.emc.off(e))) and e.team == i); radars[i] = g.live.filter(func(e): return (e.type == "dradar" or (e.type == "rdn" and not e.out and not g.emc.off(e))) and e.team == i)
func jam(e: Ent, r: float) -> float: # 0 outside every enemy jammer, up to 1 next to one
	var j := 0.0
	for q in jams[1 - e.team]: if q.alive: j = maxf(j, 1 - Vector2(q.pos.x - e.pos.x, q.pos.z - e.pos.z).length() / r)
	return j
func jam_line(u: Ent) -> String: # what the jammer the player drives is doing right now
	var J: Dictionary = Map.meta.JAM; var n := 0; var b := 0; var k := 0
	for e in g.live:
		if e.team == u.team or not e.alive or not known(e, u.team): continue
		var d := Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length()
		if e.d.has("radio") and d < J.r: n += 1
		elif e.d.has("orbit") and not e.d.has("radar") and not e.d.has("crew") and d < J.wide: b += 1
		elif e.dom == "drone" and not e.d.has("radio") and d < J.wide: k += 1
	var L := []
	if n > 0: L.append("%d radio drone%s jammed" % [n, "" if n == 1 else "s"])
	if b > 0: L.append("%d spy drone%s blinded" % [b, "" if b == 1 else "s"])
	if k > 0: L.append("%d cannot be jammed: shoot!" % k)
	return "Jammer always on: " + (", ".join(L) if not L.is_empty() else "radio drones fall within %s, spy drones go blind within %s" % [g.hud.km(J.r), g.hud.km(J.wide)])
func jam_known(tm: int, p: Vector3) -> bool: # does this side know that radio drones fail there?
	return jams[1 - tm].any(func(q): return q.alive and (not q.unit or known(q, tm)) and q.pos.distance_to(p) < Map.meta.JAM.r)
func cued(tm: int, p: Vector3) -> bool: return g.eye_.near(tm, p) or radars[tm].any(func(q): return q.alive and q.pos.distance_to(p) < RADAR)

func spread(u: Ent) -> float: return {aa = 15.0, inf = 4.0}.get(u.kin, 13.0) * (.8 if cued(u.team, u.pos) else 1.0) # how much worse guns shoot at a drone

# ---------------- the light spy drone as a target ----------------
func spy_(e: Ent) -> bool: return e.type == "d_lite"
func hears(o: Ent) -> float: return 0.0 if o.out or g.emc.off(o) else HEARS.get(o.type, 0.0)
func flak(u: Ent) -> bool: return u.type == "aa" or not u.unit and u.type in ["aaa", "ciws"]
func missile(u: Ent, e: Ent, dist: float) -> bool: return dist < SHOT and shots.get(e, -99.0) + PAUSE < g.match_t and g.shd.claims.get(e, 0) == 0 and g.shd.calm(u) # may this battery spend one on it now?

# ---------------- flight ----------------
func step(e: Ent, dt: float) -> void:
	e.bat -= dt; var w := e.wp; var d := e.d; var own := e.own
	if small(e):
		if own == null or not own.alive: lose(e, "operator lost"); return
		if e.pos.distance_to(own.pos) > w.rng * 1.15: lose(e, "cable ran out" if e.type == "d_fiber" else "out of radio range"); return
	if e.bat <= 0: lose(e, "battery empty"); return
	if d.has("radio"):
		e.jam = jam(e, Map.meta.JAM.r)
		if e.jam > 0 and randf() < dt * (.15 + e.jam * .8): _count(e.type, 2); lose(e, "jammed"); return
	match e.type:
		"d_quad": _quad(e, dt)
		"d_hunt": _hunt(e, dt)
		"d_kam", "d_kamj": _kam(e, dt)
		"d_lite": g.lit.fly(e, dt)
		_: _fpv(e, dt)
	if not e.alive: return
	if g.col.drone(e, dt): return
	e.px.pos = e.pos; e.px.vel = e.vel; e.px.tgt = null if e.wp.base else e.tgt
	if e.pos.y < Map.ghw(e.pos) + .3:
		e.pos.y = Map.ghw(e.pos) + .3
		if e.wp.dmg > 0: detonate(e, null)
		else: lose(e, "crashed")
func _move(e: Ent, des: Vector3, sp: float, dt: float) -> void:
	e.fwd = g.turn_to(e.fwd, des.normalized() if des.length_squared() > .01 else e.fwd, e.d.turn * dt); e.speed += (sp - e.speed) * minf(1, dt * 1.6); e.vel = e.fwd * e.speed; e.pos += e.vel * dt; e.yaw = atan2(e.fwd.x, e.fwd.z)
func _cruise(e: Ent, to: Vector3, sp: float, dt: float) -> void: # level flight over the terrain towards a point
	var gr := maxf(maxf(Map.ghw(e.pos), Map.ghw(e.pos + e.vel * 1.5)), Map.ghw(e.pos + e.vel * 4)); var h := Vector3(to.x - e.pos.x, 0, to.z - e.pos.z).normalized(); h.y = clampf((gr + e.d.alt - e.pos.y) * .025, -.4, .8 if small(e) else .25); _move(e, h, sp, dt)
func _hand(e: Ent) -> Vector3: return Vector3(sin(g.cam_yaw) * cos(g.cam_pitch), sin(g.cam_pitch), cos(g.cam_yaw) * cos(g.cam_pitch))
func _fpv(e: Ent, dt: float) -> void:
	var sp: float = e.wp.spd; var a := e.pos
	if fly == e:
		e.throttle = clampf(e.throttle + g.ax(KEY_W, KEY_S) * dt * .8, .25, 1.0 if not g.key(KEY_SHIFT) else 1.25); _move(e, _hand(e), sp * e.throttle, dt)
		for q in g.live: if q.team != e.team and q.alive and q.pos.distance_squared_to(e.pos) < 40000 and g.touches(q, a, e.pos, q.r * (.8 if q.unit else 1.0) + .8): detonate(e, q); return
		return
	e.t -= dt
	if e.t <= 0 and (e.tgt == null or not e.tgt.alive): e.t = .6; e.tgt = _find(e)
	if e.tgt == null or not e.tgt.alive: # circle and look for something
		e.tgt = null; var c: Vector3 = e.px.tpt; var o := Vector3(e.pos.x - c.x, 0, e.pos.z - c.z); _cruise(e, c + o.normalized().rotated(Vector3.UP, .8) * 180, sp * .8, dt); return
	var c := e.tgt.center(); var dh := Vector2(c.x - e.pos.x, c.z - e.pos.z).length(); var see := dh < 1200 or known(e.tgt, e.team) or not e.tgt.unit
	if see: e.px.tpt = c
	else:
		c = e.px.tpt; dh = Vector2(c.x - e.pos.x, c.z - e.pos.z).length()
		if dh < 60: e.tgt = null; return
	if dh > 350: _cruise(e, c, sp, dt); return
	_move(e, c + e.tgt.vel * e.pos.distance_to(c) / maxf(e.speed, 10) - e.pos, sp * 1.1, dt)
	if g.touches(e.tgt, a, e.pos, e.tgt.r * .7 + 1.5): # the AI pilot misses moving targets more often
		if randf() < e.d.pk * (.7 if e.tgt.vel.length() > 8 else 1.0): detonate(e, e.tgt)
		else: e.pos += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * (e.tgt.r + 5); detonate(e, null)
func _find(e: Ent) -> Ent:
	var b: Ent = null; var bd := 1500.0
	for q in g.live:
		if q.team == e.team or q.cls == "air" or not q.alive or (q.unit and not known(q, e.team)): continue
		var d: float = q.pos.distance_to(e.pos) * (2.0 if q.cls == "soft" else 1.0)
		if d < bd: bd = d; b = q
	return b
func _hunt(e: Ent, dt: float) -> void:
	if e.tgt == null or not e.tgt.alive: e.tgt = prey(e, 3000)
	if e.tgt == null: lose(e, "no target", true); return
	var to := e.tgt.pos + e.tgt.vel * clampf(e.pos.distance_to(e.tgt.pos) / 90, 0, 8) - e.pos; e.px.tpt = e.tgt.pos; var a := e.pos; _move(e, to, e.wp.spd, dt); e.pos.y = maxf(e.pos.y, Map.ghw(e.pos) + 4); e.ga -= dt
	if e.ga <= 0 and g.seg_d2(a, e.pos, e.tgt.pos) < 36:
		if randf() < e.d.pk: _count("d_hunt", 1); g.kill(e.tgt, e.own); lose(e, "got its target", true)
		elif e.lk > 0: lose(e, "missed its target", true)
		else: e.ga = 2.5; e.lk = 1 # missed, turns around for one more pass
func _quad(e: Ent, dt: float) -> void:
	var v := Vector3.ZERO; var sp: float = e.wp.spd; var gr := Map.ghw(e.pos)
	if fly == e:
		var f := Vector3(sin(g.cam_yaw), 0, cos(g.cam_yaw)); v = (f * g.ax(KEY_W, KEY_S) + Vector3(-f.z, 0, f.x) * g.ax(KEY_D, KEY_A)).limit_length(1) * sp + Vector3(0, g.ax(KEY_SPACE, KEY_C) * 8, 0); e.fwd = f
		if e.pos.y > gr + 400: v.y = minf(v.y, 0)
	else:
		if not e.own.is_player: # stays ahead of its team
			e.t -= dt
			if e.t <= 0: e.t = 12; var to: Vector3 = (e.own.tgt.pos if e.own.tgt != null else e.own.goal if e.own.goal != Vector3.INF else e.own.pos) - e.own.pos; to.y = 0; e.px.tpt = e.own.pos + to.limit_length(3000)
		var c: Vector3 = e.px.tpt; var h := Vector3(c.x - e.pos.x, 0, c.z - e.pos.z); v = h.limit_length(sp) if h.length() > 40 else Vector3.ZERO; v.y = clampf(maxf(gr, Map.ghw(e.pos + v * 3)) + e.d.alt - e.pos.y, -6, 9)
		if v.length() > 5: e.fwd = Vector3(v.x, 0, v.z).normalized()
	e.vel = e.vel.lerp(v, minf(1, dt * 1.5)); e.pos += e.vel * dt; e.yaw = atan2(e.fwd.x, e.fwd.z); e.speed = e.vel.length()
func _kam(e: Ent, dt: float) -> void: # flies to px.tpt, fixed at the launch. e.tgt is only for warnings, never for steering
	var c: Vector3 = e.px.tpt; var a := e.pos; var dh := Vector2(c.x - e.pos.x, c.z - e.pos.z).length()
	if dh > DIVE[e.type]: _cruise(e, c, e.wp.spd, dt)
	else: _move(e, c - e.pos, e.wp.spd * 1.25, dt)
	if dh > 900: return
	for q in g.live: if q.team != e.team and q.cls != "air" and q.alive and g.touches(q, a, e.pos, q.r * .7 + 2): detonate(e, q); return
	if g.seg_d2(a, e.pos, c) < 16: detonate(e, null)

# ---------------- the end of a drone ----------------
func detonate(e: Ent, hit: Ent) -> void:
	if not e.alive: return
	var w := e.wp; var o := e.own; var tx := "MISS"; var good := false; e.px.dead = true
	g.alm.open(w, e.team, e.pos, e.d.n); g.evt.begin(e.px); g.evt.with = e.d.n
	if hit != null: g.damage(hit, w.dmg * Map.meta.DMUL[w.dt][hit.cls], o); _count(e.type, 1); good = true; tx = ("HIT " if hit.alive else "DESTROYED ") + hit.d.n
	var r: Array = g.splash(e.pos, w, o, e.team, hit); g.alm.close(); g.evt.end()
	if hit == null and r[0] > 0: good = true; _count(e.type, 1); tx = "SPLASH HIT · %d target%s" % [r[0], "s" if r[0] > 1 else ""]
	if good: g.raid.struck(e.px)
	g.fx.boom(e.pos, maxf(4, w.splash * .6)); _end(e, tx, good)
func lose(e: Ent, why: String, used := false) -> void: # used: it did what it was launched for, like an attack drone that explodes. That is no loss (g.lost)
	if not e.alive: return
	if not used: g.lost(e, null)
	if g.net.live: g.net.ended(e, "%s: %s" % [e.d.n, why], false, not used)
	e.px.dead = true; _end(e, "%s: %s" % [e.d.n, why], false)
func shot_down(e: Ent, by) -> void: # called by g.kill
	_count(e.type, 3); if by: _count("by " + by.type, 0)
	e.px.dead = true; _end(e, "%s shot down%s" % [e.d.n, " by " + by.d.n if by else ""], false)
func _end(e: Ent, tx: String, good: bool) -> void:
	if g.net.live: g.net.ended(e, tx, good, false)
	e.alive = false; e.hp = 0; shots.erase(e); e.node.queue_free(); var u := e.own; if e.type == "d_lite": g.lit.gone(e)
	if u != null and u.alive: for i in u.w.size(): if u.w[i] == e.wp: u.cool[i] = maxf(u.cool[i], e.wp.prep)
	g.shot_result(e.px, tx, good)
	if fly == e:
		fly = null; var f := Vector3(e.fwd.x, 0, e.fwd.z).normalized(); var cp := e.pos - f * 32 + Vector3(0, 16, 0); cp.y = maxf(cp.y, Map.ghw(cp) + 5)
		if g.state == "play": g.shot = {p = e.px, oy = 0.0, op = 0.0, d = 14.0, hold = 2.6, at = e.pos, cp = cp, txt = tx, good = good, dir = e.fwd}; g.cam.position = cp
		if g.player != null: g.cam_yaw = g.player.yaw; g.cam_pitch = -.12
	elif u != null and u.is_player and small(e) and tx.find("got its") < 0: g.hud.msg(tx, Color(.62, .96, .62) if good else Color(1, .7, .66))
	elif u != null and u.is_player and good: g.hud.msg("Enemy drone destroyed", Color(.62, .96, .62))

# ---------------- AI operators ----------------
func operate(u: Ent) -> void: # quadcopters and hunters; attack drones are chosen like any other weapon
	for i in u.w.size():
		var w: Dictionary = u.w[i]
		if w.k != "drone" or not g.ready_w(u, i) or not ready(u, w): continue
		if w.grp == "hunter":
			var p := prey(u, w.rng)
			if p != null: g.fire(u, i, p.pos, p)
		elif w.grp == "quad":
			if u.kin == "inf" and list.any(func(e): return e.team == u.team and e.type == "d_quad" and e.pos.distance_to(u.pos) < 5000): continue
			if u.tgt == null and g._near_flag(u.pos.x + Map.ox, u.pos.z + Map.oz, func(f): return f.owner != u.team)[1] > 1.0e8: continue
			g.fire(u, i, u.goal if u.goal != Vector3.INF else u.pos, null)
func flying(u: Ent) -> bool: return list.any(func(e): return e.alive and e.own == u and e.wp.grp == "attack")
func strategic(u: Ent) -> Ent: # what a kamikaze truck aims at: bases in reach, or parked guns and launchers it knows of
	if u.tgt != null and u.tgt.alive: return u.tgt
	var L := []; var r: float = u.w[0].rng * .9
	for e in g.live:
		if e.team == u.team or e.cls == "air" or e.type == "strip" or ((e.unit or e.aux) and not known(e, u.team)) or (e.unit and not e.kin in ["spg", "mlrs", "aa", "jam", "dradar"]): continue
		var d: float = e.pos.distance_to(u.pos)
		if d < r: L.append([d * randf_range(.7, 1.6) * (.5 if e.built and g.fort.items()[e.type].has("make") else 1.0), e])
	if L.is_empty(): return null
	L.sort_custom(func(a, b): return a[0] < b[0]); return L[0][1]
func goal(u: Ent) -> Vector3: # support vehicles stay with the army, the truck fires from the edge of a base
	if u.kin in ["kam", "crz"]:
		var b: Dictionary = g.tr.home_base(u)
		if b.is_empty(): return u.pos
		if u.kin == "crz" and Vector2(b.x - u.pos.x - Map.ox, b.z - u.pos.z - Map.oz).length() < 6000: return u.pos # it loads by itself: no reason to move
		if u.ammo[0] <= 0 and u.kin == "kam": return g.tr.repair_point(u, b)
		for i in 30:
			var a := randf() * TAU; var r := randf_range(2500, 5000); var x: float = b.x + cos(a) * r; var z: float = b.z + sin(a) * r
			if Map.height(x, z) > 1.5 and Map.cell(x, z) & 16: return Map.local(x, z, Map.height(x, z))
		return u.pos
	if u.d.has("radar"): return g.ops.station(u)
	if u.d.has("orbit"): # spy drones spread out over the places that matter
		var L := []
		for p in g.points:
			if not g.city.ok(p): continue
			var c: Vector3 = g.ppos(p); var d := c.distance_to(u.pos)
			if (d > 160000 and not u.d.has("crew")) or g.live.any(func(e): return e != u and e.team == u.team and e.d.has("orbit") and not e.d.has("radar") and e.goal != Vector3.INF and e.goal.distance_to(c) < 25000): continue
			if g.sites[1 - u.team].any(func(s): return Vector2(s.x - p.x, s.z - p.z).length() < 30000 and s.structs.any(func(e): return e.alive and e.type == "sam")): d += 90000
			L.append([d * randf_range(.6, 1.4) * (1.6 if p.owner == u.team else .6 if g.focus[u.team].has(p) else 1.0), c])
		if L.is_empty(): return g.ppos(g.points[randi() % g.points.size()])
		L.sort_custom(func(a, b): return a[0] < b[0]); return L[0][1]
	var F := []
	for e in g.live: if e.team == u.team and e.kin in ["tank", "inf", "spg"]: var d: float = e.pos.distance_to(u.pos); if d < 30000: F.append([d * randf_range(.5, 1.5), e])
	if not F.is_empty(): F.sort_custom(func(a, b): return a[0] < b[0]); var q: Vector3 = F[0][1].pos; return q + Vector3(randf_range(-60, 60), 0, randf_range(-60, 60))
	var P: Dictionary = g._front_flag(u.team)
	return u.pos if P.is_empty() else g.ppos(P)
func _reload(u: Ent, dt: float) -> void: # a kamikaze truck: empty, home, load, out again
	if u.ammo[0] > 0: u.wt = 0; return
	if not u.is_player and not u.rtb: # to the nearest base or supply depot, and then back to where it was ordered to be
		var o := u.ord; if o.is_empty() and g.tr.rear(u): o = g.tr.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); o.stay = true; o.rear = true # it comes back to the flag it stood at
		u.back = {} if o.is_empty() or o.ret or o.has("board") or o.esc != null or o.tgt != null or g.raid.busy(u) else o
		u.rtb = true; u.ord = {}; u.tgt = null; g.tr.rethink(u)
	if not g.fort.depot(u.team, u, 260): u.wt = 0; return
	u.wt += dt
	if u.wt < RELOAD: return
	u.wt = 0; u.ammo[0] = int(u.w[0].mag); u.rel[0] = 0.0; u.rtb = false
	if u.is_player: g.hud.msg("Truck loaded: %d drones" % u.ammo[0]); u.back = {}; return
	if u.back.has("rear") and g.grd.dist(u.team, Map.local(u.back.x, u.back.z)) > 6000: u.back = {} # that flag is lost
	if not u.back.is_empty() and u.ord.is_empty(): u.ord = u.back; u.ord.done = -1.0; u.ord.load = true # it fires again when it is back there
	u.back = {}; g.tr.rethink(u)
func enemy_base(u: Ent) -> Ent: # the player's right mouse button on a kamikaze truck
	var b: Ent = null; var bd: float = u.w[0].rng
	for s in g.sites[1 - u.team]: for e in s.structs: if e.alive and not e.aux: var d: float = e.pos.distance_to(u.pos); if d < bd: bd = d; b = e
	return b
func spy(u: Ent, dt: float) -> void: # circles over its goal
	if u.goal == Vector3.INF: g.pick_goal(u)
	if u.d.has("crew"): _pass(u, dt); return
	var o := Vector3(u.pos.x - u.goal.x, 0, u.pos.z - u.goal.z); var r: float = u.d.orbit; var c := u.goal; u.throttle = 1.0 if u.type == "uav" and o.length() > r * 3 else .6 # the medium one hurries on the way: 280 km/h, 220 while it circles
	if o.length() < r * 2.5: c = u.goal + o.normalized().rotated(Vector3.UP, .7) * r
	if o.length() > 20000: c = g.awy.next(u, u.goal)
	var des: Vector3 = g.awy.hold(u, c - u.pos); if u.d.has("fly") and (u.speed < u.d.minSpd * 1.6 or g.awy.level(u) - u.pos.y > 200): u.throttle = 1.0
	if u.pos.y < Map.ghw(u.pos + u.vel * 8) + 200: des.y = .3
	g.fly(u, des.normalized(), dt)
func _pass(u: Ent, dt: float) -> void: # the SR-71: at full speed over the place, straight on for `orbit` metres, then back. At Mach 3.2 its circle is more than 60 km wide
	var o := Vector2(u.pos.x - u.goal.x, u.pos.z - u.goal.z).length(); var L := u.lane; u.throttle = 1.2
	if o < 5000: L.out = true
	elif o > u.d.orbit: L.erase("out")
	var c: Vector3 = u.pos + Vector3(u.fwd.x, 0, u.fwd.z) * 20000 if L.has("out") else g.awy.next(u, u.goal); var des: Vector3 = g.awy.hold(u, c - u.pos)
	var a0 := atan2(u.fwd.x, u.fwd.z); var a := angle_difference(a0, atan2(des.x, des.z)); var most: float = sqrt(BANK * BANK - 1) * g.GRAV / maxf(100, u.speed) * dt # a wide turn keeps the speed
	if u.speed > 450 and absf(a) > most: a = a0 + signf(a) * most; var hl := sqrt(1 - des.y * des.y); des = Vector3(sin(a) * hl, des.y, cos(a) * hl)
	if u.pos.y < Map.ghw(u.pos + u.vel * 8) + 200: des.y = .3
	g.fly(u, des.normalized(), dt)
const BANK := 2.2 # G in the turns of the SR-71
func sight(o: Ent, e: Ent) -> float: # how far a drone sees e; nothing while jammed
	if o.d.has("radar"): return 0.0 if e.gnd else o.d.radar[0] * (.3 if e.dom == "drone" else 1.0) if e.cls == "air" else o.d.radar[1] if e.cls == "ship" else 0.0 # an AWACS finds aircraft and ships, never what is on the ground
	if o.jam > 0: return 0.0
	if o.d.has("orbit"): o.jam = 0.0
	var r: float = o.d.get("sight", 0.0); return r * (1.5 if e.cls == "ship" else .3 if e.cls == "air" else .6 if e.cls == "soft" else .5 if e.type == "tel" else 1.0)
