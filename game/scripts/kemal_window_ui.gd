extends Node
## SZYBA, the Tajny klient's payoff at Kemal's window, drawn (kemal_window.gd's beats, tajny_klient.gd
## owns the mission and holds the city): the winner's hand sticks MLASK on the glass, twenty minutes
## later the queue runs down Aleje with a boar in it, Kemal sheds one tear, the boar gets the spire,
## and the receipt. The pictures are kemal_scene.gd's, the words scene_strip.gd's.
##
## Touch: a tap anywhere, a hold on × skips to the receipt. Keys: Space or Enter a tap, Esc held the
## skip. A pad: A and B. Access.calm: no shake.
##
## Cost: kemal_scene.gd's few textured rects and the labels; nothing runs while it is closed.

const Win := preload("res://scripts/kemal_window.gd")
const Scene := preload("res://scripts/kemal_scene.gd")
const Strip := preload("res://scripts/scene_strip.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")

const WIPE_S := 0.45
## The slap's three pictures: the hand goes, is on the glass, and leaves (s into SLAP).
const THROW_S := 0.2
const PRESS_S := 0.5
## The high five: the hands meet (s into FIVE).
const MEET_S := 0.22
## Where each hand's cell stands on the glass (art px).
const HANDS := {
	Scene.Hand.STICKER: Vector2(143, 46), Scene.Hand.THROW: Vector2(172, 61), Scene.Hand.SLAP: Vector2(146, 50),
	Scene.Hand.AFTER: Vector2(165, 50),
}
const KEBABULO_FACE := "res://art/tasting2/bust.png"
const SHOUT_PT := 58.0
## The receipt's width (points).
const RECEIPT_W := 300.0

## Closed after the receipt: kemal_window.gd `result()`.
signal finished(result: Dictionary)

var win: Win
var inside := false
var auto_play := false
var log_on := false
## (name) -> void: a UI cue (hud.gd cue); empty in checks.
var cue := Callable()
var scene: Scene
var strip: Strip

var _layer: CanvasLayer
var _dim: ColorRect
var _dark: ColorRect
var _shout: Label
var _receipt: PanelContainer
var _kebabulo: AtlasTexture
var _t := 0.0
var _wipe := 1.0
var _leaving := false
var _skip_held := false
var _back_skip_until := -INF
var _key_skip := false
var _pad_skip := false
var _last_phase := -1
var _slapped := false


func _ready() -> void:
	set_process(false)


# --- in and out ---------------------------------------------------------------------------------

## `spec` as kemal_window.gd's `_init`.
func open(spec: Dictionary) -> void:
	if _layer == null:
		_build()
	win = Win.new(spec)
	win.auto_play = auto_play
	_t = 0.0
	_wipe = 1.0
	_leaving = false
	_skip_held = false
	_key_skip = false
	_pad_skip = false
	_back_skip_until = -INF
	_last_phase = -1
	_slapped = false
	inside = true
	_layer.visible = true
	set_process(true)
	_show()
	strip.lay_out()
	_log("open: %s" % ("won" if win.won else "kebabulo won"))


## Taken down at once by its owner (the run dropped): no `finished`.
func hide_now() -> void:
	inside = false
	set_process(false)
	if _layer != null:
		_layer.visible = false


func _close() -> void:
	hide_now()
	_log("done: " + win.summary())
	finished.emit(win.result())


func _log(text: String) -> void:
	if log_on:
		print("kemal window: " + text)


func _cue(n: String) -> void:
	if cue.is_valid():
		cue.call(n)


static func _w(tag: String) -> String:
	return shown(Win.say(tag))


## A pair [pl, en] in the player's language, without the quotation marks round a spoken line.
static func shown(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1])).trim_prefix("„").trim_suffix("”").trim_prefix("\"").trim_suffix("\"")


# --- building -----------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	scene = Scene.new()
	_layer.add_child(scene)
	scene.load_art()
	_dim = _shade()
	_shout = Label.new()
	_shout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shout.add_theme_font_override("font", UiKit.title_font())
	_shout.add_theme_color_override("font_color", UiKit.GOLD)
	_shout.add_theme_color_override("font_outline_color", UiKit.ON_GOLD)
	_layer.add_child(_shout)
	_receipt = PanelContainer.new()
	_receipt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_receipt)
	strip = Strip.new()
	_layer.add_child(strip)
	_dark = _shade()
	_kebabulo = AtlasTexture.new()
	_kebabulo.atlas = load(KEBABULO_FACE)
	_kebabulo.region = Rect2(6, 0, 76, 73)
	_layer.visible = false
	if is_inside_tree():
		get_viewport().size_changed.connect(_resized)


func _shade() -> ColorRect:
	var r := ColorRect.new()
	r.color = UiKit.NIGHT_CARD
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(r)
	return r


func _resized() -> void:
	if not inside:
		return
	strip.lay_out()
	if win.phase >= Win.Phase.PARAGON:
		_write_receipt()


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside:
		return
	_t += dt
	if _leaving:
		_wipe = minf(1.0, _wipe + dt / WIPE_S)
		if _wipe >= 1.0:
			_close()
			return
	else:
		win.tick(dt, _skip_held or _key_skip or _pad_skip)
		_wipe = clampf(1.0 - win.total / Win.IN_S, 0.0, 1.0) if win.phase == Win.Phase.IN else 0.0
		if win.done():
			_leaving = true
	_react()
	_show()


## The sounds as the beats go by.
func _react() -> void:
	if win.phase == Win.Phase.SLAP and win.t >= THROW_S and not _slapped:
		_slapped = true
		_cue("checkpoint")
		Access.buzz(80, 1.0)
	var p := int(win.phase)
	if p == _last_phase:
		return
	_last_phase = p
	match win.phase:
		Win.Phase.READY:
			_cue("voice_kebabulo")
		Win.Phase.FIVE:
			Access.buzz(60, 0.8)
		Win.Phase.QUEUE:
			_cue("scene_cheer")
		Win.Phase.CRY:
			_cue("voice_kemal")
		Win.Phase.SPIRE:
			_cue("boar")
		Win.Phase.PARAGON:
			_cue("win")
			_write_receipt()
	_log(str(Win.Phase.keys()[p]).to_lower() + (" (skipped)" if win.skipped else ""))


## The picture and the words of this moment.
func _show() -> void:
	if not is_inside_tree():
		return
	var ph := win.phase
	var t := win.t
	var last := ph >= Win.Phase.SPIRE
	scene.shot = Scene.Shot.INSIDE if last else (Scene.Shot.OUTSIDE if ph == Win.Phase.QUEUE else Scene.Shot.GLASS)
	scene.late = ph >= Win.Phase.CRY
	scene.full = true
	scene.far_pose = 7
	scene.pose = Scene.Pose.ARMS
	scene.boar = -1 if not last else (0 if ph == Win.Phase.SPIRE and t < 1.6 else 1)
	scene.stuck = ph > Win.Phase.SLAP or (ph == Win.Phase.SLAP and t >= THROW_S)
	scene.face = Scene.Face.CALM if ph < Win.Phase.SLAP else (Scene.Face.TEAR if ph == Win.Phase.CRY and t > 0.7 else Scene.Face.MOVED)
	scene.tear = clampi(int((t - 1.0) * 7.0), 0, 9)
	scene.ours = []
	scene.theirs = []
	_hands()
	var hit := ph == Win.Phase.SLAP and t >= THROW_S and t < THROW_S + 0.12
	scene.shake = Vector2(0, 2) if hit and not Access.calm else Vector2.ZERO
	var screen := _dark.get_viewport_rect().size
	scene.show_at(_t, screen)
	_dark.visible = _wipe > 0.0
	_dark.modulate.a = ceilf(_wipe * 4.0) / 4.0
	_dim.visible = ph >= Win.Phase.PARAGON
	_dim.modulate.a = 0.6
	_receipt.visible = ph >= Win.Phase.PARAGON
	_say(screen)


## The hand with the sticker is the winner's; after Kebabulo's, the two of them meet.
func _hands() -> void:
	var hand := -1
	var at := Vector2.ZERO
	match win.phase:
		Win.Phase.IN, Win.Phase.READY:
			hand = Scene.Hand.STICKER
			at.y = 1.0 if sin(_t * 5.0) > 0.0 else 0.0
		Win.Phase.SLAP:
			hand = Scene.Hand.THROW if win.t < THROW_S else (Scene.Hand.SLAP if win.t < PRESS_S else Scene.Hand.AFTER)
		Win.Phase.FIVE:
			var gap := roundf(34.0 * clampf(1.0 - win.t / MEET_S, 0.0, 1.0))
			scene.theirs = [Scene.Hand.OPEN, 108.0 - gap, 62.0]
			scene.ours = [Scene.Hand.OPEN, 170.0 + gap, 60.0]
	if hand < 0:
		return
	at += HANDS[hand]
	if win.won:
		scene.ours = [hand, at.x, at.y]
	else:
		scene.theirs = [hand, at.x, at.y]


func _say(screen: Vector2) -> void:
	var middle := ""
	var names: Array[String] = []
	match win.phase:
		Win.Phase.READY:
			strip.say(_w("name_kebabulo"), shown(win.line), UiKit.GO, _kebabulo)
			names = [_w("tap_slap" if win.won else "tap_five")]
		Win.Phase.CRY:
			strip.say(_w("name_kemal"), shown(win.cry))
		Win.Phase.SPIRE:
			strip.say(_w("name_kemal"), _w("spire"))
		_:
			strip.say("", "")
			if win.phase == Win.Phase.QUEUE:
				middle = _w("later")
			elif win.phase == Win.Phase.PARAGON and win.t >= Win.CARD_S:
				names = [_w("btn_next")]
	strip.buttons(names)
	strip.chips("", middle)
	strip.skip(_w("skip") if win.phase < Win.Phase.PARAGON else "")
	strip._skip.modulate.a = 0.65 + 0.35 * sin(_t * 20.0) if _t < _back_skip_until else 1.0
	var word := ""
	if win.phase == Win.Phase.SLAP and win.t >= THROW_S:
		word = "plask"
	elif win.phase == Win.Phase.FIVE and win.t >= MEET_S:
		word = "piona"
	_shout.visible = word != ""
	if word != "":
		_shout.text = _w(word)
		_shout.add_theme_font_size_override("font_size", roundi(SHOUT_PT * strip.pt))
		_shout.add_theme_constant_override("outline_size", roundi(12.0 * strip.pt))
		_shout.reset_size()
		_shout.position = Vector2(minf(screen.x * 0.80 - _shout.size.x * 0.5, strip.safe.end.x - _shout.size.x - 12.0 * strip.pt),
				strip.safe.position.y + 34.0 * strip.pt)


# --- the receipt --------------------------------------------------------------------------------

## PARAGON on its paper, in the middle of the screen.
func _write_receipt() -> void:
	for c in _receipt.get_children():
		_receipt.remove_child(c)
		c.queue_free()
	var pt := strip.pt
	_receipt.add_theme_stylebox_override("panel", UiKit.box(UiKit.PAPER, UiKit.PAPER_LINE, pt, 4.0, 1.0, 14.0))
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", roundi(2.0 * pt))
	_receipt.add_child(rows)
	for r: Array in receipt_rows(win):
		match str(r[0]):
			"sep":
				var line := ColorRect.new()
				line.color = UiKit.PAPER_LINE
				line.custom_minimum_size.y = maxf(1.0, roundf(pt))
				line.mouse_filter = Control.MOUSE_FILTER_IGNORE
				rows.add_child(line)
			"pair":
				var both := HBoxContainer.new()
				both.mouse_filter = Control.MOUSE_FILTER_IGNORE
				rows.add_child(both)
				var left := _printed(both, str(r[1]), 13.0, 500)
				left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_printed(both, str(r[2]), 13.0, 700)
			"title":
				_printed(rows, str(r[1]), 20.0, 800).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			"badge":
				_printed(rows, "★ " + str(r[1]), 13.0, 800).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_:
				var l := _printed(rows, str(r[1]), 12.0, 500)
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				l.add_theme_color_override("font_color", UiKit.PAPER_SUB)
				# a long one goes on to a second line, whose height has to be counted before the first frame
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.size = Vector2((RECEIPT_W - 30.0) * pt, 0.0)
				l.custom_minimum_size.y = l.get_line_count() * l.get_line_height()
	var width := RECEIPT_W * pt
	_receipt.custom_minimum_size.x = width
	_receipt.reset_size()
	var screen := strip.get_viewport_rect().size
	_receipt.position = Vector2((screen.x - width) * 0.5, (screen.y - _receipt.get_combined_minimum_size().y) * 0.5).round()


func _printed(parent: Node, text: String, points: float, weight: int) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_font_size_override("font_size", roundi(points * strip.pt))
	l.add_theme_color_override("font_color", UiKit.PAPER_INK)
	parent.add_child(l)
	return l


## The receipt's rows for `w`: [kind, text(, value)].
static func receipt_rows(w: Win) -> Array:
	var rows: Array = [["title", shown(w.title)], ["small", _w("sign") + " · " + _w("r_place")], ["sep"],
			["pair", shown(w.order), _w("r_qty")], ["pair", _w("r_grade"), w.grade], ["sep"],
			["pair", _w("r_pay"), _w("r_zl").format({"n": w.pay})], ["pair", _w("r_respect"), "+%d" % w.respect]]
	if not w.badges.is_empty() or not w.leak.is_empty():
		rows.append(["sep"])
	for b: Array in w.badges:
		rows.append(["badge", shown(b)])
	if w.leak.size() >= 2:
		rows.append(["small", shown(w.leak)])
	rows.append_array([["sep"], ["small", _w("r_note")]])
	return rows


# --- touch --------------------------------------------------------------------------------------

func _notification(what: int) -> void:
	if not inside:
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_skip_held = false
		_key_skip = false
		_pad_skip = false
		win.skip_t = 0.0
		_back_skip_until = -INF
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and not _leaving:
		if win.phase == Win.Phase.PARAGON:
			_tap()
		elif win.phase < Win.Phase.PARAGON and _t < _back_skip_until:
			_back_skip_until = -INF
			win.skip()
		elif win.phase < Win.Phase.PARAGON:
			_back_skip_until = _t + 2.0


func _input(event: InputEvent) -> void:
	if not inside or _leaving or win == null:
		return
	var vp := get_viewport()
	# Astra bug hunt 2026-12-07 C08: A taps the scene and B uses the existing hold-to-skip.
	if event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		if button.button_index == JOY_BUTTON_B:
			_pad_skip = button.pressed
		if button.pressed and (button.button_index == JOY_BUTTON_A
				or (button.button_index == JOY_BUTTON_B and win.phase == Win.Phase.PARAGON)):
			_tap()
		vp.set_input_as_handled()
	elif event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.index != 0:
			return
		if e.pressed:
			if strip.skip_at(e.position):
				_skip_held = true
			else:
				_tap()
		else:
			_skip_held = false
		vp.set_input_as_handled()
	elif event is InputEventScreenDrag:
		vp.set_input_as_handled()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.echo:
			return
		if k.keycode == KEY_ESCAPE:
			_key_skip = k.pressed
		elif k.pressed and (k.keycode == KEY_SPACE or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER):
			_tap()
		vp.set_input_as_handled()


func _tap() -> void:
	if win.tap():
		_cue("tick")
