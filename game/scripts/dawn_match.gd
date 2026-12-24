extends Node
## Do świtu ("Till Dawn"), the game inside Smoła (docs/design/smola-dawn.md): the view, the touch and the
## track. The rules are dawn_sim.gd, ticked at a fixed 60 Hz (at most MAX_TICKS a frame); the pictures are
## dawn_art.gd's. club.gd owns it: it starts by itself when the player walks in, from black.
##
## The picture: a 216-row canvas in a SubViewport on a CanvasLayer of the root viewport, nearest-filtered
## over the whole screen, drawn through pixel_kit.gd; W = max(MIN_W, 216 x the screen's aspect), 467 on a
## phone. The iron sun hangs in the middle with the DJ under it, two rows of people dance on the track's
## beat (eight frames over two beats, so a foot lands on every kick), and on the front line the hunter
## stands still until somebody comes. His blade is the player: a tap on the left or the right half of the
## screen strikes there; when the kick drops out every tap turns the crank and the sun's shutter opens on
## Warsaw's real sky; the drop burns the room.
##
## Sound: one AudioStreamPlayer (the SFX bus, the club's loop paused by club.gd) with the whole track; the
## sim's clock leans to what is heard (`_lean`, never a jump), so the fights, the cranks and the drops sit
## on the music for its whole 107 s. No player headless: there the frame clock runs it.
##
## Touch: the two halves of the screen and the ✕ (`zones`, in points of the safe area); every finger
## counts, so two thumbs can drum. The ✕ leaves at once: no receipt, no pay. Keys: A/Left, D/Right, Space
## for the crank, Esc the ✕; a pad: the D-pad, the shoulders and its B.
##
## Reduced flashing (Access.calm): no white frame on the drop, no beat lights, no shaking.
##
## Cost: nothing while no night is on (no process, the layer hidden, the sim null). During one the city's
## 3D is off (GameCtx.city_drawn); a frame is one canvas of at most RECT_BUDGET draws from two textures and
## one Vorbis decode.

const Gamepad := preload("res://scripts/gamepad.gd")
const Sim := preload("res://scripts/dawn_sim.gd")
const Kit := preload("res://scripts/pixel_kit.gd")
const Room := preload("res://scripts/tapczan_room.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Art := preload("res://scripts/dawn_art.gd")

const TRACK := "res://audio/club/dawn_hard_techno.ogg"
const H := 216
const MIN_W := 288
const RECT_BUDGET := 1500
const MAX_TICKS := 6
const MUSIC_DB := -5.0
const TOUCH_PT := 44.0
## The front line's feet, and the crowd's two rows: [feet, spacing, how much of their light is left].
const LINE_Y := 200.0
const MID := [168.0, 34.0, 0.58]
const BACK := [148.0, 21.0, 0.4]
## The receipt comes this long after a night that ended in the sun, or in bites.
const DAWN_S := 4.2
const FALL_S := 1.4
const AUTO_DONE := 2.0
## A hero move: the wind-up, the hit and the follow-through's end (s).
const MOVE_T := [0.035, 0.12, 0.23]
const MOVES := ["cut", "rise", "kick", "cut", "spin"]
const SUNNY := Color("#ffe2a8")
const FLAME := [Color("#fff6d8"), Color("#ffc85a"), Color("#ff7a28")]
const BORSCHT := Color("#c21f4e")

## A night ended with a result (as the receipt shows; never for the ✕): dawn_sim.gd `result()`.
signal finished(result: Dictionary)
## The view handed back (to the floor, the ✕, the auto run's end).
signal closed

## Set by club.gd: screen px a point, a bot's skill for test runs ("" the player), the log.
var pt := 1.0
var auto_skill := ""
var log_on := false
## (group, tag) -> String: a line in the one language on screen (club.gd, dialogue.json).
var words := Callable()
## (name) -> void: a one-shot (sfx.gd play); (name) -> void: a UI cue (hud.gd cue).
var sound := Callable()
var cue := Callable()
## This visit already paid a night (the receipt says so), and the best score so far; club.gd sets them.
var visit_paid := false
var best := 0
## The name on Pan Kołek's bubble (club.gd hands its own people's name in).
var kolek_name := ""
var inside := false
var sim: Sim
## The save's first night: the two halves are marked until both were used well.
var first := false
var W := MIN_W

var _layer: CanvasLayer
var _vp: SubViewport
var _canvas: Node2D
var _tex: TextureRect
var _pad: Control
var _pen: Kit
var _player: AudioStreamPlayer
var _acc := 0.0
var _t := 0.0
var _paused := false
var _done_t := -1.0
var _shown := false
var _shown_paid := false
var _shown_best := 0
var _result := {}
var _seed := 0
var _again_rect := Rect2()
var _floor_rect := Rect2()
var _frame_noted := false
# the crowd, fixed per night: [x, look, move, frame offset] a row
var _mid: Array = []
var _back: Array = []
# the hunter: which move, since when, which way, the last ones used
var _move := ""
var _move_t := 0.0
var _face := 1
var _move_n := 0
var _pull_n := 0
var _step_x := 0.0
# what flies: ashes {key, x, y, vx, t, flip}, words {text, x, y, t, c}, sparks {x, y, vx, vy, t, c}
var _ashes: Array[Dictionary] = []
var _pops: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _open := 0.0
var _flash := 0.0
var _warm := 0.0
var _rain := 0.0
var _shake := 0.0
var _hurt := 0.0
var _call := ""
var _call_t := 0.0
var _call_c := Kit.GOLD
var _bub := PackedStringArray()
var _bub_t := 0.0
var _taught := {-1: 0, 1: 0}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_process(false)


# --- in and out ---------------------------------------------------------------------------------

## A night from `seed_value`; `first_night` marks the two halves.
func start(seed_value: int, first_night := false) -> void:
	if _layer == null:
		_build()
	_seed = seed_value
	first = first_night
	sim = Sim.new(seed_value)
	if auto_skill != "":
		sim.bot_setup(auto_skill, seed_value * 7919 + 13)
	_rng.seed = seed_value
	_acc = 0.0
	_t = 0.0
	_paused = false
	_done_t = -1.0
	_shown = false
	_result = {}
	_move = ""
	_face = 1
	_step_x = 0.0
	_ashes.clear()
	_pops.clear()
	_sparks.clear()
	_open = 0.0
	_flash = 0.0
	_warm = 0.0
	_rain = 0.0
	_shake = 0.0
	_hurt = 0.0
	_call = ""
	_bub_t = 0.0
	_taught = {-1: 0, 1: 0}
	inside = true
	Art.open()
	_layer.visible = true
	_resize()
	_say(_w("title"), Kit.GOLD, 3.2)
	_kolek("start")
	if _player != null:
		if _player.stream == null and ResourceLoader.exists(TRACK):
			_player.stream = load(TRACK)
		_player.stream_paused = false
		_player.volume_db = MUSIC_DB
		_player.play()
	set_process(true)
	_log("start, seed %d%s" % [seed_value, (", bot " + auto_skill) if auto_skill != "" else ""])
	if log_on and is_inside_tree() and not _frame_noted:
		_frame_noted = true
		get_tree().create_timer(20.0).timeout.connect(func() -> void:
			if inside:
				_log("frame: " + Room.frame_note()))


## The ✕: back at once. A night that had already ended still counts.
func leave() -> void:
	if not inside:
		return
	if sim.over and not _shown:
		_show_result()
	_log("left (the ✕)")
	_close()


func _close() -> void:
	inside = false
	_layer.visible = false
	set_process(false)
	if _player != null:
		_player.stop()
		_player.stream = null
	sim = null
	Art.close()
	_log("closed")
	closed.emit()


func _w(tag: String) -> String:
	if words.is_valid():
		var s := str(words.call("club_dawn_ui", tag))
		if s != "":
			return s
	return tag


func _snd(n: String) -> void:
	if sound.is_valid():
		sound.call(n)


func _cue(n: String) -> void:
	if cue.is_valid():
		cue.call(n)


func _log(text: String) -> void:
	if log_on:
		print("dawn: " + text)


func _say(text: String, c := Kit.GOLD, life := 1.0) -> void:
	_call = text
	_call_c = c
	_call_t = life


## Pan Kołek's one line for a moment of the night (club_dawn_kolek).
func _kolek(tag: String) -> void:
	var s := str(words.call("club_dawn_kolek", tag)) if words.is_valid() else ""
	if s == "":
		return
	_bub = Kit.wrap(s.replace("…", "..."), 112)
	_bub_t = 4.2


# --- building -----------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_vp = SubViewport.new()
	_vp.size = Vector2i(MIN_W, H)
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vp.snap_2d_transforms_to_pixel = true
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(_vp)
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_scene)
	_vp.add_child(_canvas)
	_pen = Kit.new(_canvas, 1.0)
	_pen.stamp_text = true
	_tex = TextureRect.new()
	_tex.texture = _vp.get_texture()
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_tex)
	_pad = Control.new()
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	_layer.add_child(_pad)
	_layer.visible = false
	if DisplayServer.get_name() != "headless":
		_player = AudioStreamPlayer.new()
		_player.bus = &"SFX"
		add_child(_player)
	get_viewport().size_changed.connect(_resize)


func _resize() -> void:
	if _vp == null:
		return
	var s := _screen()
	W = maxi(MIN_W, int(round(H * s.x / maxf(s.y, 1.0))))
	_vp.size = Vector2i(W, H)
	_crowd_setup()


## Who dances where: the two rows over the canvas's width, nobody in front of the DJ in the back row.
func _crowd_setup() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 4242
	_mid.clear()
	_back.clear()
	for row: Array in [[_mid, MID, 5.0], [_back, BACK, 3.0]]:
		var gap: float = row[1][1]
		var n := int(W / gap) + 2
		var look := 0
		for i in n:
			var x := W * 0.5 + (i - (n - 1) * 0.5) * gap + r.randf_range(-row[2], row[2])
			look = (look + r.randi_range(1, Art.LOOKS - 1)) % Art.LOOKS  # never the same dancer twice in a row
			(row[0] as Array).append([roundf(x), look, r.randi_range(0, 1) * 4, r.randi_range(-2, 2)])


func _screen() -> Vector2:
	return get_viewport().get_visible_rect().size


## Screen px per canvas px (KEEP_ASPECT_COVERED: the height fills unless W hit its minimum).
func _scale() -> float:
	var s := _screen()
	return maxf(s.y / float(H), s.x / float(W))


func _to_canvas(p: Vector2) -> Vector2:
	var s := _screen()
	var k := _scale()
	return Vector2((p.x - (s.x - W * k) * 0.5) / k, (p.y - (s.y - H * k) * 0.5) / k)


## The touch zones in screen px for a screen of `size_px` at `pt_px` px a point: "quit" (over the
## others), "left" and "right", the two halves of the whole screen.
static func zones(size_px: Vector2, pt_px: float) -> Dictionary:
	var safe: Rect2 = ScreenPoints.measure(size_px)["safe"]
	var qc := Vector2(minf(size_px.x - 34.0 * pt_px, safe.end.x - 26.0 * pt_px), safe.position.y + 34.0 * pt_px)
	var half := (TOUCH_PT * 0.5 + 4.0) * pt_px
	return {"quit": Rect2(qc - Vector2(half, half), Vector2(half, half) * 2.0),
			"left": Rect2(0, 0, size_px.x * 0.5, size_px.y), "right": Rect2(size_px.x * 0.5, 0, size_px.x * 0.5, size_px.y)}


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside or sim == null:
		return
	if not _paused:
		_t += dt
		if not sim.over:
			_acc += dt * _lean()
			var n := 0
			while _acc >= Sim.DT and n < MAX_TICKS and not sim.over:
				_acc -= Sim.DT
				n += 1
				if auto_skill != "":
					sim.bot_input()
				sim.tick()
				_drain()
			if _acc > Sim.DT * MAX_TICKS:
				_acc = 0.0  # a long hitch: the track is moved back to the sim (`_lean`)
		else:
			_after(dt)
			if not inside:
				return
		_fx(dt)
	_canvas.queue_redraw()
	_pad.queue_redraw()


## How fast the sim's clock runs now, so that it stays on what is heard: 1, up to 4 % faster or slower;
## more than a quarter of a second apart (a hitch, a call) the track is moved to the sim.
func _lean() -> float:
	if _player == null or not _player.playing:
		return 1.0
	var heard := _player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	var off := heard - (_seconds() + _acc)
	if absf(off) > 0.25 and _t > 0.5:
		_player.seek(_seconds() + _acc + AudioServer.get_output_latency())
		return 1.0
	return 1.0 + clampf(off * 0.8, -0.04, 0.04)


## The sim's clock in seconds of the track.
func _seconds() -> float:
	return sim.beat * 60.0 / Sim.BPM


## After the last blow: the dawn (or the fall), then the receipt.
func _after(dt: float) -> void:
	_done_t = maxf(_done_t, 0.0) + dt
	var wait := FALL_S if sim.bitten_out else DAWN_S
	if _player != null:
		_player.volume_db = move_toward(_player.volume_db, MUSIC_DB - 14.0, dt * (12.0 if sim.bitten_out else 3.0))
	if _done_t >= wait and not _shown:
		_show_result()
	if auto_skill != "" and _done_t >= wait + AUTO_DONE:
		_close()


func _fx(dt: float) -> void:
	_call_t = maxf(0.0, _call_t - dt)
	_bub_t = maxf(0.0, _bub_t - dt)
	_flash = maxf(0.0, _flash - dt * 4.0)
	_shake = maxf(0.0, _shake - dt)
	_hurt = maxf(0.0, _hurt - dt * 2.0)
	_rain = maxf(0.0, _rain - dt)
	_move_t += dt
	_step_x = lerpf(_step_x, 0.0, 1.0 - exp(-9.0 * dt))
	var want := 0.0
	if sim.phase == Sim.CRANK:
		want = sim.cranked() * 0.8
	elif sim.phase == Sim.SUN or (sim.over and not sim.bitten_out):
		want = sim.power
	_open = move_toward(_open, want, dt * (5.0 if want > _open else 1.2))
	_warm = move_toward(_warm, 1.0 if sim.phase == Sim.SUN or (sim.over and not sim.bitten_out) else 0.0, dt * (6.0 if sim.phase != Sim.FIGHT else 0.7))
	_age(_ashes, dt, 0.5)
	_age(_pops, dt, 0.7)
	_age(_sparks, dt, 0.45)


## Moves what flies on and drops what is older than `life`.
func _age(list: Array[Dictionary], dt: float, life: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		var e := list[i]
		e["t"] = float(e["t"]) + dt
		if float(e["t"]) >= life:
			list.remove_at(i)
			continue
		e["x"] = float(e["x"]) + float(e.get("vx", 0.0)) * dt
		e["y"] = float(e["y"]) + float(e.get("vy", 0.0)) * dt
		if e.has("vy") and e.has("c") and not e.has("text"):
			e["vy"] = float(e["vy"]) + 340.0 * dt


# --- the sim's events ---------------------------------------------------------------------------

func _drain() -> void:
	for e: Dictionary in sim.events:
		_on_event(str(e["name"]), e)
	sim.events.clear()


func _on_event(n: String, e: Dictionary) -> void:
	match n:
		"hit":
			_strike(int(e["side"]), float(e["d"]))
			_snd("blade_clang" if int(e["kind"]) == Sim.BIG else "blade_slash")
		"slay":
			_on_slay(e)
		"whiff":
			_do("whiff", int(e["side"]))
			_snd("blade_whiff")
		"bite":
			_do("hurt", _face)
			_hurt = 1.0
			_shake = 0.25
			_say(_w("bite_free") if bool(e["free"]) else _w("bite"), Kit.ALERT, 0.9)
			_snd("vamp_bite")
			Access.buzz(60, 0.9)
		"clove":
			_pop("+1", 30.0, 26.0, Kit.GO)
		"crank":
			_say(_w("crank"), Kit.LINE, 60.0)
			if sim.round_i == 0:
				_kolek("crank")
		"pull":
			_do("pull", 1)
			_pull_n += 1
			_snd("sun_crank")
			_burst(W * 0.5 + _rng.randf_range(-30, 30), Art.sun.y + Art.sun.z, 2, 0.5)
			Access.buzz(12, 0.4)
		"drop":
			_on_drop(e)
		"round":
			_say(_w("round%d" % (int(e["n"]) + 1)), Kit.GOLD, 1.4)
		"over":
			_done_t = 0.0
			if bool(e["bitten"]):
				_say(_w("fallen"), Kit.ALERT, FALL_S)
				_cue("fail")
			_log("over: tier %d, %s" % [int(e["tier"]), str(sim.result())])


func _on_slay(e: Dictionary) -> void:
	var side := int(e["side"])
	var x := W * 0.5 + side * float(e["d"])
	var sunk := bool(e["sun"])
	if not sunk:
		_strike(side, float(e["d"]))
		_snd("blade_slash")
		_shake = 0.07
		Access.buzz(20, 0.6)
		if int(e["combo"]) % sim.mult_every == 0 and sim.mult() > 1:
			_say("×%d" % sim.mult(), Kit.GOLD, 0.7)
	var kind := int(e["kind"])
	if kind == Sim.BAT:
		_burst(x, LINE_Y - 42.0, 10, 1.0)
	else:
		_ashes.append({"key": "v%d_ash" % (3 if kind == Sim.BIG else int(e["look"])), "x": x, "y": LINE_Y, "vx": 0.0 if sunk else side * 55.0,
				"t": -float(e["d"]) / 520.0 if sunk else 0.0, "flip": side > 0})
		_burst(x, LINE_Y - 34.0, 3 if sunk else 7, 1.0)
	if not sunk or _pops.size() < 5:
		_pop("+%d" % int(e["points"]), x, LINE_Y - 62.0 - (_pops.size() % 4) * 11.0, Kit.GOLD if sunk else Kit.LINE)
	if not sunk:
		_taught[side] = int(_taught[side]) + 1


func _on_drop(e: Dictionary) -> void:
	var p := float(e["power"])
	_move = ""
	_flash = 0.0 if Access.calm else 1.0
	_shake = 0.4
	_snd("sun_blast")
	Access.buzz(120, 1.0)
	var last := int(e["round"]) == Sim.ROUNDS.size() - 1
	if last:
		_say(_w("dawn"), Kit.GOLD, DAWN_S)
		_kolek("dawn")
	else:
		_say(_w("sun") if p >= 1.0 else _w("half_sun"), Kit.GOLD, 1.8)
	if p >= 0.5:
		_snd("crowd_cheer")
	if int(e["round"]) == 1:
		# The film's sprinklers, the Warsaw way: beetroot soup.
		_rain = Sim.SUN_BEATS * 60.0 / Sim.BPM
		_kolek("soup")


## The hunter's next move towards `side`, the step he takes with it and the blow's sparks.
func _strike(side: int, d: float) -> void:
	_do(MOVES[_move_n % MOVES.size()], side)
	_move_n += 1
	_step_x = side * clampf(d - 34.0, 0.0, 26.0)
	_burst(W * 0.5 + side * d, LINE_Y - 38.0, 4, 0.8)


func _do(move: String, side: int) -> void:
	_move = move
	_move_t = 0.0
	_face = side


func _pop(text: String, x: float, y: float, c: Color) -> void:
	_pops.append({"text": text, "x": x, "y": y, "vy": -26.0, "t": 0.0, "c": c})


func _burst(x: float, y: float, n: int, power: float) -> void:
	for i in n:
		var a := _rng.randf_range(-PI, 0.0)
		var v := _rng.randf_range(50.0, 150.0) * power
		_sparks.append({"x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v, "t": _rng.randf_range(0.0, 0.2), "c": FLAME[i % 3]})


## The receipt is up: the result goes to club.gd (which pays once a visit).
func _show_result() -> void:
	_shown = true
	_result = sim.result()
	_shown_paid = visit_paid
	_shown_best = best
	_bub_t = 0.0
	_call_t = 0.0
	if int(_result["tier"]) >= 2:
		_cue("win")
	finished.emit(_result)


## JESZCZE RAZ: a new night at once (the club pays it nothing this visit).
func _again() -> void:
	start(_seed * 31 + 7, false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		_paused = what == NOTIFICATION_APPLICATION_PAUSED
		_acc = 0.0
		if _player != null:
			_player.stream_paused = _paused


# --- touch --------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not inside or sim == null:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_press(e.position)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			match k.keycode:
				KEY_ESCAPE:
					leave()
				KEY_A, KEY_LEFT:
					_tap(-1)
				KEY_D, KEY_RIGHT, KEY_SPACE:
					_tap(1)
				KEY_ENTER:
					if _shown:
						_close()
	elif event is InputEventJoypadButton:
		if Gamepad.closes(event):
			leave()
		elif _shown and Gamepad.command(event) == "primary":
			_close()
		elif _shown and Gamepad.command(event) == "secondary":
			_again()
		elif (event as InputEventJoypadButton).pressed:
			var b := (event as InputEventJoypadButton).button_index
			if b in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_X]:
				_tap(-1)
			elif b in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_A]:
				_tap(1)
	elif not (event is InputEventScreenDrag or event is InputEventMouse or event is InputEventJoypadMotion):
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


## A finger down at screen `p`.
func _press(p: Vector2) -> void:
	var z := zones(_screen(), pt)
	if (z["quit"] as Rect2).has_point(p):
		leave()
	elif _shown:
		var c := _to_canvas(p)
		if _again_rect.has_point(c):
			_again()
		elif _floor_rect.has_point(c):
			_close()
	else:
		_tap(-1 if (z["left"] as Rect2).has_point(p) else 1)


func _tap(side: int) -> void:
	if _shown or _paused or sim == null or sim.over or auto_skill != "":
		return
	sim.tap(side)
	_drain()


func _draw_pad() -> void:
	var qc: Vector2 = (zones(_screen(), pt)["quit"] as Rect2).get_center()
	_pad.draw_circle(qc, 20.0 * pt, Color(0, 0, 0, 0.45))
	var r := 7.0 * pt
	_pad.draw_line(qc - Vector2(r, r), qc + Vector2(r, r), Color(1, 1, 1, 0.95), 2.5 * pt)
	_pad.draw_line(qc + Vector2(-r, r), qc + Vector2(r, -r), Color(1, 1, 1, 0.95), 2.5 * pt)


## The safe area's left and right insets in canvas px.
func _safe_canvas() -> Vector2:
	var safe: Rect2 = ScreenPoints.measure(_screen())["safe"]
	return Vector2(maxf(0.0, _to_canvas(safe.position).x), maxf(0.0, W - _to_canvas(safe.end).x))


# --- drawing --------------------------------------------------------------------------------------

func _draw_scene() -> void:
	if sim == null:
		return
	var p := _pen
	var shake := Access.shake() * minf(1.0, _shake * 8.0)
	p.o = Vector2(roundf(sin(_t * 91.0) * 2.0 * shake), roundf(cos(_t * 77.0) * 2.0 * shake))
	_draw_room(p)
	_draw_crowd(p)
	_draw_line(p)
	_draw_lights(p)
	p.o = Vector2.ZERO
	if _shown:
		p.rect(0, 0, W, H, Color(Kit.VOID, 0.55))
		_draw_result(p)
		return
	_draw_hud(p)
	# In from black, straight out of the scene at the door.
	if _t < 1.2:
		p.rect(0, 0, W, H, Color(0, 0, 0, 1.0 - floorf(_t * 5.0) / 6.0))


## The dance's frame now: eight frames over two beats; at half time while the kick is out.
func _frame(offset := 0) -> int:
	var b := sim.beat if not sim.over else sim.beat + maxf(0.0, _done_t) * Sim.BPM / 60.0
	if sim.phase == Sim.CRANK:
		b *= 0.5
	return (int(b * 4.0) + offset) % Art.FRAMES


func _draw_room(p: Kit) -> void:
	var cx := W * 0.5
	p.rect(-4, -4, W + 8, H + 8, Color("#06060f"))
	Art.wall(p, W)
	var s := Art.sun
	var stage := clampi(int(_open * 8.0 + 0.01), 0, 8)
	if stage > 0:
		Art.piece(p, "sky%d" % clampi(sim.round_i, 0, 2), cx - s.z, s.y - s.z)
	if stage < 8:
		Art.piece(p, "disc%d" % stage, cx - s.z, s.y - s.z)
	Art.figure(p, "dj%d" % _frame(), cx, s.y + 45.0)
	Art.piece(p, "booth", cx - Art.size_of("room/booth").x * 0.5, s.y + 38.0)


func _draw_crowd(p: Kit) -> void:
	var cx := W * 0.5
	for row: Array in [["b", _back, BACK], ["d", _mid, MID]]:
		var k: float = row[2][2]
		# The people light up when the sun comes in; on every kick a little too.
		var kick := 0.0 if Access.calm or sim.phase == Sim.CRANK else 0.12 * (1.0 - fposmod(sim.beat, 1.0))
		var mod := Color(k + kick, k + kick * 0.6, k * 1.2 + kick).lerp(Color(1.0, 0.86, 0.7), _warm * 0.8)
		for d: Array in row[1]:
			var f := _frame(int(d[2]))
			if sim.phase == Sim.SUN or (sim.over and not sim.bitten_out):
				f = Art.JUMP + f % Art.JUMP_FRAMES
			Art.figure(p, "%s%d_%d" % [row[0], int(d[1]), f], float(d[0]), float(row[2][0]) + float(d[3]), float(d[0]) > cx, mod)


## The front line: who comes, the hunter, the ashes.
func _draw_line(p: Kit) -> void:
	var cx := W * 0.5
	p.rect(cx - 13, LINE_Y - 1, 26, 3, Color(0, 0, 0, 0.45))
	for i in range(sim.vamps.size() - 1, -1, -1):
		_draw_vamp(p, sim.vamps[i])
	for a: Dictionary in _ashes:
		var t := float(a["t"])
		var f := clampi(int(t * 12.0), 0, 5)
		Art.figure(p, str(a["key"]) + str(f), float(a["x"]), float(a["y"]), bool(a["flip"]))
	var x := cx + _step_x
	Art.figure(p, _hero_key(), x, LINE_Y, _face < 0)
	if _move in ["cut", "rise", "spin"] and _move_t >= MOVE_T[0] and _move_t < 0.17:
		var i := clampi(int((_move_t - MOVE_T[0]) / 0.045), 0, 2)
		Art.piece(p, "slash%d" % i, x + (-2.0 if _face > 0 else -54.0), LINE_Y - 66.0, Color.WHITE, _face < 0)
	for s: Dictionary in _sparks:
		p.rect(float(s["x"]), float(s["y"]), 2, 2, s["c"])


func _hero_key() -> String:
	if sim.over and sim.bitten_out:
		return "h_hurt0"
	if sim.over or sim.phase == Sim.SUN:
		return "h_dance%d" % _frame()
	if sim.phase == Sim.CRANK:
		return "h_pull%d" % (_pull_n % 4)
	if _move == "hurt" and _move_t < 0.4:
		return "h_hurt%d" % (0 if _move_t < 0.2 else 1)
	if _move == "whiff" and _move_t < sim.whiff_s:
		return "h_whiff"
	if _move in MOVES and _move_t < MOVE_T[2]:
		return "h_%s%d" % [_move, 0 if _move_t < MOVE_T[0] else (1 if _move_t < MOVE_T[1] else 2)]
	return "h_idle%d" % (int(sim.beat * 4.0) % 4)


func _draw_vamp(p: Kit, v: Sim.Vamp) -> void:
	var x := W * 0.5 + v.side * v.d
	var foot := LINE_Y
	var flip := v.side > 0
	if v.kind == Sim.BAT:
		Art.figure(p, "bat%d" % (int(_t * 14.0 + v.id) % 4), x, foot + roundf(sin(_t * 9.0 + v.id) * 5.0), flip)
		return
	p.rect(x - 11, LINE_Y - 1, 22, 3, Color(0, 0, 0, 0.45))
	var key := "run%d" % (int(_t * 12.0 + v.id * 2) % 4)
	if v.state == Sim.LEAP:
		var t := clampf(v.t / sim.leap_s, 0.0, 1.0)
		x = W * 0.5 + lerpf(-v.side * v.d, v.side * v.d, t)
		foot -= roundf(sin(t * PI) * 58.0)
		key = "leap"
	elif v.stun > 0.0:
		key = "hit"
	elif v.state == Sim.WIND:
		key = "bite"
	elif v.state == Sim.WAIT and absf(v.d - v.stop) < 1.0:
		key = "stand"
		foot += float(int(sim.beat * 2.0 + v.id) % 2)
	Art.figure(p, "v%d_%s" % [3 if v.kind == Sim.BIG else v.look, key], x, foot, flip)
	if v.kind == Sim.BIG and v.hp > 1:
		for i in v.hp:
			p.rect(x - v.hp * 2.5 + i * 5.0, LINE_Y - 78.0, 4, 3, Kit.ALERT)
	elif sim.phase == Sim.FIGHT and v.state != Sim.LEAP and v.d <= sim.reach:
		p.rect(x - 6, LINE_Y + 3, 12, 2, Kit.GOLD)  # in reach: strike now


## The sun's light over it all, the soup, the beat's two lamps, the drop's white frame, a bite's red.
func _draw_lights(p: Kit) -> void:
	var cx := W * 0.5
	if _warm > 0.0:
		var a := 0.13 * _warm * (0.4 + 0.6 * sim.power)
		var from := p.o + Vector2(cx, Art.sun.y)
		for i in 9:
			var ang := PI * (float(i) + 0.5) / 9.0 + sin(_t * 0.7) * 0.06
			var d := Vector2(cos(ang), sin(ang)) * 420.0
			var n := Vector2(-d.y, d.x) * 0.075
			p.rects += 1
			if p.ci != null:
				p.ci.draw_colored_polygon(PackedVector2Array([from, from + d + n, from + d - n]), Color(SUNNY, a))
		p.rect(-4, -4, W + 8, H + 8, Color(1.0, 0.62, 0.24, 0.07 * _warm))
	elif sim.phase == Sim.FIGHT and not Access.calm:
		var k := int(sim.beat)
		var on := 1.0 - fposmod(sim.beat, 1.0)
		var side := -1.0 if k % 2 == 0 else 1.0
		var c := Color("#4a6cff") if k % 4 < 2 else Color("#ff3a6a")
		var top := p.o + Vector2(cx + side * W * 0.36, -4.0)
		p.rects += 1
		if p.ci != null and on > 0.35:
			p.ci.draw_colored_polygon(PackedVector2Array([top, top + Vector2(-side * 150.0 - 34.0, H + 8.0), top + Vector2(-side * 150.0 + 34.0, H + 8.0)]), Color(c, 0.13))
	if _rain > 0.0:
		for i in 70:
			var x := fposmod(i * 73.0 + 11.0, float(W))
			var y := fposmod(i * 41.0 + _t * (230.0 + (i % 5) * 20.0), H + 20.0) - 10.0
			p.rect(x, y, 1, 6, Color(BORSCHT, 0.85))
	if _flash > 0.0:
		p.rect(-4, -4, W + 8, H + 8, Color(1, 0.97, 0.88, 0.85 * _flash))
	if _hurt > 0.0:
		var e := Color(0.85, 0.05, 0.16, 0.5 * _hurt)
		p.rect(-4, -4, W + 8, 14, e)
		p.rect(-4, H - 10, W + 8, 14, e)
		p.rect(-4, 10, 12, H - 20, e)
		p.rect(W - 8, 10, 12, H - 20, e)


func _draw_hud(p: Kit) -> void:
	var ins := _safe_canvas()
	var x0 := maxf(8.0, ins.x + 2.0)
	for i in sim.cloves:
		Art.piece(p, "clove" if i < sim.garlic else "clove_off", x0 + i * 13.0, 8)
	p.text(str(sim.score), x0, 23, Kit.LINE, 2, false, true)
	if sim.mult() > 1:
		p.text("×%d" % sim.mult(), x0, 45, Kit.GOLD, 2, false, true)
	for e: Dictionary in _pops:
		p.text(str(e["text"]), float(e["x"]), float(e["y"]), e["c"], 1, true, true)
	if sim.phase == Sim.CRANK:
		_draw_crank(p)
	elif _call_t > 0.0 and _call_t < 59.0:
		_shout(p, _call, _call_c, 3)
	if first and sim.round_i == 0 and sim.phase == Sim.FIGHT:
		_draw_teach(p)
	if _bub_t > 0.0:
		var bw := 122.0
		var bx := W - maxf(ins.y, 4.0) - bw - 34.0
		p.bubble(bx, 14, bw, kolek_name, _bub, bx + 20.0)


## A word over the sun, on a dark plate up in the ceiling: the sun, the DJ and the fight stay clear.
func _shout(p: Kit, word: String, c: Color, big: int) -> void:
	var k := big if Kit.text_w(word, 3) < 150 else 2
	var tw := float(Kit.text_w(word, k))
	var cx := W * 0.5
	p.rect(cx - tw * 0.5 - 6, 2, tw + 12, 9 * k + 2, Color(Kit.INK, 0.8))
	p.text(word, cx, 2, c, k, true, true)


## The crank: the word drums with the taps, the bar under it fills as the sun opens.
func _draw_crank(p: Kit) -> void:
	var cx := W * 0.5
	_shout(p, _w("crank"), Kit.LINE, 3 if int(_t * 8.0) % 2 == 0 or Access.calm else 2)
	var w := 120.0
	p.card(cx - w * 0.5 - 2, 33, w + 4, 10, Kit.INK, Kit.LINE)
	p.rect(cx - w * 0.5, 35, w * sim.cranked(), 6, Kit.GOLD if sim.cranked() < 1.0 else Kit.GO)
	p.text(_w("crank_how"), cx, LINE_Y + 5.0, Kit.GOLD, 1, true, true)


## The save's first fight: each half shows where to tap when somebody is in reach on it, until it has
## been done three times.
func _draw_teach(p: Kit) -> void:
	for side: int in [-1, 1]:
		if int(_taught[side]) >= 3:
			continue
		var near := false
		for v in sim.vamps:
			near = near or (v.side == side and v.d <= sim.reach + 14.0)
		var x := W * (0.17 if side < 0 else 0.83)
		var c := Kit.GOLD if near else Color(Kit.LINE, 0.45)
		var r := 15.0 + (2.0 if near and int(_t * 8.0) % 2 == 0 else 0.0)
		p.disc(x, 100, r, r, Color(c, 0.35 if near else 0.12))
		for i in 8:  # an arrow head towards that side
			p.rect(x + side * (4.0 - i) - 0.5, 100 - i, 2, i * 2 + 1, c)
		p.text(_w("tap"), x, 121, c, 1, true, true)


# --- the receipt ----------------------------------------------------------------------------------

func _draw_result(p: Kit) -> void:
	var cw := 212.0
	var x := roundf((W - cw) * 0.5)
	var y := 22.0
	var r := _result
	p.card(x, y, cw, 136, Color(Kit.INK, 0.95), Kit.SLATE_L)
	p.text(_w("fallen") if bool(r["bitten"]) else _w("dawn"), x + cw * 0.5, y + 4, Kit.ALERT if bool(r["bitten"]) else Kit.GOLD, 1, true)
	p.text(_w("tier%d" % int(r["tier"])), x + cw * 0.5, y + 16, Kit.LINE, 2 if Kit.text_w(_w("tier%d" % int(r["tier"])), 2) < cw - 8 else 1, true, true)
	var score := int(r["score"])
	p.text(str(score), x + cw * 0.5, y + 40, Kit.GOLD, 3, true, true)
	var record := score > _shown_best
	p.text(_w("r_record") if record else "%s %d" % [_w("r_best"), _shown_best], x + cw * 0.5, y + 73, Kit.GO if record else Kit.CHALK_D, 1, true)
	var rows: Array = [[_w("r_slain"), str(int(r["slain"])), Kit.LINE], [_w("r_combo"), str(int(r["best_combo"])), Kit.LINE]]
	if _shown_paid:
		rows.append([_w("r_paid"), "", Kit.CHALK_D])
	else:
		rows.append([_w("r_tip"), "+" + Room.say("wallet_chip", [int(r["tip"])]), Kit.GO])
		rows.append([_w("r_respect"), "+%d" % int(r["respect"]), Kit.GO])
	for i in rows.size():
		var ry := y + 87.0 + i * 11.0
		p.text(rows[i][0], x + 10, ry, Kit.CHALK_D)
		p.text(rows[i][1], x + cw - 10 - Kit.text_w(rows[i][1]), ry, rows[i][2])
	var bw := 92.0
	var by := y + 146.0
	_again_rect = Rect2(W * 0.5 - bw - 6, by, bw, 25).grow(4)
	_floor_rect = Rect2(W * 0.5 + 6, by, bw, 25).grow(4)
	p.button(W * 0.5 - bw - 6, by, bw, _w("b_again"), true)
	p.button(W * 0.5 + 6, by, bw, _w("b_floor"), false)


## One whole frame's draws without a screen (check_dawn.gd's budget): the rects the pen counts.
func count_rects() -> int:
	var was := _pen
	_pen = Kit.new(null, 1.0)
	_pen.stamp_text = true
	_draw_scene()
	var n := _pen.rects
	_pen = was
	return n
