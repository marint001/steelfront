class_name Ent extends RefCounted
# One unit or structure. Positions are local (see map.gd). kin: the kind of unit, "inf" also for snipers and scouts, "mlrs" for every rocket launcher, "jet" for every fighter; loud: until when a shot gives it away, see scope.gd
static var made := 0; var id := 0 # its number, for orders as data, see hq.gd
func _init() -> void: made += 1; id = made
var unit := true; var type := ""; var kin := ""; var loud := -1.0; var d: Dictionary; var team := 0
var w: Array = []: # its weapons
	set(v): w = v; arms = {}
var arms := {}; var arms_n := 0; var cat := -1 # which of them against which kind of target, for how many weapons that was worked out, and what kind of target it is itself: see ai_weapon in game.gd
var pos := Vector3.ZERO; var vel := Vector3.ZERO; var fwd := Vector3(0, 0, 1); var yaw := 0.0; var hp := 1.0; var alive := true
var cls := "":
	set(v): cls = v; cat = -1
var r := 1.0; var cy := 0.0; var dom := ""; var m: Dictionary; var node: Node3D; var is_player := false; var aux := false
var cool: Array[float] = []; var rel: Array[float] = []; var ammo: Array[int] = []
var gnd := false; var op := {}; var res: Array[int] = [] # aircraft: on the ground, what it is doing there or on its way to it, magazines still on board; see airops.gd
var atm := false; var cor := {}; var vol := {} # atm: anti-tank missile fitted, see extras.gd; cor: fire correction, see spotter.gd; vol: shells that land together, see volley.gd
var radar := false; var built := false; var see := 8000.0 # base defences and radars, see forts.gd
var speed := 0.0; var throttle := .6; var gs := 1.0; var nz := 1.0; var aoa := 0.0; var brk := 0.0; var burn := false; var flares := 0; var flare_cd := 0.0; var aim_yaw := 0.0; var aim_pitch := 0.0; var roll := 0.0; var pitch := 0.0; var vy := 0.0; var up := Vector3.UP
var way := 0.0; var turned := 0.0; var steer := 0.0; var yaw0 := 0.0 # wheels and tracks: metres driven, radians turned
var lay := 0.0; var lay_yaw := 0.0; var up_t := 0.0; var up_el := .85; var swing := 0.0; var far: Ent = null; var shell := false # raised launcher; tank artillery, see arty.gd
var hits: Array = []; var quiet := 0.0; var out := false; var mute := -1.0; var shut := false; var todo := 0.0 # todo: seconds of work until a second runway is open (forts.gd); buildings: hits not yet mended, seconds since the last one, does not work, runway or quay closed; see repairs.gd
var t := 0.0; var gt := 0.0; var tgt: Ent = null; var lk := 0.0; var los := true; var goal := Vector3.INF; var goal_p: Dictionary = {}; var post: Dictionary = {}; var until := 0.0 # post: the flag it guards, see transport.gd
var path := PackedFloat64Array(); var hard := PackedByteArray(); var pi := 0; var routed := false; var off := false; var side := 1.0; var stuck := 0.0; var last := Vector3.ZERO
var egress := 0.0; var ex := Vector3.ZERO; var bp := 0.0; var bc := 0; var max_r := 800.0; var ship_pt := Vector3.INF; var site: Dictionary = {}
var da := 0.0; var dr := 0.0; var dc := 0.0; var ga := 0.0; var sh := {}; var missiles := false   # point defence: missiles used, reload, next launch; its guns and what they shoot at, see shield.gd. missiles: carries some
var prot = null; var nn := Vector3.UP; var nat := Vector3.INF; var at_x := INF; var at_z := INF; var wa := INF; var wa_x := INF; var wa_z := INF # remembered, so that nothing is asked twice: its automatic defence (shield.gd), the slope under it and where that was, the place whose height it has, the way ahead that was free; see game.gd
var far_s := Vector3.ZERO; var far_e := -1.0; var far_r := false # how far it could see at most, and what `see` and `radar` were then, see _most in game.gd
var due := 0.0; var quiet_t := 0.0 # far away: time not calculated yet; calculated every step until then, see far_off in game.gd
var men := -1 # a transport: how many soldiers the player wants in it, -1 = the usual number, see transport.gd
var rest := 0.0; var back := {} # a new unit stays where it appeared until then (match time), see yard.gd; the order a drone truck goes on with once it is loaded, see drones.gd
var pad := {} # a helicopter on its way to a helipad or on it, see helipads.gd
var direct := false; var lane := {} # planes and helicopters: straight to the target or around air defence, and the way it takes, see airway.gd
var gen := 1; var paid := 0 # equipment generation (0 Cold War, 1 modern) and what the player paid for it, see tech.gd
var fac := "us"; var kit := "mix"; var own: Ent = null; var wp := {}; var px := {}; var bat := 0.0; var jam := 0.0 # drones: operator, weapon that launched it, stand-in for the shot camera, battery, jamming
var in_v: Ent = null; var cargo: Array = []; var rtb := false; var wt := 0.0; var ord := {}; var no_ret := false; var extra := false; var stealth := 1.0; var erect := 0.0; var ride: Ent = null; var spot := Vector2.INF; var job := {}; var fall := {}   # transport and orders, see transport.gd; extra, stealth, erect: hunt.gd; ride, job, fall: cargo.gd
var ct := 0.0; var cd := 0.0; var cx := INF; var cz := INF; var bump := 0.0; var bx := 0.0; var bz := 0.0; var thru := 0.0; var av := INF; var av_t := 0.0; var av_s := 0.0; var hw := 0.0; var hl := 0.0; var heavy := false # collisions, see collide.gd
func release() -> void: # units point at each other; without this a dead one is never freed
	op = {}; pad = {}; sh = {}; lane = {}; cor = {}; vol = {}; tgt = null; far = null; own = null; px = {}; in_v = null; ride = null; spot = Vector2.INF; job = {}; fall = {}; cargo = []; ord = {}; back = {}; site = {}; goal_p = {}; post = {}; m = {}
func paved() -> bool: return pi > 0 and pi < path.size() and (hard.size() * 2 != path.size() or hard[pi / 2] == 1) # hard: for each point of the path, 1 = the stretch that leads to it is a road or a bridge, see bridges.gd, 2 = a lane in a base, see lanes.gd
func center() -> Vector3: return Vector3(pos.x, pos.y + cy, pos.z)
