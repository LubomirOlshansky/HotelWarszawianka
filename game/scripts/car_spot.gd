extends RefCounted
## Where the game may put the player's car down (a tow, a map jump, a landing, a water rescue,
## an event kick): the nearest spot to `p` whose car-sized box touches no wall, prop, traffic car,
## pushable parked car or tram, on the level of `p` and never in the water or the shallows.
## Rings of candidates PLACEMENT_STEP m apart, one shape query each; then once more round the
## nearest dry ground; INF when nothing is free (every caller keeps the car where it is or retries).
## Moved out of main.gd with collision plan PR 1 (C04: soft parked cars were missed).

const PLACEMENT_MARGIN := 0.4
const PLACEMENT_Y := 0.9
const PLACEMENT_REACH := 24.0
const PLACEMENT_STEP := 4.0
const PLACEMENT_SAMPLES := 12


## The room `car` needs: its own footprint (`car.half`) and PLACEMENT_MARGIN.
static func box_size(car: PhysicsBody3D) -> Vector3:
	var half: Vector2 = car.get("half")
	return Vector3(half.x * 2.0 + PLACEMENT_MARGIN, 1.0, half.y * 2.0 + PLACEMENT_MARGIN)


## `blockers` are nodes with `overlaps_car_box(pose, size)` whose bodies may be off (traffic,
## soft things, trams); null entries are skipped.
static func find(car: PhysicsBody3D, map: Node, blockers: Array, p: Vector3, yaw: float) -> Vector3:
	var spot := _rings(car, map, blockers, p, yaw)
	if spot != Vector3.INF:
		return spot
	var dry: Vector2 = map.nearest_dry(p.x, p.z)
	if dry != Vector2(p.x, p.z):
		return _rings(car, map, blockers, Vector3(dry.x, map.terrain_height(dry.x, dry.y), dry.y), yaw)
	return Vector3.INF


static func _rings(car: PhysicsBody3D, map: Node, blockers: Array, p: Vector3, yaw: float) -> Vector3:
	var space := car.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = box_size(car)
	query.shape = box
	query.exclude = [car.get_rid()]
	var r := 0.0
	while r <= PLACEMENT_REACH:
		var steps := 1 if r == 0.0 else PLACEMENT_SAMPLES
		for k in steps:
			var a := TAU * k / steps
			var x := p.x + cos(a) * r
			var z := p.z + sin(a) * r
			var y: float = map.drive_height(x, z, p.y + 0.5)
			if map.in_water(x, z, y) or (map.shore_distance(x, z) > 0.0 and y < map.terrain_height(x, z) + 0.5):  # nor the shallows (a beach tow)
				continue
			query.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y + PLACEMENT_Y, z))
			if space.intersect_shape(query, 1).is_empty() and not _blocked(blockers, query.transform, box.size):
				return Vector3(x, y, z)
		r += PLACEMENT_STEP
	return Vector3.INF


static func _blocked(blockers: Array, pose: Transform3D, size: Vector3) -> bool:
	for b: Variant in blockers:
		if b != null and b.overlaps_car_box(pose, size):
			return true
	return false
