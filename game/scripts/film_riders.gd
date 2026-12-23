extends Node3D
## --film-riders, videos only (F 2026-12-23): the close-up runners, cyclists, bikes, scooters, mopeds,
## motorbikes, walkers, crowds, Pędzik couriers and Kukuryźnik scooters (film_rider_models.gd,
## film_moto_models.gd, film_people_models.gd) over the city's own box figures. The game
## runs as ever; after its scripts have placed everyone this node hides their MultiMeshes and draws the
## same people at the same places in its own, with a shadow, and moves the clubs and the riders every
## frame instead of at 15 Hz. Crowds, corn scooters and crashed bikes only change their mesh: the game
## keeps writing them. Nothing makes this node without the flag and no export carries it.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/film_rider_models.gd")
const MotoModels := preload("res://scripts/film_moto_models.gd")
const PeopleModels := preload("res://scripts/film_people_models.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const Traffic := preload("res://scripts/traffic.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

## A bike that moved less than this (m/s) stands: its rider stops pedalling.
const STANDS := 0.4
## Everyone in one MultiMesh of a kind: the clubs' caps and the guests fit.
const CAP := 128
## A walker who has not moved for this long (s) stands (pedestrians.gd moves some of them at 15 Hz).
const HALT := 0.25
## A bike's wheel radius (m) by shape (film_moto_models.gd SPIN has the axles).
const WHEEL_R := [0.22, 0.22, 0.3, 0.3]

var _main: Node
## Mesh name -> [MultiMesh, its instance, its buffer, how many].
var _sets := {}
## The bikes' places a frame ago, by slot.
var _was := PackedVector3Array()
var _guests := PackedFloat32Array()
## Set name -> [each slot's last place, how long it has stood there (s)] (`_figures`).
var _still := {}
## The motorbikes: MultiMesh, instance, buffer (20 floats a bike: a colour too), places and wheels' turns by slot.
var _moto_mm: MultiMesh
var _moto_mmi: MultiMeshInstance3D
var _moto_theirs: MultiMeshInstance3D
var _moto_buf := PackedFloat32Array()
var _moto_was := PackedVector3Array()
var _moto_turn := PackedFloat32Array()
## Every MultiMeshInstance3D in the game, for the box people among them (`_crowds`), and the seated
## copy of each of their materials.
var _drawn: Array[MultiMeshInstance3D] = []
var _seated := {}
var _box: ArrayMesh
var _known := {}
## The courier race's rider a frame ago, and how long he has stood.
var _racer_was := Vector3.INF
var _racer_still := 0.0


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
		_new_set(q[0], q[1], RiderModels.material(), CAP)
	_moto_mm = MultiMesh.new()
	_moto_mm.transform_format = MultiMesh.TRANSFORM_3D
	_moto_mm.use_colors = true
	_moto_mm.use_custom_data = true
	InstanceBuffers.prepare(_moto_mm)
	_moto_mm.mesh = MotoModels.bike_mesh()
	_moto_mmi = _instance("Moto", _moto_mm, MotoModels.material())
	for n: Node in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		_drawn.append(n)
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is MultiMeshInstance3D:
			_drawn.append(n))


func _new_set(what: String, mesh: ArrayMesh, mat: Material, cap: int) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	var buf := PackedFloat32Array()
	buf.resize(cap * 16)
	_sets[what] = [mm, _instance(what.capitalize(), mm, mat), buf, 0]


func _instance(what: String, mm: MultiMesh, mat: Material) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = what
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	return mmi


func _process(dt: float) -> void:
	for s: Array in _sets.values():
		s[3] = 0
	_clubs()
	_life(dt)
	_walkers(dt)
	_motos()
	_crowds()
	for s: Array in _sets.values():
		var mm: MultiMesh = s[0]
		var mmi: MultiMeshInstance3D = s[1]
		mm.visible_instance_count = s[3]
		mmi.visible = s[3] > 0
		if s[3] == 0:
			continue
		var buf: PackedFloat32Array = s[2]
		InstanceBuffers.send(mm.get_rid(), buf)
		mm.custom_aabb = _bounds(buf, s[3], 16)


## The box of the drawn instances (a free slot has no size), with room for a figure around each.
static func _bounds(buf: PackedFloat32Array, n: int, stride: int) -> AABB:
	var box := AABB()
	var first := true
	for i in n:
		var o := i * stride
		if buf[o + 5] == 0.0:
			continue
		var at := Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
		box = AABB(at, Vector3.ZERO) if first else box.expand(at)
		first = false
	return box.grow(2.5)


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
			_put("runner" if run else "roadie", at, c["yaw"][j], c["shirt"][j], RiderModels.alpha(look) + (float(c["tr"][j]) if run else 0.0))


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
	life._ped_mmi.layers = 0
	if life._ped_mmi.visible:
		_figures("courier", life._ped_buf, life._ped_mm.visible_instance_count, dt, 0.5)
	life._sc_mm.mesh = PeopleModels.corn_scooter_mesh()
	life._sc_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_racer(dt)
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
		_guests.append(RiderModels.alpha(RiderModels.runner_look(key)) + fposmod(key * 0.618, 1.0) * 0.99)
		for k: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
			left[o + k] = 0.0
	return left


## Everyone pedestrians.gd draws: walking with a real stride, or standing, leaping and catching a fall.
func _walkers(dt: float) -> void:
	var walkers := _main.get("walkers") as Node
	if walkers == null or walkers._mmi == null:
		return
	walkers._mmi.layers = 0
	_figures("walker", walkers._buf, walkers._mm.instance_count, dt, 1.5)


## Splits `n` rows of `buf` into the set `what`, whose material walks or pedals, and `what`_poses, the
## game's own four shapes: one whose code (under his looks) is over `posed`, or who stands, goes to
## the second. Everyone keeps his slot in both (elsewhere without size), for the stride's phase is the slot's.
func _figures(what: String, buf: PackedFloat32Array, n: int, dt: float, posed: float) -> void:
	var poses := what + "_poses"
	if not _sets.has(what) or (_sets[what][0] as MultiMesh).instance_count < n:
		for key: String in [what, poses]:
			if _sets.has(key):
				(_sets[key][1] as Node).free()
		var courier := what == "courier"
		_new_set(what, PeopleModels.courier_mesh() if courier else PeopleModels.walker_mesh(), RiderModels.material(), n)
		_new_set(poses, PeopleModels.courier_poses_mesh() if courier else PeopleModels.poses_mesh(), Models.material(), n)
		var places := PackedVector3Array()
		places.resize(n)
		var stood := PackedFloat32Array()
		stood.resize(n)
		stood.fill(HALT)
		_still[what] = [places, stood]
	var was: PackedVector3Array = _still[what][0]
	var still: PackedFloat32Array = _still[what][1]
	var moving := buf.slice(0, n * 16)
	var rest := moving.duplicate()
	for i in n:
		var o := i * 16
		var at := Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
		var gone := at.distance_to(was[i])
		was[i] = at
		# A slot's new owner appears metres away: he has not walked there.
		still[i] = 0.0 if gone > 0.002 and gone < 1.5 else still[i] + dt
		var stands := still[i] >= HALT or fposmod(buf[o + 15], 16.0) > posed
		var hidden := moving if stands else rest
		for k: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
			hidden[o + k] = 0.0
	_still[what] = [was, still]
	_sets[what][2] = moving
	_sets[what][3] = n
	_sets[poses][2] = rest
	_sets[poses][3] = n


## The courier race's Pędzik (courier_race.gd), one MeshInstance3D.
func _racer(dt: float) -> void:
	var race := _main.get("courier_race") as Node
	if race == null or race._rider == null:
		return
	var rider: MeshInstance3D = race._rider
	_racer_still = _racer_still + dt if rider.position.distance_to(_racer_was) < 0.002 else 0.0
	_racer_was = rider.position
	var rides := _racer_still < HALT
	rider.mesh = PeopleModels.courier_mesh() if rides else PeopleModels.courier_poses_mesh()
	rider.material_override = RiderModels.material() if rides else Models.material()
	rider.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## The box people of every crowd, club, station and event (models.gd person_mesh()): round ones in
## the same MultiMesh, and a seat for those crowds.gd squashes to sit.
func _crowds() -> void:
	for i in range(_drawn.size() - 1, -1, -1):
		if not is_instance_valid(_drawn[i]):
			_drawn.remove_at(i)
			continue
		var mmi := _drawn[i]
		if mmi.multimesh == null or not _is_box_person(mmi.multimesh.mesh as ArrayMesh):
			continue
		mmi.multimesh.mesh = PeopleModels.person_mesh()
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var mat := mmi.material_override as ShaderMaterial
		if mat != null and mat.shader == RiderModels.SHADER:
			if not _seated.has(mat):
				_seated[mat] = PeopleModels.person_material(mat)
			mmi.material_override = _seated[mat]


## Each owner builds its own copy of person_mesh(): known by its size and its vertices.
func _is_box_person(mesh: ArrayMesh) -> bool:
	if mesh == null:
		return false
	if _box == null:
		_box = Models.person_mesh()
	var id := mesh.get_instance_id()
	if not _known.has(id):
		_known[id] = mesh.get_surface_count() == 1 and mesh.surface_get_array_len(0) == _box.surface_get_array_len(0) and mesh.get_aabb().is_equal_approx(_box.get_aabb())
	return _known[id]


## The mopeds and motorbikes in the traffic, their wheels turned by the way they made, and a crash's bike and rider.
func _motos() -> void:
	var traffic := _main.get("traffic") as Node
	if traffic == null or traffic._mm.size() <= Traffic.Kind.BIKE or traffic._mm[Traffic.Kind.BIKE] == null:
		return
	var theirs: MultiMesh = traffic._mm[Traffic.Kind.BIKE]
	if _moto_theirs == null:
		for mmi in _drawn:
			if is_instance_valid(mmi) and mmi.multimesh == theirs:
				_moto_theirs = mmi
		if _moto_theirs == null:
			return
	_moto_theirs.layers = 0
	var from: PackedFloat32Array = traffic._buf[Traffic.Kind.BIKE]
	var n: int = maxi(theirs.visible_instance_count, 0)
	if _moto_mm.instance_count < from.size() / 16:
		_moto_mm.instance_count = from.size() / 16
		_moto_buf.resize(_moto_mm.instance_count * 20)
		_moto_was.resize(_moto_mm.instance_count)
		_moto_turn.resize(_moto_mm.instance_count)
	for i in n:
		var o := i * 16
		var to := i * 20
		var at := Vector3(from[o + 3], from[o + 7], from[o + 11])
		var gone := at.distance_to(_moto_was[i])
		_moto_was[i] = at
		if gone < 3.0:  # further: the slot's next bike
			_moto_turn[i] = fposmod(_moto_turn[i] + gone / (TAU * float(WHEEL_R[int(absf(from[o + 15] + 0.5)) & 3])), 1.0)
		for k in 12:
			_moto_buf[to + k] = from[o + k]
		for k in 3:
			_moto_buf[to + 12 + k] = 1.0
		_moto_buf[to + 15] = _moto_turn[i]
		for k in 4:
			_moto_buf[to + 16 + k] = from[o + 12 + k]
	_moto_mm.visible_instance_count = n
	_moto_mmi.visible = n > 0 and _moto_theirs.visible
	if n > 0:
		InstanceBuffers.send(_moto_mm.get_rid(), _moto_buf)
		_moto_mm.custom_aabb = _bounds(_moto_buf, n, 20)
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
