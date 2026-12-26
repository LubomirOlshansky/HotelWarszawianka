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
