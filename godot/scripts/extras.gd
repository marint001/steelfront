extends RefCounted
# What a unit gets for supply on top of its weapons: an anti-tank missile on carriers that have none (project "atg1", like the missile post), and guided
# shells for modern howitzers (project "gsh2"). Tables: src/js/extras.js, `Map.meta.ADDON` [Cold War, modern] and `Map.meta.SMART` for each country.
# Guided shells hit within 5 m, but only an enemy the side sees now. They are not made again by themselves: a new set of four costs supply.
const COST := 2       # supply, or points as one unit, for the launcher on a carrier
const SET := 3        # supply for four guided shells
const SHARE := .35    # part of the new carriers and howitzers of an AI that get them
const KEEP := 60.0    # the AI buys the next set only with so much supply left over
const STEER := 9.0    # G the fins of a guided shell hold
const PREY := ["tank", "spg", "mlrs", "aa", "apc", "crz", "kam", "jam", "dradar"] # worth a guided shell
var g; var want := false; var want_s := false; var fitted: Array = []; var t := 0.0; var said := 0.0 # want, want_s: the player orders new units with them
func clear() -> void: fitted = []; t = 0.0; said = 0.0

# ---------------- anti-tank missile on carriers ----------------
func bare(d: Dictionary) -> bool: # a carrier without an anti-tank missile of its own
	return d.get("dom", "") == "ground" and int(d.get("seats", 0)) > 0 and not d.w.any(func(k): return g.W[k].lock == "ground")
func fits(ty: String) -> bool: return ty != "" and g.kind(ty) != "inf" and g.tech.gen(g.me, ty) >= 0 and bare(g.udef(g.me, ty)) # what Blue builds now
func known(tm: int, f := "") -> bool: return not g.tech.on() or g.tech.has(tm, "atg1", f)
func can(u: Ent) -> bool: return u.unit and u.alive and not u.atm and u.kin != "inf" and u.dom == "ground" and bare(u.d) and known(u.team, u.fac)
func weapon(f: String, gen: int) -> Dictionary: return g.W[Map.meta.ADDON[f][gen]]
func fit(u: Ent) -> void:
	if u.atm: return
	u.atm = true; fitted.append(u); var i := _add(u, weapon(u.fac, u.gen)); u.missiles = true; u.max_r = maxf(u.max_r, u.w[i].rng * .8)
	var r = u.m.get("rp2", u.m.get("rp")); if r == null: return
	var M: Dictionary = Models.build(u.fac, "tset" if u.gen else "tset0", u.team); var n: Node3D = M.root; var par: Node3D = u.m.turret if r[0] == "turret" and u.m.has("turret") else u.m.root; par.add_child(n); n.position = Vector3(r[1], r[2], r[3]); u.m.tset = n
	while u.m.mz.size() < i: u.m.mz.append(u.m.mz[0])
	if not M.mz.is_empty(): u.m.mz.append(M.mz[0])
func _add(u: Ent, w: Dictionary) -> int: u.w = u.w + [w]; u.cool.append(0.0); u.rel.append(0.0); u.ammo.append(int(w.mag)); return u.w.size() - 1
func pose(u: Ent) -> void: # the launcher turns to the target, wherever the gun points
	u.m.tset.rotation.y = angle_difference(u.yaw + (u.m.turret.rotation.y if u.m.has("turret") and u.m.tset.get_parent() == u.m.turret else 0.0), u.aim_yaw)
func buy(L: Array) -> int: # for units that are already there
	if g.hq.ask("atm"): return L.filter(can).size()
	var k := 0; for u in L: if can(u) and g.sup[u.team] >= COST: g.sup[u.team] -= COST; fit(u); k += 1
	return k

# ---------------- guided shells ----------------
func takes(u: Ent) -> bool: return u.unit and u.alive and u.type == "spg" and u.gen == 1
func guns(ty: String) -> bool: return ty == "spg" and g.tech.gen(g.me, ty) == 1 # does Blue build a howitzer for them now?
func ready(tm: int, f := "") -> bool: return not g.tech.on() or g.tech.has(tm, "gsh2", f)
func slot(u: Ent) -> int: # the number of the weapon, -1 without
	for i in u.w.size(): if u.w[i].smart: return i
	return -1
func left(u: Ent) -> int: var i := slot(u); return u.ammo[i] if i >= 0 else 0
func room(u: Ent) -> bool: return takes(u) and ready(u.team, u.fac) and left(u) < int(g.W[Map.meta.SMART[u.fac]].mag)
func arm(u: Ent) -> void: # a full set on board
	var w: Dictionary = g.W[Map.meta.SMART[u.fac]]; var i := slot(u); if i < 0: i = _add(u, w)
	u.ammo[i] = int(w.mag)
func load_(L: Array) -> int:
	if g.hq.ask("gsh"): return L.filter(room).size()
	var k := 0; for u in L: if room(u) and g.sup[u.team] >= SET: g.sup[u.team] -= SET; arm(u); k += 1
	return k
func seen(tm: int, e: Ent) -> bool: return e != null and e.alive and e.in_v == null and e.cls != "air" and e.dom != "drone" and (not (e.unit or e.aux) or g.spotted[tm].get(e, 0.0) >= g.match_t)
func good(u: Ent, e: Ent) -> bool: # does u have one for this enemy, and is he worth it?
	var i := slot(u); if i < 0 or u.ammo[i] <= 0 or not seen(u.team, e): return false
	var d := e.pos.distance_to(u.pos); return d < u.w[i].rng * .98 and d > g.art.NEAR and (not e.unit or e.type in PREY or e.cls == "ship")
func mine() -> Ent: # what the player aims a guided shell at: the locked enemy, the one in the artillery sight, or the one under the crosshair
	var u: Ent = g.player; for e in [g.pil.pin, g.art.tgt if g.art.on else null, g.scp.under()]: if e != null and seen(0, e) and e.pos.distance_to(u.pos) > 300: return e
	return null
func shoot(u: Ent, i: int) -> void: # the player's button
	var e := mine(); if e == null: say("A guided shell needs an enemy your side sees now: lock one with {Ctrl}" if u.ammo[i] > 0 else "No guided shells left. {O} loads four more for %d supply" % SET); return
	if u.ammo[i] <= 0: say("No guided shells left. {O} loads four more for %d supply" % SET); return
	if e.pos.distance_to(u.pos) > u.w[i].rng: say("Out of range"); return
	g.aim_at(u, e.center()); u.aim_pitch = g.ballistic(u.center(), e.center(), u.w[i].spd, u.w[i].g)[1]; if g.fire(u, i, e.center(), e): g.hud.msg("Guided shell on its way to %s, %d left" % [e.d.n, u.ammo[i]])
func say(s: String) -> void: if said < g.match_t: said = g.match_t + 2; g.hud.msg(g.opt.t(s), Color(1, .85, .5))
func steer(p: Dictionary, dt: float) -> void: # on the way down the fins bring it onto the target; nobody sees him any more: onto the place where he was
	var e = p.tgt; if e != null and seen(p.team, e): p.tpt = e.center(); p.off = e.vel
	elif e != null: p.tgt = null; p.off = Vector3.ZERO
	if p.vel.y > 0: return
	var h: float = maxf(0, p.pos.y - p.tpt.y); var tm: float = (p.vel.y + sqrt(p.vel.y * p.vel.y + 2 * p.g * h)) / p.g; var to: Vector3 = p.tpt + p.off * tm
	var o := Vector3(to.x - p.pos.x - p.vel.x * tm, 0, to.z - p.pos.z - p.vel.z * tm); p.vel += (o * 2.4 / maxf(.05, tm * tm)).limit_length(STEER * g.GRAV) * dt

# ---------------- who pays ----------------
func fresh(u: Ent, share := 1.0) -> void: # a new unit of a side that pays with supply; share: by chance, for the AI
	if can(u) and g.sup[u.team] >= COST and randf() < share: g.sup[u.team] -= COST; fit(u)
func fresh_s(u: Ent, share := 1.0) -> void: if room(u) and g.sup[u.team] >= SET and randf() < share: g.sup[u.team] -= SET; arm(u)
func mark(t_: int, by_hand: bool) -> Dictionary: # what a unit that is ordered now will get, kept with the order (yard.gd)
	var own: bool = by_hand or g.hq.led(t_); if own and t_ != g.me: return g.hq.as_(t_, mark.bind(t_, true))
	return {} if g.demo else {atm = want if own else randf() < SHARE, gsh = want_s if own else randf() < SHARE}
func give(u: Ent, q: Dictionary) -> void:
	if q.get("atm", false): fresh(u)
	if q.get("gsh", false): fresh_s(u)
func deploy(u: Ent) -> void: # the vehicle the player takes: with points when there are any
	var P: bool = g.tech.personal()
	if want and can(u) and (not P or g.tech.pts >= COST): fit(u); u.paid += COST if P else 0; g.tech.pts -= COST if P else 0
	if want_s and room(u) and (not P or g.tech.pts >= SET): arm(u); u.paid += SET if P else 0; g.tech.pts -= SET if P else 0
func update(dt: float) -> void:
	t -= dt; if t > 0: return
	t = 5.0
	for u in fitted: if not u.alive and u.m.has("tset"): if is_instance_valid(u.m.tset): u.m.tset.queue_free()
	fitted = fitted.filter(func(u): return u.alive)
	if g.demo: return
	for u in g.live: # an AI fills up its howitzers when it can afford it
		if u.type == "spg" and not u.is_player and not g.hq.led(u.team) and slot(u) >= 0 and left(u) == 0 and room(u) and g.sup[u.team] >= KEEP * g.tech.k() and not g.tech.saving(u.team) and randf() < .1: g.sup[u.team] -= SET; arm(u)
