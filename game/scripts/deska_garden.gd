extends "res://scripts/place.gd"
## WTS DESKA tennis club (landmark site `deski`, landmarks/ujazdow.gd): the lawn beside the outdoor
## padel court. Six cream canvas sling deckchairs on black folding frames stand on the grass strip
## right by the cage in two groups, facing it (two are occupied by seated visitors, a sports bag
## beside one), a visitor stands by the court door, a small white football goal stands on the open
## lawn (mouth to the hall side) and one park bench sits on the paved walk, all from the shared
## Props kit (props.gd) and beams. Reference: the club's photos (cream deckchairs with a dark brown
## club band, grey hall behind). Daytime only, no lights, nothing on the court's foundation.
## Poured into the Places sector mesh (`pour`): zero extra draw calls, zero new materials.

const Props := preload("res://scripts/props.gd")

## The club's hall frame (ujazdow.gd): world = ORIGIN + u * AXIS_U + v * AXIS_V, x east, z south.
const ORIGIN := Vector2(1613.4, 1229.1)
const AXIS_U := Vector2(0.88, -0.475)
## Deckchair rows on the grass strip by the cage (v), and the u of each chair in its two groups.
const CHAIR_V := 59.6
const CHAIR_US := [19.0, 20.4, 21.8, 31.8, 33.2, 34.6]
## Chairs (by index in CHAIR_US) with a seated visitor, and the shirt of each.
const OCCUPIED := {1: "#2e62a8", 4: "#c83834"}
const FRAME_BLACK := Color("#1f2024")
const SLING := Color("#e2d6bb")
const CLUB_BAND := Color("#5a3a2a")
const SKIN := Color("#e2b48c")
const HAIR := Color("#4a3426")
const TROUSERS := Color("#2a303c")
const BAG := Color("#26282e")
const GOAL_WHITE := Color("#f1f1ec")
const NET := Color("#d8dad6")
## Seed of the few degrees each chair is turned (deterministic).
const YAW_SEED := 2604


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = YAW_SEED
	for i in CHAIR_US.size():
		var yaw := rng.randf_range(-7.0, 7.0)
		var xf := _frame_xf(float(CHAIR_US[i]), CHAIR_V, yaw)
		_deckchair(st, xf)
		count += 1
		if OCCUPIED.has(i):
			_seated(st, xf, Color(OCCUPIED[i]))
			count += 1
	# A sports bag on the grass beside the second chair of the left group.
	var bag_xf := _frame_xf(23.0, CHAIR_V + 0.1, 20.0)
	Props._xbox(st, bag_xf, Vector3(0.0, 0.14, 0.0), Vector3(0.55, 0.28, 0.28), BAG)
	Props._xbox(st, bag_xf, Vector3(0.0, 0.3, 0.0), Vector3(0.3, 0.04, 0.05), BAG.lightened(0.2))
	count += 1
	# The visitor by the court door, looking at the court.
	_person(st, _frame_xf(27.0, 60.3, 0.0), Color("#3a7a48"), TROUSERS)
	count += 1
	# The small football goal on the open lawn, mouth towards -u (the hall's west end).
	_goal(st, _frame_xf(56.0, 52.0, 90.0))
	count += 1
	# One park bench on the walk side, facing the court (-v).
	Props.add_long_bench(st, _frame_xf(8.0, 62.2, 0.0), 1.8)
	count += 1
	pour(st.commit(), true, "DeskaGarden")


## World Transform3D at hall-frame (u, v), turned `yaw_deg` around +Y, on the ground. Local -z faces
## -v (the court) at yaw 0.
func _frame_xf(u: float, v: float, yaw_deg: float) -> Transform3D:
	var b := Vector2(-AXIS_U.y, AXIS_U.x)
	var p := ORIGIN + AXIS_U * u + b * v
	var y: float = map.ground_height(p.x, p.y)
	var base := Basis(Vector3(AXIS_U.x, 0.0, AXIS_U.y), Vector3.UP, Vector3(b.x, 0.0, b.y))
	return Transform3D(base * Basis(Vector3.UP, deg_to_rad(yaw_deg)), Vector3(p.x, y, p.y))


## One sling deckchair facing -z: two crossed black legs per side, a cream sling sagging from the top
## rail to the front rail, and the club's dark brown band across the sling top. 84 triangles.
func _deckchair(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-0.39, 0.39]:
		Props._xbeam(st, xf, Vector3(sx, 0.0, 0.52), Vector3(sx, 0.95, 0.26), 0.035, 0.035, FRAME_BLACK)
		Props._xbeam(st, xf, Vector3(sx, 0.0, -0.42), Vector3(sx, 0.62, 0.14), 0.035, 0.035, FRAME_BLACK)
	var top := Vector3(0.0, 0.95, 0.26)
	var sag := Vector3(0.0, 0.30, 0.02)
	var front := Vector3(0.0, 0.43, -0.38)
	Props._xbeam(st, xf, top, sag, 0.6, 0.02, SLING)
	Props._xbeam(st, xf, sag, front, 0.6, 0.02, SLING)
	var off := Vector3.ZERO
	Props._xbeam(st, xf, top.lerp(sag, 0.04) + off, top.lerp(sag, 0.23) + off, 0.64, 0.075, CLUB_BAND)


## A visitor sitting in the deckchair at `xf`: thighs forward, shins down, torso leaning back with the
## sling, head and folded arms. 7 boxes and beams.
func _seated(st: SurfaceTool, chair: Transform3D, shirt: Color) -> void:
	# sat 9 cm forward and 3 cm up so the body clears the band on the sling top
	var xf := Transform3D(chair.basis, chair * Vector3(0.0, 0.03, -0.09))
	for sx: float in [-0.1, 0.1]:
		Props._xbeam(st, xf, Vector3(sx, 0.42, 0.06), Vector3(sx, 0.5, -0.3), 0.16, 0.16, TROUSERS)
		Props._xbeam(st, xf, Vector3(sx, 0.48, -0.3), Vector3(sx, 0.08, -0.36), 0.14, 0.14, TROUSERS)
	Props._xbeam(st, xf, Vector3(0.0, 0.5, 0.1), Vector3(0.0, 1.05, 0.28), 0.44, 0.24, shirt)
	Props._xbeam(st, xf, Vector3(0.0, 0.85, 0.18), Vector3(0.0, 0.62, -0.12), 0.58, 0.12, shirt.darkened(0.08))
	Props._xbox(st, xf, Vector3(0.0, 1.27, 0.31), Vector3(0.24, 0.24, 0.24), SKIN)
	Props._xbox(st, xf, Vector3(0.0, 1.4, 0.33), Vector3(0.26, 0.07, 0.27), HAIR)


## One standing person from the Props kit at `xf` (faces -z).
func _person(st: SurfaceTool, xf: Transform3D, shirt: Color, trousers: Color) -> void:
	var m := Props.person(shirt, trousers)
	st.append_from(m, 0, xf)


## A small football goal, 3 m wide and 1.2 m high, mouth at local z = 0 facing -z, two posts and a
## crossbar of white beams, a top and a back bar, and four net bars hanging at the back.
func _goal(st: SurfaceTool, xf: Transform3D) -> void:
	var w := 1.5
	var d := 0.9
	var h := 1.2
	for sx: float in [-w, w]:
		Props._xbeam(st, xf, Vector3(sx, 0.0, 0.0), Vector3(sx, h, 0.0), 0.08, 0.08, GOAL_WHITE)
		Props._xbeam(st, xf, Vector3(sx, h, 0.0), Vector3(sx, 0.6, d), 0.04, 0.04, GOAL_WHITE)
		Props._xbeam(st, xf, Vector3(sx, 0.6, d), Vector3(sx, 0.0, d), 0.04, 0.04, GOAL_WHITE)
		Props._xbeam(st, xf, Vector3(sx, 0.0, 0.0), Vector3(sx, 0.0, d), 0.04, 0.04, GOAL_WHITE)
	Props._xbeam(st, xf, Vector3(-w, h, 0.0), Vector3(w, h, 0.0), 0.08, 0.08, GOAL_WHITE)
	Props._xbeam(st, xf, Vector3(-w, 0.6, d), Vector3(w, 0.6, d), 0.04, 0.04, GOAL_WHITE)
	for k in 4:
		var nx := -1.0 + k * (2.0 / 3.0)
		Props._xbeam(st, xf, Vector3(nx, h * 0.5 + 0.1, 0.0), Vector3(nx, 0.0, d), 0.02, 0.02, NET)
