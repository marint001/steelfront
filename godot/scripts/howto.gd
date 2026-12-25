extends Node
# The "How to play" window: main menu, pause screen, Commander panel and F1 anywhere. The battle stands still while it is open.
# Each page is a list of lines; "# " begins a heading. {K} becomes the key the player chose, <Left click> a mouse button or a button on the screen.
# Every sentence describes what the game does: when a rule or a number changes, change it here too.
const PAGES := {
"First steps": [
"# What you do",
"You are Blue. Red is the computer. Choose in the main menu: <Fight as one unit> or <Command the army>.",
"Capture points: take flags and keep them. Each side starts with 2,000 tickets. The side with fewer flags loses tickets all the time, and lost units cost tickets too. The side with no tickets left loses.",
"Destroy infrastructure: destroy every building of all enemy bases. Missile hunt: find the hidden launchers before 3 of your cities fall.",
"City defence and Sandbox have their own page here.",
"# Take a flag",
"Stand inside the ring at the flag, 42 m around it (for a flag on an island you need a boat or an aircraft). Only soldiers and ground vehicles count, and the side with more of them wins.",
"One unit alone needs about 8 seconds for a grey flag and 17 seconds for a red one. Four or more units need about 2 and 4 seconds.",
"# Find your way",
"{M} opens the big map. <Left click> on it sets a marker, <Right click> removes it. {K} drives or flies there by itself. Press {W} {A} {S} or {D} to take over.",
"{I} changes how the autopilot drives: along the roads, or straight across country.",
"# Good to know",
"{J} changes your unit. You can do it in the middle of a lost fight, it does not count as a death.",
"{T} follows your missile, bomb or shell with the camera. {H} shows a short list of keys. {Esc} pauses, saves and opens the settings. There you can choose your own keys.",
"You see an enemy only while one of your own units sees it."],
"City defence, Sandbox": [
"# City defence",
"You hold every city of your own country and Red comes for them. You win when the time is up, and you lose when no city is left. You can take lost cities back.",
"Nobody of yours goes into the enemy country: ground units stop at the border, aircraft must turn back 5 km behind it. Shells and missiles may cross it.",
"{L} opens the defences window. Build at your bases and up to 1.2 km from your cities. There is no limit, only the price.",
"# Mines and factories",
"They cost supply and then earn it for the rest of the match. A mine has paid for itself after 15 minutes, a factory after 13.",
"Up to 3 mines and 1 factory stand at a base, 2 mines and 1 factory at a city. Red bombs them, so put guns and missiles beside them. A damaged one earns nothing until it is repaired.",
"Red becomes stronger until 60% of the time has passed. Your own limit grows with it, but it shrinks with every city you lose.",
"# Sandbox",
"Nobody wins and everything is free. Choose a side, a country and a unit in the window at the upper right, then <Left click> the ground or the map. {I} opens and closes the window.",
"Red units stay where you put them until you press <Red attacks>. <Remove> takes single units and defences away, <Clear Blue> and <Clear Red> all units of a side.",
"Stop the battle with {Space}, build up both sides, then let it run. A sandbox can be saved like any other match."],
"Soldier, vehicles": [
"# Move and shoot",
"{W} {A} {S} {D} move, the mouse aims. A soldier runs with {Shift} and jumps with {Space}.",
"<Left click>, <Right click> and {E} each fire one weapon. The list at the lower right shows which weapon is on which button.",
"# Hit a tank or a helicopter with a missile",
"Keep the crosshair on the enemy. When the square around it turns red, fire. Weapons that do not lock fly to the crosshair.",
"A red triangle and fast beeps mean: a missile is coming at you. Drive behind a hill or a building.",
"# Sniper and scout",
"Hold <Right click> to look through the scope or the binoculars. The wheel changes the magnification. The scout helps your artillery to shoot straighter.",
"# Ride and carry",
"{G} gets you into a transport or out of it. As the driver, {G} loads soldiers who stand near you, or lets them out.",
"{Q} sends your allies to the place under your crosshair.",
"# Roads and rivers",
"Vehicles drive a quarter faster on roads. A river without a bridge can be crossed, but only very slowly."],
"Aircraft": [
"# Planes",
"The plane flies where you look. {W} and {S} change the engine power, {Shift} is the afterburner. Attack planes and most bombers have none.",
"A hard turn costs speed, and a slow plane turns badly. Ease off or use the afterburner to get speed back. The line below your health shows how many G you pull.",
"Flaps come out when you are slow, the landing gear for takeoff and landing, and the air brake when you hold {S}. You press nothing for them. On the ground {S} is the wheel brake.",
"Every plane is different: the deploy page says what each one is good and bad at.",
"{K} on the ground: the plane rolls to the runway and takes off by itself. {K} in the air: it lands by itself. {W} {A} {S} {D} take over.",
"# Helicopters",
"{Space} climbs, {C} goes down, {W} {A} {S} {D} fly in that direction.",
"# Bombs and missiles",
"The yellow circle on the ground shows where a bomb without guidance would land now. Release it when the circle is on the target.",
"Guided weapons: keep the crosshair on the target until the square is red, then fire.",
"# When a missile comes",
"{F} drops flares and chaff. Turn hard at the same time.",
"# Out of weapons",
"Guns load again by themselves. Missiles and bombs do not: press {K} to land at an airbase or a carrier. After 45 seconds you are repaired and full again, {K} takes off."],
"Ships": [
"# Sail and shoot",
"{W} and {S} change the speed, {A} and {D} turn. <Left click>, <Right click> and {E} fire. Weapons load again by themselves, without a limit.",
"{B} opens the artillery sight: the gun aims at your marker on the map, or at a spotted enemy under the crosshair.",
"# Protection",
"{Q} calls the two nearest free destroyers. They stay beside you and shoot at what attacks you.",
"As commander, select a carrier and press <Escort>. Or select destroyers and <Right click> the ship they should protect, as many as you like.",
"They form a ring around that ship by themselves and keep it while it sails and turns. When one is lost the others close the gap. A carrier slows down until they have caught up.",
"A ship defends itself, you press nothing. Every gun and missile launcher picks its own target, the one that arrives first: missiles, bombs, drones, planes and boats. The line above your weapons shows how many seconds of fire the close-in guns have left.",
"A close-in gun fires 20 to 35 seconds in all, in short bursts, then it loads for a minute. That is when a ship is weak: many drones or missiles at the same time still get through. Cold War ships stop only one or two.",
"SM-2 and SM-6 also hit ships up to 28 km away, with half the damage. SM-6 reaches planes further out and stops some ballistic missiles.",
"Carriers have their own guns and missiles against aircraft and missiles, but destroyers reach further.",
"# Boats",
"Landing craft: {G} at your port or a beach loads units that stand near. {K} sails to your marker. {G} at a beach puts everybody ashore. Tanks can only reach an island this way.",
"River boats sail on the sea and on rivers, also under bridges.",
"Sea drone: steer it into a ship, or <Left click> to set it off. Ships shoot at it, so send several.",
"# Repair",
"A damaged ship is repaired within 4.5 km of your own port."],
"Artillery, strikes": [
"# You are the gun (howitzer, rocket launcher, tank, ship)",
"1. Press {M} and <Left click> the target on the map. This sets a marker.   2. Press {M} again to close the map.   3. Press {B} and fire.",
"The game aims for you. It shows the distance, the flight time and whether the target is in range. You can also aim at a spotted enemy.",
"# You are the commander",
"<Artillery>: press the button, then <Left click> an enemy or a place, on the ground or on the map. All free guns in range fire a salvo.",
"To use only some of them, select them first. Tanks fire only when they are selected.",
"<Air strike>: press the button, then <Left click> the target. The two nearest free aircraft fly there. Or select aircraft first, then those go.",
"<Right click> or {Esc} cancels a strike that you have not placed yet.",
"# Plan a missile attack",
"{F2} opens the plan. Click enemies, buildings or places on the map, and choose with - and + how many missiles each one gets. Then press <Launch>: the missiles start one after the other and arrive together.",
"Ships with cruise missiles, rocket launchers with guided rockets and soldiers with guided missiles take part: the units you selected, or all of them. It also works when you control one ship or one launcher.",
"# Big strikes, for both",
"{Z} orbital strike, {X} satellite: shows all enemies in 25 km for 20 seconds, {V} cruise missiles. Each one needs time before you can use it again.",
"As one unit they go to your crosshair at once. As commander, press the key and then <Left click> the target.",
"{P} as one unit: air support. Two free aircraft of your side attack what is under your crosshair."],
"Commander": [
"# Give orders",
"<Left click> a unit, or drag a box around several. You can do it on the ground and on the map.",
"<Right click> the ground or the map: they go there. <Right click> an enemy: they attack it.",
"To take an island: select units and <Right click> a landing craft to load them. Then select the craft and <Right click> a beach.",
"{H} hold here, {R} decide for yourselves, {B} go to a base and repair, {G} let soldiers out. {Enter} lets you control one unit yourself, {J} gives it back.",
"The buttons with names (Tanks 12, Infantry 20) select all units of that kind, but only inside the area that the small map shows. Zoom that map out with the wheel to get all of them.",
"Artillery and air strikes have their own page here: <Artillery, strikes>.",
"Ctrl and a number key keep the selected units as a group. The number key alone selects them again.",
"# Camera",
"{W} {A} {S} {D} move, {Q} {E} turn, the wheel zooms, the middle mouse button tilts. <Left click> on the map jumps there.",
"{C} follows the selected unit from behind. Middle mouse button turns the view. {C} again, {F}, or {W} {A} {S} {D} stops it.",
"# Roads",
"Units take the roads on long drives. <Off-road> sends the selected ground units straight to the target instead.",
"# When they have no orders",
"<Strict>: they wait for you. <Balanced>: your orders first, then they decide. <Free>: the computer leads the army and you help.",
"# Time",
"{Space} stops the battle. You can still look around and give orders. + and - change the speed."],
"Ammo, repair, supply": [
"# Ammunition",
"Soldiers, vehicles, helicopters and ships load again by themselves, without a limit. {R} loads early. You need no supply trucks.",
"Planes: only the guns load by themselves. For missiles and bombs they land at an airbase or a carrier for 45 seconds.",
"Kamikaze drone trucks must drive back. They load within 260 m of a working building of your own base.",
"# Repair",
"Ground units are repaired within 260 m of a working building of your base, helicopters within 900 m, ships within 4.5 km of your port. A full repair takes 40 seconds.",
"In Commander mode vehicles, helicopters and ships with less than 35% health go back by themselves, but not with <Strict>.",
"# Supply",
"Supply is the money of your side. It pays for new units, and with research on also for research and base defences.",
"It comes by itself. Every flag you hold brings more, but only if its road to one of your bases is open. A broken bridge can cut it off.",
"As one unit in a match without research you do not need supply."],
"Bases, research": [
"# Research (Capture points with a small force)",
"{U} opens the research window. You start with old equipment and choose what comes next. Projects cost supply and take a few minutes.",
"As one unit you also have your own points. You get them for destroyed enemies and for flags you take yourself. Better vehicles cost points.",
"# Base defences",
"{L} opens the defences window. Research a gun or a missile first, then buy it and place it at a base, a flag or a bridge.",
"They shoot at aircraft, missiles, bombs, shells and drones, each at its own target. Many targets at the same time can still get through.",
"# New units (Commander)",
"{I} opens the page to deploy units. Choose a unit, then the flag or base where it starts. Building takes 10 to 90 seconds.",
"Units in the reserve are ready at once. With <Auto-reinforce> lost units are replaced by themselves.",
"# Damaged buildings",
"A badly damaged building stops working. Planes cannot use a runway with too many craters. Repairs start 45 seconds after the last hit.",
"Broken bridges are rebuilt too. That takes about 7 minutes."]}
var g; var h; var box: PanelContainer; var tab := "First steps"; var was := false; var mouse := Input.MOUSE_MODE_VISIBLE
func setup(hud) -> void:
	h = hud; g = hud.g; process_mode = PROCESS_MODE_ALWAYS; box = h._box("How to play"); box.add_theme_stylebox_override("panel", h._sb(Color(.035, .05, .04, .98), 12, 28)); box.get_child(0).custom_minimum_size.x = 1180
func open(page := "") -> void:
	if page != "": tab = page
	if not box.visible: was = get_tree().paused; mouse = Input.mouse_mode
	get_tree().paused = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _show(); box.show(); box.move_to_front()
func close() -> void:
	if box.visible: box.hide(); get_tree().paused = was; Input.mouse_mode = mouse
func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or g.opt.box.visible: return
	var k: int = e.physical_keycode
	if k == KEY_F1:
		if box.visible: close()
		else: open("Commander" if g.state == "cmd" and tab == "First steps" else "")
	elif not box.visible or k == KEY_F11: return
	elif k == KEY_ESCAPE: close()
	elif k in [KEY_LEFT, KEY_RIGHT]: var L := PAGES.keys(); tab = L[posmod(L.find(tab) + (1 if k == KEY_RIGHT else -1), L.size())]; _show()
	get_viewport().set_input_as_handled() # the game gets no keys while the window is open
func rich(s: String) -> String: # keys and buttons in yellow
	var o := ""; var i := 0
	while i < s.length():
		var e := s.find("}" if s[i] == "{" else ">", i) if s[i] in ["{", "<"] else -1
		if e < 0: o += s[i]; i += 1; continue
		var q := s.substr(i, e - i + 1); o += "[color=#f0dc8c]%s[/color]" % (g.opt.t(q).trim_prefix("{").trim_suffix("}") if s[i] == "{" else q.substr(1, q.length() - 2)); i = e + 1
	return o
func _show() -> void:
	var c: VBoxContainer = box.get_child(0)
	while c.get_child_count() > 1: var o := c.get_child(1); c.remove_child(o); o.queue_free()
	c.add_theme_constant_override("separation", 10); var tabs := HBoxContainer.new(); c.add_child(tabs)
	for n in PAGES: var b: Button = h._btn(n, func(): tab = n; _show()); b.toggle_mode = true; b.set_pressed_no_signal(n == tab); b.add_theme_font_size_override("font_size", 16); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tabs.add_child(b)
	var v := VBoxContainer.new(); v.custom_minimum_size.y = 590; v.add_theme_constant_override("separation", 5); c.add_child(v)
	for s in PAGES[tab]:
		if s.begins_with("# "): v.add_child(h._lab(s.substr(2), 20, h.KH)); continue
		var l := RichTextLabel.new(); l.bbcode_enabled = true; l.fit_content = true; l.scroll_active = false; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.custom_minimum_size.x = 1180; l.add_theme_font_size_override("normal_font_size", 17); l.add_theme_color_override("default_color", h.INK); l.text = rich(s); v.add_child(l)
	var f := HBoxContainer.new(); c.add_child(f); f.add_child(h._btn("Close", close, true)); f.add_child(h._lab("The battle stands still while you read. F1 opens and closes this window, the arrow keys turn the page.", 14))
	_center()
func _center() -> void: # the texts know their height one frame later
	for i in 2:
		h.fit(box); await get_tree().process_frame
