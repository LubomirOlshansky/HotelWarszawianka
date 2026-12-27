extends CanvasLayer
## The race's words on the picture: a big short one for what the player just did, a speech bubble over whoever
## shouts, one at a time.

const UiKit := preload("res://scripts/ui_kit.gd")
const POP := 0.95
const SHOUT := 1.9

var _pop := Label.new()
var _bubble := PanelContainer.new()
var _words := Label.new()
var _pop_left := 0.0
var _big := false
var _shout_left := 0.0
var _where: Callable


func _init() -> void:
	layer = 4
	_pop.add_theme_font_override("font", UiKit.title_font())
	_pop.add_theme_color_override("font_outline_color", UiKit.NAV_OUTLINE)
	_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pop)
	var paper := StyleBoxFlat.new()
	paper.bg_color = UiKit.PAPER
	paper.border_color = UiKit.NAV_OUTLINE
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(9)
	paper.corner_radius_bottom_left = 1
	paper.set_content_margin_all(6.0)
	paper.content_margin_left = 11.0
	paper.content_margin_right = 11.0
	_bubble.add_theme_stylebox_override("panel", paper)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.add_theme_font_override("font", UiKit.font_for(600))
	_words.add_theme_color_override("font_color", UiKit.PAPER_INK)
	_bubble.add_child(_words)
	add_child(_bubble)
	_pop.hide()
	_bubble.hide()


## `big`: a number to fill the picture with, for the count.
func pop(text: String, colour: Color, big := false) -> void:
	_pop.text = text
	_pop.add_theme_color_override("font_color", colour)
	_pop_left = POP
	_big = big


## `where` gives the speaker's place in the world for as long as the bubble shows.
func shout(text: String, where: Callable) -> void:
	_words.text = text
	_where = where
	_shout_left = SHOUT


func quiet() -> bool:
	return _shout_left <= 0.0


func step(dt: float, cam: Camera3D) -> void:
	var size := cam.get_viewport().get_visible_rect().size
	var unit := size.y / 390.0
	_pop_left = maxf(0.0, _pop_left - dt)
	_pop.visible = _pop_left > 0.0
	if _pop.visible:
		var age := POP - _pop_left
		var swell := 1.0 + (0.5 if _big else 0.16) * maxf(0.0, 1.0 - age / 0.14)
		_pop.add_theme_font_size_override("font_size", int((84.0 if _big else 27.0) * unit))
		_pop.add_theme_constant_override("outline_size", int(9.0 * unit))
		_pop.reset_size()
		_pop.pivot_offset = _pop.size * 0.5
		_pop.scale = Vector2.ONE * swell
		_pop.modulate.a = clampf(_pop_left / 0.22, 0.0, 1.0)
		_pop.position = Vector2(size.x * 0.5, size.y * (0.4 if _big else 0.15 - 0.03 * age)) - _pop.size * 0.5
	_shout_left = maxf(0.0, _shout_left - dt)
	var shown := _shout_left > 0.0 and _where.is_valid()
	if shown:
		var at: Vector3 = _where.call()
		var far := cam.global_position.distance_squared_to(at)
		shown = not cam.is_position_behind(at) and far < 90.0 * 90.0
		if shown:
			# Gone past the edge of the picture, the speaker is gone.
			var x := cam.unproject_position(at).x
			shown = x > -size.x * 0.06 and x < size.x * 1.06
		if not shown and _shout_left < SHOUT - 0.3:
			_shout_left = 0.0
		if shown:
			_words.add_theme_font_size_override("font_size", int(15.0 * unit))
			_bubble.reset_size()
			var spot := cam.unproject_position(at) - Vector2(0.0, _bubble.size.y)
			var edge := Vector2(size.x * 0.15, size.y * 0.2)
			_bubble.position = spot.clamp(edge, Vector2(size.x - edge.x, size.y * 0.72) - _bubble.size)
			# The race's own card stands in the top right corner.
			if _bubble.position.y < size.y * 0.45 and _bubble.position.x + _bubble.size.x > size.x * 0.68:
				_bubble.position.y = size.y * 0.45
			if _pop.visible and Rect2(_bubble.position, _bubble.size).intersects(Rect2(_pop.position, _pop.size)):
				_bubble.position.y = _pop.position.y + _pop.size.y
			var age := SHOUT - _shout_left
			_bubble.pivot_offset = Vector2(0.0, _bubble.size.y)
			_bubble.scale = Vector2.ONE * minf(1.0, 0.4 + age * 6.0)
	_bubble.visible = shown
