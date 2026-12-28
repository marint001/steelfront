extends RefCounted
# The view behind a missile (g.sht): the list of everything of yours that is in the air, where one is picked with the keys 1 to 9 or with the mouse, and the small map.
# One line is one group: the same weapon on its way to the same place. The same key again goes to the next one of that group.
const ROWS := 9; const WIDE := 440.0; const HIGH := 25.0 # lines on one page, size of a line
const SAME := 600.0  # metres between two aims that still count as one place
const EVERY := .25   # seconds between two counts
var g; var L := []; var t := 0.0; var page := 0; var k := 1.0; var pos := Vector2(14, 14) # L: groups {n name, e target, at place, P projectiles, r rank}; k: how far the player zoomed the small map
func clear() -> void: L = []; t = 0.0; page = 0; k = 1.0
static func where(p: Dictionary) -> Vector3: # a drone in the air is only a stand-in, without the numbers of a shell
	if p.tgt != null and p.tgt.alive: return p.tgt.pos
	return p.tpt
func aim(p: Dictionary) -> Vector3: return where(p) if p.has("drone") else g.alm.dest(p)
func way(p: Dictionary) -> float: var a := aim(p); return 0.0 if a == Vector3.INF else Vector2(a.x - p.pos.x, a.z - p.pos.z).length()
func secs(p: Dictionary) -> int: return ceili(way(p) / maxf(5, p.vel.length())) if p.has("drone") else g.alm.secs(p)
func groups() -> Array: # the heavy ones first, then in the order in which they were launched
	var G := []
	for p in g.my_shots(true):
		if p.dead or p.gone: continue
		var at := aim(p); var e = p.tgt if p.tgt != null and p.tgt.alive else null; var o = null
		for q in G: if q.n == p.w.n and (e != null and q.e == e or at.distance_to(q.at) < SAME): o = q; break
		if o == null: o = {n = p.w.n, e = e, at = at, P = [], r = g.alm.RANK.get(g.alm.kind(p.w), 1)}; G.append(o)
		o.P.append(p)
	var i := 0; for q in G: q.i = i; i += 1
	G.sort_custom(func(a, b): return a.r > b.r if a.r != b.r else a.i < b.i); return G
func fresh() -> void: L = groups(); t = Time.get_ticks_msec() / 1000.0 + EVERY; page = clampi(page, 0, maxi(0, (L.size() - 1) / ROWS))
func pick(i: int) -> void: # line i of all: its first one, or the next one when the camera is already with this group
	if i < 0 or i >= L.size(): return
	var P: Array = L[i].P.filter(func(p): return not p.dead and not p.gone); if P.is_empty(): return
	var j := -1; if g.shot != null: for q in P.size(): if is_same(P[q], g.shot.p): j = q
	g.follow(P[(j + 1) % P.size()]); t = 0.0
func zoom(closer: bool) -> void: k = clampf(k / 1.5 if closer else k * 1.5, .02, 60)
func turn() -> void: page = 0 if (page + 1) * ROWS >= L.size() else page + 1
func keydown(key: Key) -> bool: # while the camera is behind a missile. False: not a key for this
	if key >= KEY_1 and key <= KEY_9: fresh(); pick(page * ROWS + key - KEY_1); return true
	if key == KEY_0: turn(); return true
	if key == KEY_BRACKETLEFT or key == KEY_BRACKETRIGHT: zoom(key == KEY_BRACKETRIGHT); return true
	return false
func lines() -> int: return mini(ROWS, L.size() - page * ROWS)
func click(p: Vector2) -> bool: # commander: the mouse picks a line
	var r := Rect2(pos, Vector2(WIDE, HIGH * (lines() + 1) + 12)); if L.is_empty() or not r.has_point(p): return false
	var i := int((p.y - pos.y - 6) / HIGH) - 1
	if i < 0: turn()
	elif i < lines(): pick(page * ROWS + i)
	return true

# ---------------- the list and the small map ----------------
func frame(S: Vector2) -> Rect2: return Rect2(S.x - 254, 14, 240, 240)
func over_map(p: Vector2, S: Vector2) -> bool: return frame(S).has_point(p)
func middle() -> Vector2: var p: Vector3 = g.shot.p.pos if g.shot.at == Vector3.INF else g.shot.at; return Vector2(p.x + Map.ox, p.z + Map.oz)
func span() -> float: # wide enough for the target. In steps, so that the map does not creep
	var d := 1500.0 if g.shot.at != Vector3.INF else maxf(1500.0, way(g.shot.p)); return clampf(pow(1.5, ceilf(log(d * 2.4) / log(1.5))) * k, g.sat.LEAST, Map.full)
func mark(o: Control, sp: float) -> void: # on that map: the one you follow and where it goes
	var c := o.size / 2; var p: Dictionary = g.shot.p; if g.shot.at != Vector3.INF: o.draw_arc(c, 9, 0, TAU, 24, Color(1, .85, .35), 2, true); return
	var a := aim(p); var v := Vector2(p.vel.x, p.vel.z)
	if a != Vector3.INF:
		var e := c + Vector2(a.x - p.pos.x, a.z - p.pos.z) * o.size.x / sp; o.draw_dashed_line(c, e, Color(1, .85, .35, .9), 1.6, 6); o.draw_arc(e, 7, 0, TAU, 24, Color(1, .85, .35), 2, true)
	g.alm.tri(o, c, v, 8.0, Color(1, .85, .35), 2.0)
static func clock(s: int) -> String: return "%d:%02d" % [s / 60, s % 60]
func draw(h, at: Vector2) -> void:
	pos = at; if t < Time.get_ticks_msec() / 1000.0: fresh()
	if L.is_empty(): return
	var n := lines(); var all := 0; for q in L: all += q.P.size()
	h.draw_style_box(h._sb(h.PANEL), Rect2(at, Vector2(WIDE, HIGH * (n + 1) + 12))); var y := at.y + 6 + HIGH * .72
	h.tk(Vector2(at.x + 12, y), "In the air: %d · {1} to {9} follow%s" % [all, "" if L.size() <= ROWS else " · {0} page %d of %d" % [page + 1, ceili(L.size() / float(ROWS))]], 13, h.DIM)
	for i in n:
		var q: Dictionary = L[page * ROWS + i]; y += HIGH; var on: bool = g.shot != null and q.P.any(func(p): return is_same(p, g.shot.p)); var p: Dictionary = g.shot.p if on else q.P[0]
		if on: h.draw_rect(Rect2(at.x + 5, y - HIGH * .72, WIDE - 10, HIGH - 1), Color(1, .85, .35, .2))
		var to: String = q.e.d.n if q.e != null and q.e.alive else g.cmd.place(q.at.x + Map.ox, q.at.z + Map.oz).get_slice(",", 0) if q.at != Vector3.INF else ""
		h.tx(Vector2(at.x + 12, y), str(i + 1), 15, h.KH); h.tx(Vector2(at.x + 30, y), cut(h, q.n + (" ×%d" % q.P.size() if q.P.size() > 1 else ""), 150), 15, h.INK if not on else Color(1, .9, .55))
		h.tx(Vector2(at.x + 186, y), cut(h, to, 138), 14, h.DIM); h.tx(Vector2(at.x + WIDE - 12, y), "%s  %s" % [h.km(way(p)), clock(secs(p))], 14, h.INK, HORIZONTAL_ALIGNMENT_RIGHT, 110)
static func cut(h, s: String, w: float) -> String: # as many letters as fit; the number at the end stays
	var f: Font = h.font; if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x <= w: return s
	var e := s.substr(s.rfind(" ×")) if " ×" in s else ""; var b := s.trim_suffix(e)
	while b.length() > 3 and f.get_string_size(b + "…" + e, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > w: b = b.left(-1)
	return b.strip_edges() + "…" + e
