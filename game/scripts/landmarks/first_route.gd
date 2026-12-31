extends "res://scripts/landmarks/shared.gd"
## The houses a new player passes on the first delivery (F, 2026-12-24: the start and the first route
## to the level of the reel places): Marszałkowska 136 on the far corner of Świętokrzyska, and
## Świętokrzyska 30, the long block behind the first customer. Both were plain photo fronts under a
## blank roof. Specs: docs/landmarks/specs/marsz136.md and swieto30.md.


# --- Marszałkowska 136 -------------------------------------------------------------------------

## The mapped outline split where the corner block steps up over the wing (a mapped corner on both
## sides). `M136_WALL` is the corner block over its base: the portico's 1.2 m stands out of it.
const M136_CORNER: Array[Vector2] = [Vector2(-1034.8, -168.0), Vector2(-1035.9, -171.1), Vector2(-1037.2, -170.7),
		Vector2(-1041.7, -183.3), Vector2(-1040.6, -183.7), Vector2(-1041.8, -186.9), Vector2(-1031.1, -190.5),
		Vector2(-1028.3, -183.5), Vector2(-1023.5, -171.6)]
const M136_WALL: Array[Vector2] = [Vector2(-1034.8, -168.0), Vector2(-1041.8, -186.9), Vector2(-1031.1, -190.5),
		Vector2(-1028.3, -183.5), Vector2(-1023.5, -171.6)]
const M136_WING: Array[Vector2] = [Vector2(-1023.5, -171.6), Vector2(-1028.3, -183.5), Vector2(-1018.2, -186.9),
		Vector2(-1007.0, -190.2), Vector2(-994.2, -194.3), Vector2(-989.7, -182.3)]
const M136_STONE := Color("#d8d3c6")
const M136_BASE := Color("#c6bfaf")
const M136_PALE := Color("#efece2")   # the portico's columns and slabs, painted white
const M136_LINE := Color("#8f8a7c")   # the dark string courses
const M136_ROOF := Color("#686a6b")
const M136_FRAME := Color("#e9e7df")
const M136_IRON := Color("#3b3d3f")
const M136_CLARET := Color("#a02630")
const M136_PLINTH := Color("#969083")
const M136_INK := Color("#313735")
const M136_LETTERS := Color("#fff2dc")
## Straight strokes replace the busiest stepped PixelFont glyphs on these small fascias.
## Each stroke lists four corners in half-pixel units on the same 5 × 7 body.
const M136_SIGN_STROKES := {
	"C": [[0, 0, 2, 0, 2, 14, 0, 14], [2, 12, 10, 12, 10, 14, 2, 14], [2, 0, 10, 0, 10, 2, 2, 2]],
	"I": [[2, 0, 4, 0, 4, 14, 2, 14]],
	"J": [[0, 0, 8, 0, 8, 2, 0, 2], [0, 2, 2, 2, 2, 5, 0, 5], [6, 2, 8, 2, 8, 14, 6, 14]],
	"K": [[0, 0, 2, 0, 2, 14, 0, 14], [2, 7, 4.6, 7, 10, 14, 7.4, 14], [7.4, 0, 10, 0, 4.6, 7, 2, 7]],
	"M": [[0, 0, 2, 0, 2, 14, 0, 14], [8, 0, 10, 0, 10, 14, 8, 14],
		[2, 10, 5, 4, 5, 8, 2, 14], [5, 4, 8, 10, 8, 14, 5, 8]],
	"N": [[0, 0, 2, 0, 2, 14, 0, 14], [8, 0, 10, 0, 10, 14, 8, 14], [2, 10, 8, 0, 8, 4, 2, 14]],
	"R": [[0, 0, 2, 0, 2, 14, 0, 14], [2, 12, 10, 12, 10, 14, 2, 14],
		[8, 8, 10, 8, 10, 12, 8, 12], [2, 6, 10, 6, 10, 8, 2, 8], [7.5, 0, 10, 0, 7.4, 6, 4.9, 6]],
	"W": [[0, 14, 2, 14, 3.1, 3.6, 2.1, 0], [2.1, 0, 3.1, 3.6, 5, 10, 5, 6.4],
		[5, 6.4, 5, 10, 6.9, 3.6, 7.9, 0], [7.9, 0, 6.9, 3.6, 8, 14, 10, 14]],
	"Y": [[4, 0, 6, 0, 6, 7, 4, 7], [4, 7, 6, 7, 2.3, 14, 0, 14], [6, 7, 10, 14, 7.7, 14, 5, 8.89]],
	"Z": [[0, 12, 10, 12, 10, 14, 0, 14], [0, 0, 10, 0, 10, 2, 0, 2], [0, 2, 2.8, 2, 10, 12, 7.2, 12]],
}

## Heights over the ground, read off the photo from the tram track and the 3D view's roof levels.
const M136_FOOT := 8.0       # top of the two-storey base
const M136_MID := 15.0       # the portico's middle slab
const M136_HEAD := 22.0      # the portico's terrace
const M136_TOP := 29.2       # the corner block's cornice
const M136_WING_TOP := 27.6


func _find_marsz136() -> void:
	var outline := PackedVector2Array(M136_CORNER.slice(0, 8) + M136_WING.slice(2) + M136_WING.slice(0, 1))
	_add_site("marsz136", [outline, _circle(Vector2(-1021.1, -183.3), 0.65, 4), _circle(Vector2(-1015.8, -181.2), 0.65, 4)])
	if not sites.is_empty() and sites[-1]["key"] == "marsz136":
		sites[-1]["replaces_photo_fronts"] = ["b754"]
		sites[-1]["quiet"] = true


func _build_marsz136(_site: Dictionary) -> void:
	var corner := kit_ccw(PackedVector2Array(M136_CORNER))
	var wall := kit_ccw(PackedVector2Array(M136_WALL))
	var wing := kit_ccw(PackedVector2Array(M136_WING))
	var g := _ground_under(wall)
	_g = g
	var none := Color(0, 0, 0, 0)
	_prism(corner, g - 0.4, g + M136_FOOT, M136_BASE, M136_PALE.darkened(0.15), M_STONE, M_STONE)
	_prism(wall, g + M136_FOOT, g + M136_TOP, M136_STONE, M136_ROOF, M_STONE, M_STONE)
	_prism(wing, g - 0.4, g + M136_WING_TOP, M136_STONE, M136_ROOF, M_STONE, M_STONE)
	_collide(corner)
	_collide(wing)
	kit_night("flats_warm")
	# The string courses under the first and over every second floor, round the corner block.
	for y: float in [M136_FOOT, M136_MID, M136_HEAD]:
		kit_ledge_ring(wall, g + y - 0.15, 0.2, M136_LINE, 0.12)
	kit_cornice_ring(wall, g + M136_TOP - 0.5, M136_STONE.lightened(0.08), 0.5, 0.55)
	_m136_portico(g)
	_m136_side(g)
	_m136_back(g)
	_roof_plant(wall, func(_p: Vector2) -> float: return g + M136_TOP, 31, 1.6)
	_roof_plant(wing, func(_p: Vector2) -> float: return g + M136_WING_TOP, 32, 1.4)
	_parapet(wing, g + M136_WING_TOP, 0.5, M136_STONE.darkened(0.08))


## Marszałkowska's face: shops in the base, the white portico of two tiers with three bays of
## French windows behind balconies, one window beside it, the attic floors and the balustrade.
func _m136_portico(g: float) -> void:
	var w := kit_front_out(M136_WALL[0], M136_WALL[1], Vector2(-0.94, 0.35))
	# The portico's ends in u, from the mapped corners.
	var p0 := minf(_local(M136_CORNER[1]).x, _local(M136_CORNER[4]).x)
	var p1 := maxf(_local(M136_CORNER[1]).x, _local(M136_CORNER[4]).x)
	var bw := (p1 - p0) / 3.0
	var bays: Array = [p0 + bw * 0.5, p0 + bw * 1.5, p0 + bw * 2.5]
	kit_face(1.37)
	kit_casements(bays, [g + 4.9], 1.7, 1.0, M136_FRAME)
	for y: float in [4.2, 5.4, 6.8]:   # rustication above the new shop piers
		for k in 4:
			_kquad(maxf(p0, p0 + (k - 0.1) * bw), minf(p1, p0 + (k + 0.1) * bw), g + y, g + y + 0.07, 1.39, M136_BASE.darkened(0.16))
	for tier: Array in [[M136_FOOT, M136_MID], [M136_MID, M136_HEAD]]:
		var y0: float = g + float(tier[0])
		var y1: float = g + float(tier[1])
		_kbox(p0, p1, 0.0, 1.45, y1 - 0.55, y1, M136_PALE)
		for k in 4:
			var u := clampf(p0 + k * bw, p0 + 0.35, p1 - 0.35)
			_kbox(u - 0.3, u + 0.3, 0.75, 1.3, y0 - 0.05, y1 - 0.55, M136_PALE)
		kit_face(0.0)
		kit_panes(bays, [y0 + 0.15, y0 + 3.5], 1.7, 2.5, PAL_GLASS_DARK)
		for u: float in bays:
			_kquad(u - bw * 0.5 + 0.3, u + bw * 0.5 - 0.3, y0 + 0.1, y0 + 1.05, 1.05, M136_IRON.lerp(M136_STONE, 0.35))
			_kquad(u - 0.05, u + 0.05, y0 + 0.15, y0 + 6.0, 0.08, M136_FRAME)
	_kquad(p0, p1, g + M136_HEAD, g + M136_HEAD + 1.0, 1.3, M136_IRON.lerp(M136_STONE, 0.35))
	kit_face(0.0)
	# Attic floors over the terrace, and the column of windows on the side away from the crossing.
	kit_casements(bays, [g + M136_HEAD + 0.5, g + M136_HEAD + 3.7], 1.6, 0.75, M136_FRAME)
	var side := (p1 + w) * 0.5 if _w(w, 0.0).distance_to(M136_WALL[1]) < 1.0 else p0 * 0.5
	kit_casements([side], _m136_sills(g), 1.6, 0.6, M136_FRAME)
	kit_attic(0.0, w, g + M136_TOP, M136_PALE.darkened(0.06), 1.2)
	_m136_portico_shops(g)


## The ground-floor bay frame follows the projecting stone base, independently of the upper portico.
func _m136_portico_shops(g: float) -> void:
	var w := kit_front_out(M136_CORNER[2], M136_CORNER[3], Vector2(-0.94, 0.35))
	var bay := w / 3.0
	var house := bay * 0.5
	var bank := bay * 1.5
	var cash := bay * 2.5
	_m136_house_door(house - 0.62)
	var poster := house + 0.77
	var foot := _street_pavement(poster)
	kit_display_window(poster, foot + 0.48, foot + 2.79, 0.61, M136_LINE, PAL_GLASS_DARK)
	_kquad(poster - 0.24, poster + 0.24, foot + 0.83, foot + 1.64, 0.085, Color("#3573ad"))
	_kquad(poster - 0.17, poster + 0.17, foot + 1.32, foot + 1.46, 0.112, Color("#e5edf1"))

	var bank_foot := _street_pavement(bank)
	var head := bank_foot + 3.12
	kit_display_window(bank, bank_foot, head, 0.77, M136_INK, PAL_GLASS_DARK, true, true)
	for u: float in [bank - 1.12, bank + 1.12]:
		kit_display_window(u, _street_pavement(u) + 0.22, head, 0.31, M136_INK, PAL_GLASS_DARK, true)
	var niche := cash + 0.62
	foot = _street_pavement(niche)
	kit_display_window(cash - 0.62, _street_pavement(cash - 0.62) + 0.42, head, 0.82, M136_INK, PAL_GLASS_DARK, true)
	# A lit reveal around the ATM, with a separate screen and cash slot.
	_kquad(niche - 0.40, niche + 0.40, foot + 0.58, foot + 2.62, 0.085, Color("#716357"), M_PAVILION + 0.75)
	_kquad(niche - 0.29, niche + 0.29, foot + 0.64, foot + 1.99, 0.12, Color("#aaaead"))
	_kquad(niche - 0.21, niche + 0.21, foot + 1.46, foot + 1.81, 0.15, Color("#72b8cb"), M_LAMP)
	_kquad(niche - 0.17, niche + 0.17, foot + 1.15, foot + 1.22, 0.15, M136_INK)
	_street_fascia(bay * 2.0, bay - 0.17, head + 0.05, "MILIARDENIUM", M136_CLARET, M136_LETTERS, _m136_letters)

	# The central door and the house opening interrupt the dark stone plinth.
	for span: Vector2 in [Vector2(0.06, house - 1.40), Vector2(house + 0.15, bank - 0.81), Vector2(bank + 0.81, w - 0.06)]:
		_kquad(span.x, span.y, g - 0.16, g + 0.18, 0.027, M136_PLINTH)
	for u: float in [bay, 2.0 * bay]:
		_kquad(u - 0.20, u + 0.20, g + 0.36, g + 3.11, 0.175, M136_BASE.lightened(0.13))
		for course: float in [0.95, 1.59, 2.23, 2.87]:
			_kquad(u - 0.20, u + 0.20, g + course, g + course + 0.045, 0.202, M136_PLINTH)
	kit_ledge(0.06, w - 0.06, g + 4.18, 0.14, M136_LINE, 0.16)


## Pale stone jambs, a glazed fanlight and a door tied to the local pavement.
func _m136_house_door(u: float) -> void:
	var foot := _street_pavement(u)
	_kquad(u - 0.76, u + 0.76, foot, foot + 2.79, 0.027, M136_PALE)
	kit_face(0.028)
	kit_display_window(u, foot, foot + 2.57, 0.59, M136_INK, PAL_GLASS_DARK, false, true)
	kit_face(0.0)


## Sill heights of the six floors over the base.
func _m136_sills(g: float) -> Array:
	var rows: Array = []
	for k in 6:
		rows.append(g + M136_FOOT + 0.95 + k * 3.45)
	return rows


## Świętokrzyska's face: three window columns in the corner block, nine in the wing with a balcony
## on every second floor of the third and seventh. The shops follow their own stone bays.
func _m136_side(g: float) -> void:
	var out := Vector2(0.3, 0.95)
	var w := kit_front_out(M136_WALL[0], M136_WALL[4], out)
	var cols: Array = [w * 0.24, w * 0.55, w * 0.84]
	kit_casements(cols, _m136_sills(g), 1.6, 0.8, M136_FRAME)
	kit_casements(cols, [g + 5.0], 1.6, 1.0, M136_FRAME)
	kit_attic(0.0, w, g + M136_TOP, M136_PALE.darkened(0.06), 1.2)
	_m136_cafe(g, cols)
	w = kit_front_out(M136_WING[0], M136_WING[5], out)
	kit_ledge(0.0, w, g + 7.2, 0.18, M136_LINE, 0.12)
	kit_ledge(0.0, w, g + 23.7, 0.18, M136_LINE, 0.12)
	cols = _spread(0.6, w - 0.6, 9)
	var sills: Array = []
	for k in 6:
		sills.append(g + 8.3 + k * 3.0 + (0.6 if k == 5 else 0.0))
	kit_casements(cols, sills, 1.5, 0.72, M136_FRAME)
	kit_casements(cols, [g + 4.9], 1.5, 0.95, M136_FRAME)
	for c: int in [2, 6]:
		for k: int in [0, 2]:
			kit_balcony_run(float(cols[c]) - 1.5, float(cols[c]) + 1.5, float(sills[k]) - 0.7, Rail.SOLID, M136_STONE, M136_STONE.darkened(0.2), 0.9)
	_m136_wing_shops(g, cols)


## One café in three stone openings. Put the tables by the display windows, clear of the door.
func _m136_cafe(g: float, cols: Array) -> void:
	var middle: float = cols[1]
	var cloth := Color("#e9d9b3")
	_street_shop(middle, 1.40, "KAWA NA ROGU", Color("#504330"), M136_LETTERS, cloth, _m136_letters)
	for i: int in [0, 2]:
		var u: float = cols[i]
		var foot := _street_pavement(u)
		kit_display_window(u, foot + 0.31, foot + 3.12, 1.30, Color("#504330"), PAL_GLASS_DARK, true)
		kit_shop_awning(u, foot + 3.165, 1.39, cloth)
		# Counter and cake stands read inside the warmly lit lower pane.
		_kquad(u - 0.96, u + 0.96, foot + 0.57, foot + 1.04, 0.086, Color("#664634"))
		for dx: float in [-0.52, 0.50]:
			_kquad(u + dx - 0.15, u + dx + 0.15, foot + 1.04, foot + 1.18, 0.086, Color("#e8c795"))
		var table_y := _street_pavement(u, 1.50)
		_mode = M_STONE
		_prism(_circle(_w(u, 1.50), 0.079, 3), table_y, table_y + 0.73, M136_INK, Color.TRANSPARENT)
		_cap(_circle(_w(u, 1.50), 0.34, 6), table_y + 0.73, Color("#986b47"))
		var chair := u + (0.64 if i == 0 else -0.64)
		var chair_y := _street_pavement(chair, 1.5)
		_prism(_circle(_w(chair, 1.50), 0.10, 3), chair_y, chair_y + 0.44, M136_INK, Color.TRANSPARENT)
		var seat := _rect(chair, 1.50, 0.18, 0.18)
		_cap(seat, chair_y + 0.44, Color("#986b47"))
		_wall(seat[3], seat[2], chair_y + 0.44, chair_y + 0.91, _b, M136_INK)
	var board := middle + 1.87
	var board_y := _street_pavement(board, 0.80)
	_kquad(board - 0.26, board + 0.26, board_y, board_y + 1.07, 0.90, Color("#483929"))
	_wall(_w(board + 0.26, 0.90), _w(board - 0.26, 0.90), board_y, board_y + 1.07, -_b, Color("#483929"))
	_kquad(board - 0.21, board + 0.21, board_y + 0.22, board_y + 1.00, 0.93, M136_INK)
	for y: float in [0.47, 0.59, 0.71, 0.88]:
		_kquad(board - 0.15, board + 0.12, board_y + y, board_y + y + 0.027, 0.96, M136_LETTERS)
	_m136_shop_stone(g, cols)


## Separate tenants between stone piers across the nine axes below the mezzanine windows.
func _m136_wing_shops(g: float, cols: Array) -> void:
	var green := Color("#3d6447")
	_street_shop(cols[0], 1.62, "KWIATY BEZ OKAZJI", green, M136_LETTERS, green, _m136_letters)
	_m136_flower_buckets(cols[0])

	var shoe: float = cols[1]
	var foot := _street_pavement(shoe)
	kit_display_window(shoe - 0.43, _street_pavement(shoe - 0.43), foot + 2.89, 0.54, M136_INK, PAL_GLASS_DARK, true, true)
	kit_display_window(shoe + 0.67, foot + 0.68, foot + 2.89, 0.47, M136_INK, PAL_GLASS_DARK, true)
	_street_fascia(shoe, 1.36, foot + 3.02, "SZEWC I KLUCZE", Color("#d6ab42"), M136_INK, _m136_letters)

	var house: float = cols[2]
	_m136_house_door(house)
	var plate := house + 0.99
	foot = _street_pavement(house)
	_kquad(plate - 0.21, plate + 0.21, foot + 1.99, foot + 2.30, 0.055, Color("#295b83"))
	kit_face(0.055)
	kit_letters("136", plate, foot + 2.06, 0.14, Color("#f2eee2"))
	kit_face(0.0)

	_street_shop(cols[3], 1.46, "OKO W OKO", Color("#3e4543"), M136_LETTERS, Color.TRANSPARENT, _m136_letters)
	_street_shop(cols[5], 1.57, "KANTOR WYMIANY ZDAŃ", Color("#343c57"), M136_LETTERS, Color.TRANSPARENT, _m136_letters)
	for i: int in [4, 6, 7, 8]:
		var u: float = cols[i]
		foot = _street_pavement(u)
		kit_slot_window(u, foot + 0.60, foot + 2.83, 1.12, M136_BASE)
		if i >= 7:
			var y := _street_pavement(u, 0.57)
			_mode = M_STONE
			_pyramid(_rect(u, 0.57, 0.73, 0.31), y + 0.04, y + 0.51, Color("#456347"))
	_m136_shop_stone(g, cols)
	_m136_glasses(float(cols[3]) + 1.55)


## A sill course and dark plinth bind the stone bays while leaving the individual frames visible.
func _m136_shop_stone(g: float, cols: Array) -> void:
	kit_ledge(0.07, _front_w - 0.07, g + 4.13, 0.16, M136_LINE, 0.17)
	for i in range(1, cols.size()):
		var pier := (float(cols[i - 1]) + float(cols[i])) * 0.5
		_kquad(pier - 0.18, pier + 0.18, g - 0.17, g + 4.13, 0.155, M136_BASE.lightened(0.14))
		_kquad(pier - 0.21, pier + 0.21, g - 0.19, g + 0.42, 0.183, M136_PLINTH)


## Buckets tucked between the florist's door and the neighbouring bay.
func _m136_flower_buckets(u: float) -> void:
	for i in 2:
		var centre := _w(u + 0.87 + 0.46 * i, 0.76 + 0.17 * (i % 2))
		var foot: float = map.terrain_height(centre.x, centre.y)
		var rim := _circle(centre, 0.18, 4)
		_mode = M_STONE
		_frustum(_circle(centre, 0.12, 4), foot, rim, foot + 0.32, Color("#636f67"))
		_pyramid(rim, foot + 0.31, foot + 0.58, Color("#567242"))
		var flowers: Color = [Color("#d77487"), Color("#ebc960")][i]
		_pyramid(_circle(centre, 0.15, 4), foot + 0.54, foot + 0.70, flowers)


## Keep PixelFont's spacing and accents, but use straight strokes where its steps cost most.
func _m136_letters(word: String, u: float, y: float, h: float, colour: Color) -> void:
	var pixel := h / 7.0
	var left := u - PixelFont.width(word) * pixel * 0.5
	for ch: String in word:
		var width := PixelFont.char_width(ch) * pixel
		var strokes: Array = M136_SIGN_STROKES.get("N" if ch == "Ń" else ch, [])
		if strokes.is_empty():
			kit_letters(ch, left + width * 0.5, y, h, colour)
		else:
			for stroke: Array in strokes:
				_m136_letter_stroke(stroke, left, y, pixel, colour)
			if ch == "Ń":
				_m136_letter_stroke([4, 15, 6, 15, 8, 18, 6, 18], left, y, pixel, colour)
		left += width + pixel


func _m136_letter_stroke(corners: Array, left: float, y: float, pixel: float, colour: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0, corners.size(), 2):
		points.append(Vector2(left, y) + Vector2(float(corners[i]), float(corners[i + 1])) * pixel * 0.5)
	var v := _face + 0.04
	_ktri(points[0].x, points[0].y, points[1].x, points[1].y, points[2].x, points[2].y, v, colour)
	_ktri(points[0].x, points[0].y, points[2].x, points[2].y, points[3].x, points[3].y, v, colour)


## Two hexagonal spectacle rims on a bracket perpendicular to the optician's fascia.
func _m136_glasses(u: float) -> void:
	var y := _street_pavement(u) + 3.75
	var mount := _w(u, 0.0)
	var tip := _w(u, 0.96)
	_kbox(u - 0.037, u + 0.037, 0.0, 0.18, y - 0.038, y + 0.038, M136_INK)
	for reverse in [false, true]:
		if reverse:
			kit_front(tip, mount)
		else:
			kit_front(mount, tip)
		kit_face(-0.086)
		var brass := Color("#ddd39f")
		_kquad(0.445, 0.515, y - 0.025, y + 0.025, 0.044, brass)
		for centre: float in [0.27, 0.69]:
			for side in 6:
				var a := Vector2(centre, y) + Vector2.from_angle(TAU * side / 6.0) * 0.19
				var b := Vector2(centre, y) + Vector2.from_angle(TAU * (side + 1) / 6.0) * 0.19
				kit_edge_line(a, b, brass, 0.046, M_STONE)


## The yard face and the east end: plain window columns. The corner block's north face is a party wall.
func _m136_back(g: float) -> void:
	for f: Array in [[M136_WING[4], M136_WING[5], Vector2(0.95, -0.3), 3], [M136_WING[2], M136_WING[4], Vector2(-0.3, -0.95), 6],
			[M136_WING[1], M136_WING[2], Vector2(-0.3, -0.95), 2]]:
		var w := kit_front_out(f[0], f[1], f[2])
		var rows: Array = []
		for k in 8:
			rows.append(g + 1.4 + k * 3.2)
		kit_panes(_spread(0.4, w - 0.4, int(f[3])), rows, 1.4, 1.5, PAL_GLASS_DARK)


# --- Świętokrzyska 30 --------------------------------------------------------------------------

## The flats' outline (OSM part 8231) and the shop base's (8230), which runs on past its west end.
const S30_FLATS: Array[Vector2] = [Vector2(-1322.2, -73.7), Vector2(-1330.0, -93.2), Vector2(-1317.6, -98.1),
		Vector2(-1314.3, -89.6), Vector2(-1221.6, -120.3), Vector2(-1224.5, -128.2), Vector2(-1212.0, -132.8),
		Vector2(-1204.6, -112.6)]
const S30_BASE: Array[Vector2] = [Vector2(-1322.2, -73.7), Vector2(-1328.5, -71.6), Vector2(-1335.8, -91.0),
		Vector2(-1330.0, -93.2), Vector2(-1317.6, -98.1), Vector2(-1314.3, -89.6), Vector2(-1221.6, -120.3),
		Vector2(-1224.5, -128.2), Vector2(-1212.0, -132.8), Vector2(-1204.6, -112.6)]
## The vertex mean and box centre of the three mapped parts: where the map asks which landmark has them.
const S30_PROBES: Array[Vector2] = [Vector2(-1269.4, -108.6), Vector2(-1269.3, -108.3), Vector2(-1289.2, -96.0), Vector2(-1270.2, -102.2), Vector2(-1276.5, -100.5), Vector2(-1267.3, -103.2)]
const S30_OUT := Vector2(0.314, 0.949)
const S30_CREAM := Color("#e9e0c8")
const S30_PIER := Color("#cfccc2")
const S30_PEACH := Color("#e3b78f")
const S30_BROWN := Color("#8c5a49")
const S30_ROOF := Color("#5b5f66")
const S30_BASE_TOP := 6.5
const S30_FLOOR := 2.8
const S30_FLOORS := 7
const S30_TOP := 28.0
const S30_BAY := 3.65
## The shops of the photos, west to east: from and to in metres from the west end of the 123 m front, fascia,
## glass frame, name (parodies; "" none), its colour, awning ("" none). The FROGS store between the first two
## has its own fascia (chain_stores.json).
const S30_SHOPS := [
	[1.0, 11.5, "#a9352f", "#54585b", "", "#ffffff", ""],
	[50.0, 58.5, "#a82a2c", "#6d5a49", "KANTYNA", "#ffe9b8", "#b3262a"],
	[59.0, 84.0, "#eceae2", "#4a5054", "NAPOLI Z WOLI", "#2f6b46", "#f1efe8"],
	[86.0, 104.5, "#c4c2ba", "#7fa89a", "VELVET RYJ", "#33383c", ""],
	[105.5, 119.0, "#e9e6da", "#1f4fa8", "JAMNIK", "#1f4fa8", "#e9e6da"],
]

func _find_swieto30() -> void:
	var base := PackedVector2Array(S30_BASE)
	var flats := PackedVector2Array(S30_FLATS)
	var zone: Array = [base]
	for at in S30_PROBES:
		zone.append(_circle(at, 0.65, 4))
	_add_site("swieto30", zone)
	if not sites.is_empty() and sites[-1]["key"] == "swieto30":
		sites[-1]["replaces_photo_fronts"] = ["b8230", "b8231"]
		sites[-1]["quiet"] = true
		sites[-1]["flats"] = flats


func _build_swieto30(site: Dictionary) -> void:
	var base := kit_ccw(PackedVector2Array(S30_BASE))
	var flats := kit_ccw(site["flats"])
	var g := _ground_under(base)
	_g = g
	_prism(base, g - 0.4, g + S30_BASE_TOP, S30_PIER, S30_ROOF, M_STONE, M_STONE)
	_prism(flats, g + S30_BASE_TOP, g + S30_TOP - 1.7, S30_CREAM, Color(0, 0, 0, 0), M_STONE)
	_prism(flats, g + S30_TOP - 1.7, g + S30_TOP, S30_PEACH, S30_ROOF, M_STONE, M_STONE)
	_parapet(flats, g + S30_TOP, 0.35, PLANT_PALE)
	_roof_plant(flats, func(_p: Vector2) -> float: return g + S30_TOP, 30, 1.6)
	_collide(base)
	_s30_flats(g)
	_s30_shops(g)
	_s30_back(g)


## The street face over the shops: panels and loggias change places from floor to floor, every
## loggia over a red-brown slab; a window strip runs under the peach attic.
func _s30_flats(g: float) -> void:
	var w := kit_front_out(S30_FLATS[0], S30_FLATS[7], S30_OUT)
	kit_night("flats_warm", S30_TOP)
	var bays := roundi(w / S30_BAY)
	var bw := w / bays
	for f in S30_FLOORS:
		var y := g + S30_BASE_TOP + 0.15 + f * S30_FLOOR
		var windows: Array = []
		for k in bays:
			var u := (k + 0.5) * bw
			if f < S30_FLOORS - 1 and (k + f + f / 2) % 2 == 0:
				# From above the cream balconies, laid like bricks, are what the slab is known by: each is
				# one closed box over its brown slab, with the dark recess and the door's glass behind.
				_kquad(u - bw * 0.47, u + bw * 0.47, y + 0.9, y + S30_FLOOR - 0.3, 0.035, S30_CREAM.darkened(0.5))
				kit_panes([u], [y + 0.95], bw * 0.55, 1.4, PAL_GLASS_DARK, 0.07)
				_kbox(u - bw * 0.48, u + bw * 0.48, -0.05, 0.7, y - 0.05, y + 1.0, S30_CREAM.lightened(0.2))
				_kquad(u - bw * 0.48, u + bw * 0.48, y - 0.2, y + 0.1, 0.74, S30_BROWN)
			else:
				windows.append(u)
		kit_panes(windows, [y + 0.85], 2.1, 1.4, PAL_GLASS_DARK)
	for k in range(6, bays, 6):   # the stair sections' joints
		_kquad(k * bw - 0.05, k * bw + 0.05, g + S30_BASE_TOP, g + S30_TOP, 0.04, S30_CREAM.darkened(0.25))


## The two shop floors: tall shop glass between pale piers, fascias in the shops' own colours, a
## ribbon of windows over them. The FROGS store has its own fascia (chain_stores.json).
func _s30_shops(g: float) -> void:
	var w := kit_front_out(S30_BASE[0], S30_BASE[9], S30_OUT)
	kit_night("retail_podium", S30_BASE_TOP)
	kit_shop_band(0.5, w - 0.5, g + 0.25, g + 3.0, 4.2, PAL_GLASS_DARK.lightened(0.08), 0.35)
	kit_night("office_rows")
	var k := 0.6
	while k < w - 4.0:
		_kquad(k, k + 3.7, g + 4.45, g + 5.95, 0.06, PAL_GLASS_DARK, _lit(k + 1.8, g + 4.45))
		_kquad(k + 1.8, k + 1.9, g + 4.45, g + 5.95, 0.09, S30_PIER.lightened(0.2))
		k += 4.2
	kit_ledge(0.0, w, g + S30_BASE_TOP - 0.25, 0.3, S30_PIER.lightened(0.15), 0.35)
	for f: Array in S30_SHOPS:
		_s30_shop(f, g, w)
	# The west pavilion's three faces.
	w = kit_front_out(S30_BASE[1], S30_BASE[2], Vector2(-0.94, 0.35))
	kit_shop_band(0.5, w - 0.5, g + 0.25, g + 3.0, 4.2, PAL_GLASS_DARK, 0.35)


## One shop of `S30_SHOPS`: the glass in its own frame colour, a door, the fascia, the name, the awning.
func _s30_shop(f: Array, g: float, w: float) -> void:
	var u0 := float(f[0])
	var u1 := minf(float(f[1]), w - 0.4)
	var frame := Color(str(f[3]))
	var n := maxi(2, roundi((u1 - u0) / 2.6))
	for k in n + 1:   # the frame's posts, and one closed bay as the door
		var u := lerpf(u0 + 0.06, u1 - 0.06, float(k) / n)
		_kquad(u - 0.07, u + 0.07, g + 0.5, g + 2.86, 0.12, frame)
	_kquad(u0, u1, g + 0.2, g + 0.5, 0.12, frame)
	_kquad(u0, u1, g + 2.86, g + 3.0, 0.12, frame)
	_kbox(u0, u1, 0.0, 0.25, g + 3.2, g + 4.0, Color(str(f[2])))
	if str(f[4]) != "":
		var at := _w((u0 + u1) * 0.5, 0.33)
		signs.append([str(f[4]), Vector3(at.x, g + 3.28, at.y), Vector3(_b.x, 0.0, _b.y), 0.42, Color(str(f[5]))])
	if str(f[6]) != "":
		var a := _w(u0, 0.26)
		var b := _w(u1, 0.26)
		var c := _w(u1, 1.5)
		var d := _w(u0, 1.5)
		_mode = M_STONE
		_quad(Vector3(a.x, g + 3.2, a.y), Vector3(b.x, g + 3.2, b.y), Vector3(c.x, g + 2.65, c.y), Vector3(d.x, g + 2.65, d.y),
				Vector3(_b.x * 0.4, 0.92, _b.y * 0.4), Color(str(f[6])))
		_kquad(u0, u1, g + 2.45, g + 2.66, 1.5, Color(str(f[6])).darkened(0.12))


## The yard face and the two ends.
func _s30_back(g: float) -> void:
	# The base's east end, which faces the driver: four upper windows and the café's blue glass
	# round the street corner (street photos of autumn 2026).
	var e := kit_front_out(S30_BASE[9], S30_BASE[8], Vector2(0.94, -0.35))
	kit_night("office_rows")
	kit_panes(_spread(0.8, e - 3.0, 4), [g + 4.45], 2.4, 1.5, PAL_GLASS_DARK)
	var at_street := _w(0.0, 0.0).distance_to(S30_BASE[9]) < 1.0
	var u0 := 0.5 if at_street else e - 4.1
	_kquad(u0, u0 + 3.6, g + 0.2, g + 3.0, 0.05, Color("#1f4fa8"))
	for k in 3:
		_kquad(u0 + 0.12 + k * 1.16, u0 + 1.12 + k * 1.16, g + 0.5, g + 2.86, 0.09, PAL_GLASS_DARK, _lit(u0 + k, g))
	kit_night("flats_warm", S30_TOP)
	for f: Array in [[S30_FLATS[3], S30_FLATS[4], -S30_OUT, 24], [S30_FLATS[1], S30_FLATS[2], -S30_OUT, 3], [S30_FLATS[5], S30_FLATS[6], -S30_OUT, 3],
			[S30_FLATS[0], S30_FLATS[1], Vector2(-0.94, 0.35), 2], [S30_FLATS[6], S30_FLATS[7], Vector2(0.94, -0.35), 2]]:
		var w := kit_front_out(f[0], f[1], f[2])
		var rows: Array = []
		for k in S30_FLOORS:
			rows.append(g + S30_BASE_TOP + 1.0 + k * S30_FLOOR)
		kit_panes(_spread(0.5, w - 0.5, int(f[3])), rows, 1.8, 1.4, PAL_GLASS_DARK)
