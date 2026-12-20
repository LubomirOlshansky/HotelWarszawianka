extends Control
## Circle Back's Procurement (allocation.js `Allocation`, ref 41370c6): Equipment Allocation over the lobby,
## three tabs (Driver, Chair, Kit), a rack of options, the measured numbers of the look against the equipped
## set (data/chair3d_garage.json `ratings`), the ledger, TEST DRIVE (18 s alone, floor.gd mode "test") and
## EQUIP, or BUY & EQUIP and CONFIRM for a locked chair paid from the race's bonus PLN. The lobby's 3D figure
## shows the look (floor.gd seats it), so the rack needs no thumbnails. Drawn like the menu's HR file at the
## touch HUD's scale; presses go to `view` (floor.gd): `look_at(id, chair)`, `equip(id, chair, kit, cost)`,
## `test_drive(id, chair, kit)`, `sheet_closed()`.

const Words := preload("res://scripts/chair3d/words.gd")
const Lang := preload("res://scripts/lang.gd")
const PATH := "res://data/chair3d_garage.json"
const UiKit := preload("res://scripts/ui_kit.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")

static var _data := {}

var view: Node
## The equipped set and the wallet: {id, chair, kits {"chair": kit}, owned [chairs], balance}.
var s := {"id": 8, "chair": 0, "kits": {}, "owned": [0, 1, 2], "balance": 0}
var tab := 1
var _tab_from := 1.0
var _tab_at := 1.0
var _tab_t := Motion.TAB
var all_people := false
## The look (what the rack points at) and the pinned look: {id, chair, kit}.
var look := {}
var pinned := {}
## The look a BUY waits to be confirmed for ({} none).
var confirm := {}
var layout := Layout.new()
var motion := Motion.new()
var focused := ""
var _hits: Dictionary[String, Rect2] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.warm_fonts(self, [500, 600])
	resized.connect(queue_redraw)
	visibility_changed.connect(cancel_motion)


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
	_tab_at = float(tab)
	_tab_t = Motion.TAB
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
	layout.update(size)
	if look.is_empty():
		return
	var opts := _options()
	var g := layout.garage(opts.size(), tab == 0)
	var sheet := g["sheet"]
	var pt := layout.pt
	var x := sheet.position.x + Layout.PAD * pt
	var y := sheet.position.y
	var w := sheet.size.x - 2.0 * Layout.PAD * pt
	var id := int(look["id"])
	var c := int(look["chair"])
	var kit := int(look["kit"])
	var own := _owned(c)
	var base := equipped(s)
	var current := base == look
	var bal := int(s.get("balance", 0))
	var cost := 0 if own else price(c)
	var short := cost > bal
	var d := data()
	var chairs := Words.list("chairs")
	var kits: Array = d["kits"]
	var employee := Words.employee(id)
	var subjects: Array[String] = [str(employee["name"]), chairs[c], _pick(kits[kit])]
	var title_end: Rect2 = g["people"] if tab == 0 else g["close"]

	_hits.clear()
	layout.menu_sheet(self, sheet)
	layout.label(self, Rect2(x, y + 8 * pt, title_end.position.x - x - 8 * pt, 34 * pt),
		Words.w("equipment_allocation"), UiKit.T_SCREEN, UiKit.INK, HORIZONTAL_ALIGNMENT_LEFT, 2)
	if tab == 0:
		_button(g, "people", Words.w("featured" if all_people else "all_employees_10"))
	_button(g, "close", "×")
	var tabs := ["tab_driver", "tab_chair", "tab_kit"]
	for i in 3:
		_button(g, "tab%d" % i, Words.w(tabs[i]))
	var tab_rect := g["tab0"]
	var stride := g["tab1"].position.x - tab_rect.position.x
	var underline := Rect2(tab_rect.position.x + _tab_at * stride + 6 * pt, tab_rect.end.y - 4 * pt,
		tab_rect.size.x - 12 * pt, 2 * pt)
	draw_rect(Layout.snap(underline), UiKit.GOLD)

	var subject_w := g["prev"].position.x - x - 8 * pt
	layout.label(self, Rect2(x, y + 108 * pt, subject_w, 27 * pt), subjects[tab], UiKit.T_SCREEN)
	var file: Array = d["files"][id]
	var traits := [_pick(file[1]) + " · " + _pick(file[2]), _pick(d["benefits"][c]), _pick(d["upgrades"][kit])]
	layout.label(self, Rect2(x, y + 135 * pt, subject_w, 29 * pt), traits[tab], UiKit.T_META,
		UiKit.SUB, HORIZONTAL_ALIGNMENT_LEFT, 2, 500)
	_button(g, "prev", "‹")
	_button(g, "next", "›")
	for i in opts.size():
		var v := int(opts[i])
		var cell := g["cell%d" % i]
		var active := v == int(look[_key()])
		var label: String
		match tab:
			0: label = str(Words.employee(v)["initials"])
			1: label = "%02d%s" % [v + 1, "" if _owned(v) else " ▪"]
			_: label = _pick(kits[v]).get_slice(" ", 0)
		layout.button(self, cell, label, false, true, active)
		if tab == 0:
			draw_rect(Layout.snap(Rect2(cell.position + Vector2(8, 40) * pt,
				Vector2(cell.size.x - 16 * pt, 3 * pt))), Color(Words.employee(v)["colour"]))
		_hits["opt%d" % v] = cell

	_draw_ratings(Rect2(x, y + 216 * pt, w, 40 * pt), ratings(id, c, kit),
		ratings(int(base["id"]), int(base["chair"]), int(base["kit"])))
	var label := Words.w("done") if current else (Words.w("equip") if own else
		Words.w("confirm" if confirm == look else "buy_and_equip") + " · %d %s" % [cost, Words.w("pln")])
	_button(g, "test", Words.w("test_drive"))
	_button(g, "equip", label if not short else Words.w("d_short") % (cost - bal), true, not short)

	var account := Words.w("d_pln_available") % bal
	var state := Words.w("equipped" if current else "preview")
	if not own:
		state = Words.w("locked_d_pln") % cost
		if not short:
			state += " · " + Words.w("d_left") % (bal - cost)
	var role := Words.list("roles")[id] if tab == 0 else ""
	if not role.is_empty():
		state += " · " + role
	var details := Rect2(x, y + 42 * pt, w, 18 * pt)
	layout.label(self, details, account + "  ·  " + state, UiKit.T_LABEL, UiKit.SUB)


func _draw_ratings(r: Rect2, values: Array, ref: Array) -> void:
	var names := ["metric_launch", "metric_pace", "metric_cornering", "metric_stability"]
	var units := ["s", "km/h", "km/h", "cm"]
	var pt := layout.pt
	var cw := r.size.x / 4.0
	for i in 4:
		var cell := Layout.snap(Rect2(r.position + Vector2(i * cw, 0), Vector2(cw - 4 * pt, r.size.y)))
		layout.panel(self, cell, UiKit.RAISED)
		var inner := layout.inset(cell, 4)
		layout.label(self, Rect2(inner.position, Vector2(inner.size.x, 21 * pt)),
			Words.w(names[i]), UiKit.T_LABEL, UiKit.SUB, HORIZONTAL_ALIGNMENT_CENTER)
		var value := float(values[i])
		var delta := snappedf(value - float(ref[i]), .001 if i == 0 else .01)
		var better := delta < 0.0 if i == 0 or i == 3 else delta > 0.0
		var detail := "—" if delta == 0.0 else ("%+.3f" if i == 0 else "%+.2f") % delta
		layout.label(self, Rect2(inner.position + Vector2(0, 21 * pt), Vector2(inner.size.x, 17 * pt)),
			(("%.3f" if i == 0 else "%.1f") % value) + " " + units[i] + "  " + detail,
			UiKit.T_LABEL, UiKit.SUB if delta == 0.0 else (UiKit.GO if better else UiKit.ALERT_TEXT),
			HORIZONTAL_ALIGNMENT_CENTER)


func _button(g: Dictionary[String, Rect2], action: String, label: String, primary := false,
		enabled := true, selected := false) -> void:
	layout.button(self, g[action], label, primary, enabled, selected or focused == action,
		motion.inset(action, view != null and view.motion_reduced()))
	if enabled:
		_hits[action] = g[action]


func cancel_motion() -> void:
	motion.clear()
	focused = ""
	_tab_at = float(tab)
	_tab_t = Motion.TAB
	queue_redraw()


func _process(dt: float) -> void:
	if visible and _tab_t < Motion.TAB:
		_tab_t += dt
		_tab_at = float(tab) if view != null and view.motion_reduced() else lerpf(_tab_from, float(tab), Motion.out_cubic(_tab_t / Motion.TAB))
		queue_redraw()
	if visible and not motion.button.is_empty():
		motion.step(dt, view != null and view.motion_reduced())
		queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	var was := motion.source
	var action := motion.pointer(ev, _hits)
	if not action.is_empty():
		activate(action)
	if not was.is_empty() or not motion.source.is_empty():
		accept_event()
		queue_redraw()


func activate(action: String) -> void:
	press(action)
	queue_redraw()


## A press by name (also the tests'): close, tab0..2, people, prev, next, optN, test, equip.
func press(action: String) -> void:
	if action == "close":
		visible = false
		if view != null:
			view.look_at(int(s.get("id", 8)), int(s.get("chair", 0)))
			view.sheet_closed()
	elif action.begins_with("tab"):
		_tab_from = _tab_at
		tab = int(action.substr(3))
		if view != null and view.motion_reduced():
			_tab_at = float(tab)
			_tab_t = Motion.TAB
		else:
			_tab_t = 0.0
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
