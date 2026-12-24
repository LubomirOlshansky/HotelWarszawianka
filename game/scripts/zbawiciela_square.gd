extends "res://scripts/place.gd"
## Plac Zbawiciela's small things by day (F, 2026-12-24: the place of a still reel): the round
## pattern of dark setts in the pavement by Mokotowska 19, the white parasols and the white tent of
## the café garden before the north-east arcade, and the brown tram-power box on the round lawn's
## south edge. Read off the 3D view from the reel's camera and Street View of June and August 2026
## (local refs/ only). The night's taxis and patrol car are zbawiciela_night.gd's; the beds, trees,
## hedges and tram bed are map data (tools/zbawiciela_ground.py).

const Props := preload("res://scripts/props.gd")

## One batch with the other dressing of the square's sector.
const ANCHOR := Vector2(-411.0, 1526.0)

## The pattern: the hub, two rings round it, a third ring set 1 m north, and the spokes (ends; the
## two long ones run on to the house).
const HUB := Vector2(-410.5, 1525.5)
const RINGS := [[HUB, 2.4], [HUB, 4.2], [Vector2(-410.5, 1524.6), 6.3]]
const SPOKE := 4.2
const LONG_SPOKES := [Vector2(-405.0, 1515.8), Vector2(-414.8, 1516.1)]
const SETT := Color("#7d7468")
const LINE_W := 0.24
const LIFT := 0.18   # the drawn pavement lies up to 0.15 m over the terrain (seen at 0.075: hidden)

const PARASOLS := [Vector2(-377.6, 1543.4), Vector2(-380.0, 1543.6), Vector2(-376.7, 1546.4)]
const CLOTH := Color("#f1efe9")
const TENT := Vector2(-374.7, 1550.4)
const TENT_YAW := deg_to_rad(-24.0)
## The yard gate by the curved house (Nowowiejska's side): the brick end wall and the arch lie on the
## drawn house's south side, the low pavilion with the cream roof stands before them.
const YARD_X := [-492.6, -487.7, -480.3]   # the brick from the first to the second, the gate wing to the third
const YARD_Z := [1584.0, 1582.5]
const WING_TOP := 20.2
const BRICK := Color("#a8685c")
const PAVILION := [Vector2(-512.9, 1586.1), Vector2(-487.9, 1587.0), 5.6, 4.2]   # its middle line, depth, height
const BOX := Vector2(-401.6, 1585.2)
const BOX_YAW := deg_to_rad(36.0)


func build() -> void:
	var flat := _tool()
	for i in RINGS.size():   # each set lies a little over the one it crosses, or the two flicker
		_circle(flat, RINGS[i][0], RINGS[i][1], LIFT + (0.06 if i == RINGS.size() - 1 else 0.03))
	for k in 8:
		var way := Vector2.from_angle(TAU * k / 8.0 + 0.22)
		_line(flat, HUB + way * 0.5, HUB + way * SPOKE)
	for tip: Vector2 in LONG_SPOKES:
		_line(flat, HUB + (tip - HUB).normalized() * (SPOKE + LINE_W), tip)
	pour_summer(flat, false, "ZbawicielaPattern", ANCHOR)   # snow covers it in Zima

	var st := _tool()
	var cabin := _at(BOX, BOX_YAW)
	Props.obox(st, cabin * Vector3(0, 1.1, 0), cabin.basis, Vector3(1.9, 2.2, 1.5), Color("#6f5348"))
	Props.obox(st, cabin * Vector3(0, 2.28, 0), cabin.basis, Vector3(2.3, 0.16, 1.9), Color("#d8cdb9"))
	pour(st, true, "ZbawicielaBox", ANCHOR)
	count = 1
	_yard()

	var summer := _tool()
	for at: Vector2 in PARASOLS:
		Props.add_cafe_set(summer, _at(at, 0.4), CLOTH)
		count += 1
	_tent(summer, _at(TENT, TENT_YAW))
	pour_summer(summer, true, "ZbawicielaGarden", ANCHOR)


## The brick end wall, the gate's dark arch and the pavilion.
func _yard() -> void:
	var st := _tool()
	var g := float(map.terrain_height(YARD_X[1], YARD_Z[1]))
	var brick_w: float = YARD_X[1] - YARD_X[0]
	Props.obox(st, Vector3((YARD_X[0] + YARD_X[1]) * 0.5, g + WING_TOP * 0.5, YARD_Z[0]), Basis(), Vector3(brick_w, WING_TOP, 0.16), BRICK)
	var gate := Vector3((YARD_X[1] + YARD_X[2]) * 0.5 - 0.3, g, YARD_Z[1])
	var dark := Color("#26272c")
	Props.obox(st, gate + Vector3(0, 2.0, 0), Basis(), Vector3(4.0, 4.0, 0.2), dark)
	for i in 4:   # the round head in steps
		var y := 4.0 + (i + 0.5) * 0.45
		Props.obox(st, gate + Vector3(0, y, 0), Basis(), Vector3(4.0 * sqrt(1.0 - pow((i + 0.5) / 4.0, 2.0)), 0.45, 0.2), dark)
	var a: Vector2 = PAVILION[0]
	var b: Vector2 = PAVILION[1]
	var middle := (a + b) * 0.5
	var turn := Basis(Vector3.UP, -(b - a).angle())
	var xf := Transform3D(turn, Vector3(middle.x, float(map.terrain_height(middle.x, middle.y)), middle.y))
	var long := a.distance_to(b)
	var deep: float = PAVILION[2]
	var high: float = PAVILION[3]
	Props.obox(st, xf * Vector3(0, high * 0.5, 0), turn, Vector3(long - 0.4, high, deep - 0.4), Color("#5b6a72"))
	Props.obox(st, xf * Vector3(0, high + 0.1, 0), turn, Vector3(long, 0.5, deep), Color("#d9c79e"))
	var bays := 6
	for i in bays + 1:
		var x := lerpf(-long * 0.5 + 0.2, long * 0.5 - 0.2, float(i) / bays)
		Props.obox(st, xf * Vector3(x, high * 0.5 - 0.1, deep * 0.5 - 0.2), turn, Vector3(0.35, high, 0.3), Color("#e9e5da"))
	pour(st, true, "ZbawicielaYard", ANCHOR)
	count += 1


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, float(map.terrain_height(p.x, p.y)), p.y))


## The garden's flat white roof on four legs, a bar table under it.
func _tent(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Props.obox(st, xf * Vector3(sx * 1.6, 1.2, sz * 2.2), xf.basis, Vector3(0.08, 2.4, 0.08), CLOTH.darkened(0.25))
	Props.obox(st, xf * Vector3(0, 2.46, 0), xf.basis, Vector3(3.6, 0.12, 4.8), CLOTH)
	Props.obox(st, xf * Vector3(0, 0.55, 0), xf.basis, Vector3(0.8, 1.1, 3.4), Color("#8a5a34"))
	count += 1


func _circle(st: SurfaceTool, c: Vector2, r: float, lift: float) -> void:
	var n := roundi(r * 5.0)
	for i in n:
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		_slab(st, c + a * (r - LINE_W * 0.5), c + b * (r - LINE_W * 0.5), c + b * (r + LINE_W * 0.5), c + a * (r + LINE_W * 0.5), lift)


func _line(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	var side := (b - a).normalized().orthogonal() * LINE_W * 0.5
	var pieces := maxi(1, ceili(a.distance_to(b) / 2.5))
	for i in pieces:
		var p := a.lerp(b, float(i) / pieces)
		var q := a.lerp(b, float(i + 1) / pieces)
		_slab(st, p - side, q - side, q + side, p + side)


## The ground as it is drawn: its coarse mesh lies up to 18 cm over the terrain, which would hide the setts.
func _drawn(p: Vector2) -> float:
	var h := float(map.terrain_height(p.x, p.y))
	return maxf(h, float(map.call("_drawn_height", p.x, p.y))) if map.has_method("_drawn_height") else h


## A flat dark slab on the ground, facing up whichever way its corners run.
func _slab(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift := LIFT) -> void:
	var p: Array[Vector3] = []
	for q: Vector2 in [a, b, c, d]:
		p.append(Vector3(q.x, _drawn(q) + lift, q.y))
	if (p[2] - p[0]).cross(p[1] - p[0]).y < 0.0:
		p.reverse()
	Props.tri(st, p[0], p[1], p[2], Vector3.UP, SETT)
	Props.tri(st, p[0], p[2], p[3], Vector3.UP, SETT)
