extends SceneTree
## Loop MW-4 (docs/design/vision.md 3.4, 3.7): everyday life and trends (scripts/city_life.gd,
## scripts/trend_job.gd), headless, from the committed map data (map/centrum.json) and
## data/places.json; seeded, no clock of its own (every hour and date is synthetic):
##   1. the dogs' hours and caps, the riders' and runners' hours, Kolka's evening and size;
##   2. the horn: a bark at most every 2 s per dog, the walker's line at most once a minute (a
##      horn every 0.5 s for 300 s near a real dog walker);
##   3. the Wiralek cycle on synthetic dates: days 1-8, the queue by day, the three slots' offsets,
##      the shop's hours, the sync (E19) once every 12 cycles, the sessions without Live;
##   4. the "Na czasie" job's pay: base + per km, the tip, late at half, days 6-7 no tip (and its
##      "to już niemodne" line);
##   5. the Zając: 600 m beside the club at 9-14 km/h pays once; too fast, too far or a long gap
##      starts again;
##   6. Fat Thursday from Easter (2026, 2027, 2028) and Lukrownia's queue on it only;
##   7. the eggs E16 E18 E19 E20 E27 E28 E29 E30 on synthetic inputs, each only with its conditions,
##      each reward once;
##   8. the meshes (each dog ≤ 120 triangles), the car's clearance, and the real city: walkers at
##      Plac Zbawiciela at 07:30 and 15:00, the dock, Kolka's route, the tick's cost;
##   9. loop jobs-2: the armchair man (E34): one day in three, there and back, his two ends on a
##      synthetic street; on the real map his way on Mokotowska, his guest and the chair near the
##      view (none far), incremental guest transforms, the car beside him counted; E34 an event egg, once.
##   10. S4 walker placement at the camera edge, groups, slot budgets and underpass arrivals.
## Prints "check_city_life: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_city_life.gd [-- --verbose]

const Bubbles := preload("res://scripts/bubbles.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Models := preload("res://scripts/models.gd")
const Pacer := preload("res://scripts/pacer.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const Crowds := preload("res://scripts/crowds.gd")
const ScooterZones := preload("res://scripts/scooter_zones.gd")
const Notebook := preload("res://scripts/notebook.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Props := preload("res://scripts/props.gd")
const Blvd := preload("res://scripts/boulevard_life.gd")
const Kladka := preload("res://scripts/kladka_life.gd")
const Norblin := preload("res://scripts/norblin_life.gd")
const NorblinLane := preload("res://scripts/norblin_lane.gd")
const Jarmark := preload("res://scripts/jarmark_life.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Governor := preload("res://scripts/governor.gd")
const Settings := preload("res://scripts/settings.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Fakes := preload("res://tools/fakes.gd")


var problems: Array[String] = []
var verbose := false
var now := {"hour": 7.5, "weekday": 5}
var cal := {"live": false, "month": 7, "date": 0, "look": "Day", "rain": false}
var eye := Vector3.ZERO
var veh: Array = [Vector3.INF, 0.0, false, 0.0, 0.0]
var _summary := {}


## Stands in for pedestrians.gd where the guests are handed over.
class FakeWalkers extends Node3D:
	var guests := PackedFloat32Array()
	var guest_filter := Callable()

	func take_guests(buf: PackedFloat32Array) -> void:
		guests = guest_filter.call(buf) if guest_filter.is_valid() else buf

	func guest_transform(slot: int) -> Transform3D:
		var i := slot * 16
		return Transform3D(Vector3(guests[i], guests[i + 4], guests[i + 8]),
				Vector3(guests[i + 1], guests[i + 5], guests[i + 9]), Vector3(guests[i + 2], guests[i + 6], guests[i + 10]),
				Vector3(guests[i + 3], guests[i + 7], guests[i + 11]))


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	_check_rules()
	_check_trends()
	_check_scooter_zones()
	_check_pay()
	_check_zajac()
	_check_action_exposure()
	_check_rider_census()
	_check_cycle_deck()
	_check_refused_dog_lines()
	_check_distinctive_lines()
	_check_fat_thursday()
	_check_meshes()
	_check_armchair_rules()
	_check_boulevard_rules()
	await _check_walkers_ahead()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var book: Notebook = Notebook.new()
	root.add_child(book)
	if not data is Dictionary or not book.setup(data):
		print("check_city_life: PROBLEM (no map data or places.json)")
		quit(1)
		return
	_check_eggs(book)
	_check_kladka_rules(data)
	_check_jarmark_rules()
	_check_norblin_rules(data)
	await _check_city(book, data)
	book.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_city_life: walkers ahead OK (%s)" % _summary["walkers_ahead"])
		print("check_city_life: OK (dog hours and caps, riders, runners, Kolka; horn %s; trend cycle on synthetic dates, sync every %d cycles; pay %s; Zając once; Fat Thursday %s; eggs E16 E18 E19 E20 E27 E28 E29 E30 E34 once each; dogs %d tris; city %s; the armchair man %s, his way %s; steps' life (Schodki Phase B): %s; %s; the footbridge's life: %s; the market's strollers: %s; Norblin's: %s)" % [
				_summary.get("horn", "?"), CityLife.SYNC_EVERY, _summary.get("pay", "?"), _summary.get("fat", "?"),
				_summary.get("tris", 0), _summary.get("city", "?"), _summary.get("armchair", "?"), _summary.get("armchair_city", "?"), _summary.get("blvd", "?"), _summary.get("blvd_paving", "?"), _summary.get("kladka", "?"), _summary.get("jarmark", "?"), _summary.get("norblin", "?")])
		quit(0)
	else:
		for p in problems:
			print("  problem: ", p)
		print("check_city_life: %d problems" % problems.size())
		quit(1)


# 1. -------------------------------------------------------------------------------------------

func _check_rules() -> void:
	# Hour, previous weight, new weight, sampled on both sides of each change.
	for row: Array in [[0.0, 0, 0.4], [0.99, 0, 0.4], [1.0, 0, 0], [6.49, 0, 0], [6.5, 1, 1], [8.99, 1, 1],
			[9.0, 0.6, 0.6], [12.49, 0.6, 0.6], [12.5, 1, 1], [14.49, 1, 1], [14.5, 0, 0.7], [18.99, 0, 0.7],
			[19.0, 1, 1], [22.49, 1, 1], [22.5, 0, 0.4], [23.99, 0, 0.4]]:
		for zone: bool in [false, true]:
			var mult := 2.0 if zone else 1.0
			_expect(CityLife.dog_count(row[0], zone) == roundi(9.0 * mult * row[2]), "dog hours at %s, zone %s" % [row[0], zone])
			_expect(CityLife.dog_count(row[0], zone, 2.0) <= 24, "dog count over cap")
			for weak: float in [0.0, 0.25, 0.5]:
				var before := roundi(5.0 * mult * weak * row[1])
				_expect(CityLife.dog_count(row[0], zone, weak) <= before * 1.3, "weak dog count at %s, zone %s, amount %s" % [row[0], zone, weak])
	var cast := [0, 0, 0, 0, 0]
	for roll in 120:
		cast[CityLife.dog_cast(roll, 4, false)] += 1
		_expect(CityLife.DOG_GROUP[CityLife.dog_cast(roll, 1, false)] == 1 and CityLife.dog_cast(roll, 4, true) != CityLife.PACK,
				"dog draw exceeds room or takes a second professional")
	_expect(cast == [64, 20, 15, 15, 6], "dog cast from 120 rolls: %s" % [cast])
	# Riders: 06-22, twice at rush hours.
	for row: Array in [[5.5, 0], [6.5, 4], [8.0, 8], [12.0, 4], [17.0, 8], [21.9, 4], [22.0, 0]]:
		var n := CityLife.rider_count(row[0])
		_expect(n == int(row[1]), "riders at %.1f: %d (want %d)" % [row[0], n, row[1]])
	_expect(CityLife.rider_count(8.0, 2.0) <= CityLife.BIKE_CAP, "riders at --life=2 over the cap")
	# F, 2026-11-01: the Vistula boulevards: twice the riders, capped, still 06-22 only.
	_expect(CityLife.rider_count(12.0, 1.0, true) == 8 and CityLife.rider_count(8.0, 1.0, true) == CityLife.BLVD_RIDERS_MAX
			and CityLife.rider_count(5.5, 1.0, true) == 0, "boulevard riders: 8 midday, %d at rush, none before 06" % CityLife.BLVD_RIDERS_MAX)
	_expect(CityLife.rider_count(8.0, 2.0, true) + 6 <= CityLife.BIKE_CAP * 2 and CityLife.BLVD_V.x > 6.0 and CityLife.BLVD_FAST < 1.0,
			"boulevard riders: fast ones are a share, not all")
	var kinds := [0, 0, 0, 0]
	for i in 100:
		kinds[CityLife.rider_kind(i / 100.0)] += 1
	_expect(kinds[CityLife.ROWERILO] == 30 and kinds[CityLife.CARGO] == 15, "rider kinds %s (want 55/30/15)" % [kinds])
	# Runners: by the boulevards and parks only, with a half-size midday window.
	for row: Array in [[5.99, true, 0], [6.0, true, 6], [7.0, false, 0], [7.99, true, 6], [8.0, true, 0],
			[10.99, true, 0], [11.0, true, 3], [11.0, false, 0], [13.99, true, 3], [14.0, true, 0],
			[17.99, true, 0], [18.0, true, 6], [20.99, true, 6], [21.0, true, 0]]:
		var n := CityLife.runner_count(row[0], row[1])
		_expect(n == int(row[2]), "runners at %.2f (zone %s): %d (want %d)" % [row[0], row[1], n, row[2]])
	# Kolka: Wednesdays, 18:45 gather, 19:00 run, 19:45 closes the start window.
	for row: Array in [[18.5, 3, ""], [18.8, 3, "gather"], [19.2, 3, "run"], [19.75, 3, ""], [19.2, 4, ""], [19.2, 6, ""]]:
		_expect(CityLife.kolka_phase(row[0], row[1]) == str(row[2]), "Kolka at %.2f day %d: '%s' (want '%s')" % [row[0], row[1], CityLife.kolka_phase(row[0], row[1]), row[2]])
	for d in [20261028, 20261104, 20261111, 20261118]:
		var n := CityLife.kolka_size(d)
		_expect(n >= 12 and n <= 20 and n == CityLife.kolka_size(d), "Kolka's size on %d: %d (want 12-20, the same all evening)" % [d, n])
	# Hyrax: Saturday 09-17; the hurry riders 07-10 that morning.
	_expect(CityLife.hyrax_on(10.0, 6) and not CityLife.hyrax_on(10.0, 5) and not CityLife.hyrax_on(17.0, 6) and not CityLife.hyrax_on(8.9, 6),
			"Hyrax's hours")
	_expect(CityLife.hurry_to_stadium(8.0, 6) and not CityLife.hurry_to_stadium(8.0, 5) and not CityLife.hurry_to_stadium(10.0, 6),
			"the hurry rides' window")
	# The car's room: a body inside the box (grown by its radius) overlaps; clear_of_car is CLEAR away.
	_expect(CityLife.overlaps_car(Vector2(0.5, 1.5), Vector2.ZERO, 0.0) and not CityLife.overlaps_car(Vector2(1.5, 0.0), Vector2.ZERO, 0.0),
			"the car's box at yaw 0")
	_expect(CityLife.overlaps_car(Vector2(1.5, 0.0), Vector2.ZERO, PI / 2.0) and not CityLife.overlaps_car(Vector2(0.0, 1.5), Vector2.ZERO, PI / 2.0),
			"the car's box turned a quarter")
	for a in 16:
		for yaw in [0.0, 0.7, 2.1]:
			var q := CityLife.clear_of_car(Vector2.from_angle(a * TAU / 16.0) * 0.4, Vector2.ZERO)
			_expect(not CityLife.overlaps_car(q, Vector2.ZERO, yaw), "a body pushed clear still overlaps at %s yaw %.1f" % [q, yaw])


# 2. (in _check_city: a real walker) -----------------------------------------------------------

class DogDialogue extends Fakes.Dialogue:
	var refuse := 0

	func say_reaction(anchor: Variant, who: String, group: String, tag := "", s := 4.0, c := Color("#ffd23f"), h := 2.6, p := false, key := "") -> Array:
		say_words = [] if refuse > 0 else ["…", "…"]
		refuse -= 1
		return super.say_reaction(anchor, who, group, tag, s, c, h, p, key)


## Silence leaves the budget for another walker, or for the next tick if everyone is refused.
func _check_refused_dog_lines() -> void:
	var life := CityLife.new()
	var dlg := DogDialogue.new()
	life.dialogue = dlg
	life.t = 100.0
	for i in 2:
		var dog := CityLife.Mover.new()
		dog.dog_cast = CityLife.TINY
		life._dogs.append(dog)
	var tiny_before := life._tiny_t
	dlg.refuse = 2
	life._tiny_tick(Vector2.ZERO, 0.0)
	_expect(life._tiny_t == tiny_before and life.tiny_lines == 0 and dlg.said.size() == 2,
			"refused walker chatter used the tiny-dog cooldown")
	dlg.refuse = 1
	life._tiny_tick(Vector2.ZERO, 0.0)
	_expect(life.tiny_lines == 1 and life._tiny_t == life.t and dlg.said.size() == 4,
			"the second tiny-dog walker could not speak in the same tick")
	var horn_before := life._line_t
	dlg.refuse = 2
	life.horn(Vector3.ZERO)
	_expect(life._line_t == horn_before and life.horn_lines == 0 and life.barks == 2,
			"a horn with no accepted line used the cooldown or lost a bark")
	dlg.refuse = 1
	life.horn(Vector3.ZERO)
	_expect(life.horn_lines == 1 and life._line_t == life.t and life.barks == 2,
			"the second walker could not reply to the horn")
	life.free()
	dlg.free()


func _check_horn(life: Node, dlg: Fakes.Dialogue) -> void:
	var dogs: Array = life.get("_dogs")
	if dogs.is_empty():
		problems.append("no walkers to honk at")
		return
	var at: Vector2 = dogs[0].d2  # a CityLife.Mover
	var lines0 := dlg.count("dog_walkers", "horn")
	var barks0: int = life.barks
	var t0: float = life.t
	# A horn every 0.5 s for 300 s, 5 m from the dog (it stays put: the walkers aren't moved here).
	for i in 600:
		life.t = t0 + i * 0.5
		life.horn(Vector3(at.x + 5.0, 0.0, at.y))
	var lines: int = dlg.count("dog_walkers", "horn") - lines0
	var barks: int = life.barks - barks0
	var dogs_near := 0
	for x in dogs:
		dogs_near += int((x.d2 as Vector2).distance_to(at + Vector2(5.0, 0.0)) <= CityLife.HORN_R)
	_expect(lines == 5, "horn lines in 300 s: %d (want 5: once a minute)" % lines)
	_expect(barks == 150 * dogs_near, "barks in 300 s: %d for %d dogs (want 150 each: once per 2 s)" % [barks, dogs_near])
	# Far away: nothing.
	life.t = t0 + 1000.0
	life.horn(Vector3(at.x + 40.0, 0.0, at.y))
	_expect(life.barks - barks0 == barks, "a dog barked at a horn 40 m away")
	_summary["horn"] = "%d lines and %d barks in 300 s" % [lines, barks]


# 3. -------------------------------------------------------------------------------------------

func _check_scooter_zones() -> void:
	var sz := ScooterZones.new()
	_expect(sz.at(100000.0, 100000.0) == "", "scooter zones: a far point is inside one")
	for id: String in ScooterZones.ZONES:
		var z: Array = ScooterZones.ZONES[id]
		var c := Notebook.project([52.234, 21.024], float(z[0]), float(z[1]))
		_expect(sz.at(c.x, c.y) == id, "scooter zone %s: its centre reads %s" % [id, sz.at(c.x, c.y)])
		_expect(sz.at(c.x + ScooterZones.RADIUS + 5.0, c.y) != id, "scooter zone %s: outside its radius" % id)
		_expect(ScooterZones.toast_for(id).size() == 2, "scooter zone %s: toast" % id)


func _check_trends() -> void:
	_expect(CityLife.day_number(20260105) == 0 and CityLife.day_number(20260108) == 3 and CityLife.day_number(20270105) == 365,
			"day numbers: %d %d %d" % [CityLife.day_number(20260105), CityLife.day_number(20260108), CityLife.day_number(20270105)])
	# The brief's line: day 2 since the epoch, slot 1 is on day 3 with a queue of 20.
	var s := CityLife.slot_state(2, 0)
	_expect(int(s["day"]) == 3 and int(s["queue"]) == 20, "trend: slot 1 day %d queue %d (want day 3 queue 20)" % [s["day"], s["queue"]])
	# The limited drop: 40 zł + 10 zł a km, a 15 zł tip on time, half and nothing late.
	var dp := TrendJob.drop_pay(2000.0, true)
	var dl := TrendJob.drop_pay(2000.0, false)
	_expect(int(dp["base"]) == 60 and int(dp["zl"]) == 75 and int(dp["respect"]) == TrendJob.DROP_RESPECT, "drop pay on time: %s" % [dp])
	_expect(int(dl["zl"]) == 30 and int(dl["respect"]) == 0 and int(dl["tip"]) == 0, "drop pay late: %s" % [dl])
	# "Czwarty": 45 zł + 8 zł a km there and back, tip 15 on time, half and nothing late.
	var cp := TrendJob.cz_pay(1500.0, true)
	var cl := TrendJob.cz_pay(1500.0, false)
	_expect(int(cp["base"]) == 69 and int(cp["zl"]) == 84 and int(cp["respect"]) == TrendJob.CZ_RESPECT, "czwarty pay on time: %s" % [cp])
	_expect(int(cl["zl"]) == 35 and int(cl["respect"]) == 0, "czwarty pay late: %s" % [cl])
	# The DESKA call: a bio for every caller, three distinct rallies, each with a shot to win it;
	# 6 zł and 2 respect a point won, 5 more respect for landing by helicopter.
	for who: String in TrendJob.DESKI_CALLERS:
		_expect(TrendJob.DESKI_BIOS.has(who), "deski call: no bio for %s" % who)
	for seed_n in 12:
		var rl: Array = TrendJob.match_rallies(seed_n)
		var seen := {}
		for k: int in rl:
			seen[k] = true
		_expect(rl.size() == TrendJob.DESKI_POINTS and seen.size() == rl.size(), "deski match rallies %d: %s" % [seed_n, rl])
	for rally: Array in TrendJob.RALLIES:
		_expect(int(rally[1]) >= 0 and int(rally[1]) < TrendJob.SHOTS.size(), "deski rally best shot: %s" % [rally[0][1]])
	_expect(TrendJob.MATCH_SCORES.size() == TrendJob.DESKI_POINTS + 1, "deski match scores: one per result")
	var dm := TrendJob.match_pay(3, true)
	_expect(int(dm["zl"]) == 18 and int(dm["respect"]) == 11 and int(TrendJob.match_pay(0, false)["zl"]) == 0, "deski match pay: %s" % [dm])
	# The arcade match (padel_match.gd) pays by games as the card match's tiers.
	_expect(TrendJob.arcade_tier(2, 0) == 3 and TrendJob.arcade_tier(2, 1) == 2 and TrendJob.arcade_tier(1, 2) == 1 and TrendJob.arcade_tier(0, 2) == 0,
			"deski arcade tiers")
	# "Mlask" (docs/design/gaulle-and-food-hype.md G5): 40 zł + 10 zł a km both ways, tip 15 when
	# warm and on time, half otherwise; his grade's Polish forms; the van's spots and hours, its mesh.
	var mp := TrendJob.ml_pay(1500.0, true, true)
	var mc := TrendJob.ml_pay(1500.0, false, true)
	_expect(int(mp["base"]) == 70 and int(mp["zl"]) == 85 and int(mp["respect"]) == TrendJob.ML_RESPECT, "mlask pay: %s" % [mp])
	_expect(int(mc["zl"]) == 35 and int(mc["tip"]) == 0 and int(mc["respect"]) == 0, "mlask pay cold: %s" % [mc])
	_expect(TrendJob.grade_words(7.5) == ["7,5 MLASKA", "7.5 SMACKS"] and TrendJob.grade_words(3.0)[0] == "3 MLASKI"
			and TrendJob.grade_words(9.0)[0] == "9 MLASKÓW" and TrendJob.grade_words(1.0) == ["1 MLASK", "1 SMACK"],
			"mlask grades: %s %s %s" % [TrendJob.grade_words(7.5), TrendJob.grade_words(3.0), TrendJob.grade_words(9.0)])
	_expect(TrendJob.van_out(12.0) and not TrendJob.van_out(10.5) and not TrendJob.van_out(21.0), "Kebabulo's van hours")
	var spots := {}
	for wd in range(1, 8):
		spots[TrendJob.van_spot(wd)] = true
	_expect(spots.size() == TrendJob.ML_SPOTS.size(), "Kebabulo's van: %d spots over the week" % spots.size())
	var vm := TrendJob.van_mesh()
	var vtris := (vm.surface_get_array_len(0) + vm.surface_get_array_len(1)) / 3
	_expect(vtris <= 800, "Kebabulo's van: %d triangles (budget 800, with the KEBABULO TV lettering)" % vtris)
	_summary["mlask"] = "%d zł warm, %d cold, van %d tris" % [int(mp["zl"]), int(mc["zl"]), vtris]
	# "Dżemini" (G5b, F 2026-11-06): 60 zł + 10 zł a km, tip 20 and +25 respect warm; cold half, no
	# tip, no respect. DŻEMINI's line: a handful before the MLASK, the longest in town after it, a
	# little shorter 02-07. The sticker mesh stays small.
	var dw := TrendJob.dz_pay(1500.0, true)
	var dc := TrendJob.dz_pay(1500.0, false)
	_expect(int(dw["base"]) == 75 and int(dw["zl"]) == 95 and int(dw["respect"]) == TrendJob.DZ_RESPECT, "dzemini pay: %s" % [dw])
	_expect(int(dc["zl"]) == 38 and int(dc["tip"]) == 0 and int(dc["respect"]) == 0, "dzemini pay cold: %s" % [dc])
	_expect(Crowds.dzemini_queue(13.0, false) == [Crowds.DZEMINI_NEW, "dzemini_new"]
			and Crowds.dzemini_queue(13.0, true) == [Crowds.DZEMINI_MAX, "dzemini"]
			and Crowds.dzemini_queue(4.0, true) == [Crowds.DZEMINI_NIGHT, "dzemini"]
			and Crowds.dzemini_queue(23.5, true)[0] == Crowds.DZEMINI_MAX, "DŻEMINI's queue before and after the MLASK")
	var sm := TrendJob.sticker_mesh()
	var stris := sm.surface_get_array_len(0) / 3
	_expect(stris <= 400, "the MLASK sticker: %d triangles (budget 400)" % stris)
	_summary["dzemini"] = "%d zł warm, %d cold, queue %d after the MLASK, sticker %d tris" % [int(dw["zl"]), int(dc["zl"]),
			Crowds.DZEMINI_MAX, stris]
	# Each slot runs days 1-8 in turn, the queue by day, the word until WKRÓTCE.
	for slot in 3:
		var last_trend := -1
		for days in range(0, 8 * 11):
			var st := CityLife.slot_state(days, slot)
			var want := posmod(days + int(CityLife.SLOT_OFFSET[slot]), CityLife.CYCLE) + 1
			_expect(int(st["day"]) == want, "slot %d on day number %d: day %d (want %d)" % [slot + 1, days, st["day"], want])
			_expect(int(st["queue"]) == int(CityLife.QUEUE_BY_DAY[want - 1]), "slot %d day %d: queue %d" % [slot + 1, want, st["queue"]])
			if want == CityLife.CYCLE:
				_expect(str(st["word"]).begins_with("WKRÓTCE") and str(st["tag"]) == "", "slot %d's day 8: '%s'" % [slot + 1, st["word"]])
			else:
				_expect(str(st["word"]) == str(CityLife.TRENDS[int(st["trend"])][0]), "slot %d's word" % [slot + 1])
			if want == 1:
				_expect(int(st["trend"]) != last_trend, "slot %d kept its trend into a new cycle" % [slot + 1])
				last_trend = int(st["trend"])
			_expect(str(st["tag"]) == ("new" if want == 1 else ("queue" if want <= 5 else ("gone" if want < 8 else ""))), "slot %d day %d's tag '%s'" % [slot + 1, want, st["tag"]])
	# The shop's hours.
	var q1 := CityLife.slot_state(0, 0)
	_expect(CityLife.slot_queue(q1, 7.9) == 0 and CityLife.slot_queue(q1, 8.0) == 30 and CityLife.slot_queue(q1, 20.0) == 0 and CityLife.slot_queue(q1, 12.0, 0.5) == 15,
			"slot queue by hour and amount")
	# The three slots differ (offsets 0, 2, 4) except in the sync cycle, where all are on day 1 (E19).
	var syncs: Array[int] = []
	for days in range(0, 8 * 30):
		if CityLife.all_new(days):
			syncs.append(days)
	_expect(syncs.size() == 2 and syncs[0] == 8 * (CityLife.SYNC_EVERY - 1) and syncs[1] == 8 * (2 * CityLife.SYNC_EVERY - 1),
			"all three new on days %s (want one day every %d cycles)" % [syncs, CityLife.SYNC_EVERY])
	# Without Live: a trend lives four sessions (days 1, 4, 6, 8), then the next one.
	var seen: Array[int] = []
	for n in 8:
		seen.append(int(CityLife.slot_state(CityLife.session_days(n), 0)["day"]))
	_expect(seen == [1, 4, 6, 8, 1, 4, 6, 8], "slot 1's days over eight sessions: %s" % [seen])
	_expect(int(CityLife.slot_state(CityLife.session_days(4), 0)["trend"]) != int(CityLife.slot_state(CityLife.session_days(0), 0)["trend"]),
			"the fifth session kept the trend")
	# The job is offered on days 1-7 in the shop's hours only.
	_expect(TrendJob.offers(CityLife.slot_state(0, 0), 12.0) and not TrendJob.offers(CityLife.slot_state(7, 0), 12.0)
			and not TrendJob.offers(CityLife.slot_state(0, 0), 21.0), "the job's offers")


# 4. -------------------------------------------------------------------------------------------

func _check_pay() -> void:
	var a := TrendJob.pay(2000.0, 3, true)
	_expect(int(a["base"]) == 41 and int(a["tip"]) == 10 and int(a["zl"]) == 51 and int(a["respect"]) == 15 and not bool(a["out"]),
			"pay 2 km on day 3: %s (want 41 + 10 tip, 15 respect)" % a)
	var b := TrendJob.pay(2000.0, 3, false)
	_expect(int(b["zl"]) == 21 and int(b["tip"]) == 0 and int(b["respect"]) == 0, "late: %s (want half of 41, no tip)" % b)
	for day in [6, 7]:
		var c := TrendJob.pay(2000.0, day, true)
		_expect(int(c["tip"]) == 0 and int(c["zl"]) == 41 and bool(c["out"]), "day %d: %s (want no tip: to już niemodne)" % [day, c])
	var d := TrendJob.pay(500.0, 1, true)
	_expect(int(d["zl"]) == 25 + 4 + 10, "pay 500 m: %s" % d)
	# The day-6 joke is a `viral` line for `late`.
	var lines: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var found := false
	if lines is Dictionary:
		for l: Array in (lines as Dictionary).get("viral", []):
			if l.size() > 2 and str((l[2] as Dictionary).get("only", "")) == "late" and "niemodne" in str(l[0]):
				found = true
	_expect(found, "no `viral` line for `late` (to już niemodne)")
	_summary["pay"] = "%d zł on time, %d late, %d on day 6" % [int(a["zl"]), int(b["zl"]), int(TrendJob.pay(2000.0, 6, true)["zl"])]


# 5. -------------------------------------------------------------------------------------------

func _check_zajac() -> void:
	# Beside the club at 12 km/h (3.33 m/s), steps of 0.5 s: 600 m in 360 steps.
	var mem := {}
	var fired := -1
	for i in 400:
		if CityLife.zajac_step(mem, 10.0, 12.0, 12.0 / 3.6 * 0.5, 0.5):
			fired = i
			break
	_expect(fired >= 355 and fired <= 361, "the Zając at 12 km/h fired at step %d (want ~360: 600 m)" % fired)
	for row: Array in [[10.0, 20.0, "too fast"], [10.0, 6.0, "too slow"], [30.0, 12.0, "too far"]]:
		var m := {}
		var any := false
		for i in 800:
			any = any or CityLife.zajac_step(m, row[0], row[1], row[1] / 3.6 * 0.5, 0.5)
		_expect(not any, "the Zając fired %s" % row[2])
	# A short gap (a lamp post, 1.5 s) keeps the metres; a long one (3 s) starts again.
	var g := {}
	for i in 200:
		CityLife.zajac_step(g, 10.0, 12.0, 1.67, 0.5)
	for i in 3:
		CityLife.zajac_step(g, 40.0, 12.0, 1.67, 0.5)
	_expect(float(g["m"]) > 300.0, "a 1.5 s gap lost the metres: %.0f" % float(g["m"]))
	for i in 7:
		CityLife.zajac_step(g, 40.0, 12.0, 1.67, 0.5)
	_expect(float(g["m"]) == 0.0, "a 3.5 s gap kept the metres: %.0f" % float(g["m"]))


# 6. -------------------------------------------------------------------------------------------

func _check_action_exposure() -> void:
	var life := CityLife.new()
	var exposure := Exposure.new()
	Exposure.active = exposure
	var rider := CityLife.Mover.new()
	rider.vis = true
	rider.p2 = Vector2(CityLife.ENC_NEAR.x + 1.0, 0.0)
	life._scoots.append(rider)
	var reactions := [0]
	life.person_disturbed.connect(func(): reactions[0] += 1)
	var visible := func(_p: Vector3) -> bool: return true
	for interrupted: bool in [true, false]:
		life._encounter(Vector2.ZERO, Vector2.ZERO)
		var family := "scooter_phone" if rider.shape == CityLife.SC_PHONE else "scooter_wipeout"
		var key := "city_life/%s/%s" % [family, rider.stop_exposure]
		exposure.advance(0.2, 25.0)
		exposure.sample(visible)
		life._step_scoot_stop(rider, 0.1 if interrupted else rider.stun, interrupted)
		_expect(rider.stun == 0.0 and rider.stop_exposure.is_empty(), "a scooter stop kept eligibility after its pose ended")
		for i in 4:
			exposure.advance(0.2, 25.0)
			exposure.sample(visible)
		var event: Dictionary = exposure.summary()["instances"].get(key, {})
		var times: Dictionary = event.get("times", {})
		_expect(times.has("cleared") and not times.has("exposed"), "a short scooter stop kept counting after it ended")
	_expect(reactions[0] == 0, "the unrelated scooter encounter does not veto a street record")
	var people := Pedestrians.new()
	people._alive = PackedByteArray([1])
	people._dive = PackedFloat32Array([Pedestrians.DIVE_ALL])
	people._pos = PackedVector3Array([Vector3.LEFT])
	people._report_dive(0)
	var in_view := func(p: Vector3) -> bool: return p.x > 0.0
	exposure.advance(0.2, 25.0)
	exposure.sample(in_view)
	_expect(exposure.summary()["exposed"] == 0, "the walker was counted at an offscreen dive origin")
	people._pos[0] = Vector3.RIGHT
	for i in 5:
		exposure.advance(0.2, 25.0)
		exposure.sample(in_view)
	_expect(exposure.summary()["exposed"] == 1, "the dive anchor did not move with the actual walker")
	Exposure.active = null
	people.free()
	life.free()


class WalkerMap extends Fakes.FlatMap:
	func shore_distance(_x: float, _z: float) -> float:
		return -100.0

	func deck_height(deck: int, _x: float, _z: float, _lanes := false) -> float:
		return 6.0 if deck >= 0 else 0.0


class WalkerView extends Node3D:
	var view_centre := Vector2.ZERO
	var view_right := Vector2.DOWN
	var view_ahead := Vector2.RIGHT
	var view_switch := false
	var view_half := Vector2(30.0, 20.0)
	var birth_front := 0.0
	var player_pos := Vector3.ZERO
	var player_vel := Vector3(12.0, 0.0, 0.0)
	var player_on_road := true
	var screen_override: Callable

	func on_screen(p: Vector3, _height: float) -> bool:
		if screen_override.is_valid():
			return screen_override.call(p)
		return absf(p.x - view_centre.x) <= 22.0 and absf(p.z - view_centre.y) <= 32.0

	func birth_visible(p: Vector3, height: float) -> bool:
		return on_screen(p, height)


class WalkerProbe extends Pedestrians:
	var births := 0
	var in_view_births := 0
	var changed_birth_poses := 0
	var births_at_target := 0
	var portal_arrival := false
	var birth_poses := {}
	var join_spawn := false

	func _process(dt: float) -> void:
		birth_poses.clear()
		super._process(dt)
		for n: int in birth_poses:
			var p := submitted_position(n)
			changed_birth_poses += int(_alive[n] == 0 or not p.is_equal_approx(birth_poses[n]))
			in_view_births += int(traffic.on_screen(p, 1.8))

	func submitted_position(n: int) -> Vector3:
		# _process has sent this buffer to the MultiMesh. Headless has no renderer readback.
		var b := n * 16
		return Vector3(_buf[b + 3], _buf[b + 7], _buf[b + 11])

	func _try_spawn(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2, anywhere: bool) -> void:
		if join_spawn:
			_rng.seed = 97
			_spawn_on(0, _len[0], centre, right, ahead, half, anywhere, 1.0)
		else:
			super._try_spawn(centre, right, ahead, half, anywhere)

	func _try_spawn_portal(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2) -> void:
		portal_arrival = true
		super._try_spawn_portal(centre, right, ahead, half)
		portal_arrival = false

	func _place_walker(n: int, i: int, s: float, off: float, pos: Vector3, dir: float, speed: float) -> void:
		if _filled:
			births_at_target += int(_alive_count >= _target(cam.size < 160.0 and busy_now()))
		if _filled and not portal_arrival:
			births += 1
			birth_poses[n] = pos
		super._place_walker(n, i, s, off, pos, dir, speed)


## A real street lens must protect both ordinary and group births, and both ways of trimming the pool.
func _check_clear_walkers(people: WalkerProbe, camera: Camera3D, view: WalkerView) -> void:
	var before := camera.global_transform
	var projection := camera.projection
	var was := Tiers.level
	Tiers.level = Tiers.HIGH
	var lens := Traffic.new()
	lens.cam = camera
	lens.street_view = true
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.0, 153.0)).looking_at(Vector3(0.0, 1.0, 3.0), Vector3.UP)
	lens._update_view()
	people.traffic = lens
	var centre := Vector2(10.0, 0.0)
	var band := Vector2(30.0, 200.0)
	var dice := people._rng.state
	people._spawn_on(0, 100.0, centre, Vector2.RIGHT, Vector2.UP, band, false)
	people._spawn_ahead(0, 100.0, 2, 0.0, centre, Vector2.RIGHT, Vector2.UP, band)
	_expect(people.alive_count() == 0, "a walker was born 150 m down the clear High lens")
	people._spawn_on(0, 100.0, centre, Vector2.RIGHT, Vector2.UP, band, true)
	people._cull_far(Vector2(0.0, -80.0), Vector2.RIGHT, Vector2.UP, Vector2.ZERO)
	people._trim(0, Vector2.ZERO, Vector2.UP, false)
	_expect(people.alive_count() == 1 and people._rear_walker(Vector2(0.0, -60.0), Vector2.UP) == -1,
			"a clear walker was culled, trimmed or selected for recycling")
	camera.position.z -= 175.0
	lens._update_view()
	people._trim(0, Vector2.ZERO, Vector2.UP, false)
	_expect(people.alive_count() == 0, "an off-screen walker could not be trimmed")
	people._spawn_on(0, 100.0, centre, Vector2.RIGHT, Vector2.UP, band, false)
	_expect(people.alive_count() == 1, "an off-screen walker could not spawn nearby")
	if people._alive[0] == 1:
		people._kill(0)
	Tiers.level = Tiers.EXPERIMENTAL
	lens.player_pos = Vector3(0.0, 0.0, 3.0)
	camera.global_transform = Transform3D(Basis.IDENTITY, Vector3(-11.5, 6.5, 3.0)).looking_at(Vector3(10.0, 0.0, 3.0), Vector3.UP)
	lens._update_view()
	var half := lens.view_half + Vector2.ONE * Pedestrians.MARGIN
	for attempt in 32:
		people._try_spawn_ahead(lens.player_pos, Vector2.RIGHT * 10.0, Vector2.RIGHT,
				lens.view_centre, lens.view_right, lens.view_ahead, half, 1)
		if people.alive_count() > 0:
			break
	people._cull_far(lens.view_centre, lens.view_right, lens.view_ahead, half, lens.birth_front)
	_expect(people.alive_count() == 1 and not lens.birth_visible(people._pos[0], 1.8),
			"the forward pavement beyond the Max lens could not seed and retain an unseen walker")
	if people._alive[0] == 1:
		people._kill(0)
	people._rng.state = dice
	people.traffic = view
	lens.free()
	camera.projection = projection
	camera.global_transform = before
	Tiers.level = was


func _check_walkers_ahead() -> void:
	var car := Vector2(10.0, 20.0)
	var axis := Vector2.DOWN
	for row: Array in [[Vector2(14, 0), 0.0, Vector2(28, 0)], [Vector2(14, 0), 1.0, Vector2(70, 0)],
			[Vector2(-1.9, 0), 0.5, Vector2(0, 22.5)], [Vector2(2, 0), 0.0, Vector2(15, 0)],
			[Vector2(50, 0), 1.0, Vector2(80, 0)]]:
		_expect(Pedestrians.ahead_point(car, row[0], axis, row[1]).is_equal_approx(car + row[2]), "walker ahead point for %s" % [row])
	var sizes := [0, 0, 0, 0]
	for roll in 100:
		var size := Pedestrians.group_size((roll + 0.5) / 100.0)
		_expect(size >= 2 and size <= 5, "walker group size %d" % size)
		if size >= 2 and size <= 5:
			sizes[size - 2] += 1
	_expect(sizes == [65, 25, 8, 2], "walker group weights %s" % [sizes])

	var people := WalkerProbe.new()
	var map := WalkerMap.new()
	var view := WalkerView.new()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL  # `size` is the overhead zoom only here
	root.add_child(map)
	root.add_child(view)
	root.add_child(people)
	root.add_child(camera)
	camera.size = 24.0
	people.set_process(false)
	await people.setup(map, camera, view, {"paths": [
		{"k": "foot", "p": [-100, 3, 400, 3, 1200, 3], "w": 2.0},
		{"k": "foot", "p": [-100, -7, 1200, -7], "w": 3.0},
		{"k": "foot", "p": [-100, 0, 1200, 0], "w": 3.0, "dk": 0},
	]})
	_check_clear_walkers(people, camera, view)
	var band := view.view_half + Vector2.ONE * Pedestrians.MARGIN
	var pick := people._ahead_footway(Vector2(30.0, 0.0), Vector2.ZERO, Vector2.RIGHT, 0.0,
			Vector2.ZERO, view.view_right, view.view_ahead, band)
	_expect(pick.is_equal_approx(Vector2(0.0, 130.0)), "segment projection selected %s instead of the nearby same-level pavement" % pick)
	people._spawn_on(0, 130.0, Vector2.ZERO, view.view_right, view.view_ahead, band, true)
	pick = people._ahead_footway(Vector2(30.0, 0.0), Vector2.ZERO, Vector2.RIGHT, 0.0,
			Vector2.ZERO, view.view_right, view.view_ahead, band)
	_expect(pick.is_equal_approx(Vector2(1.0, 130.0)), "empty nearby pavement lost to the occupied one: %s" % pick)
	people._kill(0)
	people._filled = true
	for size in range(2, 6):
		people._spawn_ahead(0, 130.0, size, 0.0, Vector2.ZERO, view.view_right, view.view_ahead, band)
		_expect(people.alive_count() == size, "walker group of %d spawned %d members" % [size, people.alive_count()])
		for n in size:
			_expect(people._path[n] == 0 and people._dir[n] == people._dir[0] and people._speed[n] == people._speed[0], "group member left its path, direction or speed")
			_expect(absf(people._off[n]) <= 1.0, "group member outside the footway")
			if n > 0:
				var gap := people._s[n] - people._s[n - 1]
				_expect(gap >= 0.7999 and gap <= 1.6001, "group spacing %.3f m" % gap)
				_expect(people._pos[n].distance_to(people._pos[n - 1]) >= 1.1999, "group members spawned closer than 1.2 m")
		for n in size:
			if people._alive[n] == 1:
				people._kill(n)
	people._spawn_ahead(0, 122.3, 2, 0.0, Vector2.ZERO, view.view_right, view.view_ahead, band)
	_expect(people.alive_count() == 0, "group partially spawned with one member in view")
	people._rng.seed = 19
	people._spawn_ahead(0, 130.0, 2, 0.0, Vector2.ZERO, view.view_right, view.view_ahead, band)
	people._rng.seed = 19
	people._spawn_ahead(0, 130.0, 2, 0.0, Vector2.ZERO, view.view_right, view.view_ahead, band)
	_expect(people.alive_count() == 2, "overlapping group was committed")
	people._spawn_on(0, people._s[0] + 0.85, Vector2.ZERO, view.view_right, view.view_ahead, band, true)
	_expect(people.alive_count() == 2, "ordinary spawn bypassed 1.2 m clearance")
	for n in 2:
		if people._alive[n] == 1:
			people._kill(n)

	# Slot order is ahead, behind, diving, leaping, then less than 25 m behind.
	for x: float in [34.0, -30.0, -36.0, -38.0, -23.0]:
		people._spawn_on(0, 100.0 + x, Vector2.ZERO, view.view_right, view.view_ahead, band, true, 1.0)
	people._dive[2] = 1.0
	people._jump[3] = 1.0
	people._trim(4, Vector2.ZERO, Vector2.RIGHT, true)
	_expect(people._alive[0] == 1 and people._alive[1] == 0, "an ahead walker was trimmed before a rear walker")
	_expect(people._rear_walker(Vector2.ZERO, Vector2.RIGHT) == -1, "recycling selected a diver, leaper or close rear walker")
	people._jump[3] = 0.0
	_expect(people._rear_walker(Vector2.ZERO, Vector2.RIGHT) == 3, "recycling missed the eligible rear walker")
	for n in [0, 2, 3, 4]:
		if people._alive[n] == 1:
			people._kill(n)
	people.limit = 1
	people._spawn_on(0, 70.0, Vector2.ZERO, view.view_right, view.view_ahead, band, true, 1.0)
	view.player_on_road = false
	view.player_vel = -view.player_vel
	view.screen_override = func(p: Vector3) -> bool: return p.x >= 0.0
	var births_before := people.births
	for frame in 14:
		people._process(0.1)
	_expect(people._alive[0] == 1 and people._pos[0].x < -25.0, "rear walker was recycled before 1.5 s")
	people._process(0.1)
	_expect(people._alive[0] == 1 and people._pos[0].x < -25.0 and people.births == births_before,
			"recycling retired a walker without a valid forward replacement")
	view.screen_override = Callable()
	people._rng.seed = 1611
	for frame in 15:
		people._process(0.1)
	_expect(people.alive_count() == 1 and people.births == births_before + 1 and people.submitted_position(0).x > 22.0,
			"recycling did not submit a forward replacement in the rear walker's step")
	if people._alive[0] == 1:
		people._kill(0)
	view.player_on_road = true
	view.player_vel = -view.player_vel
	_check_walker_targets(people, view, band)

	people.limit = 16
	people._filled = false
	people.births = 0
	people.in_view_births = 0
	people.changed_birth_poses = 0
	people.births_at_target = 0
	for frame in 2400:
		view.player_pos.x = frame * 0.4
		view.view_centre.x = view.player_pos.x + 5.0
		people._process(1.0 / 30.0)
	_expect(people.births >= 50 and people.in_view_births == 0, "%d in-view births out of %d post-fill spawns" % [people.in_view_births, people.births])
	_expect(people.changed_birth_poses == 0, "%d births changed pose before submission" % people.changed_birth_poses)
	_expect(people.births_at_target == 0, "%d births occurred while at or above target" % people.births_at_target)
	var portal := people._portals[0]
	people._portals = PackedInt32Array([portal])
	var mouth := people._at(portal, people._len[portal])
	view.view_centre = mouth
	if people.alive_count() == people.limit:
		people._kill(people._alive.find(1))
	var empty := people._alive.find(0)
	people._try_spawn_portal(mouth, view.view_right, view.view_ahead, band)
	_expect(empty >= 0 and people._alive[empty] == 1 and people._path[empty] == portal, "underpass arrival missing")
	if empty >= 0 and people._alive[empty] == 1:
		people._walk(empty, 0.1)
		_expect(people._s[empty] > people._len[portal] - 0.5 and people._dir[empty] == -1.0, "underpass arrival snapped to the entrance")
	_summary["walkers_ahead"] = "groups 2–5, clearance, both pavements, same-level and elevated joins, deferred targets, recycling, portal exit, %d post-fill births, %d on screen, %d at or above target" % [people.births, people.in_view_births, people.births_at_target]
	people.free()
	await _check_walker_joins(map, camera, view, band)
	await _check_walker_pavements(map, camera, view, band)
	map.free()
	view.free()
	camera.free()


func _check_walker_targets(people: WalkerProbe, view: WalkerView, band: Vector2) -> void:
	# main applies the tier and governor to limit. Zoom and busy are applied by the walker owner.
	var high := roundi(float(Tiers.value(Tiers.HIGH, "people")) * Settings.PEOPLE[1])
	var low := roundi(float(Tiers.value(Tiers.LOW, "people")) * Settings.PEOPLE[1])
	var governed := roundi(high * float(Governor.PEOPLE[0]))
	for row: Array in [["High to Low", high, low, 24.0, false, low],
			["zoom-out", high, high, 160.0, false, high / 2],
			["CPU governor", high, governed, 24.0, false, governed],
			["leaving busy zone", low, low, 24.0, true, low]]:
		var count: int = row[5] + 4
		people.limit = row[1]
		people.cam.size = 24.0
		if row[4]:
			people._busy_boxes.append(Rect2(-5, -5, 10, 10))
			people._busy_i.append(0)
		var before := people._target(people.busy_now())
		_expect(before >= count, "target transition fixture started over budget: %s" % row[0])
		for n in count:
			people._spawn_on(0, 100.0 - count + n * 2.0, Vector2.ZERO, view.view_right, view.view_ahead, band, true, 1.0)
		_expect(people.alive_count() == count, "%s fixture placed %d of %d walkers" % [row[0], people.alive_count(), count])
		people.limit = row[2]
		people.cam.size = row[3]
		people._busy_boxes.clear()
		people._busy_i.clear()
		view.screen_override = func(p: Vector3) -> bool: return absf(p.x) <= count + 1.0 and absf(p.z - 3.0) < 2.0
		var births_before := people.births
		people.births_at_target = 0
		for frame in 5:
			people._process(1.0 / 30.0)
		_expect(people.alive_count() == count and people.births == births_before and people.births_at_target == 0,
				"%s removed a visible walker or spawned while above target" % row[0])
		view.screen_override = func(p: Vector3) -> bool: return p.x > -count + 7.0 and absf(p.z - 3.0) < 2.0
		people._process(1.0 / 30.0)
		_expect(people.alive_count() == row[5] and people.births == births_before and people.births_at_target == 0,
				"%s did not settle at %d after the excess went off-screen (got %d)" % [row[0], row[5], people.alive_count()])
		for n in count:
			_expect(people._alive[n] == int(n >= 4), "%s removed the wrong occupant in slot %d" % [row[0], n])
			if people._alive[n] == 1:
				people._kill(n)
	people.cam.size = 24.0
	view.screen_override = Callable()


func _check_walker_joins(map: WalkerMap, camera: Camera3D, view: WalkerView, band: Vector2) -> void:
	view.player_pos = Vector3.ZERO
	view.view_centre = Vector2.ZERO
	var rng := RandomNumberGenerator.new()
	rng.seed = 97
	var lateral := rng.randf_range(-0.3, 0.3) * 4.0
	for deck in [-1, 0]:
		var people := WalkerProbe.new()
		root.add_child(people)
		people.set_process(false)
		await people.setup(map, camera, view, {"paths": [
			{"k": "foot", "p": [10, 0, 24, 0], "w": 4.0},
			{"k": "foot", "p": [40, 0, 24, 0], "w": 4.0, "dk": deck},
		]})
		people.is_wet(0)
		people._portals.clear()
		people._ahead_grid.clear()
		people.limit = 1
		people._filled = true
		people.join_spawn = true
		view.screen_override = func(p: Vector3) -> bool: return p.z * lateral < 0.0 or p.y > 3.0
		people._process(0.1)
		var born := people.submitted_position(0)
		_expect(people.births == 1 and people.changed_birth_poses == 0 and people.in_view_births == 0
				and born.is_equal_approx(Vector3(24.0, 0.0, lateral)) and people._path[0] == 0,
				"join to deck %d submitted %s on the birth frame" % [deck, born])
		people._process(0.1)
		var entered := people.submitted_position(0)
		_expect(people._path[0] == 1 and view.on_screen(entered, 1.8)
				and Vector2(entered.x, entered.z).is_equal_approx(Vector2(24.0, -lateral))
				and absf(entered.y - (6.0 if deck >= 0 else 0.0)) <= 0.05,
				"join to deck %d did not exercise a visible next step at %s" % [deck, entered])
		people.free()
	view.screen_override = Callable()


func _check_walker_pavements(map: WalkerMap, camera: Camera3D, view: WalkerView, band: Vector2) -> void:
	var people := WalkerProbe.new()
	root.add_child(people)
	people.set_process(false)
	await people.setup(map, camera, view, {"paths": [
		{"k": "foot", "p": [-100, -16, 100, -16], "w": 2.0},
		{"k": "foot", "p": [-100, 24, 100, 24], "w": 2.0},
	]})
	view.player_pos.z = 17.0
	var reached := [false, false]
	for j in 64:
		people._try_spawn_ahead(view.player_pos, Vector2(12, 0), Vector2.RIGHT, view.view_centre,
				view.view_right, view.view_ahead, band, 1)
		if people.alive_count() == 1:
			reached[people._path[0]] = true
			people._kill(0)
	_expect(reached == [true, true], "forward probe missed a pavement across a 40 m street: %s" % [reached])
	people.free()


func _check_distinctive_lines() -> void:
	var exposure := Exposure.new()
	Exposure.active = exposure
	var life := CityLife.new()
	var bubbles := Bubbles.new()
	var dialogue := Dialogue.new()
	root.add_child(bubbles)
	bubbles.set_process(false)
	dialogue.bubbles = bubbles
	dialogue.lines = {
		"runners": [["Go!", "Go!", {"only": "zajac"}]],
		"dog_walkers": [["Photo!", "Photo!", {"only": "influencer"}]],
	}
	life.dialogue = dialogue
	life._kolka = {"len": 1000.0, "pts": PackedVector2Array([Vector2.ZERO, Vector2(1000.0, 0.0)]),
			"cum": PackedFloat32Array([0.0, 1000.0]), "h": PackedFloat32Array([0.0, 0.0]), "date": 20261211}
	life._kolka_started = 0.0
	life.t = 10.0
	life._zajac_m = 599.0
	var car_at := Vector3(life._kolka_lead(1000.0), 0.0, 10.0)
	life._zajac_last = car_at - Vector3.RIGHT * 1.5
	life._zajac_tick(car_at, 12.0, false, 0.5)
	bubbles.clear()
	bubbles.chatter.clock += 100.0
	life._infl = {"at": Vector2.ZERO, "line_t": 0.0}
	life._infl_tick(Vector2.ZERO, 0.0, false, 0.5)
	var events: Dictionary = exposure.summary()["instances"]
	var cheers := {}
	for event: Dictionary in events.values():
		for cue: Dictionary in event["cues"]:
			cheers[cue["kind"]] = event["provoked"]
	_expect(life.zajac_cheers == 1 and events.size() == 2
			and cheers.get("zajac", false) and cheers.get("influencer") == false,
			"accepted Zając and influencer lines need separate street encounters")
	bubbles.clear()
	Exposure.active = null
	dialogue.free()
	bubbles.free()
	life.free()


func _check_fat_thursday() -> void:
	# Easter 2026-04-05, 2027-03-28, 2028-04-16: Fat Thursday 52 days before.
	for row: Array in [[2026, 20260212], [2027, 20270204], [2028, 20280224]]:
		_expect(EggBook.fat_thursday(row[0]) == int(row[1]), "Fat Thursday %d: %d (want %d)" % [row[0], EggBook.fat_thursday(row[0]), row[1]])
	_expect(CityLife.fat_queue(true, 20260212, 10.0) == CityLife.FAT_QUEUE, "Lukrownia's queue on Fat Thursday")
	_expect(CityLife.fat_queue(true, 20260212, 19.0) == 0 and CityLife.fat_queue(true, 20260212, 5.0) == 0, "Lukrownia's queue out of hours")
	_expect(CityLife.fat_queue(true, 20260213, 10.0) == 0 and CityLife.fat_queue(false, 20260212, 10.0) == 0 and CityLife.fat_queue(true, 0, 10.0) == 0,
			"Lukrownia's queue on another day or without Live / --date")
	_summary["fat"] = "2026-02-12, 2027-02-04, 2028-02-24"


# 7. -------------------------------------------------------------------------------------------

func _state(at: Vector2, extra: Dictionary) -> Dictionary:
	var s := {"pos": Vector3(at.x + 3.0, 0.0, at.y), "kmh": 0.0, "flying": false, "alt": 0.0, "roof": 0.0, "look": "Day",
			"hour": 14.0, "weekday": 5, "month": 7, "live": false, "sun": 30.0, "rain": false, "station": "", "date": 0,
			"roadworks": "", "crowds": {}}
	for k in extra:
		s[k] = extra[k]
	return s


func _check_eggs(nb: Notebook) -> void:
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
	book.setup(places, {}, {})
	for id in ["e16", "e18", "e19", "e20", "e27", "e28", "e29", "e30"]:
		_expect(book.by_id.has(id) and not book.eggs[book.by_id[id]].has("waits"), "%s still waits" % id)
	# Loop jobs-2: the armchair man is built: E34 is an event egg now.
	_expect(not book.eggs[book.by_id["e34"]].has("waits"), "e34 (the armchair) still waits")
	# Events: [id, a state that misses, a state that meets].
	var ev: Array = [
		["e16", {"hour": 22.0}, {"hour": 10.0}],
		["e28", {"hour": 23.0}, {"hour": 8.0}],
		["e29", {}, {"hour": 20.75, "weekday": 3}],
		["e18", {}, {}],
		["e19", {}, {}],
		["e34", {}, {}],
	]
	for row: Array in ev:
		var id: String = row[0]
		var at: Vector2 = book.eggs[book.by_id[id]]["at"]
		var before := wallet.respect
		var want := int((book.eggs[book.by_id[id]].get("reward", {}) as Dictionary).get("respect", 0))
		if not (row[1] as Dictionary).is_empty():
			_expect(not book.fire(id, _state(at, row[1])), "%s fired without its conditions" % id)
		# step() never fires an event egg, wherever the car is.
		var mem := {}
		for i in 20:
			_expect(not EggBook.step(book.eggs[book.by_id[id]], _state(at, row[2]), mem, 0.5), "%s fired from step()" % id)
		_expect(book.fire(id, _state(at, row[2])), "%s didn't fire on its moment" % id)
		_expect(not book.fire(id, _state(at, row[2])) and wallet.respect - before == want, "%s: +%d respect (want %d, once)" % [id, wallet.respect - before, want])
	# Crowd eggs through step(): [id, extra state, the crowd level, a level that isn't enough].
	var cases: Array = [
		["e27", {"hour": 10.0}, {"influencer": 1.0}, {"influencer": 0.0}],
		["e30", {"hour": 10.0, "weekday": 6}, {"hyrax": 1.0}, {}],
		["e20", {"hour": 10.0, "weekday": 4, "live": true, "date": 20270204, "month": 2}, {"lukrownia": 1.0}, {}],
	]
	for row: Array in cases:
		var e: Dictionary = book.eggs[book.by_id[row[0]]]
		var at: Vector2 = e["at"]
		var t: Dictionary = e["trigger"]
		var path := func(s: Dictionary, i: int) -> Dictionary:
			var out := s.duplicate()
			if str(t["kind"]) == "lap":
				var r: Array = t["r"]
				var mid := (float(r[0]) + float(r[1])) * 0.5
				var p := at + Vector2(cos(i * 0.12), sin(i * 0.12)) * mid
				out["pos"] = Vector3(p.x, 0.0, p.y)
				out["kmh"] = 15.0
			elif str(t["kind"]) == "pass":
				out["kmh"] = 30.0
			return out
		var bad: Dictionary = _state(at, row[1])
		bad["crowds"] = row[3]
		var mem := {}
		var fired_bad := false
		for i in 300:
			fired_bad = fired_bad or EggBook.step(e, path.call(bad, i), mem, 0.5)
		_expect(not fired_bad, "%s fired without its crowd" % row[0])
		var good: Dictionary = _state(at, row[1])
		good["crowds"] = row[2]
		var fired := false
		mem = {}
		for i in 300:
			if EggBook.step(e, path.call(good, i), mem, 0.5):
				fired = true
				break
		_expect(fired, "%s never fired with its crowd" % row[0])
		var before := wallet.respect
		_expect(book.record(row[0]) and not book.record(row[0]), "%s recorded twice" % row[0])
		_expect(wallet.respect - before == int((e.get("reward", {}) as Dictionary).get("respect", 0)), "%s's reward" % row[0])
	# The rules behind the events: E18 (day 1, 4 and WKRÓTCE of one trend), E16's ball.
	var m18 := {}
	var hits: Array[int] = []
	for days in range(0, 24):
		if CityLife.e18_step(m18, CityLife.slot_state(days, 0)) and hits.is_empty():
			hits.append(days)
	_expect(hits == [7], "E18 on slot 1 seen every day: fired on day number %s (want 7: its WKRÓTCE)" % [hits])
	var m18b := {}
	var skip := false
	for days in [0, 1, 2, 7, 8, 10, 15]:
		skip = skip or CityLife.e18_step(m18b, CityLife.slot_state(days, 0))
	_expect(not skip, "E18 fired without day 4 of one trend")
	var mb := {}
	var ball := Vector3(0, 30, 0)
	var dog := Vector3(200, 0, 0)
	_expect(not CityLife.aport_step(mb, Vector3(200, 10, 0), 10.0, ball, dog), "E16 without the ball")
	_expect(not CityLife.aport_step(mb, Vector3(1, 31, 0), 31.0, ball, dog) and str(mb["state"]) == "carried", "E16: the ball picked up")
	_expect(not CityLife.aport_step(mb, Vector3(203, 40, 0), 40.0, ball, dog), "E16: dropped from 40 m")
	_expect(CityLife.aport_step(mb, Vector3(203, 12, 0), 12.0, ball, dog) and str(mb["state"]) == "home", "E16: the ball brought to the dog")
	_expect(not CityLife.aport_step(mb, Vector3(203, 12, 0), 12.0, ball, dog), "E16 twice")
	book.queue_free()
	wallet.queue_free()


# 8. -------------------------------------------------------------------------------------------

func _check_meshes() -> void:
	var dm := CityLife.dog_mesh()
	var tris := dm.surface_get_array_index_len(0) / 3 if dm.surface_get_array_index_len(0) > 0 else dm.surface_get_array_len(0) / 3
	_expect(tris <= 120, "a dog has %d triangles (want ≤ 120)" % tris)
	var bm := CityLife.bike_mesh()
	var btris := bm.surface_get_array_index_len(0) / 3 if bm.surface_get_array_index_len(0) > 0 else bm.surface_get_array_len(0) / 3
	# Round wheels (models.gd tyre_ring, 31 Dec 2026): 16 boxes a bike instead of two solid squares.
	_expect(btris <= 350, "a bike has %d triangles" % btris)
	# No rider's tyre is one solid plate (31 Dec 2026: black slabs at the riders' feet).
	for mesh: ArrayMesh in [bm, CityLife.scooter_mesh(), Props.pedzik_rider()]:
		var arrays := mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var widest := 0.0
		for t in range(0, idx.size(), 3):
			if colours[idx[t]].is_equal_approx(Models.TYRE):
				widest = maxf(widest, (verts[idx[t + 1]] - verts[idx[t]]).cross(verts[idx[t + 2]] - verts[idx[t]]).length() * 0.5)
		_expect(widest < 0.05, "a rider's tyre has a %.2f m² face: a slab, not a wheel" % widest)
	_expect(dm.get_surface_count() == 1 and bm.get_surface_count() == 1, "a mesh with more than one surface (a draw call each)")
	_summary["tris"] = tris


## 9. Loop jobs-2: the armchair man's rules on synthetic days and a synthetic street.
func _check_armchair_rules() -> void:
	var days := 0
	for d in 600:
		days += int(CityLife.armchair_day(d))
	_expect(days >= 150 and days <= 250, "the armchair man out %d days of 600 (want about 200: 1 in 3)" % days)
	_expect(CityLife.armchair_day(77) == CityLife.armchair_day(77), "armchair_day isn't the same twice")
	# There and back on a 90 m way at 0.9 m/s: 100 s out, 100 s back.
	var a0 := CityLife.armchair_at(0.0, 90.0)
	var a1 := CityLife.armchair_at(50.0, 90.0)
	var a2 := CityLife.armchair_at(150.0, 90.0)
	var a3 := CityLife.armchair_at(200.0, 90.0)
	_expect(is_equal_approx(a0.x, 0.0) and a0.y > 0.0 and is_equal_approx(a1.x, 45.0) and a1.y > 0.0, "the armchair man's way out: %s %s" % [a0, a1])
	_expect(is_equal_approx(a2.x, 45.0) and a2.y < 0.0 and absf(a3.x) < 0.01, "the armchair man's way back: %s %s" % [a2, a3])
	# A straight street 600 m long through the place: the ends ARMCHAIR_HALF each way.
	var pieces := PackedVector2Array()
	for k in 31:
		pieces.append(Vector2(-300.0 + k * 20.0, 5.0))
	var ends := CityLife.armchair_ends(pieces, Vector2(0.0, 0.0))
	_expect(ends.size() == 2 and absf((ends[0] as Vector2).distance_to(ends[1]) - 2.0 * CityLife.ARMCHAIR_HALF) <= 45.0,
			"the armchair man's ends on a straight street: %s" % [ends])
	_expect(CityLife.armchair_ends(pieces, Vector2(0.0, 900.0)).is_empty(), "armchair ends with the street far from the place")
	var cm := Props.carried_armchair()
	var ctris := cm.surface_get_array_len(0) / 3
	_expect(cm.get_surface_count() == 1 and ctris <= 150, "the armchair: %d triangles, %d surfaces" % [ctris, cm.get_surface_count()])
	_summary["armchair"] = "%d of 600 days, %d tris" % [days, ctris]


## A cycle path overhead only rings for a driver stopped on the path's own deck.
func _check_cycle_deck() -> void:
	var life := CityLife.new()
	var map := WalkerMap.new()
	life.map = map
	var idx := CityLife.build_index([{"k": "cycle", "dk": 38, "w": 2.0, "p": [0.0, 5.0, 100.0, 5.0]}], [],
			Vector2.INF, Vector2.INF)
	life._cyc.assign(idx["cyc"])
	life._cyc_grid = idx["cyc_grid"]
	life._cyc_w = idx["cyc_w"]
	life._cyc_dk = idx["cyc_dk"]
	var at := Vector3(50.0, 0.0, 5.0)
	life.t = 100.0
	for i in 8:
		life._bell_tick(at, 0.0, 0.5)
	_expect(life.bells == 0, "cycle bell rang through a bridge deck")
	at.y = 6.0
	for i in 8:
		life._bell_tick(at, 0.0, 0.5)
	_expect(life.bells == 1, "cycle bell did not ring once for a car on the path")
	life.free()
	map.free()


func _check_city(nb: Notebook, data: Dictionary) -> void:
	var dlg := Fakes.Dialogue.new()
	dlg.say_words = ["…", "…"]
	root.add_child(dlg)
	var life: Node3D = CityLife.new()
	life.dialogue = dlg
	life.clock = func() -> Dictionary: return now
	life.calendar = func() -> Dictionary: return cal
	life.focus = func() -> Vector3: return eye
	life.vehicle = func() -> Array: return veh
	life.trend_day_flag = 0
	root.add_child(life)
	life.set_process(false)
	life.setup(nb.places, data)
	var plac: Vector2 = Vector2.INF
	for p: Dictionary in nb.places:
		if str(p["id"]) == "plac_zbawiciela":
			plac = p["at"]
	eye = Vector3(plac.x, 0.0, plac.y)
	# The index is built in a worker thread: wait for it. Not a count of frames: empty ones pass faster than it works.
	var give_up := Time.get_ticks_msec() + 60000
	while life.get("_index_task") >= 0 and Time.get_ticks_msec() < give_up:
		if WorkerThreadPool.is_task_completed(life.get("_index_task")):
			break
		await process_frame
	life._process(0.001)
	_expect(bool(life.get("_ready")), "the index never finished")
	var kolka: Dictionary = life.get("_kolka")
	_expect(not kolka.is_empty() and float(kolka["len"]) > 800.0, "Kolka has no route to Most Poniatowskiego")
	_expect(not (life.get("_docks") as Array).is_empty(), "no Rowerilo dock placed")
	if verbose and not kolka.is_empty():
		var kp: PackedVector2Array = kolka["pts"]
		var line := PackedStringArray()
		for i in range(0, kp.size(), maxi(1, kp.size() / 24)):
			line.append("%.0f,%.0f" % [kp[i].x, kp[i].y])
		print("  Kolka's route (%d points): %s" % [kp.size(), " ".join(line)])
	# 07:30 on a Friday at Plac Zbawiciela: the zone's walkers.
	now = {"hour": 7.5, "weekday": 5}
	for i in 20:
		life.tick(0.5)
	var dogs: Array = life.get("_dogs")
	var n_dogs := dogs.size()
	_expect(dogs.size() == CityLife.dog_count(7.5, true), "walkers at Plac Zbawiciela at 07:30: %d (want %d)" % [dogs.size(), CityLife.dog_count(7.5, true)])
	for d in dogs:
		_expect((d.p2 as Vector2).distance_to(plac) <= CityLife.NEAR_R, "a walker %.0f m from the view" % (d.p2 as Vector2).distance_to(plac))
	_check_horn(life, dlg)
	# The car parked among them: after the movers' steps none overlaps it.
	if not dogs.is_empty():
		var d0: Vector2 = dogs[0].d2
		veh = [Vector3(d0.x, 0.0, d0.y), 0.0, false, 0.0, 0.0]
		var over := 0
		for i in 200:
			life.call("_move", CityLife.MOVE_TICK)
			for m in life.get("_dogs"):
				over += int(CityLife.overlaps_car(m.p2, d0, 0.0)) + int(CityLife.overlaps_car(m.d2, d0, 0.0))
		_expect(over == 0, "walkers overlapped a parked car %d times in 10 s" % over)
		veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	# The tick's cost (20 ticks and 200 moves at the zone's busiest).
	var t0 := Time.get_ticks_usec()
	for i in 20:
		life.tick(0.5)
		for k in 10:
			life.call("_move", CityLife.MOVE_TICK)
	var per_s := (Time.get_ticks_usec() - t0) / 10.0
	# With the driver looking east every rider, courier, scooter and runner is born behind him, and one whose
	# road ends in the picture stays there.
	life.on_screen = func(p: Vector3, _h: float) -> bool: return p.x > eye.x
	var movers := {}
	for list_name: String in ["_riders", "_pedziks", "_kerbers", "_runners", "_scoots"]:
		(life.get(list_name) as Array).clear()
	for i in 12:
		life.tick(0.5)
	for list_name: String in ["_riders", "_pedziks", "_kerbers", "_runners", "_scoots"]:
		for m: CityLife.Mover in life.get(list_name):
			movers[list_name] = int(movers.get(list_name, 0)) + 1
			_expect(m.p2.x <= eye.x, "%s: born in front of the driver" % list_name)
	_expect(movers.has("_riders") and movers.has("_pedziks"), "nobody born out of view: %s" % movers)
	if not (life.get("_riders") as Array).is_empty():
		var ended: CityLife.Mover = life.get("_riders")[0]
		ended.v = 0.0
		life.on_screen = func(_p: Vector3, _h: float) -> bool: return true
		life.tick(0.5)
		_expect(ended in life.get("_riders"), "a rider vanished in front of the driver at his road's end")
	# The afternoon and late shift thin out, then the walkers go home at 01:00.
	now = {"hour": 15.0, "weekday": 5}
	var ftest := func(_p: Vector3, _h: float) -> bool: return false
	life.on_screen = ftest
	for i in 4:
		life.tick(0.5)
	var left: int = (life.get("_dogs") as Array).size()
	_expect(left == CityLife.dog_count(15.0, true), "walkers at 15:00: %d" % left)
	for hour: float in [23.0, 0.5, 1.0]:
		now["hour"] = hour
		life.tick(0.5)
		_expect(dogs.size() == CityLife.dog_count(hour, true), "walkers at hour %.1f: %d" % [hour, dogs.size()])
	# At double density, actual groups consume the shared allocation on both full and moving writes.
	now["hour"] = 7.5
	life.amount = 2.0
	for i in 20:
		life.tick(0.5)
	var dogs_drawn := 0
	var packs := 0
	for d in dogs:
		dogs_drawn += int(CityLife.DOG_GROUP[d.dog_cast])
		packs += int(d.dog_cast == CityLife.PACK)
	for i in 16:
		life._move(CityLife.MOVE_TICK)
	_expect(dogs.size() < dogs_drawn and dogs_drawn <= CityLife.DOG_CAP and packs <= 1 and life._dn <= life._dog_buf.size() / 16,
			"dog allocation: %d dogs, %d professional walkers, %d slots" % [dogs_drawn, packs, life._dn])
	life.amount = 1.0
	# Loop jobs-2: the armchair man on Mokotowska (forced out), the view on him: his guest, the chair.
	var arm: Dictionary = life.get("_arm")
	_expect(not arm.is_empty() and float(arm.get("len", 0.0)) > 150.0, "the armchair man has no way on Mokotowska (%s)" % [arm.get("len", "none")])
	var arm_note := "none"
	if not arm.is_empty():
		var fake := FakeWalkers.new()
		life.add_child(fake)
		life.walkers = fake
		life.armchair_flag = true
		now = {"hour": 11.0, "weekday": 2}
		var pose: Array = life.armchair_pose()
		var ap: Vector3 = pose[0]
		var mok := Vector2.INF
		for p: Dictionary in nb.places:
			if str(p["id"]) == CityLife.ARMCHAIR_PLACE:
				mok = p["at"]
		_expect(mok != Vector2.INF and Vector2(ap.x, ap.z).distance_to(mok) <= CityLife.ARMCHAIR_HALF + 60.0,
				"the armchair man %.0f m from Mokotowska's place" % Vector2(ap.x, ap.z).distance_to(mok))
		eye = ap
		veh = [ap + Vector3(4.0, 0.0, 0.0), 10.0, false, 0.0, 0.0]
		var met0: int = life.met_armchair
		for i in 3:
			life.tick(0.5)
			for k in 4:
				life.call("_move", CityLife.MOVE_TICK)
		var chair: MeshInstance3D = life.get("_chair")
		_expect(chair.visible and chair.global_position.distance_to(life.armchair_pose()[0]) < 0.5, "the chair isn't on the man's head")
		_expect(int(life.get("_shown")) & CityLife.ARM_BIT != 0, "the armchair man isn't among the shown guests")
		_expect(int(life.met_armchair) > met0, "the car beside the armchair man wasn't counted")
		_check_armchair_guest_slots(life, fake)
		_check_film(life, fake)
		# Not his day, not forced: gone.
		life.armchair_flag = false
		var off_day := 0
		while CityLife.armchair_day(off_day):
			off_day += 1
		life.trend_day_flag = off_day
		veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
		for i in 2:
			life.tick(0.5)
		_expect(not bool(life.get("_arm_on")), "the armchair man out on day %d (not his day)" % off_day)
		life.trend_day_flag = 0
		arm_note = "%.0f m" % float(arm["len"])
	_summary["armchair_city"] = arm_note
	_check_boulevard_city(life, dlg)
	_check_boulevard_paving(data)
	# Far from everything (the Vistula's far side, 4 km out): nothing active, nothing drawn.
	eye = Vector3(5000.0, 0.0, 5000.0)
	now = {"hour": 7.5, "weekday": 5}
	for i in 4:
		life.tick(0.5)
	_expect(not bool(life.get("_active")), "city life active far from everything")
	_expect(not (life.get("_chair") as MeshInstance3D).visible, "the chair shown far from the view")
	# F, 2026-11-05: no kerb rider on a road with a cycle path beside it: a path 5 m off and parallel
	# counts, one crossing at right angles or 30 m off does not.
	var idx := CityLife.build_index([{"k": "cycle", "dk": -1, "w": 2.0, "p": [0.0, 5.0, 100.0, 5.0]}], [], Vector2.INF, Vector2.INF)
	_expect(CityLife.cycle_path_near(idx["cyc"], idx["cyc_grid"], Vector2(50.0, 0.0), Vector2.RIGHT, 9.0), "a parallel cycle path 5 m off not found")
	_expect(CityLife.cycle_path_near(idx["cyc"], idx["cyc_grid"], Vector2(50.0, 0.0), Vector2.LEFT, 9.0), "the path beside is direction-blind")
	_expect(not CityLife.cycle_path_near(idx["cyc"], idx["cyc_grid"], Vector2(50.0, 0.0), Vector2.DOWN, 9.0), "a crossing road counted as beside")
	_expect(not CityLife.cycle_path_near(idx["cyc"], idx["cyc_grid"], Vector2(50.0, 30.0), Vector2.RIGHT, 9.0), "a path 25 m off counted as beside")
	# F, 2026-12-10: the boulevards' wide promenade (foot, >= BLVD_SHARED_W) is in both sets, so riders use it;
	# a narrow footway stays walkers' only.
	# Only on the boulevards (a spot of Crowds.BULWARY): a wide footway elsewhere stays walkers' only (audit, #1503).
	var spot: Vector2 = Crowds.BULWARY["chill_bulwary_1"][0]
	var shared := CityLife.build_index([{"k": "foot", "dk": -1, "w": 5.0, "p": [spot.x - 40.0, spot.y, spot.x + 40.0, spot.y]},
			{"k": "foot", "dk": -1, "w": 2.2, "p": [spot.x - 40.0, spot.y + 20.0, spot.x + 40.0, spot.y + 20.0]},
			{"k": "foot", "dk": -1, "w": 5.0, "p": [0.0, 0.0, 80.0, 0.0]}], [], Vector2.INF, Vector2.INF)
	_expect((shared["cyc"] as Array).size() == 1, "the riders' set is not exactly the wide boulevard promenade (a narrow or off-boulevard footway in it?)")
	_expect((shared["foot"] as Array).size() == 3, "the shared promenade dropped out of the walkers' set")
	if not kolka.is_empty():
		_check_kolka_clock(life)
	_summary["city"] = "%d walkers at Plac Zbawiciela 07:30, Kolka %.0f m, dock %d bikes, %.0f µs per game second" % [
			n_dogs, float(kolka.get("len", 0.0)), int((life.get("_docks") as Array)[0]["n"]) if not (life.get("_docks") as Array).is_empty() else 0, per_s]
	life.queue_free()
	dlg.queue_free()


## Each moving guest keeps its full-write slot when the armchair man shares the buffer.
func _check_armchair_guest_slots(life: CityLife, fake: FakeWalkers) -> void:
	var dogs := life._dogs.size()
	var movers := life._dogs + life._runners
	_expect(dogs > 0 and not life._runners.is_empty() and life._arm_slot >= 0, "armchair slot test needs dog walkers, runners and the chair carrier")
	if dogs == 0 or life._runners.is_empty() or life._arm_slot < 0:
		return
	life._write_all(Vector2(eye.x, eye.z), Vector2(veh[0].x, veh[0].z))
	var first := 1 if life._arm_slot == 0 else 0
	var previous: Array[Transform3D] = []
	for i in movers.size():
		previous.append(fake.guest_transform(first + i))
	var full_writes := life.full_writes
	for i in CityLife.OFF_EVERY * 2:
		life.t += CityLife.MOVE_TICK
		life._move(CityLife.MOVE_TICK)
	_expect(life.full_writes == full_writes, "armchair slot test applies incremental updates")
	var moved := [false, false]
	for i in movers.size():
		var m: CityLife.Mover = movers[i]
		var expected := Transform3D(Basis(Vector3.UP, m.yaw) * Basis.from_scale(m.person_scale), m.p3)
		var actual := fake.guest_transform(first + i)
		_expect(actual.is_equal_approx(expected), "incremental guest %d with the armchair man: %s (want %s)" % [i, actual, expected])
		if not previous[i].origin.is_equal_approx(m.p3):
			moved[int(i >= dogs)] = true
	_expect(moved[0] and moved[1], "both dog walkers and runners moved during the incremental steps")
	var arm_pose := life.armchair_pose()
	var arm_transform := Transform3D(Basis(Vector3.UP, arm_pose[1]), arm_pose[0])
	_expect(fake.guest_transform(life._arm_slot).is_equal_approx(arm_transform), "the armchair man keeps his own guest transform")


class FilmHost extends Node3D:
	var life: Node


## --film-riders (videos only): the lone runners leave the walkers' guests for the film's own, where they
## are; everyone else stays a guest; the bikes are drawn once, each where it was.
func _check_film(life: CityLife, fake: FakeWalkers) -> void:
	var host := FilmHost.new()
	host.life = life
	root.add_child(host)
	var film := preload("res://scripts/film_riders.gd").make(host, host)
	film._process(CityLife.MOVE_TICK)  # sets the filter
	film._process(CityLife.MOVE_TICK)
	var dogs := life._dogs.size()
	_expect(film._sets["runner"][3] >= life._runners.size(), "--film-riders draws %d of %d lone runners" % [film._sets["runner"][3], life._runners.size()])
	for i in life._runners.size():
		_expect(fake.guest_transform(dogs + i).basis.x == Vector3.ZERO, "lone runner %d is drawn twice" % i)
		var buf: PackedFloat32Array = film._sets["runner"][2]
		_expect(Vector3(buf[i * 16 + 3], buf[i * 16 + 7], buf[i * 16 + 11]).distance_to(life._runners[i].p3) < 0.5, "film runner %d is not where he runs" % i)
	for i in dogs:
		_expect(fake.guest_transform(i).basis.x != Vector3.ZERO, "--film-riders took dog walker %d" % i)
	_expect(film._sets["city"][3] == (life._bike_mm.visible_instance_count if life._bike_mmi.visible else 0), "--film-riders lost a bike")
	_expect(life._bike_mmi.layers == 0 and life._ped_mmi.layers == 0, "--film-riders draws the box bikes or couriers too")
	if life._ped_mmi.visible:
		var out := 0
		for i in life._ped_mm.visible_instance_count:
			var o := i * 16 + 5
			out += int(film._sets["courier"][2][o] != 0.0) + int(film._sets["courier_poses"][2][o] != 0.0)
		_expect(out == life._ped_mm.visible_instance_count, "--film-riders draws %d of %d couriers" % [out, life._ped_mm.visible_instance_count])
	host.free()
	fake.guest_filter = Callable()
	life._bike_mmi.layers = 1
	life._scoot_mmi.layers = 1
	life._ped_mmi.layers = 1
	life._sc_mm.mesh = CityLife.kukuryznik_mesh()
	life._full = true


## Pace the club on its route, with the same ratio between game hours and real seconds as play.
func _check_kolka_clock(life: CityLife) -> void:
	var wallet := Wallet.new()
	wallet.persistent = false
	life.add_child(wallet)
	var book := EggBook.new()
	book.wallet = wallet
	life.add_child(book)
	book.set_process(false)
	_expect(book.load_eggs(), "the Zając clock test loads eggs.json")
	life.egg_book = book
	life.probe = func() -> Dictionary:
		return {"pos": eye, "hour": now["hour"], "weekday": now["weekday"], "kmh": veh[1], "flying": false}
	var speed := Pacer.num("time", "speed")
	now = {"hour": CityLife.KOLKA_START, "weekday": CityLife.KOLKA_DAY}
	life._process(0.5)
	var cheers := life.zajac_cheers
	for i in range(1, 421):
		var seconds := float(i) * 0.5
		now["hour"] = CityLife.KOLKA_START + seconds * speed / 3600.0
		var lead := seconds * CityLife.KOLKA_V
		var pose := life._kolka_at(lead)
		var along: Vector2 = pose[1]
		var side := Vector3(along.y, 0.0, -along.x) * 10.0
		eye = (pose[0] as Vector3) + side
		veh = [eye, CityLife.KOLKA_V * 3.6, false, 0.0, 0.0]
		life._process(0.5)
		if i == 20:
			var centre := life._kolka_centre()
			var want := Vector2(pose[0].x, pose[0].z)
			_expect(centre.distance_to(want) < 0.1, "Kolka advances 30 m in 10 real seconds on the game clock")
	_expect(life.zajac_cheers == cheers + 1, "pacing Kolka for 600 m triggers Zając with the normal game clock")
	_expect(book.is_found("e29") and wallet.respect == 40, "pacing Kolka for 600 m banks E29 and 40 respect on the game clock")


## Kładka Abakanowicz (scripts/kladka_life.gd, F 2026-11-20): from the map's stamp, the walkers and riders
## on the walk (within its half width, the riders EDGE m in), up from 6:00 to 1:00 and more in the evening,
## a cyclist among the riders, no more than the scooters' MultiMesh holds; the `kladka` words.
func _check_kladka_rules(data: Dictionary) -> void:
	Kladka.setup(data.get("kladka", {}))
	if Kladka.centre() == Vector2.INF:
		problems.append("kladka life: no footbridge in the map")
		return
	var eve := Kladka.walker_figures(500.0, 20.0)
	var noon := Kladka.walker_figures(500.0, 12.0)
	_expect(eve.size() >= 12 and noon.size() >= 8 and Kladka.walker_figures(500.0, 3.0).is_empty(),
			"kladka life: walkers %d at 20:00, %d at noon" % [eve.size(), noon.size()])
	var riders := Kladka.rider_figures(300.0, 20.0)
	var cyc := 0
	for r: Array in riders:
		cyc += int(int(r[2]) == CityLife.CYCLIST)
	_expect(riders.size() <= CityLife.SCOOT_CAP and cyc >= 2, "kladka life: %d riders (%d cyclists)" % [riders.size(), cyc])
	var half := float(data["kladka"]["half"])
	for tt in [0.0, 41.0, 333.0, 1777.0]:
		for f: Array in Kladka.walker_figures(tt, 20.0) + Kladka.walker_figures(tt, 12.0) + Kladka.rider_figures(tt, 20.0):
			var p: Vector2 = f[0]
			var off := INF
			for s in range(0, int(Kladka.total()) + 1, 2):
				off = minf(off, p.distance_to(Kladka.at(float(s), 0.0)))
			_expect(off <= half - 0.1, "kladka life: a figure %.1f m off the line at t %.0f" % [off, tt])
	_expect(Kladka.near(Kladka.centre(), 20.0) and not Kladka.near(Kladka.centre() + Vector2(400, 0), 20.0)
			and not Kladka.near(Kladka.centre(), 3.0), "kladka life: near and its hours")
	_expect(Kladka.centre().distance_to(Blvd.C) > Kladka.NEAR_R + Blvd.NEAR_R, "kladka life: its view range meets the steps' (one at a time)")
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var lines: Array = words.get("kladka", [])
	_expect(lines.size() >= 10, "kladka: %d lines" % lines.size())
	for l: Array in lines:
		_expect(str(l[0]).length() <= 70 and str(l[1]) != "", "kladka: a line over 70 characters or without English: %s" % str(l[0]))
	_summary["kladka"] = "%d walkers at 20:00, %d riders (%d cyclists), %d lines" % [eve.size(), riders.size(), cyc, lines.size()]


## Jarmark Warszawski's strollers (scripts/jarmark_life.gd): how many by the market's hours, nobody
## outside 11:00-22:00, every figure on its aisle (within its half width of the line), its view range
## clear of the steps' and the footbridge's (one place at a time on the same guest slots).
func _check_jarmark_rules() -> void:
	var eve := Jarmark.walker_figures(500.0, 19.0)
	var noon := Jarmark.walker_figures(500.0, 12.0)
	_expect(eve.size() >= 35 and eve.size() < 64 and noon.size() >= 12 and noon.size() < eve.size()
			and Jarmark.walker_figures(500.0, 23.0).is_empty() and Jarmark.walker_figures(500.0, 9.0).is_empty(),
			"jarmark life: strollers %d at 19:00, %d at noon" % [eve.size(), noon.size()])
	var a := Jarmark.Shared.JM_AXIS.normalized()
	var b := Vector2(-a.y, a.x)
	var o := Jarmark.Shared.JM_O
	for tt in [0.0, 41.0, 333.0, 1777.0]:
		for f: Array in Jarmark.walker_figures(tt, 19.0):
			var q: Vector2 = (f[0] as Vector2) - o
			var uv := Vector2(q.dot(a), q.dot(b))
			var off := INF
			for ai: Array in Jarmark.AISLES:
				var p0 := Vector2(float(ai[0]), float(ai[1]))
				var p1 := Vector2(float(ai[2]), float(ai[3]))
				var cl := Geometry2D.get_closest_point_to_segment(uv, p0, p1)
				off = minf(off, uv.distance_to(cl) - float(ai[4]))
			_expect(off <= 0.6, "jarmark life: a stroller %.1f m off its aisle at t %.0f" % [off, tt])
	var c := Jarmark.centre()
	_expect(Jarmark.near(c, 19.0) and not Jarmark.near(c + Vector2(400, 0), 19.0) and not Jarmark.near(c, 23.0),
			"jarmark life: near and its hours")
	_expect(c.distance_to(Blvd.C) > Jarmark.NEAR_R + Blvd.NEAR_R, "jarmark life: its view range meets the steps'")
	_summary["jarmark"] = "%d at 19:00, %d at noon" % [eve.size(), noon.size()]

## Schodki nad Wisłą Phase B (scripts/boulevard_life.gd): the patrol's hours, pairs and its poses along a
## whole cycle (the ends, the speed, the pauses of 5-10 s facing the water), the walkers' and riders'
## hours and lanes, the words (`policja_bulwar`: PL ≤ 70 characters, an English line each) and the
## scooter mesh's budget.
func _check_boulevard_rules() -> void:
	_expect(Blvd.patrol_kind(20.0) == "policja" and Blvd.patrol_kind(1.5) == "policja" and Blvd.patrol_kind(12.0) == "straz"
			and Blvd.patrol_kind(3.0) == "" and Blvd.patrol_kind(8.0) == "", "the patrol's hours")
	_expect(Blvd.patrol_pairs(20.0, 5) == 2 and Blvd.patrol_pairs(21.0, 6) == 2 and Blvd.patrol_pairs(1.0, 7) == 2
			and Blvd.patrol_pairs(20.0, 2) == 1 and Blvd.patrol_pairs(12.0, 6) == 1 and Blvd.patrol_pairs(1.0, 6) == 2 and Blvd.patrol_pairs(1.0, 3) == 1
			and Blvd.patrol_pairs(4.0, 6) == 0, "the patrol's pairs: two on Friday and Saturday evenings only")
	var cycle := Blvd.cycle_time()
	var last_u := INF
	var pauses: Array[float] = []
	var run := 0.0
	var min_u := INF
	var max_u := -INF
	var max_v := 0.0
	var dt := 0.25
	var tt := 0.0
	while tt < cycle:
		var pose := Blvd.patrol_pose(tt, 0.0)
		var u: float = pose["u"]
		min_u = minf(min_u, u)
		max_u = maxf(max_u, u)
		if bool(pose["paused"]):
			run += dt
			_expect((pose["face"] as Vector2).is_equal_approx(Blvd.N), "an officer paused facing away from the water")
		else:
			if run > 0.0:
				pauses.append(run)
				run = 0.0
			if last_u != INF:
				max_v = maxf(max_v, absf(u - last_u) / dt)
		last_u = u
		tt += dt
	_expect(min_u >= Blvd.PATROL_U.x - 0.01 and max_u <= Blvd.PATROL_U.y + 0.01 and max_u - min_u > 225.0,
			"the patrol's reach %.0f .. %.0f" % [min_u, max_u])
	_expect(max_v <= 1.3 and max_v >= 1.1, "the patrol's walking speed %.2f m/s (want 1.1-1.3)" % max_v)
	_expect(pauses.size() == 2 * Blvd.PATROL_STOPS.size(), "%d pauses a cycle (want %d)" % [pauses.size(), 2 * Blvd.PATROL_STOPS.size()])
	for p in pauses:
		_expect((p >= 5.0 - dt and p <= 10.0 + dt) or absf(p - Blvd.FINE_PAUSE) <= 1.0, "a pause of %.1f s (want 5-10, or the fine stop's %.0f)" % [p, Blvd.FINE_PAUSE])
	# The mandat: out 4.5 m at the patrol's pace, 10 s writing, back; one officer only.
	_expect(is_zero_approx(Blvd.fine_offset(-1.0)) and absf(Blvd.fine_offset(8.0) - Blvd.FINE_WALK) < 0.01
			and Blvd.fine_offset(Blvd.FINE_WALK / Blvd.PATROL_SPEED * 0.5) < Blvd.FINE_WALK and Blvd.fine_offset(23.0) < 0.5
			and Blvd.fine_writing(8.0) and not Blvd.fine_writing(1.0) and not Blvd.fine_writing(18.0), "the fine's walk")
	var fine_n := 0
	var seen_write := 0.0
	tt = 0.0
	while tt < cycle:
		var fp := Blvd.patrol_pose(tt, 0.0)
		if float(fp["fine_t"]) >= 0.0 and Blvd.fine_writing(float(fp["fine_t"])):
			seen_write += dt
		tt += dt
	_expect(absf(seen_write - 2.0 * Blvd.FINE_WRITE) <= 2.0, "%.1f s of writing a cycle (want %.0f)" % [seen_write, 2.0 * Blvd.FINE_WRITE])
	var fw := Blvd.patrol_figures(100.0, "policja", 1)
	var fw0 := Blvd.patrol_figures(10.0, "policja", 1)
	_expect(fw["figs"].size() == 2 and fw["figs"][0][0] != fw0["figs"][0][0], "the fining officer's figure")
	fine_n += 1
	# The pair, the dog, the uniforms.
	var night: Dictionary = Blvd.patrol_figures(100.0, "policja", 2)
	var day: Dictionary = Blvd.patrol_figures(100.0, "straz", 1)
	_expect((night["figs"] as Array).size() == 4 and not (night["dog"] as Array).is_empty(), "a night patrol of two pairs with a dog")
	_expect((day["figs"] as Array).size() == 2 and (day["dog"] as Array).is_empty(), "a Straż Miejska pair, no dog")
	_expect((night["figs"][0][2] as Color) == Blvd.POLICE_SHIRT and (day["figs"][0][2] as Color) == Blvd.GUARD_SHIRT, "the uniforms")
	for f: Array in night["figs"]:
		var v := ((f[0] as Vector2) - Blvd.C).dot(Blvd.N)
		_expect(v < -3.5 and v > -17.0, "an officer at v %.1f (the upper promenade is -8 .. -20)" % v)
	# The walkers: evening, day, the small hours; every figure on the promenade's v.
	var eve := Blvd.walker_figures(500.0, 20.0)
	var noon := Blvd.walker_figures(500.0, 12.0)
	var late := Blvd.walker_figures(500.0, 3.0)
	_expect(eve.size() >= 14 and eve.size() <= 20 and noon.size() >= 8 and noon.size() <= 14 and late.is_empty(),
			"walkers %d at 20:00, %d at noon, %d at 03:00" % [eve.size(), noon.size(), late.size()])
	var n_child := 0
	for f: Array in noon:
		n_child += int((f[4] as Vector3).x < 0.9)
	_expect(n_child == 1, "a family by day has one child (%d)" % n_child)
	for tt2 in [0.0, 37.0, 411.0, 1203.0]:
		for f: Array in Blvd.walker_figures(tt2, 20.0) + Blvd.walker_figures(tt2, 12.0):
			var d := (f[0] as Vector2) - Blvd.C
			_expect(absf(d.dot(Blvd.A)) < 125.0 and d.dot(Blvd.N) > -22.0 and d.dot(Blvd.N) < 13.0, "a walker off the promenade at t %.0f" % tt2)
	# The riders: four scooters and two rollerbladers, by day and evening only.
	var riders := Blvd.rider_figures(300.0, 15.0)
	var scoots := 0
	for r: Array in riders:
		scoots += int(r[2] == 0)
	_expect(riders.size() == 6 and scoots == 4 and Blvd.rider_figures(300.0, 23.0).is_empty(), "riders %d (%d scooters)" % [riders.size(), scoots])
	_expect(riders.size() <= CityLife.SCOOT_CAP, "more riders than the scooters' MultiMesh holds")
	# The skaters at Pomnik Kościuszkowców: four by day, none at night, all on the plaza west of the
	# monument (never in its plinth), and room for them beside the riders in the one MultiMesh.
	var skaters := CityLife.skater_figures(300.0, 15.0)
	_expect(skaters.size() == CityLife.SKATERS.size() and CityLife.skater_figures(300.0, 23.5).is_empty(), "skaters %d by day" % skaters.size())
	_expect(riders.size() + skaters.size() <= CityLife.SCOOT_CAP, "more riders and skaters than the scooters' MultiMesh holds")
	for st in 120:
		for f: Array in CityLife.skater_figures(st * 0.5, 15.0):
			var d := (f[0] as Vector2) - CityLife.SKATE_C
			var su := d.dot(CityLife.SKATE_A)
			_expect(su > 7.0 and su < 45.0 and absf(d.dot(Vector2(-CityLife.SKATE_A.y, CityLife.SKATE_A.x))) < 10.0 or su >= 1.5 and su < 45.0 and absf(float(f[4])) < 1.0, "a skater off the plaza at t %.1f" % (st * 0.5))
			_expect(float(f[4]) >= 0.0 and float(f[4]) < 0.8 and int(f[2]) == CityLife.SKATER, "a skater's lift %.2f or shape" % float(f[4]))
	# The Christmas rink's skaters (old_town_xmas.gd rynek_swieta): all on the ice ring round the
	# Syrenka (6..14.2 m from the fountain), never out of RINK_HOURS, the bladers' shape, standing on
	# the ice's height; and room for them in the one MultiMesh beside the boulevard riders and the
	# Kościuszkowców skaters (they are appended last, so a short cap would drop them first).
	var flat := func(_q: Vector2) -> float: return 0.0
	_expect(CityLife.rink_figures(300.0, 15.0, 0.14, flat).size() == CityLife.RINK_SKATERS.size(), "rink skaters by day")
	_expect(CityLife.rink_figures(300.0, 5.0, 0.14, flat).is_empty(), "rink skaters out of RINK_HOURS")
	for st in 160:
		for f: Array in CityLife.rink_figures(st * 0.75, 18.0, 0.14, flat):
			var rd := ((f[0] as Vector2) - CityLife.RINK_C).length()
			_expect(rd >= 6.0 - 0.01 and rd <= 14.2 + 0.01, "a rink skater off the ice (%.2f m) at t %.1f" % [rd, st * 0.75])
			_expect(int(f[2]) == CityLife.BLADER and absf(float(f[4]) - 0.14) < 0.001, "a rink skater's shape or lift")
	_expect(riders.size() + skaters.size() + CityLife.RINK_SKATERS.size() <= CityLife.SCOOT_CAP, "riders, skaters and rink skaters overflow the scooters' MultiMesh")
	# The words.
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var lines: Array = words.get("policja_bulwar", [])
	var tags := {}
	for l: Array in lines:
		_expect(str(l[0]).length() <= 70 and str(l[1]) != "", "policja_bulwar: a line over 70 characters or without English: %s" % str(l[0]))
		var tag := str((l[2] as Dictionary).get("only", "")) if l.size() > 2 else ""
		tags[tag] = int(tags.get(tag, 0)) + 1
	_expect(int(tags.get("", 0)) >= 3 and int(tags.get("steps", 0)) >= 2 and int(tags.get("straz", 0)) >= 2, "policja_bulwar lines by tag: %s" % str(tags))
	var mand: Array = words.get("mandat_bulwar", [])
	_expect(mand.size() >= 6, "mandat_bulwar has %d lines (want 6-8)" % mand.size())
	for l: Array in mand:
		_expect(str(l[0]).length() <= 70 and str(l[1]) != "", "mandat_bulwar: a line over 70 characters or without English: %s" % str(l[0]))
	# The scooter mesh.
	var sm := CityLife.scooter_mesh()
	var tris := sm.surface_get_array_index_len(0) / 3 if sm.surface_get_array_index_len(0) > 0 else sm.surface_get_array_len(0) / 3
	_expect(tris > 0 and tris <= 600, "the scooter mesh has %d triangles (budget 600)" % tris)
	_summary["blvd_rules"] = "%d s cycle, %d pauses, %.2f m/s, %d scooter tris" % [int(cycle), pauses.size(), max_v, tris]


## The steps' life on the real city: the view at the steps at 20:00 on a Friday gets the patrol (two
## pairs and a dog), the walkers and the scooters; they move between steps; a view beside an officer
## hears a line; by day a Straż Miejska pair; at 03:00 and from far away nothing.
func _check_boulevard_city(life: Node3D, dlg: Node) -> void:
	var fake := FakeWalkers.new()
	root.add_child(fake)
	life.walkers = fake
	eye = Vector3(Blvd.C.x, 0.0, Blvd.C.y)
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	now = {"hour": 20.0, "weekday": 5}
	for i in 6:
		life.tick(0.5)
	life.call("_move", CityLife.MOVE_TICK)
	_expect(int(life.get("_shown")) & CityLife.BLVD_BIT != 0, "the steps' life isn't shown at 20:00 at the steps")
	var slot: int = life.get("_blvd_slot")
	_expect(slot >= 0 and int(life.get("_blvd_dog")) >= 0, "the steps' people (slot %d) or the police dog have no slot" % slot)
	var scoots: MultiMesh = (life.get("_scoot_mm") as MultiMesh)
	_expect(scoots.visible_instance_count == 6, "%d scooters and rollerbladers drawn (want 6)" % scoots.visible_instance_count)
	var g0: PackedFloat32Array = (life.get("_gbuf") as PackedFloat32Array).slice(maxi(slot, 0) * 16, maxi(slot, 0) * 16 + 16)
	var s0: PackedFloat32Array = (life.get("_scoot_buf") as PackedFloat32Array).slice(0, 16)
	for i in 30:
		life.set("t", float(life.get("t")) + CityLife.MOVE_TICK)
		life.call("_move", CityLife.MOVE_TICK)
	var g1: PackedFloat32Array = (life.get("_gbuf") as PackedFloat32Array).slice(maxi(slot, 0) * 16, maxi(slot, 0) * 16 + 16)
	var s1: PackedFloat32Array = (life.get("_scoot_buf") as PackedFloat32Array).slice(0, 16)
	# The cost: 150 moves (10 s) at the steps at 20:00, the steps' life on, against the same at 03:00 (off).
	var us_on := Time.get_ticks_usec()
	for i in 150:
		life.set("t", float(life.get("t")) + CityLife.MOVE_TICK)
		life.call("_move", CityLife.MOVE_TICK)
	us_on = Time.get_ticks_usec() - us_on
	_expect(us_on / 150 < 1500, "a move at the steps costs %d µs (budget 1500)" % (us_on / 150))
	_expect(g0 != g1, "the first officer didn't move in 2 s")
	_expect(s0 != s1, "the first scooter didn't move in 2 s")
	var n_guests := 0
	for i in Pedestrians.GUESTS:
		if (life.get("_gbuf") as PackedFloat32Array)[i * 16 + 3] != 0.0:
			n_guests += 1
	var want := 4 + Blvd.walker_figures(0.0, 20.0).size()
	_expect(n_guests >= want, "%d guests written, at least %d at the steps" % [n_guests, want])
	# A line: the view beside the first officer.
	var pose := Blvd.patrol_figures(float(life.get("t")), "policja", 2)
	var q: Vector2 = (pose["figs"] as Array)[0][0]
	eye = Vector3(q.x, 0.0, q.y)
	var lines0: int = dlg.count("policja_bulwar", "") + dlg.count("policja_bulwar", "steps")
	life.set("blvd_lines", 0)
	life.set("_blvd_line_t", 0.0)
	life.tick(0.5)
	var said: int = dlg.count("policja_bulwar", "") + dlg.count("policja_bulwar", "steps") - lines0
	_expect(said == 1 and int(life.get("blvd_lines")) == 1, "a view beside an officer: %d lines (want 1)" % said)
	life.tick(0.5)
	_expect(int(life.get("blvd_lines")) == 1, "a second line within the gap")
	# The mandat: the first officer at the fine stop, writing: one caption, once.
	life.set("blvd_t0", 100.0 - float(life.get("t")))
	var fpose := Blvd.patrol_pose(100.0, 0.0)
	_expect(Blvd.fine_writing(float(fpose["fine_t"])), "the test's clock isn't at the fine (fine_t %.1f)" % float(fpose["fine_t"]))
	var fq: Vector2 = (Blvd.patrol_figures(100.0, "policja", 2)["figs"] as Array)[0][0]
	eye = Vector3(fq.x, 0.0, fq.y)
	var fines0: int = dlg.count("mandat_bulwar", "")
	life.tick(0.5)
	life.tick(0.5)
	_expect(dlg.count("mandat_bulwar", "") - fines0 == 1 and int(life.get("blvd_fines")) == 1, "the mandat caption said %d times (want 1)" % (dlg.count("mandat_bulwar", "") - fines0))
	life.set("blvd_t0", 0.0)
	# By day: Straż Miejska, one pair, no dog.
	now = {"hour": 12.0, "weekday": 3}
	for i in 4:
		life.tick(0.5)
	life.call("_move", CityLife.MOVE_TICK)
	_expect(int(life.get("_blvd_dog")) < 0 and ((life.call("_blvd_pose") as Dictionary)["figs"] as Array).size() == 2,
			"the day patrol isn't a pair without a dog")
	# The small hours and far away: nothing of it.
	now = {"hour": 3.0, "weekday": 3}
	for i in 4:
		life.tick(0.5)
	_expect(int(life.get("_shown_now")) & CityLife.BLVD_BIT == 0, "the steps' life at 03:00")
	now = {"hour": 20.0, "weekday": 5}
	eye = Vector3(Blvd.C.x + 600.0, 0.0, Blvd.C.y)
	for i in 4:
		life.tick(0.5)
	_expect(int(life.get("_shown_now")) & CityLife.BLVD_BIT == 0, "the steps' life 600 m away")
	_summary["blvd"] = "%s; %d guests at the steps, 6 riders, a line said, a day pair without a dog; a move at the steps %d µs" % [
			_summary.get("blvd_rules", "?"), n_guests, us_on / 150]
	eye = Vector3.ZERO
	life.walkers = null
	fake.queue_free()


## F's rule (2026-11-19): everything on the promenade stands and walks on paving. Samples the patrol's
## route (both pairs and the fining officer's walk), the walkers' and riders' lanes, the lower quay's path,
## the queues and the food places' hatches every 2 m / by position, and asserts each lies on a footway
## ribbon or a plaza, or within 1.5 m of one, and never on a cycle path alone.
func _check_boulevard_paving(data: Dictionary) -> void:
	var foot: Array = []
	var cycle: Array = []
	for p: Dictionary in data["paths"]:
		var q: Array = p["p"]
		if (p["k"] != "foot" and p["k"] != "cycle") or q.size() < 4:
			continue
		var pts := PackedVector2Array()
		for i in range(0, q.size() - 1, 2):
			pts.append(Vector2(float(q[i]), float(q[i + 1])))
		var b := Rect2(pts[0], Vector2.ZERO)
		for pt in pts:
			b = b.expand(pt)
		if b.grow(60.0).has_point(Blvd.C):
			(foot if p["k"] == "foot" else cycle).append([pts, float(p.get("w", 2.0)) * 0.5])
	var plazas: Array = []
	for a: Dictionary in data["areas"]:
		if a["k"] == "plaza":
			var q: Array = a["p"]
			var pts := PackedVector2Array()
			for i in range(0, q.size() - 1, 2):
				pts.append(Vector2(float(q[i]), float(q[i + 1])))
			if pts.size() >= 3 and Rect2(pts[0], Vector2.ZERO).grow(300.0).has_point(Blvd.C):
				plazas.append(pts)
	var bad := 0
	var worst := 0.0
	var n := 0
	var spots: Array[Vector2] = []
	var u := Blvd.PATROL_U.x
	while u <= Blvd.PATROL_U.y:
		for off in [0.0, -1.2]:
			var c := Blvd.on_route(u, off)
			var side := Blvd.line_dir(Blvd.ROUTE, u, 1.0)
			side = Vector2(-side.y, side.x)
			spots.append(c + side * Blvd.PAIR_GAP)
			spots.append(c - side * Blvd.PAIR_GAP)
		u += 2.0
	# The fining officer's stop: at the stop's u, out FINE_WALK m (the steps' top edge).
	for stop in Blvd.PATROL_STOPS:
		if stop.y == Blvd.FINE_PAUSE:
			spots.append(Blvd.on_route(stop.x, 0.0) + Blvd.N * Blvd.FINE_WALK)
	var lu := -118.0
	while lu <= 125.0:
		for lane in [-1.0, 0.0, 0.9]:
			spots.append(Blvd.on_route(lu, lane))
		lu += 2.0
	lu = -5.0
	while lu <= 89.0:
		spots.append(Blvd.at(lu, Blvd.line_v(Blvd.LOWER, lu)))
		lu += 2.0
	for q: Array in Blvd.STANDERS:
		spots.append(Blvd.at(float(q[1]), float(q[2])))
	for at_uv: Vector2 in [Vector2(92.0, -19.2), Vector2(104.0, -19.0)]:
		spots.append(Blvd.at(at_uv.x, at_uv.y))
	for p: Vector2 in spots:
		n += 1
		var gap := INF
		for pl: PackedVector2Array in plazas:
			if Geometry2D.is_point_in_polygon(p, pl):
				gap = 0.0
		if gap > 0.0:
			for f: Array in foot:
				var pts: PackedVector2Array = f[0]
				for i in pts.size() - 1:
					gap = minf(gap, Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) - float(f[1]))
		if gap > 1.5:
			bad += 1
			if verbose:
				var dd := p - Blvd.C
				print("  off paving %.1f m at u %.0f v %.1f" % [gap, dd.dot(Blvd.A), dd.dot(Blvd.N)])
		worst = maxf(worst, gap if gap < INF else 99.0)
	_expect(bad == 0, "%d of %d promenade samples are over 1.5 m from paving (worst %.1f m)" % [bad, n, worst])
	_summary["blvd_paving"] = "%d samples on paving (worst %.1f m off)" % [n, worst]



## A people-only view of a mixed bike batch respects instance caps, scale and render range.
func _check_rider_census() -> void:
	var bike := MultiMeshInstance3D.new()
	root.add_child(bike)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 4
	mm.visible_instance_count = 3
	bike.multimesh = mm
	var buf := PackedFloat32Array()
	buf.resize(4 * 16)
	CityLife.put(buf, 0, Vector3.RIGHT, 0.0, Vector3.ONE, Color.WHITE, CityLife.COMMUTER)
	CityLife.put(buf, 1, Vector3.UP, 0.0, Vector3.ONE, Color.WHITE, CityLife.PARKED)
	CityLife.put(buf, 2, Vector3.BACK, 0.0, Vector3.ZERO, Color.WHITE, CityLife.COMMUTER)
	CityLife.put(buf, 3, Vector3.FORWARD, 0.0, Vector3.ONE, Color.WHITE, CityLife.COMMUTER)
	var seen := Exposure.exposure_points(bike, buf, Vector3.ZERO, 0, -1, CityLife.PARKED)
	_expect(seen == PackedVector3Array([Vector3.RIGHT]), "census includes the rider and excludes empty and parked slots")
	bike.visibility_range_end = 10.0
	_expect(Exposure.exposure_points(bike, buf, Vector3(50, 0, 0)).is_empty(), "census excludes a batch outside its draw range")
	bike.free()


## Fabryka Norblina (scripts/norblin_life.gd, F 2026-12-22): a car's width down the lane stays free of
## tables, pots and seated guests; nothing and nobody of the lane is inside a house; the strollers walk
## clear of the tables and fit the guest slots.
func _check_norblin_rules(data: Dictionary) -> void:
	var houses: Array[PackedVector2Array] = []
	for b: Dictionary in data["buildings"]:
		var q := PackedVector2Array()
		var flat: Array = b["p"]
		for i in range(0, flat.size() - 1, 2):
			q.append(Vector2(flat[i], flat[i + 1]))
		if q.size() >= 3 and q[0].distance_to(Norblin.centre()) < 250.0:
			houses.append(q)
	_expect(houses.size() >= 8, "norblin life: only %d houses round the lane" % houses.size())
	# OpenStreetMap's two office blocks have courts that are roof gardens: the model closes them.
	var works: GDScript = load("res://scripts/landmarks/norblin.gd")
	var parts: Dictionary = works.get_script_constant_map()
	for name: String in ["NB_PLATER_BASE", "NB_GALWAN_BASE"]:
		var q := PackedVector2Array()
		for p: Vector2 in parts[name]:
			q.append(Norblin.at(p.x, p.y))
		houses.append(q)
	var trees := PackedVector2Array()
	var flat3: Array = data["trees3d"]  # x, z, height, x, z, height ...
	for i in range(0, flat3.size() - 2, 3):
		var tr := Vector2(flat3[i], flat3[i + 1])
		if tr.distance_to(Norblin.centre()) < 120.0:
			trees.append(tr)
	_expect(not trees.is_empty(), "norblin life: no trees of the lane in the map")
	var things: Array = []  # [what, u, v, half size]
	for id: String in Norblin.VENUES:
		var ven: Dictionary = Norblin.VENUES[id]
		for t: Array in ven["tables"]:
			things.append(["%s table" % id, t[1], t[2], 0.45])
			for s: Array in Norblin.seats_of(t):
				things.append(["%s seat" % id, s[0], s[1], 0.25])
		for s: Array in (ven["standing"] as Array) + (ven["staff"] as Array):
			things.append(["%s person" % id, s[0], s[1], 0.25])
	for p: Array in NorblinLane.POTS:
		things.append(["pot", p[0], p[1], 0.4])
	for h: Array in NorblinLane.HEATERS:
		things.append(["heater", h[0], h[1], 0.25])
	for th: Array in things:
		var u := float(th[1])
		var v := float(th[2])
		if u < 105.0:
			_expect(absf(v) - float(th[3]) >= Norblin.CLEAR, "norblin life: %s at (%.1f, %.1f) stands in the way through" % [th[0], u, v])
		for q in houses:
			_expect(not Geometry2D.is_point_in_polygon(Norblin.at(u, v), q), "norblin life: %s at (%.1f, %.1f) is inside a house" % [th[0], u, v])
		for tr in trees:
			_expect(tr.distance_to(Norblin.at(u, v)) > float(th[3]) + 0.25, "norblin life: %s at (%.1f, %.1f) stands in a tree" % [th[0], u, v])
	# the light map's pools (tools/bake_lights.py, garden_lights.json) belong to the lane: in the open, by its things
	var lights: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/garden_lights.json"))
	for l: Array in lights["norblin"]:
		var at_l := Vector2(l[0], l[1])
		var near_d := INF
		for th: Array in things:
			near_d = minf(near_d, at_l.distance_to(Norblin.at(float(th[1]), float(th[2]))))
		_expect(near_d < 9.0, "norblin life: a light pool at %s with nothing of the lane near it" % at_l)
		for q in houses:
			_expect(not Geometry2D.is_point_in_polygon(at_l, q), "norblin life: a light pool at %s is inside a house" % at_l)
	# the machines, the trailer, the stage ... : the lane's own solid boxes, as the place builds them
	var lane := NorblinLane.new()
	lane.map = Fakes.FlatMap.new()
	lane.build()
	var boxes: Array = []
	for cs: CollisionShape3D in lane.get_node("NorblinSolids").get_children():
		boxes.append([cs.transform.affine_inverse(), ((cs.shape as BoxShape3D).size * 0.5)])
	lane.map.free()
	lane.free()
	_expect(boxes.size() >= 25, "norblin life: only %d solid boxes in the lane" % boxes.size())
	var eve := Norblin.walker_figures(100.0, 20.0)
	_expect(eve.size() == Norblin.walker_count(20.0), "norblin life: walker_count says %d of %d" % [Norblin.walker_count(20.0), eve.size()])
	_expect(eve.size() >= 24 and eve.size() <= 48, "norblin life: %d strollers in the evening (24 to 48, the guest slots)" % eve.size())
	_expect(Norblin.walker_figures(100.0, 4.0).is_empty() and Norblin.walker_figures(100.0, 9.0).size() < eve.size(), "norblin life: the strollers' hours")
	for k in 400:
		for f: Array in Norblin.walker_figures(k * 7.3, 20.0):
			var at: Vector2 = f[0]
			for q in houses:
				_expect(not Geometry2D.is_point_in_polygon(at, q), "norblin life: a stroller walks through a house at %s, t %.0f" % [at, k * 7.3])
			for b: Array in boxes:
				var l: Vector3 = (b[0] as Transform3D) * Vector3(at.x, 0.5, at.y)
				var half: Vector3 = b[1]
				_expect(absf(l.x) > half.x + 0.2 or absf(l.z) > half.z + 0.2, "norblin life: a stroller walks into a solid thing at %s" % at)
			for tr in trees:
				_expect(tr.distance_to(at) > 0.4, "norblin life: a stroller walks through the tree at %s" % tr)
			for th: Array in things:
				var d := at.distance_to(Norblin.at(float(th[1]), float(th[2])))
				_expect(d > float(th[3]), "norblin life: a stroller walks through the %s at (%.1f, %.1f)" % [th[0], th[1], th[2]])
	_expect(Norblin.near(Norblin.centre(), 20.0) and not Norblin.near(Norblin.centre() + Vector2(400, 0), 20.0), "norblin life: near")
	_summary["norblin"] = "%d in the evening" % eve.size()
