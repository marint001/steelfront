extends RefCounted
# Damage to bases. Every hit on a building is remembered where it landed: it shows as a hole, and engineers mend the hits one by one. A building below
# half its strength stops working until it is mended; bombs on a runway or a quay close it. A destroyed building is lost for the whole match.
const QUIET := 30.0 # seconds without a new hit before the engineers start
const FULL := 360.0 # seconds to mend a building that is almost gone; twice as long without a working headquarters at the base
const PART := 2.0 # base defences: times the time it takes to build one, but never more than FULL (owner, 2027-01-02: before it was a third and began after 15 seconds, that was too fast). Waiting for a new one (AGAIN in forts.gd) always takes longer
const DOWN := .5; const UP := .65 # stops working below, works again above this part of its strength
const HEAVY := 12.0 # metres of splash that make a crater
static func pit_(sp: float) -> float: return sp if sp <= 30 else 30 + (sp - 30) * .25 # the blast of a large bomb reaches far, its crater grows much less
const RUN := {air = [[-1350, -423, 1350, -377]], port = [[-330, -20, 330, 62], [-184, 60, -156, 302], [156, 60, 184, 302]], strip = [[-1350, -23, 1350, 23]]} # runway, quay and piers in model coordinates (src/js/detail_bases.js)
const SHUT := {air = [3, 1], port = [4, 2], strip = [3, 1]} # craters that close it, craters left when it opens again
const NAME := {air = "runway", port = "quay", strip = "second runway"}
const MOST := 24 # hits the shader can show, see HURT in paint.gdshaderinc
const PITS := 160 # craters in the ground at once
const RED := Color(1, .66, .6); const GREEN := Color(.62, .96, .62)
var g; var t := 0.0; var pits: Array = []; var pit: Mesh; var note := "" # note: what the last shot did to a base, for the shot camera
func clear() -> void:
	for p in pits: if is_instance_valid(p.n): p.n.queue_free()
	pits = []; note = ""
func shift(d: Vector3) -> void: for p in pits: p.n.position -= d
func local(e: Ent, p: Vector3) -> Vector3: return (p - e.pos).rotated(Vector3.UP, -e.yaw)
func world(e: Ent, q: Vector3) -> Vector3: return e.pos + q.rotated(Vector3.UP, e.yaw)
func on_run(e: Ent, q: Vector3, m := 0.0) -> bool: return RUN.has(e.type) and absf(q.y) < 3 and RUN[e.type].any(func(r): return q.x > r[0] - m and q.x < r[2] + m and q.z > r[1] - m and q.z < r[3] + m)

# ---------------- what works ----------------
func works(e: Ent, runway := false) -> bool: return e.alive and not e.out and e.todo <= 0 and not (runway and e.shut and not g.ops.spare(e)) # with a second runway an airbase goes on
func runway(ty: String, team: int) -> bool: var d: String = g.udef(team, ty).dom; return d == "jet" or d == "sea" # helicopters need no runway
func any(team: int, ty: String, run := false) -> bool: return g.sites[team].any(func(s): return s.structs.any(func(e): return e.type == ty and works(e, run)))
func supplies(team: int, ty: String, sp: Dictionary) -> bool: # may this unit start here? a base with its own broken depot sends no vehicles
	var need = Map.meta.NEED.get(ty); if need == null: return sp.get("kind", "") != "cv"
	if sp.get("kind", "") == "cv": return ty in g.ops.DECKED and sp.cv.alive and g.ops.ok(sp.cv)
	if sp.get("kind", "") == "flag" and g.udef(team, ty).dom == "ground" and ty != "inf" and g.bri.cut(sp): return false # no trucks, no vehicles
	if not any(team, need, runway(ty, team)): return ty in g.ops.DECKED and g.ops.deck(team) # from a carrier
	if sp.get("kind", "") != "site" or not g.udef(team, ty).dom in ["ground", "heli"]: return true
	var own: Array = sp.site.structs.filter(func(e): return e.type == need); return own.is_empty() or own.any(func(e): return works(e))
func why(team: int, ty: String, sp := {}) -> String: # the reason in words, "" when nothing is in the way
	if supplies(team, ty, sp): return ""
	if sp.get("kind", "") == "cv": return "Only fighters and small radar planes start from a carrier"
	if sp.get("kind", "") == "flag" and g.udef(team, ty).dom == "ground" and g.bri.cut(sp): return "Cut off: a bridge is down"
	var need: String = Map.meta.NEED[ty]; var L := []; for s in g.sites[team]: if sp.get("kind", "") != "site" or not g.udef(team, ty).dom in ["ground", "heli"] or s == sp.site: for e in s.structs: if e.type == need and e.alive: L.append(e)
	if L.is_empty(): return "%s destroyed" % g.FAC[g.fac(team)].sdef[need].n
	var b := 1e9; var c: Ent = null; for e in L: var q := eta(e); if q < b: b = q; c = e
	return "%s %s" % [NAME[c.type].capitalize() + " closed," if c.shut and not c.out else c.d.n + " damaged,", mins(b)]
func full(e: Ent) -> float: # seconds to mend it when it is almost gone
	var I: Dictionary = Map.meta.FORT.get(e.type, {}); return FULL if I.is_empty() or I.has("make") else minf(FULL, I.t * PART)
func rate(e: Ent) -> float: # engineers work half as fast without a working headquarters; most bases never had one of their own
	var H: Array = e.site.get("structs", []).filter(func(s): return s.type == "hq"); return .5 if not H.is_empty() and not H.any(func(s): return works(s)) and e.type != "hq" else 1.0
func eta(e: Ent) -> float: # seconds until it works again when nobody hits it
	if e.alive and not e.out and not e.shut: return 0.0
	var s := maxf(0, QUIET - e.quiet); var hp := e.hp; var n := craters(e); var r := rate(e)
	for h in e.hits:
		if not ((e.out and hp < e.d.hp * UP) or (e.shut and n > SHUT[e.type][1])): break
		s += h.work / r; hp += h.hp; if h.run: n -= 1
	return s
func mins(s: float) -> String: return "%d s to repair" % ceili(s) if s < 90 else "%d min to repair" % ceili(s / 60)
func craters(e: Ent) -> int: return e.hits.filter(func(h): return h.run).size()

# ---------------- hits ----------------
func hit(e: Ent, amt: float, at: Vector3, w: Dictionary, by) -> void: # the damage itself is already taken off
	var sp: float = w.get("splash", 0.0); var q := local(e, at if at != Vector3.INF else e.center()); q.y = maxf(q.y, 0); g.fort.hurt(e, amt); var run: bool = sp >= HEAVY and w.get("dt", "") == "he" and not w.get("above", false) and on_run(e, q, pit_(sp) * .15); e.quiet = 0
	var h := {x = q.x, y = q.y, z = q.z, r = clampf(pit_(sp) * .24, 1.0, 8.0), hp = amt, work = maxf(amt / e.d.hp * full(e), pit_(sp) * 2.5 if run else 0.0), run = run}
	var near = null; var bd := (4.0 if amt < e.d.hp * .02 else 0.0) if e.hits.size() < MOST else 1e9 # bullets on one spot are one hit; when the list is full the closest takes it
	if not run or e.hits.size() >= MOST:
		for o in e.hits: var d := Vector3(o.x - q.x, o.y - q.y, o.z - q.z).length(); if d < bd and (not run or o.run): bd = d; near = o
	if near != null: near.hp += h.hp; near.work += h.work; near.r = minf(9, maxf(near.r, h.r) + .1)
	elif run: e.hits.push_front(h); h.pit = crater(world(e, Vector3(q.x, .16, q.z)), sp, true) # the runway comes first
	elif e.hits.size() < MOST: e.hits.append(h)
	if e.todo > 0: g.fort.set_back(e, amt, run)
	var was := [e.out, e.shut]; _state(e); if near == null or h.r > near.r * .8: show(e)
	var what := ""
	if e.todo > 0: pass # set_back tells it
	elif e.shut and not was[1]: what = "%s closed · %s" % [NAME[e.type], mins(eta(e))]
	elif e.out and not was[0]: what = "%s out of action · %s" % [e.d.n, mins(eta(e))]
	if what != "" and not g.demo and (e.team == 0 or (by and by.team == 0)): g.hud.msg("%s: %s" % [e.site.get("n", ""), what], RED if e.team == 0 else GREEN); g.evt.note("land", "%s: %s" % [e.site.get("n", ""), what], g.evt.at(e.pos), 1 - e.team)
	if by and by.team == 0: note = what if what != "" else "%s hit" % NAME[e.type] if run else ""
func _state(e: Ent) -> void:
	e.out = e.hp < e.d.hp * (UP if e.out else DOWN); if SHUT.has(e.type): e.shut = craters(e) > (SHUT[e.type][1] if e.shut else SHUT[e.type][0] - 1)
func show(e: Ent) -> void: Models.hurt(e.m, e.hits)
func lost(e: Ent) -> void: # destroyed: the craters stay, nobody mends them
	for h in e.hits: if h.has("pit"): h.erase("pit")
	e.hits = []; e.out = false; e.shut = false
func update(dt: float) -> void:
	for p in pits: p.t -= dt
	for p in pits: if p.t <= 0 and not p.keep: _free_pit(p); break
	t += dt; var tick := t >= .5; var s := t
	if tick: t = 0
	for T in [g.fort.places(0), g.fort.places(1)]: for S in T: for e in S.structs:
		if e.hits.is_empty() or not e.alive: continue
		if g.near_cam(e.pos, 6000) and randf() < dt * minf(6, e.hits.size()): # smoke from the holes
			var h: Dictionary = e.hits[randi() % e.hits.size()]; if h.r > 2.5: g.fx.emit(0, world(e, Vector3(h.x, h.y + 1, h.z)), Vector3(randf_range(-.5, .5), 3, randf_range(-.5, .5)), 6, h.r * .35, h.r * 1.5, Color(.08, .075, .07, .45), .3, .4)
		if not tick: continue
		e.quiet += s; if e.quiet < QUIET: continue
		var h: Dictionary = e.hits[0]; h.work -= s * rate(e); if h.work > 0: continue
		e.hp = minf(e.d.hp, e.hp + h.hp); e.hits.remove_at(0); if h.has("pit"): _free_pit(h.pit)
		if e.hits.is_empty(): e.hp = e.d.hp
		var was := [e.out, e.shut]; _state(e); show(e)
		if e.team == 0 and e.todo <= 0 and not g.demo and ((was[0] and not e.out) or (was[1] and not e.shut)): g.hud.msg("%s: %s" % [S.n, "%s open again" % NAME[e.type] if was[1] and not e.shut else "%s works again" % e.d.n], GREEN); g.evt.note("land", "%s: %s" % [S.n, "%s open again" % NAME[e.type] if was[1] and not e.shut else "%s works again" % e.d.n], g.evt.at(e.pos))

# ---------------- craters ----------------
func _pit_mesh() -> Mesh: # earth thrown up around a black hole, flat enough to lie on any ground
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rng := RandomNumberGenerator.new(); rng.seed = 5
	var R := [[0.0, .03, Color(.002, .002, .002)], [.68, .035, Color(.005, .004, .004)], [.88, .15, Color(.05, .036, .024)], [1.12, .07, Color(.075, .056, .038)], [1.75, -.05, Color(.012, .011, .01)]]; var P := []
	for r in R:
		var L := []
		for i in 18: var a := i * TAU / 18; var k: float = r[0] * (1 + rng.randf_range(-.14, .14)); L.append(Vector3(cos(a) * k, r[1] * rng.randf_range(.6, 1.5), sin(a) * k))
		P.append(L)
	for j in 4: for i in 18:
		var n := (i + 1) % 18
		for q in [[j, i], [j + 1, i], [j + 1, n], [j, i], [j + 1, n], [j, n]]: st.set_color(R[q[0]][2]); st.add_vertex(P[q[0]][q[1]])
	st.generate_normals(); var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var o := st.commit(); o.surface_set_material(0, m); return o
func crater(p: Vector3, splash: float, keep := false) -> Dictionary:
	if pit == null: pit = _pit_mesh()
	var n := MeshInstance3D.new(); n.mesh = pit; n.visibility_range_end = 5000; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(n); var r := pit_(splash) * .19; var up := Vector3.UP
	if not keep:
		up = Vector3(Map.gh(p - Vector3(4, 0, 0)) - Map.gh(p + Vector3(4, 0, 0)), 8, Map.gh(p - Vector3(0, 0, 4)) - Map.gh(p + Vector3(0, 0, 4))).normalized(); p.y = Map.gh(p) + .1
	n.position = p; n.basis = Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(Vector3(r, clampf(r * .6, 1.0, 3.5), r)); var o := {n = n, t = 600.0, keep = keep}; pits.append(o)
	if pits.size() > PITS: for q in pits: if not q.keep: _free_pit(q); break
	return o
func _free_pit(p: Dictionary) -> void:
	pits.erase(p); if is_instance_valid(p.n): p.n.queue_free()
func ground(p: Vector3, w: Dictionary) -> void: # a shot that landed in the open
	if w.splash < HEAVY or w.dt != "he" or w.above or not g.near_cam(p, 9000) or p.y > Map.gh(p) + 2 or Map.wet(p): return
	for T in g.sites: for S in T: for e in S.structs: if g.foot.has(e.type) and e.pos.distance_squared_to(p) < 2.6e6 and on_run(e, local(e, p), pit_(w.splash) * .15): return # hit() makes that one
	crater(p, w.splash)

# ---------------- AI ----------------
func bomb_target(u: Ent) -> Ent: # bombers go for bases, most of all those that keep the other side fighting
	var L := []; var o = u.ord.get("tgt"); var R: float = maxf(60000.0, g.sto.bases(u)); if o != null and o.alive and g.sto.barred(u, o): return o # it flies home for new missiles
	if o != null and o.alive and o.cls != "air" and o.pos.distance_to(u.pos) < (R if not o.unit and R > 60000 else 40000.0): return o
	if u.tgt != null and u.tgt.alive and u.tgt.cls != "air" and u.tgt.pos.distance_to(u.pos) < R and not g.sto.barred(u, u.tgt) and (not u.tgt.unit or g.spotted[u.team].get(u.tgt, 0.0) >= g.match_t): return u.tgt
	if not u.ord.is_empty(): return null
	if g.city.on() and u.team == 1: for e in g.city.works(): var d: float = e.pos.distance_to(u.pos); if d < R: L.append([d * (.8 if e.out else .4) * randf_range(.7, 1.4), e])
	for s in g.sites[1 - u.team]: for e in s.structs: if e.alive and not e.aux and not g.city.no(u, e.pos): var d: float = e.pos.distance_to(u.pos); if d < R: L.append([d * {air = .5, port = .7, depot = .7}.get(e.type, 1.0) * (1.6 if not works(e, true) else 1.0) * g.brn.one_base(u.team, s) * randf_range(.7, 1.4), e])
	for s in g.sites[1 - u.team]: var e: Ent = s.get("strip"); if e != null and g.fog.known(e, u.team) and g.fort.air_of(s) != null and not g.city.no(u, e.pos) and (e.todo > 0 or not e.shut): var d: float = e.pos.distance_to(u.pos); if d < R: L.append([d * .7 * randf_range(.7, 1.4), e]) # a second runway somebody has seen
	for e in g.spotted[u.team]: if e.alive and e.team != u.team and e.cls == "armor" and g.ld.bombs(u) and not g.bmb.giant(u) and not g.city.no(u, e.pos): var d: float = e.pos.distance_to(u.pos); if d < 20000: L.append([d * 1.5, e])
	var B: Array = g.bri.target(u) if g.ld.bombs(u) else []; if not B.is_empty() and not g.city.no(u, B[1].pos): L.append(B)
	if L.is_empty(): return null
	L.sort_custom(func(a, b): return a[0] < b[0]); return L[0][1]
func aim_point(u: Ent, e: Ent) -> Vector3: # an open runway first, then the buildings
	if e.type == "strip": return world(e, Vector3(posmod(hash(u.get_instance_id()), 2000) - 1000.0, 0, 0))
	if e.type != "air" or e.shut: return e.center()
	return world(e, Vector3(posmod(hash(u.get_instance_id()), 1600) - 800.0, 0, -400))

# ---------------- saving ----------------
func pack(e: Ent) -> Array: return ([] if e.todo <= 0 and e.type != "strip" else [e.todo]) + _pack(e) # a second runway: the work that is left comes first
func _pack(e: Ent) -> Array: return [e.quiet, e.out, e.shut, e.hits.map(func(h): return [h.x, h.y, h.z, h.r, h.hp, h.work, h.run, h.pit.n.scale.x / .19 if h.has("pit") else 0.0])]
func unpack(e: Ent, a: Array) -> void:
	if a.size() > 4: e.todo = a[0]; a = a.slice(1); g.fort.dress(e)
	e.quiet = a[0]; e.out = a[1]; e.shut = a[2]; e.hits = []
	for q in a[3]:
		var h := {x = q[0], y = q[1], z = q[2], r = q[3], hp = q[4], work = q[5], run = q[6]}; e.hits.append(h)
		if q[7] > 0: h.pit = crater(world(e, Vector3(h.x, .16, h.z)), q[7], true)
	if e.hits.size() > 0: show(e)
