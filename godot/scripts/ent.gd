class_name Ent extends RefCounted
# One unit or structure. Positions are local (see map.gd).
var unit := true; var type := ""; var d: Dictionary; var w: Array = []; var team := 0
var pos := Vector3.ZERO; var vel := Vector3.ZERO; var fwd := Vector3(0, 0, 1); var yaw := 0.0; var hp := 1.0; var alive := true
var r := 1.0; var cy := 0.0; var cls := ""; var dom := ""; var m: Dictionary; var node: Node3D; var is_player := false; var aux := false
var cool: Array[float] = []; var rel: Array[float] = []; var ammo: Array[int] = []
var speed := 0.0; var throttle := .6; var flares := 0; var flare_cd := 0.0; var aim_yaw := 0.0; var aim_pitch := 0.0; var roll := 0.0; var pitch := 0.0; var vy := 0.0; var up := Vector3.UP
var t := 0.0; var gt := 0.0; var tgt: Ent = null; var lk := 0.0; var los := true; var goal := Vector3.INF; var goal_p: Dictionary = {}
var path := PackedFloat64Array(); var pi := 0; var routed := false; var side := 1.0; var stuck := 0.0; var last := Vector3.ZERO
var egress := 0.0; var ex := Vector3.ZERO; var bp := 0.0; var bc := 0; var max_r := 800.0; var ship_pt := Vector3.INF; var site: Dictionary = {}
var da := 0.0; var dr := 0.0; var dc := 0.0; var ga := 0.0; var gr := 0.0   # point defence magazines
var in_v: Ent = null; var cargo: Array = []; var rtb := false; var wt := 0.0; var ord := {}; var no_ret := false; var extra := false; var stealth := 1.0; var erect := 0.0   # transport and orders, see transport.gd; the last three: hunt.gd
func release() -> void: # units point at each other; without this a dead one is never freed
	tgt = null; in_v = null; cargo = []; ord = {}; site = {}; goal_p = {}; m = {}
func center() -> Vector3: return Vector3(pos.x, pos.y + cy, pos.z)
