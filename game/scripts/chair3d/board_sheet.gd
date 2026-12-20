extends Control
## The local Promotion List. Complete rows are paged at the current text size with the
## player's row highlighted on its page. Back returns through the floor's sheet contract.

const Words := preload("res://scripts/chair3d/words.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const LIMIT := 25

var view: Node
var layout := Layout.new()
var rows: Array = []
var mine := ""
var _page := 0
var _pages := 1
var _hits: Dictionary[String, Rect2] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600])
	resized.connect(queue_redraw)


func show_rows(list: Array, me: String) -> void:
	rows = list.slice(0, LIMIT)
	mine = me
	_page = 0
	visible = true
	queue_redraw()


func _draw() -> void:
	layout.update(size)
	var g := layout.board()
	var sheet := g["sheet"]
	var pt := layout.pt
	var x := sheet.position.x + Layout.PAD * pt
	var y := sheet.position.y
	var w := sheet.size.x - 2 * Layout.PAD * pt
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.SCRIM)
	layout.panel(self, sheet, UiKit.CARD, UiKit.R_SHEET, UiKit.EDGE, true)
	layout.label(self, Rect2(x, y + 8 * pt, w, 33 * pt), Words.w("top_25_fastest_laps"), UiKit.T_SCREEN)
	layout.label(self, Rect2(x, y + 42 * pt, w, 21 * pt), Words.w("this_device_only"), UiKit.T_LABEL, UiKit.SUB)
	_hits.clear()
	_hits["close"] = g["close"]
	layout.button(self, g["close"], Words.w("back"), true)
	if rows.is_empty():
		layout.label(self, g["rows"], Words.w("finish_a_cup_first"), UiKit.T_META, UiKit.SUB)
		return
	var area := g["rows"]
	var cols := 2 if area.size.x >= 540 * pt else 1
	var row_pt := 50.0 if layout.text_scale > 1.0 else 42.0
	var height := row_pt * pt
	var per_col := maxi(1, floori(area.size.y / height))
	var per_page := per_col * cols
	_pages = ceili(float(rows.size()) / per_page)
	_page = clampi(_page, 0, _pages - 1)
	var first := _page * per_page
	var cw := area.size.x / cols
	var chairs := Words.list("chairs")
	for i in range(first, mini(first + per_page, rows.size())):
		var j := i - first
		var col := j / per_col
		var r := Layout.snap(Rect2(area.position + Vector2(col * cw, (j % per_col) * height),
			Vector2(cw - 6 * pt, height - 3 * pt)))
		var row: Dictionary = rows[i]
		var name := str(row.get("name", ""))
		var me := name == mine
		layout.panel(self, r, UiKit.GOLD_TINT if me else UiKit.RAISED, UiKit.R_SMALL)
		var line := Layout.snap(Rect2(r.position + Vector2(6, 2) * pt, r.size - Vector2(12, 4) * pt))
		line.size.y *= .5
		var name_rect := Rect2(line.position, Vector2(line.size.x - 88 * pt, line.size.y))
		layout.label(self, name_rect, "%d. %s" % [i + 1, name], UiKit.T_META)
		var ms := int(row.get("lap", 0))
		layout.label(self, line, "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000],
			UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
		line.position.y += line.size.y
		layout.label(self, line, (Words.w("you") + " · " if me else "") + chairs[clampi(int(row.get("chair", 0)), 0, 5)],
			UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 1, 500)
	if _pages > 1:
		for key: String in ["prev", "next"]:
			var enabled := _page > 0 if key == "prev" else _page < _pages - 1
			layout.button(self, g[key], "‹" if key == "prev" else "›", false, enabled)
			if enabled:
				_hits[key] = g[key]
		var page := Rect2(g["prev"].end.x + 8 * pt, g["prev"].position.y,
			g["close"].position.x - g["prev"].end.x - 16 * pt, g["prev"].size.y)
		layout.label(self, page, Words.w("board_page") % [_page + 1, _pages],
			UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)


func _gui_input(ev: InputEvent) -> void:
	var at := Layout.press_at(ev)
	if at == Vector2.INF:
		return
	accept_event()
	for action: String in _hits:
		if _hits[action].has_point(at):
			press(action)
			return


func press(action: String) -> void:
	match action:
		"close":
			visible = false
			if view != null:
				view.sheet_closed()
		"prev", "next":
			_page = clampi(_page + (1 if action == "next" else -1), 0, _pages - 1)
			queue_redraw()
