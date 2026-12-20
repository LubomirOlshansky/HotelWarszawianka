extends Control
## Circle Back's Procurement (allocation.js `Allocation`, ref 41370c6): Equipment Allocation over the lobby,
## three tabs (Driver, Chair, Kit), a rack of options, the measured numbers of the look against the equipped
## set (data/chair3d_garage.json `ratings`), the ledger, TEST DRIVE (18 s alone, floor.gd mode "test") and
## EQUIP, or BUY & EQUIP and CONFIRM for a locked chair paid from the race's bonus PLN. The lobby's 3D figure
## shows the look (floor.gd seats it), so the rack needs no thumbnails. Drawn like the menu's HR file at the
## touch HUD's scale; presses go to `view` (floor.gd): `look_at(id, chair)`, `equip(id, chair, kit, cost)`,
## `test_drive(id, chair, kit)`, `sheet_closed()`.

const Words := preload("res://scripts/chair3d/words.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Lang := preload("res://scripts/lang.gd")
const PATH := "res://data/chair3d_garage.json"
const INK := Color("#07392f")
const DEEP := Color("#062c25")
const MUTED := Color("#48665b")
const PAPER := Color("#fff9e8")
const GOLD := Color("#ffd07e")
const RED := Color("#b1382d")
const GOOD := Color("#1f7a4d")
const REF_H := 390.0
const NAMES := ["June Bell", "Nina Ford", "Omar Shah", "Martin Hale", "Bea Costa", "Elijah Brooks", "Priya Lane", "Leo Vega", "Denis Litvinov", "Arjun Mehta"]
const COLOURS := ["#f9b851", "#ee755d", "#91bdec", "#ccc0f4", "#e9a1ca", "#82d3c4", "#b4d383", "#f2c37b", "#ff9c5a", "#c7b299"]

static var _data := {}

var view: Node
## The equipped set and the wallet: {id, chair, kits {"chair": kit}, owned [chairs], balance}.
var s := {"id": 8, "chair": 0, "kits": {}, "owned": [0, 1, 2], "balance": 0}
var tab := 1
var all_people := false
## The look (what the rack points at) and the pinned look: {id, chair, kit}.
var look := {}
var pinned := {}
## The look a BUY waits to be confirmed for ({} none).
var confirm := {}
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


static func data() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_data = parsed if parsed is Dictionary else {}
	return _data


## The measured [launch s, pace km/h, cornering km/h, stability cm] of a set (ratings.js).
static func ratings(id: int, chair: int, kit: int) -> Array:
	var r: Array = data().get("ratings", [])
	var i := id * 24 + chair * 4 + kit
	return r[i] if i >= 0 and i < r.size() else [0.0, 0.0, 0.0, 0.0]


static func price(chair: int) -> int:
	var p: Array = data().get("prices", [])
	return int(p[chair]) if chair >= 0 and chair < p.size() else 0


## The equipped set of `state` (allocation.js `equipped`).
static func equipped(state: Dictionary) -> Dictionary:
	var c := int(state.get("chair", 0))
	return {"id": int(state.get("id", 8)), "chair": c, "kit": int((state.get("kits", {}) as Dictionary).get(str(c), 0))}


func _pick(pair: Variant) -> String:
	return Lang.pick(str(pair[0]), str(pair[1])) if pair is Array and (pair as Array).size() >= 2 else str(pair)


## Opens on `at_tab` (0 Driver, 1 Chair, 2 Kit) with the equipped set pinned.
func open(state: Dictionary, at_tab := 1) -> void:
	s = state
	pinned = equipped(s)
	look = pinned.duplicate()
	confirm = {}
	tab = 0
	all_people = not int(s.get("id", 8)) in _options()
	tab = at_tab
	visible = true
	_show()


func _show() -> void:
	if view != null:
		view.look_at(int(look["id"]), int(look["chair"]))
	queue_redraw()


func _options() -> Array:
	if tab == 0:
		if all_people:
			return range(10)
		var out: Array = []
		for v: Variant in data().get("featured", [0, 8, 3, 6]):  # floats from JSON
			out.append(int(v))
		return out
	return range(6) if tab == 1 else range(4)


func _key() -> String:
	return ["id", "chair", "kit"][tab]


## Points the look at option `i` of the tab (allocation.js `inspect` then `pin`).
func inspect(i: int) -> void:
	var value := pinned.duplicate()
	value[_key()] = i
	if tab == 1 and i != int(pinned["chair"]):
		value["kit"] = int((s.get("kits", {}) as Dictionary).get(str(i), 0))
	confirm = {}
	look = value
	pinned = value
	_show()


func cycle(dir: int) -> void:
	var x := _options()
	var i := x.find(int(look[_key()]))
	inspect(int(x[posmod(i + dir, x.size())]))


func _owned(chair: int) -> bool:
	for c: Variant in (s.get("owned", [0, 1, 2]) as Array):  # ints from the save, floats from JSON
		if int(c) == chair:
			return true
	return false


## EQUIP, or BUY & EQUIP then CONFIRM for a chair not owned (allocation.js `equip`).
func equip() -> void:
	var c := int(look["chair"])
	var cost := 0 if _owned(c) else price(c)
	if cost > int(s.get("balance", 0)):
		return
	if cost > 0 and confirm != look:
		confirm = look.duplicate()
		queue_redraw()
		return
	visible = false
	if view != null:
		view.equip(int(look["id"]), c, int(look["kit"]), cost)


func _draw() -> void:
	var safe: Rect2 = ScreenPoints.measure(size)["safe"]
	_k = minf(safe.size.y / REF_H, safe.size.x / 330.0)
	_hits.clear()
	if _k <= 0.0:
		return
	var k := _k
	var d := data()
	var file := Rect2(safe.position + Vector2(14, 10) * k, Vector2(300, 318) * k)
	draw_rect(Rect2(file.position + Vector2(4, 5) * k, file.size), Color(0, 0, 0, .18))
	draw_rect(file, PAPER)
	draw_rect(Rect2(file.position, Vector2(file.size.x, 4 * k)), DEEP)
	var x := file.position.x + 14 * k
	var right := file.end.x - 14 * k
	var w := right - x
	var y := file.position.y + 24 * k
	_text(Words.w("equipment_allocation"), Vector2(x, y), 13, INK, _serif)
	_text_right("38 / HR", Vector2(right - 26 * k, y), 8, MUTED)
	var close := Rect2(right - 20 * k, y - 16 * k, 22 * k, 22 * k)
	_text("×", close.position + Vector2(4, 17) * k, 18, INK, _bold)
	_hits["close"] = close
	y += 10 * k
	var tabs := [Words.w("tab_driver"), Words.w("tab_chair"), Words.w("tab_kit")]
	var tw := w / 3.0
	for i in 3:
		var tr := Rect2(x + i * tw, y, tw - 3 * k, 22 * k)
		draw_rect(tr, DEEP if i == tab else Color(INK, .08))
		draw_string(_bold, Vector2(tr.position.x, tr.get_center().y + 4 * k), str(tabs[i]), HORIZONTAL_ALIGNMENT_CENTER, tr.size.x, int(10 * k), PAPER if i == tab else INK)
		_hits["tab%d" % i] = tr
	y += 38 * k
	var id := int(look["id"])
	var c := int(look["chair"])
	var kit := int(look["kit"])
	var own := _owned(c)
	var roles := Words.list("roles")
	var chairs := Words.list("chairs")
	var kits: Array = d.get("kits", [])
	var asset := ""
	match tab:
		0: asset = roles[id]
		1: asset = Words.w("seating") + "   /   " + Words.w("owned" if own else "locked")
		2: asset = Words.w("workshop_included")
	_text(asset.to_upper(), Vector2(x, y), 8, MUTED, _bold)
	if tab == 0:
		var more := Rect2(right - 96 * k, y - 11 * k, 96 * k, 15 * k)
		_text_right(Words.w("featured") if all_people else Words.w("all_employees_10"), Vector2(right, y), 8, INK)
		_hits["people"] = more
	y += 24 * k
	var subject: String = [NAMES[id], chairs[c], _pick(kits[kit])][tab]
	_text(subject, Vector2(x, y), 20, INK, _serif, w)
	y += 16 * k
	var file_line: Array = (d.get("files", []) as Array)[id]
	var trait_line: String = [_pick(file_line[1]) + " · " + _pick(file_line[2]), _pick((d.get("benefits", []) as Array)[c]), _pick((d.get("upgrades", []) as Array)[kit])][tab]
	_text(trait_line, Vector2(x, y), 9, INK, _sans, w)
	y += 12 * k
	# The rack.
	var opts := _options()
	var rw := (w - 36 * k) / opts.size()
	var prev := Rect2(x, y, 16 * k, 30 * k)
	var next := Rect2(right - 16 * k, y, 16 * k, 30 * k)
	_text("‹", prev.position + Vector2(3, 22) * k, 18, INK, _bold)
	_text("›", next.position + Vector2(3, 22) * k, 18, INK, _bold)
	_hits["prev"] = prev
	_hits["next"] = next
	for j in opts.size():
		var v := int(opts[j])
		var cell := Rect2(x + 18 * k + j * rw, y, rw - 3 * k, 30 * k)
		var on := v == int(look[_key()])
		draw_rect(cell, DEEP if on else Color(INK, .08))
		var label := ""
		match tab:
			0:
				draw_rect(Rect2(cell.position + Vector2(3, 3) * k, Vector2(4 * k, cell.size.y - 6 * k)), Color(COLOURS[v]))
				label = str(NAMES[v]).split(" ")[0] if opts.size() <= 4 else _initials(str(NAMES[v]))
			1:
				label = "%02d" % (v + 1)
				if not _owned(v):  # locked: a red corner (the web game's lock)
					draw_rect(Rect2(cell.end - Vector2(9, 9) * k, Vector2(6, 6) * k), RED)
			2:
				label = _pick(kits[v]).split(" ")[0]
		draw_string(_bold, Vector2(cell.position.x, cell.get_center().y + 4 * k), label, HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, int(9 * k), PAPER if on else INK)
		_hits["opt%d" % v] = cell
	y += 46 * k
	var pairing: Array = [NAMES[id], chairs[c], _pick(kits[kit])]
	pairing.remove_at(tab)
	var base := equipped(s)
	var current: bool = base["id"] == id and base["chair"] == c and base["kit"] == kit
	_text("  ·  ".join(pairing), Vector2(x, y), 9, INK, _bold, w - 70 * k)
	_text_right(Words.w("equipped") if current else Words.w("preview"), Vector2(right, y), 9, GOOD if current else MUTED)
	y += 10 * k
	# The numbers against the equipped set.
	var m := ratings(id, c, kit)
	var ref := ratings(int(base["id"]), int(base["chair"]), int(base["kit"]))
	var names := [Words.w("metric_launch"), Words.w("metric_pace"), Words.w("metric_cornering"), Words.w("metric_stability")]
	var units := ["s", "km/h", "km/h", "cm"]
	var cw := w / 4.0
	for j in 4:
		var cell := Rect2(x + j * cw, y, cw - 4 * k, 46 * k)
		draw_rect(cell, Color(INK, .06))
		_text(str(names[j]), cell.position + Vector2(5, 12) * k, 7, MUTED, _bold, cell.size.x - 8 * k)
		var val := float(m[j])
		_text(("%.3f" if j == 0 else "%.1f") % val + " " + str(units[j]), cell.position + Vector2(5, 28) * k, 10, INK, _bold, cell.size.x - 8 * k)
		var delta := snappedf(val - float(ref[j]), .001 if j == 0 else .01)
		var better := delta < 0.0 if (j == 0 or j == 3) else delta > 0.0
		var dtext := "—" if delta == 0.0 else ("%+.3f" if j == 0 else "%+.2f") % delta
		_text(dtext, cell.position + Vector2(5, 41) * k, 8, MUTED if delta == 0.0 else (GOOD if better else RED), _bold)
	y += 56 * k
	_text(Words.w("vs_equipped"), Vector2(x, y), 7, MUTED, _sans, w)
	y += 18 * k
	# The ledger.
	var bal := int(s.get("balance", 0))
	var cost := 0 if own else price(c)
	var short := cost > bal
	_text(Words.w("d_pln_available") % bal, Vector2(x, y), 10, INK, _bold)
	var state := Words.w("owned") if own else (Words.w("locked_d_pln") % cost + "  ·  " + (Words.w("d_short") % (cost - bal) if short else Words.w("d_left") % (bal - cost)))
	_text_right(state, Vector2(right, y), 9, RED if short else MUTED)
	y += 12 * k
	var bw := (w - 6 * k) * .5
	_button(Rect2(x, y, bw, 32 * k), Words.w("test_drive"), PAPER, INK, "test", true)
	var label := Words.w("done") if current else (Words.w("equip") if own else ((Words.w("confirm") if confirm == look else Words.w("buy_and_equip")) + " · %d %s" % [cost, Words.w("pln")]))
	_button(Rect2(x + bw + 6 * k, y, bw, 32 * k), label, Color(DEEP, .35) if short else DEEP, PAPER, "" if short else "equip")


func _button(r: Rect2, label: String, bg: Color, fg: Color, action: String, line := false) -> void:
	draw_rect(r, bg)
	if line:
		draw_rect(r, Color(INK, .45), false, maxf(1.0, _k))
	draw_string(_bold, Vector2(r.position.x, r.get_center().y + 4 * _k), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, int(10 * _k), fg)
	if action != "":
		_hits[action] = r


func _text(t: String, at: Vector2, px: int, c: Color, f: Font, width := -1.0) -> void:
	draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, width, int(px * _k), c)


func _text_right(t: String, at: Vector2, px: int, c: Color) -> void:
	var w := _bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px * _k)).x
	draw_string(_bold, at - Vector2(w, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px * _k), c)


static func _initials(n: String) -> String:
	var p := n.split(" ")
	return (p[0].left(1) + (p[1].left(1) if p.size() > 1 else "")).to_upper()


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


## A press by name (also the tests'): close, tab0..2, people, prev, next, optN, test, equip.
func press(action: String) -> void:
	if action == "close":
		visible = false
		if view != null:
			view.look_at(int(s.get("id", 8)), int(s.get("chair", 0)))
			view.sheet_closed()
	elif action.begins_with("tab"):
		tab = int(action.substr(3))
		confirm = {}
		queue_redraw()
	elif action == "people":
		all_people = not all_people
		queue_redraw()
	elif action == "prev" or action == "next":
		cycle(1 if action == "next" else -1)
	elif action.begins_with("opt"):
		inspect(int(action.substr(3)))
	elif action == "test":
		visible = false
		if view != null:
			view.test_drive(int(look["id"]), int(look["chair"]), int(look["kit"]))
	elif action == "equip":
		equip()
