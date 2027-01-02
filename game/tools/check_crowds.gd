extends SceneTree
## Loop MW-3 (docs/design/vision.md 3.1-3.3, 4.5): the night and the river's crowds
## (scripts/crowds.gd), headless, from the committed map data (map/centrum.json, like
## check_places and check_city_sounds) and data/places.json; seeded, no clock of its own:
##   1. the city clock: the Dawn look (Świt) and --clock= on the fixed looks' "always Friday";
##   2. the queue formula (max_len × hour curve × weekday) on synthetic clocks and weekdays,
##      Lusterko's Sunday morning, --crowd=2 and the Low tier's half, the caps;
##   3. the steps curve (hour × month × rain, the sunset's 1.0), the guitarist, Plac Zbawiciela's
##      summer Fri/Sat crowd, the police's hours, the dawn crowd's window and count (20-40);
##   4. the sites at their places (five queues on a footway within 40 m, the steps, Plan C);
##   5. the door: a rejection every 30-60 s while a queue of 4+ is on screen (none off screen or
##      with a short queue; each a `club_door` reject line); the car at the door's `car` line once
##      a club a night, never fast or flying (the garage loop: painted black, `car_black` instead,
##      and no egg asked at Smoła's door);
##   6. the dawn crowd's routes over the real footways (A*), and on a synthetic grid; its walkers
##      (30 at 05:45 in the Dawn look, none on a Live Wednesday, none at 09:00) on their routes;
##   7. the levels the eggs read, and the eggs E03 E04 E10 E14 E15 firing on synthetic inputs
##      only with their crowd (E15 on its third different day), each reward once;
##   8. the tick's cost;
##  10. first scene item 6 (2026-11-02): the start's street sites (FIRST_SCENE) by its furniture,
##      every figure on a footway within the site's reach and inside main.gd's FIRST_SCENE box, the
##      `street` curve never empty from 8 to 21, thinner in rain and winter, people there at the
##      Day look's 14:00, the café sites with sitters and the kiosk's all standing;
##   9. F's asks (2026-10-30): Level 26 stands on the tower (its place inside a building part of
##      100 m or more in the map data), its door queue on a footway, the roof ring on a synthetic
##      tower (every ray on the facade or at most a cell outside it, one height).
##  11. Kładka Abakanowicz (2026-11-20): its two crowd sites from the map's stamp, every sitter on a seat
##      row over the walk and every stander on it, inside the deck's widest strip.
##  12. Rain: all three walking crowds hide their umbrellas when they end, and pedestrian
##      umbrellas receive the current people buffer only while it rains.
##  13. The people on benches (bench_folk.gd): nobody sits in the rain; a car driven over a bench from
##      twelve sides at three speeds, straight and swerving, never touches anybody, they run and come
##      back to their seats once it has gone; a car that only roars past makes them hop.
## Prints "check_crowds: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_crowds.gd [-- --verbose]

const Landmarks := preload("res://scripts/landmarks.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Notebook := preload("res://scripts/notebook.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const Wallet := preload("res://scripts/wallet.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Fakes := preload("res://tools/fakes.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Weather := preload("res://scripts/weather.gd")
const BenchFolk := preload("res://scripts/bench_folk.gd")
const TickTurns := preload("res://scripts/tick_turns.gd")
const CityLife := preload("res://scripts/city_life.gd")
const CitySounds := preload("res://scripts/city_sounds.gd")
const Packs := preload("res://scripts/packs.gd")
const Tape := preload("res://scripts/tape.gd")


class TurnLife extends CityLife:
	var step_seen := 0.0

	func tick(step: float) -> void:
		step_seen = step


class TurnSounds extends CitySounds:
	var step_seen := 0.0

	func tick(_ear: Vector2, _now: Dictionary, step: float) -> void:
		step_seen = step


class TurnPacks extends Packs:
	var step_seen := 0.0

	func tick(step: float) -> void:
		step_seen = step

	func move_packs() -> void:
		pass

	func dance() -> void:
		pass


class TurnTape extends Tape:
	func tick(_pos: Vector3, _kmh: float, _flying: bool, _away: bool) -> void:
		pass


class TurnNotebook extends Notebook:
	func _update_minimap(_p: Vector2) -> void:
		pass


var problems: Array[String] = []
var verbose := false
## The synthetic world the crowds see.
var now := {"hour": 1.0, "weekday": 6}
var cal := {"live": false, "month": 7, "date": 0, "look": "Night", "rain": false, "sunset": 19.5}
var eye := Vector3.ZERO
var veh: Array = [Vector3.INF, 0.0, false]
var seen := true


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	_check_clock()
	_check_rules()
	var path := "res://map/centrum.json"
	if not FileAccess.file_exists(path):
		path = "res://map/index.json"
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var book: Notebook = Notebook.new()
	root.add_child(book)
	if not data is Dictionary or not book.setup(data):
		print("check_crowds: PROBLEM (no map data or places.json)")
		quit(1)
		return
	var dlg := Fakes.Dialogue.new()
	dlg.say_words = ["…", "…"]
	root.add_child(dlg)
	var c: Crowds = _make(book.places, data, dlg, 1.0)
	_check_sites(c)
	_check_first_scene(c)
	_check_decks(c, data)
	_check_level26(c, book, data)
	# The prebuilt city's index (map/index.res) has neither buildings nor site_parts: LORETKA's
	# terrace (its plan from the hotel's outline alone) must stay a crowd site there too.
	var bare := {"landmarks": (data as Dictionary).get("landmarks", [])}
	_expect(not Crowds.Landmarks.loretka_plan(bare).is_empty(), "LORETKA's terrace has no plan without the building parts (the prebuilt index)")
	_check_bars(c, data)
	_check_norblin(c)
	_check_kladka(c, data)
	_check_door(c, dlg)
	var weather := Weather.new()
	weather.state = Weather.RAIN
	c.weather = weather
	var cost := _check_dawn(c, data)
	_check_office(c, data, dlg)
	_check_campus(c, dlg)
	c.weather = null
	weather.free()
	await _check_pedestrian_umbrellas()
	_check_benches()
	_check_grid_routes()
	_check_eggs(c, book)
	_check_street_reach(c)
	_check_slices(book.places, data)
	await _check_turns()
	var n_sites := c.sites.size()
	c.queue_free()
	book.queue_free()
	dlg.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_crowds: OK (clock and Dawn, queues on synthetic clocks, steps, Plan C, police, dawn window; %d sites; door %d rejections in 300 s; dawn routes %d; office routes %d; walkers 30; umbrellas; eggs E03 E04 E10 E14 E15; tick %.1f µs)" % [
				n_sites, _rejections, _routes, _office_routes, cost])
		quit(0)
	else:
		for p in problems:
			print("  problem: ", p)
		print("check_crowds: %d problems" % problems.size())
		quit(1)


## A row of benches in the open and a car sent at them.
func _check_benches() -> void:
	_expect(BenchFolk.level(14.0, 7, true) == 0.0, "somebody sits on a wet bench")
	_expect(BenchFolk.level(14.0, 7, false) > BenchFolk.level(3.0, 7, false), "as many on the benches at 3:00 as at 14:00")
	var row := Node3D.new()
	var seats := PackedFloat32Array()
	for i in 60:
		seats.append_array([float(i % 10) * 9.0, 0.0, float(i / 10) * 9.0, 0.7 * i])
		seats.append_array([float(i % 10) * 9.0 + 0.9 * cos(0.7 * i), 0.0, float(i / 10) * 9.0 - 0.9 * sin(0.7 * i), 0.7 * i])  # a second one into its end, as the map has
	row.set_meta(BenchFolk.MapBuilder.SEATS, seats)
	row.add_to_group(BenchFolk.MapBuilder.SEATS)
	root.add_child(row)
	var f := BenchFolk.new()
	var car := [Vector3(500.0, 0.0, 0.0), 0.0, false]
	f.clock = func() -> Dictionary: return {"hour": 14.0, "weekday": 3}
	f.focus = func() -> Vector3: return Vector3(40.0, 0.0, 25.0)
	f.vehicle = func() -> Array: return car
	root.add_child(f)
	f.set_process(false)
	f._scan(Vector2(40.0, 25.0))
	var people := 0
	var sat: Array[Vector3] = []
	for b: BenchFolk.Bench in f.benches.values():
		people += b.folk.size()
		for p in b.folk:
			for other in sat:
				_expect(p.home.distance_to(other) > 0.5, "two people sit %.2f m from each other at %s" % [p.home.distance_to(other), p.home])
			sat.append(p.home)
	_expect(people > 20 and people <= BenchFolk.MAX, "%d people on 60 benches (want 21 to %d)" % [people, BenchFolk.MAX])
	const DT := 1.0 / 30.0
	var closest := INF
	for run in 72:
		var way := Vector2.RIGHT.rotated(TAU * run / 12.0 + 0.1)
		var kmh: float = [25.0, 60.0, 110.0][(run / 12) % 3]
		var target: BenchFolk.Bench = f.benches.values()[run % f.benches.size()]
		var at := Vector2(target.at.x, target.at.z) - way * 70.0
		var bend := 0.12 if run >= 36 else 0.0
		for k in ceili(140.0 / (kmh / 3.6 * DT)):
			way = way.rotated(bend * DT * sin(k * 0.2))
			at += way * kmh / 3.6 * DT
			car[0] = Vector3(at.x, 0.0, at.y)
			car[1] = kmh
			f.step(DT)
			var side := Vector2(-way.y, way.x)
			for b: BenchFolk.Bench in f.benches.values():
				for p in b.folk:
					var d := Vector2(p.pos.x, p.pos.z) - at
					if absf(d.dot(way)) < 2.1:
						closest = minf(closest, absf(d.dot(side)))
		car[0] = Vector3(500.0, 0.0, 0.0)
		car[1] = 0.0
		for k in 400:
			f.step(DT)
		for b: BenchFolk.Bench in f.benches.values():
			for p in b.folk:
				_expect(p.act == BenchFolk.Do.SIT and p.pos.is_equal_approx(p.home) and not b.fled, "run %d: somebody isn't back on the bench 13 s after the car left" % run)
	_expect(closest > 0.9, "a car driven over a bench passes %.2f m from somebody's middle (want 0.9: its own side)" % closest)
	_expect(f.flights >= 72, "%d benches emptied in 72 runs" % f.flights)
	# Whoever ran gets a word in once they have looked back and the car has stopped, not before.
	var talk := Fakes.Dialogue.new()
	f.dialogue = talk
	var first: BenchFolk.Bench = f.benches.values()[0]
	for k in 150:
		car[0] = first.at + Vector3(minf(-20.0 + k * 0.5, -4.0), 0.0, 0.0)
		car[1] = 54.0 if k < 32 else 0.0
		if k == 32:  # the street is quiet while the car drives (say answers []), then it may be heard
			talk.forget()
			talk.say_words = ["x", "x"]
		f.step(DT)
	_expect(talk.said == ["bench_folk:run"], "a car stopped at a bench hears %s (want one line, tag run)" % [talk.said])
	f.dialogue = null
	talk.free()
	car[0] = Vector3(500.0, 0.0, 0.0)
	for k in 500:
		f.step(DT)
	var before := f.flights
	var one: BenchFolk.Bench = f.benches.values()[0]
	f.benches = {one.key: one}
	for k in 60:
		car[0] = one.at + Vector3(5.0, 0.0, -30.0 + k)
		car[1] = 108.0
		f.step(DT)
	_expect(f.flights == before and f.hops > 0, "a car 5 m off the bench at 108 km/h: %d ran, %d hops" % [f.flights - before, f.hops])
	print("  benches: %d people, closest pass %.2f m, %d flights" % [people, closest, f.flights])
	car[0] = Vector3.INF
	f._scan(Vector2(40.0, 25.0))
	f.step(DT)
	var full := f._mm.visible_instance_count
	var low_cap := BenchFolk.MAX / 2
	_expect(full > low_cap, "bench tier fixture never exceeded the Low budget")
	f.amount = 0.5
	f.step(DT)
	var low := f._mm.visible_instance_count
	_expect(low > 0 and low <= low_cap, "bench tier drop drew %d people against a cap of %d" % [low, low_cap])
	for b: BenchFolk.Bench in f.benches.values():
		for p in b.folk:
			p.act = BenchFolk.Do.HOP
			p.t = 0.0
	row.hide()
	f.step(DT)
	_expect(not f._mmi.visible and f._mm.visible_instance_count == 0, "hidden bench batch still drew its seated or hopping people")
	f._scan(Vector2(40.0, 25.0))
	f.step(DT)
	_expect(not f._mmi.visible, "scan repopulated an invisible bench batch")
	row.show()
	f._scan(Vector2(40.0, 25.0))
	f.step(DT)
	_expect(f._mmi.visible, "a visible bench batch could not host people again")
	root.remove_child(row)
	f.step(DT)
	_expect(not f._mmi.visible and f._mm.visible_instance_count == 0, "unloaded bench batch still drew people")
	f.queue_free()
	row.queue_free()


var _rejections := 0
var _routes := 0


## A static stop can enter and leave at different distances without changing when its interactions run.
func _check_street_reach(c: Crowds) -> void:
	var lens := Traffic.new()
	var camera := Camera3D.new()
	lens.cam = camera
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	c._street_traffic = lens
	var site: Dictionary = {}
	for s: Dictionary in c.sites:
		if String(s["id"]).begins_with("stop_marsz"):
			site = s
			break
	_expect(not site.is_empty(), "street crowd fixture is missing a Marszałkowska stop")
	if not site.is_empty():
		var at: Vector2 = site["at"]
		var was := Tiers.level
		lens.street_view = true
		for level: int in [Tiers.HIGH, Tiers.ULTRA, Tiers.EXPERIMENTAL]:
			Tiers.level = level
			var entry: float = [350.0, 400.0, 460.0][level - Tiers.HIGH]
			var exit := entry + (30.0 if level > Tiers.HIGH else 0.0)
			for probe: Vector2 in [Vector2(exit + 1.0, 0.0), Vector2(entry + 1.0, 0.0),
					Vector2(entry - 1.0, 1.0), Vector2(exit - 1.0, 1.0), Vector2(exit + 1.0, 0.0)]:
				eye = Vector3(at.x + probe.x, 0.0, at.y)
				c.tick(Crowds.TICK)
				_expect(bool(site["active"]) == bool(probe.y), "tier %d: crowd activation at %.0f m" % [level, probe.x])
		eye = Vector3(at.x + 400.0, 0.0, at.y)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.tick(Crowds.TICK)
		_expect(not site["active"], "Classic carried the street crowd reach")
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		_street_tick_cost(c, lens)
		Tiers.level = was
	c._street_traffic = null
	camera.free()
	lens.free()


## Report a paired tick cost on the same city sites, moving the focus along Marszałkowska.
func _street_tick_cost(c: Crowds, lens: Traffic) -> void:
	now = {"hour": 17.0, "weekday": 5}
	cal = {"look": "Day", "month": 7}
	var costs: Array[float] = []
	var counts: Array[float] = []
	for level: int in [Tiers.ULTRA, Tiers.EXPERIMENTAL]:
		Tiers.level = level
		var samples: Array[PackedFloat64Array] = [PackedFloat64Array(), PackedFloat64Array()]
		var sites: Array[float] = [0.0, 0.0]
		for street: bool in [false, true, true, false, false, true]:
			lens.street_view = street
			var usec := 0
			var active := 0
			for i in 200:
				var pos := Vector2(-756.0, 713.0).lerp(Vector2(-1302.0, -757.0), float(i) / 199.0)
				eye = Vector3(pos.x, 0.0, pos.y)
				c.t += Crowds.TICK
				var start := Time.get_ticks_usec()
				c.tick(Crowds.TICK)
				usec += Time.get_ticks_usec() - start
				for s: Dictionary in c.sites:
					active += int(s["active"])
			samples[int(street)].append(float(usec) / 200.0)
			sites[int(street)] += float(active) / 600.0
		for sample: PackedFloat64Array in samples:
			sample.sort()
			costs.append(sample[1])
		counts.append_array(sites)
	print("street crowds Ultra and Max, baseline/extended pairs: mean active sites %s, median mean tick µs %s" % [counts, costs])


func _check_turns() -> void:
	var first := RefCounted.new()
	var second := RefCounted.new()
	var third := RefCounted.new()
	await process_frame
	_expect(TickTurns.mine(first, 0.0) and TickTurns.mine(first, 0.0), "the owner can step twice in one frame")
	_expect(not TickTurns.mine(second, TickTurns.MAX_LATE), "another due timer waits in the same frame")
	_expect(TickTurns.mine(second, TickTurns.MAX_LATE + 0.001), "an overdue timer can run in the same frame")
	_expect(TickTurns.mine(first, 0.0) and TickTurns.mine(second, 0.0)
			and not TickTurns.mine(third, 0.0), "only the granted owners can step again this frame")
	await process_frame
	_expect(TickTurns.mine(third, 0.0), "the next process frame has a new turn")
	for fps: int in [60, 30, 20]:
		await _check_turn_rate(fps)


## Step the actual process timers on a shared frame. Stub just the work behind each timer.
func _check_turn_rate(fps: int) -> void:
	var crowd := Crowds.new()
	crowd._drawn = true
	var life := TurnLife.new()
	var sounds := TurnSounds.new()
	var packs := TurnPacks.new()
	var tape := TurnTape.new()
	var book := TurnNotebook.new()
	var hud := Fakes.Hud.new()
	var world_clock := func() -> Dictionary: return {"hour": 14.0, "weekday": 5}
	crowd.clock = world_clock
	life.clock = world_clock
	sounds.clock = world_clock
	packs.clock = world_clock
	sounds.emitters.append({})
	sounds.ear = func() -> Vector3: return Vector3.ZERO
	tape.ready_ok = true
	tape.probe = func() -> Array: return [Vector3.ZERO, 0.0, false, false]
	book.ready_ok = true
	book.hud = hud
	book.probe = func() -> Array: return [Vector3.ZERO, 0.0, false, 0.0, false]
	var systems: Array[Node] = [crowd, life, sounds, packs, tape, book]
	var timers: Array[StringName] = [&"_tick_t", &"_tick_t", &"_t", &"_tick_t", &"_t", &"_marks_t"]
	var periods: Array[float] = [Crowds.TICK, CityLife.TICK, CitySounds.TICK, Packs.TICK, Tape.CHECK_EVERY, Notebook.CHECK_EVERY]
	var last := PackedInt32Array()
	last.resize(systems.size())
	var frames := 3 * fps
	var dt := 1.0 / fps
	# A due time between frames can only be observed on the following frame.
	var allowance := TickTurns.MAX_LATE if fps == 60 else TickTurns.MAX_LATE + dt
	for frame in range(1, frames + 1):
		await process_frame
		var fired := 0
		for i in systems.size():
			var system := systems[i]
			var elapsed := float(system.get(timers[i])) + dt
			system._process(dt)
			if float(system.get(timers[i])) != 0.0:
				continue
			fired += 1
			var gap := (frame - last[i]) * dt
			_expect(gap + 0.000001 >= periods[i] and gap <= periods[i] + allowance + 0.000001,
					"at %d fps timer %d ran after %.3f s" % [fps, i, gap])
			if "step_seen" in system:
				_expect(is_equal_approx(system.get("step_seen"), elapsed), "timer %d lost elapsed time" % i)
			last[i] = frame
		if fps == 60:
			_expect(fired <= 1, "two periodic turns in frame %d at 60 fps" % frame)
	for i in systems.size():
		_expect((frames - last[i]) * dt <= periods[i] + allowance, "timer %d starved at %d fps" % [i, fps])
		systems[i].free()
	hud.free()


func _check_slices(places: Array, data: Dictionary) -> void:
	var saved_now := now
	var saved_eye := eye
	now = {"hour": 14.0, "weekday": 5}
	eye = Vector3(-980.0, 0.0, 190.0)
	var full := _make(places, data, null, 1.0)
	var sliced := _make(places, data, null, 1.0)
	var dt := 1.0 / 60.0
	var frames := roundi(Crowds.TICK / dt)
	_run_ticks(full, Crowds.TICK)
	for i in frames:
		sliced._process(dt)
	_expect_same_sites(full, sliced, "first tick")
	_expect(sliced.sites.any(func(s: Dictionary) -> bool: return not (s["inst"] as Array).is_empty()),
			"the slice check needs figures near the view")

	# Change the demand on a rewrite. Keep the clock and eye fixed while the sites take their turns.
	now = {"hour": 17.0, "weekday": 5}
	for c: Crowds in [full, sliced]:
		for s in c.sites:
			s["next"] = 0.0
	_run_ticks(full, Crowds.TICK)
	for i in frames:
		sliced._process(dt)
	_expect(sliced.sites[0]["sampled_at"] > sliced.sites[-1]["sampled_at"], "regular updates only take one slice at first")
	for i in frames - 1:
		sliced._process(dt)
	_expect_same_sites(full, sliced, "after a full round")
	var last := sliced.sites.map(func(s: Dictionary) -> float: return s["sampled_at"])
	for i in frames:
		sliced._process(dt)
	for i in sliced.sites.size():
		_expect(is_equal_approx(float(sliced.sites[i]["sampled_at"]) - float(last[i]), Crowds.TICK),
				"site %s was not updated once per half second" % sliced.sites[i]["id"])

	# Interrupt a round with refresh, then cut the camera across the city.
	now = {"hour": 1.0, "weekday": 6}
	for c: Crowds in [full, sliced]:
		c.refresh()
	_run_ticks(full, Crowds.TICK)
	sliced._process(dt)
	_expect_same_sites(full, sliced, "after refresh")
	eye = Vector3(2000.0, 0.0, -1600.0)
	_run_ticks(full, Crowds.TICK)
	sliced._process(dt)
	_expect_same_sites(full, sliced, "after teleport")
	for s in sliced.sites:
		_expect(float(s["sampled_at"]) == sliced.t, "a teleport should update every site together")
	eye.x += 5.0
	call_group("map_focus_cuts", "focus_cut")
	_run_ticks(full, Crowds.TICK)
	sliced._process(dt)
	_expect_same_sites(full, sliced, "after a short map jump")
	for s in sliced.sites:
		_expect(float(s["sampled_at"]) == sliced.t, "a short map jump should update every site together")
	full.free()
	sliced.free()
	now = saved_now
	eye = saved_eye


func _expect_same_sites(full: Crowds, sliced: Crowds, when: String) -> void:
	for i in full.sites.size():
		var a := full.sites[i]
		var b := sliced.sites[i]
		_expect(a["n"] == b["n"] and a["want"] == b["want"] and a["inst"] == b["inst"],
				"%s: the size or figures differ at %s" % [when, a["id"]])


func _make(places: Array, data: Dictionary, dlg: Node, amount: float) -> Crowds:
	var c := Crowds.new()
	c.amount = amount
	c.dialogue = dlg
	c.clock = func() -> Dictionary: return now
	c.calendar = func() -> Dictionary: return cal
	c.focus = func() -> Vector3: return eye
	c.vehicle = func() -> Array: return veh
	c.on_screen = func(_p: Vector3, _h: float) -> bool: return seen
	c.log_on = verbose
	root.add_child(c)
	c.set_process(false)
	c.setup(places, data)
	return c


# 1. -------------------------------------------------------------------------------------------

func _check_clock() -> void:
	_expect(TimeOfDay.NAMES.size() == 5 and TimeOfDay.NAMES[TimeOfDay.DAWN] == "Dawn", "the looks: %s (want Dawn after Live)" % [TimeOfDay.NAMES])
	_expect(TimeOfDay.parse("dawn") == TimeOfDay.DAWN, "--time=dawn parses to %d" % TimeOfDay.parse("dawn"))
	for row: Array in [["Dawn", -1.0, 5.75, 6], ["Night", 1.0, 1.0, 6], ["Night", 23.0, 23.0, 5], ["Day", 13.0, 13.0, 5],
			["Night", -1.0, 1.5, 6], ["Dusk", -1.0, 19.5, 5]]:
		var lc := TimeOfDay.look_clock(row[0], 0.0, row[1])
		_expect(absf(float(lc["hour"]) - float(row[2])) < 0.001 and int(lc["weekday"]) == int(row[3]),
				"%s --clock %s: %s (want %s, day %d)" % [row[0], row[1], lc, row[2], row[3]])
	var later := TimeOfDay.look_clock("Night", 0.5, 1.0)
	_expect(absf(float(later["hour"]) - 1.5) < 0.001, "the clock runs on: %s" % later)
	var c := Crowds.new()
	var now := {"hour": 23.83, "weekday": 5}
	c.clock = func() -> Dictionary: return now
	c.tick(0.5)
	var night := c._night_key
	now.merge({"hour": 0.17, "weekday": 6}, true)
	c.tick(0.5)
	_expect(c._night_key == night, "D21 the once-a-night dialogue key changed at midnight (%d to %d)" % [night, c._night_key])
	now["hour"] = 23.83
	c.tick(0.5)
	_expect(c._night_key != night, "D21 the next evening needs a fresh dialogue key")
	c.free()


# 2-3. -----------------------------------------------------------------------------------------

func _check_rules() -> void:
	# [max, curve, hour, weekday (calendar), want]
	var rows: Array = [
		[24, "club", 1.0, 6, 24],    # Smoła, Friday's night at 01:00
		[24, "club", 0.0, 6, 14],    # 00:00: 0.6
		[24, "club", 22.0, 5, 2],    # Friday 22:00: 0.1
		[24, "club", 6.0, 6, 0],     # 06:00: closed
		[24, "club", 1.0, 1, 7],     # Monday 01:00 = Sunday's night: 0.3
		[24, "club", 1.0, 3, 5],     # Wednesday 01:00 = Tuesday's night: 0.2
		[24, "club", 1.0, 5, 14],    # Friday 01:00 = Thursday's night: 0.6
		[16, "club", 23.0, 5, 5],    # Jasna 0 at 23:00 on Friday: 0.3
		[24, "after", 1.0, 6, 10],   # Lusterko 01:00: 0.4
		[24, "after", 4.0, 6, 24],   # Lusterko 04:00: 1.0
		[24, "after", 7.0, 7, 19],   # Lusterko Sunday 07:00: 0.8 × 1.0
		[24, "after", 10.0, 7, 12],  # Lusterko Sunday 10:00: 0.5 (Sunday only)
		[24, "after", 10.0, 6, 0],   # ... and not on a Saturday
		[24, "after", 12.0, 7, 0],
		[16, "roof", 0.0, 6, 16],    # Level 26 at midnight
		[16, "roof", 4.0, 6, 0],
	]
	for r: Array in rows:
		var got := Crowds.queue_len(int(r[0]), str(r[1]), float(r[2]), int(r[3]))
		_expect(got == int(r[4]), "queue %d %s at %.2f day %d: %d (want %d)" % [r[0], r[1], r[2], r[3], got, r[4]])
	_expect(Crowds.queue_len(24, "club", 1.0, 6, 2.0) == 48, "--crowd=2 doubles Smoła's 24")
	_expect(Crowds.queue_len(24, "club", 1.0, 6, 0.5) == 12, "the Low tier halves Smoła's 24")
	# Never past max_len × amount at any hour or day.
	for curve in ["club", "after", "roof"]:
		for d in range(1, 8):
			for h in 48:
				var n := Crowds.queue_len(24, curve, h * 0.5, d)
				if n < 0 or n > 24:
					problems.append("queue %s at %.1f day %d: %d (0-24)" % [curve, h * 0.5, d, n])
	# The steps: hour × month × rain, sunset 1.0.
	var steps: Array = [[19.5, 7, false, 180], [14.0, 7, false, 54], [10.0, 7, false, 18], [23.0, 7, false, 126], [1.0, 7, false, 54],
			[3.0, 7, false, 9], [19.5, 7, true, 18], [19.5, 11, false, 9], [19.5, 5, false, 126], [19.5, 4, false, 54], [18.0, 7, false, 108]]
	for r: Array in steps:
		var got := Crowds.steps_count(float(r[0]), int(r[1]), bool(r[2]), 19.5)
		_expect(got == int(r[3]), "steps at %.1f month %d rain %s: %d (want %d)" % [r[0], r[1], r[2], got, r[3]])
	_expect(Crowds.steps_count(21.0, 7, false, 21.0) == 180, "Live's sunset at 21:00: the steps full")
	var prev := 0.0
	for k in 8:
		var v := Crowds.steps_curve(18.0 + k * 0.25, 19.75)
		_expect(v >= prev - 0.0001, "the steps fill towards the sunset (%.2f at %.2f)" % [v, 18.0 + k * 0.25])
		prev = v
	for h in 48:
		var n := Crowds.steps_count(h * 0.5, 7, false, 19.5, 2.0)
		_expect(n <= 360, "steps doubled at %.1f: %d (≤ 360)" % [h * 0.5, n])
	_expect(Crowds.guitar_on(24, 19.5) and not Crowds.guitar_on(6, 19.5) and not Crowds.guitar_on(24, 10.0), "the guitarist's rule")
	# Plac Zbawiciela: every night of the year, Fri/Sat full, winter and rain thinner (2026-12-07).
	_expect(roundi(40 * Crowds.plan_c_level(23.0, 5, 7, false)) == 40, "Plan C Friday 23:00: 40")
	_expect(roundi(40 * Crowds.plan_c_level(1.0, 6, 7, false)) == 34, "Plan C Saturday 01:00 (Friday's night): 34")
	_expect(roundi(40 * Crowds.plan_c_level(23.0, 3, 7, false)) == 24, "Plan C on a Wednesday: 24")
	_expect(Crowds.plan_c_level(4.0, 6, 7, false) == 0.0, "Plan C at 04:00: none")
	_expect(Crowds.plan_c_level(15.0, 5, 7, false) == 0.0, "Plan C in the afternoon: none")
	var dec := roundi(40 * Crowds.plan_c_level(2.0, 6, 12, true))
	_expect(dec >= 10 and dec <= 16, "Plan C, a rainy December Friday at 02:00: %d (10-16, the reel's night)" % dec)
	# The police by the clubs: Fri/Sat nights 00-08.
	for r: Array in [[1.0, 6, true], [7.5, 7, true], [1.0, 1, false], [9.0, 6, false], [23.0, 5, false], [1.0, 5, false]]:
		_expect(Crowds.police_time(float(r[0]), int(r[1])) == bool(r[2]), "police at %.1f day %d: want %s" % [r[0], r[1], r[2]])
	# The dawn crowd: Sat/Sun 05-09 in Live, or the Dawn look.
	for r: Array in [[5.75, 6, false, "Dawn", true], [5.75, 6, true, "Live", true], [8.9, 7, true, "Live", true],
			[5.75, 3, true, "Live", false], [9.0, 6, false, "Dawn", false], [4.9, 6, false, "Dawn", false], [6.0, 6, false, "Night", false]]:
		_expect(Crowds.dawn_time(float(r[0]), int(r[1]), bool(r[2]), str(r[3])) == bool(r[4]), "dawn at %s: want %s" % [r, r[4]])
	for h in 8:
		var n := Crowds.dawn_count(5.0 + h * 0.5)
		_expect(n >= 20 and n <= 40, "dawn walkers at %.1f: %d (20-40)" % [5.0 + h * 0.5, n])
	_expect(Crowds.dawn_count(5.75) == 30, "dawn walkers at 05:45: %d (want 30)" % Crowds.dawn_count(5.75))
	_expect(Crowds.car_at_door(6.0, 8.0, false) and not Crowds.car_at_door(9.0, 5.0, false) and not Crowds.car_at_door(4.0, 12.0, false)
			and not Crowds.car_at_door(2.0, 0.0, true), "the car at the door: within 8 m under 10 km/h, on the ground")
	# Park Fontann: the show's crowd 19:00-22:30, half in the cold months, a quarter in the rain.
	_expect(Crowds.fontann_level(20.0, 7, false) == 1.0 and Crowds.fontann_level(20.0, 12, false) == 0.5
			and Crowds.fontann_level(20.0, 7, true) == 0.25, "Park Fontann at 20:00: full, half in December, a quarter in the rain")
	_expect(Crowds.fontann_level(3.0, 7, false) == 0.0 and Crowds.fontann_level(12.0, 7, false) == 0.15
			and Crowds.fontann_level(23.0, 7, false) == 0.35, "Park Fontann: none at night, thin at noon, thinning at 23:00")


# 9. -------------------------------------------------------------------------------------------

func _check_level26(c: Crowds, book: Notebook, data: Dictionary) -> void:
	var at := Vector2.INF
	for p: Dictionary in book.places:
		if str(p["id"]) == Crowds.ROOF_ID:
			at = p["at"]
	var tall := 0.0
	for b: Dictionary in data.get("buildings", []):
		var flat: Array = b.get("p", [])
		var poly := PackedVector2Array()
		for k in range(0, flat.size() - 1, 2):
			poly.append(Vector2(float(flat[k]), float(flat[k + 1])))
		if poly.size() >= 3 and Geometry2D.is_point_in_polygon(at, poly):
			tall = maxf(tall, float(b.get("h", 0.0)))
	# The prebuilt index has no buildings (they live in the sectors): then only the rest.
	if data.has("buildings"):
		_expect(tall >= 100.0, "Level 26 at %s stands in no building of 100 m or more (tallest %.0f m)" % [at, tall])
	var door: Dictionary = c.sites[c.by_id[Crowds.ROOF_DOOR_ID]] if c.by_id.has(Crowds.ROOF_DOOR_ID) else {}
	_expect(not door.is_empty() and door["kind"] == "queue" and int(door["max"]) == Crowds.ROOF_DOOR_MAX
			and (door["at"] as Vector2) == at, "Level 26's door queue: %s" % door.get("kind", "missing"))
	# A synthetic tower: a 30 × 20 m box 112 m tall with a 116 m crown, on a 4 m grid.
	var roof := func(x: float, z: float) -> float:
		var i := floori(x / 4.0)
		var j := floori(z / 4.0)
		if i < -4 or i > 3 or j < -3 or j > 2:
			return -1000.0
		return 116.0 if absi(i) <= 1 and absi(j) <= 1 else 112.0
	var ring := Crowds.roof_ring(Vector2(0.4, 0.3), 116.0, roof, Crowds.RING_RAYS)
	var bad := 0
	for e: Array in ring:
		var p: Vector2 = e[0]
		# On the box's edge or outside it, never more than a cell (4 m) out.
		var out := maxf(absf(p.x + 0.0) - 16.0, absf(p.y) - 12.0)
		if out < -0.01 or out > 4.5 or float(e[2]) < 110.0:
			bad += 1
	_expect(ring.size() == Crowds.RING_RAYS and bad == 0, "the roof ring on a synthetic tower: %d rays, %d off the facade" % [ring.size(), bad])
	if verbose:
		print("  Level 26 at (%.0f, %.0f) in a %.0f m building part; its door queue from %s; ring %d rays" % [at.x, at.y, tall,
				door.get("door", Vector2.INF), ring.size()])


# 4. -------------------------------------------------------------------------------------------

func _check_decks(c: Crowds, data: Dictionary) -> void:
	# F's asks (2026-11-01): the observation decks. Closed outside their hours, fullest on a dry
	# summer weekend's late afternoon, a weekday and the winter thinner, rain a fifth.
	_expect(Crowds.deck_level(9.5, 6, 7, false, 10.0, 22.0) == 0.0 and Crowds.deck_level(22.0, 6, 7, false, 10.0, 22.0) == 0.0
			and Crowds.deck_level(19.0, 6, 7, false, 10.0, 19.0) == 0.0, "decks: closed outside their hours")
	_expect(Crowds.deck_count(14, 17.0, 6, 7, false, 10.0, 22.0) == 14, "decks: Varso full on a summer Saturday at 17:00")
	var weekday := Crowds.deck_count(14, 17.0, 2, 7, false, 10.0, 22.0)
	var winter := Crowds.deck_count(14, 17.0, 6, 1, false, 10.0, 22.0)
	var wet := Crowds.deck_count(14, 17.0, 6, 7, true, 10.0, 22.0)
	_expect(weekday > 0 and weekday < 14 and winter > 0 and winter < weekday and wet > 0 and wet <= 3,
			"decks: a weekday %d, winter %d, rain %d of 14" % [weekday, winter, wet])
	_expect(Crowds.deck_level(10.25, 6, 7, false, 10.0, 22.0) < Crowds.deck_level(13.0, 6, 7, false, 10.0, 22.0), "decks: the opening ramp")
	for id in Crowds.DECKS:
		_expect(c.by_id.has(id), "no deck crowd at %s" % id)
	# Varso's deck reads the roof grid at a point inside its crown (a mapped part 200 m or more up).
	var at: Vector2 = Crowds.DECKS["varso_deck"]["at"]
	var tall := 0.0
	for b: Dictionary in data.get("buildings", []):
		var flat: Array = b.get("p", [])
		var poly := PackedVector2Array()
		for k in range(0, flat.size() - 1, 2):
			poly.append(Vector2(float(flat[k]), float(flat[k + 1])))
		if poly.size() >= 3 and Geometry2D.is_point_in_polygon(at, poly):
			tall = maxf(tall, float(b.get("h", 0.0)))
	_expect(tall >= 200.0, "the Varso deck's point is under a %.0f m part (200 m or more)" % tall)


func _check_sites(c: Crowds) -> void:
	# Park Fontann's evening crowd: one site, every place on the park's own ground, facing the head.
	_expect(c.by_id.has(Crowds.FONTANN_ID), "Park Fontann's crowd site")
	if c.by_id.has(Crowds.FONTANN_ID):
		var fs: Dictionary = c.sites[c.by_id[Crowds.FONTANN_ID]]
		_expect(int(fs["max"]) == Crowds.FONTANN_MAX and (fs["slots"] as Array).size() >= Crowds.FONTANN_MAX,
				"Park Fontann: %d places for %d people" % [(fs["slots"] as Array).size(), Crowds.FONTANN_MAX])
		for sl: Dictionary in fs["slots"]:
			var p: Vector2 = sl["p"]
			var d := p.distance_to(Crowds.ParkFontann.HEAD)
			if d < 14.0 and p.distance_to(Crowds.ParkFontann.TAIL) > 14.0:
				problems.append("Park Fontann: a place in the head's water at %s" % p)
	# Trend follow-up: PISTACJA's line, its Friday drop and its site on a footway.
	_expect(Crowds.pistacja_queue(9.0, 5)[0] == 0 and Crowds.pistacja_queue(22.5, 5)[0] == 0, "PISTACJA: a line outside 10-22")
	_expect(Crowds.pistacja_queue(12.0, 2) == [Crowds.PISTACJA_BASE, "queue"], "PISTACJA: a Tuesday noon line %s" % [Crowds.pistacja_queue(12.0, 2)])
	_expect(Crowds.pistacja_queue(17.5, 5) == [Crowds.PISTACJA_MAX, "drop"], "PISTACJA: the Friday drop %s" % [Crowds.pistacja_queue(17.5, 5)])
	_expect(not Crowds.pistacja_drop(17.5, 4) and not Crowds.pistacja_drop(18.5, 5) and Crowds.pistacja_drop(16.0, 5), "PISTACJA: the drop's window")
	_expect(Crowds.padel_queue(18.0, 2) == [Crowds.PADEL_MAX, "padel"] and Crowds.padel_queue(10.0, 6)[0] == 10 and Crowds.padel_queue(3.0, 6)[0] == 0
			and Crowds.padel_queue(14.0, 2)[0] == 3, "PADELNIA: its line by hour")
	# The food hype (gaulle-and-food-hype.md G3, G4): KUKŁA's line is never under 8 while open,
	# HOTEL PIURE's lift line to LORETKA is an evening one, past midnight counted from the evening.
	_expect(Crowds.kukla_queue(8.5, 2)[0] == 0 and Crowds.kukla_queue(21.5, 2)[0] == 0, "KUKŁA: a line outside 9-21")
	_expect(Crowds.kukla_queue(13.0, 3) == [Crowds.KUKLA_MAX, "kolejka"] and Crowds.kukla_queue(16.0, 7)[0] == Crowds.KUKLA_MAX
			and Crowds.kukla_queue(16.0, 2)[0] == 14 and Crowds.kukla_queue(9.5, 2)[0] == 8, "KUKŁA: its line by hour")
	# F, 2026-11-01: KROWA 2.0, the milk bar in Norblin, and the chill yards.
	_expect(Crowds.milk_queue(7.5, 2)[0] == 0 and Crowds.milk_queue(18.5, 2)[0] == 0 and Crowds.milk_queue(13.0, 3) == [Crowds.MILK_MAX, "kolejka"]
			and Crowds.milk_queue(10.0, 3)[0] == 10 and Crowds.milk_queue(13.0, 7)[0] < Crowds.MILK_MAX, "KROWA 2.0: its line by hour")
	_expect(Crowds.chill_level(19.0, 7, false) == 1.0 and Crowds.chill_level(8.0, 7, false) == 0.0
			and Crowds.chill_level(19.0, 1, false) > 0.3 and Crowds.chill_level(19.0, 7, true) < 0.2, "chill yards: evening full, morning empty, winter a third, rain few")
	# Nowy Świat pass 2: the café street's chill spots are sites with people.
	_expect(Crowds.NOWY_SWIAT.size() >= 4 and Crowds.NOWY_SWIAT.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"Nowy Świat: %d chill spots are sites" % Crowds.NOWY_SWIAT.size())
	# Nowogrodzka street-by-street (2026-11-03): the bar strip's pavement crowds, a Friday night's,
	# 01:00 Saturday still Friday's, empty in the morning, a Tuesday half, rain a third.
	_expect(Crowds.NOWOGRODZKA.size() >= 6 and Crowds.NOWOGRODZKA.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"Nowogrodzka: %d pub spots are sites" % Crowds.NOWOGRODZKA.size())
	_expect(Crowds.pub_level(23.5, 5, 7, false) == 1.0 and is_equal_approx(Crowds.pub_level(1.0, 6, 7, false), 0.85)
			and Crowds.pub_level(10.0, 5, 7, false) == 0.0 and Crowds.pub_level(23.5, 2, 7, false) < 0.5
			and Crowds.pub_level(23.5, 5, 1, false) >= 0.6 and Crowds.pub_level(23.5, 5, 7, true) <= Crowds.RAIN_OUT,
			"Nowogrodzka: the pub crowd by hour, night, month and rain")
	# Nowy Świat at night (F, 2026-12-18): the pavement crowds outside the Pijalnia front are sites, kept in
	# muted clothes (the Warsaw way), none of the party palette's colours.
	_expect(Crowds.NOWY_SWIAT_NIGHT.size() >= 3 and Crowds.NOWY_SWIAT_NIGHT.keys().all(func(id: String) -> bool:
			return c.by_id.has(id) and bool(c.sites[c.by_id[id]].get("muted", false)) and bool(c.sites[c.by_id[id]].get("pub", false))),
			"Nowy Świat night: %d pub spots are muted sites" % Crowds.NOWY_SWIAT_NIGHT.size())
	_expect(Crowds.MUTED.size() >= 8 and Crowds.MUTED.all(func(col: String) -> bool: return not Crowds.BRIGHT.has(col)),
			"Nowy Świat night: the muted palette shares nothing with the bright one")
	_expect(Crowds.WILCZA.size() >= 5 and Crowds.WILCZA.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"Wilcza: %d pub spots are sites" % Crowds.WILCZA.size())
	_expect(Crowds.PRAGA.size() >= 5 and Crowds.PRAGA.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"Praga: %d pub spots are sites" % Crowds.PRAGA.size())
	_expect(Crowds.VIADUKT.size() == 5 and Crowds.VIADUKT.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"viaduct: %d pub spots are sites" % Crowds.VIADUKT.size())
	# Mazowiecka street-by-street (2026-11-03): the club street's pavement crowds, a Friday night's, empty
	# before 21 and by morning, 01:00 Saturday still Friday's, a Tuesday a fifth, rain under a third.
	_expect(Crowds.MAZOWIECKA.size() >= 5 and Crowds.MAZOWIECKA.keys().all(func(id: String) -> bool: return c.by_id.has(id)),
			"Mazowiecka: %d club spots are sites" % Crowds.MAZOWIECKA.size())
	_expect(Crowds.SOWA.keys().all(func(id: String) -> bool: return c.by_id.has(id) and str(c.sites[c.by_id[id]].get("talk", "")) == "sowa_club"),
			"SOWA CLUB: the night owls' spot is a site with its own lines")
	_expect(Crowds.club_level(0.5, 6, 7, false) == 0.6 and Crowds.club_level(1.5, 6, 7, false) == 1.0
			and Crowds.club_level(10.0, 5, 7, false) == 0.0 and Crowds.club_level(0.5, 3, 7, false) <= 0.25
			and Crowds.club_level(1.5, 6, 1, false) >= 0.6 and Crowds.club_level(1.5, 6, 7, true) <= 0.3,
			"Mazowiecka: the club crowd by hour, night, month and rain")
	# F, 2026-11-01: DALEJ DALLA GELATO, the Powiśle gelateria: a line in snow too.
	_expect(Crowds.gelato_queue(10.0, 2, 7)[0] == 0 and Crowds.gelato_queue(21.5, 2, 7)[0] == 0
			and Crowds.gelato_queue(16.0, 2, 7) == [Crowds.GELATO_MAX, "lody"]
			and Crowds.gelato_queue(12.0, 2, 1) == [Crowds.GELATO_WINTER_MIN, "lody_zima"]
			and Crowds.gelato_queue(16.0, 7, 12)[0] > Crowds.GELATO_WINTER_MIN, "DALEJ DALLA GELATO: its line by hour, winter too")
	# F, 2026-11-01: the Vistula boulevards' chill spots.
	_expect(Crowds.BULWARY.size() >= 8 and Crowds.BULWARY.values().all(func(v: Array) -> bool: return int(v[1]) > 0 and float(v[2]) > 0.0),
			"Bulwary: %d chill spots with people and a radius" % Crowds.BULWARY.size())
	_expect(Crowds.stop_level(8.0, 2, false) == 1.0 and Crowds.stop_level(8.0, 7, false) < 0.5
			and Crowds.stop_level(3.0, 2, false) == 0.0, "Marszałkowska platforms: rush hour full, Sunday thin, night empty")
	_expect(Crowds.stop_level(10.99, 5, false, true) == 0.4 and Crowds.stop_level(11.0, 5, false, true) == 0.5
			and Crowds.stop_level(11.99, 5, false, true) == 0.5 and Crowds.stop_level(12.0, 5, false, true) == 0.4
			and Crowds.stop_level(11.0, 5, false) == Crowds.curve_at("commute", 11.0),
			"Marszałkowska platforms: half full on weekdays from 11:00 to noon")
	_expect(is_equal_approx(Crowds.stop_level(11.0, 5, true, true), 0.5 * 1.2)
			and is_equal_approx(Crowds.stop_level(11.0, 6, false, true), 0.35 * 0.6)
			and is_equal_approx(Crowds.stop_level(11.0, 7, false, true), 0.35 * 0.4),
			"Marszałkowska platforms at 11:00: rain fills the platform and weekend levels stay low")
	var stops := 0
	for ss: Dictionary in c.sites:
		if ss["kind"] == "stop":
			stops += 1
			_expect(not (ss["slots"] as Array).is_empty(), "%s: no slots on its platform" % ss["id"])
			var taken: Array = []
			for slot: Dictionary in ss["slots"]:
				_expect(Crowds.stop_spot_ok(slot["p"], ss["poly"], taken, Crowds.STOP_EDGE * 0.5),
						"%s: somebody stands on the platform's edge or in another person at %s" % [ss["id"], slot["p"]])
				taken.append(slot)
	var square := PackedVector2Array([Vector2(0, 0), Vector2(8, 0), Vector2(8, 8), Vector2(0, 8)])
	_expect(not Crowds.stop_spot_ok(Vector2(4, 4), square, [], Crowds.STOP_EDGE, PackedVector2Array([Vector2(4.2, 4)])),
			"a tram platform's person may stand in a lamp post")
	_expect(stops >= 4, "Marszałkowska: only %d tram platforms with a crowd" % stops)
	# F's LIM photos (2026-11-06): the Dworzec Centralny stop in front of Centrum LIM, busy at night too.
	var centralny := c.sites.filter(func(ss: Dictionary) -> bool: return str(ss["id"]).begins_with("stop_centralny"))
	_expect(centralny.size() >= 2 and centralny.all(func(ss: Dictionary) -> bool: return float(ss.get("floor", 0.0)) > 0.0),
			"Dworzec Centralny: %d tram platforms with a night crowd (want 2)" % centralny.size())
	_expect(Crowds.piure_queue(17.0, 5)[0] == 0 and Crowds.piure_queue(20.0, 2) == [10, "timber"]
			and Crowds.piure_queue(20.0, 5)[0] == Crowds.PIURE_MAX and Crowds.piure_queue(0.5, 7)[0] == Crowds.PIURE_MAX
			and Crowds.piure_queue(0.5, 1)[0] == 10 and Crowds.piure_queue(1.5, 6)[0] == 0, "HOTEL PIURE: its line by hour")
	for vid: String in Crowds.KUKLA + [Crowds.PIURE_ID]:
		_expect(c.by_id.has(vid), "no crowd at %s" % vid)
	# F (2026-11-01): LORETKA's summer terrace, couples on the model's own poufs, summer evenings.
	_expect(Crowds.loretka_terrace(20.0, 5, 7, false, 16) == 16 and Crowds.loretka_terrace(20.0, 2, 7, false, 16) == Crowds.LORETKA_WEEKNIGHT
			and Crowds.loretka_terrace(0.5, 7, 7, false, 16) == 16 and Crowds.loretka_terrace(16.0, 5, 7, false, 16) == 0
			and Crowds.loretka_terrace(20.0, 5, 11, false, 16) == 0 and Crowds.loretka_terrace(20.0, 5, 7, true, 16) == 0
			and Crowds.loretka_terrace(1.5, 6, 7, false, 16) == 0, "LORETKA's terrace: its couples by hour, month and rain")
	# F (2026-11-06): the jazz evenings under the Powiśle saucer: the band only while the concert is on.
	_expect(not Crowds.jazz_on(17.0) and Crowds.jazz_on(19.0) and Crowds.jazz_on(23.0) and not Crowds.jazz_on(0.5)
			and Crowds.jazz_level(21.0, 5, 7, false) == 1.0 and Crowds.jazz_level(21.0, 2, 7, false) < 0.6
			and Crowds.jazz_level(21.0, 5, 7, true) < 1.0 and Crowds.jazz_level(14.0, 5, 7, false) == 0.0
			and Crowds.jazz_cafe_level(9.0, 7, false) == 0.0 and Crowds.jazz_cafe_level(20.0, 7, false) > 0.5,
			"Powiśle jazz: the concert's and the café's hours")
	# F (2026-11-13): Elektrownia Powiśle alive: sitters at its beer tables, umbrellas and deck chairs.
	var elek := Landmarks.elektrownia_garden_plan()
	_expect(c.by_id.has(Crowds.ELEK_GARDEN_ID) and (elek["seats"] as Array).size() >= 40,
			"Elektrownia's garden: a site with %d seats" % (elek["seats"] as Array).size())
	for jid: String in [Crowds.JAZZ_ID, Crowds.JAZZ_CAFE_ID]:
		_expect(c.by_id.has(jid), "no crowd at %s" % jid)
	if c.by_id.has(Crowds.JAZZ_ID):
		var js: Dictionary = c.sites[c.by_id[Crowds.JAZZ_ID]]
		var jsl: Array = js.get("slots", [])
		_expect(jsl.size() == int(js["max"]) and jsl.size() > Crowds.JAZZ_BAND + 20, "Powiśle jazz: %d places of %d" % [jsl.size(), int(js["max"])])
		if jsl.size() > Crowds.JAZZ_BAND:
			_expect(jsl[0].has("y") and not jsl[Crowds.JAZZ_BAND].has("y"), "Powiśle jazz: the band on the stage first, then the audience")
	_expect(c.by_id.has(Crowds.LORETKA_ID), "no crowd on LORETKA's terrace")
	if c.by_id.has(Crowds.LORETKA_ID):
		var lt: Dictionary = c.sites[c.by_id[Crowds.LORETKA_ID]]
		var sl: Array = lt["slots"]
		_expect(sl.size() == 16 and sl.size() % 2 == 0, "LORETKA's terrace: %d seats (want 16, in twos)" % sl.size())
		if not sl.is_empty():
			_expect(float(sl[0]["y"]) > 20.0, "LORETKA's terrace: seats at %.1f m (on the roof?)" % float(sl[0]["y"]))
	_expect(c.by_id.has(Crowds.GELATO[0]), "no crowd at DALEJ DALLA GELATO")
	# F's ideas #5/#6: KRINGULA PIZZA's huge line and the hyped coffee chains' morning lines.
	_expect(c.by_id.has(Crowds.KRINGULA[0]) and c.by_id.has(Crowds.COFFEE[0]), "no crowd at KRINGULA PIZZA or the coffee chains")
	_expect(Crowds.kringula_queue(11.0, 2)[0] == 0 and Crowds.kringula_queue(23.5, 2)[0] == 0
			and Crowds.kringula_queue(13.0, 2) == [Crowds.KRINGULA_MIN, "kringula"]
			and Crowds.kringula_queue(19.0, 5) == [Crowds.KRINGULA_MAX, "kringula"]
			and Crowds.kringula_queue(16.0, 7) == [Crowds.KRINGULA_MAX, "kringula"], "KRINGULA PIZZA: its line by hour")
	_expect(Crowds.coffee_queue(6.0, 2)[0] == 0 and Crowds.coffee_queue(8.0, 2) == [Crowds.COFFEE_MAX, "kolejka"]
			and Crowds.coffee_queue(8.0, 6)[0] == Crowds.COFFEE_MAX / 2, "coffee chains: the morning line")
	_expect(c.by_id.has(Crowds.ZAKWAS_ID), "no crowd at ZAKWAS I ROŻEN")
	_expect(c.by_id.has(Crowds.MIESZANE[0]) and Crowds.mieszane_queue(10.0, 2)[0] == 0
			and Crowds.mieszane_queue(3.0, 2) == [Crowds.MIESZANE_MAX, "mieszane"]
			and Crowds.mieszane_queue(20.0, 5)[0] > Crowds.mieszane_queue(20.0, 2)[0], "MIESZANE MIESZANE: its line by hour")
	_expect(Crowds.zakwas_queue(11.0, 2)[0] == 0 and Crowds.zakwas_queue(13.0, 2) == [8, "zakwas"]
			and Crowds.zakwas_queue(20.0, 5) == [Crowds.ZAKWAS_MAX, "zakwas"]
			and Crowds.zakwas_queue(20.0, 2) == [14, "zakwas"], "ZAKWAS I ROŻEN: its line by hour")
	var zakwas: Dictionary = c.sites[c.by_id[Crowds.ZAKWAS_ID]].duplicate()
	zakwas["n"] = Crowds.ZAKWAS_MAX
	var diners := c._figures(zakwas)
	_expect(diners.size() == Crowds.ZAKWAS_MAX, "ZAKWAS I ROŻEN: room for every diner at peak hour")
	for i in range(1, diners.size()):
		var at: Vector3 = diners[i][0]
		var gap := at.distance_to(diners[i - 1][0])
		_expect(gap >= 0.74, "ZAKWAS I ROŻEN: diners %d and %d are only %.3f m apart" % [i - 1, i, gap])
	_expect(c.by_id.has(Crowds.PADEL_ID), "no crowd at PADELNIA")
	_expect(c.by_id.has(Crowds.PISTACJA_ID), "no crowd at PISTACJA")
	if c.by_id.has(Crowds.PISTACJA_ID):
		var ps: Dictionary = c.sites[c.by_id[Crowds.PISTACJA_ID]]
		_expect(not c.nearest_foot(ps["at"], Crowds.FOOT_REACH).is_empty(), "PISTACJA: no footway within %.0f m" % Crowds.FOOT_REACH)
		_expect(ps.has("door") and ps.has("line") and (ps["line"] as PackedVector2Array).size() >= Crowds.PISTACJA_MAX + 1,
				"PISTACJA: a line of %d spots for %d" % [(ps["line"] as PackedVector2Array).size() if ps.has("line") else 0, Crowds.PISTACJA_MAX])
	# SYRENKA, the ice-cream café in the Wybrzeże block (v4 pin 4): a gated line along its front, full on a
	# summer evening, thin in winter, empty at night and in the rain.
	_expect(c.by_id.has(Crowds.WK_LODY_ID), "no crowd at SYRENKA")
	_expect(Crowds.lody_queue(19.0, 5, 7, false)[0] == Crowds.WK_LODY_MAX and Crowds.lody_queue(19.0, 5, 1, false)[0] == 2
			and Crowds.lody_queue(19.0, 5, 7, true)[0] == 0 and Crowds.lody_queue(3.0, 5, 7, false)[0] == 0
			and Crowds.WK_LODY_MAX >= 8 and Crowds.WK_LODY_MAX <= 10, "SYRENKA: its line by hour")
	if c.by_id.has(Crowds.WK_LODY_ID):
		var ls: Dictionary = c.sites[c.by_id[Crowds.WK_LODY_ID]]
		var ln: PackedVector2Array = ls["line"] if ls.has("line") else PackedVector2Array()
		_expect(ln.size() >= Crowds.WK_LODY_MAX + 1, "SYRENKA: a line of %d spots for %d" % [ln.size(), Crowds.WK_LODY_MAX])
		# the line runs along the block's front, 1 m off it, not into the street
		_expect(ln.size() > 2 and ((ln[ln.size() - 1] - ln[0]).normalized().dot(-Landmarks.WK_LODY_ALONG) > 0.99), "SYRENKA: the line runs along the front")
	for id in ["lusterko", "smola", "jasna_0", "lombard", "milosc_hipoteczna", "schodki_kopernik", "plan_c", "level_26", Crowds.ROOF_DOOR_ID]:
		_expect(c.by_id.has(id), "no crowd at %s" % id)
	# The footways by place (2026-12-22): what the plain walk over the whole city's finds within a
	# group's reach of a site, `_foot_near` has too.
	var near_all := 0
	for k in range(0, c.sites.size(), 8):
		var at: Vector2 = c.sites[k]["at"]
		var near := c._foot_near(at, 36.0)
		for i in c._foot.size():
			var pts: PackedVector2Array = c._foot[i]["pts"]
			for j in pts.size() - 1:
				if Geometry2D.get_closest_point_to_segment(at, pts[j], pts[j + 1]).distance_to(at) < 36.0:
					near_all += 1
					_expect(near.has(i), "%s: footway %d in reach is not found by place" % [c.sites[k]["id"], i])
					break
	_expect(near_all > 100, "only %d footways near the sites" % near_all)
	for s in c.sites:
		if s["kind"] != "queue":
			continue
		var line: PackedVector2Array = s["line"]
		_expect(line.size() >= int(s["max"]) + 1, "%s: a line of %d spots for %d" % [s["id"], line.size(), s["max"]])
		var hit := c.nearest_foot(s["at"], Crowds.FOOT_REACH)
		_expect(not hit.is_empty(), "%s: no footway within %.0f m" % [s["id"], Crowds.FOOT_REACH])
		for k in range(1, mini(line.size(), 25)):
			var gap := line[k].distance_to(line[k - 1])
			if absf(gap - Crowds.QUEUE_GAP) > 0.05 and gap > 0.01:
				# A corner in the footway shortens one gap: allow down to half.
				if gap < Crowds.QUEUE_GAP * 0.5 or gap > Crowds.QUEUE_GAP + 0.05:
					problems.append("%s: spot %d is %.2f m from the last (0.7)" % [s["id"], k, gap])
		if verbose:
			print("  %s: door %s, %.1f m from the place, line of %d" % [s["id"], s["door"], (s["door"] as Vector2).distance_to(s["at"]), line.size()])
	var steps: Dictionary = c.sites[c.by_id["schodki_kopernik"]]
	_expect((steps["slots"] as Array).size() >= Crowds.STEPS_MAX, "the steps: %d slots for 180" % (steps["slots"] as Array).size())
	var sq: Dictionary = c.sites[c.by_id["plan_c"]]
	_expect((sq["slots"] as Array).size() >= Crowds.PLAN_C_MAX, "Plan C: %d slots for 40" % (sq["slots"] as Array).size())


# 5. -------------------------------------------------------------------------------------------

# 11. -------------------------------------------------------------------------------------------

## Fabryka Norblina's gardens (norblin_life.gd, F 2026-12-22): every one has guests on the plan's own
## seats, staff who stand, and nobody shares a place with another.
func _check_norblin(c: Crowds) -> void:
	var total := 0
	for id: String in Crowds.NorblinLife.VENUES:
		_expect(c.by_id.has(id), "norblin: no site %s" % id)
		if not c.by_id.has(id):
			continue
		var s: Dictionary = c.sites[c.by_id[id]]
		var slots: Array = s["slots"]
		_expect(int(s["max"]) >= 8 and int(s["max"]) <= slots.size(), "norblin %s: max %d of %d places" % [id, s["max"], slots.size()])
		_expect(int(s["staff_n"]) >= 1 and int(s["staff_n"]) <= 2, "norblin %s: staff %d" % [id, s["staff_n"]])
		for i in slots.size():
			for j in i:
				var gap := (slots[i]["p"] as Vector2).distance_to(slots[j]["p"])
				_expect(gap > 0.4, "norblin %s: two guests %.2f m apart" % [id, gap])
		total += int(s["max"])
	_expect(total <= 200, "norblin: %d guests at the peak (want at most 200)" % total)


## Phase D (2026-11-19, F: "the terraces and barges are empty"): the boulevard bars' guests, kind `bar`
## (river.gd `bulwar_bar_plans`): twelve sites with plans on the full map and on the prebuilt index's data, the
## peak sums to at most 290 figures (Boskajola's 24 joined 2026-12-11, the Pawilon reel) (+0 draw calls: they share their cell's MultiMesh), staff first, the
## summer-evening curve, the barges busier on a Friday and Saturday, thin in rain, empty in the morning;
## and the steps' props (one MultiMesh of at most PROPS_MAX boxes) that go with their sitters.
func _check_bars(c: Crowds, data: Dictionary) -> void:
	var total := 0
	for id: String in Crowds.BAR_MAX:
		if id in Crowds.Landmarks.BBC_GONE:
			_expect(not c.by_id.has(id), "bar site %s is gone (BBC_GONE) but has guests" % id)
			continue
		_expect(c.by_id.has(id), "bar site %s missing (no plan from the map data)" % id)
		if not c.by_id.has(id):
			continue
		var s: Dictionary = c.sites[c.by_id[id]]
		var slots: Array = s["slots"]
		var staff := int(s["staff_n"])
		_expect(int(s["max"]) <= Crowds.BAR_MAX[id] and int(s["max"]) >= 6, "%s: max %d (cap %d, at least 6 seats)" % [id, s["max"], Crowds.BAR_MAX[id]])
		_expect(slots.size() >= int(s["max"]) and staff >= 1 and staff <= 2, "%s: %d slots, %d staff" % [id, slots.size(), staff])
		for k in staff:
			_expect(int((slots[k] as Dictionary)["pose"]) == Crowds.STAND, "%s: staff %d sits" % [id, k])
		for sl: Dictionary in slots:
			_expect(sl.has("y") and not is_nan(float(sl["y"])), "%s: a slot without a height" % id)
		total += int(s["max"])
	_expect(total <= 290, "the bars' peak figures %d (want at most 290)" % total)
	var live := Crowds.bar_level
	_expect(live.call(20.0, 5, 7, false, true) == 1.0 and live.call(20.0, 5, 7, false, false) == 1.0, "a Friday evening in July is the peak")
	_expect(live.call(20.0, 3, 7, false, true) < live.call(20.0, 5, 7, false, true) and live.call(20.0, 3, 7, false, false) == 1.0,
			"a barge on a Wednesday evening is thinner, the terrace is not")
	_expect(live.call(13.0, 3, 7, false, false) > 0.0 and live.call(13.0, 3, 7, false, false) < live.call(20.0, 3, 7, false, false), "lunch is moderate")
	_expect(live.call(9.0, 5, 7, false, true) == 0.0 and live.call(4.0, 5, 7, false, true) == 0.0, "nothing in the morning")
	_expect(live.call(20.0, 5, 7, true, true) <= 0.2 and live.call(20.0, 5, 1, false, true) < 0.3, "thin in rain and in January")
	_expect(live.call(0.5, 6, 7, false, true) > 0.8, "the small hours after a Friday are still full")
	_expect(Crowds.bar_count(50, 2, 0.0) == 0 and Crowds.bar_count(50, 2, 0.01) == 2 and Crowds.bar_count(50, 2, 1.0) == 50, "bar_count: staff first, the cap last")
	# The prebuilt index's data has the same eleven plans (the prebuilt city has no builder at run time).
	var idx: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json")) if FileAccess.file_exists("res://map/index.json") else null
	if idx is Dictionary:
		var plans: Dictionary = Crowds.Landmarks.bulwar_bar_plans(idx, func(_x: float, _z: float) -> float: return 0.0, Callable())
		for id: String in Crowds.BAR_MAX:
			_expect(plans.has(id) != (id in Crowds.Landmarks.BBC_GONE), "bar plan %s missing (or gone and back) on the prebuilt index's data" % id)
	# The steps' props: all anchored to a slot, under the cap, boxes of sane size; fewer when the crowd drops.
	var steps: Dictionary = c.sites[c.by_id["schodki_kopernik"]]
	var props: Array = steps["props"]
	_expect(props.size() >= 40 and props.size() <= Crowds.PROPS_MAX, "the steps' props: %d (want 40-%d)" % [props.size(), Crowds.PROPS_MAX])
	var lit := 0
	var blankets := 0
	for pr: Array in props:
		_expect(int(pr[0]) < (steps["slots"] as Array).size(), "a prop anchored past the slots")
		var sz: Vector3 = pr[4]
		_expect(sz.x <= 4.5 and sz.y <= 0.5 and sz.z <= 1.5, "a prop of %s" % sz)
		if float(pr[6]) > 0.0:
			lit += 1
		if sz.x > 1.0:
			blankets += 1
	_expect(lit >= 1 and blankets >= 3, "the props: %d lit speaker dots, %d blankets" % [lit, blankets])
	var early := 0
	var all := 0
	for pr: Array in props:
		all += 1
		if int(pr[0]) < 20:
			early += 1
	_expect(early < all, "the props are tied to their sitters (%d of %d anchored in the first 20 slots)" % [early, all])
	# The mandat's target (boulevard_life.gd fine_target): a seated group within the stop's reach.
	var tg: Dictionary = Crowds.steps_fine
	_expect(not tg.is_empty() and float(tg["len"]) <= 7.5 and int(tg["need"]) <= 24, "the mandat's target group: %s" % [tg])
	if not tg.is_empty():
		var Blvd := Crowds.BoulevardLife
		var wlen := float(tg["len"])
		var seen_stand := false
		var tt := 0.0
		while tt < Blvd.cycle_time():
			var fp := Blvd.patrol_pose(tt, 0.0)
			var ft := float(fp["fine_t"])
			if ft >= 0.0 and Blvd.fine_writing(ft, wlen):
				var fig: Array = (Blvd.patrol_figures(tt, "policja", 1, tg)["figs"] as Array)[0]
				var stand: Vector2 = tg["stand"]
				_expect((fig[0] as Vector2).distance_to(stand) < 0.05 and absf(float(fig[1]) - float(tg["look"])) < 0.01,
						"the officer writing at %s, want %s" % [fig[0], stand])
				_expect(stand.distance_to(tg["sitter"]) > 0.79 and stand.distance_to(tg["sitter"]) < 0.81, "stops 0.8 m from the sitter")
				seen_stand = true
				break
			tt += 0.25
		_expect(seen_stand, "the officer never reaches the group")
		# Nobody there yet: no fine at all.
		var off := Blvd.patrol_figures(100.0, "policja", 1, {"off": true})
		_expect(((off["figs"] as Array)[0][0] as Vector2).distance_to(Blvd.on_route(Blvd.PATROL_U.x)) > 0.0, "the {off} patrol still walks")
	if verbose:
		print("  bars: %d figures at the peak, %d props, mandat path %s" % [total, props.size(), tg.get("len", -1.0)])


# 11. -------------------------------------------------------------------------------------------

## Kładka Abakanowicz (F, 2026-11-20): its two crowd sites from the map's stamp (Landmarks.kladka_plan),
## sitters on the seat rows above the walk, standers on the walk, all inside the deck's widest strip;
## the evening's peak fills a half to its max, nobody at 03:00.
func _check_kladka(c: Crowds, data: Dictionary) -> void:
	var st: Dictionary = data.get("kladka", {})
	if int(st.get("v", 0)) < 1:
		problems.append("kladka: the map has no footbridge stamp (python3 -I tools/kladka.py)")
		return
	var line := Crowds.Landmarks._kl_triples(st["line"])
	var cum := Crowds.Landmarks._kl_cumulate(line)
	var half := float(st["half"])
	var wide := half
	for b: Array in st["bays"]:
		wide = maxf(wide, half + float(b[3]))
	var total := 0
	var sit := 0
	for id: String in Crowds.KLADKA_IDS:
		if not c.by_id.has(id):
			problems.append("kladka: no crowd site %s" % id)
			continue
		var s: Dictionary = c.sites[int(c.by_id[id])]
		var slots: Array = s["slots"]
		_expect(slots.size() >= int(s["max"]) and int(s["max"]) >= 30, "kladka: %s has %d spots for %d people" % [id, slots.size(), int(s["max"])])
		total += int(s["max"])
		for sl: Dictionary in slots:
			var p: Vector2 = sl["p"]
			var best := INF
			var y0 := 0.0
			for k in line.size() - 1:
				var a := Vector2(line[k].x, line[k].z)
				var b := Vector2(line[k + 1].x, line[k + 1].z)
				var q := Geometry2D.get_closest_point_to_segment(p, a, b)
				if q.distance_to(p) < best:
					best = q.distance_to(p)
					y0 = lerpf(line[k].y, line[k + 1].y, a.distance_to(q) / maxf(a.distance_to(b), 0.001))
			var up := float(sl["y"]) - y0
			if int(sl["pose"]) == Crowds.SIT:
				sit += 1
				_expect(best <= wide and up >= 0.4 and up <= 2.0, "kladka: a sitter %.1f m off the line, %.2f m over the walk" % [best, up])
			else:
				_expect(best <= half - 0.2 and absf(up) <= 0.3, "kladka: a stander %.1f m off the line, %.2f m over the walk" % [best, up])
	_expect(sit >= 60, "kladka: %d sitters (want the bays' seats full of people)" % sit)
	if verbose:
		print("  kladka: %d people at the peak, %d sitting spots, line %.0f m" % [total, sit, cum[cum.size() - 1]])


# 10. -------------------------------------------------------------------------------------------

## The first frame's box (main.gd FIRST_SCENE: Plac Defilad and Marszałkowska by the start).
const START_BOX := Rect2(-1080.0, -160.0, 200.0, 420.0)

func _check_first_scene(c: Crowds) -> void:
	for h in range(8, 22):
		_expect(Crowds.street_level(float(h), 7, false) >= 0.5, "first scene: the street at %d:00 is %.2f (want 0.5+ from 8 to 21)" % [h, Crowds.street_level(float(h), 7, false)])
	_expect(Crowds.street_level(14.0, 1, false) < Crowds.street_level(14.0, 7, false)
			and Crowds.street_level(14.0, 1, false) >= 0.5, "first scene: January at 14:00 %.2f (want under July, 0.5+)" % Crowds.street_level(14.0, 1, false))
	_expect(Crowds.street_level(14.0, 7, true) <= Crowds.street_level(14.0, 7, false) * Crowds.RAIN_OUT + 0.001, "first scene: rain thins the street")
	_expect(Crowds.street_level(3.0, 7, false) == 0.0, "first scene: nobody standing at 3:00")
	var saved_now := now.duplicate()
	var saved_cal := cal.duplicate()
	# The Day look: Friday 14:00, July, dry.
	now = {"hour": 14.0, "weekday": 5}
	cal = {"live": false, "month": 7, "date": 0, "look": "Day", "rain": false, "sunset": 19.5}
	_run_ticks(c, 2.0)
	var people := 0
	var sawa_slots := PackedVector2Array()
	var sawa_counts := {"street_arcade_sawa_n": 4, "street_arcade_sawa_s": 6, "street_arcade_sawa_sports": 4}
	for fid: String in Crowds.FIRST_SCENE:
		if not c.by_id.has(fid):
			problems.append("first scene: no site %s" % fid)
			continue
		var s: Dictionary = c.sites[int(c.by_id[fid])]
		var at: Vector2 = s["at"]
		_expect(START_BOX.has_point(at), "first scene: %s at %s is outside the start box" % [fid, at])
		var slots: Array = s["slots"]
		_expect(slots.size() >= int(s["max"]), "first scene: %s has %d spots for %d people" % [fid, slots.size(), int(s["max"])])
		if sawa_counts.has(fid):
			_expect(slots.size() == int(sawa_counts[fid]), "first scene: %s has %d standers" % [fid, slots.size()])
			for slot: Dictionary in slots:
				var position: Vector2 = slot["p"]
				for other: Vector2 in sawa_slots:
					_expect(position.distance_to(other) >= 0.9, "first scene: Sawa standers under 0.9 m apart at %s" % position)
				sawa_slots.append(position)
		var sitters := 0
		for sl: Dictionary in slots:
			var p: Vector2 = sl["p"]
			sitters += int(int(sl.get("pose", Crowds.STAND)) == Crowds.SIT)
			if p.distance_to(at) > float(s["radius"]) + 1.0:
				problems.append("first scene: %s has a figure %.1f m out (reach %.0f)" % [fid, p.distance_to(at), float(s["radius"])])
				break
			if c.nearest_foot(p, 1.0).is_empty():
				problems.append("first scene: %s has a figure off the footways at %s" % [fid, p])
				break
		var sits: bool = Crowds.FIRST_SCENE[fid][4]
		_expect(sitters > 0 if sits else sitters == 0, "first scene: %s has %d sitters (sits: %s)" % [fid, sitters, sits])
		_expect(int(s["want"]) >= 4, "first scene: %s wants %d people on a July Friday at 14:00 (want 4+)" % [fid, int(s["want"])])
		people += int(s["want"])
	_expect(sawa_slots.size() == 14, "first scene: Sawa needs 14 spaced standing slots")
	if verbose:
		print("first scene: %d people standing at the start's furniture at 14:00" % people)
	now = saved_now
	cal = saved_cal
	_run_ticks(c, 2.0)


func _run_ticks(c: Crowds, seconds: float) -> void:
	var n := int(seconds / Crowds.TICK)
	for i in n:
		c.t += Crowds.TICK
		c.tick(Crowds.TICK)


func _check_door(c: Crowds, dlg: Fakes.Dialogue) -> void:
	var smola: Dictionary = c.sites[c.by_id["smola"]]
	var door: Vector2 = smola["door"]
	eye = Vector3(door.x, 0.0, door.y)
	now = {"hour": 1.0, "weekday": 6}
	cal["look"] = "Night"
	seen = true
	c.refresh()
	c.tick(Crowds.TICK)
	_expect(int(smola["n"]) == 24, "Smoła's queue at Friday's 01:00: %d (want 24)" % int(smola["n"]))
	_expect(bool(smola["active"]) and (smola["inst"] as Array).size() >= 25, "Smoła's figures: %d (24 + the bouncer)" % (smola["inst"] as Array).size())
	# The first rejection within 60 s, then one every 30-60 s.
	var r0 := int(smola.get("rejected", 0))
	var first := -1.0
	var t0 := c.t
	for i in 600:
		c.t += Crowds.TICK
		c.tick(Crowds.TICK)
		if int(smola.get("rejected", 0)) > r0 and first < 0.0:
			first = c.t - t0
	var n := int(smola.get("rejected", 0)) - r0
	_rejections = n
	_expect(first > 0.0 and first <= 60.0 + Crowds.TICK, "the first rejection after %.1f s (≤ 60)" % first)
	_expect(n >= 4 and n <= 11, "%d rejections in 300 s (one every 30-60 s)" % n)
	_expect(dlg.count("club_door", "reject") >= n and dlg.count("club_door", "reject") == c.rejections, "%d reject lines for %d rejections" % [dlg.count("club_door", "reject"), n])
	_expect(int(smola["n"]) <= 24, "the queue grew past 24")
	# Off screen: none. A short queue: none.
	seen = false
	var r1 := c.rejections
	_run_ticks(c, 120.0)
	_expect(c.rejections == r1, "rejections off screen: %d" % (c.rejections - r1))
	seen = true
	now = {"hour": 22.0, "weekday": 5}
	c.refresh()
	_run_ticks(c, 1.0)
	var r2 := c.rejections
	_run_ticks(c, 120.0)
	_expect(int(smola["n"]) == 2 and c.rejections == r2, "a queue of %d at 22:00: %d rejections (want 2, none)" % [int(smola["n"]), c.rejections - r2])
	# The car at the door: once a club a night.
	now = {"hour": 1.0, "weekday": 6}
	c.refresh()
	_run_ticks(c, 1.0)
	var lines0 := dlg.count("club_door", "car")
	veh = [Vector3(door.x + 3.0, 0.0, door.y), 25.0, false]
	_run_ticks(c, 2.0)
	_expect(dlg.count("club_door", "car") == lines0, "the car line at 25 km/h")
	veh = [Vector3(door.x + 3.0, 0.0, door.y), 0.0, true]
	_run_ticks(c, 2.0)
	_expect(dlg.count("club_door", "car") == lines0, "the car line for the helicopter")
	veh = [Vector3(door.x + 3.0, 0.0, door.y), 6.0, false]
	_run_ticks(c, 10.0)
	_expect(dlg.count("club_door", "car") == lines0 + 1, "the car at the door: %d lines (want 1)" % (dlg.count("club_door", "car") - lines0))
	now = {"hour": 1.0, "weekday": 7}
	_run_ticks(c, 2.0)
	_expect(dlg.count("club_door", "car") == lines0 + 2, "the next night: the car line again")
	# The garage loop: painted black, the next night: the `car_black` line instead; no egg at Smoła.
	var eggs_asked: Array[String] = []
	c.paint = func() -> String: return "black"
	c.egg = func(id: String) -> bool:
		eggs_asked.append(id)
		return true
	var black0 := dlg.count("club_door", "car_black")
	now = {"hour": 1.0, "weekday": 1}
	_run_ticks(c, 45.0)
	_expect(dlg.count("club_door", "car_black") == black0 + 1 and dlg.count("club_door", "car") == lines0 + 2,
			"the black car: %d car_black lines (want 1), %d car lines (want none)" % [dlg.count("club_door", "car_black") - black0,
			dlg.count("club_door", "car") - lines0 - 2])
	_expect(eggs_asked.is_empty(), "an egg asked at Smoła's door: %s" % [eggs_asked])
	c.paint = Callable()
	c.egg = Callable()
	veh = [Vector3.INF, 0.0, false]
	now = {"hour": 1.0, "weekday": 7}
	_run_ticks(c, 2.0)
	# The police by Smoła (no police node: the officer alone), and their level.
	_expect(c.police_on and c.levels.get("police_club", 0.0) == 1.0 and smola["officer"] != Vector3.INF, "the police by Smoła at Saturday's 01:00")
	now = {"hour": 14.0, "weekday": 6}
	_run_ticks(c, 1.0)
	_expect(not c.police_on and smola["officer"] == Vector3.INF, "the police gone by day")


# 6. -------------------------------------------------------------------------------------------

func _check_dawn(c: Crowds, _data: Dictionary) -> float:
	var paths: Array = []
	for f in c.get("_foot"):
		paths.append([f["pts"], int(f["dk"])])
	var rin: Dictionary = c.get("_route_in")
	var t0 := Time.get_ticks_msec()
	var found: Array = Crowds.build_routes(paths, rin["from"], rin["to"])
	var ms := Time.get_ticks_msec() - t0
	_routes = found.size()
	_expect(found.size() >= (rin["from"] as Array).size() * 3, "dawn routes: %d of %d (clubs × ends)" % [found.size(), (rin["from"] as Array).size() * (rin["to"] as Array).size()])
	for r: Dictionary in found:
		var pts: PackedVector2Array = r["pts"]
		var l := 0.0
		for i in pts.size() - 1:
			l += pts[i].distance_to(pts[i + 1])
			if pts[i].distance_to(pts[i + 1]) > 300.0:
				problems.append("route %s→%s jumps %.0f m" % [r["from"], r["to"], pts[i].distance_to(pts[i + 1])])
				break
		var straight := pts[0].distance_to(pts[pts.size() - 1])
		if l > straight * 2.5 + 200.0 or l > 3000.0:
			problems.append("route %s→%s: %.0f m for %.0f m straight" % [r["from"], r["to"], l, straight])
	if verbose:
		print("  %d dawn routes in %d ms (%d footways)" % [found.size(), ms, paths.size()])
	c.set("_route_out", [found])
	c.call("_finish_routes")
	var lusterko: Dictionary = c.sites[c.by_id["lusterko"]]
	var at: Vector2 = lusterko["door"]
	eye = Vector3(at.x, 0.0, at.y)
	now = {"hour": 5.75, "weekday": 6}
	cal = {"live": false, "month": 7, "date": 0, "look": "Dawn", "rain": false, "sunset": 19.5}
	c.refresh()
	var us := Time.get_ticks_usec()
	_run_ticks(c, 30.0)
	var cost := float(Time.get_ticks_usec() - us) / (30.0 / Crowds.TICK)
	_expect(c.dawn_on and c.walkers.size() == 30, "the dawn crowd at 05:45 in the Dawn look: %d walkers (want 30)" % c.walkers.size())
	_expect(c.levels.get("dawn", 0.0) == 1.0, "the dawn level for the eggs")
	for i in c.walkers.size():
		var p := c.walker_pos(i)
		var r: Dictionary = c.routes[int(c.walkers[i]["r"])]
		var near := INF
		var pts: PackedVector2Array = r["pts"]
		for k in pts.size() - 1:
			near = minf(near, Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), pts[k], pts[k + 1]).distance_to(Vector2(p.x, p.z)))
		if near > 1.5:
			problems.append("walker %d is %.1f m off its route" % [i, near])
	# They move: 10 s later, most are elsewhere.
	var before: Array = []
	for i in c.walkers.size():
		before.append(c.walker_pos(i))
	_run_ticks(c, 10.0)
	var moved := 0
	for i in mini(before.size(), c.walkers.size()):
		moved += int((before[i] as Vector3).distance_to(c.walker_pos(i)) > 3.0)
	_expect(moved >= 20, "the dawn crowd walks: %d of %d moved 3+ m in 10 s" % [moved, c.walkers.size()])
	_show_walk_umbrellas(c, "dawn")
	now = {"hour": 9.0, "weekday": 6}
	_run_ticks(c, 1.0)
	_expect(not c.dawn_on and c.walkers.is_empty(), "the dawn crowd at 09:00: %d" % c.walkers.size())
	_check_walk_hidden(c, "dawn")
	cal = {"live": true, "month": 7, "date": 20270630, "look": "Live", "rain": false, "sunset": 21.0}
	now = {"hour": 6.0, "weekday": 3}
	_run_ticks(c, 1.0)
	_expect(not c.dawn_on, "the dawn crowd on a Live Wednesday")
	now = {"hour": 6.0, "weekday": 7}
	_run_ticks(c, 1.0)
	_expect(c.dawn_on and c.walkers.size() == 40, "the dawn crowd on a Live Sunday at 06:00: %d (want 40)" % c.walkers.size())
	return cost


## 10. F's ask (2026-11-02): the office crowd round Rondo Daszyńskiego. Its rules on weekdays and
## weekends, its standing groups on the rondo's kerbs, its routes over the real footways (the
## zebra crossings among them), its walkers on a Wednesday morning (the dawn crowd's MultiMesh,
## none at night, on a Sunday, or far from the rondo), and its lines.
func _check_office(c: Crowds, data: Dictionary, dlg: Fakes.Dialogue) -> void:
	_expect(Crowds.office_level(8.5, 3, false) == 1.0 and Crowds.office_level(12.5, 3, false) == 0.8
			and Crowds.office_level(17.0, 5, false) == 1.0, "office level at rush hours on a working day")
	for row: Array in [[10.99, 0.0], [11.0, 0.25], [11.25, 0.25], [11.49, 0.25], [11.5, 0.4],
			[11.99, 0.4], [12.0, 0.8], [13.49, 0.8], [13.5, 0.4], [13.99, 0.4], [14.0, 0.0]]:
		_expect(Crowds.office_level(row[0], 5, false) == float(row[1]), "Friday office crowd at %.2f: want %.2f" % row)
	_expect(Crowds.office_level(11.25, 6, false) == 0.0 and Crowds.office_level(11.25, 7, false) == 0.0,
			"the office coffee break is weekdays only")
	_expect(is_equal_approx(Crowds.office_level(11.25, 5, true), Crowds.office_level(11.25, 5, false) * 0.7),
			"rain keeps 70%% of the office coffee break crowd")
	_expect(Crowds.office_level(8.5, 6, false) == 0.0 and Crowds.office_level(8.5, 7, false) == 0.0, "no office crowd on a weekend")
	_expect(Crowds.office_level(3.0, 3, false) == 0.0 and Crowds.office_level(22.0, 3, false) == 0.0, "no office crowd at night")
	_expect(Crowds.office_level(8.5, 3, true) < Crowds.office_level(8.5, 3, false), "rain thins the office crowd")
	_expect(Crowds.office_tag(8.0, false) == "morning" and Crowds.office_tag(12.5, false) == "lunch"
			and Crowds.office_tag(17.0, false) == "evening" and Crowds.office_tag(8.0, true) == "rain", "office line tags")
	var offices: Array = c.sites.filter(func(s: Dictionary) -> bool: return s["kind"] == "office")
	_expect(offices.size() == Crowds.OFFICE.size(), "office sites: %d (want %d)" % [offices.size(), Crowds.OFFICE.size()])
	for s: Dictionary in offices:
		_expect(not (s["slots"] as Array).is_empty(), "office site %s has no slots" % s["id"])
		_expect(int((s["slots"] as Array).size()) >= int(s["max"]), "office site %s: %d slots for %d people" % [s["id"], (s["slots"] as Array).size(), s["max"]])
	# The routes over the real footways: metro exits to exits and towers, with the crossings.
	var oin: Dictionary = c.get("_office_in")
	_expect(not oin.is_empty() and (oin["from"] as Array).size() >= 4, "office: subway exits near the rondo: %d" % (oin["from"] as Array).size() if not oin.is_empty() else 0)
	if oin.is_empty():
		return
	var paths: Array = []
	var area: Rect2 = (c.get("_office_box") as Rect2).grow(100.0)
	for f in c.get("_foot"):
		if area.has_point((f["pts"] as PackedVector2Array)[0]):
			paths.append([f["pts"], int(f["dk"])])
	var t0 := Time.get_ticks_msec()
	var found: Array = Crowds.build_routes(paths, oin["from"], oin["to"])
	if verbose:
		print("  %d office routes in %d ms (%d footways)" % [found.size(), Time.get_ticks_msec() - t0, paths.size()])
	c.set("_route_mode", "office")
	c.set("_route_out", [found])
	c.call("_finish_routes")
	var n_routes := (c.office_routes as Array).size()
	_expect(n_routes >= 10, "office routes: %d (want 10 or more)" % n_routes)
	if verbose:
		for r: Dictionary in c.office_routes:
			print("  office route %s → %s %.0f m, %d corners" % [r["from"], r["to"], r["len"], (r["pts"] as PackedVector2Array).size()])
	var crossing := 0
	var zebras: Array = []
	for p: Dictionary in data.get("paths", []):
		if str(p.get("k", "")) == "zebra":
			var flat: Array = p["p"]
			zebras.append([Vector2(float(flat[0]), float(flat[1])), Vector2(float(flat[flat.size() - 2]), float(flat[flat.size() - 1]))])
	for r: Dictionary in c.office_routes:
		var pts: PackedVector2Array = r["pts"]
		for z: Array in zebras:
			var ia := -1
			var ib := -1
			for k in pts.size():
				if ia < 0 and pts[k].distance_to(z[0]) < 1.5:
					ia = k
				if ib < 0 and pts[k].distance_to(z[1]) < 1.5:
					ib = k
			if ia >= 0 and ib >= 0 and absi(ia - ib) <= 3:
				crossing += 1
				break
	_expect(crossing >= 3, "office: %d routes cross a zebra (want 3 or more)" % crossing)
	# A Wednesday morning with the view at the rondo.
	eye = Vector3(Crowds.OFFICE_AT.x, 0.0, Crowds.OFFICE_AT.y)
	cal = {"live": false, "month": 7, "date": 0, "look": "Day", "rain": false, "sunset": 19.5}
	now = {"hour": 8.5, "weekday": 3}
	seen = true
	c.refresh()
	dlg.forget()
	_run_ticks(c, 40.0)
	var want := Crowds.office_count(Crowds.OFFICE_MAX, 8.5, 3, false)
	_expect(c.office_on and c.walk_mode == "office" and c.walkers.size() == want, "office walkers on a Wednesday at 08:30: %d (want %d)" % [c.walkers.size(), want])
	_expect(float(c.levels.get("office", 0.0)) == 1.0, "the office level for the eggs")
	# F's ask (2026-11-07): waves at the crossings. Routes know their zebras, and over two minutes
	# of walking some walkers wait at a red kerb; nobody is ever inside a zebra's span
	# without having entered it on a walk phase (checked as: the held count grows, and a
	# walker never stands held inside a crossing).
	var with_xs := 0
	for r: Dictionary in c.office_routes:
		if not (r["xs"] as Array).is_empty():
			with_xs += 1
	_expect(with_xs >= 3, "office: %d routes with a crossing recorded (want 3 or more)" % with_xs)
	_run_ticks(c, 120.0)
	_expect(c.held_ticks > 20, "office: walkers waited at red kerbs: %d walker-ticks in 120 s (want more than 20)" % c.held_ticks)
	_expect(c.walkers.size() == want, "office walkers after 2 min: %d (want %d)" % [c.walkers.size(), want])
	for s: Dictionary in offices:
		_expect(int(s["n"]) >= int(s["max"]) - 1, "office site %s holds %d at 08:30 (max %d)" % [s["id"], s["n"], s["max"]])
	var said := 0
	for i in dlg.said.size():
		said += int(dlg.groups[i] == "office")
	_expect(said >= 4, "office lines in 40 s: %d (want 4 or more)" % said)
	for i in c.walkers.size():
		var p := c.walker_pos(i)
		var r: Dictionary = c.office_routes[int(c.walkers[i]["r"])]
		var near := INF
		var pts: PackedVector2Array = r["pts"]
		for k in pts.size() - 1:
			near = minf(near, Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), pts[k], pts[k + 1]).distance_to(Vector2(p.x, p.z)))
		if near > 1.5:
			problems.append("office walker %d is %.1f m off its route" % [i, near])
	# None far away, on a Sunday, at night, or when the dawn crowd is out.
	_show_walk_umbrellas(c, "office")
	eye = Vector3(0.0, 0.0, 0.0)
	_run_ticks(c, 1.0)
	_expect(not c.office_on and c.walkers.is_empty(), "no office walkers away from the rondo: %d" % c.walkers.size())
	_check_walk_hidden(c, "office")
	eye = Vector3(Crowds.OFFICE_AT.x, 0.0, Crowds.OFFICE_AT.y)
	now = {"hour": 8.5, "weekday": 7}
	_run_ticks(c, 1.0)
	_expect(not c.office_on and c.walkers.is_empty(), "no office walkers on a Sunday: %d" % c.walkers.size())
	now = {"hour": 2.0, "weekday": 3}
	_run_ticks(c, 1.0)
	_expect(not c.office_on and c.walkers.is_empty(), "no office walkers at 02:00: %d" % c.walkers.size())
	# The lines: 60 or more, none longer than 70 characters (check_parodies.gd checks the words).
	var lines: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var office: Array = (lines as Dictionary).get("office", []) if lines is Dictionary else []
	_expect(office.size() >= 60, "office lines: %d (want 60 or more)" % office.size())
	var tags := {}
	for l: Array in office:
		var notes: Dictionary = l[2] if l.size() > 2 and l[2] is Dictionary else {}
		tags[str(notes.get("only", ""))] = int(tags.get(str(notes.get("only", "")), 0)) + 1
	for tag: String in ["", "morning", "lunch", "evening", "rain"]:
		_expect(int(tags.get(tag, 0)) >= 3, "office lines tagged \"%s\": %d (want 3 or more)" % [tag, int(tags.get(tag, 0))])
	_office_routes = n_routes


var _office_routes := 0


## The University's main campus (F's ask, 2026-11-15): the students' groups (chill sites on the
## `campus` curve, a third sitting, the `students` lines) and the walkers between the faculties'
## doors (walk mode "campus"), on a term-time Wednesday; none on a Sunday night or far away.
func _check_campus(c: Crowds, dlg: Fakes.Dialogue) -> void:
	_expect(Crowds.campus_level(11.0, 3, 0, false) == 1.0, "the campus is full at 11:00 on a working day")
	_expect(Crowds.campus_level(11.0, 7, 0, false) < 0.3, "a quiet campus on a Sunday")
	_expect(Crowds.campus_level(11.0, 3, 8, false) < 0.4, "a quiet campus in August (Live)")
	_expect(Crowds.campus_level(2.0, 3, 0, false) == 0.0, "nobody on the campus at 02:00")
	var groups: Array = c.sites.filter(func(s: Dictionary) -> bool: return bool(s.get("campus", false)))
	_expect(groups.size() == Crowds.CAMPUS.size(), "campus groups: %d (want %d)" % [groups.size(), Crowds.CAMPUS.size()])
	var sitting := 0
	for s: Dictionary in groups:
		_expect(not (s["slots"] as Array).is_empty(), "campus group %s has no slots" % s["id"])
		for sl: Dictionary in s["slots"]:
			sitting += int(sl["pose"] == Crowds.SIT)
	_expect(sitting >= 6, "students sitting with their notes: %d slots (want 6 or more)" % sitting)
	var paths: Array = []
	c.call("_setup_campus")
	var area: Rect2 = (c.get("_campus_box") as Rect2).grow(100.0)
	for f in c.get("_foot"):
		if area.has_point((f["pts"] as PackedVector2Array)[0]):
			paths.append([f["pts"], int(f["dk"])])
	var cin: Dictionary = c.get("_campus_in")
	var found: Array = Crowds.build_routes(paths, cin["from"], cin["to"])
	c.set("_route_mode", "campus")
	c.set("_route_out", [found])
	c.call("_finish_routes")
	var n_routes := (c.campus_routes as Array).size()
	_expect(n_routes >= 12, "campus routes: %d (want 12 or more)" % n_routes)
	if verbose:
		for r: Dictionary in c.campus_routes:
			print("  campus route %s → %s %.0f m" % [r["from"], r["to"], r["len"]])
	eye = Vector3(-340.0, 0.0, -700.0)
	cal = {"live": false, "month": 7, "date": 0, "look": "Day", "rain": false, "sunset": 19.5}
	now = {"hour": 11.0, "weekday": 3}
	seen = true
	c.refresh()
	dlg.forget()
	_run_ticks(c, 90.0)
	var want := roundi(Crowds.CAMPUS_MAX * c.amount)
	_expect(c.campus_on and c.walk_mode == "campus" and c.walkers.size() == want, "students walking on a Wednesday at 11:00: %d (want %d)" % [c.walkers.size(), want])
	for s: Dictionary in groups:
		_expect(int(s["n"]) >= int(s["max"]) - 1, "campus group %s holds %d at 11:00 (max %d)" % [s["id"], s["n"], s["max"]])
	var said := 0
	for i in dlg.said.size():
		said += int(dlg.groups[i] == "students")
	_expect(said >= 2, "students' lines in 90 s: %d (want 2 or more)" % said)
	_show_walk_umbrellas(c, "campus")
	now = {"hour": 2.0, "weekday": 7}
	_run_ticks(c, 1.0)
	_expect(not c.campus_on and c.walkers.is_empty(), "no students walking at 02:00 on a Sunday: %d" % c.walkers.size())
	_check_walk_hidden(c, "campus")
	eye = Vector3.ZERO
	now = {"hour": 11.0, "weekday": 3}
	_run_ticks(c, 1.0)
	_expect(not c.campus_on, "no students walking with the view far from the campus")


func _show_walk_umbrellas(c: Crowds, mode: String) -> void:
	c._move_walkers()
	var people := Exposure.exposure_points(c._walk_mmi, c._walk_buf, eye)
	_expect(people.size() == c._walk_mm.visible_instance_count,
			"census counts each of the rainy %s walkers once" % mode)
	_expect(c._walk_umb.visible and c._walk_umb.multimesh.visible_instance_count > 0,
			"S3-62 umbrellas are visible during the rainy %s walk" % mode)


func _check_walk_hidden(c: Crowds, mode: String) -> void:
	_expect(Exposure.exposure_points(c._walk_mmi, c._walk_buf, eye).is_empty(),
			"census excludes the hidden %s walker batch" % mode)
	_expect(not c._walk_mmi.visible and not c._walk_umb.visible and c._walk_umb.multimesh.visible_instance_count == 0,
			"S3-62 no visible people or umbrellas after the rainy %s walk" % mode)


## Follow a fixed pedestrian as rain starts and stops. The dry twin buffer stays untouched.
func _check_pedestrian_umbrellas() -> void:
	var people := Pedestrians.new()
	var cam := Camera3D.new()
	var traffic := Traffic.new()
	var weather := Weather.new()
	root.add_child(people)
	people.set_process(false)
	people.limit = 0
	people.weather = weather
	await people.setup(null, cam, traffic, {"paths": [{"k": "foot", "p": [0, 0, 10, 0], "w": 2.0}]})
	var twin: MultiMesh = people._umb.multimesh
	var initial := twin.buffer
	people.set_fixed(0, Vector3(1.0, 0.0, 0.0), 0.0, Color.RED, 0.5)
	people._process(1.0 / 60.0)
	_expect(twin.buffer == initial and not people._umb.visible, "S4-25 dry pedestrians leave their hidden twin buffer untouched")
	weather.state = Weather.RAIN
	people._process(1.0 / 60.0)
	var ordinary := Exposure.exposure_points(people._mmi, people._buf, Vector3.ZERO, 0, Pedestrians.MAX)
	var fixed := Exposure.exposure_points(people._mmi, people._buf, Vector3.ZERO, Pedestrians.MAX,
			Pedestrians.MAX + Pedestrians.FIXED)
	_expect(ordinary.is_empty() and fixed == PackedVector3Array([Vector3(1, 0, 0)]),
			"census keeps fixed people separate from ordinary walkers when the rain twin is active")
	_expect(twin.buffer == people._mm.buffer and twin.buffer != initial and people._umb.visible,
			"S4-25 the first rainy frame uploads and shows the current umbrella transforms")
	# F (31 Dec 2026): umbrellas stood on heads with no hand on the stick. The people raise the
	# forearm in the rain, and the stick reaches down into it.
	var hand := Models.umbrella_hand()
	var reach := AABB(hand - Vector3(0.06, 0.15, 0.08), Vector3(0.12, 0.3, 0.16))
	var held := false
	for v: Vector3 in Models.umbrella_mesh().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		held = held or reach.has_point(v)
	_expect(held and people._mmi.get_instance_shader_parameter("umbrella_up") == true,
			"rain: the umbrella's stick is in nobody's hand")
	people.set_fixed(0, Vector3(2.0, 0.0, 0.0), 0.0, Color.RED, 0.5)
	people._process(1.0 / 60.0)
	var last_wet := twin.buffer
	_expect(last_wet == people._mm.buffer, "S4-25 umbrellas follow the pedestrians during rain")
	# Under a bus shelter's roof nobody holds one up; somebody walking to the bus does.
	people.set_stop(0, Vector3(4.0, 0.0, 0.0), 0.0, Color.RED, 0.5)
	people.set_stop(Pedestrians.SHELTERED, Vector3(5.0, 0.0, 0.0), 0.0, Color.RED, 0.5)
	people._process(1.0 / 60.0)
	var under := {4.0: -1.0, 5.0: -1.0}
	var pose := {}
	for k in people._mm.visible_instance_count:
		var x := snappedf(people._mm.buffer[k * 16 + 3], 0.1)
		if under.has(x):
			under[x] = absf(twin.buffer[k * 16]) + absf(twin.buffer[k * 16 + 2])
			pose[x] = fposmod(people._mm.buffer[k * 16 + 15], 16.0)
	_expect(under[4.0] == 0.0 and under[5.0] > 0.5,
			"rain at a bus stop: an umbrella under the shelter's roof, or none on the way to the bus")
	var actor := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	_expect(pose.get(4.0, 0.0) >= 8.0 and pose.get(5.0, 16.0) < 8.0
			and actor.contains("umbrella_up && pose < 8.0"),
			"rain at a bus stop: only the unsheltered passenger raises a hand for the umbrella")
	people.clear_stop(0)
	people.clear_stop(Pedestrians.SHELTERED)
	people._process(1.0 / 60.0)
	last_wet = twin.buffer
	weather.state = Weather.CLEAR
	people.set_fixed(0, Vector3(3.0, 0.0, 0.0), 0.0, Color.RED, 0.5)
	people._process(1.0 / 60.0)
	_expect(twin.buffer == last_wet and twin.buffer != people._mm.buffer and not people._umb.visible,
			"S4-25 rain ending hides the umbrellas without uploading the dry frame")
	_expect(people._mmi.get_instance_shader_parameter("umbrella_up") == false, "rain over: the arm comes down")
	people.free()
	cam.free()
	traffic.free()
	weather.free()


func _check_grid_routes() -> void:
	# A 6 × 6 grid of 50 m footways, its middle crossing missing: the way round it.
	var paths: Array = []
	for i in 6:
		for j in 5:
			paths.append([PackedVector2Array([Vector2(i * 50.0, j * 50.0), Vector2(i * 50.0, (j + 1) * 50.0)]), -1])
			if not (j == 2 and i == 2):
				paths.append([PackedVector2Array([Vector2(j * 50.0, i * 50.0), Vector2((j + 1) * 50.0, i * 50.0)]), -1])
	var r: Array = Crowds.build_routes(paths, [["a", Vector2(0, 0)]], [["b", Vector2(250, 250)], ["c", Vector2(400, 400)]])
	_expect(r.size() == 1, "grid: %d routes (want 1: the far end is 141 m off)" % r.size())
	if r.size() == 1:
		var pts: PackedVector2Array = r[0]["pts"]
		var l := 0.0
		for i in pts.size() - 1:
			l += pts[i].distance_to(pts[i + 1])
		_expect(absf(l - 500.0) < 0.1, "grid: the route is %.1f m (want 500, the Manhattan way)" % l)


# 7. -------------------------------------------------------------------------------------------

func _check_eggs(c: Crowds, nb: Notebook) -> void:
	var wallet: Wallet = Wallet.new()
	wallet.persistent = false
	root.add_child(wallet)
	var book: EggBook = EggBook.new()
	book.wallet = wallet
	root.add_child(book)
	if not book.load_eggs():
		problems.append("no eggs.json")
		return
	var places := {}
	for p: Dictionary in nb.places:
		places[str(p["id"])] = p["at"]
	# The palm is one of eggs.gd's spots (the map's own point).
	var palm_xz: Vector2 = (c.get("_route_in")["to"] as Array).filter(func(e: Array) -> bool: return e[0] == "palma")[0][1]
	book.setup(places, {"palma": Vector3(palm_xz.x, 0.0, palm_xz.y)}, {})
	for id in ["e03", "e04", "e15"]:
		_expect(not book.eggs[book.by_id[id]].has("waits"), "%s still waits" % id)
	# The garage loop woke E01: an event at Lusterko's door (crowds.gd `door_egg`, check_garage).
	_expect(str(book.eggs[book.by_id["e01"]]["trigger"]["kind"]) == "event" and not book.eggs[book.by_id["e01"]].has("waits"), "e01 is the garage loop's event")
	for id in ["e23", "e24", "e25"]:
		_expect(str(book.eggs[book.by_id[id]]["trigger"]["kind"]) == "event" and not book.eggs[book.by_id[id]].has("waits"), "%s is the night-buses loop's event" % id)
	# [egg, state additions, the crowd levels it wants, the levels that aren't enough]
	var cases: Array = [
		["e03", {"look": "Dawn", "hour": 5.75, "weekday": 6}, {"dawn": 1.0}, {"dawn": 0.0}],
		["e04", {"look": "Night", "hour": 1.0, "weekday": 6}, {"police_club": 1.0}, {}],
		["e10", {"look": "Night", "hour": 23.5, "weekday": 5}, {"plan_c": 1.0}, {}],
		["e14", {"look": "Dusk", "hour": 19.5, "weekday": 5}, {"steps": 1.0}, {"steps": 0.7}],
	]
	for row: Array in cases:
		var e: Dictionary = book.eggs[book.by_id[row[0]]]
		var s := _state(e, row[1], row[2])
		var bad := _state(e, row[1], row[3])
		var fired_bad := false
		var mem := {}
		for i in 40:
			fired_bad = fired_bad or EggBook.step(e, _lap(e, bad, i), mem, 0.5)
		_expect(not fired_bad, "%s fired without its crowd" % row[0])
		var fired := false
		mem = {}
		for i in 300:
			if EggBook.step(e, _lap(e, s, i), mem, 0.5):
				fired = true
				break
		_expect(fired, "%s never fired with its crowd" % row[0])
	# E15: the guitarist on three different days; the card on the third, paid once.
	var e15: Dictionary = book.eggs[book.by_id["e15"]]
	var before := wallet.respect
	for day in [20270703, 20270704, 20270704, 20270710]:
		var s := _state(e15, {"look": "Dusk", "hour": 19.5, "weekday": 6, "live": true, "date": day, "month": 7}, {"guitar": 1.0})
		for i in 10:
			book.tick(s, 0.5)
		var days := book.days_met("e15")
		if day == 20270704:
			_expect(not book.is_found("e15") and days == 2, "e15 after the second day: found %s, %d days" % [book.is_found("e15"), days])
	_expect(book.is_found("e15") and wallet.respect - before == 30, "e15 on the third day: found %s, +%d respect (want 30)" % [book.is_found("e15"), wallet.respect - before])
	var mid := wallet.respect
	book.record("e15")
	_expect(wallet.respect == mid, "e15 paid twice")
	# E03 through tick with the real crowds' levels: found once, +20.
	var palm: Vector2 = palm_xz
	var s3 := {"pos": Vector3(palm.x + 5.0, 0.0, palm.y), "kmh": 0.0, "flying": false, "look": "Dawn", "hour": 5.75, "weekday": 6,
			"live": false, "month": 7, "rain": false, "station": "", "date": 0, "roadworks": "", "crowds": c.levels.duplicate()}
	s3["crowds"]["dawn"] = 1.0
	var r0 := wallet.respect
	for i in 10:
		book.tick(s3, 0.5)
	_expect(book.is_found("e03") and wallet.respect - r0 == 20, "e03 by the palm at dawn: found %s, +%d (want 20)" % [book.is_found("e03"), wallet.respect - r0])
	for i in 10:
		book.tick(s3, 0.5)
	_expect(wallet.respect - r0 == 20, "e03 paid twice")
	book.queue_free()
	wallet.queue_free()


## A state for egg `e`'s trigger at its place, with `extra` and the crowd levels `crowds`.
static func _state(e: Dictionary, extra: Dictionary, crowds: Dictionary) -> Dictionary:
	var at: Vector2 = e["at"]
	var s := {"pos": Vector3(at.x + 3.0, 0.0, at.y), "kmh": 0.0, "flying": false, "alt": 0.0, "roof": 0.0, "look": "Day",
			"hour": 14.0, "weekday": 5, "month": 7, "live": false, "sun": 30.0, "rain": false, "station": "", "date": 0,
			"roadworks": "", "crowds": crowds}
	for k in extra:
		s[k] = extra[k]
	return s


## The state at step `i` of the egg's motion (a lap round its place for a `lap` trigger).
static func _lap(e: Dictionary, s: Dictionary, i: int) -> Dictionary:
	var t: Dictionary = e["trigger"]
	if str(t.get("kind", "")) != "lap":
		return s
	var r: Array = t["r"]
	var mid := (float(r[0]) + float(r[1])) * 0.5
	var at: Vector2 = e["at"]
	var p := at + Vector2(cos(i * 0.12), sin(i * 0.12)) * mid
	var out := s.duplicate()
	out["pos"] = Vector3(p.x, 0.0, p.y)
	out["kmh"] = 15.0
	return out
