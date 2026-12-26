class_name PixelScene
extends CanvasLayer
## Short pixel-art scenes before and after a quest (F 2026-12-23), full screen over the stopped game: the
## problem before, the punchline after. A scene is art/scenes/<id>.res (pixel_reel.gd) and its words
## (data/pixel_scenes.json, dialogue.json group `pixel_scenes`); how to make one: skill `pixel-scene`.
## An activity shows them with `play_scenes(ids, then)` (activity.gd), which holds the game's pause.
## A tap, a key, a pad button or Back skips them all. What was held when a
## scene starts is let go (activity.gd), and for GRACE s nothing skips, so driving into a scene doesn't lose it.
## Cost: the city is not drawn under it; one small texture sent again ten times a second.

signal finished

const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Lang := preload("res://scripts/lang.gd")
const DATA := "res://data/pixel_scenes.json"
const ART := "res://art/scenes/%s.res"
const WORDS := "pixel_scenes"
const LAYER := 30
const GRACE := 0.6
## The picture may lose this share of a side to fill the screen; past it (a tablet) it keeps bars.
const CROP := 0.12
const BARS := Color("#1b1822")
const TINTS := {"vika": Color("#ff8fc0"), "pyza": Color("#ffc72e"), "mucka": Color("#ee9a94"),
		"bouncer": Color("#ff6a6a"), "mati": Color("#c58cff"), "kolek": Color("#7ad7ff"),
		"tourist": Color("#ffd9a0"), "director": Color("#c9b8ff"), "kasia": Color("#ffc48a"),
		"borys": Color("#c58cff"), "expert": Color("#7ad7ff"), "zdzich": Color("#ffc72e")}

var dialogue: Node
## The scene on the screen, its frame, and seconds since it began.
var id := ""
var frame := -1
var _ids: Array[String] = []
var _t := 0.0
var _age := 0.0
var _over := false
var _reel: PixelReel
var _says: Array = []
var _hold := 1.0
var _left := false
var _said := -2
var _back: ColorRect
var _picture: TextureRect
var _image: Image
var _texture: ImageTexture
var _panel: PanelContainer
var _who: Label
var _line: Label
var _skip: Label


## The scenes of `ids` that are there to play, in order.
static func ready_of(ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for i in ids:
		if ResourceLoader.exists(ART % i):
			out.append(i)
	return out


func _init(ids: Array[String] = [], talk: Node = null) -> void:
	_ids = ids.duplicate()
	dialogue = talk


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_back = ColorRect.new()
	_back.color = BARS
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE  # a finger going up is the game's, `_input`
	_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_back)
	_picture = TextureRect.new()
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	_panel.add_child(rows)
	_who = _label(rows, 600)
	_line = _label(rows, 600)
	_skip = _label(self, 500)
	_skip.text = _words("skip")
	_skip.add_theme_color_override("font_color", UiKit.INK)
	_skip.add_theme_color_override("font_outline_color", BARS)
	get_viewport().size_changed.connect(_lay_out)
	_next()


func _label(parent: Node, weight: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _words(tag: String) -> String:
	var l: Array = dialogue.line(WORDS, tag, true) if dialogue != null else []
	return Lang.pick(str(l[0]), str(l[1])) if l.size() >= 2 else ""


## The next scene, or the end.
func _next() -> void:
	while not _ids.is_empty():
		var next: String = _ids.pop_front()
		var reel := load(ART % next) as PixelReel
		if reel != null:
			var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
			_start(next, reel, data.get(next, {}))
			return
	_end()


## `reel` from its first picture; `mine`: its row of the data.
func _start(name: String, reel: PixelReel, mine: Dictionary) -> void:
	id = name
	_reel = reel
	_says = mine.get("says", [])
	_hold = float(mine.get("hold", 1.0))
	_left = mine.get("side", "") == "left"
	_said = -2
	_t = 0.0
	frame = 0
	_image = _unpack(_reel.first)
	_texture = ImageTexture.create_from_image(_image)
	_picture.texture = _texture
	_panel.visible = false
	_lay_out()


## Fills the screen when that costs little of the picture, else fits it between bars; the words stand at
## the bottom of the safe area.
func _lay_out() -> void:
	if _reel == null:
		return
	var screen := get_viewport().get_visible_rect().size
	var art := Vector2(_reel.size)
	var fill := maxf(screen.x / art.x, screen.y / art.y)
	var fit := minf(screen.x / art.x, screen.y / art.y)
	_picture.size = art * (fill if fit / fill >= 1.0 - CROP else fit)
	# With bars above and below, the lower one is the bigger: the words stand on it, not on the picture.
	_picture.position = ((screen - _picture.size) * Vector2(0.5, 0.2 if _picture.size.y < screen.y else 0.5)).round()
	var at := ScreenPoints.measure(screen)
	var pt: float = at["pt"]
	var safe: Rect2 = at["safe"]
	var box := UiKit.card(pt, 6.0)
	box.content_margin_left = UiKit.px(16.0, pt)
	box.content_margin_right = box.content_margin_left
	_panel.add_theme_stylebox_override("panel", box)
	_who.add_theme_font_size_override("font_size", roundi(UiKit.T_SUB * pt))
	_line.add_theme_font_size_override("font_size", roundi(20.0 * pt))
	_skip.add_theme_font_size_override("font_size", roundi(UiKit.T_SUB * pt))
	_skip.add_theme_constant_override("outline_size", roundi(4.0 * pt))
	_skip.reset_size()
	_skip.position = Vector2(safe.end.x - _skip.size.x - 14.0 * pt, safe.end.y - _skip.size.y - 10.0 * pt)
	_panel.reset_size()
	_panel.position = Vector2(safe.position.x + 14.0 * pt if _left else (screen.x - _panel.size.x) * 0.5, safe.end.y - _panel.size.y - 8.0 * pt)


func _unpack(bytes: PackedByteArray) -> Image:
	var img := Image.new()
	img.load_webp_from_buffer(bytes)
	img.convert(Image.FORMAT_RGBA8)
	return img


## Plays the changes up to picture `n` onto the one on the screen.
func _show(n: int) -> void:
	if n <= frame:
		return
	while frame < n:
		frame += 1
		if not _reel.frames[frame].is_empty():
			var box := _unpack(_reel.frames[frame])
			_image.blend_rect(box, Rect2i(Vector2i.ZERO, box.get_size()), Vector2i(_reel.at[frame * 2], _reel.at[frame * 2 + 1]))
	_texture.update(_image)


func _process(dt: float) -> void:
	if _over:
		return
	# A hitch (the load of a scene) never jumps over pictures.
	var step := minf(dt, 0.1)
	_age += step
	_t += step
	var n := int(_t * _reel.fps)
	if n >= _reel.frames.size() and _t >= _reel.frames.size() / _reel.fps + _hold:
		_next()
		return
	_show(mini(n, _reel.frames.size() - 1))
	var said := -1
	for i in _says.size():
		if _t >= float(_says[i][0]):
			said = i
	if said != _said:
		_said = said
		var tag := str(_says[said][2]) if said >= 0 else ""
		_panel.visible = tag != ""
		if tag != "":
			var who := str(_says[said][1])
			_who.text = _words("who_" + who).to_upper()
			_who.add_theme_color_override("font_color", TINTS.get(who, UiKit.GOLD))
			_line.text = _words(tag)
			_lay_out()


## Everything that goes down is the scene's; what goes up passes (the HUD let go of all it held, activity.gd).
func _input(event: InputEvent) -> void:
	var down := (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey \
			or event is InputEventJoypadButton) and event.is_pressed()
	if not down or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	skip()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		skip()


## The player has seen enough: all the scenes end.
func skip() -> void:
	if _age >= GRACE:
		_end()


func _end() -> void:
	if _over:
		return
	_over = true
	finished.emit()
	queue_free()
