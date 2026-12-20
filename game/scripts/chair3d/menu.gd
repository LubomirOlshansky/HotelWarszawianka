extends Control
## Circle Back's menu over the lift lobby (the reference's main menu, ref 41370c6, cut to what floor 38
## offers in Around Warsaw): the HR file with the title, RACE and LIFT DOWN, the fastest lap kept on this
## phone, and the employee tag whose arrows pick who rides. Drawn in `_draw` at the touch HUD's scale
## (390 px tall reference) in the reference's cream paper, bottle green and gold. Presses go to `view`
## (floor.gd): "race", "leave", "prev", "next".

const Words := preload("res://scripts/chair3d/words.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const INK := Color("#07392f")
const DEEP := Color("#062c25")
const MUTED := Color("#48665b")
const PAPER := Color("#fff9e8")
const GOLD := Color("#ffd07e")
const MINT := Color("#bfe9dc")
const REF_H := 390.0
## The reference's people[] names (roles and chair names: data/chair3d_ui.json via words.gd).
const NAMES := ["June Bell", "Nina Ford", "Omar Shah", "Martin Hale", "Bea Costa", "Elijah Brooks", "Priya Lane", "Leo Vega", "Denis Litvinov", "Arjun Mehta"]

var view: Node
var rider_id := 8
var chair := 0
## The fastest floor 38 lap on this phone (seconds), or INF before the first.
var best_lap := INF
## The Promotion List on this phone (main.js `appeal.laps`): [{name, lap (ms), chair}], fastest first;
## the board shows the top HOME_LIMIT (104a070) and opens the whole list.
var laps: Array = []
const HOME_LIMIT := 5
## The Time Trial's best (three laps, seconds; INF none) for its button.
var trial_best := INF
## After hours (21:00 on): the floor is empty and RACE is the Time Trial against the ghost (chair_race.gd).
var after_hours := false
## How much of the art is in while floor.gd loads it (0..1), or -1 once the lobby stands: RACE waits.
var loading := -1.0
## One hit rectangle per visible button, in drawing order.
var _hits: Array[Dictionary] = []
var _k := 1.0
var _serif: SystemFont
var _sans: Font
var _bold: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
	_serif.font_weight = 700
	_sans = load("res://fonts/ui/IBMPlexSans-Medium.ttf")
	_bold = load("res://fonts/ui/IBMPlexSans-SemiBold.ttf")
	resized.connect(queue_redraw)


func pl(p: String, e: String) -> String:
	return view.pl(p, e) if view != null else e


func _draw() -> void:
	var safe: Rect2 = ScreenPoints.measure(size)["safe"]
	_k = minf(safe.size.y / REF_H, safe.size.x / 580.0)
	_hits.clear()
	if _k <= 0.0:
		return
	var k := _k
	# The HR file.
	var file := Rect2(safe.position + Vector2(20, 16) * k, Vector2(248, 352) * k)
	draw_rect(Rect2(file.position + Vector2(4, 5) * k, file.size), Color(0, 0, 0, .18))
	draw_rect(file, PAPER)
	draw_rect(Rect2(file.position, Vector2(file.size.x, 4 * k)), DEEP)
	var x := file.position.x + 16 * k
	var right := file.end.x - 16 * k
	var y := file.position.y + 30 * k
	_crest(Vector2(x + 7 * k, y - 5 * k), 7 * k)
	draw_string(_serif, Vector2(x + 20 * k, y), "Goldmen Snacks", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(15), INK)
	_right(pl("PT · 16:58", "FRI · 16:58"), Vector2(right, y - 1 * k), 9, INK, _bold)
	draw_line(Vector2(x, y + 9 * k), Vector2(right, y + 9 * k), Color(INK, .25), maxf(1.0, k * .6))
	draw_string(_serif, Vector2(x - 2 * k, y + 62 * k), "CIRCLE", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(52), INK)
	draw_string(_serif, Vector2(x - 2 * k, y + 108 * k), "BACK", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(52), INK)
	draw_string(_bold, Vector2(x, y + 128 * k), Words.w("one_promotion_eight_applicants"),
		HORIZONTAL_ALIGNMENT_LEFT, right - x, _font_size(8.5), INK)
	var race := Rect2(x, y + 146 * k, right - x, 46 * k)
	if loading >= 0.0:
		draw_rect(race, Color(DEEP, .35))
		draw_rect(Rect2(race.position, Vector2(race.size.x * clampf(loading, 0.0, 1.0), race.size.y)), DEEP)
		draw_string(_bold, race.position + Vector2(0, race.size.y * .5 + 6 * k), pl("WCHODZIMY NA PIĘTRO… %d %%", "STEPPING IN… %d %%") % roundi(loading * 100.0),
			HORIZONTAL_ALIGNMENT_CENTER, race.size.x, _font_size(13), PAPER)
	elif after_hours:
		_button(race, Words.w("time_trial") + "  ›", DEEP, PAPER, "trial", 20)
	else:
		_button(race, Words.w("race") + "  ›", DEEP, PAPER, "race", 20)
	# The web game's menu rows, multiplayer left out (broadcast.js `menu`): Time Trial with its best,
	# Appeal, Procurement (the garage) and the Promotion List.
	var gw := (right - x - 6 * k) * .5
	var tt := Words.w("time_trial") + ("" if is_inf(trial_best) else "  " + _clock(trial_best))
	var rows := [["trial", tt], ["appeal", Words.w("appeal")], ["garage", Words.w("procurement")], ["board", Words.w("promotion_list")]]
	for i in rows.size():
		var cell := Rect2(x + (i % 2) * (gw + 6 * k), y + 198 * k + (i / 2) * 32 * k, gw, 27 * k)
		if loading >= 0.0:
			draw_rect(cell, Color(INK, .08))
			draw_string(_bold, Vector2(cell.position.x + 9 * k, cell.get_center().y + 4 * k), str(rows[i][1]), HORIZONTAL_ALIGNMENT_LEFT, cell.size.x - 14 * k, _font_size(10), Color(INK, .35))
		else:
			_small(cell, str(rows[i][1]), str(rows[i][0]))
	var lift := Rect2(x, y + 266 * k, right - x, 30 * k)
	draw_line(Vector2(x, lift.position.y - 4 * k), Vector2(right, lift.position.y - 4 * k), Color(INK, .18), maxf(1.0, k * .6))
	_button(lift, Words.w("lift_down"), PAPER, INK, "leave", 13, true)
	draw_string(_sans, Vector2(x, file.end.y - 12 * k), Words.w("floor_38_the_ucka_entrance"),
		HORIZONTAL_ALIGNMENT_LEFT, right - x, _font_size(9), MUTED)
	# The fastest laps on this phone (104a070: the top five, a tap opens the Promotion List).
	var shown := mini(laps.size(), HOME_LIMIT)
	var board := Rect2(safe.end.x - 190 * k, safe.position.y + 16 * k, 172 * k, 58 * k + maxf(0.0, shown - 1) * 13 * k)
	draw_rect(board, PAPER)
	draw_rect(Rect2(board.position, Vector2(board.size.x, 3 * k)), DEEP)
	draw_string(_serif, board.position + Vector2(12, 22) * k, pl("Tablica", "Leaderboard"), HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(14), INK)
	draw_string(_bold, board.position + Vector2(12, 34) * k, Words.w("fastest_lap_on_this_phone"),
		HORIZONTAL_ALIGNMENT_LEFT, board.size.x - 20 * k, _font_size(6.5), INK)
	if shown == 0:
		var lap_text := Words.w("set_the_first_lap_record") if is_inf(best_lap) else _clock(best_lap)
		draw_string(_sans, board.position + Vector2(12, 50) * k, lap_text, HORIZONTAL_ALIGNMENT_LEFT, board.size.x - 20 * k, _font_size(9), INK)
	for i in shown:
		var row: Dictionary = laps[i]
		var ly := board.position.y + (50 + 13 * i) * k
		draw_string(_bold, Vector2(board.position.x + 12 * k, ly), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(8), MUTED)
		draw_string(_sans, Vector2(board.position.x + 24 * k, ly), str(row.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, 90 * k, _font_size(8.5), INK)
		draw_string(_bold, Vector2(board.end.x - 60 * k, ly), _clock(float(row.get("lap", 0)) / 1000.0), HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(8.5), INK)
	if loading < 0.0:
		_hit("board", board)
	# Who rides.
	var tag := Rect2(safe.position.x + safe.size.x * .62 - 92 * k, safe.end.y - 54 * k, 184 * k, 40 * k)
	draw_rect(tag, DEEP)
	var role: String = Words.list("roles")[clampi(rider_id, 0, 9)] + "  ·  " + Words.list("chairs")[clampi(chair, 0, 5)]
	draw_string(_serif, Vector2(tag.position.x, tag.position.y + 18 * k), str(NAMES[clampi(rider_id, 0, 9)]), HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, _font_size(13), PAPER)
	draw_string(_sans, Vector2(tag.position.x + 24 * k, tag.position.y + 32 * k), role, HORIZONTAL_ALIGNMENT_CENTER, tag.size.x - 48 * k, _font_size(7.5), GOLD)
	var prev := Rect2(tag.position, Vector2(26 * k, tag.size.y))
	var next := Rect2(Vector2(tag.end.x - 26 * k, tag.position.y), Vector2(26 * k, tag.size.y))
	draw_string(_bold, prev.position + Vector2(0, 26 * k), "‹", HORIZONTAL_ALIGNMENT_CENTER, prev.size.x, _font_size(18), PAPER)
	draw_string(_bold, next.position + Vector2(0, 26 * k), "›", HORIZONTAL_ALIGNMENT_CENTER, next.size.x, _font_size(18), PAPER)
	_hit("prev", prev.grow(6 * k))
	_hit("next", next.grow(6 * k))


func _button(r: Rect2, label: String, bg: Color, fg: Color, action: String, px: int, line := false) -> void:
	draw_rect(r, bg)
	if line:
		draw_rect(r, Color(INK, .35), false, maxf(1.0, _k * .8))
	draw_string(_serif, Vector2(r.position.x + 12 * _k, r.get_center().y + px * .36 * _k), label, HORIZONTAL_ALIGNMENT_LEFT,
		r.size.x - 20 * _k, _font_size(px), fg)
	_hit(action, r)


func _small(r: Rect2, label: String, action: String) -> void:
	draw_rect(r, Color(INK, .08))
	draw_rect(Rect2(r.position, Vector2(3 * _k, r.size.y)), DEEP)
	draw_string(_bold, Vector2(r.position.x + 9 * _k, r.get_center().y + 4 * _k), label, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 14 * _k, _font_size(10), INK)
	_hit(action, r)


func _hit(action: String, rect: Rect2) -> void:
	_hits.append({"action": action, "rect": rect})


func _font_size(px: float) -> int:
	return maxi(1, int(px * _k))


func _right(t: String, at: Vector2, px: int, c: Color, f: Font) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(px)).x
	draw_string(f, at - Vector2(w, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size(px), c)


## The five-spoke caster crest of the HR file.
func _crest(c: Vector2, r: float) -> void:
	draw_arc(c, r, 0.0, TAU, 32, INK, maxf(1.0, r * .12), true)
	for i in 5:
		var a := -PI / 2.0 + i * TAU / 5.0
		draw_line(c, c + Vector2(cos(a), sin(a)) * r * .72, INK, maxf(1.0, r * .14), true)
	draw_circle(c, r * .2, INK)


static func _clock(t: float) -> String:
	var ms := int(round(t * 1000.0))
	return "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000]


func _gui_input(ev: InputEvent) -> void:
	var at := Vector2.INF
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		at = ev.position
	elif ev is InputEventScreenTouch and ev.pressed and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true):
		at = ev.position
	if at == Vector2.INF:
		return
	for i in range(_hits.size() - 1, -1, -1):
		var hit: Dictionary = _hits[i]
		if (hit["rect"] as Rect2).has_point(at):
			accept_event()
			if view != null:
				view.press(hit["action"])
			return
