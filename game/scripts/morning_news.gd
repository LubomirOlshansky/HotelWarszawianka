extends Control
## The morning news (F 2026-12-26, docs/plans/2026-12-26-morning-news-opening.md): while the game loads for the very first
## time, KEBAB FM's morning host reads four short items over four pictures of the city (data/morning_news.json). title.gd owns
## it: starts it, hands it the taps, reads `report` when the game begins. It replaced the 12 s flight over the Palace, which was
## the heaviest view in the game and which two players in five skipped.
##
## A picture is a still of our own city with what moves cut out of it (`layers`): the loading blocks the main thread for seconds
## at a time, so a film stood still there, while the voice plays on (its own thread) and a still only pauses. An item ends when
## its voice has ended and its time is up, and the next begins only once its picture is in: a freeze never cuts a sentence and no
## sentence plays over the wrong picture. After the last item its picture stays, under the title's tips.
##
## Loaded by name, not preloaded: a later launch never reads it (check_boot.gd BOOT_SCRIPTS). All pictures and voices are asked
## for before the game's scene (about 20 MB until each has been shown): what is asked for later waits behind the scripts, and
## the first picture stood for twelve seconds.

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const FILE := "res://data/morning_news.json"
const ART := "res://art/news/%s.webp"
const VOICE := "res://audio/news/%s_%s.ogg"
## The quiet music under her, and under the last picture until the start: our own "Dawn on Smolna" from the night station.
const BED := "res://audio/radio/polnoc_fm/07_swit_na_smolnej.ogg"
## The least time an item stays (s), the quiet after its last word, the cross-fade between two pictures.
const ITEM_S := 5.2
const PAUSE := 0.6
const FADE := 0.4
## The longest step the pictures move in one frame (s): after a freeze they go on from where they stood.
const STEP := 0.1
## The camera's slow push over an item (a share of the picture).
const PUSH := 0.05
const BED_DB := -17.0
const GONE := 0.3
## The dark over the picture's top and bottom (a share of its height, how dark): the title's buttons and bar are drawn for a
## night sky and were lost on a bright street.
const SHADE_TOP := [0.24, 0.55]
const SHADE_BOTTOM := [0.36, 0.8]

## The last item is over: its picture stays, the title's tips come back over it.
signal finished

var items: Array = []
var _data: Dictionary = {}
## The item up now (-1: none yet), and whether the news still plays.
var index := -1
var playing := false
## What the player did with each item, for the statistics (play_stats.gd `news`): {i, id, how, ms}.
var report: Array = []
## Where the words may stand, in pixels (title.gd `_layout`): under the language buttons on the right.
var safe := Rect2()
var top_right := 0.0
var pt := 1.0

var _shown: Dictionary = {}    ## the picture up now: {bg, layers: [[texture, row]...], item}
var _before: Dictionary = {}   ## the one fading out
var _waiting: Dictionary = {}   ## asked for and not taken yet: path -> true
var _move := 0.0
## Since the first item (s): what loops (smoke, blue lights) goes on over the last picture too.
var _clock := 0.0
var _shade: GradientTexture2D
var _fade := 1.0
var _t0 := 0
var _voice: AudioStreamPlayer
var _bed: AudioStreamPlayer
var _speak_in := -1
var _voice_end := 0
var _panel: PanelContainer
var _place: Label
var _words: Label


static func read_file() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return d if d is Dictionary else {}


## SKIP in the language now.
func skip_word() -> String:
	var w: Array = _data.get("skip", ["SKIP", "SKIP"])
	return Lang.pick(w[0], w[1])


## Made before the game's scene is asked for (title.gd `expect_news`): everything it shows and says goes first in the queue.
func _init() -> void:
	_data = read_file()
	items = _data.get("items", [])
	for item: Dictionary in items:
		for path in pictures(item) + voices(item):
			_ask(path)
	_ask(BED)


func _ask(path: String) -> void:
	if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path) == OK:
		_waiting[path] = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modulate.a = 0.0
	_panel = PanelContainer.new()
	_panel.name = "news_words"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(box)
	_place = _label(box, 600, UiKit.GOLD)
	_words = _label(box, 600, UiKit.INK)
	_voice = AudioStreamPlayer.new()
	_bed = AudioStreamPlayer.new()
	_bed.volume_db = BED_DB
	add_child(_voice)
	add_child(_bed)
	_shade = GradientTexture2D.new()
	_shade.gradient = Gradient.new()
	_shade.gradient.set_color(0, Color(UiKit.CARD, 1.0))
	_shade.gradient.set_color(1, Color(UiKit.CARD, 0.0))
	_shade.width = 4
	_shade.height = 64
	_shade.fill_to = Vector2(0, 1)


func _label(parent: Node, weight: int, colour: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## Starts with the first item.
func start() -> void:
	if items.is_empty():
		return
	playing = true
	_bed.stream = _take(BED) as AudioStream
	if _bed.stream != null and not _silent():
		_bed.play()
	_begin(0)
	create_tween().tween_property(self, "modulate:a", 1.0, FADE)


static func _silent() -> bool:
	return DisplayServer.get_name() == "headless"


# --- the items ---------------------------------------------------------------------------------

static func pictures(item: Dictionary) -> PackedStringArray:
	var out := PackedStringArray([ART % (str(item["id"]) + "_bg")])
	for k in (item["layers"] as Array).size():
		out.append(ART % ("%s_%d" % [item["id"], k + 1]))
	return out


static func voices(item: Dictionary) -> PackedStringArray:
	return PackedStringArray([VOICE % [item["id"], "pl"], VOICE % [item["id"], "en"]])


## Whether item `i` can come up; past the last one there is nothing to wait for.
func _in(i: int) -> bool:
	if i >= items.size():
		return true
	for path in pictures(items[i]):
		if _waiting.has(path) and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return true


func _take(path: String) -> Resource:
	if not _waiting.has(path):
		return load(path) if ResourceLoader.exists(path) else null
	_waiting.erase(path)
	return ResourceLoader.load_threaded_get(path)


func _begin(i: int) -> void:
	index = i
	var item: Dictionary = items[i]
	var pics := {"item": item, "bg": null, "layers": []}
	var paths := pictures(item)
	for k in paths.size():
		var tex := _take(paths[k]) as Texture2D
		if k == 0:
			pics["bg"] = tex
		elif tex != null:
			pics["layers"].append([tex, item["layers"][k - 1]])
	_before = _shown
	_shown = pics
	_fade = 0.0 if not _before.is_empty() else 1.0
	_move = 0.0
	_t0 = Time.get_ticks_msec()
	_write()
	_speak_in = 2  # the picture is drawn first
	_voice.stop()
	queue_redraw()


## The item's words and voice in the language now; a language picked mid-item starts its sentence again.
func say_again() -> void:
	if index < 0:
		return
	_write()
	if playing:
		_voice.stop()
		_speak_in = 1
		_t0 = Time.get_ticks_msec()


func _speak() -> void:
	_voice_end = 0
	var path := VOICE % [items[index]["id"], Lang.code]
	if _silent() or not ResourceLoader.exists(path):
		return
	_voice.stream = _take(path)
	_voice.play()
	_voice_end = Time.get_ticks_msec() + int(_voice.stream.get_length() * 1000.0)


## The item up now has been read to its end.
func _read() -> bool:
	var now := Time.get_ticks_msec()
	return _speak_in < 0 and now >= maxi(_t0 + int(ITEM_S * 1000.0), _voice_end + int(PAUSE * 1000.0))


## A tap on the picture (or Enter): the next item now.
func next(how := "tapped") -> void:
	if not playing or index < 0 or not _in(index + 1):
		return
	_note(how)
	if index + 1 < items.size():
		_begin(index + 1)
	else:
		playing = false
		_words_out()
		finished.emit()


## SKIP (or Esc): the news goes, the title is as on every other launch.
func skip() -> void:
	if not playing:
		return
	_note("skipped")
	playing = false
	leave()


## Fades out with the sound and goes.
func leave() -> void:
	set_process(false)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "modulate:a", 0.0, GONE)
	tw.tween_property(_voice, "volume_db", -40.0, GONE)
	tw.tween_property(_bed, "volume_db", -60.0, GONE)
	tw.chain().tween_callback(queue_free)


## The game begins: what is still open goes into the report, the sound fades with the title.
func close() -> void:
	if playing:
		_note("start")
		playing = false
	var tw := create_tween().set_parallel()
	tw.tween_property(_voice, "volume_db", -40.0, GONE)
	tw.tween_property(_bed, "volume_db", -60.0, GONE)


func _note(how: String) -> void:
	report.append({"i": index + 1, "id": str(items[index]["id"]), "how": how, "ms": Time.get_ticks_msec() - _t0})


# --- the drawing -------------------------------------------------------------------------------

func _process(dt: float) -> void:
	var step := minf(dt, STEP)
	_move += step
	_clock += step
	if _fade < 1.0:
		_fade = minf(_fade + step / FADE, 1.0)
		if _fade >= 1.0:
			_before = {}
	if _speak_in > 0:
		_speak_in -= 1
	elif _speak_in == 0:
		_speak_in = -1
		_speak()
	if playing and _read() and _in(index + 1):
		next("watched")
	queue_redraw()


func _draw() -> void:
	if not _before.is_empty():
		_picture(_before, 1.0, 1.0)
	if not _shown.is_empty():
		_picture(_shown, clampf(_move / ITEM_S, 0.0, 1.0), _fade)
	draw_texture_rect(_shade, Rect2(0.0, 0.0, size.x, size.y * SHADE_TOP[0]), false, Color(1, 1, 1, SHADE_TOP[1]))
	draw_set_transform(Vector2(0.0, size.y), 0.0, Vector2(1.0, -1.0))
	draw_texture_rect(_shade, Rect2(0.0, 0.0, size.x, size.y * SHADE_BOTTOM[0]), false, Color(1, 1, 1, SHADE_BOTTOM[1]))
	draw_set_transform(Vector2.ZERO)


## One picture at `u` (0..1 of its item): it covers the screen round its `focus`, pushed in slowly, and the layers go
## their way over it, from their first place to their last ([x, y in the picture's pixels, scale]). A layer with `puffs`
## [how many, seconds] is drawn that many times, one after another along its way, thin at both ends (smoke); one with
## `flash` [times a second, share of a turn] shines and goes out (blue lights).
func _picture(p: Dictionary, u: float, alpha: float) -> void:
	var bg: Texture2D = p["bg"]
	if bg == null:
		return
	var item: Dictionary = p["item"]
	var tint := Color(1, 1, 1, alpha)
	var art := bg.get_size()
	var k := maxf(size.x / art.x, size.y / art.y) * (1.0 + PUSH * u)
	var focus: Array = item["focus"]
	var at := Vector2(size.x * 0.5 - float(focus[0]) * k, size.y * 0.5 - float(focus[1]) * k)
	at = Vector2(clampf(at.x, size.x - art.x * k, 0.0), clampf(at.y, size.y - art.y * k, 0.0))
	draw_texture_rect(bg, Rect2(at, art * k), false, tint)
	for row: Array in p["layers"]:
		var tex: Texture2D = row[0]
		var l: Dictionary = row[1]
		if l.has("puffs"):
			for n in int(l["puffs"][0]):
				var w := fposmod(_clock / float(l["puffs"][1]) + float(n) / float(l["puffs"][0]), 1.0)
				_layer(tex, l, at, k, w, 0.0, Color(1, 1, 1, alpha * minf(w * 5.0, 1.0) * (1.0 - w * w)))
			continue
		if l.has("flash"):
			var on := sin(TAU * (_clock * float(l["flash"][0]) + float(l["flash"][1])))
			tint.a = alpha * smoothstep(-0.1, 0.5, on)
		else:
			tint.a = alpha
		var bob: Array = l.get("bob", [0.0, 0.0])
		var v := u
		if l.has("pop"):  # comes up quickly, then stays: [its second, how long]
			v = 1.0 - pow(1.0 - clampf((u * ITEM_S - float(l["pop"][0])) / float(l["pop"][1]), 0.0, 1.0), 3.0)
		_layer(tex, l, at, k, v, float(bob[0]) * sin(TAU * float(bob[1]) * u * ITEM_S), tint)


## One layer at `v` (0..1) of its way, `lift` pixels lower.
func _layer(tex: Texture2D, l: Dictionary, at: Vector2, k: float, v: float, lift: float, tint: Color) -> void:
	var from: Array = l["from"]
	var to: Array = l["to"]
	var s := lerpf(from[2], to[2], v)
	var full := tex.get_size()
	var middle := Vector2(l["at"][0], l["at"][1]) + full * 0.5 + Vector2(lerpf(from[0], to[0], v), lerpf(from[1], to[1], v) + lift)
	draw_texture_rect(tex, Rect2(at + (middle - full * s * 0.5) * k, full * s * k), false, tint)


## The place and the words, on the side of the picture that is quiet (`side`).
func _write() -> void:
	if index < 0 or _panel == null:
		return
	var item: Dictionary = items[index]
	_place.text = Lang.pick(item["place"][0], item["place"][1])
	_words.text = Lang.pick(item["words"][0], item["words"][1])
	layout()


## Placed again after a new size of the screen (title.gd `_layout`).
func layout() -> void:
	if index < 0 or _panel == null:
		return
	var pad := UiKit.PAD * pt
	# The kit's card, a little clearer so the picture shows through, with a gold edge at the left only.
	var plate := UiKit.box(Color(UiKit.CARD, 0.82), UiKit.GOLD, pt, UiKit.R_SMALL, 0.0, UiKit.PAD * 0.75)
	plate.set_border_width_all(0)
	plate.border_width_left = maxi(int(3.0 * pt), 2)
	plate.content_margin_left = pad
	plate.content_margin_right = pad
	_panel.add_theme_stylebox_override("panel", plate)
	_place.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_SUB, pt))
	_words.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_NAME, pt))
	_panel.reset_size()
	var right: bool = items[index]["side"] == "right"
	var w := _panel.get_combined_minimum_size()
	_panel.position = Vector2(safe.end.x - w.x if right else safe.position.x, top_right if right else safe.position.y + 10.0 * pt)


func _words_out() -> void:
	create_tween().tween_property(_panel, "modulate:a", 0.0, FADE)


## What was asked for and never shown or said (a skip, an early start, the other language) is taken off the loader, or it
## would keep it.
func _exit_tree() -> void:
	drop()


func drop() -> void:
	for path: String in _waiting.keys():
		_take(path)
