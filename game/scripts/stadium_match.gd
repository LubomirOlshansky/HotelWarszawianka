extends Node3D
## The match in Stadion Leguminy (landmarks/ujazdow.gd `_build_legia`), LEGUMINA against KISIEL, for the late
## striker's mission (striker_lift.gd, F 2026-12-23; docs/design/heli-striker.md): the lower tier full of fans who
## do the wave, two teams of box footballers (Oskar's place is free) and a referee, two goals, a ball, and a board
## with the score. It exists only on a run: `new`, add, and free it after.
## Everybody is drawn SIZE times life, as Oskar and his sofa are (striker.gd): life size is a dot from the air.
## Local frame: the pitch's middle on the grass, +z along the pitch, +x across it.
## Cost while it stands: the fans in SECTIONS draw calls (one MultiMesh each, moved as a whole by its node's
## height: the wave costs no script per fan), the footballers one (23 instances written a frame), the goals,
## the ball and the board one each. Built SECTIONS frames long, one section a frame.

const Models := preload("res://scripts/models.gd")
const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Striker := preload("res://scripts/striker.gd")

enum Act { WARM_UP, PLAY, GOAL }

## The pitch of `_build_legia`: its middle, its long axis, and its mown grass over the ground.
const CENTRE := Vector2(1138.739, 1498.972)
const AXIS := Vector2(-0.089966, 0.995945)
const GRASS := 0.45
const HALF := Vector2(34.0, 52.5)

## The floodlights after dark: two lamps with no shadow under the roof's edge, so the grass and the stands are lit
## and the roof's top is not. [height, share of the pitch's half length, reach, energy].
const LAMPS: Array[float] = [25.0, 0.5, 85.0, 4.0]

const SIZE := Striker.SIZE
const LEGUMINA := Color("#2bb365")
const KISIEL := Color("#d8335f")
const WHITE := Color("#f4f1ea")

## The lower tier: [half sizes, corner cut, height over the grass] at its first and last row.
const TIER: Array[Array] = [[Vector2(38.0, 55.5), 3.0, 0.75], [Vector2(54.0, 71.0), 12.0, 9.05]]
const SECTIONS := 10
const ROWS := 6
const SEAT_GAP := 2.3
const FULL := 0.84
## The section behind one goal that came for the guests.
const GUESTS := 3

const GOAL := Vector3(6.0, 4.2, 2.6)   ## half width, height, depth
## Where the board stands: the far touchline as the helicopter comes from the city.
const BOARD := Vector3(41.0, 4.5, 0.0)
const BOARD_PX := 0.34

## Homes in their own half, a share of HALF (x across, z from the own goal line at 1 to the middle at 0).
const FORMATION: Array[Vector2] = [Vector2(0, 0.93), Vector2(-0.62, 0.66), Vector2(-0.22, 0.72), Vector2(0.22, 0.72), Vector2(0.62, 0.66),
		Vector2(-0.7, 0.36), Vector2(-0.26, 0.42), Vector2(0.26, 0.42), Vector2(0.7, 0.36), Vector2(-0.34, 0.2), Vector2(0.34, 0.2)]
const RUN := 11.0          ## m/s, a footballer drawn SIZE times life
const PASS := Vector2(1.1, 2.2)
const KEEP_OFF := 15.0     ## m, everybody leaves the ring free while the sofa is up

var act := Act.WARM_UP
## 0..1, how much the fans jump; it falls back to CALM by itself.
var joy := 0.3
## The pitch spot everybody keeps clear of (local), INF for none, and whom LEGUMINA runs to after the goal.
var clear_of := Vector3.ZERO
var hero := Vector3.ZERO
## The ball (local, on the grass at y 0).
var ball_at := Vector3.ZERO

const CALM := 0.3

var _stands: Array[MultiMeshInstance3D] = []
var _built := 0
var _players: MultiMeshInstance3D
var _ball: MeshInstance3D
var _board: MeshInstance3D
var _buf := PackedFloat32Array()
var _at: Array[Vector2] = []
var _yaws := PackedFloat32Array()
var _t := 0.0
var _pass_t := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _pass_secs := 1.0
var _rng := RandomNumberGenerator.new()

static var _fan: ArrayMesh
static var _footballer: ArrayMesh
static var _goals: ArrayMesh
static var _shared_ball: ArrayMesh


## Where the match is played: `grass` the height of the grass.
static func frame(grass: float) -> Transform3D:
	return Transform3D(Basis(Vector3(AXIS.y, 0, -AXIS.x), Vector3.UP, Vector3(AXIS.x, 0, AXIS.y)), Vector3(CENTRE.x, grass, CENTRE.y))


func _init() -> void:
	name = "StadiumMatch"
	_rng.seed = 90
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	if _fan == null:
		_fan = _fan_mesh()
		_footballer = _footballer_mesh()
		_goals = _goals_mesh()
		_shared_ball = Striker.ball_mesh()
	_add(_goals, Vector3.ZERO)
	_ball = _add(_shared_ball, Vector3.ZERO)
	_ball.scale = Vector3.ONE * SIZE * 1.4
	_board = _add(board_mesh(0), BOARD)
	_players = _crowd(_footballer, FORMATION.size() * 2)
	_players.custom_aabb = AABB(Vector3(-40, 0, -60), Vector3(80, 6, 120))
	var legs: ShaderMaterial = Models.material().duplicate()
	legs.set_shader_parameter("walk", 0.3)
	_players.material_override = legs
	_buf.resize(FORMATION.size() * 2 * 16)
	for i in FORMATION.size() * 2:
		_at.append(_home(i))
		_yaws.append(0.0)
	_place_players(0.0)


func _add(m: Mesh, at: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = Models.material()
	n.position = at
	add_child(n)
	return n


func _crowd(m: Mesh, count: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = m
	mm.instance_count = count
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Models.material()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## The score after `goals` of LEGUMINA's.
func score(goals: int) -> void:
	_board.mesh = board_mesh(goals)


## The floodlights: on for a match after dark.
func lamps(on: bool) -> void:
	if not on:
		return
	for side: float in [-1.0, 1.0]:
		var l := OmniLight3D.new()
		l.position = Vector3(0, LAMPS[0], HALF.y * LAMPS[1] * side)
		l.omni_range = LAMPS[2]
		l.omni_attenuation = 0.7
		l.light_energy = LAMPS[3]
		l.light_color = Color("#f2f6ff")
		l.light_specular = 0.0
		add_child(l)


func _process(dt: float) -> void:
	_t += dt
	if _built < SECTIONS:
		_fill(_built)
		_built += 1
	joy = maxf(CALM, joy - 0.05 * dt)
	for i in _stands.size():
		# The wave: one crest goes round the bowl; with joy up the whole stand jumps.
		var crest := pow(maxf(0.0, cos(TAU * i / SECTIONS - _t * 0.9)), 6.0)
		var hop := absf(sin(_t * 6.5 + i * 1.3)) * smoothstep(CALM, 1.0, joy)
		_stands[i].position.y = maxf(crest * 0.9, hop * 1.3)
	_move_ball(dt)
	_place_players(dt)


# --- the fans -----------------------------------------------------------------------------------

## The tier's ring at `k` (0 the first row, 1 the last), eight corners round.
static func tier_ring(k: float) -> PackedVector2Array:
	var h: Vector2 = (TIER[0][0] as Vector2).lerp(TIER[1][0], k)
	var c := lerpf(TIER[0][1], TIER[1][1], k)
	return PackedVector2Array([Vector2(h.x, -h.y + c), Vector2(h.x, h.y - c), Vector2(h.x - c, h.y), Vector2(-h.x + c, h.y),
			Vector2(-h.x, h.y - c), Vector2(-h.x, -h.y + c), Vector2(-h.x + c, -h.y), Vector2(h.x - c, -h.y)])


static func _section(p: Vector2) -> int:
	return posmod(floori(p.angle() / TAU * SECTIONS + 0.5), SECTIONS)


## The fans of section `s`: seats along every row, most taken, all looking at the pitch.
func _fill(s: int) -> void:
	var seats: Array[Vector3] = []
	for r in ROWS:
		var k := (r + 0.5) / ROWS
		var ring := tier_ring(k)
		var y := lerpf(TIER[0][2], TIER[1][2], k)
		for e in ring.size():
			var a := ring[e]
			var b := ring[(e + 1) % ring.size()]
			var n := int(a.distance_to(b) / SEAT_GAP)
			for i in n:
				var p := a.lerp(b, (i + 0.5) / n)
				if _section(p) == s and _rng.randf() < FULL:
					seats.append(Vector3(p.x, y, p.y))
	var node := _crowd(_fan, seats.size())
	var buf := PackedFloat32Array()
	buf.resize(seats.size() * 16)
	var ours := KISIEL if s == GUESTS else LEGUMINA
	for i in seats.size():
		var p := seats[i]
		var roll := _rng.randf()
		var c := ours if roll < 0.55 else (WHITE if roll < 0.8 else (ours.darkened(0.35) if roll < 0.92 else Color("#e8b23a")))
		CityLife.put(buf, i, p + Vector3(0, _rng.randf_range(-0.25, 0.15), 0), atan2(p.x, p.z) + _rng.randf_range(-0.2, 0.2),
				Vector3.ONE * SIZE * _rng.randf_range(0.92, 1.08), c, 2.0)
	InstanceBuffers.send(node.multimesh.get_rid(), buf)
	_stands.append(node)


# --- the teams ----------------------------------------------------------------------------------

## Footballer `i`'s place: 0..10 LEGUMINA (its goal at -z), 11..21 KISIEL. The last one of LEGUMINA's is
## Oskar's: the referee has it, in the middle, until he comes.
func _home(i: int) -> Vector2:
	var side := -1.0 if i < FORMATION.size() else 1.0
	if i == FORMATION.size() - 1:
		return Vector2(-10.0, 8.0)
	var f := FORMATION[i % FORMATION.size()]
	return Vector2(f.x * HALF.x, f.y * HALF.y * side)


## The ball rolls from foot to foot while they play; in the warm-up it waits by the middle.
func _move_ball(dt: float) -> void:
	if act == Act.PLAY:
		_pass_t += dt
		if _pass_t >= _pass_secs:
			_pass_t = 0.0
			_from = ball_at
			_to = Vector3(_rng.randf_range(-0.8, 0.8) * HALF.x, 0, _rng.randf_range(-0.75, 0.75) * HALF.y)
			_pass_secs = _rng.randf_range(PASS.x, PASS.y) * maxf(0.5, _from.distance_to(_to) / 35.0)
		var k := _pass_t / _pass_secs
		ball_at = _from.lerp(_to, 1.0 - (1.0 - k) * (1.0 - k)) + Vector3(0, 9.0 * k * (1.0 - k), 0)
	else:
		_from = ball_at
		_to = ball_at
		_pass_t = _pass_secs
	_ball.position = ball_at + Vector3(0, 0.27 * SIZE, 0)
	_ball.rotation = Vector3(ball_at.z, 0, -ball_at.x) * 1.2


## Everyone runs to where he should be, and is written into the MultiMesh.
func _place_players(dt: float) -> void:
	var team := FORMATION.size()
	var ball := Vector2(ball_at.x, ball_at.z)
	var near: Array[int] = [-1, -1]
	if act == Act.PLAY:
		for i in team * 2:
			var s := i / team
			if i % team != 0 and i != team - 1 and (near[s] < 0 or _at[i].distance_squared_to(ball) < _at[near[s]].distance_squared_to(ball)):
				near[s] = i
	for i in team * 2:
		var keeper := i % team == 0
		var to := _home(i)
		var look := ball
		match act:
			Act.PLAY:
				to += (ball - to) * Vector2(0.25, 0.4) if not keeper else Vector2(ball.x * 0.15, 0)
				if i in near:
					to = ball + (_at[i] - ball).normalized() * 1.8
			Act.GOAL:
				# LEGUMINA runs to Oskar, KISIEL looks at its boots.
				if i < team and not keeper:
					to = Vector2(hero.x, hero.z) + Vector2.from_angle(TAU * i / (team - 1.0) + 0.4) * (4.2 + (i % 3) * 1.3)
				else:
					to = _at[i]
				look = Vector2(hero.x, hero.z)
			_:
				to += Vector2(sin(_t * 0.9 + i * 2.1), cos(_t * 0.7 + i)) * 2.2
		if clear_of != Vector3.INF:
			var off := to - Vector2(clear_of.x, clear_of.z)
			if off.length() < KEEP_OFF:
				to = Vector2(clear_of.x, clear_of.z) + (off.normalized() if off.length() > 0.5 else Vector2.from_angle(i)) * KEEP_OFF
		var step := to - _at[i]
		var fast := minf(step.length() * 2.0, RUN)
		_at[i] += step.limit_length(fast * dt)
		var running := fast > 2.0
		var dir := step if running else look - _at[i]
		if dir.length() > 0.1:
			_yaws[i] = lerp_angle(_yaws[i], atan2(-dir.x, -dir.y), 1.0 - exp(-8.0 * dt))
		var hop := 0.0
		if act == Act.GOAL and i < team and not running:
			hop = absf(sin(_t * 8.0 + i)) * 0.9
		var c := LEGUMINA if i < team else KISIEL
		if keeper:
			c = Color("#ffc23a") if i < team else Color("#54c6e8")
		elif i == team - 1:
			c = Color("#26282e")
		CityLife.put(_buf, i, Vector3(_at[i].x, hop, _at[i].y), _yaws[i], Vector3.ONE * SIZE, c, 0.0 if running else 2.0)
	InstanceBuffers.send(_players.multimesh.get_rid(), _buf)


# --- the meshes ---------------------------------------------------------------------------------

## A fan with both arms up, facing -z, 40 triangles: shirt, head, arms.
static func _fan_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, 0.72, 0), Vector3(0.5, 1.0, 0.3), Models.fin(Color.WHITE, Models.PAINT))
	s.box(Vector3(0, 1.4, 0), Vector3(0.27, 0.32, 0.27), Models.fin(Models.SKIN))
	for x: float in [-0.33, 0.33]:
		s.box(Vector3(x, 1.38, -0.04), Vector3(0.13, 0.62, 0.14), Models.fin(Color.WHITE, Models.PAINT))
	return s.mesh()


## A footballer facing -z: the shirt and socks take the instance's colour, the shorts are white; UV.y
## marks the legs for the shader's stride (models.gd PERSON).
static func _footballer_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for side: float in [-1.0, 1.0]:
		var x := 0.12 * side
		s.box(Vector3(x, 0.72, 0), Vector3(0.2, 0.3, 0.24), Models.fin(WHITE, Models.FIXED, side))
		s.box(Vector3(x, 0.5, 0), Vector3(0.15, 0.16, 0.17), Models.fin(Models.SKIN, Models.FIXED, side))
		s.box(Vector3(x, 0.26, 0), Vector3(0.16, 0.34, 0.18), Models.fin(Color.WHITE, Models.PAINT, side))
		s.box(Vector3(x, 0.05, -0.05), Vector3(0.16, 0.1, 0.3), Models.fin(Models.SHOE, Models.FIXED, side))
		s.box(Vector3(0.31 * side, 1.26, 0), Vector3(0.14, 0.28, 0.17), Models.fin(Color.WHITE, Models.PAINT))
		s.box(Vector3(0.31 * side, 0.97, -0.03), Vector3(0.1, 0.32, 0.12), Models.fin(Models.SKIN))
	s.box(Vector3(0, 1.12, 0), Vector3(0.48, 0.56, 0.28), Models.fin(Color.WHITE, Models.PAINT))
	s.box(Vector3(0, 1.58, 0), Vector3(0.26, 0.28, 0.27), Models.fin(Models.SKIN))
	s.box(Vector3(0, 1.72, 0.03), Vector3(0.29, 0.12, 0.3), Models.fin(Models.HAIR))
	return s.mesh()


## Both goals as surface arrays, for the bowl that keeps them there between matches (legia_bowl.gd).
static func goals_arrays() -> Array:
	var s := _goals_shape()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = s.pos
	arrays[Mesh.ARRAY_NORMAL] = s.nrm
	arrays[Mesh.ARRAY_COLOR] = s.col
	arrays[Mesh.ARRAY_TEX_UV] = s.uv
	return arrays


## Both goals: posts, bar, and a net of thin bars; drawn larger than life, as everybody is.
static func _goals_mesh() -> ArrayMesh:
	return _goals_shape().mesh()


static func _goals_shape() -> Models.Shape:
	var s := Models.Shape.new()
	var post := Models.fin(Color.WHITE)
	var net := Models.fin(Color("#8fa39a"))
	for side: float in [-1.0, 1.0]:
		var z := HALF.y * side
		var back := z + GOAL.z * side
		for x: float in [-GOAL.x, GOAL.x]:
			s.box(Vector3(x, GOAL.y * 0.5, z), Vector3(0.5, GOAL.y, 0.5), post)
			s.box(Vector3(x, 0.1, (z + back) * 0.5), Vector3(0.14, 0.14, GOAL.z), net)
			s.box(Vector3(x, GOAL.y - 0.1, z + 0.75 * side), Vector3(0.14, 0.14, 1.5), net)
			for h: float in [1.4, 2.8]:
				var deep := lerpf(GOAL.z, 1.5, h / GOAL.y)
				s.box(Vector3(x, h, z + deep * 0.5 * side), Vector3(0.1, 0.1, deep), net)
		s.box(Vector3(0, GOAL.y, z), Vector3(GOAL.x * 2.0 + 0.5, 0.5, 0.5), post)
		for i in 9:
			var x := lerpf(-GOAL.x, GOAL.x, i / 8.0)
			s.quad(Vector3(x - 0.06, GOAL.y, z + 1.5 * side), Vector3(x + 0.06, GOAL.y, z + 1.5 * side), Vector3(x + 0.06, 0.05, back),
					Vector3(x - 0.06, 0.05, back), net, Vector3(0, 0.5, -side))
		for h: float in [0.1, 1.4, 2.8, 4.1]:
			s.box(Vector3(0, h, lerpf(back, z + 1.5 * side, h / GOAL.y)), Vector3(GOAL.x * 2.0, 0.1, 0.1), net)
	return s


## The board over the far stand, read from the pitch side (-x): LEGUMINA's row over KISIEL's.
static func board_mesh(goals: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Array] = [["LEGUMINA", str(goals), Color("#7dffa8")], ["KISIEL", "0", Color("#ff8fae")]]
	var wide := (PixelFont.width("LEGUMINA 00") + 6) * BOARD_PX
	var high := PixelFont.LINE * 2.0 * BOARD_PX + 1.2
	Models.box(st, Vector3(0, high * 0.5, 0), Vector3(0.7, high, wide), Color("#17202b"))
	Models.box(st, Vector3(0.1, high + 0.15, 0), Vector3(0.9, 0.3, wide + 0.4), WHITE)
	for z: float in [-wide * 0.36, wide * 0.36]:
		Models.box(st, Vector3(0.2, -2.0, z), Vector3(0.6, 4.0, 0.6), Color("#8b9298"))
	# Seen from -x with +y up, the reader's right is +z... (forward +x, up +y: right = forward x up = +z).
	for r in 2:
		var y := high - 0.4 - r * PixelFont.LINE * BOARD_PX
		PixelFont.add_quads(st, rows[r][0], Vector3(-0.38, y, -wide * 0.5 + BOARD_PX * 3), Vector3(0, 0, 1), Vector3.DOWN, BOARD_PX, rows[r][2], Models.LIT_SIGN)
		PixelFont.add_quads(st, rows[r][1], Vector3(-0.38, y, wide * 0.5 - BOARD_PX * (3 + PixelFont.width(rows[r][1]))), Vector3(0, 0, 1), Vector3.DOWN, BOARD_PX,
				Color("#ffe27a"), Models.LIT_SIGN)
	return st.commit()
