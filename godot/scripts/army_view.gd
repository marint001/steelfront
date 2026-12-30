extends RefCounted
# The list of all your units (key O): what each one is doing and where, and a map to send the selected ones somewhere.
# Its second page (key I, Commander mode) deploys new ones: choose a unit on the left, click the flag or base where it starts.
# Works in Commander mode and, for your allies, while you play as one unit (the battle then stands still while it is open).
const GOLD := Color(1, .82, .3); const GOOD := Color(.62, .96, .62); const BAD := Color(1, .5, .42)
const KIND := {all = "All", wait = "Waiting", move = "On the way", fight = "Fighting", hurt = "Damaged"}
const COL := {n = 34.0, hp = 262.0, what = 346.0, place = 566.0}; const HEAD := {n = "Unit", hp = "Health", what = "Doing", place = "Near"}
var NEWROW := 19.0; const NC := {g = 10.0, k = 124.0, n = 212.0, v = 394.0, c = 468.0, b = 536.0, h = 578.0, r = 638.0, s = 718.0}; const NH := {g = "Group", k = "Type", n = "Unit", v = "Speed", c = "Costs", b = "Time", h = "You have", r = "Reserve", s = ""}; const PLUS := 44.0 # from the minus to the plus of the reserve
const ROW := 26.0; const W := 760.0; const WS := 872.0; const H := 546.0; const MAP := 640.0
var h; var g; var C; var box: PanelContainer; var head: Label; var types: GridContainer; var kinds: HBoxContainer; var list: Control; var bar: VScrollBar; var map: Control; var hint: Label; var still_b: Button; var close_b: Button; var bt := {}; var tb := {}; var kb := {}
var page := "units"; var units: VBoxContainer; var shop: VBoxContainer; var goods: Control; var acts: HBoxContainer; var works: Label; var kits: HBoxContainer; var kitl: Label; var crew: HBoxContainer; var men := {}; var tip: Label; var kit_of := ""; var tabs := {}; var pick := "tank"; var can: Array = []; var why := {}; var have := {}; var over: Ent = null # can: places where pick can start
var acts2: HBoxContainer; var beat := false # the next click on the map says where to patrol
var L: Array = []; var V: Array = []; var type := "*"; var kind := "all"; var sort := "n"; var last: Ent = null; var t := 0.0; var from := "" # L: rows [unit, doing, kind, place]; V: the same rows with the names of the groups between them; from: the game state it was opened in
var vc := Vector2.ZERO; var span := 0.0; var drag := {}; var mouse := Vector2.INF; var said := ""; var said_c := GOOD
func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Your units"); var v: VBoxContainer = box.get_child(0); v.get_child(0).queue_free(); v.add_theme_constant_override("separation", 7)
	var top := HBoxContainer.new(); v.add_child(top); for q in [["units", "Your units"], ["new", "Deploy new"]]: tabs[q[0]] = h._btn(q[1], func(): show_page(q[0])); tabs[q[0]].toggle_mode = true; tabs[q[0]].custom_minimum_size.x = 140; top.add_child(tabs[q[0]])
	head = h._lab("", 16, h.INK); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(head)
	still_b = h._btn("", func(): g.net.toggle(); t = 0); still_b.toggle_mode = true; still_b.custom_minimum_size.x = 150; top.add_child(still_b); close_b = h._btn("", close, true); top.add_child(close_b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); v.add_child(row)
	shop = VBoxContainer.new(); shop.custom_minimum_size.x = WS; shop.add_theme_constant_override("separation", 8); row.add_child(shop); h.country(shop, func(): t = 0); goods = Control.new(); goods.custom_minimum_size = Vector2(WS, NEWROW * (g.ORDER.size() + 1)); goods.draw.connect(_draw_goods); goods.gui_input.connect(_goods_input); shop.add_child(goods)
	kits = HBoxContainer.new(); kits.custom_minimum_size.y = 28; shop.add_child(kits); kitl = h._lab("", 14, h.INK); kitl.custom_minimum_size = Vector2(522, 40); kitl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; kitl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var low := HBoxContainer.new(); low.custom_minimum_size = Vector2(WS, 40); low.add_theme_constant_override("separation", 16); shop.add_child(low); crew = HBoxContainer.new(); crew.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; low.add_child(crew); low.add_child(kitl) # soldiers on board, and next to it what the unit is for
	crew.add_child(h._lab("Soldiers on board", 15, h.KH)); men.less = _small(crew, "−", func(): _men(-1), 28); men.n = h._lab("", 15, h.INK); men.n.custom_minimum_size.x = 62; men.n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; crew.add_child(men.n); men.more = _small(crew, "+", func(): _men(1), 28); men.cost = h._lab("", 14, h.DIM); men.cost.custom_minimum_size.x = 76; crew.add_child(men.cost)
	for c in [crew, men.less, men.more]: c.tooltip_text = "How many soldiers start in every new one you order. They are paid when it starts. A helicopter also fetches this many from its base each time, with 0 it waits there"
	var l := VBoxContainer.new(); units = l; l.custom_minimum_size.x = W; l.add_theme_constant_override("separation", 5); row.add_child(l)
	types = GridContainer.new(); types.columns = 6; l.add_child(types); kinds = HBoxContainer.new(); l.add_child(kinds)
	for k in KIND: kb[k] = _small(kinds, KIND[k], func(): kind = k; bar.value = 0, 124)
	var fr := HBoxContainer.new(); fr.add_theme_constant_override("separation", 2); l.add_child(fr); list = Control.new(); list.clip_contents = true; list.custom_minimum_size = Vector2(W - 14, H); list.draw.connect(_draw_list); list.gui_input.connect(_list_input); list.mouse_exited.connect(func(): over = null); fr.add_child(list)
	bar = VScrollBar.new(); bar.custom_minimum_size.x = 12; bar.value_changed.connect(func(_x): list.queue_redraw()); fr.add_child(bar)
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 7); row.add_child(r)
	map = Control.new(); map.clip_contents = true; map.custom_minimum_size = Vector2(MAP, MAP); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.mouse_exited.connect(func(): mouse = Vector2.INF); r.add_child(map)
	hint = h._lab("", 15, h.INK); hint.custom_minimum_size = Vector2(MAP, 24); hint.clip_text = true; r.add_child(hint)
	var b := HBoxContainer.new(); acts = b; b.custom_minimum_size.y = 28; r.add_child(b); works = h._lab("", 14, h.DIM); works.custom_minimum_size = Vector2(MAP, 24); works.clip_text = true; b.add_child(works); tip = h._lab("", 14, h.INK); tip.custom_minimum_size = Vector2(MAP, 40); tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; r.add_child(tip)
	acts2 = HBoxContainer.new(); acts2.custom_minimum_size.y = 28; r.add_child(acts2)
	for q in [["all", "Select all", _all], ["none", "Clear", func(): C.sel = []], ["hold", "Hold", func(): C.hold(); _say("Holding position")], ["rel", "Act freely", func(): C.release(); _say("They decide for themselves")], ["home", "Base, repair", func(): C.go_home(); _say("Returning to base")], ["eye", "Radar", _radar], ["pos", "Control", _control]]: bt[q[0]] = _small(b, q[1], q[2], 87)
	for q in [["pat", "Patrol", func(): beat = not beat; said = ""], ["ret", "Retire", func(): _say(g.ros.press("retire"))], ["up", "Upgrade", func(): _say(g.ros.press("up"))], ["atm", "Anti-tank missile", _atm], ["gsh", "Guided shells", _gsh]]: bt[q[0]] = _small(acts2, q[1], q[2], 122)
	bt.atm.tooltip_text = "Fit an anti-tank missile on the selected trucks and carriers that have none, %d supply each" % g.ext.COST; bt.gsh.tooltip_text = "Four guided shells for each selected modern howitzer, %d supply each. They hit within 5 m, but only an enemy your side sees now" % g.ext.SET
	bt.pat.toggle_mode = true; bt.pat.tooltip_text = "Then click a place on the map: they keep moving around in the area there and never leave it for good"
	bt.all.tooltip_text = "Every unit in the list, also those you have to scroll to"; bt.eye.tooltip_text = "Fit a small radar on the selected ground vehicles, 1 supply each. It warns of drones within 3 km and aircraft within 8 km"; bt.home.tooltip_text = "Send them to the nearest base for repairs"; bt.pos.tooltip_text = "Take the wheel of the selected unit yourself"
func _small(par: Control, s: String, f: Callable, w: float) -> Button:
	var b: Button = h._btn(s, func(): f.call(); t = 0); b.toggle_mode = par != null and (par == kinds or par == types); b.clip_text = true; b.custom_minimum_size = Vector2(w, 28); b.add_theme_font_size_override("font_size", 13); par.add_child(b)
	for q in ["normal", "hover", "pressed", "disabled"]: var sb: StyleBoxFlat = b.get_theme_stylebox(q).duplicate(); sb.set_content_margin_all(4); b.add_theme_stylebox_override(q, sb)
	return b
func keys_changed() -> void: close_b.text = g.opt.t("Close  {O}" if page == "units" else "Close  {I}") if g.opt != null else "Close"
static func about(d: Dictionary) -> String: # what an aircraft is good and bad at: src/js/flight.js
	return "Strong: %s.  Weak: %s." % [d.fly.pro, d.fly.con] if d.has("fly") else ""
static func speed(d: Dictionary) -> Array: # [top speed, the whole story]. The same factors as in game.gd: drive, _player, fastest
	var k := func(v: float) -> int: return roundi(v * 3.6)
	if not d.has("spd"): return ["", ""]
	match d.dom:
		"jet":
			var ab: bool = d.has("fly") and d.fly.dry < 1; if ab and d.fly.has("mach"): var hi: float = d.fly.mach * 295.07; return ["%d km/h" % k.call(hi), "Speed: Mach %.1f (%d km/h) from 11 km up with afterburner, %d km/h near the ground, normally %d." % [d.fly.mach, k.call(hi), k.call(d.maxSpd * 1.15), k.call(d.spd)]]
			var top: int = k.call(d.maxSpd * (1.15 if ab else 1.0)); return ["%d km/h" % top, "Speed: %d km/h, normally %d." % [top, k.call(d.spd)] if not ab else "Speed: %d km/h with afterburner, normally %d." % [top, k.call(d.spd)]]
		"heli": return ["%d km/h" % k.call(d.spd), "Speed: %d km/h, %d with Shift when you fly it." % [k.call(d.spd), k.call(d.spd * 1.3)]]
		"sea": return ["%d km/h" % k.call(d.spd), "Speed: %d km/h (%d knots)." % [k.call(d.spd), roundi(d.spd * 1.944)]]
	if d.spd < 10: return ["%d km/h" % k.call(d.spd), "Speed: %d km/h on foot, %d when you sprint yourself." % [k.call(d.spd), k.call(d.spd * 1.7)]]
	return ["%d / %d km/h" % [k.call(d.spd), k.call(d.spd * 1.25)], "Speed: %d km/h on roads and with Shift, %d across country." % [k.call(d.spd * 1.25), k.call(d.spd)]]
func _say(s: String, c := GOOD) -> void: said = s; said_c = c

func toggle(p := "units") -> void:
	if box.visible and page == p: close()
	elif box.visible: show_page(p)
	else: page = p; open()
func show_page(p: String) -> void:
	page = p; said = ""; over = null; h._pickers(); keys_changed(); if p == "new": _all_places()
	_refresh(); _fit()
func _all_places() -> void: # show every flag and base of yours
	var S: Array = g.spawn_points(0); if S.is_empty(): return
	var r := Rect2(S[0].x, S[0].z, 0, 0); for s in S: r = r.expand(Vector2(s.x, s.z))
	vc = r.get_center(); span = clampf(maxf(r.size.x, r.size.y) * 1.2, 20000, Map.full); _clamp()
func _fit() -> void: h.fit(box)
func open() -> void:
	if not g.state in ["play", "cmd"]: return
	h.plan.close(); h.raid.close(); h.flights.close(); h.strike.close(); h.evts.close(); C = g.cmd; over = null; h._pickers(); if g.state == "play": page = "units"
	if h.tech_box.visible: h.toggle_tech()
	if h.fort.box.visible: h.fort.toggle()
	from = g.state; type = "*"; kind = "all"; last = null; said = ""; drag = {}; bar.value = 0
	if from == "play": g.still = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; C.sel = C.sel.filter(C.selectable)
	if span == 0 or from == "play": var P: Vector2 = Vector2(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz) if from == "play" else Vector2(C.x, C.z); vc = P; span = 60000.0
	keys_changed(); box.show(); if page == "new": _all_places()
	_refresh(); _clamp(); box.move_to_front(); _fit()
func close() -> void:
	if not box.visible: return
	box.hide(); drag = {}
	if from == "play": g.still = false; if g.state == "play": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _all() -> void: C.sel = L.map(func(q): return q[0])
func _radar() -> void: var n: int = g.eye_.buy(C.sel); _say("%d vehicle%s got a small radar" % [n, "" if n == 1 else "s"] if n > 0 else "Research small radars first" if not g.eye_.known(0) else "No supply, or none of these can carry one", GOOD if n > 0 else BAD)
func _atm() -> void: var n: int = g.ext.buy(C.sel); _say("%d carrier%s got an anti-tank missile" % [n, "" if n == 1 else "s"] if n > 0 else "Research the anti-tank missile post first" if not g.ext.known(0) else "No supply, or none of these can carry one", GOOD if n > 0 else BAD)
func _gsh() -> void: var n: int = g.ext.load_(C.sel); _say("%d howitzer%s loaded guided shells" % [n, "" if n == 1 else "s"] if n > 0 else "Research guided shells first" if not g.ext.ready(0) else "No supply, or no modern howitzer that needs some", GOOD if n > 0 else BAD)
func _control() -> void:
	if C.sel.size() == 1 and g.state == "cmd": var u: Ent = C.sel[0]; close(); C.possess(u)

# ---------------- list ----------------
func tick(dt: float) -> void:
	if not box.visible: return
	if g.state != from: close(); return
	t -= dt; if t <= 0: t = .4; _refresh()
	map.queue_redraw()
func _refresh() -> void:
	for k in tabs: tabs[k].set_pressed_no_signal(k == page)
	works.visible = page == "new"; tip.visible = page == "new"; tabs.new.visible = from == "cmd"; units.visible = page == "units"; shop.visible = page == "new"; acts2.visible = page == "units"; for k in bt: bt[k].visible = page == "units" and (not k in ["pos", "ret", "up"] or from == "cmd")
	C.sel = C.sel.filter(C.selectable); var A: Array = g.ents.filter(C.selectable); var cnt := {}; var kn := {all = A.size(), wait = 0, move = 0, fight = 0, hurt = 0}; L = []
	for u in A:
		var D: Array = C.doing(u); var hurt: bool = u.hp < u.d.hp * .5; cnt[u.type] = cnt.get(u.type, 0) + 1; kn[D[1]] = kn.get(D[1], 0) + 1; if hurt: kn.hurt += 1
		if (type == "*" or u.type == type) and (kind == "all" or kind == D[1] or (kind == "hurt" and hurt)): L.append([u, D[0], D[1], C.place(u.pos.x + Map.ox, u.pos.z + Map.oz)])
	if type != "*" and not cnt.has(type): type = "*"; t = 0
	var id := func(u: Ent) -> int: return g.ORDER.find(u.type)
	L.sort_custom(func(a, b):
		if sort == "hp" and a[0].hp / a[0].d.hp != b[0].hp / b[0].d.hp: return a[0].hp / a[0].d.hp < b[0].hp / b[0].d.hp
		if sort == "what" and a[1] != b[1]: return a[1] < b[1]
		if sort == "place" and a[3] != b[3]: return a[3] < b[3]
		var i: int = id.call(a[0]); var j: int = id.call(b[0]); return i < j if i != j else a[0].d.n < b[0].d.n if a[0].d.n != b[0].d.n else a[0].get_instance_id() < b[0].get_instance_id())
	V = []; var gr := ""
	for q in L:
		var G: String = g.group(q[0].type); if sort == "n" and G != gr: gr = G; V.append(G)
		V.append(q)
	for k in ["*"] + g.ALL:
		if not tb.has(k): tb[k] = _small(types, "", func(): type = k; bar.value = 0, 122)
		tb[k].visible = k == "*" or cnt.has(k); tb[k].text = "All types  %d" % A.size() if k == "*" else "%s  %d" % [C.SHORT[k], cnt.get(k, 0)]; tb[k].set_pressed_no_signal(type == k)
	for k in kb: kb[k].text = "%s  %d" % [KIND[k], kn[k]]; kb[k].set_pressed_no_signal(kind == k)
	var n: int = C.sel.size(); head.text = "%d units   ·   %d selected%s" % [A.size(), n, "   ·   battle paused" if g.still else ""]
	still_b.text = "Continue battle" if g.still else "Pause battle"; still_b.set_pressed_no_signal(g.still); still_b.visible = from == "cmd"
	for k in ["none", "hold", "rel", "home", "pat", "ret"]: bt[k].disabled = n == 0
	if n == 0: beat = false
	var old: Array = C.sel.filter(g.ros.modern); bt.up.disabled = old.is_empty(); bt.pat.set_pressed_no_signal(beat); bt.ret.text = "Sure? +%d supply" % g.ros.total(C.sel) if g.ros.ask == "retire" else "Retire"; bt.up.text = "Sure? −%d supply" % g.ros.cost(old) if g.ros.ask == "up" else "Upgrade"; bt.ret.tooltip_text = C.bt.ret.tooltip_text; bt.up.tooltip_text = C.bt.up.tooltip_text
	bt.eye.disabled = not C.sel.any(g.eye_.can); bt.atm.disabled = not C.sel.any(g.ext.can); bt.gsh.disabled = not C.sel.any(g.ext.room)
	bt.all.disabled = L.is_empty(); bt.pos.disabled = n != 1
	if page == "new": _refresh_new(cnt); return
	bar.max_value = V.size() * ROW; bar.page = H - ROW; bar.step = 1; bar.visible = bar.max_value > bar.page
	hint.text = said if said != "" else "Click units in the list, then click the map to send them there." if n == 0 else "Click the middle of the area where they should patrol." if beat else "Click the map to send %s there, or click an enemy to attack it." % ("this unit" if n == 1 else "these %d units" % n); hint.add_theme_color_override("font_color", said_c if said != "" else h.INK)
	list.queue_redraw()
func _refresh_new(cnt: Dictionary) -> void:
	NEWROW = minf(19.0, 646.0 / (g.ORDER.size() + 1)); goods.custom_minimum_size.y = NEWROW * (g.ORDER.size() + 1); have = cnt; for k in g.ORDER: why[k] = C.no_buy(k)
	can = C.starts(pick) if g.tech.gen(0, pick) >= 0 else []; var tm: int = C.T.team_count(0); head.text = "Supply %d%s   ·   %d of %d units   ·   reserve %d of %d" % [g.sup[0], " (+%.1f per second)" % g.tech.income(0) if g.tech.on() else "", tm, g.cap(0), g.yard.held(0), g.yard.room(0)]; works.text = g.yard.line(); works.tooltip_text = works.text
	var no: String = why[pick]; var nm: String = g.udef(0, pick).n; hint.text = said if said != "" else "%s: %s" % [nm, no] if no != "" else ("Click a green place on the map to deploy the %s there" % nm + (" from the reserve." if g.yard.held(0, pick, g.fac(0)) > 0 else ". It is there at once." if g.ros.instant(pick) else ", ready in %d s." % g.yard.TIME[pick])) if not can.is_empty() else "%s: no place to start it" % nm
	hint.add_theme_color_override("font_color", said_c if said != "" else BAD if no != "" or can.is_empty() else h.INK); _kits(); goods.queue_redraw()
func _men(d: int) -> void: C.T.choose(pick, C.T.wanted(pick) + d); said = ""
func _kits() -> void: # the loadouts of the chosen unit
	var most: int = C.T.most(pick) if g.tech.gen(0, pick) >= 0 else 0; crew.visible = most > 0; var n: int = C.T.wanted(pick); men.n.text = "%d of %d" % [n, most]; men.less.disabled = n <= 0; men.more.disabled = n >= most; men.cost.text = "+%d supply" % (n * g.tech.price(0, "inf")) if C.T.use_supply() else ""
	var O: Array = g.ld.mine(pick) if g.tech.gen(0, pick) >= 0 else []; var eye: bool = g.eye_.fits(pick) and g.eye_.known(0); var atm: bool = g.ext.fits(pick) and g.ext.known(0); var gsh: bool = g.ext.guns(pick) and g.ext.ready(0); var id := "%s %s %s %s %s %s" % [pick, g.fac(0), O, eye, atm, gsh]
	if id != kit_of:
		kit_of = id; for c in kits.get_children(): kits.remove_child(c); c.queue_free()
		if not O.is_empty(): kits.add_child(h._lab("Loadout", 15, h.KH))
		for k in O: var b := _small(kits, g.ld.title(k), func(): g.ld.sel[pick] = k; said = "", 118); b.toggle_mode = true; b.set_meta("k", k); b.tooltip_text = Map.meta.LOADS.info[k]
		if not O.is_empty(): for k in g.ld.locked(pick): var b := _small(kits, g.ld.title(k), func(): pass, 118); b.disabled = true; b.tooltip_text = g.ld.needs(pick)
		if eye: kits.add_child(h._lab("Small radar", 15, h.KH)); for q in [[false, "Without"], [true, "Fitted (+1)"]]: var b := _small(kits, q[1], func(): g.eye_.want = q[0], 118); b.toggle_mode = true; b.set_meta("eye", q[0])
		for e in [[atm, "want", "Anti-tank missile", g.ext.COST], [gsh, "want_s", "Guided shells", g.ext.SET]]:
			if e[0]: kits.add_child(h._lab(e[2], 15, h.KH)); for q in [[false, "Without"], [true, "Four (+%d)" % e[3] if e[1] == "want_s" else "Fitted (+%d)" % e[3]]]: var b := _small(kits, q[1], func(): g.ext.set(e[1], q[0]), 118); b.toggle_mode = true; b.set_meta("ext", [e[1], q[0]])
	for b in kits.get_children(): if b.has_meta("eye"): b.set_pressed_no_signal(b.get_meta("eye") == g.eye_.want)
	for b in kits.get_children(): if b.has_meta("ext"): b.set_pressed_no_signal(b.get_meta("ext")[1] == g.ext.get(b.get_meta("ext")[0]))
	for b in kits.get_children(): if b.has_meta("k"): b.set_pressed_no_signal(b.get_meta("k") == g.ld.chosen(pick))
	kitl.text = "%s: %s" % [Map.meta.LOADS.info[g.ld.chosen(pick)], g.ld.text(pick, g.ld.chosen(pick))] + ("\n" + g.ld.needs(pick) if g.ld.needs(pick) != "" else "") if not O.is_empty() else "Warns of drones within 3 km and aircraft within 8 km%s." % ("" if most > 0 else ", and helps guns to hit drones") if eye else g.udef(0, pick).role
	tip.text = (speed(g.udef(0, pick))[1] + "  " + ("The small radar also helps guns to hit drones." if eye and most > 0 else "" if eye else about(g.udef(0, pick)))).strip_edges()
func _draw_goods() -> void:
	var f := func(x: float, y: float, s: String, w: float, c: Color) -> void: goods.draw_string(h.font, Vector2(x, y + 15), _cut(s, w), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
	goods.draw_rect(Rect2(Vector2.ZERO, goods.size), Color(0, 0, 0, .3)); goods.draw_rect(Rect2(0, 0, goods.size.x, NEWROW), Color(.13, .16, .12)); for k in NC: f.call(NC[k], 0, NH[k], 120, h.DIM)
	var gr := ""
	for i in g.ORDER.size():
		var k: String = g.ORDER[i]; var y: float = (i + 1) * NEWROW; var d: Dictionary = g.udef(0, k); var no: String = why.get(k, ""); var c: Color = h.INK if no == "" else h.DIM
		if k == pick: goods.draw_rect(Rect2(0, y, goods.size.x, NEWROW - 1), Color(GOLD, .24))
		elif i % 2 == 1: goods.draw_rect(Rect2(0, y, goods.size.x, NEWROW - 1), Color(1, 1, 1, .035))
		f.call(NC.k, y, C.SHORT[k], 100, c); f.call(NC.n, y, d.n, NC.v - NC.n - 6, c); f.call(NC.v, y, speed(d)[0], NC.c - NC.v - 4, c); f.call(NC.c, y, "%d supply" % g.tech.price(0, k) if g.tech.gen(0, k) >= 0 else "locked", 80, c); f.call(NC.b, y, "now" if g.ros.instant(k) else "%d s" % g.yard.TIME[k], 44, c); f.call(NC.h, y, str(have.get(k, 0)), 50, c); _stock_cell(k, y); f.call(NC.s, y, no if no != "" else d.role, goods.size.x - NC.s - 6, BAD.lightened(.2) if no != "" else h.DIM)
		var G: String = g.group(k); if G == gr: continue
		gr = G; if i > 0: goods.draw_line(Vector2(0, y), Vector2(goods.size.x, y), Color(h.KH, .45))
		var two := G.replace(" and ", " and\n").split("\n"); for j in two.size(): f.call(NC.g, y + j * NEWROW, two[j], NC.k - NC.g - 4, h.KH) # a group with "and" has at least two units
func _stock_cell(k: String, y: float) -> void: # minus, how many stand ready (and are being built), plus
	var n: int = g.yard.held(0, k, g.fac(0)); var m: int = g.yard.making(0, k, g.fac(0)); var more: bool = C.no_stock(k) == ""
	for q in [[0.0, "−", n + m > 0], [PLUS, "+", more]]: goods.draw_rect(Rect2(NC.r + q[0], y + 1, 20, 18), Color(1, 1, 1, .16 if q[2] else .04)); goods.draw_string(h.font, Vector2(NC.r + q[0], y + 15), q[1], HORIZONTAL_ALIGNMENT_CENTER, 20, 15, h.INK if q[2] else h.DIM)
	goods.draw_string(h.font, Vector2(NC.r + 20, y + 16), str(n) + ("+%d" % m if m > 0 else ""), HORIZONTAL_ALIGNMENT_CENTER, PLUS - 20, 13, GOLD if m > 0 else h.INK if n > 0 else h.DIM)
func _goods_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var i := int(e.position.y / NEWROW) - 1; if i >= 0 and i < g.ORDER.size(): _row(g.ORDER[i], e.position.x - NC.r)
func _row(k: String, x: float) -> void: # x: from the minus of the reserve
	pick = k; said = ""; t = 0; can = []
	if x >= PLUS and x < PLUS + 20: if C.reserve(k): _say("%s for the reserve, ready in %d s. It replaces the next one you lose." % [g.udef(0, k).n, g.yard.TIME[k]]); h.msg_t = 0
	else: _say(h.msg_s, BAD)
	if x >= 0 and x < 20 and g.yard.cancel(0, k, g.fac(0)): _say("One %s less in the reserve, its supply is back." % g.udef(0, k).n)
func _start(p: Vector2) -> Dictionary: # the place under the mouse where the chosen unit can start
	var b := {}; var bd := 18.0
	for s in can: var q := _at(Vector2(s.x, s.z)).distance_to(p); if q < bd: bd = q; b = s
	return b
func _deploy(p: Vector2) -> void:
	t = 0; var s := _start(p); if s.is_empty(): _say(why[pick] if why.get(pick, "") != "" else "Click one of the green places. The unit cannot start elsewhere.", BAD); return
	var u: Ent = C.buy(pick, s); if C.queued: _say("%s for %s, ready in %d s. Click again for another one." % [g.udef(0, pick).n, s.n, g.yard.TIME[pick]])
	elif u == null: _say(h.msg_s, BAD)
	else: _say("%s deployed at %s. Click again for another one, or open \"Your units\" to send it somewhere." % [u.d.n, s.n] if C.T.lack == "" else "%s deployed at %s, %s" % [u.d.n, s.n, C.T.lack], GOOD if C.T.lack == "" else GOLD); last = u
	h.msg_t = 0
func _draw_list() -> void:
	list.draw_rect(Rect2(0, 0, list.size.x, list.size.y), Color(0, 0, 0, .3)); var y0: float = ROW - bar.value; var f := func(x: float, y: float, s: String, w: float, c: Color) -> void: list.draw_string(h.font, Vector2(x, y + 18), _cut(s, w), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
	for i in range(maxi(0, int(bar.value / ROW)), mini(V.size(), int((bar.value + H) / ROW) + 1)):
		var y: float = y0 + i * ROW; if V[i] is String: list.draw_rect(Rect2(0, y, list.size.x, ROW - 1), Color(h.KH, .1)); f.call(9.0, y, V[i], 400, h.KH); continue
		var q: Array = V[i]; var u: Ent = q[0]; var on: bool = C.sel.has(u); if on: list.draw_rect(Rect2(0, y, list.size.x, ROW - 1), Color(GOLD, .2))
		elif i % 2 == 1: list.draw_rect(Rect2(0, y, list.size.x, ROW - 1), Color(1, 1, 1, .035))
		list.draw_rect(Rect2(9, y + 6, 13, 13), GOLD if on else Color(1, 1, 1, .5), on, -1.0 if on else 1.5)
		if on: list.draw_polyline(PackedVector2Array([Vector2(11.5, y + 12.5), Vector2(14.5, y + 15.5), Vector2(19.5, y + 9)]), Color(.1, .1, .06), 2, true)
		var k: float = clampf(u.hp / u.d.hp, 0, 1); f.call(COL.n, y, u.d.n + (" · " + g.ld.title(u.kit) if u.kit != "mix" else (" · radar" if u.radar and u.unit else "") + (" · anti-tank missile" if u.atm else "") + (" · %d guided shells" % g.ext.left(u) if g.ext.slot(u) >= 0 else "")) + (" (+%d)" % u.cargo.size() if not u.cargo.is_empty() else ""), COL.hp - COL.n - 8, h.INK); list.draw_rect(Rect2(COL.hp, y + 9, 66, 7), Color(1, 1, 1, .15)); list.draw_rect(Rect2(COL.hp, y + 9, 66 * k, 7), Color(.5, .83, .42) if k > .5 else GOLD if k > .25 else BAD)
		f.call(COL.what, y, q[1], COL.place - COL.what - 8, GOLD if q[2] == "wait" else Color(1, .72, .66) if q[2] == "fight" else h.INK); f.call(COL.place, y, q[3], list.size.x - COL.place - 6, h.DIM)
	if L.is_empty(): h.tx(Vector2(list.size.x / 2, 90), "No units here", 16, h.DIM, HORIZONTAL_ALIGNMENT_CENTER, 400, list)
	list.draw_rect(Rect2(0, 0, list.size.x, ROW), Color(.13, .16, .12))
	for k in COL: f.call(COL[k], 0, HEAD[k] + ("  ▾" if sort == k else ""), 150, h.KH if sort == k else h.DIM)
func _cut(s: String, w: float) -> String: # to the width of its column
	if h.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= w: return s
	while s.length() > 1 and h.font.get_string_size(s + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > w: s = s.left(-1)
	return s + "…"
func _list_input(e: InputEvent) -> void: # click: on or off. Shift: everything from the last one to here
	if e is InputEventMouseMotion: var j := int((e.position.y - ROW + bar.value) / ROW); over = V[j][0] if e.position.y >= ROW and j >= 0 and j < V.size() and V[j] is Array else null; return
	if not (e is InputEventMouseButton and e.pressed): return
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP: bar.value -= ROW * 3
		MOUSE_BUTTON_WHEEL_DOWN: bar.value += ROW * 3
		MOUSE_BUTTON_LEFT:
			said = ""; t = 0
			if e.position.y < ROW:
				for k in COL: if e.position.x >= COL[k]: sort = k
				return
			var i := int((e.position.y - ROW + bar.value) / ROW); if i < 0 or i >= V.size() or V[i] is String: return
			i = L.find(V[i]); var u: Ent = L[i][0]; var a := -1; for j in L.size(): if L[j][0] == last: a = j
			if e.shift_pressed and a >= 0:
				for j in range(mini(a, i), maxi(a, i) + 1): if not C.sel.has(L[j][0]): C.sel.append(L[j][0])
			elif C.sel.has(u): C.sel.erase(u)
			else: C.sel.append(u)
			last = u
			if C.sel.size() == 1 and not e.shift_pressed: var s: Ent = C.sel[0]; var p := Vector2(s.pos.x + Map.ox, s.pos.z + Map.oz); if not Rect2(vc - Vector2.ONE * span * .45, Vector2.ONE * span * .9).has_point(p): vc = p; _clamp() # show where it is

# ---------------- map ----------------
func _at(p: Vector2) -> Vector2: return (p - vc) * MAP / span + Vector2.ONE * MAP / 2
func _world(p: Vector2) -> Vector2: return vc + (p - Vector2.ONE * MAP / 2) * span / MAP
func _clamp() -> void: vc = Map.hold(vc, span, span)
func aimed(p: Vector2) -> Array: # what a click at p means: [world place, enemy or null, text]. A flag comes before the units around it
	var w := _world(p); var k := span / MAP; var bd := 11.0 * k; var P := {}
	for q in g.points: var d := w.distance_to(Vector2(q.x, q.z)); if d < bd: bd = d; P = q
	if not P.is_empty(): return [Vector2(P.x, P.z), null, "Go to " + P.n]
	var e: Ent = C._near_world(w, C.seen, 9 * k); if e != null: return [Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz), e, "Attack " + e.d.n]
	if C.sel.any(C.T.soldier): # soldiers and a transport of yours
		var v: Ent = C._near_world(w, func(q): return q.team == 0 and C.T.lifts(q) and not q.is_player, minf(9 * k, 600)); if v != null: return [w, null, "Get into " + v.d.n, v]
	return [w, null, "Go here, " + C.place(w.x, w.y)]
func _map_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		mouse = e.position; if drag.has("a") and (drag.has("on") or e.position.distance_to(drag.a) > 6): drag.on = true; vc -= e.relative * span / MAP; _clamp()
		return
	if not e is InputEventMouseButton: return
	mouse = e.position
	if e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE: drag = {a = e.position}
			MOUSE_BUTTON_RIGHT: _send(e.position)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN: var w := _world(e.position); var n: float = h.g.sat.zoom(span, e.button_index == MOUSE_BUTTON_WHEEL_UP, Map.full); vc = w + (vc - w) * n / span; span = n; _clamp()
		return
	var D := drag; drag = {}
	if e.button_index == MOUSE_BUTTON_LEFT and D.has("a") and not D.has("on"): _send(e.position)
func _send(p: Vector2) -> void:
	t = 0; if page == "new": _deploy(p); return
	if C.sel.is_empty(): # nothing chosen yet: a click picks the unit there
		var u: Ent = C._near_world(_world(p), C.selectable, 9 * span / MAP); said = ""
		if u != null: C.sel = [u]; last = u
		else: _say("Select units in the list first", BAD)
		return
	var A := aimed(p); var b := beat; beat = false
	if A.size() > 3 and not b: var k: int = C.aboard(C.sel.filter(C.T.soldier), [A[3]]); _say(h.msg_s, GOOD if k > 0 else BAD); return
	if b: A[1] = null; A[2] = "Patrol near " + C.place(A[0].x, A[0].y).get_slice(",", 0)
	var n: int = C.order(A[0], A[1], b); if n == 0: _say(h.msg_s, BAD); return
	var a2: String = A[2]; var left: int = C.sel.size() - n; _say("%d %s: %s%s" % [n, "unit" if n == 1 else "units", a2.left(1).to_lower() + a2.substr(1), " · %d cannot go there" % left if left > 0 else ""])
func _draw_places() -> void: # deploying: where the chosen unit can start
	var on := _start(mouse) if mouse != Vector2.INF else {}; var ok: bool = why.get(pick, "") == ""; var c := GOOD if ok else GOLD
	var plan: Dictionary = h.g.udef(0, pick); if mouse != Vector2.INF and not h.g.eye_.dish(plan).is_empty(): h.g.eye_._reach(map, Rect2(0, 0, MAP, MAP), mouse, MAP / span, plan, .7, true) # what a radar aircraft would see from there
	for s in can: var q := _at(Vector2(s.x, s.z)); map.draw_circle(q, 13, Color(c, .25)); map.draw_arc(q, 13, 0, TAU, 28, c, 2.2, true)
	if not on.is_empty(): var q := _at(Vector2(on.x, on.z)); map.draw_arc(q, 18, 0, TAU, 32, Color.WHITE, 2.5, true); h.tx(Vector2(clampf(q.x, 150, MAP - 150), q.y - 24 if q.y > 46 else q.y + 40), "Deploy %s at %s" % [g.udef(0, pick).n, on.n] if ok else why[pick], 15, c.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 400, map)
	g.ros.mark(map, func(wx: float, wz: float) -> Vector2: return _at(Vector2(wx, wz)), map.size); h.tx(Vector2(10, MAP - 10), "%s wide · wheel zoom · drag to move" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map)
func _draw_map() -> void:
	var r := Rect2(0, 0, MAP, MAP); h.draw_map(map, r, vc.x, vc.y, span, true); if page == "new": _draw_places(); return
	var at := func(wx: float, wz: float) -> Vector2: return _at(Vector2(wx, wz))
	var hov: Ent = over if over != null and C.selectable(over) else C._near_world(_world(mouse), C.selectable, 9 * span / MAP) if mouse != Vector2.INF and not drag.has("on") else null
	for u in C.sel: if u != hov: C.trace(map, at, u, C.sel.size() <= 12); map.draw_arc(_at(Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz)), 7, 0, TAU, 16, GOLD, 1.8, true)
	h.g.eye_.reach(map, r, at, MAP / span, C.sel + ([hov] if hov != null and not C.sel.has(hov) else []), mouse if hov == null and not drag.has("on") else Vector2.INF)
	if hov != null: var a := _at(Vector2(hov.pos.x + Map.ox, hov.pos.z + Map.oz)); C.trace(map, at, hov, true); map.draw_arc(a, 9, 0, TAU, 20, Color.WHITE, 2, true); if r.has_point(a): C.tag(map, a + Vector2(0, 70 if a.y < 540 else 0), hov, map.size)
	if mouse != Vector2.INF and not C.sel.is_empty() and not drag.has("on"):
		var A := aimed(mouse); if beat: A[2] = "Patrol here"; A[1] = null
		var q := _at(A[0]); var c := BAD if A[1] != null else GOOD; map.draw_arc(q, 12, 0, TAU, 24, c, 2, true); h.tx(Vector2(clampf(q.x, 120, MAP - 120), q.y - 18 if q.y > 40 else q.y + 34), A[2], 15, c.lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, 300, map)
	h.tx(Vector2(10, MAP - 10), "%s wide · wheel zoom · drag to move" % h.km(span), 12, h.DIM, HORIZONTAL_ALIGNMENT_LEFT, -1, map)
