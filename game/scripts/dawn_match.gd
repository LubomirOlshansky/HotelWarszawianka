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
## screen strikes there; when the kick drops out every tap pulls the chain and the sun's shutter opens on
## Warsaw's real sky; the drop burns the room. Three rounds in the club's three places: the blue hall, the
## patio, the hall in red (`PLACES`, changed behind a wipe while the sun is still in).
##
## What to tap (F, 2026-12-24): the save's first night waits behind a card with three pictures (`_how`,
## the clock not started), then the two halves are marked (`_draw_teach`). Always: gold under whom a tap
## would strike now (`sim.target`), a red bar draining over whoever is about to bite.
##
## Sound: one AudioStreamPlayer (the SFX bus, the club's loop paused by club.gd) with the whole track; the
## sim's clock leans to what is heard (`_lean`, never a jump), so the fights, the cranks and the drops sit
## on the music for its whole 107 s. No player headless: there the frame clock runs it.
##
## Touch: the two halves of the screen and the ✕ (`zones`, in points of the safe area); every finger
## counts, so two thumbs can drum. The ✕ leaves at once: no receipt, and no pay for a night not over. A
## call or another app over the game holds the night until a tap (`_away`). Keys: A/Left, D/Right, Space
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
const MOVE_T := [0.017, 0.10, 0.18]
const MOVES := ["cut", "rise", "kick", "cut", "spin"]
const SUNNY := Color("#ffe2a8")
const FLAME := [Color("#fff6d8"), Color("#ffc85a"), Color("#ff7a28")]
const BORSCHT := Color("#c21f4e")
## Where each round is danced: [the wall, its light]. The hall's cyan is held back so the front line leads.
const PLACES := [["hall", Color(0.8, 0.8, 0.84)], ["patio", Color(0.82, 0.8, 0.84)], ["red", Color(1.0, 1.0, 1.0)]]
## The next place comes this many beats after the drop, the wipe closing and opening this many round it.
const MOVE_BEAT := 4.0
const WIPE_BEATS := 0.8
## Someone struck stands for a moment, then he is ash (s).
const HOLD_S := 0.045
const ASH_S := 0.36
## The chain's pulley: from the sun's middle; where the hunter stands to pull it (px right of the middle).
const PULLEY := Vector2(37, 37)
const PULL_X := 23.0
## Where his hands are on the chain in the four pulling frames, over his feet.
const HANDS := [51.0, 40.0, 29.0, 50.0]

## A night is over (told at once, the receipt follows; never for one left by the ✕): dawn_sim.gd `result()`.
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
## The app is away, or back and waiting for the tap that goes on.
var _paused := false
var _away := false
## The first night's card is up: the crowd dances, the night's clock has not started.
var _how := false
## This night was played to its end (club.gd: does Mati have something to say about it).
var ended := false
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
var _step_to := 0.0
var _place := 0
var _sky := 0
var _mult_said := 1
var _streak_said := false
# what flies: ashes {who, x, y, vx, t, flip, sunk}, words {text, x, y, t, c, k}, sparks {x, y, vx, vy, t, c}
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

## A night from `seed_value`; `first_night` shows how it is played: the card, then the two halves marked
## (`card` false: only the marks).
func start(seed_value: int, first_night := false, card := true) -> void:
	if _layer == null:
		_build()
	_seed = seed_value
	first = first_night
	sim = Sim.new(seed_value)
	sim.gentle = first_night
	if auto_skill != "":
		sim.bot_setup(auto_skill, seed_value * 7919 + 13)
	_rng.seed = seed_value
	_acc = 0.0
	_t = 0.0
	_paused = false
	_away = false
	_how = first_night and card and auto_skill == ""
	ended = false
	_done_t = -1.0
	_shown = false
	_result = {}
	_move = ""
	_face = 1
	_step_x = 0.0
	_step_to = 0.0
	_place = 0
	_sky = 0
	_mult_said = 1
	_streak_said = false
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
	if _player != null:
		if _player.stream == null and ResourceLoader.exists(TRACK):
			_player.stream = load(TRACK)
		_player.stream_paused = false
	if _how:
		_music(MUSIC_DB - 10.0)
	else:
		_begin()
	set_process(true)
	_log("start, seed %d%s" % [seed_value, (", bot " + auto_skill) if auto_skill != "" else ""])
	if log_on and is_inside_tree() and not _frame_noted:
		_frame_noted = true
		get_tree().create_timer(20.0).timeout.connect(func() -> void:
			if inside:
				_log("frame: " + Room.frame_note()))


## The card is read (or there is none): the night's clock and the track start together.
func _begin() -> void:
	_how = false
	_say(_w("title"), Kit.GOLD, 3.2)
	_kolek("start")
	_music(MUSIC_DB)


## The track from its first beat.
func _music(db: float) -> void:
	if _player != null:
		_player.volume_db = db
		_player.play()


## The ✕: back at once. A night that had already ended was counted when it did.
func leave() -> void:
	if not inside:
		return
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
			if look == Art.BLUE and absf(x - W * 0.5) < 48.0:
				look = 0  # the blue tracksuit is as bright as the hunter: not behind him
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
		if _how:
			pass
		elif not sim.over:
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
	var stand := PULL_X if sim.phase == Sim.CRANK else (_step_to if _move_t < 0.1 else 0.0)
	_step_x = lerpf(_step_x, stand, 1.0 - exp(-(40.0 if _move_t < 0.1 and sim.phase == Sim.FIGHT else 10.0) * dt))
	if sim.phase == Sim.SUN and _place == sim.round_i and sim.beat >= float(Sim.ROUNDS[sim.round_i][3]) + MOVE_BEAT:
		_place = mini(sim.round_i + 1, PLACES.size() - 1)
		_say(_w("round%d" % (_place + 1)), Kit.GOLD, 2.0)
	var want := 0.0
	if sim.phase == Sim.CRANK:
		want = sim.cranked() * 0.8
	elif sim.phase == Sim.SUN or (sim.over and not sim.bitten_out):
		want = sim.power
	_open = move_toward(_open, want, dt * (5.0 if want > _open else 1.2))
	_warm = move_toward(_warm, 1.0 if sim.phase == Sim.SUN or (sim.over and not sim.bitten_out) else 0.0, dt * (6.0 if sim.phase != Sim.FIGHT else 0.7))
	_age(_ashes, dt, ASH_S)
	_age(_pops, dt, 0.45)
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
			if bool(e["stumble"]):
				_pop(_w("stumble"), W * 0.5, LINE_Y - 70.0, Kit.ALERT)
				Access.buzz(35, 0.5)
		"close":
			if int(e["n"]) % 5 == 1:
				_pop(_w("close"), W * 0.5 + int(e["side"]) * 44.0, LINE_Y - 84.0, Kit.GO)
		"bite":
			_do("hurt", _face)
			_mult_said = 1
			if int(e["left"]) == 1 and not bool(e["free"]):
				_kolek("last")
			_hurt = 1.0
			_shake = 0.25
			_say(_w("bite_free") if bool(e["free"]) else _w("bite"), Kit.ALERT, 0.9)
			_snd("vamp_bite")
			Access.buzz(60, 0.9)
		"clove":
			_pop("+1", 30.0, 26.0, Kit.GO)
		"crank":
			_sky = sim.round_i
			_call_t = 0.0
			if sim.round_i == 0:
				_kolek("crank")
		"pull":
			_do("pull", 1)
			_pull_n += 1
			_snd("sun_crank")
			_burst(W * 0.5 + PULLEY.x, Art.sun.y + PULLEY.y, 2, 0.5)
			if bool(e["full"]):
				Access.buzz(75, 0.9)
			elif _pull_n % 2 == 0:
				Access.buzz(12, 0.4)
		"drop":
			_on_drop(e)
		"burned":
			if int(e["points"]) > 0:
				_pops.append({"text": "+%d" % int(e["points"]), "x": W * 0.5, "y": Art.sun.y + 6.0, "vy": -14.0, "t": -1.0, "c": Kit.GOLD, "k": 2})
		"over":
			_done_t = 0.0
			if bool(e["bitten"]):
				_say(_w("fallen"), Kit.ALERT, FALL_S)
				_cue("fail")
			_settle()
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
		if sim.mult() > _mult_said:
			_say("×%d" % sim.mult(), Kit.GOLD, 0.7)
		_mult_said = sim.mult()
		if int(e["combo"]) >= 50 and not _streak_said:
			_streak_said = true
			_kolek("streak")
	var kind := int(e["kind"])
	if kind == Sim.BAT:
		_burst(x, LINE_Y - 42.0, 10, 1.0)
	else:
		_ashes.append({"who": 3 if kind == Sim.BIG else int(e["look"]), "x": x, "y": LINE_Y, "vx": 0.0 if sunk else side * 40.0,
				"t": -float(e["d"]) / 520.0 if sunk else -HOLD_S, "flip": side > 0, "sunk": sunk})
		_burst(x, LINE_Y - 34.0, 3 if sunk else 7, 1.0)
	if not sunk:
		# Points on one side stack up instead of lying over each other.
		var y := LINE_Y - 62.0
		for q: Dictionary in _pops:
			if absf(float(q["x"]) - x) < 40.0:
				y = minf(y, float(q["y"]) - 11.0)
		_pop("+%d" % int(e["points"]), x, maxf(y, 70.0), Kit.LINE)
	if not sunk:
		_taught[side] = int(_taught[side]) + 1


func _on_drop(e: Dictionary) -> void:
	var p := float(e["power"])
	_move = ""
	_flash = 0.0 if Access.calm else p
	_shake = 0.4 * p
	if p > 0.0:
		_snd("sun_blast")
		Access.buzz(int(120.0 * p), p)
	var last := int(e["round"]) == Sim.ROUNDS.size() - 1
	if p < 0.4:
		_say(_w("weak_sun"), Kit.CHALK_D, DAWN_S if last else 1.8)
		_kolek("weak")
	elif last:
		_say(_w("dawn"), Kit.GOLD, DAWN_S)
		_kolek("dawn")
	else:
		_say(_w("sun") if p >= 1.0 else _w("half_sun"), Kit.GOLD, 1.4)
	if p >= 0.5:
		_snd("crowd_cheer")
	if int(e["round"]) == 1 and p >= 0.4:
		# The film's sprinklers, the Warsaw way: beetroot soup.
		_rain = Sim.SUN_BEATS * 60.0 / Sim.BPM
		_kolek("soup")


## The hunter's next move towards `side`, the step he takes with it and the blow's sparks.
func _strike(side: int, d: float) -> void:
	_do(MOVES[_move_n % MOVES.size()], side)
	_move_n += 1
	_step_to = side * clampf(d - 34.0, 0.0, 26.0)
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


## The night is over: its result goes to club.gd at once (which pays once a visit), so leaving before the
## receipt loses nothing. The receipt keeps what was true before it.
func _settle() -> void:
	ended = true
	_result = sim.result()
	_shown_paid = visit_paid
	_shown_best = best
	finished.emit(_result)


## The receipt is up.
func _show_result() -> void:
	_shown = true
	_bub_t = 0.0
	_call_t = 0.0
	if int(_result["tier"]) >= 2 and not bool(_result["bitten"]):
		_cue("win")


## JESZCZE RAZ: a new night at once (the club pays it nothing this visit). It goes on teaching until both
## halves were used well.
func _again() -> void:
	start(_seed * 31 + 7, first and (int(_taught[-1]) < 3 or int(_taught[1]) < 3), false)


## The app goes away (a call, the notification shade, another app): everything stops, and the night goes on
## at a tap, with a moment in which nobody bites. A receipt or a card just waits.
func _notification(what: int) -> void:
	if not inside or sim == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or (what == NOTIFICATION_APPLICATION_FOCUS_OUT and auto_skill == ""):
		_paused = true
		_away = not _shown and not _how and not sim.over and auto_skill == ""
		_acc = 0.0
	elif (what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN) and not _away:
		_paused = false
	if _player != null:
		_player.stream_paused = _paused


func _go_on() -> void:
	_away = false
	_paused = false
	sim.safe = maxf(sim.safe, 1.0)
	if _player != null:
		_player.stream_paused = false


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
	if _away and sim != null:
		_go_on()  # this tap only goes on
		return
	if _how and not _paused:
		if _t > 0.7:  # not the finger that was still on the scene at the door
			_begin()
		return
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
	_draw_beams(p)
	_draw_line(p)
	_draw_lights(p)
	p.o = Vector2.ZERO
	if _shown:
		p.rect(0, 0, W, H, Color(Kit.VOID, 0.55))
		_draw_result(p)
		return
	if _how:
		_draw_how(p)
	else:
		_draw_hud(p)
	if _away:
		p.rect(0, 0, W, H, Color(Kit.VOID, 0.6))
		p.button(W * 0.5 - 90, 92, 180, _w("resume"), true)
	# In from black, straight out of the scene at the door.
	if _t < 1.2:
		p.rect(0, 0, W, H, Color(0, 0, 0, 1.0 - floorf(_t * 5.0) / 6.0))


## The dance's frame now: eight frames over two beats; at half time while the kick is out.
func _frame(offset := 0) -> int:
	var b := sim.beat
	if _how:
		b = _t * Sim.BPM / 60.0
	elif sim.over:
		b += maxf(0.0, _done_t) * Sim.BPM / 60.0
	if sim.phase == Sim.CRANK:
		b *= 0.5
	return (int(b * 4.0) + offset) % Art.FRAMES


func _draw_room(p: Kit) -> void:
	var cx := W * 0.5
	p.rect(-4, -4, W + 8, H + 8, Color("#06060f"))
	Art.wall(p, W, PLACES[_place][0], PLACES[_place][1])
	var s := Art.sun
	var stage := clampi(int(_open * 8.0 + 0.01), 0, 8)
	if stage > 0:
		Art.piece(p, "sky%d" % _sky, cx - s.z, s.y - s.z)
	if stage < 8:
		Art.piece(p, "disc%d" % stage, cx - s.z, s.y - s.z)
	# The DJ holds a gesture for two beats and nods on every one.
	var b := int(_t * Sim.BPM / 60.0) if _how else int(sim.beat)
	Art.figure(p, "dj%d" % ((b / 2) % Art.DJ_FRAMES), cx, s.y + 45.0 + float(b % 2))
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
			var c := mod
			if row[0] == "d":
				p.rect(float(d[0]) - 8.0, float(row[2][0]) + float(d[3]) - 1.0, 16, 2, Color(0, 0, 0, 0.35))
			if absf(float(d[0]) - cx) < 46.0:
				c = Color(mod.r * 0.7, mod.g * 0.7, mod.b * 0.7)  # behind the hunter: he leads
			Art.figure(p, "%s%d_%d" % [row[0], int(d[1]), f], float(d[0]), float(row[2][0]) + float(d[3]), float(d[0]) > cx, c)


## The front line, from the back: the ashes, who comes, the hunter, whoever is biting him.
func _draw_line(p: Kit) -> void:
	var cx := W * 0.5
	for a: Dictionary in _ashes:
		var t := float(a["t"])
		var key := "ash%d" % clampi(int(t / ASH_S * 6.0), 0, 5)
		if t < 0.0:
			key = "stand" if bool(a["sunk"]) else "hit"
		Art.figure(p, "v%d_%s" % [int(a["who"]), key], float(a["x"]), float(a["y"]), bool(a["flip"]))
	for i in range(sim.vamps.size() - 1, -1, -1):
		if sim.vamps[i].state != Sim.WIND:
			_draw_vamp(p, sim.vamps[i])
	var x := cx + _step_x
	if sim.phase == Sim.CRANK:
		_draw_chain(p)
	_shadow(p, x, 26.0)
	Art.figure(p, _hero_key(), x, LINE_Y, _face < 0)
	for v in sim.vamps:
		if v.state == Sim.WIND:
			_draw_vamp(p, v)
	if _move in ["cut", "rise", "spin"] and _move_t >= MOVE_T[0] and _move_t < 0.15:
		var i := clampi(int((_move_t - MOVE_T[0]) / 0.045), 0, 2)
		if _move == "rise":
			i = 2 - i  # the same arc, from below
		Art.piece(p, "slash%d" % i, x + (-2.0 if _face > 0 else -54.0), LINE_Y - 66.0, Color.WHITE, _face < 0)
	for s: Dictionary in _sparks:
		p.rect(float(s["x"]), float(s["y"]), 2, 2, s["c"])


func _shadow(p: Kit, x: float, w: float) -> void:
	p.rect(x - w * 0.5, LINE_Y, w, 1, Color(0, 0, 0, 0.45))
	p.rect(x - w * 0.5 + 2, LINE_Y - 1, w - 4, 3, Color(0, 0, 0, 0.3))


## The chain from the sun's pulley down through his hands: its links run with every pull.
func _draw_chain(p: Kit) -> void:
	var x := roundf(W * 0.5 + PULLEY.x)
	var top := Art.sun.y + PULLEY.y
	var hand: float = LINE_Y - HANDS[_pull_n % 4]
	p.disc(x, top, 6, 6, Kit.INK)
	p.disc(x, top, 4, 4, Color("#8a8f9c"))
	p.disc(x, top, 1, 1, Kit.INK)
	var off := int(_pull_n * 5) % 6
	for i in range(0, int((hand + 14.0 - top) / 3.0)):
		var y := top + 4.0 + i * 3.0
		p.rect(x - (1.0 if (i + off) % 2 == 0 else 0.0), y, 3 if (i + off) % 2 == 0 else 1, 3, Color("#d8dce6") if (i + off) % 2 == 0 else Color("#7c8290"))
	p.rect(x - 4, hand + 14, 9, 4, Kit.INK)
	p.rect(x - 3, hand + 15, 7, 2, Kit.GOLD)


func _hero_key() -> String:
	if sim.over and sim.bitten_out:
		return "h_fall%d" % clampi(int(maxf(0.0, _done_t) / 0.22), 0, 3)
	if _how or sim.over or sim.phase == Sim.SUN:
		return "h_dance%d" % _frame()
	if sim.phase == Sim.CRANK:
		return "h_pull%d" % (_pull_n % 4)
	if _move == "hurt" and _move_t < 0.4:
		return "h_hurt%d" % (0 if _move_t < 0.2 else 1)
	if _move == "whiff" and (sim.lock > 0.0 or _move_t < sim.whiff_s):
		return "h_whiff"
	if _move in MOVES and _move_t < MOVE_T[2]:
		return "h_%s%d" % [_move, 0 if _move_t < MOVE_T[0] else (1 if _move_t < MOVE_T[1] else 2)]
	return "h_idle%d" % (int(sim.beat * 4.0) % 4)


func _draw_vamp(p: Kit, v: Sim.Vamp) -> void:
	# Never drawn inside the hunter: whoever bites leans over him from this near.
	var x := W * 0.5 + v.side * maxf(v.d, 30.0)
	var foot := LINE_Y
	var flip := v.side > 0
	var hit := sim.phase == Sim.FIGHT and sim.target(v.side) == v
	var top := 62.0
	var mod := Color.WHITE
	if v.kind == Sim.BAT:
		_shadow(p, x, 12.0)
		Art.figure(p, "bat%d" % (int(_t * 14.0 + v.id) % 4), x, foot + roundf(sin(_t * 9.0 + v.id) * 5.0), flip)
	else:
		var key := "run%d" % posmod(int((Sim.START - v.d) / 8.0) + v.id * 2, 4)
		if v.state == Sim.LEAP:
			var t := clampf(v.t / sim.leap_s, 0.0, 1.0)
			_landing(p, x)
			x = W * 0.5 + lerpf(-v.side * v.d, v.side * v.d, t)
			foot -= roundf(sin(t * PI) * 58.0)
			key = "leap"
			flip = not flip  # he looks where he flies
		elif v.stun > 0.0:
			key = "hit"
		elif v.state == Sim.WIND:
			key = "bite"
		elif v.state == Sim.WAIT:
			# The crowd round the sun stands two deep.
			if posmod(roundi((v.stop - 62.0) / 17.0), 2) == 1:
				foot -= 7.0
				mod = Color(0.62, 0.62, 0.72)
			if absf(v.d - v.stop) < 1.0:
				key = "stand"
				foot += float(int(sim.beat * 2.0 + v.id) % 2)
		_shadow(p, x, 30.0 if v.kind == Sim.BIG else 22.0)
		Art.figure(p, "v%d_%s" % [3 if v.kind == Sim.BIG else v.look, key], x, foot, flip, mod)
		if v.kind == Sim.BIG:
			top = 80.0
			if sim.phase == Sim.FIGHT and v.state != Sim.WAIT:
				for i in v.hp:
					p.rect(x - v.hp * 3.0 + i * 6.0, LINE_Y - top - 6.0, 5, 3, Kit.ALERT)
	if v.state == Sim.WIND:
		# How long until he bites.
		var left := 1.0 - clampf(v.t / (sim.wind_big_s if v.kind == Sim.BIG else sim.wind_s), 0.0, 1.0)
		p.rect(x - 11, LINE_Y - top, 22, 5, Kit.INK)
		p.rect(x - 10, LINE_Y - top + 1, roundf(20.0 * left), 3, Kit.ALERT)
	if hit:
		# A tap on this side strikes him now.
		for i in 4:
			p.rect(x - 1 - i * 2, LINE_Y + 3 + i, 3 + i * 4, 1, Kit.GOLD)


## Where the leaper will land.
func _landing(p: Kit, x: float) -> void:
	for i in 4:
		p.rect(x - 1 - i * 2, LINE_Y - 4 - i * 2, 3 + i * 4, 2, Color(Kit.ALERT, 0.8))


## The light through the room, behind the front line: the sun's rays, the beat's two lamps.
func _draw_beams(p: Kit) -> void:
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
	elif sim.phase == Sim.FIGHT and not _how and not Access.calm:
		var k := int(sim.beat)
		var on := 1.0 - fposmod(sim.beat, 1.0)
		var side := -1.0 if k % 2 == 0 else 1.0
		var c := Color("#4a6cff") if k % 4 < 2 else Color("#ff3a6a")
		var top := p.o + Vector2(cx + side * W * 0.36, -4.0)
		p.rects += 1
		if p.ci != null and on > 0.35:
			p.ci.draw_colored_polygon(PackedVector2Array([top, top + Vector2(-side * 150.0 - 34.0, H + 8.0), top + Vector2(-side * 150.0 + 34.0, H + 8.0)]), Color(c, 0.13))


## Over it all: the soup, the drop's white frame, a bite's red, the wipe between two places.
func _draw_lights(p: Kit) -> void:
	if _rain > 0.0 and _place == 1:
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
	if sim.phase == Sim.SUN:
		var shut := clampf(1.3 - absf(sim.beat - float(Sim.ROUNDS[sim.round_i][3]) - MOVE_BEAT) / WIPE_BEATS, 0.0, 1.0)
		if shut > 0.0:
			var w := ceilf((W * 0.5 + 4.0) * shut)
			p.rect(-4, -4, w, H + 8, Kit.INK)
			p.rect(W + 4 - w, -4, w, H + 8, Kit.INK)
			p.rect(-4 + w - 2, -4, 2, H + 8, Kit.GOLD)
			p.rect(W + 4 - w, -4, 2, H + 8, Kit.GOLD)


func _draw_hud(p: Kit) -> void:
	var ins := _safe_canvas()
	var x0 := maxf(8.0, ins.x + 2.0)
	var score := str(sim.score)
	p.rect(x0 - 4, 4, maxf(cloves_w() + 40.0, Kit.text_w(score, 2) + 8.0), 40 if sim.mult() < 2 else 63, Color(Kit.INK, 0.62))
	for i in sim.cloves:
		Art.piece(p, "clove" if i < sim.garlic else "clove_off", x0 + i * 13.0, 8)
	# The night's three suns: burned, now, still to come.
	for i in Sim.ROUNDS.size():
		var sx := x0 + cloves_w() + 7.0 + i * 11.0
		p.disc(sx, 14, 4, 4, Kit.GOLD if i < sim.suns else Kit.SLATE_L)
		if i >= sim.suns:
			p.disc(sx, 14, 2, 2, Kit.ALERT if i == sim.suns and sim.phase == Sim.CRANK else Kit.INK)
	p.text(score, x0, 23, Kit.LINE, 2, false, true)
	if sim.mult() > 1:
		p.text("×%d" % sim.mult(), x0, 45, Kit.GOLD, 2, false, true)
	for e: Dictionary in _pops:
		var k := int(e.get("k", 1))
		var tw := float(Kit.text_w(str(e["text"]), k))
		var ex := clampf(float(e["x"]), tw * 0.5 + 2.0, W - tw * 0.5 - 2.0)
		if k > 1:
			p.rect(ex - tw * 0.5 - 5, float(e["y"]) - 1, tw + 10, 9 * k + 3, Color(Kit.INK, 0.8))
		p.text(str(e["text"]), ex, float(e["y"]), e["c"], k, true, true)
	if first and sim.round_i == 0 and sim.phase == Sim.FIGHT:
		_draw_teach(p)
	if sim.phase == Sim.CRANK:
		_draw_crank(p)
	elif _call_t > 0.0:
		_shout(p, _call, _call_c, 3)
	if _bub_t > 0.0:
		var bw := 122.0
		var bx := W - maxf(ins.y, 4.0) - bw - 2.0
		p.bubble(bx, 44, bw, kolek_name, _bub, bx + 20.0)


func cloves_w() -> float:
	return sim.cloves * 13.0


## A word over the sun, on a dark plate up in the ceiling: the sun, the DJ and the fight stay clear.
func _shout(p: Kit, word: String, c: Color, big: int) -> void:
	var k := big if Kit.text_w(word, 3) < 150 else 2
	var tw := float(Kit.text_w(word, k))
	var cx := W * 0.5
	p.rect(cx - tw * 0.5 - 6, 2, tw + 12, 9 * k + 2, Color(Kit.INK, 0.8))
	p.text(word, cx, 2, c, k, true, true)


## The crank: the word drums with the taps, the bar under it fills as the sun opens, and past a full one
## four lamps light up, a bonus each.
func _draw_crank(p: Kit) -> void:
	var cx := W * 0.5
	_shout(p, _w("crank"), Kit.LINE, 3 if int(_t * 8.0) % 2 == 0 or Access.calm else 2)
	var w := 120.0
	var full := sim.cranked() >= 1.0
	p.card(cx - w * 0.5 - 2, 33, w + 4, 10, Kit.INK, Kit.LINE)
	p.rect(cx - w * 0.5, 35, w * sim.cranked(), 6, Kit.GO if full else Kit.GOLD)
	for i in 4:
		var lx := cx + w * 0.5 + 9.0 + i * 9.0
		p.rect(lx - 1, 34, 8, 8, Kit.INK)
		p.rect(lx, 35, 6, 6, SUNNY if i < sim.lamps() else Kit.SLATE_L)
	var how := _w("crank_how")
	var tw := float(Kit.text_w(how))
	p.rect(cx - tw * 0.5 - 5, 46, tw + 10, 12, Color(Kit.INK, 0.8))
	p.text(how, cx, 46, Kit.GOLD, 1, true)


## The save's first fight: each half shows where to tap when somebody is in reach on it, until it has
## been done three times.
func _draw_teach(p: Kit) -> void:
	for side: int in [-1, 1]:
		if int(_taught[side]) >= 3:
			continue
		var near := sim.target(side) != null
		var x := W * (0.17 if side < 0 else 0.83)
		var c := Kit.GOLD if near else Color(Kit.LINE, 0.55)
		var r := 15.0 + (2.0 if near and int(_t * 8.0) % 2 == 0 else 0.0)
		p.disc(x, 112, r, r, Color(Kit.INK, 0.6))
		p.disc(x, 112, r, r, Color(c, 0.35 if near else 0.12))
		for i in 8:  # an arrow head towards that side
			p.rect(x + side * (4.0 - i) - 0.5, 112 - i, 2, i * 2 + 1, c)
		var tw := float(Kit.text_w(_w("tap")))
		p.rect(x - tw * 0.5 - 4, 132, tw + 8, 12, Color(Kit.INK, 0.85))
		p.text(_w("tap"), x, 132, c, 1, true)


## The first night's card (F, 2026-12-24: say what to tap): three small moving pictures of the whole game,
## and a tap anywhere starts it.
func _draw_how(p: Kit) -> void:
	p.rect(0, 0, W, H, Color(Kit.VOID, 0.62))
	var ins := _safe_canvas()
	var room := W - ins.x - ins.y - 16.0
	var pw := floorf(minf(140.0, room / 3.0 - 4.0))
	var x0 := roundf(ins.x + 8.0 + (room - pw * 3.0 - 12.0) * 0.5)
	var cx := x0 + pw * 1.5 + 6.0
	p.text(_w("how_title"), cx, 12, Kit.GOLD, 2, true, true)
	var beat := int(_t * 2.6)
	for i in 3:
		var x := x0 + i * (pw + 6.0)
		var mid := x + pw * 0.5
		var foot := 112.0
		p.card(x, 44, pw, 124, Color(Kit.INK, 0.94), Kit.CHALK_D)
		p.rect(x + 3, foot, pw - 6, 1, Kit.SLATE_L)
		match i:
			0:
				# Someone on one side, the finger on the same side, then the other way round.
				var side := 1 if beat % 6 < 3 else -1
				var step := beat % 3
				p.rect(mid if side > 0 else x + 2, 46, pw * 0.5 - 2, 66, Color(Kit.GOLD, 0.16))
				p.rect(mid, 46, 1, 66, Color(Kit.CHALK_D, 0.5))
				Art.figure(p, "h_idle0" if step < 1 else "h_cut1", mid, foot, side < 0)
				Art.figure(p, "v0_" + ["run1", "hit", "ash3"][step], mid + side * minf(44.0, pw * 0.34), foot, side > 0)
				_finger(p, mid + side * pw * 0.32, 53, step == 1)
			1:
				# The sun opens a step with every tap.
				var turn := beat % 9
				var sy := 78.0
				p.disc(mid + 14, sy, 26, 26, Kit.INK)
				p.disc(mid + 14, sy, 23, 23, Color("#5a4a86"))
				p.disc(mid + 14, sy, 2.0 + turn * 2.5, 2.0 + turn * 2.5, Kit.GOLD)
				Art.figure(p, "h_pull%d" % (turn % 4), mid - pw * 0.24, foot)
				_finger(p, mid - pw * 0.34, 52, turn % 2 == 0)
				_finger(p, mid - pw * 0.12, 52, turn % 2 == 1)
			2:
				# Bitten: one garlic fewer.
				var bit := beat % 6 >= 3
				for k in sim.cloves:
					Art.piece(p, "clove" if k < sim.cloves - int(bit) else "clove_off", mid - sim.cloves * 6.5 + k * 13.0, 46)
				Art.figure(p, "h_hurt0" if bit else "h_idle0", mid - 12, foot)
				Art.figure(p, "v1_bite" if bit else "v1_run2", mid + (16.0 if bit else 34.0), foot, true)
		var lines := Kit.wrap(_w("how%d" % (i + 1)), int(pw) - 8)
		for k in lines.size():
			p.text(lines[k], mid, 117 + k * 11, Kit.LINE, 1, true)
	if int(_t * 3.0) % 4 != 3 or Access.calm:
		p.button(cx - 85, 178, 170, _w("how_go"), true)


## A fingertip on the glass, with a ring round it when it taps.
func _finger(p: Kit, x: float, y: float, down: bool) -> void:
	if down:
		p.disc(x, y, 8, 8, Color(Kit.GOLD, 0.45))
	p.disc(x, y, 5, 5, Kit.INK)
	p.disc(x, y, 4, 4, Kit.LINE if not down else Kit.GOLD)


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
