extends SceneTree
## Traffic you can hear (scripts/traffic_sounds.gd), headless, with made-up drivers and a tram:
##   1. nearest(): up to n indices under the reach, nearest first;
##   2. the Doppler factor: higher coming closer, lower going away, held at its limit;
##   3. who is heard: the 3 nearest moving cars, the nearest bus, the tram; never a parked, ghost,
##      inactive or out-of-reach one; a car at full speed reaches full level, a waiting one hums
##      (its idle share), a standing tram is silent;
##   4. changes: a nearer car takes the spare voice while the one pushed out fades and frees; a
##      vehicle that jumps (reused, put back on its line) or parks frees its voice at once; an
##      approaching car is pitched up;
##   5. the cost of one choice among 300 drivers and of one frame's step.
## Prints "traffic_sounds: OK (...)" or "traffic_sounds: PROBLEM" and the problems.
##   godot --headless --path game --script res://tools/check_traffic_sounds.gd

const TrafficSounds := preload("res://scripts/traffic_sounds.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Trams := preload("res://scripts/trams.gd")
const Sfx := preload("res://scripts/sfx.gd")

var problems: Array[String] = []
var cars: Array = []
var tram_list: Array = []


func _initialize() -> void:
	await process_frame
	_nearest()
	_doppler()
	var info := _choice()
	_tram_choice()
	_horn_admission()
	var cost := _cost()
	for p in problems:
		print("  PROBLEM: " + p)
	if problems.is_empty():
		print("traffic_sounds: OK (%s; %s)" % [info, cost])
	else:
		print("traffic_sounds: PROBLEM")
	quit(0 if problems.is_empty() else 1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _horn_admission() -> void:
	var sfx := Sfx.new()
	root.add_child(sfx)
	var npc := Sfx.HornReason.NPC_STALL
	var results: Array[Vector3i] = []
	sfx.census_horn = func(_at: Vector3, reason: int, admitted: bool, played: bool) -> void:
		results.append(Vector3i(reason, int(admitted), int(played)))
	var near := Vector3(10.0, 0.0, 0.0)
	_expect(not sfx.try_traffic_horn(Vector3(39.0, 0.0, 0.0), false, -4.0, npc)
			and results.back() == Vector3i(npc, 0, 0), "horn: an out-of-range request was admitted")
	sfx.try_traffic_horn(near + Vector3.UP * 6.0, false, -4.0, npc)
	_expect(results.back() == Vector3i(npc, 0, 0), "horn: a source on another road level was admitted")
	_expect(not sfx.try_traffic_horn(near, false, -4.0, npc)
			and results.back() == Vector3i(npc, 1, 0), "horn: muted playback was reported as audible or denied admission")

	sfx._t = 3.9
	sfx.try_traffic_horn(near, true, -2.0, npc)
	_expect(results.back() == Vector3i(npc, 0, 0), "horn: two NPC horns admitted less than 4 s apart")
	sfx._t = 4.0
	sfx.try_traffic_horn(near, true, -2.0, npc)
	_expect(results.back() == Vector3i(npc, 1, 0), "horn: the second NPC horn was blocked after 4 s")
	sfx._t = 8.0
	sfx.try_traffic_horn(near, true, -2.0, npc)
	_expect(results.back() == Vector3i(npc, 0, 0), "horn: a third NPC horn fit inside 20 s")
	var requests := results.size()
	sfx._t = 20.0
	_expect(results.size() == requests and sfx._last_npc_horn == 4.0, "horn: a denied request was retained")
	sfx._silent = false
	sfx.try_traffic_horn(near, false, -4.0, npc)
	_expect(results.back() == Vector3i(npc, 1, 0), "horn: a request without an available voice reported playback")

	var voice := AudioStreamPlayer3D.new()
	sfx.add_child(voice)
	sfx._pool3.append(voice)
	sfx._streams["horn"] = preload("res://audio/sfx/horn.wav")
	_expect(not voice.playing, "horn: opening a voice played an earlier request")

	var bump := Sfx.HornReason.BUMP
	var emergency := Sfx.HornReason.EMERGENCY
	var wedding := Sfx.HornReason.WEDDING
	sfx._t = 22.4
	sfx.try_traffic_horn(near, false, 0.0, bump)
	_expect(results.back() == Vector3i(bump, 0, 0), "horn: a bump bypassed the broad 2.5 s gap")
	sfx.try_traffic_horn(near, true, -3.0, wedding)
	_expect(results.back() == Vector3i(wedding, 1, 0), "horn: traffic throttled the wedding cadence")
	sfx._t = 22.5
	_expect(sfx.try_traffic_horn(near, false, 0.0, emergency) and results.back() == Vector3i(emergency, 1, 1),
			"horn: an emergency horn did not take the available voice under the NPC quota")
	sfx.free()


func _nearest() -> void:
	var d := PackedFloat32Array([5.0, 1.0, 9.0, 3.0, 50.0])
	_expect(TrafficSounds.nearest(d, 2, 8.0) == PackedInt32Array([1, 3]), "nearest 2 under 8 is not [1, 3]")
	_expect(TrafficSounds.nearest(d, 9, 8.0) == PackedInt32Array([1, 3, 0]), "nearest under 8 does not leave out 9 and 50")
	_expect(TrafficSounds.nearest(d, 0, 100.0).is_empty(), "nearest 0 is not empty")
	_expect(TrafficSounds.nearest(PackedFloat32Array(), 3, 100.0).is_empty(), "nearest of none is not empty")


func _doppler() -> void:
	_expect(TrafficSounds.doppler(-10.0) > 1.0, "coming closer is not pitched up")
	_expect(TrafficSounds.doppler(10.0) < 1.0, "going away is not pitched down")
	_expect(is_equal_approx(TrafficSounds.doppler(0.0), 1.0), "standing still is not pitch 1")
	_expect(is_equal_approx(TrafficSounds.doppler(-1000.0), 1.0 + TrafficSounds.DOPPLER_MAX), "the shift is not held at its limit")


func _driver(x: float, kind := 0, v := 14.0) -> Traffic.Driver:
	var d := Traffic.Driver.new()
	d.active = true
	d.kind = kind
	d.pos = Vector3(x, 0.0, 0.0)
	d.v = v
	cars.append(d)
	return d


func _make() -> TrafficSounds:
	var ts := TrafficSounds.new()
	ts.ear = func() -> Vector3: return Vector3.ZERO
	ts.drivers = func() -> Array: return cars
	ts.trams = func() -> Array: return tram_list
	ts.setup()
	return ts


func _heard(ts: TrafficSounds, src: Object) -> TrafficSounds.Voice:
	for v in ts.voices:
		if v.src == src:
			return v
	return null


func _run(ts: TrafficSounds, seconds: float, dt := 1.0 / 60.0) -> void:
	var t := 0.0
	while t < seconds:
		ts.step(dt)
		t += dt


func _choice() -> String:
	cars.clear()
	tram_list.clear()
	var c5 := _driver(5.0)
	var c10 := _driver(10.0)
	var c15 := _driver(15.0)
	var c20 := _driver(20.0)
	var parked := _driver(2.0)
	parked.parked = true
	var ghost := _driver(3.0)
	ghost.ghost = true
	var off := _driver(1.0)
	off.active = false
	var far := _driver(-45.0)
	var bus := _driver(-20.0, TrafficSounds.BUS_KIND, 11.0)
	var bus_far := _driver(60.0, TrafficSounds.BUS_KIND, 11.0)
	var tr := Trams.Tram.new()
	tr.pos = Vector3(0.0, 0.0, 30.0)
	tr.rear = Vector2(0.0, 60.0)
	tr.v = 10.0
	tram_list.append(tr)
	var ts := _make()
	_expect(ts.voices.size() == 8, "%d voices, not 3+1 cars, 1+1 bus, 1+1 tram" % ts.voices.size())
	ts.tick()
	for c in [c5, c10, c15]:
		_expect(_heard(ts, c) != null and _heard(ts, c).kind == "car", "a car among the 3 nearest is not heard as a car")
	for c in [c20, parked, ghost, off, far, bus_far]:
		_expect(_heard(ts, c) == null, "a car beyond the 3 nearest, parked, ghost, inactive or far is heard")
	_expect(_heard(ts, bus) != null and _heard(ts, bus).kind == "bus", "the bus is not heard as a bus")
	_expect(_heard(ts, tr) != null, "the tram 30 m off is not heard")
	_run(ts, 1.5)
	_expect(ts.live == 5, "%d voices sound, not 5" % ts.live)
	_expect(is_equal_approx(_heard(ts, c5).level, 1.0), "a car at full speed is not at full level")
	_expect(_heard(ts, tr).level > 0.0, "a moving tram is not audible")
	c10.v = 0.0
	_run(ts, 1.5)
	_expect(is_equal_approx(_heard(ts, c10).level, float(TrafficSounds.KINDS["car"]["idle"])), "a waiting car does not hum at its idle share")
	_expect(is_equal_approx(_heard(ts, c10).pitch, TrafficSounds.PITCH_LOW), "a waiting car is not at the low pitch")

	# A nearer car comes: the spare voice takes it, the one pushed out fades and frees.
	var c4 := _driver(-4.0)
	ts.tick()
	_expect(_heard(ts, c4) != null, "a new nearer car does not take the spare voice")
	_expect(_heard(ts, c15) != null and _heard(ts, c15).leaving, "the car pushed out is not leaving")
	_run(ts, 1.0)
	_expect(_heard(ts, c15) == null, "the car pushed out still holds its voice after its fade")

	# A jump (the driver reused elsewhere) and a park free at once.
	c5.pos.x += 30.0
	c10.parked = true
	ts.step(1.0 / 60.0)
	_expect(_heard(ts, c5) == null, "a driver that jumped 30 m keeps its voice")
	_expect(_heard(ts, c10) == null, "a parked driver keeps its voice")

	# An approaching car at full speed is pitched up.
	c4.pos.x = -30.0
	ts.step(1.0 / 60.0)
	ts.tick()
	var come := _heard(ts, c4)
	for i in 60:
		c4.pos.x += 14.0 / 60.0
		ts.step(1.0 / 60.0)
	_expect(come.pitch > TrafficSounds.PITCH_HIGH, "an approaching car is not pitched up (%.3f)" % come.pitch)
	var info := "%d voices, approach pitch %.3f" % [ts.voices.size(), come.pitch]
	ts.free()
	# main.gd's build with no traffic and no trams: a node that hears nothing.
	var world := Node3D.new()
	var lone: Node3D = TrafficSounds.build(world, null, null, func() -> Vector3: return Vector3.ZERO)
	lone.tick()
	lone.step(0.1)
	_expect(lone.get_parent() == world and lone.live == 0, "build with no traffic is not a silent child of the world")
	world.free()
	return info


## The silent tram at the stop must leave the sole tram voice to one that is moving.
func _tram_choice() -> void:
	cars.clear()
	tram_list.clear()
	for z: float in [10.0, 45.0]:
		var tram := Trams.Tram.new()
		tram.pos = Vector3(0.0, 0.0, z)
		tram.rear = Vector2(0.0, z + 30.0)
		tram.v = 0.0 if tram_list.is_empty() else 10.0
		tram_list.append(tram)
	var ts := _make()
	ts.tick()
	_expect(_heard(ts, tram_list[0]) == null and _heard(ts, tram_list[1]) != null,
			"D19 a stopped tram took the only voice from a moving tram 45 m away")
	ts.free()


func _cost() -> String:
	cars.clear()
	tram_list.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 300:
		_driver(rng.randf_range(-400.0, 400.0), 3 if i % 20 == 0 else 0).pos.z = rng.randf_range(-400.0, 400.0)
	for i in 12:
		var tr := Trams.Tram.new()
		tr.pos = Vector3(rng.randf_range(-400.0, 400.0), 0.0, rng.randf_range(-400.0, 400.0))
		tr.rear = Vector2(tr.pos.x, tr.pos.z + 30.0)
		tr.v = 8.0
		tram_list.append(tr)
	var ts := _make()
	var t0 := Time.get_ticks_usec()
	for i in 50:
		ts.tick()
	var tick_us := float(Time.get_ticks_usec() - t0) / 50.0
	t0 = Time.get_ticks_usec()
	for i in 200:
		ts.step(1.0 / 60.0)
	var step_us := float(Time.get_ticks_usec() - t0) / 200.0
	ts.free()
	_expect(tick_us < 2000.0, "a choice among 300 drivers takes %.0f µs" % tick_us)
	return "choice %.0f µs at 5 Hz, step %.1f µs a frame" % [tick_us, step_us]
