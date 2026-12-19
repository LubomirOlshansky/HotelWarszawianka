extends Node
## Open Space Grand Prix's way in (PR 3a "into the city", docs/design/chair-race.md 13.3 and 13.9): the
## still pixel screens between the car and the race, on a 216-row canvas of their own over the whole
## screen (chair_match.gd's structure: a SubViewport drawn once per change, a TextureRect covering).
## No 3D lobby room.
##
##   LOBBY  the Spire's staff lobby: the bank's mark over the back desk, Pan Zenek behind it with his
##          line (dialogue.json `chair_guard`, chosen by chair_race.gd), the lifts on the right, the
##          window band with the hour's sky, the league chips (locked ones grey; a tap picks an open
##          one), the day's bonus count, RACE under the right thumb and LEAVE under the left;
##   LIFT   the doors shut and the floor counter runs 0 to 45 in LIFT_S s, then `lift_done`;
##   BYE    the lobby again with Zenek's goodbye and TO THE CAR (any tap after BYE_ARM s, or BYE_S s);
##   SKINS  PR 3b: YOUR CHAIR, the player's chairs side by side (riders.png's office chair, skins.png's
##          others), the locked ones dark with what opens them, the picked one framed; a tap on an open one
##          picks it (`skin_picked`), BACK to the lobby.
##   PANEL  Circle Back (the `chairs_3d` setting, `state.floors`): RACE first opens the lift's panel, two lit
##          buttons with a preview each, "45 · PIXEL · OPEN SPACE GRAND PRIX" (six seats) and "38 · 3D ·
##          CIRCLE BACK" (eight seats), the last one picked lit (`state.floor`). A tap on a button picks its
##          floor (`floor_pressed`, before any money moves); arrows move the light, Enter takes it, Esc
##          goes back. The lift then counts to the picked floor.
## PR 3b, after hours: with `state.night` the RACE button is AFTER HOURS (chair_race.gd's words) and the
## bonus chip shows the picked league's medals; the CHAIR button between LEAVE and RACE opens SKINS.
##
## chair_race.gd owns every rule (the fund, the slots, the leagues); this only draws what it is given
## (`show_lobby(state)`) and says which button was pressed. Keys: Enter races, Esc leaves, 1-3 the league.
##
## Cost: drawn only when the screen changes (UPDATE_ONCE), the lift's 1.2 s every frame; about 150 rects.

signal race_pressed(league: String)
signal leave_pressed
signal lift_done
signal bye_done
signal skin_picked(id: String)
## The lift panel's pick (Circle Back): 45 the pixel race, 38 the 3D one; then chair_race.gd pays and lifts.
signal floor_pressed(floor_no: int, league: String)

const Kit := preload("res://scripts/pixel_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Sim := preload("res://scripts/chair_sim.gd")
const Match := preload("res://scripts/chair_match.gd")
const Art := preload("res://scripts/chair_art.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Gamepad := preload("res://scripts/gamepad.gd")

enum Screen { NONE, LOBBY, LIFT, BYE, SKINS, PANEL }

const H := 216
const LIFT_S := 1.2
const BYE_ARM := 0.5
const BYE_S := 6.0
## The leagues shown as chips (the gentle profile is STAŻ's first races, never a chip of its own).
const CHIPS := ["staz", "etat", "zarzad"]
const BTN_W := 118.0
const BTN_H := 26.0
## Pan Zenek's uniform and the lobby's stone.
const UNIFORM := Color("#2b3550")
const STONE := Color("#c9c2b4")
const STONE_D := Color("#a39b8c")

var screen := Screen.NONE
var pt := 1.0
var hour := 12.0
var log_on := false
## What the lobby shows (chair_race.gd `_lobby_state`): "line" the guard's words (already in the player's
## language), "open" the leagues open (PackedStringArray of CHIPS), "league" the one picked, "race" the
## RACE button's words, "bonus" [used, of] today's paid races; PR 3b: "night" (after hours), "medals"
## {league: 0..3}, "skin" the picked chair's id, "skins" [[id, open, name, what opens it], ...] in order.
var state: Dictionary = {}
var W := Match.MIN_W

var _layer: CanvasLayer
var _vp: SubViewport
var _canvas: Node2D
var _pen: Kit
var _t := 0.0
var _race_rect := Rect2()
var _leave_rect := Rect2()
var _chip_rects: Array[Rect2] = []
var _chair_rect := Rect2()
var _skin_rects: Array[Rect2] = []
## The lift panel's two buttons (floor 45, floor 38) and the lit one.
var _floor_rects: Array[Rect2] = []
var _lit := 45
## The floor the lift is going to.
var _to := 45


func _ready() -> void:
	set_process(false)


func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_vp = SubViewport.new()
	_vp.size = Vector2i(Match.MIN_W, H)
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vp.snap_2d_transforms_to_pixel = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_vp)
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw)
	_vp.add_child(_canvas)
	_pen = Kit.new(_canvas)
	var tex := TextureRect.new()
	tex.texture = _vp.get_texture()
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(tex)
	_layer.visible = false
	get_viewport().size_changed.connect(_resize)


func _resize() -> void:
	if _vp == null:
		return
	W = Match.canvas_w(_screen())
	_vp.size = Vector2i(W, H)
	_redraw()


func _screen() -> Vector2:
	return get_viewport().get_visible_rect().size


func _redraw() -> void:
	if _canvas == null:
		return
	_canvas.queue_redraw()
	if _vp.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _log(text: String) -> void:
	if log_on:
		print("chairs: " + text)


func _w(key: String) -> String:
	var p := Sim.ui(key)
	return Lang.pick(str(p[0]), str(p[1]))


# --- the screens --------------------------------------------------------------------------------

func _open(s: Screen) -> void:
	if _layer == null:
		_build()
	screen = s
	_t = 0.0
	_layer.visible = true
	_resize()
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if s == Screen.LIFT else SubViewport.UPDATE_ONCE
	set_process(s != Screen.LOBBY)
	_redraw()


## The lobby with `st` (see `state`).
func show_lobby(st: Dictionary) -> void:
	state = st
	_open(Screen.LOBBY)
	_log("lobby: '%s' league %s, %s, bonuses %s" % [str(st.get("line", "")), str(st.get("league", "")),
			str(st.get("race", "")), str(st.get("bonus", []))])


## The lift up to `floor_no` (LIFT_S s, then `lift_done`).
func show_lift(floor_no := 45) -> void:
	_to = floor_no
	_open(Screen.LIFT)


## Circle Back: the lift's panel, the last floor lit.
func show_panel() -> void:
	_lit = 38 if int(state.get("floor", 45)) == 38 else 45
	_open(Screen.PANEL)
	_log("panel: floor %d lit" % _lit)


## The panel's floor `floor_no` taken (a tap, Enter, the pad, a check).
func press_floor(floor_no: int) -> void:
	if screen != Screen.PANEL or not floor_no in [38, 45]:
		return
	_lit = floor_no
	state["floor"] = floor_no
	_log("floor picked: %d" % floor_no)
	floor_pressed.emit(floor_no, str(state.get("league", "staz")))


func floor_at(floor_no: int) -> Vector2:
	var i := 0 if floor_no == 45 else 1
	return _floor_rects[i].get_center() if i < _floor_rects.size() else Vector2.INF


## The goodbye: Zenek's `line`, then TO THE CAR.
func show_bye(line: String) -> void:
	state["line"] = line
	_open(Screen.BYE)
	_log("bye: '%s'" % line)


func hide_all() -> void:
	screen = Screen.NONE
	set_process(false)
	if _layer != null:
		_layer.visible = false
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED


func showing() -> bool:
	return screen != Screen.NONE


func _process(dt: float) -> void:
	_t += dt
	match screen:
		Screen.LIFT:
			_canvas.queue_redraw()
			if _t >= LIFT_S:
				hide_all()
				lift_done.emit()
		Screen.BYE:
			if _t >= BYE_S:
				_bye()


func _bye() -> void:
	hide_all()
	bye_done.emit()


# --- input --------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if screen == Screen.NONE:
		return
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
		var command := Gamepad.command(event)
		var back := Gamepad.closes(event)
		match screen:
			Screen.LOBBY:
				if command == "primary":
					press_race()
				elif back:
					press_leave()
				elif command in ["flash", "radio"]:
					var leagues: PackedStringArray = state.get("open", PackedStringArray())
					if not leagues.is_empty():
						var i := leagues.find(str(state.get("league", "")))
						pick(leagues[wrapi(i + (-1 if command == "flash" else 1), 0, leagues.size())])
			Screen.SKINS:
				if back or command == "primary":
					show_skins(false)
			Screen.PANEL:
				if command == "primary":
					press_floor(_lit)
				elif back:
					_open(Screen.LOBBY)
				elif command in ["flash", "radio"]:
					_lit = 38 if _lit == 45 else 45
					_redraw()
			Screen.BYE:
				if back or command == "primary":
					_bye()
		return
	var at := Vector2.INF
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		at = (event as InputEventScreenTouch).position
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var k := (event as InputEventKey).keycode
		get_viewport().set_input_as_handled()
		if screen == Screen.BYE:
			if k in [KEY_ENTER, KEY_ESCAPE, KEY_SPACE]:
				_bye()
			return
		if screen == Screen.SKINS:
			if k in [KEY_ESCAPE, KEY_ENTER]:
				show_skins(false)
			return
		if screen == Screen.PANEL:
			match k:
				KEY_ENTER, KEY_SPACE:
					press_floor(_lit)
				KEY_ESCAPE:
					_open(Screen.LOBBY)
				KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_TAB:
					_lit = 38 if _lit == 45 else 45
					_redraw()
			return
		if screen != Screen.LOBBY:
			return
		match k:
			KEY_ENTER, KEY_SPACE:
				press_race()
			KEY_ESCAPE:
				press_leave()
			KEY_1, KEY_2, KEY_3:
				pick(CHIPS[k - KEY_1])
			KEY_C:
				show_skins(true)
		return
	if at == Vector2.INF:
		if event is InputEventScreenDrag or event is InputEventMouseButton or event is InputEventMouseMotion:
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	tap(Match.to_canvas(_screen(), at))


## A tap at canvas px `c` (the check presses through here).
func tap(c: Vector2) -> void:
	match screen:
		Screen.BYE:
			if _t >= BYE_ARM:
				_bye()
		Screen.PANEL:
			if _leave_rect.grow(3.0).has_point(c):
				_open(Screen.LOBBY)
				return
			for i in _floor_rects.size():
				if _floor_rects[i].grow(2.0).has_point(c):
					press_floor(45 if i == 0 else 38)
		Screen.SKINS:
			if _leave_rect.grow(3.0).has_point(c):
				show_skins(false)
				return
			for i in _skin_rects.size():
				if _skin_rects[i].has_point(c):
					pick_skin(str((state.get("skins", []) as Array)[i][0]))
		Screen.LOBBY:
			if _race_rect.grow(3.0).has_point(c):
				press_race()
			elif _leave_rect.grow(3.0).has_point(c):
				press_leave()
			elif _chair_rect.grow(3.0).has_point(c):
				show_skins(true)
			else:
				for i in _chip_rects.size():
					if _chip_rects[i].grow(2.0).has_point(c):
						pick(CHIPS[i])


func press_race() -> void:
	if screen != Screen.LOBBY:
		return
	if bool(state.get("floors", false)):
		show_panel()
		return
	race_pressed.emit(str(state.get("league", "staz")))


func press_leave() -> void:
	if screen != Screen.LOBBY:
		return
	leave_pressed.emit()


## Picks an open league (a locked chip does nothing).
func pick(league: String) -> void:
	if league in (state.get("open", PackedStringArray()) as PackedStringArray) and league != str(state.get("league", "")):
		state["league"] = league
		_log("league picked: %s" % league)
		_redraw()


## PR 3b: YOUR CHAIR over the lobby (`on`), or back to the lobby.
func show_skins(on: bool) -> void:
	if on and screen == Screen.LOBBY:
		_open(Screen.SKINS)
		_log("skins: %s" % str(state.get("skins", [])))
	elif not on and screen == Screen.SKINS:
		_open(Screen.LOBBY)


## Picks an open chair (a locked one does nothing); chair_race.gd keeps it (`skin_picked`).
func pick_skin(id: String) -> void:
	for row: Array in state.get("skins", []):
		if str(row[0]) == id and bool(row[1]) and id != str(state.get("skin", "office")):
			state["skin"] = id
			_log("skin picked: %s" % id)
			skin_picked.emit(id)
			_redraw()


## The canvas centre of skin `id`'s cell on YOUR CHAIR (INF when not laid out).
func skin_at(id: String) -> Vector2:
	var sk: Array = state.get("skins", [])
	for i in mini(sk.size(), _skin_rects.size()):
		if str(sk[i][0]) == id:
			return _skin_rects[i].get_center()
	return Vector2.INF


func chair_at() -> Vector2:
	return _chair_rect.get_center()


## The canvas centre of a button (the check and the autopilot press through `tap`).
func race_at() -> Vector2:
	return _race_rect.get_center()


func leave_at() -> Vector2:
	return _leave_rect.get_center()


func chip_at(league: String) -> Vector2:
	var i := CHIPS.find(league)
	return _chip_rects[i].get_center() if i >= 0 and i < _chip_rects.size() else Vector2.INF


## Button rects in screen px (the HUD check's 44 pt rule), from the layout of the last draw.
func button_px() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var s := _screen()
	var k := maxf(s.y / float(H), s.x / float(W))
	var o := (s - Vector2(W, H) * k) * 0.5
	for r: Rect2 in [_race_rect, _leave_rect]:
		out.append(Rect2(r.position * k + o, r.size * k))
	return out


# --- drawing ------------------------------------------------------------------------------------

## The layout without drawing (a dry pen), so a check can press before a frame was drawn.
func layout() -> void:
	var keep := _pen.ci
	_pen.ci = null
	_draw()
	_pen.ci = keep


func _sky() -> Color:
	if hour >= 21.0 or hour < 5.5:
		return Kit.SKY_NIGHT
	if hour >= 18.5 or hour < 7.0:
		return Kit.SKY_DUSK
	return Kit.SKY_DAY


func _draw() -> void:
	var p := _pen
	p.rects = 0
	if screen == Screen.LIFT:
		_draw_lift()
		return
	_draw_room()
	if screen == Screen.SKINS:
		_draw_skins()
		return
	if screen == Screen.PANEL:
		_draw_panel()
		return
	_draw_guard(W * 0.34, 150.0)
	var line := str(state.get("line", ""))
	if line != "":
		var bw := minf(236.0, W * 0.56)
		var rows := Kit.wrap(line, int(bw - 10))
		var bx := clampf(W * 0.34 - 40.0, 6.0, W - bw - 6.0)
		var bh := 6.0 + rows.size() * 10.0
		p.bubble(bx, 92.0 - bh, bw, _w("guard_name"), rows, W * 0.34 + 4.0, Kit.GOLD)
	var safe := _safe()
	p.text(_w("lobby_title"), safe.x + 6, 4, Kit.GOLD)
	if screen == Screen.BYE:
		_race_rect = Rect2()
		_leave_rect = Rect2(W - safe.y - BTN_W - 8, H - BTN_H - 10, BTN_W, BTN_H)
		p.button(_leave_rect.position.x, _leave_rect.position.y, BTN_W, _w("to_car"), true, BTN_H)
		return
	var bonus: Array = state.get("bonus", [0, 3])
	var bt := _w("bonuses_today") % [int(bonus[0]), int(bonus[1])]
	var bc := Kit.GOLD if int(bonus[0]) < int(bonus[1]) else Kit.CHALK_D
	if bool(state.get("night", false)):
		# PR 3b: after hours, the picked league's medals in place of the day's bonuses.
		var got := int((state.get("medals", {}) as Dictionary).get(str(state.get("league", "staz")), 0))
		bt = _w("medals") % got
		bc = Kit.GOLD if got > 0 else Kit.CHALK_D
	p.chip(W - safe.y - Kit.text_w(bt) - 15, 3, bt, bc)
	# The league chips.
	_chip_rects.clear()
	var open: PackedStringArray = state.get("open", PackedStringArray(["staz"]))
	var cx := safe.x + 8.0
	var cy := H - BTN_H - 25.0
	for lg: String in CHIPS:
		var on := lg in open
		var label := _w("league_" + lg) if on else "%s · %s" % [_w("league_" + lg), _w("locked")]
		var picked := lg == str(state.get("league", ""))
		var edge := Kit.GOLD if picked else (Kit.SLATE_L if on else Kit.SLATE_D)
		var w := p.chip(cx, cy, label, Kit.GOLD if picked else (Kit.LINE if on else Kit.CHALK_D), "", 0.0, edge)
		if picked:
			p.frame(cx - 1, cy - 1, w + 2, 15, Kit.GOLD)
		_chip_rects.append(Rect2(cx, cy - 6, w, 25))
		cx += w + 6.0
	# RACE under the right thumb, LEAVE under the left.
	_race_rect = Rect2(W - safe.y - BTN_W - 8, H - BTN_H - 6, BTN_W, BTN_H)
	_leave_rect = Rect2(safe.x + 8, H - BTN_H - 6, BTN_W * 0.7, BTN_H)
	p.button(_race_rect.position.x, _race_rect.position.y, BTN_W, str(state.get("race", _w("race_go"))), true, BTN_H)
	p.button(_leave_rect.position.x, _leave_rect.position.y, _leave_rect.size.x, _w("leave"), false, BTN_H)
	# PR 3b: YOUR CHAIR between them.
	var chw := maxf(64.0, Kit.text_w(_w("chair_btn")) + 16.0)
	_chair_rect = Rect2(roundf((_leave_rect.end.x + _race_rect.position.x - chw) * 0.5), H - BTN_H - 6, chw, BTN_H)
	p.button(_chair_rect.position.x, _chair_rect.position.y, chw, _w("chair_btn"), false, BTN_H)


## PR 3b: YOUR CHAIR: the chairs side by side facing the camera, the locked ones dark with what opens
## them, the picked one framed gold; BACK bottom left.
func _draw_skins() -> void:
	var p := _pen
	var safe := _safe()
	p.rect(0, 0, W, H, Color(Kit.INK, 0.72))
	p.text(_w("skins_title"), W * 0.5, 8, Kit.GOLD, 2, true)
	var sk: Array = state.get("skins", [])
	_skin_rects.clear()
	var cw := 70.0
	var x0 := roundf((W - cw * sk.size()) * 0.5)
	var col := Art.DRAWN.find(2) * Art.POSES
	for i in sk.size():
		var row: Array = sk[i]
		var id := str(row[0])
		var open := bool(row[1])
		var r := Rect2(x0 + i * cw + 3, 34, cw - 6, 132)
		_skin_rects.append(r)
		var picked := id == str(state.get("skin", "office"))
		p.card(r.position.x, r.position.y, r.size.x, r.size.y, Color(Kit.SLATE_D, 0.92), Kit.GOLD if picked else (Kit.SLATE_L if open else Kit.INK))
		var srow := Art.skin_row_of(id)
		var tex: Texture2D = Art.sheet(id)
		var src := Rect2(col * Art.RW, maxi(srow, 0) * Art.RH, Art.RW, Art.RH)
		p.sprite(tex, src, r.position.x + (r.size.x - Art.RW) * 0.5, r.position.y + 6, 1.0, Color.WHITE if open else Color(0.12, 0.12, 0.16, 1.0))
		var rows := Kit.wrap(str(row[2]), int(r.size.x - 6))
		for k in mini(rows.size(), 2):
			p.text(rows[k], r.get_center().x, r.position.y + 80 + k * 10, Kit.LINE if open else Kit.CHALK_D, 1, true)
		var foot := _w("picked") if picked else ("" if open else str(row[3]))
		var frows := Kit.wrap(foot, int(r.size.x - 6))
		for k in mini(frows.size(), 2):
			p.text(frows[k], r.get_center().x, r.position.y + 104 + k * 10, Kit.GOLD if picked else Kit.CHALK_D, 1, true)
	_race_rect = Rect2()
	_leave_rect = Rect2(safe.x + 8, H - BTN_H - 6, BTN_W * 0.7, BTN_H)
	p.button(_leave_rect.position.x, _leave_rect.position.y, _leave_rect.size.x, _w("back"), false, BTN_H)


## The safe area's left and right insets on the canvas.
func _safe() -> Vector2:
	var s := _screen()
	var safe: Rect2 = ScreenPoints.measure(s)["safe"]
	var a := Match.to_canvas(s, safe.position)
	var b := Match.to_canvas(s, safe.end)
	return Vector2(maxf(0.0, a.x), maxf(0.0, W - b.x))


## The staff lobby: the window band with the hour's sky and Wola's roofs, the stone wall, the bank's
## mark on the wall beside the desk, the lifts, the floor.
func _draw_room() -> void:
	var p := _pen
	p.rect(0, 0, W, H, STONE_D)
	# The window band along the top.
	var sky := _sky()
	p.rect(0, 14, W, 34, sky)
	var night := sky == Kit.SKY_NIGHT
	for k in range(0, int(W), 22):
		var bh := 8.0 + float((k * 37) % 17)
		p.rect(k, 48 - bh, 18, bh, Kit.NIGHT2 if night else Kit.CONCRETE_D)
		if night:
			for wy in range(int(48 - bh) + 2, 46, 4):
				p.rect(k + 3 + (wy % 3) * 4, wy, 2, 1, Kit.AMBER_L)
	for k in range(0, int(W), 48):
		p.rect(k, 14, 2, 34, Kit.STEEL_D)
	p.rect(0, 14, W, 1, Kit.STEEL)
	p.rect(0, 47, W, 2, Kit.STEEL_D)
	# The wall and its joints.
	p.rect(0, 49, W, 103, STONE)
	for y in range(64, 150, 18):
		p.rect(0, y, W, 1, STONE_D)
	# The bank's mark on the wall beside the desk (chair_art.gd's: a gold crisps bag with a pretzel on bottle green).
	var mx := W * 0.34 - 74.0
	p.rect(mx - 22, 98, 44, 28, Kit.BOTTLE)
	p.frame(mx - 22, 98, 44, 28, Kit.GOLD)
	p.rect(mx - 6, 102, 12, 20, Kit.GOLD)
	p.rect(mx + 3, 103, 2, 18, Kit.AMBER)
	p.rect(mx - 4, 107, 3, 3, Kit.BOTTLE)
	p.rect(mx + 1, 107, 3, 3, Kit.BOTTLE)
	p.rect(mx - 3, 112, 6, 2, Kit.BOTTLE)
	# The lifts on the right: three chrome doors, the fourth (Zenek's "lift four") lit.
	var lx := W * 0.62
	for k in 3:
		var dx := lx + k * 40.0
		p.rect(dx, 70, 32, 82, Kit.STEEL)
		p.rect(dx + 2, 76, 28, 76, Kit.CHROME)
		p.rect(dx + 15, 76, 2, 76, Kit.STEEL_D)
		p.rect(dx + 8, 60, 16, 8, Kit.INK)
		p.text("4" if k == 2 else "0", dx + 16, 60, Kit.GO if k == 2 else Kit.CHALK_D, 1, true)
	# The floor.
	p.rect(0, 152, W, H - 152, Kit.SLATE_D)
	for k in range(0, int(W), 32):
		p.rect(k, 152, 1, H - 152, Kit.SLATE_L)
	p.rect(0, 152, W, 1, Kit.CHROME)


## Pan Zenek behind the desk at (cx, the desk's top `y`): grey hair under a peaked cap, a moustache, a
## navy uniform with a gold badge, a lamp and a logbook on the desk.
func _draw_guard(cx: float, y: float) -> void:
	var p := _pen
	var skin: Color = Kit.SKIN[1]
	# Body and arms.
	p.rect(cx - 13, y - 26, 26, 26, UNIFORM)
	p.rect(cx - 17, y - 22, 5, 18, UNIFORM)
	p.rect(cx + 12, y - 22, 5, 18, UNIFORM)
	p.rect(cx - 2, y - 26, 4, 8, Kit.LINE)
	p.rect(cx - 1, y - 24, 2, 6, Kit.INK)
	p.rect(cx + 5, y - 20, 4, 4, Kit.GOLD)
	# Head: face, grey sideburns, the moustache, the cap.
	p.rect(cx - 7, y - 42, 14, 15, skin)
	p.rect(cx - 8, y - 38, 2, 6, Kit.HAIR_GR)
	p.rect(cx + 6, y - 38, 2, 6, Kit.HAIR_GR)
	p.rect(cx - 4, y - 36, 2, 2, Kit.INK)
	p.rect(cx + 2, y - 36, 2, 2, Kit.INK)
	p.rect(cx - 5, y - 32, 10, 2, Kit.HAIR_GR)
	p.rect(cx - 9, y - 46, 18, 5, UNIFORM)
	p.rect(cx - 10, y - 42, 20, 2, Kit.INK)
	p.rect(cx - 2, y - 45, 4, 3, Kit.GOLD)
	# The desk.
	p.rect(cx - 46, y, 92, 3, Kit.WOOD_L)
	p.rect(cx - 44, y + 3, 88, 12, Kit.WOOD)
	p.rect(cx - 44, y + 3, 88, 1, Kit.WOOD_D)
	p.rect(cx - 36, y - 4, 14, 4, Kit.PAPER_D)
	p.rect(cx + 26, y - 9, 2, 9, Kit.STEEL_D)
	p.rect(cx + 22, y - 12, 10, 4, Kit.GO if _sky() == Kit.SKY_NIGHT else Kit.STEEL)


## Circle Back: the lift's panel over the lobby, a steel plate with two lit buttons and their previews.
func _draw_panel() -> void:
	var p := _pen
	var safe := _safe()
	p.rect(0, 0, W, H, Color(Kit.VOID, 0.55))
	var pw := minf(W - safe.x - safe.y - 16.0, 330.0)
	var px := roundf((W - pw) * 0.5)
	p.rect(px, 14, pw, H - 52, Kit.STEEL_D)
	p.frame(px, 14, pw, H - 52, Kit.CHROME)
	p.text(_w("lift_pick"), W * 0.5, 20, Kit.CHROME, 1, true)
	_floor_rects.clear()
	var bw := roundf((pw - 18.0) * 0.5)
	for i in 2:
		var no := 45 if i == 0 else 38
		var r := Rect2(px + 6 + i * (bw + 6), 34, bw, H - 82)
		_floor_rects.append(r)
		var lit := no == _lit
		p.rect(r.position.x, r.position.y, r.size.x, r.size.y, Kit.SLATE_D)
		p.frame(r.position.x, r.position.y, r.size.x, r.size.y, Kit.GOLD if lit else Kit.SLATE_L)
		if lit:
			p.frame(r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, Kit.GOLD)
		# The button: a round lamp with the floor number, lit gold or dark steel.
		var cx := r.get_center().x
		p.rect(cx - 13, r.position.y + 5, 26, 18, Kit.GOLD if lit else Kit.STEEL)
		p.text(str(no), cx, r.position.y + 9, Kit.INK, 1, true)
		_preview(no, Rect2(r.position.x + 5, r.position.y + 27, r.size.x - 10, r.size.y - 58))
		p.text(_w("floor45" if no == 45 else "floor38"), cx, r.end.y - 28, Kit.GOLD if lit else Kit.LINE, 1, true)
		p.text(_w("floor45_name" if no == 45 else "floor38_name"), cx, r.end.y - 19, Kit.LINE, 1, true)
		p.text(_w("seats") % (6 if no == 45 else 8), cx, r.end.y - 10, Kit.CHALK_D, 1, true)
	_leave_rect = Rect2(safe.x + 8, H - BTN_H - 6, BTN_W * 0.7, BTN_H)
	p.button(_leave_rect.position.x, _leave_rect.position.y, _leave_rect.size.x, _w("back"), false, BTN_H)


## A floor's preview: 45 the pixel race's desks from above, 38 Circle Back's marble floor with the gold
## clock rings under the cream ceiling, as small pictures drawn with the pen.
func _preview(no: int, r: Rect2) -> void:
	var p := _pen
	if no == 45:
		p.rect(r.position.x, r.position.y, r.size.x, r.size.y, Kit.COURT)
		for row in 3:
			for col in 4:
				p.rect(r.position.x + 6 + col * (r.size.x - 12) / 4.0, r.position.y + 6 + row * (r.size.y - 10) / 3.0, 10, 6, Kit.WOOD_L)
		var chairs := [Kit.US, Kit.THEM, Kit.GOLD, Kit.CUP_L, Kit.PURPLE, Kit.LINE]
		for i in 6:
			p.rect(r.position.x + 8 + i * 9, r.end.y - 9, 5, 5, chairs[i])
		return
	var cream := Color("#fff9e8")
	var green := Color("#07392f")
	p.rect(r.position.x, r.position.y, r.size.x, r.size.y * 0.42, cream)
	p.rect(r.position.x, r.position.y + r.size.y * 0.42, r.size.x, r.size.y * 0.58, Color("#e8e2d8"))
	for i in 5:
		p.rect(r.position.x + 4 + i * (r.size.x - 8) / 5.0, r.position.y + 4, (r.size.x - 8) / 5.0 - 4, 2, Color("#d9c7a2"))
	var c := Vector2(r.get_center().x, r.position.y + r.size.y * 0.3)
	p.frame(c.x - 14, c.y - 6, 28, 12, Color("#ffd07e"))
	p.frame(c.x - 9, c.y - 9, 18, 18, Color("#c9a24a"))
	p.rect(c.x - 4, c.y - 3, 8, 6, green)
	for i in 8:
		var x := r.position.x + 6 + i * (r.size.x - 12) / 8.0
		p.rect(x, r.end.y - 12 - (i % 2) * 5, 4, 6, green if i == 0 else Color("#ff965c"))


## The lift: steel doors closed, the floor counter running 0 to the picked floor (45, or 38 for Circle Back).
func _draw_lift() -> void:
	var p := _pen
	p.rect(0, 0, W, H, Kit.STEEL_D)
	p.rect(W * 0.5 - 70, 30, 140, H - 30, Kit.CHROME)
	p.rect(W * 0.5 - 1, 30, 2, H - 30, Kit.STEEL_D)
	p.rect(W * 0.5 - 30, 8, 60, 18, Kit.INK)
	var f := clampi(int(round(float(_to) * clampf(_t / LIFT_S, 0.0, 1.0))), 0, _to)
	p.text("%d" % f, W * 0.5, 10, Kit.GO, 2, true)
	p.text(_w("floor") % f, W * 0.5, H - 20, Kit.INK, 1, true)
