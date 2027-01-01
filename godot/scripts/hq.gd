extends RefCounted
# Who commands a side (g.hq). Blue belongs to the person at this PC. With `two` a second person commands Red instead of the AI.
# Every order runs through the same functions for both of them. g.me is the side whose commander is at work: always 0, except while something runs for Red.
# What belongs to one commander (the selection, Strict / Balanced / Free, what new units get, plans, raids ...) exists once in the game; the things of the one who
# is not at work wait in `box`. as_(1, f) puts Red's things in place, runs f and puts Blue's back, so the functions themselves need not know about it.
# Orders as data: run(1, {n = name, sel = numbers of the units, a = [...]}). Units are Ent.id in there and places are world metres, so an order can come over a network.
const OWN := {cmd = ["sel", "auto", "reinf", "armed", "drops", "queued", "fol", "hover", "pings", "routes", "groups"], cvy = ["shape"], lit = ["marks"], tr = ["men", "lack"], ld = ["sel"], eye_ = ["want"], ext = ["want", "want_s"], ros = ["news", "draft", "ask", "ask_t", "ask_n", "turn"], game = ["abil", "pln", "raid", "flt", "stk", "aim"]}
const MOST := 200    # messages for Red that are kept until somebody fetches them
const BAD := Color(1, .69, .66)
var g; var two := false; var box := {}; var said := [] # said: what Red's commander is told, [kind, ...]: msg (text, colour), feed (text), evt (what log.gd notes)
var pref := {rest = 0.0, mute = true} # settings of Red's commander that change the rules, as in settings.gd

# ---------------- who ----------------
func led(t: int) -> bool: return g.tr.commanding() and (t == 0 or two) # a person commands this side
func here(t: int) -> bool: return g.state == "cmd" if t == 0 else led(1) # and hears what the units report
func auto(t: int) -> int: return g.cmd.auto if t == g.me else box.cmd.auto
func reinf(t: int) -> bool: return g.cmd.reinf if t == g.me else box.cmd.reinf
func set_(t: int, k: String): return g.opt.v[k] if t == 0 else pref[k] # a setting of the commander of that side

# ---------------- in his place ----------------
func as_(t: int, f: Callable):
	if t == g.me or not two: return f.call()
	_swap(); g.me = t; var r = f.call(); g.me = 1 - t; _swap(); return r
func each(f: Callable) -> void: # for every commander
	f.call(); if two: as_(1 - g.me, f)
func _swap() -> void:
	for k in OWN:
		var o = g if k == "game" else g.get(k); var B: Dictionary = box[k]
		for n in OWN[k]: var v = o.get(n); o.set(n, B[n]); B[n] = v
func begin() -> void: # a new match, before the first units are there
	drop(); if not two: return
	var P = load("res://scripts/plan.gd").new(); var R = load("res://scripts/raid.gd").new(); var F = load("res://scripts/flights.gd").new(); var K = load("res://scripts/strike.gd").new()
	for q in [[P, g.pln], [R, g.raid], [F, g.flt], [K, g.stk]]: q[0].g = g; q[0].tm = 1; q[0].twin = q[1]; q[1].twin = q[0]
	box = {cmd = {sel = [], auto = 1, reinf = true, armed = "", drops = [], queued = false, fol = null, hover = null, pings = [], routes = {}, groups = {}}, cvy = {shape = 0}, lit = {marks = []}, tr = {men = {}, lack = ""}, ld = {sel = {}}, eye_ = {want = false}, ext = {want = false, want_s = false},
		ros = {news = [], draft = 0.0, ask = "", ask_t = 0.0, ask_n = [], turn = -1}, game = {abil = {x = 0.0, v = 30.0}, pln = P, raid = R, flt = F, stk = K, aim = Vector3.ZERO}}
	F.clear(); K.clear(); g.tech.auto[1] = false; g.fort.auto[1] = false
func drop() -> void: # nothing may point at units of a match that is over
	if not box.is_empty(): for q in [box.game.pln, box.game.raid, box.game.flt, box.game.stk]: q.clear(); q.twin = null; q.g = null
	if g.pln != null: g.pln.twin = null
	if g.raid != null: g.raid.twin = null
	if g.flt != null: g.flt.twin = null
	if g.stk != null: g.stk.twin = null
	box = {}; said = []; g.me = 0
func update(dt: float) -> void: # every step: what runs on while the other one is at work
	if not two: return
	var B: Dictionary = box.game.abil; for k in B: B[k] = maxf(0, B[k] - dt)
	if box.ros.draft > 0 and g.match_t > g.ros.DRAFT: box.ros.draft = 0.0
	box.cmd.sel = box.cmd.sel.filter(func(u): return u.alive and u.in_v == null)

# ---------------- what they are told ----------------
func note(k: String, a: Array) -> void: said.append([k] + a); if said.size() > MOST: said = said.slice(said.size() - MOST)
func msg(t: int, s: String, c = null) -> void: # in the middle of the screen
	if t == 1:
		if two: note("msg", [s, c])
	elif c == null: _blue(func(): g.hud.msg(s))
	else: _blue(func(): g.hud.msg(s, c))
func feed(t: int, s: String) -> void: # in the list at the right
	if t == 1:
		if two: note("feed", [s])
	else: _blue(func(): g.hud.feed(s, 0, "", 0, ""))
func _blue(f: Callable) -> void: var was: int = g.me; g.me = 0; f.call(); g.me = was # the windows and messages of this PC are Blue's
func fetch() -> Array: var L := said; said = []; return L

# ---------------- orders as data ----------------
# Every function that gives an order asks `ask` first. Here it says no and the function goes on. On the PC of the second commander `send` is set: the order goes
# there instead, and the same function runs on the PC that calculates the battle, called by _run below.
var send := Callable()
func ask(n: String, a := []) -> bool:
	if not send.is_valid(): return false
	send.call({n = n, a = a, sel = g.cmd.sel.map(func(u): return u.id)}); g.cmd.ui_t = 0; return true
static func num(e) -> int: return e.id if e != null else 0
func gets(ty: String) -> Dictionary: # what the player chose for a new unit, see choose
	return {kit = g.ld.chosen(ty), eye = g.eye_.want, atm = g.ext.want, gsh = g.ext.want_s, men = g.tr.wanted(ty), f = g.fac(g.me)}
func unit(id) -> Ent: # by its number
	for e in g.ents: if e.id == id: return e
	return null
func own(id) -> Ent: var e := unit(id); return e if e != null and e.alive and e.team == g.me else null
func foe(id, x := INF, z := INF) -> Ent: var e: Ent = unit(id) if id > -10 else g.bri.at(x, z, 1 - g.me); return e if e != null and g.cmd.seen(e) else null # only an enemy this side knows, or an order could be used to look for hidden ones
func run(t: int, O: Dictionary): # carries out one order for side t. Returns what the function returns, null when the order makes no sense
	return as_(t, _run.bind(O))
func _run(O: Dictionary):
	var C = g.cmd; var a: Array = O.get("a", []); var S := {}; for id in O.get("sel", []): S[id] = 1
	if O.has("sel"): C.sel = g.live.filter(func(u): return S.has(u.id) and C.selectable(u))
	match O.get("n", ""):
		"order": return C.order(a[0], foe(a[1]), a[2]) if a[1] == 0 or foe(a[1]) != null else 0 # place, enemy or 0, patrol
		"hold": C.hold()
		"release": C.release()
		"home": C.go_home()
		"unload": C.unload()
		"embark": C.embark()
		"aboard": var v := own(a[0]); return C.aboard(C.sel.filter(g.tr.soldier), [v]) if v != null and g.tr.lifts(v) else 0
		"sail": var v := own(a[0]); return C.sail(v) if v != null and g.nav.lander(v) else 0
		"cover": var v := own(a[0]); return C.cover(v) if v != null else 0
		"escort": C.escort(); C.armed = ""
		"shell": C.shell()
		"offroad": C.offroad()
		"auto": C.set_auto(clampi(a[0], 0, 2))
		"reinf": C.reinf = bool(a[0])
		"shape": g.cvy.shape = clampi(a[0], 0, 3)
		"set": if pref.has(a[0]) and typeof(a[1]) == typeof(pref[a[0]]): pref[a[0]] = a[1]
		"art": return g.mis.artillery(a[0], foe(a[1]), C.sel)
		"air": return g.mis.air(a[0], foe(a[1]), C.sel)
		"spy": return g.lit.send(a[0])
		"lift": var s: String = g.haul.call_up(C.sel, a[0]); g.hud.msg(s); return s
		"strike": g.aim = Map.local(a[1].x, a[1].y, maxf(0, Map.height(a[1].x, a[1].y))); g.use_ability(a[0])
		"buy": choose(a[0], a[2]); var L: Array = C.starts(a[0]).filter(func(s): return s.n == a[1][0] and s.kind == a[1][1]); return C.buy(a[0], L[0]) if not L.is_empty() else null # type, [name of the place, its kind], what it gets
		"reserve": choose(a[0], a[1]); return C.reserve(a[0])
		"cancel": return g.yard.cancel(g.me, a[0], a[1])
		"retire": g.hud.msg(g.ros.retire(C.sel))
		"upgrade": g.hud.msg(g.ros.upgrade(C.sel.filter(g.ros.modern)))
		"radar": return g.eye_.buy(C.sel)
		"atm": return g.ext.buy(C.sel)
		"gsh": return g.ext.load_(C.sel)
		"tech": if g.tech.all(g.me).has(a[0]): g.tech.toggle(a[0])
		"tech_auto": g.tech.auto[g.me] = bool(a[0])
		"fort": var old := own(a[3]) if a[3] != 0 else null; return g.fort.start(g.me, a[0], a[1], a[2], old, a[4]) if g.fort.items().has(a[0]) and g.fort.listed(a[0]) and (a[3] == 0 or old != null) else false # type, x, z, number of the old one or 0, country
		"fort_sell": var e := own(a[0]); if e != null and e.built: g.fort.sell(e)
		"fort_stop": for j in g.fort.jobs.duplicate(): if j.t == g.me and absf(j.x - a[0]) < 1 and absf(j.z - a[1]) < 1: g.fort.cancel(j)
		"fort_auto": g.fort.auto[g.me] = bool(a[0])
		"fort_set": return g.fort.sets.add(g.me, a[0], g.fort.sets.place(g.me, a[1], a[2])) # which set, name of the place, is it a flag
		"fort_set_stop": var S2: Dictionary = g.fort.sets.place(g.me, a[0], a[1]) if a[0] != "" else {}; if a[0] == "" or not S2.is_empty(): g.fort.sets.stop(g.me, S2)
		"fort_each": g.fort.sets.every(g.me, a[0])
		"plan": _targets(g.pln, a[0]); g.pln.together = bool(a[1]); return g.pln.launch() # [[enemy or 0, x, z, missiles, weapon], ...], all at once
		"plan_stop": return g.pln.cancel()
		"raid": _targets(g.raid, a[0]); g.raid.pace = clampi(a[1], 0, g.raid.PACE.size() - 1); return g.raid.begin()
		"raid_stop": g.raid.halt("Drone raid stopped")
		"trip": g.flt.draft = g.flt._new(); g.flt.read(g.flt.draft, a[1]); g.flt.cur = g.flt.draft; g.flt.choose(a[0].map(own).filter(func(u): return u != null and g.flt.spare().has(u))); return not g.flt.draft.pick.is_empty() and g.flt.begin()
		"trip_set": g.flt.set_(a[0], a[1])
		"trip_stop": g.flt.halt(a[0])
		"sortie": return g.stk.order(a[0]) # [base, planes, targets, planes picked, planes that stay], see spec in strike.gd
		"sortie_stop": g.stk.halt(a[0])
		_: return null
	return true
func _targets(P, L: Array) -> void:
	P.targets = []
	for q in L:
		var e := foe(q[0], q[1], q[2]) if q[0] != 0 else null; if q[0] != 0 and e == null: continue
		var T: Dictionary = P.add(q[1], q[2], e); T.n = clampi(q[3], 1, P.MOST); T.w = str(q[4]); if T.has("r"): T.r = T.n
func choose(ty: String, q: Dictionary) -> void: # what a new unit gets: {kit, eye, atm, gsh, men, f (country)}; what is left out is as usual
	if q.has("kit"): g.ld.sel[ty] = q.kit
	g.eye_.want = q.get("eye", false); g.ext.want = q.get("atm", false); g.ext.want_s = q.get("gsh", false)
	if q.has("men"): g.tr.choose(ty, q.men)
	else: g.tr.men.erase(ty)
	if q.has("f") and g.mixed(g.me) and q.f in g.FACS: g.view[g.me] = q.f
