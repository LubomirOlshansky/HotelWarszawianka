extends "res://scripts/place.gd"
## Plac Krasińskich, the people on the square in front of the Warsaw Uprising monument (F, 2026-12-22:
## a place in a reel has to look alive; the brief: nothing funny here). A school group listens to its
## guide, two people stand before the steps with flowers, a family looks at the soldiers going down the
## manhole, passers-by cross to the Old Town and a few wait at the bus stop.
## The monument, its wreaths and candles are the landmark (landmarks/plac_krasinskich.gd); the ground,
## lamps, trees and bollards are map data (tools/krasinskich_ground.py).
## Everything is poured, so the place adds no draw call of its own.

const Props := preload("res://scripts/props.gd")

## Somebody standing: [x, z, looking at x, looking at z]. The monument's middle is (-1234, -1696).
const GUIDE := [-1228.6, -1689.4, -1224.6, -1684.0]
const GROUP := [[-1226.9, -1686.4], [-1225.6, -1687.3], [-1224.3, -1688.2], [-1226.2, -1684.9], [-1224.9, -1685.7],
		[-1223.5, -1686.7], [-1225.3, -1683.4], [-1223.9, -1684.2], [-1222.5, -1685.2]]
const VISITORS := [
	[-1235.6, -1684.8, -1234.4, -1692.0], [-1234.6, -1685.5, -1233.6, -1692.0],   # with flowers, before the steps
	[-1219.0, -1694.4, -1230.0, -1698.0], [-1218.0, -1693.4, -1230.0, -1698.0],
	[-1231.6, -1670.6, -1235.4, -1674.1], [-1230.6, -1671.8, -1235.4, -1674.1],   # at the manhole group
	[-1213.6, -1680.0, -1222.0, -1688.0], [-1206.4, -1671.6, -1200.0, -1664.0],
	[-1205.4, -1672.5, -1199.0, -1665.0], [-1219.6, -1668.8, -1212.0, -1676.0],
	[-1212.0, -1660.2, -1206.0, -1652.0], [-1240.0, -1664.4, -1246.0, -1672.0],
	[-1232.4, -1654.8, -1226.0, -1648.0], [-1222.6, -1645.6, -1230.0, -1655.0],
]
const CHILDREN := [[-1230.9, -1672.9, -1235.4, -1674.1], [-1220.4, -1668.0, -1212.0, -1676.0]]
const FLOWERS := 2                  # the first visitors who carry a bunch
const COATS: Array[Color] = [Color("#3b4d66"), Color("#8c8f8a"), Color("#6b7f5e"), Color("#a9927a"), Color("#4e4a57"),
		Color("#b7bcc0"), Color("#7a4a44"), Color("#d9d4c7")]
const SCHOOL: Array[Color] = [Color("#3f6ea3"), Color("#e6e2d8"), Color("#c9a94c"), Color("#5a8a64"), Color("#a8504a")]
const TROUSERS: Array[Color] = [Color("#2b3445"), Color("#3a3a3d"), Color("#8f8069"), Color("#4f5a68")]
const PIGEONS := [[-1214.8, -1688.2], [-1213.9, -1687.4], [-1214.4, -1686.6], [-1213.0, -1688.4], [-1212.6, -1686.9],
		[-1215.4, -1687.1], [-1211.9, -1687.9]]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_person(st, GUIDE, COATS[6], TROUSERS[1])
	for i in GROUP.size():
		var g: Array = GROUP[i]
		_person(st, [g[0], g[1], GUIDE[0], GUIDE[1]], SCHOOL[i % SCHOOL.size()], TROUSERS[(i * 3) % TROUSERS.size()], 0.86)
	for i in VISITORS.size():
		var v: Array = VISITORS[i]
		_person(st, v, COATS[i % COATS.size()], TROUSERS[(i * 5 + 1) % TROUSERS.size()])
		if i < FLOWERS:
			var xf := _facing(v)
			Props.obox(st, xf * Vector3(0.05, 1.1, -0.26), xf.basis, Vector3(0.12, 0.36, 0.12), Color("#5d7a4a"))
			Props.obox(st, xf * Vector3(0.05, 1.34, -0.28), xf.basis, Vector3(0.26, 0.18, 0.24), Color("#c8313a") if i == 0 else Color("#f3efe6"))
	for i in CHILDREN.size():
		_person(st, CHILDREN[i], SCHOOL[(i * 2 + 2) % SCHOOL.size()], TROUSERS[i], 0.66)
	for i in PIGEONS.size():
		var at := Vector2(PIGEONS[i][0], PIGEONS[i][1])
		var o := Vector3(at.x, _ground(at), at.y)
		var turn := Basis(Vector3.UP, i * 1.9)
		Props.obox(st, o + Vector3(0, 0.16, 0), turn, Vector3(0.14, 0.15, 0.3), Color("#7d858f"))
		Props.obox(st, o + turn * Vector3(0, 0.28, -0.14), turn, Vector3(0.09, 0.12, 0.1), Color("#5b636e"))
		count += 1
	pour(st, true, "KrasinskichSquare", Vector2(-1228.0, -1686.0))


func _ground(p: Vector2) -> float:
	return float(map.terrain_height(p.x, p.y))


## Standing at a spot and turned to what they look at (-Z is forward).
func _facing(spot: Array) -> Transform3D:
	var at := Vector2(spot[0], spot[1])
	var to := Vector2(spot[2], spot[3]) - at
	return Transform3D(Basis(Vector3.UP, atan2(-to.x, -to.y)), Vector3(at.x, _ground(at), at.y))


func _person(st: SurfaceTool, spot: Array, shirt: Color, trousers: Color, tall := 1.0) -> void:
	var xf := _facing(spot)
	Props.add_person(st, Transform3D(xf.basis.scaled(Vector3.ONE * tall), xf.origin), shirt, trousers)
	count += 1
