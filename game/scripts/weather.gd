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
## then), Sucho · Dry and Deszcz · Rain. A shower is only a slow envelope on `amount`: a few
## drops (onset), a build to its peak, a hold with a slow wobble, a fade; the streets stay wet a
## while after. It never starts while anything the player took is on (`hold`, activities.gd
## busy()), and one that is on fades out when something starts. Test runs never schedule one
## (dev_flags.gd `showers_auto`), so they repeat; --showers=now|on|off|fast:N, --showers-log.
## `state` stays the is-it-raining flag the rest of the game reads (Łuber, umbrellas, analytics),
## with a margin so a light shower's wobble does not flicker it.

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

signal changed(state: int)
## The season flipped (0 Lato, 1 Zima): places.gd hides the summer sets in Zima.
signal season_changed(season: int)
## The Christmas set came or went (`xmas`): map_builder.gd `show_xmas` shows or hides it.
signal xmas_changed(on: bool)

const Tiers := preload("res://scripts/tiers.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const WheelSpray := preload("res://scripts/wheel_spray.gd")
const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")

## The street rain lattice repeats in cell units, so the phase can wrap without a cut.
const LENS_RAIN_WRAP := 256.0
const LENS_RAIN_SPEED := 17.0
const LENS_RAIN_EASE := 9.0
const LENS_FALL := 6.55
const LENS_DRIFT := Vector2(4.0, 5.4)

enum { CLEAR, RAIN }
const NAMES := ["Clear", "Rain"]
## The setting's modes (settings_panel.gd WEATHER, settings.gd `weather`).
enum { M_CHANGEABLE, M_CLEAR, M_RAIN }
## Seconds for the rain to start or stop; the streets dry three times slower.
const BLEND := 4.0
## A shower's phases.
enum { IDLE, ONSET, BUILD, HOLD, FADE }
const PHASE_NAMES := ["idle", "onset", "build", "hold", "fade"]
## Seconds (ranges): the first shower of a drive, then the gaps between them. About one shower
## of 3-4 min in every 15-24 min: rain on screen ~15 % of the time.
const FIRST := Vector2(240.0, 480.0)
const GAP := Vector2(720.0, 1200.0)
## After a hold (an activity) ends with a shower due, it waits a little more.
const AFTER_HOLD := Vector2(20.0, 45.0)
const ONSET_S := Vector2(10.0, 16.0)
const BUILD_S := Vector2(30.0, 50.0)
const HOLD_S := Vector2(40.0, 90.0)
const FADE_S := Vector2(40.0, 60.0)
## How hard: three showers in four are steady (0.4-0.75), one is a downpour (0.8-1).
const PEAK := Vector2(0.4, 0.75)
const DOWNPOUR := Vector2(0.8, 1.0)
const DOWNPOUR_SHARE := 0.25
## The few drops the onset reaches (a share of the peak).
const ONSET_SHARE := 0.25
## The hold's wobble: amplitude and period (s).
const WOBBLE := 0.08
const WOBBLE_PERIOD := 25.0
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
## 0..1, how snowy the roads are (F 2026-12-11, the driving rethink): main.gd hands it to the car
## (grip, the tail swing), skids.gd's trail, traffic.gd and crash_scenes.gd. Set by --snow-road=X or
## the DEV row "Śnieg na drodze" (session only) until the snow look sets it with its cover.
var snow := 0.0
## The wetness last sent to the shaders, for effects that skip their draw until it fades in.
var shader_wetness := 0.0
var _set_shader_global := Callable(RenderingServer, &"global_shader_parameter_set")
## Quality: how many streaks (1 = all).
var density := 1.0
var tod: Node
var post: ShaderMaterial
var spray_world: Node3D
var _spray: WheelSpray
var _spray_cap := 0
var _rain_look := ""
var _film_splash := false
var _lens_rain := false
var _lens_shift := Vector2.ZERO
var _lens_flow := Vector3.ZERO
var _rain_shift := Vector2.ZERO
## Showers: true when random showers are scheduled (Changeable, in a normal launch or --showers=on).
var showers := false
## Something the player took is on (activities.gd busy): no shower starts, one that is on fades.
var hold: Callable = func() -> bool: return false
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
## A mission's own rain (`borrow`): held here, never saved, until `give_back` or the player's own choice.
var _lent := false
var _lent_wet := 0.0
var _own_state := CLEAR
## The wait for the next shower when the loan began (-1: one was falling), and what it goes on with after the hand-back.
var _own_gap := -1.0
var _gap_after := -1.0
## The filming rain (film_rain.gd, --film-rain) draws the drops itself: no streaks on the picture.
var film := false
## The season (Settings → GRA „Pora roku", F 2026-12-14, for testing; the seasons plan,
## docs/design/seasons-switch-plan.md, makes it follow the date later): Lato is today's city; Zima
## puts snow on roofs, pavements, parks and trees (shader global `snow_cover`), bares the trees
## (`tree_season`), lets snow fall in showers only (post.gdshader `snowfall`; a shower falls as snow, never
## as rain streaks over snow) and makes the road snowy for driving (`snow`). Kept in settings.season;
## --season=winter pins it for a run (shots), unsaved.
const SEASON_SUMMER := 0
const SEASON_WINTER := 1
## Winter's cover (0..1) and its dry snowfall: none (F 2026-12-20: a dry winter day is sunny with snow
## on the ground only; flakes under a bright sun looked wrong). Snow falls only in a shower, which
## already greys the light and softens the shadows (time_of_day.gd set_weather).
const WINTER_COVER := 0.8
const WINTER_FALL := 0.0
## tree_season in winter: autumn colour, all fallen, no blossom, snow caught on the twigs (w).
const WINTER_TREES := Vector4(1.0, 1.0, 0.0, 0.6)
var season := SEASON_SUMMER
## A snow job can borrow Zima without changing the player's setting or running down their shower clock.
var _season_lent := false
var _season_wet := 0.0
var _season_snow := 0.0
## The city's Christmas (the trees, the rink and the stalls, the light figures, the garlands on
## Krakowskie): the only place that says when it stands. Always in Zima; in Lato only on the days the
## real city keeps it, so a player on the default season has it at Christmas, and never in a run with
## --season=summer (the summer reels). Month * 100 + day, both days included.
const XMAS_FROM := 1201
const XMAS_UNTIL := 214
var xmas := true
## --season=summer: Lato without the calendar's Christmas.
var _summer_only := false
## --date= (yyyymmdd), or 0: the day the Christmas calendar goes by.
var _date := 0
## --winter-cover= (dev flag, <0 = off): the cover Zima uses instead of WINTER_COVER.
var cover_override := -1.0
## 0..1 written to the shader global of the same name (and 0 in summer).
var snow_cover := 0.0
## project.godot's tree_season: today's golden trees (the look outside winter, unless --season=summer).
const AUTUMN_TREES := Vector4(1.0, 0.5, 0.0, 0.0)
## The trees' look outside winter: what the run started with (project.godot or --season=summer).
var _trees := AUTUMN_TREES
## The tree_season last written (checks read it: headless runs cannot read a shader global back).
var trees_now := Vector4(1.0, 0.5, 0.0, 0.0)


## The road's snow to those that drive on it (main.gd every frame: the car, traffic.gd, crash_scenes.gd;
## a null one, e.g. no traffic, is skipped): none while `timed` (a race or any timed run but a job:
## the rivals plan for dry grip and the records share keys, the Codex review 2026-12-11).
func feed_snow(to: Array, timed: bool) -> void:
	var road := 0.0 if timed else snow
	for n: Object in to:
		if n != null:
			n.set("snow", road)


static func parse(text: String) -> int:
	return RAIN if text.to_lower() in ["rain", "wet", "deszcz", "1"] else CLEAR


## main.gd at the start: --wet-hold pins both values, otherwise use the saved or forced mode.
## Test runs only get random showers with --showers (`now,fast:6` together too).
func setup(flags: RefCounted, settings: RefCounted, busy: Callable) -> void:
	_settings = settings
	hold = busy
	var look: Variant = flags.get("rain_look")
	_rain_look = str(look) if look != null else ""
	var reel_splash: Variant = flags.get("film_splash")
	_film_splash = reel_splash != null and str(reel_splash) != "-"
	RenderingServer.global_shader_parameter_set(&"wet_streak_phase", _streak_phase)
	if spray_world != null and _spray == null and _rain_look.is_empty():
		_spray = WheelSpray.new()
		_spray.set_cap(_spray_cap)
		spray_world.add_child(_spray)
	var wc: Variant = flags.get("winter_cover")
	if wc != null:
		cover_override = float(wc)
	var road_snow: Variant = flags.get("snow_road")  # optional (check fakes leave it out)
	# the look dev_flags gave the trees (--season=summer: summer green), never read back from the
	# renderer (reading a shader global back is editor-only: an error and null in a game)
	_trees = Vector4.ZERO if str(flags.get("season")) == "summer" else AUTUMN_TREES
	_summer_only = str(flags.get("season")) == "summer"
	_date = int(flags.get("live_date")) if flags.get("live_date") != null else 0
	var s: int = clampi(int(settings.get("season")), 0, 1) if settings != null and settings.get("season") != null else SEASON_SUMMER
	if str(flags.get("season")) == "winter":
		s = SEASON_WINTER
	_set_season(s)
	if road_snow != null and float(road_snow) >= 0.0:
		snow = clampf(float(road_snow), 0.0, 1.0)  # --snow-road= wins over the season (driving tests)
	var pinned: Vector2 = flags.get("wet_hold")
	_wet_held = pinned != Vector2.INF
	if _wet_held:
		amount = pinned.x
		wet = 0.0 if season == SEASON_WINTER else pinned.y  # snow never wets the street
		state = RAIN if amount > RAIN_ON else CLEAR
		mode = M_RAIN if state == RAIN else M_CLEAR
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
	var m: int = clampi(int(settings.get("weather")), 0, 2) if settings != null else M_CHANGEABLE
	if bool(flags.get("weather_forced")):
		m = M_RAIN if int(flags.get("start_weather")) == RAIN else M_CLEAR
	elif how == "off" or (how == "" and not bool(flags.get("showers_auto"))):
		m = M_CLEAR if m == M_CHANGEABLE else m
	elif how != "":
		m = M_CHANGEABLE
	rng.seed = 2026 if speed > 1.0 else int(Time.get_ticks_usec())
	_set_mode(m, true)
	if now:
		gap = 0.0


## The settings row (main.gd `_on_setting`): 0 Changeable, 1 Clear, 2 Rain; kept in the settings.
func set_mode(m: int) -> void:
	if _wet_held:
		return
	give_back_season()
	_set_mode(clampi(m, 0, 2), false)
	if _settings != null:
		_settings.set("weather", mode)


## The settings row (main.gd `_on_setting`): 0 Lato, 1 Zima; kept in the settings.
func set_season(v: int) -> void:
	give_back_season()
	var next := clampi(v, 0, 1)
	_ice_due = next == SEASON_WINTER and (season != SEASON_WINTER or _ice_due)
	_set_season(next)
	if _settings != null:
		_settings.set("season", season)


## The player switched to Zima (the full map's snowflake, Settings), which takes about a third of the grip
## (car.gd): the first slide needs a word. Said once the map or the panel is closed (main.gd).
var _ice_due := false

func ice_note(hud: Object, flying: bool) -> void:
	if flying:
		return
	if _ice_due:
		var w: Array = Dialogue.words("settings", "ice_note")
		hud.toast(str(w[0]), str(w[1]))
	_ice_due = false


## Lend winter over the current sky. The summer shower, puddles and any driving override resume as they were.
func borrow_winter() -> bool:
	if season == SEASON_WINTER or _lent:
		return false
	_season_lent = true
	_season_wet = wet
	_season_snow = snow
	_set_season(SEASON_WINTER, -1.0, false)
	return true


## A weather or season choice made during the loan takes over immediately.
func give_back_season() -> void:
	if not _season_lent:
		return
	_season_lent = false
	wet = _season_wet
	_set_season(SEASON_SUMMER, _season_snow, false)


func _set_season(v: int, road_snow := -1.0, refresh_xmas := true) -> void:
	season = v
	var winter := season == SEASON_WINTER
	if _lent:
		wet = _lent_wet
	snow_cover = (WINTER_COVER if cover_override < 0.0 else cover_override) if winter else 0.0
	snow = road_snow if road_snow >= 0.0 else (1.0 if winter else 0.0)
	trees_now = WINTER_TREES if winter else _trees
	RenderingServer.global_shader_parameter_set(&"tree_season", trees_now)
	if winter:
		wet = 0.0  # a summer shower's puddles are gone the moment it is winter
	_apply(true)
	season_changed.emit(season)
	if refresh_xmas:
		xmas = xmas_on(season, _summer_only, _date if _date > 0 else _today())
		xmas_changed.emit(xmas)


## Whether the city's Christmas stands in `s` on the day `ymd` (yyyymmdd). Static and pure.
static func xmas_on(s: int, summer_only: bool, ymd: int) -> bool:
	if s == SEASON_WINTER:
		return true
	var md := ymd % 10000
	return not summer_only and (md >= XMAS_FROM or md <= XMAS_UNTIL)


## Today in Warsaw, yyyymmdd: the device's day, not the game clock's (it runs days ahead in a long play).
static func _today() -> int:
	var t := Time.get_unix_time_from_system()
	var d := Time.get_datetime_dict_from_unix_time(int(t) + TimeOfDay.warsaw_offset(t))
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])


func _set_mode(m: int, instant: bool) -> void:
	_lent = false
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
		set_state(RAIN if mode == M_RAIN else CLEAR, instant)


func set_state(s: int, instant := false) -> void:
	if _wet_held:
		return
	give_back_season()
	_lent = false
	state = s % NAMES.size()
	if instant:
		amount = 1.0 if state == RAIN else 0.0
		wet = 0.0 if season == SEASON_WINTER else amount
	_apply()
	changed.emit(state)


## Key O: Clear <-> Rain, forced (no showers) as before.
func toggle() -> void:
	if _wet_held:
		return
	mode = M_CLEAR if state == RAIN else M_RAIN
	showers = false
	phase = IDLE
	set_state(RAIN if mode == M_RAIN else CLEAR)


## A mission's weather (mood.gd): this much rain on streets this wet, at once. The player's mode, the shower clock and the
## settings stay as they are; in Zima the rain falls as snow and nothing gets wet. A weather the player picks meanwhile wins.
func borrow(rain: float, wetness: float) -> void:
	if _wet_held or _lent or _season_lent:
		return
	_lent = true
	_lent_wet = wetness
	_own_state = state
	_own_gap = gap if phase == IDLE else -1.0
	amount = rain
	wet = 0.0 if season == SEASON_WINTER else wetness
	_flip()
	_apply(true)


## The mission is over: its rain eases off in seconds, and the player's own weather goes on.
func give_back() -> void:
	if not _lent:
		return
	_lent = false
	if showers:
		_from = amount
		_gap_after = _own_gap
		_start_phase(FADE, BLEND * 2.0)
	else:
		state = _own_state
		changed.emit(state)


func borrowed() -> bool:
	return _lent


func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_frame(minf(dt, 0.25))
	var rain := _applied.x
	if rain > 0.0 and not _season_lent:
		_streak_phase += 0.3 * rain * dt
		RenderingServer.global_shader_parameter_set(&"wet_streak_phase", _streak_phase)
	spent_usec += Time.get_ticks_usec() - t0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_away_at = Time.get_ticks_msec()
	elif what == NOTIFICATION_APPLICATION_RESUMED and _away_at >= 0:
		var away := (Time.get_ticks_msec() - _away_at) / 1000.0
		_away_at = -1
		if showers and not _lent and not _season_lent and away > AWAY and (phase != IDLE or wet > 0.0):
			phase = IDLE
			amount = 0.0
			wet = 0.0
			gap = _range(GAP)
			_flip()
			_apply()
			_log("back after %.0f s: dry, next in %.0f s" % [away, gap])


func _frame(dt: float) -> void:
	if _wet_held or _lent or _season_lent:
		return
	if showers:
		_shower(dt * speed)
		return
	var target := 1.0 if state == RAIN else 0.0
	var wet_target := 0.0 if season == SEASON_WINTER else target
	if amount == target and wet == wet_target:
		return
	amount = move_toward(amount, target, dt / BLEND)
	wet = move_toward(wet, wet_target, dt / (BLEND * (1.0 if wet_target > wet else 3.0)))
	_apply()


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
				amount = peak * ONSET_SHARE * k
			BUILD:
				amount = lerpf(peak * ONSET_SHARE, peak, s)
			HOLD:
				amount = clampf(peak + WOBBLE * sin(TAU * _pt / WOBBLE_PERIOD) * minf(1.0, _pt / 5.0), 0.05, 1.0)
			FADE:
				amount = lerpf(_from, 0.0, s)
		if k >= 1.0:
			match phase:
				ONSET:
					_start_phase(BUILD, _range(BUILD_S))
				BUILD:
					_start_phase(HOLD, _range(HOLD_S))
				HOLD:
					_from = amount
					_start_phase(FADE, _range(FADE_S))
				FADE:
					amount = 0.0
					phase = IDLE
					gap = _gap_after if _gap_after >= 0.0 else _range(GAP)
					_gap_after = -1.0
					_log("over, next in %.0f s" % gap)
	_held = held
	# the streets follow the rain (a light shower leaves them damp) and dry slowly after it
	var wet_to := minf(1.0, rain_amount() * 1.8)
	wet = move_toward(wet, wet_to, dt / (WET_IN if wet_to > wet else DRY_OUT))
	_flip()
	_apply()


func _begin() -> void:
	peak = _range(DOWNPOUR if rng.randf() < DOWNPOUR_SHARE else PEAK)
	_start_phase(ONSET, _range(ONSET_S))
	_log("start, peak %.2f" % peak)


func _start_phase(p: int, length: float) -> void:
	phase = p
	_pt = 0.0
	_plen = length
	_log("%s %.0f s" % [PHASE_NAMES[p], length])


## True while LIQUID rain falls (umbrellas, rain sound, Łuber's rain surge). `state` says only that
## something falls: in Zima that something is snow (F 2026-12-20: umbrellas and puddles in snow).
func raining() -> bool:
	return state == RAIN and season != SEASON_WINTER


## The liquid rain's strength (0..1): `amount`, but 0 all winter, when the shower is snow. `wet` (the
## streets' puddles, streaks, tyre hiss) follows this, never `amount`.
func rain_amount() -> float:
	return 0.0 if season == SEASON_WINTER else amount


## Camera pose and car travel arrive together. Keep the overhead parallax used by rain and snow.
func drive_view(dt: float, cam: Camera3D, focus: Vector3, eyes_on: bool, street: bool, car: Car,
		traffic: Traffic, map: Node3D, driving: bool) -> void:
	var liquid := rain_amount()
	var street_lens := street and cam.projection == Camera3D.PROJECTION_PERSPECTIVE
	var flow_on := street_lens and liquid > 0.0 and not film and _rain_look != "flat"
	if flow_on or _lens_rain:
		_step_lens_rain(dt, cam.global_transform.basis, car.vel if driving else Vector3.ZERO, flow_on)
	if amount > 0.0 and post != null:
		var shift := Vector2.ZERO
		if not eyes_on:
			var b := cam.global_transform.basis
			var px := float(maxi(int(cam.get_viewport().get_visible_rect().size.y), 1)) / cam.size
			shift = Vector2(focus.dot(b.x), -focus.dot(b.y)) * px
		if shift != _rain_shift:
			_rain_shift = shift
			post.set_shader_parameter(&"rain_shift", shift)
	if _spray != null and _rain_look.is_empty() and not film and not _film_splash and season != SEASON_WINTER and snow <= 0.0 and driving \
			and WheelSpray.eligible(street_lens, wet, _spray_cap, car):
		_spray.drive(dt, car, traffic, map, wet, tod.lights_on)
	elif _spray != null:
		_spray.clear()


## Project the apparent travel onto the lens, then integrate the eased velocity in cells.
## A speed or heading change bends the streaks while their phase advances from where it was.
func _step_lens_rain(dt: float, basis: Basis, velocity: Vector3, enabled: bool) -> void:
	if enabled:
		var view := basis.transposed() * Vector3(velocity.x, 0.0, velocity.z) / LENS_RAIN_SPEED
		var target := Vector3(-view.x, view.y, -view.z).limit_length()
		var previous := _lens_flow
		_lens_flow = previous.lerp(target, 1.0 - exp(-LENS_RAIN_EASE * dt))
		var flow := (previous + _lens_flow) * 0.5
		var phase := _lens_shift + Vector2(flow.x * LENS_DRIFT.x, LENS_FALL + flow.length() * LENS_DRIFT.y) * dt
		_lens_shift = phase.posmod(LENS_RAIN_WRAP)
	else:
		_lens_shift = Vector2.ZERO
		_lens_flow = Vector3.ZERO
	if post != null:
		if enabled != _lens_rain:
			post.set_shader_parameter(&"rain_lens", enabled)
		post.set_shader_parameter(&"rain_lens_shift", _lens_shift)
		post.set_shader_parameter(&"rain_lens_flow", _lens_flow)
	_lens_rain = enabled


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
	RenderingServer.global_shader_parameter_set("snow_cover", snow_cover)
	if post != null:
		# a light shower still shows its streaks (their density is a threshold, Low thins it further);
		# the tier's density thins only the streaks, the daylight veil follows the rain alone.
		# In winter a shower falls as snow: no streaks, the flakes thicken with it.
		var winter := season == SEASON_WINTER
		post.set_shader_parameter("rain", 0.0 if winter else pow(amount, 0.6))
		post.set_shader_parameter("rain_density", 0.0 if film else density)
		post.set_shader_parameter("snowfall", maxf(WINTER_FALL, amount) * density if winter else 0.0)
	if rain_changed and tod != null:
		tod.set_weather(amount)


## Only the rendering budget changes. The same cover, road grip and season survive a tier switch.
func apply_level(quality: int) -> void:
	density = float(Tiers.value(quality, "rain"))
	_spray_cap = 0 if Tiers.blocks else int(Tiers.value(quality, "wheel_spray", 0))
	if _spray != null:
		_spray.set_cap(_spray_cap)
	_set_shader_global.call(&"simple_snow", 1.0 if Tiers.value(quality, "simple_snow", false) else 0.0)
	refresh()


## Re-applies the current state (after the quality changed the streaks' density).
func refresh() -> void:
	_apply(true)


func _log(text: String) -> void:
	if log_on:
		print("showers: ", text)
