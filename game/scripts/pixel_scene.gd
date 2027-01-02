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
const PauseReasons := preload("res://scripts/pause_reasons.gd")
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
		"neighbour": Color("#78d7f0"), "boar": Color("#d6966e"), "tram_fan": Color("#ff82aa"),
		"wola_fan": Color("#50aa96"), "kebab_fan": Color("#7878dc"),
		"borys": Color("#c58cff"), "zdzich": Color("#ffc72e"),
		"halina": Color("#7dffa8"), "oskar": Color("#ffc23a"),
		"kebabulo": Color("#ff9d4d"), "courier": Color("#a8d86a"), "teacher": Color("#ffd9e6"),
		"keeper": Color("#8fd6a0"),
		"hero": Color("#ff9a3c"), "laptop": Color("#8fbeec"), "luber": Color("#2fb8a6")}
## A comment under a video: paper, as in the phones people read it on.
const COMMENT := Color("#faf6ee")
const COMMENT_WHO := Color("#786e8c")
const COMMENT_INK := Color("#1c1628")

## (scene id, how, ms seen): what players do with the films (play_stats.gd `film`).
static var report: Callable

var dialogue: Node
## A tap ended it, not its last picture.
var skipped := false
## The scene on the screen, its frame, and seconds since it began.
var id := ""
var frame := -1
var _ids: Array[String] = []
var _t := 0.0
var _age := 0.0
var _over := false
var _reported_shown := false
var _reported_end := false
var _reel: PixelReel
var _says: Array = []
var _hold := 1.0
## The film ends after this many pictures (0: all of them): only its beginning is wanted (jobs.gd, before museum_reveal.gd).
var first_frames := 0
var _corner := ""
var _said := -2
var _back: ColorRect
var _picture: TextureRect
var _film: PixelReel.Player
var _texture: ImageTexture
var _panel: PanelContainer
var _who: Label
var _line: Label
var _skip: Label
## The cards of `notes` (data): each its row there and its panel; the comments stand in `_comments`.
var _notes: Array[Dictionary] = []
var _comments: VBoxContainer


## The scenes of `ids` that are there to play, in order.
static func ready_of(ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for i in ids:
		if ResourceLoader.exists(ART % i):
			out.append(i)
	return out


## A film that belongs to no quest (the opening's `hero_fired`, main.gd): over the stopped game under `host`, then
## `then(skipped)` once; at once when there is no picture to show.
static func play(host: Node, ids: Array, talk: Node, pause: PauseReasons, then: Callable) -> void:
	var there := ready_of(Array(ids, TYPE_STRING, "", null))
	if there.is_empty():
		then.call(false)
		return
	var scene := PixelScene.new(there, talk)
	pause.hold(PauseReasons.SCENE)
	scene.finished.connect(func() -> void:
		pause.release(PauseReasons.SCENE)
		then.call(scene.skipped))
	host.add_child(scene)
	print("scenes: %s" % ", ".join(there))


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
	_comments = VBoxContainer.new()
	_comments.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_comments)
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
	if not id.is_empty():
		_report_end("done")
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
	_reported_shown = false
	_reported_end = false
	_reel = reel
	_says = mine.get("says", [])
	_hold = float(mine.get("hold", 1.0))
	_corner = str(mine.get("side", ""))
	_make_notes(mine.get("notes", []))
	_said = -2
	_t = 0.0
	frame = 0
	_film = reel.player()
	_texture = ImageTexture.create_from_image(_film.image)
	_picture.texture = _texture
	_panel.visible = false
	_lay_out()
	_tell.call_deferred(name)  # the opening's film starts just before the session sets `report`


## The cards of a scene: a time card stands alone, a comment has a name over it and a dot for a face. They all
## keep their place from the start and only show in their time, so a new one never moves the others.
func _make_notes(rows: Array) -> void:
	for n in _notes:
		n["panel"].free()
	_notes.clear()
	for row: Array in rows:
		var who := str(row[2])
		var panel := PanelContainer.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.modulate.a = 0.0
		panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		(self if who == "" else _comments).add_child(panel)
		var side_by := HBoxContainer.new()
		panel.add_child(side_by)
		var note := {"from": float(row[0]), "to": float(row[1]), "who": who, "panel": panel}
		if who != "":
			note["face"] = Panel.new()
			note["face"].size_flags_vertical = Control.SIZE_SHRINK_CENTER
			side_by.add_child(note["face"])
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		side_by.add_child(lines)
		if who != "":
			note["name"] = _label(lines, 600)
			note["name"].text = _words("who_" + who)
			note["name"].add_theme_color_override("font_color", COMMENT_WHO)
		note["line"] = _label(lines, 600)
		note["line"].text = _words(str(row[3]))
		if who != "":
			note["line"].add_theme_color_override("font_color", COMMENT_INK)
			for l: Label in [note["name"], note["line"]]:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_notes.append(note)


func _lay_out_notes(screen: Vector2, safe: Rect2, pt: float) -> void:
	for n in _notes:
		var panel: PanelContainer = n["panel"]
		var box := UiKit.card(pt, 5.0)
		box.content_margin_left = UiKit.px(14.0, pt)
		box.content_margin_right = box.content_margin_left
		n["line"].add_theme_font_size_override("font_size", roundi((18.0 if n["who"] == "" else 17.0) * pt))
		if n["who"] == "":
			panel.add_theme_stylebox_override("panel", box)
			panel.reset_size()
			panel.position = Vector2((screen.x - panel.size.x) * 0.5, safe.position.y + 12.0 * pt)
			continue
		box.bg_color = COMMENT
		box.content_margin_left = UiKit.px(8.0, pt)
		panel.add_theme_stylebox_override("panel", box)
		n["name"].add_theme_font_size_override("font_size", roundi(UiKit.T_SUB * pt))
		n["face"].custom_minimum_size = Vector2.ONE * 24.0 * pt
		var dot := UiKit.box(TINTS.get(n["who"], UiKit.GOLD), Color(0, 0, 0, 0), pt, 12.0, 0.0, 0.0)
		n["face"].add_theme_stylebox_override("panel", dot)
		panel.get_child(0).add_theme_constant_override("separation", roundi(8.0 * pt))
	_comments.add_theme_constant_override("separation", roundi(5.0 * pt))
	_comments.reset_size()
	_comments.position = Vector2(safe.position.x + 14.0 * pt, safe.end.y - _comments.size.y - 8.0 * pt)


## Fills the screen when that costs little of the picture, else fits it between bars; the words stand at
## the bottom of the safe area.
func _lay_out() -> void:
	var screen := get_viewport().get_visible_rect().size
	if _reel != null:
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
	var x := (screen.x - _panel.size.x) * 0.5
	if _corner_now() == "left":
		x = safe.position.x + 14.0 * pt
	elif _corner_now() == "right":  # beside the word that skips, which has the corner
		x = _skip.position.x - 14.0 * pt - _panel.size.x
	var y := safe.end.y - _panel.size.y - 8.0 * pt
	if _corner_now() == "top":  # what happens is on the ground
		y = safe.position.y + 8.0 * pt
	_panel.position = Vector2(x, y)
	_lay_out_notes(screen, safe, pt)


## Where the words on the screen stand: the line's own side, else the scene's.
func _corner_now() -> String:
	return str(_says[_said][3]) if _said >= 0 and _says[_said].size() > 3 else _corner


## Says that a scene is up, once whoever counts it is listening.
func _tell(shown: String) -> void:
	if id == shown and not _reported_shown and report.is_valid():
		_reported_shown = true
		report.call(shown, "shown", 0)


## Pair the current reel's ending with its own opening, even when it was dropped in the same frame.
func _report_end(how: String) -> void:
	if _reported_end:
		return
	_reported_end = true
	_tell(id)
	if report.is_valid():
		report.call(id, how, roundi(_t * 1000.0))


## Plays the changes up to picture `n` onto the one on the screen.
func _show(n: int) -> void:
	if n > frame and _film.show(n):
		frame = n
		_texture.update(_film.image)


func _process(dt: float) -> void:
	if _over:
		return
	# A hitch (the load of a scene) never jumps over pictures.
	var step := minf(dt, 0.1)
	_age += step
	_t += step
	var n := int(_t * _reel.fps)
	var count := mini(first_frames, _reel.frames.size()) if first_frames > 0 else _reel.frames.size()
	if n >= count and _t >= count / _reel.fps + _hold:
		_next()
		return
	_show(mini(n, count - 1))
	for c in _notes:
		c["panel"].modulate.a = 1.0 if _t >= c["from"] and _t < c["to"] else 0.0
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
		drop()


## The scenes end now: what they were about is over.
func drop() -> void:
	skipped = true
	_end()


func _end() -> void:
	if _over:
		return
	_over = true
	_report_end("skipped" if skipped else "done")
	finished.emit()
	queue_free()
