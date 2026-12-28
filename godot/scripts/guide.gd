extends RefCounted
# Finding the way: the marker the player puts on the map (M), the route to it, the autopilot that drives there (K), the compass
# and the signs over capture points. Everything here is in world metres, except what is drawn.
const YEL := Color(1, .82, .3); const WIDE := 120.0 # degrees the compass shows
const NAMES := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW"}
var g
var mark := {}                       # {x, z, n}
var path := PackedFloat64Array()     # by road and over bridges for ground units, x and z one after the other; empty: straight on
var hard := PackedByteArray()        # which stretches of it are road, see Ent.paved()
var left := PackedFloat64Array()     # metres from every point of the path to its end
var at := 0                          # the point of the path to go to next
var on := false                      # the autopilot drives
var free := false                    # the steering keys were let go since it began
var who: Ent = null; var t := 0.0; var far_t := 0.0; var was := Vector2.ZERO; var was_t := 0.0
var view := Vector3(0, 0, 160000.0); var drag := Vector2.INF; var moved := false; var armed := ""; var mouse := Vector2.INF # the big map: centre x, z and width
func clear() -> void: mark = {}; path = PackedFloat64Array(); left = PackedFloat64Array(); at = 0; on = false; who = null
func here() -> Vector2: return Vector2(g.player.pos.x + Map.ox, g.player.pos.z + Map.oz)
func drives(u: Ent) -> bool: return u != null and u.alive and u.in_v == null and (u.dom == "ground" or u.dom in ["heli", "sea"])

# ---------------- marker and route ----------------
func put(x: float, z: float) -> void:
	var n := "Marker"; var bd := 1500.0
	for p in g.points: var d := Vector2(p.x - x, p.z - z).length(); if d < bd: bd = d; n = p.n
	for s in g.sites[0] + g.sites[1]: var d := Vector2(s.x - x, s.z - z).length(); if d < bd: bd = d; n = s.n
	for A in Map.meta.TEMPLES: var d: float = g.world.temple.spot(A).distance_to(Vector2(x, z)); if d < bd: bd = d; n = A.n
	for B in Map.br: if g.bri.mid(B).distance_to(Vector2(x, z)) < maxf(120, B.L * .7): n = g.bri.name_of(B); bd = 0.0
	if n != "Marker" and bd > 60: n = "near " + n
	mark = {x = x, z = z, n = n}; route(); if on: _begin()
func drop() -> void: clear()
func route() -> void:
	path = PackedFloat64Array(); left = PackedFloat64Array(); at = 0; far_t = 0; who = g.player; var u: Ent = g.player if g.player == null or g.player.in_v == null else g.player.in_v
	if mark.is_empty() or u == null: return
	if u.dom == "sea": path = g.nav.route(u, g.nav.fit(u, Vector2(mark.x, mark.z)) if g.nav.boat(u) else g.nav.anchor(u, Vector2(mark.x, mark.z))); _lengths(); return
	if u.dom != "ground": return
	var p := here(); var q: Array = g.bri.way(p, Vector2(mark.x, mark.z), u.off or p.distance_to(Vector2(mark.x, mark.z)) < 400, u.kin == "inf", g.city.ban(0)); path = q[0]; hard = q[1]; _lengths()
func _lengths() -> void:
	var n := path.size() / 2; left.resize(n); var s := 0.0; var q := Vector2(mark.x, mark.z)
	for i in range(n - 1, -1, -1): var c := Vector2(path[i * 2], path[i * 2 + 1]); s += c.distance_to(q); left[i] = s; q = c
func way() -> float: # metres still to go
	var p := here(); return p.distance_to(Vector2(mark.x, mark.z)) if at >= left.size() else p.distance_to(Vector2(path[at * 2], path[at * 2 + 1])) + left[at]
func update(dt: float) -> void: # every step
	var u: Ent = g.player; if u == null or not u.alive: on = false; return
	if on and (u != who or not drives(u)): on = false
	if mark.is_empty(): return
	if u != who: route()
	t -= dt; far_t += dt; if t > 0: return
	t = .5; var p := here(); var d := p.distance_to(Vector2(mark.x, mark.z))
	if not on and d < {ground = 40.0, heli = 150.0, sea = 400.0}.get(u.dom, 600.0): g.hud.msg("You are at the marker"); clear(); return
	if left.is_empty(): return
	if on:
		if u.dom == "ground" and u.routed and u.path != path: path = u.path; hard = u.hard; _lengths() # it had to look for another way
		at = mini(u.pi / 2, left.size()); return
	var bd := 1e18; var b := at # the nearest of the next stretches of road
	for i in range(at, mini(at + 40, left.size() - 1)):
		var a := Vector2(path[i * 2], path[i * 2 + 1]); var c := Vector2(path[i * 2 + 2], path[i * 2 + 3]); var e := Geometry2D.get_closest_point_to_segment(p, a, c).distance_squared_to(p); if e < bd: bd = e; b = i + 1
	if bd < 80 * 80: at = b
	elif bd > 500 * 500 and far_t > 8 and at > 0: route() # took another road

# ---------------- autopilot ----------------
func key() -> void: # K
	var u: Ent = g.player; if u == null: return
	if u.in_v != null: # a passenger tells the driver
		if mark.is_empty(): g.hud.msg(g.opt.t("Put a marker on the map first ({M})")); return
		var v := u.in_v; if v.dom == "jet": return
		v.ord = g.tr.order_at(mark.x, mark.z); v.rtb = false; g.pick_goal(v); g.hud.msg("%s takes you to %s" % [v.d.n, mark.n if mark.n != "Marker" else "the marker"]); return
	if u.dom == "jet": g.ops.auto_key(); return
	if on: stop("You drive again"); return
	if not drives(u): g.hud.msg("The autopilot does not steer this one"); return
	if mark.is_empty():
		var b := {}; var bd := 1e18
		if g.S.mode in ["capture", "city"]: for p in g.points: var d := here().distance_to(Vector2(p.x, p.z)); if g.city.ok(p) and p.owner != 0 and d > 150 and d < bd: bd = d; b = p
		if b.is_empty(): g.hud.msg(g.opt.t("Put a marker on the map first ({M})")); return
		put(b.x, b.z)
	if u.dom == "ground" and Map.height(mark.x, mark.z) < .6: g.hud.msg("The marker is in the water", Color(1, .69, .66)); return
	on = true; free = false; _begin(); g.hud.msg("Autopilot: %s, %s" % [mark.n if mark.n != "Marker" else "to the marker", g.hud.km(way())])
func offroad() -> void: # I: by road or straight across country, for the unit or the vehicle you ride in
	var u: Ent = g.player if g.player.in_v == null else g.player.in_v
	if u.dom == "jet": # planes: around the air defence or straight through
		var s: bool = not (g.awy.straight if u.is_player else u.direct); if u.is_player: g.awy.straight = s
		else: u.direct = s
		u.lane.erase("P"); g.hud.msg("Autopilot: straight to the marker, also past enemy missiles" if s else "Autopilot: around the air defence your side knows"); return
	if u.dom != "ground": g.hud.msg("Only ground units use roads, and planes their autopilot"); return
	u.off = not u.off; u.routed = false; u.path = PackedFloat64Array(); route(); if on: _begin()
	g.hud.msg("Autopilot: straight across country" if u.off else "Autopilot: by road")
func _begin() -> void:
	var u: Ent = g.player; route(); was = here(); was_t = 0; u.goal = Map.local(mark.x, mark.z)
	if u.dom != "sea": g.col.goal(u)
	else: var q: Vector2 = g.nav.fit(u, Vector2(mark.x, mark.z)) if g.nav.boat(u) else g.nav.anchor(u, Vector2(mark.x, mark.z)); u.goal = Map.local(q.x, q.y)
	u.path = path; u.hard = hard if u.dom == "ground" else PackedByteArray(); u.pi = 0; u.routed = true; u.stuck = 0; u.last = u.pos
func stop(s := "") -> void:
	on = false; if g.player != null: g.player.goal = Vector3.INF; g.player.path = PackedFloat64Array(); g.player.routed = false
	if s != "": g.hud.msg(s)
func hands(f: float, s: float) -> void: # the player takes the wheel
	if f == 0 and s == 0: free = true
	elif free: stop("You drive again")
func drive(u: Ent, dt: float) -> void: # instead of the keys
	if u.goal == Vector3.INF: _begin()
	var d := Vector3(u.goal.x - u.pos.x, 0, u.goal.z - u.pos.z); var dd := maxf(1, d.length())
	if dd < (16.0 if u.dom == "ground" else 40.0 if u.dom == "heli" or g.nav.boat(u) else 450.0 if u.type == "cv" else 250.0): stop(); mark = {}; path = PackedFloat64Array(); left = PackedFloat64Array(); g.hud.msg("You have arrived")
	if u.dom == "heli":
		var sp := minf(u.d.spd * 1.15, dd * .35) if on else 0.0; var want := d / dd * sp; var alt := maxf(maxf(Map.ghw(u.pos + u.vel * 1.5), Map.ghw(u.pos + u.vel * 5)), Map.ghw(u.pos)) + 110
		u.vel.x += (want.x - u.vel.x) * minf(1, dt * .8); u.vel.z += (want.z - u.vel.z) * minf(1, dt * .8); u.vel.y = clampf((alt - u.pos.y) * .8, -12, 18); if sp > 5: u.yaw += clampf(angle_difference(u.yaw, atan2(d.x, d.z)), -1.2 * dt, 1.2 * dt)
		g.heli_move(u, dt)
	elif u.dom == "sea": g.nav.helm(u, dt, not on)
	else: g.drive(u, dt, not on, 1.0, true)
	if not on: return
	was_t += dt
	if was_t > 25: if here().distance_to(was) < 15: stop("The autopilot finds no way from here, please drive")
	if was_t > 25: was_t = 0; was = here()

# ---------------- the big map in the game ----------------
func open_map(yes: bool) -> void:
	g.hud.big = yes; drag = Vector2.INF; armed = ""; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if yes else Input.MOUSE_MODE_CAPTURED
	if yes and g.player != null: var p := here(); view.x = p.x; view.y = p.y; _hold()
func arm(k: String) -> void: # X, and V on the open map: the next click says where the satellite looks or the strike lands. The same key again: at the crosshair
	if not g.tech.strike_ok(0, k): g.use_ability(k); return
	if g.abil[k] > 0: g.hud.msg("%s: ready in %d s" % [g.tech.STRIKES[k], ceili(g.abil[k])]); return
	if armed == k: open_map(false); g.use_ability(k); return
	if not g.hud.big: open_map(true); view.z = maxf(view.z, 160000.0); _hold()
	armed = k
func _strike(w: Vector2) -> void:
	var k := armed; armed = ""; var keep: Vector3 = g.aim; g.aim = Map.local(w.x, w.y, maxf(0, Map.height(clampf(w.x, -Map.hx, Map.hx), clampf(w.y, -Map.hz, Map.hs)))); g.use_ability(k); g.aim = keep
func foot() -> String: # the line under the big map
	if armed != "": return "%s: <click> where · {%s} again: at the crosshair · <right click>: stop" % [g.tech.STRIKES[armed], armed.to_upper()]
	return g.hud.km(view.z) + " wide · <click> marker · <right click> remove it · <Alt + right click> details of an enemy or a defence · <wheel> zoom · {X} satellite · {K} go there · {M} close"
func frame() -> Rect2: var S: Vector2 = g.hud.size; var s := minf(S.x, S.y) - 60; return Rect2((S - Vector2(s, s)) / 2, Vector2(s, s))
func _hold() -> void: view.z = clampf(view.z, g.sat.LEAST, Map.full); var c := Map.hold(Vector2(view.x, view.y), view.z, view.z); view.x = c.x; view.y = c.y
func ground_at(p: Vector2) -> Vector2: var r := frame(); return Vector2(view.x, view.y) + (p - r.get_center()) * view.z / r.size.x
func map_input(e: InputEvent) -> bool: # true: it was for the map
	if e is InputEventMouseMotion:
		mouse = e.position
		if drag != Vector2.INF:
			if e.position.distance_to(drag) > 6: moved = true
			if moved: var k := view.z / frame().size.x; view.x -= (e.position.x - drag.x) * k; view.y -= (e.position.y - drag.y) * k; drag = e.position; _hold()
		return true
	if not e is InputEventMouseButton: return false
	var inside := frame().has_point(e.position)
	if e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: drag = e.position if inside else Vector2.INF; moved = false
		else:
			if drag != Vector2.INF and not moved: _click(e.position)
			drag = Vector2.INF
	elif not e.pressed: return true
	elif e.button_index == MOUSE_BUTTON_RIGHT and e.alt_pressed: # details of an enemy or of our own
		if inside and not g.hud.intel.open(g.cmd._near_world(ground_at(e.position), g.hud.intel.seen, 9 * view.z / frame().size.x)): g.hud.intel.close()
	elif e.button_index == MOUSE_BUTTON_RIGHT:
		if armed != "": armed = ""
		else: drop()
	elif inside and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var p := ground_at(e.position); view.z = g.sat.zoom(view.z, e.button_index == MOUSE_BUTTON_WHEEL_UP, 1e9); _hold(); var q := ground_at(e.position); view.x += p.x - q.x; view.y += p.y - q.y; _hold()
	return true
func foe_at(p: Vector2) -> Ent:
	if g.state != "play" or g.player == null or not g.player.alive: return null
	var w := ground_at(p); var bd: float = 9 * view.z / frame().size.x; var b: Ent = null
	var kam: bool = g.player.kin in ["kam", "crz"] # a drone truck picks buildings as well
	for e in g.live: if (e.unit or kam) and g.pil.can_pin(e) and not g.drn.small(e): var d := w.distance_to(Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz)); if d < bd: bd = d; b = e
	return b
func _click(p: Vector2) -> void: # a click close to a flag, a base or a temple means that place
	if armed != "": _strike(ground_at(p)); return
	var hit := foe_at(p); if hit != null: g.pil.take(hit); return # a spotted enemy: lock it, for missiles, rockets and kamikaze drones (these also take a building)
	var w := ground_at(p); var bd := 14 * view.z / frame().size.x; var b := {x = clampf(w.x, -Map.hx, Map.hx), z = clampf(w.y, -Map.hz, Map.hs)}
	for q in g.points + g.sites[0] + g.sites[1]: var d := w.distance_to(Vector2(q.x, q.z)); if d < bd: bd = d; b = q
	for A in Map.meta.TEMPLES: var s: Vector2 = g.world.temple.spot(A); if w.distance_to(s) < bd: bd = w.distance_to(s); b = {x = s.x, z = s.y}
	put(b.x, b.z)
func draw_map(o: CanvasItem, r: Rect2, P: Callable) -> void: # route and marker, on every map
	g.art.draw_map(o, r, P); var me: Ent = g.player; var px: float = (P.call(1000.0, 0.0) - P.call(0.0, 0.0)).x / 1000
	if me != null and me.alive and g.state == "play" and me.kin == "kam": var c0: Vector2 = P.call(me.pos.x + Map.ox, me.pos.z + Map.oz); g.hud._ring(o, r, c0, me.w[0].rng * px, YEL); var top := c0 - Vector2(0, me.w[0].rng * px + 6); if r.grow(-20).has_point(top): g.hud.tx(top, "drones reach %s" % g.hud.km(me.w[0].rng), 13, YEL, HORIZONTAL_ALIGNMENT_CENTER, 200, o)
	if armed != "" and g.hud.big and r.size.x > 300 and mouse != Vector2.INF: var m: Vector2 = mouse - g.hud.mm.position; g.hud._ring(o, r, m, (g.scan_r() if armed == "x" else 700.0) * px, Color(.5, .9, 1)); o.draw_circle(m, 3, Color(.5, .9, 1))
	var e: Ent = g.pil.pin
	if e != null and g.pil.can_pin(e): # the locked enemy, and the place a kamikaze drone would fly to
		var q: Vector2 = P.call(e.pos.x + Map.ox, e.pos.z + Map.oz); if r.has_point(q): o.draw_rect(Rect2(q - Vector2(9, 9), Vector2(18, 18)), Color(1, .25, .2), false, 2.5)
		if g.player != null and g.player.kin == "kam" and e.cls != "air":
			var a: Vector3 = g.pil.drone_aim(g.player, Vector3.ZERO)[0]; var c1: Vector2 = P.call(a.x + Map.ox, a.z + Map.oz)
			if r.has_point(c1): for s in [Vector2(6, 6), Vector2(6, -6)]: o.draw_line(c1 - s, c1 + s, YEL, 2.5, true)
	if mark.is_empty(): return
	var c: Vector2 = P.call(mark.x, mark.z)
	if g.player != null and g.player.alive:
		var p := here(); var L := PackedVector2Array([P.call(p.x, p.y)])
		for i in range(at, left.size()): var q: Vector2 = P.call(path[i * 2], path[i * 2 + 1]); if q.distance_squared_to(L[-1]) > 6: L.append(q)
		if L.size() == 1 or L[-1].distance_squared_to(c) > 1: L.append(c)
		for q in Geometry2D.intersect_polyline_with_polygon(L, PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)])): if q.size() > 1: o.draw_polyline(q, Color(0, 0, 0, .55), 4.5); o.draw_polyline(q, YEL, 2.2, true)
	if r.has_point(c): pin(o, c, 9)
	else: # which way it is, on the edge of the map
		var m := r.get_center(); var q := c - m; var k := maxf(absf(q.x) / (r.size.x / 2 - 9), absf(q.y) / (r.size.y / 2 - 9)); if k > 0: diamond(o, m + q / k, 6)
func pin(o: CanvasItem, c: Vector2, s: float) -> void: # its tip is on the place
	var L := PackedVector2Array([c]); for i in 13: L.append(c + Vector2(0, -s * 1.7) + Vector2.from_angle(PI * .86 + i * PI * 1.28 / 12) * s)
	o.draw_colored_polygon(L, YEL); L.append(c); o.draw_polyline(L, Color(0, 0, 0, .8), 1.5, true); o.draw_circle(c + Vector2(0, -s * 1.7), s * .4, Color(.1, .1, .06))
func diamond(o: CanvasItem, c: Vector2, s: float, col := YEL) -> void: var L := PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0)]); o.draw_colored_polygon(L, col); L.append(L[0]); o.draw_polyline(L, Color(0, 0, 0, .8), 1.2, true)

# ---------------- compass and signs in the 3D view ----------------
func bearing(x: float, z: float) -> float: return fposmod(rad_to_deg(atan2(x, -z)), 360) # of a direction: north is -z, east +x
func targets() -> Array: # the places the player may want to go to: [direction and distance from the player, place, colour, important], nearest first
	var p := here(); var A := []
	if g.S.mode == "destroy": for s in g.sites[1]: if s.structs.any(func(e): return e.alive and not e.aux): A.append([Vector2(s.x, s.z) - p, s, g.TEAMCSS[1], true])
	for q in g.points: if g.city.ok(q): A.append([Vector2(q.x, q.z) - p, q, g.TEAMCSS[q.owner] if q.owner >= 0 else Color(.85, .87, .84), g.S.mode in ["capture", "city"] and q.owner != 0])
	A.sort_custom(func(a, b): return a[0].length_squared() < b[0].length_squared()); var n := 0
	for a in A: if a[3]: n += 1; a[3] = n <= 3
	return A.filter(func(a): return a[3] or a[0].length() < 25000 or (not mark.is_empty() and Vector2(a[1].x - mark.x, a[1].z - mark.z).length() < 50))
func compass(h, mid: float, y: float, A: Array) -> void:
	var f: Vector3 = g.cam_dir; var b := bearing(f.x, f.z); var w := 460.0; var k := w / WIDE; h.draw_style_box(h._sb(Color(.055, .08, .06, .62), 6), Rect2(mid - w / 2 - 6, y, w + 12, 34)); var i := ceili((b - WIDE / 2) / 5) * 5
	while i <= b + WIDE / 2:
		var x: float = mid + (i - b) * k; var d := posmod(i, 360); var a := clampf((w / 2 - absf(x - mid)) / 50, .15, 1)
		if d % 15 == 0 and absf(x - mid) > 24:
			var s: String = NAMES.get(d, str(d)); h.draw_line(Vector2(x, y + 27), Vector2(x, y + 33), Color(1, 1, 1, .8 * a), 1.6); if absf(x - mid) < w / 2 - 12: h.tx(Vector2(x, y + 21), s, 17 if NAMES.has(d) else 13, Color(h.INK if NAMES.has(d) else h.DIM, a), HORIZONTAL_ALIGNMENT_CENTER, 60)
		elif d % 15 != 0: h.draw_line(Vector2(x, y + 30), Vector2(x, y + 33), Color(1, 1, 1, .4 * a), 1.2)
		i += 5
	h.draw_rect(Rect2(mid - 21, y + 3, 42, 22), Color(0, 0, 0, .55)); h.tx(Vector2(mid, y + 20), "%03d" % (roundi(b) % 360), 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60); h.draw_line(Vector2(mid, y + 26), Vector2(mid, y + 34), Color.WHITE, 2)
	var put_ := func(dir: Vector2, edge: bool) -> float: var x := angle_difference(deg_to_rad(b), deg_to_rad(bearing(dir.x, dir.y))) * 180 / PI * k; return mid + clampf(x, -w / 2, w / 2) if edge or absf(x) <= w / 2 else INF
	var u: Ent = g.player; if u.dom != "jet" and u.kin != "inf": var x: float = put_.call(Vector2(sin(u.yaw), cos(u.yaw)), false); if x != INF: h.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 36), Vector2(x + 5, y + 43), Vector2(x - 5, y + 43)]), Color(1, 1, 1, .85)) # where the hull points
	for q in A: var x: float = put_.call(q[0], false); if x != INF: h.draw_circle(Vector2(x, y + 35), 5, Color(0, 0, 0, .8)); h.draw_circle(Vector2(x, y + 35), 3.8, q[2])
	for p in g.projs: if p.tgt == u: var c: Vector3 = p.pos - u.pos; var x: float = put_.call(Vector2(c.x, c.z), true); h.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 36), Vector2(x + 4.5, y + 22), Vector2(x - 4.5, y + 22)]), Color(1, .23, .19))
	if not mark.is_empty(): diamond(h, Vector2(put_.call(Vector2(mark.x, mark.z) - here(), true), y + 35), 7)
func mins(s: float) -> String: return "under a minute" if s < 60 else "%d min" % roundi(s / 60) if s < 5400 else "%.1f hours" % (s / 3600)
func line() -> String: # under the compass
	if mark.is_empty(): return ""
	var w := way(); var u: Ent = g.player if g.player.in_v == null else g.player.in_v; var sp := Vector2(u.vel.x, u.vel.z).length(); var s: String = "%s%s · %s" % ["AUTOPILOT to " if on else "", mark.n, g.hud.km(w)] + (" by road" if at < left.size() else " off-road" if u.off and u.dom == "ground" else "") + (" · " + mins(w / sp) if sp > 2 else "")
	var turn: String = g.opt.t(" · {I} by road" if u.off else " · {I} off-road") if u.dom == "ground" else ""
	if on: return s + g.opt.t(" · {W} {A} {S} {D} takes over") + turn
	return s + (g.opt.t(" · {K} autopilot") + turn if drives(g.player) or (g.player.in_v != null and u.dom != "jet") else "")
var edges := [] # signs already at the side of the screen
func _sign(h, w: Vector3, title: String, col: Color, d: float, edge: bool, draw: Callable) -> void: # a sign over a place; edge: at the side of the screen when it is out of view
	var S: Vector2 = h.size; var mid := S / 2; var c: Vector2 = h.proj(w); var lo := Vector2(40, 170); var hi := S - Vector2(40, 200); var out := false; var dir := Vector2.ZERO
	if c == Vector2.INF or not Rect2(lo, hi - lo).has_point(c):
		if c != Vector2.INF and Rect2(Vector2.ZERO, S).has_point(c): c = c.clamp(lo, hi)
		elif not edge: return
		else:
			var v: Vector3 = g.cam.global_basis.inverse() * (w - g.cam.position); var q := Vector2(v.x, -v.y); if v.z > 0: q.y = absf(q.y) + absf(v.z) * .2 # behind: at the bottom
			if q.length() < .001: q = Vector2(0, 1)
			q = q.normalized(); var r := (hi - lo) / 2; c = (lo + hi) / 2 + q * minf(r.x / maxf(.001, absf(q.x)), r.y / maxf(.001, absf(q.y))); out = true
			dir = q
	if out: # more than one on the same side: above each other
		for q in edges: if absf(q.x - c.x) < 110 and absf(q.y - c.y) < 62: c.y = q.y - 62
		edges.append(c)
	var a := .35 if c.distance_to(mid) < 70 else .95 if d < 12000 or edge else .7; draw.call(c, a); if out: var n := dir.orthogonal(); h.draw_polyline(PackedVector2Array([c + dir * 17 + n * 8, c + dir * 25, c + dir * 17 - n * 8]), col, 3, true) # not a filled triangle, those are missiles
	var box := Rect2(c.x - 62, c.y + 12, 124, 32); if h.labels.any(func(r): return r.intersects(box)): return
	h.labels.append(box); h.tx(c + Vector2(0, 28), title, 15, Color(col.lightened(.45), a), HORIZONTAL_ALIGNMENT_CENTER, 260); h.tx(c + Vector2(0, 43), h.km(d), 13, Color(h.INK, a), HORIZONTAL_ALIGNMENT_CENTER, 120)
func signs(h, A: Array) -> void: # hud.marks() must have run: names do not cover each other
	edges = []; var same := func(p: Dictionary) -> bool: return not mark.is_empty() and Vector2(p.x - mark.x, p.z - mark.z).length() < 50
	if not mark.is_empty() and not A.any(func(q): return same.call(q[1])): var w: Vector3 = Map.local(mark.x, mark.z); w.y = maxf(0, Map.ghw(w)) + 6; var d := here().distance_to(Vector2(mark.x, mark.z)); _sign(h, w, mark.n, YEL, d, true, func(c, _a): pin(h, c + Vector2(0, 8), 10))
	for q in A:
		var p: Dictionary = q[1]; var d: float = q[0].length(); var to: bool = same.call(p); if d < 60: continue
		var w: Vector3 = Map.local(p.x, p.z); w.y = maxf(0, Map.ghw(w)) + 24; var col: Color = q[2]
		_sign(h, w, p.n, col, d, q[3] or to, func(c, a):
			if to: pin(h, c + Vector2(0, -13), 8)
			h.draw_circle(c, 12.5, Color(0, 0, 0, .55 * a))
			if p.has("owner"):
				h.draw_arc(c, 11, 0, TAU, 32, Color(col, .35 * a), 3, true); h.draw_arc(c, 11, -PI / 2, -PI / 2 + TAU * absf(p.prog), 32, Color(g.TEAMCSS[0 if p.prog > 0 else 1], a), 3, true)
				h.draw_line(c + Vector2(-3, -6), c + Vector2(-3, 7), Color(1, 1, 1, a), 1.6); h.draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -6), c + Vector2(6, -2.5), c + Vector2(-2, 1)]), Color(col.lightened(.3), a))
			else: h.draw_arc(c, 11, 0, TAU, 32, Color(col, a), 2.5, true); h.draw_rect(Rect2(c - Vector2(5, 3), Vector2(10, 7)), Color(col.lightened(.3), a)))
