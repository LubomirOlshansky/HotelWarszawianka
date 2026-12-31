extends Node
## The street critic's walk round a race course (F 2026-12-24, "a critic of how these streets look"): the car is
## put down every STEP metres of the lap, alone, and the race's own camera takes a picture ahead and to each
## side. tools/race_street.py runs it and lays the pictures beside Street View of the same metre. Test runs
## only: `--closed-race=go:course:ID:walk:STEP[,FROM,TO]` with `--out=DIR`; the game quits after the last one.

const Course := preload("res://scripts/closed_course.gd")
## Degrees off the way driven, and the word each picture's name ends with.
const LOOKS := {"ahead": 0.0, "left": 62.0, "right": -62.0}
## Frames for the camera to come to rest, and for the near fronts to be drawn, before a picture.
const SETTLE := 40

var step := 20.0
var from := 0.0
var to := INF
var dir := "user://"
## Where the camera looks now (degrees), read by closed_race.gd `_look`.
var look := 0.0

## Where each picture was taken: [metre, x, z, the way driven in degrees], written to walk.json.
var places := []

var _course: Course
var _put: Callable
var _at := 0.0
var _k := 0
var _wait := 0


## `row`: "STEP[,FROM,TO]"; `put` stands the car at a pose.
func start(course: Course, row: String, put: Callable, out: String) -> void:
	var n := row.split(",")
	step = maxf(float(n[0]), 2.0)
	from = float(n[1]) if n.size() > 1 else 0.0
	to = minf(float(n[2]) if n.size() > 2 else INF, course.length - 1.0)
	dir = out
	_course = course
	_put = put
	_at = from
	_stand()


func _stand() -> void:
	var pose := _course.pose(_course.spot(_at))
	if _k == 0:
		_put.call(pose)
	look = rad_to_deg(pose.basis.get_euler().y) + float(LOOKS.values()[_k])
	_wait = SETTLE
	if _k == 0:
		places.append([roundi(_at), snappedf(pose.origin.x, 0.1), snappedf(pose.origin.z, 0.1), snappedf(look, 0.1)])


func _process(_dt: float) -> void:
	if _course == null:
		return
	_wait -= 1
	# Nothing is drawn while the camera settles: a software renderer takes most of a second for a frame.
	RenderingServer.render_loop_enabled = _wait < 3
	if _wait > 0:
		return
	var key: String = LOOKS.keys()[_k]
	get_viewport().get_texture().get_image().save_png("%s/%04d_%s.png" % [dir, roundi(_at), key])
	_k = (_k + 1) % LOOKS.size()
	if _k == 0:
		_at += step
		if _at > to:
			print("race walk: done, %.0f to %.0f m" % [from, to])
			RenderingServer.render_loop_enabled = true
			FileAccess.open(dir + "/walk.json", FileAccess.WRITE).store_string(JSON.stringify(places))
			_course = null
			get_tree().quit()
			return
	_stand()
