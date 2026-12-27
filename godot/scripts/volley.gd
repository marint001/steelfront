extends RefCounted
# Shells that land together (g.vol, MRSI): a modern howitzer fires its first shell on a high arc and each later one lower and with a weaker charge, so that up
# to MOST of them come down at the same moment. Only at what stands still, and only howitzers of generation 1. The miss of each shell is the same as always.
# By themselves guns do it once for every target (`once`): after the first hits nobody is surprised any more, and the crew corrects better shell by shell.
# Ent.vol = {x, y, z: the target, gx, gz: the gun, world metres; e: the enemy there, n: shells, k: fired, land: when they come down, hand: the player started it}
const MOST := 4
const STEEP := 2.5    # tangent of the highest barrel, 68 degrees
const SPARE := .4     # seconds on top, because steps of the game are not all the same length
const AWAY := 60.0; const SHIFT := 5.0 # metres the target, or the gun, may move
const AGAIN := 90.0   # seconds after the hits until a gun does it again by itself at the same target
var g; var on := true # on: the player's own gun, key Z in the artillery sight
func fits(u: Ent, w: Dictionary) -> bool: return u != null and u.type == "spg" and u.gen == 1 and not w.is_empty() and w.k == "shell" and w.indirect and not w.smart and not w.mort
func still(e: Ent) -> bool: return e == null or e.alive and (not e.unit or e.cls != "air" and absf(e.speed) < 1.0 and e.vel.length_squared() < 1.0)
func pace(u: Ent, w: Dictionary) -> float: return w.rof * (1.0 if u.is_player else g.DF.rof) + .1 # seconds from shell to shell
func times(w: Dictionary, a: Vector3, b: Vector3) -> Vector2: # shortest and longest flight from a to b in seconds; zero when it does not reach
	var d := Vector2(b.x - a.x, b.z - a.z).length(); var h := b.y - a.y; var B: float = w.spd * w.spd - w.g * h; var q: float = B * B - w.g * w.g * (d * d + h * h)
	if q <= 0: return Vector2.ZERO
	var lo := sqrt(2 * (B - sqrt(q))) / float(w.g); return Vector2(lo, maxf(lo, minf(sqrt(2 * (B + sqrt(q))) / w.g, sqrt(maxf(0, 2 * (STEEP * d - h) / w.g)))))
func most(u: Ent, w: Dictionary, p: Vector3, want := MOST) -> int: # how many shells can land together there
	var T := times(w, u.center(), p); return 0 if T == Vector2.ZERO else clampi(1 + int((T.y - T.x - SPARE) / pace(u, w)), 1, mini(want, MOST))
func wait(u: Ent, w: Dictionary, p: Vector3, n: int) -> float: return times(w, u.center(), p).x + (n - 1) * pace(u, w) + SPARE # seconds from the first shell to the hits
func same(u: Ent, p: Vector3, e: Ent) -> bool: # is this the target of the volley it has begun?
	var q: Dictionary = u.vol; return not q.is_empty() and q.e == e and Vector2(p.x + Map.ox - q.x, p.z + Map.oz - q.z).length() < AWAY and Vector2(u.pos.x + Map.ox - q.gx, u.pos.z + Map.oz - q.gz).length() < SHIFT
func busy(u: Ent) -> bool: return not u.vol.is_empty() and u.vol.k < u.vol.n and g.match_t < u.vol.land
func next(u: Ent, w: Dictionary, p: Vector3, e: Ent, want := MOST, once := true) -> float: # how long the shell that leaves now has to fly, 0 = fire as usual. p: the exact place, without an error in it
	if not fits(u, w) or not still(e) or absf(u.speed) > 1.0: u.vol = {}; return 0.0
	var T := times(w, u.center(), p); if T == Vector2.ZERO: return 0.0
	if same(u, p, e):
		var q: Dictionary = u.vol; var left: float = q.land - g.match_t
		if q.k < q.n and left > T.x - 1.0: return clampf(left, T.x, T.y)
		if once and g.match_t < q.land + AGAIN: return 0.0
	var n := most(u, w, p, want); if n < 2: return 0.0
	var t := minf(wait(u, w, p, n), T.y); u.vol = {x = p.x + Map.ox, y = p.y, z = p.z + Map.oz, gx = u.pos.x + Map.ox, gz = u.pos.z + Map.oz, e = e, n = n, k = 0, land = g.match_t + t, hand = false}; return t
func throw(a: Vector3, b: Vector3, w: Dictionary, t: float, miss: Vector3) -> Vector3: # the speed that brings a shell from a to b in t seconds. miss: what the gun shakes by (m/s), it moves the hit as far as on the usual low arc
	var d := Vector3(b.x - a.x, 0, b.z - a.z); var lo := times(w, a, b).x
	if lo > 0: var up: float = (b.y - a.y) / lo + w.g * lo / 2; b += (Vector3(miss.x, 0, miss.z) + d / lo / maxf(20, up) * miss.y) * lo
	return Vector3((b.x - a.x) / t, (b.y - a.y) / t + w.g * t / 2, (b.z - a.z) / t)
func fired(u: Ent) -> void: if not u.vol.is_empty(): u.vol.k += 1
func begin(u: Ent, i: int, p: Vector3, e: Ent) -> bool: # the player pulls the trigger once, update() fires the rest
	var t := next(u, u.w[i], p, e, MOST, false); if t <= 0 or u.vol.k > 0: return false
	if not g.fire(u, i, p, null, {}, t): u.vol = {}; return false
	u.vol.hand = true; u.vol.i = i; g.hud.msg("%d shells, all land in %d s. Stand still" % [u.vol.n, ceili(t)]); return true
func update() -> void:
	var u: Ent = g.player; if u == null or not u.alive or not busy(u) or not u.vol.hand: return
	var q: Dictionary = u.vol; var p := Map.local(q.x, q.z, q.y)
	if absf(u.speed) > 1.0 or not still(q.e): u.vol = {}; g.hud.msg("You moved: no more shells for this target" if absf(u.speed) > 1.0 else "The target is moving or gone: no more shells"); return
	if not g.ready_w(u, q.i): return
	var t := next(u, u.w[q.i], p, q.e, MOST, false); if t <= 0 or q.k == 0 or not is_same(q, u.vol): return
	g.spt.aid(u, p, q.e); g.fire(u, q.i, p, null, {}, t)
func toggle() -> void:
	if not g.art.works() or not fits(g.player, g.art.gun(g.player, 0)): g.hud.msg("Only for modern howitzers, in the artillery sight"); return
	on = not on; g.hud.msg("Shells land together: up to %d, on a target that stands still" % MOST if on else "One shell after the other")
func ready(u: Ent, e: Ent) -> bool: return on and fits(u, g.art.gun(u, 0)) and still(e) and absf(u.speed) <= 1.0
func pitch(u: Ent, low: float) -> float: # the barrel comes down from shell to shell. low: where it points for a usual shot
	if u.type != "spg" or u.gen != 1: return low
	var t := 0.0; var p := Vector3.INF
	if busy(u): t = u.vol.land - g.match_t; p = Map.local(u.vol.x, u.vol.z, u.vol.y)
	elif u.is_player and g.art.ready(0) and g.art.pt != Vector3.INF and ready(u, g.art.tgt):
		p = g.art.pt; var n := most(u, u.w[0], p); if n > 1: t = wait(u, u.w[0], p, n)
	if t < 1.0: return low
	var a := u.center(); return maxf(low, atan2((p.y - a.y) / t + u.w[0].g * t / 2, Vector2(p.x - a.x, p.z - a.z).length() / t))
func line(u: Ent, p: Vector3, e: Ent) -> String: # for the artillery sight, "" for other guns
	var w: Dictionary = g.art.gun(u, 0); if not fits(u, w): return ""
	if busy(u): return "%d of %d shells fired, all land in %d s" % [u.vol.k, u.vol.n, ceili(u.vol.land - g.match_t)]
	if not on: return g.opt.t("{Z}: several shells that land together")
	if not still(e): return "The target moves: one shell after the other"
	var n := most(u, w, p); return "Too far for shells that land together" if n < 2 else g.opt.t("%d shells land together after %d s · {Z}: one after the other" % [n, ceili(wait(u, w, p, n))])
