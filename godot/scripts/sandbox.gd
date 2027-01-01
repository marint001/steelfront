extends RefCounted
# Sandbox (g.sand): nobody wins, nothing costs anything. The player looks from above like the commander and puts units of either side anywhere.
# Uses the commander's mouse: cmd.armed is "put" while a unit waits for its place and "del" while clicks take things away.
# Units stand in `ents` like all others. Base defences go to the nearest base of their side with `built` set, so forts.gd saves and removes them.
const MOST := 600         # units in the air, at sea and on the ground; more than that is too slow on any PC
const GAP := {ground = 18.0, heli = 60.0, jet = 140.0, sea = 90.0} # metres between several placed at once
const TOOLS := ["put", "del", "rlink", "rcut", "rbend"] # cmd.armed: place a unit, take one away, change the roads (roads.gd)
const BAD := Color(1, .69, .66)
var g; var h; var team := 0; var fac := "us"; var gen := 1; var n := 1; var pick := ""; var act := 0; var eye := true; var was := ""
var box: PanelContainer; var btn := {}; var info: Label; var t := 0.0; var cram = load("res://scripts/cram.gd").new() # the C-RAM test, see there
func on() -> bool: return g.S.mode == "sandbox" and not g.demo
func enter() -> void: # before a new match: always seen from above
	if was == "": was = g.S.role
	g.S.role = "command"
func leave() -> void: # back in the menu
	cram.leave(); if was != "": g.S.role = was; was = ""
	if box != null: box.hide()
func begin() -> void: team = 0; pick = ""; act = 0; eye = true; if box != null: box.show(); t = 0
func step() -> void:
	g.sup = [1e6, 1e6]; for k in g.abil: g.abil[k] = 0.0
	if eye: for e in g.live: if e.team == 1 and e.unit: g.spotted[0][e] = g.match_t + 1.0

# ---------------- placing ----------------
func works(ty: String) -> bool: return Map.meta.FORT.has(ty)
func things() -> Array: return Map.meta.FORT.keys().filter(func(k): return not Map.meta.FORT[k].has("make") and not k in ["lab", "strip"])
func title(ty: String) -> String: return g.FAC[fac].sdef[ty].n if works(ty) else g.udef(team, ty, _gen(ty), fac).n
func _gen(ty: String) -> int: return gen if g.FAC[fac].odef.has(ty) else 1
func why(ty: String, x: float, z: float) -> String: # what is wrong with this place, "" when nothing is
	var p := Map.local(x, z)
	if not Map.in_bounds(p): return "Outside the battlefield"
	if works(ty):
		if Map.height(x, z) < 1.0 or Map.river(x, z) > Map.height(x, z) - .5: return "Only on dry land"
		return "" if g.sites[team].size() > 0 else "This side has no base"
	var d: Dictionary = g.udef(team, ty, _gen(ty), fac)
	if d.dom == "ground" and (Map.height(x, z) < .6 or Map.river(x, z) > Map.height(x, z)): return "Only on dry land"
	if d.dom == "sea":
		if d.has("draft"): return "" if g.nav.depth(x, z) >= d.draft + .5 else "Too shallow"
		if ty == "cv": return "" if g.ops.deep(p) else "A carrier needs deep sea"
		return "" if Map.height(x, z) < -8 else "A destroyer needs deep sea"
	return ""
func put(w: Vector2, ty := "") -> Array: # n of them around w. Returns what was placed
	if ty == "": ty = pick
	var L := []; var no := ""; var count: int = n if not works(ty) else 1; var side := ceili(sqrt(count)); var yaw: float = g.cmd.yaw + (0.0 if team == 0 else PI)
	if ty == "": return L
	var gap: float = 40.0 if works(ty) else GAP[g.udef(team, ty, _gen(ty), fac).dom] * (6.0 if ty == "cv" else 3.0 if ty == "ship" else 1.0)
	for i in count:
		if g.ents.filter(func(e): return e.unit and e.alive).size() >= MOST: no = "%d units are the most there can be" % MOST; break
		var q := w + Vector2(i % side - (side - 1) / 2.0, i / side - (side - 1) / 2.0) * gap; var s := why(ty, q.x, q.y)
		if s != "": no = s; continue
		L.append(_one(ty, q, yaw))
	if L.is_empty(): g.hud.msg(no, BAD)
	elif g.state == "cmd": g.hud.msg("%s%s placed%s" % ["%d x " % L.size() if L.size() > 1 else "", L[0].d.n, " · " + no if no != "" else ""], g.TEAMCSS[team].lightened(.3))
	t = 0; return L
func _one(ty: String, q: Vector2, yaw: float) -> Ent:
	if works(ty):
		var S: Dictionary = g.sites[team][0]; for s in g.sites[team]: if Vector2(s.x, s.z).distance_to(q) < Vector2(S.x, S.z).distance_to(q): S = s
		var b: Ent = g.fort.put(ty, team, q.x, q.y, yaw, fac, S); g.col.fell(q.x, q.y, b.r + 2); if g.still: g.live.append(b)
		return b
	var p := Map.local(q.x, q.y); var d: Dictionary = g.udef(team, ty, _gen(ty), fac)
	match d.dom:
		"ground": p.y = Map.stand(p, 1.2 if g.kind(ty) == "inf" else .9)
		"sea": p.y = maxf(0, Map.river(q.x, q.y)) if d.has("draft") else 0.0
		_: p.y = Map.ghw(p) + 60
	var u: Ent = g.make_unit(ty, team, p, yaw, false, _gen(ty), fac); if d.dom == "jet": g.ops.lift(u, 800.0)
	if g.still: g.live.append(u) # otherwise it only counts from the next step on
	return u

# ---------------- taking away ----------------
func near(w: Vector2, r: float) -> Ent:
	var b: Ent = null; var bd := r
	for e in g.live:
		if not e.alive or e.dom == "drone" or not (e.unit or e.built): continue
		var d: float = Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(w) - e.r * .5; if d < bd: bd = d; b = e
	return b
func drop(e: Ent) -> void: # without a bang
	if e == null: return
	if not e.unit: g.fort._gone(e); return
	g.haul.cut(e); for c in e.cargo.duplicate(): c.in_v = null; drop(c)
	e.cargo.clear(); g.ops.lost(e); e.alive = false; g.live.erase(e); if is_instance_valid(e.node): e.node.queue_free()
func wipe(tm: int) -> void: # all units of a side
	var k := 0; for e in g.ents.duplicate(): if e.unit and e.alive and e.team == tm and e.dom != "drone": drop(e); k += 1
	g.hud.msg("%d %s units removed" % [k, ["blue", "red"][tm]]); t = 0
func click(w: Vector2, r: float) -> void: # what a left click does while something is armed
	if g.rfx.TOOLS.has(g.cmd.armed): g.rfx.click(w, r); return
	if g.cmd.armed == "put": put(w); return
	var e := near(w, r); if e == null: g.hud.msg("Nothing there to remove", BAD); return
	g.hud.msg("%s removed" % e.d.n); drop(e); t = 0
func hint() -> String: return g.rfx.hint() if g.rfx.TOOLS.has(g.cmd.armed) else "Left click: place %s · right click: stop" % title(pick) if g.cmd.armed == "put" else "Left click: remove a unit or defence · right click: stop"

# ---------------- window ----------------
func setup(hud) -> void:
	cram.g = g; h = hud; box = PanelContainer.new(); box.add_theme_stylebox_override("panel", h._sb(h.PANEL, 8, 12)); g.cmd.add_child(box); box.hide(); var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; v.add_theme_constant_override("separation", 4); box.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top); info = h._lab("", 16, h.INK); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.clip_text = true; top.add_child(info); _b(top, "close", "Close", toggle)
	var a := _row(v, 2); _b(a, "t0", "Blue", func(): team = 0); _b(a, "t1", "Red", func(): team = 1)
	a = _row(v, 5); for f in g.FACS: _b(a, "f" + f, g.FAC[f].n, func(): fac = f)
	_b(a, "g1", "Modern", func(): gen = 1); _b(a, "g0", "Cold War", func(): gen = 0)
	a = _row(v, 4); for k in [1, 4, 9, 16]: _b(a, "n%d" % k, "%d at once" % k, func(): n = k)
	v.add_child(h._lab("Pick a unit, then click on the ground or the map", 13)); a = _row(v, 4)
	for k in g.ALL: _b(a, "u" + k, g.cmd.SHORT[k], func(): arm(k))
	v.add_child(h._lab("Defences", 13)); a = _row(v, 4)
	for k in things(): _b(a, "u" + k, {aaa = "AA gun", ciws = "CIWS", msl = "Old SAM", pd = "Short SAM", sam = "Long SAM", abm = "ABM", rdo = "Radar", rdn = "Big radar", jmst = "Jammer", rds = "Small radar", wtow = "Watchtower", mgp = "MG post", atgm = "AT post", mort = "Mortar", rkp = "Rockets", dep = "Depot", dpad = "Drone post", silo = "Missile silo"}.get(k, k), func(): arm(k))
	a = _row(v, 3); _b(a, "del", "Remove", func(): arm("")); _b(a, "w0", "Clear Blue", func(): wipe(0)); _b(a, "w1", "Clear Red", func(): wipe(1))
	v.add_child(h._lab("Roads: changes count in every mode", 13)); a = _row(v, 4); for k in g.rfx.TOOLS: _b(a, k, g.rfx.TOOLS[k], func(): road(k))
	_b(a, "rundo", "Take back", func(): g.rfx.undo())
	btn.rlink.tooltip_text = "Click where the new road starts, then where it bends and where it ends. It joins the roads it touches and gets a bridge over a river"; btn.rcut.tooltip_text = "Click a road: the part between two junctions goes"; btn.rbend.tooltip_text = "Click a sharp bend to make it rounder"; btn.rundo.tooltip_text = "Takes back your last change of the roads, also from earlier games"
	a = _row(v, 2); _b(a, "act", "Red attacks", func(): act = 0 if act == 2 else 2; _turn()); _b(a, "eye", "See all of Red", func(): eye = not eye)
	btn.act.tooltip_text = "Off: red units hold their place and only shoot at what they see. On: they fight like in a match"; btn.eye.tooltip_text = "Off: fog of war, you see red units only when a blue one sees them"
func _row(par: Control, k: int) -> GridContainer: var c := GridContainer.new(); c.columns = k; c.add_theme_constant_override("h_separation", 4); c.add_theme_constant_override("v_separation", 3); par.add_child(c); return c
func _b(par: Control, id: String, s: String, f: Callable) -> void:
	var b: Button = h._btn(s, func(): f.call(); t = 0); b.clip_text = true; b.toggle_mode = not id in ["close", "w0", "w1", "rundo"]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size = Vector2(64, 24); b.add_theme_font_size_override("font_size", 12); par.add_child(b); btn[id] = b
	for q in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(q, h._sb([Color(1, 1, 1, .08), Color(1, 1, 1, .2), h.KH][["normal", "hover", "pressed"].find(q)], 5, 3))
func _turn() -> void: for e in g.live: if e.unit and e.team == 1: g.tr.rethink(e)
func toggle() -> void: box.visible = not box.visible; t = 0; if not box.visible: g.cmd.disarm()
func arm(k: String) -> void: # "" takes things away
	var a := "del" if k == "" else "put"; var same: bool = g.cmd.armed == a and pick == k
	pick = k; g.cmd.armed = "" if same else a; g.cmd.ui_t = 0; t = 0
func road(k: String) -> void: pick = ""; g.rfx.pts.clear(); g.cmd.armed = "" if g.cmd.armed == k else k; g.cmd.ui_t = 0; t = 0
func tick(dt: float) -> void: # every frame, from the commander
	if box == null: return
	if not on(): box.hide(); return
	cram.tick(dt)
	box.reset_size(); var S: Vector2 = g.cmd.size; box.scale = Vector2.ONE * minf(1, (S.y - 440) / maxf(1, box.size.y)); box.position = Vector2(S.x - box.size.x * box.scale.x - 14, 14)
	t -= dt; if t > 0 or not box.visible: return
	t = .3; var c := [0, 0]; for e in g.ents: if e.unit and e.alive and e.dom != "drone": c[e.team] += 1
	info.text = "Sandbox · Blue %d · Red %d" % c
	var P := {t0 = team == 0, t1 = team == 1, g0 = gen == 0, g1 = gen == 1, act = act == 2, eye = eye, del = g.cmd.armed == "del"}
	for f in g.FACS: P["f" + f] = fac == f
	for k in g.rfx.TOOLS: P[k] = g.cmd.armed == k
	btn.rundo.disabled = Map.fixes.is_empty() and g.rfx.pts.is_empty(); if not g.rfx.TOOLS.has(g.cmd.armed): g.rfx.pts.clear()
	for k in [1, 4, 9, 16]: P["n%d" % k] = n == k
	for k in g.ALL + things(): P["u" + k] = g.cmd.armed == "put" and pick == k; btn["u" + k].tooltip_text = title(k)
	for k in P: btn[k].set_pressed_no_signal(P[k])
func wide() -> bool: return on() and (box.visible or cram.on) # a window at the upper right
func over(p: Vector2) -> bool: return cram.over(p) or box != null and box.visible and Rect2(box.position, box.size * box.scale).has_point(p)

# ---------------- saving ----------------
func pack() -> Dictionary: return {act = act, eye = eye}
func unpack(d: Dictionary) -> void: act = d.get("act", 0); eye = d.get("eye", true)
