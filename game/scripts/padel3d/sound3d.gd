extends Node
## Everything the 3D padel court says: the ball on rackets, floor, glass, mesh and net, shoes, the
## players' calls, the umpire and the stands. match3d.gd hands it the simulation's own events, so a
## sound, a swing and a buzz of the phone come from the same moment. The effects are made by
## tools/make_padel3d_sfx.py; the voices are F's own recordings from his padel game.
##
## It plays on one bus of its own that runs into the game's Scene bus (the player's volume and the
## held city are sfx.gd's business) and carries the hall's echo. Four more buses in front of it lean to
## the left and right: a sound from the side of the court comes from that side. Godot's own 3D panning
## is much narrower than the original's. All of them go with the node.

const Metrics := preload("res://scripts/padel3d/metrics.gd")
const Sfx := preload("res://scripts/sfx.gd")
const PixelSounds := preload("res://scripts/padel_px/sounds.gd")
const BUS := &"Padel3D"
const VOICES := 14
## How much quieter the far ear is on each side bus, dB, and how much one degree off the middle of the
## picture asks for.
const SIDES: Array[float] = [-9.0, -4.5, 0.0, 4.5, 9.0]
const SIDE_PER_DEGREE := 0.38
## These compressed sources load with the match script on the padel art worker.
const CLIPS := {
	"hit_flat": [preload("res://audio/padel3d/hit_flat_1.wav"),
		preload("res://audio/padel3d/hit_flat_2.wav"),
		preload("res://audio/padel3d/hit_flat_3.wav")],
	"hit_soft": [preload("res://audio/padel3d/hit_soft_1.wav"),
		preload("res://audio/padel3d/hit_soft_2.wav"),
		preload("res://audio/padel3d/hit_soft_3.wav")],
	"floor": [preload("res://audio/padel3d/floor_1.wav"),
		preload("res://audio/padel3d/floor_2.wav"),
		preload("res://audio/padel3d/floor_3.wav")],
	"glass": [preload("res://audio/padel3d/glass_1.wav"),
		preload("res://audio/padel3d/glass_2.wav"),
		preload("res://audio/padel3d/glass_3.wav")],
	"fence": [preload("res://audio/padel3d/fence_1.wav"),
		preload("res://audio/padel3d/fence_2.wav")],
	"net": [preload("res://audio/padel3d/net_1.wav"),
		preload("res://audio/padel3d/net_2.wav")],
	"shoe": [preload("res://audio/padel3d/shoe_1.wav"),
		preload("res://audio/padel3d/shoe_2.wav"),
		preload("res://audio/padel3d/shoe_3.wav")],
	"clap_small": [preload("res://audio/padel3d/clap_small_1.wav"),
		preload("res://audio/padel3d/clap_small_2.wav")],
	"clap_big": [preload("res://audio/padel3d/clap_big_1.wav")],
	"ooh": [preload("res://audio/padel3d/ooh_1.wav")],
	"say_play": [preload("res://audio/padel3d/voice/play.mp3")],
	"say_deuce": [preload("res://audio/padel3d/voice/deuce.mp3")],
	"say_game": [preload("res://audio/padel3d/voice/game.mp3")],
	"say_match": [preload("res://audio/padel3d/voice/match.mp3")],
	"say_mine": [preload("res://audio/padel3d/voice/mine.mp3")],
	"say_glass": [preload("res://audio/padel3d/voice/glass.mp3")],
	"say_swap": [preload("res://audio/padel3d/voice/swap.mp3")],
}
const BIRDS := [preload("res://audio/sfx/birds_a.wav"), preload("res://audio/sfx/birds_b.wav")]
const HALL_BED := preload("res://audio/padel3d/bed_hall_1.wav")
const COURT_BED := preload("res://audio/padel3d/bed_court_1.wav")
const SOFT: Array[StringName] = [&"lob", &"slice", &"drop", &"bandeja"]
## A call comes this long after the hit it answers, at most one every CALL_GAP seconds; one for a
## free ball only every other time, one for the glass always.
const CALL_AFTER := 0.18
const CALL_GAP := 2.4
## The stands start, then the umpire speaks, this long after a point.
const STANDS_AFTER := 0.2
const UMPIRE_AFTER := 0.32

var on := true
var voices_on := true
## Where we watch from: match3d.gd sets it every frame.
var ear := Transform3D.IDENTITY
## Names of what was played, newest last, for the checks.
var heard: Array[String] = []

var _hall := false
var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _umpire: AudioStreamPlayer
var _bed: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
## What waits for its moment: [seconds left, what to do].
var _waiting: Array[Array] = []
var _aside: Array[Array] = []
var _since_call := 99.0
var _bird := 3.0


func setup(hall: bool, metrics: Metrics = null) -> void:
	_hall = hall
	_rng.seed = 87
	var echoes: Array[AudioEffect] = []
	if hall:
		var echo := AudioEffectReverb.new()
		echo.room_size = 0.62
		echo.damping = 0.55
		echo.predelay_msec = 24.0
		echo.hipass = 0.12
		echo.wet = 0.25
		echo.dry = 1.0
		echoes.append(echo)
	Sfx.add_scene_bus(BUS, &"Scene" if AudioServer.get_bus_index(&"Scene") >= 0 else &"Master", echoes)
	for i in SIDES.size():
		if SIDES[i] != 0.0:
			var lean := AudioEffectPanner.new()
			lean.pan = signf(SIDES[i]) * (1.0 - db_to_linear(-absf(SIDES[i])))
			Sfx.add_scene_bus(_side_bus(i), BUS, [lean])
	var started := Time.get_ticks_usec()
	_streams = CLIPS.duplicate()
	if not hall:
		_streams["bird"] = BIRDS
	if metrics != null:
		metrics.mark("sound_clip_setup", started)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		add_child(p)
		_players.append(p)
	_umpire = AudioStreamPlayer.new()
	_umpire.bus = BUS
	add_child(_umpire)
	_bed = AudioStreamPlayer.new()
	_bed.bus = BUS
	var air: AudioStreamWAV = (HALL_BED if hall else COURT_BED).duplicate()
	air.loop_mode = AudioStreamWAV.LOOP_FORWARD
	air.loop_end = roundi(air.get_length() * air.mix_rate)
	_bed.stream = air
	_bed.volume_db = -22.0
	add_child(_bed)
	if on:
		_bed.play()


func _exit_tree() -> void:
	for p in _players:
		p.stop()
	if _bed != null:
		_bed.stop()
		_umpire.stop()
	for i in SIDES.size():
		if SIDES[i] != 0.0:
			Sfx.drop_scene_bus(_side_bus(i))
	Sfx.drop_scene_bus(BUS)


static func _side_bus(i: int) -> StringName:
	return BUS if SIDES[i] == 0.0 else StringName("%s_%d" % [BUS, i])


func set_on(sound: bool, voices: bool) -> void:
	voices_on = voices
	if sound != on:
		on = sound
		if _bed != null:
			if on:
				_bed.play()
			else:
				_bed.stop()
		if not on:
			_stop_all()


func _stop_all() -> void:
	for p in _players:
		p.stop()
	if _umpire != null:
		_umpire.stop()


## A replay has its own sounds: what the court was about to say waits until bring_back().
func set_aside() -> void:
	if _aside.is_empty():
		_aside = _waiting.duplicate()
	_waiting.clear()
	_stop_all()


func bring_back() -> void:
	_stop_all()
	_waiting = _aside
	_aside = []


## The match stops or goes on: every sound with it.
func hold(stopped: bool) -> void:
	for p in _players:
		p.stream_paused = stopped
	_umpire.stream_paused = stopped
	_bed.volume_db = -30.0 if stopped else -22.0


func step(dt: float) -> void:
	_since_call += dt
	for i in range(_waiting.size() - 1, -1, -1):
		_waiting[i][0] -= dt
		if _waiting[i][0] <= 0.0:
			var act: Callable = _waiting[i][1]
			_waiting.remove_at(i)
			act.call()
	if not _hall:
		_bird -= dt
		if _bird <= 0.0:
			_bird = _rng.randf_range(5.0, 12.0)
			_at("bird", Vector3(_rng.randf_range(-14.0, 14.0), 7.0, _rng.randf_range(-16.0, -6.0)), _rng.randf_range(-22.0, -15.0), _rng.randf_range(0.95, 1.1))


## A racket meets the ball at `speed` m/s.
func hit(kind: StringName, at: Vector3, speed: float) -> void:
	var hard := clampf((speed - 8.0) / 30.0, 0.0, 1.0)
	if kind in SOFT:
		_at("hit_soft", at, lerpf(-5.5, -0.5, hard), lerpf(0.94, 1.12, hard))
	else:
		_at("hit_flat", at, lerpf(-4.5, 1.0, hard) + (2.5 if kind == &"serve" else 0.0), lerpf(0.97, 1.08, hard))


## The boar's grunt (guest3d.gd), made at the first one.
func snort(at: Vector3, pitch := 1.0) -> void:
	if not _streams.has("snort"):
		_streams["snort"] = [PixelSounds.snort(_rng)]
	_at("snort", at, -1.0, pitch)


## The ball meets the court: floor, glass, fence or net, at `speed` m/s into it.
func touch(what: StringName, at: Vector3, speed: float) -> void:
	if not _streams.has(str(what)) or speed < 0.6:
		return
	var base: float = {&"floor": -2.5, &"glass": -8.0, &"fence": 2.5, &"net": -6.0}.get(what, -10.0)
	_at(str(what), at, base + clampf(linear_to_db(speed / 6.0) * 0.7, -14.0, 4.0), 1.0 + clampf((speed - 6.0) * 0.008, -0.04, 0.08))


func shoe(at: Vector3, speed: float) -> void:
	_at("shoe", at, lerpf(-31.0, -23.0, clampf(speed / 5.0, 0.0, 1.0)), _rng.randf_range(0.8, 1.2))


## Who takes the next ball says so; `from_wall` when it comes off the glass first. Returns the word
## said (&"glass", &"mine") or &"" when this ball passes in silence.
func call_ball(at: Vector3, from_wall: bool) -> StringName:
	if _since_call < CALL_GAP or (not from_wall and _rng.randf() < 0.5):
		return &""
	_since_call = 0.0
	var word: StringName = &"glass" if from_wall else &"mine"
	_say(word, at)
	return word


## Partners change sides in the middle of a rally.
func call_switch(at: Vector3) -> void:
	if _since_call >= CALL_GAP:
		_since_call = 0.0
		_say(&"swap", at)


func umpire(word: StringName, after := UMPIRE_AFTER) -> void:
	later(after, _speak.bind(word))


## The stands: warm for a rally worth it, a sigh for a cheap one, long at the end of a game.
func stands(hits: int, big: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 9.0, 2.0, -2.0)
		var late := STANDS_AFTER + (0.0 if side < 0.0 else 0.06)
		if big:
			later(late, _at.bind("clap_big", at, -16.0, 1.0 + side * 0.04))
		elif hits >= 4:
			later(late, _at.bind("clap_small", at, lerpf(-23.0, -17.0, clampf(hits / 16.0, 0.0, 1.0)), 1.0 + side * 0.05))
		else:
			later(late, _at.bind("ooh", at, -24.0, 1.0 + side * 0.05))


func later(seconds: float, act: Callable) -> void:
	_waiting.append([seconds, act])


## A replay or a new match starts: forget what was about to be said.
func clear() -> void:
	_waiting.clear()
	_aside.clear()


func _speak(word: StringName) -> void:
	if on and voices_on:
		_umpire.stream = _streams["say_" + word][0]
		_umpire.volume_db = -7.0
		_umpire.play()
		_note("say_" + word)


func _say(word: StringName, at: Vector3) -> void:
	if voices_on:
		_at("say_" + word, at, -17.0, _rng.randf_range(0.95, 1.05))


func _at(what: String, at: Vector3, db: float, pitch: float) -> void:
	if not on:
		return
	var p := _players[_next]
	for i in VOICES:
		var q := _players[(_next + i) % VOICES]
		if not q.playing:
			p = q
			break
	_next = (_next + 1) % VOICES
	var all: Array = _streams[what]
	p.stream = all[_rng.randi() % all.size()]
	var from := ear.affine_inverse() * at
	var lean := rad_to_deg(atan2(from.x, maxf(-from.z, 0.5))) * SIDE_PER_DEGREE
	p.bus = _side_bus(clampi(roundi(lean / 4.5) + 2, 0, SIDES.size() - 1))
	p.volume_db = db - 3.0
	p.pitch_scale = pitch
	p.play()
	_note(what)


func _note(what: String) -> void:
	heard.append(what)
	if heard.size() > 64:
		heard.remove_at(0)
