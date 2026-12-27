extends "res://scripts/plan.gd"
# Drone raids (g.raid): kamikaze drones against a list of targets, until you stop it. The window is raid_view.gd (key F3).
# Every truck that takes part fires its drones one after the other, each at the next target in the list, and starts again at the top after the last one.
# Empty trucks go and load by themselves and carry on; a truck that reaches none of the targets drives closer. A drone never follows anything: its place is
# fixed at the launch (drones.gd). Destroyed targets leave the list, places stay in it.
# targets: {e, x, z, n (drones in one round), w "", r (still to come in this round), sent, hit}
const PACE := [2.5, 10.0, 30.0, 60.0]; const CLOSE := .85 # seconds between two launches of the whole raid; a truck drives until it is this part of the range away
var on := false; var crew: Array = []; var pace := 0; var turn := 0; var next := 0.0; var posts := {} # posts: the orders this gave to trucks
func clear() -> void: super(); on = false; crew = []; pace = 0; turn = 0; next = 0.0; posts = {}
func fits(u: Ent, i: int) -> bool: return u.w[i].base and u.kin == "kam"
func carries(u: Ent) -> bool: return u.kin == "kam"
func ours() -> Array: return crew if on else shooters()
func keeps(_u: Ent, _w: Dictionary) -> bool: return false
func busy(u: Ent) -> bool: return on and crew.has(u) if u.team == tm else twin != null and twin.busy(u) # it picks no targets of its own
func can(u: Ent, i: int, T: Dictionary) -> bool:
	if not fits(u, i): return false
	var p := at(T); return Vector2(p.x - u.pos.x, p.z - u.pos.z).length() < u.w[i].rng * .98
func hits(T: Dictionary) -> int: # so many drones destroy it, 0 for a place
	if T.e == null: return 0
	var b := 0.0; for u in ours(): b = maxf(b, u.w[0].dmg * Map.meta.DMUL[u.w[0].dt][T.e.cls])
	return ceili(T.e.hp / b) if b > 0 else 0
func add(x: float, z: float, e: Ent = null) -> Dictionary:
	var T := super(x, z, e); if not T.has("r"): T.n = 1; T.r = 1; T.sent = 0; T.hit = 0
	return T
func more(T: Dictionary, k: int) -> void: super(T, k); if T.has("r"): T.r = clampi(T.r + k, 0, maxi(0, T.n))
func reach(T: Dictionary) -> int: return ours().filter(func(u): return u.alive and can(u, 0, T)).size() # trucks that have it in range now
func ready() -> int: return ours().reduce(func(s, u): return s + u.ammo[0], 0)
func begin() -> bool:
	if targets.is_empty(): g.hud.msg("Choose targets first", BAD); return false
	crew = shooters(); if crew.is_empty(): g.hud.msg("You have no drone trucks", BAD); return false
	if g.hq.ask("raid", [wish(), pace]): on = true; return true
	on = true; turn = 0; next = 0.0; for T in targets: T.r = T.n
	g.hud.msg("Drone raid: %d truck%s, %d target%s" % [crew.size(), "" if crew.size() == 1 else "s", targets.size(), "" if targets.size() == 1 else "s"]); return true
func halt(s := "") -> void: # drones in the air fly on
	if on and g.hq.ask("raid_stop"): on = false; crew = []; return
	on = false; for u in posts: if u.alive and is_same(u.ord, posts[u]): u.ord = {}; g.tr.rethink(u)
	posts = {}; crew = []; if s != "": g.hud.msg(s)
func pick(u: Ent) -> int: # the next target in turn that this truck reaches, -1 for none
	var n := targets.size()
	for pass_ in 2:
		for k in n: var i := (turn + k) % n; if targets[i].r > 0 and can(u, 0, targets[i]): return i
		for T in targets: if can(u, 0, T): T.r = T.n # everything in reach has had its share: the next round
	return -1
func step(_dt: float) -> void: # every step of the battle
	if not on: return
	crew = crew.filter(func(u): return u.alive); var gone: int = targets.size(); targets = targets.filter(func(T): return T.e == null or T.e.alive)
	if targets.size() < gone: turn = 0 if targets.is_empty() else turn % targets.size()
	if targets.is_empty(): halt("Drone raid finished: every target is destroyed"); return
	if crew.is_empty(): halt("Drone raid over: no drone truck is left"); return
	if g.match_t < next: return
	for u in crew:
		if u.in_v != null or u.ammo[0] <= 0 or not g.ready_w(u, 0): continue
		var i := pick(u)
		if i < 0: _closer(u); continue
		if not u.is_player: # it stops to fire
			if not posts.has(u) or not is_same(u.ord, posts[u]) or posts[u].done < 0:
				if posts.get(u, null) == null and u.ord.get("keep", false) == false and not u.ord.is_empty() and u.ord.done < 0: continue # you sent it somewhere: first that
				var h: Dictionary = g.tr.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); h.done = g.match_t; posts[u] = h; u.ord = h; u.rtb = false; u.tgt = null; g.pick_goal(u)
			if absf(u.speed) > 2: continue
		var T: Dictionary = targets[i]; var e: Ent = T.e if T.e != null and sees(T.e) else null; var k: int = g.drn.list.size()
		if not g.fire(u, 0, at(T), e) and g.drn.list.size() == k: continue
		if g.drn.list.size() > k: g.drn.list[-1].px.raid = T
		T.r -= 1; T.sent += 1; turn = (i + 1) % targets.size(); next = g.match_t + PACE[pace] / (crew.size() if pace == 0 else 1); return
func _closer(u: Ent) -> void: # towards the nearest target until it is in range
	if u.is_player or (posts.has(u) and is_same(u.ord, posts[u]) and posts[u].done < 0): return
	var a := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var b := Vector2.INF; for T in targets: var q := Vector2(T.x, T.z); if b == Vector2.INF or a.distance_to(q) < a.distance_to(b): b = q
	var to: Vector2 = b + (a - b).normalized() * u.w[0].rng * CLOSE
	for i in 30: # dry ground of our own side of the border, or as close to it as there is
		var p: Vector2 = to + Vector2.from_angle(randf() * TAU) * i * 300; if Map.height(p.x, p.y) < 1.5 or not Map.cell(p.x, p.y) & 16 or g.city.shut(u, Map.local(p.x, p.y)): continue
		var o: Dictionary = g.tr.order_at(p.x, p.y); posts[u] = o; u.ord = o; u.rtb = false; g.pick_goal(u); return
func say(u: Ent) -> Array: # for the list of units, [] when it does nothing for the raid
	if u.team != tm: return twin.say(u) if twin != null else []
	if not busy(u): return []
	return ["Drone raid, loading in %d s" % ceili(g.drn.RELOAD - u.wt) if u.wt > 0 else "Drone raid, going to load" if u.ammo[0] <= 0 else "Drone raid, driving closer" if posts.has(u) and is_same(u.ord, posts[u]) and u.ord.done < 0 else "Drone raid, %d drones left" % u.ammo[0], "fight"]
func struck(px: Dictionary) -> void: if px.has("raid"): px.raid.hit += 1 # called by drones.gd

# ---------------- saved games ----------------
func pack(idx: Dictionary) -> Array: return [on, crew.map(func(u): return idx.get(u, -1)), pace, turn, targets.map(func(T): return [idx.get(T.e, -1) if T.e != null else -2, T.x, T.z, T.n, T.r, T.sent, T.hit])]
func unpack(L: Array, ents: Array) -> void:
	clear(); if L.size() < 5: return
	for q in L[4]: if q[0] != -1: targets.append({e = ents[q[0]] if q[0] >= 0 else null, x = q[1], z = q[2], n = q[3], w = "", r = q[4], sent = q[5], hit = q[6]})
	on = L[0]; pace = L[2]; turn = L[3] % maxi(1, targets.size()); for i in L[1]: if i >= 0: crew.append(ents[i])
