extends SceneTree
## G4 (F, 2026-11-01: "very drifty and sensitive, this is a city, not a racer"): the real car script
## on a flat test ground in both handling profiles (car.gd PROFILES). Cruise must hold the road:
## a lane change at 50 km/h and a 90 degree corner at 25 km/h with full lock held keep the
## sideways speed (`slip`) under CRUISE_SLIP, and braking hard from 90 km/h with the wheel
## straight does not swing the tail. Sport keeps the old feel (it may slide more than Cruise, and
## the profile numbers differ), the profile switch round-trips, and the gas pulls away more softly
## in Cruise.
##
## The city objects plan, step 6 (docs/design/drivable-city-build.md item 2): the car against a
## stopped traffic car (a kinematic body, as traffic.gd's) with the default preset (v1) and `mid`
## (collide_rules.gd), in Cruise: a rear-end, a side swipe and a T-bone at 40 km/h keep on the
## first contact frame the share collide_rules.gd `car_keep` names of what went into it (v1: car.gd's
## CAR_KEEP, 0.5, whatever the hit; mid: 0.75 / about 0.85 / 0.4; less the first frame's push back; a tram's
## side, a body with the meta `heavy`, answers as a wall with mid: nothing kept going into it), and a queue at a red (rolling at 10 km/h off
## the gas into the car ahead, and creeping on a light gas under the "trying" line) ends in the
## same place with both presets, behind it, never ghosting through. Exits 1 on a problem.
##
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_handling.gd

const Car := preload("res://scripts/car.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const Settings := preload("res://scripts/settings.gd")
const Controls := preload("res://scripts/drive_controls.gd")
const KMH := 1.0 / 3.6
## The most sideways speed (m/s) Cruise may show in the tests below.
const CRUISE_SLIP := 1.2

var _problems: Array[String] = []
var _world: Node3D
var _car: Car
var _frames := 0
var _stage := 0
var _profile := 0
var _max_slip := 0.0
var _case := 0
var _results := {}
## Step 6: the traffic cases' run (phase 1), the one now, and what each ended with.
var _phase := 0
var _tcase := -1
var _tprev := Vector3.ZERO
var _tfirst := {}
var _tend := {}
const WALL_CASE := {"name": "fixed wall", "at": Vector3(0, 0.85, -8.0), "yaw": 90.0,
	"kmh": 40.0, "heading": 0.0, "gas": 0.37, "dur": 1.5, "heavy": true}

## Step 6: name, the other car's place and yaw (deg, 0 facing north like ours), our speed (km/h)
## and heading (compass deg), the gas (share of top speed; 0 off), how long (s), and the hit's kind
## ("" for the queue: no share judged, only where it ends).
const TRAFFIC := [
	{"name": "rear-end", "at": Vector3(0, 0.85, -9.0), "yaw": 0.0, "kmh": 40.0, "heading": 0.0, "gas": 0.37, "dur": 1.5},
	{"name": "side swipe", "at": Vector3(2.3, 0.85, -4.0), "yaw": 0.0, "kmh": 40.0, "heading": 6.0, "gas": 0.37, "dur": 1.5},
	{"name": "T-bone", "at": Vector3(0, 0.85, -8.0), "yaw": 90.0, "kmh": 40.0, "heading": 0.0, "gas": 0.37, "dur": 1.5},
	{"name": "tram side", "at": Vector3(0, 0.85, -8.0), "yaw": 90.0, "kmh": 40.0, "heading": 0.0, "gas": 0.37, "dur": 1.5, "heavy": true},
	{"name": "queue roll", "at": Vector3(0, 0.85, -4.6), "yaw": 0.0, "kmh": 10.0, "heading": 0.0, "gas": 0.0, "dur": 3.0, "queue": true},
	{"name": "queue creep", "at": Vector3(0, 0.85, -5.0), "yaw": 0.0, "kmh": 4.0, "heading": 0.0, "gas": 0.05, "dur": 3.0, "queue": true},
]

## name, speed (km/h), steering held (-1..1) for the first `hold` s, duration s, brake from 2 s
const CASES := [
	{"name": "lane change 50 km/h", "kmh": 50.0, "steer": 1.0, "hold": 0.6, "dur": 2.5, "brake": false},
	{"name": "90 degree corner 25 km/h", "kmh": 25.0, "steer": 1.0, "hold": 1.2, "dur": 3.0, "brake": false},
	{"name": "full lock 50 km/h", "kmh": 50.0, "steer": 1.0, "hold": 2.0, "dur": 3.0, "brake": false},
	{"name": "hard brake 90 km/h", "kmh": 90.0, "steer": 0.0, "hold": 0.0, "dur": 2.5, "brake": true},
	# The quick release (F 2026-12-22, car.gd RELEASE_LET): a half-lock turn let go; `after` is
	# the heading the car still turns once the thumb is off (judged in `_finish`).
	{"name": "let go 50 km/h", "kmh": 50.0, "steer": 0.5, "hold": 0.6, "dur": 2.0, "brake": false, "after": true},
	{"name": "let go 50 km/h quick", "kmh": 50.0, "steer": 0.5, "hold": 0.6, "dur": 2.0, "brake": false, "after": true, "quick": true},
	{"name": "let go 20 km/h", "kmh": 20.0, "steer": 0.5, "hold": 0.6, "dur": 2.0, "brake": false, "after": true},
	{"name": "let go 20 km/h quick", "kmh": 20.0, "steer": 0.5, "hold": 0.6, "dur": 2.0, "brake": false, "after": true, "quick": true},
]
## The heading turned after letting go (deg), by profile/case, and the most the quick release may leave.
var _after := {}
var _let_yaw := 0.0
const QUICK_AFTER := {"let go 50 km/h quick": 3.0, "let go 20 km/h quick": 5.0}


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_handling")
	# The profile numbers: Cruise holds the road harder and turns less sharply than Sport.
	var c: Dictionary = Car.PROFILES[Car.Handling.CRUISE]
	var s: Dictionary = Car.PROFILES[Car.Handling.SPORT]
	if not (c["grip"] > s["grip"] and c["drift_grip"] > s["drift_grip"] and c["turn_pull"] < s["turn_pull"] \
			and c["turn_cap"] < s["turn_cap"] and c["steer_time"] > s["steer_time"] and c["onset"] < s["onset"]):
		_problems.append("Cruise is not softer than Sport in every number")
	var probe := Car.new()
	probe.set_handling(Car.Handling.SPORT)
	if probe.grip != s["grip"] or probe.handling != Car.Handling.SPORT:
		_problems.append("set_handling(SPORT) did not set the numbers")
	probe.set_handling(Car.Handling.CRUISE)
	if probe.grip != c["grip"] or probe.handling != Car.Handling.CRUISE:
		_problems.append("set_handling(CRUISE) did not set the numbers")
	probe.set_handling(99)
	if probe.handling != Car.Handling.CRUISE:
		_problems.append("an unknown profile did not fall back to Cruise")
	probe.free()
	var fresh := Car.new()
	if fresh.handling != Car.Handling.CRUISE:
		_problems.append("a new car is not in Cruise")
	fresh.free()
	_begin()


func _begin() -> void:
	if _world != null:
		_world.queue_free()
	_world = Node3D.new()
	root.add_child(_world)
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2000, 1, 2000)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position = Vector3(0, -0.5, 0)
	_world.add_child(floor_body)
	_car = Car.new()
	_car.set_handling(_profile)
	_world.add_child(_car)
	var cs: Dictionary = CASES[_case]
	var v: float = float(cs["kmh"]) * KMH
	_car.vel = Vector3(0, 0, -v)
	_car.forward_speed = v
	_frames = 0
	_max_slip = 0.0


func _physics_process(dt: float) -> bool:
	if _phase == 1:
		return _traffic_step(dt)
	var cs: Dictionary = CASES[_case]
	var t := _frames * dt
	_frames += 1
	_car.throttle = clampf(float(cs["kmh"]) * KMH / _car.max_speed, 0.0, 1.0)
	_car.steer = float(cs["steer"]) if t < float(cs["hold"]) else 0.0
	_car.quick_release = bool(cs.get("quick", false))
	if cs.has("after") and absf(t - float(cs["hold"])) < dt * 0.5:
		_let_yaw = _car.rotation.y
	_car.braking = bool(cs["brake"]) and t > 0.3
	if t > 0.3:
		_max_slip = maxf(_max_slip, _car.slip)
	if t < float(cs["dur"]):
		return false
	_results["%d/%s" % [_profile, cs["name"]]] = _max_slip
	if cs.has("after"):
		_after["%d/%s" % [_profile, cs["name"]]] = absf(rad_to_deg(wrapf(_car.rotation.y - _let_yaw, -PI, PI)))
	print("  %s %-26s max slip %.2f m/s" % ["Cruise" if _profile == 0 else "Sport ", cs["name"], _max_slip])
	_case += 1
	if _case >= CASES.size():
		_case = 0
		_profile += 1
		if _profile > 1:
			_phase = 1
			return not _next_traffic()
	_begin()
	return false


## Traffic cases with V1 and Mid, followed by the same fixed wall with Mid and Mid2.
func _next_traffic() -> bool:
	_tcase += 1
	if _tcase >= TRAFFIC.size() * 2 + 2:
		_judge_traffic()
		if not _tfirst.has("mid/fixed wall") or not _tfirst.has("mid2/fixed wall") \
				or _tfirst["mid2/fixed wall"]["share"] >= _tfirst["mid/fixed wall"]["share"]:
			_problems.append("head-on into a wall Mid2 keeps as much speed as Mid (it would skid off sideways)")
		else:
			print("  fixed wall: Mid2 loses more than Mid on first contact")
		_finish()
		return false
	var wall := _tcase >= TRAFFIC.size() * 2
	var tc: Dictionary = WALL_CASE if wall else TRAFFIC[_tcase % TRAFFIC.size()]
	if _world != null:
		_world.free()
	_world = Node3D.new()
	root.add_child(_world)
	var other: StaticBody3D
	if wall:
		other = StaticBody3D.new()
	else:
		var mover := AnimatableBody3D.new()
		mover.sync_to_physics = false
		other = mover
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.5, 4.2)
	shape.shape = box
	other.add_child(shape)
	other.position = tc["at"]
	if tc.get("heavy", false):
		other.set_meta(&"heavy", true)  # trams.gd's bodies; traffic.gd's buses with a v2 preset
	other.rotation.y = -deg_to_rad(float(tc["yaw"]))
	_world.add_child(other)
	_car = Car.new()
	_car.collide = CollideRules.V1 if _tcase < TRAFFIC.size() else CollideRules.MID
	if wall and _tcase % 2 == 1:
		_car.collide = CollideRules.MID2
	_world.add_child(_car)
	var h := deg_to_rad(float(tc["heading"]))
	_car.rotation.y = -h
	var v := float(tc["kmh"]) * KMH
	_car.vel = Vector3(sin(h), 0.0, -cos(h)) * v
	_car.forward_speed = v
	_tprev = _car.vel
	_frames = 0
	return true


func _traffic_step(dt: float) -> bool:
	var tc: Dictionary = WALL_CASE if _tcase >= TRAFFIC.size() * 2 else TRAFFIC[_tcase % TRAFFIC.size()]
	var key := "%s/%s" % [_car.collide, tc["name"]]
	_frames += 1
	if _car.get_slide_collision_count() > 0 and not _tfirst.has(key):
		# The first contact frame: the share kept of what went in (the frame before, less the coast
		# or plus the pull of the car's own step: the gas holds the speed).
		var into := Vector3(_tprev.x, 0.0, _tprev.z)
		var hit := _car.get_slide_collision(0)
		var n := hit.get_normal()
		n.y = 0.0
		n = n.normalized()
		var out := Vector3(_car.vel.x, 0.0, _car.vel.z)
		# car.gd: out = slid x scrape + (into - slid) x keep, and slid has no part along n.
		var gone := -into.dot(n)
		var kept := -out.dot(n)
		var deg := rad_to_deg(asin(clampf(-into.normalized().dot(n), 0.0, 1.0)))
		var cross := CollideRules.cross_angle(into, -(hit.get_collider() as Node3D).global_transform.basis.z)
		# (The first frame of a touch also pushes back off it: car.gd WALL_PUSH of what went in, at most 1.2 m/s.)
		var push := minf(gone * Car.WALL_PUSH, 1.2) if gone > 1.0 else 0.0
		var want := (gone * CollideRules.car_keep(_car.collide, deg, cross) - push) / maxf(gone, 0.001)
		var keep := CollideRules.car_keep(_car.collide, deg, cross)
		if tc.get("heavy", false) and _car.collide != CollideRules.V1:
			# A tram or a bus answers as a wall (v2): nothing kept going into it, the bounce off it.
			keep = 0.0
			want = -float(CollideRules.answer(_car.collide, _car.handling, into.length(), deg)["bounce"]) * into.length() / maxf(gone, 0.001)
		_tfirst[key] = {"share": kept / maxf(gone, 0.001), "want": want, "keep": keep, "deg": deg, "cross": cross}
	_tprev = _car.vel
	_car.throttle = float(tc["gas"])
	_car.steer = 0.0
	_car.braking = false
	if _frames * dt < float(tc["dur"]):
		return false
	_tend[key] = {"z": _car.global_position.z, "ghost": not _car._ghosted.is_empty(), "speed": _car.vel.length(),
		"pose": _car.global_transform, "velocity": _car.vel}
	return not _next_traffic()


func _judge_traffic() -> void:
	for tc: Dictionary in TRAFFIC:
		var name: String = tc["name"]
		var line := "  traffic %-11s" % name
		for p: StringName in [CollideRules.V1, CollideRules.MID]:
			var key := "%s/%s" % [p, name]
			var first: Dictionary = _tfirst.get(key, {})
			var end: Dictionary = _tend.get(key, {})
			if tc.has("queue"):
				line += "  %s: ends at z %.2f%s" % [p, float(end.get("z", 0.0)), ", GHOSTED" if end.get("ghost", false) else ""]
				var behind := float(tc["at"].z) + 2.1 + 2.0 - 0.05
				if end.get("ghost", false) or float(end.get("z", -99.0)) < behind:
					_problems.append("the queue (%s) with %s ghosted or ended past the car ahead (z %.2f)" % [name, p, float(end.get("z", 0.0))])
				continue
			if first.is_empty():
				_problems.append("%s with %s never touched the other car" % [name, p])
				continue
			line += "  %s: kept %.2f of what went in (car_keep %.2f less the push: %.2f; %.0f deg to its side, %.0f deg to its axis)" % [p, first["share"],
					first["keep"], first["want"], first["deg"], first["cross"]]
			if absf(float(first["share"]) - float(first["want"])) > 0.06:
				_problems.append("%s with %s kept %.2f, the table says %.2f" % [name, p, first["share"], first["want"]])
		if tc.has("queue"):
			var a := float((_tend.get("v1/" + name, {}) as Dictionary).get("z", 0.0))
			var b := float((_tend.get("mid/" + name, {}) as Dictionary).get("z", 0.0))
			if absf(a - b) > 0.1:
				_problems.append("the queue (%s) moved with mid: z %.2f, v1 %.2f" % [name, b, a])
		print(line)


## Realnie answers the thumb (F 2026-12-25, "the steering is heavy"): the slider pushed to its end in 80 ms
## at 50 and 90 km/h with the gas held: after 0.3 s it has turned at least TURN_IN_SHARE of what the arcade
## car has, and the yaw is at 90 % of its most within TURN_IN_S.
const TURN_IN_SHARE := 0.7
const TURN_IN_S := 0.27

func _turn_in() -> void:
	for kmh: float in [50.0, 90.0]:
		var turned := {}
		var late := 0.0
		for realnie: bool in [false, true]:
			var c := Car.new()
			c.set_character(Settings.CHARACTER_DEFAULT, realnie)
			root.add_child(c)
			c.set_physics_process(false)
			c.vel = Vector3(0, 0, -kmh * KMH)
			c.forward_speed = kmh * KMH
			var ctl := Controls.new()
			var rates := PackedFloat32Array()
			for i in 60:
				ctl.drive(c, Vector2(minf((i + 1) / 60.0 / 0.08, 1.0), 0.0), true, {}, true, false, 0.0, 1.0 / 60.0)
				c._physics_process(1.0 / 60.0)
				rates.append(absf(c.yaw_rate))
				if i == 17:
					turned[realnie] = absf(rad_to_deg(c.rotation.y))
			var most: float = Array(rates).max()
			for i in rates.size():
				if rates[i] >= 0.9 * most:
					late = (i + 1) / 60.0
					break
			root.remove_child(c)
			c.free()
		print("  turn-in at %.0f km/h: after 0.3 s Realnie has turned %.1f°, the arcade car %.1f°; 90 %% of the turn in %.0f ms" % [kmh, turned[true], turned[false], late * 1000.0])
		if turned[true] < TURN_IN_SHARE * turned[false] or late > TURN_IN_S:
			_problems.append("Realnie turns in late at %.0f km/h: %.1f° in 0.3 s (arcade %.1f°), 90 %% after %.0f ms" % [kmh, turned[true], turned[false], late * 1000.0])


func _finish() -> bool:
	# Freed now, not queued: nothing is left alive when the script quits (verify.sh fails on leak warnings).
	_world.free()
	for cs in CASES:
		var cr: float = _results["0/%s" % cs["name"]]
		var sp: float = _results["1/%s" % cs["name"]]
		if cr > CRUISE_SLIP:
			_problems.append("Cruise %s slides %.2f m/s (limit %.1f)" % [cs["name"], cr, CRUISE_SLIP])
		if cr > sp + 0.01:
			_problems.append("Cruise %s slides more than Sport (%.2f vs %.2f)" % [cs["name"], cr, sp])
	for key: String in _after:
		var name := key.substr(key.find("/") + 1)
		if QUICK_AFTER.has(name):
			var quick: float = _after[key]
			var plain: float = _after[key.trim_suffix(" quick")]
			print("  %s: turns %.1f° after letting go (today %.1f°)" % [key, quick, plain])
			if quick > float(QUICK_AFTER[name]) or quick >= plain:
				_problems.append("%s: the quick release still turns %.1f° after letting go (today %.1f°, limit %.0f°)" % [key, quick, plain, float(QUICK_AFTER[name])])
	# H1: „Charakter jazdy" (car.gd set_character): the steering sharpens all along the slider; the
	# default and everything left of SLIDE_FROM keep Cruise's grip (no slides); CRUISE_AT is Cruise
	# exactly and the right end Sport exactly; a fresh car keeps gain 1.
	var cr: Dictionary = Car.PROFILES[Car.Handling.CRUISE]
	var spd: Dictionary = Car.PROFILES[Car.Handling.SPORT]
	var turns: Array[float] = []
	for lv in [0.0, Car.CRUISE_AT, Settings.CHARACTER_DEFAULT, 1.0]:
		var sc := Car.new()
		sc.set_character(lv)
		turns.append(sc.max_turn(10.0))
		if lv <= Car.SLIDE_FROM and (sc.grip != cr["grip"] or sc.drift_grip != cr["drift_grip"]):
			_problems.append("character %.2f loosens the tail (grip %.1f)" % [lv, sc.grip])
		if lv == Car.CRUISE_AT and (sc.turn_cap != cr["turn_cap"] or sc.steer_time != cr["steer_time"] or sc.steer_gain != 1.0 or sc.handling != Car.Handling.CRUISE):
			_problems.append("character CRUISE_AT is not Cruise's numbers")
		if lv == 1.0 and (sc.grip != spd["grip"] or sc.turn_cap != spd["turn_cap"] or sc.steer_time != spd["steer_time"] or sc.handling != Car.Handling.SPORT):
			_problems.append("character 1 is not Sport's numbers")
		if lv == Settings.CHARACTER_DEFAULT and sc.turn_pull < lerpf(cr["turn_pull"], spd["turn_pull"], 0.5):
			_problems.append("the default steers less than half way to Sport (pull %.1f)" % sc.turn_pull)
		sc.free()
	print("  max turn at 36 km/h by character 0 / Cruise / default / 1: %.2f / %.2f / %.2f / %.2f rad/s" % [turns[0], turns[1], turns[2], turns[3]])
	if not (turns[0] < turns[1] and turns[1] < turns[2] and turns[2] <= turns[3]):
		_problems.append("the character slider does not order the steering (%s)" % [turns])
	# The controls plan PR 2 (F 2026-12-05): in Realnie the slider steers along its whole length:
	# every step to the right turns more (it did nothing past CRUISE_AT before), the default keeps
	# Realnie's own numbers, and the tyres' grip never moves with it.
	var gr: Dictionary = Car.PROFILES[Car.Handling.GROUNDED]
	var rturns: Array[float] = []
	for lv in [0.0, Car.CRUISE_AT, 0.5, Settings.CHARACTER_DEFAULT, 0.75, 1.0]:
		var rc := Car.new()
		rc.set_character(lv, true)
		rturns.append(rc.max_turn(10.0) * rc.steer_gain)
		if rc.grip != gr["grip"] or rc.drift_grip != gr["drift_grip"]:
			_problems.append("Realnie: character %.2f changes the tyres' grip (%.1f)" % [lv, rc.grip])
		if lv == Settings.CHARACTER_DEFAULT and (rc.turn_cap != gr["turn_cap"] or rc.turn_pull != gr["turn_pull"] or rc.steer_time != gr["steer_time"]):
			_problems.append("Realnie: the default slider is not Realnie's own numbers")
		rc.free()
	print("  Realnie max turn at 36 km/h along the slider: %s" % [rturns])
	for i in range(1, rturns.size()):
		if rturns[i] <= rturns[i - 1] + 0.001:
			_problems.append("Realnie: the slider step %d does not sharpen the steering (%s)" % [i, rturns])
			break
	_turn_in()
	# The controls plan PR 2: BRAKE held from forward travel holds the car still REVERSE_PAUSE s
	# before it backs up; a fresh press at a standstill reverses at once.
	# The controls plan PR 2: the slider's curve: half travel gives about 35 % of the lock (31 %
	# before), full travel full lock, and it rises all the way.
	var dc := Controls.new()
	dc.scheme = Controls.CLASSIC
	var sc2 := Car.new()
	var prev := 0.0
	for k in 11:
		var x := float(k) / 10.0
		dc.drive(sc2, Vector2(x, 0.0), true, {}, false, false, 0.0, 1.0 / 60.0)
		var got := -sc2.steer
		if got < prev - 0.0001:
			_problems.append("the slider's curve falls at %.1f (%.3f)" % [x, got])
		prev = got
		if k == 5 and absf(got - 0.35) > 0.03:
			_problems.append("half the slider gives %.0f %% of the lock (aim 35 %%)" % (got * 100.0))
		if k == 10 and absf(got - 1.0) > 0.001:
			_problems.append("the full slider is not full lock (%.2f)" % got)
	# DEV „Czucie jazdy" arrows (F 2026-12-13, drive_controls.gd ARROW_TRIAL): a tap starts at 26 %,
	# 35 % at 80 ms, 70 % at 160 ms, full at 250 ms; a reversal right after a hold of more than 150 ms
	# is full lock in 170 ms; a quick tap the other way after a short tap is not; the game's own ramp
	# is untouched (35 % at once, full at 300 ms). The quick release is the game's, in Classic only.
	var FT: GDScript = load("res://scripts/feel_tune.gd")
	var game_ramp := [Controls.arrow_share(0.0), Controls.arrow_share(Controls.ARROW_RAMP)]
	if not is_equal_approx(game_ramp[0], Controls.ARROW_START) or not is_equal_approx(game_ramp[1], 1.0):
		_problems.append("the game's arrow ramp changed (%s)" % [game_ramp])
	for pair: Array in [[0.0, 0.26], [0.08, 0.35], [0.16, 0.7], [0.25, 1.0], [0.4, 1.0]]:
		if absf(Controls.arrow_share(pair[0], true) - float(pair[1])) > 0.005:
			_problems.append("arrows trial at %.2f s gives %.2f (want %.2f)" % [pair[0], Controls.arrow_share(pair[0], true), pair[1]])
	FT.call("set_trial", 1)
	var ac := Controls.new()
	ac.scheme = Controls.CLASSIC
	var acar := Car.new()
	var fdt := 1.0 / 60.0
	ac.arrows = 1
	for k in 15:  # 250 ms held left
		ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	ac.arrows = -1
	var flip_at := -1.0
	for k in 20:
		ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
		if flip_at < 0.0 and acar.steer <= -0.999:
			flip_at = (k + 1) * fdt
	if flip_at < 0.0 or flip_at > Controls.ARROW_FLIP + 0.02:
		_problems.append("arrows trial: full opposite lock after a hold took %.2f s (want <= %.2f)" % [flip_at, Controls.ARROW_FLIP])
	ac.arrows = 0
	ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	ac.arrows = 1
	for k in 3:  # a 50 ms tap
		ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	ac.arrows = 0
	ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	ac.arrows = -1
	ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	if absf(acar.steer) > 0.3:
		_problems.append("arrows trial: a tap back after a short tap jumped to %.2f (no flip after a tap)" % acar.steer)
	FT.call("set_trial", 0)
	ac.drive(acar, Vector2.ZERO, false, {}, false, false, 0.0, fdt)
	var classic_quick: bool = acar.quick_release
	ac.scheme = Controls.POINT
	ac.drive(acar, Vector2(0.5, 0.0), true, {}, false, false, 0.0, fdt)
	if not classic_quick or acar.quick_release:
		_problems.append("quick release: it is %s in Classic and %s in Point (want on / off)" % [classic_quick, acar.quick_release])
	acar.free()
	sc2.free()
	var rv := _reverse_after(true)
	if rv.x < 0.0:
		_problems.append("braking from forward travel backs up within the pause (%.2f m/s)" % rv.x)
	if rv.y >= 0.0:
		_problems.append("braking held past the pause does not back up (%.2f m/s)" % rv.y)
	if _reverse_after(false).x >= 0.0:
		_problems.append("a fresh BRAKE at a standstill does not back up at once")
	var mid := Car.new()
	if not is_equal_approx(mid.steer_gain, 1.0):
		_problems.append("a new car's steering gain is not 1.0")
	mid.set_character(0.9, true)
	if not mid.weighty or mid.handling != Car.Handling.GROUNDED:
		_problems.append("Realnie with the slider is not the car with weight")
	mid.set_tuning(1.0, 1.0, 1.2)
	if not is_equal_approx(mid.grip, float(Car.PROFILES[Car.Handling.GROUNDED]["grip"]) * 1.2):
		_problems.append("the tyres' tuning does not multiply the slider's grip")
	mid.free()
	# The gas: a quarter push for 1 s reaches a lower speed in Cruise than in Sport.
	var cruise_v := _pull_away(Car.Handling.CRUISE)
	var sport_v := _pull_away(Car.Handling.SPORT)
	print("  quarter gas for 1 s: Cruise %.1f m/s, Sport %.1f m/s" % [cruise_v, sport_v])
	if cruise_v >= sport_v:
		_problems.append("Cruise does not pull away more softly (%.1f vs %.1f m/s)" % [cruise_v, sport_v])
	if _problems.is_empty():
		print("check_handling: OK")
		quit(0)
	else:
		for p in _problems:
			printerr("check_handling: " + p)
		print("check_handling: %d PROBLEM(S)" % _problems.size())
		quit(1)
	return true


## The controls plan PR 2: car.gd `_reverse_gate` on a stop: `from_forward` brakes from 1 m/s first.
## x: the speed it lets through just inside REVERSE_PAUSE; y: just after it (both asked -1 m/s).
func _reverse_after(from_forward: bool) -> Vector2:
	var car := Car.new()
	var dt := 1.0 / 60.0
	var t := 0.0
	if from_forward:
		car.call("_reverse_gate", 0.4, 1.0, true, dt)
	var inside: float = car.call("_reverse_gate", -1.0, 0.0, true, dt)
	t += dt
	var last := inside
	while t < Car.REVERSE_PAUSE - 2.0 * dt:
		inside = car.call("_reverse_gate", -1.0, 0.0, true, dt)
		t += dt
	while t < Car.REVERSE_PAUSE + 2.0 * dt:
		last = car.call("_reverse_gate", -1.0, 0.0, true, dt)
		t += dt
	car.free()
	return Vector2(inside, last)


func _pull_away(h: int) -> float:
	var car := Car.new()
	car.set_handling(h)
	car.throttle = 0.25
	var v := 0.0
	for i in 60:
		v = v + car.accel * (car.onset + (1.0 - car.onset) * 0.25) * (1.0 / 60.0) * (1.0 - 0.6 * clampf(v / car.max_speed, 0.0, 1.0))
	car.free()
	return v
