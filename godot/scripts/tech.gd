extends RefCounted
# Progression in Capture points: each side starts small with Cold War equipment, spends supply on research it chooses,
# and its unit limit grows with the flags and bases it holds. Technology is never lost; the limit is.
# Several projects run at once: one, and one more for every research centre that works (base defences, forts.gd).
# Equipment is researched per country: a project is "us:tank2", or only "x" for the strikes, which the whole side shares. A side with all arsenals has three trees
# and names the country it means; without one, functions take the country the side has picked (g.fac).
# In the unit role the player also pays for equipment with personal points. Off in the other modes and with "Full army".
const HOME := 5            # flags each side starts with, the ones closest to its bases
const GROW := 10.0         # flags beyond that for the full unit limit
const FREE := ["inf1", "hmv1", "aa1"]
const DRONES := {quad = "Recon quadcopter", fiber = "Fiber FPV drone", hunter = "Hunter drone", lite = "Light spy drone"} # equipment for units that carry drones
const WORKS := {gun1 = "aaa", gun2 = "ciws", msl1 = "msl", msl2 = "pd", bat2 = "sam", abm2 = "abm", rad2 = "rdn", jms2 = "jmst", rds2 = "rds", wat1 = "wtow", atg1 = "atgm", atn1 = "atgun", mor1 = "mort", rkp1 = "rkp", dep1 = "dep", sil1 = "silo", rwy2 = "strip", pad1 = "hpad"} # what the player may place at bases, see forts.gd
const MORE := {gun3 = ["ciws", 4], bat3 = ["sam", 2]} # so many more of this defence at every base of the side (`cap` in forts.gd)
const SHELLS := "gsh2" # guided shells for modern howitzers, named after the shell of the country (extras.gd)
const BIG := "big2" # the largest bomb of China and Russia, loadout "giant" (giant.js); the US researches the plane that carries the MOAB
const LANDS := {ru = "sbomb2"} # who carries the cruise missiles of "land2" and the largest bomb where it is not the bomber
const STRIKES := {x = "Satellite recon", v = "Cruise missile salvo", rkt = "Space rocket", sat = "Spy satellite"} # shared by the whole side. The satellite: build the rocket, build the satellite, launch it (x)
# id = unit type + 1 (Cold War) or 2 (modern), or the key of a strike: [supply, seconds, needs]
const TREE := {
	inf1 = [0, 0, []], hmv1 = [0, 0, []], aa1 = [0, 0, []],
	tank1 = [55, 150, []], uh601 = [55, 150, []], spg1 = [85, 180, ["tank1"]], mlrs1 = [100, 240, ["spg1"]], heli1 = [110, 240, ["uh601"]],
	jet1 = [125, 240, ["uh601"]], bomber1 = [180, 300, ["jet1"]], ship1 = [170, 300, []],
	inf2 = [110, 300, ["tank1"]], hmv2 = [70, 240, ["tank1"]], aa2 = [140, 300, ["tank1"]], tank2 = [225, 450, ["tank1"]], spg2 = [195, 360, ["spg1"]],
	mlrs2 = [280, 540, ["mlrs1", "spg2"]], uh602 = [140, 300, ["uh601"]], heli2 = [250, 450, ["heli1", "uh602"]], jet2 = [365, 600, ["jet1", "aa2"]],
	cas1 = [95, 210, ["uh601"]], cas2 = [230, 390, ["cas1", "aa2"]], lfgt2 = [270, 480, ["jet1", "aa2"]], hfgt2 = [410, 600, ["lfgt2"]], f222 = [540, 720, ["jet2", "hfgt2"]], f182 = [330, 510, ["lfgt2"]], sr712 = [430, 600, ["jet2", "awacs2"]], mc1302 = [420, 600, ["cargo2", "bomber2"]], ch472 = [190, 360, ["uh602"]], sbomb2 = [480, 660, ["bomber1", "lfgt2"]],
	bomber2 = [450, 660, ["bomber1", "jet2"]], ship2 = [560, 1140, ["ship1", "aa2"]],
	quad = [40, 120, []], lite = [75, 180, ["quad"]], fpv2 = [85, 180, ["quad"]], fiber = [110, 210, ["fpv2"]], hunter = [80, 180, ["fpv2"]], jam2 = [80, 180, ["quad"]], dradar2 = [80, 180, ["jam2"]],
	snip1 = [45, 120, []], scout1 = [35, 100, []], snip2 = [90, 210, ["snip1", "inf2"]], scout2 = [80, 210, ["scout1", "inf2"]],
	lcu1 = [60, 150, []], lcu2 = [170, 330, ["lcu1", "tank1"]], rboat1 = [45, 120, []], rboat2 = [110, 240, ["rboat1"]], usv2 = [150, 300, ["rboat1", "quad"]],
	kam2 = [160, 270, ["fpv2"]], kamj2 = [200, 330, ["kam2"]], uav2 = [100, 210, ["quad"]], uavl2 = [240, 360, ["uav2"]], awacs2 = [220, 360, ["jet1", "rad2"]], aew2 = [130, 270, ["jet1", "rad2"]], cv2 = [560, 1140, ["ship2", "jet1"]],
	gun1 = [40, 120, []], msl1 = [90, 210, ["gun1"]], rad2 = [110, 240, ["msl1"]], gun2 = [150, 300, ["msl1"]], msl2 = [160, 300, ["msl1", "rad2"]], bat2 = [260, 420, ["msl2"]], abm2 = [300, 480, ["bat2"]], jms2 = [90, 180, ["jam2"]], rds2 = [45, 120, ["quad"]], wat1 = [50, 150, []], pad1 = [35, 120, []], atg1 = [50, 150, []], atn1 = [40, 120, []], mor1 = [45, 120, []], rkp1 = [110, 240, ["mor1", "mlrs1"]], dep1 = [80, 180, ["spg1"]], rwy2 = [200, 360, ["jet1", "gun2"]], gun3 = [140, 270, ["rwy2", "gun2"]], bat3 = [240, 390, ["rwy2", "bat2"]], apc2 = [90, 240, ["hmv2"]], cargo1 = [110, 240, ["uh601"]], cargo2 = [230, 420, ["cargo1", "uh602"]],
	crz2 = [250, 420, ["mlrs2"]], land2 = [190, 330, ["bomber2"]], big2 = [330, 510, ["bomber2"]], sil1 = [170, 330, ["crz2"]], gsh2 = [130, 270, ["spg2"]],
	rkt = [130, 270, []], sat = [170, 330, ["rkt"]], x = [90, 180, ["sat"]], v = [225, 360, ["ship1"]]}
const ORBIT := 560.0 # what the orbital strike of older saves cost
const PRIZE := .5 # part of the price of what a side destroys that it gets as supply
const BASE := .5; const FLAG := .06 # supply a second: always, and for every flag that is connected to a base
const RESCUE := 4.0 # Capture points: a side that holds no flag at all gets at least this much a second, until it has one again (owner, 2026-12-30). The same for both sides and every army size
const LAST := .35 # part of the full unit limit that a side without flags has at least, as long as a base stands: RESCUE pays for an army that can take flags back. It gets less with every flag up to HOME, so the army does not shrink when it has taken the first one
const LOW := .75; const HIGH := 1.3; const SPREAD := 1.5 # stronger equipment costs more to research: strength ^ SPREAD, between LOW and HIGH times the cost above. Strengths: Map.meta.POWER, made by tools/arsenal.mjs
var g
var done := [{}, {}]; var queue := [[], []]; var run := [{}, {}]; var auto := [false, true]
var pts := 0.0 # the player's own points. run: projects that are paid for, id -> seconds left; without a free place they wait and lose nothing

func setup(game) -> void: g = game
func on() -> bool: return (g.S.mode == "capture" and bool(g.S.prog) or g.S.mode == "city") and not g.demo # City defence needs supply and base defences also with a full modern army
func reset() -> void:
	done = [{}, {}]; queue = [[], []]; run = [{}, {}]; auto = [false, true]; pts = 6.0
	for t in 2: for f in countries(t): for id in FREE: give(t, id, f)
	if g.city.on() and not g.S.prog: for t in 2: for p in all(t): done[t][p] = true
func k() -> float: return clampf(g.S.size / 64.0, .25, 4) # bigger armies earn and spend more, so research keeps its weight

# ---------------- projects and countries ----------------
func countries(t: int) -> Array: return g.FACS if g.mixed(t) else [g.fac(t)]
func key(t: int, id: String, f := "") -> String: return id if STRIKES.has(id) or ":" in id else (f if f != "" else g.fac(t)) + ":" + id
func ident(p: String) -> String: return p.get_slice(":", 1) if ":" in p else p
func land(p: String) -> String: return p.get_slice(":", 0) if ":" in p else ""
func has(t: int, id: String, f := "") -> bool: return done[t].has(key(t, id, f))
func any(t: int, id: String) -> bool: return countries(t).any(func(f): return has(t, id, f)) # in one country at least
func give(t: int, id: String, f := "") -> void: done[t][key(t, id, f)] = true
func all(t: int) -> Array: # every project of the side
	var L := []
	for id in TREE:
		if STRIKES.has(id): L.append(id)
		else: for f in countries(t): if not foreign(id, f): L.append(key(t, id, f))
	return L
func foreign(id: String, f: String) -> bool:
	if ident(id) == BIG: return not Map.meta.BIG.has(f)
	var o: String = g.only(ident(id).left(-1)); return o != "" and o != f # an aircraft of another country
func count(t: int) -> int: return done[t].size() - FREE.size() * countries(t).size() # finished projects, without what everybody starts with
func maker(t: int, ty: String) -> String: # the country a side that has all of them takes a new unit from: mostly one with the modern type, "" when none has it
	var N: Array = countries(t).filter(func(f): return gen(t, ty, f) == 1); var O: Array = countries(t).filter(func(f): return gen(t, ty, f) == 0)
	if N.is_empty() and O.is_empty(): return ""
	return N.pick_random() if O.is_empty() or (not N.is_empty() and randf() < .85) else O.pick_random()

# ---------------- what a side may use ----------------
func gen(t: int, ty: String, f := "") -> int: # -1 locked, 0 Cold War, 1 modern
	var c: String = g.FAC.us.def.get(ty, {}).get("side", "") # launchers of Thailand and Cambodia: only for the army that fights for that country, with the modern rocket launcher of any arsenal
	if c != "": return -1 if c != g.side(t) or (on() and not any(t, "mlrs2")) else 1
	var o: String = g.only(ty); if o != "" and o != (f if f != "" else g.fac(t)): return -1
	if not on() or has(t, ty + "2", f): return 1
	return 0 if has(t, ty + "1", f) else -1
const AIR := ["heli", "jet", "bomber", "cas", "lfgt", "hfgt", "sbomb", "f22", "f18"]
func air_max(t: int) -> int: # Cold War air forces are small, until modern jets or attack helicopters are researched
	return 9999 if not on() or any(t, "jet2") or any(t, "lfgt2") or any(t, "heli2") else maxi(1, roundi(limit(t) / 8.0))
func air_ok(t: int, ty: String, cnt: Dictionary) -> bool: return not ty in AIR or AIR.reduce(func(n, k): return n + cnt.get(k, 0), 0) < air_max(t)
func strike_ok(t: int, id: String, f := "") -> bool: return not on() or has(t, id, f)
func price(t: int, ty: String, f := "") -> int: return int(Map.meta.COST_OLD[ty] if gen(t, ty, f) == 0 else Map.meta.COST[ty])
func limit(t: int) -> int:
	if not on(): return int(g.S.size)
	if g.city.on(): return g.city.limit(t)
	var b: int = g.sites[t].filter(func(s): return s.structs.any(func(e): return e.alive and not e.aux)).size(); var f := flags(t)
	if b + f == 0: return 0
	var n := maxi(1, roundi(g.S.start * b / float(g.sites[t].size()) + (g.S.size - g.S.start) * clampf((f - HOME) / GROW, 0, 1)))
	return maxi(n, roundi(g.S.size * LAST * (1 - f / float(HOME)))) if f < HOME and b > 0 and g.S.mode == "capture" else n
func flags(t: int) -> int: return g.points.filter(func(p): return p.owner == t).size()
func income(t: int) -> float: # supply a second, with and without progression
	var v: float = k() * (g.city.income(t) if g.city.on() else BASE + FLAG * g.bri.flow(t)) if on() else g.S.size / 64.0 * (.5 + .04 * g.bri.flow(t))
	return maxf(v, RESCUE) if g.S.mode == "capture" and flags(t) == 0 else v
const SIZES := [1, 2, 4, 8, 16, 24, 32, 48, 64, 80, 96, 128, 160, 192, 256] # what the most units per side can be, in the menu and during a match
func can_size() -> bool: return g.state != "menu" and not g.demo and not g.net.on and not g.hq.two and not g.S.mode in ["hunt", "sandbox"]
func resize(n: int) -> void: # the most units per side, changed during a match: for both sides. Research prices, storage and income follow it (k). Nobody loses a unit
	g.S.size = n; g.S.start = mini(g.S.start, n); for t in 2: g.sup[t] = minf(g.sup[t], storage()) if on() else g.sup[t]
func bounty(e: Ent, t: int) -> int: # supply for the side that destroyed it
	if not on() or e.extra or e.dom == "drone": return 0
	if e.unit: return maxi(1, roundi((Map.meta.COST_OLD if e.gen == 0 else Map.meta.COST).get(e.type, 4) * PRIZE))
	return roundi(g.fort.price(e.type) * PRIZE) if g.fort.items().has(e.type) else roundi(30 * k())
func storage() -> float: return 600.0 * k()
func bleed() -> float: return 10.0 if on() else 5.0 # seconds between ticket losses: these matches last two hours or more
func start_owner(p: Dictionary) -> int: # the HOME flags nearest to each side's own bases
	if g.city.on(): return g.city.owner(p)
	for t in 2:
		var near := func(q: Dictionary) -> float:
			var b := 1e18
			for s in Map.meta.SITES[g.side(t)]: b = minf(b, Vector2(s.x - q.x, s.z - q.z).length())
			return b
		var L: Array = g.points.filter(func(q): return q.side == g.side(t) and not q.isl); L.sort_custom(func(a, b): return near.call(a) < near.call(b))
		if L.slice(0, HOME).any(func(q): return q.n == p.n): return t
	return -1

# ---------------- research ----------------
func strength(p: String) -> float: # of what the project gives, 1 = the average of the three countries
	return Map.meta.POWER.get(_what(ident(p)), {}).get(land(p), 1.0)
func _what(id: String) -> String: return MORE[id][0] if MORE.has(id) else WORKS.get(id, id)
func cost(id: String, t := 0) -> int: var p := key(t, id); return ceili(snappedf(TREE[ident(p)][0] * clampf(pow(strength(p), SPREAD), LOW, HIGH), 5) * k())
func compare(id: String) -> String: # for the player: how the three countries differ in this
	var P: Dictionary = Map.meta.POWER.get(_what(id), {}); var o: String = g.only(ident(id).left(-1)); if o != "": return "Only %s has it" % ("the US" if o == "us" else g.FAC[o].n)
	if ident(id) == BIG: return "China and Russia drop theirs from a bomber, the US its MOAB from the MC-130H"
	if P.is_empty(): return "Shared by your whole side" if STRIKES.has(id) else "Equally strong in all three countries"
	var s := ", ".join(P.keys().map(func(f): return "%s %d%%" % [g.FAC[f].n, roundi(P[f] * 100)])); return "Strength compared: %s. Stronger equipment costs more to research%s" % [s, ". Every country has to be researched by itself" if g.mixed(0) else ""]
const TAG := {us = "US", cn = "China", ru = "Russia"}
func title(t: int, id: String, tag := true) -> String: # tag: with the country, for a side that has all three
	var p := key(t, id); id = ident(p); if STRIKES.has(id): return "Launch: satellite recon" if id == "x" else STRIKES[id]
	var F: Dictionary = g.FAC[land(p)]; var n: String = g.W[Map.meta.SMART[land(p)]].n + "s" if id == SHELLS else g.W[Map.meta.LAND[land(p)]].n if id == g.sto.PROJECT else g.W[Map.meta.BIG[land(p)]].n if id == BIG else DRONES[id] if DRONES.has(id) else F.sdef[WORKS[id]].n if WORKS.has(id) else "More " + F.sdef[MORE[id][0]].n if MORE.has(id) else F["def" if id.ends_with("2") else "odef"][id.left(-1)].n
	return "%s (%s)" % [n, TAG[land(p)]] if tag and g.mixed(t) else n
func unit_of(id: String) -> Dictionary: # the unit a project gives your side; {} for strikes, buildings and what soldiers carry
	if STRIKES.has(id) or DRONES.has(id) or WORKS.has(id) or MORE.has(id) or id in [SHELLS, BIG, g.sto.PROJECT]: return {}
	return g.FAC[land(key(0, id))]["def" if id.ends_with("2") else "odef"].get(id.left(-1), {})
func needs(t: int, p: String) -> Array: # what has to be finished first: of the same country, or of any country for a strike
	var L := []
	for r in ([LANDS[land(p)]] if ident(p) in [BIG, g.sto.PROJECT] and LANDS.has(land(p)) else TREE[ident(p)][2]):
		if STRIKES.has(r) or not STRIKES.has(p): L.append(key(t, r, land(p))); continue
		var C: Array = countries(t).filter(func(f): return has(t, r, f))
		if C.is_empty(): C = countries(t).filter(func(f): return queue[t].has(key(t, r, f)))
		L.append(key(t, r, C[0] if not C.is_empty() else home(t) if auto[t] else g.fac(t)))
	return L
func open(t: int, p: String) -> bool: return needs(t, p).all(func(r): return done[t].has(r))
func home(t: int) -> String: # the country the side has put most into
	var b: String = g.fac(t); var bs := 0.0
	for f in countries(t):
		var s := 0.0
		for p in done[t].keys() + queue[t]: if land(p) == f: s += TREE[ident(p)][0]
		if s > bs: bs = s; b = f
	return b
func slots(t: int) -> int: return 1 + g.fort.labs(t) # how many projects may run at once
func active(t: int) -> Array: return queue[t].filter(func(id): return run[t].has(id)).slice(0, slots(t)) # the ones that make progress now
func progress(t: int, id: String) -> float: return 1 - run[t][id] / TREE[ident(id)][1] if run[t].has(id) else 0.0
func next(t: int) -> String: # the first in line that could start, whether there is supply or not
	for id in queue[t]: if not run[t].has(id) and open(t, id): return id
	return ""
func saving(t: int) -> bool: return on() and ((run[t].is_empty() and next(t) != "") or g.fort.saves(t)) # keep supply for it: only the first project, extra ones get what is left over
func add(t: int, id: String) -> void: # also queues whatever it needs first
	id = key(t, id); if done[t].has(id) or queue[t].has(id): return
	for r in needs(t, id): add(t, r)
	queue[t].append(id)
func drop(t: int, id: String) -> void: # and whatever depended on it; a running project gives back what is left
	id = key(t, id); if not queue[t].has(id): return
	if run[t].has(id): g.sup[t] = maxf(g.sup[t], minf(storage(), g.sup[t] + cost(id, t) * run[t][id] / TREE[ident(id)][1])); run[t].erase(id)
	queue[t].erase(id)
	for q in queue[t].duplicate(): if needs(t, q).any(func(r): return not done[t].has(r) and not queue[t].has(r)): drop(t, q)
func toggle(id: String) -> void:
	if g.hq.ask("tech", [key(g.me, id)]): return
	if queue[g.me].has(key(g.me, id)): drop(g.me, id)
	else: add(g.me, id)
func _chain(t: int, p: String, L := []) -> Array: # everything that is still missing for a project, first things first
	for r in needs(t, p): if not done[t].has(r) and not queue[t].has(r) and not L.has(r): _chain(t, r, L)
	L.append(p); return L
func _choose(t: int) -> void:
	var p: String = g.brn.study(t); if p != "": queue[t].append(p); return # a Veteran goes by the playbook
	_pick(t)
func _pick(t: int) -> void: # the AI prefers cheap projects, with some variety. With all arsenals it takes most from one country, and what it has from one country it wants from another only at the end
	var best := ""; var bd := 1e9; var h: String = countries(t).pick_random() if t == 1 and count(t) == 0 and queue[t].is_empty() else home(t)
	for p in all(t):
		if done[t].has(p) or queue[t].has(p): continue
		var id := ident(p); var C := _chain(t, p); if not open(t, C[0]): continue
		var need = Map.meta.NEED.get(id.left(-1)); var d := 0.0
		for q in C: d += TREE[ident(q)][0] * randf_range(.6, 1.5) # not the price in this country, or everybody would take the weakest
		if land(p) != "" and land(p) != h: d *= 1.2
		if land(p) != "" and countries(t).any(func(f): return has(t, id, f) or queue[t].has(key(t, id, f))): d = d * 3 + 500
		if need != null and not g.st_alive(t, need): d += 1000
		if d < bd: bd = d; best = C[0]
	if best != "": queue[t].append(best)
func update(dt: float) -> void:
	if not on(): return
	for t in 2:
		if run[t].size() < slots(t) and not g.fort.saves(t):
			var id := next(t)
			if id == "" and auto[t]: _choose(t); id = next(t)
			if id != "" and g.sup[t] >= cost(id, t): g.sup[t] -= cost(id, t); run[t][id] = float(TREE[ident(id)][1])
		for id in active(t):
			run[t][id] -= dt
			if run[t][id] > 0: continue
			run[t].erase(id); queue[t].erase(id); done[t][id] = true
			if t == 0 or g.hq.two: g.hq.as_(t, _finished.bind(t, id))
func _ding() -> void: if g.me == 0: g.fx.beep(950)
func _finished(t: int, id: String) -> void: # tells the commander of the side
	if id == "x": g.hud.msg(g.opt.t("The satellite is in orbit · {X} shows the enemy at one place"), Color(.62, .96, .62)); g.evt.note("work", "The satellite is in orbit"); _ding(); return
	g.evt.note("work", "Research finished: " + title(t, id)); _ding(); g.hud.msg("Research finished: %s%s" % [title(t, id), "" if auto[t] or not queue[t].is_empty() else g.opt.t(" · {U} to choose the next")], Color(.62, .96, .62))
func status() -> String: # one line for the HUD
	var r: String = g.opt.t("no research, press {U}")
	var A := active(0); var n := next(0)
	if not A.is_empty(): r = "   ".join(A.map(func(id): return "%s %d%%" % [title(0, id), progress(0, id) * 100]))
	elif n != "": r = "%s needs %d supply" % [title(0, n), cost(n)]
	elif done[0].size() == all(0).size(): r = "all research done"
	return "Units %d/%d   Supply %d   %s%s" % [g.tr.team_count(0) + (1 if g.S.role == "fight" else 0), limit(0), int(g.sup[0]), "Points %d   " % int(pts) if personal() else "", r]

# ---------------- the player's own points ----------------
func personal() -> bool: return on() and g.S.role == "fight" and bool(g.S.prog)
func fee(ty: String) -> int: return 0 if ty == "inf" else price(0, ty) * 2
func can_pay(ty: String) -> bool: return not personal() or pts >= fee(ty)
func reward(e: Ent) -> void:
	if personal(): pts += (15 if not e.aux else 6) if not e.unit else 1 + int(Map.meta.COST_OLD.get(e.type, 6) if e.gen == 0 else Map.meta.COST.get(e.type, 6))
func captured(P: Dictionary, was: int) -> void: # the player was standing at the flag
	if not personal() or g.player == null or not g.player.alive or g.ppos(P).distance_to(g.player.pos) > 60: return
	var n := 10 if P.owner == 0 else 4 if was == 1 else 0
	if n > 0: pts += n; g.hud.feed("%s · +%d points" % [P.n, n], 0, "", 0, "")

func pack() -> Dictionary: return {done = done, queue = queue, run = run, auto = auto, pts = pts}
func unpack(d: Dictionary) -> void:
	auto = d.auto; pts = d.pts
	if d.has("run"):
		done = d.done; queue = d.queue; run = d.run
		for t in 2: # before 0.29.0 satellite recon was one project: who had started it keeps it, who only had it in line needs the rocket first
			if queue[t].has("x") and not run[t].has("x"): for r in needs(t, "x"): if not done[t].has(r) and not queue[t].has(r): queue[t].erase("x"); add(t, "x")
		for t in 2: # the orbital strike no longer exists: whoever was paying for it gets the supply back
			done[t].erase("z"); queue[t].erase("z"); if run[t].erase("z"): g.sup[t] = minf(storage(), g.sup[t] + ORBIT)
		return
	for t in 2: # an older save: projects had no country and one ran at a time. What was finished counts for every country the side has
		done[t] = {}; for id in d.done[t]: for f in countries(t): give(t, id, f)
		queue[t] = d.queue[t].map(func(id): return key(t, id)); run[t] = {queue[t][0]: float(d.left[t])} if d.paid[t] else {}
