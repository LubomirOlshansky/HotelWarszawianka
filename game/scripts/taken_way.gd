extends "res://scripts/activity.gd"
## On the way to a place the player took with START on the map (F 2026-12-27: they picked beer pong and want to drive there,
## not be moved): play_start.gd sets main.gd's `quest_pin` with "taken", and this says so to the director like a rival who
## waits in the ring (`awaits_player`). Until the car is there (`_there`) nothing else starts, the status line names the place with
## the metres, and its ✕ gives the way up. A plain SHOW ON MAP pin is only directions and holds nothing.
##
## It never runs itself: a start circle uses the pin up when the car drives in (start_circle.gd), elsewhere the pin goes
## within quest_lines.gd PIN_REACH, and the place starts its own.

const Lines := preload("res://scripts/quest_lines.gd")
const Lang := preload("res://scripts/lang.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")

var _pin := {}
var _line_up := false
var _near := false


func install(ctx: GameCtx) -> bool:
	tag = "way"
	vehicle = ctx.vehicle
	return super(ctx)


## The place taken ({}: none), told by the director at every change of the pin. Once the car is there, the quiet time as
## after a run (messages.gd CALL_QUIET): a call came up over the pub's GO IN button before the player could press it.
func pin_changed(_was: Dictionary, v: Dictionary) -> void:
	if v.is_empty() and _there() and hud.get("messages") != null:
		hud.messages.finished()
	_near = false
	_pin = v if v.get("taken", false) and v.get("at", Vector2.INF) != Vector2.INF else {}
	_hide_line()


## In the air a car's place waits without a word, as a rival does.
func awaits_player() -> bool:
	return not _pin.is_empty() and Lines.shows(int(_pin.get("line", Lines.Line.CAR)), _flying()) and not _there()


func _flying() -> bool:
	return bool(vehicle.call()[2])


## The car is at the place. A start circle keeps its pin until it has used it, but the hold must end before: with the
## maps' focus on, the race's, the rally's and the boars' circles hide and a friend doesn't greet, so it never began.
func _there() -> bool:
	var p: Vector3 = vehicle.call()[0]
	var at := Vector2(p.x, p.z)
	if str(_pin.get("group", "")) in Lines.STARTS:
		return not _flying() and at.distance_to(_pin["at"]) <= StartCircle.GONE
	return Lines.pin_reached(_pin, at, _flying())


func let_go() -> void:
	if _pin.is_empty():
		return
	var there := _there()
	drop_pin.call()  # the pin's change clears `_pin`
	if there:
		return  # the place itself began
	var w: Array = FirstSteps.words("way_cancel")
	hud.toast(str(w[0]), str(w[1]))


func out_pin() -> Dictionary:
	return Lines.entry("now", "now", int(_pin.get("line", Lines.Line.CAR)), "Teraz · %s" % _pin["pl"], "Now · %s" % _pin["en"],
			_pin["at"], _pin["colour"], Lines.NOW)


func out_status(metres: int, source: String, goal: Vector3) -> void:
	if not awaits_player():
		return
	var title: Array = FirstSteps.words("way_title")
	var hint: Array = FirstSteps.words("way_drive")
	var who := Lang.pick(str(_pin["pl"]), str(_pin["en"]))
	var state := Lang.pick(str(title[0]), str(title[1]))
	_line_up = true
	status(state % who, "", "%d m" % metres, hint, 0.0, _pin["colour"], "", {}, false,
			{"job": "way", "address": who, "state": state.get_slice(" · ", 0), "nav_goal": goal, "nav_source": source})


func _tick(_dt: float) -> void:
	var near := not _pin.is_empty() and _there()
	if near and not _near and hud.get("messages") != null and _pin.get("group", "") != "story":  # a friend's greeting would wait too
		hud.messages.finished()
	_near = near
	if not awaits_player():
		_hide_line()


func _hide_line() -> void:
	if _line_up:
		_line_up = false
		hide_status()
