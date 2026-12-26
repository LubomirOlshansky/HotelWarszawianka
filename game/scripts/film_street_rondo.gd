extends RefCounted
## Film-only light and architecture at the two Wola roundabouts and on Jana Pawła II.
## All distances are metres. Only the existing actor material's window and sign channels emit.

const Models := preload("res://scripts/models.gd")
const StreetParts := preload("res://scripts/street_parts.gd")
const Props := preload("res://scripts/props.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
## The folded metro canopy's outline, as landmarks/centre.gd draws it: the lit film version has to sit on it.
const M2_FOLD := [Vector4(-1.0, 0.95, 0.95, -1.1), Vector4(-0.52, 5.3, 3.3, 1.3), Vector4(0.0, 3.7, 2.35, 0.5),
		Vector4(0.52, 5.3, 3.3, 1.3), Vector4(1.0, 0.95, 0.95, -1.1)]
const M2_FOLD_SLIM := [Vector4(-1.0, 0.95, 0.95, -0.9), Vector4(0.15, 4.5, 2.7, 1.0), Vector4(1.0, 0.95, 0.95, -0.9)]
const M2_SLIM := 3.2
const M2_PANES := 3

const WHITE := Color("#fffdf5")
const ICE := Color("#dfe9f2")
const MINT := Color("#6bd5bb")
const JADE := Color("#126646")
const WARM := Color("#ffd9a0")
const INK := Color("#172430")
const METAL := Color("#8395a0")
const SILVER := Color("#cad4d5")
const WINDOW := Models.LIT_WINDOW
const SIGN := Models.LIT_SIGN


## FilmStreet supplies the frame with +Z pointing towards the road.
static func front(st: SurfaceTool, xf: Transform3D, row: Dictionary) -> bool:
	var a := Vector2(row["from"][0], row["from"][1])
	var b := Vector2(row["to"][0], row["to"][1])
	match str(row["k"]):
		"lobby":
			_lobby(st, xf, a.distance_to(b), row)
		"rondo_bow":
			_bow(st, xf, a.distance_to(b), float(row["rise"]))
		"stone_arcade":
			_arcade(st, xf, a.distance_to(b), row)
		_:
			return false
	return true


## Sample the street at the flight's top, exactly where the station builder takes its datum.
static func thing(st: SurfaceTool, xf: Transform3D, kind: String, _long: float, _paint: Color, row: Dictionary) -> bool:
	if kind != "metro":
		return false
	var spec := MapBuilder.sunk_spec(str(row["well"]))
	if spec.is_empty():
		return false
	_metro(st, xf.origin.y, spec, int(row["side"]))
	return true


## The flight axis and the polygon seldom share a centre. Use the real side walls for the
## lights down the stairs and the projected bounds for the roof, as in _sunk_glass_canopy.
static func _metro(st: SurfaceTool, y: float, spec: Dictionary, post_side: int) -> void:
	var a: Vector2 = spec["a"]
	var b: Vector2 = spec["b"]
	var d := a.direction_to(b)
	var side := Vector2(-d.y, d.x)
	var ring := PackedVector2Array(spec["ring"])
	var bounds := Rect2(Vector2.ZERO, Vector2.ZERO)
	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		bounds = bounds.expand(Vector2((p - a).dot(side), (p - a).dot(d)))
		if absf((q - p).dot(d)) < 2.0:
			continue
		if (q - p).dot(d) < 0.0:
			var swap := p
			p = q
			q = swap
		var along := p.direction_to(q)
		var inward := Vector2(-along.y, along.x)
		if (p - a).dot(inward) > 0.0:
			inward = -inward
		_well_side(st, p, q, inward, a, d, y, a.distance_to(b), float(spec["drop"]), spec["style"] == "glass")
	var basis := Basis(Vector3(side.x, 0, side.y), Vector3.UP, Vector3(-d.x, 0, -d.y))
	var mouth := a + d * bounds.position.y + side * bounds.get_center().x
	var xf := Transform3D(basis, Vector3(mouth.x, y, mouth.y))
	var half := bounds.size.x * 0.5
	if spec["style"] == "canopy_glass":
		_folds(st, xf, half, bounds.size.y)
	_totem(st, xf.translated_local(Vector3(post_side * (half + 0.9), 0, 0.55)))


## A rail of light follows the treads. Recessed-looking short panels beneath it leave the
## centre and the entire landing open, including the narrow single-file flights.
static func _well_side(st: SurfaceTool, p: Vector2, q: Vector2, inward: Vector2, a: Vector2,
		d: Vector2, y: float, run: float, drop: float, open: bool) -> void:
	var edge := (q - p) / (q - p).dot(d)
	var start := p + edge * (a - p).dot(d) + inward * 0.05
	var top := Vector3(start.x, y, start.y)
	var flight := Vector3(edge.x * run, -drop, edge.y * run)
	var n := Vector3(inward.x, 0, inward.y)
	var rail := top + Vector3.UP * 1.15
	Props.beam(st, rail + flight * 0.28, rail + flight, 0.05, 0.105, ICE, Vector3.UP, SIGN)
	var count := roundi(run / 1.25)
	for i in count:
		var t := (i + 0.5) / count
		var centre := top + flight * t + Vector3.UP * 0.61
		var arm := flight * (0.45 / count)
		Props.beam(st, centre - arm, centre + arm, 0.05, 0.41, MINT if i % 3 == 1 else ICE,
				Vector3.UP, SIGN if i % 3 == 1 else WINDOW)
	# The uncovered stair has glass 12 cm out from its ring instead of a high parapet.
	var outer := top - n * (0.22 if open else 0.4) + Vector3.UP * 0.54
	var level := Vector3(flight.x, 0, flight.z)
	Props.beam(st, outer + level * 0.33, outer + level, 0.05, 0.08, ICE, Vector3.UP, SIGN)


## Strike the M in front of the 12 cm steel ribs and trace the ridges for the drone.
## Separate tubes run beneath the glass on either side of the valley for the low camera.
static func _folds(st: SurfaceTool, xf: Transform3D, half: float, depth: float) -> void:
	var fold: Array = M2_FOLD_SLIM if half * 2.0 < M2_SLIM else M2_FOLD
	var front_edge: Array[Vector3] = []
	var rear_edge: Array[Vector3] = []
	for f: Vector4 in fold:
		front_edge.append(xf * Vector3(f.x * half, f.y, f.w))
		rear_edge.append(xf * Vector3(f.x * half, f.z, -depth))
	var lip := xf.basis.z * 0.15
	for i in fold.size() - 1:
		var p := front_edge[i]
		var q := front_edge[i + 1]
		var r := rear_edge[i]
		var s := rear_edge[i + 1]
		Props.beam(st, p + lip, q + lip, 0.08, 0.08, ICE, Vector3.UP, SIGN)
		Props.beam(st, r - lip, s - lip, 0.06, 0.06, MINT, Vector3.UP, SIGN)
		# The four corners of a fold need not be coplanar. Follow the individual panes
		# so the underside strip stays visible and the flank lights sit on the glass.
		for k in M2_PANES:
			var t0 := float(k) / M2_PANES
			var t1 := float(k + 1) / M2_PANES
			var a := p.lerp(r, t0)
			var b := q.lerp(s, t0)
			var c := q.lerp(s, t1)
			var d := p.lerp(r, t1)
			var normal := (c - a).cross(d - b).normalized()
			if normal.y < 0.0:
				normal = -normal
			var near := a.lerp(b, 0.5) - normal * 0.095
			var far := d.lerp(c, 0.5) - normal * 0.095
			Props.beam(st, near.lerp(far, 0.04), near.lerp(far, 0.96), 0.11, 0.09, ICE, normal, SIGN)
			if i == 0 or i == fold.size() - 2:
				var flank := 0.18 if i == 0 else 0.82
				var start := a.lerp(b, flank) + normal * 0.08
				var end := d.lerp(c, flank) + normal * 0.08
				Props.beam(st, start.lerp(end, 0.04), start.lerp(end, 0.96), 0.09, 0.06, ICE, normal, SIGN)
		if i > 0:
			var offset := Vector3.UP * (0.22 if p.y < q.y else 0.14)
			Props.beam(st, p + offset, r + offset, 0.07, 0.07, ICE, Vector3.UP, SIGN)


## A two-sided square wayfinder on the pavement. The four strokes leave a clear white M
## against the darker emerald acrylic even where the existing station disc is in view.
static func _totem(st: SurfaceTool, xf: Transform3D) -> void:
	StreetParts.box(st, xf, Vector3(0, 1.36, 0), Vector3(0.34, 3.1, 0.24), INK)
	StreetParts.box(st, xf, Vector3(0, 0.27, 0), Vector3(0.48, 0.6, 0.4), METAL)
	StreetParts.box(st, xf, Vector3(0, 3.38, 0), Vector3(1.34, 1.34, 0.3), SILVER)
	for sign_side: float in [-1.0, 1.0]:
		var face := xf * Transform3D(Basis(Vector3.UP, PI if sign_side < 0 else 0.0), Vector3(0, 3.38, 0))
		StreetParts.box(st, face, Vector3(0, 0, 0.18), Vector3(1.22, 1.22, 0.08), JADE, SIGN)
		StreetParts.box(st, face, Vector3(0, -1.67, 0.16), Vector3(0.08, 1.58, 0.06), MINT, SIGN)
		for side: float in [-1.0, 1.0]:
			StreetParts.box(st, face, Vector3(side * 0.37, 0, 0.26), Vector3(0.15, 0.85, 0.06), WHITE, SIGN)
			Props.beam(st, face * Vector3(side * 0.36, 0.38, 0.29), face * Vector3(0, -0.1, 0.29),
					0.15, 0.06, WHITE, face.basis.z, SIGN)


const OAK := Color("#b37b4f")
const BRASS := Color("#cb9b56")
const STONE := Color("#d8cdb5")
const GLASS := Color("#25425a")
const SKY := Color("#537285")
const SMOKE := Color("#1a303d")
const REFLECTION := Color("#658792")
const AMBER := Color("#946440")
const STEEL := Color("#526271")
const REAR := 0.34


## The solid city is just behind REAR. Compress the floor plan in Z where the wall is flush.
## The setback under a projecting wing allows a full-depth room and a stair to a gallery.
## 'door' is a bay index counted from the street's left. 'lean' gives the white frame its rake.
static func _lobby(st: SurfaceTool, xf: Transform3D, w: float, row: Dictionary) -> void:
	var h := float(row["h"])
	var glass := REAR + float(row.get("depth", 1.1))
	var n := maxi(1, roundi(w / 7.6))
	var bay := w / n
	var door := int(row.get("door", -1))
	var lean := float(row.get("lean", 0.0))
	var stone := Color(str(row["stone"]))
	var cool := bool(row.get("cool", false))
	var lamp := ICE if cool else WARM
	var cap := h - 0.5
	var out := glass + float(row.get("over", 1.15))
	StreetParts.box(st, xf, Vector3(w * 0.5, cap + 0.25, (out - 0.6) * 0.5), Vector3(w, 0.5, out + 0.6), stone)
	StreetParts.box(st, xf, Vector3(w * 0.5, cap - 0.05, out * 0.5), Vector3(w - 0.12, 0.1, out - 0.32), STONE, WINDOW)
	StreetParts.box(st, xf, Vector3(w * 0.5, cap + 0.09, out + 0.04), Vector3(w - 0.18, 0.075, 0.09), lamp, SIGN)
	StreetParts.box(st, xf, Vector3(w * 0.5, -0.18, glass * 0.5), Vector3(w, 0.54, glass + 0.36), STEEL)
	for x: float in [0.11, w - 0.11]:
		StreetParts.box(st, xf, Vector3(x, cap * 0.5, glass * 0.5 - 0.2), Vector3(0.22, cap, glass + 0.4), SMOKE)
	for i in n:
		var here := xf.translated_local(Vector3((i + 0.5) * bay, 0, 0))
		var quiet := (i + int(row.get("phase", 0))) % 3 == 1 and i != door and glass < 2.7
		_room(st, here, bay, cap, glass, i, door, quiet, lamp)
		# Two rows of recessed spots behind the glass. The small bright centres read through the warm ceiling.
		for z: float in [glass * 0.6, glass + (out - glass) * 0.55]:
			for j in 3:
				var x := (j - 1) * bay * 0.31
				StreetParts.box(st, here, Vector3(x, cap - 0.14, z), Vector3(0.4, 0.08, 0.38), INK)
				StreetParts.box(st, here, Vector3(x, cap - 0.21, z), Vector3(0.24, 0.06, 0.22), WHITE, SIGN)
		# A thin grid, with pieces of the opposite skyline reflected in the clerestory.
		for j in 4:
			var x := (j * 0.25 - 0.375) * bay
			if (i + j) % 3 == 0:
				var low := Vector3(x - 0.56, cap * 0.57, glass - 0.08)
				var high := Vector3(x + 0.18, cap - 0.42, glass - 0.08)
				var stripe := Vector3.RIGHT * 0.3
				StreetParts.quad(st, here, low, low + stripe, high + stripe, high, REFLECTION)
			if j > 0:
				StreetParts.box(st, here, Vector3(x - bay * 0.125, cap * 0.5, glass), Vector3(0.085, cap, 0.17), INK)
		for y: float in [0.19, 3.19, cap * 0.74]:
			StreetParts.box(st, here, Vector3(0, y, glass + 0.07), Vector3(bay, 0.09, 0.105), STEEL)
		if door == i:
			_entry(st, here, glass, bay, lamp, bool(row.get("ties", false)))
	for i in n + 1:
		var x := clampf(i * bay, 0.32, w - 0.32)
		var dx := lean * (1.0 if i % 2 == 0 else -1.0)
		if i == n:
			dx = -absf(lean)
		var bottom := Vector3(x, -0.2, glass + 0.49)
		var top := Vector3(x + dx, cap, bottom.z)
		Props.beam(st, xf * bottom, xf * top, 0.61, 0.54, stone, xf.basis.z)
		# Light catches the foot and the head of the column. Keep the middle in shadow.
		var light := Vector3(0, 0, 0.31)
		Props.beam(st, xf * (bottom.lerp(top, 0.06) + light), xf * (bottom.lerp(top, 0.31) + light),
				0.11, 0.055, lamp, xf.basis.z, WINDOW)
		if lean != 0.0:
			Props.beam(st, xf * (bottom.lerp(top, 0.7) + light), xf * (top + light),
					0.45, 0.055, METAL, xf.basis.z, SIGN)
		StreetParts.box(st, xf, bottom + Vector3.UP * 0.43, Vector3(0.78, 0.78, 0.71), STEEL)


## A room behind four panes. The backlight is broken up by timber fins, doors and unlit
## stone below desk level. Quieter bays reflect the sky and carry no luminous wall.
static func _room(st: SurfaceTool, xf: Transform3D, w: float, h: float, glass: float, i: int,
		door: int, quiet: bool, lamp: Color) -> void:
	var timber := lamp == WARM
	var core := OAK if timber else STONE
	var tint := AMBER if timber else SKY
	var depth := glass - REAR
	StreetParts.box(st, xf, Vector3(0, h * 0.5, REAR - 0.14), Vector3(w, h, 0.28), GLASS if i % 2 else SMOKE)
	if quiet:
		StreetParts.pane(st, xf, Vector3(0, h * 0.66, REAR + 0.06), w * 0.8, h * 0.42, GLASS)
		return
	StreetParts.pane(st, xf, Vector3(0, h * 0.67, REAR + 0.05), w * 0.83, h * 0.48, tint, SIGN)
	for j in 7:
		var x := (j - 3) * w * 0.113
		StreetParts.box(st, xf, Vector3(x, h * 0.55, REAR + 0.13), Vector3(0.21, h * 0.81, 0.12), core)
	StreetParts.box(st, xf, Vector3(0, h - 0.44, REAR + 0.31), Vector3(w * 0.88, 0.13, 0.13), lamp, SIGN)
	if i != door and ((i + 1) % 3 != 0 or depth >= 2.4):
		# Paired brushed lift doors, with a header lamp and separate call stations.
		for side: float in [-1.0, 1.0]:
			var x := side * w * 0.19
			StreetParts.box(st, xf, Vector3(x, 1.44, REAR + 0.26), Vector3(1.97, 2.88, 0.15), INK)
			for leaf: float in [-0.44, 0.44]:
				StreetParts.pane(st, xf, Vector3(x + leaf, 1.34, REAR + 0.38), 0.82, 2.58, METAL if leaf > 0 else STEEL)
			StreetParts.pane(st, xf, Vector3(x, 2.77, REAR + 0.38), 0.52, 0.08, lamp, SIGN)
			StreetParts.box(st, xf, Vector3(x + side * 1.15, 1.2, REAR + 0.25), Vector3(0.1, 0.24, 0.12), BRASS, SIGN)
		if depth >= 2.4:
			_stair(st, xf, w, glass)
	else:
		var z := REAR + depth * 0.56
		var x := -w * 0.21
		StreetParts.box(st, xf, Vector3(x, 0.55, z), Vector3(w * 0.45, 1.05, 0.41), core)
		StreetParts.box(st, xf, Vector3(x, 1.13, z), Vector3(w * 0.48, 0.11, 0.53), INK)
		StreetParts.box(st, xf, Vector3(x, 0.93, z + 0.24), Vector3(w * 0.42, 0.07, 0.06), lamp, SIGN)
		StreetParts.box(st, xf, Vector3(x, 1.37, z), Vector3(0.65, 0.39, 0.09), INK)
		# A low bank of light over the reception desk picks it out through the drum.
		StreetParts.pane(st, xf, Vector3(x, 2.11, REAR + 0.24), w * 0.43, 1.03, tint, SIGN)
		StreetParts.box(st, xf, Vector3(x, 2.74, REAR + 0.31), Vector3(w * 0.45, 0.095, 0.12), lamp, WINDOW)
		# A staggered trio of pendant lamps over the counter.
		for j in 3:
			var drop := h * 0.44 + 0.37 * j
			var pos := Vector3(x + j * 0.71, h - drop, z + 0.12)
			StreetParts.box(st, xf, pos + Vector3.UP * drop * 0.5, Vector3(0.05, drop, 0.05), INK)
			StreetParts.box(st, xf, pos, Vector3(0.31, 0.74, 0.31), lamp, SIGN)
			StreetParts.box(st, xf, pos + Vector3.UP * 0.39, Vector3(0.36, 0.15, 0.36), BRASS)


## A real run up the side of the core to a narrow mezzanine, visible behind the tall glass.
static func _stair(st: SurfaceTool, xf: Transform3D, w: float, glass: float) -> void:
	var z := glass - 0.96
	var step := (w - 1.86) / 19.0
	for i in 19:
		var x := -w * 0.5 + 0.32 + (i + 0.5) * step
		var y := 0.18 * (i + 1)
		StreetParts.box(st, xf, Vector3(x, y, z), Vector3(step, 0.18, 1.32), STONE)
		if i % 3 == 0:
			StreetParts.box(st, xf, Vector3(x, y + 0.51, z + 0.62), Vector3(0.06, 1.02, 0.06), METAL)
	var foot := Vector3(-w * 0.5 + 0.32, 1.12, z + 0.62)
	var head := foot + Vector3(step * 19, 3.42, 0)
	Props.beam(st, xf * foot, xf * head, 0.085, 0.09, WARM, xf.basis.z, WINDOW)
	StreetParts.box(st, xf, Vector3(w * 0.5 - 0.77, 3.38, z), Vector3(1.54, 0.26, 1.45), STEEL)
	StreetParts.box(st, xf, head + Vector3.RIGHT * 0.72, Vector3(1.44, 0.09, 0.09), METAL)
	StreetParts.box(st, xf, head + Vector3(1.38, -0.5, 0), Vector3(0.08, 1.05, 0.08), SILVER)


## A faceted drum with open centre leaves beneath a closed stainless cap. The ring and
## the blade of the entrance canopy are visible to both cameras.
static func _entry(st: SurfaceTool, xf: Transform3D, glass: float, w: float, lamp: Color, ties: bool) -> void:
	var drum := xf.translated_local(Vector3(0, 0, glass + 0.55))
	var pivot := Vector3.UP * 3.04
	for i in 12:
		var face := drum.rotated_local(Vector3.UP, i * TAU / 12.0)
		var a := Vector3(-0.36, 0, 1.344)
		var b := Vector3(0.36, 0, 1.344)
		StreetParts.tri(st, face, pivot, pivot + a, pivot + b, SILVER)
		StreetParts.box(st, face, Vector3(0, 2.87, 1.29), Vector3(0.71, 0.34, 0.11), METAL)
		StreetParts.box(st, face, Vector3(0, 2.68, 1.31), Vector3(0.7, 0.065, 0.1), lamp, SIGN)
		if i in [1, 2, 3, 9, 10, 11]:
			StreetParts.pane(st, face, Vector3(0, 1.36, 1.23), 0.66, 2.65, GLASS if i % 2 else SKY)
			StreetParts.box(st, face, Vector3(0.33, 1.36, 1.23), Vector3(0.075, 2.72, 0.075), SILVER)
		if i in [1, 11]:
			StreetParts.box(st, face, Vector3(0, 2.59, 1.18), Vector3(0.42, 0.08, 0.17), WHITE, SIGN)
	StreetParts.box(st, drum, Vector3(0.33, 1.36, 1.23), Vector3(0.075, 2.72, 0.075), SILVER)
	StreetParts.box(st, drum, Vector3(0, 1.4, 0), Vector3(0.14, 2.8, 0.14), SILVER)
	for i in 3:
		var leaf := drum.rotated_local(Vector3.UP, 0.49 + i * TAU / 3.0)
		StreetParts.box(st, leaf, Vector3(0, 1.37, 1.18), Vector3(0.08, 2.74, 0.08), METAL)
		StreetParts.box(st, leaf, Vector3(0, 1.08, 0.6), Vector3(0.085, 0.09, 1.2), BRASS)
	StreetParts.box(st, xf, Vector3(0, 3.56, glass + 1.34), Vector3(w * 0.86, 0.27, 3.1), STEEL)
	StreetParts.box(st, xf, Vector3(0, 3.5, glass + 2.93), Vector3(w * 0.82, 0.065, 0.09), lamp, SIGN)
	if ties:
		for j in 5:
			var x := w * 0.18 * (j - 2)
			Props.beam(st, xf * Vector3(x, 3.7, glass + 2.68), xf * Vector3(x, 5.82, glass),
					0.075, 0.075, SILVER)


## Rondo 1's rounded north nose is the 3344 slab beyond the door block. Sweep its
## projecting silver brows around a common centre so the roof stays joined in plan.
static func _bow(st: SurfaceTool, xf: Transform3D, w: float, rise: float) -> void:
	const STEPS := 14
	var radius := w * w / (8.0 * rise) + rise * 0.5
	var angle := asin(w * 0.5 / radius)
	var centre := Vector3(w * 0.5, 0, rise - radius)
	var scale := tan(angle / STEPS)
	for i in STEPS:
		var rot := Basis(Vector3.UP, angle * ((2.0 * i + 1.0) / STEPS - 1.0))
		var face := xf * Transform3D(rot, centre)
		var span := (radius + REAR) * scale * 2.0
		StreetParts.box(st, face, Vector3(0, 4.19, radius + REAR - 0.17), Vector3(span, 9.04, 0.34), SMOKE)
		var colour := AMBER if i in [3, 4, 5, 10, 11] else SKY
		StreetParts.pane(st, face, Vector3(0, 2.4, radius + 0.39), span * 0.9, 2.28, colour, SIGN if i % 3 else Models.FIXED)
		StreetParts.pane(st, face, Vector3(0, 6.25, radius + 0.39), span * 0.94, 3.27, GLASS if i % 2 else SKY)
		StreetParts.box(st, face, Vector3(0, 0.61, radius + 0.63), Vector3(span * 0.72, 1.1, 0.5), STEEL)
		StreetParts.box(st, face, Vector3(-span * 0.52, 4.22, radius + 0.97), Vector3(0.1, 8.75, 0.24), SILVER)
		if i % 4 == 2:
			StreetParts.box(st, face, Vector3(0, 4.22, radius + 1.29), Vector3(0.49, 8.75, 0.5), STONE)
		for y: float in [4.02, 8.46]:
			var outer := radius + (1.65 if y < 5.0 else 2.04)
			var inner := radius - 2.45
			var a := Vector3(-inner * scale, y, inner)
			var b := Vector3(inner * scale, y, inner)
			var c := Vector3(outer * scale, y, outer)
			var d := Vector3(-outer * scale, y, outer)
			var up := Vector3.UP * 0.36
			StreetParts.quad(st, face, a + up, b + up, c + up, d + up, STEEL)
			StreetParts.quad(st, face, d, c, c + up, d + up, SILVER)
			if i == 0:
				StreetParts.quad(st, face, a, d, d + up, a + up, METAL)
			if i == STEPS - 1:
				StreetParts.quad(st, face, c, b, b + up, c + up, METAL)
			StreetParts.box(st, face, Vector3(0, y - 0.06, outer - 0.92), Vector3(span, 0.12, 1.84), METAL)
			StreetParts.box(st, face, Vector3(0, y - 0.18, outer - 0.24), Vector3(span * 0.9, 0.08, 0.09), ICE, SIGN)


## Offices on the avenue have deep stone returns and pavement columns. Their shops are
## regular house rows on the same baseline, so the colonnade can bridge several units.
static func _arcade(st: SurfaceTool, xf: Transform3D, w: float, row: Dictionary) -> void:
	var stone := Color(str(row["stone"]))
	var h := float(row["h"])
	var bays := int(row["bays"])
	var pitch := w / bays
	var z := float(row["depth"])
	StreetParts.box(st, xf, Vector3(w * 0.5, h + 0.33, z * 0.5), Vector3(w, 0.66, z + 0.94), stone)
	StreetParts.box(st, xf, Vector3(w * 0.5, h - 0.09, z * 0.5 + 0.34), Vector3(w - 0.1, 0.18, z), STEEL)
	for i in bays + 1:
		var x := clampf(i * pitch, 0.42, w - 0.42)
		StreetParts.box(st, xf, Vector3(x, h * 0.5 - 0.15, z), Vector3(0.74, h + 0.3, 0.78), stone)
		StreetParts.box(st, xf, Vector3(x, 0.25, z), Vector3(0.83, 0.8, 0.87), STEEL)
		for course in range(1, floori(h)):
			StreetParts.box(st, xf, Vector3(x, course, z + 0.41), Vector3(0.74, 0.05, 0.05), METAL)
		if i == bays:
			break
		var mid := (i + 0.5) * pitch
		if i == int(row.get("entry", -1)):
			_entry(st, xf.translated_local(Vector3(mid, 0, 0)), 0.45, pitch, WARM, false)
		for side: float in [-0.21, 0.21]:
			StreetParts.box(st, xf, Vector3(mid + pitch * side, h - 0.23, z - 0.52),
					Vector3(0.54, 0.1, 0.28), WARM, WINDOW)
