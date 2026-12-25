extends "res://scripts/place.gd"
## The pavements of Aleje Jerozolimskie between the Rotunda and the Palm as they stand in 2026
## (street photos of May and September 2026): the slanted rows of parked cars before no. 42 and across from it, the
## restaurant's tables and hedge at its west end, the milk bar's blue and green parasols behind a
## white fence before no. 32, the burger place's tables at no. 23. The houses are aleje_mid.gd's;
## trees, lamps, stops and advertising columns are map data.

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")

## u runs along the avenue from the Rotunda's corner to the east, v across it to the south (metres).
const O := Vector2(-810.0, 425.0)
const U := Vector2(0.95475, -0.29738)
const V := Vector2(0.29738, 0.95475)
const HEDGE := Color("#48662f")
const PLANTER := Color("#8d8a83")

## The slanted rows, north then south: from and to (u), the line the cars stand on at both ends (v), their
## turn off square, and what already stands in the row (u: trees, lamps), whose bays stay empty.
const ROWS := [
	[139.0, 233.0, 5.35, 2.35, 28.0, [168.0, 181.0, 209.0]],
	[195.0, 241.0, 36.2, 35.9, -28.0, [234.0, 237.25]],
]
const CAR_STEP := 3.25


func build() -> void:
	var spots: Array[Transform3D] = []
	var paints: Array[Color] = []
	for row: Array in ROWS:
		var from := float(row[0])
		var length := float(row[1]) - from
		for k in int(length / CAR_STEP):
			var u := from + k * CAR_STEP
			var blocked := k % 9 == 5   # a free bay now and then
			for gap: float in row[5]:
				blocked = blocked or absf(u - gap) < 1.6
			if blocked:
				continue
			var at := _at(u, lerpf(float(row[2]), float(row[3]), k * CAR_STEP / length), deg_to_rad(float(row[4])) + (PI if k % 4 == 1 else 0.0))
			spots.append(at)
			paints.append(Models.parked_paint(at.origin.x, at.origin.z, 42 + k))
	var parked: Callable = ctx.get("parked", Callable())
	if parked.is_valid():
		parked.call(spots, Models.parked_mesh(), Models.material(), paints)
	count = spots.size()

	var st := _tool()
	for h: Array in [[100.0, 112.0, 6.6], [114.5, 124.0, 6.6], [150.0, 160.0, 34.9], [162.5, 172.0, 35.0]]:
		_hedge(st, float(h[0]), float(h[1]), float(h[2]))
	for k in 9:   # the milk bar's white lattice fence, along the kerb
		var a := _at(453.0 + k * 2.1, -4.35)
		Props.obox(st, a * Vector3(0, 0.85, 0), a.basis, Vector3(2.0, 0.1, 0.06), Color("#f3f1ea"))
		Props.obox(st, a * Vector3(0, 0.45, 0), a.basis, Vector3(2.0, 0.42, 0.04), Color("#e3e0d6"))
		Props.obox(st, a * Vector3(-1.0, 0.45, 0), a.basis, Vector3(0.1, 0.9, 0.1), Color("#f3f1ea"))
	pour(st, true, "AlejeMid", _p(180.0, 0.0))

	var summer := _tool()
	for u: float in [99.5, 102.4, 105.3]:
		Props.add_cafe_set(summer, _at(u, 0.4, 0.2), Color("#efe3c2"))
	for k in 6:
		Props.add_cafe_set(summer, _at(454.2 + k * 3.0, -5.75), Color("#3fa7cf") if k < 3 else Color("#4fae4a"))
	for u: float in [247.0, 250.0, 253.0]:
		Props.add_cafe_set(summer, _at(u, 37.6, 0.1), Color("#f1efe9"))
	pour_summer(summer, true, "AlejeMidGardens", _p(180.0, 0.0))


func _p(u: float, v: float) -> Vector2:
	return O + U * u + V * v


## A frame at u, v whose x runs along the avenue, turned by `yaw`.
func _at(u: float, v: float, yaw := 0.0) -> Transform3D:
	var p := _p(u, v)
	return Transform3D(Basis(Vector3.UP, -U.angle() + yaw), Vector3(p.x, float(map.terrain_height(p.x, p.y)), p.y))


func _hedge(st: SurfaceTool, u0: float, u1: float, v: float) -> void:
	var n := maxi(1, roundi((u1 - u0) / 4.0))
	var step := (u1 - u0) / n
	for k in n:
		var a := _at(u0 + (k + 0.5) * step, v)
		Props.obox(st, a * Vector3(0, 0.2, 0), a.basis, Vector3(step - 0.15, 0.4, 1.3), PLANTER)
		Props.obox(st, a * Vector3(0, 0.75, 0), a.basis, Vector3(step - 0.35, 0.75, 1.1), HEDGE.lightened(0.05 * (k % 3)))


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st
