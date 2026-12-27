extends RefCounted
# How soldiers fight (g.sqd). A soldier with something that works against the enemy stops and uses it. When it does not reach that far he goes closer: anti-tank
# rockets of the Cold War reach 400 m, a tank shoots at 1.6 km. Standing still helps: a soldier who neither moves nor fires is seen from only half as far.
# Trucks and carriers let their soldiers out when they meet the enemy on the ground (also while they escort something, and then only for that), and those go for him, also under Strict: it is self-defence.
# The order for that has `hunt` (until when) and `orig` (the order it interrupts, given back afterwards). It never replaces an order to hold.
const STILL := .55        # how far away a soldier who stands still is seen, 1 = normal
const HUNT := 1300.0      # metres a soldier goes for an enemy by himself
const CONTACT := 1200.0   # metres to the enemy at which a carrier unloads, or where its soldiers can already shoot
const RIFLE := 220.0      # metres at which he stops with a rifle
const LONG := 150.0       # seconds until he gives up
const OUT := 7.0          # seconds before a missile arrives at which soldiers jump out of a truck or carrier
const JUMP := 3.5         # and out of a helicopter or transport plane that has no flares left
const CALM := 4.0         # seconds without a missile after which they get in again
var outs := []            # who jumped out of what: {v, L, t = when the last missile was seen, up = they are getting in again}
var g
func plain(u: Ent) -> bool: return u.kin == "inf" and not u.type in ["snip", "scout"] and not u.is_player
func waste(u: Ent, w: Dictionary, e: Ent) -> bool: return w.k == "missile" and e.kin == "inf" and (u.kin == "inf" or u.unit and w.lock == "ground") # no guided missile for a soldier: guns and rockets for him, missiles for vehicles and buildings
func fits(u: Ent, w: Dictionary, e: Ent) -> bool: return w.k != "drone" and g.can_hit(w, e) and not waste(u, w, e)
func can(u: Ent, e: Ent) -> bool: # does he carry anything against it, whatever the distance?
	for w in u.w: if fits(u, w, e): return true
	return false
func reach(u: Ent, e: Ent) -> float: # the longest range of what works against it
	var r := 0.0; for w in u.w: if fits(u, w, e): r = maxf(r, g.ai_range(u, w))
	return r
func stands(u: Ent, t: Ent, i: int, d: float) -> bool: # stop and fire?
	if u.type == "snip": return d < 1000
	if d < RIFLE: return true
	if u.w[i].k == "bullet" and u.ord.has("hunt"): return false # he fires on the way and goes on until his rifle is good for something
	return t.unit and t.cls != "air" and u.los and u.w[i].k != "drone" and not (u.type == "scout" and u.ord.is_empty()) and (u.ord.is_empty() or u.ord.has("hunt") or u.ord.tgt == t or u.ord.done >= 0 or u.ord.pat > 0 or d < g.ai_range(u, u.w[i]) * .8)
func think(u: Ent) -> void: # every half second, after it has looked for a target
	var o := u.ord
	if o.has("hunt"):
		var e: Ent = o.tgt; if e == null or not e.alive or e.in_v != null or g.match_t > o.hunt or not g.drn.known(e, u.team): _back(u)
		return
	if not plain(u) or u.tgt != null or u.in_v != null or u.ride != null or not u.fall.is_empty() or u.job.has("seat"): return
	if o.is_empty() and g.autonomy(u.team) == 0 or not o.is_empty() and (o.keep or o.esc != null or o.tgt != null or o.has("board") or o.ret or (o.done < 0 and o.pat == 0)): return
	var b: Ent = null; var bd := HUNT
	for e: Ent in g.around(1 - u.team, u.pos, HUNT):
		if not e.unit or not e.alive or e.in_v != null or not e.dom == "ground" or e.type == "tel": continue
		var d: float = e.pos.distance_to(u.pos); if d < bd and g.drn.known(e, u.team) and can(u, e) and not g.city.shut(u, e.pos): bd = d; b = e
	if b != null: hunt(u, b)
# ---- a guided missile is coming: everybody out ----
func bail() -> void: # every step
	if g.projs.is_empty() and outs.is_empty(): return
	for p in g.projs:
		var v = p.tgt; if v == null or p.gone or p.team == v.team or not v.unit or not v.alive or not (p.w.k == "missile" or p.w.smart): continue
		for q in outs: if q.v == v: q.t = g.match_t
		if v.cargo.is_empty(): continue
		var s: float = v.pos.distance_to(p.pos) / maxf(60, p.vel.length()); var low: bool = v.dom == "ground" or v.gnd or v.dom == "heli" and g.tr.can_unload(v)
		if low and s < OUT and (v.dom == "ground" or not v.is_player): _out(v)
		elif not low and v.dom in ["heli", "jet"] and s < JUMP and (v.flares <= 0 or v.flare_cd > 0 and s < 1.5): _jump(v)
	for q in outs.duplicate(): _again(q)
func _tell(v: Ent, s: String, me: bool) -> void:
	if v.team != 0: return
	g.hud.feed(s, 0, "", 0, ""); g.evt.note("land", s, g.evt.at(v.pos))
	if me: g.cam_yaw = g.player.yaw; g.cam_pitch = -.25; g.tr.say("Missile! You jumped out")
func _count(n: int) -> String: return "1 soldier" if n == 1 else "%d soldiers" % n
func _out(v: Ent) -> void: # to both sides, away from the vehicle; those who find no room stay inside
	var L := []; var C: Array = v.cargo.filter(func(u): return u.kin == "inf"); var back: Dictionary = {} if v.is_player or v.ord.is_empty() or v.ord.get("lift", false) else v.ord; var me := false; if C.is_empty(): return
	for k in C.size():
		var u: Ent = C[k]; if not g.tr.leave(u, k, C.size()): continue
		if u.is_player: me = true; continue
		var a: float = v.yaw + (PI / 2 if k % 2 == 0 else -PI / 2) + randf_range(-.5, .5); var to: Vector3 = v.pos + Vector3(sin(a), 0, cos(a)) * randf_range(28, 40)
		u.ord = g.tr.order_at(to.x + Map.ox, to.z + Map.oz); u.ord.stay = true; u.ord.back = _same(back); g.pick_goal(u); L.append(u)
	if not L.is_empty() or me: outs.append({v = v, L = L, t = g.match_t, up = false}); _tell(v, "%s: missile coming, %s out" % [v.d.n, _count(L.size() + int(me))], me)
func _same(o: Dictionary) -> Dictionary: # the way of the vehicle, for somebody on foot
	if o.is_empty() or o.get("esc") != null: return {}
	var n: Dictionary = g.tr.order_at(o.x, o.z, o.tgt); n.stay = o.stay; return n
func _jump(v: Ent) -> void: # by parachute, or not at all when they would come down in the water
	if Map.gh(v.pos) <= .3 or g.haul.agl(v) < 25: return
	var n := 0; var me := false
	for u in v.cargo.duplicate():
		if u.kin != "inf": continue
		g.haul.drop(u); u.pos += Vector3(randf_range(-6, 6), -n * 1.5, randf_range(-6, 6)); u.vel += Vector3(randf_range(-7, 7), 0, randf_range(-7, 7)); u.pos.y = maxf(u.pos.y, Map.ghw(u.pos) + 12); n += 1
		if u.is_player: u.ord = {}; me = true
	if n > 0: _tell(v, "%s cannot stop the missile: %s jumped" % [v.d.n, _count(n)], me)
func _again(q: Dictionary) -> void: # the danger is over: in again, or on by foot
	var v: Ent = q.v; q.L = q.L.filter(func(u): return u.alive and u.in_v == null and (u.ord.has("back")))
	if q.L.is_empty(): outs.erase(q); return
	if v.alive and not q.up and g.match_t - q.t < CALM: return
	if v.alive and v.in_v == null and not q.up and v.tgt == null or v.alive and q.up and v.job.has("seat"):
		if q.up: return
		q.up = true; var was: Dictionary = v.ord; g.tr.call_up(q.L, [v])
		if not v.is_player: v.ord.back = was
		for u in q.L: if u.ord.has("board"): u.ord.back = _same({} if v.is_player else was)
		return
	for u in q.L:
		u.ord = u.ord.back; if u.ord.is_empty(): g.tr.rethink(u)
		else: g.pick_goal(u)
	outs.erase(q)
func _back(u: Ent) -> void: # what he did before
	u.ord = u.ord.orig
	if u.ord.is_empty(): g.tr.rethink(u)
	else: g.pick_goal(u)
func hunt(u: Ent, e: Ent) -> void:
	var was: Dictionary = u.ord.orig if u.ord.has("hunt") else u.ord; u.ord = g.tr.order_at(e.pos.x + Map.ox, e.pos.z + Map.oz, e); u.ord.hunt = g.match_t + LONG; u.ord.orig = was; u.lk = 0; g.pick_goal(u)
func contact(v: Ent) -> bool: # should this carrier let its soldiers out now?
	var t := v.tgt; var o := v.ord
	if v.is_player or v.cargo.is_empty() or v.job.has("seat") or t == null or not t.alive or not t.unit or t.cls == "air" or not v.los or t.dom == "sea": return false
	var far := CONTACT; for u in v.cargo: if u.kin == "inf" and not u.is_player: far = maxf(far, reach(u, t) * .9)
	if v.pos.distance_to(t.pos) > far: return false
	return o.is_empty() or o.get("esc") != null or o.tgt != null or o.pat > 0 or o.done >= 0 # also while it escorts; on its way to a place you chose it drives on
func dismount(v: Ent) -> void:
	var L: Array = v.cargo.filter(func(u): return not u.is_player and u.kin == "inf"); var t := v.tgt; v.ord.erase("full"); g.tr.unload_all(v, true)
	for u in L: if u.in_v == null and u.alive and can(u, t): u.ord = {}; hunt(u, t)
	if v.team == 0 and g.tr.commanding() and not L.is_empty(): g.hud.feed("%s: %d soldiers get out and fight" % [v.d.n, L.size()], 0, "", 0, "")
