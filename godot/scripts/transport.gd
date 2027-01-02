extends RefCounted
# Transports: boarding, squads, airlift AI, supply, repairs and what units decide for themselves.
# Same rules as src/js/transport.js and unitThink / updStrategy in src/js/command.js.
var g
func setup(game) -> void: g = game
func seats(v: Ent) -> int: return int(v.d.get("seats", 0))
func say(t: String, bad := false) -> void: g.hud.msg(t, Color(1, .69, .66) if bad else Color(.7, .85, 1))

func board(u: Ent, v: Ent) -> bool:
	if u.in_v != null or not v.alive or seats(v) == 0 or v.team != u.team or v.cargo.size() >= seats(v): return false
	v.cargo.append(u); u.in_v = v; u.pos = v.pos; u.vel = Vector3.ZERO; u.node.visible = false; u.tgt = null
	return true
func can_unload(v: Ent) -> bool: return v.gnd and absf(v.speed) < 3 if v.type == "cargo" else v.dom != "heli" or v.pos.y - Map.ghw(v.pos) < 9
func leave(u: Ent, k := 0, n := 1) -> bool:
	var v: Ent = u.in_v
	if v == null: return false
	for i in 8:
		var a: float = v.yaw + PI + ((float(k) / (n - 1) - .5) * 2.6 if n > 1 else 0.0) + i * .8
		var p: Vector3 = v.pos + Vector3(sin(a), 0, cos(a)) * (v.r + 3 + (4.0 if i > 3 else 0.0) + (k % 3 * 3.0 if n > 12 else 0.0))
		p.y = Map.stand(p)
		if p.y <= .3 or (i < 7 and not g.col.room(p, .8)): continue
		v.cargo.erase(u); u.in_v = null; u.pos = p; u.last = p; u.yaw = v.yaw; u.vy = 0; u.speed = 0; u.goal = Vector3.INF; u.gt = 0; g.sync(u, 0)
		return true
	return false
func unload_all(v: Ent, keep_player := false) -> int:
	var c: Array = v.cargo.duplicate(); var n := 0
	for k in c.size():
		var u: Ent = c[k]
		if keep_player and u.is_player: continue
		if leave(u, k, c.size()):
			n += 1
			if not v.ord.is_empty() and v.ord.tgt == null: u.ord = order_at(v.ord.x, v.ord.z); u.ord.stay = v.ord.stay
	return n
func squad_size(ty: String) -> int: return {uh60 = 7, ch47 = 14, apc = 8, cargo = 8}.get(ty, 3) # the usual number: the AI and everything that comes by itself
var men := {}  # how many soldiers the player wants in a new transport, by unit type: "Soldiers on board" on the deploy page and in the respawn window
var lack := "" # what to tell the player when the last squad was not complete, "" when it was
func most(ty: String) -> int: return int(g.udef(g.me, ty).get("seats", 0)) # seats of what the side builds now
func wanted(ty: String) -> int: return mini(men.get(ty, squad_size(ty)), most(ty))
func choose(ty: String, n: int) -> void: men[ty] = clampi(n, 0, most(ty))
func squad(v: Ent) -> int: return squad_size(v.type) if v.men < 0 else mini(v.men, seats(v)) # what this one starts with, and what a helicopter fetches
func load_squad(v: Ent, want: int) -> int: # the player's own transport may go over the unit limit
	var n := 0; lack = ""
	for i in want:
		if team_count(v.team) >= g.cap(v.team) + (want if v.is_player else 0): lack = "unit limit reached"; break
		if not pay(v.team, "inf", v.fac): lack = "no supply left"; break
		if not (g.haul.stow if v.type == "cargo" else board).call(g.make_unit("inf", v.team, v.pos, v.yaw, false, -1, v.fac), v): lack = "it is full"; break
		n += 1
	if lack != "": lack = "%d of %d soldiers got in, %s" % [n, want, lack]
	return n
func team_count(t: int) -> int:
	var n := 0
	for e in g.ents: if e.unit and e.alive and e.team == t and not e.is_player and not e.extra: n += 1
	return n
func commanding() -> bool: return g.S.role == "command" and not g.demo
func use_supply() -> bool: return commanding() or g.tech.on()
func pay(t: int, ty: String, f := "") -> bool:
	if not use_supply(): return true
	var c: int = g.tech.price(t, ty, f)
	if g.sup[t] < c: return false
	g.sup[t] -= c
	return true
func carry() -> void: # passengers stay with their vehicle
	for v in g.live:
		for c in v.cargo: c.pos = v.pos; c.vel = v.vel; for q in c.cargo: q.pos = v.pos; q.vel = v.vel # soldiers in a carrier in a plane

func home_base(u: Ent) -> Dictionary:
	var b := {}; var bd := 1e18
	for s in g.sites[u.team]:
		if not s.structs.any(func(e): return e.alive and not e.aux): continue
		var d: float = Map.local(s.x, s.z).distance_squared_to(u.pos) + (0.0 if s.structs.any(func(e): return g.fort.serves(e, u)) else 1e12) # one that works comes first
		if d < bd: bd = d; b = s
	if u.dom in ["ground", "heli"]: for s in g.fort.posts[u.team].values(): # a supply depot at a flag or a bridge
		var d: float = Map.local(s.x, s.z).distance_squared_to(u.pos); if d < bd and s.structs.any(func(e): return g.fort.serves(e, u)): bd = d; b = s
	return b
func repair_point(u: Ent, b: Dictionary) -> Vector3:
	if u.dom == "sea" and not g.nav.boat(u) or g.nav.boat(u) and g.nav.on_river(u).is_empty():
		var p: Ent = g.near_st(u.team, "port", u.pos)
		if p != null and p.ship_pt != Vector3.INF: return p.ship_pt
	var hp: Vector3 = g.pads.rest_at(u, b); if hp != Vector3.INF: return hp
	var at: Vector3 = Map.local(b.x, b.z)
	for e in b.structs: if g.fort.serves(e, u) and (e.aux == b.has("post")): at = e.pos; break
	var o := Vector3(randf_range(-60, 60), 0, randf_range(60, 90)) * (.5 if b.has("post") else 1.0); at += -o if Map.gh(at + o) < 1 else o; at.y = Map.ghw(at) # not in the harbour
	at = g.col.open(at, 16.0 if u.cls == "air" else 4.0, u.cls == "air")
	return at
func repair(dt: float) -> void: # units near a friendly base or port
	for e in g.live:
		if not e.unit or e.hp >= e.d.hp or e.dom == "jet": continue # aircraft land for that, see airops.gd
		var r: float = g.ops.near_port(e) if e.type == "cv" else 4500.0 if e.dom == "sea" else 900.0 if e.cls == "air" else 260.0
		for t in g.fort.places(e.team):
			var near := false
			for s in t.structs:
				if not g.fort.serves(s, e) or (e.dom == "sea" and s.type != "port"): continue
				if Vector2(s.pos.x - e.pos.x, s.pos.z - e.pos.z).length() < r: near = true; break
			if near: e.hp = minf(e.d.hp, e.hp + e.d.hp * .025 * dt); break

# transport helicopters: carry infantry to the goal, land, unload, fly home for the next squad
const LINGER := 240.0; const NEXT := 3000.0 # seconds a helicopter of a commander waits where it let its soldiers out; a flag further away than this is worth a flight
func _linger(u: Ent) -> bool: # job {drop = until when it waits, men = who got out, look}. When they go on to another flag by themselves it takes them there
	if not u.job.has("drop"): return false
	var J := u.job
	if not u.ord.is_empty() or not u.cargo.is_empty() or u.rtb or g.match_t > J.drop or u.quiet_t > g.match_t: u.job = {}; return false # an order, the time is over, or somebody shoots at it
	if g.match_t < J.look: return true
	J.look = g.match_t + 5
	var L: Array = J.men.filter(func(q): return soldier(q) and q.ord.is_empty() and not q.goal_p.is_empty() and q.goal_p.owner != u.team and far(q, u) < 1500 and g.ppos(q.goal_p).distance_to(q.pos) > NEXT)
	if L.is_empty(): return true
	var P: Dictionary = L[0].goal_p; call_up(L, [u]); if u.job.has("seat"): u.job.next = P
	return u.job.has("drop")
# Without an order a transport helicopter of a commander, or of Blue, flies only to flags its side does not hold. When somebody takes the flag on the way
# it turns to the next one, and without any it waits at its base with the soldiers on board. In City defence own cities under attack count too.
func picks(u: Ent) -> bool: return u.dom == "heli" and seats(u) > 0 and not u.extra and (u.team == 0 or g.hq.led(u.team)) and not g.demo and not g.hunt.on() and g.S.mode != "destroy"
func worth(P: Dictionary, t: int) -> bool: return P.owner != t or g.city.on() and g.defend[t].has(P)
func aims(u: Ent) -> Array: return g.nav.reach(u).filter(func(p): return g.city.ok(p) and worth(p, u.team))
func lift_goal(u: Ent, had: Dictionary) -> void: # keeps its flag as long as there is something to take
	var L := aims(u); var B := {}; var bs := 1e18
	if u.cargo.is_empty(): L = []
	for p in L:
		if is_same(p, had): B = p; break
		var s: float = (g.ppos(p).distance_to(u.pos) + 1500) * (.6 if g.focus[u.team].has(p) else 1.0); if s < bs: bs = s; B = p
	if B.is_empty():
		var b := home_base(u); if b.is_empty(): u.goal = u.pos
		else: u.rtb = true; u.wt = 0; u.goal = repair_point(u, b)
		return
	u.goal_p = B; if not is_same(B, had) or u.goal == Vector3.INF or u.goal.distance_to(g.ppos(B)) > 200: u.goal = g.ppos(B) + Vector3(randf_range(-25, 25), 0, randf_range(-25, 25))
func airlift(u: Ent, dt: float) -> void:
	var wait := _linger(u); var full := not u.cargo.is_empty(); var free: bool = not u.ord.is_empty() or g.autonomy(u.team) > 0 and u.rest <= g.match_t
	if not wait and not full and not u.rtb and u.ord.is_empty() and free: u.rtb = true; u.goal = Vector3.INF
	if full and free and not u.rtb and u.ord.is_empty() and not u.goal_p.is_empty() and not worth(u.goal_p, u.team) and picks(u) and Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() > 150: rethink(u) # taken in the meantime
	if u.goal == Vector3.INF: g.pick_goal(u)
	var d := Vector3(u.goal.x - u.pos.x, 0, u.goal.z - u.pos.z); var dd := maxf(1, d.length()); var gr: float = g.pads.under(u.pos); var h := u.pos.y - gr; if dd > 2500: var W: Vector3 = g.awy.next(u, u.goal); d = Vector3(W.x - u.pos.x, 0, W.z - u.pos.z).normalized() * dd
	var pick: bool = u.job.has("seat") # soldiers were called to it
	var land: bool = dd < 150 and free and (full or u.rtb or pick or wait or u.ord.has("lz")) and (u.ord.is_empty() or not u.ord.keep and u.ord.pat == 0); var sp: float = 0.0 if dd < 6 else minf(u.d.spd, dd * .35)
	var trip: bool = u.ord.has("lz") or u.ord.has("trip"); if trip and dd > 12 and h < 45 and g.col.bt.has(Vector2i(floori((u.pos.x + Map.ox) / g.col.T), floori((u.pos.z + Map.oz) / g.col.T))): sp *= clampf((h - 25) / 20, .02, 1) # straight up between the buildings of a base first
	if land and dd > 40 and not g.pads.tops.any(func(q): return Vector2(q[0] - Map.ox - u.goal.x, q[1] - Map.oz - u.goal.z).length() < 12): g.col.goal(u) # not into trees or onto a hangar
	u.vel.x += (d.x / dd * sp - u.vel.x) * minf(1, dt * .9); u.vel.z += (d.z / dd * sp - u.vel.z) * minf(1, dt * .9)
	var alt: float = gr if land and dd < (12 if trip else 40) else maxf(maxf(Map.ghw(u.pos + u.vel * 1.5), Map.ghw(u.pos + u.vel * 4)), gr) + (25.0 if land and not trip else 55.0)
	u.vel.y = clampf((alt - u.pos.y) * .8, -4.0 if h < 12 else -12.0, 18)
	if sp > 4: u.yaw += clampf(angle_difference(u.yaw, atan2(d.x, d.z)), -1.2 * dt, 1.2 * dt)
	if u.tgt != null and u.tgt.alive: g.aim_at(u, u.tgt.center())
	g.heli_move(u, dt)
	if not (land and dd < 40 and h < 3.5): u.wt = 0; return
	if pick or wait or u.ord.has("lz"): u.wt = 0; return # lz: flights.gd says who gets out
	u.wt += dt
	if full and not u.rtb:
		if u.wt > 1.5:
			var men := u.cargo.duplicate(); unload_all(u, true); u.wt = 0
			if not u.ord.is_empty() and g.autonomy(u.team) > 0: u.ord = {}
			if u.ord.is_empty() and g.hq.led(u.team) and u.cargo.is_empty(): u.job = {drop = g.match_t + LINGER, men = men, look = g.match_t + 5}; u.goal = u.pos
			elif u.ord.is_empty(): u.rtb = true; g.pick_goal(u)
	elif u.rtb and u.wt > 10:
		u.wt = 0
		if picks(u) and aims(u).is_empty(): return # nothing to take: it waits here
		if full or load_squad(u, squad(u)) > 0: u.rtb = false; g.pick_goal(u)

# ---------------- soldiers called to a truck, an APC or a transport helicopter ----------------
# The transport has job {wait = who is still coming, t, go = it drives to them, still = seconds without moving, walk = it cannot get closer} and an
# order with `lift`; the soldiers have an order with `board` = the transport. When everybody is in, its order has `full`: it waits with them on board.
const NEARBY := 120.0; const CALL := 250.0 # metres they walk to it by themselves; metres from which soldiers come to the player's own vehicle
var lift_t := 0.0
func soldier(u: Ent) -> bool: return u.unit and u.alive and u.kin == "inf" and not u.is_player and u.in_v == null and u.ride == null and u.fall.is_empty() and not u.extra
func lifts(v: Ent) -> bool: return v.unit and v.alive and seats(v) > 0 and v.in_v == null and not v.extra
func room(v: Ent) -> int: return seats(v) - v.cargo.size() - (v.job.wait.size() if v.job.has("seat") else 0)
func far(a: Ent, b: Ent) -> float: return Vector2(a.pos.x - b.pos.x, a.pos.z - b.pos.z).length()
func reachable(u: Ent, v: Ent) -> bool: return v.dom != "ground" or g.nav.isle(u.pos.x + Map.ox, u.pos.z + Map.oz) == g.nav.isle(v.pos.x + Map.ox, v.pos.z + Map.oz)
func call_up(L: Array, V: Array) -> int: # everybody goes to the nearest of these transports with a free seat. Returns how many are coming
	var n := 0
	for u in L:
		var v: Ent = null; for q in V: if u.team == q.team and room(q) > 0 and reachable(u, q) and (v == null or far(u, q) < far(u, v)): v = q
		if v == null: continue
		if u.ord.get("board") is Ent and u.ord.board.job.has("wait"): u.ord.board.job.wait.erase(u)
		if not v.job.has("seat"):
			v.job = {seat = true, wait = [], t = 0.0, go = false, still = 0.0, walk = false}
			if not v.is_player: v.rtb = false; v.ord = _here(v); v.ord.lift = true; g.pick_goal(v)
		g.haul.leave_out(u); u.rtb = false; u.ord = _here(u); u.ord.board = v; g.pick_goal(u); v.job.wait.append(u); n += 1
	return n
func _here(u: Ent) -> Dictionary: var o := order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); o.stay = true; return o
func _send(u: Ent, p: Vector3) -> void: u.ord.x = p.x + Map.ox; u.ord.z = p.z + Map.oz; u.ord.done = -1.0; g.pick_goal(u)
func call_off(v: Ent) -> void: # those who are not in yet stay where they are, those who had jumped out go on by foot
	if not v.job.has("seat"): return
	for u in v.job.wait:
		if not u.alive or u.in_v != null or u.ord.get("board") != v: continue
		u.ord = u.ord.get("back", {}); if u.ord.is_empty(): rethink(u)
		else: g.pick_goal(u)
	v.job = {}
func loading(dt: float) -> void:
	lift_t -= dt; if lift_t > 0: return
	lift_t = .25
	for v in g.live: if v.job.has("seat"): _load(v, .25)
func _load(v: Ent, dt: float) -> void:
	var J := v.job; J.t += dt
	if not v.is_player and not v.ord.get("lift", false): call_off(v); return # it got another order
	var halt := v.vel.length() < 2 if v.dom == "heli" else absf(v.speed) < 1.5
	if halt and (v.dom != "heli" or v.pos.y - Map.ghw(v.pos) < 4): for u in J.wait: if u.alive and u.in_v == null and u.ord.get("board") == v and far(u, v) < v.r + 14 and board(u, v): u.ord = {}
	J.wait = J.wait.filter(func(u): return u.alive and u.in_v == null and u.ord.get("board") == v and (not v.is_player or far(u, v) < 800))
	if J.wait.is_empty() or v.cargo.size() >= seats(v) or J.t > 900: _loaded(v); return
	var b: Ent = J.wait[0]; for u in J.wait: if far(u, v) < far(b, v): b = u
	J.still = J.still + dt if halt and J.go else 0.0; if J.still > 15: J.walk = true
	var reach: float = 1500.0 if J.walk or v.is_player else NEARBY; var stop := far(b, v) < reach
	if not v.is_player:
		if stop and J.go: J.go = false; _send(v, v.pos)
		elif not stop and (not J.go or Vector2(v.ord.x - b.pos.x - Map.ox, v.ord.z - b.pos.z - Map.oz).length() > 40): J.go = true; _send(v, b.pos)
	for u in J.wait:
		var to: Vector3 = v.pos if far(u, v) < reach else u.pos
		if Vector2(u.ord.x - to.x - Map.ox, u.ord.z - to.z - Map.oz).length() > (8.0 if to == v.pos else 60.0): _send(u, to)
func _loaded(v: Ent) -> void:
	var P: Dictionary = v.job.get("next", {}); call_off(v); var n := v.cargo.size()
	if not P.is_empty() and n > 0 and not v.is_player: v.ord = {}; v.goal_p = P; v.goal = Vector3.INF; g.pick_goal(v); return # the next flag, see _linger and lift_goal
	if v.ord.has("back"): # they had jumped out because of a missile (squad.gd): on with what it was doing
		v.ord = v.ord.back; if v.ord.is_empty(): rethink(v)
		else: g.pick_goal(v)
		return
	if not v.is_player:
		v.ord = {} if n == 0 else _here(v)
		if n > 0: v.ord.full = true; v.ord.done = g.match_t; v.ord.keep = v.dom == "heli" # a helicopter waits in the air
		g.pick_goal(v)
	if v.is_player: say(g.opt.t("%d soldiers on board, {G} to unload") % n)
	elif g.hq.here(v.team): g.hq.msg(v.team, "%s: %d of %d seats taken · right-click where they should get out" % [v.d.n, n, seats(v)] if n > 0 else "%s: nobody came on board" % v.d.n, Color(.7, .85, 1))

# G: get in, get out, load or unload, depending on what the player is
func player_board() -> void:
	var u: Ent = g.player
	if u == null or not u.alive or g.nav.key_g(u): return
	if u.in_v != null:
		if u.in_v.type == "cargo" and not u.in_v.gnd: g.haul.jump(u); return
		if u.in_v.dom == "heli" and not can_unload(u.in_v): g.haul.jump(u); return
		if not can_unload(u.in_v): say("Too high to get out", true)
		elif leave(u): g.cam_yaw = u.yaw; g.cam_pitch = -.1; say("Dismounted")
		return
	if u.type == "cargo": g.haul.pilot(); return
	if seats(u) > 0:
		if not u.cargo.is_empty():
			call_off(u)
			if can_unload(u): say("%d soldiers dismounted" % unload_all(u))
			else: g.haul.let_go(u) # by parachute
			return
		var n := 0; var near: Array = g.live.filter(func(e): return e.team == u.team and e.kin == "inf" and e.in_v == null and e.pos.distance_to(u.pos) < 70)
		near.sort_custom(func(a, b): return a.pos.distance_squared_to(u.pos) < b.pos.distance_squared_to(u.pos))
		for e in near: if board(e, u): n += 1
		var more: Array = g.live.filter(func(e): return e.team == u.team and soldier(e) and far(e, u) < CALL); more.sort_custom(func(a, b): return far(a, u) < far(b, u)); var k := call_up(more, [u])
		if k > 0: say("%d soldiers on board, %d more on their way. Wait for them" % [n, k] if n > 0 else "%d soldiers are coming, wait for them" % k)
		elif n > 0: say(g.opt.t("%d soldiers on board, {G} to unload") % n)
		else: say("No friendly infantry within %d m" % CALL, true)
		return
	if u.kin != "inf": return
	var b: Ent = null; var bd := 20.0
	for e in g.live:
		if e.team != u.team: continue
		if e.type == "cargo": if not g.haul.parked(e) or not g.haul.fits(u, e): continue
		if e.type != "cargo" and (seats(e) == 0 or e.cargo.size() >= seats(e)): continue
		var d: float = e.pos.distance_to(u.pos) - e.r
		if d < bd: bd = d; b = e
	if b != null and (g.haul.stow(u, b) if b.type == "cargo" else board(u, b)): g.lock_c = null; g.lock_ok = false; say("Riding in %s · Q sends it to your crosshair · G gets out" % b.d.n)
	else: say("No friendly transport with a free seat nearby", true)

# ---------------- orders and decisions ----------------
# an order: world x, z, optional target, done = match time of arrival or -1, ret = going home for repairs
# lz: land there and wait on the ground. trip: belongs to a flight plan, see flights.gd
# keep: hold this place whatever happens. stay: given by the player, the unit stays there after it arrived. pat: patrol within this many metres
func order_at(x: float, z: float, tgt: Ent = null, ret := false, prev := {}) -> Dictionary: return {x = x, z = z, tgt = tgt, done = -1.0, ret = ret, prev = prev, esc = null, keep = false, stay = false, pat = 0.0}
func lasts(o: Dictionary, t: int) -> bool: return o.keep or o.pat > 0 or o.has("lz") or o.has("trip") or (o.stay and (not commanding() or g.autonomy(t if g.hq.led(t) else 0) < 2)) # it does not run out
# ---------------- holding a place and patrols ----------------
const BEAT := {ground = 600.0, inf = 250.0, heli = 2500.0, jet = 9000.0, sea = 3000.0, boat = 700.0} # metres around the place the player clicked
const HOVER := 600.0; const PATCH := 25000.0 # how far a helicopter and a jet leave the place they hold to fight
func beat_of(u: Ent) -> float: return BEAT.inf if u.kin == "inf" else BEAT.boat if g.nav.boat(u) else BEAT[u.dom]
func hold(u: Ent) -> void: # stays here until it gets another order
	if u.type == "cargo": u.ord = {}; rethink(u); return # an order would make it unload
	u.ord = order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); u.ord.keep = true; u.ord.done = g.match_t; u.rtb = false; if u.gnd: u.ord.parked = true
	g.pick_goal(u)
func patrol(u: Ent, w: Vector2) -> bool:
	if u.type == "cargo": return false
	if g.nav.boat(u): w = g.nav.fit(u, w)
	u.ord = order_at(w.x, w.y); u.ord.pat = beat_of(u); u.ord.stay = true; u.rtb = false; u.lk = 0; g.ops.recall(u); beat(u); return true
func spot(o: Dictionary) -> Vector2: return Vector2(o.get("px", o.x), o.get("pz", o.z)) # where the order leads now
func beat(u: Ent) -> void: # the next place of a patrol
	var o := u.ord; var p := Vector2(o.x, o.z); var me := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var c := p; var isle: String = g.nav.isle(c.x, c.y) if u.dom == "ground" else ""
	for i in 24:
		var q: Vector2 = c + Vector2.from_angle(randf() * TAU) * (o.pat * sqrt(randf())); var l: Vector3 = Map.local(q.x, q.y); if not Map.in_bounds(l) or q.distance_to(me) < o.pat * .3 and i < 16: continue
		var fits: bool = not g.city.shut(u, l)
		if u.dom == "ground": fits = fits and Map.height(q.x, q.y) > 1 and Map.river(q.x, q.y) == Map.NONE and g.nav.isle(q.x, q.y) == isle and (i > 16 or g.bri.leg(c, q) == Vector2.ZERO)
		elif g.nav.boat(u): fits = g.nav.floats(u, l) and (i > 16 or g.nav.on_river(u).is_empty() == (Map.river(q.x, q.y) == Map.NONE))
		elif u.dom == "sea": fits = g.ops.deep(l) if u.type == "cv" else Map.gh(l) < -8
		if fits: p = q; break
	o.px = p.x; o.pz = p.y; o.wait = 0.0; o.late = g.match_t + 60 + me.distance_to(p) / maxf(2, u.d.spd) * 3; g.pick_goal(u)
func leash(u: Ent) -> Array: # [middle, metres]: a helicopter does not go further than that to fight. []: wherever it likes
	var o := u.ord
	if o.get("esc") != null: return [o.esc.pos, 1500.0]
	if not o.is_empty(): return [] if o.tgt != null or u.goal == Vector3.INF else [Map.local(o.x, o.z), o.pat * 1.4] if o.pat > 0 else [u.goal, HOVER]
	if not g.hq.led(u.team) or u.goal == Vector3.INF: return []
	return [u.goal, HOVER] if g.autonomy(u.team) == 0 else [u.goal, 3000.0] if g.autonomy(u.team) == 1 and not u.post.is_empty() else []
func rests(u: Ent) -> bool: # a ship that lies where it should be
	if u.goal == Vector3.INF or Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() > 260: return false
	return u.ord.tgt == null and u.ord.pat == 0 if not u.ord.is_empty() else g.hq.led(u.team) and g.autonomy(u.team) < 2
# ---------------- Balanced, without an order: guard a flag, or go to the next one and get there ----------------
const GUARDS := 3 # so many stay at a flag, the others go on
const SHARE := [.33, .6] # but no more than this part of the army stands guard: at the start of a match, and with the flags it took
func spare(P: Dictionary, u: Ent, taken: bool) -> bool: # the flag needs this one as a guard
	var here := 0; var all := 0; var n := 0
	for e in g.live:
		if not e.unit or e.team != u.team or not e.alive or not (e.dom == "ground" or e.type == "heli") or e.extra: continue
		n += 1; if e != u and not e.post.is_empty() and e.ord.is_empty(): all += 1; here += 1 if is_same(e.post, P) else 0
	return here < GUARDS and (all < n * SHARE[int(taken)] or (taken and here == 0))
func guards(P: Dictionary, u: Ent) -> int: # how many others of its side guard this flag, of Blue without a unit
	var t: int = u.team if u != null else 0; var n := 0; for e in g.live: if e != u and e.unit and e.team == t and e.alive and is_same(e.post, P) and e.ord.is_empty(): n += 1
	return n
func post(u: Ent, P: Dictionary) -> void: # stand near the flag, inside the circle that counts for it
	var c: Vector3 = g.ppos(P); u.post = P; u.goal_p = P; u.until = g.match_t + randf_range(60, 120); u.goal = c
	if u.dom != "ground": u.goal = c + Vector3(randf_range(-200, 200), 0, randf_range(-200, 200))
	else: for i in 8: var a := randf() * TAU; var q := c + Vector3(cos(a), 0, sin(a)) * randf_range(12, 34); if Map.gh(q) > 1 and not Map.wet(q) and g.col.room(q, 4.0): u.goal = q; break
	u.routed = false; u.path = PackedFloat64Array()
# ---------------- artillery and drone or missile trucks without an order: they never go for a flag, they stay at one of ours or at a base ----------------
const REAR := ["spg", "mlrs", "kam", "crz"]; const HERE := [2500.0, 5000.0] # metres around a flag and around a base that count as being there
func rear(u: Ent) -> bool: return u.unit and u.kin in REAR and not u.extra and g.hq.led(u.team) and g.autonomy(u.team) > 0
func behind(u: Ent) -> void: # Balanced: where it is, or the nearest place of ours. Free: guns and launchers also move up to the flag of ours that is next to the enemy
	var me := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var up: bool = g.autonomy(u.team) == 2 and u.kin in ["spg", "mlrs"]; var b := home_base(u); var B := {}; var bs := 1e18
	var L: Array = g.nav.reach(u).filter(func(p): return p.owner == u.team and g.city.ok(p)); var F: Array = g.points.filter(func(p): return p.owner != u.team and g.city.ok(p)) if up else []
	for p in L + ([b] if not b.is_empty() else []):
		var c := Vector2(p.x, p.z); var s := c.distance_to(me)
		if not F.is_empty(): s = s * .5 + F.map(func(q): return c.distance_to(Vector2(q.x, q.z))).min() - (15000.0 if is_same(p, u.goal_p) else 0.0)
		if s < bs: bs = s; B = p
	if B.is_empty(): u.goal = u.pos; return
	var flag := not is_same(B, b); var w := Vector2(B.x, B.z); var r: float = HERE[0 if flag else 1]; u.goal_p = B if flag else {}; u.post = {}; u.gt = randf_range(60, 90)
	if u.goal != Vector3.INF and Vector2(u.goal.x + Map.ox, u.goal.z + Map.oz).distance_to(w) < r and (me.distance_to(w) >= r or u.goal.distance_to(u.pos) < 60): return # there, or on its way
	u.routed = false; u.path = PackedFloat64Array()
	if me.distance_to(w) < r: u.goal = u.pos; return
	if not flag: u.goal = repair_point(u, b); return
	u.goal = g.ppos(B); for i in 12: var q: Vector3 = g.ppos(B) + Vector3(0, 0, 1).rotated(Vector3.UP, randf() * TAU) * randf_range(60, 160); if Map.gh(q) > 1 and not Map.wet(q) and g.col.room(q, 6.0): u.goal = q; break
func calm(u: Ent) -> bool: # true: it has something to do and does not change its mind
	if u.extra or u.rtb or not g.hq.led(u.team) or g.autonomy(u.team) != 1: return false
	if u.dom == "sea":
		if g.nav.lander(u) or u.d.has("ram") or u.type == "cv" and u.hp < u.d.hp * .6: return false
		if u.goal == Vector3.INF: u.goal = u.pos; u.routed = false; u.path = PackedFloat64Array() # keeps station
		return true
	if g.hunt.on() or u.type in ["fpv", "jam", "dradar"] or u.kin in ["kam", "crz"] or not (u.dom == "ground" or u.type == "heli"): return false
	if g.S.mode == "destroy": # the building it was going for still stands
		return u.goal != Vector3.INF and g.sites[1 - u.team].any(func(s): return s.structs.any(func(e): return e.alive and not e.aux and Vector2(e.pos.x - u.goal.x, e.pos.z - u.goal.z).length() < 130))
	var P := u.goal_p; var none := u.goal == Vector3.INF or P.is_empty(); var can: Array = g.nav.reach(u).filter(g.city.ok); var skip := {}
	if none:
		u.post = {}; var F := {}; var bd := 2500.0
		for p in can: if p.owner == u.team: var d: float = g.ppos(p).distance_to(u.pos); if d < bd: bd = d; F = p
		if not F.is_empty() and spare(F, u, false): post(u, F); return true
	elif P.owner != u.team:
		u.post = {}; if g.match_t < u.until and g.city.ok(P): return true # it gets there first
		skip = P
	else:
		if not is_same(u.post, P): post(u, P); return true # taken: catch your breath
		if g.match_t < u.until: return true
		if spare(P, u, true): u.until = g.match_t + 60; return true
		skip = P
	var b := {}; var bs := 1e18
	for p in can:
		if is_same(p, skip) or (p.owner == u.team and not g.defend[u.team].has(p)): continue
		var s: float = (g.ppos(p).distance_to(u.pos) + 1500) * (.6 if g.focus[u.team].has(p) or p.owner == u.team else 1.0); for e in g.live: if e != u and e.team == u.team and e.unit and is_same(e.goal_p, p): s *= 1.06
		if s < bs: bs = s; b = p
	if b.is_empty(): # nothing to take: the nearest flag of its own
		for p in can: if p.owner == u.team: var s: float = g.ppos(p).distance_to(u.pos); if s < bs: bs = s; b = p
	if b.is_empty(): return false
	if b.owner == u.team: post(u, b); return true
	u.post = {}; u.goal_p = b; u.goal = g.ppos(b) + Vector3(randf_range(-25, 25), 0, randf_range(-25, 25)); u.until = g.match_t + 600 + g.ppos(b).distance_to(u.pos) / maxf(2, u.d.spd) * 3; u.routed = false; u.path = PackedFloat64Array(); hitch(u); return true
func hitch(u: Ent) -> void: # soldiers hop on a truck that is next to them
	if u.kin != "inf" or u.goal.distance_to(u.pos) <= 1600: return
	for v in g.live: if v.team == u.team and not v.is_player and v.dom == "ground" and v.unit and seats(v) > v.cargo.size() and v.pos.distance_to(u.pos) < 40 and board(u, v): break
# ---------------- escort: destroyers keep station around a carrier or another ship ----------------
func escort(u: Ent, v: Ent) -> bool:
	if not g.cvy.pair(u, v): return false
	g.haul.leave_out(u)
	u.ord = order_at(v.pos.x + Map.ox, v.pos.z + Map.oz); u.ord.esc = v; u.rtb = false; u.wt = 0; g.ops.recall(u); g.pick_goal(u); return true
func escorts(v: Ent) -> Array: return g.live.filter(func(e): return e.alive and e.type == "ship" and e.ord.get("esc") == v)
func call_escort(v: Ent, n: int) -> int: # the nearest destroyers without something better to do. Returns how many escort it now
	var L: Array = g.live.filter(func(e): return e.type == "ship" and e.team == v.team and e.alive and e != v and not e.is_player and (e.ord.is_empty() or e.ord.done >= 0 and not e.ord.ret and not e.ord.keep)); L.sort_custom(func(a, b): return a.pos.distance_squared_to(v.pos) < b.pos.distance_squared_to(v.pos))
	for e in L: if escorts(v).size() < n: escort(e, v)
	return escorts(v).size()
# The formation: a ring around the escorted ship, evenly filled by however many there are. Everybody takes the nearest place; places are given out again when a ship joins or is lost, or the escorted ship has turned.
var fleet := {} # escorted ship: {L: its escorts, axis: heading of the formation, post: escort -> place in metres to its left and ahead}
const RING := 1200.0; const APART := 750.0; const TURNED := .4
func ring(n: int, big: bool) -> Array: # places for n escorts, [left, ahead] with the formation heading ahead
	var R := maxf(RING if big else 900.0, APART / (2.0 * sin(PI / maxi(n, 2)))); if n == 1: return [Vector2(0, R)]
	if n == 2: return [Vector2(sin(.8), cos(.8)) * R, Vector2(-sin(.8), cos(.8)) * R] # both ahead, left and right of the bow
	return range(n).map(func(i: int) -> Vector2: var a: float = TAU * (i + (0.0 if n % 2 else .5)) / n; return Vector2(sin(a), cos(a)) * R)
func formation(v: Ent) -> Dictionary:
	var L := escorts(v); var F: Dictionary = fleet.get(v, {})
	if F.is_empty() or F.L != L or absf(angle_difference(F.axis, v.yaw)) > TURNED:
		for k in fleet.keys(): if not k.alive: fleet.erase(k)
		var P := ring(L.size(), v.type == "cv"); var me := L.map(func(e): return Vector2(e.pos.x - v.pos.x, e.pos.z - v.pos.z).rotated(v.yaw)); var at := range(L.size()) # rotated: seen from the ship, x to its left and y ahead
		var better := true; var tries := 0
		while better and tries < 40: # swap places as long as that shortens the way for both together: then nobody crosses anybody
			better = false; tries += 1
			for a in at.size(): for b in a: if me[a].distance_squared_to(P[at[b]]) + me[b].distance_squared_to(P[at[a]]) < me[a].distance_squared_to(P[at[a]]) + me[b].distance_squared_to(P[at[b]]) - 1.0: var x: int = at[a]; at[a] = at[b]; at[b] = x; better = true
		F = {L = L, axis = v.yaw, post = {}, since = F.since if not F.is_empty() and F.L == L else g.match_t}; for a in L.size(): F.post[L[a]] = P[at[a]]
		fleet[v] = F
	return F
func pace(v: Ent) -> float: # share of its speed: a ship sails at full speed, with escorts a little slower than the slowest of them, or nobody could close a gap. For some minutes it waits while they come up
	var F: Dictionary = fleet.get(v, {}); if F.is_empty() or v.rtb: return 1.0
	var L: Array = F.post.keys().filter(func(e): return e.alive and e.ord.get("esc") == v and e.pos.distance_to(v.pos) < 7000); var k := 1.0; var late := false
	for e in L: k = minf(k, e.d.spd * .97 / v.d.spd); late = late or Vector2(e.goal.x - e.pos.x, e.goal.z - e.pos.z).length() > 600
	return k if not late else .55 if g.match_t - F.since <= 420 else minf(k, .85)
func guard(u: Ent, dt: float) -> bool: # steers an escort. False when it has no such order
	var v = u.ord.get("esc"); if v == null or not v.alive: return false
	var F := formation(v); var k: Vector2 = F.post.get(u, Vector2(0, RING)); var to: Vector3 = v.pos; var ahead := Vector2(sin(v.yaw), cos(v.yaw))
	for f in [1.0, .7, .45]: # closer where the water is shallow
		to = v.pos + Vector3(k.x, 0, k.y).rotated(Vector3.UP, F.axis) * f; if Map.gh(to) < -7: break
	if Map.gh(to) >= -7: to = g.cvy.deep(u, v)
	u.ord.x = to.x + Map.ox; u.ord.z = to.z + Map.oz; u.goal = to; var q := Vector2(to.x - u.pos.x, to.z - u.pos.z); var d := q.length(); var des: float; var sp: float
	if d > 5000 or d > 900 and not g.nav.free_way(g.nav.wd(u.pos), g.nav.wd(to)): # far away or an island in between: along the sea route
		if u.path.size() < 2 or Map.local(u.path[-2], u.path[-1]).distance_to(to) > 2500: u.routed = false
		var w: Vector3 = g.nav.next(u); des = atan2(w.x - u.pos.x, w.z - u.pos.z); sp = u.d.spd
	elif d < 900 and v.speed > 2: # on station: steer for a point ahead of the place and hold it with the engine, also when it is too far ahead
		var a := q + ahead * 700.0; des = atan2(a.x, a.y); sp = clampf(v.speed + q.dot(ahead) * .02, 0, u.d.spd)
	else: des = v.yaw if d < 150 else atan2(q.x, q.y); sp = minf(u.d.spd, absf(v.speed) + maxf(0, d - 100) * .02)
	var push := Vector2.ZERO # keep clear of the other ships
	for e in g.live:
		if e == u or e.dom != "sea" or not e.alive or e.cls != "ship": continue
		var o := Vector2(u.pos.x - e.pos.x, u.pos.z - e.pos.z); var room := 600.0 if e.type == "cv" else 380.0; var od := o.length(); if od < room and od > 1: push += o / od * (1.0 - od / room) * 2.0
	if push != Vector2.ZERO: var h := Vector2(sin(des), cos(des)) + push; if h.length() > .1: des = atan2(h.x, h.y)
	if u.tgt and u.tgt.alive: g.aim_at(u, u.tgt.center())
	des = g.nav.turn(u, des)
	u.yaw += clampf(angle_difference(u.yaw, des), -u.d.turn * dt, u.d.turn * dt); u.speed += (sp - u.speed) * dt * .3; g.ship_move(u, dt); u.stuck += dt
	if u.stuck > 10: if d > 400 and u.pos.distance_to(u.last) < 20: u.side = -u.side
	if u.stuck > 10: u.last = u.pos; u.stuck = 0
	return true
func rethink(u: Ent) -> void: u.goal = Vector3.INF; u.gt = 0
func think(u: Ent) -> void:
	if u.extra or not u.fall.is_empty() or u.ride != null and u.ord.is_empty() or (not commanding() and u.ord.is_empty()): return
	var o := u.ord; var au: int = g.autonomy(u.team)
	if o.get("board") is Ent and not o.board.alive: u.ord = o.get("back", {}); rethink(u); o = u.ord # the transport is lost
	if not o.is_empty():
		if o.esc != null: # x and z follow the escorted ship, see guard()
			if not o.esc.alive: u.ord = {}; rethink(u)
		elif o.tgt != null:
			if not o.tgt.alive: u.ord = {}; rethink(u)
		else:
			var at := spot(o); var q: Vector3 = Map.local(at.x, at.y) - u.pos; var near: float = {ground = 60.0, sea = 700.0, heli = 250.0, jet = 900.0}[u.dom] * (4.0 if u.d.has("orbit") else 1.0)
			if g.nav.boat(u): near = 80.0; q = u.goal - u.pos # as close as the water lets it
			if o.pat > 0:
				if Vector2(q.x, q.z).length() < near: if o.get("wait", 0.0) <= 0: o.wait = g.match_t + (randf_range(8, 20) if u.dom == "ground" else 0.0)
				if o.get("wait", 0.0) > 0 and g.match_t >= o.wait or g.match_t > o.get("late", 0.0): beat(u)
				if o.done < 0 and Map.local(o.x, o.z).distance_to(Vector3(u.pos.x, 0, u.pos.z)) < o.pat + near: o.done = g.match_t
			if o.done < 0 and Vector2(q.x, q.z).length() < near: o.done = g.match_t
			if o.ret and o.done >= 0 and u.hp >= u.d.hp * .95: u.ord = o.prev; rethink(u)
			elif o.done >= 0 and not o.ret and not lasts(o, u.team) and au > 0 and not u.job.has("wait") and not o.has("board") and not (g.nav.lander(u) and not u.cargo.is_empty()) and g.match_t - o.done > (25 if au == 2 and commanding() else 120) and not u.cargo.any(func(c): return c.is_player): u.ord = {}; rethink(u)
	if not commanding() or au == 0 or u.kin == "inf" or u.dom == "jet" or u.no_ret or u.hp >= u.d.hp * .35 or (not u.ord.is_empty() and (u.ord.ret or u.ord.keep)): return
	var b := home_base(u)
	if b.is_empty(): return
	if u.dom == "ground" and Map.local(b.x, b.z).distance_to(u.pos) > 45000: u.no_ret = true; return
	var p := repair_point(u, b); u.ord = order_at(p.x + Map.ox, p.z + Map.oz, null, true, u.ord); g.pick_goal(u)
	if g.hq.here(u.team): g.hq.feed(u.team, "%s badly damaged, pulling back to %s" % [u.d.n, b.n])
func strategy(t: int) -> void: # which flags each side concentrates on
	var P: Array = []
	for e in g.live: if e.unit and e.dom != "sea" and (e.team == t or g.spotted[t].get(e, 0.0) >= g.match_t): P.append([e.team, Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz), float((Map.meta.COST_OLD if e.gen == 0 else Map.meta.COST)[e.type])])
	var pw := func(p: Dictionary, tm: int, r: float) -> float:
		var n := 0.0; var c := Vector2(p.x, p.z)
		for q in P: if q[0] == tm and c.distance_squared_to(q[1]) < r * r: n += q[2]
		return n
	var own: Array = g.points.filter(func(p): return p.owner == t); var L := []
	g.defend[t] = own.filter(func(p): return pw.call(p, 1 - t, 4000.0) > 1.5 * maxf(1, pw.call(p, t, 2500.0) * .6))
	for p in g.points:
		if p.owner == t or not g.city.ok(p): continue
		var dm := 1e9; var c := Vector2(p.x, p.z)
		for q in own + g.sites[t]: dm = minf(dm, c.distance_to(Vector2(q.x, q.z)))
		L.append([dm / 9000 + pw.call(p, 1 - t, 7000.0) * .16 - pw.call(p, t, 14000.0) * .1 - (1.2 if p.owner < 0 else 0.0) + randf() * 1.2, p])
	L.sort_custom(func(a, b): return a[0] < b[0]); var old: Array = g.focus[t]; g.focus[t] = L.slice(0, clampi(roundi(g.cap(t) / 22.0), 2, 6)).map(func(q): return q[1])
	if g.hq.here(t) and g.hq.auto(t) == 2:
		for p in g.focus[t]: if not old.has(p): g.hq.feed(t, "Your AI commander is moving on " + p.n); break
