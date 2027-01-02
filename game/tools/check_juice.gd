extends SceneTree
## v1.0 juice (2026-11-01): the crash sparks and dust (crash_fx.gd) and the phone's buzzes
## (haptics.gd), without the map.
##   J1 every buzz in scripts/ goes through access.gd / haptics.gd (no other Input.vibrate_handheld);
##   J2 a buzz is raised to the floor a hand feels and capped; a weaker one inside the gap or
##      while one plays is dropped, a stronger one goes; Settings' switch off sends nothing;
##      a tap stays silent, and knock through big each have a stronger pulse; with the pad in
##      use (and plugged in) the buzz rumbles the pad instead of the phone, a touch brings it back
##      to the phone, Vibration off rumbles nothing;
##   J3 metal throws sparks along the contact normal, other surfaces raise dust,
##      and everything is gone and hidden (no draw call, no script) within 2 s;
##   J4 50 hits and 200 scrapes keep the two single-surface pools and their shared material;
##   J5 the sparks bounce on the road, never under it.
##   J6 a money pop reads "+54 zł" / "+1 250 zł", grows with the pay, floats up over the vehicle
##      and is gone (hidden, no script) within 1.6 s; a second pop comes in higher; a payment of
##      0 or less shows nothing; calm mode keeps it still;
##   J7 every district bed in sfx.gd names a real district and a loop that sfx.gd plays.
##   J8 tier sweeps, one burst per episode, Calm camera, and no global time-scale writes.
##   J9 tram rails (rail_feel.gd): a double track crossed square is four knocks (each axle, each
##      track) and four buzzes, on a slant too; beside the rails, over or under them on another
##      level, at a crawl, after a tow and with the car parked there is none; along a rail a few
##      soft touches; a stay on a track's own bed buzzes for BED_HAND_S and then only rocks the
##      body; the car's speed never changes.
##   godot --headless --path game --fixed-fps 60 --quit-after 2000 --script res://tools/check_juice.gd -- --nosave

const Haptics := preload("res://scripts/haptics.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Access := preload("res://scripts/access.gd")
const CrashFx := preload("res://scripts/crash_fx.gd")
const MoneyPop := preload("res://scripts/money_pop.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Car := preload("res://scripts/car.gd")
const CollideRules := Car.CollideRules
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Feedback := CollideRules.Feedback
const DT := 1.0 / 60.0
const RailFeel := preload("res://scripts/rail_feel.gd")
const Fakes := preload("res://tools/fakes.gd")


## J9's car: what rail_feel.gd reads of car.gd, and the rocks it was given.
class RailCar extends CharacterBody3D:
	signal relocated
	var model := "hatch"
	var parked := false
	var in_water := false
	var rocks := 0
	func rail_knock(_pitch: float, _roll: float) -> void:
		rocks += 1


## J9: drives a car from `from` to `to` at `v` m/s over `tracks`, -> [knocks, touches, trembles, rocks, buzzes].
## The haptics' clock goes with the car, a frame of `frame` steps at a time as on a phone at 60 or 30.
func _over_rails(tracks: Array, from: Vector2, to: Vector2, v: float, y := 0.0, parked := false, frame := 1, xings := []) -> Array:
	var car := RailCar.new()
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	root.add_child(car)
	car.parked = parked
	var feel: Node = RailFeel.build(root, car, map, null, {"trams": tracks, "tram_xings": xings})
	feel.set_physics_process(false)
	_forget_buzzes()
	var way := (to - from).normalized()
	car.basis = Basis(Vector3.UP, atan2(-way.x, -way.y))
	var buzzes := Haptics.count
	for i in ceili(from.distance_to(to) / (v * DT)):
		car.position = Vector3(from.x, y, from.y) + Vector3(way.x, 0.0, way.y) * v * DT * i
		Haptics.test_usec = int((i - i % frame) * DT * 1e6)
		feel.step(DT)
	for i in 30:  # the last pulse may still wait its turn
		Haptics.test_usec += int(DT * 1e6)
		feel._play_pulses(DT)
	Haptics.test_usec = -1
	_forget_buzzes()
	var out := [feel.knocks, feel.touches, feel.trembles, car.rocks, Haptics.count - buzzes]
	for n: Node in [feel, car, map]:
		n.free()
	return out


func _forget_buzzes() -> void:
	Haptics._last_end_usec = 0
	Haptics._last_usec = -Haptics.GAP_USEC
	Haptics.last_amp = 0.0


## J9: drives to each of `stops` along x (metres) in turn at 4 m/s without turning round, `tow` a move between
## two of them by the game itself -> the knocks of each leg, and the distances from the car's middle at which they came.
func _rail_legs(tracks: Array, stops: Array, model := "hatch", tow := -1) -> Array:
	var car := RailCar.new()
	car.model = model
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	root.add_child(car)
	car.basis = Basis(Vector3.UP, -PI / 2.0)  # looks along +x
	var feel: Node = RailFeel.build(root, car, map, null, {"trams": tracks})
	feel.set_physics_process(false)
	var legs := []
	var places := []
	car.position.x = stops[0]
	for i in range(1, stops.size()):
		var before: int = feel.knocks
		if tow == i:
			car.position.x = stops[i]
			car.relocated.emit()
		while not is_equal_approx(car.position.x, stops[i]):
			car.position.x = move_toward(car.position.x, stops[i], 4.0 * DT)
			var had: int = feel.knocks
			feel.step(DT)
			if feel.knocks > had:
				places.append(car.position.x)
		for k in 3:
			feel.step(DT)
		legs.append(feel.knocks - before)
	for n: Node in [feel, car, map]:
		n.free()
	return [legs, places]


func _check_rails(fails: Array[String]) -> void:
	# Two tracks 3.4 m apart, running north, in the street.
	var pair := [{"p": [0.0, -60.0, 0.0, 0.0, 0.0, 60.0]}, {"p": [3.4, -60.0, 3.4, 60.0]}]
	var bed := [{"p": [0.0, -60.0, 0.0, 60.0], "bed": [[20.0, 120.0]]}]
	for v: float in [4.0, 14.0, 30.0, 37.5]:
		for slant: float in [0.0, 12.0]:
			for frame: int in [1, 2]:
				for off: float in [0.0, 0.2, 0.4]:
					var got := _over_rails(pair, Vector2(-12.0 + off, -slant), Vector2(15.4, slant), v, 0.0, false, frame)
					if got[0] != 4 or got[4] != 4 or got[2] != 0:
						fails.append("J9 a double track at %.1f m/s, slant %.0f, %d steps a frame: %d knocks, %d buzzes, %d trembles" % [v, slant, frame, got[0], got[4], got[2]])
	# Back over the second track, stopped 2.5 m past it: both tracks knock again.
	var back := _rail_legs(pair, [-12.0, 5.9, -12.0])
	if back[0] != [4, 4]:
		fails.append("J9 over a double track and back in reverse: %s knocks" % [back[0]])
	# A tow of 2.3 m puts the front wheels over the rail: nothing is felt.
	var towed := _rail_legs(pair, [-6.0, -2.5, -0.2], "hatch", 2)
	if towed[0][1] != 0:
		fails.append("J9 a short tow over a rail knocked %d times" % towed[0][1])
	# The sightseeing bus's back axle comes its own 4.45 m after the front one.
	var bus: Array = _rail_legs([pair[0]], [-12.0, 12.0], "ogorek")[1]
	if bus.size() != 2 or absf(bus[1] - bus[0] - 4.45) > 0.15:
		fails.append("J9 the bus's axles knocked at %s" % [bus])
	for quiet: Array in [["beside the rails", _over_rails(pair, Vector2(-4.0, -50.0), Vector2(-4.0, 50.0), 14.0)],
			["on a bridge over them", _over_rails(pair, Vector2(-12.0, 0.0), Vector2(15.4, 0.0), 14.0, 5.0)],
			["at a crawl", _over_rails(pair, Vector2(-3.0, 0.0), Vector2(3.0, 0.0), 1.0)],
			["towed over them", _over_rails(pair, Vector2(-12.0, 0.0), Vector2(15.4, 0.0), 6.0 / DT)],
			["parked", _over_rails(pair, Vector2(-12.0, 0.0), Vector2(15.4, 0.0), 14.0, 0.0, true)]]:
		if quiet[1] != [0, 0, 0, 0, 0]:
			fails.append("J9 the car %s felt rails: %s" % quiet)
	var along := _over_rails(pair, Vector2(-0.6, -50.0), Vector2(0.6, 50.0), 14.0)
	if along[0] != 0 or along[1] < 1 or along[1] > 6:
		fails.append("J9 along a rail: %s" % [along])
	# A road paved over the bed has rails and no sleepers.
	for xing: Dictionary in [{"p": [-20.0, 0.0, 20.0, 0.0], "w": 30.0, "k": "road"}, {"p": [0.0, 0.0], "w": 1.0, "foot": [-20.0, -15.0, 20.0, -15.0, 20.0, 15.0, -20.0, 15.0]}]:
		var flush := _over_rails(bed, Vector2(-6.0, -8.0), Vector2(6.0, 8.0), 6.0, 0.0, false, 1, [xing])
		if flush[0] != 2 or flush[2] != 0:
			fails.append("J9 a paved crossing over a bed: %s" % [flush])
	# The phone's city has only the game's index: the crossings must be in it, and smooth, as on the whole map.
	var whole: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var phone := Fakes.phone_map(whole)
	var feel: Node = RailFeel.new()
	feel.pave(phone.data.get("tram_xings", []))
	var rough := 0
	for x: Dictionary in whole["tram_xings"]:
		var line: Array = x["p"]
		var at := (Vector2(line[0], line[1]) + Vector2(line[line.size() - 2], line[line.size() - 1])) * 0.5
		if line.size() == 4 and not x.has("foot") and not feel._on_paving(at):
			rough += 1
	if rough > 0 or whole["tram_xings"].is_empty():
		fails.append("J9 on the phone's map %d crossings over the tracks feel like sleepers" % rough)
	feel.free()
	phone.free()
	var stay := _over_rails(bed, Vector2(0.0, -30.0), Vector2(0.0, 58.0), 10.0)
	if stay[2] < 3 or stay[2] > ceili(RailFeel.BED_HAND_S / RailFeel.BED_GAP) or stay[3] < 2 * stay[2]:
		fails.append("J9 a stay on a track's bed: %s" % [stay])


func _initialize() -> void:
	var fails: Array[String] = []

	# J1: one path for buzzes.
	var dir := DirAccess.open("res://scripts")
	for f in dir.get_files():
		if f.ends_with(".gd") and not f in ["haptics.gd", "access.gd"]:
			var text := FileAccess.get_file_as_string("res://scripts/" + f)
			for line in text.split("\n"):
				if line.contains("Input.vibrate_handheld(") and not line.strip_edges().begins_with("#"):
					fails.append("J1 %s calls Input.vibrate_handheld directly" % f)

	# J2: the floor, the cap, the gap, the switch.
	Access.vibration = true
	var n0 := Haptics.count
	Haptics.buzz(25, 0.3)
	if Haptics.count != n0 + 1 or Haptics.last_ms != Haptics.FLOOR_MS or not is_equal_approx(Haptics.last_amp, Haptics.FLOOR_AMP):
		fails.append("J2 a 25 ms / 0.3 buzz went out as %d ms / %.2f (floor %d / %.2f)" % [Haptics.last_ms, Haptics.last_amp, Haptics.FLOOR_MS, Haptics.FLOOR_AMP])
	Haptics.buzz(40, 0.4)
	if Haptics.count != n0 + 1:
		fails.append("J2 a weaker buzz right after one was not dropped")
	Haptics.buzz(5000, 1.0)
	if Haptics.count != n0 + 2 or Haptics.last_ms != Haptics.CEIL_MS:
		fails.append("J2 a stronger buzz was dropped or not capped (%d ms)" % Haptics.last_ms)
	Access.vibration = false
	Haptics.buzz(200, 1.0)
	Haptics.knock(CollideRules.FEEDBACK[Feedback.BIG]["buzz"])
	if Haptics.count != n0 + 2:
		fails.append("J2 buzzes went out with Vibration off")
	Access.vibration = true
	var n1 := Haptics.count
	Haptics.knock(CollideRules.FEEDBACK[Feedback.TAP]["buzz"])
	if Haptics.count != n1:
		fails.append("J2 a tap buzzed")
	var pulse_ms := 0
	var pulse_amp := 0.0
	for tier: Feedback in [Feedback.KNOCK, Feedback.CRASH, Feedback.BIG]:
		Haptics._last_end_usec = 0
		Haptics._last_usec = -Haptics.GAP_USEC
		var pulse: Vector2 = CollideRules.FEEDBACK[tier]["buzz"]
		Haptics.knock(CollideRules.FEEDBACK[tier]["buzz"])
		if Haptics.last_ms != int(pulse.x) or not is_equal_approx(Haptics.last_amp, pulse.y) \
				or Haptics.last_ms <= pulse_ms or Haptics.last_amp <= pulse_amp:
			fails.append("J2 tier %d buzzed %d ms / %.2f" % [tier, Haptics.last_ms, Haptics.last_amp])
		pulse_ms = Haptics.last_ms
		pulse_amp = Haptics.last_amp
	if Haptics.count != n1 + 3:
		fails.append("J2 expected one buzz for each of knock, crash and big")
	# J2, the pad's rumble.
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_A
	press.pressed = true
	Gamepad.note(press)
	Gamepad.fake_connected = true
	var r0 := Haptics.rumbles
	var c0 := Haptics.count
	Haptics._last_end_usec = 0
	Haptics._last_usec = -Haptics.GAP_USEC
	Haptics.last_amp = 0.0
	Haptics.knock(CollideRules.FEEDBACK[Feedback.BIG]["buzz"])
	if Haptics.rumbles != r0 + 1 or Haptics.count != c0 + 1:
		fails.append("J2 a crash with the pad in use didn't rumble the pad (%d rumbles)" % (Haptics.rumbles - r0))
	Access.vibration = false
	Haptics._last_end_usec = 0
	Haptics.last_amp = 0.0
	Haptics.knock(CollideRules.FEEDBACK[Feedback.BIG]["buzz"])
	if Haptics.rumbles != r0 + 1:
		fails.append("J2 the pad rumbled with Vibration off")
	Access.vibration = true
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	Gamepad.note(touch)
	Haptics._last_end_usec = 0
	Haptics._last_usec = -Haptics.GAP_USEC
	Haptics.last_amp = 0.0
	Haptics.knock(CollideRules.FEEDBACK[Feedback.BIG]["buzz"])
	if Haptics.rumbles != r0 + 1 or Haptics.count != c0 + 2:
		fails.append("J2 after a touch the buzz didn't go back to the phone")
	Gamepad.fake_connected = false
	print("haptics: floor %d ms / %.2f, cap %d ms, a hard crash %d ms / %.2f" % [
			Haptics.FLOOR_MS, Haptics.FLOOR_AMP, Haptics.CEIL_MS, Haptics.last_ms, Haptics.last_amp])

	# J3: use the same contact facing +X for metal and masonry.
	var fx := CrashFx.new()
	root.add_child.call_deferred(fx)
	await process_frame
	_check_rails(fails)
	var at := Vector3(10.0, 0.6, -5.0)
	var normal := Vector3(1.0, 0.0, 0.0)
	fx.crash(at, normal, Vector3(-8.0, 0.0, -11.0), Feedback.CRASH, 0.0, true)
	if not fx._sparks.visible or fx._dust.visible or fx._du_next != 0:
		fails.append("J3 metal should activate only the sparks pool")
	fx.crash(at, normal, Vector3(-8.0, 0.0, -11.0), Feedback.CRASH, 0.0, false)
	var sparks := 0
	for k in CrashFx.SPARKS:
		if fx._sp_age[k] < fx._sp_life[k]:
			sparks += 1
	var dust := 0
	for k in CrashFx.DUST:
		if fx._du_age[k] < fx._du_life[k]:
			dust += 1
	if fx.bursts != 2 or sparks != 20 or dust != 13:
		fails.append("J3 a 14 m/s crash threw %d sparks and %d dust" % [sparks, dust])
	if not (fx._sparks.visible and fx._dust.visible and fx.is_processing()):
		fails.append("J3 the pools didn't show")
	var out := 0.0
	var lowest := INF
	var frames := 0
	for i in 8:
		fx._process(1.0 / 60.0)
		frames += 1
	for k in CrashFx.SPARKS:
		if fx._sp_age[k] < fx._sp_life[k]:
			out += (fx._sp_pos[k] - at).dot(normal)
	if out <= 0.0:
		fails.append("J3 the sparks didn't fly out of the wall (%.2f)" % out)
	while fx.is_processing() and frames < 240:
		fx._process(1.0 / 60.0)
		frames += 1
		for k in CrashFx.SPARKS:
			if fx._sp_age[k] < fx._sp_life[k]:
				lowest = minf(lowest, fx._sp_pos[k].y)
	if fx.is_processing() or fx._sparks.visible or fx._dust.visible or frames > 120:
		fails.append("J3 still showing after %d frames" % frames)
	print("crash fx: %d sparks, %d dust at 14 m/s, gone after %d frames (%.2f s)" % [sparks, dust, frames, frames / 60.0])

	# J5: never under the road.
	if lowest < -0.001:
		fails.append("J5 a spark went %.2f m under the road" % lowest)

	# J4: none leaves the pools idle. Fifty hits preserve nodes, meshes and materials.
	fx.crash(at, normal, Vector3.ZERO, Feedback.NONE, 0.0, true)
	if fx.bursts != 2 or fx.is_processing():
		fails.append("J4 a hit below tap woke the pools")
	var nodes := fx.get_children()
	var material := fx._sparks.material_override
	var spark_mesh := fx._sparks.multimesh
	var dust_mesh := fx._dust.multimesh
	for i in 50:
		fx.crash(at, normal, Vector3.ZERO, Feedback.BIG, 0.0, i % 2 == 0)
	if nodes.size() != 2 or fx.get_children() != nodes or spark_mesh != fx._sparks.multimesh \
			or dust_mesh != fx._dust.multimesh or fx._dust.material_override != material \
			or fx._sparks.material_override != material or fx.bursts != 52:
		fails.append("J4 50 hits changed the particle nodes, meshes or materials")
	for pool: MultiMeshInstance3D in nodes:
		if pool.multimesh.mesh.get_surface_count() != 1 or pool.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			fails.append("J4 a pool added surfaces or shadow draws")
	print("particle pools after 50 hits: %d MultiMeshes, %d/%d slots, one surface each, shadows off" % [
		fx.get_child_count(), spark_mesh.instance_count, dust_mesh.instance_count])
	var thrown := fx.sparks_thrown
	for i in 200:
		fx.scrape(at + Vector3(0.0, 0.0, -0.5 * i), normal, Vector3(0.0, 0.0, -12.0), 12.0, 0.0)
		fx._process(1.0 / 60.0)
	if fx._sp_pos.size() != CrashFx.SPARKS or fx._sp_buf.size() != CrashFx.SPARKS * 16 or fx.sparks_thrown - thrown < 400:
		fails.append("J4 the scrape ring grew or threw too few (%d, %d)" % [fx._sp_pos.size(), fx.sparks_thrown - thrown])
	fx.scrape(at, normal, Vector3.ZERO, 3.0, 0.0)
	print("scrape: %d sparks over 200 calls, ring %d" % [fx.sparks_thrown - thrown, fx._sp_pos.size()])
	# The cost of a frame with every slot alive (the worst case: a hard crash during a scrape).
	fx.crash(at, normal, Vector3(0.0, 0.0, -20.0), Feedback.BIG, 0.0, true)
	fx.crash(at, normal, Vector3(0.0, 0.0, -20.0), Feedback.BIG, 0.0, false)
	fx.crash(at, normal, Vector3(0.0, 0.0, -20.0), Feedback.BIG, 0.0, false)
	var t0 := Time.get_ticks_usec()
	for i in 10:
		fx._process(1.0 / 600.0)
	print("crash fx frame, all %d slots alive: %.0f µs of script" % [CrashFx.SPARKS + CrashFx.DUST, (Time.get_ticks_usec() - t0) / 10.0])
	fx.queue_free()

	# J6: the money pop.
	if MoneyPop.text_for(54) != "+54 zł" or MoneyPop.text_for(1250) != "+1 250 zł":
		fails.append("J6 the pop's text: '%s', '%s'" % [MoneyPop.text_for(54), MoneyPop.text_for(1250)])
	if MoneyPop.size_for(20) >= MoneyPop.size_for(200) or MoneyPop.size_for(9999) != MoneyPop.SIZE_MAX:
		fails.append("J6 the pop doesn't grow with the pay")
	var car_at := [Vector3(4.0, 0.0, 4.0)]
	var mp := MoneyPop.new()
	mp.anchor = func() -> Vector3: return car_at[0]
	root.add_child.call_deferred(mp)
	await process_frame
	Access.calm = false
	mp.pop(0)
	mp.pop(-30)
	if mp.shown != 0 or mp.is_processing():
		fails.append("J6 a payment of 0 or less showed a pop")
	mp.pop(54)
	mp.pop(80)
	var first := mp._labels[0]
	var second := mp._labels[1]
	if mp.shown != 2 or not first.visible or not mp.is_processing() or second.global_position.y <= first.global_position.y:
		fails.append("J6 two pops didn't stack (%.2f over %.2f)" % [second.global_position.y, first.global_position.y])
	var y0 := first.global_position.y
	car_at[0] = Vector3(30.0, 0.0, 4.0)
	var mf := 0
	while mp.is_processing() and mf < 240:
		mp._process(1.0 / 60.0)
		mf += 1
		if mf == 40 and (first.global_position.y <= y0 + 1.0 or absf(first.global_position.x - 30.0) > 0.01):
			fails.append("J6 the pop didn't rise with the vehicle (y %.2f from %.2f, x %.2f)" % [first.global_position.y, y0, first.global_position.x])
	if mp.is_processing() or first.visible or second.visible or mf > 100:
		fails.append("J6 still showing after %d frames" % mf)
	Access.calm = true
	mp.pop(54)
	var y1 := mp._labels[0].global_position.y
	for i in 30:
		mp._process(1.0 / 60.0)
	if absf(mp._labels[0].global_position.y - y1) > 0.001 or mp._labels[0].scale != Vector3.ONE:
		fails.append("J6 calm mode still moved or scaled the pop")
	Access.calm = false
	for i in 4:
		mp.pop(10)
	mp.pop(10)
	if mp.shown != 8 or mp._labels.size() != MoneyPop.POPS:
		fails.append("J6 the ring grew or lost a pop (%d, %d)" % [mp.shown, mp._labels.size()])
	print("money pop: stacked, rose with the vehicle, gone after %d frames (%.2f s), calm still" % [mf, mf / 60.0])
	mp.queue_free()

	# J7: the district beds.
	var ids := {}
	for d in JSON.parse_string(FileAccess.get_file_as_string("res://data/districts.json"))["districts"]:
		ids[str(d["id"])] = true
	for id in Sfx.DISTRICT_BEDS:
		var bed := str(Sfx.DISTRICT_BEDS[id])
		if not ids.has(id) or not Sfx.LOOPS.has(bed) or not FileAccess.file_exists("res://audio/sfx/%s.wav.import" % bed):
			fails.append("J7 district bed %s -> %s names a missing district, loop or file" % [id, bed])
	if not Sfx.SHOTS.has("coin"):
		fails.append("J7 sfx.gd has no coin")
	print("district beds: %d districts, %d beds" % [Sfx.DISTRICT_BEDS.size(), Sfx.LOOPS.size()])

	_check_tiers(fails)
	_check_shake(fails)
	_check_time_scale("res://scripts", fails)
	await _check_episodes(fails)

	for f in fails:
		print("  " + f)
	print("check_juice: %s" % ("OK" if fails.is_empty() else "%d FAILED" % fails.size()))
	quit(0 if fails.is_empty() else 1)


## Closing speed can only raise the tier, for each mass class.
func _check_tiers(fails: Array[String]) -> void:
	for mass: CollideRules.FeedbackMass in CollideRules.FeedbackMass.values():
		var last := Feedback.NONE
		var seen: Array[Feedback] = []
		for sample in 401:
			var tier := CollideRules.feedback_tier(sample * 0.1, mass)
			if tier < last:
				fails.append("J8 mass %d went down a tier at %.1f m/s" % [mass, sample * 0.1])
			if tier not in seen:
				seen.append(tier)
			last = tier
		if seen.size() != CollideRules.FEEDBACK.size():
			fails.append("J8 mass %d missed some feedback tiers: %s" % [mass, seen])
	if CollideRules.feedback_tier(16.0, CollideRules.FeedbackMass.HEAVY) != Feedback.BIG \
			or CollideRules.feedback_tier(12.0, CollideRules.FeedbackMass.LIGHT) != Feedback.KNOCK:
		fails.append("J8 mass class failed to change the tier")


## Check the production camera calculation at the start, halfway through and after a pulse.
func _check_shake(fails: Array[String]) -> void:
	Access.calm = false
	if CrashFx.impact_share(Feedback.TAP, Vector2.RIGHT, 0.0) != Vector2.ZERO:
		fails.append("J8 a tap moved the camera")
	for tier: Feedback in [Feedback.KNOCK, Feedback.CRASH, Feedback.BIG]:
		var row: Dictionary = CollideRules.FEEDBACK[tier]
		var start := CrashFx.impact_share(tier, Vector2.RIGHT, 0.0)
		var half := CrashFx.impact_share(tier, Vector2.RIGHT, float(row["shake"]) * 0.5)
		if start.x <= 0.0 or absf(half.x) > start.x * 0.25 \
				or CrashFx.impact_share(tier, Vector2.RIGHT, row["shake"]) != Vector2.ZERO:
			fails.append("J8 tier %d camera shake did not decay on schedule" % tier)
		Access.calm = true
		if CrashFx.impact_share(tier, Vector2.RIGHT, 0.0) != Vector2.ZERO:
			fails.append("J8 Calm moved the camera at tier %d" % tier)
		Access.calm = false
	# The lens behind the car and inside it: thrown on the way the car was going, level, home in time.
	for tier: Feedback in [Feedback.KNOCK, Feedback.CRASH, Feedback.BIG]:
		var out := CrashFx.lens_throw(tier, Vector3(0.0, 0.5, 1.0), CrashFx.LENS_RISE)
		if out.z >= 0.0 or out.y != 0.0 or out.length() > 0.5 \
				or CrashFx.lens_throw(tier, Vector3.BACK, 0.0) != Vector3.ZERO \
				or CrashFx.lens_throw(tier, Vector3.BACK, CrashFx.LENS_TIME[tier]) != Vector3.ZERO:
			fails.append("J8 tier %d threw the lens behind the car the wrong way or left it there" % tier)
		Access.calm = true
		if CrashFx.lens_throw(tier, Vector3.BACK, CrashFx.LENS_RISE) != Vector3.ZERO:
			fails.append("J8 Calm moved the lens at tier %d" % tier)
		Access.calm = false
	if CollideRules.FEEDBACK_PUNCH_TIME > 0.05 or CollideRules.FEEDBACK[Feedback.KNOCK]["punch"] != 0.0:
		fails.append("J8 the accent exceeded 50 ms or played below crash")


## Detect assignments and explicit setter calls in game scripts.
func _check_time_scale(path: String, fails: Array[String]) -> void:
	var write := RegEx.create_from_string(r"Engine\s*\.\s*(time_scale\s*(\+=|-=|\*=|/=|=(?!=))|set_time_scale\s*\(|set\s*\(\s*[&]?[\x22\x27]time_scale)")
	var dir := DirAccess.open(path)
	for file in dir.get_files():
		if file.ends_with(".gd"):
			for line in FileAccess.get_file_as_string(path.path_join(file)).split("\n"):
				if not line.strip_edges().begins_with("#") and write.search(line) != null:
					fails.append("J8 %s writes Engine.time_scale" % file)
	for folder in dir.get_directories():
		_check_time_scale(path.path_join(folder), fails)


## Use the real contact path, keeping the collider pressed for longer than the episode gap.
func _check_episodes(fails: Array[String]) -> void:
	var world := Node3D.new()
	root.add_child(world)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20.0, 2.0, 1.0)
	shape.shape = box
	wall.position = Vector3(0.0, 1.0, -2.55)
	wall.add_child(shape)
	world.add_child(wall)
	var car := Car.new()
	world.add_child(car)
	car.set_physics_process(false)
	var recorded: Array[Feedback] = []
	car.collision_feedback.connect(func(_body: Object, tier: Feedback, _point: Vector3,
			_normal: Vector3, _incoming: Vector3) -> void: recorded.append(tier))
	for preset in CollideRules.PRESETS:
		car.collide = preset
		car.relocate(Transform3D.IDENTITY)
		recorded.clear()
		for i in 24:
			await physics_frame
			car.global_transform = Transform3D.IDENTITY
			car.vel = Vector3.FORWARD * (8.0 if i == 0 else 22.0)
			car._step(DT)
		if recorded != [Feedback.KNOCK]:
			fails.append("J8 %s: held contact wanted one knock, got %s" % [preset, recorded])
		car.global_position = Vector3.BACK * 5.0
		for i in 18:
			await physics_frame
			car.vel = Vector3.ZERO
			car._step(DT)
		await physics_frame
		car.global_transform = Transform3D.IDENTITY
		car.vel = Vector3.FORWARD * 22.0
		car._step(DT)
		if recorded != [Feedback.KNOCK, Feedback.BIG]:
			fails.append("J8 %s: separated contact wanted a fresh big hit, got %s" % [preset, recorded])
	print("collision feedback: held and re-armed contacts checked across %d presets" % CollideRules.PRESETS.size())
	world.free()
