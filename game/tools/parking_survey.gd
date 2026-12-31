extends SceneTree
## Drives every place of data/parking_moves.json through the built city (the prebuilt sectors) and
## writes tools/parking_blocked.json: the places where the car's body meets something solid that the
## map data alone does not show (a landmark's own wall, a kiosk), or the ground under it steps.
## `python3 -I tools/parking_moves.py` then leaves them out. Run both after a map or landmark change
## that `parking_moves.py --check` or a drive complains about; `--check` only reports (exit 1).
##   godot --headless --path game --script res://tools/parking_survey.gd [-- --check]

const LaneGraph := preload("res://scripts/lane_graph.gd")
const ParkingMoves := preload("res://scripts/parking_moves.gd")
const Streamer := preload("res://scripts/sector_streamer.gd")
const OUT := "../tools/parking_blocked.json"
## The body tried, a little inside the real one and clear of a kerb; and the steepest ground.
const BODY := Vector3(1.7, 1.0, 4.5)
const CLEAR := 0.45
const STEEPEST := 0.2
const LANE_STEP := 0.12

var _frames := 0
var _map: Node3D
var _graph: LaneGraph


func _initialize() -> void:
	_map = Streamer.open_whole(root, true)
	_graph = LaneGraph.new(_map.data["graph"], _map)


func _physics_process(_dt: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false
	var moves := ParkingMoves.new()
	moves.map = _map
	moves.graph = _graph
	var space := _map.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = BODY
	query.shape = box
	var rows: Array = (JSON.parse_string(FileAccess.get_file_as_string(ParkingMoves.DATA)) as Dictionary)["moves"]
	var found: Array[String] = []
	var why := {}
	for row: Dictionary in rows:
		var reason := _try(moves, row, space, query)
		if reason.is_empty():
			continue
		var kind := reason.get_slice(" at ", 0)
		why[kind] = int(why.get(kind, 0)) + 1
		var v: Array = row["v"]
		found.append("[%d, %d, \"%s\"]" % [roundi(v[v.size() - 3]), roundi(v[v.size() - 2]), reason])
	moves.free()
	print("parking_survey: %d of %d places blocked in the built city: %s" % [found.size(), rows.size(), why])
	if "--check" in OS.get_cmdline_user_args():
		for f in found.slice(0, 20):
			print("  ", f)
		print("parking_survey: %s" % ("OK" if found.is_empty() else "FAILED"))
		quit(0 if found.is_empty() else 1)
		return true
	# The places it left out before stay out: they are not in the list any more, so not tried again.
	var path := ProjectSettings.globalize_path("res://").path_join(OUT)
	if FileAccess.file_exists(path):
		for b: Array in (JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary)["blocked"]:
			found.append("[%d, %d, \"%s\"]" % [b[0], b[1], b[2]])
	found.sort()
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{\"about\": \"Made by game/tools/parking_survey.gd: where a path of tools/parking_moves.py ends (x, z) and what blocks it in the built city.\", \"blocked\": [\n%s\n]}\n" % ",\n".join(found))
	quit(0)
	return true


func _try(moves: ParkingMoves, row: Dictionary, space: PhysicsDirectSpaceState3D, query: PhysicsShapeQueryParameters3D) -> String:
	var m := ParkingMoves.Mover.new()
	m.d = ParkingMoves.Traffic.Driver.new()
	m.d.length = 4.6
	m.path = ParkingMoves.trace(row["v"])
	m.ys = moves.heights(row, m.path)
	for k in range(1, m.ys.size()):
		if absf(m.ys[k] - m.ys[k - 1]) > STEEPEST:
			return "ground steps %.2f at %d m" % [m.ys[k] - m.ys[k - 1], k]
	var end := float(row["n"])
	var last := moves.pose(m, end)
	var lane := _graph.height(int(row["e"]), minf(float(row["s"]) + 1.3, _graph.e_len[int(row["e"])]))
	if absf(last.origin.y - lane) > LANE_STEP:
		return "lane height %.2f off at the end" % (last.origin.y - lane)
	var at := 0.0
	while at <= end:
		var pose := moves.pose(m, at)
		pose.origin.y += CLEAR + BODY.y * 0.5
		query.transform = pose
		for hit in space.intersect_shape(query, 4):
			var body: Object = hit["collider"]
			return "%s at %.0f m" % [body.get_meta(&"solid", body.get("name")), at]
		at += 0.5
	return ""
