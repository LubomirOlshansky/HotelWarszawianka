extends Control
## TORY: the stadium's four tracks to choose from (docs/plans/2026-12-26-drift-tracks.md), on the stadium's own screen
## (drift_ui.gd `sheet`). A tile each: the track seen from above with its own road, the name, the stars and the best run.
## Under them what the chosen one asks for, START, and the way back to where the player came from (the qualifying, the
## rematch). Words from drift_tracks.json, stars from drift_stars.gd. It decides nothing: `pressed` says what was pressed.

const UiKit := preload("res://scripts/ui_kit.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const DriftStars := preload("res://scripts/drift_stars.gd")
const DriftUi := preload("res://scripts/drift_ui.gd")

## "start", or the way back's id.
signal pressed(id: String)

var pt := 1.0
var chosen := ""
var keep := {}

var _tiles := {}
var _lines := {}
var _panel: PanelContainer
var _head: Label
var _what: Label
var _goals: Label
var _back: Button
var _back_id := ""


## One track's tile: its shape, name, stars and best run.
class Tile extends Button:
	var line: RefCounted
	var pt := 1.0
	var chosen := false

	var _name: Label
	var _stars: Label
	var _best: Label

	func build() -> void:
		var col := VBoxContainer.new()
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, UiKit.px(6.0, pt))
		col.alignment = BoxContainer.ALIGNMENT_END
		col.add_theme_constant_override("separation", 0)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(col)
		_name = _line(col, UiKit.T_BODY, UiKit.INK)
		_stars = _line(col, UiKit.T_TITLE, UiKit.GOLD)
		_best = _line(col, UiKit.T_SUB, UiKit.SUB)
		col.sort_children.connect(queue_redraw)  # the shape stands over the name, wherever the layout puts it

	func _line(col: Control, size_pt: float, ink: Color) -> Label:
		var l := Label.new()
		UiKit.style_label(l, "body", pt, size_pt)
		l.add_theme_color_override("font_color", ink)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l)
		return l

	func show_save(stars: int, best: int) -> void:
		_name.text = DriftUi.pick(line.title)
		_stars.text = DriftStars.line_of(stars)
		_best.text = DriftUi.num(best) if best > 0 else "–"

	func _draw() -> void:
		draw_style_box(UiKit.row(pt, chosen), Rect2(Vector2.ZERO, size))
		var pad := float(UiKit.px(8.0, pt))
		var room := Rect2(pad, pad, size.x - pad * 2.0, _name.position.y - pad)
		var box := Rect2(line.pos[0], Vector2.ZERO)
		for q: Vector2 in line.pos:
			box = box.expand(q)
		var k := minf(room.size.x / maxf(box.size.x, 1.0), room.size.y / maxf(box.size.y, 1.0)) * 0.9
		var pts := PackedVector2Array()
		for i in range(0, line.pos.size(), 4):
			pts.append(room.get_center() + (line.pos[i] - box.get_center()) * k)
		draw_polyline(pts, Color(str(line.road.get("colour", "#5b5e66"))).lightened(0.12), UiKit.px(6.0, pt), true)
		draw_polyline(pts, UiKit.INK, UiKit.px(1.5, pt), true)
		draw_circle(pts[0], UiKit.px(3.5, pt), UiKit.GO)


func build(points: float) -> void:
	pt = points
	name = "TrackPicker"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiKit.card(pt))
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", UiKit.px(UiKit.GAP * 0.75, pt))
	_panel.add_child(col)
	_head = _label(col, "body", UiKit.T_BODY)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	col.add_child(row)
	for id in DriftLine.ids():
		var t := Tile.new()
		t.name = "Track_" + id
		t.line = DriftLine.load_track(id)
		t.pt = pt
		t.focus_mode = Control.FOCUS_NONE
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for s in ["normal", "hover", "pressed", "focus"]:
			t.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		t.pressed.connect(choose.bind(id))
		row.add_child(t)
		t.build()
		_tiles[id] = t
	_what = _label(col, "body", UiKit.T_SUB)
	_goals = _label(col, "body", UiKit.T_SUB)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	col.add_child(foot)
	var go := _button(foot, UiKit.Kind.PRIMARY)
	go.name = "Card_start"
	go.pressed.connect(func() -> void: pressed.emit("start"))
	_back = _button(foot, UiKit.Kind.SECONDARY)
	_back.pressed.connect(func() -> void: pressed.emit(_back_id))
	visible = false


func _label(parent: Control, role: String, size_pt: float) -> Label:
	var l := Label.new()
	UiKit.style_label(l, role, pt, size_pt)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(parent: Control, kind: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	UiKit.style_button(b, kind, pt)
	b.custom_minimum_size = Vector2(UiKit.px(140.0, pt), UiKit.px(UiKit.TOUCH, pt))
	parent.add_child(b)
	return b


## Up, with the save's stars and best runs. `back`: the second button's id, which is its word too ("" none).
func open(save: Dictionary, track: String, back := "") -> void:
	keep = save
	_back_id = back
	_back.name = "Card_" + (back if back != "" else "none")
	_back.visible = back != ""
	_back.text = DriftUi.w(back) if back != "" else ""
	(find_child("Card_start", true, false) as Button).text = DriftUi.w("start")
	_head.text = "%s   ★ %d / %d" % [DriftUi.w("tracks"), DriftStars.kept_in_all(keep), DriftStars.EACH * _tiles.size()]
	for id: String in _tiles:
		(_tiles[id] as Tile).show_save(DriftStars.kept(keep, id), int(keep.get(DriftStars.run_key(id), 0)))
	visible = true
	choose(track)


func choose(id: String) -> void:
	chosen = id
	for k: String in _tiles:
		_tiles[k].chosen = k == id
		_tiles[k].queue_redraw()
	var ln: RefCounted = (_tiles[id] as Tile).line
	_what.text = DriftUi.pick(ln.asks)
	_goals.text = goals_text(ln, DriftStars.kept(keep, id))
	_place()


## The next or the last tile (the keyboard, a gamepad).
func move(way: int) -> void:
	var ids := DriftLine.ids()
	choose(ids[posmod(ids.find(chosen) + way, ids.size())])


func ids() -> PackedStringArray:
	return PackedStringArray(["start"]) if _back_id == "" else PackedStringArray(["start", _back_id])


## A track's three goals in words, a star before each that is earned; with a run's points, how far it got towards those
## still missing (an old star beside this run's lower number reads as a mistake).
static func goals_text(ln: RefCounted, mask: int, sep := "     ", run: RefCounted = null) -> String:
	var out := PackedStringArray()
	for i in ln.goals.size():
		out.append("%s %s" % ["★" if mask & (1 << i) else "☆", goal_text(ln, i, null if mask & (1 << i) else run)])
	return sep.join(out)


static func goal_text(ln: RefCounted, i: int, run: RefCounted = null) -> String:
	return DriftUi.pick(goal_words(ln.goals[i], ln.rival, run))


## The chooser's goal in both languages, also used away from the venue without laying a track.
static func goal_words(goal: Array, rival: Array, run: RefCounted = null) -> Array:
	var amount := DriftUi.num(int(goal[1]))
	if run != null:
		amount = "%s / %s" % [DriftUi.num(DriftStars.has(goal, run)), amount]
	if str(goal[0]) == "points":
		return ["%s: %s" % [rival[0], amount], "%s: %s" % [rival[1], amount]]
	var words := DriftLine.word("goal_" + str(goal[0]))
	return [str(words[0]) % amount, str(words[1]) % amount]


func _process(_dt: float) -> void:
	if visible:
		_place()


## Under the top strip, as wide as four tiles need.
func _place() -> void:
	var full := get_viewport_rect().size
	size = full
	var top := float(UiKit.px(62.0, pt))
	var gap := float(UiKit.px(8.0, pt))
	var wide := minf(full.x - float(UiKit.px(100.0, pt)), float(UiKit.px(820.0, pt)))
	_panel.size = Vector2(wide, minf(full.y - top - gap, float(UiKit.px(360.0, pt))))
	_panel.position = Vector2((full.x - _panel.size.x) * 0.5, top + (full.y - top - gap - _panel.size.y) * 0.5)
