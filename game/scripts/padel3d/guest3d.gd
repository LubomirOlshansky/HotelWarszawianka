extends Node3D
## The boar of the 3D padel (F 2026-12-24 and 25: a wild boar runs onto the court, in both games): in the
## middle of a rally a sow trots in through the gap beside the net with two piglets behind her, goes for the
## ball and carries it off. A ball she stops is played again by the same server, so nobody loses a point to a
## joke. The plan of the visits and the walk are here; the picture is the city's own boar (boar_models.gd),
## three animals in one draw. match3d.gd calls match_sim.gd's `let_again` and says the words.
## The pixel padel has the same guest in padel_px/guest.gd.

const Sim := preload("res://scripts/padel3d/match_sim.gd")
const Boars := preload("res://scripts/boar_models.gd")
const SCALE: Array[float] = [1.15, 1.25, 1.1]
const KIND: Array[int] = [Boars.SOW, Boars.PIGLET, Boars.PIGLET]
## How far behind her the piglets are, in seconds of her way.
const BEHIND: Array[float] = [0.0, 0.34, 0.62]
const TROT := 4.6
const RUN := 6.8
const STAY := 6.0
## She comes from behind the side stands, through the gap at this distance from the net.
const GAP := 0.6
const OUTSIDE := 9.0
## Her first visit is in the second or third point, the next ones so many points later.
const PAUSE := 5
const MOST := 2
## A rally is this long before she walks into it, and she is seen this long before the ball can be hers (s).
const HITS := 2
const LOOK_ROUND := 1.0
const REACH := 1.05
const LOW := 1.25
## How much room she leaves a player.
const ROOM := 1.25
const SNOUT := Vector3(0.0, 0.42, -0.86)

## What has just happened, read once by the match: "in", "take" (the ball stops here), "keep" (she finds it
## after the point) or "".
var news := ""
var has_ball := false
var pos := Vector2.ZERO
var _here := false
var _going := false
var _face := 0.0
var _end := 1.0
var _wall := 1.0
var _t := 0.0
var _came := 0
var _next := 1
var _points := 0
var _phase: Array[float] = [0.0, 0.3, 0.7]
var _was: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _turns: Array[float] = [0.0, 0.0, 0.0]
## Her way so far, one place every STEP seconds, newest last.
var _way: PackedVector2Array = []
var _since := 0.0
var _herd: MultiMesh
var _prize: MeshInstance3D

const STEP := 0.02


## `ball` is the match's own ball: she carries one like it.
func _init(ball: MeshInstance3D) -> void:
	_herd = MultiMesh.new()
	_herd.transform_format = MultiMesh.TRANSFORM_3D
	_herd.use_custom_data = true
	_herd.mesh = Boars.mesh()
	_herd.instance_count = 3
	RenderingServer.multimesh_set_physics_interpolated(_herd.get_rid(), false)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _herd
	node.material_override = Boars.material()
	node.custom_aabb = AABB(Vector3(-14, -0.2, -14), Vector3(28, 2.2, 28))
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)
	_prize = MeshInstance3D.new()
	_prize.mesh = ball.mesh
	_prize.material_override = ball.material_override
	_prize.scale = ball.scale * 1.3
	add_child(_prize)
	visible = false


## A new match: nobody has come yet. `luck` keeps the plan the same for the same match.
func reset(luck: int) -> void:
	_leave()
	_came = 0
	_points = 0
	_next = 1 + absi(luck) % 2


func here() -> bool:
	return _here


## She has only just run in: nobody else's words cover hers.
func just_in() -> bool:
	return _here and _t < 1.2


## A point is over: the plan counts it.
func point() -> void:
	_points += 1


## `dt` seconds of the match on.
func step(dt: float, sim: Sim) -> void:
	news = ""
	if not _here:
		if _came < MOST and _points >= _next and sim.phase == &"rally" and sim.rally_hits >= HITS and not sim.petarda \
				and not _golden(sim):
			come(sim)
		return
	_t += dt
	var ball := sim.ball.position
	var playing := sim.phase == &"rally"
	if not _going and (_t > STAY or sim.phase != &"rally" and sim.phase != &"point"):
		_going = true
	if not _going and not has_ball and _t > LOOK_ROUND and absf(pos.x) < Sim.Ball.HALF_WIDTH and (playing or sim.phase == &"point") \
			and not (playing and sim.petarda) and ball.y < LOW and pos.distance_to(Vector2(ball.x, ball.z)) < REACH:
		news = "take" if playing else "keep"
		has_ball = true
		_going = true
	var goal := _wants(sim)
	var speed := RUN if _going or pos.distance_to(goal) > 2.5 else TROT
	var way := goal - pos
	if way.length() > 0.05:
		_face = rotate_toward(_face, atan2(-way.x, -way.y), 9.0 * dt)
	pos = pos.move_toward(goal, speed * dt)
	# Round people, not through them.
	for who in sim.players:
		var off := pos - who.position
		var near := off.length()
		if near < ROOM and near > 0.01:
			pos += off / near * (ROOM - near) * minf(9.0 * dt, 1.0)
	_since += dt
	while _since >= STEP:
		_since -= STEP
		_way.append(pos)
	if _going and absf(pos.x) > OUTSIDE - 0.1 and absf(_place(2).x) > OUTSIDE - 0.6:
		_leave()
		return
	_draw_herd(dt)


## She comes in on the half the ball flies to, from the side it is farther from.
func come(sim: Sim) -> void:
	_here = true
	news = "in"
	visible = true
	_prize.visible = false
	_came += 1
	_next = _points + PAUSE
	_t = 0.0
	_since = 0.0
	_going = false
	has_ball = false
	_end = signf(sim.ball.velocity.z) if sim.ball.velocity.z != 0.0 else 1.0
	_wall = -1.0 if sim.ball.position.x > 0.0 else 1.0
	pos = Vector2(_wall * (OUTSIDE - 2.0), _end * GAP)
	_face = PI * 0.5 * _wall
	_way = [pos]
	for i in 3:
		_was[i] = pos
		_turns[i] = _face


## The point that decides a game or a tie-break stays a serious one.
static func _golden(sim: Sim) -> bool:
	return sim.score.is_tiebreak() or sim.score.points == Vector2i(3, 3)


## Where the ball she carries is.
func snout() -> Vector3:
	return Vector3(pos.x, 0.0, pos.y) + Basis(Vector3.UP, _face) * SNOUT * SCALE[0]


## Someone this close jumps out of the way.
func scares(at: Vector3) -> bool:
	return _here and absf(pos.x) < Sim.Ball.HALF_WIDTH + 0.5 and pos.distance_to(Vector2(at.x, at.z)) < 1.8


func _wants(sim: Sim) -> Vector2:
	var gap := Vector2(_wall * Sim.Ball.HALF_WIDTH, _end * GAP)
	var inside := absf(pos.x) < Sim.Ball.HALF_WIDTH - 0.1
	if _going:
		return gap if inside and pos.distance_to(gap) > 0.35 else Vector2(_wall * (OUTSIDE + 2.0), _end * GAP)
	if not inside:
		return gap - Vector2(_wall * 0.6, 0.0)
	var land: Vector3 = sim.landing() if sim.phase == &"rally" else sim.ball.position
	var at := land if land.is_finite() and land.z * _end > 0.0 else sim.ball.position
	return Vector2(clampf(at.x, -4.4, 4.4), _end * clampf(at.z * _end, 0.9, 9.2))


func _place(i: int) -> Vector2:
	return _way[maxi(_way.size() - 1 - roundi(BEHIND[i] / STEP), 0)] if i > 0 else pos


func _draw_herd(dt: float) -> void:
	_prize.visible = has_ball
	_prize.position = snout()
	for i in 3:
		var at := _place(i)
		var moved := at - _was[i]
		var speed := moved.length() / maxf(dt, 0.001)
		_was[i] = at
		if i == 0:
			_turns[i] = _face
		elif moved.length() > 0.002:
			_turns[i] = rotate_toward(_turns[i], atan2(-moved.x, -moved.y), 10.0 * dt)
		_phase[i] = Boars.step(_phase[i], moved.length(), speed, SCALE[i], KIND[i]) if speed > 0.1 else Boars.idle(_phase[i], dt)
		_herd.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _turns[i]).scaled(Vector3.ONE * SCALE[i]), Vector3(at.x, 0.0, at.y)))
		_herd.set_instance_custom_data(i, Boars.custom(KIND[i], _phase[i], Boars.gait(speed, SCALE[i], KIND[i]), 0.0, true, 0.4 + 0.2 * i))


func _leave() -> void:
	_here = false
	_going = false
	has_ball = false
	visible = false
	news = ""
	_way = []
