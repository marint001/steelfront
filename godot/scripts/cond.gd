extends RefCounted
# Condition of our own defences at a glance (g.cnd): health, ammunition, how long loading takes, out of action.
# Shown in the defences window (key L: "Condition" lists every base and flag), under the marks on close maps and under the names in the 3D view.
# Ammunition is never limited: magazines fill up again for nothing (owner, 2026-12-26). Ent.sh has the guns and defence missiles of shield.gd, Ent.ammo everything else.
const LOW := .34; const GREEN := Color(.5, .85, .42); const GOLD := Color(1, .82, .3); const RED := Color(1, .4, .33); const AMMO := Color(.5, .76, 1)
var g
const CALM := 5.0 # seconds without a target after which a base or flag defence fills up a magazine that is not empty yet (owner, 2026-12-27)
var rest := {}; var t := 0.0 # rest: {defence that is not full: [seconds without a target, parts of a round per weapon ..., part of a defence missile]}
func clear() -> void: rest.clear(); t = 0.0
func full(e: Ent) -> bool:
	if e.da > 0: return false
	for i in e.w.size(): if e.w[i].rel > 0 and e.w[i].k != "drone" and e.ammo[i] < e.w[i].mag: return false
	return true
func update(dt: float) -> void: # one round or missile after the other, as fast as a whole magazine is loaded. It can shoot all the time, and stops loading as soon as it has a target
	t += dt; if t < .5: return
	var d := t; t = 0.0
	for tm in 2: for S in g.fort.places(tm): for e in S.structs:
		if not e.alive or e.out or e.w.is_empty() and e.sh.is_empty(): continue
		if full(e) or not g.fort.aim(e).is_empty(): rest.erase(e); continue
		if not rest.has(e): rest[e] = [0.0]; for i in e.w.size() + 1: rest[e].append(0.0)
		var q: Array = rest[e]; q[0] += d; if q[0] < CALM: continue
		for i in e.w.size():
			var w: Dictionary = e.w[i]; if e.rel[i] > 0 or w.rel <= 0 or w.k == "drone" or e.ammo[i] >= w.mag: continue # rel: the empty magazine is being changed
			q[i + 1] += d * w.mag / w.rel; var n := int(q[i + 1]); q[i + 1] -= n; e.ammo[i] = mini(int(w.mag), e.ammo[i] + n)
		var T: Dictionary = g.shd.table(e)
		if T.has("msl") and e.da > 0 and e.dr <= 0: var k: int = q.size() - 1; q[k] += d * T.msl.mag / maxf(1, T.msl.rel); var n := int(q[k]); q[k] -= n; e.da = maxi(0, e.da - n)
func of(e: Ent) -> Dictionary: # {hp: 0 to 1, a: ammunition 0 to 1, -1 without weapons, load: seconds until it can shoot again, pr: how far the loading is, out, fix: seconds of repair, s: all of it in words}
	var r := {hp = clampf(e.hp / e.d.hp, 0, 1), a = -1.0, load = 0.0, pr = 0.0, out = e.out, fix = g.rep.eta(e) if e.out else 0.0, s = "", n = ""}; var T: Dictionary = g.shd.table(e); var out := []
	if not T.get("guns", []).is_empty():
		var K: Dictionary = g.shd.gun(T.guns[0][0]); var left: float = K.secs; var wait := 0.0
		for q in e.sh.get("guns", []): left = minf(left, q.left); wait = maxf(wait, q.rel)
		_part(r, out, left / K.secs, wait, K.rel, "%d%% ammunition, %d s of fire" % [roundi(left / K.secs * 100), ceili(left)], "", "%d%%" % roundi(left / K.secs * 100))
	else:
		for i in e.w.size():
			var w: Dictionary = e.w[i]; var n: int = e.ammo[i]; var word: String = {bullet = "rounds", shell = "shells", rocket = "rockets"}.get("rocket" if g.alm.kind(w) == "rocket" else w.k, "missiles")
			_part(r, out, 1.0 if w.rel <= 0 else n / float(w.mag), e.rel[i], w.rel, "ready" if w.mag == 1 else "%d of %d %s" % [n, w.mag, word], "" if e.w.size() < 2 and not T.has("msl") else word, "ready" if w.mag == 1 else "%d/%d" % [n, w.mag])
	if T.has("msl"):
		var M: Dictionary = T.msl; var n: int = M.mag - e.da; _part(r, out, n / float(M.mag), e.dr, M.rel, "%d of %d %s" % [n, M.mag, "ready to stop missiles" if not e.w.is_empty() else "interceptors"], "interceptors" if not e.w.is_empty() else "", "%d/%d" % [n, M.mag])
	if e.todo > 0: r.pct = roundi((1 - e.todo / g.fort.items()[e.type].t) * 100); r.s = "%d%% built, the work rests until the craters are filled" % r.pct if g.rep.craters(e) > 0 or e.out else "%d%% built, %s left" % [r.pct, g.hud._mins(e.todo / g.rep.rate(e))]; return r
	if e.shut: r.s = "closed, %s" % g.rep.mins(g.rep.eta(e)); return r
	r.s = "out of action, %s" % g.rep.mins(r.fix) if e.out else "radar switched off, %d s" % ceili(e.mute - g.match_t) if g.emc.off(e) else g.lit.line(e) if e.type == "dpad" and g.lit.line(e) != "" else "works" if out.is_empty() else " · ".join(out); return r
func _part(r: Dictionary, out: Array, a: float, wait: float, full: float, s: String, what: String, short: String) -> void: # one weapon; the worst of them counts
	if wait > 0: a = 0.0; out.append("loading %s%d s" % [what + " " if what != "" else "", ceili(wait)])
	else: out.append(s)
	if wait > r.load: r.load = wait; r.pr = 1 - wait / maxf(full, .1)
	if r.a < 0 or a < r.a: r.a = a; r.n = short
func word(c: Dictionary) -> String: return "%d%%" % c.pct if c.has("pct") else "out" if c.out else "%d s" % ceili(c.load) if c.load > 0 else c.n if c.a >= 0 else "works" # in a few letters
func tint(c: Dictionary) -> Color: return RED if c.out else GOLD if c.load > 0 or (c.a >= 0 and c.a < LOW) or c.hp < .5 else GREEN
func total(S: Dictionary) -> String: # what is wrong at a place, "" for nothing
	var n := {out = 0, load = 0, hurt = 0}
	for e in g.fort.built(S): var c := of(e); if c.out: n.out += 1
	else: n.load += int(c.load > 0); n.hurt += int(c.hp < .75)
	var L := []; if n.out > 0: L.append("%d out of action" % n.out)
	if n.load > 0: L.append("%d loading" % n.load)
	if n.hurt > 0: L.append("%d damaged" % n.hurt)
	return ", ".join(L)
func bars(o: CanvasItem, p: Vector2, w: float, c: Dictionary, h := 3.0) -> void: # health and below it ammunition, gold while it loads. p: middle of the upper edge
	var x := p.x - w / 2; var rows := 2 if c.a >= 0 else 1; o.draw_rect(Rect2(x - 1, p.y - 1, w + 2, rows * (h + 1) + 1), Color(0, 0, 0, .75))
	o.draw_rect(Rect2(x, p.y, w * c.hp, h), RED if c.out or c.hp < .35 else GOLD if c.hp < .7 else GREEN)
	if rows == 2: o.draw_rect(Rect2(x, p.y + h + 1, w * (c.pr if c.load > 0 else c.a), h), GOLD if c.load > 0 else AMMO)
