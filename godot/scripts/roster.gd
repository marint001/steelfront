extends RefCounted
# The commander's army as a list that changes: what is new and why it came, retiring units, trading a Cold War unit for the modern one,
# and a start without any units, where the player chooses the whole army.
const NEAR := .6; const FAR := .3 # part of the price that comes back: next to a base or flag of ours, and out in the field
const SURE := 4.0                 # seconds to press the button a second time
const NEW := 45.0                 # so long a new unit is marked on the maps
const SHOW := 90.0; const ROWS := 5 # so long it stays in the list on the screen
const DRAFT := 600.0              # seconds of the match in which the starting supply builds at once
var g
var news := []        # {u, why, at, t}, the newest first
var draft := 0.0      # starting supply that is left
var ask := ""; var ask_t := 0.0; var ask_n := [] # the button that waits for a second press, and the units it was pressed for
var turn := -1; var turn_t := 0.0
var box: PanelContainer; var rows := []; var shown := "" # the list on the screen
func clear() -> void: news = []; draft = 0.0; ask = ""; ask_n = []; turn = -1; shown = ""

# ---------------- new units ----------------
func note(u: Ent, why: String) -> void: # a unit of ours joined the army
	if u.team != g.me or not g.tr.commanding() or g.sand.on(): return
	news.push_front({u = u, why = why, at = g.cmd.place(u.pos.x + Map.ox, u.pos.z + Map.oz).get_slice(",", 0), t = g.match_t}); turn = -1
	if news.size() > 30: news.resize(30)
func fresh(u: Ent) -> bool: return news.any(func(q): return q.u == u and g.match_t - q.t < NEW)
func next() -> void: # Tab: from the newest unit to the one before it
	news = news.filter(func(q): return q.u.alive); var L: Array = news.filter(func(q): return g.cmd.selectable(q.u)); var now := Time.get_ticks_msec() / 1000.0
	if L.is_empty(): g.hud.msg("No new units yet"); return
	turn = 0 if now - turn_t > 8 or turn < 0 else (turn + 1) % L.size(); turn_t = now; go(L[turn])
func go(q: Dictionary) -> void:
	var C = g.cmd; if not C.selectable(q.u): g.hud.msg("It is inside a transport" if q.u.alive else "It is lost"); return
	C.sel = [q.u]; C.look(q.u.pos.x + Map.ox, q.u.pos.z + Map.oz, clampf(C.d, 300, 900)); C.ui_t = 0; C.map_t = 0; if not g.still: g.hud.msg("%s · %s · %s" % [q.u.d.n, q.at, q.why])
func setup(C) -> void: # the list, left of the small map
	box = PanelContainer.new(); box.add_theme_stylebox_override("panel", g.hud._sb(Color(.035, .05, .04, .8), 8, 8)); C.add_child(box); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); box.add_child(v); v.add_child(g.hud._lab("", 13))
	for i in ROWS:
		var b: Button = g.hud._btn("", func(): if i < news.size(): go(news[i])); b.custom_minimum_size = Vector2(330, 24); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; b.add_theme_font_size_override("font_size", 13); v.add_child(b); rows.append(b)
		for s in ["normal", "hover", "pressed", "disabled"]: var q: StyleBoxFlat = b.get_theme_stylebox(s).duplicate(); q.set_content_margin_all(3); q.content_margin_left = 7; q.set_border_width_all(0); b.add_theme_stylebox_override(s, q)
	box.hide()
func tick(dt: float) -> void: # every frame in Commander mode
	if ask != "": ask_t -= dt; if ask_t <= 0 or ask_n != g.cmd.sel: ask = ""; ask_n = []; g.cmd.ui_t = 0; g.hud.army.t = 0
	if draft > 0 and g.match_t > DRAFT: draft = 0.0
	var C = g.cmd; var n := 0; for q in news: if g.match_t - q.t < SHOW and n < ROWS: n += 1
	box.visible = n > 0 and g.shot == null and not C.big and C.size.x > 1130
	if not box.visible: return
	var id := "%d %d %s %s" % [n, news.size(), news[0].t, news.slice(0, n).map(func(q): return q.u.alive)]
	if id != shown:
		shown = id; box.get_child(0).get_child(0).text = g.opt.t("New units, {Tab} jumps from one to the next")
		for i in ROWS:
			var b: Button = rows[i]; b.visible = i < n; if i >= n: continue
			var q: Dictionary = news[i]; b.text = "%s  ·  %s  ·  %s" % [q.u.d.n, q.at, q.why if q.u.alive else "lost"]; b.disabled = not q.u.alive; b.tooltip_text = "Selects it and moves the camera there"
	box.reset_size(); box.position = C.tmap.position + Vector2(-box.size.x - 10, C.tmap.size.y - box.size.y)
func mark(o: CanvasItem, at: Callable, S: Vector2) -> void: # rings around the new ones on a map
	for q in news:
		if g.match_t - q.t > NEW: break
		if not g.cmd.selectable(q.u): continue
		var p: Vector2 = at.call(q.u.pos.x + Map.ox, q.u.pos.z + Map.oz); if not Rect2(Vector2.ZERO, S).has_point(p): continue
		var k := fmod(Time.get_ticks_msec() / 1000.0, 1.4) / 1.4; o.draw_arc(p, 7 + k * 12, 0, TAU, 24, Color(1, 1, 1, 1 - k), 2, true); g.hud.tx(p + Vector2(0, -12), "NEW", 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60, o)
func arrows(C) -> void: # at the edge of the screen, towards the selected units that are not on it
	if C.sel.is_empty() or C.fol != null: return
	var R := Rect2(400, 176, C.size.x - 430, C.size.y - 206); var mid := R.get_center(); var inv: Transform3D = g.cam.global_transform.affine_inverse(); var by := {}; var used := []
	for u in C.sel:
		var q: Vector2 = C.h.proj(u.center()); if q != Vector2.INF and Rect2(Vector2.ZERO, C.size).has_point(q): continue
		var l: Vector3 = inv * u.center(); var v := Vector2(l.x, -l.y); if l.z > 0: v.y = absf(v.y) + 1.0 # behind the camera: below the picture
		if v.length() < .01: v = Vector2.DOWN
		var a := int(roundf(v.angle() / TAU * 16)); var k: float = Vector2(u.pos.x + Map.ox - C.x, u.pos.z + Map.oz - C.z).length()
		if not by.has(a): by[a] = [0, k, u, v.normalized()]
		by[a][0] += 1; if k < by[a][1]: by[a] = [by[a][0], k, u, v.normalized()]
	for a in by:
		var v: Vector2 = by[a][3]; var t := minf(R.size.x / 2 / maxf(.001, absf(v.x)), R.size.y / 2 / maxf(.001, absf(v.y))); var p := mid + v * t; var m: Rect2 = C.tmap.get_rect().grow(16)
		if m.has_point(p): p = Vector2(m.position.x, p.y) if v.y > absf(v.x) * .5 else Vector2(p.x, m.position.y)
		if box.visible and box.get_rect().grow(16).has_point(p): p.y = box.position.y - 18
		var s := Vector2(-v.y, v.x); var P := PackedVector2Array([p + v * 14, p - v * 8 + s * 11, p - v * 3, p - v * 8 - s * 11]); C.draw_colored_polygon(P, C.SEL); P.append(P[0]); C.draw_polyline(P, Color(0, 0, 0, .8), 1.5, true)
		var w: String = ("%s, " % by[a][2].d.n if by[a][0] == 1 else "%d units, " % by[a][0]) + C.h.km(by[a][1]); var tw: float = C.h.font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2; var x := clampf(p.x - v.x * (22 + tw), 384 + tw, C.size.x - 12 - tw); if box.visible and Rect2(box.position.x - tw, box.position.y - 6, box.size.x + tw * 2, box.size.y + 26).has_point(Vector2(x, p.y - v.y * 30 + 5)): x = maxf(384 + tw, box.position.x - tw - 8)
		var at := Vector2(x, p.y - v.y * 30 + 5)
		while used.any(func(q): return absf(q.x - at.x) < q.z + tw + 8 and absf(q.y - at.y) < 18): at.y -= 19 # texts never cover each other
		used.append(Vector3(at.x, at.y, tw)); C.h.tx(at, w, 14, C.SEL, HORIZONTAL_ALIGNMENT_CENTER, 400, C)

# ---------------- retiring and trading in ----------------
func near(u: Ent) -> bool: # next to a base or flag of ours, or standing on an airbase or carrier
	if u.gnd: return true
	var b: Dictionary = g.tr.home_base(u); if not b.is_empty() and Map.local(b.x, b.z).distance_to(Vector3(u.pos.x, 0, u.pos.z)) < 3000: return true
	return g.points.any(func(p): return p.owner == g.me and Vector2(p.x - u.pos.x - Map.ox, p.z - u.pos.z - Map.oz).length() < 1500)
func worth(u: Ent) -> int:
	if g.sand.on(): return 0
	var c: float = (Map.meta.COST_OLD if u.gen == 0 else Map.meta.COST).get(u.type, 0); return int(floorf(c * (NEAR if near(u) else FAR) * clampf(u.hp / u.d.hp, 0, 1) + .5))
func bar(u: Ent) -> String: # why it cannot go now, "" when it can
	if u.extra or u.is_player: return "%s does not belong to the army" % u.d.n
	if u.job.has("seat"): return "%s is picking up soldiers" % u.d.n
	if not u.fall.is_empty() or not u.job.is_empty() or u.ride != null: return "%s is on its way with a transport plane" % u.d.n
	if not u.cargo.is_empty() and (u.dom != "ground" or Map.wet(u.pos)): return "%s has units on board, unload them first" % u.d.n
	if u.type == "cv" and g.live.any(func(e): return e.op.get("b") == u): return "Aircraft are on or near %s" % u.d.n
	if not near(u) and g.cmd.doing(u)[1] == "fight": return "%s is in a fight" % u.d.n
	return ""
func modern(u: Ent) -> bool: return u.gen == 0 and g.tech.gen(g.me, u.type, u.fac) == 1
func fee(u: Ent) -> int: return maxi(0, int(Map.meta.COST[u.type]) - worth(u))
func go_away(u: Ent) -> void: # no wreck, no tickets, nothing from the reserve
	if not u.cargo.is_empty(): g.tr.unload_all(u)
	var C = g.cmd; if C.fol == u: C.unfollow()
	C.sel = C.sel.filter(func(e): return e != u); if C.hover == u: C.hover = null
	u.alive = false; u.hp = 0; g.live.erase(u); if is_instance_valid(u.node): u.node.queue_free()
func press(what: String) -> String: # "retire" or "up": the first press asks, the second does it. Returns what to tell the player
	var C = g.cmd; var L: Array = C.sel.filter(C.selectable); if what == "up": L = L.filter(modern)
	if L.is_empty(): return "Select units first" if what == "retire" else "None of these can be upgraded: it is for Cold War units whose modern type is researched"
	if ask != what or ask_n != C.sel:
		ask = what; ask_t = SURE; ask_n = C.sel.duplicate(); C.ui_t = 0
		return "Press again to %s %s: %s supply" % ["retire" if what == "retire" else "replace", L[0].d.n if L.size() == 1 else "%d units" % L.size(), "+%d" % total(L) if what == "retire" else str(cost(L))]
	ask = ""; ask_n = []; return retire(L) if what == "retire" else upgrade(L)
func total(L: Array) -> int: return L.reduce(func(a, u): return a + worth(u), 0)
func cost(L: Array) -> int: return L.reduce(func(a, u): return a + fee(u), 0)
func retire(L: Array) -> String:
	if g.hq.ask("retire"): return "They go home"
	var n := 0; var s := 0; var no := ""; var nm := ""
	for u in L:
		var b := bar(u); if b != "": no = b; continue
		var w := worth(u); s += w; g.sup[g.me] += w; n += 1; nm = u.d.n; go_away(u)
	g.cmd.ui_t = 0; g.cmd.map_t = 0; if n == 0: return no
	return "%s retired, +%d supply" % [nm if n == 1 else "%d units" % n, s] + ("" if no == "" else ". " + no) + (". Auto-reinforce fills the place" if g.cmd.reinf and not g.sand.on() else "")
func upgrade(L: Array) -> String: # hands the old one in; the new one is built and takes over its order
	if g.hq.ask("upgrade"): return "The modern ones are on order"
	var n := 0; var no := ""; var nm := ""; var free: bool = not g.tr.use_supply()
	for u in L:
		var b := bar(u); if b == "" and not free and g.sup[g.me] + worth(u) < g.tech.price(g.me, u.type, u.fac): b = "Needs %d supply for the next one" % fee(u)
		if b == "" and not g.avail(g.me, u.type, u.fac): b = g.rep.why(g.me, u.type)
		if b != "": no = b; continue
		var o: Dictionary = u.ord; var k := {} if o.is_empty() or o.tgt != null or o.ret or o.esc != null else {x = o.x, z = o.z, keep = o.keep, stay = o.stay, pat = o.pat}
		var at := {x = u.pos.x + Map.ox, z = u.pos.z + Map.oz, why = "upgrade", ord = k, n = "·", atm = u.atm and g.ext.known(g.me, u.fac), men = u.men}; var eye: bool = u.radar and g.eye_.known(g.me); if not free: g.sup[g.me] += worth(u)
		go_away(u); g.yard.begin(g.me, u.type, u.fac, g.ld.valid(u.type, u.fac, 1, u.kit), eye, at); n += 1; nm = g.udef(g.me, u.type, 1, u.fac).n
	g.cmd.ui_t = 0; g.cmd.map_t = 0; if n == 0: return no
	return "%s on order, the old %s handed in" % [nm if n == 1 else "%d modern units" % n, "one is" if n == 1 else "ones are"] + ("" if no == "" else ". " + no)

# ---------------- a start without units ----------------
func empty() -> bool: return g.S.get("empty", false) and g.S.role == "command" and g.S.mode != "sandbox" and not g.demo
func instant(ty: String) -> bool: return draft > 0 and draft >= g.tech.price(g.me, ty)
func spent(n: float) -> void: draft = maxf(0, draft - n); if draft < 2: draft = 0.0
func grant() -> void: # the supply the army would have cost
	var L: Array = g.ALL.filter(func(ty): return g.avail(g.me, ty, g.tech.maker(g.me, ty))); var m := 0.0; var c := 0.0
	for ty in L: var k: float = Map.meta.MIX[ty]; m += k; c += k * g.tech.price(g.me, ty, g.tech.maker(g.me, ty))
	draft = maxf(10, roundf(c / maxf(.01, m) * g.cap(g.me))); g.sup[g.me] = draft + 20.0
func welcome() -> void: # the battle waits while the player chooses
	g.still = true; g.hud.army.toggle("new"); g.hud.army._say("Choose a unit, then click a green place: it is there at once. Space starts the battle.")
func pack() -> Dictionary: return {draft = draft}
func unpack(d: Dictionary) -> void: draft = d.get("draft", 0.0)
