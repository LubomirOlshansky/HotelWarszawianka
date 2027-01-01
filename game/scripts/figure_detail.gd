extends Node
## The people, bikes, scooters and mopeds by the quality level (F 2026-12-23: detailed, but low-poly and
## the same in the reels as in the game): from Ultra up, and on High on the newer iPhones (tiers.gd
## `draws_fine_people`), every MultiMesh that draws one of models.gd `figure`'s light meshes draws the
## figure of that name from rider_models.gd, people_models.gd or moto_models.gd instead; below that the
## light mesh comes back. Only the mesh and, for those who run or pedal, the material change: no draw
## call, node or per-instance work is added, and whoever fills the MultiMesh goes on as before.
##
## The figures are worked out on a worker thread and reach the renderer one a frame. city_life.gd makes
## the one node of the game.

const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")

## Those whose four shapes are a stride or a pedal stroke (rider_models.gd `material`).
const MOVING := ["runner", "roadie", "city", "roller"]

## Figure name -> its triangles, from the worker, until `_process` has made the mesh.
var _ready_made := {}
var _task := -1
## Every MultiMeshInstance3D in the tree that may draw a figure, and what each drew before: [mesh, material].
var _drawn: Array[MultiMeshInstance3D] = []
var _fresh: Array[MultiMeshInstance3D] = []
var _light := {}
var _fine := false
static var _live: Node
## The phone's model id: High draws these on some phones only (tiers.gd draws_fine_people).
var _model := OS.get_model_name()


## Draws `mm` the detailed figure now? Its owner then writes the looks only that one has.
static func is_fine(mm: MultiMesh) -> bool:
	return mm != null and mm.mesh != null and mm.mesh.has_meta("fine")


## Look at `mmi` again: its owner has just put a light mesh back (traffic.gd, when the street lens goes).
static func look_again(mmi: MultiMeshInstance3D) -> void:
	if is_instance_valid(_live):
		_live._drawn.erase(mmi)
		_live._fresh.append(mmi)


func _ready() -> void:
	name = "FigureDetail"
	_live = self
	for n: Node in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		_fresh.append(n)
	get_tree().node_added.connect(_on_node)


func _on_node(n: Node) -> void:
	if n is MultiMeshInstance3D:
		_fresh.append(n)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_node)
	_finish()


func _finish() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _process(_dt: float) -> void:
	var fine := Tiers.draws_fine_people(Tiers.level, _model)
	if fine and not _fine and not _made():
		return
	if fine != _fine:
		_fine = fine
		_fresh.append_array(_drawn)
		_drawn.clear()
	if not _fresh.is_empty():
		_dress()


## Whether every figure is built; starts the work and takes one finished mesh a frame.
func _made() -> bool:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return false
		_finish()
	for what: String in _ready_made:
		RiderModels.keep(what, _ready_made[what]).set_meta("fine", true)
		_ready_made.erase(what)
		return false
	return _start()


## The figures nobody has built yet go to the worker; true when there are none.
func _start() -> bool:
	var missing := {}
	var all := figures()
	for what: String in all:
		if RiderModels.has(what):
			RiderModels.mesh(what, all[what]).set_meta("fine", true)
		else:
			missing[what] = all[what]
	if missing.is_empty():
		return true
	_task = WorkerThreadPool.add_task(_work.bind(missing), false, "figures")
	return false


func _work(missing: Dictionary) -> void:
	for what: String in missing:
		_ready_made[what] = Models.family_tool((missing[what] as Callable).call(), 0.0 if what == "person" else Models.MORPH)


## Figure name -> what gives its shapes (nothing shared is touched: they run on the worker).
static func figures() -> Dictionary:
	return {"walker": PeopleModels.walker_shapes, "person": PeopleModels.person_shapes, "courier": PeopleModels.courier_shapes,
			"corn": PeopleModels.corn_shapes, "runner": RiderModels.keys.bind(RiderModels._runner), "roadie": RiderModels.keys.bind(RiderModels._roadie),
			"city": RiderModels.keys.bind(RiderModels._city), "roller": RiderModels.keys.bind(RiderModels._roller),
			"moto": MotoModels.bike_shapes.bind(true), "bare_moto": MotoModels.bike_shapes.bind(false), "thrown": MotoModels.rider_shapes}


func _dress() -> void:
	var all := figures()
	for mmi in _fresh:
		if not is_instance_valid(mmi) or not mmi.is_inside_tree():
			continue
		var mm := mmi.multimesh
		if mm == null or mm.mesh == null:
			continue
		var what := str(mm.mesh.get_meta("figure", ""))
		if what == "" or not all.has(what):
			continue
		_drawn.append(mmi)
		var id := mmi.get_instance_id()
		if _fine and not mm.mesh.has_meta("fine"):
			_light[id] = [mm.mesh, mmi.material_override]
			mm.mesh = RiderModels.mesh(what, all[what])
			if what in MOVING:
				mmi.material_override = RiderModels.material()
		elif not _fine and _light.has(id):
			mm.mesh = _light[id][0]
			mmi.material_override = _light[id][1]
			_light.erase(id)
	_fresh.clear()
