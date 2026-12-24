extends SceneTree
## The 3D padel camera. The view behind the player is our own: wherever they stand, their feet, both
## rivals' places and a ball on its way must be on a phone's screen, clear of the edges, and the rivals
## big enough to read. The two higher views are held to recorded matrices: follow_camera.gd is driven
## with the recorded player and ball, and the court's anchors must land within 5 px on 1440x810.
## The recordings are packed into tools/fixtures/padel3d_camera.json (tools/padel3d_fixtures.py
## makes it from the browser measurements); a missing fixture or recording fails the check.
##   godot --headless --path game --script res://tools/check_padel3d_camera.gd

const Court := preload("res://scripts/padel3d/court.gd")
const Show := preload("res://scripts/padel3d/show_camera.gd")
const Follow := preload("res://scripts/padel3d/follow_camera.gd")
const SCREEN := Vector2(1440.0, 810.0)
const MAX_PX := 5.0
## A phone, its safe edge, and how tall a rival by the back line must be on it.
const PHONE := Vector2(844.0, 390.0)
const EDGE := Vector2(8.0, 6.0)
const RIVAL_PX := 32.0
const FIXTURE := "res://tools/fixtures/padel3d_camera.json"
const ANCHORS: Array[Vector3] = [Vector3(-5, 0, -10), Vector3(5, 0, -10), Vector3(-5, 0, 6.95), Vector3(5, 0, 6.95),
		Vector3(0, 0, 6.95), Vector3(-5, 0, -6.95), Vector3(5, 0, -6.95), Vector3(-5, 0.92, 0), Vector3(5, 0.92, 0)]

var _bad: PackedStringArray = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_rates()
	_outside_replay()
	_follow()
	for file: Array in [["Broadcast-844", Follow.View.BROADCAST], ["Competitive-844", Follow.View.COMPETITIVE]]:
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
	var frame := court.get_node("SideFrame") as MeshInstance3D
	var both := frame.mesh
	for view in 2:
		show.cut()
		var eye := show.replay(view, 0.5, ball, 0.0).origin
		court.watch_from(eye)
		if not _frame_hits(frame, eye, ball):
			_bad.append("replay %d did not reproduce the side-post obstruction" % view)
		court.call("watch_from", eye, true)
		var sign_x := signf(eye.x)
		for batch: MeshInstance3D in court._side_batches:
			var bounds := batch.mesh.get_aabb()
			if (bounds.end.x if sign_x > 0.0 else -bounds.position.x) >= 0.0:
				_bad.append("replay %d must only draw the far %s" % [view, batch.name])
		if _frame_hits(frame, eye, ball):
			_bad.append("replay %d must clear only its near side" % view)
		if not court.get_node("NetFrame").is_visible_in_tree():
			_bad.append("replay %d hid the net" % view)
		var rear := show.replay(2, 0.5, ball, 0.0).origin
		court.watch_from(rear)
		if frame.mesh != both or court.get_node("BackPositiveZ").visible:
			_bad.append("rear replay did not restore both sides and clear its back wall")
	court.free()


func _frame_hits(frame: MeshInstance3D, eye: Vector3, ball: Vector3) -> bool:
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


## Everything a player has to see, from every place they can stand, at both ends.
func _follow() -> void:
	var smallest := INF
	for end: float in [1.0, -1.0]:
		for x: float in [-4.4, -2.0, 0.0, 2.0, 4.4]:
			for z: float in [1.0, 3.0, 6.0, 8.0, 9.6]:
				var cam := Follow.new()
				cam.end = end
				var me := Vector3(x, 0.0, z * end)
				for ball: Vector3 in [Vector3(-3.0, 1.0, -6.0 * end), Vector3(3.0, 5.5, 0.0), Vector3(x, 0.8, z * end)]:
					cam.cut()
					cam.step(0.0, me, ball)
					var view := cam.transform()
					var seen := {"your feet": me, "your head": me + Vector3.UP * 1.8, "the ball": ball,
						"the far left corner": Vector3(-5.0, 0.0, -9.5 * end), "the far right corner": Vector3(5.0, 0.0, -9.5 * end)}
					for what: String in seen:
						var at := _px(view, cam.fov(), seen[what], PHONE)
						if at.x < EDGE.x or at.x > PHONE.x - EDGE.x or at.y < EDGE.y or at.y > PHONE.y - EDGE.y:
							_bad.append("from (%.1f, %.1f) with the ball at %s, %s is at %s of %s" % [me.x, me.z, ball, what, at, PHONE])
					var rival := Vector3(0.0, 0.0, -6.0 * end)
					smallest = minf(smallest, _px(view, cam.fov(), rival, PHONE).y - _px(view, cam.fov(), rival + Vector3.UP * 1.8, PHONE).y)
	print("padel3d camera: a rival at the back is at least %.1f of %.0f px tall" % [smallest, PHONE.y])
	if smallest < RIVAL_PX:
		_bad.append("the rivals are too small (%.1f px, at least %.0f)" % [smallest, RIVAL_PX])


func _px(view: Transform3D, fov: float, p: Vector3, screen := SCREEN) -> Vector2:
	var v := view.affine_inverse() * p
	var f := screen.y * 0.5 / tan(deg_to_rad(fov) * 0.5)
	return screen * 0.5 + Vector2(v.x, -v.y) * f / -v.z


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
