## Driving feel rethink PR 1 (F 2026-12-10: "0-100, max speed, how it behaves on a change of direction,
## the steering's sensitivity, different cars ... make the research how arcade games do it"; the final
## design: https://claude.ai/artifact/AWsjmLDCMLYjuejEyhkEQx): the DEV page's „Strojenie jazdy" rows,
## so F can feel the new speed curve, steering and nitro on the phone before they become the game's.
## Each row's step 0 is the game's own car exactly (since F 2026-12-12 that steers the new way; the
## steering row's step 1 drives the old one); nothing is saved (a relaunch drives the game's car again).
## The presets write car.gd `tune` (set_tune); check_car_balance.gd holds them to their targets.
extends RefCounted

## The kit that puts today's car back when a run starts (connected once, at the first pick).
static var _watched: Object = null
## The rows' keys (settings_panel.gd DEV page, main.gd `_on_setting`).
const KEYS := ["feel_speed", "feel_turn", "feel_nitro"]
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


## The step lists for the panel's sliders, by key.
static func options(key: String) -> Array:
	var rows: Array = SPEED if key == "feel_speed" else (TURN if key == "feel_turn" else NITRO)
	var out: Array = []
	for r: Array in rows:
		out.append([r[0], r[1]])
	return out


## The `tune` dictionary for the three steps (speed, turn, nitro).
static func tune_of(speed: int, turn: int, nitro: int) -> Dictionary:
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
	return {"feel_speed": speed, "feel_turn": 0 if bool(t.get("turn", true)) else 1, "feel_nitro": int(t.get("nitro", false))}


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
	var now := state(car)
	now[key] = value
	car.set_tune(tune_of(int(now["feel_speed"]), int(now["feel_turn"]), int(now["feel_nitro"])))
	return true


## Today's car again (a run of the kit started: `_a` is the activity, unused).
static func clear(_a: Object, car: Object) -> void:
	if is_instance_valid(car) and not (car.tune as Dictionary).is_empty():
		car.set_tune({})
