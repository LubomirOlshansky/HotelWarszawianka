extends SceneTree
## Car balance against the camera (camera rework PR 4, F 2026-12-05: "the max speed, acceleration
## toward the camera ... the game balance, better cars, the cars' characters"). Every car was at its
## top ~3 s and ~50 m after any corner, so the cars differed by a 0.2 s launch and the rising chase
## (follow_camera.gd) never caught up. Measured on the real car.gd `_pull`, full gas, flat road, for
## every garage car at engine stage 0 and 3 (upgrades.gd), it asserts:
##  - since F 2026-12-13 every car drives the shared speed curve (pull_curve.gd, the racers' too):
##    the hatch 0-50 km/h in HATCH_50 s and 0-100 in HATCH_100 s (± TUNE_TOL), every car's 0-50 in at
##    most LAUNCH_MAX s at stage 0, and every car at 90 % of its top within REACH_MAX m (a long
##    block); the old pull (the DEV Stary row) is PullCurve.SLOWER times quicker to 100 (the
##    racers' conversion leans on that ratio);
##  - the pull just over the knee is at least KNEE_FLOOR of the pull under it (no limiter feel);
##  - each engine stage cuts the 60-km/h-to-top time by at least STAGE_GAIN;
##  - the classes (ladder.gd car_class) of every car and stage are the pinned ones (nothing moved);
##  - the nitro's top is ×1.15 (F's choice, 5 Dec) and, at every car's stage-3 top and in its
##    nitro, the rising chase at the start zoom shows at least the arcade stopping distance plus
##    REACTION s of road ahead;
##  - the garage's numbers are the car's own (upgrades.gd stats "high" → car.gd high_mult);
##  - the DEV „Strojenie jazdy" presets (feel_tune.gd, the driving feel rethink PR 1): step 0 is
##    today's car exactly; each speed step hits its 0-50 and 0-100 within TUNE_TOL; the new steering
##    turns the hatch on the default slider in TURN_50 m at 50 km/h and TURN_100 m at 100; the new
##    nitro gains NITRO_GAIN km/h over no nitro in its burn from 60 km/h;
##  - snow (car.gd `snow`, F 2026-12-11 "As planned"): less grip and brake than rain, the wheels spin
##    only from a stop (the pull is dry's from SPIN_V), a lift-off in a turn swings the tail and it is
##    caught within SWING_CAUGHT s, held longer on the brake; gas held through a turn holds a power
##    slide of at most SNOW_POWER, caught the same way once the wheel is straight, none on a light gas
##    (F 2026-12-20, driftier snow); never in the drag or on the bike, and a dry road (snow 0) is
##    today's car.
## The table it prints is the PR's numbers (0-50, 60-100, distance to 90 %, top).
##   godot --headless --path game --script res://tools/check_car_balance.gd

const Car := preload("res://scripts/car.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const Ladder := preload("res://scripts/ladder.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const FeelTune := preload("res://scripts/feel_tune.gd")
const Settings := preload("res://scripts/settings.gd")
const Weather := preload("res://scripts/weather.gd")
const PullCurve := preload("res://scripts/pull_curve.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Traffic := preload("res://scripts/traffic.gd")

const LAUNCH_MAX := 2.2
const HATCH_50 := 1.8
const HATCH_100 := 6.0
const REACH_MAX := 250.0
const KNEE_FLOOR := 0.45
const STAGE_GAIN := 0.15
const REACTION := 0.4
const START_VIEW := FollowCamera.START_VIEW
const TUNE_TOL := 0.05
const TURN_50 := Vector2(10.0, 11.5)
const TURN_100 := Vector2(40.0, 48.0)
const NITRO_GAIN := Vector2(10.0, 17.0)
## ladder.gd car_class of each car at engine stage 0 and 3, pinned before the balance pass.
const CLASSES := {"hatch": [0, 2], "bolonez": [0, 2], "paszat": [1, 3], "mjata": [1, 3], "kadilak": [1, 3],
		"gr86": [2, 3], "tt": [3, 4], "porsza": [3, 4], "bawarka": [3, 4], "mruczelago": [3, 4]}

var _problems := 0


## Snow: a lift-off's swing is below 10 % of its kick within this long (F: "caught in about a second").
const SWING_CAUGHT := 1.0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("check_car_balance: FAIL · %s" % what)


func _car(id: String, stage: int) -> Car:
	var car: Car = Car.new()
	var c := Upgrades.car(id)
	var st := Upgrades.stats(id, {"engine": stage}, false)
	car.set_feel(c.get("feel", {}))
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]))
	return car


## Full gas from a standstill: {kmh mark: [s, m]}, "p90", "p98" and the car's top (m/s).
func _run(car: Car) -> Dictionary:
	var top := car.top_speed()
	var v := 0.0
	var t := 0.0
	var d := 0.0
	var dt := 1.0 / 120.0
	var out := {"top": top}
	while t < 30.0:
		v = car._pull(v, top, 1.0, dt)
		t += dt
		d += v * dt
		for k: int in [50, 60, 100]:
			if not out.has(k) and v * 3.6 >= k:
				out[k] = [t, d]
		if not out.has("p90") and v >= 0.9 * top:
			out["p90"] = [t, d]
		if not out.has("p98") and v >= 0.98 * top:
			out["p98"] = [t, d]
	return out


func _init() -> void:
	print("car         st  top  0-50  60-100  to 90 %%   top in")
	for c: Dictionary in Upgrades.CARS:
		var id := str(c["id"])
		var runs: Array = []
		for stage: int in [0, 3]:
			var car := _car(id, stage)
			var r := _run(car)
			runs.append(r)
			var t60: float = r[60][0] if r.has(60) else NAN
			var t100: float = r[100][0] if r.has(100) else NAN
			print("%-10s  s%d %4.0f  %4.2f  %5.2f  %4.1f s/%3.0f m  %4.2f s" % [id, stage, r["top"] * 3.6, r[50][0], t100 - t60,
					r["p90"][0], r["p90"][1], r["p98"][0]])
			if stage == 0:
				_expect(r[50][0] <= LAUNCH_MAX, "%s: 0-50 km/h in %.2f s (at most %.1f)" % [id, r[50][0], LAUNCH_MAX])
				_expect(r["p90"][1] <= REACH_MAX, "%s: 90 %% of its top within %.0f m (at most %.0f)" % [id, r["p90"][1], REACH_MAX])
				if id == "hatch":
					_expect(absf(r[50][0] - HATCH_50) <= TUNE_TOL * HATCH_50, "hatch: 0-50 km/h in %.2f s (%.1f)" % [r[50][0], HATCH_50])
					_expect(absf(r[100][0] - HATCH_100) <= TUNE_TOL * HATCH_100, "hatch: 0-100 km/h in %.2f s (%.1f)" % [r[100][0], HATCH_100])
			# The knee: the pull just over it against just under it.
			var knee := Car.KNEE_SHARE * car.max_speed * car.top_mult
			var under := car._pull(knee - Car.KNEE_BLEND - 0.1, car.top_speed(), 1.0, 0.01) - (knee - Car.KNEE_BLEND - 0.1)
			var over := car._pull(knee + Car.KNEE_BLEND + 0.1, car.top_speed(), 1.0, 0.01) - (knee + Car.KNEE_BLEND + 0.1)
			_expect(over >= KNEE_FLOOR * under, "%s s%d: the pull over the knee is %.0f %% of under it" % [id, stage, 100.0 * over / under])
			# The classes stay where they were.
			var st := Upgrades.stats(id, {"engine": stage}, false)
			var cls := Ladder.car_class(float(st["top_mult"]), float(st["pull"]))
			_expect(cls == int(CLASSES[id][0 if stage == 0 else 1]), "%s s%d: class %d, pinned %d" % [id, stage, cls, CLASSES[id][0 if stage == 0 else 1]])
			_expect(is_equal_approx(car.high_mult, float(c.get("feel", {}).get("high", Car.FEEL_PLAIN["high"])) * float(st["high"])),
					"%s s%d: the garage's top-end pull is the car's" % [id, stage])
			if stage == 3:
				for nitro: bool in [false, true]:
					car.nitro_on = nitro
					var v: float = car.top_speed()
					car.nitro_on = false
					var stop: float = v * v / (2.0 * car.brake_decel) + REACTION * v
					var size := START_VIEW + clampf(FollowCamera.sight_size(v * 3.6, FollowCamera.RISE_HIGH) - START_VIEW, 0.0, FollowCamera.sight_cap(START_VIEW, v * 3.6))
					var ahead := size * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(FollowCamera.RISE_HIGH))
					_expect(ahead >= stop, "%s s3%s at %.0f km/h: %.0f m shown, %.0f m to stop" % [id, " nitro" if nitro else "", v * 3.6, ahead, stop])
			car.free()
		var t0: float = runs[0]["p98"][0] - runs[0][60][0]
		var t3: float = runs[1]["p98"][0] - runs[1][60][0]
		_expect(t3 <= t0 * (1.0 - STAGE_GAIN), "%s: engine stage 3 cuts 60-to-top from %.2f to %.2f s (at least %d %%)" % [id, t0, t3, roundi(STAGE_GAIN * 100.0)])
	_expect(is_equal_approx(Car.NITRO_TOP, 1.15), "the nitro's top is ×1.15 (F 2026-12-05)")
	_racers()
	_tune_presets()
	_snow()
	_finish.call_deferred()


## The real-car snow drive needs the tree (the car's own collision box); then the verdict.
func _finish() -> void:
	await physics_frame
	_snow_drive()
	if _problems == 0:
		print("check_car_balance: OK (%d cars × 2 stages: launch, reach, knee, stages, classes, sight at top and in nitro; DEV tuning presets; snow; snow drift on the real car)" % Upgrades.CARS.size())
	quit(0 if _problems == 0 else 1)


## The DEV „Strojenie jazdy" presets (feel_tune.gd) on the stock hatch.
func _tune_presets() -> void:
	# Step 0 is today's car exactly, also after a tuned drive (0-100, top, top_mult, turn at 50 and 100).
	var plain := _car("hatch", 0)
	var same := _car("hatch", 0)
	plain.set_character(0.65)
	same.set_character(0.65)
	same.set_tune(FeelTune.tune_of(2, 1, 1))
	same.set_tune(FeelTune.tune_of(0, 0, 0))
	var a := _run(plain)
	var b := _run(same)
	_expect(a[100][0] == b[100][0] and a["top"] == b["top"] and plain.top_mult == same.top_mult, "tuning step 0 is today's car exactly (0-100, top)")
	for kmh: float in [50.0, 100.0]:
		_expect(plain.max_turn(kmh / 3.6, 1.0) == same.max_turn(kmh / 3.6, 1.0), "tuning step 0 turns as today at %.0f km/h" % kmh)
	plain.free()
	same.free()
	# The drag (street_meet.gd sets the bottle and writes top_mult itself): `tune` never touches
	# top_mult and stays out of the pull and the top while the drag's bottle is set.
	var drag := _car("hatch", 0)
	var drag_top := drag.top_mult * 1.87
	drag.top_mult = drag_top
	drag.nitro_accel_scale = 1.6
	drag.drag_fade = 0.6
	var drag_plain := _run(drag)
	drag.set_tune(FeelTune.tune_of(3, 1, 1))
	var drag_tuned := _run(drag)
	_expect(drag.top_mult == drag_top and drag_plain[100][0] == drag_tuned[100][0] and drag_plain["top"] == drag_tuned["top"],
			"tuning stays out of the drag (top_mult %.3f kept, 0-100 %.2f = %.2f s)" % [drag.top_mult, drag_plain[100][0], drag_tuned[100][0]])
	drag.set_tune({})
	_expect(drag.top_mult == drag_top, "clearing the tuning leaves the drag's top_mult alone")
	drag.free()
	# The DEV page is everyone's: no tuning while an activity runs, and a run that starts clears it.
	var kit := FakeKit.new()
	var player := _car("hatch", 0)
	_expect(FeelTune.pick(player, "feel_speed", 2, kit) and not player.tune.is_empty(), "tuning: a row tunes the car when nothing runs")
	kit.run_started.emit(null)
	_expect(player.tune.is_empty(), "tuning: a run that starts puts today's car back")
	kit.on = true
	_expect(not FeelTune.pick(player, "feel_speed", 2, kit) and player.tune.is_empty(), "tuning: a row does nothing while an activity runs")
	# DEV „Czucie jazdy" (F 2026-12-13): every step round trips, Together is all four parts, the speed
	# rows keep the trial and the trial keeps the speed rows; refused while busy, cleared by a run.
	kit.on = false
	for i in FeelTune.TRIAL.size():
		_expect(FeelTune.pick(player, "feel_trial", i, kit) and int(FeelTune.state(player)["feel_trial"]) == i
				and FeelTune.trial.size() == (FeelTune.TRIAL[i][2] as Array).size(), "driving feel: step %d round trips" % i)
	_expect(FeelTune.trial.has_all(["centre", "release", "arrows", "ahead"]), "driving feel: Together is all four changes")
	_expect(FeelTune.pick(player, "feel_speed", 2, kit) and FeelTune.trial_step == FeelTune.TRIAL.size() - 1
			and int(FeelTune.state(player)["feel_speed"]) == 2, "driving feel: the 0-100 row and the trial keep each other")
	_expect(FeelTune.trial_of(0).is_empty(), "driving feel: step 0 is the game exactly")
	kit.run_started.emit(null)
	_expect(FeelTune.trial.is_empty() and FeelTune.trial_step == 0 and player.tune.is_empty(), "driving feel: a run that starts puts the game back")
	kit.on = true
	_expect(not FeelTune.pick(player, "feel_trial", 2, kit) and FeelTune.trial.is_empty(), "driving feel: refused while an activity runs")
	player.free()
	print("tuning    0-50  0-100   top   98 %% in")
	var game_100 := 0.0
	for i in FeelTune.SPEED.size():
		var row: Array = FeelTune.SPEED[i]
		var car := _car("hatch", 0)
		car.set_tune(FeelTune.tune_of(i, 0, 0))
		var r := _run(car)
		print("%-8s  %4.2f  %5.2f  %4.0f  %5.2f s" % [row[1], r[50][0], r[100][0], r["top"] * 3.6, r["p98"][0]])
		if i == 0:
			game_100 = r[100][0]
		if float(row[2]) < 0.0:
			# The Stary step: the old pull, and the stretch the racers are converted by.
			var slower: float = game_100 / r[100][0]
			_expect(not car.new_curve() and absf(slower - PullCurve.SLOWER) <= 0.03 * PullCurve.SLOWER,
					"tuning Stary: the old pull's 0-100 %.2f s, the curve %.2f s slower ×%.2f (PullCurve.SLOWER %.2f)" % [r[100][0], game_100, slower, PullCurve.SLOWER])
			car.free()
			continue
		_expect(absf(r[50][0] - float(row[5])) <= TUNE_TOL * float(row[5]), "tuning %s: 0-50 in %.2f s (target %.1f)" % [row[1], r[50][0], row[5]])
		_expect(absf(r[100][0] - float(row[6])) <= TUNE_TOL * float(row[6]), "tuning %s: 0-100 in %.2f s (target %.1f)" % [row[1], r[100][0], row[6]])
		car.free()
	# The new steering (the default since F 2026-12-12, car.gd NEW_STEER) on the default slider
	# (settings.gd CHARACTER_DEFAULT 0.65); the DEV row's Stary step drives the old one (tighter at 100).
	var old_turn := _car("hatch", 0)
	old_turn.set_character(0.65)
	old_turn.set_tune(FeelTune.tune_of(0, 1, 0))
	var old100: float = (100.0 / 3.6) / old_turn.max_turn(100.0 / 3.6, 1.0)
	_expect(not old_turn.new_steer() and old100 < TURN_100.x, "tuning steering: the Stary step turns the old way (%.1f m at 100 km/h)" % old100)
	old_turn.free()
	var turn := _car("hatch", 0)
	turn.set_character(0.65)
	_expect(turn.new_steer(), "the new steering is the default")
	var r50: float = (50.0 / 3.6) / turn.max_turn(50.0 / 3.6, 1.0)
	var r100: float = (100.0 / 3.6) / turn.max_turn(100.0 / 3.6, 1.0)
	print("tuning steering: %.1f m at 50 km/h, %.1f m at 100" % [r50, r100])
	_expect(r50 >= TURN_50.x and r50 <= TURN_50.y, "tuning steering: %.1f m at 50 km/h (%.1f-%.1f)" % [r50, TURN_50.x, TURN_50.y])
	_expect(r100 >= TURN_100.x and r100 <= TURN_100.y, "tuning steering: %.1f m at 100 km/h (%.0f-%.0f)" % [r100, TURN_100.x, TURN_100.y])
	turn.free()
	# The new nitro: one burn from 60 km/h against none, on the 6 s curve.
	var gains: Array[float] = []
	for nitro: bool in [false, true]:
		var car := _car("hatch", 0)
		car.set_tune(FeelTune.tune_of(0, 0, 1))
		car.nitro_on = nitro
		var v := 60.0 / 3.6
		var t := 0.0
		while t < Car.TUNE_NITRO_BURN:
			v = car._pull(v, car.top_speed(), 1.0, 1.0 / 120.0)
			t += 1.0 / 120.0
		gains.append(v * 3.6)
		car.free()
	var gain: float = gains[1] - gains[0]
	print("tuning nitro: +%.1f km/h over %.1f s from 60 km/h" % [gain, Car.TUNE_NITRO_BURN])
	_expect(gain >= NITRO_GAIN.x and gain <= NITRO_GAIN.y, "tuning nitro: +%.1f km/h in its burn (%.0f-%.0f)" % [gain, NITRO_GAIN.x, NITRO_GAIN.y])


## One system (F 2026-12-13): every racer and police chaser armed by the race session drives the
## player's curve (race_p = PullCurve.P, its top × TOP through Ladder.class_top), and gets to 90 % of
## its straight's speed PullCurve.SLOWER times later than its old pull (± 3 %: its place against the
## player's car kept), never with a harder launch than the hatch; crazy drivers keep the old pull.
func _racers() -> void:
	var profiles: Array = [Ladder.DEFAULT_RACER, Ladder.FIRST_RACER, Ladder.FINAL_RACER, Ladder.KEBABULO_RACER, Ladder.POLICE]
	for i in Ladder.RUNGS.size():
		profiles.append(Ladder.racer(i))
	profiles.append_array(Ladder.CLUB)
	_expect(is_equal_approx(Ladder.class_top(0, 0), 30.0 * PullCurve.TOP), "racers: a D race's top is the hatch's on the curve")
	var worst := 0.0
	for prof: Dictionary in profiles:
		var d := Traffic.Driver.new()
		var top := Ladder.class_top(0, 0)
		RaceSession.arm_racer(d, prof.duplicate(), Vector2(1.0, 1.0), top, {}, 1)
		var share := float(prof["share"])
		var v0 := share * 30.0
		var old_t := PullCurve._time_to(float(prof["race_accel"]), PullCurve.OLD_P, v0, 0.9 * v0)
		var new_t := PullCurve._time_to(d.race_accel, d.race_p, d.race_top, 0.9 * v0)
		var stretch := new_t / old_t
		var capped := is_equal_approx(d.race_accel, PullCurve.A0)
		if not capped:
			worst = maxf(worst, absf(stretch / PullCurve.SLOWER - 1.0))
		# A top rung capped at the hatch's A0 (never a harder launch than the player's car) is slower.
		_expect(is_equal_approx(d.race_p, PullCurve.P) and d.race_top == top and d.race_accel <= PullCurve.A0 + 0.0001 \
				and (absf(stretch - PullCurve.SLOWER) <= 0.03 * PullCurve.SLOWER or (capped and stretch > PullCurve.SLOWER)),
				"racers: race_accel %.1f share %.2f on the curve: a0 %.2f, ×%.2f slower to 90 %% (want ×%.2f)" % [prof["race_accel"], share, d.race_accel, stretch, PullCurve.SLOWER])
	for prof: Dictionary in Ladder.CRAZY:
		var d := Traffic.Driver.new()
		RaceSession.arm_racer(d, prof.duplicate(), Vector2(1.0, 1.0), 30.0, {}, 1)
		_expect(d.race_p == 0.0 and d.race_accel == float(prof["race_accel"]), "racers: a crazy driver keeps the old pull (a town car)")
	print("racers: %d profiles on the shared curve, stretch within %.1f %% of ×%.2f" % [profiles.size(), worst * 100.0, PullCurve.SLOWER])


## The activity kit's two parts feel_tune.gd uses (activities.gd `busy`, `run_started`).
class FakeKit:
	extends RefCounted
	signal run_started(a: Object)
	var on := false

	func busy() -> bool:
		return on


## The snow's driving (car.gd `snow`, SNOW_*, SWING_*) on the stock hatch: the road's helpers here,
## the drift itself on the real car in `_snow_drive`.
func _snow() -> void:
	var c := _car("hatch", 0)
	c.set_character(Settings.CHARACTER_DEFAULT)
	var dry_g := c.road_grip()
	var dry_b := c.road_brake(0.15)
	c.wet = 1.0
	var wet_g := c.road_grip()
	var wet_b := c.road_brake(0.15)
	c.wet = 0.0
	_feed(c, 1.0)
	_expect(is_equal_approx(dry_g, 1.0) and is_equal_approx(dry_b, 1.0), "snow: a dry road keeps all its grip and brakes")
	_expect(c.road_grip() < wet_g and c.road_brake(0.15) < wet_b, "snow: less grip and brake than rain (%.2f / %.2f vs %.2f / %.2f)"
			% [c.road_grip(), c.road_brake(0.15), wet_g, wet_b])
	c.wet = 1.0
	_expect(is_equal_approx(c.road_grip(), 1.0 - Car.SNOW_GRIP), "snow: rain on snow takes the stronger loss, not both")
	c.wet = 0.0
	var stop := 1.0 / c.road_brake(0.15)
	_expect(stop >= 1.2 and stop <= 1.45, "snow: the stop is %.2f x dry's (about a third longer)" % stop)
	# The wheels spin from a stop; from SPIN_V the pull is dry's.
	var dry := _car("hatch", 0)
	var top := c.top_speed()
	_expect(c._pull(0.5, top, 1.0, 0.1) < dry._pull(0.5, top, 1.0, 0.1), "snow: no wheelspin from a stop")
	_expect(is_equal_approx(c._pull(Car.SPIN_V + 0.5, top, 1.0, 0.1), dry._pull(Car.SPIN_V + 0.5, top, 1.0, 0.1)),
			"snow: the pull over SPIN_V is not dry's")
	dry.free()
	# The drift's speed window: none at a crawl or on the motorway, full at city speed.
	_expect(Car.snow_window(Car.SWING_V) == 0.0 and Car.snow_window(50.0 / 3.6) == 1.0 and Car.snow_window(100.0 / 3.6) == 0.0,
			"snow: the drift's window is not none at %.0f km/h, full at 50, none at 100" % (Car.SWING_V * 3.6))
	# The slide's sideways grip at 50 km/h: the extra loss, floored, never looser than the floor.
	var g50 := c._arcade_decay(50.0 / 3.6, false)
	_expect(g50 >= Car.SNOW_SLIDE_MIN and g50 < c.grip * c.road_grip(), "snow: the slide's grip at 50 km/h is %.2f/s (from %.1f, floor %.1f)"
			% [g50, c.grip * c.road_grip(), Car.SNOW_SLIDE_MIN])
	_expect(is_equal_approx(c._arcade_decay(100.0 / 3.6, false), c.grip * c.road_grip()), "snow: the slide is looser at 100 km/h")
	# A stale throttle peak never reads as a fresh lift (the 11 Dec Codex review).
	var dt := 1.0 / 60.0
	var v := 50.0 / 3.6
	c.steer_now = 0.8
	c._swing_step(v, 0.7, 0.8, false, false, dt)
	for i in 9:
		c._swing_step(v, 0.1, 0.8, false, false, dt)
	_expect(c._swing_step(v, 0.0, 0.8, false, false, dt) == 0.0, "snow: a release after 10 ticks used a stale throttle peak")
	# No swing on the bike, in the drag, aiming (Point), in GROUNDED, on a dry road, or a light wheel.
	for k in 6:
		c._swing_clear(1.0, false)
		c.drag_fade = 0.6 if k == 0 else -1.0
		c.model = "bike" if k == 1 else "hatch"
		c.target_dir = Vector3.FORWARD if k == 2 else Vector3.ZERO
		c._was_aiming = false
		c.weighty = k == 3
		_feed(c, 0.0 if k == 4 else 1.0)
		var wheel := 0.3 if k == 5 else 0.8
		c.steer_now = wheel
		var got := 0.0
		for i in 60:
			got = maxf(got, absf(c._swing_step(v, 1.0, wheel, false, false, dt)))
		got = maxf(got, absf(c._swing_step(v, 0.0, wheel, false, false, dt)))
		_expect(got == 0.0, "snow: a swing of %.2f rad/s %s" % [got, ["in the drag", "on the bike", "aiming (Point)", "in GROUNDED", "on a dry road", "under SWING_STEER"][k]])
	c.free()


## Feeds the road's snow as the game does (weather.gd `feed_snow`), never by hand.
func _feed(c: Car, snow: float) -> void:
	var w := Weather.new()
	w.snow = snow
	w.feed_snow([c], false)
	w.free()


## The real car on a flat empty plane (car.gd `_physics_process` stepped by hand at 60 Hz, the
## default slider, no map): a run of `frames` steps from `kmh` straight ahead with `input`
## (Callable(c, frame) setting the controls), `hold` km/h the forward speed held (0 free). Returns
## per-step rows [slip deg (body to travel), forward km/h, swing rad/s, travel heading rad, ground m].
func _drive(snow: float, kmh: float, frames: int, input: Callable, hold := 0.0, id := "hatch", character := Settings.CHARACTER_DEFAULT) -> Array:
	var c := _car(id, 0)
	c.set_character(character)
	root.add_child(c)
	c.set_process(false)
	c.set_physics_process(false)
	c.global_position = Vector3.ZERO
	c.rotation.y = 0.0
	c.vel = -c.global_transform.basis.z * (kmh / 3.6)
	_feed(c, snow)
	var rows: Array = []
	var last := c.global_position
	for i in frames:
		input.call(c, i)
		c._physics_process(DT_SIM)
		var f := -c.global_transform.basis.z
		f.y = 0.0
		f = f.normalized()
		if hold > 0.0:
			# A dyno: the forward speed put back to `hold` each step (full lock bleeds speed, more on a
			# dry road than on snow), the sideways part left as the step made it.
			c.vel = f * (hold / 3.6) + (c.vel - f * c.vel.dot(f))
		var right := f.cross(Vector3.UP)
		var fwd := c.vel.dot(f)
		var side := c.vel.dot(right)
		var at := c.global_position
		var step := Vector2(at.x - last.x, at.z - last.z)
		last = at
		rows.append([rad_to_deg(atan2(absf(side), maxf(fwd, 0.01))), fwd * 3.6, c.swing, atan2(step.x, -step.y), step.length()])
	root.remove_child(c)
	c.free()  # (now: a car left in the tree till the frame's end would be the next run's wall)
	return rows


const DT_SIM := 1.0 / 60.0


## The mean of column `col` over rows [a, b).
func _mean(rows: Array, col: int, a: int, b: int) -> float:
	var t := 0.0
	for i in range(a, b):
		t += float(rows[i][col])
	return t / maxf(b - a, 1)


## The circle's radius over rows [a, b): ground travelled over the travel heading's turn.
func _radius(rows: Array, a: int, b: int) -> float:
	var turn := 0.0
	var dist := 0.0
	for i in range(a + 1, b):
		turn += absf(wrapf(float(rows[i][3]) - float(rows[i - 1][3]), -PI, PI))
		dist += float(rows[i][4])
	return dist / maxf(turn, 0.0001)


## F 2026-12-20, the snow drift (plan v2, Astra): on the real car, full gas and a full Classic wheel
## at a held speed, the tail hangs out on snow at city speed (dry stays dry), the circle about dry's,
## and the motorway calm; straight wheel and counter-steer catch it; a lift kicks it; a thumb release
## at 100 km/h adds next to nothing; Point never swings; left and right mirror.
func _snow_drive() -> void:
	var full := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.steer = 1.0
	var table := {}
	for kmh: float in [30.0, 50.0, 100.0]:
		for snow: float in [0.0, 1.0]:
			var r := _drive(snow, kmh, 300, full, kmh)
			table[[kmh, snow]] = [_mean(r, 0, 180, 300), _radius(r, 180, 300), _mean(r, 1, 180, 300)]
	print("snow drift (hatch, default slider, full wheel and gas, held speed): km/h  slip dry/snow  radius dry/snow")
	for kmh: float in [30.0, 50.0, 100.0]:
		var d: Array = table[[kmh, 0.0]]
		var s: Array = table[[kmh, 1.0]]
		print("  %3.0f  %5.1f / %5.1f deg  %5.1f / %5.1f m  (held %.0f / %.0f km/h)" % [kmh, d[0], s[0], d[1], s[1], d[2], s[2]])
		_expect(absf(float(d[2]) - kmh) < 2.0 and absf(float(s[2]) - kmh) < 2.0, "snow drive: %.0f km/h not held (%.0f / %.0f)" % [kmh, d[2], s[2]])
	var bands := {30.0: [5.0, 8.0, 7.0, 14.0, 0.85, 1.2], 50.0: [3.0, 5.0, 10.0, 16.0, 0.8, 1.15], 100.0: [1.2, 3.0, 1.5, 5.0, 0.9, 1.1]}
	for kmh: float in bands:
		var b: Array = bands[kmh]
		var d: Array = table[[kmh, 0.0]]
		var s: Array = table[[kmh, 1.0]]
		_expect(float(d[0]) >= b[0] and float(d[0]) <= b[1], "snow drive: dry slip at %.0f km/h is %.1f deg (%.1f-%.1f)" % [kmh, d[0], b[0], b[1]])
		_expect(float(s[0]) >= b[2] and float(s[0]) <= b[3], "snow drive: snow slip at %.0f km/h is %.1f deg (%.1f-%.1f)" % [kmh, s[0], b[2], b[3]])
		var ratio := float(s[1]) / float(d[1])
		_expect(ratio >= b[4] and ratio <= b[5], "snow drive: the snow circle at %.0f km/h is %.2f x dry's (%.2f-%.2f)" % [kmh, ratio, b[4], b[5]])
	# Free (no held speed) from 50 km/h: the slide shows within a second and the car keeps going.
	var free := _drive(1.0, 50.0, 60, full)
	_expect(float(free[59][0]) >= 8.0 and float(free[59][1]) >= 40.0, "snow drive: free from 50 km/h, after 1 s %.1f deg at %.0f km/h (8+ deg, 40+ km/h)" % [free[59][0], free[59][1]])
	# The wheel straight after 3 s of slide: caught.
	var centre := func(c: Car, i: int) -> void:
		c.throttle = 1.0
		c.steer = 1.0 if i < 180 else 0.0
	var r := _drive(1.0, 50.0, 225, centre, 50.0)
	var held := absf(float(r[179][2]))
	_expect(held > 0.1, "snow drive: no power slide held at 50 km/h (%.2f rad/s)" % held)
	_expect(absf(float(r[179 + 30][2])) < 0.1 * held and float(r[224][0]) < 2.0,
			"snow drive: wheel straight, swing %.2f of %.2f after 0.5 s, slip %.1f deg after 0.75 s (under 10 %%, 2 deg)" % [r[209][2], held, r[224][0]])
	# The same with the DEV „Czucie jazdy" Release step (quick_release, Classic only): still caught.
	var centre_quick := func(c: Car, i: int) -> void:
		c.quick_release = true
		centre.call(c, i)
	r = _drive(1.0, 50.0, 225, centre_quick, 50.0)
	_expect(absf(float(r[209][2])) < 0.1 * held and float(r[224][0]) < 2.0,
			"snow drive: quick release, swing %.2f after 0.5 s, slip %.1f deg after 0.75 s" % [r[209][2], r[224][0]])
	r = _drive(1.0, 50.0, 225, centre, 50.0)
	# Counter-steer: caught faster still.
	var counter := func(c: Car, i: int) -> void:
		c.throttle = 1.0
		c.steer = 1.0 if i < 180 else -1.0
	r = _drive(1.0, 50.0, 196, counter, 50.0)
	_expect(float(r[194][2]) * float(r[179][2]) <= 0.0 or absf(float(r[194][2])) < 0.1 * held,
			"snow drive: counter-steer leaves %.2f of %.2f rad/s after 0.25 s" % [r[194][2], held])
	# A lift at 50 km/h: about 10 deg more yaw in the next second, then caught.
	var lift := func(c: Car, i: int) -> void:
		c.throttle = 1.0 if i < 60 else 0.0
		c.steer = 0.8
	r = _drive(1.0, 50.0, 120, lift, 50.0)
	var extra := 0.0
	for i in range(60, 120):
		extra += absf(float(r[i][2])) * DT_SIM
	_expect(rad_to_deg(extra) >= 5.0 and rad_to_deg(extra) <= 16.0, "snow drive: a lift at 50 km/h swings %.1f deg in 1 s (5-16)" % rad_to_deg(extra))
	_expect(absf(float(r[119][2])) < 0.1, "snow drive: the lift's swing is %.2f rad/s after 1 s" % r[119][2])
	# 100 km/h: 0.2 s of full wheel then both thumbs off: next to no swing.
	var flick := func(c: Car, i: int) -> void:
		c.throttle = 1.0 if i < 12 else 0.0
		c.steer = 1.0 if i < 12 else 0.0
	r = _drive(1.0, 100.0, 72, flick)
	var fast := 0.0
	for row: Array in r:
		fast += absf(float(row[2])) * DT_SIM
	_expect(rad_to_deg(fast) < 1.0, "snow drive: a flick and release at 100 km/h swings %.2f deg (under 1)" % rad_to_deg(fast))
	# Point (aim 90 deg right, then let go): no swing at any time.
	var point := func(c: Car, i: int) -> void:
		c.throttle = 1.0
		c.target_dir = Vector3.RIGHT if i < 12 else Vector3.ZERO
		c.steer = 0.0
	r = _drive(1.0, 50.0, 90, point)
	var most := 0.0
	for row: Array in r:
		most = maxf(most, absf(float(row[2])))
	_expect(most == 0.0, "snow drive: Point aiming swings %.2f rad/s" % most)
	# Left mirrors right.
	var left := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.steer = -1.0
	r = _drive(1.0, 50.0, 300, left, 50.0)
	_expect(absf(_mean(r, 0, 180, 300) - float(table[[50.0, 1.0]][0])) < 0.3, "snow drive: left %.1f deg vs right %.1f" % [_mean(r, 0, 180, 300), table[[50.0, 1.0]][0]])
	# The sharpest slider end keeps going (Astra: v1 fell to 22 km/h in 2 s).
	r = _drive(1.0, 50.0, 120, full, 0.0, "hatch", 1.0)
	_expect(float(r[119][1]) >= 35.0 and float(r[119][0]) < 25.0, "snow drive: the sharpest slider after 2 s full lock: %.0f km/h, %.1f deg (35+, under 25)" % [r[119][1], r[119][0]])
	# DEV „Zima: drift": Mniej slides less than Gra, Mocno more.
	var steps: Array = []
	for k in FeelTune.SNOW.size():
		var tuned := func(c: Car, i: int) -> void:
			if i == 0:
				c.set_tune(FeelTune.tune_of(0, 0, 0, k))
			full.call(c, i)
		var rr := _drive(1.0, 50.0, 300, tuned, 50.0)
		steps.append(_mean(rr, 0, 180, 300))
	_expect(absf(float(steps[0]) - float(table[[50.0, 1.0]][0])) < 0.05 and float(steps[1]) < float(steps[0]) and float(steps[2]) > float(steps[0]),
			"snow drive: DEV Zima drift Gra/Mniej/Mocno slip %.1f / %.1f / %.1f deg" % steps)
	print("snow drift: free 1 s %.1f deg at %.0f km/h; lift %.1f deg; DEV Gra/Mniej/Mocno %.1f / %.1f / %.1f deg"
			% [free[59][0], free[59][1], rad_to_deg(extra), steps[0], steps[1], steps[2]])
