extends Node3D
## The kit of road works that take a lane (F, 31 Dec 2026: "study how road works look"): what stands on the ground,
## drawn from real Warsaw sites of 2026 (Solidarności / Jana Pawła II, rondo de Gaulle'a, plac Zawiszy). A
## curved row of water barriers, red and white by turns, leads the lane away from the kerb; striped boards on
## rubber feet stand outside it, one leans; a yellow line runs along it and the old
## white dashes before it are crossed out; mesh fence along the pavement; a sand heap, a trench, pipes, a digger
## that digs, one man with a jackhammer and the rest of the crew watching him.
##
## It only draws and stands in the way: when and where works appear, the closed lane and the crew's words are
## the caller's (crash_scenes.gd). Everything is made once, in the load (`_init`), so `place` is a table of
## transforms and may run while driving. Three MultiMeshes in the models' material, one a family (FLOW, POSTS,
## YARD): three draw calls while a site stands, none otherwise.
##
## Places on a site are (along, across): metres from its start with the traffic, and from the kerb, over 0 on
## the pavement, under 0 on the road.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")

## The shapes, four a family: a barrier, 1 m of painted line, the jackhammer, a worker's helmet and vest band;
## a striped board, a fence panel, the arrow board, the works triangle; the digger, its boom, its stick
## with the bucket, the yard (heap, trench, pipes, toilet).
enum { BARRIER, LINE, HAMMER, HELMET, BOARD, FENCE, ARROW, TRIANGLE, DIGGER, BOOM_ARM, STICK_ARM, HEAPS }
enum { FLOW, POSTS, YARD }
const CAPS := [128, 32, 4]

## How long a site may be (m), and how much of the road it takes, its yellow line included.
const SHORTEST := 26.0
const LONGEST := 40.0
const DEEP := 3.1
## The barrier row: a module's step (m), its line on the road, how long the row leads in and out (m).
const STEP := 1.3
const ROW := -2.3
const LEAD_IN := 9.0
const LEAD_OUT := 4.5
## The yellow line keeps this far outside the row (m), and LIFT over the ground: the drawn road stands up to
## about 0.2 m over it (closed_course_scene.gd PAINT_Y).
const LINE_OUT := 0.76
const LINE_WIDE := 0.14
const LIFT := 0.24
const BOARD_EVERY := 5
const BOARD_OUT := 0.56
const FENCE_AT := 1.75
const PANEL := 3.5
const CREW := 6
## The yard's middle from the site's start, and the digger's from there (m).
const YARD_AT := 13.6
const DIGGER_AT := 6.6
const DIGGER_ACROSS := -0.85
const HEAPS_LONG := 9.0
## The arrow board behind the end of the lead-in, and the warning sign on the pavement well before the site.
const ARROW_AT := Vector2(6.6, -0.62)
const SIGN_AT := Vector2(-20.0, 0.55)
## The yard may slide on from YARD_AT to this far before the site's end (m).
const YARD_ROOM := 14.5

const RED := Color("#d8262b")
const WHITE := Color("#f6f3ec")
const YELLOW := Color("#ffc21a")
const DARK := Color("#2f3033")
const STEEL := Color("#aeb3b8")
const CONCRETE := Color("#b9b5aa")
const SAND := Color("#dcb878")
const DIGGERS: Array[Color] = [Color("#f2a51c"), Color("#d4382c"), Color("#f0b41c")]
const VESTS: Array[Color] = [Color("#ff7a1a"), Color("#e8f23a"), Color("#ff7a1a"), Color("#ff7a1a"), Color("#e8f23a"),
		Color("#ff7a1a")]
const HATS: Array[Color] = [Color("#ffd21f"), Color("#f4f1ea"), Color("#ffd21f"), Color("#e0452c"), Color("#ffd21f"),
		Color("#ffd21f")]
## The arm: its hinge from the digger's middle (ahead, up), the two links' lengths (m).
const HINGE := Vector2(0.85, 1.55)
const BOOM := 3.0
const STICK := 2.0
## A round of the bucket: [share of the round, ahead of the digger, over the ground, full].
const DIG_ROUND := [[0.0, 4.1, 0.5, 0.0], [0.18, 3.5, 0.2, 0.0], [0.34, 2.5, 0.35, 1.0], [0.55, 2.7, 2.3, 1.0],
		[0.72, 4.0, 2.7, 1.0], [0.8, 4.3, 2.5, 0.0], [1.0, 4.1, 0.5, 0.0]]
const ROUND_TIME := 7.0
## The jackhammer: a burst, then a breath (s). He stops while the player stands this near (m).
const BURST := 1.7
const REST := 1.1
const STARED := 9.0
const EARSHOT := 70.0

## A burst begins: play "jackhammer" at `at`.
signal hammered(at: Vector3)

var length := 0.0
## The crew: where each one stands, his way to look, his vest (the caller draws the figures; 0 has the jackhammer).
var crew: Array[Vector3] = []
var crew_yaw := PackedFloat32Array()
## Each man's turn and hop as last drawn.
var _posed := PackedVector2Array()
var _steps := 0
var _rested := false

var _sets: Array[MultiMeshInstance3D] = []
var _bufs: Array[PackedFloat32Array] = []
var _used := PackedInt32Array([0, 0, 0])
var _kerb := PackedVector2Array()
var _cum := PackedFloat32Array()
var _height := Callable()
var _body: StaticBody3D
var _boxes: Array[CollisionShape3D] = []
var _solids := 0
var _digger := Transform3D.IDENTITY
var _paint := Color.WHITE
var _hammer := 0
var _hats := 0
var _t := 0.0
var _burst := -1
var _odd := false
## The parts of a new site still to lay out.
var _todo: Array[Callable] = []
var _build := Thread.new()
var _warm_tools: Array[SurfaceTool] = []
var _yards: Array[ArrayMesh] = []
var _unfurnished := false
var _has_digger := true
var _fittings := {}
var _draw_crew := PackedByteArray()


func _init(late := false) -> void:
	name = "WorksKit"
	visible = false
	if late and _build.start(_make_tools) == OK:
		return
	for f in 3:
		var mesh := Models.family(shapes(f))
		_add_family(f, mesh)
		if f == YARD:
			_yards.append(mesh)
	_finish_build()


## The triangle work needs no renderer. Commit one family per driving frame.
func _make_tools() -> Array[SurfaceTool]:
	var tools: Array[SurfaceTool] = []
	for f in 3:
		tools.append(Models.family_tool(shapes(f)))
	tools.append(Models.family_tool(shapes(YARD, false)))
	return tools


func warm() -> bool:
	if _body != null:
		return true
	if _build.is_started():
		if _build.is_alive():
			return false
		_warm_tools = _build.wait_to_finish()
		return false
	if not _warm_tools.is_empty():
		var f := 4 - _warm_tools.size()
		var mesh := (_warm_tools.pop_front() as SurfaceTool).commit()
		if f < 3:
			_add_family(f, mesh)
		if f >= YARD:
			_yards.append(mesh)
		return false
	_finish_build()
	return true


func _exit_tree() -> void:
	if _build.is_started():
		_build.wait_to_finish()


func _add_family(f: int, mesh: ArrayMesh) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = CAPS[f]
	mm.visible_instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Models.material()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	_sets.append(mmi)
	var buf := PackedFloat32Array()
	buf.resize(CAPS[f] * 16)
	_bufs.append(buf)


func _finish_build() -> void:
	_body = StaticBody3D.new()
	_body.name = "WorksBody"
	_body.set_meta(&"solid", &"prop")
	add_child(_body)
	for i in 14:
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.disabled = true
		_body.add_child(shape)
		_boxes.append(shape)
	crew.resize(CREW)
	crew_yaw.resize(CREW)
	_posed.resize(CREW)
	_draw_crew.resize(CREW)


## Works along `kerb` (the kerb's line on the ground plan, with the traffic, the pavement on its right), from its
## first point. `height` is the map's ground_height. The same `seed_value` gives the same site. It is laid out a part
## a frame by the next six calls of `step` and shows with the last (`at_once`: here and now), so it costs a driving
## frame no more than a few tenths of a millisecond.
func place(kerb: PackedVector2Array, long: float, seed_value: int, height: Callable, at_once := false, fittings := {}, staged := false) -> void:
	clear()
	_fittings = fittings
	_kerb = kerb
	_height = height
	_cum = PackedFloat32Array()
	var stations: PackedFloat32Array = fittings.get("stations", PackedFloat32Array())
	if stations.is_empty():
		_cum.append(0.0)
		for i in range(1, kerb.size()):
			_cum.append(_cum[i - 1] + kerb[i].distance_to(kerb[i - 1]))
	else:
		var origin: float = fittings["origin"]
		for s: float in stations:
			_cum.append(s - origin)
	length = clampf(minf(long, _cum[_cum.size() - 1]), SHORTEST, LONGEST)
	var pick := absi(hash(seed_value))
	_paint = DIGGERS[pick % DIGGERS.size()]
	_t = 0.0
	_burst = -1
	_steps = 0
	_rested = false
	_posed.fill(Vector2.INF)
	_todo = [_row.bind(pick), _marks, _fences, _yard.bind(pick), _people.bind(pick)]
	if not staged:
		_todo.append(show_site)
	if at_once:
		while not _todo.is_empty():
			(_todo.pop_front() as Callable).call()


func prepared() -> bool:
	return length > 0.0 and _todo.is_empty()


## Bodies and meshes appear together with the lane closure.
func show_site() -> void:
	# The site stays where it is, so its bounds are set once.
	var box := AABB(spot(Vector2.ZERO), Vector3.ZERO).expand(spot(Vector2(length, 0.0))).expand(spot(Vector2(length * 0.5, 0.0)))
	for f in 3:
		_send(f)
		_sets[f].multimesh.custom_aabb = box.grow(20.0 if f != YARD else 8.0)
	for i in _solids:
		_boxes[i].disabled = false
	visible = true


func clear() -> void:
	visible = false
	length = 0.0
	_todo.clear()
	_solids = 0
	for f in 3:
		_used[f] = 0
	for b in _boxes:
		b.disabled = true


## Every frame while a site stands: the digger digs and the jackhammer shakes. `figure` draws one of the crew
## (index, at, yaw, hop, pose of pedestrians.gd, vest).
func step(dt: float, player: Vector3, figure: Callable) -> void:
	if length <= 0.0:
		return
	if not _todo.is_empty():
		(_todo.pop_front() as Callable).call()
		return
	if not visible:
		return
	_t += dt
	_odd = not _odd
	if _odd:
		return  # 30 times a second is enough for all of it
	var away := player.distance_to(crew[0])
	if away > EARSHOT * 2.0:
		return
	var stared := away < STARED
	var beat := fposmod(_t, BURST + REST)
	var works := beat < BURST and not stared
	if works and _burst != floori(_t / (BURST + REST)):
		_burst = floori(_t / (BURST + REST))
		if away < EARSHOT:
			hammered.emit(crew[0])
	var shake := 0.035 * sin(_t * 90.0) if works else 0.0
	# Only what moved is written and sent: the hammer while it runs, the men's slow turning ten times a second.
	var moved := works or not _rested
	_rested = not works
	_steps += 1
	if moved:
		_put_at(FLOW, _hammer, HAMMER, crew[0] + _look(crew_yaw[0]) * 0.42 + Vector3.UP * absf(shake),
				Basis(Vector3.UP, crew_yaw[0]), RED)
	var to := player - crew[0]
	for i in CREW:
		if not _draw_crew[i]:
			continue
		# They all look at the player when he stops beside them; else at the one who works.
		var yaw := atan2(-to.x, -to.z) if stared else crew_yaw[i]
		var hop := absf(shake) if i == 0 else 0.0
		if i > 0 and not stared:
			if _steps % 3 != 0 and _posed[i].is_finite():
				continue
			yaw += 0.18 * sin(_t * 0.7 + i * 2.1)
		var pose := Vector2(yaw, hop)
		if pose.is_equal_approx(_posed[i]):
			continue
		_posed[i] = pose
		moved = true
		if figure.is_valid():
			figure.call(i, crew[i], yaw, hop, Pedestrians.POSE_STILL, VESTS[i])
		_put_at(FLOW, _hats + i, HELMET, crew[i] + Vector3.UP * hop, Basis(Vector3.UP, yaw), HATS[i])
	if moved:
		_send(FLOW)
	if _has_digger:
		_dig(fposmod(_t / ROUND_TIME, 1.0))
		_send(YARD)


## The point of the site at `p` (along, across) on the ground.
func spot(p: Vector2) -> Vector3:
	var way := _way(p.x)
	var at := _on_kerb(p.x) + Vector2(-way.y, way.x) * p.y
	return Vector3(at.x, float(_height.call(at.x, at.y)), at.y)


## The barrier row's points, module by module: (along, across).
static func row(long: float) -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(0.0, 0.05)])
	for k in range(1, 7):
		var u := k / 6.0
		line.append(Vector2(LEAD_IN * u, lerpf(0.05, ROW, smoothstep(0.0, 1.0, u))))
	line.append(Vector2(long - LEAD_OUT, ROW))
	for k in range(1, 5):
		var u := k / 4.0
		line.append(Vector2(long - LEAD_OUT * (1.0 - u), lerpf(ROW, 0.05, smoothstep(0.0, 1.0, u))))
	return _paced(line, STEP)


static func _paced(line: PackedVector2Array, every: float) -> PackedVector2Array:
	var out := PackedVector2Array([line[0]])
	var left := every
	for i in range(1, line.size()):
		var a := line[i - 1]
		var gone := 0.0
		var span := a.distance_to(line[i])
		while span - gone >= left:
			gone += left
			out.append(a.lerp(line[i], gone / span))
			left = every
		left -= span - gone
	return out


func _row(pick: int) -> void:
	var pts := row(length)
	var ground: Array[Vector3] = []
	for p in pts:
		ground.append(spot(p))
	var red := false
	for i in range(1, pts.size()):
		# Nobody measured it: each a little out of line, and now and then two of a colour in a row.
		var slip := sin(i * 2.7 + pick % 7)
		if (i * 5 + pick) % 7 != 0:
			red = not red
		_put(BARRIER, (ground[i - 1] + ground[i]) * 0.5, _along(ground[i - 1], ground[i]) * Basis(Vector3.UP, slip * 0.05), RED if red else WHITE)
	# Boards on the traffic's side, close together where the lane is led away; one leans back.
	var boards: Array[Vector3] = []
	var i := 1
	while i < pts.size() - 1:
		var side := (pts[i + 1] - pts[i - 1]).normalized()
		boards.append(spot(pts[i] + Vector2(side.y, -side.x) * BOARD_OUT))
		i += 2 if pts[i].x < LEAD_IN else BOARD_EVERY
	var leans := 1 + pick % 3
	for k in boards.size():
		var turn := Basis(Vector3.UP, _yaw_at(k * 1.0))
		if k == leans:
			turn = turn * Basis(Vector3.RIGHT, -0.2)
		_put(BOARD, boards[k], turn, WHITE)
	# What a car meets: the row in stretches of three modules.
	i = 0
	while i < pts.size() - 1:
		var j := mini(i + 3, pts.size() - 1)
		_solid(ground[i], ground[j], Vector3(0.5, 1.1, 0.0))
		i = j


## The yellow line outside the row, and the old dashes before it crossed out.
func _marks() -> void:
	var line := PackedVector2Array([Vector2(-7.0, ROW - LINE_OUT * 0.5)])
	var pts := row(length)
	for i in range(1, pts.size() - 1):
		if pts[i].x < 1.5:
			continue
		var side := (pts[i + 1] - pts[i - 1]).normalized()
		line.append(pts[i] + Vector2(side.y, -side.x) * LINE_OUT)
	# The lead-in's line starts at the kerb, as painted there.
	line[0] = Vector2(-1.5, -0.35)
	for i in range(1, line.size()):
		_stripe(line[i - 1], line[i], LINE_WIDE, YELLOW)
	for k in 3:
		var at := Vector2(-3.0 - k * 6.0, -DEEP - 0.25)
		_stripe(at + Vector2(-0.6, -0.28), at + Vector2(0.6, 0.28), 0.13, YELLOW)
		_stripe(at + Vector2(-0.6, 0.28), at + Vector2(0.6, -0.28), 0.13, YELLOW)


func _stripe(a: Vector2, b: Vector2, wide: float, paint: Color) -> void:
	var p := spot(a) + Vector3.UP * LIFT
	var q := spot(b) + Vector3.UP * LIFT
	var turn := _along(p, q)
	turn.x *= wide
	turn.z *= p.distance_to(q) + 0.06
	_put(LINE, (p + q) * 0.5, turn, paint)


func _fences() -> void:
	var s := 2.5
	while s + PANEL < length - 1.0:
		var a := spot(Vector2(s, FENCE_AT))
		var b := spot(Vector2(s + PANEL, FENCE_AT))
		if s not in _fittings.get("skip_fence", []):
			_put(FENCE, (a + b) * 0.5, _along(a, b), WHITE)
		s += PANEL + 0.06
	if not _fittings.get("skip_arrow", false):
		_put(ARROW, spot(ARROW_AT), Basis(Vector3.UP, _yaw_at(ARROW_AT.x)), WHITE)
	if not _fittings.get("skip_sign", false):
		_put(TRIANGLE, spot(SIGN_AT), Basis(Vector3.UP, _yaw_at(0.0)), WHITE)


func _yard(pick: int) -> void:
	var bare: bool = _fittings.get("skip_toilet", false)
	if bare != _unfurnished and _yards.size() == 2:
		_sets[YARD].multimesh.mesh = _yards[int(bare)]
		_unfurnished = bare
	var yard: float = _fittings.get("yard", YARD_AT)
	var a := spot(Vector2(yard - HEAPS_LONG * 0.5, -1.2))
	var b := spot(Vector2(yard + HEAPS_LONG * 0.5, -1.2))
	_put(HEAPS, (a + b) * 0.5, _along(a, b), WHITE)
	_solid(spot(Vector2(yard - 4.3, -1.2)), spot(Vector2(yard - 1.9, -1.2)), Vector3(2.0, 1.3, 0.0))
	# The digger faces the trench, so the driver who comes up sees its arm.
	var c := yard + DIGGER_AT
	var rear := spot(Vector2(c + 1.6, DIGGER_ACROSS))
	var front := spot(Vector2(c - 1.6, DIGGER_ACROSS))
	_digger = Transform3D(_along(rear, front), (rear + front) * 0.5)
	_has_digger = _fittings.get("digger", true)
	if not _has_digger:
		return
	_used[YARD] = 4
	_solid(front, rear, Vector3(2.2, 2.4, 0.0))
	_dig((pick % 10) * 0.1)


static func crew_marks(yard := YARD_AT) -> Array[Vector2]:
	var man := Vector2(yard - 1.0, -0.55)
	return [man, man + Vector2(-0.9, 1.25), man + Vector2(0.2, 1.55), man + Vector2(1.35, 1.4),
			man + Vector2(2.5, 1.1), Vector2(yard + 9.4, 0.7)]


func _people(pick: int) -> void:
	var places: Array[Vector2] = _fittings.get("crew", crew_marks())
	crew[0] = spot(places[0])
	for i in CREW:
		_draw_crew[i] = int(places[i].is_finite())
		crew[i] = spot(places[i]) if _draw_crew[i] else Vector3.INF
		if not _draw_crew[i]:
			continue
		var to := crew[0] - crew[i] if i > 0 else spot(places[0] + Vector2(1.0, -0.7)) - crew[0]
		crew_yaw[i] = atan2(-to.x, -to.z)
	# One has turned his back to it all.
	crew_yaw[1 + pick % 4] += 2.4
	_hammer = _used[FLOW]
	_hats = _hammer + 1
	_used[FLOW] += 1 + CREW
	_put_at(FLOW, _hammer, HAMMER, crew[0] + _look(crew_yaw[0]) * 0.42, Basis(Vector3.UP, crew_yaw[0]), RED)
	for i in CREW:
		if _draw_crew[i]:
			_put_at(FLOW, _hats + i, HELMET, crew[i], Basis(Vector3.UP, crew_yaw[i]), HATS[i])
		else:
			_put_at(FLOW, _hats + i, HELMET, crew[0], Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), HATS[i])


## The digger and its arm at `share` of a round.
func _dig(share: float) -> void:
	var at := Vector2(DIG_ROUND[0][1], DIG_ROUND[0][2])
	var full := false
	for i in range(1, DIG_ROUND.size()):
		var to: Array = DIG_ROUND[i]
		if share <= float(to[0]):
			var from: Array = DIG_ROUND[i - 1]
			var u := smoothstep(0.0, 1.0, (share - float(from[0])) / (float(to[0]) - float(from[0])))
			at = Vector2(from[1], from[2]).lerp(Vector2(to[1], to[2]), u)
			full = float(from[3] if u < 0.5 else to[3]) > 0.5
			break
	var way := at - HINGE
	var c := clampf(way.length(), absf(BOOM - STICK) + 0.05, BOOM + STICK - 0.05)
	var up := way.angle() + acos((BOOM * BOOM + c * c - STICK * STICK) / (2.0 * BOOM * c))
	var elbow := HINGE + Vector2.from_angle(up) * BOOM
	var down := (HINGE + way.normalized() * c - elbow).angle()
	_put_at(YARD, 1, DIGGER, _digger.origin, _digger.basis, _paint)
	_put_at(YARD, 2, BOOM_ARM, _digger * Vector3(0.3, HINGE.y, -HINGE.x), _digger.basis * Basis(Vector3.RIGHT, up), _paint)
	# The stick's blue is its bucket's load.
	_put_at(YARD, 3, STICK_ARM, _digger * Vector3(0.3, elbow.y, -elbow.x), _digger.basis * Basis(Vector3.RIGHT, down),
			SAND if full else DARK)


func _on_kerb(s: float) -> Vector2:
	if s <= _cum[0]:
		return _kerb[0] + _way(s) * (s - _cum[0])
	for i in range(1, _cum.size()):
		if s <= _cum[i]:
			return _kerb[i - 1].lerp(_kerb[i], (s - _cum[i - 1]) / maxf(_cum[i] - _cum[i - 1], 0.001))
	return _kerb[_kerb.size() - 1] + _way(s) * (s - _cum[_cum.size() - 1])


func _way(s: float) -> Vector2:
	for i in range(1, _cum.size()):
		if s <= _cum[i] or i == _cum.size() - 1:
			return (_kerb[i] - _kerb[i - 1]).normalized()
	return Vector2.UP


func _yaw_at(s: float) -> float:
	var w := _way(s)
	return atan2(-w.x, -w.y)


static func _look(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


## A piece's turn with its -z from `a` to `b`, up the slope.
static func _along(a: Vector3, b: Vector3) -> Basis:
	var fwd := (b - a).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	return Basis(right, right.cross(fwd), -fwd)


func _put(shape: int, at: Vector3, turn: Basis, paint: Color) -> void:
	var f := shape / 4
	if _used[f] >= CAPS[f]:
		return
	_put_at(f, _used[f], shape, at, turn, paint)
	_used[f] += 1


func _put_at(f: int, i: int, shape: int, at: Vector3, turn: Basis, paint: Color) -> void:
	var buf := _bufs[f]
	var b := i * 16
	for r in 3:
		buf[b + r * 4] = turn.x[r]
		buf[b + r * 4 + 1] = turn.y[r]
		buf[b + r * 4 + 2] = turn.z[r]
		buf[b + r * 4 + 3] = at[r]
	buf[b + 12] = paint.r
	buf[b + 13] = paint.g
	buf[b + 14] = paint.b
	buf[b + 15] = shape % 4


func _send(f: int) -> void:
	var mm := _sets[f].multimesh
	InstanceBuffers.send(mm.get_rid(), _bufs[f])
	mm.visible_instance_count = _used[f]


func _solid(a: Vector3, b: Vector3, size: Vector3) -> void:
	if _solids >= _boxes.size():
		return
	var shape := _boxes[_solids]
	(shape.shape as BoxShape3D).size = Vector3(size.x, size.y, a.distance_to(b) + size.z)
	var turn := _along(a, b)
	shape.global_transform = Transform3D(turn, (a + b) * 0.5 + turn.y * size.y * 0.5)
	_solids += 1


# --- the shapes -----------------------------------------------------------------------------------------------

## A family's four shapes: every one draws all the parts in turn and hides those that are not its own.
static func shapes(family: int, toilet := true) -> Array:
	var parts: Array = [[_barrier, _line, _jackhammer, _helmet], [_board, _fence, _arrow_board, _triangle],
			[_digger_body, _boom, _stick, _heaps.bind(toilet)]][family]
	var out := []
	for own in 4:
		var s := Models.Shape.new()
		for k in 4:
			s.keep_if(k == own, Vector3.ZERO)
			parts[k].call(s)
		out.append(s)
	return out


## The tram works' own family (works_site.gd): a stretch of new track on its slab, the old rails in a stack, the
## prefabricated slabs with the city's Mermaid pressed into the top one, a cable drum.
static func track_shapes() -> Array:
	var parts: Array = [_track, _rails, _slabs, _drum]
	var out := []
	for own in 4:
		var s := Models.Shape.new()
		for k in 4:
			s.keep_if(k == own, Vector3.ZERO)
			parts[k].call(s)
		out.append(s)
	return out


## A convex outline (x, y) swept along z from z0 to z1, with both ends.
static func _sweep(s: Models.Shape, outline: PackedVector2Array, z0: float, z1: float, f: Array, taper := 1.0) -> void:
	var n := outline.size()
	var mid := Vector2.ZERO
	for p in outline:
		mid += p / n
	for i in n:
		var a := outline[i]
		var b := outline[(i + 1) % n]
		if a.y <= 0.001 and b.y <= 0.001:
			continue  # it lies on the ground
		var e := Vector2(b.y - a.y, a.x - b.x)
		if e.dot((a + b) * 0.5 - mid) < 0.0:
			e = -e
		s.quad(Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x * taper, b.y, z1), Vector3(a.x * taper, a.y, z1), f,
				Vector3(e.x, e.y, 0.0))
	for i in range(1, n - 1):
		for z: float in [z0, z1]:
			var k := 1.0 if z == z0 else taper
			s.tri(Vector3(outline[0].x * k, outline[0].y, z), Vector3(outline[i].x * k, outline[i].y, z),
					Vector3(outline[i + 1].x * k, outline[i + 1].y, z), f, Vector3(0, 0, signf(z - (z0 + z1) * 0.5)))


## A water barrier: wide foot, pinched waist, a head; the dark filler hole at its end. Its colour is the paint.
static func _barrier(s: Models.Shape) -> void:
	var skin := Models.fin(Color.WHITE, Models.PAINT)
	var shade := Models.fin(Color(0.86, 0.86, 0.86), Models.PAINT)
	var h := STEP * 0.5 - 0.02
	var layers := [Vector2(0.3, 0.0), Vector2(0.3, 0.16), Vector2(0.17, 0.42), Vector2(0.24, 0.7), Vector2(0.17, 0.95)]
	for k in layers.size() - 1:
		var a: Vector2 = layers[k]
		var b: Vector2 = layers[k + 1]
		for side: float in [-1.0, 1.0]:
			s.quad(Vector3(a.x * side, a.y, -h), Vector3(a.x * side, a.y, h), Vector3(b.x * side, b.y, h), Vector3(b.x * side, b.y, -h),
					shade if k == 1 else skin, Vector3(side, (a.x - b.x), 0.0))
			s.quad(Vector3(-a.x, a.y, h * side), Vector3(a.x, a.y, h * side), Vector3(b.x, b.y, h * side), Vector3(-b.x, b.y, h * side),
					skin, Vector3(0, 0, side))
	s.quad(Vector3(-0.17, 0.95, -h), Vector3(0.17, 0.95, -h), Vector3(0.17, 0.95, h), Vector3(-0.17, 0.95, h), skin, Vector3.UP)
	s.box(Vector3(0.0, 0.985, 0.0), Vector3(0.2, 0.07, 0.5), skin)


static func _line(s: Models.Shape) -> void:
	s.quad(Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 0, 0.5), Vector3(-0.5, 0, 0.5),
			Models.fin(Color.WHITE, Models.PAINT), Vector3.UP)


static func _jackhammer(s: Models.Shape) -> void:
	s.box(Vector3(0, 0.86, 0), Vector3(0.2, 0.46, 0.2), Models.fin(Color.WHITE, Models.PAINT))
	s.box(Vector3(0, 1.12, 0), Vector3(0.62, 0.07, 0.07), Models.fin(DARK))
	s.box(Vector3(0, 0.34, 0), Vector3(0.08, 0.68, 0.08), Models.fin(STEEL))


## Over a figure of pedestrians.gd: the helmet with its peak, and the vest's bright band.
static func _helmet(s: Models.Shape) -> void:
	var hat := Models.fin(Color.WHITE, Models.PAINT)
	s.box(Vector3(0, 1.79, 0), Vector3(0.36, 0.16, 0.38), hat)
	s.box(Vector3(0, 1.73, -0.23), Vector3(0.32, 0.05, 0.12), hat)
	s.box(Vector3(0, 1.08, 0), Vector3(0.5, 0.09, 0.34), Models.fin(Color("#f7fbf2")))


## A striped board, both faces, on its rubber foot (its pole stands in it at the origin).
static func _board(s: Models.Shape) -> void:
	var red := Models.fin(RED)
	s.box(Vector3(0, 0.06, 0), Vector3(0.34, 0.1, 0.66), Models.fin(DARK))
	s.box(Vector3(0, 0.72, 0), Vector3(0.32, 1.12, 0.06), Models.fin(WHITE))
	for face: float in [-1.0, 1.0]:
		for k in 4:
			var y := 0.16 + k * 0.3
			var z := 0.036 * face
			var top := minf(y + 0.29, 1.28)
			s.quad(Vector3(-0.16, y, z), Vector3(-0.16, minf(y + 0.15, 1.28), z), Vector3(0.16, top, z),
					Vector3(0.16, minf(y + 0.14, 1.28), z), red, Vector3(0, 0, face))
	s.box(Vector3(0, 1.36, 0), Vector3(0.18, 0.16, 0.12), Models.fin(Color("#ffb21e"), Models.BLINK))


## A panel of mesh fence along z on two concrete feet: the frame and a few wires read as mesh from a car.
static func _fence(s: Models.Shape) -> void:
	var tube := Models.fin(STEEL)
	var wire := Models.fin(Color("#8f959b"))
	var h := PANEL * 0.5 - 0.03
	for z: float in [-h, h]:
		s.box(Vector3(0, 1.02, z), Vector3(0.05, 2.04, 0.05), tube)
	for y: float in [0.22, 2.02]:
		s.box(Vector3(0, y, 0), Vector3(0.05, 0.05, h * 2.0), tube)
	for side: float in [-1.0, 1.0]:
		for k in 9:
			var z := lerpf(-h, h, (k + 1) / 10.0)
			s.quad(Vector3(0, 0.22, z - 0.012), Vector3(0, 0.22, z + 0.012), Vector3(0, 2.02, z + 0.012), Vector3(0, 2.02, z - 0.012),
					wire, Vector3(side, 0, 0))
		for k in 5:
			var y := lerpf(0.22, 2.02, (k + 1) / 6.0)
			s.quad(Vector3(0, y - 0.012, -h), Vector3(0, y - 0.012, h), Vector3(0, y + 0.012, h), Vector3(0, y + 0.012, -h),
					wire, Vector3(side, 0, 0))
	s.box(Vector3(0, 0.08, h), Vector3(0.62, 0.16, 0.26), Models.fin(CONCRETE))


## A flat many-sided disc at height `y` facing the driver (+z), with its grey back.
static func _disc(s: Models.Shape, y: float, r: float, z: float, sides: int, turn: float, f: Array, back := false) -> void:
	var at := func(k: int) -> Vector3:
		var a := turn + TAU * k / sides
		return Vector3(sin(a) * r, y + cos(a) * r, z)
	for k in range(1, sides - 1):
		s.tri(at.call(0), at.call(k), at.call(k + 1), f, Vector3(0, 0, -1.0 if back else 1.0))


## The arrow board on its trailer: what tells a driver 60 m off that the lane is gone and which way to go round. A
## black panel on two posts, amber lamps in an arrow to the left that blink with the boards' lamps.
static func _arrow_board(s: Models.Shape) -> void:
	var steel := Models.fin(STEEL)
	s.box(Vector3(0, 0.5, -0.1), Vector3(1.5, 0.22, 1.0), Models.fin(Color("#f2a51c")))
	for x: float in [-0.78, 0.78]:
		s.box(Vector3(x, 0.3, -0.1), Vector3(0.16, 0.6, 0.6), Models.fin(DARK))
	for x: float in [-0.5, 0.5]:
		s.box(Vector3(x, 1.1, -0.06), Vector3(0.09, 1.1, 0.09), steel)
	s.box(Vector3(0, 2.25, -0.03), Vector3(2.0, 1.44, 0.1), Models.fin(Color("#c9ccd0")))
	s.quad(Vector3(-0.94, 1.59, 0.03), Vector3(0.94, 1.59, 0.03), Vector3(0.94, 2.91, 0.03), Vector3(-0.94, 2.91, 0.03),
			Models.fin(Color("#17181b")), Vector3(0, 0, 1))
	var lamp := Models.fin(Color("#ffb21e"), Models.BLINK)
	for p: Vector2 in [Vector2(-0.7, 0.0), Vector2(-0.35, 0.0), Vector2(0.0, 0.0), Vector2(0.35, 0.0), Vector2(0.7, 0.0),
			Vector2(-0.46, 0.25), Vector2(-0.22, 0.49), Vector2(-0.46, -0.25), Vector2(-0.22, -0.49)]:
		var at := Vector3(p.x, 2.25 + p.y, 0.045)
		s.quad(at + Vector3(0, -0.17, 0), at + Vector3(0.17, 0, 0), at + Vector3(0, 0.17, 0), at + Vector3(-0.17, 0, 0), lamp, Vector3(0, 0, 1))


## A-14, men at work: a yellow triangle in a red edge, the man with the shovel in five strokes.
static func _triangle(s: Models.Shape) -> void:
	s.box(Vector3(0, 1.1, 0), Vector3(0.07, 2.2, 0.07), Models.fin(STEEL))
	s.box(Vector3(0, 0.08, 0), Vector3(0.7, 0.16, 0.5), Models.fin(CONCRETE))
	_disc(s, 2.2, 0.72, 0.05, 3, 0.0, Models.fin(RED))
	_disc(s, 2.2, 0.5, 0.062, 3, 0.0, Models.fin(Color("#ffd21f")))
	_disc(s, 2.2, 0.72, 0.04, 3, 0.0, Models.fin(Color("#9a9ea3")), true)
	var ink := Models.fin(DARK)
	for q: Array in [[Vector2(-0.12, 2.36), Vector2(0.1, 0.1)], [Vector2(-0.08, 2.2), Vector2(0.11, 0.2)],
			[Vector2(-0.13, 2.04), Vector2(0.06, 0.16)], [Vector2(-0.02, 2.04), Vector2(0.06, 0.16)],
			[Vector2(0.17, 2.0), Vector2(0.18, 0.08)]]:
		var c: Vector2 = q[0]
		var h: Vector2 = q[1] * 0.5
		s.quad(Vector3(c.x - h.x, c.y - h.y, 0.075), Vector3(c.x + h.x, c.y - h.y, 0.075), Vector3(c.x + h.x, c.y + h.y, 0.075),
				Vector3(c.x - h.x, c.y + h.y, 0.075), ink, Vector3(0, 0, 1))
	s.box(Vector3(0, 2.98, 0), Vector3(0.22, 0.2, 0.16), Models.fin(Color("#ffb21e"), Models.BLINK))


## A tracked digger of about 8 t facing -z, its house in the paint; the arm's hinge is at (0.3, HINGE).
static func _digger_body(s: Models.Shape) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var deep := Models.fin(Color(0.78, 0.76, 0.74), Models.PAINT)
	var dark := Models.fin(DARK)
	var glass := Models.fin(Color("#3f5364"))
	# The tracks: long, with their ends off the ground.
	for x: float in [-0.88, 0.88]:
		s.loft(PackedVector2Array([Vector2(-1.2, 0.0), Vector2(-1.62, 0.36), Vector2(-1.38, 0.7), Vector2(1.38, 0.7), Vector2(1.62, 0.36),
				Vector2(1.2, 0.0)]), PackedFloat32Array([0, 0, 0, 0, 0, 0]), [null, null, null, null, null, null], [])
		for side: float in [-1.0, 1.0]:
			var p := [Vector2(-1.2, 0.0), Vector2(-1.62, 0.36), Vector2(-1.38, 0.7), Vector2(1.38, 0.7), Vector2(1.62, 0.36), Vector2(1.2, 0.0)]
			for k in range(1, 5):
				s.tri(Vector3(x + side * 0.24, p[0].y, p[0].x), Vector3(x + side * 0.24, p[k].y, p[k].x),
						Vector3(x + side * 0.24, p[k + 1].y, p[k + 1].x), dark, Vector3(side, 0, 0))
			s.quad(Vector3(x + side * 0.25, 0.26, -1.1), Vector3(x + side * 0.25, 0.26, 1.1), Vector3(x + side * 0.25, 0.46, 1.1),
					Vector3(x + side * 0.25, 0.46, -1.1), Models.fin(Color("#5b5e63")), Vector3(side, 0, 0))
		for k in 5:
			var ring := [Vector2(-1.2, 0.0), Vector2(-1.62, 0.36), Vector2(-1.38, 0.7), Vector2(1.38, 0.7), Vector2(1.62, 0.36), Vector2(1.2, 0.0)]
			var a: Vector2 = ring[k]
			var b: Vector2 = ring[k + 1]
			s.quad(Vector3(x - 0.24, a.y, a.x), Vector3(x + 0.24, a.y, a.x), Vector3(x + 0.24, b.y, b.x), Vector3(x - 0.24, b.y, b.x), dark,
					Vector3(0, (a.y + b.y) * 0.5 - 0.34, a.x + b.x))
	s.box(Vector3(0, 0.76, 0), Vector3(1.2, 0.2, 1.4), dark)
	# The house: the engine behind with its rounded counterweight, the cab on the left.
	_sweep(s, PackedVector2Array([Vector2(-1.1, 0.86), Vector2(1.1, 0.86), Vector2(1.1, 1.62), Vector2(0.98, 1.78), Vector2(-0.98, 1.78),
			Vector2(-1.1, 1.62)]), 0.1, 1.5, paint)
	_sweep(s, PackedVector2Array([Vector2(-1.1, 0.9), Vector2(1.1, 0.9), Vector2(1.1, 1.5), Vector2(-1.1, 1.5)]), 1.5, 1.82, deep, 0.78)
	s.box(Vector3(0.62, 1.12, -0.42), Vector3(0.94, 0.5, 1.04), paint)
	s.box(Vector3(0.7, 1.98, 1.0), Vector3(0.14, 0.4, 0.14), dark)
	s.box(Vector3(-0.62, 1.2, -0.5), Vector3(0.96, 0.7, 1.2), paint)
	_sweep(s, PackedVector2Array([Vector2(-1.08, 1.55), Vector2(-0.16, 1.55), Vector2(-0.2, 2.6), Vector2(-1.04, 2.6)]), -1.06, 0.06, glass)
	s.box(Vector3(-0.62, 2.65, -0.5), Vector3(0.96, 0.1, 1.24), paint)
	for x: float in [-1.06, -0.18]:
		for z: float in [-1.06, 0.06]:
			s.box(Vector3(x, 2.08, z), Vector3(0.08, 1.06, 0.08), dark)
	s.box(Vector3(-0.62, 2.8, 0.0), Vector3(0.2, 0.2, 0.2), Models.fin(Color("#ffb21e"), Models.BLINK))


## The boom from its hinge along -z, thick in the middle, with its ram.
static func _boom(s: Models.Shape) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var spine := [Vector3(0.0, 0.0, 0.17), Vector3(-BOOM * 0.45, 0.34, 0.24), Vector3(-BOOM - 0.1, 0.0, 0.13)]
	for k in 2:
		var a: Vector3 = spine[k]
		var b: Vector3 = spine[k + 1]
		for side: float in [-1.0, 1.0]:
			s.quad(Vector3(0.14 * side, a.y - a.z, a.x), Vector3(0.14 * side, b.y - b.z, b.x), Vector3(0.14 * side, b.y + b.z, b.x),
					Vector3(0.14 * side, a.y + a.z, a.x), paint, Vector3(side, 0, 0))
			s.quad(Vector3(-0.14, a.y + a.z * side, a.x), Vector3(0.14, a.y + a.z * side, a.x), Vector3(0.14, b.y + b.z * side, b.x),
					Vector3(-0.14, b.y + b.z * side, b.x), paint, Vector3(0, side, 0))
	s.box(Vector3(0, 0.57, -BOOM * 0.44), Vector3(0.12, 0.12, BOOM * 0.3), Models.fin(STEEL))


## The stick and the bucket; the paint is what lies in the bucket.
static func _stick(s: Models.Shape) -> void:
	var arm := Models.fin(Color("#4a4c50"))
	s.box(Vector3(0, 0.02, -STICK * 0.42), Vector3(0.22, 0.28, STICK * 0.95), arm)
	var iron := Models.fin(DARK)
	for x: float in [-0.4, 0.4]:
		s.quad(Vector3(x, 0.2, -STICK + 0.1), Vector3(x, 0.25, -STICK - 0.5), Vector3(x, -0.3, -STICK - 0.42), Vector3(x, -0.42, -STICK + 0.1),
				iron, Vector3(signf(x), 0, 0))
	s.quad(Vector3(-0.4, 0.2, -STICK + 0.1), Vector3(0.4, 0.2, -STICK + 0.1), Vector3(0.4, -0.42, -STICK + 0.1), Vector3(-0.4, -0.42, -STICK + 0.1),
			iron, Vector3(0, 0, 1))
	s.quad(Vector3(-0.4, -0.42, -STICK + 0.1), Vector3(0.4, -0.42, -STICK + 0.1), Vector3(0.4, -0.3, -STICK - 0.42),
			Vector3(-0.4, -0.3, -STICK - 0.42), iron, Vector3(0, -1, 0))
	s.quad(Vector3(-0.4, -0.3, -STICK - 0.42), Vector3(0.4, -0.3, -STICK - 0.42), Vector3(0.4, 0.25, -STICK - 0.5),
			Vector3(-0.4, 0.25, -STICK - 0.5), iron, Vector3(0, 0, -1))
	s.box(Vector3(0, 0.12, -STICK - 0.18), Vector3(0.7, 0.32, 0.5), Models.fin(Color.WHITE, Models.PAINT))


## An uneven heap: rings of `sides` corners from the ground to a blunt top.
static func _heap(s: Models.Shape, at: Vector3, r: Vector2, tall: float, sides: int, f: Array, low: Array) -> void:
	var rings := [[1.0, 0.0], [0.66, 0.5], [0.2, 0.96]]
	var p := func(ring: int, k: int) -> Vector3:
		var a := TAU * (k % sides) / sides
		var bump := 1.0 + 0.13 * sin((k % sides) * 2.4 + ring * 1.7)
		return at + Vector3(cos(a) * r.x * rings[ring][0] * bump, tall * rings[ring][1] * (bump if ring == 1 else 1.0), sin(a) * r.y * rings[ring][0] * bump)
	for ring in 2:
		for k in sides:
			var a: Vector3 = p.call(ring, k)
			var b: Vector3 = p.call(ring, k + 1)
			var c: Vector3 = p.call(ring + 1, k + 1)
			var d: Vector3 = p.call(ring + 1, k)
			s.quad(a, b, c, d, low if (k + ring) % 3 == 0 else f, (a + b + c + d) * 0.25 - at + Vector3.UP * 0.2)
	for k in range(1, sides - 1):
		s.tri(p.call(2, 0), p.call(2, k), p.call(2, k + 1), f, Vector3.UP)


## The yard, HEAPS_LONG along -z, x to the pavement (the kerb is 1.2 m from its middle): the sand heap at its
## near end, the trench with broken asphalt round it, orange pipes, and the blue toilet up on the pavement.
static func _heaps(s: Models.Shape, toilet: bool) -> void:
	var near := HEAPS_LONG * 0.5
	_heap(s, Vector3(-0.05, -0.05, near - 1.3), Vector2(1.15, 1.55), 1.55, 8, Models.fin(SAND), Models.fin(SAND.darkened(0.1)))
	# The dirt they carried about: a ragged pale patch over the asphalt.
	var dust := Models.fin(Color("#8f8574"))
	var edge := [Vector2(-0.95, 4.9), Vector2(0.9, 5.4), Vector2(1.12, 1.0), Vector2(1.12, -5.6), Vector2(-0.2, -6.6), Vector2(-1.0, -4.6), Vector2(-0.8, -1.5)]
	for k in range(1, edge.size() - 1):
		s.tri(Vector3(edge[0].x, 0.02, edge[0].y), Vector3(edge[k].x, 0.02, edge[k].y), Vector3(edge[k + 1].x, 0.02, edge[k + 1].y), dust, Vector3.UP)
	var bed := Models.fin(Color("#6d5238"))
	var hole := Models.fin(Color("#2a2019"))
	s.box(Vector3(0.0, 0.0, -1.0), Vector3(1.9, 0.12, 4.6), bed)
	s.quad(Vector3(-0.65, 0.066, 1.0), Vector3(0.65, 0.066, 1.0), Vector3(0.7, 0.066, -3.0), Vector3(-0.6, 0.066, -3.0), hole, Vector3.UP)
	# Lumps of asphalt along the edge, each turned another way.
	for k in 7:
		var side := -1.0 if k % 2 == 0 else 1.0
		var old := s.xform
		s.xform = Transform3D(Basis.from_euler(Vector3(0.3 * sin(k * 2.0), k * 1.3, 0.35 * cos(k * 3.0))),
				Vector3(side * (0.86 + 0.08 * sin(k * 5.0)), 0.13, 0.9 - k * 0.62))
		s.box(Vector3.ZERO, Vector3(0.5, 0.16, 0.36), Models.fin(Color("#4b4c50") if k % 3 else Color("#8d8a82")), true)
		s.xform = old
	# Three pipes on the ground beside the trench's far end.
	var pipe := Models.fin(Color("#e2742b"))
	for k in 3:
		var c := Vector2(-0.98 + k * 0.17, 0.12 if k != 1 else 0.36)
		var ring := PackedVector2Array()
		for q in 6:
			ring.append(c + Vector2.from_angle(TAU * q / 6.0) * 0.14)
		_sweep(s, ring, -4.4, -1.2, pipe)
	# TOJ TOJ on the pavement.
	if not toilet:
		return
	var blue := Models.fin(Color("#2f6fb0"))
	s.box(Vector3(2.15, 1.15, -3.6), Vector3(1.05, 2.2, 1.05), blue)
	s.box(Vector3(2.15, 2.32, -3.6), Vector3(1.12, 0.14, 1.12), Models.fin(WHITE))
	s.box(Vector3(1.61, 1.1, -3.6), Vector3(0.05, 1.8, 0.78), Models.fin(Color("#4b8ccd")))
	s.box(Vector3(1.58, 1.15, -3.3), Vector3(0.06, 0.16, 0.08), Models.fin(RED))


const RUST := Color("#8a4630")
const RUST_DARK := Color("#643223")
## A stretch of track (m).
const TRACK := 6.0


## New track on its concrete bed, not yet filled in: two rusty rails held by ties, as at the crossing in July 2026.
static func _track(s: Models.Shape) -> void:
	s.box(Vector3(0, 0.05, 0), Vector3(2.5, 0.1, TRACK), Models.fin(Color("#a9a69c")))
	for k in 5:
		s.box(Vector3(0, 0.15, (k - 2) * TRACK / 5.0), Vector3(2.1, 0.08, 0.2), Models.fin(RUST_DARK))
	for x: float in [-0.7175, 0.7175]:
		s.box(Vector3(x, 0.24, 0), Vector3(0.14, 0.16, TRACK), Models.fin(RUST))
		s.quad(Vector3(x - 0.05, 0.325, -TRACK * 0.5), Vector3(x + 0.05, 0.325, -TRACK * 0.5), Vector3(x + 0.05, 0.325, TRACK * 0.5),
				Vector3(x - 0.05, 0.325, TRACK * 0.5), Models.fin(Color("#b06a4a")), Vector3.UP)


## The old rails: a stack on two beams, nobody straightened it.
static func _rails(s: Models.Shape) -> void:
	for z: float in [-1.6, 1.6]:
		s.box(Vector3(0, 0.08, z), Vector3(1.5, 0.16, 0.2), Models.fin(Color("#8b6b46")))
	for k in 9:
		var level := 0 if k < 5 else (1 if k < 8 else 2)
		var at := [k - 2, k - 6, 0][level] as int
		var old := s.xform
		s.xform = Transform3D(Basis(Vector3.UP, 0.05 * sin(k * 2.3)), Vector3(at * 0.27, 0.25 + level * 0.17, 0.35 * sin(k * 1.9)))
		s.box(Vector3.ZERO, Vector3(0.15, 0.16, 5.4), Models.fin(RUST if k % 3 else RUST_DARK))
		s.xform = old


## Prefabricated track slabs. The Mermaid is the real joke of the 2026 works: the city's arms cast in a tram track.
static func _slabs(s: Models.Shape) -> void:
	for k in 4:
		s.box(Vector3(0.05 * sin(k * 2.0), 0.14 + k * 0.27, 0.06 * cos(k * 3.0)), Vector3(2.2, 0.2, 3.0),
				Models.fin(Color("#c3bfb3") if k % 2 else Color("#b2aea2")))
		if k < 3:
			for z: float in [-1.0, 1.0]:
				s.box(Vector3(0, 0.275 + k * 0.27, z), Vector3(2.0, 0.07, 0.14), Models.fin(Color("#8b6b46")))
	# From above: the shield, her body and curled tail, the sword, the round shield.
	var y := 1.052
	var ink := Models.fin(Color("#77736a"))
	var flat := func(pts: Array) -> void:
		for k in range(1, pts.size() - 1):
			s.tri(Vector3(pts[0].x, y, pts[0].y), Vector3(pts[k].x, y, pts[k].y), Vector3(pts[k + 1].x, y, pts[k + 1].y), ink, Vector3.UP)
	flat.call([Vector2(-0.14, -0.62), Vector2(0.0, -0.72), Vector2(0.14, -0.62), Vector2(0.1, -0.44), Vector2(-0.1, -0.44)])
	flat.call([Vector2(-0.18, -0.4), Vector2(0.18, -0.4), Vector2(0.14, 0.1), Vector2(-0.12, 0.1)])
	flat.call([Vector2(-0.12, 0.1), Vector2(0.14, 0.1), Vector2(0.34, 0.5), Vector2(0.12, 0.52)])
	flat.call([Vector2(0.12, 0.52), Vector2(0.34, 0.5), Vector2(0.1, 0.86), Vector2(-0.2, 0.82)])
	flat.call([Vector2(-0.2, 0.7), Vector2(0.0, 0.82), Vector2(-0.42, 0.98), Vector2(-0.46, 0.66)])
	flat.call([Vector2(0.18, -0.36), Vector2(0.5, -0.86), Vector2(0.58, -0.8), Vector2(0.26, -0.26)])
	flat.call([Vector2(-0.62, -0.3), Vector2(-0.4, -0.5), Vector2(-0.2, -0.3), Vector2(-0.2, -0.04), Vector2(-0.42, 0.1), Vector2(-0.62, -0.08)])


static func _drum(s: Models.Shape) -> void:
	var wood := Models.fin(Color("#a98254"))
	for x: float in [-0.5, 0.5]:
		for side: float in [-1.0, 1.0]:
			var z := x + side * 0.05
			var ring := func(k: int) -> Vector3: return Vector3(z, 0.8 + cos(TAU * k / 10.0) * 0.8, sin(TAU * k / 10.0) * 0.8)
			for k in range(1, 9):
				s.tri(ring.call(0), ring.call(k), ring.call(k + 1), wood, Vector3(side, 0, 0))
	for k in 10:
		var a := TAU * k / 10.0
		var b := TAU * (k + 1) / 10.0
		var out := Vector3(0, cos((a + b) * 0.5), sin((a + b) * 0.5))
		for x: float in [-0.5, 0.5]:
			s.quad(Vector3(x - 0.05, 0.8 + cos(a) * 0.8, sin(a) * 0.8), Vector3(x + 0.05, 0.8 + cos(a) * 0.8, sin(a) * 0.8),
					Vector3(x + 0.05, 0.8 + cos(b) * 0.8, sin(b) * 0.8), Vector3(x - 0.05, 0.8 + cos(b) * 0.8, sin(b) * 0.8), wood, out)
		s.quad(Vector3(-0.45, 0.8 + cos(a) * 0.55, sin(a) * 0.55), Vector3(0.45, 0.8 + cos(a) * 0.55, sin(a) * 0.55),
				Vector3(0.45, 0.8 + cos(b) * 0.55, sin(b) * 0.55), Vector3(-0.45, 0.8 + cos(b) * 0.55, sin(b) * 0.55),
				Models.fin(Color("#2d4f8f")), out)
