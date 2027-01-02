extends Node3D
# Steel Front, Godot version: match, units, weapons, AI, player. Data comes from the Electron game (tools/export_godot.mjs).
const TEAMCSS := [Color(.36, .65, 1), Color(1, .36, .3)]
const DIFFS := [{spread = .035, react = .6, rof = 1.8, dmg = .6}, {spread = .02, react = 1.0, rof = 1.3, dmg = 1.0}, {spread = .011, react = 1.5, rof = 1.05, dmg = 1.3}]
var S := {side = "th", fb = "mix", fr = "mix", size = 64, diff = 1, mode = "capture", role = "fight", prog = true, start = 10, hold = 60, pts = 2000, empty = false}
var DF: Dictionary = DIFFS[1]
var W: Dictionary; var FAC: Dictionary; var ORDER: Array; var ALL: Array # ALL: every unit type; ORDER: those Blue can have, without the launchers of the other country. Both are sorted like GROUPS
const GROUPS := { # headings of the deploy page, the respawn screen and the list of units, in this order
	"Soldiers": ["inf", "snip", "scout", "fpv"],
	"Tanks and transport": ["tank", "apc", "hmv"],
	"Artillery and missiles": ["spg", "mlrs", "crz", "dti", "d11a", "phl3", "rm70"],
	"Air defence and support": ["aa", "jam", "dradar"],
	"Drones": ["kam", "kamj", "uav", "uavl"],
	"Helicopters": ["heli", "uh60", "ch47"],
	"Fighters and attack planes": ["jet", "lfgt", "hfgt", "f22", "f18", "cas"],
	"Bombers and large planes": ["bomber", "sbomb", "mc130", "awacs", "aew", "sr71", "cargo"],
	"Ships and boats": ["ship", "cv", "lcu", "rboat", "usv"]}
func group(ty: String) -> String:
	for G in GROUPS: if GROUPS[G].has(ty): return G
	return "Others" # a new unit that is not in the table yet
func sorted_types() -> Array:
	var L := []; for G in GROUPS: L.append_array(GROUPS[G].filter(func(k): return Map.meta.ORDER.has(k)))
	return L + Map.meta.ORDER.filter(func(k): return not L.has(k))
var net; var me := 0; var hq # the side whose commander is at work, always 0 for the person at this PC; who commands a side, see hq.gd
var world; var fx; var hud; var cmd; var tr; var fog; var hunt; var tech; var save; var drn; var lit; var opt; var ld; var ext; var crz; var spt; var vol; var eye_; var sup := [20.0, 20.0]; var focus := [[], []]; var defend := [[], []]; var strat_t := [0.0, 7.0]; var fix_t := 0.0; var ally := {x = 0.0, z = 0.0, t = 0.0}
var cam: Camera3D; var env: Environment; var sun: DirectionalLight3D
var ents: Array[Ent] = []; var live: Array[Ent] = []; var projs: Array = []; var grid := {}; var pool := {}; var art; var rep; var fort; var wr; var col; var ops; var haul; var yard; var guide; var sup_; var war; var scp
var points: Array = []; var sites := [[], []]; var tickets := [2000, 2000]; var spotted := [{}, {}]; var recon := [{t = 0.0, x = 0.0, z = 0.0, r = 0.0}, {t = 0.0, x = 0.0, z = 0.0, r = 0.0}]; var spawn_t := [0.0, 0.0]; var cmd_t := [[80.0, 60.0], [80.0, 60.0]]; var intc := [0, 0]
var wrm; var state := "menu"; var demo := true; var player: Ent = null; var match_t := 0.0; var bleed := 0.0; var spot_i := 0
var cam_yaw := 0.0; var cam_pitch := -.1; var cam_dir := Vector3(0, 0, 1); var zoom := 1.0; var aim := Vector3.ZERO; var fired := false
var pil; var rks; var aam; var grd; var lock_c: Ent = null; var lock_t := 0.0; var lock_ok := false; var miss_w := 0.0; var lock_w := 0.0; var beep_t := 0.0; var hit_t := 0.0; var dmg_t := 0.0; var out_t := 0.0; var dead_t := 0.0; var cine := 0.0
var spawn_sel: Dictionary = {}; var abil := {x = 0.0, v = 30.0}; var shot = null; var auto_shot := false; var stats := no_stats(); var threats: Array = []

const FACS := ["us", "cn", "ru"]
var view := ["us", "ru"] # a side with all three arsenals ("mix"): the country it picks equipment from right now
func mixed(t: int) -> bool: return (S.fb if t == 0 else S.fr) == "mix"
func fac(t: int) -> String: return view[t] if mixed(t) else S.fb if t == 0 else S.fr
func any_fac(t: int) -> String: return FACS[randi() % 3] if mixed(t) else fac(t)
func side(t: int) -> String: return S.side if t == 0 else ("kh" if S.side == "th" else "th")
func kind(ty: String) -> String: return FAC.us.def[ty].get("kind", ty) if FAC.us.def.has(ty) else ty # "jet" for everything that fights like a fighter, "bomber" for every bomber
func fgt(e: Ent) -> bool: return e.unit and kind(e.type) == "jet"
func bmr(e: Ent) -> bool: return e.unit and kind(e.type) == "bomber"
func only(ty: String) -> String: return FAC.us.def.get(ty, {}).get("only", "") # the one country that has this aircraft, "" for everything else (src/js/birds.js)
func udef(t: int, ty: String, gen := -1, f := "") -> Dictionary: # f: country, only needed for a mixed side; what the side can build now, or a given generation
	if gen < 0: gen = maxi(0, tech.gen(t, ty, f))
	var F: Dictionary = FAC[f if f != "" else fac(t)]; return F.odef[ty] if gen == 0 and F.odef.has(ty) else F.def[ty]

func _ready() -> void:
	W = Map.meta.W; FAC = Map.meta.FAC; ALL = sorted_types(); ORDER = ALL.duplicate(); scp = load("res://scripts/scope.gd").new(); scp.g = self; city = load("res://scripts/city.gd").new(); city.g = self; sand = load("res://scripts/sandbox.gd").new(); sand.g = self; rfx = load("res://scripts/roads.gd").new(); rfx.g = self; _environment()
	world = Node3D.new(); world.set_script(load("res://scripts/world.gd")); add_child(world); world.setup(); world.temple.g = self
	fx = Node3D.new(); fx.set_script(load("res://scripts/fx.gd")); add_child(fx); fx.setup(world.grain, cam)
	for f in Map.meta.FLAGS: points.append(_flag(f))
	var cl := CanvasLayer.new(); add_child(cl); hud = Control.new(); hud.set_script(load("res://scripts/hud.gd"))
	hq = load("res://scripts/hq.gd").new(); hq.g = self; mis = load("res://scripts/missions.gd").new(); mis.g = self; shd = load("res://scripts/shield.gd").new(); shd.g = self; alm = load("res://scripts/alarm.gd").new(); alm.g = self; emc = load("res://scripts/emcon.gd").new(); emc.g = self; lan = load("res://scripts/lanes.gd").new(); lan.g = self; sto = load("res://scripts/standoff.gd").new(); sto.g = self; bmb = load("res://scripts/bombs.gd").new(); bmb.g = self; shk = load("res://scripts/shock.gd").new(); shk.g = self; hld = load("res://scripts/holding.gd").new(); hld.g = self; cnd = load("res://scripts/cond.gd").new(); cnd.g = self; evt = load("res://scripts/log.gd").new(); evt.g = self; pln = load("res://scripts/plan.gd").new(); pln.g = self; raid = load("res://scripts/raid.gd").new(); raid.g = self; flt = load("res://scripts/flights.gd").new(); flt.g = self; flt.clear(); stk = load("res://scripts/strike.gd").new(); stk.g = self; stk.clear(); awy = load("res://scripts/airway.gd").new(); awy.g = self; sht = load("res://scripts/shots.gd").new(); sht.g = self; aam = load("res://scripts/aam.gd").new(); aam.g = self; rks = load("res://scripts/rockets.gd").new(); rks.g = self; sqd = load("res://scripts/squad.gd").new(); sqd.g = self; cvy = load("res://scripts/convoy.gd").new(); cvy.g = self
	ext = load("res://scripts/extras.gd").new(); ext.g = self; crz = load("res://scripts/cruise.gd").new(); crz.g = self; spt = load("res://scripts/spotter.gd").new(); spt.g = self; vol = load("res://scripts/volley.gd").new(); vol.g = self
	brn = load("res://scripts/brain.gd").new(); brn.setup(self); pads = load("res://scripts/helipads.gd").new(); pads.setup(self); tr = load("res://scripts/transport.gd").new(); tr.setup(self); fog = load("res://scripts/fog.gd").new(); fog.setup(self); wr = load("res://scripts/wrecks.gd").new(); wr.g = self; art = load("res://scripts/arty.gd").new(); art.setup(self); rep = load("res://scripts/repairs.gd").new(); rep.g = self; ops = load("res://scripts/airops.gd").new(); ops.g = self; haul = load("res://scripts/cargo.gd").new(); haul.g = self; nav = load("res://scripts/navy.gd").new(); nav.setup(self); yard = load("res://scripts/yard.gd").new(); yard.g = self; ros = load("res://scripts/roster.gd").new(); ros.g = self; sup_ = load("res://scripts/support.gd").new(); sup_.g = self; war = load("res://scripts/airwar.gd").new(); war.g = self; guide = load("res://scripts/guide.gd").new(); guide.g = self; pil = load("res://scripts/pilot.gd").new(); pil.g = self; grd = load("res://scripts/guard.gd").new(); grd.g = self; lit = load("res://scripts/lite.gd").new(); lit.setup(self); sat = load("res://scripts/sat.gd").new(); sat.g = self; bri = load("res://scripts/bridges.gd").new(); bri.g = self; fort = load("res://scripts/forts.gd").new(); fort.setup(self); ld = load("res://scripts/loads.gd").new(); ld.g = self; eye_ = load("res://scripts/watch.gd").new(); eye_.g = self; hunt = load("res://scripts/hunt.gd").new(); hunt.g = self; tech = load("res://scripts/tech.gd").new(); tech.setup(self); drn = load("res://scripts/drones.gd").new(); drn.g = self; save = load("res://scripts/save.gd").new(); save.setup(self); cmd = Control.new(); cmd.set_script(load("res://scripts/command.gd")); cl.add_child(cmd); cl.add_child(hud); opt = load("res://scripts/settings.gd").new(); opt.std_keys(); hud.setup(self); cmd.setup(self, hud, tr); add_child(opt); opt.setup(self, not testing())
	col = load("res://scripts/collide.gd").new(); col.g = self; world.col = col; world.grass = load("res://scripts/grass.gd").new(); world.add_child(world.grass); world.grass.setup(self, world); opt.apply()
	net = Node.new(); net.set_script(load("res://scripts/net.gd")); add_child(net); net.setup(self); Native.join(_native); new_match(true); wrm = CanvasLayer.new(); wrm.set_script(load("res://scripts/warm.gd")); add_child(wrm); wrm.setup(self); if not testing(): wrm.begin()
	if testing(): var t := Node.new(); t.set_script(load("res://scripts/test.gd")); add_child(t); t.run(self)
	elif "--show=cram" in OS.get_cmdline_user_args(): sand.cram.start.call_deferred() # cram-test.bat
func testing() -> bool: return Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--test"))
func _environment() -> void:
	cam = Camera3D.new(); cam.fov = 65; cam.near = .3; cam.far = 60000; add_child(cam); cam.make_current()
	env = Environment.new(); env.background_mode = Environment.BG_SKY; var sk := Sky.new(); var ps := ProceduralSkyMaterial.new(); ps.sky_top_color = Color(.16, .34, .62); ps.sky_horizon_color = Color(.62, .73, .82); ps.ground_horizon_color = Color(.62, .73, .82); ps.ground_bottom_color = Color(.3, .36, .4); ps.sun_angle_max = 12; ps.sun_curve = .1; sk.sky_material = ps; env.sky = sk
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 1.25; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.tonemap_exposure = 1.05
	env.ssao_enabled = true; env.ssao_radius = 2.5; env.ssao_intensity = 2.0; env.glow_enabled = true; env.glow_intensity = .5; env.glow_hdr_threshold = 1.2
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = Color(.62, .73, .82); env.fog_depth_begin = 1500; env.fog_depth_end = 22000; env.fog_depth_curve = 1.0; env.fog_density = 1.0; env.fog_sky_affect = 0.0
	env.adjustment_enabled = true; env.adjustment_saturation = 1.08
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.light_color = Color(1, .94, .83); sun.light_energy = 1.5; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 700; sun.rotation_degrees = Vector3(-48, 118, 0); sun.light_angular_distance = .5; add_child(sun)
func _flag(f: Dictionary) -> Dictionary:
	var x := float(f.x); var z := float(f.z); var h := Map.height(x, z); var n := Node3D.new(); n.position = Vector3(x, h, z); world.add_child(n)
	var ring := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 41; tm.outer_radius = 42.5; tm.rings = 64; tm.ring_segments = 6; ring.mesh = tm; ring.scale.y = .2; var rm := StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ring.material_override = rm; ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(ring)
	var pole := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .14; c.bottom_radius = .2; c.height = 16; pole.mesh = c; pole.position.y = 8; n.add_child(pole)
	var fl := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(4.6, 2.7, .08); fl.mesh = b; fl.position = Vector3(2.4, 14.4, 0); var fm := StandardMaterial3D.new(); fl.material_override = fm; n.add_child(fl)
	return {n = f.n, x = x, z = z, h = h, side = f.side, isl = bool(f.get("isl", false)), owner = -1, prog = 0.0, node = n, rm = rm, fm = fm, fl = fl}
func ppos(P: Dictionary) -> Vector3: return Map.local(P.x, P.z, P.h)

# ================= match =================
func new_match(is_demo: bool, fill := true) -> void: # fill = false: a saved game puts the units in
	ORDER = ALL.filter(func(k): return FAC.us.def[k].get("side", side(0)) == side(0) and (only(k) == "" or tech.countries(0).has(only(k)))); demo = is_demo; still = false; for e in ents: if is_instance_valid(e.node): e.node.queue_free()
	for p in projs: _free_proj(p)
	brn.clear(); pads.clear(); back = [0.0, 0.0]; told = [99, 99]; wr.clear(); rep.clear(); col.clear(); world.temple.clear(); ext.clear(); crz.clear(); spt.clear(); city.clear(); fort.clear(); ops.clear(); yard.clear(); ros.clear(); guide.clear(); pil.clear(); grd.clear(); sup_.clear(); war.clear(); bri.clear(); mis.clear(); shd.clear(); sqd.outs.clear(); cnd.clear(); evt.clear(); alm.clear(); pln.clear(); raid.clear(); flt.clear(); stk.clear(); tr.fleet = {}
	for e in ents: e.release()
	for p in projs: p.tgt = null; p.itgt = null; p.owner = null; p.mark = null
	if is_demo: hq.two = false
	hq.begin(); threats = []; awy.clear(); sht.clear(); aam.clear(); rks.clear(); grid.clear(); if nat_ != null: nat_.clear()
	projs.clear(); ents.clear(); live.clear(); player = null; shot = null; match_t = 0; bleed = 0; save.file = ""; save.t = save.EVERY; tech.reset(); if hq.two: tech.auto[1] = false
	tickets = [int(S.pts), int(S.pts)]; for q in recon: q.t = 0.0
	fog.contacts.clear(); fog.inview = [{}, {}]; fog.t = 0; hunt.clear(); drn.clear(); lit.clear(); emc.clear(); lan.clear(); sto.clear(); bmb.clear(); shk.clear(); hld.clear(); spotted = [{}, {}]; view[1] = FACS[randi() % 3]; DF = DIFFS[S.diff]; abil = {x = 0.0, v = 30.0}; stats = no_stats(); spawn_sel = {}; intc = [0, 0]
	cmd_t = [[randf_range(60, 100), randf_range(40, 80)], [randf_range(60, 100), randf_range(40, 80)]]
	var F: Array = points.filter(func(p): return p.n == "Preah Vihear"); _origin(F[0].x, F[0].z)
	for p in points: p.owner = tech.start_owner(p) if tech.on() else 0 if p.side == side(0) else 1 if p.side == side(1) else -1; p.prog = 1.0 if p.owner == 0 else -1.0 if p.owner == 1 else 0.0; _flag_look(p)
	for t in 2:
		sites[t] = []
		for s in Map.meta.SITES[side(t)]:
			var st := {n = s.n, x = float(s.x), z = float(s.z), structs = [], tm = t}; sites[t].append(st)
			for it in s["items"]:
				if fort.bare() and it.ty in ["sam", "ciws", "pd", "abm"]: continue # built during the match, see forts.gd
				var e := make_struct(it.ty, t, it.x, it.z, it.yaw, FACS[sites[t].size() % 3] if mixed(t) else ""); e.site = st; st.structs.append(e)
		sup[t] = 1e6; defend[t] = []; focus[t] = []
	ally.t = 0; live = ents.duplicate(); col.begin(); lan.begin()
	for t in 2:
		if fill:
			tr.strategy(t)
			if not hq.led(t) or not ros.empty(): for k in cap(t): ai_spawn(t)
		sup[t] = 20.0
		if hq.led(t) and fill and ros.empty(): hq.as_(t, ros.grant)
	if S.mode == "hunt" and not is_demo and fill: hunt.begin()
	live = ents.filter(func(e): return e.in_v == null)
func _notification(what: int) -> void: # closing the window or Alt+F4 keeps the match
	if what == NOTIFICATION_WM_CLOSE_REQUEST and save != null: save.autosave()
func _exit_tree() -> void: # drop every reference that forms a loop, so nothing outlives the engine
	for e in ents: e.release()
	for p in projs: p.tgt = null; p.itgt = null; p.owner = null; p.mark = null
	brn.clear(); brn.g = null; pads.clear(); pads.g = null; hq.drop(); hq.g = null; sht.clear(); sht.g = null; aam.clear(); aam.g = null; rks.clear(); rks.g = null; sqd.outs.clear(); mis.clear(); mis.g = null; vol.g = null; shd.clear(); shd.g = null; alm.clear(); alm.g = null; emc.clear(); emc.g = null; lan.clear(); lan.g = null; sto.clear(); sto.g = null; bmb.clear(); bmb.g = null; shk.clear(); shk.g = null; hld.clear(); hld.g = null; cnd.clear(); cnd.g = null; evt.clear(); evt.g = null; tr.fleet = {}; pln.clear(); pln.g = null; raid.clear(); raid.g = null; flt.clear(); flt.g = null; stk.clear(); stk.g = null; awy.clear(); awy.g = null; sqd.g = null; cvy.clear(); cvy.g = null; ext.clear(); ext.g = null; crz.clear(); crz.g = null; spt.clear(); spt.g = null; threats = []; projs = []; ents = []; live = []; wr.clear(); wr.g = null; rep.clear(); rep.g = null; ops.clear(); ops.g = null; haul.g = null; nav.clear(); nav.g = null; yard.clear(); yard.g = null; ros.clear(); ros.g = null; sup_.clear(); sup_.g = null; war.clear(); war.g = null; guide.clear(); guide.g = null; pil.clear(); pil.g = null; grd.clear(); grd.g = null; lit.clear(); lit.g = null; bri.g = null; sat.clear(); sat.g = null; world.grass.g = null; city.g = null; sand.cram.clear(); sand.g = null; fort.clear(); fort.g = null; eye_.clear(); eye_.g = null; col.clear(); col.g = null; world.col = null; opt.g = null; art.g = null; art.tgt = null; grid = {}; pool = {}; sites = [[], []]; spotted = [{}, {}]; points = []; focus = [[], []]; defend = [[], []]; spawn_sel = {}; player = null; shot = null; lock_c = null; cmd.sel = []; cmd.groups = {}; tr.g = null; hunt.clear(); hunt.g = null; fog.contacts = {}; fog.g = null; tech.g = null; save.g = null; drn.clear(); drn.g = null
func cap(t: int) -> int: return sand.MOST if sand.on() else maxi(0, brn.army(t, tech.limit(t)) - (0 if t == 1 or demo or S.role == "command" else 1))
var pads # helicopters that wait on a helipad, see helipads.gd
var brn # the AI commander: its three levels, the playbook, attacks in force, see brain.gd
var city # City defence, see city.gd
var sand # Sandbox, see sandbox.gd
var rfx # corrections of the roads and the road editor of the Sandbox, see roads.gd
var shd # automatic defence, see shield.gd
var alm # missiles in the air: who sees them, warnings, reports of what they hit, see alarm.gd
var sto # stand-off attacks of planes, see standoff.gd
var bmb # guided bombs from high up, see bombs.gd
var shk # shock waves of the largest bombs, see shock.gd
var hld # planes that wait for each other outside the enemy's radars, see holding.gd
var emc # radars, low flying, see emcon.gd
var lan # the lanes of airbases and harbours, see lanes.gd
var evt # what happened in this match: missiles, losses, flags, see log.gd
var cnd # health, ammunition and loading of our own defences, see cond.gd
var sht # the view behind a missile: list and small map, see shots.gd
var awy # cruising height and the way around air defence, see airway.gd
var cvy # escorts and formations, see convoy.gd
var sqd # how soldiers fight, see squad.gd
var raid # kamikaze drones against a list of targets, see raid.gd
var stk # attacks from the air planned in one window: planes, loadouts, escorts, targets, see strike.gd
var flt # transport helicopters that carry soldiers from flag to flag, see flights.gd
var pln # attacks with many missiles, planned before the first one flies, see plan.gd
var sat # maps that are zoomed in, see sat.gd
var nav # boats, landing craft, sea drones, see navy.gd
var bri # bridges and supplies, see bridges.gd
var mis # artillery and air strikes of the commander, see missions.gd
var ros # new units, retiring, a start without units, see roster.gd
var still := false # the battle stands still, but you can look around and give orders
func autonomy(t: int) -> int: return sand.act if t == 1 and sand.on() else hq.auto(t) if hq.led(t) else 2
func _origin(x: float, z: float) -> void: # move the local origin, keeping everything where it is in the world
	var d := Vector3(x - Map.ox, 0, z - Map.oz); Map.ox = x; Map.oz = z
	for e in ents: e.pos -= d; e.last -= d; e.ex -= Vector3.ZERO; if e.goal != Vector3.INF: e.goal -= d
	for e in ents: if e.ship_pt != Vector3.INF: e.ship_pt -= d
	for e in ents: if is_instance_valid(e.node): e.node.position -= d
	for e in ents:
		if e.px.is_empty(): continue
		e.px.pos -= d; if e.px.tpt != Vector3.INF: e.px.tpt -= d
	for p in projs: p.pos -= d; p.node.position -= d; if p.tpt != Vector3.INF: p.tpt -= d
	wr.shift(d); rep.shift(d); fort.shift(d); net.shift(d); bri.shift()
	if shot and shot.at != Vector3.INF: shot.at -= d; shot.cp -= d
	aim -= d; cam.position -= d; fx.shift(d); world.position = Vector3(-x, 0, -z)
func start() -> void:
	if not hq.two: hud.netv.close() # a match alone
	S.start = mini(S.start, S.size); fort.full = city.on() and not S.prog
	if S.mode == "sandbox": sand.enter()
	new_match(false, S.mode != "sandbox"); if sand.on(): sand.begin()
	if S.role == "command":
		cmd.enter(true); cmd.reinf = not ros.empty()
		if ros.empty(): ros.welcome()
	else: open_spawn()
func open_spawn() -> void:
	state = "spawn"; shot = null; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; var L := spawn_points(0)
	if L.is_empty(): return
	if spawn_sel.is_empty() or not L.any(func(p): return p.n == spawn_sel.n):
		var bd := 1e18
		for p in L:
			var d := 0.0
			if player: var q := Map.local(p.x, p.z); d = Vector2(q.x - player.pos.x, q.z - player.pos.z).length_squared()
			else: d = _near_flag(p.x, p.z, func(f): return f.owner != 0)[1] * (4.0 if p.kind == "site" else 1.0)
			if d < bd: bd = d; spawn_sel = p
func _near_flag(x: float, z: float, f: Callable) -> Array:
	var b = null; var bd := 1e18
	for p in points:
		if not f.call(p) or (p.owner < 0 and not city.ok(p)): continue
		var d: float = (p.x - x) * (p.x - x) + (p.z - z) * (p.z - z)
		if d < bd: bd = d; b = p
	return [b, bd]
var over_t := 0.0
const RETURN := 600.0 # an endless match that goes on after a victory: seconds until the beaten side has its bases back
var back := [0.0, 0.0]; var told := [99, 99]; var was := "" # back: those seconds, 0 = not beaten; told: how many base buildings a side without flags had when it was last said; was: the state before the end
func main_(t: int) -> int: # base buildings that stand
	var n := 0; for s in sites[t]: for e in s.structs: if e.alive and not e.aux: n += 1
	return n
func _endless(h: float) -> void: # every two seconds. Nobody counts points: a side is beaten when it has no flag and no base left
	for t in 2:
		if back[t] > 0:
			back[t] -= h; if back[t] <= 0: _again(t)
			continue
		if points.any(func(p): return p.owner == t): told[t] = 99; continue
		var n := main_(t); if n == 0: back[t] = RETURN; save.autosave(); end_match(t == 1); return # the autosave goes on from here, too
		if n >= told[t]: continue
		told[t] = n; var s: String = "%s no flags and %d base building%s left. Without them %s beaten" % ["Red has" if t == 1 else "You have", n, "" if n == 1 else "s", "Red is" if t == 1 else "you are"]
		hud.msg(s, TEAMCSS[1 - t] if t == 1 else rep.RED); evt.note("land", s, Vector2.INF, 1 - t)
func _again(t: int) -> void: # the bases of a beaten side stand again, its defences do not
	for s in sites[t]:
		for i in s.structs.size():
			var e: Ent = s.structs[i]; if e.aux or e.alive: continue
			var k := ents.find(e); var x := make_struct(e.type, t, e.pos.x + Map.ox, e.pos.z + Map.oz, e.yaw, e.fac); ents.pop_back(); if k >= 0: ents[k] = x
			else: ents.append(x)
			x.site = s; s.structs[i] = x; col.drop(e); if is_instance_valid(e.node): e.node.queue_free()
	back[t] = 0.0; var txt: String = "Red has come back and holds its bases again" if t == 1 else "Your bases stand again"; hud.msg(txt, TEAMCSS[t]); evt.note("land", txt, Vector2.INF, 1 - t if t == 1 else 0)
func can_go_on() -> bool: return state == "end" and endless() and not net.on and not hq.two and was != ""
func go_on() -> void: # the player wants to keep playing after the end of an endless match
	if not can_go_on(): return
	state = was; was = ""; hud.end_box.hide(); if state == "dead": dead_t = .5
	if state == "play": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.msg("%s back in %d minutes" % ["Red is" if back[1] > 0 else "Your bases are", roundi(maxf(back[0], back[1]) / 60)])
func endless() -> bool: return S.mode == "capture" and int(S.pts) <= 0 # Capture points without tickets; City defence has its own, see city.gd
func beaten(t: int) -> bool: return not points.any(func(p): return p.owner == t) and not sites[t].any(func(s): return s.structs.any(func(e): return e.alive and not e.aux))
func end_match(win: bool) -> void: net.finished(win); was = state if state in ["play", "cmd", "spawn", "dead"] else ""; state = "end"; save.finished(); shot = null; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.end_text(win)
func st_alive(t: int, ty: String) -> bool:
	for s in sites[t]: for e in s.structs: if e.alive and e.type == ty: return true
	return false
func near_st(t: int, ty: String, p: Vector3, run := false) -> Ent: # run: only one that works and whose runway or quay is open
	var b: Ent = null; var bd := 1e18
	for s in sites[t]: for e in s.structs: if e.alive and e.type == ty and (not run or rep.works(e, true)): var d: float = e.pos.distance_squared_to(p); if d < bd: bd = d; b = e
	return b
func avail(t: int, ty: String, f := "") -> bool: return tech.gen(t, ty, f) >= 0 and rep.supplies(t, ty, {})
func spawn_points(t: int) -> Array:
	var L := []
	for p in points: if p.owner == t: L.append({kind = "flag", n = p.n, x = p.x, z = p.z})
	for s in sites[t]: if s.structs.any(func(e): return e.alive and not e.aux): L.append({kind = "site", n = s.n, x = s.x, z = s.z, site = s})
	for e in ents: if e.unit and e.type == "cv" and e.team == t and e.alive and ops.ok(e): var k: int = L.filter(func(q): return q.kind == "cv" and q.cv.d.n == e.d.n).size(); L.append({kind = "cv", n = e.d.n + (" 2" if k > 0 else ""), x = e.pos.x + Map.ox, z = e.pos.z + Map.oz, cv = e})
	return L
func _face(t: int, p: Vector3) -> float:
	var q = _near_flag(p.x + Map.ox, p.z + Map.oz, func(f): return f.owner != t)[0]
	if q == null: return 0.0
	var g := ppos(q); return atan2(g.x - p.x, g.z - p.z)
func spawn_pos(ty: String, t: int, sp: Dictionary, ai := false) -> Array: # [pos, yaw] or []; aircraft also get their base and the place in front of its hangars, see airops.gd
	var d := udef(t, ty); var ref := Map.local(sp.x, sp.z) if not sp.is_empty() else Vector3.ZERO
	if ty == "cv": return ops.berth_free(near_st(t, "port", ref, true))
	if d.has("draft"): return nav.spawn(ty, t, sp)
	if ty == "ship":
		return ops.ship_free(near_st(t, "port", ref, true))
	if d.dom == "jet":
		return ops.place(t, d, ty, ref, sp, ai)
	if sp.get("kind", "") == "cv": return []
	var c := ref; var r0 := 8.0; var r1 := 26.0
	if sp.get("kind", "") == "site":
		var e: Ent = null
		for ty2 in (["hq", "depot", "sam", "air"] if kind(ty) == "inf" else ["air", "depot", "hq", "sam"] if d.dom == "heli" else ["depot", "hq", "air", "sam"]):
			for q in sp.site.structs: if q.type == ty2 and q.alive: e = q; break
			if e: break
		if e == null: e = sp.site.structs[0]
		c = e.pos; r0 = e.r + 18; r1 = e.r + 55
	var x := c
	for i in 30:
		var a := randf() * TAU; var r := randf_range(r0, r1) + i * 5; x = c + Vector3(cos(a) * r, 0, sin(a) * r)
		if Map.gh(x) > 1 and not Map.wet(x) and Map.in_bounds(x) and col.room(x, 10.0 if d.dom == "heli" else 4.0, d.dom == "heli"): break
	x.y = Map.gh(x) + (25.0 if d.dom == "heli" else 0.0); return [x, _face(t, x)]
func _front_flag(t: int) -> Dictionary:
	var own := points.filter(func(p): return p.owner == t and not p.isl); if own.is_empty(): return {}
	var tot := 0.0; var w := []
	for p in own: var v: float = 1.0 / (1.0 + _near_flag(p.x, p.z, func(f): return f.owner != t)[1] / 2.25e8); tot += v; w.append(v)
	var r := randf() * tot
	for i in own.size(): r -= w[i]; if r <= 0: return own[i]
	return own[-1]
func _front_site(t: int, ty: String) -> Dictionary:
	var need = Map.meta.NEED.get(ty); var L: Array = sites[t].filter(func(s): return s.structs.any(func(e): return e.alive and not e.aux and (need == null or (e.type == need and rep.works(e)) or kind(ty) == "inf"))); if L.is_empty(): return {}
	L = L.map(func(s): return [_near_flag(s.x, s.z, func(f): return f.owner != t)[1], s]); L.sort_custom(func(a, b): return a[0] < b[0]); return L[0][1] if randf() < .7 else L[randi() % mini(3, L.size())][1]
func ai_place(t: int, ty: String) -> Dictionary: # where the AI starts a new unit
	var dom: String = udef(t, ty).dom; var sp := {}
	if t == 1 and city.on() and dom in ["ground", "heli"] and randf() < .75: sp = city.gather(); if not sp.is_empty(): return sp
	if dom == "ground" or dom == "heli":
		if dom == "ground": sp = brn.start(t, ty)
		if sp.is_empty() and dom == "ground" and randf() < .65: var f := _front_flag(t); if not f.is_empty(): sp = {kind = "flag", n = f.n, x = f.x, z = f.z}
		if sp.is_empty(): var s := _front_site(t, ty); if not s.is_empty(): sp = {kind = "site", n = s.n, x = s.x, z = s.z, site = s}
	elif dom == "sea": sp = nav.where(t, ty)
	else:
		var f := _front_flag(t); if f.is_empty(): f = _front_site(t, ty) # a side without flags still has its bases
		if not f.is_empty(): sp = {x = f.x, z = f.z}
	return sp
func ai_spawn(t: int) -> void:
	var c := cap(t); var n := 0; var cnt := {}
	for e in ents: if e.unit and e.alive and e.team == t and not e.is_player and not e.extra: n += 1; cnt[e.type] = cnt.get(e.type, 0) + 1
	for j in yard.jobs[t]: if not j.hold: n += 1; cnt[j.ty] = cnt.get(j.ty, 0) + 1
	if n >= c: yard.keep(t); return
	if n * 2 >= c and tech.saving(t): return # above half strength, research comes first
	var L := []
	for ty in ALL:
		if not avail(t, ty, tech.maker(t, ty)) or not tech.air_ok(t, ty, cnt) or cnt.get(ty, 0) >= ops.most(t, ty, true) or (ty in ops.BACK and ops.full(t, ty) != "") or (ty == "ship" and cnt.get(ty, 0) >= maxi(1, roundi(c * .05))) or (ty in ["bomber", "uavl", "sbomb", "sr71", "mc130"] and cnt.get(ty, 0) >= maxi(1, roundi(c * .025))) or (ty == "crz" and cnt.get(ty, 0) >= maxi(1, roundi(c * .025))) or (ty in ["kam", "uav", "jam", "dradar", "kamj", "dti", "d11a", "phl3", "rm70", "lcu", "rboat", "usv"] and cnt.get(ty, 0) >= maxi(1, roundi(c * .04))) or (ty in ["lcu", "usv"] and not S.mode in ["capture", "city"]): continue
		L.append([brn.mix(t, ty) * c - cnt.get(ty, 0) + randf() * .4 + ops.want(t, ty, cnt), ty])
	L.sort_custom(func(a, b): return a[0] > b[0])
	for q in L.slice(0, TRIES): if _ai_make(t, q[1]): return
const TRIES := 5 # when there is no place for what it needs most, it takes the next: otherwise one plane without a runway would keep the whole army waiting
func _ai_make(t: int, best: String) -> bool: # false: there is no place for it now
	var dom: String = udef(t, best).dom; var sp := ai_place(t, best); if sp.is_empty(): return false
	var f: String = tech.maker(t, best)
	if match_t > 0 and not yard.quick: # during the match a unit is built first, or comes from the reserve
		var q: Dictionary = yard.take(t, best); if not q.is_empty(): yard.send(t, q); return true
		if (dom == "jet" or dom == "sea") and (yard.coming(t, best) > 2 or spawn_pos(best, t, sp, true).is_empty()): return false # nowhere to put it
		yard.begin(t, best, f, ld.for_ai(t, best, f, maxi(0, tech.gen(t, best, f))), not demo and randf() < .35, ext.mark(t, false)); return true # without enough supply it saves up
	var r := spawn_pos(best, t, sp, true)
	if dom == "jet" and match_t == 0 and (r.is_empty() or randf() < .6): r = ops.aloft(t, Map.local(sp.x, sp.z)) # a match begins with some of them in the air
	if r.is_empty(): return false
	if not tr.pay(t, best, f): return true
	var u := make_unit(best, t, r[0], r[1], false, -1, f, ld.for_ai(t, best, f, maxi(0, tech.gen(t, best, f)))); if dom == "jet": ops.start(u, r)
	if tr.seats(u) > 0: tr.load_squad(u, tr.squad_size(best))
	if not demo: eye_.fresh(u, .35); ext.give(u, ext.mark(t, false))
	return true
func make_unit(ty: String, t: int, p: Vector3, yaw: float, pl := false, gen := -1, f := "", kit := "mix") -> Ent: # kit: loadout, see loads.gd
	var e := Ent.new(); e.type = ty; e.fac = only(ty) if only(ty) != "" else f if f != "" else fac(t); e.gen = gen if gen >= 0 else maxi(0, tech.gen(t, ty, e.fac)); if not FAC[e.fac].odef.has(ty): e.gen = 1
	e.kit = ld.valid(ty, e.fac, e.gen, kit); e.d = udef(t, ty, e.gen, e.fac); e.stealth = e.d.get("stealth", 1.0); e.team = t; e.pos = p; e.yaw = yaw; e.aim_yaw = yaw; e.is_player = pl; e.dom = e.d.dom; _common(e); e.fwd = Vector3(sin(yaw), 0, cos(yaw)); e.flares = int(e.d.get("flares", 0)); e.last = p; e.side = 1.0 if randf() < .5 else -1.0
	if e.dom == "jet": e.speed = e.d.spd; e.vel = e.fwd * e.speed
	ents.append(e); sync(e, 0); return e
func _common(e: Ent) -> void:
	e.kin = kind(e.type); e.hp = e.d.hp; e.r = e.d.r; e.cy = e.d.get("cy", e.r * .45); e.cls = e.d.get("cls", "struct"); e.m = Models.build(e.fac, e.type + ("_old" if e.gen == 0 else ""), e.team, e.team == 1 and (mixed(0) or S.fb == e.fac)); e.node = e.m.root; add_child(e.node); e.t = randf() * .5; big_t = 0.0 # everybody finds it from the next step on
	for w in ld.weapons(e.type, e.fac, e.gen, e.kit if e.unit else "mix", e.d.w): e.missiles = e.missiles or (w.k == "missile" and w.lock != ""); e.w.append(w); e.cool.append(0.0); e.rel.append(0.0); e.ammo.append(int(w.mag)); if not w.grp in ["quad", "hunter"]: e.max_r = maxf(e.max_r, w.rng * (1.0 if not e.unit else sto.AT if e.dom == "jet" and sto.far(w) else .8))
func make_struct(ty: String, t: int, wx: float, wz: float, yaw: float, f := "") -> Ent:
	var e := Ent.new(); e.unit = false; e.type = ty; e.fac = f if f != "" else fac(t); e.d = FAC[e.fac].sdef[ty]; e.team = t; e.yaw = yaw; e.aux = e.d.get("aux", false); _common(e); e.dom = "struct"; e.see = fort.SEE.get(ty, 8000.0); e.radar = ty in ["rds", "ciws"]; e.pos = Map.local(wx, wz, Map.height(wx, wz)); e.node.position = e.pos; e.node.rotation.y = yaw; e.aim_pitch = .7
	if ty == "port":
		var s := Vector3(sin(yaw), 0, cos(yaw))
		for r in range(900, 4000, 100): var q := e.pos + s * r; if Map.gh(q) < -9 and Map.gh(q + Vector3(40, 0, 0)) < -7 and Map.gh(q - Vector3(40, 0, 0)) < -7: e.ship_pt = Vector3(q.x, 0, q.z); break
	if ty == "hpad": e.pos.y = pads.level(wx, wz, 20.0); e.node.position = e.pos; pads.tt = 0.0
	col.add(e); lan.changed(wx, wz); ents.append(e); return e
func deploy(ty: String) -> void:
	if not avail(0, ty) or spawn_sel.is_empty() or not tech.can_pay(ty): return
	if ops.full(0, ty) != "": hud.msg(ops.full(0, ty), Color(1, .69, .66)); return
	if not rep.supplies(0, ty, spawn_sel): hud.msg(rep.why(0, ty, spawn_sel), Color(1, .69, .66)); return
	var r := spawn_pos(ty, 0, spawn_sel); if r.is_empty(): hud.msg("No river within 5 km of that place" if ty == "rboat" else "Every place there is taken, try again in a moment", Color(1, .69, .66)); return
	_origin(r[0].x + Map.ox, r[0].z + Map.oz); var p: Vector3 = Vector3(0, r[0].y, 0); player = make_unit(ty, 0, p, r[1], true, -1, "", ld.chosen(ty)); if player.dom == "jet": ops.start(player, r)
	if tech.personal(): player.paid = tech.fee(ty); tech.pts -= player.paid
	if eye_.want and eye_.can(player) and (not tech.personal() or tech.pts >= eye_.COST): eye_.fit(player); player.paid += eye_.COST if tech.personal() else 0; tech.pts -= eye_.COST if tech.personal() else 0
	ext.deploy(player)
	cam_yaw = r[1]; cam_pitch = -.12; zoom = 1; lock_c = null; lock_t = 0; out_t = 0; state = "play"; cmd.speed = 1; hud.span = 40000.0 if player.dom == "jet" or player.cls == "air" or player.dom == "sea" else 10000.0; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; hud.msg(player.d.n + nav.hint(player))
	if tr.seats(player) > 0: player.men = tr.wanted(ty)
	if (tr.seats(player) > 0 or ty == "cargo") and (tr.load_squad(player, tr.squad(player)) > 0 or tr.lack != ""): hud.msg("%s · %s" % [player.d.n, opt.t("%d soldiers on board, {G} to unload") % player.cargo.size() if tr.lack == "" else tr.lack])
func redeploy() -> void:
	if player == null or not player.alive: return
	if S.role == "command": cmd.unpossess(); return
	tech.pts += floorf(player.paid * player.hp / player.d.hp) # handing a vehicle back returns its worth
	drn.fly = null
	if player.in_v != null: player.in_v.cargo.erase(player); player.in_v = null
	tr.unload_all(player); for c in player.cargo: c.alive = false; c.node.queue_free()
	player.alive = false; player.node.queue_free(); open_spawn()
func _flag_look(p: Dictionary) -> void:
	var c: Color = TEAMCSS[p.owner] if p.owner >= 0 else Color(.85, .85, .85); p.rm.albedo_color = c; p.fm.albedo_color = c; p.fl.position.y = 4 + 10.4 * absf(p.prog)

# ================= weapons =================
func ballistic(a: Vector3, b: Vector3, v: float, g: float) -> Array:
	var dx := b.x - a.x; var dz := b.z - a.z; var d := maxf(1, sqrt(dx * dx + dz * dz)); var h := b.y - a.y; var v2 := v * v; var q := v2 * v2 - g * (g * d * d + 2 * h * v2)
	var an := PI / 4 if q < 0 else atan((v2 - sqrt(q)) / (g * d)); return [Vector3(dx / d * v * cos(an), v * sin(an), dz / d * v * cos(an)), an]
const LOB := 1.1 # radians: how steep a mortar fires
func lob(a: Vector3, b: Vector3, w: Dictionary) -> Array: # a mortar: always a high arc, the charge fits the distance. [velocity, elevation, seconds]
	var d := maxf(20, Vector2(b.x - a.x, b.z - a.z).length()); var an := LOB; var v := 0.0
	for i in 8: # flatter when even the full charge is too weak
		var c := cos(an); var q := d * tan(an) - (b.y - a.y); v = sqrt(w.g * d * d / (2 * c * c * q)) if q > 1 else w.spd * 2; if v <= w.spd: break
		an = lerpf(LOB, .82, (i + 1) / 7.0)
	v = minf(v, w.spd); return [Vector3((b.x - a.x) / d * v * cos(an), v * sin(an), (b.z - a.z) / d * v * cos(an)), an, d / (v * cos(an))]
func ready_w(u: Ent, i: int) -> bool: # a drone weapon also needs research and a free pilot, see drones.gd
	return u.cool[i] <= 0 and u.rel[i] <= 0 and u.ammo[i] > 0
func indirect(w: Dictionary) -> bool: return w.indirect or (w.k == "missile" and w.guide == "point") or w.k == "bomb" or w.k == "drone"
func _pnode(k: String) -> Node3D:
	if pool.has(k) and not pool[k].is_empty(): var n: Node3D = pool[k].pop_back(); n.visible = true; return n
	var o := MeshInstance3D.new(); var m := StandardMaterial3D.new(); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if Models.det.wpn.has(k):
		var h: Node3D = Models.weapon(k, k not in COLD); add_child(h)
		if k.begins_with("shell"): h.add_child(_pnode_box(Vector3(.1, .1, 1.3), Vector3(0, 0, -Models.wtail(k) - .7), Color(1, .75, .4)))
		return h
	if k == "tracer":
		var b := BoxMesh.new(); b.size = Vector3(.14, .14, 7); o.mesh = b; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1, .75, .4); m.emission_enabled = true; m.emission = m.albedo_color; m.emission_energy_multiplier = 3
	o.material_override = m; var h := Node3D.new(); h.add_child(o)
	add_child(h); return h
const COLD := ["toma", "cj10", "kalibr", "lrasm"] # jet engines: no flame, little smoke
func _pnode_box(s: Vector3, at: Vector3, c: Color) -> MeshInstance3D: # a glowing streak, so that a shell can be seen
	var o := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; o.mesh = b; o.position = at; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 3; o.material_override = m; return o
func look_of(w: Dictionary, u, vis: String) -> String: # which model a projectile gets
	if vis == "tracer" or Models.det.wpn.has(vis): return vis
	var k: String = w.look if w.look != "" else w.key; if Models.det.wpn.has(k): return k
	if w.k == "shell": return "shell_ap" if w.dt == "at" else "shell_nav" if u is Ent and u.dom == "sea" else "shell_he"
	return "icpt"
func _free_proj(p: Dictionary) -> void:
	p.gone = true; p.node.visible = false; if net.live: net.freed(p)
	if not pool.has(p.vis): pool[p.vis] = []
	pool[p.vis].append(p.node)
func _proj(w: Dictionary, u, team: int, p: Vector3, v: Vector3, vis: String, life: float) -> Dictionary:
	vis = look_of(w, u, vis)
	var o := {w = w, team = team, owner = u, pos = p, vel = v, vis = vis, life = life, g = 0.0, tgt = null, tpt = Vector3.INF, trail = false, turn = 0.0, mx = 0.0, spd = 0.0, loft = 0.0, gb = false, tt = 0.0, dead = false, gone = false, cos = false, itgt = null, pk = 0.0, claim = 0, city = null, off = Vector3.ZERO, age = 0.0, acc = -1.0, tip = w.tvc, arc = false, mark = null, duel = false, k = 0.0, tof = 0.0, dir = Vector3.UP, pck = 1e18, jk = -1.0, rot = randf() * TAU, lit = null, due = 0.0, hot = 0.0, no = projs.size(), node = _pnode(vis)}
	o.wing = o.node.has_meta("wings"); o.node.position = p; projs.append(o); if w.one and u is Ent and u.type == "mc130": shk.chute(o)
	return o
func fire(u: Ent, i: int, ap: Vector3, tgt: Ent, alt := {}, tm := 0.0) -> bool: # alt: another round from the same gun; tm: seconds a shell has to fly, see volley.gd
	if i >= u.w.size() or not ready_w(u, i) or u.gnd: return false
	var w: Dictionary = u.w[i] if alt.is_empty() else alt; var mp := u.center(); var tube := Vector3.ZERO
	if w.smart and (u.cool[0] > 0 or not ext.seen(u.team, tgt)): return false # the same barrel; only at an enemy the side sees
	if w.crz and (not crz.laid(u) or crz.near(u, w, ap)): crz.raise(u); return false
	if u.kin == "mlrs":
		if w.ballistic: u.up_el = art.elev(u, w, ap)
		if not art.laid(u): u.up_t = 5.0; return false # still raising the tubes
		u.up_t = 5.0; art.pose(u)
	if not u.m.mz.is_empty():
		var z: Array = u.m.mz[i] if i < u.m.mz.size() else u.m.mz[0]; mp = z[0].global_transform * z[1]; if u.kin == "mlrs" or not u.unit: tube = art.tube(z)
	var sm := 1.0 if u.is_player else 1.6; var air := u.cls == "air"; var dir := (ap - mp).normalized(); var o: Dictionary; var j: float = w.spread * sm * (spt.now(u, ap, tgt) if w.indirect and not w.smart else 1.0); u.loud = match_t + scp.LOUD
	match w.k:
		"drone":
			if not drn.launch(u, w, ap, tgt): return false
			o = drn.list[-1].px
		"bullet": dir = (dir + Vector3(0, scp.zero(u, w, ap.distance_to(mp)), 0) + fx.rv(j)).normalized(); o = _proj(w, u, u.team, mp, dir * w.spd + (u.vel if air else Vector3.ZERO), "tracer", (maxf(w.rng * 1.4, drn.FLAK * 1.1) if u.tgt != null and drn.spy_(u.tgt) and not u.is_player else w.rng * 1.4) / w.spd); o.g = 2.0; fx.muzzle(mp, .8 if w.dt == "small" else 1.6)
		"shell":
			var b := lob(mp, ap, w) if w.mort else ballistic(mp, ap, w.spd, w.g) if tm <= 0 else [vol.throw(mp, ap, w, tm, fx.rv(j * w.spd))]; o = _proj(w, u, u.team, mp, b[0] + (fx.rv(j * b[0].length()) if tm <= 0 else Vector3.ZERO), "shell", 60); o.g = w.g; fx.muzzle(mp, 5); if w.smart: o.tgt = tgt; o.tpt = ap
			if near_cam(mp, 3000): for k in 8: fx.emit(0, mp, dir * randf_range(4, 14) + fx.rv(2.5), 1.6, 1, 4.5, Color(.62, .6, .56, .5), 1.6, .6)
		"rocket": dir = (dir + fx.rv(j)).normalized(); o = _proj(w, u, u.team, mp, dir * w.spd + (u.vel if air else Vector3.ZERO), "missile", 6); o.g = w.g; o.trail = true
		"missile":
			var ld := dir
			if u.dom == "jet": ld = u.fwd
			elif u.type == "atgm": ld = (dir + Vector3(0, lift(ap.distance_to(mp)), 0)).normalized() # see _above
			elif tube != Vector3.ZERO: ld = tube
			elif w.loft > 0: var h := Vector3(ap.x - mp.x, 0, ap.z - mp.z).normalized(); ld = Vector3(h.x * .25, 1, h.z * .25).normalized() if u.dom == "sea" or w.vls else (h * .7 + Vector3.UP).normalized()
			o = _proj(w, u, u.team, mp, ld * 45.0 + (u.vel if air else Vector3.ZERO), "missile", maxf(45 if w.guide == "point" else 14, w.rng / w.spd * 2.4 + w.burn)); o.trail = not w.glide; o.mx = w.spd; o.loft = w.loft; o.spd = o.vel.length(); o.tip = w.tvc or w.vls or u.dom == "sea" or not u.unit
			if u.type == "atgm": o.rise = Vector2(mp.y, maxf(1, Vector2(ap.x - mp.x, ap.z - mp.z).length()))
			if aam.next != null: o.itgt = aam.next; o.hunt = true # at another missile
			elif tgt: o.tgt = tgt
			elif w.lock != "air":
				o.tpt = ap
				if w.scatter > 0: # unguided: most of the error is along the line of fire, and it grows with the distance
					var sa := randf() * TAU; var lf := Vector3(ap.x - mp.x, 0, ap.z - mp.z); var sr: float = w.scatter * sqrt(randf()) * clampf(lf.length() / w.rng, .25, 1) * spt.now(u, ap, tgt); lf = lf.normalized(); o.off = (lf * cos(sa) + Vector3(-lf.z, 0, lf.x) * sin(sa) * .55) * sr; o.tpt += o.off; o.tpt.y = Map.ghw(o.tpt)
				if w.ballistic and tube != Vector3.ZERO: art.launch(o, tube)
			if near_cam(mp, 3000): for k in 8: fx.emit(0, mp, fx.rv(3) + Vector3(0, 1, 0), 2, 1, 4, Color(.8, .8, .78, .5), 1.5, .6)
		"bomb":
			o = _proj(w, u, u.team, mp, u.vel + Vector3(0, -3, 0), "bomb", bmb.life(mp.y)); o.g = 9.8; if w.guide == "point": o.tpt = ap; o.gb = true
	u.cool[i] = w.rof * (1.0 if u.is_player else DF.rof) + (maxf(u.cool[i], -each_dt) if each_dt > .034 and not u.is_player else 0.0) # with the long steps of fast forward what is over counts for the next shot, or quick guns would fire less
	if w.rel > 0: u.ammo[i] -= 1; if u.ammo[i] <= 0: u.rel[i] = w.rel if not w.base else INF
	if w.smart: u.ammo[i] -= 1; u.cool[0] = maxf(u.cool[0], u.cool[i]) # nobody makes new ones
	elif w.indirect or w.scatter > 0: spt.shot(u, w, ap, tm)
	if tm > 0: vol.fired(u)
	if net.live: net.fired(o)
	fx.sfx(w.snd, mp, 1.0 if u.is_player else .8); if u.is_player and auto_shot and shot == null and w.k != "bullet" and drn.fly == null: follow(o)
	return true
func near_cam(p: Vector3, r: float) -> bool: return cam.position.distance_squared_to(p) < r * r
func turn_to(d: Vector3, to: Vector3, a: float) -> Vector3:
	var an := d.angle_to(to); if an <= a or an < 1e-4: return to
	var ax := d.cross(to); if ax.length_squared() < 1e-9: ax = Vector3.UP
	return d.rotated(ax.normalized(), a).normalized()
func seg_d2(a: Vector3, b: Vector3, c: Vector3) -> float: return Geometry3D.get_closest_point_to_segment(c, a, b).distance_squared_to(c)
func upd_projs(dt: float) -> void:
	var keep := []; aimed = nat != null and nat.fits(grid); if aimed: nat.aim()
	for p in projs:
		var dt1 := dt
		if p.w.k == "missile": # the others are never far away
			if few and not p.dead and far_shot(p):
				if (tick + p.no) % each != 0: p.due += dt; keep.append(p); continue
			dt1 += p.due; p.due = 0.0
		if not p.dead and _step_proj(p, dt1): keep.append(p); _proj_fx(p, dt1)
		else: _free_proj(p)
	projs = keep; aimed = false
func _beside(p: Vector3) -> Array: # everybody in the square of 800 m and the next ones
	var g := Vector2i(floori(p.x / 800), floori(p.z / 800)); var L := []
	for i in range(-1, 2): for k in range(-1, 2): var l = grid.get(g + Vector2i(i, k)); if l != null: L.append_array(l)
	return L
func _proj_fx(p: Dictionary, dt: float) -> void:
	var n: Node3D = p.node; var v: Vector3 = p.vel; var f := v.normalized(); var b := Basis.looking_at(-f, Vector3.RIGHT if absf(f.y) > .98 else Vector3.UP) if f.length_squared() > .5 else n.basis
	if p.w.spin > 0: p.rot = fmod(p.rot + p.w.spin * TAU * dt, TAU); b *= Basis(Vector3(0, 0, 1), p.rot) # clockwise seen from behind
	n.transform = Transform3D(b, p.pos)
	if p.wing: # a glide bomb falls clear of the plane, then its wings swing out
		var k := 1.0 - smoothstep(.5, 1.3, p.age); for q in n.get_meta("wings"): q[0].rotation.y = q[1] * k
	if p.lit != p.trail: # flame and smoke stop together
		p.lit = p.trail
		if n.has_meta("fire"): for o in n.get_meta("fire"): o.visible = p.trail
	if p.trail:
		p.tt -= dt
		if p.tt <= 0 and near_cam(p.pos, 9000): # the smoke starts behind the flame, so that the missile itself stays in view
			p.tt = .022; var l := Models.wlen(p.vis); var at: Vector3 = p.pos - f * (Models.wtail(p.vis) + clampf(l * .35, .6, 2.5)); var cold: bool = p.vis in COLD
			if not cold or p.spd < p.mx * .7: fx.emit(0, at, fx.rv(.6), 3.5 if p.w.k == "missile" else 1.2, clampf(l * .11, .22, .6), clampf(l * .8, 1.4, 3.8), Color(.86, .86, .85, .5), .8, .2)
			if not cold and not near_cam(p.pos, 250): fx.emit(1, at, p.vel * .8, .06, .9, .3, Color(1, .6, .25, 1))
const OVER := 45.0 # metres above the line of sight
func lift(d: float) -> float: return .25 * clampf((d - 150) / 250, 0, 1) # how steeply the missile of an anti-tank post starts
func _over(a: Vector3, b: Vector3, L: float) -> Vector3: # where to steer on the way from a to b to clear the hills in the next L metres
	if Map.cpp: return Map.nat.over(a, b, L)
	var h := Vector3(b.x - a.x, 0, b.z - a.z); var D := maxf(1, h.length()); h /= D; var top := 0.0
	for k in 5: var q := a + h * L * k / 4; top = maxf(top, Map.raw(q.x + Map.ox, q.z + Map.oz))
	return b if top < 3 or lerpf(a.y, b.y, L / D) > top + 150 else Vector3(a.x + h.x * L, top + 200, a.z + h.z * L)
func _above(p: Dictionary, c: Vector3) -> Vector3: # the missile of an anti-tank post climbs over houses and trees and comes down on the target. rise: height and distance at the launch
	var h := Vector3(c.x - p.pos.x, 0, c.z - p.pos.z); var dh := h.length(); var L := clampf(p.spd * .7, 50, 180); if dh < L + 40: return c
	var q := dh - L; return p.pos + h / dh * L + Vector3(0, minf(.3 * L, lerpf(c.y, p.rise.x, minf(1, q / p.rise.y)) + minf(OVER, q * .2) - p.pos.y), 0)
func _hug(a: Vector3, b: Vector3, L: float) -> Vector3: # a cruise missile follows the ground: the steepest climb that the next L metres ask for
	if Map.cpp: return Map.nat.hug(a, b, L)
	var h := Vector3(b.x - a.x, 0, b.z - a.z); var D := maxf(1, h.length()); h /= D; var up := (b.y - a.y) / D
	for k in range(1, 17): var s := L * pow(k / 16.0, 1.6); up = maxf(up, (maxf(0, Map.raw(a.x + h.x * s + Map.ox, a.z + h.z * s + Map.oz)) + 130 - a.y) / s)
	return a + h * L + Vector3(0, clampf(up, -.25, 2.5) * L, 0)
const SKIM := 90.0 # metres above the ground a cruise missile keeps on its way
func _skim(p: Dictionary, b: Vector3, L: float) -> Vector3: # like _hug, but it comes down again behind every hill instead of keeping its height as far as the target. It looks at the ground ahead five times a second
	var h := Vector3(b.x - p.pos.x, 0, b.z - p.pos.z).normalized()
	if p.get("sk_t", -1.0) <= p.age:
		var up := -INF
		if Map.cpp: up = Map.nat.skim(p.pos, h, L, SKIM)
		else: for k in range(1, 13): var s := L * pow(k / 12.0, 1.6); up = maxf(up, (maxf(0, Map.raw(p.pos.x + h.x * s + Map.ox, p.pos.z + h.z * s + Map.oz)) + SKIM - p.pos.y) / s)
		p.sk = clampf(up, -.25, 2.5); p.sk_t = p.age + .2
	return p.pos + h * L + Vector3(0, p.sk * L, 0)
func _dive(p: Dictionary, dh: float) -> Vector2: # x: how far before its target a cruise missile goes down, y: how high it is there. Behind a hill it comes from above, and it turns too wide to do that late
	if p.has("dv") and p.dv[1].distance_squared_to(p.tpt) < 2500: return p.dv[0]
	var h := Vector2(p.pos.x - p.tpt.x, p.pos.z - p.tpt.z) / maxf(1, dh); var up := .05
	if Map.cpp: up = Map.nat.dive(p.tpt, h, dh)
	else: for k in range(1, 61): var s := 60.0 * k; if s < dh: up = maxf(up, (Map.raw(p.tpt.x + h.x * s + Map.ox, p.tpt.z + h.y * s + Map.oz) + 15 + s * .03 - p.tpt.y) / s)
	up = minf(up, 1.6); var R: float = p.mx * p.mx / maxf(1, p.w.gl * GRAV); var far := maxf(maxf(700, R), R * 4.0 * up / (1 + up * up)); p.dv = [Vector2(far, up * far * 1.08), p.tpt]; return p.dv[0]
const GRAV := 9.81; const ROCKET_BURN := 1.1 # seconds; small rockets of aircraft and soldiers
func _meet(p: Dictionary, c: Vector3, v: Vector3) -> Vector3: # where a missile that keeps its speed meets a target that keeps its course
	var r: Vector3 = c - p.pos; var s: float = maxf(p.spd, p.mx * .6 if p.age < p.w.burn else 60.0); var a := v.length_squared() - s * s; var b := r.dot(v); var q := b * b - a * r.length_squared()
	return c + v * minf((-b - sqrt(q)) / a if a < 0 and q > 0 else r.length() / s, 60.0)
func _pass(p: Dictionary, e: Ent, dt: float) -> float: # how close it comes in this step, both of them moving
	var a: Vector3 = p.pos - e.center(); return Geometry3D.get_closest_point_to_segment(Vector3.ZERO, a, a + (p.vel - e.vel) * dt).length()
func thin(y: float) -> float: return clampf(exp((2000 - y) / 9000), .3, 1.3) # the air, 1 at 2 km: high up a missile keeps its speed longer
func missile_rate(p: Dictionary) -> float: # radians a second it can turn now
	var w: Dictionary = p.w; var r: float = w.gl * GRAV * minf(1, pow(p.spd / (p.mx * .8), 2)) / maxf(30, p.spd)
	return maxf(r, 1.7 * (1.0 - p.spd / p.mx)) if p.tip and (p.age < w.burn if w.tvc else p.age < 5.0) else r
func _fly_missile(p: Dictionary, tp: Vector3, dt: float) -> void: # the motor burns for some seconds, then it coasts on what speed it has; turning costs speed too. Table: src/js/motors.js
	var w: Dictionary = p.w; var dr: Vector3 = p.vel.normalized(); var on: bool = w.burn <= 0 or p.age < w.burn; p.age += dt
	if p.acc < 0: p.acc = maxf(0, p.mx - p.spd) / (w.burn if w.burn > 0 else 5.0)
	var use := 0.0
	if tp != Vector3.INF: var to: Vector3 = (tp - p.pos).normalized(); var most: float = missile_rate(p) * dt; use = minf(1, dr.angle_to(to) / maxf(most, 1e-6)); dr = turn_to(dr, to, most)
	if on: p.spd = minf(p.mx, p.spd + p.acc * dt)
	else: p.trail = false; p.spd -= (p.spd * p.spd * .75 / maxf(w.rng * .3, w.rng - w.burn * w.spd * .5) * thin(p.pos.y) + GRAV * dr.y + p.spd * .08 * use * use) * dt; if p.spd < p.mx * .22: p.life = 0.0
	p.vel = dr * maxf(20, p.spd)
func _down(a: Vector3, b: Vector3) -> Vector3: # where the way from a to b goes into the ground: a missile flies 20 m and more in one step
	if a.y < Map.gh(a): return Vector3(b.x, Map.gh(b), b.z)
	for i in 7:
		var m := (a + b) / 2
		if m.y < Map.gh(m): b = m
		else: a = m
	return Vector3(b.x, Map.gh(b), b.z)
func _step_proj(p: Dictionary, dt: float) -> bool: # false = finished
	p.life -= dt
	if p.itgt != null: return aam.step(p, dt) if p.has("hunt") else _step_icpt(p, dt)
	if p.cos: p.pos += p.vel * dt; return p.life > 0
	var w: Dictionary = p.w
	if p.mark != null: # the player locked this unit: a weapon that flies to a point follows it
		if not p.mark.alive: p.mark = null
		else: p.tpt = p.mark.center() + p.mark.vel * minf(20, p.mark.pos.distance_to(p.pos) / maxf(60, p.vel.length())) * (1.0 if p.gb else .9)
	if w.k == "missile":
		var tp := Vector3.INF
		if p.tgt:
			if not p.tgt.alive: p.tgt = null
			elif (p.w.gr or p.w.act) and p.tgt.cls == "air" and emc.lost(p): p.tpt = p.pos + p.vel.normalized() * 4000 + Vector3(randf_range(-1, 1), randf_range(-.4, .4), randf_range(-1, 1)) * 900; p.tgt = null; p.loft = 0.0
			else:
				var c: Vector3 = p.tgt.center(); var d: float = c.distance_to(p.pos); tp = _meet(p, c, p.tgt.vel); if p.tip and d > 9000 and p.tgt.cls == "air": tp.y += (d - 9000) * .16 # long shots from the ground climb first: thin air, no hills
				if p.tgt.is_player: miss_w = .3
				if p.has("rise"): tp = _above(p, tp)
				if d > 2500 and p.tgt.cls != "air" and p.owner is Ent and p.owner.dom in ["jet", "sea"]: tp = _over(p.pos, tp, minf(p.mx * 2.5, d - 1200))
				if not hulled(p.tgt) and (d < p.tgt.r + 4 or p.tgt.cls == "air" and (p.tgt.dom != "drone" or drn.spy_(p.tgt)) and d < 2.0 * p.spd * dt + 40 and _pass(p, p.tgt, dt) < p.tgt.r + 5):
					if drn.spy_(p.tgt) and randf() < drn.dud(w): p.tgt = null; p.dead = true; shot_result(p, "MISS", false); fx.boom(p.pos, 4); return false
					impact(p, p.tgt, "air"); return false # against aircraft the fuse sets it off as it flies past
				if p.duel == false and p.tgt.cls == "air" and d < war.EW_AT: p.duel = true; war.jam(p)
		if tp == Vector3.INF and p.tpt != Vector3.INF:
			tp = p.tpt; var dh := Vector2(tp.x - p.pos.x, tp.z - p.pos.z).length()
			if w.burn <= 0 and not p.arc and not w.glide and w.gl > 0 and w.spd > 0: # cruise missiles
				var dv := _dive(p, dh); var on := dh - dv.x; var top: float = tp.y + dv.y
				if on > maxf(0, top - p.pos.y) * 3.0 + p.mx * 3.0: tp = _skim(p, tp, p.mx * 9.0) # low, until it has to climb for the dive
				elif on > 0: var to := Vector3(p.pos.x - tp.x, 0, p.pos.z - tp.z) / dh; tp += to * dv.x; tp.y = minf(top, p.pos.y + .45 * on); tp = _hug(p.pos, tp, clampf(on, 600, p.mx * 9.0))
			else:
				if p.loft > 0 and (dh > 2500 or w.loftMax <= 0): tp.y += minf(dh * p.loft, w.loftMax if w.loftMax > 0 else maxf(500, dh * .22))
				if dh > 2500 and not p.arc: tp = _hug(p.pos, tp, minf(p.mx * 9.0, dh))
		if p.arc: art.fly(p, dt)
		else: _fly_missile(p, tp, dt)
	elif w.smart: ext.steer(p, dt)
	elif w.k == "rocket": p.age += dt; p.trail = p.age < ROCKET_BURN
	elif p.gb: p.vel = turn_to(p.vel.normalized(), (p.tpt - p.pos).normalized(), w.gl * 9.81 / maxf(40, p.vel.length()) * dt) * p.vel.length()
	var v: Vector3 = p.vel; if p.g > 0: v.y -= p.g * dt; p.vel = v
	var a: Vector3 = p.pos; var b := a + v * dt; p.pos = b; var h := Map.gh(b); var wall: Vector3 = col.shot(p, a, b, h); if wall != Vector3.INF: b = wall; p.pos = b
	var sl := v.length() * dt; var tm: int = p.team; var own = p.owner
	for e: Ent in nat.meet(a, b, tm) if aimed else _beside(b):
		if e.team == tm or e == own or not e.alive: continue
		if hulled(e):
			var at := hull_hit(e, a, b); if at != Vector3.INF: p.pos = at; impact(p, e, "unit"); return false
			continue
		var c: Vector3 = e.center(); if c.distance_squared_to(b) > (sl + e.r + 10) * (sl + e.r + 10): continue
		if seg_d2(a, b, c) < pow(e.r + (2.5 if w.dt == "cannon" and e.dom == "drone" else 0.0), 2):
			if e.dom == "drone" and w.k == "missile" and randf() < (nav.FUSE if p.owner is Ent and p.owner.dom == "sea" else drn.FUSE_MISS): p.tgt = null; p.dead = true; shot_result(p, "MISS", false); fx.boom(p.pos, 4); return false # small and low: the fuse often fails
			impact(p, e, "unit"); return false
	var br: Dictionary = bri.shot(a, b); if not br.is_empty() and (wall == Vector3.INF or a.distance_to(br.at) < a.distance_to(wall)): p.pos = br.at; impact(p, null, "bridge", br.b); return false
	if wall != Vector3.INF: col.strike(p); return false
	if b.y < h + 40: var rl := Map.river(b.x + Map.ox, b.z + Map.oz); if rl > h and b.y < rl: p.pos = a.lerp(b, clampf((a.y - rl) / maxf(.01, a.y - b.y), 0, 1)); p.pos.y = rl + .3; impact(p, null, "water"); return false
	if b.y < h: p.pos = _down(a, b); p.pos.y += .5; impact(p, null, "ground"); return false
	if b.y < 0 and h < 0: p.pos = a.lerp(b, clampf(a.y / maxf(.01, a.y - b.y), 0, 1)); p.pos.y = .5; impact(p, null, "water"); return false
	if p.life <= 0 or b.y > 120000: if w.splash > 0 and w.k != "bullet": impact(p, null, "air"); return false
	return p.life > 0
# ---------------- hulls: a ship is long and narrow, so shots are tested against its model instead of a ball around it ----------------
var hulls := {}
func hulled(e: Ent) -> bool: return e.type == "cv" or e.type == "ship"
func hull(e: Ent) -> Array: # [triangles of the light model, box around it, half its length]
	var k := "%s/%s/%d" % [e.fac, e.type, e.gen]
	if not hulls.has(k): var ms: Mesh = e.m.lod[0][1].mesh if e.m.has("lod") else e.m.root.mesh; var b := ms.get_aabb(); hulls[k] = [ms.generate_triangle_mesh(), b, maxf(-b.position.z, b.end.z) + 12]
	return hulls[k]
func aboard(e: Ent, p: Vector3) -> Vector3: return (p - e.pos).rotated(Vector3.UP, -e.yaw) # in the ship's own coordinates
func hull_hit(e: Ent, a: Vector3, b: Vector3) -> Vector3: # where the way from a to b meets the ship, or INF
	var H := hull(e); if seg_d2(a, b, e.pos) > H[2] * H[2]: return Vector3.INF
	var r: Dictionary = H[0].intersect_segment(aboard(e, a), aboard(e, b)); return Vector3.INF if r.is_empty() else e.pos + r.position.rotated(Vector3.UP, e.yaw)
func gap(e: Ent, p: Vector3) -> float: # metres from an explosion to the unit; of a ship to its hull, without the masts
	if not hulled(e): return e.center().distance_to(p) - e.r * .6
	var q := aboard(e, p); var B: AABB = hull(e)[1]; var top: float = ops.DECK[e.fac] if e.type == "cv" else B.end.y * .4
	return Vector3(maxf(0, absf(q.x) - B.size.x / 2), maxf(0, q.y - top), maxf(0, maxf(B.position.z - q.z, q.z - B.end.z))).length()
func touches(e: Ent, a: Vector3, b: Vector3, rad: float) -> bool: return hull_hit(e, a, b) != Vector3.INF if hulled(e) else seg_d2(a, b, e.center()) < rad * rad # something flying from a to b runs into it

func impact(p: Dictionary, hit: Ent, surf: String, on := {}) -> void: # on: the bridge it hit
	if net.live: net.impact(hit, surf)
	evt.begin(p)
	if p.city != null: evt.touch(); hunt.arrived(p)
	else: alm.open(p.w, p.team, p.pos)
	var w: Dictionary = p.w; var n := 0; var dead := 0; rep.note = ""
	if hit: damage(hit, w.dmg * Map.meta.DMUL[w.dt][hit.cls] * (w.get("strafe", 1.0) if hit.cls == "armor" else 1.0) * (shd.SURF_DMG if w.surf and hit.cls == "ship" else 1.0), p.owner, _wall(p, hit) if surf == "unit" else p.pos, w)
	elif surf == "ground": rep.ground(p.pos, w)
	if w.splash > 0: var r := splash(p.pos, w, p.owner, p.team, hit); n = r[0]; dead = r[1]; col.blast(p)
	if hit == null or hit.type != "bridge": bri.blast(p.pos, w, p.owner, on)
	alm.close(); evt.end(); burst(p, hit, surf)
	if w.k != "bullet" and p.owner and p.owner.is_player or shot and shot.p == p:
		var tot := n + (1 if hit else 0); var tx := "MISS"
		if rep.note != "" and not (hit and not hit.alive) and dead == 0: tx = "HIT · " + rep.note
		elif hit: tx = ("HIT " if hit.alive else "DESTROYED ") + hit.d.n
		elif n: tx = "SPLASH HIT · %d target%s%s" % [n, "s" if n > 1 else "", ", %d destroyed" % dead if dead else ""]
		elif p.tpt != Vector3.INF: tx += " · landed %s from the aim point" % hud.km(Vector2(p.tpt.x - p.off.x - p.pos.x, p.tpt.z - p.off.z - p.pos.z).length())
		shot_result(p, tx, tot > 0)
func burst(p: Dictionary, hit: Ent, surf: String) -> void: # what an impact looks like
	var w: Dictionary = p.w
	shk.start(p)
	if w.splash > 3: fx.boom(p.pos, w.splash * .6, surf == "water")
	elif w.splash > 0 and w.k == "bullet": # rounds of 20 mm and more burst where they hit
		if near_cam(p.pos, 2500):
			fx.emit(1, p.pos, Vector3.ZERO, .1, .9, 2.4, Color(1, .82, .45, 1)); for k in 2: fx.emit(0, p.pos, fx.rv(1.6) + Vector3(0, 1.8, 0), .8, .5, 2.2, Color(.8, .88, .92, .6) if surf == "water" else Color(.3, .28, .25, .6), 1.8)
	elif near_cam(p.pos, 700):
		if surf == "ground" or surf == "bridge": for k in 3: fx.emit(0, p.pos, fx.rv(1.2) + Vector3(0, 2.5, 0), .9, .3, 1.3, Color(.5, .45, .35, .5), 2.0)
		elif surf == "water": for k in 3: fx.emit(0, p.pos, fx.rv(1) + Vector3(0, 5, 0), .8, .3, 1.2, Color(.85, .92, .96, .7), 1.0, -12)
		elif hit: fx.emit(1, p.pos, fx.rv(3), .18, .5, .2, Color(1, .8, .4, 1))
func _wall(p: Dictionary, e: Ent) -> Vector3: # shots stop at the hit sphere of a building: follow them to where the wall is
	if e.unit: return p.pos
	var q: Vector3 = p.pos; var d: Vector3 = p.vel.normalized(); var k := 0.0
	while k < e.r * .8 and q.y > e.pos.y + 2: q += d; k += 1
	return q
func splash(pos: Vector3, w: Dictionary, o, team: int, skip: Ent) -> Array:
	var n := 0; var k := 0; var g := Vector2i(floori(pos.x / 800), floori(pos.z / 800))
	for i in range(-1, 2): for j in range(-1, 2):
		var l = grid.get(g + Vector2i(i, j)); if l == null: continue
		for e in l:
			if e == skip or e.team == team or not e.alive or foot.has(e.type): continue
			var d := gap(e, pos); if d >= w.splash: continue
			damage(e, w.dmg * clampf(1 - d / w.splash, 0, 1) * .85 * Map.meta.DMUL[w.dt][e.cls], o, pos, w); n += 1; if not e.alive: k += 1
	for s in sites[1 - team]: for e in s.structs: # airfields and ports are much larger than their hit sphere: a runway or quay counts too, but less than the buildings
		if e == skip or not e.alive or not foot.has(e.type): continue
		var d := maxf(0, e.center().distance_to(pos) - e.r * .6); var f := 1.0
		if d >= w.splash: d = off_base(e, pos); f = minf(RUNWAY, CONCRETE / maxf(1, w.dmg))
		if d < w.splash: damage(e, w.dmg * clampf(1 - d / w.splash, 0, 1) * .85 * f * Map.meta.DMUL[w.dt][e.cls], o, pos, w); n += 1; if not e.alive: k += 1
	return [n, k]
const RUNWAY := .25; const CONCRETE := 450.0 # craters close a runway (repairs.gd); destroying the base takes hits on its buildings. A large bomb in the concrete costs the base no more than CONCRETE
var foot: Dictionary: # paved areas and buildings of a base type in its own coordinates [[x0, z0, x1, z1], ...]
	get: return Map.meta.get("FOOT", {})
func off_base(e: Ent, p: Vector3) -> float: # metres from a point to the nearest part of a base
	var q := (p - e.pos).rotated(Vector3.UP, -e.yaw); var b := 1e9
	for r in foot[e.type]: b = minf(b, Vector3(maxf(maxf(r[0] - q.x, q.x - r[2]), 0), q.y, maxf(maxf(r[1] - q.z, q.z - r[3]), 0)).length())
	return b
func damage(e: Ent, amt: float, o, at := Vector3.INF, w := {}) -> void: # at, w: where and with what, for buildings
	if not e.alive or amt <= 0: return
	if e.type == "bridge": var B: Dictionary = bri.of(e); if not B.is_empty(): bri.hurt(B, amt, o)
	if e.type == "bridge": return
	alm.touch(e); evt.touch(); e.quiet_t = match_t + 15; if net.live: net.touched(e)
	if e.is_player: amt *= DF.dmg; dmg_t = minf(1, dmg_t + amt / e.d.hp * 2 + .15)
	e.hp -= amt; if e.type == "strip": e.hp = maxf(e.hp, e.d.hp * .05) # concrete cannot be destroyed, only cratered
	if o and o.is_player and e.team != o.team: hit_t = .12
	if e.hp <= 0: kill(e, o)
	elif not e.unit: rep.hit(e, amt, at, w, o)
var on_kill := Callable() # simulations count who kills what
const LOST := ["Soldiers", "Vehicles", "Aircraft", "Ships", "Defences", "Buildings", "Drones"]
static func no_stats() -> Dictionary: return {kills = 0, deaths = 0, me = false, lost = [[0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0]], seen = [0, 0, 0, 0, 0, 0, 0]} # kills, deaths: the unit the player steers, me: did the commander steer one; lost: of both sides, as in LOST; seen: the losses of Red that Blue knows about
func lost(e: Ent, by) -> void: # with or without a shooter. What is taken away without dying (retired, replaced, landed, removed in the Sandbox) does not come here
	var k := 6 if e.dom == "drone" or e.d.has("ram") or e.d.has("orbit") and not e.d.has("radar") else (5 if not e.aux or e.type in ["dep", "lab", "mine", "fact", "hpad"] else 4) if not e.unit else 0 if e.kin == "inf" else 2 if e.cls == "air" else 3 if e.dom == "sea" else 1
	stats.lost[e.team][k] += 1; if e.team == 1 and (fog.known(e) or by and by.is_player): stats.seen[k] += 1
func kill(e: Ent, by, used := false) -> void: # used: a sea drone that went off
	if not e.alive: return
	if net.live: net.killed(e, by, used)
	if not used: lost(e, by); evt.lost(e, by)
	if e.dom == "drone":
		fx.boom(e.pos, 3); if not demo and ((by and by.is_player) or (e.own and e.own.is_player)): hud.feed(by.d.n if by else "", by.team if by else -1, e.d.n, e.team)
		if by and by.is_player and by.team != e.team: tech.reward(e)
		drn.shot_down(e, by); return
	for c in e.cargo.duplicate(): c.in_v = null; c.pos = e.pos; kill(c, by)
	haul.cut(e)
	e.cargo.clear(); if e.unit: sync(e, 0)
	if on_kill.is_valid(): on_kill.call(e, by)
	e.alive = false; e.hp = 0; fx.boom(e.center(), 24 if not e.unit or e.cls == "ship" or bmr(e) else 1.5 if e.cls == "soft" else 10)
	if not e.unit: rep.lost(e); fort.fell(e)
	else: ops.lost(e); yard.lost(e)
	wr.add(e)
	if not demo and not e.aux and not endless(): tickets[e.team] -= int(e.d.get("tickets", 1)) if e.unit else 15
	var won: int = tech.bounty(e, by.team) if by and by.team != e.team else 0; if won > 0: sup[by.team] = maxf(sup[by.team], minf(tech.storage(), sup[by.team] + won))
	if not demo and (not e.aux or fog.known(e) or by and by.is_player) and (not e.unit or e.is_player or (by and by.is_player) or (player and e.pos.distance_squared_to(player.pos) < 2.25e8) or (state == "cmd" and near_cam(e.pos, 15000))): hud.feed(by.d.n + (" (You)" if by.is_player else "") if by else "", by.team if by else -1, e.d.n + (" (You)" if e.is_player else "") + (" · +%d supply" % won if won > 0 and by.team == 0 else ""), e.team)
	if by and by.is_player and by.team != e.team: stats.kills += 1; tech.reward(e)
	if e.type == "tel": hunt.killed(e, by) # may end the match, so everything is counted before
	if e.is_player: stats.deaths += 1; shot = null; state = "dead"; dead_t = 3.2; hud.killer = by.d.n if by else "crash or strike"

# ================= point defence =================
func hardness(p: Dictionary) -> float: return .16 if p.city != null else (.5 if p.jk < match_t else .32) if p.w.strat and p.w.ballistic else .8 if p.w.k == "shell" else 1.0
func shoot_down(p: Dictionary, by: Ent) -> void:
	if p.dead: return
	if net.live: net.stopped(p, by)
	alm.stopped(p, by); evt.stopped(p, by); p.dead = true; intc[by.team] += 1; if p.city != null: hunt.intercepted(p, by)
	fx.boom(p.pos, 4); shot_result(p, "INTERCEPTED by " + by.d.n, false); if not demo and (p.owner and p.owner.is_player or near_cam(by.pos, 5000)): hud.feed(by.d.n, by.team, p.w.n, p.team, "shot down")
func _step_icpt(p: Dictionary, dt: float) -> bool:
	var t: Dictionary = p.itgt; if t.dead or t.gone or p.life <= 0: return false
	t.hot = match_t + .5 # what it is after is calculated every step, see far_shot
	var d: float = t.pos.distance_to(p.pos); p.mx = 1400.0; p.age += dt; p.spd = minf(p.mx, p.spd + 330 * dt) if p.age < p.w.burn else p.spd * (1 - .012 * dt); p.trail = p.age < p.w.burn; var dr: Vector3 = turn_to(p.vel.normalized(), (_meet(p, t.pos, t.vel) - p.pos).normalized(), missile_rate(p) * dt); p.vel = dr * p.spd; var a: Vector3 = p.pos; p.pos += p.vel * dt
	if t.w.get("jink", 0) > 0 and t.arc and not t.trail and d < (p.spd + t.vel.length()) * 4 and t.pos.y > Map.ghw(t.pos) + art.DODGE: t.jk = match_t + .4
	if d > p.pck + 400: t.claim -= 1; return false # flew past
	p.pck = minf(p.pck, d)
	if seg_d2(a, p.pos, t.pos) < 3600 or d < (p.spd + t.vel.length()) * dt * 1.1:
		if randf() < p.pk * hardness(t): shoot_down(t, p.owner)
		else:
			t.claim -= 1; fx.boom(p.pos, 3)
			if t.jk > match_t and t.owner and t.owner.is_player and not demo: hud.msg("Your %s dodged an interceptor" % t.w.n, Color(.62, .96, .62))
		return false
	if p.pos.y < Map.gh(p.pos): t.claim -= 1; return false
	return true
func upd_defence(dt: float) -> void: shd.update(dt) # guns and missiles of ships and bases, see shield.gd

# ================= AI =================
func can_hit(w: Dictionary, e: Ent) -> bool: return _fits(w, e) and (not w.arm or w.k == "drone" or e.dom == "drone" or ld.emits(e))
func _fits(w: Dictionary, e: Ent) -> bool: # without asking whether its radar is on at the moment
	if w.k == "drone": return w.grp == "attack" and e.cls != "air" or w.base and e.cls != "air"
	if e.dom == "drone": return w.k == "bullet" or (w.lock == "air" and (not drn.small(e) or drn.spy_(e)))
	if w.k == "bomb" or (w.anti and e.cls != "ship") or (w.airOnly and e.cls != "air"): return false
	if w.lock == "air": return e.cls == "air" or (w.surf and e.cls == "ship")
	if e.cls == "air": return w.k == "bullet" and w.dt == "cannon"
	return e.cls == "soft" if w.dt == "small" else true
func ai_range(u: Ent, w: Dictionary) -> float: return w.rng * (.95 if w.base else 1.0 if not u.unit or u.kin == "inf" else .7 if u.dom == "ground" else .6 if u.dom == "sea" else sto.AT if u.dom == "jet" and sto.far(w) else .8)
func ai_weapon(u: Ent, e: Ent, dist: float, los: bool, need_ready := true) -> int: # the weapon that does the most damage there, -1 = none
	if u.arms_n != u.w.size(): u.arms = {}; u.arms_n = u.w.size()
	var T = u.arms.get(e.cat if e.cat >= 0 else _cat(e)); if T == null: T = _arms(u, e)
	var b := -1; var be := 0.0
	for q: Array in T: # the best first
		var f: float = q[4]; if f < be: break
		if dist > q[2] or dist < q[3] or not los and not q[5]: continue
		var i: int = q[0]; if need_ready and (u.rel[i] > 0 or u.ammo[i] <= 0): continue
		var ask: int = q[6]
		if ask > 0: # what can be different the next time
			if ask & 1 and not ld.emits(e) or ask & 2 and need_ready and not drn.ready(u, q[1]) or ask & 4 and not drn.missile(u, e, dist): continue
			if ask & 8 and pln.keeps(u, q[1]) or ask & 16 and not u.sh.is_empty() and u.sh.deck != null and u.sh.deck != e: continue # kept for a planned attack; the main gun is busy with a boat
			if ask & 32 and drn.jam_known(u.team, e.pos): f *= .01
		if b < 0 or f > be or f == be and i < b: be = f; b = i
	return b
func _cat(e: Ent) -> int: # what kind of target it is: everything about it that _arms asks for
	var k: int = ["soft", "armor", "air", "ship", "struct"].find(e.cls); var n := 8
	for q in [e.dom == "drone", e.unit, e.kin == "inf", e.d.has("ram"), drn.small(e), drn.spy_(e), nav.boat(e), e.type in ld.EMIT]:
		if q: k += n
		n *= 2
	e.cat = k; return k
func _arms(u: Ent, e: Ent) -> Array: # which weapons of u are for targets like e: [index, weapon, farthest, nearest, worth, over hills, what to ask every time]
	var L := []; var spy: bool = drn.spy_(e)
	for i in u.w.size():
		var w: Dictionary = u.w[i]; if not _fits(w, e): continue
		var far: float = drn.FLAK if w.k == "bullet" and spy and drn.flak(u) else ai_range(u, w); var near: float = w.near; var ask := 0
		if w.arm and w.k != "drone" and e.dom != "drone": ask |= 1; if not (e.type in ld.EMIT or e.cls == "ship"): continue
		if w.k == "drone": ask |= 2
		if sqd.waste(u, w, e) or w.smart or w.crz or (e.unit and u.dom == "jet" and sto.land(w)): continue # guns and rockets for soldiers; guided shells: ai_shoot; cruise missiles from the ground: cruise.gd
		if w.lock == "air" and spy: ask |= 4; if u.unit: continue # vehicles and ships: shield.gd
		if w.lock == "air" and shd.covers(u, e): continue # drones are left to its own defence
		if w.k == "missile" and w.lock != "air" and not u.dom in ["jet", "heli"]: ask |= 8
		if w.k == "shell" and u.type == "ship": ask |= 16
		if w.surf and e.cls == "ship": far = minf(far, shd.SURF); if nav.boat(e): continue
		if u.dom == "sea" and e.d.has("ram"): # no cruise missile for a sea drone, and up close the big gun cannot follow it
			if w.k == "missile": continue
			if w.k == "shell": near = maxf(near, nav.CLOSE)
		var f: float = w.dmg * Map.meta.DMUL[w.dt][e.cls]; if w.strat and e.unit and e.cls != "ship": f *= .2
		if w.k == "missile" and e.cls == "soft": f *= .3
		if w.surf and e.cls == "ship": f *= .1 # only when it has nothing better
		if w.k == "drone" and w.grp == "attack": if w.drone == "d_fiber": f *= .85
		else: ask |= 32 # radio is jammed in some places
		if f > 0: L.append([i, w, far, near, f, indirect(w), ask])
	L.sort_custom(func(a, b): return a[4] > b[4] or a[4] == b[4] and a[0] < b[0]); u.arms[e.cat] = L; return L
func needs_los(u: Ent, e: Ent) -> bool: return e.cls != "air" and not (u.dom == "jet" or (u.dom == "heli" and u.pos.y - Map.gh(u.pos) > 120))
func eye(u: Ent, e: Ent) -> bool: return Map.los(u.center() + Vector3(0, 2.5, 0), e.center() + Vector3(0, 1.2, 0))
func pick_target(u: Ent) -> void:
	if mis.quiet(u) or pln.busy(u) or raid.busy(u) or stk.flies(u): u.tgt = null; return
	if bmr(u) and (ld.bombs(u) or sto.bases(u) > 0): var bt: Ent = rep.bomb_target(u); if bt != null: u.tgt = bt; u.los = true; return
	if not u.ord.is_empty() and u.ord.tgt != null and u.ord.tgt.alive: # an ordered target comes first once it is in reach
		var o: Ent = u.ord.tgt; var od := o.pos.distance_to(u.pos); var ol := not needs_los(u, o) or eye(u, o)
		if ai_weapon(u, o, od, ol, false) >= 0 or sto.barred(u, o) or sto.waits(u, o) and sto.reach(u, o) > od or (u.dom == "jet" and o.cls != "air" and od < 15000 and ai_weapon(u, o, 500.0, true, false) >= 0): # a plane that has only guns and rockets for it goes down to him
			if u.tgt != o: u.lk = 0
			u.tgt = o; u.los = ol; return
	if u.kin == "kam": u.tgt = drn.strategic(u) if u.ammo[0] > 0 and not (u.ord.get("load", false) and u.ord.done < 0) else null; u.los = true; return
	if crz.one(u): u.tgt = null; return
	var c := []; var sp: Dictionary = spotted[u.team]; var gunner: bool = not u.unit or u.type in drn.GUNNERS or u.cls == "air"; var fl: float = maxf(u.max_r, drn.FLAK if drn.flak(u) else 0.0); var m2 := u.max_r * u.max_r; var bay: bool = bmb.may(u); if bay: fl = maxf(fl, bmb.LOOK + 3000) # guided bombs: see bombs.gd
	for e: Ent in nat.prey(1 - u.team, u.pos, fl, Map.ox, Map.oz, sp, fog.inview[u.team], match_t, u.dom == "jet") if nat != null else around(1 - u.team, u.pos, fl):
		if not e.alive or e.in_v != null: continue
		if bay and bmb.finds(u, e) and not sto.barred(u, e) and not city.no(u, e.pos): var bd := e.pos.distance_to(u.pos); c.append([bmb.worth(u, e, bd) * ld.bias(u, e), e, bd]); continue
		var d2 := e.pos.distance_squared_to(u.pos); if d2 > (fl * fl if drn.spy_(e) else m2) or (d2 > 490000 * pow(scp.veil(e), 2) and e.unit and sp.get(e, 0.0) < match_t): continue
		if e.dom == "drone" and ((d2 > 90000 and sp.get(e, 0.0) < match_t) or (d2 > 250000 and not gunner) or (u.dom == "jet" and drn.small(e))): continue
		if u.dom == "jet" and e.cls != "air" and (sto.barred(u, e) or u.ord.get("tgt") != null and u.ord.tgt.alive and u.ord.tgt != e): continue # with an order it keeps its weapons for that target
		if e.type == "strip" or not e.unit and (e.aux or u.dom != "jet") and not fog.target(u.team, e): continue # nobody of its side has found this defence, or sees this base now. Planes know where the bases are
		if ops.let_go(u, e) or u.ord.get("esc") != null and u.ord.esc.alive and not cvy.hunts(u, e): continue
		var d := sqrt(d2); if city.no(u, e.pos): continue
		if not e.unit and S.mode in ["capture", "city"] and d > 4000 and ai_weapon(u, e, d, u.dom == "jet" and e.aux, false) < 0: continue # a plane looks down on defences, no hill is in the way
		if ai_weapon(u, e, d, true, false) < 0 and not (u.dom == "jet" and e.cls != "air" and d < 6000 and ld.bombs(u)): continue
		if u.type == "heli" and e.cls == "air" and d > 1500 and ai_weapon(u, e, d, true) < 0: continue # only while a missile against aircraft is loaded
		var more: float = 1.0 + .6 * shd.claims.get(e, 0) if u.missiles and e != u.tgt else 1.0 # others have already fired a missile at it: take the next one
		c.append([d * more * ld.bias(u, e) * ops.care(u, e) * (1.8 if not e.unit else 3.0 if drn.spy_(e) else 1.0) * (.8 if e == u.tgt else 1.0), e, d])
	if u.dom == "jet" and not u.ord.is_empty() and u.ord.done >= 0 and not u.ord.ret: var mid := Map.local(u.ord.x, u.ord.z); var far: float = tr.PATCH + u.ord.pat; c = c.filter(func(q): return Vector2(q[1].pos.x - mid.x, q[1].pos.z - mid.z).length() < far) # it holds a place or patrols
	c.sort_custom(func(a, b): return a[0] < b[0]); var best: Ent = null; var los := true; var care: Ent = null
	for i in mini(12 if bay else 4, c.size()):
		var e: Ent = c[i][1]; if bay and e.cls != "air" and bmb.finds(u, e) and bmb.served(u, e):
			if care == null: care = e
			continue
		if (not needs_los(u, e) or eye(u, e)) and (e.cls != "air" or not emc.beam(u) or emc.view(u, e)): best = e; break
		if ai_weapon(u, e, c[i][2], false, false) >= 0: best = e; los = false; break
	if best == null and care != null: best = care # nothing else to do: it stays near until that one is gone, what is on the way may miss
	if best != u.tgt: u.lk = 0
	u.tgt = best; u.los = los
func pick_goal(u: Ent) -> void:
	if u.rest > match_t and u.ord.is_empty() and not u.rtb: u.goal = u.pos; u.goal_p = {}; u.path = PackedFloat64Array(); u.routed = false; return # new: stays at its base or flag for a while
	if u.ord.is_empty() and not u.rtb and u.job.has("drop"): u.goal = u.pos if u.goal == Vector3.INF else u.goal; return # a helicopter that waits for its soldiers
	if u.ord.is_empty() and not u.rtb and tr.rear(u): tr.behind(u); return
	if u.ord.is_empty() and tr.calm(u): return
	var had := u.goal_p; u.routed = false; u.path = PackedFloat64Array(); u.goal_p = {}; var au := autonomy(u.team)
	if not u.ord.is_empty() and u.ord.tgt == null and nav.boat(u): var at: Vector2 = nav.fit(u, tr.spot(u.ord)); u.goal = Map.local(at.x, at.y); return
	if not u.ord.is_empty(): u.goal = u.ord.tgt.pos if u.ord.tgt != null else Map.local(tr.spot(u.ord).x, tr.spot(u.ord).y, maxf(0, Map.height(tr.spot(u.ord).x, tr.spot(u.ord).y))); return
	if au == 0 and not (u.rtb and u.kin in ["kam", "crz"]):
		if u.goal == Vector3.INF or u.d.has("ram"): u.goal = u.pos # it stays where it was when it got no more orders
		return
	if u.rtb and not nav.boat(u): var hb: Dictionary = tr.home_base(u); if not hb.is_empty(): u.goal = tr.repair_point(u, hb); return
	if u.type in ["fpv", "jam", "dradar"] or u.kin in ["kam", "crz"] or u.d.has("orbit"): u.goal = drn.goal(u); u.gt = randf_range(100, 160)
	if u.goal != Vector3.INF and (u.type in ["fpv", "jam", "dradar"] or u.kin in ["kam", "crz"] or u.d.has("orbit")): return
	if u.kit in ["sead", "ship"] and u.dom == "jet": var lg: Vector3 = ld.goal(u); if lg != Vector3.INF: u.goal = lg; return
	if brn.leads(u): return # part of an attack in force
	if u.type == "cv": u.goal = ops.cruise(u); return
	if nav.boat(u): nav.goal(u); return
	if u.type == "cargo": u.goal = haul.goal(u); return
	if u.dom == "sea":
		for i in 120:
			var q: Array = Map.meta.SEA[randi() % int(Map.meta.SEA_N)]; var g := Map.local(q[0], q[1]); if g.distance_to(u.pos) > 45000 or (int(q[2]) != (0 if side(1 - u.team) == "th" else 1) and randf() < .6): continue
			u.goal = g; return
		u.goal = u.pos; return
	if u.team == 1 and city.on() and u.kin != "inf" and randf() < .25: var w: Ent = city.raid(u, city.HUNT); if w != null: u.goal = w.pos + Vector3(randf_range(-60, 60), 0, randf_range(-60, 60)); return
	var can: Array = nav.reach(u).filter(city.ok); var c := can.filter(func(p): return p.owner != u.team); if S.mode == "destroy":
		var L := []; for s in sites[1 - u.team]: for e in s.structs: if e.alive and not e.aux: L.append([e.pos.distance_squared_to(u.pos), e])
		if not L.is_empty(): L.sort_custom(func(a, b): return a[0] < b[0]); u.goal = (L[0] if randf() < .65 else L[randi() % mini(3, L.size())])[1].pos + Vector3(randf_range(-60, 60), 0, randf_range(-60, 60)); return
	if u.team == 0 and hunt.on() and randf() < .4: var ld: Vector3 = hunt.lead(u); if ld != Vector3.INF: u.goal = ld; return
	if u.team == 0 and ally.t > 0 and not demo: var q := Map.local(ally.x, ally.z); q.y = Map.ghw(q); if q.distance_to(u.pos) < 25000: u.goal = q + Vector3(randf_range(-30, 30), 0, randf_range(-30, 30)); return
	if tr.picks(u): tr.lift_goal(u, had); return
	var df: Array = defend[u.team].filter(func(p): return p.owner == u.team and p in can and ppos(p).distance_to(u.pos) < 20000); var fc: Array = focus[u.team].filter(func(p): return p.owner != u.team and p in can and ppos(p).distance_to(u.pos) < 80000)
	if not df.is_empty() and randf() < (.7 if u.team == 0 and city.on() else .3): c = df
	elif not fc.is_empty() and randf() < .6: c = fc
	elif c.is_empty() or randf() < .05: c = can.filter(func(p): return p.owner == u.team)
	if u.team == 1 and city.on() and u.dom != "sea" and randf() < .8: var wv: Array = city.wave(u); if not wv.is_empty() and wv[0] in can: c = wv
	if c.is_empty(): c = can if not can.is_empty() else points
	c = c.map(func(p): return [ppos(p).distance_squared_to(u.pos), p]); c.sort_custom(func(a, b): return a[0] < b[0]); var P: Dictionary = c[0][1] if randf() < .7 else c[randi() % mini(3, c.size())][1]
	u.goal_p = P; if P.owner == u.team: u.gt = randf_range(120, 240) + ppos(P).distance_to(u.pos) / maxf(5, u.d.spd) # to guard it, for some minutes
	if is_same(P, had) and u.goal != Vector3.INF and u.goal.distance_to(u.pos) < 60: return # already there
	u.goal = ppos(P) + Vector3(randf_range(-25, 25), 0, randf_range(-25, 25)); tr.hitch(u)
func aim_at(u: Ent, p: Vector3) -> void: var d := p - u.pos; u.aim_yaw = atan2(d.x, d.z); u.aim_pitch = atan2(d.y - u.cy - 1, Vector2(d.x, d.z).length())
const SNIPE := .4 # a sniper aims that much better than other soldiers
func ai_shoot(u: Ent, dt: float) -> void:
	var t := u.tgt; if t == null or not t.alive: return
	var c := t.center(); var dist := c.distance_to(u.pos); var i := ai_weapon(u, t, dist, u.los); if i < 0: return
	var w: Dictionary = u.w[i]
	if w.k == "shell" and ext.good(u, t): i = ext.slot(u); w = u.w[i] # a guided shell for something worth it
	if w.k == "drone": # the truck fires once it is parked in position
		if w.base and u.ord.is_empty() and autonomy(u.team) == 0: return # strict: only on your order
		if ready_w(u, i) and (not w.base or (u.speed < 2 and (not u.ord.is_empty() or u.goal.distance_to(u.pos) < 400))): fire(u, i, c, t)
		return
	u.lk += dt; if w.lock != "" and t.is_player: lock_w = .4
	if (w.lock != "" and u.lk < maxf(.5, w.lockT) * 1.6 / DF.react) or not ready_w(u, i): return
	if w.k == "bullet":
		if u.bp > 0: u.bp -= dt; return
		u.bc += 1; if u.bc > 8: u.bc = 0; u.bp = randf_range(.6, 1.4)
	var ac: float = spt.aid(u, c, t) if (w.indirect or w.scatter > 0) and not w.smart else 1.0; var tm: float = vol.next(u, w, c, t) if w.indirect and not u.is_player else 0.0
	if w.smart: fire(u, i, c, t); return
	if w.mort: c += t.vel * lob(u.pos, c, w)[2] * .9
	elif w.k != "missile": c += t.vel * dist / maxf(w.spd, 300) * (2.5 if w.indirect else 1.0)
	if u.type == "atgun": c.y += .7 # at the upper half: a bump in the ground hides the lower one
	if art.exact(w): c += fx.rv(art.SURE) * Vector3(1, 0, 1)
	elif w.k == "bullet" and drn.spy_(t): c += fx.rv(dist * drn.WILD)
	elif w.lock == "": c += fx.rv(minf(dist, 6000) * DF.spread * (drn.spread(u) if t.dom == "drone" else nav.LAY if t.d.has("ram") else 1.0) * (1.6 * (.35 if w.mort else 1.0) * ac if w.indirect else SNIPE if u.type == "snip" else .3 if u.type in ["mgp", "atgun"] else .4 if u.kin == "inf" and t.cls != "air" else ac) * (1.25 if t.is_player else 1.0)) * Vector3(1, .4, 1)
	if u.aux and dist < fog.FLASH: fog.find(u) # whoever is shot at sees where it comes from
	if fire(u, i, c, t if w.lock != "" else null, {}, tm) and w.lock == "air" and drn.spy_(t): drn.shots[t] = match_t
func ai_ground(u: Ent, dt: float) -> void:
	if u.ord.get("esc") != null: cvy.near(u, dt)
	var t := u.tgt; var stop := false; var slow := 1.0
	if t and t.alive:
		var d := u.pos.distance_to(t.pos); aim_at(u, t.center()); var i := ai_weapon(u, t, d, u.los, u.kin != "inf")
		if i >= 0:
			if u.w[i].k == "shell": u.aim_pitch = ballistic(u.pos, t.center(), u.w[i].spd, u.w[i].g)[1]
			if u.kin == "mlrs": u.up_t = 5.0
			stop = u.type == "spg" or u.kin == "mlrs" or (u.type == "aa" and t.cls == "air") or (u.kin == "inf" and sqd.stands(u, t, i, d)) or u.type == "fpv" or (u.kin == "kam" and (u.ord.get("tgt") != null or (u.goal != Vector3.INF and u.goal.distance_to(u.pos) < 300))); if u.type == "tank" and d < 1800: slow = .35
	else: u.aim_yaw = u.yaw; u.aim_pitch = u.erect
	if u.type == "tank" and art.waits(u) or u.kin == "crz" and crz.stays(u): stop = true
	if u.goal == Vector3.INF: pick_goal(u)
	if not u.ord.is_empty() and t != null and u.ord.tgt == t and u.los and ai_weapon(u, t, u.pos.distance_to(t.pos), true, false) >= 0: stop = true
	if not u.ord.is_empty() and u.ord.tgt == null and u.ord.pat == 0 and u.kin != "inf" and u.type != "spg" and u.kin != "mlrs": stop = false; slow = 1.0
	if u.type == "fpv" and u.ord.is_empty() and drn.flying(u): stop = true
	drive(u, dt, stop, slow)
func drive(u: Ent, dt: float, stop: bool, slow: float, _staying := true) -> void: # along u.path to u.goal, where it stops, for the AI and for the player's autopilot
	var t := u.tgt; var dx := u.goal.x - u.pos.x; var dz := u.goal.z - u.pos.z; var dd := sqrt(dx * dx + dz * dz); if dd < 14: stop = true
	if not u.routed: col.goal(u); dx = u.goal.x - u.pos.x; dz = u.goal.z - u.pos.z; dd = sqrt(dx * dx + dz * dz)
	if not u.routed: bri.lead(u) # by road, or straight across country and over the bridges
	var road := false; var lane := false
	var W_ := u.path; var H := u.hard # asked many times: a variable of its own is quicker
	while u.pi < W_.size():
		lane = u.pi / 2 < H.size() and H[u.pi / 2] == lan.LANE; var beside := .4 if lane else 2.2 # vehicles keep to one side, except between buildings
		var wx := W_[u.pi] - Map.ox; var wz := W_[u.pi + 1] - Map.oz; var k := maxi(0, u.pi - 2); var kx := W_[k] - Map.ox; var kz := W_[k + 1] - Map.oz; var sx := wx - kx; var sz := wz - kz; var l := maxf(1, sqrt(sx * sx + sz * sz)); var ex := wx - u.pos.x + sz / l * beside; var ez := wz - u.pos.z - sx / l * beside; var ed := sqrt(ex * ex + ez * ez)
		if ed < (5.0 if lane else 14.0) or (u.pi > 0 and (ex * sx + ez * sz) / l < (1.5 if lane else 4.0) and ed < (12.0 if lane else 60.0)): u.pi += 2; continue
		if u.pi > 0 and ed > (16.0 if lane else 45.0): var s := minf(l, ((u.pos.x - kx) * sx + (u.pos.z - kz) * sz) / l + (12.0 if lane else 35.0)); if s > 0: ex = kx + sx / l * s + sz / l * beside - u.pos.x; ez = kz + sz / l * s - sx / l * beside - u.pos.z
		dx = ex; dz = ez; road = u.paved(); break
	if not u.is_player and not u.cargo.is_empty() and u.ride == null and not u.job.has("seat") and not u.ord.get("full", false) and u.ord.get("esc") == null and dd < 90 and not (u.ord.is_empty() and autonomy(u.team) == 0): tr.unload_all(u, true)
	if not u.cargo.is_empty() and sqd.contact(u): sqd.dismount(u)
	var des: float = atan2(dx, dz) + (cvy.lean(u) if not road and u.ord.has("grp") else 0.0)
	var wx_ := u.pos.x + Map.ox; var wz_ := u.pos.z + Map.oz; var same := fast and absf(wx_ - u.wa_x) + absf(wz_ - u.wa_z) < 4 and absf(des - u.wa) < .06 # 16 m ahead was free a moment ago
	if not same: u.wa = des; u.wa_x = wx_; u.wa_z = wz_
	for k in 0 if same else 7:
		if k > 0: u.wa = INF
		var a := des + .6 * k * u.side; if _free(u, u.pos + Vector3(sin(a), 0, cos(a)) * 16): des = a; break # around water and steep places, always on the same side
	u.av_t -= dt; if u.av_t <= 0: col.steer(u, des, minf(dd, sqrt(dx * dx + dz * dz)), road)
	if u.av < 100: des = u.av
	var sp: float = 0.0 if stop else u.d.spd * slow * (.45 if dd < 30 else 1.0) * (1.25 if road and u.kin != "inf" else 1.0); if u.ord.has("grp") and not u.is_player: sp = cvy.pace(u, sp)
	var df := angle_difference(u.yaw, des); if lane and u.kin != "inf": sp = minf(sp, 7.0 + sqrt(dx * dx + dz * dz) * .4) * clampf(1.15 - absf(df), .16, 1.0) # between buildings: no faster than it can turn
	if u.kin == "inf": u.yaw += df * minf(1, dt * 5)
	else: u.yaw += clampf(df, -u.d.turn * dt, u.d.turn * dt); if absf(df) > 1.2: sp *= .3
	u.speed += (sp - u.speed) * minf(1, dt * 1.5); u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * u.speed; ground_move(u, dt); u.stuck += dt
	if u.stuck > 5 and u.pos.distance_to(u.last) < 4 and not stop:
		u.side = -u.side
		if u.paved(): u.pi += 2 if u.pi < u.path.size() - 4 else 0
		elif u.pi < u.path.size(): u.routed = false # off the roads every point leads to a bridge or a road: leave none out, look again
	if u.stuck > 5: u.last = u.pos; u.stuck = 0
func _free(u: Ent, q: Vector3) -> bool: # can a unit on the ground go there?
	var y := Map.gh(q); return (y > .6 or Map.river(q.x + Map.ox, q.z + Map.oz) > Map.NONE) and Map.in_bounds(q) and not city.bans(u, q) and (u.kin == "inf" or y - u.pos.y < 13)
const ROTOR := {acc = 1.0, turn = 1.0, climb = 12.0, side = .5} # a helicopter without its own line in src/js/flight.js
func ai_heli(u: Ent, dt: float) -> void:
	if u.ord.get("esc") != null: cvy.near(u, dt)
	if u.goal == Vector3.INF: pick_goal(u)
	var g := u.goal; var face := INF; var k := 1.0; var t := u.tgt; if (t == null or not t.alive) and u.ord.get("esc") == null and Vector2(g.x - u.pos.x, g.z - u.pos.z).length() > 2500: g = awy.next(u, g)
	if t and t.alive:
		var hd := Vector2(t.pos.x - u.pos.x, t.pos.z - u.pos.z).length()
		if hd < 7000: face = atan2(t.pos.x - u.pos.x, t.pos.z - u.pos.z); aim_at(u, t.center()); if hd > 4500: g = t.pos
		if hd < 1500: g = u.pos * 2 - t.pos; k = .6
		elif hd <= 4500: g = u.pos + Vector3(cos(face), 0, -sin(face)) * 60; k = .3
		var L: Array = tr.leash(u); if not L.is_empty(): var c: Vector3 = L[0]; var o := Vector2(g.x - c.x, g.z - c.z).limit_length(L[1]); g = Vector3(c.x + o.x, 0, c.z + o.y); if L[1] <= tr.HOVER: k = 1.0 # it holds a place
	var d := Vector3(g.x - u.pos.x, 0, g.z - u.pos.z); var dd := maxf(1, d.length()); var sp := minf(u.d.spd * k, dd * .8); var want := d / dd * sp; var alt := maxf(maxf(Map.ghw(u.pos + u.vel * 1.5), Map.ghw(u.pos + u.vel * 4)), Map.ghw(u.pos)) + 60
	var H: Dictionary = u.d.get("fly", ROTOR); u.vel.x += (want.x - u.vel.x) * minf(1, dt * .8 * H.acc); u.vel.z += (want.z - u.vel.z) * minf(1, dt * .8 * H.acc); u.vel.y = clampf((alt - u.pos.y) * .8, -12, maxf(12, H.climb)); u.yaw += clampf(angle_difference(u.yaw, face if face != INF else atan2(d.x, d.z) if sp > 5 else u.yaw), -1.2 * dt * H.turn, 1.2 * dt * H.turn); heli_move(u, dt)
func _wi(u: Ent, f: Callable) -> int:
	for i in u.w.size(): if f.call(u.w[i]) and ready_w(u, i): return i
	return -1
func clear_of(u: Ent, des: Vector3, gh_: float) -> Vector3: # an AI pilot close to the ground stops turning and climbs first: wings that pull sideways do not pull up. gh_: highest ground on the way
	var alt := u.pos.y - gh_
	if alt < 110: return Vector3(u.fwd.x, clampf((170 - alt) / 90, .5, 1.2), u.fwd.z).normalized()
	if u.fwd.y < 0 and alt < u.speed / turn_rate(u) * (1 - sqrt(1 - u.fwd.y * u.fwd.y)) + 90 + u.speed * -u.fwd.y * .5: return Vector3(u.fwd.x, .5, u.fwd.z).normalized() # the height a pull-up from this dive takes
	return des
const BOMB_H := 600.0 # metres above the ground from which bombers drop
func ai_jet(u: Ent, dt: float) -> void:
	if u.goal == Vector3.INF: pick_goal(u)
	var gh_ := maxf(maxf(Map.ghw(u.pos), Map.ghw(u.pos + u.vel * 4)), Map.ghw(u.pos + u.vel * 8)); var alt := u.pos.y - gh_; var des := Vector3.ZERO; var t := u.tgt; u.throttle = .6
	if t == null or not t.alive: t = bmb.early(u) if u.ord.get("tgt") != null else null
	if u.egress > 0: u.egress -= dt; des = Vector3(u.ex.x, .4, u.ex.z).normalized(); u.throttle = 1
	elif pln.flies(u): des = pln.wing(u)
	elif stk.flies(u): des = stk.steer(u)
	elif hld.waits(u): des = hld.steer(u)
	elif t and t.alive:
		var c: Vector3 = t.center() if not bmr(u) or t.unit else rep.aim_point(u, t); var to := c - u.pos; var dist := to.length(); var hd := Vector2(to.x, to.z).length(); var gun: bool = u.w[0].k == "bullet"; var so: Vector3 = sto.steer(u, t, c, dt) if t.cls != "air" else Vector3.ZERO
		if t.cls != "air" and so == Vector3.ZERO: so = bmb.steer(u, t, c)
		if t.cls == "air":
			des = (c + t.vel * minf(dist, 3000) / 900 - u.pos).normalized(); u.throttle = .9 if dist < 20000 else 1.2; var an := u.fwd.angle_to(des); var mi := _wi(u, func(w): return w.lock == "air" and dist < w.rng * .75)
			if mi >= 0 and an < .3: u.lk += dt; if t.is_player: lock_w = .4
			if mi >= 0 and an < .3 and u.lk > 1.2 / DF.react and (t.is_player or not shot_at(t, u.team)): fire(u, mi, c, t) # one missile at a time, then it looks what happened
			if gun and an < .08 and dist < 900: fire(u, 0, u.pos + u.fwd * 600 + fx.rv(4), null)
			if dist < 150: u.egress = 3; u.ex = u.fwd
		elif so != Vector3.ZERO: des = so
		elif bmr(u):
			des = Vector3(c.x - u.pos.x, 0, c.z - u.pos.z); var low := gh_ + BOMB_H; if hd > awy.descent(u, low) + 9000: des = awy.hold(u, (awy.next(u, c) if hd > 25000 else c) - u.pos); if awy.dash(u, hd - awy.descent(u, low) - 9000): u.throttle = 1.2
			else: des.y = clampf((low - u.pos.y) * .004, -.2, .3) * des.length(); des = des.normalized()
			var miss := bomb_miss(u, c)
			var am := _wi(u, func(w): return w.anti and t.cls == "ship" and dist < w.rng * .8) if t.cls == "ship" else -1
			if am >= 0: u.lk += dt; if u.lk > 2.0 / DF.react and u.fwd.angle_to(to) < .5: fire(u, am, c, t); u.lk = 0
			if u.w.size() > 1 and u.w[1].k == "bomb" and miss < 70 and ready_w(u, 1): fire(u, 1, c, null)
			elif u.w[0].k == "bomb" and miss < 110: fire(u, 0, c, null) # a stick of bombs across the target
			if hd < 60: u.egress = 9; u.ex = u.fwd
		elif hd > 1300:
			var gm := _wi(u, func(w): return w.lock == "ground" and can_hit(w, t) and not sqd.waste(u, w, t) and dist < w.rng * .8); var low: float = gh_ + (900 if gm >= 0 else 350); des = (Vector3(c.x, low, c.z) - u.pos).normalized() if hd < awy.descent(u, low, .25) + 2500 else awy.hold(u, to) # it stays high until it has to go down; guided missiles from far away, from higher up
			if awy.dash(u, hd - awy.descent(u, low, .25) - 2500): u.throttle = 1.2
			if gm >= 0 and u.fwd.angle_to(to) < .6:
				u.lk += dt; if t.is_player: lock_w = .4
				if u.lk > u.w[gm].lockT * 1.6 / DF.react: fire(u, gm, c, t); u.lk = 0
		else:
			des = to.normalized(); if des.y > -.15 and alt > 150: des.y -= .2
			des = des.normalized(); u.throttle = .55; if hd < 900 and alt > 140: var bi := _wi(u, func(w): return w.k == "bomb" and (w.guide != "" or bomb_miss(u, c) < 45)); if bi >= 0: fire(u, bi, c, null)
			if u.fwd.angle_to(to) < .07 and dist < 900: var ri := _wi(u, func(w): return w.k == "rocket"); if ri >= 0: fire(u, ri, u.pos + u.fwd * 600, null)
			if gun and u.fwd.angle_to(to) < .07 and dist < 900: fire(u, 0, u.pos + u.fwd * 600, null)
			if dist < 330 or alt < 140: u.egress = 5; u.ex = Vector3(to.x, 0, to.z).normalized()
	elif aam.chase.has(u): des = aam.steer(u)
	elif u.ord.get("esc") != null:
		des = cvy.jet(u); if not u.op.is_empty(): return
	else: # nobody to fight: at cruising height, around the air defence its side knows
		var way: Vector3 = awy.next(u, u.goal) - u.pos; des = awy.hold(u, way); if awy.dash(u, Vector2(way.x, way.z).length() - (sto.reach(u, u.ord.tgt) if u.ord.get("tgt") != null and u.ord.tgt.alive else 0.0)): u.throttle = 1.2
		elif des.y > .05: u.throttle = 1.0
		if Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() < 400: pick_goal(u)
	if not Map.in_bounds(u.pos) or city.shut(u, u.pos): des = awy.hold(u, Vector3(u.goal.x - u.pos.x, 0, u.goal.z - u.pos.z)); u.throttle = maxf(u.throttle, 1.0)
	if alt < 150 and des.y < .25: des.y = .5
	if u.pos.y > maxf(gh_ + 3000, awy.roof(u) + 1500): des.y = minf(des.y, -.2) # nothing to do up here
	des = clear_of(u, des, gh_)
	if u.flares > 0 and u.flare_cd <= 0 and randf() < dt * (1 + S.diff) and missile_on(u): drop_flares(u)
	fly(u, des.normalized(), dt)
func bomb_miss(u: Ent, c: Vector3) -> float: # how far from c an unguided bomb dropped now would land
	var vy := u.vel.y - 3; var t := (vy + sqrt(vy * vy + 19.6 * maxf(1, u.pos.y - c.y))) / 9.8; return Vector2(u.pos.x + u.vel.x * t - c.x, u.pos.z + u.vel.z * t - c.z).length()
func ai_ship(u: Ent, dt: float) -> void:
	if nav.boat(u): nav.sail(u, dt); return
	if tr.guard(u, dt) or u.type == "cv" and ops.sail(u, dt): return
	var rest: bool = tr.rests(u); if u.goal == Vector3.INF or not rest and Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length() < 200: pick_goal(u)
	var gt: Ent = u.sh.deck if not u.sh.is_empty() and u.sh.deck != null else u.tgt; if gt != null and gt.alive: aim_at(u, gt.center())
	var to: Vector3 = nav.next(u); var des := atan2(to.x - u.pos.x, to.z - u.pos.z)
	des = nav.turn(u, des)
	if not rest: u.yaw += clampf(angle_difference(u.yaw, des), -u.d.turn * dt, u.d.turn * dt)
	u.speed += ((0.0 if rest else u.d.spd * (tr.pace(u) if absf(angle_difference(u.yaw, des)) < .6 else .6)) - u.speed) * dt * .3; ship_move(u, dt); u.stuck += dt # full speed, slower through a sharp turn
	if u.stuck > 10: if not rest and u.pos.distance_to(u.last) < 20: pick_goal(u); u.side = -u.side
	if u.stuck > 10: u.last = u.pos; u.stuck = 0
func shot_at(t: Ent, team: int) -> bool: return projs.any(func(p): return p.tgt == t and p.team == team and not p.dead) # one of this side's missiles is on its way to it
func missile_on(u: Ent) -> bool:
	for p in projs: if p.tgt == u and p.pos.distance_squared_to(u.pos) < 2.25e6: return true
	return false
func warned(u: Ent, dt: float, eager: float) -> void: # the missile warning of helicopters and transports drops flares by itself
	if u.flares > 0 and u.flare_cd <= 0 and randf() < dt * eager and missile_on(u): drop_flares(u)
func drop_flares(u: Ent) -> void:
	u.flares -= 1; u.flare_cd = 3; fx.sfx("flare", u.pos)
	for k in 10: fx.emit(1, u.pos - Vector3(0, 2, 0), u.vel * .3 + fx.rv(25), 2.6, 1.3, .5, Color(1, .85, .5, 1), .6, -8)
	for p in projs: if p.tgt == u and p.pos.distance_to(u.pos) < 1800 and randf() < (war.CHAFF if p.w.rad else war.FLARE): p.tgt = null; p.tpt = u.pos + Vector3(randf_range(-30, 30), -40, randf_range(-30, 30)); p.loft = 0.0

# ================= movement =================
const REACH := 1.6 # metres over which a slope is measured: per frame, a kerb of a few centimetres would be a wall at a high frame rate
func _steep(u: Ent, low: float, y: float) -> bool: # too steep for wheels and tracks. y: the height under it
	if Map.cpp: return Map.nat.steep(u.pos, u.vel, REACH, low, y)
	var v := Vector3(u.vel.x, 0, u.vel.z); if v.length_squared() < 1e-6: return false
	return (Map.stand(u.pos + v.normalized() * REACH, low) - y) / REACH > .9
func ground_move(u: Ent, dt: float) -> void:
	if Map.cpp and (u.team != 0 or not city.on()): # the same in one call
		var man := u.kin == "inf"; var q: Vector4 = Map.nat.drive(u.pos, u.vel, dt, bri.wade(u) if u.is_player else -1.0, u.speed, man, u.vy, u.at_x if fast else INF, u.at_z, REACH); var s := int(q.w)
		if s & 1: u.speed *= .5
		u.pos.x = q.x; u.pos.z = q.z; u.vel.y = 0; u.ct -= dt; if u.ct <= 0: col.ground(u, dt)
		u.at_x = u.pos.x + Map.ox; u.at_z = u.pos.z + Map.oz
		if u.pos.x == q.x and u.pos.z == q.z:
			u.pos.y = q.y; if man: u.vy = 0.0 if s & 2 else u.vy - 22 * dt
		else: # pushed out of a house: the ground is another one
			var h0 := Map.stand(u.pos, 1.2 if man else .9); if man: u.vy -= 22 * dt; u.pos.y += u.vy * dt; if u.pos.y <= h0: u.pos.y = h0; u.vy = 0
			if not man: u.pos.y = h0
		return
	var inf := u.kin == "inf"; var low := 1.2 if inf else .9; var slow: float = bri.wade(u); var n: Vector3 = u.pos + Vector3(u.vel.x, 0, u.vel.z) * dt * slow; n.y = u.pos.y; var h := Map.stand(n, low)
	if city.bars(u, n): u.speed *= .5
	elif (h > (-.6 if inf else .4) or Map.open(n)) and (inf or not _steep(u, low, u.pos.y if fast and u.pos.x + Map.ox == u.at_x and u.pos.z + Map.oz == u.at_z else Map.stand(u.pos, low))): u.pos.x = n.x; u.pos.z = n.z
	else: u.speed *= .5
	u.ct -= dt; if u.ct <= 0: col.ground(u, dt)
	var g := h if fast and u.pos.x == n.x and u.pos.z == n.z else Map.stand(u.pos, low); u.at_x = u.pos.x + Map.ox; u.at_z = u.pos.z + Map.oz; if inf: u.vy -= 22 * dt; u.pos.y += u.vy * dt; if u.pos.y <= g: u.pos.y = g; u.vy = 0
	if not inf: u.pos.y = g
	u.vel.y = 0
func heli_move(u: Ent, dt: float) -> void:
	u.pos += u.vel * dt; var g: float = (Map.ghw(u.pos) if pads.tops.is_empty() else pads.under(u.pos)) + 1.6; if u.pos.y < g: u.pos.y = g; u.vel.y = maxf(0, u.vel.y)
	if u.pos.y < g + 40: col.heli(u, dt)
	if not u.alive: return
	u.pos.y = minf(u.pos.y, 4000); var f := u.vel.x * sin(u.yaw) + u.vel.z * cos(u.yaw); var r := -u.vel.x * cos(u.yaw) + u.vel.z * sin(u.yaw); u.pitch = lerpf(u.pitch, clampf(f / u.d.spd * .32, -.35, .35), dt * 3); u.roll = lerpf(u.roll, clampf(r / u.d.spd * .4, -.4, .4), dt * 3)
func turn_rate(u: Ent) -> float: # radians a second: what the pilot and the wings can take. Below corner speed the wings carry less
	var d := u.d; if not d.has("g"): return d.turnR * clampf(u.speed / d.spd, .5, 1.2)
	return d.g * GRAV * minf(1, pow(u.speed / (d.fly.cor if d.has("fly") else d.spd * .7), 2) * minf(1, thin(u.pos.y)) * (1.0 + .2 * flaps(u))) / maxf(30, u.speed)
# Planes: src/js/flight.js says what each one can do. The throttle asks for a speed; engine, drag, turning and climbing decide whether the plane gets there. All in m/s2.
func flaps(u: Ent) -> float: return clampf((1.5 * u.d.minSpd - u.speed) / (.2 * u.d.minSpd), 0, 1) if u.dom == "jet" and u.d.has("fly") else 0.0 # they come out by themselves when it is slow: more lift, more drag
func fastest(u: Ent) -> float: return u.d.maxSpd * (1.0 if u.d.fly.dry >= 1 else 1.15) # level flight near the ground, with afterburner if it has one
static func sound(y: float) -> float: return sqrt(401.87 * (288.15 - .0065 * clampf(y, 0, 11000))) # metres a second at this height: 340 at the sea, 295 from 11 km on
static func swept(m: float) -> float: return remap(m, .45, .75, 0, .35) * float(m > .45) if m < .75 else remap(m, .75, .9, .35, .6) if m < .9 else minf(1, remap(m, .9, 1.05, .6, 1)) # how far back wings that swing are at a Mach number, 0 to 1
func mach(u: Ent) -> float: return u.vel.length() / sound(u.pos.y)
const THIN_AIR := 11000.0 # from this height on planes reach the Mach number in src/js/flight.js
func pulls(F: Dictionary, y: float) -> float: return maxf(.1, 1.0 - .9 * pow(maxf(0, y) / F.get("pull", F.ceil), 2)) # what is left of the thrust at this height; `pull` is worked out in src/js/flight.js so that every plane gets to its `ceil`
func free_top(u: Ent) -> float: # the speed the drag is measured with: near the ground `fastest`, further up what brings the plane to its Mach number at 11 km
	var F: Dictionary = u.d.fly; var top := fastest(u); if not F.has("mach"): return top
	var T: float = F.get("hi", THIN_AIR); var v: float = F.mach * sound(T); var a := thin(T); var one := pow(minf(F.cor * 1.15, top * .85) / v / F.sus, 2) / a
	return lerpf(top, v * sqrt(a / maxf(.05, pulls(F, T) - one)), clampf(u.pos.y / T, 0, 1))
func never_over(u: Ent) -> float: # not even in a dive
	return lerpf(fastest(u) * 1.3, u.d.fly.mach * 1.05 * sound(u.pos.y), clampf(u.pos.y / u.d.fly.get("hi", THIN_AIR), 0, 1)) if u.d.fly.has("mach") else minf(fastest(u) * 1.3, u.d.fly.lim * sound(u.pos.y))
func thrust(u: Ent, burner: bool) -> float: var F: Dictionary = u.d.fly; return F.tw * GRAV * (1.0 if burner else F.dry) * pulls(F, u.pos.y)
func drag(u: Ent, n: float) -> float: # n: how many G it pulls
	var F: Dictionary = u.d.fly; var v := maxf(30, u.speed); var top := fastest(u); var vs: float = minf(F.cor * 1.15, top * .85); var a := minf(1.1, thin(u.pos.y))
	var one := (1.0 - pow(vs / top, 2)) * pow(vs / v / F.sus, 2) / a # what flying level costs; never so much that a slow plane cannot speed up again
	return F.tw * GRAV * (pow(v / free_top(u), 2) * a + minf(one, .4 * F.dry) + one * (n * n - 1.0) + .1 * flaps(u) + (.08 if ops.wheels(u) else 0.0))
func fly(u: Ent, des: Vector3, dt: float) -> void:
	var ph := atan2(u.fwd.x, u.fwd.z); var d := u.d; var real: bool = d.has("fly"); var burn: bool = real and d.fly.dry < 1 and (u.throttle > 1 or not u.is_player); var most := thrust(u, burn) if real else 0.0
	if real and des.y > 0 and u.speed < d.minSpd * 1.3: # too slow to climb like this: the nose comes down until the engine can carry it
		var lim := lerpf(clampf((most - drag(u, 1.0)) / GRAV, .12 if u.is_player else .2, 1), 1.0, clampf((u.speed / d.minSpd - 1.05) / .25, 0, 1)); var fl := Vector2(des.x, des.z)
		if des.y > lim: fl = (fl.normalized() if fl.length() > .01 else Vector2(u.fwd.x, u.fwd.z).normalized()) * sqrt(1.0 - lim * lim); des = Vector3(fl.x, lim, fl.y)
	if not u.is_player and absf(des.y) < .35: # what lies behind it: a level turn. The shortest way round would lead straight down, for heavy planes into the ground
		var df := angle_difference(ph, atan2(des.x, des.z)); if absf(df) > 2.2: var hy := ph + (1.6 if df > 0 else -1.6); var hl := sqrt(1.0 - des.y * des.y); des = Vector3(sin(hy) * hl, des.y, cos(hy) * hl)
	var tr_ := turn_rate(u) * dt; var use := minf(1, u.fwd.angle_to(des) / maxf(tr_, 1e-6)); if not real: u.speed -= 12.0 * use * use * dt
	u.gs = maxf(1, use * tr_ / maxf(dt, 1e-6) * u.speed / GRAV); var dg := drag(u, u.gs) if real else 0.0; u.fwd = turn_to(u.fwd, des, tr_); u.fwd.y = clampf(u.fwd.y, -.97, .97); u.fwd = u.fwd.normalized()
	var ts: float = lerpf(d.minSpd, d.maxSpd, clampf(u.throttle, 0, 1)) * (1.15 if u.throttle > 1 else 1.0); u.brk = 0.0
	if real:
		var need: float = (1e4 if burn and u.throttle > 1 else (ts - u.speed) * .8) + dg + GRAV * u.fwd.y; u.brk = clampf((-need - .5) / 3.5, 0, 1) if u.speed > d.minSpd * 1.1 else 0.0 # the air brake opens when no thrust at all is still too much
		u.burn = burn and need > most * d.fly.dry; u.speed = clampf(u.speed + (clampf(need, 0, most) - dg - GRAV * u.fwd.y - u.brk * 3.5) * dt, d.minSpd * .8, never_over(u))
	else: u.speed += (ts - u.speed) * dt * .5 - u.fwd.y * 9.8 * dt * .6; u.speed = clampf(u.speed, d.minSpd * .8, d.maxSpd * 1.2)
	u.vel = u.fwd * u.speed; u.pos += u.vel * dt
	u.roll = lerpf(u.roll, clampf(-angle_difference(ph, atan2(u.fwd.x, u.fwd.z)) / maxf(dt, .001) * 1.4, -1.3, 1.3), minf(1, dt * 3)); u.yaw = atan2(u.fwd.x, u.fwd.z)
	if u.is_player and ops.touch(u): return
	var h := Map.ghw(u.pos); if u.pos.y < h + 2: u.pos.y = h + 1; kill(u, null)
	elif u.pos.y < h + 45: col.jet(u, dt)
func ship_move(u: Ent, dt: float) -> void:
	if nav.boat(u): nav.move(u, dt); return
	var f := Vector3(sin(u.yaw), 0, cos(u.yaw)); var n := u.pos + f * u.speed * dt; if (Map.gh(n + f * 45 * signf(u.speed)) < -5 and Map.gh(n) < -5 and not col.ship(u, n, f) if u.type != "cv" else Map.gh(n + f * 185 * signf(u.speed)) < -9 and Map.gh(n) < -9): u.pos = n
	else: u.speed *= .5
	u.vel = f * u.speed; u.pos.y = 0
func _wheels(u: Ent, dt: float) -> void: # turning wheels, moving tracks, steered front wheels: done by the shader, close to the camera only
	if not u.m.has("move") or dt <= 0: return
	var dy := angle_difference(u.yaw0, u.yaw); u.yaw0 = u.yaw; if not near_cam(u.pos, u.m.near + 10): return
	if absf(dy) > .5: dy = 0
	u.way = fmod(u.way + u.speed * dt, 5000.0); u.turned = fmod(u.turned + dy, 1000.0); u.steer = lerpf(u.steer, clampf(atan(dy / dt * 4.0 / maxf(absf(u.speed), 3.0)) * signf(u.speed + .01), -.55, .55), minf(1, dt * 6))
	u.m.move.set_instance_shader_parameter("roll", Vector4(u.way, u.turned, u.steer, 0))
func _legs(u: Ent, dt: float) -> void: # walking and running: the legs swing in the shader, the body goes up and down
	if not u.m.has("move") or dt <= 0 or not near_cam(u.pos, u.m.near + 10): return
	var v := Vector2(u.vel.x, u.vel.z); var sp := v.length() if u.pos.y <= Map.stand(u.pos, 1.2) + .3 else 0.0; var back := v.x * sin(u.yaw) + v.y * cos(u.yaw) < -.3
	u.way = fposmod(u.way + sp * dt * (-1 if back else 1), TAU * 100 / 2.2); u.steer = lerpf(u.steer, clampf(sp / 4.5, 0, 1.15), minf(1, dt * 8))
	u.m.move.set_instance_shader_parameter("roll", Vector4(u.way, 0, 0, u.steer)); u.node.position.y += u.steer * (.05 * absf(cos(u.way * 2.2)) - .06)
const SHOWN := {ground = 4.9e7, heli = 4e8, jet = 9e8, sea = 9e8, drone = 2.5e7} # so close to the camera a unit is drawn: 7, 20, 30, 30 and 5 km, squared
func sync(u: Ent, dt: float) -> void:
	if not u.alive: return
	if u.kin == "mlrs": art.raise(u, dt)
	var n := u.node; n.position = u.pos; n.visible = u.pos.distance_squared_to(cam.position) < SHOWN[u.dom] and u != drn.fly and not ((scp.on or pil.sight) and u == player)
	if n.visible and state == "cmd" and u.team == 1 and spotted[0].get(u, 0.0) < match_t and not (shot != null and near_cam(u.pos, 3000)): n.visible = false # fog of war
	if not n.visible: return
	match u.dom:
		"ground":
			if u.kin == "inf": n.rotation = Vector3(0, u.yaw, 0); _legs(u, dt)
			else:
				var e := 3.0; var wp := Vector3(u.pos.x + Map.ox, u.pos.y, u.pos.z + Map.oz); if not fast or wp.distance_squared_to(u.nat) > (.09 if near_cam(u.pos, 1200) else 6.0): u.nat = wp; u.nn = Map.nat.slope(u.pos, e) if Map.cpp else Vector3(Map.stand(u.pos - Vector3(e, 0, 0)) - Map.stand(u.pos + Vector3(e, 0, 0)), 2 * e, Map.stand(u.pos - Vector3(0, 0, e)) - Map.stand(u.pos + Vector3(0, 0, e))).normalized()
				u.up = u.up.lerp(u.nn, minf(1, dt * 6 + .01)).normalized(); n.basis = Basis(Quaternion(Vector3.UP, u.up)) * Basis(Vector3.UP, u.yaw)
				_wheels(u, dt)
				if u.speed > 5 and randf() < dt * 14 and near_cam(u.pos, 1500): fx.emit(0, u.pos - Vector3(sin(u.yaw), 0, cos(u.yaw)) * 3.5, fx.rv(.8) + Vector3(0, .8, 0), 2.2, .7, 3, Color(.55, .48, .36, .28), 1.0)
		"heli": n.basis = Basis.from_euler(Vector3(u.pitch, u.yaw, u.roll), EULER_ORDER_YXZ)
		"drone": var side := Vector3.UP.cross(u.fwd).normalized(); n.basis = Basis(side, u.fwd.cross(side), u.fwd) * Basis(Vector3.RIGHT, .3 if u.type == "d_fpv" or u.type == "d_fiber" else 0.0)
		"jet": var x := Vector3.UP.cross(u.fwd).normalized(); n.basis = Basis(x, u.fwd.cross(x), u.fwd) * Basis(Vector3(0, 0, 1), u.roll) * Basis(Vector3.RIGHT, -u.aoa if u.is_player and not u.gnd else 0.0)
		"sea": n.rotation = Vector3(sin(match_t * .6) * .012, u.yaw, sin(match_t * .8) * .02) if u.type != "cv" else Vector3(0, u.yaw, 0)
	if u.m.has("sweep"): # wings forward for takeoff, landing and slow flight, half way back while cruising, all the way back near the speed of sound; the whole way takes 14 seconds, as in the real ones
		u.swing = move_toward(u.swing, 0.0 if ops.wheels(u) else swept(u.speed / sound(u.pos.y)), dt / 14); var sw: float = lerpf(u.m.sweep[0], u.m.sweep[1], u.swing); u.m.w1.rotation.y = sw; u.m.w2.rotation.y = -sw
	if u.m.has("gear"): u.m.gear.visible = ops.wheels(u)
	if u.m.has("dish"): u.m.dish.rotate_object_local(Vector3.UP, dt * (.63 if u.dom == "jet" else 1.4 if u.dom == "sea" else 2.1)) # search radars: 6 turns a minute in the air, 13 on ships, 20 on vehicles
	if u.m.has("p1") and (not u.gnd or u.op.get("st", "") != "serve"): for k in ["p1", "p2", "p3", "p4"]: if u.m.has(k): u.m[k].rotate_object_local(Vector3(0, 0, 1), dt * 31)
	if u.m.has("rotor"):
		if u.is_player or net.guest: pads.turn(u, dt) # else the rules do it
		var spin := 1 - u.swing * u.swing # it runs down on a helipad
		u.m.rotor.rotate_object_local(Vector3.UP, dt * 28 * spin); if u.m.has("tr"): u.m.tr.rotate_object_local(Vector3.RIGHT, dt * 40 * spin)
		if u.m.has("rotor2"): u.m.rotor2.rotate_object_local(Vector3.UP, -dt * 28 * spin) # the second one of a Chinook turns the other way
	if u.kin == "mlrs": art.pose(u)
	if u.kin == "crz": crz.pose(u)
	if u.kin in ["mlrs", "crz"]: return
	if u.m.has("turret"): u.m.turret.rotation.y = angle_difference(u.yaw, u.aim_yaw)
	if u.m.has("pivot"): var el := -clampf(vol.pitch(u, u.aim_pitch), -.25, u.m.maxE); u.m.pivot.rotation.x = el if u.type != "spg" else move_toward(u.m.pivot.rotation.x, el, dt * .8)
	if u.m.has("tset"): ext.pose(u)

# ================= player =================
func key(k: Key) -> bool: return Input.is_physical_key_pressed(opt.phys(k))
func ax(p: Key, m: Key) -> float: return (1.0 if key(p) else 0.0) - (1.0 if key(m) else 0.0)
func player_update(dt: float) -> void:
	var u := player; var d := u.d; var f := ax(KEY_W, KEY_S); var s := ax(KEY_D, KEY_A); var sh := key(KEY_SHIFT); var act := state == "play" and drn.fly == null
	if not act: f = 0; s = 0
	if guide.on: guide.hands(f, s)
	var auto: bool = guide.on
	match u.dom:
		"ground":
			if auto: guide.drive(u, dt)
			elif u.kin == "inf":
				var m = Vector3(sin(cam_yaw) * f - cos(cam_yaw) * s, 0, cos(cam_yaw) * f + sin(cam_yaw) * s).normalized() * d.spd * (1.7 if sh else 1.0); u.vel = m; u.yaw = cam_yaw; if key(KEY_SPACE) and u.pos.y <= Map.stand(u.pos, 1.2) + .05: u.vy = 7
			else: u.speed += ((d.spd * (1.25 if sh or Map.on_road(u.pos.x + Map.ox, u.pos.z + Map.oz, 5) else 1.0) if f > 0 else -d.spd * .4 if f < 0 else 0.0) - u.speed) * minf(1, dt * 1.2); u.yaw -= s * d.turn * dt * (-1 if u.speed < -.5 else 1); u.vel = Vector3(sin(u.yaw), 0, cos(u.yaw)) * u.speed
			if not auto: ground_move(u, dt)
			if act: aim_at(u, aim)
			if u.w[0].k == "shell": u.aim_pitch = ballistic(u.center(), aim, u.w[0].spd, u.w[0].g)[1]
			if u.kin == "mlrs" and act: u.up_el = art.elev(u, u.w[mini(art.sel, u.w.size() - 1)], aim)
			if u.kin == "mlrs" and act: if absf(u.speed) < 1.5 and u.up_t < 1: u.up_t = 1.0 # parked: tubes up
			if act: art.aim()
		"heli", "sea" when auto: guide.drive(u, dt); aim_at(u, aim)
		"heli":
			var H: Dictionary = d.get("fly", ROTOR); u.yaw += clampf(angle_difference(u.yaw, cam_yaw), -1.6 * dt * H.turn, 1.6 * dt * H.turn); var sp: float = d.spd * (1.3 if sh else 1.0); var fw := Vector3(sin(u.yaw), 0, cos(u.yaw)); var v: Vector3 = (fw * f * (1.0 if f > 0 else H.side) + Vector3(-fw.z, 0, fw.x) * s * H.side) * sp
			u.vel.x += (v.x - u.vel.x) * minf(1, dt * 1.1 * H.acc); u.vel.z += (v.z - u.vel.z) * minf(1, dt * 1.1 * H.acc); var up := ax(KEY_SPACE, KEY_C); u.vel.y += (up * (H.climb if up > 0 else 14.0) - u.vel.y) * minf(1, dt * 2); heli_move(u, dt); aim_at(u, aim)
		"jet" when not u.op.is_empty(): ops.player(u, dt, f, s, sh)
		"jet":
			pil.player(u, f, s, sh, dt)
		"sea": u.speed += ((d.spd if f > 0 else -d.spd * .3 if f < 0 else u.speed * .995) - u.speed) * dt * .25; u.yaw -= s * d.turn * dt * clampf(absf(u.speed) / 6, .3, 1); ship_move(u, dt); aim_at(u, aim); if not u.w.is_empty() and u.w[0].k == "shell": u.aim_pitch = ballistic(u.center(), aim, u.w[0].spd, u.w[0].g)[1]
	if not u.alive: return
	if Map.in_bounds(u.pos) and (u.cls != "air" or not city.shut(u, u.pos)): out_t = 0
	else:
		out_t += dt
		if out_t > 10: kill(u, null); return
	if not pln.jobs.is_empty() and u.dom != "jet": pln.lay(u)
	if not u.sh.is_empty() and u.sh.deck != null and u.sh.deck.alive: aim_at(u, u.sh.deck.center())
	sync(u, dt); if shot != null or not act: return
	var LW := u.w.filter(func(w): return w.lock != "")
	if pil.lock(u, dt): pass
	elif not LW.is_empty():
		var lw := {}; var b: Ent = null; var ba := .2 if u.dom == "jet" else .11
		for e in live:
			if e.team == u.team or not e.alive or drn.small(e): continue
			var c := e.center() - cam.position; var an := c.angle_to(cam_dir); if an >= ba: continue
			var cl := c.length(); var fit := {}; for w in LW: if cl <= (w.rng if e.cls == "air" or not w.surf else shd.SURF) and can_hit(w, e) and (fit.is_empty() or w.lockT < fit.lockT): fit = w
			if fit.is_empty(): continue
			if (e.cls == "air" or eye(u, e)): ba = an; b = e; lw = fit
		if b != null and b == lock_c: lock_t += dt
		else: lock_c = b; lock_t = 0
		lock_ok = b != null and lock_t >= lw.lockT
	else: lock_c = null; lock_ok = false
	var btn := [Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT), Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT), key(KEY_E), key(KEY_C)]; btn = scp.buttons(u, btn)
	if btn[0] and u.d.has("ram") and not hud.block_fire and u.speed > 1: nav.trigger(u); return
	if u.kin == "kam" and btn[1] and drn.fly == null and not hud.block_fire and ready_w(u, 0): var eb: Ent = drn.enemy_base(u); if eb != null and fire(u, 0, eb.center(), eb): hud.msg("On its way to %s, %s · T follows it" % [eb.d.n, hud.km(eb.pos.distance_to(u.pos))])
	for i in mini(4, u.w.size()) if drn.fly == null else 0: # both hands on the drone
		if not btn[i] or hud.block_fire: continue
		if u.w[i].smart: ext.shoot(u, i); continue
		if u.w[i].crz and ready_w(u, i) and not crz.laid(u): crz.raise(u); if art.hint < match_t: art.hint = match_t + 5; hud.msg("Raising the launcher" if absf(u.speed) < 1.5 else "Stop first: it fires only while it stands")
		if u.w[i].crz and not crz.laid(u): continue
		if art.ready(i): if ready_w(u, i): art.shoot(i)
		if art.ready(i): continue
		if u.kin == "mlrs" and art.sel != i: art.sel = i; u.up_el = art.elev(u, u.w[i], aim)
		if u.kin == "mlrs" and not art.laid(u) and ready_w(u, i) and u.up_t < 4.9 and art.hint < match_t: art.hint = match_t + 5; hud.msg("Raising the launcher")
		var w: Dictionary = u.w[i]
		if w.k == "drone" and w.grp in ["attack", "quad"] and drn.busy(u, w) != null: drn.take(drn.busy(u, w)); return
		if aam.takes(u, i) or pil.blocks(u, w) or not pil.release(u, w): continue
		var ap: Vector3 = pil.point(u, i, aim if not (u.dom == "jet" and w.k == "bullet") else u.pos + u.fwd * 800); var kt: Array = pil.drone_aim(u, ap) if u.kin == "kam" else []
		if not kt.is_empty(): if fire(u, i, kt[0], kt[1]): hud.msg(opt.t("On its way to %s, %s · {T} follows it") % [kt[2], hud.km(kt[0].distance_to(u.pos))])
		if not kt.is_empty(): continue
		if u.dom == "jet" and sto.land(w): ap = sto.place(u, w, ap); if ap == Vector3.INF: continue
		ap = rks.point(u, w, ap)
		if u.dom == "sea" and w.k == "shell": ap = nav.gun(u, w, ap); if not shd.table(u).is_empty(): shd.state(u).hand = match_t
		if fire(u, i, ap, lock_c if w.lock != "" and lock_ok and can_hit(w, lock_c) and lock_c.pos.distance_to(u.pos) <= w.rng else null):
			if w.lock != "": lock_t = 0
			if pil.pin != null and w.guide == "point" and u.kin != "mlrs" and pil.pin.cls != "air" and not projs.is_empty() and projs[-1].owner == u: projs[-1].mark = pil.pin
	if key(KEY_F) and u.flares > 0 and u.flare_cd <= 0: drop_flares(u)
	if tr.seats(u) > 0 or u.type == "cargo": warned(u, dt, 2.0) # transports do it by themselves, also with the player at the controls
func ground_ray(o: Vector3, d: Vector3, mx: float) -> float:
	var pr := 0.0; var t := 2.0
	while t < mx:
		var p := o + d * t; var h := Map.ghw(p) if t < 500 else maxf(0, Map.raw(p.x + Map.ox, p.z + Map.oz))
		if p.y < h:
			for j in 10: var m: float = (pr + t) / 2; var q := o + d * m; if q.y < Map.ghw(q): t = m
			else: pr = m
			return t
		pr = t; t += maxf(2, t * .025)
	return -1.0
func compute_aim() -> void:
	var o := cam.position; var t := ground_ray(o, cam_dir, 40000); if t < 0: t = 40000
	t = bri.ray(o, cam_dir, col.ray(o, cam_dir, t, maxf(0, (player.pos - o).dot(cam_dir)) + 3))
	for e in live:
		if e == player or not e.alive or e.team == 0 and e.dom == "drone": continue
		var c := e.center() - o; var a := c.dot(cam_dir); if a < 0 or a > t: continue
		var d2 := c.length_squared() - a * a; if d2 < e.r * e.r: var h := a - sqrt(e.r * e.r - d2); if h > 0 and h < t: t = h
	aim = o + cam_dir * t
func use_ability(k: String) -> void:
	if not tech.strike_ok(me, k): hud.msg("%s has to be researched first (U)" % tech.STRIKES[k], Color(1, .69, .66)); return
	if abil[k] > 0 or not (me == 1 or state == "cmd" or (state == "play" and player != null)): return
	if k == "x": scan(me, aim.x + Map.ox, aim.z + Map.oz, 20.0); hud.msg("Satellite recon: enemies within %s revealed" % hud.km(recon[me].r))
	elif k == "v": if not salvo(me, aim, player if me == 0 else null): hud.msg("No warship or naval port left to launch from"); return
	else: hud.msg("Cruise missile salvo launched")
	abil[k] = {x = 60.0, v = 90.0}[k]
func scan_r() -> float: return 12000.0 if S.mode == "hunt" else 25000.0
func scan(t: int, x: float, z: float, secs: float) -> void: recon[t] = {t = secs, x = x, z = z, r = scan_r()}; fog.t = 0
func salvo(t: int, p: Vector3, o) -> bool:
	var L := live.filter(func(e): return e.team == t and e.type == "ship"); var pt := near_st(t, "port", p, true); if L.is_empty() and pt == null: return false
	var w: Dictionary = W[udef(t, "ship", 1).w[1]]
	for k in 4: var b: Ent = L[k % L.size()] if not L.is_empty() else pt; var a := Vector3(b.pos.x + randf_range(-20, 20), 12, b.pos.z + randf_range(-20, 20)); var q := _proj(w, o, t, a, Vector3(0, 90, 0), "missile", maxf(60, a.distance_to(p) / w.spd * 1.8)); q.trail = true; q.tip = true; q.mx = w.spd; q.spd = 90.0; q.loft = .12; q.base = true; q.tpt = p + fx.rv(art.SURE) * Vector3(1, 0, 1)
	return true

# ---------------- projectile camera ----------------
func my_shots(every := false) -> Array: # every: also those of units that are not selected
	if state == "cmd":
		var L := projs.filter(func(p): return p.team == 0 and not p.dead and not p.cos and p.itgt == null and p.w.k != "bullet" and (p.w.k != "shell" or p.w.indirect)); var own := L.filter(func(p): return cmd.sel.has(p.owner)); L.append_array(drn.list.filter(func(e): return e.team == 0 and e.alive and e.wp.dmg > 0).map(func(e): return e.px)); return own if not own.is_empty() and not every else L
	return drn.list.filter(func(e): return e.alive and e.own != null and e.own.is_player and e.wp.dmg > 0).map(func(e): return e.px) + projs.filter(func(p): return not p.dead and not p.cos and (p.itgt == null or p.has("hunt")) and p.w.k != "bullet" and p.owner != null and p.owner.is_player)
func follow(p: Dictionary) -> void: shot = {p = p, oy = .3, op = -.05, d = clampf(Models.wlen(p.get("vis", "")) * 2.5, 6.0, 20.0), hold = 0.0, at = Vector3.INF, cp = Vector3.INF, txt = "", good = false, dir = p.vel.normalized()}
func cycle_shot() -> void:
	var L := my_shots()
	if L.is_empty():
		if shot == null: hud.msg("No missile, bomb or shell of yours in the air")
		elif not my_shots().has(shot.p): shot = null
		return
	var i: int = L.find(shot.p) if shot else -1; follow(L[(i - 1 + L.size()) % L.size()] if i >= 0 else L[-1])
func shot_result(p: Dictionary, tx: String, good: bool) -> void:
	if shot and shot.p == p and shot.at == Vector3.INF: shot.at = p.pos; shot.hold = 3.0; shot.txt = tx; shot.good = good; var r := 45.0 + maxf(8, p.w.splash) * 2.4; var h := Vector3(shot.dir.x, 0, shot.dir.z).normalized(); shot.cp = p.pos - h * r + Vector3(0, r * .5, 0); shot.cp.y = maxf(shot.cp.y, Map.ghw(shot.cp) + 6)
func shot_camera(dt: float) -> void:
	var p: Dictionary = shot.p; if shot.at == Vector3.INF and (p.dead or p.gone): shot_result(p, "Lost", false)
	if shot.at != Vector3.INF:
		shot.hold -= dt; cam.position = cam.position.lerp(shot.cp, minf(1, dt * 3)); cam.position.y = maxf(cam.position.y, Map.ghw(cam.position) + 3); if cam.position.distance_to(shot.at) > 1: cam.look_at(shot.at)
		if shot.hold <= 0: shot = null
		return
	shot.dir = shot.dir.lerp(p.vel.normalized(), minf(1, dt * 5)).normalized(); var y: float = atan2(shot.dir.x, shot.dir.z) + shot.oy; var pt := clampf(asin(clampf(shot.dir.y, -1, 1)) + shot.op - .12, -1.5, 1.4); var v := Vector3(sin(y) * cos(pt), sin(pt), cos(y) * cos(pt))
	cam.position = p.pos - v * shot.d + Vector3(0, shot.d * .12, 0); cam.position.y = maxf(cam.position.y, Map.ghw(cam.position) + 1.5); cam.look_at(cam.position + v)
func _unhandled_input(e: InputEvent) -> void:
	if hud.big and state == "play" and not get_tree().paused and guide.map_input(e): return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var rel: Vector2 = opt.look(e.relative)
		if shot != null:
			var tp: Vector3 = shot.p.tpt
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and tp != Vector3.INF and shot.p.w.guide == "point" and shot.p.w.gl > 0: var k: float = tp.distance_to(shot.p.pos) * .0011; var y: float = atan2(shot.dir.x, shot.dir.z) + shot.oy; tp += Vector3(sin(y), 0, cos(y)) * -rel.y * k * 2 + Vector3(-cos(y), 0, sin(y)) * rel.x * k; tp.y = Map.ghw(tp); shot.p.tpt = tp
			else: shot.oy -= rel.x * .004; shot.op = clampf(shot.op - rel.y * .004, -1.2, 1.2)
		elif state == "play": var s: float = .0022 * (.6 if zoom < 1 and not scp.on and not rks.on else 1.0) * scp.slow() * rks.slow(); cam_yaw -= rel.x * s; cam_pitch = clampf(cam_pitch - rel.y * s, -1.45, 1.2)
	elif e is InputEventMouseButton and e.pressed and state == "play":
		if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var f := .89 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.12; if shot: shot.d = clampf(shot.d * f, 6, 120)
			elif scp.on: scp.wheel(f)
			elif pil.sight: pil.wheel(f)
			elif rks.active(): rks.wheel(f)
			else: zoom = clampf(zoom * f, .45, 2.5)
	elif e is InputEventKey and e.pressed and not e.echo: _keydown(opt.logic(e.physical_keycode))
func _keydown(k: Key) -> void:
	if k == KEY_F11: opt.full_screen()
	if k == KEY_ESCAPE and (state == "play" or get_tree().paused): hud.escape(); return
	if k == KEY_U and tech.on() and state in ["spawn", "play", "cmd"] and not get_tree().paused: hud.toggle_tech(); return
	if k == KEY_L and fort.on() and state in ["spawn", "play", "cmd"] and not get_tree().paused: hud.fort.toggle(); return
	if k == KEY_O and state in ["play", "cmd"] and not get_tree().paused: hud.army.toggle(); return
	if k == KEY_F2 and state in ["play", "cmd"] and not get_tree().paused: hud.plan.toggle(); return
	if k == KEY_F3 and state in ["play", "cmd"] and not get_tree().paused: hud.raid.toggle(); return
	if k == KEY_F5 and state in ["play", "cmd"] and not get_tree().paused: hud.flights.toggle(); return
	if k == KEY_F6 and state in ["play", "cmd"] and not get_tree().paused: hud.strike.toggle(); return
	if k == KEY_F4 and state in ["play", "cmd", "spawn", "end"] and not get_tree().paused: hud.evts.toggle(); return
	if k == KEY_ESCAPE and hud.evts.box.visible: hud.evts.close(); return
	if k == KEY_I and state == "cmd" and not get_tree().paused: cmd.deploy(); return
	if shot != null and state in ["play", "cmd"] and not get_tree().paused and sht.keydown(k): return
	if state == "spawn": var i := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS].find(k); if i >= 0: deploy(ORDER[i])
	if state == "cmd" and not get_tree().paused:
		if k == KEY_ESCAPE:
			if hud.tech_box.visible: hud.toggle_tech()
			elif hud.fort.box.visible: hud.fort.toggle()
			elif hud.army.box.visible: hud.army.close()
			elif hud.plan.box.visible: hud.plan.close()
			elif hud.raid.box.visible: hud.raid.close()
			elif hud.flights.box.visible: hud.flights.close()
			elif hud.strike.box.visible: hud.strike.close()
			elif hud.intel.box.visible: hud.intel.close()
			elif shot != null: shot = null
			elif cmd.armed != "": cmd.armed = ""
			elif cmd.big: cmd.set_big(false)
			else: hud.toggle_pause()
		elif k == KEY_T:
			if shot != null: shot = null
			else: cycle_shot()
		elif k == KEY_TAB:
			if shot != null: cycle_shot()
			else: ros.next()
		else: cmd.keydown(k)
		return
	if state != "play" or still or get_tree().paused: return
	if drn.fly != null and k in [KEY_T, KEY_G]: drn.drop(); return
	match k:
		KEY_T:
			if shot: shot = null
			else: cycle_shot()
		KEY_TAB: if shot: cycle_shot()
		KEY_Y: auto_shot = not auto_shot; hud.msg("Camera follows every shot: " + ("on" if auto_shot else "off"))
		KEY_J: redeploy()
		KEY_G: tr.player_board()
		KEY_Q: order_allies()
		KEY_P: # with Shift: a light spy drone watches the marker or the crosshair
			if key(KEY_SHIFT): lit.send(Vector2(guide.mark.x, guide.mark.z) if not guide.mark.is_empty() else Vector2(aim.x + Map.ox, aim.z + Map.oz))
			else: sup_.call_in(aim)
		KEY_CTRL: pil.key()
		KEY_B: if player.dom == "jet": hud.msg("4 bomb sight · 5 rocket sight")
		else: art.toggle()
		KEY_1, KEY_2, KEY_3: cmd.fast(k - KEY_0)
		KEY_EQUAL, KEY_KP_ADD: cmd.faster(1)
		KEY_MINUS, KEY_KP_SUBTRACT: cmd.faster(-1)
		KEY_4: rks.clear(); pil.toggle_sight()
		KEY_5: rks.toggle()
		KEY_Z: vol.toggle()
		KEY_M: guide.open_map(not hud.big)
		KEY_H: hud.help = not hud.help
		KEY_K: guide.key()
		KEY_I: guide.offroad()
		KEY_BRACKETLEFT: hud.span = minf(200000, hud.span * 1.5)
		KEY_BRACKETRIGHT: hud.span = maxf(sat.LEAST, hud.span / 1.5)
		KEY_N: AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		KEY_R: for i in player.w.size(): if player.w[i].rel > 0 and not player.w[i].base and player.ammo[i] < player.w[i].mag and player.rel[i] <= 0 and not ops.stocked(player, i): player.rel[i] = player.w[i].rel
		KEY_X: guide.arm("x")
		KEY_V:
			if hud.big: guide.arm("v")
			else: use_ability("v")

func order_allies() -> void: # Q: the transport you ride in, or every ally within 25 km, goes to the crosshair
	var w := Vector2(aim.x + Map.ox, aim.z + Map.oz)
	if player.in_v != null: player.in_v.ord = tr.order_at(w.x, w.y); player.in_v.rtb = false; pick_goal(player.in_v); hud.msg("%s is on its way" % player.in_v.d.n); return
	if player.dom == "jet" or nav.boat(player): var n2: int = cvy.call_up(player, 2); hud.msg(cvy.say(player, n2), Color.WHITE if n2 > 0 else Color(1, .69, .66)); return
	if player.dom == "sea": var k: int = tr.call_escort(player, 2); hud.msg("%d destroyer%s on the way to escort you" % [k, "" if k == 1 else "s"] if k > 0 else "No free destroyer to escort you", Color.WHITE if k > 0 else Color(1, .69, .66)); return
	ally = {x = w.x, z = w.y, t = 90.0}; var n := 0
	for u in live: if u.unit and u.team == 0 and not u.is_player and u.dom != "sea" and u.dom != "jet" and u.ord.is_empty() and u.pos.distance_to(aim) < 25000: pick_goal(u); n += 1
	hud.msg("%d allies moving to your crosshair" % n)

# ================= main loop =================
var long := {cmd = .1, play = .05} # seconds: the longest step while the time runs faster
const HEAVY := 45.0 # milliseconds: fast forward gives up speed before a picture takes longer
var ran := [1, 0.0, 0] # steps in the last picture, milliseconds one takes, when it began
func _run(dt: float) -> void: # the battle goes on by dt, or by 2 or 4 times that. Faster means longer steps before it means more of them: four steps for every picture made 4x four times as heavy
	var now := Time.get_ticks_usec(); var last: float = (now - ran[2]) / 1000.0; ran[2] = now
	if still or net.wait: return
	var k: int = cmd.speed if long.has(state) else 1
	if k == 1: ran[0] = 1; step(dt); return
	var n := paces(dt * k, long[state], k, last, ran[0], ran[1]); var h := minf(dt * k / n, long[state]); var a := Time.get_ticks_usec()
	for i in n: if state != "end": step(h)
	ran[0] = n; ran[1] = lerpf(ran[1], (Time.get_ticks_usec() - a) / 1000.0 / n, .1 if ran[1] > 0 else 1.0)
static func paces(all: float, most: float, k: int, last: float, before: int, ms: float) -> int: # how many steps. With fewer of them the next picture is ready sooner, so there is less time to catch up with: that is why it looks at what would be, not only at what was
	var n := 1; while n < k and n * most < minf(all, k * maxf(1.0, last - (before - n) * ms) / 1000.0): n += 1
	while n > 1 and last - (before - n) * ms > HEAVY: n -= 1 # it cannot keep up: a second step would halve the pictures and win hardly any speed
	return n
func _process(dt: float) -> void:
	save.tick(dt); dt = minf(dt, .05); if net.on and net.guest: net.play(dt) # the other PC calculates the battle
	elif state != "end":
		_run(dt)
	fx.run = 0.0 if still or net.wait else 1.0
	if player and player.alive and Vector2(player.pos.x, player.pos.z).length() > 4000: _origin(player.pos.x + Map.ox, player.pos.z + Map.oz)
	ops.show(dt); update_camera(dt); var cw := cam.position + Vector3(Map.ox, 0, Map.oz); var alt := cam.position.y - Map.ghw(cam.position); var far: float = clampf(22000 + alt * 22, 22000, 90000) * opt.v.view / 100.0; cam.far = far * 1.1; env.fog_depth_end = far; env.fog_depth_begin = minf(1500 + alt * 3, far * .3); world.update(cw, far, dt)
	if player and player.alive and state == "play" and shot == null: compute_aim()
	world.tmat.set_shader_parameter("fog_on", 1.0 if state == "cmd" and shot == null else 0.0); _rwr(dt); hud.queue_redraw()
func update_camera(dt: float) -> void:
	scp.look()
	if (shot != null or drn.fly != null) and (rks.on or pil.sight): cam.fov = opt.v.fov # those look without the zoom of a sight
	if shot != null: shot_camera(dt); if shot != null: return
	if drn.fly != null and state == "play": # on board the drone
		cam_dir = Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)); cam.position = drn.fly.pos + Vector3(0, .25, 0); cam.look_at(cam.position + cam_dir); return
	if player and player.alive and state == "play":
		var d: Dictionary = player.in_v.d if player.in_v != null else player.d; cam_dir = Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)); var c := player.pos + Vector3(0, d.camH + player.cy * .5, 0); if player.kin == "inf" and player.in_v == null: c += Vector3(-cos(cam_yaw), 0, sin(cam_yaw)) * .9
		cam.position = c - cam_dir * d.camD * zoom; cam.position = ops.view(player, cam.position); cam.position.y = maxf(cam.position.y, Map.ghw(cam.position) + 1.5)
		if scp.on: scp.view()
		elif pil.view() or rks.view(): return
		elif cam.fov != opt.v.fov: cam.fov = opt.v.fov
	elif state == "cmd": cmd.camera(dt)
	elif state == "dead" and player: cine += dt * .3; var p := player.pos + Vector3(sin(cine), 0, cos(cine)) * 60; p.y = maxf(player.pos.y, Map.ghw(p)) + 40; cam.position = p; cam_dir = (player.pos - p).normalized()
	else:
		cine += dt * .04; var F: Dictionary = spawn_sel if state == "spawn" and not spawn_sel.is_empty() else points.filter(func(p): return p.n == "Preah Vihear")[0]; var c := Map.local(F.x, F.z, Map.height(F.x, F.z)); var r := 420.0 if state == "spawn" else 1500.0
		if state != "spawn" and not Map.meta.TEMPLES.is_empty(): var M: Dictionary = Map.meta.TEMPLES[0]; c = Map.local(M.x - 20, M.z - 150, Map.height(M.x - 20, M.z - 150)); r = 520.0 # around the temple of Preah Vihear
		if Vector2(c.x, c.z).length() > 9000: _origin(F.x, F.z); c = Map.local(F.x, F.z, c.y)
		var p := c + Vector3(sin(cine) * r, r * .35, cos(cine) * r); p.y = maxf(p.y, Map.ghw(p) + 80); cam.position = p; cam_dir = (c - p).normalized()
	if fx.shake > 0: cam.position += fx.rv(fx.shake * .5)
	cam.look_at(cam.position + cam_dir)
func _rwr(dt: float) -> void: # missile warning: beeps speed up as the missile closes in
	if state != "play" or still or not player.alive: return
	lock_w = maxf(0, lock_w - dt); beep_t -= dt; var n := 1e9
	for p in projs: if p.tgt == player: n = minf(n, p.pos.distance_to(player.pos))
	if beep_t > 0: return
	if n == 1e9 and lock_w <= 0:
		for e in drn.list: if e.alive and e.tgt == player and e.wp.dmg > 0 and drn.known(e, 0): fx.beep(950); beep_t = clampf(e.pos.distance_to(player.pos) / 1500, .12, .8); return
	if n < 1e9: fx.beep(2100 if n < 400 else 1700); beep_t = clampf(n / 1600, .07, .5)
	elif lock_w > 0: fx.beep(950); beep_t = .55
# ---------------- far from everybody: calculated every third step, with the time added up (setting "few", off = everything every step as before) ----------------
const EACH := 3          # so many steps in one, 2 when the steps are long already
var away := {heli = 6000.0, jet = 15000.0} # metres from the camera: closer aircraft are always calculated. They are drawn further than that, but there three steps at once are a pixel or two
const UNSEEN := 3500.0   # metres from the camera: closer units are always calculated
const HIDDEN := 9000.0   # the same for missiles, whose smoke is seen further
const CLOSE_BY := 5000.0 # size of the squares in `big`: a missile with an enemy in its square or the next ones is calculated every step
var tick := 0; var each := EACH; var each_dt := 0.0; var few := true; var big := [{}, {}]; var sides := [[], []]; var big_t := 0.0 # by team: 5 km square: its units and buildings; all of them
var nat = null; var nat_ = null; var aimed := false; var flags_at := PackedFloat64Array() # these lists in C++ (native/src/sf_units.cpp, docs/CPP.md), null = in GDScript as below; aimed: projectiles are being moved, nobody else is; the places of the flags
var fast := true; var pp := [PackedVector2Array(), PackedVector2Array()]; var pr := [[], []] # packed lists in the order of `sides`: places in world metres, and how far each one could see at most (squared): aircraft, ships, the rest. Running through them costs a tenth of asking the units themselves (setting "fast")
func _native(on: bool) -> void: # may come in the middle of a match
	if on and nat_ == null: nat_ = ClassDB.instantiate("SFUnits")
	nat = nat_ if on else null; if not live.is_empty(): big_t = 0.0; _sort_big(0.0); _cells()
func _cells() -> void: # grid: who is in which square of 800 m
	if nat != null: grid = nat.grid(live); return
	grid.clear()
	for e in live: var g := Vector2i(floori(e.pos.x / 800), floori(e.pos.z / 800)); if grid.has(g): grid[g].append(e)
	else: grid[g] = [e]
func _sort_big(dt: float) -> void: # who is where, roughly, four times a second
	big_t -= dt; if big_t > 0: return
	big_t = .25
	if nat != null:
		for e in nat.sort(live, Map.ox, Map.oz): nat.most(e, _most(e), _ears(e))
		return
	big = [{}, {}]; sides = [[], []]
	for e in live:
		var k := Vector2i(floori((e.pos.x + Map.ox) / CLOSE_BY), floori((e.pos.z + Map.oz) / CLOSE_BY)); var B: Dictionary = big[e.team]; sides[e.team].append(e)
		if B.has(k): B[k].append(e)
		else: B[k] = [e]
	if not fast: return
	for t in 2:
		var P := PackedVector2Array(); var A := PackedFloat32Array(); var V := PackedFloat32Array(); var G := PackedFloat32Array()
		for e: Ent in sides[t]: var m := _most(e); P.append(Vector2(e.pos.x + Map.ox, e.pos.z + Map.oz)); A.append(m.x * m.x); V.append(m.y * m.y); G.append(m.z * m.z)
		pp[t] = P; pr[t] = [A, V, G]
func _most(o: Ent) -> Vector3: # how far it sees an aircraft or drone, a ship or sea drone, anything else, under the best conditions: never less than _spot() finds, 400 m more because the places are up to a quarter of a second old
	if o.far_e == o.see and o.far_r == o.radar: return o.far_s
	o.far_e = o.see; o.far_r = o.radar; o.far_s = _most_(o); return o.far_s
func _ears(o: Ent) -> float: # how far a plane with anti-radar missiles hears a radar, see fog.gd
	var r := 0.0; if o.dom == "jet": for w in o.w: if w.arm: r = maxf(r, w.rng)
	return r
func _most_(o: Ent) -> Vector3:
	var a := 9000.0; var s := 15000.0; var g := 3000.0
	match o.dom:
		"struct": a = maxf(8000, o.see); s = 3000.0
		"sea": a = 45000.0; s = 40000.0; g = 12000.0
		"jet": a = maxf(9000, o.d.get("air", 25000.0)); s = 30000.0; g = 7000.0
		"heli": a = 10000.0; s = 6000.0; g = 6000.0
	if o.d.has("eyes"): s *= maxf(1, o.d.eyes); g *= maxf(1, o.d.eyes)
	if o.type == "wtow": a = maxf(a, eye_.TOWER.air); s = maxf(s, eye_.TOWER.ship); g = maxf(g, eye_.TOWER.armor)
	if o.type == "aa": a *= 2.5
	if o.d.has("radar"): a = maxf(a, o.d.radar[0]); s = maxf(s, o.d.radar[1])
	if o.d.has("sight"): a = maxf(a, o.d.sight); s = maxf(s, o.d.sight * 1.5); g = maxf(g, o.d.sight)
	if o.type in ["dradar", "rdn"]: a = maxf(a, drn.RADAR)
	if o.radar: a = maxf(a, maxf(eye_.FAST, eye_.PLANE))
	return Vector3(maxf(a, drn.HEARS.get(o.type, 0.0)), s, g) + Vector3.ONE * 400
func around(t: int, p: Vector3, r: float) -> Array: # everybody of team t who may be within r metres: a few more, never one less
	if nat != null: return nat.around(t, p, r, Map.ox, Map.oz)
	r += 300.0; if r > CLOSE_BY * 2.5: return sides[t]
	var x := p.x + Map.ox; var z := p.z + Map.oz; var L := []
	for i in range(floori((x - r) / CLOSE_BY), floori((x + r) / CLOSE_BY) + 1): for j in range(floori((z - r) / CLOSE_BY), floori((z + r) / CLOSE_BY) + 1): var c = big[t].get(Vector2i(i, j)); if c != null: L.append_array(c)
	return L
func far_air(u: Ent) -> bool: # a plane or helicopter on its way, with nothing after it
	if u.tgt != null or u.is_player or u.quiet_t >= match_t or u.dom != "heli" and (u.gnd or not u.op.is_empty()): return false
	var r: float = away[u.dom] * maxf(1.0, opt.v.fov / cam.fov); if near_cam(u.pos, r) or shd.claims.has(u) or mis.jobs.has(u) or pln.busy(u) or net.live and net.watched(u.pos, r): return false
	if u.dom == "heli": return u.goal != Vector3.INF and (Vector2(u.goal.x - u.pos.x, u.goal.z - u.pos.z).length_squared() > 2.5e5 or u.vel.length_squared() < 1)
	return u.type != "cargo" and u.egress <= 0 and u.ord.get("esc") == null and not aam.chase.has(u) and u.pos.y > Map.ghw(u.pos) + 400
func far_off(u: Ent) -> bool: # nobody looks at it and it has nothing to shoot at
	if away.has(u.dom): return far_air(u)
	return (u.dom == "ground" or not u.unit) and u.tgt == null and not u.is_player and u.fall.is_empty() and not near_cam(u.pos, UNSEEN) and u.quiet_t < match_t and not mis.jobs.has(u) and not pln.busy(u) and not (net.live and net.watched(u.pos, UNSEEN))
func far_shot(p: Dictionary) -> bool: # a guided missile on its way, with nothing near that could stop it or be hit by it
	if p.w.k != "missile" or p.arc or p.itgt != null or p.cos or p.hot > match_t or p == shot or near_cam(p.pos, HIDDEN) or net.live and net.watched(p.pos, HIDDEN): return false
	if p.tgt != null and (p.tgt.is_player or p.tgt.cls == "air" or p.tgt.pos.distance_squared_to(p.pos) < 6.4e7) or p.tpt != Vector3.INF and p.tpt.distance_squared_to(p.pos) < 6.4e7: return false
	if nat != null: return nat.alone(1 - p.team, p.pos, Map.ox, Map.oz)
	var B: Dictionary = big[1 - p.team]; var x := floori((p.pos.x + Map.ox) / CLOSE_BY); var z := floori((p.pos.z + Map.oz) / CLOSE_BY)
	for i in range(-1, 2): for j in range(-1, 2): if B.has(Vector2i(x + i, z + j)): return false
	return true
func step(dt: float) -> void:
	match_t += dt; live = nat.living(ents) if nat != null else ents.filter(func(e): return e.alive and e.in_v == null); awy.update(); ops.update(); haul.update(dt); sqd.bail(); tr.loading(dt); nav.update(dt); tick += 1; each_dt = dt; each = EACH if dt <= .05 else 2; few = opt.v.few; fast = opt.v.fast; _sort_big(dt); _cells()
	for t in 2:
		spawn_t[t] -= dt; if spawn_t[t] <= 0: spawn_t[t] = minf(2.5, 40.0 / S.size); if not sand.on() and (not hq.led(t) or hq.reinf(t)): ai_spawn(t)
		sup[t] = maxf(sup[t], minf(tech.storage() if tech.on() else 150.0, sup[t] + dt * tech.income(t) * brn.pay(t)))
		strat_t[t] -= dt; if strat_t[t] <= 0: strat_t[t] = randf_range(14, 20); tr.strategy(t)
		recon[t].t = maxf(0, recon[t].t - dt); if sand.on(): continue
		if demo or (t == 1 and not hq.led(1)) or (state == "cmd" and hq.auto(t) == 2): _commander(t, dt)
	fix_t -= dt; ally.t -= dt; if fix_t <= 0: fix_t = .5; tr.repair(.5)
	if hunt.on(): hunt.update(dt)
	if sand.on(): sand.step()
	if city.on(): city.update(dt)
	brn.update(dt); pads.update(dt)
	tech.update(dt); bri.update(dt); yard.update(dt); guide.update(dt); pil.update(dt); rks.update(); grd.update(dt); sup_.update(dt); war.update(dt); fort.update(dt); drn.update(dt); lit.update(dt); ext.update(dt); crz.update(dt); spt.update(dt); vol.update(); aam.update(dt); hld.update(dt); eye_.update(dt); cnd.update(dt); evt.update(dt)
	if not demo: fog.update(dt)
	_spot(dt); hq.update(dt); for k in abil: abil[k] = maxf(0, abil[k] - dt)
	miss_w = maxf(0, miss_w - dt); hit_t -= dt; dmg_t = maxf(0, dmg_t - dt * .8)
	var dt1 := dt; var turn := 0; var k := -1; var F: PackedByteArray = nat.far(live, cam.position, UNSEEN) if nat != null and few and not net.live else PackedByteArray(); var most := F.size()
	for u in live:
		k += 1
		if not u.alive or u.in_v != null: continue
		dt = dt1; turn += 1
		if few and u.tgt == null and (far_off(u) if live.size() != most or F[k] == 1 else F[k] == 2 and u.quiet_t < match_t and not mis.jobs.has(u) and not pln.busy(u)):
			u.due += dt; if (tick + turn) % each != 0 and u.due < dt * each - .001: continue # its place in the list moves when others come and go: it never waits longer than that
			dt = u.due; u.due = 0.0
		elif u.due > 0: dt += u.due; u.due = 0.0
		if not u.fall.is_empty(): haul.falling(u, dt); if u.alive: sync(u, dt); continue
		var C := u.cool; var Q := u.rel # both are the lists of the unit itself
		for i in C.size(): C[i] -= dt; if Q[i] > 0: Q[i] -= dt; if Q[i] <= 0: ops.reload(u, i)
		if u.dom == "sea" and nav.step(u, dt): continue
		u.flare_cd -= dt; if u.is_player: player_update(dt); continue
		if u.dom == "drone": drn.step(u, dt); if u.alive: sync(u, dt)
		if u.dom == "drone": continue
		u.t -= dt
		if u.t <= 0:
			if u.rest > 0 and match_t >= u.rest: u.rest = 0.0; if u.ord.is_empty(): tr.rethink(u)
			u.t = randf_range(.4, .8) / DF.react; if not u.w.is_empty() and u.op.is_empty(): pick_target(u)
			if u.unit: tr.think(u)
			if u.alive and u.kin == "inf": sqd.think(u)
			if u.unit: if u.alive and not u.w.is_empty(): drn.operate(u)
			if u.type == "tank" and u.alive: art.think(u)
		if not u.unit:
			if u.tgt and u.tgt.alive and u.m.has("turret") and u.type != "ciws":
				aim_at(u, u.tgt.pos); if u.w[0].mort: u.aim_pitch = LOB
				elif u.w[0].ballistic: u.aim_pitch = art.elev(u, u.w[0], u.tgt.pos)
				elif u.type == "atgm": u.aim_pitch += lift(u.pos.distance_to(u.tgt.pos))
				u.m.turret.rotation.y = u.aim_yaw - u.yaw; if u.m.has("pivot"): u.m.pivot.rotation.x = -clampf(u.aim_pitch, -.1, 1.5)
			if u.m.has("dish") and not u.out and not emc.off(u): u.m.dish.rotate_y(dt * 1.2)
			if not u.out and u.type != "ciws" and not emc.off(u): ai_shoot(u, dt) # those guns belong to shield.gd
			continue
		u.gt -= dt; if u.gt <= 0: u.gt = randf_range(25, 45); if not (u.dom == "ground" and not u.ord.is_empty() and u.ord.tgt == null and u.goal != Vector3.INF) and not (u.rtb and u.goal != Vector3.INF): if u.goal == Vector3.INF or u.dom != "ground" or u.goal_p.is_empty() or u.goal_p.owner == u.team or u.pos.distance_to(u.goal) < 500: pick_goal(u)
		match u.dom:
			"ground":
				ai_ground(u, dt); if u.type == "tank" and u.alive: art.tank(u, dt)
			"heli":
				warned(u, dt, 2.0)
				if pads.step(u, dt): pass
				elif tr.seats(u) > 0: tr.airlift(u, dt)
				else: ai_heli(u, dt)
			"jet":
				if ops.step(u, dt): pass
				elif u.type == "cargo": haul.fly(u, dt)
				elif u.d.has("orbit"): u.jam = drn.jam(u, Map.meta.JAM.wide) if not u.d.has("radar") and not u.d.has("crew") else 0.0; drn.spy(u, dt)
				else: ai_jet(u, dt)
			"sea": ai_ship(u, dt)
		if mis.jobs.has(u) and u.alive: mis.step(u, dt)
		if pln.busy(u) and u.alive: pln.lay(u)
		if u.alive: sync(u, dt); if u.dom != "jet": ai_shoot(u, dt)
	dt = dt1; tr.carry(); upd_defence(dt); alm.update(dt); emc.update(dt); hq.each(func(): pln.step(dt); raid.step(dt); flt.step(dt); stk.step(dt)); cvy.step(dt); for i in (1 if dt <= .05 else 2): upd_projs(dt if dt <= .05 else dt / 2)
	sand.cram.step(); _capture(dt)
	shk.update(dt); wr.update(dt); rep.update(dt); col.update(dt)
	for t in 2:
		for e in spotted[t].keys(): if not e.alive: spotted[t].erase(e)
	if nat == null or nat.gone(ents): _forget()
	if state == "dead":
		dead_t -= dt
		if dead_t <= 0:
			if S.role == "command": cmd.enter(false)
			else: open_spawn()
func _forget() -> void: # the dead
	for e in ents: if not e.alive and e.unit and not e.is_player: e.release()
	ents = ents.filter(func(e): return e.alive or not e.unit or e.is_player)
func _spot(_dt: float) -> void: # a few targets per frame, so the cost is even
	if live.is_empty(): return
	for q in mini(10, live.size()):
		spot_i = (spot_i + 1) % live.size(); var e := live[spot_i]
		if not e.unit:
			fog.look(e); continue
		var sp: Dictionary = spotted[1 - e.team]; var rc: Dictionary = recon[1 - e.team]; if rc.t > 0 and Vector2(e.pos.x + Map.ox - rc.x, e.pos.z + Map.oz - rc.z).length() < rc.r: sp[e] = match_t + 1.5; if e.team == 1: fog.contacts[e] = [e.pos.x + Map.ox, e.pos.z + Map.oz, match_t]
		if sp.get(e, 0.0) > match_t + 1.2 and rc.t > 0: continue
		var a := e.cls == "air"; var s := e.cls == "ship"; var dr := e.dom == "drone"; var seek: bool = dr or e.d.has("orbit"); var loud := e.type == "jam" or e.type == "dradar"; var ep := e.pos
		var n := live.size(); var P: PackedVector2Array; var R: PackedFloat32Array; var at := Vector2(ep.x + Map.ox, ep.z + Map.oz); var f := pow(maxf(1, e.stealth), 2); var L: Array = live
		if nat != null and fast: L = nat.seers(1 - e.team, 0 if a else 1 if s or e.d.has("ram") else 2, at, INF if loud else f); n = L.size()
		elif fast: L = sides[1 - e.team]; n = L.size(); P = pp[1 - e.team]; R = pr[1 - e.team][0 if a else 1 if s or e.d.has("ram") else 2]
		if loud: f = INF
		for i in n:
			if fast and nat == null and P[i].distance_squared_to(at) > R[i] * f: continue
			var o: Ent = L[i]; if o.team == e.team or not o.alive or o.in_v != null: continue
			var d2 := o.pos.distance_squared_to(ep); if o.dom == "jet" and not a and not o.gnd: d2 -= pow(o.pos.y - ep.y, 2) # from high up a plane sees as much ground as from low down
			if d2 > 3.6e9 and not o.d.has("radar"): continue # nothing but an AWACS sees further than 60 km
			if o.type == "wtow" and eye_.tower(o, e): sp[e] = match_t + 3.0; if e.team == 1: fog.contacts[e] = [e.pos.x + Map.ox, e.pos.z + Map.oz, match_t]
			if o.type == "wtow" and sp.get(e, 0.0) > match_t + 2.9: break
			var r := 0.0
			match o.dom:
				"struct": r = (o.see if a else 3000.0) if o.see > 8000 and not o.out and not emc.off(o) else 8000.0 if a else 2000.0
				"sea" when nav.boat(o): r = 9000.0 if a else 16000.0 if s else 5000.0
				"sea": r = 45000.0 if a else 40000.0 if s else 12000.0
				"jet" when o.gnd: r = 9000.0 if a else 2000.0
				"jet": r = o.d.get("air", 25000.0) if a else 30000.0 if s else 7000.0
				"heli": r = 10000.0 if a else 6000.0
				_: r = 9000.0 if a else 15000.0 if s else 1800.0 if e.cls == "soft" else 3000.0
			if o.d.has("eyes") and not a: r *= o.d.eyes # a scout with binoculars
			if o.dom == "drone" or (o.d.has("orbit") and not o.gnd): r = drn.sight(o, e)
			if dr and o.type == "aa": r *= 2.5 # its own radar
			if not e.gnd: r = maxf(r * e.stealth * scp.veil(e), minf(r, 4000.0) if e.dom == "jet" else 0.0) # a radar finds a stealth plane late, eyes do not
			if o.dom == "sea" and o.unit and not nav.boat(o): r = maxf(r, nav.radar(e))
			if e.type == "d_lite": r = maxf(r, drn.hears(o))
			var tune := false
			if seek and (o.type == "dradar" or (o.type == "rdn" and not o.out and not emc.off(o))): r = maxf(r, drn.RADAR); tune = true
			if o.radar and eye_.sees(o, e): r = maxf(r, eye_.range_of(e)); tune = true
			if loud and o.dom != "drone": r = maxf(r, drn.LOUD); tune = true
			if d2 > r * r or (not tune and needs_los(o, e) and not (o.dom == "drone" and o.pos.y > Map.ghw(o.pos) + 60) and not eye(o, e)): continue
			if a and not dr and d2 > 6.25e6 and not emc.view(o, e): continue # low behind a hill
			if e.type == "d_lite" and d2 > 6.25e6 and not emc.clear_way(o.pos + Vector3(0, alm.MAST.get(o.type, o.cy + 2.5), 0), e.center()): continue
			sp[e] = match_t + 3.0; if e.team == 1: fog.contacts[e] = [e.pos.x + Map.ox, e.pos.z + Map.oz, match_t]
			break
func _commander(t: int, dt: float) -> void: # satellite and cruise missiles of the AI
	cmd_t[t][1] -= dt; if randf() < dt / 90 and tech.strike_ok(t, "x"): var sp: Dictionary = points[randi() % points.size()]; scan(t, sp.x, sp.z, 15.0)
	if cmd_t[t][1] > 0 or not tech.strike_ok(t, "v"): return
	cmd_t[t][1] = randf_range(70, 120) * brn.calm(t); var L := live.filter(func(e): return e.team != t and e.unit and e.cls != "air" and spotted[t].get(e, 0.0) >= match_t); if L.is_empty(): return
	salvo(t, L[randi() % L.size()].pos, null)
func _holders() -> PackedInt32Array: # soldiers and vehicles at each flag: those of Blue minus those of Red
	if flags_at.size() != points.size() * 2: flags_at.clear(); for P in points: flags_at.append(P.x); flags_at.append(P.z)
	if nat != null and nat.fits(grid): return nat.holders(flags_at, Map.ox, Map.oz)
	var N := PackedInt32Array()
	for P in points:
		var c := ppos(P); var n := 0; var g := Vector2i(floori(c.x / 800), floori(c.z / 800))
		for i in range(-1, 2): for j in range(-1, 2):
			for e in grid.get(g + Vector2i(i, j), []): if e.alive and e.dom == "ground" and Vector2(e.pos.x - c.x, e.pos.z - c.z).length_squared() < 1764: n += 1 if e.team == 0 else -1
		N.append(n)
	return N
func _capture(dt: float) -> void:
	var N := _holders(); var at := -1
	for P in points:
		at += 1; var n := N[at]; if n == 0 or not city.ok(P): continue
		var o: int = P.owner; P.prog = clampf(P.prog + signf(n) * minf(absf(n), 4) * .12 * dt, -1, 1); if (o == 0 and P.prog <= 0) or (o == 1 and P.prog >= 0): P.owner = -1
		if P.prog >= 1: P.owner = 0
		elif P.prog <= -1: P.owner = 1
		if o != P.owner: tech.captured(P, o)
		_flag_look(P); if o != P.owner: flag_news(P, o)
	if demo or state == "end": return
	if S.mode == "destroy":
		for t in 2: if not sites[t].any(func(s): return s.structs.any(func(e): return e.alive and not e.aux)): end_match(t == 1); return
		return
	if S.mode == "hunt" or sand.on(): return
	if city.on(): city.check(); return
	if endless(): # nobody counts points: it is over when a side has no flag and no base left
		over_t -= dt; if over_t > 0: return
		var h := 2.0 - over_t; over_t = 2.0; _endless(h); return
	bleed += dt; if bleed > tech.bleed(): bleed = 0; var a := points.filter(func(p): return p.owner == 0).size() - points.filter(func(p): return p.owner == 1).size(); if a > 0: tickets[1] -= a
	else: tickets[0] += a
	if tickets[0] <= 0: end_match(false)
	elif tickets[1] <= 0: end_match(true)
func flag_news(P: Dictionary, o: int) -> void: # o: who had it before
	evt.note("land", "%s captured %s" % [["Blue", "Red"][P.owner], P.n] if P.owner >= 0 else "%s lost %s, nobody holds it" % [["Blue", "Red"][o], P.n], Vector2(P.x, P.z), P.owner if P.owner >= 0 else 1 - o)
	if not demo: hud.msg("%s captured %s" % [["Blue", "Red"][P.owner], P.n] if P.owner >= 0 else P.n + " neutralized", TEAMCSS[P.owner] if P.owner >= 0 else Color.WHITE)
