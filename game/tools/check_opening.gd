extends SceneTree
## The first launch's landing and every launch's fly-in (camera_shots.gd, docs/design/first-scene.md), without the map: a real
## CameraShots with its Phantom Camera host flies to a car at the guide's start (First10.START, the follow camera at -30°,
## 80 m) at 60 frames a second. It checks that:
## - the move is light (F 2026-12-26: the 12 s flight over the Palace ate weak phones): 2 to 4 s, never a view wider than
##   MAX_VIEW m, and the first view already shows the car;
## - it ends exactly on the follow view (no cut at the hand-over), the way there is smooth and the zoom only goes one way;
## - the landing's words come and go inside it; the plain fly-in has none;
## - a tap brings the car within SKIP_TIME, and `ended` comes once either way, with the landing's name;
## - the streamer is asked for the landing's first view only when the opening is due;
## - the last line fits the news: it answers its item only for a player who heard that one, and both languages have the words.
##   godot --headless --path game --script res://tools/check_opening.gd

const Shots := preload("res://scripts/camera_shots.gd")
const First10 := preload("res://scripts/first10.gd")
const OpeningAudio := preload("res://scripts/opening_audio.gd")
const FPS := 60.0
const FOLLOW := 80.0
const MAX_VIEW := 110.0
## A frame at the middle of the move: the view's centre (m) and its size (a share) change by no more.
const MAX_STEP := 1.0
const MAX_ZOOM := 0.03

var _problems := 0
var _ended: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_expect(Shots.FLY_SIZE <= MAX_VIEW, "the fly-in starts from a %.0f m view, wider than %.0f" % [Shots.FLY_SIZE, MAX_VIEW])
	for s: float in [Shots.OPEN_TIME, Shots.FLY_TIME]:
		_expect(s >= 2.0 and s <= 4.0, "the move takes %.1f s, not 2 to 4" % s)
	await _fly(true, false)
	await _fly(false, false)
	await _fly(true, true)
	_line()
	print("opening: OK (%.1f s from a %.0f m view)" % [Shots.OPEN_TIME, Shots.FLY_SIZE] if _problems == 0 else "opening: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


func _fly(first_launch: bool, skipped: bool) -> void:
	var label := ("the landing" if first_launch else "the fly-in") + (", skipped" if skipped else "")
	var world := Node3D.new()
	root.add_child(world)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(cam)
	var shots := Shots.new()
	world.add_child(shots)
	shots.setup(cam, world)
	_ended.clear()
	shots.ended.connect(func(what: String) -> void: _ended.append(what))
	await process_frame
	await process_frame
	var car := Vector3(First10.START.x, 2.0, First10.START.y)
	var heading := deg_to_rad(First10.START_HEADING)
	var ahead := -Basis(Vector3.UP, heading).z
	var basis := Basis.from_euler(Vector3(deg_to_rad(-30.0), heading, 0.0))
	var home := Transform3D(basis, car + basis.z * Shots._distance(FOLLOW))
	if first_launch:
		shots.opening(car, ahead, First10.START_HEADING, -30.0, FOLLOW, PackedStringArray(["Śródmieście", "the centre"]))
	else:
		shots.fly_in(car, ahead, First10.START_HEADING, -30.0, FOLLOW)
	var frames := 0
	var seen := 0.0
	var words := 0.0
	var prev := {}
	while _ended.is_empty() and frames < 600:
		shots.frame(home, FOLLOW, 1.0 / FPS)
		if shots._pending.is_valid():
			continue  # the host finds its views first
		frames += 1
		seen = maxf(seen, cam.size)
		if shots._caption_box != null:
			words = maxf(words, shots._caption_box.modulate.a)
		if prev.is_empty():
			var side := (car - cam.global_position)
			_expect(absf(side.dot(cam.global_basis.y)) < cam.size * 0.5, "%s: the car is not in the first view" % label)
		elif not skipped:
			_expect((cam.global_position - (prev["at"] as Vector3)).length() < MAX_STEP + absf(cam.size - float(prev["size"])) * 6.0,
					"%s: frame %d jumps %.1f m" % [label, frames, (cam.global_position - (prev["at"] as Vector3)).length()])
			_expect(absf(log(cam.size / float(prev["size"]))) < MAX_ZOOM and cam.size <= float(prev["size"]) + 0.001,
					"%s: frame %d zooms from %.2f to %.2f m" % [label, frames, prev["size"], cam.size])
		prev = {"at": cam.global_position, "size": cam.size}
		if skipped and frames == int((Shots.SKIP_GRACE + 0.2) * FPS):
			shots.skip()
	var took := frames / FPS
	var want := Shots.SKIP_GRACE + 0.2 + Shots.SKIP_TIME if skipped else (Shots.OPEN_TIME if first_launch else Shots.FLY_TIME)
	_expect(absf(took - want) < 0.1, "%s: %.2f s, not %.2f" % [label, took, want])
	_expect(_ended.size() == 1 and _ended[0] == ("opening" if first_launch else "fly-in"), "%s: ended said %s" % [label, _ended])
	_expect(cam.global_position.distance_to(home.origin) < 0.05 and absf(cam.size - FOLLOW) < 0.05,
			"%s: it ends %.2f m and %.2f m of view off the follow camera" % [label, cam.global_position.distance_to(home.origin), cam.size - FOLLOW])
	_expect(seen <= MAX_VIEW, "%s: the view grows to %.0f m" % [label, seen])
	_expect((words > 0.99) == (first_launch and not skipped) or skipped, "%s: the words reach %.2f" % [label, words])
	_expect(shots._caption_box == null, "%s: the words stay after the landing" % label)
	print("opening: %s: %.2f s, widest view %.0f m" % [label, took, seen])
	world.free()


func _line() -> void:
	var row := OpeningAudio.landing()
	_expect(row.has("after") and row["id"] != row["alone"], "the data file has no last line")
	for key: String in ["words", "words_alone"]:
		_expect((row.get(key, []) as Array).size() == 2, "the last line's %s are not in two languages" % key)
	var id: String = str(row.get("after", ""))
	_expect(not OpeningAudio.heard([]), "a new game without news is told about the small red car")
	_expect(not OpeningAudio.heard([{"id": "other", "how": "watched", "ms": 9000}, {"id": id, "how": "skipped", "ms": 400}]), "a skipped item counts as heard")
	_expect(OpeningAudio.heard([{"id": id, "how": "watched", "ms": 6000}]) and OpeningAudio.heard([{"id": id, "how": "start", "ms": 4000}]), "a heard item does not count")
	_expect(OpeningAudio.line_file(true, "pl") != OpeningAudio.line_file(false, "pl"), "both last lines are the same recording")


func _expect(ok: bool, why: String) -> void:
	if not ok:
		_problems += 1
		print("opening: " + why)
