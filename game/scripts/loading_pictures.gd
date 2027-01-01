extends Control
## The loading pictures behind the title (F 2026-12-31, "show the player what awaits them"): a tip
## with "img" in tips.json puts that picture of the game up, its words the caption (title.gd). At
## most two are held (the one shown and the one under it fading out), and a night shade over them
## keeps the title's words readable. Preloaded by title.gd, so it is one of the boot scene's scripts.

const PICTURES := "res://art/loading/%s.webp"
const FADE := 0.6
## The share the picture grows over one tip's time: a slow push in, so a still picture is not dead.
const ZOOM := 0.035

## The name of the picture up now ("" before the first), how long it has been, the time it pushes
## in over (s) and the shade's colour (title.gd's night).
var picture := ""
var _t := 0.0
var zoom_s := 5.0
var night := Color.BLACK
var _shots: Control
var _shade: Control


func _init() -> void:
	name = "pictures"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_shots = _layer()
	_shade = _layer()
	_shade.visible = false
	_shade.draw.connect(_draw_shade)


func _layer() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	return c


## Puts `img` up over the one before; true when the title needs to change layout. Read at once (`load`), not on a
## thread: a threaded request waits for the game's scripts to compile, so on the boot scene no
## picture showed until they had (measured 31 Dec); one decodes in some tens of ms, the logo's way.
func put_up(img: String) -> bool:
	if img == picture:
		return false
	if img.is_empty() or not ResourceLoader.exists(PICTURES % img):
		return _clear()
	var t0 := Time.get_ticks_msec()
	var texture := load(PICTURES % img) as Texture2D
	if texture == null:
		return _clear()
	print("title: picture %s read in %d ms" % [img, Time.get_ticks_msec() - t0])
	while _shots.get_child_count() > 1:
		_drop_oldest()
	var shot := TextureRect.new()
	shot.texture = texture
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The first is there at once; the ones after fade in over it.
	shot.modulate.a = 1.0 if picture == "" else 0.0
	_shots.add_child(shot)
	var first := picture == ""
	picture = img
	_t = 0.0
	_place(shot)
	_shade.visible = true
	return first


## A plain tip has no caption photograph or picture shade.
func _clear() -> bool:
	if picture.is_empty():
		return false
	while _shots.get_child_count() > 0:
		_drop_oldest()
	picture = ""
	_shade.hide()
	return true


func redraw() -> void:
	_shade.queue_redraw()


## The newest picture fades in and pushes in. True once it covers: the one before has gone.
func frame(dt: float) -> bool:
	var count := _shots.get_child_count()
	if count == 0:
		return false
	_t += dt
	var front := _shots.get_child(count - 1) as TextureRect
	front.modulate.a = minf(front.modulate.a + dt / FADE, 1.0)
	_place(front)
	if front.modulate.a < 1.0:
		return false
	if count > 1:
		_drop_oldest()
	return true


func _drop_oldest() -> void:
	var old := _shots.get_child(0)
	_shots.remove_child(old)
	old.queue_free()


func _place(shot: TextureRect) -> void:
	var s := get_viewport_rect().size
	shot.size = s
	shot.pivot_offset = s * 0.5
	shot.scale = Vector2.ONE * (1.0 + ZOOM * minf(_t / zoom_s, 1.0))


## Night shade under the logo and buttons and, deeper, under the caption and bar.
func _draw_shade() -> void:
	var s := _shade.size
	for band: Array in [[0.0, s.y * 0.32, 0.75, 0.0], [s.y * 0.62, s.y, 0.0, 0.9]]:
		var top := Color(night, float(band[2]))
		var bottom := Color(night, float(band[3]))
		_shade.draw_polygon(PackedVector2Array([Vector2(0, float(band[0])), Vector2(s.x, float(band[0])),
				Vector2(s.x, float(band[1])), Vector2(0, float(band[1]))]), PackedColorArray([top, top, bottom, bottom]))
