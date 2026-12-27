extends RefCounted
## The thin parts of a street set built for the view from behind the car, in pieces of their own, so that each quality level
## draws them only as near as its picture can show them (tiers.gd `lens_fine`).
##
## A race street is mostly boxes and pixel letters, and on the Koszyki lap 60 % of its triangles have a side under THIN: window
## bars, rims, railings, the pixels of a sign. At 70 m that side is one row of the High picture, so past there they cost a
## phone its triangles and give a flicker. While a set is built between `begin` and `end`, the box and letter builders
## (props.gd `obox`, pixel_font.gd `add_quads`, course_rail.gd and street_parts.gd `quad`) put such faces into the mesh of the CELL m square they stand
## in instead of the stretch's own; `end` hands those meshes back. Only for tools named with `split`: what is built round its
## own origin (a mast that falls over, a car) must stay whole.

## A face with a side shorter than this (m) is thin.
const THIN := 0.14
## The squares' side (m): small enough that a cell's middle says how far it is, few enough to draw.
const CELL := 48.0

## The tools whose thin faces go into the cells. Written and read on the main thread only (`splits`).
static var tools: Dictionary[SurfaceTool, bool] = {}
## A set is being built: outside of that this is all the builders ask.
static var _open := false
static var _cells: Dictionary[Vector2i, SurfaceTool] = {}


static func begin() -> void:
	_open = true
	_clear()


static func _clear() -> void:
	tools.clear()
	_cells.clear()


## `st`'s thin faces go into the cells from now on. Its vertices are places on the map.
static func split(st: SurfaceTool) -> SurfaceTool:
	tools[st] = true
	return st


## `st`'s thin faces stay with it again, till the next `split`: for a thing that must not lose a part before the rest of it.
static func keep(st: SurfaceTool) -> void:
	tools.erase(st)


## Whether `st`'s thin faces go into the cells. The builders that ask also run on the thread that streams the city's sectors
## (sector_streamer.gd), and that one must not look into `tools` while a set is adding to it; its tools are never named here.
static func splits(st: SurfaceTool) -> bool:
	return _open and OS.get_thread_caller_id() == OS.get_main_thread_id() and tools.has(st)


## The tool for a thin face at `at`.
static func cell(at: Vector3) -> SurfaceTool:
	var k := Vector2i((Vector2(at.x, at.z) / CELL).floor())
	if not _cells.has(k):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_cells[k] = st
	return _cells[k]


## The cells' tools; the builders draw as ever again.
static func end() -> Array[SurfaceTool]:
	var out: Array[SurfaceTool] = []
	out.assign(_cells.values())
	_open = false
	_clear()
	return out


## Lets the faces of each of `list` share their corners: a third fewer vertices for the phone, the same picture. On the
## worker threads, which touch only the tools' own arrays; the caller waits.
static func share_corners(list: Array[SurfaceTool]) -> void:
	if list.is_empty():
		return
	var job := WorkerThreadPool.add_group_task(func(i: int) -> void: list[i].index(), list.size(), -1, true, "race set corners")
	WorkerThreadPool.wait_for_group_task_completion(job)
