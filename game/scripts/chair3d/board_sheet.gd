extends Control
## Circle Back's Promotion List (ui.js `board`, ref 104a070) as the web game shows it offline: the top 25
## fastest laps of finished cups on this phone, one per name, each with its chair; yours (the nickname or the
## driver) marked. No online scopes: floor 38 has no server. Presses go to `view` (floor.gd): `sheet_closed()`.

const Words := preload("res://scripts/chair3d/words.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const INK := Color("#07392f")
const DEEP := Color("#062c25")
const MUTED := Color("#48665b")
const PAPER := Color("#fff9e8")
const MINT := Color("#bfe9dc")
const REF_H := 390.0
const LIMIT := 25

var view: Node
## [{name, lap (ms), chair}], fastest first.
var rows: Array = []
## The name marked as yours.
var mine := ""
var _hits := {}
var _k := 1.0
var _serif: SystemFont
var _sans: Font
var _bold: Font


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
	_serif.font_weight = 700
	_sans = load("res://fonts/ui/IBMPlexSans-Medium.ttf")
	_bold = load("res://fonts/ui/IBMPlexSans-SemiBold.ttf")
	resized.connect(queue_redraw)


func show_rows(list: Array, me: String) -> void:
	rows = list.slice(0, LIMIT)
	mine = me
	visible = true
	queue_redraw()


func _draw() -> void:
	var safe: Rect2 = ScreenPoints.measure(size)["safe"]
	_k = minf(safe.size.y / REF_H, safe.size.x / 360.0)
	_hits.clear()
	if _k <= 0.0:
		return
	var k := _k
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.13, 0.11, .55))
	var sheet := Rect2(safe.get_center().x - 170 * k, safe.position.y + 14 * k, 340 * k, 362 * k)
	draw_rect(sheet, PAPER)
	draw_rect(Rect2(sheet.position, Vector2(sheet.size.x, 4 * k)), DEEP)
	var x := sheet.position.x + 18 * k
	var right := sheet.end.x - 18 * k
	var y := sheet.position.y + 28 * k
	draw_string(_serif, Vector2(x, y), Words.w("top_25_fastest_laps"), HORIZONTAL_ALIGNMENT_LEFT, -1, int(16 * k), INK)
	y += 14 * k
	draw_string(_bold, Vector2(x, y), Words.w("this_device_only"), HORIZONTAL_ALIGNMENT_LEFT, -1, int(8 * k), MUTED)
	y += 8 * k
	var chairs := Words.list("chairs")
	if rows.is_empty():
		draw_string(_sans, Vector2(x, y + 20 * k), Words.w("finish_a_cup_first"), HORIZONTAL_ALIGNMENT_LEFT, right - x, int(10 * k), INK)
	# Two columns when the list is long, so all 25 fit on a phone.
	var cols := 1 if rows.size() <= 13 else 2
	var cw := (right - x) / cols
	for i in rows.size():
		var row: Dictionary = rows[i]
		var c := i / 13
		var cy := y + (i % 13) * 20 * k
		var cell := Rect2(x + c * cw, cy, cw - 6 * k, 18 * k)
		var me := str(row.get("name", "")) == mine
		if me:
			draw_rect(cell, MINT)
		draw_string(_bold, Vector2(cell.position.x + 3 * k, cy + 12 * k), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, int(8 * k), MUTED)
		var who := str(row.get("name", ""))
		draw_string(_sans, Vector2(cell.position.x + 20 * k, cy + 9 * k), who, HORIZONTAL_ALIGNMENT_LEFT, cell.size.x - 84 * k, int(8.5 * k), INK)
		var sub := (Words.w("you") + " · " if me else "") + str(chairs[clampi(int(row.get("chair", 0)), 0, 5)])
		draw_string(_sans, Vector2(cell.position.x + 20 * k, cy + 17 * k), sub, HORIZONTAL_ALIGNMENT_LEFT, cell.size.x - 84 * k, int(6 * k), MUTED)
		var ms := int(row.get("lap", 0))
		draw_string(_bold, Vector2(cell.end.x - 58 * k, cy + 12 * k), "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000], HORIZONTAL_ALIGNMENT_LEFT, -1, int(9 * k), INK)
	var back := Rect2(x, sheet.end.y - 44 * k, right - x, 30 * k)
	draw_rect(back, DEEP)
	draw_string(_bold, Vector2(back.position.x, back.get_center().y + 4 * k), Words.w("back"), HORIZONTAL_ALIGNMENT_CENTER, back.size.x, int(11 * k), PAPER)
	_hits["close"] = back


func _gui_input(ev: InputEvent) -> void:
	var at := Vector2.INF
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		at = ev.position
	elif ev is InputEventScreenTouch and ev.pressed and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true):
		at = ev.position
	if at == Vector2.INF:
		return
	accept_event()
	for action: String in _hits:
		if (_hits[action] as Rect2).has_point(at):
			press(action)
			return


func press(action: String) -> void:
	if action == "close":
		visible = false
		if view != null:
			view.sheet_closed()
