extends RefCounted
# Missiles in the air and what they do (g.alm). Three things:
# 1. Which missiles, bombs, rockets and shells a side sees (`seen`). Radars find cruise missiles late because they fly low (REACH below), ballistic ones early.
#    How far radars see aircraft is not decided here. p.seen: until when the other side sees it, p.since: when it was first seen.
# 2. The warning before it lands: what, where, how many seconds.
# 3. The report afterwards: what hit, where, what was lost, how many were shot down. It stays on the maps for a while (`marks`).
const STEP := .5
const SMALL := 8000.0  # small radars, on a mast, on a vehicle and in a C-RAM: everything that comes down, see watch.gd
const EYES := 2500.0   # units without radar
const LEAD := 2.0      # a gun that knew of a missile for so many seconds already points at it, see shield.gd
# metres: [cruise and anti-ship missiles, ballistic missiles, rockets and bombs]
const REACH := {rdn = [30000.0, 60000.0, 15000.0], rdo = [20000.0, 30000.0, 10000.0], radar = [15000.0, 25000.0, 8000.0], sam = [20000.0, 40000.0, 12000.0], msl = [12000.0, 15000.0, 0.0], pd = [12000.0, 15000.0, 8000.0], abm = [15000.0, 90000.0, 0.0], ship = [20000.0, 40000.0, 12000.0], wtow = [8000.0, 0.0, 0.0]}
const MAST := {rdn = 14.0, rdo = 12.0, radar = 18.0, sam = 10.0, msl = 7.0, pd = 9.0, abm = 9.0, ship = 26.0, wtow = 26.0}
const AWACS := .4      # share of its range against aircraft at which a radar plane finds cruise missiles
const NEAR := 3000.0   # one warning, one report for what comes down so close together
const AGAIN := 25.0    # seconds until the same place is warned again
const OPEN := 1500.0   # an impact further than this from everything we own is nobody's business
const REPORT := 7.0    # seconds without another impact, then the report
const KEEP := 300.0    # seconds the report stays on the maps
const NAME := {cruise = "cruise missile", ship = "anti-ship missile", ballistic = "ballistic missile", missile = "missile", rocket = "rocket", bomb = "bomb", shell = "shell", drone = "drone"}
const RANK := {shell = 0, missile = 1, bomb = 2, rocket = 2, drone = 1, ship = 3, cruise = 4, ballistic = 5}
var g; var t := 0.0; var eyes := [[], []]; var told := []; var events := []; var marks := []; var cur = null; var last := "" # told: warnings given, events: impacts not reported yet, cur: the one going on, last: the latest message
func clear() -> void: t = 0.0; eyes = [[], []]; told = []; events = []; marks = []; cur = null; last = ""

func kind(w: Dictionary) -> String:
	if w.k == "drone" or w.k == "bomb" or w.k == "shell": return w.k
	if w.get("wing", 0) > 0: return "bomb" # glide bombs
	if w.k == "rocket" or w.scatter > 0: return "rocket"
	if w.ballistic: return "ballistic" if w.strat else "rocket"
	if w.anti: return "ship"
	return "cruise" if w.strat else "missile"
func salvo(w: Dictionary) -> bool: return w.k == "missile" and kind(w) == "rocket" # rockets of launchers: many at once, so their triangles are smaller
func heavy(k: String) -> bool: return k in ["cruise", "ship", "ballistic"]
func seen(p: Dictionary) -> bool: return p.get("seen", -1.0) >= g.match_t
func early(p: Dictionary) -> bool: return p.get("since", INF) + LEAD < g.match_t
func update(dt: float) -> void:
	_report(); t -= dt
	if t > 0: return
	t = STEP; if g.threats.is_empty(): return
	_eyes(); var L := []
	for p in g.threats:
		if p.dead or p.gone or p.w.k == "bullet": continue
		if _look(p, 1 - p.team): p.seen = g.match_t + STEP * 3; if not p.has("since"): p.since = g.match_t
		if p.team == 1 and p.city == null and seen(p): L.append(p)
	if not L.is_empty() and not g.demo: _warn(L)
func _eyes() -> void: # [unit, places in REACH or null for eyes only, small radar]
	eyes = [[], []]
	for o in g.live:
		if o.out or g.emc.off(o) or o.in_v != null or not o.alive or o.dom == "drone": continue
		var R = null
		if o.d.has("radar"): R = [o.d.radar[0] * AWACS, o.d.radar[0], o.d.radar[0] * AWACS] if not o.gnd else null
		elif REACH.has(o.type): R = REACH[o.type]
		eyes[o.team].append([o, R, o.radar])
	if g.nat != null: for t in 2: g.nat.eyes(t, eyes[t])
func _look(p: Dictionary, tm: int) -> bool:
	var k := kind(p.w); var c := 0 if k in ["cruise", "ship", "missile"] else 1 if k == "ballistic" else 2; var low: bool = p.pos.y < 3000
	if g.nat != null:
		var L: PackedInt32Array = g.nat.look(tm, p.pos, p.w.stl, c if k != "shell" else -1, SMALL, EYES, low); if L.is_empty() or L[0] < 0: return not L.is_empty()
		for i in L: var o: Ent = eyes[tm][i][0]; if Map.los(o.pos + Vector3(0, MAST.get(o.type, o.cy + 2.5), 0), p.pos): return true
		return false
	for q in eyes[tm]:
		var o: Ent = q[0]; var d: float = o.pos.distance_to(p.pos); if q[2] and d < SMALL * p.w.stl: return true
		var r: float = maxf(q[1][c] * p.w.stl, EYES) if q[1] != null and k != "shell" else EYES; if d > r: continue
		if not low or Map.los(o.pos + Vector3(0, MAST.get(o.type, o.cy + 2.5), 0), p.pos): return true
	return false
func dest(p: Dictionary) -> Vector3: # where it will come down
	if p.tgt != null and p.tgt.alive: return p.tgt.pos
	if p.tpt != Vector3.INF: return p.tpt
	var v: Vector3 = p.vel; var gr: float = p.g if p.g > 0 else 9.8; var h: float = maxf(0, p.pos.y - Map.ghw(p.pos)); return p.pos + v * ((v.y + sqrt(v.y * v.y + 2 * gr * h)) / gr) * Vector3(1, 0, 1)
func secs(p: Dictionary) -> int: # until it is there
	return maxi(1, roundi(p.tof - p.age if p.arc and p.tof > p.age else dest(p).distance_to(p.pos) / maxf(60, p.vel.length())))
func ours(c: Vector3, r := OPEN) -> bool: # is anything of ours there?
	var w := Vector2(c.x + Map.ox, c.z + Map.oz)
	for S in g.fort.places(0): if Vector2(S.x, S.z).distance_to(w) < r + 500: return true
	for P in g.points: if P.owner == 0 and Vector2(P.x, P.z).distance_to(w) < r: return true
	return g.live.any(func(e): return e.team == 0 and e.dom != "drone" and e.cls != "air" and Vector2(e.pos.x - c.x, e.pos.z - c.z).length() < 600)
func name_of(c: Vector3) -> String: return "your position" if g.state == "play" and g.player != null and g.player.alive and g.player.pos.distance_to(c) < 250 else g.cmd.place(c.x + Map.ox, c.z + Map.oz)
func many(n: int, k: String) -> String: return "%d %ss" % [n, NAME[k]] if n > 1 else "a " + NAME[k] if k != "ship" else "an " + NAME[k]

# ---------------- before ----------------
func _warn(L: Array) -> void:
	told = told.filter(func(q): return q.until > g.match_t); var G := []
	for p in L:
		var k := kind(p.w); var c := dest(p); if k == "missile" and p.pos.distance_to(c) > SMALL: continue
		if heavy(k) and g.match_t - p.since < STEP * 1.9: continue # the whole salvo first
		var A = null; for q in G: if q.k == k and q.at.distance_to(c) < NEAR: A = q; break
		if A == null: A = {k = k, at = c, n = 0, s = 9999}; G.append(A)
		A.n += 1; A.s = mini(A.s, secs(p))
	G.sort_custom(func(a, b): return RANK[a.k] > RANK[b.k])
	for A in G:
		var w := Vector2(A.at.x + Map.ox, A.at.z + Map.oz)
		if told.any(func(q): return q.w.distance_to(w) < NEAR and RANK[q.k] >= RANK[A.k] and (not heavy(A.k) or A.n <= q.n * 2)) or not ours(A.at): continue
		told.append({w = w, k = A.k, n = A.n, until = g.match_t + AGAIN})
		var what: String = many(A.n, A.k) if heavy(A.k) else NAME[A.k] + ("s" if A.k != "missile" or A.n > 1 else ""); var s := "INCOMING %s at %s, %d seconds" % [what.trim_prefix("a ").trim_prefix("an ") if A.n == 1 else what, name_of(A.at), A.s]
		_say(s, heavy(A.k) or g.state == "cmd" or (g.player != null and g.player.alive and g.player.pos.distance_to(A.at) < 4000), Color(1, .5, .4), 4.5 if heavy(A.k) else 2.6, 1700); g.eye_.last = s
func _say(s: String, loud: bool, c: Color, long: float, beep: int) -> void:
	last = s; g.hud.feed(s, 1 if c.g < .7 else 0, "", 0, "")
	if loud: g.hud.msg(s, c); g.hud.msg_t = long; if beep > 0: g.fx.beep(beep)

# ---------------- after ----------------
func counts(w: Dictionary) -> bool: return w.k in ["missile", "bomb", "rocket", "drone"] or w.get("indirect", false)
func _event(c: Vector3) -> Dictionary:
	var w := Vector2(c.x + Map.ox, c.z + Map.oz)
	for e in events: if e.w.distance_to(w) < NEAR / 2: return e
	events.append({w = w, t = 0.0, by = {}, hits = {}, stop = {}, by_st = {}, top = ""}); return events[-1]
func open(w: Dictionary, team: int, at: Vector3, n := "") -> void: # an impact begins: everything `damage` says until close() belongs to it. n: name, else that of the weapon
	if team != 1 or g.demo or not counts(w): return
	cur = _event(at); cur.t = g.match_t + REPORT; var k := kind(w); if n == "": n = w.n
	cur.by[n] = cur.by.get(n, 0) + 1; if cur.top == "" or RANK[k] > RANK[cur.top]: cur.top = k
func close() -> void:
	if cur != null and cur.hits.is_empty() and not heavy(cur.top) and cur.stop.is_empty() and cur.by.values().max() == 1 and cur.by.size() == 1: events.erase(cur) # hit nothing
	cur = null
func touch(e: Ent) -> void: # called by damage()
	if cur == null or e.team != 0 or e.dom == "drone": return
	cur.hits[e] = 1; for c in e.cargo: cur.hits[c] = 1
func stopped(p: Dictionary, by: Ent) -> void: # a missile of the enemy was shot down
	var k := kind(p.w); if p.team != 1 or g.demo or p.city != null or not heavy(k): return
	var c := dest(p); if not ours(c): return
	var e := _event(c); e.t = maxf(e.t, g.match_t + REPORT); e.stop[k] = e.stop.get(k, 0) + 1; e.by_st[by.d.n] = 1
func _list(D: Dictionary, most := 4) -> String: # "3× T-62, C-RAM and 2 more"
	var K := D.keys(); K.sort_custom(func(a, b): return D[a] > D[b]); var out := []; var rest := 0
	for i in K.size():
		if i < most: out.append("%d× %s" % [D[K[i]], K[i]] if D[K[i]] > 1 else K[i])
		else: rest += D[K[i]]
	return ", ".join(out) + (" and %d more" % rest if rest > 0 else "")
func _report() -> void:
	if events.is_empty(): return
	for e in events.duplicate():
		if e.t > g.match_t: continue
		events.erase(e); var lost := {}; var hurt := 0; var big := false; var n := 0
		for u in e.hits:
			if u.alive: hurt += 1
			else: lost[u.d.n] = lost.get(u.d.n, 0) + 1; n += 1; big = big or not u.unit
		var stop := ""; for k in e.stop: stop += (" and " if stop != "" else "") + many(e.stop[k], k)
		var w: Vector2 = e.w; var at: Vector3 = Map.local(w.x, w.y); var where := name_of(at)
		if e.by.is_empty(): _say("%s: %s shot down by %s" % [where, stop, _list(e.by_st, 2)], g.state == "cmd", Color(.62, .96, .62), 3.5, 0); continue
		if not heavy(e.top) and n < 3 and not big: continue
		if n + hurt == 0 and not ours(at): continue
		var wiped: bool = n >= 3 and not g.live.any(func(u): return u.alive and u.team == 0 and u.dom != "drone" and u.cls != "air" and Vector2(u.pos.x + Map.ox, u.pos.z + Map.oz).distance_to(w) < 800)
		var s := "%s hit by %s: %s%s%s%s" % [where, _list(e.by, 2), "lost " + _list(lost) if n > 0 else "nothing lost", ", %d damaged" % hurt if hurt > 0 else "", " · nobody is left there" if wiped else "", " · %s shot down" % stop if stop != "" else ""]
		_say(s, true, Color(1, .62, .55), 6.5, 950 if n > 0 else 0); if n + hurt > 0: marks.append([w.x, w.y, "%s: %s" % [_list(e.by, 1), "lost " + _list(lost, 2) if n > 0 else "%d damaged" % hurt], g.match_t])
	marks = marks.filter(func(m): return g.match_t - m[3] < KEEP).slice(-12)

# ---------------- on the maps ----------------
const FOE := Color(1, .36, .28); const OWN := Color(.5, .78, 1)
func draw_map(h, o: CanvasItem, r: Rect2, P: Callable, names: bool) -> void:
	var told_ := []; for i in range(marks.size() - 1, -1, -1): # the latest first, names never on top of each other
		var m: Array = marks[i]
		var c: Vector2 = P.call(m[0], m[1]); if not r.has_point(c): continue
		var a: float = 1 - .6 * (g.match_t - m[3]) / KEEP; for q in [[Color(0, 0, 0, .7 * a), 5.0], [Color(1, .55, .2, a), 2.4]]: for v in [Vector2(6, 6), Vector2(-6, 6)]: o.draw_line(c - v, c + v, q[0], q[1], true)
		if names and not told_.any(func(q): return absf(q.x - c.x) < 230 and absf(q.y - c.y) < 16): told_.append(c); h.tx(c + Vector2(0, -15), "%s, %s ago" % [m[2], "%d s" % (g.match_t - m[3]) if g.match_t - m[3] < 60 else "%d min" % ((g.match_t - m[3]) / 60)], 12, Color(1, .75, .5, a), HORIZONTAL_ALIGNMENT_CENTER, 460, o)
	var ends := []
	for p in g.projs:
		if p.dead or p.cos or p.itgt != null or not p.w.k in ["missile", "bomb", "rocket"] or (p.team == 1 and not g.demo and not seen(p)): continue
		var c: Vector2 = P.call(p.pos.x + Map.ox, p.pos.z + Map.oz); var k := kind(p.w); var col := FOE if p.team == 1 else OWN
		if p.team == 1 and heavy(k): # where it goes, and when it is there
			var d := dest(p); var e: Vector2 = P.call(d.x + Map.ox, d.z + Map.oz); var L: PackedVector2Array = h.cut_line(r, c, e); if L.size() > 1: o.draw_dashed_line(L[0], L[1], Color(col, .75), 1.4, 6)
			if r.has_point(e) and not ends.any(func(q): return q.distance_to(e) < 26): ends.append(e); o.draw_arc(e, 11, 0, TAU, 24, col, 2, true); h.tx(e + Vector2(0, -15), "%d s" % secs(p), 14, col.lightened(.4), HORIZONTAL_ALIGNMENT_CENTER, 80, o)
		if r.has_point(c): tri(o, c, Vector2(p.vel.x, p.vel.z), 6.0 if heavy(k) else 3.0 if salvo(p.w) else 4.5, col, 1.0 if salvo(p.w) else 1.6)
const FAR := 40000.0 # metres from the camera
func draw(h, o: CanvasItem) -> void: # in the 3D view: every missile of the enemy that we see, and our own large ones. The one that hunts the player has its big triangle in hud.gd
	var n := 0
	for p in g.projs:
		if p.dead or p.cos or p.itgt != null or not p.w.k in ["missile", "bomb", "rocket"] or (g.shot != null and is_same(g.shot.get("p"), p)): continue
		var k := kind(p.w); if (p.team == 0 and not heavy(k)) or (p.team == 1 and not g.demo and not seen(p)) or (g.player != null and p.tgt == g.player): continue
		var c: Vector2 = h.proj(p.pos); var d: float = p.pos.distance_to(g.cam.position); if c == Vector2.INF or d > FAR or n >= 60: continue
		n += 1; var f: Vector2 = h.proj(p.pos + p.vel.normalized() * maxf(2, d * .02)); var col := FOE if p.team == 1 else OWN; tri(o, c, f - c if f != Vector2.INF else Vector2.ZERO, 8.0 if heavy(k) else 3.5 if salvo(p.w) else 5.5, col, 1.0 if salvo(p.w) else 1.6)
		if heavy(k) and p.team == 1: h.tx(c + Vector2(0, 24), "%s  %d s" % [p.w.n, secs(p)], 12, col.lightened(.4), HORIZONTAL_ALIGNMENT_CENTER, 260, o)
func tri(o: CanvasItem, c: Vector2, dir: Vector2, s: float, col: Color, edge := 1.6) -> void: # a slim triangle that points where it flies
	var f := dir.normalized() if dir.length() > .01 else Vector2(0, -1); var n := f.orthogonal(); var L := func(q: float) -> PackedVector2Array: return PackedVector2Array([c + f * q * 1.3, c - f * q * .9 + n * q * .62, c - f * q * .9 - n * q * .62])
	o.draw_colored_polygon(L.call(s + edge), Color(0, 0, 0, .8)); o.draw_colored_polygon(L.call(s), col)

# ---------------- saving ----------------
func pack() -> Array: return marks.duplicate(true)
func unpack(L: Array) -> void: marks = L.duplicate(true)
