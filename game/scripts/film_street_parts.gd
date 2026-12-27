extends RefCounted
## Prosta's film façades and street furniture, batched into the caller's mesh.
## The race houses supply the plaster shells and stone backing. These parts add the
## visible depth and light that a lens at pavement height can see.

const Models := preload("res://scripts/models.gd")
const StreetParts := preload("res://scripts/street_parts.gd")
const Props := preload("res://scripts/props.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const WARM := Color("#ffd9a0")
const COOL := Color("#dfe9f2")
const LIMESTONE := Color("#9f9c90")
const PIER := Color("#b3b0a4")
const STONE := Color("#72726e")
const PALE_STONE := Color("#9caab9")
const PALE_PIER := Color("#a8b6c6")
const PALE_BASE := Color("#848f9b")
const LOGGIA_CONCRETE := Color("#c5d0d8")
const LOGGIA_PANEL := Color("#b6c1c9")
const PAVING := Color("#514d47")
const FRAME := Color("#42484b")
const IRON := Color("#24292e")
const GLASS := Color("#344750")
const DARK_GLASS := Color("#222e35")
const OFFICE_GLASS := Color("#375367")
const OAK := Color("#81634a")
const PLASTER := Color("#989087")
const FLAKES := [Color("#77716b"), Color("#8b8375"), Color("#a39b90"), Color("#7b7364")]
const BRICK := Color("#80675f")
const TAG_BLUE := Color("#3e6079")
const TAG_LILAC := Color("#776480")
const TAG_CHALK := Color("#b5b0a1")
const BARK := Color("#4b4035")
const LEAVES := [Color("#4f5538"), Color("#62573c"), Color("#514434")]
const HEDGE := Color("#49533b")
const TOPIARY := Color("#3c4c36")
const TRAM_RED := Color("#a23f39")
const TRAM_GLASS := Color("#849da5")
const POSTER_BLUE := Color("#263e50")
const POSTER_PINK := Color("#593349")
const POSTER_ORANGE := Color("#b2845d")
const POSTER_MINT := Color("#6b9c94")
const DISPLAY := [Color("#9f5550"), Color("#ab916c"), Color("#698468"), Color("#718ba0")]
const CERAMICS := [Color("#c0b4a0"), Color("#607eaa"), Color("#b9946d")]
const PRODUCE := [Color("#72874a"), Color("#a35f48"), Color("#a59459")]
const BASE_TOP := 7.05
const NORTH_BASE_TOP := 4.2
const NORTH_ROWS := 12
const BACK := 0.37  # Above the map wall after the row's 0.5 m offset.
const TENEMENT_SHELL := 0.5  # StreetLevel.THICK, measured from the same row frame.


## Dispatch the specialised fronts in their left-to-right wall frames.
static func front(st: SurfaceTool, xf: Transform3D, row: Dictionary) -> bool:
	var a := Vector2(float(row["from"][0]), float(row["from"][1]))
	var b := Vector2(float(row["to"][0]), float(row["to"][1]))
	var length := a.distance_to(b)
	match str(row["k"]):
		"prosta_residential":
			_shops(st, xf, length, row, BASE_TOP, PALE_STONE, PALE_PIER, PALE_BASE)
			_residential(st, xf, length, row)
			if row.has("corner"):
				_residential_corner(st, xf, length, row)
		"prosta_tenement":
			_tenement(st, xf, length, row)
		"prosta_office":
			_office(st, xf, length, row)
		"prosta_north":
			_shops(st, xf, length, row, NORTH_BASE_TOP, LOGGIA_CONCRETE, LOGGIA_PANEL, PALE_BASE)
			_north_balconies(st, xf, length, row)
		"prosta_north_end":
			_north_end(st, xf, length, float(row["height"]))
		_:
			return false
	return true


## Add one piece of fixed roadside furniture, with the shelter overlays registered to the town model.
static func thing(st: SurfaceTool, xf: Transform3D, kind: String, length: float, _paint: Color, row: Dictionary) -> bool:
	match kind:
		"nighttree":
			_nighttree(st, xf, length)
		"prosta_topiary":
			_column(st, xf, Vector3.ZERO, Vector3.UP * 2.2, 0.13, 0.085, BARK)
			_clump(st, xf, Vector3.UP * 2.55, Vector3(1.27, 0.84, 1.18), 0.3, TOPIARY)
		"prosta_hedge":
			_hedge(st, xf, length)
		"prosta_bollards":
			var posts := maxi(2, roundi(length / 1.75))
			for i in posts:
				_bevel_post(st, xf, lerpf(-length * 0.5, length * 0.5, float(i) / (posts - 1)))
		"tramstop":
			_tramstop(st, xf, row)
		_:
			return false
	return true


## Draw a closed rectangular solid in the wall frame, with bounds easier to line up than centres.
static func _solid(st: SurfaceTool, xf: Transform3D, low: Vector3, high: Vector3, paint: Color, part := Models.FIXED) -> void:
	StreetParts.box(st, xf, (low + high) * 0.5, high - low, paint, part)


## Consecutive shop widths fix each pier and fascia to the photographed order.
static func _shops(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary, top: float,
		stone := LIMESTONE, pier_paint := PIER, base := STONE) -> void:
	var units: Array = row["units"]
	var two_storeys := top > 5.0
	var face := float(row["face"])
	var upper := maxf(face, float(row.get("upper", face)))
	var sum := 0.0
	for unit: Dictionary in units:
		sum += float(unit["w"])
	var x := 0.0
	for i in units.size():
		var unit: Dictionary = units[i]
		var width := length * float(unit["w"]) / sum
		var own := xf.translated_local(Vector3(x + width * 0.5, 0, 0))
		var pier := 0.42 if two_storeys else 0.24
		var lo := -width * 0.5 + pier * 0.55
		var hi := width * 0.5 - pier * 0.55
		var fascia := 3.5 if two_storeys else 3.58
		var paint := Color(str(unit.get("paint", "#353a3c")))
		var ink := Color(str(unit.get("ink", "#ffd9a0")))
		var mode := str(unit.get("light", "dark"))
		var kind := str(unit["kind"])
		var glow := _room_light(mode)
		_solid(st, own, Vector3(lo, 0.0, BACK), Vector3(hi, 0.14, face + 0.06), base)
		_room(st, own, Rect2(lo, 0.15, hi - lo, fascia - 0.49), Vector2(BACK, face), kind, mode)
		var sign_front := upper + 0.16 if two_storeys else face + 0.18
		if two_storeys:
			_solid(st, own, Vector3(lo + 0.025, 3.235, face - 0.035), Vector3(hi - 0.025, 3.765, sign_front - 0.04), base)
		_sign(st, own, Vector3(0, fascia, sign_front), hi - lo, 0.63, str(unit.get("sign", "")), paint, ink, mode != "dark")
		if unit.has("blade"):
			_blade(st, xf, Vector3(x + 0.56, 3.9, sign_front), str(unit["blade"]), paint, ink)
		if two_storeys:
			_solid(st, own, Vector3(lo, 3.80, BACK), Vector3(hi, 4.03, upper + 0.13), pier_paint)
			var upstairs := "warm" if i % 4 == 2 and mode != "dark" else "dark"
			_room(st, own, Rect2(lo, 4.05, hi - lo, 2.65), Vector2(BACK, upper), "office", upstairs)
			if mode != "dark" and kind != "entry":
				StreetParts.box(st, own, Vector3(0, 3.12, face + 0.13), Vector3(hi - lo - 0.15, 0.08, 0.12), glow, Models.LIT_WINDOW)
		var left := x if i == 0 else x - pier * 0.45
		_solid(st, xf, Vector3(left, -0.18, BACK - 0.14), Vector3(x + pier * 0.5, top - 0.13, face + 0.12), pier_paint)
		if two_storeys and upper > face:
			_solid(st, xf, Vector3(left + 0.035, 3.82, face + 0.16), Vector3(x + pier * 0.47, top - 0.16, upper + 0.10), pier_paint)
		x += width
	_solid(st, xf, Vector3(length - 0.25, -0.18, BACK - 0.14), Vector3(length, top - 0.13, face + 0.12), pier_paint)
	if two_storeys and upper > face:
		_solid(st, xf, Vector3(length - 0.22, 3.82, face + 0.16), Vector3(length - 0.03, top - 0.16, upper + 0.10), pier_paint)
	_solid(st, xf, Vector3(0, top - 0.30, -0.46), Vector3(length, top, upper + 0.38), stone)


## Colour for a lit interior and its ceiling fixtures.
static func _room_light(mode: String) -> Color:
	return COOL if mode == "cool" else WARM


## Build a room behind the mullions. The back and side walls close the room at an oblique angle,
## leaving gaps in the reflections through which the furniture and ceiling fixtures show.
static func _room(st: SurfaceTool, xf: Transform3D, opening: Rect2, depth: Vector2, kind: String, mode: String) -> void:
	var lo := opening.position.x
	var hi := opening.end.x
	var floor_y := opening.position.y
	var head := opening.end.y
	var width := opening.size.x
	var height := opening.size.y
	var middle := (lo + hi) * 0.5
	var back := depth.x
	var face := depth.y
	var span := face - back
	var light := _room_light(mode)
	var lit := mode != "dark"
	var back_paint := light.darkened(0.58) if lit else DARK_GLASS
	_solid(st, xf, Vector3(lo, floor_y, back), Vector3(hi, head, back + 0.09), back_paint)
	for x: float in [lo, hi - 0.075]:
		_solid(st, xf, Vector3(x, floor_y, back + 0.12), Vector3(x + 0.075, head, face + 0.045), STONE if lit else IRON)
	_solid(st, xf, Vector3(lo + 0.09, floor_y - 0.04, back + 0.12), Vector3(hi - 0.09, floor_y + 0.035, face), PAVING)
	_solid(st, xf, Vector3(lo + 0.09, head - 0.07, back + 0.12), Vector3(hi - 0.09, head, face), STONE if lit else IRON)
	var panes := maxi(2, ceili(width / 1.54))
	var pitch := width / panes
	if lit:
		var trim_z := back + 0.135
		for i in panes:
			var cx := lo + pitch * (i + 0.5)
			var lit_width := pitch * (0.66 + 0.10 * (i % 3))
			StreetParts.box(st, xf, Vector3(cx, floor_y + height * 0.61, trim_z), Vector3(lit_width, height * 0.42, 0.045), light.darkened(0.26 + 0.13 * (i % 3)), Models.LIT_WINDOW if i % 4 != 1 else Models.FIXED)
			if i % 2 == 0:
				StreetParts.box(st, xf, Vector3(cx, head - 0.16, back + span * 0.62), Vector3(pitch * 0.88, 0.08, 0.14), light, Models.LIT_WINDOW)
		_contents(st, xf, opening, depth, kind, light)
	else:
		StreetParts.box(st, xf, Vector3(middle, floor_y + height * 0.41, face - 0.08), Vector3(width - 0.22, height * 0.65, 0.055), DARK_GLASS)
	for i in panes + 1:
		var x := lo + 0.045 + (width - 0.09) * float(i) / panes
		StreetParts.box(st, xf, Vector3(x, (floor_y + head) * 0.5, face), Vector3(0.085, height, 0.10), FRAME)
	for y: float in [floor_y + 0.055, floor_y + height * 0.79, head - 0.045]:
		StreetParts.box(st, xf, Vector3(middle, y, face + 0.025), Vector3(width - 0.09, 0.09, 0.10), FRAME)
	for i in panes:
		var c := lo + pitch * (i + 0.5)
		var y := floor_y + height * 0.79
		StreetParts.quad(st, xf, Vector3(c - pitch * 0.40, y + 0.08, face - 0.02), Vector3(c + pitch * 0.40, y + 0.21, face - 0.02), Vector3(c + pitch * 0.40, head - 0.14, face - 0.02), Vector3(c - pitch * 0.40, head - 0.14, face - 0.02), GLASS.lightened(0.04 * (i % 3)))
	if kind != "office":
		var double := kind in ["entry", "lobby"]
		var door := middle if double else hi - pitch * 0.5
		_doors(st, xf, Vector3(door, floor_y, face + 0.12), minf(1.88 if double else 0.94, width - 0.26), double)


## Projecting jambs and lit-edge handles suggest the clear glass of the actual entry leaves.
static func _doors(st: SurfaceTool, xf: Transform3D, at: Vector3, width: float, double: bool) -> void:
	var posts: Array[float] = [-width * 0.5, width * 0.5]
	if double:
		posts.append(0.0)
	for x in posts:
		StreetParts.box(st, xf, at + Vector3(x, 1.09, 0), Vector3(0.065, 2.18, 0.065), FRAME)
	StreetParts.box(st, xf, at + Vector3(0, 2.17, 0.037), Vector3(width, 0.065, 0.065), FRAME)
	for x: float in [-0.16, 0.16] if double else [width * 0.29]:
		StreetParts.box(st, xf, at + Vector3(x, 1.03, 0.067), Vector3(0.047, 0.31, 0.074), PIER)


## Low silhouettes identify the shop from the road and interrupt the brighter wall behind them.
static func _contents(st: SurfaceTool, xf: Transform3D, opening: Rect2, depth: Vector2, kind: String, light: Color) -> void:
	var w := opening.size.x
	var y := opening.position.y
	var x := opening.get_center().x
	var span := depth.y - depth.x
	var z := depth.x + span * 0.72
	var shallow := minf(0.56, span * 0.30)
	if kind == "entry" or kind == "lobby":
		for i in 3:
			StreetParts.box(st, xf, Vector3(x - w * 0.14, y + 0.07 * (i + 1), z - i * span * 0.13), Vector3(w * 0.62, 0.14 * (i + 1), maxf(0.12, span * 0.13)), STONE.lightened(0.05 * i))
		StreetParts.box(st, xf, Vector3(x + w * 0.23, y + 0.49, z - span * 0.24), Vector3(w * 0.23, 0.98, shallow), OAK)
		if kind == "lobby":
			for s: float in [-1, 1]:
				_column(st, xf, Vector3(x + s * w * 0.32, y, z - 0.9), Vector3(x + s * w * 0.32, opening.end.y - 0.10, z - 0.9), 0.18, 0.18, STONE)
		return
	var n := clampi(roundi(w / 2.0), 1, 6)
	for i in n:
		var at := x + w * ((i + 0.5) / n - 0.5)
		var width := w / n * (0.57 if kind == "cafe" else 0.73)
		var low := 0.42 + 0.10 * (i % 3)
		var paint: Color = DISPLAY[i % DISPLAY.size()]
		StreetParts.box(st, xf, Vector3(at, y + low * 0.5, z), Vector3(width, low, shallow), OAK if i % 2 == 0 else IRON)
		if kind == "art" or kind == "clinic":
			StreetParts.box(st, xf, Vector3(at, y + low + 0.26, depth.x + 0.20), Vector3(width * 0.8, 0.48, 0.065), paint)
		elif kind == "ceramics":
			for j in 3:
				var foot := Vector3(at + (j - 1) * width * 0.28, y + low, z)
				var neck := foot + Vector3.UP * (0.19 + 0.045 * ((i + j) % 3))
				var pottery: Color = CERAMICS[(i + j) % CERAMICS.size()]
				_column(st, xf, foot, neck, 0.075, 0.105, pottery, 6)
				_column(st, xf, neck - Vector3.UP * 0.032, neck + Vector3.UP * 0.075, 0.097, 0.060, pottery.darkened(0.08), 6)
		elif kind == "produce":
			for j in 3:
				var cx := at + (j - 1) * width * 0.29
				StreetParts.box(st, xf, Vector3(cx, y + low + 0.075, z), Vector3(width * 0.255, 0.15, 0.39), OAK.lightened(0.09))
				StreetParts.box(st, xf, Vector3(cx, y + low + 0.15, z - 0.03), Vector3(width * 0.21, 0.15, 0.25), PRODUCE[(i + j) % PRODUCE.size()])
		elif kind == "clothes":
			StreetParts.box(st, xf, Vector3(at, y + low + 0.27, z), Vector3(0.23, 0.52, shallow), paint)
			StreetParts.box(st, xf, Vector3(at, y + low + 0.59, z), Vector3(0.14, 0.16, shallow * 0.8), PLASTER)
		else:
			for j in 3:
				var h := 0.13 + 0.095 * ((i + j) % 3)
				StreetParts.box(st, xf, Vector3(at + width * (j - 1) * 0.28, y + low + h * 0.5, z), Vector3(width * 0.18, h, shallow * 0.64), DISPLAY[(i + j) % DISPLAY.size()])
		if kind == "cafe" or kind == "office":
			var lamp_y := opening.end.y - 0.58 - 0.1 * (i % 2)
			StreetParts.box(st, xf, Vector3(at, lamp_y + 0.27, z), Vector3(0.06, 0.5, 0.06), IRON)
			StreetParts.box(st, xf, Vector3(at, lamp_y, z), Vector3(0.27, 0.13, 0.18), light, Models.LIT_WINDOW)
		if kind == "cafe" and span >= 1.2:
			var stool := Vector3(at + width * 0.49, y, z + span * 0.18)
			StreetParts.box(st, xf, stool + Vector3.UP * 0.20, Vector3(0.08, 0.40, 0.08), IRON)
			StreetParts.box(st, xf, stool + Vector3.UP * 0.43, Vector3(0.31, 0.08, 0.31), paint)


## Fascias sit proud of the glass and blade lettering reads from either driving direction.
static func _sign(st: SurfaceTool, xf: Transform3D, at: Vector3, w: float, h: float, label: String, paint: Color, ink: Color, lit: bool) -> void:
	StreetParts.box(st, xf, at, Vector3(w, h, 0.16), paint)
	if not label.is_empty():
		_letters(st, xf, label, at + Vector3.BACK * 0.12, w - 0.22, h * 0.095, ink, Models.LIT_SIGN if lit else Models.FIXED)


## Use the owner's pixel font for both emissive shop lettering and matte paint on plaster.
static func _letters(st: SurfaceTool, xf: Transform3D, label: String, at: Vector3, room: float, pixel: float, ink: Color, part: float) -> void:
	var width := PixelFont.width(label)
	var px := minf(pixel, room / width)
	var origin := at + Vector3(-width * px * 0.5, (PixelFont.BODY + 3.5) * px, 0)
	PixelFont.add_quads(st, label, xf * origin, xf.basis.x, Vector3.DOWN, px, ink, part)


## A cantilevered sign with the foot clear of traffic, read top to bottom on both faces.
static func _blade(st: SurfaceTool, xf: Transform3D, foot: Vector3, label: String, paint: Color, ink: Color) -> void:
	var centre := foot + Vector3(0, 2.0, 0.71)
	for y: float in [0.24, 3.46]:
		StreetParts.box(st, xf, foot + Vector3(0, y, -0.11), Vector3(0.12, 0.09, 0.62), IRON)
	StreetParts.box(st, xf, centre, Vector3(0.14, 4.0, 1.2), paint)
	var pitch := minf(0.68, 3.50 / label.length())
	for side: float in [-1.0, 1.0]:
		var own := xf * Transform3D(Basis(Vector3.UP, side * PI * 0.5), centre + Vector3.RIGHT * side * 0.082)
		for s: float in [-1.0, 1.0]:
			_column(st, own, Vector3(s * 0.55, -1.935, 0), Vector3(s * 0.55, 1.935, 0), 0.016, 0.016, ink, 5, Models.LIT_SIGN)
			_column(st, own, Vector3(-0.55, s * 1.935, 0), Vector3(0.55, s * 1.935, 0), 0.016, 0.016, ink, 5, Models.LIT_SIGN)
		for i in label.length():
			var y := (float(label.length() - 1) * 0.5 - i) * pitch
			_letters(st, own, label[i], Vector3(0, y, 0), 0.94, pitch / 11.0, ink, Models.LIT_SIGN)


## Six limestone storeys. A wider, darker bay interrupts ranks of narrow French windows.
## The two pavilion floors pull back behind the low terrace parapet across the top.
static func _residential(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary) -> void:
	var rhythm := str(row["rhythm"])
	var pitch := length / rhythm.length()
	var seed := int(row.get("seed", 0))
	var storey := 2.94
	var terrace := BASE_TOP + 6.0 * storey
	var face := float(row["upper"]) + 0.28
	var stepped := face - 0.91
	for r in 6:
		var y := BASE_TOP + storey * r
		_solid(st, xf, Vector3(0, y + 0.025, BACK), Vector3(length, y + 0.42, face + 0.08), PALE_STONE)
		_solid(st, xf, Vector3(0, y + 2.72, BACK + 0.035), Vector3(length, y + storey, face + 0.045), PALE_PIER.darkened(0.04))
		for i in rhythm.length():
			var p := rhythm[i]
			var wide := pitch * (0.85 if p == "L" else 0.61 if p == "F" else 0.39)
			var cx := (i + 0.5) * pitch
			var reveal := minf(face - 0.36, 0.48) if p == "L" else face - 0.25
			_solid(st, xf, Vector3(i * pitch + 0.025, y + 0.45, BACK), Vector3(cx - wide * 0.5, y + 2.69, face), PALE_STONE)
			_solid(st, xf, Vector3(cx + wide * 0.5, y + 0.45, BACK + 0.03), Vector3((i + 1) * pitch - 0.025, y + 2.69, face - 0.028), PALE_STONE.darkened(0.035 * (i % 3)))
			var tint := DARK_GLASS if p == "L" else GLASS
			if p == "L":
				_solid(st, xf, Vector3(cx - wide * 0.5, y + 0.47, reveal), Vector3(cx + wide * 0.5, y + 0.57, face + 0.05), PALE_BASE)
				StreetParts.box(st, xf, Vector3(cx, y + 0.86, face - 0.035), Vector3(wide - 0.12, 0.60, 0.065), DARK_GLASS.lightened(0.13))
				StreetParts.box(st, xf, Vector3(cx, y + 1.19, face + 0.02), Vector3(wide, 0.065, 0.08), FRAME)
			_window(st, xf, Vector3(cx, y + 0.55, reveal), Vector2(wide - 0.10, 2.03), tint, (r * 3 + i + seed) % 4 == 0)
	_solid(st, xf, Vector3(0, terrace + 0.032, -0.54), Vector3(length, terrace + 0.24, face + 0.13), PALE_PIER)
	_solid(st, xf, Vector3(0.04, terrace + 0.27, face - 0.045), Vector3(length - 0.04, terrace + 0.69, face + 0.065), PALE_BASE)
	var bays := maxi(3, roundi(length / 4.2))
	var bay := length / bays
	for r in 2:
		var y := terrace + 0.27 + r * 2.74
		_solid(st, xf, Vector3(0, y, BACK - 0.07), Vector3(length, y + 0.27, stepped + 0.16), PALE_PIER)
		for i in bays:
			var x := bay * i
			StreetParts.box(st, xf, Vector3(x + 0.13, y + 1.53, (BACK + stepped) * 0.5), Vector3(0.25, 2.42, stepped - BACK + 0.17), PALE_PIER)
			_window(st, xf, Vector3(x + bay * 0.5 + 0.12, y + 0.36, stepped - 0.11), Vector2(bay - 0.32, 2.26), GLASS.lightened(0.07), (r + i + seed) % 5 == 0)
		StreetParts.box(st, xf, Vector3(length - 0.13, y + 1.53, (BACK + stepped) * 0.5), Vector3(0.25, 2.42, stepped - BACK + 0.17), PALE_PIER)
	_solid(st, xf, Vector3(0, 30.52, -0.55), Vector3(length, 30.83, stepped + 0.22), PALE_PIER)


## The offset street and courtyard planes meet at a thick stone jamb. Its ledges step down
## with the glazing so a drone can see the turn without looking into the film shell.
static func _residential_corner(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary) -> void:
	var side: Array = row["corner"]
	var right := str(side[0]) == "right"
	var x := length if right else 0.0
	var ground_end := float(side[1]) + 0.52
	var upper_end := float(side[2]) + 0.52
	var shop := float(row["face"])
	var upper := float(row["upper"])
	var terrace := BASE_TOP + 6.0 * 2.94
	var jamb := xf.translated_local(Vector3(x, 0, 0))
	var spans: Array[Vector2] = [Vector2(ground_end, shop + 0.09), Vector2(upper_end, upper + 0.10),
		Vector2(upper_end + 0.27, upper + 0.25), Vector2(upper_end - 0.60, upper - 0.60)]
	var bands: Array[Vector2] = [Vector2(-0.17, 3.79), Vector2(3.82, BASE_TOP), Vector2(BASE_TOP + 0.025, terrace + 0.24), Vector2(terrace + 0.27, 30.83)]
	for i in spans.size():
		var span := spans[i]
		var band := bands[i]
		var a := -0.085 if right else -span.x
		var b := span.x if right else 0.085
		_solid(st, jamb, Vector3(a, band.x, -0.71), Vector3(b, band.y, span.y), PALE_PIER if i < 2 else PALE_STONE)


## A window has a dark foot, a diffuse upper room and a narrow strip of ceiling light.
static func _window(st: SurfaceTool, xf: Transform3D, at: Vector3, size: Vector2, glass: Color, lit: bool, light := WARM) -> void:
	var w := size.x
	var h := size.y
	StreetParts.box(st, xf, at + Vector3(0, h * 0.5, 0), Vector3(w, h, 0.065), glass)
	if lit:
		StreetParts.box(st, xf, at + Vector3(0, h * 0.59, 0.075), Vector3(w * 0.83, h * 0.49, 0.05), light.darkened(0.28), Models.LIT_WINDOW)
		StreetParts.box(st, xf, at + Vector3(0, h * 0.92, 0.078), Vector3(w * 0.78, 0.095, 0.045), light, Models.LIT_WINDOW)
	else:
		StreetParts.box(st, xf, at + Vector3(-w * 0.19, h * 0.52, 0.07), Vector3(w * 0.28, h * 0.78, 0.04), glass.lightened(0.055))
	StreetParts.box(st, xf, at + Vector3(0, h * 0.51, 0.14), Vector3(0.07, h, 0.08), FRAME)
	StreetParts.box(st, xf, at + Vector3(0, h * 0.29, 0.135), Vector3(w, 0.06, 0.095), FRAME)


## Closed masonry and small iron balconies sit in front of the two mapped ruin shells.
static func _tenement(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary) -> void:
	var cols := int(row["cols"])
	var floors := int(row["floors"])
	var pitch := length / cols
	var storey := (float(row["height"]) - 3.25) / floors
	var boarded := bool(row.get("boarded", false))
	var lit_col := int(row.get("lit_col", -1))
	var lit_floor := int(row.get("lit_floor", -1))
	for r in floors:
		var y := 3.15 + storey * r
		if r < 3 or not boarded:
			StreetParts.box(st, xf, Vector3(length * 0.5, y + 0.23, 0.56), Vector3(length, 0.12, 0.14), STONE)
		for i in cols:
			var x := (i + 0.5) * pitch
			var w := pitch * (0.42 if boarded else 0.53)
			var h := storey * 0.66
			var color := BRICK.darkened(0.16 + 0.08 * (i % 3)) if boarded else DARK_GLASS
			StreetParts.box(st, xf, Vector3(x, y + 0.58 + h * 0.5, 0.58), Vector3(w + 0.24, h + 0.24, 0.14), PLASTER.lightened(0.09 if not boarded else 0.0))
			if boarded:
				StreetParts.box(st, xf, Vector3(x, y + 0.58 + h * 0.5, 0.72), Vector3(w, h, 0.09), color)
				for j in 2:
					StreetParts.box(st, xf, Vector3(x, y + 0.58 + (j + 1) * h / 3.0, 0.80), Vector3(w * 0.93, 0.095, 0.045), color.darkened(0.13))
			else:
				_window(st, xf, Vector3(x, y + 0.58, 0.73), Vector2(w, h), color, i == lit_col and r == lit_floor)
				if (i in [1, 4] and r in [0, 1]) or (i == 2 and r == 2):
					StreetParts.balcony(st, xf.translated_local(Vector3(x, 0, 0)), y + 0.47, w + 0.53, 0.68, "iron", IRON)
			_flake(st, xf, Vector2(x + pitch * 0.32, y + storey * 0.55), Vector2(pitch * 0.24, storey * 0.79), i * 13 + r * 31, TENEMENT_SHELL + 0.035)
			_flake(st, xf, Vector2(x - pitch * 0.22, y + storey * 0.87), Vector2(pitch * 0.39, storey * 0.14), i * 35 + r * 7 + 1, TENEMENT_SHELL + 0.046)
	StreetParts.box(st, xf, Vector3(length * 0.5, float(row["height"]) - 0.14, 0.29), Vector3(length, 0.25, 0.85), STONE)
	_graffiti_wall(st, xf, length, str(row["tag"]), boarded)


## Jagged patches turn through a few shades to show missing layers of limewash.
static func _flake(st: SurfaceTool, xf: Transform3D, at: Vector2, size: Vector2, seed: int, z: float) -> void:
	var mid := Vector3(at.x, at.y, z)
	var rim: Array[Vector3] = []
	for i in 7:
		var a := TAU * i / 7.0
		var scale := 0.24 + 0.24 * float(posmod(seed + i * 17 + i * i * 11, 19)) / 18.0
		rim.append(mid + Vector3(cos(a) * size.x * scale, sin(a) * size.y * scale, 0.0))
	for i in rim.size():
		var paint: Color = FLAKES[(seed + i / 3) % FLAKES.size()]
		StreetParts.tri(st, xf, mid, rim[i], rim[(i + 1) % rim.size()], paint)


## A capped wall in front of the shuttered ground storey carries original, unlit tags.
static func _graffiti_wall(st: SurfaceTool, xf: Transform3D, length: float, tag: String, boarded: bool) -> void:
	var height := 2.22 if boarded else 2.04
	_solid(st, xf, Vector3(0.04, -0.15, 0.60), Vector3(length - 0.04, height, 0.96), PLASTER.darkened(0.13))
	_solid(st, xf, Vector3(0.07, height - 0.12, 0.57), Vector3(length - 0.07, height + 0.055, 1.04), STONE)
	StreetParts.box(st, xf, Vector3(length * 0.5, 3.02, 0.92), Vector3(length - 0.16, 0.11, 0.91), FRAME)
	for i in roundi(length / 1.6):
		var x := (i + 0.5) * length / roundi(length / 1.6)
		Props.beam(st, xf * Vector3(x, 2.74, 0.60), xf * Vector3(x, 3.00, 1.30), 0.055, 0.05, IRON)
		_flake(st, xf, Vector2(x, 0.42 + (i % 3) * 0.59), Vector2(1.12, 0.72), i * 51, 0.995)
	var mid := Vector3(length * 0.52, 1.11, 1.05)
	_letters(st, xf, tag, mid + Vector3(0.15, -0.13, 0), length * 0.78, 0.17, IRON, Models.FIXED)
	_letters(st, xf, tag, mid + Vector3(0.08, -0.07, 0.032), length * 0.78, 0.17, TAG_BLUE if boarded else TAG_LILAC, Models.FIXED)
	_letters(st, xf, tag, mid + Vector3(0, 0, 0.065), length * 0.78, 0.17, TAG_CHALK, Models.FIXED)
	StreetParts.disc(st, xf, Vector2(length * 0.15, 0.66), Vector2(0.53, 0.37), 1.08, TAG_BLUE, 7)
	StreetParts.disc(st, xf, Vector2(length * 0.87, 1.44), Vector2(0.32, 0.40), 1.08, TAG_LILAC, 6)


## The glass office bands span the stone base. Only the middle segment has the four-column portal.
static func _office(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary) -> void:
	if bool(row.get("portal", false)):
		_portal(st, xf, length)
	else:
		_shops(st, xf, length, row, BASE_TOP)
		for i in roundi(length / 2.55) + 1:
			var x := lerpf(0.20, length - 0.20, float(i) / roundi(length / 2.55))
			StreetParts.box(st, xf, Vector3(x, 4.93, 2.97), Vector3(0.34, 4.0, 0.30), PIER)
	var bays := maxi(3, roundi(length / 1.65))
	var pitch := length / bays
	for r in 9:
		var y := 7.18 + 3.31 * r
		_solid(st, xf, Vector3(0, y, BACK), Vector3(length, y + 0.40, 0.94), STONE.lightened(0.09))
		for i in bays:
			var x := pitch * (i + 0.5)
			var tint := OFFICE_GLASS.lightened(0.035 * ((i * 3 + r * 5) % 5))
			var lit := (r * 7 + i * 3 + int(row.get("seed", 0))) % 11 in [0, 1]
			_window(st, xf, Vector3(x, y + 0.43, 0.66), Vector2(pitch - 0.09, 2.49), tint, lit, COOL)
			StreetParts.box(st, xf, Vector3(x, y + 3.11, 0.67), Vector3(pitch - 0.09, 0.31, 0.11), tint.darkened(0.1))
			StreetParts.box(st, xf, Vector3(pitch * i + 0.043, y + 1.82, 0.87), Vector3(0.078, 2.77, 0.11), FRAME)
	for x: float in [0.19, length - 0.19]:
		_solid(st, xf, Vector3(x - 0.17, BASE_TOP + 0.03, -0.37), Vector3(x + 0.17, 37.27, 1.15), OFFICE_GLASS.darkened(0.12))
		StreetParts.box(st, xf, Vector3(x, 22.10, 1.22), Vector3(0.085, 30.08, 0.10), FRAME.lightened(0.28))
	_solid(st, xf, Vector3(0.03, 37.05, -0.55), Vector3(length - 0.03, 37.36, 1.01), STONE)


## The portico's walls, stairs and canopy surround a bright hall set back behind its four columns.
static func _portal(st: SurfaceTool, xf: Transform3D, length: float) -> void:
	var mid := length * 0.5
	var w := length - 1.6
	_room(st, xf, Rect2(0.80, 0.32, w, 6.43), Vector2(BACK, 4.44), "lobby", "cool")
	for i in 4:
		var x := mid + (float(i) / 3.0 - 0.5) * (w - 1.34)
		_column(st, xf, Vector3(x, 0.26, 5.40), Vector3(x, 6.9, 5.40), 0.31, 0.27, PIER, 8)
		StreetParts.box(st, xf, Vector3(x, 0.18, 5.40), Vector3(0.78, 0.34, 0.78), STONE)
	for s: float in [-1, 1]:
		StreetParts.box(st, xf, Vector3(mid + s * (mid - 0.38), 3.47, 2.75), Vector3(0.70, 6.95, 5.00), STONE)
	for i in 3:
		_solid(st, xf, Vector3(mid - w * 0.39, -0.03, 4.40 + 0.24 * i), Vector3(mid + w * 0.39, 0.35 - 0.11 * i, 4.60 + 0.24 * i), PAVING.lightened(0.08 * i))
	_solid(st, xf, Vector3(0, 6.89, -0.36), Vector3(length, 7.16, 5.94), STONE)
	StreetParts.box(st, xf, Vector3(mid, 6.77, 5.51), Vector3(w * 0.79, 0.09, 0.13), COOL, Models.LIT_WINDOW)


## The pale loggia grid uses deep sills and frames at the first four floors. The high rows
## share the same concrete floor bands and piers, with flat rail panels and glazing.
static func _north_balconies(st: SurfaceTool, xf: Transform3D, length: float, row: Dictionary) -> void:
	var rhythm := str(row["rhythm"])
	var height := float(row["height"])
	var seed := int(row["seed"])
	var storey := (height - NORTH_BASE_TOP) / NORTH_ROWS
	var pitch := length / rhythm.length()
	for i in rhythm.length() + 1:
		var x := clampf(i * pitch, 0.10, length - 0.10)
		_solid(st, xf, Vector3(x - 0.10, NORTH_BASE_TOP, 0.49), Vector3(x + 0.10, height, 1.36), LOGGIA_CONCRETE)
	for r in NORTH_ROWS:
		var y := NORTH_BASE_TOP + storey * r
		_solid(st, xf, Vector3(0, y, 0.47), Vector3(length, y + 0.18, 1.37), LOGGIA_CONCRETE)
		for i in rhythm.length():
			var x := (i + 0.5) * pitch
			var is_balcony := rhythm[i] == "B"
			var w := pitch * (0.85 if is_balcony else 0.60)
			var lit := hash(Vector3i(i, r, seed)) % 5 == 0
			var glass := Vector3(x, y + (0.33 if is_balcony else 0.87), 0.67)
			var tall := 2.30 if is_balcony else 1.50
			if r < 4:
				_window(st, xf, glass, Vector2(w, tall), GLASS, lit, WARM.darkened(0.30))
			else:
				_north_pane(st, xf, glass + Vector3.UP * tall * 0.5, w, tall, lit)
			if is_balcony:
				var rail := Vector3(x, y + 0.60, 1.35)
				var panel := LOGGIA_PANEL.lightened(0.025 * ((i + 2 * r) % 3))
				if r < 4:
					StreetParts.box(st, xf, rail, Vector3(pitch - 0.16, 0.86, 0.10), panel)
					StreetParts.box(st, xf, rail + Vector3(0, 0.43, 0), Vector3(pitch - 0.16, 0.055, 0.12), LOGGIA_CONCRETE)
				else:
					StreetParts.pane(st, xf, rail, pitch - 0.16, 0.86, panel)
	_solid(st, xf, Vector3(0, height - 0.21, -0.44), Vector3(length, height, 1.39), LOGGIA_CONCRETE)


## The west end has the same backing concrete with narrow punched windows and a plain roof edge.
static func _north_end(st: SurfaceTool, xf: Transform3D, length: float, height: float) -> void:
	var storey := (height - NORTH_BASE_TOP) / NORTH_ROWS
	for r in NORTH_ROWS:
		var y := NORTH_BASE_TOP + storey * (r + 0.51)
		_north_pane(st, xf, Vector3(length * 0.69, y, 0.56), 1.08, 1.26, r in [2, 8])
		if r % 3 == 1:
			_north_pane(st, xf, Vector3(length * 0.28, y, 0.56), 0.89, 1.26, r == 10)
	_solid(st, xf, Vector3(0, height - 0.21, -0.10), Vector3(length, height, 0.55), LOGGIA_CONCRETE)


## Flat glass, plus a dark mullion to keep the room light in individual windows.
static func _north_pane(st: SurfaceTool, xf: Transform3D, centre: Vector3, width: float, height: float, lit: bool) -> void:
	var tint := WARM.darkened(0.39) if lit else GLASS
	StreetParts.pane(st, xf, centre, width, height, tint, Models.LIT_SIGN if lit else Models.FIXED)
	StreetParts.pane(st, xf, centre + Vector3.BACK * 0.015, 0.062, height, FRAME)


## A street tree has five to eight separated crowns on visible forks. Position selects one
## of three silhouettes and rotates it so a row of trunks does not read as repeated stamps.
static func _nighttree(st: SurfaceTool, xf: Transform3D, height: float) -> void:
	var seed := absi(roundi(xf.origin.x * 13.0 + xf.origin.z * 29.0))
	var shape := seed % 3
	var own := xf.rotated_local(Vector3.UP, float(seed % 73) * TAU / 73.0)
	var fork := Vector3(0.11, height * (0.40 + shape * 0.025), -0.12)
	var crown := Vector3(-0.16, height * 0.84, 0.12)
	_column(st, own, Vector3.DOWN * 0.13, fork, 0.25, 0.17, BARK)
	_column(st, own, fork - Vector3.UP * 0.09, crown, 0.16, 0.05, BARK)
	var palette: Color = LEAVES[(seed / 3) % LEAVES.size()]
	_clump(st, own, crown, Vector3(1.02 + 0.17 * shape, height * 0.16, 1.12), 0.28, palette)
	for i in 3:
		var a := TAU * (i / 3.0) + shape * 0.38
		var radius := (1.02 + 0.31 * shape) * (1.0 + 0.20 * i)
		var tip := Vector3(cos(a) * radius, height * (0.70 - i * 0.045), sin(a) * radius)
		_column(st, own, fork - Vector3.UP * (0.09 + i * 0.23), tip, 0.12, 0.045, BARK.lightened(i * 0.035))
		_clump(st, own, tip, Vector3(0.99 + i * 0.12, height * 0.115, 0.91 + shape * 0.13), a, palette.darkened(i * 0.068))
		var away := a + 0.6 * (-1 if i % 2 else 1)
		var twig := tip + Vector3(cos(away) * 0.93, height * (0.11 + i * 0.012), sin(away) * 0.93)
		_column(st, own, tip.lerp(fork, 0.32), twig, 0.076, 0.035, BARK)
		_clump(st, own, twig, Vector3(0.77, height * 0.10, 0.77 + 0.12 * i), away, palette.lightened(0.055 * (i + 1)))


## A capped, tapered pole. A narrow fork has five sides; the office pilasters are rounder.
static func _column(st: SurfaceTool, xf: Transform3D, base: Vector3, top: Vector3, r0: float, r1: float, paint: Color,
		n := 5, part := Models.FIXED) -> void:
	var up := (top - base).normalized()
	var right := up.cross(Vector3.BACK).normalized()
	var across := right.cross(up).normalized()
	for i in n:
		var a := TAU * float(i) / n
		var b := TAU * (i + 1.0) / n
		var p := right * cos(a) + across * sin(a)
		var q := right * cos(b) + across * sin(b)
		var k := base + p * r0
		var l := base + q * r0
		var m := top + p * r1
		var o := top + q * r1
		_face(st, xf, k, l, o, p + q, paint, part)
		_face(st, xf, k, o, m, p + q, paint, part)
		_face(st, xf, base, l, k, -up, paint, part)
		_face(st, xf, top, m, o, up, paint, part)


## A crown has two uneven rings and closed tips. Its facets get just enough value change to read at night.
static func _clump(st: SurfaceTool, xf: Transform3D, at: Vector3, radius: Vector3, yaw: float, paint: Color) -> void:
	const SIDES := 6
	var bottom: Array[Vector3] = []
	var top: Array[Vector3] = []
	for i in SIDES:
		var a := TAU * i / SIDES + yaw
		var reach := 0.82 + 0.07 * ((i * 7) % 4)
		bottom.append(at + Vector3(cos(a) * radius.x * reach, -radius.y * (0.41 + 0.09 * (i % 3)), sin(a) * radius.z * reach))
		top.append(at + Vector3(cos(a + 0.24) * radius.x * (reach - 0.18), radius.y * (0.46 + 0.09 * (i % 2)), sin(a + 0.24) * radius.z * (reach - 0.18)))
	var tip := at + Vector3(radius.x * 0.19, radius.y, -radius.z * 0.16)
	var foot := at + Vector3(-radius.x * 0.12, -radius.y * 0.91, radius.z * 0.13)
	for i in SIDES:
		var j := (i + 1) % SIDES
		var out := (bottom[i] + bottom[j]) * 0.5 - at
		var shade := paint.darkened(0.035 * (i % 5))
		_face(st, xf, bottom[i], bottom[j], top[j], out, shade)
		_face(st, xf, bottom[i], top[j], top[i], out, shade.lightened(0.027))
		_face(st, xf, top[i], top[j], tip, Vector3.UP, paint.lightened(0.052 * (i % 3)))
		_face(st, xf, bottom[j], bottom[i], foot, Vector3.DOWN, shade.darkened(0.12))


## Point the actual facet normal away from the solid, using `outside` only to pick its sign.
static func _face(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, outside: Vector3, paint: Color,
		part := Models.FIXED) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(outside) < 0.0:
		n = -n
	Props.tri(st, xf * a, xf * b, xf * c, xf.basis * n, paint, part)


## Clipped hedges have a dark, low foot and a continuous bevel along the crown.
static func _hedge(st: SurfaceTool, xf: Transform3D, length: float) -> void:
	StreetParts.box(st, xf, Vector3(0, 0.22, 0), Vector3(length, 0.54, 0.88), HEDGE.darkened(0.10))
	var n := ceili(length / 2.3)
	var pitch := length / n
	for i in n:
		var a := pitch * (i - n * 0.5)
		var b := a + pitch
		var top := 0.63 + 0.04 * (i % 2)
		StreetParts.box(st, xf, Vector3((a + b) * 0.5, 0.49, 0), Vector3(pitch - 0.05, 0.32, 0.77), HEDGE)
		StreetParts.box(st, xf, Vector3((a + b) * 0.5, top, 0), Vector3(pitch - 0.10, 0.11, 0.62), HEDGE.lightened(0.07 + 0.025 * (i % 3)))


## A short black street post with a shallow bevel at the cap, as in the ONZ photos.
static func _bevel_post(st: SurfaceTool, xf: Transform3D, x: float) -> void:
	_column(st, xf, Vector3(x, -0.10, 0), Vector3(x, 0.79, 0), 0.061, 0.057, IRON, 6)
	_column(st, xf, Vector3(x, 0.764, 0), Vector3(x, 0.88, 0), 0.058, 0.043, FRAME, 6)


## Position the art on the city shelter's existing case. The empty platform at ONZ gets a whole shelter.
static func _tramstop(st: SurfaceTool, xf: Transform3D, row: Dictionary) -> void:
	var existing := bool(row.get("existing", false))
	if not existing:
		StreetParts.box(st, xf, Vector3(0, 2.53, 0.08), Vector3(4.30, 0.14, 1.91), FRAME)
		StreetParts.box(st, xf, Vector3(0, 2.46, -0.90), Vector3(4.23, 0.17, 0.08), TRAM_RED)
		for x: float in [-2.10, 2.10]:
			for z: float in [-0.77, 0.93]:
				StreetParts.box(st, xf, Vector3(x, 1.21, z), Vector3(0.09, 2.49, 0.09), TRAM_RED)
		StreetParts.box(st, xf, Vector3(0, 1.26, 0.92), Vector3(4.10, 2.15, 0.06), TRAM_GLASS.darkened(0.31))
		StreetParts.box(st, xf, Vector3(-2.10, 1.26, 0.08), Vector3(0.06, 2.15, 1.57), TRAM_GLASS.darkened(0.25))
		for x: float in [-0.67, 0.67]:
			StreetParts.box(st, xf, Vector3(x, 1.28, 0.98), Vector3(0.08, 2.24, 0.08), FRAME)
		StreetParts.box(st, xf, Vector3(-0.33, 0.46, 0.61), Vector3(2.42, 0.09, 0.39), OAK)
		for x: float in [-1.26, 0.59]:
			StreetParts.box(st, xf, Vector3(x, 0.21, 0.61), Vector3(0.09, 0.42, 0.27), FRAME)
		StreetParts.box(st, xf, Vector3(2.08, 1.22, 0.10), Vector3(0.14, 1.90, 1.34), FRAME)
		StreetParts.box(st, xf, Vector3(0, 2.18, 0.96), Vector3(3.83, 0.09, 0.06), TRAM_GLASS)
	if not existing or bool(row.get("roof_light", false)):
		StreetParts.box(st, xf, Vector3(-0.12, 2.39, -0.38), Vector3(3.48, 0.075, 0.12), COOL, Models.LIT_WINDOW)
	for side: float in [-1, 1]:
		var frame := xf * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3(2.08 + side * 0.10, 1.32, 0.10))
		_poster(st, frame, side > 0.0)


## Opposite sides of the case carry different original geometric posters for a night tram and a record night.
static func _poster(st: SurfaceTool, xf: Transform3D, night: bool) -> void:
	var paper := POSTER_BLUE if night else POSTER_PINK
	var ink := POSTER_MINT if night else POSTER_ORANGE
	StreetParts.pane(st, xf, Vector3.ZERO, 1.19, 1.63, paper, Models.LIT_SIGN)
	StreetParts.disc(st, xf, Vector2(-0.13, 0.24), Vector2(0.30, 0.31), 0.01, ink, 11, Models.LIT_SIGN)
	if night:
		StreetParts.pane(st, xf, Vector3(0.12, -0.10, 0.02), 0.73, 0.32, TRAM_RED, Models.LIT_SIGN)
		for i in 3:
			StreetParts.pane(st, xf, Vector3(-0.10 + i * 0.18, -0.06, 0.03), 0.11, 0.13, ink, Models.LIT_SIGN)
	else:
		StreetParts.disc(st, xf, Vector2(-0.13, 0.24), Vector2(0.20, 0.21), 0.02, paper.darkened(0.48), 10, Models.LIT_SIGN)
		StreetParts.disc(st, xf, Vector2(-0.13, 0.24), Vector2(0.075, 0.075), 0.03, ink, 8, Models.LIT_SIGN)
	_letters(st, xf, "NOC" if night else "TON", Vector3(0, -0.46, 0.02), 1.01, 0.055, ink, Models.LIT_SIGN)
