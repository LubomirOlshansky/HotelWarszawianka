extends "res://scripts/place.gd"
## The kitchen garden of the Visitation nuns behind the Wizytki convent, Karowa (job 3 of the
## Karowa still-shot pilot, docs/changes/2026-12-22-karowa-garden.md): until now a flat park lawn.
## Real (3D Tiles top and orbit views, no street photo reaches it): a walled plot with a grid of
## vegetable beds between gravel paths, fruit trees along the walls, two small white polytunnels, a
## tool shed, a compost heap and a work yard with stacked timber by the convent outbuildings.
## Private and calm: no people, no jokes.
##
## Beds, trees and sheds are laid on the garden's own frame (axis `AXIS`, along the long wall) and
## only where the ground is free: a bed is dropped when it would touch the pyramid-roofed house. Everything is poured (`pour`): zero draw calls, no new material.

const Props := preload("res://scripts/props.gd")

## Garden frame: world = CENTRE + u * AXIS + v * NORMAL (x east, z south). AXIS follows the long
## brick wall and the grid of the garden's own paths (mapped in OSM), NW to SE.
const CENTRE := Vector2(-372.0, -884.0)
const AXIS := Vector2(0.557, 0.830)
const NORMAL := Vector2(-0.830, 0.557)
## Half extent of the bed field along the axis (u) and across it (v), metres.
const HALF_U := 20.0
const HALF_V := 14.0
const BED_LEN := 5.6
const BED_W := 1.1
const PATH_GAP := 0.7
## Wider cross paths: one across the middle, one along it.
const CROSS_U := 1.5
const CROSS_V := 1.5

const SOIL := Color("#4b3a2b")
const SOIL_DRY := Color("#5a4632")
const CROP := [Color("#5f8f3a"), Color("#7aa044"), Color("#4d7a35"), Color("#8a9a3c")]
const GRAVEL := Color("#b5a98f")
const BARK := Color("#4a3626")
const LEAF := [Color("#5d8a3a"), Color("#6a9440"), Color("#4f7c35")]
const FRUIT := Color("#b8443a")
const TUNNEL := Color("#dfe4e0")
const TUNNEL_RIB := Color("#9aa09c")
const SHED_WOOD := Color("#7a5a3c")
const SHED_ROOF := Color("#4c4f52")
const TIMBER := Color("#a07848")
const COMPOST := Color("#3d2f22")


func build() -> void:
	var foot: Array = []  # no path lists here: the prebuilt city keeps none, and the footways inside the walls are gone (road_objects point_fixes karowa_garden)
	var blds := _keep_out()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2212
	_beds(st, rng, foot, blds)
	_fruit_trees(st, rng, foot, blds)
	_tunnels(st, foot, blds)
	_shed_and_compost(st, foot, blds)
	_work_yard(st)
	pour(st, true, "KarowaGarden")


## World position of garden frame (u, v).
func _at(u: float, v: float) -> Vector2:
	return CENTRE + AXIS * u + NORMAL * v


## A transform on the ground at garden frame (u, v), x along the axis, z along the normal.
func _xf(u: float, v: float, extra_yaw := 0.0) -> Transform3D:
	var p := _at(u, v)
	var y: float = map.ground_height(p.x, p.y)
	var basis := Basis(Vector3(AXIS.x, 0.0, AXIS.y), Vector3.UP, Vector3(NORMAL.x, 0.0, NORMAL.y))
	return Transform3D(basis * Basis(Vector3.UP, extra_yaw), Vector3(p.x, y, p.y))


## Foot paths and service lanes whose points come within the garden's reach, as point lists.
## The yard house that borders the garden (karowa_yard.gd's pyramid-roofed house), as a rectangle:
## the garden keeps clear of it. A constant, not the map's building list, so the prebuilt city
## (which keeps no building list) builds the same garden.
func _keep_out() -> Array:
	var c := Vector2(-402.6, -888.5)
	var ang := deg_to_rad(50.1)
	var a := Vector2(cos(ang), sin(ang))
	var b := Vector2(-a.y, a.x)
	return [PackedVector2Array([c - a * 8.2 - b * 8.2, c + a * 8.2 - b * 8.2, c + a * 8.2 + b * 8.2, c - a * 8.2 + b * 8.2])]


## Is the ground at `p` free of every path (with a `margin`) and building?
func _free(p: Vector2, margin: float, foot: Array, blds: Array) -> bool:
	for poly: PackedVector2Array in blds:
		if Geometry2D.is_point_in_polygon(p, poly):
			return false
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < margin:
				return false
	for f: Dictionary in foot:
		var line: PackedVector2Array = f["line"]
		for i in line.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1]).distance_to(p) < margin + float(f["half"]):
				return false
	return true


## Is the whole bed free: centre and four corners.
func _bed_free(u: float, v: float, foot: Array, blds: Array) -> bool:
	for du in [-BED_LEN * 0.5, 0.0, BED_LEN * 0.5]:
		for dv in [-BED_W * 0.5, BED_W * 0.5]:
			if not _free(_at(u + du, v + dv), 0.5, foot, blds):
				return false
	return true


## The grid: four blocks (two each side of the cross paths), beds along the axis, each a dark soil
## box with a strip of crop rows on top (a different green per bed, a few bare dry ones).
func _beds(st: SurfaceTool, rng: RandomNumberGenerator, foot: Array, blds: Array) -> void:
	var step_v := BED_W + PATH_GAP
	var nv := int(floor(HALF_V * 2.0 / step_v))
	for side_u in [-1, 1]:
		var u0: float = side_u * (CROSS_U * 0.5 + BED_LEN * 0.5 + 0.1)
		for block in 2:
			var u: float = u0 + side_u * float(block) * (BED_LEN + 0.7)
			if absf(u) + BED_LEN * 0.5 > HALF_U:
				continue
			for k in nv:
				var v := -HALF_V + (float(k) + 0.5) * step_v
				# the cross path across the middle of the field
				if absf(v) < CROSS_V * 0.5 + BED_W * 0.5:
					continue
				if not _bed_free(u, v, foot, blds):
					continue
				var xf := _xf(u, v)
				var dry := rng.randf() < 0.18
				Props._xbox(st, xf, Vector3(0.0, 0.1, 0.0), Vector3(BED_LEN, 0.2, BED_W), SOIL_DRY if dry else SOIL)
				if not dry:
					var col: Color = CROP[rng.randi() % CROP.size()]
					for r in 3:
						Props._xbox(st, xf, Vector3(0.0, 0.26, (float(r) - 1.0) * 0.32), Vector3(BED_LEN * 0.92, 0.14, 0.16), col)
				count += 1
	# gravel on the cross paths where nothing else lies
	for pass_i in 2:
		var along_u := pass_i == 0
		var len_ := HALF_U * 2.0 if along_u else HALF_V * 2.0
		var n_seg := int(len_ / 2.0)
		for s in n_seg:
			var t := -len_ * 0.5 + (float(s) + 0.5) * 2.0
			var uu := 0.0 if not along_u else t
			var vv := t if not along_u else 0.0
			if not _free(_at(uu, vv), 0.2, foot, blds):
				continue
			# the two paths cross in the middle: the across pass leaves that square to the along pass
			var parts: Array = [[t - 1.0, t + 1.0]]
			if not along_u:
				var hv := CROSS_V * 0.5
				parts = []
				if t - 1.0 < -hv:
					parts.append([t - 1.0, minf(t + 1.0, -hv)])
				if t + 1.0 > hv:
					parts.append([maxf(t - 1.0, hv), t + 1.0])
			for pr: Array in parts:
				var mid: float = (float(pr[0]) + float(pr[1])) * 0.5
				var ln: float = float(pr[1]) - float(pr[0])
				var gxf := _xf(mid if along_u else uu, vv if along_u else mid)
				Props._xbox(st, gxf, Vector3(0.0, 0.03, 0.0),
						Vector3(ln if along_u else CROSS_U, 0.06, CROSS_V if along_u else ln), GRAVEL)


## Fruit trees (apple, plum): a trunk and three leaf boxes, a few red fruits, in two rows along
## the long walls and some inside the field edge.
func _fruit_trees(st: SurfaceTool, rng: RandomNumberGenerator, foot: Array, blds: Array) -> void:
	var spots: Array = []
	for i in 7:
		spots.append(Vector2(-HALF_U + 3.0 + float(i) * 5.2, -HALF_V - 2.2))
		spots.append(Vector2(-HALF_U + 5.5 + float(i) * 5.2, HALF_V + 2.4))
	for i in 3:
		spots.append(Vector2(-HALF_U - 2.5, -6.0 + float(i) * 6.0))
	for s: Vector2 in spots:
		var jitter := Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.6, 0.6))
		var uv := s + jitter
		if not _free(_at(uv.x, uv.y), 1.0, foot, blds):
			continue
		var xf := _xf(uv.x, uv.y, rng.randf() * TAU)
		var h := rng.randf_range(2.4, 3.4)
		Props._xbox(st, xf, Vector3(0.0, h * 0.3, 0.0), Vector3(0.22, h * 0.6, 0.22), BARK)
		# one crown box (a second one stacked on it made coplanar faces)
		var sz := rng.randf_range(1.8, 2.3)
		Props._xbox(st, xf, Vector3(rng.randf_range(-0.2, 0.2), h * 0.6 + 0.45, rng.randf_range(-0.2, 0.2)),
				Vector3(sz, 1.7, sz * 0.9), LEAF[rng.randi() % LEAF.size()])
		count += 1


## Two small polytunnels: five ribs and a pale skin, 5 m long and 2 m wide.
func _tunnels(st: SurfaceTool, foot: Array, blds: Array) -> void:
	for spot: Vector2 in [Vector2(-9.0, -HALF_V + 1.2), Vector2(10.5, -HALF_V + 1.2)]:
		if not _free(_at(spot.x, spot.y), 1.2, foot, blds):
			continue
		var xf := _xf(spot.x, spot.y)
		var pts := [Vector3(0.0, 0.0, -1.0), Vector3(0.0, 1.0, -0.75), Vector3(0.0, 1.45, 0.0), Vector3(0.0, 1.0, 0.75), Vector3(0.0, 0.0, 1.0)]
		for i in 4:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			Props._xbeam(st, xf, a + Vector3(-2.56, 0.0, 0.0), b + Vector3(-2.56, 0.0, 0.0), 0.05, 0.05, TUNNEL_RIB)
			Props._xbeam(st, xf, a + Vector3(2.56, 0.0, 0.0), b + Vector3(2.56, 0.0, 0.0), 0.05, 0.05, TUNNEL_RIB)
			Props._xbeam(st, xf, a, b, 4.9, 0.03, TUNNEL)
		count += 1


## A timber tool shed with a grey pent roof at the garden's far corner and a compost heap by it.
func _shed_and_compost(st: SurfaceTool, foot: Array, blds: Array) -> void:
	var u := HALF_U - 2.0
	var v := HALF_V - 1.5
	if _free(_at(u, v), 1.8, foot, blds):
		var xf := _xf(u, v)
		Props._xbox(st, xf, Vector3(0.0, 1.0, 0.0), Vector3(3.0, 2.0, 2.2), SHED_WOOD)
		Props._xbox(st, xf, Vector3(0.0, 2.06, 0.0), Vector3(3.4, 0.12, 2.6), SHED_ROOF)
		Props._xbox(st, xf, Vector3(1.0, 0.85, -1.11), Vector3(0.7, 1.7, 0.05), SHED_WOOD.darkened(0.3))
		count += 1
	var cu := HALF_U - 5.2
	var cv := HALF_V - 1.0
	if _free(_at(cu, cv), 1.5, foot, blds):
		var cxf := _xf(cu, cv)
		Props._xbox(st, cxf, Vector3(0.0, 0.6, 0.0), Vector3(1.8, 0.8, 1.2), COMPOST)
		Props._xbox(st, cxf, Vector3(0.0, 0.1, 0.0), Vector3(2.0, 0.2, 1.4), SHED_WOOD.darkened(0.2))
		count += 1


## The work yard between the convent outbuildings (-427,-898 and -448,-895): two timber stacks, a
## woodpile and a wheelbarrow, on bare gravel.
func _work_yard(st: SurfaceTool) -> void:
	for spec in [[Vector2(-436.5, -906.0), 0.4], [Vector2(-433.5, -906.6), 0.5]]:
		var p: Vector2 = spec[0]
		var y: float = map.ground_height(p.x, p.y)
		var xf := Transform3D(Basis(Vector3.UP, float(spec[1])), Vector3(p.x, y, p.y))
		Props._xbox(st, xf, Vector3(0.0, 0.05, 0.0), Vector3(2.8, 0.1, 1.4), GRAVEL.darkened(0.15))
		for layer in 5:
			Props._xbox(st, xf, Vector3(0.0, 0.2 + float(layer) * 0.2, 0.0), Vector3(2.6 - 0.1 * float(layer % 2), 0.17, 1.2), TIMBER.darkened(0.06 * float(layer % 3)))
		count += 1
	var wp := Vector2(-440.0, -905.0)
	var wy: float = map.ground_height(wp.x, wp.y)
	var wxf := Transform3D(Basis(Vector3.UP, -0.3), Vector3(wp.x, wy, wp.y))
	Props._xbox(st, wxf, Vector3(0.0, 0.3, 0.0), Vector3(0.9, 0.5, 0.5), BARK)
	Props._xbox(st, wxf, Vector3(0.0, 0.12, 0.7), Vector3(0.5, 0.05, 0.9), Color("#3b4a52"))
	count += 1
