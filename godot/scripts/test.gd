extends Node
# Automated check: godot --path godot -- --test[=core|yard|hulls|guide|grass|trees|escort|special|special2|rivers|maps|watch|loads|loads2|loads3|transport|command|fog|hunt|tech|old_us|old_cn|old_ru|drones|mixed|forts|air|cargo|cargo2|bases|repair|collide|settings|save|city|sandbox|battle|perf|gallery|look|modelperf|planeperf] [--shots=dir]
# Exit code 0 when everything passes. Parts are independent, so they can run at the same time.
var g; var shots := ""; var fails := 0; var big := 64
func ok(n: String, c: bool, info := "") -> void:
	print("PASS " if c else "FAIL ", n, "  ", info)
	if not c: fails += 1
func frames(n: int) -> void: for i in n: await get_tree().process_frame
func spot_(n: int) -> void: # who sees whom, n times, for units that were just made or moved
	g.big_t = 0.0; g._sort_big(0.0); for i in n: g._spot(.05)
var sim_h := .05 # seconds of one step; --step=.1 tries the longest step of fast forward
func sim(sec: float) -> void: # fast-forward
	for i in int(sec / sim_h):
		g.step(sim_h)
		if i % 20 == 0: await get_tree().process_frame
func snap(n: String) -> void:
	if shots == "" or DisplayServer.get_name() == "headless": return # no pictures without a window
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(shots + "/" + n + ".jpg", .85)
func mouse(p: Vector2, b: int, down: bool) -> void:
	var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = b as MouseButton; e.pressed = down; get_viewport().push_input(e, true)
func move(p: Vector2, rel: Vector2) -> void:
	var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.relative = rel; e.button_mask = MOUSE_BUTTON_MASK_LEFT; get_viewport().push_input(e, true)
func raised(u: Ent) -> void: # a rocket launcher with its tubes already up
	u.up_t = 5.0; u.up_el = g.art.FLAT; u.lay = g.art.want(u); u.lay_yaw = angle_difference(u.yaw, u.aim_yaw)
func at(n: String) -> Dictionary: return g.spawn_points(0).filter(func(p): return p.n == n)[0]
func run(game) -> void:
	g = game; var part := "all"; g.S.prog = false; g.save.enabled = false # full army unless a part asks for progression; never touch the real saves
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.substr(8)
		if a.begins_with("--test="): part = a.substr(7)
		if a.begins_with("--size="): big = int(a.substr(7))
	g.yard.quick = not part in ["yard", "battle", "perf", "airsim", "techsim", "collsim", "huntsim", "citysim"] # the other parts buy units to test something else
	g.opt.v.fast = not "--slow" in OS.get_cmdline_user_args() # --slow: without the remembered places and heights
	for a in OS.get_cmdline_user_args(): if a.begins_with("--step="): sim_h = float(a.substr(7))
	g.opt.v.few = not "--every" in OS.get_cmdline_user_args() # --every: far units calculated every step, to compare
	g.opt.v.cpp = not "--gdscript" in OS.get_cmdline_user_args(); Native.use(g.opt.v.cpp) # --gdscript: without the C++ library
	await frames(60)
	if part in ["all", "native"]: await native()
	if part in ["all", "tree"]: await tree()
	if part == "warm": await warm() # measures milliseconds, alone
	if part in ["all", "core"]: await core()
	if part in ["all", "wishes"]: await wishes()
	if part in ["all", "yard"]: await yard()
	if part in ["all", "hulls"]: await hulls()
	if part in ["all", "guide"]: await guide()
	if part in ["all", "support"]: await support()
	if part in ["all", "grass"]: await grass()
	if part in ["all", "trees"]: await trees()
	if part in ["all", "transport"]: await transport()
	if part in ["all", "board"]: await board()
	if part in ["all", "command"]: await command()
	if part in ["all", "command2"]: await command2()
	if part in ["all", "army"]: await army()
	if part in ["all", "fog"]: await fog()
	if part in ["all", "hunt"]: await hunt()
	if part in ["all", "tech"]: await tech()
	for f in ["us", "cn", "ru"]: if part in ["all", "old_" + f]: await old(f)
	if part in ["all", "drones"]: await drones()
	if part in ["all", "mixed"]: await mixed()
	if part in ["all", "save"]: await saving()
	if part == "huntsim": await huntsim()
	if part == "techsim": await techsim()
	if part == "collsim": await collsim()
	if part in ["all", "collide"]: await collide()
	if part == "dronesim": await dronesim()
	if part == "kamsim": await kamsim()
	if part in ["all", "battle"]: await battle()
	if part in ["all", "perf"]: await perf()
	if part == "airsim": await airsim()
	if part == "attack": await attack()
	if part == "look": await look()
	if part == "gallery": await gallery()
	if part in ["all", "rush"]: await rush()
	if part in ["all", "deck"]: await deck()
	if part in ["all", "approach"]: await approach()
	if part in ["all", "runway"]: await runway()
	if part == "panel": await panel() # measures milliseconds, alone
	if part in ["all", "bombs"]: await bombs()
	if part in ["all", "giant"]: await giant()
	if part in ["all", "slots"]: await slots()
	if part in ["all", "bases"]: await bases()
	if part in ["all", "far"]: await far()
	if part in ["all", "flights"]: await flights()
	if part in ["all", "strike"]: await strike()
	if part in ["all", "sets"]: await sets()
	if part in ["all", "fresh"]: await fresh()
	if part in ["all", "keys"]: await keys()
	if part in ["all", "riders"]: await riders()
	if part == "lateperf": await lateperf()
	if part == "stepperf": await stepperf()
	if part == "stutter": await stutter()
	if part in ["all", "fast"]: await fast()
	if part in ["all", "aam"]: await aam()
	if part in ["all", "yards"]: await yards()
	if part in ["all", "wrecks"]: await wrecks()
	if part in ["all", "repair"]: await repair()
	if part in ["all", "settings"]: await settings()
	if part in ["all", "missiles"]: await missiles()
	if part in ["all", "rockets"]: await rockets()
	if part in ["all", "airwar"]: await airwar()
	if part in ["all", "flight"]: await flight()
	if part in ["all", "pilot"]: await pilot()
	if part in ["all", "formation"]: await formation()
	if part in ["all", "ports"]: await ports()
	if part in ["all", "escort"]: await escort()
	if part in ["all", "special"]: await special()
	if part in ["all", "special2"]: await special2()
	if part in ["all", "navy"]: await navy()
	if part in ["all", "ways"]: await ways()
	if part in ["all", "navy2"]: await navy2()
	if part == "shipsim": await shipsim()
	if part in ["all", "shield"]: await shield()
	if part in ["all", "plan"]: await plan()
	if part in ["all", "travel"]: await travel()
	if part in ["all", "standoff"]: await standoff()
	if part in ["all", "raid"]: await raid()
	if part in ["all", "squad"]: await squad()
	if part in ["all", "weapons"]: await weapons()
	if part in ["all", "emcon"]: await emcon()
	if part in ["all", "convoy"]: await convoy()
	if part in ["all", "place"]: await place_()
	if part in ["all", "supply"]: await supply()
	if part in ["all", "city"]: await city()
	if part in ["all", "sandbox"]: await sandbox()
	if part == "citysim": await citysim()
	if part in ["all", "orders"]: await orders()
	if part == "calmsim": await calmsim()
	if part == "roster": await roster()
	if part in ["all", "rivers"]: await rivers()
	if part in ["all", "bridge"]: await bridge()
	if part in ["all", "roads"]: await roads()
	if part in ["all", "lite"]: await lite()
	if part in ["all", "unseen"]: await unseen()
	if part in ["all", "across"]: await across()
	if part in ["all", "maps"]: await maps()
	if part in ["all", "sea"]: await sea()
	if part in ["all", "arty"]: await arty()
	if part in ["all", "arms"]: await arms()
	if part in ["all", "watch"]: dishes(); await watch()
	if part in ["all", "loads"]: await loads()
	if part in ["all", "loads2"]: await loads2()
	if part in ["all", "loads3"]: await loads3()
	if part in ["all", "forts"]: await forts()
	if part in ["all", "posts"]: await posts()
	if part in ["all", "air"]: await air()
	if part in ["all", "cargo"]: await cargo()
	if part in ["all", "cargo2"]: await cargo2()
	if part in ["all", "cargo3"]: await cargo3()
	if part in ["all", "alarm"]: await alarm()
	if part in ["all", "temples"]: await temples()
	if part in ["all", "limits"]: await limits()
	if part in ["all", "glance"]: await glance()
	if part in ["all", "details"]: await details()
	if part in ["all", "news"]: await news()
	if part in ["all", "shapes"]: await shapes()
	if part in ["all", "losses"]: await losses()
	if part in ["all", "salvo"]: await salvo()
	if part in ["all", "cramshow"]: await cramshow()
	if part == "cramsim": await cramsim()
	if part in ["all", "drive"]: await drive_()
	if part in ["all", "spy"]: await spysim()
	if part == "crzsim": await crzsim()
	if part == "rocketsim": await rocketsim()
	if part in ["all", "volley"]: await volley()
	if part in ["all", "two"]: await two()
	if part in ["all", "again"]: await again()
	if part in ["all", "net"]: await net_()
	if part == "netguest": await netguest()
	if part == "modelperf": await modelperf()
	if part == "planeperf": await planeperf()
	print("RESULT ", "FAIL %d" % fails if fails else "PASS"); get_tree().quit(1 if fails else 0)

func core() -> void:
	await snap("menu"); ok("menu fits", g.hud.menu.get_combined_minimum_size().y <= g.hud.size.y, str(g.hud.menu.size)); ok("hud size", g.hud.size.x > 1000 and g.hud.size.y > 600, str(g.hud.size))
	var bad: Array = g.points.filter(func(p): return Map.height(p.x, p.z) < 1).map(func(p): return p.n)
	ok("layout", bad.is_empty(), str(bad)); ok("ports", g.near_st(0, "port", Vector3.ZERO).ship_pt != Vector3.INF and g.near_st(1, "port", Vector3.ZERO).ship_pt != Vector3.INF)
	g.hud.lic_box.show(); await frames(5); await snap("licences"); ok("licences fit", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.lic_box.get_rect()), str(g.hud.lic_box.get_rect())); g.hud.lic_box.hide()
	g.S.size = 32; g.hud.menu.hide(); g.start(); await frames(30); await snap("spawn")
	ok("deploy screen fits", g.hud.spawn_box.visible and Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect()))
	for ty in g.ORDER:
		g.spawn_sel = at("Aranyaprathet"); g.deploy(ty); await frames(40); var u: Ent = g.player
		ok("unit " + ty, u != null and u.alive and is_finite(u.pos.length()), u.d.n + "  %.1f m above ground" % (u.pos.y - Map.ghw(u.pos))); await snap("unit_" + ty)
		for i in u.w.size(): u.cool[i] = 0.0; raised(u); g.fire(u, i, u.pos + Vector3(sin(u.yaw), 0, cos(u.yaw)) * 900, null)
		await frames(5); g.redeploy(); await frames(2)
	# must keep: triangle, text and beep while a missile tracks the player
	g.deploy("jet"); g.ops.lift(g.player); await frames(20); var e: Ent = g.make_unit("aa", 1, g.player.pos + g.player.fwd * 2600 - Vector3(0, 300, 0), 0); e.pos = g.col.open(e.pos, 30, true); e.pos.y = Map.gh(e.pos); g.sync(e, 0); g.fire(e, 0, g.player.pos, g.player); g.projs[-1].duel = true; await frames(20) # no luck with jamming here
	ok("missile warning", g.projs.any(func(p): return p.tgt == g.player) and g.miss_w > 0); await snap("missile"); g.redeploy(); await frames(2)
	g.spawn_sel = at("Aranyaprathet"); g.deploy("mlrs"); await frames(20); raised(g.player); g.fire(g.player, 0, g.player.pos + Vector3(4000, 0, 300), null); g.cycle_shot(); await frames(70); ok("shot camera", g.shot != null); await snap("shotcam")
	var shot_t: float = g.match_t + 40
	while g.shot != null and g.shot.at == Vector3.INF and g.match_t < shot_t: await frames(1) # game time: a fast computer draws thousands of frames during the flight
	await frames(35); await snap("impact"); ok("shot result", g.shot != null and g.shot.txt != "", g.shot.txt if g.shot else ""); g.redeploy()

func board() -> void: # soldiers ordered into trucks, APCs and helicopters; speeds in the camera and on the unit pages. Cases 0 to 2 can run at the same time
	var K := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5)
	if K in [-1, 0]: await _board_order()
	if K in [-1, 1]: await _board_far()
	if K in [-1, 2]: await _board_speed()
func _board_place() -> Vector3: var P: Dictionary = at("Aranyaprathet"); quiet(); g.cmd.set_auto(0); g.cmd.reinf = false; g.cmd.look(P.x + 150, P.z, 400); g._origin(P.x + 150, P.z); return Vector3.ZERO
func _squad(c: Vector3, n: int) -> Array:
	var L := []; for i in n: L.append(placed("inf", c + Vector3(i * 4, 0, 0)))
	return L
func _until(f: Callable, most: float) -> float: # seconds until f is true
	var s := 0.0
	while s < most and not f.call(): await sim(1); s += 1
	return s
func _board_order() -> void: # near by, with a real order, and what the texts say
	var c := _board_place(); var C = g.cmd; var T = g.tr; await frames(3); var v := placed("hmv", c); var S := _squad(c + Vector3(50, 0, 40), 5); g.step(.05); C.sel = S.duplicate()
	ok("right click on the truck is an order to board", C._guard(func(q): return v if q.call(v) else null), g.hud.msg_s); ok("four seats, five soldiers", v.job.wait.size() == 4 and "no seat for 1" in g.hud.msg_s, g.hud.msg_s); ok("the list says so", C.doing(S[0])[0].begins_with("Going aboard") and C.doing(v)[0].begins_with("Picking up"), "%s / %s" % [C.doing(S[0])[0], C.doing(v)[0]])
	var s := await _until(func(): return v.cargo.size() == 4, 90); ok("they walk to it and get in", v.cargo.size() == 4, "%.0f s" % s); await sim(40); ok("and stay in until the next order", v.cargo.size() == 4 and C.doing(v)[0].begins_with("Loaded"), C.doing(v)[0])
	C.sel = [v]; C.order(Vector2(c.x + Map.ox + 700, c.z + Map.oz)); s = await _until(func(): return v.cargo.is_empty(), 180); var W: Array = S.filter(func(u): return u.in_v == null); ok("they get out where the truck was sent", v.cargo.is_empty() and v.pos.distance_to(c) > 450, "%.0f s, %.0f m driven" % [s, v.pos.distance_to(c)])
	# G: a full one, an empty one alone, soldiers alone
	var apc := placed("apc", c + Vector3(0, 0, -60)); apc.ord = {}; for i in 8: T.board(placed("inf", apc.pos), apc)
	g.step(.05); await sim(20); ok("a loaded APC without orders keeps its soldiers", apc.cargo.size() == 8, str(apc.cargo.size())); C.sel = [S.filter(func(u): return u.in_v == null)[0]]; C._guard(func(q): return apc if q.call(apc) else null); ok("a full one says so", "no free seat" in g.hud.msg_s, g.hud.msg_s)
	C.sel = [apc]; C._refresh(); ok("the button says Unload", C.bt.unl.text.ends_with("Unload"), C.bt.unl.text); C.load_or_unload(); ok("G lets them out", apc.cargo.is_empty()); C._refresh(); ok("then it says Load", C.bt.unl.text.ends_with("Load"), C.bt.unl.text)
	C.load_or_unload(); s = await _until(func(): return apc.cargo.size() == 8, 90); ok("G on an empty one picks up the nearest", apc.cargo.size() == 8, "%d in %.0f s" % [apc.cargo.size(), s]); C.unload()
	var three := _squad(apc.pos + Vector3(30, 0, 30), 3); g.step(.05); C.sel = three.duplicate(); C.load_or_unload(); s = await _until(func(): return three.all(func(u): return u.in_v != null), 90); ok("G on soldiers finds a transport", three.all(func(u): return u.in_v != null), "%.0f s, %s" % [s, g.hud.msg_s])
	# another order ends it, a lost truck too
	for u in g.live: if u.unit: T.unload_all(u)
	g.step(.05); var v2 := placed("hmv", c + Vector3(-300, 0, 0)); var two := _squad(c + Vector3(-300, 0, 90), 2); g.step(.05); T.call_up(two, [v2]); C.sel = [v2]; C.order(Vector2(c.x + Map.ox - 300, c.z + Map.oz - 600)); await sim(1); ok("another order for the truck ends it", v2.job.is_empty() and two.all(func(u): return u.ord.is_empty()))
	T.call_up(two, [v2]); g.kill(v2, null); await sim(1); ok("so does losing the truck", two.all(func(u): return u.ord.is_empty()))
	# saving with soldiers on board
	var v3 := placed("hmv", c + Vector3(0, 0, 200)); var one := _squad(c + Vector3(0, 0, 215), 1); g.step(.05); T.call_up(one, [v3]); await _until(func(): return v3.cargo.size() == 1, 40); var pk: Dictionary = g.save.pack(); ok("a loaded truck is saved as one that waits", v3.cargo.size() == 1 and pk.ents.any(func(q): return q is Dictionary and q.get("ty") == "hmv" and q.ord.get("full", false)))
	# as the driver
	g.S.role = "fight"; g.start(); quiet(); await frames(3); g.spawn_sel = at("Aranyaprathet"); g.deploy("apc"); await frames(5); var me: Ent = g.player; T.unload_all(me); g.step(.05); for u in g.live.duplicate(): if u.unit and u.kin == "inf": u.alive = false; u.node.queue_free()
	var mates := _squad(me.pos + Vector3(20, 0, 160), 3); g.step(.05); T.player_board(); ok("as the driver, G calls soldiers from further away", me.job.has("seat") and "coming" in g.hud.msg_s, g.hud.msg_s); s = await _until(func(): return me.cargo.size() == 3, 90); ok("and they get in", me.cargo.size() == 3, "%.0f s" % s); T.player_board(); ok("G lets them out again", me.cargo.is_empty() and mates.all(func(u): return u.in_v == null))
func _board_far() -> void: # the truck and the helicopter go and get them
	var c := _board_place(); var T = g.tr; await frames(3); var v := placed("apc", c + Vector3(1500, 0, 0)); var S := _squad(c, 4) + _squad(c + Vector3(-400, 0, 200), 2); g.step(.05); var p0: Array = S.map(func(u): return u.pos); T.call_up(S, [v]); await sim(4); ok("soldiers wait for a truck far away", range(6).all(func(i): return S[i].pos.distance_to(p0[i]) < 15), str(range(6).map(func(i): return roundi(S[i].pos.distance_to(p0[i])))))
	var s := await _until(func(): return v.cargo.size() == 6, 600); ok("the truck fetches both groups", v.cargo.size() == 6, "%d in %.0f s, %.0f m from the last" % [v.cargo.size(), s, v.pos.distance_to(c)])
	var h: Ent = g.make_unit("uh60", 0, c + Vector3(2500, 60, 800), 0.0); var H := _squad(c + Vector3(30, 0, 60), 5); g.step(.05); g.cmd.sel = H.duplicate(); g.cmd.aboard(H, [h]); s = await _until(func(): return h.cargo.size() == 5, 300); ok("a helicopter lands and takes them", h.cargo.size() == 5, "%d in %.0f s, %.0f m up" % [h.cargo.size(), s, h.pos.y - Map.ghw(h.pos)])
	await sim(40); ok("it waits with them in the air", h.cargo.size() == 5 and h.pos.y - Map.ghw(h.pos) > 20, "%.0f m up" % (h.pos.y - Map.ghw(h.pos))); g.cmd.sel = [h]; g.cmd.order(Vector2(c.x + Map.ox - 1500, c.z + Map.oz)); s = await _until(func(): return h.cargo.is_empty(), 300); ok("and lets them out where it was sent", h.cargo.is_empty() and Vector2(H[0].pos.x - c.x + 1500, H[0].pos.z - c.z).length() < 250, "%.0f s" % s)
func _board_speed() -> void:
	var c := _board_place(); var C = g.cmd; var v := placed("hmv", c); g.step(.05); C.sel = [v]; C.follow(); C.order(Vector2(c.x + Map.ox + 4000, c.z + Map.oz)); await sim(12); await frames(6); C._refresh(); ok("the panel shows the speed", " km/h" in C.l_sub.text and g.hud.kmh(v) > 20, C.l_sub.text); await snap("board_follow"); C.unfollow()
	var A = g.hud.army; var U: Dictionary = g.FAC.us.def; ok("speeds", A.speed(U.hmv)[0] == "97 / 122 km/h" and A.speed(U.inf)[0] == "23 km/h" and A.speed(U.jet)[0] == "1700 km/h", "%s %s %s" % [A.speed(U.hmv), A.speed(U.inf), A.speed(U.jet)]); ok("every unit has one", g.ALL.all(func(k): return g.FACS.all(func(f): return not g.FAC[f].def.has(k) or A.speed(g.FAC[f].def[k])[0] != "")))
	A.toggle("new"); await frames(3)
	for k in ["hmv", "lfgt"]: A.pick = k; A.t = 0.0; await frames(30); ok("deploy page: " + k, A.tip.text.contains("km/h") and Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_global_rect()), "%s %s" % [A.tip.text, A.box.get_global_rect()]); await snap("board_deploy_" + k)
	A.close(); var S := _squad(c + Vector3(30, 0, 60), 2); g.step(.05); C.sel = S; A.toggle("units"); await frames(3); A.vc = Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz); A.span = 8000.0; var q: Array = A.aimed(Vector2(A.MAP, A.MAP) / 2); ok("a click on a truck in the list's map", q.size() > 3 and q[3] == v, str(q[2])); A._send(Vector2(A.MAP, A.MAP) / 2); ok("orders them in", v.job.has("seat"), A.said); A.close()
	g.S.prog = true; g.start(); await frames(5); g.hud.toggle_tech(); await frames(20); ok("research page", "km/h" in g.hud.treev.lab.tank2[2].text and "Speed:" in g.hud.tb.tank2.tooltip_text and not "km/h" in g.hud.treev.lab.x[2].text, g.hud.treev.lab.tank2[2].text); ok("fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_global_rect())); await snap("board_research"); g.hud.toggle_tech()
	g.S.prog = false; g.S.role = "fight"; g.start(); await frames(20); ok("respawn page", g.hud.unit_grid.get_children().filter(func(b): return b is Button).size() == g.ORDER.size() and g.hud.unit_grid.get_children().all(func(b): return not b is Button or "km/h" in b.text), g.hud.unit_grid.get_child(1).text.replace("\n", " / ")); await snap("board_spawn")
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
	await heli_drop()
func heli_drop() -> void: # the player flies a transport helicopter, or rides in one: G in the air drops by parachute
	g.start(); await frames(5); quiet(); g.spawn_sel = at("Aranyaprathet"); g.deploy("uh60"); await frames(5); var v: Ent = g.player; var H = g.haul; g.set_process(false)
	for i in 5 - v.cargo.size(): g.tr.board(g.make_unit("inf", 0, v.pos, 0.0), v)
	var c: Array = v.cargo.duplicate(); var p := v.pos; var stay := func(h: float) -> void: v.pos = Vector3(p.x, Map.ghw(p) + h, p.z); v.vel = Vector3.ZERO
	var fly := func(h: float, sec: float) -> void:
		for i in int(sec / .05): stay.call(h); g.step(.05)
	stay.call(15.0); g.tr.player_board(); ok("G at 15 m says what to do", v.cargo.size() == c.size() and "climb to 30 m" in g.hud.msg_s, g.hud.msg_s)
	stay.call(3400.0); g.tr.player_board(); ok("too high", v.job.is_empty() and "below 3000 m" in g.hud.msg_s, g.hud.msg_s)
	stay.call(90.0); ok("the HUD says what G does", "{G} drops by parachute" in H.line(v), H.line(v)); g.hud.show(); g.cam_yaw = v.yaw; g.hud.queue_redraw(); await frames(5); await snap("heli_drop_hint")
	g.tr.player_board(); fly.call(90.0, .9); var left := v.cargo.size(); g.tr.player_board(); fly.call(90.0, 2.0); ok("G again stops it", left < c.size() and left > 0 and v.cargo.size() == left and v.job.is_empty(), "%d of %d left" % [left, c.size()])
	g.tr.player_board(); fly.call(90.0, 1.5); await frames(3); await snap("heli_drop"); fly.call(90.0, 4.0); ok("G drops the rest", v.cargo.is_empty() and v.job.is_empty() and H.line(v) == "", g.hud.msg_s)
	fly.call(90.0, 30.0); ok("all land alive", c.all(func(u): return u.alive and u.in_v == null and u.fall.is_empty()), str(c.map(func(u): return [u.alive, u.fall.is_empty()])))
	ok("next to each other, not on one spot", c[0].pos.distance_to(c[1].pos) > .5 and c.all(func(u): return Vector2(u.pos.x - v.pos.x, u.pos.z - v.pos.z).length() < 300))
	for i in 3: g.tr.board(g.make_unit("inf", 0, v.pos, 0.0), v)
	stay.call(40.0); g.tr.player_board(); fly.call(40.0, .3); fly.call(5.0, 1.0); ok("landing during the drop lets the rest out", v.cargo.is_empty() and v.job.is_empty(), g.hud.msg_s)
	# over the sea nobody jumps
	var s := Vector2.INF
	for k in 400:
		var w := Vector2(-Map.hx * .9 + k * Map.hx * 1.8 / 400, Map.hs * .8)
		if Map.height(w.x, w.y) < -2: s = w; break
	if s != Vector2.INF:
		g.tr.board(g.make_unit("inf", 0, v.pos, 0.0), v); g._origin(s.x, s.y); p = Map.local(s.x, s.y); stay.call(90.0); g.tr.player_board(); ok("not over water", v.cargo.size() == 1 and v.job.is_empty() and "Water" in g.hud.msg_s, g.hud.msg_s)
	else: ok("found the sea", false)
	# as a passenger
	g.redeploy(); await frames(2); g.spawn_sel = at("Aranyaprathet"); g.deploy("inf"); await frames(5); var m: Ent = g.player; var b: Ent = g.make_unit("uh60", 0, m.pos + Vector3(0, 80, 0), 0.0); g.tr.board(m, b); b.pos.y = Map.ghw(b.pos) + 80
	ok("the passenger reads it too", "jumps" in H.line(m), H.line(m)); g.tr.player_board(); ok("and jumps", m.in_v == null and not m.fall.is_empty(), g.hud.msg_s); b.alive = false; b.node.queue_free(); for i in 600: g.step(.05)
	ok("and lands", m.alive and m.fall.is_empty()); g.set_process(true)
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
	C.set_auto(1); var hurt: Ent = g.make_unit("tank", 0, g.near_st(0, "hq", Vector3.ZERO).pos + Vector3(900, 0, 0), 0); hurt.pos.y = Map.gh(hurt.pos); hurt.hp = hurt.d.hp * .2; await sim(3); ok("retreat to repair", not hurt.ord.is_empty() and hurt.ord.ret, "alive %s, health %.0f of %.0f, order %s, in %s, auto %d, state %s, no way home %s" % [hurt.alive, hurt.hp, hurt.d.hp, hurt.ord, hurt.in_v, g.autonomy(0), g.state, hurt.no_ret])
	C.set_auto(2); own = own.filter(func(q): return q.alive); from = own.map(func(q): return Vector2(q.pos.x + Map.ox, q.pos.z + Map.oz)); await sim(40); ok("free moves", moved.call() > own.size() / 2.0, "%d/%d moved" % [moved.call(), own.size()])
	C.big = true; C.vspan = 200000.0; C._clamp_view(); C.pick_type("*"); await frames(40); await snap("command_map"); C.big = false

func command2() -> void: # the camera behind a unit, strikes with two clicks, off-road driving, the How to play window
	var H = g.hud.howto; await tap(KEY_F1); ok("F1 opens the help in the menu", H.box.visible and get_tree().paused); await tap(KEY_ESCAPE); ok("Esc closes it", not H.box.visible and not get_tree().paused)
	g.opt.v.tip = true; g.S.size = 64; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); await frames(40); await snap("command2_tip")
	ok("hint for a new commander", C.tip != null and C.tip.visible and not g.opt.v.tip and not C.tip.get_rect().intersects(C.panel.get_rect()), str(C.tip.get_rect())); C.enter(true); ok("shown only once", C.tip == null)
	ok("panel fits", Rect2(Vector2.ZERO, C.size).encloses(C.panel.get_rect()) and not C.panel.get_rect().intersects(C.tmap.get_rect()), "%s in %s" % [C.panel.get_rect(), C.size])
	var clip: Array = C.bt.keys().filter(func(q): var b: Button = C.bt[q]; return b.visible and b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x > b.size.x - 7); ok("every button shows its whole text", clip.is_empty(), str(clip.map(func(q): return C.bt[q].text)))
	# the window
	for f in g.FACS: var R: Array = H.rows(f); ok("every defence is in the list, %s" % f, R.size() >= Map.meta.FORT.size() + 6 and R.all(func(r): return r.size() == H.HEAD.size() and r[1] != "") and R.any(func(r): return r[0] == g.FAC[f].sdef.sam.n and r[2] == g.hud.km(g.W[g.FAC[f].sdef.sam.w[0]].rng)), "%d rows" % R.size())
	ok("repair times are those of the engineers", Map.meta.DEFS.us.all(func(d): var e: Ent = Ent.new(); e.type = d.ty; return absf(g.rep.full(e) - d.fix) < .1)); ok("limits too", Map.meta.DEFS.us.all(func(d): return d.own or not g.fort.items()[d.ty].has("cap") or d.base == g.fort.items()[d.ty].cap[0]))
	for n in H.PAGES: H.open(n); await frames(4); await snap("howto_" + n.left(5).strip_edges()); ok("page fits: " + n, Rect2(Vector2.ZERO, g.hud.size).encloses(H.box.get_rect()) and not H.box.get_child(0).get_child(2).get_children().any(func(l): return l is RichTextLabel and l.text.contains("{")), "%v" % H.box.size)
	var t0: float = g.match_t; await frames(10); ok("the battle stands still", is_equal_approx(t0, g.match_t)); await tap(KEY_M); ok("the game gets no keys", H.box.visible and not C.big); await tap(KEY_F1); ok("F1 closes it", not H.box.visible and not get_tree().paused and g.state == "cmd")
	# type buttons
	quiet(); C.reinf = false; var P: Dictionary = at("Aranyaprathet"); var c := Map.local(P.x, P.z); var tank := placed("tank", c + Vector3(80, 0, 0)); var far_ := placed("tank", c + Vector3(30000, 0, 0)); g.step(.05)
	C.vc = Vector2(P.x, P.z); C.vspan = 8000.0; C.pick_type("tank"); ok("type button: only inside the map", C.sel == [tank]); C.vspan = 90000.0; C.pick_type("tank"); ok("type button: zoomed out", C.sel.size() == 2 and C.sel.has(far_)); C._refresh(); ok("type button says the name", C.bt.ttank.text == "Tanks 2" and not C.bt.tship.visible, C.bt.ttank.tooltip_text)
	# the camera behind a unit
	C.look(P.x, P.z, 900); C.sel = [tank]; await tap(KEY_C); await frames(20)
	var near := func(u: Ent) -> float: return g.cam.position.distance_to(u.center())
	ok("C follows", C.fol == tank and near.call(tank) < 40, "%.0f m" % near.call(tank)); await snap("command2_follow")
	var y0: float = C.yaw; var m: Vector2 = C.size / 2 + Vector2(0, 160); mouse(m, 3, true); move(m + Vector2(200, 0), Vector2(200, 0)); mouse(m + Vector2(200, 0), 3, false); await frames(3); ok("middle drag turns around it", absf(angle_difference(y0, C.yaw)) > .5); var r0: float = near.call(tank); for i in 4: mouse(m, 5, true); mouse(m, 5, false)
	await frames(3); ok("wheel zooms", near.call(tank) > r0 * 1.4); var to: Vector2 = Vector2.INF
	for q in [Vector2(0, -60), Vector2(200, 0), Vector2(-200, 0), Vector2(0, 100), Vector2(0, 200)]: if to == Vector2.INF and C._ground(C.size / 2 + q) != Vector2.INF: to = C.size / 2 + q
	mouse(to, 2, true); mouse(to, 2, false); await frames(2); ok("right click still gives orders", tank.ord.done < 0 and C.fol == tank)
	C.order(Vector2(P.x + 2500, P.z)); C.speed = 4; await frames(40); await sim(20); await frames(4); ok("stays with it while it drives", near.call(tank) < 90 and C.fol == tank, "%.0f m, driven %.0f m" % [near.call(tank), tank.pos.distance_to(Map.local(P.x + 80, P.z))]); C.speed = 1
	g.still = true; await frames(5); var p0: Vector3 = g.cam.position; await frames(10); ok("pause", g.cam.position.distance_to(p0) < 1.0); g.still = false
	var jet: Ent = g.make_unit("jet", 0, tank.pos + Vector3(0, 900, 0), 1.0); jet.op = {}; jet.gnd = false; jet.vel = jet.fwd * 200; g.step(.05); C.add_sel([jet], false); ok("another selected unit is followed", C.fol == jet); await frames(10); await snap("command2_jet"); jet.pos += Vector3(9000, 0, 0); await frames(5); ok("the origin moves along", near.call(jet) < 120 and Vector2(jet.pos.x, jet.pos.z).length() < 4500, "%.0f m" % near.call(jet))
	await tap(KEY_W); await frames(3); ok("WASD leaves it", C.fol == null and is_equal_approx(C.d, 900.0), str(C.d))
	var s := placed("inf", Map.local(P.x, P.z)); var v := placed("hmv", Map.local(P.x + 12, P.z)); g.step(.05); C.sel = [s]; C.follow(); await frames(5); await snap("command2_soldier"); g.tr.board(s, v); v.ord = g.tr.order_at(P.x + 9000, P.z); g.pick_goal(v); await frames(5); ok("follows the transport", s.in_v == v and C.fol == s and near.call(v) < 40, "%.0f m" % near.call(v))
	p0 = g.cam.position + Vector3(Map.ox, 0, Map.oz); g.kill(v, null) ; await frames(20); ok("stays there when it is lost", C.fol == null and (g.cam.position + Vector3(Map.ox, 0, Map.oz)).distance_to(p0) < 40, "%.0f m" % (g.cam.position + Vector3(Map.ox, 0, Map.oz)).distance_to(p0))
	C.sel = [far_]; C.follow(); await frames(5); C.vc = Vector2(C.x, C.z); var mp: Vector2 = C.tmap.position + C.tmap.size / 2 + Vector2(90, 90); mouse(mp, 1, true); mouse(mp, 1, false); await frames(3); ok("a click on the map leaves it", C.fol == null)
	jet.alive = false; jet.node.queue_free(); await _fires(C, P); await _offroad(C, P)
func _fires(C, P: Dictionary) -> void: # artillery and air strike
	var L := Vector2(P.x, P.z); C.look(L.x, L.y, 900); await frames(5); var gun := placed("spg", Map.local(L.x - 40, L.y)); var mr := placed("mlrs", Map.local(L.x + 40, L.y + 30)); g.step(.05); var was: Dictionary = gun.ord
	var hid: Ent = g.make_unit("tank", 1, Map.local(L.x + 5000, L.y - 3000), 0); hid.pos.y = Map.gh(hid.pos); hid.ord = g.tr.order_at(hid.pos.x + Map.ox, hid.pos.z + Map.oz); hid.extra = true; hid.w = []; # extra: its own side does not send it away
	g.spotted[0].erase(hid)
	C.sel = []; C.call_fire("art"); C.vc = L; C.vspan = 30000.0; C._clamp_view(); await frames(3)
	var on_map := func(w: Vector2) -> Vector2: return C.tmap.position + C.tmap.size / 2 + (w - C.vc) * C.tmap.size.x / C.vspan
	var mp: Vector2 = on_map.call(L + Vector2(5000, -3000)); C.mouse_at = mp; await frames(20); await get_tree().create_timer(.4, true, false, true).timeout; await frames(3); await snap("command2_aim")
	ok("hint says what the mouse does", C.hint().contains("left click") and C.q_s == "2 of 2 in range", C.hint() + " / " + C.q_s); mouse(mp, 2, true); mouse(mp, 2, false); await frames(2); ok("right click cancels", C.armed == "" and is_same(gun.ord, was))
	C.call_fire("art"); mouse(mp, 1, true); mouse(mp, 1, false); await frames(2); ok("fire at a place", g.mis.jobs.size() == 2 and not g.hud.msg_s.contains(hid.d.n), g.hud.msg_s); var n := 0; var hit := 1e9; var goal := Map.local(L.x + 5000, L.y - 3000)
	for i in 1300:
		g.step(.05); n = maxi(n, g.my_shots().size())
		for p in g.projs: if p.team == 0: hit = minf(hit, p.pos.distance_to(goal))
		if i == 260: C.mouse_at = Vector2.INF; await frames(2); await snap("command2_salvo")
	ok("shells fly and land there", n >= 4 and hit < 150, "%d in the air, %.0f m from the place" % [n, hit]); ok("then they go back to their orders", g.mis.jobs.is_empty() and is_same(gun.ord, was) and gun.pos.distance_to(Map.local(L.x - 40, L.y, gun.pos.y)) < 30, "%.0f m moved" % gun.pos.distance_to(Map.local(L.x - 40, L.y, gun.pos.y)))
	C.sel = [gun]; ok("only the selected, out of range", g.mis.artillery(L + Vector2(30000, 0), null, C.sel) == 0 and g.hud.msg_s.contains("None in range") and g.hud.msg_s.contains("km"), g.hud.msg_s)
	C.sel = [C.g.live.filter(func(e): return e.type == "tank" and e.team == 0)[0]]; ok("tanks fire when they are selected", g.mis.artillery(Vector2(C.sel[0].pos.x + Map.ox + 3000, C.sel[0].pos.z + Map.oz), null, C.sel) == 1, g.hud.msg_s); g.mis.over(C.sel[0])
	var hp0: float = hid.hp; g.spotted[0][hid] = g.match_t + 999; for u in [gun, mr]: u.rel.fill(0.0); u.cool.fill(0.0); for i in u.w.size(): u.ammo[i] = int(u.w[i].mag)
	C.sel = []; C.armed = "art"; C._strike(Vector2(hid.pos.x + Map.ox, hid.pos.z + Map.oz), hid); ok("fire at an enemy", g.hud.msg_s.contains(hid.d.n), g.hud.msg_s); g.mis.jobs[gun].t = 100.0; var o: Dictionary = g.save.pack(); ok("a saved game keeps the order before", o.ents.any(func(q): return q is Dictionary and q.get("ty", "") == "spg" and is_equal_approx(q.ord.x, was.x)))
	for i in 1400: g.spotted[0][hid] = g.match_t + 9; g.step(.05); if not hid.alive: break
	ok("the enemy is hit", not hid.alive or hid.hp < hp0, "%d%% left" % (100 * maxf(0, hid.hp) / hp0))
	var h1: Ent = g.make_unit("heli", 0, Map.local(L.x + 200, L.y, Map.height(L.x, L.y) + 150), 0); h1.goal = h1.pos; g.step(.05); var b: Ent = g.make_unit("tank", 1, Map.local(L.x + 4000, L.y), 0); b.pos.y = Map.gh(b.pos); b.w = []; b.extra = true; b.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); g.step(.05); g.spotted[0].erase(b)
	C.armed = "air"; C._strike(L + Vector2(4000, 50)); ok("air strike at a place", h1.ord.get("tgt", b) == null and not g.hud.msg_s.contains(b.d.n), g.hud.msg_s); h1.ord = {}; g.sup_.clear(); g.spotted[0][b] = g.match_t + 999; C.armed = "air"; C._strike(L + Vector2(4000, 50), b); ok("air strike at an enemy", h1.ord.tgt == b, g.hud.msg_s)
	for i in 1800: g.spotted[0][b] = g.match_t + 9; g.step(.05); if not b.alive: break
	ok("the aircraft attack", b.hp < b.d.hp or not b.alive, "%d%% left" % (100 * maxf(0, b.hp) / b.d.hp)); C.sel = [gun]; C.armed = "air"; h1.alive = false; h1.node.queue_free(); g.step(.05); C._strike(L); ok("nobody free is said", g.hud.msg_s.contains("No free aircraft"), g.hud.msg_s)
func _offroad(C, P: Dictionary) -> void: # the same order by road and straight
	var A := placed("tank", Map.local(P.x + 60, P.z - 60)); var B := placed("tank", Map.local(P.x + 60, P.z + 60)); g.step(.05); C.sel = [B]; C.offroad(); C._refresh(); ok("button and text", B.off and C.bt.off.button_pressed and C.l_sub.text.contains("off-road"), C.l_sub.text)
	var w := Vector2.INF
	for i in 16: var q := Vector2(P.x, P.z) + Vector2.from_angle(i * TAU / 16) * 6000; if w == Vector2.INF and Map.height(q.x, q.y) > .6 and Map.cell(q.x, q.y) & 16 != 0 and not Map.route(P.x, P.z, q.x, q.y).is_empty(): w = q
	C.sel = [A]; C.order(w); C.sel = [B]; C.order(w)
	var far := func(u: Ent) -> float: return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(w)
	var d0: float = far.call(B); g.step(.05); ok("one takes the road, one goes straight", not A.path.is_empty() and B.path.is_empty() and B.routed, "%d points, %d points" % [A.path.size() / 2, B.path.size() / 2])
	await sim(60); ok("it gets closer", far.call(B) < d0 - 300, "%.0f m -> %.0f m" % [d0, far.call(B)]); C.sel = [A]; C.offroad(); g.step(.05); ok("a moving unit turns at once", A.path.is_empty() and A.off); C.offroad(); g.step(.05); ok("and back", not A.path.is_empty())
	ok("saved", g.save.pack().ents.any(func(q): return q is Dictionary and q.get("off", false)))
	C.sel = [B]; C.possess(B); g.guide.put(w.x, w.y); await frames(3); ok("autopilot: straight", B.off and g.guide.path.is_empty()); await tap(KEY_K); await tap(KEY_I); await frames(3); ok("I takes the road", not B.off and g.guide.on and not B.path.is_empty() and g.guide.line().contains("by road"), g.guide.line()); await snap("command2_auto"); await tap(KEY_I); ok("I goes straight", B.off and g.guide.on and B.path.is_empty(), g.guide.line()); g.redeploy()
	g.hud.toggle_pause(); await frames(3); await snap("command2_pause"); g.hud.toggle_pause()

func placed(ty: String, p: Vector3) -> Ent: # like post, for a unit of the commander
	var u := post(ty, 0, p); u.extra = false; u.ord.done = g.match_t; return u

func battle() -> void:
	g.S.mode = "capture"
	g.S.size = big; g.S.fb = "cn"; g.S.fr = "ru"; g.S.role = "command"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); var t0 := Time.get_ticks_msec(); var n := 0; var worst := 0; var tot := 0; var own: Array = g.points.map(func(p): return p.owner)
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
	if "--nodrones" in OS.get_cmdline_user_args(): # to see what the drone units cost
		for k in ["fpv", "jam", "dradar", "kam", "uav", "uavl", "awacs", "cv"]: Map.meta.MIX.erase(k); g.ALL.erase(k)
	g.S.mode = "capture"; Models.simple = "--simple" in OS.get_cmdline_user_args() # the old models, to compare
	for q in OS.get_cmdline_user_args(): if q.begins_with("--quality="): g.opt.v.merge(g.opt.PRESETS[q.substr(10)], true); g.opt.v.vsync = false; g.opt.apply() # low, medium, high or ultra, without waiting for the screen
	g.S.size = big; g.S.role = "fight"; g.hud.menu.hide()
	for role in ["fight", "command"]:
		g.S.role = role; g.start(); await frames(5)
		if role == "fight": g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank")
		var vr := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vr, true); await frames(120); var f: Array = []; var gpu := 0.0
		for i in 400: var a := Time.get_ticks_usec(); await frames(1); f.append((Time.get_ticks_usec() - a) / 1000.0); gpu += RenderingServer.viewport_get_measured_render_time_gpu(vr) / 400
		f.sort(); ok("frame time " + role, f[200] < 16.7, "median %.1f ms, p99 %.1f ms, graphics card %.2f ms" % [f[200], f[396], gpu]); await snap("perf_" + role)

func stage() -> void: g.hud.get_parent().visible = false; g.set_process(false); g.world.tmat.set_shader_parameter("fog_on", 0.0)
func ground() -> void: # terrain, roads and trees around the camera, which nobody moves while the game stands still
	for i in 150: g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 22000.0); await frames(1)
func look() -> void: # one unit from all sides, the simple model next to the detailed one: --unit= --fac=
	var ty := "tank"; var f := "us"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--unit="): ty = a.substr(7)
		if a.begins_with("--fac="): f = a.substr(6)
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage()
	var P: Dictionary = g.points.filter(func(q): return q.n == "Khlong Hat")[0]; g._origin(P.x + 70, P.z + 120); g.cam.position = Vector3(0, Map.gh(Vector3.ZERO) + 8, 0); await ground()
	var L := []
	for i in 4: # simple, detailed, detailed in Red, detailed in Red with the same arsenal on both sides
		Models.simple = i == 0; var m: Dictionary = Models.build(f, ty, 1 if i > 1 else 0, i == 3); g.add_child(m.root); var p := Vector3(i * 7.0 - 10.5, 0, 0); p.y = Map.gh(p); m.root.position = p; L.append(m); if m.has("pivot"): m.pivot.rotation.x = -.05
	Models.simple = false; var cam: Camera3D = g.cam
	var shot := func(n: String, at: Vector3, from: Vector3, fov: float) -> void:
		cam.fov = fov; cam.position = at + from; cam.position.y = maxf(cam.position.y, Map.gh(cam.position) + .6); cam.look_at(at); await frames(12); await snap("look_%s_%s_%s" % [f, ty, n])
	var c: Vector3 = L[1].root.position + Vector3(0, 1.3, 0)
	await shot.call("row", (L[1].root.position + L[2].root.position) / 2 + Vector3(0, 1.2, 0), Vector3(9, 6, 21), 45)
	for i in 4: if i != 1: L[i].root.hide()
	await shot.call("front", c, Vector3(6, 2.6, 9), 40); await shot.call("back", c, Vector3(-6, 3.4, -9), 40); await shot.call("side", c, Vector3(12, .8, .5), 40); await shot.call("top", c, Vector3(1.5, 12, -4), 42); await shot.call("close", c + Vector3(.6, .8, .8), Vector3(3, 1.6, 3.6), 45); await shot.call("game", c, Vector3(0, 5, -14), 65)
	L[1].turret.rotation.y = .7; await shot.call("turned", c, Vector3(7, 4, 7), 45); await shot.call("far", c, Vector3(70, 25, 90), 12); Models.simple = false
	for m in [L[1].root, L[1].turret, L[1].pivot]: m.mesh = m.get_child(m.get_children().find_custom(func(q): return q is MeshInstance3D and q.visibility_range_begin > 0)).mesh # the light version from the same place
	await shot.call("far_light", c, Vector3(70, 25, 90), 12); ok("model views", true)
func arms() -> void: # every missile, bomb and shell has its own model and the camera shows it: src/js/detail_weapons.js
	var bad := []; var n := 0
	for k in g.W: var w: Dictionary = g.W[k]; if w.k in ["missile", "rocket", "bomb"]: n += 1; if k != "icpt" and g.look_of(w, null, "missile") == "icpt": bad.append(k)
	ok("every weapon has its own model", bad.is_empty() and n > 60, "%d weapons, without: %s" % [n, ", ".join(bad)])
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); g.auto_shot = false
	for f in ["us", "cn", "ru"]:
		g.S.fb = f; g.spawn_sel = at("Chanthaburi Naval Airfield") if g.spawn_points(0).any(func(p): return p.n == "Chanthaburi Naval Airfield") else g.spawn_points(0).filter(func(p): return g.avail(0, "jet"))[0]
		g.deploy("jet"); g.ops.lift(g.player); if f == "us": quiet()
		var u: Ent = g.player; if u == null or not u.alive: ok("jet up " + f, false); continue
		u.pos.y += 900; u.hp = 1e6; var foe: Ent = g.make_unit("heli", 1, u.pos + u.fwd * 5000, 0.0); foe.hp = 1e6; foe.w = []; foe.extra = true; await frames(4); var missing := []
		for i in u.w.size():
			if u.w[i].k == "bullet": continue
			u.cool[i] = 0; var c: int = g.projs.size(); g.fire(u, i, u.pos + u.fwd * 2600 - Vector3(0, 900, 0), foe if u.w[i].lock == "air" else null); if g.projs.size() <= c: missing.append(u.w[i].n); continue
			var p: Dictionary = g.projs[-1]; g.follow(p); await frames(22); await snap("arms_%s_%s" % [f, p.vis]); g.shot = null
		ok("jet weapons fire " + f, missing.is_empty(), ", ".join(missing)); g.redeploy(); await frames(3)
	var P: Dictionary = g.points[0]; g._origin(P.x, P.z); var b: Ent = g.make_unit("bomber", 1, Vector3(0, 700, 0), 0.0, false, 1, "us"); var sh: Ent = g.make_unit("ship", 0, Vector3(0, 0, 9000), 0.0, false, 1, "us"); var tk: Ent = g.make_unit("tank", 0, Vector3(0, 0, 9000), 0.0, false, 1, "us")
	ok("the AI keeps anti-ship missiles for ships", g.can_hit(b.w[2], sh) and not g.can_hit(b.w[2], tk) and b.w[2].key == "lrasm")
	g.shot = null; g.state = "cmd"; g.set_process(false); g.hud.get_parent().visible = false; var cam: Camera3D = g.cam; cam.position = Vector3(0, 1500, 0); var L: Array = ["aim9", "aim120", "gbu32", "mk84", "lrasm", "toma", "pl15", "yj12", "ls6", "r77", "kh32", "kab500"]; var i := 0
	for k in L: var h: Node3D = g._pnode(g.look_of(g.W[k], null, "")); h.position = Vector3((i % 3) * 8.0 - 8, 1500 - (i / 3) * 2.6 + 4, 16); h.rotation = Vector3(0, PI / 2 + .35, 0); i += 1
	cam.fov = 55; cam.look_at(Vector3(0, 1500, 16)); await frames(5); await snap("arms_all"); g.set_process(true); g.hud.get_parent().visible = true
func watch() -> void: # small radars and the armoured carrier: scripts/watch.gd
	g.S.size = 32; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = true; g.S.start = 20; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.cmd.set_auto(0); g.S.size = 32; var E = g.eye_; var F = g.fort; var T = g.tech; F.auto = [false, false]; T.auto = [false, false]; g.sup = [500.0, 0.0]
	# the circle of a radar aircraft on the maps is really how far it sees
	var A0: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; g._origin(A0.x, A0.z); var aw: Ent = g.make_unit("awacs", 0, Vector3(0, 6500, 0), 0.0, false, 1, "us"); aw.extra = true; g.ops.lift(aw, 6500.0); g.live.append(aw); var R0: float = E.dish(aw.d)[0]; var seen_ := []
	var foe: Ent = g.make_unit("hfgt", 1, Vector3.ZERO, 0.0, false, 1, "ru"); foe.extra = true; foe.stealth = 1.0; g.ops.lift(foe, 9000.0); var keep: Array = g.live.duplicate()
	for q in [.97, 1.03]: foe.pos = aw.pos + Vector3(0, 2500, 0) + Vector3(1, 0, 0) * R0 * q; g.live.assign([aw, foe]); g.spotted[0].erase(foe); spot_(3); seen_.append(g.spotted[0].get(foe, 0.0) >= g.match_t)
	ok("a radar aircraft sees as far as its circle", R0 == 200000.0 and seen_ == [true, false] and E.dish(foe.d).is_empty(), "%.0f km %s" % [R0 / 1000, seen_]); foe.alive = false; foe.node.queue_free(); keep.erase(foe); g.live.assign(keep)
	g.cmd.sel = [aw]; g.cmd.set_big(true); g.cmd.vspan = 480000.0; g.cmd.vc = Vector2(aw.pos.x + Map.ox, aw.pos.z + Map.oz); g.cmd._clamp_view(); move(Vector2(1150, 420), Vector2.ZERO); await frames(8); await snap("watch_awacs"); g.cmd.vspan = 60000.0; await frames(6); await snap("watch_awacs_near"); g.cmd.set_big(false)
	T.give(0, "awacs2"); g.hud.army.toggle("new"); g.hud.army.pick = "awacs"; g.hud.army._refresh(); await frames(4); var mr: Rect2 = g.hud.army.map.get_global_rect(); move(mr.get_center(), Vector2.ZERO); await frames(8); await snap("watch_awacs_deploy"); g.hud.army.toggle("units"); await frames(4); await snap("watch_awacs_list"); g.hud.army.close(); g.cmd.sel = []; aw.alive = false; aw.node.queue_free(); g.live.erase(aw); T.done[0].erase("us:awacs2")
	var base: Dictionary = g.sites[0][0]; var flag: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; var fs: Dictionary = F.post(0, flag)
	ok("research comes first", not E.known(0) and not F.known(0, "rds") and T.TREE.has("rds2")); T.give(0, "quad"); T.give(0, "rds2"); T.give(0, "hmv2"); T.give(0, "apc2")
	var put := func(S: Dictionary, n: int) -> int:
		var k := 0
		for i in n: var p: Vector2 = F.spot(0, "rds", S); if p != Vector2.INF and F.start(0, "rds", p.x, p.y): k += 1
		return k
	var a: int = put.call(base, 10); var b: int = put.call(fs, 6); fs = F.post(0, flag); ok("8 at a base, 4 at a flag", a == 8 and b == 4, "%d, %d" % [a, b]); ok("they are not air defences", F.used(base) == 0 and F.used(fs) == 0); await sim(33); ok("they stand after half a minute", F.count(base, "rds") == 8 and F.built(fs).size() == 4)
	g.hud.fort.toggle(); await frames(4); g.hud.fort.show(base); await frames(8); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.fort.box.get_rect()), str(g.hud.fort.box.get_rect())); await snap("watch_window"); g.hud.fort.toggle()
	g.hud.toggle_tech(); await frames(4); ok("so does the research window", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); await snap("watch_tech"); g.hud.toggle_tech()
	# what they find
	g._origin(flag.x, flag.z); var r: Ent = F.built(fs)[0]; r.see = 0; var q0 := r.pos
	var air := func(ty: String, d: float) -> Ent:
		var e: Ent = g.make_unit(ty, 1, q0 + Vector3(d, 60 if ty != "jet" else 600, 0), 0.0, false, 1); e.extra = true; e.hp = 1e6; e.w = []; g.live.append(e); return e
	var off := []
	for S in F.places(0): for e in S.structs: if e.type != "rds" and e.alive: off.append([e, e.see]); e.see = 0; e.alive = false # only the small ones are left
	g.live = g.live.filter(func(e): return e.alive)
	var heard := func(e: Ent) -> bool:
		g.spotted[0].clear()
		spot_(g.live.size() / 10 + 2)
		return g.spotted[0].get(e, 0.0) > g.match_t
	for c in [["d_quad", 2500.0, true], ["d_quad", 3500.0, false], ["heli", 7000.0, true], ["heli", 9500.0, false]]: var e: Ent = air.call(c[0], c[1]); var got: bool = heard.call(e); ok("%s at %.1f km %s" % [c[0], c[1] / 1000, "found" if c[2] else "not found"], got == c[2]); e.alive = false; g.live.erase(e); e.node.queue_free()
	var qd: Ent = air.call("d_quad", 2000.0); heard.call(qd); E.t = 0; E.update(.1); ok("it warns, with the direction", E.last.contains(": drone ") and E.last.contains(" km to the east") and g.hud.msg_s == E.last, E.last); var said: String = E.last; E.last = ""; E.t = 0; E.update(.1); ok("but only once", E.last == "" and said != ""); ok("guns there aim better", g.drn.cued(0, r.pos)); qd.alive = false; g.live.erase(qd); qd.node.queue_free(); r.out = true; ok("a broken one sees nothing", not E.sees(r, air.call("heli", 500.0)))
	# on vehicles
	var i := 0; var bad := []
	for f in g.FACS: for ty in ["tank", "aa", "spg", "mlrs", "hmv", "apc", "jam", "fpv", "kam"]: for gen in ([0, 1] if g.FAC[f].odef.has(ty) and not ty in ["apc", "jam", "fpv", "kam"] else [1]):
		var p := q0 + Vector3(16.0 * (i % 7) - 48, 0, 40.0 + 22 * (i / 7)); p.y = Map.gh(p); var u: Ent = g.make_unit(ty, 0, p, .4, false, gen, f); u.extra = true; u.node.position = p; u.node.rotation.y = .4; u.node.visible = true; g.live.append(u); E.fit(u); i += 1; if not u.radar or not u.m.has("rset"): bad.append("%s %s %d" % [f, ty, gen])
	ok("every ground vehicle can carry one", bad.is_empty(), "%d vehicles %s" % [i, bad]); ok("soldiers and aircraft cannot", not E.fits("inf") and not E.fits("jet") and not E.fits("ship") and E.fits("apc"))
	g.state = "cmd"; g.set_process(false); g.hud.hide(); g.cmd.hide(); g.cam.fov = 50; g.cam.position = q0 + Vector3(-30, 16, 18); g.cam.look_at(q0 + Vector3(0, 1, 66)); await ground(); await snap("watch_vehicles"); g.cam.position = q0 + Vector3(-41, 5, 32); g.cam.look_at(q0 + Vector3(-26, 2, 42)); await frames(4); await snap("watch_close"); g.hud.show(); g.cmd.show(); g.cam.position = q0 + Vector3(-60, 25, -20); g.cam.look_at(q0 + Vector3(0, 0, 60)); await frames(4); await snap("watch_marks"); ok("squares with names that do not cover each other", g.hud.labels.size() >= 12 and range(0, g.hud.labels.size(), 2).all(func(a): return range(0, a, 2).all(func(b): return not g.hud.labels[a].intersects(g.hud.labels[b]))), "%d names" % (g.hud.labels.size() / 2)); g.hud.hide(); g.cmd.hide(); g.cam.position = r.pos + Vector3(4, 3, 7); g.cam.look_at(r.pos + Vector3(0, 2, 0)); await frames(4); await snap("watch_mast"); g.set_process(true); g.hud.show(); g.cmd.show()
	for q in off: q[0].alive = true; q[0].see = q[1]
	quiet(); g.S.size = 32; g.sup[0] = 100.0; E.want = true; var A = g.hud.army; A.toggle("new"); A.pick = "apc"; A._refresh(); await frames(4); await snap("watch_deploy"); ok("the deploy page fits", Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_rect()), str(A.box.get_rect())); var st: Array = g.cmd.starts("apc"); var v: Ent = g.cmd.buy("apc", st[0]) if not st.is_empty() else null; ok("a new carrier comes with a radar, 8 soldiers on board", v != null and v.radar and v.cargo.size() == 8 and absf(g.sup[0] - (100 - T.price(0, "apc") - 1 - 8 * T.price(0, "inf"))) < .9, "%s, supply %.0f, %d on board" % [g.hud.msg_s, g.sup[0], v.cargo.size() if v else -1])
	E.want = false; var w: Ent = g.cmd.buy("hmv", g.cmd.starts("hmv")[0]); ok("without, when you want none", not w.radar); ok("fitted later", E.buy([w, v]) == 1 and w.radar); A.show_page("units"); await frames(3); await snap("watch_units"); A.close()
	var file: Dictionary = g.save.pack(); ok("a save remembers them", file.ents.filter(func(q): return q is Dictionary and q.get("radar", false)).size() == 2); w.alive = false; E.t = 0; E.update(.1); await frames(2); ok("gone with the vehicle", not is_instance_valid(w.m.get("rset")) or w.m.rset.is_queued_for_deletion())
func loads() -> void: # loadouts of jets, bombers and ships: scripts/loads.gd
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); quiet(); g.cmd.set_auto(0); await frames(4); var D = g.ld; var bad := []; var n := 0; var P: Dictionary = g.points[0]; g._origin(P.x, P.z)
	for f in g.FACS: for ty in D.KINDS: for gen in 2: for k in D.options(ty, f, gen):
		var u: Ent = g.make_unit(ty, 0, Vector3(0, 1500, 0), 0.0, false, gen, f, k); n += 1; u.hp = 1e7; g.sync(u, 0); var id := "%s %s %d %s" % [f, ty, gen, k]
		if u.kit != k or u.w.is_empty() or u.w.size() > 4 or u.ammo.size() != u.w.size(): bad.append(id)
		for i in u.w.size(): var w: Dictionary = u.w[i]; if u.ammo[i] != int(w.mag) or (w.k != "bullet" and Models.det.wpn.get(g.look_of(w, u, "")) == null and w.k != "shell") or not g.fire(u, i, Vector3(0, 0, 2500), null) or u.ammo[i] != int(w.mag) - 1: bad.append("%s: %s" % [id, w.n])
		for p in g.projs: g._free_proj(p)
		g.projs.clear(); u.alive = false; u.node.queue_free(); g.ents.erase(u)
	ok("every loadout has its weapons, and they fire", bad.is_empty() and n > 50, "%d loadouts %s" % [n, bad]); quiet()
	for f in g.FACS: var J: Ent = g.make_unit("jet", 0, Vector3.ZERO, 0.0, false, 1, f, "a2a"); var S1: Ent = g.make_unit("jet", 0, Vector3.ZERO, 0.0, false, 1, f, "sead"); ok("%s loads differ" % f, J.w.filter(func(w): return w.lock == "air").reduce(func(a, w): return a + w.mag, 0) >= 12 and S1.w.any(func(w): return w.arm) and not J.w.any(func(w): return w.arm)); J.alive = false; S1.alive = false; J.node.queue_free(); S1.node.queue_free()
	ok("Cold War MiG-21 has no SEAD", D.valid("jet", "ru", 0, "sead") == "mix"); var harm: Dictionary = g.W.harm; var tk := post("tank", 1, Vector3(0, 0, 900)); var aa := post("aa", 1, Vector3(60, 0, 900)); ok("anti-radar missiles only for radars", g.can_hit(harm, aa) and not g.can_hit(harm, tk)); aa.out = true; ok("not for one that is off", not g.can_hit(harm, aa))
	# choosing one on the deploy page
	var A = g.hud.army; g.view[0] = "us"; A.toggle("new"); await frames(3); A.pick = "jet"; A._refresh(); await frames(3); var B: Array = A.kits.get_children().filter(func(c): return c.has_meta("k")); ok("the page lists the loadouts", B.size() == 5, str(B.map(func(c): return c.text))); var sd: Array = B.filter(func(c): return c.get_meta("k") == "sead"); sd[0].pressed.emit(); A._refresh(); ok("a click chooses it", D.chosen("jet") == "sead" and A.kitl.text.contains("AARGM"), A.kitl.text); await snap("loads_deploy")
	g.sup[0] = 9999; var pl: Array = g.cmd.starts("jet"); var J2: Ent = g.cmd.buy("jet", pl[0]) if not pl.is_empty() else null; ok("the new jet carries it", J2 != null and J2.kit == "sead" and J2.w.any(func(w): return w.arm), g.hud.msg_s); A.show_page("units"); await frames(2); await snap("loads_units"); A.close()
	# the B-1B: every loadout can be chosen and is on the new plane; cruise missiles are shown, but locked until they are researched
	g.S.size = 64; var got := []; for k in ["glide", "ship", "land", "guided", "bomb", "mix"]:
		A.toggle("new"); A.pick = "sbomb"; A._refresh(); var kb: Array = A.kits.get_children().filter(func(c): return c.has_meta("k") and c.get_meta("k") == k); if kb.is_empty(): continue
		kb[0].pressed.emit(); A.close(); g.sup[0] = 9999; pl = g.cmd.starts("sbomb"); var b1: Ent = g.cmd.buy("sbomb", pl[0]) if not pl.is_empty() else null
		if b1 != null and b1.kit == k and b1.w.map(func(w): return int(w.mag)) == ({glide = [18], ship = [12], land = [8], guided = [24], bomb = [40], mix = [16, 4, 2]}[k] as Array): got.append(k)
	ok("the B-1B can be loaded in six ways", got.size() == 6, str(got)); g.S.prog = true; g.tech.done[0].erase("us:land2"); g.tech.done[0]["us:sbomb2"] = 1; g.tech.done[0]["us:bomber2"] = 1; A.toggle("new"); A.pick = "sbomb"; A._refresh(); await frames(4)
	var shut: Array = A.kits.get_children().filter(func(c): return c is Button and c.disabled); ok("cruise missiles are locked, and it says why", D.locked("sbomb") == ["land"] and shut.size() == 1 and "JASSM" in A.kitl.text and "research" in A.kitl.text and Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_global_rect()), A.kitl.text); await snap("loads_locked")
	g.tech.done[0]["us:land2"] = 1; A._refresh(); ok("then open", D.locked("sbomb").is_empty() and D.mine("sbomb").has("land")); A.close(); g.S.prog = false; D.sel.erase("sbomb"); g.S.size = 1
	var file: Dictionary = g.save.pack(); var saved: Array = file.ents.filter(func(q): return q is Dictionary and q.get("kit", "mix") == "sead") if file.has("ents") else []; ok("a save remembers it", saved.size() == 1, str(file.keys()))
	g.S.role = "fight"; g.start(); await frames(6); g.hud.show_spawn(); await frames(6); ok("the spawn screen offers it", g.hud.kit_row.get_child_count() >= 2 and Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), "%s" % g.hud.spawn_box.size); await snap("loads_spawn")
func loads2() -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); quiet(); g.cmd.set_auto(0); await frames(4)
	var land := func(p: Dictionary) -> bool: return range(0, 9).all(func(i): var h := Map.height(p.x, p.z + 1000 * i); return h > 1.5 and h < Map.height(p.x, p.z + 7000) + 40)
	var flat: Array = g.points.filter(land); ok("a flat place on land", not flat.is_empty(), "%d" % flat.size()); if flat.is_empty(): return
	var P: Dictionary = flat[0]; g._origin(P.x, P.z)
	for st in g.ents: if not st.unit: st.w = [] # the bases stay out of it
	# one jet of each kind against what it is made for
	for q in [["us", "sead"], ["cn", "sead"], ["ru", "sead"], ["us", "a2g"], ["cn", "a2g"], ["ru", "a2g"], ["us", "a2a"], ["ru", "a2a"]]:
		quiet(); g._origin(P.x, P.z); for p in g.projs: g._free_proj(p)
		g.projs.clear(); var tt: String = {sead = "aa", a2g = "tank", a2a = "jet"}[q[1]]; var o := Vector3(0, 0, 0); var e: Ent = g.make_unit(tt, 1, Vector3(0, Map.gh(Vector3(0, 0, 7000)), 7000), 0.0, false, 0, "us"); e.extra = true; e.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz); e.ord.done = 1.0; if tt == "jet": e.pos.y = Map.gh(e.pos) + 1200; e.hp = 200; e.node.position = e.pos
		e.w = []; e.cool.clear(); e.rel.clear(); e.ammo.clear(); e.hp = minf(e.hp, 900); var u: Ent = g.make_unit("jet", 0, Vector3(0, Map.gh(o) + 900, 0), 0.0, false, 1, q[0], q[1]); u.extra = true; u.ord = {}; var used := {}; var T := 0.0; var a0: Array = Array(u.ammo).duplicate()
		while T < 60 and e.alive and u.alive: g.scan(0, e.pos.x + Map.ox, e.pos.z + Map.oz, 20.0); await sim(.5); T += .5; for i in u.w.size(): if u.ammo[i] < a0[i]: used[u.w[i].key] = true
		ok("%s %s destroys a %s" % [q[0], q[1], tt], not e.alive and not used.is_empty(), "after %.0f s with %s, jet %s hp %.0f at %s (ground %.0f), target hp %.0f, %d km" % [T, used.keys(), "alive" if u.alive else "lost", u.hp, u.pos, Map.gh(u.pos), e.hp, u.pos.distance_to(e.pos) / 1000])
func loads3() -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); quiet(); g.cmd.set_auto(0); await frames(4); var D = g.ld; var P: Dictionary = g.points[0]; g._origin(P.x, P.z)
	for st in g.ents: if not st.unit: st.w = []
	var tk := post("tank", 1, Vector3(0, 0, 900))
	# ships and an anti-ship bomber
	var L: Array = Map.meta.SEA.duplicate(); var clear := func(q: Array) -> float: return g.sites[1].map(func(t): return Vector2(t.x - q[0], t.z - q[1]).length()).min()
	L.sort_custom(func(a, b): return clear.call(a) > clear.call(b))
	var sp: Array = L[0]; print("SIM %.0f km from the nearest enemy base" % [clear.call(sp) / 1000]); g._origin(sp[0], sp[1]); quiet()
	for f in g.FACS:
		g._origin(sp[0], sp[1]); var k: Array = D.table("ship", f, 1).ship[1]; var b: Ent = g.make_unit("ship", 1, Vector3.ZERO, 0.0, false, 0, "us"); b.extra = true; b.ord = g.tr.order_at(sp[0], sp[1]); b.ord.done = 1.0; b.w = []; b.hp = 1500; var bm: Ent = g.make_unit("bomber", 0, Vector3(0, 700, -22000), 0.0, false, 1, f, "ship"); bm.extra = true; ok("%s bomber picks the ship" % f, D.goal(bm) != Vector3.INF); var T := 0.0
		while T < 150 and b.alive and bm.alive: g.scan(0, b.pos.x + Map.ox, b.pos.z + Map.oz, 20.0); await sim(1); T += 1
		ok("%s bomber with %s sinks a ship" % [f, bm.w[0].key], not b.alive, "%.0f s, hp %.0f, %d km, ammo %s, target %s" % [T, b.hp, bm.pos.distance_to(b.pos) / 1000, bm.ammo, bm.tgt.type if bm.tgt != null else "none"]); ok("%s ship missile only for ships" % f, g.can_hit(g.W[k[0]], b) and not g.can_hit(g.W[k[0]], tk)); quiet()
const SAMS := ["sm2", "hhq9", "redut", "essm", "hhq10", "kinzhal_n", "sm1", "hhq7", "volna", "pac3", "hq9", "s400m", "amraam", "hq16", "tor", "p57", "hawk", "hq2", "s75", "stinger", "fn16"]
func missiles() -> void: # real G limits and motors: which missiles still hit, at which distance, and against a pilot who turns away hard
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var c0 := at("Aranyaprathet"); g._origin(c0.x, c0.z); g.projs.clear(); g.grid.clear(); var weak := []; var fast := []
	for k in g.W:
		var w: Dictionary = g.W[k]; if w.k != "missile" or w.lock == "" or w.gl <= 0: continue
		var airw: bool = w.lock == "air"; var sam: bool = k in SAMS; var L := "%-10s %2d G, %4.1f s, %5.1f km:" % [k, w.gl, w.burn, w.rng / 1000]; var easy := 0
		for hard in ([0, 1] if airw else [0]):
			for fr in [.25, .5, .85]:
				var hits := 0; var vm := 0.0; var tt := 0.0; var gm := 0.0
				for side in 4: # the target comes closer, crosses, flies away, crosses
					var t: Ent = g.make_unit("jet" if airw else "tank", 1, Vector3(0, 4000, 0), side * PI / 2, false, 1, "ru"); t.extra = true; t.hp = 1e7
					var d: float = w.rng * fr; var from := Vector3(0, 4000, d); var v := Vector3(0, 0, -295); var gy := 0.0
					if not airw: t.pos = Vector3(0, Map.gh(Vector3.ZERO), 0); from = Vector3(0, t.pos.y + d * .3, d); v = Vector3(0, 0, -200)
					elif sam: gy = Map.gh(Vector3(0, 0, d)); var h := clampf(d * .25, 400, 4000); t.pos.y = gy + h; from = Vector3(0, gy + 15, sqrt(d * d - h * h)); v = (t.pos - from).normalized() * 45 if not w.vls else Vector3(0, 45, 0)
					var fd := Vector3(sin(side * PI / 2), 0, cos(side * PI / 2)); t.vel = fd * (240 if airw else 12); var p: Dictionary = g._proj(w, null, 0, from, v, "missile", maxf(14, w.rng / w.spd * 2.4 + w.burn)); p.tgt = t; p.mx = w.spd; p.spd = v.length(); p.loft = w.loft; p.tip = w.tvc or w.vls or sam; p.duel = true; p.trail = true; g.grid.clear(); var h0 := t.hp; var T := 0.0
					while T < 200:
						var dt := .02; T += dt; var near: bool = t.pos.distance_to(p.pos) < 5000
						if hard and near: # 7 G away from the missile
							var ax: Vector3 = (p.pos - t.pos).cross(t.vel).normalized(); t.vel = t.vel.rotated(ax if ax.length() > .5 else Vector3.UP, 7 * 9.81 / 240 * dt)
						t.pos += t.vel * dt; if not airw: t.pos.y = Map.gh(t.pos)
						var v0: Vector3 = p.vel
						if not g._step_proj(p, dt): break
						gm = maxf(gm, v0.angle_to(p.vel) / dt * p.spd / 9.81 if p.spd > p.mx * .85 else 0.0)
					if t.hp < h0: hits += 1; vm += p.spd; tt += T
					g._free_proj(p); t.alive = false; t.node.queue_free(); g.projs.clear()
				if not hard and fr < .8: easy += hits
				if gm > w.gl * 1.15 + 1: fast.append("%s %.0f G" % [k, gm])
				L += "  %s%d/4" % ["| hard " if hard and fr == .25 else "", hits] + ("" if hits == 0 else " %.0f m/s %.0f s" % [vm / hits, tt / hits])
		print("SIM " + L); if easy < 6: weak.append("%s %d of 8" % [k, easy])
		await frames(1)
	ok("missiles reach a target that flies straight", weak.is_empty(), str(weak)); ok("no missile pulls more than its limit", fast.is_empty(), str(fast))
func dishes() -> void: # search radars that turn in reality turn here too; flat panels stand still
	var bad := []; var n := 0
	for q in [["us", "dradar", 1], ["cn", "dradar", 1], ["ru", "dradar", 1], ["cn", "aa", 1], ["ru", "aa", 1], ["us", "awacs", 1], ["cn", "awacs", 1], ["ru", "awacs", 1], ["ru", "ship", 1], ["us", "ship", 0], ["cn", "ship", 0], ["ru", "ship", 0], ["us", "cv", 1]]:
		var u: Ent = g.make_unit(q[1], 0, Vector3(300, 0, 300), .3, false, q[2], q[0]); u.extra = true; u.pos.y = 900.0 if u.dom == "jet" else 0.0
		if not u.m.has("dish"): bad.append("%s %s has none" % [q[0], q[1]])
		else:
			var a: Vector3 = u.m.dish.basis.x; g.sync(u, .3); var turned: float = a.angle_to(u.m.dish.basis.x); n += 1; if turned < .1 or absf(u.m.dish.basis.y.normalized().dot(Vector3.UP) - 1) > .01: bad.append("%s %s turned %.2f" % [q[0], q[1], turned])
		u.alive = false; u.node.queue_free()
	ok("search radars turn", bad.is_empty(), "%d kinds %s" % [n, bad])
func rockets() -> void: # rocket artillery: flies an arc, lands around the aim point, spreads more when it is unguided. Then the sight with a marker on the map
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "ru"; g.S.fr = "us"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var A = g.art; var bad := []
	for q in [["ru", 0, 0], ["cn", 0, 0], ["us", 0, 0], ["us", 1, 0], ["ru", 1, 0], ["cn", 1, 0], ["us", 1, 1], ["cn", 1, 1], ["ru", 1, 1]]:
		g.spawn_sel = at("Aranyaprathet"); var m: Ent = g.make_unit("mlrs", 0, Vector3(200, 0, 0), 0, false, q[1], q[0]); m.extra = true; var w: Dictionary = m.w[q[2]]; m.pos.y = Map.gh(m.pos)
		for fr in [.09, .2, .5, .95]:
			var ap: Vector3 = m.pos + Vector3(.6, 0, -.8) * w.rng * fr; ap.y = maxf(0, Map.ghw(ap)); var n := 0; var err := 0.0; var most := 0.0; var top := 0.0; var T := 0.0; var el := 0.0; var hitv := 1e9; var ang := 0.0; var shots_ := 4 if w.gl > 0 else 8
			for i in shots_:
				m.up_el = A.elev(m, w, ap); g.aim_at(m, ap); m.up_t = 5.0; m.lay = A.want(m); m.lay_yaw = angle_difference(m.yaw, m.aim_yaw); m.cool[q[2]] = 0; m.rel[q[2]] = 0; m.ammo[q[2]] = 9; el = m.lay
				if not g.fire(m, q[2], ap, null): continue
				var p: Dictionary = g.projs[-1]; g.grid.clear(); var t := 0.0; var pos: Vector3 = p.pos
				while t < 500:
					pos = p.pos; t += .03; top = maxf(top, pos.y)
					if not g._step_proj(p, .03): break
				hitv = minf(hitv, p.vel.length()); ang = rad_to_deg(atan2(-p.vel.y, Vector2(p.vel.x, p.vel.z).length())); T += t / shots_; var e := Vector2(p.pos.x - ap.x, p.pos.z - ap.z).length(); err += e / shots_; most = maxf(most, e); n += 1; g._free_proj(p); g.projs.clear()
			print("SIM %-24s %5.1f km, tubes %2d deg: %d shots, %3.0f s, top %4.1f km, comes down at %4.0f m/s and %2.0f deg, off %4.0f m on average, %4.0f at most" % [w.n, w.rng * fr / 1000, rad_to_deg(el), n, T, top / 1000, hitv, ang, err, most])
			if hitv < minf(330, sqrt(w.rng * fr * 9.8) * .9): bad.append("%s at %.0f%% floats down at %.0f m/s" % [w.n, fr * 100, hitv])
			if n < shots_ or most > (w.scatter * 1.15 + 25 if w.scatter > 0 else 25.0): bad.append("%s at %.0f%%: %d shots, %.0f m" % [w.n, fr * 100, n, most])
			await frames(1)
		m.alive = false; m.node.queue_free()
	for k in ["grad", "m26", "gmlrs", "hydra"]: # flame and smoke stop with the motor, unguided rockets spin
		var w: Dictionary = g.W[k]; var p: Dictionary = g._proj(w, null, 0, Vector3(0, 3000, 0), Vector3(0, 0, 400), "missile", 60); p.trail = true; p.tpt = Vector3(0, 0, 9000); if w.k == "missile": g.art.launch(p, Vector3(0, .3, 1).normalized())
		var fires: Array = p.node.get_meta("fire"); var burn: float = w.burn if w.k == "missile" else g.ROCKET_BURN; g.grid.clear(); var lit := []; var turned := 0.0; var up: Vector3 = p.node.basis.y
		for i in 300:
			if not g._step_proj(p, .02): break
			g._proj_fx(p, .02); if i > 0: turned += up.angle_to(p.node.basis.y); up = p.node.basis.y; lit.append(fires.all(func(o): return o.visible))
		var n := int(burn / .02); ok("%s: the flame dies with the motor" % w.n, not fires.is_empty() and lit[n - 5] and not lit[n + 5] and not lit[-1], "motor %.1f s" % burn); ok("%s: spin" % w.n, absf(turned / TAU / (lit.size() * .02) - w.spin) < .4, "%.1f turns a second" % (turned / TAU / (lit.size() * .02))); g._free_proj(p); g.projs.clear()
	ok("rockets land where they should", bad.is_empty(), str(bad))
	for q in ["spg", "mlrs", "tank"]:
		g.spawn_sel = at("Aranyaprathet"); g.deploy(q); quiet(); await frames(10); var u: Ent = g.player; u.hp = 1e6; u.speed = 0; var d: float = 5000.0; var foe := post("mlrs", 1, u.pos + Vector3(-d, 0, 800)); foe.w = []; foe.hp = 1e6
		if A.on: A.toggle()
		A.toggle(); g.guide.mark = {}; await sim(.2); ok(q + ": nothing to shoot at without a marker", A.on and A.pt == Vector3.INF and not A.shoot(0)); g.guide.mark = {x = foe.pos.x + Map.ox, z = foe.pos.z + Map.oz, n = "Marker"}
		await sim(8); ok(q + ": the gun is on the marker", A.pt != Vector3.INF and Vector2(A.pt.x - foe.pos.x, A.pt.z - foe.pos.z).length() < 3 and absf(angle_difference(u.aim_yaw, atan2(foe.pos.x - u.pos.x, foe.pos.z - u.pos.z))) < .02, "lands in %.0f s" % A.tof); g.cam_yaw = u.aim_yaw; await snap("marker_" + q)
		var fired := 0; var near := []
		for i in 160:
			if g.ready_w(u, 0) and A.shoot(0): fired += 1; var p: Dictionary = g.projs[-1]; near.append(p)
			await sim(.1); if fired >= 4: break
		var tl: float = A.tof; await sim(tl + 8); near = near.map(func(p): return roundi(Vector2(p.pos.x + Map.ox - g.guide.mark.x, p.pos.z + Map.oz - g.guide.mark.z).length())); ok(q + ": rounds land around the marker", fired > 0 and not near.is_empty() and near.min() < 170, "%d shots, metres off %s, damage %.0f" % [fired, near, 1e6 - foe.hp]); ok(q + ": the flight time shown is right", tl > 3, "%.0f s" % tl)
		foe.alive = false; foe.node.queue_free(); g.redeploy()
	g.guide.clear(); if A.on: A.toggle()
	if A.on: A.on = false
func special() -> void: # snipers and scouts: scope, hiding, better eyes, help for the artillery; launchers of Thailand and Cambodia
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); var X = g.scp
	ok("deploy screen fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect())); await snap("sp_deploy")
	for f in ["us", "cn", "ru"]:
		for gen in [1, 0]:
			for ty in ["snip", "scout"]:
				var e: Ent = g.make_unit(ty, 0, g.ppos(g.points[0]), 0, false, gen, f); ok("%s %s %s" % [f, ty, "modern" if gen else "Cold War"], e.kin == "inf" and e.gen == gen and e.w.size() == (1 if ty == "snip" else 2), "%s: %s" % [e.d.n, e.w.map(func(w): return w.n)]); e.alive = false; e.node.queue_free()
	g.spawn_sel = at("Aranyaprathet"); quiet(); g.deploy("snip"); await frames(20); var u: Ent = g.player; ok("sniper deploys", u != null and u.type == "snip"); if u == null: return
	var spot := func(d: float) -> Vector3: # a place at that distance that the sniper can see
		for i in 240:
			var a := i * TAU / 240; var p: Vector3 = u.pos + Vector3(sin(a), 0, cos(a)) * d; p.y = Map.gh(p); if p.y > 1 and range(1, 40).all(func(k): var q: Vector3 = u.pos.lerp(p, k / 40.0); return Map.gh(q) < lerpf(u.pos.y + X.EYE, p.y + 1.1, k / 40.0) - .3) and g.col.room(p, 3.0, false): # nothing in the way, not even a low rise
				var o: Vector3 = u.pos + Vector3(0, X.EYE, 0); var to := p + Vector3(0, 1.1, 0) - o; if g.col.ray(o, to.normalized(), to.length(), 3.0) >= to.length() - 1: return p
		return Vector3.INF
	var P := Vector3.INF; for d in [600.0, 500.0, 400.0, 300.0]: if P == Vector3.INF: P = spot.call(d)
	ok("a target in view", P != Vector3.INF); if P == Vector3.INF: return
	var e: Ent = post("inf", 1, P); e.w = []; e.goal = P; g.S.role = "command"; await frames(2); g.S.role = "fight"; g.cmd.auto = 0
	# the enemy stands still while the sniper aims and fires
	var press := func(b: int, down: bool) -> void: var q := InputEventMouseButton.new(); q.button_index = b as MouseButton; q.pressed = down; q.position = g.hud.size / 2; Input.parse_input_event(q)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; g.hud.block_fire = false; var c: Vector3 = e.center() - (u.pos + Vector3(0, X.EYE, 0)); g.cam_yaw = atan2(c.x, c.z); g.cam_pitch = asin(c.normalized().y); var fv: float = g.cam.fov
	press.call(MOUSE_BUTTON_RIGHT, true); await frames(8); ok("right button looks through the scope", X.on and g.cam.fov < fv / 4 and not u.node.visible, "field of view %.1f of %.0f degrees" % [g.cam.fov, fv]); ok("it does not fire the rifle", u.ammo[0] == u.w[0].mag); g.spotted[0][e] = g.match_t + 5; await frames(2); await snap("sp_scope")
	var m0: float = X.mag; mouse(g.hud.size / 2, MOUSE_BUTTON_WHEEL_UP, true); await frames(3); ok("wheel magnifies", X.mag > m0, "%.1f to %.1f" % [m0, X.mag])
	g.set_process(false); var hits := 0; var shotsn := 0; c = e.center() - (u.pos + Vector3(0, X.EYE, 0)); var drift := rad_to_deg(Vector2(angle_difference(g.cam_yaw, atan2(c.x, c.z)), g.cam_pitch - asin(c.normalized().y)).length())
	g.cam_yaw = atan2(c.x, c.z); g.cam_pitch = asin(c.normalized().y) # somebody may have moved the real mouse
	for i in 5:
		e.pos = P; e.hp = 1000.0; e.vel = Vector3.ZERO; g.update_camera(.016); g.compute_aim(); u.cool[0] = 0; u.rel[0] = 0; u.ammo[0] = 5; if g.fire(u, 0, g.aim, null): shotsn += 1
		for k in 40: e.pos = P; g.live = g.ents.filter(func(q): return q.alive); g.grid.clear(); for q in g.live: var gk := Vector2i(floori(q.pos.x / 800), floori(q.pos.z / 800)); g.grid[gk] = g.grid.get(gk, []) + [q]
		for k in 40: g.upd_projs(.05)
		if e.hp < 1000: hits += 1
	ok("the bullet lands where the scope points", hits >= 4, "%d of %d shots hit at %d m, the aim had moved %.3f degrees" % [hits, shotsn, P.distance_to(u.pos), drift]); g.set_process(true)
	press.call(MOUSE_BUTTON_RIGHT, false); await frames(6); ok("back to the normal view", not X.on and is_equal_approx(g.cam.fov, fv) and u.node.visible); await snap("sp_sniper")
	# hiding: seen from close by, or for some seconds after a shot
	u.loud = -1.0; var far: float = X.veil(u); u.loud = g.match_t + 3; ok("hidden until he fires", is_equal_approx(far, u.d.hide) and X.veil(u) == 1.0)
	for q in [[false, "quiet"], [true, "after a shot"]]:
		g.spotted[1].clear(); u.loud = g.match_t + 99 if q[0] else -1.0; e.pos = P; g.live.assign([u, e]); spot_(30)
		ok("%s: %s from %d m" % [q[1], "seen" if q[0] else "not seen", P.distance_to(u.pos)], g.spotted[1].has(u) == (q[0] or P.distance_to(u.pos) < 1800 * u.d.hide))
	e.alive = false; e.node.queue_free(); g.redeploy(); await frames(3); quiet()
	# scouts see further than riflemen, from the same place
	var S := {}
	for ty in ["inf", "scout"]:
		var o: Ent = post(ty, 0, Vector3.ZERO); var t: Ent = post("tank", 1, Vector3(0, 0, 0)); o.d = o.d; var best := 0.0
		for d in range(1000, 9000, 500):
			o.pos = Vector3(0, 3000, 0); t.pos = Vector3(0, 3000, d); g.spotted[0].clear(); g.live.assign([o, t]); spot_(12)
			if g.spotted[0].has(t): best = d
		S[ty] = best; o.alive = false; t.alive = false; o.node.queue_free(); t.node.queue_free()
	ok("scouts see 2.5 times further", S.scout >= S.inf * 2.2, str(S))
	var sc: Ent = post("scout", 0, Vector3(500, 0, 0)); g.live.assign([sc]); sc.pos.y = 3000; g.spt.t = 0; g.spt.update(1.0); var see := func(t: int, d: float) -> bool: return g.spt.watcher(t, Vector3(d, 2990, 0)) == sc
	ok("scouts correct artillery", see.call(0, 3000) and not see.call(1, 3000) and not see.call(0, 9000)); sc.alive = false; sc.node.queue_free(); g.spt.clear()
	g.S.fb = "ru"; g.spawn_sel = at("Aranyaprathet"); g.deploy("scout"); await frames(20); press.call(MOUSE_BUTTON_RIGHT, true); await frames(6); await snap("sp_glass"); press.call(MOUSE_BUTTON_RIGHT, false); await frames(4); g.cam_yaw = g.player.yaw + 2.4; g.cam_pitch = -.1; g.zoom = .6; await frames(5); await snap("sp_scout"); var kb := InputEventKey.new(); kb.physical_keycode = KEY_E; kb.keycode = KEY_E; kb.pressed = true; Input.parse_input_event(kb); await frames(4); ok("E starts the scout's quadcopter", g.drn.list.any(func(q): return q.own == g.player)); kb = kb.duplicate(); kb.pressed = false; Input.parse_input_event(kb); await frames(2); g.drn.drop(); g.redeploy(); await frames(3)
	# the launchers of the two countries
	for sd in ["th", "kh"]:
		g.S.side = sd; g.S.fb = "mix"; g.S.fr = "cn"; g.S.role = "fight"; g.start(); await frames(4); quiet(); var mine: Array = ["dti", "d11a"] if sd == "th" else ["phl3", "rm70"]; var other: Array = ["phl3", "rm70"] if sd == "th" else ["dti", "d11a"]
		ok(sd + ": only its own launchers", mine.all(func(k): return g.avail(0, k) and not g.avail(1, k) and g.ORDER.has(k)) and other.all(func(k): return not g.avail(0, k) and g.avail(1, k) and not g.ORDER.has(k)), str(g.ORDER.slice(-4)))
		for ty in mine:
			g.spawn_sel = g.spawn_points(0)[0]; g.deploy(ty); await frames(10); var L: Ent = g.player; ok(ty + " deploys", L != null and L.type == ty); if L == null: continue
			for i in L.w.size():
				var w: Dictionary = L.w[i]; var hit := []; var dist: float = w.rng * .75; var aimp := Vector3.INF
				for a in 48: var q: Vector3 = L.pos + Vector3(sin(a * TAU / 48), 0, cos(a * TAU / 48)) * dist; q.y = maxf(0, Map.ghw(q)); if Map.in_bounds(q): aimp = q; break
				if aimp == Vector3.INF: ok("%s: a target in range" % w.n, false); continue
				g.set_process(false); g.aim_at(L, aimp); L.up_el = g.art.elev(L, w, aimp); L.up_t = 5.0; L.lay = g.art.want(L); L.lay_yaw = angle_difference(L.yaw, L.aim_yaw); L.cool[i] = 0.0
				var fine: bool = g.fire(L, i, aimp, null); if not fine: ok("%s fires" % w.n, false); g.set_process(true); continue
				var p: Dictionary = g.projs[-1]; var t := 0.0; while not p.dead and g.projs.has(p) and t < 500: g.upd_projs(.05); t += .05
				var off := Vector2(p.pos.x - aimp.x, p.pos.z - aimp.z).length(); ok("%s reaches its target" % w.n, off < w.scatter + (40 if w.gl > 0 else 60), "%.0f km in %d s, %d m off" % [dist / 1000, t, off]); g.set_process(true)
			L.up_t = 5.0; L.up_el = .7; for i in 80: L.up_t = 5.0; g.art.raise(L, .05)
			g.cam_yaw = L.yaw + 2.5; g.cam_pitch = -.2; g.zoom = .7; await frames(4); await snap("sp_" + ty); g.redeploy(); await frames(2)
	# with progression they come with the modern rocket launcher
	g.S.prog = true; g.S.side = "th"; g.S.fb = "us"; g.start(); await frames(3); ok("locked at first", not g.avail(0, "dti") and not g.avail(0, "snip")); g.tech.give(0, "mlrs2"); g.tech.give(0, "snip1"); ok("research unlocks them", g.avail(0, "dti") and g.tech.gen(0, "snip") == 0 and g.udef(0, "snip").n.contains("M21"), g.udef(0, "snip").n)
	g.hud.toggle_tech(); await frames(6); ok("research window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); await snap("sp_tech"); g.hud.toggle_tech(); g.S.prog = false
	g.S.role = "command"; g.S.fb = "mix"; g.start(); await frames(6); ok("command panel fits", g.cmd.panel.get_rect().end.y <= g.hud.size.y, str(g.cmd.panel.get_rect())); await snap("sp_cmd"); g.hud.army.toggle("new"); await frames(8); ok("deploy page fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.army.box.get_rect()), str(g.hud.army.box.get_rect())); await snap("sp_army"); g.hud.army.close()
	# AI snipers against riflemen in the open
	quiet(); var A := {}
	for ty in ["snip", "inf"]:
		var n := 0; var sh := 0
		for k in 12:
			var o: Ent = post(ty, 0, Vector3.ZERO); var t: Ent = post("inf", 1, Vector3.ZERO); o.w = [o.w[0]]; t.w = []; var dd := 400.0 if ty == "inf" else 700.0
			g.set_process(false); g.live.assign([o, t]); o.pos = Vector3(0, 3000, 0); t.pos = Vector3(0, 3000, dd); o.tgt = t; o.los = true; o.yaw = 0; g.sync(o, 0); g.grid.clear(); g.grid[Vector2i(0, 0)] = [t]; g.grid[Vector2i(0, floori(dd / 800))] = [t]
			for i in 600: # 30 seconds
				o.cool[0] -= .05; if o.rel[0] > 0: o.rel[0] -= .05; if o.rel[0] <= 0: o.ammo[0] = o.w[0].mag
				g.ai_shoot(o, .05); g.upd_projs(.05); if not t.alive: break
			if not t.alive: n += 1
			o.alive = false; o.node.queue_free(); if t.alive: t.alive = false; t.node.queue_free()
			sh += 1
		A[ty] = n
	g.set_process(true); ok("AI snipers hit at 700 m", A.snip >= 3, "killed within 30 s: sniper at 700 m %d of 12, rifleman at 400 m %d of 12" % [A.snip, A.inf])
func special2() -> void: # jet kamikaze drones; ballistic missiles that dodge
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "ru"; g.S.fr = "us"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(0); quiet(); await frames(4); g.set_process(false)
	var hq: Ent = g.near_st(1, "hq", Vector3.ZERO); var S: Array = []
	for f in ["us", "cn", "ru"]:
		g._origin(hq.pos.x + Map.ox, hq.pos.z + Map.oz); g.S.fb = f; var o := Vector3(hq.pos.x + 20000, 0, hq.pos.z); if not Map.in_bounds(o): o.x -= 40000
		o.y = maxf(1, Map.gh(o)); var u: Ent = g.make_unit("kamj", 0, o, 0, false, 1, f); u.goal = u.pos; ok("%s: %s has 3 drones" % [f, u.d.n], u.kin == "kam" and u.w[0].mag == 3 and u.w[0].spd > 140)
		for s in g.sites[1]: for e in s.structs: if e.aux: e.out = true
		ok("it launches", g.fire(u, 0, hq.center(), hq)); var D: Ent = g.drn.list[-1]; ok("a kamikaze drone with a jet engine", D.type == "d_kamj" and not g.drn.small(D)); var top := 0.0; var t := 0.0; var h0: float = hq.hp; var shot := false; var low := 1e9
		while D.alive and t < 300:
			g.live = g.ents.filter(func(e): return e.alive); g.drn.step(D, .05); t += .05; top = maxf(top, D.speed); if t > 8 and D.pos.distance_to(hq.pos) > 2500: low = minf(low, D.pos.y - Map.ghw(D.pos))
			if D.alive: g.sync(D, .05)
			if t > 20 and not shot: shot = true; g.cam.position = D.pos + D.fwd * 5 + Vector3(4, 2.2, 0); g.cam.look_at(D.pos); D.node.visible = true; g.cmd.hide(); g.hud.hide(); await frames(2); await snap("sp_kamj_" + f); g.cmd.show(); g.hud.show()
		S.append("%s %d km/h, %d s for %d km, at least %d m up" % [f, top * 3.6, t, o.distance_to(hq.pos) / 1000, low]); ok("it hits the headquarters", hq.hp < h0, S[-1]); hq.hp = hq.d.hp; ok("it stays above the ground", low > 25); u.alive = false; u.node.queue_free()
	# Iskander against THAAD and Patriot, with and without dodging
	var R := {}
	for ty in ["abm", "sam"]:
		var b: Ent = g.make_struct(ty, 1, hq.pos.x + Map.ox + 60, hq.pos.z + Map.oz + 60, 0, "us"); b.out = false
		for w in [g.W.isk, g.W.atacms]:
			var got := 0; var fired := 0; var off := 0.0; var landed := 0; var side := 0.0; var dodged := 0
			for i in 40:
				g.projs.clear(); g.threats = []; b.da = 0; b.dr = 0; b.dc = 0; var o := hq.pos + Vector3(60000, 0, 0).rotated(Vector3.UP, i * .4); o.y = 100; var p: Dictionary = g._proj(w, null, 0, o, Vector3.ZERO, "missile", 200); p.tpt = hq.pos; p.mx = w.spd; g.art.launch(p, Vector3.UP); var t := 0.0; var jk := false
				while not p.dead and g.projs.has(p) and t < 260:
					g.match_t += .05; g.live.assign([b]); b.cool = b.cool; g.upd_defence(.05); g.upd_projs(.05); t += .05; if p.jk > g.match_t: jk = true
				if g.projs.is_empty() or p.dead or p.gone or not g.projs.has(p): if p.pos.distance_to(hq.pos) < 1200 and p.pos.y - Map.ghw(p.pos) < 60: landed += 1; off += Vector2(p.pos.x - p.tpt.x, p.pos.z - p.tpt.z).length()
				else: got += 1
				fired += b.da if b.dr <= 0 else 4; if jk: dodged += 1
				for q in g.projs: g._free_proj(q)
				if i % 5 == 0: await get_tree().process_frame
			R["%s %s" % [ty, w.n.left(8)]] = [got, fired, landed, dodged, off / maxf(1, landed)]; print("SIM %s against %s: %d of 40 shot down with %d interceptors, %d landed on average %d m off, %d dodged" % [ty, w.n, got, fired, landed, off / maxf(1, landed), dodged])
		b.alive = false; b.node.queue_free()
	var k: Array = R.keys(); ok("Iskander dodges, ATACMS does not", R[k[0]][3] > 20 and R[k[1]][3] == 0); ok("a dodging missile gets through more often", R[k[0]][0] < R[k[1]][0] or float(R[k[0]][0]) / R[k[0]][1] < float(R[k[1]][0]) / R[k[1]][1], str(R)); ok("and still hits", R[k[2]][2] == 0 or R[k[2]][4] < 60, "%d m" % R[k[2]][4])
	g.projs.clear(); g.set_process(true)
func view_at(x: float, z: float, d: float, yaw: float, up: float) -> void: # the camera looks at a place in world metres
	g._origin(x, z); var c: Vector3 = Map.local(x, z, maxf(Map.height(x, z), Map.river(x, z))); g.cam.position = c + Vector3(sin(yaw) * cos(up), sin(up), cos(yaw) * cos(up)) * d; g.cam.look_at(c)
func settle(n: int) -> void: for i in n: g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000.0, .02); await get_tree().process_frame
func maps() -> void: # maps zoomed in like a satellite picture: scripts/sat.gd
	var X = g.sat; g.S.size = 6; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.spawn_sel = g.spawn_points(0).filter(func(p): return p.kind == "site" and p.site.structs.any(func(e): return e.type == "air"))[0]; g.deploy("tank"); g.player.hp = 1e9; await frames(20)
	for i in 14: await tap(KEY_BRACKETRIGHT)
	ok("the minimap zooms in to 100 m", g.hud.span == 100.0, "%d m" % g.hud.span); g.hud.span = 400.0; await frames(40); await snap("map_mini"); ok("photographs from above", not X.tops.is_empty(), str(X.tops.keys())); g.hud.span = 10000.0
	await tap(KEY_M); await frames(4); var U = g.guide; var c: Vector2 = U.frame().get_center(); for i in 40: mouse(c, 4, true); await get_tree().process_frame
	ok("so does the full map", U.view.z == 100.0, "%d m" % U.view.z)
	var air: Ent = g.near_st(0, "air", g.player.pos); var port: Ent = g.near_st(0, "port", g.player.pos); var B: Dictionary = Map.br.filter(func(b): return b.L > 140)[0]; var tm := {}
	for q in [["map_country", 0.0, 0.0, 545000.0], ["map_region", air.pos.x + Map.ox, air.pos.z + Map.oz, 55000.0], ["map_airport", air.pos.x + Map.ox, air.pos.z + Map.oz, 3600.0], ["map_port", port.pos.x + Map.ox, port.pos.z + Map.oz, 1500.0], ["map_bridge", X.g.bri.mid(B).x, X.g.bri.mid(B).y, 700.0], ["map_100", g.player.pos.x + Map.ox, g.player.pos.z + Map.oz, 100.0]]:
		U.view = Vector3(q[1], q[2], q[3]); for i in 70: await get_tree().process_frame
		var t0 := Time.get_ticks_usec(); for i in 30: U.view.x += .5; await get_tree().process_frame
		tm[q[0]] = snappedf((Time.get_ticks_usec() - t0) / 30000.0, .1); await snap(q[0])
	print("SIM ms per frame while the map moves ", tm); ok("smooth while it moves", tm.values().all(func(v): return v < 30), str(tm))
	# a hidden enemy stays hidden, also as a photograph
	var e: Ent = post("tank", 1, g.player.pos + Vector3(30, 0, 0)); var img := func() -> Color: await RenderingServer.frame_post_draw; var S: Vector2 = c + Vector2(30, 0) / 100.0 * U.frame().size.x; return get_viewport().get_texture().get_image().get_pixelv(Vector2i(S * Vector2(get_viewport().size) / g.hud.size))
	g.set_process(false); g.live.assign([g.player, e]); U.view = Vector3(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz, 100.0); X.top(e); g.spotted[0][e] = g.match_t + 9; g.hud.queue_redraw(); await frames(8); g.hud.queue_redraw(); await frames(2); ok("a seen enemy has its photograph", X.tops.has("ru/tank/1/1")); await snap("map_enemy"); var a: Color = await img.call()
	g.spotted[0].erase(e); g.hud.queue_redraw(); await frames(3); var b: Color = await img.call(); ok("an unseen one is not on the map", Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length() > .06, "%s, %s" % [a, b]); await snap("map_hidden"); g.set_process(true)
func sea() -> void: # the waters of both countries out to their maritime boundaries: tools/build_sea.mjs
	g.S.size = 6; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(6)
	var at := func(la: float, lo: float) -> Vector2: return Vector2((lo - 103.74) * 108444.98, (13.05 - la) * 110574.0)
	var is_in := func(p: Vector2) -> bool: return Map.cell(p.x, p.y) & 16 != 0
	var a: Vector2 = at.call(10.712, 103.270); ok("Koh Rong is land you can fight on", is_in.call(a) and Map.height(a.x, a.y) > 1, "%.0f m high" % Map.height(a.x, a.y))
	for q in [["Cambodian waters far south", 9.3, 102.3, true], ["Thai waters far south", 9.2, 101.5, true], ["Phu Quoc is not part of the war", 10.25, 103.98, false], ["nor the sea of Vietnam", 9.5, 103.9, false], ["nor the edge of the map", 8.70, 101.6, false]]:
		var p: Vector2 = at.call(q[1], q[2]); ok(q[0], is_in.call(p) == q[3], "code %d, %.0f m" % [Map.cell(p.x, p.y), Map.height(p.x, p.y)])
	# the old map and the new rows fit together
	var big := 0.0; var usual := 0.0
	for i in range(0, 5420, 4):
		var x := -Map.hx + i * 100.0
		for z in range(262000, 271000, 100): if is_in.call(Vector2(x, z)): big = maxf(big, absf(Map.raw(x, z) - Map.raw(x, z + 100)))
		for z in range(230000, 239000, 100): if is_in.call(Vector2(x, z)): usual = maxf(usual, absf(Map.raw(x, z) - Map.raw(x, z + 100)))
	ok("no step where the new rows begin", big < maxf(usual, 40), "largest step %.0f m there, %.0f m elsewhere" % [big, usual])
	# the terrain reaches the southern edge
	var S: Vector2 = at.call(9.0, 101.6); g.set_process(false); view_at(S.x, S.y, 900, 1.0, .5); g.hud.hide(); await settle(30); await snap("sea_south"); ok("water is drawn in the far south", g.world.C0 + g.world.R > Map.hs and Map.hs > 480000, "%.0f km south of the centre" % (Map.hs / 1000))
	view_at(a.x, a.y, 16000, 2.4, .5); await settle(200); await snap("sea_koh_rong"); view_at(a.x, a.y, 700, .6, .3); await settle(150); await snap("sea_beach"); g.hud.show(); g.set_process(true)
	# a warship sails there, the AI stays near the front
	var ty: String = g.ORDER.filter(func(t): return g.udef(0, t).dom == "sea" and t != "cv")[0]; g._origin(S.x, S.y); var u: Ent = g.make_unit(ty, 0, Vector3.ZERO, 0.0); u.extra = true; u.goal = Vector3(3000, 0, 3000); for i in 1200: g.ai_ship(u, .05)
	ok("a ship sails in the far south", u.pos.length() > 500 and Map.gh(u.pos) < -20, "%.0f m in a minute, %.0f m deep" % [u.pos.length(), -Map.gh(u.pos)]); u.alive = false; u.node.queue_free()
	var P: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "port"))[0]; g._origin(P.x, P.z); var v: Ent = g.make_unit(ty, 0, Vector3(0, 0, 6000), 0.0); v.extra = true; var far := 0.0; var got := 0
	for i in 40: v.goal = Vector3.INF; g.pick_goal(v); if v.goal.distance_to(v.pos) > 10: got += 1; far = maxf(far, sqrt(g._near_flag(v.goal.x + Map.ox, v.goal.z + Map.oz, func(_p): return true)[1]))
	ok("AI ships stay near the front", got > 36 and far < 100500, "%d of 40, at most %.0f km from a flag" % [got, far / 1000]); v.alive = false; v.node.queue_free()
	# maps
	g.spawn_sel = g.spawn_points(0)[0]; g.deploy("inf"); g.player.hp = 1e9; await frames(10); await tap(KEY_M); await frames(4); var U = g.guide; var c: Vector2 = U.frame().get_center(); for i in 40: mouse(c, 5, true); await get_tree().process_frame
	ok("the full map shows all of the sea", absf(U.view.z - Map.full) < 1 and absf(U.view.y - Map.mid.y) < 1, "%.0f km" % (U.view.z / 1000)); await frames(4); await snap("sea_map"); U.view = Vector3(a.x, a.y, 40000); U._hold(); ok("it can be moved to the islands", absf(U.view.y - a.y) < 1); await frames(80); await snap("sea_map_island"); U.view = Vector3(0, 9e6, 100000); U._hold(); ok("but not past the edge", U.view.y + 50000 <= Map.hs + 1)
	g.fog.update(9); g.fog._see(a.x, a.y, 7000); ok("fog of war covers the south", g.fog.alpha(a.x, a.y) < .1 and g.fog.alpha(S.x, S.y) > .9)
func calmsim() -> void: # what Blue does by itself: --auto=1 Balanced, 2 Free. Metres driven for nothing, changes of mind, flags. --secs= --seed= --size=
	var secs := 900; var sd := 1; var au := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--secs="): secs = int(a.substr(7))
		if a.begins_with("--seed="): sd = int(a.substr(7))
		if a.begins_with("--auto="): au = int(a.substr(7))
	seed(sd); g.S.mode = "capture"; g.S.size = big; g.S.role = "command"; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(au); g.set_process(false)
	var way := {}; var at := {}; var first := {}; var goal := {}; var turns := 0; var own := [g.points.filter(func(p): return p.owner == 0).size(), 0]; var caps := [0, 0]; var hold: Array = g.points.map(func(p): return p.owner); var near := [0, 0]; var n := 0; var us := 0
	for i in secs * 20:
		var t0 := Time.get_ticks_usec(); g.step(.05); us += Time.get_ticks_usec() - t0
		if i % 20 == 0:
			for k in g.points.size(): if g.points[k].owner != hold[k]: hold[k] = g.points[k].owner; if hold[k] >= 0: caps[hold[k]] += 1
			for e in g.live:
				if not e.unit or e.dom != "ground" or e.extra: continue
				var w := world(e); if e.team == 0 and at.has(e): way[e] = way.get(e, 0.0) + minf(60, w.distance_to(at[e]))
				at[e] = w; if not first.has(e): first[e] = w
				if e.team == 0 and e.goal != Vector3.INF:
					var q := Vector2(e.goal.x + Map.ox, e.goal.z + Map.oz)
					if goal.has(e) and goal[e].distance_to(q) > 1500 and w.distance_to(goal[e]) > 300: turns += 1 # another place, before it got to the last one
					goal[e] = q
				if i % 400 == 0: for p in g.points: if p.owner == 1 - e.team and Vector2(p.x, p.z).distance_to(w) < 3000: near[e.team] += 1; break
			if i % 400 == 0: n += 1
		if i % 40 == 0: await frames(1)
	var L := 0.0; var N := 0.0; for e in way: L += way[e]; N += minf(way[e], world(e).distance_to(first[e]) if e.alive else way[e])
	own[1] = hold.count(0); print("SIM auto %d seed %d, %d s: %d ground units of Blue drove %.1f km each, %.0f%% of it got them somewhere, %d changes of mind on the way · captures blue %d red %d · flags %d -> %d · units near enemy flags blue %.1f red %.1f · tickets %s · %.2f ms a step" % [au, sd, secs, way.size(), L / 1000 / maxi(1, way.size()), 100 * N / maxf(1, L), turns, caps[0], caps[1], own[0], own[1], float(near[0]) / n, float(near[1]) / n, g.tickets, us / 1000.0 / (secs * 20)])
func roster() -> void: # new units, retiring, upgrades, a start without units: roster.gd
	var H = g.hud; var C = g.cmd; var R = g.ros; var A = g.hud.army; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = true; g.S.size = 32; g.S.start = 10; H.menu.free(); H._menu(); H.move_child(H.menu, 0); await frames(4)
	ok("a player who fights has no choice of army", not H.m_row.empty.visible); g.S.role = "command"; H._mode_rows(); await frames(4); await snap("roster_menu"); ok("the commander has, and the menu fits", H.m_row.empty.visible and Rect2(Vector2.ZERO, H.size).grow(1).encloses(H.menu.get_global_rect()) and H.menu.get_combined_minimum_size().y <= H.size.y and H.menu.get_combined_minimum_size().x <= 700, "%s in %s" % [H.menu.get_combined_minimum_size(), H.size])
	# what an army costs, next to what the player gets instead
	for pr in [true, false]:
		g.S.prog = pr; g.S.empty = false; g.new_match(false); var real := 0.0; var have: int = g.tr.team_count(0); for e in g.ents: if e.unit and e.team == 0: real += (Map.meta.COST_OLD if e.gen == 0 else Map.meta.COST)[e.type]
		R.grant(); ok("the supply is about what the army costs", absf(R.draft / real - 1) < .35, "%d for %d units worth %d, %s" % [R.draft, have, real, "progression" if pr else "full army"])
	H.menu.hide(); g.S.prog = false; g.S.empty = true; g.yard.quick = false; g.start(); await frames(6); var mine := func() -> Array: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 0)
	ok("no units, Red has its own", mine.call().is_empty() and g.ents.filter(func(e): return e.unit and e.team == 1).size() >= 8, "%d red" % g.ents.filter(func(e): return e.unit and e.team == 1).size()); ok("the battle waits, the deploy page is open", g.still and A.box.visible and A.page == "new" and not C.reinf and Rect2(Vector2.ZERO, H.size).encloses(A.box.get_rect()), str(A.box.get_rect())); await snap("roster_start")
	var d0: float = R.draft; var s0: float = g.sup[0]; var put := func(ty: String, i: int) -> Ent:
		A.pick = ty; A._refresh(); A.last = null
		if not A.can.is_empty(): A._deploy(A._at(Vector2(A.can[i % A.can.size()].x, A.can[i % A.can.size()].z)))
		return A.last
	A.last = null; var a: Ent = put.call("tank", 0); var b: Ent = put.call("tank", 0); var c: Ent = put.call("hmv", 1); ok("units are there at once", a != null and b != a and c.type == "hmv" and a.alive and g.live.has(a), A.said); ok("and paid", is_equal_approx(s0 - g.sup[0], d0 - R.draft) and d0 > R.draft, "%d of %d left" % [R.draft, d0])
	var n := 0; while R.instant("jet") and n < 6 and C.no_buy("jet") == "": put.call("jet", 0); n += 1
	ok("planes too, or they wait for room", n > 0 and mine.call().any(func(e): return e.type == "jet"), "%d jets, %s" % [n, g.yard.line()]); await frames(3); await snap("roster_army"); A.close(); ok("closing leaves it paused", g.still); await frames(8); await snap("roster_news")
	ok("the list says what came", R.news.size() >= 4 and R.news[-1].why == "your order" and R.box.visible and Rect2(Vector2.ZERO, H.size).encloses(R.box.get_rect()) and not R.box.get_rect().intersects(C.tmap.get_rect()) and not R.box.get_rect().intersects(C.panel.get_rect()), "%s, %s" % [R.rows[0].text, R.box.get_rect()])
	var keep: float = R.draft; var slot := "test%d" % OS.get_process_id(); g.save.write(slot); R.draft = 0; g.save.load_game(slot); DirAccess.remove_absolute(g.save.path(slot)); await frames(4); ok("a saved game keeps the starting supply", is_equal_approx(R.draft, keep) and not C.reinf and mine.call().size() >= 3, "%d" % R.draft)
	g.still = false; await sim(20); ok("supply above the store is not cut", g.sup[0] >= keep, "%d" % g.sup[0]); R.draft = 0.0
	# reinforcements by themselves
	g.sup[0] = 150.0; C.reinf = true; g.set_process(false); for i in 1600: g.step(.05)
	g.set_process(true); await frames(3); ok("auto-reinforce signs its units", R.news.any(func(q): return q.why.begins_with("auto-reinforce")), str(R.news.map(func(q): return "%s, %s, %s" % [q.u.d.n, q.at, q.why]).slice(0, 4))); C.reinf = false; g.yard.clear()
	g.still = true; C.sel = []; await tap(KEY_TAB); var u1: Ent = C.sel[0] if C.sel.size() == 1 else null; await tap(KEY_TAB); var u2: Ent = C.sel[0] if C.sel.size() == 1 else null; ok("Tab goes through the newest", u1 != null and u2 != null and u1 != u2 and Vector2(C.x, C.z).distance_to(world(u2)) < 5, "%s, %s" % [u1, u2]); C.vc = world(u2); C.vspan = 20000.0; await frames(8); await snap("roster_tab")
	var far: Array = mine.call().filter(func(e): return C.selectable(e) and e.dom == "ground"); C.sel = far; C.look(world(far[0]).x + 9000, world(far[0]).y + 9000, 700); await frames(8); await snap("roster_arrows"); C.sel = [far[0]]; await frames(3); await snap("roster_arrow1")
	# retire
	g.S.prog = true; g.S.size = 32; g.start(); A.close(); g.still = false; await frames(3); quiet(); await frames(2); var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.isl)[0]; g._origin(P.x, P.z); C.look(P.x, P.z, 500); var t1 := placed("tank", Vector3(40, 0, 30)); var t2 := placed("tank", Vector3(9000, 0, 60)); var tr_: Ent = placed("hmv", Vector3(-60, 0, 30)); g.live = g.ents.filter(func(e): return e.alive); var sol: Ent = g.make_unit("inf", 0, tr_.pos, 0); g.tr.board(sol, tr_); g.sup[0] = 100.0; var price: float = Map.meta.COST_OLD.tank
	t1.hp = t1.d.hp; t2.hp = t2.d.hp; for p in g.points: if p != P and g.ppos(p).distance_to(t2.pos) < 1600: p.owner = 1
	C.sel = [t1]; var tick0: Array = g.tickets.duplicate(); ok("worth more at a flag", R.worth(t1) == roundi(price * .6) and R.worth(t2) == roundi(price * .3), "%d and %d of %d" % [R.worth(t1), R.worth(t2), price]); await tap(KEY_DELETE); await frames(2); ok("the first press only asks", t1.alive and C.bt.ret.text.begins_with("Sure"), C.bt.ret.text); await snap("roster_sure"); var cnt: int = g.tr.team_count(0); await tap(KEY_DELETE); ok("the second does it", not t1.alive and C.sel.is_empty() and g.sup[0] >= 100 + R.NEAR * price - 1 and g.tr.team_count(0) == cnt - 1 and g.tickets == tick0, "%d supply" % g.sup[0])
	C.sel = [t2]; C.bt.ret.pressed.emit(); await get_tree().create_timer(4.6).timeout; await frames(3); ok("the question goes away", t2.alive and R.ask == ""); C.bt.ret.pressed.emit(); C.sel = [t2, tr_]; await frames(3); C.bt.ret.pressed.emit(); ok("other units: asked again", t2.alive and tr_.alive); C.bt.ret.pressed.emit(); await frames(2); ok("passengers get out first", not t2.alive and not tr_.alive and sol.alive and sol.in_v == null)
	# upgrade
	var o := placed("tank", Vector3(60, 0, 40)); o.hp = o.d.hp; g.live = g.ents.filter(func(e): return e.alive); C.sel = [o]; C._refresh(); ok("nothing to upgrade to yet", C.bt.up.disabled and o.gen == 0); g.tech.give(0, "us:tank2" if g.tech.TREE.has("us:tank2") else "tank2", "us"); C._refresh(); ok("the modern tank is known", R.modern(o) and not C.bt.up.disabled)
	C.sel = [o]; C.patrol(); C._patrol(world(o)); var beat: float = o.ord.pat; g.sup[0] = 100.0; C.bt.up.pressed.emit(); await frames(2); ok("it says what it costs", C.bt.up.text == "Sure? −%d" % R.fee(o), C.bt.up.text); var fee: int = R.fee(o); C.bt.up.pressed.emit(); ok("handed in, on order", not o.alive and g.yard.coming(0, "tank") == 1 and absf(g.sup[0] - 100 + fee) < 1, "%d supply, %s" % [g.sup[0], g.yard.line()]); await sim(34); var m: Array = mine.call().filter(func(e): return e.type == "tank" and e.gen == 1); ok("the new one takes over the patrol", m.size() == 1 and m[0].ord.pat == beat and R.news[0].why == "upgrade", str(R.news[0].why)); g.sup[0] = 0.0; var o2 := placed("tank", Vector3(60, 0, 80)); o2.gen = 0; o2.hp = 1.0; C.sel = [o2]; C.upgrade(); C.upgrade(); ok("not without supply", o2.alive, H.msg_s)
	# in the list of units
	g.sup[0] = 100.0; C.sel = [o2]; await tap(KEY_O); await frames(3); A.bt.pat.pressed.emit(); await frames(2); A.vc = world(o2); A.span = 30000.0; A._send(Vector2.ONE * A.MAP / 2); ok("patrol from the list", o2.ord.get("pat", 0.0) > 0 and not A.beat, A.said); await frames(3); A.bt.up.pressed.emit(); await frames(3); await snap("roster_list"); A.bt.ret.pressed.emit(); A.bt.ret.pressed.emit(); ok("retired from the list", not o2.alive, A.said); A.close()
	for i in 3: g.still = false; await sim(1)
	C.unfollow(); g.S.empty = false; g.S.prog = false; g.yard.quick = true
func orders() -> void: # hold, patrol, orders that stay in force, what units do in Balanced: transport.gd
	var T = g.tr; var C = g.cmd; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); quiet(); await frames(12); g.set_process(false)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.isl)[0]; var R: Dictionary = g.points.filter(func(p): return p.owner == 1 and not p.isl)[0]; for p in g.points: if not p.isl and p.owner == 0 and Vector2(p.x - R.x, p.z - R.z).length() < Vector2(P.x - R.x, P.z - R.z).length(): P = p
	var sea := Vector2.INF; for q in Map.meta.SEA: if sea == Vector2.INF and g.ops.deep(Map.local(q[0], q[1])) and Map.height(q[0] + 2500, q[1]) < -12 and Map.height(q[0], q[1] + 2500) < -12 and Map.height(q[0] - 2500, q[1]) < -12: sea = Vector2(q[0], q[1])
	for e in g.ents: if not e.unit and e.team == 1: e.w = []; e.missiles = false; e.alive = not e.aux and e.type != "sam" # base defences would shoot the aircraft down
	var make := func() -> Array:
		quiet(); g._origin(P.x, P.z); var L := [placed("tank", Vector3(150, 0, 90)), placed("inf", Vector3(-120, 0, 60)), g.make_unit("heli", 0, Vector3(300, Map.gh(Vector3.ZERO) + 120, 0), 0), g.make_unit("ship", 0, Map.local(sea.x, sea.y), 0), g.make_unit("jet", 0, Vector3(0, Map.gh(Vector3.ZERO) + 1500, 0), 0)]; L[4].vel = L[4].fwd * L[4].speed
		var foe: Ent = g.make_unit("tank", 1, Vector3(4200, 0, 900), 0); foe.pos.y = Map.gh(foe.pos); foe.w = []; foe.extra = true; foe.hp = 1e9; foe.ord = T.order_at(foe.pos.x + Map.ox, foe.pos.z + Map.oz); g.step(.05); return L + [foe]
	var most := {tank = 25.0, inf = 25.0, heli = 700.0, ship = 200.0, jet = 27000.0}
	for au in 3: # an enemy in sight and 200 seconds in every setting
		C.set_auto(au); C.reinf = false; var L: Array = make.call(); var foe: Ent = L.pop_back(); C.sel = L.duplicate(); C.hold(); var c := L.map(world); var far := L.map(func(_u): return 0.0)
		for i in 4000:
			g.spotted[0][foe] = g.match_t + 9; for u in L: u.hp = u.d.hp * (.3 if i > 1000 and u.dom != "jet" else 1.0) # badly hit ones do not run away either
			g.step(.05); for k in L.size(): if L[k].op.is_empty(): far[k] = maxf(far[k], world(L[k]).distance_to(c[k])) # a jet may land to rearm
			if i % 400 == 0: await frames(1)
		ok("hold is hold in " + C.AUTON[au][0], range(L.size()).all(func(k): return L[k].alive and not L[k].ord.is_empty() and L[k].ord.keep and far[k] <= most[L[k].type]), str(range(L.size()).map(func(k): return "%s %d m%s%s" % [L[k].type, far[k], "" if L[k].alive else " lost", "" if L[k].ord.get("keep", false) else " no order"])))
		if au == 1: C._refresh(); ok("the list says so", C.doing(L[0])[0].begins_with("Holding"), str(C.doing(L[0]))); C.release(); g.step(.05); ok("Act freely ends it", L[0].ord.is_empty())
	for au in [1, 2]: # a place to go to
		C.set_auto(au); var L: Array = make.call(); var foe: Ent = L.pop_back(); foe.alive = false; foe.node.queue_free(); L = L.slice(0, 3); C.sel = L.duplicate(); var w := Vector2(P.x + 400, P.z + 200); C.order(w); for i in 6000: g.step(.05); if i % 400 == 0: await frames(1)
		if au == 1: ok("in Balanced they stay where they were sent", L.all(func(u): return not u.ord.is_empty() and world(u).distance_to(w) < 400), str(L.map(func(u): return "%s %d m, %s" % [u.type, world(u).distance_to(w), C.doing(u)[0]])))
		else: ok("in Free they go on after a while", L.all(func(u): return u.ord.is_empty()), str(L.map(func(u): return C.doing(u)[0])))
	C.set_auto(1); var L: Array = make.call(); var foe: Ent = L.pop_back(); foe.alive = false; foe.node.queue_free(); C.sel = L.duplicate(); C.patrol(); ok("Y asks for a place", C.armed == "patrol" and C.hint().begins_with("Patrol")); C.look(P.x, P.z, 1500); C.vspan = 20000.0; C._clamp_view(); C.mouse_at = C.tmap.position + C.tmap.size / 2; g.set_process(true); g.still = true; await frames(20); await snap("orders_patrol_aim"); g.still = false; g.set_process(false); C.mouse_at = Vector2.INF
	for u in L: var at := Vector2(P.x, P.z) if u.type != "ship" else sea; C.sel = [u]; C.armed = "patrol"; C._strike(at)
	var far := L.map(func(_u): return 0.0); var way := L.map(func(_u): return 0.0); var was := L.map(world); var mid := L.map(func(u): return Vector2(u.ord.x, u.ord.z)); var legs := {}
	for i in 12000:
		g.step(.05); for k in L.size(): var q := world(L[k]); way[k] += q.distance_to(was[k]); was[k] = q; legs[[k, L[k].ord.get("px", 0.0)]] = 1; if i > 2000 and L[k].op.is_empty() and (L[k].dom != "jet" or q.distance_to(mid[k]) < 30000 or far[k] > 0): far[k] = maxf(far[k], q.distance_to(mid[k]))
		if i % 400 == 0: await frames(1)
	ok("a patrol moves and stays in its area", range(L.size()).all(func(k): return L[k].alive and L[k].ord.pat > 0 and far[k] < L[k].ord.pat * 1.4 + (6000 if L[k].dom == "jet" else 800 if L[k].dom == "sea" else 100) and way[k] > L[k].ord.pat * 2), str(range(L.size()).map(func(k): return "%s %d m away at most, %.1f km, %d places" % [L[k].type, far[k], way[k] / 1000, legs.keys().filter(func(q): return q[0] == k).size()])))
	C.sel = L.slice(0, 3); g.set_process(true); g.still = true; C.look(P.x, P.z, 900); C.vspan = 9000.0; C._clamp_view(); await frames(30); await snap("orders_patrol"); g.still = false; g.set_process(false); ok("and is described", C.doing(L[0])[0].begins_with("On patrol near"), str(L.map(func(u): return C.doing(u)[0])))
	var n := "test%d" % OS.get_process_id(); C.sel = [L[1]]; C.hold(); g.save.write(n); g.save.load_game(n); DirAccess.remove_absolute(g.save.path(n)); g.set_process(false); var A: Array = g.live.filter(func(e): return e.unit and e.team == 0); for i in 200: g.step(.05)
	ok("a saved game keeps both", A.any(func(e): return e.type == "tank" and not e.ord.is_empty() and e.ord.pat > 0 and e.ord.has("px")) and A.any(func(e): return e.type == "inf" and not e.ord.is_empty() and e.ord.keep), "%d units" % A.size())
	# Balanced without orders: three guard, the others go to one flag and get there
	quiet(); C.set_auto(1); C.reinf = false; g._origin(P.x, P.z); var M := []; for i in 7: M.append(placed("tank", Vector3(i * 14 - 40, 0, 45)))
	for e in g.live: if e.team == 1 and e.unit: e.alive = false; e.node.queue_free()
	for i in 6000: g.step(.05); if i % 400 == 0: await frames(1)
	var stay: Array = M.filter(func(u): return is_same(u.post, P) and world(u).distance_to(Vector2(P.x, P.z)) < 45); var gone: Array = M.filter(func(u): return not is_same(u.goal_p, P)); ok("three guard the flag, the others move on", stay.size() == 3 and gone.size() == 4 and gone.all(func(u): return is_same(u.goal_p, gone[0].goal_p) and u.goal_p.owner != 0 or not u.post.is_empty()), str(M.map(func(u): return C.doing(u)[0])))
	var pos0 := stay.map(world); var to := gone.map(func(u): return u.goal_p.n); for i in 6000: g.step(.05); if i % 400 == 0: await frames(1)
	ok("guards stand still", range(stay.size()).all(func(k): return world(stay[k]).distance_to(pos0[k]) < 12), str(range(stay.size()).map(func(k): return "%.0f m" % world(stay[k]).distance_to(pos0[k]))))
	var F: Dictionary = g.points.filter(func(p): return p.n == to[0])[0]; for u in gone: if u.goal_p.n == F.n: u.pos = Map.local(F.x + randf_range(150, 300), F.z + randf_range(-60, 60)); u.pos.y = Map.gh(u.pos); u.last = u.pos; u.routed = false
	var taken := -1.0; for i in 6000: g.step(.05); if i % 400 == 0: await frames(1); if taken < 0 and F.owner == 0: taken = i * .05
	ok("the captured flag is guarded too", taken > 0 and T.guards(F, null) >= 2, "%s taken after %d s, %d guards, %s" % [F.n, taken, T.guards(F, null), str(gone.map(func(u): return C.doing(u)[0]))]); g.set_process(true)
func across() -> void: # ways across country that go over the bridges: bridges.gd
	var X = g.bri; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(0); quiet(); await frames(12); g.set_process(false)
	var rng := RandomNumberGenerator.new(); rng.seed = 11
	for far in [2500.0, 12000.0, 45000.0]:
		var n := 0; var need := 0; var before := 0; var after := 0; var longer := 0.0; var top := 0; var sum := 0; var road := 0
		while n < 150:
			var P: Dictionary = g.points[rng.randi() % g.points.size()]; var a := Vector2(P.x, P.z) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0, 9000); var b: Vector2 = a + Vector2.from_angle(rng.randf() * TAU) * far * rng.randf_range(.6, 1.4)
			if P.isl or [a, b].any(func(q): return Map.height(q.x, q.y) < 1 or Map.cell(q.x, q.y) & 16 == 0 or Map.river(q.x, q.y) > Map.NONE): continue
			n += 1; var l: Vector2 = X.leg(a, b); var t0 := Time.get_ticks_usec(); var q: Array = X.way(a, b, true); var dt := Time.get_ticks_usec() - t0; top = maxi(top, dt); sum += dt
			if l.x == 0: continue
			need += 1; before += int(l.x)
			var R: PackedFloat64Array = q[0]; var o := a; var L := 0.0; var f := 0
			for i in R.size() / 2 + 1: var c: Vector2 = Vector2(R[i * 2], R[i * 2 + 1]) if i * 2 < R.size() else b; L += o.distance_to(c); f += 0 if i < q[1].size() and q[1][i] == 1 else int(X.leg(o, c).x); o = c
			after += f; longer += L / a.distance_to(b); if R.size() / 2 > 30: road += 1
		print("SIM %.1f km: %d of %d ways meet rivers, %d fords before, %d now, %.2f times as long, %d by road, %.2f ms on average, %.1f ms at most" % [far / 1000, need, n, before, after, longer / maxi(1, need), road, sum / 1000.0 / n, top / 1000.0]); ok("hardly a river is forded at %d km" % (far / 1000), after < before * .35, "%d instead of %d" % [after, before])
	# one drives it, at the frame rate of a game
	var B := {}; for q in Map.br: if q.L > 40 and q.L < 160 and g.points.all(func(p): return Vector2(p.x, p.z).distance_to(q.a) > 2500) and X.leg(X._ends(q)[0] + Vector2(-q.d.y, q.d.x) * 900 - q.d * 500, X._ends(q)[0]) == Vector2.ZERO and X.leg(X._ends(q)[0] + Vector2(-q.d.y, q.d.x) * 900 - q.d * 500, X._ends(q)[1] + Vector2(-q.d.y, q.d.x) * 900 + q.d * 500).x == 1: B = q; break
	var s := Vector2(-B.d.y, B.d.x) * 900; var a: Vector2 = B.a + s - B.d * 500; var b: Vector2 = B.b + s + B.d * 500; g._origin(B.a.x, B.a.y)
	for ty in ["tank", "hmv", "inf"]:
		var u: Ent = post(ty, 0, Vector3.ZERO); u.pos = Map.local(a.x, a.y, Map.height(a.x, a.y)); u.last = u.pos; u.off = true; u.ord = g.tr.order_at(b.x, b.y); g.pick_goal(u); g.live.assign([u]); var tm := 0.0; var wet := 0.0; var over := false; var n := 0
		while tm < 900 and Vector2(u.pos.x + Map.ox - b.x, u.pos.z + Map.oz - b.y).length() > 30:
			n += 1; if n % 600 == 0: g.col.update(.01)
			g.ai_ground(u, 1.0 / 60); tm += 1.0 / 60; if X.wade(u) < 1: wet += 1.0 / 60
			over = over or Map.deck(u.pos) > Map.NONE
		var D := Vector2(u.pos.x + Map.ox - b.x, u.pos.z + Map.oz - b.y).length()
		ok("%s: over the bridge, then straight to the target" % ty, D <= 30 and over and wet < .5, "%d s, %.0f m left, %.1f s in the water, %d points" % [tm, D, wet, u.path.size() / 2]); u.alive = false; u.node.queue_free()
	# the preview shows the same way, the autopilot too, and a broken bridge makes everybody look again
	var u: Ent = post("tank", 0, Vector3.ZERO); u.pos = Map.local(a.x, a.y, Map.height(a.x, a.y)); u.off = true; g.live.assign([u]); g.still = true; u.ord = g.tr.order_at(b.x, b.y); g.pick_goal(u); var V: PackedVector2Array = g.cmd.way(u, b); ok("the line on the map leads over the bridge", V.size() >= 5, "%d points" % V.size()); g.still = false
	g.bri.lead(u); var k: int = u.path.size(); X._down(B); ok("a broken bridge makes it look for another way", k > 0 and not u.routed); g.bri.lead(u); ok("and it finds one", not range(u.path.size() / 2).any(func(i): return Vector2(u.path[i * 2], u.path[i * 2 + 1]).distance_to(B.a) < 1), "%d points" % (u.path.size() / 2)); X.mend(B)
	g.cmd.possess(u); g.guide.put(b.x, b.y); ok("the autopilot goes over the bridge", g.guide.path.size() >= 6 and g.guide.hard.size() * 2 == g.guide.path.size(), "%d points" % (g.guide.path.size() / 2)); g.cmd.unpossess(); g.set_process(true)
func rivers() -> void: # rivers, bridges, crossing without one, supplies: scripts/bridges.gd
	var X = g.bri; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(0); quiet(); await frames(12); g.set_process(false)
	var up := 0; var n := 0; var wide := [] # downhill, water over the bed, banks above the water
	for r in Map.riv:
		var p: PackedFloat64Array = r.p; for i in range(0, p.size() - 4, 4): n += 1; if p[i + 7] > p[i + 3] + .3: up += 1
	var under := 0; var m := 0; var flood := 0; for r in Map.riv: for i in range(4, r.p.size() - 8, 40):
		var q := Vector2(r.p[i], r.p[i + 1]); if Map.river(q.x, q.y) == Map.NONE or g.world.in_zone(q.x, q.y, 100): continue
		var l: float = r.p[i + 3]; m += 1; if Map.height(q.x, q.y) < l: under += 1
		var d := (Vector2(r.p[i + 4], r.p[i + 5]) - q).normalized(); var w := [0.0, 0.0]; for k in 2: var f := Vector2(d.y, -d.x) * (1 - 2 * k); while w[k] < 600 and Map.height(q.x + f.x * w[k], q.y + f.y * w[k]) < l: w[k] += 5
		wide.append(w[0] + w[1]); if l > .3: for k in 2: var f = Vector2(d.y, -d.x) * (1 - 2 * k) * (r.p[i + 2] + 4); if Map.height(q.x + f.x, q.y + f.y) < l - .3 and Map.river(q.x + f.x, q.y + f.y) == Map.NONE: flood += 1 # an edge in the open
	wide.sort(); ok("rivers flow downhill", up < n * .02, "%d of %d stretches rise" % [up, n]); ok("water in the channels", under > m * .93, "%d of %d, %d m wide on average" % [under, m, wide[wide.size() / 2]]); ok("water ends at the banks", flood < m * .03, "%d of %d" % [flood, m])
	# every bridge can be driven over
	var bad := []; var step := 0.0; for B in Map.br:
		for k in 2:
			var e: Vector2 = B.b if k else B.a; var f: Vector2 = -B.d if k else B.d; var y0: float = Map.height(e.x - f.x * 6, e.y - f.y * 6); var y1 := Map.deck_y(B, 0.0 if k == 0 else B.L); step = maxf(step, absf(y1 - y0)); if absf(y1 - y0) > 3.5: bad.append(X.name_of(B))
		for i in 9: var c: Vector2 = B.a.lerp(B.b, (i + .5) / 9); if Map.river(c.x, c.y) > Map.deck_y(B, B.L * (i + .5) / 9) - .8: bad.append("%s: water at %d/9" % [X.name_of(B), i]); break
	ok("bridges meet the road and clear the water", bad.is_empty(), "%d bridges, largest step %.1f m %s" % [Map.br.size(), step, str(bad.slice(0, 8))])
	X.recount(); for i in 5: X.update(.05)
	var B: Dictionary = Map.br[0]; for q in Map.br: if q.L > 140 and q.L < 220 and X.feed[0].has(q.id) and g.points.all(func(p): return Vector2(p.x, p.z).distance_to(q.a) > 900): B = q; break
	print("SIM bridge ", X.name_of(B), X.place(B), " %d m, feeds %s" % [B.L, X.feed[0].get(B.id, 0)])
	# a tank drives over it, along the road
	var drive := func(ty: String, secs: float) -> Array:
		var u: Ent = post(ty, 0, Vector3.ZERO); var a: Vector2 = B.a - B.d * 45; var b: Vector2 = B.b + B.d * 45; g._origin(B.a.x, B.a.y); u.pos = Map.local(a.x, a.y, Map.height(a.x, a.y)); u.yaw = atan2(B.d.x, B.d.y); u.goal = Map.local(b.x, b.y); u.routed = true; u.path = PackedFloat64Array(); var low := 1e9; var tm := 0.0; g.live.assign([u])
		while tm < secs and Vector2(u.pos.x - u.goal.x, u.pos.z - u.goal.z).length() > 25:
			g.drive(u, .05, false, 1.0, true); tm += .05; var s = (Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - B.a).dot(B.d); if s > 10 and s < B.L - 10: low = minf(low, u.pos.y - Map.river(u.pos.x + Map.ox, u.pos.z + Map.oz))
		var d := Vector2(u.pos.x - u.goal.x, u.pos.z - u.goal.z).length(); if d <= 25: u.alive = false; u.node.queue_free()
		return [d <= 25, tm, low, u]
	var r0: Array = drive.call("tank", 90.0); ok("a tank drives over the bridge", r0[0] and r0[2] > 1, "%d s, at least %.1f m above the water" % [r0[1], r0[2]])
	var md: Vector2 = X.mid(B); view_at(md.x, md.y, 150, atan2(B.d.x, B.d.y) + 1.1, .3); X._draw(); g.cmd.hide(); g.hud.hide(); await settle(90); await snap("river_bridge"); view_at(md.x, md.y, 900, atan2(B.d.x, B.d.y) + .8, .45); await settle(60); await snap("river_far"); view_at(md.x, md.y, 9000, .6, .5); await settle(60); await snap("river_high")
	# the crosshair and shells stop at it
	var c := X.where(B) as Vector3; var hit: Dictionary = X.shot(c + Vector3(0, 30, 0), c - Vector3(0, 30, 0)); ok("shots hit the deck", not hit.is_empty() and absf(hit.at.y - c.y) < 2.5, str(hit.get("at", ""))); var tr: float = X.ray(c + Vector3(0, 100, 0), Vector3.DOWN, 1000.0); ok("the crosshair rests on it", absf(tr - 100) < 3, "%.1f" % tr)
	# two heavy bombs bring it down
	var W: Dictionary = g.W.mk84 if g.W.has("mk84") else {}; for k in g.W: if W.is_empty() and g.W[k].k == "bomb" and g.W[k].dmg >= 1500 and g.W[k].dmg < 2000: W = g.W[k]
	var foe: Ent = post("tank", 1, Vector3.ZERO); foe.pos = Vector3(c.x, 0, c.z) + Vector3(B.d.x, 0, B.d.y) * 12; foe.pos.y = Map.stand(foe.pos + Vector3(0, c.y - 1, 0)); var y0: float = foe.pos.y; g.live.assign([foe]); var bombs := 0
	while B.up and bombs < 9: bombs += 1; g.impact({w = W, pos = c, vel = Vector3.DOWN * 200, owner = null, team = 0, tgt = null, city = null, dead = false}, null, "bridge", B)
	ok("two or three heavy bombs destroy it", not B.up and bombs in [2, 3], "%d × %s" % [bombs, W.n]); ok("the tank on it goes down too", foe.hp < foe.d.hp * .5 or not foe.alive); g.ground_move(foe, .05); ok("and is in the river", not foe.alive or foe.pos.y < y0 - .8, "%.1f m lower" % (y0 - foe.pos.y)); foe.alive = false; foe.node.queue_free()
	view_at(md.x, md.y, 150, atan2(B.d.x, B.d.y) + 1.1, .3); X._draw(); await settle(20); await snap("river_down")
	var r1: Array = drive.call("tank", 600.0); ok("without it tanks still get across, slowly", r1[0] and r1[1] > r0[1] * 4, "%d s instead of %d" % [r1[1], r0[1]]); var r2: Array = drive.call("inf", 700.0); ok("soldiers swim", r2[0], "%d s" % r2[1])
	# supplies
	for i in 5: X.update(.05)
	var s0: Dictionary = X.share.duplicate(); print("SIM shares with one bridge down ", s0)
	X.mend(B); for i in 5: X.update(.05)
	ok("everything arrives when all bridges stand", g.points.all(func(p): return X.share.get(p.n, 1.0) > .99), str(X.share)); var t0 := Time.get_ticks_usec(); X._reach(0, false); print("SIM one road search %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	for k in 2:
		var need := {} # how many bridges have to fall until a flag gets less than half
		for p in g.points:
			if p.owner != k: continue
			var cut := []
			while cut.size() < 9:
				for i in 5: X.update(.05)
				if X.share.get(p.n, 1.0) < .5: break
				var R: Dictionary = X.roads.get(p.n, {}); if R.is_empty(): cut = range(99); break
				var w: Array = X._to(X._now[k], R, false); var N: int = w[1]; var F := []; for i in Map.re[R.e].get("br", {}): var Q: Dictionary = Map.br[Map.re[R.e].br[i]]; if (Q.s1 < R.s) == (N == Map.re[R.e].a): F.append(Q.id)
				while N >= 0 and X._now[k][1][N] >= 0: var E: Dictionary = Map.re[X._now[k][1][N]]; F.append_array(E.get("br", {}).values()); N = E.b if E.a == N else E.a
				F = F.filter(func(i): return Map.br[i].up); if F.is_empty(): cut = range(99); break
				X._down(Map.br[F[0]]); cut.append(F[0])
			need[p.n] = cut.size() if cut.size() < 90 else -1; for b in Map.br: if not b.up: X.mend(b)
			for i in 5: X.update(.05)
		print("SIM side %d: bridges to destroy until less than half arrives (-1: no river on the way) %s" % [k, need])
	# rebuilding, saving
	X._down(B); B.fix = 5.0; B.quiet = 0.0; for i in 30: X.update(1.0)
	ok("no work under fire", not B.up); var sv: Array = X.pack(); for i in 30: X.update(1.0)
	ok("engineers rebuild it", B.up and is_equal_approx(B.hp, X.most(B))); X.unpack(sv); ok("a broken bridge is saved", not B.up and absf(B.fix - 5) < .1, str(sv)); X.mend(B)
	var u: Ent = post("bomber", 1, Vector3.ZERO); u.pos = X.where(B) + Vector3(15000, 3000, 0); var got := 0; for i in 60: var q: Array = X.target(u); if not q.is_empty() and q[1].type == "bridge": got += 1
	ok("enemy bombers know the bridges that feed us", got > 0 or X.feed[0].is_empty(), "%d of 60" % got); var e: Ent = X.proxy(B, 0); g.damage(e, 1e5, u); ok("a guided bomb brings it down", not B.up and not e.alive); X.mend(B)
	# defences at a bridge
	g.set_process(true); g.cmd.show(); g.hud.show(); g.S.prog = true; g.start(); g.cmd.set_auto(0); await frames(12); g.tech.give(0, "ciws") if Map.meta.FORT.ciws.tech == "ciws" else g.tech.give(0, Map.meta.FORT.ciws.tech); g.sup[0] = 9999.0; X.recount(); for i in 5: X.update(.05)
	var F = g.fort; F.auto = [false, false]; var held: Array = X.held(0); ok("bridges on our supply roads are ours", held.size() > 0 and held.size() < 60, "%d, Red has %d" % [held.size(), X.held(1).size()]); var P: Dictionary = held[0]; var S: Dictionary = F.post(0, P); var s: Vector2 = F.spot(0, "ciws", S)
	ok("a gun finds room at the bridge", s != Vector2.INF and F.start(0, "ciws", s.x, s.y), P.n); for i in 400: F.update(1.0)
	ok("it is built and guards the bridge", F.built(F.post(0, P)).size() == 1 and Vector2(P.x, P.z).distance_to(s) < F.POST, "%d m away" % Vector2(P.x, P.z).distance_to(s)); g.hud.fort.toggle(); await frames(4); g.hud.fort.show(F.post(0, P)); await frames(20); ok("defences window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.fort.box.get_rect()), str(g.hud.fort.box.get_rect())); await snap("river_fort"); g.hud.fort.toggle()
	var sv2: Dictionary = F.pack(); F.unpack(sv2) if false else null; ok("saved with its bridge", sv2.built.any(func(q): return q[3] == P.n and q[4])); P.owner = 1; for i in 3: F.update(1.0)
	ok("it falls with the bridge", not F.posts[0].has(P.n)); g.S.prog = false
func bridge() -> void: # every bridge, both ways, at the frame rates of a real PC: by the AI driver along the road and by the player holding W
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(0); quiet(); await frames(12); g.set_process(false); var bad := {}; var n := 0; var shard := -1; for a in OS.get_cmdline_user_args(): if a.begins_with("--case="): shard = int(a.substr(7)) # 0 to 3: a quarter each
	for fps in [60.0, 144.0]:
		for B in Map.br:
			if fps > 100 and B.id % 6 or shard >= 0 and B.id % 4 != shard: continue
			for way in 2: for who in 2:
				var a: Vector2 = B.b if way else B.a; var b: Vector2 = B.a if way else B.b; var f: Vector2 = -B.d if way else B.d; var ty: String = ["tank", "hmv"][B.id % 2]; n += 1
				var A := a - f * 40; var Z := b + f * 40; g._origin(a.x, a.y); var p := Map.local(A.x, A.y); if Map.wet(p) and fps < 100 and who == 0: print("NOTE wet 40 m before ", B.id)
				p.y = Map.gh(p); var u: Ent = g.make_unit(ty, 0, p, atan2(f.x, f.y)); u.extra = true; g.live.assign([u]); u.goal = Map.local(Z.x, Z.y); u.routed = true; u.path = PackedFloat64Array(); var t := 0.0; var most: float = (B.L + 80) / u.d.spd * 1.6 + 12; var low := 1e9
				while t < most and (Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - b).dot(f) < 12:
					var dt: float = 1.0 / fps; t += dt
					if who == 0: g.drive(u, dt, false, 1.0, true)
					else: u.speed += (u.d.spd - u.speed) * minf(1, dt * 1.2); u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * u.speed; g.ground_move(u, dt)
					var s: float = (Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - B.a).dot(B.d); if s > 8 and s < B.L - 8: low = minf(low, u.pos.y - Map.deck_y(B, s))
				if t >= most or low < -.3: bad["%d %s %s %d" % [B.id, "back" if way else "there", ["driver", "player"][who], fps]] = "%.0f of %.0f m, %.1f m from the deck" % [(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - a).dot(f), B.L, low]
				u.alive = false; u.node.queue_free(); g.ents.erase(u)
			if B.id % 20 == 0: await get_tree().process_frame
	ok("vehicles get over every bridge, both ways", bad.is_empty(), "%d of %d runs failed %s" % [bad.size(), n, str(bad).left(1500)]); g.live.clear()
func _fly_one(f: String, ty: String, gen: int) -> Dictionary: # what one plane really does with the flight rules, measured near the ground
	var u: Ent = g.make_unit(ty, 0, Vector3.ZERO, 0.0, false, gen, f); u.extra = true; u.op = {}; u.gnd = false; u.is_player = true; var d: Dictionary = u.d; var R := {n = d.n, f = f, ty = ty, gen = gen}; var H := 2000.0
	var put := func(v: float) -> void: u.pos = Vector3(0, H, 0); u.fwd = Vector3(0, 0, 1); u.speed = v; u.yaw = 0.0; u.throttle = 1.01; u.vel = u.fwd * v
	var level := func(dt := .05) -> void: g.fly(u, Vector3(u.fwd.x, 0, u.fwd.z).normalized(), dt); u.pos = Vector3(0, H, 0)
	put.call(d.spd * .8); var t := 0.0
	while u.speed < d.spd * 1.1 and t < 200: level.call(); t += .05
	R.acc = d.spd * .3 / t; for i in 2500: level.call(.12)
	R.top = u.speed; u.throttle = 1.0; for i in 2500: level.call(.12)
	R.dry = u.speed; put.call(d.spd * .5); u.throttle = .4; R.brk = 0.0; put.call(d.spd); u.throttle = 0.0; t = 0.0
	while u.speed > d.spd * .7 and t < 100: level.call(); t += .05
	R.stop = t; var best := 0.0 # climbing without losing speed
	for a in range(2, 64, 2):
		put.call(d.spd); var up: float = sin(deg_to_rad(a)); var v0 := 0.0
		for i in 800: g.fly(u, Vector3(0, up, cos(deg_to_rad(a))), .05); u.pos = Vector3(0, H, 0); if i == 600: v0 = u.speed
		if u.speed > v0 - .3 and u.speed > d.minSpd * 1.3: best = maxf(best, u.vel.y)
	R.climb = best; R.inst = 0.0; R.sus = 0.0; R.gs = 0.0
	for v in range(int(d.minSpd), int(d.maxSpd), 5): u.speed = v; var r: float = g.turn_rate(u); if r > R.inst: R.inst = r; R.gi = r * v / 9.81
	put.call(d.fly.cor * 1.05); var a0 := 0.0; var v1 := u.speed; t = 0.0
	while a0 < TAU and t < 200: var w0 := u.yaw; g.fly(u, Vector3(cos(u.yaw), 0, -sin(u.yaw)), .05); u.pos = Vector3(0, H, 0); a0 += absf(angle_difference(w0, u.yaw)); t += .05
	R.lost = v1 - u.speed; R.circle = t
	for i in 2000: var w1 := u.yaw; g.fly(u, Vector3(cos(u.yaw), 0, -sin(u.yaw)), .05); u.pos = Vector3(0, H, 0); if i > 1400: R.sus += absf(angle_difference(w1, u.yaw)) / (.05 * 599)
	R.gs = u.gs; u.is_player = false; u.alive = false; u.node.queue_free(); return R
func _case() -> int: # --case=n, else -1
	for a in OS.get_cmdline_user_args(): if a.begins_with("--case="): return int(a.substr(7))
	return -1
func hold_key(k: Key, down: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; Input.parse_input_event(e)
func hold_btn(b: MouseButton, down: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = down; Input.parse_input_event(e)
func airborne(ty: String, h: float) -> Ent: # the player in a plane that is already flying
	g.spawn_sel = at("Sa Kaeo"); g.deploy(ty); await frames(8); var u: Ent = g.player
	g.ops.lift(u, h); g.ops.fill(u); u.speed = u.d.spd; u.vel = u.fwd * u.speed; g.pil.ahead(u); await frames(2); return u
func pilot() -> void: # the player's plane, target lock, autopilot, bomb sight, rocket sight and data link: scripts/pilot.gd, rockets.gd. Cases 0 to 7 can run at the same time
	var C := _case(); g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet()
	if C in [-1, 0]: await _pilot_fly()
	if C in [-1, 1]: await _pilot_auto()
	if C in [-1, 2]: await _pilot_lock()
	if C in [-1, 3]: await _pilot_bomb()
	if C in [-1, 4]: await _pilot_link()
	if C in [-1, 5]: await _pilot_kam()
	if C in [-1, 6]: await _pilot_map()
	if C in [-1, 7]: await _pilot_rockets()
func _pilot_fly() -> void:
	g.set_process(false); var L = g.pil; var dt := 1.0 / 60; var slow := []; var shaky := []; var low := []
	for q in [["us", "jet_old", 0], ["us", "lfgt", 1], ["us", "cas", 1], ["us", "bomber", 1], ["cn", "lfgt", 1], ["ru", "hfgt", 1], ["ru", "jet_old", 0], ["us", "cas_old", 0], ["us", "cargo", 1]]:
		var ty: String = q[1].replace("_old", ""); var u: Ent = g.make_unit(ty, 0, Vector3(0, 3000, 0), 0, false, q[2], q[0]); u.extra = true; u.op = {}; u.gnd = false; u.is_player = true
		var set_ := func() -> void: u.pos = Vector3(0, 3000, 0); u.fwd = Vector3(0, 0, 1); u.yaw = 0; u.roll = 0; u.nz = 1; L.bank = 0; u.speed = u.d.spd; u.throttle = .75; u.vel = u.fwd * u.speed
		var R := []
		for old_ in [true, false]:
			set_.call(); var t := 0.0; var turned := 0.0; var v0 := u.speed; var gm := 0.0; var y0 := u.pos.y; var b45 := 0.0
			while turned < PI and t < 90:
				var w := u.yaw; var des := Vector3(sin(u.yaw + 1.5), clampf((3000 - u.pos.y) * .002, -.2, .2), cos(u.yaw + 1.5)).normalized()
				if old_: g.fly(u, des, dt)
				else: L.fly(u, des, L.throttle(u, 0, false, dt), 0, dt)
				turned += angle_difference(w, u.yaw); t += dt; gm = maxf(gm, u.gs); if b45 == 0 and absf(u.roll) > PI / 4: b45 = t
			R.append([t, (v0 - u.speed) * 3.6, gm, u.pos.y - y0, b45])
		print("SIM %-26s half circle: before %4.1f s, %4.0f km/h lost · now %4.1f s, %4.0f km/h lost, %.1f G, 45 deg of bank after %.2f s, height %+.0f m" % [u.d.n, R[0][0], R[0][1], R[1][0], R[1][1], R[1][2], R[1][4], R[1][3]])
		if R[1][1] < 25: slow.append("%s %.0f" % [u.d.n, R[1][1]])
		if absf(R[1][3]) > 450: low.append("%s %.0f m" % [u.d.n, R[1][3]])
		set_.call(); var goal := Vector3(sin(.35), .08, cos(.35)).normalized(); var worst := 0.0; var rmax := 0.0 # onto a point 20 degrees to the side, then steady
		for i in 60 * 16:
			L.fly(u, goal, L.throttle(u, 0, false, dt), 0, dt)
			if i > 60 * 11: worst = maxf(worst, u.fwd.angle_to(goal)); rmax = maxf(rmax, absf(u.roll))
		if worst > .012 or rmax > .12: shaky.append("%s %.2f deg off, %.1f deg of roll" % [u.d.n, rad_to_deg(worst), rad_to_deg(rmax)])
		set_.call(); u.speed = u.d.minSpd * .8; u.throttle = 1.0; for i in 60 * 60: L.fly(u, Vector3(0, .02, 1).normalized(), L.throttle(u, 0, false, dt), 0, dt)
		if u.speed < u.d.minSpd * 1.05: shaky.append("%s stays slow, %.0f m/s" % [u.d.n, u.speed])
		set_.call(); for i in 40: L.fly(u, u.fwd, L.throttle(u, 0, false, dt), 1, dt)
		if u.roll < .15: shaky.append("%s does not roll by hand" % u.d.n)
		u.is_player = false; u.alive = false; u.node.queue_free()
	ok("a hard turn costs speed", slow.is_empty(), str(slow)); ok("a level turn stays level", low.is_empty(), str(low)); ok("the nose settles on the crosshair with level wings", shaky.is_empty(), str(shaky)); g.set_process(true)
	var p: Ent = await airborne("jet", 1200); g.cam_yaw = p.yaw + 1.0; g.cam_pitch = .1; await frames(50); ok("it banks into the turn", absf(p.roll) > .5, "%.0f deg" % rad_to_deg(p.roll)); await snap("pilot_turn"); g.redeploy(); await frames(2)
func _pilot_auto() -> void:
	for ty in ["jet", "bomber"]:
		var u: Ent = await airborne(ty, 900); g.guide.clear(); var y0: float = atan2(u.fwd.x, u.fwd.z); var h0: float = u.pos.y; await tap(KEY_K); ok(ty + ": K keeps course and height", not g.pil.hold.is_empty() and u.op.is_empty()); g.cam_pitch = -1.2; g.cam_yaw += 2.0
		await sim(40); ok(ty + ": still on course", absf(angle_difference(y0, u.yaw)) < .03, "%.1f deg off, height %+.0f m, %d km/h" % [rad_to_deg(angle_difference(y0, u.yaw)), u.pos.y - g.pil.hold.alt, u.speed * 3.6]); ok(ty + ": same height, or higher over hills", u.pos.y > h0 - 40 and absf(u.pos.y - maxf(g.pil.hold.alt, g.pil._floor(u))) < 150); await snap("pilot_hold_" + ty)
		hold_key(KEY_D, true); await frames(3); await sim(4); hold_key(KEY_D, false); await frames(3); await sim(14); ok(ty + ": D changes the course to the right", angle_difference(y0, u.yaw) < -.8, "%.0f deg" % rad_to_deg(angle_difference(y0, u.yaw)))
		g.cam_pitch = -1.3; var h1: float = u.pos.y; await tap(KEY_K); ok(ty + ": K again gives control", g.pil.hold.is_empty() and g.cam_pitch > 0); await sim(8); ok(ty + ": and it does not dive", u.alive and u.pos.y > h1 - 60, "%+.0f m" % (u.pos.y - h1))
		hold_key(KEY_SHIFT, true); await frames(2); await tap(KEY_K); hold_key(KEY_SHIFT, false); ok(ty + ": Shift+K lands", u.op.get("st", "") == "inb"); await sim(20); g.cam_pitch = -1.2; h1 = u.pos.y; await tap(KEY_K); ok(ty + ": K stops the landing", u.op.is_empty()); await sim(6); ok(ty + ": in the air, not on the ground", u.alive and not u.gnd and u.pos.y > h1 - 80, "%+.0f m, throttle %.1f" % [u.pos.y - h1, u.throttle])
		g.guide.put(u.pos.x + Map.ox + 9000, u.pos.z + Map.oz); await tap(KEY_K); ok(ty + ": with a marker it flies there", g.pil.hold.mark); var d0 := 1e9
		for i in 60: await sim(1.0); d0 = minf(d0, Vector2(u.pos.x + Map.ox - g.guide.mark.x, u.pos.z + Map.oz - g.guide.mark.z).length())
		ok(ty + ": and gets there", d0 < 3600, "%.0f m" % d0); g.redeploy(); await frames(2)
func _pilot_lock() -> void:
	g.S.fb = "us"; var u: Ent = await airborne("cas", 700); g.set_process(false); var e := post("tank", 1, u.pos + u.fwd * 5000); e.w = []; g.cam_yaw = u.yaw; g.cam_pitch = -.12; g.live.append(e); g.spotted[0].erase(e); g.update_camera(0); g.pil.key(); ok("an enemy nobody sees cannot be locked", g.pil.pin == null)
	g.spotted[0][e] = g.match_t + 100; g.set_process(true); await frames(2); g.cam_dir = (e.center() - g.cam.position).normalized(); await tap(KEY_CTRL); ok("Ctrl locks the tank at the crosshair", g.pil.pin == e)
	await frames(3); await snap("pilot_lock"); g.cam_yaw += .3; await sim(2.5); ok("the lock stays when the crosshair moves away", g.lock_c == e and g.lock_ok, g.pil.why); var mi: int = range(u.w.size()).filter(func(i): return u.w[i].lock == "ground")[0]; await snap("pilot_lock2")
	var hp0: float = e.hp; ok("the missile goes for it", not g.pil.blocks(u, u.w[mi]) and g.fire(u, mi, g.aim, g.lock_c) and g.projs[-1].tgt == e, u.w[mi].n); for i in 30: g.spotted[0][e] = g.match_t + 100; await sim(1.0); if e.hp < hp0 or not e.alive: break
	ok("and hits", e.hp < hp0 or not e.alive, "%.0f of %.0f left" % [e.hp, hp0]); await tap(KEY_CTRL); g.pil.pin = null; g.redeploy(); await frames(2)
	# guns of planes against tanks: passes from 1,400 m down to 350 m with the gun sight, nose on the marked point
	var weak := []
	for q in [["us", "jet_old", 0], ["cn", "jet_old", 0], ["ru", "jet_old", 0], ["us", "jet", 1], ["ru", "cas", 1], ["us", "cas", 1]]:
		for gen in [0, 1]:
			var P := []
			for on in [false, true]:
				var ty: String = q[1].replace("_old", ""); var j: Ent = g.make_unit(ty, 0, Vector3(0, 3000, 0), 0, false, q[2], q[0]); j.extra = true; j.op = {}; j.gnd = false; var t: Ent = g.make_unit("tank", 1, Vector3(0, 2500, 0), 1.0, false, gen, "ru"); t.w = []; t.extra = true; g.set_process(false); var st: float = j.w[0].get("strafe", 1.0); if not on: j.w[0].strafe = 1.0
				var n := 0; var first := 0.0; j.is_player = true
				while t.alive and n < 12:
					n += 1; j.pos = t.pos + Vector3(0, 380, -1350); j.ammo[0] = int(j.w[0].mag); j.rel[0] = 0; g.pil.pin = t; g.live.assign([j, t]); g.grid.clear(); g.grid[Vector2i(floori(t.pos.x / 800), floori(t.pos.z / 800))] = [t]
					while j.pos.distance_to(t.pos) > 350 and t.alive:
						var a: Vector3 = g.pil.lead(j.pos, j.vel, j.w[0].spd); j.fwd = (a - j.pos).normalized(); j.speed = j.d.spd * .8; j.vel = j.fwd * j.speed; j.pos += j.vel / 60; j.yaw = atan2(j.fwd.x, j.fwd.z); j.node.position = j.pos; j.node.basis = Basis.looking_at(-j.fwd); j.cool[0] -= 1.0 / 60
						if j.cool[0] <= 0 and j.pos.distance_to(t.pos) < j.w[0].rng: g.fire(j, 0, g.pil.point(j, 0, j.pos + j.fwd * 800), null)
						g.upd_projs(1.0 / 60)
					for i in 60: g.upd_projs(1.0 / 60)
					if n == 1: first = (t.d.hp - t.hp) / t.d.hp
				P.append([n if not t.alive else 99, first * 100]); j.w[0].strafe = st; j.is_player = false; g.pil.pin = null; for z in [j, t]: z.alive = false; z.node.queue_free()
				if on: print("SIM gun of the %-18s against %-8s %4.0f hp: before %3.0f%% a pass, %s · now %3.0f%% a pass, %s" % [j.d.n, t.d.n, t.d.hp, P[0][1], "destroyed after %d" % P[0][0] if P[0][0] < 99 else "never in 12 passes", P[1][1], "destroyed after %d" % P[1][0] if P[1][0] < 99 else "never in 12 passes"])
			if P[1][0] > 4: weak.append("%s %d" % [q[1], gen])
	ok("the gun of every plane can destroy a tank", weak.is_empty(), str(weak)); g.set_process(true)
func _pilot_bomb() -> void:
	g.S.fb = "us"; g.set_process(false); var off := []; var u: Ent = g.make_unit("jet", 0, Vector3.ZERO, 0, false, 0, "us"); u.extra = true; u.op = {}; u.gnd = false; var bi: int = g.pil.bomb(u); g.live.clear(); g.grid.clear()
	for h in [300.0, 1200.0, 5000.0]: for y in [-.6, 0.0, .3]:
		u.fwd = Vector3(0, y, sqrt(1 - y * y)); u.speed = 230; u.vel = u.fwd * 230; u.pos = Vector3(0, Map.ghw(Vector3.ZERO) + h, 0); u.node.position = u.pos; u.cool[bi] = 0; u.ammo[bi] = 5; u.rel[bi] = 0; var I: Dictionary = g.pil.impact(u); g.fire(u, bi, Vector3.ZERO, null); var p: Dictionary = g.projs[-1]; while g._step_proj(p, 1.0 / 60): pass
		off.append(roundi(Vector2(p.pos.x - I.at.x, p.pos.z - I.at.z).length())); g._free_proj(p); g.projs.clear()
	ok("the bomb lands in the circle", off.max() < 20, "metres off: %s" % str(off)); u.alive = false; u.node.queue_free(); g.set_process(true)
	u = await airborne("sbomb", 1500); var e := post("tank", 1, u.pos + u.fwd * 6500); e.w = []; g.spotted[0][e] = g.match_t + 200; g.pil.take(e); await tap(KEY_4); ok("4 opens the bomb sight", g.pil.sight and not g.pil.hold.is_empty()); await sim(2); await frames(4); await snap("bomb_sight"); bi = g.pil.bomb(u); var hp0: float = e.hp; hold_btn(MOUSE_BUTTON_LEFT if bi == 0 else MOUSE_BUTTON_RIGHT, true); await frames(2); var early: int = u.ammo[bi]; await sim(3); ok("not dropped too early", u.ammo[bi] == early or g.projs.any(func(p): return p.w.k == "bomb"), "")
	for i in 60:
		g.spotted[0][e] = g.match_t + 200; await sim(.5); if u.ammo[bi] < early and i % 4 == 0 and shots != "" and not e.alive: break
	hold_btn(MOUSE_BUTTON_LEFT if bi == 0 else MOUSE_BUTTON_RIGHT, false); await sim(16); ok("held over a locked tank the bombs hit it", e.hp < hp0 or not e.alive, "%.0f of %.0f left" % [e.hp, hp0]); if g.pil.sight: await tap(KEY_4)
	ok("4 closes it", not g.pil.sight); await frames(3); g.cam_pitch = -.25; await frames(6); await snap("bomb_ccip"); g.redeploy(); await frames(2)
func _pilot_rockets() -> void: # the rocket sight (5), fast forward on 1, 2, 3 and what the sights cost
	var R = g.rks; g.set_process(false); var kept := {}; for k in g.W: if g.W[k].k == "rocket": kept[k] = g.W[k].spread; g.W[k].spread = 0.0
	for q in [["heli", 70.0, 0.0], ["heli", 50.0, 1.57], ["heli", 70.0, -1.57], ["cas", 200.0, .1]]: # speed, and how far from its nose it moves
		var plain := []; var sighted := []
		for far in [800.0, 1800.0, 3200.0]:
			for with_ in [false, true]:
				var u: Ent = g.make_unit(q[0], 0, Vector3(0, Map.ghw(Vector3.ZERO) + 250, 0), 0.0, false, 1, "us"); u.extra = true; u.op = {}; u.gnd = false; u.is_player = true; u.fwd = Vector3(0, -.05, 1).normalized(); u.vel = Vector3(sin(q[2]), 0, cos(q[2])) * q[1]; g.sync(u, 0); g.live.clear(); g.grid.clear()
				var i: int = R.gun(u); var to := Vector3(0, 0, far); to.y = Map.ghw(to); u.cool[i] = 0; g.fire(u, i, R.solve(u, u.w[i], to).at if with_ else to, null); var p: Dictionary = g.projs[-1]; var near := 1e9
				while g._step_proj(p, 1.0 / 60): near = minf(near, sqrt(g.seg_d2(p.pos - p.vel / 60, p.pos, to)))
				near = minf(near, p.pos.distance_to(to)); (sighted if with_ else plain).append(snappedf(near, .1)); g._free_proj(p); g.projs.clear(); u.alive = false; u.node.queue_free()
		print("SIM %s, %d m/s, %d deg beside its nose: metres off at 0.8, 1.8 and 3.2 km, crosshair %s, rocket sight %s" % [q[0], q[1], rad_to_deg(q[2]), str(plain), str(sighted)]); ok("the rockets land at the cross, " + q[0], sighted.max() < 5, str(sighted))
	g.set_process(true); g.spawn_sel = at("Sa Kaeo"); g.deploy("heli"); await frames(6); quiet(); var u: Ent = g.player; u.hp = 1e6; u.pos.y = Map.gh(u.pos) + 220; u.gnd = false; await frames(3); await tap(KEY_4); ok("4 without bombs says so", "No bombs" in g.hud.msg_s and not g.pil.sight, g.hud.msg_s)
	await tap(KEY_5); await frames(3); ok("5 opens the rocket sight", R.active() and g.cam.fov < g.opt.v.fov - 20, "%.0f degrees" % g.cam.fov)
	var e := post("tank", 1, u.pos + Vector3(sin(g.cam_yaw), 0, cos(g.cam_yaw)) * 1700); e.w = []; e.hp = 1e6; var hp0: float = e.hp; var i: int = R.gun(u); var side := Vector3(cos(g.cam_yaw), 0, -sin(g.cam_yaw))
	var aim := func() -> void: # like a player who keeps the cross on the diamond
		g.spotted[0][e] = g.match_t + 99; g.spotted[1].erase(u); var v: Vector3 = (R.lead(u, u.w[i], e) - g.cam.position).normalized(); g.cam_yaw = atan2(v.x, v.z); g.cam_pitch = asin(v.y)
	var to: Vector3 = e.pos - side * 4000; e.ord = g.tr.order_at(to.x + Map.ox, to.z + Map.oz); e.ord.keep = true; e.off = true; g.pick_goal(e); e.goal = to; e.yaw = atan2(-side.x, -side.z); await sim(6); var v0 := 0.0; var s0 := 0.0
	hold_key(KEY_D, true); var t0: float = g.match_t; var n0: int = u.ammo[i]; var shot_ := false
	while g.match_t < t0 + 7:
		aim.call(); await frames(1)
		if not shot_ and g.match_t > t0 + 3: shot_ = true; await snap("rocket_sight"); v0 = Vector2(u.vel.x, u.vel.z).length(); s0 = Vector2(e.vel.x, e.vel.z).length(); hold_key(KEY_E, true)
	n0 -= u.ammo[i]; hold_key(KEY_E, false); hold_key(KEY_D, false); await sim(5); for k in kept: g.W[k].spread = kept[k] # until here they fly exactly where they are aimed, so that luck does not decide
	ok("flying sideways it hits a tank that drives", s0 > 4 and v0 > 20 and e.hp < hp0 - 200, "%.0f damage with %d rockets, helicopter %.0f m/s sideways, tank %.0f m/s" % [hp0 - e.hp, n0, v0, s0])
	g.shot = null; await frames(2); await tap(KEY_5); await frames(3); ok("5 closes it", not R.on and absf(g.cam.fov - g.opt.v.fov) < .1)
	for q in [[KEY_2, 2], [KEY_3, 4], [KEY_1, 1]]: await tap(q[0]); ok("key %s: %d times as fast" % [OS.get_keycode_string(q[0]), q[1]], g.cmd.speed == q[1]); await frames(3); if q[1] == 4: await snap("fast_forward")
	await tap(KEY_3); g.redeploy(); await frames(2); g.spawn_sel = at("Sa Kaeo"); g.deploy("tank"); ok("a new unit starts at normal speed", g.cmd.speed == 1); g.redeploy(); await frames(2)
	# what they cost
	u = await airborne("sbomb", 3000); var a := Time.get_ticks_usec(); for n in 200: g.pil.impact(u)
	var t1 := (Time.get_ticks_usec() - a) / 200.0; g.redeploy(); await frames(2); u = await airborne("cas", 900); await tap(KEY_5); await frames(3); ok("in a plane too", R.active()); await snap("rocket_sight_jet"); a = Time.get_ticks_usec(); for n in 200: R.solve(u, u.w[R.gun(u)], g.aim); R.target()
	print("SIM bomb sight %.3f ms a picture, rocket sight %.3f ms" % [t1 / 1000, (Time.get_ticks_usec() - a) / 200000.0]); await tap(KEY_5); g.redeploy(); await frames(2)
func _pilot_link() -> void:
	g.S.fb = "us"; var u: Ent = await airborne("jet", 2500); var E := []; for k in 4: var e := post("tank", 1, u.pos + u.fwd * (15000 + k * 5000) + Vector3(k * 700, 0, 0)); e.w = []; E.append(e)
	var mine := post("tank", 0, u.pos + u.fwd * 18000 + Vector3(-1500, 0, 0)); mine.w = []; g.cam_yaw = u.yaw; g.cam_pitch = -.08; g.set_process(false); g.live = g.ents.filter(func(q): return q.alive); for e in E: g.spotted[0].erase(e)
	g.update_camera(0); g.hud.queue_redraw(); await frames(2); ok("own units far away are drawn, unseen enemies are not", g.pil.shown == 1, str(g.pil.shown)); for i in 3: g.spotted[0][E[i]] = g.match_t + 100
	g.hud.queue_redraw(); await frames(2); ok("enemies another unit sees are drawn, the hidden one is not", g.pil.shown == 4, str(g.pil.shown)); await snap("link"); g.set_process(true); g.redeploy(); await frames(2)
	# commander: following a missile still shows the units
	g.S.role = "command"; g.start(); g.cmd.set_auto(0); await frames(6); quiet(); var P: Vector3 = g.ppos(g.points[3]); g._origin(P.x + Map.ox, P.z + Map.oz); P = g.ppos(g.points[3]); var a := post("tank", 0, P); a.w = []; var p: Dictionary = g._proj(g.W.toma, a, 0, P + Vector3(0, 1500, -9000), Vector3(0, 0, 250), "missile", 200); p.tpt = P + Vector3(0, 0, 30000); p.mx = 250.0; p.spd = 250.0; g.follow(p); await frames(12); ok("units are marked while the commander follows a missile", g.hud.labels.size() > 0 or g.pil.shown > 0, "%d far" % g.pil.shown); await snap("link_shot"); g.shot = null
func _pilot_kam() -> void: # kamikaze drone truck: the place is fixed at the launch; locked enemy, marker, crosshair, a building on the map
	g.spawn_sel = g.spawn_points(0)[0]; g.deploy("kam"); await frames(8); var u: Ent = g.player; if u == null: ok("kamikaze truck deploys", false); return
	var t := post("hmv", 1, u.pos + Vector3(9000, 0, 0)); t.w = []; g.spotted[0][t] = g.match_t + 900; g.guide.put(u.pos.x + Map.ox + 20000, u.pos.z + Map.oz); ok("the drone goes to the marker", g.pil.drone_aim(u, g.aim)[2] == "the marker on the map"); g.pil.take(t); ok("a locked enemy comes first", g.pil.drone_aim(u, g.aim)[1] == t); await frames(3); await snap("kam_lock")
	hold_btn(MOUSE_BUTTON_LEFT, true); await frames(3); hold_btn(MOUSE_BUTTON_LEFT, false); ok("launched at it", not g.drn.list.is_empty() and g.drn.list[-1].tgt == t); g.set_process(false)
	for e in g.drn.list: e.alive = false; e.node.queue_free()
	g.drn.list.clear(); t.alive = false; t.node.queue_free(); g.pil.pin = null
	# the time it needs, for both kinds of drone, near and far, launched ahead, sideways and backwards
	var off := []
	for ty in ["kam", "kamj"]: for dist in [3000.0, 9000.0, 25000.0]: for yaw in [0.0, 1.5, 3.1]:
		var o: Ent = g.make_unit(ty, 0, u.pos, 0.0, false, 1, "us"); o.extra = true; o.aim_yaw = yaw; var p := u.pos + Vector3(0, 0, dist); p.y = Map.ghw(p); var T: float = g.drn.eta(o, o.w[0], p); var s := 0.0
		if not g.drn.launch(o, o.w[0], p, null): ok("%s launches" % ty, false); continue
		var D: Ent = g.drn.list[-1]; g.live.clear(); while D.alive and s < 600: g.drn.step(D, .05); s += .05
		print("SIM %s %.0f km: ends %.0f m short, %.0f m above the ground there, aim point %.0f m higher, %.1f s late" % [ty, dist / 1000, Vector2(D.pos.x - p.x, D.pos.z - p.z).length(), D.pos.y - Map.ghw(D.pos), p.y - D.pos.y, s - T])
		off.append(snappedf(s - T, .1)); o.alive = false; o.node.queue_free()
	ok("it arrives when expected", off.all(func(q): return absf(q) < 1.0), "seconds late: %s" % str(off))
	# a truck that keeps its course is hit, one that turns off is not, and the drone never changes its place
	for turns in [false, true]:
		var e := post("hmv", 1, u.pos + Vector3(4000, 0, 0)); e.w = []; var hp0: float = e.hp; var v := Vector3(0, 0, 12); var at_ := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); e.vel = v; g.spotted[0][e] = g.match_t + 900; u.cool[0] = 0.0; u.rel[0] = 0.0; u.ammo[0] = 5; g.live.append(e)
		var lead_: float = g.drn.ahead(u, u.w[0], e).z - e.pos.z; ok("it is sent ahead of the truck", lead_ > 300, "%.0f m" % lead_); ok("fired", g.fire(u, 0, e.center(), e)); if g.drn.list.is_empty(): continue
		var D: Ent = g.drn.list[-1]; var a0 := Vector2(D.px.tpt.x + Map.ox, D.px.tpt.z + Map.oz); var moved := 0.0; var s := 0.0
		while D.alive and s < 200:
			g.step(.05); s += .05; if turns and s > 10: v = Vector3(12, 0, 0)
			at_ += Vector2(v.x, v.z) * .05; e.pos = Map.local(at_.x, at_.y); e.pos.y = Map.stand(e.pos); e.vel = v; g.spotted[0][e] = g.match_t + 900; if D.alive: moved = maxf(moved, a0.distance_to(Vector2(D.px.tpt.x + Map.ox, D.px.tpt.z + Map.oz)))
			if int(s * 20) % 40 == 0: await get_tree().process_frame
		var gap := D.pos.distance_to(e.pos); var P := Vector2(D.pos.x + Map.ox, D.pos.z + Map.oz); print("SIM %.1f s, planned %.1f s, ended %.0f m from the place, truck %.0f m from it, %s %s" % [s, lead_ / 12, P.distance_to(a0), at_.distance_to(a0), g.shot.txt if g.shot != null and g.shot.has("txt") else "", g.drn.stats]); ok("the place stays as it was at the launch", moved < 1, "%.1f m" % moved)
		if turns: ok("a truck that turned off is missed", e.alive and e.hp == hp0, "%.0f m away" % gap)
		else: ok("a truck that kept its course is hit", not e.alive or e.hp < hp0, "%.0f m away" % gap)
		if e.alive: e.alive = false; e.node.queue_free()
	g.set_process(true); g.redeploy(); await frames(2)
func _pilot_map() -> void: # a building picked on the big map, close up and from far out
	g.spawn_sel = g.spawn_points(0)[0]; g.deploy("kam"); await frames(8); var u: Ent = g.player; g.set_process(false)
	var hq: Ent = g.near_st(1, "hq", u.pos); var S: Dictionary = hq.site; var B: Array = S.structs.filter(func(q): return q.alive and not q.aux); g.step(.05); g.guide.open_map(true)
	for wide in [6000.0, 60000.0]:
		var n := 0
		for b in B:
			g.pil.pin = null; g.guide.view = Vector3(b.pos.x + Map.ox, b.pos.z + Map.oz, wide); var c: Vector2 = Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz) - g.guide.ground_at(g.guide.frame().get_center()); g.guide._click(g.guide.frame().get_center() + c * g.guide.frame().size.x / wide); if g.pil.pin == b: n += 1
		ok("a click on the map picks the building", n == B.size() if wide < 10000 else g.pil.pin != null and not g.pil.pin.unit, "%d of %d with %.0f km on the map" % [n, B.size(), wide / 1000])
	g.pil.pin = hq; g.guide.view = Vector3(hq.pos.x + Map.ox, hq.pos.z + Map.oz, 6000); g.hud.queue_redraw(); g.set_process(true); await frames(4); await snap("kam_map"); g.set_process(false); g.guide.open_map(false)
	var far: float = Vector2(hq.pos.x - u.pos.x, hq.pos.z - u.pos.z).length(); u.cool[0] = 0.0; u.rel[0] = 0.0; u.ammo[0] = 5; var went: bool = g.fire(u, 0, hq.center(), hq); ok("beyond its range it stays on the truck", went == (far <= u.w[0].rng) and u.ammo[0] == (4 if went else 5), "%.0f km" % (far / 1000))
	for e in g.drn.list: e.alive = false; e.node.queue_free()
	g.drn.list.clear(); for q in g.sites[1]: for e in q.structs: if e.aux: e.out = true
	var tr2: Ent = g.make_unit("kam", 0, hq.pos + Vector3(12000 if Map.in_bounds(hq.pos + Vector3(12000, 0, 0)) else -12000, 0, 0), 0.0); tr2.extra = true; var h0: float = hq.hp; ok("sent to the building", g.drn.launch(tr2, tr2.w[0], hq.center(), hq)); var K: Ent = g.drn.list[-1]; var k := 0.0; g.live = g.ents.filter(func(e): return e.alive)
	while K.alive and k < 400: g.drn.step(K, .05); k += .05
	ok("it hits the building that was picked", hq.hp < h0, "%.0f of %.0f left" % [hq.hp, h0]); g.set_process(true); g.redeploy(); await frames(2)
func flight() -> void: # every plane and helicopter flies differently: src/js/flight.js, `fly` in game.gd
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.set_process(false); var A := {}
	for f in ["us", "cn", "ru"]: for ty in ["jet", "lfgt", "hfgt", "cas", "sbomb", "bomber", "awacs", "aew", "cargo"]: for gen in [1, 0]:
		if gen == 0 and not Map.meta.FAC[f].odef.has(ty): continue
		var R := _fly_one(f, ty, gen); A["%s %s%s" % [f, ty, "" if gen else "_old"]] = R; await get_tree().process_frame
		print("FLY %-24s top %4.0f km/h, without burner %4.0f · speeds up %4.1f m/s2 · slows down in %4.1f s · climbs %3.0f m/s · turn %4.1f deg/s at %.1f G, held %4.1f at %.1f G · full circle %4.1f s, costs %3.0f km/h" % [R.n, R.top * 3.6, R.dry * 3.6, R.acc, R.stop, R.climb, rad_to_deg(R.inst), R.gi, rad_to_deg(R.sus), R.gs, R.circle, R.lost * 3.6])
	var F := A.keys(); var by := func(k: String, L: Array) -> Array: var Q := L.duplicate(); Q.sort_custom(func(a, b): return A[a][k] > A[b][k]); return Q
	var fi: Array = F.filter(func(k): return k.split(" ")[1] in ["jet", "lfgt", "hfgt"]); var same := []
	for i in F.size(): for j in i: var a: Dictionary = A[F[i]]; var b: Dictionary = A[F[j]]; if absf(a.top - b.top) < 1 and absf(a.acc - b.acc) < .1 and absf(a.inst - b.inst) < .003: same.append(a.n + " = " + b.n)
	ok("no two planes fly the same", same.is_empty(), ", ".join(same)); ok("the F-15EX is the fastest fighter", by.call("top", fi)[0] == "us hfgt", str(by.call("top", fi)))
	ok("the F-16C holds the tightest turn of the US fighters", by.call("sus", ["us jet", "us lfgt", "us hfgt", "us jet_old"])[0] == "us lfgt"); ok("the J-10C turns in sharply, then loses more speed than the F-16C", A["cn lfgt"].inst > A["us lfgt"].inst and A["cn lfgt"].lost > A["us lfgt"].lost)
	ok("the MiG-21bis turns in sharper than the F-4E, then loses more speed", A["ru jet_old"].inst > A["us jet_old"].inst and A["ru jet_old"].lost > A["us jet_old"].lost); ok("swivelling nozzles turn tighter", A["ru hfgt"].inst > A["us hfgt"].inst and A["ru jet"].inst > A["us jet"].inst)
	ok("the A-10C is slow but turns tightly", A["us cas"].top < A["ru cas"].top * .8 and A["us cas"].inst > A["ru cas"].inst); ok("the Skyraider turns inside the jets", A["us cas_old"].inst > A["us jet"].inst)
	ok("bombers climb and turn worst", F.filter(func(k): return k.split(" ")[1] in ["bomber", "bomber_old", "awacs"]).all(func(k): return A[k].climb < 80 and A[k].inst < .25), str(F.map(func(k): return roundi(A[k].climb))))
	ok("every plane can climb and hold a turn", F.all(func(k): return A[k].climb > 4 and A[k].sus > .01 and A[k].top > A[k].dry - .5)); ok("the Tu-160M is the fastest bomber", by.call("top", F.filter(func(k): return k.split(" ")[1] in ["sbomb", "bomber"]))[0] == "ru sbomb")
	# low and slow: the nose comes down instead of climbing on without power; flaps and wheels
	var u: Ent = g.make_unit("jet_old" if false else "bomber", 0, Vector3(0, 3000, 0), 0.0, false, 1, "us"); u.extra = true; u.op = {}; u.gnd = false; u.is_player = true; u.fwd = Vector3(0, 0, 1); u.speed = u.d.minSpd * 1.1; u.throttle = 1.0; for i in 400: g.fly(u, Vector3(0, .9, .43).normalized(), .05)
	ok("a B-2 cannot climb steeply when slow", u.fwd.y < .35 and u.speed > u.d.minSpd * .79, "%.2f at %.0f m/s" % [u.fwd.y, u.speed]); ok("flaps are out when slow", g.flaps(u) > .5); u.speed = u.d.spd; ok("and in when fast", g.flaps(u) == 0.0)
	var low := []; var quick := [] # every plane gets up to its published ceiling, stays there, and never flies faster than it can
	for f in ["us", "cn", "ru"]: for ty in ["jet", "lfgt", "hfgt", "cas", "sbomb", "bomber", "awacs", "aew", "cargo", "f22", "sr71"]: for gen in [1, 0]:
		if gen == 0 and not Map.meta.FAC[f].odef.has(ty) or g.only(ty) not in ["", f]: continue
		var B: Ent = g.make_unit(ty, 0, Vector3(0, 7000, 0), 0.0, false, gen, f); B.extra = true; B.op = {}; B.gnd = false; B.is_player = true; var F_: Dictionary = B.d.fly; B.pos = Vector3(0, F_.ceil * .8, 0); B.fwd = Vector3(0, 0, 1); B.speed = B.d.spd; B.throttle = 1.2 if F_.dry < 1 else 1.0; var up := 0.0; var over := 0.0; var least := INF; var best := 0.0
		for q in range(int(B.d.minSpd * 1.3), 1100, 5): # the speed at which it climbs best up there
			var keep := [B.speed, B.pos.y]; B.speed = q; B.pos.y = F_.ceil; var c: float = (g.thrust(B, true) - g.drag(B, 1.0)) * q if q <= g.never_over(B) else -INF; B.speed = keep[0]; B.pos.y = keep[1]; if c > least or least == INF: least = c; best = q
		least = INF
		while up < 1200 and B.pos.y < F_.ceil * .985: g.fly(B, Vector3(0, clampf((B.speed - best * .97) * .004, -.02, .1), 1).normalized(), .1); up += .1; over = maxf(over, g.mach(B) / F_.get("mach", F_.get("lim", 1.0)))
		for i in 1200: g.fly(B, Vector3(0, clampf((F_.ceil * .985 - B.pos.y) / 3000, -.1, .1), 1).normalized(), .1); over = maxf(over, g.mach(B) / F_.get("mach", F_.get("lim", 1.0))); least = minf(least, B.pos.y)
		print("CEILING %-24s %5d m (%5d ft): there after %4.0f s from %5d m, lowest afterwards %5.0f m, %4.0f km/h, Mach %.2f" % [B.d.n, F_.ceil, F_.ceil * 3.2808, up, F_.ceil * .8, least, B.speed * 3.6, g.mach(B)])
		if least < F_.ceil * .97: low.append("%s %.0f of %d" % [B.d.n, least, F_.ceil])
		if over > 1.06: quick.append("%s %.2f" % [B.d.n, over])
		B.is_player = false; B.alive = false; B.node.queue_free()
	ok("every plane reaches its real ceiling and stays there", low.is_empty(), ", ".join(low)); ok("none gets faster than it can", quick.is_empty(), ", ".join(quick))
	var weak := [] # from the slowest speed every plane gains speed again in level flight
	for f in ["us", "cn", "ru"]: for ty in ["jet", "lfgt", "hfgt", "cas", "sbomb", "bomber", "awacs", "aew", "cargo"]: for gen in [1, 0]:
		if gen == 0 and not Map.meta.FAC[f].odef.has(ty): continue
		var q: Ent = g.make_unit(ty, 0, Vector3(0, 1500, 0), 0.0, false, gen, f); q.extra = true; q.op = {}; q.gnd = false; q.is_player = true; q.fwd = Vector3(0, 0, 1); q.speed = q.d.minSpd * .8; q.throttle = 1.0
		for i in 1200: g.fly(q, Vector3(0, .02, 1).normalized(), .05)
		if q.speed < q.d.minSpd * 1.02: weak.append("%s %.0f" % [q.d.n, q.speed])
		q.is_player = false; q.alive = false; q.node.queue_free()
	ok("every plane speeds up again from its slowest speed", weak.is_empty(), ", ".join(weak))
	u.throttle = 0.0; g.fly(u, u.fwd, .05); u.fwd = Vector3(0, 0, 1); g.fly(u, u.fwd, .05); ok("the air brake opens at no throttle", u.brk > .3, "%.2f" % u.brk); u.is_player = false; u.alive = false
	var H := {}; for f in ["us", "cn", "ru"]: for gen in [1, 0]: for ty in ["heli", "uh60"]: var d: Dictionary = g.udef(0, ty, gen) if f == g.S.fb else Map.meta.FAC[f]["def" if gen else "odef"][ty]; H["%s %s %d" % [f, ty, gen]] = d.fly
	ok("helicopters differ too", H.size() == 12 and H["ru heli 1"].turn > H["us heli 1"].turn and H["ru heli 0"].turn < H["us heli 0"].turn); g.set_process(true)
	g.hud.army.toggle("new"); await frames(3); g.hud.army.pick = "lfgt"; await frames(8); g.hud.army.t = 0.0; await frames(20); ok("the deploy page says what it is good at", "Strong" in g.hud.army.tip.text, g.hud.army.tip.text); ok("and still fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.army.box.get_rect()), str(g.hud.army.box.get_rect())); await snap("flight_deploy")
func airwar() -> void: # new planes, flares, jamming, tail guns, supersonic flight: scripts/airwar.gd
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); var A = g.war
	for f in ["us", "cn", "ru"]:
		for ty in ["cas", "lfgt", "hfgt", "sbomb"]:
			g.S.fb = f; g.spawn_sel = at("Sa Kaeo"); quiet(); g.deploy(ty); await frames(12); var u: Ent = g.player
			if u == null: ok("%s %s deploys" % [f, ty], false); continue
			g.ops.lift(u); u.pos.y += 900; u.speed = u.d.spd; await frames(5); g.cam_yaw = u.yaw + 2.3; g.cam_pitch = -.25; g.zoom = .8; await frames(6); await snap("wing_%s_%s" % [f, ty]); var top := 0.0
			for i in 60 * (30 if ty == "sbomb" else 8): u.throttle = 1.01; g.fly(u, Vector3(u.fwd.x, .02, u.fwd.z).normalized(), .05); top = maxf(top, u.speed)
			var r: float = rad_to_deg(g.turn_rate(u)); ok("%s %s" % [f, u.d.n], u.alive and u.w.size() >= 3 and (top > 340 or u.d.maxSpd < 340), "top %.0f m/s, %.1f deg/s at %d m/s = %.1f G" % [top, r, u.speed, deg_to_rad(r) * u.speed / 9.81]); g.redeploy(); await frames(2)
	for q in [["us", "sbomb", 1], ["ru", "sbomb", 1], ["ru", "cas", 0]]: # wings swing with the speed
		var b: Ent = g.make_unit(q[1], 0, Vector3(0, 3000, 0), 0, false, q[2], q[0]); b.extra = true; if not b.m.has("sweep"): ok("%s swings" % b.d.n, false); continue
		b.op = {}; b.gnd = false; var A_ := []
		for v in [b.d.minSpd, b.d.spd, b.d.maxSpd]:
			b.speed = v; for i in 150: g.sync(b, .1)
			A_.append(rad_to_deg(b.m.w1.rotation.y)); ok("%s: both wings alike" % b.d.n, is_equal_approx(b.m.w1.rotation.y, -b.m.w2.rotation.y))
			g.set_process(false); g.hud.visible = false; g.hud.spawn_box.hide(); b.node.position = b.pos; g.cam.position = b.pos + Vector3(.1, b.r * 5, 0); g.cam.look_at(b.pos, Vector3(0, 0, 1)); await frames(2); await snap("swing_%s_%s_%d" % [q[0], q[1], A_.size()]); g.set_process(true); g.hud.visible = true; g.hud.spawn_box.show()
		ok("%s swings" % b.d.n, A_[0] < A_[1] and A_[1] < A_[2] and A_[2] - A_[0] > 30, "%s degrees from the drawn position" % [A_.map(func(a): return roundi(a))]); b.alive = false; b.node.queue_free()
	g.S.fb = "us"; quiet()
	# one radar missile and one heat seeker against flares and jamming
	var t: Ent = g.make_unit("hfgt", 0, Vector3(0, 3000, 0), 0, false, 1, "us"); t.extra = true; t.vel = t.fwd * 250; var n := {jam_r = 0, jam_h = 0, fl_r = 0, fl_h = 0}
	for i in 400:
		for k in [["aim120", "r"], ["aim9", "h"]]:
			var p: Dictionary = g._proj(g.W[k[0]], null, 1, t.pos + Vector3(0, 0, 1500), Vector3(0, 0, -900), "missile", 10); p.tgt = t; g.projs = [p]; A.jam(p); if p.tgt == null: n["jam_" + k[1]] += 1
			p.tgt = t; t.flares = 9; g.drop_flares(t); if p.tgt == null: n["fl_" + k[1]] += 1
			g._free_proj(p); g.projs = []
	ok("jamming only works against radar missiles", n.jam_h == 0 and absf(n.jam_r / 400.0 - t.d.ew) < .1, str(n)); ok("flares work best against heat seekers", absf(n.fl_h / 400.0 - A.FLARE) < .08 and absf(n.fl_r / 400.0 - A.CHAFF) < .1); t.alive = false; t.node.queue_free()
	# a bomber with a tail gun and a fighter behind it
	var b: Ent = g.make_unit("bomber", 0, Vector3(0, 3000, 0), 0, false, 0, "us"); b.extra = true; var e: Ent = g.make_unit("jet", 1, Vector3(0, 3000, 0) - b.fwd * 600, 0, false, 0, "ru"); e.extra = true; e.w = []; e.hp = 1e5; var fr := 0
	for i in 600:
		b.pos = Vector3(0, 3000, 0); e.pos = b.pos - b.fwd * 600 + Vector3(0, 20, 0); b.vel = b.fwd * 200; e.vel = b.vel * 1.0; g.live.assign([b, e]); var k0: int = g.projs.size(); A.update(.05); fr += maxi(0, g.projs.size() - k0); g.grid.clear(); g.grid[Vector2i(floori(e.pos.x / 800), floori(e.pos.z / 800))] = [e]
	ok("the tail gun fires at a fighter behind", fr > 20, "%d shots" % fr); g.projs.clear(); A.clear(); fr = 0; e.pos = b.pos + b.fwd * 600; for i in 100: g.live.assign([b, e]); A.update(.05); fr += g.projs.size()
	ok("but not forwards", fr == 0); for x in [b, e]: x.alive = false; x.node.queue_free()
	g.S.prog = true; g.start(); await frames(5); ok("research has the new planes", ["cas1", "cas2", "lfgt2", "hfgt2", "sbomb2"].all(func(k): return g.tech.TREE.has(k))); g.S.prog = false
func navy() -> void: # island flags, landing craft with a commander and a player, river boats: scripts/navy.gd
	var N = g.nav; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(5); quiet(); g.cmd.set_auto(1)
	var I: Array = g.points.filter(func(p): return p.isl); ok("three island flags on land", I.size() == 3 and I.all(func(p): return p.h > 1.5 and N.isle(p.x, p.z) == p.n), "%s" % [I.map(func(p): return "%s %.1f m" % [p.n, p.h])])
	ok("mainland flags are not on an island", g.points.all(func(p): return p.isl or N.isle(p.x, p.z) == ""))
	var port: Ent = g.near_st(0, "port", Vector3.ZERO, true); var red: Ent = g.near_st(1, "port", Vector3.ZERO, true); var A: Vector2 = N.wd(port.ship_pt); var B: Vector2 = N.wd(red.ship_pt)
	var t0 := Time.get_ticks_usec(); var L: PackedFloat64Array = N.sea(A, B); var ms := (Time.get_ticks_usec() - t0) / 1000.0; var way := 0.0; var dry := 0; var a := A
	for i in range(0, L.size(), 2): var b := Vector2(L[i], L[i + 1]); way += a.distance_to(b); for k in 40: var q := a.lerp(b, k / 40.0); if i > 0 and Map.height(q.x, q.y) > -5: dry += 1
	for i in range(0, L.size(), 2): a = Vector2(L[i], L[i + 1])
	ok("a sea route from port to port", L.size() > 2 and dry == 0 and ms < 200, "%.0f km, %d turns, %.0f ms, straight %.0f km" % [way / 1000, L.size() / 2, ms, A.distance_to(B) / 1000])
	for ty in ["lcu", "rboat", "usv"]: for f in ["us", "cn", "ru"]:
		for gen in 2: if gen == 1 or g.FAC[f].odef.has(ty): var d: Dictionary = g.udef(0, ty, gen, f); if d.n == "" or not d.has("draft"): ok("table %s %s" % [f, ty], false)
	# a commander sends a tank and soldiers to an island
	g._origin(A.x, A.y); var v: Ent = g.make_unit("lcu", 0, Vector3.ZERO, 0.0); v.extra = true; g.step(.05); ok("floats at the port", N.floats(v, v.pos) and v.pos.y == 0)
	var U := []; for i in 4: var p: Vector3 = g.col.open(port.pos - Vector3(sin(port.yaw), 0, cos(port.yaw)) * 260 + Vector3(i * 12, 0, 0), 4.0); p.y = Map.gh(p); var u: Ent = g.make_unit("tank" if i == 0 else "inf", 0, p, 0.0); U.append(u)
	g.step(.05); g.cmd.sel = U.duplicate(); ok("right click on the craft calls them aboard", g.cmd._guard(func(q): return v if q.call(v) else null) and v.job.has("wait"), g.hud.msg_s)
	var s := await upto(600, func(): return v.job.is_empty()); ok("a tank and three soldiers board", v.cargo.size() == 4, "%.0f s, %d on board, %d of %d" % [s, v.cargo.size(), g.haul.used(v), g.haul.hold(v)])
	var K: Dictionary = I.filter(func(p): return p.n == "Koh Kut")[0]; g.cmd.sel = U.duplicate(); g.cmd.sel = [v]; g.cmd.order(Vector2(K.x, K.z)); var go: Vector2 = N.wd(v.goal); ok("it heads for the beach of the island", go.distance_to(Vector2(K.x, K.z)) < 2500 and N.depth(go.x, go.y) < 4.1, "%.0f m from the flag, %.1f m deep" % [go.distance_to(Vector2(K.x, K.z)), N.depth(go.x, go.y)])
	N.next(v); ok("by a way over the sea", v.path.size() >= 4); await snapsea("navy_out", v)
	var last := Vector2(v.path[-2], v.path[-1]); var off := last - go; v.pos = Map.local(last.x + off.x * .0, last.y); v.pi = v.path.size(); v.last = v.pos; s = await upto(500, func(): return v.cargo.is_empty())
	if s < 0: print("DIAG at ", N.wd(v.pos), " goal ", N.wd(v.goal), " path ", v.path, " pi ", v.pi, " speed ", v.speed, " ord ", v.ord, " job ", v.job, " stuck at ", last)
	ok("everybody lands", s > 0 and U.all(func(u): return u.alive and u.in_v == null and Map.gh(u.pos) > .5 and N.isle(N.wd(u.pos).x, N.wd(u.pos).y) == "Koh Kut"), "%.0f s, %.0f m from the flag" % [s, N.wd(U[0].pos).distance_to(Vector2(K.x, K.z))]); await snapsea("navy_beach", v)
	K.owner = 1; K.prog = -1.0; s = await upto(500, func(): return K.owner == 0); ok("and take the flag", K.owner == 0, "%.0f s" % s)
	ok("nobody can drive there", g.nav.reach(U[1]).size() == 1); var home: Ent = g.make_unit("tank", 0, port.pos, 0.0); home.extra = true; ok("nor from the mainland", not K in N.reach(home)); g.cmd.sel = [home]; ok("the order says why", g.cmd.order(Vector2(K.x, K.z)) == 0 and "landing craft" in g.hud.msg_s, g.hud.msg_s)
	g.bri._shares(g.bri._now); ok("a port supplies the island", g.bri.share[K.n] == 1.0); port.out = true; g.bri._shares(g.bri._now); ok("no port, no supplies", g.bri.share[K.n] == 0.0 or g.near_st(0, "port", Vector3.ZERO, true) != null); port.out = false
	for e in U + [v, home]: g.kill(e, null)
	# river boats
	var sp := at("Battambang") if g.spawn_points(0).any(func(p): return p.n == "Battambang") else {}; var F: Array = g.points.filter(func(p): return not p.isl and not N.riv_at(Vector2(p.x, p.z), 5000.0).is_empty()); ok("flags with a river", F.size() >= 6, "%s" % [F.map(func(p): return p.n)])
	var P: Dictionary = F.filter(func(p): return p.n == "Sisophon")[0]; var r: Array = g.spawn_pos("rboat", 0, {kind = "flag", n = P.n, x = P.x, z = P.z}); ok("a river boat starts there", not r.is_empty()); if r.is_empty(): return
	g._origin(r[0].x + Map.ox, r[0].z + Map.oz); r = g.spawn_pos("rboat", 0, {kind = "flag", n = P.n, x = P.x, z = P.z}); var o: Ent = g.make_unit("rboat", 0, r[0], r[1]); o.extra = true; g.step(.05); ok("on the water", N.floats(o, o.pos) and absf(o.pos.y - N.level(o.pos)) < .5, "level %.1f m" % o.pos.y)
	var R: Array = N.on_river(o); var j := clampi(R[1] + 60, 0, N.riv_n(R[0]) - 1); var to: Vector2 = N.riv_pt(R[0], j); g.cmd.sel = [o]; g.cmd.order(to); var bad := 0; var p0: Vector2 = N.wd(o.pos)
	for i in 40: await sim(8); if not N.floats(o, o.pos): bad += 1
	ok("it follows the river", bad == 0 and (N.wd(o.pos).distance_to(to) < 200 or N.wd(o.pos).distance_to(p0) > 2500), "%.1f km sailed as the crow flies, %.1f km to go" % [N.wd(o.pos).distance_to(p0) / 1000, N.wd(o.pos).distance_to(to) / 1000]); await snapsea("navy_river", o)
	var br := {}; for b in Map.br: if b.r == R[0] and b.up: br = b; break
	if not br.is_empty(): # under a bridge
		var m: Vector2 = g.bri.mid(br); var q: Array = N.riv_at(m, 900.0); var i0 := maxi(0, q[1] - 4); var i1 := mini(N.riv_n(q[0]) - 1, q[1] + 4); var c0: Vector2 = N.riv_pt(q[0], i0); g._origin(c0.x, c0.y); o.pos = Vector3(0, maxf(0, Map.river(c0.x, c0.y)), 0); o.last = o.pos; o.speed = 0; var c1: Vector2 = N.riv_pt(q[0], i1); g.cmd.order(c1); s = await upto(300, func(): return N.wd(o.pos).distance_to(c1) < 120); ok("under a bridge", s > 0 and o.alive, "%.0f s for %.0f m" % [s, c0.distance_to(c1)])
	# the player at the helm
	g.kill(o, null); g.S.role = "fight"; g.start(); await frames(3); quiet(); g.spawn_sel = g.spawn_points(0).filter(func(p): return g.rep.supplies(0, "lcu", p))[0]; g.deploy("lcu"); await frames(10); var y: Ent = g.player; ok("the player's landing craft", y != null and y.type == "lcu"); if y == null: return
	await snap("navy_player"); y.speed = 0; await tap(KEY_G); ok("G loads at the port", not y.cargo.is_empty(), g.hud.msg_s); var sh: Vector2 = N.shore(y, Vector2(K.x, K.z)); g._origin(sh.x, sh.y); y.pos = Vector3.ZERO; y.last = y.pos; y.yaw = atan2(K.x - sh.x, K.z - sh.y); y.speed = 0; for c in y.cargo: c.pos = y.pos
	var had := y.cargo.size(); await tap(KEY_G); ok("G lands them on a beach", y.cargo.is_empty() and had > 0, g.hud.msg_s); await frames(5); await snap("navy_landed")
	g.guide.put(sh.x + 100, sh.y); g._origin(A.x, A.y); y.pos = Vector3.ZERO; y.last = y.pos; g.guide.put(K.x, K.z); await tap(KEY_K); ok("the autopilot knows the way over the sea", g.guide.on and y.path.size() >= 4, g.hud.msg_s); p0 = N.wd(y.pos); await sim(120); ok("and sails", N.wd(y.pos).distance_to(p0) > 900, "%.0f m" % N.wd(y.pos).distance_to(p0)); g.redeploy()
func ways() -> void: # around islands and other obstacles. --case=0 the net of sea ways, 1 destroyers, 2 aircraft carriers, 3 escorts, the line on the map and the autopilot, 4 vehicles, 5 the turns of units far away, 6 onto the road and off it at a slant
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(5); quiet(); g.cmd.set_auto(0); Engine.max_fps = 0; seed(7)
	var C := _case(); for c in 7: if C in [-1, c]: print("--- case %d" % c); await [_ways_net, _ways_ships.bind("ship"), _ways_ships.bind("cv"), _ways_more, _ways_ground, _far_turns, _ways_slant][c].call()
func _long2(L: PackedFloat64Array, a: Vector2) -> float:
	var s := 0.0
	for i in range(0, L.size(), 2): var b := Vector2(L[i], L[i + 1]); s += a.distance_to(b); a = b
	return s
func _ways_net() -> void:
	var N = g.nav; var grid := AStarGrid2D.new(); var W: int = N.w * 2; var HH: int = N.h * 2; grid.region = Rect2i(0, 0, W, HH); grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grid.jumping_enabled = true; grid.update()
	for k in 2:
		var R: PackedByteArray = N.nets[k].room; for j in HH: for i in W: grid.set_point_solid(Vector2i(i, j), R[j * W + i] == 0)
		var n := 0; var bad := 0; var worse := []; var none := 0; var gain := 0.0; var most := 0.0; var sum := 0.0; var us := []
		while n < 250:
			var p := Vector2i(randi() % W, randi() % HH); var q := Vector2i(randi() % W, randi() % HH); if grid.is_point_solid(p) or grid.is_point_solid(q) or p == q: continue
			n += 1; var a: Vector2 = N._fine(p.y * W + p.x); var b: Vector2 = N._fine(q.y * W + q.x); var t := Time.get_ticks_usec(); var L: PackedFloat64Array = N.sea(a, b, k); us.append((Time.get_ticks_usec() - t) / 1000.0); if L.is_empty(): none += 1; continue
			var c := a
			for i in range(0, L.size(), 2): var e := Vector2(L[i], L[i + 1]); bad += int(not N.free_way(c, e, k)); c = e
			var G := grid.get_id_path(p, q); var o := a; var old := 0.0; var i := 0 # the way it was looked for before
			while i < G.size() - 1:
				var s := mini(G.size() - 1, i + 40)
				while s > i + 1 and not N.free_way(o, N._fine(G[s].y * W + G[s].x), k): s = i + (s - i) / 2
				i = maxi(i + 1, s); var m: Vector2 = N._fine(G[i].y * W + G[i].x); old += o.distance_to(m); o = m
			var l := _long2(L, a); sum += l; if l > old * 1.0005 + 1: worse.append([l, old])
			gain += old - l; most = maxf(most, old / l - 1)
		us.sort(); ok("%s: every way is open and none is longer than before" % ["ships", "carriers"][k], bad == 0 and none == 0 and worse.is_empty(), "%d ways, %d not open, %d not found, longer %s" % [n, bad, none, worse.slice(0, 4)])
		print("SIM  %s: ways %.1f %% shorter than before on average, %.0f %% at most; looking for one takes %.1f ms, at most %.1f" % [["ships", "carriers"][k], gain / sum * 100, most * 100, us[us.size() / 2], us[-1]]); await frames(1)
	var P: Array = g.points.filter(func(p): return p.isl); for p in P: var u: Ent = g.make_unit("ship", 0, Vector3.ZERO, 0.0); u.extra = true; for ty in ["ship", "cv"]: u.type = ty; var c := Vector2(p.x, p.z); var q: Vector2 = N.anchor(u, c); ok("a %s ordered onto %s waits beside it" % [ty, p.n], N.room(q, int(ty == "cv")) > 0 and q.distance_to(c) < 16000, "%.1f km off" % (q.distance_to(c) / 1000))
func _isle_ends(name: String, k: int) -> Array: # two places on both sides of an island, the line between them goes across it
	var p: Dictionary = g.points.filter(func(q): return q.n == name)[0]; var best := []; var bl := 0.0
	for i in 12:
		var f := Vector2.from_angle(i * PI / 12); var E := []
		for s in [1, -1]: for r in range(2000, 30000, 500): var q: Vector2 = Vector2(p.x, p.z) + f * r * s; if g.nav.room(q, k) > 3: E.append(q); break
		if E.size() < 2: continue
		var L: PackedFloat64Array = g.nav.sea(E[0], E[1], k); var l: float = _long2(L, E[0]) / E[0].distance_to(E[1]); if L.size() > 2 and l > bl: bl = l; best = E
	return best
func _ways_ships(ty: String) -> void:
	var k := int(ty == "cv"); var N = g.nav
	for name in ["Koh Chang", "Koh Kut", "Koh Kong island"]:
		var E := _isle_ends(name, k); if E.is_empty(): ok("ways past " + name, false); continue
		for back in 2:
			var a: Vector2 = E[back]; var b: Vector2 = E[1 - back]; g._origin(a.x, a.y); var u: Ent = g.make_unit(ty, 0, Map.local(a.x, a.y), randf() * TAU); u.extra = true; u.last = u.pos; g.cmd.sel = [u]; g.cmd.order(b)
			var goal: Vector2 = N.wd(u.goal); var t := 0.0; var went := 0.0; var was := a; var low := -99.0; var slow := 0.0; var plan := 0.0; var most: float = b.distance_to(a) * 4 / u.d.spd + 1500
			while t < most and N.wd(u.pos).distance_to(goal) > 450:
				g.step(.2); t += .2; if plan == 0: plan = _long2(u.path, a)
				var q: Vector2 = N.wd(u.pos); went += q.distance_to(was); was = q; low = maxf(low, Map.gh(u.pos)); if t > 90 and u.speed < u.d.spd * .3: slow += .2
				if int(t * 5) % 300 == 0: await frames(1)
			ok("%s %s %s" % ["a carrier goes past" if k else "a destroyer goes past", name, "back" if back else "out"], t < most and u.alive and went < plan * 1.06 + 800 and slow < 60, "%.1f km sailed, the way is %.1f km, straight %.1f km, %.0f min, %.0f s slow, shallowest %.1f m" % [went / 1000, plan / 1000, a.distance_to(b) / 1000, t / 60, slow, low])
			g.cmd.sel = []; u.alive = false; if is_instance_valid(u.node): u.node.queue_free()
			g.step(.05)
func _ways_more() -> void:
	var N = g.nav; var E := _isle_ends("Koh Chang", 1); var a: Vector2 = E[0]; var b: Vector2 = E[1]; g._origin(a.x, a.y); var u: Ent = g.make_unit("ship", 0, Vector3.ZERO, 0.0); var v: Ent = g.make_unit("cv", 0, Vector3(0, 0, 1500), 0.0); for e in [u, v]: e.extra = true
	for e in [u, v]:
		var k := int(e.type == "cv"); g.still = false; g.cmd.sel = [e]; g.cmd.order(b); g.still = true; e.routed = false
		for i in 2:
			var P: PackedVector2Array = g.cmd.way(e, g.cmd.dest(e)); var wet: bool = range(1, P.size()).all(func(j): return N.free_way(P[j - 1], P[j], 0)); ok("%s: the line on the map goes around the island%s" % [e.type, "" if i else " while the battle stands still"], P.size() > 2 and wet, "%d points" % P.size())
			g.still = false; g.step(.05); g.cmd.routes = {}
	g.cmd.sel = [u, v]; if shots != "": g.cmd.big = true; await frames(2); g.cmd.vspan = 70000.0; g.cmd.vc = (a + b) / 2; g.cmd.map_t = 0; await frames(20); await snap("ways_map"); g.cmd.big = false
	# an escort on the other side of the island
	var p: Dictionary = g.points.filter(func(q): return q.n == "Koh Kut")[0]; E = _isle_ends("Koh Kut", 0); g._origin(E[0].x, E[0].y); u.pos = Vector3.ZERO; u.last = u.pos; u.ord = {}; v.pos = Map.local(E[1].x, E[1].y); v.ord = g.tr.order_at(E[1].x, E[1].y); v.ord.keep = true; v.goal = v.pos; v.routed = false; g.cmd.sel = [u]
	g.tr.escort(u, v); var t := 0.0; while t < 5400 and Vector2(u.pos.x - v.pos.x, u.pos.z - v.pos.z).length() > 3500: g.step(.1); t += .1; if int(t * 10) % 300 == 0: await frames(1)
	ok("an escort finds its carrier behind an island", t < 5400, "%.0f min, %.1f km apart" % [t / 60, u.pos.distance_to(v.pos) / 1000])
	# the player's autopilot, also on a carrier
	for ty in ["ship", "cv"]:
		var k := int(ty == "cv"); E = _isle_ends("Koh Kut", k); g._origin(E[0].x, E[0].y); var y: Ent = u if ty == "ship" else v; y.pos = Vector3.ZERO; y.speed = 0; y.ord = {}; var had: Ent = g.player; g.player = y; y.is_player = true; g.guide.mark = {}; g.guide.put(E[1].x, E[1].y); g.guide.key(); var on: bool = g.guide.on; t = 0.0
		while t < 5400 and g.guide.on: y.last = y.last; g.guide.update(.1); g.guide.drive(y, .1); g.match_t += .1; t += .1; if int(t * 10) % 300 == 0: await frames(1)
		ok("the autopilot takes a %s around it" % ty, on and N.wd(y.pos).distance_to(E[1]) < 500, "%.0f min, %.1f km to go: %s" % [t / 60, N.wd(y.pos).distance_to(E[1]) / 1000, g.hud.msg_s]); y.is_player = false; g.player = had
func _ways_slant() -> void: # the same drives with the nearest point of the road and with the best one, side by side
	var X = g.bri; var L := []; var us := 0; var turn := [[], []]; var off := [0.0, 0.0]; var tries := 0
	while L.size() < 60 and tries < 20000:
		tries += 1; var a := Vector2(randf_range(-Map.hx * .8, Map.hx * .8), randf_range(-Map.hx * .5, Map.hx * .5)); var b := a + Vector2.from_angle(randf() * TAU) * randf_range(3000, 7000); if not Map.in_bounds(Map.local(a.x, a.y)) or not Map.in_bounds(Map.local(b.x, b.y)) or not _dry(a) or not _dry(b): continue
		var n := Map.nearest_road(a.x, a.y, 1500.0); if n.is_empty() or n.d < 150: continue
		X.plain = true; var W0: Array = X._way(a, b, false); X.plain = false; var t0 := Time.get_ticks_usec(); var W1: Array = X._way(a, b, false); us = maxi(us, Time.get_ticks_usec() - t0); if W0[0].size() < 6 or W1[0].size() < 6 or not 1 in W0[1] or not 1 in W1[1] or W0[1][0] == 1: continue
		L.append([a, b, W0, W1])
	var U := [[], []]; var at_ := [[], []]
	for q in L:
		for k in 2:
			var P: PackedFloat64Array = q[2 + k][0]; var p0 := Vector2(P[0], P[1]); var d: Vector2 = p0 - q[0]; turn[k].append(rad_to_deg(absf(d.angle_to(Vector2(P[2], P[3]) - p0)))); off[k] += d.length()
			var u: Ent = g.make_unit(["tank", "hmv", "apc"][U[k].size() % 3], 0, Map.local(q[0].x, q[0].y, Map.height(q[0].x, q[0].y)), atan2(d.x, d.y)); u.extra = true; u.w = []; u.ord = g.tr.order_at(q[1].x, q[1].y); u.ord.keep = true; g.pick_goal(u); u.routed = true; u.path = P; u.hard = q[2 + k][1]; u.pi = 0; u.last = u.pos; U[k].append(u); at_[k].append(-1.0)
	for i in 7000:
		g.step(.1); if i % 10: continue
		for k in 2: for j in L.size(): if at_[k][j] < 0 and Vector2(U[k][j].pos.x + Map.ox, U[k][j].pos.z + Map.oz).distance_to(L[j][1]) < 30: at_[k][j] = i * .1
		if i % 100 == 0: await frames(1)
		if not at_[0].has(-1.0) and not at_[1].has(-1.0): break
	var both := range(L.size()).filter(func(j): return at_[0][j] > 0 and at_[1][j] > 0)
	var sum := func(A: Array) -> float: return both.reduce(func(s, j): return s + A[j], 0.0) / maxi(1, both.size())
	var worse := both.filter(func(j): return at_[1][j] > at_[0][j] * 1.05 + 10)
	var mean := func(A: Array) -> float: return A.reduce(func(s, v): return s + v, 0.0) / maxi(1, A.size())
	print("SIM  %d drives, arrived %d before, %d now; %.0f s before, %.0f s now; slower: %s; longest search %.1f ms" % [L.size(), at_[0].filter(func(v): return v > 0).size(), at_[1].filter(func(v): return v > 0).size(), sum.call(at_[0]), sum.call(at_[1]), worse.map(func(j): return [L[j][0].round(), L[j][1].round(), at_[0][j], at_[1][j]]), us / 1000.0])
	print("SIM  turn onto the road: %.0f degrees before, %.0f now; more than 75 degrees: %d and %d of %d" % [mean.call(turn[0]), mean.call(turn[1]), turn[0].filter(func(v): return v > 75).size(), turn[1].filter(func(v): return v > 75).size(), L.size()])
	ok("as many arrive", at_[1].filter(func(v): return v > 0).size() >= at_[0].filter(func(v): return v > 0).size()); ok("sooner", sum.call(at_[1]) < sum.call(at_[0])); ok("hardly anybody later", worse.size() <= both.size() * .08, str(worse.size())); ok("without a hard turn", mean.call(turn[1]) < 55 and mean.call(turn[1]) < mean.call(turn[0]) - 20)
func _ways_ground() -> void: # straight across country, with water or a steep place right ahead
	var there := 0; var n := 0; var sum := 0.0; var L := []
	var tried := 0; var t0 := Time.get_ticks_msec()
	while L.size() < 200 and Time.get_ticks_msec() - t0 < 20000:
		var x := randf_range(-Map.hx * .8, Map.hx * .8); var z := randf_range(-Map.hz * .8, Map.hz * .8); var a := Vector2(x, z); var f := Vector2.from_angle(randf() * TAU); var d := randf_range(400, 2000); var b := a + f * d
		if not _dry(a) or not _dry(b) or range(1, 3).any(func(i): return not _dry(a + f * i * 6)): continue
		var hit := false; var y := Map.height(a.x, a.y)
		for i in range(1, int(d / 16)):
			var q := a + f * i * 16; var h := Map.height(q.x, q.y); hit = hit or h <= .6 and Map.river(q.x, q.y) == Map.NONE or h - y > 13; y = h
		tried += 1; if hit: L.append([a, b])
	print("SIM  %d places among %d" % [L.size(), tried]); var U := []
	for q in L: # all at once, each on its own
		var a: Vector2 = q[0]; var b: Vector2 = q[1]; var u: Ent = g.make_unit(["tank", "hmv"][n % 2], 0, Map.local(a.x, a.y, Map.height(a.x, a.y)), atan2(b.x - a.x, b.y - a.y)); u.extra = true; u.w = []; u.ord = g.tr.order_at(b.x, b.y); u.ord.keep = true; g.pick_goal(u); u.routed = true; u.path = PackedFloat64Array(); u.pi = 0; u.last = u.pos; n += 1; U.append(u)
	for i in 5000:
		g.step(.1); if i % 10: continue
		for k in n: if L[k] != null and Vector2(U[k].pos.x + Map.ox, U[k].pos.z + Map.oz).distance_to(L[k][1]) < 25: L[k] = null; there += 1; sum += i * .1
		if i % 100 == 0: await frames(1)
	print("SIM  %d of %d arrive although something is in the way, after %.0f s" % [there, n, sum / maxi(1, there)]); ok("most find a way", there > n * .6)
func _dry(q: Vector2) -> bool: var p := Map.local(q.x, q.y); return Map.in_bounds(p) and Map.height(q.x, q.y) > 1.2 and Map.river(q.x, q.y) == Map.NONE and absf(Map.height(q.x + 8, q.y) - Map.height(q.x - 8, q.y)) < 5 and absf(Map.height(q.x, q.y + 8) - Map.height(q.x, q.y - 8)) < 5
func _far_turns() -> void: # units come and go in every step: nobody far away may lose its turn for good
	var u: Ent = post("tank", 0, Vector3(0, 0, 60000)); var had: Array = g.ents.duplicate(); var pad := []; for i in 3: pad.append(post("inf", 0, Vector3(20 + i * 10, 0, 60000)))
	var most := 0.0
	for i in 90: # the number of units before it shrinks by one while the count of steps grows by one
		var k := 2 - i % 3; g.ents.assign(had.filter(func(e): return e != u) + pad.slice(0, k) + [u]); g.step(.05); most = maxf(most, u.due)
	ok("nobody far away misses its turn", g.far_off(u) and most < .16, "waited %.2f s at most" % most)
func snapsea(n: String, u: Ent) -> void:
	if g.state == "cmd": var q: Vector2 = g.nav.wd(u.pos); g.cmd.look(q.x, q.y); g.cmd.d = 220
	g.terrain_wait() if g.has_method("terrain_wait") else await frames(40)
	await snap(n)
func navy2() -> void: # sea drones, what gets through, and the AI with boats
	var N = g.nav; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(5); quiet(); g.cmd.set_auto(0)
	var c: Array = Map.meta.SEA[40]; g._origin(c[0], c[1]); var e: Ent = g.make_unit("ship", 1, Vector3.ZERO, 0.0); e.extra = true; e.ord = g.tr.order_at(c[0], c[1]); e.ord.done = 0.0
	var u: Ent = g.make_unit("usv", 0, Vector3(500, 0, 0), 0.0); u.extra = true; u.ord = g.tr.order_at(c[0], c[1], e); var tk: int = g.tickets[0]; var hp: float = e.hp; e.w.clear(); e.tgt = null; var ty := e.type
	var s := await upto(120, func(): return not u.alive); ok("a sea drone rams the destroyer or is shot", s > 0, "%.0f s, hull %.0f of %.0f" % [s, e.hp, hp]); ok("its loss costs no tickets", g.tickets[0] == tk)
	e.hp = hp; N.blow(_usv(Vector3(20, 0, 0), e), e); ok("a hit hurts a destroyer badly but does not sink it", e.alive and e.hp < hp * .6, "%.0f of %.0f" % [e.hp, hp]); await snapsea("navy_hit", e)
	var T := {1: [0, 0], 8: [0, 0]} # how many get through to a destroyer that sees them
	for n in T: for k in (24 if n == 1 else 6):
		e.hp = 1e7; var D := []; for i in n: var a := randf() * TAU; D.append(_usv(Vector3(sin(a), 0, cos(a)) * 2000, e))
		var h0: int = N.hits[0]; for i in 420:
			for d in D: if d.alive: g.spotted[1][d] = g.match_t + 2
			g.step(.25); e.hp = 1e7; if D.all(func(d): return not d.alive): break
		T[n][0] += n; T[n][1] += N.hits[0] - h0; for d in D: if d.alive: g.kill(d, null)
		if k % 4 == 0: await get_tree().process_frame
	print("SIM  sea drones that hit a destroyer: alone %d of %d, eight at once %d of %d" % [T[1][1], T[1][0], T[8][1], T[8][0]]); ok("the guns stop most single ones, a swarm gets through", T[1][1] < 5 and T[8][1] >= 1 and T[8][1] < 24, str(T))
	g.kill(e, null); var bn := -1; for i in Map.br.size(): var q: Array = N.riv_at(g.bri.mid(Map.br[i]), 900.0); if not q.is_empty() and Map.br[i].up: bn = i; break
	var B: Dictionary = Map.br[bn]; var m: Vector2 = g.bri.mid(B); g._origin(m.x, m.y); var x: Ent = g.make_unit("usv", 0, Vector3(0, Map.river(m.x, m.y), 0), 0.0); x.extra = true; var b0: float = B.hp; N.blow(x); ok("under a bridge it damages the bridge", B.hp < b0, "%.0f of %.0f" % [B.hp, b0])
	# the AI: an empty landing craft at its port fills up, lands and takes an island
	g.S.role = "fight"; g.S.size = 40; g.start(); await frames(3); g.hud.spawn_box.hide(); quiet(); g.S.size = 40; g.spawn_t = [1e9, 1e9]; g.sup = [400.0, 400.0]
	var pt: Ent = g.near_st(1, "port", Vector3.ZERO, true); var w: Vector2 = N.wd(pt.ship_pt); g._origin(w.x, w.y); for p in g.points: if p.isl: p.owner = 0; p.prog = 1.0; g._flag_look(p)
	var v: Ent = g.make_unit("lcu", 1, Vector3.ZERO, 0.0); s = await upto(60, func(): return not v.cargo.is_empty()); ok("the AI loads its landing craft", s > 0, "%.0f s, %s" % [s, g.haul.what(v.cargo) if not v.cargo.is_empty() else "empty"]); if v.cargo.is_empty(): return
	var P: Dictionary = v.goal_p; N.next(v); ok("and picks an island", not P.is_empty() and v.path.size() >= 2, "%s, goal %.1f km away, %d points, depth %.1f, cell %d, river %s" % [P.get("n", "none"), v.goal.length() / 1000, v.path.size(), N.depth(N.wd(v.goal).x, N.wd(v.goal).y), N.cell(w.x, w.y), N.on_river(v)]); if P.is_empty() or v.path.size() < 2: return
	var q := Vector2(v.path[-2], v.path[-1]); v.pos = Map.local(q.x, q.y); v.last = v.pos; v.pi = v.path.size(); var L: Array = v.cargo.duplicate(); for y in L: y.pos = v.pos
	s = await upto(400, func(): return v.cargo.is_empty()); ok("lands there", s > 0 and L.any(func(y): return y.alive), "%.0f s" % s); s = await upto(500, func(): return P.owner == 1); ok("and takes the flag", P.owner == 1, "%.0f s, %s" % [s, P.n])
	if P.owner != 1: for y in L: print("DIAG ", y.type, " alive ", y.alive, " to flag ", roundi(y.pos.distance_to(g.ppos(P))), " goal ", roundi(y.pos.distance_to(y.goal)), " speed ", snappedf(y.speed, .1), " isle ", N.isle(N.wd(y.pos).x, N.wd(y.pos).y), " path ", y.path.size(), " h ", snappedf(y.pos.y, .1), " prog ", P.prog)
	var F: Array = g.points.filter(func(p): return p.n == "Battambang" or p.n == "Sisophon"); F[0].owner = 1; var sp: Dictionary = {kind = "flag", n = F[0].n, x = F[0].x, z = F[0].z}; var r: Array = g.spawn_pos("rboat", 1, sp); ok("the AI's river boat", not r.is_empty()); if r.is_empty(): return
	g._origin(r[0].x + Map.ox, r[0].z + Map.oz); var o: Ent = g.make_unit("rboat", 1, Vector3(0, r[0].y, 0), r[1]); var p0: Vector2 = N.wd(o.pos); var far := 0.0; for i in 30: await sim(5); far = maxf(far, N.wd(o.pos).distance_to(p0))
	ok("patrols its river", o.alive and far > 400 and N.floats(o, o.pos), "%.0f m" % far)
func shipsim() -> void: # what gets through to destroyers with all their weapons, which have to find the drones themselves. --case=03 picks cases
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "us"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(0); Engine.max_fps = 0
	var at_: Array = []; for q in Map.meta.SEA: if at_.size() < 12 and Map.height(q[0], q[1]) < -12 and at_.all(func(o) -> bool: return Vector2(o[0], o[1]).distance_to(Vector2(q[0], q[1])) > 22000): at_.append(q)
	var cases := [["usv", 1], ["usv", 4], ["kam", 1], ["kam", 5], ["kamj", 3], ["fpv", 1], ["fpv", 3], ["kam", 12], ["usv", 4, "player"], ["usv", 1, "player"], ["kam", 25], ["mst", 4], ["mst", 8], ["mst", 16], ["usv", 8]]; var only := ""; var secs := {mst = 100.0, usv = 330.0, kam = 160.0, kamj = 90.0, fpv = 150.0}; var from := {mst = 20000.0, usv = 4000.0, kam = 9000.0, kamj = 9000.0, fpv = 3000.0}
	for a in OS.get_cmdline_user_args(): if a.begins_with("--case="): only = a.substr(7)
	g._origin(at_[0][0], at_[0][1])
	for ci in cases.size():
		if only != "" and not str(ci) in only.split(","): continue
		var ty: String = cases[ci][0]; var n: int = cases[ci][1]; var L := []; g.drn.stats = {}; var far := {}
		for i in at_.size():
			var p := Map.local(at_[i][0], at_[i][1], 0.0); var e: Ent = g.make_unit("ship", 1, p, randf() * TAU, false, 0 if i % 4 == 3 else 1, ["us", "cn", "ru"][i % 3]); e.extra = true; e.ord = g.tr.order_at(at_[i][0], at_[i][1]); e.ord.done = 0.0; var D := []; if cases[ci].size() > 2: e.w = []
			var a0 := randf() * TAU
			for k in n:
				var a := a0 + (k - (n - 1) / 2.0) * .12; var o: Vector3 = p + Vector3(sin(a), 0, cos(a)) * (float(from[ty]) + k * 60)
				if ty == "usv": var u: Ent = g.make_unit("usv", 0, o, atan2(p.x - o.x, p.z - o.z)); u.extra = true; u.speed = 24.0; u.ord = g.tr.order_at(at_[i][0], at_[i][1], e); D.append(u); continue
				if ty == "mst": g.spotted[0][e] = 1e9; var ps: Dictionary = g._proj(g.W.mst, null, 0, p + (o - p).normalized() * (20000.0 + k * 250) + Vector3(0, 60, 0), Vector3(0, 60, 0), "missile", 200); ps.mx = g.W.mst.spd; ps.spd = 60.0; ps.tip = true; ps.tgt = e
				if ty == "mst": continue
				var op: Ent = g.make_unit(ty, 0, o, 0.0); op.extra = true; op.hp = 1e9; op.pos = o; var c0: int = g.drn.list.size(); g.drn.launch(op, op.w[0], p, e); op.w = []; if g.drn.list.size() > c0: D.append(g.drn.list[-1]); D[-1].pos.y = 90.0
			L.append({e = e, D = D, hp = e.hp, hit = 0, am = e.ammo.duplicate(), gen = e.gen})
		var h0: int = g.nav.hits[0]; var t := 0.0
		while t < secs[ty] and (L.any(func(q): return q.D.any(func(d): return d.alive)) or g.projs.any(func(z): return z.w.key == "mst")):
			g.step(.05); t += .05
			for q in L:
				for d in q.D:
					if d.alive and d.dom == "drone": d.px.tpt = q.e.center(); d.bat = 999.0
					if d.alive and g.spotted[1].get(d, 0.0) >= g.match_t and not far.has(d): far[d] = d.pos.distance_to(q.e.pos)
				if q.e.hp < q.hp: q.hit += roundi((q.hp - q.e.hp) / 1.0); q.hp = 1e7; q.e.hp = 1e7
				else: q.hp = q.e.hp
			if int(t * 20) % 60 == 0: await get_tree().process_frame
		if ty == "mst": print("SIM %d anti-ship missiles at each of %d destroyers, 1800 damage each: %s" % [n, L.size(), L.map(func(q): return "%s%s %d" % [q.e.fac, "" if q.gen else " old", q.hit])])
		var tot := 0; for q in L: tot += q.D.size()
		var got: int = g.nav.hits[0] - h0 if ty == "usv" else int(g.drn.stats.get("d_" + ty, [0, 0])[1]); var see := 0.0; for d in far: see += far[d] / far.size()
		for gen in 2: print("SIM   %s ships: damage from a full wave %d on average" % [["old", "modern"][gen], L.filter(func(q): return q.gen == gen).reduce(func(s, q): return s + q.hit, 0) / maxi(1, L.filter(func(q): return q.gen == gen).size())])
		var left := 0; for q in L: left += q.D.filter(func(d): return d.alive).size()
		print("SIM " + ("steered by a player who does not fire, " if cases[ci].size() > 2 else "") + "%d x %-4s at %d destroyers: %d of %d hit, %d never arrived, %d seen, first at %.0f m, %.0f s  %s  shells fired %s, distance left %s" % [n, ty, L.size(), got, tot, left, far.size(), see, t, g.drn.stats, L.map(func(q): return q.am[0] - q.e.ammo[0] if not q.e.w.is_empty() else 0), L.map(func(q): return q.D.filter(func(d): return d.alive).map(func(d): return roundi(d.pos.distance_to(q.e.pos))))])
		for e in g.ents: if e.unit and e.alive: e.alive = false; e.node.queue_free()
		g.drn.list.clear(); g.projs.clear(); g.step(.05)
func shield() -> void: # automatic defence: every gun and launcher has its own target, bursts leave the rest of the magazine
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(5); quiet(); g.cmd.set_auto(0); var D = g.shd
	var c: Array = Map.meta.SEA[40]; g._origin(c[0], c[1]); var e: Ent = g.make_unit("ship", 0, Vector3.ZERO, 0.0); e.extra = true; e.ord = g.tr.order_at(c[0], c[1]); e.ord.done = 0.0; g.step(.05)
	var shot := func(a: float, dist: float, w: Dictionary) -> Dictionary: var p: Dictionary = g._proj(w, null, 1, e.pos + Vector3(sin(a) * dist, 120, cos(a) * dist), -Vector3(sin(a), 0, cos(a)) * 300, "missile", 60); p.tgt = e; p.mx = 300.0; p.spd = 300.0; p.age = 99.0; return p
	D.state(e); e.dr = 1e9 # guns only
	var dry := -1.0; var t0: float = g.match_t
	for i in 12: # one missile after the other from ahead, until the magazine is empty
		var m: Dictionary = shot.call(0.0, 2600.0, g.W.hellfire); while not m.dead and not m.gone and g.projs.has(m): e.hp = e.d.hp; g.step(.05); if dry < 0 and e.sh.guns[0].rel > 0: dry = g.match_t - t0
		if i == 0: var G: Dictionary = e.sh.guns[0]; ok("a short burst leaves the rest of the magazine", G.left > 12 and G.left < 21 and G.rel <= 0, "%.1f of 21 s left" % G.left)
	var g0: Dictionary = e.sh.guns[0]; ok("many bursts empty it", dry >= 0 or g0.left < 13, "%.1f s left, reload %.0f s, empty after %.0f of %.0f s" % [g0.left, g0.rel, dry, g.match_t - t0]); g0.left = .2; g0.rel = 0.0
	for i in 40: # until the last round is gone
		if g0.rel > 0: break
		shot.call(0.0, 1500.0, g.W.hellfire); for k in 20: if g0.rel <= 0: g.step(.05)
	ok("then it loads for a minute", g0.rel > 55 and g0.rel <= 60, "%.0f s" % g0.rel); for q in g.projs: q.dead = true
	for i in 1230: g.step(.05)
	ok("and is full again", g0.left == 21.0 and g0.rel <= 0, "%.1f s" % g0.left); g0.left = 9.0; for i in 1300: g.step(.05)
	ok("a quiet crew fills it up", g0.left > 17, "%.1f s" % g0.left)
	e.dr = 0.0; e.da = 0; var i0: int = g.intc[0]; for i in 6: shot.call(i * TAU / 6, 9000.0, g.W.kh32)
	var most := 0; var tg := {}
	for i in 700: g.step(.05); e.hp = e.d.hp; most = maxi(most, g.projs.filter(func(p): return p.itgt != null and p.owner == e).size()); for q in e.sh.guns: if q.tgt is Dictionary and D.gun(q.k).p > 0: tg[q.k + str(q.yaw)] = 1
	ok("several missiles in the air at the same time", most >= 3 and most <= 4, "%d" % most); ok("six from all sides", g.intc[0] - i0 >= 3, "%d of 6 stopped, %d guns fired" % [g.intc[0] - i0, tg.size()])
	var light := func(t: String, f: String) -> int: return Map.meta.SHIELD.who[t][f].guns.filter(func(q): return Map.meta.SHIELD.guns[q[0]].p == 0).size()
	ok("machine guns only where they are real", light.call("ship", "us") == 6 and light.call("ship", "ru") == 2 and light.call("ship_old", "cn") == 4 and light.call("ship", "cn") + light.call("cv", "cn") + light.call("cv", "ru") + light.call("ship_old", "us") + light.call("ship_old", "ru") == 0)
	var bad := []; for t in Map.meta.SHIELD.who: for f in Map.meta.SHIELD.who[t]: for q in Map.meta.SHIELD.who[t][f].get("guns", []): var K: Dictionary = Map.meta.SHIELD.guns[q[0]]; if K.p > 0 and (K.secs < 20 or K.secs > 35): bad.append(q[0])
	ok("close-in guns fire 20 to 35 s", bad.is_empty(), str(bad))
	# SM-2 and SM-6
	ok("SM-6 on board", e.w.any(func(w): return w.key == "sm6"), str(e.w.map(func(w): return w.n))); var s: Ent = g.make_unit("ship", 1, Vector3(6000, 0, 0), 0.0, false, 1, "ru"); s.extra = true; s.ord = g.tr.order_at(c[0] + 6000, c[1]); s.ord.done = 0.0; s.w = []; s.dr = 1e9; s.sh = {}; D.state(s); for q in s.sh.guns: q.rel = 1e9
	ok("SM-2 may be fired at ships", g.can_hit(g.W.sm2, s) and g.can_hit(g.W.sm6, s) and not g.can_hit(g.W.hhq9, s)); var h0: float = s.hp; g.impact(g._proj(g.W.sm2, e, 0, s.pos, Vector3.ZERO, "missile", 5), s, "unit"); ok("with a small effect", h0 - s.hp > 300 and h0 - s.hp < 500, "%.0f" % (h0 - s.hp))
	g.spotted[0][s] = 1e9; var use: int = g.ai_weapon(e, s, 6000.0, true); ok("only when nothing better is there", use >= 0 and e.w[use].lock != "air", e.w[use].n if use >= 0 else "none"); s.hp = 1e7
	ok("it can stop some ballistic missiles", D._bal(e, D.table(e).msl) and not D._bal(e, Map.meta.SHIELD.who.pd.us.msl))
	# a sea drone from the side while the ship fights the destroyer
	e.tgt = s; var u: Ent = g.make_unit("rboat", 1, Vector3(-3000, 0, 500), 0.0); u.extra = true; u.ord = g.tr.order_at(c[0] - 3000, c[1] + 500); u.ord.done = 0.0; g.spotted[0][u] = 1e9; var am: int = e.ammo[0]; for i in 200: g.step(.05); g.spotted[0][u] = 1e9
	ok("the main gun takes the boat, missiles the ship", (e.sh.deck == u or not u.alive) and e.ammo[0] != am or not u.alive, "deck %s, boat alive %s" % [e.sh.deck.d.n if e.sh.deck != null else "none", u.alive]); if u.alive: g.kill(u, null)
	g.kill(s, null); var j: Ent = g.make_unit("jet", 1, Vector3(0, 300, 1500), PI); j.extra = true; j.gnd = false; j.op = {}; e.dr = 1e9; g.live.append(j); var jh: float = j.hp
	for i in 100: g.spotted[0][j] = 1e9; j.pos = Vector3(0, 300, 1500); j.vel = Vector3(0, 0, -150); g.shd.update(.05); g.match_t += .05
	ok("the guns shoot at a plane in range", not j.alive or j.hp < jh, "%.0f of %.0f" % [j.hp, jh]); if j.alive: g.kill(j, null)
	e.da = 3; e.dr = 12.0; e.sh.guns[1].left = 7.0; var P: Array = D.pack(e); e.sh = {}; e.da = 0; D.unpack(e, P); ok("the magazines are saved", e.da == 3 and e.dr == 12.0 and e.sh.guns[1].left == 7.0); ok("the player sees what is left", "Phalanx" in D.line(e), D.line(e))
	# soldiers with missiles spread over the tanks
	var hq: Array = Map.meta.SITES.th; g._origin(hq[0].x + 1500, hq[0].z + 1500); var L := []; for i in 3: var v: Ent = g.make_unit("tank", 1, Vector3((i - 1) * 60, 0, 700), 0.0); v.extra = true; v.pos.y = Map.gh(v.pos); g.spotted[0][v] = 1e9; L.append(v)
	var q: Ent = g.make_unit("inf", 0, Vector3.ZERO, 0.0); q.extra = true; q.pos.y = Map.gh(q.pos); g.live = g.ents.filter(func(x): return x.alive); g._sort_big(1.0); D.claims = {}; g.pick_target(q); var a: Ent = q.tgt; q.tgt = null; D.claims = {a: 1}; g.pick_target(q); ok("soldiers leave a target to the one who already fired", a != null and q.tgt != null and q.tgt != a, "%s" % [L.map(func(x): return x == a)])
	await snap("shield")
func plan() -> void: # missile attacks planned before the first launch
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); var P = g.pln; var V = g.hud.plan; g.sup = [0.0, 0.0]
	var c: Array = Map.meta.SEA[40]; g._origin(c[0], c[1]); var D := []
	for i in 2: var s: Ent = g.make_unit("ship", 0, Vector3(i * 1500, 0, 0), 0.0, false, 1, "us", "land"); s.extra = true; s.ord = g.tr.order_at(c[0] + i * 1500, c[1]); s.ord.done = 0.0; D.append(s)
	g.step(.05); g.cmd.sel = D.duplicate(); await tap(KEY_F2); await frames(4); ok("F2 opens the planner", V.box.visible); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect()))
	var B: Array = []; for s in g.sites[1]: for b in s.structs: if b.alive and not b.aux and b.type != "sam" and b.pos.distance_to(D[0].pos) < 280000: B.append(b)
	for s in g.sites[1]: for b in s.structs: if b.aux or b.type == "sam": g.kill(b, null)
	B.sort_custom(func(a, b): return a.pos.distance_to(D[0].pos) < b.pos.distance_to(D[0].pos)); var A: Ent = B[0]; var Z: Ent = B[1]; V.vc = Vector2(A.pos.x + Map.ox, A.pos.z + Map.oz); V.span = 3000.0; V.click(V._at(V.vc), 1); ok("a click on a building adds it", P.targets.size() == 1 and P.targets[0].e == A, str(P.targets.map(func(T): return P.name_(T))))
	var n0: int = P.targets[0].n; V.click(V._at(V.vc), 1); ok("another click adds a missile", P.targets[0].n == n0 + 1); V.click(V._at(V.vc), -1); ok("a right click takes one away", P.targets[0].n == n0); P.targets[0].n = 5; P.add(Z.pos.x + Map.ox, Z.pos.z + Map.oz, Z).n = 4; P.add(A.pos.x + Map.ox + 900, A.pos.z + Map.oz + 900).n = 3; V._refresh(); await frames(4); await snap("plan")
	V.span = 60000.0; await frames(3); await snap("plan_wide"); ok("the missiles are shared among both ships", P.share().got == [5, 4, 3] and P.share().L.filter(func(q): return q.u == D[0]).size() == 6, str(P.share().got)); ok("they keep them meanwhile", g.ai_weapon(D[0], A, 1e5, true) < 0)
	P.targets[2].n = 9; ok("more than they have", P.share().got == [5, 4, 7], str(P.share().got)); P.targets[2].n = 3; var hp: Array = [A.hp, Z.hp]; var n: int = P.launch(); ok("launch", n == 12 and P.jobs.size() == 12 and P.targets.is_empty(), g.hud.msg_s); await tap(KEY_F2); ok("F2 closes it", not V.box.visible)
	var hit := {}; var t0: float = g.match_t; g.cmd.sel = []; for s in g.sites[1]: for b in s.structs: if b.aux: b.out = true
	var up := {}; var born := {}
	for i in 24000:
		g.step(.05); for e in g.live: if e.type in ["ciws", "sam", "pd", "abm"]: e.out = true
		for p in g.projs: if p.w.key == "toma" and not born.has(p.node.get_instance_id()): born[p.node.get_instance_id()] = g.match_t
		for p in g.projs: if p.w.key == "toma": up[p.node.get_instance_id()] = g.match_t
		if i % 100 == 0: await get_tree().process_frame
		if P.jobs.is_empty() and not g.projs.any(func(p): return p.w.key == "toma"): break
	var ends: Array = up.values(); ends.sort(); ok("all twelve flew", up.size() == 12, "%d, launched over %.0f s" % [up.size(), born.values().max() - born.values().min()]); ok("they arrive together", ends[-1] - ends[0] < 25, "within %.0f s after %.0f s" % [ends[-1] - ends[0], ends[-1] - t0])
	ok("and hit", (not A.alive or A.hp < hp[0]) and (not Z.alive or Z.hp < hp[1]), "%s %.0f of %.0f, %s %.0f of %.0f" % [A.d.n, A.hp, hp[0], Z.d.n, Z.hp, hp[1]])
	# rocket launchers and soldiers
	var hq: Dictionary = g.sites[0][0]; g._origin(hq.x + 1200, hq.z + 1200); var m: Ent = g.make_unit("mlrs", 0, Vector3.ZERO, 0.0, false, 1, "us"); m.extra = true; m.pos.y = Map.gh(m.pos); var i1: Ent = g.make_unit("inf", 0, Vector3(40, 0, 0), 0.0, false, 1, "us"); i1.extra = true; i1.pos.y = Map.gh(i1.pos); var tk: Ent = g.make_unit("tank", 1, Vector3(0, 0, 900), 0.0); tk.extra = true; tk.pos.y = Map.gh(tk.pos); tk.w = []; g.spotted[0][tk] = 1e9; g.step(.05); g.spotted[0][tk] = 1e9
	ok("launchers and soldiers take part", P.carries(m) and P.carries(i1)); g.cmd.sel = [m]; P.add(hq.x + 1200, hq.z + 16000).n = 4; P.turn_kind(P.targets[0]); ok("the kind can be chosen", P.targets[0].w != "", P.targets[0].w); P.targets[0].w = ""; var prev: Dictionary = m.ord; ok("the launcher gets four rockets ready", P.launch() == 4, g.hud.msg_s); ok("and stands still", P.busy(m) and P.order(m) == prev); var am: Array = m.ammo.duplicate(); for i in 900: g.step(.05)
	ok("it fires them and is free again", m.ammo != am and P.jobs.is_empty() and not P.busy(m), "%s to %s" % [am, m.ammo]); g.cmd.sel = [i1]; tk.hp = tk.d.hp; P.targets.clear(); g.spotted[0][tk] = 1e9; P.add(tk.pos.x + Map.ox, tk.pos.z + Map.oz, tk).n = 1; i1.rel.fill(0.0); for k in i1.w.size(): i1.ammo[k] = i1.w[k].mag
	var one: int = P.share().got[0]; ok("a soldier with a missile", one == (1 if g.eye(i1, tk) else 0), "%d, sees it %s" % [one, g.eye(i1, tk)])
	var x: Dictionary = g.save.pack(); ok("the list is saved", x.plan.size() == P.targets.size(), str(x.plan)); P.launch(); P.cancel(); ok("stop", P.jobs.is_empty() and P.held.is_empty())
	# fog: an enemy that is out of sight is not followed
	P.targets.clear(); var F: Dictionary = P.add(tk.pos.x + Map.ox, tk.pos.z + Map.oz, tk); P.at(F); g.spotted[0].erase(tk); var x0: float = F.x; tk.pos.x += 500; P.at(F); ok("an enemy nobody sees is not followed", F.x == x0)
	# one unit
	P.clear(); g._origin(c[0], c[1]); D[0].ammo[1] = 8; D[0].rel[1] = 0.0; g.cmd.possess(D[0]); await frames(6); await tap(KEY_F2); await frames(3); ok("also as one ship", V.box.visible and P.shooters() == [D[0]] and g.still); P.add(A.pos.x + Map.ox, A.pos.z + Map.oz, A if A.alive else null).n = 3; V._refresh(); await snap("plan_ship"); V.go.pressed.emit(); await tap(KEY_F2); await frames(3); ok("closed, the battle goes on", not g.still and not V.box.visible); await sim(14); ok("three launched", D[0].ammo[1] == 5, "%d left" % D[0].ammo[1]); await snap("plan_hud")
func standoff() -> void: # planes that fire from far away: scripts/standoff.gd, plan.gd. Cases 0 to 4 can run at the same time
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); g.cmd.reinf = false; g.set_process(false); Engine.max_fps = 0; g.sup = [0.0, 0.0]
	if C in [-1, 0]: await _so_ship()
	if C in [-1, 1]: await _so_base()
	if C in [-1, 2]: await _so_sead()
	if C in [-1, 3]: await _so_plan()
	if C in [-1, 4]: await _so_rest()
	g.set_process(true)
func _so_plane(ty: String, kit: String, w: Vector2, t := 0, fc := "") -> Ent: # at cruising height, nose to the south
	var p := Map.local(w.x, w.y, 0); var u: Ent = g.make_unit(ty, t, p, 0.0, false, 1, fc if fc != "" else ["us", "ru"][t], kit); u.extra = true; g.ops.lift(u, 7000.0); g.ops.fill(u); u.speed = u.d.spd; u.fwd = Vector3(0, 0, 1); u.vel = u.fwd * u.speed; g.live.append(u); return u
func _so_fly(u: Ent, e: Ent, secs: float, stop: Callable) -> Dictionary: # {near: closest it came, shots: missiles fired, at: distance of the first shot, t: seconds}
	var R := {near = 1e9, shots = 0, at = 0.0, t = 0.0}
	while R.t < secs and u.alive:
		if e.unit: g.spotted[u.team][e] = g.match_t + 5
		g.step(.05); R.t += .05; if int(R.t * 20) % 60 == 0: await frames(1)
		var d := Vector2(u.pos.x - e.pos.x, u.pos.z - e.pos.z).length(); if e.alive: R.near = minf(R.near, d)
		for p in g.projs: if p.owner == u and p.w.k == "missile" and p.w.lock != "air" and not p.has("told"): p.told = 1; R.shots += 1; if R.shots == 1: R.at = d
		if stop.call(): break
	if not u.alive: print("lost: ", u.last_hit if "last_hit" in u else "", " ", u.pos, " ground ", Map.ghw(u.pos), " speed ", u.speed, " ", g.hud.msg_s)
	return R
func _so_ship() -> void: # LRASM at a destroyer
	var S = g.sto; var c: Array = Map.meta.SEA[40]; var w := Vector2(c[0], c[1]); g._origin(w.x, w.y); var e: Ent = g.make_unit("ship", 1, Vector3.ZERO, 0.0, false, 1, "ru"); e.extra = true; e.ord = g.tr.order_at(w.x, w.y); e.ord.done = 0.0; var hp: float = e.hp
	var u := _so_plane("bomber", "ship", w + Vector2(0, -90000)); g.cmd.sel = [u]; g.cmd.order(w, e); g.cmd.sel = []; var fired := [0]
	var R: Dictionary = await _so_fly(u, e, 900, func(): return u.ammo[0] == 0)
	ok("it fires near the end of the range", R.at > 50000 and R.at < 57000, "%.1f km" % (R.at / 1000)); ok("and stays outside", R.near > 48000, "closest %.1f km, %d missiles" % [R.near / 1000, R.shots]); ok("a full magazine for a ship that defends itself", R.shots == 8, "%d" % R.shots)
	if not e.alive: e = g.make_unit("ship", 1, Map.local(w.x, w.y), 0.0, false, 1, "ru"); e.extra = true; e.ord = g.tr.order_at(w.x, w.y); g.live.append(e)
	e.hp = 1e6; g.cmd.sel = [u]; g.cmd.order(w, e); g.cmd.sel = []; ok("while it loads it says so", g.cmd.doing(u)[0].begins_with("Outside the reach"), g.cmd.doing(u)[0])
	R = await _so_fly(u, e, 1500, func(): return not u.op.is_empty()); ok("out of missiles it flies home by itself", u.op.get("st", "") == "inb" and R.near > 45000, "%s after %.0f s, closest %.1f km, %d more missiles" % [u.op.get("st", "-"), R.t, R.near / 1000, R.shots]); ok("the order stays for the next flight", u.ord.get("tgt") == e)
	# mixed bombs and missiles: the missiles first, and no bombs into the air defence
	g.kill(u, null); u = _so_plane("sbomb", "mix", w + Vector2(0, -70000)); u.res = [1, 1, 0]; g.cmd.sel = [u]; g.cmd.order(w, e); g.cmd.sel = []; R = await _so_fly(u, e, 500, func(): return not u.op.is_empty()); ok("a mixed load does not go in with bombs", u.op.get("st", "") == "inb" and R.near > 45000 and R.shots == 2, "closest %.1f km, %d missiles" % [R.near / 1000, R.shots])
func _so_base() -> void: # JASSM-ER, CJ-20 and Kh-101 at buildings
	var S = g.sto; var B: Array = []; for s in g.sites[1]: for b in s.structs: if b.alive and not b.aux and b.type in ["hq", "depot", "bar", "air"]: B.append(b)
	for s in g.sites[1]: for b in s.structs: if b.alive and (b.aux or b.type == "sam"): g.kill(b, null)
	B.sort_custom(func(a, b): return a.pos.x < b.pos.x); var k := 0
	for q in [["us", "bomber"], ["us", "sbomb"], ["cn", "bomber"], ["ru", "sbomb"]]:
		B = B.filter(func(b): return b.alive); var e: Ent = B[k * 3 % B.size()]; k += 1; var w := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); g._origin(w.x, w.y); e.hp = e.d.hp; var m: Dictionary = g.W[Map.meta.LAND[q[0]]]
		var from := w + Vector2(0, 175000); for i in 24: var f := w + Vector2(0, 175000).rotated(TAU * i / 24); if Map.in_bounds(Map.local(f.x, f.y)): from = f; break
		var u := _so_plane(q[1], "land", from, 0, q[0]); ok("%s carries %s" % [u.d.n, m.n], u.w.size() == 1 and u.w[0].n == m.n, "%d on board, twice" % u.w[0].mag); g.cmd.sel = [u]; g.cmd.order(w, e); g.cmd.sel = []; 
		var R: Dictionary = await _so_fly(u, e, 1500, func(): return not e.alive or u.ammo[0] == 0 and not g.projs.any(func(p): return p.w.strat)); ok("fired from far away", R.at > 125000 and R.at < 140000 and R.near > 115000, "%.0f km, closest %.0f km" % [R.at / 1000, R.near / 1000]); ok("and it is destroyed", not e.alive or e.hp < e.d.hp * .5, "%s, %.0f of %.0f, %d missiles, %.0f s" % [e.d.n, e.hp, e.d.hp, R.shots, R.t]); e.hp = e.d.hp; g.kill(u, null); g.projs.filter(func(p): p.life = 0.0; return false)
	# without an order they choose a base by themselves
	g.S.fb = "us"; var c: Ent = B[0]; g._origin(c.pos.x + Map.ox, c.pos.z + Map.oz); g.cmd.set_auto(2); var at := Vector2(c.pos.x + Map.ox, c.pos.z + Map.oz); var v := _so_plane("bomber", "land", at.move_toward(Vector2.ZERO, 90000)); v.extra = false; g.pick_target(v); ok("they find a base from far away", v.tgt != null and not v.tgt.unit, v.tgt.d.n if v.tgt != null else "-"); g.cmd.set_auto(0); g.kill(v, null)
func _so_sead() -> void: # an F-16 with AARGM-ER at a long-range battery
	var L := []; for s in g.sites[1]: for b in s.structs: if b.type == "sam" and b.alive: L.append(b)
	var e: Ent = L[0]; var w := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); g._origin(w.x, w.y); for s in g.sites[1]: for b in s.structs: if b != e and (b.aux or b.type == "sam"): b.out = true
	e.w = []; e.hp = 1e6; var from := w.move_toward(Vector2.ZERO, 60000); g.opt.v.mute = true; g.spotted[0][e] = 1e9; var u := _so_plane("lfgt", "sead", from); g.cmd.sel = [u]; g.cmd.order(w, e); g.cmd.sel = []
	var R: Dictionary = await _so_fly(u, e, 420, func(): return u.ammo[2] == 0); ok("anti-radar missiles from far away", R.at > 22000 and R.at < 29500, "%.1f km" % (R.at / 1000)); ok("it does not fly on to the battery", R.near > 20000, "closest %.1f km, %d missiles" % [R.near / 1000, R.shots])
	e.mute = g.match_t + 100; var i: int = range(u.w.size()).filter(func(x): return u.w[x].arm)[0]; u.ammo[i] = 4; u.rel[i] = 0.0; var was: int = u.ammo[i]; R = await _so_fly(u, e, 90, func(): return false); ok("a radar that is off: it waits outside", u.ammo[i] == was and R.near > 19000, "%.1f km" % (R.near / 1000))
	# a target nobody defends: guns and bombs as before, once the missiles are gone
	var t: Ent = g.make_unit("tank", 1, Vector3(3000, 0, 0), 0.0); t.extra = true; t.pos.y = Map.gh(t.pos); t.hp = 1e6; g.live.append(t); g.spotted[0][t] = 1e9; g.kill(e, null); g.awy.clear(); for s in g.sites[1]: for b in s.structs: if b.type in ["sam", "msl"] and b.alive: g.kill(b, null)
	u.ammo[3] = 0; u.res[3] = 0; u.rel[3] = 0.0; ok("without air defence it may go closer", not g.sto.barred(u, t)); g.awy.mem[0][t] = [t.pos.x + Map.ox, t.pos.z + Map.oz, 9000.0, 0.0, INF]; ok("with it, it may not", g.sto.barred(u, t)); g.awy.clear()
func _so_plan() -> void: # F2: a bomber and a destroyer at the same target
	var P = g.pln; var V = g.hud.plan; var c: Array = Map.meta.SEA[40]; var w := Vector2(c[0], c[1]); g._origin(w.x, w.y); var e: Ent = g.make_unit("ship", 1, Vector3.ZERO, 0.0, false, 1, "ru"); e.extra = true; g.shd.types["ship/ru/1"] = {}; e.w = []; e.hp = 1e6; e.ord = g.tr.order_at(w.x, w.y); e.ord.done = 0.0; g.spotted[0][e] = 1e9
	var u := _so_plane("sbomb", "ship", w + Vector2(0, -130000)); var u2 := _so_plane("bomber", "ship", w + Vector2(20000, -75000)); g.cmd.sel = [u, u2]; g.step(.05); await tap(KEY_F2); await frames(3); ok("bombers open the planner", V.box.visible and P.shooters().size() == 2)
	P.add(w.x, w.y, e).n = 14; V._refresh(); await frames(3); await snap("plan_bomber"); ok("missiles of both", P.share().got == [14] and P.share().L.any(func(q): return q.u == u) and P.share().L.any(func(q): return q.u == u2), str(P.share().got)); var n: int = P.launch(); ok("launch", n == 14, g.hud.msg_s); await tap(KEY_F2)
	var ends := []; var up := {}; var near := 1e9; var hp: float = e.hp; var from := []
	for i in 24000:
		g.spotted[0][e] = g.match_t + 5; g.step(.05); if i % 60 == 0: await frames(1)
		for p in g.projs:
			if not p.w.anti: continue
			if not p.has("told"): p.told = from.size(); from.append(p.owner.pos.distance_to(e.pos))
			up[p.told] = g.match_t
		for q in [u, u2]:
			if not P.job(q).is_empty(): near = minf(near, q.pos.distance_to(e.pos))
			else: q.res.fill(0); for x in q.w.size(): q.ammo[x] = 0 # only what was planned
		if P.jobs.is_empty() and not g.projs.any(func(p): return p.w.anti): break
	ends = up.values(); ends.sort(); ok("all of them flew", up.size() == 14, "%d, from %.0f to %.0f km" % [up.size(), from.min() / 1000, from.max() / 1000]); ok("together", ends[-1] - ends[0] < 25, "within %.0f s" % (ends[-1] - ends[0])); ok("the bombers stay outside", near > 44000, "closest %.1f km" % (near / 1000)); ok("and they hit", e.hp < hp - 14000, "%.0f damage" % (hp - e.hp)); ok("they are free again", not P.busy(u) and not P.busy(u2) and u.ord.is_empty()); g.shd.types.clear()
	g.cmd.sel = []; ok("without a selection fighters stay out of it", not P.shooters().any(func(q): return g.fgt(q)))
func _so_rest() -> void: # research, AI loadouts, the player at the controls
	var T = g.tech; g.S.prog = true; ok("the loadout needs research", not g.ld.ready(0, "bomber", "us", 1).has("land")); ok("named after the missile", T.title(0, "land2") == "AGM-158B JASSM-ER" and T.title(0, "ru:land2").begins_with("Kh-101"), T.title(0, "ru:land2")); ok("Russia needs the Tu-160", T.needs(0, "ru:land2") == ["ru:sbomb2"] and T.needs(0, "us:land2") == ["us:bomber2"])
	T.give(0, "land2"); ok("then it is there", g.ld.ready(0, "bomber", "us", 1).has("land") and g.ld.ready(0, "sbomb", "us", 1).has("land")); T.queue[0].clear(); T.add(0, "cn:land2"); ok("the queue takes what it needs", T.queue[0].has("cn:bomber2"), str(T.queue[0].size())); T.queue[0].clear(); g.S.prog = false
	var n := 0; for i in 200: if g.ld.for_ai(1, "bomber", "cn", 1) == "land": n += 1
	ok("the AI takes them too", n > 10 and n < 120, "%d of 200" % n)
	var a := Vector2(g.points[0].x, g.points[0].z); g._origin(a.x, a.y); var u := _so_plane("sbomb", "land", a); g.cmd.possess(u); await frames(3); g.guide.mark = {x = a.x, z = a.y + 90000}; var p: Vector3 = g.sto.place(u, u.w[0], u.pos); ok("the player's go to the marker", absf(p.z - Map.local(0, a.y + 90000).z) < 5 and p.y < 2000); g.guide.mark = {x = a.x, z = a.y + 190000}; ok("not further than they fly", g.sto.place(u, u.w[0], u.pos) == Vector3.INF and "Out of range" in g.hud.msg_s, g.hud.msg_s); g.guide.mark = {}
func travel() -> void: # cruising height, the way around air defence, points at the start: scripts/airway.gd. Cases 0 to 6 can run at the same time
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(1); g.cmd.reinf = false; Engine.max_fps = 0; g.set_process(false); var a: Vector2 = Map.geo(14.3, 103.2) if Map.has_method("geo") else Vector2(g.points[0].x, g.points[0].z)
	for k in 3: if C in [-1, k]: await _travel_level(k, a)
	if C in [-1, 3]: await _travel_way(a)
	if C in [-1, 5]: await _travel_pilot()
	if C in [-1, 6]: await _travel_points()
	g.set_process(true)
func _travel_level(k: int, a: Vector2) -> void: # every plane of one country over the hills
	var f: String = ["us", "cn", "ru"][k]; g._origin(a.x, a.y); var L := []; var S := {}; var n := 0
	for ty in ["jet", "lfgt", "hfgt", "cas", "sbomb", "bomber", "awacs", "aew", "cargo"]: for gen in [1, 0]:
		if gen == 0 and not Map.meta.FAC[f].odef.has(ty): continue
		var u: Ent = g.make_unit(ty, 0, Vector3(n * 700 - 4000, 0, 0), 0.0, false, gen, f); u.extra = true; g.ops.lift(u, maxf(500, g.awy.cruise(u) - 700)); u.fwd = Vector3(-1, 0, 0); u.speed = u.d.minSpd * 1.3; u.vel = u.fwd * u.speed; u.ord = g.tr.order_at(a.x - 150000, a.y + n * 500); if ty == "cargo": u.cargo = [g.make_unit("inf", 0, u.pos, 0.0, false, 1, f)]; u.cargo[0].in_v = u
		u.goal = Map.local(u.ord.x, u.ord.z); n += 1; L.append(u); S[u] = {t = -1.0, lo = 1e9, hi = -1e9, y = 0.0, v = 1e9, g = 0.0}
	for s in g.sites[1]: for e in s.structs: if e.aux: g.kill(e, null) # only the way they fly counts here
	for i in 5200:
		g.spawn_t[1] = 1e9 # no Red fighters
		g.step(.05)
		if i % 25 == 0: await get_tree().process_frame
		for u in L:
			if not u.alive and not S[u].has("dead"): S[u].dead = 1; print("LOST %s at %.0f s, %.0f m high, %.0f m/s; red units %s" % [u.d.n, i * .05, u.pos.y - Map.ghw(u.pos), u.speed, g.live.filter(func(e): return e.team == 1 and e.unit).map(func(e): return e.d.n)])
			if not u.alive: continue
			var q: Dictionary = S[u]; var to: float = g.awy.level(u); if q.has("to") and absf(to - q.to) > 1000: if q.t >= 0 and to < q.to: q.end = 1 # it goes down before it arrives: once, that is no hill
			q.to = to; if q.has("end"): continue
			if q.t < 0 and absf(u.pos.y - g.awy.level(u)) < 60: q.t = i * .05
			if q.t < 0 or i * .05 < q.t + 25: continue
			q.lo = minf(q.lo, u.pos.y); q.hi = maxf(q.hi, u.pos.y); q.y = maxf(q.y, absf(u.fwd.y)); q.v = minf(q.v, u.speed); q.g = maxf(q.g, Map.ghw(u.pos))
	var bad := []; var never := []
	for u in L:
		var q: Dictionary = S[u]; print("CRUISE %-26s %5.0f m after %4.0f s · then %5.0f to %5.0f m, nose at most %.1f deg, slowest %3.0f m/s (stall %3.0f) · ground up to %4.0f m" % [u.d.n, g.awy.cruise(u), q.t, q.lo, q.hi, rad_to_deg(asin(minf(1, q.y))), q.v, u.d.minSpd, q.g])
		if not u.alive or q.t < 0: never.append(u.d.n)
		elif q.hi - q.lo > 700 or q.y > .13 or q.v < u.d.minSpd * 1.1: bad.append(u.d.n)
	ok(f + ": every plane reaches its cruising height", never.is_empty(), str(never)); ok(f + ": and stays level over the hills", bad.is_empty(), str(bad)); ok(f + ": between 2 and 7 km", L.all(func(u): return g.awy.cruise(u) >= 1800 and g.awy.cruise(u) <= 7000))
func _travel_way(a: Vector2) -> void: # one missile site in the middle of the way
	g._origin(a.x, a.y); var W = g.awy; var s: Ent = null; for S in g.sites[1]: for e in S.structs: if e.type == "sam" and s == null: s = e
	for S in g.sites[1]: for e in S.structs: if e != s and e.aux: g.kill(e, null)
	s.alive = true; s.out = false; s.hp = s.d.hp; s.built = true; s.pos = Map.local(a.x - 60000, a.y, Map.height(a.x - 60000, a.y)); g.spotted[0].erase(s); g.live = g.ents.filter(func(e): return e.alive and e.in_v == null); var r: float = W.reach(s); ok("a site with long reach", r > 30000, g.hud.km(r))
	var A := {}; var mk := func(ty: String, direct: bool, n: int) -> Ent:
		var u: Ent = g.make_unit(ty, 0, Vector3(0, 0, n * 300), 0.0, false, 1, "us"); u.extra = true
		if u.dom == "jet": g.ops.lift(u, 3000); u.fwd = Vector3(-1, 0, 0); u.speed = u.d.spd; u.vel = u.fwd * u.speed
		else: u.pos.y = Map.gh(u.pos) + 60
		u.direct = direct; u.ord = g.tr.order_at(a.x - 120000, a.y); u.goal = Map.local(a.x - 120000, a.y); A[u] = 1e9; return u
	var u0: Ent = mk.call("cargo", false, 0); u0.cargo = [g.make_unit("inf", 0, u0.pos, 0.0, false, 1, "us")]; u0.cargo[0].in_v = u0
	g.step(.05); await sim(2); ok("nobody knows it: straight on", W.path(u0).size() <= 1, str(W.path(u0).size())); g.fog.find(s); await sim(6); ok("found: a way around it", W.path(u0).size() > 1, str(W.path(u0).size()))
	var P: PackedVector2Array = g.cmd.way(u0, g.cmd.dest(u0)); ok("the map shows it", P.size() > 2, str(P.size())); s.w = s.w.duplicate(); var weapons: Array = s.w; s.w = [] # it does not shoot: only the way counts
	W.mem[0][s] = [s.pos.x + Map.ox, s.pos.z + Map.oz, r, s.pos.y, INF]; var u1: Ent = mk.call("cargo", true, 1); u1.cargo = [g.make_unit("inf", 0, u1.pos, 0.0, false, 1, "us")]; u1.cargo[0].in_v = u1; var u2: Ent = mk.call("jet", false, 2); var u3: Ent = mk.call("uh60", false, 3); u3.cargo = [g.make_unit("inf", 0, u3.pos, 0.0, false, 1, "us")]; u3.cargo[0].in_v = u3; var u4: Ent = mk.call("heli", false, 4)
	for i in 700:
		await sim(1.0)
		for u in A: if u.alive and not u.gnd: A[u] = minf(A[u], Vector2(u.pos.x - s.pos.x, u.pos.z - s.pos.z).length())
	ok("the transport plane stays outside", A[u0] > r and A[u0] < r + 6000, "%.1f km, reach %.1f km" % [A[u0] / 1000, r / 1000]); ok("<Straight on> flies through", A[u1] < 3000, "%.1f km" % (A[u1] / 1000)); ok("a fighter stays outside", A[u2] > r - 1500, "%.1f km" % (A[u2] / 1000)); ok("a transport helicopter too", A[u3] > r, "%.1f km, %s" % [A[u3] / 1000, str(g.cmd.doing(u3))]); ok("and an attack helicopter", A[u4] > r, "%.1f km" % (A[u4] / 1000))
	s.w = weapons; g.cmd.sel = [u4]; g.cmd.offroad(); g.cmd._refresh(); ok("the button sends one straight", u4.direct and not g.cmd.bt.off.disabled and g.cmd.bt.off.button_pressed); var sv: Dictionary = g.save.pack(); ok("saved", sv.ents.any(func(q): return q is Dictionary and q.get("direct", false)))
	var D := []; seed(4); for i in 40: D.append([a.x - 120000 + randf() * 240000, a.y - 90000 + randf() * 180000, randf_range(8000, 45000)]) # a map full of launchers
	var worst := 0.0; var in_ := 0
	for i in 12:
		var p := a + Vector2(-125000, -60000 + i * 10000); var q := a + Vector2(125000, 60000 - i * 10000); var t := Time.get_ticks_usec(); var R: PackedVector2Array = W.route(p, q, D); worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0); in_ += R.size()
	ok("finding a way among 40 sites is quick", worst < 60, "%.1f ms at most, %d corners" % [worst, in_])
func _travel_pilot() -> void: # the player's autopilot: climbs, stays level, I goes straight
	g.hud.to_menu(); g.S.role = "fight"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(true); g.hud.show(); g.awy.straight = false
	for ty in ["cargo", "lfgt"]:
		var u: Ent = await airborne(ty, 700); g.guide.put(u.pos.x + Map.ox - 90000, u.pos.z + Map.oz + 30000); await tap(KEY_K); var up: float = g.awy.level(u) if g.pil.hold.fast else g.awy.cruise(u); ok(ty + ": K climbs to cruising height, a fighter higher on a long way", absf(g.pil.hold.alt - up) < 700 and g.pil.hold.fast == (ty == "lfgt"), g.hud.msg_s); await snap("travel_" + ty); g.set_process(false); await sim(110 if g.pil.hold.fast else 200); var y0 := u.pos.y; var lo := y0; var hi := y0; var ny := 0.0
		for i in 30 if g.pil.hold.fast else 60: await sim(1); lo = minf(lo, u.pos.y); hi = maxf(hi, u.pos.y); ny = maxf(ny, absf(u.fwd.y))
		ok(ty + ": level flight", u.alive and hi - lo < 250 and y0 > up - 300 and ny < .1, "%.0f to %.0f m, nose %.1f deg, %.0f km/h" % [lo, hi, rad_to_deg(asin(ny)), u.speed * 3.6]); g.set_process(true); await frames(2)
		var s0: bool = g.awy.straight; await tap(KEY_I); ok(ty + ": I changes the way", g.awy.straight != s0, g.hud.msg_s); g.redeploy(); await frames(2)
	g.set_process(false)
func _travel_points() -> void: # points at the start
	g.hud.to_menu(); await frames(3); g.S.mode = "capture"; g.S.pts = 2000; g.hud._mode_rows(); await snap("travel_menu"); ok("the menu fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.menu.get_child(0).get_rect()) and g.hud.menu.size.y <= g.hud.size.y + 1, "%v" % g.hud.menu.size)
	var B: Array = g.hud.m_row.pts.get_child(1).get_children(); ok("four sizes, endless and your own", B.size() == 7 and B[4].text == "Endless" and B[5].text == "Custom" and not B[6].visible, str(B.size())); B[4].pressed.emit(); ok("endless", g.S.pts == 0 and g.endless()); B[2].pressed.emit(); ok("3,000", g.S.pts == 3000); B[5].pressed.emit(); await frames(2); ok("custom shows a number", B[6].visible); B[6].value = 7500; ok("7,500", g.S.pts == 7500); await snap("travel_menu2")
	g.hud.menu.hide(); g.start(); await frames(3); ok("the match starts with it", g.tickets == [7500, 7500], str(g.tickets)); g.tickets[1] = 6000; var fn := "test%d" % OS.get_process_id(); g.save.write(fn); g.S.pts = 2000; ok("saved games keep theirs", g.save.load_game(fn) and g.tickets == [7500, 6000] and g.S.pts == 7500, str(g.tickets)); DirAccess.remove_absolute(g.save.path(fn)); g.S.mode = "hunt"; g.hud._mode_rows(); ok("only where points count", not g.hud.m_row.pts.visible); g.S.mode = "capture"; g.S.pts = 2000
func raid() -> void: # kamikaze drones that work through a list of targets: scripts/raid.gd
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); g.cmd.reinf = false; var R = g.raid; var V = g.hud.raid
	var b: Dictionary = g.sites[0][0]; var B := []; for s in g.sites[1]: for e in s.structs: if e.aux: g.kill(e, null)
	for s in g.sites[1]: for e in s.structs: if e.alive: B.append(e)
	B.sort_custom(func(p, q): return Vector2(p.pos.x + Map.ox - b.x, p.pos.z + Map.oz - b.z).length() < Vector2(q.pos.x + Map.ox - b.x, q.pos.z + Map.oz - b.z).length()); var A: Ent = B[0]
	var near := Vector2(A.pos.x + Map.ox, A.pos.z + Map.oz); var from := near + (Vector2(b.x, b.z) - near).normalized() * 40000; for i in 400: var q := from + Vector2.from_angle(i) * i * 20; if Map.height(q.x, q.y) > 2 and Map.cell(q.x, q.y) & 16 and Map.on_road(q.x, q.y, 1): from = q; break
	g._origin(from.x, from.y); var D := []; for i in 2: var u: Ent = g.make_unit("kam", 0, Map.local(from.x + i * 25, from.y, Map.height(from.x + i * 25, from.y)), 0.0, false, 1, "us"); u.extra = true; D.append(u)
	g.step(.05); g.cmd.sel = D.duplicate(); await tap(KEY_F3); await frames(4); ok("F3 opens it", V.box.visible); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect()))
	V.click(V._at(near), 1); ok("a click on a building adds it", R.targets.size() == 1 and R.targets[0].e == A and R.targets[0].n == 1, str(R.targets.map(func(T): return R.name_(T))))
	R.add(near.x + 3000, near.y); R.add(near.x, near.y + 3000); V._refresh(); await frames(4); await snap("raid"); V.go.pressed.emit(); ok("it starts", R.on and R.crew.size() == 2); await tap(KEY_F3); await sim(25)
	ok("one drone for each target in turn", R.targets.size() == 3 and R.targets.map(func(T): return T.sent) == [4, 3, 3], str(R.targets.map(func(T): return T.sent))); ok("the trucks are empty", D.all(func(u): return u.ammo[0] == 0)); ok("each flies to its own place", g.drn.list.filter(func(e): return e.px.tpt.distance_to(R.at(R.targets[1])) < 30).size() == 3)
	g.cmd.look(from.x, from.y, 200); await frames(6); ok("the panel says so", g.cmd.doing(D[0])[0].begins_with("Drone raid"), str(g.cmd.doing(D[0]))); await snap("raid_cmd")
	for u in D: u.ammo[0] = 5; u.rel[0] = 0.0; u.rtb = false; u.ord = {}
	g.cmd.set_auto(1); await sim(30); ok("a loaded truck carries on", R.targets.map(func(T): return T.sent).reduce(func(a, c): return a + c) == 20, str(R.targets.map(func(T): return T.sent)))
	var x: Dictionary = bytes_to_var(var_to_bytes(g.save.pack())); ok("it is saved", x.raid[0] and x.raid[4].size() == 3 and x.raid[1].size() == 2, str(x.raid)); g.kill(A, null); await sim(1); ok("a destroyed target leaves the list", R.targets.size() == 2)
	R.targets.clear(); R.add(near.x, near.y, null); var far := near + (near - Vector2(b.x, b.z)).normalized() * 130000; far = far.clamp(Vector2(-Map.hx, -Map.hz) * .95, Vector2(Map.hx, Map.hs) * .95); R.targets[0].x = far.x; R.targets[0].z = far.y
	for u in D: u.ammo[0] = 5; u.rel[0] = 0.0; u.rtb = false
	var d0: float = Vector2(D[0].pos.x + Map.ox, D[0].pos.z + Map.oz).distance_to(far); await sim(60); var d1: float = Vector2(D[0].pos.x + Map.ox, D[0].pos.z + Map.oz).distance_to(far); ok("out of range: they drive closer", d0 < 147000 or d1 < d0 - 200, "%.0f, then %.0f m, %s" % [d0, d1, g.cmd.doing(D[0])]); R.halt("stop"); ok("stop", not R.on and R.crew.is_empty())
	g.cmd.possess(D[1]); D[1].ammo[0] = 5; await frames(4); await tap(KEY_F3); await frames(3); ok("also as one truck", V.box.visible and R.ours() == [D[1]]); await snap("raid_one"); await tap(KEY_F3); g.guide.open_map(true); g.guide.view.z = 400000.0; g.guide._hold(); await frames(4); await snap("raid_range"); g.guide.arm("x"); g.guide.mouse = g.guide.frame().get_center() + Vector2(120, 60); await frames(4); await snap("recon_arm"); var c0: Vector2 = g.guide.ground_at(g.guide.mouse); g.guide._click(g.guide.mouse); ok("satellite recon where you click", g.recon[0].t > 0 and Vector2(g.recon[0].x, g.recon[0].z).distance_to(c0) < 10 and g.abil.x > 0, str(g.recon[0])); g.guide.open_map(false)
func _usv(p: Vector3, e: Ent) -> Ent: var u: Ent = g.make_unit("usv", 0, e.pos + p, atan2(-p.x, -p.z)); u.extra = true; u.speed = 24.0; u.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz, e); return u
func escort() -> void: # destroyers around a carrier: button, right click, key Q at sea, saving
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); var T = g.tr
	var W: Array = Map.meta.SEA.filter(func(q): return g.ops.deep(Map.local(q[0], q[1]))); var c: Array = W[0]; g._origin(c[0], c[1]); var v: Ent = g.make_unit("cv", 0, Vector3.ZERO, 0.0); v.extra = true; var D := []
	for i in 3: var s: Ent = g.make_unit("ship", 0, Vector3(1500 + 900 * i, 0, 2500), 1.0); s.extra = true; D.append(s)
	g.step(.05); g.cmd.sel = [v]; g.cmd.escort(); ok("the carrier calls two destroyers", T.escorts(v).size() == 2 and D[2].ord.is_empty(), "%d" % T.escorts(v).size())
	g.cmd.sel = [D[2]]; ok("right click on the carrier sends the third", g.cmd._guard(func(q): return v if q.call(v) else null) and T.escorts(v).size() == 3); ok("the list says so", g.cmd.doing(D[2])[0].begins_with("Escorting"), g.cmd.doing(D[2])[0])
	var far := W.filter(func(q): return Map.local(q[0], q[1]).length() > 6000 and Map.local(q[0], q[1]).length() < 30000); if not far.is_empty(): g.cmd.sel = [v]; g.cmd.order(Vector2(far[0][0], far[0][1]))
	var p0 := world(v); await sim(400); var A := D.map(func(s): return roundi(s.pos.distance_to(v.pos))); ok("they stay with it", A.max() < 3000 and A.min() > 300, "%s m from it after it sailed %.0f m" % [A, p0.distance_to(world(v))])
	ok("still escorting", D.all(func(s): return s.alive and s.ord.get("esc") == v)); g.cam.position = v.pos + Vector3(-1500, 900, -1800); g.cmd.look(v.pos.x + Map.ox, v.pos.z + Map.oz); g.cmd.d = 3200; await frames(4); await snap("escort")
	var idx := {}; for i in g.ents.size(): idx[g.ents[i]] = i
	var o: Dictionary = g.save._unord(g.save._ord(D[0].ord, idx), g.ents); ok("a save keeps it", o.esc == v)
	g.cmd.sel = [D[1]]; g.cmd.hold(); ok("another order ends it", T.escorts(v).size() == 2); v.alive = false; D[0].extra = false; T.think(D[0]); ok("free when the carrier is gone", D[0].ord.is_empty()); v.alive = true; D[0].extra = true
	g.S.role = "fight"; g.start(); await frames(3); quiet(); g.spawn_sel = g.spawn_points(0).filter(func(p): return g.rep.supplies(0, "ship", p))[0]; g.deploy("ship"); await frames(10); var u: Ent = g.player; ok("at sea", u != null and u.dom == "sea"); if u == null: return
	var e: Ent = g.make_unit("ship", 0, u.pos + Vector3(0, 0, 800), 0.0); e.extra = true; g.step(.05); g.order_allies(); ok("Q calls an escort for the player's ship", e.ord.get("esc") == u, g.hud.msg_s); await sim(20); ok("and keeps it", e.alive and e.ord.get("esc") == u); g.redeploy()
func formation() -> void: # escorts form a ring, keep it while the carrier sails and turns, and close the gap when one is lost. --case=1,3,10 picks how many
	var N := [2, 5]; for a in OS.get_cmdline_user_args(): if a.begins_with("--case="): N = Array(a.substr(7).split(",")).map(func(x): return int(x))
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); var T = g.tr
	var W: Array = Map.meta.SEA.filter(func(q): return g.ops.deep(Map.local(q[0], q[1]))); var c: Array = []; var best := -1 # the widest deep water
	for q in W:
		var k := 0
		for x in range(-6, 7, 2): for z in range(-6, 7, 2): if Map.in_bounds(Map.local(q[0] + x * 1000, q[1] + z * 1000)) and Map.height(q[0] + x * 1000, q[1] + z * 1000) < -12: k += 1
		if k > best: best = k; c = q
	for n in N:
		g._origin(c[0], c[1]); var v: Ent = g.make_unit("cv", 0, Vector3(0, 0, -4000), 0.0); v.extra = true; var D := []
		for i in n: var s: Ent = g.make_unit("ship", 0, Vector3(-1800 + 450 * i, 0, -6500 - 300 * (i % 3)), 0.0); s.extra = true; D.append(s)
		g.step(.05); g.cmd.sel = D.duplicate(); for s in D: T.escort(s, v)
		var off := func() -> float:
			var w := 0.0
			for s in D: if s.alive and s.ord.get("esc") == v: w = maxf(w, Vector2(s.goal.x - s.pos.x, s.goal.z - s.pos.z).length())
			return w
		var near := [1e9]; var go := func(secs: float, yaw: float) -> void:
			for i in int(secs / .1):
				v.goal = v.pos + Vector3(sin(yaw), 0, cos(yaw)) * 6000; v.routed = true; g.step(.1)
				for a in [v] + D: for b in D: if a != b and a.alive and b.alive: near[0] = minf(near[0], a.pos.distance_to(b.pos))
				if i % 60 == 0: await get_tree().process_frame
		await go.call(420, 0.0); var o1: float = off.call(); var ang := D.map(func(s): return fposmod(atan2(s.pos.x - v.pos.x, s.pos.z - v.pos.z) - v.yaw, TAU)); ang.sort(); var gap := 0.0; for i in n: gap = maxf(gap, fposmod(ang[(i + 1) % n] - ang[i], TAU) if n > 1 else 0.0)
		ok("%d escorts: in formation" % n, o1 < 260, "farthest %.0f m from its place, carrier at %.0f m/s" % [o1, v.speed]); if n > 2: ok("%d escorts: all around it" % n, gap < TAU / n * 1.45, "widest gap %.0f degrees" % rad_to_deg(gap))
		if n > 3: g.cam.position = v.pos + Vector3(-2300, 1700, -2300); g.cmd.look(v.pos.x + Map.ox, v.pos.z + Map.oz); g.cmd.d = 4600; g.cmd.sel = []; g.cmd.pitch = 1.1; await frames(30); await snap("formation_%d" % n)
		await go.call(330, 1.6); var o2: float = off.call(); ok("%d escorts: again after a turn" % n, o2 < 420, "farthest %.0f m from its place, carrier turned %.0f degrees" % [o2, rad_to_deg(v.yaw)])
		if n > 2: g.kill(D[0], null); await go.call(260, 1.6); var F: Dictionary = T.fleet[v]; ok("%d escorts: the gap closes when one is lost" % n, F.post.size() == n - 1 and off.call() < 420, "farthest %.0f m from its place" % off.call())
		ok("%d escorts: nobody rams anybody" % n, near[0] > 190, "closest two %.0f m" % near[0])
		for e in [v] + D: e.alive = false; if is_instance_valid(e.node): e.node.queue_free()
		g.ents = g.ents.filter(func(e): return e.alive); T.fleet = {}; g.wr.clear()
func arty() -> void: # launchers fire along their tubes, tanks shell what a scout has spotted: scripts/arty.gd
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); var bad := []; var A = g.art
	g.spawn_sel = at("Aranyaprathet"); g.deploy("mlrs"); quiet(); await frames(10); var u: Ent = g.player; u.speed = 0; u.up_t = 0; u.lay = 0.0
	ok("lowered launcher does not fire", not g.fire(u, 0, u.pos + Vector3(9000, 0, 0), null)); await sim(4); await snap("arty_mlrs")
	for f in ["us", "cn", "ru"]: for gen in 2: for i in 2:
		var m: Ent = g.make_unit("mlrs", 0, u.pos + Vector3(60, 0, 0), .4, false, gen, f); if i >= m.w.size(): continue
		m.pos.y = Map.gh(m.pos); m.aim_yaw = 1.2; m.up_t = 5.0; m.up_el = A.elev(m, m.w[i], m.pos + Vector3(9000, 0, 3000)); for k in 120: g.sync(m, .05); m.up_t = 5.0
		var n: int = g.projs.size(); if not g.fire(m, i, m.pos + Vector3(9000, 0, 3000), null): bad.append("%s %d no shot" % [f, i]); continue
		var p: Dictionary = g.projs[n]; var z: Array = m.m.mz[i]; var an: float = p.vel.angle_to(A.tube(z)); if an > .02 or p.pos.distance_to(z[0].global_transform * z[1]) > .1 or p.vel.normalized().y < .2: bad.append("%s %d %d off by %.2f" % [f, gen, i, an])
		if gen == 1 and i == 0: g.cam.position = m.pos + Vector3(14, 6, 14); g._step_proj(p, .02); g.set_process(false); g.cam.look_at(m.pos + Vector3(3, 5, 1)); await snap("arty_tubes_" + f); g.set_process(true)
	ok("rockets leave along the tubes", bad.is_empty(), ", ".join(bad)); g.redeploy()
	g.spawn_sel = at("Aranyaprathet"); g.deploy("tank"); quiet(); await frames(10); u = g.player; u.hp = 1e6; var w: Dictionary = A.he(u)
	var foe := post("mlrs", 1, u.pos + Vector3(-5200, 0, 900)); foe.w = []; foe.hp = 3000.0; g.live.append(foe); g.spotted[0].erase(foe)
	ok("nobody sees it: no target", not A.reach(u, foe)); A.toggle(); ok("sight on", A.ready() and A.marks().is_empty()); g.spotted[0][foe] = 1e9; ok("a scout sees it: a target", A.reach(u, foe))
	g.cam_yaw = atan2(foe.pos.x - u.pos.x, foe.pos.z - u.pos.z); g.cam_pitch = .0; await frames(20); ok("marker under the crosshair", A.tgt == foe and u.aim_pitch < u.m.maxE and u.aim_pitch > .05, "gun at %.2f of %.2f" % [u.aim_pitch, u.m.maxE]); await snap("arty_sight")
	var hp0 := foe.hp; var near := 1e9; var shots := 0
	for k in 14:
		u.cool[0] = 0; var n: int = g.projs.size(); if A.shoot(): shots += 1
		if g.projs.size() > n: var p: Dictionary = g.projs[-1]; await sim(16); near = minf(near, p.pos.distance_to(foe.pos))
		if not foe.alive: break
	ok("shells land on the target", shots > 0 and near < 25 and (foe.hp < hp0 or not foe.alive), "%d shots, closest %.0f m, damage %.0f" % [shots, near, hp0 - foe.hp]); A.toggle()
	if foe.alive: g.kill(foe, null)
	var ai := post("tank", 0, u.pos + Vector3(30, 0, 0)); var t2 := post("mlrs", 1, u.pos + Vector3(3000, 0, 2500)); t2.w = []; t2.hp = 1e5; var eyes := post("scout", 0, t2.pos + Vector3(0, 0, 400)); eyes.w = []; g.live.append_array([ai, t2, eyes]); _w_view(eyes, t2); g.spotted[0][t2] = 1e9; var h2 := t2.hp; for k in 75: if t2.hp == h2: g.spotted[0][t2] = 1e9; await sim(4) # its first shells land far off: up to five minutes
	ok("a halted AI tank shells too", t2.hp < h2, "%.0f damage, far %s speed %.1f cool %.1f tgt %s lay %.2f lk %.1f reach %s d %.0f" % [h2 - t2.hp, ai.far.type if ai.far else "none", ai.speed, ai.cool[0], ai.tgt.type if ai.tgt else "none", ai.aim_pitch, ai.lk, A.reach(ai, t2), ai.pos.distance_to(t2.pos)]); await snap("arty_end")
func wrecks() -> void: # turning wheels and tracks, burnt vehicles, crashing aircraft, sinking ships, ruins
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage()
	var P: Dictionary = g.points.filter(func(q): return q.n == "Khlong Hat")[0]; g._origin(P.x + 70, P.z + 120); g.cam.position = Vector3(0, Map.gh(Vector3.ZERO) + 8, 0); await ground(); var cam: Camera3D = g.cam
	var see := func(n: String, at: Vector3, from: Vector3, fov := 45.0) -> void:
		cam.fov = fov; cam.position = at + from; cam.position.y = maxf(cam.position.y, Map.gh(cam.position) + .8); cam.look_at(at); await frames(8); await snap("wreck_" + n)
	var L := []; var kinds := ["tank", "kam", "aa", "mlrs", "tank", "tank", "spg", "jam"]; var facs := ["us", "ru", "cn", "ru", "ru", "cn", "us", "us"]
	for i in kinds.size(): var u: Ent = g.make_unit(kinds[i], 1, Vector3(i * 9.0 - 31, 0, 0), .5, false, -1, facs[i]); u.pos.y = Map.gh(u.pos); g.spotted[0][u] = 1e9; L.append(u)
	cam.position = L[0].pos + Vector3(5, 3, 8); g.live.assign(g.ents.filter(func(e): return e.alive))
	var u0: Ent = L[0]; u0.speed = 10; u0.yaw0 = u0.yaw
	for i in 10: u0.yaw += .02; g.sync(u0, .05)
	ok("wheels and tracks turn", u0.m.has("move") and u0.m.tracked and absf(u0.way - 5.0) < .01 and absf(u0.turned - .2) < .01, "%.2f m driven, %.2f turned" % [u0.way, u0.turned]); ok("trucks have wheels, not tracks", L[3].m.has("move") and not L[3].m.tracked)
	await see.call("tracks", u0.pos + Vector3(0, .9, 0), Vector3(6, .6, 2.5), 35); u0.speed = 0; var wh: Ent = L[3]; g.sync(wh, .05); wh.steer = .5; wh.m.move.set_instance_shader_parameter("roll", Vector4(.4, 0, .5, 0)); await see.call("steer", wh.pos + Vector3(0, 1.2, 0), Vector3(5, .6, 8), 45)
	for u in L: g.kill(u, null)
	ok("vehicles leave wrecks", g.wr.list.size() == L.size() and is_instance_valid(L[0].node))
	for i in 70: g.wr.update(.05); await frames(1)
	await see.call("row", Vector3(0, Map.gh(Vector3.ZERO) + 1, 0), Vector3(4, 9, 32), 60); g.fx.hide()
	for i in L.size(): await see.call("%d_%s" % [i, kinds[i]], L[i].node.position + Vector3(0, 1.2, 0), Vector3(5, 3, 7), 45)
	var air := []
	for i in 3: var u: Ent = g.make_unit(["jet", "heli", "bomber"][i], 1, Vector3(i * 45.0 - 45, 0, 60), 1.0, false, -1, ["us", "ru", "us"][i]); u.pos.y = Map.gh(u.pos) + 60; u.vel = u.fwd * [40, 10, 30][i]; air.append(u); g.kill(u, null)
	g.fx.show(); for i in 30: g.wr.update(.05); await frames(1)
	await see.call("falling", air[0].node.position, Vector3(20, -10, 60), 60)
	for i in 260: g.wr.update(.05); if i % 4 == 0: await frames(1)
	ok("aircraft crash and burn", g.wr.list.filter(func(w): return w.how == "fall").is_empty() and air.all(func(u): return is_instance_valid(u.node) and absf(u.node.position.y - Map.gh(u.node.position)) < 1)); g.fx.hide()
	for i in 3: await see.call("air%d" % i, air[i].node.position + Vector3(0, 1.5, 0), Vector3(10, 7, 16) * (2.6 if i == 2 else 1.3), 50)
	for i in 400: g.wr.update(1.0)
	ok("wrecks go away", g.wr.list.is_empty()); g.fx.show()
	var S: Dictionary = {}; for s in g.sites[0]: if s.structs.any(func(e): return e.type == "air"): S = s
	var h: Ent = S.structs.filter(func(e): return e.type == "air")[0]; g._origin(h.pos.x + Map.ox, h.pos.z + Map.oz); cam.position = Vector3(0, 60, 90); await ground()
	for e in S.structs if shots != "" else S.structs.slice(0, 1): await see.call("ruin_%s_a" % e.type, e.pos + Vector3(0, 3, 0), Vector3(.5, .35, .8) * maxf(28, e.r * 1.6), 50); g.kill(e, null); g.wr.update(.05); await see.call("ruin_%s_b" % e.type, e.pos + Vector3(0, 3, 0), Vector3(.5, .35, .8) * maxf(28, e.r * 1.6), 50)
	var sh: Ent = g.make_unit("ship", 1, Vector3(0, 0, 0), 1.0, false, -1, "us"); sh.pos = Vector3(0, 0, 0); g.kill(sh, null); for i in 50: g.wr.update(1.0)
	var fields := []; for s in g.sites[1]: for e in s.structs: if e.type == "air": fields.append(e)
	var f: Ent = fields[0]; var on: Vector3 = f.pos + Vector3(1100, 0, -400).rotated(Vector3.UP, f.yaw); var off: Vector3 = f.pos + Vector3(1100, 0, -700).rotated(Vector3.UP, f.yaw); on.y = Map.gh(on); off.y = Map.gh(off); var hp := f.hp
	g.splash(off, g.W.mk84, null, 0, null); ok("a bomb beside the airfield does nothing", f.hp == hp); g.splash(on, g.W.mk84, null, 0, null); ok("a bomb on the runway damages the airbase", f.hp < hp, "%.0f of %.0f" % [hp - f.hp, hp])
	g._origin(f.pos.x + Map.ox, f.pos.z + Map.oz); cam.position = f.pos + Vector3(0, 300, 900); await ground(); g.kill(f, null); ok("one airbase left: jets still come", g.avail(1, "jet")); g.fx.hide()
	await see.call("field_a", f.pos + Vector3(0, 0, -100).rotated(Vector3.UP, f.yaw), Vector3(200, 260, 700).rotated(Vector3.UP, f.yaw), 60); await see.call("field_b", f.pos, Vector3(-120, 40, 170).rotated(Vector3.UP, f.yaw), 60); g.fx.show(); for i in 60: g.wr.update(.05); await frames(1)
	await see.call("field_c", f.pos, Vector3(500, 160, 900).rotated(Vector3.UP, f.yaw), 60); g.kill(fields[1], null); ok("no airbase left: no jets, bombers or attack helicopters", fields.size() == 2 and not g.avail(1, "jet") and not g.avail(1, "bomber") and not g.avail(1, "heli"))
	ok("ships sink", sh.node.position.y < -3 and absf(sh.node.rotation.z) > .1, "%.1f m" % sh.node.position.y)
func tap(k: int) -> void: # press and let go of a key, like a player
	for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.unicode = k if k >= KEY_0 and k <= KEY_9 else 0; e.pressed = down; Input.parse_input_event(e); await frames(2)
func settings() -> void: # the settings window, its file, chosen keys: scripts/settings.gd
	var O = g.opt; var vp := get_viewport(); ok("tests use their own file", O.file == "user://settings_test.cfg"); ok("standard is High", O.preset() == "high" and vp.scaling_3d_scale == 1.0 and vp.msaa_3d == Viewport.MSAA_2X and g.cam.fov == 65.0)
	for n in ["Graphics", "Speed", "Screen", "Sound", "Mouse and keys"]: O.tab = n; O.open(); await frames(4); await snap("settings_" + n.left(5)); ok(n + " fits on the screen", Rect2(Vector2.ZERO, g.hud.size).encloses(O.box.get_rect()), "%v of %v" % [O.box.size, g.hud.size])
	O.v.merge(O.PRESETS.low, true); O.apply(); await frames(3); var far := 0.0
	for t in g.world.deco.values(): for o in t.get_children(): if o is MultiMeshInstance3D: far = maxf(far, o.visibility_range_end)
	var e: Ent = g.live.filter(func(q): return q.m.has("lod"))[0]; ok("Low does what it says", is_equal_approx(vp.scaling_3d_scale, .7) and vp.msaa_3d == Viewport.MSAA_DISABLED and not g.env.ssao_enabled and far == 1200.0 and is_equal_approx(e.m.lod[0][0].visibility_range_end, clampf(e.m.lod[0][3] * .4, 40, 4000)), "trees to %.0f m" % far)
	O.v.shadow = 0; O.apply(); ok("shadows off", not g.sun.shadow_enabled); O.v.shadow = 1; O.v.vol = 50; O.v.beep = 0; O.apply(); ok("volume", absf(AudioServer.get_bus_volume_db(0) + 6.02) < .1 and g.fx.beeper.volume_db < -60)
	O.tab = "Mouse and keys"; O.wait = KEY_T; O.show_box(); await tap(KEY_SEMICOLON); ok("new key for the missile camera", O.phys(KEY_T) == KEY_SEMICOLON and O.logic(KEY_SEMICOLON) == KEY_T and O.logic(KEY_T) == KEY_NONE and O.t("{T} next") == OS.get_keycode_string(KEY_SEMICOLON) + " next")
	O.tab = "Speed"; O.open(); await frames(2); var fe: LineEdit = O.body.find_child("FpsField", true, false); var fs: HSlider = fe.get_parent().get_child(1); fs.value = 60; ok("the slider limits the frame rate", Engine.max_fps == 60 and fe.text == "60"); fe.grab_focus(); fe.edit(); fe.text = ""; await tap(KEY_7); await tap(KEY_5); await tap(KEY_ENTER); await frames(2); ok("a typed number does too", O.v.fps == 75 and Engine.max_fps == 75 and O.box.visible, "%d" % Engine.max_fps); await snap("settings_fps"); fe.text = "5"; fe.text_submitted.emit("5"); ok("never below 30", Engine.max_fps == 30); fs.value = fs.max_value; ok("right end: no limit", Engine.max_fps == 0 and fe.text == ""); O.tab = "Mouse and keys"
	O.wait = KEY_M; O.show_box(); await tap(KEY_G); ok("a key in use is swapped", O.phys(KEY_M) == KEY_G and O.phys(KEY_G) == KEY_M, O.note); await snap("settings_swap"); O.wait = KEY_B; await tap(KEY_1); ok("fixed keys are refused", O.phys(KEY_B) == KEY_B and O.wait == KEY_B, O.note); await tap(KEY_ESCAPE); ok("Esc cancels the key first", O.wait == 0 and O.box.visible); await tap(KEY_ESCAPE); ok("Esc closes the window", not O.box.visible)
	O.v.sens = 200; O.v.inv = true; ok("mouse", O.look(Vector2(3, 4)) == Vector2(6, -8)); O.save_file(); O.v = O.STD.duplicate(); O.std_keys(); ok("read", O.load_file()); ok("kept in the file", O.v.sens == 200 and O.v.scale == 70 and O.v.vol == 50 and O.phys(KEY_T) == KEY_SEMICOLON and O.phys(KEY_M) == KEY_G)
	g.S.size = 4; g.S.role = "fight"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(5); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("inf"); await frames(5); await tap(KEY_G); ok("the chosen key works in the game", g.hud.big); await tap(KEY_G); await tap(KEY_M); ok("the old one does not", not g.hud.big)
	O.bind(KEY_W, KEY_UP); var p0: Vector3 = g.player.pos; var ev := InputEventKey.new(); ev.physical_keycode = KEY_UP; ev.keycode = KEY_UP; ev.pressed = true; Input.parse_input_event(ev); await frames(30); ok("walk with another key", g.player.pos.distance_to(p0) > .5, "%.1f m" % g.player.pos.distance_to(p0)); ev = ev.duplicate(); ev.pressed = false; Input.parse_input_event(ev)
	g.hud.help = true; await frames(3); await snap("settings_help"); var fr: Rect2 = O.fps_l.get_global_rect(); ok("frame rate beside the score", Rect2(Vector2(514, 0), Vector2(g.hud.size.x / 2 - 514, 70)).encloses(fr), str(fr)); await tap(KEY_ESCAPE); ok("paused", get_tree().paused); await frames(3); await snap("settings_pause"); O.open(); await frames(2); ok("settings while paused", O.box.visible); await tap(KEY_ESCAPE); ok("still paused after closing", get_tree().paused and not O.box.visible); g.hud.toggle_pause()
	var c := ConfigFile.new(); c.set_value("settings", "scale", 9999); c.set_value("settings", "fov", "wide"); c.set_value("keys", str(KEY_T), KEY_ESCAPE); c.save(O.file); O.v = O.STD.duplicate(); O.load_file(); ok("a broken file does no harm", O.v.scale == 100 and O.v.fov == 65 and O.phys(KEY_T) == KEY_T)
	DirAccess.remove_absolute(O.file); O.v = O.STD.duplicate(); O.std_keys(); O.apply(); g.hud.keys_changed(); g.hud.to_menu()
func repair() -> void: # damaged bases stop working, engineers mend them, bombers go for them: scripts/repairs.gd
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var R = g.rep; var mk: Dictionary = g.W.mk84
	var find := func(t: int, ty: String) -> Array:
		var L := []
		for s in g.sites[t]: L.append_array(s.structs.filter(func(e): return e.type == ty))
		return L
	var mend := func(sec: float) -> void: for i in int(sec): R.update(1.0)
	var on := func(e: Ent, x: float, z: float) -> Vector3: var p: Vector3 = R.world(e, Vector3(x, 0, z)); p.y = Map.gh(p); return p
	var air: Array = find.call(0, "air"); var a: Ent = air[0]; var b: Ent = air[1]; b.alive = false; var sp := {kind = "site", x = a.site.x, z = a.site.z, site = a.site, n = a.site.n}
	ok("a sound airbase", R.works(a, true) and g.avail(0, "jet") and R.why(0, "jet", sp) == "")
	for i in 2: g.splash(on.call(a, -500 + i * 400, -400), mk, null, 1, null)
	ok("two bombs do not close a runway", not a.shut and a.hits.size() == 2 and g.avail(0, "jet"), "%d hits" % a.hits.size()); g.splash(on.call(a, 300, -400), mk, null, 1, null)
	ok("three bombs close it", a.shut and not a.out and R.pits.size() == 3, "hp %.0f of %.0f, open again in %.0f s" % [a.hp, a.d.hp, R.eta(a)]); ok("no jets or bombers, but helicopters", not g.avail(0, "jet") and not g.avail(0, "bomber") and g.avail(0, "heli"), R.why(0, "jet", sp))
	var e0: float = R.eta(a); g._origin(a.pos.x + Map.ox, a.pos.z + Map.oz); g.spawn_sel = sp; g.hud.show_spawn(); await frames(8); await snap("repair_deploy"); g.state = "cmd"; g.hud.spawn_box.hide(); g.set_process(false); g.hud.get_parent().visible = false; g.world.tmat.set_shader_parameter("fog_on", 0.0); var cam: Camera3D = g.cam; cam.fov = 55
	var see := func(n: String, e: Ent, from: Vector3, to: Vector3) -> void: cam.position = R.world(e, from); cam.look_at(R.world(e, to)); await ground(); await snap("repair_" + n)
	if shots != "": await see.call("runway", a, Vector3(-620, 14, -385), Vector3(-450, 0, -400)); await see.call("runway_high", a, Vector3(-100, 420, 200), Vector3(-100, 0, -400))
	mend.call(e0 * .8); ok("not open too early", a.shut); mend.call(e0 * .25); ok("open again", not a.shut and g.avail(0, "jet"), "after %.0f s" % e0); mend.call(600); ok("all mended", a.hits.is_empty() and a.hp == a.d.hp and R.pits.is_empty(), "%d hits, %d craters" % [a.hits.size(), R.pits.size()])
	var bad := []; var times := []
	for ty in ["depot", "port", "radar", "sam", "hq", "air"]:
		var e: Ent = find.call(0, ty)[0]; g.damage(e, e.d.hp * .4, null, e.center()); if e.out: bad.append(ty + " too early")
		g.damage(e, e.d.hp * .15, null, e.center() + Vector3(5, 2, 0)); if not e.out: bad.append(ty + " still works")
		var s: float = R.eta(e); times.append("%s %.0f s" % [ty, s]); mend.call(s + 3); if e.out: bad.append(ty + " never mended")
		mend.call(900); if not e.hits.is_empty(): bad.append(ty + " hits left")
	ok("every building stops below half and is mended", bad.is_empty(), ", ".join(times) + " " + str(bad))
	var D: Array = find.call(0, "depot"); for e in D: g.damage(e, e.d.hp * .55, null, e.center())
	ok("no depot works: no tanks, but infantry", not g.avail(0, "tank") and g.avail(0, "inf"), R.why(0, "tank")); ok("a broken depot repairs nothing", not R.works(D[0])); mend.call(1); var hq: Ent = null; var dp: Ent = null
	for e in D: for s in e.site.structs: if s.type == "hq": hq = s; dp = e
	if hq: var t1: float = R.eta(dp); g.damage(hq, hq.d.hp * .6, null, hq.center()); ok("without headquarters repairs take twice as long", R.eta(dp) > t1 * 1.6, "%.0f s, then %.0f s" % [t1, R.eta(dp)])
	mend.call(3000); ok("everything mended", g.avail(0, "tank") and D.all(func(e): return e.hits.is_empty()))
	var q0: float = b.d.hp; b.alive = true; b.hp = q0; for i in 3: g.splash(on.call(b, -200 + i * 200, -400), mk, null, 1, null)
	g.damage(D[0], D[0].d.hp * .55, null, D[0].center()); ok("write", g.save.write("test_rep")); var eb: float = R.eta(b); var ed: float = R.eta(D[0]); var nb: String = b.site.n; g.set_process(true); ok("read", g.save.load_game("test_rep")); DirAccess.remove_absolute(g.save.path("test_rep")); g.set_process(false); find.call(0, "air"); var b2: Ent = find.call(0, "air").filter(func(e): return e.site.n == nb)[0]; var d2: Ent = find.call(0, "depot")[0]
	ok("damage survives saving", b2 != b and b2.shut and b2.hits.size() == 3 and d2.hits.size() == 1 and absf(R.eta(d2) - ed) < 2 and R.pits.size() == 3 and absf(R.eta(b2) - eb) < 2 and d2.out, "%.0f and %.0f s" % [eb, R.eta(b2)]); quiet(); g.hud.get_parent().visible = false; g.state = "cmd"
	if shots != "": # holes in the walls: a bomb and two missiles each
		for ty in ["hq", "depot", "air", "radar", "port"]:
			var e: Ent = find.call(0, ty)[-1]; g._origin(e.pos.x + Map.ox, e.pos.z + Map.oz); var tm: TriangleMesh = e.m.root.mesh.generate_triangle_mesh(); var v := Vector3(.5, .32, .8) * (maxf(30, e.r * 1.7) if ty != "air" else 90.0)
			await see.call(ty + "_a", e, v, Vector3(0, 4, 0))
			for i in 3: var h := tm.intersect_ray(v, (Vector3(-9 + i * 9, 3 + i * 2, 0) - v).normalized()); if not h.is_empty(): g.damage(e, e.d.hp * .1, null, R.world(e, h.position), [mk, g.W.toma, g.W.mav][i] if g.W.has("mav") else mk)
			g.fx.hide(); await see.call(ty + "_b", e, v, Vector3(0, 4, 0)); g.fx.show()
	g.set_process(true); await frames(2); var fe: Ent = find.call(1, "air")[1]; g._origin(fe.pos.x + Map.ox, fe.pos.z + Map.oz); var j: Ent = g.make_unit("jet", 0, on.call(fe, 0, -400) + Vector3(0, 300, 0), fe.yaw, false, 1, "us"); j.extra = true; j.hp = 1e6; j.vel = Vector3.ZERO; var said := []
	for i in 14: # one's own bombs, followed by the camera
		g._proj(mk, j, 0, on.call(fe, -900 + i * 130, -400) + Vector3(0, 60, 0), Vector3(0, -80, 0), "bomb", 60); g.follow(g.projs[-1]); await sim(1.5); if g.shot != null: said.append(g.shot.txt)
	ok("runway bombs close an airbase but do not destroy it", fe.alive and fe.shut, "%.0f of %.0f hp, %d hits, repairs %.0f s, %d craters, notes %s, %s" % [fe.hp, fe.d.hp, fe.hits.size(), R.eta(fe), R.craters(fe), said, fe.hits.map(func(h): return [roundi(h.x), snappedf(h.y, .1), roundi(h.z), h.run, roundi(h.work)])]); await frames(3); await snap("repair_shot"); g.shot = null; g.kill(j, null)
	# bombers find an airbase by themselves. It starts at the height for guided bombs: the climb alone takes a B-2 more than ten minutes
	var foe: Ent = find.call(1, "air")[0]; for t in 2: for s in g.sites[t]: for e in s.structs: if e.aux: e.hp = 1; e.out = true
	g._origin(foe.pos.x + Map.ox, foe.pos.z + Map.oz); var bm: Ent = g.make_unit("bomber", 0, foe.pos + Vector3(-30000, 700, 1500), PI / 2, false, 1, "us"); bm.extra = true; g.ops.lift(bm, 9000.0); g.ops.fill(bm); bm.pos = foe.pos + Vector3(-30000, 9000, 1500); bm.hp = 1e6; bm.vel = bm.fwd * 180; var h0: float = 0.0; for e in foe.site.structs: h0 += e.hp
	var n0 := 0; var bombs := []; var land := []
	for i in 1500: # up to 5 minutes; where do they fall, in the airbase's own coordinates?
		if foe.site.structs.any(func(e): return not e.hits.is_empty()): break
		if i % 25 == 0: for e in g.ents: if e.alive and e.team == 1 and not e.unit and (e.aux or not e.w.is_empty()): g.kill(e, null) # they shoot bombs from this height down and are mended after a while
		g.step(.2); if i % 5 == 0: await get_tree().process_frame
		for p in bombs: if not g.projs.any(func(q): return is_same(p, q)): land.append(["shot down" if p.pos.y > foe.pos.y + 40 else "hit", R.local(foe, p.pos).round()])
		bombs = g.projs.filter(func(p): return p.owner == bm); n0 = maxi(n0, bombs.size())
	print("bombs fell at ", land.slice(0, 16), " bomber ", R.local(foe, bm.pos).round(), " ammo ", bm.ammo, " foe r ", foe.r)
	var h1 := 0.0; var shut := []; for e in foe.site.structs: h1 += e.hp; if not e.hits.is_empty(): shut.append("%s %s %d hits%s" % [foe.site.n, e.type, e.hits.size(), " closed" if e.shut else ""])
	ok("AI bombers bomb bases", n0 > 0 and h1 < h0, "target %s, %d bombs in the air, damage %.0f, %s" % [bm.tgt.type if bm.tgt else "none", n0, h0 - h1, ", ".join(shut)])
func ports() -> void: # many ships at one port: nobody inside another, all of them in deep water that leads to the open sea
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.set_process(false); var O = g.ops
	for t in 2: for s in g.sites[t]: for p in s.structs:
		if p.type != "port": continue
		g._origin(p.pos.x + Map.ox, p.pos.z + Map.oz); var sp := {kind = "site", x = s.x, z = s.z, site = s}
		for q in [["ship", 14, 400.0, 3600.0, -8.9], ["cv", 9, 700.0, 7600.0, -9.9]]:
			var A := []
			for i in 40:
				var r: Array = g.spawn_pos(q[0], t, sp); if r.is_empty(): break
				var e: Ent = g.make_unit(q[0], t, r[0], r[1], false, 1, "us"); e.extra = true; A.append(e)
			var near := 1e9; for i in A.size(): for k in i: near = minf(near, A[i].pos.distance_to(A[k].pos))
			var far := 0.0; for e in A: far = maxf(far, e.pos.distance_to(p.pos))
			ok("%s: room for many, %s" % [s.n, q[0]], A.size() >= q[1] and near >= q[2] - 1 and far <= q[3] and A.all(func(e): return Map.gh(e.pos) < q[4]), "%d placed, closest two %.0f m, at most %.0f m out" % [A.size(), near, far]); for e in A: e.alive = false; e.node.queue_free(); g.ents.erase(e)
		p.shut = true; ok(s.n + ": a closed quay starts no ship and says why", g.spawn_pos("ship", t, sp).is_empty() and g.spawn_pos("cv", t, sp).is_empty() and "Quay" in g.rep.why(t, "cv", sp), g.rep.why(t, "cv", sp)); p.shut = false
func _flag(n: String) -> Dictionary: return (g.points + g.sites[0] + g.sites[1]).filter(func(p): return p.n == n)[0]
func _heli(at: Dictionary, n: int, ty := "uh60") -> Array:
	var L := []; for i in n: var p: Vector3 = g.col.open(Map.local(at.x + 90 + 45 * i, at.z + 160), 16.0, true); p.y = Map.gh(p) + 1.6; var u: Ent = g.make_unit(ty, 0, p, 0.0, false, 1, "us"); L.append(u)
	return L
func _fly(sec: float, f: Callable) -> float: # until f says yes. Returns the seconds it took, -1 when it did not happen
	var a: float = g.match_t; var i := 0
	while g.match_t - a < sec:
		g.step(.06); i += 1; if i % 40 == 0: await frames(1)
		if i % 8 == 0 and f.call(): return g.match_t - a
	return -1.0
func _foes(P: Dictionary, n: int, ty := "inf") -> Array: # Red's soldiers around a flag
	P.owner = 1; P.prog = -1.0; g._flag_look(P); var L := []
	for i in n: var a := i * TAU / n; L.append(post(ty, 1, g.ppos(P) + Vector3(cos(a), 0, sin(a)) * 25))
	return L
func flights() -> void: # flight plans, scripts/flights.gd. Cases can run at the same time: 0 Battambang to Pailin and the next flag, with the window, 1 islands, 2 a flag that is too strong, 3 saving, orders, 4 a second commander, 5 no supply, stop, 6 one soldier is enough, 7 the player picks the helicopters, 8 soldiers from a flag of our own, 9 the same when the game decides
	var C := _case(); for k in 10: if C in [-1, k]: await _flights(k)
func _flights(k: int) -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "kh"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.S.start = 10; g.hq.two = k == 4; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.S.size = 64; g.cmd.set_auto(1 if k == 0 else 0); g.cmd.reinf = false; g.sup = [900.0, 900.0]
	var F = g.flt; var V = g.hud.flights; var bt: Dictionary = g.sites[0].filter(func(s): return s.n == "Battambang")[0]; var pl := _flag("Pailin"); var km_ := _flag("Kamrieng"); var fly := func(M: Dictionary) -> bool: return not F.runs.has(M)
	var bad := []; for s in g.sites[1]: for e in s.structs: if e.aux and k != 0: g.kill(e, null)
	F.fill = k != 6; F.draft.full = F.fill # the other cases are about full helicopters
	if k == 0:
		var D := _heli(bt, 3); var E := _heli({x = bt.x + 300, z = bt.z}, 2, "heli"); g.step(.05); var foe := _foes(pl, 3); _foes(km_, 2); g.cmd.look(bt.x, bt.z, 900); g.cmd.sel = D.duplicate()
		g.set_process(true); g.still = true; await tap(KEY_F5); await frames(4); ok("F5 opens it", V.box.visible); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); ok("the three selected ones fly", F.crew().size() == 3 and D.all(func(u): return F.crew().has(u)))
		V.vc = Vector2(pl.x, pl.z); V.span = 200000.0
		for q in [pl, km_, bt]: V.click(V._at(Vector2(q.x, q.z)) + Vector2(4, 3), 1)
		ok("clicks on flags and bases make the list", F.draft.stops.map(func(s): return s.p.n) == ["Pailin", "Kamrieng", "Battambang"], str(F.draft.stops.map(func(s): return s.p.n))); V.click(V._at(Vector2(bt.x, bt.z)), -1); ok("a right click takes one out", F.draft.stops.size() == 2)
		V._press(F.draft.stops[1], V.FX.up + 3, 1); ok("the arrow changes the order", F.draft.stops[0].p == km_); V._press(F.draft.stops[1], V.FX.up + 3, 1); V.esc_b.pressed.emit(); V._refresh(); await frames(3); ok("minutes to every stop", V.times.size() == 2 and V.times[0] > 400 and V.times[1] > V.times[0], str(V.times)); await snap("flight_plan")
		V.go.pressed.emit(); var M: Dictionary = F.cur; ok("it starts", F.runs.size() == 1 and M.no == 1 and M.crew.size() == 3 and F.draft.stops.is_empty()); ok("two escorts", E.all(func(u): return M.crew.has(u.ord.get("esc")))); g.still = false; g.set_process(false)
		var up: float = await _fly(200, func(): return M.st == "take"); ok("every seat is taken before they fly", up > 0 and D.all(func(u): return u.cargo.size() == g.tr.seats(u)), "%.0f s, %s of %d" % [up, D.map(func(u): return u.cargo.size()), g.tr.seats(D[0])])
		await _fly(120, func(): return false); ok("on their way together", D.all(func(u): return u.vel.length() > 40) and D[0].pos.distance_to(D[2].pos) < 1500, "%.0f m apart" % D[0].pos.distance_to(D[2].pos)); ok("the list of units says so", g.cmd.doing(D[0])[0].begins_with("Flight 1, to Pailin"), str(g.cmd.doing(D[0]))); g.set_process(true); await frames(20); V._refresh(); await snap("flight_way"); g.set_process(false)
		var dn: float = await _fly(1500, func(): return M.men.size() >= 20); ok("they land beside Pailin and let everybody out", dn > 0, "%.0f s, %d out, %.0f m from the flag" % [dn, M.men.size(), D[0].pos.distance_to(g.ppos(pl))]); V.close(); g.cmd.look(pl.x, pl.z, 260); g.cam.position = g.ppos(pl); g.set_process(true); await frames(60); await snap("flight_land"); g.set_process(false)
		var one: float = await _fly(420, func(): return pl.owner == 0); ok("Pailin is taken", one > 0, "%.0f s, %d of 3 enemies left" % [one, foe.filter(func(e): return e.alive).size()])
		var tw: float = await _fly(400, func(): return M.st == "take" and M.men.is_empty()); var on: int = F._aboard(D); ok("four stay, the others get in again", tw > 0 and on >= 10, "%.0f s, %d on board, %d soldiers near the flag" % [tw, on, g.live.filter(func(u): return u.team == 0 and u.kin == "inf" and u.pos.distance_to(g.ppos(pl)) < 120).size()])
		var th: float = await _fly(1500, func(): return fly.call(M)); ok("then Kamrieng, and the flight is finished", th > 0 and km_.owner == 0, "%.0f s, %s, %d helicopters" % [th, g.hud.msg_s, D.filter(func(u): return u.alive).size()]); await _fly(90, func(): return false); ok("they wait there on the ground", D.filter(func(u): return u.alive).all(func(u): return u.pos.distance_to(g.ppos(km_)) < 250 and u.pos.y - Map.ghw(u.pos) < 4), str(D.map(func(u): return [roundi(u.pos.distance_to(g.ppos(km_))), roundi(u.pos.y - Map.ghw(u.pos))])))
		ok("the escorts are free again", E.all(func(u): return not u.alive or u.ord.get("esc") == null)); ok("Pailin still has guards", g.live.filter(func(u): return u.team == 0 and u.kin == "inf" and u.pos.distance_to(g.ppos(pl)) < 60).size() >= 2)
	if k == 1:
		var kk := _flag("Koh Kong"); var ch := _flag("Koh Chang"); var b: Dictionary = g.sites[0].filter(func(s): return s.n == "Koh Kong")[0]; var D := _heli(b, 2); g.step(.05); _foes(kk, 1); _foes(ch, 1); F.draft.n = 2; F.add(kk, false); F.add(ch, false); F.draft.home = true; var sam: Ent = g.sites[1].filter(func(s): return s.n == "Laem Ngop")[0].structs.filter(func(e): return e.type == "sam")[0]
		g.awy.mem_t = 0.0; for i in 40: g.spotted[0][sam] = g.match_t + 9; g.step(.05)
		ok("the battery at Laem Ngop reaches Koh Chang: it warns", F.risk(F.draft.stops[1]) and not F.risk(F.draft.stops[0])); g.set_process(true); g.still = true; g.cmd.enter(false) if g.state != "cmd" else null; V.open(); V._all(); V._refresh(); await frames(4); await snap("flight_risk"); V.close(); g.still = false; g.set_process(false); g.kill(sam, null); ok("starts", F.begin()); var M: Dictionary = F.cur
		var a: float = await _fly(900, func(): return kk.owner == 0); ok("Koh Kong is taken", a > 0, "%.0f s" % a); var c: float = await _fly(1800, func(): return fly.call(M)); ok("then the island Koh Chang", c > 0 and ch.owner == 0 and g.hud.msg_s.contains("finished"), "%.0f s, %s" % [c, g.hud.msg_s])
		var d: float = await _fly(1500, func(): return D.all(func(u): return Map.local(b.x, b.z).distance_to(u.pos) < 900 and u.pos.y - Map.ghw(u.pos) < 4)); ok("they fly home and land", d > 0, "%.0f s, %s" % [d, D.map(func(u): return roundi(Map.local(b.x, b.z).distance_to(u.pos)))])
	if k == 2:
		var D := _heli(bt, 2); g.step(.05); var foe := _foes(pl, 14); for e in foe: e.hp = 900.0
		F.draft.n = 2; F.add(pl, false); F.begin(); var M: Dictionary = F.cur; for u in D: u.hp = 1e5
		var a: float = await _fly(2600, func(): return M.tries == 1); ok("too strong: back for more", a > 0 and M.st == "load", "%.0f s, %s" % [a, g.hud.msg_s]); var c: float = await _fly(1500, func(): return M.st == "take"); ok("full again", c > 0 and D.all(func(u): return u.cargo.size() == g.tr.seats(u)))
		for e in foe: if e.alive: g.kill(e, null)
		var e_: float = await _fly(2000, func(): return fly.call(M)); ok("the second time they take it", e_ > 0 and pl.owner == 0, "%.0f s" % e_)
	if k == 3:
		var D := _heli(bt, 3); g.step(.05); F.draft.n = 3; F.add(pl, false); F.add(km_, false); F.draft.guard = 2; for s in F.draft.stops: s.load = false # they leave guards there
		F.begin(); var M: Dictionary = F.cur; await _fly(200, func(): return M.st == "take"); await _fly(60, func(): return false)
		g.cmd.sel = [D[2]]; g.cmd.order(Vector2(bt.x, bt.z + 3000)); await _fly(3, func(): return false); ok("an order takes one out of the flight", M.crew.size() == 2 and not M.crew.has(D[2]) and D[2].ord.get("trip", 0) == 0)
		F.cur = F.draft; ok("only the free one is offered", F.spare() == [D[2]]); var x: Dictionary = bytes_to_var(var_to_bytes(g.save.pack())); ok("it is saved", x.trips.size() == 1 and x.trips[0][1].size() == 2, str(x.trips)); var idx := {}; for i in g.ents.size(): idx[g.ents[i]] = i
		var o: Dictionary = g.save._unord(g.save._ord(D[0].ord, idx), g.ents); ok("the orders too", o.trip == M.no and o.lz and o.at == D[0].ord.at); F.unpack(F.pack(func(u): return idx[u]), func(i): return g.ents[i]); var N: Dictionary = F.runs[0]; ok("the same flight after loading", N.crew == [D[0], D[1]] and N.stops.size() == 2 and N.stops[0].p == pl and N.st == "take" and N.guard == 2)
		D[0].hp = D[0].d.hp * .2; g.cmd.set_auto(1); await _fly(5, func(): return D[0].ord.get("ret", false)); ok("a damaged one goes home", D[0].ord.get("ret", false) and N.crew.has(D[0]) and F.now(N).p == pl); var a: float = await _fly(3500, func(): return fly.call(N)); ok("and comes back, the flight is finished", a > 0 and pl.owner == 0 and km_.owner == 0, "%.0f s, %s" % [a, g.hud.msg_s])
	if k >= 8:
		var D := _heli({x = km_.x + 3000, z = km_.z}, 2); pl.owner = -1; pl.prog = 0.0; km_.owner = 0; km_.prog = 1.0; g._flag_look(km_); var Q := []; for i in 12: var a := i * TAU / 12; var p: Vector3 = g.ppos(km_) + Vector3(cos(a), 0, sin(a)) * (20 + i); p.y = Map.gh(p); var q: Ent = g.make_unit("inf", 0, p, 0.0); q.ord = g.tr.order_at(p.x + Map.ox, p.z + Map.oz); q.ord.stay = true; q.ord.done = 0.0; Q.append(q)
		for i in 2: Q[i].ord.keep = true # told to hold
		g.step(.05); F.draft.full = false; F.draft.guard = 4; ok("twelve soldiers at the flag, four stay", F.men_at(km_, F.draft, true).size() == 8 and F.men_at(km_, F.draft, false).size() == 8 and not Q[0] in F.men_at(km_, F.draft, false), "%d, %d" % [F.men_at(km_, F.draft, true).size(), F.men_at(km_, F.draft, false).size()]); var sup0: float = g.sup[0]
		if k == 8: F.add(km_, false); ok("a stop at our own flag picks them up", F.draft.stops[0].load); g.cmd.sel = []; g.set_process(true); g.still = true; V.open(); F.add(pl, false); V.t = 0; await frames(4); ok("the list says it", F.how(F.draft, F.draft.stops[0])[0] == "picks up soldiers: 8 of 12 there get in", F.how(F.draft, F.draft.stops[0])[0]); await snap("flight_load"); V._press(F.draft.stops[0], V.FX.turn + 5, 1); ok("the button changes it", not F.draft.stops[0].load); V._press(F.draft.stops[0], V.FX.turn + 5, 1); ok("and back", F.draft.stops[0].load); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect())); V.close(); g.still = false; g.set_process(false)
		else: F.add(pl, false); ok("the flag is closer than the base", is_same(F._base(D[0], F.draft), km_), str(F._base(D[0], F.draft).get("n", ""))); km_.prog = .5; ok("not while the enemy is taking it", not is_same(F._base(D[0], F.draft), km_)); km_.prog = 1.0
		ok("both fly", F.crew().size() == 2, str(F.crew().size())); ok("starts", F.begin()); var M: Dictionary = F.cur; ok("to the flag for soldiers", is_same(M.base, km_)); var idx := {}; for i in g.ents.size(): idx[g.ents[i]] = i
		var x: Array = bytes_to_var(var_to_bytes(F.pack(func(u): return idx[u]))); F.unpack(x, func(i): return g.ents[i]); M = F.runs[0]; ok("also after loading a saved game", is_same(M.base, km_) and M.stops[0].load == (k == 8))
		var a: float = await _fly(600, func(): return M.st == "take"); ok("they get in at the flag", a > 0 and F._aboard(D) >= 14 and D.all(func(u): return u.pos.distance_to(g.ppos(km_)) < 400), "%.0f s, %d on board" % [a, F._aboard(D)]); var old_: int = D.reduce(func(n, u): return n + u.cargo.filter(func(q): return q in Q).size(), 0); ok("eight who stood there, new ones for the rest", old_ == 8 and g.sup[0] < sup0, "%d, supply %.0f, %.0f" % [old_, sup0, g.sup[0]]); ok("four stay at the flag", Q.filter(func(q): return q.in_v == null and q.alive and q.pos.distance_to(g.ppos(km_)) < 120).size() == 4); ok("off to the next flag", F.now(M).p == pl)
		var b: float = await _fly(1500, func(): return pl.owner == 0); ok("and they take it", b > 0, "%.0f s" % b)
		if k == 9: # nobody is left there, and the flag is lost on the way
			F.halt(M.no); for u in D: for q in u.cargo.duplicate(): g.kill(q, null); u.cargo.erase(q)
			for q in g.live.duplicate(): if q.team == 0 and q.kin == "inf" and q.in_v == null and q.pos.distance_to(g.ppos(pl)) < 600: g.kill(q, null)
			pl.prog = 1.0; g.step(.05); var sl := _flag("Sampov Lun"); sl.owner = 1; sl.prog = -1.0; for u in D: u.pos = Map.local(pl.x + 4000, pl.z); u.pos.y = Map.ghw(u.pos) + 80
			F.draft.n = 2; F.add(sl, false); F.begin(); M = F.cur; var was: Dictionary = M.base; ok("the next one loads at a flag again", F.flag(was), str(was.get("n", ""))); was.owner = 1; was.prog = -1.0; await _fly(2, func(): return false); ok("lost: another place", not is_same(M.base, was) and not M.base.is_empty(), str(M.base.get("n", "")))
			F.halt(M.no); pl.owner = 0; pl.prog = 1.0; for u in D: u.pos = Map.local(pl.x + 2500, pl.z); u.pos.y = Map.ghw(u.pos) + 80
			F.seen = [-1, -1.0]; F.draft.stops = []; F.draft.n = 2; F.add(pl, false); F.add(sl, false); ok("nobody at the flag: new ones are offered", F.draft.stops[0].load and F.how(F.draft, F.draft.stops[0])[0] == "new soldiers get in here" and g.live.filter(func(q): return q.team == 0 and q.kin == "inf" and q.in_v == null and q.pos.distance_to(g.ppos(pl)) < 300).is_empty(), F.how(F.draft, F.draft.stops[0])[0]); F.begin(); M = F.cur; sup0 = g.sup[0]
			a = await _fly(300, func(): return M.st == "take"); ok("they appear at the flag and get in", a > 0 and F._aboard(D) == (20 if M.full else 14) and D.all(func(u): return u.pos.distance_to(g.ppos(pl)) < 300) and g.sup[0] < sup0 and F.now(M).p == sl, "%.0f s, %d on board, supply %.0f, %.0f" % [a, F._aboard(D), sup0, g.sup[0]]); F.halt(M.no)
	if k == 7:
		var kk: Dictionary = g.sites[0].filter(func(s): return s.n == "Koh Kong")[0]; var far: Ent = _heli(kk, 1)[0]; var near: Ent = _heli(bt, 1)[0]; var mid: Ent = _heli({x = bt.x + 30000, z = bt.z}, 1)[0]; g.step(.05); g.cmd.sel = []; var tip := func(c: Control, p: Vector2, b: int) -> void: for down in [true, false]: mouse(c.get_global_transform() * p, b, down)
		g.cmd.look(kk.x, kk.z, 900); g.set_process(true); g.still = true; V.open(); ok("no flag yet: the one where the commander looks, all on the map", F.crew() == [far] and F.spare().all(func(u): return Rect2(0, 0, V.MAP, V.MAP).has_point(V._at(F._w2(u))))); F.add(pl, false); V.t = 0; await frames(4); ok("the nearest one goes, none from far away", F.crew() == [near] and F.spare() == [near, mid, far], str(F.crew().map(func(u): return roundi(F._w2(u).distance_to(Vector2(pl.x, pl.z)) / 1000)))); await snap("flight_near")
		F.draft.full = false; far.pos = Map.local(pl.x + 9000, pl.z); far.pos.y = Map.ghw(far.pos) + 100; ok("an empty one close to our flag is first: soldiers get in there", F.spare()[0] == far and F.crew() == [far], str(F.spare().map(func(u): return roundi(F.secs(u, F.draft))))); g.tr.load_squad(far, 1); ok("with a soldier on board it is there first", F.spare()[0] == far and F.crew() == [far])
		V.t = 0; await frames(3); tip.call(V.who, Vector2(200, V.WROW * 1.5), MOUSE_BUTTON_LEFT); await frames(3); ok("a click in the list adds one", F.crew() == [far, near] and F.draft.hand, str(F.crew().size())); tip.call(V.who, Vector2(200, V.WROW * .5), MOUSE_BUTTON_LEFT); await frames(3); ok("and takes one out", F.crew() == [near])
		V.vc = F._w2(mid); V.span = 60000.0; await frames(2); tip.call(V.map, V._at(F._w2(mid)), MOUSE_BUTTON_LEFT); await frames(3); ok("a click on the map too", F.crew() == [near, mid], str(F.crew().size())); V.vc = (F._w2(mid) + Vector2(pl.x, pl.z)) / 2; V.span = 200000.0; V.over = mid; await frames(3); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); await snap("flight_pick")
		V._count(1); ok("plus takes the next one", F.crew().size() == 3); V._count(-1); ok("minus leaves the last one", F.crew() == [far, near], str(F.crew().size())); V.near_b.pressed.emit(); ok("the button goes back to the nearest", not F.draft.hand and F.crew() == [far, near]); for u in F.crew(): F.toggle(u)
		V.t = 0; await frames(3); ok("nobody picked: no start", F.crew().is_empty() and V.go.disabled and not F.begin(), V.info.text); F.toggle(mid); V.close(); g.cmd.sel = []; V.open(); ok("the choice stays while there is a plan", F.crew() == [mid]); V.t = 0; await frames(3); V.go.pressed.emit(); ok("the one that was picked flies", F.runs.size() == 1 and F.runs[0].crew == [mid] and not F.draft.hand); await frames(3); await snap("flight_gone")
		V.close(); g.cmd.sel = [near]; V.open(); ok("selected before: that one", F.cur.no == 0 and F.crew() == [near]); V.close(); g.cmd.sel = []; V.open(); ok("a new plan starts with the nearest", not F.draft.hand); for i in 7: _heli({x = bt.x + 2000 * i, z = bt.z + 9000}, 1)
		g.still = false; g.step(.05); V._refresh(); V.wf = 99; V._refresh(); ok("a long list scrolls", V.wf == V.fl.size() - V.WN and V.fl.size() == 9, str(V.fl.size())); V.close(); g.set_process(false)
	if k == 6:
		var D := _heli(bt, 1); g.step(.05); D[0].pos = Map.local(bt.x, bt.z) + Vector3(4000, 0, 0); D[0].pos.y = Map.ghw(D[0].pos) + 60; pl.owner = -1; pl.prog = 0.0; km_.owner = -1; km_.prog = 0.0; var one: int = g.tr.load_squad(D[0], 1); ok("one soldier on board", D[0].cargo.size() == 1, str(one))
		F.draft.n = 1; F.add(pl, false); F.add(km_, false); ok("it does not want to go to a base", not F.loads(D[0], F.draft)); F.begin(); var M: Dictionary = F.cur; await _fly(3, func(): return false); ok("it flies straight to the first flag", M.st == "take" and D[0].ord.at == M.stops[0].id, M.st)
		var a: float = await _fly(1500, func(): return pl.owner == 0); ok("one soldier takes Pailin", a > 0, "%.0f s" % a); var b: float = await _fly(1500, func(): return fly.call(M)); ok("gets in again and takes the next one, without a base in between", b > 0 and km_.owner == 0 and g.hud.msg_s.contains("finished"), "%.0f s, %s" % [b, g.hud.msg_s])
	if k == 5:
		var D := _heli(bt, 2); g.step(.05); g.sup[0] = 0.0
		F.draft = F._new(); F.cur = F.draft; F.draft.n = 1; F.add(_flag("Sampov Lun"), false); F.begin(); var w: float = await _fly(1500, func(): g.sup[0] = 0.0; return F.runs.is_empty()); ok("without supply and soldiers it gives up and says why", w > 0 and g.hud.msg_s.contains("no soldiers to carry"), "%.0f s, %s" % [w, g.hud.msg_s])
		F.draft.n = 1; F.add(pl, false); F.begin(); F.halt(F.runs[0].no); ok("stop", F.runs.is_empty() and D.any(func(u): return u.ord.get("keep", false)))
	if k == 4:
		var c: Dictionary = g.sites[1].filter(func(s): return s.n == "Chanthaburi")[0]; var bo := _flag("Bo Rai"); var D := []; for i in 2: var p: Vector3 = g.col.open(Map.local(c.x + 200 + 45 * i, c.z + 300), 16.0, true); p.y = Map.gh(p) + 1.6; D.append(g.make_unit("uh60", 1, p, 0.0, false, 1, "ru"))
		g.step(.05); for u in [D[0], D[1]]: g.live.append(u) if not g.live.has(u) else null
		bo.owner = 0; bo.prog = 1.0; g.hq.as_(1, g.cmd.set_auto.bind(0)); var sp := [[[false, g.points.find(bo), false, 1, 0.0]], 4, false, 0, 1]
		ok("Red's commander starts one with data", _give("trip", [D.map(func(u): return u.id), sp]) == true); var R = g.hq.box.game.flt; ok("it is his", R.runs.size() == 1 and F.runs.is_empty()); var L: Array = bytes_to_var(var_to_bytes(R.pack(g.hq.num))); ok("the other PC can be told", L.size() == 1 and L[0][1].size() == 2, str(L))
		_give("trip_set", [1, [[[false, g.points.find(bo), false, 1, 0.0], [false, g.points.find(pl), false, 2, 0.0]], 2, true, 0, 2]]); ok("he can change it", R.runs[0].stops.size() == 2 and R.runs[0].home); ok("nothing of others", _give("trip", [[_heli(bt, 1)[0].id], sp]) == false)
		var a: float = await _fly(1500, func(): return bo.owner == 1); ok("Bo Rai is taken for Red", a > 0, "%.0f s" % a); ok("his messages", _said("Bo Rai is ours") or _said("off to Bo Rai")); _give("trip_stop", [1]); ok("and stops it", R.runs.is_empty())
func sets() -> void: # ready-made sets of defences, scripts/fort_sets.gd: what they contain, places, too little supply, a flag that is taken or lost, saving
	g.S.prog = true; g.S.size = 64; g.S.start = 10; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(10); quiet(); g.S.size = 64; g.set_process(false); g.cmd.set_auto(0); var F = g.fort; var T = g.tech; var Q = F.sets; var V = g.hud.fort; F.auto = [false, false]; T.auto = [false, false]
	var free: Array = g.points.filter(func(p): return g.sites[0].all(func(s): return Vector2(s.x - p.x, s.z - p.z).length() > 4000)); var P: Dictionary = free[0]; P.owner = 0; var S: Dictionary = Q.place(0, P.n, true); ok("a flag far from the bases", S.n == P.n and Q.place(1, P.n, true).is_empty())
	var types := func(L: Array) -> Array: var r := L.duplicate(); r.sort(); return r
	ok("only machine guns without research", types.call(Q.bill(0, "quick", S).L) == ["mgp", "mgp"] and Q.bill(0, "quick", S).no == ["atgun", "aaa", "dpad", "wtow", "dep"], str(Q.bill(0, "quick", S)))
	for id in ["gun1", "atn1", "wat1", "lite", "dep1"]: T.give(0, id)
	var B: Dictionary = Q.bill(0, "quick", S); ok("the quick set", types.call(B.L) == ["aaa", "atgun", "atgun", "dep", "dpad", "mgp", "mgp", "wtow"] and B.cost == 128 and B.no.is_empty(), str(B))
	ok("the strong set takes what there is", Q.bill(0, "strong", S).L.has("rdo") and Q.bill(0, "strong", S).L.has("aaa") and not Q.bill(0, "strong", S).L.has("ciws"), str(Q.bill(0, "strong", S)))
	var settle := func() -> void: # until everything has its place; the houses are worked out by other threads
		for i in 3000:
			if Q.wait.all(func(q): return q.x != INF): return
			Q.update(.001); g.col.update(.001); OS.delay_msec(1)
	# too little supply: some now, the rest later
	g.sup[0] = 20.0; ok("ordered", Q.add(0, "quick", S) == 8 and Q.waits(0).size() == 8 and Q.bill(0, "quick", S).L.is_empty(), "nothing twice"); settle.call()
	ok("builds what it can pay", F.jobs.size() >= 1 and F.jobs.size() < 8 and F.jobs.size() + Q.waits(0).size() == 8 and g.sup[0] >= 0, "%d begun, %d wait, %.1f supply left" % [F.jobs.size(), Q.waits(0).size(), g.sup[0]])
	S = Q.place(0, P.n, true); ok("everything has its place", Q.waits(0).all(func(q): return q.x != INF and Vector2(q.x - P.x, q.z - P.z).length() <= F.POST)); V.toggle(); V.show(S); V.t = 0; g.set_process(true); g.still = true; await frames(6); await snap("sets_window"); ok("window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), "%s in %s" % [V.box.get_rect(), g.hud.size]); ok("the buttons say it", V.stop_b.visible and V.stop_b.text.contains(str(Q.waits(0).size())) and V.set_b.quick.text.contains("-"), "%s | %s" % [V.stop_b.text, V.set_b.quick.text]); V.toggle(); g.still = false; g.set_process(false)
	g.sup[0] = 200.0; for i in 10: Q.update(1.01)
	ok("the rest when there is supply", F.jobs.size() == 8 and Q.waits(0).is_empty(), "%d begun, %d wait" % [F.jobs.size(), Q.waits(0).size()])
	var front: float = g._face(0, Map.local(P.x, P.z)); var ahead := func(j: Dictionary) -> float: return (j.x - P.x) * sin(front) + (j.z - P.z) * cos(front)
	var guns: Array = F.jobs.filter(func(j): return j.ty in ["mgp", "atgun"]); print("  metres towards the enemy: ", F.jobs.map(func(j): return [j.ty, roundi(ahead.call(j))])); ok("guns against vehicles stand towards the enemy", guns.filter(func(j): return ahead.call(j) > 0).size() >= 3)
	var V0 := []; for i in 30: var a := i * TAU / 30; var p := Vector2(P.x + sin(a) * 130, P.z + cos(a) * 130); for x in range(-2, 3): for z in range(-2, 3): g.col.tile(g.col.at(p.x + x * 500, p.y + z * 500))
	for i in 30: var a := i * TAU / 30; V0.append(Q.view(0, Vector2(P.x + sin(a) * 130, P.z + cos(a) * 130)))
	V0.sort(); var mine: Array = guns.map(func(j): return Q.view(0, Vector2(j.x, j.z))); ok("guns have a better view than most places around the flag", mine.reduce(func(s, v): return s + v, 0.0) / mine.size() >= V0[15], "%s, around the flag %.2f to %.2f, half below %.2f" % [mine.map(func(v): return snappedf(v, .01)), V0[0], V0[-1], V0[15]])
	ok("they do not touch", F.jobs.all(func(a): return F.jobs.all(func(b): return is_same(a, b) or Vector2(a.x - b.x, a.z - b.z).length() > g.FAC.us.sdef[a.ty].r + g.FAC.us.sdef[b.ty].r)))
	for j in F.jobs: j.left = 0.0
	F.update(.05); S = Q.place(0, P.n, true); ok("built", F.built(S).size() == 8 and Q.bill(0, "quick", S).L.is_empty())
	# a base, and saving
	var base: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; for id in ["rad2", "gun2", "msl1", "msl2", "bat2", "atg1", "mor1", "rds2"]: T.give(0, id)
	g.sup[0] = 0.0; var n: int = Q.add(0, "strong", base); settle.call()
	ok("the strong set at an airbase", n == Q.SETS.strong.base.size() and Q.waits(0).size() == n and F.jobs.is_empty(), "%d ordered, %d wait" % [n, Q.waits(0).size()]); Q.every(0, "quick"); var slot := "test_q%d" % OS.get_process_id(); var was := str(Q.pack()); ok("save", g.save.write(slot)); Q.clear(); g.save.load_game(slot); await frames(3); quiet(); g.set_process(false); ok("the same after loading", str(Q.pack()) == was, str(Q.pack()).left(200)); DirAccess.remove_absolute(g.save.path(slot))
	V.toggle(); V.show(g.sites[0].filter(func(s): return s.n == base.n)[0]); V.t = 0; g.set_process(true); g.still = true; await frames(6); await snap("sets_base"); V.toggle(); g.still = false; g.set_process(false)
	Q.stop(0); ok("stopped", Q.waits(0).is_empty())
	# bridges: two carriageways next to each other are one place, everybody finds the nearest one, and the list survives a saved game
	Q.every(0, ""); for i in 8: g.bri.update(.1) # whose bridges they are is known some steps after loading
	var twin: Dictionary = g.bri.posts.filter(func(p): return not p.also.is_empty() and not g.bri.flag(p).is_empty() and g.sites[0].all(func(s): return Vector2(s.x - p.x, s.z - p.z).length() > 4000))[0]; g.bri.flag(twin).owner = 0; g.bri._owners(); Q.update(1.01)
	ok("no two places at one bridge", g.bri.posts.all(func(a): return g.bri.posts.all(func(b): return is_same(a, b) or Vector2(a.x - b.x, a.z - b.z).length() > g.bri.TWIN)), "%d places, %d bridges" % [g.bri.posts.size(), Map.br.size()]); ok("the old name of the second one is still known", is_same(g.bri.post(twin.also[0]), twin), "%s = %s" % [twin.also[0], twin.n])
	ok("each bridge has its own defences", g.bri.held(0).all(func(p): return F.site_at(0, "mgp", p.x, p.z).n == p.n or not F.site_at(0, "mgp", p.x, p.z).has("post") or g.points.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < F.POST)), "%d held" % g.bri.held(0).size())
	S = Q.place(0, twin.n, true); g.sup[0] = 0.0; n = Q.add(0, "quick", S); settle.call(); ok("the quick set at a bridge with two carriageways", n == 8 and Q.waits(0, S).size() >= 7 and Q.waits(0, S).all(func(q): return q.x != INF), "%s: %d ordered, %d have a place" % [twin.n, n, Q.waits(0, S).size()]); n = Q.waits(0, S).size()
	ok("save with a bridge", g.save.write(slot)); Q.clear(); g.save.load_game(slot); for i in 8: g.bri.update(.1); Q.update(.1)
	ok("the bridge keeps its list after loading", Q.waits(0).size() == n, "%d of %d" % [Q.waits(0).size(), n]); await frames(3); quiet(); g.set_process(false); DirAccess.remove_absolute(g.save.path(slot))
	g.sup[0] = 200.0; for i in 10: Q.update(1.01)
	ok("the bridge builds them", F.jobs.filter(func(j): return j.S.n == twin.n).size() == n and Q.waits(0).is_empty(), "%d begun" % F.jobs.size()); Q.every(0, "quick")
	# by itself at every flag that is taken; a flag that is lost
	var P2: Dictionary = g.points.filter(func(p): return p.owner != 0 and p.n != P.n and g.sites[0].all(func(s): return Vector2(s.x - p.x, s.z - p.z).length() > 4000))[0]; g.sup[0] = 0.0; Q.update(1.01); ok("nothing for flags we have", Q.waits(0).is_empty()); P2.owner = 0; Q.update(1.01); ok("a taken flag gets its set", Q.waits(0).size() == 8 and Q.waits(0).all(func(q): return q.n == P2.n), str(Q.waits(0).map(func(q): return [q.n, q.ty])))
	P2.owner = 1; Q.update(1.01); ok("gone with the flag", Q.waits(0).is_empty())
	# an order of the other commander
	P2.owner = 1; g.hq.two = true; g.hq.begin(); ok("not at a flag of the other side", int(g.hq.run(1, {n = "fort_set", a = ["quick", P.n, true]})) == 0); var r = g.hq.run(1, {n = "fort_set", a = ["quick", P2.n, true]}); ok("the second commander orders for Red", int(r) == Q.waits(1).size() and int(r) > 0 and Q.waits(0).is_empty(), str(r)); g.hq.two = false; Q.clear()
func strike() -> void: # strike plans, scripts/strike.gd. Cases can run at the same time: 0 the window and a whole strike with escorts, 1 saving, orders, calling off, planes that are ready, 2 a second commander, 3 an area and the game counts, 4 its strike against a defended airbase, 5 the same with as many bombers as possible, 6 bridges as targets and planned missiles at one, 7 a strike against one, 8 with the guided bombs of the mixed loadout, 9 with glide bombs, 10 which planes fly, from which base
	var C := _case(); for k in 11: if C in [-1, k]: await _strike(k)
func _strike(k: int) -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.S.start = 10; g.hq.two = k == 2; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.S.size = 64; g.cmd.set_auto(1); g.cmd.reinf = false; g.sup = [3000.0, 3000.0]; g.ros.draft = 0.0
	if k < 3 or k > 5: for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux: g.kill(e, null)
	if k == 10: await _strike_who(); return
	if k > 5: await _strike_bridge(k); return
	var K = g.stk; var V = g.hud.strike; var A: Dictionary = g.cmd.starts("jet")[0]; var E: Array = g.sites[1].filter(func(s): return s.structs.any(func(e): return e.type == "port")); E.sort_custom(func(a, b): return Vector2(a.x - A.x, a.z - A.z).length() < Vector2(b.x - A.x, b.z - A.z).length()); var port: Dictionary = E[0]; var B: Array = port.structs.filter(func(e): return e.alive and not e.aux)
	print("  from %s to %s, %.0f km, %d buildings" % [A.n, port.n, Vector2(port.x - A.x, port.z - A.z).length() / 1000, B.size()])
	if k == 0:
		g.set_process(true); g.still = true; await tap(KEY_F6); await frames(4); ok("F6 opens it", V.box.visible); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); ok("four F-35 with glide bombs and two F-15 with air-to-air missiles", K.draft.wings.map(func(w): return [w.ty, w.kit, w.n, w.esc]) == [["jet", "glide", 4, false], ["hfgt", "a2a", 2, true]], str(K.draft.wings)); ok("no target: no start", V.go.disabled)
		V.vc = Vector2(port.x, port.z); V.span = 200000.0; V.click(V._at(Vector2(port.x, port.z)) + Vector2(3, 2), 1); ok("a click on the base takes all its buildings", K.draft.targets.size() == B.size(), "%d of %d" % [K.draft.targets.size(), B.size()]); V.t = 0; await frames(4); await snap("strike_plan"); print("  ", V.info.text)
		K.draft.targets = K.draft.targets.slice(0, 2); K.draft.own = true; for T in K.draft.targets: T.n = 8; T.own = true # two or three of them are shot down
		K.draft.wings = []; K.usual(); for w in K.draft.wings: w.own = true # by hand, as a player would who knows what he wants
		V._refresh(); ok("it can start", not V.go.disabled, K.problem()); var sup0: float = g.sup[0]; V.go.pressed.emit(); var M: Dictionary = K.runs[0] if not K.runs.is_empty() else {}; if M.is_empty(): ok("it starts", false, g.hud.msg_s); return
		ok("six planes are built and paid", K.coming(M).size() == 6 and g.sup[0] < sup0, "%d, %.0f supply" % [K.coming(M).size(), sup0 - g.sup[0]]); await frames(4); await snap("strike_make"); V.close(); g.still = false; g.set_process(false)
		var a: float = await _fly(400, func(): return M.st == "up"); ok("all are ready", a > 0 and M.crew.size() == 6, "%.0f s, %d" % [a, M.crew.size()]); ok("with the loadouts", M.crew.filter(func(u): return u.type == "jet" and u.kit == "glide").size() == 4 and M.crew.filter(func(u): return u.type == "hfgt" and u.kit == "a2a").size() == 2)
		var b: float = await _fly(500, func(): return M.st == "go"); ok("they gather", b > 0, "%.0f s, %d in the air" % [b, M.crew.filter(func(u): return not u.gnd).size()]); await _fly(90, func(): return M.st != "go"); var v: Ent = K.lead(M)
		if v != null: ok("in formation", K.strikers(M).all(func(u): return u.pos.distance_to(v.pos) < 1500), str(K.strikers(M).map(func(u): return roundi(u.pos.distance_to(v.pos))))); ok("the escorts beside them", M.crew.filter(func(u): return K.esc(M, u)).all(func(u): return u.pos.distance_to(v.pos) < 4000), str(M.crew.filter(func(u): return K.esc(M, u)).map(func(u): return roundi(u.pos.distance_to(v.pos))))); print("  ", g.cmd.doing(v), K.state(M))
		if v != null: g.set_process(true); g.still = true; g.cmd.sel = [v]; g.cmd.follow(); await frames(20); await snap("strike_way"); g.cmd.unfollow(); V.open(); V._show(M); await frames(6); await snap("strike_way_map"); V.close(); g.still = false; g.set_process(false)
		var c: float = await _fly(2500, func(): return M.st == "home"); ok("they drop", c > 0 and M.sent >= 8, "%.0f s, %d bombs" % [c, M.sent]); ok("both targets destroyed", await _fly(200, func(): return M.targets.all(func(T): return not T.e.alive)) > 0, str(M.targets.map(func(T): return [T.e.d.n, T.e.alive, roundi(T.e.hp), T.sent])))
		var e: float = await _fly(3000, func(): return not K.runs.has(M)); ok("everybody comes home", e > 0 and M.crew.size() == 6, "%.0f s, %d, %s" % [e, M.crew.size(), g.hud.msg_s]); await _fly(90, func(): return false); ok("and stays at the hangar", M.crew.all(func(u): return u.gnd), str(M.crew.map(func(u): return u.op.get("st", "air"))))
		K.draft.targets = []; K.add(B[2].pos.x + Map.ox, B[2].pos.z + Map.oz, B[2]) if B.size() > 2 else null; ok("the next strike uses the same planes", K.crew(K.draft).use.size() == 6, str(K.crew(K.draft).use.size()))
	if k == 1:
		K.usual(); K.draft.wings[0].n = 2; K.draft.wings[1].n = 1; K.add(B[0].pos.x + Map.ox, B[0].pos.z + Map.oz, B[0]); ok("starts", K.begin(), K.problem()); var M: Dictionary = K.cur; await _fly(500, func(): return M.st == "go"); ok("on the way", M.st == "go" and M.crew.size() == 3, "%s, %d" % [M.st, M.crew.size()])
		var x: Dictionary = bytes_to_var(var_to_bytes(g.save.pack())); ok("it is saved", x.strikes.size() == 1 and x.strikes[0][4].size() == 3, str(x.strikes)); var idx := {}; for i in g.ents.size(): idx[g.ents[i]] = i
		var o: Dictionary = g.save._unord(g.save._ord(M.crew[0].ord, idx), g.ents); ok("the orders too", o.get("stk", 0) == M.no); K.unpack(K.pack(func(u): return idx.get(u, -1)), func(i): return g.ents[i] if i >= 0 else null); var N: Dictionary = K.runs[0]; ok("the same strike after loading", N.crew == M.crew and N.st == "go" and N.targets.size() == 1 and N.targets[0].e == B[0])
		var u: Ent = K.strikers(N)[1]; g.cmd.sel = [u]; g.cmd.order(Vector2(A.x, A.z)); await _fly(3, func(): return false); ok("an order takes one out", N.crew.size() == 2 and not u.ord.has("stk")); K.halt(N.no); ok("called off", N.st == "home"); var a: float = await _fly(1500, func(): return K.runs.is_empty()); ok("they land", a > 0, "%.0f s, %s" % [a, g.hud.msg_s])
		K.draft = K._new(); K.cur = K.draft; K.draft.own = true; K.draft.wings = [{ty = "sbomb", kit = "guided", n = 1, esc = false, own = true}]; K.take([B[0]]); K.plan(); g.sup[0] = 900.0; ok("a bomber with guided bombs", K.begin(), K.problem()); M = K.cur; a = await _fly(3500, func(): return not B[0].alive); ok("drops them in a strike", a > 0 and M.sent > 0, "%.0f s, %d bombs, %.0f left" % [a, M.sent, B[0].hp])
	if k == 2:
		var mine: Array = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.alive and not e.aux))[0].structs.filter(func(e): return e.alive and not e.aux); var no0: bool = _give("sortie", [["", [["jet", "glide", 2, false], ["hfgt", "a2a", 1, true]], [[mine[0].id, 0.0, 0.0, 5]]]]) == true; var R = g.hq.box.game.stk; ok("Red's commander starts one with data", no0 and R.runs.size() == 1 and K.runs.is_empty(), str(R.runs.size())); if R.runs.is_empty(): return
		var M: Dictionary = R.runs[0]; var L: Array = bytes_to_var(var_to_bytes(R.pack(g.hq.num))); ok("the other PC can be told", L.size() == 1 and L[0][3][0][0] == mine[0].id, str(L)); var a: float = await _fly(3500, func(): return M.sent > 0); ok("his planes drop", a > 0, "%.0f s, %s" % [a, M.st]); _give("sortie_stop", [M.no]); ok("and he calls it off", M.st == "home")
	if k >= 3:
		var D: Array = g.sites[1].filter(func(q): return q.structs.any(func(e): return e.type == "air" and e.alive)); var S: Dictionary = D[0]; var hid: Array = S.structs.filter(func(e): return e.aux); var sum := func() -> int: return K.draft.targets.reduce(func(n, T): return n + T.n, 0)
		g.set_process(true); g.still = true; V.open(); await frames(4); var r := Rect2(S.x - 9000, S.z - 9000, 18000, 18000); ok("an area shows only what was found", not K.inside(r).any(func(e): return e in hid) and K.inside(r).size() >= 3, "%d of %d" % [K.inside(r).size(), S.structs.size()])
		for e in hid: g.fog.find(e)
		await tap(KEY_F6); await tap(KEY_F6); await frames(3); V.vc = Vector2(S.x, S.z); V.span = 60000.0; V.arm = true; var X: Transform2D = V.map.get_global_transform();
		for q in [[r.position, 0], [r.end, 1], [r.end, 2]]:
			var at_: Vector2 = X * V._at(q[0]); if q[1] == 0: mouse(at_, MOUSE_BUTTON_LEFT, true)
			elif q[1] == 1: move(at_ - Vector2(30, 30), Vector2(100, 100)); await frames(1); move(at_, Vector2(30, 30)); await frames(3); await snap("strike_area")
			else: mouse(at_, MOUSE_BUTTON_LEFT, false)
			await frames(2)
		ok("the box takes everything known in it", K.draft.targets.size() == K.inside(r).size() and hid.all(func(e): return K.draft.targets.any(func(T): return T.e == e)), "%d targets: %s" % [K.draft.targets.size(), K.draft.targets.map(func(T): return T.e.d.n)]); V.t = 0; await frames(3)
		var W: Array = K.draft.wings.map(func(w): return "%d %s %s" % [w.n, w.ty, w.kit]); ok("the game picks enough planes", K.problem() == "" and K.draft.targets.all(func(T): return T.ok), "%s, %s" % [W, K.problem()]); ok("and shares out all they carry", sum.call() == mini(K.load_(K.draft), K.BOMBS * K.draft.targets.size()), "%d of %d: %s" % [sum.call(), K.load_(K.draft), K.draft.targets.map(func(T): return [T.e.type, T.n, snappedf(T.need, .1)])]); print("  ", V.info.text); V.t = 0; await frames(3); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); await snap("strike_auto")
		if k != 4: # eight B-1B, chosen by hand
			for w in K.draft.wings: if not w.esc: w.ty = "sbomb"; w.kit = "land"
			K.draft.own = true; V.most_b.pressed.emit(); V.t = 0; await frames(3); ok("eight B-1B carry 128 cruise missiles, all shared out", K.draft.wings[0].n == 8 and K.load_(K.draft) == 128 and sum.call() == 128, "%d planes, %d missiles, %s" % [K.draft.wings[0].n, sum.call(), K.draft.targets.map(func(T): return [T.e.type, T.n])]); print("  ", V.info.text); await snap("strike_most")
		if k == 3:
			var T0: Dictionary = K.draft.targets[1]; K.more(T0, 3); var n0: int = T0.n; V.t = 0; await frames(3); ok("a number set by hand stays", T0.n == n0 and sum.call() == 128, "%d, %d together" % [T0.n, sum.call()])
			V._count(0, -5); V.t = 0; await frames(3); ok("so does the number of planes", K.draft.wings[0].n == 3 and sum.call() == 48, "%d planes, %d missiles" % [K.draft.wings[0].n, sum.call()])
			var tk: Ent = g.make_unit("tank", 1, Map.local(S.x + 6000, S.z + 6000), 0.0); g.spotted[0][tk] = INF; g.live.append(tk); K.add(S.x + 6000, S.z + 6000, tk); V.t = 0; await frames(3); ok("a tank is nothing for cruise missiles", K.draft.targets.any(func(T): return T.e == tk and T.n == 0 and not T.ok), V.info.text.replace("\n", " ")); await snap("strike_tank")
			K.draft.targets = K.draft.targets.filter(func(T): return T.e != tk); K.draft.wings[0].kit = "guided"; V.t = 0; await frames(3); ok("other weapons are counted too", sum.call() > 48 and K.word(K.draft) == "bombs", "%d of %d" % [sum.call(), K.load_(K.draft)]); K.add(S.x + 6000, S.z + 6000, tk)
			V.auto_b.pressed.emit(); V.t = 0; await frames(3); ok("the button lets the game choose again", K.draft.targets.all(func(T): return T.ok and not T.own), str(K.draft.wings.map(func(w): return "%d %s %s" % [w.n, w.ty, w.kit]))); await snap("strike_again"); return
		g.sup[0] = 9000.0; ok("starts", K.begin(), K.problem()); var M: Dictionary = K.cur; V.close(); g.still = false; g.set_process(false); var sum0: int = M.targets.reduce(func(n, T): return n + T.n, 0)
		var a: float = await _fly(3500, func(): return M.st == "home"); print("  %.0f s, %d of %d dropped, planes %d of %d" % [a, M.sent, sum0, M.crew.size(), M.all]); await _fly(700, func(): return M.targets.all(func(T): return not T.e.alive)); var gone_: int = M.targets.filter(func(T): return not T.e.alive).size()
		print("  shot down: guns %d, missiles %d" % [g.shd.log.guns, g.shd.log.msl]); ok("the airbase and its defences are destroyed, one may be left", gone_ >= M.targets.size() - 1, "%d of %d: %s" % [gone_, M.targets.size(), M.targets.map(func(T): return [T.e.type, roundi(T.e.hp), T.sent, T.n])]); ok("nearly all planes come back", M.crew.size() >= M.all - 2, "%d of %d" % [M.crew.size(), M.all])
func _stand(ty: String, kit: String, s: Dictionary, n: int) -> Array: # planes that stand ready at this base
	var L := []; for i in n: var r: Array = g.ops.place(0, g.udef(0, ty, 1, "us"), ty, Map.local(s.x, s.z), {}, false); var u: Ent = g.make_unit(ty, 0, r[0], r[1], false, 1, "us", kit); g.ops.start(u, r); u.ord = g.tr.order_at(u.pos.x + Map.ox, u.pos.z + Map.oz); u.ord.parked = true; u.ord.keep = true; L.append(u)
	return L
func _strike_who() -> void:
	var K = g.stk; var V = g.hud.strike; var B: Array = g.sites[1].filter(func(s): return s.structs.any(func(e): return e.type == "port"))[0].structs.filter(func(e): return e.alive and not e.aux); var T: Ent = B[0]; var tw := Vector2(T.pos.x + Map.ox, T.pos.z + Map.oz)
	var A: Array = g.cmd.starts("jet").filter(func(s): return s.kind == "site"); A.sort_custom(func(a, b): return Vector2(a.x, a.z).distance_to(tw) < Vector2(b.x, b.z).distance_to(tw)); ok("two airbases", A.size() >= 2); var far: Dictionary = A[-1]; var near: Dictionary = A[0]
	var at_far: Array = _stand("jet", "glide", far, 3); var at_near: Array = _stand("jet", "glide", near, 3); var esc_: Array = _stand("hfgt", "a2a", far, 2); g.step(.05); for u in at_far + at_near + esc_: u.rest = 0.0
	print("  ", K.spare().size(), " ready, ", K.pools().map(func(r): return [r.ty, r.kit, r.at, r.L.size(), r.go, roundi(r.d / 1000)]))
	K.draft.own = true; K.draft.wings = [{ty = "jet", kit = "glide", n = 2, esc = false, own = true}]; K.add(tw.x, tw.y, T); var use := func() -> Array: return K.crew(K.draft).use.map(func(q): return q[0])
	ok("the nearest planes go", use.call().size() == 2 and use.call().all(func(u): return u in at_near), str(K.pools().map(func(r): return [r.at, r.go])))
	g.set_process(true); g.still = true; V.open(); V._turn_to(true); await frames(4); ok("the page lists planes by base", V.pool.size() == 3 and V.pool[0].at == near.n and V.pool[0].go == 2, str(V.pool.map(func(r): return [r.at, r.ty, r.go, r.L.size()]))); var tip := func(i: int, x: float) -> void: for down in [true, false]: mouse(V.list.get_global_transform() * Vector2(x, V.ROW * (i + .5)), MOUSE_BUTTON_LEFT, down)
	var fi: int = V.pool.find_custom(func(r): return r.ty == "jet" and r.at == far.n); var ei: int = V.pool.find_custom(func(r): return r.ty == "hfgt")
	tip.call(0, V.SX.less + 5); await frames(3); ok("minus: one of them stays", K.draft.wings[0].n == 1 and use.call().size() == 1 and use.call()[0] in at_near, str(use.call().size())); tip.call(0, V.SX.less + 5); await frames(3); tip.call(fi, V.SX.more + 5); await frames(3); tip.call(fi, V.SX.more + 5); await frames(3)
	ok("plus: two from the other base go", K.draft.wings[0].n == 2 and use.call().size() == 2 and use.call().all(func(u): return u in at_far) and K.crew(K.draft).make.is_empty(), str(V.pool.map(func(r): return [r.at, r.go]))); tip.call(ei, V.SX.more + 5); await frames(3)
	ok("fighters become escorts", K.draft.wings.size() == 2 and K.draft.wings[1].esc and K.draft.wings[1].n == 1, str(K.draft.wings)); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); ok("the number of bombs is counted for them", K.draft.targets[0].n > 0, V.info.text.replace("\n", " ")); V.vc = (tw + Vector2(far.x, far.z)) / 2; V.span = 400000.0; await frames(3); await snap("strike_who"); V._turn_to(false); await frames(3); await snap("strike_who_targets")
	var who: Array = use.call(); var sp: Array = bytes_to_var(var_to_bytes(K.spec(K.draft))); ok("the other PC sends it too", sp[3].size() == 3 and sp[4].size() == 2, str(sp)); var old: Dictionary = K.draft; K.draft = K._new(); K.draft.targets = old.targets; K.draft.wings = old.wings; K.cur = K.draft; K.draft.pick = old.pick; K.draft.skip = old.skip; ok("it starts", K.begin(), K.problem()); var M: Dictionary = K.runs[0]; ok("exactly those fly, none is built", M.crew.size() == 3 and who.all(func(u): return M.crew.has(u)) and K.coming(M).is_empty(), str(M.crew.size()))
	V._turn_to(true); V._show(M); await frames(4); ok("the planes of a strike on its way", V.pool == M.crew); await snap("strike_who_way"); ok("the next plan starts anew", K.draft.pick.is_empty() and K.draft.skip.is_empty()); V.close(); g.still = false; g.set_process(false)
func _strike_bridge(k: int) -> void:
	var K = g.stk; var P = g.pln; var X = g.bri; var A: Dictionary = g.cmd.starts("jet")[0]; for i in 60: g.step(.05)
	var near := func(L: Array) -> Array: L.sort_custom(func(a, b): return X.mid(a).distance_to(Vector2(A.x, A.z)) < X.mid(b).distance_to(Vector2(A.x, A.z))); return L
	var foe: Array = near.call(Map.br.filter(func(b): return X.serves(b, 1) and not X.serves(b, 0))); var own: Array = near.call(Map.br.filter(func(b): return X.serves(b, 0) and not X.serves(b, 1))); print("  %d bridges of Red, %d of Blue, %d places with two" % [foe.size(), own.size(), X.posts.filter(func(p): return p.ids.size() > 1).size()])
	var B: Dictionary = foe[0]; var C: Dictionary = foe.filter(func(b): return X.mid(b).distance_to(X.mid(B)) > 3000)[0]; var m: Vector2 = X.mid(B)
	if k > 6: # ordered as data, as from the other PC
		K.usual(); for b in X.pair(B): K.add(X.mid(b).x, X.mid(b).y, X.proxy(b, 1))
		if k > 7: K.draft.own = true; K.draft.wings = [{ty = "jet", kit = ["mix", "glide"][k - 8], n = 4, esc = false, own = false}]
		K.plan(); var S: Array = bytes_to_var(var_to_bytes(K.spec(K.draft))); await _strike_fly(S, X.pair(B)); return
	# the window of the strike plan
	g.set_process(true); g.still = true; var V = g.hud.strike; V.open(); await frames(4); V.vc = m; V.span = 9000.0; await frames(3); V.click(V._at(m) + Vector2(3, 2), 1); var n: int = X.pair(B).size(); ok("a click takes the bridge", K.draft.targets.size() == n and K.draft.targets.any(func(T): return X.of(T.e).id == B.id), str(K.draft.targets.map(K.name_)))
	V.t = 0; await frames(4); ok("the game counts for it", K.problem() == "" and K.draft.targets.all(func(T): return T.ok and T.n > 0), V.info.text.replace("\n", " ")); await snap("strike_bridge"); var at0: Vector3 = K.draft.targets[0].e.pos; g._origin(Map.ox + 5000, Map.oz); ok("it stays in its place when the origin moves", absf(K.draft.targets[0].e.pos.x - at0.x + 5000) < 1); g._origin(Map.ox - 5000, Map.oz)
	var o: Vector2 = X.mid(own[0]); ok("an area takes bridges of the enemy only", K.inside(Rect2(m - Vector2(300, 300), Vector2(600, 600))).any(func(e): return e.type == "bridge") and not K.inside(Rect2(o - Vector2(50, 50), Vector2(100, 100))).any(func(e): return e.type == "bridge")); V.vc = o; ok("a click can take one of ours, and says so", V._aimed(V._at(o))[1] != null and V._aimed(V._at(o))[2].ends_with("(yours)"), V._aimed(V._at(o))[2])
	V.span = 400000.0; ok("not on a map that does not show them", V._aimed(V._at(o))[1] == null or V._aimed(V._at(o))[1].type != "bridge"); V.close(); ok("Red has a target of its own at the same bridge", X.proxy(B, 0) != X.proxy(B, 1) and X.proxy(B, 0).team == 0 and X.proxy(B, 1).team == 1)
	# missiles: the window, the list in a saved game, a launch
	var q := Map.local(X.mid(C).x, X.mid(C).y); for i in 400: # dry ground on our side
		var y := Vector2(X.mid(C).x, X.mid(C).y) + Vector2.from_angle(i * 2.4) * (15000 + i * 200); if Map.height(y.x, y.y) > 2 and Map.river(y.x, y.y) == Map.NONE: q = Map.local(y.x, y.y); break
	var u: Ent = post("crz", 0, q); g.live.append(u); var W = g.hud.plan; g.cmd.sel = [u]; W.open(); await frames(3); W.vc = X.mid(C); W.span = 6000.0; W.click(W._at(W.vc), 1); W._refresh(); ok("the missile plan takes a bridge too", P.targets.size() == X.pair(C).size() and P.targets[0].e != null and P.targets[0].e.type == "bridge" and P.targets[0].n == P.hits(P.targets[0]), "%s, %d missiles" % [P.targets.map(P.name_), P.targets[0].n]); await frames(4); await snap("plan_bridge")
	var R = g.hud.raid; ok("drone raids do not", not R.spans); var L: Array = bytes_to_var(var_to_bytes(P.pack({}))); var T0: Array = P.targets.map(func(T): return T.e); P.unpack(L, []); ok("the list is saved with it", P.targets.map(func(T): return T.e) == T0, str(L)); W.close(); g.still = false; g.set_process(false)
	var hit: Array = X.pair(C); var c: int = P.launch(); ok("launch", c > 0, g.hud.msg_s); var a: float = await _fly(900, func(): return hit.all(func(b): return not b.up) or P.jobs.is_empty() and not g.projs.any(func(p): return p.team == 0)); ok("missiles bring it down", hit.all(func(b): return not b.up), "%.0f s, %d missiles, %s" % [a, c, hit.map(func(b): return "%d of %d" % [b.hp, X.most(b)])]); g.set_process(true)
func _strike_fly(S: Array, hit: Array) -> void:
	var K = g.stk; var X = g.bri; g.sup[0] = 9000.0; ok("an order as data starts the strike", K.order(S) and K.cur.targets.size() == hit.size(), "%s %s" % [S, K.problem()]); var M: Dictionary = K.cur; await _fly(700, func(): return M.st == "go"); var sv: Array = bytes_to_var(var_to_bytes(K.pack(func(e): return g.ents.find(e)))); var T1: Array = M.targets.map(func(T): return T.e); K.unpack(sv, func(i): return g.ents[i] if i >= 0 else null); M = K.runs[0]; ok("the same bridge after loading", M.targets.map(func(T): return T.e) == T1, str(sv[0][3]))
	var a: float = await _fly(3000, func(): return M.st == "home"); ok("planes bring it down", await _fly(1000, func(): return hit.all(func(b): return not b.up)) > 0, "%.0f s, %d dropped, %s, %s" % [a, M.sent, M.wings.map(func(w): return "%d %s %s" % [w.n, w.ty, w.kit]), hit.map(func(b): return "%d of %d" % [b.hp, X.most(b)])]); ok("the target counts as destroyed", M.targets.all(func(T): return not T.e.alive)); X.mend(hit[0]); ok("rebuilt: a target again", X.proxy(hit[0], 1).alive); g.set_process(true)
func far() -> void: # units and missiles nobody looks at are calculated every third step: the same travel times, the same hits. 0 vehicles, 1 missiles, 2 aircraft and the steps of fast forward, 3 shots
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.set_process(false); g.cmd.set_auto(0); var C := _case(); var few: bool = g.opt.v.few
	if C in [-1, 0]:
		var R := []; var seeds := []; var P: Array = g.points.filter(func(p): return p.owner == 0 and not p.isl); for i in 36: seeds.append([P[i % P.size()], P[(i * 5 + 3) % P.size()], ["tank", "apc", "hmv", "inf"][i % 4]])
		for run_ in 3: # twice the old way, to see what chance alone does, then the new way
			g.opt.v.few = run_ == 2; seed([7, 8, 8][run_]); var U := []; var T := []; var h: float = 1.0 / 30 if run_ < 2 else .1 # the longest step of fast forward
			for q in seeds:
				var a: Vector3 = g.col.open(g.ppos(q[0]) + Vector3(60, 0, 40), 4.0); a.y = Map.gh(a); var d: Vector3 = g.ppos(q[1]) - a; var to: Vector3 = g.ppos(q[0]) + d.normalized() * minf(d.length(), 1200.0 if q[2] == "inf" else 6000.0); to = g.col.open(to, 4.0); if Map.gh(to) < 1.5 or Map.wet(to): to = g.ppos(q[0]) + Vector3(500, 0, 300)
				var u: Ent = g.make_unit(q[2], 0, a, 0.0, false, 1); u.extra = false; u.hp = 1e6; u.side = 1.0; u.ord = g.tr.order_at(to.x + Map.ox, to.z + Map.oz); u.ord.keep = true; g.pick_goal(u); U.append(u); T.append(-1.0)
			g.cam.position = Vector3(0, 30000, 0); g.step(.0); var least := 9
			for i in ceili(800 / h):
				g.step(h); if i % 400 == 0: await frames(1); g.cam.position = Vector3(0, 30000, 0)
				for k in U.size(): if T[k] < 0 and U[k].ord.done >= 0: T[k] = i * h
				if not T.has(-1.0): break
			R.append(T); for u in U: u.alive = false; u.node.queue_free(); g.ents.erase(u)
			g.live = g.ents.filter(func(e): return e.alive and e.in_v == null)
		for k in seeds.size(): if absf(R[2][k] - R[1][k]) > 8 or absf(R[0][k] - R[1][k]) > 8: print("  %s from %s: %.0f s and %.0f s before, %.0f s now" % [seeds[k][2], seeds[k][0].n, R[0][k], R[1][k], R[2][k]])
		var n := 0; var sum := [0.0, 0.0]; var worst := 0.0; var D := []; print("  sums ", R.map(func(T): return int(T.reduce(func(x, y): return x + y, 0.0)))); R = [R[1], R[2]]
		for k in seeds.size():
			if R[0][k] < 0 and R[1][k] < 0: continue
			n += 1; for m in 2: sum[m] += R[m][k] if R[m][k] >= 0 else 800.0
			var d: float = absf(R[1][k] - R[0][k]) / maxf(20, R[0][k]); D.append(d); worst = maxf(worst, d)
		D.sort(); ok("travel times stay the same", n > 24 and absf(sum[1] / sum[0] - 1) < .03 and D[D.size() / 2] < .02, "%d vehicles, %.0f s on average before, %.0f s now, half within %.1f%%, the largest difference %.0f%%, arrived %d and %d" % [n, sum[0] / n, sum[1] / n, D[D.size() / 2] * 100, worst * 100, R[0].filter(func(x): return x >= 0).size(), R[1].filter(func(x): return x >= 0).size()])
	if C in [-1, 2]:
		var R := []; var P: Array = g.points.filter(func(p): return p.owner == 0 and not p.isl); var share := 0.0
		for run_ in [1, 2]: # the old way with steps of 1/30 s, then the new way with the longest steps there are
			g.opt.v.few = run_ == 2; seed([7, 8, 8][run_]); var U := []; var T := []; var h: float = 1.0 / 30 if run_ < 2 else .1
			for i in 24:
				var ty: String = ["uh60", "heli", "jet", "bomber"][i % 4]; var A: Dictionary = P[i % P.size()]; var N: Array = P.filter(func(p): return p != A); N.sort_custom(func(p, q): return g.ppos(p).distance_to(g.ppos(A)) < g.ppos(q).distance_to(g.ppos(A))); var B: Dictionary = N[0 if i % 4 < 2 else 1 + i % 3]
				var a: Vector3 = g.ppos(A) + Vector3(i * 40, 300 if i % 4 < 2 else 5000, 0); var u: Ent = g.make_unit(ty, 0, a, randf() * 6, false, 1); u.extra = true; u.hp = 1e6; u.ord = g.tr.order_at(B.x, B.z); u.ord.keep = true; g.pick_goal(u); if u.dom == "jet": u.op = {}; u.gnd = false; u.speed = u.d.spd; u.fwd = Vector3(sin(u.yaw), 0, cos(u.yaw)); u.vel = u.fwd * u.speed
				U.append([u, Vector2(B.x, B.z)]); T.append(-1.0)
			for i in ceili(900 / h):
				g.cam.position = Vector3(0, 60000, 0); g.step(h); if i % 400 == 0: await frames(1)
				if run_ == 2 and i == 160: share = U.filter(func(q): return g.far_off(q[0])).size() / 24.0
				for k in U.size():
					var u: Ent = U[k][0]; if not u.alive: continue
					if T[k] < 0 and world(u).distance_to(U[k][1]) < (300 if u.dom == "heli" else 2500): T[k] = i * h
				if not T.has(-1.0): break
			ok("nobody crashed", U.all(func(q): return q[0].alive)); R.append(T); if run_ == 1: R.append(T)
			for q in U: q[0].alive = false; q[0].node.queue_free(); g.ents.erase(q[0])
			g.live = g.ents.filter(func(e): return e.alive and e.in_v == null)
		var D := []; var sum := [0.0, 0.0, 0.0]
		for k in 24:
			print("  %s: %.0f s before, %.0f s now" % [["transport", "attack helicopter", "fighter", "bomber"][k % 4], R[1][k], R[2][k]]); if R[1][k] < 0 or R[2][k] < 0: continue
			D.append(absf(R[2][k] - R[1][k]) / maxf(20, R[1][k])); for m in 3: sum[m] += R[m][k]
		D.sort(); ok("aircraft arrive at the same time", D.size() > 15 and absf(sum[2] / sum[1] - 1) < .03 and D[D.size() / 2] < .02, "%d aircraft, %.0f s on average before, %.0f s now, half within %.1f%%, the largest difference %.0f%%" % [D.size(), sum[1] / D.size(), sum[2] / D.size(), D[D.size() / 2] * 100, D[-1] * 100]); ok("most of them were calculated less often", share > .8, "%.0f%%" % (share * 100))
		var F := func(all: float, ms: float, draw: float, k: int, most: float) -> Array: # pictures of a computer where a step takes ms and drawing the rest
			var n := k; var last := n * ms + draw; for i in 50: n = g.paces(minf(last / 1000, .05) * k, most, k, last, n, ms); last = n * ms + draw
			return [n, last, n * most >= last * k / 1000 or n == k]
		var a: Array = F.call(0, 12.4, 3.0, 4, .1); var b: Array = F.call(0, 40.0, 5.0, 4, .1); var c: Array = F.call(0, 5.5, 3.0, 4, .05); var d: Array = F.call(0, 9.0, 12.0, 4, .05); ok("4x takes one long step where it can, more where it must, one when nothing helps", a[0] == 1 and a[2] and b[0] == 1 and d[0] == 3 and c[0] == 1 and c[2], str([a, b, c, d]))
	if C in [-1, 3]: # guns and rifles fire as often, whatever the step
		var out := []; var w := _flat(); g._origin(w.x, w.y); var bad := []
		for ty in ["tank", "inf", "aa", "heli"]:
			var n := []
			for h in [1.0 / 60, .05, .1]:
				var u: Ent = post(ty, 0, Vector3(0, 0, 0)); u.cool.fill(0.0); var i: int = 0; for q in u.w.size(): if u.w[q].k == "bullet": i = q
				var c := 0; for s in int(30 / h): g.each_dt = h; for q in u.cool.size(): u.cool[q] -= h
				u.ammo.fill(999999)
				for s in roundi(30 / h):
					g.each_dt = h; u.cool[i] -= h; u.rel[i] = 0.0; if u.cool[i] <= 0 and g.fire(u, i, u.pos + Vector3(0, 5, 500), null): c += 1
				n.append(c); u.alive = false; u.node.queue_free(); g.ents.erase(u); g.projs.clear()
			out.append([ty, n]); if absf(float(n[2]) / n[0] - 1) > .15 and n[0] < 300: bad.append(ty)
		ok("the same number of shots with long steps", bad.is_empty(), str(out))
	if C in [-1, 1]:
		var R := []; var keys: Array = g.W.keys().filter(func(k): return g.W[k].k == "missile" and g.W[k].guide == "point" and g.W[k].rng > 20000 and g.W[k].burn <= 0 and not g.W[k].anti); var w := _flat(); g._origin(w.x, w.y)
		for mode in [false, true]:
			g.opt.v.few = mode; seed(11); var hit := []; var time := []; var M := []; var saved := 0; var all := 0
			for i in 60:
				var W: Dictionary = g.W[keys[i % keys.size()]]; var from: Vector3 = Map.local(w.x, w.y, 0) + Vector3(cos(i * 1.7), 0, sin(i * 1.7)) * minf(W.rng * .7, 60000.0); if not Map.in_bounds(from): from = Map.local(w.x, w.y, 0) + (from - Map.local(w.x, w.y, 0)) * -.6
				from.y = maxf(Map.ghw(from), 0) + 30; var u: Ent = g.make_unit("mlrs", 0, from, 0.0, false, 1); u.extra = true; u.w = [W]; u.cool = [0.0]; u.rel = [0.0]; u.ammo = [9]; u.lay = 1.0; u.up_t = 99; var to: Vector3 = Map.local(w.x, w.y, Map.height(w.x, w.y)); var n0: int = g.projs.size()
				var p: Dictionary = g._proj(W, u, 0, from + Vector3(0, 20, 0), ((to - from).normalized() + Vector3(0, .5, 0)).normalized() * maxf(60, W.get("v0", 60.0)), "missile", 900.0); p.tpt = to; p.mx = W.spd; p.spd = p.vel.length(); p.loft = W.loft; u.alive = false; u.node.queue_free(); g.ents.erase(u); M.append(p); hit.append(1e9); time.append(-1.0)
			var t := 0.0
			while time.has(-1.0) and t < 700:
				g.cam.position = Vector3(0, 200000, 0); for p in M: if not p.dead and not p.gone: all += 1; saved += int(mode and g.far_shot(p))
				g.step(1.0 / 30); t += 1.0 / 30; if int(t * 30) % 300 == 0: await frames(1)
				for i in M.size():
					if time[i] >= 0: continue
					if M[i].dead or M[i].gone or not g.projs.has(M[i]): time[i] = t; hit[i] = M[i].pos.distance_to(Map.local(w.x, w.y, Map.height(w.x, w.y)))
			R.append([hit, time, saved, all])
		for i in 60: if absf(R[0][1][i] - R[1][1][i]) > 5 or i < 8: print("  %s: %.0f s, %.0f m before, %.0f s, %.0f m now" % [g.W[keys[i % keys.size()]].n, R[0][1][i], R[0][0][i], R[1][1][i], R[1][0][i]])
		var near := func(L: Array) -> int: return L.filter(func(x): return x < 15).size()
		var tm := func(L: Array) -> float: return L.reduce(func(a, b): return a + b, 0.0) / L.size()
		ok("missiles hit as before", near.call(R[1][0]) == 60 and near.call(R[0][0]) == 60, "%d of 60 within 15 m before, %d now" % [near.call(R[0][0]), near.call(R[1][0])]); ok("they need as long", absf(tm.call(R[1][1]) / tm.call(R[0][1]) - 1) < .03, "%.1f s and %.1f s" % [tm.call(R[0][1]), tm.call(R[1][1])]); ok("most of the way is calculated less often", R[1][2] > R[1][3] * .3, "%d%% of the steps" % (100 * R[1][2] / maxi(1, R[1][3])))
	g.opt.v.few = few; g.set_process(true)
func fresh() -> void: # a new unit waits for an order first; empty drone trucks load at the nearest depot and go back to where they were sent
	g.S.prog = true; g.S.size = 40; g.S.start = 1; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.S.size = 40; g.cmd.set_auto(1); g.set_process(false); g.cmd.reinf = false; g.opt.v.rest = 120
	for t in ["tank1", "jet1", "heli1"]: if g.tech.TREE.has(t): g.tech.give(0, t)
	var F: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.isl)[0]; g._origin(F.x, F.z); g.sup[0] = 500.0; var at_ := {n = F.n, kind = "flag", x = F.x, z = F.z}; var L := []
	for ty in ["tank", "hmv", "inf"]: var u: Ent = g.yard.out(0, {ty = ty, f = "us", gen = 1, kit = "mix", eye = false, n = F.n, kind = "flag", x = F.x, z = F.z, hold = false, left = 0.0, paid = 0}); if u != null: L.append(u)
	ok("new units appear at the flag", L.size() == 3, "%d" % L.size()); g.step(.05); var p0 := L.map(func(u): return u.pos); await sim(100); ok("they stay there", range(L.size()).all(func(i): return L[i].pos.distance_to(p0[i]) < 40), str(range(L.size()).map(func(i): return int(L[i].pos.distance_to(p0[i]))))); ok("the list says so", "New, waits" in g.cmd.doing(L[0])[0], g.cmd.doing(L[0])[0])
	g.cmd.sel = [L[0]]; L[0].ord = g.tr.order_at(F.x + 900, F.z); L[0].ord.stay = true; g.pick_goal(L[0]); await sim(10); ok("an order counts at once", L[0].pos.distance_to(p0[0]) > 20, "%.0f m" % L[0].pos.distance_to(p0[0])); var D: Dictionary = g.save.pack(); ok("saved", D.ents.any(func(q): return q is Dictionary and q.has("rest")))
	await sim(40); ok("after that it decides for itself", L[1].rest == 0 and not L[1].goal_p.is_empty(), g.cmd.doing(L[1])[0]); g.opt.v.rest = 0; var v: Ent = g.yard.out(0, {ty = "hmv", f = "us", gen = 1, kit = "mix", eye = false, n = F.n, kind = "flag", x = F.x, z = F.z, hold = false, left = 0.0, paid = 0}); ok("the setting turns it off", v != null and v.rest == 0); g.opt.v.rest = 120
	# drone truck
	quiet(); g.S.size = 40; for id in ["dep1", "kam1"]: g.tech.give(0, id)
	var S: Dictionary = g.fort.post(0, F); g.fort.posts[0][F.n] = S; var q: Vector2 = g.fort.spot(0, "dep", S); var dep: Ent = g.fort.put("dep", 0, q.x, q.y, 0.0, "us", S); g.step(.1)
	for keep in [false, true]:
		var a: Vector3 = g.col.open(dep.pos + Vector3(700, 0, 500), 5.0); a.y = Map.gh(a); var u: Ent = g.make_unit("kam", 0, a, 0.0, false, 1, "us"); u.extra = false; u.ord = g.tr.order_at(a.x + Map.ox, a.z + Map.oz); u.ord.stay = true; u.ord.keep = keep; u.ord.done = g.match_t; u.goal = a; u.ammo[0] = 0; g.live.append(u); g.step(.05); g.step(.05); var say: String = g.cmd.doing(u)[0]
		ok("an empty truck%s says where it goes" % (" on hold" if keep else ""), u.rtb and F.n in say and "then back" in say, say); var t := await upto(400, func(): return u.ammo[0] > 0); ok("it loads at the depot of the flag", t > 60 and u.pos.distance_to(dep.pos) < 270, "%.0f s, %.0f m from the depot" % [t, u.pos.distance_to(dep.pos)])
		t = await upto(400, func(): return not u.ord.is_empty() and u.ord.done >= 0); ok("and goes back to its place", t >= 0 and u.pos.distance_to(a) < 90 and u.ord.keep == keep and u.ord.stay, "%.0f s, %.0f m from it" % [t, u.pos.distance_to(a)]); u.alive = false
	var m: Ent = g.make_unit("mlrs", 0, dep.pos + Vector3(9000, 0, 0), 0.0, false, 1, "us"); m.extra = true; m.ord = g.tr.order_at(m.pos.x + Map.ox, m.pos.z + Map.oz); m.ord.keep = true; m.goal = m.pos; m.ammo[0] = 0; m.rel[0] = m.w[0].rel; g.live.append(m); var tm := await upto(300, func(): return m.ammo[0] > 0); ok("a rocket launcher loads where it stands", tm > 0 and m.ammo[0] == int(m.w[0].mag), "%.0f s" % tm)
	g.set_process(true)
func stutter_load(slot: String) -> void: # and what is in it
	ok("the save opens", g.save.load_game(slot), slot); g.hud.menu.hide(); g.hud.spawn_box.hide(); await frames(30); var N := {}
	for u in g.live: if u.unit and u.team == 0: N[u.type] = N.get(u.type, 0) + 1
	print("SIM save: mode %s, role %s, side %s, %s against %s, size %d, progression %s, state %s, minute %.0f, tickets %s, units %d and %d, buildings %d, speed %d, flags %d of %d" % [g.S.mode, g.S.role, g.S.side, g.S.fb, g.S.fr, g.S.size, g.S.prog, g.state, g.match_t / 60, g.tickets, g.tr.team_count(0), g.tr.team_count(1), g.live.filter(func(e): return not e.unit).size(), g.cmd.speed, g.points.filter(func(p): return p.owner == 0).size(), g.points.size()])
	print("SIM own units: ", N); print("SIM view: ", g.cmd.place(g.cmd.x, g.cmd.z), ", distance %.0f, pitch %.2f" % [g.cmd.d, g.cmd.pitch], ", player ", g.player.d.n if g.player != null else "none")
	for q in g.evt.pack().slice(-12) if g.evt.has_method("pack") else []: print("SIM log ", str(q).left(160))
	for u in g.live: if u.unit and u.team == 0: print("SIM   %s, %s, %.0f km/h, %s" % [u.d.n, g.cmd.place(u.pos.x + Map.ox, u.pos.z + Map.oz), g.hud.kmh(u), g.cmd.doing(u)[0]])
func stutter() -> void: # single late pictures while the camera travels, and what ran in them (alone). --case=0 behind a driving tank, 1 a low helicopter, 2 the free camera close to the ground. --secs=, --size=, --grass=, --sync=0, --fps=, --plain: the game runs by itself, only the pictures are timed
	var A := {secs = 25, grass = 1, sync = 1, fps = 200}; var plain := "--plain" in OS.get_cmdline_user_args(); var C := maxi(0, _case())
	for q in OS.get_cmdline_user_args(): for k in A: if q.begins_with("--%s=" % k): A[k] = int(q.get_slice("=", 1))
	g.opt.v.merge({full = true, aa = 1, shadow = 3, detail = 100, view = 100, trees = 3200, fx = true, grass = A.grass, vsync = A.sync == 1, fps = A.fps}, true); g.opt.apply(); g.hud.menu.hide()
	var slot := ""; for q in OS.get_cmdline_user_args(): if q.begins_with("--load="): slot = q.substr(7) # a saved game, only read
	if slot != "":
		await stutter_load(slot); seed(5); if "--size=" in " ".join(OS.get_cmdline_user_args()): g.S.size = big # another army size from here on
		var more := 0; for q in OS.get_cmdline_user_args(): if q.begins_with("--ahead="): more = int(q.substr(8)) # minutes the battle goes on before that
		for i in more * 600: g.step(.1); if i % 40 == 0: await frames(1)
		if more > 0: print("SIM now minute %.0f, units %d and %d" % [g.match_t / 60, g.tr.team_count(0), g.tr.team_count(1)])
	else:
		g.S.prog = false; g.S.size = big; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; seed(5); g.start(); await frames(30); g.cmd.set_auto(2)
		for i in 600: g.step(.1); if i % 20 == 0: await frames(1)
	var flag := func(n: String) -> Dictionary: return (g.points + g.sites[0] + g.sites[1]).filter(func(p): return p.n == n)[0]
	var f: Dictionary = flag.call("Aranyaprathet"); var to: Dictionary = flag.call("Sa Kaeo"); var u: Ent = null
	var p0 := Map.local(f.x, f.z, 0.0)
	if slot != "" and C == 0: # one of the player's own vehicles on its way, the fastest
		for e in g.live: if e.unit and e.team == 0 and e.dom == "ground" and (u == null or e.speed > u.speed): u = e
		g.cmd.sel = [u]; g.cmd.follow()
	elif C < 2:
		u = g.make_unit("tank" if C == 0 else "heli", 0, p0 + Vector3(0, 0, 60), 0.0); u.extra = true; u.hp = 1e7; u.ord = g.tr.order_at(to.x, to.z); u.ord.keep = true; g.live.append(u); g.pick_goal(u); g.cmd.sel = [u]
		if C == 0: g.cmd.follow()
		else: u.pos.y = Map.ghw(u.pos) + 25; g.cmd.follow()
	else: g.cmd.look(f.x, f.z, 45); g.cmd.pitch = -.25
	for i in 200: await frames(1)
	var W = g.world; var vr := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vr, true); var rows := []; var last := Time.get_ticks_usec(); var t0 := last; var lap := {}; var y := []; var x0 := Vector2(g.cmd.x, g.cmd.z)
	if not plain: g.set_process(false); g.cmd.set_process(false); g.hud.set_process(false)
	await frames(2); last = Time.get_ticks_usec(); t0 = last
	while Time.get_ticks_usec() - t0 < A.secs * 1000000:
		await get_tree().process_frame; var now := Time.get_ticks_usec(); lap.all = (now - last) / 1000.0; lap.gpu = RenderingServer.viewport_get_measured_render_time_gpu(vr); lap.draw = RenderingServer.viewport_get_measured_render_time_cpu(vr) + RenderingServer.get_frame_setup_time_cpu(); rows.append(lap); lap = {}; last = now
		var dt := minf(get_process_delta_time(), .05); lap.dt = dt * 1000
		if C == 2: g.cmd.x -= 60 * dt; g.cmd.z -= 8 * dt
		var o: Ent = g.cmd.fol; y.append([g.cam.position.y, now, dt, g.cam.position.x + Map.ox, g.cam.position.z + Map.oz, g.cam_dir.x, g.cam_dir.y, g.cam_dir.z] + ([o.pos.x + Map.ox, o.pos.y, o.pos.z + Map.oz, o.yaw, o.speed, o.up.x, o.up.y, o.up.z] if o != null else [])); if plain: continue
		var T := [Time.get_ticks_usec()]; var m := func(k: String) -> void: var n := Time.get_ticks_usec(); lap[k] = (n - T[0]) / 1000.0; T[0] = n
		g._run(dt); m.call("rules"); g.fx.run = 1.0; g.ops.show(dt); g.update_camera(dt); var c: Vector3 = g.cam.position + Vector3(Map.ox, 0, Map.oz); var alt: float = g.cam.position.y - Map.ghw(g.cam.position); var far_: float = clampf(22000 + alt * 22, 22000, 90000); m.call("camera")
		W.position = Vector3(-Map.ox, 0, -Map.oz); if c.distance_to(W.last) > 25: W.last = c; W._lod(c, far_)
		m.call("lod"); W._roads(c); m.call("roads"); W._stream(W.rivers, c, W.RIVER_T, far_ * .8, W._river_tile, 1); m.call("rivers"); W._deco(c); m.call("trees"); W.temple.update(c); m.call("temple"); W.grass.update(c, dt); m.call("grass")
		g.hud.queue_redraw(); g.cmd._process(dt); m.call("cmd"); g.hud._process(dt); m.call("hud")
	rows = rows.slice(3); var s := rows.map(func(q): return q.all); s.sort(); var med: float = s[s.size() / 2]; var K := ["rules", "camera", "lod", "roads", "rivers", "trees", "temple", "grass", "cmd", "hud", "draw", "gpu"]
	print("SIM C++ %s, army size %d" % ["on" if Map.cpp and g.nat != null else "OFF", g.S.size]); print("SIM case %d grass %d sync %d limit %d%s: %d pictures, median %.2f ms, 99%% %.2f, 99.9%% %.2f, worst %.2f, travelled %.0f m" % [C, A.grass, A.sync, A.fps, " plain" if plain else "", rows.size(), med, s[int(s.size() * .99)], s[int(s.size() * .999)], s[-1], x0.distance_to(Vector2(g.cmd.x, g.cmd.z))])
	var bins := [0, 0, 0, 0, 0, 0, 0]; for v in s: bins[0 if v < 4 else 1 if v < 6 else 2 if v < 9 else 3 if v < 11 else 4 if v < 16 else 5 if v < 30 else 6] += 1
	print("SIM   pictures by ms  <4: %d  4-6: %d  6-9: %d  9-11: %d  11-16: %d  16-30: %d  >30: %d" % bins)
	var slow := rows.filter(func(q): return q.all > maxf(med * 1.5, 7.5)); print("SIM   late: %d, %.1f a second" % [slow.size(), slow.size() / float(A.secs)])
	if not plain:
		for k in K: var v := rows.filter(func(q): return q.has(k)).map(func(q): return q[k]); v.sort(); if v.is_empty(): continue
		else: print("SIM   %-7s median %.2f  99%% %.2f  worst %.2f  over 1.5 ms: %d" % [k, v[v.size() / 2], v[int(v.size() * .99)], v[-1], v.filter(func(z): return z > 1.5).size()])
		var why := {}
		for q in slow: var b := "?"; var bv := 1.0
		slow.sort_custom(func(a, b): return a.all > b.all)
		for q in slow.slice(0, 14): print("SIM   %.1f ms: " % q.all, "  ".join(K.filter(func(k): return q.get(k, 0.0) > .6).map(func(k): return "%s %.1f" % [k, q[k]])))
	var bump := 0.0; for i in range(2, y.size()): bump = maxf(bump, absf(y[i][0] - 2 * y[i - 1][0] + y[i - 2][0]))
	for q in OS.get_cmdline_user_args(): if q.begins_with("--csv="): var o := FileAccess.open(q.substr(6), FileAccess.WRITE); for L in y: o.store_line(",".join(L.map(func(v): return "%.6f" % v))) # height, time, step, place and direction of the camera, place, heading, speed and tilt of the unit
	print("SIM   camera height: largest jerk between two pictures %.3f m" % bump); ok("stutter", true)
func lateperf() -> void: # frame times in a large battle, 5 minutes in: --size= units per side, --every = the old way
	g.opt.v.merge({aa = 2, shadow = 4, detail = 160, view = 130, grass = 3, vsync = false, fps = 0}, true); g.opt.apply(); g.hud.menu.hide(); g.S.prog = false; g.S.size = big; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; seed(5); g.start(); await frames(30); g.cmd.set_auto(2)
	for i in 3000: g.step(.1); if i % 20 == 0: await frames(1)
	for sp in [1, 2, 4, -4]: # -4: four steps for every picture, as it was up to 0.34
		g.long = {cmd = .1, play = .05} if sp > 0 else {}; g.ran = [1, 0.0, 0]
		g.cmd.speed = absi(sp); await frames(20); var f := []; var s := 0; var quiet_ := 0; var by := {}; var m0: float = g.match_t
		for i in 240:
			var a := Time.get_ticks_usec(); if sp < 0: for j in 3: g.step(.05)
			await frames(1); f.append((Time.get_ticks_usec() - a) / 1000.0); if sp > 1: var N: Array = by.get(g.ran[0], [0, 0.0]); N[0] += 1; N[1] += f[-1]; by[g.ran[0]] = N
		if sp > 1: print("SIM   steps in a picture: ", ", ".join(by.keys().map(func(n): return "%d in %d pictures of %.1f ms" % [n, by[n][0], by[n][1] / by[n][0]])), ", one step %.1f ms, really %.1fx" % [g.ran[1], (g.match_t - m0) * 1000.0 / f.reduce(func(x, y): return x + y, 0.0)])
		for u in g.live: s += int(u.unit or u.aux); quiet_ += int(g.far_off(u))
		f.sort(); print("SIM %d per side, %dx: %.1f ms, %d fps, 1 of 100 frames over %.0f ms, %d alive, %d of them far off, %d projectiles, %d far" % [big, sp, f[120], 1000 / f[120], f[237], g.live.size(), quiet_, g.projs.size(), g.projs.filter(func(p): return g.far_shot(p)).size()])
	ok("large battle", true)
func yards() -> void: # vehicles find their way out of the harbours to the nearest airbase, as when they board a plane there
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.set_process(false); g.cmd.set_auto(0); var out := []
	for t in 2: for s in g.sites[t]: for p in s.structs:
		if p.type != "port": continue
		g._origin(p.pos.x + Map.ox, p.pos.z + Map.oz); var b: Ent = null; var bd := 1e18; var U := []; var T := {}; var S := {}
		for q in g.sites[t]: for e in q.structs: if e.type == "air" and e.pos.distance_to(p.pos) < bd: bd = e.pos.distance_to(p.pos); b = e
		for i in 40:
			var a := i * 2.4; var at: Vector3 = p.pos + Vector3(-12 + cos(a) * (30.0 + i * 8), 0, sin(a) * (30.0 + i * 8)).rotated(Vector3.UP, p.yaw)
			if Map.gh(at) < 1 or Map.wet(at) or not g.col.room(at, 4.0): continue
			at.y = Map.gh(at); var u: Ent = g.make_unit(["tank", "apc", "hmv"][i % 3], t, at, randf() * TAU, false, 1); u.extra = true; u.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); g.pick_goal(u); U.append([u, at]); S[u] = [0.0, u.pos]
		var let0: int = g.col.stats.let
		for i in 6000:
			g.step(.05); if i % 200 == 0: await frames(1)
			for q in U:
				var u: Ent = q[0]; if T.has(u): continue
				if u.pos.distance_to(p.pos) > 700: T[u] = i * .05
				elif i % 40 == 0: if u.pos.distance_to(S[u][1]) < 3: S[u][0] += 2.0
				if i % 40 == 0: S[u][1] = u.pos
			if T.size() == U.size(): break
		for q in U:
			var u: Ent = q[0]; if T.has(u) and S[u][0] < 12: continue
			var l: Vector3 = (u.pos - p.pos).rotated(Vector3.UP, -p.yaw); var f: Vector3 = (q[1] - p.pos).rotated(Vector3.UP, -p.yaw); print("  %s %s from %.0f, %.0f: %s, stood %.0f s, now %.0f, %.0f, goal %.0f m" % [s.n, u.type, f.x, f.z, "%.0f s" % T[u] if T.has(u) else "NOT OUT", S[u][0], l.x, l.z, u.pos.distance_to(u.goal)])
		var L: Array = T.values(); L.sort(); var stood := 0.0; for u in S: stood = maxf(stood, S[u][0])
		ok("%s: vehicles leave the harbour" % s.n, T.size() == U.size() and stood < 20, "%d of %d, half after %.0f s, the last after %.0f s, stood still for up to %.0f s, %d pushed through a wall, airbase %.0f km" % [T.size(), U.size(), L[L.size() / 2] if not L.is_empty() else 0.0, L[-1] if not L.is_empty() else 0.0, stood, g.col.stats.let - let0, bd / 1000])
		await snap("yard_" + s.n)
		for q in U: q[0].alive = false; q[0].node.queue_free(); g.ents.erase(q[0])
	await _to_planes(); g.set_process(true)
func _to_planes() -> void: # from every side of an airbase to a plane that loads
	var only := _case(); var nr := -1
	for t in 2: for s in g.sites[t]: for p in s.structs:
		if p.type != "air": continue
		nr += 1; if only >= 0 and nr % 3 != only: continue
		g._origin(p.pos.x + Map.ox, p.pos.z + Map.oz); var v := hangar("cargo", p, "us"); g.live.append(v); var U := []; var T := {}; var S := {}
		for i in 48:
			var a := i * 2.4; var at: Vector3 = p.pos + Vector3(cos(a) * (60.0 + i * 16), 0, 40 + absf(sin(a)) * (40.0 + i * 9) if i % 4 else sin(a) * 1500.0).rotated(Vector3.UP, p.yaw)
			if Map.gh(at) < 1 or Map.wet(at) or not g.col.room(at, 4.0): continue
			at.y = Map.gh(at); var u: Ent = g.make_unit(["tank", "apc", "hmv"][i % 3], t, at, randf() * TAU, false, 1); u.extra = true; u.ride = v; g.haul._to_plane(u); u.ride = null; u.ord.keep = true; U.append([u, at]); S[u] = [0.0, u.pos]
		var let0: int = g.col.stats.let; var pv: Vector3 = g.rep.local(p, v.pos)
		for i in 6000:
			v.job = {}; v.ord = {}; g.step(.05); if i % 200 == 0: await frames(1)
			for q in U:
				var u: Ent = q[0]; if T.has(u): continue
				if g.rep.local(p, u.pos).distance_to(pv) < g.haul.NEAR - 5: # where the plane stood
					T[u] = i * .05; u.goal = u.pos; u.ord = g.tr._here(u); u.pos.y -= 300; u.alive = false
				elif i % 40 == 0:
					if u.pos.distance_to(S[u][1]) < 3: S[u][0] += 2.0
					if i % 1000 == 0: S[u].append(g.rep.local(p, u.pos).snapped(Vector3.ONE))
					S[u][1] = u.pos
			if T.size() == U.size(): break
		var slow := []
		for q in U:
			var u: Ent = q[0]; var f: Vector3 = g.rep.local(p, q[1]); var way := Vector2(f.x - pv.x, f.z - pv.z).length(); var need: float = way / (u.d.spd * .8) + 20; slow.append((T.get(u, 999.0)) / need)
			if T.has(u) and S[u][0] < 12 and T[u] < need * 2: continue
			print("  %s %s from %.0f, %.0f, plane at %.0f, %.0f: %s for %.0f m, stood %.0f s, by way of %s" % [s.n, u.type, f.x, f.z, pv.x, pv.z, "%.0f s" % T[u] if T.has(u) else "NEVER THERE", way, S[u][0], S[u].slice(2).map(func(q): return Vector2(q.x, q.z))])
		var stood := 0.0; for u in S: stood = maxf(stood, S[u][0])
		slow.sort(); ok("%s: vehicles find the plane" % s.n, T.size() == U.size() and stood < 20, "%d of %d, stood still for up to %.0f s, %d pushed through a wall, slowest %.1f times the direct way" % [T.size(), U.size(), stood, g.col.stats.let - let0, slow[-1]])
		await snap("plane_" + s.n); g.live = g.live.filter(func(e): return e.unit == false)
		for q in U + [[v]]: q[0].alive = false; if is_instance_valid(q[0].node): q[0].node.queue_free(); g.ents.erase(q[0])
func bases() -> void: # airbases, naval bases and the ground under every building: --fac=us,cn (Blue, Red) --base=part of the name --views=part of the view
	var want := ""; var see := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fac=") and "," in a: g.S.fb = a.substr(6).split(",")[0]; g.S.fr = a.substr(6).split(",")[1]
		if a.begins_with("--base="): want = a.substr(7)
		if a.begins_with("--views="): see = a.substr(8)
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage(); var bad := []; var n := 0
	var lvl := func(e: Ent, x: float, z: float) -> float: var q: Vector3 = e.pos + Vector3(x, 0, z).rotated(Vector3.UP, e.yaw); return Map.height(q.x + Map.ox, q.z + Map.oz) # ground at a point given in the model's own coordinates
	for t in 2: for s in g.sites[t]: for e in s.structs:
		n += 1; var P := [[0.0, 0.0]]; var y0: float = Map.height(e.pos.x + Map.ox, e.pos.z + Map.oz)
		if e.type == "air": for x in range(-1440, 1441, 20): for z in [-430, -400, -370, -225, -120, 0, 120, 250]: P.append([float(x), float(z)])
		elif e.type == "port": for x in range(-400, 401, 20): for z in range(-320, 11, 30): P.append([float(x), float(z)])
		else: P.append_array([[-e.r * .7, -e.r * .7], [e.r * .7, e.r * .7], [e.r * .7, -e.r * .7], [-e.r * .7, e.r * .7]])
		var worst := 0.0
		for p in P: worst = maxf(worst, absf(lvl.call(e, p[0], p[1]) - y0))
		if worst > .1: bad.append("%s %s %.1f m" % [s.n, e.type, worst])
	for spot in [["at a flag", g.points[3]], ["elsewhere", {x = 12345.0, z = -23456.0}], ["on an airbase", {x = -174699.0, z = 51738.0}], ["in a port", {x = -143600.0, z = 98100.0}]]:
		var t0 := Time.get_ticks_usec(); for i in 100000: Map.height(spot[1].x + i % 50, spot[1].z)
		print("height() %s: %.2f us" % [spot[0], (Time.get_ticks_usec() - t0) / 100000.0])
	ok("bases stand on level ground", bad.is_empty() and n > 30, "%d buildings, uneven: %s" % [n, ", ".join(bad)])
	for t in 2: for s in g.sites[t]:
		var e: Ent = null
		for q in s.structs: if q.type == "air" or q.type == "port": e = q
		if e == null: continue
		var port := e.type == "port"; var off := []; var w := Vector3(e.pos.x + Map.ox, e.pos.y, e.pos.z + Map.oz); g._origin(w.x, w.z)
		for q in s.structs: # nothing on the runway, the taxiway, the apron or in the water
			var m: Vector3 = (q.pos - e.pos).rotated(Vector3.UP, -e.yaw)
			if (not port and m.z < -10 + q.r and q != e) or (port and m.z > 5) or Map.gh(q.pos) < 2: off.append("%s %v" % [q.type, m.round()])
		ok(s.n + ": buildings and defences in their places", off.is_empty(), str(off))
		if port:
			var sh := 99.0
			for x in range(-240, 321, 20): sh = minf(sh, -lvl.call(e, x, 66)); # along the quay
			for z in range(66, 301, 15): for x in [-190, -150, 150, 190]: sh = minf(sh, -lvl.call(e, x, z)) # beside the piers
			ok(s.n + ": deep water at the quay", sh > 8, "%.1f m" % sh); ok(s.n + ": ships appear at sea", e.ship_pt != Vector3.INF and Map.gh(e.ship_pt) < -9 and Map.in_bounds(e.ship_pt), "%.0f m out, %.1f m deep" % [e.ship_pt.distance_to(e.pos), -Map.gh(e.ship_pt)])
			var out: Vector3 = e.ship_pt; var clear := 0.0 # and can sail away from there
			while clear < 12000 and Map.gh(out) < -5: out += Vector3(sin(e.yaw), 0, cos(e.yaw)) * 100; clear += 100
			ok(s.n + ": open sea ahead", clear > 6000, "%.0f m" % clear)
		var tm: TriangleMesh = e.m.root.mesh.generate_triangle_mesh(); var hit := {}; var wet := 0; var c := 0
		for ty in ["tank", "inf", "heli"]: for i in 200: # units appear on free ground: look for the model above them
			var r: Array = g.spawn_pos(ty, t, {kind = "site", x = s.x, z = s.z, site = s}); var m: Vector3 = (r[0] - e.pos).rotated(Vector3.UP, -e.yaw); c += 1
			if Map.gh(r[0]) < 1: wet += 1
			var h := tm.intersect_ray(Vector3(m.x, 60, m.z), Vector3.DOWN)
			if not h.is_empty() and h.position.y > 1.0: hit[ty] = hit.get(ty, 0) + 1
			for q in s.structs: if q != e and Vector2(q.pos.x - r[0].x, q.pos.z - r[0].z).length() < q.r: hit[q.type] = hit.get(q.type, 0) + 1
		var nh := 0
		for k in hit: nh += hit[k]
		ok(s.n + ": units appear on free, dry ground", wet == 0 and nh <= c * .04, "%d places, under or in something: %s" % [c, hit])
	var AIR := [["whole", Vector3(-900, 520, 900), Vector3(0, 0, -150), 50.0], ["runway", Vector3(-1420, 9, -396), Vector3(-900, 0, -399), 50.0], ["apron", Vector3(-150, 45, -270), Vector3(30, 5, 0), 60.0], ["ground", Vector3(-70, 4, -95), Vector3(10, 8, 0), 60.0], ["support", Vector3(330, 110, 330), Vector3(0, 0, 80), 55.0], ["shelters", Vector3(520, 90, -330), Vector3(860, 0, -110), 55.0], ["west", Vector3(-1250, 90, 330), Vector3(-900, 0, 0), 55.0], ["high", Vector3(200, 2400, 900), Vector3(0, 0, -101), 60.0], ["far", Vector3(2600, 900, 5200), Vector3(0, 0, -100), 20.0], ["veryfar", Vector3(9000, 2500, -14000), Vector3(0, 0, -100), 8.0]]
	var PORT := [["whole", Vector3(-600, 330, 800), Vector3(0, 0, 80), 50.0], ["quay", Vector3(60, 14, 330), Vector3(-30, 6, 40), 60.0], ["pier", Vector3(-250, 25, 330), Vector3(-80, 0, 60), 60.0], ["dock", Vector3(360, 45, 330), Vector3(230, 0, 90), 60.0], ["wall", Vector3(-90, 3, 75), Vector3(60, 0, 58), 60.0], ["shore", Vector3(-640, 45, 190), Vector3(-330, 0, 0), 60.0], ["shore2", Vector3(620, 45, 230), Vector3(380, 0, 20), 60.0], ["land", Vector3(-420, 170, -450), Vector3(0, 0, -60), 55.0], ["mouth", Vector3(0, 20, 620), Vector3(-10, 5, 0), 60.0], ["ground", Vector3(-60, 4, 25), Vector3(20, 9, 30), 60.0], ["high", Vector3(0, 1700, 300), Vector3(0, 0, 150), 60.0], ["far", Vector3(2600, 700, 4600), Vector3(0, 0, 50), 14.0], ["veryfar", Vector3(6000, 1800, 13000), Vector3(0, 0, 50), 5.0]]
	for t in 2: for s in g.sites[t]: for e in s.structs:
		if (e.type != "air" and e.type != "port") or (want != "" and not want in s.n) or shots == "": continue
		var w := Vector3(e.pos.x + Map.ox, e.pos.y, e.pos.z + Map.oz); g._origin(w.x, w.z); var o: Vector3 = Map.local(w.x, w.z, w.y)
		for v in AIR if e.type == "air" else PORT:
			if see != "" and not see in v[0]: continue
			g.cam.fov = v[3]; g.cam.position = o + v[1].rotated(Vector3.UP, e.yaw); g.cam.look_at(o + v[2].rotated(Vector3.UP, e.yaw)); await ground(); await snap("base_%s_%s_%s" % [e.fac, s.n.replace(" ", ""), v[0]])
func gallery() -> void: # every model of one country in the game's own light: --fac= --unit=part of the name, --sides: in the air, from five sides
	var f := "us"; var want := ""; var away := 1.0; var n := 0; var bad := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fac="): f = a.substr(6)
		if a.begins_with("--unit="): want = a.substr(7)
		if a.begins_with("--away="): away = float(a.substr(7)) # look from further away through a longer lens
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage()
	var P: Dictionary = g.points.filter(func(q): return q.n == "Khlong Hat")[0]; g._origin(P.x + 70, P.z + 120); g.cam.position = Vector3(0, Map.gh(Vector3.ZERO) + 8, 0); await ground()
	var F: Dictionary = g.FAC[f]; var L: Array = Models.src[f].keys()
	for ty in L:
		if want != "" and not want in ty: continue
		if not Models.det[f].has(ty): bad.append(ty)
		var m: Dictionary = Models.build(f, ty, n % 2); g.add_child(m.root); n += 1; var b := AABB(); var first := true
		for q in m.root.find_children("*", "MeshInstance3D", true, false):
			var c: AABB = q.global_transform * q.get_aabb(); b = c if first else b.merge(c); first = false
		if m.has("pivot") and "--raised" in OS.get_cmdline_user_args(): m.pivot.rotation.x = -float(m.maxE)
		if m.has("turret") and "--raised" in OS.get_cmdline_user_args(): m.turret.rotation.y = 1.0
		var r: float = minf(b.size.length() / 2, 45); m.root.position = Vector3(0, Map.gh(Vector3.ZERO) + (r if b.position.y < -.3 and not F.sdef.has(ty) else 0.0), 0)
		var at: Vector3 = m.root.position + (Vector3(0, 6, 0) if F.sdef.has(ty) and r > 30 else b.get_center()); g.cam.fov = 40 / away; g.cam.position = at + Vector3(.62, .32, .95).normalized() * r * 2.9 * away; g.cam.position.y = maxf(g.cam.position.y, Map.gh(g.cam.position) + .4); g.cam.look_at(at); await frames(8); await snap("gal_%s_%s" % [f, ty])
		if "--sides" in OS.get_cmdline_user_args():
			m.root.position.y += 400; at.y += 400; if m.get("gear") is Node3D: m.gear.hide()
			for q in [["front", .55, .22, .95], ["side", 1, .06, 0], ["back", -.75, .4, -.95], ["top", .02, 1, .12], ["nose", .12, .16, 1], ["below", .5, -.7, .6]]: g.cam.fov = 30; g.cam.position = at + Vector3(q[1], q[2], q[3]).normalized() * r * 2.5; g.cam.look_at(at); await frames(5); await snap("side_%s_%s_%s" % [f, ty, q[0]])
		m.root.queue_free(); await frames(1)
	ok("every model is detailed", bad.is_empty(), "%d models, simple: %s" % [n, ", ".join(bad)])
func modelperf() -> void: # frame time with many tanks close to the camera, simple against detailed: --size= tanks
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	var P: Dictionary = g.points.filter(func(q): return q.n == "Khlong Hat")[0]; g._origin(P.x + 70, P.z + 120); g.cam.position = Vector3(0, Map.gh(Vector3.ZERO) + 14, -30); g.cam.look_at(Vector3(0, Map.gh(Vector3.ZERO), 60)); await ground(); var res := []
	for round in 2: for mode in ["none", "simple", "detailed"]:
		Models.simple = mode == "simple"; var L := []
		if mode != "none": for i in big: var m: Dictionary = Models.build("us", "tank", i % 2); g.add_child(m.root); var p := Vector3((i % 12) * 9.0 - 50, 0, int(i / 12.0) * 13.0); p.y = Map.gh(p); m.root.position = p; L.append(m.root)
		await frames(40); var f := []
		for i in 250: var a := Time.get_ticks_usec(); await frames(1); f.append((Time.get_ticks_usec() - a) / 1000.0)
		f.sort(); print("SIM %d tanks %-9s median %.2f ms, %d thousand triangles, %d draw calls" % [L.size(), mode, f[125], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); await snap("modelperf_" + mode)
		for r in L: r.queue_free()
	Models.simple = false
func planeperf() -> void: # frame time with 40 planes close to the camera, and pictures of them on the ground and in the air
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); quiet(); stage(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	var P: Dictionary = g.points.filter(func(q): return q.n == "Khlong Hat")[0]; g._origin(P.x + 70, P.z + 120); var y := Map.gh(Vector3.ZERO) + 60; g.cam.fov = 50; g.cam.position = Vector3(0, y + 22, -60); g.cam.look_at(Vector3(0, y, 40)); await ground()
	for round in 2: for n in [0, 40]:
		var L := []; var K := ["jet", "jet_old", "bomber", "bomber_old"]
		for i in n: var m: Dictionary = Models.build(g.FACS[i % 3], K[(i / 3) % 4], i % 2); g.add_child(m.root); m.root.position = Vector3((i % 8) * 24.0 - 84, y - 4, int(i / 8.0) * 30.0); L.append(m.root)
		await frames(60); var f := []
		for i in 300: var a := Time.get_ticks_usec(); await frames(1); f.append((Time.get_ticks_usec() - a) / 1000.0)
		f.sort(); print("SIM %d planes: median %.2f ms, %d thousand triangles, %d draw calls" % [n, f[150], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); await snap("planeperf_%d" % n)
		for r in L: r.queue_free()
	var i := 0
	for q in [["us", "jet"], ["cn", "jet"], ["ru", "jet"], ["us", "jet_old"], ["ru", "jet_old"], ["us", "bomber"]]:
		var m: Dictionary = Models.build(q[0], q[1], 0); g.add_child(m.root); var c := Vector3(0, y, 0); m.root.position = c; m.root.rotation.z = -.2; for v in [Vector3(9, 5, 13), Vector3(-10, 5, -14), Vector3(3.2, 2.6, 11)]: g.cam.position = c + v * (1.6 if q[1] == "bomber" else 1.0); g.cam.look_at(c + (Vector3(0, .4, 5) if v.x < 5 and v.x > 0 else Vector3.ZERO)); await frames(6); await snap("plane_%d_%d" % [i, [9.0, -10.0, 3.2].find(snappedf(v.x, .1))])
		m.root.queue_free(); i += 1
func attack() -> void: # one tank against one parked tank 700 m away, at every flag Blue holds
	g.S.size = 32; g.S.role = "command"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); var hits := 0; var L := []
	for p in g.points.filter(func(q): return q.owner == 0):
		var c: Vector3 = g.ppos(p); var a: Ent = g.make_unit("tank", 0, c, 0); var b: Ent = g.make_unit("tank", 1, c + Vector3(700, 0, 0), 0); b.pos.y = Map.gh(b.pos); b.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); a.hp = 1e6; g.step(.05); C.sel = [a]; C.order(Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz), b); L.append([p.n, a, b])
	await sim(75)
	for q in L:
		var a: Ent = q[1]; var b: Ent = q[2]; if not b.alive or b.hp < b.d.hp: hits += 1
		print("%-16s enemy %3d%%  dist %5d  los %s  tgt %s  ground %.0f" % [q[0], 100 * b.hp / b.d.hp if b.alive else 0, a.pos.distance_to(b.pos), g.eye(a, b), "foe" if a.tgt == b else str(a.tgt.d.n if a.tgt else "none"), Map.gh(b.pos)])
	ok("attack orders", hits >= L.size() - 2, "%d/%d did damage" % [hits, L.size()])

func army() -> void: # the pause and the list of units: scripts/army_view.gd
	g.S.size = 48; g.S.role = "command"; g.S.fb = "mix"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); var C = g.cmd; C.set_auto(0); await sim(4); await frames(5); var A = g.hud.army; var where := func(u: Ent) -> Vector2: return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
	ok("panel fits", Rect2(Vector2.ZERO, C.size).encloses(C.panel.get_rect()), str(C.panel.get_rect())); C.set_auto(2); await frames(20); await tap(KEY_SPACE); var t0: float = g.match_t; var mv: Array = g.live.filter(func(u): return u.unit); var p0 := mv.map(where); await frames(40)
	ok("Space pauses the battle", g.still and is_equal_approx(g.match_t, t0) and range(mv.size()).all(func(i): return where.call(mv[i]).distance_to(p0[i]) < .01)); await snap("army_paused"); var x0: float = C.x; C.look(C.x + 5000, C.z); await frames(5); ok("the camera still moves", C.x > x0 + 4000 and g.still)
	g.sup[0] = 100.0; C.set_auto(0); var n0: int = g.live.filter(C.selectable).size(); C.buy("tank"); await frames(3); var made: Ent = C.sel[0] if C.sel.size() == 1 else null; ok("buy while paused", made != null and made.type == "tank" and g.live.filter(C.selectable).size() == n0 + 1)
	# the list
	await tap(KEY_O); await frames(4); ok("O opens the list", A.box.visible and g.still); ok("list fits", Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_rect()), "%s in %s" % [A.box.get_rect(), g.hud.size]); ok("all units are in it", A.L.size() == g.ents.filter(C.selectable).size() and A.L.size() > n0 and A.L.all(func(q): return q[0].team == 0), "%d rows" % A.L.size()); await snap("army_list")
	var row := func(i: int) -> Vector2: return A.list.global_position + Vector2(80, A.ROW * (A.V.find(A.L[i]) + 1.5) - A.bar.value) # the names of the groups are rows too
	var click := func(p: Vector2, b := 1, shift := false) -> void:
		for down in [true, false]: var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = b as MouseButton; e.pressed = down; e.shift_pressed = shift; get_viewport().push_input(e, true)
	C.sel = []; await frames(2); click.call(row.call(1)); click.call(row.call(4), 1, true); await frames(3); ok("click and Shift+click select rows", C.sel.size() == 4 and C.sel.has(A.L[2][0]), str(C.sel.size())); click.call(row.call(2)); await frames(3); ok("a second click takes one out", C.sel.size() == 3 and not C.sel.has(A.L[2][0]))
	click.call(A.tb.tank.global_position + Vector2(20, 10)); await frames(3); ok("only tanks", not A.L.is_empty() and A.L.all(func(q): return q[0].type == "tank"), "%d rows" % A.L.size()); click.call(A.bt.none.global_position + Vector2(20, 10)); click.call(A.bt.all.global_position + Vector2(20, 10)); await frames(3); ok("select all shown", C.sel.size() == A.L.size())
	# send them to a flag, then to open ground, then at an enemy base
	var fl: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; A.vc = Vector2(fl.x, fl.z); A.span = 30000.0; await frames(3); var mid: Vector2 = A.map.global_position + Vector2.ONE * A.MAP / 2; move(mid + Vector2(4, 3), Vector2.ONE); await frames(3); await snap("army_send"); click.call(mid + Vector2(4, 3)); await frames(3)
	var tanks: Array = C.sel.duplicate(); ok("a click near a flag sends them to it", tanks.all(func(u): return not u.ord.is_empty() and Vector2(u.ord.x, u.ord.z).distance_to(Vector2(fl.x, fl.z)) < 200) and A.said.contains(fl.n), A.said); ok("the list says so", A.L.all(func(q): return q[1].begins_with("To " + fl.n) or q[2] != "move"), str(A.L[0]))
	var v0: Vector2 = A.vc; mouse(mid, 1, true); move(mid + Vector2(40, 0), Vector2(40, 0)); mouse(mid + Vector2(40, 0), 1, false); await frames(2); ok("dragging moves the map, sends nobody", absf(A.vc.x - v0.x + 40 * A.span / A.MAP) < 5 and Vector2(tanks[0].ord.x, tanks[0].ord.z).distance_to(Vector2(fl.x, fl.z)) < 200)
	var b: Ent = g.sites[1][0].structs.filter(func(e): return not e.aux)[0]; A.vc = where.call(b); A.span = 6000.0; await frames(2); click.call(mid); await frames(2); ok("a click on an enemy building attacks it", tanks.all(func(u): return u.ord.tgt != null and u.ord.tgt.team == 1), A.said)
	var hid: Array = g.live.filter(func(u): return u.unit and u.team == 1 and g.spotted[0].get(u, 0.0) < g.match_t); ok("never names an enemy nobody has seen", not hid.is_empty() and hid.slice(0, 12).all(func(u): A.vc = where.call(u); A.span = 4000.0; return A.aimed(Vector2.ONE * A.MAP / 2)[1] != u), "%d hidden" % hid.size())
	click.call(A.bt.hold.global_position + Vector2(20, 10)); await frames(3); ok("hold", tanks.all(func(u): return u.ord.done >= 0) and A.L[0][1].begins_with("Holding")); C.sel = [tanks[0]]; var from: Vector2 = where.call(tanks[0]); var spot := Vector2.INF
	for i in 60: var q: Vector2 = from + Vector2(700, 0).rotated(i * .7); if Map.height(q.x, q.y) > 2 and Map.cell(q.x, q.y) & 16 and absf(Map.height(q.x, q.y) - Map.height(from.x, from.y)) < 25: spot = q; break
	A.vc = spot; A.span = 4000.0; A.type = "*"; await frames(3); click.call(mid, 2); await frames(3); var w0 := Vector2(tanks[0].ord.x, tanks[0].ord.z); await tap(KEY_ESCAPE); ok("Esc closes the list, still paused", not A.box.visible and g.still and not get_tree().paused); await tap(KEY_SPACE); ok("Space goes on", not g.still); await sim(60)
	ok("the tank went there", where.call(tanks[0]).distance_to(w0) < 250, "%.0f m left of %.0f" % [where.call(tanks[0]).distance_to(w0), from.distance_to(w0)]); C.bt.x4.pressed.emit(); ok("choosing a speed", C.speed == 4 and not g.still)
	var c := Time.get_ticks_usec(); for i in 20: A.C = C; A._refresh()
	print("SIM list of %d units: %.1f ms per refresh" % [A.L.size(), (Time.get_ticks_usec() - c) / 20000.0])
	# the way a unit takes, shown when the mouse is on it
	var hv: Ent = g.live.filter(func(u): return C.selectable(u) and u.type == "tank")[0]; hv.hp = 1e9; var hp0: Vector2 = where.call(hv); var tg: Dictionary = {}; var td := 1e18
	for p in g.points: var q: float = hp0.distance_to(Vector2(p.x, p.z)); if q > 6000 and q < td and Map.route(hp0.x, hp0.y, p.x, p.z).size() > 4: td = q; tg = p
	ok("a road leads to a flag", not tg.is_empty()); C.set_auto(0); C.sel = [hv]; g.still = true; C.order(Vector2(tg.x, tg.z)); C.sel = []; C.look(hp0.x, hp0.y, 900); C.pitch = -.7; await frames(60); var hs: Vector2 = g.hud.proj(hv.center()); var hovered := func(p: Vector2) -> void: C.mouse_at = p; move(p, Vector2.ONE); await frames(4)
	await hovered.call(hs); await snap("hover_3d"); ok("hovering finds the unit", C.hover == hv, "%s %s" % [hs, C.get_local_mouse_position()]); ok("and knows its way, even while paused", C.dest(hv).distance_to(Vector2(tg.x, tg.z)) < 1 and C.way(hv, C.dest(hv)).size() > 3 and C.doing(hv)[0].begins_with("To " + tg.n), "%s, %d road points" % [C.doing(hv)[0], C.way(hv, C.dest(hv)).size()])
	g.still = false; await sim(3); var W2: PackedVector2Array = C.way(hv, C.dest(hv)); ok("the line is the road it takes", W2.size() > 3 and W2[0].distance_to(where.call(hv)) < 1 and W2[-1].distance_to(Vector2(tg.x, tg.z)) < 1, "%d points" % W2.size())
	var foe: Ent = g.live.filter(func(u): return u.unit and u.team == 1 and g.spotted[0].get(u, 0.0) < g.match_t and not g.fog.contacts.has(u))[0]; hv.ord = g.tr.order_at(0, 0, foe); ok("the line never shows an enemy nobody sees", C.dest(hv) == Vector2.INF); C.sel = [hv]; C.order(Vector2(tg.x, tg.z)); C.sel = []
	# the camera on the map: its arrow points where the camera looks; the arrow keys move that way
	C.yaw = .8; C.look(hp0.x, hp0.y, 900); var f0 := Vector2(sin(C.yaw), cos(C.yaw)); var c0 := Vector2(C.x, C.z); var held := func(k: int, n: int) -> void:
		var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.pressed = true; Input.parse_input_event(e); await frames(n); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await frames(2)
	await held.call(KEY_UP, 12); var c1 := Vector2(C.x, C.z); ok("arrow up goes where the camera looks", (c1 - c0).normalized().dot(f0) > .99); await held.call(KEY_RIGHT, 12); ok("arrow right goes right", (Vector2(C.x, C.z) - c1).normalized().dot(Vector2(-f0.y, f0.x)) > .99); C.look(hp0.x, hp0.y, 900)
	# full-screen map
	C.set_auto(2); await sim(20); await tap(KEY_M); await frames(12); var tr: Rect2 = C.tmap.get_rect(); var mine: Array = g.live.filter(C.selectable); ok("M opens the big map", C.big and tr.size.x > g.hud.size.x * .7 and tr.size.y > g.hud.size.y * .95 and not tr.intersects(C.panel.get_rect()), str(tr)); var half := Vector2(C.vspan, C.vh()) / 2
	ok("all your units are on it", mine.all(func(u): return Rect2(C.vc - half, half * 2).grow(200).has_point(where.call(u)))); ok("labels say where they go", C.tags.values().any(func(s): return s.contains(" > ")), str(C.tags.values().slice(0, 4))); await snap("map_big")
	var mu: Ent = mine.filter(func(u): return C.dest(u) != Vector2.INF and u.dom == "ground")[0]; C.vspan = 40000.0; C.vc = where.call(mu); C._clamp_view(); await frames(3); var onm: Vector2 = C.tmap.position + (where.call(mu) - C.vc) * C.tmap.size.x / C.vspan + C.tmap.size / 2; await hovered.call(onm); await snap("map_hover"); ok("hover on the map", C.hover != null or not DisplayServer.window_is_focused()); C.sel = []; mouse(onm, 1, true); mouse(onm, 1, false); await frames(2); ok("select on the big map", C.sel.size() == 1); await tap(KEY_ESCAPE); ok("Esc closes the map", not C.big and C.tmap.size.x == 400)
	# deploy: choose what, then where
	C.set_auto(0); C.reinf = false; g.yard.clear(); g.sup[0] = 120.0; C.look(C.x + 60000, C.z); await tap(KEY_I); await frames(4); ok("I opens the deploy page", A.box.visible and A.page == "new" and Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_rect()), str(A.box.get_rect()))
	for ty in ["tank", "jet", "ship"]:
		click.call(A.goods.global_position + Vector2(60, A.NEWROW * (g.ORDER.find(ty) + 1.5))); await frames(4); ok(ty + ": places to choose", A.pick == ty and not A.can.is_empty(), "%d: %s" % [A.can.size(), ", ".join(A.can.map(func(s): return s.n))]); var S2: Dictionary = A.can[-1]
		var had: Array = g.live.duplicate(); var sup0: float = g.sup[0]; var at: Vector2 = A.map.global_position + A._at(Vector2(S2.x, S2.z)); move(at, Vector2.ONE); await frames(3); await snap("deploy_" + ty); click.call(at); await frames(2); var new: Array = g.ents.filter(func(u): return u.unit and u.team == 0 and u.type == ty and not had.has(u) and u.alive)
		ok(ty + " starts there", new.size() >= 1 and where.call(new[-1]).distance_to(Vector2(S2.x, S2.z)) < (9000 if ty == "ship" else 3500) and g.sup[0] < sup0, "%.0f m from %s, %s" % [where.call(new[-1]).distance_to(Vector2(S2.x, S2.z)) if not new.is_empty() else -1.0, S2.n, A.said])
	var nl: int = g.ents.size(); click.call(A.map.global_position + Vector2(3, 3)); await frames(2); ok("nowhere else", g.ents.size() <= nl and A.said_c == A.BAD, A.said); await tap(KEY_O); ok("O shows the other page", A.page == "units" and A.box.visible); await tap(KEY_O); ok("and closes it", not A.box.visible)
	# playing as one unit: the same list for the allies
	g.S.role = "fight"; g.start(); await sim(2); await frames(5); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("inf"); await frames(10); await tap(KEY_O); await frames(3); t0 = g.match_t; await frames(20); ok("list while playing as one unit, battle stands still", A.box.visible and is_equal_approx(g.match_t, t0) and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and not A.L.any(func(q): return q[0] == g.player) and A.L.size() > 10, "%d allies" % A.L.size()); await snap("army_allies")
	var al: Ent = null
	for q in A.L: if q[0].dom == "ground" and q[0].type != "inf" and q[0].cargo.is_empty() and Map.height(where.call(q[0]).x + 400, where.call(q[0]).y) > 2 and Map.cell(where.call(q[0]).x + 400, where.call(q[0]).y) & 16: al = q[0]; break
	C.sel = [al]; A.vc = where.call(al) + Vector2(400, 0); A.span = 3000.0; await frames(3); click.call(mid); await frames(3); var w1 := Vector2(al.ord.get("x", 0.0), al.ord.get("z", 0.0)); await tap(KEY_O); await frames(3); ok("closing goes on", not g.still and not A.box.visible and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and g.match_t > t0); g.player.hp = 1e9; await sim(50); ok("an ally obeys", not al.alive or where.call(al).distance_to(w1) < 150, "%.0f m left, %s" % [where.call(al).distance_to(w1), al.d.n])
	if al.alive: al.hp = 1e9; await sim(125); ok("and stays there until it is told otherwise", al.ord.get("done", -1.0) >= 0, str(al.ord)); g.cmd.sel = [al]; g.cmd.release(); ok("Act freely ends the order", al.ord.is_empty())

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
	var off := Vector3(2500, 150, 0) # from a side where no hill is in the way
	for i in 16:
		var o := Vector3(2500, 150, 0).rotated(Vector3.UP, i * TAU / 16)
		if Map.gh(e.pos + o) < e.pos.y + 100 and Map.los(e.pos + o + Vector3(0, 3, 0), e.pos + Vector3(0, 2, 0)): off = o; break
	var h: Ent = g.make_unit("heli", 0, e.pos + off, 0); h.ord = g.tr.order_at(s.x + off.x, s.y + off.z); h.extra = true; h.hp = 1e6; await sim(4); await frames(2); ok("own unit reveals", e.node.visible or not e.alive); await snap("fog_seen"); C.vspan = 60000.0; C.vc = s; await frames(20); await snap("fog_map")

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
	ok("missile arrives or is stopped", H.landed + H.stopped >= 1, "%s, promised %d s, took %d s" % ["hit %s, %d%% left" % [c.n, c.hp] if c.hp < hp else "stopped", s0, g.match_t - t0]); await sim(20); ok("drives to a new place", L.st in ["move", "hide"] and L.spot != from, "%d m away" % L.spot.distance_to(from)); await frames(3); await snap("hunt_play"); g.hud.big = true; await frames(5); await snap("hunt_map"); g.hud.big = false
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

func tech() -> void: # progression: small start, research, limits, points, older equipment
	g.S.prog = true; g.S.size = 64; g.S.start = 10; g.S.mode = "capture"; g.S.role = "fight"; g.hud.menu.hide(); g.start(); await frames(20); var T = g.tech; await snap("tech_spawn")
	ok("small start", g.tr.team_count(0) == 9 and g.tr.team_count(1) == g.brn.army(1, 10) and T.flags(0) == T.HOME and T.flags(1) == T.HOME, "%d and %d units, flags %d and %d" % [g.tr.team_count(0), g.tr.team_count(1), T.flags(0), T.flags(1)])
	ok("old equipment only", g.ents.all(func(e): return not e.unit or (e.gen == 0 and e.type in ["inf", "hmv", "aa"])) and not g.avail(0, "jet") and not g.avail(0, "tank") and g.udef(0, "hmv").n == "M113 APC")
	g.hud.toggle_tech(); await frames(5); await snap("tech_tree"); ok("research screen fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); ok("deploy screen fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect()))
	T.toggle("spg2"); var c1: int = T.cost("tank1"); ok("queues what it needs", T.queue[0] == ["us:tank1", "us:spg1", "us:spg2"], str(T.queue[0])); T.toggle("spg1"); ok("dropping takes what depends on it", T.queue[0] == ["us:tank1"], str(T.queue[0]))
	g.sup[0] = 10.0; T.update(.05); ok("waits for supply", T.run[0].is_empty() and T.saving(0)); g.sup[0] = 100.0; T.update(.05); ok("pays once", T.run[0].size() == 1 and is_equal_approx(g.sup[0], 100 - c1)); await frames(20); await snap("tech_running")
	T.update(1e3); ok("unlocks", T.has(0, "tank1") and g.avail(0, "tank") and g.udef(0, "tank").n == "M60A3 Patton" and T.queue[0].is_empty()); T.add(0, "tank2"); g.sup[0] = 500.0; T.update(.05); T.update(1e3); ok("replaced by the modern one", g.udef(0, "tank").n == "M1A2 Abrams"); g.hud.toggle_tech()
	# the price follows the strength of what the side gets
	var J: Dictionary = Map.meta.POWER.jet2; var c := {}; var sum := {}; var was: int = T.TREE.values().reduce(func(n, q): return n + q[0], 0)
	for f in g.FACS: g.S.fb = f; c[f] = T.cost("jet2"); sum[f] = T.TREE.keys().reduce(func(n, id): return n + T.cost(id), 0); ok("prices within limits, " + f, T.TREE.keys().all(func(id): return T.TREE[id][0] == 0 or (T.cost(id) >= T.TREE[id][0] * .75 - 3 and T.cost(id) <= T.TREE[id][0] * 1.3 + 3)))
	g.S.fb = "us"; ok("stronger equipment costs more", J.cn < J.us and c.cn < c.us and J.cn < J.ru and c.cn < c.ru, str(c)); ok("all of it costs about the same as before", sum.values().all(func(n): return absf(n / float(was) - 1) < .1), "%s, before %d" % [sum, was])
	# unit limit follows flags and bases, technology stays
	var l0: int = T.limit(0); var P: Array = g.points.filter(func(p): return p.owner == -1).slice(0, 5); for p in P: p.owner = 0
	var l1: int = T.limit(0); for p in P: p.owner = 1
	ok("limit grows with flags", l0 == 10 and l1 == 37 and T.limit(0) == 10, "%d, %d, %d" % [l0, l1, T.limit(0)])
	for e in g.sites[0][0].structs: g.kill(e, null)
	ok("limit drops with a base, technology stays", T.limit(0) == 8 and T.gen(0, "tank") == 1, str(T.limit(0)))
	# personal points
	T.pts = 6.0; g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank"); ok("too expensive", g.player == null and T.fee("tank") == 8); T.pts = 9.0; g.deploy("tank"); await frames(20); ok("paid with points", g.player != null and is_equal_approx(T.pts, 1)); await snap("tech_play")
	var foe: Ent = g.make_unit("aa", 1, g.player.pos + Vector3(300, 0, 0), 0); ok("Red still has old equipment", foe.gen == 0); g.kill(foe, g.player); ok("points for a kill", is_equal_approx(T.pts, 4), str(T.pts)); g.player.hp = g.player.d.hp * .5; g.redeploy(); ok("handing back returns its worth", is_equal_approx(T.pts, 8), str(T.pts))
	g.state = "play"; g.use_ability("v"); ok("strikes are locked", g.abil.v <= 30 and not g.projs.any(func(p): return p.w.k == "missile")); ok("no orbital strike", not g.abil.has("z") and not g.tech.TREE.has("z") and not g.W.has("rod"));
	var pk: Dictionary = g.tech.pack().duplicate(true); pk.done[1]["z"] = true; pk.queue[0].append("z"); pk.run[0]["z"] = 300.0; var s0: float = g.sup[0]; g.tech.unpack(pk); ok("an older save with it", g.sup[0] > s0 and not g.tech.done[1].has("z") and not g.tech.queue[0].has("z") and not g.tech.run[0].has("z"), "%.0f to %.0f" % [s0, g.sup[0]]); g.sup[0] = s0; g.open_spawn()
	# a side with all arsenals researches every country by itself
	g.S.fb = "mix"; g.S.fr = "mix"; g.S.start = 40; g.view[0] = "us"; g.start(); await frames(5); T.auto[0] = false; T.auto[1] = false; g.sup[0] = 600.0; T.add(0, "tank1"); T.update(.05); T.update(1e3)
	ok("researching a US tank unlocks only that one", T.done[0].has("us:tank1") and g.avail(0, "tank") and T.gen(0, "tank", "cn") == -1 and T.gen(0, "tank", "ru") == -1); T.add(0, "tank2"); T.update(.05); T.update(1e3); var ap: Vector3 = g.near_st(0, "hq", Vector3.ZERO).pos + Vector3(300, 0, 0)
	ok("and the modern one too", T.gen(0, "tank") == 1 and T.gen(0, "tank", "cn") == -1 and T.gen(0, "hmv", "cn") == 0); T.give(0, "tank1", "cn"); ok("a unit gets what its own country has", g.make_unit("tank", 0, ap, 0, false, -1, "us").gen == 1 and g.make_unit("tank", 0, ap, 0, false, -1, "cn").gen == 0)
	g.view[0] = "ru"; g.spawn_sel = g.spawn_points(0)[0]; T.pts = 1e4; g.deploy("tank"); ok("a Russian tank cannot be deployed", g.player == null and not g.avail(0, "tank")); g.view[0] = "us"; g.deploy("tank"); ok("a US one can", g.player != null and g.player.fac == "us" and g.player.gen == 1); g.redeploy(); await frames(3)
	T.give(1, "tank1", "us"); T.give(1, "tank2", "us"); T.give(1, "gun1", "ru"); g.fort.fund[1] = 500.0
	var had: Array = g.ents.duplicate()
	for r in 15:
		for e in g.ents: if e.unit and e.alive and e.team == 1: e.alive = false; e.node.hide()
		for i in 40: g.sup[1] = 600.0; g.ai_spawn(1)
	var tk: Array = g.ents.filter(func(e): return not had.has(e) and e.unit and e.team == 1 and e.type == "tank"); ok("the AI only builds the US tank as well", tk.size() > 3 and tk.all(func(e): return e.fac == "us" and e.gen == 1), "%d tanks" % tk.size()); var hv := {}; for e in g.ents: if e.unit and e.team == 1 and e.type == "hmv": hv[e.fac] = true
	ok("and old carriers of every country", hv.size() == 3, str(hv)); ok("defences: the maker is the country that has it", g.fort.maker(1, "aaa") == "ru" and g.fort.maker(1, "aaa", "us") == "ru" and g.fort.maker(1, "ciws") == "" and not g.fort.known(1, "aaa", "us"))
	T.add(0, "v"); ok("a strike needs any country's ship", T.queue[0] == ["us:ship1", "v"], str(T.queue[0])); T.drop(0, "v"); T.drop(0, "ship1"); T.give(0, "ship1", "cn"); ok("whichever", T.open(0, "v") and not T.open(0, "us:ship2"))
	g.view[0] = "cn"; T.add(0, "tank2"); g.view[0] = "us"; T.add(0, "spg1"); g.sup[0] = 600.0; T.update(.05); g.hud.toggle_tech(); await frames(25); await snap("tech_mix"); g.view[0] = "cn"; g.hud._pickers(); g.hud._tech_refresh(); await frames(3); await snap("tech_mix_cn"); ok("research screen of a mixed side fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); g.hud.toggle_tech()
	var ow: Array = g.points.map(func(p): return p.owner); for p in g.points: p.owner = 0
	g.hud.fort.toggle(); await frames(4); await snap("fort_mix"); ok("defences window of a mixed side with every flag fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.fort.box.get_rect()), str(g.hud.fort.box.get_rect())); g.hud.fort.toggle(); for i in ow.size(): g.points[i].owner = ow[i]
	var bad := []; var share := 0.0; var homes := {}; for r in 30: # what the AI chooses: 24 projects in a row
		T.done[1] = {}; T.queue[1] = []; T.run[1] = {}; T.auto[1] = true; for f in g.FACS: for id in T.FREE: T.give(1, id, f)
		for i in 24: T._choose(1); for id in T.queue[1]: T.done[1][id] = true
		T.queue[1] = []; var H: String = T.home(1); homes[H] = homes.get(H, 0) + 1; var K: Array = T.done[1].keys().filter(func(p): return T.land(p) != "" and not T.ident(p) in T.FREE); var ids := {}; for p in K: ids[T.ident(p)] = true
		share += K.filter(func(p): return T.land(p) == H).size() / 30.0 / K.size(); if K.size() - ids.size() > 6 or T.count(1) != 24: bad.append([K.size(), ids.size()])
	ok("the AI sticks to one country, with some variety", bad.is_empty() and share > .55 and share < .97 and homes.size() == 3, "%.2f from the main country, main countries %s, %s" % [share, homes, bad])
	var o2: Dictionary = {done = [{tank1 = true, x = true}, {}], queue = [["spg1", "v"], []], paid = [true, false], left = [77.0, 0.0], auto = [false, true], pts = 3.0}; T.unpack(o2)
	ok("an older save: finished counts for every country", T.done[0].size() == 4 and T.has(0, "tank1", "ru") and T.has(0, "x") and T.run[0] == {"cn:spg1": 77.0} and T.queue[0] == ["cn:spg1", "v"] and T.active(0) == ["cn:spg1"], str(T.pack())); g.S.fb = "us"; g.S.fr = "ru"; g.view = ["us", "ru"]
	# one unit only
	g.S.start = 1; g.start(); ok("alone against one", g.tr.team_count(0) == 0 and g.tr.team_count(1) == 1)
	g.S.prog = false

func old(f: String) -> void: # every Cold War unit of one arsenal: deploy, fire, look
	g.S.prog = true; g.S.size = 64; g.S.start = 1; g.S.mode = "capture"; g.S.role = "fight"; g.S.fb = f; g.S.fr = "us" if f == "ru" else "ru"; g.hud.menu.hide(); g.start(); var T = g.tech; var bad := []; T.pts = 1e4
	for ty in g.ORDER.filter(func(k): return g.FAC[f].odef.has(k)):
		T.give(0, ty + "1"); g.spawn_sel = at("Laem Ngop" if ty == "rboat" else "Sa Kaeo"); g.deploy(ty); await frames(12); var u: Ent = g.player
		if u == null or not u.alive or u.gen != 0 or not is_finite(u.pos.length()): bad.append(ty); continue
		if u.dom == "jet": g.ops.lift(u)
		await snap("old_%s_%s" % [f, ty]); g.cam_yaw = u.yaw + 2.3; g.cam_pitch = -.3; g.zoom = .75; await frames(6); await snap("front_%s_%s" % [f, ty])
		for i in u.w.size():
			u.cool[i] = 0.0; if u.w[i].k == "drone": continue # needs research
			raised(u)
			if not g.fire(u, i, u.pos + Vector3(sin(u.yaw), 0, cos(u.yaw)) * 900, null): bad.append(ty + str(i))
		await frames(3); g.redeploy(); await frames(1)
	ok("old units " + f, bad.is_empty(), str(bad)); g.S.prog = false; bad = []
	for ty in g.ORDER.filter(func(k): return not g.FAC[f].odef.has(k)): # drone units of this arsenal
		g.deploy(ty); await frames(12); var u: Ent = g.player; g.cam_yaw = u.yaw + 2.3; g.cam_pitch = -.3; g.zoom = .75; await frames(6); await snap("front_%s_%s" % [f, ty])
		raised(u); if u.dom == "jet" and u.gnd: g.ops.lift(u)
		if not u.alive or (not u.w.is_empty() and ty != "crz" and not g.fire(u, 0, u.pos + Vector3(900, 0, 0), null)): bad.append(ty) # crz raises its tubes first, see the part weapons
		await frames(3); g.redeploy(); await frames(1)
	ok("drone units " + f, bad.is_empty(), str(bad)); g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false

func world(e: Ent) -> Vector2: return Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz)
func squad() -> void: # soldiers use their weapons, carriers let them out, modern carriers have missiles: scripts/squad.gd. Cases 0 to 5 can run at the same time
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(1); Engine.max_fps = 0; g.set_process(false); var w := _flat()
	for k in 6: if C in [-1, k]: await _meet(k, w)
func _meet(k: int, w: Vector2) -> void: # blue, red, metres between them, equipment
	var K: Array = [[["inf", "inf", "inf", "inf"], ["tank"], 900, 0, "four soldiers with rockets against a tank"], [["inf", "inf", "inf", "inf"], ["inf", "inf", "inf", "inf"], 700, 1, "soldiers against soldiers"], [["hmv"], ["tank"], 1500, 0, "an old carrier meets a tank"], [["apc"], ["tank"], 1700, 1, "a modern carrier meets a tank"], [["inf", "inf", "inf", "inf"], ["tank"], 1500, 1, "four soldiers with missiles against a tank"], [["hmv"], ["hmv"], 1300, 1, "a car with soldiers meets a light vehicle"]][k]
	var N := 5; var shots := {}; var out := 0; var won := 0; var lost := 0; var far := 0.0; var hurt := 0.0
	for n in N:
		for e in g.live.duplicate(): if e.unit: e.alive = false; if is_instance_valid(e.node): e.node.queue_free()
		for i in 400: g.step(.05) # what is still in the air comes down
		g._origin(w.x, w.y); var B: Array = []; var R: Array = []; var veh: Ent = null
		for t in 2:
			for i in K[t].size():
				var q := w + Vector2(i * 14 - 20, K[2] * t); var p := Map.local(q.x, q.y); p.y = Map.gh(p); var u: Ent = g.make_unit(K[t][i], t, p, 0.0 if t == 0 else PI, false, K[3], ["us", "ru"][t]); u.extra = true; [B, R][t].append(u)
				if t == 0 and g.tr.seats(u) > 0: # its soldiers, on the way to attack the place where the enemy is
					veh = u
					for j in 4: var s: Ent = g.make_unit("inf", 0, p, 0.0, false, K[3], "us"); s.extra = true; g.tr.board(s, u); B.append(s)
				if t == 0: u.ord = {}
				else: u.ord = g.tr.order_at(q.x, q.y); u.ord.done = g.match_t; u.ord.keep = true; u.goal = u.pos
		g.step(.05); if veh != null: veh.ord = g.tr.order_at(w.x, w.y + K[2], R[0]); g.pick_goal(veh)
		var T := 0.0; var was := {}; var wasr := {}; var left := false
		while T < 150 and B.any(func(e): return e.alive) and R.any(func(e): return e.alive):
			for u in B + R: was[u] = u.cool.duplicate(); wasr[u] = u.rel.duplicate()
			if "--talk" in OS.get_cmdline_user_args() and int(T * 20) % 100 == 0: print("%d %.0f s " % [n, T], (B + R).filter(func(e): return e.alive and e.in_v == null).map(func(e): return "%d %s %.0f hp, target %s, sees %s, z %.0f, %.1f m/s, %s" % [e.team, e.type, e.hp, "-" if e.tgt == null else "%s %.0f m" % [e.tgt.type, e.tgt.pos.distance_to(e.pos)], e.los, e.pos.z, e.speed, "hunts" if e.ord.has("hunt") else "free" if e.ord.is_empty() else "done" if e.ord.done >= 0 else "order"]))
			g.step(.05); T += .05
			for u in B + R:
				if u.team == 0 and u.alive and u.kin == "inf" and u.in_v == null: left = true
				if not u.alive: continue
				for i in u.w.size(): if u.cool[i] > was[u][i] + .001 or u.rel[i] > wasr[u][i] + .001 and u.w[i].mag == 1: var nm: String = ("Red " if u.team else "") + u.type + ": " + u.w[i].n; shots[nm] = shots.get(nm, 0) + 1; if u.tgt != null: far = maxf(far, u.pos.distance_to(u.tgt.pos))
			if int(T * 20) % 20 == 0: await frames(1)
		if veh != null: out += 1 if left else 0
		won += R.filter(func(e): return not e.alive).size(); lost += B.filter(func(e): return not e.alive).size(); for e in R: hurt += 1.0 - maxf(0, e.hp) / e.d.hp
	print("%s: Red lost %d of %d, Blue %d of %d, damage %.1f, longest shot %.0f m, %s" % [K[4], won, K[1].size() * N, lost, (K[0].size() + (4 if K[0][0] in ["apc", "hmv"] else 0)) * N, hurt, far, shots])
	var at := 0; for q in shots: if q.begins_with("inf"): at += shots[q]
	ok(K[4], at >= N if k != 3 else shots.get("apc: Javelin (CROWS-J)", 0) >= N, "%d shots by soldiers" % at); if k in [2, 3, 5]: ok("the soldiers get out", out >= 2, "%d of %d" % [out, N])
func convoy() -> void: # escorts of every kind and formations of vehicles: scripts/convoy.gd. Cases 0 to 6 can run at the same time
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(1); g.set_process(false); var w := _flat()
	for k in 7: if C in [-1, k]: g._origin(w.x, w.y); await _convoy(k, w)
func _far(u: Ent, v: Ent) -> float: return Vector2(u.pos.x - v.pos.x, u.pos.z - v.pos.z).length()
func _new(ty: String, x: float, z: float, h := -1.0, t := 0) -> Ent: # at x, z around the origin, h metres above the ground
	var p := Vector3(x, 0, z); p.y = Map.gh(p) if h < 0 else 0.0; var u: Ent = g.make_unit(ty, t, p, 0.0, false, 1, ["us", "ru"][t]); u.extra = true
	if h >= 0: if u.dom == "jet": g.ops.lift(u, h); g.ops.fill(u); u.speed = u.d.spd; u.fwd = Vector3(0, 0, 1); u.vel = u.fwd * u.speed
	g.big_t = 0.0; g.step(.01); return u # sorted into the squares of the map at once
func _convoy(k: int, w: Vector2) -> void:
	var T = g.tr; var V = g.cvy
	if k <= 1: # fighters with a bomber, with a slow transport plane
		var v := _new(["bomber", "cargo"][k], 0, -6000, 1500); var A := [_new("jet", 2500, -9000, 900), _new("jet", -2500, -9000, 900)]; v.ord = T.order_at(w.x + 9000, w.y + 60000); g.pick_goal(v); g.cmd.sel = A + [v]; g.cmd.escort(); ok("both fighters escort " + v.d.n, A.all(func(u): return u.ord.get("esc") == v), g.hud.msg_s)
		await sim(45); var most := 0.0; var low := 1e9
		for z in 45:
			await sim(1)
			for u in A: if u.alive: most = maxf(most, _far(u, v)); low = minf(low, u.pos.y - Map.ghw(u.pos))
		ok("they stay with it", A.all(func(u): return u.alive) and most < (1500 if k == 0 else 3500), "at most %.0f m away, %.0f m/s and %.0f m/s, lowest %.0f m" % [most, v.speed, A[0].speed, low]); var c: Vector3 = v.pos + Vector3(60, 30, -500); await _shot("convoy_air%d" % k, c, v.pos + Vector3(0, 0, 200))
		var e := _new("jet", v.pos.x + 5000, v.pos.z + 5000, 1500, 1); g.spotted[0][e] = g.match_t + 60; var f := _new("jet", v.pos.x + 26000, v.pos.z, 1500, 1); g.spotted[0][f] = g.match_t + 60; for u in A: g.pick_target(u)
		ok("they go for enemies near it only", V.hunts(A[0], e) and not V.hunts(A[0], f) and A.any(func(u): return u.tgt == e) and A.all(func(u): return u.tgt != f)); v.alive = false; for u in A: u.extra = false; T.think(u)
		ok("free again when it is lost", A.all(func(u): return u.ord.is_empty())); return
	if k == 2: # helicopters with a truck
		var v := _new("hmv", 0, 0); var u := _new("heli", -900, -900); g.cmd.sel = [u]; g.cmd.escort(); ok("the button waits for a click", g.cmd.armed == "escort"); g.cmd._strike(Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz)); ok("helicopter escorts a truck", u.ord.get("esc") == v, g.hud.msg_s)
		v.ord = T.order_at(w.x, w.y + 4000); v.ord.stay = true; g.pick_goal(v); await sim(50); var most := 0.0; for z in 50: await sim(1); most = maxf(most, _far(u, v))
		ok("it keeps up", v.pos.z > 700 and most < 450, "at most %.0f m, the truck drove %.0f m" % [most, v.pos.z]); await _shot("convoy_heli", v.pos + Vector3(-60, 45, -140), v.pos)
		var a := _new("aa", v.pos.x + 60, v.pos.z - 300); g.cmd.sel = [a]; g.cmd._escort(v); T.hold(v); await sim(60); ok("an anti-aircraft vehicle comes and stays beside it", _far(a, v) < 45 and absf(a.speed) < 1.5, "%.0f m, %.1f m/s" % [_far(a, v), a.speed]); return
	if k == 3: # a landing craft on the way to a beach
		var q: Array = Map.meta.SEA.filter(func(q): return Map.height(q[0], q[1]) < -12)[0]; g._origin(q[0], q[1]); var v := _new("lcu", 0, 0, 0.0); var A := [_new("ship", 1500, 900, 0.0), _new("ship", -1500, 900, 0.0), _new("rboat", 300, -500, 0.0)]; g.cmd.sel = A; var n: int = 0
		ok("destroyers and a river boat escort a landing craft", g.cmd._guard(func(f): return v if f.call(v) else null) and A.all(func(u): return u.ord.get("esc") == v), g.hud.msg_s); var isle: Dictionary = g.points.filter(func(p): return p.get("isl", false)).reduce(func(a, b): return a if Vector2(a.x - q[0], a.z - q[1]).length() < Vector2(b.x - q[0], b.z - q[1]).length() else b)
		var at: Vector2 = g.nav.shore(v, Vector2(isle.x, isle.z)); v.ord = T.order_at(at.x, at.y); v.ord.stay = true; g.pick_goal(v); var D0 := Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz).distance_to(at); await sim(120)
		for i in 60: if n < 30: await sim(2); n += 1
		ok("they come along", v.speed > 5 and _far(A[2], v) < 400 and _far(A[0], v) < 3200 and _far(A[1], v) < 3200, "%s m away, %.0f of %.0f km to go" % [str(A.map(func(u): return int(_far(u, v)))), Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz).distance_to(at) / 1000, D0 / 1000]); await _shot("convoy_sea", v.pos + Vector3(-140, 70, -260), v.pos)
		for u in [v] + A: var p := Map.local(at.x, at.y); u.pos = u.pos - v.pos + p if u != v else u.pos
		var from := Map.local(at.x, at.y); for r in range(800, 20000, 200): from = v.pos + (Map.local(q[0], q[1]) - v.pos).normalized() * r; if Map.gh(Map.local(at.x, at.y) + (Map.local(q[0], q[1]) - Map.local(at.x, at.y)).normalized() * r) < -12: from = Map.local(at.x, at.y) + (Map.local(q[0], q[1]) - Map.local(at.x, at.y)).normalized() * r; break
		v.pos = Map.local(at.x, at.y, 0); v.speed = 0; v.goal = v.pos
		for i in 2: A[i].pos = from + Vector3(i * 500, 0, 0); A[i].pos.y = 0
		await sim(40); ok("destroyers wait in deep water off the beach", A.slice(0, 2).all(func(u): return u.alive and Map.gh(u.pos) < -5), "%s m away, %s m deep" % [str(A.map(func(u): return int(_far(u, v)))), str(A.map(func(u): return int(-Map.gh(u.pos))))]); return
	if k in [4, 5]: # a mixed group: along the roads, and straight across country
		var s := w; if k == 4: var r: Array = g.world.near_road(w.x, w.y) if g.world.has_method("near_road") else []; if r.size() > 1: s = Vector2(r[0], r[1])
		g._origin(s.x, s.y); var U := []; for ty in ["hmv", "tank", "aa", "tank", "mlrs", "tank", "hmv"]: U.append(_new(ty, -45 + U.size() * 14, (U.size() % 3) * 22)); for u in U: u.off = k == 5
		var to := Vector2(at("Sa Kaeo").x, at("Sa Kaeo").z) if k == 4 else s + Vector2(0, 2600); if k == 4: var b := 1e18; for p in g.points: var d := Vector2(p.x, p.z).distance_to(s); if d < b and d > 5000 and not p.get("isl", false): b = d; to = Vector2(p.x, p.z)
		g.cmd.sel = U; g.cmd.order(to); ok("one order, one formation", U.all(func(u): return is_same(V.grp(u), V.grp(U[0])) and not V.grp(u).is_empty())); await sim(100 if k == 4 else 60); var L := U.map(func(u): return V.left(u)); var S := U.map(func(u): return snappedf(u.speed, .1)); print("left ", L.map(func(x): return int(x)), " speed ", S, " on road ", U.map(func(u): return u.paved()))
		ok("they stay together", L.max() - L.min() < 420, "%.0f m from first to last" % (L.max() - L.min())); await _shot("convoy_ground%d" % k, U[1].pos + Vector3(-90, 75, -150), U[1].pos + Vector3(0, 0, 30)); if k == 4: return
		var t := 0.0; while t < 240 and not U.all(func(u): return u.ord.get("done", 0.0) >= 0 or u.ord.is_empty()): await sim(2); t += 2
		await sim(6); var G: Array = U.map(func(u): return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - to); ok("they arrive in a wedge", U.all(func(u): return absf(u.speed) < 1) and G.all(func(p): return p.length() < 90), str(G.map(func(p): return Vector2i(p)))); await _shot("convoy_wedge", Map.local(to.x, to.y - 130, Map.height(to.x, to.y) + 90), Map.local(to.x, to.y, Map.height(to.x, to.y))); return
	# the AI sends a fighter with its bomber; an escort and a formation survive a save; nonsense is refused
	g.cmd.set_auto(2); var b := _new("bomber", 0, 0, 1500, 1); var f := _new("jet", 3000, 0, 1500, 1); var f2 := _new("jet", 4000, 0, 1500, 1); var f3 := _new("jet", 5000, 0, 1500, 1); for u in [b, f, f2, f3]: u.extra = false; u.ord = {}
	V.wait = 0; V.step(.1); ok("a Red fighter goes with a Red bomber", [f, f2, f3].filter(func(u): return u.ord.get("esc") == b).size() == 1); f = [f, f2, f3].filter(func(u): return u.ord.get("esc") == b)[0]; f.ord.auto = 0.0; V.wait = 0; V.step(.1); ok("and not for ever", f.ord.get("auto", 1.0) > 0)
	var tk := _new("tank", 0, 100); var tr2 := _new("hmv", 30, 100); var so := _new("inf", 60, 100); var bo := _new("bomber", 500, 0, 900); ok("who cannot escort", not V.pair(so, tk) and not V.pair(tk, tk) and not V.pair(tk, bo) and not V.pair(b, tk) and V.pair(tk, tr2)); T.escort(tk, tr2); ok("not in a circle", not V.pair(tr2, tk))
	var U := [_new("tank", 0, 200), _new("tank", 30, 200), _new("hmv", 60, 200)]; g.cmd.sel = U; g.cmd.order(w + Vector2(0, 3000)); var idx := {}; var all := U + [tk, tr2]; for i in all.size(): idx[all[i]] = i
	var P: Array = U.map(func(u): return V.pack(u)); var O := all.map(func(u): return g.save._ord(u.ord, idx)); for i in all.size(): all[i].ord = g.save._unord(O[i], all)
	var got := {}
	for i in 3: V.unpack(U[i], P[i], got)
	ok("saved", tk.ord.esc == tr2 and is_same(V.grp(U[0]), V.grp(U[2])) and V.grp(U[0]).L.size() == 3 and got.size() == 1); g.cmd.formation(); ok("next shape", V.shape == 1 and g.hud.msg_s != "", g.hud.msg_s); V.shape = 0; await _shot("convoy_panel", Vector3(0, 60, 100), Vector3(20, 0, 200), true)
func _shot(n: String, from: Vector3, to: Vector3, ui := false) -> void:
	var c: Camera3D = g.cam; from.y = maxf(from.y, Map.ghw(from) + 6); c.position = from; c.look_at(to); g.world.update(c.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
	g.cmd.visible = ui; g.hud.visible = ui; if ui: g.cmd.ui_t = 0; g.cmd.look(from.x + Map.ox, from.z + Map.oz)
	await frames(40); await snap(n)
func place_() -> void: # the map of the defence window: where something fits, what a defence shoots at, what the number means
	g.S.prog = true; g.S.size = 1; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var F = g.fort; var V = g.hud.fort; F.auto[0] = false; for id in ["gun1", "msl1", "rad1", "eye1", "spg1", "dep1", "gnd1", "atk1", "wat1"]: g.tech.give(0, id)
	g.sup[0] = 900.0; var S: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; g._origin(S.x, S.z); g.cmd.look(S.x, S.z); g.set_process(false); var kinds: Array = F.items().keys().filter(func(k): return F.known(0, k) and F.fits(k, S)); print("known ", kinds)
	var gun: Vector2 = F.spot(0, "aaa", S); var e: Ent = F.put("aaa", 0, gun.x, gun.y, 0.0, "us", S); var L := [e]; for ty in ["dep", "eye", "wat"]: if F.items().has(ty) and ty in kinds: var q: Vector2 = F.spot(0, ty, S); if q != Vector2.INF: L.append(F.put(ty, 0, q.x, q.y, 0.0, "us", S))
	ok("only air defences are counted", F.used(S) == 1 and F.groups(S).own == L.size() - 1, V.count(S)); V.toggle(); V.show(S); g.set_process(true); await wait(2.5); await snap("place_base"); V.arm("aaa"); await wait(1.5); await snap("place_fit")
	V.c = Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); V.span = 700.0; await wait(1)
	for i in 60: if V.fit_i < V.fit.get_width() * V.fit.get_width(): await wait(.5) # slower on a busy computer
	await snap("place_near")
	var good := 0; var bad := 0; var wrong := 0; var n: int = V.fit.get_width()
	for i in 400: var x := randi() % n; var y := randi() % n; var w: Vector2 = V.spot(Vector2(x + .5, y + .5) * V.CELL); var a: float = V.fit.get_pixel(x, y).g; if V.fit.get_pixel(x, y).a > 0: var no: bool = F.why(0, "aaa", w.x, w.y, true) == ""; good += int(a > .5); bad += int(a <= .5); wrong += int(no != (a > .5))
	ok("green and red are right", good > 10 and bad > 10 and wrong < 6 and V.fit_i >= n * n, "%d green, %d red, %d wrong" % [good, bad, wrong]); V.arm("aaa"); g.set_process(false)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.get("isl", false))[0]; V.show(F.post(0, P)); g.set_process(true); await wait(3); V.arm("aaa"); await wait(2.5); await snap("place_flag"); V.arm("aaa"); V.show(S); g.set_process(false)
	var pl: Ent = g.make_unit("heli", 1, e.pos + Vector3(700, 130, 500), 0.0); pl.extra = true; pl.hp = 1e6; pl.ord = g.tr.order_at(pl.pos.x + Map.ox, pl.pos.z + Map.oz); pl.ord.keep = true; pl.goal = pl.pos; g.spotted[0][pl] = g.match_t + 999; var got := {}
	for i in 60: g.step(.05); if not F.aim(e).is_empty(): got = F.aim(e); break
	ok("a gun says what it shoots at", got.get("n", "") == pl.d.n, str(got)); V.pick = e; V.c = Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); V.span = 2600; V.t = 0; V.tick(.1); ok("and the window shows it", "shooting at" in V.sel_l.text, V.sel_l.text); await frames(20); await snap("place_shoots"); V.toggle(); g.cmd.look(e.pos.x + Map.ox, e.pos.z + Map.oz, 260); await frames(30); await snap("place_3d")
	pl.alive = false; g.step(.05); g.step(1.0); ok("nothing left to shoot at", F.aim(e).is_empty())
func supply() -> void: # supply for what you destroy, supply depots, found defences stay on the map, flares drop by themselves
	g.S.prog = true; g.S.size = 1; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(1); g.set_process(false); var F = g.fort; F.auto[0] = false; F.auto[1] = false; var w := _flat(); g._origin(w.x, w.y)
	g.cam.position = Vector3(0, 200, 0); g.sup = [5.0, 5.0]; var tk := _new("tank", 0, 300, -1, 1); tk.extra = false; var me := _new("tank", 0, 0); var pr: int = Map.meta.COST.tank; g.kill(tk, me); ok("half the price of a destroyed tank", absf(g.sup[0] - 5.0 - roundi(pr * .5)) < .3 and g.sup[1] < 5.3 and g.hud.feeds.any(func(f): return "supply" in str(f)), "%.1f for a tank of %d, %s" % [g.sup[0] - 5.0, pr, str(g.hud.feeds)])
	var own := _new("hmv", 20, 0); own.extra = false; g.kill(own, me); ok("nothing for your own", absf(g.sup[0] - 5.0 - roundi(pr * .5)) < .3); var tk2 := _new("hmv", 0, 300, -1, 1); g.sup[1] = 5.0; own = _new("tank", 40, 0); own.extra = false; g.kill(own, tk2); ok("Red earns the same way", g.sup[1] > 5.9, "%.1f" % (g.sup[1] - 5.0)); tk2.alive = false
	# a depot at a flag far from every base
	for id in ["dep1", "kam1"]: if g.tech.WORKS.has(id) or true: g.tech.give(0, id)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.get("isl", false)).reduce(func(a, b): return a if g.sites[0].map(func(s): return Vector2(s.x - a.x, s.z - a.z).length()).min() > g.sites[0].map(func(s): return Vector2(s.x - b.x, s.z - b.z).length()).min() else b); g._origin(P.x, P.z)
	var far: float = g.sites[0].map(func(s): return Vector2(s.x - P.x, s.z - P.z).length()).min(); var kt := _new("kam", 900, 0); kt.pos = g.col.open(kt.pos, 5); kt.ammo[0] = 0; var S: Dictionary = F.post(0, P); F.posts[0][P.n] = S; var q: Vector2 = F.spot(0, "dep", S); ok("room for a depot at the flag", q != Vector2.INF and far > 5000, "%s, the next base is %.0f km away" % [P.n, far / 1000]); var dep: Ent = F.put("dep", 0, q.x, q.y, 0.0, "us", S)
	kt.ord = {}; g.step(.1); var hb: Dictionary = g.tr.home_base(kt); ok("the truck goes to the depot", Vector2(hb.get("x", 0.0) - P.x, hb.get("z", 0.0) - P.z).length() < 700, str(hb.get("n", "")) + " at " + P.n); var t := await upto(300, func(): return kt.ammo[0] > 0); ok("and loads there", t > 60 and kt.ammo[0] == int(kt.w[0].mag), "%.0f s, %d drones" % [t, kt.ammo[0]])
	var hurt := _new("tank", dep.pos.x + 40, dep.pos.z); hurt.ord = g.tr.order_at(hurt.pos.x + Map.ox, hurt.pos.z + Map.oz); hurt.ord.keep = true; hurt.ord.done = 1.0; hurt.goal = hurt.pos; hurt.hp = hurt.d.hp * .4; await sim(20); ok("and mends vehicles", hurt.hp > hurt.d.hp * .45, "%d%%" % int(hurt.hp / hurt.d.hp * 100))
	P.owner = 1; g.step(1.1); g.step(1.1); ok("lost with its flag", not dep.alive)
	# an enemy defence, seen once
	var R: Dictionary = g.sites[1][0]; g._origin(R.x, R.z); var rq: Vector2 = F.spot(1, "aaa", R, "ru"); var gun: Ent = F.put("aaa", 1, rq.x if rq != Vector2.INF else R.x + 500, rq.y if rq != Vector2.INF else R.z + 500, 0.0, "ru", R); g.step(.1); ok("unknown at first", not g.fog.known(gun) and not g.cmd.seen(gun)); g._spot(1.0); ok("still unknown with nobody near", not g.fog.known(gun))
	g.fog.look(gun); ok("nobody sees it", not g.fog.known(gun)); var sc := _new("tank", gun.pos.x + 400, gun.pos.z); for i in 60: g.step(.05)
	ok("found by a tank", g.fog.known(gun)); sc.alive = false; g.match_t += 900; g.step(.05); g._spot(1.0); ok("and never forgotten", g.fog.known(gun) and g.cmd.seen(gun)); var L: Array = g.fog.pack(); g.spotted[0].erase(gun); g.fog.unpack(L); ok("saved", L.size() >= 1 and g.fog.known(gun))
	# flares without a key
	for ty in ["uh60", "heli"]: for mine in ([true, false] if ty == "uh60" else [false]):
		var u: Ent = g.make_unit(ty, 0, Vector3(0, Map.gh(Vector3.ZERO) + 300, 0), 0.0, mine, 1, "us"); u.extra = true; if mine: g.player = u; g.state = "play"
		u.ord = g.tr.order_at(Map.ox, Map.oz); u.goal = u.pos; var n0 := u.flares; var from := _new("aa", 3000, 0, -1, 1); from.w = []; var p: Dictionary = g._proj(g.W.sm2, from, 1, u.pos + Vector3(2600, 0, 0), Vector3(-300, 0, 0), "missile", 60); p.tgt = u; p.mx = 900.0; p.spd = p.vel.length()
		for i in 200: if u.flares == n0 and u.alive and not p.gone and not p.dead: g.step(.05)
		ok("%s drops flares by itself%s" % [u.d.n, ", flown by the player" if mine else ""], u.flares < n0, "%d of %d left, alive %s, missile %.0f m away, gone %s, still after it %s, height %.0f" % [u.flares, n0, u.alive, p.pos.distance_to(u.pos), p.gone or p.dead, p.tgt == u, u.pos.y - Map.gh(u.pos)]); p.gone = true; u.alive = false; from.alive = false; if mine: g.player = null; g.state = "cmd"; g.cmd.enter(true)
func quiet() -> void: # only the bases: every army unit is removed and nobody is replaced
	g.S.size = 1; for e in g.ents: if e.unit and not e.is_player: e.alive = false; if is_instance_valid(e.node): e.node.queue_free() # freed twice crashes the release build
	g.spawn_t = [1e9, 1e9]; g.cmd_t = [[1e9, 1e9], [1e9, 1e9]]; g.step(.05)
func post(ty: String, t: int, p: Vector3) -> Ent: # a unit that holds its position
	p.y = Map.gh(p); var u: Ent = g.make_unit(ty, t, p, 0.0); u.extra = true; u.ord = g.tr.order_at(p.x + Map.ox, p.z + Map.oz); u.ord.done = 1.0; u.goal = p; return u
func drones() -> void: # the rules in scripts/drones.gd
	var D = g.drn; g.S.size = 32; g.S.role = "fight"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(5); g.spawn_sel = at("Aranyaprathet"); await snap("drone_spawn"); ok("deploy screen fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect()))
	g.deploy("fpv"); quiet(); await frames(10); var u: Ent = g.player; var n0: int = g.tr.team_count(0); var tk: Array = g.tickets.duplicate(); var base := u.pos; u.hp = 1e6; await snap("drone_team")
	ok("four drone weapons", u.w.size() == 4 and u.w.all(func(w): return w.k == "drone"), str(u.w.map(func(w): return w.n)))
	ok("launch", g.fire(u, 0, u.pos + Vector3(900, 0, 0), null) and D.fly != null and D.fly.type == "d_fpv"); var f: Ent = D.fly; await frames(50); await snap("drone_fpv"); ok("in flight", f.alive and f.pos.distance_to(base) > 5, "%.0f m" % f.pos.distance_to(base))
	ok("operator stays, one at a time", u.pos.distance_to(base) < 3 and not D.ready(u, u.w[1]) and D.ready(u, u.w[2])); ok("not a unit", g.tr.team_count(0) == n0)
	var foe := post("tank", 1, f.pos + Vector3(300, 0, 0)); D.detonate(f, foe); await frames(3); ok("hit", foe.hp < foe.d.hp and g.shot != null and g.shot.txt != "", g.shot.txt if g.shot else ""); ok("next one after a pause", u.cool[0] > 8 and u.ammo[0] == 5, "%.0f s" % u.cool[0]); await frames(20); await snap("drone_hit"); g.kill(foe, null)
	ok("losing a drone costs no ticket", g.tickets[0] == tk[0]); g.shot = null
	# recon quadcopter: hovers, shows enemies, T returns
	g.fire(u, 3, u.pos + Vector3(1500, 0, 0), null); f = D.fly; ok("quadcopter", f != null and f.type == "d_quad"); foe = post("tank", 1, base + Vector3(2600, 0, 400)); foe.w = []; D.drop(); await sim(75); ok("quadcopter sees far", f.alive and D.known(foe, 0), "%.0f m out" % f.pos.distance_to(base)); D.take(f); g.cam_pitch = -.45; g.cam_yaw = atan2(foe.pos.x - f.pos.x, foe.pos.z - f.pos.z); await frames(20); await snap("drone_quad"); D.drop(); ok("back to the operator", D.fly == null)
	# jammer: radio drones crash, fiber drones do not
	var jm := post("jam", 1, base + Vector3(0, 0, 3000)); D.t = 0; g.step(.05); var lost := [0, 0]
	for i in 24:
		for k in 2:
			var w: Dictionary = u.w[k]; var e: Ent = g.make_unit(w.drone, 0, jm.pos + Vector3(0, 60, -1900), 0, false, 1); e.extra = true; e.own = u; e.wp = w; e.bat = 200; e.tgt = null; e.speed = w.spd; e.fwd = Vector3(0, 0, 1); e.px = {w = w, team = 0, owner = u, pos = e.pos, vel = e.vel, tgt = null, tpt = jm.pos + Vector3(0, 0, 1900), dead = false, gone = false, cos = false, itgt = null, city = null, off = Vector3.ZERO, drone = e}; D.list.append(e); e.set_meta("k", k)
	var mine: Array = D.list.filter(func(e): return e.has_meta("k")); var hp: float = jm.d.hp; jm.hp = 1e9; jm.w = []; jm.cool.clear()
	for i in 700: g.step(.05); if i % 40 == 0: await frames(1)
	for e in mine: if not e.alive: lost[e.get_meta("k")] += 1
	jm.hp = hp; ok("jammer stops radio FPV", lost[0] >= 21, "%d of 24 radio, %d of 24 fiber lost" % lost); ok("fiber cannot be jammed", lost[1] == 0, str(D.stats))
	for e in mine: if e.alive: D.lose(e, "test")
	g.kill(jm, null)
	# hunter against a fiber drone, found by a radar vehicle
	var team := post("fpv", 1, base + Vector3(2500, 0, -500)); team.w = []; var rd := post("dradar", 0, base + Vector3(60, 0, -60)); D.t = 0; g.step(.05); rd.w = [rd.w[1]]; rd.cool = [0.0]; rd.rel = [0.0]; rd.ammo = [4]; D.launch(team, g.W.fiber, base, rd); var fd: Ent = D.list[-1]; ok("fiber drone up", fd.type == "d_fiber"); await sim(4); ok("radar finds it", D.known(fd, 0)); await sim(40); ok("hunter was sent", D.stats.get("d_hunt", [0])[0] > 0, str(D.stats)); g.kill(team, null); g.kill(rd, null)
	# fog: an unseen drone is not drawn
	var spy := post("tank", 1, base + Vector3(6000, 0, 0)); spy.w = []; D.launch(spy, g.W.fpv, spy.pos + Vector3(500, 0, 0), null); fd = D.list[-1]; await sim(2); await frames(3); ok("unseen drone hidden", not D.known(fd, 0) and not fd.node.visible); g.kill(spy, null); await sim(1); ok("no operator, no drone", not fd.alive)
	# kamikaze truck: fires five, reloads only at a base; the camera follows
	g.redeploy(); await frames(2); g.deploy("kam"); await frames(10); u = g.player; await snap("drone_truck"); var eb: Ent = D.enemy_base(u); ok("finds a base", eb != null, "%s %.0f km" % [eb.d.n, eb.pos.distance_to(u.pos) / 1000] if eb else ""); var goal := post("tank", 1, u.pos + Vector3(5000, 0, 2000)); goal.w = []
	for i in 5: u.cool[0] = 0.0; g.fire(u, 0, goal.pos, null)
	ok("five drones", D.list.filter(func(e): return e.type == "d_kam").size() == 5 and u.ammo[0] == 0 and u.rel[0] == INF); g.shot = null; g.cycle_shot(); ok("camera follows", g.shot != null and g.shot.p.has("drone")); await frames(90); await snap("drone_kam"); var hp0: float = goal.hp; await sim(100); ok("arrives and hits", not goal.alive or goal.hp < hp0, str(D.stats)); await frames(30); await snap("drone_kam_hit")
	var home := u.pos; u.pos += Vector3(3000, 0, 0); await sim(50); ok("no reload in the field", u.ammo[0] == 0); var b: Dictionary = g.tr.home_base(u); var bs: Ent = b.structs.filter(func(e): return e.alive and not e.aux)[0]; u.pos = bs.pos + Vector3(60, 0, 60); u.pos.y = Map.gh(u.pos); await sim(65); ok("reload at a base", u.ammo[0] == 5, "%d, alive %s, %.0f m from %s, wait %.0f, hp %d" % [u.ammo[0], u.alive, u.pos.distance_to(bs.pos), bs.d.n, u.wt, u.hp]); u.pos = home
	# missiles and guns stop kamikaze drones: a battery in the way
	ok("can be shot by", g.can_hit(g.W[g.FAC.us.def.aa.w[0]], D.list[0] if not D.list.is_empty() else g.make_unit("d_kam", 1, u.pos, 0, false, 1)) and not g.can_hit(g.W[g.FAC.us.def.aa.w[0]], g.make_unit("d_fpv", 1, u.pos + Vector3(0, 50, 0), 0, false, 1)))
	for e in g.ents: if e.dom == "drone" and e.own == null: e.alive = false; e.node.queue_free()
	# spy drones fly by themselves, and the player can fly one
	g.redeploy(); await frames(2); g.deploy("uav"); g.ops.lift(g.player); await frames(30); ok("fly a spy drone", g.player.alive and g.player.w.is_empty()); await snap("drone_uav"); await sim(5); g.redeploy(); var s: Ent = g.make_unit("uavl", 0, base + Vector3(0, 3000, 0), 0); s.extra = true; g.pick_goal(s); await sim(60); ok("spy drone flies", s.alive and s.pos.y > 2500 and s.goal != Vector3.INF, "%.0f m high" % s.pos.y)
	# commander mode, strict: the truck fires at an ordered base, drives home by itself, loads and stays ready
	g.S.role = "command"; g.start(); quiet(); g.cmd.set_auto(0); var hq: Dictionary = g.sites[0][0]; var kp: Vector3 = Map.local(hq.x, hq.z) + Vector3(900, 0, 0); kp.y = Map.gh(kp); u = g.make_unit("kam", 0, kp, 0); u.extra = true; var k0 := world(u); eb = D.enemy_base(u); u.w[0].rng = 150000.0; g.step(.05)
	if eb == null: eb = g.sites[1][0].structs[0]
	g.cmd.sel = [u]; g.cmd.order(Vector2(eb.pos.x + Map.ox, eb.pos.z + Map.oz), eb); await sim(30); var left: int = u.ammo[0]; ok("truck obeys an attack order", left < 5, "%d left, %.0f km to the target, moved %.0f m, speed %.1f, in weapon range %d, tgt %s" % [left, eb.pos.distance_to(u.pos) / 1000, k0.distance_to(world(u)), u.speed, g.ai_weapon(u, eb, eb.pos.distance_to(u.pos), true, false), u.tgt != null]); u.ammo[0] = 0; u.rel[0] = INF; await sim(240); ok("drives home, reloads and waits for an order", u.alive and u.ammo[0] == 5, "%d loaded, %.0f m driven" % [u.ammo[0], k0.distance_to(world(u))]); g.S.role = "fight"; g.start(); quiet(); await frames(2); base = g.sites[0][0].structs[0].pos; s = g.make_unit("uavl", 0, base + Vector3(0, 3000, 0), 0)
	# save skips drones in the air
	D.launch(s, g.W.quad, base, null); var pk: Dictionary = g.save.pack(); ok("save without drones", pk.ents.all(func(q): return q is Array or not str(q.ty).begins_with("d_"))); g.redeploy()
	# research
	g.S.prog = true; g.start(); await frames(5); ok("locked at first", g.tech.gen(0, "fpv") < 0 and not D.can_use(0, g.W.quad)); g.hud.toggle_tech(); await frames(5); await snap("drone_research"); ok("research fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); g.hud.toggle_tech(); g.S.role = "command"; g.S.prog = false; g.start(); await frames(20); await snap("drone_command"); g.S.role = "fight"
func dronesim() -> void: # duels at every flag at once, to balance attack drones against their counters
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(0); quiet(); g.S.size = 200; Engine.max_fps = 0; var D = g.drn; var P: Array = g.points.duplicate()
	var cases := {"radio, tank alone": ["fpv", "tank"], "radio, tank+jammer": ["fpv", "tank jam"], "radio, tank+infantry": ["fpv", "tank inf inf"], "fiber, tank alone": ["fiber", "tank"], "fiber, tank+jammer": ["fiber", "tank jam"], "fiber, tank+aa": ["fiber", "tank aa"], "fiber, tank+radar": ["fiber", "tank dradar"], "fiber, tank+radar+aa": ["fiber", "tank dradar aa"], "radio, tank+radar": ["fpv", "tank dradar"]}
	var only := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--case="): only = a.substr(7)
	for n in cases:
		if only != "" and not str(cases.keys().find(n)) in only: continue # --case=036 runs cases 0, 3 and 6
		var L := []; D.stats = {}; var c: Array = cases[n]
		for p in P:
			var o: Vector3 = g.ppos(p); var op := post("fpv", 1, o + Vector3(3000, 0, 0)); op.w = [g.W[c[0]]]; op.cool = [0.0]; op.rel = [0.0]; op.ammo = [int(op.w[0].mag)]; op.hp = 1e6; var i := 0; var T: Ent = null; var G := [op]
			for ty in c[1].split(" "):
				var e := post(ty, 0, o + Vector3(0, 0, i * 60)); i += 1
				if ty == "tank": T = e
				else: e.hp = 1e6
			L.append([op, T])
		g.step(.05)
		for i in 1800:
			g.step(.1)
			for q in L: g.spotted[1][q[1]] = g.match_t + 1; q[0].tgt = q[1] if q[1].alive else null; q[0].los = true
			if i % 40 == 0: await get_tree().process_frame
		var dead: int = L.filter(func(q): return not q[1].alive).size(); var tot := 0.0
		for q in L: tot += maxf(0, q[1].hp) / q[1].d.hp if q[1].alive else 0.0
		print("SIM %-24s tanks lost in 3 min %2d of %d, average health %3d%%  %s" % [n, dead, L.size(), 100 * tot / L.size(), D.stats])
		if D.stats.is_empty() or not D.stats.has("d_" + c[0]): print("SIM operators ", L.slice(0, 3).map(func(q): return [q[0].alive, q[0].ammo, q[0].rel, q[0].cool, q[0].los, g.ai_weapon(q[0], q[1], q[0].pos.distance_to(q[1].pos), true), g.live.has(q[0]), D.busy(q[0], q[0].w[0]) != null]), D.list.map(func(e): return [e.type, e.team, e.own.type if e.own else "-"]).slice(0, 5))
		for e in g.ents: if e.unit: e.alive = false; e.node.queue_free()
		D.list.clear(); g.step(.05)
	if only != "" and not "k" in only: return
	D.stats = {}; var hp := {}; var fired := 0; var A := OS.get_cmdline_user_args(); var each := 5; var rl := 0; var nm := 0 # --case=k: one truck load of five against every defended Red base, from 25 km. --each=1 --noreload --nofail show what lets them through
	for a in A: if a.begins_with("--each="): each = int(a.substr(7))
	if "--nofail" in A: D.FUSE_MISS = 0.0
	for b in g.sites[1]:
		var tg: Array = b.structs.filter(func(e): return e.alive and not e.aux)
		if tg.is_empty(): continue
		var o := Vector3(tg[0].pos.x + (25000 if Map.in_bounds(tg[0].pos + Vector3(25000, 0, 0)) else -25000), 0, tg[0].pos.z); var tr2 := post("kamj" if "--jet" in OS.get_cmdline_user_args() else "kam", 0, o); fired += each; hp[tg[0]] = tg[0].hp; if each != 5 or "--only" in A: tr2.w = []; tr2.hp = 1e9
		for i in each: D.launch(tr2, g.udef(0, tr2.type).w[0], tg[0].center(), tg[0]) if false else D.launch(tr2, g.ld.weapons(tr2.type, tr2.fac, tr2.gen, "mix", tr2.d.w)[0], tg[0].center(), tg[0])
	for i in 5000:
		if "--noreload" in A: for e in g.live: if not e.unit: for q in e.w.size(): e.rel[q] = 0.0; e.ammo[q] = int(e.w[q].mag)
		for S in g.sites[1]: # while drones are within 8 km: how often is a defence loading?
			var near: bool = D.list.any(func(e): return e.team == 0 and e.pos.distance_to(Map.local(S.x, S.z)) < 8000); if near: for e in S.structs: if e.aux and e.alive: for q in e.w.size(): if e.w[q].k == "missile": nm += 1; rl += 1 if e.rel[q] > 0 else 0
		g.step(.1); if i % 40 == 0: await get_tree().process_frame
		if D.list.is_empty(): break
	print("SIM missile batteries were reloading %d%% of the time" % (100 * rl / maxi(1, nm)))
	print("SIM kamikaze: %d fired at %d bases, %s, target health %s" % [fired, hp.size(), D.stats, hp.keys().map(func(e): return "%s %d%%" % [e.type, 100 * maxf(0, e.hp) / hp[e]])])
func kamsim() -> void: # do kamikaze drones reach the place they were sent to? Every Red building without its defences, and random places near the flags. --dive=300 --jet
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(4); quiet(); g.cmd.set_auto(0); g.set_process(false); Engine.max_fps = 0; seed(5)
	var A := OS.get_cmdline_user_args(); var ty := "kamj" if "--jet" in A else "kam"; var T := []
	for a in A: if a.begins_with("--dive="): g.drn.DIVE["d_" + ty] = float(a.substr(7))
	for S in g.sites[1]: for b in S.structs: if b.aux: b.out = true
	for S in g.sites[1]: for b in S.structs: if b.alive and not b.aux: T.append([Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz), b])
	for P in g.points: for i in 3: var q := Vector2(P.x, P.z) + Vector2.from_angle(randf() * TAU) * randf_range(300, 3000); if Map.height(q.x, q.y) > 1.5: T.append([q, null])
	var R := {}
	for q in T:
		g._origin(q[0].x, q[0].y); var b: Ent = q[1]; var to: Vector3 = b.center() if b != null else Map.local(q[0].x, q[0].y); if b == null: to.y = Map.stand(to) + 1.2
		var from: Vector3 = to + Vector3(sin(q[0].x), 0, cos(q[0].x)) * 3500; from.y = Map.ghw(from); var o: Ent = g.make_unit(ty, 0, from, atan2(to.x - from.x, to.z - from.z)); o.extra = true; o.aim_yaw = o.yaw; g.live.clear(); if b != null: g.live.append(b)
		if not g.drn.launch(o, o.w[0], to, b): continue
		var D: Ent = g.drn.list[-1]; var s := 0.0; var h0: float = b.hp if b != null else 0.0
		while D.alive and s < 120: g.drn.step(D, .05); s += .05
		var gap := Vector2(D.pos.x - to.x, D.pos.z - to.z).length(); var k := "building" if b != null else "open place"; if not R.has(k): R[k] = [0, 0, []]
		R[k][0] += 1
		if (b.hp < h0 if b != null else gap < 12): R[k][1] += 1
		else: R[k][2].append(roundi(gap))
		o.alive = false; o.node.queue_free(); if b != null: b.hp = b.d.hp
		if R[k][0] % 8 == 0: await get_tree().process_frame
	for k in R: print("SIM %s, dive %.0f m, %s: %d of %d arrive, the others end this far off: %s" % [ty, g.drn.DIVE["d_" + ty], k, R[k][1], R[k][0], R[k][2]])
func mixed() -> void: # a side with all three arsenals, and small air forces in the Cold War
	g.S.fb = "mix"; g.S.fr = "mix"; g.S.size = 48; g.S.role = "fight"; g.S.mode = "capture"; g.hud.menu.show(); await frames(3); await snap("mix_menu"); ok("menu fits", g.hud.menu.get_combined_minimum_size().y <= g.hud.size.y, str(g.hud.menu.get_combined_minimum_size())); g.hud.menu.hide(); g.start(); await frames(5)
	var both: Array = [0, 1].map(func(t): return g.FACS.map(func(f): return g.live.filter(func(e): return e.unit and e.team == t and e.fac == f).size())); ok("units from all countries", both.all(func(L): return L.min() > 3), str(both)); ok("bases from all countries", g.FACS.all(func(f): return g.live.any(func(e): return not e.unit and e.fac == f)))
	g.spawn_sel = at("Aranyaprathet")
	for f in g.FACS: g.view[0] = f; g.deploy("tank"); await frames(4); ok("deploy " + f, g.player.fac == f and g.player.d.n == g.FAC[f].def.tank.n, g.player.d.n); g.redeploy(); await frames(2)
	g.view[0] = "cn"; g.hud.show_spawn(); await frames(5); await snap("mix_spawn"); ok("deploy screen fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_rect()), str(g.hud.spawn_box.get_rect()))
	g.deploy("hmv"); await frames(3); ok("squad of the same country", g.player.cargo.all(func(c): return c.fac == "cn")); g.redeploy()
	g.S.role = "command"; g.S.prog = true; g.S.start = 40; g.start(); await frames(20); var T = g.tech; await snap("mix_command"); ok("panel fits", g.cmd.panel.get_rect().end.y <= g.hud.size.y, str(g.cmd.panel.get_rect()))
	for id in ["uh601", "heli1", "jet1", "bomber1", "tank1"]: T.give(0, id)
	for e in g.ents.duplicate(): if e.unit and e.alive and e.team == 0 and not e.extra: g.kill(e, null)
	await frames(3); g.sup = [600.0, 600.0]; var m: int = T.air_max(0)
	for i in 400: g.sup[0] = 600.0; g.ai_spawn(0)
	var air := func() -> int: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 0 and e.type in T.AIR).size()
	ok("small air force in the Cold War", air.call() <= m and air.call() > 0, "%d of %d, limit %d units" % [air.call(), m, T.limit(0)]); var n0: int = air.call(); g.cmd.buy("jet"); ok("cannot buy more", air.call() == n0); T.give(0, "jet2"); ok("modern jets lift the limit", T.air_max(0) > 999)
	g.hud.toggle_tech(); await frames(5); await snap("mix_research"); ok("research fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); g.hud.toggle_tech(); g.S.prog = false; g.S.fb = "us"; g.S.fr = "ru"
func posts() -> void: # defences against ground forces, the watchtower, intruders, warnings of incoming fire. Cases 0 to 4 can run at the same time
	var C := _case(); g.S.size = 32; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = true; g.S.start = 20; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.cmd.set_auto(0); var F = g.fort; F.auto = [false, false]; g.tech.auto = [false, false]; g.sup = [500.0, 0.0]
	for id in g.tech.WORKS: for f in g.FACS: g.tech.done[0][f + ":" + id] = true
	if C in [-1, 0]: await _posts_build()
	if C in [-1, 1]: await _posts_shoot()
	if C in [-1, 2]: await _posts_tower()
	if C in [-1, 3]: await _posts_guard()
	if C in [-1, 4]: await _posts_warn()
func _posts_build() -> void:
	var F = g.fort; var base: Dictionary = g.sites[0][0]; var flag: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; var n := {}
	for ty in ["mgp", "atgm", "mort", "rkp", "wtow"]:
		for S in [base, F.post(0, flag)]:
			g.sup[0] = 500.0; var k := 0
			for i in 8: var p: Vector2 = F.spot(0, ty, S); if p != Vector2.INF and F.start(0, ty, p.x, p.y): k += 1
			n["%s %s" % [ty, "flag" if S.has("post") else "base"]] = k
	ok("their own limits", n["mgp base"] == 6 and n["mgp flag"] == 3 and n["atgm base"] == 4 and n["atgm flag"] == 2 and n["mort base"] == 4 and n["rkp base"] == 2 and n["rkp flag"] == 0 and n["wtow base"] == 1 and n["wtow flag"] == 1, str(n)); ok("they are not air defences", F.used(base) == 0)
	await sim(125); ok("all built", F.jobs.is_empty() and F.built(base).size() == 17, str(F.built(base).size()))
	g.hud.fort.toggle(); await frames(4); g.hud.fort.show(base); await frames(8); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.fort.box.get_rect()), str(g.hud.fort.box.get_rect())); await snap("posts_window"); g.hud.fort.toggle()
	g.hud.toggle_tech(); await frames(4); ok("so does the research window", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); await snap("posts_tech"); g.hud.toggle_tech()
	var d: Dictionary = g.save.pack(); ok("saved", str(d.forts.built).contains("rkp"))
	F.auto[1] = true; for id in g.tech.WORKS: g.tech.give(1, id)
	for i in 400: F.fund[1] = 900.0; g.sup[1] = 600.0; F.t += 5; F.now = 1.0; F.update(.05); for x in F.jobs: x.left = 0.0
	var K := {}; for S in F.places(1): for e in F.built(S): K[e.type] = K.get(e.type, 0) + 1
	ok("the enemy builds them too", ["mgp", "atgm", "mort", "rkp", "wtow"].all(func(t): return K.get(t, 0) > 0), str(K))
func _place(ty: String, f: String, p: Vector2) -> Ent: var S: Dictionary = g.sites[0][0]; var e: Ent = g.fort.put(ty, 0, p.x, p.y, 0.0, f, S); g.live.append(e); return e
func _foe(ty: String, w: Vector2, gen := 1) -> Ent: var e: Ent = g.make_unit(ty, 1, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0, false, gen); e.extra = true; e.w = []; e.ord = g.tr.order_at(w.x, w.y); g.live.append(e); return e
func _flat() -> Vector2: # the most level open ground in our own country, looking south
	var b: Dictionary = g.sites[0][0]; var best := Vector2(b.x, b.z + 5000); var bs := 1e18
	for i in 3000:
		var p := Vector2(b.x, b.z) + Vector2.from_angle(randf() * TAU) * randf_range(4000, 40000); var h := Map.height(p.x, p.y); if h < 3 or Map.river(p.x, p.y) != Map.NONE or not Map.in_bounds(Map.local(p.x, p.y + 5000)): continue
		var worst := 0.0
		for r in range(100, 4600, 200): var q := Map.height(p.x, p.y + r); worst = maxf(worst, (q - h) * (1.0 if r < 2200 else .3)); worst = maxf(worst, (h - q) * .4 if q > 1.5 else 99.0); if worst > bs: break
		if worst < bs and [900, 1500, 2100].all(func(r): return Map.los(Map.local(p.x, p.y, h + 2.5), Map.local(p.x, p.y + r, Map.height(p.x, p.y + r) + 2.5))): bs = worst; best = p # nothing small in the way either
	print("ground within %.1f m" % bs); return best
func _posts_shoot() -> void:
	var sum := 0.0; var sum_r := 0.0; var w := _flat(); g._origin(w.x, w.y); g.set_process(false)
	for f in g.FACS:
		for q in [["mgp", "hmv", 900], ["mgp", "tank", 900], ["atgm", "tank", 2100], ["mort", "tank", 3000], ["mort", "hmv", 2000], ["mort", "hmv", 4500], ["rkp", "tank", 4500]]:
			var e := _place(q[0], f, w); var t := _foe(q[1], w + Vector2(0, q[2])); var s := 0.0
			if q[0] == "mgp": while not g.eye(e, t) and t.pos.z - e.pos.z > 300: var c := w + Vector2(0, t.pos.z - e.pos.z - 50); t.pos = Map.local(c.x, c.y, Map.height(c.x, c.y))
			var hp0 := t.hp; var first := -1.0; var far := 0.0; var top := 0.0
			while s < 100 and t.alive:
				g.spotted[0][t] = g.match_t + 9; g.step(.05); s += .05; t.pos.x = Map.local(w.x, w.y).x; t.vel = Vector3.ZERO
				for p in g.projs: if p.owner == e: top = maxf(top, p.pos.y - e.pos.y)
				if first < 0 and t.hp < hp0: first = s
			var hurt: float = 100 * (1 - maxf(t.hp, 0) / t.d.hp); ok("%s %s against %s at %d m" % [f, q[0], q[1], q[2]], hurt > {mgp = 3.0 if q[1] == "tank" else 45.0, atgm = 45.0, mort = -1.0, rkp = -1.0}[q[0]], "%d%% lost in %.0f s, first hit after %.0f s, highest %d m" % [hurt, s, first, top])
			if q[0] == "mort": sum += hurt
			if q[0] == "rkp": sum_r += hurt
			if q[0] == "mort" and f == "us" and q[1] == "tank": g.cam.position = e.pos + Vector3(5, 3, 7); g.cam.look_at(e.pos + Vector3(0, 1, 0)); await snap("posts_mortar")
			g._origin(w.x, w.y); g.fort._gone(e); t.alive = false; g.live.erase(t); g.ents.erase(t); t.node.queue_free(); for p in g.projs: p.dead = true
			await frames(1)
	ok("rockets hit", sum_r > 15, "%d%% in three salvos" % sum_r); ok("mortars hit", sum > 60, "%d%% in nine shoots" % sum)
	g.set_process(true)
func _posts_tower() -> void:
	var w := _flat(); g._origin(w.x, w.y); g.set_process(false); var e := _place("wtow", "us", w); var L: Array = g.live.filter(func(u): return u.team == 0 and u != e); for u in L: g.live.erase(u)
	var sees := func(ty: String, d: float) -> bool:
		var n := 0
		for i in 12:
			var a := TAU * i / 12; var p: Vector2 = w + Vector2(cos(a), sin(a)) * d; if Map.height(p.x, p.y) < 1 or not Map.in_bounds(Map.local(p.x, p.y)): continue
			var t := _foe(ty, p); if t.cls == "air": t.pos.y += 400
			if g.eye_.tower(e, t): n += 1
			g.live.erase(t); g.ents.erase(t); t.alive = false; t.node.queue_free()
		return n > 0
	ok("vehicles at 15 km", sees.call("tank", 15000.0)); ok("cars at 15 km", sees.call("hmv", 15000.0)); ok("not at 21 km", not sees.call("tank", 21000.0)); ok("soldiers at 6 km", sees.call("inf", 6000.0)); ok("not at 9 km", not sees.call("inf", 9000.0)); ok("helicopters at 20 km", sees.call("heli", 20000.0))
	var t := _foe("tank", w + Vector2(0, 4500)); spot_(60)
	ok("the side sees it", g.spotted[0].get(t, 0.0) >= g.match_t and g.fog.contacts.has(t)); g.spotted[0].clear(); e.out = true; spot_(60)
	ok("not when it is out of action", g.spotted[0].get(t, 0.0) < g.match_t); g.cam.position = e.pos + Vector3(24, 16, 30); g.cam.look_at(e.pos + Vector3(0, 12, 0)); await snap("posts_tower"); g.live.append_array(L); g.set_process(true)
func _posts_guard() -> void:
	var G = g.grd; var w := _flat(); g._origin(w.x, w.y); g.set_process(false); for u in g.live.duplicate(): if u.unit: g.live.erase(u); g.ents.erase(u); u.alive = false; u.node.queue_free()
	var U := []; for i in 6: var u: Ent = g.make_unit("tank", 0, Map.local(w.x + i * 25, w.y, Map.height(w.x + i * 25, w.y)), 0.0, false, 1); g.live.append(u); U.append(u)
	var t := _foe("tank", w + Vector2(0, 3000)); t.hp = 1e6; g.cmd.set_auto(1); ok("inside our country", G.home(0, t.pos)); G.look(0); ok("nobody goes before it is seen", G.sent(0, t) == 0)
	g.spotted[0][t] = g.match_t + 99; U[0].ord = g.tr.order_at(w.x, w.y); G.look(0); ok("two tanks go", G.sent(0, t) == 2, G.last); ok("orders come first", not U[0].ord.get("guard", false)); G.look(0); ok("not more", G.sent(0, t) == 2)
	var u: Ent = U.filter(func(q): return q.ord.get("guard", false))[0]; var d0 := u.pos.distance_to(t.pos); for i in 400: g.step(.05); g.spotted[0][t] = g.match_t + 9; if i % 40 == 0: await frames(1)
	ok("it drives there or shoots", u.pos.distance_to(t.pos) < d0 - 30 or t.hp < 1e6, "%d m closer, %d damage" % [d0 - u.pos.distance_to(t.pos), 1e6 - t.hp]); g.cmd.set_auto(0); G.look(0); ok("Strict: nobody", G.sent(0, t) == 0); g.cmd.set_auto(1); G.look(0); ok("again", G.sent(0, t) == 2)
	g.kill(t, null); G.look(0); ok("free again when it is dead", not g.live.any(func(q): return q.ord.get("guard", false))); g.set_process(true)
func _posts_warn() -> void:
	var E = g.eye_; var w := _flat(); g._origin(w.x, w.y); g.set_process(false); var r := _place("rds", "us", w); g.step(.6); var lch: Ent = g.make_unit("mlrs", 1, Map.local(w.x, w.y + 12000, Map.height(w.x, w.y + 12000)), PI, false, 0); lch.extra = true; lch.ord = g.tr.order_at(w.x, w.y + 12000); g.live.append(lch)
	var s := 0.0; E.last = ""; while s < 90 and not "INCOMING" in E.last: g.fire(lch, 0, r.pos + Vector3(80, 0, 0), null); lch.up_t = 5; lch.aim_yaw = PI; g.step(.05); s += .05
	ok("rockets are reported", "INCOMING rockets" in E.last, "%s after %.0f s" % [E.last, s]); g.live.erase(lch); g.projs.clear(); g.threats = []; g.alm.told = []; E.last = ""
	var far: Dictionary = g._proj(g.W.tomahawk if g.W.has("tomahawk") else g.W.toma, lch, 1, r.pos + Vector3(0, 300, 6000), Vector3(200, 0, 0), "missile", 60); far.tpt = r.pos + Vector3(40000, 0, 6000); g.step(.6); g.step(.6); ok("not what flies past", E.last == "", E.last)
	var k: Ent = null; for f in g.FACS: if g.FAC[f].def.has("d_kam"): k = g.make_unit("d_kam", 1, r.pos + Vector3(9000, 200, 0), 0.0, false, 1, f); break
	if k != null: ok("a kamikaze drone at 9 km", E.range_of(k) > 9000 and E.sees(r, k))
	g.set_process(true)
func forts() -> void: # base defences: research, placing, limits, upgrades, flags, saving, the AI
	g.S.prog = true; g.S.size = 64; g.S.start = 10; g.S.mode = "capture"; g.S.role = "fight"; g.S.fb = "ru"; g.S.fr = "us"; g.hud.menu.hide(); g.start(); await frames(10); var F = g.fort; var T = g.tech; F.auto[0] = false; F.auto[1] = false
	var types := func(S: Dictionary) -> Array: return S.structs.filter(func(e): return e.alive).map(func(e): return e.type)
	var all := func(tm: int) -> int: return F.places(tm).reduce(func(n, S): return n + F.built(S).size(), 0)
	ok("bases start without defences", not g.ents.any(func(e): return e.type in ["sam", "ciws", "pd", "abm"]) and g.ents.any(func(e): return e.type == "radar")); g.step(1.1); var rad: Ent = g.near_st(0, "radar", Vector3.ZERO); ok("basic radar", rad.see == F.BASIC, str(rad.see))
	var base: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; var ab: Ent = base.structs.filter(func(e): return e.type == "air")[0]; g._origin(base.x, base.z); g.sup[0] = 500.0
	var gun: Vector2 = F.spot(0, "aaa", base); ok("locked at first", gun == Vector2.INF and not F.start(0, "aaa", base.x + 300, base.z + 300) and F.known(0, "rdo")); for id in ["gun1", "msl1"]: T.give(0, id)
	for i in 20: # one with room around it, because the click below is only as exact as the map
		gun = F.spot(0, "aaa", base); if [Vector2(9, 0), Vector2(-9, 0), Vector2(0, 9), Vector2(0, -9)].all(func(o): return F.why(0, "aaa", gun.x + o.x, gun.y + o.y) == ""): break
	ok("finds a place", gun != Vector2.INF and F.why(0, "aaa", gun.x, gun.y) == "", str(gun - Vector2(base.x, base.z)))
	var wrong := {}; var rw: Vector3 = g.rep.world(ab, Vector3(300, 0, -400)); wrong.runway = F.why(0, "aaa", rw.x + Map.ox, rw.z + Map.oz); var hall: Vector3 = ab.pos; wrong.building = F.why(0, "aaa", hall.x + Map.ox, hall.z + Map.oz); wrong.far = F.why(0, "aaa", base.x + 9000, base.z); var port: Ent = g.near_st(0, "port", Vector3.ZERO); wrong.sea = F.why(0, "aaa", port.site.x, port.site.z + 900); wrong.sea2 = F.why(0, "aaa", port.site.x + 900, port.site.z)
	var own: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; wrong.flag = F.why(0, "abm", own.x + 60, own.z); ok("refuses bad places", wrong.values().all(func(s): return s != ""), str(wrong))
	# through the window
	var V = g.hud.fort; V.toggle(); V.show(base); await frames(4); await snap("fort_window"); ok("window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), "%s in %s" % [V.box.get_rect(), g.hud.size]); var s0: float = g.sup[0]; var units: int = g.tr.team_count(0); var tick0: Array = g.tickets.duplicate()
	V.arm("aaa"); var at: Vector2 = V.map.get_global_transform() * V.at(gun.x, gun.y); move(at, Vector2.ZERO); await frames(3); await snap("fort_ghost"); mouse(at, MOUSE_BUTTON_LEFT, true); mouse(at, MOUSE_BUTTON_LEFT, false); await frames(2)
	ok("bought with a click", F.jobs.size() == 1 and absf(s0 - g.sup[0] - F.price("aaa")) < .5 and F.price("aaa") == 14, "%d jobs, paid %.1f, %s, %.1f m off, map %s" % [F.jobs.size(), s0 - g.sup[0], g.hud.msg_s, V.spot(V.mouse).distance_to(gun), V.map.size]); await sim(20); await frames(3); await snap("fort_building"); V.toggle(); var j: Dictionary = F.jobs[0] if not F.jobs.is_empty() else {}; if j.is_empty(): return
	var see := func(n: String, p: Vector3, off: Vector3) -> void: g.set_process(false); g.hud.hide(); g.cam.position = p + off; g.cam.look_at(p + Vector3(0, 1.5, 0)); await ground(); await snap(n); g.hud.show(); g.set_process(true)
	if shots != "": await see.call("fort_site", j.node.position, Vector3(11, 7, 13))
	await sim(50); var a: Ent = F.built(base)[0] if not F.built(base).is_empty() else null; ok("built", a != null and a.type == "aaa" and a.aux and not a.unit and g.live.has(a)); if a == null: return
	ok("not a unit, no tickets", g.tr.team_count(0) <= maxi(units, T.limit(0)) and types.call(base).has("aaa"))
	# what they do
	var foe: Ent = g.make_unit("heli", 1, a.pos + Vector3(700, 160, 300), 0, false, 0, "us"); foe.extra = true; var hp0: float = foe.hp; g.spotted[0][foe] = 1e9; a.hp = 1e6 # or it sometimes loses
	for i in 200: foe.pos = a.pos + Vector3(700, 160, 300); foe.vel = Vector3.ZERO; g.step(.05)
	if shots != "": await see.call("fort_gun", a.pos, Vector3(6, 4, 8))
	ok("the gun shoots at aircraft", not foe.alive or foe.hp < hp0, "%.0f of %.0f, elevation %.2f" % [foe.hp, hp0, a.aim_pitch]); if foe.alive: g.kill(foe, null)
	var mp: Vector2 = F.spot(0, "msl", base); ok("place for a missile battery", mp != Vector2.INF); g.sup[0] = 500.0; F.start(0, "msl", mp.x, mp.y); await sim(92); var b: Ent = F.built(base)[-1]; ok("missile battery", b.type == "msl" and b.site == base)
	var jet: Ent = g.make_unit("jet", 1, b.pos + Vector3(9000, 1500, 0), 0, false, 1, "us"); jet.extra = true; jet.flares = 0; jet.d = jet.d.duplicate(); jet.d.ew = 0.0; jet.d.minSpd = .1; jet.d.maxSpd = .1; hp0 = jet.hp; a.hp = 1e6; b.hp = 1e6; var fired := 0
	for i in 1600:
		jet.pos = b.pos + Vector3(9000, 1500, 0); jet.vel = Vector3.ZERO; g.spotted[0][jet] = 1e9; g.step(.05); fired = maxi(fired, g.projs.filter(func(p): return p.owner == b).size())
		if not jet.alive or jet.hp < hp0: break
	if shots != "": await see.call("fort_msl", b.pos, Vector3(10, 6, 12))
	ok("the battery hits a jet at 9 km", fired > 0 and (not jet.alive or jet.hp < hp0), "%d fired" % fired); if jet.alive: g.kill(jet, null)
	# upgrade in place; nothing the jet fired may still be on its way
	for p in g.projs: p.dead = true
	a.hp = a.d.hp; b.hp = b.d.hp; a.hits = []; b.hits = []; a.out = false; b.out = false
	T.give(0, "gun2"); g.sup[0] = 500.0; var pos: Vector3 = Vector3(a.pos.x + Map.ox, 0, a.pos.z + Map.oz); ok("can be replaced", F.ups(0, a) == ["ciws"] and F.price("ciws", a) == 19 and F.start(0, "ciws", 0, 0, a, a.fac), "%s %d, alive %s, hp %.0f, supply %.0f, jobs %d, feed %s" % [F.ups(0, a), F.price("ciws", a), a.alive, a.hp, g.sup[0], F.jobs.size(), g.hud.feeds.filter(func(x): return x != null).map(func(x): return x.slice(0, 5))]); await sim(5); ok("works until then", a.alive and F.used(base) == 2); await sim(75)
	var cw: Ent = F.built(base).filter(func(e): return e.type == "ciws")[0]; ok("replaced", not a.alive and Vector2(cw.pos.x + Map.ox - pos.x, cw.pos.z + Map.oz - pos.z).length() < 1 and not is_instance_valid(a.node) and F.built(base).size() == 2); var i0: int = g.intc[0]; cw.hp = 1e6
	for i in 14: var m: Dictionary = g._proj(g.W.hellfire, null, 1, cw.pos + Vector3(2300, 500, i * 5), Vector3(-300, -60, 0), "missile", 30); m.tpt = cw.pos; m.spd = 300.0; m.mx = 300.0; m.turn = 1.0; await sim(2)
	await sim(4); cw.hp = cw.d.hp; cw.out = false; ok("the new gun stops missiles", g.intc[0] > i0, "%d of 14, gun %s out %s, %d threats, %d missiles, %s" % [g.intc[0] - i0, cw.alive, cw.out, g.threats.size(), g.projs.size(), g.projs.slice(0, 3).map(func(p): return [p.pos - cw.pos, p.vel, p.dead, p.gone, p.life])])
	# radar and jammer
	T.give(0, "rad2"); T.give(0, "jms2"); g.sup[0] = 500.0; for ty in ["rdn", "jmst"]: var p: Vector2 = F.spot(0, ty, base); F.start(0, ty, p.x, p.y)
	await sim(92); ok("radar and jammer stand", types.call(base).has("rdn") and types.call(base).has("jmst")); ok("base radars got better", rad.see == F.SEE.radar)
	var rd: Ent = F.built(base).filter(func(e): return e.type == "rdn")[0]; var jm: Ent = F.built(base).filter(func(e): return e.type == "jmst")[0]; await sim(.5); var q := {pos = jm.pos + Vector3(200, 50, 0), team = 1}
	ok("jams around the base", g.drn.jams[0].has(jm) and maxf(0, 1 - 200 / Map.meta.JAM.r) > .8 and g.drn.jam_known(1, q.pos)); ok("finds drones", g.drn.cued(0, rd.pos + Vector3(8000, 0, 0)) and not g.drn.cued(0, rd.pos + Vector3(9500, 0, 0)))
	if shots != "":
		await see.call("fort_radar", rd.pos, Vector3(12, 7, 13)); await see.call("fort_jammer", jm.pos, Vector3(11, 8, 14)); V.toggle(); V.show(base); V.pick = cw; V.t = 0; await frames(4); await snap("fort_pick"); V.toggle()
	# research centres: more projects at once
	T.auto[0] = false; T.run[0] = {}; T.queue[0] = []; T.give(0, "tank1"); for id in ["rkt", "sat"]: T.give(0, id)
	for id in ["spg1", "ship1", "x", "uh601"]: T.add(0, id)
	g.sup[0] = 600.0; for i in 6: g.step(.05)
	ok("one project at a time", T.slots(0) == 1 and T.run[0].keys() == ["ru:spg1"], str(T.run[0])); var use0: int = F.used(base); var lp: Vector2 = F.spot(0, "lab", base); var sl: float = g.sup[0]; ok("place for a research centre", lp != Vector2.INF and F.start(0, "lab", lp.x, lp.y) and absf(sl - g.sup[0] - F.price("lab")) < .1, "%d supply" % F.price("lab"))
	ok("not at a flag, takes no place of a defence", F.used(base) == use0 and F.why(0, "lab", own.x + 60, own.z).contains("base"), F.why(0, "lab", own.x + 60, own.z)); await sim(182); var lab: Ent = F.built(base)[-1]; g.sup[0] = 600.0; for i in 6: g.step(.05)
	ok("a second project runs", lab.type == "lab" and lab.aux and not lab.unit and T.slots(0) == 2 and T.run[0].size() == 2, str(T.run[0])); ok("the building is solid", not Map.meta.BOX.ru.lab.is_empty() and not g.col.room(lab.pos, 2.0)); T.drop(0, "uh601"); for id in ["spg1", "ship1", "x", "uh601"]: T.add(0, id)
	var l2: Vector2 = F.spot(0, "lab", base); g.sup[0] = 600.0; F.start(0, "lab", l2.x, l2.y); ok("two at most", F.why(0, "lab", l2.x + 120, l2.y).contains("most")); await sim(1); for x in F.jobs: x.left = 0.0
	g.step(.05); for i in 6: g.sup[0] = 600.0; g.step(.05)
	ok("three projects at once", T.slots(0) == 3 and T.run[0].size() == 3, T.status()); var act: Array = T.active(0); var third: String = act[-1]
	g.hud.toggle_tech(); await frames(25); await snap("lab_three"); g.damage(lab, lab.d.hp * .6, null, lab.pos, g.W.mk84); var rest: float = T.run[0][third]; for i in 40: g.sup[0] = 600.0; g.step(.05)
	ok("a damaged one stops the last, nothing is lost", lab.alive and lab.out and T.slots(0) == 2 and T.active(0).size() == 2 and absf(T.run[0][third] - rest) < .2 and T.run[0].size() == 3, "%s, %.1f of %.1f" % [T.active(0), T.run[0].get(third, -1), rest]); await frames(25); await snap("lab_waiting"); g.hud.toggle_tech()
	lab.hp = lab.d.hp; lab.out = false; lab.hits = []; rest = T.run[0][third]; for i in 20: g.step(.05)
	ok("and goes on after the repair", T.run[0][third] < rest - .5)
	if shots != "": await see.call("fort_lab", lab.pos, Vector3(20, 11, 24).rotated(Vector3.UP, lab.yaw))
	V.toggle(); V.show(base); V.pick = lab; V.t = 0; await frames(4); await snap("lab_window"); ok("window still fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), "%s in %s" % [V.box.get_rect(), g.hud.size]); V.toggle()
	var tk0: Array = g.tickets.duplicate(); var l3: Ent = F.built(base).filter(func(e): return e.type == "lab")[-1]; g.kill(l3, null); ok("a lost one costs no tickets and no progress", g.tickets == tk0 and T.slots(0) == 2 and T.run[0].size() == 3 and F.why(0, "lab", l2.x + 90, l2.y) != "You have 2 research centres already, the most there can be")
	# limit and money back
	for i in 12: g.sup[0] = 500.0; var p: Vector2 = F.spot(0, "aaa", base); if p == Vector2.INF: break
	else: F.start(0, "aaa", p.x, p.y)
	ok("no more than six guns", F.count(base, "aaa") == 6 and F.why(0, "aaa", gun.x + 60, gun.y).contains("has 6 of these already"), "%d, %s" % [F.used(base), F.why(0, "aaa", gun.x + 60, gun.y)]); g.sup[0] = 0.0; var n0: int = F.jobs.size(); F.cancel(F.jobs[-1]); ok("money back", absf(g.sup[0] - 14) < .5 and F.jobs.size() == n0 - 1, str(g.sup[0])); var sup1: float = g.sup[0]
	if not cw.alive: cw = F.built(base).filter(func(e): return F.air(e.type))[0] # the enemy got it first
	var bn: int = F.built(base).size(); var cn = cw.node; F.sell(cw); ok("taken down", F.built(base).size() == bn - 1 and g.sup[0] > sup1 and (not is_instance_valid(cn) or cn.is_queued_for_deletion()))
	# a flag
	g.sup[0] = 500.0; var fp: Vector2 = F.spot(0, "aaa", F.post(0, own)); ok("place at a flag", fp != Vector2.INF, "%s %s" % [own.n, F.why(0, "aaa", own.x + 80, own.z + 80)]); F.start(0, "aaa", fp.x, fp.y); await sim(62); var ps: Dictionary = F.posts[0].get(own.n, {}); ok("defence at a flag", not ps.is_empty() and F.built(ps).size() == 1 and g.sites[0].size() == 5); var fe: Ent = F.built(ps)[0]; g.damage(fe, fe.d.hp * .6, null, fe.pos, g.W.mk84); ok("out of action when damaged", fe.out)
	V.toggle(); V.show(ps); await frames(4); await snap("fort_flag"); V.toggle()
	# save and load
	var sum := func() -> String: return str(F.places(0).map(func(S): return [S.n, F.built(S).map(func(e): return [e.type, e.fac, roundi(e.pos.x + Map.ox), roundi(e.pos.z + Map.oz), roundi(e.hp), e.out, e.hits.size()])])) + str(F.jobs.map(func(x): return [x.ty, x.t, x.S.n, roundi(x.left), x.old != null])) + str(F.auto)
	var s1: String = sum.call(); ok("save", g.save.write(("test_f%d" % OS.get_process_id()))); g.start(); await frames(3); ok("new match is empty", all.call(0) == 0 and F.jobs.is_empty()); g.save.load_game(("test_f%d" % OS.get_process_id())); await frames(3); ok("the same after loading", sum.call() == s1 and s1.contains("aaa"), "" if sum.call() == s1 else sum.call() + "\n" + s1)
	var old: Dictionary = g.save.read(("test_f%d" % OS.get_process_id())); old.erase("forts"); var fl := FileAccess.open(g.save.path(("test_f%d" % OS.get_process_id())), FileAccess.WRITE); fl.store_var(old); fl.close(); g.S.prog = true; g.save.load_game(("test_f%d" % OS.get_process_id())); ok("a game saved before 0.9 keeps its defences", g.ents.any(func(e): return e.type == "ciws")); DirAccess.remove_absolute(g.save.path(("test_f%d" % OS.get_process_id()))); g.start(); await frames(3); F.auto[0] = false; F.auto[1] = false
	# lost with the flag
	T.give(0, "gun1"); own = g.points.filter(func(p): return p.owner == 0)[0]; g.sup[0] = 500.0; fp = F.spot(0, "aaa", F.post(0, own)); F.start(0, "aaa", fp.x, fp.y); await sim(62); fe = F.built(F.posts[0][own.n])[0]; tick0 = g.tickets.duplicate(); own.owner = 1; g.fort.update(.05); ok("lost with the flag", not fe.alive and F.posts[0].is_empty() and g.tickets == tick0, "%s %s" % [tick0, g.tickets]); own.owner = 0
	# the AI builds a research centre once it has done some research
	T.done[1] = {}; T.auto[1] = true; F.auto[1] = true; for id in T.TREE.keys().slice(0, 9): T.give(1, id)
	F.t = 5.0; g.sup[1] = 600.0; ok("the AI wants a research centre", F.saves(1) and T.saving(1), "%d done" % T.count(1)); F.think(1); ok("and builds it", F.jobs.any(func(x): return x.t == 1 and x.ty == "lab") and not F.saves(1), str(F.jobs.map(func(x): return [x.t, x.ty, x.S.n])))
	for x in F.jobs.duplicate(): if x.t == 1: F._forget(x)
	# the AI builds, and upgrades later
	F.auto[1] = true; T.done[1] = {}; T.give(1, "gun1"); T.give(1, "msl1"); for i in 200: F.fund[1] = 900.0; g.sup[1] = 600.0; F.t += 5; F.now = 1.0; F.update(.05); for x in F.jobs: x.left = 0.0
	var kinds := {}; for S in F.places(1): for e in F.built(S): kinds[e.type] = kinds.get(e.type, 0) + 1
	ok("no research centres yet", not kinds.has("lab")); ok("the AI builds what it knows", kinds.get("aaa", 0) > 4 and kinds.get("msl", 0) > 4 and kinds.get("rdo", 0) > 1 and not kinds.has("ciws"), str(kinds)); for id in T.WORKS: T.give(1, id)
	for i in 400: F.fund[1] = 900.0; g.sup[1] = 600.0; F.t += 5; F.now = 1.0; F.update(.05); for x in F.jobs: x.left = 0.0
	kinds = {}; for S in F.places(1): for e in F.built(S): kinds[e.type] = kinds.get(e.type, 0) + 1
	ok("and modernizes it", kinds.get("ciws", 0) > 4 and kinds.get("aaa", 0) < 4 and kinds.has("abm") and F.places(1).all(func(S): return F.items().keys().all(func(q): return not F.items()[q].has("cap") or F.count(S, q) <= F.cap(S, q))), str(kinds)); g.step(.05); g.step(.05)
	if shots != "":
		for q2 in [[g.sites[1][1], "a"], [g.sites[1][4], "b"], [F.posts[1].values()[0], "c"]]:
			var S: Dictionary = q2[0]; g._origin(S.x, S.z); g.step(.05); var L: Array = F.built(S); var e: Ent = L[0]; await see.call("fort_enemy_" + q2[1], e.pos, Vector3(60, 35, 70)); await see.call("fort_near_" + q2[1], L[-1].pos, Vector3(13, 6, 15))
	g.S.prog = false; g.start(); ok("a full modern army has everything", g.ents.any(func(e): return e.type == "abm") and not F.on()); g.S.fb = "us"; g.S.fr = "ru"
func saving() -> void: # save, change everything, load, compare
	g.S.prog = true; g.S.size = 48; g.S.start = 24; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "ru"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); await frames(5); var T = g.tech; T.add(0, "spg1"); g.sup[0] = 200.0; await sim(30)
	var C = g.cmd; C.set_auto(1); C.sel = g.live.filter(C.selectable).slice(0, 3); C.order(Vector2(C.x + 4000, C.z)); g.kill(g.sites[1][2].structs[0], null); g.points[9].owner = 0; g.points[9].prog = 1.0; T.give(1, "tank1"); g.make_unit("tank", 1, g.near_st(1, "hq", Vector3.ZERO).pos + Vector3(200, 0, 0), 0); g.step(.05)
	var sum := func() -> Dictionary: return {units = g.ents.filter(func(e): return e.unit and e.alive).map(func(e): return "%s %s %d %d %d %.1f %s %d" % [e.type, e.fac, e.gen, e.team, e.hp, e.yaw, e.ord.is_empty(), e.cargo.size()]), dead = g.ents.filter(func(e): return not e.unit and not e.alive).size(), flags = g.points.map(func(p): return p.owner), tech = str(T.pack()), t = snappedf(g.match_t, .1), tickets = g.tickets.duplicate(), sup = roundi(g.sup[0]), auto = C.auto}
	var where := func() -> Array: return g.ents.filter(func(e): return e.unit and e.alive).map(func(e): return world(e))
	var a: Dictionary = sum.call(); var pa: Array = where.call(); ok("write", g.save.write("test%d" % OS.get_process_id())); var ms := Time.get_ticks_msec(); g.save.write("test%d" % OS.get_process_id()); print("saving takes ", Time.get_ticks_msec() - ms, " ms")
	g.S.fb = "us"; g.S.role = "fight"; g.start(); await frames(5); ms = Time.get_ticks_msec(); ok("read", g.save.load_game("test%d" % OS.get_process_id())); print("loading takes ", Time.get_ticks_msec() - ms, " ms"); var b: Dictionary = sum.call(); var pb: Array = where.call(); ok("same places", pa.size() == pb.size() and range(pa.size()).all(func(i): return pa[i].distance_to(pb[i]) < 3))
	for q in a: ok("same " + q, str(a[q]) == str(b[q]), str(b[q]).left(90) if q != "units" else "%d and %d, differing %s" % [a[q].size(), b[q].size(), range(mini(a[q].size(), b[q].size())).filter(func(i): return a[q][i] != b[q][i]).map(func(i): return [a[q][i], b[q][i]]).slice(0, 3)])
	ok("commander again", g.state == "cmd" and g.S.fb == "ru"); await sim(10); await frames(10); await snap("save_loaded"); ok("deployment screen gone", not g.hud.spawn_box.visible); ok("research goes on", T.run[0].size() == 1)
	# as one unit, riding in a vehicle
	g.S.role = "fight"; g.start(); await frames(5); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("inf"); await frames(5); var v: Ent = g.make_unit("hmv", 0, g.player.pos + Vector3(8, 0, 0), 0); g.step(.05); g.tr.board(g.player, v); T.pts = 33.0; g.cam_yaw = 1.0; g.save.write("test%d" % OS.get_process_id()); g.start(); await frames(3)
	g.hud.load_save("test%d" % OS.get_process_id()); await frames(5); await snap("save_paused"); ok("back in the vehicle, paused", get_tree().paused and g.state == "play" and g.player.type == "inf" and g.player.in_v != null and g.player.in_v.type == "hmv" and is_equal_approx(T.pts, 33) and is_equal_approx(g.cam_yaw, 1)); g.hud.toggle_pause(); await frames(5); g.tr.player_board(); ok("get out", g.player.in_v == null)
	g.S.mode = "hunt"; ok("not in missile hunt", not g.save.can()); g.S.mode = "capture"; DirAccess.remove_absolute(g.save.path("test%d" % OS.get_process_id()))
	g.hud.to_menu(); await frames(5); await snap("menu_again"); g.hud.show_saves(); await frames(3); await snap("saves"); g.hud.saves_box.hide(); g.S.prog = false

func techsim() -> void: # AI against AI with progression, faster than real time: used to tune the pace. --secs= real seconds, --size= most units, --modern = no progression
	g.S.prog = not "--modern" in OS.get_cmdline_user_args(); g.S.size = big; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); g.tech.auto[0] = true; g.fort.auto[0] = true; var T = g.tech; var kinds := func(t: int) -> int: return T.TREE.keys().filter(func(id): return T.STRIKES.has(id) and T.has(t, id) or T.any(t, id)).size()
	var secs := 55; var t0 := Time.get_ticks_msec(); var next := 0.0; Engine.max_fps = 0; var seen := {}
	for a in OS.get_cmdline_user_args(): if a.begins_with("--secs="): secs = int(a.substr(7))
	while Time.get_ticks_msec() - t0 < secs * 1000 and g.state != "end":
		for i in 20: if g.state != "end": g.step(.1)
		for t in 2: for s in g.sites[t]: for e in s.structs: if e.shut: seen[e.site.n + " " + e.type + " closed"] = seen.get(e.site.n + " " + e.type + " closed", 0) + 1
		if g.match_t >= next:
			next += 600; var fk := {}
			for t in 2: for S in g.fort.places(t): for e in g.fort.built(S): fk["%d %s" % [t, e.type]] = fk.get("%d %s" % [t, e.type], 0) + 1
			print("%3d min  flags %d/%d  units %d of %d / %d of %d  research %d/%d  supply %d/%d  tickets %s" % [g.match_t / 60, T.flags(0), T.flags(1), g.tr.team_count(0), T.limit(0), g.tr.team_count(1), T.limit(1), kinds.call(0), kinds.call(1), g.sup[0], g.sup[1], g.tickets], "  by country ", range(2).map(func(t): return g.FACS.map(func(f): return T.done[t].keys().filter(func(p): return T.land(p) == f).size() - 3)), " lanes ", [T.slots(0), T.slots(1)], "  forts ", fk, " down ", g.intc)
		await frames(1)
	var lost := [[], []]; var broken := 0
	for t in 2: for s in g.sites[t]: for e in s.structs:
		if not e.alive: lost[t].append(e.type)
		if e.out: broken += 1
	print(" min  base damage: lost %s, out of action now %d, closed %s" % [lost, broken, seen])
	ok("progression simulation", not g.S.prog or T.done[0].size() > 3 and T.done[1].size() > 3, "%s after %d min, tickets %s" % [g.state, g.match_t / 60, g.tickets])
func collsim() -> void: # AI against AI faster than real time: who gets stuck, which aircraft crash. Also runs without collide.gd. --size= --secs= (match) --seed= --fac=
	var secs := 600; var sd := 1; var col = g.get("col")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--secs="): secs = int(a.substr(7))
		if a.begins_with("--seed="): sd = int(a.substr(7))
	seed(sd); g.S.mode = "capture"; g.S.size = big; g.S.role = "command"; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); g.set_process(false)
	var air := {}; var low := 0; var lost := 0; var gone := {}; var was := {}; var windows := 0; var stuck := 0; var way := 0.0; var where := {}; var us := 0; var n := 0; var kills := 0; var known := {}; var again := {}; var long := 0; var crash := 0
	for i in secs * 20:
		var t0 := Time.get_ticks_usec(); g.step(.05); us += Time.get_ticks_usec() - t0; n += 1
		for e in g.live: if e.cls == "air" and e.dom != "drone": air[e] = e.pos.y - Map.ghw(e.pos)
		for e in air.keys():
			if e.alive: continue
			lost += 1; low += 1 if air[e] < 40 else 0
			if col != null and col.stats.crash > crash: crash += 1; if "--where" in OS.get_cmdline_user_args(): print("crash ", e.type, " %.0f m up, %.0f m/s, what %d, goal %.0f m away, %s" % [air[e], e.vel.length() * 4, col.hs, Vector2(e.goal.x - e.pos.x, e.goal.z - e.pos.z).length(), e.ai if "ai" in e else ""])
			air.erase(e)
		if i % 400 == 399:
			var now := {}
			for e in g.live: if e.unit and e.dom == "ground": now[e] = world(e)
			for e in now:
				if not was.has(e): continue
				var d: float = now[e].distance_to(was[e]); way += d; windows += 1
				if d < 6 and e.tgt == null and e.far == null and e.goal != Vector3.INF and Vector2(e.goal.x - e.pos.x, e.goal.z - e.pos.z).length() > 40 and not e.type in ["kam", "fpv"]:
					stuck += 1; again[e] = again.get(e, 0) + 1; if again[e] == 3: long += 1; where[e.type] = where.get(e.type, 0) + 1; if "--where" in OS.get_cmdline_user_args(): print("stuck ", e.type, " ", world(e).round(), " goal ", Vector2(e.goal.x + Map.ox, e.goal.z + Map.oz).round(), " yaw %.2f h %.1f" % [e.yaw, Map.gh(e.pos)], " road ", e.pi < e.path.size())
				else: again.erase(e)
			was = now
		if i % 40 == 0: await frames(1)
	print("SIM seed %d, %d s, %d per side: %.2f ms a step · ground units: %d of %d windows of 20 s without moving (%.2f%%), %d stood a minute, %.1f km each hour · aircraft lost %d, below 40 m %d · units lost %s · collisions %s · %s" % [sd, secs, big, us / 1000.0 / n, stuck, windows, 100.0 * stuck / maxi(1, windows), long, way / maxi(1, windows) * .18, lost, low, g.tickets, col.stats if col != null else {}, where])

func temples() -> void: # the Khmer temples of temple.gd: 0 rules, 1 Preah Vihear, 2 Ta Muen Thom, 3 Phanom Rung (pictures), 4 maps and menu, 5 frame time, 6 damage, 11-16 pictures of the other temples, 17 their marks on the maps
	g.S.prog = false; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); var W = g.world.temple; var K = g.col; var A: Array = Map.meta.TEMPLES; var which := _case();
	if which == 4: # close maps, and the picture behind the menu
		g.set_process(true); g.S.role = "fight"; g.start(); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank"); g.player.hp = 1e9; await frames(5); await tap(KEY_M); await frames(4); var U = g.guide
		for i in 3: for z in [1100.0 if i == 0 else 420.0, 180.0]:
			U.view = Vector3(A[i].x - 20 * int(i == 0), A[i].z - (330 if i == 0 and z > 500 else 60 if i == 0 else 0), z); await frames(90)
			await snap("temple_map%d_%d" % [i, z])
		ok("maps drawn", W.marks.size() >= 6, str(W.marks.size())); await tap(KEY_M); g.state = "menu"; g.cine = 2.4; await frames(150)
		g.hud.get_parent().visible = false; await frames(2); await snap("temple_menu"); return
	if which == 17: # golden marks: on the map of a soldier, of the commander and in the corner; a click takes the temple as the marker
		g.set_process(true); g.S.role = "fight"; g.start(); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank"); g.player.hp = 1e9; await frames(5); await tap(KEY_M); await frames(4); var U = g.guide
		for q in [[8, 200000.0, "south"], [3, 60000.0, "pass"], [3, 2500.0, "three"], [8, 1700.0, "chhmar"], [8, 420.0, "chhmar2"], [6, 330.0, "tam"], [7, 420.0, "sdok"], [5, 90.0, "krabey"]]:
			var s: Vector2 = W.spot(A[q[0]]); U.view = Vector3(s.x, s.y, q[1]); await frames(80); await snap("temple_mark_" + q[2])
		for T in A: # from far enough away that flags or neighbours do not get the click
			var s: Vector2 = W.spot(T); U.view = Vector3(s.x, s.y, 9000.0); U._hold(); U.mark = {}; U._click(U.frame().get_center() + (s - Vector2(U.view.x, U.view.y)) * U.frame().size.x / U.view.z); ok("a click on the mark of %s" % T.n, U.mark.get("n", "") == T.n and Vector2(U.mark.x, U.mark.z).distance_to(s) < 1, str(U.mark))
		U.view = Vector3(0, 0, Map.full); U._hold(); await frames(20); await snap("temple_mark_all"); await tap(KEY_M); await tap(KEY_K); ok("the autopilot goes there", g.guide.on or not g.guide.mark.is_empty(), str(g.guide.mark)); await frames(20); await snap("temple_mark_hud")
		g.S.role = "command"; g.start(); await frames(5); g.cmd.set_big(true); g.cmd.vc = W.spot(A[3]); g.cmd.vspan = 150000.0; await frames(60); await snap("temple_mark_cmd"); return
	if which == 5: # milliseconds per frame with a temple in view and with it hidden; run it alone
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
		g.hud.get_parent().visible = false; g.cmd.visible = false
		for q in [["Phanom Rung", 2, -10.0, 0.0, 70.0], ["Preah Vihear", 0, -20.0, -78.0, 90.0], ["Ta Muen Thom", 1, 0.0, 0.0, 60.0], ["Muang Tam", 6, -12.0, 30.0, 80.0], ["Banteay Chhmar", 8, 60.0, 33.0, 120.0]]:
			var T: Dictionary = A[q[1]]; g._origin(T.x, T.z); var c := Map.local(T.x + q[2], T.z + q[3], 0); c.y = Map.gh(c) + 4; g.cam.position = c + Vector3(q[4], q[4] * .35, q[4] * .5); g.cam.look_at(c); await settle(160)
			var ms := []; for on in [true, false]:
				W.visible = on; await frames(20); var t0 := Time.get_ticks_usec(); await frames(200); ms.append((Time.get_ticks_usec() - t0) / 200000.0)
			W.visible = true; print("SIM %s: %.2f ms with the temple, %.2f without" % [q[0], ms[0], ms[1]]); ok("a temple costs little", ms[0] - ms[1] < 4.0, "%.2f ms" % (ms[0] - ms[1]))
		return
	if which == 6: # pictures of what bombs and shells leave
		g.opt.v.temple = true; g.set_process(true); g.cmd.visible = false; var w: Dictionary = Map.meta.W.jdam
		for V in [["pr", 2, -10.0, 0.0, Vector3(62, 34, 58), [[[31, 20, 3], 2], [[-18, 0, 17], 2], [[0, 0, 6], 1], [[10, -31, 3], 1]]], ["pv", 0, -20.0, -88.0, Vector3(48, 26, -66), [[[-20, -142, 4], 1], [[-34, -96, 2], 2], [[-4, -40, 4], 2]]], ["g5", 0, -20.0, -588.0, Vector3(16, 6, -22), [[[-13, -594, 2], 1]]], ["bc", 8, 142.0, 33.0, Vector3(40, 15, 24), [[[142, 44, 6], 2], [[144, 68, 2], 2]]]]:
			var T: Dictionary = A[V[1]]; g._origin(T.x, T.z); var c := Map.local(T.x + V[2], T.z + V[3], 0); c.y = Map.gh(c) + 3; g.cmd.look(T.x + V[2], T.z + V[3]); g.set_process(false); g.hud.get_parent().visible = false; g.cam.position = c + V[4]; g.cam.look_at(c); await settle(120); await snap("temple_hit_%s0" % V[0])
			g.cam.position.y += 3000.0 # no dust in the pictures
			for h in V[5]:
				for n in h[1]: var p := Map.local(T.x + h[0][0] + n * 3, T.z + h[0][1] + n * 2, 0); p.y = Map.gh(p) + h[0][2]; W.hit(p, w.dmg * .8, w.splash * .6, true)
			g.cam.position.y -= 3000.0; await settle(40); await snap("temple_hit_" + V[0]); g.cam.position = c + V[4] * .42; g.cam.position.y = maxf(g.cam.position.y, Map.gh(g.cam.position) + 3); g.cam.look_at(c); await settle(5); await snap("temple_hit_%s2" % V[0])
		ok("broken", W.pack().parts.size() >= 3, str(W.pack().parts.keys())); return
	if which != 0:
		var T: Dictionary = A[which - 1 if which < 4 else which - 8]; g._origin(T.x, T.z); g.hud.get_parent().visible = false; g.cmd.visible = false; g.cam.fov = 55.0
		var P: Array = [[[-20, -28, 75, 150, 38], [-20, -30, 30, 172, 9], [-20, -78, 60, 215, 26], [-20, -142, 70, 200, 24], [-20, -292, 42, 205, 12], [-20, -588, 30, 200, 9], [-20, -665, 70, 170, 14], [-20, -240, 60, 178, 9], [-20, -300, 620, 120, 210], [-20, -588, 14, 160, 2.2]], [[0, 0, 75, 25, 34], [0, 0, 60, 160, 26], [0, 30, 38, 5, 8], [6, 0, 24, 30, 6], [0, 0, 420, 40, 120]], [[-10, 0, 105, 60, 46], [-10, 0, 80, 235, 34], [56, 0, 48, 70, 12], [100, 0, 70, 80, 14], [225, 0, 70, 95, 14], [0, 0, 32, 75, 7], [-18, 0, 40, 130, 16], [60, 0, 520, 70, 130], [-10, 0, 4000, 60, 700]], [], [], [], [], [], [], [], [[0, 0, 55, 60, 26], [0, 0, 40, 120, 12], [10, 0, 9, 80, 1.7]], [[0, 0, 34, 130, 12], [0, 0, 26, 60, 5]], [[0, 0, 34, 70, 9], [0, 0, 20, 110, 3], [0, 0, 160, 200, 40], [0, 0, 500, 150, 160]], [[-12, 30, 125, 75, 60], [-12, 30, 95, 100, 14], [15, 24, 26, 80, 4], [-12, 30, 60, 230, 20], [30, 60, 30, 130, 8], [-12, 30, 520, 90, 160]], [[-18, 17, 110, 70, 50], [-18, 17, 60, 100, 12], [90, 17, 60, 80, 5], [-20, 17, 34, 40, 6], [-18, 17, 70, 210, 30], [-18, 17, 500, 60, 150]], [[20, 33, 260, 70, 150], [142, 33, 34, 80, 7], [8, 33, 60, 60, 26], [8, 33, 34, 100, 9], [96, 33, 34, 110, 14], [450, 33, 50, 75, 8], [400, 33, 95, 60, 30], [20, 126, 50, 150, 8], [657, 10, 75, 70, 24], [45, 50, 900, 60, 420], [45, 50, 3500, 80, 800], [0, 33, 16, 250, 2]]][which - 1]
		for i in P.size():
			var q: Array = P[i]; var c := Map.local(T.x + q[0], T.z + q[1], 0); c.y = Map.gh(c) + minf(q[4] * .3, 7.0); var a := deg_to_rad(q[3]); var f := c + Vector3(sin(a), 0, cos(a)) * float(q[2]); f.y = maxf(Map.gh(c), 0) + q[4]; f.y = maxf(f.y, Map.gh(f) + 1.8); g.cam.position = f; g.cam.look_at(c)
			var n := 0; while n < (110 if i == 0 or q[2] > 400 else 12): n += 1; g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000.0); await frames(1)
			await snap("temple%d_%d" % [which, i])
		ok("everything is built", W.parts.filter(func(e): return Vector2(e.x - T.x, e.z - T.z).length() < 900 and e.n == null).is_empty() and W.ways.filter(func(e): return Vector2(e.x - T.x, e.z - T.z).length() < 900 and e.n == null).is_empty())
		g.hud.get_parent().visible = true; g.cmd.visible = true; g.cmd.look(T.x + 40, T.z - 60); for i in 90: g.hud.queue_redraw(); await frames(1)
		await snap("temple%d_cmd" % which); return
	ok("nine temples", A.size() == 9 and W.parts.size() == 46, "%d, %d parts" % [A.size(), W.parts.size()])
	for T in A: # flags stand beside them, inside there is neither a tree nor a house
		var best := 1e9; var P := {}; for p in g.points: var d := Vector2(p.x - T.x, p.z - T.z).length(); if d < best: best = d; P = p
		var near := 1e9; for q in W.parts: near = minf(near, Vector2(q.x - P.x, q.z - P.z).length())
		for q in W.ways: near = minf(near, Vector2(P.x, P.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(P.x, P.z), q.a, q.b)))
		ok("the flag %s stands beside the temple" % P.n, near > 120 and (best < 600 or A.find(T) > 2), "%d m from the nearest building, %d m from the middle" % [near, best])
		var bad := 0; var walls := 0; for i in range(-2, 2): for j in range(-3, 2):
			var k := Vector2i(floori(T.x / 500) + i, floori(T.z / 500) + j); var t = K.tile(k); walls += t.o.size() / 8 - t.nw
			for q in t.nw: for z in T.keep: if absf(t.o[q * 8] + k.x * 500.0 - T.x - z[0]) < z[2] and absf(t.o[q * 8 + 1] + k.y * 500.0 - T.z - z[1]) < z[3]: bad += 1
		ok("no tree or house in " + T.n, bad == 0 and walls > 40, "%d in the way, %d walls" % [bad, walls])
	for q in W.parts: # level ground under every building
		var lo := 1e9; var hi := -1e9; for b in Map.meta.TSOL[q.k].sol: var p := Vector2(b[0], b[1]).rotated(-q.yaw); var h := Map.height(q.x + p.x, q.z + p.y); lo = minf(lo, h); hi = maxf(hi, h)
		ok("level ground under " + q.k, hi - lo < 1.6 and lo > q.y - 1.6, "%.1f to %.1f below" % [q.y - hi, q.y - lo])
	# the other temples: ponds stop everybody, the moat of Banteay Chhmar can be waded through, a causeway is dry, no road runs through walls
	var walk := func(ty: String, i: int, x: float, z: float, yaw: float, sec: float) -> Vector2:
		g._origin(A[i].x, A[i].z); for a in range(-1, 2): for b in range(-1, 2): K.tile(K.at(A[i].x + x + a * 60, A[i].z + z + b * 60))
		var u: Ent = g.make_unit(ty, 0, Map.local(A[i].x + x, A[i].z + z, Map.height(A[i].x + x, A[i].z + z)), yaw); u.extra = true
		for n in int(sec / .05): u.speed = 4.0; u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * 4.0; u.pos += u.vel * .05; u.pos.y = Map.stand(u.pos); u.ct = 0.0; K.ground(u, .05); K.update(.05)
		var e := Vector2(u.pos.x + Map.ox - A[i].x, u.pos.z + Map.oz - A[i].z); g.kill(u, null); return e
	var e1: Vector2 = walk.call("inf", 7, 58.0, 17.5, -PI / 2, 14.0); ok("Sdok Kok Thom: through both gateways into the court", e1.x < 4 and absf(e1.y - 17.5) < 2, str(e1))
	e1 = walk.call("inf", 7, 14.0, 42.0, PI / 2, 5.0); ok("a pond stops a soldier", e1.x < 21.5, str(e1)); e1 = walk.call("inf", 8, 390.0, 120.0, PI / 2, 30.0); ok("through the moat on foot", e1.x > 485, str(e1)); e1 = walk.call("tank", 8, 500.0, 33.0, -PI / 2, 35.0); ok("over the causeway of Banteay Chhmar", e1.x < 380 and absf(e1.y - 33) < 4, str(e1))
	e1 = walk.call("inf", 5, 12.0, 0.0, -PI / 2, 2.6); ok("into Ta Krabey", e1.x < 3.5, str(e1)); e1 = walk.call("tank", 8, 160.0, 80.0, -PI / 2, 9.0); ok("the gallery stops a tank", e1.x > 140, str(e1))
	var B: Dictionary = A[8]; for q in B.water: var h := Map.height(B.x + q[0], B.z + q[1]); ok("water in the moat", q[4] > h + .5 and q[4] < h + 1.3, "%.1f over %.1f" % [q[4], h])
	for q in W.parts: if q.k not in ["naga", "bc_giants"]: ok("no road through " + q.k, not Map.on_road(q.x, q.z, 8), "%d, %d" % [q.x, q.z])
	# a soldier walks through the gateway of Phanom Rung, along the axis to the hall; a tank does not come through the wall beside it
	var T: Dictionary = A[2]; var axis := func(x: float, z: float) -> Vector3: var p := Map.local(T.x + x, T.z + z, 0); p.y = Map.gh(p); return p
	g._origin(T.x, T.z); var go := func(ty: String, x: float, z: float, yaw: float, spd: float, sec: float) -> Ent:
		var u: Ent = g.make_unit(ty, 0, axis.call(x, z), yaw); u.extra = true
		for i in int(sec / .05): u.speed = spd; u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * spd; u.pos += u.vel * .05; u.pos.y = Map.stand(u.pos); u.ct = 0.0; K.ground(u, .05); K.update(.05)
		return u
	for k in [K.at(T.x, T.z), K.at(T.x + 60, T.z), K.at(T.x + 30, T.z - 40), K.at(T.x + 30, T.z + 30)]: K.tile(k)
	var s: Ent = go.call("inf", 60.0, 0.0, -PI / 2, 4.0, 13.0); ok("a soldier walks through the gateway into the court", s.pos.x + Map.ox - T.x < 22 and absf(s.pos.z + Map.oz - T.z) < 1.5, "%.1f, %.1f" % [s.pos.x + Map.ox - T.x, s.pos.z + Map.oz - T.z])
	var t2: Ent = go.call("tank", 60.0, 20.0, -PI / 2, 8.0, 5.0); ok("a tank stops at the gallery", t2.pos.x + Map.ox - T.x > 33, "%.1f" % (t2.pos.x + Map.ox - T.x))
	# shells: the wall stops them, the doorway does not; nothing falls down
	var hit := func(z: float) -> Vector3: var a: Vector3 = axis.call(60.0, z) + Vector3(0, 1.6, 0); var b: Vector3 = axis.call(26.0, z) + Vector3(0, 1.6, 0); return K.shot({owner = null, team = 1, w = {k = "shell"}}, a, b, Map.gh(b))
	ok("a wall stops a shell", hit.call(20.0) != Vector3.INF); ok("it flies through an open gateway", hit.call(0.0) == Vector3.INF, str(hit.call(0.0)))
	var w: Dictionary = Map.meta.W.jdam; for i in 6: K.blast({w = w, pos = axis.call(30.0, 20.0)}); ok("bombs do not bring a temple down", K.gone.get(K.at(T.x + 30, T.z + 20), {}).keys().all(func(i): return i < K.tile(K.at(T.x + 30, T.z + 20)).nw) and hit.call(20.0) != Vector3.INF)
	# with the setting on: walls break, the breach lets shells and a tank through, a save keeps it, a new match repairs it
	g.opt.v.temple = true; var wait := func() -> void: for i in 60: K.update(.05); await get_tree().process_frame
	var q: Dictionary = W.parts.filter(func(e): return e.k == "pr_main")[0]; for i in 2: W.hit(hit.call(20.0), 330.0, 1.0, false)
	ok("two tank rounds are not enough", hit.call(20.0) != Vector3.INF and q.cut.count(99.0) == q.cut.size()); W.hit(hit.call(20.0), 330.0, 1.0, false); await wait.call(); ok("the third breaks a hole", hit.call(20.0) == Vector3.INF or hit.call(20.0).x < axis.call(34.0, 0.0).x + .5, str(q.cut.size() - q.cut.count(99.0)))
	for i in 5: K.blast({w = w, pos = axis.call(33.0 - i * 2, 20.0 + i % 2)}); await wait.call()
	t2 = go.call("tank", 60.0, 20.0, -PI / 2, 8.0, 5.0); ok("a tank drives through the breach", t2.pos.x + Map.ox - T.x < 30, "%.1f" % (t2.pos.x + Map.ox - T.x))
	var pk: Dictionary = str_to_var(var_to_str(W.pack())); var c0: PackedFloat32Array = q.cut.duplicate(); W.clear(); ok("a new match repairs it", q.cut.is_empty() and hit.call(20.0) == Vector3.INF or K.tile(K.at(T.x + 30, T.z + 20)) != null and hit.call(20.0) != Vector3.INF); W.unpack(pk); ok("a save keeps the damage", q.cut == c0); W.unpack({}); ok("old saves", q.cut.is_empty())
	for on in [false, true]: # a real tank with real shells
		g.opt.v.temple = on; var gun: Ent = _mine("tank", Vector2(T.x + 100, T.z + 20)); gun.yaw = -PI / 2; var shots := 0
		for i in 900:
			gun.pos = axis.call(100.0, 20.0); gun.yaw = -PI / 2; if i % 60 == 0 and shots < 6: gun.rel[0] = 0.0; gun.cool[0] = 0.0; gun.ammo[0] = maxi(gun.ammo[0], 1); shots += int(g.fire(gun, 0, axis.call(33.8, 20.0) + Vector3(0, 2.5, 0), null)) # it stands 10 m lower: a lower aim hits the edge of the terrace
			g.step(.02)
		var n: int = q.cut.size() - q.cut.count(99.0) if not q.cut.is_empty() else 0; ok("six shells of a tank %s" % ("break the wall" if on else "do nothing when the setting is off"), shots >= 5 and (n > 0) == on, "%d shells, %d squares" % [shots, n]); g.kill(gun, null)
	W.clear(); var post: Dictionary = W.ways.filter(func(e): return e.a.distance_to(Vector2(T.x, T.z)) < 400 and not e.posts.is_empty())[0]; W.hit(post.posts[9] - Vector3(Map.ox, 0, Map.oz), 700.0, 14.0, true); ok("posts fall", post.gone.has(9) and post.gone.size() < 12, str(post.gone.size())); W.clear(); g.opt.v.temple = false
	for k in [K.at(T.x, T.z), K.at(T.x + 60, T.z), K.at(T.x + 30, T.z - 40), K.at(T.x + 30, T.z + 30)]: K.tile(k)
	ok("helicopters keep above the tower", K.roof(axis.call(-18.0, 0.0)) > Map.gh(axis.call(-18.0, 0.0)) + 20, "%.0f m" % (K.roof(axis.call(-18.0, 0.0)) - Map.gh(axis.call(-18.0, 0.0))))
	ok("a doorway has room for a soldier, a wall has not", K.room(axis.call(34.0, 0.0), .5) and not K.room(axis.call(33.8, 20.0), .5))
	# vehicles and soldiers drive from the flag across the avenue and around the temple by themselves
	var U := []; for i in 6: U.append(_mine(["tank", "hmv", "inf"][i % 3], Vector2(T.x + 120 + i * 14, T.z - 90)))
	g.cmd.sel = U; for u in U: u.off = true;
	g.cmd.order(Vector2(T.x + 20, T.z + 110)); var t0 := 0.0
	while t0 < 260 and U.any(func(u): return Vector2(u.pos.x + Map.ox - T.x - 20, u.pos.z + Map.oz - T.z - 110).length() > 80): g.step(.05); t0 += .05
	var far := U.map(func(u): return roundi(Vector2(u.pos.x + Map.ox - T.x - 20, u.pos.z + Map.oz - T.z - 110).length())); ok("units find the way past the avenue and the temple", far.all(func(d): return d < 95), "%s m left after %d s, %d let through" % [far, t0, K.stats.let])
func collide() -> void: # houses, trees, base buildings and wrecks stop what runs into them: scripts/collide.gd
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); quiet(); g.set_process(false); var K = g.col; var cam: Camera3D = g.cam
	var shot := func(n: String, at: Vector3, from: Vector3, fov := 50.0) -> void:
		at.y += Map.gh(at) if at.y < 9 else 0.0; g.hud.get_parent().visible = false; cam.fov = fov; cam.position = at + from; cam.position.y = maxf(cam.position.y, Map.gh(cam.position) + 1); cam.look_at(at); await frames(3); await snap("collide_" + n)
	var drive := func(u: Ent, sec: float, full := 1.0) -> void: # the player's W key
		for i in int(sec / .05): u.speed += (u.d.spd * full - u.speed) * .06; u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * u.speed; g.ground_move(u, .05); K.update(.05)
	var spot := func(want: String) -> Array: # a lonely house, or a wood, near a town: [tile, number, x, z]
		for C in Map.meta.TOWNS:
			for i in range(-6, 7): for j in range(-6, 7):
				var k := Vector2i(floori(C.x / 500.0) + i, floori(C.z / 500.0) + j); if Map.cell(k.x * 500.0 + 250, k.y * 500.0 + 250) & 16 == 0: continue
				var t = K.tile(k)
				for q in t.o.size() / 8:
					var x: float = t.o[q * 8] + k.x * 500.0; var z: float = t.o[q * 8 + 1] + k.y * 500.0; if t.o[q * 8] < 60 or t.o[q * 8] > 440 or t.o[q * 8 + 1] < 60 or t.o[q * 8 + 1] > 440: continue
					var o := 0
					for w in t.o.size() / 8: if w != q and Vector2(t.o[w * 8] - t.o[q * 8], t.o[w * 8 + 1] - t.o[q * 8 + 1]).length() < 55 and (want == "house" or t.o[w * 8 + 3] > 0): o += 1
					if o > 0 or absf(Map.height(x, z + 40) - Map.height(x, z - 40)) > 6 or absf(Map.height(x + 40, z) - Map.height(x - 40, z)) > 6 or Map.on_road(x, z, 45): continue
					if (want == "house" and t.o[q * 8 + 3] > 0) or (want == "tree" and q < t.nt and t.o[q * 8 + 4] > 1.1): return [k, q, x, z]
		return []
	# a house
	var H: Array = spot.call("house"); g._origin(H[2], H[3]); var t = K.tile(H[0]); var q: int = H[1] * 8; var hz: float = t.o[q + 3]; var hx: float = t.o[q + 2]; cam.position = Vector3(20, Map.gh(Vector3.ZERO) + 12, -30); await ground()
	var drawn = g.world.deco[H[0]].get_meta("deco"); var X: Transform3D = drawn.x.ho[H[1] - t.nt - t.np]; ok("drawn where it stands", Vector2(X.origin.x + H[0].x * 500 - H[2], X.origin.z + H[0].y * 500 - H[3]).length() < .1)
	var f := Vector3(t.o[q + 5], 0, t.o[q + 4]); var side := Vector3(f.z, 0, -f.x) # across the house, along it
	var u := post("tank", 0, f * -30 + side * 1.0); u.yaw = atan2(f.x, f.z); drive.call(u, 6); u.aim_yaw = u.yaw; g.sync(u, .05); var d := -u.pos.dot(f)
	ok("a tank stops at the wall", d > hz + u.hw and d < hz + 9 and absf(u.pos.dot(side)) < hx + 8, "%.1f m from the middle, wall at %.1f, speed %.1f" % [d, hz, u.speed]); await shot.call("wall", Vector3(u.pos.x, 1.5, u.pos.z) + f * 3, side * 13 - f * 6 + Vector3(0, 5, 0))
	u.pos = f * -30; u.yaw = atan2(f.x, f.z) + .5; u.speed = 0; u.cx = INF; drive.call(u, 9); ok("and slides along it", u.pos.dot(f) > -hz and u.pos.length() > 20, "%.1f m past the wall" % (u.pos.dot(f) + hz)); g.kill(u, null); g.wr.clear(); K._wrecks()
	var s := post("inf", 0, f * -20); s.yaw = atan2(f.x, f.z); drive.call(s, 8); ok("a soldier stops at the wall", -s.pos.dot(f) > hz and -s.pos.dot(f) < hz + 1.5, "%.1f" % -s.pos.dot(f)); s.pos = Vector3(1, 0, 1); s.cx = INF; drive.call(s, .1); ok("nobody stays inside a house", K.room(s.pos, .4)); g.kill(s, null)
	# shells and bombs on the house
	var gun := post("tank", 0, f * -90); gun.yaw = atan2(f.x, f.z); g.sync(gun, .1); var foe := post("tank", 1, f * 60); foe.w = []; g.live.assign(g.ents.filter(func(e): return e.alive)); gun.aim_yaw = gun.yaw; g.sync(gun, .1); g.step(.001)
	var hits: Array = []; g.fire(gun, 0, foe.center(), null); ok("the shell leaves the barrel", g.projs.size() == 1)
	var p: Dictionary = g.projs[0]
	for i in 200: if p.gone: break
	else: g.upd_projs(.01)
	d = -p.pos.dot(f); ok("the shell hits the wall, not the tank behind it", foe.hp == foe.d.hp and d > hz - 1 and d < hz + 2, "%.1f m from the middle" % d); await shot.call("shell", Vector3(0, 2, 0), side * 22 - f * 22 + Vector3(0, 8, 0))
	for i in 4: gun.cool[0] = 0; gun.rel[0] = 0; gun.ammo[0] = 9; g.fire(gun, 0, foe.center(), null); p = g.projs[-1]; for j in 60: g.upd_projs(.01)
	var last: Vector3 = p.pos
	ok("the house falls down, then the shells get through", K.gone.get(H[0], {}).has(H[1]) and foe.hp < foe.d.hp, "%s, %.0f of %.0f, last round ended %v, gone %s" % [K.hurt, foe.hp, foe.d.hp, last, K.gone]); g.fx.hide(); await shot.call("ruin", Vector3(0, 2, 0), side * 16 - f * 16 + Vector3(0, 8, 0)); g.fx.show(); g.kill(foe, null); g.kill(gun, null); g.wr.clear(); K._wrecks()
	# trees
	H = spot.call("tree"); g._origin(H[2], H[3]); cam.position = Vector3(20, Map.gh(Vector3.ZERO) + 12, -30); await ground(); t = K.tile(H[0])
	u = post("tank", 0, Vector3(0, 0, -25)); var c := post("hmv", 0, Vector3(.6, 0, -25)); s = post("inf", 0, Vector3(0, 0, -12)); drive.call(s, 4); ok("a soldier walks between the trees", s.pos.z > 8 and not K.gone.has(H[0]), "%.1f" % s.pos.z); drive.call(c, 1.0); var v0: float = c.speed; var slow := 99.0
	for i in 80: drive.call(c, .05); slow = minf(slow, c.speed)
	ok("a light vehicle is slowed", slow < v0 * .6 and c.pos.z > 0 and not K.gone.get(H[0], {}).has(H[1]), "%.1f to %.1f m/s" % [v0, slow]); g.kill(c, null); g.wr.clear(); K._wrecks()
	for i in 100: drive.call(u, .05); if K.gone.get(H[0], {}).has(H[1]): break
	drive.call(u, .4); g.sync(u, .05)
	await shot.call("falling", Vector3(0, 3, 0), Vector3(-15, 4, -6)); drive.call(u, 1.5); for i in 60: K.update(.05)
	g.sync(u, .05); ok("a tank knocks them over", K.gone.get(H[0], {}).has(H[1]) and u.pos.z > 5, "%d fallen, %.1f m on" % [K.gone.get(H[0], {}).size(), u.pos.z]); await shot.call("fallen", Vector3(0, 2, 0), Vector3(-16, 7, -10))
	# wrecks: a truck goes around, a tank pushes through
	var W := Vector3.INF
	for P in g.points: var w := Vector3(P.x, 0, P.z); if Map.height(P.x, P.z + 30) > 1: W = w; break
	g._origin(W.x, W.z); cam.position = Vector3(20, Map.gh(Vector3.ZERO) + 12, -30); await ground(); g.kill(u, null); g.kill(s, null); g.wr.clear(); var x := post("tank", 1, Vector3.ZERO); g.kill(x, null); K._wrecks(); c = post("hmv", 0, Vector3(0, 0, -25)); drive.call(c, 5, .5); ok("a wreck stops a truck", c.pos.z < -4, "%.1f" % c.pos.z); g.sync(c, .1); g.fx.hide(); await shot.call("wreck", Vector3(0, 1, -4), Vector3(12, 5, -8)); g.fx.show(); g.kill(c, null)
	g.wr.list = g.wr.list.filter(func(w): return w.n == x.node); K._wrecks(); u = post("tank", 0, Vector3(0, 0, -20)); drive.call(u, 12); ok("a tank pushes it away", u.pos.z > -2 and x.node.position.length() > 2, "tank %.1f, wreck moved %.1f m" % [u.pos.z, x.node.position.length()])
	g.wr.clear(); x = post("tank", 1, Vector3.ZERO); g.kill(x, null); K._wrecks(); c = post("hmv", 0, Vector3(0, 0, -40)); c.ord = g.tr.order_at(W.x, W.z + 40); c.goal = Vector3(0, 0, 40); c.w = []; for i in 300: g.step(.05)
	ok("an AI truck drives around it", c.pos.z > 20, "%.1f" % c.pos.z); g.wr.clear(); g.kill(u, null); g.kill(c, null)
	# an AI tank and a truck cross a town
	var best: Dictionary = {}; var bn := 0
	for C in Map.meta.TOWNS: var n := 0; for i in range(-1, 1): for j in range(-1, 1): var a = K.tile(Vector2i(floori(C.x / 500.0) + i, floori(C.z / 500.0) + j)); n += a.o.size() / 8 - a.nt - a.np
	; if n > bn and [-450, 0, 450].all(func(o): return Map.height(C.x + o, C.z) > 2 and Map.height(C.x, C.z + o) > 2): bn = n; best = C
	g._origin(best.x, best.z); var T := []; var tries := 0
	for a in 8: for ty in ["tank", "hmv", "inf"]:
		var o := Vector3(sin(a * PI / 4), 0, cos(a * PI / 4)) * (420.0 if ty != "inf" else 150.0); o.y = Map.gh(o); if o.y < 1 or Map.gh(-o) < 1: continue
		var e := post(ty, 0, K.open(o, 5)); e.w = []; e.ord = g.tr.order_at(best.x - o.x, best.z - o.z); e.goal = -o; e.goal.y = 0; e.routed = false; T.append([e, -o]); tries += 1
	cam.position = Vector3(0, 90, 0); for i in 1500: g.step(.05); if i % 50 == 0: await frames(1)
	var there := T.filter(func(e): return Vector2(e[0].pos.x - e[1].x, e[0].pos.z - e[1].z).length() < 60).size(); ok("AI units get through a town", there >= tries - 1, "%d of %d arrived, %d houses in %s, let through: %d" % [there, tries, bn, best.n, K.stats.let]); for e in T: g.kill(e[0], null)
	g.wr.clear(); g.wr.list = []
	# base buildings: every one of the enemy's and of our own
	var air: Ent = null; for S in g.sites[1]: for e in S.structs: if e.type == "air": air = e
	g._origin(air.pos.x + Map.ox, air.pos.z + Map.oz); var m := func(px: float, y: float, pz: float) -> Vector3: return air.pos + Vector3(px, y, pz).rotated(Vector3.UP, air.yaw)
	cam.position = m.call(60, 25, -90); await ground(); var hp: float = air.hp; var o: Dictionary = g._proj(g.W.mk84, null, 0, m.call(116, 60, 2), Vector3(0, -60, 0), "bomb", 20); o.g = 9.8; for i in 100: g.upd_projs(.02)
	ok("a bomb on a hangar 116 m from the middle damages the base", air.hp < hp - g.W.mk84.dmg * .9, "%.0f, burst at %.1f m" % [hp - air.hp, o.pos.y - air.pos.y]); ok("on the roof", o.pos.y - air.pos.y > 6)
	hp = air.hp; o = g._proj(g.W.m256, null, 0, m.call(-116, 3, -120), Vector3(0, 0, 1400).rotated(Vector3.UP, air.yaw), "shell", 5); for i in 40: g.upd_projs(.01)
	ok("a tank round into a hangar too", air.hp < hp - 100, "%.0f" % (hp - air.hp)); await shot.call("hangar", m.call(-116, 4, -20) * Vector3(1, 0, 1) + Vector3(0, 4, 0), Vector3(35, 10, -45).rotated(Vector3.UP, air.yaw), 60)
	hp = air.hp; o = g._proj(g.W.m256, null, 1, m.call(-116, 3, -120), Vector3(0, 0, 1400).rotated(Vector3.UP, air.yaw), "shell", 5); for i in 40: g.upd_projs(.01)
	ok("its own shell only stops there", air.hp == hp and o.gone and o.pos.distance_to(m.call(-116, 3, -16)) < 4)
	u = post("tank", 0, m.call(-116, 0, -60)); u.yaw = air.yaw; drive.call(u, 6); var l: Vector3 = (u.pos - air.pos).rotated(Vector3.UP, -air.yaw); ok("a tank stops at the hangar", l.z < -17 and l.z > -26, "%.1f" % l.z); g.sync(u, .1); await shot.call("base", Vector3(u.pos.x, 3, u.pos.z), Vector3(16, 6, -14).rotated(Vector3.UP, air.yaw)); g.kill(u, null); g.wr.clear(); K._wrecks()
	# launchers and point defences between the buildings
	for t2 in 2:
		var ups := 0; var defs := 0; var inc := 0; var bad := []
		for S in g.sites[t2]: for e in S.structs:
			for i in e.w.size():
				var away: Vector3 = e.pos + Vector3(randf_range(-1, 1), .6, randf_range(-1, 1)).normalized() * minf(1500, e.w[i].rng * .8); g.projs.clear(); e.cool[i] = 0; e.rel[i] = 0; e.ammo[i] = 3; var b := post("jet", 1 - t2, away); b.pos = away; g.aim_at(e, away)
				if not g.fire(e, i, away, b if e.w[i].lock != "" else null): b.alive = false; b.node.queue_free(); continue
				o = g.projs[-1]; var from: Vector3 = o.pos; ups += 1; for j in 120: if o.gone: break
				else: g.upd_projs(.02)
				if o.pos.distance_to(from) < 150 and b.hp == b.d.hp: bad.append("%s %s %s" % [S.n, e.type, e.w[i].key]); 
				b.alive = false; b.node.queue_free()
			defs += 1
		ok("launchers of side %d fire over their base" % t2, bad.is_empty() and ups > 10, "%d fired %s" % [ups, bad])
	g.projs.clear(); air.hp = 1e6; g.intc = [0, 0]; g.live.assign(g.ents.filter(func(e): return e.alive)); for i in 12: o = g._proj(g.W.toma, null, 0, m.call(-9000.0 + i * 60, 500, -6000), Vector3(0, 0, 200), "missile", 200); o.turn = 1.1; o.mx = 600.0; o.spd = 200.0; o.tpt = air.pos; o.loft = .05
	for i in 900: g.live.assign(g.ents.filter(func(e): return e.alive)); g.upd_defence(.05); g.upd_projs(.05); if i % 30 == 0: await frames(1)
	ok("point defences still stop missiles", g.intc[1] > 0, "%d of 12" % g.intc[1])
	# aircraft
	air.hp = air.d.hp; var h: Ent = g.make_unit("heli", 0, m.call(0, 6, -80), air.yaw); h.is_player = true; h.vel = Vector3(0, 0, 50).rotated(Vector3.UP, air.yaw); for i in 60: if h.alive: h.vel.x = sin(air.yaw) * 50; h.vel.z = cos(air.yaw) * 50; h.vel.y = 0; g.heli_move(h, .05)
	ok("a helicopter that flies into the hangar crashes", not h.alive); h = g.make_unit("heli", 0, m.call(0, 6, -26), air.yaw); h.is_player = true; for i in 40: if h.alive: h.vel = Vector3(sin(air.yaw), 0, cos(air.yaw)) * 5; g.heli_move(h, .05)
	ok("one that only touches it is badly damaged", h.alive and h.hp < h.d.hp * .8, "%.0f%%" % (100 * h.hp / h.d.hp)); h.pos = m.call(0, 24, 0); h.hp = h.d.hp; for i in 200: h.vel = Vector3(0, -3, 0); g.heli_move(h, .05)
	ok("and it may land on the roof", h.alive and h.hp == h.d.hp and h.pos.y - air.pos.y > 10, "%.1f m up" % (h.pos.y - air.pos.y)); h.is_player = false; h.pos = m.call(0, 12, -150); h.vel = Vector3.ZERO; h.goal = m.call(0, 0, 200); h.gt = 1e9; for i in 400: if h.alive: h.tgt = null; g.ai_heli(h, .05)
	ok("an AI pilot flies over it", h.alive and h.hp == h.d.hp and Vector2(h.pos.x - h.goal.x, h.pos.z - h.goal.z).length() < 90, "%.0f m from its goal" % Vector2(h.pos.x - h.goal.x, h.pos.z - h.goal.z).length()); h.alive = false; h.node.queue_free()
	var j: Ent = g.make_unit("jet", 0, m.call(0, 8, -300), air.yaw); for i in 60: if j.alive: g.fly(j, Vector3(sin(air.yaw), 0, cos(air.yaw)), .02)
	ok("a jet too", not j.alive); g.wr.clear()
	# everybody appears in a free place and can leave
	var tight := []; var n2 := 0
	for t2 in 2: for S in g.spawn_points(t2): for ty in ["tank", "inf", "uh60"]: for i in 12:
		var r: Array = g.spawn_pos(ty, t2, S); n2 += 1; if not K.room(r[0], 3.0 if ty != "inf" else .5, ty == "uh60"): tight.append("%s %s" % [S.n, ty])
	ok("nobody appears inside something", tight.size() <= n2 / 200, "%d places, %d tight %s" % [n2, tight.size(), tight.slice(0, 5)]); tight = []
	for t2 in 2: for S in g.sites[t2]: for ty in ["tank", "uh60"]: var e: Ent = g.make_unit(ty, t2, Map.local(S.x, S.z), 0); for i in 10: var r: Vector3 = g.tr.repair_point(e, S); if not K.room(r, 3.5, ty == "uh60"): tight.append("%s %s" % [S.n, ty])
	ok("repairs are in free places", tight.is_empty(), str(tight)); quiet(); var out := []
	for t2 in 2: for S in g.sites[t2]: for i in 3: var e: Ent = post("tank", t2, Vector3.ZERO); var r: Array = g.spawn_pos("tank", t2, {kind = "site", n = S.n, x = S.x, z = S.z, site = S}); e.pos = r[0]; e.w = []; var to: Dictionary = g._near_flag(S.x, S.z, func(f): return not f.isl)[0]; e.ord = g.tr.order_at(to.x, to.z); e.goal = g.ppos(to); e.routed = false; out.append([e, world(e), S.n])
	for i in 1200: g.step(.05); if i % 50 == 0: await frames(1)
	var left := out.filter(func(e): return world(e[0]).distance_to(e[1]) < 250); ok("tanks leave every base", left.size() <= 1, "%d of %d, let through: %d %s" % [out.size() - left.size(), out.size(), K.stats.let, left.map(func(e): return e[2])])
	# a ship at the pier
	var port: Ent = null; for S in g.sites[0]: for e in S.structs: if e.type == "port": port = e
	g._origin(port.pos.x + Map.ox, port.pos.z + Map.oz); x = g.make_unit("ship", 0, port.pos + Vector3(60, 0, 700).rotated(Vector3.UP, port.yaw), port.yaw + PI); x.pos.y = 0; for i in 1600: x.speed = 12; g.ship_move(x, .05)
	l = (x.pos - port.pos).rotated(Vector3.UP, -port.yaw); ok("a ship stops at the quay", l.z > 100 and l.z < 200, "%.0f m" % l.z); x.pos = port.pos + Vector3(-60, 0, 260).rotated(Vector3.UP, port.yaw); x.yaw = port.yaw - PI / 2; for i in 400: x.speed = 12; g.ship_move(x, .05)
	l = (x.pos - port.pos).rotated(Vector3.UP, -port.yaw); ok("and at a pier", l.x > -110, "%.0f m" % l.x)
	var t0 := Time.get_ticks_usec()
	for i in 40: K._build(Vector2i(-60 + i, -100), K._walls(Vector2i(-60 + i, -100)))
	print("a tile takes %.1f ms on another thread, %d known" % [(Time.get_ticks_usec() - t0) / 40000.0, K.tiles.size()])

# ---------------- takeoff, landing, AWACS, carriers ----------------
func field(t: int, i := 0) -> Ent: return g.ops.bases(t, "")[i]
func hangar(ty: String, b: Ent, f: String, pl := false) -> Ent: # a new aircraft at this base, as the game makes them
	var fac0: String = b.fac; var r: Array = g.ops.place(b.team, g.udef(b.team, ty, 1, f), ty, b.pos, {}, false); if r.is_empty(): return null
	var u: Ent = g.make_unit(ty, b.team, r[0], r[1], pl, 1, f); u.extra = true; g.ops.start(u, r); assert(b.fac == fac0); return u
func air() -> void:
	g.S.mode = "capture"; g.S.size = 4; g.S.start = 4; g.S.side = "th"; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(10); quiet()
	var O = g.ops; var cam: Camera3D = g.cam
	var see := func(n: String, p: Vector3, off: Vector3) -> void:
		cam.position = p + off; cam.position.y = maxf(cam.position.y, Map.ghw(cam.position) + 3); cam.look_at(p); g.world.update(cam.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
		await frames(12); await snap(n)
	g.set_process(false); g.hud.hide()
	# each country's fighter by itself, at a base of its own country's look
	for q in [["jet", "us"], ["jet", "cn"], ["jet", "ru"], ["bomber", "us"], ["uavl", "cn"], ["awacs", "ru"]]:
		var a := field(0); a.fac = "us" if q[1] == "us" else a.fac; g._origin(a.pos.x + Map.ox, a.pos.z + Map.oz); var u := hangar(q[0], a, q[1]); if u == null: ok("place for " + q[0], false); continue
		var y0: float = u.pos.y - a.pos.y - O.gy(u); var hid: bool = not u.gnd; var t := 0.0; var t1 := 0.0; var low := 0.0; var lane := 0.0
		if q[0] != "uavl": g.sync(u, 0); await see.call("air_hangar_%s_%s" % q, u.pos, Vector3(22, 9, 30).rotated(Vector3.UP, a.yaw + PI) * (1.0 if q[0] == "jet" else 2.0))
		while t < 240 and u.alive and not u.op.is_empty():
			g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
			if u.gnd: t1 = t; low = maxf(low, absf(u.pos.y - a.pos.y - O.gy(u) - .13)); lane = maxf(lane, u.speed)
			if absf(t - 25) < .02: g.sync(u, 0); await see.call("air_taxi_%s_%s" % q, u.pos, Vector3(-25, 8, 32).rotated(Vector3.UP, u.yaw) * (1.0 if q[0] == "jet" else 2.0))
			if u.op.get("st", "") == "climb" and u.op.t < .07: g.sync(u, 0); await see.call("air_off_%s_%s" % q, u.pos, Vector3(-30, 6, 45).rotated(Vector3.UP, u.yaw) * (1.0 if q[0] == "jet" else 2.0))
		ok("%s %s takes off by itself" % q, u.alive and not u.gnd and u.op.is_empty() and not hid and absf(y0 - .13) < .1 and low < .05, "%s: airborne after %.0f s, on its own after %.0f s, up to %.0f m/s, start height %.2f, height error %.2f" % [u.d.n, t1, t, lane, y0, low]); if u.alive: g.kill(u, null)
		g.wr.clear(); await sim(.2)
	# six at once
	var b := field(0); var L: Array = []; for i in 6: var u := hangar("jet", b, "us"); if u != null: L.append(u)
	ok("six places at the hangars", L.size() >= (6 if b.fac != "ru" else 6), "%d places, base looks %s" % [L.size(), b.fac]); var t := 0.0; var gap := 1e9; var on := 0; var offs := []; var shot := false
	while t < 420 and L.any(func(u): return u.alive and u.gnd):
		g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
		var G: Array = L.filter(func(u): return u.alive and u.gnd); for i in G.size(): for j in range(i): gap = minf(gap, G[i].pos.distance_to(G[j].pos))
		on = maxi(on, G.filter(func(u): return O.here(u).y < O.HOLD - 12).size()); for u in L: if not u.gnd and not offs.has(u): offs.append(u); u.set_meta("t", t)
		if not shot and t > 45: shot = true; for u in L: g.sync(u, 0)
		if shot and t < 45.06: await see.call("air_queue", g.rep.world(b, Vector3(0, 0, -260)), Vector3(120, 160, 330).rotated(Vector3.UP, b.yaw))
	ok("a queue of six", offs.size() == L.size() and gap > 12 and on == 2, "%s s, closest %.1f m, at most %d on the runway" % [str(offs.map(func(u): return int(u.get_meta("t")))), gap, on]); for u in L: if u.alive: g.kill(u, null)
	g.wr.clear(); await sim(.2)
	# closed runway
	var u1 := hangar("jet", b, "cn"); b.shut = true; b.hits = []; for x in [-200, 0, 200]: b.hits.append({x = x, y = 0, z = -400, r = 5.0, hp = 1.0, work = 1e6, run = true}) # three craters nobody mends
	await sim(110); ok("a closed runway holds it", u1.alive and u1.gnd and u1.speed < .1 and O.here(u1).y > O.HOLD - 8, str(O.here(u1)) + " " + str(O.doing(u1))); b.hits = []; b.shut = false; await sim(60); ok("open again: it goes", not u1.gnd, str(u1.op.get("st", "")))
	# landing by itself, out of ammunition and hurt
	u1.hp = u1.d.hp * .3; for i in u1.w.size(): if O.stocked(u1, i): u1.ammo[i] = 0; u1.res[i] = 0; u1.rel[i] = 0.0
	t = 0.0; var st := {}; var hard := 0.0; shot = false
	while t < 700 and u1.alive and not (u1.op.is_empty() and st.has("roll")):
		g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
		var s: String = u1.op.get("st", ""); if s != "" and not st.has(s): st[s] = int(t)
		if s == "final" and absf(u1.pos.y - b.pos.y - O.gy(u1)) < 6 and not shot: shot = true; g.sync(u1, 0); await see.call("air_land", u1.pos, Vector3(-30, 5, 40).rotated(Vector3.UP, u1.yaw)); hard = -u1.vel.y
		if s == "serve" and u1.op.t < .07: g.sync(u1, 0); await see.call("air_serve", u1.pos, Vector3(22, 9, 30).rotated(Vector3.UP, b.yaw + PI))
	ok("lands, is mended and rearmed, goes again", u1.alive and st.has("final") and st.has("in") and st.has("serve") and st.has("roll") and u1.hp == u1.d.hp and not O.dry(u1), "%s, sinks %.1f m/s" % [str(st), hard]); if u1.alive: g.kill(u1, null)
	# hit on the ground; the base destroyed under aircraft
	var u2 := hangar("jet", b, "ru"); await sim(8); g.damage(u2, 1e5, null); ok("destroyed on the ground", not u2.alive); g.wr.clear()
	await airplayer(see); await airsea(see)
	g.hud.show(); g.set_process(true)
func slots() -> void: # no saved game replaces another. Works in user:// beside the real saves: it looks that they stay as they are, and removes only its own
	var V = g.save; var real := {}; for n in V.files(): real[n] = FileAccess.get_md5(V.path(n))
	g.S.mode = "capture"; g.S.size = 8; g.S.start = 8; g.S.role = "command"; g.hud.menu.hide(); g.start(); await frames(5); V.enabled = true; var mine := func() -> Array: return V.files().filter(func(n): return not real.has(n))
	ok("three saves are three files", V.manual() and V.manual() and V.manual() and mine.call().size() == 3, str(mine.call()))
	V.autosave(); var a1: String = V.file; V.autosave(); ok("a match has one autosave", mine.call().size() == 4 and V.file == a1, a1); var m1: String = mine.call().filter(func(n): return n.begins_with("save_"))[0]
	g.start(); await frames(3); g.S.fb = "cn"; ok("a new match starts without one", V.file == ""); V.autosave(); var a2: String = V.file; ok("and gets its own", a2 != a1 and mine.call().size() == 5)
	ok("load the first match", V.load_game(m1) and V.file == ""); await frames(3); V.autosave(); ok("it does not write over the autosaves", V.file != a1 and V.file != a2 and mine.call().size() == 6)
	var a3: String = V.file; ok("an autosave goes on in its own file", V.load_game(a1) and V.file == a1); await frames(3); V.autosave(); ok("still six", mine.call().size() == 6); g.S.pts = 2000; V.finished(); ok("the end of a match removes no autosave", mine.call().size() == 6 and V.file == "" and FileAccess.file_exists(V.path(a1)) and FileAccess.file_exists(V.path(a3)))
	var old: Dictionary = V.read(m1); V.enabled = false; var f := FileAccess.open(V.path("save_19990101_000000"), FileAccess.WRITE); f.store_var(old); f.close(); ok("files without a head load too", not V.read("save_19990101_000000").is_empty() and V.list().any(func(q): return q[0] == "save_19990101_000000") and V.load_game("save_19990101_000000")); await frames(3)
	var ms := Time.get_ticks_msec(); var L: Array = V.list(); print("  the list of %d takes %d ms" % [L.size(), Time.get_ticks_msec() - ms]); ok("newest first", L.size() == V.files().size() and range(L.size() - 1).all(func(i): return L[i][3] >= L[i + 1][3]))
	g.hud.to_menu(); await frames(5); g.hud.show_saves(); await frames(4); await snap("slots"); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.saves_box.get_global_rect()), str(g.hud.saves_box.get_global_rect()))
	var b := Button.new(); b.text = "Delete"; g.hud._del_save(b, a3); ok("delete asks first", FileAccess.file_exists(V.path(a3)) and b.text == "Sure?"); g.hud._del_save(b, a3); ok("then it is gone", not FileAccess.file_exists(V.path(a3))); b.free()
	for n in mine.call(): DirAccess.remove_absolute(V.path(n))
	g.hud.saves_box.hide(); ok("the real saves are as before", V.files().size() == real.size() and real.keys().all(func(n): return FileAccess.get_md5(V.path(n)) == real[n]), str(real.keys()))
func giant() -> void: # the largest bombs and their shock wave (shock.gd). Cases can run at the same time: 0 the wave, 1 to 3 a flight of the US, China, Russia, 4 research, loadouts, repair and rebuilding, 5 pictures
	var C := _case(); for k in 6: if C in [-1, k]: print("--- case %d" % k); await [_giant_wave, _giant_fly.bind("us", "mc130", "mix"), _giant_fly.bind("cn", "bomber", "giant"), _giant_fly.bind("ru", "sbomb", "giant"), _giant_rules, _giant_look][k].call()
func _giant_start(f: String, prog := false) -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = f; g.S.fr = "ru" if f != "ru" else "us"; g.S.prog = prog; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.cmd.set_auto(0); g.cmd.reinf = false
func _giant_wave() -> void:
	await _giant_start("us"); for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux or not e.w.is_empty(): g.kill(e, null)
	var flat := 1e9; var flag := {} # the flattest dry place around a flag
	for P in g.points: if not P.isl:
		var lo := 1e9; var hi := -1e9; for i in 25: var h := Map.height(P.x + (i % 5 - 2) * 250.0, P.z + (i / 5 - 2) * 250.0); lo = minf(lo, h); hi = maxf(hi, h)
		if lo > 2 and hi - lo < flat: flat = hi - lo; flag = P
	g._origin(flag.x, flag.z); var w: Dictionary = g.W.moab; var U := {}
	for q in [["inf", 1, 300.0], ["inf", 1, 480.0], ["inf", 1, 700.0], ["hmv", 1, 260.0], ["tank", 1, 120.0], ["tank", 1, 300.0], ["inf", 0, 300.0]]:
		var a := U.size() * .8; var u: Ent = post(q[0], q[1], Vector3(cos(a) * q[2], 0, sin(a) * q[2])); u.hp = 1e5; U["%s %d %d" % q] = u
	var gun: Ent = g.fort.put("aaa", 1, flag.x - 280, flag.z + 10, 0.0, "ru", g.fort.post(1, flag)); gun.hp = gun.d.hp; U.gun = gun
	g.live.assign(U.values()); g._cells(); var h0 := {}; var when := {}; for n in U: h0[n] = U[n].hp
	var p: Dictionary = g._proj(w, null, 0, Vector3(0, Map.gh(Vector3.ZERO) + 1, 0), Vector3(0, -200, 0), "bomb", 60); g.projs.clear(); g.impact(p, null, "ground"); var direct := {}; for n in U: direct[n] = h0[n] - U[n].hp
	ok("the blast itself ends at 200 m", direct["tank 1 120"] > 5000 and direct["inf 1 300"] == 0 and direct.gun == 0, str(direct)); var t := 0.0
	while t < 3.0: g.shk.update(.05); t += .05; for n in U: if not when.has(n) and h0[n] - direct[n] - U[n].hp > .01: when[n] = t
	var D := {}; for n in U: D[n] = h0[n] - direct[n] - U[n].hp
	ok("the wave gets to 300 m later than to 120 m, at the speed of sound", when.has("inf 1 300") and when["tank 1 120"] < when["inf 1 300"] and when["inf 1 300"] < when["inf 1 480"] and absf(when["inf 1 480"] - 480 / 340.0) < .15, str(when))
	ok("weaker further away, nothing beyond it, nothing to our own side", D["inf 1 300"] > D["inf 1 480"] and D["inf 1 480"] > 0 and D["inf 1 700"] == 0 and D["inf 0 300"] == 0, str(D)); ok("a tank hardly feels it, a gun does", D["tank 1 300"] < 60 and D.gun > 150 and gun.alive and gun.hp < gun.d.hp, "%.0f and %.0f of %.0f" % [D["tank 1 300"], D.gun, gun.d.hp]); ok("it is over", g.shk.L.is_empty())
	var A: Ent = g.sites[1].map(func(s): return g.fort.air_of(s)).filter(func(e): return e != null)[0]; g._origin(A.pos.x + Map.ox, A.pos.z + Map.oz); g._cells(); var on: Vector3 = g.rep.world(A, Vector3(-300, 0, -400)); on.y = Map.gh(on) + .5
	for i in 4: g.splash(on, w, null, 0, null)
	ok("four of them on a runway do not close it", not A.shut and g.rep.craters(A) == 0 and A.alive, "%d craters, %.0f of %.0f" % [g.rep.craters(A), A.hp, A.d.hp])
func _giant_fly(f: String, ty: String, kit: String) -> void:
	await _giant_start(f); for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux or not e.w.is_empty(): g.kill(e, null)
	var e: Ent = null; for s in g.sites[1]: for q in s.structs: if e == null and q.type == "hq" and q.alive: e = q
	g._origin(e.pos.x + Map.ox, e.pos.z + Map.oz); var far_ := 45000.0; var a := 0.0; while not Map.in_bounds(e.pos + Vector3(far_ * 1.2, 0, 0).rotated(Vector3.UP, a)): a += .3
	var p := e.pos + Vector3(far_, 7000, 0).rotated(Vector3.UP, a); var u: Ent = g.make_unit(ty, 0, p, atan2(-p.x + e.pos.x, -p.z + e.pos.z), false, 1, f, kit); u.extra = true; g.ops.lift(u, 1.0); u.pos = p; u.fwd = Vector3(sin(u.yaw), 0, cos(u.yaw)); u.speed = u.d.spd; u.vel = u.fwd * u.speed; g.ops.fill(u); var w: Dictionary = u.w[0]
	ok("%s carries one %s and no second" % [u.d.n, w.n], u.w.size() == 1 and g.ops.left(u, 0) == 1 and w.one); var tk := post("tank", 1, Vector3(4000, 0, 0)); g.live.assign([u, e, tk]); ok("it does not choose a tank by itself", not g.bmb.finds(u, tk)); tk.alive = false; tk.node.hide()
	u.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz, e); u.ord.keep = true; g.live.assign([u, e]); g.pick_goal(u); var t := 0.0; var drop := {}; var n := 0; var land := Vector3.INF; var last := Vector3.ZERO
	while t < 1500 and land == Vector3.INF:
		g.spotted[0][e] = INF; g.step(.1); t += .1; if int(t * 10) % 300 == 0: await frames(1)
		for q in g.projs: if q.owner == u and q.w.k == "bomb": last = q.pos; if not q.has("seen"): q.seen = true; n += 1; drop = {t = t, y = u.pos.y, d = Vector2(u.pos.x - e.pos.x, u.pos.z - e.pos.z).length()}
		if n > 0 and not g.projs.any(func(q): return q.owner == u and q.w.k == "bomb"): land = last
	ok("dropped from high up", n == 1 and drop.y > 5000, str(drop)); ok("it hits the building and destroys it", land != Vector3.INF and land.distance_to(e.center()) < 40 + e.r and not e.alive, "%.0f m away, %.0f health, after %.0f s" % [land.distance_to(e.center()), e.hp, t]); ok("without circling for long", t < 700, "%.0f s for 45 km" % t)
	for i in 300: g.step(.1)
	ok("then it goes home for the next one", u.alive and g.ops.left(u, 0) == 0 and (u.rtb or not u.op.is_empty()), "%s, %s" % [u.rtb, u.op.get("st", "-")])
func _giant_rules() -> void:
	await _giant_start("us", true); var T = g.tech; var R = g.rep; var F = g.fort; var I: Dictionary = F.items()
	ok("only the US has the plane, only China and Russia the project", not T.foreign("mc1302", "us") and T.foreign("mc1302", "cn") and T.foreign("big2", "us") and not T.foreign("big2", "cn") and not T.foreign("big2", "ru")); ok("it costs something and has a name", T.cost("us:mc1302") >= 100 and T.title(0, "us:mc1302") == "MC-130H Combat Talon II", T.title(0, "us:mc1302"))
	for q in [["cn", "bomber", "nbomb"], ["ru", "sbomb", "foab"]]:
		ok("%s: locked, then open" % q[0], not g.ld.ready(1, q[1], q[0], 1).has("giant") and T.title(1, q[0] + ":big2").begins_with(g.W[q[2]].n), T.title(1, q[0] + ":big2")); T.give(1, "big2", q[0]); ok("after the research", g.ld.ready(1, q[1], q[0], 1).has("giant")); ok("needs the bomber", T.needs(1, q[0] + ":big2") == ([q[0] + (":sbomb2" if q[0] == "ru" else ":bomber2")]), str(T.needs(1, q[0] + ":big2")))
	T.give(0, "mc1302"); ok("the US can have it now, two at most", T.gen(0, "mc130") == 1 and g.ops.most(0, "mc130") == 2); var K = g.stk; K.clear(); ok("a strike plan offers it", K.types(false).has("mc130") and not K.types(true).has("mc130"))
	# repair and rebuilding
	var out := []; var bad := []; for ty in I:
		if ty == "strip" or I[ty].has("make"): continue
		var e := Ent.new(); e.type = ty; var fix: float = R.full(e); var wait: float = F.again(ty); out.append("%s %.0f/%.0f" % [ty, fix, wait]); if fix < I[ty].t * 1.9 and fix < R.FULL or fix > R.FULL or wait + I[ty].t <= fix or wait < 300 or wait > 900: bad.append(ty)
	ok("mending takes longer than building, losing one costs more still", bad.is_empty(), ", ".join(out) + " " + str(bad)); ok("the list knows both times", Map.meta.DEFS.us.all(func(d): return d.own or d.ty == "strip" or d.again == F.again(d.ty)))
	T.give(0, "gun1"); var S: Dictionary = g.sites[0][0]; var s: Vector2 = F.spot(0, "aaa", S); var e: Ent = F.put("aaa", 0, s.x, s.y, 0.0, "us", S); g.damage(e, e.d.hp * .6, null, e.center()); ok("out of action", e.out); var t := 0.0; while e.out and t < 2000: R.update(.5); t += .5
	ok("a gun hit hard works again after more than half a minute, not seconds", t > 45 and t < 200, "%.0f s" % t); while not e.hits.is_empty() and t < 2000: R.update(.5); t += .5
	ok("whole again", e.hp == e.d.hp, "%.0f s" % t); g.kill(e, null); ok("destroyed: a wait of five minutes", F.hold(0, S, "aaa") == 300.0 and F.why(0, "aaa", s.x, s.y).contains("5 min"), F.why(0, "aaa", s.x, s.y))
func _giant_look() -> void: # pictures: the plane, the drop, the blast
	await _giant_start("us"); var P: Dictionary = g.points.filter(func(p): return p.owner == 1 and not p.isl)[0]; g._origin(P.x, P.z); g.hud.get_parent().visible = false; g.cmd.hide(); g.world.tmat.set_shader_parameter("fog_on", 0.0)
	var u: Ent = g.make_unit("mc130", 0, Vector3(0, 1500, 0), 0.0, false, 1, "us"); u.extra = true; g.ops.lift(u, 1500.0); u.fwd = Vector3(0, 0, 1); u.speed = 130.0; u.vel = u.fwd * 130; g.live.assign([u]); var cam: Camera3D = g.cam; cam.fov = 50; cam.position = u.pos + Vector3(26, 7, 30); cam.look_at(u.pos); await ground(); cam.position = u.pos + Vector3(26, 7, 30); cam.look_at(u.pos); g.sync(u, .05); u.node.visible = true; await snap("giant_plane")
	ok("it lets go", g.fire(u, 0, Vector3(0, Map.gh(Vector3.ZERO), 4000), null)); var p: Dictionary = g.projs[-1]; for i in 28: p.pos += p.vel * .05; p.vel.y -= .49; u.pos += u.vel * .05; g.sync(u, .05); g._proj_fx(p, .05); cam.position = p.pos + Vector3(26, 5, 6); cam.look_at(p.pos + Vector3(0, 2, -4)); await get_tree().create_timer(.05).timeout
	await snap("giant_drop"); var q := Vector3(0, Map.gh(Vector3.ZERO) + 1, 0); cam.position = q + Vector3(900, 260, 700); cam.look_at(q + Vector3(0, 60, 0)); await ground(); p.pos = q; g.projs.clear(); g.impact(p, null, "ground"); var t := 0.0; var k := 0; var was := Time.get_ticks_msec()
	while t < 13.0:
		await get_tree().process_frame; var now := Time.get_ticks_msec(); var dt := minf(.1, (now - was) / 1000.0); was = now; t += dt; g.shk.update(dt)
		if k < 5 and t > [.25, .8, 1.5, 4.5, 12.0][k]: await snap("giant_blast%d" % k); k += 1
	ok("pictures", true); g.hud.get_parent().visible = true
func bombs() -> void: # guided bombs from high up (bombs.gd), holding patterns (holding.gd), jamming for others (airwar.gd). Cases can run at the same time: 0 to 2 US, China, Russia, 3 holding, 4 jamming, 5 escorts and fighters as high as the plane they follow, 6 to 10 targets a plane finds by itself
	var C := _case(); for k in 5: if C in [-1, k]: await _bombs(k)
	if C in [-1, 5]: await _follow()
	for k in 5: if C in [-1, 6 + k]: await _bay(k)
func _bay(k: int) -> void: # planes with guided bombs use them on what they find: on patrol, where they were sent, without an order (cases 6 to 8), 9 and 10 with glide bombs: F-22 on patrol, F-35 where it was sent
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "cn"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.cmd.set_auto(1)
	var ty: String = "f22" if k == 3 else "jet"; var kit: String = ["mix", "mix", "mix", "a2g", "glide"][k]; k = [0, 1, 2, 0, 1][k]
	for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux or not e.w.is_empty(): g.kill(e, null)
	var F: Dictionary = g.points.filter(func(p): return p.owner == 1 and Map.in_bounds(Map.local(p.x - 60000, p.z)))[0]; g._origin(F.x, F.z); var S: Dictionary = g.fort.post(1, F); g.fort.posts[1][F.n] = S; var L := []
	for q in [["aaa", 60, -60], ["rdn", 400, 300], ["atgm", -700, 200], ["mort", 900, -900]]: L.append(g.fort.put(q[0], 1, F.x + q[1], F.z + q[2], 0.0, "cn", S))
	for q in [["hmv", -1500, 900], ["tank", 1700, 1200], ["inf", 300, -1500]]: L.append(post(q[0], 1, Vector3(q[1], 0, q[2])))
	var u: Ent = g.make_unit(ty, 0, Vector3(-60000 if k < 2 else -18000, 6500, 4000), PI / 2, false, 1, "us", kit); u.extra = true; g.ops.lift(u, 1.0); u.pos.y = 6500; u.fwd = Vector3(1, 0, 0); u.speed = u.d.spd; u.vel = u.fwd * u.speed; g.ops.fill(u); g.live.assign(L + [u])
	if k == 0: g.tr.patrol(u, Vector2(F.x, F.z))
	elif k == 1: u.ord = g.tr.order_at(F.x, F.z); u.ord.stay = true; g.pick_goal(u)
	else: u.goal = Vector3(20000, 0, 0)
	var foes := L.filter(func(e): return e.type != "inf"); var t := 0.0; var first := -1.0; var seen := []; var said := ""
	while t < 800 and foes.any(func(e): return e.alive) and (range(u.w.size()).any(func(i): return (g.bmb.guided(u.w[i]) or g.bmb.glides(u.w[i])) and g.sto.left(u, i) > 0) or g.projs.any(func(p): return p.owner == u)):
		for e in L: if e.alive: g.spotted[0][e] = INF if e.aux else g.match_t + 5
		u.hp = u.d.hp; g.step(.1); t += .1; if int(t * 10) % 300 == 0: await frames(1)
		for p in g.projs: if p.owner == u and (p.gb or g.bmb.glides(p.w)) and not p.has("bay"): p.bay = true; seen.append(u.pos.y); if first < 0: first = t
		if OS.get_cmdline_user_args().has("--trace") and int(t * 10) % 200 == 0: print("  T %.0f  y %.0f  %.1f km  tgt %s  over %s ammo %s" % [t, u.pos.y, Vector2(u.pos.x, u.pos.z).length() / 1000, u.tgt.d.n if u.tgt != null else "-", u.lane.has("over"), u.ammo])
	var down := foes.filter(func(e): return not e.alive); said = "%d of %d destroyed with %d bombs, first after %.0f s from %s m, all after %.0f s, left %s" % [down.size(), foes.size(), seen.size(), first, str(int(seen[0])) if not seen.is_empty() else "-", t, foes.filter(func(e): return e.alive).map(func(e): return e.d.n)]
	ok("%s with %s %s uses its bombs on defences and vehicles" % [u.d.n, kit, ["on patrol", "where it was sent", "without an order"][k]], down.size() >= (5 if kit != "glide" else 3) and first > 0, said)
func _follow() -> void: # nothing keeps a fighter below the plane it protects or is after, and one that got too far ahead comes back
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.cmd.set_auto(0)
	for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux or not e.w.is_empty(): g.kill(e, null)
	var B: Array = []; for s in g.sites[1]: for q in s.structs: if q.alive and not q.aux and q.w.is_empty(): B.append(q)
	var e: Ent = B[0]; e.hp = 1e9; g._origin(e.pos.x + Map.ox, e.pos.z + Map.oz); var at := e.pos + Vector3(150000, 0, 0).rotated(Vector3.UP, 1.0 if Map.in_bounds(e.pos + Vector3(150000, 0, 0).rotated(Vector3.UP, 1.0)) else 4.0); var dir := Vector3(e.pos.x - at.x, 0, e.pos.z - at.z).normalized()
	var plane := func(ty: String, f: String, kit: String, tm: int, p: Vector3, way: Vector3) -> Ent:
		var u: Ent = g.make_unit(ty, tm, p, atan2(way.x, way.z), false, 1, f, kit); u.extra = true; g.ops.lift(u, 1.0); u.pos = p; u.fwd = way; u.speed = u.d.spd; u.vel = way * u.speed; return u
	for f in ["us", "cn", "ru"]:
		var v: Ent = plane.call("jet", f, "a2g", 0, Vector3(at.x, 6500, at.z), dir); v.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz, e); v.ord.keep = true; var E := []; var side := Vector3(dir.z, 0, -dir.x)
		for q in [["hfgt", -3000.0], ["lfgt", -4000.0], ["hfgt", 9000.0]]: var u: Ent = plane.call(q[0], f, "a2a", 0, v.pos + dir * q[1] + side * 400 * (E.size() + 1), dir); g.tr.escort(u, v); u.ord.keep = true; E.append(u)
		var L := [v] + E; g.live.assign(L + [e]); g.pick_goal(v); var t := 0.0
		while t < 230 and v.pos.distance_to(e.pos) > 45000: g.spotted[0][e] = INF; g.step(.05); t += .05; if int(t * 20) % 400 == 0: await frames(1)
		var info: String = ", ".join(E.map(func(u): return "%s %.0f m, %.1f km away" % [u.d.n, u.pos.y, u.pos.distance_to(v.pos) / 1000]))
		ok("%s: escorts climb with %s and stay with it" % [f, v.d.n], v.pos.y > 11000 and E.all(func(u): return u.alive and absf(u.pos.y - v.pos.y) < 500 and u.pos.distance_to(v.pos) < 5000), "%.0f m after %.0f s; %s" % [v.pos.y, t, info])
		v.ord = {}; v.d = v.d.duplicate(); v.tgt = null; g.projs.clear() # the same plane slows down: they must not fly on without it
		t = 0.0; while t < 90: v.pos += Vector3(dir.x, 0, dir.z) * 150 * .05; v.fwd = dir; v.speed = 150.0; v.vel = dir * 150; var keep := v.pos; g.step(.05); v.pos = keep; v.op = {}; t += .05; if int(t * 20) % 400 == 0: await frames(1)
		ok("%s: they wait for one that is slow" % f, E.all(func(u): return u.alive and u.pos.distance_to(v.pos) < 7000), ", ".join(E.map(func(u): return "%s %.1f km" % [u.d.n, u.pos.distance_to(v.pos) / 1000])))
		for u in L: g.live.erase(u); u.alive = false; u.node.hide()
		var foe := "ru" if f != "ru" else "us"; var b: Ent = plane.call("bomber", foe, "", 1, at + dir * 60000 + Vector3(0, 11600 - at.y, 0), dir); var h: Ent = plane.call("hfgt", f, "a2a", 0, Vector3(at.x, 7000, at.z), dir); b.hp = 1e9; g.live.assign([h, b]); var top := 0.0; var close := 1e9; t = 0.0
		while t < 330 and close > 900:
			h.tgt = b; for i in h.rel.size(): h.rel[i] = 9.0 # it only follows
			g.spotted[0][b] = INF; b.pos += dir * 200 * .05; b.fwd = dir; b.speed = 200.0; b.vel = dir * 200; var keep := b.pos; g.step(.05); b.pos = keep; b.op = {}; t += .05; top = maxf(top, h.pos.y); close = minf(close, h.pos.distance_to(b.pos)); if int(t * 20) % 400 == 0: await frames(1)
		ok("%s: %s gets up to a bomber at 11,600 m" % [f, h.d.n], top > 11000 and close < 1200, "highest %.0f m, nearest %.0f m, after %.0f s" % [top, close, t])
		for u in [h, b]: u.alive = false; u.node.hide()
func _bombs(k: int) -> void:
	var f: String = ["us", "cn", "ru", "us", "us"][k]; g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = f; g.S.fr = "ru" if f != "ru" else "us"; g.S.prog = false; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(false); g.cmd.set_auto(0)
	for s in g.sites[0] + g.sites[1]: for e in s.structs: if e.aux: g.kill(e, null)
	var B: Array = []; for s in g.sites[1]: for e in s.structs: if e.alive and not e.aux and e.w.is_empty(): B.append(e)
	var bare := func() -> void: for e in g.ents: if e.alive and not e.unit and (e.aux or not e.w.is_empty()) and e.team == 1: g.kill(e, null) # they are mended after a while
	var plane := func(ty: String, kit: String, p: Vector3, t: Ent) -> Ent:
		var u: Ent = g.make_unit(ty, 0, p, atan2(t.pos.x - p.x, t.pos.z - p.z), false, 1, f, kit); u.extra = true; g.ops.lift(u, 1.0); u.pos = p; u.fwd = Vector3(sin(u.yaw), 0, cos(u.yaw)); u.speed = u.d.spd; u.vel = u.fwd * u.speed; u.ord = g.tr.order_at(t.pos.x + Map.ox, t.pos.z + Map.oz, t); u.ord.keep = true; g.live.append(u); g.pick_goal(u); return u
	if k < 3:
		var T := []; for q in {us = [["jet", "a2g"], ["lfgt", "a2g"], ["hfgt", "a2g"], ["bomber", "guided"], ["sbomb", "guided"], ["f22", "guided"], ["jet", "glide"]], cn = [["jet", "a2g"], ["lfgt", "a2g"], ["hfgt", "a2g"], ["bomber", "guided"], ["sbomb", "guided"], ["jet", "glide"]], ru = [["jet", "a2g"], ["lfgt", "a2g"], ["hfgt", "a2g"], ["bomber", "guided"], ["sbomb", "guided"], ["cas", "a2g"], ["hfgt", "glide"]]}[f]: T.append(q)
		for hot in [false, true]:
			for i in T.size():
				if hot and T[i][1] == "glide": continue
				var L := B.filter(func(b): return b.alive and not b.out); var e: Ent = L[i % L.size()]; e.hp = 1e7
				g._origin(e.pos.x + Map.ox, e.pos.z + Map.oz); var far_ := 150000.0 if hot else 100000.0; var u: Ent = plane.call(T[i][0], T[i][1], e.pos + Vector3(far_, 7000, 0).rotated(Vector3.UP, 1.0 if Map.in_bounds(e.pos + Vector3(far_, 0, 0).rotated(Vector3.UP, 1.0)) else 4.0), e); g.live.assign([u, e]); g.projs.clear()
				if hot: g.awy.mem_t = INF; g.awy.mem[0] = {e: [e.pos.x + Map.ox, e.pos.z + Map.oz, 24000.0, 0.0, INF]}
				var t := 0.0; var P := []; var at := []; var seen := {}; var land := []; var low := 1e9
				while t < (1200 if hot else 700) and (P.is_empty() or t < P[0] + (75 if T[i][1] != "glide" else 200)):
					if int(t * 20) % 100 == 0: bare.call()
					if hot and OS.get_cmdline_user_args().has("--trace") and int(t * 20) % 400 == 0: print("  T ", u.d.n, " t %.0f d %.1f y %.0f M %.2f R %.1f %s thr %.2f ammo %s rel %s tgt %s op %s ord %s out %s" % [t, Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length() / 1000, u.pos.y, g.mach(u), g.bmb.reach(u, e.center()) / 1000, u.lane.keys(), u.throttle, u.ammo, u.rel, u.tgt == e, u.op.get("st", ""), u.ord.get("tgt") == e, e.out])
					g.spotted[0][e] = INF; g.step(.05); t += .05; if int(t * 20) % 500 == 0: await frames(1)
					for p in g.projs:
						if p.owner == u and (p.gb or p.w.glide) and not seen.has(p.no): seen[p.no] = p; P.append(t); at.append([u.pos.y, g.mach(u), Vector2(e.pos.x - u.pos.x, e.pos.z - u.pos.z).length()]); low = minf(low, u.pos.y)
						if seen.has(p.no) and is_same(seen[p.no], p): p.last = p.pos; p.lv = p.vel
				for no in seen: # how far its way passes the aim point: it goes off at the outside of a large building, and moves up to 15 m in one step. Those still in the air do not count
					var p: Dictionary = seen[no]; if not p.has("last") or g.projs.any(func(q): return is_same(q, p)): continue
					var c: Vector3 = p.tpt if p.tpt != Vector3.INF else e.center(); var to: Vector3 = c - p.last; var way: Vector3 = p.lv.normalized(); land.append(to.cross(way).length() if to.dot(way) < e.r + 30 else to.length())
				if OS.get_cmdline_user_args().has("--trace"): print("  MISS ", u.d.n, " ", T[i][1], " r %.0f " % e.r, land.map(func(x): return snappedf(x, .1)))
				if land.any(func(x): return x > 5) or not u.alive: print("  %s alive %s at %s, target %s, height %.0f, %s" % [u.d.n, u.alive, u.pos, e.pos, u.pos.y, seen.values().map(func(p): return [p.w.n, p.dead, snappedf(p.life, .1), Vector3i(p.pos), Vector3i(p.tpt) if p.tpt != Vector3.INF else null])])
				land.sort(); var want: float = g.bmb.mach(u, hot); var H: float = g.bmb.height(u)
				ok("%s %s%s" % [u.d.n, T[i][1], ", defended target" if hot else ""], u.alive and not at.is_empty() and at[0][0] > H * .8 and at[0][1] > (want - .3 if hot and not g.bmr(u) else .6) and at[0][1] < 1.65 and not land.is_empty() and land[land.size() / 2] <= 5 and e.hp < 1e7, "%d bombs after %.0f s, first from %.0f m (%.0f ft, plan %.0f), Mach %.2f (plan %.2f), %.1f km before it, lowest %.0f m, land %.0f m from the aim point" % [P.size(), P[0] if not P.is_empty() else -1, at[0][0] if not at.is_empty() else 0.0, at[0][0] * 3.28 if not at.is_empty() else 0.0, H, at[0][1] if not at.is_empty() else 0.0, want, at[0][2] / 1000 if not at.is_empty() else 0.0, low, land[land.size() / 2] if not land.is_empty() else -1.0])
				if u.alive: u.alive = false; u.node.queue_free()
				g.projs.clear(); g.step(.05)
		# a tank that drives
		g.awy.mem_t = 0.0; g.awy.mem[0] = {}; var hit := 0; var n := 0
		for i in 4:
			var P0: Dictionary = g.points[2 + i]; var v: Ent = g.make_unit("tank", 1, g.ppos(P0) + Vector3(200, 0, 0), 0.0, false, 1); v.extra = true; v.pos.y = Map.gh(v.pos); g._origin(P0.x, P0.z); var Q: Dictionary = g.points[3 + i]; v.ord = g.tr.order_at(Q.x, Q.z); v.ord.keep = true; g.pick_goal(v); var u: Ent = plane.call("jet", "a2g", v.pos + Vector3(-40000 if P0.x > 0 else 40000, 8000, 0), v); g.live.append(v); var t := 0.0; n += 1
			while t < 400 and v.alive and u.alive: g.spotted[0][v] = g.match_t + 5; g.step(.05); t += .05; if int(t * 20) % 500 == 0: await frames(1)
			hit += int(not v.alive); for e in [u, v]: if e.alive: e.alive = false; e.node.queue_free()
			g.projs.clear(); g.step(.05)
		ok("tanks on the move are hit too", hit >= 3, "%d of %d" % [hit, n])
	if k == 3: # three planes from different places and one against radars: they wait for each other, then that one goes first
		var e: Ent = null; for s in g.sites[1]: for q in s.structs: if q.alive and q.type == "radar" and e == null and Map.in_bounds(q.pos + Vector3(-160000, 0, 0)): e = q
		if e == null: for q in B: if q.type == "radar": e = q
		g._origin(e.pos.x + Map.ox, e.pos.z + Map.oz); g.awy.mem_t = INF; g.awy.mem[0] = {e: [e.pos.x + Map.ox, e.pos.z + Map.oz, 40000.0, 0.0, INF]}; e.hp = 1e7; var dir := Vector3(-1, 0, 0) if Map.in_bounds(e.pos + Vector3(-160000, 0, 0)) else Vector3(1, 0, 0)
		var U := []; for q in [["lfgt", "a2g", 100000.0, 0.0], ["lfgt", "a2g", 104000.0, 15000.0], ["hfgt", "a2g", 125000.0, -9000.0], ["lfgt", "sead", 118000.0, 5000.0]]: U.append(plane.call(q[0], q[1], e.pos + dir * q[2] + Vector3(0, 7000, q[3]), e))
		g.live.assign(U + [e]); var t := 0.0; var wait := {}; var enter := {}; var shot := {}; var gap := 1e9; var near := 1e9; var H := {}; var D := 0.0; var snapd := false
		while t < 900 and shot.size() < 4:
			if int(t * 20) % 100 == 0: bare.call()
			g.spotted[0][e] = INF; g.step(.05); t += .05; if int(t * 20) % 500 == 0: await frames(1)
			H = g.hld.runs[0].get(e, {}); D = H.get("d", D)
			for u in U:
				if g.hld.waits(u): wait[u] = wait.get(u, 0.0) + .05; near = minf(near, Vector2(u.pos.x - e.pos.x, u.pos.z - e.pos.z).length()); for v in U: if v != u and v.alive and g.hld.waits(v): gap = minf(gap, u.pos.distance_to(v.pos))
				if not enter.has(u) and H.has("d") and H.go > 0 and Vector2(u.pos.x - e.pos.x, u.pos.z - e.pos.z).length() < H.d - 6000: enter[u] = t
			for p in g.projs: if U.has(p.owner) and not shot.has(p.owner): shot[p.owner] = t
			if not snapd and wait.size() == 4: snapd = true; g.cmd.show(); g.cmd.look(H.at.x, H.at.y); g.cmd.sel = U; print("  ", g.cmd.doing(U[0]))
		print("  ", U.map(func(u): return [u.d.n, u.kit, u.alive, Vector3i(u.pos - e.pos), roundi(u.speed)]))
		ok("they wait outside", wait.size() >= 3 and D > 0 and near > D - 13000, "%s s, place %.0f km before the target, nearest %.0f km" % [wait.values().map(func(x): return roundi(x)), D / 1000, near / 1000]); ok("not too close to each other", gap > 60, "%.0f m" % gap)
		ok("the one against radars and the jammer go in first", enter.size() == 4 and maxf(enter[U[2]], enter[U[3]]) < minf(enter[U[0]], enter[U[1]]) - 10, str(U.map(func(u): return roundi(enter.get(u, -1))))); ok("everybody drops", shot.size() == 4 and U.all(func(u): return u.alive), str(U.map(func(u): return roundi(shot.get(u, -1)))))
		var X: float = enter.values().max() - enter.values().min() if not enter.is_empty() else 1e9; ok("the others soon after it", X < 90, "%.0f s between the first and the last" % X)
		for u in U: if u.alive: u.alive = false; u.node.queue_free()
		var one: Ent = plane.call("lfgt", "a2g", e.pos + dir * 100000 + Vector3(0, 7000, 0), e); g.live.assign([one, e]); g.hld.clear(); var w := false; for i in 4000: g.step(.05); w = w or g.hld.waits(one); if i % 500 == 0: await frames(1)
		ok("one alone does not wait", not w)
	if k == 4: # how many radar missiles lose an F-16 with an F-15 beside it, far away from it, and with two of them
		var a: Ent = plane.call("lfgt", "a2a", Vector3(0, 5000, 0), B[0]); var b: Ent = plane.call("hfgt", "a2a", Vector3(6000, 5000, 0), B[0]); var c: Ent = plane.call("hfgt", "a2a", Vector3(-6000, 5000, 0), B[0]); var R := []
		for q in [[1e6, 1e6, "aim120"], [6000.0, 1e6, "aim120"], [6000.0, -6000.0, "aim120"], [16000.0, 1e6, "aim120"], [6000.0, 1e6, "aim9"]]:
			b.pos.x = q[0]; c.pos.x = q[1]; g.live.assign([a, b, c]); var n := 0
			for i in 1500: var p: Dictionary = g._proj(g.W[q[2]], null, 1, a.pos + Vector3(0, 0, 5000), Vector3(0, 0, -900), "missile", 10); p.tgt = a; g.war.jam(p); n += int(p.tgt == null); g._free_proj(p); g.projs.clear()
			R.append(n / 1500.0)
		ok("the F-15 jams missiles that fly at others", absf(R[0] - .2) < .04 and absf(R[1] - .52) < .05 and absf(R[2] - .712) < .05, "alone %.2f, one F-15 %.2f, two %.2f" % R.slice(0, 3)); ok("only within 15 km", absf(R[3] - .2) < .04, "%.2f" % R[3]); ok("not heat seekers", R[4] == 0.0)
		b.team = 1; b.pos.x = 6000.0; c.pos.x = 1e6; var m := 0; for i in 1500: var p: Dictionary = g._proj(g.W.aim120, null, 1, a.pos + Vector3(0, 0, 5000), Vector3(0, 0, -900), "missile", 10); p.tgt = a; g.war.jam(p); m += int(p.tgt == null); g._free_proj(p); g.projs.clear()
		ok("not for the enemy", absf(m / 1500.0 - .2) < .04, "%.2f" % (m / 1500.0))
func rush() -> void: # twenty fighters at one airbase, takeoffs one behind the other, landings; supply without flags, the unit limit during a match; 5 to 7: F-22, SR-71, Chinook. All cases can run at the same time
	var C := _case()
	for i in 3: if C in [-1, i]: await _rush(["us", "cn", "ru"][i])
	if C in [-1, 3]: await _rescue()
	for i in [5, 6, 7]: if C in [-1, i]: await _birds(i)
	if C == 12: await _halls_save() # --load=: a saved game, only read
	for i in [8, 9, 10, 11]: if C in [-1, i]: await _halls(["us", "cn", "ru", "us"][i - 8], i == 11)
# Many planes that want to land at once: how long it takes and how many go around. 0 to 2 twelve at an airbase while twelve take off (US, China, Russia), 3 with a second runway, 4 nobody takes off,
# 5 and 6 a carrier (US, Russia). All can run at the same time
func approach() -> void:
	var C := _case()
	for i in 7: if C in [-1, i]: await _approach(i)
func _approach(i: int) -> void:
	var f: String = ["us", "cn", "ru", "us", "us", "us", "ru"][i]; var O = g.ops; var b: Ent = null; var sea: bool = i > 4; var n := 6 if sea else 12; var m := 0 if i == 4 else 8 if sea else 12
	if sea: b = await _deck_ship(f)
	else:
		var S := await _runway_start(f, "ru" if f != "ru" else "us"); b = g.fort.air_of(S); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); g.hud.hide(); g.cmd.hide()
		if i == 3: var p: Vector2 = g.fort.strip_at(S); g.fort.put("strip", 0, p.x, p.y, b.yaw, b.fac, S)
	var fac: String = f if sea else b.fac; var L := []; var W := []; var t := 0.0; var td := {}; var up := {}; var was := {}; var air := {}; var low := [1e9, ""]; O.rounds.clear()
	for k in n: # they come from all sides, 9 to 25 km away
		var a := k * 2.4; var r := 9000.0 + k * 16000.0 / n; var ty := "bomber" if not sea and k % 6 == 5 else "jet"; var at := b.pos + Vector3(cos(a) * r, 0, sin(a) * r); var u: Ent = g.make_unit(ty, 0, at, a, false, 1, fac); u.extra = true; O.lift(u, 1500.0 + k * 90); O.fill(u); g.live.append(u); O.home(u, b); L.append(u)
	while t < 900 and (td.size() < n or up.size() < m):
		if W.size() < m and W.filter(func(u): return u.gnd).size() < (2 if sea else 4): var w: Ent = _deck_new(b, "jet", fac) if sea else hangar("jet", b, fac); if w != null and w.op.b == b: W.append(w); g.live.append(w)
		g.step(.05); t += .05; var tick := int(roundf(t * 20)); if tick % 100 == 0: await frames(1)
		for u in L: if u.op.get("st", "") == "in" and not td.has(u): td[u] = t
		for u in W: if not u.gnd and not up.has(u): up[u] = t
		if "--why" in OS.get_cmdline_user_args() and tick % 160 == 0 and t > 325: for u in L: if not td.has(u): print("SIM  %.0f: %s %s %s in %.0f s, joins at %.0f, %.1f km from it, %.0f m out, %.0f m high, %.0f m/s, spot %d, at %s" % [t, u.type, u.op.get("st", "-"), u.alive, u.op.get("T", 0.0) - g.match_t, u.op.get("J", -1.0), O._join(u, u.op.get("tz", O.RZ), u.op.get("J", 5500.0)).distance_to(u.pos) / 1000 if u.op.has("b") else 0.0, O._togo(u) if u.op.has("b") else 0.0, u.pos.y - Map.ghw(u.pos), u.speed, u.op.get("spot", -2), O.name(u.op.b) if u.op.has("b") else ""])
		if tick % 5 == 0: # how close they come to each other in the air
			var Q: Array = (L + W).filter(func(u): return u.alive and not u.gnd and u.op.get("st", "") in ["inb", "final", "climb"])
			for x in Q.size(): for y in x: var d: float = Q[x].pos.distance_to(Q[y].pos); if d < low[0]: low = [d, "%s and %s" % [Q[x].op.st, Q[y].op.st]]
	var T: Array = td.values(); T.sort(); var U: Array = up.values(); U.sort(); var R := {}; for q in O.rounds: R[q] = R.get(q, 0) + 1
	print("SIM  touchdowns after %s s" % [T.map(func(q): return roundi(q))]); print("SIM  takeoffs after %s s" % [U.map(func(q): return roundi(q))]); print("SIM  went around: %d %s; closest in the air %.0f m, %s" % [O.rounds.size(), R, low[0], low[1]])
	var tag := "%s%s" % [b.d.n if sea else fac + " airbase", " with two runways" if i == 3 else ""]
	ok(tag + ": everybody lands", td.size() == n and L.all(func(u): return u.alive), "%d of %d, the last after %.0f s" % [td.size(), n, T[-1] if not T.is_empty() else 0.0]); ok("and everybody takes off", up.size() == m and W.all(func(u): return u.alive), "%d of %d, the last after %.0f s" % [up.size(), m, U[-1] if not U.is_empty() else 0.0])
	ok("hardly anybody goes around", O.rounds.size() <= 1, str(O.rounds.size()))
# Launches from a carrier: 0 to 2 twelve fighters one after the other (US, China, Russia), 3 and 4 the same while others land (US, Russia), 5 radar plane, the player on a catapult, a saved game. All can run at the same time
func deck() -> void:
	var C := _case()
	for i in 3: if C in [-1, i]: await _deck_out(["us", "cn", "ru"][i], 0)
	if C in [-1, 3]: await _deck_out("us", 4)
	if C in [-1, 4]: await _deck_out("ru", 3)
	if C in [-1, 5]: await _deck_rest()
func _deck_ship(f: String) -> Ent:
	g.S.prog = false; g.S.mode = "capture"; g.S.size = 40; g.S.start = 4; g.S.side = "th"; g.S.role = "command"; g.S.fb = f; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(10); quiet(); g.S.size = 40; g.set_process(false); g.cmd.set_auto(0); g.hud.hide(); g.cmd.hide()
	var W: Array = Map.meta.SEA.filter(func(q): return g.ops.deep(Map.local(q[0], q[1]))); g._origin(W[0][0], W[0][1]); var v: Ent = g.make_unit("cv", 0, Vector3.ZERO, 0.0, false, 1, f); v.extra = true; v.ord = g.tr.order_at(W[0][0], W[0][1]); g.step(.05); return v
func _deck_new(v: Ent, ty: String, f: String) -> Ent:
	var r: Array = g.ops.place(0, g.udef(0, ty, 1, f), ty, v.pos, {kind = "cv", cv = v}, false); if r.is_empty(): return null
	var u: Ent = g.make_unit(ty, 0, r[0], r[1], false, 1, f); u.extra = true; g.ops.start(u, r); return u
func _deck_pic(v: Ent, n: String) -> void:
	for e in g.live: if e.unit: g.sync(e, 0)
	g.hud.hide(); g.cmd.hide(); var c: Camera3D = g.cam; c.position = v.pos + Vector3(-95, 125, -45).rotated(Vector3.UP, v.yaw); c.look_at(v.pos + Vector3(0, 15, 15).rotated(Vector3.UP, v.yaw)); g.world.update(c.position + Vector3(Map.ox, 0, Map.oz), 40000); await frames(40 if n.ends_with("a") else 12); await snap(n)
func _deck_out(f: String, landing: int) -> void:
	var v: Ent = await _deck_ship(f); var O = g.ops; var U := []; var up := {}; var t := 0.0; var close := 99.0; var who := ""; var most := 0; var H := []; var down := {}; var pic := 0; var hist := []
	for i in landing:
		var h: Vector3 = O.ahead(v); var j: Ent = g.make_unit("jet", 0, v.pos - h * (9000.0 + i * 3000.0) + Vector3(0, 700, 0), atan2(h.x, h.z), false, 1, f); j.extra = true; O.lift(j, 700); O.fill(j); g.live.append(j); O.home(j, v); H.append(j)
	while t < 420 and (up.size() < 12 or down.size() < H.size()):
		if U.size() < 12 and (landing == 0 or U.filter(func(u): return u.gnd).size() < 2): var n := _deck_new(v, "jet", f); if n != null: U.append(n); g.live.append(n)
		g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
		for u in U: if not u.gnd and not up.has(u): up[u] = t
		for u in H:
			if u.op.get("st", "") in ["serve", "park"] and not down.has(u): down[u] = t
			var w := "%s %s" % [u.op.get("st", "-"), u.op.b.d.n if u.op.has("b") else ""]; if u.get_meta("was", "") != w: u.set_meta("was", w); hist.append("%d:%d %s" % [H.find(u), t, w])
		var G: Array = (U + H).filter(func(u): return u.alive and u.gnd); most = maxi(most, G.filter(func(u): return u.op.st == "taxi" and u.op.get("cat", 0 if u.op.get("rw", false) else -1) >= 0).size())
		for i in G.size(): for k in i: var d: float = G[i].pos.distance_to(G[k].pos); if d < close: close = d; who = "%s %s and %s %s" % [G[i].op.st, O.here(G[i]).round(), G[k].op.st, O.here(G[k]).round()]
		if pic == 0 and t > 1: pic = 1; await _deck_pic(v, "deck_first") # the models load now
		if pic == 1 and t > 7.5: pic = 2; await _deck_pic(v, "deck_%s_%d_a" % [f, landing])
		if pic == 2 and t > 24: pic = 3; await _deck_pic(v, "deck_%s_%d_b" % [f, landing])
	var T: Array = up.values(); T.sort(); print("SIM  %s: in the air after %s s" % [f, T.map(func(q): return roundi(q))]); if landing > 0: print("SIM  landed and parked after %s s" % [down.values().map(func(q): return roundi(q))]); print("SIM  ", ", ".join(hist))
	ok("%s: all twelve take off" % v.d.n, up.size() == 12 and U.all(func(u): return u.alive), "%d, the last after %.0f s, at most %d on the catapults" % [up.size(), T[-1] if not T.is_empty() else 0.0, most])
	if landing > 0: ok("the others land meanwhile", down.size() == landing and H.all(func(u): return u.alive), "%d of %d: %s" % [down.size(), landing, H.map(func(u): return [u.alive, u.op.get("st", ""), O.here(u).round() if u.op.has("b") else 0])])
	ok("nobody touches another one on the deck", close > 9.5, "%.1f m, %s" % [close, who])
	if landing == 0: ok("quickly", T.size() == 12 and T[-1] < (75 if f != "ru" else 150), "%.0f s for twelve" % (T[-1] if T.size() == 12 else 999.0)); if f != "ru": ok("on all four catapults", most >= 3, str(most))
	if up.size() < 12: print("SIM  on deck: ", U.filter(func(u): return u.gnd).map(func(u): return [u.op.st, O.here(u).round(), u.op.get("cat", -1), u.op.get("line", ""), u.op.get("bt", 0.0)]))
func _deck_rest() -> void:
	var v: Ent = await _deck_ship("us"); var O = g.ops; var e := _deck_new(v, "aew", "us"); g.live.append(e); var j := _deck_new(v, "jet", "us"); g.live.append(j); var t := 0.0
	while t < 120 and (e.gnd or j.gnd): g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
	ok("a radar plane starts too", e.alive and j.alive and not e.gnd and not j.gnd, "%.0f s" % t)
	# the player stands on a catapult and does nothing: the others use the rest
	var p := _deck_new(v, "jet", "us"); p.is_player = true; g.player = p; p.op.auto = false; g.live.append(p); O._put(p, Vector2(8, 58)); p.yaw = v.yaw; var L := []; t = 0.0
	while t < 150 and (L.size() < 8 or L.any(func(u): return u.gnd)):
		if L.size() < 8: var n := _deck_new(v, "jet", "us"); if n != null: L.append(n); g.live.append(n)
		g.step(.05); O._put(p, Vector2(8, 58)); t += .05; if int(t * 20) % 40 == 0: await frames(1)
	ok("the player on a catapult does not stop the others", L.size() == 8 and L.all(func(u): return u.alive and not u.gnd) and p.alive, "%.0f s, %s" % [t, L.filter(func(u): return u.gnd).map(func(u): return [u.op.st, O.here(u).round()])]); p.is_player = false; g.player = null; p.op.auto = true; t = 0.0
	while t < 60 and p.gnd: g.step(.05); t += .05
	ok("and takes off when it may", not p.gnd and p.alive, "%.0f s" % t)
	# saved with planes on the catapults
	L = []; for i in 5: var n := _deck_new(v, "jet", "us"); if n != null: L.append(n); g.live.append(n)
	for i in 110: g.step(.05)
	var on: int = g.live.filter(func(u): return u.op.get("cat", -1) >= 0).size(); var fn := "deck%d" % OS.get_process_id(); g.save.enabled = true; var wrote: bool = g.save.write(fn); g.save.enabled = false; g.start(); await frames(3); var read: bool = g.save.load_game(fn); g.set_process(false); DirAccess.remove_absolute(g.save.path(fn))
	var P: Array = g.ents.filter(func(u): return u.unit and u.alive and u.dom == "jet" and u.gnd and u.op.has("b") and O.cv(u.op.b)); ok("saved and read", wrote and read and P.size() >= 3, "%d on deck, %d on catapults" % [P.size(), on]); t = 0.0
	while t < 120 and P.any(func(u): return u.gnd): g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
	ok("and they take off", P.all(func(u): return u.alive and not u.gnd), "%.0f s %s" % [t, P.filter(func(u): return u.gnd).map(func(u): return [u.op.st, O.here(u).round()])])
# The second runway and what came with it. 0: the work, bombs on it, the limits, a saved game; 1 to 3: planes on two runways (US, China, Russia), 1 in the other direction; 4: "Everything", the wait
# after a defence was destroyed, defences in the way, the AI. All cases can run at the same time
func runway() -> void:
	var C := _case()
	if C in [-1, 0]: await _runway_work()
	if C == 5: await _runway_save() # --load=: a saved game, only read
	for i in 3: if C in [-1, i + 1]: await _runway_fly(["us", "cn", "ru"][i], i == 0)
	if C in [-1, 4]: await _runway_rest()
func _runway_start(f: String, r: String) -> Dictionary: # a match with research and only the bases; {the place of Blue's airbase}
	g.S.prog = true; g.S.mode = "capture"; g.S.size = 64; g.S.start = 10; g.S.side = "th"; g.S.role = "command"; g.S.fb = f; g.S.fr = r; g.hud.menu.hide(); g.start(); await frames(10); quiet(); g.S.size = 64; g.set_process(false); g.cmd.set_auto(0); g.fort.auto = [false, false]; g.tech.auto = [false, false]; g.fort.sets.each = ["", ""]
	return field(0).site
func _eye(n: String, b: Ent, at: Vector3, off: Vector3) -> void: # a picture of a place at the airbase
	var p: Vector3 = g.rep.world(b, at); g.cam.position = p + off.rotated(Vector3.UP, b.yaw); g.cam.look_at(p); g.hud.hide(); g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
	g.fx._process(60.0); await frames(24); await snap(n); g.hud.show() # the match stands still: let the smoke blow away
func _runway_save() -> void: # an older saved game: second runways at all its airbases, then the battle goes on
	var slot := ""; for q in OS.get_cmdline_user_args(): if q.begins_with("--load="): slot = q.substr(7)
	if slot == "" or not g.save.load_game(slot): ok("a saved game", false, slot); return
	g.hud.menu.hide(); g.hud.spawn_box.hide(); await frames(10); g.set_process(false); var F = g.fort; var R = g.rep; var n := 0; var all := 0
	ok("loaded", g.live.size() > 20, "%d alive" % g.live.size()); for i in 200: g.step(.1)
	for tm in 2: for s in g.sites[tm]:
		var b = F.air_of(s); if b == null or not b.alive or F.strip(s) != null: continue
		var own: Array = F.built(s).filter(func(e): return F.in_way(b, e.pos.x + Map.ox, e.pos.z + Map.oz, e.r)); var had: int = F.built(s).size(); var w0: int = F.sets.wait.size(); g.tech.give(tm, "rwy2"); g.sup[tm] = maxf(g.sup[tm], F.price("strip") + 1.0); var p: Vector2 = F.strip_at(s); var c0: float = g.sup[tm]; all += 1
		if F.start(tm, "strip", p.x, p.y): n += 1
		else: print("SIM not begun at %s: %s" % [s.n, F.why(tm, "strip", p.x, p.y)]); continue
		ok("%s: what stood there makes room" % s.n, F.built(s).size() == had - own.size() + 1 and F.sets.wait.size() >= w0 + own.size() and own.all(func(e): return not e.alive), "%d of %d moved, supply %.0f, then %.0f" % [own.size(), had, c0, g.sup[tm]])
	ok("begun at every airbase", n == all and n > 0, "%d of %d" % [n, all]); for i in 300: g.step(.1)
	for tm in 2: for s in g.sites[tm]: if F.strip(s) != null: F.strip(s).todo = minf(F.strip(s).todo, .5)
	for i in 300: g.step(.1)
	var st: Array = (g.sites[0] + g.sites[1]).filter(func(s): return F.strip(s) != null); ok("open, or craters in it", st.size() == n and st.all(func(s): return F.wide(s) or R.craters(F.strip(s)) > 0)); await frames(3)
func _runway_work() -> void:
	var S := await _runway_start("us", "ru"); var F = g.fort; var T = g.tech; var R = g.rep; var b: Ent = F.air_of(S); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); var p: Vector2 = F.strip_at(S); g.sup[0] = 500.0
	ok("research first", F.why(0, "strip", p.x, p.y) == "Research it first"); T.give(0, "rwy2"); T.give(0, "gun2"); T.give(0, "bat2"); T.give(0, "gun1")
	ok("its place", F.why(0, "strip", p.x, p.y) == "" and F.why(0, "strip", p.x + 900, p.y + 900) != "" and F.why(0, "strip", b.pos.x + Map.ox, b.pos.z + Map.oz) != "", F.why(0, "strip", p.x + 900, p.y + 900)); ok("only at an airbase", not F.fits("strip", F.post(0, g.points[0])) and g.sites[0].all(func(s): return F.fits("strip", s) == s.structs.any(func(e): return e.type == "air")))
	ok("kept free", F.why(0, "aaa", p.x, p.y) == "Kept free for a second runway", F.why(0, "aaa", p.x, p.y)); var worst := 0.0; for i in 60: for k in 5: var q: Vector3 = R.world(b, Vector3(-1440 + i * 48.8, 0, -668 + k * 55)); worst = maxf(worst, absf(Map.gh(q) - b.pos.y))
	ok("the ground there is level", worst < .3, "%.2f m" % worst); var caps := [F.cap(S, "ciws"), F.cap(S, "sam"), F.cap(S, "wtow")]
	var c0: float = g.sup[0]; ok("begins", F.start(0, "strip", p.x, p.y)); var e: Ent = F.strip(S); ok("paid", absf(c0 - g.sup[0] - F.price("strip")) < .1 and F.price("strip") == 180, "%.0f" % (c0 - g.sup[0])); ok("stands from the first day", e != null and e.todo == 420 and e.alive and not R.works(e, true) and F.look(e) == "strip_a" and not F.start(0, "strip", p.x, p.y)); ok("no more room yet", F.cap(S, "ciws") == caps[0])
	ok("Red does not know it", not g.fog.known(e, 1)); await _eye("runway_a", b, Vector3(0, 0, -600), Vector3(-260, 190, -330)); var sec := func(s: float) -> void: for i in int(s): F.update(1.0)
	sec.call(100); ok("work goes on", absf(e.todo - 320) < 2, "%.0f s left" % e.todo); var w: Dictionary = g.W.jdam; var hit := func(x: float) -> void: g.damage(e, 900.0, null, R.world(e, Vector3(x, 0, 0)), w)
	for i in 4: hit.call(-300.0 + i * 90)
	var back: float = e.todo; ok("bombs set it back", back > 400 and back <= 420 and R.craters(e) == 4, "%.0f s left, %d craters" % [back, R.craters(e)]); sec.call(20); ok("no work with craters", absf(e.todo - back) < .1); var mend := 0.0; while R.craters(e) > 0 and mend < 900: R.update(.5); mend += .5
	ok("the craters are filled", R.craters(e) == 0, "%.0f s" % mend); for i in 8: hit.call(i * 100.0)
	ok("it cannot be destroyed", e.alive and e.hp > 0 and e.out, "%.0f health" % e.hp); mend = 0.0; while (not e.hits.is_empty() or e.out) and mend < 3000: R.update(.5); mend += .5
	ok("no holes left", R.pits.is_empty(), "%d" % R.pits.size()); sec.call(e.todo - 250); ok("second stage", F.look(e) == "strip_b", "%.0f s left" % e.todo); await _eye("runway_b", b, Vector3(-100, 0, -600), Vector3(-260, 190, -330)); sec.call(130); ok("third stage", F.look(e) == "strip_c"); await _eye("runway_c", b, Vector3(0, 0, -600), Vector3(-260, 190, -330))
	g.hud.fort.toggle(); g.hud.fort.show(S); g.set_process(true); g.still = true; await frames(40); await snap("runway_window"); g.hud.fort.toggle(); g.still = false; g.set_process(false)
	var slot := "test_rw%d" % OS.get_process_id(); var left: float = e.todo; ok("save", g.save.write(slot)); g.save.load_game(slot); await frames(3); quiet(); g.S.size = 64; g.set_process(false); DirAccess.remove_absolute(g.save.path(slot)); S = field(0).site; b = F.air_of(S); e = F.strip(S); ok("the same after loading", e != null and absf(e.todo - left) < 3 and F.look(e) == "strip_c" and e.m.look == "strip_c", "%s" % (e.todo if e != null else -1.0)); F.auto = [false, false]; T.auto = [false, false]
	sec.call(ceilf(e.todo) + 1); ok("open", e.todo == 0 and R.works(e, true) and g.ops.spare(b)); ok("more fits there", F.cap(S, "ciws") == 9 and F.cap(S, "sam") == 3 and F.cap(S, "wtow") == 2, "%s, before %s" % [[F.cap(S, "ciws"), F.cap(S, "sam"), F.cap(S, "wtow")], caps]); T.give(0, "gun3"); T.give(0, "bat3"); ok("and with research", F.cap(S, "ciws") == 13 and F.cap(S, "sam") == 5, "%d, %d" % [F.cap(S, "ciws"), F.cap(S, "sam")]); ok("at every base", g.sites[0].all(func(s): return F.cap(s, "sam") >= 4) and F.cap(F.post(0, g.points[0]), "sam") == 1)
	await _eye("runway_open", b, Vector3(0, 0, -520), Vector3(-420, 260, -560)); await _eye("runway_low", b, Vector3(-1200, 0, -640), Vector3(-160, 9, -12)); await _eye("runway_all", b, Vector3(0, 0, -300), Vector3(0, 1500, 900)); g.damage(b, 700.0, null, R.world(b, Vector3(0, 0, -400)), w)
	for i in 4: g.damage(b, 300.0, null, R.world(b, Vector3(-300 + i * 100, 0, -400)), w)
	ok("the first runway closed, the base goes on", b.shut and R.works(b, true) and g.ops.ok(b) and R.eta(b) > 0); for i in 4: g.damage(e, 300.0, null, R.world(e, Vector3(-300 + i * 100, 0, 0)), w)
	ok("both closed", e.shut and not g.ops.ok(b), R.why(0, "jet")); ok("both closed looks right", g.cnd.of(e).s.begins_with("closed"), g.cnd.of(e).s)
	var s0: float = g.sup[0]; var n: int = g.ents.size(); g.sup[0] = 100.0; s0 = 100.0; F.sell(e); ok("taken down", F.strip(S) == null and g.sup[0] > s0 and g.ents.size() == n - 1 and F.cap(S, "ciws") == 10 and not S.has("strip"), "%s, supply %.0f to %.0f of %.0f, %d to %d, %d" % [F.strip(S), s0, g.sup[0], T.storage(), n, g.ents.size(), F.cap(S, "ciws")])
func _runway_fly(f: String, back: bool) -> void: # planes that land and planes that take off at the same time, waiting planes on the stands, either runway closed
	var S := await _runway_start(f, "ru" if f != "ru" else "us"); var F = g.fort; var O = g.ops; var b: Ent = F.air_of(S); var fac: String = b.fac; g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); if back: O.dirs[b] = -O.dir(b)
	var p: Vector2 = F.strip_at(S); var strip: Ent = F.put("strip", 0, p.x, p.y, b.yaw, fac, S); var D: float = O.dir(b); print("direction ", D); var near := [1e9, ""]; var tag := f + ("_back" if back else ""); var t := 0.0
	var log_ := {}; var L := []; var W := []
	var go := func(until: Callable, most: float) -> float: # runs until everybody is done; writes down who used which runway, and how close they came
		var t0 := t
		while t - t0 < most and not until.call():
			g.step(.05); t += .05; var tick := int(roundf(t * 20)); if tick % 400 == 0: await frames(1)
			for u in L:
				if not u.alive or u.op.is_empty(): continue
				var q: Dictionary = log_.get_or_add(u, {}); if u.op.st == "in" and not q.has("land"): q.land = -640 if absf(O.here(u).y + 640) < 40 else -400
				if u.op.st == "final" and not q.has("busy"): q.busy = W.any(func(v): return v.op.get("st", "") in ["taxi", "roll"])
				if u.op.st == "in" and u.op.has("cr") and not q.has("cross"): q.cross = t
				if u.op.st == "roll": q.off = roundi(O.here(u).y / 240.0) * 240; q.gone = t
			if tick % 5 != 0: continue
			var Q: Array = L.filter(func(u): return u.alive and u.gnd or u.alive and not u.op.is_empty() and u.op.st in ["climb", "final"] and u.pos.y < b.pos.y + 25)
			for i in Q.size(): for j in range(i): var d: float = Q[i].pos.distance_to(Q[j].pos) - (Q[i].r + Q[j].r) * .7; if d < near[0]: near = [d, "%.0f s: %s %s %v and %s %s %v" % [t, Q[i].type, Q[i].op.st, O.here(Q[i]).round(), Q[j].type, Q[j].op.st, O.here(Q[j]).round()]]
		return t - t0
	var fly := func(ty: String, i: int) -> Ent: var u: Ent = g.make_unit(ty, 0, b.pos + Vector3(0, 2500, 0), 0.0, false, 1, fac); u.extra = true; O.lift(u, 1400.0 + i * 60); var a: Vector3 = b.pos + Vector3(cos(i * 1.7) * 8000, 0, sin(i * 1.7) * 8000); u.pos.x = a.x; u.pos.z = a.z; O.home(u, b); u.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); u.ord.parked = true; return u
	# eight land while eight take off
	for i in 8: L.append(fly.call("jet" if i % 4 else "bomber", i))
	var H := L.duplicate(); for i in 8: var u := hangar("jet" if i % 4 else "bomber", b, fac); if u != null: W.append(u); L.append(u); u.ord = g.tr.order_at(0, 0); u.ord.parked = true
	await go.call(func(): return H.any(func(u): return u.op.get("st", "") == "final" and O._togo(u) < 5000), 300.0); for u in W: u.ord = {}
	var shot := false; var both: float = await go.call(func():
		return H.all(func(u): return u.gnd and u.op.st == "park") and W.all(func(u): return u.op.is_empty()), 900.0)
	ok(tag + ": all are down and up", H.all(func(u): return u.gnd and u.op.st == "park") and W.all(func(u): return u.op.is_empty()), "%.0f s; %s" % [both, L.filter(func(u): return log_.get(u, {}).is_empty()).map(func(u): return [u.type, u.op.get("st", "")])])
	ok("they land on the second runway while others take off", H.all(func(u): return not log_[u].busy or log_[u].land == -640) and H.filter(func(u): return log_[u].busy).size() >= 3, str(H.map(func(u): return [log_[u].busy, log_[u].land]))); ok("and all of them come across", H.all(func(u): return log_[u].get("land", 0) == -400 or log_[u].has("cross"))); ok("takeoffs from the first one", W.all(func(u): return log_[u].get("off", 0) == -480), str(W.map(func(u): return log_[u].get("off", 0)))); ok("nobody drives through another one", near[0] > 0, "%.1f m to spare: %s" % near)
	# waiting planes stay on the stands while enough are left
	var on: int = H.filter(func(u): return not O._hall(u)).size(); ok("they wait on the stands", on >= 6 and O.stands_left(b, false) >= O.KEEP[0], "%d of 8 on stands, %d small and %d heavy left" % [on, O.stands_left(b, false), O.stands_left(b, true)]); await _eye("runway_stands_" + tag, b, Vector3(0, 0, -120), Vector3(0, 420, -560))
	var m: int = O.stands_left(b, false) + 3; for i in m: var u := hangar("jet", b, fac); if u != null: u.ord = g.tr.order_at(0, 0); u.ord.parked = true; L.append(u); H.append(u)
	await go.call(func(): return O.stands_left(b, false) >= O.KEEP[0] and H.all(func(u): return u.op.st == "park"), 600.0); ok("with few left they go into the hangars", O.stands_left(b, false) >= O.KEEP[0] and H.any(func(u): return O.inside(u)) and H.any(func(u): return not O._hall(u)), "%d stands left, %d in hangars" % [O.stands_left(b, false), H.filter(func(u): return O.inside(u)).size()])
	# the first runway closed: all go from the second one
	for i in 4: g.damage(b, 300.0, null, g.rep.world(b, Vector3(-200 + i * 100, 0, -400)), g.W.jdam)
	ok("the first runway is closed", b.shut and O.ok(b)); for h in b.hits: h.work = 1e9
	var A := H.slice(0, 6); for u in A: log_.erase(u); u.ord = {}
	var one: float = await go.call(func(): return A.all(func(u): return u.op.is_empty()), 600.0); ok("takeoffs from the second one", A.all(func(u): return log_.get(u, {}).get("off", 0) == -720), "%.0f s, %s" % [one, A.map(func(u): return log_.get(u, {}).get("off", 0))])
	for i in A.size(): var u: Ent = A[i]; log_.erase(u); O.home(u, b); u.ord = g.tr.order_at(0, 0); u.ord.parked = true
	one = await go.call(func(): return A.all(func(u): return u.gnd and u.op.st == "park"), 900.0); ok("and they land on it", A.all(func(u): return log_.get(u, {}).get("land", 0) == -640), "%.0f s, %s" % [one, A.map(func(u): return [log_.get(u, {}).get("land", 0), u.op.get("st", "")])])
	# the second one closed: as before
	b.hits = []; b.shut = false; b.hp = b.d.hp; for i in 4: g.damage(strip, 300.0, null, g.rep.world(strip, Vector3(-200 + i * 100, 0, 0)), g.W.jdam)
	for h in strip.hits: h.work = 1e9
	ok("the second runway is closed", strip.shut and O.ok(b)); for u in A.slice(0, 3): u.ord = {}
	await go.call(func(): return A.slice(0, 3).all(func(u): return u.op.is_empty()), 600.0); for u in A.slice(0, 3): log_.erase(u); O.home(u, b); u.ord = g.tr.order_at(0, 0); u.ord.parked = true
	one = await go.call(func(): return A.all(func(u): return u.gnd and u.op.st == "park"), 900.0); ok("they land on the first one", A.slice(0, 3).all(func(u): return log_.get(u, {}).get("land", 0) == -400), "%.0f s, %s" % [one, A.map(func(u): return [log_.get(u, {}).get("land", 0), u.op.get("st", "")])]); ok("never through each other", near[0] > 0, "%.1f m to spare: %s" % near); ok("no runway stays taken", not O.run.has(b) and not O.run2.has(b), "%s %s" % [O.run.has(b), O.run2.has(b)])
func _runway_rest() -> void:
	var S := await _runway_start("us", "ru"); var F = g.fort; var T = g.tech; var Q = F.sets; var b: Ent = F.air_of(S); for id in T.WORKS: T.give(0, id); T.give(1, id)
	var settle := func() -> void:
		for i in 6000:
			if Q.wait.all(func(q): return q.x != INF): return
			Q.update(.001); g.col.update(.001); OS.delay_msec(1)
	# "Everything"
	g.sup[0] = 0.0; var B: Dictionary = Q.bill(0, "all", S); var kinds := {}; for ty in B.L: kinds[ty] = kinds.get(ty, 0) + 1
	ok("everything, the old ones too", kinds.has("aaa") and kinds.has("ciws") and kinds.has("msl") and kinds.has("sam") and kinds.has("rdo") and not kinds.has("lab") and not kinds.has("strip") and kinds.keys().all(func(ty): return kinds[ty] == F.cap(S, ty)), "%d for %d supply: %s" % [B.L.size(), B.cost, kinds]); ok("one of each first", B.L.slice(0, kinds.size()).all(func(ty): return B.L.count(ty) > 0 and B.L.find(ty) < kinds.size()))
	var t0 := Time.get_ticks_msec(); ok("ordered", Q.add(0, "all", S) == B.L.size()); settle.call(); var n: int = Q.waits(0).size(); ok("nearly all have a place", n >= B.L.size() * .85, "%d of %d, %d ms" % [n, B.L.size(), Time.get_ticks_msec() - t0]); ok("none on the second runway", Q.waits(0).all(func(q): return not F.in_way(b, q.x, q.z, g.FAC.us.sdef[q.ty].r)))
	g.sup[0] = Q.SPARE * T.k() - 1; for i in 5: Q.update(1.01)
	ok("leaves supply for other things", F.jobs.is_empty()); g.sup[0] = 200.0; for i in 4: Q.update(1.01)
	ok("builds with what is left over", F.jobs.size() >= 1 and g.sup[0] >= Q.SPARE * T.k() - 1, "%d begun, %.0f supply left" % [F.jobs.size(), g.sup[0]]); var slot := "test_ev%d" % OS.get_process_id(); g.save.write(slot); var was := str(Q.pack()); Q.clear(); g.save.load_game(slot); DirAccess.remove_absolute(g.save.path(slot)); await frames(3); quiet(); g.S.size = 64; g.set_process(false); F.auto = [false, false]; T.auto = [false, false]; ok("saved", str(Q.pack()) == was); Q.stop(0); S = field(0).site; b = F.air_of(S)
	g.hud.fort.toggle(); g.hud.fort.show(S); g.set_process(true); g.still = true; await frames(20); await snap("runway_sets"); g.hud.fort.arm("strip"); await frames(60); await snap("runway_armed"); g.hud.fort.toggle(); g.still = false; g.set_process(false)
	# a defence that was destroyed
	for j in F.jobs.duplicate(): F._forget(j)
	var s: Vector2 = F.spot(0, "ciws", S); var e: Ent = F.put("ciws", 0, s.x, s.y, 0.0, "us", S); var at := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); g.kill(e, null); var w: float = F.hold(0, S, "ciws"); ok("a wait before the next one", w >= 300 and w <= 900 and F.why(0, "ciws", at.x, at.y).contains("just destroyed"), "%.0f s: %s" % [w, F.why(0, "ciws", at.x, at.y)]); ok("only this type, only here", F.hold(0, S, "aaa") == 0 and g.sites[0].all(func(q): return is_same(q, S) or F.hold(0, q, "ciws") == 0) and F.hold(1, S, "ciws") == 0)
	g.sup[0] = 500.0; ok("not with supply either", not F.start(0, "ciws", at.x + 30, at.y)); Q.wait.append(Q._row([0, "ciws", "us", S.n, false, INF, INF], 0)); for i in 60: Q.update(1.01)
	ok("an order waits", Q.waits(0).size() == 1 and F.count(S, "ciws") == 0); g.save.write(slot); g.save.load_game(slot); DirAccess.remove_absolute(g.save.path(slot)); await frames(3); quiet(); g.S.size = 64; g.set_process(false); F.auto = [false, false]; T.auto = [false, false]; S = field(0).site; b = F.air_of(S); ok("the wait is saved", absf(F.hold(0, S, "ciws") - w) < 3, "%.0f s" % F.hold(0, S, "ciws")); for i in int(w) + 2: F.update(1.0)
	ok("then it can be built", F.hold(0, S, "ciws") == 0); for i in 8: g.bri.update(.1)
	g.sup[0] = 500.0; for i in 400: Q.update(1.01); g.col.update(.01); OS.delay_msec(1); if F.count(S, "ciws") > 0: break
	ok("and the order is carried out", F.count(S, "ciws") == 1 and Q.waits(0).is_empty()); for j in F.jobs.duplicate(): F._forget(j)
	s = F.spot(0, "aaa", S); e = F.put("aaa", 0, s.x, s.y, 0.0, "us", S); F.sell(e); ok("no wait after taking one down", F.hold(0, S, "aaa") == 0)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; var post: Dictionary = F.post(0, P); F.posts[0][P.n] = post; F.put("aaa", 0, P.x + 60, P.z, 0.0, "us", post); P.owner = 1; F.update(1.0); ok("nor with a flag that falls", F.down[0].is_empty(), str(F.down[0])); P.owner = 0
	# defences that stand in the way, from an older saved game
	var a: Vector3 = g.rep.world(b, Vector3(200, 0, -600)); e = F.put("sam", 0, a.x + Map.ox, a.z + Map.oz, 0.0, "us", S); g.sup[0] = 200.0; var p: Vector2 = F.strip_at(S); ok("begins all the same", F.start(0, "strip", p.x, p.y)); ok("money back and on the list", not e.alive and absf(g.sup[0] - (20 + F.price("sam"))) < 1 and Q.waits(0).size() == 1 and Q.waits(0)[0].ty == "sam", "%.0f supply, %s, %s" % [g.sup[0], e.alive, Q.waits(0).map(func(q): return q.ty)]); Q.stop(0)
	# Red builds one, too, and its bombers know what to do with ours
	F.auto = [false, true]; for i in 900: F.fund[1] = 200.0; g.sup[1] = 400.0; F.update(1.0); if i % 50 == 0: await frames(1); if g.sites[1].any(func(q): return F.strip(q) != null): break
	var R: Array = g.sites[1].filter(func(q): return F.strip(q) != null); ok("Red builds one", R.size() == 1, "%d s, knows it: %s, plan %s, fund %.0f, %s" % [F.t, F.maker(1, "strip"), F.plan[1].get("ty", "-"), F.fund[1], g.sites[1].map(func(q): return [q.n, F.fits("strip", q), F.built(q).size(), F.jobs.filter(func(j): return j.t == 1).size(), F.why(1, "strip", F.strip_at(q).x, F.strip_at(q).y) if F.air_of(q) != null else "-"]) + [F.no_room]]); if R.is_empty(): return
	var r: Ent = F.strip(R[0]); ok("it stands where it belongs", r.fac == F.air_of(R[0]).fac and absf(g.rep.local(F.air_of(R[0]), r.pos).z + 640) < 1); ok("hidden until somebody sees it", not g.fog.known(r)); g.fog.find(r); ok("then on every map", g.fog.known(r) and g.fog.target(0, r))
func _halls_save() -> void: # the planes of a saved game that circle over their airbase, or wait on its stands
	var slot := ""; for q in OS.get_cmdline_user_args(): if q.begins_with("--load="): slot = q.substr(7)
	if slot == "" or not g.save.load_game(slot): print("no save"); return
	g.hud.menu.hide(); g.hud.spawn_box.hide(); await frames(10); g.set_process(false); var O = g.ops; var L: Array = g.live.filter(func(u): return u.team == 0 and u.dom == "jet" and O.big(u.d) and not u.op.is_empty() and not u.is_player)
	var say := func(t: float) -> void:
		var N := {}; for u in L: var k: String = "lost" if not u.alive else "flying" if u.op.is_empty() else "in a hangar" if O.inside(u) else u.op.st; N[k] = N.get(k, 0) + 1
		print("SIM %4.0f s: " % t, N)
	print("SIM %d heavy planes: %s" % [L.size(), L.map(func(u): return u.type)]); var t := 0.0; var end := 900.0; say.call(0.0)
	while t < end and L.any(func(u): return u.alive and u.op.get("st", "") in ["inb", "final"]):
		g.step(.05); t += .05; if int(t * 20) % 1200 == 0: say.call(t)
		if int(t * 20) % 200 == 0: await frames(1)
	say.call(t); ok("nobody circles any more", not L.any(func(u): return u.alive and u.op.get("st", "") in ["inb", "final"]), "after %.0f s" % t)
func _halls(f: String, back: bool) -> void: # heavy bombers that wait go from the stands into the hangars, all of them land, all of them come out again. back: the other direction of the runway
	g.S.mode = "capture"; g.S.size = 4; g.S.start = 4; g.S.side = "th"; g.S.role = "command"; g.S.fb = f; g.S.fr = "us" if f != "us" else "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(10); quiet(); g.cmd.set_auto(0); g.set_process(false); g.hud.hide(); g.cmd.hide()
	var O = g.ops; var b := field(0); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); if back: O.dirs[b] = -O.dir(b)
	var L := []; var Y: Array = O._y(b); print("runway ", O.dir(b), ", yard ", Y)
	for i in 14:
		var u: Ent = g.make_unit("sbomb" if i % 7 != 6 else "bomber", 0, b.pos + Vector3(0, 2500, 0), 0.0, false, 1, f); u.extra = true; L.append(u); O.lift(u, 1500.0 + i * 60); var p: Vector3 = b.pos + Vector3(cos(i) * 9000, 0, sin(i) * 9000); u.pos.x = p.x; u.pos.z = p.z; O.home(u, b)
	for i in 6: var u := hangar("jet", b, f); u.ord = g.tr.order_at(0, 0); u.ord.parked = true; L.append(u)
	for u in L: u.ord = g.tr.order_at(b.pos.x + Map.ox, b.pos.z + Map.oz); u.ord.parked = true
	var see := func(n: String, x: float, z: float, off: Vector3) -> void:
		var p: Vector3 = g.rep.world(b, Vector3(x, 0, z)); g.cam.position = p + off.rotated(Vector3.UP, b.yaw); g.cam.look_at(p); g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
		await frames(20); await snap(n)
	var t := 0.0; var near := [1e9, ""]; var again := {}; var was := {}; var down := {}; var into := {}; var moved := {}; var tail := false; var tag := f + ("_back" if back else "")
	var close := func() -> void:
		var Q: Array = L.filter(func(u): return u.alive and u.gnd)
		for i in Q.size(): for j in range(i):
			var d: float = Q[i].pos.distance_to(Q[j].pos) - (Q[i].r + Q[j].r) * .7
			if d < near[0]: near[0] = d; near[1] = "%.0f s: %d %d, %s %s %v and %s %s %v" % [t, L.find(Q[i]), L.find(Q[j]), Q[i].type, Q[i].op.st, O.here(Q[i]).round(), Q[j].type, Q[j].op.st, O.here(Q[j]).round()]
	while t < 2400 and L.any(func(u): return u.alive and not (u.gnd and u.op.get("st", "") == "park" and (O.inside(u) or not O._hall(u)))):
		g.step(.05); t += .05; if int(t * 20) % 80 == 0: close.call(); if int(t * 20) % 400 == 0: await frames(1)
		for u in L:
			var s: String = u.op.get("st", ""); if was.get(u, "") == "final" and s == "inb": again[u] = again.get(u, 0) + 1; if again[u] > 3: print("%.0f %s goes around again: %.0f m to go, %.0f m high, %.0f m beside, %.0f m/s" % [t, u.type, O._togo(u), u.pos.y - b.pos.y, (u.pos - O.touch_at(b, O.big(u.d))).dot(O.ahead(b).cross(Vector3.UP)), u.speed])
			was[u] = s; if u.gnd and not down.has(u): down[u] = t
			if u.op.has("tow"): moved[u] = true
			if O.inside(u) and not into.has(u): into[u] = t - down[u]
		if not tail and L.any(func(u): return u.op.has("rev") and u.op.s > u.op.rev + 20 and O.big(u.d)): tail = true; await see.call("halls_in_" + tag, 1174, 60, Vector3(150, 60, 190))
	var Z: Array = L.filter(func(u): return O.inside(u)); var A: Array = L.filter(func(u): return u.gnd and not O._hall(u) and u.op.st == "park"); ok(tag + ": all of them wait at a place", Z.size() + A.size() == L.size() and Z.size() >= 8 and A.size() >= 1, "%d in hangars, %d on stands of %d after %.0f s, not: %s" % [Z.size(), A.size(), L.size(), t, L.filter(func(u): return not u in Z and not u in A).map(func(u): return [u.type, u.op.get("st", "air"), u.op.get("spot", -9), u.op.get("t", 0)])])
	var H: Array = L.slice(0, 14); H = H.filter(func(u): return O.inside(u)); ok("those who land go straight to their place", not L.any(func(u): return moved.has(u)) and H.all(func(u): return into.has(u)), "%d moved over from a stand, %.0f to %.0f s from the touchdown to the hangar" % [L.filter(func(u): return moved.has(u)).size(), H.map(func(u): return into.get(u, 9999.0)).min(), H.map(func(u): return into.get(u, 9999.0)).max()])
	ok("nobody drives through another one", near[0] > 0, "%.1f m to spare: %s" % near); ok("they face the door", Z.all(func(u): return absf(angle_difference(u.yaw, O.face(u))) < .1)); ok("some stands stay free", O.stands_left(b, true) >= O.KEEP[1] and O.stands_left(b, false) >= O.KEEP[0], "%d heavy, %d small" % [O.stands_left(b, true), O.stands_left(b, false)]); ok("nobody goes around again and again", again.values().all(func(n): return n < 4), str(again.values()))
	ok("mended and rearmed", Z.all(func(u): return not O.needs(u) and u.op.st == "park")); ok("the list says where", O.doing(Z[0])[0].begins_with("In a hangar"), O.doing(Z[0])[0])
	await see.call("halls_" + tag, 1110, 60, Vector3(-60, 330, 420)); await see.call("halls_low_" + tag, 1174, 0, Vector3(20, 12, 75)); await see.call("halls_base_" + tag, 700, -120, Vector3(0, 900, -1100)); await see.call("halls_south_" + tag, 1174, 140, Vector3(-150, 45, -110))
	var W: Ent = Z.filter(func(u): return O.big(u.d))[0]; g.cmd.possess(W); ok("the player gets it in front of the hangar", absf(O.here(W).y - 69) < 42 and not O.inside(W), str(O.here(W))); var c: Vector3 = g.rep.local(b, O.view(W, W.pos - W.fwd * 90 + Vector3(0, 15, 0))); ok("the camera is not in the hangar", c.z > 18 and c.z < 120, str(c)); g.cmd.unpossess(); g.set_process(false)
	for u in L: u.ord = {}
	t = 0.0; near[0] = 1e9; var up := {}
	while t < 1500 and L.any(func(u): return u.alive and not up.has(u)):
		g.step(.05); t += .05; if int(t * 20) % 80 == 0: close.call(); if int(t * 20) % 400 == 0: await frames(1)
		for u in L: if not u.gnd and not up.has(u): up[u] = t; u.alive = false; u.node.queue_free()
	ok("all of them take off again", up.size() == L.size(), "%d of %d, the first after %.0f s, the last after %.0f s, on the ground: %s" % [up.size(), L.size(), up.values().min() if not up.is_empty() else 0, up.values().max() if not up.is_empty() else 0, L.filter(func(u): return not up.has(u)).map(func(u): return [u.type, u.op.st, O.here(u).round(), O.wait_for(u)])]); ok("nobody drives through another one on the way out", near[0] > 0, "%.1f m to spare: %s" % near)
func _rush(f: String) -> void:
	g.S.mode = "capture"; g.S.size = 4; g.S.start = 4; g.S.side = "th"; g.S.role = "command"; g.S.fb = f; g.S.fr = "us" if f != "us" else "ru"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(10); quiet(); g.cmd.set_auto(0); g.set_process(false); g.hud.hide(); g.cmd.hide()
	var O = g.ops; var b := field(0); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); var L := []; var T := ["jet", "lfgt", "hfgt", "cas"]
	for i in 60:
		var u := hangar(T[i % 4], b, f); if u == null: break
		L.append(u); u.ord = g.tr.order_at(0, 0); u.ord.parked = true
	ok(f + ": twenty fighters at one base", L.size() >= 20, "%d places" % L.size()); var big_ := 0
	for i in 40:
		var u := hangar("bomber", b, f); if u == null: break
		big_ += 1 if u.op.b == b else 0; u.set_meta("big", true); L.append(u); u.ord = g.tr.order_at(0, 0); u.ord.parked = true
	await sim(.2); var near := 1e9; for i in L.size(): for j in range(i): near = minf(near, L[i].pos.distance_to(L[j].pos))
	ok("places for bombers", big_ >= 21, str(big_)); ok("room between them", near > 18, "closest %.1f m, %d bombers" % [near, big_])
	var see := func(n: String, p: Vector3, off: Vector3) -> void:
		g.cam.position = p + off; g.cam.look_at(p); g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
		await frames(25); await snap(n)
	await see.call("rush_" + f, g.rep.world(b, Vector3(0, 0, -150)), Vector3(0, 260, -330).rotated(Vector3.UP, b.yaw)); await see.call("rush_low_" + f, g.rep.world(b, Vector3(90, 0, -110)), Vector3(-60, 14, -100).rotated(Vector3.UP, b.yaw))
	for u in L.duplicate(): if u.has_meta("big"): g.ents.erase(u); u.alive = false; u.node.queue_free(); L.erase(u)
	L = L.slice(0, 20); for u in g.ents: if u.unit and u.dom == "jet" and u.alive and not L.has(u): u.alive = false; u.node.queue_free()
	for u in L: u.ord = {}
	var t := 0.0; var off := {}; var gap := 1e9; var two := 0; var shot := false
	while t < 900 and L.any(func(u): return u.alive and u.gnd):
		g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
		var R: Array = L.filter(func(u): return u.alive and u.gnd and O.here(u).y < O.HOLD - 12); two = maxi(two, R.size()); for i in R.size(): for j in range(i): gap = minf(gap, R[i].pos.distance_to(R[j].pos))
		for u in L: if not u.gnd and not off.has(u): off[u] = t
		if not shot and R.size() == 2 and off.size() > 3: shot = true; await see.call("rush_go_" + f, R[0].pos, Vector3(-70, 45, 70).rotated(Vector3.UP, b.yaw))
	var W := off.values(); W.sort(); ok("all of them take off", W.size() == L.size() and L.all(func(u): return u.alive), "%d of %d, the last after %.0f s, one every %.1f s, first %.0f s" % [W.size(), L.size(), W[-1], (W[-1] - W[0]) / maxf(1, W.size() - 1), W[0]]); ok("one lines up while the other rolls", two == 2 and gap > 25, "at most %d on the runway, closest %.0f m" % [two, gap])
	var A := L.slice(0, 8); for u in L.slice(8): u.alive = false; u.node.queue_free()
	for u in A: O.home(u)
	t = 0.0; var roll := {}; var done := {}; var td := {}; var again := 0; var was := {}
	while t < 900 and A.any(func(u): return u.alive and not done.has(u)):
		g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
		for u in A:
			var s: String = u.op.get("st", ""); if was.get(u, "") == "final" and s == "inb": again += 1
			was[u] = s; if s == "in" and not td.has(u): td[u] = [t, O.here(u)]
			if s == "in" and not roll.has(u) and O.here(u).y > O.HOLD - 12: roll[u] = [t - td[u][0], absf(O.here(u).x - td[u][1].x)]
			if s == "serve" and not done.has(u): done[u] = t - td[u][0]
	var X := roll.values(); ok("eight land", done.size() == 8, "%d in %.0f s, %d went around" % [done.size(), t, again]); if not X.is_empty(): ok("a short landing roll", X.all(func(q): return q[1] < 1100 and q[0] < 30), "%.0f to %.0f m, %.0f to %.0f s on the runway, %.0f s to the stand" % [X.map(func(q): return q[1]).min(), X.map(func(q): return q[1]).max(), X.map(func(q): return q[0]).min(), X.map(func(q): return q[0]).max(), done.values().max()])
func _birds(ca: int) -> void: # F-22, SR-71 and Chinook of the US (src/js/birds.js)
	g.S.size = 64; g.S.start = 30; g.S.prog = true; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.set_process(false); g.sup = [3000.0, 0.0]; var T = g.tech
	var b: Ent = null
	for s in g.sites[0]: for e in s.structs: if e.type == "air" and b == null: b = e
	if ca == 5:
		for ty in ["f22", "sr71", "ch47"]:
			ok(ty + " has to be researched", T.gen(0, ty) == -1 and T.TREE.has(ty + "2")); T.give(0, ty + "2"); ok("then it can be built", g.avail(0, ty) and g.udef(0, ty).only == "us", g.udef(0, ty).n)
			ok("Russia never gets it", T.gen(1, ty) == -1 and not T.all(1).any(func(p): return ty in p)); ok("a name everywhere", g.cmd.SHORT.has(ty) and g.yard.TIME.has(ty) and g.group(ty) != "Others")
		ok("Blue sees them in its lists", g.ORDER.has("f22")); g.hud.toggle_tech(); g.hud.treev.go("Air"); await frames(6); await snap("birds_tree"); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.treev.box.get_global_rect())); g.hud.toggle_tech()
		g.S.fb = "cn"; ok("no card for China", T.foreign("f222", "cn") and T.gen(0, "f22") == -1); g.S.fb = "mix"; g.view[0] = "us"; ok("with all arsenals the US part has it", T.gen(0, "f22") == 1 and T.maker(0, "f22") == "us"); g.view[0] = "ru"; ok("not the Russian part", T.gen(0, "f22") == -1 and T.maker(0, "f22") == "us"); g.view[0] = "us"; g.S.fb = "us"
		# every one of them close up on the ground at a base
		var x := -60.0; var U := []
		for ty in ["f22", "sr71", "ch47"]:
			var p: Vector3 = g.rep.world(b, Vector3(x, 0, -150)); var u: Ent = g.make_unit(ty, 0, p, b.yaw, false, 1, "us"); u.extra = true; u.gnd = ty != "ch47"; u.pos.y = Map.gh(p) + g.ops.gy(u); x += 50; U.append(u)
		g.hud.hide(); g.cmd.hide(); g.cam.position = g.rep.world(b, Vector3(-20, 14, -205)); g.cam.look_at(g.rep.world(b, Vector3(-10, 0, -150))); await settle(20); for u in U: g.sync(u, 0)
		await frames(2); await snap("birds_ground"); g.hud.show(); g.cmd.show()
	if ca == 6: # the Blackbird flies from its base to a place far away, sees what stands there, passes over it again and again, and lands
		T.give(0, "sr712"); var far: Dictionary = {}; var fd := 0.0
		for s in g.sites[1]: var d := Vector2(s.x - b.pos.x - Map.ox, s.z - b.pos.z - Map.oz).length(); if d > fd: fd = d; far = s
		var u := hangar("sr71", b, "us"); g.live.append(u)
		u.ord = g.tr.order_at(far.x, far.z); u.ord.keep = true; u.direct = true; g.pick_goal(u); var t := 0.0; var up := 0.0; var m3 := 0.0; var top := 0.0; var hi := 0.0; var seen := 0; var passes := 0; var was := false; var fired := 0; var hurt := 0
		while t < 2400 and u.alive and passes < 3:
			g.step(.1); t += .1; if up == 0 and not u.gnd: up = t
			top = maxf(top, g.mach(u)); hi = maxf(hi, u.pos.y); if m3 == 0 and g.mach(u) > 3: m3 = t
			var near := Vector2(far.x - u.pos.x - Map.ox, far.z - u.pos.z - Map.oz).length() < 6000; if near and not was: passes += 1; print("  over it after %.0f s, Mach %.2f, %.0f m, spotted %d" % [t, g.mach(u), u.pos.y, g.spotted[0].size()])
			was = near; seen = maxi(seen, g.spotted[0].keys().filter(func(e): return e.alive and e.pos.distance_to(Map.local(far.x, far.z)) < 60000).size()); for p in g.projs: if p.get("tgt") == u and not p.has("cnt"): p.cnt = 1; fired += 1
			if int(t * 10) % 200 == 0: await frames(1)
		ok("Mach 3.2 at 24 km", top > 3.0 and top < 3.4 and hi > 23000, "Mach %.2f, %.0f m, in the air after %.0f s, Mach 3 after %.0f s" % [top, hi, up, m3]); ok("it passes over the place again and again", passes == 3 and u.alive, "%d passes in %.0f s over %.0f km, %d missiles fired at it, health %.0f of %.0f" % [passes, t, fd / 1000, fired, u.hp, u.d.hp]); var there: int = g.ents.filter(func(e): return e.unit and e.team == 1 and e.alive and e.pos.distance_to(Map.local(far.x, far.z)) < 40000).size(); ok("it shows what is there", seen >= mini(there, 5) * .8, "%d of %d" % [seen, there]); ok("a jammer does nothing to it", u.jam == 0.0)
		if u.alive:
			g.sync(u, 0); g.hud.hide(); g.cmd.hide(); g.cam.position = u.pos + Vector3(22, 9, 30); g.cam.look_at(u.pos); await settle(12); g.sync(u, 0); await frames(2); await snap("birds_sr71"); g.hud.show(); g.cmd.show()
			u.ord = {}; g.ops.home(u); var t1 := 0.0; while t1 < 2400 and u.alive and not (u.gnd and absf(u.speed) < 1 and u.op.get("st", "") in ["serve", "park"]): g.step(.1); t1 += .1; if int(t1 * 10) % 200 == 0: await frames(1)
			ok("it comes home and lands", u.alive and u.gnd, "%.0f s, %s" % [t1, u.op.get("st", "")])
	if ca == 7: # the Chinook takes 33 soldiers to a flag; the F-22 against two Su-35
		T.give(0, "ch472"); T.give(0, "inf2"); var P: Dictionary = g.points[0]; for q in g.points: if q.owner != 0 and Vector2(q.x - b.pos.x - Map.ox, q.z - b.pos.z - Map.oz).length() < Vector2(P.x - b.pos.x - Map.ox, P.z - b.pos.z - Map.oz).length() or P.owner == 0: P = q
		var p: Vector3 = g.rep.world(b, Vector3(0, 0, -300)); p.y = Map.gh(p) + 2; var h: Ent = g.make_unit("ch47", 0, p, b.yaw, false, 1, "us"); g.live.append(h); h.men = 33; g.S.size = 256; g.S.start = 100; g.sup[0] = 3000.0; var n: int = g.tr.load_squad(h, 33); g.S.size = 1; ok("33 soldiers fit in", n == 33 and h.cargo.size() == 33, "%d %s" % [n, g.tr.lack])
		h.ord = g.tr.order_at(P.x, P.z); g.tr.rethink(h); var t := 0.0; var v := 0.0; while t < 1500 and h.alive and h.cargo.size() > 0: g.step(.1); t += .1; v = maxf(v, Vector2(h.vel.x, h.vel.z).length()); if int(t * 10) % 200 == 0: await frames(1)
		for i in 20: g.step(.05)
		var men: Array = g.live.filter(func(e): return e.alive and e.kin == "inf" and e.team == 0 and e.pos.distance_to(h.pos) < 200); ok("all get out at the flag", h.alive and h.cargo.is_empty() and men.size() > 25, "%.0f s, %d soldiers near it, top speed %.0f m/s, alive %s, %.0f m from the flag of %d" % [t, men.size(), v, h.alive, h.pos.distance_to(g.ppos(P)), P.owner]); var close := 1e9
		for i in men.size(): for j in i: close = minf(close, men[i].pos.distance_to(men[j].pos))
		print("  closest two soldiers %.1f m" % close); g.sync(h, 0); g.hud.hide(); g.cmd.hide(); g.cam.position = h.pos + Vector3(26, 10, 26); g.cam.look_at(h.pos); await settle(12); g.sync(h, 0); await frames(2); await snap("birds_ch47"); g.hud.show(); g.cmd.show()
		var won := 0; var lost := 0
		for k in 10: # one against one, near enough that they meet: without an order they only fly about. Measured on 2026-12-30: 19 to 2; against two at once 34 to 23
			var F: Ent = g.make_unit("f22", 0, Vector3(k * 200, 8000, -16000), 0.0, false, 1, "us"); var R := []; for i in 1: R.append(g.make_unit("hfgt", 1, Vector3(k * 200 + i * 400, 8000, 16000), PI, false, 1, "ru"))
			for q in [F] + R: q.extra = true; g.ops.lift(q, 8000.0); q.fwd = Vector3(0, 0, 1 if q == F else -1); q.vel = q.fwd * 250; q.speed = 250.0; g.live.append(q)
			var s := 0.0; while s < 420 and F.alive and R.any(func(q): return q.alive): g.step(.1); s += .1; if int(s * 10) % 200 == 0: await frames(1)
			won += R.filter(func(q): return not q.alive).size(); lost += int(not F.alive); for q in [F] + R: if q.alive: q.alive = false; q.node.queue_free()
			g.step(.05)
		ok("they meet", won + lost > 2); ok("the F-22 beats them", won > lost * 2, "%d Su-35 for %d F-22" % [won, lost])
func _rescue() -> void: # supply of a side without flags, and more units during a match
	g.S.mode = "capture"; g.S.size = 128; g.S.start = 30; g.S.side = "kh"; g.S.role = "command"; g.S.prog = true; g.S.fb = "us"; g.S.fr = "cn"; g.S.diff = 1; g.hud.menu.hide(); g.start(); await frames(6); quiet(); g.S.size = 128; g.cmd.set_auto(0); g.set_process(false); var T = g.tech; T.auto = [false, false]; g.fort.auto = [false, false]
	for p in g.points: p.owner = 0
	g.bri.recount(); await sim(3); ok("no flag: 4 supply a second", T.income(1) == 4.0 and T.income(0) != 4.0, "Red %.2f, Blue %.2f" % [T.income(1), T.income(0)]); g.sup = [100.0, 100.0]; await sim(20); ok("it arrives", absf(g.sup[1] - 180.0) < 1.0, "%.1f after 20 s" % g.sup[1])
	g.points[0].owner = 1; g.bri.recount(); await sim(3); ok("one flag: the usual income again", T.income(1) < 1.2 and T.income(1) >= 1.0, "%.2f" % T.income(1)); for p in g.points: p.owner = 1
	ok("the same for Blue", T.income(0) == 4.0); for p in g.points: p.owner = 0
	T.resize(128); var a: int = T.limit(0); g.opt.tab = "This match"; g.opt.open(); await frames(3); await snap("rush_settings"); var s: HSlider = g.opt.body.find_child("SizeSlider", true, false); ok("a slider in the settings", s != null); s.value = T.SIZES.size() - 1; ok("more units during the match", g.S.size == 256 and a == 128 and T.limit(0) == 256 and g.save.pack().S.size == 256, "%d, then %d" % [a, T.limit(0)]); await frames(2); ok("the page fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.opt.box.get_global_rect()), str(g.opt.box.get_global_rect())); g.opt.close(); g.set_process(true)
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func hold(k: Key, down: bool) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = down; Input.parse_input_event(e)
func lifters(role := "command") -> Callable: # transport planes, scripts/cargo.gd: an empty match, and the function that takes pictures
	g.S.mode = "capture"; g.S.size = 40; g.S.start = 40; g.S.side = "th"; g.S.fb = "mix"; g.S.fr = "mix"; g.S.role = role; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(10); quiet(); g.S.size = 40; g.cmd.set_auto(1); g.set_process(false)
	return func(n: String, p: Vector3, off: Vector3) -> void:
		var c: Camera3D = g.cam; c.position = p + off; c.position.y = maxf(c.position.y, Map.ghw(c.position) + 3); c.look_at(p); g.world.update(c.position + Vector3(Map.ox, 0, Map.oz), 40000); for e in g.live: if e.unit: g.sync(e, 0)
		g.hud.hide(); g.cmd.hide(); await frames(25); await snap(n)
func army_at(b: Ent, L: Array, f: String) -> Array: # units beside the hangars, where new ones start too
	var U := []; for i in L.size(): var p: Vector3 = g.rep.world(b, Vector3(-40 + i * 14, 0, 60)); p = g.col.open(p, 4.0); p.y = Map.gh(p); var u: Ent = g.make_unit(L[i], b.team, p, 0.0, false, 1, f); u.ord = g.tr.order_at(p.x + Map.ox, p.z + Map.oz); u.ord.done = g.match_t; u.goal = p; U.append(u) # they stay, or soldiers get into the carrier next to them
	return U
func upto(sec: float, f: Callable) -> float: # goes on until f says so; how long it took, or -1
	var t := 0.0
	while t < sec:
		if f.call(): return t
		g.step(.05); t += .05; if int(t * 20) % 25 == 0: await frames(1)
	return -1.0
func flag_at(b: Ent, near: float) -> Dictionary: var L: Array = g.points.filter(func(p): return g.ppos(p).distance_to(b.pos) > near); L.sort_custom(func(p, q): return g.ppos(p).distance_to(b.pos) < g.ppos(q).distance_to(b.pos)); return L[0]
func cargo() -> void: # the commander's airlift: by parachute, and from runway to runway
	var see: Callable = await lifters(); var H = g.haul; var C = g.cmd; var b := field(0); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz)
	var v := hangar("cargo", b, "us"); v.extra = false; ok("a C-17 at its stand", v != null and v.d.n.begins_with("C-17") and H.hold(v) == 18); await sim(3); ok("waits for its load", v.gnd and v.op.st == "park", str(C.doing(v))); await see.call("cargo_stand", v.pos, Vector3(38, 13, 44).rotated(Vector3.UP, v.yaw))
	var U := army_at(b, ["tank", "apc", "inf", "inf", "inf", "inf"], "us"); g.step(.05); var P := flag_at(b, 25000.0); C.sel = U.duplicate(); C.airlift(); ok("the next click says where to", C.armed == "lift"); C._strike(Vector2(P.x + 500, P.z)); ok("everybody is called", U.all(func(u): return u.ride == v) and v.job.wait.size() == 6, str(C.doing(U[0])) + str(C.doing(v)))
	var f1: Dictionary = g.save.pack(); ok("a save remembers who boards", f1.ents.any(func(q): return q is Dictionary and q.has("haul") and q.haul.w.size() == 6))
	var t: float = await upto(200, func(): return v.job.is_empty()); ok("all on board", t >= 0 and U.all(func(u): return u.in_v == v) and H.used(v) == 16, "%.0f s, %d of 18" % [t, H.used(v)]); t = await upto(300, func(): return not v.gnd); ok("takes off", t >= 0, "%.0f s later" % t)
	t = await upto(900, func(): return v.cargo.size() == 3); ok("they jump over the target", t >= 0 and H.agl(v) > 200 and H.agl(v) < 700, "%.0f s of flight, %.0f m high" % [t, H.agl(v)]); await sim(2.4); g._origin(U[0].pos.x + Map.ox, U[0].pos.z + Map.oz); g.step(.05)
	ok("parachutes", U.filter(func(u): return not u.fall.is_empty()).size() == 6); var k: Ent = U.filter(func(u): return u.type == "tank")[0]; g.sync(k, 0); await see.call("cargo_drop", k.pos, Vector3(32, 6, 38)); await see.call("cargo_stick", k.pos.lerp(v.pos, .5), Vector3(120, 10, 150))
	t = await upto(120, func(): return U.all(func(u): return u.fall.is_empty())); var far := 0.0; for u in U: if u.alive: far = maxf(far, Vector2(u.pos.x + Map.ox - P.x - 500, u.pos.z + Map.oz - P.z).length())
	ok("everybody lands near it", t >= 0 and U.all(func(u): return u.alive and absf(u.pos.y - Map.gh(u.pos)) < .3) and far < 900, "after %.0f s, at most %.0f m away" % [t, far]); await see.call("cargo_landed", k.pos, Vector3(14, 6, 16)); var p0 := world(k); await sim(20); ok("and goes on", U.any(func(u): return not u.ord.is_empty() or u.goal != Vector3.INF), "%.0f m driven" % world(k).distance_to(p0))
	t = await upto(1500, func(): return v.gnd and v.op.st == "park"); ok("the plane comes back and waits", t >= 0 and v.cargo.is_empty(), "%.0f s, %s" % [t, str(C.doing(v))])
	# the C-130 is too small for a tank; from one airbase to the other
	var w := hangar("cargo", b, "ru", false); g.kill(v, null); g.wr.clear(); w.extra = false; w.d = g.udef(0, "cargo", 0, "ru"); var T := army_at(b, ["tank", "hmv", "inf"], "ru"); g.step(.05); var b2 := field(0, 1); C.sel = [T[0]]; C.airlift(); C._strike(Vector2(b2.pos.x + Map.ox, b2.pos.z + Map.oz)); ok("too heavy for an An-12", T[0].ride == null and w.job.is_empty())
	C.sel = T.slice(1); C.airlift(); C._strike(Vector2(b2.pos.x + Map.ox, b2.pos.z + Map.oz)); t = await upto(200, func(): return w.job.is_empty()); ok("truck and soldier on board", t >= 0 and w.cargo.size() == 2)
	t = await upto(300, func(): return not w.gnd and w.op.is_empty()); w.pos = b2.pos + Vector3(-42000, 1500, -9000); w.path = PackedFloat64Array() # skips most of the way
	t = await upto(900, func(): return T[1].in_v == null); ok("unloaded on the ground at the other airbase", t >= 0 and w.gnd and T[1].alive and T[1].fall.is_empty() and T[1].pos.distance_to(b2.pos) < 900 and T[2].in_v == null, "%.0f s for %.0f km, %s" % [t, b.pos.distance_to(b2.pos) / 1000, [w.gnd, w.op.get("st"), w.op.b.site.n if w.op.has("b") else "", b2.site.n, T.map(func(u): return [u.type, u.alive, u.in_v == null, int(u.pos.distance_to(b2.pos))])]])
	var D: Array = g.awy.danger(0); var A := Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz); var B := Vector2(b2.pos.x + Map.ox, b2.pos.z + Map.oz); var ms := Time.get_ticks_usec(); var R: PackedVector2Array = g.awy.route(A, B, D); ok("a way round the missile sites", R.size() > 1 and D.size() > 2, "%d turns, %.1f ms" % [R.size() - 1, (Time.get_ticks_usec() - ms) / 1000.0])
	# shot down with everything on board; shot under the parachute
	var X := army_at(b2, ["inf", "hmv"], "ru"); for u in X: H.stow(u, w)
	g.damage(w, 1e6, null); ok("lost with its load", not w.alive and X.all(func(u): return not u.alive), str([w.alive, X.map(func(u): return [u.alive, u.in_v])])); g.set_process(true); g.hud.show()
func cargo3() -> void: # room, adding more while it loads, several drop places in one flight
	await lifters(); var H = g.haul; var C = g.cmd; var b := field(0); g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz)
	for f in g.FACS: var h: int = g.FAC[f].def.cargo.hold; ok("two tanks or four carriers, %s" % f, h >= 2 * H.WT.tank and h >= 4 * H.WT.apc, "%d" % h)
	var v := hangar("cargo", b, "us"); v.extra = false; g.step(.05); ok("an empty plane says what fits", "room for 2 tanks or 4 carriers" in C.doing(v)[0], C.doing(v)[0]); ok("the panel too", H.space(v) == "room for 2 tanks or 4 carriers")
	var U := army_at(b, ["apc", "apc"], "us"); var T := army_at(b, ["apc", "apc", "tank"], "us"); for u in T: u.pos += Vector3(0, 0, 60); u.pos.y = Map.gh(u.pos)
	for i in 4: g.tr.board(army_at(b, ["inf"], "us")[0], U[0])
	U[0].ord = g.tr._here(U[0]); U[0].ord.full = true # as after loading with G
	ok("soldiers in a carrier take no room", U[0].cargo.size() == 4 and H.weight(U[0]) == H.WT.apc); g.step(.05); var F: Array = g.points.filter(func(p): return H.dry(Vector2(p.x, p.z))); F.sort_custom(func(p, q): return Vector2(p.x, p.z).distance_to(Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz)) < Vector2(q.x, q.z).distance_to(Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz)))
	F = F.filter(func(p): return Vector2(p.x, p.z).distance_to(Vector2(b.pos.x + Map.ox, b.pos.z + Map.oz)) > 15000); var A := Vector2(F[0].x + 400, F[0].z); var B := Vector2(F[1].x + 400, F[1].z); if A.distance_to(B) < 6000: B = Vector2(F[4].x + 400, F[4].z)
	C.sel = U.duplicate(); C.airlift(); C._lift(A, true); ok("Shift + click keeps asking", C.armed == "lift" and C.drops.size() == 1 and v.job.is_empty(), g.hud.msg_s); C.map_t = 0; await frames(3); await snap("cargo_places"); C._lift(B); ok("the last click starts it", C.armed == "" and v.job.wait.size() == 2, g.hud.msg_s); ok("one for each place", U[0].spot != U[1].spot and [A, B].has(U[0].spot) and [A, B].has(U[1].spot)); ok("it says what still fits", "room for 1 tank or 2 carriers" in g.hud.msg_s)
	C.sel = [T[0]]; C.airlift(); C._lift(A); ok("one more while it loads", T[0].ride == v and v.job.wait.size() + v.cargo.size() == 3 and T[0].spot == A, g.hud.msg_s); C.sel = [T[2]]; C.airlift(); C._lift(A); ok("no room for a tank now", T[2].ride == null and "No room" in g.hud.msg_s, g.hud.msg_s)
	C.sel = [T[1]]; C.airlift(); C._lift(A); C.sel = [T[1]]; C.airlift(); C._lift(B); ok("another place for one of them", T[1].ride == v and T[1].spot == B, g.hud.msg_s); ok("now it is full", H.space(v) == "full" or H.room(v) == 2, H.space(v)); ok("both places are named", " then " in C.doing(v)[0], C.doing(v)[0])
	var fn := "drops%d" % OS.get_process_id(); g.save.enabled = true; var wrote: bool = g.save.write(fn); g.save.enabled = false; var D: Dictionary = g.save.pack(); ok("the places are saved", wrote and D.ents.filter(func(q): return q is Dictionary and q.has("spot")).size() == 4); DirAccess.remove_absolute(g.save.path(fn))
	var S4: Array = U[0].cargo.duplicate(); ok("nobody got out on the way", S4.size() == 4); var L := U + [T[0], T[1]]; var t: float = await upto(300, func(): return v.job.is_empty()); ok("four carriers on board", t >= 0 and v.cargo.size() == 4 and H.used(v) == 16, "%.0f s, %d of %d" % [t, H.used(v), H.hold(v)])
	var w0: Vector2 = Vector2(v.ord.x, v.ord.z); t = await upto(900, func(): return v.cargo.size() == 2); ok("two of them out at the first place", t >= 0, "%.0f s" % t); t = await upto(60, func(): return v.job.is_empty()); var o: Dictionary = v.ord; ok("on to the second", v.cargo.size() == 2 and not o.is_empty() and Vector2(o.x, o.z).distance_to(w0) > 1000, C.doing(v)[0])
	t = await upto(1200, func(): return v.cargo.is_empty()); ok("the rest there", t >= 0, "%.0f s later" % t); t = await upto(120, func(): return L.all(func(u): return u.fall.is_empty()))
	for q in [[U[0], "first"], [U[1], "second"], [T[0], "third"], [T[1], "fourth"]]: var s: Vector2 = A if q[0] == T[0] else B if q[0] == T[1] else A if world(q[0]).distance_to(A) < world(q[0]).distance_to(B) else B; ok("the %s landed at its place" % q[1], q[0].alive and world(q[0]).distance_to(s) < 900, "%.0f m" % world(q[0]).distance_to(s))
	ok("the soldiers came down inside it", S4.size() == 4 and S4.all(func(u): return u.alive and (u.in_v == U[0] or world(u).distance_to(world(U[0])) < 900)), str(S4.map(func(u): return [u.alive, u.in_v != null, roundi(world(u).distance_to(world(U[0])))]))); ok("nothing is left to do", v.job.is_empty() and v.ord.is_empty() and L.all(func(u): return u.spot == Vector2.INF)); g.set_process(true); g.hud.show()
func cargo2() -> void: # the AI, the player as pilot and as passenger, saving
	var see: Callable = await lifters(); var H = g.haul; var b := field(1); var v := hangar("cargo", b, "cn"); v.extra = false; g.sup[1] = 400.0; for p in g.points: p.owner = 1 if p.side == g.side(1) else 0
	var free: Dictionary = flag_at(b, 20000.0); free.owner = -1; free.prog = 0.0; var t: float = await upto(60, func(): return not v.cargo.is_empty()); ok("the AI fills its Y-20", t >= 0 and v.cargo.size() > 4 and H.used(v) <= H.hold(v), H.what(v.cargo) if t >= 0 else ""); var U: Array = v.cargo.duplicate()
	t = await upto(1500, func(): return not v.gnd and v.cargo.is_empty()); ok("and drops them by itself", t >= 0, "%.0f s" % t); t = await upto(100, func(): return U.all(func(u): return u.fall.is_empty())); var near: float = g.points.map(func(p): return g.ppos(p).distance_to(U[0].pos)).min(); ok("near a flag", t >= 0 and near < 2600 and U.all(func(u): return u.alive), "%.0f m" % near)
	# saving with units in the air and on board
	var a := field(0); var w := hangar("cargo", a, "us"); w.extra = false; g.ops.lift(w, 500); var K := army_at(a, ["hmv", "inf"], "us"); for u in K: H.stow(u, w)
	w.ord = g.tr.order_at(w.pos.x + Map.ox + 9000, w.pos.z + Map.oz); g.step(.05); H.drop(K[1]); g.step(.05); var fn := "test%d" % OS.get_process_id(); ok("write", g.save.write(fn)); g.start(); await frames(3); ok("read", g.save.load_game(fn)); g.set_process(false); DirAccess.remove_absolute(g.save.path(fn))
	var P: Array = g.ents.filter(func(e): return e.type == "cargo" and e.team == 0); ok("a plane with a truck on board", P.size() == 1 and P[0].cargo.size() == 1 and P[0].cargo[0].type == "hmv" and not P[0].gnd); ok("a soldier under a parachute", g.ents.filter(func(e): return not e.fall.is_empty()).size() == 1); t = await upto(240, func(): return P[0].cargo.is_empty() and g.ents.all(func(e): return e.fall.is_empty())); ok("both go on", t >= 0 and P[0].alive, "%.0f s, %d on board" % [t, P[0].cargo.size()])
	# the player flies one
	await lifters("fight"); var sp: Dictionary = g.spawn_points(0).filter(func(p): return p.kind == "site" and p.site.structs.any(func(e): return e.type == "air"))[0]; g.set_process(true); g.hud.show(); g.spawn_sel = sp; g.view[0] = "us"; g.deploy("cargo"); await frames(20); var u: Ent = g.player; ok("the player in a C-17", u != null and u.type == "cargo" and u.gnd and u.cargo.size() == 8, "%d on board" % u.cargo.size()); await snap("cargo_player")
	await tap(KEY_G); ok("G unloads them", u.cargo.is_empty()); var T: Array = army_at(u.op.b, ["tank"], "us"); g.live.append_array(T); await frames(5); await tap(KEY_G); ok("G loads what is near", u.cargo.size() == 9 and H.used(u) == 16, "%d, %d" % [u.cargo.size(), H.used(u)])
	g.ops.lift(u, 420); g.cam_yaw = u.yaw; g.cam_pitch = 0; await frames(10); await tap(KEY_G); await wait(3); await snap("cargo_player_drop"); await wait(5); ok("G over the target drops them", u.cargo.is_empty() and T[0].alive, "%d left" % u.cargo.size())
	# and jumps as a passenger
	await lifters("fight"); g.set_process(true); g.hud.show(); g.spawn_sel = sp; var c := hangar("cargo", field(0), "ru"); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("inf"); await frames(3); var m: Ent = g.player; m.pos = c.pos + Vector3(12, 0, 0); m.pos.y = Map.gh(m.pos); g.step(.05); await tap(KEY_G); ok("G: on board as a passenger", m.in_v == c)
	g.ops.lift(c, 600); await frames(10); await snap("cargo_ride"); await tap(KEY_G); await wait(3.0); await snap("cargo_jump"); ok("jumps", m.alive and m.in_v == null and not m.fall.is_empty()); g.set_process(false); await sim(110); ok("and lands on both feet", m.alive and m.fall.is_empty()); g.set_process(true)
func airplayer(see: Callable) -> void:
	var O = g.ops; g.hud.show(); g.set_process(true); g.spawn_sel = g.spawn_points(0).filter(func(p): return p.kind == "site" and p.site.structs.any(func(e): return e.type == "air"))[0]; g.view[0] = "us"; g.deploy("jet"); await frames(30); var u: Ent = g.player
	ok("the player starts at the hangar", u.gnd and u.op.st == "park" and u.speed == 0 and O.line.visible, str(O.here(u)) + " " + str(O.hint(u))); await snap("air_player")
	hold(KEY_W, true); await wait(1.6); ok("W taxis", u.gnd and u.speed > 3, "%.1f m/s" % u.speed); var y0 := u.yaw; hold(KEY_D, true); await wait(.7); hold(KEY_D, false); ok("D steers to the right", angle_difference(y0, u.yaw) < -.1, "%.2f" % angle_difference(y0, u.yaw)); hold(KEY_W, false)
	hold(KEY_S, true); await wait(1.2); hold(KEY_S, false); ok("S brakes and backs up", u.speed < 1 and u.speed > -3.5, "%.1f m/s" % u.speed)
	await tap(KEY_K); await frames(20); ok("K: the autopilot taxis", u.op.auto and u.op.st == "taxi", str(O.hint(u))); var t := 0.0
	g.set_process(false)
	while t < 200 and u.alive and u.gnd: g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
	ok("and takes off", u.alive and not u.gnd, "%.0f s" % t); for i in 400: g.step(.05); if u.op.is_empty(): break
	ok("the player flies", u.alive and u.op.is_empty(), "%.0f m up" % (u.pos.y - Map.ghw(u.pos))); g.set_process(true); await frames(5); await snap("air_player_up")
	# lands by hand: 3 km out, flown with the mouse direction
	var b: Ent = O.bases(0, "")[0]; g.set_process(false); u.op = {}; var h: Vector3 = O.ahead(b); var T: Vector3 = O.touch_at(b, O.big(u.d)); u.pos = T - h * 3000 + Vector3(0, 150, 0); u.fwd = h; u.yaw = atan2(h.x, h.z); u.speed = 110; u.throttle = 0; u.vel = h * 110; t = 0
	while t < 120 and u.alive and not u.gnd:
		var d: float = (T - u.pos).dot(h); var want: Vector3 = T + Vector3(0, O.gy(u) - 1 + maxf(0, d - 400) * .05, 0) - h * (d - 400); if d < 300: want = u.pos + h * 100 + Vector3(0, -3.5, 0)
		var q := (want - u.pos).normalized(); g.cam_yaw = atan2(q.x, q.z); g.cam_pitch = asin(q.y); g.cam_dir = q; g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
	ok("the player lands by hand", u.alive and u.gnd, "%s after %.0f s at %.0f m/s, %s" % [str(O.here(u)) if u.gnd else str(u.pos - T), t, u.speed, g.hud.msg_s]); g.cam_pitch = -.1; g.set_process(true); await frames(3); await snap("air_player_land")
	u.ammo[0] = 0; u.res[0] = 0; u.hp = u.d.hp * .5; g.set_process(false); O.auto_key(); t = 0; while t < 260 and u.alive and u.op.get("st", "") != "park": g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
	ok("K takes it to the hangar, rearmed", u.alive and u.gnd and u.hp == u.d.hp and u.ammo[0] > 0 and not u.op.auto, "%.0f s, %s" % [t, str(O.here(u)) if u.gnd else ""])
	# saved in the middle of a taxi
	O.auto_key(); for i in 300: g.step(.05)
	var p0: Vector2 = O.here(u); var st0: String = u.op.st; var a0: int = u.ammo[0]; g.save.enabled = true; var wrote: bool = g.save.write("airtest"); g.save.load_game("airtest"); g.save.enabled = false; DirAccess.remove_absolute(ProjectSettings.globalize_path("user://airtest.sav")); await frames(3); u = g.player
	ok("saved and loaded while taxiing", wrote and u != null and u.gnd and u.op.st == st0 and u.op.auto and O.here(u).distance_to(p0) < 25 and u.ammo[0] == a0, "%s %s" % [str(p0), str(O.here(u)) if u != null and u.gnd else "in the air"])
	g.set_process(false); t = 0; while t < 200 and u.alive and u.gnd: g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
	ok("and it still takes off", u.alive and not u.gnd, "%.0f s" % t); g.redeploy(); g.hud.hide()
func airsea(see: Callable) -> void:
	var O = g.ops; g.hud.spawn_box.hide()
	# AWACS
	var b: Ent = O.bases(0, "")[0]; g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); var w: Ent = g.make_unit("awacs", 0, b.pos + Vector3(0, 5000, 0), 0, false, 1, "us"); w.extra = true; var j: Ent = g.make_unit("jet", 1, b.pos + Vector3(70000, 3000, 0), 0, false, 0, "ru"); j.extra = true; j.hp = 1e6; var tk: Ent = g.make_unit("tank", 1, b.pos + Vector3(9000, 0, 9000), 0, false, 1, "ru"); tk.extra = true; tk.pos.y = Map.gh(tk.pos)
	var others: Array = g.live.filter(func(e): return e.team == 0 and e != w); g.spotted = [{}, {}]; g.step(.05)
	for i in 80: j.pos = b.pos + Vector3(70000, 3000, 0); g.step(.05)
	var S: Dictionary = g.spotted[0]; ok("AWACS finds a jet 70 km away, no tanks", S.get(j, 0.0) >= g.match_t and S.get(tk, 0.0) < g.match_t, "stealth %.2f, seen %s" % [j.stealth, S.get(j, 0.0) >= g.match_t])
	var j2: Ent = g.make_unit("bomber", 1, b.pos + Vector3(70000, 3000, 0), 0, false, 0, "ru"); j2.extra = true; for i in 80: j2.pos = b.pos + Vector3(70000, 3000, 0); g.step(.05)
	ok("AWACS sees a bomber 70 km away", S.get(j2, 0.0) >= g.match_t, "%d others alive" % others.size()); g.kill(w, null); S.clear(); for i in 100: j2.pos = b.pos + Vector3(70000, 3000, 0); g.step(.05)
	ok("without it the bomber is hidden", S.get(j2, 0.0) < g.match_t); for e in [j, j2, tk]: g.kill(e, null)
	var we: Ent = g.make_unit("awacs", 1, b.pos + Vector3(70000, 6000, 20000), 0, false, 1, "cn"); we.extra = true; for i in 40: g.step(.05)
	ok("an enemy AWACS stays in the fog", S.get(we, 0.0) < g.match_t and we.node.visible == false or S.get(we, 0.0) < g.match_t); g.kill(we, null); g.wr.clear()
	# carriers
	for f in ["us", "cn", "ru"]:
		for q in g.sites[0]: for b_ in q.structs: if b_.type == "port": if b_.out or b_.shut: print("NOTE port %s before the %s carrier: health %.0f of %.0f, out %s, quay closed %s" % [q.n, f, b_.hp, b_.d.hp, b_.out, b_.shut])
		for q in g.sites[0]: for b_ in q.structs: if b_.type == "port": b_.hp = b_.d.hp; b_.hits = []; b_.out = false; b_.shut = false
		g.S.fb = f; var sp: Array = g.spawn_pos("cv", 0, g.spawn_points(0)[0]); if sp.is_empty(): var po: Array = g.sites[0].map(func(q): return q.structs.filter(func(e): return e.type == "port")).reduce(func(x, y): return x + y, []); ok("berth for a carrier", false, str(po.map(func(e): return [e.alive, e.hp, e.out, e.shut, g.ops.berth_free(e).size()])) + str(g.ents.filter(func(e): return e.unit and e.alive and e.cls == "ship").map(func(e): return e.d.n))); continue
		g._origin(sp[0].x + Map.ox, sp[0].z + Map.oz); sp = g.spawn_pos("cv", 0, g.spawn_points(0)[0]); var c: Ent = g.make_unit("cv", 0, sp[0], sp[1], false, 1, f); c.extra = true; var c0 := c.pos; var pt: Ent = g.near_st(0, "port", c.pos); g.step(.05)
		var r: Array = O.place(0, g.udef(0, "jet", 1, f), "jet", c.pos, {kind = "cv", cv = c}, false); var u: Ent = g.make_unit("jet", 0, r[0], r[1], false, 1, f); u.extra = true; O.start(u, r); g.sync(u, 0); g.sync(c, 0); await see.call("cv_deck_" + f, c.pos + Vector3(0, 20, 0), Vector3(-140, 70, 190).rotated(Vector3.UP, c.yaw)); await see.call("cv_spot_" + f, u.pos, Vector3(18, 7, 20).rotated(Vector3.UP, u.yaw))
		var t := 0.0; var t1 := 0.0; var up := 0.0; var pic := false
		while t < 200 and u.alive and not u.op.is_empty():
			g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
			if u.gnd: t1 = t
			if u.op.get("st", "") == "roll" and u.op.t > 1.2 and not pic: pic = true; g.sync(u, 0); g.sync(c, 0); await see.call("cv_launch_" + f, u.pos, Vector3(-45, 14, 50).rotated(Vector3.UP, c.yaw))
			if not u.gnd: up = maxf(up, 0.0 - (u.pos.y - 3))
		ok("%s launches" % c.d.n, u.alive and not u.gnd and u.op.is_empty(), "%.0f s, sailed %.0f m, %.1f km from the port, depth %.0f" % [t1, c.pos.distance_to(c0), c.pos.distance_to(pt.pos) / 1000, Map.gh(c.pos)])
		if u.alive: u.hp = u.d.hp * .3; O.home(u, c)
		t = 0.0; var st := {}; pic = false
		while t < 700 and u.alive and not (u.op.is_empty() and st.has("roll")):
			g.step(.05); t += .05; if int(t * 20) % 20 == 0: await frames(1)
			var s: String = u.op.get("st", ""); if s != "" and not st.has(s): st[s] = int(t)
			if s == "in" and not pic: pic = true; g.sync(u, 0); g.sync(c, 0); await see.call("cv_land_" + f, u.pos, Vector3(-45, 14, 50).rotated(Vector3.UP, c.yaw))
		ok("%s recovers and rearms" % c.d.n, u.alive and st.has("in") and st.has("serve") and st.has("roll"), str(st))
		if f == "us":
			ok("a place to start", g.spawn_points(0).any(func(p): return p.kind == "cv") and g.cmd.starts("jet").any(func(p): return p.kind == "cv") and not g.cmd.starts("bomber").any(func(p): return p.kind == "cv") and not g.cmd.starts("tank").any(func(p): return p.kind == "cv"))
			c.hp = c.d.hp * .45; ok("no flights below half strength", not O.ok(c) and not g.spawn_points(0).any(func(p): return p.kind == "cv")); await sim(60); ok("mended off the port", c.hp > c.d.hp * .5, "%.0f%%" % (c.hp / c.d.hp * 100))
		else:
			var i0: int = g.intc[0]; var hp0: float = c.hp; var fp := c.pos + Vector3(8000, 0, 0); var clear := false
			for far in [12000, 10000, 8000, 6000]: for k in 48: var q: Vector3 = c.pos + Vector3(cos(k * .131), 0, sin(k * .131)) * far; if not clear and O.deep(q) and Map.los(c.pos + Vector3(0, 15, 0), q + Vector3(0, 15, 0)): clear = true; fp = q
			var foe: Ent = g.make_unit("ship", 1, fp, 0, false, 1, "us"); foe.extra = true; foe.hp = 1e6; var wi: int = foe.w.find(foe.w.filter(func(w): return w.k == "missile" and w.lock != "air")[0])
			for i in 12: foe.cool[wi] = 0; foe.rel[wi] = 0; foe.ammo[wi] = 5; g.fire(foe, wi, c.center(), c); await sim(2)
			await sim(50); ok("defences on board", g.intc[0] - i0 >= 3, "%d missiles stopped, %.0f damage, fired from %.0f km over open water %s" % [g.intc[0] - i0, hp0 - c.hp, fp.distance_to(c.pos) / 1000, clear]); foe.hp = 1; g.kill(foe, null)
			if not c.alive: ok("survives twelve missiles", false); continue
		if u.alive: g.kill(u, null)
		var u3: Ent = null; var r3: Array = O.place(0, g.udef(0, "jet", 1, f), "jet", c.pos, {kind = "cv", cv = c}, false)
		if not r3.is_empty(): u3 = g.make_unit("jet", 0, r3[0], r3[1], false, 1, f); u3.extra = true; O.start(u3, r3)
		g.step(.05); g.kill(c, null); g.step(.05); ok("sinks with its aircraft", not c.alive and (u3 == null or not u3.alive)); for i in 900: g.wr.update(.05)
		await see.call("cv_sink_" + f, Vector3(c.pos.x, 0, c.pos.z), Vector3(-160, 60, 240)); g.wr.clear(); await sim(.2)

func yard() -> void: # units take time to build, and the reserve replaces losses: scripts/yard.gd
	g.yard.quick = false; g.S.prog = true; g.S.size = 64; g.S.start = 30; g.S.mode = "capture"; g.S.role = "command"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); var Y = g.yard; var C = g.cmd; var T = g.tech; C.set_auto(0); C.reinf = false; T.auto[1] = false; g.fort.auto[1] = false
	var tanks := func() -> Array: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 0 and e.type == "tank")
	var paid := func(f: Callable) -> float: var s: float = g.sup[0]; f.call(); return s - g.sup[0]
	ok("every unit has a build time", g.ORDER.all(func(k): return Y.TIME.has(k) and Y.TIME[k] >= 10 and Y.TIME[k] <= 90)); T.give(0, "tank1"); T.give(0, "tank2"); for e in g.live: if e.unit: e.hp = 1e7
	g.set_process(false); g.sup[0] = 500.0; var n0: int = tanks.call().size(); var at_: Dictionary = C.starts("tank")[0]; var cost: float = paid.call(func(): C.buy("tank", at_)); ok("paid when ordered, not there yet", cost == T.price(0, "tank") and C.queued and tanks.call().size() == n0 and Y.coming(0) == 1, "%.0f supply" % cost)
	await sim(28); ok("still being built after 28 s", tanks.call().size() == n0); await sim(4); var L: Array = tanks.call(); var made: Ent = L[-1]; ok("ready after 30 s, where it was ordered", L.size() == n0 + 1 and made.gen == 1 and made.pos.distance_to(Map.local(at_.x, at_.z)) < 900, "%.0f m from %s" % [made.pos.distance_to(Map.local(at_.x, at_.z)), at_.n])
	# the reserve, through the deploy page
	g.set_process(true); g.still = true; var A = g.hud.army; A.toggle("new"); await frames(4); var y: float = (g.ORDER.find("tank") + 1.5) * A.NEWROW; var click := func(x: float) -> void:
		for down in [true, false]: mouse(A.goods.global_position + Vector2(A.NC.r + x, y), 1, down)
	var units: int = g.tr.team_count(0); g.sup[0] = 500.0; click.call(A.PLUS + 8); click.call(A.PLUS + 8); await frames(3); ok("plus builds for the reserve", Y.making(0, "tank") == 2 and absf(500 - 2 * T.price(0, "tank") - g.sup[0]) < .5, "%s, supply %.0f" % [A.said, g.sup[0]]); C.buy("hmv", C.starts("hmv")[0]); await frames(30); await snap("yard_page"); ok("page fits", Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_rect()), str(A.box.get_rect()))
	click.call(8); await frames(3); ok("minus takes one back, with its supply", Y.making(0, "tank") == 1 and absf(500 - T.price(0, "tank") - T.price(0, "hmv") - g.sup[0]) < .5); click.call(A.PLUS + 8); await frames(2); A.close(); g.still = false; g.set_process(false); await sim(33); ok("two stand ready and do not count as units", Y.held(0, "tank") == 2 and tanks.call().size() == n0 + 1 and g.tr.team_count(0) <= units + 5, "%d, %d units before, %d now" % [Y.held(0, "tank"), units, g.tr.team_count(0)])
	made.hp = 1; g.damage(made, 10, null); await sim(1); L = tanks.call(); ok("a lost tank is replaced at once", not made.alive and L.size() == n0 + 1 and Y.held(0, "tank") == 1 and L[-1] != made and L[-1].gen == 1)
	var u: Ent = C.buy("tank", at_); ok("one from the reserve starts at once and is paid already", u != null and u.alive and not C.queued and Y.held(0, "tank") == 0)
	g.sup[0] = 600.0; var k := 0; while C.reserve("hmv") and k < 99: k += 1; g.sup[0] = 600.0
	ok("the reserve has a limit", k == Y.room(0) and k < 12 and "full" in C.no_stock("hmv"), "%d of limit %d" % [k, T.limit(0)]); for i in k: Y.cancel(0, "hmv", "us")
	# a side that lost its depots cannot finish vehicles, but does not lose them either
	C.buy("tank", at_); var D := []; for s in g.sites[0]: for e in s.structs: if e.type == "depot": D.append(e); e.hp = 1.0; e.out = true; e.quiet = 0.0
	var hold_ := func(sec: float) -> void:
		for i in int(sec):
			for e in D: e.hp = 1.0; e.out = true; e.quiet = 0.0
			await sim(1)
	n0 = tanks.call().size(); await hold_.call(40.0); ok("waits while no depot works", tanks.call().size() == n0 and Y.coming(0, "tank") == 1 and "waits" in Y.line(), Y.line()); for e in D: e.hp = e.d.hp; e.out = false; e.hits.clear()
	await sim(4); ok("and comes when one works again", tanks.call().size() == n0 + 1)
	# saved
	var slot := "test_yard%d" % OS.get_process_id(); g.sup[0] = 600.0; C.reserve("tank"); await sim(31); C.reserve("tank"); C.buy("hmv", at_); await sim(5); var was := [Y.held(0), Y.making(0), Y.coming(0)]; var l0: float = Y.jobs[0][0].left; g.save.enabled = true; var wrote: bool = g.save.write(slot); g.start(); ok("a new match starts empty", Y.held(0) + Y.making(0) + Y.coming(0) == 0); g.save.load_game(slot); g.save.enabled = false; DirAccess.remove_absolute(ProjectSettings.globalize_path("user://%s.sav" % slot))
	ok("saved and loaded", wrote and was == [1, 1, 1] and [Y.held(0), Y.making(0), Y.coming(0)] == was and is_equal_approx(Y.jobs[0][0].left, l0), str(was))
	# the AI plays by the same rules
	g.S.prog = false; g.S.size = 48; g.start(); C = g.cmd; C.set_auto(2); C.reinf = true; g.sup = [150.0, 150.0]; var red := func(ty: String) -> Array: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 1 and not e.extra and (ty == "" or e.type == ty))
	await sim(100); var had: int = Y.held(1); ok("both armies keep a reserve", had > 0 and Y.held(0) > 0 and Y.held(1) <= Y.room(1), "%d and %d of %d" % [Y.held(0), had, Y.room(1)])
	Y.stock[1] = []; Y.jobs[1] = []; g.sup[1] = 150.0; var alive: int = red.call("").size(); var gone := 0; for e in red.call(""): if e.type in ["tank", "aa", "mlrs"] and gone < 8: g.kill(e, null); gone += 1
	var old_: Array = red.call(""); # a transport may still pick up a squad at its base
	await sim(8); var fresh: Array = red.call("").filter(func(e): return not old_.has(e)).map(func(e): return e.type + ("(in %s)" % e.in_v.type if e.in_v else "")); var soon: int = red.call("").size(); await sim(70); var later: int = red.call("").size(); ok("Red needs time to replace its losses", fresh.filter(func(s): return not s.begins_with("inf")).size() <= 1 and red.call("").filter(func(e): return not old_.has(e)).size() > 2, "%d, lost %d, %d after 8 s, %d after 78 s, new after 8 s: %s" % [alive, gone, soon, later, fresh]); g.S.prog = false; g.yard.quick = true
func hulls() -> void: # a ship is hit where it is, not in a ball around it
	g.S.size = 1; g.S.role = "command"; g.S.fb = "mix"; g.S.fr = "mix"; g.hud.menu.hide(); g.start(); quiet(); var pt: Ent = g.near_st(0, "port", Vector3.ZERO); g._origin(pt.pos.x + Map.ox, pt.pos.z + Map.oz); var sp: Array = g.ops.berth_free(pt); g._origin(sp[0].x + Map.ox, sp[0].z + Map.oz); g.cam.position = Vector3(0, 300, 0)
	for f in g.FACS:
		for q in [["cv", 1], ["ship", 1], ["ship", 0]]:
			var e: Ent = g.make_unit(q[0], 1, Vector3.ZERO, .7, false, q[1], f); e.extra = true; var B: AABB = g.hull(e)[1]; var at_ := func(x: float, y: float, z: float) -> Vector3: return e.pos + Vector3(x, y, z).rotated(Vector3.UP, e.yaw)
			var line := func(a: Vector3, b: Vector3) -> bool: return g.hull_hit(e, a, b) != Vector3.INF
			var deck: float = g.ops.DECK[f] if q[0] == "cv" else B.end.y * .4; var bow: float = B.end.z * .8; var r := e.r; var low := 6.0 if q[0] == "cv" else 2.5; var W := B.size.x
			var hit := [line.call(at_.call(300, low, 0), at_.call(-300, low, 0)), line.call(at_.call(300, low, bow), at_.call(-300, low, bow)), line.call(at_.call(300, low, -bow), at_.call(-300, low, -bow)), line.call(at_.call(0, 300, bow * .7), at_.call(0, -20, bow * .7)), line.call(at_.call(0, low, 900), at_.call(0, low, -900))]
			var miss := [line.call(at_.call(300, B.end.y + 3, 0), at_.call(-300, B.end.y + 3, 0)), line.call(at_.call(W / 2 + 3, 300, 0), at_.call(W / 2 + 3, -20, 0)), line.call(at_.call(300, low, B.end.z + 4), at_.call(-300, low, B.end.z + 4))]
			ok("%s: hits" % e.d.n, not hit.has(false), "side, bow, stern, from above, along: %s, %.0f x %.0f m" % [hit, B.size.z, W]); ok("%s: near misses" % e.d.n, not miss.has(true), "over, beside, ahead: %s; the ball had a radius of %.0f m" % [miss, r])
			ok("%s: splash counts from the hull" % e.d.n, g.gap(e, at_.call(W / 2 + 12, 1, bow)) < 13 and g.gap(e, at_.call(W / 2 + 12, 1, bow)) > 6 and g.gap(e, at_.call(0, deck - 1, 0)) == 0 and g.gap(e, at_.call(0, deck + 50, 0)) > 45)
			# real missiles from every side, fired by a ship
			e.hp = 1e7; var by: Ent = g.make_unit("ship", 0, Vector3(5000, 0, 0), 0, false, 1, "us"); by.extra = true; var n := 0; var w: Dictionary = g.W.lrasm
			for i in 8:
				var a := i * TAU / 8; var from := e.pos + Vector3(cos(a), .12, sin(a)) * 3000; var p: Dictionary = g._proj(w, by, 0, from, (e.pos - from).normalized() * w.spd, "missile", 30.0); p.tgt = e; p.turn = w.turn; p.mx = w.spd; p.spd = w.spd; var h0 := e.hp
				g.grid.clear(); for x in range(-1, 1): for z in range(-1, 1): if not g.grid.has(Vector2i(x, z)): g.grid[Vector2i(x, z)] = []
				g.grid[Vector2i(0, 0)].append(e)
				for k in 400: if not g._step_proj(p, .05): break
				g._free_proj(p); g.projs.clear(); if e.hp < h0 - 1000: n += 1
			ok("%s: guided missiles hit from all sides" % e.d.n, n == 8, "%d of 8" % n); g.projs.clear(); for x in [e, by]: x.alive = false; x.node.queue_free()
			g.ents = g.ents.filter(func(x): return x.alive)

func airsim() -> void: # a battle without the player, to tune the air war: --size=64 --secs=1800 --fb=us --fr=ru
	var secs := 1800.0; g.S.mode = "capture"; g.S.size = big; g.S.fb = "mix"; g.S.fr = "mix"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--fb=") or a.begins_with("--fr="): g.S[a.substr(2, 2)] = a.substr(5)
	g.S.role = "command"; g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); g.cmd.reinf = true; g.set_process(false); g.fx.hide()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--secs="): secs = float(a.substr(7))
	var side := [0, 0]; var seen := {}; var shots_by := {}; var dead := {}; var was := {}; var air := 0.0; var gnd := 0.0; var n := 0; var most := 0; var sort := {}; var sim_t := 0.0; var awk := 0.0; var cvk := 0.0; var stuck := {}
	var by_st := {}; var by_who := {}; var out := {}; var back := {}; var where := []
	g.on_kill = func(e: Ent, by) -> void:
		if e.dom != "jet" or e.extra: return
		if e.type == "jet": side[e.team] += 1
		var st: String = "fly" if e.op.is_empty() else e.op.st; var who: String = "nobody (crash)" if by == null else by.type + ("" if by.unit else " (base)"); by_st[st] = by_st.get(st, 0) + 1; var k: String = st + " < " + who; by_who[k] = by_who.get(k, 0) + 1
		if st in ["inb", "final"] and by != null: where.append("%s by %s, %.0f km from home, killer %.1f km from it, %.0f m up" % [e.type, who, e.op.b.pos.distance_to(e.pos) / 1000, by.pos.distance_to(e.pos) / 1000, e.pos.y - Map.ghw(e.pos)])
	while sim_t < secs and g.state == "cmd":
		var L: Array = g.live.duplicate(); g.step(.05); sim_t += .05; n += 1; if n % 60 == 0: await frames(1)
		for p in g.projs: if not seen.has(p.node) and p.w.k != "bullet" and p.owner is Ent and p.owner.unit: seen[p.node] = 1; var k: String = p.owner.type if p.owner.dom != "jet" else p.owner.type + " " + p.w.k; shots_by[k] = shots_by.get(k, 0) + 1
		for e in L: if not e.alive and e.unit and e.dom != "drone": dead[e.type] = dead.get(e.type, 0) + 1
		if n % 20 == 0:
			seen = seen.duplicate(); for k in seen.keys(): if not is_instance_valid(k): seen.erase(k)
			for e in g.live:
				if e.type == "awacs": awk += 1
				if e.type == "cv": cvk += 1
				if e.dom != "jet": continue
				var o: Dictionary = e.op if "op" in e else {}; if "gnd" in e and e.gnd: gnd += 1
				else: air += 1
				var s: String = o.get("st", "fly"); sort[s] = sort.get(s, 0) + 1
				if s == "inb" and not out.has(e): out[e] = 1; back["left for home"] = back.get("left for home", 0) + 1
				if s == "serve" and out.has(e): out.erase(e); back["came home"] = back.get("came home", 0) + 1
				if s in ["taxi", "in", "inb", "park"]: if was.get(e, ["", 0])[0] == s: was[e][1] += 1; stuck[s] = maxi(stuck.get(s, 0), was[e][1])
				else: was[e] = [s, 1]
				if not s in ["taxi", "in", "inb", "park"]: was[e] = [s, 0]
	g.on_kill = Callable(); print("AIRSIDE jets lost, Blue %s %d, Red %s %d" % [g.S.fb, side[0], g.S.fr, side[1]]); print("AIRLOSS by state ", by_st, "; ", back, "; ", by_who); for q in where: print("  HOMEBOUND ", q)
	var m := n / 20.0; print("AIRSIM %.0f s: jets in the air %.1f, on the ground %.1f, awacs %.1f, carriers %.1f; launched %s; lost %s; jet states %s; longest %s; tickets %s, stopped %s, flags %d/%d, supply %s" % [sim_t, air / m, gnd / m, awk / m, cvk / m, shots_by, dead, sort, stuck, g.tickets, g.intc, g.tech.flags(0), g.tech.flags(1), g.sup]); ok("simulation", true)
func support() -> void: # air support (scripts/support.gd), radar and stealth of the planes
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); g.spawn_sel = g.spawn_points(0).filter(func(p): return p.get("kind", "") == "flag")[0]; g.deploy("tank"); quiet(); g.set_process(false)
	var up: Vector3 = g.player.pos + Vector3(0, 16000, 0); for e in g.ents: if not e.unit: e.see = 0
	var sees := func(a: Array, b: Array, d: float) -> bool: # does plane a find plane b at this distance?
		var u: Ent = g.make_unit(a[0], 0, up, 0, false, a[2], a[1]); var e: Ent = g.make_unit(b[0], 1, up + Vector3(d, 0, 0), 0, false, b[2], b[1]); for q in [u, e]: q.extra = true; q.hp = 1e6
		g.spotted = [{}, {}]; for i in 12: u.pos = up; e.pos = up + Vector3(d, 0, 0); g.step(.02)
		var r: bool = g.spotted[0].has(e); for q in [u, e]: q.alive = false; q.node.queue_free()
		g.step(.02); return r
	var F35 := ["jet", "us", 1]; var SU := ["jet", "ru", 1]; var MIG := ["jet", "ru", 0]
	ok("the F-35 finds the Su-57 first", sees.call(F35, SU, 15000.0) and not sees.call(SU, F35, 15000.0)); ok("the Su-57 finds the F-35 closer", sees.call(SU, F35, 11500.0)); ok("an old radar is weak", not sees.call(MIG, ["jet", "us", 0], 18000.0) and sees.call(MIG, ["jet", "us", 0], 14500.0)); ok("a B-52 shows from far away", sees.call(F35, ["bomber", "us", 0], 36000.0)); ok("eyes find a stealth plane close by", sees.call(MIG, F35, 3800.0))
	var P: Ent = g.player; var S = g.sup_; g.state = "play"; var at_: Vector3 = P.pos + Vector3(1500, 0, 1500); at_.y = Map.gh(at_); g.aim = at_
	g._keydown(KEY_P); ok("nobody free", S.out.is_empty() and S.cd == 0, g.hud.msg_s)
	var fi: Ent = g.make_unit("jet", 0, P.pos + Vector3(-9000, 1500, 0), PI / 2, false, 1, "us", "a2a"); var u: Ent = g.make_unit("jet", 0, P.pos + Vector3(-12000, 1500, 0), PI / 2, false, 1, "us", "a2g"); var tk: Ent = post("tank", 1, at_ + Vector3(60, 0, 0)); g.live = g.ents.filter(func(e): return e.alive); g.spotted[0] = {}
	ok("an enemy nobody has seen is no target", S.target(at_) == null); g.spotted[0][tk] = g.match_t + 5; g._keydown(KEY_P)
	ok("P sends the plane with bombs, not the fighter", u.ord.get("tgt") == tk and fi.ord.is_empty() and S.cd > 0, g.hud.msg_s); var n: int = S.out.size(); g._keydown(KEY_P); ok("not again at once", S.out.size() == n and "again in" in g.hud.msg_s)
	g.set_process(true); await frames(3); await snap("support"); g.set_process(false); var t := 0.0; var hit := false
	while t < 200 and tk.alive: g.step(.05); t += .05; P.hp = P.d.hp; hit = hit or tk.hp < tk.d.hp; if int(t * 20) % 40 == 0: await frames(1)
	ok("it attacks the target", hit, "%.0f s, tank %.0f of %.0f" % [t, maxf(tk.hp, 0), tk.d.hp]); if tk.alive: g.damage(tk, 1e6, null)
	g.step(.05); g.step(.05); ok("then it is free again", S.out.is_empty() and u.ord.is_empty(), g.hud.msg_s); g.set_process(true)
func guide() -> void: # marker, route, autopilot, compass, signs over capture points: scripts/guide.gd
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var U = g.guide; var pos := func() -> Vector2: return Vector2(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz)
	ok("compass directions", U.bearing(0, -1) == 0 and U.bearing(1, 0) == 90 and U.bearing(0, 1) == 180 and U.bearing(-1, 0) == 270)
	g.spawn_sel = g.spawn_points(0).filter(func(p): return p.get("kind", "") == "flag")[0]; g.deploy("tank"); await frames(20); var A: Array = U.targets(); ok("signs for the nearest flags to take", A.filter(func(a): return a[3]).size() == 3 and A.all(func(a): return a[1].has("n")), str(A.map(func(a): return "%s %.0f km" % [a[1].n, a[0].length() / 1000]))); await snap("guide_signs")
	# the map: zoom, drag, click
	await tap(KEY_M); ok("M opens the map with a cursor", g.hud.big and g.hud.block_fire); await frames(4); var fr: Rect2 = U.frame(); var c := fr.get_center(); var z0: float = U.view.z
	mouse(c + Vector2(60, 0), 4, true); await frames(2); ok("wheel zooms the map", U.view.z < z0 and g.zoom == 1.0); var v0: Vector3 = U.view; mouse(c, 1, true); move(c + Vector2(80, 30), Vector2(80, 30)); mouse(c + Vector2(80, 30), 1, false); await frames(2); ok("drag moves it", U.view.x < v0.x and U.mark.is_empty())
	var F: Dictionary = g.points.filter(func(p): var d: float = pos.call().distance_to(Vector2(p.x, p.z)); return d > 5000 and d < 60000 and not Map.route(pos.call().x, pos.call().y, p.x, p.z).is_empty())[0]
	U.view = Vector3(F.x, F.z, 90000); var at_ := c + Vector2(6, 4); mouse(at_, 1, true); mouse(at_, 1, false); await frames(3); ok("a click near a flag means the flag", U.mark.get("n", "") == F.n and U.mark.x == F.x, str(U.mark)); ok("route by road", U.left.size() > 5 and U.way() >= pos.call().distance_to(Vector2(F.x, F.z)), "%.1f km, straight %.1f km" % [U.way() / 1000, pos.call().distance_to(Vector2(F.x, F.z)) / 1000]); await snap("guide_map")
	mouse(at_, 2, true); mouse(at_, 2, false); ok("right click removes it", U.mark.is_empty()); mouse(at_, 1, true); mouse(at_, 1, false); await tap(KEY_ESCAPE); ok("Esc closes the map, not the game", not g.hud.big and not get_tree().paused)
	# the autopilot
	var w0: float = U.way(); await tap(KEY_K); ok("K drives", U.on); var yaw0: float = g.cam_yaw; await sim(60); var w1: float = U.way(); ok("gets closer", U.on and w0 - w1 > 500, "%.0f m in a minute" % (w0 - w1)); ok("on the road", Map.on_road(pos.call().x, pos.call().y, 8)); ok("you can still look around", g.cam_yaw == yaw0); await frames(3); await snap("guide_auto")
	var e := InputEventKey.new(); e.physical_keycode = KEY_W; e.keycode = KEY_W; e.pressed = true; Input.parse_input_event(e); await frames(4); ok("W takes over", not U.on and not U.mark.is_empty()); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await frames(2)
	await tap(KEY_K); await tap(KEY_K); ok("K again stops it", not U.on)
	var near := Vector2(F.x, F.z); var i: int = maxi(0, U.left.size() - 6); var q := Vector2(U.path[i * 2], U.path[i * 2 + 1]); g._origin(q.x, q.y); g.player.pos = Vector3(0, Map.gh(Vector3.ZERO), 0); U.route(); await tap(KEY_K); for k in 12: if U.on: await sim(30)
	ok("arrives by itself", not U.on and U.mark.is_empty() and pos.call().distance_to(near) < 60, "%.0f m from it, %s" % [pos.call().distance_to(near), g.hud.msg_s])
	await tap(KEY_K); ok("without a marker: the nearest flag to take", U.on and g.points.any(func(p): return p.n == U.mark.n and p.owner != 0), str(U.mark)); g.save.enabled = true; var mk: Dictionary = U.mark.duplicate(); ok("saved", g.save.write("test") and g.save.load_game("test") and U.mark == mk, str(U.mark)); g.save.enabled = false; await frames(3)
	# on foot and in a helicopter
	g.redeploy(); await frames(3); g.spawn_sel = g.spawn_points(0).filter(func(p): return p.get("kind", "") == "flag")[0]; g.deploy("inf"); await frames(3); U.clear(); var p1: Vector2 = pos.call(); U.put(p1.x + 260, p1.y + 60); await tap(KEY_K); await sim(20); ok("walks", pos.call().distance_to(p1) > 60, "%.0f m" % pos.call().distance_to(p1)); g.cam_yaw = g.player.yaw + 1.6; g.cam_pitch = -.05; g.zoom = .7; for k in 4: await sim(.15); await frames(2); await snap("legs_side%d" % k)
	g.redeploy(); await frames(3); g.spawn_sel = g.spawn_points(0).filter(func(p): return g.rep.supplies(0, "heli", p))[0]; g.deploy("heli"); await frames(3); for x in g.ents: if x.team == 1 and not x.unit: x.out = true # or a battery on the way may shoot it down
	U.clear(); p1 = pos.call(); U.put(p1.x + 6000, p1.y - 3000); await tap(KEY_K); await sim(30); var hi: float = g.player.pos.y - Map.ghw(g.player.pos); await frames(3); await snap("guide_heli"); for k in 10: if U.on: await sim(15)
	ok("a helicopter flies there", not U.on and g.player.alive and pos.call().distance_to(p1 + Vector2(6000, -3000)) < 300 and hi > 60, "%.0f m from it, was %.0f m high" % [pos.call().distance_to(p1 + Vector2(6000, -3000)), hi])
func grass() -> void: # scripts/grass.gd: where it grows, and what every level costs
	g.S.size = 1; g.S.role = "fight"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); var P: Dictionary = g.points.filter(func(p): return p.n == "Khlong Hat")[0]; var X = g.world.grass
	g.spawn_sel = g.spawn_points(0).filter(func(p): return p.get("kind", "") == "flag")[0]; g.deploy("inf"); g._origin(P.x + 70, P.z + 120); g.player.pos = Vector3(0, Map.gh(Vector3.ZERO), 0); await ground()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var ms := []; await frames(240) # everything around is there
	for n in [0, 1, 2, 3, 0]:
		X.level(n); await frames(40); var s := 0.0; for i in 60: await get_tree().process_frame; s += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 60
		ms.append(s); if ms.size() < 5: await snap("grass_%d" % n)
	print("SIM grass, ms of the graphics card: off %.2f, low %.2f, medium %.2f, high %.2f" % ms.slice(0, 4)); ok("grass is cheap", ms[2] - minf(ms[0], ms[4]) < 2.5 or absf(ms[0] - ms[4]) > 1, "medium %.2f ms%s" % [ms[2] - minf(ms[0], ms[4]), "" if absf(ms[0] - ms[4]) <= 1 else ", but other programs are using the graphics card"]); X.level(2); ok("patches", X.used.size() > 60 and X.used.any(func(o): return o.visible))
	var road := Map.nearest_road(P.x, P.z, 5000); X._mask(Vector2(road.x, road.z)); var m: Image = X.img; ok("none on the road", m.get_pixel(256, 256).r > .9 and range(0, 512, 16).any(func(i): return m.get_pixel(i, 300).r < .1))
	g._origin(road.x, road.z); g.player.pos = Vector3(0, Map.gh(Vector3.ZERO), 0); g.cam_yaw = atan2(P.x - road.x, P.z - road.z); await ground(); await frames(20); await snap("grass_road")
	g.player.pos = Vector3(30, Map.gh(Vector3(30, 0, 30)), 30); g.cam_yaw = 1.0; g.player.yaw = 1.0; var ev := InputEventKey.new(); ev.physical_keycode = KEY_W; ev.keycode = KEY_W; ev.pressed = true; Input.parse_input_event(ev); g.zoom = .8; g.cam_pitch = -.08
	for i in 3: await frames(25 + i * 7); await snap("legs_%d" % i)
	ok("legs swing", g.player.steer > .9 and g.player.way > 0, "%.2f" % g.player.steer); ev = ev.duplicate(); ev.pressed = false; Input.parse_input_event(ev); await get_tree().create_timer(1.0).timeout; ok("and stand still", g.player.steer < .1, "steer %.2f, speed %.1f, %d fps" % [g.player.steer, g.player.vel.length(), Engine.get_frames_per_second()]); await snap("legs_still")
	X.update(Vector3(road.x, 5000, road.z), .02); ok("none seen from high up", not X.visible)
func trees() -> void: # trees, sugar palms, coconut trees: how they look, and what they cost with and without light models far away
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); stage(); var X = g.world; var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); g.cam.far = 24000
	var best := {wood = [0, null], palm = [0, null], coco = [0, null]}
	for P in g.points: for i in range(-4, 5): for j in range(-4, 5):
		var k := Vector2i(floori(P.x / 500) + i * 2, floori(P.z / 500) + j * 2); var cx := k.x * 500.0 + 250; var cz := k.y * 500.0 + 250; if Map.raw(cx, cz) < -10 or not Map.in_bounds(Map.local(cx, cz)): continue
		if (i + j) % 3 != 0: continue
		var s: Dictionary = X.scenery(k); for q in [["wood", s.tr.size()], ["palm", s.pa.size()], ["coco", s.co.size()]]: if q[1] > best[q[0]][0]: best[q[0]] = [q[1], k]
	print("SIM most in one tile of 500 m: %d trees, %d sugar palms, %d coconut trees" % [best.wood[0], best.palm[0], best.coco[0]])
	for n in best:
		var k: Vector2i = best[n][1]; var s: Dictionary = X.scenery(k); var L: Array = {wood = s.tr, palm = s.pa, coco = s.co}[n]; var q: Vector3 = L[L.size() / 2].origin; g._origin(k.x * 500 + q.x, k.y * 500 + q.z); var y := Map.gh(Vector3.ZERO); g.cam.fov = 60
		var view := Vector3(-24, 0, -30); var clear := -1.0
		for i in 16: # from a side where no house is in the way
			var v := Vector3(sin(i * PI / 8), 0, cos(i * PI / 8)) * 34; var m := 99.0; for H in s.ho: for d in [.3, .6, 1.0]: m = minf(m, Vector2(H.origin.x - q.x - v.x * d, H.origin.z - q.z - v.z * d).length())
			if m > clear: clear = m; view = v
		g.cam.position = view + Vector3(0, y, 0); g.cam.position.y = Map.gh(g.cam.position) + 4; g.cam.look_at(Vector3(0, y + 6, 0)); await frames(3); await ground(); await frames(200); await snap("trees_" + n)
		var r := []
		for lod in [true, false, true, false]:
			for t in X.deco.values(): for o in t.get_children(): if o is MultiMeshInstance3D and o.has_meta("light"): o.visibility_range_end = X.NEAR if lod else X.tree_far; o.get_meta("light").visible = lod
			await frames(20); var ms := 0.0; for i in 60: await get_tree().process_frame; ms += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 60
			r.append([ms, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6]); if r.size() == 1: await snap("trees_%s_light" % n)
		print("SIM %s: %.2f ms and %.1f million triangles, without light models %.2f ms and %.1f" % [n, minf(r[0][0], r[2][0]), r[0][1], minf(r[1][0], r[3][0]), r[1][1]]); ok(n + ": light models help", r[0][1] < r[1][1])
	var t0 := Time.get_ticks_usec(); for i in 40: X.scenery(best.palm[1] + Vector2i(i, 0))
	print("SIM one tile takes %.1f ms to work out" % ((Time.get_ticks_usec() - t0) / 40e3))
	ok("palms in the countryside", best.palm[0] > 25 and best.coco[0] > 15)

func city() -> void: # City defence: the border, mines and factories, losing and taking back cities, the end
	var C = g.city; var F = g.fort; var T = g.tech; g.S.mode = "city"; g.S.hold = 60; g.S.prog = true; g.S.size = 48; g.S.start = 12; g.S.fb = "us"; g.S.fr = "ru"
	g.hud._mode_rows(); await frames(4); await snap("city_menu"); ok("menu fits", Rect2(Vector2.ZERO, g.hud.size).grow(1).encloses(g.hud.menu.get_global_rect()) and g.hud.menu.get_combined_minimum_size().y <= g.hud.size.y, "%s in %s" % [g.hud.menu.get_combined_minimum_size(), g.hud.size])
	for sd in ["kh", "th"]:
		g.S.side = sd; g.S.role = "command"; g.hud.menu.hide(); g.start(); await frames(4)
		var bad: Array = C.towns().filter(func(p): return C.foe(p.x, p.z)).map(func(p): return p.n) + g.sites[0].filter(func(s): return C.foe(s.x, s.z)).map(func(s): return s.n)
		ok(sd + ": own cities and bases on the own side of the border", bad.is_empty(), str(bad)); ok(sd + ": every own city is blue", C.held() == C.towns().size() and C.held() > 8 and g.points.all(func(p): return C.mine(p) or p.owner != 0), "%d cities" % C.held())
		var over := 0; var none := 0; var L: Array = C.towns().filter(func(p): return not p.isl)
		for i in L.size(): for j in i:
			var R: PackedFloat64Array = Map.route(L[i].x, L[i].z, L[j].x, L[j].z, C.ban(0)); if R.is_empty(): none += 1
			for k in range(0, R.size(), 2): if C.foe(R[k], R[k + 1]): over += 1; break
		print("SIM %s: of %d ways between cities %d touch the enemy country, %d have no road" % [sd, L.size() * (L.size() - 1) / 2, over, none])
	ok("starts small", T.limit(0) >= 10 and T.limit(0) <= 14 and T.limit(1) <= 17, "%d and %d" % [T.limit(0), T.limit(1)]); await sim(3); await frames(5); await snap("city_start")
	# mines
	F.auto = [false, false]; g.sup[0] = 1000.0; var P: Dictionary = C.towns().filter(func(p): return not p.isl)[0]; var S: Dictionary = F.post(0, P); g._origin(P.x, P.z); var i0: float = T.income(0)
	var W := []
	for ty in ["mine", "mine", "fact", "aaa", "aaa", "aaa", "aaa", "rdo"]:
		if ty == "aaa": T.give(0, "gun1")
		g.sup[0] = 1000.0; var q: Vector2 = F.spot(0, ty, S); if q == Vector2.INF or not F.start(0, ty, q.x, q.y): W.append(ty)
	S = F.post(0, P); ok("a city takes more than two", W.is_empty(), "no room for %s" % [W]); ok("but only two mines", F.full_of(S, "mine") and F.full_of(S, "fact") and F.why(0, "mine", P.x + 200, P.z + 200) != "", F.why(0, "mine", P.x + 200, P.z + 200)); ok("no research centre at a city", not F.fits("lab", S))
	await sim(125); S = F.post(0, P); ok("mines and a factory earn", C.works().size() == 3 and is_equal_approx(C.made(), .26) and T.income(0) > i0 + .15, "%.2f before, %.2f now" % [i0, T.income(0)])
	var M: Ent = C.works()[0]; M.out = true; ok("a damaged one does not", C.made() < .25); M.out = false
	var V = g.hud.fort; V.toggle(); V.show(S); await frames(8); await snap("city_forts"); ok("window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_global_rect())); V.toggle()
	if shots != "": g.set_process(false); g.hud.hide(); g.cam.position = M.pos + Vector3(45, 22, 50); g.cam.look_at(M.pos + Vector3(0, 6, 0)); await ground(); await snap("city_mine"); var fa: Ent = C.works().filter(func(e): return e.type == "fact")[0]; g.cam.position = fa.pos + Vector3(45, 22, 50); g.cam.look_at(fa.pos + Vector3(0, 6, 0)); await frames(20); await snap("city_factory"); g.hud.show(); g.set_process(true)
	# the enemy goes for them
	var bm: Ent = g.make_unit("bomber", 1, M.pos + Vector3(9000, 2500, 9000), 0); bm.extra = true; var hits := 0; for i in 12: var e: Ent = g.rep.bomb_target(bm); if e != null and e.type in ["mine", "fact"]: hits += 1
	ok("bombers go for mines and factories", hits >= 6, "%d of 12" % hits); g.sand.drop(bm); var tk: Ent = g.make_unit("tank", 1, M.pos + Vector3(6000, 0, 0), 0); tk.extra = true; var goes := 0
	for i in 60: g.pick_goal(tk); if tk.goal_p.is_empty() and C.works().any(func(e): return e.pos.distance_to(tk.goal) < 100): goes += 1
	ok("and some of their tanks", goes > 4 and goes < 32, "%d of 60" % goes); g.sand.drop(tk)
	# the border: straight from the city towards the enemy
	var b := Vector2.INF; var dir := Vector2.ZERO
	for p in C.towns():
		if p.isl: continue
		for a in 24:
			var d := Vector2.from_angle(a * TAU / 24); for k in range(1, 60):
				var q := Vector2(p.x, p.z) + d * k * 250.0
				if C.foe(q.x, q.y): if range(-4, 5).all(func(i): var z: Vector2 = q + d * i * 60.0; return Map.height(z.x, z.y) > 2 and Map.open(Map.local(z.x, z.y, Map.height(z.x, z.y)))) and range(1, 5).all(func(i): return C.foe(q.x + d.x * i * 250, q.y + d.y * i * 250)): b = q; dir = d
				if C.foe(q.x, q.y): break
			if b != Vector2.INF: break
		if b != Vector2.INF: break
	g._origin(b.x, b.y); var u: Ent = g.make_unit("hmv", 0, Map.local(b.x - dir.x * 700, b.y - dir.y * 700, Map.height(b.x - dir.x * 700, b.y - dir.y * 700)), atan2(dir.x, dir.y)); var inside := 0; g.live.append(u); g.cmd.set_auto(0)
	u.off = true; u.ord = g.tr.order_at(b.x + dir.x * 900, b.y + dir.y * 900); g.pick_goal(u)
	for i in 1600: g.step(.05); if C.shut(u, u.pos): inside += 1
	ok("ground units stop at the border", inside == 0 and Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(b) < 2500, "%.0f m from it" % Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(b))
	g.cmd.sel = [u]; u.ord = {}; g.cmd.order(b + dir * 900); ok("such an order is refused", u.ord.is_empty() and g.hud.msg_s == C.NO, g.hud.msg_s); g.cmd.order(b - dir * 500); ok("on this side it is not", not u.ord.is_empty()); g.cmd.sel = []
	var j: Ent = g.make_unit("jet", 0, Map.local(b.x - dir.x * 3000, b.y - dir.y * 3000, 1200), atan2(dir.x, dir.y)); j.extra = true; g.ops.lift(j, 1000); j.goal = Map.local(b.x - dir.x * 9000, b.y - dir.y * 9000); var far := 0.0; g.cmd.set_auto(2)
	for i in 1800: g.step(.05); if j.alive and C.deep(j.pos.x + Map.ox, j.pos.z + Map.oz): far = maxf(far, Vector2(j.pos.x + Map.ox - b.x, j.pos.z + Map.oz - b.y).dot(dir)); 
	ok("aircraft turn back", far < 22000, "%.0f m beyond the line" % far); ok("no air strike over there", g.mis.air(b + dir * 40000, null, []) == 0 and g.hud.msg_s == C.NO)
	# losing and taking back
	var foes: Dictionary = g.points.filter(func(p): return p.side == g.side(1) and not p.isl)[0]; var neu: Dictionary = g.points.filter(func(p): return p.side == "n")[0]
	for e in g.live.duplicate(): if e.unit: g.sand.drop(e)
	g.S.size = 0; g.S.start = 0; var put := func(p: Dictionary, t: int) -> Ent: var e: Ent = g.make_unit("inf", t, g.ppos(p) + Vector3(8, 0, 0), 0); e.extra = true; e.ord = g.tr.order_at(p.x + 8, p.z); return e
	g.cmd.reinf = false; g.cmd.set_auto(0); var a1: Ent = put.call(foes, 0); var a2: Ent = put.call(neu, 0); var a3: Ent = put.call(P, 1); for e in F.places(0): for d in F.built(e): if d.type == "aaa": F._gone(d)
	for i in 700: a1.hp = 1e5; a2.hp = 1e5; a3.hp = 1e5; g.step(.05)
	ok("enemy and neutral places cannot be taken", foes.owner == 1 and neu.owner == -1, "%s %s" % [foes.owner, neu.owner]); ok("a city can be lost, with its mines", P.owner == 1 and C.works().is_empty() and C.held() == C.towns().size() - 1); g.sand.drop(a3); var a4: Ent = put.call(P, 0)
	for i in 700: a4.hp = 1e5; g.step(.05)
	ok("and taken back", P.owner == 0)
	# saved and loaded
	g.sup[0] = 1000.0; var q2: Vector2 = F.spot(0, "mine", F.post(0, P)); F.start(0, "mine", q2.x, q2.y); await sim(62); var n: String = "test%d" % OS.get_process_id(); var left: float = C.left(); g.save.write(n); g.S.mode = "capture"; g.S.hold = 30; g.start(); await frames(3)
	g.save.load_game(n); ok("saved and loaded", C.on() and absf(C.left() - left) < 1 and C.works().size() == 1 and g.save.list() is Array, "%.0f s left, %d mines" % [C.left(), C.works().size()]); DirAccess.remove_absolute(g.save.path(n))
	# the end
	g.match_t = 3599.9; for i in 6: if g.state != "end": g.step(.05)
	await frames(3); await snap("city_end"); ok("won when the time is up", g.state == "end" and "Victory" in g.hud.end_l.text, g.hud.end_l.text.replace("\n", " · ")); g.S.role = "fight"; g.S.prog = false; g.S.size = 20; g.S.start = 10; g.hud.end_box.hide(); g.start(); await frames(5); await snap("city_spawn")
	ok("a full modern army", T.gen(0, "tank") == 1 and T.gen(1, "jet") == 1 and T.limit(0) > 15 and not T.personal() and F.known(0, "sam") and g.sites[0].any(func(s): return s.structs.any(func(e): return e.type == "sam")), "%d units" % T.limit(0))
	g.spawn_sel = g.spawn_points(0).filter(func(p): return p.n == P.n)[0]; g.deploy("tank"); g.player.hp = 1e6; await sim(2); await frames(5); await snap("city_play")
	g.sand.drop(g.player); g.player = null; g.hud.spawn_box.hide(); g.state = "spawn"; for p in C.towns(): p.owner = 1; p.prog = -1.0
	for i in 3: if g.state != "end": g.step(.05)
	ok("lost without a city", g.state == "end" and "Defeat" in g.hud.end_l.text); g.hud.to_menu(); g.S.mode = "capture"

func sandbox() -> void: # Sandbox: place anything of both sides, take it away, saving, no end
	var X = g.sand; g.S.mode = "sandbox"; g.S.role = "fight"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.S.prog = true; g.hud.menu.hide(); g.start(); await frames(6); var C = g.cmd
	var units := func(t := -1) -> int: return g.ents.filter(func(e): return e.unit and e.alive and e.dom != "drone" and (t < 0 or e.team == t)).size()
	ok("seen from above, nobody there", g.state == "cmd" and units.call() == 0 and X.box.visible); await sim(20); ok("nobody comes by himself", units.call() == 0)
	# a dry, flat, open place near the camera, and deep water
	var land := Vector2(C.x, C.z); for i in 400: var q: Vector2 = Vector2(C.x, C.z) + Vector2.from_angle(i * 2.4) * (300 + i * 60); if X.why("tank", q.x, q.y + 900) == "" and X.why("tank", q.x + 100, q.y + 1000) == "" and X.why("tank", q.x - 100, q.y + 800) == "" and range(9).all(func(k): var z: Vector2 = q + Vector2(k % 3 - 1, k / 3 - 1) * 60; return X.why("tank", z.x, z.y) == "" and g.col.room(Map.local(z.x, z.y), 8)): land = q; break
	C.look(land.x, land.y, 300); var sea := Vector2.INF; for q in Map.meta.SEA: if sea == Vector2.INF and g.ops.deep(Map.local(q[0], q[1])): sea = Vector2(q[0], q[1])
	var riv := Vector2.INF; for q in g.points: if q.isl: riv = sea
	g.still = true; var bad := []
	for f in g.FACS: for t in 2: for ge in 2:
		X.fac = f; X.team = t; X.gen = ge; X.n = 1
		for ty in g.ALL: var L: Array = X.put(sea if g.udef(t, ty, X._gen(ty), f).dom == "sea" else land, ty); if L.size() != 1 or L[0].team != t or L[0].fac != (g.only(ty) if g.only(ty) != "" else f) or not L[0].alive: bad.append("%s %s %d %d %s" % [f, ty, t, ge, g.hud.msg_s])
	ok("every unit of every country, on both sides", bad.is_empty(), "%d placed, failed %s" % [units.call(), bad.slice(0, 5)]); g.still = false; await sim(1); X.wipe(0); X.wipe(1); await sim(.2); ok("cleared", units.call() == 0 and C.sel.is_empty())
	ok("no tank in the sea, no ship on land", X.put(sea, "tank").is_empty() and X.put(land, "ship").is_empty() and X.put(land, "lcu").is_empty(), g.hud.msg_s)
	# with the mouse
	X.team = 0; X.fac = "us"; X.gen = 1; X.n = 4; g._origin(land.x, land.y); C.look(land.x, land.y, 300); await frames(4); X.arm("tank"); await frames(3); var at: Vector2 = Vector2(700, 420); move(at, Vector2.ZERO); C.mouse_at = at; await frames(4); await snap("sandbox_arm"); mouse(at, MOUSE_BUTTON_LEFT, true); mouse(at, MOUSE_BUTTON_LEFT, false); await frames(3)
	ok("four tanks with one click", units.call(0) == 4 and C.armed == "put", "%d, %s" % [units.call(0), g.hud.msg_s]); X.team = 1; X.fac = "ru"; X.n = 9; X.put(land + Vector2(0, 900), "tank"); X.n = 1; ok("nine of the enemy", units.call(1) == 9, "%d, %s, %s" % [units.call(1), g.hud.msg_s, X.why("tank", land.x, land.y + 900)])
	var A: Array = X.put(land + Vector2(150, 0), "aaa"); ok("a defence", A.size() == 1 and A[0].built and A[0].alive and A[0].team == 1, g.hud.msg_s); X.team = 0; X.fac = "us"; X.n = 1; var J: Ent = X.put(land + Vector2(-300, 0), "jet")[0]; ok("a jet flies", J.pos.y > Map.ghw(J.pos) + 500 and not J.gnd)
	C.disarm(); ok("window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(Rect2(X.box.position, X.box.size * X.box.scale)), "%s, scale %s" % [X.box.size, X.box.scale])
	A[0].hp = 1e6; var R: Array = g.ents.filter(func(e): return e.unit and e.team == 1 and e.type == "tank" and e.alive); var from: Array = R.map(func(e): return e.pos); g.S.diff = 0; await sim(8); ok("red stays where it is", R.any(func(e): return e.alive) and range(R.size()).all(func(i): return R[i].pos.distance_to(from[i]) < 30)); ok("and is seen", R.all(func(e): return not e.alive or C.seen(e))); await frames(5); await snap("sandbox")
	X.eye = false; X.wipe(0); await sim(6); ok("with fog it is not", not R.any(func(e): return e.alive and C.seen(e)))
	X.act = 2; X._turn(); await sim(60); ok("red attacks when told", R.any(func(e): return e.alive and e.pos.distance_to(from[R.find(e)]) > 60)); X.act = 0
	# strikes cost nothing, taking away, saving
	ok("strikes at any time", g.abil.values().all(func(v): return v <= 0) and g.sup[0] > 1e5); C.armed = "del"; var k0: int = units.call(1); var v: Ent = g.live.filter(func(e): return e.unit and e.team == 1)[0]; X.click(Vector2(v.pos.x + Map.ox, v.pos.z + Map.oz), 40); ok("one removed", units.call(1) == k0 - 1, g.hud.msg_s)
	var aa: Ent = A[0]; X.click(Vector2(aa.pos.x + Map.ox, aa.pos.z + Map.oz), 25); ok("a defence removed", not aa.alive and not g.ents.has(aa)); C.disarm(); X.team = 1; X.fac = "cn"; X.put(land + Vector2(200, 100), "ciws"); X.act = 2; await sim(.2)
	var n := "test%d" % OS.get_process_id(); var before := [units.call(0), units.call(1)]; g.save.write(n); X.wipe(1); g.hud.to_menu(); await frames(3); ok("the role is as before", g.S.role == "fight" and not X.box.visible); g.save.load_game(n); await frames(4); DirAccess.remove_absolute(g.save.path(n))
	ok("saved and loaded", g.state == "cmd" and X.on() and X.act == 2 and [units.call(0), units.call(1)] == before and g.ents.any(func(e): return e.built and e.type == "ciws" and e.team == 1 and e.fac == "cn"), "%s, before %s" % [[units.call(0), units.call(1)], before])
	g._keydown(KEY_I); ok("I closes the window", not X.box.visible); g._keydown(KEY_I); ok("and opens it", X.box.visible); g.hud.to_menu(); g.S.mode = "capture"; g.S.role = "fight"; g.S.prog = false; g.S.diff = 1

func citysim() -> void: # City defence without a player, faster than real time, to tune it. --hold=minutes --size= --modern --side=th|kh --diff=0..2 --secs= at most
	g.S.mode = "city"; g.S.role = "command"; g.S.prog = true; g.S.size = big; g.S.start = 10; var secs := 55
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hold="): g.S.hold = int(a.substr(7))
		if a.begins_with("--secs="): secs = int(a.substr(7))
		if a.begins_with("--side="): g.S.side = a.substr(7)
		if a.begins_with("--diff="): g.S.diff = int(a.substr(7))
		if a == "--modern": g.S.prog = false
	g.hud.menu.hide(); g.start(); g.cmd.set_auto(2); g.tech.auto[0] = true; g.fort.auto[0] = true; var C = g.city; var T = g.tech; Engine.max_fps = 0; var t0 := Time.get_ticks_msec(); var next := 0.0; var built := {}; var low := 99; var K := [[0, 0], [0, 0]]; g.on_kill = func(e, by): if e.unit: K[e.team][0 if e.cls in ["soft", "armor"] else 1] += 1
	while Time.get_ticks_msec() - t0 < secs * 1000 and g.state != "end":
		for i in 20: if g.state != "end": g.step(.1)
		for e in C.works(): built[e] = true
		low = mini(low, C.held())
		if g.match_t >= next:
			next += g.S.hold * 6.0; var over: int = g.live.filter(func(e): return e.team == 0 and e.unit and e.dom == "ground" and C.shut(e, e.pos)).size()
			print("SIM %3d min  cities %d/%d  units %d of %d / %d of %d  research %d/%d  supply %d/%d  income %.1f/%.1f  works %d of %d built  defences %d  over the border %d, red units on this side %d, attacking %s now %s, lowest %d, lost ground/other blue %s red %s" % [g.match_t / 60, C.held(), C.towns().size(), g.tr.team_count(0), T.limit(0), g.tr.team_count(1), T.limit(1), T.count(0), T.count(1), g.sup[0], g.sup[1], T.income(0), T.income(1), C.works().size(), built.size(), g.fort.places(0).reduce(func(n, S): return n + g.fort.built(S).size(), 0) - C.works().size(), over, g.live.filter(func(e): return e.team == 1 and e.dom == "ground" and e.unit and Map.cell(e.pos.x + Map.ox, e.pos.z + Map.oz) & 7 == C.ban(0) % 2 + 1).size(), C.push.map(func(q): return q.n), g.defend[0].map(func(q): return q.n), low, K[0], K[1]])
		await frames(1)
	print("SIM end: %s after %d min, %d of %d cities" % [g.state, g.match_t / 60, C.held(), C.towns().size()]); ok("city simulation", g.match_t > 60)

func roads() -> void: # the corrected roads near Sisophon, the road editor of the Sandbox
	var far := func(a: Vector2, b: Vector2) -> float:
		var w := Map.route(a.x, a.y, b.x, b.y); var L := 0.0; for i in range(2, w.size(), 2): L += Vector2(w[i] - w[i - 2], w[i + 1] - w[i - 1]).length()
		return L if w.size() > 0 else 1e9
	var a := Vector2(-90600, -58900); var b := Vector2(-88200, -58300); ok("west of Sisophon", far.call(a, b) < 4000, "%.1f km" % (far.call(a, b) / 1000)); a = Vector2(-77600, -59600); b = Vector2(-74000, -59100); ok("east of Sisophon", far.call(a, b) < 6500, "%.1f km" % (far.call(a, b) / 1000))
	var lone := 0; for k in Map.radj: if k.size() == 1: lone += 1
	ok("few dead ends", lone < 120, "%d" % lone); ok("no corrections of the player in tests", Map.fixes.is_empty())
	g.S.mode = "sandbox"; g.S.role = "fight"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(6); var C = g.cmd; var X = g.rfx; var S = g.sand; X.path = "user://test_roads_%d.json" % OS.get_process_id()
	# a place where two roads lie on both sides of a river, with no bridge close by
	var P := Vector2.INF; var Q := Vector2.INF
	for r in Map.riv:
		if P != Vector2.INF: break
		var p: PackedFloat64Array = r.p
		for i in range(8, p.size() / 4 - 8, 6):
			var o := Vector2(p[i * 4], p[i * 4 + 1]); var d := (Vector2(p[i * 4 + 4], p[i * 4 + 5]) - o).normalized().orthogonal(); var hw: float = p[i * 4 + 2]; if hw > 170 or p[i * 4 + 3] < 1: continue
			var u := o + d * (hw + 250); var v := o - d * (hw + 250); var A := Map.nearest_road(u.x, u.y, 1500); var B := Map.nearest_road(v.x, v.y, 1500); if A.is_empty() or B.is_empty(): continue
			var pa := Vector2(A.x, A.z); var pb := Vector2(B.x, B.z); if (pa - o).dot(d) < hw + 40 or (pb - o).dot(d) > -hw - 40 or X.why(pa, pb) != "" or pa.distance_to(pb) < 950 or far.call(pa, pb) < 9000: continue
			if g.bri.leg(pa, pb).x == 1: P = pa; Q = pb; break
	ok("found a river between two roads", P != Vector2.INF, "%s %s" % [P, Q]); if P == Vector2.INF: return
	var m := (P + Q) / 2; g._origin(m.x, m.y); C.look(m.x, m.y, 900); await frames(20); var nb := Map.br.size(); var ne := Map.re.size(); var was: float = far.call(P, Q)
	var g0: Array = g.bri.pack(); var bx: Dictionary = Map.br[3]; g.bri._down(bx); var bp: Vector2 = bx.a # a destroyed bridge stays destroyed
	S.road("rlink"); ok("armed", C.armed == "rlink" and "starts" in C.hint(), C.hint()); X.click(P, 40); X.click(m + (P - Q).orthogonal().normalized() * 30, 5); ok("a bend", X.pts.size() == 2, g.hud.msg_s); C.map_t = 0; await frames(6); await snap("roads_draw"); C.disarm(); ok("right click takes a point back", X.pts.size() == 1 and C.armed == "rlink")
	var t0 := Time.get_ticks_msec(); X.click(Q, 40); var ms := Time.get_ticks_msec() - t0; ok("connected", Map.fixes.size() == 1 and X.pts.is_empty(), "%s, %d ms" % [g.hud.msg_s, ms]); var had := {}; for q in Map.base_br: had[Vector2(q.a[0], q.a[1])] = q
	for q in Map.br: had.erase(q.a)
	ok("with one bridge", Map.br.size() == nb + 1, "%d, lost %s" % [Map.br.size() - nb, had]); ok("way over the river", far.call(P, Q) < P.distance_to(Q) * 1.6 + 200, "%.0f m, before %.0f, straight %.0f" % [far.call(P, Q), was, P.distance_to(Q)])
	var down := Map.br.filter(func(q): return not q.up); ok("the destroyed bridge is the same one", down.size() == 1 and down[0].a.distance_to(bp) < 1); if down.size() == 1: g.bri.mend(down[0])
	# a truck drives over it
	var new: Dictionary = Map.br.filter(func(q): return Geometry2D.get_closest_point_to_segment(g.bri.mid(q), P, Q).distance_to(g.bri.mid(q)) < 60)[0]; await frames(40); await snap("roads_bridge"); S.fac = "us"; S.team = 0; S.n = 1; var out := (P - Q).normalized(); var from: Vector2 = new.a if new.a.distance_to(P) < new.b.distance_to(P) else new.b
	var u: Ent = g.make_unit("apc", 0, Map.local(from.x + out.x * 60, from.y + out.y * 60, 0), atan2(-out.x, -out.y)); u.pos.y = Map.stand(u.pos); g.step(.05); C.sel = [u]; C.order(Q); var wet := false; var over := false; var T := 0.0
	while T < 240 and Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(Q) > 80: await sim(1); T += 1; wet = wet or Map.wet(u.pos) and Map.deck(u.pos) == Map.NONE; over = over or Map.deck(u.pos) > Map.NONE
	ok("a vehicle drives over the new bridge", over and not wet and T < 240, "%.0f s, on the bridge %s, in the water %s" % [T, over, wet])
	# kept: the same in the next game, whatever the mode
	var L: Array = X.read(X.path); ok("saved", L.size() == 1 and L[0].op == "link", str(L)); var wide := func(f: Dictionary) -> int: f.op = "link"; f.p = L[0].p; Map.lay_roads([f]); return Map.re.filter(func(E): return E.own)[-1].cls
	var ends := 9; Map.lay_roads([]); for q in [P, Q]: ends = mini(ends, Map.re[Map.nearest_road(q.x, q.y, 60).e].cls)
	ok("as wide as the widest road it joins", wide.call({id = "own1"}) == ends, "%s m" % Map.ROADW[ends]); ok("also one that an older version saved", wide.call({id = "own1", cls = 2}) == ends); ok("corrections of the project keep theirs", wide.call({id = "gap1", cls = 2}) == 2); Map.lay_roads([]); ok("gone without the file", Map.br.size() == nb and Map.re.size() == ne); g.bri.clear(); ok("comes back from the file", X.redo(L, Rect2(m, Vector2.ZERO).grow(2000)).is_empty() and Map.br.size() == nb + 1)
	# delete: the new road goes, then an old one with a bridge
	S.road("rcut"); X.click(m, 40);
	ok("deleted", Map.br.size() == nb and far.call(P, Q) > 9000, "%s %d %.0f" % [g.hud.msg_s, Map.br.size() - nb, far.call(P, Q)]); X.undo(); ok("taken back", Map.br.size() == nb + 1 and Map.fixes.size() == 1, g.hud.msg_s)
	var ob: Dictionary = Map.br[5]; var om: Vector2 = g.bri.mid(ob); X.click(om, 40); ok("a road with its bridge", Map.br.size() == nb and Map.bridge(om.x, om.y).is_empty() and not Map.on_road(om.x, om.y, 5), g.hud.msg_s); X.undo(); ok("both back", Map.br.size() == nb + 1 and not Map.bridge(om.x, om.y).is_empty())
	# rounder: every sharp bend of the first roads, in the middle of a road and at a junction of two
	var got := {}
	for k in Map.re.size():
		var E: Dictionary = Map.re[k]; if got.size() > 1: break
		if E.has("br") or E.len < 900: continue
		for i in E.p.size() / 2:
			var kind := "node" if i == 0 or i == E.p.size() / 2 - 1 else "bend"; var t: float = X.turn(E, i); if got.has(kind) or t < 45: continue
			var v := Vector2(E.p[i * 2], E.p[i * 2 + 1]); var n0 := Map.fixes.size(); S.road("rbend"); C.armed = "rbend"; X.click(v, 40); if Map.fixes.size() == n0: continue
			var top := 0.0; for F in (Map.re if kind == "node" else [Map.re[k]]): for j in F.p.size() / 2: if Vector2(F.p[j * 2], F.p[j * 2 + 1]).distance_to(v) < 60: top = maxf(top, X.turn(F, j))
			got[kind] = "%.0f to %.0f degrees at %s, fixed %s" % [t, top, v, Map.fixes[-1]]; ok("rounder: " + kind, top < t * .6, got[kind]); break
	ok("both kinds of bends", got.size() == 2, str(got)); S.road("rbend"); C.look(C.x, C.z, 900); await frames(4); await snap("roads_window"); var N := Map.fixes.size(); while not Map.fixes.is_empty() and N < 20: X.undo(); N += 1
	ok("everything taken back", Map.br.size() == nb and Map.re.size() == ne and X.read(X.path).is_empty(), "%d roads, before %d" % [Map.re.size(), ne])
	S.road("rlink"); var sea: Array = Map.meta.SEA[0]; ok("no road into the sea", X.why(P, P + Vector2(100, 0)) == "" and X.why(Vector2(sea[0], sea[1]), Vector2(sea[0] + 500, sea[1])) != ""); DirAccess.remove_absolute(X.path); X.path = X.FILE; g.hud.to_menu(); g.S.mode = "capture"; g.S.role = "fight"
func lite() -> void: # light spy drones that look after themselves: scripts/lite.gd. --case=0..5
	var k := _case(); var I = g.lit; var D = g.drn
	if k < 0:
		for i in 6: await _lite(i)
	else: await _lite(k)
	ok("no drones left behind", D.list.all(func(e): return e.alive) and I.homes.keys().size() < 20)
func _lite_sim(sec: float, f := Callable()) -> void:
	for i in int(sec / .1):
		g.step(.1); if f.is_valid(): f.call()
		if i % 250 == 0: await frames(1)
func _lite(k: int) -> void:
	var I = g.lit; var D = g.drn; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.S.size = 32; g.S.role = "fight"; g.hud.menu.hide()
	if k == 0: # a match with progression: research, the post, the count of units, the map, saving
		g.S.mode = "capture"; g.S.prog = true; g.S.role = "command"; g.start(); await frames(5); var sz := g.hud.size as Vector2
		var F: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; quiet(); var u := post("fpv", 0, Map.local(F.x + 60, F.z + 60)); u.w = []
		await _lite_sim(8); ok("locked until it is researched", I.out(u).is_empty() and I.line(u) == "" and g.fort.why(0, "dpad", F.x + 80, F.z) == "Research it first")
		ok("research after the quadcopter", g.tech.TREE.lite[2] == ["quad"]); g.tech.give(0, "quad"); g.tech.give(0, "lite"); await _lite_sim(6); ok("the drone team launches it by itself", I.out(u).size() == 1, I.line(u))
		ok("not counted as a unit", not g.cmd.selectable(I.out(u)[0]) and I.out(u)[0].extra); g.sup[0] = 200.0; var n0: float = g.sup[0]
		var s: Vector2 = g.fort.spot(0, "dpad", g.fort.post(0, F)); ok("a post at a flag for 10 supply", s != Vector2.INF and g.fort.start(0, "dpad", s.x, s.y) and absf(n0 - g.sup[0] - g.fort.price("dpad")) < .01, "%d" % g.fort.price("dpad")); await _lite_sim(45)
		var S: Dictionary = g.fort.post(0, F); var P: Array = g.fort.built(S).filter(func(e): return e.type == "dpad"); ok("only one at a flag", P.size() == 1 and "already" in g.fort.why(0, "dpad", s.x + 40, s.y + 40), g.fort.why(0, "dpad", s.x + 40, s.y + 40))
		await _lite_sim(5); ok("team and post never watch the same place", I.homes.has(P[0]) and (I.homes[P[0]].goal.is_empty() or I.homes[P[0]].goal.on.distance_to(I.homes[u].goal.on) >= I.APART), "%s · %s" % [I.line(u), I.line(P[0])])
		var m := Vector2(F.x + 5000, F.z - 5000); g.cmd.armed = "spy"; g.cmd._strike(m); ok("the commander gives it a place", I.marks == [m] and g.cmd.armed == "", g.hud.msg_s); await _lite_sim(3); ok("the closest one takes it", I.homes.values().any(func(H): return H.mark == m))
		await _lite_sim(200); ok("and flies there", D.list.any(func(e): return e.type == "d_lite" and I.at(e).distance_to(m) < 1500)); g.cmd.x = m.x; g.cmd.z = m.y; await frames(8); await snap("lite_cmd"); g.cmd.big = true; await frames(6); await snap("lite_map"); g.cmd.big = false
		var pk: Dictionary = g.save.pack(); ok("a saved game keeps the place, not the drones", pk.lite == [m] and pk.ents.all(func(q): return q is Array or not str(q.ty).begins_with("d_"))); I.send(m + Vector2(300, 0)); ok("the same place again: it chooses for itself", I.marks.is_empty(), g.hud.msg_s)
		ok("too far is said", not I.send(Vector2(F.x, F.z) + Vector2(60000, 0)) and "Too far" in g.hud.msg_s, g.hud.msg_s)
		g.hud.toggle_tech(); await frames(5); await snap("lite_research"); ok("research fits", Rect2(Vector2.ZERO, sz).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); g.hud.toggle_tech()
		for f in g.tech.countries(1): g.tech.give(1, "quad", f); g.tech.give(1, "lite", f)
		var hits := 0; for i in 80: if g.fort._plan(1).get("ty", "") == "dpad": hits += 1
		ok("the AI builds launch posts as well", hits > 5, "%d of 80 plans" % hits)
		var d: Ent = D.list.filter(func(e): return e.type == "d_lite")[0]; var up_ := d.pos.y - Map.ghw(d.pos); g.S.prog = false; ok("height", up_ > 350, "%.0f m" % up_)
		# the medium spy drone: 280 km/h on the way, 220 over its place, and it keeps its circle
		var v: Ent = g.make_unit("uav", 0, Map.local(F.x, F.z - 30000, 1800), 0.0); v.extra = true; v.goal = Map.local(F.x, F.z, 0); v.gt = 1e9; v.ord = g.tr.order_at(F.x, F.z); var top := 0.0
		for i in 1600: v.goal = Map.local(F.x, F.z, 0); v.tgt = null; D.spy(v, .1); top = maxf(top, v.speed); if v.pos.distance_to(v.goal) < 9000: break
		ok("medium spy drone: 280 km/h on the way", absf(top * 3.6 - 280) < 6, "%.0f km/h" % (top * 3.6)); var lo := 1e9; var hi := 0.0; var sp := 0.0
		for i in 9000: D.spy(v, .1); if i > 3000: var r := Vector2(v.pos.x - v.goal.x, v.pos.z - v.goal.z).length(); lo = minf(lo, r); hi = maxf(hi, r); sp = maxf(sp, v.speed)
		ok("220 while it circles, on its circle", sp * 3.6 < 226 and lo > 1000 and hi < 2000, "%.0f km/h, %.0f to %.0f m" % [sp * 3.6, lo, hi]); return
	g.S.mode = "sandbox"; g.S.prog = false; g.start(); await frames(6); g.sand.act = 0; g.sand.eye = false; for p in g.points: p.owner = 1
	for s in g.sites[1]: for e in s.structs: e.out = true # their missiles would end every test
	var w := Vector2(-90000, -62000); g._origin(w.x, w.y); var me: Dictionary = {n = "Test", x = w.x, z = w.y, prog = 1.0, owner = 0, side = "th"}; var ps := {n = "Test", x = w.x, z = w.y, structs = [], post = me, tm = 0}; var base: Ent = g.fort.put("dpad", 0, w.x, w.y, 0.0, "us", ps)
	var foe := func(ty: String, x: float, z: float) -> Ent: var e: Ent = post(ty, 1, Map.local(w.x + x, w.y + z)); e.pos.y = Map.gh(e.pos); e.ord = g.tr.order_at(w.x + x, w.y + z); e.ord.keep = true; return e
	match k:
		1, 2: # an enemy 6 or 11 km away, seen for a moment by somebody: is it watched all the time from then on?
			var e: Ent = foe.call("tank", 0, 6000.0 if k == 1 else 11000.0); e.w = []; g.spotted[0][e] = g.match_t + 5; var st := [0, 0, 0, 0.0, 0]; var T := [0.0, INF, 0.0]
			var f := func(): 
				T[0] += .1; var now: bool = D.known(e, 0)
				if T[0] > 30 and now and T[1] == INF: T[1] = T[0]
				if T[1] < INF: st[0] += 1; st[1] += int(now); T[2] = 0.0 if now else T[2] + .1; st[3] = maxf(st[3], T[2])
				st[2] = maxi(st[2], I.out(base).size())
			await _lite_sim(3600, f); var share: float = 100.0 * st[1] / maxi(1, st[0]); var n: int = D.stats.d_lite[0]
			ok("%d km away: watched for an hour without anybody's help" % (6 if k == 1 else 11), T[1] < 60 + e.pos.distance_to(base.pos) / 25 and share > (97.0 if k == 1 else 85.0), "first seen after %.0f s, then %.1f%% of the time, longest gap %.0f s, %d launches, up to %d in the air" % [T[1], share, st[3], n, st[2]])
			ok("none ran out of fuel", D.stats.d_lite[2] == 0 and D.stats.d_lite[3] == 0 and I.homes[base].wait == 0.0, str(D.stats)); await snap("lite_watch"); g.kill(base, null); await _lite_sim(1); ok("no post, no drones", I.out(base).is_empty())
		3: # it follows an enemy that drives; when lost, the next one starts two minutes later and keeps away from there
			var e: Ent = foe.call("tank", 0, 5000); e.w = []; e.ord = {}; g.spotted[0][e] = g.match_t + 5; await _lite_sim(230); ok("arrived", D.known(e, 0), I.line(base)); var see := [0, 0]; var way := [I.at(e)]
			var f := func(): var a: float = g.match_t * .02; way[0] += Vector2(cos(a) * .3, sin(a) * 1.2 + .3); e.pos = Map.local(way[0].x, way[0].y); e.pos.y = Map.gh(e.pos); e.last = e.pos; see[0] += 1; see[1] += int(D.known(e, 0))
			await _lite_sim(500, f); ok("it stays with an enemy that drives", see[1] > see[0] * .95 and I.at(e).distance_to(w + Vector2(0, 5000)) > 1000, "%d%%, %.1f km from where it was found" % [100 * see[1] / see[0], I.at(e).distance_to(w + Vector2(0, 5000)) / 1000]); await snap("lite_follow")
			var L: Array = I.out(base); ok("in the air", L.size() > 0); for d in L: g.kill(d, null)
			await _lite_sim(100); ok("a lost one is not replaced at once", I.out(base).is_empty(), I.line(base)); I.burnt[0] = []; await _lite_sim(40); ok("but after two minutes", I.out(base).size() == 1, I.line(base)); I.out(base)[0].bat = 1.0; await _lite_sim(3); ok("out of fuel is a loss too", I.homes[base].wait > g.match_t + 100)
		5: # a place of the player that is too far to come back from: it goes there all the same, stays to the end, and the next one follows
			var m := w + Vector2(0, 25000); var e: Ent = foe.call("tank", 0, 25000); e.w = []; await _lite_sim(3); ok("the player may send it that far", I.send(m) and "lost" in g.hud.msg_s, g.hud.msg_s); var see := [0, 0.0]
			await _lite_sim(2700, func(): see[0] += int(D.known(e, 0))); ok("it watches there, and the next one follows", see[0] > 3000 and D.stats.d_lite[0] >= 2, "in view for %d of 45 minutes, %s" % [see[0] / 600, D.stats])
		4: # it keeps away from a jammer and a gun it knows of, and still watches; the target of the artillery comes first
			var j: Ent = foe.call("jam", 0, 4500); var a: Ent = foe.call("aa", 3500, 7000); var e: Ent = foe.call("tank", 1500, 8500); for q in [j, a, e]: q.w = q.w.filter(func(x): return x.k == "bullet") if q == a else []; g.spotted[0][q] = g.match_t + 40
			a.ammo = [int(a.w[0].mag)]; a.max_r = a.w[0].rng; a.dr = 1e9 # its gun only
			var near := [1e9, 1e9, 0, 0]; var f := func():
				for q in [j, e]: g.spotted[0][q] = g.match_t + 3
				g.spotted[0][a] = g.match_t + 3
				for d in I.out(base): near[0] = minf(near[0], d.pos.distance_to(j.pos)); near[1] = minf(near[1], d.pos.distance_to(a.pos)); near[2] += 1; near[3] += int([j, a, e].any(func(q): return q.pos.distance_to(d.pos) < 4000))
			await _lite_sim(900, f); ok("it goes around the jammer", near[0] > Map.meta.JAM.r, "%.0f m, jammer reaches %.0f" % [near[0], Map.meta.JAM.r]); ok("and stays out of reach of the gun", near[1] > I.reach(a) - 250, "%.0f m, gun reaches %.0f" % [near[1], I.reach(a) - 200]); ok("not jammed, in view of an enemy", D.stats.d_lite[2] == 0 and near[3] > near[2] * .5, "%s, %d%% of the time close enough" % [D.stats, 100 * near[3] / maxi(1, near[2])])
			for q in [j, a, e]: g.kill(q, null)
			I.seen[0] = {}; I.burnt[0] = []; await _lite_sim(3); var gun := post("spg", 0, Map.local(w.x, w.y - 300)); gun.ord = g.tr.order_at(w.x, w.y - 300); gun.ord.keep = true; var x: Ent = foe.call("tank", -7000, 0); x.w = []; for i in 4: var y: Ent = foe.call("tank", 6000, 300 * i); y.w = []; g.spotted[0][y] = g.match_t + 9999
			g.spotted[0][x] = g.match_t + 9999; g.mis._begin(gun, 0, I.at(x), x); await _lite_sim(4, func(): if g.mis.jobs.has(gun): g.mis.jobs[gun].wait = 9.0); ok("first to what the artillery shoots at", I.homes[base].goal.on.distance_to(I.at(x)) < 800, "%.0f m from it" % I.homes[base].goal.on.distance_to(I.at(x)))
func _range_() -> Vector2: # an empty commander's match on level ground with everything researched, for the tests of 2026-12-26
	g.S.size = 32; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = true; g.S.start = 20; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.cmd.set_auto(0); g.fort.auto = [false, false]; g.tech.auto = [false, false]; g.sup = [500.0, 0.0]
	for id in g.tech.WORKS: for f in g.FACS: g.tech.done[0][f + ":" + id] = true
	var w := _flat(); g._origin(w.x, w.y); g.set_process(false); return w
func _cruise(a: float, dist: float, to: Vector3, w: Dictionary = g.W.kalibr, t := 1) -> Dictionary: # a cruise missile on its way, from the direction a
	var at := to + Vector3(sin(a), 0, cos(a)) * dist; at.y = maxf(0, Map.ghw(at)) + 130; var p: Dictionary = g._proj(w, null, t, at, -Vector3(sin(a), 0, cos(a)) * w.spd, "missile", 300); p.trail = true; p.mx = w.spd; p.spd = w.spd; p.age = 60.0; p.loft = .12; p.tpt = to; return p
func cramshow() -> void: # the C-RAM test the owner starts with cram-test.bat (cram.gd)
	var X = g.sand.cram; var old: Dictionary = g.S.duplicate(); X.start(); await frames(5); g.set_process(false)
	ok("it starts", X.on and g.state == "cmd" and X.box.visible and not g.sand.box.visible and X.G.size() == 2 and X.L.size() == 2 and X.T.size() == 4)
	var seen := {}; for k in X.KINDS:
		X.kind = k; X.fresh(); var w: int = X.wave; var t := await upto(170, func(): return X.wave > w); var N: Dictionary = X.n; seen[k] = N.duplicate(); print("SHOW ", k, " ", N, " after %.0f s, " % t, X.last.text.replace("\n", ", "))
		ok(X.KINDS[k][0] + ": all are counted once", t > 0 and N.fired > 5 and N.fired == N.stop + N.hit + N.near + N.free, str(N)); ok("some are shot down", N.stop > 0)
	ok("full launchers fire everything", seen.grad.fired == 80 and seen.tor.fired == 24 and seen.spg.fired == 12, str(seen)); ok("it leaves rockets alone that miss", seen.grad.free > 5)
	ok("nobody else is in the way", not g.ents.any(func(e): return e.unit and e.alive and not e in X.T + X.L and e.dom != "drone")); g.set_process(true); X.kind = "grad"; X.guns = 6; X.fresh(); g.still = false
	var t1 := await upto(40, func(): return X.P.size() > 10 and X.P.any(func(p): return p.cram)); ok("six C-RAMs", t1 > 0 and X.G.size() == 6); await frames(20); await snap("cram_show"); X.ride(); ok("behind a rocket", g.shot != null); await frames(25); await snap("cram_ride"); X.look(true); await frames(20); await snap("cram_launchers")
	g.hud.to_menu(); await frames(3); ok("back in the menu everything is as before", not X.on and not X.box.visible and g.state == "menu" and ["mode", "role", "fb", "fr", "side", "prog", "size", "start"].all(func(k): return g.S[k] == old[k]))
func cramsim() -> void: # how many cruise missiles C-RAMs stop: one gun and two, single missiles and salvos of four, target close and further away. --case=0..3: Tomahawk at one gun, JASSM at one, Tomahawk at two, JASSM at two; all at the same time
	var C := _case(); var w := await _range_(); var wp: Dictionary = g.W.jassm if C in [1, 3] else g.W.toma; print("SIM ", wp.n)
	for n in [1, 2] if C < 0 else [1 + C / 2]:
		var G := []; for i in n: G.append(_place("ciws", g.FACS[i], w + Vector2(i * 160, 0)))
		for far in [80.0, 400.0, 1000.0]:
			for salvo in [1, 4, 8]:
				var hit := 0; var all := 0; var runs := 60 if salvo == 1 else 24 if salvo == 4 else 12
				for r in runs:
					for e in G: e.sh = {}; e.hp = 1e9; e.out = false; e.hits = []
					var to: Vector3 = Vector3(sin(r * 1.9), 0, cos(r * 1.9)) * far; to.y = Map.ghw(to); var a := r * 2.4; var L := []
					for k in salvo: L.append(_cruise(a + randf_range(-.02, .02), 9000.0 + k * randf_range(20, 160), to + Vector3(randf_range(-20, 20), 0, randf_range(-20, 20)), wp))
					var s := 0.0; var i0: int = g.intc[0]
					while s < 60 and L.any(func(p): return not p.dead and not p.gone): g.step(.05); s += .05
					hit += g.intc[0] - i0; all += salvo; g.projs.clear(); if r % 5 == 0: await frames(1)
				print("CRAM %d gun, target %4d m away, salvo of %d: %3d%% stopped (%d of %d)" % [n, far, salvo, roundi(100.0 * hit / all), hit, all])
		for e in G: g.fort._gone(e)
	ok("measured", true)
func alarm() -> void: # C-RAM against cruise missiles, warnings and reports of missiles, found defences on satellite pictures: scripts/alarm.gd. Cases 0 to 3 can run at the same time
	var C := _case(); var w := await _range_()
	if C in [-1, 0]: await _alarm_cram(w)
	if C in [-1, 1]: await _alarm_warn(w)
	if C in [-1, 2]: await _alarm_report(w)
	if C in [-1, 3]: await _alarm_photo()
func _alarm_cram(w: Vector2) -> void:
	var share := func(G: Array, salvo: int, runs: int, wp: Dictionary) -> float:
		var i0: int = g.intc[0]
		for r in runs:
			for e in G: e.sh = {}; e.hp = 1e9; e.out = false; e.hits = []
			var to := Vector3(sin(r * 1.9), 0, cos(r * 1.9)) * 200; to.y = Map.ghw(to); var L := []; for k in salvo: L.append(_cruise(r * 2.4, 9000.0 + k * 60, to, wp))
			var s := 0.0
			while s < 60 and L.any(func(p): return not p.dead and not p.gone): g.step(.05); s += .05
			g.projs.clear(); if r % 5 == 0: await frames(1)
		return float(g.intc[0] - i0) / runs / salvo
	var A := [_place("ciws", "us", w)]; var one: float = await share.call(A, 1, 40, g.W.kalibr); var four: float = await share.call(A, 4, 24, g.W.cj10); ok("one C-RAM stops most single cruise missiles", one > .8, "%d%%" % (one * 100)); ok("and most of a salvo of four, not all", four > .7 and four < .98, "%d%%" % (four * 100))
	A.append(_place("ciws", "ru", w + Vector2(150, 0))); var two: float = await share.call(A, 4, 24, g.W.kalibr); ok("two of them nearly the whole salvo", two > .9, "%d%%" % (two * 100))
	var i1: int = g.intc[0]; for r in 24: # it has flown past already, to a neighbour 3 km further
		for e in A: e.sh = {}
		var q := _cruise(r * 2.4, -700.0, Vector3(0, Map.gh(Vector3.ZERO), 0)); q.tpt = q.pos + q.vel.normalized() * 2300; q.tpt.y = Map.ghw(q.tpt); var s := 0.0; while s < 20 and not q.dead and not q.gone: g.step(.05); s += .05
	ok("they shoot at what already flew past to a neighbour", g.intc[0] - i1 >= 10, "%d of 24" % (g.intc[0] - i1)); g.projs.clear()
	A[0].sh = {}; var L := []; for k in 2: L.append(_cruise(1.0, 2300.0, Vector3(0, Map.gh(Vector3.ZERO), 0)))
	g.step(.25); var T := []; for e in A: for q in e.sh.guns: T.append(q.tgt)
	ok("two guns take two missiles", T.size() == 2 and T[0] != null and T[1] != null and not is_same(T[0], T[1]))
func _alarm_warn(w: Vector2) -> void:
	for S in g.sites[0]: for e in S.structs: e.out = true # their radars must not help
	var A = g.alm; var at := Vector3(0, Map.gh(Vector3.ZERO), 0); var until := func(p: Dictionary) -> float: # metres from the target at the moment of the warning, -1: none
		A.last = ""; A.told = []; g.hud.msg_s = ""
		for i in 4000: # 200 seconds are more than any of them needs
			if p.dead or p.gone or p.pos.distance_to(p.tpt) <= 700: break
			g.step(.05); if "INCOMING" in A.last: return p.pos.distance_to(p.tpt)
		return -1.0
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; P.x = w.x; P.z = w.y + 100 # a flag of ours right here
	var no: float = await until.call(_cruise(0.0, 26000.0, at)); ok("no radar, no warning", no < 0 and not A.marks.size(), "%.0f m, %s" % [no, A.last]); g.projs.clear()
	var eye: Ent = _foe("tank", w + Vector2(0, 400)); eye.team = 0; var e0: float = await until.call(_cruise(0.0, 26000.0, at)); ok("without radar somebody has to see it", e0 > 0 and e0 < 3500, "%.0f m" % e0); g.projs.clear(); g.live.erase(eye); g.ents.erase(eye); eye.node.queue_free()
	var r := {}
	for ty in ["rds", "rdo", "rdn"]:
		var e := _place(ty, "us", w + Vector2(60, 0)); r[ty] = await until.call(_cruise(0.0, 40000.0, at)); print(ty, "  ", A.last, "  ", g.hud.msg_s); g.projs.clear()
		if ty == "rdo": e.out = true; r.out = await until.call(_cruise(0.0, 40000.0, at)); e.out = false
		g.fort._gone(e); g.projs.clear()
	ok("the small radar sees it at 8 km, large ones earlier", r.rds > 6500 and r.rds < 8000 and r.rdo > 10000 and r.rdo <= 20000 and r.rdn >= r.rdo and r.rdn <= 30000, str(r)); ok("not when it is out of action", r.out < 0, str(r.out))
	var rad := _place("rdn", "ru", w + Vector2(60, 0)); var L := []; for k in 4: L.append(_cruise(.02 * k, 24000.0 + 150 * k, at + Vector3(k * 12, 0, 0)))
	A.last = ""; A.told = []; while not "4 cruise" in A.last and not L[0].dead: g.step(.05)
	ok("says how many, where and when", "4 cruise missiles" in A.last and P.n in A.last and "seconds" in A.last and g.hud.msg_s == A.last and g.hud.msg_t > 4, A.last); var n: int = g.hud.feeds.size(); for i in 100: g.step(.05)
	ok("once is enough", g.hud.feeds.size() == n); g.cmd.look(w.x, w.y, 3000.0)
	g.cmd.set_big(true); g.cmd.vc = w; g.cmd.vspan = 40000.0; g.set_process(true); await frames(6); await snap("alarm_map"); g.set_process(false); g.cmd.set_big(false); g._origin(w.x, w.y); g.projs.clear()
	var b: Dictionary = g._proj(g.W.atacms, null, 1, at + Vector3(0, 40000, 40000), Vector3(0, -500, -900), "missile", 200); b.tpt = at; b.age = 99.0; b.spd = 1000.0; b.mx = 1300.0; var db: float = await until.call(b); ok("ballistic missiles too, from further away", db > 40000 and "ballistic missile" in A.last, "%.0f m, %s" % [db, A.last]); g.projs.clear()
	var c := _cruise(0.0, 26000.0, at + Vector3(60000, 0, 0)); var ow: bool = A.ours(c.tpt); A.last = ""; for i in 200: g.step(.05)
	ok("nothing about what is not for us", ow or A.last == "", A.last); g.projs.clear(); g.fort._gone(rad)
	var foe := _place("rdn", "us", w + Vector2(60, 0)); foe.team = 1; g.live = g.ents.filter(func(e): return e.alive); var m := _cruise(0.0, 6000.0, at, g.W.toma, 0); g.threats = [m]; A.t = 0; A.update(.05); ok("Red's radars see ours", A.seen(m))
func _alarm_report(w: Vector2) -> void:
	var A = g.alm; var P: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; P.x = w.x; P.z = w.y; var at := Vector3(0, Map.gh(Vector3.ZERO), 0); var L := []
	for i in 5: var u: Ent = g.make_unit("inf" if i < 3 else "hmv", 0, Vector3(i * 6 - 12, 0, 4), 0.0); u.pos.y = Map.gh(u.pos); u.extra = true; u.w = []; u.ord = g.tr.order_at(u.pos.x + w.x, u.pos.z + w.y); g.live.append(u); L.append(u)
	var far: Ent = g.make_unit("tank", 0, Vector3(27, 0, 0), 0.0); far.pos.y = Map.gh(far.pos); far.extra = true; far.ord = g.tr.order_at(w.x + 27, w.y); g.live.append(far); g.step(.05)
	for k in 2: _cruise(0.0, 1500.0 + 200 * k, at)
	for i in 300: g.step(.05)
	ok("the report says what hit, where and what is lost", A.last.begins_with(P.n) and "2× Kalibr" in A.last and "lost" in A.last and g.hud.msg_s == A.last, A.last); ok("all of them", L.all(func(u): return not u.alive) and g.udef(0, "inf").n in A.last)
	ok("it stays on the map", A.marks.size() == 1 and Vector2(A.marks[0][0], A.marks[0][1]).distance_to(w) < 100, str(A.marks)); var sv: Array = g.save.pack().alarm; A.marks = []; A.unpack(sv); ok("and in a save", A.marks.size() == 1)
	g.cmd.set_big(true); g.cmd.vc = w; g.cmd.vspan = 9000.0; g.set_process(true); await frames(20); await snap("alarm_report"); g.set_process(false); g.cmd.set_big(false); g._origin(w.x, w.y); A.last = ""
	for i in 3: var s: Dictionary = g._proj(g.W.hellfire, null, 1, at + Vector3(300, 60, 0), Vector3(-200, -30, 0), "missile", 9); s.tpt = at + Vector3(300, 0, 200); s.spd = 200.0; s.mx = 200.0; g.step(.05)
	for i in 300: g.step(.05)
	ok("small things that hit nothing are not reported", A.last == "", A.last)
	var c := _place("ciws", "us", w + Vector2(60, 0)); c.hp = 1e9; A.last = ""; var tries := 0
	while tries < 8 and not "shot down" in A.last: tries += 1; _cruise(0.0, 6000.0, at); for i in 600: g.step(.05)
	ok("it also says what was shot down", "shot down by C-RAM" in A.last, A.last); var old: Dictionary = g.save.pack(); old.erase("alarm"); A.unpack(old.get("alarm", [])); ok("old saves", A.marks.is_empty())
	g.fort._gone(c); var b: Dictionary = g._proj(g.W.mk84, null, 1, at + Vector3(-1000, 1500, 0), Vector3(60, 0, 0), "bomb", 90); b.g = 9.8; var d: Vector3 = A.dest(b); b.pos.y += 3000; while not b.dead and b.pos.y > at.y + 1500: g.step(.05)
	d = A.dest(b); while g.projs.has(b): g.step(.05)
	ok("where a bomb will land", Vector2(d.x - b.pos.x, d.z - b.pos.z).length() < 60, "%.0f m off" % Vector2(d.x - b.pos.x, d.z - b.pos.z).length())
func _alarm_photo() -> void: # item 5: found defences at flags have their picture on close maps too
	var F: Dictionary = g.points.filter(func(p): return p.owner == 1)[0]; var S: Dictionary = g.fort.post(1, F); g.fort.posts[1][F.n] = S; var L := []; for i in 3: var x: float = F.x + 60 + i * 45; L.append(g.fort.put(["sam", "ciws", "rdn"][i], 1, x, F.z - 60, .4, "ru", S))
	g._origin(F.x, F.z); g.live = g.ents.filter(func(e): return e.alive); g.cmd.look(F.x, F.z, 900.0); g.cmd.set_big(true); g.cmd.vc = Vector2(F.x + 90, F.z - 40); g.cmd.vspan = 900.0; g.set_process(true); g.still = true; await frames(40)
	var pic := func() -> Array: return L.map(func(e): return g.sat.tops.has("%s/%s/1/1" % [e.fac, e.type]))
	ok("nothing about hidden ones", pic.call() == [false, false, false]); await snap("photo_hidden"); for e in L: g.spotted[0][e] = INF
	await frames(60); ok("found defences at a flag are on the picture", pic.call() == [true, true, true], str(pic.call())); await snap("photo_found")
func limits() -> void: # items 10 and 11 of 2026-12-26: every kind of defence has its own limit, radars stand at flags too. --case=0 rules and radars, 1 the AI and City defence
	await _range_(); var F = g.fort; var base: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.get("isl", false))[0]
	if _case() in [-1, 0]: await _limits_rules(F, base, P)
	if _case() in [-1, 1]: await _limits_ai(F)
const LIMITS := {aaa = [6, 3], ciws = [6, 2], msl = [3, 1], pd = [3, 2], sam = [2, 1], abm = [1, 0], rdo = [1, 1], rdn = [1, 1], jmst = [1, 1]}
func _limits_rules(F, base: Dictionary, P: Dictionary) -> void:
	var got := {}
	for ty in LIMITS:
		got[ty] = [0, 0]
		for i in 2:
			for k in 8:
				g.sup[0] = 500.0; var S: Dictionary = F.post(0, P) if i else base; var q: Vector2 = F.spot(0, ty, S); if q != Vector2.INF and F.start(0, ty, q.x, q.y): got[ty][i] += 1
	ok("agreed limits, no common one", str(got) == str(LIMITS), str(got)); var gun: Vector2 = Vector2(base.x + 300, base.z + 300); ok("the reason is told", F.why(0, "aaa", gun.x, gun.y) == base.n + " has 6 of these already, the most there can be", F.why(0, "aaa", gun.x, gun.y))
	for j in F.jobs: j.left = 0.0
	g.step(.05); var S: Dictionary = F.post(0, P); ok("all stand", F.used(base) == 24 and F.used(S) == 12 and F.jobs.is_empty(), "%d, %d" % [F.used(base), F.used(S)])
	var old: Ent = F.built(base).filter(func(e): return e.type == "aaa")[0]; ok("an upgrade needs room too", not "ciws" in F.ups(0, old) and not F.start(0, "ciws", 0, 0, old)); F._gone(F.built(base).filter(func(e): return e.type == "ciws")[0]); ok("and works with room", "ciws" in F.ups(0, old) and F.start(0, "ciws", 0, 0, old) and F.full_of(base, "ciws")); F.cancel(F.jobs[0])
	g._origin(P.x, P.z); for e in g.ents: if not e.unit and e.type != "rdn": e.out = true # only the new radar at the flag is left
	for e in F.built(base): e.out = true
	var rad: Ent = F.built(S).filter(func(e): return e.type == "rdn")[0]; for e in g.live: if e.unit: e.out = true
	var jet: Ent = g.make_unit("jet", 1, rad.pos + Vector3(0, 5000, 40000), 0.0); jet.extra = true; jet.d = jet.d.duplicate(); jet.d.stealth = 1.0; g.live = g.ents.filter(func(e): return e.alive); g.spotted[0].erase(jet); for i in 40: jet.pos = rad.pos + Vector3(0, 5000, 40000); g.step(.05)
	ok("a radar at a flag finds aircraft", g.spotted[0].get(jet, 0.0) >= g.match_t); jet.alive = false; jet.node.queue_free(); g.ents.erase(jet); g.live.erase(jet)
	var m := _cruise(0.0, 34000.0, rad.pos); while not m.dead and not g.alm.seen(m) and m.pos.distance_to(rad.pos) > 3000: g.step(.05)
	ok("and cruise missiles", m.pos.distance_to(rad.pos) > 9000, "at %.1f km" % (m.pos.distance_to(rad.pos) / 1000)); g.projs.clear()
	for e in g.ents: e.out = false
	var V = g.hud.fort; V.toggle(); V.show(base); await frames(8); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); await snap("limits_base"); V.show(F.post(0, P)); await frames(8); await snap("limits_flag"); V.toggle()
	var sv: Dictionary = F.pack(); var extra: Array = F.built(base).filter(func(e): return e.type == "aaa").map(func(e): return [e.type, 0, e.fac, base.n, false, e.pos.x + Map.ox + 30, e.pos.z + Map.oz, 0.0, e.hp, g.rep.pack(e)]); sv.built = extra + extra; for tm in 2: for q in F.places(tm): for e in F.built(q): F._gone(e)
	F.posts = [{}, {}]; F.unpack(sv); ok("an old save with more than that still loads", F.count(base, "aaa") == extra.size() * 2 and F.why(0, "aaa", gun.x, gun.y) != "", str(F.count(base, "aaa")))
func _limits_ai(F) -> void:
	F.auto[1] = true; g.fort.auto[1] = true; for id in g.tech.WORKS: for f in g.FACS: g.tech.done[1][f + ":" + id] = true
	for i in 700: F.fund[1] = 900.0; g.sup[1] = 600.0; F.t += 5; F.now = 1.0; F.update(.05); for x in F.jobs: x.left = 0.0
	var kinds := {}; var over := []; var at := {}
	for S in F.places(1): for ty in F.items():
		var n: int = F.count(S, ty); if n == 0: continue
		kinds[ty] = kinds.get(ty, 0) + n; if S.has("post"): at[ty] = at.get(ty, 0) + n
		if F.items()[ty].has("cap") and n > F.cap(S, ty): over.append([S.n, ty, n])
	ok("the AI keeps the limits", over.is_empty() and kinds.size() > 5, "%s %s" % [kinds, over]); ok("and puts radars at flags", at.get("rdn", 0) + at.get("rdo", 0) > 0, "at flags: %s" % at); ok("bases get more than two guns", g.sites[1].any(func(S): return F.count(S, "aaa") + F.count(S, "ciws") > 2))
	g.S.mode = "city"; g.start(); await frames(4); quiet(); F.auto = [false, false]; var S: Dictionary = F.post(0, g.points.filter(func(p): return p.owner == 0)[0]); ok("City defence: no limit for Blue's air defences", ["aaa", "sam", "abm", "rdn"].all(func(ty): return F.fits(ty, S) and F.cap(S, ty) == F.FREE) and F.cap(S, "mgp") == 3)
	var E: Array = g.sites[1]; ok("but for Red", E.is_empty() or F.cap(E[0], "aaa") == 6); g.S.mode = "capture"
func glance() -> void: # item 16 of 2026-12-26: health, ammunition and loading of our own defences (cond.gd)
	var w: Vector2 = await _range_(); var at := Vector3(0, Map.gh(Vector3.ZERO), 0); var X = g.cnd; var D := {}; var i := 0
	for ty in ["ciws", "pd", "sam", "msl", "aaa", "mgp", "atgm", "mort", "rkp", "abm", "jmst", "wtow", "rdn"]: var e := _place(ty, "us", w + Vector2(-90 + i % 5 * 45, -60 + i / 5 * 45)); D[ty] = e; i += 1
	var A := {}; for ty in D: A[ty] = X.of(D[ty]); print(ty, "  ", A[ty].s, "  [", X.word(A[ty]), "]")
	ok("everything is full at first", A.values().all(func(c): return c.hp == 1 and c.load == 0 and (c.a == 1 or c.a == -1)) and A.sam.s.begins_with("4 of 4 missiles") and A.jmst.s == "works" and A.jmst.a == -1 and A.abm.s.contains("interceptors"))
	var c: Ent = D.ciws; var low := 1.0; var wait := 0.0; var seen_ := {} # a long attack empties a C-RAM and the missile batteries
	for q in 14:
		for k in 4: _cruise(.05 * k, 5200.0 + 120 * k, c.pos)
		for n in 160: g.step(.05); for e in D.values(): e.hp = 1e9; e.out = false; e.hits = []
		var x: Dictionary = X.of(c); if x.load <= 0: low = minf(low, x.a)
		wait = maxf(wait, x.load); for ty in ["pd", "sam"]: var y: Dictionary = X.of(D[ty]); if y.a < 1 or y.load > 0: seen_[ty] = y.s
	g.projs.clear(); for ty in ["pd", "sam"]: D[ty].out = true
	c.sh.guns[0].left = 1.0; for k in 4: _cruise(.05 * k, 5200.0, c.pos)
	for n in 520: g.step(.05); c.hp = 1e9; wait = maxf(wait, X.of(c).load)
	for e in D.values(): e.hp = e.d.hp; e.out = false; e.hits = []
	ok("rounds go down and loading is told", low < .95 and wait > 5, "lowest %d%%, longest wait %.0f s" % [low * 100, wait]); ok("missiles too", seen_.size() == 2, str(seen_)); g.projs.clear()
	var m: Ent = D.mgp; m.ammo[0] = 50; ok("rounds of a gun post", X.of(m).s == "50 of 200 rounds" and is_equal_approx(X.of(m).a, .25), X.of(m).s); m.ammo[0] = 0; m.rel[0] = 4.0; ok("and its loading", X.of(m).s == "loading 4 s" and X.word(X.of(m)) == "4 s", X.of(m).s)
	var S: Dictionary = g.sites[0][0]; var j: Ent = D.jmst; j.hp = j.d.hp * .55; g.damage(j, 90, null, j.pos, g.W.mk84); ok("out of action with the time of the repair", X.of(j).out and X.of(j).s.begins_with("out of action, ") and X.word(X.of(j)) == "out", "%s, %.0f health" % [X.of(j).s, j.hp]); ok("summed up for the place", X.total(S).contains("1 out of action") and X.total(S).contains("loading"), X.total(S))
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; var Q: Dictionary = g.fort.post(0, P); g.fort.posts[0][P.n] = Q; for k in 3: g.live.append(g.fort.put(["aaa", "pd", "rdn"][k], 0, P.x + 60 + k * 45, P.z - 60, .4, "ru", Q))
	g.sup[0] = 500.0; var V = g.hud.fort; V.toggle(); V.show(S); await frames(6); V.cond_b.pressed.emit(); await frames(6); ok("every place is listed", V.chips.filter(func(q): return q[2] == null).size() == 2 and V.chips.filter(func(q): return q[2] is Ent).size() == D.size() + 3, str(V.chips.size())); ok("the window fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect())); await snap("glance_list")
	var tor: Array = V.chips.filter(func(q): return q[2] is Ent and q[2].site == Q and q[2].type == "pd")[0]; var e2 := InputEventMouseButton.new(); e2.button_index = MOUSE_BUTTON_LEFT; e2.pressed = true; e2.position = tor[0].get_center(); V.over.gui_input.emit(e2); await frames(6); ok("a click shows it", V.pick == tor[2] and V.S.n == P.n, V.sel_l.text); await snap("glance_flag"); V.toggle()
	if shots != "": g.set_process(false); g._origin(w.x, w.y); g.cmd.look(w.x, w.y); g.set_process(true); g.still = true; g.cmd.d = 260; g.cmd.pitch = -.6; await frames(60); await snap("glance_3d"); g.cmd.set_big(true); g.cmd.vc = w; g.cmd.vspan = 700.0; await frames(40); await snap("glance_map"); g.cmd.set_big(false); g.still = false
func _click(p: Vector2, alt := false) -> void: # the right button in the 3D view of the commander
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = true; e.alt_pressed = alt; e.position = p; g.cmd._gui_input(e); await frames(2)
func details() -> void: # item 8 of 2026-12-26: what we know about an enemy (intel.gd)
	var w: Vector2 = await _range_(); var I = g.hud.intel; var C = g.cmd; g.still = true; g.set_process(true); C.look(w.x, w.y); C.d = 300; C.pitch = -.7; await frames(4)
	var a: Ent = g.make_unit("tank", 1, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0); a.extra = true; g.live.append(a); var mine := _foe("tank", w + Vector2(60, 0)); mine.team = 0; g.spotted[0][a] = 0.0; await frames(3); C.sel = []; var at := func() -> Vector2: return g.hud.proj(a.center())
	await _click(at.call()); ok("nothing about an enemy nobody sees", not I.box.visible and I.e == null); g.spotted[0][a] = g.match_t + 1e6; await frames(2); await _click(at.call()); ok("right click with nothing selected", I.box.visible and I.e == a, I.name_l.text + " | " + I.rows.text.replace("\n", " | ")); await frames(6); await snap("details_tank")
	ok("type, health, weapons and ranges", I.name_l.text == a.d.n and "100% health" in I.hp_l.text and a.w[0].n + ": " + g.hud.km(a.w[0].rng) in I.rows.text and "Speed" in I.rows.text and "Main battle tank" in I.role_l.text)
	I.close(); C.sel = [mine]; var o0 = mine.ord; await _click(at.call()); ok("with units selected it is still the attack order", not I.box.visible and not is_same(mine.ord, o0) and mine.ord.get("tgt") == a, str(mine.ord.keys())); mine.ord = o0; await _click(at.call(), true); ok("Alt shows details and gives no order", I.box.visible and is_same(mine.ord, o0)); C.mouse_at = at.call(); await frames(4); ok("the hint tells both", "Alt + right click" in C.hint(), C.hint()); C.mouse_at = Vector2.INF
	g.damage(a, a.hp * .4, null, a.pos, g.W.mk84); await wait(.6); ok("health follows", I.bar.value < .99, I.hp_l.text); g.spotted[0][a] = 0.0; await wait(.6); var hp0: String = I.rows.text; a.pos += Vector3(900, 0, 0); await wait(.6); ok("out of sight it stands still", "Out of sight" in I.hp_l.text and I.rows.text == hp0, I.hp_l.text); await wait(7.0); ok("and closes", not I.box.visible)
	a.pos -= Vector3(900, 0, 0); g.spotted[0][a] = g.match_t + 1e6; C.sel = []; C.set_big(true); C.vc = w; C.vspan = 5000.0; var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = true; e.position = C.tmap.size / 2; C._map_input(e); ok("on the map too", I.e == a); await frames(20); await snap("details_map"); C.set_big(false); I.close()
	var none := [] # every type of every country has a role, and nothing breaks
	for f in g.FACS: for ty in g.FAC[f].def.keys(): for gen in 2:
		if ty.begins_with("d_"):
			if I.ROLE.get(ty, "") == "" and not none.has(ty): none.append(ty)
			continue
		var u: Ent = g.make_unit(ty, 1, a.pos + Vector3(0, 0, 40), 0.0, false, gen, f); g.spotted[0][u] = g.match_t + 1e6
		if not I.open(u) or I.role(u) == "" or I.rows.text == "" or (not u.w.is_empty() and not "Weapons:" in I.rows.text): none.append(f + "/" + ty)
		elif I.box.size.y > 560: none.append("%s/%s is %d high" % [f, ty, I.box.size.y])
		if ty == "ship" and f == "cn" and gen == 1: await frames(3); await snap("details_ship")
		I.close(); u.alive = false; u.node.queue_free(); g.ents.erase(u)
	ok("every type is described", none.is_empty(), str(none)); var F := _place("sam", "ru", w + Vector2(0, 90)); F.team = 1; ok("not an unseen defence", not I.open(F)); g.fog.find(F); ok("a found one", I.open(F) and "Patriot" not in I.name_l.text and "against aircraft" in I.rows.text, I.rows.text.replace("\n", " | ")); I.close(); ok("your own can be opened too", I.open(mine)); I.close()
	g.still = false; g.S.prog = false; g.S.role = "fight"; g.start(); await frames(4); quiet(); g.spawn_sel = g.spawn_points(0)[0]; g.deploy("tank"); await frames(6); var b := post("aa", 1, g.player.pos + Vector3(1500, 0, 0)); b.w = []; g.spotted[0][b] = g.match_t + 900; g.guide.open_map(true); await frames(3); g.guide.view = Vector3(b.pos.x + Map.ox, b.pos.z + Map.oz, 6000); var r: Rect2 = g.guide.frame()
	e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = true; e.alt_pressed = true; e.position = r.get_center(); g.guide.map_input(e); await frames(4); ok("as one unit on the big map", I.box.visible and I.e == b); await snap("details_play"); g.guide.open_map(false); await frames(3); ok("closes with the map", not I.box.visible)
func drive_() -> void: # do vehicles on roads use their full speed? Case 0: alone, 1: in a group, 2: with the camera beside them, where trees and houses count, 3: the player at the wheel. Prints what slows them down
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.cmd.set_auto(0); g.cmd.reinf = false; g.set_process(false); seed(7)
	if C == 3: await _drive_self(); return
	if true:
		var F: Array = g.points.filter(func(p): return not p.has("isl") or not p.isl); var U := []; var T := ["hmv", "tank", "apc", "aa", "spg", "mlrs"]
		for i in 24:
			var k: int = i if C != 1 else i / 4; var P: Dictionary = F[k * 5 % F.size()]; var Q: Dictionary = F[(k * 5 + 1 + k % 3) % F.size()]; g._origin(P.x, P.z)
			var q: Dictionary = Map.nearest_road(P.x + i % 4 * 25, P.z, 3000.0); var a := Map.local(q.x if q.has("x") else P.x + i % 4 * 25, q.z if q.has("z") else P.z); a.y = Map.gh(a); var u: Ent = g.make_unit(T[i % 6], 0, a, 0.0); u.extra = false; U.append([u, Vector2(Q.x, Q.z), k, a]); u.pos = a; g.live.append(u); u.ord = g.tr.order_at(Q.x, Q.z); g.tr.rethink(u)
		if C == 1:
			for k in 6: var L := U.filter(func(q): return q[2] == k).map(func(q): return q[0]); g.cmd.sel = L; var w: Vector2 = U[k * 4][1]; g.cmd.order(w)
		var why := {}; var n := 0; var slow := 0; var per := {}; var told := 0
		for s in 4800:
			if C == 2: g.cam.position = U[s / 200 % 24][0].pos + Vector3(0, 30, 0)
			g.step(.05); if s % 60 == 0: await frames(1)
			if s < 600 or s % 10: continue
			for q in U:
				var u: Ent = q[0]; if not u.alive or not u.paved(): continue
				var full: float = (u.d.spd if C != 1 else U.filter(func(x): return x[2] == q[2]).map(func(x): return x[0].d.spd).min()) * 1.25; if C == 2 and not g.near_cam(u.pos, 1500): continue
				n += 1; per[u] = per.get(u, [0, 0]); per[u][0] += 1; if u.speed > full * .9: continue
				slow += 1; per[u][1] += 1; var dx: float = u.path[u.pi] - Map.ox - u.pos.x; var dz: float = u.path[u.pi + 1] - Map.oz - u.pos.z; var df := absf(angle_difference(u.yaw, atan2(dx, dz))); var h: int = u.hard[u.pi / 2] if u.pi / 2 < u.hard.size() else -1
				var c: String = "at the goal" if u.pos.distance_to(u.goal) < 60 else "group" if g.cvy.grp(u).get("cap", {}).get(u, INF) < full * .95 else "target" if u.tgt != null else "lane" if h == 2 else "going round something" if u.av < 100 else "sharp bend" if df > .6 else "touching" if u.bump > 0 or u.thru > 0 else "steep or water" if u.speed < 2 else "still speeding up %.1f" % snappedf(u.speed / full, .1)
				why[c] = why.get(c, 0) + 1
				if c.begins_with("still") and told < 12 and randf() < .02: told += 1; print("NOTE %s %.0f of %.0f m/s, turn %.2f, side %.1f m, stuck %.1f, 20 m on: %.1f m higher, wade %.2f" % [u.d.n, u.speed, full, df, Map.nearest_road(u.pos.x + Map.ox, u.pos.z + Map.oz, 300.0).get("d", -1.0), u.stuck, Map.gh(u.pos + u.vel.normalized() * 20) - u.pos.y, g.bri.wade(u)])
		print("SIM on the road %d looks, %d%% below 90%% of full speed: %s" % [n, 100 * slow / maxi(1, n), why]); for u in per: if per[u][1] > per[u][0] * .25: print("SIM   %s slow in %d of %d, near %s, now %.1f m/s, left %.0f m" % [u.d.n, per[u][1], per[u][0], g.cmd.place(u.pos.x + Map.ox, u.pos.z + Map.oz), u.speed, u.pos.distance_to(u.goal)])
		ok("vehicles on roads use their full speed", n > 300 and slow < n * .15, "%d%% of the time slower" % (100 * slow / maxi(1, n)))
func _drive_self() -> void: # W held down, the wheel follows the road
	g.S.role = "fight"; g.start(); await frames(5); g.spawn_sel = at("Aranyaprathet"); var n := 0; var slow := 0; var seen_ := {}
	for ty in ["hmv", "tank"]:
		g.deploy(ty); quiet(); await frames(5); var u: Ent = g.player; g.set_process(false); hold_key(KEY_W, true); await frames(2)
		for k in 5:
			var P: Dictionary = g.points[k * 6 % g.points.size()]; g._origin(P.x, P.z); var r: Dictionary = Map.nearest_road(P.x, P.z, 4000.0); var Q: Dictionary = g.points[(k * 6 + 1) % g.points.size()]; if r.is_empty(): continue
			u.pos = Map.local(r.x, r.z); u.pos.y = Map.stand(u.pos); u.goal = Map.local(Q.x, Q.z); u.routed = false; g.bri.lead(u); u.speed = 0.0
			for s in 900:
				while u.pi < u.path.size() and Vector2(u.path[u.pi] - Map.ox - u.pos.x, u.path[u.pi + 1] - Map.oz - u.pos.z).length() < 12: u.pi += 2
				if u.pi >= u.path.size(): break
				var to := Vector2(u.path[u.pi] - Map.ox - u.pos.x, u.path[u.pi + 1] - Map.oz - u.pos.z); u.yaw = atan2(to.x, to.y); g.cam.position = u.pos + Vector3(0, 4, -8); g.step(.05); if s % 30 == 0: await frames(1)
				if s < 120 or not u.paved(): continue
				n += 1; if u.speed > u.d.spd * 1.25 * .9: continue
				slow += 1; var c := "%s near %s, %.0f of %.0f m/s, %.1f m from the road, bump %.1f, goal %.0f m" % [ty, P.n, u.speed, u.d.spd * 1.25, Map.nearest_road(u.pos.x + Map.ox, u.pos.z + Map.oz, 300.0).get("d", -1.0), u.bump, u.pos.distance_to(u.goal)]; if seen_.size() < 14: seen_[c] = 1
		hold_key(KEY_W, false); g.set_process(true); g.kill(u, null); g.spawn_sel = at("Aranyaprathet"); await frames(3)
	print("SIM at the wheel: %d looks, %d slow: %s" % [n, slow, "\n   ".join(seen_.keys())]); ok("the player's vehicle uses its full speed on roads", n > 1000 and slow < n * .06, "%d of %d" % [slow, n])
func _news_over() -> void: # anti-tank missiles of posts over houses, compared with flying straight. Real places: posts at flags, targets all around them
	var res := {}; var whys := {}
	for old in [false, true]:
		var hit := 0; var wall := 0; var other := 0; var top := 0.0
		for i in 9:
			var P: Dictionary = g.points.filter(func(p): return not p.isl)[i * 3]; g._origin(P.x, P.z); for f in ["us", "cn", "ru"]:
				var e := _place("atgm", f, Vector2(P.x + 60 * g.FACS.find(f), P.z + 40)); var L := []
				for a in 5:
					for d in [500.0, 1200.0, 2400.0]:
						var q: Vector2 = Vector2(P.x, P.z) + Vector2.from_angle(a * TAU / 5 + i) * d; if Map.height(q.x, q.y) < .5 or not Map.in_bounds(Map.local(q.x, q.y)): continue
						var t := _foe("tank", q); if not g.eye(e, t): t.alive = false; t.node.queue_free(); g.ents.erase(t); g.live.erase(t); continue
						t.hp = 1e6; L.append(t)
						for s in range(0, int(d), 100): g.col.tile(Vector2i(floori(lerpf(P.x, q.x, s / d) / g.col.T), floori(lerpf(P.z, q.y, s / d) / g.col.T)))
				var K := []
				for t in L:
					e.rel[0] = 0.0; e.ammo[0] = 1; e.cool[0] = 0.0; var n: int = g.projs.size(); if not g.fire(e, 0, t.center(), t): continue
					var p: Dictionary = g.projs[n]; K.append([p, t]); if old: p.erase("rise"); p.vel = (t.center() - p.pos).normalized() * p.vel.length()
				for s in 500:
					for k in K: if not k[0].gone: k.resize(3); k[2] = k[0].pos; top = maxf(top, k[0].pos.y - Map.gh(k[0].pos))
					for t in L: g.spotted[0][t] = g.match_t + 9
					g.few = false; g.upd_projs(.05)
					if K.all(func(k): return k[0].gone): break
				for k in K:
					if k[1].hp < 1e6: hit += 1
					elif k[2] != null and k[2].distance_to(k[1].pos) > 25:
						wall += 1; var fd: float = k[2].distance_to(e.pos); var td: float = k[2].distance_to(k[1].pos); var wh := "%s of %d m: %s" % ["old" if old else "new", int(k[1].pos.distance_to(e.pos) / 100) * 100, "at launch %d" % (int(fd / 20) * 20) if fd < 160 else "before target %d" % (int(td / 25) * 25) if td < 200 else "between"]; wh += " h%d" % (int((k[2].y - Map.gh(k[2])) / 3) * 3); whys[wh] = whys.get(wh, 0) + 1
					else: other += 1
				for t in L: t.alive = false; g.ents.erase(t); g.live.erase(t); t.node.queue_free()
				g.fort._gone(e); g.projs.clear(); await frames(1)
		res[old] = [hit, wall, other]; print("SIM %s: %d hit, %d stopped by a house or tree on the way, %d missed, highest %.0f m" % ["straight" if old else "over the houses", hit, wall, other, top])
	var ks := whys.keys(); ks.sort(); for k in ks: print("WHY ", k, ": ", whys[k])
	var A: Array = res[false]; var B: Array = res[true]; var all_: float = maxi(1, A[0] + A[1] + A[2]); ok("fewer missiles end in houses", A[1] < B[1] * .5 or B[1] < 3, str(res)); ok("nearly all of them hit", all_ > 60 and A[0] / all_ > .9, "%d of %d" % [A[0], all_])
func _news_out(w: Vector2) -> void: # soldiers who jump out when a missile is coming
	var jav: Dictionary = g.W.kornp; var X = g.sqd; g.cmd.reinf = false
	var shot := func(t: Ent, from: Vector3, wp: Dictionary, sp: float) -> Dictionary: var p: Dictionary = g._proj(wp, null, 1, t.pos + from, -from.normalized() * sp, "missile", 60); p.tgt = t; p.mx = sp; p.spd = sp; p.trail = true; return p
	for hits in [false, true]:
		var v := _mine("apc", w); var far := w + Vector2(0, 6000); v.ord = g.tr.order_at(far.x, far.y); g.pick_goal(v); for i in 6: g.tr.board(_mine("inf", w), v)
		for i in 60: g.step(.05)
		var C: Array = v.cargo.duplicate(); ok("six soldiers ride", C.size() == 6 and v.speed > 3, "%d, %.0f m/s" % [C.size(), v.speed]); var p: Dictionary = shot.call(v, Vector3(3000, 60, 0), jav, 280.0)
		for i in 40: g.step(.05)
		ok("nobody jumps while it is far away", v.cargo.size() == 6); var s := await upto(8, func(): return v.cargo.is_empty()); ok("all out before it hits", s > 0 and v.alive and C.all(func(u): return u.alive and u.in_v == null), "%.1f s, hp %.0f" % [s, v.hp]); if s < 0: return
		if not hits:
			for i in 30: g.step(.05)
			g.cmd.look(v.pos.x + Map.ox, v.pos.z + Map.oz); g.cam.position = v.pos + Vector3(-30, 14, -30); g.cam.look_at(v.pos); await frames(3); await snap("news_out"); p.gone = true; p.life = 0.0; g.projs.erase(p); s = await upto(90, func(): return v.cargo.size() == 6 and not v.ord.has("back"))
			ok("in again when nothing comes any more", s > 0, "%.0f s, %d on board, %s" % [s, v.cargo.size(), v.ord.keys()]); ok("and on to where it was sent", not v.ord.is_empty() and Vector2(v.ord.x, v.ord.z).distance_to(far) < 5 and not v.ord.get("full", false)); for i in 200: g.step(.05)
			ok("it drives", v.speed > 5, "%.0f" % v.speed)
		else:
			g.step(.05); s = await upto(12, func(): return not v.alive or p.gone); if v.alive: g.kill(v, null)
			ok("the soldiers live", C.filter(func(u): return u.alive).size() >= 5, "%d of 6" % C.filter(func(u): return u.alive).size()); for i in 160: g.step(.05)
			var go: Array = C.filter(func(u): return u.alive and Vector2(u.ord.get("x", 0.0), u.ord.get("z", 0.0)).distance_to(far) < 5); ok("they go on by foot", go.size() == C.filter(func(u): return u.alive).size(), str(go.size()))
		for u in C + [v]: if u.alive: g.sand.drop(u)
		ok("nothing is left over", X.outs.is_empty(), str(X.outs.size()))
	# a helicopter: flares first, then parachutes
	var h: Ent = _mine("uh60", w); h.pos.y += 160; h.vel = Vector3(0, 0, 40); var far2 := w + Vector2(0, 14000); h.ord = g.tr.order_at(far2.x, far2.y); g.pick_goal(h); for i in 7: g.tr.board(_mine("inf", w), h)
	h.pos.y = Map.gh(h.pos) + 160; var D: Array = h.cargo.duplicate(); ok("seven on board", D.size() == 7); h.flares = 3; var q: Dictionary = shot.call(h, Vector3(2500, 0, 900), g.W.stinger, 600.0); for i in 24: g.step(.05); if q.gone: break
	ok("with flares left nobody jumps early", h.cargo.size() == 7 or q.tgt == h, str(h.cargo.size())); g.projs.clear(); if h.cargo.size() < 7: print("NOTE they jumped at the last moment")
	else:
		h.pos.y = Map.gh(h.pos) + 160; h.flares = 0; q = shot.call(h, Vector3(2500, 0, 900), g.W.stinger, 600.0); var s2 := await upto(5, func(): return h.cargo.is_empty()); ok("without flares they jump", s2 >= 0 and D.all(func(u): return u.alive and not u.fall.is_empty()), "%.1f s" % s2)
		for i in 50: g.step(.05)
		g.cam.position = D[0].pos + Vector3(35, -4, 35); g.cam.look_at(D[0].pos); await frames(3); await snap("news_jump"); var s3 := await upto(60, func(): return D.all(func(u): return not u.alive or u.fall.is_empty())); ok("and come down alive", s3 > 0 and D.filter(func(u): return u.alive).size() >= 6, "%.0f s, %d of 7" % [s3, D.filter(func(u): return u.alive).size()])
	ok("the log tells it", g.evt.pick("land").any(func(E): return "jumped" in str(E.get("s", "")) or "out" in str(E.get("s", ""))))
func _news_link(w: Vector2) -> void: # the data link from the ground
	var c: Ent = _mine("hmv", w); g.cmd.possess(c); await frames(3); var F: Ent = _mine("tank", w + Vector2(0, 12000)); var far: Ent = _mine("tank", w + Vector2(300, 29000)); var J: Ent = g.make_unit("jet", 0, Map.local(w.x, w.y, 4000) + Vector3(0, 0, 40000), 0.0); J.extra = true; g.ops.lift(J, 4000.0); g.live.append(J); var E := _foe("tank", w + Vector2(500, 11000)); g.spotted[0].erase(E)
	g.cam.position = c.pos + Vector3(0, 6, -10); g.cam.look_at(c.pos + Vector3(0, 60, 9000)); await frames(2); ok("in a Humvee", g.state == "play" and g.player == c and not g.pil.high(c)); g.hud.queue_redraw(); await frames(3); var n0: int = g.pil.shown; g.spotted[0][E] = g.match_t + 99; g.hud.queue_redraw(); await frames(2)
	ok("a tank 12 km away and a jet 40 km away have a sign", n0 == 2, str(n0)); ok("an enemy only when somebody sees him", g.pil.shown == 3, str(g.pil.shown)); await snap("news_link")
	g.still = true; g.cmd.unpossess(); g.cmd.sel = [c]; g.cmd.follow(); g.pil.shown = 0; await frames(6); g.cmd.queue_redraw(); await frames(3); ok("behind a unit of the commander the same", g.state == "cmd" and g.cmd.fol == c and g.pil.shown == 3, str(g.pil.shown)); await snap("news_link_follow"); g.cmd.unfollow(); g.still = false
func _mine(ty: String, w: Vector2) -> Ent: var u: Ent = g.make_unit(ty, 0, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0, false, 1, "us"); u.extra = false; g.live.append(u); return u
func news() -> void: # what the owner asked for on 2026-12-27 (version 0.29.0). Cases 0 to 9 can run at the same time
	var C := _case(); var w := await _range_()
	if C in [-1, 0]: await _news_log(w)
	if C in [-1, 1]: await _news_load(w)
	if C in [-1, 2]: await _news_click(w)
	if C in [-1, 3]: await _news_endless()
	if C in [-1, 4]: await _news_glide(w)
	if C in [-1, 5]: await _news_gun(w)
	if C in [-1, 6]: await _news_aew()
	if C in [-1, 7]: await _news_over()
	if C in [-1, 8]: await _news_out(w)
	if C in [-1, 9]: await _news_link(w)
func _news_log(w: Vector2) -> void: # log.gd and its window
	var X = g.evt; var V = g.hud.evts; X.clear(); var sam := _place("mgp", "us", w); sam.hp = 200.0; var L := []; for k in 4: L.append(_cruise(.02 * k, 9500.0 + 150 * k, sam.pos))
	for n in 30: g.step(.05)
	var S: Array = X.pick("shot"); ok("nothing about missiles nobody sees" if not g.alm.seen(L[0]) else "a salvo is one entry", S.size() == (0 if not g.alm.seen(L[0]) else 1), str(S.size())); for p in L: p.seen = g.match_t + 1e6; p.since = g.match_t
	for n in 12: g.step(.05)
	S = X.pick("shot"); var E: Dictionary = S[0]; print(X.words(E)); ok("one line for the salvo", S.size() == 1 and E.c == 4 and E.tm == 1 and E.fly == 4, str(E)); ok("the launcher is not betrayed", "unseen launcher" in E.from and "flying north" in E.from, E.from); ok("what it is aimed at", sam.d.n in E.to, E.to)
	g.shoot_down(L[3], sam); for n in 900:
		g.step(.05); if X.open.is_empty(): break
	print(X.words(E)); ok("shot down and hits are counted", E.stop.values() == [1] and E.hit + E.miss == 3 and E.hit > 0 and E.fly == 0, str(E)); ok("and what was lost", not sam.alive and E.lost.size() == 1, str(E.lost)); var O: Array = X.pick("own"); print(X.words(O[0])); ok("the loss has its own line with the weapon", O.size() == 1 and O[0].w == g.W.kalibr.n and O[0].by == "", str(O))
	# losses of the enemy: only what Blue knows
	var a := _foe("tank", w + Vector2(0, 900)); var b := _foe("tank", w + Vector2(60, 900)); var c := _foe("hmv", w + Vector2(90, 900)); var me := post("tank", 0, Vector3.ZERO); for u in [a, b]: g.spotted[0][u] = g.match_t + 100
	g.kill(a, me); g.kill(b, me); g.kill(c, null); var F: Array = X.pick("foe"); print(X.words(F[0])); ok("two of a kind are one line, the unseen one is missing", F.size() == 1 and F[0].c == 2 and F[0].by == me.d.n, str(F))
	var d := _foe("tank", w + Vector2(0, 2500)); g.kill(me, d); O = X.pick("own"); print(X.words(O[0])); ok("an enemy nobody saw keeps his name", O[0].by == "an unseen enemy" and not O[0].has("fx"), str(O[0]))
	# our own missiles, flags
	var t := _cruise(PI, 9000.0, Vector3(0, 0, 900), g.W.toma, 0); for n in 14: g.step(.05)
	S = X.pick("shot"); print(X.words(S[0])); ok("our own are there too", S.size() == 2 and S[0].tm == 0 and S[0].n == g.W.toma.n and t.has("ev"))
	var P: Dictionary = g.points.filter(func(p): return p.owner == 1)[0]; g.evt.note("land", "Blue captured " + P.n, Vector2(P.x, P.z)); ok("flags", X.pick("land")[0].s.ends_with(P.n))
	g.set_process(true); g.still = true; await tap(KEY_F4); await frames(20); ok("F4 opens it", V.box.visible and V.L.size() == X.list.size()); ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(V.box.get_rect()), str(V.box.get_rect()))
	V.show_(E); await frames(20); await snap("news_log"); V.tabs[2].pressed.emit(); await frames(30); ok("only our losses", V.L.size() == 2 and V.L.all(func(q): return q.k == "own"), str(V.L.size())); V.show_(V.L[0]); V.jump(); await frames(3); ok("go there", not V.box.visible and Vector2(g.cmd.x, g.cmd.z).distance_to(w) < 500, "%.0f m" % Vector2(g.cmd.x, g.cmd.z).distance_to(w))
	await tap(KEY_F4); await tap(KEY_ESCAPE); ok("Esc closes it", not V.box.visible and not get_tree().paused); await tap(KEY_F2); await tap(KEY_F4); ok("one window at a time", V.box.visible and not g.hud.plan.box.visible); V.close(); g.still = false
	var n0: int = X.list.size(); var fn := "test%d" % OS.get_process_id(); g.save.write(fn); X.clear(); ok("saved with the match", g.save.load_game(fn) and X.list.size() == n0 and X.words(X.list[0])[0] != "", "%d of %d" % [X.list.size(), n0]); DirAccess.remove_absolute(g.save.path(fn)); for i in 900: X.note("work", str(i))
	ok("it does not grow for ever", X.list.size() == X.MOST)
func _news_load(w: Vector2) -> void: # defences load as soon as it is quiet
	var D := {}; var i := 0; for ty in ["ciws", "pd", "sam", "mgp", "atgun"]: D[ty] = _place(ty, "us", w + Vector2(-90 + i * 45, 0)); i += 1
	for n in 10: g.step(.05); for e in D.values(): g.shd.state(e)
	D.ciws.sh.guns[0].left = 1.0; D.pd.ammo[0] = 1 if not D.pd.w.is_empty() else 0; D.sam.ammo[0] = 1; D.mgp.ammo[0] = 40; for e in [D.pd, D.sam]: if g.shd.table(e).has("msl"): e.da = 1
	var a: Array = [D.sam.ammo[0], D.mgp.ammo[0], D.ciws.sh.guns[0].left]; for n in 70: g.step(.05)
	ok("not in the first seconds", D.sam.ammo[0] == a[0] and D.mgp.ammo[0] == a[1], str([D.sam.ammo[0], D.mgp.ammo[0]])); for n in 100: g.step(.05)
	ok("then a gun post fills up", D.mgp.ammo[0] > a[1] and D.ciws.sh.guns[0].left > a[2], "%d rounds, %.1f s" % [D.mgp.ammo[0], D.ciws.sh.guns[0].left]); ok("nothing is blocked meanwhile", D.sam.rel[0] <= 0 and D.mgp.rel[0] <= 0)
	var s := 0; while s < 200 and not (D.values().all(g.cnd.full) and D.ciws.sh.guns[0].left >= g.shd.gun(D.ciws.sh.guns[0].k).secs): s += 1; for n in 20: g.step(.05)
	ok("everything is full again", D.values().all(g.cnd.full) and D.ciws.sh.guns[0].left >= g.shd.gun(D.ciws.sh.guns[0].k).secs, "%d s: %s" % [s, D.values().map(func(e): return g.cnd.of(e).s)])
	var t := _foe("tank", w + Vector2(0, 700)); t.hp = 1e9; D.mgp.ammo[0] = 40; var low := 40; g.projs.clear(); for n in 240: g.spotted[0][t] = g.match_t + 9; g.step(.05); t.vel = Vector3.ZERO; if D.mgp.rel[0] <= 0: low = mini(low, D.mgp.ammo[0])
	ok("while it has a target it shoots instead", low < 40 or D.mgp.rel[0] > 0, "%d rounds" % low)
func _news_click(w: Vector2) -> void: # a click on our own defences
	var I = g.hud.intel; var C = g.cmd; g.still = true; g.set_process(true); C.look(w.x, w.y); C.d = 260; C.pitch = -.7; var e := _place("sam", "us", w); var u := post("tank", 0, Vector3(70, 0, 0)); u.extra = false; g.live.append(u); await frames(6)
	var left := func(p: Vector2) -> void:
		for down in [true, false]: var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.pressed = down; m.position = p; C._gui_input(m)
	C.mouse_at = g.hud.proj(e.center()); await frames(4); ok("the hint says it", C.bld == e and "Left click: details of " + e.d.n in C.hint(), C.hint()); C.sel = [u]; left.call(g.hud.proj(e.center())); await frames(8); print(I.rows.text)
	ok("a click shows it", I.box.visible and I.e == e and I.name_l.text == e.d.n and "Weapons:" in I.rows.text and "4 of 4 missiles" in I.rows.text, I.rows.text.replace("\n", " | ")); ok("the selection stays", C.sel == [u]); await snap("news_click"); C.mouse_at = Vector2.INF
	left.call(g.hud.proj(u.center())); await frames(2); ok("a unit is still selected first", C.sel == [u]); left.call(g.hud.proj(Map.local(w.x - 60, w.y + 40, Map.height(w.x - 60, w.y + 40)))); await frames(2); ok("a click on the ground closes it", not I.box.visible and C.sel.is_empty())
	C.set_big(true); C.vc = w; C.vspan = 6000.0; for down in [true, false]: var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.pressed = down; m.position = C.tmap.size / 2; C._map_input(m)
	ok("on the map too", I.box.visible and I.e == e); I.close(); C.vspan = 200000.0; for down in [true, false]: var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.pressed = down; m.position = C.tmap.size / 2; C._map_input(m)
	ok("far out it means the place", not I.box.visible); C.set_big(false); var bad := []
	for f in g.FACS: for ty in Map.meta.FORT: var q := _place(ty, f, w + Vector2(300, 300)); if not I.open(q) or I.rows.text == "" or I.role(q) == "": bad.append(f + "/" + ty)
	ok("every defence", bad.is_empty(), str(bad)); for S in g.sites[0]: for q in S.structs: if q.alive and not I.open(q): bad.append(q.type)
	ok("every building", bad.is_empty(), str(bad)); ok("Red's own are still hidden", not I.open(g.fort.put("sam", 1, w.x + 900, w.y, 0.0, "ru", g.sites[1][0]))); I.close(); g.still = false
func _news_endless() -> void: # endless matches, and bridges that belong to the nearest flag
	g.S.pts = 0; g.S.prog = true; g.start(); await frames(4); quiet(); g.cmd.set_auto(0); g.set_process(false); var X = g.bri; for i in 40: X.update(.05)
	var a := _foe("tank", Vector2(g.points[0].x, g.points[0].z)); g.kill(a, null); g.bleed = 1e9; g.step(.05); ok("no points", g.tickets == [0, 0] and g.state != "end", str(g.tickets))
	var P: Dictionary = {}; for q in X.posts: var f: Dictionary = X.flag(q); if not f.is_empty(): P = q; break
	var F: Dictionary = X.flag(P); for o in [0, 1, 0]: F.owner = o; F.prog = 1.0 if o == 0 else -1.0; X.recount(); for i in 12: X.update(.05)
	ok("the bridge follows its flag", P.owner == 0, "%s, %s" % [P.n, F.n]); F.owner = 1; X.recount(); for i in 12: X.update(.05)
	ok("to the enemy too", P.owner == 1); F.owner = -1; X.recount(); for i in 12: X.update(.05)
	ok("nothing changes while they fight over it", P.owner == 1); F.owner = 0; X.recount(); for i in 12: X.update(.05)
	ok("ours again, and in the log", P.owner == 0 and g.evt.pick("land").any(func(E): return P.n in E.s and "Blue" in E.s)); var n := 0; var near := 0; for q in X.posts: var f: Dictionary = X.flag(q); if not f.is_empty(): near += 1; if f.owner >= 0 and q.owner != f.owner: n += 1
	ok("no bridge near a flag belongs to somebody else", n == 0 and near > 5, "%d of %d bridges are near a flag" % [near, X.posts.size()])
	g.set_process(true); g.still = true; await frames(6); await snap("news_endless"); g.still = false; g.set_process(false); for p in g.points: p.owner = 0; p.prog = 1.0
	for i in 60: g.step(.05)
	ok("a side with bases goes on", g.state != "end"); for s in g.sites[1]: for e in s.structs: if e.alive and not e.aux: g.kill(e, null)
	for i in 60: g.step(.05)
	ok("no flag and no base: over", g.state == "end"); await frames(6); g.set_process(true); await frames(6); await snap("news_end"); g.hud.evts.open(); await frames(3); ok("the log opens at the end too", g.hud.evts.box.visible); g.hud.evts.close()
	g.hud.to_menu(); await frames(3); g.S.mode = "city"; g.S.hold = 0; g.hud._mode_rows(); await snap("news_menu"); g.hud.menu.hide(); g.start(); await frames(5); g.match_t = 9000.0; var c0: float = g.city.grown(); for i in 20: g.step(.05)
	ok("City defence without an end", g.city.on() and g.state != "end" and g.city.left() == INF and c0 > .5 and c0 <= 1, str(c0)); await frames(5); await snap("news_city"); g.S.mode = "capture"; g.S.hold = 60; g.S.pts = 2000
func _news_glide(w: Vector2) -> void: # glide bombs: wings, reach, hits; rounds that burst
	for q in [["us", "gbu62"], ["cn", "ls6w"], ["ru", "umpk"]]:
		var W: Dictionary = g.W[q[1]]; var node: Node3D = g._pnode(q[1]); var A: Array = node.get_meta("wings", []); ok(q[1] + " has two wings", A.size() == 2 and absf(A[0][0].rotation.y) > 1.3); node.queue_free()
		for ty in ["jet", "bomber"]:
			var e := _foe("tank", w); e.hp = 1e9; e.speed = 0.0; var far: float = W.rng * .85; var u: Ent = g.make_unit(ty, 0, Vector3(0, 0, -far), 0.0, false, 1, q[0], "glide"); u.extra = true; g.ops.lift(u, 9000.0); u.fwd = Vector3(0, 0, 1); u.vel = u.fwd * u.speed; g.live.append(u); g.sync(u, 0); g.live.assign(g.live.filter(func(v): return not v.unit or v == u or v == e))
			var i := range(u.w.size()).filter(func(k): return u.w[k].key == q[1]); if i.is_empty(): ok("%s %s carries it" % q, false); continue
			g.spotted[0][e] = 1e9; ok("%s %s drops it" % [q[0], ty], g.fire(u, i[0], e.center(), e), "%d on board" % u.w[i[0]].mag); var p: Dictionary = g.projs[-1]; var s := 0.0; var fold := []; var hit := Vector3.INF; var pic: bool = ty == "jet"
			while s < 400 and not p.gone and not p.dead:
				var last: Vector3 = p.pos; g.spotted[0][e] = 1e9; e.vel = Vector3.ZERO; e.pos = Map.local(w.x, w.y, Map.height(w.x, w.y)); g.step(.05); g._proj_fx(p, .05); s += .05; hit = last if not p.gone else hit
				if p.node.has_meta("wings") and (absf(s - .3) < .03 or absf(s - 1.8) < .03): fold.append(absf(p.node.get_meta("wings")[0][0].rotation.y))
				if pic and (absf(s - .3) < .03 or absf(s - 1.8) < .03): g.cam.position = p.pos + Vector3(4.5, 3.2, 3.5); g.cam.look_at(p.pos); g.hud.hide(); g.cmd.hide(); await frames(3); await snap("news_%s_%s" % [q[1], "closed" if s < 1 else "open"])
			var off := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z).length(); ok("%s from a %s at %.0f km" % [q[1], ty, far / 1000], off < 5 + e.r, "%.1f m off after %.0f s" % [off, s]); ok("folded first, then open", fold.size() == 2 and fold[0] > 1.3 and fold[1] < .05, str(fold)); u.alive = false; e.alive = false; g.live.erase(u); g.live.erase(e); u.node.queue_free(); e.node.queue_free(); g.ents.erase(u); g.ents.erase(e); g.projs.clear()
	# the AI uses them by itself
	var t := _foe("spg", w); t.hp = 1e9; var j: Ent = g.make_unit("jet", 0, Vector3(0, 0, -60000), 0.0, false, 1, "us", "glide"); j.extra = true; g.ops.lift(j, 7000.0); j.fwd = Vector3(0, 0, 1); j.vel = j.fwd * j.speed; g.live.append(j); j.ord = g.tr.order_at(w.x, w.y, t); var at := 0.0
	for n in 9000: g.spotted[0][t] = 1e9; g.step(.05); if n % 200 == 0: await frames(1)
	else: if g.projs.any(func(p): return p.w.key == "gbu62"): at = j.pos.distance_to(t.pos); break
	ok("an AI fighter drops them from far away", at > 25000, "%.0f km" % (at / 1000)); g.projs.clear(); g.hud.show(); g.cmd.show()
	print("GUNS ", ["m2", "m61a", "gau22", "gau8", "gsh30", "m230"].map(func(k): return "%s: %d a round, bursts %s m" % [g.W[k].n, g.W[k].dmg, g.W[k].splash] if g.W.has(k) else k))
	var b: Vector3 = Vector3(0, Map.gh(Vector3.ZERO), 0); g.cam.position = b + Vector3(14, 6, 14); g.cam.look_at(b); for i in 6: g.impact({w = g.W.gau8, pos = b + Vector3(i * 2 - 5, .3, 0), vel = Vector3.DOWN * 900, owner = null, team = 0, tgt = null, tpt = Vector3.INF, city = null, dead = false}, null, "ground")
	g.hud.hide(); g.cmd.hide(); await frames(3); await snap("news_burst"); g.hud.show(); g.cmd.show()
func _news_gun(w: Vector2) -> void: # anti-tank guns
	ok("research and place", g.tech.WORKS.atn1 == "atgun" and g.fort.cap(g.sites[0][0], "atgun") == 4 and g.fort.cap(g.fort.post(0, g.points[0]), "atgun") == 2, "%d, %d" % [g.fort.cap(g.sites[0][0], "atgun"), g.fort.cap(g.fort.post(0, g.points[0]), "atgun")])
	for f in g.FACS: for q in [["tank", 1500, 1], ["tank", 2100, 1], ["tank", 1500, 0], ["apc", 1800, 1], ["inf", 600, 1]]:
		var e := _place("atgun", f, w); var to := Vector2(0, q[1]); for a in 72: # in a direction without a bump that hides the target
			var free := true; var v := Vector2.from_angle(a * TAU / 72); var h0: float = Map.height(w.x, w.y) + 1.4; var h1: float = Map.height(w.x + v.x * q[1], w.y + v.y * q[1]) + 1.5
			for s in range(50, int(q[1]), 25): if Map.height(w.x + v.x * s, w.y + v.y * s) > lerpf(h0, h1, s / float(q[1])) - .4: free = false; break
			if free: to = v * q[1]; break
		var t := _foe(q[0], w + to, q[2]); g.live.assign(g.live.filter(func(v): return not v.unit or v == t)); var s := 0.0; var n := 0; var last := Vector3.ZERO; while s < 90 and t.alive: g.spotted[0][t] = g.match_t + 9; g.step(.05); s += .05; t.pos = Map.local(w.x + to.x, w.y + to.y, t.pos.y); t.vel = Vector3.ZERO; if not g.projs.is_empty(): n += 1; last = g.projs[-1].pos - t.center()
		var hurt: float = 100 * (1 - maxf(t.hp, 0) / t.d.hp); ok("%s gun against %s%s at %d m" % [f, "an old " if q[2] == 0 else "", q[0], q[1]], hurt > (60 if q[0] != "inf" and q[1] < 2000 else 20 if q[0] != "inf" else -1), "%d%% in %.0f s, shells in the air %d steps, the last ended %s from it, los %s, eye %s" % [hurt, s, n, last, e.los, g.eye(e, t)])
		if q[1] == 1500 and q[2] == 1: g.cam.position = e.pos + Vector3(6, 3, 8); g.cam.look_at(e.pos + Vector3(0, 1, 0)); g.hud.hide(); g.cmd.hide(); await frames(3); await snap("news_atgun_" + f); g.hud.show(); g.cmd.show()
		g._origin(w.x, w.y); g.fort._gone(e); t.alive = false; g.live.erase(t); g.ents.erase(t); t.node.queue_free(); g.projs.clear(); await frames(1)
	var F = g.fort; var P: Dictionary = g.points.filter(func(p): return p.owner == 0)[0]; g.sup[0] = 1000.0; var s: Vector2 = F.spot(0, "atgun", F.post(0, P)); ok("at a flag", s != Vector2.INF and F.start(0, "atgun", s.x, s.y)); for i in 100: F.update(1.0)
	ok("it is built", F.built(F.post(0, P)).any(func(e): return e.type == "atgun")); var got := 0; F.auto[1] = true; g.sup[1] = 1e5; for id in g.tech.WORKS: for f in g.FACS: g.tech.done[1][f + ":" + id] = true
	for i in 1500: F.fund[1] = 200.0; F.update(1.0)
	for S in F.places(1): for e in S.structs: if e.type == "atgun": got += 1
	ok("Red builds some", got > 0, str(got))
func _news_aew() -> void: # the small radar plane: from a carrier and back, what it finds; research
	ok("in the research window", g.tech.TREE.has("aew2") and g.hud.tb.keys().any(func(k): return str(k).ends_with("aew2")), str(g.tech.title(0, "us:aew2"))); g.hud.toggle_tech(); await frames(8); ok("research fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()), str(g.hud.tech_box.get_rect())); await snap("news_research"); g.hud.toggle_tech(); g.cmd.reinf = false
	var c: Array = Map.meta.SEA.filter(func(q): return g.ops.deep(Map.local(q[0], q[1])))[0]; g._origin(c[0], c[1]); g.set_process(false)
	for f in g.FACS:
		var v: Ent = g.make_unit("cv", 0, Vector3.ZERO, 0.0, false, 1, f); v.extra = true; v.ord = g.tr.order_at(c[0], c[1]); g.live.append(v); g.step(.05); var u := hangar("aew", v, f); if u == null: ok("room on the deck " + f, false); continue
		ok("%s starts from the carrier" % u.d.n, u.op.get("b") == v); g.sync(u, 0); g.sync(v, 0); g.hud.hide(); g.cmd.hide(); g.cam.position = u.pos + Vector3(26, 11, 30); g.cam.look_at(u.pos); g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000); await frames(4); await snap("news_aew_" + f); var s := 0.0; var low := 1e9
		while s < 260 and u.alive and u.gnd: g.step(.05); s += .05; if int(s * 20) % 40 == 0: await frames(1)
		while s < 400 and u.alive: g.step(.05); s += .05; low = minf(low, u.pos.y); if int(s * 20) % 40 == 0: await frames(1)
		ok("it takes off and climbs", u.alive and not u.gnd and u.pos.y > 1500 and low > 8, "%.0f m after %.0f s, lowest %.0f m" % [u.pos.y, s, low]); g.ops.home(u); while s < 1500 and u.alive and not u.gnd: g.step(.05); s += .05; if int(s * 20) % 60 == 0: await frames(1)
		ok("and lands on it again", u.alive and u.gnd and u.op.get("b") == v, "%.0f s, %s" % [s, u.op.get("st", "")]); g.kill(u, null); g.kill(v, null); g.wr.clear(); g.step(.05)
	var A: Ent = g.make_unit("awacs", 0, Vector3(0, 9000, 0), 0.0, false, 1, "us"); A.extra = true; g.ops.lift(A, 9000.0); g.live.append(A); var B: Ent = g.make_unit("aew", 0, Vector3(0, 6000, 0), 0.0, false, 1, "us"); print("RADAR ", [A.d.n, A.d.radar, B.d.n, B.d.radar]); B.alive = false; g.ents.erase(B); B.node.queue_free()
	var j: Ent = g.make_unit("lfgt", 1, Vector3(0, 0, -170000), 0.0, false, 1, "ru"); j.extra = true; g.ops.lift(j, 8000.0); j.stealth = 1.0; g.live.append(j); var sh: Ent = g.make_unit("ship", 1, Vector3(20000, 0, 3000), 0.0, false, 1, "ru"); sh.extra = true; g.live.append(sh); spot_(200)
	ok("an E-3 sees a fighter at 170 km", g.spotted[0].get(j, 0.0) >= g.match_t); ok("and ships", g.spotted[0].get(sh, 0.0) >= g.match_t)
func shapes() -> void: # item 9 of 2026-12-26: units are squares, missiles triangles
	var w: Vector2 = await _range_(); var C = g.cmd; var L := []; var i := 0; g.still = true
	for ty in ["tank", "jet", "heli", "ship", "inf", "aa"]: for t in 2: var u: Ent = g.make_unit(ty, t, Map.local(w.x - 5000 + i * 2000, w.y - 1500 + t * 3000, Map.height(w.x, w.y) + (900 if ty in ["jet", "heli"] else 0)), 0.0); u.extra = true; u.w = []; g.live.append(u); g.spotted[0][u] = g.match_t + 1e6; L.append(u); i += t
	for k in 3: var p := _cruise(.0, 6000.0 + k * 500, Vector3(1500 * k - 1500, 0, -4000)); p.seen = g.match_t + 1e6; p.since = 0.0
	var own := _cruise(PI, 6000.0, Vector3(3500, 0, 4000), g.W.toma, 0); own.pos.y += 200; _place("sam", "us", w + Vector2(-2500, 300)); var F: Dictionary = g.points.filter(func(p): return p.owner == 1)[0]; var S: Dictionary = g.fort.post(1, F); g.fort.posts[1][F.n] = S; var d: Ent = g.fort.put("sam", 1, w.x + 2500, w.y + 300, 0.0, "ru", S); g.fog.find(d)
	g.set_process(true); C.set_big(true); C.vc = w; C.vspan = 24000.0; await frames(40); await RenderingServer.frame_post_draw; var im: Image = get_viewport().get_texture().get_image(); var kq: float = im.get_width() / g.hud.size.x; await snap("shapes_map"); var bad := []
	for u in L: # the corners of the mark have its colour
		var c: Vector2 = C.tmap.position + (Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) - C.vc) * C.tmap.size.x / C.vspan + C.tmap.size / 2; var col: Color = g.TEAMCSS[u.team].lightened(.25)
		for v in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var q: Color = im.get_pixelv(Vector2i((c + v * (2.2 if u.cls == "air" else 1.8)) * kq)); if absf(q.r - col.r) + absf(q.g - col.g) + absf(q.b - col.b) > .25: bad.append([u.type, u.team, v, q])
	ok("every unit is a square on the map", bad.is_empty(), str(bad.slice(0, 5))); C.set_big(false); C.look(w.x, w.y + 3000); C.yaw = PI; C.d = 1500; C.pitch = -.35; await frames(60); await snap("shapes_3d"); g.projs.clear(); g.still = false
	g.S.prog = false; g.S.role = "fight"; g.start(); await frames(4); quiet(); var u: Ent = await airborne("jet", 2500); g.set_process(false); var E := []; for k in 3: var e: Ent = g.make_unit("jet", k % 2, u.pos + u.fwd * (19000 + k * 3000) + Vector3(k * 2500 - 2500, 300, 0), 0.0); e.extra = true; E.append(e); g.spotted[0][e] = g.match_t + 900
	for k in 2: var e := post("tank", 1 - k, u.pos + u.fwd * 16000 + Vector3(-3000 + k * 6000, 0, 0)); e.w = []; g.spotted[0][e] = g.match_t + 900
	g.live = g.ents.filter(func(q): return q.alive); var near: Ent = g.make_unit("jet", 1, u.pos + u.fwd * 6000 + Vector3(-900, 200, 0), PI); g.spotted[0][near] = g.match_t + 900; g.live.append(near); var p: Dictionary = g._proj(g.W.r77 if g.W.has("r77") else g.W.values().filter(func(x): return x.k == "missile" and x.lock == "air")[0], near, 1, u.pos + u.fwd * 3000 + Vector3(500, 150, 0), -u.fwd * 700, "missile", 200); p.tgt = u; g.cam_yaw = u.yaw; g.cam_pitch = -.06; g.update_camera(0); g.hud.queue_redraw(); await frames(3); await snap("shapes_jet"); ok("the missile warning is still there", g.projs.has(p) and g.hud.msg_s != null)

# ---------------- weapons and the fight on the ground, asked for after 0.22.0 ----------------
func weapons() -> void: # Cases can run at the same time: 0 soldiers in an escorting carrier, 1 guided weapons hit the place, 2 planes and soldiers, 3 helicopters against aircraft, 4 anti-tank missile on carriers, 5 cruise missiles from the ground, 6 fire correction, 7 guided shells, 8 saved games, 9 the player's own hands
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(1); g.set_process(false); Engine.max_fps = 0; var w := _flat()
	var L := [_w_ride, _w_exact, _w_planes, _w_heli, _w_atgm, _w_cruise, _w_spot, _w_shells, _w_saved, _w_player]
	for k in L.size(): if C in [-1, k]: g._origin(w.x, w.y); print("--- case %d" % k); await L[k].call(w)
	g.set_process(true)
func _w_clear() -> void:
	for e in g.live.duplicate(): if e.unit: e.alive = false; if is_instance_valid(e.node): e.node.queue_free()
	for p in g.projs: p.dead = true
	g.step(.05)
func _w_arm(u: Ent, L: Array) -> void: # other weapons, loaded
	u.w = L; u.cool.clear(); u.rel.clear(); u.ammo.clear(); for w in L: u.cool.append(0.0); u.rel.append(0.0); u.ammo.append(int(w.mag))
func _w_ride(w: Vector2) -> void: # an APC behind a tank, along a road and at rest
	for ty in ["apc", "hmv"]:
		_w_clear(); var t := _new("tank", 0, 0); var v := _new(ty, 0, -40); for i in 4: var s := _new("inf", 5, -45); g.tr.board(s, v)
		var full: int = v.cargo.size(); g.cmd.sel = [v]; g.cmd._escort(t); t.ord = g.tr.order_at(w.x, w.y + 1500); t.ord.stay = true; g.pick_goal(t); var least := 9; var far := 0.0
		for i in 150: await sim(1); least = mini(least, v.cargo.size()); far = maxf(far, _far(v, t))
		ok("soldiers stay in while the %s escorts a tank" % ty, full == 4 and least == full and v.ord.get("esc") == t and t.pos.z > 300, "%d of %d on board, the tank drove %.0f m, at most %.0f m between them" % [least, full, t.pos.z, far])
		var e := _new("tank", v.pos.x + 100, v.pos.z + 900, -1.0, 1); e.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz); e.ord.keep = true; e.goal = e.pos; e.hp = 1e6; g.spotted[0][e] = g.match_t + 60; t.alive = true; var out := -1.0
		t.hp = 1e6; v.hp = 1e6; for i in 60:
			await sim(.5); if v.cargo.is_empty() and out < 0: out = i * .5
		ok("they get out for a fight, the %s goes on escorting" % ty, out >= 0 and v.ord.get("esc") == t, "after %.0f s" % out)
func _w_aim(from: Vector2, d: float) -> Vector2: # dry land d metres away, in our own country
	for i in 200:
		var q := from + Vector2.from_angle(i * 2.4) * d * (1.0 - .002 * i); var l := Map.local(q.x, q.y)
		for k in 4: g.col.tile(Vector2i(floori((q.x + (k & 1) * 80 - 40) / g.col.T), floori((q.y + (k >> 1) * 80 - 40) / g.col.T)))
		if g.col.room(l, 40) and Map.in_bounds(l) and Map.height(q.x, q.y) > 2 and Map.river(q.x, q.y) == Map.NONE and g.nav.isle(q.x, q.y) == "" and not g.live.any(func(e): return e.team == 1 and e.pos.distance_to(l) < 30000): return q
	return Vector2.INF
func _w_land(L: Array, secs := 1300.0) -> Array: # waits until all of these projectiles are down: where they came down, world metres
	var t := 0.0; var n := 0
	while t < secs and L.any(func(p): return not p.gone): # cruise missiles need a quarter of an hour: larger steps while all that are left are far from their place
		var h := .1 if L.all(func(p): return p.gone or g.alm.kind(p.w) == "cruise" and p.tpt != Vector3.INF and p.pos.distance_to(p.tpt) > 6000) else .05; g.step(h); t += h; n += 1; if n % 40 == 0: await frames(1)
	return L.map(func(p): return Vector2(p.pos.x + Map.ox, p.pos.z + Map.oz))
func _w_exact(w: Vector2) -> void: # everything that is guided to a place lands within 5 m of it
	var worst := 0.0; var all := []; var bad := []; var fly := []; _w_clear()
	for S in g.sites[1]: for e in S.structs: e.out = true # nobody shoots them down
	for k in g.W:
		var W: Dictionary = g.W[k]; if not g.art.exact(W): continue
		for part in [.2, .5, .95]:
			var q := _w_aim(w, minf(W.rng, 250000) * part); if q == Vector2.INF: continue
			var u := _new("crz" if W.crz else "mlrs", 0, 0); _w_arm(u, [W]); u.ord = g.tr.order_at(w.x, w.y); u.ord.keep = true; var p := Map.local(q.x, q.y); p.y = Map.ghw(p); var n0: int = g.projs.size(); var S := []
			for i in 200:
				g.aim_at(u, p); if g.fire(u, 0, p, null): S = [g.projs[-1]]; break
				if W.crz: g.crz.step(u, .05)
				else: g.art.raise(u, .05); if W.ballistic: u.up_t = 5.0
			u.alive = false; u.node.queue_free(); if S.is_empty(): bad.append(k + " never fired"); continue
			fly.append([S[0], q, k])
	var down: Array = await _w_land(fly.map(func(f): return f[0]))
	for i in fly.size(): var m: float = down[i].distance_to(fly[i][1]); worst = maxf(worst, m); all.append(m); if m > 5: bad.append("%s %.0f km %.1f m" % [fly[i][2], fly[i][1].distance_to(w) / 1000, m])
	all.sort(); ok("guided weapons fly to the place they are sent to", bad.is_empty() and all.size() > 20, "%d shots, median %.1f m, worst %.1f m %s" % [all.size(), all[all.size() / 2], worst, bad])
	var A := []; for n in 3: # what the commander orders, and the cruise salvo
		_w_clear(); var q := _w_aim(w + Vector2(n * 900, 0), 22000); var u := _new("mlrs", 0, 0); g.cmd.sel = [u]; var got := []; g.mis.artillery(q, null, [u])
		for i in 900: g.step(.05); for p in g.projs: if g.mis.jobs.has(u) and p.owner == u and not got.has(p): got.append(p)
		for a in await _w_land(got): A.append(a.distance_to(q))
		var p := Map.local(q.x, q.y); p.y = Map.ghw(p); var n0: int = g.projs.size(); g.salvo(0, p, null); for a in await _w_land(g.projs.slice(n0).filter(func(o): return not o.w.crz)): A.append(a.distance_to(q))
	A.sort(); ok("fire orders with GMLRS and the cruise salvo land within 5 m", A.size() >= 18 and A[-1] <= 5.0, "%d missiles, median %.1f m, worst %.1f m" % [A.size(), A[A.size() / 2] if not A.is_empty() else -1.0, A[-1] if not A.is_empty() else -1.0])
	_w_clear(); var u := _new("mlrs", 0, 0); var e := _new("tank", 0, 25000, -1.0, 1); e.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz); e.ord.keep = true; e.goal = e.pos; e.hp = 1e7; var hp0 := e.hp; u.ord = g.tr.order_at(w.x, w.y); u.ord.keep = true; u.goal = u.pos; var got := []
	for i in 2400:
		g.spotted[0][e] = g.match_t + 9; g.step(.05); for p in g.projs: if p.owner == u and not got.has(p): got.append(p)
		if i % 40 == 0: await frames(1)
		if got.size() >= 4: break
	var to := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); A = []; await _w_land(got); for p in got: A.append(sqrt(g.seg_d2(p.pos - p.vel * .05, p.pos, e.center()))) # one step is 40 m long
	ok("the AI aims guided rockets as well as that", A.size() >= 4 and A.max() <= 5.0 + e.r, "%s m from a tank that stands, damage %.0f" % [A.map(func(m): return snappedf(m, .1)), hp0 - e.hp])
func _w_planes(w: Vector2) -> void: # guns and rockets for soldiers, missiles for vehicles and buildings
	var S = g.sqd; _w_clear(); var man := _new("inf", 0, 3000, -1.0, 1); var car := _new("hmv", 60, 3000, -1.0, 1); var n := 0; var wrong := []; var right := 0
	for f in g.FACS: for gen in 2: for ty in ["heli", "jet", "cas", "lfgt", "hfgt"]:
		if not g.FAC[f]["def" if gen else "odef"].has(ty): continue
		var u: Ent = g.make_unit(ty, 0, Map.local(w.x, w.y, 800), 0.0, false, gen, f); u.extra = true; n += 1
		for K in [""] + g.ld.options(ty, f, gen):
			if K != "": _w_arm(u, g.ld.weapons(ty, f, gen, K, g.udef(0, ty, gen).w))
			for d in [400.0, 900.0, 2500.0, 5000.0]:
				var i: int = g.ai_weapon(u, man, d, true); if i >= 0 and u.w[i].k == "missile": wrong.append("%s %s %s" % [f, ty, u.w[i].n])
				i = g.ai_weapon(u, car, d, true); if i >= 0 and u.w[i].k == "missile": right += 1
		u.alive = false; u.node.queue_free()
	ok("no plane or helicopter picks a guided missile for soldiers", wrong.is_empty() and n >= 20 and right > 20, "%d types, %d times a missile for a car %s" % [n, right, wrong.slice(0, 4)])
	g.live = g.live.filter(func(e): return e.alive); var shots := {}; var dead := 0
	for r in 3:
		_w_clear(); var L := []; for i in 5: var e := _new("inf", i * 12 - 24, 5000, -1.0, 1); e.w = []; e.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz); e.ord.keep = true; e.goal = e.pos; L.append(e)
		var u := _new("cas", 0, -3000, 700.0); u.ord = g.tr.order_at(w.x, w.y + 5000, L[0])
		for i in 1600:
			for e in L: g.spotted[0][e] = g.match_t + 9
			g.step(.05); if i % 40 == 0: await frames(1)
			if u.alive and (u.ord.is_empty() or u.ord.tgt == null or not u.ord.tgt.alive): for e in L: if e.alive: u.ord = g.tr.order_at(w.x, w.y + 5000, e); break
			for p in g.projs: if p.owner == u and not p.has("cnt"): p.cnt = true; shots[p.w.n] = shots.get(p.w.n, 0) + 1
		dead += L.filter(func(e): return not e.alive).size(); print("  A-10 alive %s, gnd %s, op %s, %.0f m high, %.0f m away, rtb %s, target %s, order %s, ammo %s" % [u.alive, u.gnd, u.op, u.pos.y, u.pos.distance_to(L[0].pos), u.rtb, u.tgt.type if u.tgt != null else "none", u.ord.get("tgt") != null, u.ammo])
	ok("an A-10 fights soldiers without its Mavericks", not shots.has("AGM-65 Maverick") and shots.size() > 0 and dead > 0, "%d of 15 soldiers, %s" % [dead, shots])
func _w_still(e: Ent) -> Ent: # it stays where it is and does not die
	e.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz); e.ord.keep = true; e.goal = e.pos; e.hp = 1e7; return e
func _w_heli(w: Vector2) -> void: # every attack helicopter that has them uses its missiles against aircraft, and only against those
	for q in [["us", 1], ["cn", 1], ["ru", 1], ["cn", 0]]:
		_w_clear(); var u: Ent = g.make_unit("heli", 0, Map.local(w.x, w.y, Map.height(w.x, w.y) + 80), 0.0, false, q[1], q[0]); u.hp = 1e7; u.ord = g.tr.order_at(w.x, w.y); u.ord.keep = true; g.pick_goal(u)
		var e := _w_still(g.make_unit("heli", 1, Map.local(w.x, w.y + 3500, Map.height(w.x, w.y + 3500) + 90), PI, false, 1, "ru")); e.w = []; e.flares = 0; var A: Dictionary = u.w[3] if u.w.size() > 3 else {}; var n := 0; var other := 0
		for i in 900:
			g.spotted[0][e] = g.match_t + 9; g.step(.05); if i % 40 == 0: await frames(1)
			for p in g.projs: if p.owner == u and not p.has("cnt"): p.cnt = true; n += 1 if p.w == A else 0; other += 1 if p.w.k == "missile" and p.w != A else 0
		ok("%s %s fires at a helicopter" % [q[0], u.d.n], A.get("lock", "") == "air" and n >= 2 and other == 0 and e.hp < 1e7, "%d %s, damage %.0f" % [n, A.get("n", "nothing"), 1e7 - e.hp])
		u.rel[3] = 99.0; u.tgt = null; e.pos = u.pos + Vector3(0, 0, 3000); g.spotted[0][e] = g.match_t + 9; g.pick_target(u); var none := u.tgt != e; u.rel[3] = 0.0; u.ammo[3] = 1; g.pick_target(u); ok("only while one is loaded", none and u.tgt == e)
		var b := [false, true, false, false]; g.lock_c = e; var air: Array = g.scp.buttons(u, b); var tk := _new("tank", 0, 900, -1.0, 1); g.lock_c = tk; var gr: Array = g.scp.buttons(u, b); g.lock_c = null
		ok("RMB: the right missile for what is locked", air == [false, false, false, true] and gr == [false, true, false, false] and g.scp.names(u)[3] == "RMB", "%s %s" % [air, gr])
func _w_atgm(w: Vector2) -> void: # an anti-tank missile on carriers that have none
	var X = g.ext
	for q in [["us", 0], ["us", 1], ["cn", 0], ["cn", 1], ["ru", 0], ["ru", 1]]:
		_w_clear(); var u: Ent = g.make_unit("hmv", 0, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0, false, q[1], q[0]); g.live.append(u); _w_still(u); var e := _w_still(_new("tank", 0, 1500, -1.0, 1)); e.w = []; g.sup[0] = 10.0; var had := X.can(u) as bool; var k: int = X.buy([u, u]); var i := u.w.size() - 1; var n := 0
		for r in 700:
			g.spotted[0][e] = g.match_t + 9; g.step(.05); if r % 40 == 0: await frames(1)
			for p in g.projs: if p.owner == u and p.w == u.w[i] and not p.has("cnt"): p.cnt = true; n += 1
		var hi: float = (u.m.mz[i][0].global_transform * u.m.mz[i][1]).y - u.pos.y if u.m.mz.size() > i else -1.0
		ok("%s %s with %s" % [q[0], u.d.n, u.w[i].n], had and k == 1 and g.sup[0] < 10.0 and not X.can(u) and u.w[i].lock == "ground" and n > 0 and 1e7 - e.hp > 300 and hi > 1.5 and u.m.has("tset") and absf(angle_difference(u.yaw + u.m.tset.rotation.y + (u.m.turret.rotation.y if u.m.tset.get_parent() == u.m.get("turret") else 0.0), u.aim_yaw)) < .1, "%d fired, damage %.0f, launcher %.1f m high, supply %.1f" % [n, 1e7 - e.hp, hi, g.sup[0]])
	var apc := _new("apc", 50, 0); var inf := _new("inf", 60, 0); var tk := _new("tank", 70, 0); ok("not for units with a missile, soldiers or tanks", not X.can(apc) and not X.can(inf) and not X.can(tk) and X.fits("hmv") and not X.fits("apc"))
	var P: Dictionary = g.save.pack(); var S: Array = P.ents.filter(func(q): return q is Dictionary and q.get("atm", false)); ok("the save knows it", S.size() == 1 and S[0].ty == "hmv", str(S.size()))
	g.S.prog = true; ok("it needs the missile post project", not X.known(0)); g.tech.give(0, "atg1"); ok("then it is there", X.known(0)); g.S.prog = false
	var L := _new("hmv", 90, 0); X.fit(L); var node: Node3D = L.m.tset; g.kill(L, null); X.t = 0; X.update(6.0); await frames(2); ok("a wreck does not keep the launcher", not is_instance_valid(node))
func _w_cruise(w: Vector2) -> void: # a truck and a silo with cruise missiles
	var X = g.crz
	for f in g.FACS:
		_w_clear(); X.clear(); X.rest = [0.0, 1e9]; var u: Ent = g.make_unit("crz", 0, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0, false, 1, f); u.ord = g.tr.order_at(w.x, w.y); u.ord.keep = true; u.ord.done = 1.0; u.goal = u.pos; g.live.append(u); g.pick_target(u); var got := []; var first := -1.0; var low := 9.0
		for i in 1200:
			g.step(.05); if i % 40 == 0: await frames(1)
			for p in g.projs: if p.owner == u and not got.any(func(q): return is_same(q, p)): got.append(p); first = i * .05 if first < 0 else first; low = minf(low, u.lay)
		if got.is_empty(): ok("%s %s fires by itself" % [f, u.d.n], false, "at rest %s, %s, lay %.1f" % [X.idle(u), X.jobs, u.lay]); continue
		var to: Vector3 = got[0].tpt; var e: Ent = null; for q in g.live: if q.team == 1 and not q.unit and q.center().distance_to(to) < 6: e = q
		var km := to.distance_to(u.pos) / 1000; var hp0: float = e.hp if e != null else 0.0; for q in g.live: if q.team == 1 and q.type in X.SHIELDS and q.pos.distance_to(to) < 40000: q.out = true # its air defence sleeps
		var near := 1e9; var at := Vector2(to.x + Map.ox, to.z + Map.oz); for a in await _w_land(got): near = minf(near, a.distance_to(at))
		ok("%s %s fires by itself at a base" % [f, u.d.n], got.size() >= 2 and low > 1.3 and e != null and near < 40 and e.hp < hp0, "%d %s after %.0f s at %s, %.0f km, nearest hit %.1f m, health %.0f of %.0f, tubes %.2f" % [got.size(), got[0].w.n, first, e.d.n if e != null else "?", km, near, e.hp if e != null else 0.0, hp0, low])
		u.lay = 0.0; u.speed = 9.0; u.up_t = 5.0; X.step(u, 9.0); ok("not while it drives", not X.laid(u) and u.lay == 0.0)
	# fog of war: an enemy launcher and a silo know only what their side has found
	_w_clear(); X.clear(); var foe := _new("crz", 0, 0, -1.0, 1); var gun := _new("spg", 0, 60000); gun.pos.y = Map.gh(gun.pos); g.spotted[1].erase(gun); var a0: float = X.worth(1, foe, gun); g.spotted[1][gun] = g.match_t + 9; var a1: float = X.worth(1, foe, gun); gun.speed = 8.0; var a2: float = X.worth(1, foe, gun)
	ok("it aims only at what its side sees, and only at what stands", a0 == 0.0 and a1 > 0.0 and a2 == 0.0, "%.1f %.1f %.1f" % [a0, a1, a2])
	g.spotted[0].erase(foe); ok("Blue does not see the enemy truck", not g.cmd.seen(foe))
	# silo: planned by the player, and by itself
	_w_clear(); X.clear(); X.rest = [1e9, 1e9]; var s: Ent = null
	for f in g.FACS:
		s = g.fort.put("silo", 0, g.sites[0][0].x + 300, g.sites[0][0].z + 300, 0.0, f, g.sites[0][0]); g.step(.05); var S: Dictionary = g.sites[1].filter(func(q): return q.structs.any(func(o): return o.alive and not o.aux))[0]; var e: Ent = S.structs.filter(func(q): return q.alive and not q.aux)[0]; g.cmd.sel = []; g.pln.clear(); g.pln.targets = [{e = e, x = S.x, z = S.z, n = 2, w = ""}]; var sees_it: bool = g.pln.shooters().has(s); var n: int = g.pln.launch(); var got := []
		for i in 700:
			g.step(.05); if i % 40 == 0: await frames(1)
			for p in g.projs: if p.owner == s and not got.any(func(q): return is_same(q, p)): got.append(p)
		for q in g.live: if q.team == 1 and q.type in X.SHIELDS and q.pos.distance_to(e.pos) < 40000: q.out = true
		var at := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz); var near := 1e9; for a in await _w_land(got): near = minf(near, a.distance_to(at))
		ok("%s %s in the plan" % [f, s.d.n], sees_it and n == 2 and got.size() == 2 and near < 60, "%d launched, nearest %.1f m from %s, %.0f km, %d left" % [got.size(), near, e.d.n, e.pos.distance_to(s.pos) / 1000, s.ammo[0]]); s.alive = false
	s = g.fort.put("silo", 0, g.sites[0][0].x + 300, g.sites[0][0].z + 300, 0.0, "us", g.sites[0][0]); X.clear(); X.rest = [0.0, 1e9]; g.pln.clear(); var shots := 0
	for i in 900:
		g.step(.05); if i % 40 == 0: await frames(1)
		for p in g.projs: if p.owner == s and not p.has("cnt"): p.cnt = true; shots += 1
	ok("a silo fires by itself too", shots >= 2, "%d" % shots); s.alive = false
	g.S.prog = true; ok("both have to be researched", g.tech.gen(0, "crz") == -1 and not g.fort.known(0, "silo")); g.S.prog = false
func _w_mid(L: Array) -> float: L.sort(); return L[L.size() / 2] if not L.is_empty() else -1.0
func _w_view(o: Ent, e: Ent) -> void: # a place around the enemy from where it sees him
	for i in 200: o.pos = e.pos + Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * (300 + i * 6); o.pos.y = Map.gh(o.pos); if g.spt.sees(o, e.center(), e): return
func _w_fire(kind: String, ob: String, w: Vector2, secs: float) -> Array: # guns fire at a tank that stands, somebody watches: misses for the first, second and later salvos
	_w_clear(); var dist := 6000.0; var f := "us"; var e := _w_still(_new("tank", 0, dist, -1.0, 1)); e.w = []; var U := []; var out := [[], [], []]; var o: Ent = null
	for i in 5: var u: Ent = g.make_unit("mlrs" if kind == "mlrs" else "tank" if kind == "tank" else "spg", 0, Map.local(w.x + i * 25 - 50, w.y, Map.height(w.x + i * 25 - 50, w.y)), 0.0, false, 0 if kind == "mlrs" else 1, f); u.shell = true; g.live.append(u); U.append(u); _w_still(u)
	match ob:
		"wtow": o = g.make_struct("wtow", 0, e.pos.x + Map.ox + 700, e.pos.z + Map.oz, 0.0, f)
		"d_quad": var pilot := _new("inf", 0, 500); g.drn.launch(pilot, g.W.quad, e.center(), null); o = g.drn.list[-1]; o.pos = e.pos + Vector3(300, 200, 0); o.bat = 1e9
		"uav", "jet": o = _new(ob, 300, dist, e.pos.y + 1500)
		"heli": o = _new(ob, 900, dist, 0.0); o.pos.y = e.pos.y + 400
		"": pass
		_: o = _new(ob, 700, dist); _w_view(o, e)
	if o != null: o.w = []; o.hp = 1e7; _w_still(o) if o.unit else null
	var P := []; var at0 := o.pos if o != null else Vector3.ZERO; var way := Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz)
	for i in int(secs * 20):
		g.spotted[0][e] = g.match_t + 9; if o != null: o.pos = at0; o.vel = Vector3.ZERO; o.op = {}; o.gnd = false
		if kind == "order" and i % 1200 == 0: for u in U: g.mis.jobs.erase(u)
		if kind == "order" and i % 1200 == 0: g.mis.artillery(way, e, U)
		g.step(.05); if i % 40 == 0: await frames(1)
		for p in g.projs: if p.owner in U and p.w.k in ["shell", "missile"] and not p.has("cnt"): p.cnt = p.owner.cor.get("n", 0) if p.owner.cor.get("by") != null else 0; P.append(p)
	var L := await _w_land(P); for i in P.size(): out[P[i].cnt].append(L[i].distance_to(way))
	if o != null: print("  observer %s: alive %s, sees %s, table %s, at %s, enemy at %s, in the list %s" % [o.type, o.alive, g.spt.sees(o, e.center(), e), g.spt.table(o), o.pos, e.pos, g.spt.by[0].has(o)]); o.alive = false
	return out
func _w_spot(w: Vector2) -> void: # whoever watches the target makes the guns more accurate
	var X = g.spt; var base := {}
	for kind in ["spg", "tank", "mlrs"]:
		for ob in ["", "scout", "d_quad", "uav", "wtow", "hmv", "heli", "jet"] if kind == "spg" else ["", "scout"]:
			var R := await _w_fire(kind, ob, w, 150.0 if kind != "mlrs" else 330.0); var all: Array = R[0] + R[1] + R[2]; if ob == "": base[kind] = _w_mid(all)
			var T: Array = {"": [1.0, 1.0, 1.0], "jet": [1.0, 1.0, 1.0], "wtow": X.MAST, "hmv": X.EYES, "heli": X.EYES}.get(ob, X.BEST); var last := 2 if not R[2].is_empty() else 1 if not R[1].is_empty() else 0; var m := _w_mid(R[last]); var want: float = base[kind] * T[last]
			ok("%s, watched by %s" % [kind, ob if ob != "" else "nobody"], all.size() > 20 and (last == 0) == (T[0] == 1.0) and absf(m / want - 1) < .4, "median by salvo %s m, %s shots, expected about %.0f m at the end" % [R.map(func(l): return roundi(_w_mid(l.duplicate()))), R.map(func(l): return l.size()), want])
	# it begins again when the target moves or nobody sees it
	_w_clear(); var u := _w_still(_new("spg", 0, 0)); var e := _w_still(_new("tank", 0, 6000, -1.0, 1)); var o := _new("scout", 900, 6000); _w_view(o, e); _w_still(o); g.spotted[0][e] = INF; X.clear(); X.update(1.0); var s1: float = X.aid(u, e.center(), e); u.cor.n = 2; u.cor.ts = -1.0; var s3: float = X.aid(u, e.center(), e); e.pos.x += 90; u.cor.ts = -1.0; var s4: float = X.aid(u, e.center(), e)
	u.cor.n = 1; o.alive = false; u.cor.ts = -1.0; var s5: float = X.aid(u, e.center(), e); ok("50%, later 25%, from the start after a move, nothing without an observer", s1 == .5 and s3 == .25 and s4 == .5 and s5 == 1.0 and u.cor.n == 0, "%s" % [[s1, s3, s4, s5]])
	var q: Ent; var L := {}; for ty in ["d_quad", "d_fpv", "d_fiber", "d_hunt", "d_kam", "uav", "uavl", "awacs", "scout", "inf", "tank", "heli", "jet", "bomber", "ship"]: q = g.make_unit(ty, 0, Vector3(0, 3000, 0), 0.0, false, 1, "us"); q.wp = {} if not ty in ["d_fpv", "d_fiber", "d_hunt"] else g.W.values().filter(func(v): return v.drone == ty)[0]; var T: Array = X.table(q); L[ty] = T[0] if not T.is_empty() else 1.0; q.alive = false
	ok("who corrects the fire", L.d_quad == .5 and L.uav == .5 and L.uavl == .5 and L.scout == .5 and L.inf == .75 and L.tank == .75 and L.heli == .75 and ["d_fpv", "d_fiber", "d_hunt", "d_kam", "awacs", "jet", "bomber", "ship"].all(func(k): return L[k] == 1.0), str(L))
func _w_shells(w: Vector2) -> void: # guided 155 and 152 mm shells
	var X = g.ext
	for f in g.FACS:
		_w_clear(); var u: Ent = g.make_unit("spg", 0, Map.local(w.x, w.y, Map.height(w.x, w.y)), 0.0, false, 1, f); g.live.append(u); _w_still(u); var e := _w_still(_new("tank", 0, 6000, -1.0, 1)); e.w = []; g.sup[0] = 10.0; var k: int = X.load_([u, u]); var i: int = X.slot(u); g.spotted[0].erase(e); var blind: bool = g.fire(u, i, e.center(), e); var P := []; var miss := []
		for r in 2400:
			g.spotted[0][e] = g.match_t + 9; g.step(.05); if r % 40 == 0: await frames(1)
			for p in g.projs: if p.owner == u and p.w.smart and not p.has("cnt"): p.cnt = true; P.append(p)
			if P.size() >= 4 and P.all(func(p): return p.gone): break
		for a in await _w_land(P): pass
		for p in P: miss.append(snappedf(maxf(0, sqrt(g.seg_d2(p.pos - p.vel * .05, p.pos, e.center()))), .1)) # the last step is up to 26 m long
		ok("%s: %s, four of them, within 5 m of a tank" % [f, u.w[i].n], k == 1 and g.sup[0] < 10 and not blind and P.size() == 4 and miss.max() <= 5.0 and u.ammo[i] == 0, "%s m, damage %.0f, supply %.1f" % [miss, 1e7 - e.hp, g.sup[0]])
		X.arm(u); u.ammo[i] = 1; u.cool[0] = 0.0; u.cool[i] = 0.0; e.goal = Map.local(w.x + 3000, w.y + 6000); e.ord = {}; e.pos = Map.local(w.x - 200, w.y + 6000); e.pos.y = Map.gh(e.pos); e.yaw = PI / 2; e.speed = 9.0; e.vel = Vector3(9, 0, 0); g.spotted[0][e] = INF; var fired: bool = g.fire(u, i, e.center(), e); var p: Dictionary = g.projs[-1]; var d := 1e9
		while not p.gone: e.pos.x += .45; e.pos.y = Map.gh(e.pos); e.vel = Vector3(9, 0, 0); g._step_proj(p, .05) if not p.dead else null; d = minf(d, sqrt(g.seg_d2(p.pos - p.vel * .05, p.pos, e.center()))); if p.pos.y < e.pos.y + 4 and p.vel.y < 0 or p.life <= 0: break
		p.dead = true; ok("and it follows one that drives", fired and d <= 6.0, "%.1f m" % d)
	_w_clear(); var a := _w_still(_new("spg", 0, 0)); X.arm(a); var man := _new("inf", 0, 6000, -1.0, 1); var tk := _new("tank", 40, 6000, -1.0, 1); g.spotted[0][man] = INF; ok("not for soldiers, not for what nobody sees", not X.good(a, man) and not X.good(a, tk)); g.spotted[0][tk] = INF; ok("for tanks that are seen", X.good(a, tk))
	tk.hp = 1e7; _w_still(tk); g.cmd.sel = [a]; g.mis.artillery(Vector2(tk.pos.x + Map.ox, tk.pos.z + Map.oz), tk, [a]); var n := 0
	for i in 1200: g.spotted[0][tk] = g.match_t + 9; g.step(.05)
	ok("a fire order at a tank uses them first", X.left(a) == 0, "%d left" % X.left(a))
	g.mis.artillery(w + Vector2(0, 7000), null, [a]); ok("a fire order at a place works with normal shells", g.mis.jobs.has(a) and g.mis.jobs[a].i == 0)
	var P: Array = g.save.pack().ents.filter(func(q): return q is Dictionary and q.get("gsh", false)); ok("the save knows them", P.size() == 1 and P[0].ammo.size() == 3)
	g.S.prog = true; ok("they need their own project", not X.ready(0) and g.tech.title(0, "gsh2") == "M982 Excalibur shells", g.tech.title(0, "gsh2")); g.S.prog = false
func _w_saved(w: Vector2) -> void: # equipment, guided shells and orders for them are there after loading; games saved before 0.23 still load
	_w_clear(); g.yard.clear(); var v := _new("hmv", 0, 0); var h := _new("spg", 40, 0); for u in [v, h]: u.extra = false
	g.ext.fit(v); v.rel[-1] = 9.0; v.ammo[-1] = 0; g.ext.arm(h); h.ammo[g.ext.slot(h)] = 2; g.ext.want = true; g.sup[0] = 100.0; g.yard.begin(0, "hmv", "us", "mix", false, g.ext.mark(0, true)); g.ext.want = false
	var slot := "test_w%d" % OS.get_process_id(); g.save.write(slot); g.save.load_game(slot); g.set_process(false); var A: Array = g.live.filter(func(e): return e.unit and e.team == 0 and e.atm); var B: Array = g.live.filter(func(e): return e.unit and e.team == 0 and g.ext.slot(e) >= 0)
	ok("saved and loaded", A.size() == 1 and A[0].type == "hmv" and A[0].m.has("tset") and A[0].rel[-1] > 8.0 and B.size() == 1 and g.ext.left(B[0]) == 2 and g.yard.jobs[0].size() == 1 and g.yard.jobs[0][0].atm, "%d %d %s" % [A.size(), B.size(), g.yard.jobs[0].map(func(j): return [j.ty, j.get("atm")])])
	var d: Dictionary = g.save.read(slot); for q in d.ents: if q is Dictionary: q.erase("atm"); q.erase("gsh")
	for j in d.yard.jobs[0]: j.erase("atm"); j.erase("gsh")
	var f := FileAccess.open(g.save.path(slot), FileAccess.WRITE); f.store_var(d); f.close(); var good: bool = g.save.load_game(slot); g.set_process(false); g.yard.jobs[0][0].left = 0.0; for i in 60: g.step(.05)
	ok("an older save loads too", good and not g.live.any(func(e): return e.atm) and g.yard.jobs[0].is_empty(), "%d jobs left" % g.yard.jobs[0].size()); DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save.path(slot)))
func _w_hold(b: int, secs: float, u: Ent, e: Ent = null, key := KEY_NONE) -> Array: # the player holds a button: what that fires
	var L := []; var was: Array = g.projs.duplicate(); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; await frames(2)
	for down in [true, false]:
		if key != KEY_NONE: var k := InputEventKey.new(); k.physical_keycode = key; k.keycode = key; k.pressed = down; Input.parse_input_event(k)
		else: var q := InputEventMouseButton.new(); q.button_index = b as MouseButton; q.pressed = down; q.position = g.hud.size / 2; Input.parse_input_event(q)
		await frames(2)
		if down: for i in int(secs * 20):
			if e != null: g.spotted[0][e] = g.match_t + 9; g.cam_dir = (e.center() - u.pos).normalized()
			g.hud.block_fire = false; g.step(.05); if i % 20 == 0: await frames(1)
			for p in g.projs: if p.owner == u and not (L + was).any(func(o): return is_same(o, p)): L.append(p)
	return L
func _w_player(_w: Vector2) -> void: # one unit in the player's hands: cruise missile truck, howitzer with guided shells, carrier with a launcher, helicopter
	g.S.role = "fight"; g.S.fb = "us"; g.start(); await frames(4); quiet(); g.auto_shot = false; g.ext.want = true; g.ext.want_s = true
	for ty in ["crz", "spg", "hmv", "heli"]:
		g.spawn_sel = at("Aranyaprathet"); g.deploy(ty); await frames(3); g.set_process(false); var u: Ent = g.player; ok("deployed " + ty, u != null and u.type == ty); if u == null: return
		u.hp = 1e7; g.live = g.live.filter(func(e): return e == u or not e.unit)
		if ty == "crz":
			var S: Dictionary = g.sites[1][0]; g.guide.mark = {n = "Marker", x = S.x, z = S.z}; g.art.toggle(); g.step(.05); var L: Array = await _w_hold(MOUSE_BUTTON_LEFT, 20.0, u); ok("LMB raises the tubes and fires at the marker", L.size() >= 2 and u.lay > 1.0 and Vector2(L[0].tpt.x + Map.ox - S.x, L[0].tpt.z + Map.oz - S.z).length() < 10, "%d missiles, tubes %.2f, %s" % [L.size(), u.lay, L.map(func(p): return Vector2(p.tpt.x + Map.ox - S.x, p.tpt.z + Map.oz - S.z).length())]); await snap("w_crz")
			g.guide.mark = {n = "Marker", x = u.pos.x + Map.ox + 3000, z = u.pos.z + Map.oz}; g.step(.05); u.rel[0] = 0.0; u.ammo[0] = 4; L = await _w_hold(MOUSE_BUTTON_LEFT, 10.0, u); ok("not closer than 8 km", L.is_empty()); g.guide.mark = {}; g.art.toggle()
		else:
			var d: float = {spg = 5000.0, hmv = 1200.0, heli = 2500.0}[ty]; if ty == "heli": u.pos.y = Map.gh(u.pos) + 250
			var e: Ent = g.make_unit("tank", 1, u.pos, PI); e.w = []; e.extra = true; g.live.append(e)
			for i in 72: e.pos = u.pos + Vector3(sin(i * TAU / 72), 0, cos(i * TAU / 72)) * d; e.pos.y = Map.gh(e.pos); if Map.open(e.pos) and (ty == "spg" or g.eye(u, e)): break
			_w_still(e); g.spotted[0][e] = g.match_t + 9; g.pil.take(e)
			if ty == "spg": var n: int = g.ext.left(u); var L: Array = await _w_hold(0, 2.0, u, e, KEY_E); ok("E fires a guided shell at the locked enemy", n == 4 and L.size() == 1 and L[0].w.smart and L[0].tgt == e and g.ext.left(u) == 3, "%d of %d left" % [g.ext.left(u), n]); await snap("w_spg")
			if ty == "hmv": var L: Array = await _w_hold(MOUSE_BUTTON_RIGHT, 5.0, u, e); ok("RMB fires the anti-tank missile", u.atm and L.size() == 1 and L[0].w == u.w[-1] and L[0].tgt == e, "%d" % L.size()); await snap("w_hmv")
			if ty == "heli":
				var L: Array = await _w_hold(MOUSE_BUTTON_RIGHT, 5.0, u, e); ok("RMB: Hellfire for a tank", L.size() > 0 and L.all(func(p): return p.w == u.w[1]), str(L.map(func(p): return p.w.n))); var a: Ent = g.make_unit("heli", 1, u.pos + Vector3(0, 60, 2500), PI); a.w = []; a.extra = true; a.hp = 1e7; g.live.append(a); g.spotted[0][a] = g.match_t + 9; g.pil.take(a)
				L = await _w_hold(MOUSE_BUTTON_RIGHT, 5.0, u, a); L = L.filter(func(p): return p.tgt == a); ok("RMB: Stinger for a helicopter", L.size() > 0 and L.all(func(p): return p.w == u.w[3]), str(L.map(func(p): return p.w.n))); await snap("w_heli")
		g.pil.clear(); g.set_process(true); g.redeploy(); await frames(3)
func crzsim() -> void: # cruise missiles over the real ground, nothing else moves: how far off do they come down, and where are those that do not arrive? --case=0 anywhere, 1 behind a hill
	var C := _case(); g.S.size = 1; g.start(); g.hud.spawn_box.hide(); await frames(2); quiet(); g.set_process(false); var R := RandomNumberGenerator.new(); R.seed = 7 + maxi(C, 0); var w: Dictionary = g.W.toma_t; var L := []; var bad := []; var t0 := Time.get_ticks_msec(); var tries := 0
	while L.size() < 150 and tries < 60000 and Time.get_ticks_msec() - t0 < 70000:
		tries += 1; var a := Vector2(R.randf_range(-200000, 200000), R.randf_range(-200000, 150000)); var v := Vector2.from_angle(R.randf() * TAU); var d := R.randf_range(15000, 60000 if C == 1 else 220000); var b := a + v * d
		if Map.cell(a.x, a.y) & 16 == 0 or Map.cell(b.x, b.y) & 16 == 0 or Map.height(a.x, a.y) < 1 or Map.height(b.x, b.y) < 1: continue
		var hill := 0.0; var hb := Map.height(b.x, b.y); for k in range(2, 26): hill = maxf(hill, (Map.height(b.x - v.x * k * 100, b.y - v.y * k * 100) - hb) / (k * 100))
		if C == 1 and hill < .15: continue
		g._origin(a.x, a.y); for p in g.projs: p.dead = true
		g.projs.clear(); var from := Map.local(a.x, a.y, Map.height(a.x, a.y) + 6); var to := Map.local(b.x, b.y, Map.ghw(Map.local(b.x, b.y))); var o: Dictionary = g._proj(w, null, 0, from, Vector3(0, 45, 0), "missile", w.rng / w.spd * 2.4); o.mx = w.spd; o.spd = 45.0; o.loft = w.loft; o.tpt = to; o.tip = true
		var n := 0; while n < 40000 and g._step_proj(o, .05): n += 1
		var at := Vector2(o.pos.x + Map.ox, o.pos.z + Map.oz); var m := at.distance_to(b); L.append(m); if m > 5: bad.append("%.0f km, hill %.2f: %.0f m short of the target, %.0f m off, height %.0f, speed %.0f, life %.0f" % [d / 1000, hill, (b - at).dot(v), m, o.pos.y - Map.gh(o.pos), o.spd, o.life])
	L.sort(); print("%d shots, %d tries, median %.1f m, %d more than 5 m off" % [L.size(), tries, L[L.size() / 2], bad.size()]); for q in bad: print("  ", q)
func rocketsim() -> void: # guided rockets over the real ground, nothing else moves: how far off do they come down, and what stopped those that missed? --case=0 steps of 0.05 s, 1 steps of 1/60 s
	var C := _case(); g.S.size = 1; g.start(); g.hud.spawn_box.hide(); await frames(2); quiet(); g.set_process(false); var R := RandomNumberGenerator.new(); R.seed = 11; var dt := 1 / 60.0 if C == 1 else .05; var sum := {}; var all := 0; var off := 0
	for k in g.W:
		var w: Dictionary = g.W[k]; if not (w.k == "missile" and w.ballistic and g.art.exact(w)): continue
		var L := []; var tries := 0; var bad := []
		while L.size() < 150 and tries < 20000:
			tries += 1; var a := Vector2(R.randf_range(-200000, 200000), R.randf_range(-200000, 150000)); var v := Vector2.from_angle(R.randf() * TAU); var d: float = w.rng * R.randf_range(.1, .98); var b := a + v * d
			if Map.cell(a.x, a.y) & 16 == 0 or Map.cell(b.x, b.y) & 16 == 0 or Map.height(a.x, a.y) < 1 or Map.height(b.x, b.y) < 1 or Map.river(b.x, b.y) != Map.NONE: continue
			g._origin(a.x, a.y); for p in g.projs: p.dead = true; g._free_proj(p)
			g.projs.clear(); for i in range(-1, 2): for j in range(-1, 2): g.col.tile(g.col.at(b.x + i * 150, b.y + j * 150))
			var from := Map.local(a.x, a.y, Map.height(a.x, a.y) + 4); var to := Map.local(b.x, b.y, Map.height(b.x, b.y)); var o: Dictionary = g._proj(w, null, 0, from, Vector3.ZERO, "missile", 200); o.mx = w.spd; o.tpt = to
			var el: float = g.art.guess(w, d); g.art.launch(o, Vector3(v.x * cos(el), sin(el), v.y * cos(el))); o.trail = true; var n := 0; g.col.hs = 0
			while n < 60000 and g._step_proj(o, dt): n += 1; g.col.hs = 0
			var at := Vector2(o.pos.x + Map.ox, o.pos.z + Map.oz); var m := at.distance_to(b); L.append(m); var why := "ground"
			if g.col.hs == 1: why = "base"
			elif g.col.hs == 2: var t = g.col.tiles.get(g.col.hk); why = "tree" if t != null and t.o[g.col.hi * 8 + 3] < 0 else "house"
			elif o.life <= 0: why = "time"
			var up: float = rad_to_deg(asin(clampf(-o.vel.normalized().y, -1, 1))); all += 1
			if m > 5: off += 1; sum[why] = sum.get(why, 0) + 1; bad.append("%.0f of %.0f km: %.0f m off (%.0f short), %s, came down at %.0f deg, %.0f m/s, %.0f m above the ground there" % [d / 1000, w.rng / 1000, m, (b - at).dot(v), why, up, o.vel.length(), o.pos.y - Map.gh(o.pos)])
		L.sort(); print("%s: %d shots, median %.1f m, worst %.1f m, %d more than 5 m off" % [w.n, L.size(), L[L.size() / 2], L[-1], bad.size()]); for q in bad.slice(0, 12): print("  ", q)
		await frames(1)
	print("ALL %d shots, %d more than 5 m off, stopped by %s" % [all, off, sum])
func volley() -> void: # shells of a howitzer that land together: scripts/volley.gd. Cases can run at the same time: 0 orders of the commander, 1 the miss is the same as always, 2 when not, and Red, 3 the player
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(1); g.set_process(false); Engine.max_fps = 0; var w := _flat()
	for S in g.sites[1]: for e in S.structs: e.out = true # nobody shoots them down
	var L := [_v_order, _v_miss, _v_not, _v_player]
	for k in L.size(): if C in [-1, k]: g._origin(w.x, w.y); print("--- case %d" % k); await L[k].call(w)
	g.set_process(true)
func _v_gun(f := "us", gen := 1, t := 0, x := 0.0) -> Ent: var u: Ent = g.make_unit("spg", t, Map.local(Map.ox + x, Map.oz, Map.height(Map.ox + x, Map.oz)), 0.0, false, gen, f); u.extra = true; g.live.append(u); return _w_still(u)
func _v_down(u: Ent, secs: float, each := Callable()) -> Array: # [[when it left, when it landed, where], ...] of everything u fires in this time
	var P := []; var t := 0.0
	while t < secs:
		if each.is_valid(): each.call()
		g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
		for p in g.projs: if p.owner == u and p.w.k == "shell" and not p.has("cnt"): p.cnt = g.match_t; P.append(p)
		for p in P: if p.gone and not p.has("end"): p.end = g.match_t
	return P.filter(func(p): return p.has("end")).map(func(p): return [p.cnt, p.end, p.pos])
func _v_order(w: Vector2) -> void: # the button Artillery on a place, at several distances
	for q in [["us", 3000.0, 4], ["us", 7000.0, 4], ["cn", 9000.0, 4], ["ru", 11000.0, 2], ["us", 11500.0, 2]]:
		_w_clear(); var u := _v_gun(q[0]); g.cmd.sel = [u]; var at := w + Vector2(0, q[1]); var n: int = g.mis.artillery(at, null, [u]); var said: String = g.hud.msg_s; var t0: float = g.match_t; var D := await _v_down(u, 110.0); var k: int = q[2]
		if D.size() < k: ok("%s %.0f km" % [u.d.n, q[1] / 1000], false, "%d shells, %d guns" % [D.size(), n]); continue
		D.sort_custom(func(a, b): return a[0] < b[0]); while k < D.size() and D[k][1] - D[0][1] < 1.0: k += 1
		var T := D.slice(0, k).map(func(d): return d[1]); var gap: float = T.max() - T.min(); var far: float = D.map(func(d): return Vector2(d[2].x, d[2].z - q[1]).length()).max()
		ok("%s, %.1f km: shells land together" % [u.d.n, q[1] / 1000], k >= q[2] and k <= 4 and gap < 1.0 and D.size() == 6 and D[k - 1][0] - D[0][0] > (k - 1) * 5.0, "%d of %d within %.2f s, fired over %.0f s, first hit after %.0f s, furthest %.0f m · %s" % [k, D.size(), gap, D[k - 1][0] - D[0][0], T.min() - t0, far, said])
func _v_miss(w: Vector2) -> void: # how far from the target, the same gun and place with and without
	for d in [4000.0, 8000.0]:
		var M := []
		for v in 2:
			_w_clear(); var u := _v_gun(); var p := Map.local(w.x, w.y + d); p.y = Map.ghw(p); var W: Dictionary = u.w[0]; var L := []; var A := []; var T: Vector2 = g.vol.times(W, u.center(), p)
			for i in 240: u.cool[0] = 0.0; u.vol = {}; if g.fire(u, 0, p, null, {}, 0.0 if v == 0 else lerpf(T.x, T.y, (i % 4) / 4.0)): L.append(g.projs[-1])
			var X := []; for o in L:
				while g._step_proj(o, .02): pass
				A.append(Vector2(o.pos.x - p.x, o.pos.z - p.z)); g._free_proj(o)
				o.dead = true
			g.projs.clear(); await frames(1); M.append([_w_mid(A.map(func(a): return absf(a.x))), _w_mid(A.map(func(a): return absf(a.y)))])
		ok("the same miss as always, %.0f km" % (d / 1000), absf(M[1][0] / M[0][0] - 1) < .35 and absf(M[1][1] / M[0][1] - 1) < .35, "sideways %.0f and %.0f m, along %.0f and %.0f m" % [M[0][0], M[1][0], M[0][1], M[1][1]])
func _v_not(_w: Vector2) -> void: # who does not, and Red by itself
	var V = g.vol; _w_clear(); var u := _v_gun(); var old := _v_gun("us", 0, 0, 60.0); var e := _w_still(_new("tank", 0, 6000, -1.0, 1)); e.w = []; var c := e.center(); var a: float = V.next(u, u.w[0], c, e); u.vol = {}; e.speed = 9.0; var b: float = V.next(u, u.w[0], c, e); e.speed = 0.0; var o: float = V.next(old, old.w[0], c, e); u.speed = 4.0; var m: float = V.next(u, u.w[0], c, e); u.speed = 0.0
	var tk := _new("tank", 90, 0); ok("a target that stands: yes. One that drives, a gun that drives, old howitzers, tanks: no", a > 15 and b == 0 and o == 0 and m == 0 and not V.fits(tk, g.art.he(tk)), "%.1f %.1f %.1f %.1f" % [a, b, o, m])
	u.vol = {}; var far := Map.local(Map.ox, Map.oz + 12250); ok("not at the longest range", V.next(u, u.w[0], far, null) == 0.0 or V.most(u, u.w[0], far) >= 2, "%d shells" % V.most(u, u.w[0], far))
	for f in g.FACS: for gen in 2: # does the usual shot reach as far as the table says?
		_w_clear(); var h := _v_gun(f, gen); var W: Dictionary = h.w[0]; var p := Map.local(Map.ox, Map.oz + W.rng * .97); p.y = Map.ghw(p); var sum := 0.0
		for i in 20:
			h.cool[0] = 0.0; if not g.fire(h, 0, p, null): continue
			var sh: Dictionary = g.projs[-1]
			while g._step_proj(sh, .02): pass
			sh.dead = true; g._free_proj(sh); g.projs.clear(); sum += p.z - sh.pos.z
		print("SIM %s at %.1f of %.1f km: %.0f m short on average" % [h.d.n, W.rng * .97 / 1000, W.rng / 1000, sum / 20])
	for r in [["ru", 1], ["us", 0]]: # both sides, a tank somebody sees
		_w_clear(); var t: int = r[1]; g.spt.clear(); var h := _v_gun(r[0], 1, t); var foe := _w_still(_new("tank", 0, 6000, -1.0, 1 - t)); foe.w = []; var D := await _v_down(h, 85.0, func(): g.spotted[t][foe] = g.match_t + 9); D.sort_custom(func(x, y): return x[0] < y[0]); var k := 0
		if not D.is_empty(): while k < D.size() and absf(D[k][1] - D[0][1]) < 1.0: k += 1
		ok("%s begins with a volley by itself, then shell by shell" % ["Blue", "Red"][t], k >= 3 and k <= 4 and D.size() > k + 2 and D[-1][1] - D[-2][1] > 3.0, "%d together, %d in all" % [k, D.size()])
func _v_player(_w: Vector2) -> void: # one press of the trigger in the artillery sight
	g.S.role = "fight"; g.start(); await frames(4); quiet(); g.auto_shot = false; g.ext.want_s = false; g.spawn_sel = at("Aranyaprathet"); g.deploy("spg"); await frames(3); g.set_process(false); var u: Ent = g.player; u.hp = 1e7; g.live = g.live.filter(func(e): return e == u or not e.unit); g.art.toggle(); var q := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)
	for S in g.sites[1]: for e in S.structs: e.out = true
	var to := Vector2.INF; for i in 72: var v := q + Vector2.from_angle(i * TAU / 72) * 7000; if Map.height(v.x, v.y) > 2 and to == Vector2.INF and Map.in_bounds(Map.local(v.x, v.y)): to = v
	g.guide.mark = {n = "Marker", x = to.x, z = to.y}; for i in 40: g.update_camera(0); g.step(.05)
	var up: float = -u.m.pivot.rotation.x; ok("the sight says how many", "4 shells land together" in g.vol.line(u, g.art.pt, null) and g.art.tof > 20 and up > .7, "%s, tof %.0f, barrel %.2f" % [g.vol.line(u, g.art.pt, null), g.art.tof, up]); g.cam_yaw = atan2(to.x - q.x, to.y - q.y); g.cam_pitch = -.02; g.update_camera(0); g.hud.queue_redraw(); await frames(3); await snap("volley_sight")
	var L: Array = await _w_hold(MOUSE_BUTTON_LEFT, .3, u); var n0 := L.size(); var P: Array = L.duplicate(); var end := {}; var t := 0.0
	while t < 60.0:
		g.step(.05); t += .05; if int(t * 20) % 40 == 0: await frames(1)
		for p in g.projs: if p.owner == u and p.w.k == "shell" and not P.has(p): P.append(p)
		for i in P.size(): if P[i].gone and not end.has(i): end[i] = g.match_t
		if absf(t - 12.0) < .02: g.hud.queue_redraw(); await frames(3); await snap("volley_going")
	var E: Array = end.values(); ok("one press, four shells, together", n0 == 1 and P.size() == 4 and E.size() == 4 and E.max() - E.min() < 1.0, "%d, then %d, within %.2f s" % [n0, P.size(), E.max() - E.min() if not E.is_empty() else -1.0])
	await _w_hold(MOUSE_BUTTON_LEFT, .3, u); u.speed = 5.0; g.step(.05); ok("driving off ends it", not g.vol.busy(u), g.hud.msg_s); u.speed = 0.0; u.cool[0] = 0.0
	g.set_process(true); await tap(KEY_Z); g.set_process(false); ok("Z: one after the other", not g.vol.on and "{" not in g.vol.line(u, g.art.pt, null), g.vol.line(u, g.art.pt, null)); u.cool[0] = 0.0; var one: Array = await _w_hold(MOUSE_BUTTON_LEFT, 12.0, u); ok("then it fires as before", one.size() == 3 and not g.vol.busy(u), "%d in 12 s" % one.size()); g.vol.on = true; g.guide.mark = {}
func emcon() -> void: # scripts/emcon.gd. Cases can run at the same time: 0 low behind hills, 1 missiles without a radar, 2 radars that switch off
	var C := _case(); g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); g.hud.spawn_box.hide(); await frames(3); quiet(); g.cmd.set_auto(1); g.set_process(false); Engine.max_fps = 0
	var L := [_em_low, _em_lost, _em_off]
	for S in g.sites[1]: for e in S.structs: e.out = true
	for k in L.size(): if C in [-1, k]: print("--- case %d" % k); _w_clear(); await L[k].call()
	g.set_process(true)
func _em_site(ty: String, w: Vector2, t := 1, f := "ru") -> Ent: var S: Dictionary = g.sites[t][0]; var e: Ent = g.fort.put(ty, t, w.x, w.y, 0.0, f, S); g.live.append(e); return e
func _em_fly(t: int, w: Vector2, up: float, ty := "lfgt") -> Ent: # a plane that hangs in the air: its place is set again before every step
	var p := Map.local(w.x, w.y, maxf(0, Map.height(w.x, w.y)) + up); var u: Ent = g.make_unit(ty, t, p, 0.0, false, 1, ["us", "ru"][t]); u.extra = true; if ty != "heli": g.ops.lift(u, up)
	u.pos = p; u.vel = Vector3(0, 0, 200); u.w = []; u.flares = 0; u.d = u.d.duplicate(); u.d.erase("ew"); u.hp = 1e7; g.live.append(u); return u
func _em_run(u: Ent, p: Vector3, secs: float, until := Callable()) -> float: # p in world metres
	var s := 0.0
	while s < secs: u.pos = Vector3(p.x - Map.ox, p.y, p.z - Map.oz); u.speed = 200.0; u.vel = Vector3.ZERO; u.fwd = Vector3(0, 0, 1); g.step(.05); s += .05; if until.is_valid() and until.call(): break
	return s
func _em_low() -> void:
	var a := Vector2.INF; var b := Vector2.INF; var R := RandomNumberGenerator.new(); R.seed = 5
	for i in 20000: # a radar and a plane 150 m above the ground with a hill in between
		var p := Vector2(R.randf_range(-150000, 150000), R.randf_range(-150000, 100000)); if Map.cell(p.x, p.y) & 16 == 0 or Map.height(p.x, p.y) < 5: continue
		var q := p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(15000, 25000); if Map.cell(q.x, q.y) & 16 == 0 or Map.height(q.x, q.y) < 5: continue
		var top := 0.0; for k in range(1, 100): var m := p.lerp(q, k / 100.0); top = maxf(top, Map.height(m.x, m.y) - maxf(Map.height(p.x, p.y), Map.height(q.x, q.y)))
		if top < 260 or top > 600 or g.live.any(func(e): return Vector2(e.pos.x + Map.ox - q.x, e.pos.z + Map.oz - q.y).length() < 30000): continue
		a = p; b = q; break
	g._origin(a.x, a.y); var r := _em_site("rdn", a); var u := _em_fly(0, b, 150); var w := Vector3(b.x, u.pos.y, b.y); await _em_run(u, w, 12); var low: bool = g.spotted[1].get(u, 0.0) < g.match_t; w.y += 2400; await _em_run(u, w, 12); var high: bool = g.spotted[1].get(u, 0.0) >= g.match_t
	ok("a hill hides a plane that flies low", a != Vector2.INF and low and high, "%.0f km, low hidden %s, 2.4 km higher seen %s" % [a.distance_to(b) / 1000, low, high])
	var t0 := Time.get_ticks_usec(); for i in 200: g.emc.clear_way(r.pos + Vector3(0, 14, 0), u.pos + Vector3(0, 0, i))
	print("  one look %.0f us" % ((Time.get_ticks_usec() - t0) / 200.0))
	w.y -= 2400; r.alive = false; g.spotted[1].clear(); var z := a + (b - a) * (1 - 2000 / a.distance_to(b)); var s := _foe("tank", z); s.w = []; await _em_run(u, w, 12); ok("somebody who stands near sees it all the same", g.spotted[1].get(u, 0.0) >= g.match_t or not Map.los(s.center() + Vector3(0, 3, 0), u.pos), "")
func _em_lost() -> void:
	var w := _flat(); g._origin(w.x, w.y)
	for q in [["msl", "ru", false, true], ["sam", "us", true, false], ["sam", "ru", false, false], ["pd", "cn", false, false]]: # building, country, goes on by itself when it is close, fired from far
		for far in [true, false]:
			for kill in [true, false]:
				_w_clear(); var e := _em_site(q[0], w, 1, q[1]); var d: float = 6000.0 if q[0] == "pd" else 20000.0; var u := _em_fly(0, w + Vector2(0, d), 3000, "heli"); var p := Vector3(w.x, u.pos.y, w.y + d); var M := []
				var fired := func(): g.spotted[1][u] = g.match_t + 3; for o in g.projs: if o.owner == e and o.tgt == u and not M.has(o): M.append(o)
				var near: float = 15000.0 if far else 7000.0; if q[0] == "pd": near = 5000.0 if far else 3500.0
				await _em_run(u, p, 40, func(): fired.call(); return not M.is_empty() and M[0].pos.distance_to(u.pos) < near); if M.is_empty(): ok("%s fires" % e.d.n, false); continue
				if kill: e.alive = false
				var hp := u.hp; await _em_run(u, p, 30, func(): g.spotted[1][u] = g.match_t + 3; return M[0].gone or M[0].tgt == null); var hit: bool = u.hp < hp
				var want: bool = not kill or (q[2] and not far); ok("%s, %s, %.1f km before the hit" % [M[0].w.n, "battery destroyed" if kill else "battery works", near / 1000], hit == want, "%s, %.0f m away, target %s, life %.1f, speed %.0f, em_n %s" % ["hit" if hit else "lost", M[0].pos.distance_to(u.pos), M[0].tgt != null, M[0].life, M[0].spd, M[0].get("em_n")])
				e.alive = false; for o in g.projs: o.dead = true
func _em_off() -> void:
	var w := _flat(); g._origin(w.x, w.y); var n := 0; var hits := 0; var N := 40; var back := 0
	for i in N:
		_w_clear(); g.emc.tried = {}; var e := _em_site("rdn", w); var hp := e.hp; var o: Dictionary = g._proj(g.W.harm, null, 0, e.pos + Vector3(0, 4000, 14000), Vector3(0, 0, -300), "missile", 90); o.mx = 1100.0; o.spd = 700.0; o.tgt = e; var s := 0.0
		while s < 60 and not o.gone: g.step(.05); s += .05
		if g.emc.off(e): n += 1; hits += int(e.hp < hp - 400); var off: bool = not g.ld.emits(e) and e.mute - g.match_t <= 60; e.mute = g.match_t - .1; back += int(off and (g.ld.emits(e) or e.out or not e.alive))
		elif e.alive and e.hp == hp: ok("a radar that stays on is hit", false)
		e.alive = false; if i % 5 == 0: await frames(1)
	ok("about half of the radars switch off", n > N * .3 and n < N * .8, "%d of %d" % [n, N]); ok("most missiles miss them then", hits <= n * .4, "%d of %d hit" % [hits, n]); ok("blind while it is off, then it works again", back == n)
	var own := _em_site("rdo", w, 0, "us"); g.opt.v.mute = false; var x: Dictionary = g._proj(g.W.kh58, null, 1, own.pos + Vector3(0, 3000, 9000), Vector3(0, 0, -900), "missile", 60); x.spd = 900.0; x.mx = 1200.0; x.tgt = own; for i in 40: g.emc.t = 0; g.emc.tried = {}; g.emc.update(.1)
	ok("own radars stay on when the player wants it", not g.emc.off(own)); g.opt.v.mute = true; for i in 40: g.emc.t = 0; g.emc.tried = {}; g.emc.update(.1)
	ok("else they switch off by themselves", g.emc.off(own) and x.tgt == null and "switched off" in g.hud.msg_s, g.hud.msg_s)
func keys() -> void: # the list on H, the page "All keys", the settings and the code know the same keys
	var K = g.hud.Keys; var H = g.hud.howto; var said := []; var named := func(s: String) -> Array: return Array(s.replace("} {", "}{").split("{", false)).filter(func(q): return "}" in q).map(func(q): return q.get_slice("}", 0))
	for T in [K.UNIT, K.ARMY]:
		var L := []; said.append(L)
		for s in T: for r in s[1]: L.append_array(named.call(r[0] + (r[1] if "Tab" in r[1] else "")))
	var miss := []
	for s in g.opt.KEYS: for q in s[1]: if not OS.get_keycode_string(q[0]) in said[0] + said[1]: miss.append(OS.get_keycode_string(q[0]))
	ok("every key of the settings is explained", miss.is_empty(), str(miss))
	var fixed := ["Ctrl", "Enter", "Delete", "Esc", "F1", "F11", "[", "]", "+", "-", "0", "1", "2", "3", "4", "5", "9"]; var odd := []; var real: Array = g.opt.to.keys().map(func(k): return OS.get_keycode_string(k))
	for L in said: for n in L: if not n in real and not n in fixed: odd.append(n)
	for p in H.PAGES: for s in H.PAGES[p]: for n in named.call(s): if not n in real and not n in fixed + ["Alt"]: odd.append(p + " " + n)
	ok("no page names a key that does not exist", odd.is_empty(), str(odd))
	var src: String = g.get_script().source_code; var cs: String = g.cmd.get_script().source_code
	if src != "": # not in the finished game: there the code is packed
		var a := src.find("func _keydown("); var b := src.find("if state == \"cmd\" and not get_tree().paused:", a); var c := src.find("if state != \"play\"", b); var d := src.find("func order_allies", c); var e := cs.find("func keydown("); var f := cs.find("ui_t = 0", e); var R := RegEx.create_from_string("KEY_([A-Z0-9_]+)"); var nm := {ESCAPE = "Esc", CTRL = "Ctrl", BRACKETLEFT = "[", BRACKETRIGHT = "]", EQUAL = "+", MINUS = "-", KP_ADD = "+", KP_SUBTRACT = "-", KP_ENTER = "Enter", ENTER = "Enter", DELETE = "Delete", TAB = "Tab", SPACE = "Space", SHIFT = "Shift"}
		for q in [["as one unit", src.substr(c, d - c), said[0]], ["as the commander", src.substr(b, c - b) + cs.substr(e, f - e), said[1]]]:
			var M := []; for m in R.search_all(q[1]): var n: String = nm.get(m.get_string(1), m.get_string(1)); if not n in q[2] + ["0"] and not n in M: M.append(n)
			ok("every key in the code is explained, " + q[0], M.is_empty(), str(M))
	for i in 2:
		H.army = i; H.open(H.KEYS); await frames(4); await snap("keys_page%d" % i); ok("the page fits, " + ["one unit", "commander"][i], Rect2(Vector2.ZERO, g.hud.size).encloses(H.box.get_rect()), "%v" % H.box.size); H.close()
	g.S.size = 4; g.S.role = "fight"; g.S.mode = "capture"; g.S.prog = false; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); await tap(KEY_ESCAPE); if get_tree().paused: await tap(KEY_ESCAPE)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.isl)[0]; g._origin(P.x, P.z)
	for t in ["inf", "tank", "heli", "ship", "kam", "snip", "fpv", "jet"]:
		g.spawn_sel = g.spawn_points(0)[0]; g.deploy(t); await frames(6); if g.player == null or g.player.type != t: ok("deployed " + t, false); continue
		g.hud.help = false; await tap(KEY_H); await frames(3); var L: Array = K.rows(g, g.player); var y := 28.0; for r in L: y += 7 if r.is_empty() else 20
		var wide: Array = L.filter(func(r): return not r.is_empty() and (_len(r[0]) > 126 or _len(r[1]) > 350)).map(func(r): return r); ok("H fits, " + t, g.hud.help and y < g.hud.size.y - 60 and wide.is_empty(), "%d keys, %.0f px %s" % [L.size(), y, wide]); await snap("keys_" + t); await tap(KEY_H); g.state = "spawn"; g.player.alive = false; g.player = null
func _len(s: String) -> float: return g.hud.Keys.parts(g, s).reduce(func(a, q): return a + (g.hud.bold if q[1] else g.hud.font).get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, 0.0)
func unseen() -> void: # nobody fires by himself at a defence or a base that his side has not found: fog.gd, `target`. --case=0 Blue fires, 1 Red
	var C := _case(); for t in 2: if C in [-1, t]: await _unseen(t)
func _unseen(t: int) -> void:
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = false; g.S.side = "th"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(4); quiet(); g.cmd.set_auto(0); g.set_process(false); var n: String = ["Blue", "Red"][t]
	for q in 2: for s in g.sites[q]: for e in s.structs: if e.aux: e.alive = false; e.node.queue_free()
	var B: Ent = null; var w := Vector2.ZERO; var k := 0 # a base of the other side with dry ground 30 km away
	while B == null:
		var S: Dictionary = g.sites[1 - t][k / 24]; var a := (k % 24) * TAU / 24; w = Vector2(S.x + cos(a) * 30000, S.z + sin(a) * 30000); k += 1
		if Map.in_bounds(Map.local(w.x, w.y)) and Map.height(w.x, w.y) > 2 and not Map.wet(Map.local(w.x, w.y)): B = S.structs.filter(func(e): return e.alive and not e.aux)[0]
	g._origin(w.x, w.y); var f: String = ["us", "ru"][t]; var o: String = ["ru", "us"][t]; var L := []
	for ty in ["mlrs", "spg"]: var u := post(ty, t, Map.local(w.x + L.size() * 60, w.y)); u.pos.y = Map.gh(u.pos); u.fac = f; u.hp = 1e9; L.append(u)
	var M: Ent = L[0]; var fired := {}; var see := func(): for p in g.projs: if p.owner is Ent and L.has(p.owner): fired[p.owner] = fired.get(p.owner, 0) + 1
	var run := func(sec: float, until := Callable()) -> void:
		for i in int(sec / .1):
			g.step(.1); see.call(); if i % 50 == 0: await frames(1)
			if until.is_valid() and until.call(): return
	var P: Dictionary = {n = "Test", x = w.x, z = w.y + 12000, prog = 0.0, owner = 1 - t, side = "th"}; var ps := {n = "Test", x = P.x, z = P.z, structs = [], post = P, tm = 1 - t}
	var post_: Ent = g.fort.put("aaa", 1 - t, w.x, w.y + 12000, 0.0, o, ps); post_.w = []; var tank := post("tank", 1 - t, Map.local(w.x + 2500, w.y + 13000)); tank.w = []; tank.pos.y = Map.gh(tank.pos)
	await run.call(90.0); ok("%s: 90 s without a shot at what nobody has seen" % n, fired.is_empty() and M.tgt == null, "%s, base %.0f km, post 12 km, target %s" % [fired.values(), B.pos.distance_to(M.pos) / 1000, M.tgt.d.n if M.tgt else "none"])
	g.fog.find(post_); await run.call(60.0, func(): return fired.has(M)); ok("%s: found, the launcher fires at the post" % n, fired.has(M) and M.tgt == post_, "after %.0f s" % g.match_t); post_.alive = false; post_.node.queue_free(); g.projs.clear(); fired.clear(); M.ammo[0] = int(M.w[0].mag); M.rel[0] = 0.0
	await run.call(20.0); ok("%s: quiet again" % n, fired.is_empty(), str(fired.values())); var hv: Ent = null
	hv = post("hmv", t, B.pos + Vector3(0, 0, 1500)); hv.w = []; hv.pos.y = Map.gh(hv.pos); hv.hp = 1e9; hv.pos.y += 0; for i in 24: hv.pos = B.pos + Vector3(sin(i * TAU / 24), 0, cos(i * TAU / 24)) * 900; hv.pos.y = Map.gh(hv.pos); if g.eye(hv, B): break
	var at_ := hv.pos; for i in M.w.size(): M.ammo[i] = int(M.w[i].mag); M.rel[i] = 0.0
	await run.call(120.0, func(): hv.pos = at_; hv.vel = Vector3.ZERO; return fired.has(M)); ok("%s: somebody sees the base, the launcher fires at it" % n, fired.has(M) and M.tgt != null and not M.tgt.unit and not M.tgt.aux, "%s %.0f km away" % [M.tgt.d.n if M.tgt else "nothing", M.tgt.pos.distance_to(M.pos) / 1000 if M.tgt else 0.0])
	hv.alive = false; hv.node.queue_free(); g.projs.clear(); await run.call(12.0); g.projs.clear(); fired.clear(); for i in M.w.size(): M.ammo[i] = int(M.w[i].mag); M.rel[i] = 0.0
	await run.call(40.0); ok("%s: the watcher is gone, no more shots" % n, fired.is_empty(), str(fired.values()))
	M.ord = g.tr.order_at(B.pos.x + Map.ox, B.pos.z + Map.oz, B); await run.call(120.0, func(): return fired.has(M)); ok("%s: an order always counts" % n, fired.has(M))
	g.set_process(true)
func spysim() -> void: # half an hour with Red's light spy drones over a Blue position: how long do they live, who stops them? --case=0 guns, 1 and a drone radar, 2 and missiles, 3 only a Patriot, 4 only a HAWK, 5 a carrier with missiles, 6 two guns, 7 a C-RAM, 8 one of each
	var C := maxi(0, _case()); var secs := 1800; for a in OS.get_cmdline_user_args(): if a.begins_with("--secs="): secs = int(a.substr(7))
	var w := await _range_(); var S: Dictionary = g.sites[0][0]; for q in g.sites[0]: for e in q.structs: e.see = 0.0; e.out = true
	for q in g.sites[1]: for e in q.structs: e.out = true
	var G := []; var L: Array = [[["aaa", 0, 0], ["aaa", 200, 50], ["ciws", 100, -100]], [["aaa", 0, 0], ["aaa", 200, 50], ["ciws", 100, -100], ["rdn", -150, 0]], [["aaa", 0, 0], ["aaa", 200, 50], ["ciws", 100, -100], ["rdn", -150, 0], ["msl", 0, 250], ["pd", 200, 250], ["sam", -200, 250]], [["sam", 0, 0]], [["msl", 0, 0]], [], [["aaa", 0, 0], ["aaa", 200, 50]], [["ciws", 0, 0]], [["aaa", 0, 0], ["ciws", 100, -100]]][C]
	for q in L: G.append(_place(q[0], "us", w + Vector2(q[1], q[2])))
	if C in [0, 1, 2, 5]: var aa: Ent = _new("aa", 60, 120); aa.ord = g.tr.order_at(w.x + 60, w.y + 120); aa.ord.keep = true; G.append(aa)
	var bait: Ent = _new("tank", 30, 60); bait.w = []; bait.ord = g.tr.order_at(w.x + 30, w.y + 60); bait.ord.keep = true; bait.hp = 1e9; var P := []
	for i in 4:
		var o: Vector2 = w + Vector2(i * 900 - 450, 11000)
		for k in 24: var c := w + Vector2(sin(k * TAU / 24), cos(k * TAU / 24)) * 11000 + Vector2(i * 900, 0); if Map.in_bounds(Map.local(c.x, c.y)) and Map.height(c.x, c.y) > 2: o = c
		P.append(o)
	for o in P: var ps := {n = "Test", x = o.x, z = o.y, structs = [], post = {n = "Test", x = o.x, z = o.y, prog = 0.0, owner = 1, side = "kh"}, tm = 1}; var b: Ent = g.fort.put("dpad", 1, o.x, o.y, 0.0, "ru", ps); g.live.append(b); b.hp = 1e9
	for f in g.FACS: g.tech.done[1][f + ":quad"] = true; g.tech.done[1][f + ":lite"] = true
	var born := {}; var ends := []; var by := {}; var near := 0.0; var seen := 0.0; var aimed := 0.0; var msl := {}; var watch_ := 0.0; var close := 1e9; var bul := 0
	g.on_kill = Callable(); var t0: float = g.match_t
	for i in secs * 10:
		g.spotted[1][bait] = g.match_t + 2; g.step(.1)
		var D: Array = g.drn.list.filter(func(e): return e.alive and e.type == "d_lite")
		for e in D:
			var d: float = e.pos.distance_to(bait.pos); close = minf(close, d); if not born.has(e): born[e] = [g.match_t, 0.0]
			if d < 6000: near += .1; born[e][1] += .1; seen += .1 if g.drn.known(e, 0) else 0.0
			if d < 4000: watch_ += .1
			if G.any(func(q): return q.alive and (q.tgt == e or not q.sh.is_empty() and q.sh.guns.any(func(x): return x.tgt is Ent and x.tgt == e))): aimed += .1
		for e in born.keys(): if not e.alive: ends.append([g.match_t - born[e][0], born[e][1]]); born.erase(e)
		for p in g.projs: if p.tgt is Ent and g.drn.spy_(p.tgt) and p.owner is Ent and p.team == 0 and not p.has("cnt"): p.cnt = 1; msl[msl.size()] = p.owner.type
		if i % 100 == 0: await frames(1)
	var kinds := {}; for k in msl.values(): kinds[k] = kinds.get(k, 0) + 1
	print("SIM spy case %d: drone seconds within 6 km %d, seen %d, a gun aimed %d, watching (4 km) %d of %d s, closest %.0f m, missiles %s, launched/jammed/shot %s, by %s, life in all and within 6 km %s" % [C, near, seen, aimed, watch_, secs, close, kinds, g.drn.stats.get("d_lite"), g.drn.stats.keys().filter(func(k): return k.begins_with("by ")).map(func(k): return [k, g.drn.stats[k][0]]), ends.map(func(q): return [int(q[0]), int(q[1])])])
	ok("guns or missiles go for it, and stop some", (aimed > 0 or not msl.is_empty()) and g.drn.stats.get("d_lite", [0, 0, 0, 0])[3] > 0)

# ---------------- asked for on 2026-12-27, for 0.26.0 ----------------
func _table(v: Control) -> Array: # the rows of the table of losses as they are shown, without the first
	var L: Array = v.get_child(0).get_children().map(func(l): return l.text); var R := []
	for i in range(3, L.size(), 3): R.append([L[i], int(L[i + 1].replace(",", "")), int(L[i + 2].replace(",", ""))])
	return R
func losses() -> void: # what both sides lost: g.lost, the table on the end screen and on the pause screen, saving
	var w: Vector2 = await _range_(); var D = g.drn; var H = g.hud; ok("nothing at the start", g.stats == g.no_stats(), str(g.stats)); var bl := [0, 0, 0, 0, 0, 0, 0]; var rd := bl.duplicate(); var sn := bl.duplicate(); var x := [0.0]
	var mk := func(ty: String, t: int) -> Ent: x[0] += 40.0; var e: Ent = g.make_unit(ty, t, Vector3(x[0], Map.gh(Vector3(x[0], 0, 0)), 0), 0.0); e.extra = true; g.live.append(e); return e
	var same := func(n: String) -> void: ok(n, g.stats.lost[0] == bl and g.stats.lost[1] == rd and g.stats.seen == sn, "%s, expected %s %s %s" % [g.stats, bl, rd, sn])
	for q in [["inf", 0, 3], ["snip", 0, 1], ["tank", 1, 2], ["hmv", 1, 1], ["mlrs", 1, 1], ["heli", 2, 1], ["jet", 2, 2], ["cargo", 2, 1], ["ship", 3, 1], ["rboat", 3, 1], ["uav", 6, 1]]:
		for i in q[2]: g.kill(mk.call(q[0], 0), null if i else mk.call("tank", 1)); bl[q[1]] += 1
		for i in q[2] + 1: # the last one was not seen by anybody
			var e: Ent = mk.call(q[0], 1); if i < q[2]: g.spotted[0][e] = g.match_t + 3; sn[q[1]] += 1
			else: g.spotted[0].erase(e)
			g.kill(e, null); rd[q[1]] += 1
	same.call("units of every kind, shot or not"); var n0: float = g.tickets[1]
	# passengers one by one: the truck was seen, the men inside were not
	for t in 2:
		var v: Ent = mk.call("apc", t); if t: g.spotted[0][v] = g.match_t + 3
		for i in 4: g.tr.board(mk.call("inf", t), v)
		var on: int = v.cargo.size(); ok("four men on board", on == 4); g.kill(v, null); if t: rd[1] += 1; rd[0] += on; sn[1] += 1
		else: bl[1] += 1; bl[0] += on
	same.call("passengers count one by one, never revealed"); ok("tickets as before", g.tickets[1] == n0 - 5, "%d" % (n0 - g.tickets[1]))
	# buildings are known from the start, defences have to be found
	var f1 := _place("mgp", "ru", w + Vector2(300, 0)); f1.team = 1; var f2 := _place("atgm", "ru", w + Vector2(340, 0)); f2.team = 1; g.fog.find(f2); var f3 := _place("dep", "us", w + Vector2(380, 0)); g.kill(f1, null); g.kill(f2, null); g.kill(f3, null); g.kill(g.sites[1][2].structs.filter(func(e): return not e.aux)[0], null); g.kill(g.sites[0][2].structs.filter(func(e): return not e.aux)[0], null)
	rd[4] += 2; sn[4] += 1; rd[5] += 1; sn[5] += 1; bl[5] += 2; same.call("defences and buildings")
	# drones: shot down, jammed, out of battery are lost. An attack drone that explodes, a hunter that got its target and a light one that lands are not
	for id in g.tech.TREE: for c in g.FACS: for t in 2: g.tech.done[t][c + ":" + id] = true
	var team: Ent = mk.call("fpv", 0); var foe: Ent = mk.call("fpv", 1); var fly := func(u: Ent, k: String) -> Ent:
		for i in u.cool.size(): u.cool[i] = 0.0
		D.launch(u, g.W[k], u.pos + Vector3(0, 0, 900), null); return D.list[-1]
	var q1: Ent = fly.call(team, "fiber"); g.kill(q1, foe); var q2: Ent = fly.call(team, "fiber"); q2.bat = 0.0; D.step(q2, .05); bl[6] += 2
	var q3: Ent = fly.call(foe, "fiber"); g.spotted[0][q3] = g.match_t + 3; D.lose(q3, "jammed"); var q4: Ent = fly.call(foe, "fiber"); g.spotted[0].erase(q4); g.kill(q4, null); rd[6] += 2; sn[6] += 1; ok("all of them ended", not (q1.alive or q2.alive or q3.alive or q4.alive))
	D.detonate(fly.call(team, "fiber"), null); var q5: Ent = fly.call(team, "fiber"); D.lose(q5, "got its target", true); same.call("drones, but not those that did their work")
	var q6: Ent = g.make_unit("d_lite", 0, Vector3(0, 500, 0), 0.0); q6.extra = true; q6.own = team; q6.wp = g.W.lite; q6.px = {w = q6.wp, dead = false}; q6.lane = {i = 0}; g.lit._landed(q6, {}); ok("a light drone landed", not q6.alive)
	var s1: Ent = mk.call("usv", 1); g.spotted[0][s1] = g.match_t + 3; g.nav.blow(s1); var s2: Ent = mk.call("usv", 1); g.spotted[0][s2] = g.match_t + 3; g.kill(s2, null); rd[6] += 1; sn[6] += 1; ok("a sea drone went off", not s1.alive)
	g.ros.go_away(mk.call("tank", 0)); g.sand.drop(mk.call("tank", 1)); g.fort._gone(_place("mgp", "us", w + Vector2(420, 0))); g.step(.05); same.call("landed, retired, removed, replaced, went off: no loss")
	# the commander steers a unit
	H.losses(H.pause_t, false); ok("no line about yourself before you steered anything", H.pause_t.get_child_count() == 1); var me: Ent = mk.call("tank", 0); g.cmd.possess(me); var hid: Ent = mk.call("tank", 1); g.spotted[0].erase(hid); g.kill(hid, me); rd[1] += 1; sn[1] += 1; same.call("what you destroy yourself you know about"); g.kill(me, null); bl[1] += 1; g.cmd.enter(true); ok("you yourself", g.stats.kills == 1 and g.stats.deaths == 1 and g.stats.me)
	# the pause screen: only what Blue knows
	var tk := func(foes: Array) -> Array: return range(7).map(func(i): return [g.LOST[i], bl[i], foes[i]])
	H.toggle_pause(); await frames(3); ok("the pause screen shows what Blue has seen", _table(H.pause_t) == tk.call(sn) and sn != rd and H.pause_t.get_child(1).text == "You yourself: 1 kill, 1 death", str(_table(H.pause_t))); ok("it fits", Rect2(Vector2.ZERO, H.size).encloses(Rect2(H.pause_box.position, H.pause_box.size * H.pause_box.scale)), "%s %s" % [H.pause_box.size, H.pause_box.scale]); await snap("losses_pause")
	H.toggle_pause(); var W := get_window(); var m0 := W.mode; W.mode = Window.MODE_WINDOWED; W.size = Vector2i(1280, 720); await frames(20); H.toggle_pause(); await frames(3); ok("it fits in a small window", Rect2(Vector2.ZERO, H.size).encloses(Rect2(H.pause_box.position, H.pause_box.size * H.pause_box.scale)), "window %s, box %s, %s" % [W.size, H.pause_box.size, H.pause_box.scale]); await snap("losses_pause_720"); H.toggle_pause(); W.mode = m0; await frames(10)
	# saved, loaded, and a save from before
	var slot := "test_l%d" % OS.get_process_id(); ok("written", g.save.write(slot)); g.kill(mk.call("inf", 0), null); ok("a kept copy does not change", g.save.pack().stats.lost[0] == g.stats.lost[0] and not is_same(g.save.pack().stats.lost, g.stats.lost)); g.stats = g.no_stats(); ok("loaded", g.save.load_game(slot)); g.set_process(false); same.call("the same numbers after loading"); ok("yours too", g.stats.kills == 1 and g.stats.deaths == 1 and g.stats.me)
	var d: Dictionary = g.save.read(slot); d.stats = {kills = 3, deaths = 2}; var f := FileAccess.open(g.save.path(slot), FileAccess.WRITE); f.store_var(d); f.close(); ok("an older save loads", g.save.load_game(slot) and g.stats.kills == 3 and g.stats.deaths == 2 and g.stats.lost == g.no_stats().lost and g.stats.seen == g.no_stats().seen, str(g.stats)); g.set_process(false); g.kill(mk.call("inf", 0), null); ok("and counts from there", g.stats.lost[0][0] == 1); DirAccess.remove_absolute(g.save.path(slot))
	# the end screen shows everything
	g.stats = {kills = 4, deaths = 2, me = true, lost = [bl, rd], seen = sn}; bl[0] += 1200; g.end_match(true); await frames(4); ok("the end screen shows all losses", _table(H.end_t) == tk.call(rd) and H.end_t.get_child(1).text == "You yourself: 4 kills, 2 deaths" and "Victory" in H.end_l.text, H.end_l.text.replace("\n", " · ")); ok("it fits too", Rect2(Vector2.ZERO, H.size).encloses(Rect2(H.end_box.position, H.end_box.size * H.end_box.scale))); await snap("losses_end"); H.end_box.hide()
	g.S.mode = "hunt"; g.S.role = "fight"; g.S.prog = false; g.start(); await frames(5); for q in g.hunt.tels: g.kill(q.e, null)
	ok("the last launcher is in the table", g.state == "end" and _table(H.end_t)[1][2] >= g.hunt.total, "%s of %d" % [_table(H.end_t)[1], g.hunt.total]); await frames(3); await snap("losses_hunt"); H.end_box.hide(); g.S.mode = "capture"; g.set_process(true)
func salvo() -> void: # rockets of launchers: how long they load, small triangles
	var W: Dictionary = g.W; var bad := []; var T := {law = 10, rpg69 = 10, rpg7 = 10, jav = 12, hj12 = 12, kornet = 12, tow_a = 24, hj73_a = 22, mal_a = 22, tow2_a = 22, hj8_a = 20, kor_a = 24, jav_v = 22, hj73 = 22, korn_v = 36, refl = 25, gmlrs = 20, phl = 24, tornado = 30, m26 = 32, r122c = 46, grad = 46, atacms = 50, fd480 = 58, isk = 56}
	for k in T: if W[k].rel != T[k]: bad.append([k, W[k].rel])
	ok("slower loading", bad.is_empty(), str(bad)); bad = []; T = {tow2p = 13, hj8p = 12, kornp = 14, m26p = 26, r122p = 40, gradp = 40, tow = 24, hj8 = 24, shturm = 24, hellfire = 20, akd10 = 20, vikhr = 20, dti302 = 75, acc160 = 26, extra306 = 65, phl300 = 42, rm122 = 22}
	for k in T: if W[k].rel != T[k]: bad.append([k, W[k].rel])
	ok("posts, helicopters and the local launchers as before", bad.is_empty(), str(bad))
	ok("small triangles for rockets of launchers only", ["gmlrs", "phl", "tornado", "m26", "r122c", "grad", "m26p", "phl300", "rm122"].all(func(k): return g.alm.salvo(W[k])) and not ["atacms", "fd480", "isk", "toma", "kalibr", "harp", "law", "rpg7", "hydra", "s8", "hellfire", "jav", "mk82", "stinger"].any(func(k): return W.has(k) and g.alm.salvo(W[k]))); await _salvo_pics()
func _salvo_pics() -> void: # a salvo of both sides, a cruise missile and a ballistic one, on the maps and in the 3D view
	var w: Vector2 = await _range_(); var C = g.cmd; g.still = true
	for t in 2: for k in 12: # Blue's fly south, Red's north, 60 m to 250 m apart like those of a real salvo
		var z := (-1.0 if t else 1.0) * (1500.0 - k * 210); var p: Dictionary = g._proj(g.W.gmlrs, null, t, Vector3(-900.0 + t * 1800 + (k % 3) * 45, 700 + k * 25, z), Vector3(0, -60, -760.0 if t == 0 else 760.0), "missile", 200); p.tpt = Vector3(p.pos.x, 0, z + (-9000 if t == 0 else 9000)); p.age = 20.0; p.seen = g.match_t + 1e6; p.since = 0.0; p.trail = false
	for q in [["kalibr", 1, Vector3(300, 300, 1200)], ["atacms", 1, Vector3(-300, 1500, 1500)], ["toma", 0, Vector3(0, 400, -600)]]: var p: Dictionary = g._proj(g.W[q[0]], null, q[1], q[2], Vector3(0, -20, 250), "missile", 200); p.tpt = Vector3(q[2].x, 0, 6000); p.age = 60.0; p.seen = g.match_t + 1e6; p.since = 0.0
	g.set_process(true); C.look(w.x, w.y + 200, 1500.0); C.yaw = PI; C.pitch = -.3; C.vc = w; C.vspan = 14000.0; await frames(50); await snap("salvo_3d"); C.set_big(true); C.vc = w; C.vspan = 14000.0; await frames(30); await snap("salvo_map"); C.set_big(false); g.projs.clear(); g.still = false; g.set_process(false)
func riders() -> void: # how many soldiers ride in a new transport: "Soldiers on board" on the deploy page and in the respawn window, see transport.gd
	g.S.size = 1; g.S.role = "command"; g.S.mode = "capture"; g.S.prog = true; g.S.start = 30; g.S.fb = "mix"; g.S.fr = "ru"; g.S.side = "th"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.S.size = 64; g.S.start = 30; var C = g.cmd; var T = g.tr; var Y = g.yard; var A = g.hud.army; var S := ["hmv", "apc", "uh60"]
	C.set_auto(0); C.reinf = false; g.tech.auto[1] = false; g.fort.auto[1] = false; g.set_process(false); T.men.clear()
	var gone := func(u: Ent) -> void:
		for c in u.cargo: c.in_v = null; c.alive = false; c.node.queue_free()
		u.cargo = []; u.alive = false; u.node.queue_free(); g.ents = g.ents.filter(func(e): return e.alive or not e.unit); g.live = g.live.filter(func(e): return e.alive)
	var first := func(ty: String) -> Dictionary: return C.starts(ty)[0]
	# every transport of the three arsenals and both generations: nobody, three and a full one, deployed at once
	var bad := []; var many := 0
	for gen in 2: for f in g.FACS:
		for id in ["uh601"] if gen == 0 else ["hmv2", "apc2", "uh602"]: g.tech.give(0, id, f)
		g.view[0] = f
		for ty in S:
			if g.tech.gen(0, ty) != gen: continue
			var most: int = T.most(ty); if T.wanted(ty) != mini(T.squad_size(ty), most): bad.append("%s %s starts with %d" % [f, ty, T.wanted(ty)])
			for n in [0, 3, most]:
				T.choose(ty, n); g.sup[0] = 200.0; var u: Ent = C.buy(ty, first.call(ty)); many += 1
				if u == null or u.fac != f or u.gen != gen or u.cargo.size() != n or u.men != n or absf(200 - g.tech.price(0, ty) - n * g.tech.price(0, "inf") - g.sup[0]) > .1 or T.lack != "": bad.append("%s %s %d: %d on board, supply %.0f, %s" % [f, ty, n, u.cargo.size() if u else -1, g.sup[0], g.hud.msg_s])
				if u != null: gone.call(u)
			T.men.erase(ty)
	ok("0, 3 and all seats in every transport, each soldier paid", bad.is_empty() and many == 45, "%d bought %s" % [many, bad]); T.choose("hmv", 99); ok("never more than the seats", T.wanted("hmv") == T.most("hmv") and T.most("hmv") == 4); T.choose("hmv", -5); ok("nor less than none", T.wanted("hmv") == 0); T.men.clear()
	# too little supply, and the unit limit
	g.view[0] = "us"; T.choose("apc", 8); g.sup[0] = g.tech.price(0, "apc") + 3.0; var few: Ent = C.buy("apc", first.call("apc")); ok("too little supply: says how many got in", few.cargo.size() == 3 and "3 of 8 soldiers got in, no supply left" in g.hud.msg_s, g.hud.msg_s); gone.call(few)
	g.S.prog = false; g.S.size = T.team_count(0) + 3; g.sup[0] = 200.0; few = C.buy("apc", first.call("apc")); ok("unit limit: says so too", few.cargo.size() == 2 and "2 of 8 soldiers got in, unit limit reached" in g.hud.msg_s and absf(200 - g.tech.price(0, "apc") - 2 - g.sup[0]) < .1, g.hud.msg_s); gone.call(few); g.S.size = 64; g.S.prog = true
	# the row on the deploy page
	T.men.clear(); g.sup[0] = 200.0; g.set_process(true); g.still = true; A.toggle("new"); A.pick = "apc"; A._refresh(); await frames(6); var click := func(b: Button) -> void: for down in [true, false]: mouse(b.get_global_rect().get_center() if b.scale == Vector2.ONE and A.box.scale == Vector2.ONE else b.get_global_transform() * (b.size / 2), 1, down)
	ok("a full APC to begin with, no more fit in", A.crew.visible and A.men.n.text == "8 of 8" and A.men.more.disabled and A.men.cost.text == "+8 supply", "%s %s" % [A.men.n.text, A.men.cost.text]); for i in 3: click.call(A.men.less); await frames(3)
	A._refresh(); ok("minus takes one off", T.wanted("apc") == 5 and A.men.n.text == "5 of 8" and A.men.cost.text == "+5 supply", A.men.n.text); click.call(A.men.more); await frames(3); A._refresh(); ok("plus adds one", T.wanted("apc") == 6, A.men.n.text); await frames(6); await snap("riders_page_apc"); ok("the page fits", Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_global_rect()), str(A.box.get_global_rect()))
	A.pick = "hmv"; A._refresh(); await frames(3); ok("each type has its own number", A.men.n.text == "3 of 4", A.men.n.text); for i in 4: click.call(A.men.less); await frames(2)
	A._refresh(); ok("down to none", T.wanted("hmv") == 0 and A.men.less.disabled, A.men.n.text); await frames(4); await snap("riders_page_truck"); A.pick = "tank"; A._refresh(); await frames(4); ok("nothing for a tank", not A.crew.visible); await snap("riders_page_tank")
	g.tech.give(0, "rds2", "us"); g.tech.give(0, "atg1", "us"); A.pick = "uh60"; A._refresh(); await frames(4); await snap("riders_page_heli"); A.pick = "hmv"; A._refresh(); await frames(4); await snap("riders_page_all"); ok("and with radar and missile", A.box.size.y < 960 and Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_global_rect()) and A.crew.get_global_rect().end.x <= A.map.get_global_rect().position.x, str(A.crew.get_global_rect()))
	var win: Window = get_window(); var was_ := [win.mode, win.size]; var small := func(on: bool) -> void:
		if on: win.mode = Window.MODE_WINDOWED; win.size = Vector2i(1280, 720)
		else: win.size = was_[1]; win.mode = was_[0]
	small.call(true); await frames(12); A._fit(); await frames(8); ok("in a small window too", Rect2(Vector2.ZERO, g.hud.size).encloses(A.box.get_global_rect()), "%s in %s, window %s" % [A.box.get_global_rect(), g.hud.size, win.size]); await snap("riders_small_page"); small.call(false); await frames(12); A._fit()
	T.choose("apc", 8); g.sup[0] = g.tech.price(0, "apc") + 3.0; A.pick = "apc"; A._refresh(); A._deploy(A._at(Vector2(first.call("apc").x, first.call("apc").z))); A._refresh(); await frames(4); ok("the page says how many got in", "3 of 8 soldiers" in A.hint.text and g.hud.font.get_string_size(A.hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x < A.hint.size.x, A.hint.text); await snap("riders_page_few"); A.close(); g.still = false; g.set_process(false); if A.last != null: gone.call(A.last)
	# built first: what was chosen with the order counts, and from the reserve
	Y.quick = false; bad = []; var born := func(ty: String) -> Array: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 0 and e.type == ty)
	for ty in S:
		for n in [0, 3, T.most(ty)]:
			g.sup[0] = 400.0; T.choose(ty, n); C.buy(ty, first.call(ty)); T.choose(ty, 1); if not C.queued: bad.append("%s was not ordered" % ty)
			for i in 80: if born.call(ty).is_empty(): await sim(1)
			var U: Array = born.call(ty); if U.size() != 1 or U[0].cargo.size() != n: bad.append("%s %d, built: %s" % [ty, n, U.map(func(u): return u.cargo.size())])
			for u in U: gone.call(u)
			# the reserve replaces a loss by itself
			T.choose(ty, n); C.reserve(ty); T.choose(ty, 1); await sim(Y.TIME[ty] + 1.5); if Y.held(0, ty) != 1: bad.append("%s not in the reserve" % ty)
			var lost_: Ent = g.make_unit(ty, 0, Map.local(first.call(ty).x, first.call(ty).z, 0), 0); g.kill(lost_, null); await sim(3); U = born.call(ty); if U.size() != 1 or U[0].cargo.size() != n: bad.append("%s %d, replaces a loss: %s" % [ty, n, U.map(func(u): return u.cargo.size())])
			for u in U: gone.call(u)
			# and by hand: the number that the page shows now
			C.reserve(ty); await sim(Y.TIME[ty] + 1.5); T.choose(ty, n); var r: Ent = C.buy(ty, first.call(ty)); if r == null or C.queued or r.cargo.size() != n: bad.append("%s %d, by hand from the reserve: %s" % [ty, n, g.hud.msg_s])
			if r != null: gone.call(r)
			g.wr.clear()
	ok("0, 3 and all seats, built and from the reserve", bad.is_empty(), str(bad))
	T.choose("apc", 8); g.sup[0] = g.tech.price(0, "apc") + 1.0; C.buy("apc", first.call("apc")); g.sup[0] = 0.0; g.hud.feeds.clear(); for i in 60: if born.call("apc").is_empty(): g.sup[0] = 2.2; await sim(1)
	var said: Array = g.hud.feeds.filter(func(q): return q != null).map(func(q): return q[0]); few = born.call("apc")[0]; ok("too little supply when it is ready: a message", few.cargo.size() < 8 and said.any(func(s): return "%d of 8 soldiers got in, no supply left" % few.cargo.size() in s), str(said)); gone.call(few)
	# the modern one that replaces an old transport takes the same number
	Y.quick = true; g.sup[0] = 100.0; var old_: Ent = g.make_unit("hmv", 0, Map.local(first.call("hmv").x, first.call("hmv").z, 0), 0, false, 0, "us"); old_.pos.y = Map.gh(old_.pos); old_.men = 2; g.live.append(old_); var up_: String = g.ros.upgrade([old_]); await sim(3); var U2: Array = born.call("hmv"); ok("an upgrade keeps the number", U2.size() == 1 and U2[0].gen == 1 and U2[0].cargo.size() == 2, up_); for u in U2: gone.call(u)
	Y.quick = false
	# the AI and what comes by itself keep the usual number
	T.choose("uh60", 1); g.sup = [400.0, 400.0]; Y.begin(1, "uh60", "ru", "mix", false, g.ext.mark(1, false)); Y.begin(0, "uh60", "us", "mix", false, g.ext.mark(0, false)); await sim(37)
	var N: Array = [0, 1].map(func(t): return g.ents.filter(func(e): return e.unit and e.alive and e.team == t and e.type == "uh60").map(func(e): return e.cargo.size())); ok("Red and automatic reinforcements: 7 as before", N == [[7], [7]], str(N)); for e in g.ents.filter(func(e): return e.unit and e.alive and e.type == "uh60"): gone.call(e)
	# saved: the choice, the unit, an order and the reserve
	Y.quick = true; g.sup[0] = 400.0; T.choose("uh60", 4); var h: Ent = C.buy("uh60", first.call("uh60")); Y.quick = false; T.choose("apc", 5); C.reserve("apc"); await sim(21.5); T.choose("hmv", 2); C.buy("hmv", first.call("hmv")); T.choose("hmv", 0); ok("before saving", h.cargo.size() == 4 and Y.held(0, "apc") == 1 and Y.coming(0, "hmv") == 1)
	var slot := "test_riders%d" % OS.get_process_id(); var file: Dictionary = g.save.pack(); var put := func(d: Dictionary) -> void: var o := FileAccess.open(g.save.path(slot), FileAccess.WRITE); o.store_var(d); o.close()
	put.call(file); T.men = {uh60 = 9}; g.save.load_game(slot); g.set_process(false); C = g.cmd; var hs: Array = born.call("uh60"); ok("the choice is back after loading", T.wanted("uh60") == 4 and T.wanted("apc") == 5 and T.wanted("hmv") == 0, str(T.men)); ok("so are the helicopter, the order and the reserve", hs.size() == 1 and hs[0].men == 4 and hs[0].cargo.size() == 4 and Y.jobs[0][0].men == 2 and Y.stock[0][0].men == 5)
	g.sup[0] = 400.0; await sim(16); ok("the order is finished with two on board", born.call("hmv").size() == 1 and born.call("hmv")[0].cargo.size() == 2, str(born.call("hmv").map(func(e): return e.cargo.size()))); g.kill(g.make_unit("apc", 0, Map.local(first.call("apc").x, first.call("apc").z, 0), 0), null); await sim(3); ok("the reserve sends one with five", born.call("apc").size() == 1 and born.call("apc")[0].cargo.size() == 5, str(born.call("apc").map(func(e): return e.cargo.size())))
	file = file.duplicate(true); file.erase("men"); for q in file.ents: if q is Dictionary: q.erase("men") # as an older version wrote it
	for L in file.yard.jobs + file.yard.stock: for q in L: q.erase("men")
	put.call(file); g.save.load_game(slot); g.set_process(false); C = g.cmd; DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save.path(slot))); hs = born.call("uh60"); g.sup[0] = 400.0; await sim(16); ok("an older save still loads, with the usual numbers", hs.size() == 1 and hs[0].men == -1 and hs[0].cargo.size() == 4 and born.call("hmv").size() == 1 and born.call("hmv")[0].cargo.size() == 3, str(born.call("hmv").map(func(e): return e.cargo.size())))
	# a helicopter that fetches soldiers by itself
	C.set_auto(1); Y.jobs = [[], []]; Y.stock = [[], []]; for q in [[4, 4], [-1, 7], [0, 0]]:
		for e in g.ents.filter(func(e): return e.unit and e.alive and e.team == 0): gone.call(e)
		var B: Dictionary = g.sites[0].filter(func(b): return b.structs.any(func(e): return e.type == "depot"))[0]; g._origin(B.x, B.z); h = g.make_unit("uh60", 0, Map.local(B.x, B.z, Map.height(B.x, B.z) + 40), 0); h.men = q[0]; h.rtb = true; h.hp = 1e7; g.live.append(h); g.sup[0] = 200.0; var top := 0
		for i in 150: await sim(1); top = maxi(top, h.cargo.size()); if top > 0: break
		ok("it fetches %d" % q[1] if q[0] != 0 else "with 0 it waits at its base", top == q[1] and (q[0] != 0 or h.pos.y - Map.ghw(h.pos) < 5 and "Waiting at its base" in C.doing(h)[0]), "%d, %s, supply %.0f" % [top, C.doing(h)[0], g.sup[0]])
	Y.quick = true; T.men.clear()
	# as one unit: the respawn window
	g.S.prog = false; g.S.size = 64; g.S.role = "fight"; g.S.fb = "us"; g.start(); await frames(6); g.set_process(true); g.hud.show_spawn(); await frames(6); var box := func(s: String) -> OptionButton:
		for b in g.hud.kit_row.get_children(): if b is OptionButton and b.text.begins_with(s): return b
		return null
	var names := [["hmv", "Truck", 4], ["apc", "APC", 8], ["uh60", "Heli", 10]]; ok("the respawn window asks for truck, APC and helicopter", names.all(func(q): return box.call(q[1]) != null and box.call(q[1]).item_count == q[2] + 1), str(g.hud.kit_row.get_children().map(func(b): return b.text)))
	ok("it fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_global_rect()), str(g.hud.spawn_box.get_global_rect())); await snap("riders_spawn"); var pop: OptionButton = box.call("Heli"); pop.show_popup(); await frames(4); await snap("riders_spawn_open"); pop.get_popup().hide(); bad = []
	for q in names: for n in [0, 3, q[2]]:
		g.spawn_sel = first.call(q[0]); g.hud._kit_row(); var b: OptionButton = box.call(q[1]); b.select(n); b.item_selected.emit(n); g.deploy(q[0]); if g.player == null or g.player.type != q[0] or g.player.cargo.size() != n: bad.append("%s %d: %s" % [q[0], n, g.player.cargo.size() if g.player else -1])
		await frames(2); if n == 3: await snap("riders_play_" + q[0])
		g.redeploy(); quiet(); g.S.size = 64; await frames(2) # else the soldiers who got out fill the army
	ok("0, 3 and all seats when the player takes one", bad.is_empty(), str(bad)); ok("the window remembers", T.men == {hmv = 4, apc = 8, uh60 = 10}, str(T.men))
	g.S.prog = true; g.start(); await frames(6); for id in ["hmv2", "apc2", "uh601", "uh602", "rds2", "atg1", "jet1", "jet2", "bomber1", "bomber2", "ship1", "ship2", "cas1", "cas2", "lfgt2", "hfgt2", "sbomb2", "spg2", "gsh2"]: g.tech.give(0, id)
	g.hud.show_spawn(); await frames(8); ok("it fits with everything researched", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_global_rect()), "%s, %d choices, scale %.2f" % [g.hud.spawn_box.get_global_rect(), g.hud.kit_row.get_child_count(), g.hud.spawn_box.scale.x]); await snap("riders_spawn_all")
	small.call(true); await frames(12); g.hud.show_spawn(); await frames(8); ok("the respawn window in a small window", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.spawn_box.get_global_rect()), "%s in %s" % [g.hud.spawn_box.get_global_rect(), g.hud.size]); await snap("riders_small_spawn"); small.call(false); await frames(8)
	g.tech.pts = 99.0; g.sup[0] = 2.0; g.spawn_sel = first.call("apc"); g.deploy("apc"); ok("too little supply as one unit", g.player.cargo.size() == 2 and "2 of 8 soldiers got in, no supply left" in g.hud.msg_s, g.hud.msg_s); await frames(3); await snap("riders_play_few"); T.men.clear(); g.S.prog = false
func fast() -> void: # the remembered places and heights (setting "fast") give the same answers as asking every time
	g.hud.menu.hide(); g.S.prog = false; g.S.size = 128; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; seed(5); g.start(); await frames(5); g.cmd.set_auto(2); g.set_process(false); g.opt.v.fast = true
	for i in 900: g.step(.1); if i % 60 == 0: await frames(1)
	var diff := 0; var seen := 0; var all := 0
	for turn in 6:
		for i in 60: g.step(.05)
		await frames(1); g.big_t = 0.0; g._sort_big(.01); var R := []; var keep: Array = g.spotted.duplicate(); var con: Dictionary = g.fog.contacts.duplicate()
		for way in [true, false]: g.fast = way; g.spotted = [{}, {}]; for i in g.live.size() / 10 + 2: g._spot(0.0); if i == g.live.size() / 10 + 1: R.append(g.spotted)
		g.spotted = keep; g.fog.contacts = con; g.fast = true
		for t in 2:
			for e in g.live: if e.unit and e.team == t: all += 1; var a: bool = R[0][1 - t].has(e); var b: bool = R[1][1 - t].has(e); seen += int(b); diff += int(a != b)
	ok("the same units are seen", diff == 0 and seen > 20, "%d of %d seen, %d different" % [seen, all, diff])
	var off := 0; var n := 0; for u in g.live: if u.dom == "ground" and u.kin != "inf" and u.fall.is_empty() and u.ride == null: n += 1; off += int(absf(u.pos.y - Map.stand(u.pos, .9)) > .6)
	ok("vehicles stand on the ground", off == 0 and n > 30, "%d of %d not" % [off, n])
func aam() -> void: # low and slow cruise missiles, planes that shoot down missiles (scripts/aam.gd), planes that climb on a long way. Cases 0 to 5 can run at the same time
	var C := _case()
	for i in 6: if C in [-1, i]: await [_aam_low, _aam_ai, _aam_self, _aam_lock, _aam_climb, _aam_pilot][i].call()
func _aam_low() -> void: # --case=0: speed and height of cruise missiles, stealth
	for q in [["toma", 250], ["toma_s", 250], ["cj10_t", 250], ["kal_s", 265], ["jassm", 290], ["lrasm", 305], ["kh101", 250]]: ok(q[0] + " is slower than sound", g.W[q[0]].spd == q[1] and g.W[q[0]].spd < 320, "%d km/h" % (g.W[q[0]].spd * 3.6))
	var w := await _range_(); var n := 0; var all := []
	for d in [12000.0, 30000.0, 60000.0]:
		var a := 0.0; while a < TAU and Map.cell(w.x + sin(a) * d, w.y + cos(a) * d) & 16 == 0: a += .2
		var to := Map.local(w.x + sin(a) * d, w.y + cos(a) * d); to.y = Map.ghw(to); var o: Dictionary = g._proj(g.W.toma_s, null, 0, Vector3(0, Map.gh(Vector3.ZERO) + 3, 0), Vector3(0, 45, 0), "missile", 900); o.mx = o.w.spd; o.spd = 45.0; o.loft = .12; o.tpt = to; o.tip = true; var L := []
		while g._step_proj(o, .05): L.append(o.pos.y - maxf(0, Map.gh(o.pos)))
		L.sort(); ok("%d km: low all the way" % (d / 1000), L[L.size() / 2] < 160 and L[-1] < 700, "%.0f m in the middle, %.0f at most" % [L[L.size() / 2], L[-1]]); ok("and it hits", o.pos.distance_to(to) < 5, "%.1f m" % o.pos.distance_to(to)); g._free_proj(o); g.projs.erase(o)
	var e := _place("rdn", "us", w + Vector2(100, 0)); e.radar = false; var far := {}
	for k in ["toma", "jassm"]: # how far away the radar finds it, on level ground and so high that no hill is in the way
		for d in range(34, 2, -1): var p := _cruise(0.0, d * 1000.0, Vector3.ZERO, g.W[k]); p.pos.y += 900; g.alm._eyes(); var hit: bool = g.alm._look(p, 0); g._free_proj(p); g.projs.erase(p); if hit: far[k] = d; break
	ok("radars find a stealthy one later", far.jassm < far.toma * .55, str(far))
func _pair(ty: String, t: int, at: Vector3, to: Vector3, f := "us", kit := "mix") -> Ent: # a plane in the air
	var u: Ent = g.make_unit(ty, t, at, 0.0, false, 1, f, kit); u.extra = true; g.ops.lift(u, at.y); u.pos = at; u.fwd = to.normalized(); u.speed = u.d.spd; u.vel = u.fwd * u.speed; g.ops.fill(u); u.rest = 0.0; g.live.append(u); return u
func _aam_ai() -> void: # --case=1: an AI fighter against cruise missiles
	var w := await _range_(); var got := 0; var runs := 8; var used := 0; var secs := 0.0; g.cmd.set_auto(1)
	for r in runs:
		var to := Vector3(0, Map.gh(Vector3.ZERO), 0); var u := _pair("lfgt", 0, Vector3(3000 * sin(r), 4000, 3000), Vector3(0, 0, 1)); var p := _cruise(r * .1 - .4, 32000.0, to); p.seen = 1e9; p.since = 0.0; var a0: int = g.ops.left(u, g.aam.arm(u)); var s := 0.0
		while s < 130 and not p.dead and not p.gone: g.step(.05); s += .05; p.seen = 1e9
		if p.dead and p.pos.distance_to(to) > 60: got += 1
		used += a0 - maxi(0, g.ops.left(u, 3)); secs += s; g.kill(u, null, true); g.projs.clear(); await frames(1)
	ok("a fighter stops most single cruise missiles", got >= runs - 2, "%d of %d, %d missiles, %.0f s" % [got, runs, used, secs / runs])
	var u := _pair("lfgt", 0, Vector3(0, 4000, 0), Vector3(0, 0, 1)); var i: int = g.aam.arm(u); u.res.fill(0); u.ammo[i] = g.aam.KEEP; var p := _cruise(0.0, 15000.0, Vector3(0, 100, -9000)); p.seen = 1e9; p.since = 0.0
	for k in 60: g.step(.05)
	ok("it keeps two for aircraft", u.ammo[i] == g.aam.KEEP); u.ammo[i] = 4; p.seen = -1.0; p.since = 0.0; p.pos = u.pos - u.fwd * 9000; g.aam.t = 0.0; g.aam.update(.05); ok("nobody saw it, it is behind: nothing", not g.alm.seen(p) and p.get("shot_at", 0) == 0)
	p.pos = u.pos + u.fwd * 9000 - Vector3(0, 2500, 0); g.aam.t = 0.0; g.aam.update(.05); ok("in front its own radar finds it", g.alm.seen(p) and p.get("shot_at", 0) == 1)
	var h: Dictionary = g.projs[-1]; ok("a real AIM-120 flies", h.has("hunt") and h.w.key == "aim120" and h.tgt == null and h.mx <= h.w.spd)
	var v := _pair("cas", 0, Vector3(0, 4000, 900), Vector3(0, 0, 1)); ok("an A-10 cannot", g.aam.arm(v) < 0)
func _aam_self() -> void: # --case=2: missiles that come at the plane
	var w := await _range_(); var N := {front = [0, 0], tries = 0}; var runs := 60
	for r in runs:
		var u := _pair("lfgt", 0, Vector3(0, 5000, 0), Vector3(0, 0, 1)); u.flares = 0; u.d = u.d.duplicate(); u.d.ew = 0.0; var p: Dictionary = g._proj(g.W.r77, null, 1, u.pos + Vector3(0, 0, 13000), Vector3(0, 0, -400), "missile", 60); p.tgt = u; p.mx = p.w.spd; p.spd = 400.0; var s := 0.0
		while s < 30 and not p.dead and not p.gone and u.alive: g.step(.05); s += .05
		N.front[0] += 1; if p.get("tried", false): N.tries += 1
		if p.dead and u.alive and p.tgt == u: N.front[1] += 1
		if u.alive: g.kill(u, null, true)
		g.projs.clear(); if r % 5 == 0: await frames(1)
	ok("a pilot tries it", N.tries > runs * .6, str(N)); ok("and it works now and then, not often", N.front[1] >= 2 and N.front[1] < runs * .35, "%d of %d stopped" % [N.front[1], runs])
	var u := _pair("lfgt", 0, Vector3(0, 5000, 0), Vector3(0, 0, 1)); var p: Dictionary = g._proj(g.W.r77, null, 1, u.pos - Vector3(0, 0, 9000), Vector3(0, 0, 900), "missile", 60); p.tgt = u; g.aam.t = 0.0; g.aam.update(.05); ok("not at one from behind", not p.has("tried"))
func _aam_lock() -> void: # --case=3: the player locks missiles with Ctrl
	g.S.size = 1; g.S.role = "fight"; g.S.fb = "us"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(true); g.hud.show(); var u: Ent = await airborne("lfgt", 4000); g.set_process(false); var i: int = g.aam.arm(u); ok("the F-16 has a missile for it", i >= 0)
	var p := _cruise(0.0, 1.0, u.pos + u.fwd * 12000, g.W.kalibr); p.pos = u.pos + u.fwd * 12000 - Vector3(0, 1500, 0); p.tpt = u.pos - u.fwd * 60000; p.vel = -u.fwd * 250; p.seen = 1e9; g.cam_dir = (p.pos - g.cam.position).normalized()
	g.pil.key(); ok("Ctrl locks a cruise missile", g.aam.pin != null and is_same(g.aam.pin, p) and g.pil.pin == null, g.hud.msg_s); g.match_t += 1.0; p.seen = 1e9; ok("ready", g.aam.why(u, u.w[i]) == "", g.aam.why(u, u.w[i])); g.set_process(true); g.still = true; await frames(4); await snap("aam_lock"); g.still = false; g.set_process(false)
	var a0 := u.ammo[i]; ok("the button fires at it", g.aam.takes(u, i) and u.ammo[i] == a0 - 1 and is_same(g.projs[-1].itgt, p)); ok("T can follow it", g.my_shots().any(func(q): return is_same(q, g.projs[-1]))); u.cool[i] = 0.0; g.aam.takes(u, i); ok("one at a time", u.ammo[i] == a0 - 1); g.shot = null
	var h: Dictionary = g.projs[-1]; var s := 0.0
	while s < 40 and not h.gone and not p.dead and g._step_proj(h, .05): s += .05; p.pos += p.vel * .05
	ok("it gets there", h.pck < 400 or p.dead, "%.0f s, %s" % [s, "shot down" if p.dead else "missed"]); g.projs.clear(); g.aam.update(.05); ok("the lock ends with it", g.aam.pin == null or not p.dead); g.aam.pin = null
	var m: Dictionary = g._proj(g.W.r77, null, 1, u.pos + u.fwd * 8000, -u.fwd * 900, "missile", 60); m.tgt = u; g.cam_dir = u.fwd; ok("the warning names Ctrl", g.aam.helps(u)); g.pil.key(); ok("Ctrl locks one that comes at me", g.aam.pin != null and is_same(g.aam.pin, m)); g.pil.key(); ok("again lets go", g.aam.pin == null)
	m.seen = -1.0; m.tgt = null; ok("a missile nobody sees cannot be locked", not g.aam.key())
	var e := _foe("lfgt", Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); e.pos = u.pos + u.fwd * 9000; g.spotted[0][e] = 1e9; g.cam_dir = (e.center() - g.cam.position).normalized(); g.pil.key(); ok("aircraft as before", g.pil.pin == e and g.aam.pin == null)
func _aam_climb() -> void: # --case=4: AI planes with a target far away climb, get fast up there, and strike from there or come down
	var w := await _range_(); for s in g.sites[1]: for e in s.structs: if e.aux: g.kill(e, null)
	var B: Array = []; for s in g.sites[1]: for e in s.structs: if e.alive and not e.aux and g.rep.works(e, true): B.append(e)
	var T: Ent = B[0]; for q in ["lfgt", "sbomb", "sbomb bomb"]: # the first two with guided bombs, the last one with forty that are not
		var at := Vector2(T.pos.x + Map.ox, T.pos.z + Map.oz); var from := at; for a in 40: var p := at + Vector2.from_angle(a * .5) * 120000; if Map.in_bounds(Map.local(p.x, p.y)) and Map.cell(p.x, p.y) & 16: from = p; break
		var u := _pair(q.get_slice(" ", 0), 0, Map.local(from.x, from.y, 1200), T.pos - Map.local(from.x, from.y), "us", q.get_slice(" ", 1) if " " in q else "mix")
		var guided: bool = u.w.any(g.bmb.guided); var mm := 0.0; u.ord = g.tr.order_at(at.x, at.y, T); var top := 0.0; var v := 0.0; var s := 0.0; var fired := [-1.0, 0.0]; var hp := T.hp; var row := []
		while s < 520 and u.alive and fired[0] < 0:
			g.step(.1); s += .1; top = maxf(top, u.pos.y); v = maxf(v, u.speed); mm = maxf(mm, g.mach(u)); T.hp = hp
			for p in g.projs: if p.owner == u and p.w.k in ["bomb", "missile", "bullet"] and p.tgt == null or p.owner == u and p.tgt == T: fired = [u.pos.distance_to(T.pos), u.pos.y]
			if roundi(s * 10) % 200 == 0: row.append("%.1f km %d" % [u.pos.y / 1000, u.speed * 3.6]); await frames(1)
		ok(u.d.n + (" with guided bombs climbs to their height, faster than sound" if guided else " climbs and gets fast"), top > g.bmb.height(u) * .95 and mm > 1 if guided else top > g.awy.cruise(u) + 1500 and v / g.sound(top) > u.d.fly.mach * .9, "%.0f m, Mach %.2f" % [top, mm]); ok("and attacks", fired[0] > 0, "from %.1f km away, %.0f m high, after %.0f s · every 20 s: %s" % [fired[0] / 1000, fired[1], s, ", ".join(row)]); g.kill(u, null, true); g.projs.clear()
func _aam_pilot() -> void: # --case=5: the player's autopilot does the same on a long way
	g.S.size = 1; g.S.role = "fight"; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.set_process(true); var u: Ent = await airborne("lfgt", 900); var to := Vector2.ZERO; for k in 63: # a place in our own country, 125 km away
		var q := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz) + Vector2.from_angle(k * .1) * 125000; var L := Map.local(q.x, q.y); if Map.in_bounds(L) and Map.in_bounds(L + (L - u.pos).normalized() * 20000) and Map.cell(q.x, q.y) & 16 and not g.city.shut(u, L): to = q; break
	g.guide.put(to.x, to.y); await tap(KEY_K); g.set_process(false); ok("K on a long way: high and fast", g.pil.hold.get("fast", false) and g.pil.hold.alt > g.awy.cruise(u) + 1500, g.hud.msg_s)
	var v := 0.0; var top := 0.0; var s := 0.0; while s < 400 and u.alive and g.pil.hold.get("fast", false): g.step(.05); s += .05; v = maxf(v, u.speed); top = maxf(top, u.pos.y); if roundi(s * 20) % 200 == 0: await frames(1)
	var left := Vector2(g.guide.mark.x - u.pos.x - Map.ox, g.guide.mark.z - u.pos.z - Map.oz).length(); ok("fast up there", v > u.d.maxSpd * 1.2, "Mach %.2f at %.0f m" % [v / g.sound(top), top]); ok("it brakes in time", left > 20000 and left < 90000, "%.0f km left after %.0f s" % [left / 1000, s])
	s = 0.0; while s < 150 and Vector2(g.guide.mark.x - u.pos.x - Map.ox, g.guide.mark.z - u.pos.z - Map.oz).length() > 4000: g.step(.05); s += .05; if roundi(s * 20) % 200 == 0: await frames(1)
	ok("and is down at its cruising height when it gets there", u.alive and u.pos.y < g.awy.cruise(u) + 1000 and u.speed < u.d.maxSpd * 1.2, "%.0f m, %.0f km/h of %.0f, after %.0f s" % [u.pos.y, u.speed * 3.6, u.d.maxSpd * 3.6, s])
	g.redeploy(); await frames(2); g.set_process(true); u = await airborne("lfgt", 900); g.guide.put(u.pos.x + Map.ox - 20000, u.pos.z + Map.oz); await tap(KEY_K); ok("a short way as before", not g.pil.hold.get("fast", false))

func stepperf() -> void: # milliseconds of the rules alone in a large battle, 5 minutes in: --size=, --every, --slow, --air (distant aircraft every step and every third one, in turn). --two with a second commander, --steps= steps measured, --warm= steps of 0.1 s before that
	var n := 400; var warm := 3000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--steps="): n = int(a.substr(8))
		elif a.begins_with("--warm="): warm = int(a.substr(7))
	g.hud.menu.hide(); g.S.prog = false; g.S.size = big; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.hq.two = "--two" in OS.get_cmdline_user_args(); seed(5); g.start(); await frames(5); g.cmd.set_auto(2); if g.hq.two: g.hq.as_(1, g.cmd.set_auto.bind(2))
	g.set_process(false)
	for i in warm: g.step(.1); if i % 100 == 0: await frames(1)
	var f := []; if g.has_method("m_"): g.set("T_", {})
	var both := "--both" in OS.get_cmdline_user_args(); var cpp := "--cpp" in OS.get_cmdline_user_args(); var PF = get_node_or_null("/root/Prof"); if PF: PF.on = true # tools/profile_gd.py
	var air := "--air" in OS.get_cmdline_user_args(); var two := [[], []] # --both: the two ways in turn, in the same battle; --cpp: C++ and GDScript in turn
	for i in n:
		if both: g.opt.v.fast = i / 20 % 2 == 0
		if cpp: Native.use(i / 20 % 2 == 0)
		if air: g.away = {heli = 6000.0, jet = 15000.0} if i / 20 % 2 == 0 else {heli = 1e9, jet = 1e9}
		if i % 20 == 0: g.big_t = 0.0; await frames(1)
		var a := Time.get_ticks_usec(); g.step(.025); a = Time.get_ticks_usec() - a; f.append(a); two[i / 20 % 2].append(a)
	if air: print("SIM %d aircraft of %d far off" % [g.live.filter(func(u): return u.dom in ["heli", "jet"] and g.far_off(u)).size() if g.away.heli < 1e8 else -1, g.live.filter(func(u): return u.dom in ["heli", "jet"]).size()])
	if PF: PF.on = false; var PK: Array = PF.T.keys(); PK.sort_custom(func(a, b): return PF.T[a][0] > PF.T[b][0]); for k in PK: print("PROF %-24s self %8.3f ms  all %8.3f ms  calls %8.1f" % [k, PF.T[k][0] / 1000.0 / n, PF.T[k][1] / 1000.0 / n, float(PF.T[k][2]) / n])
	if both or air or cpp: for i in 2: print("SIM %s: %.2f ms" % [["C++" if cpp else "fast", "as before"][i], two[i].reduce(func(x, y): return x + y, 0) / 1000.0 / two[i].size()])
	var sum: int = f.reduce(func(a, b): return a + b, 0); f.sort(); print("SIM step %d per side: %.2f ms on average, middle %.2f, 1 of 100 over %.1f, %d alive, %d projectiles" % [big, sum / 1000.0 / n, f[n / 2] / 1000.0, f[n * 99 / 100] / 1000.0, g.live.size(), g.projs.size()])
	if g.has_method("m_"): var K: Array = g.get("T_").keys(); K.sort_custom(func(a, b): return g.get("T_")[a] > g.get("T_")[b]); for k in K: print("SIM   %-14s %.3f" % [k, g.get("T_")[k] / 1000.0 / n])
	ok("measured", true)

# ---------------- the C++ library, scripts/native.gd, docs/CPP.md ----------------
func native() -> void: # the library loads, and every function in it gives the same answers as the GDScript beside it
	ok("the C++ library is loaded", Native.there()); print("SIM calculated in ", "C++" if Native.on() else "GDScript")
	var n := [0, false]; Native.join(func(on): n[0] += 1; n[1] = on); var w := Native.want; Native.use(not w); ok("the setting switches in a running game", n[0] == 2 and n[1] == (not w and Native.there())); Native.use(w); ok("and back", n[0] == 3 and n[1] == (w and Native.there()))
	var C := _case(); if C < 0 or C < 10: await native_map(C)
	if C < 0 or C >= 10: await native_units(C)
func _equal(n: int, f: Callable) -> String: # f(0) to f(n - 1) in C++ and in GDScript: "" when every answer is the same to the last bit
	var A := []; A.resize(n); Native.use(true); for i in n: A[i] = f.call(i)
	Native.use(false); var bad := 0; var s := ""
	for i in n:
		var b = f.call(i); if typeof(A[i]) == typeof(b) and A[i] == b: continue
		if bad == 0 and b is Array and A[i] is Array and b.size() == A[i].size(): for k in b.size(): if A[i][k] != b[k]: s = "number %d, part %d: C++ %s, GDScript %s" % [i, k, var_to_str(A[i][k]), var_to_str(b[k])]; break
		bad += 1; if s == "": s = "number %d: C++ %s, GDScript %s" % [i, var_to_str(A[i]).left(160), var_to_str(b).left(160)]
	Native.use(true); return s if bad == 0 else "%d of %d differ, %s" % [bad, n, s]
func _same(name: String, n: int, f: Callable) -> void: var s := _equal(n, f); ok("%s, %d times" % [name, n], s == "", s)
func _places(n: int, r: RandomNumberGenerator) -> Array: # x, z, x, z ...: everywhere on and outside the map, at rivers, bridges, bases, coasts and towns, on the corners of the cells
	var L := PackedFloat64Array(); var add := func(x: float, z: float) -> void: L.append(x); L.append(z)
	for i in n:
		match i % 8:
			0, 1: add.call(r.randf_range(-1.1, 1.1) * Map.hx, r.randf_range(-1.1 * Map.hz, 1.1 * Map.hs))
			2: var p: PackedFloat64Array = Map.riv[r.randi() % Map.riv.size()].p; var o := r.randi() % (p.size() / 4) * 4; add.call(p[o] + r.randfn(0, p[o + 2] + 5), p[o + 1] + r.randfn(0, p[o + 2] + 5))
			3: var B: Dictionary = Map.br[r.randi() % Map.br.size()]; var q: Vector2 = B.a + B.d * r.randf_range(-20, B.L + 20) + B.d.orthogonal() * r.randfn(0, B.w); add.call(q.x, q.y)
			4, 5: var Z: Array = Map.meta.ZONES[r.randi() % Map.meta.ZONES.size()]; add.call(Z[0] + r.randf_range(-1.1, 1.1) * (Z[2] + Z[5]), Z[1] + r.randf_range(-1.1, 1.1) * (Z[3] + Z[5]))
			6: add.call(roundf(r.randf_range(-1.02, 1.02) * Map.hx / 500) * 500 + [0.0, 1e-9, -1e-9][r.randi() % 3], roundf(r.randf_range(-1.02 * Map.hz, 1.02 * Map.hs) / 100) * 100)
			7: var P: Dictionary = g.points[r.randi() % g.points.size()]; add.call(P.x + r.randfn(0, 1500), P.z + r.randfn(0, 1500))
	for x in [-1e7, -Map.hx, Map.hx, 0.0, 1e7]: for z in [-1e7, -Map.hz, Map.hs, 0.0, 1e7]: for d in [-.5, 0.0, .5]: add.call(x + d, z + d)
	return [L, L.size() / 2]
func native_map(c: int) -> void: # cases 0 to 9: the ground, sf_map.cpp. Every function against its GDScript version
	if not Map.cpp: ok("the ground is calculated in C++", false); return
	ok("a difference would be found", _equal(3, func(i): return Map.cpp and i == 1).begins_with("1 of 3 differ, number 1"))
	for k in 7: if c in [-1, k]: await call(["_nat_ground", "_nat_bridges", "_nat_ways", "_nat_walls", "_nat_drive", "_nat_roads", "_nat_threads"][k])
	if c == 9: _nat_speed()
func _nat_spots(r: RandomNumberGenerator, n: int, wide: float) -> Array: # places in world metres with something in the way: bases, houses, woods, temples; the tiles around them are ready
	var K = g.col; var P := []; var S: Array = g.sites[0] + g.sites[1]; var T: Array = g.world.temple.by.keys(); var C: Array[Vector2] = []
	for i in 6: var s: Dictionary = S[i % S.size()]; C.append(Vector2(s.x, s.z)); var k: Vector2i = T[i * 7 % T.size()]; C.append(Vector2(k) * 500 + Vector2(250, 250)); var F: Dictionary = g.points[i * 9 % g.points.size()]; C.append(Vector2(F.x, F.z)); C.append(Vector2(F.x + 2500, F.z - 1800))
	for c in C: for i in range(-3, 3): for j in range(-3, 3): K.tile(Vector2i(floori(c.x / 500) + i, floori(c.y / 500) + j))
	for i in n:
		var c: Vector2 = C[i % C.size()]; var q := c + Vector2(r.randfn(0, wide), r.randfn(0, wide)).limit_length(900)
		if i % 3 > 0: # right beside something
			var k: Vector2i = K.at(q.x, q.y); var t = K.tile(k); if t.o.size() > 0: var o: int = r.randi() % (t.o.size() / 8) * 8; q = Vector2(k) * 500 + Vector2(t.o[o], t.o[o + 1]) + Vector2(r.randfn(0, 6), r.randfn(0, 6))
		if i % 3 == 2 and K.be.size() > 0 and i % 4 < 2: var b: int = r.randi() % K.be.size(); var e: Vector2 = Vector2(K.bo[b * 8], K.bo[b * 8 + 1]); c = e; q = e + Vector2(r.randfn(0, 25), r.randfn(0, 25)); K.tile(K.at(q.x, q.y))
		P.append([q, c])
	return P
func _nat_threads() -> void: # 6: other threads work out houses and walls (world.scenery, collide._build) while the main thread moves the origin, breaks bridges, drives, shoots and changes the setting
	g.hud.menu.hide(); g.start(); await frames(5); g.set_process(false); var r := RandomNumberGenerator.new(); r.seed = 17; var K := []; var none := PackedFloat32Array(); var full := func(t) -> Array: return [t.o, t.start, t.ids, t.nw]
	for i in 160: var P: Dictionary = g.points[i % g.points.size()]; var B: Dictionary = Map.br[r.randi() % Map.br.size()]; var q: Vector2 = Vector2(P.x, P.z) + Vector2(r.randfn(0, 2500), r.randfn(0, 2500)) if i % 2 else B.a + Vector2(r.randfn(0, 400), r.randfn(0, 400)); K.append(g.col.at(q.x, q.y))
	Native.use(false); var A := K.map(func(k): return full.call(g.col._build(k, none))); Native.use(true); var bad := 0; var n := 0; var until := Time.get_ticks_msec() + 25000; var turns := 0; var u: Ent = g.make_unit("hmv", 1, Vector3(0, Map.gh(Vector3.ZERO), 0), 0.0)
	while Time.get_ticks_msec() < until:
		var out := []; out.resize(K.size()); var job := WorkerThreadPool.add_group_task(func(i: int) -> void: out[i] = g.col._build(K[i], none), K.size(), 10)
		while not WorkerThreadPool.is_group_task_completed(job):
			turns += 1; Map.ox = r.randf_range(-2e5, 2e5); Map.oz = r.randf_range(-2e5, 2e5); if turns % 5 == 0: Native.use(turns % 10 == 0)
			var B: Dictionary = Map.br[turns % Map.br.size()]; B.up = not B.up; Map.stands(B); u.pos = Map.local(B.a.x, B.a.y, B.ya); u.vel = Vector3(9, 0, 4); g.ground_move(u, .05); g.col.shot({owner = null, team = 0, w = {k = "bullet"}}, u.pos, u.pos + u.vel * 20, u.pos.y)
			Map.nearest_road(B.a.x, B.a.y, 3000)
		WorkerThreadPool.wait_for_group_task_completion(job); Native.use(true); n += K.size(); for i in K.size(): bad += int(full.call(out[i]) != A[i])
		await frames(1)
	ok("%d tiles on other threads, all as in GDScript on one" % n, bad == 0 and n > 1000 and turns > 1000, "%d differ, %d changes meanwhile" % [bad, turns])
func _nat_walls() -> void: # 3: houses, trees, temples and base buildings in the way of shots
	g.hud.menu.hide(); g.start(); await frames(5); g.set_process(false); var K = g.col; var r := RandomNumberGenerator.new(); r.seed = 14; var n := 24000; var P := _nat_spots(r, n, 260.0); ok("the C++ side knows the same tiles and boxes", Map.nat.knows_tiles() and K.told and K.be.size() > 50, "%d tiles, %d boxes" % [K.tiles.size(), K.be.size()]); var R := []; var hit := [0, 0, 0, 0]
	for i in n: var a := r.randf() * TAU; R.append([a, r.randf_range(-3, 1), r.randf(), r.randf_range(1, 260) if i % 2 else r.randf_range(1, 25)])
	var place := func(i: int, up: float) -> Vector3: var q: Vector2 = P[i][0]; var c: Vector2 = P[i][1]; Map.ox = c.x; Map.oz = c.y; return Map.local(q.x, q.y, Map.height(q.x, q.y) + up)
	var own: Ent = K.be[0]
	var shots_ := func(i: int) -> Array:
		var a: Vector3 = place.call(i, R[i][2] * [3.0, 8.0, 30.0][i % 3]); var b: Vector3 = a + Vector3(sin(R[i][0]), R[i][1] * .2, cos(R[i][0])) * R[i][3]; if i % 7 == 0: b = a + Vector3(0, -30, 0)
		var q: Vector3 = K.shot({owner = own if i % 5 == 0 else null, team = i % 2, w = {k = "bullet" if i % 4 else "shell"}}, a, b, Map.gh(b)); hit[K.hs] += 1; return [q, K.hs, K.hi, K.hk if K.hs == 2 else null]
	_same("shot", n, shots_); ok("walls, trees and bases are hit", hit[0] > 4000 and hit[1] > 300 and hit[2] > 1000, str(hit)); hit.fill(0)
	# things that change: a tree and a house fall, a tile goes, a building is taken away, a new one is built
	var f := 0; for i in range(0, n, 40): var q: Vector2 = P[i][0]; var k: Vector2i = K.at(q.x, q.y); var t = K.tile(k); if t.nw > 0: K.fall(k, r.randi() % t.nw, 1.0); f += 1
	for i in range(0, n, 900): K.tiles.erase(K.at(P[i][0].x, P[i][0].y))
	ok("a tile that the temples took away is noticed", not Map.nat.knows_tiles()); _same("shot before it is told", 3000, shots_); K.wt = 9.0; K.update(.01); for k in K.wait.keys(): K.tile(k)
	ok("and put right", Map.nat.knows_tiles()); var e0: Ent = K.be[7]; K.drop(e0); _same("shot after %d trees and houses fell" % f, n, shots_)
	K.drop(own); own.pos += Vector3(40, 0, 30); K.add(own); _same("shot with a new building", n, shots_); K.clear(); ok("nothing left of the bases", K.be.is_empty() and Map.nat.knows_tiles()); _same("shot without bases", n, shots_)
func _nat_drive() -> void: # 4: ground_move, whole ways: over hills, through rivers, over bridges, into houses
	g.hud.menu.hide(); g.start(); await frames(5); g.set_process(false); var r := RandomNumberGenerator.new(); r.seed = 15; var P := []; for q in _nat_spots(r, 240, 260.0): P.append(q[0])
	for i in 500: var B: Dictionary = Map.br[i % Map.br.size()]; var q: Vector2 = B.a + B.d * r.randf_range(-40, B.L + 40) + B.d.orthogonal() * r.randfn(0, B.w); P.append(q)
	for i in 160: P.append(Vector2(r.randf_range(-.8, .8) * Map.hx, r.randf_range(-.8, .8) * Map.hz))
	for k in range(0, Map.br.size(), 4): g.bri._down(Map.br[k])
	var U := []; for ty in ["hmv", "inf", "apc"]: var e: Ent = g.make_unit(ty, 1, Vector3(0, Map.gh(Vector3.ZERO), 0), 0.0); g.col._size(e); e.heavy = false; U.append(e)
	for q in P: for i in range(-1, 2): for j in range(-1, 2): g.col.tile(g.col.at(q.x, q.y) + Vector2i(i, j))
	var R := []; for i in P.size(): R.append([r.randf() * TAU, r.randf_range(2, 25), [.025, .05, .1, .3][i % 4]])
	var seen := [0, 0, 0, 0]
	var run_ := func(i: int) -> Array:
		var u: Ent = U[i % 3]; Map.ox = P[i].x; Map.oz = P[i].y; u.pos = Vector3.ZERO; u.pos.y = Map.gh(u.pos) + (8.0 if i % 5 == 0 else 0.0); u.yaw = R[i][0]; u.speed = R[i][1]; u.vy = 0; u.ct = 0; u.cd = 0; u.cx = INF; u.cz = INF; u.at_x = INF; u.bump = 0; u.thru = 0; g.fast = i % 7 > 0; g.cam.position = Vector3(0, 100 if i % 2 else 9000, 0); var out := []; var dt: float = R[i][2]
		for s in 60:
			u.speed += (R[i][1] - u.speed) * .1; u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * u.speed; if g.bri.wade(u) < 1: seen[0] += 1
			g.ground_move(u, dt); if Map.deck(u.pos) > Map.NONE: seen[1] += 1
			out.append_array([u.pos, u.speed, u.yaw, u.vy, u.ct, u.cx, u.at_x, u.at_z, u.bump])
		return out
	_same("ways of 60 steps", P.size(), run_); ok("through rivers and over bridges", seen[0] > 500 and seen[1] > 500, str(seen)); g.fast = true
func _nat_roads() -> void: # 5: the nearest road, whole routes, ways across country and the supply roads, with all bridges, with broken ones and with other roads
	g.hud.menu.hide(); g.start(); await frames(5); g.set_process(false); var X = g.bri; var r := RandomNumberGenerator.new(); r.seed = 16; var W := _places(16000, r); var L: PackedFloat64Array = W[0]; var n: int = W[1]; var A := []; var T := [0, 0, 0]; var found := [0, 0]
	for i in 700: # start and end of a way, near and far
		var P: Dictionary = g.points[r.randi() % g.points.size()]; var a := Vector2(P.x + r.randfn(0, 3000), P.z + r.randfn(0, 3000)); var Q: Dictionary = g.points[r.randi() % g.points.size()]; var b := Vector2(Q.x + r.randfn(0, 3000), Q.z + r.randfn(0, 3000)) if i % 3 else a + Vector2(r.randfn(0, 6000), r.randfn(0, 6000)); A.append([a, b])
	var clean := func() -> void: Map.rcache.clear(); X.legs = {}; X.deep = {}
	var nearest := func(i: int) -> Array: var x := L[i * 2]; var z := L[i * 2 + 1]; return [Map.nearest_road(x, z, [300.0, 5000.0, 12000.0][i % 3]), Map.on_road(x, z, [3.0, 10.0, 120.0][i % 3])]
	var search := func(i: int) -> Array:
		var R := Map.nearest_road(A[i][0].x, A[i][0].y, 20000); var S := Map.nearest_road(A[i][1].x, A[i][1].y, 20000); if R.is_empty() or S.is_empty(): return []
		clean.call(); var t := Time.get_ticks_usec(); var w: Array = Map._search(R, S, i % 3); t = Time.get_ticks_usec() - t; if not Map.cpp: found[0] = maxi(found[0], t); T[0] += t
		else: found[1] = maxi(found[1], t)
		return w
	var route := func(i: int) -> PackedFloat64Array: clean.call(); return Map.route(A[i][0].x, A[i][0].y, A[i][1].x, A[i][1].y, i % 3)
	var leg := func(i: int) -> Array: clean.call(); X.looked = 0.0; return [X.leg(A[i][0], A[i][1], i % 3), X.looked, X.leg(A[i][1], A[i][0])]
	var way := func(i: int) -> Array: clean.call(); return X._way(A[i][0], A[i][1], i % 4 == 0, i % 5 == 0, i % 3 if i % 2 else 0)
	var supply := func(i: int) -> Array: return X._reach(i % 2, i > 1)
	for k in 4:
		var s: String = ["all bridges stand", "every other bridge is down", "some are rebuilt", "with a road less"][k]
		if k == 1: for j in range(0, Map.br.size(), 2): X._down(Map.br[j])
		if k == 2: for j in range(0, Map.br.size(), 4): X.mend(Map.br[j])
		if k == 3: var m: Vector2 = X.mid(Map.br[9]); Map.lay_roads([{op = "cut", p = [m.x, m.y], id = "x1"}]); X.wipe(); X.clear()
		_same("the nearest road, " + s, n if k in [0, 3] else 2000, nearest); _same("_search, " + s, A.size(), search); _same("route, " + s, A.size(), route); _same("supply roads, " + s, 4, supply)
		_same("leg, " + s, A.size() if k == 0 else 100, leg); _same("ways, " + s, 120, way); await frames(1)
	Map.lay_roads([]); X.wipe(); X.clear(); ok("routes were found", range(A.size()).filter(func(i): return route.call(i).size() > 4).size() > 200); print("SIM the longest search on the roads: C++ %.1f ms, GDScript %.1f ms" % [found[1] / 1000.0, found[0] / 1000.0])
	for f in [["route", route], ["way", way], ["supply roads", supply]]:
		var t := [0, 0]
		for w in 2:
			Native.use(w == 0); for i in 4 if f[0] == "supply roads" else 100: var a := Time.get_ticks_usec(); f[1].call(i); t[w] = maxi(t[w], Time.get_ticks_usec() - a)
		print("SIM %s, the longest: C++ %.1f ms, GDScript %.1f ms" % [f[0], t[0] / 1000.0, t[1] / 1000.0])
	Native.use(true)
func _nat_speed() -> void: # 9: microseconds for one call, the loop included
	var u := Ent.new(); u.kin = "tank"; u.vel = Vector3(3, 0, 8); var K := {"nothing": func(_x, _z, _p): return 0, "raw": func(x, z, _p): return Map.raw(x, z), "height": func(x, z, _p): return Map.height(x, z), "gh": func(_x, _z, p): return Map.gh(p), "ghw": func(_x, _z, p): return Map.ghw(p), "river": func(x, z, _p): return Map.river(x, z), "stand": func(_x, _z, p): return Map.stand(p), "deck": func(_x, _z, p): return Map.deck(p), "cover": func(x, z, _p): return Map.cover(x, z, 0), "in_bounds": func(_x, _z, p): return Map.in_bounds(p), "bridge": func(x, z, _p): return Map.bridge(x, z),
		"los": func(_x, _z, p): return Map.los(p + Vector3(0, 900, 0), p + Vector3(1500, 900, 900)), "_steep": func(_x, _z, p): u.pos = p; return g._steep(u, .9, p.y), "_hug": func(_x, _z, p): return g._hug(p, p + Vector3(9000, 0, 4000), 2000)}
	for k in K:
		var f: Callable = K[k]; var t := []
		for w in [true, false]:
			Map.cpp = w; var a := Time.get_ticks_usec()
			for i in 40000: var x := 20000.0 + i % 200 * 13; var z := 30000.0 + i / 200 * 17; f.call(x, z, Vector3(x, 50, z))
			t.append((Time.get_ticks_usec() - a) / 40000.0)
		print("SIM %-10s C++ %.2f us, GDScript %.2f us" % [k, t[0], t[1]])
	Map.cpp = true
func _nat_ground() -> void: # 0: heights, rivers, cover, borders at a point
	var r := RandomNumberGenerator.new(); r.seed = 11; var W := _places(40000, r); var L: PackedFloat64Array = W[0]; var n: int = W[1]; var o0 := Vector2(Map.ox, Map.oz)
	for q in ["raw", "height", "_ground", "river", "cell"]: var f := Callable(Map, q); _same(q, n, func(i): return f.call(L[i * 2], L[i * 2 + 1]))
	_same("noise", n, func(i): return Map.noise(L[i * 2] * .0137, L[i * 2 + 1] * .0137)); for ch in 2: _same("cover %d" % ch, n, func(i): return Map.cover(L[i * 2], L[i * 2 + 1], ch))
	var many := func(f: Callable) -> int: return range(n).filter(func(i): return f.call(L[i * 2], L[i * 2 + 1])).size()
	ok("rivers, bridges and level ground are among them", many.call(func(x, z): return Map.river(x, z) > Map.NONE) > 2000 and many.call(func(x, z): return not Map.bridge(x, z).is_empty()) > 1000 and many.call(func(x, z): return Map.height(x, z) != Map._ground(x, z)) > 5000)
	var y := PackedFloat32Array(); for i in n: y.append(Map.height(L[i * 2], L[i * 2 + 1]) + [0.0, .3, -3.0, 6.0, 40.0][i % 5])
	for o in [Vector2.ZERO, Vector2(123456.7, -98765.4)]: # with the origin somewhere else; most places are far from it, where a Vector3 is coarse
		Map.ox = o.x; Map.oz = o.y
		for q in ["gh", "ghw", "wet", "open", "in_bounds", "deck"]: var f := Callable(Map, q); _same("%s from %.0f" % [q, o.x], n, func(i): return f.call(Map.local(L[i * 2], L[i * 2 + 1], y[i])))
		for d in [1.0, 1.2, .9]: _same("stand %.1f from %.0f" % [d, o.x], n, func(i): return Map.stand(Map.local(L[i * 2], L[i * 2 + 1], y[i]), d))
	for i in 400: # and close to it, as in a match
		var k := i * 97 % n; Map.ox = L[k * 2]; Map.oz = L[k * 2 + 1]; var s := _equal(40, func(j): var p := Vector3(sin(j * 2.4) * j * j, y[k], cos(j * 2.4) * j * j); return [Map.gh(p), Map.ghw(p), Map.wet(p), Map.open(p), Map.deck(p), Map.stand(p), Map.in_bounds(p)])
		if s != "": ok("around a place", false, "%.1f, %.1f: %s" % [L[k * 2], L[k * 2 + 1], s]); break
	Map.ox = o0.x; Map.oz = o0.y
func _nat_bridges() -> void: # 1: on, under and beside every bridge, standing, destroyed and rebuilt, and with other roads
	var r := RandomNumberGenerator.new(); r.seed = 12; var o0 := Vector2(Map.ox, Map.oz); var N: int = Map.br.size()
	var look := func(name: String) -> void:
		var P := []; for B in Map.br: for i in 40: var q: Vector2 = B.a + B.d * r.randf_range(-25, B.L + 25) + B.d.orthogonal() * r.randf_range(-1.6, 1.6) * B.w; P.append([B, Vector3(q.x, Map.height(q.x, q.y) + r.randf_range(-2, 14), q.y)])
		for B in Map.br: for q in [B.a, B.b]: P.append([B, Vector3(q.x, B.ya, q.y)])
		_same(name, P.size(), func(i): var p: Vector3 = P[i][1]; var B: Dictionary = P[i][0]; Map.ox = B.a.x; Map.oz = B.a.y; var l := Map.local(p.x, p.z, p.y); var h: Dictionary = g.bri.shot(l + Vector3(3, 20, 5), l - Vector3(3, 20, 5)); return [h.b.id if h.has("b") else -1, h.get("at"), Map.bridge(p.x, p.z).get("id", -1), Map.bridge(p.x, p.z, 8).get("id", -1), Map.deck(l), Map.stand(l), Map.stand(l, .9), Map.river(p.x, p.z)])
	look.call("bridges standing"); for k in range(0, N, 3): g.bri._down(Map.br[k])
	look.call("every third one down"); for k in range(0, N, 6): g.bri.mend(Map.br[k])
	look.call("some rebuilt"); g.bri.clear(); look.call("a new match")
	ok("all stand again", range(N).all(func(k): return Map.br[k].up)); var B0: Dictionary = Map.br[5]; var m: Vector2 = g.bri.mid(B0); var w: Vector3 = Map.local(m.x, m.y, B0.ya)
	var bad: Array = Map.lay_roads([{op = "cut", p = [m.x, m.y], id = "x1"}]); g.bri.wipe(); g.bri.clear(); look.call("a road and its bridge taken away, %d bridges, before %d" % [Map.br.size(), N]); Map.ox = 0.0; Map.oz = 0.0; ok("the bridge is gone", bad.is_empty() and Map.br.size() < N and Map.deck(Map.local(m.x, m.y, w.y)) == Map.NONE, str(bad))
	Map.lay_roads([]); g.bri.wipe(); g.bri.clear(); look.call("and back"); Map.ox = o0.x; Map.oz = o0.y
func _nat_ways() -> void: # 2: lines and paths over the ground
	var r := RandomNumberGenerator.new(); r.seed = 13; var W := _places(12000, r); var L: PackedFloat64Array = W[0]; var n: int = W[1]; var o0 := Vector2(Map.ox, Map.oz); var D := []
	for i in n: var a := r.randf() * TAU; var l: float = [80.0, 900.0, 5000.0, 60000.0][i % 4] * r.randf_range(.02, 1); D.append([Vector3(sin(a) * l, r.randfn(0, 60), cos(a) * l), Map.height(L[i * 2], L[i * 2 + 1]) + [2.0, 30.0, 150.0, 900.0][i / 4 % 4], r.randf_range(200, 6000)])
	var at_ := func(i: int) -> Vector3: Map.ox = L[i * 2] - 700.0; Map.oz = L[i * 2 + 1] + 300.0; return Map.local(L[i * 2], L[i * 2 + 1], D[i][1])
	_same("los", n, func(i): var a: Vector3 = at_.call(i); return Map.los(a, a + D[i][0]))
	_same("_hug", n, func(i): var a: Vector3 = at_.call(i); return g._hug(a, a + D[i][0], D[i][2])); _same("_over", n, func(i): var a: Vector3 = at_.call(i); return g._over(a, a + D[i][0], D[i][2]))
	_same("_skim", n, func(i): var a: Vector3 = at_.call(i); var p := {pos = a, age = 1.0}; return [g._skim(p, a + D[i][0], D[i][2]), p.sk, p.sk_t])
	_same("_dive", n, func(i): var a: Vector3 = at_.call(i); var p := {pos = a + D[i][0], tpt = a, mx = 250.0, w = {gl = 9.0}}; return [g._dive(p, Vector2(D[i][0].x, D[i][0].z).length()), p.dv])
	var u := Ent.new(); u.kin = "tank"
	_same("_steep", n, func(i): u.pos = at_.call(i); u.vel = D[i][0].normalized() * (i % 3) * 7; return g._steep(u, .9, Map.stand(u.pos, .9)))
	_same("the slope under a vehicle", n, func(i): var a: Vector3 = at_.call(i); var e := 3.0; a.y = Map.gh(a); return Map.nat.slope(a, e) if Map.cpp else Vector3(Map.stand(a - Vector3(e, 0, 0)) - Map.stand(a + Vector3(e, 0, 0)), 2 * e, Map.stand(a - Vector3(0, 0, e)) - Map.stand(a + Vector3(0, 0, e))).normalized())
	Map.ox = o0.x; Map.oz = o0.y
func native_units(c: int) -> void: # cases 10 to 19: units and projectiles, sf_units.cpp
	if Native.there(): # a battle of 128 on each side, looked at every few steps. Each case about half a minute
		for i in 4: if c in [-1, 10 + i]: await [_nat_lists, _nat_shots, _nat_arms, _nat_guard][i].call()
		if c in [-1, 19]: await _twice()
var clocks := {} # {part of the game: {number in it: value}}: all timers and counters as they were before the first battle
func _clocks() -> void: # new_match does not start all of them again, so without this two battles never go the same way
	if clocks.is_empty():
		for q in [g] + g.get_property_list().filter(func(v): return v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and v.type == TYPE_NIL).map(func(v): return g.get(v.name)):
			if not q is Object or q.get_script() == null: continue
			var D := {}; for v in q.get_property_list(): if v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var x = q.get(v.name); var L: Array = x if x is Array else x.values() if x is Dictionary and x.size() < 12 else [x]; if L.all(func(y): return y is float or y is int or y is bool): D[v.name] = x.duplicate() if x is Array or x is Dictionary else x
			clocks[q] = D
	for q in clocks: for n in clocks[q]: var x = clocks[q][n]; q.set(n, x.duplicate() if x is Array or x is Dictionary else x)
func _battle(sz: int) -> void: # a battle of two computers with the same chance every time. No frames in between, they use up random numbers too
	g.set_process(false); g.hud.menu.hide(); g.S.prog = false; g.S.size = sz; g.S.start = 10; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"
	_walls(); g.col.tiles.clear(); _clocks(); g._origin(0, 0); g.cam.position = Vector3(0, 9000, 0); seed(5); g.start(); g._origin(0, 0); g.cam.position = Vector3(0, 9000, 0); g.cmd.set_auto(2); g.set_process(false)
func _walls() -> void: for k in g.col.wait.keys(): g.col.tile(k) # the walls of houses are made by other threads: wait for them, or the speed of the PC decides
func _sum() -> Array: # where everybody is and how he is
	var L := []; for e: Ent in g.ents: L.append([e.type, e.pos.x + Map.ox, e.pos.y, e.pos.z + Map.oz, e.hp, e.yaw, e.tgt.type if e.tgt != null else "", e.t, e.gt, e.goal, e.op.get("st"), e.due, e.speed, e.path.size(), e.av_t])
	for p in g.projs: L.append([p.w.key, p.pos.x + Map.ox, p.pos.y, p.pos.z + Map.oz])
	return L
var NU = null; var bad := {}; var tried := {}
func _both(on: bool) -> void: g.nat = NU if on else null
func _alike(n: String, a, b, info := "") -> void: # counts what is not equal
	tried[n] = tried.get(n, 0) + 1
	if a != b: bad[n] = bad.get(n, 0) + 1; if bad[n] < 4: print("SIM %s: GDScript %s, C++ %s  %s" % [n, str(a).left(300), str(b).left(300), info])
func _fresh_lists() -> void: # both kinds of lists of this moment
	for on in [false, true]: _both(on); g.big_t = 0.0; g._sort_big(0.0); if not on: g._cells()
func _judge(L: Array) -> void: for n in L: ok(n, bad.get(n, 0) == 0 and tried.get(n, 0) > 0, "%d of %d different" % [bad.get(n, 0), tried.get(n, 0)])
func _nat_lists() -> void: # who is far, who is near whom, who sees whom, who holds a flag
	NU = g.nat_; Native.use(true); await _battle(128); for i in 300: g.step(.1)
	for turn in 60:
		await frames(1); for i in 7: g.step([.1, .05, .025][turn % 3])
		if turn % 9 == 4: var o: Ent = g.live[randi() % g.live.size()]; g._origin(o.pos.x + Map.ox, o.pos.z + Map.oz) # the origin moves
		if turn % 9 == 6: for v in g.live: if not v.cargo.is_empty() and not v.is_player and v.dom == "ground": g.tr.unload_all(v, true); break # soldiers get out
		if turn % 9 == 7: for e in g.live: if e.unit and randf() < .03: g.kill(e, null)
		if turn % 9 == 8: for k in 5: var e: Ent = g.make_unit(["tank", "inf", "heli", "aa", "jet"][k], k % 2, g.live[randi() % g.live.size()].pos + Vector3(30, 20, 0), 0.0); e.radar = k == 3
		g.cam.position = g.live[randi() % g.live.size()].pos + Vector3(0, 30, 0) if turn % 2 == 0 else Vector3(0, 9000, 0)
		var A: Array = g.ents.filter(func(e): return e.alive and e.in_v == null); var B: Array = NU.living(g.ents); _alike("living units", A, B); g.live = B; _alike("dead ones left", g.ents.any(func(e): return not e.alive and e.unit and not e.is_player), NU.gone(g.ents))
		var gd: Dictionary; _both(false); g.grid = {}; g._cells(); gd = g.grid; var gn: Dictionary = NU.grid(g.live); _alike("squares", gd, gn); _alike("their order", gd.keys(), gn.keys()); _fresh_lists()
		var F: PackedByteArray = NU.far(g.live, g.cam.position, g.UNSEEN); var k := -1
		for u: Ent in g.live:
			k += 1; if u.tgt != null: continue
			_alike("who is far away", g.far_off(u), g.far_off(u) if F[k] == 1 else F[k] == 2 and u.quiet_t < g.match_t and not g.mis.jobs.has(u) and not g.pln.busy(u), u.type)
		for i in 40:
			var u: Ent = g.live[randi() % g.live.size()]; var t := randi() % 2; var p: Vector3 = u.pos + g.fx.rv(6000); var r: float = [300.0, 2000.0, 9000.0, 20000.0][i % 4]; var R := []; for on in [false, true]: _both(on); R.append(g.around(t, p, r))
			_alike("who is around", R[0], R[1]); R = []; for on in [false, true]: _both(on); R.append(NU.alone(t, p, Map.ox, Map.oz) if on else not range(-1, 2).any(func(x): return range(-1, 2).any(func(z): return g.big[t].has(Vector2i(floori((p.x + Map.ox) / 5000) + x, floori((p.z + Map.oz) / 5000) + z)))))
			_alike("nobody around", R[0], R[1])
			if u.unit: # those who could see it
				var w := randi() % 3; var f: float = [1.0, 2.25, INF][i % 3]; var at := Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz); var L := []; for q in g.sides[t].size(): if not g.pp[t][q].distance_squared_to(at) > g.pr[t][w][q] * f: L.append(g.sides[t][q])
				_alike("who could see it", L, NU.seers(t, w, at, f))
		var sp: Array = g.spotted; var con: Dictionary = g.fog.contacts; var R := []; var i0: int = g.spot_i
		for on in [false, true]: _both(on); g.spotted = [{}, {}]; g.fog.contacts = {}; g.spot_i = i0; for q in 12: g._spot(0.0); if q == 11: R.append(g.spotted)
		_alike("who is spotted", R[0], R[1]); g.spotted = sp; g.fog.contacts = con
		for e: Ent in g.live:
			if e.unit: continue
			R = []; for on in [false, true]: _both(on); R.append(g.fog._in_sight(e, 1 - e.team))
			_alike("which building is seen", R[0], R[1], e.type)
		for u: Ent in g.live:
			if u.w.is_empty() or not u.op.is_empty() or randf() < .5: continue
			var s := randi(); var old := [u.tgt, u.lk, u.los]; R = []
			for on in [false, true]: _both(on); seed(s); u.tgt = old[0]; u.lk = old[1]; u.los = old[2]; g.pick_target(u); R.append([u.tgt, u.lk, u.los, randi()])
			_alike("chosen target", R[0], R[1], u.type); u.tgt = old[0]; u.lk = old[1]; u.los = old[2]
		R = []; for on in [false, true]: _both(on); g.grid = gn if on else gd; R.append(g._holders())
		_alike("soldiers at flags", R[0], R[1]); tried["at flags"] = tried.get("at flags", 0) + Array(R[0]).filter(func(n): return n != 0).size()
		_both(true); g._cells()
	print("SIM somebody at a flag %d times" % tried["at flags"]); _judge(["living units", "dead ones left", "squares", "their order", "who is far away", "who is around", "nobody around", "who could see it", "who is spotted", "which building is seen", "chosen target", "soldiers at flags"])
func _hits(L: Array, p: Dictionary, a: Vector3, b: Vector3) -> Array: # whom _step_proj would hit on the way from a to b, in that order
	var out := []; var sl := a.distance_to(b)
	for e: Ent in L:
		if e.team == p.team or e == p.owner or not e.alive: continue
		if g.hulled(e): if g.hull_hit(e, a, b) != Vector3.INF: out.append(e)
		if g.hulled(e): continue
		var c := e.center(); if c.distance_squared_to(b) <= (sl + e.r + 10) * (sl + e.r + 10) and g.seg_d2(a, b, c) < pow(e.r + (2.5 if e.dom == "drone" else 0.0), 2): out.append(e)
	return out
func _nat_shots() -> void: # what a projectile meets on its way
	NU = g.nat_; Native.use(true); await _battle(128); for i in 300: g.step(.1)
	var hit := 0
	for turn in 60:
		await frames(1); for i in 7: g.step([.1, .05, .025][turn % 3])
		if turn % 9 == 4: var o: Ent = g.live[randi() % g.live.size()]; g._origin(o.pos.x + Map.ox, o.pos.z + Map.oz)
		_fresh_lists(); _both(false); g.grid = {}; g._cells(); var gd: Dictionary = g.grid; _both(true); g._cells(); var gn: Dictionary = g.grid
		for e in g.live: if e.dom != "struct": e.pos += g.fx.rv(20) # they moved since the lists were made
		_alike("the lists fit", true, NU.fits(gn)); _alike("somebody else's lists do not", false, NU.fits(gd)); NU.aim(); var L := []
		for p in g.projs: L.append([p, p.pos, p.pos + p.vel * .05])
		for i in 400: # aimed at somebody, long and short steps, just past him or through him
			var e: Ent = g.live[randi() % g.live.size()]; var c: Vector3 = e.center() + g.fx.rv(e.r * 1.2); var d: Vector3 = g.fx.rv(1).normalized() * [3.0, 40.0, 120.0][i % 3]; var k := randf_range(-.1, 1.1); L.append([{team = 1 - e.team if i % 5 > 0 else e.team, owner = null}, c - d * k, c + d * (1 - k)])
		for q in L:
			g.grid = gd; var A := _hits(g._beside(q[2]), q[0], q[1], q[2]); g.grid = gn; hit += int(not A.is_empty()); _alike("what a shot meets", A, _hits(NU.meet(q[1], q[2], q[0].team), q[0], q[1], q[2]))
		g._cells()
	print("SIM %d hits" % hit); _judge(["the lists fit", "somebody else's lists do not", "what a shot meets"])
func _weapon(u: Ent, e: Ent, dist: float, los: bool, need_ready := true) -> int: # ai_weapon as it is meant, everything asked every time
	var b := -1; var be := 0.0; var drn = g.drn; var nav = g.nav
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if not g.can_hit(w, e) or dist > (drn.FLAK if w.k == "bullet" and drn.spy_(e) and drn.flak(u) else g.ai_range(u, w)) or dist < w.near or (need_ready and (u.rel[i] > 0 or u.ammo[i] <= 0)) or (not los and not g.indirect(w)): continue
		if w.k == "drone" and need_ready and not drn.ready(u, w): continue
		if g.sqd.waste(u, w, e) or w.smart or w.crz or (e.unit and u.dom == "jet" and g.sto.land(w)): continue
		if w.lock == "air" and drn.spy_(e) and (u.unit or not drn.missile(u, e, dist)): continue
		if g.pln.keeps(u, w) or (w.lock == "air" and g.shd.covers(u, e)) or (w.k == "shell" and not u.sh.is_empty() and u.sh.deck != null and u.sh.deck != e): continue
		if w.surf and e.cls == "ship" and (dist > g.shd.SURF or nav.boat(e)): continue
		if u.dom == "sea" and e.d.has("ram") and (w.k == "missile" or (w.k == "shell" and dist < nav.CLOSE)): continue
		var f: float = w.dmg * Map.meta.DMUL[w.dt][e.cls]; if w.strat and e.unit and e.cls != "ship": f *= .2
		if w.k == "missile" and e.cls == "soft": f *= .3
		if w.surf and e.cls == "ship": f *= .1
		if w.k == "drone" and w.grp == "attack": f *= .85 if w.drone == "d_fiber" else .01 if drn.jam_known(u.team, e.pos) else 1.0
		if f > be: be = f; b = i
	return b
func _nat_arms() -> void: # which weapon against what, with the table of ai_weapon and without
	await _battle(128); var some := 0; var kinds := {}
	for turn in 30:
		await frames(1); for i in 25: g.step(.1)
		if turn == 5: for k in g.ALL: for f in g.FACS: for gen in 2: if k in g.ORDER or gen == 1: var e: Ent = g.make_unit(k, randi() % 2, g.live[randi() % g.live.size()].pos, 0.0, false, gen, f); if gen == 1 and g.ext.can(e): g.ext.fresh(e)
		if turn == 5: for D in [["d_quad", g.W.quad], ["d_lite", g.lit.w()]]: for t in 2: var e: Ent = g.make_unit(D[0], t, Vector3(0, 900, 0), 0.0, false, 1); e.extra = true; e.wp = D[1]; e.hp = 1e9; g.live.append(e); some += 0
		if turn == 5: g.live = g.ents.filter(func(e): return e.alive and e.in_v == null)
		for i in 6000:
			var u: Ent = g.live[randi() % g.live.size()]; var e: Ent = g.live[randi() % g.live.size()]; if u.w.is_empty(): continue
			var w: Dictionary = u.w[randi() % u.w.size()]; var d: float = [w.near - 1, w.near, 300.0, 499.0, 1200.0, 3400.0, g.ai_range(u, w), g.ai_range(u, w) * 1.001, w.rng * randf(), 27000.0, 29000.0][i % 11]; var los := randf() < .7; var rd := randf() < .6
			if i % 50 == 0: e.mute = g.match_t + 3; # its radar is off
			if i % 70 == 0 and u.type == "ship": g.shd.state(u); u.sh.deck = e if i % 140 == 0 else null
			var a := _weapon(u, e, d, los, rd); some += int(a >= 0); kinds[u.type + ">" + e.type] = 1; _alike("chosen weapon", a, g.ai_weapon(u, e, d, los, rd), "%s at %s %.0f m" % [u.type, e.type, d])
	var u: Ent = g.live.filter(func(e): return e.type == "tank")[0]; var foe: Ent = g.live.filter(func(e): return e.type == "tank" and e.team != u.team)[0]; g.ai_weapon(u, foe, 500, true); var L: Array = u.w; u.w = []; ok("without weapons", g.ai_weapon(u, foe, 500, true, false) == -1); u.w = L; ok("and with them again", g.ai_weapon(u, foe, 500, true, false) >= 0)
	print("SIM %d times something to fire, %d pairs of types" % [some, kinds.size()]); _judge(["chosen weapon"])
func _nat_guard() -> void: # which missiles, aircraft and boats a defence looks at, and who sees a missile coming
	NU = g.nat_; Native.use(true); await _battle(128); for i in 300: g.step(.1)
	var S = g.shd; var near := {}; var K: Array = g.W.values().filter(func(w): return w.k == "missile" or w.k == "bomb" or w.k == "rocket" or w.indirect)
	for turn in 40:
		await frames(1); for i in 7: g.step([.1, .05, .025][turn % 3])
		if turn % 9 == 4: var o: Ent = g.live[randi() % g.live.size()]; g._origin(o.pos.x + Map.ox, o.pos.z + Map.oz)
		for t in 2: for n in 3: var u: Ent = g.live[randi() % g.live.size()]; var e: Ent = g.make_unit(["heli", "jet", "d_lite"][n], t, u.pos + Vector3(0, 900, 0) + g.fx.rv(6000), 0.0, false, 1); e.stealth = [.1, 1.0, 1.6][turn % 3]; if n == 2: e.extra = true; e.wp = g.lit.w()
		g.live = NU.living(g.ents); _both(true); g._cells(); var P := []
		for i in 90: var e: Ent = g.live[randi() % g.live.size()]; P.append(g._proj(K[i * 7 % K.size()] if i % 3 else K[randi() % K.size()], null, randi() % 2, e.pos + g.fx.rv([900.0, 9000.0, 40000.0][i % 3]) + Vector3(0, [50, 900, 9000][randi() % 3], 0), Vector3(0, -50, 200), "missile", 60)); P[-1].tpt = e.pos
		_both(true); S._look(); var foe: Array = S.foes
		for e: Ent in S.crew:
			for r in [1200.0, 3500.0, 9000.0, 40000.0]:
				var R := []; var F := []; var A := []; var D := []; var B := []
				for on in [false, true]:
					_both(on)
					R.append(S._shots(e, r, true).filter(func(p): return p.team != e.team and p.pos.distance_to(e.pos) < r * S._near(p))); F.append(S._shots(e, r, false).filter(func(p): return p.team != e.team and p.pos.distance_to(e.pos) < r * p.w.stl))
					A.append(S._flyers(e, r, g.drn.FLAK).filter(func(u): return u.pos.distance_to(e.pos) < (g.drn.FLAK if g.drn.spy_(u) else r))); D.append(S._flyers(e, r, g.drn.SHOT).filter(func(u): return u.pos.distance_to(e.pos) < g.drn.SHOT if g.drn.spy_(u) else u.pos.distance_to(e.pos) / maxf(.3, u.stealth) < r)); B.append(S._flyers(e, r, r).filter(func(u): return u.pos.distance_to(e.pos) <= r))
				for q in [["missiles for guns", R], ["missiles for launchers", F], ["aircraft for guns", A], ["aircraft for launchers", D], ["boats and drones for ships", B]]:
					near[q[0]] = near.get(q[0], 0) + q[1][0].size(); tried[q[0]] = tried.get(q[0], 0) + 1; var same: bool = q[1][0].size() == q[1][1].size(); if same: for i in q[1][0].size(): if not is_same(q[1][0][i], q[1][1][i]): same = false
					if not same: _alike(q[0], q[1][0].size(), str(q[1][1].size()), e.type); tried[q[0]] -= 1
		_alike("foes in the air", foe, S.foes); _both(true); g.alm._eyes()
		for p in g.threats: for t in 2:
			var L := []; for on in [false, true]: _both(on); L.append(g.alm._look(p, t))
			near.warn = near.get("warn", 0) + int(L[0]); _alike("missile is seen", L[0], L[1], p.w.key)
		_both(true); for p in P: g._free_proj(p); g.projs.erase(p)
	print("SIM found: %s" % near); for n in near: if near[n] == 0: ok("something to find: " + n, false)
	_judge(["missiles for guns", "missiles for launchers", "aircraft for guns", "aircraft for launchers", "boats and drones for ships", "missile is seen"])
func _twice() -> void: # the whole battle in GDScript and in C++: everybody is at the same place after every step, with the same health, target and timers
	var R := []; var w: bool = Native.want; var n := 700; var took := []
	Native.use(false); await _battle(128); for i in 60: _walls(); g.step(.1) # both begin with what the same battle left behind
	for way in [false, true]:
		Native.use(way); await _battle(128); var S := []; var T := Time.get_ticks_msec()
		for i in n:
			if i % 40 == 20: var u: Ent = g.live[i * 7 % g.live.size()]; g.cam.position = u.pos + Vector3(0, 60, 0) # near to somebody, then far from everybody
			if i % 40 == 0: g.cam.position = Vector3(0, 9000, 0)
			if i % 100 == 99: var u: Ent = g.live[i * 11 % g.live.size()]; g._origin(u.pos.x + Map.ox, u.pos.z + Map.oz)
			_walls(); g.step([.1, .1, .05][i / 100 % 3]); S.append(_sum())
		R.append(S); took.append((Time.get_ticks_msec() - T) / 1000.0); await frames(1)
	Native.use(w); var at := -1; for i in n: if hash(R[0][i]) != hash(R[1][i]): at = i; break
	ok("the same battle in C++", at < 0, "%d steps, %d units and projectiles at the end, %.0f and %.0f s" % [n, R[0][-1].size(), took[0], took[1]] if at < 0 else "differs from step %d on" % at)
	if at >= 0: var A: Array = R[0][at]; var B: Array = R[1][at]; var k := 0; for i in mini(A.size(), B.size()): if A[i] != B[i] and k < 6: k += 1; print("SIM  ", A[i], "  ", B[i])

# ---------------- a second commander, scripts/hq.gd ----------------
func two() -> void: # a person commands Red, with orders as data. Cases can run at the same time: 0 orders, 1 supply, research, defences, 2 strikes and plans, 3 a battle of two commanders, 4 the buttons on the other PC
	var k := _case(); for c in 4: if k in [-1, c]: await _two(c)
	if k in [-1, 4]: await _asked()
func _give(n: String, a := [], L := []) -> Variant: # Red gives an order, which goes through bytes as over a network
	var O: Dictionary = bytes_to_var(var_to_bytes({n = n, a = a, sel = L.map(func(u): return u.id)})); return g.hq.run(1, O)
func _said(s: String) -> bool: return g.hq.said.any(func(q): return str(q[1]).contains(s) or q.size() > 2 and str(q[2]).contains(s))
func _side(ty: String, t: int, p: Vector2) -> Ent: # a unit of the army of side t, with nothing to do
	var u: Ent = g.make_unit(ty, t, Map.local(p.x, p.y, Map.height(p.x, p.y)), 0.0, false, 1, ["us", "ru"][t]); g.live.append(u); g.big_t = 0.0; return u
func _two(k: int) -> void:
	g.hq.two = true; var w := await _range_(); var H = g.hq; var C = g.cmd; for id in g.tech.WORKS: for f in g.FACS: g.tech.done[1][f + ":" + id] = true
	for q in ["x", "tank2", "hmv2"]: g.tech.give(1, q)
	H.box.cmd.auto = 0; H.box.cmd.reinf = false; C.reinf = false; g.sup = [500.0, 500.0]; H.fetch()
	match k:
		0:
			var b := _side("tank", 0, w); var r := _side("tank", 1, w + Vector2(0, 3500)); var r2 := _side("hmv", 1, w + Vector2(40, 3500)); b.w = []; r.w = []; C.sel = [b]; await sim(1); H.fetch(); g.hud.msg_s = "nothing"
			var n = _give("order", [w + Vector2(300, 3500), 0, false], [r, r2, b]); ok("Red orders its own units, not Blue's", n == 2 and not r.ord.is_empty() and b.ord.is_empty(), str(n)); ok("Blue keeps its selection", C.sel == [b] and g.me == 0 and g.pln.tm == 0)
			var d0 := world(r).distance_to(w + Vector2(300, 3500)); await sim(20); ok("they drive there", world(r).distance_to(w + Vector2(300, 3500)) < d0 - 60, "%.0f m, before %.0f" % [world(r).distance_to(w + Vector2(300, 3500)), d0])
			_give("hold", [], [r]); ok("hold", r.ord.get("keep", false)); ok("what Red is told does not show at Blue", _said("Holding position") and g.hud.msg_s == "nothing", g.hud.msg_s)
			g.spotted[1].erase(b); ok("an enemy Red does not know is refused", _give("order", [world(b), b.id, false], [r]) == 0 and r.ord.tgt == null); g.spotted[1][b] = g.match_t + 99; ok("one it sees is attacked", _give("order", [world(b), b.id, false], [r]) == 1 and r.ord.tgt == b)
			_give("release", [], [r, r2]); g.spotted[1].erase(b); C.set_auto(2); _give("auto", [1]); ok("each side has its own setting", g.autonomy(0) == 2 and g.autonomy(1) == 1 and C.auto == 2); await sim(3)
			_give("shape", [2]); ok("and its own formation", g.cvy.shape == 0 and H.box.cvy.shape == 2); C.set_auto(0); _give("auto", [0])
			_give("order", [w + Vector2(0, 3600), 0, true], [r2]); ok("patrol", r2.ord.pat > 0); ok("nonsense is refused", _give("no such order") == null and _give("cover", [b.id], [r]) == 0 and _give("aboard", [-5], [r]) == 0); ok("a two-player match is not saved yet", not g.save.can())
			var i := _side("inf", 1, w + Vector2(60, 3500)); r2.ord = {}; ok("soldiers board", _give("aboard", [r2.id], [i]) == 1); await sim(30); ok("and sit in the truck", i.in_v == r2, _tell_said())
		1:
			var s0: Array = g.sup.duplicate(); var P: Dictionary = H.as_(1, C.starts.bind("tank"))[0]; ok("Red's places are Red's", g.points.all(func(p): return p.n != P.n or p.owner == 1)); g.yard.quick = false
			_give("buy", ["tank", [P.n, P.kind], {}]); ok("Red buys for its own supply", g.yard.jobs[1].size() == 1 and g.yard.jobs[0].is_empty() and g.sup[1] < s0[1] and g.sup[0] == s0[0], str(g.sup)); g.yard.jobs[1][0].left = .1; await sim(1)
			ok("the tank is there", g.live.any(func(u): return u.team == 1 and u.type == "tank") and _said("ready at")); ok("it is new for Red, not for Blue", H.box.ros.news.size() == 1 and g.ros.news.is_empty())
			_give("reserve", ["hmv", {}]); ok("reserve", g.yard.making(1) == 1 and g.yard.making(0) == 0); ok("cancel", _give("cancel", ["hmv", "ru"]) and g.yard.making(1) == 0)
			var id: String = g.tech.all(1).filter(func(p): return not g.tech.done[1].has(p) and g.tech.open(1, p))[0]; _give("tech", [id]); ok("research", g.tech.queue[1].has(id) and g.tech.queue[0].is_empty()); g.sup[1] = 900.0; await sim(1); if g.tech.run[1].has(id): g.tech.run[1][id] = .1
			await sim(1); ok("finished, and only Red hears of it", g.tech.done[1].has(id) and _said("Research finished") and not g.evt.list.any(func(E): return str(E.get("s", "")).contains("Research"))); await sim(2); ok("Red researches nothing by itself", g.tech.queue[1].is_empty() and g.fort.jobs.is_empty())
			var S: Dictionary = g.sites[1][0]; var q: Vector2 = g.fort.spot(1, "aaa", S); g.sup[1] = 500.0; ok("a defence", _give("fort", ["aaa", q.x, q.y, 0, "ru"]) == true and g.fort.jobs.size() == 1 and g.fort.jobs[0].t == 1); ok("not at a base of Blue", _give("fort", ["aaa", g.sites[0][0].x + 150.0, g.sites[0][0].z + 150.0, 0, "ru"]) == false); g.fort.jobs[0].left = .1; await sim(1)
			var A: Array = g.fort.built(S); ok("it stands", A.size() == 1 and A[0].type == "aaa"); g.sup[1] = 20.0; var h: float = g.sup[1]; _give("fort_sell", [A[0].id]); ok("and is sold", g.fort.built(S).is_empty() and g.sup[1] > h)
			var u: Ent = g.live.filter(func(e): return e.team == 1 and e.type == "tank")[0]; h = g.sup[1]; _give("retire", [], [u]); ok("retire", not u.alive and g.sup[1] > h)
		2:
			var gun := _side("spg", 1, w + Vector2(0, 9000)); var b := _side("tank", 0, w); b.w = []; b.hp = 1e6; await sim(1); H.fetch(); var my = g.pln
			ok("artillery at a place", _give("art", [w, 0], [gun]) == 1 and g.mis.jobs.has(gun)); var n := 0; for i in 40: await sim(1); n = maxi(n, g.projs.filter(func(p): return p.team == 1).size())
			ok("it fires", n > 0, str(n)); g.mis.clear(); gun.ord = {}
			_give("strike", ["x", w]); ok("satellite of Red", g.recon[1].t > 0 and g.recon[0].t <= 0 and H.box.game.abil.x > 0 and g.abil.x <= 0); var a0: float = H.box.game.abil.x; await sim(2); ok("which loads again", H.box.game.abil.x < a0 - 1.5)
			var tr := _side("crz", 1, w + Vector2(0, 60000)); await sim(1); var got = _give("plan", [[[0, w.x, w.y, 2, ""]], true], [tr]); ok("a planned attack of Red", got is int and got > 0 and g.pln == my and g.pln.jobs.is_empty() and g.pln.busy(tr) and H.box.game.pln.jobs.size() == got, "%s %s" % [got, _tell_said()])
			var fired := false; for i in 50: await sim(1); fired = fired or g.projs.any(func(p): return p.team == 1 and p.w.k == "missile")
			ok("it flies", fired)
			var kam := _side("kam", 1, w + Vector2(0, 12000)); await sim(1); ok("a raid", _give("raid", [[[0, w.x, w.y, 1, ""]], 0], [kam]) == true and g.raid.busy(kam) and not g.raid.on, _tell_said()); var dr := false; for i in 40: await sim(1); dr = dr or g.drn.list.any(func(e): return e.team == 1)
			ok("its drones start", dr); _give("raid_stop"); ok("stopped", not g.raid.busy(kam)); g.new_match(true); ok("the menu ends it", not H.two and H.box.is_empty() and g.pln.twin == null and g.autonomy(1) == 2)
		3:
			g.S.size = 40; g.S.prog = false; H.two = true; g.start(); await frames(4); g.set_process(false); ok("both armies are there", absi(g.tr.team_count(0) - g.tr.team_count(1)) < 6 and g.tr.team_count(1) > 25, "%d and %d" % [g.tr.team_count(0), g.tr.team_count(1)]); C.set_auto(1); _give("auto", [1]); _give("reinf", [true]); var own := 0
			var F: Dictionary = g.points.filter(func(p): return p.owner == 1 and not p.isl)[0]; var R: Array = g.live.filter(func(u): return u.team == 1 and u.type == "tank" and u.in_v == null); _give("order", [Vector2(F.x, F.z), 0, false], R)
			for i in 12: await sim(10); own = maxi(own, g.live.filter(func(u): return u.team == 1 and not u.post.is_empty()).size())
			ok("Balanced works for Red too", own > 0, "%d guard a flag" % own); ok("its orders stay", R.filter(func(u): return u.alive).all(func(u): return not u.ord.is_empty())); ok("nobody mixed up the sides", g.me == 0 and H.box.cmd.sel.all(func(u): return u.team == 1) and C.sel.all(func(u): return u.team == 0) and g.ros.news.all(func(q): return q.u.team == 0) and H.box.ros.news.all(func(q): return q.u.team == 1))
	H.two = false; g.set_process(true)
func _asked() -> void: # the PC of the second commander sends the orders of its buttons instead of carrying them out
	var w := await _range_(); var C = g.cmd; var sent := []; var u := _side("tank", 0, w); var i := _side("inf", 0, w + Vector2(30, 0)); var v := _side("hmv", 0, w + Vector2(60, 0)); var gun := _side("spg", 0, w + Vector2(90, 0)); var s0: float = g.sup[0]
	g.hq.send = func(O): sent.append(bytes_to_var(var_to_bytes(O)))
	var P: Dictionary = C.starts("hmv")[0]; var S: Dictionary = g.sites[0][0]; var q: Vector2 = g.fort.spot(0, "aaa", S); var far := w + Vector2(0, 9000)
	var id: String = g.tech.all(0).filter(func(p): return not g.tech.done[0].has(p) and g.tech.open(0, p))[0]; g.tech.give(0, "x"); g.abil.x = 0.0
	var truck := _side("kam", 0, w + Vector2(120, 0)); var boat := _side("lcu", 0, w + Vector2(150, 0)); var post: Ent = g.fort.put("aaa", 0, q.x, q.y, 0.0, "us", S); g.sup[0] = s0
	var press := {order = func(): C.order(far), hold = C.hold, release = C.release, home = C.go_home, unload = C.unload, embark = C.embark, aboard = func(): C.aboard([i], [v]), cover = func(): C._escort(v), shell = C.shell, offroad = C.offroad, auto = func(): C.set_auto(1), shape = C.formation,
		art = func(): C.armed = "art"; C._strike(far), air = func(): C.armed = "air"; C._strike(far), spy = func(): C.armed = "spy"; C._strike(far), lift = func(): C.armed = "lift"; C._lift(far), strike = func(): C.armed = "x"; C._strike(far), buy = func(): C.buy("hmv", P), reserve = func(): C.reserve("hmv"), cancel = func(): g.yard.cancel(0, "hmv", "us"),
		retire = func(): g.ros.retire(C.sel), upgrade = func(): g.ros.upgrade(C.sel), radar = func(): g.eye_.buy(C.sel), atm = func(): g.ext.buy(C.sel), gsh = func(): g.ext.load_(C.sel), tech = func(): g.tech.toggle(id), fort = func(): g.fort.start(0, "aaa", q.x, q.y), plan = func(): g.pln.add(far.x, far.y); g.pln.launch(), plan_stop = g.pln.cancel,
		sail = func(): C.sail(boat), escort = func(): C.sel = [u, i, boat]; C.escort(), raid = func(): g.raid.add(far.x, far.y); g.raid.begin(), raid_stop = g.raid.halt, fort_stop = func(): g.fort.cancel({x = q.x, z = q.y, t = 0}), fort_sell = func(): g.fort.sell(post),
		reinf = func(): C.bt.reinf.pressed.emit(), tech_auto = func(): g.hud.treev.auto_b.pressed.emit(), fort_auto = func(): g.hud.fort.auto_b.pressed.emit()}
	var bad := []
	for n in press: C.sel = [u, i, gun]; sent.clear(); press[n].call(); if sent.size() != 1 or sent[0].n != n or not sent[0].sel.has(u.id): bad.append("%s: %s" % [n, sent])
	ok("%d buttons send their order" % press.size(), bad.is_empty(), str(bad)); ok("and nothing happens here", u.ord.is_empty() and u.alive and g.sup[0] == s0 and g.yard.jobs[0].is_empty() and g.fort.jobs.is_empty() and g.tech.queue[0].is_empty() and g.mis.jobs.is_empty() and g.recon[0].t <= 0 and g.pln.jobs.is_empty() and post.alive and truck.ord.is_empty() and boat.cargo.is_empty())
	var two_: bool = g.hq.two; g.hq.two = false; g.hud.feeds.clear(); g.hq.said = []; g.hq.msg(0, "one"); g.hq.feed(0, "two"); var heard: bool = g.hud.msg_s == "one" and g.hud.feeds.size() == 1 and g.hud.feeds[0][0] == "two"
	g.hq.msg(1, "red"); g.hq.feed(1, "red"); ok("alone: the messages of Blue are shown, those of Red nowhere", heard and g.hud.msg_s == "one" and g.hud.feeds.size() == 1 and g.hq.said.is_empty(), str(g.hud.feeds))
	g.hq.two = true; g.hq.msg(1, "red"); g.hq.feed(1, "red"); ok("with two they wait for Red", g.hud.msg_s == "one" and g.hud.feeds.size() == 1 and g.hq.said.size() == 2, str(g.hq.said)); g.hq.two = two_; g.hq.said = []
	g.hq.send = Callable(); C.sel = [u]; C.hold(); ok("without it they are carried out here", u.ord.get("keep", false)); g.set_process(true)
func _tell_said() -> String: return ", ".join(g.hq.said.slice(-3).map(func(q): return str(q[1])))

# ---------------- two copies of the game (net.gd): this one hosts, the other one is started as guest and writes down what it has whenever the battle is stopped ----------------
# Cases can run at the same time: 0 orders, a fight, the end; 1 a start without units, research, defences, strikes, the guest leaves; 2 a big modern battle; 3 menus, versions, the host leaves, a second match; only with --case=4: a long match with research, --secs= real seconds at 4x
var NET := "user://net_test_%d.bin"
func _net_state() -> Dictionary: # as this PC sees it
	var U := {}; for e in g.ents: if e.alive and (not e.unit or e.in_v == null): U[e.id] = [e.type, e.team, world(e), e.hp, e.unit, e.aux, e.pos.y, g.spotted[0].get(e, 0.0) >= g.match_t, Array(e.ammo), e.ord.get("x", 0.0), e.team == 0 and e.unit and e.cargo.size() or 0]
	return {t = g.match_t, U = U, dead = g.ents.filter(func(e): return not e.alive and not e.unit).map(func(e): return e.id), flags = g.points.map(func(p): return p.owner), sup = g.sup[0], tickets = g.tickets.duplicate(), done = g.tech.done[0].size(), jobs = g.yard.jobs[0].size(), forts = g.fort.jobs.size(), state = g.state, still = g.still, shots = g.projs.size(), log = g.evt.list.map(func(E): return "%s: %s" % [E.k, " | ".join(g.evt.words(E))]), lost = g.stats.lost, said = g.hud.msg_s, end = g.hud.end_l.text, sel = g.cmd.sel.size()}
func _net_put(i: int) -> void: var f := FileAccess.open(NET % i + ".tmp", FileAccess.WRITE); f.store_var(_net_state()); f.close(); DirAccess.rename_absolute(NET % i + ".tmp", NET % i)
func _till(f: Callable, secs := 60.0) -> bool: # real seconds, also while the battle stands still
	var t0 := Time.get_ticks_msec(); while not f.call(): if Time.get_ticks_msec() - t0 > secs * 1000: return false
	else: await get_tree().process_frame
	return true
func _wait(secs: float) -> void: await get_tree().create_timer(secs, true).timeout
func net_() -> void:
	var k := _case(); for c in 5: if k == c or (k == -1 and c < 4): await _net(c)
func _net(k: int) -> void:
	NET = "user://net_test_%d_%%d.bin" % k; for i in 6: if FileAccess.file_exists(NET % i): DirAccess.remove_absolute(NET % i)
	var N = g.net; N.bind = "127.0.0.1"; N.port = 47990 + k * 4; ok("no network without a second player", N.con == null and N.ear == null)
	ok("only the home network", N.home("192.168.1.7") and N.home("10.0.0.2") and N.home("172.20.1.1") and not N.home("172.40.1.1") and not N.home("8.8.8.8"))
	g.hud.netv.open(); await frames(5); if k == 0: await snap("net0")
	ok("hosting", N.open()); await frames(5); if k == 0: await snap("net1")
	var A: Array = (["--path", ProjectSettings.globalize_path("res://")] if OS.has_feature("editor") else []) + ["--windowed", "--log-file", ProjectSettings.globalize_path("user://net_test_guest_%d.log" % k), "--", "--test=netguest", "--case=%d" % k]; if shots != "": A.append("--shots=" + shots)
	var id := OS.create_process(OS.get_executable_path(), A); ok("second copy", id > 0); ok("it finds this PC and joins", await _till(func(): return N.joined, 90), N.say); await frames(3); if k == 0: await snap("net2")
	if not N.joined: return
	for q in [["size", 32], ["start", 16], ["pts", 2000], ["prog", true], ["empty", false], ["fb", "us"], ["fr", "ru"], ["side", "th"]]: g.S[q[0]] = q[1]
	if k > 0: await call("_net%d" % k); await _net_end(id); return
	N.start(); ok("the battle waits for the other PC", N.wait and N.live); var t0: float = g.match_t; ok("which is ready", await _till(func(): return not N.wait, 90)); ok("nothing went on before", absf(g.match_t - t0) < .01)
	ok("Red is commanded by a person", g.hq.led(1) and g.S.role == "command" and g.S.mode == "capture"); g.yard.quick = false; g.sup = [900.0, 900.0]
	await _till(func(): return FileAccess.file_exists(NET % 0), 60); g.still = true; ok("stop 1", await _till(func(): return FileAccess.file_exists(NET % 1), 30)); await _net_same(1)
	var G := _net_got(1); ok("its orders arrived", G.sel > 0 and g.live.filter(func(u): return u.team == 1 and u.ord.get("keep", false)).size() >= G.sel, "%d units" % G.sel); ok("what it bought is being built", G.jobs > 0 and g.yard.jobs[1].size() == G.jobs, "%d" % G.jobs)
	ok("the guest lets the battle go on", await _till(func(): return not g.still, 30))
	# a fight: tanks of both sides next to each other
	var P: Vector2 = Vector2(g.sites[1][0].x, g.sites[1][0].z) + Vector2(4000, 3000); var L := []; for i in 5: L.append(_side("tank", 0, P + Vector2(i * 60, 0))); L.append(_side("tank", 1, P + Vector2(i * 60, 900)))
	L.append(_side("heli", 1, P + Vector2(0, 2500))); L.append(_side("jet", 1, P + Vector2(500, 5500))); L[-1].pos.y += 900; L.append(_side("spg", 1, P + Vector2(500, 5500))); var c: Vector3 = L[0].pos; g.cmd.look(P.x, P.y, 900); g.cmd.pace(2)
	for i in 80: await _wait(.5); if i > 50 and L.slice(0, 10).any(func(e): return not e.alive): break
	await snap("net3h"); g.still = true; ok("stop 2", await _till(func(): return FileAccess.file_exists(NET % 2), 30)); await _net_same(2); G = _net_got(2)
	ok("somebody was lost", L.any(func(e): return not e.alive)); var W: Array = [g.stats.lost[1], g.stats.lost[0]]; ok("the guest counts its own losses", G.lost[0] == W[0], "%s / %s" % [G.lost, W]); print("  log of the guest: ", G.log.slice(-8))
	g.still = false; var foe: Ent = null; for S in g.sites[0]: for e in S.structs: if foe == null and e.alive and not e.aux: foe = e
	g.kill(foe, L.filter(func(e): return e.alive and e.team == 1)[0] if L.any(func(e): return e.alive and e.team == 1) else null); g.points[3].owner = 1; g.points[3].prog = -1.0; g.sup[1] = 900.0; await _wait(4); g.still = true; ok("stop 3", await _till(func(): return FileAccess.file_exists(NET % 3), 30)); await _net_same(3)
	print("  %.0f kB a second, largest packet %.0f kB, %d units" % [N.bytes / 1000.0 / maxf(N.secs, .1), N.most / 1000.0, g.live.size()]); g.still = false; await _wait(1)
	g.tickets[1] = 0; ok("the end arrives", await _till(func(): return FileAccess.file_exists(NET % 4), 30)); G = _net_got(4); ok("Blue wins here, Red loses there", g.hud.end_l.text.begins_with("Victory") and G.end.begins_with("Defeat"), G.end.replace("\n", " "))
	await _net_end(id)
func _net_end(id: int) -> void:
	var N = g.net; g.hud.to_menu(); await _wait(.5); ok("everything closed", N.con == null and not g.hq.two and not N.on); await _till(func(): return not OS.is_process_running(id), 20); ok("the second copy has ended by itself", not OS.is_process_running(id)); if OS.is_process_running(id): OS.kill(id)
func _net_go() -> bool: g.net.start(); g.yard.quick = false; return await _till(func(): return not g.net.wait, 90)
func _net_stop(i: int) -> Dictionary: print("  network: %.2f ms a picture" % g.net.cost()); g.still = true; ok("stop %d" % i, await _till(func(): return FileAccess.file_exists(NET % i), 60)); await _net_same(i); return _net_got(i)
func _net1() -> void:
	g.S.empty = true; ok("ready", await _net_go()); ok("the battle waits until somebody chose", g.still); ok("nobody has units", not g.ents.any(func(e): return e.unit)); for id in g.tech.WORKS: for f in g.FACS: g.tech.done[1][f + ":" + id] = true
	g.tech.give(1, "x"); g.tech.done[1].erase("ru:" + g.tech.WORKS.keys()[-1] if g.tech.WORKS is Dictionary else "ru:" + g.tech.WORKS[-1]); g.sup[1] = 900.0; ok("the guest starts the battle", await _till(func(): return not g.still, 40)); await _wait(3); for j in g.fort.jobs: j.left = .1
	await _till(func(): return FileAccess.file_exists(NET % 0), 40); await _wait(1.5); var G := await _net_stop(1); ok("it has the units it chose", g.live.filter(func(u): return u.unit and u.team == 1).size() >= 2, "%d" % g.live.filter(func(u): return u.unit and u.team == 1).size()); ok("and a defence", g.ents.any(func(e): return e.built and e.team == 1)); ok("research runs", not g.tech.run[1].is_empty() or not g.tech.queue[1].is_empty()); ok("satellite", g.recon[1].t > 0 or g.hq.box.game.abil.x > 0, str(g.hq.box.game.abil)); ok("its rest setting came along", g.hq.pref.rest == float(g.opt.v.rest))
	print("  log of the guest: ", G.log.slice(-8)); g.still = false; ok("the guest leaves", await _till(func(): return not g.net.on, 40)); ok("the computer goes on", g.state == "cmd" and not g.hq.led(1) and g.net.con == null and g.save.can(), g.hud.msg_s); g.cmd.pace(4); await _wait(5); ok("Red acts again", g.live.any(func(u): return u.unit and u.team == 1))
func _net2() -> void:
	for q in [["size", 64], ["prog", false], ["fb", "mix"], ["fr", "mix"], ["pts", 4000]]: g.S[q[0]] = q[1]
	ok("ready", await _net_go()); g.cmd.set_auto(2); g.cmd.pace(2); var W := {}; var n := 0; var o := Vector2(g.sites[1][0].x, g.sites[1][0].z) + Vector2(4000, 3000) # both armies meet near a base of Red
	for t in 2: for ty in ["tank", "tank", "tank", "inf", "inf", "inf", "apc", "apc", "aa", "hmv", "spg", "mlrs", "heli", "fpv", "kam", "uh60"]: var u := _side(ty, t, o + Vector2(n % 16 * 130 - 1000, -700 if t else 1700 if not ty in ["spg", "mlrs", "kam"] else 6000)); n += 1; if u.dom == "heli": u.pos.y += 80
	for i in 76: await _wait(.5); for p in g.projs: if p.has("nid"): W[p.w.k] = 1
	var G := await _net_stop(1); print("  sent: ", W.keys(), ", lost ", g.stats.lost, ", the guest ", G.lost); ok("the guest counts its losses", G.lost[0] == g.stats.lost[1], "%s / %s" % [G.lost[0], g.stats.lost[1]]); g.still = false
	for i in 40: await _wait(.5); if i == 30: var a := _side("fpv", 1, Vector2(g.sites[1][0].x, g.sites[1][0].z)); n = a.id
	var v0: Array = g.stats.lost[1].duplicate(); var s0 := Vector2(g.sites[1][0].x + 900, g.sites[1][0].z + 900); var u1 := _side("fpv", 1, s0); var u2 := _side("tank", 1, s0 + Vector2(60, 0)); g.kill(u2, null); var up: bool = g.drn.launch(u1, u1.w[0], u1.pos + Vector3(900, 0, 0), null); if up: g.drn.lose(g.drn.list[-1], "crashed") # gone before the next packet
	var v1: Array = g.stats.lost[1]; ok("lost at once", up and v1[1] == v0[1] + 1 and v1[6] == v0[6] + 1, "%s, %s" % [v0, v1])
	G = await _net_stop(2); ok("again", G.lost[0] == g.stats.lost[1], "%s / %s" % [G.lost[0], g.stats.lost[1]]); print("  %.0f kB a second, largest packet %.0f kB, %d units, %d in the air" % [g.net.bytes / 1000.0 / maxf(g.net.secs, .1), g.net.most / 1000.0, g.live.size(), g.projs.size()]); g.still = false
func _net4() -> void:
	var T := 180; for a in OS.get_cmdline_user_args(): if a.begins_with("--secs="): T = int(a.substr(7))
	for q in [["size", 96], ["start", 30], ["pts", 4000], ["fb", "mix"], ["fr", "mix"]]: g.S[q[0]] = q[1]
	ok("ready", await _net_go()); g.cmd.set_auto(2); g.cmd.pace(4); for t in 2: g.sup[t] = 900.0; g.tech.auto[t] = true; g.fort.auto[t] = true
	for id in ["x", "v", "tank2", "jet1", "heli1", "spg1", "mlrs1", "ship1"]: for t in 2: if g.tech.TREE.has(id): for f in g.tech.countries(t): g.tech.give(t, id, f)
	for i in 3:
		await _wait(T / 3.0); var G := await _net_stop(i + 1); ok("losses", G.lost[0] == g.stats.lost[1], "%s / %s" % [G.lost[0], g.stats.lost[1]]); print("  %s, %d units, lost %s, %d built defences, %.0f kB a second" % [g.evt.clock(g.match_t), g.live.size(), g.stats.lost, g.ents.filter(func(e): return e.built and e.alive).size(), g.net.bytes / 1000.0 / maxf(g.net.secs, .1)]); g.still = false
func _net3() -> void:
	ok("ready", await _net_go()); await _wait(1); g.hud.toggle_pause(); await _wait(1.5); g.hud.toggle_pause(); ok("the guest opens its menu", await _till(func(): return g.net.wait, 40)); var t0: float = g.match_t; await _wait(1); ok("then the battle waits here", absf(g.match_t - t0) < .01); await frames(2); await snap("net_wait"); ok("and goes on", await _till(func(): return not g.net.wait, 40))
	await _till(func(): return FileAccess.file_exists(NET % 0), 40); g.hud.to_menu(); ok("the host leaves", g.net.con == null and g.state == "menu" and not g.hq.two); await _wait(1); g.hud.netv.open(); ok("and hosts again", g.net.open())
	ok("another version is refused", await _till(func(): return g.net.say.contains("version"), 40) and not g.net.joined, g.net.say); ok("the right one may join", await _till(func(): return g.net.joined, 40)); ok("a second match", await _net_go()); await _wait(3); await _net_stop(1); g.still = false; await _wait(.5)
func _net_got(i: int) -> Dictionary: var f := FileAccess.open(NET % i, FileAccess.READ); return f.get_var() if f != null else {}
func _net_same(i: int) -> void: # the guest has all of Red's units where they are, and no unit of Blue that Red has not seen
	var G := _net_got(i); var own := 0; var bad := []; var secret := []; var far := 0.0; var hp := []; var foe := 0
	for e in g.ents:
		if not e.alive or e.in_v != null: continue
		var q = G.U.get(e.id)
		if e.team == 1 or not e.unit and not e.aux:
			own += 1; if q == null or q[0] != e.type or q[1] != 1 - e.team: bad.append("%s %d %s" % [e.type, e.id, q]); continue
			var d: float = q[2].distance_to(world(e)); far = maxf(far, d); if d > 3 or absf(q[6] - e.pos.y) > 3: bad.append("%s %.0f m off" % [e.type, d])
			if absf(q[3] - e.hp) > 1: hp.append("%s %.0f/%.0f" % [e.type, q[3], e.hp])
		elif q != null:
			foe += 1; if q[7] and g.spotted[1].get(e, 0.0) < g.match_t - 1: secret.append(e.type)
	for id in G.U: if G.U[id][1] == 0 and G.U[id][4] and not g.ents.any(func(e): return e.id == id and e.alive): bad.append("ghost %s" % G.U[id][0])
	ok("stop %d: the guest has everything of its own" % i, bad.is_empty(), "%d things, furthest %.1f m, %s" % [own, far, bad.slice(0, 6)]); ok("stop %d: the same health" % i, hp.is_empty(), str(hp.slice(0, 6)))
	ok("stop %d: nothing Red has not seen" % i, secret.is_empty(), "%d of Blue known %s" % [foe, secret.slice(0, 5)])
	var F: Array = g.points.map(func(p): return p.owner if p.owner < 0 else 1 - p.owner); ok("stop %d: flags, points, supply, research" % i, G.flags == F and G.tickets == [g.tickets[1], g.tickets[0]] and absf(G.sup - g.sup[1]) < 2 and G.done == g.tech.done[1].size(), "%.0f/%.0f, %s/%s, %d/%d" % [G.sup, g.sup[1], G.tickets, g.tickets, G.done, g.tech.done[1].size()]); ok("stop %d: the clock" % i, absf(G.t - g.match_t) < 1, "%.1f/%.1f" % [G.t, g.match_t])
func netguest() -> void: # started by _net
	var N = g.net; var k := _case(); NET = "user://net_test_%d_%%d.bin" % k; N.bind = "127.0.0.1"; N.port = 47990 + k * 4; g.hud.netv.open(); if not await _till(func(): return not N.found.is_empty(), 20): print("GUEST found nobody"); return
	await frames(3); if k == 0: await snap("netg0")
	N.join(N.found.keys()[0]); if not await _till(func(): return N.ready_, 90): print("GUEST never got a match: ", N.say); return
	if k > 0: await call("_netg%d" % k); print("GUEST done, ", N.say); return
	await _wait(1); await snap("netg1"); var C = g.cmd; var L: Array = g.live.filter(func(u): return C.selectable(u) and u.dom == "ground").slice(0, 5); C.sel = L; C.hold(); C.pace(4); print("GUEST ", g.live.filter(func(u): return u.unit and u.team == 0).size(), " units, speed ", C.speed)
	var S: Array = C.starts("hmv"); print("GUEST can buy at ", S.size()); if not S.is_empty(): C.buy("hmv", S[0]); print("GUEST bought: ", g.hud.msg_s, ", supply ", g.sup[0], ", queued ", C.queued)
	await _wait(2); _net_put(0)
	for i in [1, 2, 3]:
		if i == 2: await _wait(3); var T: Array = g.live.filter(func(u): return u.unit and u.team == 0 and u.type == "tank" and u.alive); if not T.is_empty(): g.cmd.sel = [T[-1]]; C.look(T[-1].pos.x + Map.ox, T[-1].pos.z + Map.oz, 500)
		if i == 2: await _wait(6); await snap("netg2"); var M: Array = g.my_shots(); print("GUEST in the air: ", M.size(), " of ", g.projs.size()); if not M.is_empty(): g.follow(M[0]); await _wait(.6); await snap("netg3"); g.shot = null
		if not await _till(func(): return g.still, 90): print("GUEST no stop ", i); return
		await _wait(1.5); await snap("netg_stop%d" % i); C.sel = L.filter(func(u): return u.alive) if i == 1 else []; _net_put(i)
		if i == 1: await _wait(1.5); N.toggle()
		await _till(func(): return not g.still or g.state == "end", 60)
	await _till(func(): return g.state == "end", 60); await _wait(.5); await snap("netg4"); _net_put(4); await _till(func(): return N.con == null, 30); print("GUEST done, ", N.say)
func _netg_stop(i: int) -> void: # writes down what it has when the host stops the battle
	if not await _till(func(): return g.still, 90): print("GUEST no stop ", i); return
	await _wait(1.5); await snap("netg%d_stop%d" % [_case(), i]); _net_put(i); await _till(func(): return not g.still or g.state == "end", 60)
func _netg1() -> void:
	var C = g.cmd; await _wait(1); await snap("netg1_new"); print("GUEST paused ", g.still, ", starting supply ", g.ros.draft); g.hud.army.close()
	for ty in ["tank", "hmv", "inf"]: var S: Array = C.starts(ty); C.buy(ty, S[0]); await _wait(.4)
	print("GUEST has ", g.live.filter(func(u): return u.unit and u.team == 0).size()); g.net.toggle(); await _wait(1); var S: Dictionary = g.sites[0][0]; var q: Vector2 = g.fort.spot(0, "aaa", S); print("GUEST gun ", g.fort.start(0, "aaa", q.x, q.y))
	for id in g.tech.all(0): if not g.tech.done[0].has(id) and g.tech.open(0, id): g.tech.toggle(id); print("GUEST research ", id); break
	g.hq.ask("strike", ["x", Vector2(g.points[0].x, g.points[0].z)]); g.lit.send(Vector2(S.x + 6000, S.z)); await _wait(1); print("GUEST jobs ", g.fort.jobs.size(), ", ", g.tech.queue[0], g.tech.run[0]); _net_put(0); await _netg_stop(1); g.hud.fort.toggle(); await _wait(.5); await snap("netg1_fort"); g.hud.fort.toggle(); g.hud.to_menu(); await _wait(1)
func _netg2() -> void:
	var C = g.cmd; C.set_auto(2); await _wait(12); var M: Array = g.my_shots(); print("GUEST in the air: ", M.size()); if not M.is_empty(): g.follow(M[0]); await _wait(.5); await snap("netg2_shot"); await _wait(6); g.shot = null
	for ty in ["jet", "heli", "ship", "tank", "mlrs", "inf"]: # a look at one of each
		var L: Array = g.live.filter(func(u): return u.unit and u.team == 0 and u.type == ty); L.reverse(); if not L.is_empty(): C.sel = [L[0]]; C.look(L[0].pos.x + Map.ox, L[0].pos.z + Map.oz, 120); await _wait(.7); await snap("netg2_" + ty)
	for ty in ["jet", "heli", "tank"]: # does it glide? the way of each picture against speed and time
		var L: Array = g.live.filter(func(u): return u.unit and u.team == 0 and u.type == ty and not u.gnd and u.vel.length() > 5); if L.is_empty(): continue
		var dt0 := get_process_delta_time(); var u: Ent = L[0]; C.look(u.pos.x + Map.ox, u.pos.z + Map.oz, 400); await _wait(.3); var R := []; await get_tree().process_frame; var was := world(u)
		for i in 200:
			await get_tree().process_frame
			if not u.alive or g.still: break
			var v: float = Vector2(u.vel.x, u.vel.z).length() * C.speed; if v > 5: R.append(world(u).distance_to(was) / v / dt0)
			was = world(u); dt0 = get_process_delta_time()
		R.sort(); if R.size() > 50: print("GUEST %s: way per picture %.2f to %.2f of what its speed says (middle %.2f)" % [ty, R[R.size() / 20], R[R.size() * 19 / 20], R[R.size() / 2]])
	for q in [[func(): g.hud.army.toggle(), "army"], [func(): g.hud.evts.toggle(), "log"], [func(): g.hud.plan.toggle(), "plan"], [func(): g.hud.raid.toggle(), "raid"], [func(): C.set_big(not C.big), "map"], [func(): C.follow(), "follow"]]: # every window
		if q[1] == "follow": C.sel = g.live.filter(C.selectable).slice(0, 1)
		q[0].call(); await _wait(.4); await snap("netg2_w_" + q[1]); q[0].call(); await _wait(.1)
	print("GUEST network: %.2f ms a picture" % g.net.cost()); await _netg_stop(1); C.sel = g.live.filter(C.selectable).slice(0, 8); C.order(Vector2(g.points[2].x, g.points[2].z), null); await _netg_stop(2)
func _netg4() -> void:
	var C = g.cmd; C.set_auto(2)
	for i in 3:
		while not g.still:
			var L: Array = g.live.filter(func(u): return C.selectable(u)); if not L.is_empty(): var u: Ent = L.pick_random(); C.sel = [u]; C.look(u.pos.x + Map.ox, u.pos.z + Map.oz, randf_range(80, 900))
			await _wait(1.5); var M: Array = g.my_shots(); if not M.is_empty() and not g.still: g.follow(M.pick_random()); await _wait(1.5); g.shot = null
		await _netg_stop(i + 1)
func _netg3() -> void:
	var N = g.net; print("GUEST sees the menu of the host: ", await _till(func(): return g.still, 20), ", ", g.hud.msg_s); await _till(func(): return not g.still, 20); await _wait(.5); g.hud.toggle_pause(); await _wait(3); g.hud.toggle_pause(); await _wait(1); _net_put(0)
	print("GUEST back in the menu: ", await _till(func(): return g.state == "menu", 40), ", ", N.say); await snap("netg3_left"); await _till(func(): return not N.found.is_empty() and N.found.values()[0] < .5, 20); N.lie = "0.1.0 abc"; N.join("127.0.0.1"); await _till(func(): return N.con == null, 20); print("GUEST refused: ", N.say); await _wait(1); N.lie = ""; N.join("127.0.0.1"); print("GUEST second match ", await _till(func(): return N.ready_, 60)); await _till(func(): return not g.still and g.match_t > 1, 30); await _netg_stop(1); await _wait(1)

# ---------------- asked on 2026-12-28 (0.33.0): cases 0 to 7 can run at the same time ----------------
func wishes() -> void:
	var C := _case(); var w := await _range_()
	if C in [-1, 0]: await _wish_wheel(w)
	if C in [-1, 1]: await _wish_cram(w)
	if C in [-1, 2]: await _wish_rear(w)
	if C in [-1, 3]: await _wish_heli(w)
	if C in [-1, 4]: await _wish_mach()
	if C in [-1, 5]: await _wish_ships()
	if C in [-1, 6]: await _wish_arms(w)
	if C in [-1, 7]: await _wish_list(w)
func _wheel(p: Vector2, up := true) -> void:
	for d in [true, false]: mouse(p, MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN, d)
	await frames(1)
func _wish_wheel(w: Vector2) -> void: # the wheel over a map or a window is not for the battle behind it
	var C = g.cmd; g.still = true; g.set_process(true); C.look(w.x, w.y); C.d = 900.0; C._map_rect(); await frames(4); var mid: Vector2 = C.tmap.position + C.tmap.size / 2; var s0: float = C.vspan
	await _wheel(mid); ok("the small map zooms", C.vspan < s0, "%.0f to %.0f" % [s0, C.vspan]); ok("the battle does not", C.d == 900.0, str(C.d)); await _wheel(C.panel.position + C.panel.size / 2); ok("nor over the panel", C.d == 900.0, str(C.d))
	await _wheel(Vector2(C.size.x / 2, C.size.y / 2 - 60)); ok("over the ground it still zooms", C.d < 900.0, str(C.d)); var d0: float = C.d
	for ty in ["mlrs", "kam"]: _mine(ty, w + Vector2(200, 0)).ammo[0] = 4 # those two windows only open with units for them
	for q in [["research", func(): g.hud.toggle_tech(), g.hud.tech_box], ["defences", func(): g.hud.fort.toggle(), g.hud.fort.box], ["units", func(): g.hud.army.toggle(), g.hud.army.box], ["deploy", func(): g.hud.army.toggle("new"), g.hud.army.box], ["plan", func(): g.hud.plan.toggle(), g.hud.plan.box], ["raid", func(): g.hud.raid.toggle(), g.hud.raid.box], ["log", func(): g.hud.evts.toggle(), g.hud.evts.box]]:
		q[1].call(); await frames(4); var r: Rect2 = q[2].get_global_transform() * Rect2(Vector2.ZERO, q[2].size); var bad := 0
		for x in 9: for y in 7: 
			var pt: Vector2 = r.position + r.size * Vector2((x + .5) / 9, (y + .5) / 7); await _wheel(pt, y % 2 == 0); bad += int(C.d != d0)
			C.d = d0
		if bad > 0: print("BOX ", q[0], r, q[2].get_global_transform(), " view ", get_viewport().get_visible_rect(), " window ", get_window().size); await snap("wish_box_" + q[0])
		ok("the wheel stays in the window: " + q[0], bad == 0 and q[2].visible, "%d of 63 places" % bad); q[1].call(); await frames(2)
	ok("no key for Act freely", not "{" in C.bt.rel.text and C.bt.rel.text == "Act freely", C.bt.rel.text); var u := _mine("tank", w); C.sel = [u]; C.hold(); C.keydown(KEY_R); ok("R leaves the order alone", not u.ord.is_empty() and u.ord.keep)

func _fall(to: Vector3, s: float, dir: float, W: Dictionary, v := 330.0, down := .7) -> Dictionary: # a rocket on the last s seconds of its arc, coming down at to
	var h := Vector3(sin(dir), 0, cos(dir)); var vel := h * v * sqrt(1 - down * down) - Vector3(0, v * down, 0); var at := to - vel * s + Vector3(0, .5 * g.GRAV * s * s, 0) * -1 # flown back in time
	vel.y += g.GRAV * s; at = to - Vector3(vel.x * s, vel.y * s - .5 * g.GRAV * s * s, vel.z * s); var p: Dictionary = g._proj(W, null, 1, at, vel, "rocket", s + 20); p.arc = true; p.tof = 60.0; p.age = 60.0 - s; p.k = 0.0; p.mx = v; p.spd = v; p.tpt = to; return p
func _wish_cram(w: Vector2) -> void: # which rockets a C-RAM shoots at
	var R: Dictionary = g.W[g.W.keys().filter(func(k): return g.alm.kind(g.W[k]) == "rocket" and g.W[k].k == "missile" and g.W[k].gl <= 0)[0]]; var e := _place("ciws", "us", w); var D = g.shd
	var at := func(x: float, z: float) -> Vector3: var p := Vector3(x, 0, z); p.y = Map.ghw(p); return p
	var shoots := func(to: Vector3, s: float, secs := 4.0) -> Array: # [seconds of fire, stopped]
		e.sh = {}; e.hits = []; g.projs.clear(); var p := _fall(to, s, .6, R); var l0: float = 0.0; var t := 0.0; var i0: int = g.intc[0]
		while t < secs and not p.dead and not p.gone: g.step(.05); t += .05; if not e.sh.is_empty() and e.sh.guns.any(func(q): return q.tgt is Dictionary and is_same(q.tgt, p) and q.sw <= 0): l0 += .05
		e.hp = e.d.hp; e.out = false; g.projs.clear(); return [l0, g.intc[0] - i0]
	var p0 := _fall(at.call(900, 0), 6.0, .6, R); ok("where it comes down", D.lands(p0).distance_to(at.call(900, 0)) < 5 and absf(D.left(p0) - 6.0) < .3, "%.1f s, %s" % [D.left(p0), D.lands(p0)]); g.projs.clear()
	var hit := 0; var fire := 0.0; for i in 20: var q: Array = shoots.call(at.call(20, 10), 5.0, 7.0); hit += q[1]; fire += q[0]
	ok("rockets that would hit it are shot down", hit >= 14, "%d of 20, %.1f s of fire each" % [hit, fire / 20])
	var a: Array = shoots.call(at.call(700, 300), 5.0, 6.0); ok("one that comes down on open ground 760 m away is left alone", a[0] == 0.0, str(a)); var v := _mine("tank", w + Vector2(700, 300)); v.extra = true; v.ord = g.tr.order_at(w.x + 700, w.y + 300); v.ord.keep = true; g.big_t = 0.0; g.step(.05)
	fire = 0.0; for i in 6: fire += shoots.call(at.call(700, 300), 5.0, 6.0)[0]; v.hp = 1e6
	ok("with a tank of ours there it helps", fire > 1.0, "%.1f s of fire" % fire); a = shoots.call(at.call(20, 10), .7, 1.0); ok("too low: no longer worth it", a[0] == 0.0, str(a))
	# two at once: the one that misses is nearer
	var good := 0; for i in 20:
		e.sh = {}; e.hits = []; g.projs.clear(); var m := _fall(at.call(-500, -300), 3.0, .6, R); var h := _fall(at.call(10, 0), 4.5, .6, R); g.step(.25); if e.sh.guns.any(func(q): return q.tgt is Dictionary and is_same(q.tgt, h)): good += 1
		elif e.sh.guns.any(func(q): return q.tgt is Dictionary and is_same(q.tgt, m)): good -= 5
	ok("it takes the one that will hit, not the nearer one that misses", good >= 18, "%d of 20" % good); g.projs.clear()
	var S: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(q): return q.alive and g.foot.has(q.type)))[0]; ok("six C-RAMs at a base", g.fort.cap(S, "ciws") == 6 and g.fort.cap(g.fort.post(0, g.points[0]), "ciws") == 2)
	var rw: Array = S.structs.filter(func(q): return q.alive and g.foot.has(q.type)); var b: Ent = rw[0]; g._origin(b.pos.x + Map.ox, b.pos.z + Map.oz); g.big_t = 0.0; g.step(.05); var f: Array = g.foot[b.type][0]; var c: Vector3 = g.rep.world(b, Vector3((f[0] + f[2]) / 2, 0, (f[1] + f[3]) / 2)); c.y = Map.ghw(c); p0 = _fall(c, 5.0, .6, R); ok("a runway is worth it", D.harms(0, p0)); g.projs.clear()
	# light spy drones and missiles with their own radar
	ok("missiles with their own radar miss light spy drones less", g.drn.dud(g.W.amraam) < g.drn.dud(g.W.hawk) * .6, "%.1f, %.1f" % [g.drn.dud(g.W.amraam), g.drn.dud(g.W.hawk)])

func _wish_rear(w: Vector2) -> void: # guns and launch trucks take no flags
	var T = g.tr; var C = g.cmd; for p in g.points: p.owner = -1
	var P: Dictionary = g.points.filter(func(p): return not p.isl and Map.in_bounds(Map.local(p.x, p.z)) and g.side(0) == p.side)[2]; P.owner = 0; P.prog = 1.0; g._origin(P.x, P.z); C.set_auto(1); var L := []
	for i in 5: var u := _mine(["spg", "mlrs", "kam", "crz", "kamj"][i], Vector2(P.x + 60 + 25 * i, P.z + 80)); L.append(u); if u.kin == "kam": u.w = []
	var k := _mine("tank", Vector2(P.x - 60, P.z + 70)); g.step(.05); var at := L.map(func(u): return Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)); for i in 240: g.step(.5); if i % 20 == 0: await frames(1)
	var far := range(5).map(func(i): return roundi(at[i].distance_to(Vector2(L[i].pos.x + Map.ox, L[i].pos.z + Map.oz)))); ok("Balanced: guns and drone trucks stay at the flag", far.all(func(d): return d < 120), str(far)); ok("and say so", L.all(func(u): return C.doing(u)[0].begins_with("Stays near")), str(L.map(func(u): return C.doing(u)[0])))
	var b: Dictionary = T.home_base(L[0]); L[0].pos = Map.local(P.x + 6000, P.z - 200); L[0].pos.y = Map.gh(L[0].pos); L[0].goal = Vector3.INF; g.pick_goal(L[0]); ok("one in the open drives to the nearest place of ours", L[0].goal.distance_to(g.ppos(P)) < 400 or Vector2(b.x - P.x, b.z - P.z).length() < 9000, str(L[0].goal.distance_to(g.ppos(P)))); ok("no goal to capture", L.all(func(u): return u.goal_p.is_empty() or u.goal_p.owner == 0))
	var K := _mine("kam", Vector2(P.x + 90, P.z + 110)); K.rtb = false; K.ammo[0] = 0; K.rel[0] = INF; var kp := K.pos; g.step(.1); for i in 40: g.step(.1)
	ok("an empty drone truck goes to load and will come back", K.rtb and K.back.has("rear") and "then back to" in C.doing(K)[0], C.doing(K)[0]); g.kill(K, null)
	# Free: guns follow the front, but only to a flag of ours
	var Q: Array = g.points.filter(func(p): return not p.isl and p != P and p.side == P.side); Q.sort_custom(func(a, c): return Vector2(a.x - P.x, a.z - P.z).length() < Vector2(c.x - P.x, c.z - P.z).length()); var N: Dictionary = Q[0]; C.set_auto(2); for i in 60: g.step(.5)
	ok("Free: they only go to flags of ours or a base", L.all(func(u): return u.goal_p.is_empty() or u.goal_p.owner == 0), str(L.map(func(u): return u.goal_p.get("n", "-")))); ok("the tank goes for others", k.goal_p.is_empty() or k.goal_p.owner != 0 or k.goal.distance_to(k.pos) > 0)
	P.owner = 1; C.set_auto(1); for i in 200: g.step(.5); if i % 20 == 0: await frames(1)
	ok("when the flag is lost they leave for another place of ours", L.all(func(u): return not u.alive or u.goal_p.is_empty() or u.goal_p.owner == 0) and L[1].goal.distance_to(g.ppos(P)) > 1000, str(L.map(func(u): return C.doing(u)[0]))); N.owner = 0

func _wish_heli(w: Vector2) -> void: # a transport helicopter waits where it let its soldiers out
	var C = g.cmd; for p in g.points: p.owner = -1
	var F: Array = g.points.filter(func(p): return not p.isl and p.side == g.side(0)); var P: Dictionary = F[3]; g._origin(P.x, P.z); C.set_auto(1); g.sup = [500.0, 0.0]
	var h := _mine("uh60", Vector2(P.x, P.z - 2500)); h.pos.y += 60; var men := []; for i in 4: var s := _mine("inf", Vector2(P.x, P.z - 2500)); g.tr.board(s, h); men.append(s)
	h.ord = g.tr.order_at(P.x + 40, P.z + 30); g.pick_goal(h); var t := await upto(200, func(): return h.cargo.is_empty()); ok("it lets them out", t > 0 and men.all(func(s): return s.alive and s.in_v == null), "%.0f s" % t); g.step(.1); ok("it says that it waits", "Waits here" in C.doing(h)[0], C.doing(h)[0]); var a: Vector3 = h.pos
	for i in 600: g.step(.1); if i % 50 == 0: await frames(1)
	ok("a minute later it is still there", h.pos.distance_to(a) < 60 and h.job.has("drop") and not h.rtb and h.pos.y - Map.ghw(h.pos) < 4, "%.0f m, %s" % [h.pos.distance_to(a), C.doing(h)[0]])
	# the flag is taken, the soldiers go on to the next one: it takes them along
	P.owner = 0; P.prog = 1.0; for i in 30: g.step(.1)
	var N: Dictionary = {}; for p in F: if p != P and (N.is_empty() or g.ppos(p).distance_to(g.ppos(P)) < g.ppos(N).distance_to(g.ppos(P))): N = p
	for s in men: s.goal_p = N; s.goal = g.ppos(N); s.until = g.match_t + 9999; s.post = {}; s.gt = 9999.0
	N = {}
	t = await upto(90, func(): return h.cargo.size() >= 1 and not h.job.has("seat")); N = h.goal_p
	ok("it takes them on board again", t > 0, "%.0f s, %d on board, %s" % [t, h.cargo.size(), C.doing(h)[0]]); g.step(.1); ok("and flies to the next flag by itself", not N.is_empty() and N != P and N.owner != 0 and h.goal.distance_to(g.ppos(N)) < 60 and h.cargo.size() >= 1, "%s, %s" % [N.get("n", "-"), C.doing(h)[0]])
	# somebody else takes that flag while it is on the way: it turns to one that is not ours yet
	for i in 60: g.step(.1)
	N.owner = 0; N.prog = 1.0; g.step(.1); g.step(.1); var M: Dictionary = h.goal_p; ok("taken on the way: it turns to another flag", not M.is_empty() and M != N and M.owner != 0 and h.goal.distance_to(g.ppos(M)) < 60 and not h.rtb, "%s, then %s" % [N.n, M.get("n", "-")])
	var bad := 0; for i in 60: h.goal = Vector3.INF; g.pick_goal(h); if h.goal_p.is_empty() or h.goal_p.owner == 0: bad += 1
	ok("it never chooses a flag of ours", bad == 0, "%d of 60" % bad); M = h.goal_p; for i in 20: g.pick_goal(h)
	ok("and it keeps the one it chose", is_same(h.goal_p, M)); var own: Array = g.points.map(func(p): return p.owner); for p in g.points: p.owner = 0
	g.step(.1); g.step(.1); ok("all flags are ours: it flies home with its soldiers", h.rtb and h.cargo.size() >= 1 and h.goal_p.is_empty(), C.doing(h)[0]); var at: Vector3 = h.pos; h.pos = h.goal + Vector3(0, 6, 0); h.vel = Vector3.ZERO
	for i in 250: g.step(.1); if i % 50 == 0: await frames(1)
	ok("and waits there with them", h.rtb and h.cargo.size() >= 1 and "no flag to take" in C.doing(h)[0], C.doing(h)[0]); for i in own.size(): g.points[i].owner = own[i]
	for i in 150: g.step(.1); if i % 50 == 0: await frames(1)
	ok("a flag is lost: it starts again", not h.rtb and h.cargo.size() >= 1 and not h.goal_p.is_empty() and h.goal_p.owner != 0, C.doing(h)[0]); h.ord = g.tr.order_at(P.x, P.z); g.pick_goal(h); g.step(.1); ok("your own order still sends it to a flag of ours", not h.ord.is_empty() and not h.rtb and h.goal.distance_to(g.ppos(P)) < 60, C.doing(h)[0])
	h.ord = {}; h.pos = at; h.goal_p = N; N.owner = -1; h.goal = Vector3.INF; g.pick_goal(h)
	t = await upto(900, func(): return h.cargo.is_empty()); ok("there it lets them out and waits again", t > 0 and h.job.has("drop") and h.pos.distance_to(g.ppos(N)) < 400, "%.0f s, %.0f m" % [t, h.pos.distance_to(g.ppos(N))])
	h.job.drop = g.match_t + 1.0; for s in men: s.ord = g.tr.order_at(s.pos.x + Map.ox, s.pos.z + Map.oz); s.ord.keep = true
	for i in 60: g.step(.1)
	ok("when the time is over it flies home", h.rtb and h.job.is_empty(), C.doing(h)[0]); h.rtb = false; h.job = {drop = g.match_t + 200, men = [], look = 0.0}; h.goal = h.pos; g.step(.05); ok("waiting again", h.job.has("drop")); C.sel = [h]; C.order(Vector2(P.x, P.z)); for i in 3: g.step(.1) # far from the camera it is calculated every second or third step
	ok("an order ends the waiting at once", h.job.is_empty() and not h.ord.is_empty())

func _wish_mach() -> void: # planes reach their real top speed high up, also with an AI pilot
	var bad := []; var slow := []
	for f in g.FACS: for ty in ["jet", "lfgt", "hfgt", "cas", "sbomb", "bomber"]: for gen in [1, 0]:
		if gen == 0 and not Map.meta.FAC[f].odef.has(ty): continue
		var u: Ent = g.make_unit(ty, 0, Vector3(0, 11000, 0), 0.0, false, gen, f); u.extra = true; u.op = {}; u.gnd = false; u.is_player = true; u.fwd = Vector3(0, 0, 1); u.speed = u.d.spd; u.throttle = 1.01
		if u.d.fly.has("mach"):
			var t := 0.0; var t9 := 0.0
			while t < 900: g.fly(u, Vector3(0, 0, 1), .1); u.pos = Vector3(0, 11000, 0); t += .1; if t9 == 0 and g.mach(u) > u.d.fly.mach * .95: t9 = t
			var m: float = g.mach(u); print("MACH %-24s wanted %.2f, flies %.2f (%d km/h) at 11 km, 95%% after %.0f s" % [u.d.n, u.d.fly.mach, m, u.speed * 3.6, t9]); if absf(m - u.d.fly.mach) > .08: bad.append(u.d.n)
			if g.kind(ty) != "bomber" and (t9 == 0 or t9 > 260): slow.append(u.d.n)
		u.is_player = false; u.alive = false; u.node.queue_free()
	ok("every fast plane reaches its Mach number at 11 km", bad.is_empty(), str(bad)); ok("fighters in a few minutes", slow.is_empty(), str(slow))
	# an AI pilot on a long way
	var b: Dictionary = g.sites[0][0]; var to := Vector2(b.x, b.z); var far := 0.0; for s in g.sites[0]: var d := Vector2(s.x - b.x, s.z - b.z).length(); if d > far: far = d; to = Vector2(s.x, s.z)
	print("way of %d km" % (far / 1000))
	for q in [["us", "lfgt"], ["us", "hfgt"], ["ru", "hfgt"], ["cn", "jet"], ["ru", "sbomb"]]:
		g._origin(b.x, b.z); var u: Ent = g.make_unit(q[1], 0, Vector3(0, 3000, 0), 0.0, false, 1, q[0]); u.extra = true; g.ops.lift(u, 3000.0); g.ops.fill(u); u.speed = u.d.spd; var o := Map.local(to.x, to.y); u.fwd = Vector3(o.x, 0, o.z).normalized(); u.ord = g.tr.order_at(to.x, to.y); u.ord.keep = true; u.direct = true; g.live.append(u); g.pick_goal(u)
		var top := 0.0; var t := 0.0; var late := 0.0; var near := 1e9
		while t < 1500 and u.alive:
			g.step(.1); t += .1; top = maxf(top, g.mach(u)); var d := Vector2(to.x - u.pos.x - Map.ox, to.y - u.pos.z - Map.oz).length(); if d < near: near = d; late = u.speed
			if int(t * 10) % 100 == 0: await frames(1)
			if near < 1500: break
		ok("%s with an AI pilot" % u.d.n, u.alive and top > (1.75 if far > 1.2e5 else 1.4) * minf(1, u.d.fly.mach / 2.0) and near < 1500 and late < 430, "Mach %.2f, %.0f s, passes at %.0f m with %.0f m/s, now %.0f m high" % [top, t, near, late, u.pos.y]); if u.alive: u.alive = false; u.node.queue_free(); g.step(.05)

func _wish_ships() -> void: # ships sail at full speed, alone and with escorts
	var best := -1; var c: Array = []
	for q in Map.meta.SEA:
		if not g.ops.deep(Map.local(q[0], q[1])): continue
		var k := 0; for x in range(-9, 10, 3): for z in range(-9, 10, 3): if Map.in_bounds(Map.local(q[0] + x * 1000, q[1] + z * 1000)) and Map.height(q[0] + x * 1000, q[1] + z * 1000) < -12: k += 1
		if k > best: best = k; c = q
	g._origin(c[0], c[1]); var go := func(v: Ent, secs: float) -> float:
		var m := 0.0; for i in int(secs / .1): v.goal = v.pos + Vector3(sin(i / 5000.0), 0, cos(i / 5000.0)) * 6000; v.routed = true; g.step(.1); if i > secs * 9: m = maxf(m, v.speed); if i % 60 == 0: await frames(1)
		return m
	var s: Ent = g.make_unit("ship", 0, Vector3(0, 0, -6000), 0.0, false, 1, "us"); s.extra = true; s.ord = g.tr.order_at(c[0], c[1] + 20000); g.live.append(s); var v: float = await go.call(s, 120.0); ok("a destroyer alone sails at 70 km/h", v * 3.6 > 68, "%.0f km/h" % (v * 3.6))
	var D := []; for i in 3: var e: Ent = g.make_unit("ship", 0, s.pos + Vector3(-900 + 900 * i, 0, -700), 0.0, false, 1, "us"); e.extra = true; D.append(e); g.live.append(e)
	g.step(.05); for e in D: g.tr.escort(e, s)
	v = await go.call(s, 700.0); var off := 0.0; for e in D: off = maxf(off, Vector2(e.goal.x - e.pos.x, e.goal.z - e.pos.z).length())
	ok("with three destroyers around it nearly as fast", v * 3.6 > 64, "%.0f km/h" % (v * 3.6)); ok("and they keep their places", off < 400, "%.0f m" % off)

func _wish_arms(w: Vector2) -> void: # the camera behind a unit shows its weapons
	var C = g.cmd; g.set_process(true); g.still = true
	for q in [["mlrs", 0.0], ["tank", 0.0], ["kam", 0.0], ["jet", 900.0], ["ship", 0.0], ["uh60", 60.0]]:
		var u := _mine(q[0], w); u.pos.y += q[1]; if q[0] == "jet": g.ops.lift(u, 900.0); g.ops.fill(u)
		if q[0] == "mlrs": u.ammo[0] = 0; u.rel[0] = u.w[0].rel * .4
		if q[0] == "tank": u.ammo[1] = 3
		g.step(.02); C.sel = [u]; if C.fol != null: C.unfollow()
		C.follow(); await frames(8); var S: Array = range(u.w.size()).map(func(i): return "%s: %s" % [u.w[i].n, g.hud.w_state(u, i)]); ok("weapons of %s" % u.d.n, S.all(func(s): return not s.ends_with(": ")) and C.fol == u, str(S)); await snap("wish_arms_" + q[0]); C.unfollow(); u.alive = false; u.node.queue_free(); await frames(1)

func _wish_list(w: Vector2) -> void: # many missiles in the air: a list to pick from, and the small map
	var C = g.cmd; var X = g.sht; g.set_process(true); g.still = true; C.look(w.x, w.y); var all := []; var K: Array = g.W.keys().filter(func(k): return g.W[k].k == "missile" and g.alm.kind(g.W[k]) in ["cruise", "ballistic", "ship", "rocket", "missile"]).slice(0, 12); var T := []
	for i in 12:
		var a := i * TAU / 12; var to := Vector3(sin(a), 0, cos(a)) * (9000 + 5000 * i); to.y = Map.ghw(to)
		for k in 1 + i % 4: var p := _cruise(a, -3000.0 - 300 * k, Vector3.ZERO, g.W[K[i]], 0); p.vel = -p.vel; p.vel = Vector3(sin(a), 0, cos(a)) * p.w.spd; p.pos.y += 700; p.tpt = to; all.append(p)
	g.follow(all[0]); await frames(6); ok("lines for groups", X.L.size() >= 8 and X.L.size() <= 12 and X.L.reduce(func(n, q): return n + q.P.size(), 0) == all.size(), "%d lines for %d missiles" % [X.L.size(), all.size()]); ok("the heavy ones first", range(X.L.size() - 1).all(func(i): return X.L[i].r >= X.L[i + 1].r)); await snap("wish_list")
	var i := -1; for q in mini(9, X.L.size()): if X.L[q].P.size() > 1: i = q; break
	var G: Array = X.L[i].P; g._keydown(KEY_1 + i as Key); ok("a number follows that group", is_same(g.shot.p, G[0]) or G.any(func(p): return is_same(p, g.shot.p))); var p1: Dictionary = g.shot.p; g._keydown(KEY_1 + i as Key); ok("again: the next one of it", not is_same(p1, g.shot.p) and G.any(func(p): return is_same(p, g.shot.p))); await frames(4)
	ok("groups of units stay as they are", C.groups.is_empty()); mouse(X.pos + Vector2(60, 6 + X.HIGH * 1.5), 1, true); mouse(X.pos + Vector2(60, 6 + X.HIGH * 1.5), 1, false); await frames(2); ok("a click picks the first line", X.L[0].P.any(func(p): return is_same(p, g.shot.p)))
	if X.L.size() > 9: g._keydown(KEY_0); ok("0 turns the page", X.page == 1 and X.lines() == X.L.size() - 9); await frames(3); await snap("wish_list2"); g._keydown(KEY_0); ok("and back", X.page == 0)
	await frames(3); var m = g.hud.mm; ok("a small map in the missile view", m.visible and m.get_rect().size.x == 240 and g.hud.mm_c.distance_to(Vector2(g.shot.p.pos.x + Map.ox, g.shot.p.pos.z + Map.oz)) < 50, str(m.get_rect())); ok("with the target on it", X.way(g.shot.p) < g.hud.mm_s / 2, "%.0f m, %.0f wide" % [X.way(g.shot.p), g.hud.mm_s])
	var s0: float = X.span(); var d0: float = g.shot.d; await _wheel(X.frame(g.hud.size).get_center()); ok("the wheel over it zooms only the map", X.span() < s0 and g.shot.d == d0, "%.0f to %.0f" % [s0, X.span()]); await _wheel(g.hud.size / 2); ok("elsewhere the camera", g.shot.d < d0, "%.1f, %.1f" % [d0, g.shot.d]); g._keydown(KEY_BRACKETLEFT); ok("and with the keys", is_equal_approx(X.span(), s0) or X.span() > s0 * .9)
	g._keydown(KEY_TAB); ok("Tab goes on as before", g.shot != null); g.shot = null; await frames(2); ok("the map is gone", not m.visible)

# ---------------- shaders that are made ready at the start (warm.gd) ----------------
func warm() -> void: # what is still made ready in the middle of a battle, and how late that picture is. Alone. --plain: without the warm-up, to compare. For a cold card start it with APPDATA and LOCALAPPDATA set to an empty folder
	var plain := "--plain" in OS.get_cmdline_user_args(); var W = g.wrm; print("SIM at the menu ", W.count(), " (canvas, mesh, surface, draw, specialization)")
	if not plain:
		W.begin(); await frames(3); ok("cover over everything", W.visible and W.on); await snap("warm_cover"); while W.on: await frames(1)
		await snap("warm_menu"); ok("cover gone again", not W.visible and W.key == W.looks()); ok("nothing left at the camera", g.cam.get_children().all(func(n): return n.is_queued_for_deletion() or n is Camera3D)); print("SIM warm-up %.2f s, %d shaders, now %s" % [W.took, W.made, W.count()])
		var was: int = g.opt.v.aa; g.opt.v.aa = 2; g.opt.apply(); ok("again when a setting needs it", W.on); g.opt.v.aa = was; g.opt.apply(); await frames(2); while W.on: await frames(1)
		ok("and back", W.key == W.looks()); var n: Array = W.count(); g.opt.v.beep = 40; g.opt.apply(); await frames(10); ok("not for other settings", not W.on and W.count() == n, "%s %s" % [n, W.count()])
	g.opt.v.merge({vsync = false, fps = 0}, true); g.opt.apply(); g.S.prog = false; g.S.size = 32; g.S.start = 32; g.S.role = "command"; g.S.mode = "capture"; g.S.fb = "us"; g.S.fr = "ru"; g.S.side = "th"; seed(5); g.hud.menu.hide(); g.start(); await frames(60)
	var f: Dictionary = g.points.filter(func(p): return p.n == "Aranyaprathet")[0]; g.cmd.look(f.x, f.z, 120); await frames(200); print("SIM camera at a flag ", W.count()); var c := Map.local(f.x, f.z, 0.0); var late := []
	var watch := func(n: String, act: Callable, k: int) -> void:
		var s := []; for i in 30: var t := Time.get_ticks_usec(); await get_tree().process_frame; s.append((Time.get_ticks_usec() - t) / 1000.0)
		s.sort(); var a: Array = W.count(); var t1 := Time.get_ticks_usec(); act.call(); var own := (Time.get_ticks_usec() - t1) / 1000.0; var top := 0.0
		for i in k: var t := Time.get_ticks_usec(); await get_tree().process_frame; top = maxf(top, (Time.get_ticks_usec() - t) / 1000.0)
		var b: Array = W.count(); var d := range(5).map(func(i): return b[i] - a[i]); if d[1] + d[2] + d[3] > 0: late.append(n)
		print("SIM %-34s usual %.1f ms, script %.1f ms, longest picture %.1f ms, new shaders %s" % [n, s[15], own, top, d])
	var i0 := [0]; var at_ := func() -> Vector3: i0[0] += 1; var p := c + Vector3(-60 + i0[0] * 9, 0, 40); p.y = Map.gh(p); return p
	for again in 2:
		print("SIM --- time %d" % (again + 1)); var L := []
		for q in [["tank", 0], ["tank", 1], ["heli", 0], ["jet", 1], ["ship", 0]]: await watch.call("new %s, side %d" % q, func(): var u: Ent = g.make_unit(q[0], q[1], at_.call(), 0.0); u.extra = true; g.live.append(u); L.append(u), 25)
		await watch.call("shell hits the ground", func(): g.fx.boom(at_.call(), 3.0), 25)
		await watch.call("a missile flies", func(): var n: Node3D = g._pnode("aim120"); n.position = at_.call() + Vector3(0, 20, 0), 25)
		await watch.call("a tank is destroyed", func(): g.kill(L[0], null), 40)
		await watch.call("a helicopter is destroyed", func(): g.kill(L[2], null), 40)
		var A: Dictionary = g.sites[0].filter(func(s): return s.structs.any(func(e): return e.type == "air"))[0]; g.cmd.look(A.x, A.z, 200); await frames(90)
		await watch.call("a building is damaged", func(): var e: Ent = A.structs.filter(func(e): return e.alive and not e.aux)[0]; g.damage(e, e.d.hp * .1, null, e.pos, g.W.values().filter(func(w): return w.k == "bomb")[0]), 40)
		await watch.call("a building is destroyed", func(): g.kill(A.structs.filter(func(e): return e.alive and not e.aux)[0], null), 40)
		var T: Vector2 = g.world.temple.spot(Map.meta.TEMPLES[0]); await watch.call("camera jumps to a temple", func(): g.cmd.look(T.x, T.y, 200), 90)
		await watch.call("camera jumps to the sea", func(): g.cmd.look(-60000, Map.hs - 90000, 200), 90)
		await watch.call("back to the flag", func(): g.cmd.look(f.x, f.z, 120), 90)
	if not plain: ok("nothing is made ready in the middle of a battle", late.is_empty(), ", ".join(late))

# ---------------- the research window (tech_view.gd) ----------------
func tree() -> void: # every project has its place, lines go to the right or down, and every page can be read
	g.S.role = "command"; g.S.prog = true; g.S.mode = "capture"; g.S.fb = "mix"; g.S.fr = "ru"; g.hud.menu.hide(); g.start(); await frames(5); var V = g.hud.treev; var T = g.tech; var all := []; var bad := []
	for p in V.PAGES:
		var cells := {}
		for id in V.PAGES[p]:
			all.append(id); var q: Array = V.PAGES[p][id]; if cells.has(q) or q[0] > 3 or q[1] >= V.ROWS: bad.append(id)
			cells[q] = id
		for q in V.lines(p): # nothing in the way between the two
			var a: Array = V.PAGES[p][q[0]]; var b: Array = V.PAGES[p][q[1]]; if not (a[0] < b[0] or (a[0] == b[0] and b[1] == a[1] + 2 and not cells.has([a[0], a[1] + 1]))): bad.append(q)
			for x in range(a[0] + 1, b[0]): if cells.has([x, a[1]]): bad.append(q)
	ok("every project is on a page, once", all.size() == T.TREE.size() and T.TREE.keys().all(func(id): return all.count(id) == 1), "%d of %d, missing %s" % [all.size(), T.TREE.size(), T.TREE.keys().filter(func(id): return not id in all)]); ok("places and lines", bad.is_empty(), str(bad))
	g.view[0] = "us"; T.add(0, "mlrs2"); T.add(0, "fpv2"); g.sup[0] = 600.0; T.update(.05); for i in 40: T.update(1.0)
	g.hud.toggle_tech(); ok("opens where something is running", V.page == V.page_of(T.ident(T.active(0)[0])), V.page); await frames(4); var short := []
	for f in g.FACS: for p in V.PAGES:
		g.view[0] = f; g.hud._pickers(); V.go(p); await frames(2)
		for id in V.PAGES[p]: for i in [0, 2, 3]: var l: Label = V.lab[id][i]; if l.visible and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x > l.size.x + 1: short.append("%s %s: %s" % [f, id, l.text])
		if f == "us": await snap("tree_" + p.to_lower())
	ok("the lines of a card fit into it", V.PAGES.keys().all(func(p): return V.PAGES[p].keys().all(func(id): return V.lab[id][0].get_parent().get_parent().get_combined_minimum_size().y <= V.H)), str(V.lab.bomber2[0].get_parent().get_parent().get_combined_minimum_size())); ok("no name is cut off", short.is_empty(), "%d: %s" % [short.size(), " | ".join(short.slice(0, 14))]); ok("fits", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()) and g.hud.tech_box.scale.x > .9, "%s scale %.2f" % [g.hud.tech_box.get_rect(), g.hud.tech_box.scale.x])
	g.view[0] = "us"; g.hud._pickers(); V.go("Air"); V.tb.bomber2.mouse_entered.emit(); await frames(3); ok("the way to a project is marked", V._wanted().has("uh601") and V._wanted().has("jet2")); await snap("tree_way"); V.tb.bomber2.mouse_exited.emit()
	ok("says what it needs first", "Needs first" in V.tb.bomber2.tooltip_text, V.tb.bomber2.tooltip_text.replace("\n", " / ")); V.tb.bomber2.pressed.emit(); ok("a click queues it with everything", T.queue[0].has("us:bomber2") and T.queue[0].has("us:jet1")); V.tb.bomber2.pressed.emit(); ok("again: out", not T.queue[0].has("us:bomber2"))
	V.tabs.Strikes.pressed.emit(); await frames(2); ok("tabs", V.tb.rkt.visible and not V.tb.jet1.visible); g.hud.toggle_tech(); var top := 0.0; var pic := 0.0; g.opt.v.merge({vsync = false, fps = 0}, true); g.opt.apply()
	for i in 6:
		await frames(8); var t := Time.get_ticks_usec(); g.hud.toggle_tech(); var own := (Time.get_ticks_usec() - t) / 1000.0; for k in 3: var t1 := Time.get_ticks_usec(); await get_tree().process_frame; pic = maxf(pic, (Time.get_ticks_usec() - t1) / 1000.0)
		top = maxf(top, own); g.hud.toggle_tech()
	print("SIM opening the window: script %.1f ms, longest picture %.1f ms" % [top, pic])
	g.S.fb = "us"; g.S.prog = true; g.start(); await frames(5); g.hud.toggle_tech(); await frames(4); await snap("tree_one"); ok("fits with one country", Rect2(Vector2.ZERO, g.hud.size).encloses(g.hud.tech_box.get_rect()) and g.hud.tech_box.scale.x > .9, "%s scale %.2f" % [g.hud.tech_box.get_rect(), g.hud.tech_box.scale.x]); g.hud.toggle_tech(); g.S.prog = false

# ---------------- how long the defences window takes ----------------
func panel() -> void: # --load=: a saved game; without it a new match with 14 defences at every flag and base of Blue
	var slot := ""; for q in OS.get_cmdline_user_args(): if q.begins_with("--load="): slot = q.substr(7)
	if slot != "": if not g.save.load_game(slot): print("no save"); return
	if slot == "":
		g.S.mode = "capture"; g.S.size = 64; g.S.start = 64; g.S.side = "th"; g.S.role = "command"; g.S.prog = true; g.start(); var F = g.fort; g.tech.gift(0) if g.tech.has_method("gift") else null
		for P in F.places(0) + g.points.filter(func(p): return p.owner == 0).map(func(p): return F.post(0, p)):
			if P.has("post"): F.posts[0][P.n] = P
			var i := 0; for ty in ["mgp", "mgp", "atgun", "aaa", "ciws", "ciws", "msl", "pd", "sam", "rdo", "mort", "wtow", "rds", "atgm"]: i += 1; F.put(ty, 0, P.x + cos(i * .45) * 120, P.z + sin(i * .45) * 120, 0.0, "us", P)
	g.hud.menu.hide(); g.hud.spawn_box.hide(); await frames(200); var V = g.hud.fort; var n := 0; for P in g.fort.places(0): n += g.fort.built(P).size()
	print("SIM %d places, %d defences, %d wait" % [V._all().size(), n, g.fort.sets.waits(0).size()])
	var T := {draw = [], refresh = [], tick = []}; g.still = true
	var base := await _frame_ms(120); V.toggle(); await frames(30)
	V.map.draw.disconnect(V._draw); V.map.draw.connect(func(): var a := Time.get_ticks_usec(); V._draw(); T.draw.append((Time.get_ticks_usec() - a) / 1000.0))
	var open := await _frame_ms(240); var res := []
	for k in ["", "mgp", "cond", "zoom"]:
		T.draw = []; T.tick = []; V.arm(k) if k == "mgp" else null; if k == "cond": V.armed = ""; V._cond(true)
		if k == "zoom": V._cond(false); V.span = 600.0
		await frames(20); var ms := await _frame_ms(120); V.t = 99.0; var a := Time.get_ticks_usec(); V._refresh(); var b := Time.get_ticks_usec(); res.append(ms[0])
		print("SIM %-5s frame %.1f ms, draw mean %.2f, refresh %.2f ms" % [k if k != "" else "open", ms[0], T.draw.reduce(func(x, y): return x + y, 0.0) / maxf(1, T.draw.size()), (b - a) / 1000.0], "  process %.2f, worst %.1f" % [ms[1], ms[2]])
	V.toggle(); print("SIM closed frame %.1f ms, process %.2f, worst %.1f" % base); ok("the window costs little", res.all(func(x): return x < base[0] + 3), "%s ms, closed %.1f" % [res, base[0]])
func _frame_ms(n: int) -> Array: # [mean frame, mean of the scripts, worst frame] in ms
	var a := Time.get_ticks_usec(); var p := 0.0; var w := 0.0; var l := a
	for i in n: await get_tree().process_frame; p += Performance.get_monitor(Performance.TIME_PROCESS) * 1000; var b := Time.get_ticks_usec(); w = maxf(w, (b - l) / 1000.0); l = b
	return [(l - a) / 1000.0 / n, p / n, w]
func again() -> void: # 2027-01-01. Cases can run at the same time: 0 an endless match goes on after its end, 1 levels of the AI commander and its playbook, 2 Red without flags builds and attacks, 3 waiting time after a loss for both sides, 4 helipads, 5 F/A-18E
	var C := _case(); for k in 6: if C in [-1, k]: await [_again_end, _again_lev, _again_push, _again_hold, _again_pad, _again_f18][k].call(); g.set_process(true)
func _again_go(f := "us", diff := 1) -> void:
	g.S.size = 24; g.S.start = 8; g.S.role = "command"; g.S.mode = "capture"; g.S.side = "th"; g.S.fb = f; g.S.fr = "ru"; g.S.prog = true; g.S.pts = 0; g.S.diff = diff; g.hud.menu.hide(); g.start(); await frames(5); quiet(); g.S.size = 24; g.set_process(false); g.cmd.set_auto(0)
func _again_end() -> void:
	await _again_go(); var V = g.save; var real: Array = V.files(); var M := {}; for n in real: M[n] = FileAccess.get_md5(V.path(n))
	for p in g.points: p.owner = 0; p.prog = 1.0
	for i in 60: g.step(.05)
	ok("Red without flags but with bases: it goes on", g.state == "cmd", g.state); V.enabled = true; var n0: int = g.main_(1)
	for s in g.sites[1]: for e in s.structs: if e.alive and not e.aux: g.kill(e, null)
	for i in 60: if g.state != "end": g.step(.05)
	var a: String = V.file; V.enabled = false; ok("no flag and no base: Victory", g.state == "end" and n0 > 5, "%d buildings" % n0); ok("the match is saved and stays", a != "" and FileAccess.file_exists(V.path(a)) and not real.has(a), a)
	await frames(4); ok("the window offers to go on", g.can_go_on() and g.hud.on_b.is_visible_in_tree(), g.hud.on_b.text); await snap("again_end"); g.hud.on_b.pressed.emit(); ok("and it does", g.state == "cmd" and not g.hud.end_box.visible, g.state)
	for i in 200: g.step(.05)
	ok("it does not end again at once", g.state == "cmd" and g.back[1] > 500, "%.0f s" % g.back[1]); var T: float = g.back[1]; var P: Dictionary = V.pack(); ok("the time is saved", absf(P.back[1] - T) < .1); g.back[1] = 1.0; for i in 60: g.step(.05)
	ok("Red holds its bases again", g.main_(1) == n0 and g.back[1] == 0 and g.state == "cmd" and g.evt.pick("land").any(func(E): return "come back" in E.s), "%d buildings" % g.main_(1)); var bad := 0; for s in g.sites[1]: for e in s.structs: if e.alive and (not e in g.ents or e.site != s or not is_instance_valid(e.node)): bad += 1
	ok("every building is whole", bad == 0); g.step(.05); g.hud.to_menu(); await frames(3)
	ok("the save of the end loads", V.load_game(a) and V.file == a); g.set_process(false); ok("before the end, without flags for Red", g.state != "end" and g.tech.flags(1) == 0, g.state); await frames(3); DirAccess.remove_absolute(V.path(a)); ok("the real saves are as before", V.files() == real and real.all(func(n): return FileAccess.get_md5(V.path(n)) == M[n]))
func _again_lev() -> void:
	var L := []
	for d in 3: await _again_go("us", d); L.append([g.cap(1), g.brn.pay(1), g.brn.lev(1).rest, g.brn.lev(1).most, g.brn.calm(1), g.brn.lev(1).fort, g.cap(0), g.brn.pay(0)])
	ok("every level is stronger than the one below", L[0][0] < L[1][0] and L[1][0] < L[2][0] and L[0][1] < L[1][1] and L[1][1] < L[2][1] and L[0][2] > L[1][2] and L[1][2] > L[2][2] and L[0][3] < L[1][3] and L[1][3] < L[2][3], str(L)); ok("the player's side is the same at all of them", L.all(func(q): return q[6] == L[0][6] and q[7] == 1.0))
	var B = g.brn; ok("the Veteran has the playbook", B.learned(1) and not B.learned(0) and B.book.order.size() > 20, "%d projects, from %s matches" % [B.book.order.size(), B.book.get("matches")]); ok("it names real things only", B.book.order.all(func(id): return g.tech.TREE.has(id)) and B.book.mix.keys().all(func(ty): return ty in g.ALL) and (B.book.flag.keys() + B.book.base.keys()).all(func(ty): return g.fort.items().has(ty)))
	var id: String = B.study(1); ok("it knows what to study first", id != "" and g.tech.open(1, id), id); g.S.diff = 1; ok("the Regular does not", B.study(1) == "" and not B.learned(1)); g.S.diff = 2
	for i in 30: g.step(.5)
	ok("it never leads the player's units", B.push[0].is_empty() and not B.pushes(0)); var n: int = B.guard(1, true, "gnd"); ok("and how many posts a flag gets", n >= 0, "%d against ground forces at a flag, %d at a base" % [n, B.guard(1, false, "gnd")])
func _again_push() -> void: # the base closest to a flag, with quick production
	await _again_go("us", 1); for p in g.points: p.owner = 0; p.prog = 1.0
	g.sup[1] = 1500.0; g.spawn_t = [1e9, 0.0]; var c: int = g.cap(1); ok("its army does not shrink to nothing", c >= 7, "%d units" % c); var t := 0.0; var units := func() -> Array: return g.ents.filter(func(e): return e.unit and e.alive and e.team == 1 and e.dom != "drone")
	for e in units.call(): g.kill(e, null)
	g.brn.clear(); while t < 700 and (units.call().size() < c - 3 or not g.brn.push[1].get("go", false)): g.step(.1); t += .1; g.sup[1] = maxf(g.sup[1], 300.0); if int(t * 10) % 100 == 0: await frames(1)
	var P: Dictionary = g.brn.push[1]; var U: Array = units.call(); ok("it builds units without a flag", U.size() >= c - 3, "%d of %d" % [U.size(), c]); ok("and sends them together", P.get("go", false) and P.men.size() >= 3, "%d units to %s after %.0f s, km from the gathering place %s" % [P.get("men", {}).size(), P.get("p", {}).get("n", "-"), t, P.get("men", {}).keys().map(func(u): return roundi(u.pos.distance_to(Map.local(P.from.x, P.from.z)) / 1000))]); if not P.get("go", false): return
	var F: Dictionary = P.p; var V: Array = P.men.keys(); ok("nobody walks there", P.from.n == F.n or V.all(func(u): return u.kin != "inf") or g.brn._long(P) < 9000, "%.0f km" % (g.brn._long(P) / 1000)); var d0: float = V.map(func(u): return u.pos.distance_to(g.ppos(F))).min()
	for i in 2000: g.step(.1); if i % 100 == 0: await frames(1)
	var d1: float = V.filter(func(u): return u.alive).map(func(u): return u.pos.distance_to(g.ppos(F))).min(); ok("they drive", d1 < d0 - 300, "%.1f to %.1f km in 200 seconds" % [d0 / 1000, d1 / 1000])
	for u in V: if u.alive: u.pos = g.col.open(g.ppos(F) + Vector3(randf_range(300, 420), 0, randf_range(-150, 150)), 4.0); u.pos.y = Map.stand(u.pos); u.path = PackedFloat64Array(); u.routed = false; u.goal = Vector3.INF
	t = 0.0; while t < 300 and F.owner != 1: g.step(.1); t += .1; if int(t * 10) % 100 == 0: await frames(1)
	var c1: int = g.cap(1); ok("with one flag its limit stays about the same", F.owner != 1 or c1 >= c - 2, "%d, before %d" % [c1, c]); ok("and take the flag", F.owner == 1, "%s after %.0f s, %.2f" % [F.n, t, F.prog])
func _again_hold() -> void: # the waiting time after a loss
	await _again_go(); var F = g.fort; F.auto = [false, false]
	for tm in 2:
		for id in ["gun1", "msl1"]: g.tech.done[tm][g.tech.key(tm, id, g.tech.home(tm))] = true
		var S: Dictionary = g.sites[tm][0]; var q: Vector2 = F.spot(tm, "aaa", S); var e: Ent = F.put("aaa", tm, q.x, q.y, 0.0, g.tech.home(tm), S); g.step(.05); var who: String = ["Blue", "Red"][tm]; ok(who + " could build another", F.hold(tm, S, "aaa") == 0.0)
		g.kill(e, null); var h: float = F.hold(tm, S, "aaa"); ok(who + " has to wait", absf(h - 120) < 2, "%.0f s" % h); g.sup[tm] = 900.0; var p: Vector2 = F.spot(tm, "aaa", S); ok(who + " finds no way around it", p == Vector2.INF and not F.start(tm, "aaa", q.x + 40, q.y)); ok("other types do not wait", F.hold(tm, S, "msl") == 0.0)
		F.t += 121; F.update(1.0); ok(who + " may build again", F.hold(tm, S, "aaa") == 0.0 and F.spot(tm, "aaa", S) != Vector2.INF)
	F.t = 0.0
	F.fund[1] = 900.0; g.sup[1] = 1500.0; var S1: Dictionary = g.sites[1][0]; F.auto = [false, true]; F.down[1][F._key(S1, "aaa")] = F.t + 100; for i in 90: F.t += 1.0; F.think(1); if i % 20 == 0: await frames(1)
	ok("the AI of Red keeps to it", F.jobs.all(func(j): return j.t != 1 or j.ty != "aaa" or not is_same(j.S, S1)), "%d building sites of Red" % F.jobs.size())
func _again_pad() -> void:
	await _again_go(); var F = g.fort; var K = g.pads; g.S.mode = "capture"; for tm in 2: for s in g.sites[tm]: for e in s.structs: if e.aux or not e.w.is_empty(): g.kill(e, null)
	var P: Dictionary = g.points.filter(func(p): return p.owner == 0 and not p.isl)[0]; g._origin(P.x, P.z); g.sup[0] = 900.0; ok("it has to be researched", not F.known(0, "hpad")); g.tech.done[0][g.tech.key(0, "pad1", "us")] = true; var S: Dictionary = F.post(0, P); var q: Vector2 = F.spot(0, "hpad", S)
	ok("room at the flag", q != Vector2.INF, P.n); ok("it is built there", F.start(0, "hpad", q.x, q.y)); var left: float = F.jobs[-1].left; for i in int(left / .1) + 20: g.step(.1)
	var L: Array = K.all(0); ok("and stands", L.size() == 1 and g.fort.posts[0].has(P.n), "%.0f s" % left); if L.is_empty(): return
	var e: Ent = L[0]; var heli := func(ty: String, k: float) -> Ent: var u: Ent = g.make_unit(ty, 0, e.pos + Vector3(300 + k * 60, 60, 200), 0.0, false, 1, "us"); u.extra = false; u.tgt = null; u.ord = g.tr.order_at(P.x + k * 30, P.z, null); u.ord.keep = true; u.ord.done = 1.0; u.goal = Vector3.INF; g.live.append(u); return u
	var wait := func(sec: float, f: Callable) -> float:
		var t := 0.0
		while t < sec: g.step(.05); t += .05; if f.call(): return t; if int(t * 20) % 60 == 0: await frames(1)
		return -1.0
	var a: Ent = heli.call("heli", 0.0); var b: Ent = heli.call("heli", 1.0); a.hp = a.d.hp * .5; var t: float = await wait.call(150.0, func(): return K.still(a) and K.still(b)); ok("two helicopters that hold the flag land", t > 0, "%.0f s; %s, %s" % [t, a.pad, b.pad]); if t < 0: return
	ok("each on its half, on the concrete", a.pad.i != b.pad.i and a.alive and b.alive and absf(a.pos.y - e.pos.y - K.DECK - K.FOOT) < .2 and a.pos.distance_to(K.at(e, a.pad.i)) < 1.5, "%.2f m above the pad, %.1f m apart" % [a.pos.y - e.pos.y, a.pos.distance_to(b.pos)]); var c: Ent = heli.call("heli", 2.0); await wait.call(40.0, func(): return false)
	ok("no room for a third: it hovers", not c.pad.has("e") and c.pos.y - Map.gh(c.pos) > 20, "%.0f m" % (c.pos.y - Map.gh(c.pos))); g.sync(a, .05); ok("their rotors stand still", a.swing == 1.0 and c.swing == 0.0); ok("repaired", a.hp > a.d.hp * .9, "%.0f %%" % (100 * a.hp / a.d.hp)); ok("the list says so", "helipad" in g.cmd.doing(a)[0], str(g.cmd.doing(a)))
	g.cmd.hide(); g.hud.hide(); g.cam.position = e.pos + Vector3(38, 20, 44); g.cam.look_at(e.pos + Vector3(0, 1, 0)); for u in [a, b, e]: g.sync(u, 0) if u.unit else null
	g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 9000); await frames(30); await snap("again_pad"); g.hud.show(); g.cmd.show()
	a.ord = g.tr.order_at(P.x + 6000, P.z + 1000); a.goal = Vector3.INF; t = await wait.call(60.0, func(): return a.pos.distance_to(e.pos) > 900); ok("an order takes it away", t > 0 and a.alive and not a.pad.has("e"), "%.0f s" % t); t = await wait.call(120.0, func(): return K.still(c)); ok("and the third one takes its place", t > 0, "%.0f s" % t)
	var foe := post("tank", 1, e.pos + Vector3(2500, 0, 0)); foe.hp = 1e9; foe.w = []; g.live.append(foe); g.spotted[0][foe] = INF; b.tgt = foe; t = await wait.call(40.0, func(): b.tgt = foe; return b.pos.y - e.pos.y > 25); ok("an enemy makes it take off", t > 0, "%.0f s" % t); g.kill(foe, null)
	for u in [b, c]: u.tgt = null
	t = await wait.call(90.0, func(): return K.still(c)); ok("it comes back when the enemy is gone", t > 0, "%.0f s" % t); c.quiet_t = g.match_t + 30; t = await wait.call(40.0, func(): return c.pos.y - e.pos.y > 20); ok("so does fire", t > 0, "%.0f s" % t); for u in [a, b, c]: u.alive = false; u.node.hide(); g.live.erase(u)
	var v: Ent = heli.call("uh60", 0.0); v.men = 0; v.ord = {}; v.rtb = true; v.goal = Vector3.INF; t = await wait.call(200.0, func(): return v.pos.y - e.pos.y < 2.2 and v.vel.length() < .5); ok("a transport helicopter flies home to it", t > 0 and Vector2(v.pos.x - e.pos.x, v.pos.z - e.pos.z).length() < 14, "%.0f s, %.0f m from its middle" % [t, v.pos.distance_to(e.pos)])
	var d: Dictionary = F.pack(); ok("saved with the defences", d.built.any(func(r): return r[0] == "hpad")); g.kill(e, null); g.step(.05); await wait.call(8.0, func(): return false); ok("nobody stands on a ruin", v.alive and not K.still(v)); ok("its place has to wait, too", F.hold(0, S, "hpad") > 60)
func _again_f18() -> void:
	await _again_go(); var T = g.tech; ok("only the US have it", T.gen(0, "f18") >= -1 and Map.meta.FAC.us.def.has("f18") and g.only("f18") == "us"); ok("not before its research", T.gen(0, "f18") == -1); ok("a place in the tree", T.TREE.has("f182") and g.hud.tb.keys().any(func(k): return str(k).ends_with("f182")))
	g.S.prog = false; g.start(); await frames(5); quiet(); g.set_process(false); g.cmd.set_auto(0); var D: Dictionary = g.udef(0, "f18", 1, "us"); ok("its numbers", D.n == "F/A-18E Super Hornet" and D.fly.mach == 1.6 and D.g == 7.5 and g.tech.price(0, "f18", "us") > 0, "%d supply" % g.tech.price(0, "f18", "us"))
	var KI: Array = g.ld.kits("f18", "us", 1) if g.ld.has_method("kits") else []; ok("its loadouts", Map.meta.LOADS.sets.us.f18.keys() == ["a2a", "a2g", "sead", "ship"], str(KI)); var b: Ent = field(0); var u := hangar("f18", b, "us"); ok("room at the airbase", u != null); if u == null: return
	var s := 0.0; while s < 400 and u.alive and u.gnd: g.step(.05); s += .05; if int(s * 20) % 60 == 0: await frames(1)
	ok("it takes off", u.alive and not u.gnd, "%.0f s" % s); g.ops.home(u); while s < 1500 and u.alive and not u.gnd: g.step(.05); s += .05; if int(s * 20) % 60 == 0: await frames(1)
	ok("and lands", u.alive and u.gnd, "%.0f s, %s" % [s, u.op.get("st", "")]); g.kill(u, null); g.wr.clear(); g.step(.05)
	var c: Array = Map.meta.SEA.filter(func(q): return g.ops.deep(Map.local(q[0], q[1])))[0]; g._origin(c[0], c[1]); var v: Ent = g.make_unit("cv", 0, Vector3.ZERO, 0.0, false, 1, "us"); v.extra = true; v.ord = g.tr.order_at(c[0], c[1]); g.live.append(v); g.step(.05); u = hangar("f18", v, "us"); ok("room on the carrier", u != null and u.op.get("b") == v); if u == null: return
	g.sync(u, 0); g.sync(v, 0); g.hud.hide(); g.cmd.hide(); g.cam.position = u.pos + Vector3(17, 7, 19); g.cam.look_at(u.pos); g.world.update(g.cam.position + Vector3(Map.ox, 0, Map.oz), 40000); await frames(8); await snap("again_f18"); g.hud.show(); g.cmd.show()
	s = 0.0; while s < 300 and u.alive and u.gnd: g.step(.05); s += .05; if int(s * 20) % 60 == 0: await frames(1)
	var low := 1e9; while s < 420 and u.alive: g.step(.05); s += .05; low = minf(low, u.pos.y); if int(s * 20) % 60 == 0: await frames(1)
	ok("it starts from the carrier", u.alive and not u.gnd and u.pos.y > 1000 and low > 6, "%.0f m after %.0f s, lowest %.0f" % [u.pos.y, s, low]); g.ops.home(u); while s < 1600 and u.alive and not u.gnd: g.step(.05); s += .05; if int(s * 20) % 60 == 0: await frames(1)
	ok("and lands on it", u.alive and u.gnd and u.op.get("b") == v, "%.0f s" % s)
