extends SceneTree
# Learns how the owner commands from his saved games and writes godot/data/playbook.json, which the Veteran AI commander plays by (godot/scripts/brain.gd).
#   npm run godot:learn            (or: Godot --headless --script tools/learn_playbook.gd -- [folder with saves] [output file])
# It only reads the saves. What it takes from them: the order of research, the mix of the army, the defences at each base and flag, the size of the strikes.
# Nothing else gets into the file: no names, dates or places. Saves of one and the same match count once, the army mix is the average of all its saves.
func _init() -> void:
	var A := OS.get_cmdline_user_args(); var dir: String = A[0] if A.size() > 0 else OS.get_environment("APPDATA") + "/Godot/app_userdata/Steel Front"; var out: String = A[1] if A.size() > 1 else "godot/data/playbook.json"
	var M := [] # matches: {order, saves: [..]}
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".sav") or not (f.begins_with("save") or f.begins_with("auto")): continue
		var F := FileAccess.open(dir + "/" + f, FileAccess.READ); var d = F.get_var(); if d is Dictionary and d.has("head"): d = F.get_var()
		if not d is Dictionary or d.S.mode != "capture" or d.S.role != "command" or not d.S.prog or d.match_t < 3600: continue # an hour at least, or there is nothing to learn
		var order := []; for p in d.tech.done[0]: var id: String = p.get_slice(":", 1) if ":" in p else p; if not order.has(id): order.append(id)
		var hit = null; for m in M: var n := mini(m.order.size(), order.size()); if m.order.slice(0, n) == order.slice(0, n): hit = m; break
		if hit == null: hit = {order = [], saves = []}; M.append(hit)
		if order.size() > hit.order.size(): hit.order = order
		hit.saves.append(d)
	if M.is_empty(): print("No match as commander of an hour or more in ", dir); quit(1); return
	# research: the mean place of every project, longer matches count more. What was never researched is left out
	var rank := {}; var wsum := {}
	for m in M: var w: float = m.order.size(); for i in m.order.size(): rank[m.order[i]] = rank.get(m.order[i], 0.0) + i * w; wsum[m.order[i]] = wsum.get(m.order[i], 0.0) + w
	var order: Array = rank.keys(); order.sort_custom(func(a, b): return rank[a] / wsum[a] < rank[b] / wsum[b]); order = order.filter(func(id): return not id in ["inf1", "hmv1", "aa1"])
	# army, defences, strikes
	var mix := {}; var flag := {}; var base := {}; var hit_n := []; var esc := []
	for m in M:
		var last = m.saves[0]; for d in m.saves: if d.match_t > last.match_t: last = d
		for d in m.saves:
			var c := {}; var n := 0
			for e in d.ents: if e is Dictionary and e.team == 0: c[e.ty] = c.get(e.ty, 0) + 1; n += 1
			for ty in c: mix[ty] = mix.get(ty, 0.0) + c[ty] / float(maxi(1, n)) / m.saves.size() / M.size()
			for s in d.get("strikes", []):
				var a := 0; var b := 0
				for w in s[2]: if w[3]: b += w[2]
				else: a += w[2]
				if a > 0: hit_n.append(a); esc.append(b)
		for post in [true, false]:
			var P := {}; var C := {}
			for q in last.forts.built: if q[1] == 0 and q[4] == post: P[q[3]] = true; C[q[0]] = C.get(q[0], 0) + 1
			var R: Dictionary = flag if post else base
			for ty in C: R[ty] = R.get(ty, 0.0) + C[ty] / float(P.size()) / M.size()
	var mean := func(L: Array, no: int) -> int: return no if L.is_empty() else roundi(L.reduce(func(a, b): return a + b, 0) / float(L.size()))
	for D in [mix, flag, base]: for ty in D: D[ty] = snappedf(D[ty], .001)
	var S := 0; for m in M: S += m.saves.size()
	var text := JSON.stringify({matches = M.size(), saves = S, order = order, mix = mix, flag = flag, base = base, strike = [mean.call(hit_n, 8), mean.call(esc, 4)]}, "\t", false)
	var o := FileAccess.open(out, FileAccess.WRITE); o.store_string(text + "\n"); o.close(); print("Learned from %d matches (%d saves): %s" % [M.size(), S, out]); quit()
