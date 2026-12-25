extends RefCounted
# Transport planes (g.haul): vehicles and soldiers board at an airbase, fly to where they are needed and come down by parachute, or roll out at another airbase.
# Takeoff and landing are in airops.gd. Models and data: src/js/detail_cargo.js; d.hold is the room for freight in the units of WT.
# Ent.job, on a plane: {wait units that are on their way to it, x, z where to, t seconds so far} while it loads, {out seconds until the next one} while it drops.
# Ent.ride, on a unit: the plane it is going to board. Ent.fall: {t, n parachute} while it hangs in the air.
const WT := {inf = 1, hmv = 4, apc = 4, fpv = 4, aa = 5, jam = 5, dradar = 5, kam = 6, mlrs = 8, tank = 8, spg = 8}
const NEAR := 150.0      # how close a unit comes to the plane to board
const REACH := 30000.0   # how far vehicles drive to an airbase for a lift, soldiers walk a tenth of it
const LOW := 320.0       # height of the drop above the ground
const GAP := .55         # seconds between two of them
const SINK := {inf = 6.0}; const HEAVY := 8.5 # metres per second under the parachute
const HOME := 2300.0     # an order this close to an airbase of your own means: land there
var g; var t := 0.0

func is_plane(u: Ent) -> bool: return u.type == "cargo"
func weight(u: Ent) -> int: return WT.get(u.kin, 99) + u.cargo.size()
func used(v: Ent) -> int: return v.cargo.reduce(func(n, c): return n + weight(c), 0)
func hold(v: Ent) -> int: return int(v.d.get("hold", 0))
func fits(u: Ent, v: Ent) -> bool: return u.is_player or weight(u) <= hold(v) - used(v) # there is always a seat for the player
func can_ride(u: Ent) -> bool: return u.unit and u.alive and WT.has(u.kin) and not u.extra and u.in_v == null and u.fall.is_empty()
func parked(v: Ent) -> bool: return v.gnd and absf(v.speed) < 2 and v.op.get("st", "") in ["park", "serve"]
func what(L: Array) -> String: # "2 tanks, 8 soldiers"
	var n := {}; for c in L: n[c.type] = n.get(c.type, 0) + 1
	return ", ".join(n.keys().map(func(k): return "%d %s" % [n[k], ("soldier" if n[k] == 1 else "soldiers") if k == "inf" else g.udef(L[0].team, k).n if n[k] == 1 else g.cmd.SHORT[k].to_lower()]))
func agl(v: Ent) -> float: return v.pos.y - Map.ghw(v.pos)
func strip(team: int, w: Vector2) -> Ent: # the airbase of this side at a place on the map
	for b in g.ops.bases(team, ""):
		if Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz).distance_to(w) < HOME: return b
	return null
func dry(w: Vector2) -> bool: return Map.height(w.x, w.y) > .4 and Map.cell(w.x, w.y) & 16 != 0

# ---------------- in and out ----------------
func stow(u: Ent, v: Ent) -> bool:
	if not can_ride(u) or not v.alive or v.team != u.team or not fits(u, v): return false
	v.cargo.append(u); u.in_v = v; u.ride = null; u.ord = {}; u.pos = v.pos; u.vel = Vector3.ZERO; u.speed = 0; u.node.visible = false; u.tgt = null; u.goal = Vector3.INF; return true
func drop(u: Ent) -> void: # out of the ramp, on a parachute
	var v: Ent = u.in_v; v.cargo.erase(u); u.in_v = null; u.pos = v.pos - v.fwd * (v.r + 5) - Vector3(0, 3, 0); u.vel = v.vel * .55; u.yaw = v.yaw; u.speed = 0; u.vy = 0; u.goal = Vector3.INF; u.gt = 0; u.fall = {t = 0.0, n = null}
	u.ord = g.tr.order_at(v.ord.x, v.ord.z) if not v.ord.is_empty() and v.ord.tgt == null and v.team == 0 and g.tr.commanding() else {}; u.node.position = u.pos; u.node.rotation = Vector3(0, u.yaw, 0)
func falling(u: Ent, dt: float) -> void: # every step instead of what it does on the ground
	var f := u.fall; f.t += dt; var gr := Map.ghw(u.pos)
	if f.t > .9 and f.n == null: _open(u)
	var sink: float = SINK.get(u.type, HEAVY); u.vel.x = lerpf(u.vel.x, 1.5, minf(1, dt * .9)); u.vel.z = lerpf(u.vel.z, .8, minf(1, dt * .9))
	u.vel.y = maxf(u.vel.y - 9.8 * dt, -30) if f.n == null else lerpf(u.vel.y, -sink, minf(1, dt * 1.6)); u.pos += u.vel * dt
	if u.pos.y > gr + .1: return
	if Map.gh(u.pos) <= .3: cut(u); g.kill(u, null); return # into the water
	u.pos.y = gr; var p: Vector3 = g.col.open(u.pos, .8 if u.kin == "inf" else 3.5); if p.distance_to(u.pos) < 60: u.pos = p; u.pos.y = Map.gh(p)
	u.vel = Vector3.ZERO; u.last = u.pos; u.fall = {}; var n = f.n; g.tr.rethink(u)
	if n != null and is_instance_valid(n): # the canopy falls together
		var tw: Tween = n.create_tween(); tw.set_parallel(true); tw.tween_property(n, "scale:y", n.scale.y * .04, 1.6); tw.tween_property(n, "position", Vector3(7, .3, 3), 1.6); tw.chain().tween_interval(6.0); tw.chain().tween_callback(n.queue_free)
	if u.kin != "inf" and g.near_cam(u.pos, 1500): for k in 8: g.fx.emit(0, u.pos + g.fx.rv(2), g.fx.rv(2) + Vector3(0, 1.5, 0), 1.6, 1.0, 4, Color(.55, .48, .36, .4), 1.0)
func _open(u: Ent) -> void:
	var one: bool = u.kin == "inf"; var n := Node3D.new(); u.node.add_child(n); u.fall.n = n; n.position = Vector3(0, 1.5 if one else 2.4, 0)
	var many := 1 if one else 3 if weight(u) >= 8 else 2 # a cluster for vehicles
	for k in many:
		var c: Node3D = Models.build(u.fac, "chute", u.team).root; n.add_child(c); var a := TAU * k / many
		if one: c.scale = Vector3.ONE * .55
		else: c.scale = Vector3.ONE * 1.15; c.rotation = Vector3(cos(a) * .34, 0, sin(a) * -.34)
	n.scale = Vector3(.15, .8, .15); n.create_tween().tween_property(n, "scale", Vector3.ONE, 1.1)
func cut(u: Ent) -> void: # shot down under its parachute: the wreck lies below
	if u.fall.is_empty(): return
	if u.fall.n != null and is_instance_valid(u.fall.n): u.fall.n.queue_free()
	u.fall = {}; u.pos.y = Map.ghw(u.pos)

# ---------------- the airlift the commander orders ----------------
func planes(team: int) -> Array: return g.live.filter(func(v): return is_plane(v) and v.team == team and not v.is_player)
func idle(v: Ent) -> bool: return v.job.is_empty() and v.cargo.is_empty()
func call_up(L: Array, w: Vector2) -> String: # these units want to be at w; tells the player what happens
	if g.city.on() and g.city.deep(w.x, w.y): return g.city.NO
	var team := 0; var b := strip(team, w); if b == null and not dry(w): return "They cannot come down there"
	var U: Array = L.filter(can_ride); if U.is_empty(): return "Select vehicles or soldiers first, then where they should go"
	var P: Array = L.filter(func(v): return is_plane(v)); if P.is_empty(): P = planes(team)
	if P.is_empty(): return "You have no transport plane yet" + (g.opt.t(", research it with {U}") if g.tech.gen(0, "cargo") < 0 else g.opt.t(", deploy one with {I}"))
	P = P.filter(idle); if P.is_empty(): return "All transport planes are busy"
	U.sort_custom(func(a, c): return weight(a) > weight(c)); var far := 0; var big := 0; var went := 0; var used_p := {}
	for u in U:
		var best: Ent = null; var bd := 1e18; var near := false; var room := false
		for v in P:
			var at := base_of(v); if at == null or is_same(at, b): continue
			var d: float = at.pos.distance_to(u.pos); if d > REACH * (.1 if u.kin == "inf" else 1.0): continue
			near = true; if hold(v) < weight(u): continue
			room = true; if v.job.has("wait") and v.job.wait.reduce(func(n, c): return n + weight(c), 0) + weight(u) > hold(v): continue
			d += 0.0 if used_p.has(v) else 5000.0; if d < bd: bd = d; best = v
		if best == null: far += int(not near); big += int(near and not room); continue
		if best.job.is_empty(): best.job = {wait = [], x = w.x, z = w.y, t = 0.0}; used_p[best] = true
		best.job.wait.append(u); u.ride = best; u.rtb = false; _to_plane(u); went += 1
	for v in used_p: if not v.gnd and v.op.is_empty(): v.ord = {}; g.ops.home(v)
	if went == 0: return "Too far from an airbase with a transport plane" if far > 0 else "Too heavy for the planes you have" if big > 0 else "No room left in the planes"
	var s := "%d of %d units board %s for %s" % [went, U.size(), "a transport plane" if used_p.size() == 1 else "%d transport planes" % used_p.size(), g.cmd.place(w.x, w.y)]
	if b == null and danger(team).any(func(q): return Vector2(q[0], q[1]).distance_to(w) < q[2] - 1500): s += ". Enemy missiles reach that place"
	return s if went == U.size() else s + (", the rest is too far from an airbase" if far > 0 else ", the rest does not fit")
func base_of(v: Ent) -> Ent: # where it stands, or will land
	if v.op.has("b") and v.op.b.alive: return v.op.b
	var b: Ent = null; var bd := 1e18
	for q in g.ops.bases(v.team, ""): if g.ops.ok(q) and q.pos.distance_squared_to(v.pos) < bd: bd = q.pos.distance_squared_to(v.pos); b = q
	return b
func _to_plane(u: Ent) -> void:
	var v: Ent = u.ride; var b := base_of(v); if b == null: return
	var p: Vector3 = v.pos if v.gnd else b.pos; p = g.col.open(Vector3(p.x, 0, p.z), 4.0); u.ord = g.tr.order_at(p.x + Map.ox, p.z + Map.oz); g.pick_goal(u)
func leave_out(u: Ent) -> void: # it got another order
	if u.ride != null: if u.ride.job.has("wait"): u.ride.job.wait.erase(u)
	u.ride = null
func cancel(v: Ent) -> void:
	for u in v.job.get("wait", []): u.ride = null
	v.job = {}

# ---------------- every step ----------------
func update(dt: float) -> void:
	for v in g.live: if v.job.has("out"): _stick(v, dt)
	t -= dt; if t > 0: return
	t = .5
	for v in g.live:
		if not is_plane(v): continue
		if v.job.has("wait"): _boarding(v)
		if not parked(v) or v.cargo.is_empty() or v.is_player or v.ord.is_empty() or v.job.has("wait"): continue
		var b := strip(v.team, Vector2(v.ord.x, v.ord.z)) if v.ord.tgt == null else null
		if b != null and is_same(b, v.op.b): _roll_out(v)
	for u in g.live: if u.ride != null and not (u.ride.alive and u.ride.job.has("wait")): u.ride = null; u.ord = {}; g.tr.rethink(u)
func _roll_out(v: Ent) -> void: # at the airbase it was sent to; whoever finds no room beside the plane tries again
	var s := what(v.cargo); var n: int = g.tr.unload_all(v); if v.cargo.is_empty(): v.ord = {}
	if n > 0: say(v, "%s unloaded at %s" % [s, g.ops.name(v.op.b)])
func say(v: Ent, s: String) -> void: if v.team == 0 and not g.demo and (g.state == "cmd" or (g.player != null and g.player.in_v == v)): g.hud.feed(s.left(1).to_upper() + s.substr(1), 0, "", 0, "")
func _boarding(v: Ent) -> void:
	var j := v.job; j.t += .5; j.wait = j.wait.filter(func(u): return u.alive and u.ride == v)
	if parked(v):
		for u in j.wait.duplicate():
			var d := Vector2(u.pos.x - v.pos.x, u.pos.z - v.pos.z).length()
			if d < NEAR or (d < 500 and not u.ord.is_empty() and u.ord.done >= 0): if stow(u, v): j.wait.erase(u)
			else: u.ride = null; u.ord = {}; j.wait.erase(u)
			elif u.ord.is_empty() or (u.ord.done >= 0 and d > 500) or Vector2(u.ord.x - v.pos.x - Map.ox, u.ord.z - v.pos.z - Map.oz).length() > 700: _to_plane(u)
	elif not v.gnd and v.op.is_empty(): g.ops.home(v)
	if j.wait.is_empty() or (j.t > 900 and not v.cargo.is_empty()):
		for u in j.wait: u.ride = null; u.ord = {}
		v.job = {}; if v.cargo.is_empty(): return
		v.ord = g.tr.order_at(j.x, j.z); g.pick_goal(v); say(v, "%s: %s on board, taking off for %s" % [v.d.n, what(v.cargo), g.cmd.place(j.x, j.z)])
func holds(v: Ent) -> bool: # stays at its stand: nothing to carry, or nowhere to take it
	if v.job.has("wait"): return true
	if not v.cargo.is_empty() and not v.ord.is_empty(): return false
	if v.team == 0 and g.tr.commanding() and g.autonomy(0) < 2: return true # the commander says what it carries
	v.wt -= .02; if v.wt > 0: return true
	if v.cargo.is_empty(): _fill(v); v.wt = 12.0 if v.cargo.is_empty() else 40.0; return true # doors open for a while: the player may want to come along
	if v.goal == Vector3.INF or v.goal_p.is_empty(): g.pick_goal(v)
	return v.goal == Vector3.INF
func _fill(v: Ent) -> void: # by itself: units standing around at the base first, then new ones for supply
	for u in g.live: if u.team == v.team and u.dom == "ground" and not u.is_player and u.ord.is_empty() and u.ride == null and u.pos.distance_to(v.pos) < 700 and fits(u, v): stow(u, v)
	if v.team == 0 and g.tr.commanding() and not g.cmd.reinf: return
	var K := ["tank", "apc", "hmv", "aa", "spg"].filter(func(ty): return WT[ty] <= hold(v) - used(v) and g.avail(v.team, ty, v.fac)); K.shuffle()
	for ty in K.slice(0, 1):
		if g.tr.team_count(v.team) >= g.cap(v.team) or not g.tr.pay(v.team, ty, v.fac): break
		stow(g.make_unit(ty, v.team, v.pos, v.yaw, false, -1, v.fac), v)
	for i in mini(8, hold(v) - used(v)):
		if g.tr.team_count(v.team) >= g.cap(v.team) or not g.tr.pay(v.team, "inf", v.fac): break
		if not stow(g.make_unit("inf", v.team, v.pos, v.yaw, false, -1, v.fac), v): break
func goal(v: Ent) -> Vector3: # where the AI wants reinforcements: neutral flags, its own under attack, then short of an enemy one
	var L := []; var h: Dictionary = g.tr.home_base(v); if h.is_empty(): return Vector3.INF
	for p in g.points:
		var d := Vector2(p.x - v.pos.x - Map.ox, p.z - v.pos.z - Map.oz).length(); if d > 260000: continue
		if not g.city.ok(p): continue
		var s: float = d / 60000.0 + randf() * 1.5
		if p.owner == v.team: if g.defend[v.team].has(p): s -= .5
		else: continue
		elif p.owner < 0: s -= 1.5
		elif not g.focus[v.team].has(p): s += 1.5
		if g.S.mode != "destroy" or p.owner != 1 - v.team: L.append([s, p])
	if L.is_empty(): return Vector3.INF
	L.sort_custom(func(a, b): return a[0] < b[0]); var P: Dictionary = L[0][1]; v.goal_p = P; var q: Vector3 = g.ppos(P)
	if P.owner == 1 - v.team: q += (Map.local(h.x, h.z) - q).normalized() * 1600 # not right on top of them
	q.y = 0; return q if dry(Vector2(q.x + Map.ox, q.z + Map.oz)) else g.ppos(P)

# ---------------- flying ----------------
func danger(team: int) -> Array: # [x, z, reach] of the long-range missile sites at enemy bases that still work; everybody knows where bases are
	var L := []
	for s in g.sites[1 - team]: for e in s.structs:
		if e.type in ["sam", "msl"] and e.alive and not e.out and not e.w.is_empty(): L.append([e.pos.x + Map.ox, e.pos.z + Map.oz, float(e.w[0].rng) + 1500])
	return L
func route(a: Vector2, b: Vector2, D: Array) -> PackedVector2Array: # the shortest way that stays out of their reach, as far as start and end allow
	var C := []
	for q in D: var c := Vector2(q[0], q[1]); var r: float = minf(q[2], minf(c.distance_to(a), c.distance_to(b)) * .97); if r > 3000: C.append([c, r])
	var clear := func(p: Vector2, q: Vector2) -> bool: return C.all(func(k): return Geometry2D.get_closest_point_to_segment(k[0], p, q).distance_to(k[0]) >= k[1])
	if clear.call(a, b): return PackedVector2Array([b])
	var N := [a, b]
	for k in C: for i in 12: var p: Vector2 = k[0] + Vector2.from_angle(TAU * i / 12) * k[1] * 1.06; if Map.in_bounds(Map.local(p.x, p.y)) and C.all(func(o): return p.distance_to(o[0]) >= o[1]): N.append(p)
	var cost := [0.0]; var from := [-1]; var open := {0: true}; for i in N.size() - 1: cost.append(INF); from.append(-1)
	while not open.is_empty():
		var i := -1; for q in open: if i < 0 or cost[q] < cost[i]: i = q
		if i == 1: break
		open.erase(i)
		for j in N.size(): var c: float = cost[i] + N[i].distance_to(N[j]); if c < cost[j] - 1 and clear.call(N[i], N[j]): cost[j] = c; from[j] = i; open[j] = true
	if from[1] < 0: return PackedVector2Array([b]) # no way round
	var P := PackedVector2Array(); var n := 1
	while n > 0: P.insert(0, N[n]); n = from[n]
	return P
func _next(v: Ent, T: Vector3) -> Vector3: # where to steer now to get to T
	var w := Vector2(T.x + Map.ox, T.z + Map.oz); var me := Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz)
	if v.path.size() < 2 or Vector2(v.path[-2], v.path[-1]).distance_to(w) > 3000:
		v.path = PackedFloat64Array(); v.pi = 0; for q in route(me, w, danger(v.team)): v.path.append_array([q.x, q.y])
	while v.pi < v.path.size() - 2 and me.distance_to(Vector2(v.path[v.pi], v.path[v.pi + 1])) < 2500: v.pi += 2
	return T if v.pi >= v.path.size() - 2 else Map.local(v.path[v.pi], v.path[v.pi + 1])
func fly(v: Ent, dt: float) -> void:
	var b: Ent = null # an airbase to land at
	if v.job.has("wait") or v.cargo.is_empty():
		v.job.erase("out"); if v.job.is_empty() and not v.ord.is_empty(): v.ord = {}
		b = base_of(v)
	elif not v.ord.is_empty() and v.ord.tgt == null: b = strip(v.team, Vector2(v.ord.x, v.ord.z)); if b != null and not g.ops.ok(b): b = null
	if b != null: v.goal = b.pos; if b.pos.distance_to(v.pos) < 25000 and g.ops.home(v, b): return
	if b == null: if v.goal == Vector3.INF or (v.ord.is_empty() and v.goal_p.is_empty()): g.pick_goal(v)
	var T := v.goal if v.goal != Vector3.INF else v.pos + v.fwd * 9000
	if not v.ord.is_empty() and v.ord.tgt != null and v.ord.tgt.alive: T = v.ord.tgt.pos
	var to := Vector3(T.x - v.pos.x, 0, T.z - v.pos.z); var hd := to.length(); var f := Vector3(v.fwd.x, 0, v.fwd.z).normalized(); var W := _next(v, T); var des := Vector3(W.x - v.pos.x, 0, W.z - v.pos.z).normalized()
	var on := f.dot(des) > .985; var lead: float = v.speed * (v.cargo.size() * GAP / 2 + 1.0)
	if v.job.has("out"): des = f # straight on while they jump
	elif v.egress > 0: v.egress -= dt; des = f if hd > 1500 else -des # past it or badly in line: once around
	elif hd < 3500 and not on and f.dot(des) < .8: v.egress = 45.0
	elif b == null and hd < lead + 60 and on and agl(v) < 900: v.job = {out = 0.0}
	var gr := maxf(maxf(Map.ghw(v.pos), Map.ghw(v.pos + v.vel * 4)), maxf(Map.ghw(v.pos + v.vel * 9), Map.ghw(v.pos + v.vel * 15))); var want: float = gr + (LOW if hd < 9000 else float(v.d.alt))
	des.y = clampf((want - v.pos.y) * .003, -.16, .3); if v.pos.y < gr + 120: des.y = .4
	v.throttle = .12 if hd < 6000 or v.job.has("out") else .85; if v.flares > 0 and v.flare_cd <= 0 and randf() < dt and g.missile_on(v): g.drop_flares(v)
	g.fly(v, des.normalized(), dt)
func _stick(v: Ent, dt: float) -> void: # one after the other
	v.job.out -= dt; if v.job.out > 0: return
	if v.gnd or v.cargo.is_empty(): v.job = {}; return
	if agl(v) < 90: return
	v.job.out = GAP; if not v.job.has("s"): v.job.s = what(v.cargo)
	drop(v.cargo[0])
	if v.cargo.is_empty(): say(v, "%s dropped at %s" % [v.job.s, g.cmd.place(v.pos.x + Map.ox, v.pos.z + Map.oz)]); v.job = {}; v.ord = {}; v.goal = Vector3.INF; v.goal_p = {}; if g.player == v: g.hud.msg("Everything is out")

# ---------------- the player as pilot or passenger ----------------
func pilot() -> void: # G in a transport plane
	var v: Ent = g.player
	if not v.gnd:
		if v.cargo.is_empty(): g.tr.say("Nothing on board", true)
		elif agl(v) < 120: g.tr.say("Too low for parachutes, climb to 150 m", true)
		elif agl(v) > 3000: g.tr.say("Too high, go below 3000 m", true)
		else: g.hud.msg("Dropping %s" % what(v.cargo)); v.job = {out = 0.0}
		return
	if absf(v.speed) > 2: g.tr.say("Stop first", true); return
	if not v.cargo.is_empty(): var s := what(v.cargo); g.tr.unload_all(v); g.tr.say("%s unloaded" % s); return
	var N: Array = g.live.filter(func(u): return u != v and u.team == v.team and not u.is_player and can_ride(u) and u.pos.distance_to(v.pos) < 500); N.sort_custom(func(a, b): return weight(a) > weight(b))
	for u in N: stow(u, v)
	if v.cargo.is_empty(): v.cargo = []; g.tr.load_squad(v, 8)
	g.tr.say(g.opt.t("On board: %s · {G} over the target drops them") % what(v.cargo) if not v.cargo.is_empty() else "Nobody is near enough to board, 500 m at most", v.cargo.is_empty())
func jump(u: Ent) -> void: # the player rides along and leaves in the air
	if agl(u.in_v) < 120 or agl(u.in_v) > 3000: g.tr.say("Too low to jump" if agl(u.in_v) < 120 else "Too high to jump", true); return
	drop(u); u.ord = {}; g.cam_yaw = u.yaw; g.cam_pitch = -.35; g.tr.say("Your parachute opens by itself")

# ---------------- words and saving ----------------
func doing(u: Ent) -> Array: # [] when it has nothing to do with a transport plane
	if not u.fall.is_empty(): return ["Coming down by parachute", "move"]
	if u.ride != null: return ["On the way to a transport plane at " + g.ops.name(base_of(u.ride)) if base_of(u.ride) != null else "Waiting for a transport plane", "move"]
	if not is_plane(u): return []
	if u.job.has("wait") and parked(u): return ["Loading for %s, %d on board, waiting for %d" % [g.cmd.place(u.job.x, u.job.z).get_slice(",", 0), u.cargo.size(), u.job.wait.size()], "wait"]
	if u.job.has("wait"): return ["Coming to pick up %d units" % u.job.wait.size(), "move"]
	if u.job.has("out"): return ["Dropping its load", "move"]
	if parked(u) and u.cargo.is_empty(): return ["Ready to load at " + g.ops.name(u.op.b) if u.op.st == "park" else "Being serviced at " + g.ops.name(u.op.b), "wait"]
	if u.op.is_empty() and not u.cargo.is_empty() and u.goal != Vector3.INF: return ["Taking %s to %s" % [what(u.cargo), g.cmd.place(u.goal.x + Map.ox, u.goal.z + Map.oz).get_slice(",", 0)], "move"]
	return []
func pack(u: Ent, idx: Dictionary) -> Dictionary:
	if not u.fall.is_empty(): return {fall = true}
	return {x = u.job.x, z = u.job.z, t = u.job.t, w = u.job.wait.filter(func(q): return idx.has(q)).map(func(q): return idx[q])} if u.job.has("wait") else {}
func unpack(u: Ent, a: Dictionary, all: Array) -> void:
	if a.get("fall", false): u.fall = {t = 0.0, n = null}; return
	if not a.has("w"): return
	u.job = {wait = a.w.map(func(i): return all[i]), x = a.x, z = a.z, t = a.t}; for q in u.job.wait: q.ride = u
