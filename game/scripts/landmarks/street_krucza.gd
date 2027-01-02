extends "res://scripts/landmarks/shared.gd"
## Krucza 24/26 and the cream Hoża corner. Metres run left to right as seen from each street.
## The profiled shell and measured GroundKit openings are already in the shared surface.

const KR_GROUND := preload("res://scripts/ground_kit.gd")
const KR_PROPS := preload("res://scripts/props.gd")
const KR_OFFICE_CORNER := Vector2(-374.1, 764.8)
const KR_OFFICE_END := Vector2(-354.2, 828.3)
const KR_OFFICE_RETURN := Vector2(-358.9, 760.1)
const KR_OFFICE_GABLE := Vector2(-339.1, 823.5)
const KR_BLOCK_CORNER := Vector2(-405.4, 775.6)
const KR_BLOCK_END := Vector2(-392.8, 815.0)
const KR_BLOCK_GABLE := Vector2(-405.7, 819.0)
const KR_BLOCK_RETURN := Vector2(-451.4, 791.2)
const KR_BLACK := Color("#232225")
const KR_IRON := Color("#5a5d5e")
const KR_STONE := Color("#e5ded1")
const KR_CONCRETE := Color("#ece2ce")
const KR_CREAM := Color("#f2ece0")
const KR_SOFFIT := Color("#4e4a47")
const KR_GREEN := Color("#397c45")
const KR_WHITE := Color("#e5e3d8")
const KR_BLUE := Color("#275488")


## Terrain under both feet of a prop, or alongside a ramp.
func _kru_ground(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.ground_height(p.x, p.y)


## A mesh letter board on a box, legible in either approach through its visible depth.
func _kru_board(u: float, y: float, half: float, height: float, back: float, front: float,
		word: String, paint: Color, ink: Color, letters: float) -> void:
	_kbox(u - half, u + half, back, front, y, y + height, paint)
	kit_face(front - 0.008)
	kit_letters(word.to_upper(), u, y + (height - letters) * 0.5, letters, ink)
	kit_face(0.0)


## Copy the surveyed openings for just this wall, with their resolved ground and joinery heights.
func _kru_openings(site: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for rec: Dictionary in fp_openings:
		var face: PackedVector2Array = rec["face"]
		if rec["site"] == site["key"] and face[0].distance_to(_o) < 0.12 \
				and face[1].distance_to(_w(_front_w, 0.0)) < 0.12:
			rows.append(rec)
	return rows


## Near-black day glass sits behind the displays. A night-only wash retains the
## gold backing's two levels of emission.
func _kru_showroom(unit: Dictionary, record: Dictionary) -> void:
	var span: Vector2 = record["u"]
	var g: float = record["threshold"]
	var head: float = record["head"]
	var u := (span.x + span.y) * 0.5
	var width := span.y - span.x
	var display: String = unit["display"]
	var gold := Color("#9b7951") if display == "sofa" else Color("#ac8858")
	_kquad(span.x, span.y, g + 0.065, head, -0.234, Color("#241e1b"))
	_kquad(span.x, span.y, g + 0.065, g + 1.20, -0.201, _kru_showroom_glow(gold.darkened(0.24)), M_NIGHT_LAMP)
	_kquad(span.x, span.y, g + 1.20, head, -0.201, _kru_showroom_glow(gold), M_NIGHT_LAMP)
	_kquad(span.x, span.y, head, _g + 4.10, 0.047, Color("#39322e"))
	if display == "sofa":
		_kru_display_sofa(u, g, minf(1.04, width * 0.42))
	else:
		_kru_display_lamp(u - width * 0.27, head - 0.82, head, true)
		match display:
			"mirror":
				_kru_display_mirror(u + width * 0.08, g + 1.85)
			"painting":
				_kru_display_painting(u + width * 0.08, g + 1.34)
			"chair":
				_kru_display_chair(u + width * 0.13, g)
		if width > 3.8:
			_kru_display_lamp(u + width * 0.34, g + 1.76, g + 0.09, false)
		if unit.has("extra_display"):
			_kru_display_chair(u - width * 0.24, g)
	# One or two slim uprights catch the street light in front of the furnishings.
	var divisions := 3 if width >= 4.40 else 2
	for j in range(1, divisions):
		var x := lerpf(span.x, span.y, float(j) / divisions)
		_kbox(x - 0.032, x + 0.032, -0.064, 0.021, g + 0.063, head, Color("#60574a"))
	_kquad(span.x + 0.16, span.x + 0.225, g + 1.03, head - 0.11, -0.009, Color("#8d8675"))


## Match the former stone emission in the night-only lamp shader mode.
func _kru_showroom_glow(gold: Color) -> Color:
	var linear := gold.srgb_to_linear()
	var energy := 0.55 / 2.4
	return Color(linear.r * energy, linear.g * energy * 0.80, linear.b * energy * 0.56).linear_to_srgb()


## Only every third bay gets the broad pale upholstery from the reference.
func _kru_display_sofa(u: float, g: float, half: float) -> void:
	var sofa := Color("#d3c8b5")
	_kbox(u - half, u + half, -0.19, -0.039, g + 0.19, g + 0.56, sofa, M_STONE_LIT)
	_kquad(u - half + 0.08, u + half - 0.08, g + 0.56, g + 1.00, -0.106, sofa.lightened(0.10), M_STONE_LIT)
	for side: float in [-1.0, 1.0]:
		var x := u + side * (half - 0.11)
		_kquad(x - 0.043, x + 0.043, g + 0.06, g + 0.19, -0.058, KR_BLACK)
		_kbox(x - 0.11, x + 0.11, -0.18, -0.024, g + 0.55, g + 0.77, sofa.darkened(0.12), M_STONE_LIT)


## The showroom's lamps glow in the building material. The silhouette is lit from within.
func _kru_display_lamp(u: float, y: float, stem_end: float, pendant: bool) -> void:
	var metal := Color("#5b4b37")
	_kquad(u - 0.026, u + 0.026, minf(y, stem_end), maxf(y, stem_end), -0.125, metal)
	var half := 0.29 if pendant else 0.23
	_ktri(u - half, y, u + half, y, u, y + 0.32, -0.092, Color("#d7ac72"), M_STONE_LIT)
	_kquad(u - half * 0.91, u + half * 0.91, y - 0.04, y, -0.064, Color("#f0c992"), M_LAMP)


## An octagonal gold frame and a muted silver reflection.
func _kru_display_mirror(u: float, y: float) -> void:
	for i in 8:
		var t := TAU * i / 8.0
		var next := TAU * (i + 1) / 8.0
		var a := Vector2(cos(t), sin(t))
		var b := Vector2(cos(next), sin(next))
		_ktri(u, y, u + a.x * 0.60, y + a.y * 0.60, u + b.x * 0.60, y + b.y * 0.60,
				-0.168, Color("#c2a16d"), M_STONE_LIT)
		_ktri(u, y, u + a.x * 0.51, y + a.y * 0.51, u + b.x * 0.51, y + b.y * 0.51,
				-0.140, Color("#b9bfbb").darkened(0.040 * (i % 4)), M_STONE_LIT)


## The large abstract print stays legible as three colour fields from the lane.
func _kru_display_painting(u: float, y: float) -> void:
	_kquad(u - 0.74, u + 0.74, y, y + 1.02, -0.176, Color("#594932"))
	_kquad(u - 0.66, u + 0.66, y + 0.08, y + 0.94, -0.144, Color("#d2b080"), M_STONE_LIT)
	_ktri(u - 0.66, y + 0.08, u + 0.39, y + 0.08, u - 0.21, y + 0.85, -0.116, Color("#8c5752"), M_STONE_LIT)
	_ktri(u - 0.02, y + 0.08, u + 0.66, y + 0.08, u + 0.45, y + 0.59, -0.088, Color("#617365"), M_STONE_LIT)


## A tall reading chair, with the seat and dark legs separated from the backing.
func _kru_display_chair(u: float, y: float) -> void:
	var cloth := Color("#9c9a7f")
	_kquad(u - 0.35, u + 0.35, y + 0.50, y + 1.30, -0.127, cloth, M_STONE_LIT)
	_kbox(u - 0.43, u + 0.43, -0.17, -0.035, y + 0.39, y + 0.53, cloth.lightened(0.16), M_STONE_LIT)
	for x: float in [u - 0.34, u + 0.34]:
		_kquad(x - 0.045, x + 0.045, y + 0.067, y + 0.39, -0.057, Color("#4d4134"))


## A continuous canopy with a sloping top and soffit. Letter baselines share the fascia.
func _kru_canopy(span: Vector2, units: Array, top: float, depth: float, letters := 0.30,
		ink := KR_WHITE, mode := M_STONE) -> void:
	var paint := Color("#1e1f22")
	var lip := 0.45
	var rear := top + 0.15
	var back := -0.027
	var normal := Vector3(_b.x, depth / 0.15, _b.y).normalized()
	_kquad(span.x, span.y, top - lip, top, depth, paint)
	_fp_deck(span.x, span.y, back, depth, rear, paint, normal, top)
	_fp_deck(span.x, span.y, back, depth, rear - lip, paint.darkened(0.38), -normal, top - lip)
	for side: float in [-1.0, 1.0]:
		var x := span.x if side < 0.0 else span.y
		_quad(_fp_point(x, back, rear - lip), _fp_point(x, depth, top - lip),
				_fp_point(x, depth, top), _fp_point(x, back, rear), Vector3(_a.x, 0, _a.y) * side, paint)
	kit_face(depth - 0.008)
	for unit: Dictionary in units:
		kit_letters(str(unit["name"]).to_upper(), float(unit["at"]), top - (lip + letters) * 0.5, letters, ink, mode)
	kit_face(0.0)
	_collide_proud(span.x, span.y, depth, top - lip, rear)


## Glazed lobby below the third window group, with a green directory at each side.
func _kru_office_entry(unit: Dictionary, record: Dictionary) -> void:
	var span: Vector2 = record["u"]
	var g: float = record["threshold"]
	var head: float = record["head"]
	var metal := Color("#59493b")
	var centre := (span.x + span.y) * 0.5
	_kquad(span.x, span.y, g + 0.11, head, -1.07, metal)
	for j in 4:
		var left := lerpf(span.x, span.y, j * 0.25)
		var right := lerpf(span.x, span.y, (j + 1) * 0.25)
		var glass := Color("#3f4943").lightened(0.023 * (j % 2))
		_kquad(left + 0.07, right - 0.07, g + 0.19, head - 0.09, -1.039, glass)
		_kquad(left + 0.07, right - 0.07, g + 0.19, head - 0.09, -1.008,
				_kru_showroom_glow(Color("#b38c5c")), M_NIGHT_LAMP)
	for x: float in [centre - 0.17, centre + 0.12]:
		_kquad(x, x + 0.055, g + 0.99, g + 1.41, -0.973, Color("#b49c76"))
	for x: float in unit["directories"]:
		var y := _kru_ground(x, 0.35)
		_kbox(x - 0.35, x + 0.35, 0.0, 0.18, y + 0.025, y + 3.225, Color("#739363"))
		for line in 6:
			var row := y + 0.64 + line * 0.36
			_kquad(x - 0.28, x + 0.28 - (line % 3) * 0.07, row, row + 0.046, 0.209, Color("#ececdf"))


## Krucza and both returns share the same floor heights and cornice.
func _build_krucza_showrooms(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var facades: Array = look["facades"]
	var starts: Array[Vector2] = [KR_OFFICE_CORNER, KR_OFFICE_RETURN, KR_OFFICE_END]
	var ends: Array[Vector2] = [KR_OFFICE_END, KR_OFFICE_CORNER, KR_OFFICE_GABLE]
	for i in starts.size():
		var width := kit_front(starts[i], ends[i])
		var profile: Dictionary = facades[i]
		var records := _kru_openings(site)
		var units: Array = profile["ground_row"]["units"]
		var first := _g + float(profile["ground"])
		var floor_h: float = profile["floor"]
		var cornice := first + 5.0 * floor_h - 0.16
		kit_ledge(0.05, width - 0.05, cornice, 0.28, Color("#d8c6a0"), 0.47)
		var axes: Array = (profile["office_axes"] as Array).map(func(at: float) -> float: return at * width)
		if i == 1:
			_kru_office_lights(axes, first, floor_h, profile["office_lights"])
		else:
			_kru_office_bands(axes, first, floor_h, profile["office_lights"])
		if i == 2:
			_kru_office_south(records, units[0], first + 5.0 * floor_h, floor_h)
			continue
		for j in mini(units.size(), records.size()):
			var unit: Dictionary = units[j]
			var record: Dictionary = records[j]
			if unit["k"] == "gate":
				_kru_office_entry(unit, record)
				continue
			_kru_showroom(unit, record)
			if i == 1 or j < 2:
				_kru_canopy((record["u"] as Vector2) + Vector2(-0.15, 0.15), [unit], _g + 4.30, 0.98)
		if i == 0:
			_kru_canopy(Vector2(float(profile["canopy_start"]), width - 0.48), units.slice(3), _g + 4.30, 1.20)
		if i == 0:
			for x: float in [0.96, width - 0.89]:
				_kru_board(x, _kru_ground(x, 0.5) + 2.05, 0.41, 0.36, 0.014, 0.079,
						"24/26", KR_BLUE, KR_WHITE, 0.15)
			for x: float in [15.39, 22.4, 36.3, 51.1]:
				var g := _kru_ground(x, 0.5)
				_kbox(x - 0.065, x + 0.065, 0.0, 0.12, g + 2.17, g + 3.2, KR_BLACK)
				_kquad(x - 0.029, x + 0.029, g + 2.25, g + 3.12, 0.145, Color("#f0d7a5"), M_NIGHT_LAMP)
			for x: float in [15.02, 43.42, 59.36]:
				var g := _kru_ground(x, 0.5)
				_kru_board(x, g + 1.58, 0.16, 0.29, 0.0, 0.06, "", Color("#9e7744"), KR_WHITE, 0.1)
			_kru_downpipe(65.64, first)
			_kru_moped(15.02, Color("#666c62"))
			_kru_moped(59.38, Color("#733f34"))
			_kru_street_sign(44.0, 1.33, false)
			_kru_sett_apron(width)


## Each Hoża window group's relieved mullions stop at its head and sill.
func _kru_office_lights(axes: Array, first: float, floor_h: float, spec: Dictionary) -> void:
	var counts: Array = spec["counts"]
	var frame: Color = Color(spec["frame"])
	var glass: Color = Color(spec["glass"])
	var border: float = spec["frame_width"]
	var post_width: float = spec["post_width"]
	var floors: int = spec.get("floors", 6)
	var posts: Array[float] = []
	for i in counts.size():
		var count := int(counts[i])
		var inset: float = spec["group_inset"]
		var left := float(axes[i]) + inset
		var right := float(axes[i + 1]) - inset
		var pitch := (right - left) / count
		var half := (pitch - post_width) * 0.5 - 0.016
		for j in count:
			var u := left + (j + 0.5) * pitch
			for level in floors:
				var y := first + level * floor_h
				var sill := y + 0.72
				var head := y + (2.60 if level < 5 else 2.36)
				_kquad(u - half, u + half, sill, head, 0.048, frame)
				var tint := glass.lightened(0.024 * ((i + j * 2 + level) % 4))
				var mode := M_STONE_LIT if (i * 5 + level * 3) % 7 < 2 else M_STONE
				_kquad(u - half + border, u + half - border, sill + border, head - border, 0.076, tint, mode)
				if (j + 3 * i + level * 5) % 17 == 3:
					_kquad(u - half + border + 0.035, u + half - border - 0.035,
							head - 0.69, head - border - 0.035, 0.108, Color("#aca79b"))
		for j in range(1, count):
			posts.append(left + j * pitch)
	var depth: float = spec["post_depth"]
	var stone := Color(spec["post"])
	for level in floors:
		var y := first + level * floor_h
		var sill := y + 0.72
		var head := y + (2.60 if level < 5 else 2.36)
		for u: float in posts:
			var left := _w(u - post_width * 0.5, 0.028)
			var right := _w(u + post_width * 0.5, depth)
			var normal := Vector2(left.y - right.y, right.x - left.x).normalized()
			_wall(left, right, sill, head, normal, stone)


## Thin bronze surrounds and close-set panes read as one dark band per sandstone bay.
func _kru_office_bands(axes: Array, first: float, floor_h: float, spec: Dictionary) -> void:
	var counts: Array = spec["counts"]
	var border: float = spec["frame_width"]
	var half_post: float = float(spec["post_width"]) * 0.5
	var inset: float = spec["group_inset"]
	var frame := Color(spec["frame"])
	var post := Color(spec["post"])
	var glass := Color(spec["glass"])
	for level in int(spec.get("floors", 6)):
		var sill := first + level * floor_h + 0.65
		var head := sill + (2.13 if level < 5 else 1.86)
		for i in counts.size():
			var left := float(axes[i]) + inset
			var right := float(axes[i + 1]) - inset
			var count := int(counts[i])
			var pitch := (right - left - 2.0 * border) / count
			_kquad(left, right, sill, head, 0.048, frame)
			for j in count:
				var start := left + border + j * pitch
				var end := start + pitch
				var mode := M_STONE_LIT if (i * 5 + level * 3) % 7 < 2 else M_STONE
				_kquad(start, end, sill + border, head - border, 0.079,
						glass.lightened(0.011 * ((i + j + level) % 3)), mode)
				if j > 0:
					_kquad(start - half_post, start + half_post, sill + border, head - border, 0.110, post)


## The south return has one glazed entrance and a recessed top level above the deep cornice.
func _kru_office_south(records: Array[Dictionary], unit: Dictionary, top: float, floor_h: float) -> void:
	for record: Dictionary in records:
		var span: Vector2 = record["u"]
		var door: Array = unit["door"]
		var entrance := Vector2(door[0], door[1])
		var sill: float = record["sill"]
		var head: float = record["head"]
		_kquad(span.x, span.y, sill + 0.055, head, -0.234, Color("#2c2824"))
		var warm := Color(unit["night_pane"])
		_kquad(span.x, span.y, sill + 0.055, sill + 1.20, -0.202,
				_kru_showroom_glow(warm.darkened(0.24)), M_NIGHT_LAMP)
		_kquad(span.x, span.y, sill + 1.20, head, -0.202, _kru_showroom_glow(warm), M_NIGHT_LAMP)
		for u: float in [entrance.x, entrance.y]:
			_kbox(u - 0.036, u + 0.036, -0.065, 0.038, sill + 0.054, head, KR_BLACK)
		_kquad(entrance.x, entrance.y, head - 0.18, head - 0.10, -0.076, KR_BLACK)
		var handle := entrance.y - 0.14
		_kquad(handle, handle + 0.045, sill + 1.01, sill + 1.40, -0.064, Color("#827665"))
		var awning: Array = unit["awning"]
		_kru_canopy(Vector2(awning[0], awning[1]), [], _g + 4.30, float(awning[2]))
	var left := 0.25
	var right := _front_w - 0.26
	var head := top + floor_h - 0.23
	var stone := Color("#d8c6a0")
	_kquad(left, right, top + 0.39, head, 0.028, Color("#6a6050"))
	for span: Vector2 in [Vector2(0.76, 4.84), Vector2(5.29, 10.35), Vector2(10.80, right - 0.38)]:
		_kquad(span.x, span.y, top + 0.83, head - 0.21, 0.061, Color("#273e41"))
	_fp_deck(left, right, 0.0, 0.46, top + 0.39, stone, Vector3.UP)
	_kquad(left, right, top + 0.15, top + 0.39, 0.46, stone)
	_fp_deck(left, right, 0.0, 0.49, head, Color("#776957"), Vector3.DOWN)
	_kquad(left, right, head, head + 0.16, 0.49, stone)
	kit_pier_slots([0.65, 1.03, 5.02, 5.40, 10.54, 10.92, right - 0.32],
			top + 0.39, head, 0.13, 0.41, stone, false)


## Two offset rows of pavers mark the threshold strip in the pavement. Each corner
## uses its own level so the strip follows the grade along and across the frontage.
func _kru_sett_apron(width: float) -> void:
	for row in 2:
		var near := 0.39 + row * 0.49
		var far := near + 0.45
		for j in ceili(width / 0.91):
			var left := 0.05 + j * 0.91 + row * 0.455
			var right := minf(width - 0.05, left + 0.875)
			if right - left < 0.12:
				break
			_quad(_fp_point(left, near, _kru_ground(left, near) + 0.03),
					_fp_point(right, near, _kru_ground(right, near) + 0.03),
					_fp_point(right, far, _kru_ground(right, far) + 0.03),
					_fp_point(left, far, _kru_ground(left, far) + 0.03),
					Vector3.UP, Color("#a59b88").lightened(posmod(j * 3 + row, 8) * 0.012))


## Two-sided stop flag and parking sign. The posts sit in the frontage strip at a pier
## on each side. Their panels project sideways so both driving approaches see them.
func _kru_street_sign(u: float, v: float, parking: bool) -> void:
	var g := _kru_ground(u, v)
	var head := g + (2.78 if parking else 3.17)
	var top := head + 0.46
	_kbox(u - 0.046, u + 0.046, v - 0.041, v + 0.041, g - 0.055, top, KR_IRON)
	var paint := KR_BLUE if parking else Color("#285e7a")
	var band := KR_WHITE if parking else Color("#f2d75c")
	for side: float in [-1.0, 1.0]:
		var x := u + 0.071 * side
		_wall(_w(x, v - 0.30), _w(x, v + 0.19), head - 0.24, top, _a * side, paint)
		_wall(_w(x + 0.026 * side, v - 0.25), _w(x + 0.026 * side, v + 0.14),
				head + 0.28, head + 0.37, _a * side, band)
		x += 0.026 * side
		if parking:
			# The right axis reverses on each face of the sign.
			var centre := v - 0.055
			for bar: Vector4 in [Vector4(-0.15, -0.07, -0.11, 0.20), Vector4(-0.07, 0.15, 0.09, 0.20),
					Vector4(0.09, 0.15, -0.02, 0.09), Vector4(-0.07, 0.09, -0.02, 0.058)]:
				_wall(_w(x, centre - bar.x * side), _w(x, centre - bar.y * side),
						head + bar.z, head + bar.w, _a * side, KR_WHITE)
		else:
			_wall(_w(x, v - 0.23), _w(x, v + 0.14), head - 0.015, head + 0.17, _a * side, KR_WHITE)
			for wheel: float in [-0.16, 0.07]:
				_wall(_w(x, v + wheel - 0.04), _w(x, v + wheel + 0.04),
						head - 0.09, head - 0.015, _a * side, KR_WHITE)
			_wall(_w(x + 0.027 * side, v - 0.20), _w(x + 0.027 * side, v + 0.11),
					head + 0.057, head + 0.13, _a * side, paint)
	_collide_proud(u - 0.047, u + 0.047, v + 0.044, g - 0.055, top)


## A body fastened to its wall, with a foot above splashing water.
func _kru_downpipe(u: float, y: float) -> void:
	var g := _kru_ground(u, 0.12)
	_kbox(u - 0.06, u + 0.06, 0.012, 0.15, g + 0.08, y, Color("#827c6d"))
	for level: float in [g + 1.25, y - 0.21]:
		_kbox(u - 0.077, u + 0.077, 0.006, 0.162, level, level + 0.08, KR_IRON)


## A parked low-poly moped, laid lengthwise beside the showroom rather than in a parking bay.
func _kru_moped(u: float, paint: Color) -> void:
	var v := 0.85
	var g := _kru_ground(u, v)
	for dx: float in [-0.62, 0.62]:
		_kru_moped_wheel(u + dx, v)
	_kbox(u - 0.58, u + 0.40, v - 0.22, v + 0.22, g + 0.28, g + 0.66, paint)
	_kbox(u - 0.57, u + 0.16, v - 0.19, v + 0.19, g + 0.66, g + 0.75, KR_BLACK)
	_kbox(u + 0.47, u + 0.57, v - 0.06, v + 0.06, g + 0.32, g + 1.0, KR_IRON)
	_kbox(u + 0.42, u + 0.63, v - 0.25, v + 0.25, g + 0.98, g + 1.05, KR_BLACK)
	_collide_proud(u - 0.84, u + 0.84, v + 0.25, g, g + 1.05)


## The low-poly tyre is a hexagonal drum and the hub faces the street.
func _kru_moped_wheel(u: float, v: float) -> void:
	var radius := 0.23
	var y := _kru_ground(u, v) + radius - 0.014
	for j in 6:
		var t := TAU * j / 6.0
		var next := TAU * (j + 1) / 6.0
		var a := Vector2(u + sin(t) * radius, y - cos(t) * radius)
		var b := Vector2(u + sin(next) * radius, y - cos(next) * radius)
		var radial := _a * sin((t + next) * 0.5)
		var n := Vector3(radial.x, -cos((t + next) * 0.5), radial.y)
		_quad(_fp_point(a.x, v - 0.08, a.y), _fp_point(b.x, v - 0.08, b.y),
				_fp_point(b.x, v + 0.08, b.y), _fp_point(a.x, v + 0.08, a.y), n, KR_BLACK)
		_ktri(u, y, a.x, a.y, b.x, b.y, v + 0.08, KR_BLACK)
	_kquad(u - 0.072, u + 0.072, y - 0.072, y + 0.072, v + 0.105, KR_IRON)


## The slab follows three surveyed edges. Its underside is dark concrete, and the
## iron rail follows the slab around both corners.
func _kru_gallery_slab(y: float, depth: float, nose_a: Vector2, nose_b: Vector2,
		cap_left: bool, cap_right: bool) -> void:
	var left := 0.06 if cap_left else 0.0
	var right := _front_w - 0.06 if cap_right else _front_w
	var start := _w(left, 0.0)
	var finish := _w(right, 0.0)
	var bottom := y - 0.37
	_cap(PackedVector2Array([start, finish, nose_b, nose_a]), y, KR_CONCRETE)
	_quad(Vector3(start.x, bottom, start.y), Vector3(finish.x, bottom, finish.y),
			Vector3(nose_b.x, bottom, nose_b.y), Vector3(nose_a.x, bottom, nose_a.y),
			Vector3.DOWN, KR_SOFFIT)
	_wall(nose_a, nose_b, bottom, y - 0.19, _b, KR_SOFFIT)
	_wall(nose_a, nose_b, y - 0.19, y, _b, KR_CREAM)
	if cap_left:
		_wall(start, nose_a, bottom, y, -_a, KR_CREAM)
	if cap_right:
		_wall(nose_b, finish, bottom, y, _a, KR_CREAM)
	var x0 := _local(nose_a).x
	var x1 := _local(nose_b).x
	_kru_iron_rail(x0 + 0.045, x1 - 0.045, depth - 0.056, y, 0.30)
	_collide_proud(left, right, depth, bottom, y + 1.0)


## Five central loggias, with flat end walls either side and one French window per end.
func _kru_loggias(first: float, floor_h: float, spec: Dictionary) -> void:
	var span: Array = spec["span"]
	var left := float(span[0])
	var right := float(span[1])
	var count: int = spec["bays"]
	var depth: float = spec["depth"]
	var pitch := (right - left) / count
	var ceiling := first + 6.0 * floor_h
	_wall(_w(left, 0.025), _w(right, 0.025), first + 0.045, ceiling, _b, Color("#ac936c"))
	for side: float in [-1.0, 1.0]:
		var edge := left if side < 0.0 else right
		_wall(_w(edge, 0.025), _w(edge, depth), first, ceiling - 0.185, -_a * side, Color("#c7ab80"))
	for level in 6:
		var y := first + level * floor_h
		for centre: float in spec["windows"]:
			_kru_french_window(centre, y + 0.29, 0.047, 2.16, 2.01, false)
			_kru_iron_rail(centre - 1.10, centre + 1.10, 0.177, y + 0.28, 0.22)
		for j in count:
			_kru_french_window(left + (j + 0.5) * pitch, y + 0.14, 0.068, 1.93, 2.19, true)
	for level in range(1, 7):
		var y := first + level * floor_h
		kit_ledge(left, right, y - 0.18, 0.18, KR_CREAM, depth)
		_fp_deck(left, right, 0.024, depth, y - 0.18, KR_SOFFIT, Vector3.DOWN)
		if level == 6:
			break
		var green := Vector2i.ZERO
		for run: Array in spec["green_runs"]:
			if int(run[0]) == level:
				green = Vector2i(int(run[1]), int(run[2]))
		for j in count:
			if j < green.x or j >= green.y:
				var x := left + j * pitch
				_kru_iron_rail(x + 0.105, x + pitch - 0.105, depth - 0.069, y, 0.25)
		if green.y > green.x:
			_kbox(left + green.x * pitch + 0.10, left + green.y * pitch - 0.10,
					depth + 0.066, depth + 0.116, y + 0.06, y + 1.0, KR_GREEN)
		for j in [posmod(level * 3, count), posmod(level * 3 + 3, count)]:
			var x: float = left + (j + 0.55) * pitch
			_kru_planter(x, 0.68, y, Color("#99685a"))
		var x := left + posmod(level * 2, count) * pitch + 0.96
		if level % 2 == 0:
			_kbox(x - 0.31, x + 0.31, 0.05, 0.34, y + 0.05, y + 0.49, KR_WHITE)
			_kquad(x - 0.22, x + 0.22, y + 0.13, y + 0.40, 0.369, KR_IRON)
		else:
			_kquad(x - 0.37, x + 0.54, y + 1.10, y + 1.147, 0.79, KR_WHITE)
			for j in 3:
				_kquad(x + 0.29 * j - 0.32, x + 0.29 * j - 0.10, y + 0.66 + 0.13 * (j % 2),
						y + 1.15, 0.818, Color("#e7dfc9") if j % 2 == 0 else Color("#92727a"))
	for j in range(1, count):
		var x := left + j * pitch
		var head := ceiling - 0.182
		_kbox(x - 0.075, x + 0.075, depth - 0.17, depth + 0.038, first, head, Color("#f1eee8"))
		for side: float in [-1.0, 1.0]:
			var edge := x + side * 0.075
			_wall(_w(edge, 0.025), _w(edge, depth - 0.17), first, head, _a * side, Color("#c7ab80"))


## White French casements give the open boxes a second, clearly recessed plane.
func _kru_french_window(u: float, y: float, v: float, width: float, height: float, door: bool) -> void:
	var half := width * 0.5
	var y1 := y + height
	_kquad(u - half, u + half, y, y1, v, Color("#f1eee6"))
	var sill := y + (0.22 if door else 0.10)
	var glass := Color("#646963")
	_kquad(u - half + 0.11, u - 0.054, sill, y1 - 0.10, v + 0.027, glass)
	_kquad(u + 0.054, u + half - 0.11, sill, y1 - 0.10, v + 0.027, glass.darkened(0.10))
	if door:
		_kquad(u - half + 0.10, u + half - 0.10, y1 - 0.56, y1 - 0.49, v + 0.055, KR_CREAM)


## Thin pickets along the gallery, loggias and French windows.
func _kru_iron_rail(left: float, right: float, depth: float, y: float, spacing: float) -> void:
	kit_face(depth - 0.062)
	kit_railing(left, right, y + 0.04, y + 0.99, Color("#555752"), spacing, 0.036, true)
	kit_face(0.0)


## The outside intersection of two offset faces at a surveyed corner.
func _kru_mitre(corner: Vector2, before: Vector2, after: Vector2, depths: Vector2) -> Vector2:
	var a := Vector2(-before.y, before.x)
	var b := Vector2(-after.y, after.x)
	var dot := a.dot(b)
	return corner + (a * (depths.x - dot * depths.y) + b * (depths.y - dot * depths.x)) / (1.0 - dot * dot)


## The roof, courtyard loggias and service flues are still drawn by the profiled shell.
func _build_krucza_gallery(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var facades: Array = look["facades"]
	var profile: Dictionary = facades[1]
	var first := _g + float(profile["ground"]) + 0.06
	var side_depth := 1.02
	var street_depth := 1.18
	var gable := (KR_BLOCK_END - KR_BLOCK_GABLE).normalized()
	var lane := (KR_BLOCK_CORNER - KR_BLOCK_END).normalized()
	var hoza := (KR_BLOCK_RETURN - KR_BLOCK_CORNER).normalized()
	var south := _kru_mitre(KR_BLOCK_END, gable, lane, Vector2(side_depth, street_depth))
	var north := _kru_mitre(KR_BLOCK_CORNER, lane, hoza, Vector2(street_depth, side_depth))
	kit_front(KR_BLOCK_GABLE, KR_BLOCK_END)
	_kru_gallery_slab(first, side_depth, _w(0.06, side_depth), south, true, false)
	_kru_ground_lighting(site, facades[4]["ground_row"]["units"])
	kit_front(KR_BLOCK_END, KR_BLOCK_CORNER)
	_kru_gallery_slab(first, street_depth, south, north, false, false)
	_kru_loggias(first, float(profile["floor"]), profile["loggia_front"])
	for x: float in [0.36, 7.04, 14.5, 19.36, 23.65, 28.39, 33.03, 38.18, 41.03]:
		_kru_ground_pier(x, first)
	_kru_block_ground(site, first)
	kit_front(KR_BLOCK_CORNER, KR_BLOCK_RETURN)
	_kru_gallery_slab(first, side_depth, north, _w(_front_w - 0.06, side_depth), false, true)
	for x: float in [0.31, 5.18, 9.12, 14.26, 20.72, 27.90, 32.68, 39.82, 47.94]:
		_kru_ground_pier(x, first)
	_kru_downpipe(46.88, first + float(facades[0]["floor"]))
	_kru_ground_lighting(site, facades[0]["ground_row"]["units"])


## Cream piers stand ahead of the recessed shopfronts and carry the gallery edge.
func _kru_ground_pier(x: float, first: float) -> void:
	var foot := _kru_ground(x, 0.46) - 0.13
	_kbox(x - 0.30, x + 0.30, -0.025, 0.54, foot, first - 0.37, KR_STONE)
	_collide_proud(x - 0.30, x + 0.30, 0.54, foot, first - 0.37)


## Low-contrast tags on the stone and large painted shapes in black and chalk on the blank bay.
func _kru_block_ground(site: Dictionary, first: float) -> void:
	for u: float in [1.34, 8.72, 29.25, 39.2]:
		var y := _kru_ground(u, 0.5) + 0.72
		var ink := Color("#5b5a60").lerp(Color("#84575a"), fposmod(u, 1.0))
		kit_face(0.036)
		kit_letters("SEN" if u < 5.0 else ("TU" if u < 20.0 else "SZUM"), u, y, 0.54, ink, M_STONE, false, 0.20)
		kit_face(0.0)
		_ktri(u - 0.58, y - 0.20, u + 0.76, y + 0.13, u - 0.39, y + 0.05, 0.031, ink)
	var p := _kru_ground(31.15, 0.5) + 1.63
	var outline: Array[Vector2] = [Vector2(-0.85, 0.63), Vector2(-0.29, 1.12), Vector2(0.46, 0.94),
			Vector2(0.86, 0.33), Vector2(0.77, -0.46), Vector2(0.32, -1.04),
			Vector2(-0.33, -0.89), Vector2(-0.68, -0.40)]
	for j in outline.size():
		var a := outline[j]
		var b := outline[(j + 1) % outline.size()]
		_ktri(31.15, p, 31.15 + a.x, p + a.y, 31.15 + b.x, p + b.y, 0.034, KR_BLACK)
	for j in range(2, outline.size() - 1):
		var a := outline[j] * 0.80
		var b := outline[j + 1] * 0.80
		_ktri(31.18, p + 0.02, 31.18 + a.x, p + a.y, 31.18 + b.x, p + b.y, 0.068, KR_WHITE)
	_ktri(30.59, p + 0.14, 31.06, p + 0.09, 30.81, p - 0.07, 0.096, KR_BLACK)
	_ktri(31.20, p + 0.10, 31.71, p + 0.19, 31.42, p - 0.06, 0.096, KR_BLACK)
	_ktri(31.18, p + 0.08, 31.26, p - 0.31, 30.98, p - 0.30, 0.096, KR_BLACK)
	_kquad(30.97, 31.44, p - 0.57, p - 0.49, 0.096, KR_BLACK)
	for x: float in [1.12, 1.76, 9.89, 28.93, 32.48]:
		var y := _kru_ground(x, 0.50) + (1.62 if x < 18.0 else 1.18)
		_kquad(x - 0.20, x + 0.20, y, y + 0.52, 0.043, Color("#decca0"))
		_kquad(x - 0.17, x + 0.16, y + 0.30, y + 0.45, 0.075, Color("#8b4548"))
		_kquad(x - 0.13, x + 0.12, y + 0.13, y + 0.17, 0.075, KR_IRON)
	_kru_canopy(Vector2(15.18, 18.42), [{"at": 16.8, "name": "Pół Filiżki"}],
			first - 0.71, 0.71, 0.26, Color("#eee0b8"), M_LAMP)
	_kru_board(34.3, first - 0.75, 1.18, 0.40, 0.0, 0.20, "", Color("#253330"), KR_WHITE, 0.18)
	kit_face(0.192)
	kit_letters("PUNKT", 33.76, first - 0.65, 0.18, Color("#91bf86"))
	kit_letters("ZDROWIA", 34.78, first - 0.65, 0.18, Color("#dfd28b"))
	kit_face(0.0)
	_kru_board(40.0, _kru_ground(40.0, 0.5) + 2.49, 0.63, 0.32, 0.0, 0.062,
			"Krucza", KR_BLUE, KR_WHITE, 0.19)
	_kru_board(18.78, _kru_ground(18.78, 0.5) + 1.21, 0.21, 0.70, 0.025, 0.075,
			"", KR_BLACK, KR_WHITE, 0.1)
	for j in 4:
		var y := _kru_ground(18.8, 0.5) + 1.33 + j * 0.11
		_kquad(18.64, 18.95 - j * 0.026, y, y + 0.035, 0.104, KR_WHITE)
	kit_face(0.38)
	KR_GROUND.on(self).kit_shop_blade(19.35, first - 0.98, "cup", "", Color("#676f60"), KR_WHITE, true)
	kit_face(0.0)
	_kru_a_board(5.25)
	for x: float in [21.55, 26.75]:
		_kru_cafe_table(x)
	_kru_planter(23.83, 0.95, _kru_ground(23.83, 0.95), Color("#71785e"))
	_collide_proud(23.54, 24.12, 1.16, _kru_ground(23.83, 0.95), _kru_ground(23.83, 0.95) + 0.69)
	_kru_cafe_guest(20.17, 1.32, Color("#638b91"))
	_kru_cafe_guest(24.8, 1.32, Color("#bc816a"))
	_kru_scooter(39.36, 0.79)
	_kru_street_sign(36.93, 1.35, true)
	_kru_downpipe(40.79, first + 2.85)
	_kru_ground_lighting(site, site["look"]["facades"][1]["ground_row"]["units"])
	for rec: Dictionary in _kru_openings(site):
		if absf(float((rec["u"] as Vector2).x) - 33.4) < 0.08:
			_kru_ramp(float(rec["threshold"]))


## Warm window interiors use a night-only pass in the building shader. The café
## backing stays behind its existing goods; the clinic gets a single paler pane.
func _kru_ground_lighting(site: Dictionary, units: Array) -> void:
	for record: Dictionary in _kru_openings(site):
		var span: Vector2 = record["u"]
		var centre := (span.x + span.y) * 0.5
		for unit: Dictionary in units:
			if not unit.has("night_pane") or absf(float(unit["at"]) - centre) > 0.02:
				continue
			var sill: float = record["sill"]
			var head: float = record["head"]
			var glow := Color(unit["night_pane"])
			if unit.has("trade"):
				_kquad(span.x + 0.055, span.y - 0.055, sill + 0.04, head - 0.56, -0.728, glow, M_NIGHT_LAMP)
			elif unit["k"] == "door":
				var top := minf(head - 0.18, sill + 2.43)
				_kquad(span.x + 0.15, centre - 0.095, sill + 0.49, top, -0.235, glow, M_NIGHT_LAMP)
				_kquad(centre + 0.095, span.y - 0.14, sill + 0.49, top, -0.235, glow, M_NIGHT_LAMP)
			else:
				var margin: float = unit.get("night_top_margin", 0.57)
				_kquad(span.x + 0.11, span.y - 0.11, sill + 0.12, head - margin, -0.212, glow, M_NIGHT_LAMP)
			break


## Close the pavement side of the accessibility ramp. The toe follows its two pavement samples.
func _kru_ramp(threshold: float) -> void:
	var start := 33.36
	var end := 37.34
	var depth := 0.96
	var high := threshold + 0.12
	var low := _kru_ground(end, depth) + 0.016
	_fp_deck(start, 35.27, 0.12, depth, high, KR_CONCRETE, Vector3.UP)
	var a := Vector3(_w(35.27, 0.12).x, high, _w(35.27, 0.12).y)
	var b := Vector3(_w(35.27, depth).x, high, _w(35.27, depth).y)
	var c := Vector3(_w(end, depth).x, low, _w(end, depth).y)
	var d := Vector3(_w(end, 0.12).x, _kru_ground(end, 0.12) + 0.016, _w(end, 0.12).y)
	_quad(a, b, c, d, (b - a).cross(c - a).normalized(), KR_CONCRETE)
	kit_face(depth)
	kit_wall_profile(start, 35.27, Vector2(_kru_ground(start, depth), _kru_ground(35.27, depth)),
			Vector2.ONE * high, KR_CONCRETE)
	kit_wall_profile(35.27, end, Vector2(_kru_ground(35.27, depth), low - 0.016),
			Vector2(high, low), KR_CONCRETE)
	kit_face(0.0)
	for x: float in [33.7, 35.27, 37.25]:
		_kbox(x - 0.035, x + 0.035, depth - 0.06, depth, _kru_ground(x, depth) - 0.03,
				high + 0.85, KR_WHITE)
	_kbox(33.66, 37.29, depth - 0.065, depth + 0.006, high + 0.79, high + 0.87, KR_WHITE)
	_collide_proud(start, end, depth, low - 0.03, high + 0.87)


## Keep the pavement menu out from the red poster. The pale side cheeks make the
## A-frame legible from a car looking nearly parallel to the window.
func _kru_a_board(u: float) -> void:
	var near := 0.90
	var far := 1.42
	var ridge := 1.13
	var a := _kru_ground(u, near)
	var b := _kru_ground(u, far)
	var top := maxf(a, b) + 0.91
	var left := u - 0.24
	var right := u + 0.24
	var wood := Color("#b59973")
	for v: float in [near, far]:
		var low := a if v == near else b
		_quad(_fp_point(left, v, low), _fp_point(right, v, low), _fp_point(right, ridge, top),
				_fp_point(left, ridge, top), Vector3(_b.x, 0.0, _b.y) * (-1.0 if v == near else 1.0), Color("#51423a"))
	for side: float in [-1.0, 1.0]:
		var edge := u + side * 0.24
		var n := Vector3(_a.x, 0.0, _a.y) * side
		_tri(_fp_point(edge, near, a), _fp_point(edge, far, b), _fp_point(edge, ridge, top),
				n, wood, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	# Put the lettering on the sloping face instead of across the end of the frame.
	for j in 3:
		var h := 0.32 + j * 0.15
		var t := h + 0.043
		var x0 := left + 0.07
		var x1 := right - 0.07 - j * 0.048
		var y0 := lerpf(b, top, h)
		var y1 := lerpf(b, top, t)
		var v0 := lerpf(far, ridge, h) + 0.012
		var v1 := lerpf(far, ridge, t) + 0.012
		_quad(_fp_point(x0, v0, y0), _fp_point(x1, v0, y0), _fp_point(x1, v1, y1),
				_fp_point(x0, v1, y1), Vector3(_b.x, 0, _b.y), KR_WHITE)
	_collide_proud(left, right, far, minf(a, b), top)


## Tables and cups can be read across the parked cars. The chairs sit along the wall so the
## pavement beyond the gallery remains open.
func _kru_cafe_table(u: float) -> void:
	var v := 1.11
	var g := _kru_ground(u, v)
	var wood := Color("#936948")
	_kbox(u - 0.07, u + 0.07, v - 0.07, v + 0.07, g - 0.04, g + 0.73, KR_IRON)
	_kbox(u - 0.30, u + 0.30, v - 0.25, v + 0.25, g + 0.69, g + 0.76, wood)
	for dx: float in [-0.13, 0.11]:
		_kbox(u + dx - 0.05, u + dx + 0.05, v - 0.06, v + 0.04, g + 0.76, g + 0.87, KR_WHITE)
	for side: float in [-1.0, 1.0]:
		var x := u + side * 0.57
		var y := _kru_ground(x, v)
		_kbox(x - 0.17, x + 0.17, v - 0.18, v + 0.18, y + 0.39, y + 0.47, wood)
		var back := x + side * 0.14
		_kbox(back - 0.044, back + 0.044, v - 0.18, v + 0.18, y + 0.47, y + 0.86, wood)
		for leg: float in [x - 0.13, x + 0.13]:
			_kbox(leg - 0.027, leg + 0.027, v - 0.093, v + 0.093, y - 0.04, y + 0.40, KR_IRON)
	_collide_proud(u - 0.76, u + 0.76, v + 0.25, g - 0.05, g + 0.87)


## Three broad leaves survive at the chase camera's distance.
func _kru_planter(u: float, v: float, y: float, paint: Color) -> void:
	_kbox(u - 0.26, u + 0.26, v - 0.16, v + 0.16, y - 0.035, y + 0.30, paint)
	for j in 3:
		var x := u + (j - 1) * 0.17
		_ktri(x - 0.16, y + 0.29, x + 0.16, y + 0.29, x + (j - 1) * 0.12, y + 0.63 - 0.06 * j,
				v + 0.10 + 0.028 * j, Color("#526e48").lightened(0.10 * j))


## The parked scooter lies parallel to the frontage to keep the through footway clear.
func _kru_scooter(u: float, v: float) -> void:
	var g := _kru_ground(u, v)
	for dx: float in [-0.47, 0.47]:
		_kbox(u + dx - 0.105, u + dx + 0.105, v - 0.044, v + 0.044,
				_kru_ground(u + dx, v) - 0.01, g + 0.19, KR_BLACK)
	_kbox(u - 0.46, u + 0.47, v - 0.085, v + 0.085, g + 0.12, g + 0.19, Color("#86659b"))
	_kbox(u + 0.41, u + 0.47, v - 0.03, v + 0.03, g + 0.17, g + 1.05, KR_IRON)
	_kbox(u + 0.40, u + 0.48, v - 0.22, v + 0.22, g + 1.01, g + 1.075, KR_BLACK)
	_collide_proud(u - 0.58, u + 0.58, v + 0.22, g - 0.02, g + 1.08)


## The shared standing figure emits triangles into a scratch surface. Remap its actor codes
## to building stone while appending to the caller's surface, including in the headless probe.
func _kru_cafe_guest(u: float, v: float, coat: Color) -> void:
	var p := _w(u, v)
	var basis := Basis(Vector3.UP, _b.angle_to(Vector2.UP) + 0.18)
	var transform := Transform3D(basis, Vector3(p.x, _kru_ground(u, v) - 0.013, p.y))
	var scratch := SurfaceTool.new()
	scratch.begin(Mesh.PRIMITIVE_TRIANGLES)
	KR_PROPS.add_person(scratch, transform, coat, Color("#444548"))
	scratch.deindex()
	var attrs := scratch.commit_to_arrays()
	var points: PackedVector3Array = attrs[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = attrs[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = attrs[Mesh.ARRAY_COLOR]
	var absent := Vector2(-1.0, -1.0)
	_mode = M_STONE
	for j in range(0, points.size(), 3):
		_tri(points[j], points[j + 1], points[j + 2], norms[j], colors[j], absent, absent, absent, -1.0, false)
