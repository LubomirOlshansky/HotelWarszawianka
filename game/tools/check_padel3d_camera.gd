extends SceneTree
## The 3D padel camera against Costa's recorded matrices: drives follow_camera.gd with the recorded
## player and ball and compares where the court's anchors land on a 1440x810 screen (spec: 5 px).
## The recordings are local (build/padel3d-ref, not in git): without them only the invariants run.
##   godot --headless --path game --script res://tools/check_padel3d_camera.gd

const Follow := preload("res://scripts/padel3d/follow_camera.gd")
const SCREEN := Vector2(1440.0, 810.0)
const MAX_PX := 5.0
const ANCHORS: Array[Vector3] = [Vector3(-5, 0, -10), Vector3(5, 0, -10), Vector3(-5, 0, 6.95), Vector3(5, 0, 6.95),
		Vector3(0, 0, 6.95), Vector3(-5, 0, -6.95), Vector3(5, 0, -6.95), Vector3(-5, 0.92, 0), Vector3(5, 0.92, 0)]

var _bad: PackedStringArray = []


func _init() -> void:
	_rates()
	for file: Array in [["Follow-844", Follow.View.FOLLOW], ["Follow-1440", Follow.View.FOLLOW],
			["Broadcast-844", Follow.View.BROADCAST], ["Competitive-844", Follow.View.COMPETITIVE]]:
		_replay(file[0], file[1])
	for b in _bad:
		print("padel3d camera: FAIL ", b)
	if _bad.is_empty():
		print("padel3d camera: OK")
	quit(0 if _bad.is_empty() else 1)


## The same second of play at 30, 60 and 120 fps ends in the same place.
func _rates() -> void:
	var ends: Array[Vector3] = []
	for fps: int in [30, 60, 120]:
		var c := Follow.new()
		c.step(0.0, Vector3(-3, 0, 5), Vector3(0, 1, 0))
		for i in fps:
			c.step(1.0 / fps, Vector3(3, 0, 8), Vector3(2, 4, -3))
		ends.append(c.eye)
	if ends[0].distance_to(ends[2]) > 0.001 or ends[1].distance_to(ends[2]) > 0.001:
		_bad.append("the eye depends on the frame rate: %s" % [ends])


func _px(view: Transform3D, fov: float, p: Vector3) -> Vector2:
	var v := view.affine_inverse() * p
	var f := SCREEN.y * 0.5 / tan(deg_to_rad(fov) * 0.5)
	return SCREEN * 0.5 + Vector2(v.x, -v.y) * f / -v.z


func _replay(file: String, view: Follow.View) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../build/padel3d-ref/camera/%s.json" % file)
	if not FileAccess.file_exists(path):
		print("padel3d camera: SKIP %s (no local recording)" % file)
		return
	var log: Array = JSON.parse_string(FileAccess.get_file_as_string(path))["log"]
	var cam := Follow.new()
	cam.view = view
	var worst := 0.0
	var sum := 0.0
	var n := 0
	var last := -1.0
	for row: Dictionary in log:
		var t := float(row["t"]) / 1000.0
		var dt := t - last if last >= 0.0 else 0.0
		last = t
		var p: Array = row["players"][0]
		var b: Array = row["ball"]
		cam.step(dt, Vector3(p[0], 0, p[1]), Vector3(b[0], b[1], b[2]))
		var m: Array = row["m"]
		var ref := Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[4], m[5], m[6]), Vector3(m[8], m[9], m[10])), Vector3(m[12], m[13], m[14]))
		for a in ANCHORS:
			var d := _px(cam.transform(), cam.fov(), a).distance_to(_px(ref, float(row["fov"]), a))
			worst = maxf(worst, d)
			sum += d
			n += 1
	print("padel3d camera: %s %d frames, anchors off by %.2f px on average, %.2f px at worst" % [file, log.size(), sum / n, worst])
	if worst > MAX_PX:
		_bad.append("%s is %.2f px off (limit %.0f)" % [file, worst, MAX_PX])
