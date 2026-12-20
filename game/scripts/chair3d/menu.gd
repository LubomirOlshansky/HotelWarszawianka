extends Control
## Circle Back's lift lobby. The HR file starts a mode, with separate cards for the record
## and the employee. Drawing and input use the same layout rectangles.

const Words := preload("res://scripts/chair3d/words.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")

var view: Node
var layout := Layout.new()
var rider_id := 8
var trial_best := INF
var after_hours := false
## Art loaded so far, or -1 once the lobby is ready.
var loading := -1.0
## The art failed to load (Retry/Leave), or the stage is still being prepared.
var art_failed := false
var preparing := false
var motion := Motion.new()
var focused := ""
var _hits: Dictionary[String, Rect2] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600], Words.w("wordmark_circle") + Words.w("wordmark_back"))
	resized.connect(queue_redraw)
	visibility_changed.connect(func() -> void:
		if visible:
			motion.enter()
		else:
			motion.clear()
			focused = ""
		queue_redraw())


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
	if not g["picker"].intersects(covered):
		_draw_picker(g)


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	var animating := motion.card_t < Motion.ENTRY or not motion.button.is_empty()
	var action := motion.step(dt, view.motion_reduced())
	if not action.is_empty() and not view.sheet_open():
		view.press(action)
	if motion.card_t < Motion.ENTRY or not motion.button.is_empty() or not motion.pending.is_empty() or animating:
		queue_redraw()


func activate(action: String) -> void:
	if action in ["prev", "next"] or action in Words.CupRules.LEVELS or art_failed or preparing or view.motion_reduced():
		view.press(action)
	else:
		motion.exit(action)
	queue_redraw()


func _draw_file(g: Dictionary[String, Rect2]) -> void:
	var card := g["card"]
	var pt := layout.pt
	var x := card.position.x + Layout.PAD * pt
	var y := card.position.y
	var w := card.size.x - 2 * Layout.PAD * pt
	var pose := motion.card_pose(view.motion_reduced())
	var bg := Layout.snap(Rect2(card.position + Vector2(0, pose.x * pt), card.size))
	if pose.y > 0.0:
		layout.panel(self, bg, Color(UiKit.CARD, UiKit.CARD.a * pose.y), UiKit.R_SHEET, Color(UiKit.EDGE, pose.y), pose.y == 1.0)
	layout.label(self, Rect2(x, y + 6 * pt, w, 16 * pt),
		Words.w("lobby_memo"), UiKit.T_LABEL, Color(UiKit.SUB, pose.y))
	var title := Words.w("wordmark_circle") + " " + Words.w("wordmark_back")
	var role := UiKit.T_WORDMARK
	while role > UiKit.T_LABEL:
		var measured := layout.text(title, role, w, 1, 700, true)
		var ink: Vector2 = measured["actual"]
		if not measured["shortened"] and ink.y - ink.x <= 30 * pt:
			break
		role -= 1.0
	layout.label(self, Rect2(x, y + 22 * pt, w, 31 * pt), title, role,
		Color(UiKit.INK, pose.y), HORIZONTAL_ALIGNMENT_LEFT, 1, 700, true, 0, true)
	var enabled := loading < 0.0
	if enabled:
		_button(g, "race", Words.w("time_trial" if after_hours else "race"), true, true,
			_clock(trial_best) if after_hours and is_finite(trial_best) else "", pose.y)
	else:
		layout.panel(self, g["race"], UiKit.RAISED)
		var bar := Rect2(g["race"].position + Vector2(8, 42) * pt,
			Vector2((g["race"].size.x - 16 * pt) * clampf(loading, 0.0, 1.0), 3 * pt))
		draw_rect(Layout.snap(bar), UiKit.OFFICE)
		layout.label(self, layout.inset(g["race"]), Words.w("loading_floor") % roundi(loading * 100),
			UiKit.T_BODY, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
	if not after_hours:
		_draw_difficulty(g, enabled, pose.y)
		_button(g, "trial", Words.w("time_trial"), false, enabled,
			_clock(trial_best) if is_finite(trial_best) else "", pose.y)
	_button(g, "appeal", Words.w("appeal"), false, enabled, "", pose.y)
	_button(g, "garage", Words.w("procurement"), false, enabled, "", pose.y)
	var board_key: String = view.cup_board_key(view.cup_level, view.duel)
	var boards: Dictionary = view.prefs.get("chair3d_laps_v2", {})
	var rows: Array = boards.get(board_key, [])
	var lap := float(view.cup_bests.get(board_key, [INF, INF])[0]) if rows.is_empty() else float(rows[0].lap) / 1000.0
	_button(g, "board", Words.w("leaderboard" if after_hours else "promotion_list"), false, enabled,
		_clock(lap) if is_finite(lap) else "", pose.y)
	_button(g, "leave", Words.w("floor_exit"), false, true, "", pose.y, true)


func _draw_difficulty(g: Dictionary[String, Rect2], enabled: bool, alpha: float) -> void:
	layout.panel(self, g["difficulty"], Color(UiKit.WELL, alpha), 24.0, Color(UiKit.EDGE, alpha))
	var level: String = view.cup_level
	var choices := Words.CupRules.LEVELS
	var role := UiKit.T_META
	var label_w := layout.inset(g[choices[0]], 2).size.x
	for choice: String in choices:
		while role > UiKit.T_LABEL and layout.text(Words.cup_level(choice), role, label_w, 1)["shortened"]:
			role -= 1.0
	for choice: String in choices:
		var r := g[choice]
		var selected := level == choice
		var focused_here := enabled and focused == choice
		if selected or focused_here:
			var fill := UiKit.GOLD_TINT if selected else UiKit.WELL
			var edge := UiKit.GOLD if focused_here else fill
			var inset := 3.0 + motion.inset(choice, view.motion_reduced())
			layout.panel(self, layout.inset(r, inset), Color(fill, fill.a * alpha), 22.0, Color(edge, edge.a * alpha))
		var ink := (UiKit.GOLD if selected else UiKit.INK) if enabled else UiKit.FAINT
		layout.label(self, layout.inset(r, 2), Words.cup_level(choice), role,
			Color(ink, alpha), HORIZONTAL_ALIGNMENT_CENTER, 1, 600, false, 0, true)
		if enabled:
			_hits[choice] = r
	layout.label(self, g["description"], Words.w("cup_description_" + level), UiKit.T_META,
		Color(UiKit.SUB, alpha), HORIZONTAL_ALIGNMENT_CENTER, 1, 500, false, 0, true)


func _button(g: Dictionary[String, Rect2], action: String, label: String, primary: bool,
		enabled: bool, caption: String, alpha: float, quiet := false) -> void:
	var r := g[action]
	var selected := focused == action
	var active := selected or motion.button == action
	var icon := "▶" if primary else ""
	var caption_w := r.size.x - (8.0 if icon.is_empty() else 30.0) * layout.pt
	var role := UiKit.T_BODY
	if not caption.is_empty() and layout.text(label, role, caption_w, 1)["shortened"]:
		role = UiKit.T_META
	var fits_caption: bool = not layout.text(label, role, caption_w, 1)["shortened"]
	var show_caption := fits_caption and (r.size.x >= 146.0 * layout.pt or active or primary)
	layout.button(self, r, label, primary, enabled, selected, motion.inset(action, view.motion_reduced()),
		icon, caption if show_caption else "", alpha, quiet, role if show_caption else UiKit.T_BODY)
	if enabled:
		_hits[action] = r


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
		layout.button(self, g[key], "", false, true, focused == key,
			motion.inset(key, view.motion_reduced()), "‹" if key == "prev" else "›")
		_hits[key] = g[key]


static func _clock(t: float) -> String:
	return Words.clock(t)


func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or view == null or not view.inside or view.sheet_open():
		return
	if not (ev is InputEventMouseButton or ev is InputEventScreenTouch):
		return
	var was: String = motion.source
	var action := motion.pointer(make_input_local(ev), _hits)
	if not action.is_empty():
		activate(action)
	if not was.is_empty() or not motion.source.is_empty():
		get_viewport().set_input_as_handled()
		queue_redraw()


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
		layout.button(self, retry, Words.w("art_retry"), true, true, focused == "retry", motion.inset("retry", view.motion_reduced()))
		_hits["retry"] = retry
	layout.button(self, leave, Words.w("art_leave"), false, true, focused == "leave", motion.inset("leave", view.motion_reduced()))
	_hits["leave"] = leave
