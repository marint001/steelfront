extends Node
# Automated check: godot --path godot -- --test[=core|transport|command|fog|hunt|battle|perf] [--shots=dir]
# Exit code 0 when everything passes. Parts are independent, so they can run at the same time.
var g; var shots := ""; var fails := 0
func ok(n: String, c: bool, info := "") -> void:
	print("PASS " if c else "FAIL ", n, "  ", info)
	if not c: fails += 1
func frames(n: int) -> void: for i in n: await get_tree().process_frame
func sim(sec: float) -> void: # fast-forward
	for i in int(sec / .05):
		g.step(.05)
		if i % 20 == 0: await get_tree().process_frame
func snap(n: String) -> void:
	if shots == "": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(shots + "/" + n + ".jpg", .85)
func mouse(p: Vector2, b: int, down: bool) -> void:
	var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = b as MouseButton; e.pressed = down; get_viewport().push_input(e, true)
func move(p: Vector2, rel: Vector2) -> void:
	var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.relative = rel; e.button_mask = MOUSE_BUTTON_MASK_LEFT; get_viewport().push_input(e, true)
func at(n: String) -> Dictionary: return g.spawn_points(0).filter(func(p): return p.n == n)[0]
func run(game) -> void:
	g = game; var part := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.substr(8)
		if a.begins_with("--test="): part = a.substr(7)
	await frames(60)
	if part in ["all", "core"]: await core()
	if part in ["all", "transport"]: await transport()
	if part in ["all", "command"]: await command()
	if part in ["all", "fog"]: await fog()
	if part in ["all", "hunt"]: await hunt()
	if part == "huntsim": await huntsim()
	if part in ["all", "battle"]: await battle()
	if part in ["all", "perf"]: await perf()
	if part == "attack": await attack()
	print("RESULT ", "FAIL %d" % fails if fails else "PASS"); get_tree().quit(1 if fails else 0)

func core() -> void:
	await snap("menu"); ok("menu fits", g.hud.menu.size.y <= g.hud.size.y, str(g.hud.menu.size)); ok("hud size", g.hud.size.x > 1000 and g.hud.size.y > 600, str(g.hud.size))
	var bad: Array = g.points.filter(func(p): return Map.height(p.x, p.z) < 1).map(func(p): return p.n)
	ok("layout", bad.is_empty(), str(bad)); ok("ports", g.near_st(0, "port", Vector3.ZERO).ship_pt != Vector3.INF and g.near_st(1, "port", Vector3.ZERO).ship_pt != Vector3.INF)
	g.hud.lic_box.show(); await frames(5); await snap("licences"); ok("licences fit", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.lic_box.get_rect()), str(g.hud.lic_box.get_rect())); g.hud.lic_box.hide()
	g.S.size = 32; g.hud.menu.hide(); g.start(); await frames(30); await snap("spawn")
	ok("deploy screen fits", g.hud.spawn_box.visible and Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect()))
	for ty in g.ORDER:
		g.spawn_sel = at("Aranyaprathet"); g.deploy(ty); await frames(40); var u: Ent = g.player
		ok("unit " + ty, u != null and u.alive and is_finite(u.pos.length()), u.d.n + "  %.1f m above ground" % (u.pos.y - Map.ghw(u.pos))); await snap("unit_" + ty)
		for i in u.w.size(): u.cool[i] = 0.0; g.fire(u, i, u.pos + Vector3(sin(u.yaw), 0, cos(u.yaw)) * 900, null)
		await frames(5); g.redeploy(); await frames(2)
	# must keep: triangle, text and beep while a missile tracks the player
	g.deploy("jet"); await frames(20); var e: Ent = g.make_unit("aa", 1, g.player.pos + g.player.fwd * 2600 - Vector3(0, 300, 0), 0); g.fire(e, 0, g.player.pos, g.player); await frames(20)
	ok("missile warning", g.projs.any(func(p): return p.tgt == g.player) and g.miss_w > 0); await snap("missile"); g.redeploy(); await frames(2)
	g.spawn_sel = at("Aranyaprathet"); g.deploy("mlrs"); await frames(20); g.fire(g.player, 0, g.player.pos + Vector3(4000, 0, 300), null); g.cycle_shot(); await frames(70); ok("shot camera", g.shot != null); await snap("shotcam")
	for i in 1500:
		if g.shot == null or g.shot.at != Vector3.INF: break
		await frames(1)
	await frames(35); await snap("impact"); ok("shot result", g.shot != null and g.shot.txt != "", g.shot.txt if g.shot else ""); g.redeploy()

func transport() -> void:
	g.S.size = 32; g.S.role = "fight"; g.hud.menu.hide(); g.start(); await frames(5); g.spawn_sel = at("Aranyaprathet")
	g.deploy("hmv"); await frames(10); var v: Ent = g.player; var c: Array = v.cargo.duplicate(); ok("squad on board", c.size() == 3, str(c.size()))
	var p0 := v.pos; v.pos += Vector3(120, 0, 0); g.step(.05); ok("passengers move along", c.all(func(u): return u.pos.distance_to(v.pos) < 3 and not u.node.visible))
	g.tr.player_board(); ok("unload", v.cargo.is_empty() and c.all(func(u): return u.in_v == null and u.pos.distance_to(v.pos) < 25)); await frames(20); await snap("transport_unload")
	g.tr.player_board(); ok("load again", v.cargo.size() >= 3, str(v.cargo.size())); v.pos = p0; g.redeploy(); await frames(2)
	# ride as a passenger, send the vehicle somewhere, get out
	g.spawn_sel = at("Aranyaprathet"); g.deploy("inf"); await frames(5); var t: Ent = g.make_unit("hmv", 0, g.player.pos + Vector3(8, 0, 0), 0); g.step(.05); g.tr.player_board(); ok("ride", g.player.in_v == t); await frames(20); await snap("transport_ride")
	g.aim = t.pos + Vector3(900, 0, 0); g.order_allies(); var d0: float = t.pos.distance_to(g.aim); var a: Vector3 = g.aim
	for i in 600: g.step(.05)
	ok("vehicle follows Q", g.player.in_v == t and t.pos.distance_to(a) < d0 - 150, "%d m -> %d m" % [d0, t.pos.distance_to(a)]); g.tr.player_board(); ok("get out", g.player.in_v == null)
	# airlift: a loaded helicopter 3 km from its goal lands and unloads
	var h: Ent = g.make_unit("uh60", 0, g.player.pos + Vector3(0, 60, 3000), 0); for i in 5: g.tr.board(g.make_unit("inf", 0, h.pos, 0), h)
	var q: Array = h.cargo.duplicate(); h.ord = g.tr.order_at(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz); g.pick_goal(h); await sim(110)
	ok("airlift", h.cargo.is_empty() and q.all(func(u): return u.in_v == null), "%d still on board, %d m from goal" % [h.cargo.size(), h.pos.distance_to(g.player.pos)])
	# losing the vehicle loses the passengers
	var b: Ent = g.make_unit("hmv", 0, g.player.pos + Vector3(30, 0, 30), 0); var s: Ent = g.make_unit("inf", 0, b.pos, 0); g.tr.board(s, b); g.kill(b, null); ok("passengers lost with vehicle", not s.alive)
	# repairs next to a base
	var hq: Ent = g.near_st(0, "hq", g.player.pos); var r: Ent = g.make_unit("tank", 0, hq.pos + Vector3(60, 0, 0), 0); r.hp = r.d.hp * .5; g.live.append(r); g.tr.repair(4); ok("repair", r.hp > r.d.hp * .55)

func command() -> void:
	g.S.size = 64; g.S.role = "command"; g.S.fb = "cn"; g.S.fr = "us"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); await frames(40); await snap("command")
	ok("commanding", g.state == "cmd" and g.player == null and C.visible); ok("panel fits", Rect2(Vector2.ZERO, C.size).encloses(C.panel.get_rect()) and not C.panel.get_rect().intersects(C.tmap.get_rect()), "%s in %s" % [C.panel.get_rect(), C.size])
	# strict: nobody moves without orders
	var own: Array = g.live.filter(func(u): return C.selectable(u) and u.dom == "ground" and u.cargo.is_empty()); var from := own.map(func(u): return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); await sim(25)
	var moved := func() -> int: return range(own.size()).filter(func(i): return own[i].alive and Vector2(own[i].pos.x + Map.ox, own[i].pos.z + Map.oz).distance_to(from[i]) > 60).size()
	ok("strict holds", moved.call() <= 1, "%d/%d moved" % [moved.call(), own.size()])
	# real mouse: select a tank with a box, order it with a right click on the ground
	var tank: Ent = own.filter(func(u): return u.type == "tank" and u.alive)[0]; C.look(tank.pos.x + Map.ox, tank.pos.z + Map.oz, 350); await frames(40); var s: Vector2 = g.hud.proj(tank.center())
	mouse(s - Vector2(18, 18), 1, true); await frames(1); move(s, Vector2(18, 18)); move(s + Vector2(18, 18), Vector2(18, 18)); await frames(1); await snap("command_box"); mouse(s + Vector2(18, 18), 1, false); await frames(1); ok("box select", C.sel.has(tank), "%d selected" % C.sel.size())
	C.sel = [tank]; var to: Vector2 = s + Vector2(0, -140); var w: Vector2 = C._ground(to); mouse(to, 2, true); mouse(to, 2, false); await frames(2)
	ok("right click order", not tank.ord.is_empty() and Vector2(tank.ord.x, tank.ord.z).distance_to(w) < 5, str(tank.ord.get("x", 0))); var pos := func() -> float: return Vector2(tank.pos.x + Map.ox, tank.pos.z + Map.oz).distance_to(w)
	var d0: float = pos.call(); await frames(10); await snap("command_order"); await sim(45); ok("order carried out", pos.call() < maxf(40, d0 * .4), "%d m -> %d m" % [d0, pos.call()])
	# select by clicking on the map
	C.vspan = 6000.0; C.vc = Vector2(tank.pos.x + Map.ox, tank.pos.z + Map.oz); C.sel = []; await frames(5); var mp: Vector2 = C.tmap.position + C.tmap.size / 2; mouse(mp, 1, true); mouse(mp, 1, false); await frames(2); ok("map select", C.sel.size() == 1)
	# attack order
	var foe: Ent = g.make_unit("tank", 1, tank.pos + Vector3(700, 0, 0), 0); foe.pos.y = Map.gh(foe.pos); foe.ord = g.tr.order_at(foe.pos.x + Map.ox, foe.pos.z + Map.oz); C.sel = [tank]; tank.hp = 1e6; C.order(Vector2(foe.pos.x + Map.ox, foe.pos.z + Map.oz), foe); await sim(75); ok("attack order", not foe.alive or foe.hp < foe.d.hp, "%d%% left" % (100 * foe.hp / foe.d.hp)); tank.hp = tank.d.hp
	# buy, take control, give back
	g.sup[0] = 60.0; C.reinf = false; var n: int = g.tr.team_count(0); C.buy("hmv"); ok("buy", g.tr.team_count(0) > n and g.sup[0] < 60 and C.sel.size() == 1, "supply %d" % g.sup[0])
	var u: Ent = C.sel[0]; C.possess(u); await frames(15); ok("take control", g.state == "play" and g.player == u); await snap("command_possess"); g.redeploy(); await frames(5); ok("give back", g.state == "cmd" and g.player == null and u.alive and not u.is_player)
	# strikes, and following them with the camera
	C.arm("v"); C._strike(Vector2(C.x + 30000, C.z)); await frames(5); ok("strike", g.abil.v > 0 and g.my_shots().size() > 0); g.cycle_shot(); await frames(40); ok("follow a strike", g.shot != null); await snap("command_shot"); g.shot = null
	# badly damaged units go home by themselves, except in strict
	C.set_auto(1); var hurt: Ent = g.make_unit("tank", 0, g.near_st(0, "hq", Vector3.ZERO).pos + Vector3(900, 0, 0), 0); hurt.pos.y = Map.gh(hurt.pos); hurt.hp = hurt.d.hp * .2; await sim(3); ok("retreat to repair", not hurt.ord.is_empty() and hurt.ord.ret)
	C.set_auto(2); own = own.filter(func(q): return q.alive); from = own.map(func(q): return Vector2(q.pos.x + Map.ox, q.pos.z + Map.oz)); await sim(40); ok("free moves", moved.call() > own.size() / 2.0, "%d/%d moved" % [moved.call(), own.size()])
	C.big = true; C.vspan = 200000.0; C._clamp_view(); C.pick_type("*"); await frames(40); await snap("command_map"); C.big = false

func battle() -> void:
	g.S.mode = "capture"
	g.S.size = 64; g.S.fb = "cn"; g.S.fr = "ru"; g.S.role = "command"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); var t0 := Time.get_ticks_msec(); var n := 0; var worst := 0; var tot := 0; var own: Array = g.points.map(func(p): return p.owner)
	var secs := 45; var caps := 0; var last := own.duplicate()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--secs="): secs = int(a.substr(7))
	while Time.get_ticks_msec() - t0 < secs * 1000:
		var a := Time.get_ticks_usec(); g.step(.05); a = Time.get_ticks_usec() - a; worst = maxi(worst, a); tot += a; n += 1
		if n % 40 == 0:
			await frames(1)
			for i in own.size(): if g.points[i].owner != last[i]: caps += 1; last[i] = g.points[i].owner
	var near: Array = g.points.map(func(p): var c: Vector3 = g.ppos(p); return [0, 1].map(func(t): return g.live.filter(func(e): return e.unit and e.dom == "ground" and e.team == t and e.pos.distance_to(c) < 3000).size()))
	print("captures ", caps, "  ground units within 3 km of each flag, blue/red: ", near)
	var nan: Array = g.ents.filter(func(x): return x.alive and not is_finite(x.pos.length())); var lost: Array = g.ents.filter(func(x): return x.alive and x.in_v != null and not x.in_v.cargo.has(x))
	ok("battle", nan.is_empty() and lost.is_empty() and g.state == "cmd", "%d sim s, %.2f ms/step, worst %d ms, units %d/%d, supply %s, tickets %s, shot down %s, flags changed %s" % [n * .05, tot / 1000.0 / n, worst / 1000, g.tr.team_count(0), g.tr.team_count(1), g.sup, g.tickets, g.intc, range(own.size()).filter(func(i): return g.points[i].owner != own[i]).map(func(i): return g.points[i].n)])

func perf() -> void:
	g.S.mode = "capture"
	g.S.size = 64; g.S.role = "fight"; g.hud.menu.hide()
	for role in ["fight", "command"]:
		g.S.role = role; g.start(); await frames(5)
		if role == "fight": g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank")
		await frames(120); var f: Array = []
		for i in 400: var a := Time.get_ticks_usec(); await frames(1); f.append((Time.get_ticks_usec() - a) / 1000.0)
		f.sort(); ok("frame time " + role, f[200] < 16.7, "median %.1f ms, p99 %.1f ms" % [f[200], f[396]]); await snap("perf_" + role)

func attack() -> void: # one tank against one parked tank 700 m away, at every flag Blue holds
	g.S.size = 32; g.S.role = "command"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); var hits := 0; var L := []
	for p in g.points.filter(func(q): return q.owner == 0):
		var c: Vector3 = g.ppos(p); var a: Ent = g.make_unit("tank", 0, c, 0); var b: Ent = g.make_unit("tank", 1, c + Vector3(700, 0, 0), 0); b.pos.y = Map.gh(b.pos); b.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); a.hp = 1e6; g.step(.05); C.sel = [a]; C.order(Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz), b); L.append([p.n, a, b])
	await sim(75)
	for q in L:
		var a: Ent = q[1]; var b: Ent = q[2]; if not b.alive or b.hp < b.d.hp: hits += 1
		print("%-16s enemy %3d%%  dist %5d  los %s  tgt %s  ground %.0f" % [q[0], 100 * b.hp / b.d.hp if b.alive else 0, a.pos.distance_to(b.pos), g.eye(a, b), "foe" if a.tgt == b else str(a.tgt.d.n if a.tgt else "none"), Map.gh(b.pos)])
	ok("attack orders", hits >= L.size() - 2, "%d/%d did damage" % [hits, L.size()])

func fog() -> void: # enemies stay hidden until one of Blue's own units sees them
	g.S.size = 32; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); await frames(20)
	var red: Array = g.live.filter(func(e): return e.unit and e.team == 1); var seen: int = red.filter(func(e): return g.spotted[0].get(e, 0.0) >= g.match_t).size(); ok("most enemies unseen", seen < red.size() * .7, "%d of %d seen" % [seen, red.size()])
	# a parked enemy tank far from everyone, camera right above it
	var s := Vector2.ZERO
	for i in 5000:
		s = Vector2(randf_range(-Map.hx, Map.hx), randf_range(-Map.hz, Map.hz))
		if g.hunt._ok(s, false) and not g.live.any(func(u): return u.team == 0 and Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(s) < 20000): break
	var e: Ent = g.make_unit("tank", 1, g.hunt._at(s), 0); e.ord = g.tr.order_at(s.x, s.y); e.extra = true; g.recon[0].t = 0.0; C.look(s.x, s.y, 300); await frames(150)
	var hidden: bool = g.spotted[0].get(e, 0.0) < g.match_t; ok("unseen enemy is not drawn", hidden and not e.node.visible and C._near_world(s, C.seen, 500) == null and g.fog.alpha(s.x, s.y) > .9); await snap("fog_hidden")
	# satellite pass over another place changes nothing, over this place it shows
	g.scan(0, s.x + 80000, s.y, 5); await frames(60); ok("recon is local", not e.node.visible)
	g.scan(0, s.x, s.y, 5); await frames(90); ok("recon reveals", e.node.visible and C._near_world(s, C.seen, 500) == e and g.fog.alpha(s.x, s.y) < .1); await snap("fog_recon")
	g.recon[0].t = 0.0; await sim(8); await frames(2); ok("hidden again, last position kept", not e.node.visible and g.fog.contacts.has(e))
	var h: Ent = g.make_unit("heli", 0, e.pos + Vector3(2500, 150, 0), 0); h.ord = g.tr.order_at(s.x + 2500, s.y); h.extra = true; h.hp = 1e6; await sim(4); await frames(2); ok("own unit reveals", e.node.visible or not e.alive); await snap("fog_seen"); C.vspan = 60000.0; C.vc = s; await frames(20); await snap("fog_map")

func hunt() -> void:
	g.S.size = 32; g.S.role = "fight"; g.S.mode = "hunt"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(40); var H = g.hunt; await snap("hunt_spawn")
	ok("launchers hidden", H.tels.size() == 4 and H.cities.size() == 6 and H.tels.all(func(L): return Map.gh(L.e.pos) > 1 and g.spotted[0].get(L.e, 0.0) < g.match_t), "%d launchers, %d cities" % [H.tels.size(), H.cities.size()])
	var gap := 1e9
	for a in H.tels: for b in H.tels: if a != b: gap = minf(gap, a.spot.distance_to(b.spot))
	ok("spread out", gap > 12000, "closest pair %s" % g.hud.km(gap)); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("heli"); await frames(10)
	# launch: erects, fires at a city, gives away an area that contains it, then drives off
	var L: Dictionary = H.tels[0]; var from: Vector2 = L.spot; g.live.append(L.e); g.player.hp = 1e6; g.player.pos = L.e.pos + Vector3(60, 25, -70); g.cam_yaw = atan2(-60, 70) + .3; g.player.yaw = g.cam_yaw; g.cam_pitch = -.2; L.guard.hp = 1; g.kill(L.guard, null); L.t = .1; g.state = "play"
	await frames(5); await sim(15); await frames(3); await snap("hunt_erect"); ok("erects", L.st == "erect" and L.e.erect > 1.2); await sim(4.2); await frames(2)
	var p: Array = g.projs.filter(func(q): return q.city != null); ok("launch", H.fired == 1 and p.size() == 1 and H.tracks.size() == 1); var T: Dictionary = H.tracks[0]; ok("area contains it", Vector2(T.x, T.z).distance_to(from) <= T.r, "%d m off, radius %d m" % [Vector2(T.x, T.z).distance_to(from), T.r]); await snap("hunt_launch")
	var c: Dictionary = p[0].city; var s0: int = H.eta(p[0]); var t0: float = g.match_t; var hp: float = c.hp
	while p[0].city != null and not p[0].gone and g.match_t - t0 < 500: await sim(1)
	ok("missile arrives or is stopped", H.landed + H.stopped == 1, "%s, promised %d s, took %d s" % ["hit %s, %d%% left" % [c.n, c.hp] if c.hp < hp else "stopped", s0, g.match_t - t0]); await sim(20); ok("drives to a new place", L.st in ["move", "hide"] and L.spot != from, "%d m away" % L.spot.distance_to(from)); await frames(3); await snap("hunt_play"); g.hud.big = true; await frames(5); await snap("hunt_map"); g.hud.big = false
	# a parked launcher is hard to see
	L = H.tels[1]; for u in g.live: if u.team == 0 and u.unit and not u.is_player and u.pos.distance_to(L.e.pos) < 30000: u.alive = false
	g.kill(L.guard, null); L.st = "hide"; L.t = 999.0; g.player.pos = L.e.pos + Vector3(0, 200, 3500); g.spotted[0].erase(L.e); g.recon[0].t = 0.0; await sim(5); var far: bool = g.spotted[0].get(L.e, 0.0) < g.match_t; g.player.pos = L.e.pos + Vector3(0, 250, 900); await sim(4); ok("camouflage", far and g.spotted[0].get(L.e, 0.0) >= g.match_t); await frames(2); await snap("hunt_found")
	for q in H.tels: g.kill(q.e, g.player)
	ok("win", g.state == "end" and H.left() == 0, g.hud.end_l.text.replace("\n", " / ")); await frames(5); await snap("hunt_won"); g.hud.end_box.hide()
	g.start(); await frames(3)
	for i in 3: H.cities[i].hp = 25.0; var q: Vector3 = Map.local(H.cities[i].x, H.cities[i].z); H.arrived({city = H.cities[i], pos = q})
	ok("lose with three cities", g.state == "end" and H.standing() == 3); g.hud.end_box.hide()

func huntsim() -> void: # what happens when the player does nothing: used to tune the pace
	g.S.size = 64; g.S.role = "command"; g.S.mode = "hunt"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); var H = g.hunt; var t0 := Time.get_ticks_msec(); var next := 300.0
	print("spots ", H.tels.map(func(L): return L.spot.round()))
	while Time.get_ticks_msec() - t0 < 100000 and g.state != "end":
		for i in 10: g.step(.1)
		if g.match_t > next: next += 300; print("%4d s  launchers %d  fired %d  stopped %d  landed %d  cities %s" % [g.match_t, H.left(), H.fired, H.stopped, H.landed, H.cities.map(func(c): return int(c.hp))])
		await frames(1)
	ok("hunt simulation", H.fired > 0 and H.landed + H.stopped > 0, "%s at %d s: launchers %d/%d, fired %d stopped %d landed %d, seconds later than promised %s" % [g.state, g.match_t, H.left(), H.total, H.fired, H.stopped, H.landed, H.late])
