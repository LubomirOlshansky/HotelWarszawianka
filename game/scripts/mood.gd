extends Node
## A mission's own night (F 2026-12-26, the night tour; docs/plans/2026-12-26-night-tour.md): its hour, its rain, its
## colours and its station, put on behind a short dip to black and given back when the mission ends.
##
## It only borrows from the owners (weather.gd, time_of_day.gd, radio.gd): nothing here reaches the settings, and what the
## player picks meanwhile in Settings or on the radio wins and stays. The hour is not given back: the clock only goes
## forward, as after every mission that belongs to an hour.
##
## Its words (a tour's data, `mood`): `hour`, `keep` [from, to] (the clock stays when it is already between them), `rain` and
## `wet` 0..1, `grade` (grades.gd), `polnoc` (PÓŁNOC FM, if the radio is on). Cost: nothing but the dip's rectangle.

const GameCtx := preload("res://scripts/game_ctx.gd")

const DOWN_S := 0.5
const UP_S := 0.9

var on := false

var _weather: Node
var _tod: Node
var _radio: Node
var _hour: Callable
var _veil: ColorRect
var _tween: Tween


func setup(ctx: GameCtx) -> void:
	_weather = ctx.weather
	_tod = ctx.tod
	_radio = ctx.radio
	_hour = ctx.life_hour


## The picture dips to black, the night of `d` is on, and `then` runs before the picture is back.
func dip(d: Dictionary, then: Callable) -> void:
	if _veil == null:
		var layer := CanvasLayer.new()
		layer.layer = 25
		add_child(layer)
		_veil = ColorRect.new()
		_veil.color = Color.BLACK
		_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.add_child(_veil)
	_stop()
	_veil.modulate.a = 0.0
	_veil.visible = true
	_tween = create_tween()
	_tween.tween_property(_veil, "modulate:a", 1.0, DOWN_S)
	_tween.tween_callback(func() -> void:
		put_on(d)
		then.call())
	_tween.tween_property(_veil, "modulate:a", 0.0, UP_S)
	_tween.tween_callback(_stop)


func put_on(d: Dictionary) -> void:
	on = true
	if _tod != null:
		_tod.borrow_grade(str(d["grade"]))
		var h: float = _hour.call() if _hour.is_valid() else 0.0
		var keep := Vector2(float(d["keep"][0]), float(d["keep"][1]))
		if h < keep.x or h > keep.y:
			_tod.set_hour(float(d["hour"]), true)
	if _weather != null:
		_weather.borrow(float(d["rain"]), float(d["wet"]))
	if _radio != null and bool(d.get("polnoc", false)):
		_radio.borrow(_radio.polnoc_index())


## Everything borrowed goes back, from any moment of the dip too.
func off() -> void:
	_stop()
	if not on:
		return
	on = false
	if _tod != null:
		_tod.give_back_grade()
	if _weather != null:
		_weather.give_back()
	if _radio != null:
		_radio.give_back()


func _stop() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if _veil != null:
		_veil.visible = false
