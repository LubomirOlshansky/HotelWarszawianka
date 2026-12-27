extends Node3D
## What a closed street-race course looks like (plan of 2026-12-22, the Underground 2 look): event
## barriers in red and white with a neon chevron strip across every side street, three tall arrow
## boards on the outside of each corner, a checkered start/finish line under a gantry, and two light
## posts at every corner gate. The data is closed_course.gd's (`barriers`, `frames()`); this script
## only draws it and stands its colliders.
##
## Cost: everything that stays is one mesh in the caller's material (models.gd, actor.gdshader); the
## next gate's lights are one more, a MultiMesh of one, because only an instance's custom data makes
## the shader's lens glow by day as well as by night (see `_highlight`). No lights, no per-frame code.
##
## A course with rails (closed_course.gd `rail_left`, `rail_right`) is a corridor instead: concrete blocks with sponsors'
## cloths along both sides of the road, red and white ones where a car must brake or turn (course_rail.gd), road-work
## chevrons on the outside of the bends; no line across the side streets, no boards. They are drawn in lengths of RAIL_RUN m, so that a length out of sight costs
## nothing.
##
## A course with street level data (street_level.gd) also gets its real houses and what stands on
## the pavement (one mesh for each row of houses and each lot of STREET_RUN m, so what is out of sight costs
## nothing) and things to knock over (race_things.gd, `things`). No people.
##
## Built hidden and without collision: `show_course(true)` puts the course on the street.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const StreetLevel := preload("res://scripts/street_level.gd")
const RaceThings := preload("res://scripts/race_things.gd")
const Barrier := preload("res://scripts/course_rail.gd")
const Cars := preload("res://scripts/show_cars.gd")
const Lang := preload("res://scripts/lang.gd")
const Tiers := preload("res://scripts/tiers.gd")
const FineParts := preload("res://scripts/fine_parts.gd")

## The solid class of its colliders (data/object_palette.json: a guard rail on the ground, hard).
const SOLID := &"guard_ground"
## The road's paint lies this far over the ground (m): over map_builder.gd's Y_MARK by enough for the road's drawn
## surface, which stands up to about 0.2 m over `ground_height` (at 0.09 the start line was never seen, 2026-12-24).
const PAINT_Y := 0.24
## Paint in the ground's material: its depth bias, over the road's own markings, and the layer of worn paint.
const PAINT_UV := Vector2(0.6, 7.0)
## The map's ground is taken only this near the course's own height (m): else it is a deck overhead.
const Y_TRUST := 3.0

## A barrier block's length (m, about), and the chevrons' pitch on the strip over them.
const BLOCK := 1.5
const CHEVRON_STEP := 1.0
## A barrier line ends at least this far off the loop's lanes (m).
const LINE_OFF := 0.3
## Chevron boards: how many, their centres apart, their size, and how clear of the loop they stand.
const BOARDS := 3
const BOARD_APART := 2.4
const BOARD_W := 1.8
const BOARD_H := 2.5
const BOARD_FOOT := 0.7
const BOARD_OFF := 2.0
## The gantry's clearance over the road (m).
const CLEARANCE := 5.6
## The start banner's over a course with a camera of its own behind the car: that one passes under it too.
const CLEARANCE_LENS := 8.2
## Posts stand this far past the street's outer lanes and at least POST_OFF off the loop.
const POST_OUT := 0.8
const POST_OFF := 0.5
const GATE_H := 3.4

## A rail: its height, how thick, a block's length, how high its solid stands (over any car's bonnet) and
## the metres of it in one mesh.
const RAIL_H := Barrier.HEIGHT
const RAIL_T := 0.42
const RAIL_BLOCK := 2.0
const RAIL_SOLID := 2.2
const RAIL_RUN := 80.0
## A rail turning more than this (radians) within RAIL_LOOK m to each side, away from the road, is the outside of
## a bend: chevrons over it.
const RAIL_BEND := 0.4
const RAIL_LOOK := 9.0
## How far back the block row at the end of a stretch without a rail reaches along the wall (m).
const OPEN_SLANT := 7.0
## A bend of more than SHARP (radians) within BEND_OVER m gets warning boards this far before it (m).
const SHARP := 0.9
const BEND_OVER := 24.0
const WARN_AT: Array[float] = [75.0, 50.0, 25.0]
## The barrier is red and white from this far before a sharp bend's beginning to this far past it, and this near the line (m).
const BEND_LOUD := Vector2(52.0, 14.0)
## With rails the posts stand past them.
const RAIL_POST_OUT := 2.4
## How deep the beam over the start line is for a camera behind the car (m).
const BEAM := 0.6

## The board at a race's start in the street (m), turned so far to the road (radians).
const START_BOARD := Vector2(4.2, 2.3)
const START_TURN := 0.15
const START_FOOT := 1.9

## The street level's stands go in lots of this many metres of the lap.
const STREET_RUN := 125.0
## The stands (street_parts.gd) whose leaves hang over the lane.
const OVER_ROAD: Array[String] = ["archtree", "oldplane"]

const RED := Color("#d8262b")
const WHITE := Color("#f6f3ec")
const BLACK := Color("#141418")
const NAVY := Color("#171a2c")
const STEEL := Color("#8b9099")
const FOOT := Color("#2f3034")
## The neon: lime arrows, magenta trim, the next gate's green.
const LIME := Color("#d4ff1f")
const PINK := Color("#ff2fa0")
const GO := Color("#19ff6a")
const AMBER := Color("#ffb21e")
## Rubber on the road, a cover's iron and mended asphalt.
const ASPHALT := Color("#4b4c52")
const WEAR := Color("#323338")
const COVER := Color("#5b5a59")
const COVER_LID := Color("#3f3f42")
const PATCH := Color("#53545a")
## The rubber before a sharp bend: pairs of tracks from so far before it to so far (m), how far to its outside, and the drift on the way.
const RUBBER: Array[Array] = [[37.0, 13.0, 0.5, 0.7], [21.0, 3.0, -0.6, 0.4]]
const RUBBER_STEP := 1.5
## How far a fresh mark lies over the asphalt it is painted on (m).
const MARK_UP := 0.012
## Where a crossing's stripes begin and end on its patch (shares of its length).
const ZEBRA := Vector2(0.3, 0.95)
const COVER_STEP := 37.0
const LENS_OFF := Color("#27513a")
## A tree this near the course (m off its carriageway) is taken off it for the race; a street's data may say more (`tree_reach`).
const TREE_REACH := 13.0
const TREE_POLL := 0.5
## A lamp, a signal, a sign, a bin: at most so wide and at least so high (m), and a glow at most so wide.
const POST_M := Vector2(2.6, 0.45)
const GLOW_M := 5.0
## A moved post stands so far behind the barrier's line, and a glow this near a moved post is its own (m).
const POST_BEHIND := 0.45
const GLOW_REACH := 2.6

var _course: RefCounted
var _map: Node3D
## The town's trees taken off the street for the race: by MultiMesh, instance → its own transform.
var _felled: Dictionary[MultiMesh, Dictionary] = {}
## The sectors already gone over, the box of the map to look in, and the wait to the next look.
var _cleared: Dictionary[int, bool] = {}
var _tree_line := Rect2()
var _tree_reach := TREE_REACH
var _poll := 0.0
var _body: StaticBody3D
var _walls: StaticBody3D
var _static: MeshInstance3D
var _high: MultiMeshInstance3D
## The set's thin parts, in squares (fine_parts.gd).
var _fine: Array[MeshInstance3D] = []
## While the set is built: its pieces, each with the tool its mesh is still to be made from.
var _unmade: Dictionary[MeshInstance3D, SurfaceTool] = {}
var _building := false
## The camera the set is drawn for, and the graphics level its reaches were taken from.
var _above := false
var _tier := -1
## The street level's runs, each drawn as far as `lens_street` says from behind the car.
var _runs: Array[MeshInstance3D] = []
## The crowns that reach over the road, apart from the runs: from above they would hide the car.
var _crowns: Array[MeshInstance3D] = []
## The street level, null and empty where the course has none.
var things: RaceThings
## The brands on the barrier's cloths: [name, ground, letters] (street_level data `cloths`).
var sponsors: Array = []
## Set before `build`: whether the street level is drawn.
var dressed := true
## The metres of the lap whose street level is finished (from, to).
var finished := Vector2.ZERO
## Where a rail gives way to the houses (street_level data `open`): [side, from, to, metres to the wall at each end].
var open: Array = []
## The next gate's lights, one mesh for each of `course.frames()`.
var _gate_meshes: Array[ArrayMesh] = []


## Builds the course once: its meshes under this node, its colliders on one body under `solids`.
## `map` gives the ground's height (`ground_height`, where it has one), `material` is the models'.
func build(course: RefCounted, map: Node3D, material: Material, solids: Node3D, ground: Material = null) -> void:
	if _static != null:
		return
	_course = course
	_map = map
	_body = StaticBody3D.new()
	_body.name = "ClosedCourseSolids"
	_body.set_meta(&"solid", SOLID)
	solids.add_child(_body)
	_walls = StaticBody3D.new()
	_walls.name = "ClosedCourseWalls"
	_walls.set_meta(&"solid", &"building")
	solids.add_child(_walls)
	_begin_set()
	var st := _begin()
	var railed: bool = not course.rail_left.is_empty()
	var street := StreetLevel.read(course.id)
	open = street.get("open", [])
	sponsors = street.get("cloths", [])
	if railed:
		_rail(course.rail_left, -1.0, material)
		_rail(course.rail_right, 1.0, material)
		_warnings(st)
		_open_ends(st)
	else:
		for b: Dictionary in course.barriers:
			_barrier_line(st, b)
	var frames: Array[Dictionary] = course.frames()
	for i in frames.size():
		var lit := _begin()
		if i == 0:
			var paint := _begin()
			_start_line(st, lit, paint if ground != null else st, frames[0])
			if ground != null:
				if railed and dressed:
					_road_wear(paint)
					_road_marks(paint, StreetLevel.read(course.id).get("road", []))
				_piece(self, paint, ground, "StartPaint").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # it would lie in its own
		else:
			if not railed:
				_boards(st, frames[i])
			_gate(st, lit, frames[i])
		_gate_meshes.append(lit.commit())
	_static = MeshInstance3D.new()
	_static.name = "ClosedCourse"
	_static.mesh = st.commit()
	_static.material_override = material
	add_child(_static)
	_high = _highlight(material)
	add_child(_high)
	var data := StreetLevel.read(course.id)
	_tree_reach = float(data.get("tree_reach", TREE_REACH))
	if data.has("finished"):
		finished = Vector2(data["finished"][0], data["finished"][1])
	if dressed:
		_street_level(data, material)
	_finish_set(material)
	if things != null:
		things.build(data["loose"], _course, _ground_of())
	seen_from(false)
	show_course(false)


## The course on the street or off it: what is seen and what a car hits together.
func show_course(on: bool) -> void:
	visible = on
	if _body == null:
		return
	for cs: Node in _body.get_children() + _walls.get_children():
		(cs as CollisionShape3D).disabled = not on
	var railed: bool = dressed and not _course.rail_left.is_empty() and not StreetLevel.read(_course.id).is_empty()
	_clear_line(_course.rail_left if on and railed else PackedVector2Array())
	set_process(_tree_line.has_area())


## The trees by `line` go (`_by_course`), or with none all of them come back.
func _clear_line(line: PackedVector2Array) -> void:
	_tree_line = Rect2()
	if line.is_empty():
		_plant_trees()
	else:
		_tree_line = Rect2(line[0], Vector2.ZERO)
		for p in line:
			_tree_line = _tree_line.expand(p)
		_tree_line = _tree_line.grow(_tree_reach + 15.0)
	_poll = 0.0


## A tree at `p` stands in the picture from behind the car.
func _by_course(p: Vector2) -> bool:
	return _course.from_loop(p) < _tree_reach


func _process(dt: float) -> void:
	if _tier != Tiers.level:
		seen_from(_above)  # Auto took a step, or the player picked another level
	_poll_trees(dt)


## A sector of the city can come in during the race (the start from the DEV page jumps across town).
func _poll_trees(dt: float) -> void:
	_poll -= dt
	if _poll > 0.0 or _map == null or not "cut_materials" in _map:
		return
	_poll = TREE_POLL
	_cut_batches(_map)  # the whole city in one piece (--monolithic)
	for holder: Node in _map.get_children():
		if not _cut_batches(holder) and holder is Node3D:
			for root: Node in holder.get_children():
				if root is Node3D and (root as Node3D).visible:
					_cut_batches(root)


## The town's own trees by a course with a street level go while the race is on, and come back after it: their
## crowns are made for the view from above, and from behind the car they hang over the road and hide the shops.
## The trees a driver should see are the data's own (stands `tree` and `plane`). `root`: a sector; whether it was done.
func _cut_batches(root: Node) -> bool:
	if root.get_instance_id() in _cleared:
		return true
	var leaves: Shader = _map.leaf_material.shader
	var found := false
	var small: Array[MultiMeshInstance3D] = []
	for node: Node in root.get_children():
		var batch := node as MultiMeshInstance3D
		if batch == null:
			continue
		found = true
		var m := batch.material_override as ShaderMaterial
		if m == null or m.shader != leaves or not m in _map.cut_materials or (m in _map.fade_materials and m != _map.leaf_material):
			small.append(batch)  # not crowns and trunks
			continue
		var mm := batch.multimesh
		if mm in _felled:
			continue  # a sector that came in again with the same MultiMesh: its trees are down already
		if not _tree_line.intersects(Rect2(mm.custom_aabb.position.x, mm.custom_aabb.position.z, mm.custom_aabb.size.x, mm.custom_aabb.size.z)):
			continue
		var down: Dictionary[int, Transform3D] = {}
		for i in mm.instance_count:
			var at := _tree_at(mm, i)
			var p := Vector2(at.origin.x, at.origin.z)
			if _tree_line.has_point(p) and _by_course(p):
				down[i] = at
				_put_tree(mm, i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), at.origin))
		_felled[mm] = down
	_move_posts(small)
	if found:
		_cleared[root.get_instance_id()] = true
	return found


## The town's lamps, signals, signs and bins that stand between the barriers go behind them for the race, each with its glow: nothing
## of the town's is solid there, so from behind the car it would drive straight through a lamp post. `batches`: a sector's.
func _move_posts(batches: Array[MultiMeshInstance3D]) -> void:
	if _course.rail_left.is_empty():
		return
	var moved: Array[Array] = []
	for glow: bool in [false, true]:
		for batch in batches:
			var mm := batch.multimesh
			if mm == null or mm.mesh == null or mm in _felled:
				continue
			var size := mm.mesh.get_aabb().size
			if glow != (size.z < 0.01) or size.x > (GLOW_M if glow else POST_M.x) or size.z > POST_M.x or (not glow and size.y < POST_M.y):
				continue
			if not _tree_line.intersects(Rect2(mm.custom_aabb.position.x, mm.custom_aabb.position.z, mm.custom_aabb.size.x, mm.custom_aabb.size.z)):
				continue
			var off: Dictionary[int, Transform3D] = {}
			for i in mm.instance_count:
				var at := _tree_at(mm, i)
				var p := Vector2(at.origin.x, at.origin.z)
				if not _tree_line.has_point(p) or not _by_course(p) or (not glow and at.basis.get_scale().distance_to(Vector3.ONE) > 0.3):
					continue  # a piece stretched to its place is a wall's or a fence's
				var by := Vector2.ZERO
				if glow:
					for m: Array in moved:
						if p.distance_to(m[0]) < GLOW_REACH:
							by = m[1]
							break
				else:
					by = _off_course(p)
					if by != Vector2.ZERO:
						moved.append([p, by])
				if by == Vector2.ZERO:
					continue
				off[i] = at
				_put_tree(mm, i, Transform3D(at.basis, at.origin + Vector3(by.x, 0.0, by.y)))
			if not off.is_empty():
				_felled[mm] = off


## How far a thing at `p` has to move to stand behind the nearer barrier; nothing for one that stands there already.
func _off_course(p: Vector2) -> Vector2:
	var m: float = _course.along(p)
	var least := INF
	var by := Vector2.ZERO
	for side: float in [-1.0, 1.0]:
		var r := StreetLevel.rail_at(_course, m, side)
		var inside := ((r[0] as Vector2) - p).dot(r[1]) + POST_BEHIND
		if inside <= 0.0:
			return Vector2.ZERO
		if inside < least:
			least = inside
			by = (r[1] as Vector2) * inside
	return by


func _plant_trees() -> void:
	for mm: MultiMesh in _felled:
		for i: int in _felled[mm]:
			_put_tree(mm, i, _felled[mm][i])
	_felled.clear()
	_cleared.clear()


## A tree's place in its batch, read and written here alone: `check_closed_race` answers for them, since without a
## renderer a MultiMesh keeps no transforms.
func _tree_at(mm: MultiMesh, i: int) -> Transform3D:
	return mm.get_instance_transform(i)


func _put_tree(mm: MultiMesh, i: int, at: Transform3D) -> void:
	mm.set_instance_transform(i, at)


## The street level of `data`: static meshes, the things to knock over.
func _street_level(data: Dictionary, material: Material) -> void:
	if data.is_empty():
		return
	var ground := _ground_of()
	var rows: Dictionary[int, SurfaceTool] = {}
	var crowns: Dictionary[int, SurfaceTool] = {}
	for row: Dictionary in data["houses"]:
		StreetLevel.add_house(_lot(rows, _course.along(_at(row["from"]))), row, ground)
		_solid(StreetLevel.wall_block(_at(row["from"]), _at(row["to"]), StreetLevel.THICK, -1.0, float(row["h"]), ground))
		for out: Vector3 in StreetLevel.juts(row):
			_solid(StreetLevel.wall_block(_at(row["from"]), _at(row["to"]), out.x, out.y, out.z, ground))
	for row: Dictionary in data.get("overhangs", []):
		var line: Array = row["line"]
		for i in line.size() - 1:
			_solid(StreetLevel.wall_block(_at(line[i]), _at(line[i + 1]), float(row["out"]), float(row["low"]), float(row["high"]), ground))
	for row: Array in data["stands"]:
		StreetLevel.add_stand(_lot(crowns if row[0] in OVER_ROAD else rows, row[1]), row, _course, ground)
	for row: Array in data.get("parked", []):
		Cars.put(_lot(rows, row[1]), str(row[0]), str(row[5]), StreetLevel.parked_at(row, _course, ground))
	for k: int in rows:
		_runs.append(_piece(self, rows[k], material, "Street"))
	for k: int in crowns:
		_crowns.append(_piece(self, crowns[k], material, "Crowns"))
	things = RaceThings.new()
	things.name = "RaceThings"
	add_child(things)


## The road's height at a place on the map (x, z), for what stands along the course.
func _ground_of() -> Callable:
	return func(x: float, z: float) -> float: return _height(Vector2(x, z), _course.pose(_course.spot(_course.along(Vector2(x, z)))).origin.y)


## A set is built: its pieces are kept till `_finish_set`, so that they can share their corners all at once.
func _begin_set() -> void:
	_building = true
	FineParts.begin()


## The thin parts as pieces of their own, and every piece's mesh made. A thin part's shadow is thinner than the shadow map can
## draw, so none of them casts one.
func _finish_set(material: Material) -> void:
	for st in FineParts.end():
		var n := _piece(self, st, material, "Fine")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fine.append(n)
	_building = false
	var tools: Array[SurfaceTool] = []
	tools.assign(_unmade.values())
	FineParts.share_corners(tools)
	for n: MeshInstance3D in _unmade:
		n.mesh = _unmade[n].commit()
	_unmade.clear()


## How far (m) the graphics level in use draws a part of the set, from behind the car (tiers.gd `lens_...`).
static func reach(key: String) -> float:
	return float(Tiers.value(Tiers.level, key))


## The set is drawn as far as the camera in use needs and the graphics level gives: the city's own stands farther above than
## any of these, and what is not drawn is still solid.
func seen_from(above: bool) -> void:
	_above = above
	_tier = Tiers.level
	for n in _fine:
		n.visibility_range_end = 0.0 if above else reach("lens_fine") + n.mesh.get_aabb().size.length() * 0.5
	for n in _crowns:
		n.visible = not above
	for n: MeshInstance3D in _runs + _crowns:
		n.visibility_range_end = 0.0 if above else reach("lens_street") + n.mesh.get_aabb().size.length() * 0.5


## A wall of a house, for the cars and for the lens (eye_view.gd WALLS): the drawn fronts stand off the city's own
## walls, and the city has no collider under an upper floor that hangs over the street.
func _solid(block: Array) -> void:
	_collider(block[0], block[1], _walls)


static func _at(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


func _lot(lots: Dictionary[int, SurfaceTool], m: float) -> SurfaceTool:
	var k := int(m / STREET_RUN)
	if not lots.has(k):
		lots[k] = FineParts.split(_begin())
	return lots[k]


func _piece(under: Node3D, st: SurfaceTool, material: Material, what: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = what
	if _building:
		_unmade[mi] = st
	else:
		mi.mesh = st.commit()
	mi.material_override = material
	under.add_child(mi)
	return mi


## Lights gate `i` of `course.frames()` (0: the start and finish line) as the next one; any other
## number: none.
func set_gate(i: int) -> void:
	if _high == null:
		return
	_high.visible = i >= 0 and i < _gate_meshes.size()
	if _high.visible:
		_high.multimesh.mesh = _gate_meshes[i]


func _notification(what: int) -> void:
	# The colliders live under the caller's node, not this one: they go with the course.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_body):
		_body.queue_free()
		_walls.queue_free()


## The next gate's node. The instance's alpha 64 is actor.gdshader's "left indicator on" (part 15
## on a family mesh, `_lamp`): a lens lit steadily by day and by night, in its own colour.
func _highlight(material: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	# White, so the vertex colour comes through on every renderer.
	mm.use_colors = true
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_color(0, Color.WHITE)
	mm.set_instance_custom_data(0, Color(0.0, 0.0, 0.0, 64.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "NextGate"
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visible = false
	return mmi


# --- barriers --------------------------------------------------------------------------------

## One side street's line: water-filled blocks in red and white, the chevron strip on top, an amber
## lamp at each end, and its box collider. Local x runs across the street, z off the loop.
func _barrier_line(st: SurfaceTool, b: Dictionary) -> void:
	var at: Vector2 = b["at"]
	var out: Vector2 = b["out"]
	var half: float = b["half"]
	# An end that reaches onto the loop's lanes is cut back to their edge: nothing stands on the
	# racing road, and there is no way round on that side.
	var side := Vector2(out.y, -out.x)
	var lo := -half
	var hi := half
	while lo < hi and _course.from_loop(at + side * lo) < LINE_OFF:
		lo += 0.25
	while hi > lo and _course.from_loop(at + side * hi) < LINE_OFF:
		hi -= 0.25
	if hi - lo < 1.0:
		return
	at += side * (lo + hi) * 0.5
	half = (hi - lo) * 0.5
	var y := _height(at, b["y"])
	var x := Vector3(out.y, 0, -out.x)
	var z := Vector3(out.x, 0, out.y)
	var xf := Transform3D(Basis(x, Vector3.UP, z), Vector3(at.x, y, at.y))
	var n := maxi(1, roundi(half * 2.0 / BLOCK))
	var w := half * 2.0 / n
	for i in n:
		var cx := -half + w * (i + 0.5)
		var p := xf * Vector3(cx, 0, 0)
		var own := Transform3D(xf.basis, Vector3(p.x, _height(Vector2(p.x, p.z), b["y"]), p.z))
		var colour := RED if i % 2 == 0 else WHITE
		_box(st, own, Vector3(0, 0.19, 0), Vector3(w - 0.06, 0.38, 0.76), colour)
		_box(st, own, Vector3(0, 0.68, 0), Vector3(w - 0.14, 0.6, 0.46), colour)
		# A reflective band towards the loop: the block's own colour, lit at night.
		_box(st, own, Vector3(0, 0.74, -0.235), Vector3(w - 0.3, 0.16, 0.02), colour, Models.LIT_SIGN)
	# The strip: a dark board on the blocks, a pink rail on top, lime chevrons towards the loop.
	_box(st, xf, Vector3(0, 1.25, 0), Vector3(half * 2.0, 0.54, 0.08), BLACK)
	_box(st, xf, Vector3(0, 1.56, 0), Vector3(half * 2.0, 0.08, 0.16), PINK, Models.LIT_SIGN)
	var sgn := 1.0 if _way_past(at, out).dot(Vector2(x.x, x.z)) >= 0.0 else -1.0
	var count := maxi(1, floori((half * 2.0 - 0.3) / CHEVRON_STEP))
	for i in count:
		var cx := (i - (count - 1) * 0.5) * CHEVRON_STEP
		_chevron(st, xf, Vector3(cx, 1.25, -0.05), sgn, 0.42, 0.44, 0.24, LIME, Models.LIT_SIGN)
	for end: float in [-half + 0.2, half - 0.2]:
		_box(st, xf, Vector3(end, 1.73, 0), Vector3(0.24, 0.24, 0.2), AMBER, Models.BLINK)
	_collider(Vector3(half * 2.0, 1.9, 1.0), Transform3D(xf.basis, xf * Vector3(0, 0.65, 0)))


## The way the loop is driven where it passes a barrier: at a corner the way out of it, else the
## loop's own direction at its nearest point.
func _way_past(at: Vector2, out: Vector2) -> Vector2:
	var across := Vector2(out.y, -out.x)
	for f: Dictionary in _course.frames():
		if at.distance_to(f["at"]) < _course.CORNER_NEAR:
			var on: Vector2 = f["out"]
			if absf(on.dot(across)) > 0.5:
				return on
	var spot: Array = _course.spot(_course.along(at))
	return _course.graph.direction(spot[0], spot[2])


# --- rails -----------------------------------------------------------------------------------

## One side's rail along `line` (closed); `side` 1: to the right of the way driven. Its road face lies on the
## line, its back away from the road.
func _rail(line: PackedVector2Array, side: float, material: Material) -> void:
	var n := line.size()
	var total := 0.0
	var at := PackedFloat32Array([0.0])
	for i in n:
		total += line[i].distance_to(line[(i + 1) % n])
		at.append(total)
	var blocks := roundi(total / RAIL_BLOCK / 2.0) * 2  # even, so red and white meet right at the join
	var step := total / blocks
	var points := PackedVector2Array()
	var i := 0
	for k in blocks:
		while at[i + 1] < k * step:
			i += 1
		points.append(line[i].lerp(line[(i + 1) % n], (k * step - at[i]) / maxf(at[i + 1] - at[i], 0.001)))
	var look := int(RAIL_LOOK / step)
	var run := int(RAIL_RUN / step)
	var outs := PackedVector2Array()
	var ways := PackedFloat32Array()  # each corner's metre of the lap
	var levels := PackedFloat32Array()  # the road's own height there, for where the map has none to give
	for k in blocks:
		var d := (points[(k + 1) % blocks] - points[posmod(k - 1, blocks)]).normalized()
		outs.append(Vector2(-d.y, d.x) * side)
		ways.append(_course.along(points[k]))
		levels.append(_course.pose(_course.spot(ways[k])).origin.y if k % 4 == 0 else levels[k - 1])
	var near := {}
	for k in blocks:
		near[points[k]] = levels[k]
		near[points[k] + outs[k] * Barrier.SIDE[-1].x] = levels[k]
	var feet := Barrier.feet(points, outs, func(p: Vector2) -> float: return _height(p, near[p]))
	var bends := sharp_bends(_course)
	var st := FineParts.split(_begin())
	var cloth := []  # the blocks of the cloth being laid
	var cloths := 0 if side < 0.0 else 3  # the two sides don't show one brand face to face
	for k in blocks:
		var on := (k + 1) % blocks
		var here := not _is_open(side, _mid(ways[k], ways[on]))
		var loud := false
		if here:
			var a := Vector3(points[k].x, feet[k], points[k].y)
			var b := Vector3(points[on].x, feet[on], points[on].y)
			var in_dir := points[k] - points[posmod(k - look, blocks)]
			var turn := in_dir.angle_to(points[(on + look) % blocks] - points[on]) * side
			loud = turn < -RAIL_BEND or _warns(ways[k], bends)
			Barrier.block(st, a, b, outs[k], outs[on], k, loud, _is_open(side, _mid(ways[posmod(k - 1, blocks)], ways[k])), _is_open(side, _mid(ways[on], ways[(on + 1) % blocks])))
			var xf := _rail_solid(a, b, side)
			if turn < -RAIL_BEND and k % 2 == 0:
				_bend_board(st, xf, side)
			if not loud:
				cloth.append([a, b, outs[k], outs[on]])
		if not here or loud:
			cloth.clear()
		elif cloth.size() == Barrier.CLOTH:
			cloths += 1
			if not sponsors.is_empty() and cloths % Barrier.BARE != 0:
				Barrier.cloth(st, cloth, sponsors[(cloths - cloths / Barrier.BARE) % sponsors.size()], side)
			cloth.clear()
		if (k + 1) % run == 0 or k == blocks - 1:
			_piece(self, st, material, "Rail")
			st = FineParts.split(_begin())


## Half way from one metre of the lap to the next one on, over the line too.
func _mid(from: float, to: float) -> float:
	return fposmod(from + wrapf(to - from, -_course.length * 0.5, _course.length * 0.5) * 0.5, _course.length)


## Whether the barrier warns at metre `m`: only where a car brakes for a bend, never at the line, which is taken flat out.
func _warns(m: float, bends: Array) -> bool:
	for bend: Array in bends:
		var to := wrapf(float(bend[0]) - m, -_course.length * 0.5, _course.length * 0.5)
		if to > -BEND_LOUD.y and to < BEND_LOUD.x:
			return true
	return false


## The solid of a block from `a` to `b`, the road on its other side than `side`. Returns the block's frame: x along it, z off
## the road, a right-handed basis on either side.
func _rail_solid(a: Vector3, b: Vector3, side: float) -> Transform3D:
	var d := Vector2(b.x - a.x, b.z - a.z).normalized()
	var back := Vector3(-d.y, 0, d.x) * side
	var x := (b - a).normalized() * side
	var up := back.cross(x).normalized()
	var xf := Transform3D(Basis(x, up, back), (a + b) * 0.5 + back * RAIL_T * 0.5)
	_collider(Vector3(a.distance_to(b) + 0.1, RAIL_SOLID, RAIL_T), Transform3D(xf.basis, xf * Vector3(0, RAIL_SOLID * 0.5, 0)))
	return xf


## A bend's board over the barrier: Poland's own U-3, red chevrons on white, lit.
func _bend_board(st: SurfaceTool, xf: Transform3D, side: float) -> void:
	var mid := RAIL_H + 0.66
	for x: float in [-0.7, 0.7]:
		_box(st, xf, Vector3(x, RAIL_H + 0.2, 0.05), Vector3(0.08, 0.5, 0.08), STEEL)
	_box(st, xf, Vector3(0, mid, 0), Vector3(1.8, 1.1, 0.08), STEEL)
	_box(st, xf, Vector3(0, mid, -0.045), Vector3(1.7, 1.0, 0.02), WHITE, Models.LIT_SIGN)
	for x: float in [-0.42, 0.42]:
		_chevron(st, xf, Vector3(x, mid, -0.07), side, 0.52, 0.94, 0.34, RED, Models.LIT_SIGN)


func _is_open(side: float, m: float) -> bool:
	for row: Array in open:
		if float(row[0]) == side and m > float(row[1]) and m < float(row[2]):
			return true
	return false


## The ends of a stretch without a rail: blocks across the pavement from the rail to the wall, so that no car gets
## behind the rail. The far one stands aslant, OPEN_SLANT m of street, and leads a car back to the road.
func _open_ends(st: SurfaceTool) -> void:
	for row: Array in open:
		var side := float(row[0])
		for far: bool in [false, true]:
			var m := float(row[2] if far else row[1])
			var r := StreetLevel.rail_at(_course, m + (0.5 if far else -0.5), side)
			var wall := StreetLevel.rail_at(_course, m - (OPEN_SLANT if far else 1.0), side)
			var foot: Vector2 = r[0]
			var head: Vector2 = wall[0] + (wall[1] as Vector2) * float(row[4] if far else row[3])
			var n := maxi(2, roundi(foot.distance_to(head) / RAIL_BLOCK))
			# The open street lies on the near side of the far end and on the far side of the near one.
			var turned := -side if far else side
			var d := (head - foot).normalized()
			var away := Vector2(-d.y, d.x) * turned
			for i in n:
				var ends: Array[Vector3] = []
				for p: Vector2 in [foot.lerp(head, float(i) / n), foot.lerp(head, float(i + 1) / n)]:
					ends.append(Vector3(p.x, _height(p, r[2]), p.y))
				Barrier.block(st, ends[0], ends[1], away, away, i, true, i == 0, i == n - 1)
				_rail_solid(ends[0], ends[1], turned)


## Boards over the rail before each sharp bend, on its outside: three red bars, two, one, as before a Polish level crossing.
## From behind the car a bend is hidden by the houses until it is too late to brake.
func _warnings(st: SurfaceTool) -> void:
	for bend: Array in sharp_bends(_course):
		for k in WARN_AT.size():
			var side := -float(bend[1])
			if _is_open(side, float(bend[0]) - WARN_AT[k]):
				side = -side  # no rail there to stand behind
			var r := StreetLevel.rail_at(_course, float(bend[0]) - WARN_AT[k], side)
			var out: Vector2 = r[1]
			var at: Vector2 = r[0] + out * 0.25
			# x to the driver's left, -z to the driver, as `_boards`.
			var ahead := Vector2(out.y, -out.x) * side
			var xf := Transform3D(Basis(Vector3(ahead.y, 0, -ahead.x), Vector3.UP, Vector3(ahead.x, 0, ahead.y)), Vector3(at.x, _height(at, r[2]), at.y))
			_box(st, xf, Vector3(0, 1.1, 0.06), Vector3(0.12, 2.2, 0.12), STEEL)
			_box(st, xf, Vector3(0, 2.3, 0), Vector3(1.5, 1.7, 0.08), STEEL)
			_box(st, xf, Vector3(0, 2.3, -0.045), Vector3(1.4, 1.6, 0.02), WHITE)  # lit so near the lens, it drowned its bars
			var bars := WARN_AT.size() - k
			for i in bars:
				Props.obox(st, xf * Vector3((i - (bars - 1) * 0.5) * 0.44, 2.3, -0.06), xf.basis * Basis(Vector3.BACK, 0.45 * float(bend[1])), Vector3(0.22, 1.2, 0.03), RED, Models.LIT_SIGN)


## The bends of `course` that need braking: [the metres where it begins, 1 to the right or -1 to the left].
static func sharp_bends(course: RefCounted) -> Array:
	var out := []
	var m := 0.0
	var clear_at := -INF
	while m < course.length:
		var a: Vector3 = -course.pose(course.spot(m)).basis.z
		var b: Vector3 = -course.pose(course.spot(m + BEND_OVER)).basis.z
		var turn := Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))
		if absf(turn) > SHARP and m > clear_at:
			out.append([m + BEND_OVER * 0.5, signf(turn)])
			clear_at = m + BEND_OVER * 2.0
		m += 2.0
	return out


# --- corners ---------------------------------------------------------------------------------

## The arrow boards beyond a corner: on the outside of the bend, facing the car coming in, their
## arrows to the way on. All three stand as far out as the one that needs it most.
func _boards(st: SurfaceTool, f: Dictionary) -> void:
	var at: Vector2 = f["at"]
	var dir: Vector2 = f["dir"]
	var on: Vector2 = f["out"]
	var right := Vector2(-dir.y, dir.x)
	var turn := 1.0 if on.dot(right) >= 0.0 else -1.0
	# Straight on and a little away from the side the road turns to.
	var push := (dir - right * turn * 0.25).normalized()
	var centres: Array[Vector2] = []
	var far := 2.0
	while far < 60.0:
		centres.clear()
		var clear := true
		for k in BOARDS:
			var p := at + push * far + right * ((k - 1) * BOARD_APART)
			centres.append(p)
			for side: float in [-0.5, 0.0, 0.5]:
				if _course.from_loop(p + right * (side * BOARD_W)) <= BOARD_OFF:
					clear = false
		if clear:
			break
		far += 0.5
	# Local x to the driver's left, z away from him: -z faces him.
	var basis := Basis(Vector3(-right.x, 0, -right.y), Vector3.UP, Vector3(dir.x, 0, dir.y))
	var sgn := -turn
	var mid := BOARD_FOOT + BOARD_H * 0.5
	for p: Vector2 in centres:
		var xf := Transform3D(basis, Vector3(p.x, _height(p, f["y"]), p.y))
		for x: float in [-BOARD_W * 0.5 + 0.2, BOARD_W * 0.5 - 0.2]:
			_box(st, xf, Vector3(x, BOARD_FOOT * 0.5, 0.06), Vector3(0.1, BOARD_FOOT, 0.1), STEEL)
			_box(st, xf, Vector3(x, 0.05, 0.06), Vector3(0.18, 0.1, 0.9), FOOT)
		_box(st, xf, Vector3(0, mid, 0), Vector3(BOARD_W, BOARD_H, 0.1), NAVY)
		for edge: float in [BOARD_FOOT + 0.04, BOARD_FOOT + BOARD_H - 0.04]:
			_box(st, xf, Vector3(0, edge, -0.02), Vector3(BOARD_W + 0.08, 0.1, 0.12), PINK, Models.LIT_SIGN)
		_chevron(st, xf, Vector3(0, mid, -0.07), sgn, 1.3, BOARD_H - 0.45, 0.66, LIME, Models.LIT_SIGN)


## A corner gate: two slim posts either side of the street, and in `lit` their lights and a bar
## across the road for when it is the next one.
func _gate(st: SurfaceTool, lit: SurfaceTool, f: Dictionary) -> void:
	var g := _across(f)
	var posts: Array = [g["left"], g["right"]]
	for p: Vector2 in posts:
		var xf := Transform3D(g["basis"], Vector3(p.x, _height(p, f["y"]), p.y))
		_box(st, xf, Vector3(0, 0.12, 0), Vector3(0.5, 0.24, 0.5), FOOT)
		_box(st, xf, Vector3(0, GATE_H * 0.5, 0), Vector3(0.16, GATE_H, 0.16), WHITE)
		for band in 3:
			_box(st, xf, Vector3(0, 0.7 + band * 0.8, 0), Vector3(0.19, 0.4, 0.19), BLACK)
		_box(st, xf, Vector3(0, GATE_H + 0.2, 0), Vector3(0.42, 0.4, 0.42), LENS_OFF)
		_lamp(lit, xf, Vector3(0, GATE_H + 0.25, 0), Vector3(0.7, 0.62, 0.7), GO)
		_lamp(lit, xf, Vector3(0, GATE_H * 0.5 + 0.1, 0), Vector3(0.26, GATE_H - 0.3, 0.26), GO)
	_road_bar(lit, g, f["y"], GO)


# --- start and finish ------------------------------------------------------------------------

## The checkered line on the road (in `paint_st`, for the ground's material: the road is drawn nearer to the lens
## than it lies, ground.gdshader, and covers everything flat that isn't) and the gantry over it, its posts'
## colliders, and in `lit` the gantry's lights.
func _start_line(st: SurfaceTool, lit: SurfaceTool, paint_st: SurfaceTool, f: Dictionary) -> void:
	var g := _across(f)
	var clear := CLEARANCE if _course.view < 0 else CLEARANCE_LENS
	var basis: Basis = g["basis"]
	var left: Vector2 = g["left"]
	var right: Vector2 = g["right"]
	var span := left.distance_to(right)
	var mid := (left + right) * 0.5
	var y := _height(mid, f["y"])
	var xf := Transform3D(basis, Vector3(mid.x, y, mid.y))
	# The paint, over the lanes only.
	var lo: Vector2 = g["lo"]
	var hi: Vector2 = g["hi"]
	var road := lo.distance_to(hi)
	var paint := (lo + hi) * 0.5
	var px := Transform3D(basis, Vector3(paint.x, y, paint.y))
	var cols := maxi(2, roundi(road / 0.7))
	var cw := road / cols
	for i in cols:
		for row in 3:
			var cx := -road * 0.5 + cw * (i + 0.5)
			var cz := (row - 1) * 0.7
			var p := px * Vector3(cx, 0, cz)
			var h := _height(Vector2(p.x, p.z), f["y"]) + PAINT_Y
			_paint(paint_st, Vector3(p.x, h, p.z), basis, Vector2(cw, 0.7), WHITE if (i + row) % 2 == 0 else BLACK)
	for p: Vector2 in [left, right]:
		var post := Transform3D(basis, Vector3(p.x, _height(p, f["y"]), p.y))
		var top := clear + 1.5
		_box(st, post, Vector3(0, 0.15, 0), Vector3(0.6, 0.3, 0.6), FOOT)
		_box(st, post, Vector3(0, top * 0.5, 0), Vector3(0.26, top, 0.26), STEEL)
		for band in 6:
			_box(st, post, Vector3(0, 0.6 + band * 0.55, 0), Vector3(0.3, 0.27, 0.3), BLACK if band % 2 == 0 else WHITE)
		_collider(Vector3(0.4, 3.0, 0.4), Transform3D(basis, post * Vector3(0, 1.5, 0)))
		_lamp(lit, post, Vector3(0, clear * 0.5 + 1.0, 0), Vector3(0.36, clear - 2.4, 0.36), GO)
		_lamp(lit, post, Vector3(0, top + 0.25, 0), Vector3(0.6, 0.5, 0.6), GO)
	# The banner: a dark board whose foot is the clearance, checkers along its top and foot.
	var high := 1.5
	var low: bool = _course.view >= 0  # from behind the car it is a beam seen from below, not a strip seen from above
	if low:
		high = 2.0
		_box(st, xf, Vector3(0, clear + high * 0.5, 0), Vector3(span, high, BEAM), RED)
		if not sponsors.is_empty():
			for side: float in [-1.0, 1.0]:
				_beam_cloth(st, xf, Vector3(side * (span * 0.5 - 1.3), clear + high * 0.5, 0), Vector2(2.3, high - 0.62), sponsors[0])
	else:
		_box(st, xf, Vector3(0, clear + high * 0.5, 0), Vector3(span, high, 0.14), NAVY)
	var cells := maxi(2, roundi(span / 0.35))
	var w := span / cells
	for i in cells:
		var cx := -span * 0.5 + w * (i + 0.5)
		for row: float in [clear + 0.15, clear + high - 0.15]:
			var odd := (i + (0 if row < clear + 1.0 else 1)) % 2 == 0
			_box(st, xf, Vector3(cx, row, 0), Vector3(w, 0.3, BEAM + 0.04 if low else 0.18), WHITE if odd else BLACK)
	if low:
		_banner_name(st, xf, clear + high * 0.5, span - 5.4, 0.19, BEAM * 0.5 + 0.005, WHITE)
	else:
		_banner_name(st, xf, clear + high * 0.5, span - 0.8, 0.095, 0.075, LIME)
	_lamp(lit, xf, Vector3(0, clear - 0.02, 0), Vector3(span - 0.4, 0.16, 0.3), GO)
	_lamp(lit, xf, Vector3(0, clear + high + 0.1, 0), Vector3(span, 0.16, 0.3), GO)


## What cars left on the road, in the start line's own mesh (no draw call more): rubber where they brake for the sharp bends, which
## shows a driver the place too, and the covers and patches every street of ours has. Flat pieces along the way, none at a kerb.
func _road_wear(st: SurfaceTool) -> void:
	for bend: Array in sharp_bends(_course):
		for mark: Array in RUBBER:
			for wheel: float in [-0.74, 0.74]:
				var from := float(bend[0]) - float(mark[0])
				var long := float(mark[0]) - float(mark[1])
				var was := PackedVector3Array()
				var steps := ceili(long / RUBBER_STEP)
				for i in steps + 1:
					var t := float(i) / steps
					# Faint and thin where the wheel begins to bite, darkest past the middle, gone where it rolls again.
					var line := _road_line(from + t * long, (float(mark[2]) + t * t * float(mark[3])) * -float(bend[1]) + wheel, lerpf(0.05, 0.1, t))
					if not was.is_empty() and not line.is_empty():
						var mid := t - 0.5 / steps
						var tint := ASPHALT.lerp(WEAR, minf(mid * 1.6, 1.0) * minf((1.0 - mid) * 4.0, 1.0))
						_paint_at(st, [was[0], was[1], line[1], line[0]], tint)
					was = line
	var k := 0
	var at := COVER_STEP * 0.4
	while at < _course.length:
		var off: float = [-1.5, 0.9, 1.9, -0.4][k % 4]
		_cover(st, at, off)
		if k % 2 == 0:
			var long: float = [6.0, 9.0, 7.5][k % 3]
			var near := _road_line(at + 9.0, -off, 0.25)
			var far := _road_line(at + 9.0 + long, -off, 0.25)
			if not near.is_empty() and not far.is_empty():
				_paint_at(st, [near[0], near[1], far[1], far[0]], PATCH)
		k += 1
		at += COVER_STEP


## The street's own marks a driver sees head-on or cut in pieces, drawn over clean (`road` in the data): ["arrow", x, z, dx, dz, "L" or
## "T"] a lane's arrow at a point of the map, pointing along (dx, dz); ["zebra", from, to, stripes] a crossing between two metres of the lap.
func _road_marks(st: SurfaceTool, rows: Array) -> void:
	for row: Array in rows:
		if str(row[0]) == "arrow":
			_arrow(st, Vector2(row[1], row[2]), Vector2(row[3], row[4]).normalized(), str(row[5]) == "L")
			continue
		var from := float(row[1])
		var to := float(row[2])
		var wide := (StreetLevel.rail_at(_course, from, -1.0)[0] as Vector2).distance_to(StreetLevel.rail_at(_course, from, 1.0)[0]) - 1.2
		var near := _road_line(from, 0.0, wide * 0.5)
		var far := _road_line(to, 0.0, wide * 0.5)
		if near.is_empty() or far.is_empty():
			continue
		# The patch goes down stripe by stripe, each in its stripe's own plane: a whole one is bent and covers half of them.
		var on := func(across: float, along: float, up := MARK_UP) -> Vector3:
			return near[0].lerp(near[1], across).lerp(far[0].lerp(far[1], across), along) + Vector3.UP * up
		var half := 0.25 / wide
		var stripes := int(row[3])
		for i in stripes:
			var x := (i + 0.5) / stripes
			_paint_at(st, [on.call(float(i) / stripes, 0.0, 0.0), on.call((i + 1.0) / stripes, 0.0, 0.0), on.call((i + 1.0) / stripes, 1.0, 0.0), on.call(float(i) / stripes, 1.0, 0.0)], ASPHALT)
			_paint_at(st, [on.call(x - half, ZEBRA.x), on.call(x + half, ZEBRA.x), on.call(x + half, ZEBRA.y), on.call(x - half, ZEBRA.y)], WHITE)


## A lane's arrow 5 m long in clean shapes on a piece of fresh asphalt: straight on, or to the left of its way.
func _arrow(st: SurfaceTool, at: Vector2, ahead: Vector2, left: bool) -> void:
	var right := Vector2(-ahead.y, ahead.x)
	var y: float = _course.pose(_course.spot(_course.along(at))).origin.y
	var shapes: Array[Array] = [[ASPHALT, Vector2(-1.4, -2.7), Vector2(1.4, -2.7), Vector2(1.4, 2.7), Vector2(-1.4, 2.7)]]
	if left:
		shapes.append([WHITE, Vector2(0.35, -2.5), Vector2(0.65, -2.5), Vector2(0.65, 1.5), Vector2(0.35, 1.5)])
		shapes.append([WHITE, Vector2(-0.3, 1.0), Vector2(0.35, 1.0), Vector2(0.35, 1.5), Vector2(-0.3, 1.5)])
		shapes.append([WHITE, Vector2(-0.3, 0.1), Vector2(-0.3, 2.4), Vector2(-1.2, 1.25), Vector2(-1.2, 1.25)])
	else:
		shapes.append([WHITE, Vector2(-0.15, -2.5), Vector2(0.15, -2.5), Vector2(0.15, 0.6), Vector2(-0.15, 0.6)])
		shapes.append([WHITE, Vector2(-0.5, 0.6), Vector2(0.5, 0.6), Vector2(0.0, 2.5), Vector2(0.0, 2.5)])
	# One plane for patch and arrow, through the ground at the patch's ends and sides: each its own height, and the patch covers the arrow.
	var size := shapes[0][3] as Vector2
	var ends: Array[float] = []
	for way: Vector2 in [ahead * size.y, ahead * -size.y, right * size.x, right * -size.x]:
		ends.append(_height(at + way, y))
	var mid := (ends[0] + ends[1] + ends[2] + ends[3]) * 0.25 + PAINT_Y - 0.02
	for shape: Array in shapes:
		var q: Array[Vector3] = []
		for k in range(1, 5):
			var v := shape[k] as Vector2
			var p := at + right * v.x + ahead * v.y
			var h := mid + (ends[0] - ends[1]) * 0.5 * v.y / size.y + (ends[2] - ends[3]) * 0.5 * v.x / size.x
			q.append(Vector3(p.x, h + (MARK_UP if shape[0] == WHITE else 0.0), p.y))
		_paint_at(st, q, shape[0])


## The left and the right end of a line across the road at metre `m`, `half` m to both sides of the point `off` m to the right of the
## middle between the barriers; empty where the road is a wide yard or the point lies at a barrier.
func _road_line(m: float, off: float, half: float) -> PackedVector3Array:
	var mid := Vector2.ZERO
	var right := Vector2.ZERO
	var wide := 0.0
	var y := 0.0
	# The barriers jump out and in at side streets; what a wheel drew does not.
	for k: float in [-6.0, -3.0, 0.0, 3.0, 6.0]:
		var l := StreetLevel.rail_at(_course, fposmod(m + k, _course.length), -1.0)
		var r := StreetLevel.rail_at(_course, fposmod(m + k, _course.length), 1.0)
		mid += ((l[0] as Vector2) + (r[0] as Vector2)) * 0.1
		right += r[1] as Vector2
		wide = maxf(wide, (l[0] as Vector2).distance_to(r[0]))
		y += float(r[2]) * 0.2
	right = right.normalized()
	if wide > 14.0 or absf(off) + half > wide * 0.5 - 0.5:
		return PackedVector3Array()
	var ends := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		var p := mid + right * (off + side * half)
		ends.append(Vector3(p.x, _height(p, y) + PAINT_Y - 0.02, p.y))
	return ends


## A manhole cover: an iron disc a shade off the asphalt in a lighter collar.
func _cover(st: SurfaceTool, m: float, off: float) -> void:
	var line := _road_line(m, off, 0.4)
	if line.is_empty():
		return
	var mid := (line[0] + line[1]) * 0.5
	for ring: Array in [[0.4, COVER, 0.0], [0.3, COVER_LID, 0.004]]:
		for i in 4:
			var q: Array[Vector3] = [mid]
			for j in 3:
				var a := TAU * (i * 2 + j) / 8.0
				q.append(mid + Vector3(cos(a) * float(ring[0]), 0.0, sin(a) * float(ring[0])))
			for v in 4:
				q[v].y += float(ring[2])
			_paint_at(st, q, ring[1])


## The course's name in pixel letters on both faces of the banner, at height `y`, `room` m wide at
## most and a pixel at most `most` m, `off` m off its middle. In the language of the moment it is built.
func _banner_name(st: SurfaceTool, xf: Transform3D, y: float, room: float, most: float, off: float, ink: Color) -> void:
	var names: Array = _course.name
	var text := str(names[1 if Lang.is_en() else 0]).to_upper()
	var wide := PixelFont.width(text)
	if wide <= 0:
		return
	var px := minf(most, room / wide)
	var top := y + (PixelFont.BODY + 3.5) * px
	for face: float in [-1.0, 1.0]:
		# The reader of the -z face looks along +z, so his right is -x.
		var origin := xf * Vector3(-face * wide * px * 0.5, top, face * off)
		PixelFont.add_quads(st, text, origin, xf.basis.x * face, Vector3.DOWN, px, ink, Models.LIT_SIGN)


## A sponsor's cloth `size` on both faces of the beam over the line, its middle at `at`. `row`: [words, cloth, ink].
func _beam_cloth(st: SurfaceTool, xf: Transform3D, at: Vector3, size: Vector2, row: Array) -> void:
	_box(st, xf, at, Vector3(size.x, size.y, BEAM + 0.02), Color(str(row[1])))
	var words := str(row[0])
	var wide := PixelFont.width(words)
	var px := minf(0.12, (size.x - 0.2) / wide)
	for face: float in [-1.0, 1.0]:
		var origin := xf * Vector3(at.x - face * wide * px * 0.5, at.y + (PixelFont.BODY + 3.5) * px, face * (BEAM * 0.5 + 0.015))
		PixelFont.add_quads(st, words, origin, xf.basis.x * face, Vector3.DOWN, px, Color(str(row[2])), Models.FIXED)


## What stands in the street where a race starts while no race is on (closed_race.gd): the course's board with
## its name on both faces, two barrier blocks beside it, and a chequered line on the asphalt across the circle
## (`circle`, in its own frame). Its origin is on the pavement, -z the way the street is driven. One mesh, and a
## collider that goes with it.
static func start_board(text: String, circle: Vector3, material: Material) -> Node3D:
	var root := Node3D.new()
	root.name = "RaceStart"
	var st := _begin()
	var face := Transform3D(Basis(Vector3.UP, START_TURN), Vector3(0.9, 0, 0))
	var w := START_BOARD.x
	var h := START_BOARD.y
	var foot := START_FOOT
	for x: float in [-w * 0.4, w * 0.4]:
		_box(st, face, Vector3(x, foot * 0.5, 0), Vector3(0.12, foot, 0.12), STEEL)
		_box(st, face, Vector3(x, 0.06, 0), Vector3(0.3, 0.12, 0.8), FOOT)
	_box(st, face, Vector3(0, foot + h * 0.5, 0), Vector3(w, h, 0.12), NAVY)
	_box(st, face, Vector3(0, foot + h + 0.08, 0), Vector3(w + 0.1, 0.16, 0.2), PINK, Models.LIT_SIGN)
	var px := minf(0.12, (w - 0.3) / maxf(PixelFont.width(text.to_upper()), 1.0))
	for side: float in [-1.0, 1.0]:
		var wide := PixelFont.width(text.to_upper()) * px
		PixelFont.add_quads(st, text.to_upper(), face * Vector3(-side * wide * 0.5, foot + h - 0.42, side * 0.075), face.basis.x * side,
				Vector3.DOWN, px, WHITE, Models.LIT_SIGN)
		var seen := face * Transform3D(Basis(Vector3.UP, 0.0 if side < 0.0 else PI), Vector3.ZERO)
		for i in 4:
			_chevron(st, seen, Vector3((i - 1.5) * 0.9, foot + 0.48, -0.075), side, 0.62, 0.68, 0.28, LIME, Models.LIT_SIGN)
	for k in 2:
		for i in 4:
			_box(st, Transform3D(Basis(Vector3.UP, 0.12 * k), Vector3(0.5, 0, 2.6)), Vector3(0, 0.3 + 0.6 * k, (i - 1.5) * 0.45),
					Vector3(0.44, 0.58, 0.45), RED if (i + k) % 2 == 0 else WHITE)
	for i in 14:
		for side: float in [-1.0, 1.0]:
			_box(st, face, Vector3((i - 6.5) * w / 14.0, foot + h - 0.15, side * 0.065), Vector3(w / 14.0, 0.3, 0.02), WHITE if i % 2 == 0 else BLACK)
	# The chequered line on the asphalt, across the circle.
	for i in 10:
		for row in 2:
			_flat(st, circle + Vector3((i - 4.5) * 0.5, PAINT_Y, (row - 3.0) * 0.5), Basis(), Vector2(0.5, 0.5), WHITE if (i + row) % 2 == 0 else BLACK)
	var board := MeshInstance3D.new()
	board.mesh = st.commit()
	board.material_override = material
	root.add_child(board)
	var body := StaticBody3D.new()
	body.set_meta(&"solid", SOLID)
	for part: Array in [[Vector3(w, foot + h, 0.3), face * Transform3D(Basis(), Vector3(0, (foot + h) * 0.5, 0))],
			[Vector3(0.5, 1.2, 1.8), Transform3D(Basis(), Vector3(0.5, 0.6, 2.6))]]:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = part[0]
		cs.shape = box
		cs.transform = part[1]
		body.add_child(cs)
	root.add_child(body)
	return root


# --- shared ----------------------------------------------------------------------------------

## Where a frame's posts stand: {left, right: Vector2, lo, hi: Vector2 (the lanes' outer edges), basis (x to the driver's left, z the way
## driven)}. Past the outer lanes of both ways of the street, and back from the junction until both
## are off the loop (at a corner the frame's own point lies in the street turned into).
func _across(f: Dictionary) -> Dictionary:
	var graph = _course.graph
	var spot: Array = _course.spot(_course.along((f["at"] as Vector2) - (f["dir"] as Vector2) * 3.0))
	var e: int = spot[0]
	var span := Vector2(graph.lane_offset(e, 0), graph.lane_offset(e, graph.e_lanes[e] - 1)) \
			+ Vector2(-graph.e_lw[e], graph.e_lw[e]) * 0.5
	var r: int = graph.e_reverse[e]
	if r >= 0:
		var lo: float = graph.lane_offset(r, 0) - graph.e_lw[r] * 0.5
		var hi: float = graph.lane_offset(r, graph.e_lanes[r] - 1) + graph.e_lw[r] * 0.5
		span = Vector2(minf(span.x, -hi), maxf(span.y, -lo))
	# `from_loop` counts a street as wide on both sides of its centreline as on its wider one.
	var reach := maxf(absf(span.x), absf(span.y)) + (0.0 if _course.rail_left.is_empty() else RAIL_POST_OUT - POST_OUT)
	var out := {}
	var back := 0.0
	while true:
		var s: float = graph.e_len[e] - back
		var d: Vector2 = graph.direction(e, s - 0.1)
		var right := Vector2(-d.y, d.x)
		var centre: Vector2 = graph.point_at(e, s, 0.0)
		out = {"left": centre - right * (reach + POST_OUT), "right": centre + right * (reach + POST_OUT),
				"lo": centre + right * span.x, "hi": centre + right * span.y,
				"basis": Basis(Vector3(-right.x, 0, -right.y), Vector3.UP, Vector3(d.x, 0, d.y))}
		if (_course.from_loop(out["left"]) >= POST_OFF and _course.from_loop(out["right"]) >= POST_OFF) \
				or back + 1.0 > minf(30.0, graph.e_len[e] - 1.0):
			break
		back += 1.0
	# Where no place back is clear (a bend, a fork), each post steps out on its own side.
	for side: String in ["left", "right"]:
		var away: Vector2 = ((out[side] as Vector2) - (out["right" if side == "left" else "left"] as Vector2)).normalized()
		for i in 20:
			if _course.from_loop(out[side]) >= POST_OFF:
				break
			out[side] = (out[side] as Vector2) + away * 0.5
	return out


## A lit bar across the road between a gate's posts, in pieces so it follows the ground.
func _road_bar(st: SurfaceTool, g: Dictionary, y: float, colour: Color) -> void:
	var left: Vector2 = g["left"]
	var right: Vector2 = g["right"]
	var span := left.distance_to(right)
	var along := (right - left) / span
	var n := maxi(1, ceili((span - 0.8) / 2.0))
	var w := (span - 0.8) / n
	for i in n:
		var p := left + along * (0.4 + w * (i + 0.5))
		var xf := Transform3D(g["basis"], Vector3(p.x, _height(p, y), p.y))
		_lamp(st, xf, Vector3(0, PAINT_Y, 0), Vector3(w - 0.35, 0.04, 0.45), colour)


func _height(p: Vector2, fallback: float) -> float:
	if _map != null and _map.has_method(&"ground_height"):
		var h: float = _map.call(&"ground_height", p.x, p.y)
		if absf(h - fallback) < Y_TRUST:
			return h
	return fallback


func _collider(size: Vector3, xf: Transform3D, on: StaticBody3D = _body) -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.transform = xf
	on.add_child(cs)


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part := Models.FIXED) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour, part)


## A box of the next gate's mesh: actor.gdshader's part 15 on a family mesh (UV.x + MORPH), side
## "left" (UV.y 1), lit by `_highlight`'s instance data.
static func _lamp(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color) -> void:
	var one := _begin()
	_box(one, xf, centre, size, colour)
	var arrays := one.commit_to_arrays()
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in at.size():
		st.set_color(colour)
		st.set_normal(normals[i])
		st.set_uv(Vector2(Models.TRAFFIC_SIGNAL + Models.MORPH, 1.0))
		st.add_vertex(at[i])


## A flat piece of road paint, in the ground's material (PAINT_UV).
static func _paint(st: SurfaceTool, at: Vector3, basis: Basis, size: Vector2, colour: Color) -> void:
	var u := basis.x * size.x * 0.5
	var v := basis.z * size.y * 0.5
	_paint_at(st, [at - u - v, at + u - v, at + u + v, at - u + v], colour)


## The same between four corners, in order round it.
static func _paint_at(st: SurfaceTool, corners: Array[Vector3], colour: Color) -> void:
	var q := corners.duplicate()
	if (q[1] - q[0]).cross(q[2] - q[0]).y > 0.0:
		q.reverse()
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.set_color(colour)
		st.set_normal(Vector3.UP)
		st.set_uv(PAINT_UV)
		st.add_vertex(q[k])


## A flat quad on the road, `size` (across, along) in `basis`.
static func _flat(st: SurfaceTool, at: Vector3, basis: Basis, size: Vector2, colour: Color) -> void:
	var u := basis.x * size.x * 0.5
	var v := basis.z * size.y * 0.5
	Props.tri(st, at - u - v, at + u - v, at + u + v, Vector3.UP, colour)
	Props.tri(st, at - u - v, at + u + v, at - u + v, Vector3.UP, colour)


## A ">" on a face that looks to local -z, pointing to local +x (`sgn` 1) or -x, `w` x `h` m with
## arms `t` m thick.
static func _chevron(st: SurfaceTool, xf: Transform3D, c: Vector3, sgn: float, w: float, h: float, t: float,
		colour: Color, part: float) -> void:
	var n := -xf.basis.z
	var tip := w * 0.5 * sgn
	var tail := -w * 0.5 * sgn
	var cut := t * sgn
	for up: float in [1.0, -1.0]:
		var a := xf * (c + Vector3(tail, h * 0.5 * up, 0))
		var b := xf * (c + Vector3(tail + cut, h * 0.5 * up, 0))
		var d := xf * (c + Vector3(tip, 0, 0))
		var e := xf * (c + Vector3(tip - cut, 0, 0))
		Props.tri(st, a, b, d, n, colour, part)
		Props.tri(st, a, d, e, n, colour, part)
