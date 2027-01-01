extends SceneTree
## The fleet's bodies for the street lens (lens_fleet.gd): every maker gives its kind's shapes in order, inside the
## family's triangle limit, the size traffic reserves, standing on the ground, with outward faces and real lamps.
##
##   godot --headless --path game --script res://tools/check_lens_fleet.gd [-- --kind=1]

const Models := preload("res://scripts/models.gd")
const LensFleet := preload("res://scripts/lens_fleet.gd")
const Bikes := preload("res://scripts/street_bikes.gd")
const NearCars := preload("res://scripts/near_cars.gd")
## Room for mirrors, a ladder, a roof sign and the riders' elbows.
const SPARE := {1: 0.14, 2: 0.3, 3: 0.5, 4: 0.3, 5: 0.35}

## Models.TRAFFIC has no rows for the services: the patrol estate, the guards' wagon, the ambulance, the patrol van.
const SERVICES := [
	{"name": "patrol car", "size": Vector3(1.8, 1.7, 4.65)},
	{"name": "guards", "size": Vector3(1.58, 1.5, 4.09)},
	{"name": "ambulance", "size": Vector3(2.0, 2.7, 5.2)},
	{"name": "patrol van", "size": Vector3(2.0, 2.7, 5.2)},
]

var problems := PackedStringArray()


func _initialize() -> void:
	var only := -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="):
			only = int(a.get_slice("=", 1))
	var seen := 0
	for kind: int in LensFleet.MAKERS:
		if (only >= 0 and kind != only) or not LensFleet.has(kind):
			continue
		seen += 1
		_kind(kind, false)
		if kind == LensFleet.BUS:
			_kind(kind, true)
	for p in problems:
		print("  PROBLEM " + p)
	print("check_lens_fleet: %s (%d kinds)" % ["OK" if problems.is_empty() else "FAIL", seen])
	quit(0 if problems.is_empty() else 1)


func _kind(kind: int, night: bool) -> void:
	var shapes := LensFleet.shapes(kind, night)
	var sizes: Array = SERVICES if kind == 4 else Models.TRAFFIC[kind]
	if shapes.size() != sizes.size() or shapes.size() > 4:
		problems.append("kind %d: %d shapes, traffic has %d" % [kind, shapes.size(), sizes.size()])
		return
	var mesh := LensFleet.mesh(kind, night)
	var total := mesh.surface_get_array_index_len(0) / 3
	print("kind %d%s: family %d triangles" % [kind, " night" if night else "", total])
	if mesh.get_surface_count() != 1 or total > int(LensFleet.MOST[kind]):
		problems.append("kind %d: %d triangles, at most %d, one surface" % [kind, total, LensFleet.MOST[kind]])
	for i in shapes.size():
		_shape("kind %d %s" % [kind, sizes[i]["name"]], shapes[i], sizes[i]["size"], float(SPARE[kind]), Bikes.LIFT if kind == 5 else 0.0)


## `lift`: how high the body stands on purpose (street_bikes.gd LIFT).
func _shape(id: String, s: Models.Shape, size: Vector3, spare: float, lift: float) -> void:
	var box := AABB()
	var first := true
	var real := 0
	var inward := 0
	var tail := false
	var head := false
	for t in s.solid.size():
		if s.solid[t] == 0:
			continue
		real += 1
		var i := t * 3
		if (s.pos[i + 2] - s.pos[i]).cross(s.pos[i + 1] - s.pos[i]).dot(s.nrm[i]) < 0.0:
			inward += 1
		for v in range(i, i + 3):
			if not s.pos[v].is_finite():
				problems.append(id + ": a point that is no number")
				return
			box = AABB(s.pos[v], Vector3.ZERO) if first else box.expand(s.pos[v])
			first = false
		tail = tail or s.uv[i].x == Models.TAIL_LAMP and s.nrm[i].z > 0.3
		head = head or s.uv[i].x == Models.HEAD_LAMP and s.nrm[i].z < -0.3
	print("  %s: %d triangles, %.2f x %.2f x %.2f m" % [id, real, box.size.x, box.size.y, box.size.z])
	if inward > 0:
		problems.append("%s: %d faces look inward" % [id, inward])
	if absf(box.position.y - lift) > 0.03:
		problems.append("%s: stands %.3f m off the ground" % [id, box.position.y])
	if absf(box.size.z - size.z) > 0.25 or box.size.x > size.x + spare or box.size.x < size.x - 0.2:
		problems.append("%s: footprint %.2f x %.2f, traffic reserves %.2f x %.2f" % [id, box.size.x, box.size.z, size.x, size.z])
	if not tail or not head:
		problems.append("%s: needs lit tail lamps at the back and head lamps at the front" % id)
