extends Node
## Circle Back's sound on floor 38 (docs/design/chair3d-spec.md §7; the original's audio behaviour, written
## again natively): the owner's recorded clips (audio/chair3d/, Circle Back's offline bank) for the casters,
## feet, chairs, impacts, items, rooms and the HR voice, plus the original's small synthesised parts (short
## tones and band-passed hiss, made once as AudioStreamWAV and kept) and its music: the station's record
## looped with a triangle bass on the beat, louder and busier on the last lap.
##
## Three groups like the original's buses: music (the Music bus), effects (Scene: it follows the effects
## slider and stays while the city is held) and voice (Voice). Loops (rolling, wind, slide, the room's bed,
## each rival's casters by distance) are players faded every update; one-shots take the next free player of
## a pool. Mono: the original's stereo placement is left out (a phone's two speakers barely show it).
## The voice keeps the original's limits: at most three lines a race (five after the backward-pass line),
## eight seconds apart, never over another, none during the card; each line once. Captions go to
## `caption(text, who, seconds)`.
##
## Cost: one update a frame (about 12 loop volume sets, a few compares); clips are decoded on first use.

const Lang := preload("res://scripts/lang.gd")
const Words := preload("res://scripts/chair3d/words.gd")
const DIR := "res://audio/chair3d/"
const LINES := "res://data/chair3d_lines.json"
const RATE := 22050
const POOL := 14
const BEDS := ["room.lobby", "room.trading", "room.copy", "room.pantry", "room.board", "room.executive"]
const ACTIONS := ["item.espresso", "item.reply_all", "item.wet_floor", "item.out_of_office", "item.hostile_takeover",
	"item.espresso", "ui.select", "chair.squeak", "grid.go"]
## people[] roles (the rider lines' files: vo_17_<role>).
const ROLES := ["intern", "ma", "risk", "md", "legal", "it", "trading", "ops", "ops", "ma"]
const STATIONS := ["rush-hour", "expense-it", "theme"]
const BPM := [172.0, 158.0, 120.0]

## (text, who, seconds) -> void.
var caption := Callable()
## The music, effects and voice levels (0..1), the original's defaults.
var mix := Vector3(.6, .75, 1.0)
## The station: 0 Rush Hour, 1 Expense It!, 2 the theme.
var radio := 0
var mode := "idle"

var _cache := {}
var _synth := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _vo: AudioStreamPlayer
var _loops := {}
var _later: Array = []
var _t := 0.0
var _clock := 0.0
var _seen := {}
var _lines := 0
var _last := -12.0
var _ends := -1.0
var _duck := 0.0
var _drop := 0.0
var _inspection := 0.0
var _incident := 0.0
var _bump := -1.0
var _crowd_step := -1.0
var _bursts := {}
var _contacts: Array = []
var _delay: Array = []
var _prev := {}
var _start := -1.0
var _next_bass := 0
## The groups' faders, as the original's score, room and foley gains.
var _score := 1.0
var _room := 1.0
var _foley := 1.0
var _text: Array = []
var _names := {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = &"Scene"
		add_child(p)
		_pool.append(p)
	_vo = AudioStreamPlayer.new()
	_vo.bus = &"Voice"
	add_child(_vo)
	var f := FileAccess.open(LINES, FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_text = (d as Dictionary).get("dialogue", [])
			_names = (d as Dictionary).get("voices", {})


## A new race: every voice and loop stopped, the limits cleared.
func reset() -> void:
	for p in _pool:
		p.stop()
	_vo.stop()
	for id: String in _loops:
		(_loops[id]["p"] as AudioStreamPlayer).queue_free()
	_loops.clear()
	_later.clear()
	_delay.clear()
	_seen.clear()
	_prev.clear()
	_bursts.clear()
	_contacts.clear()
	_lines = 0
	_last = -12.0
	_ends = -1.0
	_duck = 0.0
	_drop = 0.0
	_inspection = 0.0
	_incident = 0.0
	_start = -1.0
	_next_bass = 0
	_score = 1.0
	_room = 1.0
	_foley = 1.0
	mode = "idle"


func pause(on: bool) -> void:
	for p in _pool:
		p.stream_paused = on
	_vo.stream_paused = on
	for id: String in _loops:
		(_loops[id]["p"] as AudioStreamPlayer).stream_paused = on


func stop() -> void:
	reset()


# --- clips and synthesis -----------------------------------------------------------------------------

func _clip(key: String) -> AudioStream:
	if _cache.has(key):
		return _cache[key]
	var path := DIR + key + ".mp3"
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	_cache[key] = s
	return s


## Plays `key` at gain `v` (linear) and speed `rate`, `wait` s from now, in the effects group unless
## `group` says "music" or "voice". Returns its length in s (0 when there is no such clip).
func play(key: String, v := 1.0, rate := 1.0, wait := 0.0, group := "fx") -> float:
	var s := _clip(key)
	if s == null:
		return 0.0
	if wait > 0.0:
		_later.append([_t + wait, func() -> void: play(key, v, rate, 0.0, group)])
		return s.get_length() / rate
	_fire(s, v, rate, group)
	return s.get_length() / rate


func _fire(s: AudioStream, v: float, rate: float, group: String) -> AudioStreamPlayer:
	if not is_inside_tree():
		return null
	var p: AudioStreamPlayer
	if group == "voice":
		p = _vo
	else:
		p = _pool[_next]
		for i in POOL:
			var c := _pool[(_next + i) % POOL]
			if not c.playing:
				p = c
				_next = (_next + i + 1) % POOL
				break
		if p == _pool[_next]:
			_next = (_next + 1) % POOL
		p.bus = &"Music" if group == "music" else &"Scene"
	var g := v * _gain(group)
	p.stream = s
	p.pitch_scale = clampf(rate, 0.05, 8.0)
	p.volume_db = linear_to_db(maxf(g, 1e-5))
	p.play()
	return p


## A group's level now: music under the score fader, "fx" the foley (faded under a line), "sfx" the
## effects bus itself (the finish and the card), the room its own.
func _gain(group: String) -> float:
	match group:
		"music":
			return mix.x * _score
		"voice":
			return mix.z
		"sfx":
			return mix.y
		"room":
			return mix.y * _room
	return mix.y * _foley


## A short tone (the original's `tone`): `f` sliding to `end` over 80 % of `d` s, a 5 ms attack and an
## exponential fall to silence at `d`.
func tone(f: float, d: float, v: float, wait := 0.0, end := -1.0, wave := "sine", group := "fx", attack := .005) -> void:
	end = f if end < 0.0 else end
	var key := "t%d|%d|%d|%s|%d" % [roundi(f), roundi(d * 1000.0), roundi(end), wave, roundi(attack * 1000.0)]
	if not _synth.has(key):
		_synth[key] = _make_tone(f, d, end, wave, attack)
	_synth_play(_synth[key], v, wait, group)


## Band-passed noise (the original's `hiss`) at `f` Hz, `d` s long.
func hiss(f: float, d: float, v: float, wait := 0.0, q := .65, group := "fx") -> void:
	var key := "h%d|%d|%d" % [roundi(f), roundi(d * 1000.0), roundi(q * 100.0)]
	if not _synth.has(key):
		_synth[key] = _make_hiss(f, d, q)
	_synth_play(_synth[key], v, wait, group)


func _synth_play(s: AudioStream, v: float, wait: float, group: String) -> void:
	if wait > 0.0:
		_later.append([_t + wait, func() -> void: _fire(s, v, 1.0, group)])
	else:
		_fire(s, v, 1.0, group)


static func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, clampi(roundi(samples[i] * 32767.0), -32768, 32767))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


static func _env(t: float, d: float, attack: float) -> float:
	if t < attack:
		return t / attack
	return pow(1e-5, (t - attack) / maxf(d - attack, 1e-3))


static func _make_tone(f: float, d: float, end: float, wave: String, attack: float) -> AudioStreamWAV:
	var n := int(ceil((d + .006) * RATE))
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / RATE
		var k := clampf(t / maxf(d * .8, 1e-4), 0.0, 1.0)
		var fr := f * pow(end / f, k)
		ph = fmod(ph + fr / RATE, 1.0)
		var s := sin(TAU * ph) if wave == "sine" else 1.0 - 4.0 * absf(ph - .5)
		out[i] = s * _env(t, d, attack)
	return _wav(out)


static func _make_hiss(f: float, d: float, q: float) -> AudioStreamWAV:
	var n := int(ceil(d * RATE))
	var out := PackedFloat32Array()
	out.resize(n)
	# RBJ band-pass, constant 0 dB peak.
	var w0 := TAU * minf(f, RATE * .45) / RATE
	var alpha := sin(w0) / (2.0 * q)
	var a0 := 1.0 + alpha
	var b0 := alpha / a0
	var b2 := -alpha / a0
	var a1 := -2.0 * cos(w0) / a0
	var a2 := (1.0 - alpha) / a0
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	var seed := 433
	for i in n:
		seed = seed * 16807 % 2147483647
		var x := float(seed) / 1073741824.0 - 1.0
		var y := b0 * x + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		var t := float(i) / RATE
		out[i] = y * _env(t, d, minf(d * .1, .015))
	return _wav(out)


## A looped clip faded to `v` at speed `rate` (the original's `loop`), in the effects or the room group.
func loop(id: String, key: String, v: float, rate: float, group := "fx") -> void:
	var a: Dictionary = _loops.get(id, {})
	if not a.is_empty() and str(a["key"]) != key:
		(a["p"] as AudioStreamPlayer).queue_free()
		_loops.erase(id)
		a = {}
	if a.is_empty():
		if v <= .0001:
			return
		var src := _clip(key)
		if src == null:
			return
		var s: AudioStream = src.duplicate()
		if s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = true
		var p := AudioStreamPlayer.new()
		p.bus = &"Music" if group == "music" else &"Scene"
		p.stream = s
		p.volume_db = -80.0
		add_child(p)
		p.play(_rng.randf() * maxf(0.0, s.get_length() - .1))
		a = {"p": p, "key": key, "g": 0.0}
		_loops[id] = a
	var g := v * _gain(group)
	a["g"] = float(a["g"]) + (g - float(a["g"])) * .35
	var pl: AudioStreamPlayer = a["p"]
	pl.volume_db = linear_to_db(maxf(float(a["g"]), 1e-5))
	pl.pitch_scale = clampf(pl.pitch_scale + (rate - pl.pitch_scale) * .35, .05, 8.0)


# --- the voice ----------------------------------------------------------------------------------------

func _cap() -> int:
	return 5 if _seen.has(17) else 3


## HR's or a rider's line `no` (1..34; the original's `say`).
func say(no: int, r: RefCounted, priority := false) -> void:
	if no < 1 or no > _text.size():
		return
	var line: Dictionary = _text[no - 1]
	var rider := str(line.get("speaker", "")) == "rider"
	var who: String = ROLES[r.id] if rider else str(line.get("speaker", "hr"))
	var key := "vo_%02d" % no + ("_" + who if rider else "")
	if _seen.has(no):
		return
	if not priority and (_lines >= _cap() or _clock - _last < 8.0 or _t < _ends or mode == "review"):
		return
	if not priority or no == 17:
		_last = _clock
		_lines += 1
	_seen[no] = true
	var dt := play(key, 1.0, 1.19 if no == 2 else 1.0, 0.0, "voice")
	if dt <= 0.0:
		dt = maxf(1.6, str(line.get("text", "")).length() * .06)
	_ends = _t + dt
	var name := "HR · Elaine Park" if who == "hr" else str(_names.get(who, who))
	if caption.is_valid():
		caption.call(Lang.pick(str(line.get("pl", line.get("text", ""))), str(line.get("text", ""))), name, maxf(1.8, dt + .25))
	if no == 17:
		_duck = _ends + .53
		play("chair.squeak", .34, .94, dt + .19)


func _say_later(no: int, r: RefCounted, wait := .3) -> void:
	if _delay.is_empty():
		_delay = [no, r, _clock + wait]


## A colleague's desk line (the original's `desk`): one each a race, only in a gap.
func desk(key: String) -> void:
	var texts := {"unsaved": [Words.w("i_didn_t_save_that"), "Trading"],
		"matcha": [Lang.pick("Moja matcha!", "Not my matcha!"), "Trading"],
		"recording": [Lang.pick("Denis! Nagrywasz to?!", "Denis! Are you filming this?!"), "Trading"],
		"vertical": [Lang.pick("W pionie.", "In portrait."), "Denis"],
		"work": [Words.w("look_busy_look_busy_look_busy"), "Risk"]}
	if _lines + 1 > _cap() or _seen.has(key) or _t < _ends or (key != "vertical" and _clock - _last < 5.4):
		return
	var dt := play("crew." + key, .98, 1.0, 0.0, "voice")
	if dt <= 0.0:
		return
	_lines += 1
	_seen[key] = true
	_last = _clock
	_ends = _t + dt + .18
	_duck = _ends
	if caption.is_valid() and texts.has(key):
		caption.call(str(texts[key][0]), str(texts[key][1]), maxf(1.38, dt + .12))


# --- events --------------------------------------------------------------------------------------------

## One race event (race.gd `events`, plus the view's count, go and verdict) as the original sounds it.
func event(e: Dictionary, race: RefCounted) -> void:
	var type := str(e.get("type", ""))
	var slot := int(e.get("slot", 0))
	if race == null or slot < 0 or slot >= race.riders.size():
		return
	var r: RefCounted = race.riders[slot]
	var me: RefCounted = race.riders[0]
	var mine := slot == 0
	var ds := 0.0 if mine else float(race.track.diff(r.s, me.s))
	var x: float = 0.0 if mine else r.x - me.x
	if not mine and absf(ds) > 13.0:
		return
	if mode == "review" and not type in ["count", "go", "verdict", "ui"]:
		return
	var v := 1.0 if mine else .42 / (1.0 + .2 * Vector2(ds, x).length())
	var wobble := .93 + _rng.randf() * .15
	if type == "bump" and int(e.get("hit", -1)) == r.slot and float(e.get("closing", 0.0)) > 1.3 and absf(ds) < 9.0:
		pass  # the colleagues' own impact lines are not in the offline bank
	if mine:
		if type == "circle":
			_ring(1175.0, .086, v)
			_ring(1760.0, .053, v, .08)
			tone(88.0, .28, .22, 0.0, 38.0)
	var crowd := ["step", "kick", "spin", "land", "paper", "coffee", "bump", "use", "pass", "busy", "snag", "flip", "shove", "perfect"]
	if not mine and not type in crowd:
		return
	if type == "flip" or (type == "shove" and str(e.get("kind", "")) == "desk"):
		desk("unsaved")
	if mine and type == "pay":
		_ring([0.0, 523.0, 659.0, 784.0][clampi(int(e.get("chain", 1)), 0, 3)], .047, v)
		play("ui.select", .37 * v, 1.0 + .12 * int(e.get("chain", 1)))
		return
	if mine and type == "tow":
		_ring(845.0, .086, v)
		_ring(1240.0, .06, v, .072)
		return
	match type:
		"count":
			mode = "count"
			if int(e.get("n", 0)) == 3:
				say(1, r, true)
			if play("grid.tick", .65) <= 0.0:
				_tap(310.0, .08, v)
			tone(493.88, .18, .044)
		"go":
			mode = "race"
			_start = _t
			if play("grid.go", .85) <= 0.0:
				_ring(659.0, .16, v)
			_tap(100.0, .22, v)
		"step":
			if not mine and (absf(ds) > 5.0 or _t - _crowd_step < .11):
				return
			if not mine:
				_crowd_step = _t
			var carpet: bool = r.surface == "carpet"
			var key := "foot.carpet" if carpet else ("foot.push" if r.kick else "foot.heel")
			if play(key, (.21 if carpet else .255) * v, wobble * (1.13 if r.kick else 1.0)) <= 0.0:
				hiss(550.0 if carpet else 1200.0, .16, .09 * v)
			tone((129.0 if r.kick else 167.0) * wobble, .106, .10 * v, 0.0, 66.0)
		"kick", "drift":
			play("chair.turn" if type == "kick" else "chair.leather", .61 * v, wobble)
			play("wardrobe.badge", .35 * v, wobble, .18)
		"boost":
			var seq := int(e.get("seq", 0))
			if seq > 0 and int(_bursts.get(r.slot, 0)) >= seq:
				return
			_bursts[r.slot] = seq
			var cause := str(e.get("cause", ""))
			if mine:
				tone(138.0, .19, .28, 0.0, 39.0)
				tone(1550.0, .09, .059, 0.0, 730.0, "triangle")
			if cause == "nitro" or cause == "double":
				_drop = _t + .18
			if cause == "nitro":
				hiss(2700.0, 1.05, .21 * v)
				tone(80.0, .71, .22 * v, 0.0, 185.0, "triangle")
				_ring(980.0, .092, v, .03)
			play("drift.release", .66 * v, wobble)
			tone(210.0, .44, .038, 0.0, 550.0)
			if r.id == 7 and cause == "drift":
				_say_later(33, r, .15)
		"stage1", "stage2":
			var top := type == "stage2"
			play("drift.ready" if top else "grid.tick", (.72 if top else .51) * v, 1.0 if top else 1.23)
			tone(1318.0 if top else 880.0, .2 if top else .105, .061)
			_duck = maxf(_duck, _t + .18)
		"perfect":
			play("office.gasp", .21 * v, 1.21, .28)
		"snag":
			_tap(193.0, .23, v)
			play("chair.wobble", .47 * v, 1.25)
			play("foot.heel", .77 * v, .88, .094)
		"flip", "shove":
			var hard := type == "flip"
			play("impact.chair" if str(e.get("kind", "")) == "chair" else "impact.desk",
					(.83 if hard else .21 + .39 * float(e.get("power", 0.0))) * v, .74 if hard else 1.1)
			if hard:
				play("wardrobe.badge", .4 * v, 1.34, .08)
				play("impact.cup", .57 * v, .96, .29)
				_tap(79.0, .27, v, .42)
				if _t > _incident:
					_incident = _t + 2.2
					_duck = maxf(_duck, _t + .42)
					play("office.gasp", .52 * v, 1.08, .54)
					for i in 6:
						play("ui.select", .14 * v, .78 + i * .06, .84 + i * .089)
		"bump":
			if _t - _bump < .085:
				return
			_bump = _t
			var other := int(e.get("other", -1))
			play("impact.desk" if other < 0 else "impact.chair", .84 * v, wobble)
			_tap(143.0, .26, v)
			if mine and r.id == 7:
				_say_later(34, r, .15)
			if other < 0 and mine:
				hiss(180.0, .2, .11)
			if mine and other >= 0:
				_contacts = _contacts.filter(func(h: Array) -> bool: return float(h[1]) > _t - .97)
				for h: Array in _contacts:
					if int(h[0]) != other and r.v > 5.0:
						_say_later(7, r, .35)
						break
				_contacts.append([other, _t])
		"spin":
			play("chair.wobble", .95 * v, wobble)
			_tap(94.0, .36, v)
			play("office.gasp", .55 * v, 1.0, .1)
			play("chair.squeak", .46 * v, wobble, .16)
			if mine:
				_say_later(5, r, .85)
		"save":
			if r.id == 2 or r.id == 5:
				_say_later(22 if r.id == 2 else 29, r, .15)
		"near":
			hiss(700.0, .28, .13)
			if mine:
				_say_later(4, r, .15)
		"paper":
			play("impact.paper", v, wobble)
			_tap(90.0, .18, v)
			if mine:
				_say_later(30 if r.id == 5 else 6, r, .4)
		"coffee":
			play("impact.cup", .79 * v, wobble)
		"jump":
			hiss(360.0, .44, .10)
		"land":
			_tap(166.0, .25, v)
			play("impact.chair", .34 * v, .72)
		"door":
			_tap(100.0, .35, v)
			play("impact.glass", v)
			if mine:
				_say_later(27 if r.id == 4 else 5, r, .3)
		"shortcut":
			play("office.door", .88 * v)
			_ring(988.0, .085, v)
		"inspect":
			play("inspection.warning", 1.25 * v)
			_inspection = _t + 2.6
		"caught":
			play("inspection.caught", v)
			_tap(450.0, .18, v)
			if mine:
				_say_later(8, r, .46)
		"busy":
			if mine:
				play("inspection.phone", .72)
				_say_later(18, r, .28)
		"pickup":
			play("pickup.tray", .9 * v)
			_ring(880.0, .091, v)
			_ring(1318.0, .068, v, .07)
		"use":
			var item := clampi(int(e.get("item", 0)), 0, ACTIONS.size() - 1)
			play(ACTIONS[item], .93 * v, wobble)
			if item == 1:
				hiss(2500.0, .52, .09 * v)
			else:
				_tap([332.0, 270.0, 330.0, 160.0, 262.0, 535.0, 692.0, 412.0, 721.0][item], .14, v)
		"warning":
			_ring(622.0, .11, v)
			_ring(494.0, .105, v, .17)
		"hit":
			play("impact.paper" if int(e.get("item", 0)) == 1 else "impact.cup", .85 * v)
			_tap(120.0, .19, v)
		"block":
			play("item.out_of_office", v)
			_ring(1046.0, .1, v)
		"lock":
			_ring(988.0, .055, v)
			_ring(1175.0, .055, v, .09)
		"miss":
			tone(233.0, .26, .064, 0.0, 180.0)
		"pass":
			if not mine:
				return
			hiss(640.0, .42, .13)
			if r.lap == 3:
				play("inspection.caught", .38, 1.05)
			if bool(e.get("kick", false)) and r.spin <= 0.0 and not _seen.has(17) and _lines < 4:
				_delay.clear()
				say(17, r, true)
			elif r.id == 0 and r.rank == 1:
				_say_later(24, r, .15)
			elif r.id == 1 and bool(e.get("wide", false)):
				_say_later(20, r, .15)
		"lap":
			_ring(784.0, .12, v)
			_ring(1175.0, .12, v, .17)
			if int(e.get("lap", 0)) == 3:
				_say_later(10, r, .25)
		"recover":
			play("chair.recover", .95 * v)
			hiss(880.0, .45, .12)
		"finish":
			if not mine:
				return
			mode = "review"
			_delay.clear()
			_vo.stop()
			_score = 0.0
			_room = 0.0
			_foley = 0.0
			for id: String in _loops:
				(_loops[id]["p"] as AudioStreamPlayer).volume_db = -80.0
			play("finish.cross", .57, 1.5, 0.0, "sfx")
			tone(523.0, .52, .08, 0.0, -1.0, "sine", "sfx")
			tone(659.0, .54, .07, .05, -1.0, "sine", "sfx")
		"verdict":
			mode = "review"
			play("ui.review", .32, 1.14, 3.8, "sfx")
			var rk: int = r.rank
			say(11 if rk == 1 else (12 if rk == 2 else (13 if rk == 8 else 14)), r, true)
			for i: int in [53, 57, 60, 64, 67]:
				tone(_pitch(i), 2.3, .047, maxf(0.0, _ends - _t) + .32, -1.0, "sine", "sfx")
		"ui":
			play("ui.select", .35)


func _tap(f: float, g: float, v: float, wait := 0.0) -> void:
	tone(f, .2, g * v, wait, f * .55)
	hiss(2300.0, .09, g * 1.1 * v, wait)


func _ring(f: float, g: float, v: float, wait := 0.0) -> void:
	tone(f, .85, g * v, wait)
	tone(f * 2.013, .32, g * v * .42, wait)


static func _pitch(n: float) -> float:
	return 440.0 * pow(2.0, (n - 69.0) / 12.0)


# --- every frame ---------------------------------------------------------------------------------------

## The room, the casters, the rivals and the music, from the race now (the original's `update`).
func update(race: RefCounted, dt: float) -> void:
	_t += dt
	var due: Array = []
	for l: Array in _later:
		if float(l[0]) <= _t:
			due.append(l)
	for l: Array in due:
		_later.erase(l)
		(l[1] as Callable).call()
	if race == null or race.riders.is_empty() or mode == "review" or mode == "idle":
		return
	var r: RefCounted = race.riders[0]
	_clock = race.time
	if not _delay.is_empty() and _clock >= float(_delay[2]):
		var d := _delay
		_delay = []
		say(int(d[0]), d[1])
	var s: float = race.track.wrap_s(r.s)
	var z := _zone(s)
	var speed := clampf(absf(r.v) / 30.0, 0.0, 1.0)
	var quiet := _t < _ends or _t < _duck or _t < _inspection
	_score += ((.045 if r.busy else (.14 if _t < _drop else (.47 if quiet else 1.05))) - _score) * minf(1.0, dt / .056)
	_foley += ((.52 if _t < _ends else 1.0) - _foley) * minf(1.0, dt / .06)
	_room += ((.3 if quiet else .9) - _room) * minf(1.0, dt / .08)
	if int(_prev.get("z", -1)) != z:
		if z == 2:
			play("office.printer", .75 if r.lap > 1 else .45, .89 if r.lap > 1 else 1.0)
		if z == 4:
			tone(1244.0, .176, .045)
		if z == 1:
			tone(440.0, .27, .029, .3)
			tone(480.0, .27, .03, .3)
		if z == 3:
			hiss(3400.0, 1.2, .063)
		_prev["z"] = z
	loop("room", BEDS[z], .18, .985, "room")
	if mode != "race":
		_music(r, false)
		return
	var key := "roll.wet" if r.wet > 0.0 else ("roll.carpet" if r.surface == "carpet" else ("roll.walnut" if r.surface == "wood" else "roll.marble"))
	var rough := .42 if r.surface == "carpet" else 1.0
	loop("road", key, speed * .24 * rough * (.18 if r.y > .22 else 1.0), .64 + speed * .66)
	loop("wind", "wardrobe.tie", speed * speed * .10, .79 + speed * .45)
	loop("slide", "drift.slide", (.105 + .16 * r.charge) * speed if r.drifting else 0.0, .86 + .53 * r.charge)
	loop("bearing", "roll.marble", .052 * speed * speed * rough * (.1 if r.y > .03 else 1.0), 1.51 + speed * .33 + absf(r.lean) * .22)
	loop("swivel", "chair.turn", speed * minf(.13, absf(r.slip_angle) * .24), 1.1 + r.charge * .6)
	loop("desk", "room.trading", .105 * (r.lap * .21 + .4) if z == 1 else 0.0, 1.08, "room")
	if speed > .74 and _t > float(_prev.get("whine", 0.0)):
		_prev["whine"] = _t + .094
		tone(860.0 * speed, .15, .062 * (speed - .74), 0.0, 1180.0 * speed, "triangle")
	if r.brake and not bool(_prev.get("brake", false)):
		play("foot.brake", .56, 1.04)
	_prev["brake"] = r.brake
	if r.busy and not bool(_prev.get("busy", false)):
		play("inspection.phone", .56)
	_prev["busy"] = r.busy
	var pack := 0
	for i in range(1, race.riders.size()):
		var a: RefCounted = race.riders[i]
		var ds: float = race.track.diff(a.s, r.s)
		var d := Vector2(a.x - r.x, ds).length()
		if d < 9.0:
			pack += 1
		var back := ds < 0.0
		var vel := clampf(absf(a.v) / 13.0, 0.0, 1.0)
		var vv := vel * pow(clampf(1.0 - d / 14.0, 0.0, 1.0), 2.0) * (.145 if back else .11)
		loop("rival%d" % a.id, "roll.carpet" if a.surface == "carpet" else ("roll.walnut" if back else "roll.marble"), vv, .71 + vel * .48 + a.id * .023)
	_music(r, pack >= 2)


## The station's record looped with the bass on the beat (the original's `musicTick`, records only).
func _music(r: RefCounted, pack: bool) -> void:
	if mode == "count":
		return
	var track: String = STATIONS[clampi(radio, 0, 2)]
	var step: float = 15.0 / float(BPM[clampi(radio, 0, 2)])
	loop("record", track, .77 if radio < 2 else .94, 1.0, "music")
	if _start < 0.0:
		_start = _t
	var beat := int(floor((_t - _start) / step))
	if beat < _next_bass:
		return
	_next_bass = beat + 1
	var i := beat % 16
	var bar := (beat / 16) % 24
	var bass := [33, 33, 40, 36, 33, 38, 31, 35]
	if bar < 12 or bar >= 16 or r.lap == 3:
		if i in [0, 3, 6, 8, 11, 14]:
			var n: float = bass[(i >> 1) % 8] + (2 if radio > 0 else 0)
			tone(_pitch(n), step * 1.65, .18 if r.lap == 3 else .11, 0.0, -1.0, "triangle", "music")
		if r.lap == 3 and i % 4 == 0:
			tone(148.0, .17, .19, 0.0, 48.0, "sine", "music")
		if pack and i in [3, 10, 15]:
			play("ui.select", .35, 1.3, 0.0, "music")
	elif i == 14:
		hiss(5500.0, .16, .08, 0.0, .7, "music")


static func _zone(s: float) -> int:
	if s < 55.0 or s >= 365.0:
		return 0
	if s < 132.0:
		return 1
	if s < 182.0:
		return 2
	if s < 218.0:
		return 3
	if s < 270.0:
		return 4
	return 5
