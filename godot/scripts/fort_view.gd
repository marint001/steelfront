extends RefCounted
# The window where the player builds base defences (key L): a close-up map of one base or flag, the list of what can be built, and what stands there.
const BLUE := Color(.36, .68, 1); const BAD := Color(1, .42, .36); const GOOD := Color(.55, .95, .55); const GOLD := Color(1, .82, .3)
const LETTER := {gun = "G", msl = "M", rad = "R", jam = "J", abm = "B", lab = "L", eye = "S", eco = "P", gnd = "T", ind = "A", wat = "W", dep = "D", spy = "U", crz = "C", run = "2", pad = "H"}
var red := 0.0; var red_k := [] # seconds until the map is drawn again, and what it showed
var h; var g; var box: PanelContainer; var map: Control; var head: Label; var sel_l: Label; var hint: Label; var list: GridContainer; var acts: HBoxContainer; var btn := {}; var auto_b: Button; var mute_b: Button; var close_b: Button; var cond_b: Button; var gr: GridContainer; var over: Control; var scroll: ScrollContainer; var set_b := {}; var each_b: Button; var stop_b: Button; var chips := [] # over: the condition of every defence, in place of the list of what can be built; chips: [rectangle, place, defence or building site]
var S := {}; var span := 4400.0; var c := Vector2.ZERO; var armed := ""; var pick = null; var mouse := Vector2.INF; var t := 0.0; var drag := false; var seen := []; var sig := "" # S: the base or flag in view; pick: a built defence or a building site
func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Base defences"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new(); v.add_child(top); var tl: Label = h._lab("Base defences", 30, h.INK); top.add_child(tl); head = h._lab("", 16, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(head)
	var all_b: Button = h._btn("Complete list", func(): h.howto.open(h.howto.ALL)); all_b.tooltip_text = "Every defence with its targets, range, ammunition, reload time, damage, health, price and repair time"; top.add_child(all_b)
	auto_b = h._btn("Build for me", func(): g.fort.auto[0] = not g.fort.auto[0]; g.hq.ask("fort_auto", [g.fort.auto[0]]); t = 0); auto_b.toggle_mode = true; auto_b.tooltip_text = "Your side spends a quarter of its supply income on defences by itself"; top.add_child(auto_b); mute_b = h._btn("Radars may switch off", func(): g.opt.v.mute = not g.opt.v.mute; g.hq.ask("set", ["mute", g.opt.v.mute]); g.opt.save_file(); t = 0); mute_b.toggle_mode = true; mute_b.tooltip_text = "When an anti-radar missile comes, a radar or a missile battery sometimes switches off for 30 to 60 seconds, so that the missile misses. It is blind that long. Not pressed: always on"; top.add_child(mute_b); cond_b = h._btn("Condition", func(): _cond(not scroll.visible)); cond_b.toggle_mode = true; cond_b.tooltip_text = "Health and ammunition of all your defences, at every base and flag"; top.add_child(cond_b); close_b = h._btn("", toggle, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	map = Control.new(); map.custom_minimum_size = Vector2(700, 700); map.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; map.clip_contents = true; map.draw.connect(_draw); map.gui_input.connect(_input); map.mouse_exited.connect(func(): mouse = Vector2.INF; red = 0.0); row.add_child(map)
	var r := VBoxContainer.new(); r.custom_minimum_size.x = 700; r.add_theme_constant_override("separation", 5); row.add_child(r)
	list = GridContainer.new(); list.columns = 5; r.add_child(list); h.country(r, func(): t = 0)
	var sr := HBoxContainer.new(); r.add_child(sr)
	for key in g.fort.sets.SETS: set_b[key] = _small(sr, 140, func(): order_set(key))
	each_b = _small(sr, 158, _each); each_b.tooltip_text = "Orders this set by itself for every flag you take from now on. Click to change it"
	stop_b = _small(sr, 100, func(): g.fort.sets.stop(0); t = 0); stop_b.tooltip_text = "Takes everything off the waiting list that is not being built yet, at all places. It has cost nothing so far"
	gr = GridContainer.new(); gr.columns = 2; r.add_child(gr)
	for ty in Map.meta.FORT:
		var b: Button = h._btn("", func(): arm(ty)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; b.custom_minimum_size = Vector2(348, 48); b.add_theme_font_size_override("font_size", 13); gr.add_child(b); btn[ty] = b
		for s in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(s, h._sb(Color(1, 1, 1, .2 if s == "hover" else .08), 6, 5))
	scroll = ScrollContainer.new(); scroll.custom_minimum_size = Vector2(700, 480); scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.hide(); over = Control.new(); over.draw.connect(_overview); over.gui_input.connect(_chip); over.mouse_filter = Control.MOUSE_FILTER_PASS; scroll.get_v_scroll_bar().value_changed.connect(func(_v): over.queue_redraw()); over.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(over); r.add_child(scroll)
	sel_l = h._lab("", 15, h.INK); sel_l.custom_minimum_size = Vector2(640, 22); sel_l.clip_text = true; r.add_child(sel_l); acts = HBoxContainer.new(); acts.custom_minimum_size.y = 34; r.add_child(acts)
	hint = h._lab("", 14); hint.custom_minimum_size = Vector2(640, 40); hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; r.add_child(hint); keys_changed()
func _small(to: Control, w: float, f: Callable) -> Button: var b: Button = h._btn("", f); b.custom_minimum_size.x = w; b.clip_text = true; b.add_theme_font_size_override("font_size", 14); to.add_child(b); return b
func order_set(key: String) -> void: # orders a whole set for the place in view
	var T = g.fort.sets; if S.is_empty(): return
	var B: Dictionary = T.bill(0, key, S); t = 0; armed = ""
	if B.L.is_empty(): h.msg(_why(B), BAD); return
	T.add(0, key, S); g.fx.beep(950); h.msg("%s: %d defences ordered, %d supply. What you cannot pay now is built later" % [S.n, B.L.size(), B.cost])
func _why(B: Dictionary) -> String: return "This flag is so close to %s that its defences belong to the base. Order the set there" % B.base if B.has("base") else g.opt.t("Research defences first, {U}") if not B.no.is_empty() else "Everything of this set stands here or is on its way"
func _each() -> void:
	var T = g.fort.sets; var K: Array = [""] + T.SETS.keys(); T.every(0, K[(K.find(T.each[0]) + 1) % K.size()]); t = 0
func _names(L: Array) -> String: # "2 x TOW Missile Post, ..."
	var n := {}; for ty in L: n[ty] = n.get(ty, 0) + 1
	return ", ".join(n.keys().map(func(ty): return ("%d x " % n[ty] if n[ty] > 1 else "") + g.FAC[g.fac(0)].sdef[ty].n))
func _sets() -> void: # the buttons of the ready-made sets
	var T = g.fort.sets; var W: Array = T.waits(0)
	for key in set_b:
		var b: Button = set_b[key]; var I: Dictionary = T.SETS[key]; b.disabled = S.is_empty()
		if b.disabled: b.text = I.n; continue
		var B: Dictionary = T.bill(0, key, S); b.text = "%s  %s" % [I.n, str(B.cost) if not B.L.is_empty() else "-"]
		b.tooltip_text = "%s.\n%s\nPlaced by itself, in a formation that faces the enemy. What you cannot pay now is built as soon as there is supply.%s" % [I.info, "Will build: " + _names(B.L) if not B.L.is_empty() else _why(B), "\nNot researched yet: " + _names(B.no) if not B.no.is_empty() else ""]
	each_b.text = "Flags: %s" % (T.SETS[T.each[0]].n if T.each[0] != "" else "nothing"); stop_b.visible = not W.is_empty(); stop_b.text = "Stop (%d)" % W.size()
func keys_changed() -> void: close_b.text = g.opt.t("Close  {L}") if g.opt != null else "Close"
func toggle() -> void:
	if not box.visible and not g.fort.on(): return
	box.visible = not box.visible; armed = ""; pick = null
	if box.visible:
		h.army.close(); h.plan.close(); h.raid.close(); h.flights.close(); h.strike.close(); h.evts.close(); if h.tech_box.visible: h.tech_box.hide()
		h._pickers(); show(_first()); _refresh(); box.move_to_front(); h.fit(box)
	else: S = {}
	if g.state == "play": Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if box.visible else Input.MOUSE_MODE_CAPTURED
	elif g.state == "spawn": h.show_spawn()
func _all() -> Array: return g.sites[0].filter(g.fort.stands) + (g.points.filter(func(p): return p.owner == 0) + g.bri.held(0)).map(func(p): return g.fort.post(0, p)) # bases first
func _first() -> Dictionary: # where the player is, or the last place they looked at
	var L := _all(); var b := {}; var bd := 1e18; var p := Vector2(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz) if g.player != null and g.player.alive else Vector2(g.cmd.x, g.cmd.z) if g.state == "cmd" else Vector2(g.spawn_sel.get("x", 0.0), g.spawn_sel.get("z", 0.0))
	for s in L: var d: float = p.distance_squared_to(Vector2(s.x, s.z)) * (1.0 if not s.has("post") else 4.0); if d < bd: bd = d; b = s
	return b
func show(s: Dictionary) -> void:
	S = s; pick = null; mouse = Vector2.INF; t = 0
	if S.is_empty(): return
	drag = false; c = Vector2(S.x, S.z); span = g.fort.area(S.post) * 2.4 if S.has("post") else g.fort.REACH * 2.15
	if armed != "" and not g.fort.fits(armed, S): armed = ""
# Where the chosen defence fits: the same rules as for the click (forts.gd), worked out a few places per frame. Green: it can stand there, red: it cannot
const CELL := 7.0 # pixels
var fit: Image; var fit_t: ImageTexture; var fit_i := 0; var fit_k := []; var fit_no := ""
func _fit() -> void:
	var n := int(map.size.x / CELL); var key := [armed, c, span, S.get("n", ""), S.has("post"), g.fort.built(S).size() + g.fort.jobs.size() if not S.is_empty() else 0, g.fac(0)]
	if key != fit_k: fit_k = key; fit_i = 0; fit = Image.create(n, n, false, Image.FORMAT_RGBA8); fit_t = ImageTexture.create_from_image(fit)
	if armed == "" or fit_i >= n * n: return
	var t0 := Time.get_ticks_usec(); var a: float = g.fort.area(S.post) if S.has("post") else g.fort.REACH
	while fit_i < n * n and Time.get_ticks_usec() - t0 < 3500:
		var q := fit_i * 7919 % (n * n); fit_i += 1; var x := q % n; var y := q / n; var w := spot(Vector2(x + .5, y + .5) * CELL); if w.distance_to(Vector2(S.x, S.z)) > a: continue # spread out, so the whole picture appears at once and gets sharper
		var no: String = g.fort.why(0, armed, w.x, w.y); fit.set_pixel(x, y, Color(.35, 1, .4, .2) if no == "" else Color(1, .15, .1, .42))
	fit_t.update(fit)
func at(x: float, z: float) -> Vector2: return (Vector2(x, z) - c) * map.size.x / span + map.size / 2
func spot(p: Vector2) -> Vector2: return (p - map.size / 2) * span / map.size.x + c
func arm(ty: String) -> void: armed = "" if armed == ty else ty; pick = null; t = 0

# ---------------- condition of every defence ----------------
const CHIP := Vector2(170, 42)
func _cond(on: bool) -> void:
	if on: scroll.custom_minimum_size.y = maxf(gr.size.y, 300); armed = ""; chips = []
	scroll.visible = on; gr.visible = not on; cond_b.set_pressed_no_signal(on); t = 0
func _chips() -> void: # where everything is drawn
	chips = []; var y := 0.0
	for s in _all():
		var L: Array = g.fort.built(s) + g.fort.jobs.filter(func(j): return j.t == 0 and j.old == null and j.S.n == s.n and j.S.has("post") == s.has("post")); if L.is_empty(): continue
		chips.append([Rect2(0, y, 680, 22), s, null]); y += 24
		for i in L.size(): chips.append([Rect2(Vector2(i % 4 * CHIP.x, y + i / 4 * CHIP.y), CHIP - Vector2(4, 4)), s, L[i]])
		y += ceili(L.size() / 4.0) * CHIP.y + 8
	over.custom_minimum_size.y = maxf(y, 40); over.queue_redraw()
func _overview() -> void:
	if chips.is_empty(): h.tx(Vector2(4, 24), "You have not built any defences yet", 15, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, over)
	var top := scroll.scroll_vertical - 60.0; var end := top + scroll.size.y + 120.0
	for q in chips:
		var r: Rect2 = q[0]; var s: Dictionary = q[1]; if r.end.y < top or r.position.y > end: continue # not in view
		if q[2] == null: var w: String = g.cnd.total(s); h.tx(r.position + Vector2(2, 17), s.n, 15, h.INK, HORIZONTAL_ALIGNMENT_LEFT, -1, over); h.tx(r.position + Vector2(r.size.x, 17), w if w != "" else "all ready", 13, GOLD if w != "" else GOOD, HORIZONTAL_ALIGNMENT_RIGHT, 460, over); continue
		var c := r.position + Vector2(15, 19); over.draw_rect(r, Color(1, 1, 1, .16 if is_same(q[2], pick) else .07)); var e = q[2]
		if e is Dictionary: over.draw_circle(c, 9, Color(.6, .6, .56)); h.tx(c + Vector2(0, 5), LETTER[g.fort.items()[e.ty].g], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, over); over.draw_string(h.font, r.position + Vector2(30, 15), g.FAC[e.f].sdef[e.ty].n, HORIZONTAL_ALIGNMENT_LEFT, 132, 12, h.DIM); over.draw_string(h.font, r.position + Vector2(30, 31), "building, %s" % h._mins(e.left), HORIZONTAL_ALIGNMENT_LEFT, 132, 12, h.DIM); continue
		if not e.alive: continue
		var C: Dictionary = g.cnd.of(e); over.draw_circle(c, 9, g.cnd.tint(C).darkened(.25)); h.tx(c + Vector2(0, 5), LETTER[g.fort.items()[e.type].g], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, over)
		over.draw_string(h.font, r.position + Vector2(30, 15), e.d.n, HORIZONTAL_ALIGNMENT_LEFT, 132, 12, h.INK); g.cnd.bars(over, r.position + Vector2(68, 23), 74, C, 4.0); over.draw_string(h.font, r.position + Vector2(108, 32), "%s" % g.cnd.word(C), HORIZONTAL_ALIGNMENT_RIGHT, 54, 12, g.cnd.tint(C))
func _chip(e: InputEvent) -> void: # a click shows it on the map
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for q in chips: if q[0].has_point(e.position): show(q[1]); pick = q[2]; if pick != null: var w := Vector2(pick.pos.x + Map.ox, pick.pos.z + Map.oz) if pick is Ent else Vector2(pick.x, pick.z); span = minf(span, 1500.0); c = w; return

# ---------------- list and buttons ----------------
func count(s: Dictionary) -> String: # what stands at a place
	if s.is_empty(): return ""
	var F = g.fort; var q: Dictionary = F.groups(s); return "%d air defence%s" % [q.air, "" if q.air == 1 else "s"] + (" · %d other" % q.own if q.own > 0 else "")
func tick(dt: float) -> void:
	if not box.visible: return
	if not g.state in ["play", "cmd", "spawn"] or not g.fort.on(): box.hide(); return
	t -= dt; red -= dt; var key := [c, span, armed, S.get("n", ""), S.has("post")]
	if t <= 0: t = .25; _refresh(); red = 0.0
	if not S.is_empty(): _fit()
	if red <= 0 or key != red_k or drag: red = .1 if armed != "" else .25; red_k = key; map.queue_redraw() # not in every picture: the map only changes when somebody moves it
func _refresh() -> void:
	var F = g.fort; var L := _all()
	if not L.any(func(s): return s.n == S.get("n", "") and s.has("post") == S.has("post")): show(L[0] if not L.is_empty() else {})
	elif S.has("post"): S = F.post(0, S.post)
	if pick is Ent and not pick.alive: pick = null
	if pick is Dictionary and not F.jobs.any(func(j): return is_same(j, pick)): pick = null
	var bad: String = g.cnd.total(S) if not S.is_empty() else ""; head.text = "Supply %d, +%.1f per second   ·   %s: %s" % [g.sup[0], g.tech.income(0), S.get("n", "no base left"), count(S) + (" · " + bad if bad != "" else "")] + ("   ·   %d mines and factories: +%.1f" % [g.city.works().size(), g.city.made() * g.tech.k()] if g.city.on() else ""); auto_b.set_pressed_no_signal(F.auto[0]); mute_b.set_pressed_no_signal(g.opt.v.mute)
	var s2 := "" # the list of places is only made again when it changes
	var N := L.map(func(s): return F.used(s))
	for i in L.size(): var s: Dictionary = L[i]; s2 += "%s %d%s|" % [s.n, N[i], is_same(s, S) or (s.n == S.n and s.has("post") == S.has("post"))]
	if s2 != sig:
		sig = s2
		for q in list.get_children(): list.remove_child(q); q.queue_free()
		for i in L.size():
			var s: Dictionary = L[i]; var b: Button = h._btn("%s %d" % [s.n, N[i]], show.bind(s), s.n == S.n and s.has("post") == S.has("post")); b.custom_minimum_size = Vector2(124, 25); b.clip_text = true; b.tooltip_text = "%s: %s\n%s.\nThe number counts guns, missiles, radars and jammers against aircraft, also while they are being built.\nEvery kind of defence has a limit of its own, more at a base than at a flag or bridge: see the list on the right." % ["Bridge" if s.has("post") and s.post.has("id") else "Flag" if s.has("post") else "Base", s.n, count(s)]; b.add_theme_font_size_override("font_size", 12); list.add_child(b)
			for q in ["normal", "hover", "pressed"]: var sb: StyleBoxFlat = b.get_theme_stylebox(q).duplicate(); sb.set_content_margin_all(3); b.add_theme_stylebox_override(q, sb)
	if scroll.visible: _chips()
	_sets()
	for ty in btn:
		btn[ty].visible = F.listed(ty); if not F.listed(ty): continue
		var I: Dictionary = F.items()[ty]; var d: Dictionary = g.FAC[g.fac(0)].sdef[ty]; var b: Button = btn[ty]; var kn: bool = F.known(0, ty); var here: bool = F.fits(ty, S); var pr: int = F.price(ty); var no: String = g.opt.t("research it first, {U}") if not kn else ("only at a base" if ty == "lab" else "only at an airbase" if ty == "strip" else "not at a bridge") if not here and g.city.on() else ("only at an airbase" if ty == "strip" else "not at a flag") if not here else "destroyed, again in %d s" % ceili(F.hold(0, S, ty)) if F.hold(0, S, ty) > 0 else ""
		b.text = "%s    %s\n%s" % [d.n, no if no != "" else "%d supply, %s%s" % [pr, h._mins(I.t), "" if not I.has("cap") or S.is_empty() else " · %d here" % F.count(S, ty) if F.cap(S, ty) == F.FREE else " · %d of %d here" % [F.count(S, ty), F.cap(S, ty)]], g.opt.t(I.info)]; b.tooltip_text = g.opt.t(I.info); b.disabled = not kn or not here or S.is_empty(); var col: Color = h.DIM if b.disabled else BAD.lightened(.3) if g.sup[0] < pr else h.INK; b.add_theme_color_override("font_color", col); b.add_theme_color_override("font_disabled_color", h.DIM); b.get_theme_stylebox("normal").bg_color = Color(.84, .78, .56, .34) if armed == ty else Color(1, 1, 1, .08)
	for q in acts.get_children(): acts.remove_child(q); q.queue_free()
	if pick is Ent:
		var e: Ent = pick; var j = F.job_of(e); sel_l.text = "%s · %d%% health%s" % [e.d.n, ceili(e.hp / e.d.hp * 100), " · being replaced, %s left" % h._mins(j.left) if j != null else " · %s%s" % [g.cnd.of(e).s, "" if e.out else _aim(e)]]
		if j == null: for ty in F.ups(0, e): var f: String = F.maker(0, ty, g.fac(0) if F.known(0, ty) else e.fac); _act("Replace with %s (%d)" % [g.FAC[f].sdef[ty].n, F.price(ty, e)], func(): if not F.start(0, ty, 0, 0, e, f): g.hud.msg("Not enough supply", BAD))
		else: _act("Stop the work", func(): F.cancel(j))
		_act("Take down (+%d)" % F.worth(e), func(): F.sell(e); pick = null)
	elif pick is Dictionary: var j: Dictionary = pick; sel_l.text = "Building %s · %s left" % [g.FAC[j.f].sdef[j.ty].n, h._mins(j.left)]; _act("Cancel, money back", func(): F.cancel(j); pick = null)
	else: var o = _near(mouse) if mouse != Vector2.INF and armed == "" else null; sel_l.text = "%s · %d%% health%s" % [o.d.n, ceili(o.hp / o.d.hp * 100), " · " + g.cnd.of(o).s + ("" if o.out else _aim(o))] if o is Ent else ""
	hint.text = "Click on its place next to the first runway, the green strip on the map. Everybody can see the work, bombs set it back, and it rests until the craters are filled." if armed == "strip" else "Click where it is green to build it, red places are blocked. Right-click to stop. Wheel zooms, middle button moves the map." if armed != "" else "All your defences: green is health, blue ammunition, gold while it loads. Magazines fill up again by themselves. Click one to see it on the map; there you can also replace it or take it down." if scroll.visible else "Pick a defence and click on the map, or click a blue mark to replace it or take it down. Bars: green health, blue ammunition, gold while it loads. A red line shows what a defence is shooting at. Defences are not units and cost no tickets. A flag or bridge that is lost takes its defences with it. Gold rings: ordered with a set, waiting for supply."
func _aim(e: Ent) -> String: # what it is doing
	if e.w.is_empty() and e.sh.is_empty(): return ""
	var q: Dictionary = g.fort.aim(e); return " · shooting at %s, %s" % [q.n, h.km(q.d)] if not q.is_empty() else " · no target in range"
func _act(s: String, f: Callable) -> void: var b: Button = h._btn(s, func(): f.call(); t = 0); b.add_theme_font_size_override("font_size", 14); acts.add_child(b)

# ---------------- map ----------------
func _near(p: Vector2): # what the player clicked on
	var b = null; var bd := 16.0
	for e in g.fort.built(S): var d := at(e.pos.x + Map.ox, e.pos.z + Map.oz).distance_to(p); if d < bd: bd = d; b = e
	for j in g.fort.jobs: if j.t == 0 and j.old == null: var d := at(j.x, j.z).distance_to(p); if d < bd: bd = d; b = j
	return b
func _input(e: InputEvent) -> void:
	if S.is_empty(): return
	var full: float = g.fort.area(S.post) * 2.4 if S.has("post") else g.fort.REACH * 2.15; var m := (full - span) / 2
	if e is InputEventMouseMotion:
		mouse = e.position; if armed != "": red = 0.0
		if drag: c = (c - e.relative * span / map.size.x).clamp(Vector2(S.x - m, S.z - m), Vector2(S.x + m, S.z + m))
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_MIDDLE: drag = e.pressed; return
	if not (e is InputEventMouseButton and e.pressed): return
	mouse = e.position; t = 0; red = 0.0; var w := spot(e.position)
	match e.button_index:
		MOUSE_BUTTON_RIGHT: armed = ""; pick = null
		MOUSE_BUTTON_LEFT:
			if armed == "": pick = _near(e.position); return
			var no: String = g.fort.why(0, armed, w.x, w.y, true); if no == "" and g.sup[0] < g.fort.price(armed): no = "Not enough supply"
			if no != "": h.msg(no, BAD); return
			g.fort.start(0, armed, w.x, w.y); g.fx.beep(950)
			if g.sup[0] < g.fort.price(armed): armed = ""
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			var n := clampf(span * (.75 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.334), 150, full); c = w + (c - w) * n / span; span = n
			m = (full - n) / 2; c = c.clamp(Vector2(S.x - m, S.z - m), Vector2(S.x + m, S.z + m))
func _poly(e: Ent, R: Array, col: Color) -> void: # [x0, z0, x1, z1] in model coordinates
	var P := PackedVector2Array(); for q in [[0, 1], [2, 1], [2, 3], [0, 3]]: var w: Vector3 = g.rep.world(e, Vector3(R[q[0]], 0, R[q[1]])); P.append(at(w.x + Map.ox, w.z + Map.oz))
	map.draw_colored_polygon(P, col)
func _draw() -> void:
	var r := Rect2(Vector2.ZERO, map.size); map.draw_rect(r, Color(.06, .09, .11))
	if S.is_empty(): return
	var F = g.fort; var k := map.size.x / span; map.draw_texture_rect(g.sat.ground(map, map.size, c.x, c.y, span, 4600.0), r, false); h.draw_roads(map, r, c.x, c.y, span, maxf(2, 8 * k)); g.bri.draw_map(h, map, r, at, k, span, false); var flag: bool = S.has("post"); var tags := []
	map.draw_arc(at(S.x, S.z), (F.area(S.post) if flag else F.REACH) * k, 0, TAU, 96, Color(1, 1, 1, .35), 1.5, true)
	for T in g.sites: for s in T: for e in s.structs:
		if not r.grow(2000 * k).has_point(at(e.pos.x + Map.ox, e.pos.z + Map.oz)) or e.built: continue
		if e.alive and g.sat.stamp(map, e, at(e.pos.x + Map.ox, e.pos.z + Map.oz), k, 24.0):
			if not e.aux: tags.append([at(e.pos.x + Map.ox, e.pos.z + Map.oz), e.d.n])
			continue
		if F.PAVED.has(e.type): for i in F.PAVED[e.type]: _poly(e, g.foot[e.type][i], Color(.42, .43, .42))
		for b in Map.meta.BOX.get(e.fac, {}).get(e.type, []):
			var P := PackedVector2Array(); var yaw: float = e.yaw + b[4]; var o := Vector2(b[0], b[1]).rotated(-e.yaw); for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: var v := Vector2(q[0] * maxf(b[2], 1.2 / k), q[1] * maxf(b[3], 1.2 / k)).rotated(-yaw); P.append(at(e.pos.x + Map.ox + o.x + v.x, e.pos.z + Map.oz + o.y + v.y))
			map.draw_colored_polygon(P, Color(.78, .77, .72) if e.alive else Color(.16, .14, .13))
		if not e.aux: tags.append([at(e.pos.x + Map.ox, e.pos.z + Map.oz), e.d.n + ("" if e.alive else " (destroyed)")])
	if armed != "" and fit_t != null: map.draw_texture_rect(fit_t, r, false)
	for q in tags: h.tx(q[0] + Vector2(0, -12), q[1], 12, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 200, map)
	if flag: map.draw_circle(at(S.x, S.z), 7, Color.WHITE); map.draw_circle(at(S.x, S.z), 5, g.TEAMCSS[0]); h.tx(at(S.x, S.z) + Vector2(0, -12), S.n, 13, h.INK, HORIZONTAL_ALIGNMENT_CENTER, 200, map)
	var near := [] # [defence, its place on the map]: only what is on the map, a side can have more than a thousand
	for s in F.places(0): if r.grow((F.area(s.post) if s.has("post") else F.REACH) * k + 30).has_point(at(s.x, s.z)): for e in F.built(s): var p := at(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.grow((1500 if e.type == "strip" else e.r) * k + 30).has_point(p): near.append([e, p])
	for n in near: var q: Dictionary = F.aim(n[0]); if not q.is_empty(): _shoots(r, n[1], at(q.p.x + Map.ox, q.p.z + Map.oz), q)
	if armed == "strip" and F.air_of(S) != null: _poly(F.air_of(S), [F.KEPT[0], F.LINE - 23, F.KEPT[2], F.LINE + 23], Color(GOLD, .5))
	for n in near: if n[0].r * 2 * k > 20 or n[0].type == "strip": g.sat.stamp(map, n[0], n[1], k)
	for n in near: var e: Ent = n[0]; _mark(n[1], e.type, BLUE if not e.out else GOLD, is_same(e, pick), e.r * k); g.cnd.bars(map, n[1] + Vector2(0, 13), 22, g.cnd.of(e)); if is_same(e, pick): _range(n[1], e.type, k)
	for j in F.jobs: if j.t == 0: var p := at(j.x, j.z); _mark(p, j.ty, Color(.75, .75, .7), pick is Dictionary and is_same(j, pick), 0); map.draw_arc(p, 14, -PI / 2, -PI / 2 + TAU * (1 - j.left / F.items()[j.ty].t), 32, GOLD, 3, true)
	for q in F.sets.waits(0): if q.x != INF: # ordered with a set, waiting for supply
		var p := at(q.x, q.z); map.draw_circle(p, 10, Color(0, 0, 0, .45)); map.draw_arc(p, 9, 0, TAU, 24, GOLD, 1.5, true); h.tx(p + Vector2(0, 5), LETTER[F.items()[q.ty].g], 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	if armed != "" and mouse != Vector2.INF:
		var w := spot(mouse); var no: String = F.why(0, armed, w.x, w.y); if no == "" and g.sup[0] < F.price(armed): no = "Needs %d supply" % F.price(armed)
		_range(mouse, armed, k); _mark(mouse, armed, GOOD if no == "" else BAD, false, g.FAC.us.sdef[armed].r * k); map.draw_arc(mouse, (g.FAC.us.sdef[armed].r + F.GAP) * k, 0, TAU, 40, Color(1, 1, 1, .5), 1, true); if no != "": h.tx(mouse + Vector2(0, 32), no, 15, BAD.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 400, map)
	h.tx(Vector2(10, map.size.y - 10), "%s wide · wheel zooms, middle button moves" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map); map.draw_rect(r, Color(1, 1, 1, .25), false, 1)
func _shoots(r: Rect2, a: Vector2, b: Vector2, q: Dictionary) -> void: # a red line from a defence to its target, with the name where the line ends
	var L: PackedVector2Array = h.cut_line(r.grow(-4), a, b); if L.size() < 2: return
	map.draw_line(L[0], L[1], Color(1, .3, .22, .9), 2, true); var e := L[1] if L[1].distance_to(b) < L[0].distance_to(b) else L[0]; map.draw_circle(e, 4, Color(1, .3, .22)); h.tx(e.clamp(Vector2(90, 24), r.size - Vector2(90, 24)) + Vector2(0, -8), "%s  %s" % [q.n, h.km(q.d)], 13, Color(1, .7, .62), HORIZONTAL_ALIGNMENT_CENTER, 260, map)
func _range(p: Vector2, ty: String, k: float) -> void: map.draw_arc(p, minf(g.fort.items()[ty].r * k, 4000), 0, TAU, 128, Color(1, .9, .5, .5), 1.5, true)
func _mark(p: Vector2, ty: String, col: Color, on: bool, r: float) -> void:
	if r > 11: map.draw_arc(p, r, 0, TAU, 32, col, 1.5, true)
	map.draw_circle(p, 10, Color(0, 0, 0, .75)); map.draw_circle(p, 8.5, col); h.tx(p + Vector2(0, 5), LETTER[g.fort.items()[ty].g], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 30, map)
	if on: map.draw_arc(p, 15, 0, TAU, 32, GOLD, 2.5, true)
