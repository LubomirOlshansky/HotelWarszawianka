extends Node3D
## What a street race's cars knock about on a railed course (F 2026-12-23: "poles can fall"): cones and bins
## that fly off, and road signs on their posts that go over the way they are hit. They stand against the rails, on
## the road, so a car that runs wide takes them. From the course's street level data (`loose`,
## street_level.gd). closed_course_scene.gd builds it, closed_race.gd steps it while the race is on.
##
## Nothing here is solid: a hit costs no speed, so it can't throw a race on a small screen. No rigid bodies.
## Cones and bins are two piles of loose_boxes.gd; a mast is a hinge at its foot. Everything knocked over
## stands again once no car is near (REPAIR): each lap finds the street whole.
## Three MultiMeshes in the models' material. `step` looks only at things near a car.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")
const StreetLevel := preload("res://scripts/street_level.gd")

const DARK := Color("#17181c")
const CONE := Vector3(0.6, 0.75, 0.6)
const BIN := Vector3(0.62, 1.05, 0.62)
const BOLLARD := Vector3(0.24, 1.05, 0.24)
const SCOOTER := Vector3(0.5, 1.2, 1.15)
const BIN_PAINT := [Color("#2d6fb3"), Color("#e8b52a"), Color("#2f8a4a"), Color("#6b4a2f")]
## A mast: its height, how far its foot stands off the rail (m), and how near a car's middle must pass.
const MAST_H := 3.4
const OFF_RAIL := 0.42
const CAR_REACH := 1.35
const PLAYER_HALF := Vector2(0.95, 2.1)
## A mast's fall: how fast it starts (radians/s for each m/s of the car), its pull, what a bounce keeps, where
## it lies (radians), and how far its foot is dragged (s of the car's speed).
const TOPPLE := 0.32
const TOPPLE_MOST := 6.5
const PULL := 4.4
const MAST_BOUNCE := 0.28
const LYING := 1.52
const DRAG := 0.09
const DRAG_MOST := 1.8
## What lies stands up again when every car is this far off (m).
const REPAIR := 70.0
const REPAIR_EVERY := 0.5
## The signs that stand along Warsaw's kerbs: no stopping, parking, a zebra crossing.
const SIGNS := ["stop", "park", "zebra"]


class Mast:
	var foot := Vector3.ZERO
	var yaw := 0.0
	var home := Vector3.ZERO
	var axis := Vector3.RIGHT
	var angle := 0.0
	var spin := 0.0
	var slide := Vector3.ZERO
	var down := false


## Something was hit by the player: where, how fast (m/s), whether it was a mast.
signal knocked(at: Vector3, speed: float, tall: bool)

var cones: LooseBoxes
var bins: LooseBoxes
var masts: Array[Mast] = []
## Things knocked over since the race began (the checks, the log).
var hits := 0
var _spots: Dictionary = {}
var _mast_draw: Array[MultiMeshInstance3D] = []
var _repair_t := 0.0


func build(rows: Array, course: RefCounted, ground: Callable) -> void:
	var spots := {"cone": [], "bin": [], "bollard": [], "scooter": [], "post": []}
	for row: Array in rows:
		var r := StreetLevel.rail_at(course, float(row[1]), float(row[2]))
		var out: Vector2 = r[1]
		var at: Vector2 = r[0] + out * (float(row[3]) if row.size() > 3 else -OFF_RAIL)
		(spots[str(row[0])] as Array).append([Vector3(at.x, float(ground.call(at.x, at.y)), at.y), atan2(out.x, out.y)])
	cones = _pile(spots["cone"], CONE, _unit(Props.cone(), CONE), [Color.WHITE] as Array[Color], ground)
	bins = _pile(spots["bin"], BIN, _bin_mesh(), BIN_PAINT, ground)
	_pile(spots["bollard"], BOLLARD, _bollard_mesh(), [Color.WHITE] as Array[Color], ground)
	_pile(spots["scooter"], SCOOTER, _scooter_mesh(), [Color.WHITE] as Array[Color], ground)
	for s: Array in spots["post"]:
		var m := Mast.new()
		m.home = s[0]
		m.foot = m.home
		m.yaw = s[1]
		masts.append(m)
	for f in SIGNS.size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mast_mesh(SIGNS[f])
		mm.instance_count = ceili(float(masts.size() - f) / SIGNS.size())
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Masts%d" % f
		mmi.multimesh = mm
		mmi.material_override = Models.material()
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mmi)
		_mast_draw.append(mmi)
	restore()


## Everything back on its feet (a new race).
func restore() -> void:
	hits = 0
	for i in masts.size():
		_raise(i)
	for pile: LooseBoxes in _spots:
		var at: Array = _spots[pile]
		for i in at.size():
			pile.stand(i, at[i][0], at[i][1])
	_far_repair(PackedVector3Array())


## One physics frame: the player's car (its `vel`), and the other cars as [middle, speed on the ground].
func step(dt: float, car: Node3D, others: Array) -> void:
	for pile: LooseBoxes in _spots:
		pile.step(dt, car, PLAYER_HALF)
		for o: Array in others:
			pile.hit_by(o[0], o[1], CAR_REACH)
	for i in masts.size():
		var m := masts[i]
		if m.down:
			_fall(i, dt)
			continue
		if car != null and _touches(m.foot, car.global_position, Vector2(car.vel.x, car.vel.z)):
			_hit(m, Vector2(car.vel.x, car.vel.z))
			knocked.emit(m.foot, Vector2(car.vel.x, car.vel.z).length(), true)
		for o: Array in others:
			if not m.down and _touches(m.foot, o[0], o[1]):
				_hit(m, o[1])
	_repair_t -= dt
	if _repair_t <= 0.0:
		_repair_t = REPAIR_EVERY
		var cars := PackedVector3Array()
		if car != null:
			cars.append(car.global_position)
		for o: Array in others:
			cars.append(o[0])
		_far_repair(cars)


## A car going `v` with its middle at `at` is on `foot`: near in the car's own frame.
static func _touches(foot: Vector3, at: Vector3, v: Vector2) -> bool:
	if absf(foot.y - at.y) > 1.6 or v.length_squared() < 4.0:
		return false
	var rel := Vector2(foot.x - at.x, foot.z - at.z)
	var ahead := v.normalized()
	return absf(rel.dot(ahead)) < PLAYER_HALF.y + 0.1 and absf(rel.dot(ahead.orthogonal())) < PLAYER_HALF.x + 0.1


func _hit(m: Mast, v: Vector2) -> void:
	hits += 1
	m.down = true
	m.axis = Vector3(v.y, 0.0, -v.x).normalized()
	m.spin = minf(v.length() * TOPPLE, TOPPLE_MOST)
	m.slide = Vector3(v.x, 0.0, v.y).limit_length(DRAG_MOST / DRAG) * DRAG * 4.0


func _fall(i: int, dt: float) -> void:
	var m := masts[i]
	if m.angle >= LYING and m.spin == 0.0 and m.slide == Vector3.ZERO:
		return
	m.spin += PULL * sin(maxf(m.angle, 0.12)) * dt
	m.angle += m.spin * dt
	if m.angle >= LYING:
		m.angle = LYING
		m.spin = -m.spin * MAST_BOUNCE if m.spin > 0.8 else 0.0
	m.foot += m.slide * dt
	m.slide = m.slide.move_toward(Vector3.ZERO, maxf(m.slide.length() * 4.0, 0.5) * dt)
	_place(i)


func _raise(i: int) -> void:
	var m := masts[i]
	m.down = false
	m.angle = 0.0
	m.spin = 0.0
	m.slide = Vector3.ZERO
	m.foot = m.home
	_place(i)


func _place(i: int) -> void:
	var m := masts[i]
	var basis := Basis(m.axis, m.angle) * Basis(Vector3.UP, m.yaw)
	_mast_draw[i % SIGNS.size()].multimesh.set_instance_transform(i / SIGNS.size(), Transform3D(basis, m.foot))


## What is not in its place stands again where no car is near.
func _far_repair(cars: PackedVector3Array) -> void:
	for i in masts.size():
		if masts[i].down and _far(masts[i].home, cars):
			_raise(i)
	for pile: LooseBoxes in _spots:
		var at: Array = _spots[pile]
		for i in at.size():
			var b := pile.boxes[i]
			var home: Vector3 = at[i][0]
			if b.state == LooseBoxes.State.RESTING and Vector2(b.at.x - home.x, b.at.z - home.z).length_squared() > 0.01 and _far(home, cars) and _far(b.at, cars):
				pile.stand(i, home, at[i][1])


static func _far(p: Vector3, cars: PackedVector3Array) -> bool:
	for c in cars:
		if p.distance_squared_to(c) < REPAIR * REPAIR:
			return false
	return true


func _pile(at: Array, size: Vector3, mesh: Mesh, paints: Array, ground: Callable) -> LooseBoxes:
	var pile := LooseBoxes.new()
	pile.most = maxi(1, at.size())
	pile.thing_mesh = mesh
	pile.ground_at = ground
	pile.knocked.connect(func(where: Vector3, _gain: float, by_car: bool) -> void:
		if by_car:
			hits += 1
			knocked.emit(where, 0.0, false))
	add_child(pile)
	var sizes: Array[Vector3] = []
	var colours: Array[Color] = []
	for i in at.size():
		sizes.append(size)
		colours.append(paints[i % paints.size()])
	if not sizes.is_empty():
		pile.pile(sizes, colours, Vector2.RIGHT, 7)
		_spots[pile] = at
	return pile


## `mesh`, standing on its foot and `size` big, as loose_boxes.gd wants it: 1 m a side round its middle.
static func _unit(mesh: ArrayMesh, size: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(mesh, 0, Transform3D(Basis.from_scale(Vector3.ONE / size), Vector3(0, -0.5, 0)))
	return st.commit()


## A wheeled bin in the instance's paint.
static func _bin_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.box(st, Vector3(0, -0.05, 0), Vector3(0.84, 0.84, 0.84), Color.WHITE, Models.PAINT)
	Models.box(st, Vector3(0, 0.42, 0), Vector3(1.0, 0.14, 1.0), Color("#26272b"))
	for x: float in [-0.36, 0.36]:
		Models.box(st, Vector3(x, -0.42, 0.42), Vector3(0.14, 0.16, 0.2), Color("#17181b"))
	return st.commit()


## Warsaw's black pavement post with its round head.
static func _bollard_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in [[-0.41, 0.18, 1.0], [-0.05, 0.6, 0.6], [0.3, 0.1, 0.95], [0.42, 0.16, 0.8]]:
		Models.box(st, Vector3(0, part[0], 0), Vector3(part[2], part[1], part[2]), StreetLevel.IRON)
	return st.commit()


## A green hire scooter on its stand, its way along z.
static func _scooter_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var green := Color("#2fc26b")
	Models.box(st, Vector3(0, -0.36, 0.02), Vector3(0.36, 0.07, 0.66), DARK)
	Models.box(st, Vector3(0, -0.02, -0.36), Vector3(0.16, 0.86, 0.07), green)
	Models.box(st, Vector3(0, 0.43, -0.33), Vector3(1.0, 0.05, 0.05), DARK)
	for z: float in [-0.4, 0.4]:
		Models.box(st, Vector3(0, -0.4, z), Vector3(0.14, 0.2, 0.2), DARK)
	Models.box(st, Vector3(0, -0.28, 0.36), Vector3(0.24, 0.05, 0.24), green)
	return st.commit()


## A road sign on its grey post, the same on both faces; its foot at the origin, across the road's way (x along it).
static func _mast_mesh(sign: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.box(st, Vector3(0, MAST_H * 0.5, 0), Vector3(0.09, MAST_H, 0.09), Color("#8b9099"))
	var y := MAST_H - 0.4
	var blue := Color("#1f56b5")
	var red := Color("#cf2b2b")
	var white := Color("#f6f5f0")
	match sign:
		"stop":  # no stopping: red ring and cross on blue
			for t: float in [0.0, PI * 0.25]:
				Props.obox(st, Vector3(0, y, 0), Basis(Vector3.RIGHT, t), Vector3(0.05, 0.66, 0.66), red)
				Props.obox(st, Vector3(0, y, 0), Basis(Vector3.RIGHT, t), Vector3(0.07, 0.5, 0.5), blue)
			for t: float in [PI * 0.25, -PI * 0.25]:
				Props.obox(st, Vector3(0, y, 0), Basis(Vector3.RIGHT, t), Vector3(0.09, 0.09, 0.6), red)
		"park":
			Props.box(st, Vector3(0, y, 0), Vector3(0.05, 0.7, 0.7), blue)
			for face: float in [-1.0, 1.0]:
				var right := Vector3(0, 0, -face)
				StreetLevel.PixelFont.add_quads(st, "P", Vector3(face * 0.035, y + 0.32, 0) - right * StreetLevel.PixelFont.width("P") * 0.03, right, Vector3.DOWN, 0.06, white, StreetLevel.Models.FIXED)
		"zebra":
			Props.box(st, Vector3(0, y, 0), Vector3(0.05, 0.7, 0.7), blue)
			for k in 4:
				Props.box(st, Vector3(0, y - 0.2 + k * 0.12, 0), Vector3(0.07, 0.12, 0.5 - k * 0.12), white)
			Props.box(st, Vector3(0, y - 0.04, 0), Vector3(0.09, 0.24, 0.1), DARK)
	return st.commit()
