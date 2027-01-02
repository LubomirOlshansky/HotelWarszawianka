extends Node
## Swaps the city's figure meshes and stride material in place. The worker builds the geometry
## and the main thread commits one mesh per frame, including during loading.

const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")

const MOVING := ["runner", "roadie", "city", "roller"]
const PEOPLE := ["walker", "person", "bench"]
## Their owners place them at the bare ground's height, but the drawn road and cycle path lie up to
## map_builder.gd Y_MARK (0.08) over it: without this lift thin tyres end in the asphalt.
const ON_WHEELS := ["courier", "corn", "roadie", "city"]
const SURFACE := 0.07

enum Detail { BOX, LITE, FULL }

## The race's single courier uses the same state mesh as the street couriers.
var courier: MeshInstance3D
var people := true

var _ready_made: Dictionary = {}
var _task := -1
var _fresh: Array[MultiMeshInstance3D] = []
## Instance ID to its original mesh and material, for switching back to boxes.
var _drawn: Dictionary = {}
var _courier_box: Mesh
var _riders := Detail.BOX
var _people_fine := false
var _load_level := -1
var _model := OS.get_model_name()


## Both jointed meshes understand the looks written in the instance's alpha.
static func is_fine(mm: MultiMesh) -> bool:
	return mm != null and mm.mesh != null and mm.mesh.has_meta("fine")


## Start under the loading screen so the first street frame can use the finished meshes. `m` is main.gd.
static func start_loading(m: Node, world: Node3D) -> Node:
	var detail: Node = new()
	detail.courier = m.jobs.courier._rider if m.jobs != null and not m.flags.film_riders else null
	detail.people = m.flags.life_flag != 0 and m.notes != null and m.notes.ready_ok
	detail._load_level = Tiers.drawn(m.quality_choice, m.auto_quality)
	detail._model = m.model_name
	detail.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(detail)
	return detail


func finish_loading() -> void:
	_load_level = Tiers.level
	while not _settled(_load_level):
		await get_tree().process_frame
	_load_level = -1
	process_mode = Node.PROCESS_MODE_INHERIT


func _ready() -> void:
	name = "FigureDetail"
	if courier != null:
		_courier_box = courier.mesh
	for n: Node in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		_fresh.append(n)
	get_tree().node_added.connect(_on_node)


func _on_node(n: Node) -> void:
	if n is MultiMeshInstance3D:
		_fresh.append(n)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_node)
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)


static func _rider_detail(quality: int, fine: bool) -> Detail:
	if not Tiers.draws_riders(quality):
		return Detail.BOX
	return Detail.FULL if fine else Detail.LITE


func _settled(quality: int) -> bool:
	var fine := Tiers.draws_fine_people(quality, _model)
	return _riders == _rider_detail(quality, fine) and _people_fine == (fine and people) and _fresh.is_empty()


func _process(_dt: float) -> void:
	var quality := _load_level if _load_level >= 0 else Tiers.level
	var fine := Tiers.draws_fine_people(quality, _model)
	var riders := _rider_detail(quality, fine)
	var people_fine := fine and people
	if _task >= 0 or not _ready_made.is_empty():
		_commit_ready()
	if (riders != _riders or people_fine != _people_fine) and _prepare(riders, people_fine):
		_riders = riders
		_people_fine = people_fine
		for id: int in _drawn.keys():
			var mmi := instance_from_id(id) as MultiMeshInstance3D
			if is_instance_valid(mmi):
				_fresh.append(mmi)
			else:
				_drawn.erase(id)
		if is_instance_valid(courier):
			courier.mesh = _courier_box if riders == Detail.BOX else RiderModels.cached("courier", riders == Detail.LITE)
	if not _fresh.is_empty():
		_dress()


## Take one finished mesh a frame, even if the player has already changed levels again.
func _commit_ready() -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	for key: String in _ready_made:
		var item: Array = _ready_made[key]
		if not RiderModels.has(key, item[1]):
			RiderModels.keep(key, item[0], item[1])
		_ready_made.erase(key)
		return


## Keep drawing the previous set until all the meshes for the requested level are ready.
func _prepare(riders: Detail, people_fine: bool) -> bool:
	var lite := riders == Detail.LITE
	var all := figures(lite)
	var missing: Dictionary = {}
	for what: String in all:
		var pedestrian := what in PEOPLE
		if (not people_fine if pedestrian else riders == Detail.BOX):
			continue
		var small := lite and not pedestrian
		if not RiderModels.has(what, small):
			missing[what] = [all[what], small]
	if missing.is_empty():
		return true
	if _task < 0 and _ready_made.is_empty():
		_task = WorkerThreadPool.add_task(_work.bind(missing), false, "figures")
	return false


func _work(missing: Dictionary) -> void:
	for what: String in missing:
		var item: Array = missing[what]
		var build: Callable = item[0]
		var triangles := Models.family_tool(build.call(), 0.0 if what == "person" else Models.MORPH)
		_ready_made[what] = [triangles, item[1]]


## Both levels use the same pose builders so an alpha code keeps its meaning.
static func figures(lite := false) -> Dictionary:
	var all := {"walker": PeopleModels.walker_shapes, "person": PeopleModels.person_shapes, "bench": PeopleModels.bench_shapes, "courier": PeopleModels.courier_shapes.bind(lite),
		"corn": PeopleModels.corn_shapes.bind(lite), "runner": RiderModels.keys.bind(RiderModels._runner, lite), "roadie": RiderModels.keys.bind(RiderModels._roadie, lite),
		"city": RiderModels.keys.bind(RiderModels._city, lite), "roller": RiderModels.keys.bind(RiderModels._roller, lite),
		"moto": MotoModels.bike_shapes.bind(true, lite), "bare_moto": MotoModels.bike_shapes.bind(false, lite), "thrown": MotoModels.rider_shapes.bind(lite)}
	if lite:
		for what: String in ON_WHEELS:
			all[what] = _lifted.bind(all[what])
	return all


static func _lifted(build: Callable) -> Array:
	var shapes: Array = build.call()
	for s: Models.Shape in shapes:
		for k in s.pos.size():
			s.pos[k].y += SURFACE
	return shapes



func _dress() -> void:
	for mmi: MultiMeshInstance3D in _fresh:
		if not is_instance_valid(mmi) or not mmi.is_inside_tree():
			continue
		var mm := mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var what := str(mm.mesh.get_meta("figure", ""))
		var id := mmi.get_instance_id()
		if what.is_empty():
			continue
		if not _drawn.has(id):
			# Reels and scripted closeups can install their own jointed meshes.
			if is_fine(mm):
				continue
			_drawn[id] = [mm.mesh, mmi.material_override]
		var mode := _riders
		if what in PEOPLE:
			mode = Detail.FULL if _people_fine else Detail.BOX
		var mesh := RiderModels.cached(what, mode == Detail.LITE) if mode != Detail.BOX else null
		var box: Array = _drawn[id]
		var wanted: Mesh = mesh if mesh != null else box[0]
		var material: Material = RiderModels.material() if mesh != null and what in MOVING else box[1]
		if mm.mesh != wanted:
			mm.mesh = wanted
		if mmi.material_override != material:
			mmi.material_override = material
	_fresh.clear()
