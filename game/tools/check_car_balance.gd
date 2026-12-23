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
##    caught within SWING_CAUGHT s, held longer on the brake, never on steady gas, in the drag or on
##    the bike, and a dry road (snow 0) is today's car.
## The table it prints is the PR's numbers (0-50, 60-100, distance to 90 %, top).
##   godot --headless --path game --script res://tools/check_car_balance.gd

const Car := preload("res://scripts/car.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const Ladder := preload("res://scripts/ladder.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const FeelTune := preload("res://scripts/feel_tune.gd")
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
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]), float(st["turn"]))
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
	_tyres()
	_racers()
	_tune_presets()
	_snow()
	if _problems == 0:
		print("check_car_balance: OK (%d cars × 2 stages: launch, reach, knee, stages, classes, sight at top and in nitro; DEV tuning presets; snow)" % Upgrades.CARS.size())
	quit(0 if _problems == 0 else 1)


## Mirek's tyres turn the car (whole-game audit 2026-12-21: three levels, 560 zł, left the turning circle as
## it was). The circle really driven at full lock, slide included (car.gd `_grounded_grip` in Realnie), gets
## smaller with every level, the first the most; at parking speed nothing changes. And a fast corner costs
## no more for it: the sideways pull over `corner_share` stays the plain hatch's, in every car.
func _tyres() -> void:
	for realnie: bool in [false, true]:
		var what := "Realnie" if realnie else "Classic"
		for kmh: float in [50.0, 100.0]:
			var last := INF
			var said: Array[String] = []
			for level in Upgrades.MAX_LEVEL + 1:
				var r := _circle(level, realnie, kmh / 3.6)
				said.append("%.1f" % r)
				var most := last * (0.94 if level == 1 else 0.98)
				_expect(level == 0 or r <= most, "tyres %d, %s, %.0f km/h: a %.1f m turn (%.1f before)" % [level, what, kmh, r, last])
				last = r
			print("tyres %s at %.0f km/h: %s m" % [what, kmh, " → ".join(said)])
		var stock := _tyred("hatch", 0, realnie)
		var worn := _tyred("hatch", Upgrades.MAX_LEVEL, realnie)
		_expect(is_equal_approx(stock.max_turn(15.0 / 3.6, 1.0), worn.max_turn(15.0 / 3.6, 1.0)), "tyres, %s: a slow turn changed" % what)
		var felt := 60.0 / 3.6 * stock.max_turn(60.0 / 3.6, 1.0)
		for c: Dictionary in Upgrades.CARS:
			var car := _tyred(str(c["id"]), Upgrades.MAX_LEVEL, realnie)
			var lat := 60.0 / 3.6 * car.max_turn(60.0 / 3.6, 1.0) / car.corner_share()
			_expect(lat <= felt + 0.01, "%s on level 3 tyres, %s: a corner feels like %.1f m/s² (hatch %.1f)" % [c["id"], what, lat, felt])
			car.free()
		stock.free()
		worn.free()


func _tyred(id: String, level: int, realnie: bool) -> Car:
	var car: Car = Car.new()
	var st := Upgrades.stats(id, {"tyres": level}, false)
	car.set_feel(Upgrades.feel(id))
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]), float(st["turn"]))
	car.set_character(0.65, realnie)
	return car


## The radius (m) of the hatch's circle at full lock and a steady `v` m/s, once it has settled.
func _circle(level: int, realnie: bool, v: float) -> float:
	var car := _tyred("hatch", level, realnie)
	var dt := 1.0 / 120.0
	var nose := 0.0
	var vel := Vector3(0.0, 0.0, -v)
	var turned := 0.0
	var path := 0.0
	for i in 480:
		nose += car.max_turn(v, 1.0) * dt
		var fwd := Vector3.FORWARD.rotated(Vector3.UP, nose)
		var lateral := vel - fwd * vel.dot(fwd)
		lateral = car._grounded_grip(lateral, 0.0, dt) if realnie else lateral * exp(-car.grip * dt)
		var next := fwd * v + lateral
		if i >= 240:
			turned += absf(vel.signed_angle_to(next, Vector3.UP))
			path += next.length() * dt
		vel = next
	car.free()
	return path / turned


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


## The snow's driving (car.gd `snow`, SNOW_*, SWING_*) on the stock hatch.
func _snow() -> void:
	var c := _car("hatch", 0)
	var dry_g := c.road_grip()
	var dry_b := c.road_brake(0.15)
	c.wet = 1.0
	var wet_g := c.road_grip()
	var wet_b := c.road_brake(0.15)
	c.wet = 0.0
	c.snow = 1.0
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
	# A lift-off in a turn at 50 km/h swings the tail, caught within SWING_CAUGHT s.
	var dt := 1.0 / 60.0
	var v := 50.0 / 3.6
	c.steer_now = 0.6
	c._swing_step(1.0, v, 0.7, false, dt)
	for i in 9:
		c._swing_step(1.0, v, 0.1, false, dt)
	_expect(c._swing_step(1.0, v, 0.0, false, dt) == 0.0, "snow: a release after 10 ticks used a stale throttle peak")
	c._swing_step(1.0, v, 1.0, false, dt)
	var kick := c._swing_step(1.0, v, 0.0, false, dt)
	_expect(kick > 0.2 and kick <= Car.SWING_KICK, "snow: a lift-off at 50 km/h kicks %.2f rad/s (0.2-%.1f)" % [kick, Car.SWING_KICK])
	var t := 0.0
	while t < SWING_CAUGHT:
		c._swing_step(1.0, v, 0.0, false, dt)
		t += dt
	_expect(absf(c.swing) < 0.1 * kick, "snow: the swing is %.2f rad/s after %.1f s off the gas (caught under 10 %%)" % [c.swing, SWING_CAUGHT])
	# On the brake it stays out longer (a spin is the player's).
	c.swing = 0.0
	c._swing_step(1.0, v, 0.0, false, dt)
	var stab := c._swing_step(1.0, v, 0.0, true, dt)
	t = 0.0
	while t < SWING_CAUGHT:
		c._swing_step(1.0, v, 0.0, true, dt)
		t += dt
	_expect(stab > kick and absf(c.swing) > 0.25 * stab, "snow: held on the brake the swing is %.2f of %.2f rad/s after %.1f s" % [c.swing, stab, SWING_CAUGHT])
	# Steady gas through a corner: no swing; nor in the drag, on the bike, under SWING_V or on a dry road.
	c.swing = 0.0
	for i in 120:
		c._swing_step(1.0, v, 1.0, false, dt)
	_expect(c.swing == 0.0, "snow: steady gas through a corner swings the tail")
	for k in 4:
		c.swing = 0.0
		c._swing_step(1.0, v, 1.0, false, dt)
		c.drag_fade = 0.6 if k == 0 else -1.0
		c.model = "bike" if k == 1 else "hatch"
		c.snow = 0.0 if k == 3 else 1.0
		var low := Car.SWING_V - 1.0 if k == 2 else v
		_expect(c._swing_step(1.0, low, 0.0, true, dt) == 0.0, "snow: a swing %s" % ["in the drag", "on the bike", "under SWING_V", "on a dry road"][k])
	c.free()
