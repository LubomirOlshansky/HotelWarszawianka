extends "res://scripts/place.gd"
## Courtyards and pavement life between Centralna and Marszałkowska. The grids and street photos
## give the groups of furniture, service yards and crossing corners. The ground pass owns the cars.

const Kit := preload("res://scripts/place_kit.gd")
const Props := preload("res://scripts/props.gd")
const IRON := Color("#35383b")
const ZINC := Color("#949997")
const STONE := Color("#a8a096")
const WOOD := Color("#75543d")
const CREAM := Color("#e7d7b4")
const RED := Color("#ac3937")
const LEAF := Color("#4e6739")
const LIDS: Array[Color] = [Color("#484c4c"), Color("#566e49"), Color("#546f85"), Color("#98783e")]

## Along the shop side of the pavement and back from the mouths of the crossings.
const CAFES := [
	[Vector2(-1191.0, 709.4), 0.33, 3, CREAM],
	[Vector2(-1220.6, 714.2), -1.24, 2, RED],
	[Vector2(-1073.1, 667.5), -1.24, 2, CREAM],
	[Vector2(-938.1, 610.0), -1.24, 2, RED],
	[Vector2(-870.1, 817.2), -1.24, 2, CREAM],
	[Vector2(-1054.6, 710.6), -1.24, 2, CREAM],
]
const POSTS := [
	[Vector2(-948.3, 620.3), Vector2(-951.7, 621.5), 3],
	[Vector2(-932.4, 617.2), Vector2(-929.2, 616.1), 3],
	[Vector2(-917.5, 718.7), Vector2(-916.0, 723.0), 3],
	[Vector2(-899.8, 721.5), Vector2(-898.6, 725.0), 3],
	[Vector2(-907.0, 744.9), Vector2(-910.5, 746.2), 3],
	[Vector2(-891.8, 810.7), Vector2(-894.2, 811.6), 2],
	[Vector2(-876.4, 806.7), Vector2(-873.1, 805.6), 3],
	[Vector2(-1219.7, 737.0), Vector2(-1216.5, 735.8), 3],
	[Vector2(-1160.9, 900.4), Vector2(-1158.2, 899.4), 3],
	[Vector2(-1079.7, 671.3), Vector2(-1080.9, 668.0), 3],
]

## Short yard boundaries. The two open gate leaves run back from the entrances.
const FENCES := [
	[Vector2(-1034.5, 700.0), Vector2(-1030.8, 711.1), true],
	[Vector2(-959.2, 732.4), Vector2(-968.4, 735.6), false],
	[Vector2(-842.2, 846.7), Vector2(-835.7, 844.5), true],
	[Vector2(-835.0, 840.95), Vector2(-833.4, 837.35), false],
	[Vector2(-822.2, 864.3), Vector2(-819.2, 873.2), true],
	[Vector2(-769.9, 844.3), Vector2(-760.3, 841.0), false],
	[Vector2(-1194.2, 778.9), Vector2(-1187.4, 776.6), false],
	[Vector2(-1185.0, 774.8), Vector2(-1181.0, 776.2), false],
	[Vector2(-1198.3, 645.5), Vector2(-1188.1, 642.1), true],
]
const HEDGES := [
	[Vector2(-920.8, 631.5), Vector2(-906.5, 626.6)],
	[Vector2(-904.7, 626.0), Vector2(-902.0, 625.1)],
	[Vector2(-917.1, 650.6), Vector2(-913.5, 649.4)],
	[Vector2(-897.8, 644.4), Vector2(-894.7, 643.4)],
	[Vector2(-884.0, 623.0), Vector2(-882.3, 628.0)],
]

## Equipment and bin sheds sit away from the driving aisles.
const BIN_SHEDS := [
	[Vector2(-1025.5, 707.1), 0.33, 3], [Vector2(-842.0, 767.3), 0.33, 3],
	[Vector2(-797.7, 863.5), 0.33, 3], [Vector2(-1188.2, 753.2), -1.24, 3],
	[Vector2(-1148.0, 639.5), 0.33, 3],
]
const BIN_ROWS := [
	[Vector2(-1006.75, 710.0), -1.24, 3], [Vector2(-888.2, 730.5), -1.24, 3],
	[Vector2(-817.75, 843.25), -1.24, 3], [Vector2(-840.7, 864.5), -1.24, 2],
	[Vector2(-877.8, 885.6), 0.33, 3], [Vector2(-1197.5, 632.6), -1.24, 2],
	[Vector2(-782.8, 805.6), -1.24, 2],
]
const AIR_UNITS := [
	[Vector2(-985.9, 695.2), -1.24, 4], [Vector2(-1045.2, 748.0), -1.24, 3],
	[Vector2(-818.6, 823.6), -1.24, 3], [Vector2(-846.5, 647.7), 0.33, 3],
]
const KIOSKS := [
	[Vector2(-998.0, 737.4), 0.33], [Vector2(-1190.8, 773.3), 0.33], [Vector2(-826.5, 864.9), -1.24],
]
const PLANTERS: Array[Vector2] = [
	Vector2(-1196.3, 709.9), Vector2(-1179.7, 705.1), Vector2(-1071.1, 670.7),
	Vector2(-861.25, 655.3), Vector2(-858.8, 663.2), Vector2(-856.4, 670.5),
	Vector2(-1005.25, 797.7), Vector2(-994.5, 813.8), Vector2(-988.75, 829.0),
	Vector2(-904.9, 769.8), Vector2(-847.5, 775.5),
]
const PLAY := Vector2(-1230.3, 908.2)


## Pour all dressing together in the actors' shared material. Solids use the place collision helper.
func build() -> void:
	var st := Kit.tool()
	for row: Array in CAFES:
		var xf := _at(row[0], row[1])
		for i in int(row[2]):
			_cafe(st, _local(xf, Vector3(i * 2.95, 0, 0)), row[3])
	for row: Array in POSTS:
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var n: int = row[2]
		for i in n:
			var xf := _at(a.lerp(b, float(i) / (n - 1)))
			Props._xbox(st, xf, Vector3(0, 0.39, 0), Vector3(0.12, 0.90, 0.12), IRON)
			Props._xbox(st, xf, Vector3(0, 0.75, 0), Vector3(0.15, 0.046, 0.15), ZINC)
			Props._xbox(st, xf, Vector3(0, 0.85, 0), Vector3(0.16, 0.12, 0.16), IRON.lightened(0.07))
			_solid("Bollard", xf, Vector3(0, 0.46, 0), Vector3(0.18, 0.92, 0.18))
	for row: Array in FENCES:
		_fence(st, row[0], row[1], row[2])
	for row: Array in HEDGES:
		_hedge(st, row[0], row[1])
	for row: Array in BIN_SHEDS:
		_bin_row(st, _at(row[0], row[1]), row[2], true)
	for row: Array in BIN_ROWS:
		_bin_row(st, _at(row[0], row[1]), row[2], false)
	for row: Array in AIR_UNITS:
		var xf := _at(row[0], row[1])
		for i in int(row[2]):
			_air_unit(st, _local(xf, Vector3(i * 1.18, 0, 0)))
	for row: Array in KIOSKS:
		_kiosk(st, _at(row[0], row[1]))
	for i in PLANTERS.size():
		_planter(st, _at(PLANTERS[i], 0.33), i)
	_round_bed(st, _at(Vector2(-867.4, 665.2)))
	_playground(st, _at(PLAY, 0.33))
	pour(st, true, "AlejeYards", Vector2(-999.0, 744.0))


## Use the same ground height helper on both city paths. Each repeated piece gets its own sample.
func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, float(map.ground_height(p.x, p.y)), p.y))


func _local(xf: Transform3D, offset: Vector3) -> Transform3D:
	var p := xf * offset
	return _at(Vector2(p.x, p.z), xf.basis.get_euler().y)


func _solid(label: String, xf: Transform3D, centre: Vector3, size: Vector3) -> void:
	part(Kit.solid(label, xf * centre, xf.basis, size))


## A central steel post carries the table and faceted cloth canopy. The seats leave both sides open.
func _cafe(st: SurfaceTool, xf: Transform3D, cloth: Color) -> void:
	Props._xbox(st, xf, Vector3(0, 1.15, 0), Vector3(0.072, 2.42, 0.072), IRON)
	Props._xbox(st, xf, Vector3(0, 0.74, 0), Vector3(0.76, 0.065, 0.76), WOOD.lightened(0.17))
	Props._xbox(st, xf, Vector3(0, 0.045, 0), Vector3(0.44, 0.1, 0.44), STONE.darkened(0.24))
	for side: float in [-1.0, 1.0]:
		Props._xbox(st, xf, Vector3(side * 0.74, 0.44, 0), Vector3(0.4, 0.07, 0.43), WOOD)
		Props._xbox(st, xf, Vector3(side * 0.92, 0.66, 0), Vector3(0.04, 0.32, 0.42), WOOD.lightened(0.14))
		for x: float in [0.59, 0.89]:
			for z: float in [-0.16, 0.16]:
				Props._xbox(st, xf, Vector3(side * x, 0.18, z), Vector3(0.036, 0.45, 0.036), IRON)
	var peak := xf * Vector3(0, 2.65, 0)
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		var p := xf * Vector3(cos(a) * 1.16, 2.17, sin(a) * 1.16)
		var q := xf * Vector3(cos(b) * 1.16, 2.17, sin(b) * 1.16)
		var out := xf.basis * Vector3(cos((a + b) * 0.5), 0, sin((a + b) * 0.5))
		var normal := ((p - q).cross(peak - p)).normalized()
		var panel := cloth.lightened(0.045 * (i % 2))
		Kit.face(st, [p, q, peak, peak], normal, panel)
		Kit.face(st, [p - Vector3.UP * 0.13, q - Vector3.UP * 0.13, q, p], out, panel.darkened(0.17))
	_solid("Parasol", xf, Vector3(0, 1.1, 0), Vector3(0.12, 2.2, 0.12))


## Low masonry supports the iron panels. The short sections step with each yard's slope.
func _fence(st: SurfaceTool, a: Vector2, b: Vector2, masonry: bool) -> void:
	var span := b - a
	var length := span.length()
	var yaw := -span.angle()
	var n := ceili(length / 2.3)
	var step := length / n
	for i in n:
		var xf := _at(a.lerp(b, (i + 0.5) / n), yaw)
		if masonry:
			Props._xbox(st, xf, Vector3(0, 0.18, 0), Vector3(step - 0.055, 0.48, 0.36), STONE.darkened(0.14))
			Props._xbox(st, xf, Vector3(0, 0.46, 0), Vector3(step - 0.04, 0.085, 0.42), STONE)
		for h: float in [0.55, 1.16]:
			Props._xbox(st, xf, Vector3(0, h, 0), Vector3(step - 0.05, 0.043, 0.065), IRON)
		var bars := floori((step - 0.1) / 0.39)
		var bottom := 0.49 if masonry else -0.04
		for k in bars:
			var x := ((k + 0.5) / bars - 0.5) * (step - 0.16)
			Props._xbox(st, xf, Vector3(x, (1.25 + bottom) * 0.5, 0.025), Vector3(0.032, 1.25 - bottom, 0.032), IRON)
		_solid("YardFence", xf, Vector3(0, 0.56, 0), Vector3(step, 1.29, 0.40 if masonry else 0.14))
	for i in n + 1:
		var xf := _at(a.lerp(b, float(i) / n), yaw)
		Props._xbox(st, xf, Vector3(0, 0.63, 0.02), Vector3(0.11, 1.38, 0.13), IRON.lightened(0.11))


## The garden's clipped hedge leaves gaps for its diagonal walks.
func _hedge(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	var span := b - a
	var n := ceili(span.length() / 1.6)
	var step := span.length() / n
	for i in n:
		var xf := _at(a.lerp(b, (i + 0.5) / n), -span.angle())
		Props._xbox(st, xf, Vector3(0, 0.34, 0), Vector3(step - 0.035, 0.76, 0.72), LEAF.darkened(0.22))
		for k in 3:
			var p := xf * Vector3((k - 1) * step * 0.31, 0.64, 0.025 * (i % 3))
			Kit.bush(st, p, 0.38, 0.34 + 0.04 * (i % 3), LEAF.lightened(0.035 * k))
		_solid("GardenHedge", xf, Vector3(0, 0.44, 0), Vector3(step, 1.04, 0.75))


## Lid colours distinguish the wheelie bins. Shelters enclose three sides so the bins roll out.
func _bin_row(st: SurfaceTool, xf: Transform3D, n: int, sheltered: bool) -> void:
	var width := n * 0.73
	for i in n:
		var frame := _local(xf, Vector3((i + 0.5) * 0.73 - width * 0.5, 0, 0))
		_bin(st, frame, LIDS[i % LIDS.size()])
	if not sheltered:
		return
	var size := width + 0.37
	Props._xbox(st, xf, Vector3(0, 0.94, 0.55), Vector3(size - 0.19, 2.0, 0.12), WOOD)
	_solid("BinShedBack", xf, Vector3(0, 0.94, 0.55), Vector3(size - 0.19, 2.0, 0.12))
	for side: float in [-1.0, 1.0]:
		var x := side * size * 0.5
		Props._xbox(st, xf, Vector3(x, 0.93, 0.04), Vector3(0.12, 2.0, 1.12), WOOD.darkened(0.14))
		_solid("BinShedSide", xf, Vector3(x, 0.93, 0.04), Vector3(0.12, 2.0, 1.12))
		for z: float in [-0.38, 0.37]:
			Props._xbox(st, xf, Vector3(x + side * 0.07, 0.98, z), Vector3(0.07, 2.07, 0.10), IRON)
	var roof := Transform3D(xf.basis * Basis(Vector3.RIGHT, -0.11), xf * Vector3(0, 2.06, 0.02))
	Props._xbox(st, roof, Vector3.ZERO, Vector3(size + 0.4, 0.13, 1.45), ZINC.darkened(0.20))


func _bin(st: SurfaceTool, xf: Transform3D, lid: Color) -> void:
	Props._xbox(st, xf, Vector3(0, 0.46, 0), Vector3(0.53, 0.79, 0.55), IRON.lightened(0.05))
	Props._xbox(st, xf, Vector3(0, 0.90, 0), Vector3(0.62, 0.11, 0.61), lid)
	Props._xbox(st, xf, Vector3(0, 0.97, 0.19), Vector3(0.22, 0.045, 0.048), lid.darkened(0.23))
	for x: float in [-0.21, 0.21]:
		Props._xbox(st, xf, Vector3(x, 0.075, 0.232), Vector3(0.095, 0.16, 0.15), IRON.darkened(0.25))
	_solid("WasteBin", xf, Vector3(0, 0.47, 0), Vector3(0.60, 0.97, 0.60))


## The condensers sit on concrete feet with a dark fan grille toward the yard.
func _air_unit(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0, 0.53, 0), Vector3(0.98, 0.83, 0.59), ZINC.lightened(0.23))
	for x: float in [-0.31, 0.31]:
		Props._xbox(st, xf, Vector3(x, 0.044, 0), Vector3(0.12, 0.16, 0.63), STONE)
	Props._xbox(st, xf, Vector3(0.06, 0.54, -0.307), Vector3(0.65, 0.57, 0.05), IRON)
	for i in 5:
		Props._xbox(st, xf, Vector3(0.06, 0.32 + i * 0.11, -0.342), Vector3(0.65, 0.02, 0.035), ZINC)
	_solid("Condenser", xf, Vector3(0, 0.46, 0), Vector3(0.98, 1.0, 0.65))


## Steel doors, louvres and a folded rain cap identify the small transformer kiosks.
func _kiosk(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0, 0.13, 0), Vector3(1.68, 0.38, 1.23), STONE)
	Props._xbox(st, xf, Vector3(0, 1.03, 0), Vector3(1.50, 1.55, 1.02), Color("#69776c"))
	Props._xbox(st, xf, Vector3(0, 1.87, 0), Vector3(1.62, 0.115, 1.16), ZINC)
	for side: float in [-1.0, 1.0]:
		Props._xbox(st, xf, Vector3(side * 0.348, 0.97, -0.523), Vector3(0.66, 1.31, 0.075), Color("#56675e"))
		Props._xbox(st, xf, Vector3(side * 0.082, 1.01, -0.584), Vector3(0.06, 0.15, 0.05), IRON)
		for i in 4:
			Props._xbox(st, xf, Vector3(side * 0.348, 1.28 + 0.064 * i, -0.574), Vector3(0.40, 0.025, 0.038), IRON)
	_solid("ServiceKiosk", xf, Vector3(0, 0.90, 0), Vector3(1.68, 1.98, 1.23))


## Changes in foliage height make the low planters distinct from the coping around the round bed.
func _planter(st: SurfaceTool, xf: Transform3D, seed: int) -> void:
	Props._xbox(st, xf, Vector3(0, 0.29, 0), Vector3(1.22, 0.68, 0.64), STONE.darkened(0.12))
	Props._xbox(st, xf, Vector3(0, 0.66, 0), Vector3(1.30, 0.08, 0.71), STONE)
	Props._xbox(st, xf, Vector3(0, 0.71, 0), Vector3(1.12, 0.045, 0.54), WOOD.darkened(0.43))
	for k in 3:
		var p := xf * Vector3((k - 1) * 0.32, 0.725, 0.025 * (k - 1))
		Kit.bush(st, p, 0.26, 0.29 + 0.035 * ((seed + k) % 4), LEAF.lightened(0.07 * ((seed + k) % 3)))
	_solid("Planter", xf, Vector3(0, 0.43, 0), Vector3(1.28, 1.00, 0.69))


func _round_bed(st: SurfaceTool, at: Transform3D) -> void:
	for i in 14:
		var a := (float(i) + 0.5) * TAU / 14
		var p := at.origin + Vector3(cos(a) * 2.15, 0, sin(a) * 2.15)
		var xf := _at(Vector2(p.x, p.z), -a - PI * 0.5)
		Props._xbox(st, xf, Vector3(0, 0.12, 0), Vector3(0.875, 0.32, 0.25), STONE)
		var leaf := xf * Vector3(0, 0.09, 0.45)
		Kit.bush(st, leaf, 0.39, 0.44 + 0.07 * (i % 3), LEAF.lightened(0.04 * (i % 3)))


## A timber play tower, slide and double swing on the mapped play surface near Wspólna.
func _playground(st: SurfaceTool, xf: Transform3D) -> void:
	var blue := Color("#447c8e")
	var gold := Color("#cf9b48")
	for x: float in [-0.60, 0.60]:
		for z: float in [-0.63, 0.63]:
			Props._xbox(st, xf, Vector3(x, 1.23, z), Vector3(0.11, 2.62, 0.11), WOOD)
	Props._xbox(st, xf, Vector3(0, 1.1, 0), Vector3(1.3, 0.14, 1.36), WOOD.lightened(0.12))
	for side: float in [-1.0, 1.0]:
		var roof := Transform3D(xf.basis * Basis(Vector3.BACK, side * -0.37), xf * Vector3(side * 0.38, 2.71, 0))
		Props._xbox(st, roof, Vector3.ZERO, Vector3(0.79, 0.088, 1.65), gold)
		Props._xbox(st, xf, Vector3(side * 0.58, 1.46, 0), Vector3(0.09, 0.51, 1.06), blue)
		Props._xbeam(st, xf, Vector3(side * 0.27, 0, 1.48), Vector3(side * 0.27, 1.12, 0.67), 0.067, 0.075, WOOD)
	for i in 4:
		var p := float(i + 1) / 5.0
		Props._xbox(st, xf, Vector3(0, p * 1.12, lerpf(1.48, 0.67, p)), Vector3(0.53, 0.047, 0.09), WOOD)
	Props._xbeam(st, xf, Vector3(0, 1.16, -0.68), Vector3(0, 0.18, -2.55), 0.58, 0.06, blue)
	_solid("PlayTower", xf, Vector3(0, 0.72, 0), Vector3(1.29, 1.58, 1.36))

	var swing := _local(xf, Vector3(-4.45, 0, 0))
	Props._xbox(st, swing, Vector3(0, 2.27, 0), Vector3(3.06, 0.105, 0.11), gold)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.96, 0.96]:
			Props._xbeam(st, swing, Vector3(side * 1.47, -0.05, z),
				Vector3(side * 1.40, 2.27, signf(z) * 0.065), 0.095, 0.095, WOOD)
		for x: float in [side * 0.76 - 0.19, side * 0.76 + 0.19]:
			Props._xbox(st, swing, Vector3(x, 1.41, 0), Vector3(0.027, 1.58, 0.027), IRON)
		Props._xbox(st, swing, Vector3(side * 0.76, 0.60, 0), Vector3(0.48, 0.072, 0.27), blue)
		_solid("SwingFrame", swing, Vector3(side * 1.43, 1.09, 0), Vector3(0.17, 2.31, 1.93))
