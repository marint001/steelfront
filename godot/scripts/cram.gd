extends RefCounted
# C-RAM test (g.sand.cram): a Sandbox that attacks blue C-RAMs again and again with red launchers and counts what they do. The owner starts it with cram-test.bat.
# Starts with `--show=cram`. Nothing is made easier here: guns, rockets and launchers follow the same rules as in a match.
const DIST := 6000.0; const PAUSE := 6.0 # metres to the launchers; seconds between two attacks
const KINDS := {grad = ["Grad rockets", "mlrs", 0], tor = ["Guided rockets", "mlrs", 1], spg = ["Howitzer shells", "spg", 1]} # name, red unit, generation
var g; var box: PanelContainer; var info: Label; var last: Label; var btn := {}
var on := false; var guns := 2; var kind := "grad"; var many := 2; var at := Vector2.ZERO
var G: Array = []; var T: Array = []; var L: Array = []; var P: Array = [] # C-RAMs, what stands around them, launchers, their projectiles in the air
var n := {}; var w0 := {}; var wave := 0; var wait := 0.0; var fired := false; var was := {}; var t := 0.0

func start() -> void: # from the main menu, instead of it
	was = {S = g.S.duplicate(), save = g.save.enabled}; g.save.enabled = false # never touches the player's saved games
	g.S.merge({mode = "sandbox", fb = "us", fr = "ru", side = "th", prog = false, size = 32, start = 20}, true); g.hud.menu.hide(); var tip: bool = g.opt.v.tip; g.opt.v.tip = false; g.start(); g.opt.v.tip = tip
	on = true; at = _flat(); g.sand.box.hide(); if box == null: _window()
	box.show(); fresh()
func clear() -> void: on = false; G = []; T = []; L = []; P = []; g = null
func leave() -> void: # back in the menu
	if not on: return
	on = false; if box != null: box.hide()
	G = []; T = []; L = []; P = []; g.save.enabled = was.save; g.S.merge(was.S, true)
func _flat() -> Vector2: # level open ground near a base of ours, always the same place
	var b: Dictionary = g.sites[0][0]; var best := Vector2(b.x, b.z + 5000); var bs := 1e18; var R := RandomNumberGenerator.new(); R.seed = 7
	for i in 3000:
		var p := Vector2(b.x, b.z) + Vector2.from_angle(R.randf() * TAU) * R.randf_range(6000, 40000); var h := Map.height(p.x, p.y)
		if h < 3 or not Map.in_bounds(Map.local(p.x, p.y + DIST)): continue
		var s := 0.0
		for q in [Vector2(120, 0), Vector2(-120, 0), Vector2(0, 120), Vector2(0, -120), Vector2(300, 300), Vector2(-300, -300), Vector2(0, 1500), Vector2(0, DIST), Vector2(150, DIST)]:
			if Map.river(p.x + q.x, p.y + q.y) != Map.NONE: s = 1e18; break
			s += absf(Map.height(p.x + q.x, p.y + q.y) - h)
		if s < bs: bs = s; best = p
	return best

# ---------------- one attack after the other ----------------
func fresh() -> void: # the same again with other numbers
	for p in P: if not p.dead and not p.gone: g._free_proj(p); g.projs.erase(p)
	P = []; g.shot = null; n = {fired = 0, stop = 0, hit = 0, free = 0, near = 0}; w0 = n.duplicate(); wave = 0; if last != null: last.text = " "
	g._origin(at.x, at.y); _build(); g.cmd.yaw = PI; look(); _attack()
func _gone(e: Ent) -> void:
	if e.unit: if e.alive: g.sand.drop(e)
	elif g.ents.has(e): g.fort._gone(e)
	elif e.site.structs.has(e): e.site.structs.erase(e)
func _put(tm: int, ty: String, gen: int, q: Vector2) -> Ent:
	var X = g.sand; var old := [X.team, X.fac, X.gen]; X.team = tm; X.fac = "ru" if tm == 1 else "us"; X.gen = gen; var e: Ent = X._one(ty, q, 0.0 if tm == 0 else PI); X.team = old[0]; X.fac = old[1]; X.gen = old[2]
	if e.unit: e.extra = true; e.ord = g.tr.order_at(q.x, q.y); e.ord.keep = true; g.pick_goal(e) # stays where it is
	return e
func _build() -> void: # everything new and loaded
	for e in G + T + L: _gone(e)
	g.wr.clear(); G = []; T = []; L = []
	for i in guns: G.append(_put(0, "ciws", 1, at + Vector2((i - (guns - 1) / 2.0) * 60.0, 0)))
	for q in [Vector2(-90, 60), Vector2(90, 70), Vector2(-60, -80), Vector2(70, -70)]: T.append(_put(0, "hmv", 1, at + q)) # trucks do not shoot back over 6 km
	for i in many: L.append(_put(1, KINDS[kind][1], KINDS[kind][2], at + Vector2((i - (many - 1) / 2.0) * 45.0, DIST)))
func _attack() -> void:
	wave += 1; w0 = n.duplicate(); fired = false; wait = g.match_t + PAUSE
	for u in L: g.mis._begin(u, 0, at, null)
func step() -> void: # every step of the battle
	if not on: return
	for p in g.projs:
		if p.team == 1 and not p.cos and p.itgt == null and p.w.k != "bullet" and not p.has("cram") and p.owner is Ent and L.has(p.owner): p.cram = false; P.append(p); n.fired += 1; fired = true
	for e in G: if e.alive and not e.sh.is_empty(): for q in e.sh.guns: if q.tgt is Dictionary and q.sw <= 0 and q.tgt.has("cram"): q.tgt.cram = true # a gun shoots at it
	for p in P:
		if p.dead: n.stop += 1
		elif p.gone: n["hit" if hurts(p) else "near" if p.cram else "free"] += 1
	P = P.filter(func(p): return not p.dead and not p.gone)
	if not P.is_empty() or L.any(func(u): return g.mis.jobs.has(u)): wait = g.match_t + PAUSE; return
	if g.match_t < wait: return
	if fired: last.text = "Attack %d: %d fired, %d shot down, %d hit us" % [wave, n.fired - w0.fired, n.stop - w0.stop, n.hit - w0.hit] + ("\nC-RAMs lost: %d of %d" % [G.filter(func(e): return not e.alive).size(), G.size()])
	_build(); _attack()
func hurts(p: Dictionary) -> bool: # came down on or beside something of ours
	return (G + T).any(func(e): return Vector2(e.pos.x - p.pos.x, e.pos.z - p.pos.z).length() < p.w.splash + e.r)

# ---------------- window ----------------
func _window() -> void:
	var h = g.hud; box = PanelContainer.new(); box.add_theme_stylebox_override("panel", h._sb(h.PANEL, 8, 12)); g.cmd.add_child(box); var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; v.add_theme_constant_override("separation", 5); box.add_child(v)
	v.add_child(h._lab("C-RAM test: red launchers fire at you from 6 km away", 16, h.KH)); info = h._lab("", 16, h.INK); v.add_child(info); last = h._lab(" ", 14); v.add_child(last)
	_row(v, "C-RAMs", "g", [[1, "1"], [2, "2"], [3, "3"], [4, "4"], [6, "6"]], func(x): guns = x; fresh())
	_row(v, "Fired", "k", KINDS.keys().map(func(k): return [k, KINDS[k][0]]), func(x): kind = x; fresh())
	_row(v, "Launchers", "m", [[1, "1"], [2, "2"], [4, "4"]], func(x): many = x; fresh())
	_row(v, "Camera", "c", [["r", "Follow a rocket"], ["b", "C-RAM"], ["l", "Launchers"]], func(x): ride() if x == "r" else look(x == "l"))
	v.add_child(h._lab("Space stops and goes on, + and - change the speed, Esc: menu", 13))
func _row(par: Control, name: String, id: String, O: Array, f: Callable) -> void:
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 4); par.add_child(r); var h = g.hud; var c: Label = h._lab(name, 13); c.custom_minimum_size.x = 74; r.add_child(c)
	for o in O:
		var b: Button = h._btn(o[1], func(): f.call(o[0]); t = 0.0); b.toggle_mode = id != "c"; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 13); r.add_child(b); btn[id + str(o[0])] = b
func look(far := false) -> void:
	g.shot = null; g.cmd.look(at.x, at.y + (DIST if far else 0.0), 260.0)
func ride() -> void: # behind the next one that will hit, or any other
	var Q := P.filter(func(p): return not p.dead and not p.gone and (g.shot == null or not is_same(g.shot.p, p)))
	if Q.is_empty(): g.hud.msg("Nothing in the air now"); return
	Q.sort_custom(func(a, b): return a.pos.distance_squared_to(Map.local(at.x, at.y)) < b.pos.distance_squared_to(Map.local(at.x, at.y)))
	var S := Q.filter(func(p): return g.shd.left(p) > 5.0 and g.shd.harms(0, p)); g.follow(S[0] if not S.is_empty() else Q[0])
func text() -> String:
	var real: int = n.stop + n.hit; var away: int = n.free + n.near
	return "Attack %d · in the air: %d\nFired: %d\nShot down: %d%s\nHit your position: %d\nMissed it: %d, of these ignored by C-RAM: %d" % [wave, P.size(), n.fired, n.stop, " (%d%% of those that would hit)" % roundi(100.0 * n.stop / real) if real > 0 else "", n.hit, away, n.free]
func tick(dt: float) -> void: # every frame
	if not on or box == null: return
	box.visible = not g.sand.box.visible; box.reset_size(); box.position = Vector2(14.0 if g.shot != null else g.cmd.size.x - box.size.x - 14, 14) # behind a rocket the small map is on the right
	t -= dt; if t > 0: return
	t = .2; info.text = text()
	for k in btn: if k[0] != "c": btn[k].set_pressed_no_signal(k == "g%d" % guns or k == "m%d" % many or k == "k" + kind)
func over(p: Vector2) -> bool: return on and box != null and box.visible and Rect2(box.position, box.size).has_point(p)
