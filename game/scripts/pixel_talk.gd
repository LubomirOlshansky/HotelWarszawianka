class_name PixelTalk
extends PixelScene
## Someone who talks and asks, face to face (F 2026-12-24: "a pixel bouncer at the door of Smolna"): the big
## face on the left of the picture, the words and up to three answers on the right, over the stopped game.
## Four short films of the same face carry it: <face>_wait goes round while the player thinks, <face>_ask
## speaks, <face>_good and <face>_bad answer the answer. An activity shows it with `show_talk` (activity.gd),
## calls `ask`, hears `answered` once the face has reacted, and asks again or `close`s it. How to draw one:
## skill `pixel-scene`. Touch, keys and the pad work; ✕, Esc, B and Back leave (LEFT).

signal answered(i: int)

const MOODS: Array[String] = ["wait", "ask", "good", "bad"]
## `answered` with this: the player walked away.
const LEFT := -1
## The words' side of the picture begins at this share of its width, and is never narrower than MIN_W points.
const SIDE := 0.53
const MIN_W := 270.0

var face := ""
var question: Array = []
var answers: Array = []
var buttons: Array[Button] = []
var leave: Button
## The answer that pleases (-1: an answer without a mood, the talk just goes on), and the one taken.
var _right := -1
var _taken := LEFT
var _count := ""
var _speaker := ""
var _reels := {}
var _queue: Array[String] = []
var _side: Control
var _list: VBoxContainer
## The screen the words were laid out for.
var _laid := Vector2.ZERO
var _pt := 1.0


## All four films of `name` are there.
static func there(name: String) -> bool:
	return ready_of(_films(name)).size() == MOODS.size()


static func _films(name: String) -> Array[String]:
	var out: Array[String] = []
	for m in MOODS:
		out.append("%s_%s" % [name, m])
	return out


func _init(name := "", talk: Node = null) -> void:
	super([] as Array[String], talk)
	face = name
	if there(name):
		for f in _films(name):
			_reels[f] = load(ART % f)


func _ready() -> void:
	_side = Control.new()
	_side.set_anchors_preset(Control.PRESET_FULL_RECT)
	_side.mouse_filter = Control.MOUSE_FILTER_STOP  # no finger reaches what is under the talk
	super()
	_skip.visible = false
	add_child(_side)
	if not question.is_empty():
		_build()


## `who` says `words` [pl, en] and waits for one of `choices` ([pl, en] each). `right`: the choice that
## pleases them; -1: `answered` comes at once, the face stays calm. `count`: "2/3" beside the name.
func ask(who: String, words: Array, choices: Array, right := -1, count := "") -> void:
	_speaker = who
	question = words
	answers = choices
	_right = right
	_count = count
	_taken = LEFT
	_queue.assign([face + "_ask"])
	if is_node_ready():
		_build()
		_next()


## Nothing more to say: the game goes on.
func close() -> void:
	_end()


## The next film of the face: what is due, else it waits. The reaction shown to its end is the answer.
func _next() -> void:
	if _over:
		return
	if _taken != LEFT and _queue.is_empty():
		var i := _taken
		_taken = LEFT
		_queue.clear()
		_play(face + "_wait")
		answered.emit(i)
		return
	_play(_queue.pop_front() if not _queue.is_empty() else face + "_wait")


func _play(film: String) -> void:
	_start(film, _reels[film], {"hold": 0.0})


func _lay_out() -> void:
	super()
	if _side != null and _side.is_inside_tree() and not question.is_empty() and get_viewport().get_visible_rect().size != _laid:
		_build.call_deferred()


func _build() -> void:
	var size := get_viewport().get_visible_rect().size
	var at := ScreenPoints.measure(size)
	var safe: Rect2 = at["safe"]
	var pt: float = at["pt"]
	_laid = size
	_pt = pt
	for c in _side.get_children():
		_side.remove_child(c)
		c.queue_free()
	buttons.clear()
	_side.theme = UiKit.theme(pt)
	var edge := 14.0 * pt
	var x := minf(_picture.position.x + _picture.size.x * SIDE, safe.end.x - edge - MIN_W * pt)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	_side.add_child(_list)
	var top := HBoxContainer.new()
	_list.add_child(top)
	var who := Label.new()
	who.text = (_words("who_" + _speaker).to_upper() + (" · " + _count if _count != "" else ""))
	who.add_theme_font_override("font", UiKit.font_for(600))
	who.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_BODY, pt))
	who.add_theme_color_override("font_color", TINTS.get(_speaker, UiKit.GOLD))
	who.add_theme_color_override("font_outline_color", BARS)
	who.add_theme_constant_override("outline_size", UiKit.px(4.0, pt))
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(who)
	leave = UiKit.icon_button("close", pt)
	leave.focus_mode = Control.FOCUS_ALL
	leave.pressed.connect(_leave)
	top.add_child(leave)
	var said := PanelContainer.new()
	said.add_theme_stylebox_override("panel", UiKit.card(pt, 12.0))
	_list.add_child(said)
	var words := Label.new()
	words.text = Lang.pick(str(question[0]), str(question[1]))
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_font_override("font", UiKit.font_for(600))
	words.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_SCREEN, pt))
	words.add_theme_color_override("font_color", UiKit.INK)
	said.add_child(words)
	for i in answers.size():
		var b := Button.new()
		b.text = Lang.pick(str(answers[i][0]), str(answers[i][1]))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiKit.style_button(b, UiKit.Kind.SECONDARY, pt, UiKit.T_BODY, UiKit.R_CARD, true)
		b.custom_minimum_size.y = 48.0 * pt
		b.pressed.connect(pick.bind(i))
		_list.add_child(b)
		buttons.append(b)
	_list.position = Vector2(x, 0.0).round()
	_list.size = Vector2(safe.end.x - edge - x, 0.0)
	_place(safe)
	_place.call_deferred(safe)  # the wrapped lines know their height a moment later
	_focus.call_deferred()


func _focus() -> void:
	if not buttons.is_empty() and buttons[0].is_inside_tree():
		buttons[0].grab_focus()


## The words stand in the middle of the safe height.
func _place(safe: Rect2) -> void:
	if is_instance_valid(_list) and _list.is_inside_tree():
		_list.size.y = 0.0
		_list.position.y = roundf(safe.position.y + maxf(0.0, safe.size.y - _list.get_combined_minimum_size().y) * 0.5)


## An answer: the button shows it, the face reacts, then `answered` comes.
func pick(i: int) -> void:
	if _over or _taken != LEFT or _age < GRACE or i < 0 or i >= answers.size():
		return
	for k in buttons.size():
		buttons[k].mouse_filter = Control.MOUSE_FILTER_IGNORE
		if k == i:
			UiKit.style_button(buttons[k], UiKit.Kind.SELECTED, _pt, UiKit.T_BODY, UiKit.R_CARD, true)
		else:
			buttons[k].disabled = true
			buttons[k].modulate.a = 0.35
	if _right < 0:
		answered.emit(i)
		return
	_taken = i
	_queue.assign([face + ("_good" if i == _right else "_bad")])
	_next()


func _leave() -> void:
	if not _over and _age >= GRACE:
		_taken = LEFT
		answered.emit(LEFT)


## A tap beside the buttons skips nothing: this one waits for an answer.
func skip() -> void:
	_leave()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()


## The city under the talk gets no key or button; what goes up passes (activity.gd let go of all it held).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed():
		get_viewport().set_input_as_handled()
