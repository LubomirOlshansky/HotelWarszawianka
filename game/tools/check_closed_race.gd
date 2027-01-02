extends SceneTree
## The closed-city race's check (closed_course.gd, closed_race_session.gd; LaneGraph.close_streets and
## Traffic.refill; the overall plan of 2026-12-22, phase 0). Headless, on the committed lane graph with
## the race bench's map and the game's own traffic; skipped without map/centrum.json. For every course
## of data/closed_courses.json:
## - C1 it lies on this map: its points on junctions, the lap within LENGTH of the length written down;
## - C2 it is closed: with its streets shut nothing driven from the loop leaves it and nothing from
##   outside reaches it, by the graph's own searches; opened again the graph is as it was;
## - C3 every side street has its barrier line, clear of the loop's lanes, and the grid stands on them;
##   a course with rails has both, without a hole and off the road; and its street level (C3b): the record
##   and its included files are whole, every word in it is one the code draws, the signs' letters are in the
##   font and name no real brand, fronts stand behind the rails, and the town's trees by the course go for
##   the race and come back;
## - C3d, C3e its parked cars stand where cars can stand, wheels on the ground, and its barrier neither sinks nor steps;
## - C4 the ruler: the metres left fall all the way round, never jump by a lap at a gate, a gate out of
##   order counts for nothing, and the race cannot be won by turning round over the line;
## - C5 races: every rival comes home on the loop alone, through every gate, in every lap; the town's
##   cars keep to the open streets; the order is one, and the times are the clock's;
## - C5b they race one another (race_craft.gd): over a few races places change on the road, on every course, one-lane
##   streets too; no two rivals stand in each other, none is off the road, and a car that stands on the line is
##   driven round;
## - C5d they drive one race (race_grade.gd): the field keeps together in pace whoever leads, no rival drives over PACE_MOST
##   of its own, stands on a free road or turns on the spot, and the rival on the clock is the cast's own pace;
## - C5f a rival the player pushes from behind stays on the gas (coasting, it stopped the player with it);
## - C5e the race fits its player: a good driver wins it with a rival close behind, a middling one has rivals near and is not last;
## - C5c the player's car stands in the street with six rivals behind it, parked, across or askew: they all get by and home;
## - C8 the cast (race_cast.gd): every driver has a club racer, a car that fits its street, and a character of known
##   traits; every course's field is of the cast;
## - C6 off is off: the game's own activity, left in every way there is (the result's OK, a rematch, the
##   ✕ at each stage, a failure from outside, its node freed), leaves the streets, the traffic, the
##   police and the road distances as it found them, and never touches the save; a bus on its way
##   somewhere is sent round the shut streets; every script that keeps distances forgets them then;
## - C7 the start in the street: each `spot` is at the kerb of an open street, before its own line; the flag, the QUESTS
##   row and the button wait for the story's opening; the button comes only to a car that stands there; the card goes
##   when the car drives away; taken, it is that course in its own camera; the lap again in the other view changes the
##   camera and OK gives the player's own back.
##   godot --headless --path game --script res://tools/check_closed_race.gd
## Prints "check_closed_race: OK (...)" or the problems (exit 1). The bench: `-- --bench` races fields
## of 3, 5 and 7 against the race bench's test players over SEEDS draws and prints a row for each
## (`--levels=0,1,2 --fields=3,5,7 --kinds=average,pro` pick rows and `--draws=1,2` draws, to run them side by side;
## `--trace` prints each car's place second by second). `-- --stands=200:0:90,...` races six rivals past the player's car
## standing so many m round the lap, m right of the road's middle, turned so many degrees, and prints a row for each.
## `-- --scout-only` runs the course survey fixtures without the city.

const EyeView := preload("res://scripts/eye_view.gd")
const StreetLevel := preload("res://scripts/street_level.gd")
const CourseScene := preload("res://scripts/closed_course_scene.gd")
const CourseScout := preload("res://tools/course_scout.gd")
const Tiers := preload("res://scripts/tiers.gd")
const FineParts := preload("res://scripts/fine_parts.gd")
const RaceThings := preload("res://scripts/race_things.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const Barrier := preload("res://scripts/course_rail.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const ClosedCourse := preload("res://scripts/closed_course.gd")
const Session := preload("res://scripts/closed_race_session.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RaceCast := preload("res://scripts/race_cast.gd")
const RaceCraft := preload("res://scripts/race_craft.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Fakes := preload("res://tools/fakes.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Parts := preload("res://scripts/street_parts.gd")
const Nest := preload("res://scripts/landmarks/the_nest.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Models := preload("res://scripts/models.gd")
const Places := preload("res://tools/check_places.gd")

## The lap against the one written down (a share of it): more, and the course is another one, and its
## `version` must go up.
const LENGTH := 0.02
## A rail may come this far over the road's edge (m, under 0) where a narrow street meets a wide one.
const RAIL_NEAR := -0.6
## On a straight a rail comes nearer to the road by at most this much a metre: more is a wall to a car sliding
## along it.
const RAIL_SLOPE := 0.2
const DT := 1.0 / 60.0
const LIMIT := 420.0
const SEEDS := 6
## The words the street level's data may use (C3b): one the code does not know falls through unseen. A new one
## in street_level.gd or street_parts.gd joins its list here. (Stands, extras and sign marks are drawn and
## counted instead.)
const UNITS := ["win", "shop", "door", "gate", "garage", "arcade", "wall", "glass", "passage", "open"]
const LOOKS := ["windows", "curtain", "grid", "long", "loggias", "strips", "pairs", "blind"]
const FRONTS := ["iron", "solid", "panels", "stone"]
const HEADS := ["hood", "pediment", "round", "key"]
const LOOSE := ["cone", "bin", "bollard", "scooter", "post"]
const SIGN_MARKS := ["glasses", "flower", "face"]
## A house over this many triangles is named (skill `race-street`, "Budget").
const HOUSE_TRIS := 5000
## A wall this far into the drivable strip (m) stands inside the rails.
## The lens behind the car stands no further than this across a straight street (m).
const LENS_SIDE := 8.5
const IN_RAILS := 0.1

var _bench: RaceBench
var _graph: LaneGraph
var _problems := 0
var _notes := PackedStringArray()

## The rivals' pace a race starts from (race_grade.gd): a first race's, or what the race before left.
var _grade := Session.RaceGrade.START


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_check_scout()
	if "--scout-only" in OS.get_cmdline_user_args():
		quit(0 if _problems == 0 else 1)
		return
	_bench = RaceBench.new()
	if not _bench.open(root):
		if _problems == 0:
			print("check_closed_race: OK (skipped: %s)" % _bench.error)
		quit(0 if _problems == 0 else 1)
		return
	_graph = _bench.graph
	var stands := _arg("stands", "")
	var bench := "--bench" in OS.get_cmdline_user_args()
	for row: Dictionary in ClosedCourse.table() if not "--exits" in OS.get_cmdline_user_args() else []:
		if not str(row["id"]) in _arg("courses", str(row["id"])).split(","):
			continue
		var c: ClosedCourse = ClosedCourse.load_course(_graph, str(row["id"]))
		if bench:
			_rows(c)
			continue
		if stands != "":
			for spot in stands.split(","):
				var r := race(c, 6, "stand:" + spot, 0, 1)
				print("%s %s: %d of 6 home, last %.0f s, by it after %.0f, into it %.1f m2, piled %.1f s, dead %s, stood %s" % [c.id, spot, r["home"], r["last"], r["by"], r["deep"], r["piled"], r["dead at"], r["jam"]])
			continue
		_lies(c, row)
		if c.error != "":
			continue
		_closed(c)
		_barred(c)
		_railed(c, row)
		_street(c)
		_ruler(c)
		_races(c)
		_fights(c)
		_fits(c)
		_blocked(c)
	if not bench and stands == "":  # `-- --exits`: C6 alone, 10 s
		await _exits()
		_caches()
		_held_pace()
		_cast()
	_bench.close()
	if _problems == 0:
		print("check_closed_race: OK (%s)" % " · ".join(_notes))
	else:
		print("check_closed_race: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


## Survey output describes the whole sprint, and a rejected request preserves the last good plot.
func _check_scout() -> void:
	var before := _problems
	var nodes := [0.0, 0.0, 10.4, 0.0, 20.8, 0.0, 20.8, 30.0, 20.8, -30.0]
	var graph_rows: Array[Dictionary] = []
	for end: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(4, 2), Vector2i(1, 0)]:
		var a := Vector2(nodes[end.x * 2], nodes[end.x * 2 + 1])
		var b := Vector2(nodes[end.y * 2], nodes[end.y * 2 + 1])
		graph_rows.append({"a": end.x, "b": end.y, "p": [a.x, a.y, b.x, b.y],
			"n": 1, "o": 0.0, "lw": 4.0, "s0": 0.0, "s1": a.distance_to(b), "v": 30.0,
			"k": "residential", "name": "Aleje Jerozolimskie" if end.x < 2 else "Boczna"})
	var map := Fakes.FlatMap.new()
	var graph := LaneGraph.new({"nodes": nodes, "scc": [1, 1, 1, 1, 1], "edges": graph_rows, "ctrl": []}, map)
	var sprint := ClosedCourse.new()
	CourseScout._lay_open(sprint, graph, {"id": "fixture", "line": [0.0, 0.0], "gates": [[20.8, 0.0]]})
	_expect(sprint.error == "", "scout: fixture sprint laid")
	_expect(2 in sprint.shut and 3 in sprint.shut, "scout: both side streets touching only the finish are shut")
	for edge: int in [2, 3]:
		var outward := Vector2.DOWN if edge == 2 else Vector2.UP
		_expect(sprint.barriers.any(func(bar: Dictionary) -> bool:
			return bar["edge"] == edge and (bar["out"] as Vector2).dot(outward) > 0.99 \
				and (bar["at"] as Vector2).dot(outward) > 0.0),
			"scout: finish barrier on edge %d faces out from the junction" % edge)
	_expect(CourseScout._street_names(sprint, graph) == PackedStringArray(["Aleje Jerozolimskie 21"]),
		"scout: one multiword street is printed once, with lengths summed before rounding")

	var path := "user://closed-course-scout-%d.json" % OS.get_process_id()
	var plot := FileAccess.open(path, FileAccess.WRITE)
	_expect(plot != null, "scout: can create fixture plot")
	if plot != null:
		var saved := "{\"existing\": true}"
		plot.store_string(saved)
		plot.close()
		var repeated := {"id": "repeated", "open": true, "line": [0.0, 0.0],
			"gates": [[10.4, 0.0], [0.0, 0.0], [10.4, 0.0]]}
		var result := CourseScout._survey([repeated], graph, {}, path)
		_expect(result != 0, "scout: repeated directed edge fails the command")
		_expect(FileAccess.get_file_as_string(path) == saved, "scout: rejected route leaves its existing plot intact")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	map.free()

	var way: Array = []
	for i in 10:
		way.append([Vector2(i * 4.0, 0.0), 4.0])
	for i in range(1, 4):
		way.append([Vector2(36.0, i * 4.0), 4.0])
	var bends := CourseScout._bends(way, true)
	_expect(not bends.is_empty() and bends[0].begins_with("90R@"),
		"scout: a right angle near the sprint finish uses only sprint points")

	var straight: Array = [[Vector2.ZERO, 4.0], [Vector2(12.0, 0.0), 4.0]]
	var split := straight.duplicate()
	straight.append_array([[Vector2(12.0, 0.0), 2.0], [Vector2(28.0, 0.0), 2.0]])
	for i in range(12, 28):
		split.append_array([[Vector2(i, 0.0), 2.0], [Vector2(i + 1, 0.0), 2.0]])
	var tail := [[Vector2(28.0, 0.0), 4.0], [Vector2(48.0, 0.0), 4.0]]
	straight.append_array(tail)
	split.append_array(tail)
	var widths := CourseScout._widths(straight, true)
	var split_widths := CourseScout._widths(split, true)
	_expect(widths["tight"] == PackedStringArray(["4.0 m for 16 m @12"]) and widths["tight"] == split_widths["tight"],
		"scout: splitting a straight into short edges preserves narrow-run start and distance")
	_expect((split_widths["wide"] as Vector3).y == 8.0 and widths["wide"] == split_widths["wide"],
		"scout: width percentiles are weighted by distance, not sample density")
	if _problems == before:
		print("check_closed_race: course scout fixtures OK")


func _lies(c: ClosedCourse, row: Dictionary) -> void:
	_expect(c.error == "", "C1 %s" % c.error)
	var said := float(row["length"])
	_expect(absf(c.length - said) < said * LENGTH, "C1 %s: a lap of %.0f m, %.0f written down" % [c.id, c.length, said])
	_notes.append("%s %.0f m, %d streets shut" % [c.id, c.length, c.shut.size()])


func _closed(c: ClosedCourse) -> void:
	var was := _graph.e_shut.duplicate()
	var on: Dictionary[int, bool] = {}
	for e in c.edges:
		on[_graph.e_a[e]] = true
	_graph.close_streets(c.shut)
	for n in on:
		for e in _graph.node_out[n]:
			_expect(e in c.edges or _graph.closed.has(e), "C2 %s: %s (edge %d) leaves the course" % [c.id, _graph.e_name[e], e])
	# Off the course nothing finds a way to the line; on it everything does.
	var dist := _graph.distances_to(c.line_node, INF, false)
	var leaks := 0
	for n in dist.size():
		if dist[n] < INF and not on.has(n):
			leaks += 1
	_expect(leaks == 0, "C2 %s: %d junctions off the course reach it" % [c.id, leaks])
	for n in on:
		_expect(dist[n] < c.length, "C2 %s: junction %d of the course does not reach the line" % [c.id, n])
	_graph.open_streets()
	_expect(_graph.e_shut == was and _graph.closed.is_empty(), "C2 %s: the streets are not as they were once opened" % c.id)


func _barred(c: ClosedCourse) -> void:
	var barred: Dictionary[int, bool] = {}
	for b in c.barriers:
		barred[b["edge"]] = true
		if _graph.e_reverse[b["edge"]] >= 0:
			barred[_graph.e_reverse[b["edge"]]] = true
		_expect(c.from_loop(b["at"]) > 0.0, "C3 %s: the barrier on %s stands on the course" % [c.id, _graph.e_name[b["edge"]]])
	for e in c.shut:
		var r := _graph.e_reverse[e]
		_expect(barred.has(e) or (r >= 0 and r in c.edges), "C3 %s: no barrier on %s (edge %d)" % [c.id, _graph.e_name[e], e])
	for g: Array in c.grid(RaceCast.table().size() + 1):
		var p := c.pose(g).origin
		_expect(g[0] in c.edges and c.from_loop(Vector2(p.x, p.z)) < 0.0, "C3 %s: a grid place is off the start's street" % c.id)


## With rails: both lines are there, closed, and keep off the lanes the race is driven on (a map or a course
## changed under them: bake them again with tools/bake_course_rails.gd).
func _railed(c: ClosedCourse, row: Dictionary) -> void:
	if not bool(row.get("rails", false)):
		return
	_expect(not c.rail_left.is_empty() and not c.rail_right.is_empty(), "C3 %s: no rails of version %d in %s" % [c.id, c.version, ClosedCourse.RAILS])
	var way := c.driven(2.0)
	_expect(CourseScene.sharp_bends(c).size() >= c.gate_nodes.size(), "C3 %s: %d bends have warning boards" % [c.id, CourseScene.sharp_bends(c).size()])
	for side: float in [-1.0, 1.0]:
		var before := -1.0
		var line: PackedVector2Array = c.rail_left if side < 0.0 else c.rail_right
		var n := way.size()
		for i in range(0, n, 2):
			# How far the rail is off the middle of the road, where the road is straight.
			var at: Vector2 = way[i][0]
			var ahead := ((way[(i + 1) % n][0] as Vector2) - (way[posmod(i - 1, n)][0] as Vector2)).normalized()
			var straight := true
			for k: int in [-8, -4, 4, 8]:
				straight = straight and absf(ahead.angle_to((way[posmod(i + k + 1, n)][0] as Vector2) - (way[posmod(i + k - 1, n)][0] as Vector2))) < 0.06
			var off := INF
			for k in line.size():
				off = minf(off, Geometry2D.get_closest_point_to_segment(at, line[k], line[(k + 1) % line.size()]).distance_to(at))
			if before > 0.0 and straight:
				_expect((before - off) / 4.0 < RAIL_SLOPE, "C3 %s: the rail turns %.2f m a metre into the road at %s" % [c.id, (before - off) / 4.0, at])
			before = off if straight else -1.0
	for line: PackedVector2Array in [c.rail_left, c.rail_right]:
		var near := INF
		for i in line.size():
			var b := line[(i + 1) % line.size()]
			_expect(line[i].distance_to(b) < 8.0, "C3 %s: a hole in the rail at %s" % [c.id, line[i]])
			for w: Array in way:
				near = minf(near, line[i].distance_to(w[0]) - float(w[1]))
		_expect(near > RAIL_NEAR, "C3 %s: a rail comes %.1f m over the edge of the road" % [c.id, -near])


## C3b: a course's street level (street_level.gd, race_things.gd) stands where it belongs: every front looks at
## the road from behind the rail, nothing but the things to knock over is on the road, a mast hit by a car goes
## over and stands again once the car is far, and so does a cone.
func _street(c: ClosedCourse) -> void:
	var data := StreetLevel.read(c.id)
	if data.is_empty():
		return
	_record(c.id, data)
	if not _words(c, data):
		return
	_clear(c, data)
	_trees(c)
	for f: Dictionary in data["houses"]:
		var from := Vector2(f["from"][0], f["from"][1])
		var to := Vector2(f["to"][0], f["to"][1])
		var mid := (from + to) * 0.5
		var out := Vector2(-(to - from).y, (to - from).x).normalized()
		var road := c.pose(c.spot(c.along(mid))).origin
		# `side`: a yard's or an end wall, which the driver sees along the street and not from in front of it.
		_expect(bool(f.get("side", false)) or out.dot(Vector2(road.x, road.z) - mid) > 0.0, "C3b %s: \"%s\" has its back to the road" % [c.id, f["street"]])
		# The drawn front, half a metre off the lanes (behind the rail: `_clear`).
		var face := out * StreetLevel.THICK
		_expect(minf(c.from_loop(from + face), minf(c.from_loop(mid + face), c.from_loop(to + face))) > 0.5, "C3b %s: \"%s\" stands on the road" % [c.id, f["street"]])
	# Where there is no rail the houses close the road: straight out from the rail's line there is a front, no
	# further than the ends' blocks reach.
	for row: Array in data.get("open", []):
		var m := float(row[1])
		while m <= float(row[2]):
			var r := StreetLevel.rail_at(c, m, float(row[0]))
			var foot: Vector2 = r[0]
			var reach := foot + (r[1] as Vector2) * (maxf(float(row[3]), float(row[4])) + 2.0)
			var shut := false
			for f: Dictionary in data["houses"]:
				shut = shut or Geometry2D.segment_intersects_segment(foot, reach, Vector2(f["from"][0], f["from"][1]), Vector2(f["to"][0], f["to"][1])) != null
			_expect(shut, "C3b %s: no house closes the open stretch at %.0f m" % [c.id, m])
			m += 1.0
	_lens(c, data)
	_parked(c, data)
	_barrier(c)
	_hint_holds()
	var flat := func(_x: float, _z: float) -> float: return 0.0
	var things := RaceThings.new()
	things.build(data["loose"], c, flat)
	root.add_child(things)
	for m in things.masts:
		_expect(c.from_loop(Vector2(m.home.x, m.home.z)) > -2.2, "C3b %s: a mast stands in the middle of the road at %s" % [c.id, m.home])
	var home: Vector3 = things.masts[0].home
	var cone: Vector3 = things.cones.boxes[0].at
	var away := home + Vector3(0, 0, 500)
	things.step(1.0 / 60.0, null, [[home, Vector2(15, 0)], [cone, Vector2(0, 15)]])
	_expect(things.masts[0].down, "C3b %s: a car went through a mast" % c.id)
	for i in 180:
		things.step(1.0 / 60.0, null, [[home + Vector3(30, 0, 0), Vector2(15, 0)], [cone + Vector3(30, 0, 0), Vector2(15, 0)]])
	_expect(things.masts[0].angle >= RaceThings.LYING, "C3b %s: the mast hangs at %.2f" % [c.id, things.masts[0].angle])
	_expect(things.cones.boxes[0].at.distance_to(cone) > 1.0, "C3b %s: a car went through a cone" % c.id)
	for i in 180:
		things.step(1.0 / 60.0, null, [[away, Vector2(15, 0)]])
	_expect(not things.masts[0].down and things.masts[0].foot == home, "C3b %s: the mast is not up for the next lap" % c.id)
	_expect(things.cones.boxes[0].at.distance_to(cone) < 0.05, "C3b %s: the cone is not back for the next lap" % c.id)
	things.free()


## C3d, the parked cars: each is a car we have, stands behind the rail and before the houses, in no other car and in no tree, not
## in a side street's mouth, and with its wheels on the ground on a slope too.
func _parked(c: ClosedCourse, data: Dictionary) -> void:
	var hill := func(x: float, z: float) -> float: return x * 0.05 - z * 0.03
	var feet: Array[PackedVector2Array] = []
	for row: Array in data.get("parked", []):
		var who := "C3d %s: the %s parked at %s m, side %s," % [c.id, row[0], row[1], row[2]]
		if not str(row[0]) in ShowCars.ids():
			_expect(false, who + " is no car of data/show_cars")
			continue
		var at := StreetLevel.parked_at(row, c, hill)
		var box := ShowCars.mesh(str(row[0]), str(row[5])).get_aabb()
		var foot := PackedVector2Array()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := at * Vector3(q.x * box.size.x * 0.44, 0.0, q.y * box.size.z * 0.48)
			foot.append(Vector2(p.x, p.z))
			var wheel := at * Vector3(q.x * StreetLevel.WHEELS.x, 0.0, q.y * StreetLevel.WHEELS.y)
			_expect(absf(wheel.y - float(hill.call(wheel.x, wheel.z)) - StreetLevel.PARKED_UP) < 0.03, who + " has a wheel off the ground")
			_expect(_inside(foot[-1], c.rail_left) == _inside(foot[-1], c.rail_right), who + " reaches over the rail")
		for b in c.barriers:
			_expect(Vector2(at.origin.x, at.origin.z).distance_to(b["at"]) > 5.0, who + " stands in a side street's mouth")
		for f: Dictionary in data["houses"]:
			for k in 4:
				_expect(Geometry2D.segment_intersects_segment(foot[k], foot[(k + 1) % 4], Vector2(f["from"][0], f["from"][1]), Vector2(f["to"][0], f["to"][1])) == null,
						who + " stands in \"%s\"" % f["street"])
		for other in feet:
			_expect(Geometry2D.intersect_polygons(foot, other).is_empty(), who + " stands in another car")
		for s: Array in data["stands"]:
			if str(s[0]) in ["lime", "archtree", "oldplane", "plane", "tree", "baretree", "crook", "lamp"] and int(s[2]) == int(row[2]) and absf(float(s[1]) - float(row[1])) < 8.0:
				var r := StreetLevel.rail_at(c, float(s[1]), float(s[2]))
				_expect(not Geometry2D.is_point_in_polygon(r[0] + r[1] * float(s[3]), foot), who + " stands in a %s" % s[0])
		feet.append(foot)


## C3f, the hint line: with three cars door to door, the nearest one another every tenth of a second, a name stays long enough to be
## read; a rival that is passed is never said to be ahead.
func _hint_holds() -> void:
	var r := ClosedRace.new()
	r.session = Session.new()
	var list: Array[Session.Entrant] = []
	for who: String in ["me", "kosa", "iskra"]:
		var x := Session.Entrant.new()
		x.name = who
		list.append(x)
	var me := list[0]
	r.me = me
	me.left = 500.0
	var was := []
	var told := 0
	for i in 40:
		r.race_t = i * 0.1
		list[1].left = 500.0 - (6.0 if i % 2 == 0 else 9.0)
		list[2].left = 500.0 - (9.0 if i % 2 == 0 else 6.0)
		var order: Array = [list[2], list[1], me] if i % 2 == 0 else [list[1], list[2], me]
		r._hint_line(["ahead", order[1]], 2, order, 20.0)
		if r._told != was:
			told += 1
			was = r._told.duplicate()
	_expect(told <= 4, "C3f: the hint line names another rival %d times in 4 s" % told)
	list[1].left = 510.0
	list[2].left = 520.0
	r._hint_line(["behind", list[1]], 0, list, 20.0)
	_expect(r._told == ["behind", list[1]], "C3f: the hint line says a rival is ahead that was passed")
	r.free()


## C3e, the barrier's foot: over a bumpy street it never sinks more than SUNK, and shows no step a driver would see.
func _barrier(c: ClosedCourse) -> void:
	for line: PackedVector2Array in [c.rail_left, c.rail_right]:
		var outs := PackedVector2Array()
		outs.resize(line.size())
		var bumpy := func(p: Vector2) -> float: return p.x * 0.03 + (0.14 if posmod(int(p.y / 7.0), 3) == 0 else 0.0)
		var feet := Barrier.feet(line, outs, bumpy)
		for i in line.size():
			var on := (i + 1) % line.size()
			_expect(feet[i] >= float(bumpy.call(line[i])) - Barrier.SUNK - 0.001, "C3e %s: the barrier sinks at %s" % [c.id, line[i]])
			_expect(absf(feet[on] - feet[i]) < 0.03 * line[i].distance_to(line[on]) + 0.1, "C3e %s: a step of %.2f m in the barrier at %s" % [c.id, feet[on] - feet[i], line[i]])


## C3b, the files: every included one is there, holds only the lists `read` merges, and all its rows arrive.
func _record(id: String, data: Dictionary) -> void:
	var dir := DirAccess.open(StreetLevel.DIR + id)
	if dir != null:
		for file: String in dir.get_files():
			_expect(id + "/" + file.get_basename() in (JSON.parse_string(FileAccess.get_file_as_string(StreetLevel.DIR + id + ".json")) as Dictionary).get("include", []),
					"C3b %s: %s is not in its \"include\"" % [id, file])
	var lists := ["houses", "stands", "loose", "overhangs", "open", "parked"]
	var base: Variant = JSON.parse_string(FileAccess.get_file_as_string(StreetLevel.DIR + id + ".json"))
	var sum := {}
	var names: Array = [id]
	names.append_array(base.get("include", []))
	for part: String in names:
		var path := StreetLevel.DIR + part + ".json"
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_expect(got is Dictionary, "C3b %s: %s is missing or does not parse" % [id, path])
		if not got is Dictionary:
			continue
		for key: String in got:
			_expect(key in lists or key.begins_with("_") or (part == id and key in ["include", "finished", "cloths", "road", "tree_reach"]),
					"C3b %s: %s has \"%s\", which nothing reads" % [id, part, key])
		for key: String in lists:
			sum[key] = int(sum.get(key, 0)) + (got.get(key, []) as Array).size()
	for key: String in lists:
		_expect((data.get(key, []) as Array).size() == int(sum.get(key, 0)), "C3b %s: \"%s\" lost rows in the merge" % [id, key])


## The Nest's reed troughs by the start are the city's own solids and stand next to the barrier: the street side of each.
func _troughs() -> Array:
	var found: Array = []
	var site: Array = Nest.NEST_GROUND
	var from: Vector2 = site[0]
	var along := ((site[1] as Vector2) - from).normalized()
	for k in 6:
		var mid := Nest.NEST_TROUGH_U + Nest.NEST_TROUGH_STEP * k
		found.append([from + along * (mid - Nest.NEST_TROUGH_HALF), from + along * (mid + Nest.NEST_TROUGH_HALF), Nest.NEST_TROUGH_OUT + 0.36, "a trough of The Nest"])
	return found


## C3b, the rows: each house is complete and its openings fit, each word is one the code draws, each sign's
## letters are in the pixel font and name nothing on the brand denylist. False: a row would break the drawing.
func _words(c: ClosedCourse, data: Dictionary) -> bool:
	var sound := true
	var places := Places.new()
	var deny: Array[String] = places._denylist()
	places.free()
	_expect(not deny.is_empty(), "C3b %s: no brand denylist" % c.id)
	var flat := func(_x: float, _z: float) -> float: return 0.0
	var squeezed := 0
	var heavy := PackedStringArray()
	for f: Dictionary in data["houses"]:
		var who := "C3b %s: \"%s\"" % [c.id, f.get("street", "?")]
		var hero := str(f.get("hero", ""))
		if not (f.has("from") and f.has("to") and f.has("gf") and f.has("h") and f.has("wall") and (hero != "" or (f.has("ground") and f.has("base")))):
			_expect(false, "%s lacks from, to, gf, h, wall, base or ground" % who)
			sound = false
			continue
		_expect(float(f["gf"]) > 0.0 and float(f["h"]) >= float(f["gf"]), "%s: heights %s under %s" % [who, f["h"], f["gf"]])
		_expect(hero in ["", "koszyki"], "%s: unknown hero \"%s\"" % [who, hero])
		var long := Vector2(f["from"][0], f["from"][1]).distance_to(Vector2(f["to"][0], f["to"][1]))
		var units: Array = f.get("ground", []) if hero == "" else []
		var sum := 0.0
		for u: Dictionary in units:
			sum += float(u.get("w", 0.0))
			if not str(u.get("k", "")) in UNITS:
				_expect(false, "%s: unknown ground unit \"%s\"" % [who, u.get("k", "")])
				sound = false
		_expect(hero != "" or sum > 0.0, "%s: its ground floor has no width" % who)
		for u: Dictionary in units:
			var k := str(u.get("k", ""))
			var w := float(u.get("w", 0.0)) * long / maxf(sum, 0.01)
			_expect(w > 0.0, "%s: a \"%s\" unit %.2f m wide" % [who, k, w])
			_goods(who, u)
			_known(who, u, "top", HEADS)
			if k in ["wall", "open"]:
				continue
			# The opening as street_level.gd `_unit` takes it: none, and the unit is drawn as bare wall.
			var wide: float = {"win": 1.4, "door": 1.25, "shop": w - 0.7, "gate": w - 0.9, "garage": w - 0.9, "arcade": w - 0.8, "glass": w - 0.12, "passage": w - 0.7}.get(k, 0.0)
			var open := float(u.get("open", wide))
			_expect(minf(open, w - 0.2) > 0.0, "%s: a \"%s\" unit %.2f m wide has no room for its opening" % [who, k, w])
			squeezed += int(u.has("open") and open > w - 0.2 + 0.005)
		for u: Dictionary in f.get("shops", []):
			_goods(who, u)
		_known(who, f, "heads", HEADS)
		for row: Dictionary in f.get("balconies", []) + f.get("ledges", []):
			_known(who, row, "front", FRONTS)
		for z: Dictionary in f.get("zones", []):
			_known(who, z, "look", LOOKS)
			_known(who, z, "front", FRONTS)
			_known(who, z, "heads", HEADS)
			for row: Dictionary in z.get("balconies", []):
				_known(who, row, "front", FRONTS)
		for e: Dictionary in f.get("extras", []):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			Parts.extra(st, Transform3D.IDENTITY, e, 1.0)
			_expect(_tris(st) > 0, "%s: extra \"%s\" draws nothing" % [who, e.get("k", "")])
			_known(who, e, "front", FRONTS)
			_known(who, e, "top", HEADS)
			for line in e.get("text", []):
				_text(who, str(line), deny)
			if e.has("text"):
				_text(who, " ".join(PackedStringArray(e["text"])), deny)
		for s: Dictionary in f.get("signs", []):
			var mark := str(s.get("mark", ""))
			if mark != "" and not mark in SIGN_MARKS:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				Parts.mark(st, Transform3D.IDENTITY, mark, float(s["w"]), float(s["h"]))
				_expect(_tris(st) > 0, "%s: sign mark \"%s\" draws nothing" % [who, mark])
			_expect(mark == "" or not bool(s.get("blade", false)), "%s: a blade sign drops its mark \"%s\"" % [who, mark])
			var all := PackedStringArray()
			for line: Array in s.get("text", []):
				all.append(str(line[0]))
				_text(who, str(line[0]), deny)
			_text(who, " ".join(all), deny)
		if sound:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			StreetLevel.add_house(st, f, flat)
			var n := _tris(st)
			if n > HOUSE_TRIS:
				heavy.append("%s (%d)" % [f.get("street", "?"), n])
	for row: Array in data["stands"]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		StreetLevel.add_stand(st, row, c, flat)
		_expect(_tris(st) > 0, "C3b %s: stand \"%s\" at %s m draws nothing" % [c.id, row[0], row[1]])
	for row: Array in data["loose"]:
		if not str(row[0]) in LOOSE:
			_expect(false, "C3b %s: unknown loose thing \"%s\"" % [c.id, row[0]])
			sound = false
	if squeezed > 0:
		print("  note: %s: %d openings are wider than their unit and are drawn narrower" % [c.id, squeezed])
	if not heavy.is_empty():
		print("  WARN %s: %d houses over %d triangles:\n    %s" % [c.id, heavy.size(), HOUSE_TRIS, "\n    ".join(heavy)])
	return sound


func _known(who: String, row: Dictionary, key: String, words: Array) -> void:
	_expect(not row.has(key) or str(row[key]) in words, "%s: unknown %s \"%s\"" % [who, key, row.get(key)])


func _goods(who: String, u: Dictionary) -> void:
	var goods := str(u.get("goods", ""))
	_expect(goods in ["", "dark", "painting"] or goods in Parts.GOODS, "%s: unknown goods \"%s\"" % [who, goods])


func _text(who: String, text: String, deny: Array[String]) -> void:
	_expect(PixelFont.missing(text) == "", "%s: \"%s\" has letters the pixel font lacks: %s" % [who, text, PixelFont.missing(text)])
	var hit: String = Places._deny_hit(text, deny)
	_expect(hit == "", "%s: \"%s\" shows \"%s\" (brand_denylist.json)" % [who, text, hit])


static func _tris(st: SurfaceTool) -> int:
	var arrays := st.commit_to_arrays()
	var index: Variant = arrays[Mesh.ARRAY_INDEX]
	if index != null and not (index as PackedInt32Array).is_empty():
		return (index as PackedInt32Array).size() / 3
	var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
	return 0 if verts == null else (verts as PackedVector3Array).size() / 3


## C3b, the walls: no front, no balcony's solid and no overhang reaches into the strip between the rails.
func _clear(c: ClosedCourse, data: Dictionary) -> void:
	if c.rail_left.is_empty():
		return
	var lines: Array = []  # [from, to, metres out of that line, what]
	for f: Dictionary in data["houses"]:
		var deep := StreetLevel.THICK
		for out: Vector3 in StreetLevel.juts(f):
			deep = maxf(deep, out.x)
		lines.append([Vector2(f["from"][0], f["from"][1]), Vector2(f["to"][0], f["to"][1]), deep, f.get("street", "?")])
	for own: Array in _troughs():
		lines.append(own)
	for row: Dictionary in data.get("overhangs", []):
		var line: Array = row["line"]
		for i in line.size() - 1:
			lines.append([Vector2(line[i][0], line[i][1]), Vector2(line[i + 1][0], line[i + 1][1]), float(row["out"]), row.get("house", "?")])
	var said := {}
	for l: Array in lines:
		var from: Vector2 = l[0]
		var to: Vector2 = l[1]
		var off := Vector2(-(to - from).y, (to - from).x).normalized() * float(l[2])
		var n := maxi(1, ceili(from.distance_to(to) / 0.5))
		var worst := 0.0
		var at := Vector2.ZERO
		for i in n + 1:
			var p := from.lerp(to, float(i) / n) + off
			# One rail runs inside the other: the strip is inside exactly one of them.
			if _inside(p, c.rail_left) == _inside(p, c.rail_right):
				continue
			var near := INF
			for rail: PackedVector2Array in [c.rail_left, c.rail_right]:
				for k in rail.size():
					near = minf(near, p.distance_to(Geometry2D.get_closest_point_to_segment(p, rail[k], rail[(k + 1) % rail.size()])))
			if near > worst:
				worst = near
				at = p
		if worst > IN_RAILS and not said.has(l[3]):
			said[l[3]] = true
			_expect(false, "C3b %s: \"%s\" stands %.2f m inside the rails at (%.1f, %.1f)" % [c.id, l[3], worst, at.x, at.y])


## Whether `p` lies inside the closed `line`, by the crossings to its right (Geometry2D.is_point_in_polygon
## answers wrong for a point here and there along a rail).
static func _inside(p: Vector2, line: PackedVector2Array) -> bool:
	var inside := false
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		if (a.y > p.y) != (b.y > p.y) and p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x):
			inside = not inside
	return inside


class TreeMap extends Node3D:
	var leaf_material: ShaderMaterial
	var cut_materials: Array = []
	var fade_materials: Array = []


## The course's scene with the trees' places kept here: headless, a MultiMesh keeps none.
class TreeScene extends "res://scripts/closed_course_scene.gd":
	var trees: Array[Transform3D] = []

	func _tree_at(_mm: MultiMesh, i: int) -> Transform3D:
		return trees[i]

	func _put_tree(_mm: MultiMesh, i: int, at: Transform3D) -> void:
		trees[i] = at


## C3b, the graphics level: the set's thin parts are pieces of their own, without shadows and
## drawn only as near as `lens_fine` says; no level draws anything of the set nearer than the level below it, and the set follows a step of Auto's.
func _detail(c: ClosedCourse, scene: CourseScene) -> void:
	_expect(not scene._fine.is_empty(), "C3b %s: the set has no thin parts of its own" % c.id)
	_expect(scene._unmade.is_empty() and FineParts.tools.is_empty(), "C3b %s: the set's building was not closed" % c.id)
	for n in scene._fine:
		_expect(n.mesh != null and n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "C3b %s: a thin part casts a shadow or has no mesh" % c.id)
	var was := Tiers.level
	var last: Dictionary[String, float] = {}
	for level in Tiers.QUALITY.size():
		Tiers.level = level
		scene._process(0.0)
		for key: String in ["lens_fine", "lens_street", "lens_people", "lens_parked"]:
			_expect(CourseScene.reach(key) >= float(last.get(key, 1.0)), "C3b: %s reaches less at %s than one level down" % [key, Tiers.QUALITY[level]["name"]])
			last[key] = CourseScene.reach(key)
		for n in scene._fine:
			_expect(n.visibility_range_end > last["lens_fine"] and n.visibility_range_end < last["lens_fine"] + FineParts.CELL * 2.0,
					"C3b %s: a thin part is drawn to %.0f m at %s" % [c.id, n.visibility_range_end, Tiers.QUALITY[level]["name"]])
	_expect(is_equal_approx(last["lens_fine"], 150.0), "C3b: Max's thin parts must use the 150 m street reach")
	Tiers.level = was
	scene._process(0.0)


## C3b, the town's trees: with the race on, a crown beside the course is scaled to nothing and one far away is
## left; off again, both are as before.
func _trees(c: ClosedCourse) -> void:
	if c.rail_left.is_empty():
		return
	var map := TreeMap.new()
	map.leaf_material = ShaderMaterial.new()
	map.leaf_material.shader = Shader.new()
	map.cut_materials = [map.leaf_material]
	var solids := Node3D.new()
	var scene := TreeScene.new()
	for n: Node in [map, solids, scene]:
		root.add_child(n)
	scene.build(c, map, Models.material(), solids)
	# From above the lens is farther than the graphics level's reach: a run it doesn't draw is a wall nobody sees.
	for above: bool in [true, false]:
		scene.seen_from(above)
		for tree in scene._crowns:
			_expect(tree.visible == not above, "C3b %s: a crown over the road hides the car from above, or is missing from behind" % c.id)
		for run in scene._runs:
			_expect((run.visibility_range_end == 0.0) == above, "C3b %s: the street seen %s is drawn to %.0f m" % [c.id, "from above" if above else "from behind",
					run.visibility_range_end])
	_detail(c, scene)
	var near := c.rail_left[0]
	var far := near
	for p: Vector2 in c.rail_left:
		far = far.max(p)
	far += Vector2(500.0, 500.0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 2
	var was: Array[Transform3D] = []
	for p: Vector2 in [near, far]:
		was.append(Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(p.x, 3.0, p.y)))
	scene.trees.assign(was)
	mm.custom_aabb = AABB(Vector3(near.x, 0, near.y), Vector3.ZERO).expand(Vector3(far.x, 6.0, far.y)).grow(2.0)
	var sector := Node3D.new()
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = mm
	batch.material_override = map.leaf_material
	sector.add_child(batch)
	map.add_child(sector)
	scene.show_course(true)
	scene._process(1.0)
	_expect(scene.trees[0].basis.get_scale().length() < 0.01, "C3b %s: a tree beside the course stands through the race" % c.id)
	_expect(scene.trees[1].is_equal_approx(was[1]), "C3b %s: a tree far from the course was taken" % c.id)
	# A lamp of the town's in the race lane goes behind the barrier, one behind it stays.
	for side: float in [-1.0, 1.0]:
		for m: float in [c.length * 0.1, c.length * 0.45, c.length * 0.9]:
			var r := StreetLevel.rail_at(c, m, side)
			var post := (r[0] as Vector2) - (r[1] as Vector2) * 0.8
			var by := scene._off_course(post)
			_expect((post + by - (r[0] as Vector2)).dot(r[1]) > 0.2, "C3b %s: a lamp of the town's stands in the race lane at %.0f m" % [c.id, m])
			_expect(scene._off_course((r[0] as Vector2) + (r[1] as Vector2) * 1.0) == Vector2.ZERO, "C3b %s: a lamp behind the barrier at %.0f m was moved" % [c.id, m])
	# The sector goes out and comes in again with the same MultiMesh, as the prebuilt city's do.
	var again := Node3D.new()
	var twin := batch.duplicate() as MultiMeshInstance3D
	twin.multimesh = mm
	again.add_child(twin)
	map.add_child(again)
	scene._process(1.0)
	scene.show_course(false)
	for i in 2:
		_expect(scene.trees[i].is_equal_approx(was[i]), "C3b %s: tree %d is not back after the race" % [c.id, i])
	for n: Node in [scene, solids, map]:
		n.free()


## The lens behind the car stays in the street, whichever way the car points: no wall between it and the car but for
## a car that all but touches one (eye_view.gd pulls it in there). On the pavement of a stretch without a rail, and
## on the road all round the lap.
func _lens(c: ClosedCourse, data: Dictionary) -> void:
	var race := ClosedRace.new()
	race.course = c
	# A change of the graphics level during the race sets the town's people anew: nobody on the course, and the new
	# number comes back after it.
	race._life = Folk.new()
	race._crowds = Folk.new()
	race._was = {"life": 1.0, "crowds": 1.0}
	race._life.amount = 0.5
	race._crowds.amount = 0.5
	race._hush()
	_expect(race._life.amount == 0.0 and race._crowds.amount == 0.0 and race._was == {"life": 0.5, "crowds": 0.5}, "C3b %s: a change of the graphics level brings people onto the course" % c.id)
	race._life.free()
	race._crowds.free()
	race._was = {}
	var car := RaceCar.new()
	root.add_child(car)
	race.car = car
	for m in range(0, int(c.length), 10):
		var pose := c.pose(c.spot(float(m)))
		var mid := Vector2(pose.origin.x, pose.origin.z)
		for turn in 16:
			car.position = Vector3(mid.x, 0.0, mid.y)
			car.rotation.y = turn * TAU / 16.0
			race._look_back = false
			var yaw := deg_to_rad(race._look())
			var way := pose.basis.get_euler().y
			var bend := absf(wrapf(c.pose(c.spot(fposmod(m + 14.0, c.length))).basis.get_euler().y - c.pose(c.spot(fposmod(m - 14.0, c.length))).basis.get_euler().y, -PI, PI))
			if bend < 0.2:
				_expect(absf(sin(yaw - way)) * EyeView.HIGH_BACK < LENS_SIDE, "C3b %s: at %d m the lens stands %.1f m across the street, the car turned %d°" % [c.id, m, absf(sin(yaw - way)) * EyeView.HIGH_BACK, turn * 22])
	for row: Array in data.get("open", []):
		var m := float(row[1]) + 8.0
		while m < float(row[2]) - 8.0:
			var r := StreetLevel.rail_at(c, m, float(row[0]))
			for out: float in [-3.0, 0.0, 1.5, 3.0]:
				var at: Vector2 = (r[0] as Vector2) + (r[1] as Vector2) * out
				for turn in 8:
					car.position = Vector3(at.x, 0.0, at.y)
					car.rotation.y = turn * TAU / 8.0
					var yaw := deg_to_rad(race._look())
					var lens := at + Vector2(sin(yaw), cos(yaw)) * EyeView.HIGH_BACK
					for f: Dictionary in data["houses"]:
						var from := Vector2(f["from"][0], f["from"][1])
						var to := Vector2(f["to"][0], f["to"][1])
						var face := Vector2(-(to - from).y, (to - from).x).normalized() * StreetLevel.THICK
						_expect(Geometry2D.segment_intersects_segment(at, lens, from + face, to + face) == null,
								"C3b %s: the lens is in \"%s\" with the car at %.0f m, %.1f m out, turned %d°" % [c.id, f["street"], m, out, turn * 45])
			m += 6.0
	car.free()
	race.free()


func _ruler(c: ClosedCourse) -> void:
	var s := Session.new()
	s.lay(c, null, _bench.planner, _bench.cuts)
	var x := s.enter("walker")
	var before := x.left + 1.0
	var gates := 0
	var laps := 0
	var m := 0.0
	while m < c.length * c.laps + 20.0 and not x.home:
		s.clock = m
		var p := c.pose(c.spot(m)).origin
		var got := s.drive(x, p)
		gates += int(got == "gate")
		laps += int(got == "lap")
		_expect(x.left < before + 25.0, "C4 %s: %.0f m left after %.0f at %.0f m" % [c.id, x.left, before, m])
		before = x.left
		m += 4.0
	_expect(x.home and gates == c.gate_nodes.size() * c.laps and laps == c.laps - 1 and x.laps.size() == c.laps,
			"C4 %s: driven round: home %s, %d gates, %d laps" % [c.id, x.home, gates, x.laps.size()])
	# Round the wrong way a lap is worth the one gate that was next, and to and fro over the line nothing.
	# So a short race is home after as many wrong laps as it has gates: fewer must not do.
	var n := c.gate_nodes.size()
	var back := mini(3, c.laps * (n - 1))
	var y := s.enter("cheat")
	for k in back * int(c.length / 4.0):
		s.drive(y, c.pose(c.spot(-4.0 * k)).origin)
	_expect(not y.home and y.leg <= back * n / (n - 1), "C4 %s: the wrong way round took %d gates" % [c.id, y.leg])
	var z := s.enter("shuttle")
	for k in 200:
		s.drive(z, c.pose(c.spot(20.0 * sin(k * 0.3))).origin)
	_expect(not z.home and z.leg == 0 and z.laps.is_empty(), "C4 %s: to and fro over the line counted" % c.id)


func _races(c: ClosedCourse) -> void:
	for field: int in [3, 7]:
		var r := race(c, field, "average", int(c.town), 1)
		_expect(r["home"] == field, "C5 %s: %d of %d rivals home" % [c.id, r["home"], field])
		_expect(r["strayed"] == 0, "C5 %s: a rival drove off the course %d times" % [c.id, r["strayed"]])
		_expect(r["town_shut"] == 0, "C5 %s: a town car turned into a shut street %d times" % [c.id, r["town_shut"]])
		_expect(r["town"] > 0 or not c.town, "C5 %s: no town car was on the course" % c.id)
		_expect(r["places"], "C5 %s: the places are not one to %d in the order of the times" % [c.id, field + 1])
		_notes.append("%d rivals home in %.0f to %.0f s, the test player %.0f m from home a minute later" % [field, r["first"], r["last"], r["player_left"]])


## The most of a race two rivals may overlap and one may
## be off the road (shares of its time).
const OVERLAP := 0.02
const OFF := 0.03
## Behind the player's standing car: the longest one rival may stand (s), the most of it one may be in (m2), and the
## longest two may stand in each other (s).
const JAM := 30.0
const INTO := 1.0
const PILE := 5.0


func _fights(c: ClosedCourse) -> void:
	var changed := 0
	for draw: int in [1, 2]:
		# (The "pro" is home first and stops on the line: the rivals have to get round it.)
		var r := race(c, 3, "pro", 0, draw)
		changed += r["passes"]
		var time: float = r["last"]
		_expect(r["home"] == 3, "C5b %s: %d of 3 rivals got round the car on the line" % [c.id, r["home"]])
		if r["home"] == 3:
			_expect(r["rubs"] < time * OVERLAP, "C5b %s: two rivals were in each other for %.1f s of %.0f" % [c.id, r["rubs"], time])
			_expect(r["off"] < time * OFF, "C5b %s: a rival was off the road for %.1f s of %.0f" % [c.id, r["off"], time])
	_expect(changed > 0, "C5b %s: nobody changed places in two races" % c.id)
	_notes.append("%d places changed in 2 races" % changed)


## C5d: the most of its own pace a rival drives at, the most the field's paces differ (once it has settled, SETTLED s), the longest one
## stands with nothing in front of it (s), the most a nose turns in a metre driven (rad), and how far the rival on
## the clock may be from the first of the field with nobody to race (shares of its time).
const PACE_MOST := 1.2
const PACE_APART := 0.25
const SETTLED := 20.0
const STANDS := 1.0
const SPIN := 0.35
## The most speed a rival loses in one frame (m/s), and the seconds after the start in which C5f's rival is pushed.
const DEAD := 2.0
const PUSHED := Vector2(2.0, 5.0)
const REF := Vector2(0.92, 1.12)
## C5e: the first rival home and the player are this near (a share of the race).
const NEAR := 0.08


func _fits(c: ClosedCourse) -> void:
	for kind: String in ["average", "pro", "none"]:
		var r := race(c, 3, kind, 0, 1)
		var how := "%s, player \"%s\"" % [c.id, kind]
		_expect(r["home"] == 3, "C5d %s: %d of 3 rivals home" % [how, r["home"]])
		_expect(r["pace"] <= PACE_MOST, "C5d %s: a rival drove at %.2f of its pace" % [how, r["pace"]])
		_expect(r["apart"] <= PACE_APART, "C5d %s: the rivals' paces were %.2f apart" % [how, r["apart"]])
		_expect(r["stood"] <= STANDS, "C5d %s: a rival stood %.1f s on a free road" % [how, r["stood"]])
		_expect(r["dead"] <= DEAD, "C5d %s: a rival stopped dead: %s" % [how, r["dead at"]])
		_expect(r["spin"] <= SPIN, "C5d %s: a rival's nose turned %.2f rad in a metre" % [how, r["spin"]])
		if kind == "none":
			_expect(r["pushed"].y > r["pushed"].x + 3.0, "C5f %s: a rival pushed from behind went from %.1f to %.1f m/s" % [how, r["pushed"].x, r["pushed"].y])
			var by: float = r["first"] / r["ref"]
			_expect(by > REF.x and by < REF.y, "C5d %s: the first rival alone took %.2f of the clock's rival's time" % [how, by])
			continue
		_expect(absf(r["first"] / r["player"] - 1.0) < NEAR, "C5e %s: home in %.0f s, the first rival in %.0f" % [how, r["player"], r["first"]])
		if kind == "pro":
			_expect(r["place"] == 1, "C5e %s: place %d" % [how, r["place"]])
		else:
			_expect(r["place"] <= 3, "C5e %s: last" % how)
			_notes.append("a middling driver comes %d. in %.0f s, the rivals in %.0f to %.0f" % [r["place"], r["player"], r["first"], r["last"]])


## C5c: the player's car stands in the road with six rivals behind it: parked in the middle of the street, across it,
## and askew with room on one side. Everybody gets by and home, nobody waits for ever, and where a car fits beside it
## nobody drives through it (across a street that it fills they have to push past).
func _blocked(c: ClosedCourse) -> void:
	for how: Array in [[0.2, 0.0, 0.0, true], [0.3, 0.0, 90.0, false], [0.07, 1.2, 60.0, true]]:
		var spot := "%.0f:%.1f:%.0f" % [c.length * float(how[0]), how[1], how[2]]
		var r := race(c, 6, "stand:" + spot, 0, 1)
		var most := 0.0
		for who: String in r["jam"]:
			most = maxf(most, r["jam"][who])
		_expect(r["home"] == 6, "C5c %s: %d of 6 rivals home with the player's car at %s" % [c.id, r["home"], spot])
		_expect(most < JAM, "C5c %s: a rival stood %.0f s behind the player's car at %s" % [c.id, most, spot])
		_expect(r["deep"] < INTO or not how[3], "C5c %s: a rival drove %.1f m2 into the player's car at %s" % [c.id, r["deep"], spot])
		_expect(r["piled"] < PILE, "C5c %s: two rivals stood in each other for %.1f s, the player's car at %s" % [c.id, r["piled"], spot])
	_notes.append("6 rivals got by the player's car parked, across and askew in the road")


## C5g: the field's pace stands from HOLD of the race on, for good: a player who turns back past it doesn't move it.
func _held_pace() -> void:
	const LONG := 1000.0
	var ring := PackedVector2Array()
	var metres := PackedFloat32Array()
	for k in 100:
		ring.append(Vector2.from_angle(TAU * k / 100.0) * LONG / TAU)
		metres.append(LONG * k / 100.0)
	var kept: float = Session.RaceGrade.last
	var grade := Session.RaceGrade.new()
	for lap in 2:  # (the second race moves again)
		Session.RaceGrade.last = Session.RaceGrade.START
		grade.lay(ring, metres, LONG, 1)
		var clock := 0.0
		var at := 0.0
		while at < LONG * (Session.RaceGrade.HOLD + 0.02):
			at += 24.0 * DT
			clock += DT
			grade.tick(clock, DT, LONG - at, 24.0)
		var stands: float = grade.now
		_expect(stands != Session.RaceGrade.START, "C5g: the pace never moved in race %d" % (lap + 1))
		for step: float in [-20.0, 5.0]:
			for k in roundi(15.0 / DT):
				at += step * DT
				clock += DT
				grade.tick(clock, DT, LONG - at, absf(step))
		_expect(at < LONG * Session.RaceGrade.HOLD and grade.now == stands, "C5g: the pace moved from %.3f to %.3f after the player turned back" % [stands, grade.now])
	Session.RaceGrade.last = kept


func _cast() -> void:
	var table := RaceCast.table()
	_expect(table.size() >= 7, "C8: only %d drivers" % table.size())
	for id: String in table:
		var row: Dictionary = table[id]
		_expect(int(row["club"]) >= 0 and int(row["club"]) < Ladder.CLUB.size(), "C8 %s: no club racer %s" % [id, row["club"]])
		var size := RaceCast.size(id)
		_expect(size.x > 1.2 and size.x < 2.2 and size.z > 2.5 and size.z < 6.0, "C8 %s: a car of %s m" % [id, size])
		for key: String in row["craft"]:
			_expect(RaceCraft.PLAIN.has(key), "C8 %s: no trait \"%s\"" % [id, key])
		for key: String in row.get("skill", {}):
			_expect(Ladder.club(int(row["club"])).has(key), "C8 %s: no skill \"%s\"" % [id, key])
	for row: Dictionary in ClosedCourse.table():
		for id: String in row.get("field", []):
			_expect(table.has(id), "C8 %s: \"%s\" races there and is not in the cast" % [row["id"], id])
	_notes.append("%d drivers" % table.size())


## One race headless: `field` rivals, test player `kind` (race_bench.gd; "none"), traffic level, draw.
func race(c: ClosedCourse, field: int, kind: String, level: int, draw: int) -> Dictionary:
	seed(draw)
	_graph.clock = 0.0
	_graph.close_streets(c.shut)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = FollowCamera.DEFAULT_SIZE
	root.add_child(cam)
	var traffic: Node3D = Traffic.new()
	traffic.active_recovery = true
	traffic.commit_preview = true
	traffic.race_debug = "--trace" in OS.get_cmdline_user_args()
	root.add_child(traffic)
	traffic.setup(_graph, _bench._map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.crazy_target = 0
	traffic.spawning = level > 0
	traffic.density = ClosedRace.Settings.TRAFFIC[level]
	traffic._rng.seed = 2026 + draw
	var s := Session.new()
	Session.RaceGrade.last = _grade  # (each race by itself, whatever ran before)
	s.lay(c, traffic, _bench.planner, _bench.cuts)
	var spots := c.grid(field + 1)
	var nodes: Array[Node3D] = []
	var who := RaceCast.field(c.field, field)
	for k in field:
		var node := Node3D.new()
		root.add_child(node)
		nodes.append(node)
		var d = traffic.add_node_driver(node, RaceCast.size(who[k]), spots[k][0], spots[k][1], spots[k][2])
		d.held = true
		s.enter_racer(d, who[k], RaceCast.skill(who[k]), Ladder.CLUB_PACE,
				{"top": Ladder.class_top(0, 0), "dice": hash("%s/%d" % [who[k], draw]), "from": spots[k][0], "craft": RaceCast.craft(who[k])})
	var mine: Array = spots[field]
	var ghost = null
	var me: Session.Entrant = null
	# "stand:M:LAT:DEG": the player's car stands M m round the lap, LAT m right of the road's middle, turned DEG.
	var stands := Vector3.ZERO
	var stands_yaw := 0.0
	if kind.begins_with("stand:"):
		var how := kind.split_floats(":")
		var way := c.pose(c.spot(how[1]))
		var x_axis := way.basis.x.normalized()
		me = s.enter("player")
		s.craft.see(me.car, Vector2(way.origin.x, way.origin.z), 0.0)
		stands = way.origin + x_axis * (how[2] - me.car.lat)
		stands_yaw = way.basis.get_euler().y + deg_to_rad(how[3])
	elif kind != "none":
		ghost = traffic.add_ghost(mine[0], mine[1], mine[2])
		ghost.held = true
		me = s.enter("player")
		# The test player looks for a way past like anybody (the traffic alone would never leave a one-lane street's line).
		s.craft.leave(me.car)
		me.car = s.craft.enter(ghost, {}, 1000 + draw)
	s.prepare()
	traffic.turned_back.connect(func(d) -> void: s.turned_back(d))
	traffic.hop_refused.connect(func(d) -> void: s.hop_refused(d))
	var out := {"home": 0, "strayed": 0, "town_shut": 0, "town": 0, "leads": 0, "player": -1.0, "reset": 0, "passes": 0, "beside": 0.0, "rubs": 0.0, "off": 0.0, "fight": 0.0, "mistakes": 0, "jam": {}, "deep": 0.0, "by": 0.0, "piled": 0.0, "pace": 0.0, "apart": 0.0, "stood": 0.0, "spin": 0.0, "dead": 0.0, "pushed": Vector2.ZERO, "dead at": "", "ref": s.grade.ref(c.length * c.laps)}
	var over := {}  # who was in front of whom
	var t := -2.0
	var tick := 0.0
	var leader: Session.Entrant = null
	var most := 0
	var late := LIMIT
	while t < LIMIT:
		var focus: Vector3 = ghost.pos if ghost != null else stands if me != null else s.order()[0].racer.d.pos
		traffic.player_on_road = me != null
		traffic.player_pos = focus if me != null else Vector3(9000, 0, 9000)
		traffic.player_vel = Vector3(-sin(ghost.yaw), 0.0, -cos(ghost.yaw)) * ghost.v if ghost != null else Vector3.ZERO
		_bench._look(cam, focus)
		if t < 0.0 and t + DT >= 0.0:
			for r in s.racers:
				r.d.held = false
				s.start(r)
			if ghost != null:
				ghost.held = false
				_arm(traffic, s, c, ghost, me, kind)
		var u0 := Time.get_ticks_usec()
		s.plan_tick(t < 0.0)
		if t >= 0.0:
			s.advance(t)
			if ghost == null and me != null:
				s.drive(me, stands, stands_yaw)
				_watch_jam(s, me, stands_yaw, out)
			elif me != null and s.drive(me, ghost.pos) == "gate":
				_arm(traffic, s, c, ghost, me, kind)
			tick -= DT
			if tick <= 0.0:
				tick = 0.2
				s.rank(me.left if me != null else INF)
				var now := s.order()[0]
				if now != leader:
					out["leads"] += 1
					leader = now
			s.signals(DT, true)
		if t >= 0.0:
			most = maxi(most, Time.get_ticks_usec() - u0)
		traffic._process(DT)
		t += DT
		if ghost != null and not out.has("away") and (me.home or me.leg == c.legs() - 1 and ghost.arrived):
			# The traffic stops its cars at the mouth of the junction, short of the line: over it from there.
			out["away"] = true
			if not me.home:
				s._come_home(me)
			traffic.race_to(ghost, c.leg_node(0), _graph.distances_to(c.leg_node(0), INF, false))  # out of the others' way
		if t > 0.0:
			_watch_fight(s, me, over, out)
			_watch_pile(s, out)
			_watch_drive(s, out)
			if kind == "none" and t < PUSHED.y + DT:
				# C5f: the player's nose in the leader's tail from the line on, a knock every frame.
				var d = s.entrants[0].racer.d
				if t < PUSHED.x:
					out["pushed"].x = d.v
				else:
					d.hit_flash = 0.4 if t < PUSHED.y else 0.0
					out["pushed"].y = d.v
			if "--trace" in OS.get_cmdline_user_args() and fmod(t, 1.0) < DT:
				var row := "%3.0f" % t
				for x in s.entrants:
					var a := x.car
					row += " | %-6s m%4.0f v%4.1f lat%5.1f/%3.1f %s%+d t%.1f p%.1f g%5.1f>%d%s" % [x.name.left(6), a.m, a.v, a.lat, a.half, "LAC"[a.mode], int(a.side), a.tow, a.press, minf(a.d.craft_gap, 99.0) if a.d != null else -1.0, s.craft.cars.find(a.lead), (" D" if a.d != null and a.d.daze > 0.0 else "") + (" stuck%.1f%s" % [a.stuck, "T" if a.through else ""])]
				print(row)
		for r in s.racers:
			if r.started and not r.home and not r.d.edge in c.edges:
				out["strayed"] += 1
		for d in traffic.drivers():
			if not d.persistent and not d.ghost:
				if _graph.closed.has(d.edge):
					out["town_shut"] += 1
				elif d.edge in c.edges:
					out["town"] += 1
		if s.entrants.all(func(x: Session.Entrant) -> bool: return x.home or x.racer == null):
			if me == null or me.home or t > late:
				break
			late = minf(late, t + ClosedRace.LATE)
	var times: Array[float] = []
	var list := s.order()
	out["places"] = true
	for i in list.size():
		out["places"] = out["places"] and (not list[i].home or list[i].place == i + 1) and (i == 0 or list[i].time >= list[i - 1].time or not list[i].home)
		if list[i].racer != null:
			out["home"] += int(list[i].home)
			times.append(list[i].time if list[i].home else INF)
	times.sort()
	out["first"] = times[0]
	out["last"] = times[-1]
	out["times"] = times
	out["most_usec"] = most
	if me != null:
		out["player_left"] = me.left
		out["player"] = me.time if me.home else INF
		out["place"] = me.place if me.home else field + 1
	for x in s.entrants:
		if not x.home and x.racer != null:
			var d = x.racer.d
			print("  not home: %s on edge %d %s at %.0f, %.0f m left, v %.1f, still %.0f s, next %d, commit %s, recovery failed %s" % [x.name, d.edge,
					_graph.e_name[d.edge], d.s, x.left, d.v, d.still, d.next_edge, d.commit != null, Session.recovery_failed(x.racer)])
	for r in s.racers:
		out["mistakes"] += r.d.mistakes
	s.end()
	traffic.free()
	for n in nodes:
		n.free()
	cam.free()
	_graph.open_streets()
	return out


## How the cars fight: places changed on the road (one car from 2 m behind another to 2 m ahead of it), the
## seconds somebody is side by side, the seconds bodies are into each other, the seconds a rival is off the
## road, the seconds the player has a rival within a second.
func _watch_fight(s: Session, me: Session.Entrant, over: Dictionary, out: Dictionary) -> void:
	var craft := s.craft
	var beside := false
	var rub := false
	var near := false
	for i in craft.cars.size():
		var a: RaceCraft.Car = craft.cars[i]
		if a.d != null and absf(a.lat) > a.half + 0.3 and not a.d.in_conn:
			out["off"] += DT
		for j in range(i + 1, craft.cars.size()):
			var b: RaceCraft.Car = craft.cars[j]
			if s.entrants[i].home or s.entrants[j].home or not a.on or not b.on:
				continue
			var by := craft.ahead(a, b)
			var long := (a.size.y + b.size.y) * 0.5
			var wide := (a.size.x + b.size.x) * 0.5
			var side := absf(a.lat - b.lat)
			beside = beside or (absf(by) < long and side > wide - 0.3)
			rub = rub or (absf(by) < long - 0.3 and side < wide - 0.3 and s.entrants[i] != me and s.entrants[j] != me)
			if a.d != null and b.d != null and absf(by) < long - 0.3 and side < wide - 0.3 and "--trace" in OS.get_cmdline_user_args():
				print("RUB %.2f %s %s: by %.1f side %.2f, lat %.1f/%.1f v %.1f/%.1f half %.1f %s%+d %s%+d conn %s/%s daze %.1f/%.1f want %.1f/%.1f" % [s.clock, s.entrants[i].name, s.entrants[j].name, by, side, a.lat, b.lat, a.v, b.v, a.half, "LAC"[a.mode], int(a.side), "LAC"[b.mode], int(b.side), a.d.in_conn, b.d.in_conn, a.d.daze, b.d.daze, a.want, b.want])
			near = near or ((s.entrants[i] == me or s.entrants[j] == me) and absf(by) < maxf(a.v, 8.0))
			var key := i * 100 + j
			var now := signf(by) if absf(by) > long + 2.0 else 0.0
			if now != 0.0:
				out["passes"] += int(over.get(key, now) != now)
				over[key] = now
	out["beside"] += DT * float(beside)
	out["rubs"] += DT * float(rub)
	out["fight"] += DT * float(near)


## How the rivals drive: the pace they are asked for, a stand on a free road, a turn on the spot.
func _watch_drive(s: Session, out: Dictionary) -> void:
	var least := INF
	var most := 0.0
	for x in s.entrants:
		if x.racer == null or x.home or s.clock < 5.0:
			continue
		var d = x.racer.d
		var was: Array = out.get("was " + x.name, [d.pos, d.yaw, 0.0, d.v])
		var still: float = was[2] + DT if x.car.v < 1.0 and d.daze <= 0.0 and d.craft_gap > 8.0 else 0.0
		var moved: float = d.pos.distance_to(was[0])
		out["stood"] = maxf(out["stood"], still)
		if d.daze <= 0.0 and was[3] - d.v > out["dead"]:
			out["dead"] = was[3] - d.v
			out["dead at"] = "%s at %.1f s, %.0f m, %.1f to %.1f m/s, craft gap %.1f, lead %s, mode %d" % [x.name, s.clock, x.car.m, was[3], d.v, d.craft_gap, "none" if x.car.lead == null else "%.1f m/s %.2f m aside of %.2f" % [x.car.lead.v, absf(x.car.lead.lat - x.car.lat), (x.car.lead.size.x + x.car.size.x) * 0.5], x.car.mode]
		if moved > 0.05:
			out["spin"] = maxf(out["spin"], absf(angle_difference(was[1], d.yaw)) / moved)
		out["was " + x.name] = [d.pos, d.yaw, still, d.v]
		least = minf(least, x.pace)
		most = maxf(most, x.pace)
	out["pace"] = maxf(out["pace"], most)
	if s.clock > SETTLED and least < INF:
		out["apart"] = maxf(out["apart"], most - least)


## The seconds two rivals stand in each other, those that are home too.
func _watch_pile(s: Session, out: Dictionary) -> void:
	for i in s.racers.size():
		var a = s.racers[i].d
		for j in range(i + 1, s.racers.size()):
			var b = s.racers[j].d
			if a.v > 0.7 or b.v > 0.7 or a.pos.distance_squared_to(b.pos) > 36.0:
				continue
			var both := Geometry2D.intersect_polygons(_body(Vector2(a.pos.x, a.pos.z), a.yaw, Vector2(a.size.x, a.size.z)), _body(Vector2(b.pos.x, b.pos.z), b.yaw, Vector2(b.size.x, b.size.z)))
			if not both.is_empty() and _area(both[0]) > 1.0:
				out["piled"] += DT


## The player's car stands in the road: the seconds each rival stands behind it, the time the last one is by, and
## the most a rival's body is into it.
func _watch_jam(s: Session, me: Session.Entrant, yaw: float, out: Dictionary) -> void:
	var here := _body(me.car.at, yaw, RaceCraft.PLAYER_SIZE)
	for x in s.entrants:
		if x == me or x.laps.size() > 0 or x.home:
			continue
		var by := s.craft.ahead(x.car, me.car)
		if by > -4.0 and by < 60.0:
			out["by"] = s.clock
			if x.car.v < 0.7:
				out["jam"][x.name] = float(out["jam"].get(x.name, 0.0)) + DT
		var d = x.racer.d
		var both := Geometry2D.intersect_polygons(here, _body(Vector2(d.pos.x, d.pos.z), d.yaw, x.car.size))
		if not both.is_empty():
			out["deep"] = maxf(out["deep"], _area(both[0]))


func _area(p: PackedVector2Array) -> float:
	var twice := 0.0
	for k in p.size():
		twice += p[k].cross(p[(k + 1) % p.size()])
	return absf(twice) * 0.5


func _body(at: Vector2, yaw: float, size: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		out.append(at + (k * size * 0.5).rotated(-yaw))
	return out


func _arm(traffic: Node3D, s: Session, c: ClosedCourse, ghost, me: Session.Entrant, kind: String) -> void:
	var node := c.leg_node(me.leg)
	var dist := _graph.distances_to(node, INF, false)
	if kind == "pro":
		_bench._arm_pro(traffic, ghost, node, dist, {}, null)
	else:
		_bench._arm_player(traffic, ghost, kind, node, dist, dist, {})


class Police extends Node:
	var gentle := false
	var off_duty := false


## The town as the race found it (C6): what `_close_town` changes, a search over shut streets and the save.
func _town(traffic: Node3D, police: Police, wallet: Node, node: int) -> Array:
	return [_graph.closed.size(), _graph.e_shut.duplicate(), traffic.density_most, traffic.density, traffic.crazy_target,
			police.gentle or police.off_duty, _graph.distances_to(node, INF, false), wallet._save_config().encode_to_text(), wallet._writes]


## The game as the race's own activity sees it, on the test's town.
func _ctx(hud: Node, wallet: Node, world: Node3D, traffic: Node3D, police: Police, car: RaceCar) -> GameCtx:
	var ctx := GameCtx.new()
	ctx.flags = {"closed_race_flag": "", "autopilot": false, "out_dir": ""}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.map = _bench._map
	ctx.world = world
	ctx.graph = _graph
	ctx.traffic = traffic
	ctx.police = police
	ctx.settings = null
	ctx.car = car
	ctx.vehicle = func() -> Array: return [car.position, 0.0, false]
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		car.position = at
		car.rotation.y = yaw
	return ctx


## C6b, the race's own street in either view: from above all of it is drawn, from behind the car only what is near, also after
## a rematch in the other view (the town stays shut in between).
func _views(hud: Node, wallet: Node, world: Node3D, traffic: Node3D, police: Police, car: RaceCar) -> void:
	var a := ClosedRace.new()
	var ctx := _ctx(hud, wallet, world, traffic, police, car)
	var loan := RaceBench.ViewLoan.new()
	loan.attach(ctx, root)
	_expect(a.install(ctx), "C6b: the activity is not there")
	world.add_child(a)
	a.setup(world)
	a.set_process(false)
	a._course_id = "koszyki_loop"
	a.start()
	for above: bool in [false, true, false]:
		a._from_above = above
		a._begin()
		_step(a, func() -> bool: return a.stage != ClosedRace.Stage.FADE_OUT)
		_expect(not a._scene._runs.is_empty() and not a._scene._crowns.is_empty(), "C6b: koszyki_loop has no street level")
		_expect(loan.preserves(FollowCamera.VIEW_NORMAL if above else FollowCamera.VIEW_HIGH),
				"a race rematch borrows the requested view and preserves Inside and its Rising return")
		var things: Node3D = a._scene.things
		_expect(things != null and things.hits == 0 and things.masts.all(func(m) -> bool: return not m.down),
				"C6b: a rematch starts with fallen props")
		if things != null and not things.masts.is_empty():
			things._hit(things.masts[0], Vector2(0, 5))
		for run: MeshInstance3D in a._scene._runs:
			_expect((run.visibility_range_end == 0.0) == above, "C6b: the street is not drawn for the race seen from %s" % ("above" if above else "behind"))
	a.finish()
	_expect(loan.preserves(-1), "Koszyki restores the saved seat after rematches")
	a.free()
	loan.hud.free()
	loan.free()


func _exits() -> void:
	var c := ClosedCourse.load_course(_graph, ClosedRace.COURSES[0])
	var traffic: Node3D = Traffic.new()
	root.add_child(traffic)
	var cam := Camera3D.new()
	root.add_child(cam)
	traffic.setup(_graph, _bench._map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.density = 0.9
	traffic.crazy_target = 3
	var police := Police.new()
	var wallet := Wallet.new()
	wallet.persistent = false
	var hud := Fakes.Hud.new()
	var car := RaceCar.new()
	var world := Node3D.new()
	for n: Node in [police, wallet, hud, car, world]:
		root.add_child(n)
	# A bus on its way to the far end of a street the course shuts.
	var over := _graph.e_b[c.shut[0]]
	var bus = traffic.add_car(c.edges[-1], 0, _graph.e_len[c.edges[-1]] * 0.5, 0, Color.WHITE)
	traffic.race_to(bus, over, _graph.distances_to(over))
	var open_way: PackedFloat32Array = bus.route
	var before := _town(traffic, police, wallet, c.line_node)
	var told := [0]
	_graph.streets_changed.connect(func() -> void: told[0] += 1)
	for how: String in ["ok", "again", "quit_fade", "quit_set", "quit_count", "quit_race", "timeout", "busted", "freed"]:
		var a := ClosedRace.new()
		var ctx := _ctx(hud, wallet, world, traffic, police, car)
		_expect(a.install(ctx), "C6: the activity is not there")
		world.add_child(a)
		a.setup(world)
		a.set_process(false)
		var director := Activities.new()
		director.wallet = wallet
		director.add(a)
		told[0] = 0
		a.start()
		_step(a, func() -> bool: return how == "quit_fade" or a.stage != ClosedRace.Stage.FADE_OUT)
		if how != "quit_fade":
			_expect(_graph.closed.size() == c.shut.size() and traffic.density_most < INF and police.gentle, "C6 %s: the town is not shut" % how)
			_expect(police.off_duty != c.town, "C6 %s: patrol cars drive into the shut streets" % how)
			_expect(bus.route == _graph.distances_to(over) and bus.route != open_way, "C6 %s: the bus still goes by the open town's streets" % how)
		if how != "quit_fade" and how != "quit_set":
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.COUNT)
		if how in ["ok", "again", "quit_race", "timeout", "busted", "freed"]:
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RACE)
		if how == "ok" or how == "again":
			a._care(20.0)
			_expect(hud.pill != ClosedRace.PILL, "C6 %s: the way back is offered to a car that hasn't left the grid" % how)
			a._moved = true
			a._reset()
			a._care(20.0)
			_expect(hud.pill != ClosedRace.PILL, "C6 %s: the way back is offered again to a car it has just put back" % how)
			a._over_line()
			_expect(a.phase == ClosedRace.Phase.RUN and not hud.card_is(a), "C6 %s: the result covers the finish" % how)
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RESULT)
			a.card_pressed(0 if how == "again" else 1)
			if how == "again":
				_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RACE)
		match how:
			"again", "quit_race":
				a.abort()
			"quit_fade", "quit_set", "quit_count":
				a.drop(true)
			"timeout":
				_expect(director.recover_player() and a.resets == 1, "C6 timeout: the tow truck takes the car off the course")
				a.drop(false)
			"busted":
				a.finish("busted")
		if how == "freed":
			a.free()
			_expect(_graph.closed.is_empty() and _graph.e_shut == before[1], "C6 freed: the streets stay shut")
			# Freed only with the game: the rest went with it, and "freed" is the last row.
		else:
			var after := _town(traffic, police, wallet, c.line_node)
			for i in before.size():
				_expect(after[i] == before[i], "C6 %s: the town's %s is not as it was" % [how,
						["shut list", "e_shut", "density_most", "density", "crazy_target", "police", "distances", "save", "save's writes"][i]])
			_expect(a.idle() and traffic.drivers().filter(func(d) -> bool: return d.persistent and d != bus).is_empty(), "C6 %s: a rival is left in the town" % how)
			await process_frame
			_expect(world.find_children("Racer_*", "", true, false).is_empty(), "C6 %s: a rival's car is left standing" % how)
			_expect(bus.route == open_way, "C6 %s: the bus still goes by the shut town's streets" % how)
			_expect(told[0] == (0 if how == "quit_fade" else 2), "C6 %s: the keepers of distances were told %d times" % [how, told[0]])
			a.free()
	_clear_race_relocation(traffic, cam, car, c)
	_views(hud, wallet, world, traffic, police, car)
	_spots(traffic, police, wallet, hud, car, world)
	for n: Node in [traffic, cam, police, wallet, hud, car, world]:
		n.free()
	_notes.append("9 ways out, the town as it was · the street drawn in both views")


## A town rival left inside the course waits to be sent away until it is outside the clear street lens.
func _clear_race_relocation(traffic: Traffic, cam: Camera3D, car: RaceCar, course: ClosedCourse) -> void:
	var edge := course.shut[0]
	var driver := traffic.add_car(edge, 0, (_graph.e_s0[edge] + _graph.e_s1[edge]) * 0.5, 0, Color.WHITE)
	var node := Node3D.new()
	root.add_child(node)
	driver.node = node
	_graph.close_streets(course.shut)
	var race := ClosedRace.new()
	race.traffic = traffic
	race.graph = _graph
	race.car = car
	var was := Tiers.level
	var projection := cam.projection
	var pose := cam.global_transform
	Tiers.level = Tiers.HIGH
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.global_transform = Transform3D(Basis.IDENTITY, driver.pos + Vector3(0.0, 1.0, 150.0))
	traffic.street_view = true
	traffic._update_view()
	driver.visible = false
	race._send_off(false)
	_expect(driver.edge == edge, "C6: a town rival jumped away in the clear street lens")
	cam.position.z -= 175.0
	traffic._update_view()
	race._send_off(false)
	_expect(not _graph.closed.has(driver.edge), "C6: a town rival blocked the course after leaving the lens")
	traffic.remove(driver)
	node.free()
	race.free()
	_graph.open_streets()
	traffic.street_view = false
	Tiers.level = was
	cam.projection = projection
	cam.global_transform = pose
	traffic._update_view()


func _spots(traffic: Node3D, police: Node, wallet: Node, hud: Node, car: Node3D, world: Node3D) -> void:
	var rows := ClosedCourse.table().filter(func(r: Dictionary) -> bool: return r.has("spot"))
	_expect(not rows.is_empty(), "C7: no course starts in the street")
	for row: Dictionary in rows:
		var id := str(row["id"])
		var at := Vector2(row["spot"][0], row["spot"][1])
		var c := ClosedCourse.load_course(_graph, id)
		var lane: Array = _graph.snap(at, 12.0, Vector2.ZERO, true, true, true, true)
		_expect(not lane.is_empty() and _graph.point_at(lane[0], lane[2], _graph.lane_offset(lane[0], lane[1])).distance_to(at) < 3.0,
				"C7 %s: the start is on no street's lane" % id)
		_expect(c.from_loop(at) < 1.0 and c.along(at) > c.length - 120.0, "C7 %s: the start is not on the way to its line (%.0f m of %.0f)" % [id, c.along(at), c.length])
		var here := [Vector3(at.x, 0.0, at.y), 0.0, false]
		var settled := [false]
		var views: Array[int] = []
		var a := ClosedRace.new()
		var ctx := GameCtx.new()
		ctx.flags = {"closed_race_flag": "", "autopilot": false, "out_dir": ""}
		ctx.hud = hud
		ctx.wallet = wallet
		ctx.map = _bench._map
		ctx.world = world
		ctx.graph = _graph
		ctx.traffic = traffic
		ctx.police = police
		ctx.car = car
		ctx.vehicle = func() -> Array: return here
		ctx.lend_view = func(v: int) -> void: views.append(v)
		ctx.place_car = func(to: Vector3, yaw: float) -> void:
			car.position = to
			car.rotation.y = yaw
		a.install(ctx)
		world.add_child(a)
		a.setup(world)
		a.set_process(false)
		var director := Activities.new()
		director.wallet = wallet
		director.add(a)
		a.opening_settled = func() -> bool: return settled[0]
		a.settings = ClosedRace.Settings.new()
		# The phone's pause between calls must not hold back a race the player drove up to.
		a.free_now = func() -> bool: return false
		a._idle_tick(1.0)
		_expect(a.quest_entries().is_empty() and hud.markers.owned("closed_race").is_empty() and hud.pill != ClosedRace.SPOT_PILL, "C7 %s: it shows before the opening is done" % id)
		settled[0] = true
		var public_row := id == "koszyki_loop"
		_expect(a.quest_entries().any(func(e: Dictionary) -> bool: return e.at == at) == public_row
				and hud.markers.owned("closed_race").any(func(m: Dictionary) -> bool: return m.at == at) == public_row,
				"C7 %s: opening the map before the next frame must publish the newly unlocked start" % id)
		a._idle_tick(1.0)
		_expect(a.quest_entries().any(func(e: Dictionary) -> bool: return e.at == at) == public_row
				and hud.markers.owned("closed_race").any(func(m: Dictionary) -> bool: return m.at == at) == public_row
				and (a._board != null) == public_row and (hud.pill == ClosedRace.SPOT_PILL) == public_row,
				"C7 %s: only Koszyki opens with DEV's race switch off" % id)
		a.settings.race_spots = true
		here[0] = Vector3(at.x + 65.0, 0.0, at.y)
		a._idle_tick(1.0)
		# Near it, not in it yet: the circle and the board stand.
		here[0] = Vector3(at.x + 30.0, 0.0, at.y)
		here[1] = 40.0
		a._idle_tick(1.0)
		_expect(a.quest_entries().size() == rows.size() and hud.markers.owned("closed_race").size() == rows.size(), "C7 %s: no flag or no row" % id)
		_expect(a._board != null and a._mark.visible and hud.pill != ClosedRace.SPOT_PILL, "C7 %s: driving up: no board, or the button came" % id)
		here[0] = Vector3(at.x, 0.0, at.y)
		a._idle_tick(1.0)
		_expect(a.phase == ClosedRace.Phase.OFFER and hud.card_is(a), "C7 %s: driven into at 40 km/h, the circle asks nothing" % id)
		a.card_pressed(1)
		a._idle_tick(1.0)
		_expect(a.idle() and hud.pill != ClosedRace.SPOT_PILL, "C7 %s: turned down, it asks the passing car again" % id)
		hud.quest_on = func() -> bool: return true
		a._idle_tick(1.0)
		_expect(a._board == null and not a._mark.visible, "C7 %s: the board and the circle stand during a mission" % id)
		hud.quest_on = Callable()
		here[1] = 0.0
		a._idle_tick(1.0)
		_expect(hud.pill == ClosedRace.SPOT_PILL, "C7 %s: no button for a car that stands there" % id)
		var blocked := [true]
		director.player_world_block = func(_closing: Node, _air: bool) -> String: return "a call or mission is up" if blocked[0] else ""
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		_expect(a.idle() and not hud.card_is(a), "C7 %s: a stale button bypasses a call or mission" % id)
		blocked[0] = false
		here[0] = Vector3(at.x + 10.0, 0.0, at.y)
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		_expect(a.idle() and not hud.card_is(a), "C7 %s: a stale button works outside the circle" % id)
		here[0] = Vector3(at.x, 0.0, at.y)
		a._idle_tick(1.0)
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		_expect(a.phase == ClosedRace.Phase.OFFER and hud.card_is(a), "C7 %s: the button brings no card" % id)
		here[0] = Vector3(at.x + 60.0, 0.0, at.y)
		a.card_pressed(0)
		_expect(a.idle() and not hud.card_is(a), "C7 %s: a stale TAKE starts after driving away between frames" % id)
		here[0] = Vector3(at.x, 0.0, at.y)
		a._idle_tick(1.0)
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		_expect(a.phase == ClosedRace.Phase.OFFER, "C7 %s: no offer after returning" % id)
		here[0] = Vector3(at.x + 60.0, 0.0, at.y)
		a._process(DT)
		_expect(a.idle() and not hud.card_is(a), "C7 %s: the card stays when the car drives away" % id)
		here[0] = Vector3(at.x, 0.0, at.y)
		a._idle_tick(1.0)
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		a.card_pressed(1)
		_expect(a.idle(), "C7 %s: NIE TERAZ does not close it" % id)
		a._idle_tick(1.0)
		hud.context_pressed.emit(ClosedRace.SPOT_PILL)
		a.card_pressed(0)
		_expect(not public_row or (hud.race_view and a.quest_name().size() == 2), "C7 %s: the fade exposes free-roam controls or has no quest name" % id)
		_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RACE)
		_expect(a.course.id == id and a._board == null, "C7 %s: another course, or the board stands on it" % id)
		a._result(false)
		_expect(hud.body.contains("TY ") and hud.body_en.contains("YOU "), "C7 %s: the result table does not localize the player's name" % id)
		if c.view >= 0:
			_expect(views == [c.view], "C7 %s: the race's camera is not lent: %s" % [id, views])
			_expect(a.attempt_name() == "closed_race_%s" % id, "C7 %s: the stats' name %s" % [id, a.attempt_name()])
			a.card_pressed(1)
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RACE)
			_expect(views == [c.view, a._race_view()] and a._race_view() < ClosedRace.FollowCamera.VIEW_CHASE and a.attempt_name().ends_with("_above"), "C7 %s: the other view: %s" % [id, views])
			_expect(not public_row or hud.race_view, "C7 %s: free-roam controls return on the rematch from above" % id)
			a._result(false)
			a.card_pressed(1)
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.RACE)
			a._result(false)
		a.card_pressed(2 if c.view >= 0 else 1)
		_expect(a.idle() and not hud.race_view and (views.is_empty() or views[-1] == -1), "C7 %s: OK keeps the race's camera or HUD: %s" % [id, views])
		_expect(_graph.closed.is_empty(), "C7 %s: the streets stay shut" % id)
		# The player's own choice (START, SHOW ON MAP): driving in is the yes, at any speed.
		here[0] = Vector3(at.x + 30.0, 0.0, at.y)
		here[1] = 90.0
		a._idle_tick(1.0)
		a.starts.aim(at)
		here[0] = Vector3(at.x, 0.0, at.y)
		a._idle_tick(1.0)
		_expect(a.phase == ClosedRace.Phase.RUN and a._course_id == id, "C7 %s: a chosen start does not begin at 90 km/h" % id)
		if public_row:
			_step(a, func() -> bool: return a.stage == ClosedRace.Stage.COUNT)
			_expect(director.abort() and a.idle() and not hud.race_view and _graph.closed.is_empty(), "C7 %s: QUIT during the countdown does not return to free driving" % id)
		else:
			a.finish("quit")
		a.free()
	_notes.append("%d start(s) in the street" % rows.size())


## Who walks about in the city, with the one value a race and the graphics level both set.
class Folk extends Node3D:
	var amount := 1.0

	func refresh() -> void:
		pass


class RaceCar extends CharacterBody3D:
	var vel := Vector3.ZERO
	var forward_speed := 0.0
	var throttle := 0.0
	var steer := 0.0
	var target_dir := Vector3.ZERO
	var nitro_on := false
	var braking := false
	var parked := false
	var top_mult := 1.0
	var accel_mult := 1.0
	var stalled := 0.0


## The activity's frames until `done` (at most 20 s of them).
func _step(a: Node, done: Callable) -> void:
	for i in 1200:
		if done.call():
			return
		a._process(DT)
	_expect(false, "C6: the run stands at stage %d" % a.stage)


## Every script that keeps road distances by junction clears them when streets are shut or opened.
func _caches() -> void:
	var kept := RegEx.create_from_string("\\w+\\[\\w+\\] = graph\\.distance")
	var found := 0
	for file in DirAccess.get_files_at("res://scripts"):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string("res://scripts/" + file)
		if kept.search(text) != null:
			found += 1
			_expect("streets_changed" in text, "C6: %s keeps road distances and does not clear them on LaneGraph.streets_changed" % file)
	_expect(found >= 5, "C6: only %d keepers of road distances found: the pattern is out of date" % found)


func _arg(key: String, other: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key):
			return a.get_slice("=", 1)
	return other


func _rows(c: ClosedCourse) -> void:
	var draws: Array = Array(_arg("draws", ",".join(range(1, SEEDS + 1))).split(",")).map(func(t: String) -> int: return int(t))
	print("closed race bench: %s, %d laps of %.0f m, draws %s" % [c.id, c.laps, c.length, draws])
	for level: int in Array(_arg("levels", "0,1,2").split(",")).map(func(t: String) -> int: return int(t)):
		for field: int in Array(_arg("fields", "3,5,7").split(",")).map(func(t: String) -> int: return int(t)):
			for kind: String in _arg("kinds", "average,pro").split(","):
				var sum := {}
				var wins := 0
				var most := 0
				for draw in draws:
					var r := race(c, field, kind, level, draw)
					wins += int(r["place"] == 1)
					most = maxi(most, r["most_usec"])
					for key: String in ["place", "player", "first", "last", "leads", "home", "passes", "beside", "rubs", "off", "fight", "mistakes"]:
						sum[key] = float(sum.get(key, 0.0)) + float(r.get(key, 0.0)) / draws.size()
				print("traffic %d · %d rivals · %-8s wins %d/%d, place %.1f, %.1f s; rivals %.1f to %.1f s, %.1f home; %.1f leaders; session %.2f ms at most" % [
						level, field, kind, wins, draws.size(), sum["place"], sum["player"], sum["first"], sum["last"], sum["home"], sum["leads"], most / 1000.0])
				print("    places changed %.1f, side by side %.1f s, into each other %.2f s, off the road %.2f s, %.1f mistakes; the player with a rival within 1 s: %.0f s" % [
						sum["passes"], sum["beside"], sum["rubs"], sum["off"], sum["mistakes"], sum["fight"]])
