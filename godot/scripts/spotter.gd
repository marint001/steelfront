extends RefCounted
# Fire correction (g.spt): whoever watches the target makes howitzers, mortars, tanks that shoot over hills and unguided rockets more accurate, for both sides
# and for the player. The table is the share of the normal miss that is left at the first, the second, and the third and every later salvo; it applies to all
# of the miss, the error of the aim and the spread of the gun. The best observer counts. He has to see the target really: distance, hills, jammers, fog.
# A salvo counts as seen when its first round has landed. When the target drives away, the gun moves, or nobody sees it any more, it starts again.
const NONE := []; const BEST := [.5, .35, .25]; const MAST := [.6, .45, .35]; const EYES := [.75, .6, .5]
const AWAY := 60.0; const SHIFT := 30.0 # metres the target, or the gun, may move
const SEEN := 2.0     # seconds after the first round of a salvo has landed until the gun has the correction
const EVERY := .5     # seconds between two looks
const PLACE := 3000.0 # metres; so far a unit on the ground watches a place where nobody stands
const FORGET := 150.0 # seconds without a shot after which a gun forgets the target
var g; var by := [[], []]; var guns := {}; var t := 0.0 # guns: those that have a correction now; by: everybody of a side who can watch, the best ones first
func clear() -> void: by = [[], []]; guns = {}; t = 0.0
func table(o: Ent) -> Array: # THE place that says who corrects fire, and how well; [] for nobody. Drones are known by what they are, so a new spy drone needs nothing here
	if not o.alive or o.in_v != null or not o.fall.is_empty(): return NONE
	if o.dom == "drone" or o.d.has("orbit"): return BEST if not o.gnd and not o.d.has("radar") and o.wp.get("dmg", 0.0) <= 0 and o.wp.get("grp", "") != "hunter" and o.d.get("sight", 0.0) > 0 else NONE # spy drones of any size and quadcopters; not those that attack, and no radar aircraft
	if o.d.has("eyes"): return BEST # scouts
	if o.type == "wtow": return MAST if not o.out else NONE
	return EYES if o.unit and o.dom in ["ground", "heli"] else NONE
func sees(o: Ent, p: Vector3, e: Ent) -> bool: # does he see the enemy, or the place when e is null? The same distances as in _spot (game.gd)
	var c := e.center() if e != null else p; var d2 := o.pos.distance_squared_to(c); var r: float; var hide: float = 1.0 if e == null or not e.unit else e.stealth * g.scp.veil(e)
	if o.dom == "drone" or o.d.has("orbit"):
		if o.jam > 0: return false
		r = (g.drn.sight(o, e) if e != null and e.unit else o.d.sight) * hide; if o.pos.y > Map.ghw(o.pos) + 60: return d2 < r * r
	elif o.type == "wtow": return g.eye_.tower(o, e) if e != null and e.unit else d2 < pow(g.eye_.TOWER.soft, 2) and Map.los(o.pos + Vector3(0, g.eye_.TALL, 0), c + Vector3(0, 2, 0))
	else: r = (6000.0 if o.dom == "heli" else 15000.0 if e != null and e.cls == "ship" else 1800.0 if e != null and e.cls == "soft" else PLACE) * o.d.get("eyes", 1.0) * hide
	return d2 < r * r and Map.los(o.center() + Vector3(0, 2.5, 0), c + Vector3(0, 1.2 if e != null else 2.0, 0))
func watcher(tm: int, p: Vector3, e: Ent = null) -> Ent: # the best one who sees it, null for nobody
	for o in by[tm]: if o.alive and sees(o, p, e): return o
	return null
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = EVERY; by = [[], []]; for o in g.live: if not table(o).is_empty(): by[o.team].append(o)
	for i in 2: by[i].sort_custom(func(a, b): return table(a)[0] < table(b)[0])
	for u in guns.keys(): # also while they load
		var q: Dictionary = u.cor
		if not u.alive or q.is_empty() or g.match_t - q.at > FORGET or (q.e != null and not q.e.alive): u.cor = {}; guns.erase(u); continue
		var at: float = q.at; aid(u, q.e.center() if q.e != null else Map.local(q.x, q.z, q.y), q.e); u.cor.at = at

# ---------------- one gun: Ent.cor {x, z: the target, gx, gz: the gun, world metres; e, n: salvo, land: when the first round of it is down, by: observer, ts} ----------------
func aid(u: Ent, p: Vector3, e: Ent = null) -> float: # what is left of the miss when u fires at p now (e: the enemy there). Ask with the exact place, not with one that has an error in it
	var c := e.pos if e != null else p; var x := c.x + Map.ox; var z := c.z + Map.oz; var gx := u.pos.x + Map.ox; var gz := u.pos.z + Map.oz; var q: Dictionary = u.cor
	if q.is_empty() or q.e != e or Vector2(x - q.x, z - q.z).length() > AWAY or Vector2(gx - q.gx, gz - q.gz).length() > SHIFT: q = {x = x, y = p.y, z = z, gx = gx, gz = gz, e = e, n = 0, land = INF, by = null, ts = -1.0, at = 0.0}; u.cor = q; guns[u] = 1
	q.at = g.match_t
	if g.match_t >= q.ts:
		q.ts = g.match_t + EVERY; if q.by == null or not q.by.alive or table(q.by) != BEST or not sees(q.by, p, e): q.by = watcher(u.team, p, e)
	if q.by == null: q.n = 0; q.land = INF; return 1.0
	if g.match_t >= q.land: q.n = mini(2, q.n + 1); q.land = INF
	var T := table(q.by); return T[q.n] if not T.is_empty() else 1.0
func now(u: Ent, p: Vector3, e: Ent = null) -> float: # for the shot itself: the share of the aim it was just asked for
	if not u.cor.is_empty() and u.cor.at >= g.match_t - .02: var T := table(u.cor.by) if u.cor.by != null else NONE; return T[u.cor.n] if not T.is_empty() else 1.0
	return aid(u, p, e)
func shot(u: Ent, w: Dictionary, p: Vector3, tm := 0.0) -> void: # a round has left: the salvo counts when it is down. tm: how long it flies, when that is known
	if u.cor.is_empty() or u.cor.land < INF or u.cor.by == null: return
	var fl: float = tm if tm > 0 else g.lob(u.pos, p, w)[2] if w.mort else g.art.solve(w, u.center(), p).t if w.ballistic else Vector2(p.x - u.pos.x, p.z - u.pos.z).length() / maxf(1, w.spd * cos(g.ballistic(u.center(), p, w.spd, w.g)[1]))
	u.cor.land = g.match_t + fl + SEEN
func line(u: Ent, p: Vector3, e: Ent) -> String: # for the artillery sight
	var s := aid(u, p, e); var o: Ent = u.cor.by; return "No fire correction: nobody of yours watches the target" if o == null else "Fire correction by %s, salvo %d: %d%% of the spread is left" % [o.d.n, u.cor.n + 1, roundi(s * 100)]
