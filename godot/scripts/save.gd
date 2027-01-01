extends RefCounted
# Saved games in user://, none of them replaces another: "Save game" writes a new file every time (save_<date>), and every match has its own autosave (auto_<date>),
# which only that match writes again. Loading a manual save starts a new autosave too. save, auto and auto_old are files from before 2026-12-30: they are
# still listed and load. A file has a small head for the list (`head`), then everything. Missiles, shells and drones in the air are not kept.
# Positions are stored in world metres. Missile hunt cannot be saved.
const VER := 3 # 1: up to 0.9, research without countries; 2: 0.10 and 0.11, without units being built and the reserve. Both still load
const EVERY := 300.0
var g; var t := EVERY; var file := ""; var enabled := true # file: the autosave of the match being played, "" until there is one
func setup(game) -> void: g = game
func path(slot: String) -> String: return "user://%s.sav" % slot
func can() -> bool: return not g.demo and not g.hq.two and not g.net.on and g.S.mode != "hunt" and g.state in ["play", "cmd", "spawn", "dead"]
func tick(dt: float) -> void:
	if not enabled or not can(): return
	t -= dt
	if t <= 0: autosave()
func autosave() -> void:
	t = EVERY
	if not enabled or not can(): return
	if file == "": file = fresh("auto")
	if write(file): g.hud.feed("Autosaved", 0, "", 0, "")
func finished() -> void: # the match is over. Its autosave stays (owner, 2027-01-01: the match ended and everything was gone); an endless match may go on, in the same file
	if not g.endless(): file = ""
func manual() -> bool: return write(fresh("save")) # the button on the pause screen
func fresh(kind: String) -> String: # a name that no file has yet
	var n := kind + "_" + Time.get_datetime_string_from_system().replace("-", "").replace(":", "").replace("T", "_"); var s := n; var i := 2
	while FileAccess.file_exists(path(s)): s = "%s_%d" % [n, i]; i += 1
	return s
func files() -> Array: # names of all saved games; tests use other names
	var L := []
	for f in DirAccess.get_files_at("user://"): if f.ends_with(".sav") and (f.begins_with("save_") or f.begins_with("auto_") or f in ["save.sav", "auto.sav"]): L.append(f.trim_suffix(".sav"))
	return L
func remove(slot: String) -> void: # the player deletes it in the list
	if slot in files(): DirAccess.remove_absolute(path(slot))
	if slot == file: file = ""
func write(slot: String) -> bool: # through a temporary file, so a crash cannot leave half a save
	var tmp := path(slot) + ".tmp"; var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	var d := pack(); var good := f.store_var({head = true, S = d.S, match_t = d.match_t, when = d.when, unix = d.unix, ver = d.ver}) and f.store_var(d); f.close()
	return good and DirAccess.rename_absolute(tmp, path(slot)) == OK
func read(slot: String, short := false) -> Dictionary: # short: only what the list needs
	if not FileAccess.file_exists(path(slot)): return {}
	var f := FileAccess.open(path(slot), FileAccess.READ)
	if f == null: return {}
	var d = f.get_var(); if d is Dictionary and d.has("head") and not short: d = f.get_var()
	return d if d is Dictionary and d.get("ver", 0) in [1, 2, VER] else {}
func list() -> Array: # [slot, title, details], newest first
	var L := []
	for s in files():
		var d := read(s, true)
		if d.is_empty(): continue
		var m := int(d.match_t / 60); var F: Dictionary = g.FAC
		L.append([s, "Autosave" if s.begins_with("auto") else "Saved game", "%s vs %s · %s · %s · %d h %02d min played · %s" % [F[d.S.fb].adj if F.has(d.S.fb) else "All arsenals", F[d.S.fr].adj if F.has(d.S.fr) else "all arsenals", {capture = "Capture points", destroy = "Destroy infrastructure", city = "City defence", sandbox = "Sandbox"}[d.S.mode], "commander" if d.S.role == "command" else "one unit", m / 60, m % 60, d.when], d.unix])
	L.sort_custom(func(a, b): return a[3] > b[3]); return L

# ---------------- writing ----------------
func _ord(o: Dictionary, idx: Dictionary) -> Dictionary:
	if o.has("back"): return _ord(o.back, idx) # soldiers who jumped out of their carrier, and the carrier that waits for them
	if o.has("hunt"): return _ord(o.orig, idx)
	if o.is_empty() or o.get("guard", false): return {} # guard.gd gives it again
	return {x = o.x, z = o.z, tgt = idx.get(o.tgt, -1), done = o.done, ret = o.ret, prev = _ord(o.prev, idx), esc = idx.get(o.esc, -1), keep = o.keep, stay = o.stay, pat = o.pat, parked = o.get("parked", false), full = o.get("full", false) or o.get("lift", false), trip = [o.trip, o.get("at", 0), o.get("lz", false)] if o.has("trip") else [0, 0, true] if o.has("lz") else [], stk = o.get("stk", 0)}
func pack() -> Dictionary:
	var ents: Array = g.ents.filter(func(e): return (not e.unit and not e.built) or (e.unit and e.alive and e.dom != "drone")); var idx := {}
	for i in ents.size(): idx[ents[i]] = i
	var L := []
	for e in ents:
		if not e.unit: L.append([e.alive, e.hp, g.rep.pack(e)]); continue
		L.append({ty = e.type, gen = e.gen, fac = e.fac, kit = e.kit, radar = e.radar, atm = e.atm, gsh = g.ext.slot(e) >= 0, men = e.men, team = e.team, x = e.pos.x + Map.ox, y = e.pos.y, z = e.pos.z + Map.oz, yaw = e.yaw, hp = e.hp, ammo = Array(e.ammo), rel = Array(e.rel), flares = e.flares, vel = e.vel, speed = e.speed, thr = e.throttle, fwd = e.fwd, rtb = e.rtb, no_ret = e.no_ret, paid = e.paid, shell = e.shell, off = e.off, direct = e.direct, ord = _ord(g.pln.order(e) if g.pln.busy(e) else g.mis.order(e), idx), in_v = idx.get(e.in_v, -1), me = e.is_player})
		var cv: Array = g.cvy.pack(e); if not cv.is_empty(): L[-1].grp = cv
		if e.dom == "jet": L[-1].air = g.ops.pack(e, idx)
		var sd: Array = g.shd.pack(e); if not sd.is_empty(): L[-1].shd = sd
		if e.rest > g.match_t: L[-1].rest = e.rest
		if not e.back.is_empty(): L[-1].back = _ord(e.back, idx)
		if e.spot != Vector2.INF: L[-1].spot = [e.spot.x, e.spot.y]
		var hp: Dictionary = g.haul.pack(e, idx); if not hp.is_empty(): L[-1].haul = hp
	var C = g.cmd; var W := func(n: String) -> Array: return g.get(n).map(func(l): return l.map(func(p): return p.n))
	return {ver = VER, when = Time.get_datetime_string_from_system(false, true).left(16), unix = Time.get_unix_time_from_system(), S = g.S.duplicate(), match_t = g.match_t, bleed = g.bleed, tickets = g.tickets.duplicate(), sup = g.sup.duplicate(), abil = g.abil.duplicate(), stats = g.stats.duplicate(true), cmd_t = g.cmd_t.duplicate(true), intc = g.intc.duplicate(),
		points = g.points.map(func(p): return [p.n, p.owner, p.prog]), focus = W.call("focus"), defend = W.call("defend"), ents = L, tech = g.tech.pack().duplicate(true), forts = g.fort.pack() if g.fort.on() or g.sand.on() else {}, sand = g.sand.pack(), spawn = g.spawn_sel.get("n", ""),
		cam = [g.cam_yaw, g.cam_pitch, g.zoom], cmd = {x = C.x, z = C.z, d = C.d, yaw = C.yaw, pitch = C.pitch, auto = C.auto, reinf = C.reinf, shape = g.cvy.shape}, play = g.state == "play", gone = g.ops.gone.duplicate(true), yard = g.yard.pack(), roster = g.ros.pack(), mark = g.guide.mark.duplicate(), bridges = g.bri.pack(), plan = g.pln.pack(idx), found = g.fog.pack(), raid = g.raid.pack(idx), trips = g.flt.pack(func(u): return idx.get(u, -1)), strikes = g.stk.pack(func(u): return idx.get(u, -1)), lite = g.lit.marks.duplicate(), men = g.tr.men.duplicate(), alarm = g.alm.pack(), temple = g.world.temple.pack(), log = g.evt.pack(), back = g.back.duplicate()}

# ---------------- reading ----------------
func _unord(o: Dictionary, ents: Array) -> Dictionary:
	if o.is_empty(): return {}
	var r: Dictionary = g.tr.order_at(o.x, o.z, ents[o.tgt] if o.tgt >= 0 else null, o.ret, _unord(o.prev, ents)); r.done = o.done; r.keep = o.get("keep", false); r.stay = o.get("stay", false); r.pat = o.get("pat", 0.0); if o.get("parked", false): r.parked = true
	if o.get("full", false): r.full = true
	if o.get("stk", 0) > 0: r.stk = o.stk
	var tp: Array = o.get("trip", []); if not tp.is_empty(): if tp[0] > 0: r.trip = tp[0]; r.at = tp[1]
	if not tp.is_empty() and tp[2]: r.lz = true
	var es: int = o.get("esc", -1); r.esc = ents[es] if es >= 0 else null; return r
func load_game(slot: String) -> bool:
	var d := read(slot)
	if d.is_empty(): return false
	g.hud.netv.close(); for k in d.S: g.S[k] = d.S[k]
	g.hq.two = false; g.fort.full = not d.has("forts") or d.forts.get("full", false); g.new_match(false, false); file = slot if slot.begins_with("auto") else ""; t = EVERY; var n := 0; var S: Array = g.ents.duplicate(); var all := []
	for q in d.ents: # structures come first and in the same order as new_match builds them
		if q is Array:
			var s: Ent = S[n]; n += 1; s.hp = q[1]; all.append(s)
			if not q[0]: s.alive = false; g.wr.ruin(s)
			elif q.size() > 2: g.rep.unpack(s, q[2])
			continue
		var e: Ent = g.make_unit(q.ty, q.team, Map.local(q.x, q.z, q.y), q.yaw, q.me, q.gen, q.get("fac", ""), q.get("kit", "mix")); all.append(e); e.hp = q.hp; e.flares = q.flares; e.vel = q.vel; e.speed = q.speed; e.throttle = q.thr; e.fwd = q.fwd; e.rtb = q.rtb; e.no_ret = q.no_ret; e.paid = q.paid; e.shell = q.get("shell", false); e.off = q.get("off", false); e.direct = q.get("direct", false); e.men = q.get("men", -1)
		if q.get("radar", false): g.eye_.fit(e)
		if q.get("atm", false): g.ext.fit(e)
		if q.get("gsh", false): g.ext.arm(e)
		for i in mini(e.ammo.size(), q.ammo.size()): e.ammo[i] = q.ammo[i]; e.rel[i] = q.rel[i]
		if q.has("shd"): g.shd.unpack(e, q.shd)
		if q.me: g.player = e
	var grps := {}
	for i in all.size():
		if not d.ents[i] is Dictionary: continue
		var q: Dictionary = d.ents[i]; var e: Ent = all[i]; e.ord = _unord(q.ord, all); g.cvy.unpack(e, q.get("grp", []), grps); if q.has("air"): g.ops.unpack(e, q.air, all)
		e.rest = q.get("rest", 0.0); if q.has("back"): e.back = _unord(q.back, all)
		if q.has("spot"): e.spot = Vector2(q.spot[0], q.spot[1])
		if q.has("haul"): g.haul.unpack(e, q.haul, all)
		if q.in_v >= 0: e.in_v = all[q.in_v]; e.in_v.cargo.append(e); e.node.visible = false
	for q in d.points: for p in g.points: if p.n == q[0]: p.owner = q[1]; p.prog = q[2]; g._flag_look(p)
	for k in ["match_t", "bleed", "tickets", "sup", "abil", "stats", "cmd_t", "intc"]: g.set(k, d[k])
	g.stats.merge(g.no_stats()) # older saves: only kills and deaths of the player
	g.abil.erase("z") # older saves: the orbital strike
	for k in ["focus", "defend"]: g.set(k, d[k].map(func(l): return g.points.filter(func(p): return l.has(p.n))))
	g.back = d.get("back", [0.0, 0.0]).duplicate(); g.ops.gone = d.get("gone", [{}, {}]); g.tech.unpack(d.tech); g.yard.unpack(d.get("yard", {})); g.ros.unpack(d.get("roster", {})); g.guide.mark = d.get("mark", {}).duplicate(); g.bri.unpack(d.get("bridges", [])); if d.has("forts") and not d.forts.is_empty(): g.fort.unpack(d.forts)
	g.fog.unpack(d.get("found", [])); g.pln.unpack(d.get("plan", []), all); g.raid.unpack(d.get("raid", []), all); g.flt.unpack(d.get("trips", []), func(i): return all[i] if i >= 0 else null); g.stk.unpack(d.get("strikes", []), func(i): return all[i] if i >= 0 else null); g.lit.marks = d.get("lite", []); if d.has("men"): g.tr.men = d.men.duplicate()
	g.world.temple.unpack(d.get("temple", {})); g.alm.unpack(d.get("alarm", [])); g.evt.unpack(d.get("log", [])); g.live = g.ents.filter(func(e): return e.alive and e.in_v == null); var C = g.cmd; var u: Ent = g.player
	if g.sand.on(): g.sand.begin(); g.sand.unpack(d.get("sand", {}))
	if g.S.role == "command": C.enter(true); C.auto = d.cmd.auto; C.reinf = d.cmd.reinf; g.cvy.shape = d.cmd.get("shape", 0); C.yaw = d.cmd.yaw; C.pitch = d.cmd.pitch; C.look(d.cmd.x, d.cmd.z, d.cmd.d)
	if u != null and d.play:
		g.player = u; g._origin(u.pos.x + Map.ox, u.pos.z + Map.oz); g.cam_yaw = d.cam[0]; g.cam_pitch = d.cam[1]; g.zoom = d.cam[2]; g.lock_c = null; g.lock_t = 0; g.out_t = 0; g.state = "play"; g.cmd.speed = 1; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		g.hud.span = 40000.0 if u.cls == "air" or u.dom == "sea" or u.dom == "jet" else 10000.0
	elif g.S.role != "command":
		for p in g.spawn_points(0): if p.n == d.spawn: g.spawn_sel = p
		g.open_spawn()
	return true
