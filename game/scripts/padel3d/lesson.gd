## The first-time lesson: on the practice court the ball machine feeds, and the player learns one
## control at a time (move, hit on time, swipe to aim, a faster swipe for power, the lob, the drop
## shot). Each step ends on what the player did, read from their own shots; Skip ends it at any time.
## match3d.gd runs it as the practice mode &"lesson" and match_hud.gd draws its card and the finger.
extends RefCounted

const Stroke := preload("res://scripts/padel3d/stroke.gd")

## key: the words' key (lesson_<key>_touch, _keys, _pad); need: how many times it must be done.
const STEPS: Array[Dictionary] = [
	{"key": "aim", "need": 2},
	{"key": "hit", "need": 2},
	{"key": "power", "need": 1},
	{"key": "move", "need": 1},
	{"key": "lob", "need": 1},
	{"key": "drop", "need": 1},
]
## The short lessons before a match, the swipe first: it is what F missed on the phone (2026-12-21), and
## the players run by themselves anyway. The full one is under How to play.
const COURSES: Dictionary = {&"full": ["aim", "hit", "power", "move", "lob", "drop"],
	&"first": ["aim", "hit", "power"], &"swipe": ["aim"]}
## A short lesson lets the player go after this many seconds, done or not.
const LONGEST: Dictionary = {&"full": INF, &"first": 20.0, &"swipe": 10.0}
## Metres walked with the stick before the first step counts.
const WALK := 2.5
## A shot aimed this far to a side counts for the aim step, and this much power for the power step.
const SIDE := 0.35
const STRONG := 0.85
## The timing step also ends after this many shots of any kind.
const ENOUGH := 5

var step := 0
## How often the current step has been done.
var count := 0
var finished := false
var _walked := 0.0
var _tries := 0
var _sides := {}
var _course: StringName
var _steps: Array[Dictionary] = []
var _time := 0.0


func _init(course: StringName = &"full") -> void:
	_course = course
	for st: Dictionary in STEPS:
		if st["key"] in COURSES[course]:
			_steps.append(st)


func key() -> String:
	return "" if finished else str(_steps[step]["key"])


func total() -> int:
	return _steps.size()


## Time went by. True when that ended a short lesson.
func waited(seconds: float) -> bool:
	if finished:
		return false
	_time += seconds
	if _time < float(LONGEST[_course]):
		return false
	step = _steps.size()
	finished = true
	return true


## The player moved `metres` with the stick held. True when that finished a step.
func walked(metres: float) -> bool:
	if finished or key() != "move":
		return false
	_walked += metres
	return _walked >= WALK and _next()


## The player's racket met the ball. `shot` is the command that was released for it (shot, aim_x,
## power). True when that finished a step.
func struck(stroke: StringName, timing: float, shot: Dictionary) -> bool:
	if finished:
		return false
	_tries += 1
	match key():
		"hit":
			if Stroke.is_clean(timing):
				count += 1
			if count >= int(_steps[step]["need"]) or _tries >= ENOUGH:
				return _next()
		"aim":
			var aim := float(shot.get("aim_x", 0.0))
			if absf(aim) >= SIDE:
				_sides[signf(aim)] = true
				count = _sides.size()
			if count >= 2:
				return _next()
		"power":
			if float(shot.get("power", 0.0)) >= STRONG:
				return _next()
		"lob":
			if stroke == &"lob":
				return _next()
		"drop":
			if stroke == &"drop":
				return _next()
	return false


func _next() -> bool:
	step += 1
	count = 0
	_tries = 0
	_sides.clear()
	finished = step >= _steps.size()
	return true


## The finger the HUD draws for this step on a touch screen: from the centre of a control (or a place
## on the court as a share of the view), moved by `by` in HUD units, tapped when `by` is zero.
## `quick` is a fast flick.
func gesture() -> Dictionary:
	match key():
		"move":
			return {"from": &"stick", "by": Vector2(34.0, -26.0)}
		"hit":
			return {"from": &"swing", "by": Vector2.ZERO}
		"aim":
			return {"from": Vector2(0.56, 0.66), "by": Vector2(-120.0 if step % 2 == 0 else 120.0, 0.0), "both": true}
		"power":
			return {"from": Vector2(0.5, 0.7), "by": Vector2(150.0, -30.0), "quick": true}
		"lob":
			return {"from": &"lob", "by": Vector2(0.0, -80.0)}
		"drop":
			return {"from": &"special", "by": Vector2(0.0, 80.0)}
	return {}
