extends RefCounted
# Automatic defence of ships and bases (g.shd). Every close-in gun and every missile launcher picks its own target, the one that arrives first.
# Tables: src/js/shield.js (Map.meta.SHIELD). Works by itself, also on the ship the player steers. Nothing here changes what a radar sees.
# Ent.sh: {guns: [{k, left (seconds of fire in the magazine), rel, tgt, sw, idle}], air: interceptors on their way, near: second launcher, deck: what the main gun shoots at, hand: when the player last fired it}
const SCAN := .2; const SWING := .35         # seconds between two looks at the sky; a gun needs this long to turn to the next target, not to a first one that a radar found in time
const ARC := 2.45                            # half the angle a gun on a ship can turn, from the way it faces
const QUIET := 20.0                          # without a target for this long the crew fills the magazine up again
const LATER := {plane = 14.0, slow = 9.0}    # planes and slow drones may wait that many seconds longer than what flies fast
const SLOW := .5                             # share of the missiles that slow drones may use up; small drones get none, they are left to the guns
const DECK := [500.0, 9000.0, 5000.0]        # the main gun against boats: from, to; against flying drones: to
const FLAK := [.035, .055, .03]              # chance of one shell to stop a small, a slow and a jet drone
const CRUISE := 1.4                         # chance of the guns against cruise missiles, compared with others: they fly straight and slowly. That is their weakness (owner, 2026-12-28), do not make up for it: their strength is the range, fired from outside radars and air defence
const OTHERS := 2.0                          # seconds a missile that already flew past to a neighbour may wait longer than one that comes here
const LOW := [.8, .3]                        # seconds before it comes down: a gun does not turn to a rocket, shell or bomb that is so low, and it gives up on the one it shoots at
const WIDE := 40.0                           # metres around the explosion: when nothing of ours is that near, a falling rocket, shell or bomb is left alone
const HAND := 5.0                            # the player's main gun shoots by itself when it was not fired for so long
const AREA := 30000.0                        # metres: a missile for a light spy drone only when nothing else that flies is known within this
const LITE := [.022, .5]                     # a close-in gun at a light spy drone: chance a second at its best, and the share of the magazine it keeps for missiles
const SURF := 28000.0                        # missiles against aircraft reach ships only this far, and do this share of their damage
const SURF_DMG := .5
var g; var t := 0.0; var crew: Array = []; var foes := [[], []]; var claims := {}; var flak: Array = []; var types := {}; var log := {guns = 0, msl = 0} # foes: what team 0, 1 has to stop; claims: missiles on their way to a unit
func clear() -> void: foes = [[], []]; claims = {}; flak = []; crew = []; t = 0
func table(e: Ent) -> Dictionary: # {} when it has no such defence
	if e.prot != null: return e.prot
	var k := "%s/%s/%d" % [e.type, e.fac, e.gen if e.unit else 1]
	if not types.has(k):
		var n: String = e.type + ("_old" if e.unit and e.gen == 0 else ""); var D: Dictionary = Map.meta.SHIELD.who.get(n, {}).get(e.fac, {}); types[k] = {} if e.unit and e.gen == 0 and e.type != "ship" else D # the old gun vehicles cannot hit missiles
	e.prot = types[k]; return e.prot
func gun(k: String) -> Dictionary: return Map.meta.SHIELD.guns[k]
func state(e: Ent) -> Dictionary:
	if e.sh.is_empty(): e.sh = {guns = table(e).get("guns", []).map(func(q): return {k = q[0], at = Vector3(q[1], q[2], q[3]) if q.size() > 1 else Vector3.INF, yaw = deg_to_rad(q[4]) if q.size() > 4 else 0.0, left = float(gun(q[0]).secs), rel = 0.0, tgt = null, sw = 0.0, idle = 0.0}), air = [], near = {da = 0, dr = 0.0, dc = 0.0}, deck = null, hand = -99.0}
	return e.sh
func calm(e: Ent) -> bool: # nothing else in the air around it that its missiles are for
	for u in foes[e.team]: if u.alive and u.dom != "sea" and not g.drn.small(u) and sees(e, u) and u.pos.distance_to(e.pos) < AREA: return false
	for p in g.threats: if p.team != e.team and not p.dead and p.w.k != "shell" and p.pos.distance_to(e.pos) < AREA: return false
	return true
func covers(e: Ent, u: Ent) -> bool: return u.dom == "drone" and e.unit and table(e).has("msl") # the missiles of its defence take care of drones, those of its loadout are kept for aircraft

func update(dt: float) -> void:
	t -= dt; var scan := t <= 0; if scan: t = SCAN; _look()
	_bursts()
	var any := [not g.threats.is_empty() or not foes[0].is_empty(), not g.threats.is_empty() or not foes[1].is_empty()]
	for e: Ent in crew:
		if not e.alive or e.out or e.in_v != null: continue
		var D: Dictionary = e.prot; var busy: bool = any[e.team]; if e.sh.is_empty(): if not busy: continue
		else: state(e)
		if D.has("guns"): _guns(e, D, dt, scan and busy)
		if D.has("msl") and (scan and busy or e.dc > 0 or e.dr > 0): _launcher(e, D.msl, e, dt, scan and busy and not g.emc.off(e))
		if D.has("near"): _launcher(e, D.near, e.sh.near, dt, scan and busy)
		if scan and e.type == "ship": _deck(e)
func _look() -> void:
	g.threats = g.projs.filter(func(p): return not p.dead and not p.cos and p.itgt == null and (p.w.k == "missile" or p.w.k == "bomb" or p.w.k == "rocket" or p.w.indirect) and not (p.tgt and p.tgt.cls == "air"))
	claims = {}; for p in g.projs: if p.tgt != null and not p.dead: claims[p.tgt] = claims.get(p.tgt, 0) + 1
	for p in g.threats: p.aimed = 0
	crew = []; foes = [[], []]
	for u: Ent in g.live:
		if not (table(u) if u.prot == null else u.prot).is_empty(): crew.append(u)
		if not u.sh.is_empty() and u.alive: for q in u.sh.guns: if q.tgt is Dictionary: q.tgt.aimed = q.tgt.get("aimed", 0) + 1 # guns of one place share the work
		if not u.unit: continue
		if u.unit and not u.alive or u.in_v != null or not u.fall.is_empty(): continue
		if (u.dom == "drone" or (u.cls == "air" and not u.gnd) or (u.dom == "sea" and g.nav.boat(u))): foes[1 - u.team].append(u)
	if g.nat != null: g.nat.sky(g.threats, foes)
func _shots(e: Ent, r: float, guns: bool) -> Array: return g.nat.shots(e.team, e.pos, r, guns) if g.nat != null else g.threats # those that can be near enough, or all
func _flyers(e: Ent, r: float, spy: float) -> Array: return g.nat.flyers(e.team, e.pos, r, spy) if g.nat != null else foes[e.team]
func sees(e: Ent, u: Ent) -> bool: return g.spotted[e.team].get(u, 0.0) >= g.match_t
func _in(e: Ent, pos: Vector3, vel: Vector3) -> float: # seconds until it is here, when it comes closer
	var r: Vector3 = e.pos - pos; var d := maxf(r.length(), 1); return d / maxf(20.0, (vel - e.vel).dot(r) / d)

func _past(p: Dictionary) -> float: # it flew past us to a neighbour, who may need help: seconds until it is there, INF when it missed its target
	var to: Vector3 = g.alm.dest(p) - p.pos; return to.length() / maxf(60, p.vel.length()) + OTHERS if to.dot(p.vel) > 0 else INF

# rockets, shells, bombs and ballistic missiles come down where they were thrown: that place decides whether they are worth it. Cruise missiles and others that steer to a target fly low on purpose
func falls(p: Dictionary) -> bool: return g.alm.kind(p.w) in ["rocket", "shell", "bomb", "ballistic"]
func left(p: Dictionary) -> float: # seconds until it is on the ground
	var a: float = p.g if p.g > 0 else 9.8; return (p.vel.y + sqrt(p.vel.y * p.vel.y + 2 * a * maxf(0, p.pos.y - Map.ghw(p.pos)))) / a
func lands(p: Dictionary) -> Vector3:
	if p.tgt != null and p.tgt.alive or p.tpt != Vector3.INF: return g.alm.dest(p)
	var a: float = p.g if p.g > 0 else 9.8; var c: Vector3 = g.alm.dest(p) # and once more with the height of the ground there
	for i in 2: c = p.pos + p.vel * Vector3(1, 0, 1) * ((p.vel.y + sqrt(maxf(0, p.vel.y * p.vel.y + 2 * a * (p.pos.y - Map.ghw(c))))) / a); c.y = Map.ghw(c)
	return c
func harms(tm: int, p: Dictionary) -> bool: # does it hit anything of this side? Asked again every second, because vehicles move and rockets burn for a while
	if p.get("hz_t", -1.0) > g.match_t: return p.hz
	p.hz_t = g.match_t + 1.0; p.hz = _harms(tm, p); return p.hz
func _harms(tm: int, p: Dictionary) -> bool:
	if p.tgt != null and p.tgt.alive: return p.tgt.team == tm
	var c := lands(p); var r: float = p.w.splash + WIDE; var s := left(p)
	for e in g.around(tm, c, r + 250):
		if not e.alive or e.dom == "drone" or e.cls == "air" and not e.gnd or g.foot.has(e.type): continue
		var q: Vector3 = e.pos + e.vel * s - c; if Vector2(q.x, q.z).length() < r + (g.hull(e)[2] if g.hulled(e) else e.r): return true
	for S in g.sites[tm]: for e in S.structs: if e.alive and g.foot.has(e.type) and minf(e.center().distance_to(c) - e.r * .6, g.off_base(e, c)) < r: return true
	var i := Map._vc(c.x + Map.ox, c.z + Map.oz)
	return i >= 0 and Map.vmask[i] & 2 != 0 and Array(Map.bhash[Vector2i(floori((c.x + Map.ox) / 500.0), floori((c.z + Map.oz) / 500.0))]).any(func(k): return Map.br[k].up and g.bri.gap(Map.br[k], c) < r)

# ---------------- close-in guns and machine guns ----------------
func _near(p: Dictionary) -> float: return (1.0 + p.w.stl) / 2 # guns find a stealthy missile late too, but they have cameras as well
func _guns(e: Ent, D: Dictionary, dt: float, scan: bool) -> void:
	var G: Array = e.sh.guns; var L := []
	if scan:
		var far := 0.0; for q in G: far = maxf(far, gun(q.k).r)
		for p in _shots(e, far, true):
			if p.team == e.team or p.dead or p.gone: continue
			var d: float = p.pos.distance_to(e.pos); if d >= far * _near(p) or falls(p) and (left(p) < LOW[0] or not harms(e.team, p)): continue
			if d < 500 or (e.pos - p.pos).dot(p.vel) > 0: L.append([_in(e, p.pos, p.vel), p, d])
			else: var s := _past(p); if s < INF: L.append([s, p, d])
		for u: Ent in _flyers(e, far, g.drn.FLAK):
			if not u.alive: continue
			var d: float = u.pos.distance_to(e.pos); if d < (g.drn.FLAK if g.drn.spy_(u) else far) and sees(e, u): L.append([_in(e, u.pos, u.vel) + (3.0 if u.dom == "sea" else 60.0 if g.drn.spy_(u) else 0.0), u, d])
		L.sort_custom(func(a, b): return a[0] < b[0])
	for q in G:
		var K := gun(q.k)
		if q.rel > 0: q.rel -= dt; if q.rel <= 0: q.left = K.secs
		if q.rel > 0: q.tgt = null; continue
		if q.tgt != null and not _good(e, q, K, q.tgt): q.tgt = null
		if scan and not L.is_empty(): # nobody else shoots at it yet; with nothing left over two guns take the same one
			var best = null; var bs := 1e18
			for c in L: if _good(e, q, K, c[1]): var s: float = c[0] * (1.0 if c[1] is Dictionary or K.p > 0 else .8) + 6.0 * _taken(G, q, c[1]) - (1.5 if q.tgt != null and is_same(q.tgt, c[1]) else 0.0); if s < bs: bs = s; best = c[1]
			if best != null and (q.tgt == null or not is_same(q.tgt, best)): q.sw = 0.0 if best is Dictionary and q.tgt == null and q.idle > 1 and g.alm.early(best) else SWING; _aims(q, best)
		if q.tgt == null:
			q.idle += dt; if q.idle > (QUIET if e.unit else g.cnd.CALM) and q.left < K.secs: q.left = minf(K.secs, q.left + K.secs / K.rel * dt)
			continue
		q.idle = 0.0; if q.sw > 0: q.sw -= dt; continue
		_burst(e, q, K, dt); if q.left <= 0: q.left = 0.0; q.rel = K.rel
func _taken(G: Array, q: Dictionary, x) -> int: # how many other guns shoot at it already
	if x is Dictionary: return x.get("aimed", 0) - (1 if q.tgt != null and is_same(q.tgt, x) else 0)
	return G.filter(func(o) -> bool: return o != q and o.tgt != null and is_same(o.tgt, x) and gun(o.k).p > 0).size()
func _aims(q: Dictionary, x) -> void:
	if q.tgt is Dictionary: q.tgt.aimed = q.tgt.get("aimed", 1) - 1
	q.tgt = x; if x is Dictionary: x.aimed = x.get("aimed", 0) + 1
func _good(e: Ent, q: Dictionary, K: Dictionary, x) -> bool:
	var pos: Vector3 = x.pos
	if x is Dictionary:
		if K.p <= 0 or x.dead or x.gone or falls(x) and (left(x) < LOW[1] or not harms(e.team, x)): return false
	elif not x.alive or x.gnd or not sees(e, x): return false
	if x is Ent and g.drn.spy_(x):
		if K.p <= 0 or q.left < K.secs * LITE[1] or pos.distance_to(e.pos) > g.drn.FLAK: return false
	elif pos.distance_to(e.pos) > (K.r * _near(x) if x is Dictionary else K.r): return false
	return not e.unit or absf(angle_difference(e.yaw + q.yaw, atan2(pos.x - e.pos.x, pos.z - e.pos.z))) < ARC
func _burst(e: Ent, q: Dictionary, K: Dictionary, dt: float) -> void: # fires only while there is something to hit, so what a short burst leaves is there for the next one
	var x = q.tgt; q.left -= dt; log.guns += 1; var d: float = x.pos.distance_to(e.pos); var near: float = 1.25 - d / K.r
	if not e.unit: g.aim_at(e, x.pos); if e.m.has("turret"): e.m.turret.rotation.y = e.aim_yaw - e.yaw; if e.m.has("pivot"): e.m.pivot.rotation.x = -clampf(e.aim_pitch, -.2, 1.5)
	if g.near_cam(e.pos, 6000) and (K.p > 0 or randf() < .35):
		var mp: Vector3 = e.center() + Vector3(0, 3, 0)
		if q.at != Vector3.INF: mp = e.pos + q.at.rotated(Vector3.UP, e.yaw)
		elif not e.unit and not e.m.mz.is_empty(): mp = e.m.mz[0][0].global_transform * e.m.mz[0][1]
		var c: Vector3 = x.pos if x is Dictionary else x.center(); g._proj(g.W.phx, e, e.team, mp, ((c + x.vel * d / 1100 - mp).normalized() + g.fx.rv(.012)) * 1100, "tracer", minf(2.4, d / 1100 + .25)).cos = true; g.fx.muzzle(mp, 1.6 if K.p > 0 else .7); if randf() < .3: g.fx.sfx(K.snd, e.pos, .9 if K.p > 0 else .5)
	if x is Dictionary: if randf() < dt * K.p * g.hardness(x) * (CRUISE if g.alm.kind(x.w) == "cruise" else 1.0) * near: g.shoot_down(x, e); q.tgt = null
	if x is Dictionary: return
	if g.drn.spy_(x):
		if randf() < dt * LITE[0] * clampf(1.6 - d / g.drn.FLAK, .5, 1): g.kill(x, e); q.tgt = null
	elif x.dom == "drone" or x.d.has("ram"):
		if randf() < dt * K.q[0 if x.d.has("ram") else 1 if g.drn.small(x) else 2] * (near + .15): g.kill(x, e); q.tgt = null
	elif randf() < dt * 5: g.damage(x, K.dps * .2 * near * (.55 if x.dom == "sea" else 1.0), e) # one good burst in five

# ---------------- missiles ----------------
func own(e: Ent) -> Dictionary: # the missile against aircraft it carries, else the plain interceptor
	for w in e.w: if w.k == "missile" and w.lock == "air": return w
	return g.W.icpt
func _launcher(e: Ent, M: Dictionary, s, dt: float, scan: bool) -> void: # s: who counts the magazine (da missiles used, dr reload, dc until the next launch), the unit or its second launcher
	if s.dc > 0: s.dc -= dt
	if s.dr > 0: s.dr -= dt; if s.dr <= 0: s.da = 0
	if not scan or s.dc > 0 or s.dr > 0: return
	var A: Array = e.sh.air; if not A.is_empty(): A.assign(A.filter(func(o) -> bool: return not o.gone and not o.dead and ((o.itgt != null and not o.itgt.dead) or o.tgt != null)))
	if A.filter(func(o): return o.by == M.r).size() >= M.ch: return
	var best = null; var bs := 1e18; var from: Vector3 = e.pos + Vector3(0, 12, 0)
	for p in _shots(e, M.r, false):
		if p.team == e.team or p.dead or p.gone or p.claim > 0 or p.w.k == "shell" or p.w.k == "rocket": continue
		var bal: bool = p.w.strat and p.w.ballistic; if (M.has("only") and not bal) or (bal and not _bal(e, M)): continue
		var d: float = p.pos.distance_to(e.pos); if d >= M.r * p.w.stl or d < 250 or (d > 2500 and (e.pos - p.pos).dot(p.vel) < 0): continue
		var tt := _in(e, p.pos, p.vel); if tt < bs and Map.los(from, p.pos): bs = tt; best = p
	if not M.has("only"):
		for u: Ent in _flyers(e, M.r, g.drn.SHOT):
			if not u.alive or u.dom == "sea" or claims.has(u) or not sees(e, u) or (u == e.tgt and not e.is_player and u.dom != "drone" and not e.w.is_empty()): continue
			if g.drn.spy_(u): # only when there is nothing else to do
				var o := own(e); if best != null or M.has("w") or u.pos.distance_to(e.pos) > maxf(M.r, o.get("rng", 0.0) * .8) or not g.drn.missile(e, u, u.pos.distance_to(e.pos)): continue
				bs = 1e17; best = u; continue
			var slow := false
			if u.dom == "drone": if u.wp.dmg <= 0 or g.drn.small(u): continue
			if u.dom == "drone": slow = u.wp.spd < 120; if slow and s.da >= M.mag * SLOW: continue
			var d: float = u.pos.distance_to(e.pos) / maxf(.3, u.stealth); if d >= M.r or d < 400: continue
			var tt := _in(e, u.pos, u.vel) + (LATER.slow if slow else 0.0 if u.dom == "drone" else LATER.plane); if tt < bs and Map.los(from, u.center()): bs = tt; best = u
	if best != null: _launch(e, M, s, best)
	if best is Ent and g.drn.spy_(best): g.drn.shots[best] = g.match_t
func _bal(e: Ent, M: Dictionary) -> bool: return M.has("bal") and (not M.has("need") or e.w.any(func(w): return w.key == M.need))
func _launch(e: Ent, M: Dictionary, s, x) -> void:
	var at: Vector3 = x.pos if x is Dictionary else x.center(); var mp: Vector3 = e.center() + Vector3(0, 4, 0); var dr: Vector3 = (at - mp).normalized(); dr.y = maxf(dr.y, .45)
	if M.has("at"): mp = e.pos + Vector3(M.at[0], M.at[1], M.at[2]).rotated(Vector3.UP, e.yaw)
	elif e.type == "ship" and e.gen > 0: mp = e.node.global_transform * e.m.mz[1 + log.msl % 2][1] if e.m.mz.size() > 2 else mp; dr = Vector3.UP # out of the vertical cells, bow and stern in turn
	elif not e.unit and not e.m.mz.is_empty(): mp = e.m.mz[0][0].global_transform * e.m.mz[0][1]; dr = g.art.tube(e.m.mz[0])
	var w: Dictionary = g.W[M.w] if M.has("w") else own(e); var o: Dictionary
	if x is Dictionary:
		var bal: bool = x.w.strat and x.w.ballistic
		o = g._proj(g.W.icpt, e, e.team, mp, dr.normalized() * 500, g.look_of(w, e, "") if w.key != "icpt" else "icpt", 70); o.itgt = x; o.pk = M.pk * (M.bal if bal else 1.0); x.claim += 1
	else: # a real missile: it can be jammed, dodged and fooled like any other
		if w.key == "icpt": w = g.W.sm2
		o = g._proj(w, e, e.team, mp, dr.normalized() * 300, "missile", 60); o.tgt = x; o.mx = w.spd; claims[x] = 1
	o.tip = true; o.spd = o.vel.length(); o.trail = true; o.by = M.r; e.sh.air.append(o); s.dc = M.every; s.da += 1; log.msl += 1; if s.da >= M.mag: s.dr = M.rel
	g.fx.sfx("launch", mp)

# ---------------- main gun of a destroyer: boats, sea drones and slow drones, whatever its missiles do ----------------
func _deck(e: Ent) -> void:
	e.sh.deck = null; if e.w.is_empty() or e.w[0].k != "shell" or (e.is_player and g.match_t - e.sh.hand < HAND) or g.mis.jobs.has(e): return
	var best: Ent = null; var bs := 1e18
	for u: Ent in _flyers(e, DECK[1], DECK[1]):
		if not u.alive or not sees(e, u) or (u.cls == "air" and u.dom != "drone"): continue
		var d: float = u.pos.distance_to(e.pos); var sea: bool = u.dom == "sea"; if d < DECK[0] or d > (DECK[1] if sea else DECK[2]) or (not sea and u.wp.dmg <= 0): continue
		var s := _in(e, u.pos, u.vel) * (.6 if u.d.has("ram") else 1.0); if s < bs and (not sea or g.eye(e, u)): bs = s; best = u
	e.sh.deck = best; if best == null: return
	g.aim_at(e, best.center()); if not g.ready_w(e, 0): return
	var w: Dictionary = e.w[0]; var c := best.center(); var ap := c; for i in 3: ap = c + best.vel * (ap.distance_to(e.pos) / w.spd * 1.02)
	e.aim_pitch = g.ballistic(e.center(), ap, w.spd, w.g)[1]
	if best.dom == "sea": g.fire(e, 0, ap + g.fx.rv(minf(c.distance_to(e.pos), 6000) * g.DF.spread * (g.nav.LAY if best.d.has("ram") else 1.0)) * Vector3(1, .4, 1), null); return
	var mine: bool = e.is_player; e.is_player = false; var ok: bool = g.fire(e, 0, ap, null); e.is_player = mine; if not ok: return # the camera does not follow these
	var o: Dictionary = g.projs[-1]; var tof: float = ap.distance_to(o.pos) / w.spd; o.vel = (ap - o.pos) / tof; o.cos = true; o.life = tof; flak.append([g.match_t + tof, best, e])
func _bursts() -> void: # shells that explode next to a drone
	for q in flak.filter(func(f): return f[0] <= g.match_t):
		flak.erase(q); var u: Ent = q[1]; if not u.alive or not q[2].alive: continue
		g.fx.boom(u.pos + g.fx.rv(14), 3); if randf() < FLAK[0 if g.drn.small(u) else 1 if u.wp.spd < 120 else 2]: g.kill(u, q[2])

# ---------------- for the player and for saved games ----------------
func line(e: Ent) -> String: # what the defence of the ship has left, shown while the player steers it
	var D := table(e); if D.is_empty(): return ""
	var s := state(e); var out := []; var C: Array = s.guns.filter(func(q): return gun(q.k).p > 0)
	if not C.is_empty(): out.append("%s %s" % [gun(C[0].k).n, " + ".join(C.map(func(q): return "loading %d s" % ceili(q.rel) if q.rel > 0 else "%d s" % ceili(q.left)))])
	if D.has("msl"): out.append("Defence missiles " + ("loading %d s" % ceili(e.dr) if e.dr > 0 else str(int(D.msl.mag - e.da))))
	return " · ".join(out)
func pack(e: Ent) -> Array: return [e.da, e.dr, e.sh.guns.map(func(q): return [q.left, q.rel]), e.sh.near.da, e.sh.near.dr] if not e.sh.is_empty() else []
func unpack(e: Ent, L: Array) -> void:
	if L.is_empty() or table(e).is_empty(): return
	state(e); e.da = L[0]; e.dr = L[1]; e.sh.near.da = L[3]; e.sh.near.dr = L[4]; for i in mini(L[2].size(), e.sh.guns.size()): e.sh.guns[i].left = L[2][i][0]; e.sh.guns[i].rel = L[2][i][1]
