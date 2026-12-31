extends RefCounted
# Fog of war: which ground Blue can see (a texture for the maps and the terrain) and where lost enemies were last seen.
# Who is visible is decided in game.gd (_spot); this only draws it.
const CELL := 1000.0
const KEEP := 90.0 # seconds a lost contact stays on the map
var g; var n := 0; var full := 0.0; var corner := Vector2.ZERO; var buf: PackedByteArray; var blank: PackedByteArray; var img: Image; var tex: ImageTexture; var stamps := {}; var t := 0.0; var contacts := {}
const SPREAD := .4 # seconds over which a new picture is worked out: all at once it made every picture of the game that it fell into late
var work: PackedByteArray; var who := []; var at := -1 # the picture being worked out, for whom, and how far it is (-1: none)
func setup(game) -> void:
	g = game; full = Map.full; corner = Map.mid - Vector2.ONE * full / 2; n = ceili(full / CELL); blank.resize(n * n * 2)
	for i in range(1, blank.size(), 2): blank[i] = 255
	img = Image.create_from_data(n, n, false, Image.FORMAT_LA8, blank); tex = ImageTexture.create_from_image(img)
	g.world.tmat.set_shader_parameter("fog_tex", tex); g.world.tmat.set_shader_parameter("fog_full", full); g.world.tmat.set_shader_parameter("fog_mid", Map.mid)
func sight(o: Ent) -> float:
	if o.gnd: return 2000.0
	if o.dom == "drone" or o.d.has("orbit"): return 0.0 if o.jam > 0 else o.d.get("sight", 0.0)
	return {struct = 3000.0, sea = 12000.0, jet = 7000.0, heli = 6000.0}.get(o.dom, 3000.0) # against vehicles
func _stamp(r: float) -> Array: # [dx, dz, alpha]
	if not stamps.has(r):
		var L := []; var k := ceili(r / CELL)
		for j in range(-k, k + 1): for i in range(-k, k + 1): var a := smoothstep(r - 900, r + 700, Vector2(i, j).length() * CELL); if a < 1: L.append([i, j, int(a * 255)])
		stamps[r] = L
	return stamps[r]
func _see(x: float, z: float, r: float, next := false) -> void: # next: in the picture that is not finished yet
	var B := work if next else buf # a packed array is a reference: this writes into it
	var cx := int((x - corner.x) / CELL); var cz := int((z - corner.y) / CELL)
	for s in _stamp(r):
		var i: int = cx + s[0]; var j: int = cz + s[1]
		if i < 0 or j < 0 or i >= n or j >= n: continue
		var k := (j * n + i) * 2 + 1; if B[k] > s[2]: B[k] = s[2]
func update(dt: float) -> void:
	var whole := t <= 0; t -= dt # somebody set t to 0 (new match, saved game, satellite): at once
	if t <= 0:
		t = .5; work = blank.duplicate(); who = g.live; at = 0
		_hide(); for e in contacts.keys(): if not e.alive or g.match_t - contacts[e][2] > KEEP: contacts.erase(e)
	elif at < 0: return
	if at < who.size():
		for i in who.size() if whole else ceili(who.size() * dt / SPREAD):
			if at >= who.size(): break
			var e: Ent = who[at]; at += 1; if e.alive and e.team == 0: var s := sight(e); if s > 0: _see(e.pos.x + Map.ox, e.pos.z + Map.oz, s, true)
		if not whole and dt < SPREAD: return # the finished picture goes to the graphics card in a step of its own
	var r: Dictionary = g.recon[0]
	if r.t > 0: _see(r.x, r.z, r.r, true)
	buf = work; at = -1; who = []; img.set_data(n, n, false, Image.FORMAT_LA8, buf); tex.update(img)

# ---------------- defences of a base ----------------
# They cannot move: once a side has seen one, all of its units know it for the rest of the match. spotted[side][e] is INF then, so every question
# "is it spotted?" has the right answer. Undiscovered ones are never shown (`known`). The buildings of a base and all bridges are always known.
const FLASH := 15000.0 # a defence that fires at a target this close gives itself away
func known(e: Ent, t := 0) -> bool: return e.team == t or g.demo or not (e.unit or e.aux) or e.type == "bridge" or g.spotted[t].get(e, 0.0) >= g.match_t # to side t
func find(e: Ent) -> void: # for the side that does not own it
	var t := 1 - e.team; if g.spotted[t].get(e, 0.0) == INF: return
	g.spotted[t][e] = INF
	if t == 0 and not g.demo and g.state != "menu": g.hud.feed("Found: %s, %s" % [e.d.n, e.site.get("n", "")], 0, "", 0, ""); g.evt.note("land", "Found an enemy defence: %s, %s" % [e.d.n, e.site.get("n", "")], g.evt.at(e.pos))
# The buildings of a base are on every map, but weapons that shoot over the hills fire at them by themselves only while somebody of the side sees them: `inview`.
const VIEW := 8.0 # seconds a building counts as seen after the last look; everybody has his turn every one or two seconds
var inview := [{}, {}] # by side: {building of the other side: match time}
func target(tm: int, e: Ent) -> bool: return (g.spotted[tm] if e.unit or e.aux else inview[tm]).get(e, 0.0) >= g.match_t # may a unit of this side choose it without an order?
func look(e: Ent) -> void: # called now and then for every building: does the other side see it?
	var t := 1 - e.team; if not e.alive or e.aux and g.spotted[t].get(e, 0.0) == INF or not _in_sight(e, t): return
	if e.aux: find(e)
	else: inview[t][e] = g.match_t + VIEW
func _hears(o: Ent, e: Ent) -> bool: # a plane that carries anti-radar missiles finds a radar that is switched on as far as those reach, unless a hill is in between
	if o.dom != "jet" or o.gnd or not g.ld.emits(e): return false
	for w in o.w: if w.arm and o.pos.distance_squared_to(e.pos) < w.rng * w.rng: return g.emc.clear_way(o.center(), e.center() + Vector3(0, 6, 0))
	return false
func _in_sight(e: Ent, t: int) -> bool:
	var rc: Dictionary = g.recon[t]; if rc.t > 0 and Vector2(e.pos.x + Map.ox - rc.x, e.pos.z + Map.oz - rc.z).length() < rc.r: return true
	for o in g.nat.lookers(g.live, t, e) if g.nat != null else g.live:
		if o.team != t or not o.alive: continue
		var r: float = 2000.0 if o.dom == "struct" else sight(o)
		if o.type == "wtow": r = 0.0 if o.out else g.eye_.TOWER.armor
		elif o.d.has("eyes"): r *= o.d.eyes
		if e.r < 4: r *= .6 # a post behind sandbags is harder to find than a radar
		if not e.aux and r > 0: r += e.r * .6 # an airbase is large
		if r <= 0 or o.pos.distance_squared_to(e.pos) > r * r:
			if not e.aux or not _hears(o, e): continue
			return true
		if o.type == "wtow": if not Map.los(o.pos + Vector3(0, g.eye_.TALL, 0), e.center() + Vector3(0, 1.5, 0)): continue
		if o.type != "wtow" and g.needs_los(o, e) and not (o.dom == "drone" and o.pos.y > Map.ghw(o.pos) + 60) and not g.eye(o, e): continue
		return true
	return false
func pack() -> Array: # by place, because defences that were built are saved apart from the others
	var L := []
	for t in 2: for e in g.spotted[t]: if e.alive and e.aux and g.spotted[t][e] == INF: L.append([t, e.type, roundi(e.pos.x + Map.ox), roundi(e.pos.z + Map.oz)])
	return L
func unpack(L: Array) -> void:
	for q in L: for S in g.fort.places(1 - q[0]): for e in S.structs: if e.aux and e.type == q[1] and absf(e.pos.x + Map.ox - q[2]) < 2 and absf(e.pos.z + Map.oz - q[3]) < 2: g.spotted[q[0]][e] = INF
func _hide() -> void: # the commander's camera must not find what nobody has seen
	for S in g.fort.places(1): for e in S.structs: if e.aux and e.alive: e.node.visible = g.state != "cmd" or g.shot != null or known(e)

func alpha(x: float, z: float) -> float: # 0 in sight, 1 unseen
	var i := int((x - corner.x) / CELL); var j := int((z - corner.y) / CELL)
	return 1.0 if buf.is_empty() or i < 0 or j < 0 or i >= n or j >= n else buf[(j * n + i) * 2 + 1] / 255.0
