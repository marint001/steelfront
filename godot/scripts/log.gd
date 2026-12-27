extends RefCounted
# The event log (g.evt, its window is log_view.gd, key F4): what happened in this match, kept to the end and saved with it.
# Missiles: one entry for a whole salvo with where it comes from, where it goes and what became of it. Losses of both sides: who, by whom, with what, where. Flags, bridges, research, defences.
# Fog of war: a missile of the enemy gets in when our side sees it, its launcher is named only if we know it, and of the losses of the enemy only those Blue knows about (as in g.stats.seen).
# An entry is a plain Dictionary, so it can be saved: {t, k, tm, n, s, x, z ...}. x, z: world metres. k: shot, own, foe, land, work.
const MOST := 800     # entries that are kept
const SALVO := 30.0   # seconds without another missile, then the next one is a new salvo
const NEAR := 3000.0  # missiles that come down this close together belong to one salvo
const SAME := 12.0    # seconds: several of one type lost to the same enemy at one place are one line
const WINDS := ["south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west"]
var g; var list := []; var open := []; var t := 0.0; var cur: Dictionary = {}; var with := ""; var no := 0 # open: [entry, who launched it] of salvos still in the air; cur: the salvo that is hitting something now; with: the weapon that is hitting now; no: goes up with every change
func clear() -> void: list = []; open = []; t = 0.0; cur = {}; with = ""; no += 1
func off() -> bool: return g.demo or g.state == "menu"
func _put(E: Dictionary) -> Dictionary:
	E.t = g.match_t; list.append(E); no += 1; if list.size() > MOST: list = list.slice(list.size() - MOST)
	return E
func note(k: String, s: String, c := Vector2.INF, tm := 0) -> void: # flags, bridges, bases, research. tm: which side is happy about it, -1 nobody
	if off(): return
	if g.me == 1: g.hq.note("evt", [k, s, c, tm]); return # Red's commander has his own log
	var E := {k = k, tm = tm, s = s}; if c != Vector2.INF: E.x = roundf(c.x); E.z = roundf(c.y)
	_put(E)
func at(p: Vector3) -> Vector2: return Vector2(p.x + Map.ox, p.z + Map.oz)
func knows(u) -> bool: return u is Ent and (u.team == 0 or g.fog.known(u) if u.alive else u.team == 0 or g.spotted[0].get(u, 0.0) >= g.match_t - 2.0)
func who(u) -> String: # for "destroyed by"
	return "" if not u is Ent else "an unseen enemy" if not knows(u) else u.d.n + (" (you)" if u.is_player else "")

# ---------------- missiles ----------------
func wanted(p: Dictionary) -> bool:
	var w: Dictionary = p.w; if p.dead or not p.has("gone") or p.gone or p.cos or p.itgt != null or w.k in ["bullet", "shell"] or w.k == "rocket": return false
	if w.k == "bomb" or g.alm.heavy(g.alm.kind(w)) or g.alm.salvo(w) or w.get("wing", 0) > 0 or p.city != null: return true
	if w.lock == "air" or p.tgt != null and p.tgt.cls == "air": return p.tgt != null and p.tgt.is_player # the player's own shots at aircraft: the losses say what they did
	return p.tgt != null and (p.tgt.is_player or not p.tgt.unit) or p.owner is Ent and p.owner.is_player
func update(dt: float) -> void:
	t += dt; if t < .5: return
	t = 0.0; if off(): return
	for q in open: q[0].fly = 0
	for p in g.projs: _see(p)
	for e in g.live: if e.dom == "drone" and e.type in ["d_kam", "d_kamj"] and e.alive: _drone(e)
	for q in open.duplicate(): if q[0].fly == 0 and g.match_t - q[0].last > 2: open.erase(q); no += 1
func _see(p: Dictionary) -> void:
	if p.has("ev"): if not p.ev.is_empty() and not p.dead and not p.gone: p.ev.fly += 1
	if p.has("ev") or not wanted(p) or p.team == 1 and not g.alm.seen(p) and not (p.tgt != null and p.tgt.is_player): return
	p.ev = _join(p.w.n, p.team, p.owner, p.pos, p.vel, g.alm.dest(p), p.tgt, p.city)
func _drone(e: Ent) -> void: # kamikaze drones
	if e.px.has("ev"): e.px.ev.fly += 1; return
	if e.team == 1 and not g.fog.known(e): return
	e.px.ev = _join(e.d.n, e.team, e.own, e.pos, e.vel, e.px.tpt, e.tgt, null)
func _join(n: String, tm: int, by, pos: Vector3, vel: Vector3, dest: Vector3, tgt, city) -> Dictionary: # the salvo it belongs to
	var d := at(dest); var key = by if by is Ent and (tm == 0 or knows(by)) else null
	for q in open: if q[1] == key and q[0].tm == tm and q[0].n == n and g.match_t - q[0].last < SALVO and Vector2(q[0].x, q[0].z).distance_to(d) < NEAR: q[0].c += 1; q[0].fly += 1; q[0].last = g.match_t; no += 1; return q[0]
	var a := at(by.pos if key != null else pos); var E := {k = "shot", tm = tm, n = n, c = 1, fly = 1, last = g.match_t, x = roundf(d.x), z = roundf(d.y), fx = roundf(a.x), fz = roundf(a.y), hit = 0, miss = 0, stop = {}, lost = {}, to = _goal(dest, tgt, tm, city)}
	E.from = "%s, %s" % [by.d.n + (" (you)" if by.is_player else ""), g.cmd.place(a.x, a.y)] if key != null else "a strike from outside the map" if tm == 0 else "an unseen launcher, first seen %s, flying %s" % [g.cmd.place(a.x, a.y), wind(vel)]
	open.append([_put(E), key]); return E
static func wind(v: Vector3) -> String: return WINDS[posmod(roundi(atan2(v.x, v.z) / (PI / 4)), 8)] # +x east, +z south
func _goal(c: Vector3, tgt, tm: int, city) -> String: # what it is aimed at
	if city != null: return city.n
	var p := at(c); var n: String = g.cmd.place(p.x, p.y); var e = tgt
	if e == null: for q in g.live: if q.team != tm and not q.unit and (q.team == 0 or g.fog.known(q)) and Vector2(q.pos.x - c.x, q.pos.z - c.z).length() < q.r + 20: e = q; break
	return "%s, %s" % [e.d.n + (" (you)" if e.is_player else ""), n] if e != null and (tm == 1 or g.fog.known(e)) else n
func begin(p: Dictionary) -> void: # an impact: every loss until end() is its work
	if g.net.live: g.net.open_hit(p)
	with = p.w.n; if off(): return
	if not p.has("ev") and wanted(p) and p.team == 0: _see(p) # so close that nobody had looked yet
	cur = p.get("ev", {}); if not cur.is_empty(): cur.miss += 1; cur.done = false
func touch() -> void: if not cur.is_empty() and not cur.done: cur.done = true; cur.miss -= 1; cur.hit += 1
func end() -> void:
	if g.net.live: g.net.done()
	with = ""; if not cur.is_empty(): cur.erase("done"); cur = {}; no += 1
func stopped(p: Dictionary, by) -> void: # shot down
	var E: Dictionary = p.get("ev", {}); if E.is_empty(): return
	var n := "the enemy" if E.tm == 0 and not knows(by) else str(by.d.n) if by is Ent else "something"; E.stop[n] = E.stop.get(n, 0) + 1; no += 1

# ---------------- losses ----------------
func lost(e: Ent, by) -> void: # called by g.kill
	if off(): return
	if e.dom == "drone": if e.px.has("ev"): stopped(e.px, by)
	if e.dom == "drone": return
	if e.team == 1 and not (g.fog.known(e) or by is Ent and by.is_player): return
	if not cur.is_empty() and cur.tm != e.team: cur.lost[e.d.n] = cur.lost.get(e.d.n, 0) + 1
	var c := at(e.pos); var k := "own" if e.team == 0 else "foe"; var a := who(by); var you := " (you)" if e.is_player else ""
	for i in range(list.size() - 1, maxi(-1, list.size() - 9), -1):
		var q: Dictionary = list[i]; if g.match_t - q.t > SAME: break
		if q.k == k and q.n == e.d.n + you and q.by == a and q.w == with and Vector2(q.x - c.x, q.z - c.y).length() < 1500: q.c += 1; no += 1; return
	var E := {k = k, tm = 1 - e.team, n = e.d.n + you, c = 1, by = a, w = with, x = roundf(c.x), z = roundf(c.y), at = e.site.n if not e.unit and e.site.has("n") else g.cmd.place(c.x, c.y), air = e.cls == "air"}
	if by is Ent and by != e and knows(by): var b := at(by.pos); E.fx = roundf(b.x); E.fz = roundf(b.y)
	_put(E)

# ---------------- in words ----------------
static func clock(s: float) -> String: return "%d:%02d:%02d" % [int(s) / 3600, int(s) / 60 % 60, int(s) % 60] if s >= 3600 else "%d:%02d" % [int(s) / 60, int(s) % 60]
static func times(n: int, s: String) -> String: return "%d× %s" % [n, s] if n > 1 else s
func words(E: Dictionary) -> Array: # [headline, details]
	match E.k:
		"shot":
			var L := []; if E.fly > 0: L.append("%d in the air" % E.fly)
			if E.hit > 0: L.append("%d hit" % E.hit)
			if E.miss > 0: L.append("%d hit nothing" % E.miss)
			for n in E.stop: L.append("%d shot down by %s" % [E.stop[n], n])
			var D: Array = E.lost.keys().map(func(n): return times(E.lost[n], n)); if not D.is_empty(): L.append("destroyed: " + ", ".join(D.slice(0, 5)) + (" and more" if D.size() > 5 else ""))
			if L.is_empty(): L.append("no trace of it")
			return ["%s%s → %s" % ["" if E.tm == 0 else "Enemy ", times(E.c, E.n), E.to], "From %s · %s" % [E.from, " · ".join(L)]]
		"own", "foe":
			var s: String = "Near " if not E.at.contains(",") else ""; return ["%s%s%s" % ["Lost: " if E.k == "own" else "Destroyed: ", times(E.c, E.n), " by " + E.by if E.by != "" else ""], s + E.at + (" · " + E.w if E.w != "" else "" if E.by != "" else " · crashed" if E.air else "")]
	return [E.s, ""]
func fits(E: Dictionary, f: String) -> bool: return f == "all" or f == E.k or f == "land" and E.k == "work"
func pick(f: String) -> Array: # the latest first
	var L := list.filter(func(E): return fits(E, f)); L.reverse(); return L

# ---------------- saving ----------------
func pack() -> Array: # salvos that are in the air are not saved with their missiles, so they end here
	var L := []
	for E in list:
		var q: Dictionary = E.duplicate(true); if q.has("fly"): q.fly = 0; q.erase("done")
		L.append(q)
	return L
func unpack(L: Array) -> void: list = L.duplicate(true); open = []; no += 1
