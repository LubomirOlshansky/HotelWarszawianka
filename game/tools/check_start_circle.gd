extends SceneTree
## The start circles' rule (start_circle.gd; F 2026-12-26: "drive into the circle and it goes on, no braking"):
##   S1 a start the player chose begins at any speed, wherever the looks four times a second fall, the pin
##      staying on the map until then, and not once it was taken off; held by something else it begins once that is over, and not from far off;
##   S2 a circle only driven through asks once at any speed, never starts, and then keeps quiet: after the
##      rest AND a drive away it asks again;
##   S3 a car that stands in a quiet circle (after a no, a red light, a game that begins there) has the button;
##   S4 nothing from the air, nothing while something else is on, nothing beside the circle.
##
## Run: godot --headless --path game --script res://tools/check_start_circle.gd

const StartCircle := preload("res://scripts/start_circle.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Enter := StartCircle.Enter
const AT := Vector2(500.0, -300.0)
const LOOK := 0.25

var _fails := 0
var _now := 0.0


func _initialize() -> void:
	_chosen()
	_passing()
	_standing()
	_held()
	print("start_circle: OK" if _fails == 0 else "start_circle: %d FAILED" % _fails)
	quit(0 if _fails == 0 else 1)


func _ok(what: String, on: bool) -> void:
	if not on:
		_fails += 1
		print("  FAIL ", what)


func _circles() -> StartCircle:
	var s := StartCircle.new()
	s.clock = func() -> float: return _now
	return s


## A straight drive past the circle at `kmh`, `aside` m off its middle, the first look `shift` of a step late: what came.
func _drive(s: StartCircle, kmh: float, aside := 0.0, shift := 0.0, free := true) -> Array:
	var out := []
	var step := kmh / 3.6 * LOOK
	var x := -90.0 + step * shift
	while x < 90.0:
		_now += LOOK
		var how := s.enter(AT, AT + Vector2(x, aside), kmh, false, free)
		if how != Enter.NO:
			out.append(how)
		x += step
	return out


func _chosen() -> void:
	for kmh: float in [8.0, 30.0, 60.0, 120.0, 200.0]:
		for i in 8:
			for aside: float in [0.0, 5.0, 7.5]:
				var s := _circles()
				s.aim(AT)
				_ok("S1 chosen at %.0f km/h, %.1f m aside: %s" % [kmh, aside, "started once"], _drive(s, kmh, aside, i / 8.0) == [Enter.GO])
				_ok("S1 the choice is used up", not s.chosen(AT))
	for group: String in Lines.STARTS:
		var pin := Lines.entry(group, group, Lines.Line.CAR, "", "", AT, Color.RED)
		_ok("S1 the pin of %s stays on the map up to its start" % group, not Lines.pin_reached(pin, AT))
	_ok("S1 another place's pin goes near it", Lines.pin_reached(Lines.entry("garage", "garage", Lines.Line.CAR, "", "", AT, Color.RED), AT))
	var kept := _circles()
	var used := [0]
	kept.used = func() -> void: used[0] += 1
	kept.aim(AT)
	kept.enter(AT, AT + Vector2(15.0, 0.0), 0.0, false, true)
	_now += 600.0
	_ok("S1 stopped short for long: it still starts, and the pin hears it once", _drive(kept, 50.0) == [Enter.GO] and used[0] == 1)
	_ok("S1 a circle only passed takes no pin", _drive(_passed(kept), 50.0) == [Enter.ASK] and used[0] == 1)
	var dropped := _circles()
	dropped.aim(AT)
	dropped.aim(Vector2.INF)
	_ok("S1 a pin taken off starts nothing by itself", _drive(dropped, 50.0) == [Enter.ASK])
	dropped = _circles()
	dropped.aim(AT)
	dropped.enter(AT, AT + Vector2(15.0, 0.0), 0.0, false, true)
	dropped.aim(Vector2.INF)
	_ok("S1 ... also stopped 15 m short of the circle", _drive(dropped, 50.0) == [Enter.ASK])
	var other := _circles()
	other.aim(AT + Vector2(30.0, 0.0))
	_ok("S1 another place chosen: this one only asks", _drive(other, 50.0) == [Enter.ASK])
	_ok("S1 a friend beside the chosen place waits, the chosen one does not", other.elsewhere(AT, AT) and not other.elsewhere(AT + Vector2(30.0, 0.0), AT))
	_ok("S1 ... only near it, and only while a place is chosen", not other.elsewhere(AT, AT + Vector2(30.0 + StartCircle.GONE + 5.0, 0.0)) and not _circles().elsewhere(AT, AT))


## `s` after its rest.
func _passed(s: StartCircle) -> StartCircle:
	_now += StartCircle.REST
	return s


func _passing() -> void:
	for kmh: float in [20.0, 60.0, 120.0]:
		var s := _circles()
		_ok("S2 driven through at %.0f: asks once" % kmh, _drive(s, kmh) == [Enter.ASK])
		_ok("S2 the way back at %.0f: quiet" % kmh, _drive(s, kmh).is_empty())
		_now += StartCircle.REST
		_ok("S2 after the rest: asks again", _drive(s, kmh) == [Enter.ASK])
	_ok("S4 beside the circle: nothing", _drive(_circles(), 40.0, StartCircle.R + 1.0).is_empty())


func _standing() -> void:
	var s := _circles()
	_ok("S3 a game that begins in the circle: the button, no card", s.enter(AT, AT, 0.0, false, true) == Enter.BUTTON)
	_now += StartCircle.REST * 2.0
	_ok("S3 parked there for long: still no card", s.enter(AT, AT, 0.0, false, true) == Enter.BUTTON)
	_ok("S3 rolling in it: no button", s.enter(AT, AT, 20.0, false, true) == Enter.NO)
	_drive(s, 40.0)
	s = _circles()
	s.enter(AT, AT + Vector2(40.0, 0.0), 30.0, false, true)
	_ok("S3 stopped at a red light in it: asks", s.enter(AT, AT + Vector2(2.0, 0.0), 0.0, false, true) == Enter.ASK)
	_ok("S3 ... once, then the button", s.enter(AT, AT + Vector2(2.0, 0.0), 0.0, false, true) == Enter.BUTTON)
	s.aim(AT)
	_ok("S3 chosen while it stands there: starts", s.enter(AT, AT + Vector2(2.0, 0.0), 0.0, false, true) == Enter.GO)
	s = _circles()
	s.enter(AT, AT + Vector2(40.0, 0.0), 30.0, false, true)
	_ok("S3 before the story's opening is over: the button only", s.enter(AT, AT, 0.0, false, true, false) == Enter.BUTTON)


func _held() -> void:
	var s := _circles()
	_ok("S4 something else is on: nothing", _drive(s, 40.0, 0.0, 0.0, false).is_empty())
	s = _circles()
	s.enter(AT, AT + Vector2(20.0, 0.0), 40.0, true, true)
	_ok("S4 from the air: nothing", s.enter(AT, AT, 0.0, true, true) == Enter.NO)
	s = _circles()
	s.aim(AT)
	s.enter(AT, AT + Vector2(20.0, 0.0), 40.0, false, true)
	_ok("S1 chosen, a call rings: waits", s.enter(AT, AT, 40.0, false, false) == Enter.NO)
	_ok("S1 ... and starts a little past the circle", s.enter(AT, AT + Vector2(-20.0, 0.0), 40.0, false, true) == Enter.GO)
	s = _circles()
	s.aim(AT)
	s.enter(AT, AT, 40.0, false, false)
	s.enter(AT, AT + Vector2(-StartCircle.GONE - 5.0, 0.0), 40.0, false, false)
	_ok("S1 ... but not once the car is far off", s.enter(AT, AT + Vector2(-20.0, 0.0), 40.0, false, true) == Enter.NO)
