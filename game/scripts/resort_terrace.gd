extends "res://scripts/place.gd"
## RESORTO · Bielańska 1 outdoor café terrace and crowd (docs/landmarks/specs/resort.md):
## 10 bistro table sets with chairs on the SSE paved forecourt and ENE corner sidewalk, 2 patio
## heaters, 5 wooden planters with greenery, warm overhead terrace string lights (LIT_SIGN), and
## a lively terrace crowd (seated groups at tables plus standing guests and smokers at the corner
## entrance) built from the shared Props kit (props.gd).
## Poured into the Places sector mesh (`pour`): zero extra draw calls, zero new materials.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

## Pavilion footprint corners (landmarks/niecala.gd RESORT_*).
const CORNER_SSW := Vector2(-1152.0, -1083.7)
const CORNER_ESE := Vector2(-1139.6, -1089.9)
const CORNER_NNE := Vector2(-1148.8, -1108.2)
## Slight scale boost so low-poly people read clearly at the isometric driving camera zoom.
const PERSON_SCALE := 1.05
const SHIRTS := [
	"#c83834", "#2e62a8", "#e8c03c", "#ece8df", "#3a7a48",
	"#7852a8", "#df7832", "#2b2c32", "#d88ca4", "#489db2",
	"#8a5c3c", "#d2c9b6",
]
const TROUSERS := ["#2a303c", "#3a3d45", "#685848", "#22252b", "#465264"]
const METAL := Color("#2a2c30")
const TABLE_TOP := Color("#e4ddd0")
const CHAIR_WOOD := Color("#7d5232")
const PLANTER_WOOD := Color("#8a613c")
const FOLIAGE := Color("#3d6a37")
const BULB_WARM := Color("#ffd98a")

## SSE terrace tables: [u along SSW->ESE, v outward onto forecourt, chair_count, seat_seed].
const SSE_TABLES := [
	# Under the black terrace pergola (u = 0.5..9.5, v = 1.6..4.0).
	[1.7, 2.0, 2, 0],
	[4.7, 2.0, 3, 2],
	[7.7, 2.0, 2, 4],
	[3.1, 3.7, 3, 6],
	[6.3, 3.7, 2, 8],
	# Open forecourt row just outside the pergola (well clear of Senatorska kerb > 10 m out).
	[1.8, 5.7, 2, 10],
	[4.8, 5.7, 2, 1],
	[7.8, 5.7, 2, 3],
]
## ENE sidewalk bistro tables under the Bielańska awning: [u along ESE->NNE, v outward, seat_seed].
const ENE_TABLES := [
	[3.0, 1.35, 5],
	[6.5, 1.35, 7],
]
## Standing guests and smokers in SSE frame: [u, v, yaw_deg, shirt_idx, smoking].
const STANDERS := [
	# Three chatting by the ESE corner entrance (two smoking).
	[11.0, 2.25, 25.0, 0, true],
	[11.95, 2.55, -135.0, 3, false],
	[12.75, 1.85, -70.0, 7, true],
	# Two friends standing near the outer terrace edge (one smoking).
	[9.1, 5.35, 45.0, 9, true],
	[9.85, 5.95, -120.0, 2, false],
]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# SSE local frame: `a` runs SSW -> ESE, `b` points SSE outward onto the forecourt.
	var sse_a := (CORNER_ESE - CORNER_SSW).normalized()
	var sse_b := Vector2(-sse_a.y, sse_a.x)
	# ENE local frame: `a` runs ESE -> NNE, `b` points ENE outward toward Bielańska.
	var ene_a := (CORNER_NNE - CORNER_ESE).normalized()
	var ene_b := Vector2(-ene_a.y, ene_a.x)

	# 8 terrace table sets with chairs and seated guests on the SSE forecourt.
	for t: Array in SSE_TABLES:
		var xf := _frame_xf(CORNER_SSW, sse_a, sse_b, float(t[0]), float(t[1]), 0.0)
		_bistro_set(st, xf, int(t[2]), int(t[3]))
		count += 1
	# 2 bistro table sets along the ENE sidewalk under the awning (chairs aligned along the sidewalk).
	for t: Array in ENE_TABLES:
		var xf := _frame_xf(CORNER_ESE, ene_a, ene_b, float(t[0]), float(t[1]), 90.0)
		_bistro_set(st, xf, 2, int(t[2]))
		count += 1
	# 2 gas patio heaters flanking the pergola terrace.
	for hu: float in [0.75, 9.25]:
		Props.add_patio_heater(st, _frame_xf(CORNER_SSW, sse_a, sse_b, hu, 4.15, 0.0))
		count += 1
	# 5 wooden planter boxes framing the forecourt edge and entrance corner.
	for pl: Array in [[0.7, 7.05, 0.0], [3.3, 7.05, 0.0], [6.2, 7.05, 0.0], [8.8, 7.05, 0.0], [10.15, 3.1, 90.0]]:
		_planter(st, _frame_xf(CORNER_SSW, sse_a, sse_b, float(pl[0]), float(pl[1]), float(pl[2])))
		count += 1
	# Warm overhead terrace string lights on 4 grounded dark steel posts along the open forecourt.
	_string_lights(st, CORNER_SSW, sse_a, sse_b)
	# Standing guests and smokers at the corner door and terrace edge.
	for s: Array in STANDERS:
		var xf := _frame_xf(CORNER_SSW, sse_a, sse_b, float(s[0]), float(s[1]), float(s[2]))
		_person(st, xf, int(s[3]), 1.0, bool(s[4]))
		count += 1

	pour(st.commit(), true, "ResortTerrace")


## World Transform3D at local (u, v) in a wall frame, turned `yaw_deg` around +Y, sitting on ground.
func _frame_xf(origin: Vector2, a: Vector2, b: Vector2, u: float, v: float, yaw_deg: float) -> Transform3D:
	var p := origin + a * u + b * v
	var y: float = map.ground_height(p.x, p.y)
	var base := Basis(Vector3(a.x, 0.0, a.y), Vector3.UP, Vector3(b.x, 0.0, b.y))
	return Transform3D(base * Basis(Vector3.UP, deg_to_rad(yaw_deg)), Vector3(p.x, y, p.y))


## One bistro table with `chairs` (2 or 3) chairs and seated guests (clean non-overlapping boxes).
func _bistro_set(st: SurfaceTool, xf: Transform3D, chairs: int, seed_k: int) -> void:
	# Table base, slim stem, and top (all strictly separated vertically: 0..0.06, 0.06..0.74, 0.74..0.79).
	Props._xbox(st, xf, Vector3(0.0, 0.03, 0.0), Vector3(0.44, 0.06, 0.44), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.40, 0.0), Vector3(0.07, 0.68, 0.07), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.765, 0.0), Vector3(0.76, 0.05, 0.76), TABLE_TOP)
	var angles: Array = [0.0, PI] if chairs == 2 else [0.0, 2.094, 4.188]
	for i in angles.size():
		var ang: float = angles[i]
		var turn := Basis(Vector3.UP, ang)
		var cxf := Transform3D(xf.basis * turn, xf * (turn * Vector3(0.0, 0.0, 0.64)))
		_chair(st, cxf)
		# Seat guests in most chairs (leave occasional empty chair so the terrace looks natural).
		if (seed_k + i) % 5 != 4:
			var pxf := Transform3D(cxf.basis, cxf * Vector3(0.0, 0.06, -0.05))
			_person(st, pxf, seed_k + i * 3, 0.66, false)


## One bistro chair facing -Z (toward the table): four corner legs clear of the seated figure's
## legs, seat, and offset backrest (strictly non-coplanar faces).
func _chair(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-0.19, 0.19]:
		for sz: float in [-0.21, 0.16]:
			Props._xbox(st, xf, Vector3(sx, 0.205, sz), Vector3(0.05, 0.41, 0.05), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.435, -0.02), Vector3(0.46, 0.05, 0.44), CHAIR_WOOD)
	# Backrest rear face (+0.26) sits 6 cm behind seat rear face (+0.20), zero coplanar overlap.
	Props._xbox(st, xf, Vector3(0.0, 0.68, 0.235), Vector3(0.46, 0.44, 0.05), CHAIR_WOOD)


## Wooden rectangular planter box with layered greenery (seen along Resort's forecourt edge).
func _planter(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.28, 0.0), Vector3(1.30, 0.56, 0.50), PLANTER_WOOD)
	Props._xbox(st, xf, Vector3(0.0, 0.74, 0.0), Vector3(1.12, 0.36, 0.38), FOLIAGE)
	Props._xbox(st, xf, Vector3(0.0, 1.04, 0.0), Vector3(0.72, 0.24, 0.26), FOLIAGE.lightened(0.12))


## Warm terrace string lights hung between 4 grounded slim steel posts along the open forecourt.
## Connected post -> cable -> bulbs so every piece stays grounded (zero float defects).
func _string_lights(st: SurfaceTool, origin: Vector2, a: Vector2, b: Vector2) -> void:
	var post_us := [0.65, 3.55, 6.45, 9.35]
	var v_line := 6.65
	var top_y := 2.72
	var tops: Array[Vector3] = []
	for u: float in post_us:
		var p := origin + a * u + b * v_line
		var gy: float = map.ground_height(p.x, p.y)
		var xf := _frame_xf(origin, a, b, u, v_line, 0.0)
		Props._xbox(st, xf, Vector3(0.0, top_y * 0.5, 0.0), Vector3(0.07, top_y, 0.07), METAL)
		tops.append(Vector3(p.x, gy + top_y - 0.04, p.y))
	for i in tops.size() - 1:
		var p0 := tops[i]
		var p1 := tops[i + 1]
		Props.beam(st, p0, p1, 0.03, 0.03, METAL)
		for k in 3:
			var t := (float(k) + 0.5) / 3.0
			var c := p0.lerp(p1, t) + Vector3.DOWN * 0.07
			Props.box(st, c, Vector3(0.11, 0.12, 0.11), BULB_WARM, Models.LIT_SIGN)


## One low-poly person from the shared Props kit at `xf`, scaled `h_mul` tall (1.0 standing).
func _person(st: SurfaceTool, xf: Transform3D, k: int, h_mul: float, smoking: bool) -> void:
	var m := Props.person(Color(SHIRTS[k % SHIRTS.size()]), Color(TROUSERS[k % TROUSERS.size()]), false, smoking)
	var b := xf.basis * Basis.from_scale(Vector3(PERSON_SCALE, PERSON_SCALE * h_mul, PERSON_SCALE))
	st.append_from(m, 0, Transform3D(b, xf.origin))
