extends RefCounted
# Fog of war: which ground Blue can see (a texture for the maps and the terrain) and where lost enemies were last seen.
# Who is visible is decided in game.gd (_spot); this only draws it.
const CELL := 1000.0
const KEEP := 90.0 # seconds a lost contact stays on the map
var g; var n := 0; var full := 0.0; var corner := Vector2.ZERO; var buf: PackedByteArray; var blank: PackedByteArray; var img: Image; var tex: ImageTexture; var stamps := {}; var t := 0.0; var contacts := {}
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
func _see(x: float, z: float, r: float) -> void:
	var cx := int((x - corner.x) / CELL); var cz := int((z - corner.y) / CELL)
	for s in _stamp(r):
		var i: int = cx + s[0]; var j: int = cz + s[1]
		if i < 0 or j < 0 or i >= n or j >= n: continue
		var k := (j * n + i) * 2 + 1; if buf[k] > s[2]: buf[k] = s[2]
func update(dt: float) -> void:
	t -= dt
	if t > 0: return
	t = .5; buf = blank.duplicate()
	for e in g.live: if e.team == 0 and sight(e) > 0: _see(e.pos.x + Map.ox, e.pos.z + Map.oz, sight(e))
	var r: Dictionary = g.recon[0]
	if r.t > 0: _see(r.x, r.z, r.r)
	img.set_data(n, n, false, Image.FORMAT_LA8, buf); tex.update(img)
	for e in contacts.keys(): if not e.alive or g.match_t - contacts[e][2] > KEEP: contacts.erase(e)
func alpha(x: float, z: float) -> float: # 0 in sight, 1 unseen
	var i := int((x - corner.x) / CELL); var j := int((z - corner.y) / CELL)
	return 1.0 if buf.is_empty() or i < 0 or j < 0 or i >= n or j >= n else buf[(j * n + i) * 2 + 1] / 255.0
