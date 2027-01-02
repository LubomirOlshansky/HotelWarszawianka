extends RefCounted
## Shared street furniture geometry. All factories build a single fixture-shader surface.
## City placement and its light records are owned by MapBuilder.

const PlaceModels := preload("res://scripts/models.gd")
const CATALOGUE := "res://data/street_furniture.json"

const LAMP_HEAD := Color("#d9d4c3")
const LEGACY_LAMP_HEAD := Vector3(1.2, 6.85, 0)
const LANTERN_HEAD := Vector3(0, 4.38, 0)
const KP_HEAD := Vector3(0.62, 6.55, 0)
const BENT_ARM_HEAD := Vector3(1.2, 6.78, 0)
const PENDANT_HEAD := Vector3(1.2, 5.40, 0)
const CANDELABRA_PLINTH := 2.64
const CANDELABRA_ARMS := 8
const CANDELABRA_GLOW := Color("#55ad93")

const KP_GLASS := Color("#5f9a63")
const KP_GOLD := Color("#d9b35a")
const LED_SINGLE_HEAD := Vector3(1.6, 9.64, 0)
const LED_DOUBLE_HEAD := Vector3(2.2, 10.60, 0)
const LED_HEAD_SIZE := Vector3(0.84, 0.12, 0.36)
const STEEL := Color("#8a9097")
const FOOT := Color("#53585e")
const HOUSING := Color("#2b2e32")
const PENDANT_PAIR := [PENDANT_HEAD, Vector3(-PENDANT_HEAD.x, PENDANT_HEAD.y, 0)]
const LED_PAIR := [LED_DOUBLE_HEAD, Vector3(-LED_DOUBLE_HEAD.x, LED_DOUBLE_HEAD.y, 0)]
const STYLED_LAMP_HEADS := {
	"bent_arm": [BENT_ARM_HEAD],
	"single_pendant": [PENDANT_HEAD],
	"double_pendant": PENDANT_PAIR,
}

## All four quality tiers use the same geometry in PR 2.
static func make(kind: String, _quality: int = 0) -> ArrayMesh:
	match kind:
		"lamp.legacy": return lamp()
		"lamp.lantern": return lantern()
		"lamp.kp": return kp_lamp()
		"lamp.bent_arm": return bent_arm()
		"lamp.single_pendant": return single_pendant()
		"lamp.double_pendant": return double_pendant()
		"lamp.candelabra": return candelabra()
		"lamp.led.single": return led_single()
		"lamp.led.double": return led_double()
	return null


## Centres of the visible heads in model space, shared by resolved lamps and the specimen.
static func head_sockets(kind: String) -> Array[Vector3]:
	var heads: Array[Vector3] = []
	match kind:
		"lamp.legacy": heads.append(LEGACY_LAMP_HEAD)
		"lamp.lantern": heads.append(LANTERN_HEAD)
		"lamp.kp": heads.append(KP_HEAD)
		"lamp.bent_arm": heads.append(BENT_ARM_HEAD)
		"lamp.single_pendant": heads.append(PENDANT_HEAD)
		"lamp.double_pendant": heads.assign(PENDANT_PAIR)
		"lamp.candelabra":
			for arm in CANDELABRA_ARMS:
				heads.append(candelabra_head(arm))
		"lamp.led.single": heads.append(LED_SINGLE_HEAD)
		"lamp.led.double": heads.assign(LED_PAIR)
	return heads


static func catalogue() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOGUE))
	return parsed if parsed is Dictionary else {}


## Runtime tools check the catalogue against factory sockets. The Python gate checks the full schema.
static func validate_catalogue() -> PackedStringArray:
	var errors := PackedStringArray()
	var data := catalogue()
	if data.get("version") != 1 or data.get("face_scale") != 1.2 or not data.get("kinds") is Array:
		errors.append("expected catalogue version 1, face scale 1.2 and a kinds array")
		return errors
	var rows: Array = data["kinds"]
	if rows.is_empty():
		errors.append("catalogue has no kinds")
		return errors
	var seen := {}
	for row: Variant in rows:
		if not row is Dictionary or not row.get("id") is String or not row.get("heads") is Array:
			errors.append("expected a kind ID and heads array")
			continue
		var kind: String = row["id"]
		if seen.has(kind):
			errors.append("%s repeats a kind ID" % kind)
		seen[kind] = true
		if row.get("family") == "sign" and kind == "sign.d6" and row["heads"].is_empty():
			continue  # The Place factory is checked by check_furniture.gd.
		var sockets := head_sockets(kind)
		var heads: Array = row["heads"]
		if sockets.is_empty() or heads.size() != sockets.size():
			errors.append("%s has the wrong number of head sockets" % kind)
			continue
		for i in heads.size():
			if not heads[i] is Dictionary or not heads[i].get("local_m") is Array:
				errors.append("%s socket %d needs local_m" % [kind, i])
				continue
			var xyz: Array = heads[i]["local_m"]
			if xyz.size() != 3 or not _valid_socket(xyz, sockets[i]):
				errors.append("%s socket %d differs from the factory" % [kind, i])
	return errors


static func _valid_socket(xyz: Array, expected: Vector3) -> bool:
	for n: Variant in xyz:
		if (not n is float and not n is int) or not is_finite(float(n)):
			return false
	return Vector3(float(xyz[0]), float(xyz[1]), float(xyz[2])).is_equal_approx(expected)


static func fixture_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/fixture.gdshader")
	return material


## The pole is true size. The housing has the catalogue's 1.20 envelope scale.
static func led_single() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_led_foot(st)
	_led_tube(st, [
		Vector3(0, 0.4, 0), Vector3(0, 8.6, 0), Vector3(0.28, 9.19, 0),
		Vector3(0.82, 9.54, 0), LED_SINGLE_HEAD,
	], [0.09, 0.063, 0.060, 0.057, 0.055], 6)
	_led_head(st, LED_SINGLE_HEAD, 0.0)
	return _mark_head(st.commit())


## The boulevard specimen has a common stem and opposing shallow arms.
static func led_double() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_led_foot(st)
	_fixture_course(st, Vector3.ZERO, 0.4, 9.45, 0.10, 0.064, 4, STEEL, true)
	for side: float in [1.0, -1.0]:
		var head := LED_DOUBLE_HEAD * Vector3(side, 1, 1)
		_led_tube(st, [
			Vector3(0, 9.31, 0), Vector3(side * 0.47, 10.02, 0),
			Vector3(side * 1.20, 10.43, 0), head,
		], [0.060, 0.060, 0.057, 0.055], 4)
		var yaw := 0.0 if side > 0.0 else PI
		_led_head(st, head, yaw)
	return _mark_head(st.commit())


static func _led_foot(st: SurfaceTool) -> void:
	var radius := 0.15 * sqrt(2.0)
	_fixture_course(st, Vector3.ZERO, 0.0, 0.6, radius, radius * 0.85, 4, FOOT, true)
	_quad(st, fixture_rim(0, 4, radius, 0.0), fixture_rim(1, 4, radius, 0.0),
		fixture_rim(2, 4, radius, 0.0), fixture_rim(3, 4, radius, 0.0), Vector3.DOWN, FOOT)


## A continuous tube with shared cross sections through the bend. Its ends sit inside the
## foot or stem and housing. The last ring stays at its model size inside the housing.
static func _led_tube(st: SurfaceTool, points: Array[Vector3], radii: Array[float], sides: int) -> void:
	var previous := PackedVector3Array()
	for i in points.size():
		var tangent := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var across := Vector3(tangent.y, -tangent.x, 0)
		var ring := PackedVector3Array()
		for j in sides:
			var angle := TAU * (j + 0.5) / sides
			ring.append(points[i] + (across * cos(angle) + Vector3.BACK * sin(angle)) * radii[i])
		if i > 0:
			var centre := points[i - 1].lerp(points[i], 0.5)
			var first := Vector2(points[i - 1].x, points[i - 1].y)
			var last := Vector2(points[i].x, points[i].y) if i < points.size() - 1 else Vector2.ZERO
			for j in sides:
				var next := (j + 1) % sides
				var outward := ((previous[j] + previous[next] + ring[j] + ring[next]) * 0.25 - centre).normalized()
				_quad(st, previous[j], previous[next], ring[next], ring[j], outward, STEEL, first, last)
		previous = ring


static func _led_head(st: SurfaceTool, centre: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(5.0))
	var half := LED_HEAD_SIZE * 0.5
	var outline: Array[Vector2] = [
		Vector2(-1, -0.65), Vector2(0.68, -1), Vector2(1, -0.60),
		Vector2(1, 0.60), Vector2(0.68, 1), Vector2(-1, 0.65),
	]
	var top := PackedVector3Array()
	var bottom := PackedVector3Array()
	for p in outline:
		bottom.append(centre + basis * Vector3(p.x * half.x, -half.y, p.y * half.z))
		top.append(centre + basis * Vector3(p.x * half.x * 0.94, half.y, p.y * half.z * 0.86))
	for i in outline.size():
		var next := (i + 1) % outline.size()
		var normal := (top[i] - bottom[i]).cross(bottom[next] - bottom[i]).normalized()
		_quad(st, bottom[i], bottom[next], top[next], top[i], normal, HOUSING)
	for i in range(1, outline.size() - 1):
		_tri(st, top[0], top[i], top[i + 1], basis.y, HOUSING)
		_tri(st, bottom[0], bottom[i], bottom[i + 1], -basis.y, LAMP_HEAD)


static func lamp() -> ArrayMesh:
	var lamp := SurfaceTool.new()
	lamp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grey := Color("#43474c")
	_box(lamp, Vector3(0, 3.5, 0), Vector3(0.16, 7.0, 0.16), grey)
	_box(lamp, Vector3(0.6, 6.95, 0), Vector3(1.3, 0.1, 0.12), grey)
	_box(lamp, LEGACY_LAMP_HEAD, Vector3(0.55, 0.16, 0.3), LAMP_HEAD)
	return _mark_head(lamp.commit())


static func lantern() -> ArrayMesh:
	# The landmarks loop (street furniture): the Royal Route's and the Old Town's cast-iron
	# lantern, a dark green post with a fluted foot, a collar and a four-sided lantern under a
	# cap and finial. The pole stands on the spot; the lantern is LANTERN_HEAD up.
	var lantern := SurfaceTool.new()
	lantern.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#283029")
	_box(lantern, Vector3(0, 0.3, 0), Vector3(0.42, 0.6, 0.42), iron)
	_box(lantern, Vector3(0, 0.66, 0), Vector3(0.3, 0.12, 0.3), iron)
	_fixture_course(lantern, Vector3.ZERO, 0.70, 3.90, 0.079, 0.055, 6, iron)
	_box(lantern, Vector3(0, 3.92, 0), Vector3(0.3, 0.1, 0.3), iron)
	_box(lantern, Vector3(0, 4.0, 0), Vector3(0.24, 0.08, 0.24), iron)
	_box(lantern, LANTERN_HEAD, Vector3(0.44, 0.6, 0.44), LAMP_HEAD)
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_box(lantern, LANTERN_HEAD + Vector3(c.x * 0.22, 0, c.y * 0.22), Vector3(0.05, 0.62, 0.05), iron)
	_box(lantern, LANTERN_HEAD + Vector3(0, 0.34, 0), Vector3(0.58, 0.08, 0.58), iron)
	_box(lantern, LANTERN_HEAD + Vector3(0, 0.45, 0), Vector3(0.34, 0.14, 0.34), iron)
	_box(lantern, LANTERN_HEAD + Vector3(0, 0.62, 0), Vector3(0.06, 0.22, 0.06), iron)
	return _mark_head(lantern.commit())


## Keeps the existing mast origin, head height and red and green socket centres.
## All parts use the same vertex-colour material and occupy one surface.
static func traffic_signal() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#26282b")
	_fixture_course(st, Vector3.ZERO, 0.0, 3.6, 0.06, 0.06, 6, iron, true)
	_box(st, Vector3(0, 3.35, 0.112), Vector3(0.32, 1.0, 0.12), iron)
	_box(st, Vector3(0, 3.35, 0.253), Vector3(0.252, 0.92, 0.174), Color("#18191b"))
	var colours: Array[Color] = [Color("#c8432f"), Color("#d3a438"), Color("#4f9a52")]
	for i in colours.size():
		var centre := Vector3(0.0, 3.65 - i * 0.30, 0.35)
		for j in 6:
			var a := TAU * j / 6.0
			var b := TAU * (j + 1) / 6.0
			var p := Vector3(cos(a), sin(a), 0.0)
			var q := Vector3(cos(b), sin(b), 0.0)
			_tri(st, centre + Vector3.BACK * 0.008, centre + p * 0.079 + Vector3.FORWARD * 0.008, centre + q * 0.079 + Vector3.FORWARD * 0.008, Vector3.BACK, colours[i])
			if j < 3:
				var inner := (p + q).normalized()
				var visor := centre + Vector3.FORWARD * 0.012
				_quad(st, visor + p * 0.098, visor + q * 0.098,
						visor + q * 0.092 + Vector3.BACK * 0.086, visor + p * 0.092 + Vector3.BACK * 0.086, -inner, iron)
				_quad(st, visor + p * 0.098, visor + q * 0.098,
						visor + q * 0.092 + Vector3.BACK * 0.086, visor + p * 0.092 + Vector3.BACK * 0.086, inner, iron)
	return st.commit()


static func single_pendant() -> ArrayMesh:
	return _pendant(false)


static func double_pendant() -> ArrayMesh:
	return _pendant(true)


## `hidden`: the faces nobody sees, by normal, left out (a pile of one prop over 5,000 triangles a tile is
## drawn in four, map_builder.gd INSTANCE_SPLIT).
static func _box(st: SurfaceTool, centre: Vector3, size: Vector3, col: Color, hidden: Array[Vector3] = []) -> void:
	var h := size * 0.5
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sgn
			if n in hidden:
				continue
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = h[(axis + 1) % 3]
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = h[(axis + 2) % 3]
			var c := centre + n * h[axis]
			_quad(st, c - u - v, c + u - v, c + u + v, c - u + v, n, col)


static func candelabra() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Warm Radków sandstone plinth & fluted shaft with darker granite lower steps and patinated
	# verdigris-green iron crown + 8 tall cylindrical lanterns (ZTXz_h090/h135/h180, F's night photo).
	var step_stone := Color("#9d9074")
	var stone := Color("#c6b692")
	var shaft := Color("#cfc09d")
	var iron := Color("#2f5946")
	var o := Vector3.ZERO
	_fixture_course(st, o, -0.16, 0.20, CANDELABRA_PLINTH, CANDELABRA_PLINTH, 8, step_stone, true)
	_fixture_course(st, o, 0.20, 0.42, 2.34, 2.34, 8, step_stone, true)
	_fixture_course(st, o, 0.42, 0.68, 2.02, 1.98, 8, stone, true)
	_fixture_course(st, o, 0.68, 1.24, 1.70, 1.50, 8, stone, true)
	_fixture_course(st, o, 1.24, 3.25, 1.32, 0.98, 8, stone, true)
	_fixture_course(st, o, 3.25, 3.68, 0.88, 0.72, 8, step_stone, true)
	_fixture_course(st, o, 3.68, 14.55, 0.62, 0.43, 8, shaft)
	_fixture_course(st, o, 14.55, 15.05, 0.43, 0.64, 8, stone)
	_fixture_course(st, o, 15.05, 15.36, 0.64, 0.34, 8, iron)
	_fixture_course(st, o, 15.36, 18.95, 0.22, 0.025, 6, iron)
	for arm in CANDELABRA_ARMS:
		var head := candelabra_head(arm)
		var radial := Vector3(head.x, 0.0, head.z).normalized()
		var side := radial.cross(Vector3.UP)
		var points := [radial * 0.31 + Vector3.UP * 15.1,
			radial * 0.91 + Vector3.UP * 15.19, radial * 1.49 + Vector3.UP * 15.44,
			head - Vector3.UP * 0.56]
		for i in points.size() - 1:
			var a: Vector3 = points[i]
			var b: Vector3 = points[i + 1]
			var up := side.cross(b - a).normalized() * 0.070
			_quad(st, a - up, b - up, b + up, a + up, side, iron)
			_quad(st, a - up, b - up, b + up, a + up, -side, iron)
		_fixture_course(st, head, -0.54, -0.38, 0.11, 0.24, 6, iron)
		_fixture_course(st, head, -0.38, 0.40, 0.24, 0.29, 6, LAMP_HEAD)
		_fixture_course(st, head, 0.40, 0.66, 0.32, 0.045, 6, iron)
	return _mark_head(st.commit())


static func candelabra_head(arm: int) -> Vector3:
	return fixture_rim(arm, CANDELABRA_ARMS, 1.82, 16.45)


static func fixture_rim(i: int, sides: int, radius: float, y: float) -> Vector3:
	var angle := (float(i) + 0.5) * TAU / sides
	return Vector3(cos(angle) * radius, y, sin(angle) * radius)


static func _fixture_course(st: SurfaceTool, at: Vector3, y0: float, y1: float,
		r0: float, r1: float, sides: int, col: Color, cap := false, stretch := 1.0) -> void:
	var oval := Vector3(stretch, 1.0, 1.0)
	for i in sides:
		var a := at + fixture_rim(i, sides, r0, y0) * oval
		var b := at + fixture_rim(i + 1, sides, r0, y0) * oval
		var c := at + fixture_rim(i + 1, sides, r1, y1) * oval
		var d := at + fixture_rim(i, sides, r1, y1) * oval
		_quad(st, a, b, c, d, (d - a).cross(b - a).normalized(), col)
		if cap and i > 0 and i < sides - 1:
			_tri(st, at + fixture_rim(0, sides, r1, y1) * oval, c, d, Vector3.UP, col)


## A slender street pole with a curved arm and an oval head.
static func bent_arm() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#30363a")
	_fixture_course(st, Vector3.ZERO, 0.0, 0.28, 0.10, 0.076, 6, iron)
	_fixture_course(st, Vector3.ZERO, 0.28, 6.0, 0.076, 0.045, 6, iron)
	var arm: Array[Vector3] = [Vector3(0, 5.98, 0), Vector3(0.07, 6.34, 0),
		Vector3(0.25, 6.60, 0), Vector3(0.53, 6.76, 0), Vector3(0.84, 6.82, 0), BENT_ARM_HEAD]
	for i in arm.size() - 1:
		_strand(st, arm[i], arm[i + 1], 0.081, iron)
	_fixture_course(st, BENT_ARM_HEAD, -0.06, -0.03, 0.13, 0.16, 8, LAMP_HEAD, false, 2.0)
	_fixture_course(st, BENT_ARM_HEAD, -0.03, 0.10, 0.16, 0.12, 8, iron, true, 2.0)
	return _mark_head(st.commit())


## Black cast-iron post with one or two pendants on open scroll brackets.
static func _pendant(paired: bool) -> ArrayMesh:
	return _mark_head(_pendant_tool(paired).commit())


## The same cast iron fixture in a Place batch, with the head marked for Models.material().
static func add_place_pendant(st: SurfaceTool, xf: Transform3D) -> void:
	var arrays := _pendant_tool(false).commit_to_arrays()
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in uv.size():
		var part := PlaceModels.LIT_SIGN if colours[i].is_equal_approx(LAMP_HEAD) else PlaceModels.FIXED
		uv[i] = Vector2(part, 0.0)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	PlaceModels.append_arrays(st, arrays, xf)


static func _pendant_tool(paired: bool) -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#242a29")
	_fixture_course(st, Vector3.ZERO, 0.0, 0.20, 0.23, 0.22, 8, iron)
	_fixture_course(st, Vector3.ZERO, 0.20, 0.83, 0.22, 0.12, 8, iron)
	_fixture_course(st, Vector3.ZERO, 0.83, 4.97, 0.10, 0.064, 6, iron)
	_fixture_course(st, Vector3.ZERO, 4.97, 5.16, 0.106, 0.11, 8, iron)
	_fixture_course(st, Vector3.ZERO, 5.16, 6.05, 0.074, 0.045, 6, iron, true)
	for side: float in ([1.0, -1.0] if paired else [1.0]):
		var mirror := Vector3(side, 1, 1)
		var head := PENDANT_HEAD * mirror
		var arch: Array[Vector3] = [Vector3(0, 5.64, 0), Vector3(0.26, 5.93, 0), Vector3(0.65, 6.04, 0),
			Vector3(1.04, 5.92, 0), Vector3(1.20, 5.71, 0), Vector3(1.20, 5.60, 0)]
		var scroll: Array[Vector3] = [Vector3(0, 5.26, 0), Vector3(0.35, 5.31, 0), Vector3(0.61, 5.47, 0),
			Vector3(0.65, 5.67, 0), Vector3(0.53, 5.77, 0), Vector3(0.39, 5.71, 0), Vector3(0.41, 5.60, 0)]
		for i in arch.size() - 1:
			_strand(st, arch[i] * mirror, arch[i + 1] * mirror, 0.062, iron)
		for i in scroll.size() - 1:
			_strand(st, scroll[i] * mirror, scroll[i + 1] * mirror, 0.041, iron)
		_fixture_course(st, head, -0.22, -0.16, 0.09, 0.127, 6, iron)
		_fixture_course(st, head, -0.16, 0.15, 0.127, 0.184, 6, LAMP_HEAD)
		_fixture_course(st, head, 0.15, 0.26, 0.20, 0.08, 6, iron, true)
	return st


static func kp_lamp() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#262d28")
	# The post: a fluted foot, a collar, the shaft, a ring under the crozier.
	_box(st, Vector3(0, 0.35, 0), Vector3(0.46, 0.7, 0.46), iron)
	_box(st, Vector3(0, 0.78, 0), Vector3(0.32, 0.16, 0.32), iron)
	_box(st, Vector3(0, 3.7, 0), Vector3(0.14, 5.9, 0.14), iron)
	_box(st, Vector3(0, 2.2, 0), Vector3(0.22, 0.12, 0.22), iron)
	# The crozier: up, over and down to the hanging lamp.
	_box(st, Vector3(0.0, 6.85, 0), Vector3(0.1, 0.4, 0.1), iron)
	_box(st, Vector3(0.3, 7.05, 0), Vector3(0.62, 0.09, 0.09), iron)
	_box(st, Vector3(0.62, 6.88, 0), Vector3(0.08, 0.3, 0.08), iron)
	_box(st, KP_HEAD + Vector3(0, 0.2, 0), Vector3(0.42, 0.1, 0.42), iron)
	_box(st, KP_HEAD, Vector3(0.32, 0.34, 0.32), LAMP_HEAD)
	# The chandelier round the shaft, its drum centred 4.5 m up.
	var n := 10
	_box(st, Vector3(0, 5.42, 0), Vector3(0.22, 0.14, 0.22), KP_GOLD)
	for k in n:
		var a := TAU * (k + 0.5) / n
		var d := Vector3(cos(a), 0, sin(a))
		_strand(st, Vector3(0, 5.36, 0) + d * 0.1, Vector3(0, 4.8, 0) + d * 0.64, 0.05, KP_GOLD)
		_strand(st, Vector3(0, 3.9, 0) + d * 0.4, Vector3(0, 3.45, 0) + d * 0.12, 0.05, KP_GOLD)
	_drum(st, 0.68, 4.3, 4.78, n, KP_GLASS, KP_GOLD)
	_drum(st, 0.44, 3.9, 4.24, n, KP_GLASS, KP_GOLD)
	return mark_glow(st.commit(), [LAMP_HEAD], [KP_GLASS, KP_GOLD])


## A thin square strand from a to b (the chandelier's bead strings).
static func _strand(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP)
	if s.length() < 0.01:
		s = Vector3.RIGHT
	s = s.normalized() * w * 0.5
	var t := s.cross(d).normalized() * w * 0.5
	var c := [s + t, s - t, -s - t, -s + t]
	for i in 4:
		var p: Vector3 = c[i]
		var q: Vector3 = c[(i + 1) % 4]
		_quad(st, a + p, a + q, b + q, b + p, (p + q).normalized(), col)


## An open drum of `n` glass panels from y0 to y1 at radius r, both faces drawn (the glass is seen
## from inside across the street too), with a gold rim at top and bottom.
static func _drum(st: SurfaceTool, r: float, y0: float, y1: float, n: int, glass: Color, rim: Color) -> void:
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		var p := Vector3(cos(a0), 0, sin(a0)) * r
		var q := Vector3(cos(a1), 0, sin(a1)) * r
		var out := ((p + q) * 0.5).normalized()
		_quad(st, p + Vector3(0, y0, 0), q + Vector3(0, y0, 0), q + Vector3(0, y1, 0), p + Vector3(0, y1, 0), out, glass)
		_quad(st, p + Vector3(0, y0, 0), p + Vector3(0, y1, 0), q + Vector3(0, y1, 0), q + Vector3(0, y0, 0), -out, glass)
		for y in [y0, y1]:
			var rp := p * 1.06
			var rq := q * 1.06
			_quad(st, rp + Vector3(0, y - 0.03, 0), rq + Vector3(0, y - 0.03, 0), rq + Vector3(0, y + 0.03, 0),
					rp + Vector3(0, y + 0.03, 0), out, rim)



## Three seat slats, told apart by their shade, and two back slats with a 4 cm gap. The raked steel legs cradle both
## the seat and the back within the original 1.7 by 0.5 m footprint.
static func street_bench() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color("#9a6a3c")
	var black := Color("#2b2f33")
	var gap: Array[Vector3] = [Vector3.DOWN, Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
	_box(st, Vector3(0, 0.45, -0.166), Vector3(1.7, 0.07, 0.168), wood, [Vector3.DOWN, Vector3.BACK])
	_box(st, Vector3(0, 0.45, 0.0), Vector3(1.7, 0.07, 0.168), wood.darkened(0.12), gap)
	_box(st, Vector3(0, 0.45, 0.166), Vector3(1.7, 0.07, 0.168), wood, [Vector3.DOWN, Vector3.FORWARD])
	_box(st, Vector3(0, 0.71, 0.215), Vector3(1.7, 0.14, 0.07), wood.darkened(0.04), [Vector3.DOWN, Vector3.UP])
	_box(st, Vector3(0, 0.89, 0.215), Vector3(1.7, 0.14, 0.07), wood.darkened(0.04), [Vector3.DOWN])
	for x: float in [-0.74, 0.66]:
		_furniture_prism(st, [Vector3(x, 0, -0.09), Vector3(x, 0, 0.015),
				Vector3(x, 0.94, 0.246), Vector3(x, 0.94, 0.161), Vector3(x, 0.43, -0.065)],
				Vector3.RIGHT * 0.08, black, true)
	return st.commit()


## The poster band retains its white vertex colour for the column instance tint.
## The graphite foot, dividing straps and low cap are part of the same 10-sided mesh.
static func ad_column() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#2b2f33")
	_fixture_course(st, Vector3.ZERO, 0.0, 0.42, 0.66, 0.64, 10, iron)
	_fixture_course(st, Vector3.ZERO, 0.42, 0.50, 0.64, 0.67, 10, iron.lightened(0.08))
	_fixture_course(st, Vector3.ZERO, 0.50, 0.50, 0.67, 0.60, 10, iron)
	_fixture_course(st, Vector3.ZERO, 0.50, 2.90, 0.60, 0.60, 10, Color.WHITE)
	_fixture_course(st, Vector3.ZERO, 2.90, 2.90, 0.60, 0.70, 10, iron)
	_fixture_course(st, Vector3.ZERO, 2.90, 3.08, 0.70, 0.70, 10, iron)
	_fixture_course(st, Vector3.ZERO, 3.08, 3.25, 0.70, 0.33, 10, iron.lightened(0.06))
	_fixture_cap(st, Vector3.ZERO, 0.0, 0.66, 10, Vector3.DOWN, iron)
	_fixture_cap(st, Vector3.ZERO, 3.25, 0.33, 10, Vector3.UP, iron.lightened(0.06))
	for i in [0, 3, 7]:
		var angle: float = (i + 1) * TAU / 10.0
		var n := Vector3(cos(angle), 0, sin(angle))
		var u := n.cross(Vector3.UP) * 0.033
		var base := n * 0.554 + Vector3.UP * 0.525
		var top := base + Vector3.UP * 2.35
		# The outer face clears the joke-poster wrap at radius 0.615 m.
		_furniture_prism(st, [base - u, base + u, top + u, top - u], n * 0.089, iron)
	return st.commit()


## Warsaw's silver stop shelter. Keep the road at -z and the +x poster socket at its original
## dimensions so street placement, the collider and the overlaid art keep their anchors. `flag`: with the stop's pole.
static func shelter(poster: Array, flag := true) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var silver := Color("#b9bdbf")
	var red := Color("#b5202b")
	var frosted := Color("#cad8d8")
	var dark := Color("#2b2f33")
	var white := Color("#edede9")
	_box(st, Vector3(0, 2.49, 0.205), Vector3(4.28, 0.05, 1.69), Color("#b7c3c4"))
	var low := Vector3(0, 2.49, -0.61)
	var high := Vector3(0, 2.90, -0.85)
	var left := Vector3.LEFT * 2.125
	var right := Vector3.RIGHT * 2.125
	_furniture_prism(st, [low + left, low + right, high + right, high + left],
			Vector3(0, -0.025, -0.043), frosted)
	_box(st, Vector3(0, 2.905, -0.874), Vector3(4.25, 0.05, 0.052), red)
	for side: float in [-1.0, 1.0]:
		_shelter_portal(st, side * 2.085, silver)
		var dx := Vector3(side * 2.15, 0, 0)
		var lip := Vector3(0, 0.012, -0.018)
		var edge := Vector3(0, -0.037, -0.026)
		_furniture_prism(st, [low + dx + lip, high + dx + lip, high + dx + lip + edge, low + dx + lip + edge],
				Vector3(-side * 0.047, 0, 0), red)

	# The back glazing is suggested by its frame and bands, leaving a clear view through the stop.
	for y: float in [0.17, 2.30]:
		_box(st, Vector3(0, y, 0.935), Vector3(4.16, 0.075, 0.068), silver)
	_box(st, Vector3(0.57, 1.28, 0.935), Vector3(0.065, 2.34, 0.088), silver)
	for y: float in [0.74, 1.25]:
		_box(st, Vector3(-1.84, y, 0.923), Vector3(0.46, 0.055, 0.04), frosted)
		_box(st, Vector3(0.63, y, 0.923), Vector3(2.89, 0.055, 0.04), frosted)

	# The network map's case, unlit: one lit case a stop, as in the street.
	_box(st, Vector3(-1.23, 1.15, 0.925), Vector3(0.82, 1.90, 0.11), dark)
	_box(st, Vector3(-1.23, 1.23, 0.925), Vector3(0.70, 1.62, 0.16), Color("#dfe2dc"))
	_box(st, Vector3(-1.23, 1.90, 0.925), Vector3(0.70, 0.20, 0.21), Color("#2f5f8a"))
	_box(st, Vector3(2.08, 0.16, 0.1), Vector3(0.09, 0.32, 1.14), silver)
	_box(st, Vector3(2.08, 1.22, 0.1), Vector3(0.14, 1.9, 1.32), dark)
	_box(st, Vector3(2.08, 1.3, 0.1), Vector3(0.21, 1.6, 1.14), poster[0])
	_box(st, Vector3(2.08, 0.74, 0.1), Vector3(0.28, 0.44, 1.07), poster[2])
	_box(st, Vector3(2.08, 1.56, 0.1), Vector3(0.28, 0.52, 0.52), poster[1])
	_box(st, Vector3(2.08, 0.72, 0.1), Vector3(0.35, 0.1, 0.8), poster[1])

	for z: float in [0.48, 0.62, 0.76]:
		_box(st, Vector3(-0.30, 0.46, z), Vector3(2.4, 0.06, 0.10), Color("#9a6a3c"), [Vector3.DOWN])
	for x: float in [-1.3, 0.7]:
		_furniture_prism(st, [Vector3(x, 0.43, 0.46), Vector3(x, 0.43, 0.95), Vector3(x, 0.19, 0.95)],
				Vector3.RIGHT * 0.07, silver)
	_box(st, Vector3(-1.0, 2.41, -0.62), Vector3(1.36, 0.15, 0.05), white)
	_box(st, Vector3(-1.03, 2.41, -0.62), Vector3(0.87, 0.043, 0.10), dark)
	_box(st, Vector3(-1.56, 2.41, -0.62), Vector3(0.09, 0.08, 0.10), dark)
	if flag:
		_shelter_stop_flag(st, dark, white)
	return mark_glow(st.commit(), poster)


## Each end's slightly leaning post bends through three facets into the roof beam.
## The rails share mitred cross sections at the bends to keep the silver outside continuous.
static func _shelter_portal(st: SurfaceTool, x: float, colour: Color) -> void:
	var points: Array[Vector3] = [Vector3(x, 0, -0.63), Vector3(x, 2.19, -0.725),
			Vector3(x, 2.31, -0.695), Vector3(x, 2.40, -0.604), Vector3(x, 2.43, -0.48),
			Vector3(x, 2.43, 0.91), Vector3(x, 0, 0.95)]
	var rings: Array[PackedVector3Array] = []
	var width := Vector3.RIGHT * 0.055
	for i in points.size():
		var end := points.size() - 1
		var a := (points[maxi(i, 1)] - points[maxi(0, i - 1)]).normalized()
		var b := (points[mini(i + 1, end)] - points[mini(i, end - 1)]).normalized()
		var na := a.cross(Vector3.RIGHT).normalized()
		var nb := b.cross(Vector3.RIGHT).normalized()
		var mitre := (na + nb).normalized()
		var offset := mitre * (0.055 / mitre.dot(na))
		if i == 0 or i == end:
			offset = Vector3.BACK * signf(offset.z) * 0.055
		var p := points[i]
		rings.append(PackedVector3Array([p + width + offset, p + width - offset,
				p - width - offset, p - width + offset]))
	for i in rings.size() - 1:
		for k in 4:
			var j := (k + 1) % 4
			var a := rings[i][k]
			var b := rings[i][j]
			var c := rings[i + 1][j]
			var d := rings[i + 1][k]
			_quad(st, a, b, c, d, (c - a).cross(b - a).normalized(), colour)


## The street flag reads in both directions along the road. Its timetable is below it,
## on the same graphite pole at the existing kerbside anchor.
static func _shelter_stop_flag(st: SurfaceTool, dark: Color, white: Color) -> void:
	var pole := Vector3(-2.55, 0, -0.72)
	var blue := Color("#213b60")
	_fixture_course(st, pole, 0, 3.20, 0.053, 0.047, 8, dark)
	_fixture_cap(st, pole, 3.20, 0.047, 8, Vector3.UP, dark)
	_box(st, Vector3(-2.55, 2.90, -0.56), Vector3(0.05, 0.66, 0.90), blue)
	_box(st, Vector3(-2.55, 2.90, -0.56), Vector3(0.096, 0.55, 0.79), white)
	_box(st, Vector3(-2.55, 2.94, -0.56), Vector3(0.14, 0.22, 0.54), blue)
	for z: float in [-0.73, -0.39]:
		_box(st, Vector3(-2.55, 2.81, z), Vector3(0.188, 0.10, 0.11), blue)
	_box(st, Vector3(-2.55, 1.55, -0.62), Vector3(0.12, 0.62, 0.43), Color("#b9bdbf"))
	_box(st, Vector3(-2.55, 1.55, -0.62), Vector3(0.17, 0.51, 0.34), white)


## Cap a profile with the same perimeter as its fixture courses.
static func _fixture_cap(st: SurfaceTool, at: Vector3, y: float, radius: float, sides: int, normal: Vector3, colour: Color) -> void:
	var first := at + fixture_rim(0, sides, radius, y)
	for i in range(1, sides - 1):
		_tri(st, first, at + fixture_rim(i, sides, radius, y),
				at + fixture_rim(i + 1, sides, radius, y), normal, colour)


## A solid convex extrusion closes sloping plates and brackets without adding another surface.
## `on_ground`: its first edge stands on the ground, so that side is left out.
static func _furniture_prism(st: SurfaceTool, face: Array[Vector3], depth: Vector3, colour: Color, on_ground := false) -> void:
	var normal := (face[1] - face[0]).cross(face[2] - face[0]).normalized()
	var hand := 1.0 if normal.dot(depth) < 0.0 else -1.0
	normal *= hand
	for i in range(1, face.size() - 1):
		_tri(st, face[0], face[i], face[i + 1], normal, colour)
		_tri(st, face[0] + depth, face[i] + depth, face[i + 1] + depth, -normal, colour)
	for i in range(1 if on_ground else 0, face.size()):
		var a := face[i]
		var b := face[(i + 1) % face.size()]
		_quad(st, a, b, b + depth, a + depth, depth.cross(b - a).normalized() * hand, colour)

## Warsaw's street bin (F 2026-12-31: the old plain dark box did not read as a bin; the city's own steel type,
## from ZTM's order and street photos of Śródmieście): a pale steel box hung between two dark legs, a dark roof
## over it and an open slot under the roof, the same from both sides. x along its width.
static func litter_bin() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel := Color("#a3a9ab")
	var iron := Color("#484c52")  # RAL 7024
	var hole := Color("#17191b")
	for side: float in [-1.0, 1.0]:
		_box(st, Vector3(0.255 * side, 0.5, 0), Vector3(0.05, 1.0, 0.12), iron)
	_box(st, Vector3(0, 0.46, 0), Vector3(0.46, 0.62, 0.34), steel)
	_box(st, Vector3(0, 0.79, 0), Vector3(0.46, 0.04, 0.36), iron)  # the rim the bag hangs from
	_box(st, Vector3(0, 0.9, 0), Vector3(0.46, 0.18, 0.2), hole)
	# The roof: two slopes and their ends.
	var low := 0.98
	var high := 1.08
	for z: float in [-1.0, 1.0]:
		var a := Vector3(-0.3 * z, low, 0.23 * z)
		var b := Vector3(0.3 * z, low, 0.23 * z)
		var c := Vector3(0.3 * z, high, 0)
		var d := Vector3(-0.3 * z, high, 0)
		_quad(st, a, b, c, d, Vector3(0, 0.23, 0.1 * z).normalized(), iron)
		var e := Vector3(0.3 * z, low, -0.23 * z)
		_quad(st, b, e, c, c, Vector3(z, 0, 0), iron)
	_quad(st, Vector3(-0.3, low, -0.23), Vector3(0.3, low, -0.23), Vector3(0.3, low, 0.23), Vector3(-0.3, low, 0.23), Vector3.DOWN, iron)
	# The white pictogram plate, on both sides.
	for z: float in [-1.0, 1.0]:
		var p := Vector3(0, 0.6, 0.173 * z)
		var u := Vector3(0.065 * z, 0, 0)
		var v := Vector3(0, 0.065, 0)
		_quad(st, p - u - v, p + u - v, p + u + v, p - u + v, Vector3(0, 0, z), Color("#eef0ec"))
	return st.commit()


## Marks the lamp head's vertices (its colour) with UV.x = 1, so fixture.gdshader
## knows what glows.
static func _mark_head(mesh: ArrayMesh) -> ArrayMesh:
	return mark_glow(mesh, [LAMP_HEAD])


## Marks other fixture faces, including the shelter's posters.
## `own` parts glow in their own colour (UV.x = 2, fixture.gdshader), not the lamp's light: the
## Christmas chandeliers' green glass and gold beads.
static func mark_glow(mesh: ArrayMesh, glowing: Array, own: Array = []) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in colours.size():
		var lit := false
		for c: Color in glowing:
			lit = lit or colours[i].is_equal_approx(c)
		var self_lit := false
		for c: Color in own:
			self_lit = self_lit or colours[i].is_equal_approx(c)
		if self_lit or lit:
			uv[i] = Vector2(2.0 if self_lit else 1.0, 1.0)
		elif uv[i].y != -2.0:
			uv[i] = Vector2(-1.0, -1.0)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3, colour: Color, first_axis := Vector2.ZERO, last_axis := Vector2.ZERO) -> void:
	_tri(st, a, b, c, normal, colour, first_axis, first_axis, last_axis)
	_tri(st, a, c, d, normal, colour, first_axis, last_axis, last_axis)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		normal: Vector3, colour: Color, a_axis := Vector2.ZERO, b_axis := Vector2.ZERO, c_axis := Vector2.ZERO) -> void:
	# Godot's front faces wind clockwise.
	if (b - a).cross(c - a).dot(normal) > 0.0:
		var swap := b
		b = c
		c = swap
		var axis := b_axis
		b_axis = c_axis
		c_axis = axis
	st.set_color(colour)
	st.set_normal(normal)
	st.set_uv(Vector2(-1, -1 if a_axis == Vector2.ZERO else -2))
	st.set_uv2(a_axis)
	st.add_vertex(a)
	st.set_uv(Vector2(-1, -1 if b_axis == Vector2.ZERO else -2))
	st.set_uv2(b_axis)
	st.add_vertex(b)
	st.set_uv(Vector2(-1, -1 if c_axis == Vector2.ZERO else -2))
	st.set_uv2(c_axis)
	st.add_vertex(c)
