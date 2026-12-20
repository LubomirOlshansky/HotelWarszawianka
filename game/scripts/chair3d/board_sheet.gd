extends Control
## Local Promotion List. Filters share one column, with the player's rank pinned outside the visible rows.

const Words := preload("res://scripts/chair3d/words.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const LIMIT := 25
const ROW_PT := 32.0
const PREVIOUS := "previous"
const FILTERS := ["intern", "specialist", "director", PREVIOUS]

var view: Node
var layout := Layout.new()
var motion := Motion.new()
var focused := ""
var _hits: Dictionary[String, Rect2] = {}
var _boards := {}
var _bests := {}
var _mine := ""
var _level := Words.CupRules.DEFAULT_LEVEL
var _duel := false
var _first := 0
var _last := 0
var _max_first := 0
var _pinned := -1
var _drag_id := -1
var _drag_y := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600])
	resized.connect(queue_redraw)
	visibility_changed.connect(cancel_motion)


func show_boards(boards: Dictionary, previous: Array, mine: String, level: String, duel: bool, bests: Dictionary) -> void:
	_boards = boards.duplicate()
	_boards[PREVIOUS] = previous
	_bests = bests
	_mine = mine
	_level = level
	_duel = duel
	_first = 0
	visible = true
	queue_redraw()


func _board_key() -> String:
	return PREVIOUS if _level == PREVIOUS else "%s_%d" % [_level, int(_duel)]


func _draw() -> void:
	layout.update(size)
	var g := layout.board()
	var board_key := _board_key()
	var rows: Array = _boards.get(board_key, [])
	layout.menu_sheet(self, g["sheet"])
	_hits.clear()
	layout.label(self, g["heading"], Words.w("promotion_list"), UiKit.T_SCREEN, UiKit.INK,
		HORIZONTAL_ALIGNMENT_LEFT, 2, 600, false, 0, true)
	for filter: String in FILTERS:
		_button(g, filter, Words.w("cup_" + filter), _level == filter)
	if _level != PREVIOUS:
		_button(g, "modifier", Words.w("two_challengers" if _duel else "standard"), _duel)
	var bests: Array = _bests.get(board_key, [INF, INF])
	var summary := Words.w("this_device_only")
	if is_finite(bests[0]) or is_finite(bests[1]):
		summary = Words.w("cup_board_bests") % [Words.clock(bests[0]), Words.clock(bests[1])]
	layout.label(self, g["summary"], summary, UiKit.T_META, UiKit.SUB,
		HORIZONTAL_ALIGNMENT_LEFT, 1, 500, false, 0, true)

	var area := g["rows"]
	var height := ROW_PT * layout.pt
	var capacity := clampi(floori(area.size.y / height), 1, 10)
	var mine := rows.find_custom(func(row: Dictionary) -> bool: return row.name == _mine)
	_max_first = maxi(0, rows.size() - capacity)
	if capacity > 1 and mine >= 0 and mine < _max_first:
		_max_first += 1
	_first = clampi(_first, 0, _max_first)
	_last = mini(_first + capacity, rows.size())
	_pinned = mine if mine >= 0 and (mine < _first or mine >= _last) and capacity > 1 else -1
	if _pinned >= 0:
		_last = mini(_first + capacity - 1, rows.size())
	for i in range(_first, _last):
		_draw_row(area, height, i - _first, i, rows[i])
	if _pinned >= 0:
		_draw_row(area, height, capacity - 1, _pinned, rows[_pinned])
	if rows.is_empty():
		layout.label(self, area, Words.w("cup_previous_empty" if _level == PREVIOUS else "finish_a_cup_first"),
			UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER, 2, 600, false, 0, true)
	_button(g, "close", Words.w("back"), false, true, true)
	if rows.size() > capacity:
		_button(g, "prev", "‹", false, _first > 0)
		_button(g, "next", "›", false, _first < _max_first)
		layout.label(self, g["range"], "%d–%d / %d" % [_first + 1, _last, rows.size()],
			UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_row(area: Rect2, height: float, slot: int, rank: int, row: Dictionary) -> void:
	var pt := layout.pt
	var r := Layout.snap(Rect2(area.position + Vector2(0, slot * height), Vector2(area.size.x, height - 2 * pt)))
	var me: bool = row.name == _mine
	layout.panel(self, r, UiKit.GOLD_TINT if me else UiKit.RAISED, UiKit.R_SMALL)
	var line := Rect2(r.position + Vector2(6 * pt, 0), Vector2(r.size.x - 12 * pt, r.size.y))
	var time_w := 94 * pt
	var detail_w := minf(line.size.x * .37, 200 * pt)
	var name_box := Rect2(line.position, Vector2(line.size.x - time_w - detail_w, line.size.y))
	layout.label(self, name_box, "%d. %s" % [rank + 1, row.name], UiKit.T_META, UiKit.GOLD if me else UiKit.INK)
	var detail := Rect2(name_box.end.x, line.position.y, detail_w, line.size.y)
	layout.label(self, detail, Words.list("chairs")[row.chair], UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_RIGHT)
	layout.label(self, line, Words.clock_ms(row.lap), UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)


func _button(g: Dictionary[String, Rect2], key: String, title: String, selected: bool, enabled := true, primary := false) -> void:
	layout.button(self, g[key], title, primary, enabled, selected or focused == key,
		motion.inset(key, view != null and view.motion_reduced()), "", "", 1.0, false, UiKit.T_META)
	if enabled:
		_hits[key] = g[key]


func cancel_motion() -> void:
	motion.clear()
	focused = ""
	_drag_id = -1
	queue_redraw()


func _process(dt: float) -> void:
	if visible and not motion.button.is_empty():
		motion.step(dt, view != null and view.motion_reduced())
		queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_scroll(-1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		accept_event()
		return
	if ev is InputEventScreenTouch:
		if ev.pressed and layout.board()["rows"].has_point(ev.position):
			_drag_id = ev.index
			_drag_y = ev.position.y
		elif not ev.pressed and ev.index == _drag_id:
			_drag_id = -1
	elif ev is InputEventScreenDrag and ev.index == _drag_id:
		var height := ROW_PT * layout.pt
		var rows := int((_drag_y - ev.position.y) / height)
		if rows != 0:
			_scroll(rows)
			_drag_y -= rows * height
		accept_event()
		return
	var was := motion.source
	var action := motion.pointer(ev, _hits)
	if not action.is_empty():
		activate(action)
	if not was.is_empty() or not motion.source.is_empty():
		accept_event()
		queue_redraw()


func _scroll(by: int) -> void:
	_first = clampi(_first + by, 0, _max_first)
	queue_redraw()


func activate(action: String) -> void:
	if action in FILTERS:
		_level = action
		_first = 0
	elif action == "modifier":
		_duel = not _duel
		_first = 0
	elif action == "close":
		hide()
		if view != null:
			view.sheet_closed()
	elif action in ["prev", "next"]:
		var step := maxi(1, _last - _first)
		_scroll(step if action == "next" else -step)
	queue_redraw()
