extends RefCounted
## Seating and groups for the Powiśle take. The landmark and crowd use the same table and seat
## plan, and the reel checks all moving terrace routes against the same mapped clearances.

const SITE := Rect2(387.0, -30.0, 52.0, 48.0)
const CLUB := Vector2(400.8, -6.3)
const COLUMN := Vector2(407.0, 5.6)
const LAMP := Vector2(409.0, 4.4)
const DOCKS := [Vector2(398.7, 5.2), Vector2(404.1, 7.2)]
const SCOOTERS := [Vector2(395.4, 6.5), Vector2(395.9, 7.0), Vector2(396.3, 7.6)]
const BARRIERS := [Vector2(409.8, 6.7), Vector2(412.4, 5.9), Vector2(415.0, 5.0)]
const SERVICE := [Vector2(415.3, -9.0), Vector2(415.5, -12.6), Vector2(415.7, -16.1), Vector2(415.1, -19.2)]
const WALK := [Vector2(408.5, 8.4), Vector2(411.5, 7.6), Vector2(414.3, 6.8), Vector2(415.65, 5.5)]
const TABLES := [Vector2(398.6, 1.5), Vector2(402.0, 1.5), Vector2(405.2, 0.3),
		Vector2(409.7, -11.9), Vector2(410.5, -14.0), Vector2(410.3, -16.35),
		Vector2(412.0, -17.8), Vector2(413.6, -20.0), Vector2(412.0, -22.2)]
## Loose rows on the paved strip around F's pin (413.1, -8.9), west of the cycle lane.
const CHAIR_ROWS := [
	[412.88, [-1.35, -2.7, -4.13, -5.70]],
	[412.65, [-9.65, -11.25, -12.7, -14.25, -15.85]],
	[414.05, [-1.8, -3.25, -4.75, -6.25, -7.9, -9.7, -11.2, -12.85, -14.4, -15.95, -17.55]],
	[415.21, [-2.4, -3.95, -5.35, -6.9]],
]
const GROUND_GROUPS := [
	Vector2(394.7, -1.0), Vector2(395.0, 2.9), Vector2(400.0, 4.1),
	Vector2(407.5, 3.6), Vector2(412.4, 2.5), Vector2(415.6, 0.7),
	Vector2(407.9, -13.15), Vector2(409.3, -17.6), Vector2(408.6, -20.9),
	Vector2(411.4, -24.75), Vector2(413.7, -24.0),
	Vector2(422.3, -8.7), Vector2(422.3, -14.2), Vector2(422.0, -19.4),
]
const GROUPS := [
	Vector2(396.3, -1.7), Vector2(396.5, 1.6), Vector2(395.4, 5.2),
	Vector2(397.9, 7.1), Vector2(401.6, 3.4), Vector2(403.1, 4.5),
	Vector2(405.8, 3.6), Vector2(407.3, 1.5), Vector2(409.2, 0.2),
	Vector2(410.3, 3.6), Vector2(412.3, 4.3), Vector2(414.8, 3.5),
	Vector2(416.1, 1.8), Vector2(411.2, 0.7), Vector2(416.4, -1.0),
	Vector2(410.0, -11.0), Vector2(408.2, -15.2), Vector2(409.7, -19.5),
	Vector2(416.25, -20.3), Vector2(415.9, -23.4), Vector2(409.4, -23.65),
	Vector2(422.6, -5.7), Vector2(422.8, -11.6), Vector2(422.5, -16.45),
	Vector2(422.1, -21.1),
]
const SHIRTS := ["#e5bb94", "#364e68", "#9c4b4e", "#dbc18a", "#c9d5da", "#595c64", "#6f826b", "#544359"]

var _strips: Array = []


## Each strip carries the widest mapped half-width on a segment, including the road's lateral
## correction. Only the ground-level roads and the local cycle and crossing strips are relevant.
func _init(data: Dictionary) -> void:
	for layer: String in ["paths", "roads"]:
		for way: Dictionary in data.get(layer, []):
			var kind := str(way.get("k", ""))
			if way.has("dk") or way.has("tn") or bool(way.get("bridge", false)):
				continue
			if layer == "paths" and kind not in ["cycle", "cyclecross", "zebra"]:
				continue
			var pts: Array = way["p"]
			var widths: Array = way.get("wv", [])
			var offset: Array = way.get("cv", [])
			for i in range(0, pts.size() - 3, 2):
				var a := Vector2(pts[i], pts[i + 1])
				var b := Vector2(pts[i + 2], pts[i + 3])
				if not SITE.intersects(Rect2(a.min(b), (b - a).abs()).grow(12.0)):
					continue
				var k := i / 2
				var half := float(way.get("w", 2.2)) * 0.5
				if k + 1 < widths.size():
					half = maxf(widths[k], widths[k + 1]) * 0.5
				if k + 1 < offset.size():
					half += maxf(absf(offset[k]), absf(offset[k + 1]))
				_strips.append([a, b, half, kind == "cycle"])


## Seated people and furniture leave a half-metre margin outside the cycle path. Standing people
## can use the shoulder while leaving the centre of the path clear for the moving bicycles.
func clear(at: Vector2, radius := 0.25, standing := false) -> bool:
	for strip: Array in _strips:
		var nearest := Geometry2D.get_closest_point_to_segment(at, strip[0], strip[1])
		var limit := float(strip[2]) + radius + 0.5
		if standing and strip[3]:
			limit = maxf(float(strip[2]), 0.75 + radius)
		if nearest.distance_squared_to(at) < limit * limit:
			return false
	return true


## Check the whole walking segment, including between the authored waypoints.
func clear_walk(points: Array, radius := 0.25) -> bool:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var steps := maxi(1, ceili(a.distance_to(b) * 4.0))
		for k in steps + 1:
			if not clear(a.lerp(b, float(k) / steps), radius):
				return false
	return true


## Table geometry and its four guest poses, shared by the landmark and the crowd.
func seats() -> Dictionary:
	var tables: Array = []
	var guests: Array = []
	for p: Vector2 in TABLES:
		if not clear(p, 0.95) or not _away_from_route(p, SERVICE, 1.15):
			continue
		var yaw := 0.35
		tables.append([p, yaw])
		for i in 4:
			var to := Vector2.from_angle(yaw + TAU * i / 4.0)
			guests.append([p + to * 0.72, atan2(to.x, to.y), -to])
	return {"tables": tables, "seats": guests}


## Reserve space for the deckchair frames and feet, the dance, and the waiter's aisle.
func deckchairs(dance: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for row: Array in CHAIR_ROWS:
		for z: float in row[1]:
			var p := Vector2(row[0], z)
			if clear(p, 1.05) and p.distance_to(dance) >= 1.35 and _away_from_route(p, SERVICE, 1.0):
				out.append(p)
	return out


## Leave a few empty frames among the reclining guests.
static func chair_occupied(index: int) -> bool:
	return index % 5 != 2


## Fill conversation groups, with separate low sitters around the left edge of the paving.
func audience(stage_plan: Dictionary, chairs: Array[Vector2], tables: Array) -> Array:
	var stage: PackedVector2Array = stage_plan["stage"]
	var sc: Vector2 = stage_plan["centre"]
	var dancing := sc + (stage_plan["out"] as Vector2) * 2.5
	var out: Array = []
	var taken: Array[Vector2] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 1955
	for sitting: bool in [true, false]:
		for c: Vector2 in GROUND_GROUPS if sitting else GROUPS:
			var phase := rng.randf_range(0.0, TAU)
			var target := 4 if sitting else (3 if c.x < 408.0 else 5)
			var count := 0
			for k in 22:
				var d := Vector2.from_angle(phase + k * 2.399963)
				var p := c + d * (0.53 + 0.22 * sqrt(float(k)))
				if not clear(p, 0.36 if sitting else 0.25, not sitting) or p.distance_to(CLUB) < 6.9 or p.distance_to(dancing) < 1.25:
					continue
				if Geometry2D.is_point_in_polygon(p, stage) or sc.distance_to(p) < 2.5:
					continue
				if _occupied(p, chairs, tables, taken):
					continue
				taken.append(p)
				out.append([p, atan2(d.x, d.y), SHIRTS[rng.randi_range(0, SHIRTS.size() - 1)], sitting])
				count += 1
				if count >= target:
					break
	# Sit on the terrace barriers' top boards, above the feet of the ground sitters.
	for p: Vector2 in BARRIERS:
		if clear(p, 0.45) and _away_from_route(p, WALK, 0.8):
			out.append([p, 0.3, SHIRTS[rng.randi_range(0, SHIRTS.size() - 1)], true, 0.99])
	return out


## Test the distance to each aisle segment, including its ends.
static func _away_from_route(p: Vector2, route: Array, margin: float) -> bool:
	for i in route.size() - 1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, route[i], route[i + 1])) < margin:
			return false
	return true


## Leave the service and approach aisles, street furniture and other guests a usable gap.
static func _occupied(p: Vector2, chairs: Array[Vector2], tables: Array, taken: Array[Vector2]) -> bool:
	if p.distance_to(COLUMN) < 1.05 or p.distance_to(LAMP) < 0.62:
		return true
	for route: Array in [SERVICE, WALK]:
		if not _away_from_route(p, route, 0.7):
			return true
	for q: Vector2 in chairs:
		if p.distance_to(q) < 1.05:
			return true
	for table: Array in tables:
		if p.distance_to(table[0]) < 1.15:
			return true
	for q: Vector2 in DOCKS:
		if absf(p.x - q.x) < 2.6 and absf(p.y - q.y) < 1.0:
			return true
	for q: Vector2 in SCOOTERS:
		if p.distance_to(q) < 0.67:
			return true
	for q: Vector2 in BARRIERS:
		if absf(p.x - q.x) < 1.1 and absf(p.y - q.y) < 0.45:
			return true
	for q: Vector2 in taken:
		if p.distance_squared_to(q) < 0.39:
			return true
	return false
