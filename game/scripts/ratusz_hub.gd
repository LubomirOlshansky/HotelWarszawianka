extends "res://scripts/place.gd"
## Gruba Kaśka na Tłomackiem, the round well house between Solidarności's tracks.
## The stops are built with the landmarks. The station entrances stay in StreetProps.

const Props := preload("res://scripts/props.gd")
## The station (OSM's name on the entrances).
const STATION := "Ratusz-Arsenał"
## Gruba Kaśka na Tłomackiem (the 18th-century well house): between the two Solidarności tracks,
## across from the east end of the north canopy (F's satellite view and photos, 2026-11-07).
const TOWER := Vector2(-1461.0, -1192.5)
const TOWER_R := 2.1
## Railings round the tower at this radius; a railing piece within RAIL_CLEAR m of a track stays out.
const FENCE_R := 3.5
const RAIL_CLEAR := 2.3
const STONE := Color("#dccfae")
const STONE_JOINT := Color("#b8a988")
const ROOF := Color("#4d6358")
const COPPER := Color("#5a9c80")
const BASE_GREY := Color("#8d8b86")
const GOLD := Color("#d6a83e")
const DOOR := Color("#4a3f35")
const RAILING := Color("#232427")

var triangles := 0


## The tram tracks' segments within `reach` m of `at`, as [a, b] pairs.
static func _track_segments(data: Dictionary, at: Vector2, reach: float) -> Array:
	var out: Array = []
	for t: Dictionary in data.get("trams", []):
		var p: Array = t["p"]
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(float(p[i]), float(p[i + 1]))
			var b := Vector2(float(p[i + 2]), float(p[i + 3]))
			if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) <= reach:
				out.append([a, b])
	return out


## Builds the well house and its trackside railings.
func build() -> void:
	var data: Dictionary = ctx.get("data", {})
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g: float = map.terrain_height(TOWER.x, TOWER.y) if map != null else 0.0
	var door := (Vector2(-1488.1, -1188.9) - TOWER).normalized()
	_tower(st, Vector3(TOWER.x, g, TOWER.y), Vector3(door.x, 0.0, door.y))
	_railings(st, g, _track_segments(data, TOWER, 30.0))
	pour(st, false, "RatuszHubMesh")
	triangles = poured
	if triangles == 0:
		return
	var body := StaticBody3D.new()
	body.name = "RatuszTowerSolid"
	body.set_meta(&"solid", &"landmark")  # the city objects plan's solid class (solidity.gd)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = TOWER_R + 0.15
	cyl.height = 7.0
	shape.shape = cyl
	shape.position = Vector3(TOWER.x, g + 3.5, TOWER.y)
	body.add_child(shape)
	part(body)


## Gruba Kaśka at `base` (its foot's centre on the ground), its door facing `door` (F's photos): a
## grey base, a tall cream ashlar drum, a roundel frieze under a projecting cornice, a stepped
## dark roof, a tall green-copper spire and a gold ball; a tall dark wooden door, a barred window.
func _tower(st: SurfaceTool, base: Vector3, door: Vector3) -> void:
	var sides := 18
	var r := TOWER_R
	_frustum(st, base, r + 0.18, 0.0, r + 0.18, 0.7, sides, BASE_GREY, true)
	_frustum(st, base, r + 0.18, 0.7, r, 0.82, sides, BASE_GREY.lightened(0.1), true)
	_frustum(st, base, r, 0.82, r, 5.3, sides, STONE, false)
	# The ashlar's bed joints.
	for k in 9:
		var y := 1.25 + k * 0.45
		_frustum(st, base, r + 0.012, y, r + 0.012, y + 0.03, sides, STONE_JOINT, false)
	# The frieze band with its roundels, the cornice projecting over it.
	_frustum(st, base, r + 0.04, 5.3, r + 0.04, 5.85, sides, STONE.lightened(0.05), false)
	for k in 12:
		var ang := TAU * (k + 0.5) / 12.0
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var cen := base + dir * (r + 0.06) + Vector3.UP * 5.575
		Props.obox(st, cen, Basis(dir.cross(Vector3.UP), Vector3.UP, dir), Vector3(0.32, 0.32, 0.03), STONE_JOINT)
	_frustum(st, base, r + 0.06, 5.85, r + 0.42, 6.05, sides, STONE.lightened(0.08), false)
	_frustum(st, base, r + 0.42, 6.05, r + 0.42, 6.18, sides, STONE.lightened(0.08), true)
	# The stepped dark roof, the green-copper spire, the gold ball.
	var y := 6.18
	for ring: float in [2.35, 1.95, 1.55, 1.2]:
		_frustum(st, base, ring, y, ring - 0.12, y + 0.18, sides, ROOF, true)
		y += 0.18
	_frustum(st, base, 0.75, y, 0.18, 9.0, 10, COPPER, true)
	_frustum(st, base, 0.06, 9.0, 0.06, 9.08, 6, GOLD, false)
	_frustum(st, base, 0.06, 9.08, 0.32, 9.3, 8, GOLD, false)
	_frustum(st, base, 0.32, 9.3, 0.0, 9.6, 8, GOLD, false)
	# The tall door on its stone step, with a stone surround, and the barred window round the back.
	var b := Basis(door.cross(Vector3.UP).normalized(), Vector3.UP, door)
	Props.obox(st, base + door * (r + 0.2) + Vector3.UP * 1.4, b, Vector3(1.36, 2.7, 0.06), STONE_JOINT)
	Props.obox(st, base + door * (r + 0.23) + Vector3.UP * 1.33, b, Vector3(1.0, 2.5, 0.06), DOOR)
	Props.obox(st, base + door * (r + 0.27) + Vector3.UP * 1.33, b, Vector3(0.03, 2.5, 0.03), DOOR.darkened(0.3))
	Props.obox(st, base + door * (r + 0.45) + Vector3.UP * 0.06, b, Vector3(1.5, 0.12, 0.5), BASE_GREY)
	var w := -door
	var bw := Basis(w.cross(Vector3.UP).normalized(), Vector3.UP, w)
	Props.obox(st, base + w * (r + 0.02) + Vector3.UP * 3.9, bw, Vector3(0.5, 0.6, 0.05), Color("#1e1f22"))
	for k in 3:
		Props.obox(st, base + w * (r + 0.05) + Vector3.UP * 3.9 + bw.x * (-0.15 + k * 0.15), bw,
				Vector3(0.03, 0.6, 0.03), RAILING)


## A ring of `n` sides from radius r0 at y0 to r1 at y1 (over `base`), with a top cap when `cap`.
static func _frustum(st: SurfaceTool, base: Vector3, r0: float, y0: float, r1: float, y1: float, n: int, col: Color, cap: bool) -> void:
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var p0 := base + d0 * r0 + Vector3.UP * y0
		var p1 := base + d1 * r0 + Vector3.UP * y0
		var q0 := base + d0 * r1 + Vector3.UP * y1
		var q1 := base + d1 * r1 + Vector3.UP * y1
		var nn := ((d0 + d1) * 0.5).normalized() * (y1 - y0) + Vector3.UP * (r0 - r1)
		nn = nn.normalized()
		Props.tri(st, p0, q1, p1, nn, col)
		Props.tri(st, p0, q0, q1, nn, col)
		if cap and r1 > 0.01:
			Props.tri(st, base + Vector3.UP * y1, q1, q0, Vector3.UP, col)


## Black railings round the tower: a post every 1.5 m and two rails, a piece left out where it
## comes within RAIL_CLEAR m of a track (the trams pass the tower's track side).
static func _railings(st: SurfaceTool, g: float, tracks: Array) -> void:
	var n := 14
	var pts: Array[Vector2] = []
	for k in n:
		pts.append(TOWER + Vector2.from_angle(TAU * k / n) * FENCE_R)
	for k in n:
		var p := pts[k]
		var q := pts[(k + 1) % n]
		if _near_track(p, tracks) or _near_track(q, tracks) or _near_track((p + q) * 0.5, tracks):
			continue
		var a := Vector3(p.x, g, p.y)
		var b := Vector3(q.x, g, q.y)
		for y: float in [0.45, 1.05]:
			Props.beam(st, a + Vector3.UP * y, b + Vector3.UP * y, 0.05, 0.05, RAILING)
		Props.beam(st, a, a + Vector3.UP * 1.1, 0.06, 0.06, RAILING, b - a)
		Props.beam(st, b, b + Vector3.UP * 1.1, 0.06, 0.06, RAILING, b - a)


static func _near_track(p: Vector2, tracks: Array) -> bool:
	for sg: Array in tracks:
		if Geometry2D.get_closest_point_to_segment(p, sg[0], sg[1]).distance_to(p) < RAIL_CLEAR:
			return true
	return false
