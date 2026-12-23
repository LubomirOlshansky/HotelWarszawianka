extends Node3D
## --film-riders, videos only (F 2026-12-23): the close-up runners, cyclists, bikes, scooters, mopeds
## and motorbikes (film_rider_models.gd, film_moto_models.gd) over the city's own box figures. The game
## runs as ever; after its scripts have placed everyone this node hides their MultiMeshes and draws the
## same people at the same places in its own, with a shadow, and moves the clubs and the riders every
## frame instead of at 15 Hz. The mopeds and motorbikes only change their mesh: the traffic keeps
## writing them. Nothing makes this node without the flag and no export carries it.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/film_rider_models.gd")
const MotoModels := preload("res://scripts/film_moto_models.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const Traffic := preload("res://scripts/traffic.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

## A bike that moved less than this (m/s) stands: its rider stops pedalling.
const STANDS := 0.4
## Everyone in one MultiMesh of a kind: the clubs' caps and the guests fit.
const CAP := 128

var _main: Node
## Mesh name -> [MultiMesh, its instance, its buffer, how many].
var _sets := {}
## The bikes' places a frame ago, by slot.
var _was := PackedVector3Array()
var _guests := PackedFloat32Array()


static func make(m: Node, world: Node3D) -> Node3D:
	var r := new()
	r.name = "FilmRiders"
	r._main = m
	world.add_child(r)
	return r


func _ready() -> void:
	process_priority = 1500  # after the city's scripts have placed everyone
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for q: Array in [["runner", RiderModels.runner_mesh()], ["roadie", RiderModels.roadie_mesh()],
			["city", RiderModels.city_mesh()], ["roller", RiderModels.roller_mesh()]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = q[1]
		mm.instance_count = CAP
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = str(q[0]).capitalize()
		mmi.multimesh = mm
		mmi.material_override = RiderModels.material()
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mmi)
		var buf := PackedFloat32Array()
		buf.resize(CAP * 16)
		_sets[q[0]] = [mm, mmi, buf, 0]


func _process(dt: float) -> void:
	for s: Array in _sets.values():
		s[3] = 0
	_clubs()
	_life(dt)
	_motos()
	for s: Array in _sets.values():
		var mm: MultiMesh = s[0]
		var mmi: MultiMeshInstance3D = s[1]
		mm.visible_instance_count = s[3]
		mmi.visible = s[3] > 0
		if s[3] == 0:
			continue
		var buf: PackedFloat32Array = s[2]
		InstanceBuffers.send(mm.get_rid(), buf)
		var box := AABB(Vector3(buf[3], buf[7], buf[11]), Vector3.ZERO)
		for i in range(1, int(s[3])):
			box = box.expand(Vector3(buf[i * 16 + 3], buf[i * 16 + 7], buf[i * 16 + 11]))
		mm.custom_aabb = box.grow(2.5)


## The running and cycling clubs near the view, where packs.gd has them this frame.
func _clubs() -> void:
	var packs := _main.get("packs") as Node
	if packs == null:
		return
	packs.move_packs()
	packs._run_mmi.layers = 0
	packs._ride_mmi.layers = 0
	for c: Dictionary in packs.clubs:
		if not bool(c["near"]) or (c["route"] as Dictionary).is_empty():
			continue
		var run: bool = c["kind"] == "run"
		var key := str(c["id"]).hash()
		for j in int(c["n"]):
			var at: Vector3 = c["pos"][j]
			var look := RiderModels.runner_look(key + j)
			if run:
				# The box runner's bounce (packs.gd _place_club): this one's stride has its own.
				at.y -= absf(sin(packs.t * 9.0 + j * 1.7)) * 0.06
			else:
				look = RiderModels.roadie_look(key + j, c["tr"][j] > 0.5)
			_put("runner" if run else "roadie", at, c["yaw"][j], c["shirt"][j], RiderModels.alpha(look))


## The bikes, scooters and lone runners of city_life.gd.
func _life(dt: float) -> void:
	var life := _main.get("life") as Node
	if life == null:
		return
	if life._active:
		life._move_t = 0.0  # its own 15 Hz step never comes due
		life._move(dt)
	life._bike_mmi.layers = 0
	life._scoot_mmi.layers = 0
	if life.walkers != null and not (life.walkers.guest_filter as Callable).is_valid():
		life.walkers.guest_filter = _take_runners.bind(life)
		life._full = true
	if life._bike_mmi.visible:
		var buf: PackedFloat32Array = life._bike_buf
		var n: int = life._bike_mm.visible_instance_count
		_was.resize(maxi(_was.size(), n))
		for i in n:
			var o := i * 16
			var at := Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
			var paint := Color(buf[o + 12], buf[o + 13], buf[o + 14])
			var stands := at.distance_to(_was[i]) < STANDS * dt
			_was[i] = at
			_copy("city", buf, o, RiderModels.city_alpha(int(buf[o + 15]), paint.to_rgba32(), stands))
	if life._scoot_mmi.visible:
		for i: int in life._scoot_mm.visible_instance_count:
			_copy("roller", life._scoot_buf, i * 16, RiderModels.alpha(1 << int(life._scoot_buf[i * 16 + 15])))
	for i in _guests.size() / 16:
		_copy("runner", _guests, i * 16, _guests[i * 16 + 15])


## pedestrians.gd `guest_filter`: the guests who run (the lone runners, Kolka's, the Hyrax loop) are
## taken out of `buf` and kept for this node's own runners.
func _take_runners(buf: PackedFloat32Array, life: Node) -> PackedFloat32Array:
	_guests.clear()
	if life._guests_used == 0 or life._g_n > Pedestrians.GUESTS:
		return buf  # with more guests than fit nobody has a slot of his own
	var slots: Array = range(life._dogs.size(), life._dogs.size() + life._runners.size())
	if life._kolka_slot >= 0:
		slots.append_array(range(life._kolka_slot, life._kolka_slot + life._kf_pos.size()))
	if life._hyrax_slot >= 0:
		slots.append_array(range(life._hyrax_slot, life._hyrax_slot + CityLife.HYRAX_RUNNERS))
	var left := buf.duplicate()
	for i: int in slots:
		var o := i * 16
		var key := Color(buf[o + 12], buf[o + 13], buf[o + 14]).to_rgba32() + int(buf[o + 15] * 1000.0) + i
		_guests.append_array(buf.slice(o, o + 15))
		_guests.append(RiderModels.alpha(RiderModels.runner_look(key)))
		for k: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
			left[o + k] = 0.0
	return left


## The mopeds and motorbikes in the traffic, and a crash's bike and rider.
func _motos() -> void:
	var traffic := _main.get("traffic") as Node
	if traffic == null or traffic._mm.size() <= Traffic.Kind.BIKE or traffic._mm[Traffic.Kind.BIKE] == null:
		return
	var mm: MultiMesh = traffic._mm[Traffic.Kind.BIKE]
	if mm.mesh != MotoModels.bike_mesh():
		mm.mesh = MotoModels.bike_mesh()
	if traffic.bikes != null and traffic.bikes._bike_mm != null:
		traffic.bikes._bike_mm.mesh = MotoModels.bike_mesh(false)
		traffic.bikes._rider_mm.mesh = MotoModels.rider_mesh(BikeRiders.POSES)


func _put(what: String, at: Vector3, yaw: float, paint: Color, alpha: float) -> void:
	var s: Array = _sets[what]
	if s[3] >= CAP:
		return
	CityLife.put(s[2], s[3], at, yaw, Vector3.ONE, paint, alpha)
	s[3] += 1


func _copy(what: String, from: PackedFloat32Array, o: int, alpha: float) -> void:
	var s: Array = _sets[what]
	if s[3] >= CAP:
		return
	var to: int = s[3] * 16
	for k in 15:
		s[2][to + k] = from[o + k]
	s[2][to + 15] = alpha
	s[3] += 1
