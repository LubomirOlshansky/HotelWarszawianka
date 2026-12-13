extends Node3D
## The Santa-hat boar reel (F 2026-12-11, promo only, never merged): --reel=dziki,X,Z,UP,HEADING[,SCALE[,SPEED]]
## puts the flying dzik family (the big boar and two piglets, feathered wings and Santa hats) UP m
## over the ground at X,Z, heading HEADING degrees (0 = north, 90 = east), drawn SCALE times life
## size (default 5) so they read from the heli camera, flying on at SPEED m/s (default 0: hovering
## for stills). Built by promo_mode.gd make_video_rigs when the flag is given, nothing otherwise.
## --reel=sanie,... (F 2026-12-12, option A): Santa in his sleigh pulled by two hatted boars
## (santa_sleigh.gd, pair + hats) instead of the family, same arguments.
## F 13 Dec: X = "aim" puts the rig on the camera's screen point (Z = height fraction, 0.5 =
## centre) so it lands in frame from any angle; the 8th field TMID = the second it passes there
## (it flies in before and on after). The game clock is held (one sun for the whole reel) and
## the wings beat calmer.

const Boar := preload("res://scripts/boar.gd")
const Sleigh := preload("res://scripts/santa_sleigh.gd")

var _rigs: Array = []
var _t := 0.0
var _speed := 0.0
var _dir := Vector3.FORWARD
var _sleigh: Dictionary = {}
var _aim := -1.0
var _tmid := 0.0
var _up := 0.0
var _map: Node3D
var _main: Node


static func make(reel: PackedStringArray, map: Node3D, world: Node3D, _m: Node) -> void:
	if reel.size() < 5:
		push_warning("--reel=dziki,X,Z,UP,HEADING[,SCALE[,SPEED]]")
		return
	var aim := reel[1] == "aim"
	var x := 0.0 if aim else float(reel[1])
	var z := 0.0 if aim else float(reel[2])
	var up := float(reel[3])
	var heading := deg_to_rad(float(reel[4]))
	var sc := float(reel[5]) if reel.size() > 5 else 5.0
	var n := new()
	n.name = "PromoDziki"
	n._speed = float(reel[6]) if reel.size() > 6 else 0.0
	n._dir = Vector3(sin(heading), 0.0, -cos(heading))
	n._map = map
	n._main = _m
	n._up = up
	if aim:
		n._aim = float(reel[2])
		n._tmid = float(reel[7]) if reel.size() > 7 else 999.0
		Sleigh.beat_hz = 2.2
		Sleigh.beat_amp = 0.5
	world.add_child(n)
	n.global_position = Vector3(x, map.ground_height(x, z) + up, z)
	n.rotation.y = -heading + PI   # the boar's nose is its +z
	if reel[0].begins_with("sanie"):
		# sanie = one pair; sanie4, sanie6 = two or three pairs in tandem
		n._sleigh = Sleigh.build(maxi(int(reel[0].trim_prefix("sanie")), 2) / 2, true)
		var sr: Node3D = n._sleigh["root"]
		sr.scale = Vector3.ONE * sc
		n.add_child(sr)
		print("promo sanie: at %s, heading %.0f, x%.1f, %.1f m/s" % [n.global_position, rad_to_deg(heading), sc, n._speed])
		return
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
	if _main != null and "tod" in _main and _main.tod != null:
		_main.tod.speed = 0.0
		_main.tod.hold_speed = 0.0
	if _aim >= 0.0 and _t < _tmid:
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			var vs := get_viewport().get_visible_rect().size
			var o := cam.project_ray_origin(Vector2(vs.x * 0.5, vs.y * _aim))
			var d := cam.project_ray_normal(Vector2(vs.x * 0.5, vs.y * _aim))
			var y := global_position.y
			var p := o
			for k in 3:
				if absf(d.y) < 0.01:
					break
				p = o + d * ((y - o.y) / d.y)
				y = _map.ground_height(p.x, p.z) + _up
			global_position = p - _dir * _speed * (_tmid - _t)

	if not _sleigh.is_empty():
		Sleigh.pose(_sleigh, _t)
	for i in _rigs.size():
		Boar.pose_fly(_rigs[i], _t + 0.23 * float(i), 3.0 if i == 0 else 3.6)
	if _aim < 0.0 or _t >= _tmid:
		global_position += _dir * _speed * dt
