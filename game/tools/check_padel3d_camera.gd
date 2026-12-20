extends SceneTree
## The 3D padel camera against Costa's recorded matrices: drives follow_camera.gd with the recorded
## player and ball and compares where the court's anchors land on a 1440x810 screen (spec: 5 px).
## The recordings are packed into tools/fixtures/padel3d_camera.json (tools/padel3d_fixtures.py
## makes it from the browser measurements); a missing fixture or recording fails the check.
##   godot --headless --path game --script res://tools/check_padel3d_camera.gd

const Court := preload("res://scripts/padel3d/court.gd")
const Show := preload("res://scripts/padel3d/show_camera.gd")
const Follow := preload("res://scripts/padel3d/follow_camera.gd")
const SCREEN := Vector2(1440.0, 810.0)
const MAX_PX := 5.0
const FIXTURE := "res://tools/fixtures/padel3d_camera.json"
const ANCHORS: Array[Vector3] = [Vector3(-5, 0, -10), Vector3(5, 0, -10), Vector3(-5, 0, 6.95), Vector3(5, 0, 6.95),
		Vector3(0, 0, 6.95), Vector3(-5, 0, -6.95), Vector3(5, 0, -6.95), Vector3(-5, 0.92, 0), Vector3(5, 0.92, 0)]

var _bad: PackedStringArray = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_rates()
	_outside_replay()
	for file: Array in [["Follow-844", Follow.View.FOLLOW], ["Follow-1440", Follow.View.FOLLOW],
			["Broadcast-844", Follow.View.BROADCAST], ["Competitive-844", Follow.View.COMPETITIVE]]:
		_replay(file[0], file[1])
	for b in _bad:
		print("padel3d camera: FAIL ", b)
	if _bad.is_empty():
		print("padel3d camera: OK")
	quit(0 if _bad.is_empty() else 1)


## A mirrored camera-to-ball ray goes through the frame post at |x| 5.04, z 2.
func _outside_replay() -> void:
	var court := Court.new()
	root.add_child(court)
	var show := Show.new()
	var ball := Vector3(0.0, 1.0, 1.348)
	for view in 2:
		var near_side := court.get_node_or_null("SidePositiveX" if view == 0 else "SideNegativeX") as Node3D
		var far_side := court.get_node_or_null("SideNegativeX" if view == 0 else "SidePositiveX") as Node3D
		if near_side == null or far_side == null:
			_bad.append("replay %d needs an independently hideable assembly on both sides" % view)
			continue
		show.cut()
		var eye := show.replay(view, 0.5, ball, 0.0).origin
		court.watch_from(eye)
		if not _frame_hits(near_side, eye, ball):
			_bad.append("replay %d did not reproduce the side-post obstruction" % view)
		court.call("watch_from", eye, true)
		if _frame_hits(near_side, eye, ball) or near_side.visible or not far_side.visible:
			_bad.append("replay %d must clear only its near side" % view)
		if not court.get_node("NetFrame").is_visible_in_tree():
			_bad.append("replay %d hid the net" % view)
		var rear := show.replay(2, 0.5, ball, 0.0).origin
		court.watch_from(rear)
		if not near_side.visible or not far_side.visible or court.get_node("BackPositiveZ").visible:
			_bad.append("rear replay did not restore both sides and clear its back wall")
	court.free()


func _frame_hits(side: Node3D, eye: Vector3, ball: Vector3) -> bool:
	var frame := side.get_node("Frame") as MeshInstance3D
	if not frame.is_visible_in_tree():
		return false
	var faces := frame.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(frame.to_local(eye), frame.to_local(ball),
				faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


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
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) if FileAccess.file_exists(FIXTURE) else null
	if not data is Dictionary or not (data as Dictionary).has(file) or ((data as Dictionary)[file] as Array).size() < 100:
		_bad.append("no camera recording %s in %s" % [file, FIXTURE])
		return
	var log: Array = data[file]
	var cam := Follow.new()
	cam.view = view
	var worst := 0.0
	var sum := 0.0
	var n := 0
	var last := -1.0
	for row: Array in log:
		var t := float(row[0]) / 1000.0
		var dt := t - last if last >= 0.0 else 0.0
		last = t
		cam.step(dt, Vector3(row[1], 0, row[2]), Vector3(row[3], row[4], row[5]))
		if row.size() < 19:
			continue
		var ref := Transform3D(Basis(Vector3(row[6], row[7], row[8]), Vector3(row[9], row[10], row[11]), Vector3(row[12], row[13], row[14])), Vector3(row[15], row[16], row[17]))
		for a in ANCHORS:
			var d := _px(cam.transform(), cam.fov(), a).distance_to(_px(ref, float(row[18]), a))
			worst = maxf(worst, d)
			sum += d
			n += 1
	if n < 100:
		_bad.append("%s compared only %d anchors" % [file, n])
		return
	print("padel3d camera: %s %d frames, anchors off by %.2f px on average, %.2f px at worst" % [file, log.size(), sum / n, worst])
	if worst > MAX_PX:
		_bad.append("%s is %.2f px off (limit %.0f)" % [file, worst, MAX_PX])
