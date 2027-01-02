extends Node
# Map data: heights, land cover, borders, roads. World metres, +x east, +z south, origin = map centre.
# Simulation positions are "local": world = local + (ox, oz). The origin follows the player so 32-bit vectors stay precise.
var meta: Dictionary
var hx := 0.0
var hz := 0.0                # metres to the northern edge
var hs := 0.0                # and to the southern one: the sea goes further south than the land goes north
var full := 0.0              # side of a square that holds the whole map
var mid := Vector2.ZERO      # its centre
var gw := 0
var ghh := 0
var hb: PackedByteArray      # uint16 quarter metres + 32768
var cov: PackedByteArray     # forest, town per 200 m
var code: PackedByteArray
var nb: PackedByteArray      # 256x256 value noise, shared with the terrain shader
var ox := 0.0:
	set(v): ox = v; if nat != null: nat.set_origin(ox, oz)
var oz := 0.0:
	set(v): oz = v; if nat != null: nat.set_origin(ox, oz)
var rn: Array
var re: Array = []           # {a,b,cls,len,p:PackedFloat64Array,cum,x0,x1,z0,z1}
var radj: Array = []
var rhash := {}
var rcache := {}
const RC := 500.0
# rivers: [{n = name, p = [x, z, half width of the water sheet, water level, ...] downstream}]. The channel itself is part of the heights
var riv: Array = []
var vhash := {}              # 500 m cell -> [river, segment, ...]
var vmask: PackedByteArray   # per 500 m cell: 1 = a river, 2 = a bridge. Most cells have neither, and gh() is asked thousands of times a second
var br: Array = []           # bridges, see bridges.gd: {e = road, s0, s1, a, b = ends in world metres, r = river, w = half width, ya, yb = height of the deck at the ends, up = stands}
var bhash := {}
const NONE := -1e9
# level ground under bases and flags: [x, z, half width, half depth, height, soft edge]. zmask marks the 1 km cells that have any
var zmask: PackedByteArray
var zw := 0
var zcell := {}
const ROADW := [11.0, 8.5, 7.0]
const ROADCOST := [1.0, 1.08, 1.2]
const GAP := 4000.0 # drivers rather go this many metres further than cross a river where the bridge is down

# The same in C++ (native/src/sf_map.cpp, docs/CPP.md). `cpp` says which way is used; the object is made once, stays and hears of every change, because other threads may be in the middle of a tile when the setting changes
var nat = null
var cpp := false
func _native(on: bool) -> void:
	if on and nat == null:
		var n = ClassDB.instantiate("SFMap"); n.set_ground(hb, cov, code, nb, PackedInt64Array([gw, ghh, int(meta.cw), int(meta.ch), int(meta.lw), int(meta.lh)]), hx, hz)
		n.set_zones(zw, zmask.size(), zcell); n.set_rivers(riv, vhash, _vw); n.set_origin(ox, oz); nat = n; _tell()
		var P := [PackedFloat64Array(), PackedFloat64Array()]; for i in 2: for k in [17, 13][i]: P[i].append(pow(k / [16.0, 12.0][i], 1.6)) # not worked out in C++, another library may round differently
		n.set_pows(P[0], P[1])
	cpp = on
func _tell() -> void: if nat != null: nat.set_bridges(br, bhash, vmask); nat.set_roads(rn, re, radj, rhash) # bridges and roads are new
func stands(B: Dictionary) -> void: if nat != null: nat.set_up(B.id, B.up) # call it when a bridge fell or was rebuilt

func _bytes(n: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://data/" + n)
func _json(n: String):
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/" + n))

func _ready() -> void:
	meta = _json("meta.json")
	hx = meta.hx; hz = meta.hz; gw = int(meta.w); ghh = int(meta.h); hs = (ghh - 1) * float(meta.cell) - hz; full = maxf(2 * hx, hz + hs); mid = Vector2(0, (hs - hz) / 2)
	hb = _bytes("height.bin").decompress(gw * ghh * 2, FileAccess.COMPRESSION_DEFLATE)
	cov = _bytes("cover.bin").decompress(int(meta.cw) * int(meta.ch) * 2, FileAccess.COMPRESSION_DEFLATE)
	code = _bytes("code.bin").decompress(int(meta.lw) * int(meta.lh), FileAccess.COMPRESSION_DEFLATE)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	nb.resize(65536)
	for i in 65536: nb[i] = rng.randi() & 255
	for k in meta.W: # every weapon field exists, so w.xxx is always safe
		var w: Dictionary = meta.W[k]
		for f in ["splash", "g", "rel", "turn", "loft", "loftMax", "lockT", "spd", "rof", "spread", "dmg", "scatter", "prep", "gl", "burn", "spin"]:
			if not w.has(f): w[f] = 0.0
		for f in ["lock", "guide", "snd", "drone", "grp", "tech", "look"]:
			if not w.has(f): w[f] = ""
		w["near"] = float(w.get("near", 0)); for f in ["mort", "indirect", "strat", "vls", "ballistic", "airOnly", "base", "anti", "arm", "surf", "tvc", "glide", "ir", "rad", "smart", "crz", "gr", "act", "amm", "one", "above"]: w[f] = bool(w.get(f, false))
		if not w.has("wave"): w["wave"] = []
		w["stl"] = float(w.get("stl", 1.0)) # how far away radars find it, 1 = normal
		if not w.has("rng"): w.rng = 1000.0
		if not w.has("mag"): w.mag = 1
		w.key = k
	zw = ceili(2 * hx / 1000.0) + 1; zmask.resize(zw * (ceili((hz + hs) / 1000.0) + 1))
	for Z in meta.ZONES:
		for i in range(floori((Z[0] + hx - Z[2] - Z[5]) * .001), floori((Z[0] + hx + Z[2] + Z[5]) * .001) + 1):
			for j in range(floori((Z[1] + hz - Z[3] - Z[5]) * .001), floori((Z[1] + hz + Z[3] + Z[5]) * .001) + 1):
				var c := j * zw + i; zmask[c] = 255
				var q: PackedFloat64Array = zcell.get(c, PackedFloat64Array()); q.append_array(PackedFloat64Array(Z)); zcell[c] = q
	_load_rivers(); _load_roads(); Native.join(_native)

func raw(x: float, z: float) -> float:
	if cpp: return nat.raw(x, z)
	var fx := clampf((x + hx) * .01, 0.0, gw - 1.001)
	var fz := clampf((z + hz) * .01, 0.0, ghh - 1.001)
	var ix := int(fx); var iz := int(fz)
	var tx := fx - ix; var tz := fz - iz
	var i := (iz * gw + ix) * 2
	var a := hb.decode_u16(i); var b := hb.decode_u16(i + 2)
	var c := hb.decode_u16(i + gw * 2); var d := hb.decode_u16(i + gw * 2 + 2)
	return (a + (b - a) * tx + (c - a) * tz + (a - b - c + d) * tx * tz - 32768.0) * .25
func noise(x: float, z: float) -> float:
	if cpp: return nat.noise(x, z)
	var ix := floori(x); var iz := floori(z)
	var u := x - ix; var v := z - iz
	u = u * u * (3.0 - 2.0 * u); v = v * v * (3.0 - 2.0 * v)
	var r0 := (iz & 255) << 8; var r1 := ((iz + 1) & 255) << 8
	var a := nb[r0 | (ix & 255)]; var b := nb[r0 | ((ix + 1) & 255)]
	var c := nb[r1 | (ix & 255)]; var d := nb[r1 | ((ix + 1) & 255)]
	return (a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v) / 255.0
# world height; the terrain shader computes exactly the same
func height(x: float, z: float) -> float:
	if cpp: return nat.height(x, z)
	var c := int((z + hz) * .001) * zw + int((x + hx) * .001)
	if c < 0 or c >= zmask.size() or zmask[c] == 0: return _ground(x, z)
	var q: PackedFloat64Array = zcell[c]; var part := false # some level area only partly covers this point
	for i in range(q.size() - 6, -1, -6): # the last one counts most; fully on it, nothing else matters
		var f := q[i + 5]; var dx := absf(x - q[i]) - q[i + 2]
		if dx >= f: continue
		var dz := absf(z - q[i + 1]) - q[i + 3]
		if dz >= f: continue
		if dx > 0 or dz > 0 or part: part = true
		else: return q[i + 4]
	var h := _ground(x, z)
	if part:
		for i in range(0, q.size(), 6): h = lerpf(h, q[i + 4], 1.0 - smoothstep(0.0, q[i + 5], Vector2(maxf(absf(x - q[i]) - q[i + 2], 0), maxf(absf(z - q[i + 1]) - q[i + 3], 0)).length()))
	return h
func _ground(x: float, z: float) -> float: # without the level areas
	var h := raw(x, z)
	if h < 1.2: return h
	return h + (noise(x * .0061, z * .0061) * .62 + noise(x * .0137, z * .0137) * .38 - .5) * smoothstep(1.2, 7.0, h) * (3.4 + minf(h * .006, 5.0))
func gh(p: Vector3) -> float: return nat.gh(p) if cpp else height(p.x + ox, p.z + oz)
func ghw(p: Vector3) -> float: # ground or water
	if cpp: return nat.ghw(p)
	var x := p.x + ox; var z := p.z + oz; return maxf(maxf(height(x, z), 0.0), river(x, z))

# ---------------- rivers and bridges ----------------
func _mark(h: Dictionary, a: Vector2, b: Vector2, m: float, v: Array, bit: int) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 200.0)); var seen := {}
	for s in n + 1:
		var q := a.lerp(b, float(s) / n)
		for cx in range(floori((q.x - m) / RC), floori((q.x + m) / RC) + 1): for cz in range(floori((q.y - m) / RC), floori((q.y + m) / RC) + 1): seen[Vector2i(cx, cz)] = 1
	for c in seen:
		if not h.has(c): h[c] = PackedInt32Array()
		h[c].append_array(PackedInt32Array(v)); var i := _vc(c.x * RC + 1, c.y * RC + 1); if i >= 0: vmask[i] |= bit
func _vc(x: float, z: float) -> int:
	var gx := int(floorf(x / RC)) + _vw / 2; var gz := int(floorf(z / RC)) + _vw / 2; return gz * _vw + gx if gx >= 0 and gz >= 0 and gx < _vw and gz < _vw else -1
var _vw := 0
func _load_rivers() -> void:
	_vw = (ceili(maxf(hx, maxf(hz, hs)) / RC) + 2) * 2; vmask.resize(_vw * _vw); var D = _json("rivers.json"); base_br = D.br
	for r in D.riv:
		var p := PackedFloat64Array(r.p); var k := riv.size(); riv.append({n = r.n, p = p})
		for i in p.size() / 4 - 1: _mark(vhash, Vector2(p[i * 4], p[i * 4 + 1]), Vector2(p[i * 4 + 4], p[i * 4 + 5]), maxf(p[i * 4 + 2], p[i * 4 + 6]), [k, i], 1)
func river(x: float, z: float) -> float: # height of the river water here, NONE where there is no river. The water sheet reaches into the banks: compare with height()
	if cpp: return nat.river(x, z)
	var i := _vc(x, z)
	if i < 0 or vmask[i] & 1 == 0: return NONE
	var l: PackedInt32Array = vhash[Vector2i(floori(x / RC), floori(z / RC))]; var y := NONE; var bd := 1e18
	for q in range(0, l.size(), 2):
		var p: PackedFloat64Array = riv[l[q]].p; var o := l[q + 1] * 4; var ax := p[o]; var az := p[o + 1]; var dx := p[o + 4] - ax; var dz := p[o + 5] - az
		var t := clampf(((x - ax) * dx + (z - az) * dz) / maxf(1.0, dx * dx + dz * dz), 0.0, 1.0); var ex := ax + dx * t - x; var ez := az + dz * t - z; var d := ex * ex + ez * ez; var w := lerpf(p[o + 2], p[o + 6], t)
		if d < w * w and d < bd: bd = d; y = lerpf(p[o + 3], p[o + 7], t)
	return y
func wet(p: Vector3) -> bool: # in a river, not in the sea
	if cpp: return nat.wet(p)
	var x := p.x + ox; var z := p.z + oz; return river(x, z) > height(x, z)
func deck_y(B: Dictionary, s: float) -> float: var t: float = s / B.L; return lerpf(B.ya, B.yb, t) + .25 * clampf(minf(s, B.L - s) / 6.0, 0, 1) + 4.0 * minf(3.0, B.L * .012) * t * (1 - t) # rises from the road without a step
func bridge(x: float, z: float, m := 0.0) -> Dictionary: # the standing bridge above or below this place
	if cpp: var n: int = nat.bridge(x, z, m); return br[n] if n >= 0 else {}
	var i := _vc(x, z)
	if i < 0 or vmask[i] & 2 == 0: return {}
	for k in bhash[Vector2i(floori(x / RC), floori(z / RC))]:
		var B: Dictionary = br[k]; if not B.up: continue
		var q: Vector2 = Vector2(x, z) - B.a; var s: float = q.dot(B.d); if s >= -m and s <= B.L + m and absf(q.cross(B.d)) <= B.w + m: return B
	return {}
func deck(p: Vector3) -> float: # height of the bridge a unit at p stands on, NONE when it stands on the ground or drives below the bridge
	if cpp: return nat.deck(p)
	var x := p.x + ox; var z := p.z + oz; var i := _vc(x, z); var top := NONE
	if i < 0 or vmask[i] & 2 == 0: return NONE
	for k in bhash[Vector2i(floori(x / RC), floori(z / RC))]: # where two bridges lie side by side, the higher deck carries it
		var B: Dictionary = br[k]; if not B.up: continue
		var q: Vector2 = Vector2(x, z) - B.a; var s: float = q.dot(B.d); if s < 0 or s > B.L or absf(q.cross(B.d)) > B.w: continue
		var y := deck_y(B, s); if y - p.y < 1.6: top = maxf(top, y)
	return top
func stand(p: Vector3, draught := 1.0) -> float: # where the wheels or feet of a unit at p are: on a bridge, on the ground, or floating across a river
	if cpp: return nat.stand(p, draught)
	var y := gh(p); var x := p.x + ox; var z := p.z + oz; var i := _vc(x, z)
	if i < 0 or vmask[i] == 0: return y
	return maxf(maxf(y, deck(p)), river(x, z) - draught)
func open(p: Vector3) -> bool: return nat.open(p) if cpp else gh(p) > .6 or river(p.x + ox, p.z + oz) > NONE # vehicles can go here: land, or a river they cross slowly
func cover(x: float, z: float, ch: int) -> float:
	if cpp: return nat.cover(x, z, ch)
	var cw := int(meta.cw)
	var ix := clampi(int((x + hx) / 200.0 + .5), 0, cw - 1); var iz := clampi(int((z + hz) / 200.0 + .5), 0, int(meta.ch) - 1)
	return cov[(iz * cw + ix) * 2 + ch] / 255.0
func cell(x: float, z: float) -> int:
	if cpp: return nat.cell(x, z)
	var gx := floori((x + hx) / 500.0); var gz := floori((z + hz) / 500.0)
	if gx < 0 or gz < 0 or gx >= meta.lw or gz >= meta.lh: return 0
	return code[gz * int(meta.lw) + gx]
func hold(c: Vector2, w: float, h: float) -> Vector2: # centre of a map view of w x h metres that does not slide off the land and sea
	var m := Vector2(maxf(0, hx - w / 2), maxf(0, (hz + hs - h) / 2)); return c.clamp(mid - m, mid + m)
func in_bounds(p: Vector3) -> bool: return nat.in_bounds(p) if cpp else cell(p.x + ox, p.z + oz) & 16 != 0
func local(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x - ox, y, z - oz)
func los(a: Vector3, b: Vector3) -> bool:
	if cpp: return nat.los(a, b)
	var d := Vector2(b.x - a.x, b.z - a.z).length()
	if d < 60.0: return true
	var n := mini(48, ceili(d / 60.0))
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		if raw(p.x + ox, p.z + oz) + 1.5 > p.y: return false
	return true

# ---------------- roads ----------------
var base_r: Dictionary; var base_br: Array # as in the files
var fixes: Array = []        # the player's own corrections, see roads.gd
func _load_roads() -> void:
	base_r = _json("roads.json"); var have := {}; for id in base_r.get("fixes", []): have[id] = 1
	var own: Array = [] if "--test" in " ".join(OS.get_cmdline_user_args()) else load("res://scripts/roads.gd").read() # tests always run on the same roads
	lay_roads(own.filter(func(f): return not have.has(f.id)))
func lay_roads(own: Array) -> Array: # all roads and bridges, with these corrections. Returns the corrections that do not fit
	for c in bhash: var i := _vc(c.x * RC + 1, c.y * RC + 1); if i >= 0: vmask[i] &= ~2
	fixes = own; rn = base_r.nodes.duplicate(); re = []; radj = []; rhash = {}; rcache = {}; br = []; bhash = {}; var L := []; var Q: Array = base_br.duplicate(); var bad := []
	for E in base_r.edges:
		var a := int(E[0]); var b := int(E[1]); var p := PackedFloat64Array([rn[a][0], rn[a][1]]); var x: float = p[0]; var z: float = p[1]; var ds: Array = E[4]
		for i in range(0, ds.size(), 2): x += ds[i]; z += ds[i + 1]; p.append(x); p.append(z)
		p.append(rn[b][0]); p.append(rn[b][1]); L.append([a, b, int(E[2]), p])
	if not own.is_empty(): bad = load("res://scripts/roads.gd").apply(rn, L, Q, own)
	for i in rn.size(): radj.append(PackedInt32Array())
	for E in L:
		var a: int = E[0]; var b: int = E[1]; var p: PackedFloat64Array = E[3]
		var m := p.size() / 2; var cum := PackedFloat64Array(); cum.resize(m); var k := re.size()
		for i in range(1, m):
			var ax := p[i * 2 - 2]; var az := p[i * 2 - 1]; var bx := p[i * 2]; var bz := p[i * 2 + 1]
			var D := Vector2(bx - ax, bz - az).length(); cum[i] = cum[i - 1] + D
			var n := ceili(D / 200.0); var seen := {}
			for s in n + 1:
				var sx := ax + (bx - ax) * s / maxi(n, 1); var sz := az + (bz - az) * s / maxi(n, 1)
				for cx in range(floori((sx - 125) / RC), floori((sx + 125) / RC) + 1):
					for cz in range(floori((sz - 125) / RC), floori((sz + 125) / RC) + 1): seen[Vector2i(cx, cz)] = 1
			for c in seen:
				if not rhash.has(c): rhash[c] = PackedInt32Array()
				rhash[c].append(k); rhash[c].append(i - 1)
		re.append({a = a, b = b, cls = E[2], len = cum[m - 1], p = p, cum = cum, own = E.size() > 4 and E[4]}); radj[a].append(k); radj[b].append(k)
	for q in Q:
		var E: Dictionary = re[int(q.e)]; var i := int(q.i); var a := Vector2(q.a[0], q.a[1]); var b := Vector2(q.b[0], q.b[1])
		var B := {e = int(q.e), s0 = E.cum[i], s1 = E.cum[i + 1], a = a, b = b, d = (b - a).normalized(), L = a.distance_to(b), r = int(q.r), w = ROADW[E.cls] * .5 + 1.0, ya = height(a.x, a.y), yb = height(b.x, b.y), up = true, id = br.size()}
		if not E.has("br"): E.br = {} # stretch of road: bridge
		E.br[i] = br.size(); _mark(bhash, a, b, 30, [br.size()], 2); br.append(B)
	_tell(); return bad
func _seg(k: int, i: int, x: float, z: float) -> Array: # [dist, px, pz, along]
	var E: Dictionary = re[k]; var p: PackedFloat64Array = E.p; var o := i * 2
	var ax := p[o]; var az := p[o + 1]; var dx := p[o + 2] - ax; var dz := p[o + 3] - az; var L := dx * dx + dz * dz
	var t := clampf(((x - ax) * dx + (z - az) * dz) / L, 0, 1) if L > 0 else 0.0
	var px := ax + dx * t; var pz := az + dz * t
	return [sqrt((px - x) * (px - x) + (pz - z) * (pz - z)), px, pz, E.cum[i] + sqrt(L) * t]
func nearest_road(x: float, z: float, max_r: float) -> Dictionary:
	if cpp: var q: PackedFloat64Array = nat.nearest_road(x, z, max_r); return {} if q.is_empty() else {e = int(q[0]), i = int(q[1]), d = q[2], x = q[3], z = q[4], s = q[5]}
	var g := Vector2i(floori(x / RC), floori(z / RC)); var best := {}; var bd := max_r
	for r in ceili(max_r / RC) + 1:
		if not best.is_empty() and bd < (r - 1) * RC: break
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var l = rhash.get(g + Vector2i(i, j))
				if l == null: continue
				for q in range(0, l.size(), 2):
					var s := _seg(l[q], l[q + 1], x, z)
					if s[0] < bd: bd = s[0]; best = {e = l[q], i = l[q + 1], d = s[0], x = s[1], z = s[2], s = s[3]}
	return best
func on_road(x: float, z: float, m: float) -> bool:
	if cpp: return nat.on_road(x, z, m)
	var l = rhash.get(Vector2i(floori(x / RC), floori(z / RC)))
	if l == null: return false
	for q in range(0, l.size(), 2):
		if _seg(l[q], l[q + 1], x, z)[0] < ROADW[re[l[q]].cls] * .5 + m: return true
	return false
func _search(A: Dictionary, B: Dictionary, ban := 0) -> Array: # ban: a country (cell & 7) to keep out of where there is any other way
	var key := Vector4i(A.e, int(A.s / 300), int(B.e) * 8 + ban, int(B.s / 300)) # also where on the road: from the other end of a long one another way may be shorter
	if rcache.has(key): return rcache[key]
	if rcache.size() > 4000: rcache.clear()
	if cpp:
		var q: PackedInt32Array = nat.search(A.e, A.s, B.e, B.s, B.x, B.z, ban); var w: Array = []; for i in range(0, q.size(), 2): w.append([q[i], q[i + 1]])
		rcache[key] = w; return w
	var g := {}; var prev := {}; var pe := {}; var done := {}; var heap: Array = []
	var ea: Dictionary = re[A.e]; var eb: Dictionary = re[B.e]
	var push := func(n: int, f: float) -> void:
		var i := heap.size(); heap.append([f, n])
		while i > 0:
			var p := (i - 1) >> 1
			if heap[p][0] <= heap[i][0]: break
			var t = heap[p]; heap[p] = heap[i]; heap[i] = t; i = p
	var hf := func(n: int) -> float: return Vector2(rn[n][0] - B.x, rn[n][1] - B.z).length()
	g[ea.a] = A.s; push.call(ea.a, A.s + hf.call(ea.a))
	if ea.len - A.s < g.get(ea.b, 1e18): g[ea.b] = ea.len - A.s; push.call(ea.b, g[ea.b] + hf.call(ea.b))
	var goal := -1; var gc := 1e18
	while not heap.is_empty():
		var top: Array = heap[0]; var last = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last; var i := 0
			while true:
				var c := 2 * i + 1
				if c >= heap.size(): break
				if c + 1 < heap.size() and heap[c + 1][0] < heap[c][0]: c += 1
				if heap[i][0] <= heap[c][0]: break
				var t = heap[c]; heap[c] = heap[i]; heap[i] = t; i = c
		var n: int = top[1]
		if top[0] >= gc: break
		if done.has(n): continue
		done[n] = 1
		if n == eb.a and g[n] + B.s < gc: gc = g[n] + B.s; goal = n
		if n == eb.b and g[n] + eb.len - B.s < gc: gc = g[n] + eb.len - B.s; goal = n
		for k in radj[n]:
			var E: Dictionary = re[k]; var m: int = E.b if E.a == n else E.a; var c: float = g[n] + E.len * ROADCOST[E.cls] + E.get("gap", 0) * GAP + (E.len * 12 if ban > 0 and _in(E, ban) else 0.0)
			if c < g.get(m, 1e18): g[m] = c; prev[m] = n; pe[m] = k; push.call(m, c + hf.call(m))
	var out: Array = []
	if goal >= 0:
		var n := goal
		while true:
			out.append([n, pe.get(n, -1)])
			if not prev.has(n): break
			n = prev[n]
		out.reverse()
	rcache[key] = out
	return out
func _in(E: Dictionary, land: int) -> bool: # does this road touch the country?
	if not E.has("land"): var s := 0; for i in range(0, E.p.size(), 2): s |= 1 << (cell(E.p[i], E.p[i + 1]) & 7); E.land = s
	return E.land & 1 << land != 0
func _slice(E: Dictionary, s0: float, s1: float, out: PackedFloat64Array) -> void:
	var m: int = E.cum.size()
	if s1 >= s0:
		for i in m:
			if E.cum[i] > s0 + 1 and E.cum[i] < s1 - 1: out.append(E.p[i * 2]); out.append(E.p[i * 2 + 1])
	else:
		for i in range(m - 1, -1, -1):
			if E.cum[i] < s0 - 1 and E.cum[i] > s1 + 1: out.append(E.p[i * 2]); out.append(E.p[i * 2 + 1])
# world waypoints [x,z,...] along the roads, empty when driving straight is better
func route(x0: float, z0: float, x1: float, z1: float, ban := 0) -> PackedFloat64Array:
	var none := PackedFloat64Array(); var D := Vector2(x1 - x0, z1 - z0).length()
	if D < 900: return none
	var lim := minf(12000, D * .6); var A := nearest_road(x0, z0, lim)
	if A.is_empty(): return none
	var B := nearest_road(x1, z1, lim)
	if B.is_empty() or A.d + B.d > D * .8: return none
	if cpp: # the same as below
		var W := PackedInt32Array(); if A.e != B.e: for q in _search(A, B, ban): W.append(q[0]); W.append(q[1])
		if A.e != B.e and W.is_empty(): return none
		var R: PackedFloat64Array = nat.along(PackedFloat64Array([A.e, A.i, A.d, A.x, A.z, A.s]), PackedFloat64Array([B.e, B.i, B.d, B.x, B.z, B.s]), W); var l := R[-1]; R.resize(R.size() - 1); return none if l > D * 4 + 5000 else R
	var out := PackedFloat64Array([A.x, A.z]); var ea: Dictionary = re[A.e]; var eb: Dictionary = re[B.e]
	if A.e == B.e: _slice(ea, A.s, B.s, out)
	else:
		var P := _search(A, B, ban)
		if P.is_empty(): return none
		_slice(ea, A.s, 0.0 if P[0][0] == ea.a else ea.len, out); out.append(rn[P[0][0]][0]); out.append(rn[P[0][0]][1])
		for i in range(1, P.size()):
			var E: Dictionary = re[P[i][1]]; var fw: bool = E.a == P[i - 1][0]
			_slice(E, 0.0 if fw else E.len, E.len if fw else 0.0, out); out.append(rn[P[i][0]][0]); out.append(rn[P[i][0]][1])
		_slice(eb, 0.0 if P[-1][0] == eb.a else eb.len, B.s, out)
	out.append(B.x); out.append(B.z)
	var L: float = A.d + B.d
	for i in range(2, out.size(), 2): L += Vector2(out[i] - out[i - 2], out[i + 1] - out[i - 1]).length()
	return none if L > D * 4 + 5000 else out
