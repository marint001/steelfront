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
