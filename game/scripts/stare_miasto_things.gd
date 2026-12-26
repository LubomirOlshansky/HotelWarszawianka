extends "res://scripts/place.gd"
## The small things between the Old Town's houses (2026-12-26, squares F3, F4 and G4 done whole like
## Karowa; docs/areas/stare_miasto.md). Read off the 3D view from above and street photos:
##  1. Kanonia: the cracked bell on its pale slabs;
##  2. the cream garden walls of Brzozowa under red tiles, with arched openings behind grilles. They
##     are drawn round the walls the map already has (which stay the collision);
##  3. Gnojna Góra: pale kerbs round its beds, the round planter, the flower rosette;
##  4. the rows of low shrubs on the banks by the Barbican, between the walls and along Podwale
##     (tools/stare_miasto_ground.py SHRUBS tones the earth under them);
##  5. the painters who sell their pictures along the inside of the Barbican's court.
## From spring to autumn: the four big octagonal umbrellas of Szeroki Dunaj and the awnings of
## Zapiecek, with tables and guests. Everything is poured: no draw call of its own. Only the bell is solid.

const Props := preload("res://scripts/props.gd")
const Landmarks := preload("res://scripts/landmarks.gd")

const CLOTH := Color("#f3efe4")
const SHADE := Color("#d3d2cf")
const FRAME := Color("#4a4c4f")
const KERB := Color("#d9d4c8")
const PLASTER := Color("#e6d6bb")
const TILE := Color("#b5523a")
const GRILLE := Color("#37432f")
const BRONZE := Color("#6d7a68")
const SHRUB: Array[Color] = [Color("#41663a"), Color("#4b7340"), Color("#3a5c36"), Color("#557a44")]
const SHIRTS: Array[Color] = [Color("#e9e4d8"), Color("#3f6f9f"), Color("#c8553d"), Color("#2f3a4a"), Color("#e0b04a"),
		Color("#6a8f5b"), Color("#b98ba5"), Color("#d8dde2")]
const TROUSERS: Array[Color] = [Color("#2d3440"), Color("#4a5a73"), Color("#6b5d4d"), Color("#b8ab92")]
const PAINTS: Array[Color] = [Color("#d9a441"), Color("#4f86b5"), Color("#c65b43"), Color("#77a35c"), Color("#e8d9b8"),
		Color("#7a5a8c"), Color("#3f7f86"), Color("#d98c6a")]

const BELL := Vector2(-683.6, -1688.6)
const BELL_YAW := 0.35
## The street walls of Brzozowa's gardens, north to south (the map's own walls run inside them).
const GARDEN_WALLS := [[-801.6, -1890.6, -805.6, -1884.2], [-778.2, -1847.4, -764.8, -1833.2],
		[-750.9, -1817.4, -745.2, -1811.8], [-733.6, -1800.9, -725.6, -1792.0]]
## Kerbs of Gnojna Góra's beds, closed rings.
const BEDS := [[-694.0, -1763.0, -690.0, -1768.5, -684.0, -1770.5, -678.0, -1761.0, -673.0, -1752.0, -671.5, -1747.8,
		-678.0, -1746.6, -687.0, -1753.0], [-674.0, -1741.0, -671.5, -1742.6, -667.0, -1742.0, -664.4, -1737.0,
		-666.6, -1732.8, -670.8, -1735.6]]
const PLANTER := Vector2(-661.5, -1748.5)
const ROSETTE := Vector2(-687.6, -1762.5)
## Banks of low shrubs: the two long sides of each, [ax, az, bx, bz] and [cx, cz, dx, dz], and the rows.
const BANKS := [
	[[-956.6, -1825.6, -969.2, -1805.6], [-950.0, -1823.6, -961.2, -1804.2], 5],
	[[-919.6, -1814.8, -944.6, -1788.0], [-918.4, -1813.6, -943.4, -1786.8], 2],
	[[-957.6, -1773.0, -972.4, -1754.2], [-959.4, -1773.6, -973.4, -1755.2], 2],
	[[-910.8, -1839.4, -887.6, -1876.4], [-905.6, -1840.0, -882.8, -1875.6], 4],
	[[-976.6, -1664.4, -954.6, -1630.6], [-975.4, -1665.4, -951.8, -1631.4], 2],
	[[-953.4, -1628.6, -930.2, -1597.0], [-950.6, -1629.4, -928.2, -1598.2], 2],
	[[-872.0, -1548.8, -856.5, -1538.2], [-874.5, -1545.0, -858.0, -1533.8], 3],
	[[-854.5, -1536.4, -840.0, -1523.4], [-856.5, -1533.0, -841.5, -1521.0], 2],
	[[-837.0, -1521.3, -803.0, -1507.4], [-838.0, -1517.8, -801.0, -1499.0], 4],
]
## The two inner faces of the Barbican's court, west to east, and how many pictures lean on each.
const COURT := [[-949.2, -1832.4, -936.6, -1826.4], [-946.6, -1840.6, -932.6, -1833.4]]
## Szeroki Dunaj's umbrellas, and Zapiecek's awnings: [x, z] along (0.76, -0.65).
const UMBRELLAS := [[-930.2, -1732.0], [-926.8, -1728.1], [-923.4, -1724.0], [-919.9, -1720.0]]
const ZAPIECEK := [[-812.6, -1672.4], [-809.5, -1675.0], [-806.4, -1677.7]]
const ZAPIECEK_YAW := 0.71

var _st: SurfaceTool
var _guests := 0


func build() -> void:
	_st = _tool()
	_bell()
	for w: Array in GARDEN_WALLS:
		_garden_wall(Vector2(w[0], w[1]), Vector2(w[2], w[3]))
	pour(_st, true, "StareMiastoThings", Vector2(-745.0, -1760.0))
	_st = _tool()
	_terrace()
	pour(_st, true, "GnojnaGora", PLANTER)
	_st = _tool()
	_banks()
	_painters()
	pour(_st, true, "BarbicanBanks", Vector2(-938.0, -1800.0))
	_st = _tool()
	for u: Array in UMBRELLAS:
		_umbrella(_at(Vector2(u[0], u[1]), 0.4))
	pour_summer(_st, true, "SzerokiDunaj", Vector2(-925.0, -1726.0))
	_st = _tool()
	for a: Array in ZAPIECEK:
		_awning(_at(Vector2(a[0], a[1]), ZAPIECEK_YAW), 4.0, 3.6)
	_awning(_at(Vector2(-824.0, -1662.2), ZAPIECEK_YAW), 9.6, 1.9)
	pour_summer(_st, true, "Zapiecek", Vector2(-812.0, -1670.0))


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y), p.y))


func _box(xf: Transform3D, centre: Vector3, size: Vector3, col: Color) -> void:
	Props.obox(_st, xf * centre, xf.basis, size, col)


## A triangle that looks away from `from` whichever way its corners run.
func _face(a: Vector3, b: Vector3, c: Vector3, from: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot((a + b + c) / 3.0 - from) < 0.0:
		Props.tri(_st, a, c, b, -n, col)
	else:
		Props.tri(_st, a, b, c, n, col)


## A turned body: rings [height, radius] from the foot up, `n` sides.
func _turned(xf: Transform3D, rings: Array, n: int, col: Color) -> void:
	for r in rings.size() - 1:
		var lo: Array = rings[r]
		var hi: Array = rings[r + 1]
		var from := xf * Vector3(0, (float(lo[0]) + float(hi[0])) * 0.5, 0)
		for k in n:
			var a := TAU * k / n
			var b := TAU * (k + 1) / n
			var p := xf * Vector3(cos(a) * lo[1], lo[0], sin(a) * lo[1])
			var q := xf * Vector3(cos(b) * lo[1], lo[0], sin(b) * lo[1])
			var s := xf * Vector3(cos(b) * hi[1], hi[0], sin(b) * hi[1])
			var t := xf * Vector3(cos(a) * hi[1], hi[0], sin(a) * hi[1])
			if float(lo[1]) > 0.01:
				_face(p, q, s, from, col)
			if float(hi[1]) > 0.01:
				_face(p, s, t, from, col)


func _bell() -> void:
	var xf := _at(BELL, BELL_YAW)
	_box(xf, Vector3(0, 0.06, 0), Vector3(5.6, 0.24, 5.6), KERB)
	_box(xf, Vector3(0, 0.24, 0), Vector3(2.3, 0.2, 2.3), KERB.darkened(0.1))
	_turned(xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.34, 0)), [[0.0, 0.78], [0.1, 0.8], [0.34, 0.6], [0.8, 0.47],
			[1.12, 0.42], [1.24, 0.3], [1.27, 0.0]], 12, BRONZE)
	_box(xf, Vector3(0, 1.72, 0), Vector3(0.42, 0.3, 0.16), BRONZE.darkened(0.12))
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.9
	cylinder.height = 2.0
	shape.shape = cylinder
	body.add_child(shape)
	body.position = xf.origin + Vector3.UP
	part(body)
	count += 1


## A plastered wall in level steps, a tile ridge on it and arched grilles in both faces.
func _garden_wall(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 3.4))
	var long := a.distance_to(b) / n
	var yaw := atan2(b.x - a.x, b.y - a.y)
	for k in n:
		var xf := _at(a.lerp(b, (k + 0.5) / n), yaw)
		_box(xf, Vector3(0, 0.95, 0), Vector3(0.62, 3.1, long), PLASTER)
		for side: float in [-1.0, 1.0]:
			var tilt := xf.basis * Basis(Vector3.BACK, -side * 0.5)
			Props.obox(_st, xf * Vector3(side * 0.24, 2.58, 0), tilt, Vector3(0.62, 0.09, long), TILE.darkened(0.05 * (k % 2)))
			var face := side * 0.335
			for i in 6:
				var u := PI * i / 6.0
				var v := PI * (i + 1) / 6.0
				_face(xf * Vector3(face, 1.25, 0), xf * Vector3(face, 1.25 + sin(u) * 0.62, cos(u) * 0.95),
						xf * Vector3(face, 1.25 + sin(v) * 0.62, cos(v) * 0.95), xf.origin + Vector3.UP * 1.3, GRILLE)
			_box(xf, Vector3(side * 0.31, 1.0, 0), Vector3(0.05, 0.5, 1.9), GRILLE)
			for z: float in [-0.6, -0.2, 0.2, 0.6]:
				_box(xf, Vector3(side * 0.37, 1.2, z), Vector3(0.03, 0.96, 0.04), FRAME)
			_box(xf, Vector3(side * 0.36, 0.68, 0), Vector3(0.12, 0.08, 2.1), KERB)
	count += 1


func _terrace() -> void:
	for ring: Array in BEDS:
		for i in range(0, ring.size(), 2):
			_kerb(Vector2(ring[i], ring[i + 1]), Vector2(ring[(i + 2) % ring.size()], ring[(i + 3) % ring.size()]), 0.03 * (i / 2 % 3))
	var xf := _at(PLANTER)
	_turned(xf, [[-0.3, 2.35], [0.45, 2.3], [0.46, 1.95], [0.3, 1.9], [0.32, 0.0]], 12, KERB)
	_turned(xf, [[0.3, 1.85], [0.62, 1.5], [0.7, 0.0]], 10, SHRUB[1])
	# Six petals of flowers round a middle.
	var mid := _at(ROSETTE)
	for k in 7:
		var turn := TAU * k / 6.0
		var at := Vector3.ZERO if k == 6 else Vector3(cos(turn) * 1.45, 0, sin(turn) * 1.45)
		_turned(mid * Transform3D(Basis.IDENTITY, at), [[0.0, 0.62], [0.28, 0.5], [0.34, 0.0]], 7,
				[Color("#c9473d"), Color("#e6b93f"), Color("#e8e2d2")][k % 3])


func _kerb(a: Vector2, b: Vector2, lift: float) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 3.0))
	var turn := Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y))
	for k in n:
		var p := a.lerp(b, (k + 0.5) / n)
		Props.obox(_st, Vector3(p.x, map.ground_height(p.x, p.y) + 0.1 + lift, p.y), turn, Vector3(0.32, 0.36, a.distance_to(b) / n), KERB)


func _banks() -> void:
	for bank: Array in BANKS:
		var one: Array = bank[0]
		var two: Array = bank[1]
		var rows: int = bank[2]
		for r in rows:
			var t := (r + 0.5) / rows
			var a := Vector2(one[0], one[1]).lerp(Vector2(two[0], two[1]), t)
			var b := Vector2(one[2], one[3]).lerp(Vector2(two[2], two[3]), t)
			var n := roundi(a.distance_to(b) / 2.7)
			for k in n:
				var p := a.lerp(b, (k + 0.5) / n)
				var mix := (k * 7 + r * 3) % 5
				var xf := _at(p, atan2(b.x - a.x, b.y - a.y) + 0.05 * (mix - 2))
				_box(xf, Vector3(0, 0.3 + 0.05 * mix, 0), Vector3(0.8, 0.9, a.distance_to(b) / n - 0.12), SHRUB[mix % 4])


## Pictures on the brick of the court, three high, a painter on a stool here and there. The court's
## floor is the Barbican's own deck, not the ground of the moat.
func _painters() -> void:
	for f in COURT.size():
		var a := Vector2(COURT[f][0], COURT[f][1])
		var b := Vector2(COURT[f][2], COURT[f][3])
		var inward := (b - a).normalized().orthogonal() * (-1.0 if f == 0 else 1.0)
		var yaw := atan2(inward.x, inward.y)
		for k in 6:
			var p := a.lerp(b, (k + 0.5) / 6.0) + inward * 0.35
			var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, Landmarks.BARB_STREET + 0.03, p.y))
			for i in 3:
				var hue := PAINTS[(k * 3 + i * 5 + f) % PAINTS.size()]
				var size := Vector3(0.95 - 0.12 * ((k + i) % 3), 0.5, 0.05)
				_box(xf, Vector3(0.08 * ((k + i) % 2), 0.45 + 0.6 * i, 0), size, Color("#6b4a2f"))
				_box(xf, Vector3(0.08 * ((k + i) % 2), 0.45 + 0.6 * i, 0.03), size - Vector3(0.12, 0.12, 0.0), hue)
				_box(xf, Vector3(0.08 * ((k + i) % 2), 0.36 + 0.6 * i, 0.06), Vector3(size.x - 0.12, 0.16, 0.05), hue.darkened(0.35))
			if k % 3 == 1:
				_guest(xf * Transform3D(Basis.IDENTITY, Vector3(0.9, 0, 0.6)))
	count += 1


func _guest(xf: Transform3D) -> void:
	Props.add_person(_st, xf, SHIRTS[(_guests * 5 + 1) % SHIRTS.size()], TROUSERS[_guests % TROUSERS.size()])
	_guests += 1


## An octagonal umbrella 5.2 m across on one mast, four tables under it.
func _umbrella(xf: Transform3D) -> void:
	_box(xf, Vector3(0, 1.6, 0), Vector3(0.14, 3.2, 0.14), FRAME)
	var from := xf * Vector3(0, 1.0, 0)
	var top := xf * Vector3(0, 3.65, 0)
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var p := xf * Vector3(cos(a) * 2.6, 2.75, sin(a) * 2.6)
		var q := xf * Vector3(cos(b) * 2.6, 2.75, sin(b) * 2.6)
		var tone := SHADE if k % 2 == 0 else SHADE.lightened(0.12)
		_face(p, q, top, from, tone)
		var drop := Vector3(0, -0.24, 0)
		_face(p, q, q + drop, from, tone.darkened(0.08))
		_face(p, q + drop, p + drop, from, tone.darkened(0.08))
	for k in 4:
		_table(xf * Transform3D(Basis(Vector3.UP, k * PI * 0.5), Vector3(1.25, 0, 0.6).rotated(Vector3.UP, k * PI * 0.5)))
	count += 1


## A white awning on four posts, a ridge down its length (local z), tables under it.
func _awning(xf: Transform3D, long: float, wide: float) -> void:
	var rise := 0.28
	for side: float in [-1.0, 1.0]:
		var tilt := xf.basis * Basis(Vector3.BACK, -side * atan2(rise, wide * 0.5))
		Props.obox(_st, xf * Vector3(side * wide * 0.25, 2.8, 0), tilt, Vector3(wide * 0.52, 0.06, long - 0.1), CLOTH if side > 0.0 else CLOTH.darkened(0.05))
		_box(xf, Vector3(side * wide * 0.5, 2.52, 0), Vector3(0.05, 0.26, long - 0.1), CLOTH.darkened(0.08))
		for z: float in [-0.5, 0.5]:
			_box(xf, Vector3(side * (wide * 0.5 - 0.12), 1.3, z * (long - 0.4)), Vector3(0.09, 2.6, 0.09), FRAME)
	var n := maxi(1, roundi(long / 2.1))
	for k in n:
		for side: float in ([-0.24, 0.24] if wide > 3.0 else [0.0]):
			_table(xf * Transform3D(Basis.IDENTITY, Vector3(side * wide, 0, long * ((k + 0.5) / n - 0.5))))
	count += 1


func _table(xf: Transform3D) -> void:
	_box(xf, Vector3(0, 0.37, 0), Vector3(0.1, 0.74, 0.1), FRAME)
	_box(xf, Vector3(0, 0.75, 0), Vector3(0.7, 0.05, 0.7), Color("#efe9dc"))
	for s: float in [-1.0, 1.0]:
		_box(xf, Vector3(0, 0.23, s * 0.62), Vector3(0.42, 0.46, 0.4), Color("#8a5a34"))
		_box(xf, Vector3(0, 0.66, s * 0.8), Vector3(0.42, 0.42, 0.05), Color("#8a5a34"))
	if _guests % 2 == 0:
		_guest(xf * Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, -0.4, 0.64)))
	else:
		_guests += 1
