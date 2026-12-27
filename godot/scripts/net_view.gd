extends RefCounted
# The window "Two players" in the main menu: one PC hosts, the other one joins (rules in net.gd). It stands next to the menu, because the host's match uses the settings there.
var h; var g; var box: PanelContainer; var pick: VBoxContainer; var list: VBoxContainer; var ip: LineEdit; var line: Label; var where: Label; var go: Button; var back: Button; var shown := "-"
func setup(hud) -> void:
	h = hud; g = h.g; box = h._box("Two players"); var v: VBoxContainer = box.get_child(0); v.custom_minimum_size.x = 560; v.add_theme_constant_override("separation", 10)
	_text(v, "You command one side, the other player the other side, each on a PC of the same home network. Capture points only for now. The match cannot be saved yet.")
	pick = VBoxContainer.new(); pick.add_theme_constant_override("separation", 10); v.add_child(pick)
	_text(pick, "Host: this PC calculates the battle, so take the faster one. The settings of the menu on the left are used, seen from your side."); pick.add_child(h._btn("Host a match", func(): g.net.open(); shown = "-", true))
	_text(pick, "Join: matches in your home network appear here. If none does, type the address that the other PC shows."); list = VBoxContainer.new(); pick.add_child(list)
	var r := HBoxContainer.new(); pick.add_child(r); ip = LineEdit.new(); ip.placeholder_text = "192.168.1.20"; ip.max_length = 45; ip.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(ip); ip.text_submitted.connect(func(s): _join(s)); r.add_child(h._btn("Join", func(): _join(ip.text)))
	line = h._lab("", 18, h.INK); line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; line.custom_minimum_size.x = 560; v.add_child(line); where = _text(v, "")
	var b := HBoxContainer.new(); v.add_child(b); go = h._btn("Start the match", func(): g.net.start(), true); b.add_child(go); back = h._btn("Close", _back); b.add_child(back)
func _text(v: Control, s: String) -> Label: var l: Label = h._lab(s, 15); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 560; v.add_child(l); return l
func _join(s: String) -> void: ip.release_focus(); g.net.join(s); shown = "-"
func open() -> void: g.net.tell(""); shown = "-"; box.show(); box.move_to_front(); tick(0)
func close() -> void: box.hide(); g.net.close() # a match with the computer
func _back() -> void: # one step back: stop hosting or joining, then close the window
	if g.net.con != null: g.net.close(); g.net.tell(""); shown = "-"
	else: close()
func tick(_dt: float) -> void:
	if not box.visible: return
	var N = g.net; if g.state != "menu": box.hide(); return
	if N.con == null: N.look()
	line.text = N.say; line.add_theme_color_override("font_color", N.say_c)
	var s := "%s%s%s%s" % [N.con != null, N.guest, N.joined, ",".join(N.found.keys())]; if s == shown: return
	shown = s; pick.visible = N.con == null; go.visible = N.con != null and not N.guest; go.disabled = not N.joined; back.text = "Close" if N.con == null else "Stop hosting" if not N.guest else "Leave"
	var A: Array = N.mine(); where.text = "Address of this PC: %s%s\nWindows may ask whether the game may use the network: allow it for private networks." % [A[0] if not A.is_empty() else "none, it is in no network", "" if A.size() < 2 else " (if that does not work: %s)" % ", ".join(A.slice(1))] if N.con != null and not N.guest else ""; where.visible = where.text != ""
	for c in list.get_children(): list.remove_child(c); c.queue_free()
	for a in N.found: list.add_child(h._btn("Join the match at %s" % a, _join.bind(a), true))
	if N.found.is_empty(): list.add_child(h._lab("Searching ...", 15))
	h.fit.call_deferred(box); _aside.call_deferred()
func _aside() -> void: box.position.x = maxf(box.position.x, h.menu.size.x + 20) # the menu stays free
