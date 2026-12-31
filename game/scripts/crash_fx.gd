extends Node3D
## v1.0 juice (2026-11-01): sparks and dust when the player's car hits something (car.gd
## `collision_feedback`) and a thin trail of sparks while it scrapes along a wall or a barrier at speed
## (car.gd `scraped`). Built like the splash (splash.gd): small boxes in two MultiMeshes with
## the actors' material, so no new shader to compile; the sparks are a lamp part (they glow at
## dusk and night, warm white over the bloom), the dust a paint part tinted per puff. Each pool
## is a ring: a new spark takes the oldest slot, so a long scrape never grows the buffer. Both
## are written with one buffer upload each frame while anything lives and hidden (no draw call,
## no script) the rest of the time; no shadow. At most two visible pools after mixed hits.
##
## Sparks fly out of the wall (along the contact normal), carry some of the car's speed along
## it, fall, bounce once off the road and die in 0.25-0.6 s, drawn as short streaks along
## their velocity. Dust rises slowly from the contact, grows and sinks back in about a second.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const Access := preload("res://scripts/access.gd")
## Only for its static translate_view (the boat camera shares it).
const FollowCamera := preload("res://scripts/follow_camera.gd")

const SPARKS := 72
const DUST := 28
const GRAVITY := 18.0
## How far from the anchor (the last hit) a particle may be drawn (custom AABB, metres).
const REACH := 16.0
## A spark's thickness (m) at birth; its length grows with its speed.
const SPARK_W := 0.36
const SPARK_COLOUR := Color("#ffb43c")
const DUST_COLOURS := [Color("#b9ad97"), Color("#a69d8d"), Color("#cbbfa9"), Color("#9a9180")]

## Hits so far (checks and the bench read them).
var bursts := 0
## The dust's size: 1 from above; from behind the car a puff as large hides the car (main.gd).
var dust_k := 1.0
## Sparks thrown so far (scrapes included).
var sparks_thrown := 0

var _sparks: MultiMeshInstance3D
var _dust: MultiMeshInstance3D
var _sp_pos := PackedVector3Array()
var _sp_vel := PackedVector3Array()
var _sp_age := PackedFloat32Array()
var _sp_life := PackedFloat32Array()
var _sp_floor := PackedFloat32Array()
var _sp_size := PackedFloat32Array()
var _sp_next := 0
var _du_pos := PackedVector3Array()
var _du_vel := PackedVector3Array()
var _du_age := PackedFloat32Array()
var _du_life := PackedFloat32Array()
var _du_size := PackedFloat32Array()
var _du_next := 0
var _sp_buf := PackedFloat32Array()
var _du_buf := PackedFloat32Array()
var _live := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_sparks = _pool(SPARKS, SPARK_COLOUR, Models.HEAD_LAMP)
	_dust = _pool(DUST, Color.WHITE, Models.PAINT)
	_sp_pos.resize(SPARKS)
	_sp_vel.resize(SPARKS)
	_sp_age.resize(SPARKS)
	_sp_life.resize(SPARKS)
	_sp_floor.resize(SPARKS)
	_sp_size.resize(SPARKS)
	_sp_age.fill(1.0)
	_sp_life.fill(0.0)
	_du_pos.resize(DUST)
	_du_vel.resize(DUST)
	_du_age.resize(DUST)
	_du_life.resize(DUST)
	_du_size.resize(DUST)
	_du_age.fill(1.0)
	_du_life.fill(0.0)
	_sp_buf.resize(SPARKS * 16)
	_du_buf.resize(DUST * 16)
	_rng.seed = 1944
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_hide()


func _pool(n: int, colour: Color, part: float) -> MultiMeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.box(st, Vector3.ZERO, Vector3.ONE, colour, part)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = st.commit()
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-REACH, -4.0, -REACH), Vector3(2.0 * REACH, 12.0, 2.0 * REACH))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Models.material()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	return mmi


## A car, a tram, a parked car, a railing or a guard rail is metal (more sparks, less dust); an
## unclassed body counts as metal when a rail is near the contact (sfx.gd knows the rails).
static func is_metal(collider: Object, point: Vector3, sfx: Node) -> bool:
	var valid := is_instance_valid(collider)
	if valid and collider is AnimatableBody3D:
		return true
	var solid: StringName = collider.get_meta(&"solid", &"") if valid else &""
	if solid in [&"parked", &"railing", &"guard_deck", &"guard_ground"]:
		return true
	return solid == &"" and sfx != null and sfx.near_rail(point)


## A hit at `at` (world), the contact normal `normal` (out of what was hit), the car moving
## `car_vel` before it and the road at `ground_y`. Metal throws sparks, other surfaces raise dust.
func crash(at: Vector3, normal: Vector3, car_vel: Vector3, tier: CollideRules.Feedback, ground_y: float, metal: bool) -> void:
	if tier == CollideRules.Feedback.NONE:
		return
	_anchor(at)
	bursts += 1
	var row: Dictionary = CollideRules.FEEDBACK[tier]
	var size: float = row["size"]
	var n := _flat(normal)
	var along := car_vel - n * car_vel.dot(n)
	along.y = 0.0
	if metal:
		for i in int(row["sparks"]):
			_spark(at, n, along, size, ground_y, size)
		_show(true)
		return
	var side := n.cross(Vector3.UP)
	for i in int(row["dust"]):
		var k := _du_next
		_du_next = (_du_next + 1) % DUST
		# Off the road by the bumper: at the bonnet's height the puffs hang on the wall like stones.
		_du_pos[k] = at + side * _rng.randf_range(-1.1, 1.1)
		_du_pos[k].y = ground_y + _rng.randf_range(0.1, 0.4)
		_du_vel[k] = n * _rng.randf_range(0.4, 1.8) + along * _rng.randf_range(0.05, 0.2) \
				+ side * _rng.randf_range(-1.8, 1.8) + Vector3.UP * _rng.randf_range(0.3, 1.0)
		_du_age[k] = 0.0
		_du_life[k] = _rng.randf_range(0.5, 0.9)
		_du_size[k] = _rng.randf_range(0.35, 0.7) * size * dust_k
		var c: Color = DUST_COLOURS[_rng.randi() % DUST_COLOURS.size()]
		var b := k * 16
		_du_buf[b + 12] = c.r
		_du_buf[b + 13] = c.g
		_du_buf[b + 14] = c.b
		_du_buf[b + 15] = 0.0
		_live = maxf(_live, _du_life[k])
	_show(false)


## Scraping along something fixed at `speed` m/s (car.gd, a few times a second): two or three
## sparks from the contact, thrown back along the wall.
func scrape(at: Vector3, normal: Vector3, car_vel: Vector3, speed: float, ground_y: float) -> void:
	if speed < 6.0:
		return
	_anchor(at)
	var n := _flat(normal)
	var along := car_vel - n * car_vel.dot(n)
	along.y = 0.0
	for i in 2 + int(speed > 14.0):
		_spark(at, n * 0.4, along, 0.55, ground_y)
	_show(true)


func _spark(at: Vector3, n: Vector3, along: Vector3, power: float, ground_y: float, size := 1.0) -> void:
	var k := _sp_next
	_sp_next = (_sp_next + 1) % SPARKS
	var spread := Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0))
	_sp_pos[k] = at + Vector3(0.0, _rng.randf_range(-0.1, 0.2), 0.0)
	_sp_vel[k] = (n * _rng.randf_range(2.0, 6.0) + spread * 3.5 + Vector3.UP * _rng.randf_range(3.0, 7.0)) * power \
			+ along * _rng.randf_range(0.25, 0.75)
	_sp_age[k] = 0.0
	_sp_life[k] = _rng.randf_range(0.35, 0.75)
	_sp_floor[k] = ground_y + 0.05
	_sp_size[k] = size
	_live = maxf(_live, _sp_life[k])
	sparks_thrown += 1


## Moves the pool's origin to the newest hit, carrying the live particles' world positions
## (they are kept in world space; only the drawing is relative to the node).
func _anchor(at: Vector3) -> void:
	global_position = Vector3(at.x, at.y, at.z)


func _flat(normal: Vector3) -> Vector3:
	var n := Vector3(normal.x, 0.0, normal.z)
	return n.normalized() if n.length() > 0.01 else Vector3.BACK


func _show(metal: bool) -> void:
	var pool := _sparks if metal else _dust
	pool.visible = true
	set_process(true)


func _hide() -> void:
	_sparks.visible = false
	_dust.visible = false
	set_process(false)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_live -= dt
	if _live <= 0.0:
		_hide()
		return
	var origin := global_position
	for k in SPARKS:
		var b := k * 16
		if _sp_age[k] >= _sp_life[k]:
			_zero(_sp_buf, b)
			continue
		_sp_age[k] += dt
		var v := _sp_vel[k]
		v.y -= GRAVITY * dt
		var p := _sp_pos[k] + v * dt
		if p.y < _sp_floor[k]:
			# One bounce off the road, most of the energy gone.
			p.y = _sp_floor[k]
			v = Vector3(v.x * 0.55, absf(v.y) * 0.3, v.z * 0.55)
		_sp_pos[k] = p
		_sp_vel[k] = v
		var fade := 1.0 - _sp_age[k] / _sp_life[k]
		if fade <= 0.0 or (p - origin).length() > REACH:
			_zero(_sp_buf, b)
			continue
		var speed := v.length()
		# Sized for the game's camera (a game pixel is ~0.15-0.3 m): a spark is 1-2 pixels thick.
		var w := SPARK_W * _sp_size[k] * (0.5 + 0.5 * fade)
		var l := clampf(speed * 0.12, 0.4, 1.6) * _sp_size[k] * (0.4 + 0.6 * fade)
		_streak(_sp_buf, b, p - origin, v / maxf(speed, 0.001), w, l)
	for k in DUST:
		var b := k * 16
		if _du_age[k] >= _du_life[k]:
			_zero(_du_buf, b)
			continue
		_du_age[k] += dt
		var t := _du_age[k] / _du_life[k]
		var v := _du_vel[k] * exp(-2.2 * dt)
		v.y -= 0.6 * dt
		_du_vel[k] = v
		_du_pos[k] += v * dt
		# Grows quickly, then shrinks away over its last 40 %.
		var size := _du_size[k] * (0.55 + 0.9 * (1.0 - exp(-5.0 * t))) * clampf((1.0 - t) / 0.4, 0.0, 1.0)
		var p := _du_pos[k] - origin
		_box(_du_buf, b, p, size, float(k) * 1.3 + t * 0.8)
	InstanceBuffers.send(_sparks.multimesh.get_rid(), _sp_buf)
	InstanceBuffers.send(_dust.multimesh.get_rid(), _du_buf)


func _zero(buf: PackedFloat32Array, b: int) -> void:
	for j in 12:
		buf[b + j] = 0.0


## A streak at `p` along unit `d`, `w` thick and `l` long.
func _streak(buf: PackedFloat32Array, b: int, p: Vector3, d: Vector3, w: float, l: float) -> void:
	var side := d.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var up := side.cross(d)
	var x := side * w
	var y := up * w
	var z := d * l
	buf[b] = x.x
	buf[b + 1] = y.x
	buf[b + 2] = z.x
	buf[b + 3] = p.x
	buf[b + 4] = x.y
	buf[b + 5] = y.y
	buf[b + 6] = z.y
	buf[b + 7] = p.y
	buf[b + 8] = x.z
	buf[b + 9] = y.z
	buf[b + 10] = z.z
	buf[b + 11] = p.z


## A cube `s` on a side at `p`, turned `yaw` about the vertical.
func _box(buf: PackedFloat32Array, b: int, p: Vector3, s: float, yaw: float) -> void:
	var c := cos(yaw) * s
	var n := sin(yaw) * s
	buf[b] = c
	buf[b + 1] = 0.0
	buf[b + 2] = n
	buf[b + 3] = p.x
	buf[b + 4] = 0.0
	buf[b + 5] = s * 0.8
	buf[b + 6] = 0.0
	buf[b + 7] = p.y
	buf[b + 8] = -n
	buf[b + 9] = 0.0
	buf[b + 10] = c
	buf[b + 11] = p.z


## The crash's camera shake lives here, not in follow_camera.gd: settings.gd (loaded before the
## first frame, check_boot) reaches follow_camera.gd and must not reach collide_rules.gd.
var _impact_tier := CollideRules.Feedback.NONE
var _impact_normal := Vector3.ZERO
var _impact_usec := 0


## Start a camera-only impulse, with a wall-clock lifetime even across camera cuts.
func start_impact(tier: CollideRules.Feedback, normal: Vector3) -> void:
	if tier < CollideRules.Feedback.KNOCK or Access.shake() == 0.0:
		return
	_impact_tier = tier
	_lens_tier = tier
	_impact_normal = normal
	_impact_usec = Time.get_ticks_usec()


## Apply the collision shake after the usual camera placement.
func shake_cam(cam: Camera3D, view_size: float) -> void:
	if _impact_tier == CollideRules.Feedback.NONE:
		return
	var age := (Time.get_ticks_usec() - _impact_usec) * 0.000001
	if age >= float(CollideRules.FEEDBACK[_impact_tier]["shake"]):
		_impact_tier = CollideRules.Feedback.NONE
		return
	var basis := cam.global_transform.basis
	var direction := Vector2(basis.x.dot(_impact_normal), basis.y.dot(_impact_normal))
	FollowCamera.translate_view(cam, impact_share(_impact_tier, direction, age) * view_size)


## Behind the car and inside it the lens is placed after `shake_cam`, which it then overwrites, so a crash
## moved nothing there. The lens is thrown the way the car was going (against the hit's normal) by up to
## LENS_THROW m, eases back over LENS_TIME s and trembles by a LENS_TREMBLE of that; inside, LENS_INSIDE
## of it. Along the ground only, so it never dips into the road.
const LENS_THROW: Array[float] = [0.0, 0.0, 0.10, 0.22, 0.38]
const LENS_TIME: Array[float] = [0.0, 0.0, 0.25, 0.35, 0.45]
const LENS_RISE := 0.04
const LENS_TREMBLE := 0.12
const LENS_INSIDE := 0.25
var _lens_tier := CollideRules.Feedback.NONE


func shake_lens(cam: Camera3D, inside: bool) -> void:
	if _lens_tier == CollideRules.Feedback.NONE:
		return
	var age := (Time.get_ticks_usec() - _impact_usec) * 0.000001
	if age >= LENS_TIME[_lens_tier]:
		_lens_tier = CollideRules.Feedback.NONE
		return
	cam.global_position += lens_throw(_lens_tier, _impact_normal, age) * (LENS_INSIDE if inside else 1.0)


## Where the hit throws the lens `age` seconds after it (m): out in LENS_RISE s, then eased home.
static func lens_throw(tier: CollideRules.Feedback, normal: Vector3, age: float) -> Vector3:
	var time := LENS_TIME[tier]
	if age < 0.0 or age >= time:
		return Vector3.ZERO
	var out := smoothstep(0.0, LENS_RISE, age) * (1.0 - smoothstep(LENS_RISE, time, age))
	var level := Vector3(normal.x, 0.0, normal.z).limit_length()
	return -level * LENS_THROW[tier] * Access.shake() * out * (1.0 + LENS_TREMBLE * sin(TAU * 13.0 * age))


## Signed offset as a fraction of the view. The initial crash/big punch falls to zero in 40 ms.
static func impact_share(tier: CollideRules.Feedback, direction: Vector2, age: float) -> Vector2:
	var shake := Access.shake()
	if tier < CollideRules.Feedback.KNOCK or shake == 0.0:
		return Vector2.ZERO
	var row: Dictionary = CollideRules.FEEDBACK[tier]
	var trauma := maxf(0.0, 1.0 - age / float(row["shake"]))
	var punch := float(row["punch"]) * maxf(0.0, 1.0 - age / CollideRules.FEEDBACK_PUNCH_TIME)
	var amplitude := float(row["view"]) * trauma * trauma * cos(TAU * 13.0 * age) + punch
	return direction.limit_length() * amplitude * shake
