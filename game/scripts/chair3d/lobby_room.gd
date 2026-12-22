extends Node3D
## Floor 38's lift lobby, where Circle Back's menu stands (the reference's src/lift.js, ref 41370c6): a green
## carpeted bay of desks with five colleagues swivelling at them, the player's employee on the chosen
## chair in front turning slowly, and the lift doors behind that slide open as a race begins. The room is
## the owner's art (art/chair3d/lobby.scn); the riders are posed by rider_rig.gd like on the race floor.

const Motion := preload("res://scripts/chair3d/motion.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
## [employee, x, z] at the desks (lift.js `staff`).
const STAFF := [[3, -1.83, -.79], [4, 1.86, -.77], [5, 4.54, -.54], [1, -4.2, -.81], [6, 1.15, -5.24]]
const FOV := 41.0
const NEAR := .04
const Tiers := preload("res://scripts/tiers.gd")

var profile := Tiers.floor38(Tiers.HIGH)
var skip := PackedStringArray()
var baked_meshes: Dictionary = {}
var key: DirectionalLight3D
var animated_staff := 0

var camera: Camera3D
var rider_id := 8
var chair := 0
## Seconds since the menu opened; the intro sweep and the idle sway run on it.
var t := 0.0
## 0..1 while the lift doors open for a race.
var opening := 0.0

var _doors: Array[Node3D] = []
var _door_x: Array[float] = []
var _staff: Array = []
var _me: Node3D
var _me_rig: RefCounted
var _contact: MeshInstance3D
var _me_key := Vector2i(-1, -1)
var _switch_to := Vector2i(-1, -1)
var _switch_t := Motion.DRIVER
var _turn := 0.0


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#d0e3db")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e4f6ff").lerp(Color("#9fb19e"), .4)
	env.ambient_light_energy = 1.46 / PI
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .85
	env.fog_enabled = not "fog" in skip
	env.fog_light_color = Color("#adcfc9")
	env.fog_density = .013
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	key = DirectionalLight3D.new()
	key.light_color = Color("#fff8de")
	key.light_energy = 2.19 / PI * 1.6
	key.shadow_enabled = profile.shadow_m > 0.0 and not "shadow" in skip
	key.directional_shadow_max_distance = maxf(0.1, profile.shadow_m)
	key.directional_shadow_mode = profile.shadow_mode
	add_child(key)
	key.look_at_from_position(Vector3(-2.8, 5.5, 3.7), Vector3.ZERO)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("#bde8fe")
	fill.light_energy = 1.8 / PI * 1.4
	add_child(fill)
	fill.look_at_from_position(Vector3(1.7, 3, -4), Vector3.ZERO)
	var light_x := [0.0, -4.0, 4.0]
	for i in int(profile.omnis):
		var o := OmniLight3D.new()
		o.light_color = Color("#e6fff9")
		o.light_energy = .9
		o.omni_range = 6.5
		o.position = Vector3(light_x[i], 3.0, -.17)
		add_child(o)
	var room := SharedArt.scene("lobby")
	if room != null:
		var node := room.instantiate()
		SharedArt.textures(node, baked_meshes)  # WebP in the download
		add_child(node)
		for what in ["doorL", "doorR"]:
			var d := node.find_child(what, true, false) as Node3D
			if d != null:
				_doors.append(d)
				_door_x.append(d.position.x)
	for s: Array in STAFF:
		var id: int = s[0]
		var n := RiderRig.compose(id, id % 3, baked_meshes)
		add_child(n)
		n.position = Vector3(s[1], 0.0, s[2])
		var rig := RiderRig.new()
		rig.setup(n, id, id % 3, true)
		_staff.append([n, rig, id, float(s[1])])
		n.rotation.y = .49 if float(s[1]) > 0.0 else -.49
		rig.update(RiderRig.RestRider.new(), 0.0, 0.0, 1.0)
	if profile.simple_city:
		_contact = MeshInstance3D.new()
		_contact.name = "SeatContact"
		_contact.mesh = SharedArt.seat_contact(baked_meshes)
		_contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_contact)
	camera = Camera3D.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.projection = Camera3D.PROJECTION_FRUSTUM
	camera.near = NEAR
	camera.far = 74.0
	add_child(camera)
	camera.current = true


## The player's employee and chair (rebuilt when either changes).
func seat(id: int, chair_no: int) -> void:
	rider_id = id
	chair = chair_no
	for st: Array in _staff:
		(st[0] as Node3D).visible = int(st[2]) != id  # nobody sits at a desk and in the front chair at once
	if _me_key == Vector2i(id, chair_no):
		return
	_me_key = Vector2i(id, chair_no)
	if _me != null:
		remove_child(_me)
		_me.queue_free()
	_me = RiderRig.compose(id, chair_no, baked_meshes)
	add_child(_me)
	_me_rig = RiderRig.new()
	_me_rig.setup(_me, id, chair_no)


func switch_seat(id: int, chair_no: int, reduced: bool) -> void:
	var next := Vector2i(id, chair_no)
	if next == _switch_to or (next == _me_key and _switch_to.x < 0):
		return
	if reduced:
		cancel_switch()
		seat(id, chair_no)
		return
	_switch_to = next
	_switch_t = 0.0


func cancel_switch() -> void:
	if _switch_to.x >= 0:
		seat(_switch_to.x, _switch_to.y)
	_switch_to = Vector2i(-1, -1)
	_switch_t = Motion.DRIVER
	_turn = 0.0


func _turn_chair(dt: float, reduced: bool) -> void:
	if reduced:
		cancel_switch()
	if _switch_to.x < 0:
		return
	_switch_t += dt
	var half := Motion.DRIVER * .5
	if _switch_t >= half:
		seat(_switch_to.x, _switch_to.y)
	if _switch_t >= Motion.DRIVER:
		cancel_switch()
	else:
		_turn = deg_to_rad(8.0) * (1.0 - absf(_switch_t / half - 1.0))


## Advances the room by `dt`: colleagues sway, the player's employee turns, the camera breathes.
func step(dt: float, aspect: float, reduced := false, picker_top := 1.0, card_right := 0.0) -> void:
	t += dt
	_turn_chair(dt, reduced)
	if _me == null:
		seat(rider_id, chair)
	for i in _doors.size():
		_doors[i].position.x = _door_x[i] + signf(_door_x[i]) * opening * 1.1
	var pose := RiderRig.RestRider.new()
	var pose_t := 0.0 if reduced else t
	animated_staff = 0
	for s: Array in _staff:
		if not (s[0] as Node3D).visible or animated_staff >= int(profile.staff):
			continue
		animated_staff += 1
		var n: Node3D = s[0]
		var id: int = s[2]
		var x: float = s[3]
		pose.lean = 0.0 if reduced else .19 * sin(t + id)
		pose.glance = 0.0 if reduced else .3 * sin(t * .4)
		n.rotation.y = (.49 if x > 0.0 else -.49) + (0.0 if reduced else .13 * sin(t * .39 + id))
		(s[1] as RefCounted).update(pose, pose_t, dt, 1.0)
	var progress := minf(1.0, t / 2.0)
	var intro := 0.0 if reduced else (1.0 - progress) * (1.0 - progress)
	var sweep := intro * (1.0 if rider_id % 2 == 1 else -1.0) * (.64 + .07 * rider_id)
	var me := RiderRig.RestRider.new()
	me.glance = -1.0
	me.lean = (0.0 if reduced else sin(t * (.67 + rider_id * .04)) * .084) + sweep * .31
	_me.position = Vector3(.31 * sweep, 0.0, -intro * (.25 + .08 * rider_id))
	if _contact != null:
		_contact.position = _me.position + Vector3(0.0, .017, 0.0)
	_me.rotation.y = 2.65 + sweep + _turn + (0.0 if reduced else .105 * sin(.57 * t))
	_me_rig.update(me, pose_t, dt, 0.0)
	# lift.js: fov 41, from (0, 1.04, 3.84) at (0, .83, 0), the view shifted so the employee stands right of
	# the HR file (setViewOffset by -14.3 % of the width and 1.6 % of the height).
	camera.position = Vector3(0.0, 1.04, 3.84 + (0.0 if reduced else .09 * cos(.64 * t)) - opening * 1.25)
	var size := 2.0 * NEAR * tan(deg_to_rad(FOV) * .5)
	camera.size = size
	camera.frustum_offset = Vector2(-.143 * size * aspect, .016 * size)
	if aspect < 1.0:  # portrait (a vertical reel's promotion): further back, the employee high in the frame
		camera.position.z += .9
		camera.frustum_offset = Vector2(0.0, -.27 * size)
	elif picker_top < 1.0:
		# Keep the full chair above the picker while the employee turns.
		camera.position.z += .35 + maxf(0.0, 1.7 - aspect) * .75
		camera.frustum_offset.x = -maxf(.143, card_right * .5) * size * aspect
		camera.frustum_offset.y -= maxf(0.0, .89 - picker_top) * size
	camera.look_at(Vector3(0.0, .83, 0.0), Vector3.UP)
