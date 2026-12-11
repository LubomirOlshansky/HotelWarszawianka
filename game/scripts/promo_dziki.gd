extends Node3D
## The Santa-hat boar reel (F 2026-12-11, promo only, never merged): --reel=dziki,X,Z,UP,HEADING[,SCALE[,SPEED]]
## puts the flying dzik family (the big boar and two piglets, feathered wings and Santa hats) UP m
## over the ground at X,Z, heading HEADING degrees (0 = north, 90 = east), drawn SCALE times life
## size (default 5) so they read from the heli camera, flying on at SPEED m/s (default 0: hovering
## for stills). Built by promo_mode.gd make_video_rigs when the flag is given, nothing otherwise.

const Boar := preload("res://scripts/boar.gd")

var _rigs: Array = []
var _t := 0.0
var _speed := 0.0
var _dir := Vector3.FORWARD


static func make(reel: PackedStringArray, map: Node3D, world: Node3D, _m: Node) -> void:
	if reel.size() < 5:
		push_warning("--reel=dziki,X,Z,UP,HEADING[,SCALE[,SPEED]]")
		return
	var x := float(reel[1])
	var z := float(reel[2])
	var up := float(reel[3])
	var heading := deg_to_rad(float(reel[4]))
	var sc := float(reel[5]) if reel.size() > 5 else 5.0
	var n := new()
	n.name = "PromoDziki"
	n._speed = float(reel[6]) if reel.size() > 6 else 0.0
	n._dir = Vector3(sin(heading), 0.0, -cos(heading))
	world.add_child(n)
	n.global_position = Vector3(x, map.ground_height(x, z) + up, z)
	n.rotation.y = -heading + PI   # the boar's nose is its +z
	# The family: the big boar ahead, the piglets behind either side and a little lower.
	var spots := [[Vector3(0, 0, 0), false, sc], [Vector3(-1.4, -0.6, -1.8) * sc * 0.55, true, sc * 0.75],
			[Vector3(1.5, -0.3, -2.2) * sc * 0.55, true, sc * 0.75]]
	for s: Array in spots:
		var rig := Boar.build(Boar.Wings.FEATHERS, s[1], true)
		var root: Node3D = rig["root"]
		root.position = s[0]
		root.scale = Vector3.ONE * float(s[2])
		n.add_child(root)
		n._rigs.append(rig)
	print("promo dziki: at %s, heading %.0f, x%.1f, %.1f m/s" % [n.global_position, rad_to_deg(heading), sc, n._speed])


func _process(dt: float) -> void:
	_t += dt
	for i in _rigs.size():
		Boar.pose_fly(_rigs[i], _t + 0.23 * float(i), 3.0 if i == 0 else 3.6)
	global_position += _dir * _speed * dt
