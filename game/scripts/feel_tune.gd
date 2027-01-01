## Driving feel rethink PR 1 (F 2026-12-10: "0-100, max speed, how it behaves on a change of direction,
## the steering's sensitivity, different cars ... make the research how arcade games do it"; the final
## design: https://claude.ai/artifact/AWsjmLDCMLYjuejEyhkEQx): the DEV page's „Strojenie jazdy" rows,
## so F can feel the new speed curve, steering and nitro on the phone before they become the game's.
## Each row's step 0 is the game's own car exactly (since F 2026-12-12 that steers the new way; the
## steering row's step 1 drives the old one), but the winter row's, which runs from less to more (SNOW_GAME); nothing is saved (a relaunch drives the game's car again).
## The presets write car.gd `tune` (set_tune); check_car_balance.gd holds them to their targets.
extends RefCounted

## The kit that puts today's car back when a run starts (connected once, at the first pick).
static var _watched: Object = null
## The rows' keys (settings_panel.gd DEV page, main.gd `_on_setting`).
const KEYS := ["feel_speed", "feel_turn", "feel_nitro", "feel_trial", "feel_snow"]
## „0-100": the game's car (since F 2026-12-13 the shared 6 s curve, pull_curve.gd: 0-50 / 0-100
## 1.8 / 6.0 s to a 116 km/h top), the old pull to compare (a0 -1: `tune.curve` false, 108 km/h),
## then the stock hatch's 1.5 / 5.0 s (the first plan) and 2.4 / 7.8 s (Astra's), to 116 km/h.
## [label pl, label en, a0 (m/s²), p, top multiplier, 0-50 target s, 0-100 target s]; fitted on the
## real `_pull` at 120 Hz.
const SPEED := [
	["Gra 6 s", "Game 6 s", 0.0, 0.0, 1.0, 1.8, 6.0],
	["Stary", "Old", -1.0, 0.0, 1.0, 0.0, 0.0],
	["5 s", "5 s", 11.3, 1.2, 116.0 / 108.0, 1.5, 5.0],
	["7,8 s", "7.8 s", 6.9, 1.3, 116.0 / 108.0, 2.4, 7.8],
]
## „Skręt": the new steering (the default since F 2026-12-12, car.gd NEW_STEER: TUNE_LAT, TUNE_STEER,
## TUNE_UNWIND), or the old one to compare (`tune.turn` false).
const TURN := [["Nowy", "New"], ["Stary", "Old"]]
## „Nitro": today, or the design's (car.gd TUNE_NITRO_*).
const NITRO := [["Teraz", "Today"], ["Nowe", "New"]]
## „Zima: poślizg" (F 2026-12-22, the winter plan v2, part B): how far Realnie's tail may step out on snow,
## a multiplier on car.gd SNOW_HOLD (17 deg on the hatch; `tune.snow`). Only the angle: the launch and the
## brakes stay the game's, so what F feels is one thing. [label pl, label en, multiplier]
const SNOW := [["Mniej", "Less", 0.75], ["Gra", "Game", 1.0], ["Mocno", "More", 1.35]]
## The winter row's step that is the game (no `snow` key in the tuning).
const SNOW_GAME := 1


## „Czucie jazdy" (F 2026-12-13, the controls + camera plan's first phone trial, Astra 6.3:
## https://claude.ai/artifact/MrgTrkjbssjEbttqsinCio): Classic-driving experiments to feel one by one,
## then together. Step 0 is the game exactly. The slider's fixed centre and the quicker release started
## here and became the game's on F 2026-12-22 (hud.gd `_strip_to`, car.gd RELEASE_LET). Each step names
## the parts it turns on:
## arrows: a tap starts softer and a held arrow reaches full lock sooner, and a reversal after a
##   hold gets full opposite lock in ARROW_FLIP s (drive_controls.gd `_arrow_share`);
## ahead: the camera's look-ahead grows at most TRIAL_LEAD_RATE of the view a second (follow_camera.gd
##   `lead_rate`; the car only, never the helicopter).
## bend: the gas eases by itself while the wheel is turned far (drive_controls.gd BEND_FROM).
## [label pl, label en, parts]
const TRIAL := [
	["Gra", "Game", []],
	["Przyciski", "Arrows", ["arrows"]],
	["Kamera", "Ahead", ["ahead"]],
	["Luz gazu", "Gas eases", ["bend"]],
	["Razem", "Together", ["arrows", "ahead", "bend"]],
]
## The trial's step this session (0: the game) and its parts ({part: true}); drive_controls.gd and
## main.gd read `trial` live, so `clear` puts all of them back at once.
static var trial_step := 0
static var trial := {}


## The step lists for the panel's sliders, by key.
static func options(key: String) -> Array:
	var rows: Array = {"feel_speed": SPEED, "feel_turn": TURN, "feel_nitro": NITRO, "feel_snow": SNOW}.get(key, TRIAL)
	var out: Array = []
	for r: Array in rows:
		out.append([r[0], r[1]])
	return out


## The `tune` dictionary for the four steps (speed, turn, nitro, snow).
static func tune_of(speed: int, turn: int, nitro: int, snow := SNOW_GAME) -> Dictionary:
	var t := {}
	var s: Array = SPEED[clampi(speed, 0, SPEED.size() - 1)]
	if float(s[2]) < 0.0:
		t["curve"] = false
	elif float(s[2]) > 0.0:
		t["a0"] = float(s[2])
		t["p"] = float(s[3])
		t["top"] = float(s[4])
	if turn > 0:
		t["turn"] = false
	if nitro > 0:
		t["nitro"] = true
	if snow != SNOW_GAME:
		t["snow"] = float(SNOW[clampi(snow, 0, SNOW.size() - 1)][2])
	return t


## The steps a car's `tune` stands at, by key (for the panel's sync).
static func state(car: Object) -> Dictionary:
	var t: Dictionary = car.tune if car != null else {}
	var speed := 0
	for i in SPEED.size():
		if float(SPEED[i][2]) > 0.0 and is_equal_approx(float(t.get("a0", 0.0)), float(SPEED[i][2])):
			speed = i
		elif float(SPEED[i][2]) < 0.0 and not bool(t.get("curve", true)):
			speed = i
	var snow := SNOW_GAME
	for i in SNOW.size():
		if is_equal_approx(float(t.get("snow", 1.0)), float(SNOW[i][2])):
			snow = i
	return {"feel_speed": speed, "feel_turn": 0 if bool(t.get("turn", true)) else 1, "feel_nitro": int(t.get("nitro", false)),
			"feel_trial": trial_step, "feel_snow": snow}


## The parts of trial step `step` ({part: true}; {} for the game).
static func trial_of(step: int) -> Dictionary:
	var out := {}
	for part: String in TRIAL[clampi(step, 0, TRIAL.size() - 1)][2]:
		out[part] = true
	return out


## Sets the „Czucie jazdy" step (the session's; `clear` and a run's start put 0 back).
static func set_trial(step: int) -> void:
	trial_step = clampi(step, 0, TRIAL.size() - 1)
	trial = trial_of(trial_step)


## A row moved: `key` to step `value` on the player's car. The audit (2026-12-10): the DEV page is
## everyone's, so nothing timed is ever driven tuned: a row does nothing while an activity of the kit
## (races, jobs, the drag, Tajny klient...) is on, and any run that starts puts today's car back.
## False when it was refused (main.gd syncs the panel back).
static func pick(car: Object, key: String, value: int, activities: Object = null) -> bool:
	if car == null:
		return false
	if activities != null:
		if activities.busy():
			return false
		if _watched != activities:
			_watched = activities
			activities.run_started.connect(clear.bind(car))
	if key == "feel_trial":
		set_trial(value)
		return true
	var now := state(car)
	now[key] = value
	car.set_tune(tune_of(int(now["feel_speed"]), int(now["feel_turn"]), int(now["feel_nitro"]), int(now["feel_snow"])))
	return true


## Today's car again (a run of the kit started: `_a` is the activity, unused), the trial too.
static func clear(_a: Object, car: Object) -> void:
	set_trial(0)
	if is_instance_valid(car) and not (car.tune as Dictionary).is_empty():
		car.set_tune({})
