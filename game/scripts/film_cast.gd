extends Node3D
## --film-cast, videos only (F 2026-12-23): people with a part to play in front of a reel's camera, from
## data/film_cast.json. "people": who (cast_models.gd CAST), where, and the point they face; "cars": the
## city's own patrol car (its light bar going) and taxi (its hazard lamps), parked. "clear" circles keep
## the game's walkers and traffic from standing inside the scene. Nothing makes this node without the
## flag and no export carries it.

const Models := preload("res://scripts/models.gd")
const CastModels := preload("res://scripts/cast_models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const DATA := "res://data/film_cast.json"
## actor.gdshader's bits in an instance's alpha: the light bar flashing (siren mode 2), the four corner lamps.
const SIREN := 8.0
const HAZARD := 256.0
## The patrol car's blue and red on the wet road (m, how bright: the red a little less, so that both are seen).
const GLOW_REACH := 11.0
const GLOW: Array[float] = [3.6, 2.4]

var _main: Node
var _clear: Array = []
var _flashes: Array[OmniLight3D] = []


static func make(m: Node, map: Node, world: Node3D) -> Node3D:
	var r := new()
	r.name = "FilmCast"
	r._main = m
	world.add_child(r)
	r._build(map)
	return r


func _build(map: Node) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 1400  # after the city placed its walkers, before film_riders.gd reads them
	var places: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for place: Variant in places.values():
		if not place is Dictionary:
			continue
		var n := 0
		for p: Array in place.get("people", []):
			var mi := MeshInstance3D.new()
			mi.name = str(p[0]).to_pascal_case()
			var change: Dictionary = p[5] if p.size() > 5 else {}
			# Everyone a golden cut further into their gesture than the last: no two in step.
			mi.mesh = CastModels.mesh(p[0], change, fposmod(n * 0.618, 1.0))
			mi.material_override = CastModels.material(CastModels.beat_of(p[0], change))
			n += 1
			_stand(mi, map, p)
		for c: Array in place.get("cars", []):
			_stand(_car(c[0]), map, c)
		_clear.append_array(place.get("clear", []))
		for q: Array in place.get("lights", []):
			var l := OmniLight3D.new()
			l.position = Vector3(q[0], float(map.call("ground_height", q[0], q[1])) + float(q[2]), q[1])
			l.omni_range = q[3]
			l.light_energy = q[4]
			l.light_color = Color(q[5])
			add_child(l)


## At [_, x, z, face x, face z], on the ground.
func _stand(n: Node3D, map: Node, p: Array) -> void:
	var at := Vector2(p[1], p[2])
	var to := Vector2(p[3], p[4]) - at
	n.position = Vector3(at.x, float(map.call("ground_height", at.x, at.y)), at.y)
	n.rotation.y = atan2(-to.x, -to.y)
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(n)


func _car(kind: String) -> Node3D:
	var police := kind == "police"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Models.police_mesh() if police else Models.traffic_mesh(1)
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	var paint := Models.POLICE_SILVER if police else Models.POLICE_WHITE
	mm.set_instance_custom_data(0, Color(paint.r, paint.g, paint.b, SIREN if police else HAZARD))
	var car := MultiMeshInstance3D.new()
	car.name = kind.capitalize()
	car.multimesh = mm
	car.material_override = Models.material()
	if police:
		for i in 2:
			var l := OmniLight3D.new()
			l.light_color = Color("#2f6bff") if i == 0 else Color("#ff3a2a")
			l.omni_range = GLOW_REACH
			l.position = Vector3(-0.9 if i == 0 else 0.9, 2.3, 0.2)
			car.add_child(l)
			_flashes.append(l)
	return car


func _process(_dt: float) -> void:
	# On the light bar's own clock (police.gd sets it).
	for i in _flashes.size():
		_flashes[i].light_energy = GLOW[i % 2] * Models.emergency_lights[i % 2]
	for q: Array in [["walkers", "_buf", "_mm", "_umb"], ["crowds", "_walk_buf", "_walk_mm", "_walk_umb"]]:
		var people := _main.get(q[0]) as Node
		if people != null and people.get(q[1]) is PackedFloat32Array:
			_keep_clear(people, q)
	var traffic := _main.get("traffic") as Node
	if traffic == null:
		return
	for d: Object in (traffic.get("_active") as Array).duplicate():
		if _inside(Vector2(d.pos.x, d.pos.z)):
			traffic.call("remove", d)


## The game's own walkers inside a scene, and their umbrellas, lose their size for the frame (their slots stay).
func _keep_clear(people: Node, q: Array) -> void:
	var buf: PackedFloat32Array = people.get(q[1])
	var mm := people.get(q[2]) as MultiMesh
	if mm == null or buf.size() != mm.instance_count * 16:
		return
	var cut := false
	for i in mm.instance_count:
		var o := i * 16
		if buf[o + 5] != 0.0 and _inside(Vector2(buf[o + 3], buf[o + 11])):
			cut = true
			for k: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
				buf[o + k] = 0.0
	if not cut:
		return
	people.set(q[1], buf)
	InstanceBuffers.send(mm.get_rid(), buf)
	var umbrellas := people.get(q[3]) as MultiMeshInstance3D
	if umbrellas != null and umbrellas.multimesh.instance_count == mm.instance_count:
		InstanceBuffers.send(umbrellas.multimesh.get_rid(), buf)


func _inside(p: Vector2) -> bool:
	for c: Array in _clear:
		if p.distance_squared_to(Vector2(c[0], c[1])) < float(c[2]) * float(c[2]):
			return true
	return false
