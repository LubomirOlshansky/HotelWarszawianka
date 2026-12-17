extends "res://scripts/place.gd"
## Plac Bankowy 4 ground-floor strip (docs/landmarks/specs/bankowy_east.md):
##  - 12 wooden slatted park benches on pale concrete end blocks along the promenade edge
##    (including a row directly in front of Kerfik Express, with seated passersby);
##  - the green planting strip between the walk and the tram track (kerbed mulch beds, clipped
##    boxwood hedges, ornamental grass tufts, low dark metal tram-side fence);
##  - the north pub terrace (low wooden planter dividers, 5 cream-white umbrellas, 8 pub tables,
##    bright red chairs, seated patrons, and warm evening string lights); the umbrellas, tables,
##    chairs and patrons are the SUMMER set: hidden when the season is Zima.
## Poured into the Places sector mesh (`pour`): zero extra draw calls, zero new materials.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

const BE_O := Vector2(-1444.60, -1065.10)
const BE_A := Vector2(0.5001, 0.8660)    # NNW -> SSE along Plac Bankowy 4
const BE_B := Vector2(-0.8660, 0.5001)   # outward WSW toward tram track

const CONCRETE := Color("#cbc8be")
const WOOD_SLAT := Color("#9d7147")
const WOOD_DARK := Color("#745030")
const METAL := Color("#2b2e33")
const UMBRELLA := Color("#f2eee4")
const UMBRELLA_RIM := Color("#dfd9cb")
const RED_CHAIR := Color("#cc2c28")
const TABLE_WOOD := Color("#b88c5c")
const SOIL := Color("#54493b")
const HEDGE_A := Color("#3b6d35")
const HEDGE_B := Color("#4c803d")
const GRASS_TUFT := Color("#659448")
const BULB_WARM := Color("#ffd98a")
const SHIRTS := ["#2c4c7c", "#c63c34", "#e6e2d8", "#3c7246", "#d69436", "#383b44", "#745096"]
const TROUSERS := ["#252932", "#3a3e48", "#5c5042", "#2e3c52"]

## 12 wooden slatted benches along v = 5.45 m (clear of every scanned tree trunk; u=81.5, 86.2, 91.0
## sit directly in front of Kerfik Express): [u, has_sitter, shirt_idx].
const BENCHES := [
	[31.5, false, 0],
	[41.5, true, 2],
	[46.5, false, 1],
	[51.0, false, 3],
	[64.5, true, 5],
	[69.5, false, 4],
	[74.5, false, 0],
	[81.5, false, 1],
	[86.2, true, 0],   # seated figure right in front of Kerfik Express
	[91.0, false, 3],
	[100.5, true, 6],
	[106.5, false, 2],
]

## Green strip hedge/grass bed segments along v = 6.8..10.6 m (split around walkways & trees):
## [u0, u1, v_center, half_width].
const GREEN_BEDS := [
	[29.8, 35.0, 8.6, 1.8],
	[38.8, 47.2, 8.5, 1.9],
	[50.6, 53.2, 8.8, 1.6],
	[61.5, 75.5, 8.5, 1.9],
	[79.6, 92.5, 8.3, 1.8],
	[96.2, 102.4, 8.4, 1.8],
	[106.2, 115.5, 8.4, 1.7],
]

## North pub terrace tables (u = 5.0..23.0, v = 1.6..4.8 m): [u, v, chairs, seed].
const PUB_TABLES := [
	[6.8, 2.3, 2, 0],
	[10.2, 2.3, 3, 1],
	[13.8, 2.3, 2, 2],
	[17.4, 2.3, 3, 3],
	[21.0, 2.3, 2, 4],
	[8.4, 4.1, 2, 5],
	[14.0, 4.1, 3, 6],
	[19.4, 4.1, 2, 1],
]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 1. Row of 12 wooden slatted benches on pale concrete blocks along the promenade edge.
	for b: Array in BENCHES:
		var bu: float = float(b[0])
		var xf := _xf(bu, 5.45, 0.0)
		_wooden_bench(st, xf)
		if bool(b[1]):
			_seated_person(st, _xf(bu - 0.35, 5.45, 180.0), int(b[2]))
		count += 1

	# Shopper standing outside Kerfik Express entrance (u=84.5, v=2.8).
	_standing_person(st, _xf(84.6, 2.8, -145.0), 4)
	_standing_person(st, _xf(88.8, 3.1, 160.0), 2)
	count += 2

	# 2. Green strip planting beds: low kerb, soil bed, clipped hedges, ornamental grass tufts, tram fence.
	for bed: Array in GREEN_BEDS:
		_green_bed(st, float(bed[0]), float(bed[1]), float(bed[2]), float(bed[3]))
		count += 1
	_tram_rail_fence(st, 29.0, 116.0, 11.75)

	# 3. North pub terrace (u = 4.6..23.2, v = 1.2..5.5 m): planters, 5 umbrellas, 8 tables, red chairs.
	for pu: float in [6.0, 9.2, 12.4, 15.6, 18.8, 22.0]:
		_planter(st, _xf(pu, 5.45, 0.0), 2.2)
		count += 1
	_planter(st, _xf(4.6, 3.3, 90.0), 3.6)
	_planter(st, _xf(23.2, 3.3, 90.0), 3.6)
	count += 2
	# The summer set (umbrellas, tables, chairs and the people sitting at them) is a separate pour
	# the hub hides in Zima (place.gd `pour_summer`); the planters, benches and lights stay all year.
	var summer := SurfaceTool.new()
	summer.begin(Mesh.PRIMITIVE_TRIANGLES)
	for uu: float in [7.2, 10.8, 14.4, 18.0, 21.4]:
		_umbrella(summer, _xf(uu, 3.2, 0.0))
		count += 1
	for t: Array in PUB_TABLES:
		_pub_table_set(summer, _xf(float(t[0]), float(t[1]), 0.0), int(t[2]), int(t[3]))
		count += 1
	_terrace_lights(st, 5.2, 22.6, 5.15)

	pour(st.commit(), true, "BankowyEastStrip")
	pour_summer(summer.commit(), true, "BankowyEastTerrace")


func _xf(u: float, v: float, yaw_deg: float) -> Transform3D:
	var p := BE_O + BE_A * u + BE_B * v
	var y: float = map.ground_height(p.x, p.y)
	var base := Basis(Vector3(BE_A.x, 0.0, BE_A.y), Vector3.UP, Vector3(BE_B.x, 0.0, BE_B.y))
	return Transform3D(base * Basis(Vector3.UP, deg_to_rad(yaw_deg)), Vector3(p.x, y, p.y))


## Warsaw backless wooden slatted park bench on two pale concrete end cubes (CAoSFk..._h130.jpg).
func _wooden_bench(st: SurfaceTool, xf: Transform3D) -> void:
	# Two concrete end blocks (2.15 m total span, 0.48 m deep, 0.40 m high).
	Props._xbox(st, xf, Vector3(-0.92, 0.20, 0.0), Vector3(0.26, 0.40, 0.48), CONCRETE)
	Props._xbox(st, xf, Vector3(0.92, 0.20, 0.0), Vector3(0.26, 0.40, 0.48), CONCRETE)
	# Under-frame dark steel bar strictly between blocks + 4 warm wooden seat slats cleanly on top.
	Props._xbox(st, xf, Vector3(0.0, 0.37, 0.0), Vector3(1.54, 0.05, 0.32), METAL)
	for sz: float in [-0.17, -0.058, 0.058, 0.17]:
		Props._xbox(st, xf, Vector3(0.0, 0.425, sz), Vector3(2.12, 0.05, 0.082), WOOD_SLAT)


## Planted green bed with low kerb, dark soil, clipped boxwood hedge mass, and grass tufts.
func _green_bed(st: SurfaceTool, u0: float, u1: float, vc: float, hw: float) -> void:
	var length := u1 - u0
	var uc := (u0 + u1) * 0.5
	var xf := _xf(uc, vc, 0.0)
	# Low concrete kerb (0..0.12) and soil bed sitting cleanly on top (0.12..0.16).
	Props._xbox(st, xf, Vector3(0.0, 0.06, 0.0), Vector3(length, 0.12, hw * 2.0), CONCRETE)
	Props._xbox(st, xf, Vector3(0.0, 0.14, 0.0), Vector3(length - 0.18, 0.04, hw * 2.0 - 0.18), SOIL)
	# Strictly separated clipped hedge row (z < +0.15) and front grass tufts (z > +0.35).
	var n := maxi(1, int(floor(length / 3.0)))
	var step := (length - 0.5) / float(n)
	for i in n:
		var lx := -length * 0.5 + 0.25 + (float(i) + 0.5) * step
		var h_col := HEDGE_A if (i % 2 == 0) else HEDGE_B
		var hh := 0.54 if (i % 3 != 0) else 0.68
		Props._xbox(st, xf, Vector3(lx, 0.16 + hh * 0.5, -hw * 0.28), Vector3(step * 0.86, hh, hw * 0.92), h_col)
		Props._xbox(st, xf, Vector3(lx, 0.16 + 0.22, hw * 0.58), Vector3(step * 0.70, 0.44, hw * 0.46), GRASS_TUFT)


## Low dark green/grey protective rail along the tram-side edge of the green strip.
func _tram_rail_fence(st: SurfaceTool, u0: float, u1: float, v: float) -> void:
	var seg_len := 4.0
	var u := u0
	while u + seg_len <= u1:
		# Leave pedestrian crossing gaps at u ~55..60 and u ~92..96.
		if (u < 55.0 or u > 60.5) and (u < 92.0 or u > 96.0):
			var xf := _xf(u + seg_len * 0.5, v, 0.0)
			# Posts sit strictly at segment ends; rails span between posts with zero overlap.
			Props._xbox(st, xf, Vector3(-seg_len * 0.48, 0.42, 0.0), Vector3(0.06, 0.84, 0.06), METAL)
			Props._xbox(st, xf, Vector3(seg_len * 0.48, 0.42, 0.0), Vector3(0.06, 0.84, 0.06), METAL)
			Props._xbox(st, xf, Vector3(0.0, 0.78, 0.0), Vector3(seg_len - 0.22, 0.05, 0.04), METAL)
			Props._xbox(st, xf, Vector3(0.0, 0.40, 0.0), Vector3(seg_len - 0.22, 0.04, 0.04), METAL)
		u += seg_len


## Wooden terrace planter box with clipped greenery sitting cleanly on top.
func _planter(st: SurfaceTool, xf: Transform3D, length: float) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.28, 0.0), Vector3(length, 0.56, 0.44), WOOD_DARK)
	Props._xbox(st, xf, Vector3(0.0, 0.72, 0.0), Vector3(length - 0.12, 0.32, 0.34), HEDGE_B)


## Large cream-white pub terrace umbrella (parasol) on dark steel pole & square base.
func _umbrella(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.04, 0.0), Vector3(0.54, 0.08, 0.54), METAL)
	Props._xbox(st, xf, Vector3(0.0, 1.205, 0.0), Vector3(0.07, 2.25, 0.07), METAL)
	# Stepped square canopy + valance rim (0.08..2.33 pole, 2.33..2.43 rim, 2.43..2.61 mid, 2.61..2.75 cap).
	Props._xbox(st, xf, Vector3(0.0, 2.38, 0.0), Vector3(2.65, 0.10, 2.65), UMBRELLA_RIM)
	Props._xbox(st, xf, Vector3(0.0, 2.52, 0.0), Vector3(2.25, 0.18, 2.25), UMBRELLA)
	Props._xbox(st, xf, Vector3(0.0, 2.68, 0.0), Vector3(1.15, 0.14, 1.15), UMBRELLA)


## Pub terrace wooden table with bright red chairs and seated guests.
func _pub_table_set(st: SurfaceTool, xf: Transform3D, chairs: int, seed_k: int) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.03, 0.0), Vector3(0.46, 0.06, 0.46), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.40, 0.0), Vector3(0.07, 0.68, 0.07), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.765, 0.0), Vector3(0.84, 0.05, 0.84), TABLE_WOOD)
	var angles: Array = [0.0, PI] if chairs == 2 else [0.0, 2.094, 4.188]
	for i in angles.size():
		var turn := Basis(Vector3.UP, float(angles[i]))
		var cxf := Transform3D(xf.basis * turn, xf * (turn * Vector3(0.0, 0.0, 0.66)))
		_red_chair(st, cxf)
		if (seed_k + i) % 3 != 2:
			_seated_person(st, Transform3D(cxf.basis * Basis(Vector3.UP, PI), cxf.origin), (seed_k + i) % SHIRTS.size())


## Bright red café/pub chair (brief: "a pub terrace with umbrellas and red chairs").
func _red_chair(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-0.18, 0.18]:
		for sz: float in [-0.18, 0.18]:
			Props._xbox(st, xf, Vector3(sx, 0.2175, sz), Vector3(0.035, 0.435, 0.035), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.46, 0.0), Vector3(0.42, 0.05, 0.42), RED_CHAIR)
	Props._xbox(st, xf, Vector3(0.0, 0.685, 0.185), Vector3(0.42, 0.40, 0.05), RED_CHAIR)


## Warm evening terrace lantern posts along the pub terrace edge (LIT_SIGN; every lamp sits
## directly atop its own grounded post so no 48 m probe tile cut can separate it from ground).
func _terrace_lights(st: SurfaceTool, u0: float, u1: float, v: float) -> void:
	var top_y := 2.68
	for k in 7:
		var u := lerpf(u0, u1, float(k) / 6.0)
		var xf := _xf(u, v, 0.0)
		Props._xbox(st, xf, Vector3(0.0, top_y * 0.5, 0.0), Vector3(0.06, top_y, 0.06), METAL)
		Props._xbox(st, xf, Vector3(0.0, top_y + 0.08, 0.0), Vector3(0.16, 0.16, 0.16), BULB_WARM, Models.LIT_SIGN)
		Props._xbox(st, xf, Vector3(0.0, top_y + 0.18, 0.0), Vector3(0.22, 0.04, 0.22), METAL)


func _seated_person(st: SurfaceTool, xf: Transform3D, idx: int) -> void:
	var shirt := Color(SHIRTS[idx % SHIRTS.size()])
	var pants := Color(TROUSERS[idx % TROUSERS.size()])
	Props._xbox(st, xf, Vector3(0.0, 0.555, 0.06), Vector3(0.36, 0.14, 0.34), pants)
	Props._xbox(st, xf, Vector3(0.0, 0.2425, 0.25), Vector3(0.30, 0.485, 0.10), pants)
	Props._xbox(st, xf, Vector3(0.0, 0.885, -0.04), Vector3(0.38, 0.52, 0.22), shirt)
	Props._xbox(st, xf, Vector3(0.0, 1.255, -0.02), Vector3(0.20, 0.22, 0.20), Color("#e5be9e"))


func _standing_person(st: SurfaceTool, xf: Transform3D, idx: int) -> void:
	var shirt := Color(SHIRTS[idx % SHIRTS.size()])
	var pants := Color(TROUSERS[idx % TROUSERS.size()])
	Props._xbox(st, xf, Vector3(0.0, 0.42, 0.0), Vector3(0.28, 0.84, 0.18), pants)
	Props._xbox(st, xf, Vector3(0.0, 1.12, 0.0), Vector3(0.38, 0.56, 0.22), shirt)
	Props._xbox(st, xf, Vector3(0.0, 1.51, 0.0), Vector3(0.20, 0.22, 0.20), Color("#e5be9e"))
	# Small grocery shopping bag in hand (strictly clear of leg/torso boxes).
	Props._xbox(st, xf, Vector3(0.26, 0.62, 0.0), Vector3(0.14, 0.34, 0.24), Color("#e8e4da"))
