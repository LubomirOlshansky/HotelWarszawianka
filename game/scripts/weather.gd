extends Node
## Weather, separate from the time of day: Clear or Rain (RAIN button, O, --weather=).
## Rain sets in and clears over a few seconds; the streets get wet as it starts and
## dry more slowly after it stops. Two numbers drive everything:
##   amount  0..1, how hard it rains: the streaks in the post pass, the rain bed, the
##           overcast light (time_of_day.gd set_weather)
##   wet     0..1, how wet the streets are: the shader global `wetness` (darker asphalt,
##           sheen, puddles with ripples, the lights' reflections in post.gdshader),
##           less grip (car.gd), the tyres' hiss (sfx.gd)
## Random showers (F 2026-12-05, plan /mnt/project-files/rain-showers/plan.md): the setting
## Pogoda · Weather has three modes, Zmienna · Showers (the default: a short shower now and
## then), Sucho · Dry, Deszcz · Rain and Mżawka · Drizzle (steady light rain, for videos too). A
## shower is only an envelope on `amount`, the way a Warsaw shower goes (F 2026-12-10: "it starts
## heavy, then light, and ends"): it sets in hard within seconds (onset), pours a while with a slow
## wobble (heavy), eases off (ease) into a long drizzle (light), and stops (fade); the streets stay
## wet through the drizzle and a while after. It never starts while anything the player took is on (`hold`, activities.gd
## busy()), and one that is on fades out when something starts. Test runs never schedule one
## (dev_flags.gd `showers_auto`), so they repeat; --showers=now|on|off|fast:N, --showers-log.
## `state` stays the is-it-raining flag the rest of the game reads (Łuber, umbrellas, analytics),
## with a margin so a light shower's wobble does not flicker it.

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

signal changed(state: int)

enum { CLEAR, RAIN }
const NAMES := ["Clear", "Rain"]
## The setting's modes (settings_panel.gd WEATHER, settings.gd `weather`).
enum { M_CHANGEABLE, M_CLEAR, M_RAIN, M_DRIZZLE }
## Drizzle's steady amount (light rain: few, thin streaks; the streets still fully wet).
const DRIZZLE := 0.25
## Seconds for the rain to start or stop; the streets dry three times slower.
const BLEND := 4.0
## A shower's phases.
enum { IDLE, ONSET, HEAVY, EASE, LIGHT, FADE }
const PHASE_NAMES := ["idle", "onset", "heavy", "ease", "light", "fade"]
## Seconds (ranges): the first shower of a drive, then the gaps between them. About one shower
## of 3-4 min in every 15-24 min: rain on screen ~15 % of the time.
const FIRST := Vector2(240.0, 480.0)
const GAP := Vector2(720.0, 1200.0)
## After a hold (an activity) ends with a shower due, it waits a little more.
const AFTER_HOLD := Vector2(20.0, 45.0)
const ONSET_S := Vector2(6.0, 10.0)
const HEAVY_S := Vector2(30.0, 50.0)
const EASE_S := Vector2(25.0, 40.0)
const LIGHT_S := Vector2(70.0, 110.0)
const FADE_S := Vector2(20.0, 35.0)
## How hard it pours at first: three showers in four are steady (0.6-0.8), one a downpour (0.85-1).
const PEAK := Vector2(0.6, 0.8)
const DOWNPOUR := Vector2(0.85, 1.0)
const DOWNPOUR_SHARE := 0.25
## The drizzle after it: this share of the peak, never under LIGHT_MIN (it stays rain).
const LIGHT_SHARE := 0.3
const LIGHT_MIN := 0.18
## The heavy part's wobble: amplitude and period (s); the drizzle wobbles a third as much.
const WOBBLE := 0.08
const WOBBLE_PERIOD := 25.0
## The streets stay at least this wet while it rains at all (heavy, ease, light).
const WET_RAINING := 0.9
## `state` turns Rain above RAIN_ON and back to Clear under RAIN_OFF.
const RAIN_ON := 0.15
const RAIN_OFF := 0.08
## In a shower the streets wet in about this many seconds and dry in this many after it.
const WET_IN := 12.0
const DRY_OUT := 90.0
## Back from the background after this long: a shower that was on is over and the streets dry.
const AWAY := 120.0
## What a change must reach before the look is re-applied (time_of_day.gd's apply is not cheap).
const STEP := 0.01

var state := CLEAR
var mode := M_CLEAR
var amount := 0.0
var wet := 0.0
## The wetness last sent to the shaders, for effects that skip their draw until it fades in.
var shader_wetness := 0.0
## Quality: how many streaks (1 = all).
var density := 1.0
## The mist's strength: 0 off (the game's default: F 2026-12-11 "not sure about the game yet, for
## reels"), set by DEV Mgła · Mist (MIST_LEVELS, session only) or --fog=. Thickest in the rain, a
## little thinner on a dry night (Warsaw's autumn fog).
var fog := 0.0
## DEV Mgła · Mist steps: off, light, medium, thick.
const MIST_LEVELS := [0.0, 0.5, 1.0, 1.6]
## The quality tier allows the mist (Tiers "mist": off at Low, whose weak GPUs pay most per pixel).
var mist := true
var tod: Node
var post: ShaderMaterial
## Showers: true when random showers are scheduled (Changeable, in a normal launch or --showers=on).
var showers := false
## Something the player took is on (activities.gd busy): no shower starts, one that is on fades.
var hold: Callable = func() -> bool: return false
## Promo Mode's rain (promo_mode.gd RAIN, session only): -1 off (the setting's mode runs),
## PROMO_DRY dry, otherwise wet streets and rain at exactly this amount (0: wet, none falling).
var promo := -1.0
const PROMO_DRY := -2.0
## Time runs this many times faster (--showers=fast:N, checks).
var speed := 1.0
var log_on := false
var phase := IDLE
var peak := 0.0
## Seconds until the next shower may start (counts down outside showers).
var gap := 0.0
var rng := RandomNumberGenerator.new()
var _settings: RefCounted
var _pt := 0.0
var _plen := 0.0
var _from := 0.0
var _held := false
var _applied := Vector2(-1.0, -1.0)
## Lamp dash noise advances with rain, so changing rain never shifts the current pattern.
var _streak_phase := 0.0
var _away_at := -1
## Reel takes hold both values even if the player changes the weather.
var _wet_held := false
## `drift`'s state: the streaks' shift and the focus it last moved with.
var _shift := Vector2.ZERO
var _shift_focus := Vector3.INF


## The rain streaks' drift in image pixels (post.gdshader `rain_shift`), moved by how far the view's
## focus went this frame, seen on screen. It used to be the absolute focus times the zoom: any zoom
## or turn (the camera easing in as the car stops) multiplied a kilometre-sized number and sent the
## rain racing across the screen (F 2026-12-10: "when the car stops the rain behaves strangely").
static func rain_step(shift: Vector2, prev_focus: Vector3, focus: Vector3, basis: Basis, px: float) -> Vector2:
	if not prev_focus.is_finite():
		return shift
	var d := focus - prev_focus
	if d.length() > 200.0:
		return shift  # a jump (a teleport, a new start): no streak flies across the screen
	return shift + Vector2(d.dot(basis.x), -d.dot(basis.y)) * px


## One frame of the drift for main.gd's post pass: follows the focus (also while dry, so the
## first rainy frame does not jump).
func drift(focus: Vector3, basis: Basis, px: float) -> Vector2:
	_shift = rain_step(_shift, _shift_focus, focus, basis, px)
	_shift_focus = focus
	return _shift


static func parse(text: String) -> int:
	return RAIN if text.to_lower() in ["rain", "wet", "deszcz", "1"] else CLEAR


## main.gd at the start: --wet-hold pins both values, otherwise use the saved or forced mode.
## Test runs only get random showers with --showers (`now,fast:6` together too).
func setup(flags: RefCounted, settings: RefCounted, busy: Callable) -> void:
	_settings = settings
	hold = busy
	var f: Variant = flags.get("fog")
	if f is float and f >= 0.0:
		fog = clampf(f, 0.0, 2.0)
	RenderingServer.global_shader_parameter_set(&"wet_streak_phase", _streak_phase)
	var pinned: Vector2 = flags.get("wet_hold")
	_wet_held = pinned != Vector2.INF
	if _wet_held:
		amount = pinned.x
		wet = pinned.y
		state = RAIN if amount > RAIN_ON else CLEAR
		mode = M_RAIN if amount > 0.5 else (M_DRIZZLE if state == RAIN else M_CLEAR)
		showers = false
		phase = IDLE
		_apply()
		changed.emit(state)
		return
	log_on = bool(flags.get("showers_log"))
	var how := str(flags.get("showers_flag"))
	var now := false
	for part in how.split(","):
		if part.begins_with("fast:"):
			speed = maxf(1.0, float(part.trim_prefix("fast:")))
		now = now or part == "now"
	how = "on" if how != "" and how != "off" else how
	var m: int = clampi(int(settings.get("weather")), 0, 3) if settings != null else M_CHANGEABLE
	if bool(flags.get("weather_forced")):
		m = M_RAIN if int(flags.get("start_weather")) == RAIN else M_CLEAR
		if flags.get("start_drizzle") == true:
			m = M_DRIZZLE
	elif how == "off" or (how == "" and not bool(flags.get("showers_auto"))):
		m = M_CLEAR if m == M_CHANGEABLE else m
	elif how != "":
		m = M_CHANGEABLE
	rng.seed = 2026 if speed > 1.0 else int(Time.get_ticks_usec())
	_set_mode(m, true)
	if now:
		gap = 0.0


## The settings row (main.gd `_on_setting`): 0 Changeable, 1 Clear, 2 Rain, 3 Drizzle; kept.
func set_mode(m: int) -> void:
	if _wet_held:
		return
	promo = -1.0
	_set_mode(clampi(m, 0, 3), false)
	if _settings != null:
		_settings.set("weather", mode)


func _set_mode(m: int, instant: bool) -> void:
	mode = m
	showers = mode == M_CHANGEABLE
	if showers:
		# from a forced rain: let it play out as a shower's fade
		if amount > 0.0:
			_start_phase(FADE, _range(FADE_S))
			_from = amount
		else:
			phase = IDLE
		gap = _range(FIRST)
		_log("changeable, first shower in %.0f s" % gap)
		_apply()
		changed.emit(state)
	else:
		phase = IDLE
		set_state(RAIN if mode in [M_RAIN, M_DRIZZLE] else CLEAR, instant)


func set_state(s: int, instant := false) -> void:
	if _wet_held:
		return
	state = s % NAMES.size()
	if instant:
		amount = _target()
		wet = 1.0 if state == RAIN else 0.0
	_apply()
	changed.emit(state)


## Promo Mode's RAIN (`promo`): the rain held at one amount with no showers; -1 gives the
## setting's mode back (Changeable starts its showers again).
func set_promo(level: float) -> void:
	if _wet_held:
		return
	promo = level
	if level == -1.0:
		_set_mode(mode, false)
		return
	showers = false
	phase = IDLE
	set_state(CLEAR if level == PROMO_DRY else RAIN)


## Key O: Clear <-> Rain, forced (no showers) as before.
func toggle() -> void:
	if _wet_held:
		return
	promo = -1.0
	mode = M_CLEAR if state == RAIN else M_RAIN
	showers = false
	phase = IDLE
	set_state(RAIN if mode == M_RAIN else CLEAR)


func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_frame(minf(dt, 0.25))
	var rain := _applied.x
	if rain > 0.0:
		_streak_phase += 0.3 * rain * dt
		RenderingServer.global_shader_parameter_set(&"wet_streak_phase", _streak_phase)
	spent_usec += Time.get_ticks_usec() - t0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_away_at = Time.get_ticks_msec()
	elif what == NOTIFICATION_APPLICATION_RESUMED and _away_at >= 0:
		var away := (Time.get_ticks_msec() - _away_at) / 1000.0
		_away_at = -1
		if showers and away > AWAY and (phase != IDLE or wet > 0.0):
			phase = IDLE
			amount = 0.0
			wet = 0.0
			gap = _range(GAP)
			_flip()
			_apply()
			_log("back after %.0f s: dry, next in %.0f s" % [away, gap])


func _frame(dt: float) -> void:
	if _wet_held:
		return
	if showers:
		_shower(dt * speed)
		return
	var target := _target()
	var wet_to := 1.0 if state == RAIN else 0.0
	if amount == target and wet == wet_to:
		return
	amount = move_toward(amount, target, dt / BLEND)
	wet = move_toward(wet, wet_to, dt / (BLEND * (1.0 if wet_to > wet else 3.0)))
	_apply()


## The forced modes' amount: Rain pours, Drizzle drizzles, Clear none.
func _target() -> float:
	if state != RAIN:
		return 0.0
	if promo >= 0.0:
		return promo
	return DRIZZLE if mode == M_DRIZZLE else 1.0


## One step of the shower scheduler and its envelope (`dt` already scaled by `speed`).
func _shower(dt: float) -> void:
	var held := bool(hold.call())
	if phase == IDLE:
		if gap > 0.0:
			gap -= dt
		elif not held:
			if _held:
				# the activity just ended with a shower due: a short breath first
				gap = _range(AFTER_HOLD)
			else:
				_begin()
	else:
		_pt += dt
		if held and phase != FADE:
			_from = amount
			_start_phase(FADE, _range(FADE_S))
			_log("an activity started: fading")
		var k := clampf(_pt / maxf(_plen, 0.001), 0.0, 1.0)
		var s := k * k * (3.0 - 2.0 * k)
		match phase:
			ONSET:
				amount = peak * s
			HEAVY:
				amount = clampf(peak + WOBBLE * sin(TAU * _pt / WOBBLE_PERIOD) * minf(1.0, _pt / 5.0), 0.05, 1.0)
			EASE:
				amount = lerpf(_from, _light(), s)
			LIGHT:
				amount = clampf(_light() + WOBBLE / 3.0 * sin(TAU * _pt / WOBBLE_PERIOD) * minf(1.0, _pt / 5.0), 0.05, 1.0)
			FADE:
				amount = lerpf(_from, 0.0, s)
		if k >= 1.0:
			match phase:
				ONSET:
					_start_phase(HEAVY, _range(HEAVY_S))
				HEAVY:
					_from = amount
					_start_phase(EASE, _range(EASE_S))
				EASE:
					_start_phase(LIGHT, _range(LIGHT_S))
				LIGHT:
					_from = amount
					_start_phase(FADE, _range(FADE_S))
				FADE:
					amount = 0.0
					phase = IDLE
					gap = _range(GAP)
					_log("over, next in %.0f s" % gap)
	_held = held
	# the streets follow the rain, stay wet through its drizzle and dry slowly after it
	var wet_to := minf(1.0, amount * 1.8)
	if phase in [HEAVY, EASE, LIGHT]:
		wet_to = maxf(wet_to, WET_RAINING)
	wet = move_toward(wet, wet_to, dt / (WET_IN if wet_to > wet else DRY_OUT))
	_flip()
	_apply()


func _begin() -> void:
	peak = _range(DOWNPOUR if rng.randf() < DOWNPOUR_SHARE else PEAK)
	_start_phase(ONSET, _range(ONSET_S))
	_log("start, peak %.2f" % peak)


## The drizzle a shower eases into.
func _light() -> float:
	return maxf(peak * LIGHT_SHARE, LIGHT_MIN)


func _start_phase(p: int, length: float) -> void:
	phase = p
	_pt = 0.0
	_plen = length
	_log("%s %.0f s" % [PHASE_NAMES[p], length])


## `state` with its margin: Rain above RAIN_ON, Clear under RAIN_OFF.
func _flip() -> void:
	var s := state
	if state == CLEAR and amount > RAIN_ON:
		s = RAIN
	elif state == RAIN and amount < RAIN_OFF:
		s = CLEAR
	if s != state:
		state = s
		changed.emit(state)


func _range(r: Vector2) -> float:
	return rng.randf_range(r.x, r.y)


func _apply(force := false) -> void:
	var now := Vector2(amount, wet)
	# Astra bug hunt 2026-12-07 D13: a component already at an end doesn't force drying updates.
	var rain_changed := now.x != _applied.x
	var rain_end := rain_changed and (now.x == 0.0 or now.x == 1.0)
	var wet_end := now.y != _applied.y and (now.y == 0.0 or now.y == 1.0)
	if not force and not rain_end and not wet_end \
			and absf(now.x - _applied.x) < STEP and absf(now.y - _applied.y) < STEP:
		return
	_applied = now
	shader_wetness = wet
	RenderingServer.global_shader_parameter_set("wetness", shader_wetness)
	RenderingServer.global_shader_parameter_set("rain", amount)
	if post != null:
		# a light shower still shows its streaks (their density is a threshold, Low thins it further)
		post.set_shader_parameter("rain", pow(amount, 0.8) * density)
		# the mist is thickest in the rain (a drizzle already full), 70 % on a dry day or night
		post.set_shader_parameter("fog", (fog if mist else 0.0) * lerpf(0.7, 1.0, smoothstep(0.03, 0.3, amount)))
	if rain_changed and tod != null:
		tod.set_weather(amount)


## DEV Mgła · Mist: a step of MIST_LEVELS (0 off).
func set_mist(step: int) -> void:
	fog = MIST_LEVELS[clampi(step, 0, MIST_LEVELS.size() - 1)]
	_apply(true)


## The DEV row's step for the current strength (the nearest level; --fog= may sit between).
func mist_step() -> int:
	var best := 0
	for k in MIST_LEVELS.size():
		if absf(float(MIST_LEVELS[k]) - fog) < absf(float(MIST_LEVELS[best]) - fog):
			best = k
	return best


## Re-applies the current state (after the quality changed the streaks' density).
func refresh() -> void:
	_apply(true)


func _log(text: String) -> void:
	if log_on:
		print("showers: ", text)
