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
	for u: float in bays:
		kit_shopfront(u, g + 0.2, g + 3.1, bw * 0.36, M136_LINE, PAL_GLASS_DARK, Color("#a02630"))
	kit_casements(bays, [g + 4.9], 1.7, 1.0, M136_FRAME)
	for y: float in [1.2, 2.4, 4.2, 5.4, 6.8]:   # the base's rusticated courses, cut at the shops and windows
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


## Sill heights of the six floors over the base.
func _m136_sills(g: float) -> Array:
	var rows: Array = []
	for k in 6:
		rows.append(g + M136_FOOT + 0.95 + k * 3.45)
	return rows


## Świętokrzyska's face: three window columns in the corner block, nine in the wing with a balcony
## on every second floor of the third and seventh, shops with red fascias below.
func _m136_side(g: float) -> void:
	var out := Vector2(0.3, 0.95)
	var w := kit_front_out(M136_WALL[0], M136_WALL[4], out)
	var cols: Array = [w * 0.24, w * 0.55, w * 0.84]
	kit_casements(cols, _m136_sills(g), 1.6, 0.8, M136_FRAME)
	for u: float in cols:
		kit_shopfront(u, g + 0.2, g + 3.1, 1.15, M136_LINE, PAL_GLASS_DARK, Color("#a02630"))
	kit_casements(cols, [g + 5.0], 1.6, 1.0, M136_FRAME)
	var at := _w(float(cols[1]), 0.1)
	signs.append(["KAWA", Vector3(at.x, g + 3.18, at.y), Vector3(_b.x, 0.0, _b.y), 0.42, Color("#fff2dc")])
	kit_attic(0.0, w, g + M136_TOP, M136_PALE.darkened(0.06), 1.2)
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
	kit_shop_band(0.6, w - 0.6, g + 0.3, g + 3.2, 3.8, PAL_GLASS_DARK)
	_kbox(0.8, w - 0.8, 0.0, 0.18, g + 3.4, g + 4.0, Color("#a02630"))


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
const S30_EAST := Vector2(0.94, -0.35)
const S30_WALL := Color("#dcdedb")
const S30_RAIL := Color("#cfd3d4")
const S30_PIER := Color("#b9b6ac")
const S30_ROOF := Color("#5b5f66")
const S30_WHITE := Color("#fafaf6")
## White paint in floodlight: white by day, and at night bright enough to read the exhibit without the
## glare of M_LAMP, which burnt the wall out and left the kebab a black shape.
const S30_FLOOD := M_MEMBRANE + 0.5
const S30_ART_WALL := Color("#f6f3ea")
const S30_YELLOW := Color("#ffd21f")
const S30_INK := Color("#211e1e")
const S30_BULB := Color("#ffe0ae")
const S30_BASE_TOP := 6.5
const S30_TOP := 28.0
const S30_FLOOR := 2.8
const S30_FLOORS := 7
const S30_LENGTH := 128.8
const S30_PORTAL := Vector2(118.0, 121.5)
const S30_TOTEM := Vector2(-1205.1, -97.2)
const S30_APPROACH := Vector2(-0.951, 0.309)

## Street metres from the west end, frame, sign, fascia, awning and glass.
const S30_SHOPS := [
	[54.0, 63.5, PAL_OAK, "KSIĘGARNIA POD PÓŁKĄ", Color("#684530"), Color.TRANSPARENT, Color("#727679")],
	[64.0, 68.5, Color("#77362e"), "KANTYNA", Color("#a82a2c"), Color("#b3262a"), Color("#727679")],
	[69.5, 94.5, Color("#63604e"), "NAPOLI Z WOLI", Color("#efebe1"), Color("#e7e3d4"), Color("#7d7b70")],
	[97.0, 108.0, Color("#426650"), "VELVET RYJ", Color("#47614f"), Color.TRANSPARENT, Color("#7fa58c")],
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
	_prism(flats, g + S30_BASE_TOP, g + S30_TOP, S30_WALL, S30_ROOF, M_STONE, M_STONE)
	_parapet(flats, g + S30_TOP, 0.35, S30_RAIL)
	_roof_plant(flats, func(_p: Vector2) -> float: return g + S30_TOP, 30, 1.6, 4)
	_collide(base)
	_s30_flats(g)
	_s30_shops(g)
	_s30_pavilion()
	_s30_totem()


## White three-part casements over long, paired-bay balconies.
func _s30_flats(g: float) -> void:
	var w := kit_front_out(S30_FLATS[0], S30_FLATS[7], S30_OUT)
	kit_night("flats_warm", S30_TOP)
	const BAYS := 34
	var bay := w / BAYS
	for floor in S30_FLOORS:
		var y := g + S30_BASE_TOP + 0.15 + floor * S30_FLOOR
		for k in range(0, BAYS, 2):
			var u := (k + 1.0) * bay
			kit_casement(u, y + 0.82, 1.48, 2.04, S30_WHITE, PAL_GLASS_DARK, Bars.THIRDS, false)
			if floor < S30_FLOORS - 1 and (k / 2 + floor) % 4 != 3:
				kit_balcony_run(k * bay + 0.17, (k + 2) * bay - 0.17, y, Rail.SOLID, S30_RAIL, S30_WALL, 0.88)

	var rows: Array = []
	for k in S30_FLOORS:
		rows.append(g + S30_BASE_TOP + 0.98 + k * S30_FLOOR)
	for f: Array in [[3, 4, -S30_OUT, 24], [1, 2, -S30_OUT, 3], [5, 6, -S30_OUT, 3],
			[0, 1, -S30_EAST, 2]]:
		w = kit_front_out(S30_FLATS[f[0]], S30_FLATS[f[1]], f[2])
		kit_panes(_spread(0.55, w - 0.55, int(f[3])), rows, 1.65, 1.42, PAL_GLASS_DARK)
	w = kit_front_out(S30_FLATS[7], S30_FLATS[6], S30_EAST)
	kit_casements(_spread(0.55, w - 0.55, 4), rows.slice(0, 6), 1.48, 0.96, S30_WHITE,
			PAL_GLASS_DARK, Bars.THIRDS, false)


func _s30_south() -> void:
	var along := (S30_BASE[9] - S30_BASE[0]).normalized()
	kit_front(S30_BASE[9] - S30_LENGTH * along, S30_BASE[9])


func _s30_grade(u: float, v := 0.5) -> float:
	var at := _w(u, v)
	return map.terrain_height(at.x, at.y)


## Each door starts at its own pavement height. Leave the chain layer its own FROGS frontage.
func _s30_shops(g: float) -> void:
	_s30_south()
	kit_night("office_rows")
	_s30_ribbon(0.6, 109.0, g)
	kit_ledge(0.0, S30_LENGTH, g + S30_BASE_TOP - 0.24, 0.28, S30_WALL, 0.29)
	kit_night("retail_podium")

	var red := Color("#9d302d")
	for u: float in _spread(0.6, 22.9, 7):
		kit_display_window(u, _s30_grade(u) + 0.16, g + 3.05, 1.49, red, Color("#73777a"), true)
	for u: float in [24.1, 25.7]:
		kit_display_window(u, _s30_grade(u), g + 3.05, 0.8, red, Color("#73777a"), true)
	for u: float in [28.25, 32.5]:
		kit_display_window(u, _s30_grade(u) + 0.16, g + 3.05, 1.49, red, Color("#73777a"), true)
	_kquad(0.6, 34.0, g + 3.08, g + 3.68, 0.08, red)

	var gate := _s30_grade(36.5)
	_kquad(34.5, 38.5, gate, g + 3.6, 0.05, Color("#202124"))
	for i in 18:
		var u := 34.64 + i * 0.215
		_kquad(u - 0.025, u + 0.025, gate, g + 3.54, 0.09, PAL_DARK_STEEL)
	_kquad(34.5, 38.5, gate + 0.19, gate + 0.27, 0.13, PAL_DARK_STEEL)
	_kquad(34.5, 38.5, g + 2.97, g + 3.05, 0.13, PAL_DARK_STEEL)
	kit_display_window(51.75, _s30_grade(51.75), g + 3.05, 1.5, PAL_DARK_DOOR, PAL_GLASS_DARK, false, true)
	kit_display_window(95.9, _s30_grade(95.9), g + 3.05, 1.0, PAL_IRON, PAL_GLASS_DARK, false, true)

	for shop: Array in S30_SHOPS:
		_s30_shop(shop, g)
	# The piers can interrupt the windows, but the gates and door openings are independent.
	for i in range(1, 31):
		var u := i * 3.55
		if not (23.0 < u and u < 26.8 or 34.3 < u and u < 38.7 or 39.0 < u and u < 49.5
				or 94.6 < u and u < 97.15):
			kit_proud_block(u - 0.15, u + 0.15, 0.21, _s30_grade(u) - 0.12, g + 3.22, S30_PIER, 1)

	var olive := Color("#687347")
	var awning_axis := atan2(_a.x, _a.y)
	var terrace: Array[Vector2] = []
	for u: float in [72.3, 77.7, 83.1, 89.0]:
		terrace.append(_w(u, 3.15))
	for at: Vector2 in terrace:
		_umbrella(at, awning_axis, map.terrain_height(at.x, at.y), olive)

	var w := kit_front_out(S30_BASE[1], S30_BASE[2], -S30_EAST)
	kit_shop_band(0.5, w - 0.5, g + 0.25, g + 3.0, 3.55, PAL_GLASS_DARK, 0.35)
	w = kit_front_out(S30_BASE[9], S30_BASE[8], S30_EAST)
	kit_casements(_spread(9.3, w - 0.35, 4), [g + 4.45], 1.46, 0.96, S30_WHITE,
			PAL_GLASS_DARK, Bars.MULLION, false)
	_s30_shop([9.12, w - 0.2, Color("#344c41"), "FRYZJER GRZYWKA", Color("#28493c"),
			Color.TRANSPARENT, Color("#6b827b")], g)


func _s30_ribbon(u0: float, u1: float, g: float) -> void:
	var count := roundi((u1 - u0) / 3.55)
	for i in count:
		var a := lerpf(u0, u1, float(i) / count) + 0.15
		var b := lerpf(u0, u1, float(i + 1) / count) - 0.15
		var u := (a + b) * 0.5
		_kquad(a, b, g + 4.45, g + 5.95, 0.055, PAL_GLASS_DARK, _lit(u, g + 4.45))
		_kquad(u - 0.045, u + 0.045, g + 4.45, g + 5.95, 0.09, S30_WHITE)


## Ground-floor kit displays, individual doors and lit transoms beneath the shop's name.
func _s30_shop(shop: Array, g: float) -> void:
	var a: float = shop[0]
	var b: float = shop[1]
	var frame: Color = shop[2]
	var fascia: Color = shop[4]
	var cloth: Color = shop[5]
	var glass: Color = shop[6]
	var u := (a + b) * 0.5
	var h := g + 3.08
	var count := roundi((b - a) / 2.85)
	var bay := (b - a) / count
	for i in count:
		var x := a + (i + 0.5) * bay
		var door := i == count / 2
		kit_display_window(x, _s30_grade(x) + (0.0 if door else 0.18), h, bay * 0.5 - 0.015, frame, glass, true, door)
		if not door:
			# A shelf and two display shapes read through the lower pane.
			_kquad(x - bay * 0.34, x + bay * 0.34, h - 1.58, h - 1.52, 0.1, frame)
			_kquad(x - bay * 0.27, x - bay * 0.09, h - 1.52, h - 1.15, 0.095, glass.darkened(0.24))
			_kquad(x + bay * 0.09, x + bay * 0.25, h - 1.52, h - 1.29, 0.095, glass.lightened(0.27))
	_kbox(a, b, 0.0, 0.17, h + 0.035, h + 0.75, fascia)
	if cloth.a > 0.0:
		var awnings := ceili((b - a) / 8.5)
		var width := (b - a) / awnings
		for i in awnings:
			var x := a + (i + 0.5) * width
			kit_shop_awning(x, h + 0.075, width * 0.5 - 0.04, cloth)
			_kquad(x - width * 0.5 + 0.04, x + width * 0.5 - 0.04, h - 0.74, h - 0.58, 1.1, cloth.darkened(0.16))
			_kquad(x - 0.06, x + 0.06, h - 0.47, h - 0.35, 0.72, S30_BULB, M_LAMP)
	var at := _w(u, 0.22)
	var ink := S30_INK if fascia.get_luminance() > 0.54 else S30_WHITE
	signs.append([shop[3], Vector3(at.x, h + 0.04, at.y), Vector3(_b.x, 0.0, _b.y), 0.38, ink])


## The two projected faces share one mitred top and bottom slab.
func _s30_pavilion() -> void:
	_s30_south()
	var u0 := 109.0
	var foot := _s30_grade(119.75, 1.6)
	var roof := foot + 5.4
	var outer_south := _w(u0, 0.9)
	var south_axis := _a
	var south_normal := _b
	var corner := S30_BASE[9]
	var end_axis := (S30_BASE[8] - corner).normalized()
	var end_normal := Vector2(-end_axis.y, end_axis.x)
	var end_at := corner + end_axis * 9.0
	var outer_east := end_at + end_normal * 0.9
	var seam: Vector2 = Geometry2D.line_intersects_line(outer_south, south_axis, outer_east, end_axis)
	var shell := kit_ccw(PackedVector2Array([_w(u0, 0.0), corner, end_at, outer_east, seam, outer_south]))
	_prism(shell, foot + 4.43, roof, S30_WHITE, S30_WHITE, M_STONE, M_STONE)
	_soffit(shell, foot + 4.43, S30_WHITE)
	_prism(shell, foot - 0.22, foot + 0.19, S30_WHITE, S30_WHITE, M_STONE, M_STONE)
	_collide_span(PackedVector2Array([_w(u0, 0.0), outer_south, seam, outer_east, end_at]),
			foot - 0.45, roof, false)

	var south_end := S30_LENGTH + (seam - _w(S30_LENGTH, 0.9)).dot(south_axis)
	_s30_gallery(u0, S30_PORTAL.x, foot, [109.06, 112.0, 116.35])
	_s30_gallery(S30_PORTAL.y, south_end, foot, [123.9, 126.75, south_end - 0.06])
	_s30_exhibit(114.15, foot + 2.27, 0.19, 1.6)
	_s30_portal(foot)
	_s30_gallery_name(119.75, foot)

	var end_back := (seam - (corner + end_normal * 0.9)).dot(end_axis)
	kit_front(corner + end_axis * end_back, end_at)
	# The exhibit wall is a single white panel, with a lit gallery window at its north edge.
	_kquad(0.11, 7.11, foot + 0.025, foot + 4.425, 0.93, S30_ART_WALL, S30_FLOOD)
	_s30_exhibit(3.35, foot + 2.23, 0.96, 3.2)
	_kquad(5.05, 5.68, foot + 1.3, foot + 1.70, 0.97, S30_WHITE)
	for i in 3:
		_kquad(5.13, 5.57 - i * 0.045, foot + 1.57 - i * 0.077, foot + 1.60 - i * 0.077, 1.0, S30_INK)
	_s30_gallery(7.16, _front_w, foot, [7.16, _front_w - 0.06])
	_s30_gallery_name(_front_w * 0.5, foot)


## Lit walls behind glazing. Leave the apertures clear, with a few blue-white reflections at the edges.
func _s30_gallery(u0: float, u1: float, foot: float, posts: Array) -> void:
	_kquad(u0, u1, foot + 0.19, foot + 4.43, 0.07, S30_ART_WALL, S30_FLOOD)
	_kquad(u0, u1, foot + 0.19, foot + 0.39, 0.13, Color("#7f9496"))
	_kquad(u0, u1, foot + 4.16, foot + 4.34, 0.15, Color("#96928a"))
	for u: float in posts:
		_kbox(u - 0.055, u + 0.055, 0.08, 0.9, foot + 0.19, foot + 4.43, S30_WHITE)
		_kquad(u + 0.08, u + 0.14, foot + 0.43, foot + 4.1, 0.79, Color("#d5e2dd"))
		if u + 0.85 < u1:
			_kquad(u + 0.42, u + 0.60, foot + 4.20, foot + 4.30, 0.22, S30_BULB, M_LAMP)
			var tint := Color("#b9c1ba")
			_ktri(u + 0.09, foot + 3.38, u + 0.75, foot + 4.10, u + 0.53, foot + 4.10, 0.75, tint, M_LAMP)
			_ktri(u + 0.09, foot + 3.38, u + 0.53, foot + 4.10, u + 0.09, foot + 3.61, 0.75, tint, M_LAMP)


## The name on a yellow board over the white slab: one short word, tall enough to read from 45 m.
func _s30_gallery_name(u: float, foot: float) -> void:
	const HEIGHT := 1.2
	var half := (PixelFont.width("MUZEUM") * HEIGHT / 7.0) * 0.5 + 0.35
	_kbox(u - half, u + half, 0.70, 0.92, foot + 4.45, foot + 6.10, S30_YELLOW)
	_kquad(u - half, u + half, foot + 4.45, foot + 6.10, 0.945, S30_YELLOW, S30_FLOOD)
	kit_face(0.955)
	kit_letters("MUZEUM", u, foot + 4.68, HEIGHT, S30_INK, M_STONE, true)
	kit_face(0.0)


func _s30_portal(foot: float) -> void:
	var a := S30_PORTAL.x
	var b := S30_PORTAL.y
	_kbox(a, a + 0.5, 0.0, 1.6, foot - 0.13, foot + 3.7, S30_YELLOW)
	_kbox(b - 0.5, b, 0.0, 1.6, foot - 0.13, foot + 3.7, S30_YELLOW)
	_kbox(a, b, 0.0, 1.6, foot + 3.7, foot + 4.2, S30_YELLOW)
	_kquad(a + 0.5, b - 0.5, foot, foot + 3.7, 0.74, Color("#777367"), M_LAMP)
	kit_face(1.12)
	for u: float in [a + 1.125, b - 1.125]:
		kit_display_window(u, foot, foot + 3.7, 0.61, S30_WHITE, Color("#a2b5ac"), true)
		var pull := move_toward(u, (a + b) * 0.5, 0.49)
		_kquad(pull - 0.029, pull + 0.029, foot + 1.06, foot + 1.48, 1.24, PAL_IRON)
	kit_face(0.0)
	kit_terrain_paving(PackedVector2Array([Vector2(a + 0.5, 1.03), Vector2(b - 0.5, 1.03),
			Vector2(b - 0.5, 5.15), Vector2(a + 0.5, 5.15)]), S30_YELLOW)


## A rolled exhibit: flattened ends, crinkled foil at the foot, and the fillings visible at the cut.
func _s30_exhibit(u: float, y: float, v: float, length: float) -> void:
	const SIDES := 8
	var along := Vector2(0.54, 0.842).normalized()
	var across := Vector2(-along.y, along.x)
	var stations := [-0.5, -0.43, -0.21, 0.27, 0.47, 0.5]
	var radii := [0.085, 0.128, 0.15, 0.158, 0.145, 0.128]
	var rings: Array[PackedVector3Array] = []
	for k in stations.size():
		var ring := PackedVector3Array()
		for i in SIDES:
			var angle := TAU * i / SIDES
			var radius: float = radii[k] * (1.0 + 0.09 * sin(i * 3.0 + k * 2.0))
			var at: Vector2 = Vector2(u, y) + length * (along * stations[k] + across * cos(angle) * radius)
			var plan := _w(at.x, v + length * (0.105 + sin(angle) * radius * 0.63))
			ring.append(Vector3(plan.x, at.y, plan.y))
		rings.append(ring)

	var foil := Color("#c0c6ce")
	var bread := Color("#dfab6f")
	var fillings: Array[Color] = [Color("#a8c55b"), Color("#b54832"), Color("#694232"), Color("#de6b47"),
			Color("#a5bb47"), Color("#82604a"), Color("#ddd08d"), Color("#557632")]
	_mode = S30_FLOOD
	for k in range(rings.size() - 1):
		for i in SIDES:
			var j := (i + 1) % SIDES
			var p := rings[k][i]
			var q := rings[k][j]
			var r := rings[k + 1][j]
			var s := rings[k + 1][i]
			var n := (q - p).cross(r - p).normalized()
			var col := (foil if k < 2 else bread).darkened(0.06 * ((i + k * 2) % 4))
			_tri(p, q, r, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
			_tri(p, r, s, (r - p).cross(s - p).normalized(), col,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)

	for cap: int in [0, rings.size() - 1]:
		var centre := (rings[cap][0] + rings[cap][4]) * 0.5
		var n := Vector3(_a.x * along.x, along.y, _a.y * along.x) * (-1.0 if cap == 0 else 1.0)
		for i in SIDES:
			var p := rings[cap][i]
			var q := rings[cap][(i + 1) % SIDES]
			_tri(centre, p, q, n, fillings[i] if cap > 0 else foil,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0, false)
	# The bright filling also spills over the rim toward the street.
	for i in 6:
		var edge := Vector2(u, y) + length * (along * 0.45 + across * (-0.11 + i * 0.043))
		_ktri(edge.x - length * 0.038, edge.y - length * 0.05,
				edge.x + length * 0.044, edge.y - length * 0.014,
				edge.x + length * 0.017, edge.y + length * 0.051, v + length * 0.226, fillings[i])
	# One fat fold of duct tape, with flat ends on the wall and a raised centre over the roll.
	var tape := Color("#777f88")
	var marks := [Vector2(-0.30, -0.01), Vector2(-0.12, -0.052), Vector2(0.13, -0.104), Vector2(0.30, -0.15)]
	for i in range(marks.size() - 1):
		var depth := 0.014 if i == 0 else 0.234
		var next := 0.014 if i == 2 else 0.234
		var a := _w(u + marks[i].x * length, v + depth * length)
		var b := _w(u + marks[i + 1].x * length, v + next * length)
		var low_a: float = y + (marks[i].y - 0.058) * length
		var low_b: float = y + (marks[i + 1].y - 0.058) * length
		var strip := Vector3.UP * length * 0.116
		var left := Vector3(a.x, low_a, a.y)
		var right := Vector3(b.x, low_b, b.y)
		_quad(left, right, right + strip, left + strip, (right - left).cross(strip).normalized(),
				tape.lightened(0.13) if i == 1 else tape)


## The foot stands on the strip between the bays and the hedge. Both faces use the right-handed kit frame.
func _s30_totem() -> void:
	var right := Vector2(S30_APPROACH.y, -S30_APPROACH.x).normalized()
	var foot: float = map.terrain_height(S30_TOTEM.x, S30_TOTEM.y)
	kit_front(S30_TOTEM - right * 0.75, S30_TOTEM + right * 0.75)
	var box := _rect(0.75, 0.0, 0.75, 0.175)
	_prism(box, foot - 0.06, foot + 0.32, S30_YELLOW, Color.TRANSPARENT, M_STONE)
	_prism(box, foot + 0.32, foot + 5.34, S30_WHITE, Color.TRANSPARENT, M_STONE)
	_prism(box, foot + 5.34, foot + 5.6, S30_YELLOW, S30_YELLOW, M_STONE, M_STONE)
	for i in box.size():
		var a := box[i]
		var b := box[(i + 1) % box.size()]
		var p := Vector3(a.x, foot - 0.12, a.y)
		var q := Vector3(b.x, foot - 0.12, b.y)
		var height := Vector3.UP * 1.32
		map._solid(&"prop", [p, q, q + height, p, q + height, p + height], _r2)

	_s30_south()
	var door := _w(119.75, 1.6)
	for side: float in [-1.0, 1.0]:
		var across := right * side
		kit_front(S30_TOTEM - across * 0.75, S30_TOTEM + across * 0.75)
		_kquad(0.12, 1.38, foot + 0.45, foot + 5.24, 0.20, S30_ART_WALL, S30_FLOOD)
		kit_face(0.21)
		for i in 6:
			kit_letters("MUZEUM"[i], 0.75, foot + 3.45 - i * 0.49, 0.37, S30_INK, M_STONE, true)
		var arrow := "→" if (door - S30_TOTEM).dot(_a) > 0.0 else "←"
		kit_letters(arrow, 0.75, foot + 0.46, 0.47, S30_INK, M_STONE, true)
		_s30_exhibit(0.74, foot + 4.65, 0.22, 1.12)
