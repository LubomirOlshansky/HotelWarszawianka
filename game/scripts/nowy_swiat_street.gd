extends "res://scripts/place.gd"
## Drive-through dressing surveyed along Nowy Świat, Foksal and Chmielna.
## [x, z, yaw] rows are grouped by street face or yard. Tubs add a flower number,
## and café sets add an unlettered canvas colour and the side of their planter.

const Props := preload("res://scripts/props.gd")
const Furniture := preload("res://scripts/furniture_models.gd")
const DATA := "res://data/places/nowy_swiat_street.json"
const CELL := preload("res://scripts/map_builder.gd").INSTANCE_CELL
const IRON := Color("#292d30")
const BIN_SIDES := 12
const RIM := Color("#424344")
const LEAF := Color("#466049")
## The kinds a car must not drive through: the walls of each, as drawn below (width, height, depth).
const SOLIDS := {"kiosk": Vector3(2.18, 2.36, 1.76), "shed": Vector3(1.65, 1.86, 2.10), "garage": Vector3(2.60, 2.06, 4.40)}
const FLOWERS := [Color("#a75a66"), Color("#c29b57"), Color("#e0d4af"), Color("#907795"), Color("#bc6d61")]
const BUSH_RING := [Vector2(-1, -0.56), Vector2(-0.56, -1), Vector2(0.56, -1), Vector2(1, -0.56),
	Vector2(1, 0.56), Vector2(0.56, 1), Vector2(-0.56, 1), Vector2(-1, 0.56)]

var _solids: StaticBody3D


func build() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not data is Dictionary:
		push_error("Nowy Świat street dressing data is unreadable")
		return
	_solids = StaticBody3D.new()
	_solids.name = "NowySwiatSolids"
	_solids.set_meta(&"solid", &"prop")  # the city objects plan's solid class (solidity.gd)
	var fixed := {}
	for part: Dictionary in data["parts"]:
		_dress(fixed, part.get("fixed", {}))
		var cafes: Dictionary = part.get("summer", {}).get("cafe", {})
		for garden: String in cafes:
			var summer := {}
			_dress(summer, {"cafe": {garden: cafes[garden]}})
			for cell: Vector2i in summer:
				pour_summer(summer[cell], true, "NowySwiatCafes", (Vector2(cell) + Vector2.ONE * 0.5) * CELL)
		for court: Array in part.get("courts", [part["court"]] if part.has("court") else []):
			_court(_batch(fixed, _point(court[0])), court)
	for cell: Vector2i in fixed:
		pour(fixed[cell], true, "NowySwiatStreet", (Vector2(cell) + Vector2.ONE * 0.5) * CELL)
	part(_solids)


func _batch(batches: Dictionary, p: Vector2) -> SurfaceTool:
	var cell := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	if not batches.has(cell):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[cell] = st
	return batches[cell]


func _dress(batches: Dictionary, kinds: Dictionary) -> void:
	for kind: String in kinds:
		for group: Array in kinds[kind].values():
			for row: Array in group:
				var p := _point(row)
				var xf := Transform3D(Basis(Vector3.UP, float(row[2])), _ground(p, 0.04))
				_prop(_batch(batches, p), kind, xf, row)
				if SOLIDS.has(kind):
					_solid(xf, SOLIDS[kind])


func _solid(xf: Transform3D, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = xf.translated_local(Vector3.UP * size.y * 0.5)
	_solids.add_child(shape)


func _prop(st: SurfaceTool, kind: String, xf: Transform3D, row: Array) -> void:
	match kind:
		"tub": _tub(st, xf, int(row[3]))
		"lamp": Furniture.add_place_pendant(st, xf)
		"bollard": Props.add_ball_top_bollard(st, xf)
		"bench": _bench(st, xf)
		"bin": _bin(st, xf, false)
		"wheelie": _bin(st, xf, true)
		"rack": _rack(st, xf)
		"column": Props.add_plain_ad_column(st, xf)
		"kiosk": _kiosk(st, xf, Color(row[3]) if row.size() > 3 else IRON)
		"shed":
			_box(st, xf, Vector3(0, 0.93, 0), Vector3(1.65, 1.86, 2.10), Color("#dedbd2"))
			_box(st, xf, Vector3(0, 1.92, 0), Vector3(1.75, 0.12, 2.20), Color("#babab3"))
		"grate": _grate(st, xf)
		"garage": _garage(st, xf)
		"cafe":
			Props.add_square_cafe(st, xf, Color(row[3]))
			if int(row[4]) != 0:
				var edge := xf.translated_local(Vector3(0.0, 0.0, 1.13 * float(row[4])))
				_box(st, edge, Vector3(0, 0.19, 0), Vector3(1.3, 0.38, 0.27), RIM)
				_box(st, edge, Vector3(0, 0.42, 0), Vector3(1.22, 0.23, 0.21), LEAF)
		_: push_error("Unknown Nowy Świat street prop %s" % kind)


func _tub(st: SurfaceTool, xf: Transform3D, flower: int) -> void:
	# 1.0 m top against the roughly 0.8 m square in the street photos.
	_box(st, xf, Vector3(0, 0.24, 0), Vector3(0.90, 0.48, 0.90), IRON)
	_box(st, xf, Vector3(0, 0.48, 0), Vector3(1.0, 0.09, 1.0), RIM)
	var cap := xf * Vector3(0, 1.11, 0)
	for i in BUSH_RING.size():
		var a: Vector2 = BUSH_RING[i]
		var b: Vector2 = BUSH_RING[(i + 1) % BUSH_RING.size()]
		var low_a := xf * Vector3(a.x * 0.35, 0.51, a.y * 0.35)
		var low_b := xf * Vector3(b.x * 0.35, 0.51, b.y * 0.35)
		var high_a := xf * Vector3(a.x * 0.43, 0.89, a.y * 0.43)
		var high_b := xf * Vector3(b.x * 0.43, 0.89, b.y * 0.43)
		var normal := (high_a - low_a).cross(low_b - low_a).normalized()
		var col := LEAF.lightened(0.03 * float(i % 3))
		Props.tri(st, low_a, low_b, high_b, normal, col)
		Props.tri(st, low_a, high_b, high_a, normal, col)
		Props.tri(st, high_a, high_b, cap, (cap - high_a).cross(high_b - high_a).normalized(), col.lightened(0.06))
	if flower > 0:
		var col: Color = FLOWERS[(flower - 1) % FLOWERS.size()]
		for at: Vector3 in [Vector3(-0.21, 1.03, 0.14), Vector3(0.17, 1.04, -0.15), Vector3(0.06, 1.13, 0.02)]:
			_box(st, xf, at, Vector3(0.13, 0.07, 0.13), col)


func _bench(st: SurfaceTool, xf: Transform3D) -> void:
	var wood := Color("#766153")
	_box(st, xf, Vector3(0, 0.45, 0), Vector3(1.8, 0.10, 0.44), wood)
	_box(st, xf, Vector3(0, 0.78, 0.24), Vector3(1.8, 0.30, 0.055), wood)
	for x: float in [-0.74, 0.74]:
		_box(st, xf, Vector3(x, 0.20, 0.063), Vector3(0.075, 0.40, 0.42), IRON)
		_box(st, xf, Vector3(x, 0.55, 0.287), Vector3(0.075, 0.67, 0.045), IRON)


func _bin(st: SurfaceTool, xf: Transform3D, wheelie: bool) -> void:
	if wheelie:
		var size := Vector3(0.58, 0.96, 0.67)
		var col := Color("#49554a")
		_box(st, xf, Vector3.UP * (size.y + 0.05) * 0.5, size - Vector3(0, 0.05, 0), col)  # the wheels touch the ground
		_box(st, xf, Vector3.UP * size.y, Vector3(size.x + 0.10, 0.07, size.z + 0.10), col.lightened(0.10))
		for x: float in [-0.235, 0.235]:
			_box(st, xf, Vector3(x, 0.08, 0.27), Vector3(0.13, 0.16, 0.13), IRON)
		return
	# The street's own round bin of steel slats (street photos, 2023 and 2026): the slats by turns lighter and darker,
	# a pale rim, a black mouth.
	for i in BIN_SIDES:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / BIN_SIDES)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / BIN_SIDES)
		var out := (xf.basis * (a + b)).normalized()
		var slat := IRON.lightened(0.22 if i % 2 == 0 else 0.04)
		_side(st, xf, a * 0.25, b * 0.25, 0.0, 0.86, out, slat)
		_side(st, xf, a * 0.28, b * 0.28, 0.86, 0.92, out, RIM.lightened(0.25))
		for ring: Array in [[0.0, 0.17, Color("#111314")], [0.17, 0.28, RIM.lightened(0.25)]]:
			var up := Vector3.UP * 0.92
			Props.tri(st, xf * (a * ring[0] + up), xf * (a * ring[1] + up), xf * (b * ring[1] + up), xf.basis.y, ring[2])
			if ring[0] > 0.0:
				Props.tri(st, xf * (a * ring[0] + up), xf * (b * ring[1] + up), xf * (b * ring[0] + up), xf.basis.y, ring[2])


## One upright side between a and b, from y0 to y1.
func _side(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, y0: float, y1: float, out: Vector3, col: Color) -> void:
	Props.tri(st, xf * (a + Vector3.UP * y0), xf * (b + Vector3.UP * y0), xf * (b + Vector3.UP * y1), out, col)
	Props.tri(st, xf * (a + Vector3.UP * y0), xf * (b + Vector3.UP * y1), xf * (a + Vector3.UP * y1), out, col)


func _rack(st: SurfaceTool, xf: Transform3D) -> void:
	for x: float in [-0.62, 0.0, 0.62]:
		for z: float in [-0.28, 0.28]:
			_box(st, xf, Vector3(x, 0.38, z), Vector3(0.05, 0.76, 0.05), IRON)
		_box(st, xf, Vector3(x, 0.76, 0), Vector3(0.05, 0.05, 0.60), IRON)


func _grate(st: SurfaceTool, xf: Transform3D) -> void:
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(0.63 * side, 0.0, 0), Vector3(0.08, 0.025, 1.34), IRON)
		_box(st, xf, Vector3(0, 0.0, 0.63 * side), Vector3(1.18, 0.025, 0.08), IRON)
		for i in range(-4, 5):
			var z := i * 0.13
			_box(st, xf, Vector3(0.385 * side, 0.0, z), Vector3(0.41, 0.018, 0.05), RIM)


func _kiosk(st: SurfaceTool, xf: Transform3D, roof: Color) -> void:
	var body := Color("#626b66")
	var glass := Color("#647375")
	_box(st, xf, Vector3(0, 1.18, 0), Vector3(2.18, 2.36, 1.76), body)
	_box(st, xf, Vector3(0, 2.46, 0), Vector3(2.36, 0.24, 1.94), roof)
	_box(st, xf, Vector3(0, 1.54, -0.91), Vector3(1.9, 0.86, 0.025), glass)
	_box(st, xf, Vector3(1.123, 1.54, -0.09), Vector3(0.025, 0.86, 1.23), glass.darkened(0.13))
	_box(st, xf, Vector3(0, 1.07, -0.93), Vector3(2.03, 0.10, 0.16), RIM)
	_box(st, xf, Vector3(0, 1.54, -0.94), Vector3(0.045, 0.86, 0.04), IRON)


func _garage(st: SurfaceTool, xf: Transform3D) -> void:
	var green := Color("#526756")
	_box(st, xf, Vector3(0, 1.03, 0), Vector3(2.60, 2.06, 4.40), green)
	_box(st, xf, Vector3(0, 2.10, 0), Vector3(2.68, 0.10, 4.50), green.darkened(0.12))
	_box(st, xf, Vector3(0, 1.00, -2.21), Vector3(2.4, 1.92, 0.035), green.darkened(0.08))
	for i in 9:
		_box(st, xf, Vector3(-1.12 + i * 0.28, 1.0, -2.24), Vector3(0.028, 1.80, 0.04), green.lightened(0.13))
	_box(st, xf, Vector3(0.10, 0.93, -2.27), Vector3(0.13, 0.045, 0.05), IRON)


func _court(st: SurfaceTool, row: Array) -> void:
	var a := _point(row[0])
	var b := _point(row[1])
	var c := _point(row[2])
	var d := _point(row[3])
	for i in row.size():
		_paint(st, _point(row[i]), _point(row[(i + 1) % row.size()]))
	_paint(st, (a + d) * 0.5, (b + c) * 0.5)
	var mid := (a + b + c + d) * 0.25
	for i in 20:
		_paint(st, mid + Vector2.from_angle(TAU * i / 20.0) * 1.8,
				mid + Vector2.from_angle(TAU * (i + 1) / 20.0) * 1.8)


func _paint(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b)))
	var side := (b - a).orthogonal().normalized() * 0.055
	var white := Color("#e5e2d8")
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var u := _ground(p - side, 0.056)
		var v := _ground(p + side, 0.056)
		var w := _ground(q + side, 0.056)
		var x := _ground(q - side, 0.056)
		Props.tri(st, u, v, w, Vector3.UP, white)
		Props.tri(st, u, w, x, Vector3.UP, white)


func _ground(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y)


static func _point(row: Array) -> Vector2:
	return Vector2(float(row[0]), float(row[1]))


static func _box(st: SurfaceTool, xf: Transform3D, at: Vector3, size: Vector3, col: Color) -> void:
	Props.obox(st, xf * at, xf.basis, size, col)
