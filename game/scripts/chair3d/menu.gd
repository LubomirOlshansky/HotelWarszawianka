extends Control
## Circle Back's lift lobby. The HR file starts a mode, with separate cards for the record
## and the employee. Drawing and input use the same layout rectangles.

const Words := preload("res://scripts/chair3d/words.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")

var view: Node
var layout := Layout.new()
var rider_id := 8
var best_lap := INF
var laps: Array = []
var trial_best := INF
var after_hours := false
## Art loaded so far, or -1 once the lobby is ready.
var loading := -1.0
## The art failed to load (Retry/Leave), or the stage is still being prepared.
var art_failed := false
var preparing := false
var _hits: Dictionary[String, Rect2] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600], Words.w("wordmark_circle") + Words.w("wordmark_back"))
	resized.connect(queue_redraw)


func _draw() -> void:
	layout.update(size)
	var g := layout.menu(after_hours)
	var covered: Rect2 = view.menu_sheet_rect() if view != null else Rect2()
	_hits.clear()
	if art_failed or preparing:
		_art_notice()
		return
	if not g["card"].intersects(covered):
		_draw_file(g)
	if not g["board_preview"].intersects(covered):
		_draw_leaderboard(g["board_preview"])
	if not g["picker"].intersects(covered):
		_draw_picker(g)


func _draw_file(g: Dictionary[String, Rect2]) -> void:
	var card := g["card"]
	var pt := layout.pt
	var x := card.position.x + Layout.PAD * pt
	var y := card.position.y
	var w := card.size.x - 2 * Layout.PAD * pt
	var space := clampf(((g["race"].position.y - y) / pt - 101.0) / 55.0, 0.0, 1.0)
	layout.panel(self, card, UiKit.CARD, UiKit.R_SHEET, UiKit.EDGE, true)
	layout.label(self, Rect2(x, y + lerpf(3, 12, space) * pt, w, lerpf(15, 21, space) * pt),
		Words.w("goldmen_snacks").to_upper(), UiKit.T_LABEL, UiKit.SUB)
	for i in 2:
		var word := Words.w("wordmark_circle" if i == 0 else "wordmark_back")
		var top := lerpf(18 + 34 * i, 29 + 45 * i, space)
		layout.label(self, Rect2(x, y + top * pt, w, lerpf(34, 53, space) * pt), word, UiKit.T_WORDMARK,
			UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 1, 700, true)
	layout.label(self, Rect2(x, y + lerpf(86, 124, space) * pt, w, lerpf(15, 28, space) * pt),
		Words.w("one_promotion_eight_applicants"), UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 1)
	var enabled := loading < 0.0
	if enabled:
		var primary := Words.w("time_trial" if after_hours else "race")
		if after_hours and not is_inf(trial_best):
			primary += "\n" + _clock(trial_best)
		layout.button(self, g["race"], primary, true)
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
	var labels := {"trial": trial, "appeal": Words.w("appeal"), "garage": Words.w("procurement"),
		"board": Words.w("leaderboard" if after_hours else "promotion_list")}
	for action: String in labels:
		if not g.has(action):
			continue
		var words: String = labels[action]
		layout.button(self, g[action], words, false, enabled)
		if enabled:
			_hits[action] = g[action]
	layout.label(self, g["leave"], Words.w("lift_down"), UiKit.T_BODY, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
	_hits["leave"] = g["leave"]


func _draw_leaderboard(card: Rect2) -> void:
	var pt := layout.pt
	var x := card.position.x + Layout.PAD * pt
	var y := card.position.y
	var w := card.size.x - 2 * Layout.PAD * pt
	layout.panel(self, card)
	layout.label(self, Rect2(x, y + 6 * pt, w, 26 * pt), Words.w("leaderboard"), UiKit.T_SCREEN)
	var lap := best_lap if laps.is_empty() else float(laps[0]["lap"]) / 1000.0
	var record := Words.w("set_the_first_lap_record") if is_inf(lap) else _clock(lap)
	layout.label(self, Rect2(x, y + 32 * pt, w, 18 * pt), record, UiKit.T_LABEL,
		UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 1, 500, false, 0, true)
	if loading < 0.0 and not after_hours:
		_hits["board_preview"] = card


func _draw_picker(g: Dictionary[String, Rect2]) -> void:
	var pt := layout.pt
	layout.panel(self, g["picker"])
	var employee := Words.employee(rider_id)
	var tag := Rect2(g["prev"].end.x + 4 * pt, g["prev"].position.y,
		g["next"].position.x - g["prev"].end.x - 8 * pt, 24 * pt)
	layout.label(self, tag, str(employee["name"]), UiKit.T_META, UiKit.INK,
		HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, 0, true)
	draw_rect(Layout.snap(Rect2(tag.get_center().x - 10 * pt, tag.end.y, 20 * pt, 3 * pt)), Color(employee["colour"]))
	var role := Words.list("roles")[clampi(rider_id, 0, 9)]
	layout.label(self, Rect2(tag.position.x, tag.end.y + 3 * pt, tag.size.x, 20 * pt), role,
		UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, 0, true)
	for key: String in ["prev", "next"]:
		layout.button(self, g[key], "‹" if key == "prev" else "›")
		_hits[key] = g[key]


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


## Missing art or a stage still being prepared: one card with Retry (after a failure) and Leave.
func _art_notice() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.SCRIM)
	var pt := layout.pt
	var card := Layout.snap(Rect2(size * .5 - Vector2(172, 76) * pt, Vector2(344, 152) * pt))
	layout.panel(self, card, UiKit.CARD, UiKit.R_SHEET, UiKit.EDGE, true)
	var status := "art_load_failed" if art_failed else "art_preparing"
	layout.label(self, Rect2(card.position + Vector2(16, 16) * pt, Vector2(card.size.x - 32 * pt, 48 * pt)),
		Words.w(status), UiKit.T_META, UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var leave := Layout.snap(Rect2(card.position + Vector2(176, 88) * pt, Vector2(152, 48) * pt))
	if art_failed:
		var retry := Layout.snap(Rect2(card.position + Vector2(16, 88) * pt, Vector2(152, 48) * pt))
		layout.button(self, retry, Words.w("art_retry"), true)
		_hits["retry"] = retry
	layout.button(self, leave, Words.w("art_leave"))
	_hits["leave"] = leave
