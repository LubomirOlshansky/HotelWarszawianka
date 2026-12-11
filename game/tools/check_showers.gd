extends SceneTree
## Random rain showers (weather.gd, F 2026-12-05), headless, no map: weather.gd stepped with a
## fake clock (seeded, 10 steps a second) and no look attached:
##   1. Changeable: the first shower waits FIRST, then each one sets in hard (onset), pours near its
##      peak (heavy), eases into a drizzle well under it (light, the streets kept wet) and fades to 0
##      (F 2026-12-10: heavy, then light, then it ends); peaks inside PEAK/DOWNPOUR; 3-4.5 min each; gaps inside GAP; the
##      streets wet with it and stay wet after it (dry within ~2 min); rain ~8-25 % of 4 hours;
##   2. `state` turns Rain and back with its margin, never flickering inside one shower;
##   3. a hold (an activity) keeps a due shower from starting, and fades one that is on;
##   4. Clear, Rain and Drizzle never schedule one (Drizzle: steady light rain, wet streets); the settings row keeps the mode;
##   5. the flags: a test run gets no showers, --showers=now starts one, --weather= forces,
##      and --wet-hold keeps two independent values through weather changes;
##   6. the rain streaks drift only with the focus's movement, never with a zoom or a turn.
## Prints "check_showers: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_showers.gd

const Weather := preload("res://scripts/weather.gd")
const DT := 0.1

var problems: Array[String] = []


class FakeFlags:
	extends RefCounted
	var showers_flag := ""
	var showers_log := false
	var showers_auto := true
	var weather_forced := false
	var start_weather := 0
	var wet_hold := Vector2.INF
	var start_drizzle := false
	var fog := -1.0


class FakeSettings:
	extends RefCounted
	var weather := 0


## Counts requests to re-apply the time-of-day look.
class LookCounter extends Node:
	var calls := 0

	func set_weather(_amount: float) -> void:
		calls += 1


func _initialize() -> void:
	var digest := _changeable()
	_hold()
	_modes()
	_rain_drift()
	_flags()
	_drying_look()
	if problems.is_empty():
		print("check_showers: OK (%s)" % digest)
		quit(0)
	else:
		for p in problems:
			print("check_showers: FAIL ", p)
		quit(1)


func _make(flags: FakeFlags = null, settings: FakeSettings = null) -> Weather:
	var w: Weather = Weather.new()
	w.setup(flags if flags != null else FakeFlags.new(), settings if settings != null else FakeSettings.new(),
			func() -> bool: return false)
	w.rng.seed = 7
	w.gap = w.rng.randf_range(Weather.FIRST.x, Weather.FIRST.y)
	return w


func _changeable() -> String:
	var w := _make()
	if not w.showers or w.mode != Weather.M_CHANGEABLE:
		problems.append("a normal launch with a fresh settings file is not Changeable")
	var first := w.gap
	var t := 0.0
	var rain_t := 0.0
	var showers: Array[Dictionary] = []
	var cur := {}
	var last_end := -1.0
	var gaps: Array[float] = []
	var flips := 0
	var prev_state := w.state
	var prev_phase := w.phase
	var dry_after := -1.0
	while t < 4.0 * 3600.0:
		w._frame(DT)
		t += DT
		if w.amount > 0.0:
			rain_t += DT
		if w.state != prev_state:
			flips += 1
			prev_state = w.state
		if prev_phase == Weather.IDLE and w.phase != Weather.IDLE:
			if showers.is_empty() and absf(t - first) > 1.0:
				problems.append("the first shower began at %.0f s, not at its %.0f s" % [t, first])
			if last_end >= 0.0:
				gaps.append(t - last_end)
			cur = {"start": t, "max": 0.0, "peak": w.peak, "flips": flips, "rising": true, "fell": false,
					"light_max": 0.0, "light_t": 0.0, "heavy_t": 0.0, "light_wet": 1.0}
		if w.phase != Weather.IDLE:
			cur["max"] = maxf(float(cur["max"]), w.amount)
			if w.phase == Weather.ONSET and w.amount + 1e-4 < float(cur.get("last", 0.0)):
				cur["fell"] = true
			if w.phase == Weather.HEAVY:
				cur["heavy_t"] = float(cur["heavy_t"]) + DT
			if w.phase == Weather.LIGHT:
				cur["light_t"] = float(cur["light_t"]) + DT
				cur["light_max"] = maxf(float(cur["light_max"]), w.amount)
				cur["light_wet"] = minf(float(cur["light_wet"]), w.wet)
			cur["last"] = w.amount
		if prev_phase != Weather.IDLE and w.phase == Weather.IDLE:
			cur["len"] = t - float(cur["start"])
			cur["flips"] = flips - int(cur["flips"])
			cur["wet_end"] = w.wet
			showers.append(cur)
			last_end = t
			dry_after = t
		if dry_after >= 0.0 and w.wet == 0.0:
			if t - dry_after > 150.0:
				problems.append("the streets took %.0f s to dry after a shower" % (t - dry_after))
			dry_after = -1.0
		prev_phase = w.phase
	if showers.size() < 6:
		problems.append("only %d showers in 4 hours" % showers.size())
	var downpours := 0
	for s in showers:
		var pk: float = s["peak"]
		var in_range := (pk >= Weather.PEAK.x and pk <= Weather.PEAK.y) or (pk >= Weather.DOWNPOUR.x and pk <= Weather.DOWNPOUR.y)
		if not in_range:
			problems.append("a peak of %.2f outside the ranges" % pk)
		if pk >= Weather.DOWNPOUR.x:
			downpours += 1
		if float(s["max"]) < pk - Weather.WOBBLE - 0.01 or float(s["max"]) > minf(1.0, pk + Weather.WOBBLE + 0.01):
			problems.append("a shower of peak %.2f reached %.2f" % [pk, s["max"]])
		if bool(s["fell"]):
			problems.append("a shower's onset went down")
		if float(s["heavy_t"]) <= 0.0 or float(s["light_t"]) <= float(s["heavy_t"]):
			problems.append("a shower poured %.0f s and drizzled %.0f s (heavy first, then a longer drizzle)" % [s["heavy_t"], s["light_t"]])
		if float(s["light_max"]) > 0.5 * pk or float(s["light_max"]) < Weather.RAIN_ON:
			problems.append("a shower of peak %.2f drizzled at %.2f (under half the peak, still rain)" % [pk, s["light_max"]])
		if float(s["light_wet"]) < 0.6:
			problems.append("the streets dried to %.2f in a shower's drizzle" % s["light_wet"])
		if float(s["len"]) < 120.0 or float(s["len"]) > 270.0:
			problems.append("a shower lasted %.0f s (2-4.5 min wanted)" % s["len"])
		if int(s["flips"]) != 2:
			problems.append("`state` changed %d times in one shower (2 wanted)" % s["flips"])
		if float(s["wet_end"]) <= 0.05:
			problems.append("the streets were dry as the shower ended (they stay wet a while)")
	for g in gaps:
		if g < Weather.GAP.x - 1.0 or g > Weather.GAP.y + 1.0:
			problems.append("a gap of %.0f s outside GAP" % g)
	var share := rain_t / t
	if share < 0.08 or share > 0.25:
		problems.append("it rained %.0f %% of the time (8-25 %% wanted)" % (share * 100.0))
	w.free()
	return "%d showers in 4 h, %d downpours, rain %.0f %% of the time, first at %.0f s" % [showers.size(), downpours, share * 100.0, first]


func _hold() -> void:
	var busy := [true]
	var w := _make()
	w.hold = func() -> bool: return busy[0]
	w.gap = 5.0
	for i in 600:  # a minute held: due, but no start
		w._frame(DT)
	if w.phase != Weather.IDLE or w.amount > 0.0:
		problems.append("a shower started while an activity was on")
	busy[0] = false
	var waited := 0.0
	while w.phase == Weather.IDLE and waited < 120.0:
		w._frame(DT)
		waited += DT
	if w.phase == Weather.IDLE:
		problems.append("the due shower never started after the activity ended")
	elif waited < Weather.AFTER_HOLD.x - 1.0:
		problems.append("the due shower started %.0f s after the activity (no breath)" % waited)
	for i in 300:  # 30 s into the shower
		w._frame(DT)
	var at := w.amount
	busy[0] = true
	w._frame(DT)
	if w.phase != Weather.FADE:
		problems.append("a shower did not fade when an activity started")
	for i in 700:
		w._frame(DT)
	if w.amount > 0.0 or w.phase != Weather.IDLE:
		problems.append("the faded shower (from %.2f) was still on 70 s later" % at)
	w.free()


## The rain streaks drift only with the focus's movement: a zoom or a turn with the focus still
## moves nothing (the absolute focus times the zoom sent the rain racing as the car stopped).
func _rain_drift() -> void:
	var f := Vector3(1200.0, 0.0, -800.0)
	var b := Basis.from_euler(Vector3(deg_to_rad(-30.0), deg_to_rad(40.0), 0.0))
	var s0 := Vector2(5.0, 7.0)
	var still := Weather.rain_step(s0, f, f, b, 12.0)
	var zoomed := Weather.rain_step(s0, f, f, b, 30.0)
	var turned := Weather.rain_step(s0, f, f, Basis.from_euler(Vector3(deg_to_rad(-30.0), deg_to_rad(80.0), 0.0)), 12.0)
	if still != s0 or zoomed != s0 or turned != s0:
		problems.append("the rain drifts with the view standing still (zoom or turn): %s %s %s" % [still, zoomed, turned])
	var moved := Weather.rain_step(s0, f, f + b.x * 2.0, b, 12.0)
	if absf(moved.x - s0.x - 24.0) > 0.01 or absf(moved.y - s0.y) > 0.01:
		problems.append("2 m of focus to the right drifted the rain by %s, not 24 px across" % (moved - s0))
	if Weather.rain_step(s0, Vector3.INF, f, b, 12.0) != s0 or Weather.rain_step(s0, f, f + Vector3(500.0, 0.0, 0.0), b, 12.0) != s0:
		problems.append("the first frame or a jump moved the rain")


func _modes() -> void:
	var s := FakeSettings.new()
	var w := _make(null, s)
	# The mist: off in the game unless DEV Mgła or --fog sets it (F 2026-12-11: for reels first).
	var bare := Weather.new()
	if bare.fog != 0.0:
		problems.append("the mist is on by default (%.2f)" % bare.fog)
	bare.set_mist(3)
	if bare.fog != Weather.MIST_LEVELS[3] or bare.mist_step() != 3:
		problems.append("DEV Mgła's thick step gave %.2f (step %d)" % [bare.fog, bare.mist_step()])
	bare.free()
	w.set_mode(Weather.M_CLEAR)
	for i in 36000:
		w._frame(DT)
	if w.amount > 0.0 or w.phase != Weather.IDLE:
		problems.append("Clear scheduled a shower")
	if s.weather != Weather.M_CLEAR:
		problems.append("the settings row did not keep Clear")
	w.set_mode(Weather.M_RAIN)
	for i in 100:
		w._frame(DT)
	if w.amount < 1.0 or w.state != Weather.RAIN:
		problems.append("Rain did not reach full rain in 10 s")
	w.set_mode(Weather.M_DRIZZLE)
	for i in 100:
		w._frame(DT)
	if absf(w.amount - Weather.DRIZZLE) > 1e-4 or w.state != Weather.RAIN or w.wet < 1.0 or s.weather != Weather.M_DRIZZLE:
		problems.append("Drizzle: amount %.2f, wet %.2f, state %d (a steady light rain on wet streets wanted)" % [w.amount, w.wet, w.state])
	w.set_mode(Weather.M_RAIN)
	for i in 100:
		w._frame(DT)
	w.set_mode(Weather.M_CHANGEABLE)
	if w.phase != Weather.FADE:
		problems.append("Changeable from Rain did not fade the rain as a shower")
	for i in 700:
		w._frame(DT)
	if w.amount > 0.0:
		problems.append("Changeable from Rain left it raining")
	w.toggle()
	if w.showers or w.state != Weather.RAIN:
		problems.append("key O did not force the rain")
	# Promo Mode's RAIN: an exact amount, WET with none falling, DRY, AUTO back to the setting's
	# showers; the setting itself is never changed.
	w.set_mode(Weather.M_CHANGEABLE)
	for level: float in [0.6, 0.0]:
		w.set_promo(level)
		for i in 300:
			w._frame(DT)
		if absf(w.amount - level) > 1e-4 or w.wet < 1.0 or w.showers:
			problems.append("Promo rain %.2f: amount %.2f, wet %.2f, showers %s" % [level, w.amount, w.wet, w.showers])
	w.set_promo(Weather.PROMO_DRY)
	for i in 1200:
		w._frame(DT)
	if w.amount > 0.0 or w.state != Weather.CLEAR:
		problems.append("Promo DRY left it raining (%.2f)" % w.amount)
	w.set_promo(-1.0)
	if not w.showers or w.promo != -1.0 or s.weather != Weather.M_CHANGEABLE:
		problems.append("Promo AUTO did not give Changeable's showers back")
	w.free()


func _flags() -> void:
	var f := FakeFlags.new()
	f.showers_auto = false
	var w := _make(f)
	if w.showers:
		problems.append("a test run got random showers")
	w.free()
	f = FakeFlags.new()
	f.showers_auto = false
	f.showers_flag = "now"
	w = Weather.new()
	w.setup(f, FakeSettings.new(), func() -> bool: return false)
	w._frame(DT)
	if not w.showers or w.phase == Weather.IDLE:
		problems.append("--showers=now did not start a shower")
	w.free()
	f = FakeFlags.new()
	f.weather_forced = true
	f.start_weather = Weather.RAIN
	w = Weather.new()
	w.setup(f, FakeSettings.new(), func() -> bool: return false)
	if w.showers or w.amount < 1.0:
		problems.append("--weather=rain did not force the rain")
	w.free()
	f.wet_hold = Vector2(0.2, 0.8)
	f.showers_flag = "now"
	var s := FakeSettings.new()
	w = _make(f, s)
	if w._applied != f.wet_hold:
		problems.append("--wet-hold did not apply both values at setup")
	w.toggle()
	w.set_mode(Weather.M_CLEAR)
	w.set_state(Weather.CLEAR, true)
	for i in 6000:
		w._frame(DT)
	if w.showers or w.phase != Weather.IDLE or w.state != Weather.RAIN \
			or Vector2(w.amount, w.wet) != f.wet_hold or s.weather != Weather.M_CHANGEABLE:
		problems.append("--wet-hold did not keep the weather pinned for the run")
	w.free()


## A dry spell updates the wetness in steps and leaves the clear sky alone.
func _drying_look() -> void:
	var w := _make()
	var look := LookCounter.new()
	w.tod = look
	w.gap = 1000.0
	w.wet = 0.8
	w._apply()
	look.calls = 0
	var wet_updates := 0
	for i in 20:
		var previous := w._applied.y
		w._frame(DT)
		wet_updates += int(w._applied.y != previous)
	var fact := "D13 during 20 drying frames: %d wetness updates, %d time-of-day updates" % [wet_updates, look.calls]
	print(fact)
	if wet_updates < 1 or wet_updates >= 20 or look.calls != 0:
		problems.append(fact)
	for i in 900:
		w._frame(DT)
	if w._applied.y != 0.0:
		problems.append("D13 the final dry endpoint was not applied")
	w.free()
	look.free()
