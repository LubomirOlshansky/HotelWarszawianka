extends Node3D
## The permanent works on the northbound Jana Pawła II exit at Kino Femina.
## Lane stations come from the live graph. The abandoned track is a model in the
## reserve, outside both the road and the live tram network.

const EdgeWorks := preload("res://scripts/edge_roadworks.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Lang := preload("res://scripts/lang.gd")

const CROSSING := Vector2(-2072, -871)
const ENTRY := Vector2(-2066.2, -888.0)
const EXIT := Vector2(-2114.7, -978.3)
const START := 24.0
const END := 69.0
const REACH := 220.0
const TRACK_OFF := -7.35
const TRACK_START := 27.0
const TRACK_END := 61.0
const RUST := Color("#83503c")
const SLEEPER := Color("#736457")
const PAINT := Color("#ffdc35")
const SAND := Color("#e5ca99")
## Over the ground as closed_course_scene.gd PAINT_Y: the drawn road stands up to 13 cm over the terrain grid.
const PAINT_Y := 0.24
const GROUND_Y := 0.065
const STRIPS := [
	Rect2(START, 1.30, END - START, 3.45),
	Rect2(27.0, 4.75, 34.0, 3.25),
	Rect2(TRACK_START, -8.85, TRACK_END + 3.0 - TRACK_START, 3.0),
]

var edge := -1
var _graph: RefCounted
var _map: Node3D
var _site_mesh: MeshInstance3D
var _en := false


## Verify both endpoints and the lane width before putting a site on a changed map.
static func find_edge(graph) -> int:
	var cells: PackedInt32Array = graph.grid.get(graph.cell_key(ENTRY), PackedInt32Array())
	for e in cells:
		if graph.e_lanes[e] == 3 and absf(graph.e_lw[e] - 2.83) < 0.03 \
				and graph.e_name[e] == "Aleja Jana Pawła II" \
				and graph.node_pos[graph.e_a[e]].distance_to(ENTRY) < 0.25 \
				and graph.node_pos[graph.e_b[e]].distance_to(EXIT) < 0.25:
			return e
	return -1


## A station and offset polygon for each occupied strip, including keeps-clear margins.
static func footprint(graph, e: int) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for bounds: Rect2 in STRIPS:
		var poly := PackedVector2Array()
		var s := bounds.position.x
		while s < bounds.end.x:
			poly.append(graph.point_at(e, s, bounds.position.y))
			s += 2.0
		poly.append(graph.point_at(e, bounds.end.x, bounds.position.y))
		poly.append(graph.point_at(e, bounds.end.x, bounds.end.y))
		s = bounds.end.x - 2.0
		while s > bounds.position.x:
			poly.append(graph.point_at(e, s, bounds.end.y))
			s -= 2.0
		poly.append(graph.point_at(e, bounds.position.x, bounds.end.y))
		result.append(poly)
	return result


## The sector builder has only coordinates at this point. This surveyed straight frame has
## a metre of extra room for the car's box and for the small curve at the end of the exit.
static func keeps_clear(p: Vector2) -> bool:
	if absf(p.x - CROSSING.x) > 55.0 or p.y < -958.0 or p.y > -904.0:
		return false
	var axis := ENTRY.direction_to(EXIT)
	var delta := p - ENTRY
	var local := Vector2(delta.dot(axis), axis.cross(delta))
	for bounds: Rect2 in STRIPS:
		if bounds.grow(1.0).has_point(local):
			return true
	return false


func setup(city: Node3D, graph: RefCounted, site_edge: int) -> void:
	name = "FeminaWorks"
	_map = city
	_graph = graph
	edge = site_edge
	_en = Lang.is_en()
	var body := StaticBody3D.new()
	body.name = "Barriers"
	body.set_meta(&"solid", &"prop")
	add_child(body)
	_site_mesh = _instance(_build_props(body), Models.material(), "Site")


## Only the sign's lettering depends on the language. The body and paint stay in place.
func refresh_language() -> void:
	if Lang.is_en() != _en:
		_en = Lang.is_en()
		_site_mesh.mesh = _build_props(null)


func _instance(mesh: ArrayMesh, material: Material, label: String) -> MeshInstance3D:
	var out := MeshInstance3D.new()
	out.name = label
	out.mesh = mesh
	out.material_override = material
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.visibility_range_end = REACH
	add_child(out)
	return out


func _at(s: float, off: float, lift := GROUND_Y) -> Vector3:
	var p: Vector2 = _graph.point_at(edge, s, off)
	return Vector3(p.x, _map.terrain_height(p.x, p.y) + lift, p.y)


## An x-axis along the road, for fence panels, barriers and the rails.
func _along(s: float, off: float, lift := GROUND_Y) -> Transform3D:
	var d: Vector2 = _graph.direction(edge, s)
	return Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), _at(s, off, lift))


## The barrier line angles in from the kerb, then follows the light curve in the lane.
static func barrier_off(s: float) -> float:
	return lerpf(4.02, 2.05, smoothstep(START, START + 10.0, s)) + 0.09 * sin(s * 0.22)


func _build_props(body: StaticBody3D) -> ArrayMesh:
	var st := Props._begin()
	var count := int((END - START - 1.2) / 1.78) + 1
	for i in count:
		var s := START + 0.65 + i * 1.78
		var a := _at(s - 0.6, barrier_off(s - 0.6))
		var b := _at(s + 0.6, barrier_off(s + 0.6))
		var d := b - a
		var xf := Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), (a + b) * 0.5)
		Props.water_barrier(st, xf, EdgeWorks.RED if i % 2 == 0 else EdgeWorks.WHITE)
		if body != null:
			var box := BoxShape3D.new()
			box.size = Vector3(1.35, 0.9, 0.68)
			var collider := CollisionShape3D.new()
			collider.shape = box
			collider.transform = xf.translated_local(Vector3.UP * 0.45)
			body.add_child(collider)
		if i < count - 1:
			var board := _along(s + 0.9, barrier_off(s + 0.9))
			_striped_board(st, board, i)
	# Pavement side. Faces around the site can be read from the two open lanes.
	for i in 10:
		EdgeWorks._fence(st, _along(28.5 + i * 3.1, 5.05, 0.20), Vector3.ZERO, 3.04, Color.TRANSPARENT)
	_site_signs(st)
	_yard(st)
	_old_rail(st)
	_paint(st)
	return st.commit()


func _striped_board(st: SurfaceTool, xf: Transform3D, i: int) -> void:
	Props._xbox(st, xf, Vector3(0, 0.04, 0), Vector3(0.40, 0.08, 0.46), EdgeWorks.FOOT)
	var tilt := deg_to_rad(79.0 if i == 14 else -15.0 if i == 4 else 0.0)
	var board := xf.rotated_local(Vector3.RIGHT, tilt)
	for j in 6:
		Props._xbox(st, board, Vector3(0, 0.08 + (j + 0.5) * 0.15, 0), Vector3(0.26, 0.15, 0.07),
				EdgeWorks.RED if j % 2 == 0 else EdgeWorks.WHITE)


func _site_signs(st: SurfaceTool) -> void:
	# The front of the no-entry disc faces the approach.
	# It stands on the kerb behind the barriers, clear of their blocks.
	var front := _along(27.6, 4.30).rotated_local(Vector3.UP, PI * 0.5)
	Props._xbox(st, front, Vector3(0, 0.95, 0), Vector3(0.07, 1.90, 0.07), EdgeWorks.POST)
	var c := Vector3(0, 2.05, -0.036)
	for i in 12:
		var a := Vector2.from_angle(TAU * i / 12.0)
		var b := Vector2.from_angle(TAU * (i + 1) / 12.0)
		var n := -front.basis.z
		Props.tri(st, front * c, front * (c + Vector3(a.x, a.y, 0) * 0.48),
				front * (c + Vector3(b.x, b.y, 0) * 0.48), n, EdgeWorks.RED)
		var face := c + Vector3(0, 0, -0.008)
		Props.tri(st, front * face, front * (face + Vector3(a.x, a.y, 0) * 0.34),
				front * (face + Vector3(b.x, b.y, 0) * 0.34), n, EdgeWorks.WHITE)
	Props._xbox(st, front, Vector3(0, 1.26, -0.05), Vector3(1.74, 0.60, 0.04), EdgeWorks.WHITE)
	var plate := ["EXCEPT", "WORKS"] if _en else ["NIE DOTYCZY", "BUDOWY"]
	for i in plate.size():
		_letters(st, front, plate[i], 1.51 - i * 0.26, -0.075, 0.024, EdgeWorks.INK)
	for s in [33.0, 38.0, 57.0]:
		var chevron := _along(s, 4.07).rotated_local(Vector3.UP, PI * 0.64)
		Props._xbox(st, chevron, Vector3(0, 0.52, 0), Vector3(0.07, 1.04, 0.07), EdgeWorks.POST)
		Props._xbox(st, chevron, Vector3(0, 1.14, 0), Vector3(0.90, 0.90, 0.07), EdgeWorks.RED)
		for side in [-1.0, 1.0]:
			# The tip is on the reader's left (+x): the open lanes.
			_flat_bar(st, chevron, Vector3(0.27, 1.14 - side * 0.04, -0.042),
					Vector3(-0.20, 1.14 + side * 0.30, -0.042), 0.17, EdgeWorks.WHITE)
	# In the reserve, where no tree or lamp stands before the words, turned to the approach.
	var board := _along(TRACK_END + 1.6, TRACK_OFF, 0.12).rotated_local(Vector3.UP, PI - 0.9)
	for x in [-1.5, 1.5]:
		Props._xbox(st, board, Vector3(x, 1.12, 0), Vector3(0.085, 2.24, 0.085), EdgeWorks.POST)
	Props._xbox(st, board, Vector3(0, 2.34, 0), Vector3(3.85, 1.58, 0.07), EdgeWorks.SIGN_YELLOW)
	_letters(st, board, "WORKS END:" if _en else "KONIEC PRAC:", 2.96, -0.04, 0.045, EdgeWorks.INK)
	_letters(st, board, "SPRING" if _en else "WIOSNA", 2.54, -0.04, 0.056, EdgeWorks.INK)
	for i in 3:
		var x := (i - 1) * 1.10
		var old := board.translated_local(Vector3(x, 0, 0))
		_letters(st, old, str(2023 + i), 2.05, -0.04, 0.027, EdgeWorks.INK)
		_flat_bar(st, old, Vector3(-0.36, 1.88, -0.055), Vector3(0.36, 2.00 - i * 0.04, -0.055), 0.05, EdgeWorks.RED)
	Props._xbox(st, board, Vector3(0, 1.70, -0.047), Vector3(1.10, 0.25, 0.012), Color("#f6da73"))
	_letters(st, board, "20??", 1.79, -0.058, 0.027, EdgeWorks.INK)


## A painted bar on a face that looks along -z.
func _flat_bar(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, width: float, ink: Color) -> void:
	var w := Vector3(a.y - b.y, b.x - a.x, 0).normalized() * width * 0.5
	Props.tri(st, xf * (a + w), xf * (a - w), xf * (b + w), -xf.basis.z, ink)
	Props.tri(st, xf * (b + w), xf * (a - w), xf * (b - w), -xf.basis.z, ink)


func _letters(st: SurfaceTool, xf: Transform3D, word: String, y: float, z: float, px: float, ink: Color) -> void:
	var width := PixelFont.width(word) * px
	var at := xf * Vector3(width * 0.5, y, z)
	PixelFont.add_quads(st, word, at, -xf.basis.x, Vector3.DOWN, px, ink, Models.FIXED)


func _yard(st: SurfaceTool) -> void:
	# The scene's moving arms use these chassis positions and the same heading.
	var yellow := _along(32.5, 6.60, 0.20).rotated_local(Vector3.UP, -PI * 0.5)
	var red := _along(56.0, 6.60, 0.20).rotated_local(Vector3.UP, -PI * 0.5)
	EdgeWorks.excavator_base(st, yellow, EdgeWorks.DIGGER, EdgeWorks.DIGGER_DARK)
	EdgeWorks.excavator_base(st, red, EdgeWorks.RED, Color("#9f2628"))
	var heap := _along(51.6, 6.66, 0.19)
	for i in 4:
		Props._xbox(st, heap.rotated_local(Vector3.UP, 0.12 * i), Vector3(0.06 * i, 0.22 + i * 0.38, 0),
				Vector3(3.5 - i * 0.82, 0.44, 2.3 - i * 0.55), SAND.darkened(0.03 * i))
	# The lane itself is dug up between its barriers and the kerb.
	for s in range(31, 60, 2):
		var pit := _along(s + 1.0, 3.62, 0.17)
		Props._xbox(st, pit, Vector3.ZERO, Vector3(2.06, 0.10, 1.55), SAND.darkened(0.05 + 0.03 * (s % 3)))
		Props._xbox(st, pit, Vector3(0, 0.045, 0.1), Vector3(2.06, 0.03, 0.95), EdgeWorks.EARTH)
	for i in 4:
		var slab := _along(63.0 + i * 0.82, 3.45)
		Props._xbox(st, slab, Vector3(0, 0.09, 0), Vector3(0.79, 0.18, 1.20), EdgeWorks.CONCRETE)


func _old_rail(st: SurfaceTool) -> void:
	for s in range(int(TRACK_START), int(TRACK_END), 2):
		var rail := _along(s + 1.0, TRACK_OFF, 0.15)
		Props._xbox(st, rail, Vector3.ZERO, Vector3(2.01, 0.10, 2.55), SAND.darkened(0.02 * (s % 5)))
		Props._xbox(st, rail, Vector3(0, 0.075, 0), Vector3(1.8, 0.035, 0.70), EdgeWorks.EARTH)
		for x in [-0.48, 0.45]:
			Props._xbox(st, rail, Vector3(x, 0.11, 0), Vector3(0.19, 0.13, 1.95), SLEEPER)
		if s < 37 or s >= 53:
			for z in [-0.72, 0.72]:
				Props._xbox(st, rail, Vector3(0, 0.22, z), Vector3(2.01, 0.10, 0.08), RUST)
				Props._xbox(st, rail, Vector3(0, 0.28, z), Vector3(2.01, 0.035, 0.12), RUST.lightened(0.22))
	var stack := _along(43.0, TRACK_OFF, 0.22)
	for i in 9:
		var z := (i % 3 - 1) * 0.24
		Props._xbox(st, stack, Vector3((i % 2) * 0.23, 0.16 + (i / 3) * 0.14, z),
				Vector3(4.7, 0.13, 0.13), RUST)


## The temporary yellow lines, in the props' material: a plain one goes olive by night.
func _paint(st: SurfaceTool) -> void:
	for i in range(20, 74):
		var s := float(i)
		# The temporary divider crosses the old white lane line while leaving both lanes usable.
		var a := -1.36 - 0.50 * smoothstep(19.0, 34.0, s) * (1.0 - smoothstep(62.0, 74.0, s))
		var b := -1.36 - 0.50 * smoothstep(19.0, 34.0, s + 1.0) * (1.0 - smoothstep(62.0, 74.0, s + 1.0))
		_stripe(st, _at(s, a, PAINT_Y), _at(s + 1.0, b, PAINT_Y), 0.16)
		if i < 69:
			_stripe(st, _at(s, barrier_off(s) - 0.47, PAINT_Y),
					_at(s + 1.0, barrier_off(s + 1.0) - 0.47, PAINT_Y), 0.18)


func _stripe(st: SurfaceTool, a: Vector3, b: Vector3, width: float) -> void:
	var d := b - a
	var w := Vector3(-d.z, 0, d.x).normalized() * width * 0.5
	Props.tri(st, a + w, a - w, b + w, Vector3.UP, PAINT)
	Props.tri(st, b + w, a - w, b - w, Vector3.UP, PAINT)
