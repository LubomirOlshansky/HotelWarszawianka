extends Control
## Circle Back's lift lobby. The HR file starts a mode and the side card shows local records
## and the current employee. Drawing and input use the same layout rectangles.

const Words := preload("res://scripts/chair3d/words.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const HOME_LIMIT := 5

var view: Node
var layout := Layout.new()
var rider_id := 8
var chair := 0
var best_lap := INF
var laps: Array = []
var trial_best := INF
var after_hours := false
## Art loaded so far, or -1 once the lobby is ready.
var loading := -1.0
var _hits: Dictionary[String, Rect2] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600], Words.w("wordmark_circle") + Words.w("wordmark_back"))
	resized.connect(queue_redraw)


func _draw() -> void:
	layout.update(size)
	var g := layout.menu()
	var card := g["card"]
	var pt := layout.pt
	var x := card.position.x + Layout.PAD * pt
	var y := card.position.y
	var w := card.size.x - 2 * Layout.PAD * pt
	layout.panel(self, card, UiKit.CARD, UiKit.R_SHEET, UiKit.EDGE, true)
	layout.label(self, Rect2(x, y + 12 * pt, w, 21 * pt), Words.w("goldmen_snacks").to_upper(), UiKit.T_LABEL, UiKit.SUB)
	for i in 2:
		var word := Words.w("wordmark_circle" if i == 0 else "wordmark_back")
		layout.label(self, Rect2(x, y + (29 + 45 * i) * pt, w, 53 * pt), word, UiKit.T_WORDMARK,
			UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 1, 700, true)
	layout.label(self, Rect2(x, y + 124 * pt, w, 28 * pt), Words.w("one_promotion_eight_applicants"),
		UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_hits.clear()
	var enabled := loading < 0.0
	if enabled:
		layout.button(self, g["race"], Words.w("time_trial" if after_hours else "race"), true)
		_hits["race"] = g["race"]
	else:
		layout.panel(self, g["race"], UiKit.RAISED)
		var bar := Rect2(g["race"].position + Vector2(8, 42) * pt,
			Vector2((g["race"].size.x - 16 * pt) * clampf(loading, 0.0, 1.0), 3 * pt))
		draw_rect(Layout.snap(bar), UiKit.OFFICE)
		layout.label(self, layout.inset(g["race"]), Words.w("loading_floor") % roundi(loading * 100),
			UiKit.T_BODY, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
	var trial := Words.w("time_trial")
	if not is_inf(trial_best):
		trial += "\n" + _clock(trial_best)
	for action: String in ["trial", "appeal", "garage", "board"]:
		var words: String = {"trial": trial, "appeal": Words.w("appeal"), "garage": Words.w("procurement"),
			"board": Words.w("promotion_list")}[action]
		layout.button(self, g[action], words, false, enabled)
		if enabled:
			_hits[action] = g[action]
	_draw_side(g)


func _draw_side(g: Dictionary[String, Rect2]) -> void:
	var side := g["side"]
	var pt := layout.pt
	var x := side.position.x + Layout.PAD * pt
	var y := side.position.y
	var w := side.size.x - 2 * Layout.PAD * pt
	layout.panel(self, side)
	layout.label(self, Rect2(x, y + 8 * pt, w, 30 * pt), Words.w("leaderboard"), UiKit.T_SCREEN)
	layout.label(self, Rect2(x, y + 37 * pt, w, 19 * pt), Words.w("fastest_lap_on_this_phone"),
		UiKit.T_LABEL, UiKit.SUB)
	if loading < 0.0:
		_hits["board_preview"] = g["board_preview"]
	var shown := mini(laps.size(), HOME_LIMIT)
	if shown == 0:
		layout.label(self, Rect2(x, y + 63 * pt, w, 46 * pt),
			Words.w("set_the_first_lap_record") if is_inf(best_lap) else _clock(best_lap),
			UiKit.T_META, UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 2, 500)
	for i in shown:
		var row: Dictionary = laps[i]
		var line := Rect2(x, y + (62 + i * 25) * pt, w, 24 * pt)
		layout.label(self, Rect2(line.position, Vector2(w - 94 * pt, line.size.y)),
			"%d. %s" % [i + 1, str(row.get("name", ""))], UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 1, 500)
		layout.label(self, line, _clock(float(row.get("lap", 0)) / 1000.0), UiKit.T_META,
			UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	var employee := Words.employee(rider_id)
	var tag := Rect2(g["prev"].end.x + 4 * pt, g["prev"].position.y,
		g["next"].position.x - g["prev"].end.x - 8 * pt, g["prev"].size.y)
	layout.label(self, tag, str(employee["name"]), UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER, 2)
	draw_rect(Layout.snap(Rect2(tag.get_center().x - 10 * pt, tag.end.y, 20 * pt, 3 * pt)), Color(employee["colour"]))
	var role := Words.list("roles")[clampi(rider_id, 0, 9)]
	var seat := Words.list("chairs")[clampi(chair, 0, 5)]
	layout.label(self, Rect2(x, tag.end.y + 3 * pt, w, 20 * pt), role + " · " + seat,
		UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
	for key: String in ["prev", "next"]:
		layout.button(self, g[key], "‹" if key == "prev" else "›")
		_hits[key] = g[key]
	## Draw Leave above the side card's fill.
	layout.button(self, g["leave"], Words.w("lift_down"))
	_hits["leave"] = g["leave"]


static func _clock(t: float) -> String:
	var ms := roundi(t * 1000.0)
	return "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000]


func _gui_input(ev: InputEvent) -> void:
	var at := Layout.press_at(ev)
	if at == Vector2.INF:
		return
	for action: String in _hits:
		if _hits[action].has_point(at):
			accept_event()
			if view != null:
				view.press("board" if action == "board_preview" else action)
			return
