extends RefCounted
# Takeoff and landing. Every aircraft of the domain "jet" starts at a hangar or stand of an airbase (or on the deck of a carrier), taxis to the runway, lines up
# as soon as the one before it starts its takeoff run, and takes off. Out of missiles and bombs, or badly damaged, it comes back, lands, is mended and rearmed, and goes again.
# While that lasts Ent.op holds what it is doing; Ent.gnd is true on the ground, where it counts as a soft target instead of an aircraft. Places are
# x, z in the coordinates of the base model (src/js/detail_bases.js) or the carrier, so nothing here cares about the moving origin or a moving ship.
# op: {st, b base, p path, c length up to each point, k corners [length, speed], s metres driven, i point, spot, auto, t, hold, rw has the runway, blk who is in the way, bt how long}
# Where it parks is decided on the approach (`berth_for`): one that will wait goes straight into a hangar (YARD, BASE_YARD in detail_bases.js) and is mended and rearmed there, the stands are
# for planes that fly again at once. Only one that is told to wait while it already is on a stand moves over.
# tow: it is on its way there, from: the stand it leaves, rev: length from which it is pushed back into its place
# st: park, taxi, roll, climb | inb (on its way home), final, in (rolling out and to its place), serve
# Second runway (`strip`, forts.gd; `op.rz`, left out = the first one): whoever lands takes it, or the first one while nobody there wants to take off. Then the way in leads across the first
# runway: they stop before it (`op.xh`, metres of their way) until nobody rolls towards them who is still on the ground there (`op.cr`: on its way across).
const RZ2 := -640.0; const XH := -468.0 # the second runway, where to wait before crossing the first one
const KEEP := [5, 2] # stands for small and heavy planes that stay clear of those that only wait: with fewer left they go into the hangars
const TZ := -225.0; const RZ := -400.0; const END := 1338.0; const HOLD := -332.0 # taxiway, runway, its last turn-off, where to wait for it
const MID := {us = 700.0, cn = 820.0, ru = 450.0} # the turn-off fighters use
const TOUCH := 1000.0    # where the wheels touch, from the middle of the runway
const NEAR := {us = 800.0, cn = 1000.0, ru = 800.0} # the same for fighters: closer to the first turn-off
const EXITS := {us = [0.0, 700.0, END], cn = [-280.0, 280.0, 820.0, END], ru = [0.0, 450.0, END]} # turn-offs after landing, the first one it is slow enough for
const APRON := {us = 400.0, cn = 560.0, ru = 330.0}; const LANE := -192.0 # half the width of the apron; whoever comes in taxis along here, away from those who go out on the taxiway
const BRAKE := 6.5       # m/s² after landing
const GAP := 250.0       # metres the one before must be ahead on its takeoff run
const LOADS := 2         # magazines of missiles and bombs an aircraft takes along; ask loads()
func loads(w: Dictionary) -> int: return 1 if w.one else LOADS # of the largest bombs there is only room for a single one
const SERVE := 45.0      # seconds to mend and rearm
const TAXI := 20.0; const SLOPE := .07; const QUEUE := 18 # QUEUE: the AI sends no new aircraft to a base with this many on the ground
const HURT := .4         # an AI aircraft below this part of its strength comes home
const LAUNCH := {us = [Vector2(8, 58), Vector2(8, 160)], cn = [Vector2(8, 58), Vector2(8, 158)], ru = [Vector2(0, -22), Vector2(0, 150)]} # carrier: from, to
const DECK := {us = 19.6, cn = 19.2, ru = 17.4}; const WIRE := Vector2(-5, -112); const ANG := .157 # height of the flight deck, where the hook catches, angle of the landing deck
const SPOTS := [Vector2(-29, 12), Vector2(-29, 34), Vector2(-29, -74), Vector2(-29, -95), Vector2(-29, -116)]
# Launch lines of a carrier, from and to, as painted in detail_fleet.js: 0 and 1 at the bow, 2 and 3 on the landing deck. The ski jump of the Kuznetsov has one.
const CATS := {us = [[Vector2(8, 58), Vector2(8, 160)], [Vector2(-12.5, 58), Vector2(-9, 160)], [Vector2(9.5, -39.4), Vector2(24, 39.3)], [Vector2(18.5, -46.9), Vector2(33.8, 31.7)]],
	cn = [[Vector2(8, 58), Vector2(8, 158)], [Vector2(-12.5, 58), Vector2(-9, 158)], [Vector2(9.5, -39.4), Vector2(24, 39.3)], [Vector2(18.5, -46.9), Vector2(33.8, 31.7)]], ru = [[Vector2(0, -22), Vector2(0, 150)]]}
const BACK_Z := -45.0; const FRONT := Vector2(-11, 24); const REAR := Vector2(-13, -58) # who stands further back uses the catapults of the landing deck; the heads of the two lines, both clear of whoever lands
const LOW := 25.0        # speed on the ground that is still taxiing, m/s
var g; var gl := {}; var fl := {}; var run := {}; var run2 := {}; var dirs := {}; var retry := {}; var line: MeshInstance3D; var line_t := 0.0; var hint_t := 0.0
# gl: base: its aircraft on the ground, fl: on final, run: who has the runway, run2: the second one

var lots := {} # country: the places of its airbases
var pose := {} # carrier: where it was a step ago, for the aircraft on its deck
func clear() -> void:
	gl = {}; fl = {}; run = {}; run2 = {}; dirs = {}; retry = {}; bth = {}; gone = [{}, {}]; pose = {}; nxt = {}; seq_t = 0.0; rounds = []
	if is_instance_valid(line): line.queue_free()
	line = null
func cv(b: Ent) -> bool: return b.unit
func big(d: Dictionary) -> bool: return d.r > 12 or d.has("big")
func gy(u: Ent) -> float: return u.m.get("gy", u.r * .3) # height of the model above its wheels
func vr(u: Ent) -> float: return u.d.minSpd * .85 # leaves the ground, and lands, at this speed
func here(u: Ent) -> Vector2: var q: Vector3 = g.rep.local(u.op.b, u.pos); return Vector2(q.x, q.z)
func top(b: Ent, z: float) -> float: # height of the ground or deck above the base; the ski jump rises towards the bow
	if not cv(b): return .13
	return DECK[b.fac] + (6.2 * pow(clampf((z - 100) / 50, 0, 1), 1.7) if b.fac == "ru" else 0.0)
func ok(b: Ent, strip := true) -> bool: # may aircraft start and land there?
	if not b.alive: return false
	return b.hp >= b.d.hp * .5 if cv(b) else g.rep.works(b, strip)
func rz(u: Ent) -> float: return u.op.get("rz", RZ)
func _use(u: Ent, z: float) -> void: # from now on this is its runway
	if z == RZ: u.op.erase("rz")
	else: u.op.rz = z
func second(b: Ent) -> Ent: var e = b.site.get("strip") if b.type == "air" else null; return e if e != null and e.alive else null # its second runway, also while it is being built
func spare(b: Ent) -> bool: var e := second(b); return e != null and b.alive and g.rep.works(e, true)
func open_(b: Ent, z: float) -> bool: return ok(b) if cv(b) else b.alive and not b.out and (not b.shut if z == RZ else spare(b))
func _runs(z: float) -> Dictionary: return run if z == RZ else run2
const DECKED := ["jet", "f18", "aew"] # what can start from a carrier
func bases(t: int, ty := "jet") -> Array: # airbases, and carriers for fighters and small radar planes
	var L := []; for s in g.sites[t]: for e in s.structs: if e.type == "air" and e.alive: L.append(e)
	if ty in DECKED: for e in g.ents: if e.unit and e.type == "cv" and e.team == t and e.alive: L.append(e)
	return L
func deck(t: int) -> bool: return g.ents.any(func(e): return e.unit and e.type == "cv" and e.team == t and e.alive and ok(e)) # a carrier that can launch
func dir(b: Ent) -> float: # the end of the runway aircraft take off towards: where hills are lowest, the same for everybody all match long
	if cv(b): return 1.0
	if not dirs.has(b):
		var h := [0.0, 0.0]
		for i in 2: for k in 14: # hills under the approach on one side and the climb on the other
			var d: float = 1.0 - 2.0 * i; var a: Vector3 = g.rep.world(b, Vector3(-d * (1400 + k * 500), 0, RZ)); var c: Vector3 = g.rep.world(b, Vector3(d * (1400 + k * 500), 0, RZ)); h[i] = maxf(h[i], maxf(Map.ghw(a), Map.ghw(c)) - b.pos.y - k * 35)
		dirs[b] = 1.0 if h[0] <= h[1] else -1.0
	return dirs[b]
func ahead(b: Ent) -> Vector3: return Vector3.ZERO + (Vector3(sin(b.yaw + ANG), 0, cos(b.yaw + ANG)) if cv(b) else Vector3(dir(b), 0, 0).rotated(Vector3.UP, b.yaw)) # which way they land
func touch_at(b: Ent, large: bool, z := RZ) -> Vector3: var q := WIRE if cv(b) else Vector2(-dir(b) * (TOUCH if large else float(NEAR[b.fac])), z); return g.rep.world(b, Vector3(q.x, top(b, 0), q.y))

# ---------------- places to stand ----------------
func spots(b: Ent) -> Array: # [place, way out to the taxiway, large, may start inside the hangar]
	if cv(b): return SPOTS.map(func(p): return [p, [], false, false])
	if not lots.has(b.fac): lots[b.fac] = _spots(b)
	return lots[b.fac]
func _spots(b: Ent) -> Array:
	var L := []; if b.fac != "ru": L.append([Vector2(0, -30), [Vector2(0, TZ)], false, true])
	for s in [1.0, -1.0]:
		L.append([Vector2(s * 178, -30), [Vector2(s * 178, -44), Vector2(s * 163, -84), Vector2(s * 163, TZ)], false, true])
		L.append([Vector2(s * 116, -30), [Vector2(s * 116, -42), Vector2(s * 72, -84), Vector2(s * 72, TZ)], false, false])
		var x := 242.0 if s > 0 else -254.0; L.append([Vector2(s * 240, -30), [Vector2(s * 240, -44), Vector2(x, -84), Vector2(x, TZ)], false, false])
	for q in {us = [Vector2(316, -78), Vector2(379, -78), Vector2(-318, -78), Vector2(-381, -78)], cn = [Vector2(475, -80), Vector2(-312, -78), Vector2(-375, -78), Vector2(-438, -78)], ru = [Vector2(-290, -75), Vector2(0, -90)]}[b.fac]: L.append([q, [Vector2(q.x, TZ)], true, false])
	for q in Map.meta.STAND[b.fac]: L.append([Vector2(q[0], q[1]), q.slice(3).map(func(p): return Vector2(p[0], p[1])), q[2] > 0, false]) # the stands on the open apron (BASE_STAND in detail_bases.js). Saved games keep the numbers: new places go to the end
	for q in Map.meta.YARD.places: L.append([Vector2(q[0], q[1]), [], q[2] > 0, false, q[3]]) # in the hangars
	return L
func stand(S: Array) -> Vector2: # 30 m out from the hangar, so the player's camera is not inside it
	if S[0].y < -100: return S[0]
	var L: Array = [S[0]] + S[1]; var d := 30.0
	for i in L.size() - 1:
		var n: float = L[i].distance_to(L[i + 1]); if n >= d: return L[i].lerp(L[i + 1], d / n)
		d -= n
	return L[-1]
func view(u: Ent, c: Vector3) -> Vector3: # the camera behind an aircraft on the ground stays out of the hangars
	if not u.gnd or u.op.is_empty() or cv(u.op.b): return c
	var b: Ent = u.op.b; var p := here(u); var q: Vector3 = g.rep.local(b, c)
	if in_yard(p) and p.y > YZ: # in front of the hangars there
		if p.y > 24 and q.z < 20: return u.pos.lerp(c, (20 - p.y) / (q.z - p.y)) + Vector3(0, 3, 0)
		return u.pos.lerp(c, (118 - p.y) / (q.z - p.y)) + Vector3(0, 3, 0) if p.y < 114 and q.z > 118 else c
	if q.z < -19 or p.y > -24 or q.y > 24: return c
	var f: float = (-19 - p.y) / maxf(.1, q.z - p.y); return u.pos.lerp(c, f) + Vector3(0, 4 * (1 - f), 0)
func free_spot(b: Ent, large: bool, me: Ent = null, yard := 0) -> int: # yard 1: only in the hangars, 0: a stand, or a hangar when no stand is free. The player's own plane stays out of them
	var S := spots(b); var used := {}
	for u in g.ents:
		if u == me or not u.alive or u.op.is_empty() or not is_same(u.op.b, b) or u.op.spot < 0: continue
		if u.op.st != "taxi" or here(u).distance_to(S[u.op.spot][0]) < (16.0 if cv(b) else 34 + u.r): used[u.op.spot] = true
		if u.op.has("from") and here(u).distance_to(S[u.op.from][0]) < 34 + u.r: used[u.op.from] = true
	if cv(b): # places at the back for those who land, so they do not cross the line for the bow; the one who waits in a line has left its place
		for i in ([2, 3, 4, 0, 1] if me != null else [0, 1, 2, 3, 4]): if not large and not used.has(i): return i
		return -1
	for i in S.size(): if S[i][2] == large and not used.has(i) and (S[i].size() > 4 or yard == 0) and not (S[i].size() > 4 and me != null and me.is_player): return i
	return -1
func room(b: Ent, large: bool, me: Ent = null) -> int: # places that are left when everybody who is on the way there has landed
	var n: int = spots(b).filter(func(S): return S[2] == large).size()
	for u in g.ents: if u != me and u.alive and not u.op.is_empty() and is_same(u.op.b, b) and big(u.d) == large and not u.op.st in ["taxi", "roll", "climb"]: n -= 1
	return n
func stands_left(b: Ent, large: bool, me: Ent = null) -> int: # stands nobody has, without counting those who are leaving
	var S := spots(b); var n: int = S.filter(func(q): return q[2] == large and q.size() == 4).size()
	for u in g.ents: if u != me and u.alive and not u.op.is_empty() and is_same(u.op.b, b) and u.op.spot >= 0 and u.op.st != "taxi" and S[u.op.spot][2] == large and S[u.op.spot].size() == 4: n -= 1
	return n
func _tight(u: Ent) -> bool: return stands_left(u.op.b, big(u.d), u) <= KEEP[1 if big(u.d) else 0] # would it take one of the stands that others need?
func outside(b: Ent) -> int: return gl.get(b, []).filter(func(u): return not inside(u)).size() # aircraft on the ground that are not put away

# ---------------- the hangars east of the apron: two lanes in front of them, one leads in and one out ----------------
const WAIT := 15.0; const YX := 740.0; const YZ := -50.0 # seconds on a stand before a waiting plane goes into a hangar; where the yard begins
func _y(b: Ent) -> Array: var Y: Dictionary = Map.meta.YARD; var k := 1 if dir(b) > 0 else 0; return [float(Y.at[k]), float(Y.lane[k]), float(Y.at[1 - k]), float(Y.lane[1 - k])] # [way in x, lane in z, way out x, lane out z]
func in_yard(p: Vector2) -> bool: return p.y > YZ and p.y < 200 and p.x > YX and p.x < 1480 or p.y > TZ + 14 and p.y <= YZ and absf(p.x - 1290) < 54
func _hall(u: Ent) -> bool: return not u.op.is_empty() and u.op.spot >= 0 and not cv(u.op.b) and spots(u.op.b)[u.op.spot].size() > 4 # is its place in a hangar?
func inside(u: Ent) -> bool: return u.gnd and _hall(u) and u.op.st in ["park", "serve"] and here(u).distance_to(spots(u.op.b)[u.op.spot][0]) < 12
func face(u: Ent) -> float: return u.op.b.yaw + (PI / 2 if cv(u.op.b) else 0.0 if _hall(u) and spots(u.op.b)[u.op.spot][4] > 0 else PI) # which way it stands at its place
func _yard_out(b: Ent, a: Vector2) -> Array: # from anywhere in the yard to the taxiway
	if a.y <= YZ: return [Vector2(a.x, TZ)]
	var Y := _y(b); var P := []; if absf(a.y - Y[3]) > 3: P.append(Vector2(a.x, Y[3]))
	return P + [Vector2(Y[2], Y[3]), Vector2(Y[2], TZ)]
func _yard_in(u: Ent, S: Array, a: Vector2) -> Array: # from a to its place in a hangar, the last stretch backwards
	var b: Ent = u.op.b; var Y := _y(b); var q: Vector2 = S[0]; var P := []
	if absf(a.x - q.x) < 4 and in_yard(a) and a.y > YZ: return [q]
	if not in_yard(a) and a.y > RZ + 30: # from a stand; planes that go out to the runway may come the other way on the taxiway, then it goes past south of it
		var T: float = Map.meta.YARD.tow; var x: float = a.x; if u.op.has("from"): var L: Array = spots(b)[u.op.from][1]; P.append_array(L.slice(0, -1).filter(func(p): return p.y < a.y - 3)); x = L[-1].x
		if a.y > TZ - 14: P.append(Vector2(x, TZ))
		if dir(b) > 0: P.append(Vector2(x, T)); P.append(Vector2(Y[0], T))
	if in_yard(a): P.append(Vector2(a.x, Y[1]))
	else: P.append(Vector2(Y[0], TZ)); P.append(Vector2(Y[0], Y[1]))
	P.append(Vector2(q.x, Y[1])); P.append(q); return P
func _door(u: Ent, going: bool) -> bool: # is there nobody in front of its hangar? It waits inside, or on the lane before it is pushed back across the other one
	var x := here(u).x; var Y := _y(u.op.b); var out: float = Y[2]; var far := 80 + absf(here(u).y - Y[3]) * 1.5 # one that comes this way must be further off than one that drives away: until u is on the lane
	return not gl.get(u.op.b, []).any(func(q): return q != u and (q.op.st == "taxi" or going and q.op.st == "in") and here(q).y > YZ and in_yard(here(q)) and absf(here(q).x - x) < (far if (x - here(q).x) * (out - here(q).x) > 0 else 80.0 if big(u.d) or big(q.d) else 65.0))
func _stays(u: Ent) -> bool: return u.ord.get("parked", false) and not u.is_player and u.type != "cargo" # a transport plane loads where it stands
func berth_for(u: Ent) -> int: # its place at the base it lands at, -1: none is free
	var b: Ent = u.op.b; var i := free_spot(b, big(u.d), u, 1) if _stays(u) and _tight(u) else -1
	return i if i >= 0 else free_spot(b, big(u.d), u)
func _soon(u: Ent) -> bool: var M: Dictionary = g.stk.of(u); return not M.is_empty() and M.st in ["make", "up"] # its strike starts in a moment: not worth moving
func _tow(u: Ent) -> void: # frees its stand when few are left
	var o := u.op; if cv(o.b) or _hall(u) or not _tight(u): return
	var x := here(u).x; if dir(o.b) > 0 and gl.get(o.b, []).any(func(q): return q != u and q.op.st == "in" and here(q).y < TZ + 60 and here(q).y > RZ2 - 30 and here(q).x > x - 420 and here(q).x < x + 70): return # somebody comes past on the way there
	var i := free_spot(o.b, big(u.d), u, 1); if i < 0: return
	if o.spot >= 0: o.from = o.spot
	o.spot = i; o.st = "in"; o.tow = true; _way_in(u)
func step_out(u: Ent) -> void: # the player takes over a plane that stands in a hangar: it is in front of it at once
	if u.dom == "jet" and inside(u): var S: Array = spots(u.op.b)[u.op.spot]; u.yaw = face(u); _put(u, S[0] + Vector2(0, S[4] * 48)); u.op.spot = -1; u.op.erase("p"); g.sync(u, 0)
func place(t: int, d: Dictionary, ty: String, ref: Vector3, sp: Dictionary, ai: bool) -> Array: # where a new aircraft starts: [position, heading, base, place], [] when every place is taken
	var B: Array = bases(t, ty).filter(func(b): return ok(b))
	if sp.get("kind", "") == "cv": B = B.filter(func(b): return is_same(b, sp.cv))
	B.sort_custom(func(a, b): return a.pos.distance_squared_to(ref) < b.pos.distance_squared_to(ref))
	if ty == "aew": B = B.filter(cv) + B.filter(func(b): return not cv(b)) # it belongs on the carrier; without one it starts from an airbase
	for b in B:
		if ai and outside(b) >= (6 if cv(b) else QUEUE): continue
		var i := free_spot(b, big(d)); if i < 0: continue
		var S: Array = spots(b)[i]; var p: Vector2 = S[0] if cv(b) or S.size() > 4 else Vector2(S[0].x, 2) if ai and S[3] else S[0] if ai else stand(S); var q: Vector3 = g.rep.world(b, Vector3(p.x, 0, p.y)); q.y = b.pos.y + top(b, p.y); return [q, b.yaw + (PI / 2 if cv(b) else 0.0 if S.size() > 4 and S[4] > 0 else PI), b, i]
	return []
func start(u: Ent, r: Array) -> void: # r from place(): stand there, the AI rolls at once
	if u.dom != "jet" or r.size() < 4: return
	u.op = {st = "park", b = r[2], spot = r[3], auto = not u.is_player, t = 0.0}; _land(u, true); u.speed = 0; u.vel = Vector3.ZERO; u.yaw = r[1]; _fwd(u); u.pos.y = r[0].y + gy(u); fill(u); g.sync(u, 0)
	if not gl.has(r[2]): gl[r[2]] = []
	gl[r[2]].append(u); if u.is_player: step_out(u)
func lift(u: Ent, h := 550.0) -> void: # straight into the air above where it is: units already there when a match begins, and tests
	u.op = {}; _land(u, false); u.pos.y = Map.ghw(u.pos) + h; u.speed = u.d.spd; _fwd(u); u.vel = u.fwd * u.speed; u.last = u.pos; g.sync(u, 0)
func fill(u: Ent) -> void:
	u.res = []; for i in u.w.size(): u.ammo[i] = int(u.w[i].mag); u.rel[i] = 0.0; u.res.append(loads(u.w[i]) - 1)
	u.flares = int(u.d.get("flares", 0))
func _land(u: Ent, on: bool) -> void: u.gnd = on; u.cls = "soft" if on else "air"; u.roll = 0.0 if on else u.roll; u.tgt = null; u.lk = 0
func _fwd(u: Ent) -> void: u.fwd = Vector3(sin(u.yaw), 0, cos(u.yaw))

# ---------------- weapons ----------------
func stocked(u: Ent, i: int) -> bool: return u.dom == "jet" and u.w[i].k != "bullet" # comes from a base, not out of thin air
func reload(u: Ent, i: int) -> void: # the reload time is over
	if not stocked(u, i): u.ammo[i] = int(u.w[i].mag); return
	if u.res.size() <= i: fill(u); return # a unit that was put into the air by hand
	if u.res[i] > 0: u.res[i] -= 1; u.ammo[i] = int(u.w[i].mag)
func empty(u: Ent, i: int) -> bool: return stocked(u, i) and u.ammo[i] <= 0 and u.res.size() > i and u.res[i] <= 0
func left(u: Ent, i: int) -> int: return u.ammo[i] + (u.res[i] * int(u.w[i].mag) if stocked(u, i) and u.res.size() > i else 0)
func dry(u: Ent) -> bool: # nothing left but the gun
	var n := 0
	for i in u.w.size():
		if not stocked(u, i): continue
		n += 1
		if not empty(u, i): return false
	return n > 0

func low(u: Ent) -> bool: # time to go home: a fighter keeps its last two air-to-air missiles for the way back
	if u.is_player or not g.fgt(u): return dry(u)
	var air := 0; var n := 0
	for i in u.w.size():
		if not stocked(u, i): continue
		n += 1
		if u.w[i].lock == "air": air += left(u, i)
		elif not empty(u, i): return false
	return n > 0 and air <= 2
func hunter(u: Ent) -> Ent: # the enemy fighter that is after a returning aircraft, if its side sees it
	var b: Ent = null; var bd := 30000.0
	for e in g.live:
		if e.team == u.team or e.dom != "jet" or not e.alive or e.gnd or not e.op.is_empty() or g.spotted[u.team].get(e, 0.0) < g.match_t: continue
		var d: float = e.pos.distance_to(u.pos); if d >= bd or (e.tgt != u and (d > 12000 or e.fwd.dot((u.pos - e.pos) / maxf(1, d)) < .6)): continue
		if e.w.any(func(w): return w.lock == "air"): bd = d; b = e
	return b
const CHASE := 10000.0; const HIGH := 3800.0
func let_go(u: Ent, e: Ent) -> bool: return u.dom == "jet" and g.fgt(e) and e.op.get("st", "") in ["inb", "final"] and e.pos.distance_squared_to(u.pos) > CHASE * CHASE # AI fighters do not chase one that is leaving far across the map
func care(u: Ent, e: Ent) -> float: # which aircraft a fighter goes for, below 1: rather this one. It covers friends on their way home, and an enemy that has left the fight matters less
	if u.dom != "jet" or e.dom != "jet": return 1.0
	if e.tgt != null and e.tgt.team == u.team and e.tgt.dom == "jet" and not e.tgt.op.is_empty(): return .5
	return 1.6 if e.op.get("st", "") in ["inb", "final"] else 1.0

# ---------------- ways ----------------
func _way(u: Ent, P: Array, back := false) -> void: # rounds the corners and measures the way. back: the last stretch backwards, it turns on the spot before it
	var L := PackedVector2Array([P[0]]); var K := []; var rev := 0; u.op.erase("rev")
	for i in range(1, P.size()):
		var a: Vector2 = L[-1]; var p: Vector2 = P[i]; if a.distance_to(p) < .5: continue
		if i == P.size() - 1: L.append(p); break
		if back and i == P.size() - 2: L.append(p); rev = L.size() - 1; continue
		var n: Vector2 = P[i + 1]; var d0 := (p - a).normalized(); var d1 := (n - p).normalized(); var r := minf(24.0 if big(u.d) else 16.0, minf(p.distance_to(a), p.distance_to(n)) * .48)
		if absf(d0.angle_to(d1)) < .05: L.append(p); continue
		var s := p - d0 * r; var e := p + d1 * r; K.append(L.size()); for k in 7: var f := k / 6.0; L.append(s.lerp(p, f).lerp(p.lerp(e, f), f))
	var C := PackedFloat32Array([0.0]); for i in range(1, L.size()): C.append(C[-1] + L[i].distance_to(L[i - 1]))
	if back: u.op.rev = C[rev]
	u.op.p = L; u.op.c = C; u.op.k = K.map(func(i): return C[i]); u.op.s = 0.0; u.op.i = 0
func _at(o: Dictionary, s: float) -> Vector2:
	var C: PackedFloat32Array = o.c; var i: int = o.i
	while i < C.size() - 2 and C[i + 1] < s: i += 1
	while i > 0 and C[i] > s: i -= 1
	o.i = i; if C.size() < 2: return o.p[0]
	return o.p[i].lerp(o.p[i + 1], clampf((s - C[i]) / maxf(.01, C[i + 1] - C[i]), 0, 1))
func _links(b: Ent) -> Array: return EXITS[b.fac] + EXITS[b.fac].map(func(q): return -q) # ways across between the runways
func _out_z(u: Ent) -> float: # the runway it takes off from: the first one, unless that one is closed or it stands on the other one already
	var b: Ent = u.op.b; return RZ2 if spare(b) and (absf(here(u).y - RZ2) < 30 or not open_(b, RZ)) else RZ
func way_out(u: Ent) -> void: # from wherever it stands to the start of the takeoff run
	var b: Ent = u.op.b; var a := here(u); var D := dir(b); var P := [a]; var o := u.op
	if cv(b): _deck_way(u, P); return
	var far := big(u.d); var x: float = -D * (END if far else MID[b.fac]); var need := 1700.0 if far else 900.0; o.hold = 0.0; var z := _out_z(u); _use(u, z); o.erase("xh"); o.erase("cr")
	if a.y < z - 30: # beyond it: back over the nearest way across
		var L := _links(b); L.sort_custom(func(p, q): return absf(p - a.x) < absf(q - a.x)); if absf(a.x - L[0]) > 1: P.append(Vector2(L[0], a.y))
		a = Vector2(L[0], z); P.append(a)
	if a.y < z + 30: # already on the runway
		if (END - a.x * D) < need: P.append(Vector2(clampf(a.x - D * 30, -END, END), z)); P.append(Vector2(x, z)); P.append(Vector2(x + D * 4, z + .5))
		else: P.append(Vector2(a.x + D * 25, z)); P.append(Vector2(a.x + D * 60, z))
		_way(u, P); _hold(u, z); return
	var lane: Array = spots(b)[o.spot][1] if o.spot >= 0 and a.distance_to(spots(b)[o.spot][0]) < 60 else []
	var yard := in_yard(a); if yard and D < 0: x = END # otherwise it would meet those who come from the stands
	if a.y < TZ - 14 and absf(a.x - x) < 30: pass # in the turn-off
	elif yard: P.append_array(_yard_out(b, a))
	elif not lane.is_empty(): P.append_array(lane.filter(func(q): return q.y < a.y - 3))
	elif absf(a.y - TZ) > 3: P.append(Vector2(a.x - D * 12, TZ))
	if a.y >= TZ - 14 or absf(a.x - x) >= 30: P.append(Vector2(x, TZ))
	P.append(Vector2(x, z)); P.append(Vector2(x + D * 45, z)); _way(u, P); _hold(u, z)
func _deck_way(u: Ent, P: Array) -> void: # on a carrier: to its catapult, or to its place in a line
	var o := u.op; var a: Vector2 = P[0]; var C: Array = CATS[o.b.fac]; var k: int = o.get("cat", -1) if o.auto or not u.is_player else 0; var l: String = o.get("line", ""); var side := a.x < -20; o.hold = 0.0 # side: it comes from its place
	if k >= 0 and a.distance_to(C[k][0]) > 5:
		var T: Vector2 = C[k][0]; var d: Vector2 = (C[k][1] - T).normalized()
		if C.size() == 1:
			if side: P.append(Vector2(-12, a.y + (5 if a.y < T.y else -8)))
		elif k < 2:
			if side: P.append(Vector2(-13, a.y + 5))
			if a.y < BACK_Z - 5: P.append(Vector2(-12, BACK_Z))
			if a.y < 8: P.append(Vector2(-11, 20))
		elif side: P.append(Vector2(-13, a.y + 5))
		P.append(T - d * (16 if k > 1 else 12)); P.append(T)
	elif k >= 0: P.append(C[k][0])
	elif l != "":
		if side: P.append(Vector2(-13, a.y + 5))
		if l == "fore" and a.y < BACK_Z - 5: P.append(Vector2(-12, BACK_Z))
		P.append(FRONT if l == "fore" else REAR)
	_way(u, P)
func _hold(u: Ent, z: float) -> void: # how far it may go without having the runway at z
	var o := u.op; for i in o.p.size(): var d: float = absf(o.p[i].y - z) - (HOLD - RZ); if d >= 0: o.hold = o.c[i] + d
func _way_in(u: Ent) -> void: _plan_in(u); _cross(u) # from the touchdown to its place
func _cross(u: Ent) -> void: # whoever landed on the second runway stops before the first one
	var o := u.op; o.erase("xh"); o.erase("cr"); var y := here(u).y; if cv(o.b) or rz(u) == RZ: return
	if y >= HOLD: _use(u, RZ); return
	if y > XH + 3: o.cr = true; o.xh = 0.0; return
	for i in o.p.size(): if o.p[i].y <= XH: o.xh = o.c[i] + XH - o.p[i].y
func _cross_ok(u: Ent) -> bool: # is nobody on the first runway who comes past here on the ground?
	var b: Ent = u.op.b; var D := dir(b); var x := here(u).x * D; var r: Ent = run.get(b)
	if r != null and r.op.get("st", "") == "climb" and here(r).x * D < x + 40 and r.pos.y < b.pos.y + 40: return false
	for q in gl.get(b, []):
		if q == u or q.op.has("cr"): continue
		var p := here(q); var qx := p.x * D
		if absf(p.y - RZ) < 56:
			var goes: bool = _rolls(q) or q.op.st == "taxi"; if (qx < x + 60 and _air_at(q, qx) > x if goes else qx < x + 60 if q.op.st == "in" else absf(qx - x) < 80): return false
		elif q.op.st == "taxi" and q.op.get("rw", false) and rz(q) == RZ and _air_at(q, q.op.p[-1].x * D) > x: return false # about to line up
	return not fl.get(b, []).any(func(q): return rz(q) == RZ and _togo(q) < 1800)
func _pull(u: Ent) -> float: return 3.0 if u.d.minSpd < 60 else 5.0 if big(u.d) else 9.0 # m/s² of its takeoff run
func _air_at(u: Ent, x: float) -> float: return x + maxf(0, vr(u) * vr(u) - u.speed * u.speed) / (2 * _pull(u)) + 350 # from x along the runway: where it is well above the ground
func _past(u: Ent, q: Ent, x: float) -> bool: return q.op.has("cr") and here(q).x * dir(u.op.b) > _air_at(u, x) # q crosses so far down the runway that u, which starts at x, is in the air there
func _plan_in(u: Ent) -> void:
	var o := u.op; var b: Ent = o.b; var a := here(u); var D := dir(b); var P := [a]; var S: Array = spots(b)[o.spot]
	if cv(b): var e := WIRE + Vector2(sin(ANG), cos(ANG)) * 100; P.append(e); P.append(e + Vector2(sin(ANG), cos(ANG)) * 12)
	if cv(b):
		if S[0].y < BACK_Z: P.append(Vector2(2, S[0].y + 2)); P.append(Vector2(-10, S[0].y + 1)) # back along the landing deck, clear of the line
		else: P.append(Vector2(-10, clampf(S[0].y + 6, -100, 34)))
		P.append(S[0]); _way(u, P); return
	var rw := rz(u); var on := absf(a.y - rw) <= 30 # false: on its way across already
	if S.size() > 4: # into a hangar
		if a.y <= RZ + 30: # the first turn-off, then the way south of the taxiway or with the others: never against those who go out
			var x0: float = D * END; var alone: bool = not fl.get(b, []).any(func(q): return q != u) and not gl.get(b, []).any(func(q): return q.op.st == "taxi") # with nobody behind it, it rolls on to the end next to the hangars: much faster than taxiing there
			if not on: x0 = a.x
			elif D < 0 or not alone: for q in EXITS[b.fac]: if a.x * D + (u.speed * u.speed - 81) / (1.6 * BRAKE) + 15 < q: x0 = D * q; break
			var tz: float = Map.meta.YARD.tow if D > 0 and x0 < END else TZ; if on: P.append(Vector2(x0, rw))
			P.append(Vector2(x0, tz)); if tz != TZ: P.append(Vector2(_y(b)[0], tz))
			P.append_array(_yard_in(u, S, Vector2(x0, RZ)))
		else: P.append_array(_yard_in(u, S, a))
		_way(u, P, true); return
	if a.y > RZ + 30: # it stands somewhere on the airfield
		if in_yard(a): P.append_array(_yard_out(b, a))
		elif absf(a.y - TZ) > 3: P.append(Vector2(a.x, TZ))
		P.append_array(_lane_in(u, S)); _way(u, P); return
	var x: float = D * END; var far := a.x * D + (u.speed * u.speed - 81) / (1.6 * BRAKE) + 15
	for q in EXITS[b.fac]: if far < q: x = D * q; break
	if on: P.append(Vector2(x, rw))
	else: x = a.x
	var z := LANE if absf(x) < APRON[b.fac] else TZ
	P.append(Vector2(x, z)); P.append_array(_lane_in(u, S, z)); _way(u, P)
func _lane_in(u: Ent, S: Array, z := TZ) -> Array: # from the taxiway, or the lane at z
	var e: Vector2 = stand(S) if u.is_player else S[0]; var W: Array = S[1].filter(func(q): return q.y < e.y - 1).map(func(q): return Vector2(q.x, maxf(q.y, z))); W.reverse(); return W + [e]
func _first(u: Ent, q: Ent) -> bool: # who goes when both wait for each other: the one that comes out of a hangar, it stands in the way
	if u.op.st == "taxi" and q.op.st == "taxi" and not cv(u.op.b) and in_yard(here(u)) and in_yard(here(q)): return u.op.get("s", 0.0) < q.op.get("s", 0.0)
	if u.op.has("rw") != q.op.has("rw"): return u.op.has("rw") # it has to leave the runway
	return u.get_instance_id() < q.get_instance_id()
func _corner(u: Ent) -> bool: # where both lanes meet on the way out of the yard: does it wait for one from another side that is closer?
	var b: Ent = u.op.b; if cv(b) or u.op.st != "taxi" or not in_yard(here(u)): return false
	var Y := _y(b); var C := Vector2(Y[2], Y[3]); var a := here(u) - C; if a.y < -4 or a.length() < 45 or a.length() > 85: return false
	return gl.get(b, []).any(func(q): return q != u and q.op.st == "taxi" and here(q).distance_to(C) < a.length() and (here(q) - C).normalized().dot(a.normalized()) < .7)
func _blocked(u: Ent, dt: float) -> bool: # somebody stands or drives where this one is about to go
	var o := u.op; o.blk = null
	for q in gl.get(o.b, []):
		if q == u or not q.alive: continue
		var need: float = (u.r + q.r) * (.62 if cv(o.b) else .78 if q.op.st in ["park", "serve"] and not big(u.d) and not big(q.d) else .95); var p := here(q); var me := here(u)
		for d in ([u.r + 2, u.r + 6] if cv(o.b) else [u.r + 2, u.r + 10, u.r + 20]):
			var a := _at(o, o.s + d); if a.distance_to(p) > need or a.distance_to(p) > me.distance_to(p) + 1: continue
			if is_same(q.op.get("blk"), u) and _first(u, q): continue # both wait for each other: one goes
			o.blk = q; break
		if o.blk != null: break
	if o.blk == null: o.bt = 0.0; return _corner(u)
	o.bt = o.get("bt", 0.0) + dt; return o.bt < 25.0 or not (o.blk.is_player or o.blk.op.st in ["park", "serve"]) # nobody waits forever for a parked one
func _along(u: Ent, dt: float, most: float, stop: float, brake := 4.0) -> bool: # drives along its way; true at the end
	var o := u.op; var L: float = o.c[-1]; stop = minf(stop, L); var v := most; var back: bool = o.has("rev") and o.s >= o.rev - .3
	if back: o.s = maxf(o.s, o.rev); v = minf(v, 4)
	elif o.has("rev"): stop = minf(stop, o.rev)
	for c in o.k: if c > o.s - 26: v = minf(v, sqrt(81.0 + 2 * brake * .8 * maxf(0, c - o.s)))
	v = minf(v, sqrt(2 * brake * .8 * maxf(0, stop - o.s))); if stop - o.s > .6: v = maxf(v, 1.2)
	var a := _at(o, o.s); var n := _at(o, minf(L, o.s + 5)); var turn := 0.0
	if a.distance_to(n) > .3: turn = angle_difference(u.yaw, o.b.yaw + atan2(n.x - a.x, n.y - a.y) + (PI if back else 0.0))
	if absf(turn) > (.06 if back else .7) and u.speed < 12: v = 0.0 # turns on the spot
	u.speed = move_toward(u.speed, v, dt * (brake if v < u.speed else 3.0 if big(u.d) or cv(o.b) else 4.5)); o.s = minf(L, o.s + u.speed * dt); u.yaw += clampf(turn, -dt * .8, dt * .8); var p := _at(o, o.s); _put(u, p); return o.s >= L - .4
func _put(u: Ent, p: Vector2) -> void: # onto the concrete
	var b: Ent = u.op.b; var q: Vector3 = g.rep.world(b, Vector3(p.x, 0, p.y)); u.pos = Vector3(q.x, b.pos.y + top(b, p.y) + gy(u), q.z); _fwd(u); u.vel = u.fwd * u.speed + (b.vel if cv(b) else Vector3.ZERO)

# ---------------- the runway: one lands, or one takes off while the next lines up behind it ----------------
func update() -> void: # once a step
	gl = {}; fl = {}
	for u in g.live:
		if u.op.is_empty(): continue
		var b: Ent = u.op.b
		if u.gnd: if gl.has(b): gl[b].append(u)
		else: gl[b] = [u]
		if u.op.st == "final": if fl.has(b): fl[b].append(u)
		else: fl[b] = [u]
	var was := pose; pose = {}
	for b in gl: if cv(b): _carry(b, was)
	if g.match_t >= seq_t or seq_t > g.match_t + 1: seq_t = g.match_t + .5; _sequence()
	for R in [run, run2]: for b in R.keys(): if not R[b].alive or not R[b].op.get("rw", false) or not is_same(R[b].op.b, b) or is_same(R, run) != (rz(R[b]) == RZ): R.erase(b)
func _carry(b: Ent, was: Dictionary) -> void: # aircraft on the deck go where the ship has gone since the last step
	var at := Vector3(b.pos.x + Map.ox, 0, b.pos.z + Map.oz); pose[b] = [at, b.yaw]; if not was.has(b): return
	var o := Vector3(was[b][0].x - Map.ox, 0, was[b][0].z - Map.oz); var turn := angle_difference(was[b][1], b.yaw); if o.distance_squared_to(Vector3(b.pos.x, 0, b.pos.z)) > 1e6: return
	for u in gl[b]: var d: Vector3 = (Vector3(u.pos.x, 0, u.pos.z) - o).rotated(Vector3.UP, turn); u.pos.x = b.pos.x + d.x; u.pos.z = b.pos.z + d.z; u.yaw += turn; _fwd(u)
func _on(u: Ent, z := RZ) -> bool: return absf(here(u).y - z) < 56 or z == RZ and u.op.has("cr") if not cv(u.op.b) else u.op.st == "in" and u.op.get("rw", false) or u.op.st in ["taxi", "roll"] and _across(u.op.b, u.op.get("cat", -1))
func _togo(u: Ent) -> float: return (touch_at(u.op.b, big(u.d)) - u.pos).dot(ahead(u.op.b)) # metres to the touchdown
func _take(u: Ent, land: bool) -> bool: # is the runway mine?
	var b: Ent = u.op.b; if u.op.get("rw", false): return true
	var z := rz(u); var R := _runs(z); var r: Ent = R.get(b)
	if land and not cv(b):
		if not _may_land(u): return false
		if r != null and r.op.st != "final": r.op.erase("rw") # one that lands just ahead keeps it, or it goes around over the runway
		R[b] = u; u.op.rw = true; return true
	if r != null and r.op.get("rw", false) and not (r.op.st == "climb" or r.op.st == "in" and not cv(b) or (r.op.st == "roll" and not land)): return false
	if gl.get(b, []).any(func(q): return q != u and _on(q, z) and (land or not _rolls(q) and not _past(u, q, u.op.p[-1].x * dir(b)) and not _rolls_out(u, q, 150))): return false
	if not land and _landing(b, z) < (25.0 if not big(u.d) else 28.0): return false # somebody lands before it would be gone
	if not land and z == RZ and gl.get(b, []).filter(func(q): return q.op.st == "in" and q.op.has("xh") and not q.op.has("cr") and q.speed < 2).size() > 1: return false # they wait to cross
	if not land and not cv(b) and gl.get(b, []).any(func(q): return q != u and _rolls(q) and _on(q, z) and (here(q).x - u.op.p[-1].x) * dir(b) < -60): return false # one that started further back comes past here first
	if r != null: r.op.erase("rw") # the one that is leaving hands it on
	R[b] = u; u.op.rw = true; return true
func _rolls_out(u: Ent, q: Ent, m: float) -> bool: return q.op.st == "in" and not q.op.has("cr") and q.speed > 12 and (here(q).x - (u.op.p[-1].x if u.op.st == "taxi" else here(u).x)) * dir(u.op.b) > m # it landed and rolls on, m metres ahead
func _rolls(q: Ent) -> bool: # on its takeoff run, also the player's own
	return q.op.st == "roll" or (q.is_player and not q.op.auto and q.throttle > 0 and q.speed > LOW and not cv(q.op.b) and on_strip(q.op.b, here(q)) and _straight(q))
func _straight(u: Ent) -> bool: return absf(angle_difference(u.yaw, u.op.b.yaw + atan2(dir(u.op.b), 0.0))) < .12
func _lined(u: Ent) -> bool: return not cv(u.op.b) and u.op.s > u.op.hold + 30 and absf(here(u).y - rz(u)) < 2 and _straight(u) # in the middle of the runway: it need not stop first
func _clear(u: Ent) -> bool: # may it start its takeoff run?
	var b: Ent = u.op.b; var x := here(u).x; if cv(b): return _deck_clear(u)
	for q in gl.get(b, []):
		if q == u or not q.alive or not q.gnd: continue
		if _on(q, rz(u)) and not _past(u, q, x * dir(b)) and not (_rolls_out(u, q, 0) and here(q).x * dir(b) > _air_at(u, x * dir(b)) + 150) and (not _rolls(q) or (here(q).x - x) * dir(b) < GAP): return false
	return true

# ---------------- the deck of a carrier: two lines, each plane gets the next free catapult ----------------
# op: cat its catapult, line "fore" or "back" (at FRONT or REAR, where the line begins), q since when it waits. Without both it waits at its place. The bow works while others land.
func _across(b: Ent, k: int) -> bool: return k >= 2 or k == 0 and CATS[b.fac].size() == 1 # this launch line lies on the landing deck
func _strip_free(b: Ent) -> bool: # time enough for a launch from the landing deck
	return not gl.get(b, []).any(func(q): return q.op.st == "in" and q.op.get("rw", false)) and _landing(b, RZ) > 20
func _off_line(b: Ent, k: int, q: Ent) -> float: # how far q is from a launch line
	var p := here(q); var R: Array = CATS[b.fac][k]; return p.distance_to(Geometry2D.get_closest_point_to_segment(p, R[0], R[1]))
func _cat_free(u: Ent, k: int) -> bool:
	var b: Ent = u.op.b; if _across(b, k) and not _strip_free(b): return false
	for q in gl.get(b, []):
		if q == u or q.op.st == "roll": continue
		var c: int = q.op.get("cat", -1) if q.op.st == "taxi" else -1
		if c == k or k == 2 and c == 3 or c < 0 and _off_line(b, k, q) < (u.r + q.r) * .62: return false # 3 starts past 2, so both are filled and emptied together
	return true
func _rear(q: Ent) -> bool: return q.op.get("line", "") == "back" or q.op.get("line", "") == "" and here(q).y < BACK_Z
func _waiting(b: Ent) -> Array: return gl.get(b, []).filter(func(q): return q.op.st == "taxi" and q.op.get("cat", -1) < 0)
func _next(u: Ent) -> bool: # is it its turn? Only the first of a line, and who stands at its place beside it
	var ski: bool = CATS[u.op.b.fac].size() == 1; var L := _waiting(u.op.b); var H := []
	for q in L:
		var l: String = q.op.get("line", ""); var y := here(q).y
		if not ski and _rear(q) != _rear(u) or l == "fore" and y < -12: continue
		if l == "fore" and L.any(func(e): return e.op.get("line", "") == "fore" and here(e).y > y): continue
		if l == "" and _rear(q) and (q.type == "aew" and not ski or L.any(func(e): return e.op.get("line", "") == "back")): continue
		H.append(q)
	return H.has(u) and not H.any(func(q): return q != u and [q.op.get("q", 0.0), q.get_instance_id()] < [u.op.get("q", 0.0), u.get_instance_id()])
func _catapult(u: Ent) -> int: # the one it may drive to now, -1: none
	var b: Ent = u.op.b; if not ok(b) or not _next(u): return -1
	for k in ([0] if CATS[b.fac].size() == 1 else [2, 3] if _rear(u) else [0, 1]): if _cat_free(u, k): return k
	return -1
func _queue(u: Ent) -> String: # which line it stands in
	var b: Ent = u.op.b; var l: String = u.op.get("line", ""); if l == "fore": return l
	var a := here(u); var ski: bool = CATS[b.fac].size() == 1; var L := _waiting(b).filter(func(q): return q != u); var F := L.filter(func(q): return q.op.get("line", "") == "fore")
	if _rear(u):
		if not ski and F.size() < 3 and (u.type == "aew" or not _strip_free(b) or L.all(_rear)) and F.all(func(q): return here(q).distance_to(a) > 24): return "fore" # nobody waits for the bow, or somebody lands
		if l == "" and (u.type != "aew" or ski) and not L.any(func(q): return q.op.get("line", "") == "back"): return "back"
	elif not ski and a.y < 20 and not F.any(func(q): return here(q).y > -14): return "fore"
	return l
func _deck_taxi(u: Ent, dt: float) -> void:
	var o := u.op; if not o.has("q"): o.q = g.match_t
	var had := [o.get("cat", -1), o.get("line", "")]
	if had[0] < 0: o.cat = _catapult(u)
	if o.cat < 0: o.line = _queue(u)
	else: o.erase("line")
	if not o.has("wq"): o.wq = g.match_t
	if not o.has("p") or had != [o.cat, o.get("line", "")]: way_out(u)
	if o.cat < 0 and o.line == "": u.speed = 0.0; _put(u, here(u)); return
	if _blocked(u, dt): u.speed = move_toward(u.speed, 0, 7 * dt); o.s += u.speed * dt; _put(u, _at(o, o.s))
	elif _along(u, dt, 9.0, INF) and o.cat >= 0 and _deck_clear(u): o.st = "roll"; o.t = 0.0
func _deck_clear(u: Ent) -> bool: # nobody on its launch line, and nobody launching next to it
	var b: Ent = u.op.b; var k: int = u.op.cat; if not ok(b): return false
	for q in gl.get(b, []):
		if q == u or not q.alive: continue
		var c: int = q.op.get("cat", -1)
		if q.op.st == "roll":
			if c / 2 == k / 2: return false
		elif q.op.st == "taxi" and c >= 0:
			if k == 3 and c == 2: return false
		elif _off_line(b, k, q) < (u.r + q.r) * .62: return false
	return true

# ---------------- the order of landing: every plane that comes home gets a time for its touchdown ----------------
# op.T: that time (match time), op.fr when the runway is free for it: it waits only for that, never for its own guess in op.T, which moves on while it circles. op.tz its runway, op.key when it could have been there first: who came first lands first, the badly damaged and the player before the others. op.J: how far out it joins
# the line to the runway. A plane that is early flies slower or joins further out instead of circling. While BUSY or more are coming, no gaps are left for takeoffs.
const NEAR_BY := 20000.0; const LINE := 14000.0 # from here on a plane belongs to the line; the far end of the line, metres before the touchdown
const BUSY := 3; const SPACE := [12.0, 15.0]; const DECK_SPACE := [16.0, 16.0, 23.0, 26.0, 29.0] # seconds between two touchdowns: after a fighter, a heavy plane; on a carrier by the place it parks at, the landing deck must be free again
const TAKEOFF := [18.0, 18.0]; const PATIENT := 150.0 # what a takeoff in between adds (ski jump: the second one); after so many seconds at the runway somebody may go even if many want to land
var nxt := {}; var seq_t := 0.0 # base: {runway: when the next one touches down}
func far_of(u: Ent) -> float: return 8000.0 if big(u.d) else 5500.0 # where the last straight part begins
func _v_in(u: Ent, D: float) -> float: var v := vr(u) * 1.02; return minf(u.d.minSpd * 1.7, sqrt(v * v + 5.0 * maxf(0, D - 900))) # the speed D metres before the touchdown
func _secs(u: Ent, D: float) -> float: # the time it needs from there
	var v := vr(u) * 1.02; var top: float = u.d.minSpd * 1.7; if D <= 900: return maxf(0, D) / v
	var s: float = (top * top - v * v) / 5.0; return 900 / v + (_v_in(u, D) - v) / 2.5 + maxf(0, D - 900 - s) / top
func _join(u: Ent, z: float, J: float) -> Vector3: var p := touch_at(u.op.b, big(u.d), z) - ahead(u.op.b) * J; p.y = maxf(p.y + J * SLOPE, Map.ghw(p) + 220); return p
func _way_to(u: Ent, z: float, J: float) -> float: # metres to fly until it is in line J metres out, with the turns
	var h := ahead(u.op.b); var p := _join(u, z, J); var to := Vector3(p.x - u.pos.x, 0, p.z - u.pos.z); var R := clampf(u.speed / maxf(.02, g.turn_rate(u)), 500, 2500); var n := to.length(); if n < 1: return 0.0
	return n + minf(1, n / 1500) * R * (to.angle_to(h) + .5 * to.angle_to(Vector3(u.fwd.x, 0, u.fwd.z)))
func _brisk(u: Ent) -> float: return clampf(u.speed, u.d.minSpd * 1.9, u.d.minSpd * 2.6)
func _ready_in(u: Ent, z: float) -> float: # the earliest touchdown, seconds from now
	return _secs(u, _togo(u)) if u.op.st == "final" else _way_to(u, z, far_of(u)) / _brisk(u) + _secs(u, far_of(u))
func _sequence() -> void:
	nxt = {}; var by := {}
	for u in g.live:
		if not u.op.get("st", "") in ["inb", "final"]: continue
		if u.op.st == "inb" and Vector2(u.pos.x - u.op.b.pos.x, u.pos.z - u.op.b.pos.z).length() > NEAR_BY: u.op.erase("T"); continue
		if by.has(u.op.b): by[u.op.b].append(u)
		else: by[u.op.b] = [u]
	for b in by: _line_up(b, by[b])
func _space(b: Ent, u: Ent, z: float, n: int) -> float: # seconds after u until the next one may touch down; n: how many are coming
	var s: float = DECK_SPACE[u.op.spot if u.op.spot >= 0 else 3] if cv(b) else SPACE[1] if big(u.d) else SPACE[0]; if cv(b) and CATS[b.fac].size() > 1: return s
	var W: Array = gl.get(b, []).filter(func(q): return q.op.st == "taxi" and q.op.has("wq") and (cv(b) or rz(q) == z)); if W.is_empty(): return s
	return s + TAKEOFF[int(cv(b))] if n < BUSY or W.any(func(q): return g.match_t - q.op.wq > PATIENT) else s
func _line_up(b: Ent, L: Array) -> void:
	var now: float = g.match_t; var free := {}; for z in _in_z(b): free[z] = now
	for q in gl.get(b, []): if not cv(b) and q.op.st == "taxi" and q.op.get("rw", false) and q.op.has("c") and free.has(rz(q)): free[rz(q)] = maxf(free[rz(q)], now + (q.op.c[-1] - q.op.s) / 8.0 + 6) # one is lining up
	var F := L.filter(func(u): return u.op.st == "final"); var at := {}; for u in F: at[u] = _ready_in(u, rz(u))
	F.sort_custom(func(p, q): return at[p] < at[q]); var first := {}
	for u in F: var z := rz(u); u.op.T = maxf(now + at[u], free.get(z, now)); free[z] = u.op.T + _space(b, u, z, L.size()); if not first.has(z): first[z] = u.op.T
	var R := L.filter(func(u): return u.op.st == "inb"); var Z: Array = _in_z(b)
	for u in R:
		at[u] = now + _ready_in(u, Z[0]); if not u.op.has("key"): u.op.key = at[u] - (300.0 if u.is_player else 120.0 if u.hp < u.d.hp * HURT else 0.0)
	while not R.is_empty():
		var z: float = Z[0]; for q in Z: if free[q] < free[z]: z = q
		var Q := R.filter(func(u): return at[u] <= free[z] + 4); var u: Ent = null
		if not Q.is_empty():
			for q in Q: if u == null or q.op.key < u.op.key: u = q
		else:
			for q in R: if u == null or at[q] < at[u]: u = q
		R.erase(u); var soon: bool = not cv(b) or maxf(at[u], free[z]) - now < maxf(55, _secs(u, far_of(u)) + 20) # a deck has few places: one is kept only for who is about to land
		if u.op.spot < 0 and soon: u.op.spot = berth_for(u)
		if u.op.spot < 0 and soon or not open_(b, z): u.op.spot = -1; u.op.erase("T"); continue
		u.op.fr = free[z]; u.op.T = maxf(at[u], free[z]); u.op.tz = z; free[z] = u.op.T + _space(b, u, z, L.size()); if not first.has(z): first[z] = u.op.T
	nxt[b] = first
func _landing(b: Ent, z: float) -> float: return nxt.get(b, {}).get(z, INF) - g.match_t # seconds until the next touchdown there
func _may_land(u: Ent) -> bool: # is there room for it on the runway when it touches down? One that lands or starts far enough ahead is no reason to go around
	var b: Ent = u.op.b; var z := rz(u); var D := dir(b); var t := maxf(0, _togo(u)) / maxf(40, u.speed); var x: float = -(TOUCH if big(u.d) else float(NEAR[b.fac]))
	for q in gl.get(b, []):
		if q == u or absf(here(q).y - z) >= 56 and not (z == RZ and q.op.has("cr")): continue
		var qx := here(q).x * D
		if _rolls(q):
			if qx + q.speed * t + _pull(q) * t * t / 2 < x + 180: return false
		elif q.op.st != "in" or qx + q.speed * t * .8 < x + 600: return false
	return true
func _behind(u: Ent) -> float: # how fast it may roll behind somebody on the same runway
	var b: Ent = u.op.b; var D := dir(b); var p := here(u); var v := 50.0; if cv(b) or absf(p.y - rz(u)) >= 25: return v
	for q in gl.get(b, []):
		if q == u or absf(here(q).y - p.y) > 30: continue
		var n: float = (here(q).x - p.x) * D; if n > 0 and n < 700: v = minf(v, sqrt(q.speed * q.speed + 9.0 * maxf(0, n - 45 - u.r - q.r)))
	return v

# ---------------- what an aircraft does ----------------
func step(u: Ent, dt: float) -> bool: # false: it flies and fights as usual
	if u.op.is_empty():
		if retry.get(u, 0.0) > g.match_t: return false
		if low(u) or u.hp < u.d.hp * HURT: if home(u): return true
		else: retry[u] = g.match_t + 20
		return false
	var o := u.op; var b: Ent = o.b
	if cv(b) and not b.alive and u.gnd: g.kill(u, null); return true
	match o.st:
		"park":
			if u.is_player and not o.auto: return true
			if u.type == "cargo" and not u.is_player and g.haul.holds(u) or (u.ord.get("parked", false) or g.cvy.waits(u) or u.rest > g.match_t and u.ord.is_empty()) and not u.is_player: # told to hold here
				o.t += dt; if o.t > WAIT: o.t = WAIT - 2; if _stays(u) and not _soon(u): _tow(u)
				return true
			if inside(u) and not _door(u, true): return true
			for q in ["cat", "line", "q", "p", "wq"]: o.erase(q)
			o.st = "taxi"; if not cv(b): way_out(u)
		"taxi" when cv(b): _deck_taxi(u, dt)
		"taxi":
			if not o.has("p") or not o.get("rw", false) and here(u).y > HOLD and here(u).y < TZ + 14 and _out_z(u) != rz(u): way_out(u) # one runway was closed or is open again
			var go: bool = o.get("rw", false) or ((open_(b, rz(u)) or not b.alive) and o.s > o.hold - 20 and o.get("bt", 0.0) == 0.0 and _take(u, false)); var most := TAXI
			if not go and o.s > o.hold - 20 and not o.has("wq"): o.wq = g.match_t # since when it waits for the runway
			if _blocked(u, dt): u.speed = move_toward(u.speed, 0, 7 * dt); o.s += u.speed * dt; _put(u, _at(o, o.s))
			elif (go and _lined(u) or _along(u, dt, most, INF if go else o.hold)) and _clear(u): o.st = "roll"; o.t = 0.0
		"roll": _roll(u, dt)
		"climb": _climb(u, dt)
		"inb": _inbound(u, dt)
		"final": _final(u, dt)
		"in":
			if o.has("tow") and not _stays(u): o.st = "taxi"; o.erase("tow"); way_out(u); return true # a new order on the way
			if o.has("rev") and absf(o.s - o.rev) < .5 and u.speed < .5 and not _door(u, false): return true
			if o.has("xh"):
				if not o.has("cr") and o.s > o.xh - 25 and _cross_ok(u): o.cr = true
				if here(u).y >= HOLD: o.erase("xh"); o.erase("cr"); _use(u, RZ)
			var stop: bool = u.speed > LOW; if not stop and _blocked(u, dt): u.speed = move_toward(u.speed, 0, 7 * dt); o.s += u.speed * dt; _put(u, _at(o, o.s))
			elif _along(u, dt, 10.0 if cv(b) else _behind(u) if absf(here(u).y - rz(u)) < 25 else TAXI, o.xh if o.has("xh") and not o.has("cr") else INF, 32.0 if cv(b) and stop else BRAKE): o.st = "park" if o.has("tow") else "serve"; o.t = 0.0; u.speed = 0; u.vel = Vector3.ZERO if not cv(b) else b.vel; for q in ["rw", "tow", "from", "rev"]: o.erase(q)
			if o.get("rw", false) and (absf(here(u).y - rz(u)) > 56 if not cv(b) else u.speed < LOW and _beside(here(u)) < -17): o.erase("rw")
		"serve": _serve(u, dt)
	return true
func _beside(p: Vector2) -> float: return (p - WIRE).dot(Vector2(cos(ANG), -sin(ANG))) # metres from the middle of the landing deck, below 0: on the side of the island
func _roll(u: Ent, dt: float) -> void:
	var o := u.op; var b: Ent = o.b; var p := here(u); o.t += dt; var a := _pull(u)
	if cv(b):
		var R: Array = CATS[b.fac][maxi(0, o.get("cat", 0))]; var d: Vector2 = (R[1] - R[0]).normalized(); var n := d.orthogonal(); var far: float = R[0].distance_to(R[1]); a = vr(u) * vr(u) / 2 / far * 1.12
		u.yaw += clampf(angle_difference(u.yaw, b.yaw + atan2(d.x, d.y)), -dt * 2, dt * 2); u.speed += a * dt; var s: float = (p - R[0]).dot(d) + u.speed * dt; _put(u, R[0] + d * s + n * (p - R[0]).dot(n) * (1 - minf(1, dt * 4)))
		if s >= far: _off(u)
		return
	u.yaw += clampf(angle_difference(u.yaw, b.yaw + atan2(dir(b), 0.0)), -dt, dt); u.speed += a * dt; p = Vector2(p.x + dir(b) * u.speed * dt, lerpf(p.y, rz(u), minf(1, dt * 1.5))); _put(u, p)
	if u.speed >= vr(u): _off(u)
func _off(u: Ent) -> void: # the wheels leave the ground
	_land(u, false); u.speed = maxf(u.speed, u.d.minSpd * .82); u.op.st = "climb"; u.op.t = 0.0; u.throttle = 1.0; u.last = u.pos
	if g.near_cam(u.pos, 3000): g.fx.sfx("launch", u.pos, .5)
func _climb(u: Ent, dt: float) -> void:
	var o := u.op; o.t += dt; var h: float = u.pos.y - Map.ghw(u.pos); var far: float = maxf(Map.ghw(u.pos + u.fwd * 900), Map.ghw(u.pos + u.fwd * 2000)) + 120; var y := .34 if far > u.pos.y + 60 else .2
	var des := Vector3(u.fwd.x, 0, u.fwd.z).normalized()
	if u.is_player and not o.auto: var c := Vector3(g.cam_dir.x, 0, g.cam_dir.z).normalized(); des = des.slerp(c, minf(1, o.t * .3)) if des.dot(c) > -.9 else des; y = clampf(g.cam_dir.y, .16, .6)
	des.y = y; glide(u, des.normalized(), minf(u.d.spd, u.speed + 20), dt, 9.0 if not big(u.d) else 5.0)
	if o.get("rw", false) and (h > 35 or o.t > 5): o.erase("rw")
	if h > (45.0 if u.is_player and not o.auto else 160.0) or o.t > 25: u.op = {}; u.throttle = .8; if not u.is_player: g.pick_goal(u)
func glide(u: Ent, des: Vector3, v: float, dt: float, acc := 10.0) -> void: # flies without stalling and without looking at the ground, for takeoff and landing
	var ph := atan2(u.fwd.x, u.fwd.z); u.fwd = g.turn_to(u.fwd, des, g.turn_rate(u) * dt); u.speed = move_toward(u.speed, v, acc * dt); u.vel = u.fwd * u.speed; u.pos += u.vel * dt; u.yaw = atan2(u.fwd.x, u.fwd.z)
	u.roll = lerpf(u.roll, clampf(-angle_difference(ph, u.yaw) / maxf(dt, .001) * 1.4, -.9, .9), minf(1, dt * 3))
const FULL := 25.0 # a base without a free place counts as five times as far away
func home(u: Ent, b: Ent = null) -> bool: # go and land; false when there is nowhere to go
	if b == null:
		var bd := 1e18
		for q in bases(u.team, u.type if not big(u.d) else ""): if ok(q): var d: float = q.pos.distance_squared_to(u.pos) * (1.0 + outside(q) * .3) * (1.0 if room(q, big(u.d), u) > 0 else FULL); if d < bd: bd = d; b = q
	if b == null: return false
	u.op = {st = "inb", b = b, spot = -1, auto = true, t = 0.0}; u.tgt = null; u.egress = 0; return true
func _inbound(u: Ent, dt: float) -> void: # to the start of the approach, and circle there until it is free
	var o := u.op; var b: Ent = o.b; o.t += dt
	if not ok(b): u.op = {}; if not home(u): retry[u] = g.match_t + 20; if u.is_player: g.hud.msg("No airbase can take you now", Color(1, .69, .66))
	if not ok(b): return
	var far := far_of(u); var on: bool = o.has("T"); var z: float = o.tz if on else _in_z(b)[0]; var s: float = o.T - g.match_t if on else 0.0; var fr: float = o.get("fr", o.T) - g.match_t if on else 0.0; var turn := 3.2 if big(u.d) else 1.6
	o.no = o.get("no", 0.0) + dt if not on and Vector2(u.pos.x - b.pos.x, u.pos.z - b.pos.z).length() < NEAR_BY else 0.0
	if o.no > (240.0 if cv(b) else 40.0): # every place is taken: on to another base that has one
		o.no = 0.0; var B: Array = bases(u.team, u.type if not big(u.d) else "").filter(func(q): return q != b and ok(q) and room(q, big(u.d), u) > 0); B.sort_custom(func(p, q): return p.pos.distance_squared_to(u.pos) < q.pos.distance_squared_to(u.pos))
		if not B.is_empty(): home(u, B[0]); return
	if on: # where it joins the line: at the near end, or further out when it would be too early even if it flies slowly
		var fits := func(J: float) -> bool: var w := _way_to(u, z, J); var t := _secs(u, J); return fr - t < w / (u.d.minSpd * 1.25) + 6 and (J <= far or s - t > w / _brisk(u) - 4)
		var J: float = o.get("J", far)
		if J > far and fits.call(far): J = far # straight in as soon as it can
		elif not fits.call(J):
			J = far; while J < LINE and not fits.call(J): J += 500
		o.J = J
	var J_: float = o.get("J", far) if on else LINE; var A := _join(u, z, J_); var to := A - u.pos; var hd := Vector2(to.x, to.z).length(); var go := _togo(u)
	if on and J_ <= far and hd < 1000 * turn and u.pos.y < A.y + 600 and go > far * .75 and fr < _secs(u, go) + 12 and o.spot >= 0:
		o.st = "final"; o.t = 0.0; _use(u, z); if fl.has(b): fl[b].append(u)
		else: fl[b] = [u]
		return
	var c := A
	if hd < 1500 * turn and (not on or J_ > far and fr > _secs(u, J_) + 15): var w := Vector3(-to.x, 0, -to.z).normalized().rotated(Vector3.UP, .7) * 1000 * turn; c = A + w # it waits there
	var way: Vector3 = g.awy.next(u, A) if hd > 15000 and o.get("foe") == null else c; var des := (way - u.pos).normalized(); var gr := maxf(maxf(Map.ghw(u.pos), Map.ghw(u.pos + u.vel * 3)), maxf(Map.ghw(u.pos + u.vel * 6), Map.ghw(u.pos + u.vel * 10))); if hd > 4000: des.y = g.awy.slope(u, g.awy.level(u)) if hd > g.awy.descent(u, gr + 500, .15) + 4000 and o.get("foe") == null else clampf((gr + 500 - u.pos.y) * .002, -.2, .35) # high over the front, out of reach of most anti-aircraft vehicles; level or down with a fighter behind it, that is faster
	else: des.y = maxf(des.y, -.25)
	if u.pos.y < gr + 180: des.y = maxf(des.y, clampf((gr + 300 - u.pos.y) / 700, .3, 1.2))
	if not u.is_player: des = g.clear_of(u, des, gr)
	u.throttle = (1.2 if not u.is_player and g.awy.dash(u, hd - 15000) else 1.0) if hd > 15000 and not u.d.has("radar") else .6 if hd > 6000 else .25
	if on and hd < 15000: u.throttle = clampf((clampf(_way_to(u, z, J_) / maxf(1, s - _secs(u, J_)), u.d.minSpd * 1.25, u.d.minSpd * 2.6) - u.d.minSpd) / (u.d.maxSpd - u.d.minSpd), .02, 1) # the speed that brings it there in time
	if u.flares > 0 and u.flare_cd <= 0 and randf() < dt * 3 and g.missile_on(u): g.drop_flares(u)
	o.look = o.get("look", 0.0) - dt; if o.look <= 0: o.look = randf_range(.5, .8); o.foe = hunter(u)
	if o.get("foe") != null and hd > 15000:
		u.throttle = 1.1 # burner on
		if g.fgt(u) and not u.is_player and u.hp > u.d.hp * .6 and o.foe.alive and o.foe.pos.distance_to(u.pos) < 20000 and range(u.w.size()).any(func(i): return u.w[i].lock == "air" and g.ready_w(u, i)): # healthy and armed: turns on it
			u.op = {}; u.tgt = o.foe; u.lk = 0; retry[u] = g.match_t + 12; return
	g.fly(u, des.normalized(), dt)
func _in_z(b: Ent) -> Array: # where to land: the second runway, so that nobody waits for those who take off and they can cross the first one
	var L := []; if second(b) == null or not b.alive: return [RZ]
	if spare(b): L.append(RZ2)
	elif open_(b, RZ): L.append(RZ)
	return L if not L.is_empty() else [RZ]
func _final(u: Ent, dt: float) -> void:
	var o := u.op; var b: Ent = o.b; var T := touch_at(b, big(u.d), rz(u)); var h := ahead(b); var D := _togo(u); var gr := T.y + gy(u); o.t += dt
	if D < 1000 and not o.get("rw", false) and not (open_(b, rz(u)) and _take(u, true)) and (D < (500.0 if big(u.d) else 320.0) or not open_(b, rz(u))) or o.t > 150: _again(u, "late" if o.t > 150 else "busy"); return # it decides as late as it can
	var c := T - h * maxf(D - (1100.0 if big(u.d) else 650.0), -600.0); c.y = gr + maxf(0, D - (1100.0 if big(u.d) else 650.0)) * SLOPE
	var off := Vector3(u.pos.x - T.x, 0, u.pos.z - T.z); off -= h * off.dot(h); var want := gr + maxf(0, D) * SLOPE; var des := h * 420 - off; des.y = clampf((want - u.pos.y) * .9 - 420 * SLOPE * signf(maxf(0, D)), -110, 90) # back to the middle, down the slope
	var side := Vector3.ZERO; if cv(b): side = (b.vel - h * b.vel.dot(h)) * 420.0 / maxf(40, u.speed); des += side # the landing deck is not in line with the ship: it moves sideways
	if D > 2500:
		des = c - u.pos; var flat := Vector3(des.x, 0, des.z); var nose := Vector3(u.fwd.x, 0, u.fwd.z).normalized(); var a := nose.signed_angle_to(flat, Vector3.UP); des.y = maxf(des.y, -.3 * flat.length())
		if absf(a) > 1: des = nose.rotated(Vector3.UP, signf(a)) * flat.length() + Vector3(0, des.y, 0) # a turn to the side: the shortest way to the opposite direction would be a dive
		if u.pos.y < Map.ghw(u.pos + u.vel * 3) + 60: des.y = absf(des.length()) * .2
	if u.pos.y < gr + 5 and D < 900: des = h * 420 - off + side; des.y = -maxf(6.0, (u.pos.y - gr) * 7) # flare
	glide(u, des.normalized(), maxf(vr(u) * 1.02, _v_in(u, D) * (clampf(1 + (_secs(u, D) + g.match_t - o.T) * .05, .75, 1) if o.has("T") and D > 900 else 1.0)), dt, 14.0) # slower when it is early
	if D < 900 and off.length() > (12.0 if cv(b) else 24.0 + maxf(0, D - 300) * .05): _again(u, "beside"); return
	if cv(b) and D < 8 and D > -60 and u.pos.y < gr + 4: u.pos.y = gr
	if u.pos.y <= gr + .15 and D < 260: _down(u)
	elif D < -500: _again(u, "past")
var rounds := [] # why somebody went around, for the tests
func _again(u: Ent, why := "") -> void: # go around
	rounds.append(why)
	if OS.has_feature("editor") and "--why" in OS.get_cmdline_user_args(): print("SIM  around %.0f s: %s %s D %.0f v %.0f T %.1f; %s" % [g.match_t, u.type, why, _togo(u), u.speed, u.op.get("T", 0.0) - g.match_t, gl.get(u.op.b, []).filter(func(q): return q.op.st != "park" and q.op.st != "serve").map(func(q): return [q.type, q.op.st, here(q).round(), roundi(q.speed), q.op.get("rw", false), q.op.get("cat", -1)])])
	if u.op.b.alive: for q in ["rw", "rz", "xh", "cr", "T", "J", "fr"]: u.op.erase(q)
	if u.op.b.alive: u.op.st = "inb"; u.op.spot = -1; u.op.t = 0.0; u.fwd.y = .3; u.fwd = u.fwd.normalized(); u.throttle = 1.0; u.speed = maxf(u.speed, u.d.minSpd)
	else: u.op = {}
func _down(u: Ent) -> void:
	_land(u, true); u.op.st = "in"; u.op.t = 0.0; if u.op.spot < 0: u.op.spot = maxi(0, free_spot(u.op.b, big(u.d), u))
	u.yaw = atan2(u.fwd.x, u.fwd.z); _fwd(u); if g.near_cam(u.pos, 2500): for k in 8: g.fx.emit(0, u.pos - Vector3(0, gy(u) - .3, 0) + g.fx.rv(1.5), g.fx.rv(1) + Vector3(0, 1, 0), 1.6, .8, 3, Color(.8, .8, .8, .5), 1.0)
	if u.is_player and not u.op.auto: return
	if not _stays(u) and _hall(u) or _stays(u) and not _hall(u) and _tight(u): var i := berth_for(u); if i >= 0: u.op.spot = i # another order since the approach began
	_way_in(u)
func _serve(u: Ent, dt: float) -> void: # mended, rearmed and turned round
	var o := u.op; var b: Ent = o.b; if b.alive and not ok(b, false): return # nobody works in a ruined base; the engineers mend it first
	o.t += dt; u.speed = 0; u.hp = minf(u.d.hp, u.hp + u.d.hp * dt / SERVE)
	if not (u.is_player and not o.auto): u.yaw += clampf(angle_difference(u.yaw, face(u)), -dt * .35, dt * .35)
	_put(u, here(u))
	if o.t < SERVE and b.alive: return
	fill(u); u.hp = maxf(u.hp, u.d.hp * .5) if not b.alive else u.d.hp; o.st = "park"; o.t = 0.0; o.erase("p")
	if u.is_player: o.auto = false; g.hud.msg(g.opt.t("Mended and rearmed · {K} takes off by itself"), Color(.62, .96, .62))

# ---------------- the player ----------------
func auto_key() -> void: # K: on the ground taxi and take off, in the air land
	var u: Ent = g.player; if u == null or u.dom != "jet" or u.in_v != null: return
	if u.op.is_empty() and not g.key(KEY_SHIFT): g.pil.key_hold(); return
	if u.op.is_empty():
		g.pil.hold = {}; g.pil.sight = false
		if home(u): g.hud.msg(g.opt.t("Landing by itself at %s · any flight key takes over · {K} off") % name(u.op.b))
		else: g.hud.msg("No airbase can take you now", Color(1, .69, .66))
		return
	u.op.auto = not u.op.auto; if not u.op.auto: _manual(u); return
	g.hud.msg("Taxi and takeoff by itself" if u.gnd else "Autopilot on"); if not u.gnd: return
	u.op.erase("p"); if u.op.st == "serve": return
	u.op.st = "taxi"; if not needs(u) or at_stand(u.op.b, here(u)): return
	var i := free_spot(u.op.b, big(u.d), u); if i < 0: return
	u.op.spot = i; u.op.st = "in"; u.op.rw = true; _way_in(u); g.hud.msg("Taxi to the hangar by itself")
func needs(u: Ent) -> bool: return u.hp < u.d.hp or range(u.w.size()).any(func(i): return u.res.size() > i and stocked(u, i) and (u.ammo[i] < int(u.w[i].mag) or u.res[i] < loads(u.w[i]) - 1)) # work for the ground crew
func wait_for(u: Ent) -> String: # what a taxiing aircraft waits for, "" while it moves
	var o := u.op; if o.st != "taxi" or u.speed > .2: return ""
	if o.get("bt", 0.0) > 0: return "waiting in the queue"
	if cv(o.b): return "waiting, the deck is damaged" if not ok(o.b) else "waiting for a free catapult" if o.get("cat", -1) < 0 else "on the catapult"
	return "" if o.has("hold") and o.s < o.hold - 8 else "waiting, the runway is closed" if not ok(o.b) else "waiting for the runway"
func _manual(u: Ent) -> void:
	g.hud.msg("You have control")
	if not u.gnd: u.op = {}; g.pil.ahead(u); return # the view goes where the plane flies, or it would dive after the mouse
	u.op.auto = false; for q in ["p", "rw", "cat", "line", "q"]: u.op.erase(q)
	if u.op.st != "serve": u.op.st = "park"
func name(b: Ent) -> String: return b.d.n if cv(b) else b.site.get("n", "the airbase")
func player(u: Ent, dt: float, f: float, s: float, sh: bool) -> void: # replaces the flight controls while u.op is set
	var o := u.op; hint_t -= dt
	if o.auto and (f != 0 or s != 0) and o.t > .3 and not (o.st == "climb"): _manual(u); if u.op.is_empty(): return
	o = u.op
	if o.auto or o.st == "climb": o.t += 0.0 if o.st in ["climb", "inb", "final", "serve", "roll"] else dt; step(u, dt); _cam(u, dt); return
	if o.st == "serve": step(u, dt); if absf(f) + absf(s) < .1 or u.op.st != "serve": return
	if cv(o.b) and not o.b.alive: g.kill(u, null); return
	var b: Ent = o.b; var p := here(u); var strip := on_strip(b, p); var v := vr(u); o.st = "park"
	var pull := 3.0; var most := LOW
	if (strip and f > 0) or sh: pull = (v * v / 2 / (LAUNCH[b.fac][1].y - LAUNCH[b.fac][0].y) * 1.12 if cv(b) else 5.0 if big(u.d) else 9.0); most = v * 1.3
	if f > 0 or sh: u.speed = move_toward(u.speed, most, pull * dt)
	elif f < 0: u.speed = move_toward(u.speed, -3.0, (32.0 if cv(b) else 9.0) * dt)
	else: u.speed = move_toward(u.speed, 0, (12.0 if cv(b) and u.speed > 8 else 1.2) * dt)
	u.throttle = clampf(f, 0, 1); u.yaw -= s * dt * clampf(8.0 / maxf(absf(u.speed), 1), .12, .65); p += Vector2(sin(u.yaw - b.yaw), cos(u.yaw - b.yaw)) * u.speed * dt
	if cv(b) and not on_deck(b, p) and u.speed < v * .95: p = here(u); u.speed = 0 # the crew stops it at the edge
	_put(u, p)
	if not cv(b): u.pos.y = maxf(u.pos.y, Map.gh(u.pos) + gy(u)); u.hw = 0; if absf(u.speed) < 45: g.col.ground(u, dt)
	if not u.alive: return
	if u.speed >= v and ((not cv(b) and (f > 0 or sh)) or (cv(b) and (not on_deck(b, p) or p.y > LAUNCH[b.fac][1].y))): u.op.auto = false; _off(u); return
	if u.speed > 30: _cam(u, dt)
	if absf(u.speed) < .5 and at_stand(b, p) and needs(u): o.st = "serve"; o.t = 0.0
func _cam(u: Ent, dt: float) -> void: if u.op.get("st", "") in ["roll", "climb", "park"] and u.speed > 30: g.cam_yaw = lerp_angle(g.cam_yaw, u.yaw, minf(1, dt * .8)); if u.op.st == "roll": g.cam_pitch = lerpf(g.cam_pitch, .05, minf(1, dt * .8))
func on_strip(b: Ent, p: Vector2) -> bool: return on_deck(b, p) and absf(p.x - LAUNCH[b.fac][0].x) < 10 and p.y > LAUNCH[b.fac][0].y - 20 if cv(b) else absf(p.x) < 1390 and (absf(p.y - RZ) < 27 or absf(p.y - RZ2) < 27 and second(b) != null and second(b).todo <= 0)
func on_deck(b: Ent, p: Vector2) -> bool: return p.y > -164 and p.y < 163 and p.x > -38 and p.x < (39.0 if p.y < 62 else 24.0)
func at_stand(b: Ent, p: Vector2) -> bool: return p.x < -18 if cv(b) else p.y > TZ + 14 and p.y < 40 and absf(p.x) < 640
func touch(u: Ent) -> bool: # the player's own landing: true when the wheels are on a runway or a deck
	if not u.is_player or not u.op.is_empty(): return false
	for b in bases(u.team, u.type if not big(u.d) else ""):
		var q: Vector3 = g.rep.local(b, u.pos); var p := Vector2(q.x, q.z); if not (on_deck(b, p) if cv(b) else on_strip(b, p)): continue
		if q.y > top(b, p.y) + gy(u) + .4: return false
		if cv(b) and q.y < DECK[b.fac] - 7: return false # into the hull
		var fast: float = u.speed / (u.d.minSpd * (1.3 if cv(b) else 1.5)); var sink := -u.vel.y; var side := absf(wrapf(u.yaw - atan2(ahead(b).x, ahead(b).z), -PI, PI)); if not cv(b): side = minf(side, PI - side)
		if fast > 1 or sink > 14 or side > .5: g.hud.msg("Too fast to land" if fast > 1 else "Came down too hard" if sink > 14 else "Not in line with the runway", Color(1, .69, .66)); if cv(b): u.pos.y -= 9; g.kill(u, null)
		if fast > 1 or sink > 14 or side > .5: return cv(b)
		u.op = {st = "park", b = b, spot = -1, auto = false, t = 0.0}; if not cv(b) and p.y < XH: u.op.rz = RZ2
		_down(u); u.op.st = "park"; g.hud.msg(g.opt.t("Landed · {S} brakes · {K} taxis to the hangar") if not cv(b) else g.opt.t("On deck · {S} brakes · {K} parks and rearms")); _put(u, p); return true
	return false
func wheels(u: Ent) -> bool: # is the landing gear down?
	if u.gnd: return true
	if u.op.is_empty(): return u.is_player and u.speed < u.d.minSpd * 1.25 and u.pos.y - Map.ghw(u.pos) < 160
	return (u.op.st == "climb" and u.op.t < 3.5) or (u.op.st == "final" and _togo(u) < 2600)
func hint(u: Ent) -> Array: # [large, small] for the HUD
	if u.dom != "jet" or u.in_v != null: return []
	var ah: Array = g.pil.hint(u); if not ah.is_empty() and (not dry(u) or fmod(g.match_t, 12) < 8): return ah
	var o := u.op; var T := Callable(g.opt, "t")
	if o.is_empty():
		if not dry(u) and u.hp > u.d.hp * HURT: return []
		var b: Ent = null; var bd := 1e18; for q in bases(u.team, u.type if not big(u.d) else ""): if ok(q) and q.pos.distance_to(u.pos) < bd: bd = q.pos.distance_to(u.pos); b = q
		if b == null: return ["", "No airbase left to land at"] if dry(u) else []
		return ["", T.call("%s · land at %s, %s away · Shift+{K} does it for you") % ["Missiles and bombs used up" if dry(u) else "Badly damaged", name(b), g.hud.km(bd)]]
	match o.st:
		"serve": return ["Mending and rearming, %d s" % ceili(maxf(0, SERVE - o.t)), T.call("{W} leaves early")]
		"climb": return ["", "The mouse steers"]
		"inb": return ["Autopilot: back to " + name(o.b), T.call("{W} {A} {S} {D} take over · {K} off")]
		"final": return ["Autopilot: landing at " + name(o.b), T.call("{W} {A} {S} {D} take over · {K} off")]
	if o.auto: return ["Autopilot: " + (wait_for(u) if wait_for(u) != "" else "taxi to the runway" if o.st == "taxi" else "takeoff" if o.st == "roll" else "to the hangar"), T.call("{W} {A} {S} {D} take over · {K} off")]
	if on_strip(o.b, here(u)) and u.speed > 20 and u.throttle <= 0: return ["%d km/h" % (u.speed * 3.6), T.call("{S} brakes · {K} taxis to the hangar to rearm · {W} takes off again")]
	if on_strip(o.b, here(u)): return ["%d of %d km/h" % [u.speed * 3.6, vr(u) * 3.6], T.call("Hold {W} to take off, keep it straight with {A} {D}")]
	return ["Follow the yellow line to the runway" if not cv(o.b) else "Follow the yellow line to the launch position", T.call("{W} {S} throttle and brake · {A} {D} steer · {K} taxi and take off by itself")]
func new_line() -> MeshInstance3D: # the painted way to the runway
	var o := MeshInstance3D.new(); o.mesh = ImmediateMesh.new(); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1, .8, .15, .75); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; o.material_override = m; return o
func show(dt: float) -> void: # the line on the ground, every frame
	var u: Ent = g.player; var on: bool = g.state == "play" and u != null and u.alive and not u.op.is_empty() and u.gnd and u.op.st in ["park", "taxi"]
	if not on:
		if is_instance_valid(line): line.visible = false
		return
	if not is_instance_valid(line):
		line = new_line(); g.add_child(line)
	var b: Ent = u.op.b; line.visible = true; line.transform = Transform3D(Basis(Vector3.UP, b.yaw), b.pos); line_t -= dt; if line_t > 0: return
	line_t = .4; var keep := u.op.duplicate(); way_out(u); var P: PackedVector2Array = u.op.p; var tail: Vector2 = (CATS[b.fac][maxi(0, u.op.get("cat", 0))][1] if not keep.auto or u.op.get("cat", -1) >= 0 else P[-1]) if cv(b) else P[-1] + Vector2(dir(b) * 700, 0); P.append(tail); if not keep.auto: u.op = keep
	else: for q in ["p", "c", "k", "s", "i", "hold"]: if keep.has(q): u.op[q] = keep[q]
	var M: ImmediateMesh = line.mesh; M.clear_surfaces(); M.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in P.size():
		var d: Vector2 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized().orthogonal() * .7
		for k in [-1.0, 1.0]: M.surface_add_vertex(Vector3(P[i].x + d.x * k, top(b, P[i].y) + .14, P[i].y + d.y * k))
	M.surface_end()

# ---------------- words and saving ----------------
func doing(u: Ent) -> Array: # for the list of units
	var o := u.op
	match o.st:
		"park": return [("In a hangar at " if inside(u) else "At ") + name(o.b), "wait"]
		"taxi": var w := wait_for(u); return [w.left(1).to_upper() + w.substr(1), "wait"] if w != "" else ["Taxiing to the catapult" if cv(o.b) and CATS[o.b.fac].size() > 1 else "Taxiing to the runway", "move"]
		"roll", "climb": return ["Taking off", "move"]
		"inb", "final": return ["Landing at " + name(o.b) if o.st == "final" else "In line to land at %s, %d s" % [name(o.b), maxf(0, o.T - g.match_t)] if o.has("T") else "Returning to " + name(o.b), "move"]
		"in": return ["Into a hangar at " + name(o.b) if o.has("tow") else "Landed at " + name(o.b), "move"]
	return ["Mended and rearmed, %d s" % ceili(maxf(0, SERVE - o.t)), "wait"]
func pack(u: Ent, idx: Dictionary) -> Dictionary:
	var a := {gnd = u.gnd, res = Array(u.res)}; var o := u.op
	if not o.is_empty() and idx.has(o.b): var p := here(u); a.merge({st = o.st, b = idx[o.b], spot = o.spot, auto = o.auto, t = o.t, x = p.x, z = p.y, rw = o.get("rw", false), tow = o.has("tow"), rz = rz(u), cat = o.get("cat", -1)})
	return a
func unpack(u: Ent, a: Dictionary, all: Array) -> void: # everything else is there already
	u.res = []; for n in a.get("res", []): u.res.append(int(n))
	if not a.has("st"): return
	u.op = {st = a.st, b = all[a.b], spot = a.spot, auto = a.auto, t = a.t}; if a.gnd: _use(u, a.get("rz", RZ))
	if not a.gnd: if a.st == "final": u.op.st = "inb"; u.op.spot = -1
	if not a.gnd: return
	var v := u.speed; _land(u, true); u.speed = v; _put(u, Vector2(a.x, a.z)); if cv(u.op.b) and a.st in ["taxi", "roll"]: u.op.cat = int(a.get("cat", 0 if a.rw else -1)) # before the lines there was one catapult
	elif a.rw: u.op.rw = true; _runs(rz(u))[u.op.b] = u
	if a.get("tow", false): u.op.tow = true
	if a.st == "in" and not (u.is_player and not a.auto): _way_in(u)

# ---------------- units in the air at the start, limits, orders ----------------
func aloft(t: int, ref: Vector3) -> Array: # [place in the air near an airbase, heading], [] without an airbase
	var B: Array = bases(t, "").filter(func(b): return b.alive); if B.is_empty(): return []
	B.sort_custom(func(a, b): return a.pos.distance_squared_to(ref) < b.pos.distance_squared_to(ref))
	var b: Ent = B[0]; var a := randf() * TAU; var r := randf_range(1500, 5000); var p := b.pos + Vector3(cos(a) * r, 0, sin(a) * r); p.y = maxf(Map.ghw(p), b.pos.y) + randf_range(600, 1000); return [p, g._face(t, b.pos)]
func most(t: int, ty: String, ai := false) -> int: # how many of a type a side may have
	var n := int(g.udef(t, ty).get("most", 9999)); if not ai or n > 999: return n
	var c: int = g.cap(t); return mini(n, (0 if c < 10 else 1 if c < 60 else 2 if c < 160 else 3) if ty == "cargo" else (0 if c < 12 else 1 if c < 60 else 2) if ty in ["awacs", "aew"] else 0 if c < 24 else 1 if c < 128 else 2)
func full(t: int, ty: String) -> String: # why no more of them, "" when there is room
	var m := most(t, ty); if m > 999: return ""
	var w: float = gone[t].get(ty, -1e9) + BACK.get(ty, 0.0) - g.match_t; if w > 0: return "One was lost, the next in %s" % ("%d min" % ceili(w / 60) if w > 90 else "%d s" % ceili(w))
	return "" if g.ents.filter(func(e): return e.unit and e.alive and e.team == t and e.type == ty and not e.extra).size() + g.yard.all(t, ty) < m else "Only %d at a time" % m
const BACK := {awacs = 300.0, aew = 240.0, cv = 900.0} # seconds until a side may replace a lost one
var gone := [{}, {}]
func lost(e: Ent) -> void: if BACK.has(e.type) and not e.extra: gone[e.team][e.type] = g.match_t
func want(t: int, ty: String, cnt: Dictionary) -> float: # the AI sees to its first AWACS and carrier once it has an army
	return 3.0 if BACK.has(ty) and not cnt.has(ty) and most(t, ty, true) > 0 and cnt.values().reduce(func(a, b): return a + b, 0) > g.cap(t) * .5 else 0.0
func recall(u: Ent) -> void: # a new order: turn round, unless there is nothing left to fight with
	if u.dom == "jet" and u.op.get("st", "") in ["inb", "final"] and not low(u) and u.hp > u.d.hp * HURT: u.op = {}

# ---------------- carriers at sea, AWACS ----------------
const DEEP := -10.0; var bth := {}
func deep(p: Vector3) -> bool: # room for a ship of 330 m
	if Map.gh(p) > DEEP or not Map.in_bounds(p): return false
	for q in [Vector3(260, 0, 0), Vector3(-260, 0, 0), Vector3(0, 0, 260), Vector3(0, 0, -260)]: if Map.gh(p + q) > DEEP: return false
	return true
func berth(p: Ent) -> Vector2: # where a carrier lies off a port, from the port in metres
	if not bth.has(p):
		bth[p] = Vector2.INF
		for r in range(1500, 14000, 400):
			for a in [0.0, .25, -.25, .5, -.5, .8, -.8]:
				var q := Vector2(sin(p.yaw + a), cos(p.yaw + a)) * r; if deep(p.pos + Vector3(q.x, 0, q.y)): bth[p] = q; break
			if bth[p] != Vector2.INF: break
	return bth[p]
func berth_free(p: Ent) -> Array: # [place, heading] for a new carrier
	if p == null or berth(p) == Vector2.INF: return []
	return _water(p, Vector3(p.pos.x + berth(p).x, 0, p.pos.z + berth(p).y), CV_ROOM, deep)
func ship_free(p: Ent) -> Array: # the same for a destroyer, closer to the port
	if p == null or p.ship_pt == Vector3.INF: return []
	return _water(p, Vector3(p.ship_pt.x, 0, p.ship_pt.z), SHIP_ROOM, func(q: Vector3) -> bool: return Map.in_bounds(q) and Map.gh(q) < -9 and [Vector3(100, 0, 0), Vector3(-100, 0, 0), Vector3(0, 0, 100), Vector3(0, 0, -100)].all(func(o): return Map.gh(q + o) < -7))
const CV_ROOM := [6000.0, 700.0, 140]; const SHIP_ROOM := [2500.0, 400.0, 90] # new ships at a port: circle, distance to every other ship, places to try
func _water(p: Ent, c: Vector3, R: Array, fits: Callable) -> Array: # the free place nearest to c, with open water between the two
	var S: Array = g.ents.filter(func(e): return e.unit and e.alive and e.dom == "sea")
	for i in R[2]:
		var a: float = i * 2.39996; var r: float = R[0] * sqrt(float(i) / R[2]); var q := c + Vector3(cos(a) * r, 0, sin(a) * r)
		if not fits.call(q) or S.any(func(e): return Vector2(e.pos.x - q.x, e.pos.z - q.z).length() < (R[1] if not g.nav.boat(e) else 200.0)): continue
		var n := ceili(r / 150.0); if range(1, n).all(func(k): return Map.gh(c.lerp(q, float(k) / n)) < -5): return [q, p.yaw]
	return []
func near_port(u: Ent) -> float: # how close to a port the yard can work on it
	var p: Ent = g.near_st(u.team, "port", u.pos); return 4500.0 if p == null or berth(p) == Vector2.INF else maxf(4500, berth(p).length() + 2500)
func cruise(u: Ent) -> Vector3: # where a carrier goes by itself: deep water on its own side, off the port when badly hit
	var p: Ent = g.near_st(u.team, "port", u.pos)
	if u.hp < u.d.hp * .6 and p != null and berth(p) != Vector2.INF: return Vector3(p.pos.x + berth(p).x, 0, p.pos.z + berth(p).y)
	if u.goal != Vector3.INF and u.stuck <= 40 and u.goal.distance_to(u.pos) > 1500 and deep(u.goal): return u.goal # it gets there first
	for i in 60:
		var q: Array = Map.meta.SEA[randi() % int(Map.meta.SEA_N)]; var w := Map.local(q[0], q[1]); var d := w.distance_to(u.pos)
		if d < 3000 or d > 40000 or not deep(w): continue
		if i < 45 and int(q[2]) != (0 if g.side(u.team) == "th" else 1): continue
		if g.sites[1 - u.team].any(func(s): return Vector2(s.x - q[0], s.z - q[1]).length() < 30000): continue
		return w
	return u.pos
func busy(b: Ent) -> bool: return run.has(b) or fl.has(b) or gl.get(b, []).any(func(q): return q.op.get("cat", -1) >= 0) # flight operations: it holds its course
func sail(u: Ent, dt: float) -> bool:
	if u.goal == Vector3.INF: g.pick_goal(u)
	var to := Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z); var d := to.length()
	if d < 400:
		if u.ord.is_empty() and u.hp >= u.d.hp * .6 and (not g.hq.led(u.team) and u.team == 1 or g.autonomy(u.team) == 2) or not u.ord.is_empty() and u.ord.pat > 0: g.pick_goal(u) # in Balanced a carrier keeps station
		u.speed = move_toward(u.speed, 0, .4 * dt); g.ship_move(u, dt); return true
	var w: Vector3 = g.nav.next(u); to = Vector2(w.x - u.pos.x, w.z - u.pos.z); var near := to.length(); var des := atan2(to.x, to.y); var free := false # around islands, in deep water
	for k in 13:
		var a: float = des + .25 * ceilf(k / 2.0) * (1 if k % 2 else -1) * u.side; free = true
		for r in [300.0, 700.0, 1200.0]: if r < near + 300 and Map.gh(u.pos + Vector3(sin(a), 0, cos(a)) * r) > -9.5: free = false; break
		if free: des = a; break
	if not busy(u): u.yaw += clampf(angle_difference(u.yaw, des), -u.d.turn * dt, u.d.turn * dt)
	u.speed = move_toward(u.speed, u.d.spd * (g.tr.pace(u) if absf(angle_difference(u.yaw, des)) < .6 else .3), .4 * dt); g.ship_move(u, dt); u.stuck += dt
	if u.stuck > 40: if u.pos.distance_to(u.last) < 30 and not u.is_player: g.pick_goal(u); u.side = -u.side
	if u.stuck > 40: u.last = u.pos; u.stuck = 0
	return true
func station(u: Ent) -> Vector3: # where an AWACS circles: about 50 km from the nearest enemy flag or base, not next to another one
	var foes := PackedVector2Array(); var own := PackedVector2Array(); var others := PackedVector2Array(); var t := u.team
	for p in g.points: if p.owner == 1 - t: foes.append(Vector2(p.x, p.z))
	for p in g.points: if p.owner == t: own.append(Vector2(p.x, p.z))
	for q in 2: for s in g.sites[q]: if s.structs.any(func(e): return e.alive and not e.aux): (foes if q != t else own).append(Vector2(s.x, s.z))
	for e in g.live: if e != u and e.team == t and e.d.has("radar") and e.goal != Vector3.INF: others.append(Vector2(e.goal.x + Map.ox, e.goal.z + Map.oz))
	var me := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var best := me; var bs := 1e18
	for o in own: for k in 9:
		var w := o + (Vector2.ZERO if k == 8 else Vector2(cos(k * PI / 4), sin(k * PI / 4)) * 30000); if not Map.in_bounds(Map.local(w.x, w.y)): continue
		var d := 1e9; for f in foes: d = minf(d, w.distance_to(f))
		var v: float = (absf(d - 50000) if d > 50000 else (50000 - d) * 5) + w.distance_to(me) * .1
		for q in others: v += maxf(0, 80000 - w.distance_to(q))
		if v < bs: bs = v; best = w
	return Map.local(best.x, best.y)
func on_ship(e: Ent) -> bool: return e.op.has("b") and e.op.b.unit
