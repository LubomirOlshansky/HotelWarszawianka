extends SceneTree
## Packs (docs/design/packs.md): scripts/packs.gd's rules, routes and drawing, and city_life.gd's big
## guys with tiny dogs, headless, from the committed map data (map/centrum.json: the footways and
## cycle paths) and data/dialogue.json:
##   1. the hours: each club's windows on synthetic clocks (the Day look's Friday 14:00 has two
##      running clubs, a cycling pack and a rave out; the Night look's 01:30 nothing), the raves'
##      cafés (one a weekday, two different ones at a weekend) and sizes, --packs-now;
##   2. the formation (rows of three and two) and the loop's head wrapping;
##   3. build_loop on a synthetic grid (out and back: the loop ends where it starts);
##   4. the real map: every club finds a loop of 600 m or more, a cycling pack mostly on cycle paths;
##   5. the meshes' budgets (the roadie family ≤ 200 triangles a shape, the booth ≤ 6,000 vertices);
##   6. the lines: the groups and their tags, ≤ 70 characters in Polish, no real brand
##      (data/brand_denylist.json), the parody gear names used;
##   7. a node on the real map with --packs-now: the packs drawn near the view (as many figures as
##      the clubs near, none far), the booths only near, the moves' cost;
##   8. roadside encounters: camera, road level, routing and performance start guards;
##   9. the big guys: their scales, a slow car hears the `tiny` line once per 40 s.
## Prints "check_packs: OK (...)" or the problems (exit 1).
##   godot --headless --path game --quit-after 20000 --script res://tools/check_packs.gd -- --nosave [--verbose]

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const Traffic := preload("res://scripts/traffic.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const FigureDetail := preload("res://scripts/figure_detail.gd")
const Tiers := preload("res://scripts/tiers.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const BenchFolk := preload("res://scripts/bench_folk.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const Packs := preload("res://scripts/packs.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Fakes := preload("res://tools/fakes.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const CityNow := preload("res://scripts/city_now.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Fotka := preload("res://scripts/fotka.gd")


var problems: Array[String] = []
var verbose := false
var now := {"hour": 14.0, "weekday": 5}
var eye := Vector3.ZERO


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_hours(digest)
	_check_formation()
	_check_grid()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	_check_real_routes(data, digest)
	_check_meshes(digest)
	_check_lines(digest)
	await _check_node(data, digest)
	_check_encounters(digest)
	_check_big_guys(digest)
	if problems.is_empty():
		print("check_packs: OK (%s)" % "; ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("check_packs: %s" % p)
		quit(1)


# 1. -------------------------------------------------------------------------------------------

func _on_count(hour: float, weekday: int, specs: Dictionary) -> int:
	var n := 0
	for id: String in specs:
		if Packs.club_count(specs[id], hour, weekday) > 0:
			n += 1
	return n


func _check_hours(digest: PackedStringArray) -> void:
	var day := TimeOfDay.look_clock("Day", 0.0)
	_expect(_on_count(day["hour"], day["weekday"], Packs.RUN_CLUBS) >= 2, "the Day look (Friday 14:00) has fewer than two running clubs out")
	_expect(_on_count(day["hour"], day["weekday"], Packs.RIDE_CLUBS) >= 1, "the Day look has no cycling pack out")
	var raves := 0
	for id: String in Storefronts.CAFES:
		if Packs.rave_count(id, day["hour"], day["weekday"]) > 0:
			raves += 1
	_expect(raves == 1, "the Day look has %d raves (want 1)" % raves)
	var night := TimeOfDay.look_clock("Night", 0.0)
	var dark := _on_count(night["hour"], night["weekday"], Packs.RUN_CLUBS) + _on_count(night["hour"], night["weekday"], Packs.RIDE_CLUBS)
	for id: String in Storefronts.CAFES:
		dark += 1 if Packs.rave_count(id, night["hour"], night["weekday"]) > 0 else 0
	_expect(dark == 0, "the Night look (01:30) has %d packs or raves out" % dark)
	# Every club has hours on a weekday and at a weekend.
	for specs: Dictionary in [Packs.RUN_CLUBS, Packs.RIDE_CLUBS]:
		for id: String in specs:
			var wk := false
			var we := false
			for h in range(0, 96):
				wk = wk or Packs.club_on(specs[id]["hours"], h * 0.25, 2)
				we = we or Packs.club_on(specs[id]["hours"], h * 0.25, 6)
			_expect(wk and we, "%s has no weekday or no weekend hours" % id)
	# The raves: one café on a weekday, two different ones at a weekend; the hours and sizes.
	for wd in range(1, 8):
		var v := Packs.rave_venues(wd)
		_expect(v.size() == (2 if wd >= 6 else 1), "weekday %d has %d rave cafés" % [wd, v.size()])
		if v.size() == 2:
			_expect(v[0] != v[1], "weekday %d's two raves are the same café" % wd)
	var sat := Packs.rave_venues(6)[0]
	_expect(Packs.rave_count(sat, 10.0, 6) == Packs.RAVE_WEEKEND, "a Saturday rave at 10:00 has %d dancers" % Packs.rave_count(sat, 10.0, 6))
	_expect(Packs.rave_count(sat, 8.5, 6) == 0, "a Saturday rave is on at 08:30")
	_expect(Packs.rave_count(sat, 15.0, 6) == 0, "a rave is on at 15:00")
	var mon := Packs.rave_venues(1)[0]
	_expect(Packs.rave_count(mon, 8.0, 1) == Packs.RAVE_WEEK, "a Monday rave at 08:00 has %d dancers" % Packs.rave_count(mon, 8.0, 1))
	_expect(Packs.rave_count(mon, 9.0, 1, 0.5) == roundi(Packs.RAVE_WEEK * 0.5), "the Low tier doesn't halve the dancers")
	_expect(Packs.rave_count(mon, 3.0, 2, 1.0, true) == Packs.RAVE_WEEK, "--packs-now doesn't put every café on at any hour")
	_expect(Packs.club_count(Packs.RUN_CLUBS["tempo_na_kawe"], 3.0, 2, 1.0, true) == 24, "--packs-now doesn't send a club out at 03:00")
	_check_club_schedule()
	digest.append("Day look: %d runs, %d rides, %d rave" % [_on_count(day["hour"], day["weekday"], Packs.RUN_CLUBS),
			_on_count(day["hour"], day["weekday"], Packs.RIDE_CLUBS), raves])


## Quarter-hour samples cover every edge of the five original schedules and the prep windows.
func _check_club_schedule() -> void:
	var legacy := {
		"tempo_na_kawe": [24, [[6.5, 9.5], [17.5, 21.0]], [[8.0, 11.0]]],
		"kilometry_kruasany": [20, [[7.0, 10.0], [12.0, 14.5], [18.0, 21.0]], [[7.0, 10.0], [12.0, 14.5], [18.0, 21.0]]],
		"nogi_z_mordoru": [28, [[12.0, 14.5], [17.0, 20.5]], [[9.0, 11.0]]],
		"karbonowe_kolana": [12, [[13.0, 16.0], [17.5, 20.0]], [[7.0, 11.0]]],
		"waty_i_latte": [10, [[11.0, 16.0]], [[8.0, 16.0]]],
	}
	for specs: Dictionary in [Packs.RUN_CLUBS, Packs.RIDE_CLUBS]:
		for id: String in specs:
			var row: Array = legacy[id]
			for day in [5, 6]:
				for q in 96:
					var hour := q * 0.25
					var want := 0
					for window: Array in row[1 if day == 5 else 2]:
						if hour >= float(window[0]) and hour < float(window[1]):
							want = int(row[0])
					if day == 5 and ((id == "nogi_z_mordoru" and hour >= 10.75 and hour < 12.0) \
							or (id == "kilometry_kruasany" and hour >= 11.0 and hour < 12.0)):
						want = 8
					_expect(Packs.club_count(specs[id], hour, day) == want, "%s day %d at %.2f expected %d" % [id, day, hour, want])
	var prep_fact := false
	for fact in CityNow.facts(10.75, 5):
		prep_fact = prep_fact or fact["id"] == "run_club:nogi_z_mordoru"
	_expect(prep_fact, "city_now omits the Mordor preparation run")


# 2. -------------------------------------------------------------------------------------------

func _check_formation() -> void:
	# Bunches of different sizes with lone ones among them, nobody inside another however they drift,
	# all on the path and shorter than the margin that guards a tail in view.
	for kind: String in ["run", "ride"]:
		var most := 0
		for spec: Dictionary in (Packs.RUN_CLUBS if kind == "run" else Packs.RIDE_CLUBS).values():
			most = maxi(most, int(spec["max"]))
		var drift: Vector2 = Packs.DRIFT[kind]
		var body := Vector2(0.45, 0.5) if kind == "run" else Vector2(1.75, 0.5)  # length, width
		for salt in 40:
			var rng := RandomNumberGenerator.new()
			rng.seed = salt
			var slots := Packs.formation(kind, most, rng)
			var sizes := {}
			for j in most:
				var a := slots[j]
				sizes[int(a.z)] = int(sizes.get(int(a.z), 0)) + 1
				_expect(absf(a.y) <= float(Packs.SIDE[kind]) + 0.1, "%s: member %d is %.2f m off the path's middle" % [kind, j, a.y])
				for i in j:
					var b := slots[i]
					var slack := (2.0 * drift.y if a.z > 0.0 else 0.0) if a.z == b.z else 2.0 * (drift.x + drift.y)
					_expect(absf(a.x - b.x) - slack >= body.x or absf(a.y - b.y) >= body.y,
							"%s, seed %d: members %d and %d can meet (%.2f m, %.2f m apart)" % [kind, salt, i, j, a.x - b.x, a.y - b.y])
			_expect(sizes.values().count(1) >= 1 and sizes.values().max() >= int(Packs.LEAD[kind]) and sizes.size() >= 4,
					"%s, seed %d: not bunches of different sizes: %s" % [kind, salt, sizes])
			_expect(slots[most - 1].x + drift.x + drift.y < Packs.LONGEST, "%s, seed %d: %.0f m long" % [kind, salt, slots[most - 1].x])
	_expect(is_equal_approx(Packs.head_at(100.0, 3.0, 10.0, 40.0), 30.0), "the head doesn't wrap round the loop")
	_expect(Packs.head_at(100.0, 3.0, 0.0, 1e6) < 100.0, "the head runs off the loop")


# 3. -------------------------------------------------------------------------------------------

func _check_grid() -> void:
	# A 3 × 3 grid of 50 m streets; the loop from one corner via the middle to the far one.
	var paths: Array = []
	for i in 3:
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for j in 3:
			a.append(Vector2(i * 50.0, j * 50.0))
			b.append(Vector2(j * 50.0, i * 50.0))
		paths.append([a, -1])
		paths.append([b, -1])
	var loop := Packs.build_loop(paths, [Vector2(0, 0), Vector2(50, 50), Vector2(100, 100)])
	_expect(not loop.is_empty(), "no loop on the grid")
	if loop.is_empty():
		return
	var pts: PackedVector2Array = loop["pts"]
	_expect(pts[0].distance_to(pts[pts.size() - 1]) < 0.1, "the grid's loop doesn't end where it starts")
	var run := 0.0
	for k in pts.size() - 1:
		run += pts[k].distance_to(pts[k + 1])
	_expect(is_equal_approx(run, 400.0), "the grid's loop is %.0f m (want 400: 200 out, 200 back)" % run)
	_expect(Packs.build_loop(paths, [Vector2(0, 0), Vector2(5000, 5000)]).is_empty(), "a loop to nowhere was found")


# 4. -------------------------------------------------------------------------------------------

func _check_real_routes(data: Dictionary, digest: PackedStringArray) -> void:
	var origin: Array = data.get("origin", [52.234, 21.024])
	var lens := PackedStringArray()
	for kind in ["run", "ride"]:
		var specs: Dictionary = Packs.RUN_CLUBS if kind == "run" else Packs.RIDE_CLUBS
		for id: String in specs:
			var via: Array = []
			for ll: Array in specs[id]["via"]:
				via.append(load("res://scripts/notebook.gd").project(origin, float(ll[0]), float(ll[1])))
			var t0 := Time.get_ticks_msec()
			var paths := Packs.paths_for(data.get("paths", []), kind, via)
			var loop := Packs.build_loop(paths, via)
			_expect(not loop.is_empty(), "%s finds no loop on the real map" % id)
			if loop.is_empty():
				continue
			var pts: PackedVector2Array = loop["pts"]
			var run := 0.0
			for k in pts.size() - 1:
				run += pts[k].distance_to(pts[k + 1])
			_expect(run >= 600.0, "%s's loop is only %.0f m" % [id, run])
			# Every via point is passed within 80 m (no leg skipped).
			for v: Vector2 in via:
				var best := INF
				for q in pts:
					best = minf(best, q.distance_to(v))
				_expect(best < 80.0, "%s's loop passes %.0f m from a via point" % [id, best])
			# A pack's share of corners on its own kind of path (riders: the cycle paths).
			var own := _share_on(data, pts, kind)
			if kind == "ride":
				_expect(own >= 0.5, "%s rides only %.0f %% on cycle paths" % [id, own * 100.0])
			lens.append("%s %.1f km, %.0f %% %s (%d ms)" % [id, run / 1000.0, own * 100.0, "cycle" if kind == "ride" else "foot",
					Time.get_ticks_msec() - t0])
	digest.append("loops: %s" % ", ".join(lens))


## The share of a loop's corners that are corners of a path of the pack's own kind.
func _share_on(data: Dictionary, pts: PackedVector2Array, kind: String) -> float:
	var keys := {}
	for p: Dictionary in data.get("paths", []):
		var k := str(p.get("k", ""))
		if (kind == "ride" and k in ["cycle", "cyclecross"]) or (kind == "run" and k in ["foot", "zebra"]):
			var flat: Array = p["p"]
			for i in flat.size() / 2:
				keys[Vector2i(roundi(float(flat[i * 2]) * 2.0), roundi(float(flat[i * 2 + 1]) * 2.0))] = true
	var hit := 0
	for q in pts:
		if keys.has(Vector2i(roundi(q.x * 2.0), roundi(q.y * 2.0))):
			hit += 1
	return float(hit) / maxf(pts.size(), 1.0)


# 5. -------------------------------------------------------------------------------------------

func _check_meshes(digest: PackedStringArray) -> void:
	var rm := Packs.roadie_mesh()
	var tris := rm.surface_get_array_index_len(0) / 3 if rm.get_surface_count() > 0 else 0
	# The family mesh holds one set of boxes (the shapes morph in the shader).
	_expect(rm.get_surface_count() == 1 and tris > 0 and tris <= 200, "the roadie mesh: %d surfaces, %d triangles" % [rm.get_surface_count(), tris])
	var bm := Packs.booth_mesh()
	var verts := (bm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	_expect(bm.get_surface_count() == 1 and verts <= 6000, "the booth mesh: %d surfaces, %d vertices" % [bm.get_surface_count(), verts])
	digest.append("roadie %d tris, booth %d verts" % [tris, verts])


# 6. -------------------------------------------------------------------------------------------

func _check_lines(digest: PackedStringArray) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var names: Array = (deny["names"] as Array) + (deny["rejected"] as Array)
	for n in ["canyon", "strava", "garmin", "cervélo"]:
		_expect(n in names, "brand_denylist.json lacks '%s'" % n)
	var want := {"run_club": {"": 10, "car": 3}, "peleton": {"": 10, "car": 3}, "coffee_rave": {"": 10, "dj": 3},
			"dog_walkers": {"tiny": 5}, "club_performance": {"warmup": 1, "coach": 1, "watts": 1}}
	var all_text := ""
	for g: String in want:
		_expect(d.has(g), "dialogue.json has no '%s'" % g)
		var counts := {}
		for l: Array in d.get(g, []):
			var tag := ""
			if l.size() > 2:
				tag = str((l[2] as Dictionary).get("only", ""))
			counts[tag] = int(counts.get(tag, 0)) + 1
			_expect(str(l[0]).length() <= 70, "%s: a Polish line of %d characters" % [g, str(l[0]).length()])
			_expect(str(l[1]) != "", "%s: a line without English" % g)
			all_text += " " + str(l[0]).to_lower() + " " + str(l[1]).to_lower()
		for tag: String in want[g]:
			_expect(int(counts.get(tag, 0)) >= int(want[g][tag]), "%s has %d '%s' lines (want %d)" % [g, int(counts.get(tag, 0)), tag, want[g][tag]])
	var rx := RegEx.new()
	for n: String in names:
		rx.compile("(^|[^\\p{L}])" + n.replace(".", "\\.") + "($|[^\\p{L}])")
		_expect(rx.search(all_text) == null, "a packs line names '%s'" % n)
	for parody in ["wąwóz", "cegła", "garnek", "szpan", "specjał"]:
		_expect(all_text.contains(parody), "no line uses the parody '%s'" % parody)
	digest.append("lines run %d, peleton %d, rave %d" % [(d["run_club"] as Array).size(), (d["peleton"] as Array).size(), (d["coffee_rave"] as Array).size()])


# 7. -------------------------------------------------------------------------------------------

func _check_node(data: Dictionary, digest: PackedStringArray) -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var dlg := Fakes.Dialogue.new()
	dlg.say_words = ["x", "x"]
	root.add_child(dlg)
	var p := Packs.new()
	p.map = map
	p.dialogue = dlg
	p.force = true
	p.clock = func() -> Dictionary: return now
	p.focus = func() -> Vector3: return eye
	p.vehicle = func() -> Array: return [Vector3.INF, 0.0, false]
	root.add_child(p)
	var source := FileAccess.get_file_as_string("res://scripts/packs.gd")
	var setup := source.get_slice("func setup(", 1).get_slice("\nfunc ", 0)
	var worker_at := setup.find("WorkerThreadPool.add_task(")
	var scan_at := setup.find("paths_for(")
	_expect(scan_at < 0 or (worker_at >= 0 and scan_at > worker_at),
			"D15 Packs.setup scans the city paths before handing work to the worker")
	_expect(source.count("WorkerThreadPool.add_task(") == 1 and worker_at >= 0,
			"the pack route build must be submitted only by setup")
	var start := Time.get_ticks_usec()
	p.setup(data, [])
	print("D15 Packs.setup main thread: %.2f ms" % ((Time.get_ticks_usec() - start) / 1000.0))
	_expect(p.raves.size() == Storefronts.CAFES.size(), "%d of %d cafés got a rave booth" % [p.raves.size(), Storefronts.CAFES.size()])
	for r: Dictionary in p.raves:
		_expect((r["slots"] as Array).size() >= Packs.RAVE_WEEKEND, "%s has room for %d dancers" % [r["id"], (r["slots"] as Array).size()])
	var waited := 0
	while p._route_task >= 0 and waited < 600:
		await process_frame
		waited += 1
	_expect(p._route_task < 0, "the routes' thread didn't finish in 600 frames")
	for c in p.clubs:
		_expect(not (c["route"]["cells"] as Dictionary).is_empty(), "%s has no verified performance spans" % c["id"])
	# Far from everything: nothing drawn.
	eye = Vector3(5000, 0, 5000)
	p.tick(0.5)
	p.move_packs()
	p.dance()
	_expect(not p._run_mmi.visible and not p._ride_mmi.visible and not p._dance_mmi.visible, "packs drawn 5 km from the view")
	# At each club's head: its pack drawn, as many as it has.
	for c: Dictionary in p.clubs:
		if (c["route"] as Dictionary).is_empty():
			continue
		var h := Packs._route_point(c["route"], Packs.head_at(float(c["route"]["len"]), float(c["v"]), float(c["phase"]), p.t))
		eye = h
		p.tick(0.5)
		p.move_packs()
		var mm: MultiMesh = p._run_mm if c["kind"] == "run" else p._ride_mm
		var near := 0
		for o: Dictionary in p.clubs:
			if bool(o["near"]) and o["kind"] == c["kind"]:
				near += int(o["n"])
		_expect(bool(c["near"]) and mm.visible_instance_count == near, "%s at the view: %d drawn (want %d)" % [c["id"], mm.visible_instance_count, near])
		_expect(int(c["n"]) == int(c["max"]), "%s has %d out with --packs-now (want %d)" % [c["id"], c["n"], c["max"]])
	await _check_film(p)
	_check_film_street()
	await _check_figures(p)
	# At a rave: its booth shown, the DJ and the dancers drawn; the others' booths hidden if far.
	var r0: Dictionary = p.raves[0]
	eye = r0["at"]
	p.tick(0.5)
	p.dance()
	_expect((r0["booth"] as MeshInstance3D).visible, "the booth at the view is hidden")
	_expect(p._dance_mm.visible_instance_count >= int(r0["n"]) + 1, "the rave at the view draws %d figures" % p._dance_mm.visible_instance_count)
	# The lines: on screen near the view, a rave speaks within LINE_GAP.
	var before := dlg.said.size()
	for i in 120:
		p.t += 0.5
		p.tick(0.5)
	_expect(dlg.said.size() > before, "a rave at the view said nothing in a minute")
	# The cost: the moves with every club and rave near (the worst case), averaged.
	for c: Dictionary in p.clubs:
		c["near"] = not (c["route"] as Dictionary).is_empty()
	for r: Dictionary in p.raves:
		r["near"] = true
	var t0 := Time.get_ticks_usec()
	for i in 60:
		p.t += Packs.MOVE_TICK
		p.move_packs()
		p.dance()
	var us := (Time.get_ticks_usec() - t0) / 60.0
	_expect(us < 2500.0, "a move of every pack and rave takes %.0f µs" % us)
	digest.append("node: %d booths, the worst move %.0f µs, %d lines" % [p.raves.size(), us, dlg.said.size()])
	p.queue_free()
	map.queue_free()
	dlg.queue_free()
	await process_frame


class FilmHost extends Node3D:
	var packs: Packs
	var walkers: FilmCrowd
	var traffic: FilmTraffic


## What film_riders.gd reads of pedestrians.gd, and of traffic.gd.
class FilmCrowd extends Node3D:
	var _mm := MultiMesh.new()
	var _mmi := MultiMeshInstance3D.new()
	var _buf := PackedFloat32Array()
	var guest_filter: Callable


class FilmTraffic extends Node3D:
	var _mm: Array[MultiMesh] = []
	var _buf: Array[PackedFloat32Array] = []
	var bikes: Node


## One row at `x`, his code `alpha`.
func _film_row(x: float, alpha: float) -> PackedFloat32Array:
	return PackedFloat32Array([1, 0, 0, x, 0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, alpha])


## --film-riders on the street: a walker strides, one who stands or leaps holds a pose, nobody is drawn
## twice; a crowd gets detailed standing and seated figures; a motorbike's wheels turn by the way it made.
func _check_film_street() -> void:
	var code := (preload("res://shaders/actor.gdshader") as Shader).code
	_expect(code.count(PeopleModels.SHADER_START) == 1 and code.count(MotoModels.SHADER_AFTER) == 1,
			"actor.gdshader no longer has the lines the film's sitters and wheels are added to")
	var host := FilmHost.new()
	root.add_child(host)
	var crowd := MultiMeshInstance3D.new()
	crowd.multimesh = MultiMesh.new()
	crowd.multimesh.mesh = Models.person_mesh()
	crowd.material_override = Models.material()
	host.add_child(crowd)
	var walkers := FilmCrowd.new()
	host.walkers = walkers
	host.add_child(walkers)
	walkers._mm.transform_format = MultiMesh.TRANSFORM_3D
	walkers._mm.use_custom_data = true
	walkers._mm.instance_count = 4
	var traffic := FilmTraffic.new()
	host.traffic = traffic
	host.add_child(traffic)
	var kind := preload("res://scripts/traffic.gd").Kind.BIKE
	for k in kind + 1:
		traffic._mm.append(MultiMesh.new())
		traffic._buf.append(PackedFloat32Array())
	traffic._mm[kind].transform_format = MultiMesh.TRANSFORM_3D
	traffic._mm[kind].use_custom_data = true
	traffic._mm[kind].instance_count = 1
	traffic._mm[kind].visible_instance_count = 1
	var boxes := MultiMeshInstance3D.new()
	boxes.multimesh = traffic._mm[kind]
	traffic.add_child(boxes)
	var film := preload("res://scripts/film_riders.gd").make(host, host)
	film.set_process(false)
	for i in 30:
		var x := i * 0.05
		var empty := PackedFloat32Array()
		empty.resize(16)
		walkers._buf = _film_row(x, 16.3) + _film_row(5.0, 0.3) + _film_row(9.0 + x, 6.3) + empty
		traffic._buf[kind] = _film_row(x, 2.0)
		film._process(1.0 / 30.0)
	var strides: PackedFloat32Array = film._sets["walker"][2]
	var poses: PackedFloat32Array = film._sets["walker_poses"][2]
	_expect([strides[5], strides[21], strides[37], strides[53]] == [1.0, 0.0, 0.0, 0.0], "the film's strides go to the wrong walkers")
	_expect([poses[5], poses[21], poses[37], poses[53]] == [0.0, 1.0, 1.0, 0.0], "the film's poses go to the wrong walkers")
	_expect(poses[47] == walkers._buf[47], "the film changed the leaping man's pose")
	_expect(walkers._mmi.layers == 0 and boxes.layers == 0, "the film draws the light walkers or bikes too")
	_expect(crowd.multimesh.mesh == PeopleModels.person_mesh() and crowd.material_override != Models.material(), "the film left a crowd its light figures")
	_expect(is_equal_approx(film._moto_turn[0], fposmod(29 * 0.05 / (TAU * 0.3), 1.0)), "29 steps of 5 cm turned the wheel %.3f" % film._moto_turn[0])
	walkers._mmi.free()
	host.free()


## --film-riders (videos only): off without the flag, and on it draws every member near the view at his
## own place in place of the game's figures.
func _check_film(p: Packs) -> void:
	_expect(p._run_mmi.layers == 1 and p._ride_mmi.layers == 1, "the clubs are hidden without --film-riders")
	var host := FilmHost.new()
	host.packs = p
	root.add_child(host)
	var film := preload("res://scripts/film_riders.gd").make(host, host)
	await process_frame
	await process_frame
	for q: Array in [["runner", "run"], ["roadie", "ride"]]:
		var want := 0
		for c: Dictionary in p.clubs:
			if bool(c["near"]) and str(c["kind"]) == q[1] and not (c["route"] as Dictionary).is_empty():
				want += int(c["n"])
		var got: int = film._sets[q[0]][3]
		_expect(got == want, "--film-riders draws %d of the %d in the %s clubs" % [got, want, q[1]])
		var mesh: ArrayMesh = (film._sets[q[0]][0] as MultiMesh).mesh
		_expect(mesh.get_surface_count() == 1 and mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM2 != 0, "the film %s lacks its four key poses" % q[0])
	_expect(p._run_mmi.layers == 0 and p._ride_mmi.layers == 0, "--film-riders draws the light figures too")
	host.free()
	p._run_mmi.layers = 1
	p._ride_mmi.layers = 1


## Drive the real club MultiMeshes through each level, including overrides and a return to lite.
func _check_figures(p: Packs) -> void:
	var was := Tiers.level
	var overrides := Tiers.overrides
	Tiers.overrides = {}
	var limits := {"runner": 300, "roadie": 480, "courier": 420, "corn": 500, "city": 620,
		"roller": 1120, "moto": 820, "bare_moto": 340, "thrown": 240}
	var lights := {"walker": Models.walker_family(), "person": Models.person_mesh(), "bench": BenchFolk.mesh(), "courier": Props.pedzik_rider(),
		"corn": CityLife.kukuryznik_mesh(), "city": CityLife.bike_mesh(), "roller": CityLife.scooter_mesh(),
		"moto": BikeRiders.bike_mesh(), "bare_moto": BikeRiders.bike_mesh(false), "thrown": BikeRiders.rider_mesh(),
		"runner": p._run_mm.mesh, "roadie": p._ride_mm.mesh}
	var host := Node3D.new()
	root.add_child(host)
	var drawn := {"runner": p._run_mmi, "roadie": p._ride_mmi}
	var materials := {}
	for what: String in lights:
		if not drawn.has(what):
			var fresh := MultiMeshInstance3D.new()
			fresh.multimesh = MultiMesh.new()
			fresh.multimesh.mesh = lights[what]
			fresh.material_override = Models.material()
			host.add_child(fresh)
			drawn[what] = fresh
		var mmi: MultiMeshInstance3D = drawn[what]
		materials[what] = mmi.material_override
		_expect(str(lights[what].get_meta("figure", "")) == what, "the %s box has no figure name" % what)
	var traffic := Traffic.new()
	traffic._mm.resize(Traffic.POOL.size())
	for kind in Traffic.POOL.size():
		traffic._mm[kind] = MultiMesh.new() if kind != Traffic.Kind.BIKE else drawn["moto"].multimesh
	traffic._ready_done = true
	var racer := MeshInstance3D.new()
	racer.mesh = lights["courier"]
	host.add_child(racer)
	var detail := FigureDetail.new()
	detail.courier = racer
	detail._model = "Android"
	Tiers.level = Tiers.LOW
	host.add_child(detail)
	for step: Array in [[Tiers.LOW, "", true, false], [Tiers.MEDIUM, "", true, false],
			[Tiers.HIGH, "", true, false], [Tiers.ULTRA, "", true, true], [Tiers.EXPERIMENTAL, "", true, true],
			[Tiers.HIGH, "", true, false], [Tiers.HIGH, "fine_people=on", true, true],
			[Tiers.ULTRA, "fine_people=off", true, false], [Tiers.ULTRA, "riders=off", false, true],
			[Tiers.LOW, "riders=off", false, false], [Tiers.LOW, "", true, false]]:
		Tiers.level = step[0]
		Tiers.overrides = Tiers.parse_overrides(step[1])
		var limit := Time.get_ticks_msec() + 10000
		await process_frame
		while not detail._settled(Tiers.level) and Time.get_ticks_msec() < limit:
			await process_frame
		_expect(detail._settled(Tiers.level), "riders did not finish changing quality")
		traffic.request_body_detail(Tiers.level >= Tiers.HIGH)
		traffic.refresh_body_detail(true)
		for what: String in drawn:
			var mmi: MultiMeshInstance3D = drawn[what]
			var mesh: ArrayMesh = mmi.multimesh.mesh
			var upgraded: bool = step[2] if limits.has(what) else step[3]
			var lite: bool = upgraded and not step[3]
			var expected: Mesh = RiderModels.cached(what, lite) if upgraded else lights[what]
			var label := "%s %s (%s)" % [Tiers.name_of(step[0]), what, step[1]]
			_expect(mesh == expected and FigureDetail.is_fine(mmi.multimesh) == upgraded, "%s has the wrong mesh" % label)
			var mat: Material = RiderModels.material() if upgraded and what in FigureDetail.MOVING else materials[what]
			_expect(mmi.material_override == mat, "%s has the wrong material" % label)
			if lite:
				var count := mesh.surface_get_array_index_len(0) / 3
				_expect(count <= int(limits[what]), "%s uses %d triangles (limit %d)" % [label, count, limits[what]])
		_expect(racer.mesh == drawn["courier"].multimesh.mesh, "the race courier has the wrong mesh")
	Tiers.overrides = Tiers.parse_overrides("riders=off")
	await process_frame
	await process_frame
	traffic.free()
	host.free()
	Tiers.level = was
	Tiers.overrides = overrides
	_check_lite_shapes(limits)


## Test all four keys before packing, including the shapes hidden by look bits.
func _check_lite_shapes(limits: Dictionary) -> void:
	var lite := FigureDetail.figures(true)
	var full := FigureDetail.figures()
	for what: String in limits:
		var small: Array = (lite[what] as Callable).call()
		var large: Array = (full[what] as Callable).call()
		var first: Models.Shape = small[0]
		_expect(small.size() == 4 and large.size() == 4, "%s needs four shapes" % what)
		for k in small.size():
			var s: Models.Shape = small[k]
			var old: Models.Shape = large[k]
			var label := "%s pose %d" % [what, k]
			_expect(s.pos.size() == first.pos.size() and s.col == first.col and s.uv == first.uv,
					"%s changes the triangle slots" % label)
			_expect(s.pos.size() / 3 <= int(limits[what]), "%s exceeds its triangle budget" % label)
			var bounds := _pose_bounds(s)
			var size := _pose_bounds(old).size
			var ratio := bounds.size / size
			_expect(ratio[ratio.min_axis_index()] >= 0.92
					and ratio[ratio.max_axis_index()] <= 1.08, "%s changed the bounds from %s to %s" % [label, size, bounds.size])
			_expect(absf(_pose_bounds(old).position.y - bounds.position.y) < 0.12, "the full %s stands %.2f m off the lite one" % [
					label, _pose_bounds(old).position.y - bounds.position.y])
			if what == "thrown":
				# Its local origin is the pelvis. Test the drawn points at the crash's ground contact.
				var angles := [[0.0], [90.0], [0.0, 8.0, 45.0, 90.0], [-11.5, 0.0]]
				for angle: float in angles[k]:
					var basis := Basis(Vector3.RIGHT, deg_to_rad(angle))
					var ground := BikeRiders.low_reach(basis, k)
					var low := INF
					for v: Vector3 in s.pos:
						low = minf(low, (basis * v).y + ground)
					_expect(low >= -0.01001, "%s crosses the ground at %.1f degrees" % [label, angle])
			else:
				var surface := FigureDetail.SURFACE if what in FigureDetail.ON_WHEELS else 0.0
				_expect(bounds.position.y >= surface - 0.01001, "%s sinks into the road" % label)
			var outward := true
			for at in range(0, s.pos.size(), 3):
				var normal := (s.pos[at + 2] - s.pos[at]).cross(s.pos[at + 1] - s.pos[at])
				outward = outward and normal.dot(s.nrm[at]) >= -0.000001
			_expect(outward, "%s has a triangle facing the wrong way" % label)


func _pose_bounds(shape: Models.Shape) -> AABB:
	var bounds := AABB(shape.pos[0], Vector3.ZERO)
	for v: Vector3 in shape.pos:
		bounds = bounds.expand(v)
	return bounds


## Real scheduling on a straight road with a parallel footpath.
func _check_encounters(digest: PackedStringArray) -> void:
	var flat := Fakes.FlatMap.new()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.size = 24.0
	root.add_child(cam)
	cam.position = Vector3(0.0, 60.0, 0.0)
	cam.rotation_degrees.x = -90.0
	var edge := {"a": 0, "b": 1, "p": [0.0, 0.0, 600.0, 0.0], "s0": 0.0, "s1": 600.0,
			"n": 1, "o": 0.0, "lw": 3.0, "v": 10.0, "k": "residential"}
	var graph := LaneGraph.new({"nodes": edge["p"], "scc": [1, 1], "edges": [edge], "ctrl": []}, flat)
	var p := Packs.new()
	p.roads = graph
	p.camera = cam
	p._encounter_rng.seed = 2639
	p.clock = func() -> Dictionary: return {"hour": 11.25, "weekday": 5}
	p.heading = func() -> Vector2: return Vector2.RIGHT
	p.vehicle = func() -> Array: return [Vector3(cam.position.x, 0.0, 0.0), 36.0, false]
	var pts := PackedVector2Array([Vector2(0, 8), Vector2(600, 8), Vector2(0, 8)])
	var route := {"pts": pts, "h": PackedFloat32Array([0.0, 0.0, 0.0]), "len": 1200.0,
			"widths": PackedFloat32Array([2.6, 2.6])}
	Packs._index_spans(route)
	var c := p._new_club("nogi_z_mordoru", "run", Packs.RUN_CLUBS["nogi_z_mordoru"], [])
	c["route"] = route
	c["phase"] = 5.0
	p.clubs.append(c)
	p.tick(0.5)
	_expect(int(c["placed"]) == 0, "a pack in the camera changed phase")
	for height in [9.0, -9.0]:
		route["h"] = PackedFloat32Array([height, height, height])
		_expect(_placement_blocked(p, c), "Exposure.on_level allowed a pack on the %s" % (
				"deck above the road" if height > 0.0 else "tunnel below the road"))
	route["h"] = PackedFloat32Array([0.0, 0.0, 0.0])
	p.t = p._plan_after
	p.tick(0.5)
	var action: Dictionary = c["action"]
	var arrival := float(action.get("at", INF)) - p.t
	_expect(int(c["placed"]) == 1 and arrival >= 7.0 and arrival <= 12.0,
			"a roadside prep group wasn't placed 7–12 s ahead")
	var phase := float(c["phase"])
	p.t = 11.0
	p.tick(0.5)
	_expect(float(c["phase"]) == phase, "a pending club was relocated a second time")
	_expect(not Packs.recent_clear(c, Vector2(500.0, 0.0), 1000.0, 119.0), "120 moving seconds lock failed")
	_expect(not Packs.recent_clear(c, c["planned_at"], 1000.0, 200.0), "350 m lock failed")
	c["seen_t"] = 990.0
	_expect(not Packs.recent_clear(c, Vector2(600.0, 0.0), 1000.0, 200.0), "20 s view lock failed")
	_expect(Packs.recent_clear(c, Vector2(600.0, 0.0), 1020.0, 200.0), "all elapsed locks must release")
	if not action.is_empty():
		p.t = float(action["at"]) + 0.5
		p._moving = 20.0
		p._update_action(c)
		_expect(not Packs._performance_clear(c, Vector2(600.0, 0.0), 138.0),
				"the club's repeat lock was timed from placement instead of its performance")
	var nav := RouteTrack.new(graph)
	nav.set_route(PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 200)]), PackedInt32Array([0, 0, 0]))
	nav.off_d = 0.0
	p.navigation = func() -> RouteTrack: return nav
	var ahead := p._road_ahead(Vector3.ZERO, Vector2.RIGHT, 10.0)
	_expect(ahead.size() > 7 and ahead[0].z > 40.0 and nav.along == 0.0, "the road estimate must follow navigation read-only")
	_check_no_route(p, c)
	_check_camera_guards(p, c)
	_check_beat(p, c)
	p._end_action(c)
	_check_performance_starts(p, route)
	_check_visual_credit()
	_check_action_geometry()
	var main: Node = load("res://scripts/main.gd").new()
	var flags: DevFlags = main.get("flags")
	flags.m = main
	flags.parse_with(PackedStringArray(["--packs=0"]))
	main._build_packs({}, flat)
	_expect(main.get("packs") == null and flat.get_child_count() == 0, "--packs=0 installed a moving Packs node")
	main.free()
	flat.free()
	cam.free()
	p.free()
	digest.append("roadside phase, phone zooms, flight, Fotka, deck/tunnel, null/empty nav")
	digest.append("three starts with stable node/resource counts and admitted lines, recency, census and packs=0")


## Try a fresh placement at the supplied head position (well offscreen by default).
func _placement_blocked(p: Packs, c: Dictionary, head := 480.0) -> bool:
	p._end_action(c)
	c["placed"] = 0
	c["planned_moving"] = -INF
	c["planned_at"] = Vector2.INF
	p.t = p._plan_after
	c["phase"] = head - float(c["v"]) * p.t
	var phase: float = c["phase"]
	p.tick(0.5)
	return c["phase"] == phase and c["placed"] == 0 and (c["action"] as Dictionary).is_empty()


## A club performs neither in a race or a chase, nor on top of a peer's small moment, nor twice.
func _check_beat(p: Packs, c: Dictionary) -> void:
	c["seen_t"] = -INF
	var rules := preload("res://scripts/road_rules.gd")
	var other := rules.Recency.new()
	other.reset_action()
	p._recency = rules.Recency.new()
	p.hushed = func() -> bool: return true
	_expect(_placement_blocked(p, c), "a club was planned while the street is quiet")
	p.hushed = Callable()
	p.peers = [func() -> Dictionary: return other.status(false, true)] as Array[Callable]
	_expect(_placement_blocked(p, c), "a club was planned while a peer's small moment waits")
	p.peers = [] as Array[Callable]
	p._recency.observe(true, 1.0, p._visual_family(c), Vector2.ZERO, false)
	p._recency.advance(rules.Recency.KIND_GAP - 1.0, true)
	_expect(_placement_blocked(p, c), "a club's kind repeated inside KIND_GAP")
	p._recency.advance(2.0, true)
	_expect(not _placement_blocked(p, c), "a club never comes back")
	_expect(p.moment_status()["small_waiting"], "a planned club does not tell its peers")
	var planned: Dictionary = c["action"]
	p.hushed = func() -> bool: return true
	p.tick(0.5)
	_expect((c["action"] as Dictionary).is_empty(), "a planned club stayed when a race began")
	# The player is moved away before the performance: its time runs out all the same.
	c["action"] = planned
	var vehicle := p.vehicle
	p.vehicle = func() -> Array: return [Vector3(9000.0, 0.0, 9000.0), 36.0, false]
	p.focus = func() -> Vector3: return Vector3(9000.0, 0.0, 9000.0)
	p.t = float(planned["at"]) + Packs.ACTION_SECONDS
	p.tick(0.5)
	_expect(not bool(c["near"]) and not p._performing(), "a performance left far behind holds every club back")
	p.vehicle = vehicle
	p.focus = Callable()
	p.hushed = Callable()


func _check_no_route(p: Packs, c: Dictionary) -> void:
	c["seen_t"] = -INF
	p.heading = func() -> Vector2: return Vector2.ZERO
	p.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]
	for label in ["null", "empty"]:
		var track: RouteTrack = RouteTrack.new(p.roads) if label == "empty" else null
		p.navigation = func() -> RouteTrack: return track
		var blocked := _placement_blocked(p, c)
		_expect(p._road_ahead(Vector3.ZERO, Vector2.ZERO, 0.0).is_empty() and blocked,
				"the standstill with %s navigation planned a group" % label)
	p.navigation = Callable()
	p.heading = func() -> Vector2: return Vector2.RIGHT


func _check_camera_guards(p: Packs, c: Dictionary) -> void:
	var view := SubViewport.new()
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(cam)
	cam.make_current()
	var driving_cam := p.camera
	p.camera = cam
	p.vehicle = func() -> Array: return [Vector3.ZERO, 36.0, false]
	p.clock = func() -> Dictionary: return {"hour": 13.0, "weekday": 5}
	var basis := Basis.from_euler(Vector3(deg_to_rad(-FollowCamera.DEFAULT_PITCH), 0.0, 0.0))
	var head := Vector3(100.0, 0.0, 8.0)
	var n := Packs.club_count(Packs.RUN_CLUBS[c["id"]], 13.0, 5)
	var back: PackedFloat32Array = c["back"].duplicate()
	for size in [Vector2i(1170, 2532), Vector2i(2532, 1170)]:
		view.size = size
		for zoom in [FollowCamera.VIEWS.front(), FollowCamera.VIEWS.back()]:
			cam.size = zoom
			var past := cam.size * (0.5 * Vector2(size).aspect() + 0.06) + 1.0
			var focus := head - Vector3.RIGHT * past
			# The gaps between bunches are random and can be wider than the closest view (7 m upright), so
			# the last member runs in the middle of it: the guard has to see one straggler at any zoom.
			var tail := back.duplicate()
			tail[n - 1] = past
			c["back"] = tail
			cam.transform = Transform3D(basis, focus + basis.z * 120.0)
			var blocked := _placement_blocked(p, c, head.x)
			var label := "%s at %.0f m" % [size, zoom]
			# The head has just left the view; someone behind him is still in it.
			var seen := false
			for j in n:
				var pose := Packs.route_pose(c["route"], head.x - c["back"][j], c["lat"][j])
				seen = seen or view.get_visible_rect().has_point(cam.unproject_position(Vector3(pose.x, pose.y, pose.z) + Vector3.UP))
			_expect(seen and not p._phase_visible(head) and p._formation_in_view(c, head.x, n),
					"%s failed to protect the members in view (viewport %s, head %s)" % [
						label, view.get_visible_rect(), cam.unproject_position(head + Vector3.UP)])
			_expect(blocked, "%s relocated a formation while some of it was in view" % label)
	c["back"] = back
	# The wide view can see the proposed new formation before it starts, with the old one far away.
	cam.transform = Transform3D(basis, Vector3(85.0, 0.0, 8.0) + basis.z * 120.0)
	_expect(_placement_blocked(p, c), "the wide driving camera accepted a visible placement")

	# Main marks the vehicle airborne even when it is fast enough to plan.
	p.clock = func() -> Dictionary: return {"hour": 11.25, "weekday": 5}
	p.vehicle = func() -> Array: return [Vector3(0.0, 30.0, 0.0), 36.0, true]
	cam.transform = Transform3D(basis, Vector3(0.0, 15.0, 0.0) + basis.z * 240.0)
	cam.size = FollowCamera.HELI_VIEWS.back()
	var plan_after := p._plan_after
	_expect(_placement_blocked(p, c) and p._plan_after == plan_after, "the planner ran in the helicopter")

	# Fotka has a separate camera. Leave a moving vehicle sample to exercise the camera guard.
	cam.transform = driving_cam.transform
	cam.size = driving_cam.size
	p.vehicle = func() -> Array: return [Vector3.ZERO, 36.0, false]
	var fotka := Fotka.new()
	view.add_child(fotka)
	fotka.world = world
	fotka.main_cam = cam
	fotka.open(Vector3.ZERO, 0.0, -40.0, 150.0)
	_expect(fotka.cam.is_current() and _placement_blocked(p, c),
			"the driving camera placed a group while Fotka's camera was current")
	fotka.close()
	_expect(cam.is_current() and not _placement_blocked(p, c) and c["placed"] == 1,
			"the ground placement did not resume after closing Fotka")
	p.camera = driving_cam
	view.free()


func _check_performance_starts(p: Packs, route: Dictionary) -> void:
	var dialogue := Dialogue.new()
	root.add_child(dialogue)
	p.dialogue = dialogue
	root.add_child(p)
	p.set_process(false)
	p.clubs.clear()
	p.camera.position.x = 64.0
	p.camera.position.z = 8.0
	p.tick(0.5)
	for id in ["nogi_z_mordoru", "waty_i_latte"]:
		var kind := "run" if Packs.RUN_CLUBS.has(id) else "ride"
		var spec: Dictionary = (Packs.RUN_CLUBS if kind == "run" else Packs.RIDE_CLUBS)[id]
		var club := p._new_club(id, kind, spec, [])
		club["route"] = route
		p.clubs.append(club)
	p._build_drawing()
	for kind: Packs.ClubAction in [Packs.ClubAction.WARMUP, Packs.ClubAction.COACH, Packs.ClubAction.WATTS]:
		var c := p.clubs[1 if kind == Packs.ClubAction.WATTS else 0]
		var tag: String = Packs.PERFORMANCE_TAGS[kind]
		var bubbles := Bubbles.new()
		root.add_child(bubbles)
		dialogue.bubbles = bubbles
		c["n"] = 8
		c["near"] = true
		c["phase"] = 64.0 - float(c["v"]) * p.t
		p.move_packs()
		var lines := p.lines_said
		var children := p.find_children("*", "", true, false).size()
		var nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		var resources := Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
		p._begin_performance(c, Vector3(64.0, 0.0, 8.0), 0.0, kind, 1.12)
		p.t += 0.5
		p._update_action(c)
		p.move_packs()
		var children_after := p.find_children("*", "", true, false).size()
		if verbose:
			print("check_packs: %s pack subtree %d -> %d nodes" % [tag, children, children_after])
		_expect(c["action"].get("started", false) and p.lines_said == lines + 1 and bubbles.count() == 1,
				"%s did not start with an admitted dialogue line" % tag)
		_expect(children_after == children and Performance.get_monitor(Performance.OBJECT_NODE_COUNT) == nodes,
				"%s added a node or light at performance start" % tag)
		_expect(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT) == resources,
				"%s added a resource (including materials) at performance start" % tag)
		p._end_action(c)
		c["near"] = false
		dialogue.bubbles = null
		bubbles.free()
	p.dialogue = null
	dialogue.free()


func _check_visual_credit() -> void:
	var registry := Exposure.new()
	var visible := func(at: Vector3) -> bool: return at.y == 0.0
	var points := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	var anchors := {"points": points}
	registry.record(&"packs", &"running_club", "fixture#1", Exposure.Stage.ACTION,
			func() -> PackedVector3Array: return anchors["points"], false, "warmup", "",
			Exposure.Moment.BACKGROUND, 1, 3)
	registry.record(&"packs", &"cycling_pack", "fixture#2", Exposure.Stage.ACTION, points, false, "watts", "",
			Exposure.Moment.BACKGROUND, 1, 2)
	for i in 6:
		registry.advance(0.2, 36.0)
		registry.sample(visible)
	_expect(int(registry.summary()["exposed"]) == 1, "two visible actors must count only for cycling")
	anchors["points"] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.BACK])
	for i in 6:
		registry.advance(0.2, 36.0)
		registry.sample(visible)
	_expect(int(registry.summary()["exposed"]) == 2, "three readable runners must count exactly once")


func _check_action_geometry() -> void:
	var road := PackedVector2Array([Vector2(0, 0), Vector2(40, 0)])
	var graph := Packs.build_graph([[road, -1, 1.0, 2.6], [road, -1, 1.0, -1.0]], 4.0)
	_expect(float(graph["space"][Vector2i(0, 1)]) < 0.0, "a coincident footway masked a crossing")
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(40, 0), Vector2(50, 0), Vector2(90, 0)])
	var route := {"pts": pts, "widths": PackedFloat32Array([2.6, 0.0, 2.6])}
	Packs._index_spans(route)
	for cell: Vector2i in route["cells"]:
		for span: Vector4 in route["cells"][cell]:
			_expect(span.z <= 40.0 or span.y >= 50.0, "a performance span continued through the crossing")
	for k: Packs.ClubAction in [Packs.ClubAction.WARMUP, Packs.ClubAction.COACH, Packs.ClubAction.WATTS]:
		for j in 6:
			var mid := Packs.performance_slot(k, j, 0.5, 1.0, 0.45)
			var end := Packs.performance_slot(k, j, 1.0, 0.0, 0.45)
			_expect(absf(mid.x) <= 2.0 and absf(mid.y) <= 0.75 and end == Vector3(0.0, 0.45, 0.0),
					"performance offsets drifted beyond the strip or persisted after the action")


# 8. -------------------------------------------------------------------------------------------

func _check_big_guys(digest: PackedStringArray) -> void:
	var big := CityLife.dog_scales(true)
	var plain := CityLife.dog_scales(false)
	_expect((big[0] as Vector3).y > 1.05 and (big[0] as Vector3).x > 1.2, "the big guy isn't big: %s" % big[0])
	_expect((big[1] as Vector3).y < (plain[1] as Vector3).y * 0.5, "the tiny dog isn't tiny: %s vs %s" % [big[1], plain[1]])
	_expect(CityLife.dog_count(13.0, false) > 0, "no dog walkers at lunchtime (the Day look)")
	digest.append("big guys %.2f×, tiny dogs %.2f×" % [(big[0] as Vector3).y, (big[1] as Vector3).y / (plain[1] as Vector3).y])
