extends Node
# Map data: heights, land cover, borders, roads. World metres, +x east, +z south, origin = map centre.
# Simulation positions are "local": world = local + (ox, oz). The origin follows the player so 32-bit vectors stay precise.
var meta: Dictionary
var hx := 0.0
var hz := 0.0
var gw := 0
var ghh := 0
var hb: PackedByteArray      # uint16 quarter metres + 32768
var cov: PackedByteArray     # forest, town per 200 m
var code: PackedByteArray
var nb: PackedByteArray      # 256x256 value noise, shared with the terrain shader
var ox := 0.0
var oz := 0.0
var rn: Array
var re: Array = []           # {a,b,cls,len,p:PackedFloat64Array,cum,x0,x1,z0,z1}
var radj: Array = []
var rhash := {}
var rcache := {}
const RC := 500.0
# level ground under bases and flags: [x, z, half width, half depth, height, soft edge]. zmask marks the 1 km cells that have any
var zmask: PackedByteArray
var zw := 0
var zcell := {}
const ROADW := [11.0, 8.5, 7.0]
const ROADCOST := [1.0, 1.08, 1.2]

func _bytes(n: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://data/" + n)
func _json(n: String):
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/" + n))

func _ready() -> void:
	meta = _json("meta.json")
	hx = meta.hx; hz = meta.hz; gw = int(meta.w); ghh = int(meta.h)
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
		for f in ["indirect", "strat", "vls", "ballistic", "airOnly", "base", "anti", "arm", "tvc", "glide", "ir", "rad"]: w[f] = bool(w.get(f, false))
		if not w.has("rng"): w.rng = 1000.0
		if not w.has("mag"): w.mag = 1
		w.key = k
	zw = ceili(2 * hx / 1000.0) + 1; zmask.resize(zw * (ceili(2 * hz / 1000.0) + 1))
	for Z in meta.ZONES:
		for i in range(floori((Z[0] + hx - Z[2] - Z[5]) * .001), floori((Z[0] + hx + Z[2] + Z[5]) * .001) + 1):
			for j in range(floori((Z[1] + hz - Z[3] - Z[5]) * .001), floori((Z[1] + hz + Z[3] + Z[5]) * .001) + 1):
				var c := j * zw + i; zmask[c] = 255
				var q: PackedFloat64Array = zcell.get(c, PackedFloat64Array()); q.append_array(PackedFloat64Array(Z)); zcell[c] = q
	_load_roads()

func raw(x: float, z: float) -> float:
	var fx := clampf((x + hx) * .01, 0.0, gw - 1.001)
	var fz := clampf((z + hz) * .01, 0.0, ghh - 1.001)
	var ix := int(fx); var iz := int(fz)
	var tx := fx - ix; var tz := fz - iz
	var i := (iz * gw + ix) * 2
	var a := hb.decode_u16(i); var b := hb.decode_u16(i + 2)
	var c := hb.decode_u16(i + gw * 2); var d := hb.decode_u16(i + gw * 2 + 2)
	return (a + (b - a) * tx + (c - a) * tz + (a - b - c + d) * tx * tz - 32768.0) * .25
func noise(x: float, z: float) -> float:
	var ix := floori(x); var iz := floori(z)
	var u := x - ix; var v := z - iz
	u = u * u * (3.0 - 2.0 * u); v = v * v * (3.0 - 2.0 * v)
	var r0 := (iz & 255) << 8; var r1 := ((iz + 1) & 255) << 8
	var a := nb[r0 | (ix & 255)]; var b := nb[r0 | ((ix + 1) & 255)]
	var c := nb[r1 | (ix & 255)]; var d := nb[r1 | ((ix + 1) & 255)]
	return (a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v) / 255.0
# world height; the terrain shader computes exactly the same
func height(x: float, z: float) -> float:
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
func gh(p: Vector3) -> float: return height(p.x + ox, p.z + oz)
func ghw(p: Vector3) -> float: return maxf(height(p.x + ox, p.z + oz), 0.0)
func cover(x: float, z: float, ch: int) -> float:
	var cw := int(meta.cw)
	var ix := clampi(int((x + hx) / 200.0 + .5), 0, cw - 1); var iz := clampi(int((z + hz) / 200.0 + .5), 0, int(meta.ch) - 1)
	return cov[(iz * cw + ix) * 2 + ch] / 255.0
func cell(x: float, z: float) -> int:
	var gx := floori((x + hx) / 500.0); var gz := floori((z + hz) / 500.0)
	if gx < 0 or gz < 0 or gx >= meta.lw or gz >= meta.lh: return 0
	return code[gz * int(meta.lw) + gx]
func in_bounds(p: Vector3) -> bool: return cell(p.x + ox, p.z + oz) & 16 != 0
func local(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x - ox, y, z - oz)
func los(a: Vector3, b: Vector3) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z).length()
	if d < 60.0: return true
	var n := mini(48, ceili(d / 60.0))
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		if raw(p.x + ox, p.z + oz) + 1.5 > p.y: return false
	return true

# ---------------- roads ----------------
func _load_roads() -> void:
	var D = _json("roads.json"); rn = D.nodes
	for i in rn.size(): radj.append(PackedInt32Array())
	for E in D.edges:
		var a := int(E[0]); var b := int(E[1]); var p := PackedFloat64Array([rn[a][0], rn[a][1]])
		var x: float = p[0]; var z: float = p[1]; var ds: Array = E[4]
		for i in range(0, ds.size(), 2): x += ds[i]; z += ds[i + 1]; p.append(x); p.append(z)
		p.append(rn[b][0]); p.append(rn[b][1])
		var m := p.size() / 2; var cum := PackedFloat64Array(); cum.resize(m); var k := re.size()
		for i in range(1, m):
			var ax := p[i * 2 - 2]; var az := p[i * 2 - 1]; var bx := p[i * 2]; var bz := p[i * 2 + 1]
			var L := Vector2(bx - ax, bz - az).length(); cum[i] = cum[i - 1] + L
			var n := ceili(L / 200.0); var seen := {}
			for s in n + 1:
				var sx := ax + (bx - ax) * s / maxi(n, 1); var sz := az + (bz - az) * s / maxi(n, 1)
				for cx in range(floori((sx - 125) / RC), floori((sx + 125) / RC) + 1):
					for cz in range(floori((sz - 125) / RC), floori((sz + 125) / RC) + 1): seen[Vector2i(cx, cz)] = 1
			for c in seen:
				if not rhash.has(c): rhash[c] = PackedInt32Array()
				rhash[c].append(k); rhash[c].append(i - 1)
		re.append({a = a, b = b, cls = int(E[2]), len = cum[m - 1], p = p, cum = cum}); radj[a].append(k); radj[b].append(k)
func _seg(k: int, i: int, x: float, z: float) -> Array: # [dist, px, pz, along]
	var E: Dictionary = re[k]; var p: PackedFloat64Array = E.p; var o := i * 2
	var ax := p[o]; var az := p[o + 1]; var dx := p[o + 2] - ax; var dz := p[o + 3] - az; var L := dx * dx + dz * dz
	var t := clampf(((x - ax) * dx + (z - az) * dz) / L, 0, 1) if L > 0 else 0.0
	var px := ax + dx * t; var pz := az + dz * t
	return [sqrt((px - x) * (px - x) + (pz - z) * (pz - z)), px, pz, E.cum[i] + sqrt(L) * t]
func nearest_road(x: float, z: float, max_r: float) -> Dictionary:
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
	var l = rhash.get(Vector2i(floori(x / RC), floori(z / RC)))
	if l == null: return false
	for q in range(0, l.size(), 2):
		if _seg(l[q], l[q + 1], x, z)[0] < ROADW[re[l[q]].cls] * .5 + m: return true
	return false
func _search(A: Dictionary, B: Dictionary) -> Array:
	var key := int(A.e) * 8192 + int(B.e)
	if rcache.has(key): return rcache[key]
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
			var E: Dictionary = re[k]; var m: int = E.b if E.a == n else E.a; var c: float = g[n] + E.len * ROADCOST[E.cls]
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
func _slice(E: Dictionary, s0: float, s1: float, out: PackedFloat64Array) -> void:
	var m: int = E.cum.size()
	if s1 >= s0:
		for i in m:
			if E.cum[i] > s0 + 1 and E.cum[i] < s1 - 1: out.append(E.p[i * 2]); out.append(E.p[i * 2 + 1])
	else:
		for i in range(m - 1, -1, -1):
			if E.cum[i] < s0 - 1 and E.cum[i] > s1 + 1: out.append(E.p[i * 2]); out.append(E.p[i * 2 + 1])
# world waypoints [x,z,...] along the roads, empty when driving straight is better
func route(x0: float, z0: float, x1: float, z1: float) -> PackedFloat64Array:
	var none := PackedFloat64Array(); var D := Vector2(x1 - x0, z1 - z0).length()
	if D < 900: return none
	var lim := minf(12000, D * .6); var A := nearest_road(x0, z0, lim)
	if A.is_empty(): return none
	var B := nearest_road(x1, z1, lim)
	if B.is_empty() or A.d + B.d > D * .8: return none
	var out := PackedFloat64Array([A.x, A.z]); var ea: Dictionary = re[A.e]; var eb: Dictionary = re[B.e]
	if A.e == B.e: _slice(ea, A.s, B.s, out)
	else:
		var P := _search(A, B)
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
