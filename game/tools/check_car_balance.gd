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
##  - every car for sale is worth its price (`_worth`);
##  - the garage's numbers are the car's own (upgrades.gd stats "high" → car.gd high_mult);
##  - the DEV „Strojenie jazdy" presets (feel_tune.gd, the driving feel rethink PR 1): step 0 is
##    today's car exactly; each speed step hits its 0-50 and 0-100 within TUNE_TOL; the new steering
##    turns the hatch on the default slider in TURN_50 m at 50 km/h and TURN_100 m at 100; the new
##    nitro gains NITRO_GAIN km/h over no nitro in its burn from 60 km/h;
##  - snow (car.gd `snow`, F 2026-12-11 "As planned"): less grip and brake than rain, the wheels spin
##    only from a stop (the pull is dry's from SPIN_V), a lift-off in a turn swings the tail and it is
##    caught within SWING_CAUGHT s; never in the drag, on the bike, aiming or under the road nitro;
##  - the Realnie winter (F 2026-12-22, plan v2 Astra 6.3) on the real car (`_snow_drive`): the target
##    card's bands, the gates, the stop sight, and a dry road that drives exactly as without it; the DEV
##    row „Zima: poślizg" only widens or narrows the slide; the wheels' spin is there at a launch alone.
## The table it prints is the PR's numbers (0-50, 60-100, distance to 90 %, top).
##   godot --headless --path game --script res://tools/check_car_balance.gd

const Car := preload("res://scripts/car.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const Ladder := preload("res://scripts/ladder.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const FeelTune := preload("res://scripts/feel_tune.gd")
const Controls := preload("res://scripts/drive_controls.gd")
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
## The rising chase's sight is judged at the zoom it was tuned for (Klasyczna is the default since F
## 2026-12-22; its own start zoom is judged in check_camera.gd `_classic_sight` and in `_stop_sight`).
const START_VIEW := FollowCamera.OLD_START_VIEW
const TUNE_TOL := 0.05
const TURN_50 := Vector2(10.0, 11.5)
const TURN_100 := Vector2(40.0, 48.0)
const NITRO_GAIN := Vector2(10.0, 17.0)
## ladder.gd car_class of each car at engine stages 0 to 3, pinned before the balance pass (the middle
## stages since 2027-01-01: a class that moves there changes the rivals and the pay of every owner).
const CLASSES := {"hatch": [0, 1, 1, 2], "bolonez": [0, 0, 1, 2], "paszat": [1, 2, 2, 3], "mjata": [1, 2, 2, 3], "kadilak": [1, 2, 2, 3],
		"gr86": [2, 3, 3, 3], "tt": [3, 3, 4, 4], "porsza": [3, 3, 4, 4], "bawarka": [3, 4, 4, 4], "mruczelago": [3, 4, 4, 4]}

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


## Metres aside a 90-degree corner takes from `kmh` in the players' hatch (Realnie), the wheel and GAS held all through.
func _corner(kmh: float) -> float:
	var car := _car("hatch", 0)
	car.set_handling(Car.Handling.GROUNDED)
	var thumbs := Controls.new()
	var dt := 1.0 / 60.0
	var v := kmh / 3.6
	var heading := 0.0
	var aside := 0.0
	while heading < PI / 2.0 and aside < 200.0:
		thumbs.drive(car, Vector2.RIGHT, true, {}, true, false, 0.0, dt)
		v = car._weighty_speed(v, car.top_speed() * car.throttle, car.throttle, false, dt)
		heading += car.max_turn(v, car.throttle) * dt
		aside += sin(heading) * v * dt
	car.free()
	return aside


func _init() -> void:
	print("car         st  top  0-50  60-100  to 90 %%   top in")
	for c: Dictionary in Upgrades.CARS:
		var id := str(c["id"])
		var runs: Array = []
		# The classes stay where they were, at every stage.
		var classes: Array = range(4).map(func(e: int) -> int:
			var s := Upgrades.stats(id, {"engine": e}, false)
			return Ladder.car_class(float(s["top_mult"]), float(s["pull"])))
		_expect(classes == CLASSES[id], "%s: classes %s, pinned %s" % [id, classes, CLASSES[id]])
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
			var st := Upgrades.stats(id, {"engine": stage}, false)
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
	_worth()
	_tyres()
	_borrowed()
	_racers()
	_tune_presets()
	_snow()
	_finish.call_deferred()


## The real-car winter drive needs the tree (the car's own collision box); then the verdict.
func _finish() -> void:
	await physics_frame
	_snow_drive()
	if _problems == 0:
		print("check_car_balance: OK (%d cars × 2 stages: launch, reach, knee, stages, classes, sight at top and in nitro; DEV tuning presets; snow; the Realnie winter on the real car)" % Upgrades.CARS.size())
	quit(0 if _problems == 0 else 1)


## Every car for sale is worth its price (2027-01-01: the 300 zł Bolonez was slower than the free hatch in
## everything, and the dearest car lost to a cheaper one over 1 km): each one beats the free hatch by 3 % at the
## launch, to 100 km/h, over 1 km or in the circle; none is worse than a cheaper car in all of them; the dearest is the quickest over 1 km.
func _worth() -> void:
	var rows: Array = []
	for c: Dictionary in Upgrades.CARS:
		if bool(c.get("retired", false)):
			continue
		var id := str(c["id"])
		var car := _car(id, 0)
		var run := _run(car)
		rows.append({"id": id, "price": int(c["price"]), "what": [float(run[50][0]), _kilometre(car), _circle(id, 0, true, 50.0 / 3.6), float(run[100][0])]})
		car.free()
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["price"] < b["price"])
	for r: Dictionary in rows:
		print("worth %-10s %4d zł: 0-50 %.2f s, 0-100 %.2f s, 1 km %.1f s, circle %.1f m" % [r["id"], r["price"], r["what"][0], r["what"][3], r["what"][1], r["what"][2]])
	for i in range(1, rows.size()):
		_expect(range(4).any(func(k: int) -> bool: return rows[i]["what"][k] <= 0.97 * rows[0]["what"][k]), "%s is no better than the free car in anything" % rows[i]["id"])
		for j in i:
			_expect(range(4).any(func(k: int) -> bool: return rows[i]["what"][k] < rows[j]["what"][k]), "%s is no better than the cheaper %s in anything" % [rows[i]["id"], rows[j]["id"]])
		_expect(i == rows.size() - 1 or rows[i]["what"][1] > rows[-1]["what"][1], "%s beats the dearest car over 1 km" % rows[i]["id"])


## Seconds over 1 km from a standstill, full gas.
func _kilometre(car: Car) -> float:
	var v := 0.0
	var t := 0.0
	var d := 0.0
	while d < 1000.0 and t < 90.0:
		v = car._pull(v, car.top_speed(), 1.0, 1.0 / 120.0)
		t += 1.0 / 120.0
		d += v / 120.0
	return t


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
				var r := _circle("hatch", level, realnie, kmh / 3.6)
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


## Lending and returning a bus uses the garage's tuning-before-model order.
func _borrowed() -> void:
	var stock := _tyred("hatch", 0, true)
	stock.set_model("ogorek")
	var car := _tyred("paszat", Upgrades.MAX_LEVEL, true)
	car.set_model("paszat")
	var turn := car.max_turn(12.0, 1.0)
	var grip := car.grip
	car.set_model("ogorek")
	_expect(is_equal_approx(car.max_turn(12.0, 1.0), stock.max_turn(12.0, 1.0)), "lent bus: the garage changed the turn")
	_expect(is_equal_approx(car.grip, stock.grip), "lent bus: the garage changed the grip")
	_expect(is_equal_approx(car._pull(12.0, car.top_speed(), 1.0, 0.1), stock._pull(12.0, stock.top_speed(), 1.0, 0.1)),
			"lent bus: the garage changed the pull")
	car.set_tuning(car.top_mult, car.accel_mult, car.grip_mult, car._high_tune, car.turn_mult)
	car.set_model("paszat")
	_expect(is_equal_approx(car.max_turn(12.0, 1.0), turn) and is_equal_approx(car.grip, grip),
			"returning the bus must restore the garage's turn and grip")
	stock.free()
	car.free()


func _tyred(id: String, level: int, realnie: bool) -> Car:
	var car: Car = Car.new()
	var st := Upgrades.stats(id, {"tyres": level}, false)
	car.set_feel(Upgrades.feel(id))
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]), float(st["turn"]))
	car.set_character(0.65, realnie)
	return car


## The radius (m) of car `id`'s circle at full lock and a steady `v` m/s, once it has settled.
func _circle(id: String, level: int, realnie: bool, v: float) -> float:
	var car := _tyred(id, level, realnie)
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
	# DEV „Czucie jazdy" (F 2026-12-13): every step round trips, Together is every part, the speed
	# rows keep the trial and the trial keeps the speed rows; refused while busy, cleared by a run.
	kit.on = false
	for i in FeelTune.TRIAL.size():
		_expect(FeelTune.pick(player, "feel_trial", i, kit) and int(FeelTune.state(player)["feel_trial"]) == i
				and FeelTune.trial.size() == (FeelTune.TRIAL[i][2] as Array).size(), "driving feel: step %d round trips" % i)
	_expect(FeelTune.trial.has_all(["arrows", "ahead", "bend"]), "driving feel: Together is every change")
	_expect(FeelTune.pick(player, "feel_speed", 2, kit) and FeelTune.trial_step == FeelTune.TRIAL.size() - 1
			and int(FeelTune.state(player)["feel_speed"]) == 2, "driving feel: the 0-100 row and the trial keep each other")
	_expect(FeelTune.trial_of(0).is_empty(), "driving feel: step 0 is the game exactly")
	# "Gas eases": GAS held round a street corner at 40 km/h fits a narrow street; on a straight, and without the trial, the gas is whole.
	var bends := [_corner(40.0), 0.0]
	FeelTune.clear(null, player)
	bends[1] = _corner(40.0)
	_expect(bends[0] < 12.0 and bends[1] > bends[0] * 2.0, "gas eases: a corner with GAS held takes %.1f m aside (%.1f without)" % bends)
	_expect(Controls.bend_gas(0.4, 30.0) == 1.0 and Controls.bend_gas(1.0, 5.0) == 1.0, "gas eases: whole gas near the middle and in a slow car")
	FeelTune.pick(player, "feel_trial", FeelTune.TRIAL.size() - 1, kit)
	kit.run_started.emit(null)
	_expect(FeelTune.trial.is_empty() and FeelTune.trial_step == 0 and player.tune.is_empty(), "driving feel: a run that starts puts the game back")
	kit.on = true
	_expect(not FeelTune.pick(player, "feel_trial", 2, kit) and FeelTune.trial.is_empty(), "driving feel: refused while an activity runs")
	# „Zima: poślizg" (the winter plan v2, part B): the steps round trip, the game's step leaves no key,
	# the other rows stay, and a run that starts puts the game back.
	kit.on = false
	for i in FeelTune.SNOW.size():
		_expect(FeelTune.pick(player, "feel_snow", i, kit) and int(FeelTune.state(player)["feel_snow"]) == i
				and player.tune.has("snow") == (i != FeelTune.SNOW_GAME), "winter row: step %d round trips" % i)
	_expect(FeelTune.pick(player, "feel_speed", 2, kit) and int(FeelTune.state(player)["feel_snow"]) == FeelTune.SNOW.size() - 1
			and FeelTune.pick(player, "feel_snow", 0, kit) and int(FeelTune.state(player)["feel_speed"]) == 2, "winter row: it and the 0-100 row keep each other")
	kit.run_started.emit(null)
	_expect(player.tune.is_empty() and int(FeelTune.state(player)["feel_snow"]) == FeelTune.SNOW_GAME, "winter row: a run that starts puts the game back")
	kit.on = true
	_expect(not FeelTune.pick(player, "feel_snow", 2, kit) and player.tune.is_empty(), "winter row: refused while an activity runs")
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


## The snow's road helpers and swing (car.gd `snow`, SNOW_*, SWING_*) on the stock hatch; the Realnie
## winter on the real car in `_snow_drive`.
func _snow() -> void:
	var c := _car("hatch", 0)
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
	# The swing's speed window: none at a crawl or on the motorway, full at city speed.
	_expect(Car.snow_window(Car.SWING_V) == 0.0 and Car.snow_window(50.0 / 3.6) == 1.0 and Car.snow_window(100.0 / 3.6) == 0.0,
			"snow: the swing's window is not none at %.0f km/h, full at 50, none at 100" % (Car.SWING_V * 3.6))
	# A stale throttle peak never reads as a fresh lift (the 11 Dec Codex review).
	var dt := 1.0 / 60.0
	var v := 50.0 / 3.6
	c.steer = 0.8
	c.steer_now = 0.8
	c._swing_step(v, 0.7, dt)
	for i in 9:
		c._swing_step(v, 0.1, dt)
	_expect(c._swing_step(v, 0.0, dt) == 0.0, "snow: a release after 10 ticks used a stale throttle peak")
	# A lift kicks; the brake stab on the same tick wins; caught within SWING_CAUGHT s off the gas.
	c._swing_step(v, 1.0, dt)
	var kick := c._swing_step(v, 0.0, dt)
	_expect(kick > 0.2 and kick <= Car.SWING_KICK, "snow: a lift-off at 50 km/h kicks %.2f rad/s (0.2-%.2f)" % [kick, Car.SWING_KICK])
	var t := 0.0
	while t < SWING_CAUGHT:
		c._swing_step(v, 0.0, dt)
		t += dt
	_expect(absf(c.swing) < 0.1 * kick, "snow: the swing is %.2f rad/s after %.1f s off the gas (caught under 10 %%)" % [c.swing, SWING_CAUGHT])
	c._swing_clear(1.0, false)
	c.braking = true
	var both := c._swing_step(v, 0.0, dt)
	c.braking = false
	_expect(both > kick, "snow: a brake stab with a lift kicks %.2f rad/s, the brake's (over the lift's %.2f)" % [both, kick])
	# The road nitro holds the gas: no lift while it burns, none when it ends.
	c._swing_clear(1.0, false)
	c.nitro_on = true
	var lit := absf(c._swing_step(v, 0.0, dt))
	c.nitro_on = false
	lit = maxf(lit, absf(c._swing_step(v, 0.0, dt)))
	_expect(lit == 0.0, "snow: a lift under the road nitro (or as it ends) swings %.2f rad/s" % lit)
	# No swing on the bike, in the drag, aiming (Point), along a wall's line, on a dry road, or a light wheel.
	for k in 6:
		c._swing_clear(1.0, false)
		c.drag_fade = 0.6 if k == 0 else -1.0
		c.set_model("bike" if k == 1 else "hatch")
		c.target_dir = Vector3.FORWARD if k == 2 else Vector3.ZERO
		c._wall_turn = k == 3
		_feed(c, 0.0 if k == 4 else 1.0)
		var wheel := 0.3 if k == 5 else 0.8
		c.steer = wheel
		c.steer_now = wheel
		var got := 0.0
		for i in 60:
			got = maxf(got, absf(c._swing_step(v, 1.0, dt)))
		got = maxf(got, absf(c._swing_step(v, 0.0, dt)))
		_expect(got == 0.0, "snow: a swing of %.2f rad/s %s" % [got, ["in the drag", "on the bike", "aiming (Point)", "along a wall's line", "on a dry road", "under SWING_STEER"][k]])
	c.free()


## Feeds the road's snow as the game does (weather.gd `feed_snow`), never by hand.
func _feed(c: Car, snow: float) -> void:
	var w := Weather.new()
	w.snow = snow
	w.feed_snow([c], false)
	w.free()


const DT_SIM := 1.0 / 60.0


## The real car on a flat empty plane (car.gd `_physics_process` stepped by hand at DT_SIM, no map, no
## forced speed): a run of `frames` steps from `kmh` straight ahead with `input` (Callable(c, frame)
## setting the controls), Realnie unless `realnie` is false, car `id` at engine stage 0 on slider
## `character`, tuned by `tune` (feel_tune.gd). Rows per completed step: [beta deg (signed, body to ground velocity), forward km/h,
## swing rad/s, travel heading rad, ground m, body heading rad (unwrapped), ground km/h].
func _drive(snow: float, kmh: float, frames: int, input: Callable, realnie := true, id := "hatch", character := Settings.CHARACTER_DEFAULT, tune := {}) -> Array:
	var c := _car(id, 0)
	c.set_tune(tune)
	c.set_character(character, realnie)
	_expect(c.weighty == realnie, "winter drive: %s is %s Realnie" % [id, "not" if realnie else "still"])
	root.add_child(c)
	c.set_process(false)
	c.set_physics_process(false)
	c.global_position = Vector3.ZERO
	c.rotation.y = 0.0
	c.vel = -c.global_transform.basis.z * (kmh / 3.6)
	c.forward_speed = kmh / 3.6
	_feed(c, snow)
	var rows: Array = []
	var last := c.global_position
	var head := 0.0
	var prev := 0.0
	for i in frames:
		input.call(c, i)
		c._physics_process(DT_SIM)
		var f := -c.global_transform.basis.z
		f.y = 0.0
		f = f.normalized()
		var flat := Vector3(c.vel.x, 0.0, c.vel.z)
		var at := c.global_position
		var step := Vector2(at.x - last.x, at.z - last.z)
		last = at
		head += wrapf(c.rotation.y - prev, -PI, PI)
		prev = c.rotation.y
		rows.append([rad_to_deg(atan2(flat.dot(f.cross(Vector3.UP)), flat.dot(f))), flat.dot(f) * 3.6, c.swing,
				atan2(step.x, -step.y), step.length(), head, flat.length() * 3.6])
	root.remove_child(c)
	c.free()  # (now: a car left in the tree till the frame's end would be the next run's wall)
	return rows


## The largest |beta| (deg) over rows [a, b) while going forward at `floor_kmh` or more.
func _peak(rows: Array, a: int, b: int, floor_kmh := 8.0) -> float:
	var m := 0.0
	for i in range(a, mini(b, rows.size())):
		if float(rows[i][1]) <= 0.0:
			break
		if float(rows[i][6]) >= floor_kmh:
			m = maxf(m, absf(float(rows[i][0])))
	return m


## The path's radius over rows [a, b): ground travelled over the travel heading's turn.
func _radius(rows: Array, a: int, b: int) -> float:
	var turn := 0.0
	var dist := 0.0
	for i in range(a + 1, b):
		turn += absf(wrapf(float(rows[i][3]) - float(rows[i - 1][3]), -PI, PI))
		dist += float(rows[i][4])
	return dist / maxf(turn, 0.0001)


## Seconds from the input change at row `from` (its own step counted) until |beta| stays under 3 deg
## for 0.15 s; -1 if never.
func _catch(rows: Array, from: int) -> float:
	for i in range(from, rows.size() - 9):
		var ok := true
		for j in range(i, i + 9):
			ok = ok and absf(float(rows[j][0])) < 3.0
		if ok:
			return (i - from + 1) * DT_SIM
	return -1.0


## Seconds until the forward speed first reaches `kmh` (-1 never).
func _reach(rows: Array, kmh: float) -> float:
	for i in rows.size():
		if float(rows[i][1]) >= kmh:
			return (i + 1) * DT_SIM
	return -1.0


## Metres to a stop braking straight from `kmh` on the car's own `_weighty_speed` (no reaction).
func _stop_m(c: Car, kmh: float) -> float:
	c._brake_build = 0.0
	var v := kmh / 3.6
	var d := 0.0
	while v > 0.5:
		v = c._weighty_speed(v, 0.0, 0.0, true, DT_SIM)
		d += v * DT_SIM
	return d


## Realnie winter (F 2026-12-22; plan v2 Astra 6.3 §10, the target card): the default hatch on the
## default slider, full snow through weather.gd, the real car, free speed. Full lock holds the tail at
## the car's allowance (no spin) on a line 1.2-1.4x dry's; a light wheel is nearly dry; a lift or a
## brake stab kicks and comes back; a held brake stays bounded; a straight wheel and a counter-steer
## catch it (the counter quicker, no pendulum); the stop and the launch are longer than dry's and
## within the card; the 100 km/h lane change stays calm; left mirrors right; the bike, the drag,
## reversing, contacts, walls and Point keep out; a trace of snow is a trace of change; and a dry road
## drives exactly as without any winter state.
func _snow_drive() -> void:
	var ceiling := rad_to_deg(Car.SNOW_HOLD)
	var full := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.steer = 1.0
	# Full lock and full gas from 30, 50 and 80: bounded at the allowance, never a spin.
	var dry50 := _drive(0.0, 50.0, 360, full)
	var line := "winter (hatch, Realnie, default slider), full lock slip at 1/3/6 s:"
	var snow50: Array = []
	for kmh: float in [30.0, 50.0, 80.0]:
		var r := _drive(1.0, kmh, 360, full)
		if kmh == 50.0:
			snow50 = r
		line += "  %.0f km/h %.1f/%.1f/%.1f" % [kmh, absf(r[59][0]), absf(r[179][0]), absf(r[359][0])]
		_expect(_peak(r, 0, 360) <= ceiling + 1.0, "winter: full lock from %.0f km/h reaches %.1f deg (at most the hold %.1f + 1)" % [kmh, _peak(r, 0, 360), ceiling])
		_expect(float(r[359][1]) > 20.0, "winter: full lock from %.0f km/h is at %.0f km/h after 6 s (it spun or stopped)" % [kmh, r[359][1]])
	print(line)
	var s1 := absf(float(snow50[59][0]))
	var s3 := absf(float(snow50[179][0]))
	var ratio := _radius(snow50, 120, 180) / _radius(dry50, 120, 180)
	_expect(s1 >= 12.0 and s1 <= 18.0 and s3 >= 15.0 and s3 <= 19.0, "winter: full lock from 50 slips %.1f deg at 1 s (12-18), %.1f at 3 s (15-19)" % [s1, s3])
	_expect(ratio >= 1.2 and ratio <= 1.4, "winter: the full-lock line is %.2f x dry's (1.2-1.4)" % ratio)
	# Left mirrors right.
	var left := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.steer = -1.0
	var lr := _drive(1.0, 50.0, 180, left)
	_expect(absf(absf(float(lr[59][0])) - s1) < 0.3 and absf(absf(float(lr[179][0])) - s3) < 0.3,
			"winter: left %.1f/%.1f deg vs right %.1f/%.1f" % [absf(lr[59][0]), absf(lr[179][0]), s1, s3])
	# A light wheel (0.5): nearly dry, same line.
	var half := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.steer = 0.5
	var hs := _drive(1.0, 50.0, 180, half)
	var hd := _drive(0.0, 50.0, 180, half)
	var hr := _radius(hs, 120, 180) / _radius(hd, 120, 180)
	_expect(_peak(hs, 0, 180) < 4.0 and absf(hr - 1.0) <= 0.1, "winter: a 0.5 wheel slips %.1f deg (under 4), line %.2f x dry's (within 10 %%)" % [_peak(hs, 0, 180), hr])
	# A lift and a six-tick brake stab at a 0.8 wheel: a visible kick, back to the allowance + 2 within 1 s.
	var lift := func(c: Car, i: int) -> void:
		c.throttle = 1.0 if i < 60 else 0.0
		c.steer = 0.8
	var stab := func(c: Car, i: int) -> void:
		c.throttle = 0.0 if i >= 60 and i < 66 else 1.0
		c.braking = i >= 60 and i < 66
		c.steer = 0.8
	var kicks: Array = []
	for k: int in 2:
		var r := _drive(1.0, 50.0, 150, lift if k == 0 else stab)
		var dr := _drive(0.0, 50.0, 150, lift if k == 0 else stab)
		var was := absf(float(r[59][0]))
		var top := _peak(r, 60, 150)
		var after := absf(float(r[119][0]))
		kicks.append([was, top, after])
		var what := "a lift" if k == 0 else "a brake stab"
		_expect(top - was >= 5.0 and top - was > _peak(dr, 60, 150) - absf(float(dr[59][0])),
				"winter: %s at a 0.8 wheel kicks from %.1f to %.1f deg (5+ more, more than dry's)" % [what, was, top])
		_expect(top <= ceiling + 7.0 and after <= ceiling + 2.0, "winter: %s peaks %.1f deg (at most %.1f), %.1f after 1 s (at most %.1f)" % [what, top, ceiling + 7.0, after, ceiling + 2.0])
	# A brake held in a bend (0.7 wheel and full lock): bounded while it still goes over 15 km/h.
	for w: float in [0.7, 1.0]:
		var ww := w
		var held := func(c: Car, i: int) -> void:
			c.throttle = 1.0 if i < 60 else 0.0
			c.braking = i >= 60
			c.steer = ww
		var r := _drive(1.0, 50.0, 240, held)
		_expect(_peak(r, 60, 240, 15.0) <= ceiling + 7.0, "winter: a brake held at a %.1f wheel slips %.1f deg over 15 km/h (at most %.1f)" % [w, _peak(r, 60, 240, 15.0), ceiling + 7.0])
	# The catch after 2 s of full lock: the wheel straight, or a -0.5 counter-steer (quicker); no pendulum.
	var catches: Array = []
	for m: float in [0.0, -0.5]:
		var mm := m
		var cat := func(c: Car, i: int) -> void:
			c.throttle = 1.0
			c.steer = 1.0 if i < 120 else mm
		var r := _drive(1.0, 50.0, 300, cat)
		catches.append(_catch(r, 120))
		if m == 0.0:
			var opp := 0.0
			for i in range(120, 180):
				if float(r[i][0]) * float(r[119][0]) < 0.0:
					opp = maxf(opp, absf(float(r[i][0])))
			_expect(opp <= 5.0, "winter: the straightened wheel swings %.1f deg the other way (at most 5)" % opp)
	_expect(float(catches[0]) >= 0.55 and float(catches[0]) <= 0.9, "winter: the straight wheel catches in %.2f s (0.55-0.9)" % catches[0])
	_expect(float(catches[1]) >= 0.3 and float(catches[1]) <= 0.55 and float(catches[1]) < float(catches[0]),
			"winter: the counter-steer catches in %.2f s (0.3-0.55, quicker than %.2f)" % [catches[1], catches[0]])
	# Stops: longer than dry's, about 14 m from 50; from 80 no longer than today's winter rule (the cars
	# the plan leaves alone keep it: the drag's car brakes as today).
	var cd := _car("hatch", 0)
	cd.set_character(Settings.CHARACTER_DEFAULT, true)
	var cs := _car("hatch", 0)
	cs.set_character(Settings.CHARACTER_DEFAULT, true)
	_feed(cs, 1.0)
	var today := _car("hatch", 0)
	today.set_character(Settings.CHARACTER_DEFAULT, true)
	_feed(today, 1.0)
	today.drag_fade = 0.6
	var stops: Array = []
	for kmh: float in [50.0, 80.0]:
		stops.append([_stop_m(cd, kmh), _stop_m(cs, kmh), _stop_m(today, kmh)])
	_expect(float(stops[0][1]) > 1.3 * float(stops[0][0]) and float(stops[0][1]) >= 13.0 and float(stops[0][1]) <= 15.5,
			"winter: the stop from 50 is %.1f m (dry %.1f; 13-15.5 and 1.3x dry)" % [stops[0][1], stops[0][0]])
	_expect(float(stops[1][1]) > float(stops[1][0]) and float(stops[1][1]) <= float(stops[1][2]) + 0.1,
			"winter: the stop from 80 is %.1f m (dry %.1f, today's winter %.1f: longer than dry, no longer than today)" % [stops[1][1], stops[1][0], stops[1][2]])
	for c: Car in [cd, cs, today]:
		c.free()
	# 0-30: slower than dry, 1.30-1.55 s.
	var go := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
	var t30 := _reach(_drive(1.0, 0.0, 180, go), 30.0)
	var d30 := _reach(_drive(0.0, 0.0, 180, go), 30.0)
	_expect(t30 > d30 and t30 >= 1.3 and t30 <= 1.55, "winter: 0-30 km/h in %.2f s (dry %.2f; 1.30-1.55)" % [t30, d30])
	# The 100 km/h lane change: under 2 deg, within 1 deg of dry's heading.
	var lc := func(c: Car, i: int) -> void:
		c.throttle = 1.0
		c.steer = 0.6 if i < 15 else (-0.6 if i < 30 else 0.0)
	var ls := _drive(1.0, 100.0, 120, lc)
	var ld := _drive(0.0, 100.0, 120, lc)
	var dh := rad_to_deg(absf(float(ls[119][5]) - float(ld[119][5])))
	_expect(_peak(ls, 0, 120) < 2.0 and dh < 1.0, "winter: the 100 km/h lane change slips %.2f deg (under 2), heading %.2f deg off dry's (under 1)" % [_peak(ls, 0, 120), dh])
	# Point aiming 90 deg at 50 km/h: no swing, bounded, and it gets there.
	var point := func(c: Car, _i: int) -> void:
		c.throttle = 1.0
		c.target_dir = Vector3.LEFT
	var pr := _drive(1.0, 50.0, 240, point)
	var swung := 0.0
	for row: Array in pr:
		swung = maxf(swung, absf(float(row[2])))
	_expect(swung == 0.0 and _peak(pr, 0, 240) <= ceiling + 2.0 and absf(rad_to_deg(float(pr[239][5])) - 90.0) < 10.0,
			"winter: Point aiming 90 deg swings %.2f rad/s, slips %.1f deg, heads %.0f deg after 4 s" % [swung, _peak(pr, 0, 240), rad_to_deg(float(pr[239][5]))])
	# A trace of snow is a trace of change (no jump at the first snowflake, SR06).
	var trace := _drive(0.001, 50.0, 180, full)
	_expect(absf(absf(float(trace[179][0])) - absf(float(dry50[179][0]))) < 0.3, "winter: a trace of snow slips %.1f deg at 3 s against dry's %.1f" % [absf(trace[179][0]), absf(dry50[179][0])])
	# The arcade handling keeps today's grip and gets the same swing: a lift kicks and is caught.
	var ar := _drive(1.0, 50.0, 150, lift, false)
	var arc := 0.0
	for i in range(60, 150):
		arc = maxf(arc, absf(float(ar[i][2])))
	_expect(arc > 0.2 and absf(float(ar[119][2])) < 0.1 * arc, "winter arcade: a lift swings %.2f rad/s, %.2f after 1 s" % [arc, absf(ar[119][2])])
	# The fleet: every garage car on its slider ends holds its own allowance.
	var worst := ""
	var most := 0.0
	for car: Dictionary in Upgrades.CARS:
		for ch: float in [0.0, 1.0]:
			var r := _drive(1.0, 50.0, 240, full, true, str(car["id"]), ch)
			var cap := rad_to_deg(Car.SNOW_HOLD * clampf(float(car.get("feel", {}).get("slide", 1.0)), Car.SNOW_TAIL_MIN, Car.SNOW_TAIL_MAX)) + 1.0
			if _peak(r, 0, 240) > most:
				most = _peak(r, 0, 240)
				worst = "%s %.0f" % [car["id"], ch]
			_expect(_peak(r, 0, 240) <= cap and float(r[239][1]) > 20.0, "winter: %s on slider %.0f slips %.1f deg (at most %.1f) at %.0f km/h"
					% [car["id"], ch, _peak(r, 0, 240), cap, r[239][1]])
	_slide_row(full, go)
	_spin()
	_gates()
	_dry_same()
	print("winter: full lock 1/3 s %.1f/%.1f deg, line %.2fx; lift %.1f->%.1f (+1 s %.1f); stab %.1f->%.1f (+1 s %.1f); catch %.2f / counter %.2f s; stop 50 %.1f (dry %.1f), 80 %.1f (dry %.1f, today %.1f) m; 0-30 %.2f (dry %.2f) s; lane change %.2f deg; fleet worst %.1f deg (%s)"
			% [s1, s3, ratio, kicks[0][0], kicks[0][1], kicks[0][2], kicks[1][0], kicks[1][1], kicks[1][2], catches[0], catches[1],
			stops[0][1], stops[0][0], stops[1][1], stops[1][0], stops[1][2], t30, d30, _peak(ls, 0, 120), most, worst])
	_stop_sight()


## The DEV row „Zima: poślizg" (feel_tune.gd SNOW): each step slides further than the one before, none
## spins (the loosest car included, at most SNOW_HOLD_TOP), and the launch and a dry road never notice it.
func _slide_row(full: Callable, go: Callable) -> void:
	var said: Array[String] = []
	var last := 0.0
	var launch := -1.0
	var dry := _drive(0.0, 50.0, 180, full)
	for i in FeelTune.SNOW.size():
		var tune := FeelTune.tune_of(0, 0, 0, i)
		var slid := absf(float(_drive(1.0, 50.0, 180, full, true, "hatch", Settings.CHARACTER_DEFAULT, tune)[179][0]))
		_expect(slid >= last + 3.0, "winter row %s: the hatch slides %.1f deg, not 3 more than %.1f" % [FeelTune.SNOW[i][1], slid, last])
		last = slid
		var loose := _drive(1.0, 50.0, 360, full, true, "porsza", 1.0, tune)
		_expect(_peak(loose, 0, 360) <= rad_to_deg(Car.SNOW_HOLD_TOP) + 1.0 and float(loose[359][1]) > 20.0,
				"winter row %s: the Porsza slides %.1f deg at %.0f km/h (at most %.1f, no spin)" % [FeelTune.SNOW[i][1], _peak(loose, 0, 360), loose[359][1], rad_to_deg(Car.SNOW_HOLD_TOP) + 1.0])
		var t30 := _reach(_drive(1.0, 0.0, 180, go, true, "hatch", Settings.CHARACTER_DEFAULT, tune), 30.0)
		_expect(launch < 0.0 or t30 == launch, "winter row %s: 0-30 in %.2f s, not %.2f" % [FeelTune.SNOW[i][1], t30, launch])
		launch = t30
		_expect(_drive(0.0, 50.0, 180, full, true, "hatch", Settings.CHARACTER_DEFAULT, tune) == dry, "winter row %s: it changes a dry road" % FeelTune.SNOW[i][1])
		said.append("%s %.1f (Porsza %.1f)" % [FeelTune.SNOW[i][1], slid, _peak(loose, 0, 360)])
	print("winter row, full lock from 50 at 3 s: %s deg" % ", ".join(said))


## The wheels' spin the engine is heard by (car.gd `spin`): up at a snowy launch, gone by SPIN_V, on the
## brake, off the gas and after a relocation, and never on a dry road.
func _spin() -> void:
	for snow: float in [1.0, 0.0]:
		var seen: Array[float] = []
		_drive(snow, 0.0, 240, func(c: Car, i: int) -> void:
			seen.append(c.spin)  # (the step before's)
			c.throttle = 1.0 if i < 20 or i >= 60 else 0.0
			c.braking = i >= 30 and i < 40)
		var most: float = seen.max()
		if snow == 0.0:
			_expect(most == 0.0, "winter: the wheels spin %.2f on a dry road" % most)
			continue
		_expect(seen[2] > 0.8 and most <= 1.0, "winter: the launch spins the wheels %.2f (0.8-1)" % seen[2])
		_expect(seen[21] == 0.0 and seen[35] == 0.0, "winter: the wheels spin off the gas or on the brake (%.2f, %.2f)" % [seen[21], seen[35]])
		_expect(seen[239] == 0.0, "winter: the wheels still spin %.2f after 3 s of gas" % seen[239])


## The winter's gates on the hold itself: it never raises the yaw or flips it, a counter-steer passes,
## and it keeps out of the bike, the drag, reversing, a contact and a wall's line.
func _gates() -> void:
	var c := _car("hatch", 0)
	c.set_character(Settings.CHARACTER_DEFAULT, true)
	root.add_child(c)
	c.set_process(false)
	c.set_physics_process(false)
	_feed(c, 1.0)
	var fwd := Vector3.FORWARD
	var bad := 0
	for lead_deg: float in [-30.0, 0.0, 10.0, 17.0, 25.0, 60.0]:
		for path: float in [-1.0, 0.0, 0.5, 2.0]:
			for rate: float in [-2.0, -0.3, 0.3, 2.0]:
				# The travel `lead_deg` to the outside of a turn the `rate` way.
				c.vel = fwd.rotated(Vector3.UP, -signf(rate) * deg_to_rad(lead_deg)) * 14.0
				c._snow_path_rate = path
				var out := c._snow_hold(rate, fwd, 14.0)
				if absf(out) > absf(rate) or out * rate < 0.0 or (lead_deg <= 0.0 and out != rate):
					bad += 1
	_expect(bad == 0, "winter: the hold raised, flipped or touched a counter-steer's yaw %d times" % bad)
	c.vel = fwd.rotated(Vector3.UP, -deg_to_rad(40.0)) * 14.0
	c._snow_path_rate = 0.0
	_expect(c._snow_hold(2.0, fwd, 14.0) < 2.0, "winter: the hold does not hold a 40 deg lead")
	_expect(c._snow_hold(2.0, fwd, -3.0) == 2.0, "winter: the hold acts going backwards")
	c._contact = 0.2
	_expect(c._snow_hold(2.0, fwd, 14.0) == 2.0, "winter: the hold acts in a contact")
	c._contact = 0.0
	c._wall_turn = true
	_expect(c._snow_hold(2.0, fwd, 14.0) == 2.0, "winter: the hold acts on a wall's line")
	c._wall_turn = false
	c.drag_fade = 0.6
	_expect(c._snow_hold(2.0, fwd, 14.0) == 2.0 and c.grounded_brake(5.0) == c.road_brake(0.25), "winter: the hold or the brakes reach the drag")
	c.drag_fade = -1.0
	c.set_model("bike")
	_expect(c.weighty and c._snow_hold(2.0, fwd, 14.0) == 2.0 and c.grounded_brake(5.0) == c.road_brake(0.25)
			and is_equal_approx(c._pull(0.5, 20.0, 1.0, 0.1) - 0.5, (1.0 - Car.SNOW_SPIN * (1.0 - 0.5 / Car.SPIN_V)) * (c._pull_dry(0.5, 20.0, 1.0, 0.1) - 0.5)),
			"winter: the coffee job's bike (weighty) gets the hold, the brakes or the launch")
	c.set_model("hatch")
	_expect(c.grounded_brake(5.0) < c.road_brake(0.25) and c.grounded_brake(25.0) == 1.0, "winter: Realnie's brakes are %.2f at 18 km/h, %.2f at 90" % [c.grounded_brake(5.0), c.grounded_brake(25.0)])
	# A relocation or a reset clears the winter's passing state.
	c.swing = 0.4
	c._snow_path_rate = 1.0
	c._wall_turn = true
	c.reset_motion()
	_expect(c.swing == 0.0 and c._snow_path_rate == 0.0 and not c._wall_turn, "winter: a reset keeps the swing or the measured turn")
	c.swing = 0.4
	c._snow_path_rate = 1.0
	c.spin = 0.5
	c.relocate(Transform3D.IDENTITY)
	_expect(c.swing == 0.0 and c._snow_path_rate == 0.0 and c.spin == 0.0, "winter: a relocation keeps the swing, the measured turn or the wheels' spin")
	for k in 2:
		c.swing = 0.4
		c._snow_path_rate = 1.0
		if k == 0:
			c.set_character(1.0, true)
		else:
			c.set_model("bawarka")
		_expect(c.swing == 0.0 and c._snow_path_rate == 0.0, "winter: a %s change keeps the swing or the measured turn" % ["handling", "vehicle"][k])
	root.remove_child(c)
	c.free()
	# Every 0.6 s window of a full-lock reverse on snow turns as dry's (the hold is forward only).
	var rev := func(car: Car, i: int) -> void:
		car.braking = true
		car.steer = 1.0 if i > 30 else 0.0
	var rs := _drive(1.0, 0.0, 150, rev)
	var rd := _drive(0.0, 0.0, 150, rev)
	_expect(float(rs[149][1]) < -1.0 and absf(float(rs[149][5]) - float(rd[149][5])) < deg_to_rad(15.0),
			"winter: reversing at full lock turns %.0f deg on snow against %.0f dry" % [rad_to_deg(rs[149][5]), rad_to_deg(rd[149][5])])


## Dry identity (plan v2 "Dry identity proof"): on a dry road the winter's private state (the measured
## turn, the tail share, the swing and the pedals' history) poisoned every step changes nothing: the
## same inputs give the same position, heading and velocity, Realnie and arcade, Classic and Point.
## (The PR also compared these traces against origin/main's car.gd: identical.)
func _dry_same() -> void:
	var differ := 0
	for realnie: bool in [true, false]:
		for point: bool in [false, true]:
			var runs: Array = []
			for poison: bool in [false, true]:
				var c := _car("hatch", 0)
				c.set_character(Settings.CHARACTER_DEFAULT, realnie)
				root.add_child(c)
				c.set_process(false)
				c.set_physics_process(false)
				c.global_position = Vector3.ZERO
				var out := PackedFloat64Array()
				for i in 600:
					c.wet = 1.0 if i >= 300 else 0.0
					c.throttle = 0.0 if i % 100 > 80 else 1.0
					c.braking = i % 100 > 90
					if point:
						var a := float(i / 75) * 1.1
						c.target_dir = Vector3(-sin(a), 0.0, -cos(a))
					else:
						c.steer = 1.0 if i % 120 < 50 else (-0.6 if i % 120 < 70 else 0.0)
					if poison:
						c._snow_path_rate = 9.0
						c._snow_tail = 1.5
						c.swing = 0.5
						c._gas_peak = 1.0
						c._brake_was = false
					c._physics_process(DT_SIM)
					var x := c.global_transform
					out.append_array([x.origin.x, x.origin.z, x.basis.z.x, x.basis.z.z, c.vel.x, c.vel.z, c.yaw_rate, c.steer_now])
				runs.append(out)
				root.remove_child(c)
				c.free()
			if runs[0] != runs[1]:
				differ += 1
	_expect(differ == 0, "winter: the winter's state changed %d dry drives" % differ)


## Realnie's stop against the rising chase (plan v2 §6, "stopping-sight ownership"), at every car's
## stage-3 top with and without nitro: the dry deficit (the camera's and the balance's, reported only),
## winter's addition, and the change against today's winter rule, which must never grow above 80 km/h.
func _stop_sight() -> void:
	var worst_dry := 0.0
	var worst_add := 0.0
	var worse := 0
	for cfg: Dictionary in Upgrades.CARS:
		var id := str(cfg["id"])
		var cars: Array = []
		for k in 3:
			var c := _car(id, 3)
			c.set_character(Settings.CHARACTER_DEFAULT, true)
			_feed(c, 0.0 if k == 0 else 1.0)
			c.drag_fade = 0.6 if k == 2 else -1.0  # (today's rule: the drag's car keeps road_brake(0.25))
			cars.append(c)
		for nitro: bool in [false, true]:
			var c0: Car = cars[0]
			c0.nitro_on = nitro
			var v: float = c0.top_speed()
			c0.nitro_on = false
			var size := START_VIEW + clampf(FollowCamera.sight_size(v * 3.6, FollowCamera.RISE_HIGH) - START_VIEW, 0.0, FollowCamera.sight_cap(START_VIEW, v * 3.6))
			var ahead := size * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(FollowCamera.RISE_HIGH))
			var m: Array = []
			for c: Car in cars:
				m.append(_stop_m(c, v * 3.6) + REACTION * v)
			worst_dry = maxf(worst_dry, float(m[0]) - ahead)
			worst_add = maxf(worst_add, float(m[1]) - float(m[0]))
			if v * 3.6 >= 80.0 and float(m[1]) > float(m[2]) + 0.1:
				worse += 1
				print("check_car_balance: winter stop %s%s at %.0f km/h: %.1f m against today's %.1f" % [id, " nitro" if nitro else "", v * 3.6, m[1], m[2]])
		for c: Car in cars:
			c.free()
	# At town speed the winter stop fits what the start zoom shows.
	var town := _car("hatch", 0)
	town.set_character(Settings.CHARACTER_DEFAULT, true)
	_feed(town, 1.0)
	var v50 := 50.0 / 3.6
	var ahead50 := minf(START_VIEW * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(FollowCamera.RISE_HIGH)), FollowCamera.road_ahead(FollowCamera.START_VIEW))
	var stop50 := _stop_m(town, 50.0) + REACTION * v50
	town.free()
	_expect(stop50 <= ahead50, "winter: the stop from 50 km/h with reaction is %.1f m, the start zoom shows %.1f" % [stop50, ahead50])
	_expect(worse == 0, "winter: %d stage-3 stops are longer than today's winter" % worse)
	print("winter stop sight: Realnie dry worst deficit %.1f m (camera and balance owners), winter adds up to %.1f m, none longer than today's winter above 80 km/h; 50 km/h %.1f of %.1f m"
			% [worst_dry, worst_add, stop50, ahead50])
