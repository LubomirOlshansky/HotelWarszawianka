## Checks the padel 3D controls (controls.gd) against the measured behaviour and the HUD layout
## (match_hud.gd) against the reference's element rects at 844x390 and 932x430.
## Run: HOME=... godot --headless --path game --script res://tools/check_padel3d_controls.gd -- --nosave
extends SceneTree

const Controls := preload("res://scripts/padel3d/controls.gd")
const MatchHud := preload("res://scripts/padel3d/match_hud.gd")

## Reference rects [x, y, w, h] copied from measure.json (serve capture), logical px.
const REF_844: Dictionary = {"camera": [746.0, 10.0, 36.0, 36.0], "pause": [788.0, 10.0, 36.0, 36.0],
	"stick": [42.2, 276.4, 98.0, 98.0], "lob": [747.0, 234.3, 52.9, 52.9],
	"special": [663.7, 290.1, 52.9, 52.9], "swing": [725.4, 298.0, 76.4, 76.4]}
const REF_932: Dictionary = {"camera": [834.0, 10.0, 36.0, 36.0], "pause": [876.0, 10.0, 36.0, 36.0],
	"stick": [46.6, 314.8, 98.0, 98.0], "lob": [830.5, 272.7, 52.9, 52.9],
	"special": [747.3, 328.5, 52.9, 52.9], "swing": [809.0, 336.4, 76.4, 76.4]}

var problems: int = 0
var layout: Dictionary = {}
var pauses: int = 0


func _initialize() -> void:
	var hud: Control = MatchHud.new()
	hud.ui_scale = 1.0
	hud.touch_ui = true
	root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	hud.size = Vector2(844.0, 390.0)
	_check_layout(hud, Vector2(844.0, 390.0), REF_844)
	hud.size = Vector2(932.0, 430.0)
	hud.relayout()
	_check_layout(hud, Vector2(932.0, 430.0), REF_932)
	hud.size = Vector2(844.0, 390.0)
	hud.relayout()
	layout = hud.layout().duplicate()
	_check_hit_areas(hud)
	_check_taps()
	_check_swipes()
	_check_swipe_fps()
	_check_wind_up()
	_check_buttons()
	_check_stick()
	_check_cancel()
	_check_keys_and_pad()
	_check_lost_finger()
	_check_mouse()
	if problems == 0:
		print("padel3d controls: OK")
		quit(0)
	else:
		print("padel3d controls: %d problem(s)" % problems)
		quit(1)


func _bad(msg: String) -> void:
	problems += 1
	print("PROBLEM: ", msg)


func _near(what: String, got: float, want: float, tol: float) -> void:
	if absf(got - want) > tol:
		_bad("%s: %.4f, wanted %.4f (+-%.3f)" % [what, got, want, tol])


func _check_layout(hud: Control, view: Vector2, ref: Dictionary) -> void:
	var l: Dictionary = hud.layout()
	for key: String in ref:
		var want: Array = ref[key]
		var got: Rect2 = l[key]
		var tag: String = "%dx%d %s" % [int(view.x), int(view.y), key]
		_near(tag + " x", got.position.x, want[0], 1.5)
		_near(tag + " y", got.position.y, want[1], 1.5)
		_near(tag + " w", got.size.x, want[2], 1.5)
		_near(tag + " h", got.size.y, want[3], 1.5)


func _check_hit_areas(hud: Control) -> void:
	var l: Dictionary = hud.layout()
	for key: String in ["camera_hit", "pause_hit", "lob", "special", "swing"]:
		var r: Rect2 = l[key]
		if r.size.x < 44.0 or r.size.y < 44.0:
			_bad("touch target %s under 44 px: %s" % [key, r.size])
	var zone: Rect2 = l.stick_zone
	# The zone is the stick a player sees and a thumb's width around it: more swallows swipes unseen.
	var seen: Rect2 = (l.stick as Rect2).grow(MatchHud.STICK_PAD)
	if not zone.encloses(l.stick) or zone.position.x > 0.0 or zone.end.y < 390.0:
		_bad("stick zone %s does not reach from the stick %s to the corner" % [zone, l.stick])
	if zone.end.x > seen.end.x + 0.5 or zone.position.y < seen.position.y - 0.5:
		_bad("stick zone %s is wider than the stick a player sees, %s" % [zone, seen])


func _touch(c: RefCounted, index: int, pos: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = down
	c.feed(e, layout)


func _drag(c: RefCounted, index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	c.feed(e, layout)


func _key(c: RefCounted, code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = down
	c.feed(e, layout)


func _pad_btn(c: RefCounted, button: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = down
	c.feed(e, layout)


func _pad_axis(c: RefCounted, axis: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = v
	c.feed(e, layout)


func _fresh() -> RefCounted:
	var c: RefCounted = Controls.new()
	c.pointer_clock = _frame_clock_usec.bind(weakref(c))
	c.command(0.0)
	return c


func _frame_clock_usec(clock_owner: WeakRef) -> int:
	return roundi(clock_owner.get_ref()._clock * 1000000.0)


func _expect(tag: String, cmd: Dictionary, seq: int, shot: StringName, aim: float, depth: float, power: float) -> void:
	if int(cmd.seq) != seq:
		_bad("%s: seq %d, wanted %d" % [tag, int(cmd.seq), seq])
		return
	if cmd.shot != shot:
		_bad("%s: shot %s, wanted %s" % [tag, cmd.shot, shot])
	_near(tag + " aim", float(cmd.aim_x), aim, 0.02)
	_near(tag + " depth", float(cmd.depth), depth, 0.02)
	_near(tag + " power", float(cmd.power), power, 0.05)


func _centre(key: String) -> Vector2:
	return (layout[key] as Rect2).get_center()


func _check_taps() -> void:
	var c: RefCounted = _fresh()
	if c.charge() != 0.0 or int(c.command(0.0).seq) != -1:
		_bad("idle controls must show charge 0 and seq -1")
	c.command(3.0)
	_key(c, KEY_SPACE, true)
	_near("charge at press", c.charge(), 0.62, 0.001)
	c.command(0.4)
	_near("charge after 0.4 s", c.charge(), 0.62 + 0.82 * 0.345, 0.01)
	_key(c, KEY_SPACE, false)
	_expect("space hold", c.command(0.0), 0, &"drive", 0.0, 0.69, 0.62 + 0.82 * 0.345)
	_key(c, KEY_J, true)
	c.command(0.03)
	_key(c, KEY_J, false)
	_expect("quick tap", c.command(0.0), 1, &"drive", 0.0, 0.69, 0.62)
	_key(c, KEY_J, true)
	c.command(3.0)
	_key(c, KEY_J, false)
	_near("power cap", float(c.command(0.0).power), 1.0, 0.001)
	_touch(c, 0, Vector2(500.0, 120.0), true)
	c.command(0.02)
	_touch(c, 0, Vector2(500.0, 120.0), false)
	_expect("court tap", c.command(0.0), 3, &"drive", 0.0, 0.69, 0.62)
	_touch(c, 0, _centre("swing"), true)
	c.command(0.5)
	if not c.pressed.has(&"swing"):
		_bad("swing button has no pressed state")
	_touch(c, 0, _centre("swing"), false)
	_expect("hit button hold", c.command(0.0), 4, &"drive", 0.0, 0.69, 0.62 + 0.82 * 0.445)
	c.high_ball = true
	_touch(c, 0, _centre("swing"), true)
	_touch(c, 0, _centre("swing"), false)
	_expect("hit on high ball", c.command(0.0), 5, &"smash", 0.0, 0.69, 0.62)


func _swipe(c: RefCounted, from: Vector2, to: Vector2, secs: float, index: int = 0) -> void:
	_touch(c, index, from, true)
	for step: int in range(1, 13):
		c.command(secs / 12.0)
		_drag(c, index, from.lerp(to, step / 12.0))
	_touch(c, index, to, false)


## A finger that waits and then flicks was winding up: never weaker than the flick alone (review W2),
## and the ring and the preview say so before it lets go.
func _check_wind_up() -> void:
	var o := Vector2(520.0, 150.0)
	var c: RefCounted = _fresh()
	_swipe(c, o, o + Vector2(100.0, 0.0), 0.08)
	var plain: float = c.command(0.0).power
	_near("flick 100/80", plain, 0.875, 0.01)
	_touch(c, 0, o, true)
	c.command(0.6)
	for step: int in range(1, 9):
		c.command(0.01)
		_drag(c, 0, o + Vector2(100.0, 0.0) * step / 8.0)
	var ring: float = c.charge()
	var shown: Dictionary = c.preview()
	_touch(c, 0, o + Vector2(100.0, 0.0), false)
	var cmd: Dictionary = c.command(0.0)
	_near("a wound-up flick", float(cmd.power), 1.0, 0.01)
	_near("the ring before letting go", ring, float(cmd.power), 0.001)
	if shown.is_empty() or not shown.swiped or absf(float(shown.aim) - float(cmd.aim_x)) > 0.001:
		_bad("the preview %s is not the shot %s" % [shown, cmd])
	# A swipe that ends slowly is a placed ball, however fast it began.
	_touch(c, 0, o, true)
	for step: int in range(1, 5):
		c.command(0.01)
		_drag(c, 0, o + Vector2(60.0, 0.0) * step / 4.0)
	c.command(0.3)
	_touch(c, 0, o + Vector2(60.0, 0.0), false)
	_near("a swipe held at its end", float(c.command(0.0).power), 0.604, 0.01)
	if not c.preview().is_empty() or not c.trail().is_empty():
		_bad("a swipe that ended still shows")
	# The left half of the court, above and beside the stick, belongs to swipes.
	_swipe(c, Vector2(230.0, 250.0), Vector2(290.0, 250.0), 0.12)
	if int(c.command(0.0).seq) != 3 or c.stick_active:
		_bad("a swipe beside the stick was taken for the stick")


func _check_swipe_fps() -> void:
	var start := Vector2(500.0, 120.0)
	for ms: int in [40, 80, 120]:
		var powers: Array[float] = []
		for fps: int in [30, 60, 120]:
			var c := Controls.new()
			c.pointer_clock = func() -> int: return _event_usec
			_event_usec = 1000000
			_touch(c, 0, start, true)
			for frame: int in range(int(ms * fps / 1000.0)):
				c.command(1.0 / fps)
			_event_usec += ms * 1000
			_touch(c, 0, start + Vector2(60.0, 0.0), false)
			powers.append(float(c.command(0.0).power))
		_near("PA11: %d ms swipe across frame rates" % ms, powers.max(), powers.min(), 0.02)
		for power: float in powers:
			_near("PA11: %d ms swipe power" % ms, power, 0.604 + 0.124 * 60.0 / ms, 0.002)


var _event_usec: int = 0


func _check_swipes() -> void:
	var c: RefCounted = _fresh()
	var o := Vector2(520.0, 150.0)
	_swipe(c, o, o + Vector2(20.0, 0.0), 0.12)
	_expect("swipe 20/120", c.command(0.0), 0, &"drive", 20.0 / 65.2, 0.69, 0.51)
	_swipe(c, o, o + Vector2(0.0, -60.0), 0.12)
	_expect("swipe up 60/120", c.command(0.0), 1, &"drive", 0.0, 0.69 + 0.00361 * 60.0, 0.669)
	_swipe(c, o, o + Vector2(0.0, -120.0), 0.12)
	_expect("swipe up 120/120", c.command(0.0), 2, &"drive", 0.0, 1.0, 0.895)
	_swipe(c, o, o + Vector2(60.0, 0.0), 0.4)
	_expect("swipe 60/400", c.command(0.0), 3, &"drive", 60.0 / 65.2, 0.69, 0.625)
	_swipe(c, o, o + Vector2(-100.0, 30.0), 0.2)
	var cmd: Dictionary = c.command(0.0)
	_near("aim clamp", float(cmd.aim_x), -1.0, 0.001)
	_near("depth down", float(cmd.depth), 0.69 - 0.00711 * 30.0, 0.02)
	var len: float = Vector2(-100.0, 30.0).length()
	_near("power from length and speed", float(cmd.power), clampf(0.43 + 0.0029 * len + 0.124 * len / 200.0, 0.35, 1.0), 0.05)
	_swipe(c, o, o + Vector2(11.0, 0.0), 0.2)
	_near("slow tiny swipe power floor", float(c.command(0.0).power), 0.4687, 0.02)
	_swipe(c, _centre("swing"), _centre("swing") + Vector2(0.0, -60.0), 0.12)
	_expect("swipe from the hit button", c.command(0.0), 6, &"drive", 0.0, 0.69 + 0.00361 * 60.0, 0.669)


func _check_buttons() -> void:
	var c: RefCounted = _fresh()
	_touch(c, 0, _centre("lob"), true)
	_touch(c, 0, _centre("lob"), false)
	_expect("lob", c.command(0.0), 0, &"lob", 0.0, 0.69, 0.62)
	_touch(c, 0, _centre("special"), true)
	_touch(c, 0, _centre("special"), false)
	_expect("slice", c.command(0.0), 1, &"slice", 0.0, 0.69, 0.62)
	_swipe(c, _centre("special"), _centre("special") + Vector2(5.0, 40.0), 0.15)
	var d: Dictionary = c.command(0.0)
	_expect("drop", d, 2, &"drop", 5.0 / 65.2, 0.69 - 0.00711 * 40.0, 0.43 + 0.0029 * 40.3 + 0.124 * 40.3 / 150.0)
	_swipe(c, _centre("special"), _centre("special") + Vector2(20.0, 20.0), 0.15)
	if c.command(0.0).shot != &"slice":
		_bad("slice dragged down under 25 px must stay a slice")
	c.high_ball = true
	_touch(c, 0, _centre("special"), true)
	_touch(c, 0, _centre("special"), false)
	if c.command(0.0).shot != &"bandeja":
		_bad("slice on a high ball must be a bandeja")
	_swipe(c, _centre("special"), _centre("special") + Vector2(50.0, 0.0), 0.15)
	if c.command(0.0).shot != &"vibora":
		_bad("slice dragged sideways on a high ball must be a vibora")
	c.high_ball = false
	_swipe(c, _centre("special"), _centre("special") + Vector2(50.0, 0.0), 0.15)
	if c.command(0.0).shot != &"slice":
		_bad("sideways slice on a low ball must stay a slice")


func _check_stick() -> void:
	var c: RefCounted = _fresh()
	var land := Vector2(120.0, 300.0)
	_touch(c, 0, land, true)
	if not c.stick_active or c.stick_origin != land:
		_bad("stick must appear where the thumb lands")
	_drag(c, 0, land + Vector2(5.0, 0.0))
	_near("stick dead zone", float(c.command(0.0).stick_x), 0.0, 0.001)
	_drag(c, 0, land + Vector2(49.0, 0.0))
	_near("stick full right", float(c.command(0.0).stick_x), 1.0, 0.02)
	_drag(c, 0, land + Vector2(0.0, -200.0))
	var cmd: Dictionary = c.command(0.0)
	_near("stick up is -z", float(cmd.stick_z), -1.0, 0.02)
	_near("knob stops at 49 px", c.stick_offset.length(), 49.0, 0.5)
	_drag(c, 0, land + Vector2(24.5, 0.0))
	var half: float = float(c.command(0.0).stick_x)
	if half <= 0.3 or half >= 0.7:
		_bad("half deflection should read near the middle, got %.2f" % half)
	# Stick and shot at once.
	_touch(c, 1, _centre("swing"), true)
	c.command(0.3)
	_touch(c, 1, _centre("swing"), false)
	cmd = c.command(0.0)
	if int(cmd.seq) != 0 or float(cmd.stick_x) <= 0.3:
		_bad("stick and shot together: seq %d stick_x %.2f" % [int(cmd.seq), float(cmd.stick_x)])
	_touch(c, 0, land, false)
	if c.stick_active or float(c.command(0.0).stick_x) != 0.0:
		_bad("stick must release to zero")


func _check_cancel() -> void:
	var c: RefCounted = _fresh()
	pauses = 0
	c.pause_requested.connect(func() -> void: pauses += 1)
	_key(c, KEY_SPACE, true)
	c.command(0.2)
	_key(c, KEY_ESCAPE, true)
	_key(c, KEY_SPACE, false)
	if int(c.command(0.0).seq) != -1 or pauses != 1:
		_bad("pause must cancel a held key without a release (seq %d, pauses %d)" % [int(c.command(0.0).seq), pauses])
	_touch(c, 0, _centre("swing"), true)
	c.cancel()
	_touch(c, 0, _centre("swing"), false)
	if int(c.command(0.0).seq) != -1 or c.charge() != 0.0:
		_bad("cancel() must drop a held touch shot without a release")
	_touch(c, 0, Vector2(100.0, 300.0), true)
	_drag(c, 0, Vector2(140.0, 300.0))
	c.reset()
	if c.stick_active or float(c.command(0.0).stick_x) != 0.0:
		_bad("reset must release the stick")
	_touch(c, 0, _centre("swing"), true)
	_touch(c, 0, _centre("swing"), false)
	var shot: int = int(c.command(0.0).seq)
	c.reset()
	if shot < 0 or int(c.command(0.0).seq) != -1:
		_bad("the last shot of a match must not serve in the next one (seq %d, then %d)" % [shot, int(c.command(0.0).seq)])
	_pad_btn(c, JOY_BUTTON_A, true)
	_pad_btn(c, JOY_BUTTON_START, true)
	_pad_btn(c, JOY_BUTTON_A, false)
	if int(c.command(0.0).seq) != -1:
		_bad("Start must cancel a held pad shot")


func _check_keys_and_pad() -> void:
	var c: RefCounted = _fresh()
	_key(c, KEY_D, true)
	_key(c, KEY_W, true)
	var cmd: Dictionary = c.command(0.0)
	if float(cmd.stick_x) < 0.6 or float(cmd.stick_z) > -0.6:
		_bad("WASD: D+W should move right and up, got %s,%s" % [cmd.stick_x, cmd.stick_z])
	_key(c, KEY_D, false)
	_key(c, KEY_W, false)
	_key(c, KEY_RIGHT, true)
	_key(c, KEY_UP, true)
	_key(c, KEY_SPACE, true)
	c.command(0.03)
	_key(c, KEY_SPACE, false)
	_expect("arrows right+up", c.command(0.0), 0, &"drive", 1.0, 1.0, 0.62)
	_key(c, KEY_UP, false)
	_key(c, KEY_RIGHT, false)
	_key(c, KEY_LEFT, true)
	_key(c, KEY_DOWN, true)
	_key(c, KEY_SPACE, true)
	_key(c, KEY_SPACE, false)
	_expect("arrows left+down", c.command(0.0), 1, &"drive", -1.0, 0.14, 0.62)
	_key(c, KEY_LEFT, false)
	_key(c, KEY_DOWN, false)
	var table: Array = [[KEY_L, &"lob"], [KEY_K, &"slice"], [KEY_I, &"drop"], [KEY_B, &"bandeja"], [KEY_V, &"vibora"]]
	var seq: int = 2
	for row: Array in table:
		_key(c, row[0], true)
		_key(c, row[0], false)
		_expect("key " + String(row[1]), c.command(0.0), seq, row[1], 0.0, 0.69, 0.62)
		seq += 1
	c.high_ball = true
	_key(c, KEY_K, true)
	_key(c, KEY_K, false)
	if c.command(0.0).shot != &"bandeja":
		_bad("K on a high ball must be a bandeja")
	var got: Array[String] = []
	c.camera_requested.connect(func() -> void: got.append("c"))
	c.replay_requested.connect(func() -> void: got.append("r"))
	_key(c, KEY_C, true)
	_key(c, KEY_R, true)
	if got != ["c", "r"]:
		_bad("C and R must request camera and replay, got %s" % [got])
	# Gamepad.
	var seq2: int = int(c.command(0.0).seq)
	_pad_axis(c, JOY_AXIS_LEFT_X, 0.8)
	_pad_axis(c, JOY_AXIS_LEFT_Y, 0.05)
	cmd = c.command(0.0)
	_near("pad move x", float(cmd.stick_x), 0.8, 0.001)
	_near("pad move dead zone", float(cmd.stick_z), 0.0, 0.001)
	_pad_axis(c, JOY_AXIS_RIGHT_X, -0.9)
	_pad_axis(c, JOY_AXIS_RIGHT_Y, -1.0)
	c.high_ball = false
	_pad_btn(c, JOY_BUTTON_A, true)
	c.command(0.1)
	_pad_btn(c, JOY_BUTTON_A, false)
	_expect("pad A hit", c.command(0.0), seq2 + 1, &"drive", -0.9, 1.0, 0.62 + 0.82 * 0.045)
	var pad: Array = [[JOY_BUTTON_Y, &"lob"], [JOY_BUTTON_B, &"slice"], [JOY_BUTTON_X, &"drop"],
		[JOY_BUTTON_LEFT_SHOULDER, &"bandeja"], [JOY_BUTTON_RIGHT_SHOULDER, &"vibora"]]
	var n: int = seq2 + 2
	for row: Array in pad:
		_pad_btn(c, row[0], true)
		_pad_btn(c, row[0], false)
		if c.command(0.0).shot != row[1] or int(c.command(0.0).seq) != n:
			_bad("pad button for %s gave %s seq %d" % [row[1], c.command(0.0).shot, int(c.command(0.0).seq)])
		n += 1


## A finger the phone takes away (a call, a system swipe) ends the hold without a shot.
func _check_lost_finger() -> void:
	var c: RefCounted = _fresh()
	var at := Vector2(520.0, 150.0)
	_touch(c, 5, at, true)
	c.command(0.4)
	var before := int(c.command(0.0).seq)
	var lost := InputEventScreenTouch.new()
	lost.index = 5
	lost.position = at
	lost.canceled = true
	c.feed(lost, layout)
	if int(c.command(0.0).seq) != before or c._hold_button != &"":
		_bad("a finger the phone took away played a shot or kept the hold")
	_touch(c, 5, at, true)
	c.command(0.4)
	_touch(c, 5, at, false)
	if int(c.command(0.0).seq) == before:
		_bad("a finger lifted after a lost one played no shot, so the check proves nothing")


func _check_mouse() -> void:
	var c: RefCounted = _fresh()
	var o := Vector2(520.0, 150.0)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = o
	e.pressed = true
	c.feed(e, layout)
	var m := InputEventMouseMotion.new()
	for step: int in range(1, 13):
		c.command(0.01)
		m.position = o + Vector2(60.0, 0.0) * step / 12.0
		c.feed(m, layout)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.position = o + Vector2(60.0, 0.0)
	u.pressed = false
	c.feed(u, layout)
	_expect("mouse swipe", c.command(0.0), 0, &"drive", 60.0 / 65.2, 0.69, 0.669)
	var emu := InputEventMouseButton.new()
	emu.button_index = MOUSE_BUTTON_LEFT
	emu.device = InputEvent.DEVICE_ID_EMULATION
	emu.pressed = true
	if c.feed(emu, layout):
		_bad("touch-emulated mouse events must be ignored")
