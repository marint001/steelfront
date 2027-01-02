extends Node
# Two commanders on a home network (g.net). The window for it is net_view.gd, who commands a side is in hq.gd.
# The host calculates the whole battle and commands Blue. The guest commands Red: he sends orders (hq.ask -> "o") and draws what he is told. He never runs g.step().
# On the guest's PC the sides are swapped, so he is Blue (team 0) there too and every window, map and message works as in a game alone. The host swaps them while
# he writes: everything in a packet is already as the guest sees it.
# Fog of war: the host sends only what Red may know (`knows`, `wants`). What the guest never saw is not on his PC.
# All packets go over one reliable channel in order: first a unit is made ("u"), then it moves ("r") and changes ("d"). One packet every TICK seconds, a list of messages:
#   go: a match begins     begin: everything has been sent     u, s: a new unit, a new building     r: places of units     d: other fields of a unit (DET)     h: hits of a building
#   b: a missile, shell ... appears    v: where guided ones are    x: one is gone    i: one hit something    z: one was shot down    k: a unit died    e: a drone ended    g: something was taken away
#   S: what belongs to the whole side (_state)     m: messages from hq.gd     end: the match is over
# From the guest: hi (version), ready, o (an order), c (his camera), menu (his menu is open), still (pause), bye
const PORT := 47810     # UDP: the battle
const FIND := 47811     # UDP: "is anybody hosting?"
const HELLO := "steelfront?"
const TICK := .1        # seconds between two packets with places
const SLOW := .5        # seconds in which every unit is asked once for its other fields
const NEAR := 12000.0   # metres from the guest's camera: missiles and shells of the enemy there are drawn even if no radar has them, as in a game alone
const SMALL := 3000.0   # the same for the rounds of guns, own ones too
const CELL := 8000.0    # places are sent relative to a point near the guest's camera, so that they stay exact there
const DET := ["radar", "atm", "gsh", "men", "paid", "flares", "rtb", "off", "direct", "ord", "goal_p", "post", "cargo", "in_v", "gnd", "op", "res", "job", "ride", "back", "rest", "tgt", "los", "routed", "wt", "ammo", "rel", "extra", "shell", "up_t", "up_el", "erect", "bat", "jam", "shd", "out", "mute", "burn", "throttle", "path", "hard", "pi", "goal", "spot", "fall", "quiet_t", "pad"]
const FOE := ["radar", "atm", "gsh", "gnd", "op", "shell", "up_t", "up_el", "erect", "out", "fall", "pad"] # of the enemy only what one can see
const BAD := Color(1, .69, .66); const GOOD := Color(.62, .96, .62)
var g; var on := false; var guest := false; var live := false; var wait := false # on: a match with another PC. live: the host is sending. wait: the battle stands still because the other player has his menu open or is still loading
var port := PORT; var bind := "*"; var lie := "" # the tests: use this PC only, pretend to be another version
var con: ENetConnection = null; var peer: ENetPacketPeer = null; var joined := false # joined: the other PC has the same version
var ear: PacketPeerUDP = null; var ask_t := 0.0; var found := {} # found: address -> seconds since the last answer
var say := ""; var say_c := Color.WHITE # what the window shows
var out := []; var acc := 0.0; var slow := 0.0; var turn := 0; var no := 0 # host: messages for the next packet; numbers of missiles
var sent := {}; var rows := {}; var last := {}; var cam := Vector3.ZERO; var base := Vector2.ZERO; var shot := 0 # sent: what the guest knows, Ent -> its fields as last sent. cam: the guest's camera in world metres, shot: the missile it follows
var hit = null; var surf := ""; var on_unit := 0 # the impact that is going on
var bytes := 0; var most := 0; var secs := 0.0 # sent or received, for the tests and the log
var ids := {}; var shots := {}; var unseen: Ent = null; var old := {}; var ready_ := false # guest: number -> unit, number -> missile, stands for an enemy we do not see
var wish := []; var look_t := 0.0; var menu_was := false; var cam_t := 0.0; var pend := []; var watch := 0.0; var skew := INF; var at0 := 0.0; var at1 := 0.0; var drawn := 0.0; var log_: FileAccess = null; var log_t := 0.0; var keep := {}

func setup(game) -> void: g = game; process_mode = Node.PROCESS_MODE_ALWAYS
static func version() -> String: # both PCs need the same game
	return "%s %s" % [ProjectSettings.get_setting("application/config/version"), FileAccess.get_md5("res://data/meta.json").left(8)]
static func home(ip: String) -> bool: # only PCs of the same home network
	if ip.begins_with("::ffff:"): ip = ip.substr(7)
	if ip.begins_with("172."): var n := int(ip.get_slice(".", 1)); return n >= 16 and n <= 31
	for q in ["10.", "192.168.", "127.", "169.254.", "::1", "0:0:0:0:0:0:0:1", "fe80:", "fc", "fd"]: if ip.to_lower().begins_with(q): return true
	return false
static func mine() -> Array: # addresses of this PC that another one at home can use. Those of programs that simulate a PC end with 1 and come last
	var L := Array(IP.get_local_addresses()).filter(func(q): return not ":" in q and home(q) and not q.begins_with("127.") and not q.begins_with("169.254."))
	return L.filter(func(q): return not q.ends_with(".1")) + L.filter(func(q): return q.ends_with(".1"))
func tell(s: String, c := Color(.86, .88, .8)) -> void: say = s; say_c = c; note(s)
func note(s: String) -> void: # user://network.txt, so that somebody can send it when something went wrong
	if log_ != null: log_.store_line("%s  %s" % [Time.get_time_string_from_system(), s]); log_.flush()
func _log(who: String) -> void: log_ = FileAccess.open("user://network.txt" if not g.testing() else "user://network_test_%s_%d.txt" % [who, port], FileAccess.WRITE); note("Steel Front %s, %s" % [version(), who])

# ---------------- finding each other ----------------
func open() -> bool: # host: wait for the other one
	close(); _log("host"); con = ENetConnection.new(); var e := con.create_host_bound(bind, port, 4, 1)
	if e != OK: con = null; tell("Port %d is taken. Is the game running twice?" % port, BAD); return false
	con.compress(ENetConnection.COMPRESS_ZSTD); ear = PacketPeerUDP.new(); if ear.bind(port + FIND - PORT, bind) != OK: ear = null
	tell("Waiting for the other player"); return true
func look() -> void: # guest: ask who hosts
	if ear == null: ear = PacketPeerUDP.new(); ear.bind(0); ear.set_broadcast_enabled(true); found = {}
func join(ip: String) -> bool:
	ip = ip.strip_edges(); if not ip.is_valid_ip_address(): tell("That is not an address. It looks like 192.168.1.20", BAD); return false
	if not home(ip): tell("Only PCs of your home network", BAD); return false
	close(); _log("guest"); guest = true; con = ENetConnection.new(); if con.create_host(1, 1) != OK: con = null; guest = false; return false
	con.compress(ENetConnection.COMPRESS_ZSTD); peer = con.connect_to_host(ip, port, 1); if peer == null: close(); return false
	tell("Looking for %s" % ip); return true
func _exit_tree() -> void: if g != null and g.hq != null: close()
func close(why := "") -> void: # says goodbye and forgets everything
	if peer != null and con != null:
		if peer.get_state() == ENetPacketPeer.STATE_CONNECTED: _send([["bye"]]); con.flush()
		peer.peer_disconnect_later(); con.service(0); con.flush()
	if con != null: con.destroy()
	if ear != null: ear.close()
	if guest and g.hq != null: g.hq.send = Callable()
	con = null; peer = null; ear = null; joined = false; on = false; guest = false; live = false; wait = false; ready_ = false; out = []; sent = {}; rows = {}; last = {}; hit = null; on_unit = 0; ids = {}; shots = {}; old = {}; near = {}; wish = []; unseen = null; menu_was = false; pend = []; watch = 0.0; skew = INF; at0 = 0.0; at1 = 0.0; drawn = 0.0
	if not keep.is_empty(): for k in keep: g.S[k] = keep[k]
	keep = {}; if why != "": tell(why, BAD)
	if log_ != null: log_.close(); log_ = null
func _notification(what: int) -> void: if what == NOTIFICATION_WM_CLOSE_REQUEST and con != null: close()
func _ear(dt: float) -> void:
	if ear == null: return
	if con == null: # guest: every second to everybody at home
		ask_t -= dt; for k in found.keys(): found[k] += dt; if found[k] > 4: found.erase(k)
		if ask_t <= 0:
			ask_t = 1.0; for q in ["255.255.255.255", "127.0.0.1"] + mine().map(func(a): return a.left(a.rfind(".")) + ".255"): ear.set_dest_address(q, port + FIND - PORT); ear.put_packet(HELLO.to_utf8_buffer())
	while ear.get_available_packet_count() > 0:
		var s := ear.get_packet().get_string_from_utf8().left(80); var ip := ear.get_packet_ip()
		if not home(ip): continue
		if con != null and not guest and not joined and s == HELLO: ear.set_dest_address(ip, ear.get_packet_port()); ear.put_packet(("steelfront! " + version()).to_utf8_buffer())
		elif con == null and s.begins_with("steelfront! "): found[ip.trim_prefix("::ffff:")] = 0.0

# ---------------- the line between them ----------------
var used := 0; var pics := 0 # microseconds and pictures, for the log
func cost() -> float: return used / 1000.0 / maxi(1, pics) # milliseconds a picture
func _process(dt: float) -> void:
	if g == null: return
	_ear(dt); if con == null: return
	var t0 := Time.get_ticks_usec(); _run(dt); used += Time.get_ticks_usec() - t0; pics += 1
func _run(dt: float) -> void:
	for i in 200:
		var E := con.service(0); if con == null or E[0] <= 0: break
		match int(E[0]):
			ENetConnection.EVENT_CONNECT:
				if not guest and (peer != null or not home(E[1].get_remote_address())): E[1].peer_disconnect_now(); continue
				peer = E[1]; peer.set_timeout(0, 20000, 40000) # a PC that builds the map does not answer for some seconds
				if guest: _send([["hi", version() if lie == "" else lie]]); tell("Found, comparing the versions")
			ENetConnection.EVENT_DISCONNECT: if E[1] == peer: _gone(); if con == null: return
			ENetConnection.EVENT_RECEIVE:
				if E[1] != peer: continue
				var b: PackedByteArray = E[1].get_packet(); if guest: bytes += b.size(); most = maxi(most, b.size())
				var L = bytes_to_var(b); if L is Array: _read(L)
				if con == null: return
	if on and live: _host(minf(dt, .1))
	if on and guest and ready_: _guest(dt)
	if on: _stat(dt)
func _send(L: Array) -> void:
	if peer == null or peer.get_state() != ENetPacketPeer.STATE_CONNECTED: return
	var b := var_to_bytes(L); if not guest: bytes += b.size(); most = maxi(most, b.size())
	peer.send(0, b, ENetPacketPeer.FLAG_RELIABLE)
func _stat(dt: float) -> void: # a line for the log every 10 s
	secs += dt; log_t += dt; if log_t < 10: return
	note("%s  %d units, %d in the air, %.0f frames a second, %.0f kB/s, largest %.0f kB, answer after %d ms, %.2f ms a picture" % [g.evt.clock(g.match_t), g.live.size(), g.projs.size(), Engine.get_frames_per_second(), bytes / 1000.0 / maxf(secs, .1), most / 1000.0, peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME) if peer != null else 0, cost()]); used = 0; pics = 0; log_t = 0.0; bytes = 0; most = 0; secs = 0.0
func _gone() -> void: # the other one left, or the network is down
	var was := on; var as_guest := guest; peer = null; note("The other PC is gone")
	if not was:
		if as_guest: close("Nobody answers there. Is the other PC waiting, and does its firewall allow the game on private networks?" if not joined else "The other player closed the game")
		else: joined = false; tell("The other player left. Waiting for another one")
		return
	if as_guest: _leave("The connection to the other PC is lost"); return
	keep = {}; close(); g.hq.drop(); g.hq.two = false; g.tech.auto[1] = true; g.fort.auto[1] = true; g.fort.sets.every(1, ""); g.fort.sets.stop(1); if g.state != "end": g.hud.msg("The other player has left. The computer commands Red from now on", Color(1, .82, .3)); g.hud.msg_t = 9.0
func _leave(why: String) -> void: # guest: back to the menu
	if get_tree().paused: g.hud.howto.close(); g.hud.pause_box.hide(); get_tree().paused = false
	if g.state == "end": close(why); return # the result stays on the screen
	g.hud.to_menu(); g.hud.netv.open(); tell(why, BAD)
func _read(L: Array) -> void:
	for q in L:
		if not q is Array or q.is_empty(): continue
		if guest: _take(q)
		else: _asked(q)
		if con == null: return

# ================= host =================
func _asked(q: Array) -> void: # what the guest wants
	match q[0]:
		"hi":
			if str(q[1]) != version(): _send([["no", version()]]); tell("The other PC has version %s, this one %s" % [str(q[1]).get_slice(" ", 0), version().get_slice(" ", 0)], BAD); return
			joined = true; _send([["ok"]]); tell("The other player is here. Press Start", GOOD); g.fx.beep(950)
		"bye": var p := peer; _gone(); if p != null and con != null: p.peer_disconnect_now() # at once, so that he can join again
		"ready": wait = false; note("The other PC is ready")
		"o": if live and q[1] is Dictionary and g.state == "cmd": g.hq.run(1, q[1])
		"c": if q[1] is Vector3: cam = q[1]; shot = int(q[2]); if Vector2(cam.x, cam.z).distance_to(base) > CELL: base = (Vector2(cam.x, cam.z) / 1000).round() * 1000; rows = {}
		"menu": wait = bool(q[1]); if not g.still: g.hud.msg("The other player has opened the menu" if wait else "The battle goes on", Color(1, .82, .3))
		"still":
			if get_tree().paused: g.hq.msg(1, "The other player has the menu open"); return
			g.still = not g.still; g.hud.msg("The other player %s" % ("paused the battle" if g.still else "lets the battle go on"), Color(1, .82, .3))
func start() -> void: # with the settings of the menu; two commanders take flags from each other
	if not joined: return
	keep = {mode = g.S.mode, role = g.S.role}; g.S.mode = "capture"; g.S.role = "command"; g.hq.two = true; g.hud.menu.hide(); g.hud.netv.box.hide(); g.start(); begin()
func begin() -> void:
	on = true; live = true; wait = true; out = []; sent = {}; rows = {}; last = {}; old = {}; no = 0; turn = 0; acc = 0.0; slow = 0.0; var S: Dictionary = g.S.duplicate(); S.side = g.side(1); S.fb = g.S.fr; S.fr = g.S.fb
	var F: Dictionary = g.points.filter(func(p): return p.owner == 1)[0]; cam = Vector3(F.x, 0, F.z); base = Vector2(F.x, F.z)
	var L := []; for t in 2: L.append(g.sites[1 - t].map(func(s): return s.structs.map(func(e): sent[e] = []; return e.id)))
	out.append(["go", S, g.view[1], L, g.match_t]); _units(); for e in sent.keys(): _fields(e)
	_shots(); _state(true); out.append(["begin"]); _flush()
func _flush() -> void: if not out.is_empty(): _send(out); out = []
func _host(dt: float) -> void: # every frame, also while the battle stands still
	var m := get_tree().paused; if m != menu_was: menu_was = m; g.hq.msg(1, "The other player has opened the menu" if m else "The battle goes on", Color(1, .82, .3))
	watch += minf(dt, .05); slow += dt; var K := sent.keys(); var n := clampi(ceili(K.size() * dt / SLOW), 1, 60); for i in mini(n, K.size()): turn = (turn + 1) % K.size(); _fields(K[turn])
	acc += dt; if acc < TICK: return
	acc = fmod(acc, TICK); _units(); _shots(); _state(slow >= SLOW); if slow >= SLOW: slow = 0.0
	var M: Array = g.hq.fetch(); if not M.is_empty(): out.append(["m", M])
	_flush()

# ---------------- who may be known ----------------
func knows(e: Ent) -> bool: # is Red allowed to know about it?
	return e.team == 1 or e.in_v == null and (not e.unit and not e.aux or g.spotted[1].get(e, 0.0) >= g.match_t or shot != 0 and _at(e.pos).distance_to(cam) < 3000) # the last one: what his missile camera flies over, as in a game alone
func wants(p: Dictionary) -> bool: # missiles, shells and bombs
	var d := _at(p.pos).distance_to(cam); if p.w.k == "bullet" or p.cos: return d < SMALL
	return p.team == 1 or d < NEAR or p.get("seen", -1.0) >= g.match_t
func watched(p: Vector3, r: float) -> bool: return _at(p).distance_squared_to(cam) < r * r # to the guest's camera, as g.near_cam
static func _at(p: Vector3) -> Vector3: return Vector3(p.x + Map.ox, p.y, p.z + Map.oz)
func num(e) -> int: # the number of a unit for the guest: 0 nobody, -1 somebody he does not see. A unit he hears of for the first time is sent before
	if not e is Ent: return 0
	if sent.has(e): return e.id if e.team == 1 or knows(e) or not e.alive else -1
	if e.type == "bridge" or not e.alive or not knows(e): return -1
	_new(e); return e.id

# ---------------- units ----------------
func _new(e: Ent) -> void:
	sent[e] = []; var w := _at(e.pos)
	if not e.unit: out.append(["s", e.id, e.type, e.fac, 1 - e.team, w.x, w.z, e.yaw, e.hp, e.site.get("n", ""), e.site.has("post"), e.aux, e.built]); return
	var D := {}; if e.dom == "drone": var tp: Vector3 = e.px.get("tpt", Vector3.INF); D = {own = num(e.own), w = e.wp.get("key", ""), to = _at(tp) if tp != Vector3.INF else tp}
	out.append(["u", e.id, e.type, e.fac, e.gen, e.kit, 1 - e.team, w, e.yaw, e.hp, e.extra, D])
func _units() -> void: # new ones, places, what is gone
	for e in g.ents: if e.alive and not sent.has(e) and knows(e): _new(e)
	var P := PackedFloat32Array(); var T: Dictionary = g.spotted[1]
	for e: Ent in sent.keys():
		if not e.alive or e.team == 0 and e.unit and e.in_v != null: out.append(["g", e.id]); sent.erase(e); rows.erase(e); continue # died without a bang or unseen, or got into a vehicle
		if e.in_v != null or e.team == 0 and not knows(e): continue
		var s := 0.0; var r: PackedFloat32Array = rows.get(e, PackedFloat32Array())
		if e.team == 0: s = minf(T.get(e, 0.0), 1e9); if e.unit and s < g.match_t: s = -(g.match_t + 1.5) # only his missile camera sees it
		if e.team == 0: if r.size() > 0 and absf(r[12] - s) < 1.0: s = r[12]
		var q := PackedFloat32Array([e.id, e.pos.x + Map.ox - base.x, e.pos.y, e.pos.z + Map.oz - base.y, e.yaw, e.hp, e.speed, e.vel.x, e.vel.y, e.vel.z, e.aim_yaw, e.aim_pitch, s, e.fwd.x, e.fwd.y, e.fwd.z, e.roll, e.pitch])
		if q == r: continue
		rows[e] = q; P.append_array(q)
	out.append(["r", base, P, g.match_t, 0 if g.still or wait or get_tree().paused else g.cmd.speed, watch])
const ROW := 18
func _fields(e: Ent) -> void: # what changed since it was last sent
	if not e.alive or e.team == 0 and not knows(e): return
	if not e.unit: _hits(e)
	var N: Array = DET if e.team == 1 else FOE; var A: Array = sent[e]; var V := []; var L := []; var first := A.is_empty()
	for i in N.size():
		var v = _val(e, N[i]); V.append(v)
		if first and _dull(v) or not first and typeof(A[i]) == typeof(v) and A[i] == v: continue
		L.append(i); L.append(v)
	sent[e] = V; if not L.is_empty(): out.append(["d", e.id, L])
static func _dull(v) -> bool: return v == null or v is bool and not v # a new unit has these already. Not for numbers: they may start with something else
func _val(e: Ent, k: String):
	match k:
		"gsh": return g.ext.slot(e) >= 0
		"goal": return _at(e.goal) if e.goal != Vector3.INF else null
		"fall": return not e.fall.is_empty()
		"op": return {st = e.op.st, b = num(e.op.get("b")), spot = e.op.get("spot", -1), auto = e.op.get("auto", true), t = snappedf(e.op.get("t", 0.0), 1.0)} if e.op.has("st") else null
		"shd":
			var q: Array = g.shd.pack(e); if q.is_empty(): return null
			return [q[0], snappedf(q[1], .5), q[2].map(func(o): return [snappedf(o[0], .5), snappedf(o[1], .5)]), q[3], snappedf(q[4], .5)]
		"rel": return Array(e.rel).map(func(x): return snappedf(x, .5) if is_finite(x) else x)
		"ammo", "res": return Array(e.get(k))
		"wt", "up_t", "bat", "quiet_t", "throttle": return snappedf(e.get(k), 1.0 if k != "throttle" else .1)
	return enc(e.get(k))
func _hits(e: Ent) -> void: # damage of a building and what is out of action
	if e.hits.is_empty() and not e.out and not e.shut and e.todo <= 0 and not last.has(e): return
	var q: Array = [snappedf(e.todo, 5.0), e.hits.size(), e.out, e.shut, snappedf(e.hits[0].work, 5.0) if not e.hits.is_empty() else 0.0, roundi(e.hits.reduce(func(a, h): return a + h.hp, 0.0))]
	if last.get(e) == q: return
	last[e] = q; out.append(["h", e.id, g.rep.pack(e)])
func enc(v, deep := 0): # units, flags, places and weapons as {"@": what, i: which}. What means nothing on another PC becomes null
	match typeof(v):
		TYPE_OBJECT: return {"@": "e", "i": num(v)} if v is Ent else null
		TYPE_VECTOR3, TYPE_CALLABLE, TYPE_RID, TYPE_SIGNAL: return null
		TYPE_ARRAY: return v.map(func(q): return enc(q, deep + 1)) if deep < 6 else null
		TYPE_DICTIONARY:
			if deep > 5: return null
			if v.has("fm") and v.has("prog"): return {"@": "p", "i": v.n}
			if v.has("structs"): return {"@": "s", "i": v.n, "t": 1 - v.get("tm", 1), "p": v.has("post")}
			if v.has("mag") and v.has("key"): return {"@": "w", "i": v.key}
			if v.has("vis"): return {"@": "m", "i": v.get("nid", 0)}
			var D := {}
			for k in v: if not k is String or not k in ["grp", "node", "L"]: var q = v[k]; D[enc(k, deep + 1) if k is Object else k] = snappedf(q, 2.0) if k is String and k in ["t", "still"] and q is float else enc(q, deep + 1)
			return D
	return v

# ---------------- missiles, shells and what they do ----------------
func _born(p: Dictionary, fresh := false) -> void:
	no += 1; p.nid = no; var tp: Vector3 = p.tgt.pos if p.tgt != null and p.tgt.type == "bridge" else p.tpt
	out.append(["b", no, p.w.key, num(p.owner), 1 - p.team, _at(p.pos), p.vel, p.vis, p.life, p.g, p.trail, num(p.tgt) if p.tgt != null else 0, _at(tp) if tp != Vector3.INF else tp, [p.loft, p.mx, p.spd, p.tip, p.arc, p.tof, p.age, p.gb, p.cos, p.turn], fresh, p.itgt.get("nid", 0) if p.itgt != null else 0, p.itgt != null])
func fired(p: Dictionary) -> void: if not p.has("drone") and not p.has("nid") and wants(p): _born(p, true) # called by g.fire: with flash and noise
static func led(p: Dictionary) -> bool: return p.w.k == "missile" or p.gb or p.w.smart or p.itgt != null # it does not fall like a stone, so its place is sent again and again
func _shots() -> void:
	var P := PackedFloat32Array()
	for p in g.projs:
		if p.gone or p.dead: continue
		if not p.has("nid") and wants(p): _born(p)
		if p.has("nid") and led(p): P.append_array(PackedFloat32Array([p.nid, p.pos.x + Map.ox - base.x, p.pos.y, p.pos.z + Map.oz - base.y, p.vel.x, p.vel.y, p.vel.z, p.spd, p.age, 1.0 if p.trail else 0.0]))
	if P.size() > 0: out.append(["v", base, P])
func freed(p: Dictionary) -> void: if p.has("nid"): out.append(["x", p.nid]) # called by g._free_proj
func impact(e, s: String) -> void: on_unit = num(e); surf = s # its number now: it may be dead a moment later
func open_hit(p: Dictionary) -> void: # called by g.evt.begin: what follows until done() is its work
	hit = {p = p, u = on_unit, s = surf, L = [], K = []}; on_unit = 0; surf = ""
func touched(e: Ent) -> void: if hit != null and not hit.L.has(e): hit.L.append(e)
func done() -> void:
	if hit == null: return
	var H = hit; hit = null; var p: Dictionary = H.p; var dr = p.get("drone"); var at: Vector3 = dr.pos if dr != null else p.pos
	if p.w.k == "bullet" and H.K.is_empty() and not (p.has("nid") and H.u != 0): return # his own PC lets rounds hit the ground, and the health is in the places
	if not (p.has("nid") or not H.K.is_empty() or H.L.any(func(e): return e.team == 1) or dr != null and sent.has(dr) or p.w.splash > 0 and _at(at).distance_to(cam) < NEAR): return
	var T: Array = H.L.map(num).filter(func(i): return i > 0)
	out.append(["i", p.get("nid", 0), p.w.key, num(p.get("owner")), 1 - p.team, _at(at), p.vel, H.u, H.s, T, H.K, num(dr) if dr != null else 0])
func _late(e: Ent) -> void: # one of his that came and went between two packets: he hears of both
	if live and e.team == 1 and e.unit and e.in_v == null and not sent.has(e):
		_new(e)
func killed(e: Ent, by, used: bool) -> void: # called by g.kill before the unit is gone
	_late(e)
	if not sent.has(e): return
	if e.team == 0 and not knows(e): return # he sees nothing of it; _units takes it away
	var q := [e.id, num(by) if by != null else 0, used]; sent.erase(e); rows.erase(e)
	if hit != null: hit.K.append(q)
	else: out.append(["k"] + q)
func stopped(p: Dictionary, by) -> void: if p.has("nid"): out.append(["z", p.nid, num(by)]) # shot down
func ended(e: Ent, tx: String, good: bool, lost: bool) -> void: # a drone that did not die by g.kill
	if e.alive and lost: _late(e)
	if sent.has(e): out.append(["e", e.id, tx, good, lost]); sent.erase(e); rows.erase(e)

# ---------------- the whole side ----------------
func _state(all: bool) -> void: # only what changed
	var D := {sup = snappedf(g.sup[1], .5), still = g.still or wait or get_tree().paused, speed = g.cmd.speed, points = g.points.map(func(p): return [-1 if p.owner < 0 else 1 - p.owner, snappedf(-p.prog, .02)])}
	if all:
		var B: Dictionary = g.hq.box; var R: Dictionary = g.recon[1]; var P = B.game.pln; var A = B.game.raid; var T = g.tech
		D.merge({tickets = [g.tickets[1], g.tickets[0]], abil = B.game.abil.duplicate(), recon = [ceilf(R.t), R.x, R.z, R.r], tech = {done = T.done[1].keys(), queue = T.queue[1].duplicate(), run = T.run[1].duplicate(), auto = T.auto[1]},
			yard = [enc(g.yard.jobs[1]), enc(g.yard.stock[1])], forts = g.fort.jobs.filter(func(j): return j.t == 1).map(func(j): return [j.ty, j.f, j.S.n, j.S.has("post"), j.x, j.z, j.yaw, j.left, j.cost, num(j.old)]), fort_auto = g.fort.auto[1], fort_down = g.fort.waits(1), fort_sets = g.fort.sets.tell(1),
			bridges = g.bri.pack().map(func(q): return [q[0], q[1], roundf(q[2]), q[3], snappedf(q[4], 5.0), 0.0]), cmd = [B.cmd.auto, B.cmd.reinf, B.cvy.shape], marks = enc(B.lit.marks), draft = B.ros.draft, intc = [g.intc[1], g.intc[0]],
			mis = _mis(), pln = P.jobs.map(func(j): return [num(j.u), j.at]), raid = [A.on, A.crew.map(num), A.targets.map(func(q): return [num(q.e), q.x, q.z, q.n, q.r, q.sent, q.hit]), A.pace], trips = B.game.flt.pack(num), strikes = B.game.stk.pack(num)})
	var N := {}
	for k in D: if not old.has(k) or old[k] != D[k]: N[k] = D[k]; old[k] = D[k]
	if not N.is_empty(): out.append(["S", N])
func _mis() -> Dictionary: # artillery and air strikes of Red's commander
	var D := {}; for u in g.mis.jobs: if u.team == 1: D[u.id] = g.mis.jobs[u].get("n", 0)
	return D
func finished(win: bool) -> void: # called by g.end_match
	if not live: return
	_units(); _state(true); var L: Array = g.stats.lost; out.append(["m", g.hq.fetch()]); out.append(["end", not win, [L[1].duplicate(), L[0].duplicate()], g.match_t]); _flush(); con.flush(); live = false

# ================= guest =================
func _take(q: Array) -> void: # one message of the host
	match q[0]:
		"ok": joined = true; tell("Connected. The other player starts the match", GOOD); g.fx.beep(950)
		"no": var v := str(q[1]).get_slice(" ", 0); var w := version().get_slice(" ", 0); close("The other PC has version %s, this one %s. Both need the same one" % [v, w] if v != w else "The other PC has another build of version %s. Copy the same file to both" % v)
		"bye": if on: _leave("The other player has left the match")
		else: close("The other player closed the game")
		"go": _go(q)
		"begin": _begin()
		"u": _unit(q)
		"s": _struct(q)
		"r": var d: float = q[5] - watch; skew = d if absf(d - skew) > .4 else lerpf(skew, d, .06); pend.append(q)
		"d": var e: Ent = ids.get(q[1]); if e != null: for i in range(0, q[2].size(), 2): _put(e, (DET if e.team == 0 else FOE)[q[2][i]], q[2][i + 1])
		"h": var e: Ent = ids.get(q[1]); if e != null and e.alive: _damage(e, q[2])
		"b": _shot(q)
		"v": _fly(q)
		"x": var p = shots.get(q[1]); if p != null: _end(p)
		"i": _hit(q)
		"z": var p = shots.get(q[1]); if p != null: g.shoot_down(p, _who(q[2], 0 if p.team == 1 else 1))
		"k": _kill(q[1], q[2], q[3])
		"e": var e: Ent = ids.get(q[1]); if e != null and e.alive: if q[4]: g.lost(e, null)
		"g": _away(ids.get(q[1]))
		"S": for k in q[1]: _side(k, q[1][k])
		"m": for m in q[1]: _message(m)
		"end": g.stats.lost = q[2]; g.match_t = q[3]; g.end_match(q[1])
	if q[0] == "e" and ids.has(q[1]): _drone_end(ids[q[1]], q[2], q[3])
func _go(q: Array) -> void: # the same map and bases as at the host, but with the sides swapped, and no units yet
	keep = g.S.duplicate(); for k in q[1]: g.S[k] = q[1][k]
	if get_tree().paused: g.hud.toggle_pause()
	g.hud.netv.box.hide(); g.hud.menu.hide(); g.hud.end_box.hide(); note("The match begins"); on = true; ready_ = false; ids = {}; shots = {}; old = {}; g.hq.two = false; g.fort.full = false; g.new_match(false, false); g.view[0] = q[2]; g.match_t = q[4]; unseen = Ent.new(); unseen.team = 1; unseen.d = {n = "An unseen enemy", hp = 1.0}; unseen.type = "unseen"
	for t in 2: for i in q[3][t].size(): for k in q[3][t][i].size(): var e: Ent = g.sites[t][i].structs[k]; e.id = q[3][t][i][k]; ids[e.id] = e
	g.hq.send = func(O): _send([["o", O]])
func _begin() -> void:
	g.live = g.ents.filter(func(e): return e.alive and e.in_v == null); g.bri.update(.01); g.cmd.enter(true); ready_ = true; _send([["ready"]])
	if g.ros.empty(): g.hud.army.toggle("new"); g.hud.army._say("Choose a unit, then click a green place: it is there at once. Space starts the battle.")
	else: g.hud.msg("You command your army against the other player", GOOD)
func wpn(k: String) -> Dictionary: return g.W.get(k, g.W.icpt)
func _who(i: int, tm: int): # a unit by its number, somebody unseen, or nobody
	unseen.team = tm; return ids.get(i, unseen if i != 0 else null)
func _unit(q: Array) -> void:
	if ids.has(q[1]): _away(ids[q[1]])
	var w: Vector3 = q[7]; var e: Ent = g.make_unit(q[2], q[6], Map.local(w.x, w.z, w.y), q[8], false, q[4], q[3], q[5]); e.id = q[1]; e.hp = q[9]; e.extra = q[10]; ids[e.id] = e; var D: Dictionary = q[11]
	if D.is_empty(): return
	var W := wpn(D.w); e.own = ids.get(D.own); e.wp = W; e.bat = e.d.get("bat", 60.0); var tp: Vector3 = D.to
	e.px = {w = W, team = e.team, owner = e.own, pos = e.pos, vel = e.vel, tgt = null, tpt = Map.local(tp.x, tp.z, tp.y) if tp != Vector3.INF else tp, dead = false, gone = false, cos = false, itgt = null, city = null, off = Vector3.ZERO, drone = e}; g.drn.list.append(e)
func _struct(q: Array) -> void: # a base defence that was built
	if ids.has(q[1]): _away(ids[q[1]])
	var S: Dictionary = g.fort._place(q[4], q[9], q[10]); var e: Ent = g.fort.put(q[2], q[4], q[5], q[6], q[7], q[3], S); e.built = q[12]; e.aux = q[11]; e.id = q[1]; e.hp = q[8]; ids[e.id] = e; g.col.fell(q[5], q[6], e.r + 2)
# The guest shows everything LATE seconds later than it was at the host. So the next places are already here, and the units glide from one to the other with even speed,
# however unevenly the packets come. watch: seconds by the length of the pictures, as the battle counts them. at1: the time of the host at the next places; at0: that of the picture from which they go there; drawn: that of the latest picture; skew: how far its clock is ahead of ours.
const LATE := .15
func _rows(q: Array) -> void:
	var P: PackedFloat32Array = q[2]; at0 = drawn if at1 > 0 else q[5] - TICK; at1 = q[5]; var d: float = q[3] - g.match_t; g.match_t = q[3] if absf(d) > 1.0 else g.match_t + d * .2; var bx: float = q[1].x; var bz: float = q[1].y
	for i in range(0, P.size(), ROW):
		var e: Ent = ids.get(int(P[i])); if e == null: continue
		e.hp = P[i + 5]; if e.team == 1: _sight(e, P[i + 12], P[i + 1] + bx, P[i + 3] + bz)
		if not e.unit: e.aim_yaw = P[i + 10]; e.aim_pitch = P[i + 11]; continue
		var b := Map.local(P[i + 1] + bx, P[i + 3] + bz, P[i + 2]); e.speed = P[i + 6]; e.vel = Vector3(P[i + 7], P[i + 8], P[i + 9])
		var far: bool = e.pos.distance_squared_to(b) > pow(maxf(60, e.vel.length() * 2), 2) or not rows.has(e)
		rows[e] = [b if far else e.pos, b, at1, P[i + 4] if far else e.yaw, P[i + 4], e.aim_yaw, P[i + 10], e.aim_pitch, P[i + 11], e.fwd, Vector3(P[i + 13], P[i + 14], P[i + 15]), e.roll, P[i + 16], e.pitch, P[i + 17]]
	g.still = q[4] == 0
var near := {} # enemies only the missile camera sees: until when
func _sight(e: Ent, until: float, x: float, z: float) -> void: # we see it at least until then
	if until < 0: near[e] = -until
	if until <= 0: return
	if until >= 9e8:
		if e.aux and g.spotted[0].get(e, 0.0) != INF: g.fog.find(e)
		return
	g.spotted[0][e] = until; g.fog.contacts[e] = [x, z, g.match_t]
func _put(e: Ent, k: String, v) -> void:
	match k:
		"radar": if v: g.eye_.fit(e)
		"atm": if v: g.ext.fit(e)
		"gsh": if v and g.ext.slot(e) < 0: g.ext.arm(e)
		"goal": e.goal = Map.local(v.x, v.z, v.y) if v != null else Vector3.INF
		"fall":
			if v and e.fall.is_empty(): e.fall = {t = 1.0, n = null}; g.haul._open(e)
			elif not v and not e.fall.is_empty(): if is_instance_valid(e.fall.n): e.fall.n.queue_free()
			if not v: e.fall = {}
		"op": var b = ids.get(v.b) if v != null else null; e.op = {} if b == null else {st = v.st, b = b, spot = v.spot, auto = v.auto, t = v.t}
		"shd": if v != null: g.shd.unpack(e, v)
		"ammo", "rel": for i in mini(e.get(k).size(), v.size()): e.get(k)[i] = v[i]
		"res": e.res.assign(v)
		"cargo": e.cargo = v.map(dec).filter(func(c): return c != null)
		"in_v": e.in_v = dec(v); e.node.visible = e.in_v == null
		"ord", "goal_p", "post", "job", "back": var q = dec(v); e.set(k, q if q != null else {})
		"tgt", "ride": e.set(k, dec(v))
		_: if v != null: e.set(k, v)
func dec(v): # the other way round
	match typeof(v):
		TYPE_ARRAY: return v.map(dec)
		TYPE_DICTIONARY:
			match v.get("@", ""):
				"e": return ids.get(v.i)
				"p": var L: Array = g.points.filter(func(p): return p.n == v.i); return L[0] if not L.is_empty() else {}
				"s": return g.fort._place(v.t, v.i, v.p)
				"w": return wpn(v.i)
				"m": return shots.get(v.i)
			var D := {}; for k in v: D[dec(k) if k is Dictionary else k] = dec(v[k])
			return D
	return v
func _damage(e: Ent, a: Array) -> void: # holes in a building, runway closed ...
	var was := [e.out, e.shut]; for h in e.hits: if h.has("pit"): g.rep._free_pit(h.pit)
	g.rep.unpack(e, a); g.rep.show(e); if not ready_ or not g.fog.known(e): return
	var n: String = g.rep.NAME.get(e.type, ""); var s := ""; var bad := true
	if e.todo > 0: pass
	elif e.shut and not was[1]: s = "%s closed · %s" % [n, g.rep.mins(g.rep.eta(e))]
	elif e.out and not was[0]: s = "%s out of action · %s" % [e.d.n, g.rep.mins(g.rep.eta(e))]
	elif was[1] and not e.shut and e.team == 0: s = "%s open again" % n; bad = false
	elif was[0] and not e.out and e.team == 0: s = "%s works again" % e.d.n; bad = false
	if s != "": s = "%s: %s" % [e.site.get("n", ""), s]; g.hud.msg(s, g.rep.RED if bad and e.team == 0 else g.rep.GREEN); g.evt.note("land", s, g.evt.at(e.pos), 0 if not bad else 1 - e.team)
func _away(e: Ent) -> void: # retired, sold, replaced, or lost where we did not see it
	if e == null or not e.alive: return
	near.erase(e); if not e.unit and not e.built: e.alive = false; e.hp = 0; g.wr.ruin(e); return
	ids.erase(e.id); rows.erase(e); g.drn.list.erase(e)
	if e.unit: e.alive = false; e.node.queue_free()
	else: g.fort._gone(e)
func _kill(i: int, by: int, used: bool) -> void:
	var e: Ent = ids.get(i); if e == null: return
	if not e.alive: ids.erase(i); return
	if e.in_v != null: e.pos = e.in_v.pos
	for p in g.projs: if p.tgt == e: p.tgt = null; p.tpt = e.pos # it flies on to that place
	g.kill(e, _who(by, 1 - e.team), used); rows.erase(e); if e.unit: ids.erase(i)
func _drone_end(e: Ent, tx: String, good: bool) -> void:
	if e.alive: g.drn._end(e, tx, good)
	ids.erase(e.id); rows.erase(e); g.drn.list.erase(e)

# ---------------- missiles on the guest's screen ----------------
func _shot(q: Array) -> void:
	var w := wpn(q[2]); var at: Vector3 = q[5]; var tp: Vector3 = q[12]; var X: Array = q[13]; var p: Dictionary = g._proj(w, ids.get(q[3]), q[4], Map.local(at.x, at.z, at.y), q[6], q[7], q[8]); shots[q[1]] = p; p.nid = q[1]
	p.g = q[9]; p.trail = q[10]; p.tgt = ids.get(q[11]); p.tpt = Map.local(tp.x, tp.z, tp.y) if tp != Vector3.INF else tp; p.loft = X[0]; p.mx = X[1]; p.spd = X[2]; p.tip = X[3]; p.arc = X[4]; p.tof = X[5]; p.age = X[6]; p.gb = X[7]; p.cos = X[8]; p.turn = X[9]; p.err = Vector3.ZERO
	if q[16]: p.itgt = shots.get(q[15], {w = w, pos = p.pos, vel = Vector3.ZERO, dead = false, gone = false, team = 1 - p.team})
	if not q[14]: return
	g.fx.sfx(w.snd, p.pos, .8) # the shot itself
	if w.k == "bullet": g.fx.muzzle(p.pos, .8 if w.dt == "small" else 1.6)
	elif w.k == "shell":
		g.fx.muzzle(p.pos, 5); if g.near_cam(p.pos, 3000): for k in 8: g.fx.emit(0, p.pos, p.vel.normalized() * randf_range(4, 14) + g.fx.rv(2.5), 1.6, 1, 4.5, Color(.62, .6, .56, .5), 1.6, .6)
	elif w.k == "missile" and g.near_cam(p.pos, 3000): for k in 8: g.fx.emit(0, p.pos, g.fx.rv(3) + Vector3(0, 1, 0), 2, 1, 4, Color(.8, .8, .78, .5), 1.5, .6)
func _fly(q: Array) -> void:
	var P: PackedFloat32Array = q[2]
	for i in range(0, P.size(), 10):
		var p = shots.get(int(P[i])); if p == null: continue
		p.err = Map.local(P[i + 1] + q[1].x, P[i + 3] + q[1].y, P[i + 2]) - p.pos; p.vel = Vector3(P[i + 4], P[i + 5], P[i + 6]); p.spd = P[i + 7]; p.age = P[i + 8]; p.trail = P[i + 9] > 0
		if p.err.length() > maxf(300, p.vel.length()): p.pos += p.err; p.err = Vector3.ZERO
func _end(p: Dictionary) -> void:
	shots.erase(p.nid); if p.gone: return
	if p.itgt != null and not p.dead: g.fx.boom(p.pos, 3)
	g._free_proj(p); g.projs.erase(p)
func _hit(q: Array) -> void: # the same steps as g.impact, with what the host found out
	var at := Map.local(q[5].x, q[5].z, q[5].y); var w := wpn(q[2]); var dr: Ent = ids.get(q[11]) if q[11] != 0 else null; var p = shots.get(q[1])
	if p == null: p = dr.px if dr != null else {w = w, team = q[4], owner = _who(q[3], q[4]), pos = at, vel = q[6], tgt = null, tpt = Vector3.INF, city = null, dead = false, gone = false, cos = false, itgt = null, off = Vector3.ZERO, vis = "none"}
	p.pos = at; if dr != null: dr.pos = at
	g.evt.begin(p); g.alm.open(w, p.team, at, dr.d.n if dr != null else ""); if dr != null: g.evt.with = dr.d.n
	var n := 0; var dead := 0; for i in q[9]: var e: Ent = ids.get(i); if e != null: g.alm.touch(e); g.evt.touch(); n += 1
	var u: Ent = ids.get(q[7]) if q[7] > 0 else null
	for k in q[10]: if ids.has(k[0]) and ids[k[0]].alive: g.alm.touch(ids[k[0]]); g.evt.touch(); dead += 1; _kill(k[0], k[1], k[2])
	g.alm.close(); g.evt.end(); g.burst(p, u, q[8]); if w.splash > 0: g.col.blast(p)
	if q[8] == "ground": g.rep.ground(at, w)
	if g.shot != null and is_same(g.shot.p, p): g.shot_result(p, ("DESTROYED " if not u.alive else "HIT ") + u.d.n if u != null else "SPLASH HIT · %d target%s%s" % [n, "" if n == 1 else "s", ", %d destroyed" % dead if dead > 0 else ""] if n + dead > 0 else "MISS", n + dead > 0)
	if p.has("nid"): _end(p)

# ---------------- everything of our side ----------------
func _side(k: String, v) -> void:
	match k:
		"sup": g.sup[0] = v
		"tickets", "intc": g.set(k, v)
		"still": g.still = v
		"speed": g.cmd.speed = v
		"abil": g.abil = v
		"recon": g.recon[0] = {t = v[0], x = v[1], z = v[2], r = v[3]}
		"points":
			for i in v.size():
				var P: Dictionary = g.points[i]; var o: int = P.owner; P.owner = v[i][0]; P.prog = v[i][1]; g._flag_look(P); if o != P.owner and ready_: g.flag_news(P, o)
		"tech":
			var D := {}; for q in v.done: D[q] = true
			if ready_ and D.size() > g.tech.done[0].size(): g.fx.beep(950)
			g.tech.done[0] = D; g.tech.queue[0] = v.queue; g.tech.run[0] = v.run; g.tech.auto[0] = v.auto; g.hud.tech_t = 0
		"yard": g.yard.jobs[0] = dec(v[0]); g.yard.stock[0] = dec(v[1])
		"forts":
			for j in g.fort.jobs: g.fort._unmark(j)
			g.fort.jobs = []
			for q in v: var j := {ty = q[0], t = 0, f = q[1], S = g.fort._place(0, q[2], q[3]), x = q[4], z = q[5], yaw = q[6], left = q[7], cost = q[8], old = ids.get(q[9]), node = null}; g.fort.jobs.append(j); if j.old == null: g.fort._mark(j)
		"fort_auto": g.fort.auto[0] = v
		"fort_sets": g.fort.sets.told(v)
		"fort_down": g.fort.wait_for(0, v)
		"bridges": _bridges(v)
		"cmd": g.cmd.auto = v[0]; g.cmd.reinf = v[1]; g.cvy.shape = v[2]; g.cmd.ui_t = 0
		"marks": g.lit.marks = dec(v)
		"draft": g.ros.draft = v
		"mis": g.mis.jobs = {}; for i in v: if ids.has(i): g.mis.jobs[ids[i]] = {n = v[i]}
		"pln": g.pln.jobs = []; g.pln.held = {}; for q in v: if ids.has(q[0]): g.pln.jobs.append({u = ids[q[0]], i = 0, T = {}, at = q[1]}); g.pln.held[ids[q[0]]] = [{}, {}]
		"trips": g.flt.unpack(v, func(i): return ids.get(i))
		"strikes": g.stk.unpack(v, func(i): return ids.get(i))
		"raid":
			var R = g.raid; if v[0] or R.on: R.targets = v[2].map(func(q): return {e = ids.get(q[0]), x = q[1], z = q[2], n = q[3], w = "", r = q[4], sent = q[5], hit = q[6]}); R.pace = v[3]
			R.on = v[0]; R.crew = v[1].map(func(i): return ids.get(i)).filter(func(u): return u != null)
func _bridges(L: Array) -> void: # damaged and broken ones; all others stand
	for B in Map.br:
		var Q: Array = L.filter(func(q): return absf(B.a.x - q[0]) < 2 and absf(B.a.y - q[1]) < 2); var up: bool = Q.is_empty() or Q[0][3]
		if B.up and not up:
			var c: Vector3 = g.bri.where(B); g.bri._down(B); g.fx.boom(c, 26); var ours: bool = g.bri.feed[0].has(B.id); var s := "%s%s destroyed" % [g.bri.name_of(B), g.bri.place(B)]
			if ready_: g.evt.note("land", s, g.bri.mid(B), 1 if ours else 0); if ours or g.near_cam(c, 15000): g.hud.msg(s, g.bri.RED if ours else g.bri.GREEN)
		elif up and not B.up: g.bri.mend(B)
		if not Q.is_empty(): B.hp = Q[0][2]; B.fix = Q[0][4]
		else: B.hp = g.bri.most(B)
func _message(m: Array) -> void: # what hq.gd kept for Red's commander
	match m[0]:
		"msg": if m[2] is Color: g.hud.msg(m[1], m[2])
		else: g.hud.msg(m[1])
		"feed": g.hud.feed(m[1], 0, "", 0, "")
		"evt": g.evt.note(m[1], m[2], m[3], m[4])

# ---------------- every picture ----------------
func _guest(dt: float) -> void: # also while his menu is open
	var p := get_tree().paused; if p != menu_was: menu_was = p; _send([["menu", p]])
	var w := [float(g.opt.v.rest), bool(g.opt.v.mute)]; if w != wish: wish = w; for i in 2: g.hq.ask("set", [["rest", "mute"][i], w[i]])
	cam_t -= dt; if cam_t <= 0: cam_t = .2; _send([["c", _at(g.cam.position), g.shot.p.get("nid", -1) if g.shot != null else 0]])
func play(dt: float) -> void: # instead of g.step(): moves everything on until the host says where it really is
	if not ready_ or g.state == "end": return
	var run: float = dt * (0.0 if g.still else g.cmd.speed); g.match_t += run
	watch += dt; var now := watch + skew - LATE; while not pend.is_empty() and (at1 <= now or pend.size() > 20): _rows(pend.pop_front())
	var part := clampf((now - at0) / maxf(.01, at1 - at0), 0, 1.0 if g.still else 1.3) if at0 > 0 else 1.0; drawn = now # a little further than the host said, so that nothing stops when a packet is late
	for e in rows.keys():
		var R: Array = rows[e]; if R[2] < 0: continue # it is there
		if R[2] < at1: R[2] = -1.0
		var j := part if R[2] > 0 else 1.0; var c := minf(1, j); e.pos = R[0].lerp(R[1], j); e.yaw = lerp_angle(R[3], R[4], c); e.aim_yaw = lerp_angle(R[5], R[6], c); e.aim_pitch = lerpf(R[7], R[8], c); e.roll = lerp_angle(R[11], R[12], c); e.pitch = lerp_angle(R[13], R[14], c)
		var f: Vector3 = R[9].lerp(R[10], c); if f.length_squared() > .01: e.fwd = f.normalized()
		if not e.px.is_empty(): e.px.pos = e.pos; e.px.vel = e.vel
	g.live = g.ents.filter(func(e): return e.alive and e.in_v == null); g.grid.clear()
	for e in g.live:
		var K := Vector2i(floori(e.pos.x / 800), floori(e.pos.z / 800)); if g.grid.has(K): g.grid[K].append(e)
		else: g.grid[K] = [e]
		if e.unit: g.sync(e, run); if e.team == 1 and e.node.visible and g.spotted[0].get(e, 0.0) < g.match_t and near.get(e, 0.0) < g.match_t: e.node.visible = false # nobody sees where it is now
		if e.unit: continue
		if e.m.has("turret") and e.type != "ciws": e.m.turret.rotation.y = e.aim_yaw - e.yaw; if e.m.has("pivot"): e.m.pivot.rotation.x = -clampf(e.aim_pitch, -.1, 1.5)
		if e.m.has("dish") and not e.out and e.mute < g.match_t: e.m.dish.rotate_y(run * 1.2)
	for p in g.projs.duplicate(): _glide(p, run)
	g.threats = g.projs.filter(func(p): return not p.dead and not p.cos and p.itgt == null and (p.w.k == "missile" or p.w.k == "bomb" or p.w.k == "rocket" or p.w.indirect) and not (p.tgt and p.tgt.cls == "air"))
	g.fog.update(run); g.alm.update(run); g.evt.update(run); g.shk.update(run, false); g.wr.update(run); g.bri.update(run); g.guide.update(run); _smoke(run)
	look_t -= run; if look_t <= 0: look_t = .5; _radars()
	for q in g.recon: q.t = maxf(0, q.t - run)
	for k in g.abil: g.abil[k] = maxf(0, g.abil[k] - run)
	for j in g.yard.jobs[0]: j.left = maxf(0, j.left - run)
	for j in g.fort.jobs: j.left = maxf(0, j.left - run)
	for e in g.spotted[0].keys(): if not e.alive: g.spotted[0].erase(e)
	for e in g.ents: if not e.alive and e.unit: rows.erase(e); e.release()
	g.ents = g.ents.filter(func(e): return e.alive or not e.unit)
func _glide(p: Dictionary, dt: float) -> void:
	if p.gone or dt <= 0: return
	if not led(p):
		p.age += dt; p.life -= dt; if p.g > 0: p.vel.y -= p.g * dt
		if p.w.k == "rocket": p.trail = p.age < g.ROCKET_BURN
	else: var k: Vector3 = p.err * minf(1, dt * 8); p.pos += k; p.err -= k
	p.pos += p.vel * dt; var h := Map.gh(p.pos)
	if p.pos.y < h: # the host says what it hit; a round of a gun is not worth a message
		if p.w.k == "bullet": p.pos.y = h + .5; g.burst(p, null, "ground"); _end(p); return
		p.pos.y = h; if not led(p): p.vel = Vector3.ZERO; p.g = 0.0
	if p.life < -3 and not led(p): _end(p); return
	g._proj_fx(p, dt)
func _radars() -> void: # who jams and who warns of drones, for the lines and circles on the screen
	g.drn.list = g.drn.list.filter(func(e): return e.alive); g.eye_.t = 0.0; g.eye_.update(.5)
	for i in 2: g.drn.jams[i] = g.live.filter(func(e): return e.team == i and (e.type == "jam" or e.type == "jmst" and not e.out)); g.drn.radars[i] = g.live.filter(func(e): return e.team == i and (e.type == "dradar" or e.type == "rdn" and not e.out))
func _smoke(dt: float) -> void: # from holes in buildings, as in repairs.gd
	for t in 2: for S in g.fort.places(t): for e in S.structs: if not e.hits.is_empty() and e.alive and g.near_cam(e.pos, 6000) and randf() < dt * minf(6, e.hits.size()): var h: Dictionary = e.hits[randi() % e.hits.size()]; if h.r > 2.5: g.fx.emit(0, g.rep.world(e, Vector3(h.x, h.y + 1, h.z)), Vector3(randf_range(-.5, .5), 3, randf_range(-.5, .5)), 6, h.r * .35, h.r * 1.5, Color(.08, .075, .07, .45), .3, .4)
func shift(d: Vector3) -> void: # the local origin moves, see g._origin
	if guest: for e in rows: rows[e][0] -= d; rows[e][1] -= d

# ---------------- pause ----------------
func toggle() -> void: # Space and the buttons
	if on: pause()
	else: g.still = not g.still
func pause() -> void: # either of them may stop the battle and let it go on
	if guest: _send([["still"]]); return
	g.still = not g.still; g.hq.msg(1, "The other player %s" % ("paused the battle" if g.still else "lets the battle go on"), Color(1, .82, .3))
