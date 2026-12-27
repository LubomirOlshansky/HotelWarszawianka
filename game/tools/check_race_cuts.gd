extends SceneTree
## Rivals can win by knowing shortcuts (F, 2026-12-13, street-races.md §9). Checks that:
## - game/data/race_cuts.json (tools/race_cuts.py) loads and at least MIN_CUTS cuts snap to the
##   committed map's lane graph, with at most MAX_MISSED of them unmatched (a centrum.json re-bake
##   that moves junctions: re-run tools/race_cuts.py --classify); each cut is MIN_LEN-MAX_LEN m between two
##   different junctions;
## - the source fingerprint matches the map inputs used to classify the cuts.
## - knowledge (race_cuts.gd `knows`): none at 0, all at 1, about half at 0.5, the same every call;
##   the ladder's personalities: Słoik knows none, Zbyszek all, the share rises Janusz -> Zbyszek;
## - retained lane curves cross pavements in recorded spans, never following one for 12 m, and
##   each rival retains at least 70% of its viable legacy cuts without gaining new ones;
## - the routing with every cut never makes a node further from a finish and makes some nearer;
## - races from ROUTES start edges to the race finishes' nodes, driven decision by decision with
##   traffic.gd's own `best_cut` (the junction ahead, RaceCuts.GAIN): a racer knowing
##   every cut takes at least one on MIN_SHARE of the routes and arrives every time;
## - the rivals' human lines (rivals.gd HUMAN_LINES) are Polish and English, at most 70 characters.
##   godot --headless --path game --script res://tools/check_race_cuts.gd

const LaneGraph := preload("res://scripts/lane_graph.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Rivals := preload("res://scripts/rivals.gd")
const Ladder := preload("res://scripts/ladder.gd")

const MIN_CUTS := 200
const MAX_MISSED := 0.05
const MIN_LEN := 20.0
const MAX_LEN := 165.0
const ROUTES := 60
## Races start and end within this many metres of the map's middle (the races' finishes are all
## central; at the map's edge the roadworks close the way out and a race uses the off-map links).
const CENTRE := 1500.0
const MIN_SHARE := 0.2
const MAX_WORDS := 70
const RETAIN := 0.70
const FOOT_SAMPLE := 0.25
const FOOT_CELL := 40.0
const FOOT_MARGIN := 1.4
const FOOT_PARALLEL := 0.939692621  ## cos(20°)
## SHA-256 of ordered id:from:to entries owned by each rung, from HEAD 0ec8b3fd's unclassified cuts.
## 2026-12-24: cut 73 (Grzybowska to Wronia) is gone from three of them: Wronia's lanes bend with their
## paint now (lane_lines.py), and its way out turns a hair over EXIT_TURN.
const LEGACY_OWNERS := [
	"7b67b6453aed45d94518d0c758e88d1a24fe856709d0d2a37381af1f6b86d3c3",
	"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
	"b013d451a1efa7394510eb4e58c78e5c4cc010f9aaa44cc08cb1064ff27c7e40",
	"eb0b42184c6e710b331a5d3ad3733be286268145072703607d666269229a37b7",
	"1a97e90a51754769ce7dd85c78e14272035246306067c3baa7e0cee26912d17f",
	"a5e81e9d37195e49b6eaf32124f75195c0c3a36aff00824b125fc96eab694eca",
]


class FakeMap extends Node3D:
	func ground_height(_x: float, _z: float) -> float:
		return 0.0
	func terrain_height(_x: float, _z: float) -> float:
		return 0.0
	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0
	func tunnel_height(_t: int, _x: float, _z: float) -> float:
		return 0.0
	func roof_height(_x: float, _z: float) -> float:
		return -1000.0
	func top_height(_x: float, _z: float, _r := 0.0) -> float:
		return 0.0


var _problems := 0
var _summary := {}


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	var exporting := "--export-curves" in OS.get_cmdline_user_args()
	if exporting or "--classify-report" in OS.get_cmdline_user_args():
		var map_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_arg("--map=", "res://map/centrum.json")))
		var path := _arg("--cuts=", RaceCuts.PATH)
		if not exporting and not _check_source(map_data, JSON.parse_string(FileAccess.get_file_as_string(path))):
			quit(1)
			return
		var map := FakeMap.new()
		var graph := LaneGraph.new(map_data["graph"], map)
		var cuts := RaceCuts.new()
		if exporting:
			cuts.load_cuts(graph, path, true, RaceCuts.LINKS_PATH)
			_export_curves(graph, cuts)
		else:
			cuts.load_cuts(graph, path, false, RaceCuts.LINKS_PATH)
			_retention(graph, cuts, path)
		map.free()
		quit(int(_problems > 0))
		return
	_knowledge()
	_words()
	if FileAccess.file_exists("res://map/centrum.json"):
		_map()
	else:
		_summary["map"] = "no map data: routes skipped"
	if _problems == 0:
		print("race_cuts: OK (%s)" % ", ".join(PackedStringArray(_summary.values())))
		quit(0)
	else:
		print("check_race_cuts: %d problem(s)" % _problems)
		quit(1)


func _arg(prefix: String, fallback: String) -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return fallback


## Match tools/race_cuts.py. Fold row lengths and ordered values at 0.1 mm precision.
func _fingerprint_rows(rows: Array) -> Array:
	var checksum := 0
	for row: Array in rows:
		checksum = (checksum * 31 + row.size()) % 2147483647
		for value: float in row:
			checksum = posmod(checksum * 31 + floori(value * 10000.0 + 0.5), 2147483647)
	# Godot parses JSON numbers as floats, and array equality requires matching element types.
	return [float(rows.size()), float(checksum)]


func _source_fingerprint(data: Dictionary) -> Dictionary:
	var graph: Dictionary = data["graph"]
	var edges := []
	for e: Dictionary in graph["edges"]:
		edges.append([e["a"], e["b"], e.get("cf", 0), int(e["k"] == "service"),
				e["n"], e["lw"], e["o"], e["s0"], e["s1"]] + e["p"])
	var result := {"nodes": _fingerprint_rows([graph["nodes"], graph["scc"]]), "edges": _fingerprint_rows(edges)}
	for key: String in ["paths", "ped_zones", "areas", "kerbs", "kerb_drops", "steps"]:
		var rows := []
		for row: Dictionary in data.get(key, []):
			if key == "kerb_drops":
				if row["k"] == "raised":
					rows.append([row["x"], row["z"]])
				continue
			if key == "paths" and row["k"] not in ["foot", "zebra"]:
				continue
			if key == "areas" and row["k"] != "plaza":
				continue
			if key in ["paths", "kerbs", "steps"] and int(row.get("dk", -1)) >= 0:
				continue
			var points: Array = row["p"]
			if points.size() >= (6 if key in ["areas", "ped_zones"] else 4):
				rows.append([row["w"]] + points if key == "paths" else points)
		result[key] = _fingerprint_rows(rows)
	return result


func _check_source(data: Dictionary, committed: Variant) -> bool:
	var current: bool = committed is Dictionary and committed.get("source_fingerprint") == _source_fingerprint(data)
	_expect(current, "race_cuts.json is stale: run tools/race_cuts.py --classify")
	return current


## Export the game’s curves so the bake uses the same graph snapping, lane offsets and exits.
func _export_curves(graph: LaneGraph, cuts: RaceCuts) -> void:
	var rows := {}
	for i in cuts.first_link:
		var a := cuts.a[i]
		var b := cuts.b[i]
		var ab := _variants(graph, a, cuts.exits_ab[i])
		var ba := _variants(graph, b, cuts.exits_ba[i])
		rows[cuts.original_id[i]] = [ab.map(_flat_curve), ba.map(_flat_curve),
				[graph.node_pos[a].x, graph.node_pos[a].y, graph.node_pos[b].x, graph.node_pos[b].y]]
	var file := FileAccess.open(_arg("--out=", ""), FileAccess.WRITE)
	file.store_string(JSON.stringify(rows))


func _flat_curve(points: PackedVector2Array) -> Array:
	var flat := []
	for point in points:
		flat.append_array([point.x, point.y])
	return flat


func _variants(graph: LaneGraph, from: int, exits: PackedInt32Array) -> Array[PackedVector2Array]:
	var variants: Array[PackedVector2Array] = []
	for e in graph.node_in[from]:
		for lane in graph.e_lanes[e]:
			for g in exits:
				variants.append(RaceCuts.curve(graph, e, lane, g))
	return variants


## Count an original cut once when either direction has an exit in the actual links table.
func _known_ids(graph: LaneGraph, cuts: RaceCuts, table: Dictionary) -> Dictionary[int, bool]:
	var known: Dictionary[int, bool] = {}
	for i in cuts.first_link:
		if _has_exit(graph, table, cuts.a[i], cuts.b[i], cuts.exits_ab[i]) \
				or _has_exit(graph, table, cuts.b[i], cuts.a[i], cuts.exits_ba[i]):
			known[cuts.original_id[i]] = true
	return known


func _has_exit(graph: LaneGraph, table: Dictionary, from: int, to: int, exits: PackedInt32Array) -> bool:
	var choices: PackedFloat32Array = table.get(from, PackedFloat32Array())
	for k in range(0, choices.size(), 2):
		var edge := int(choices[k])
		if graph.e_a[edge] == to and edge in exits:
			return true
	return false


func _retention(graph: LaneGraph, cuts: RaceCuts, path: String, frozen := false) -> void:
	var baseline := RaceCuts.new()
	baseline.load_cuts(graph, path, true, RaceCuts.LINKS_PATH)
	_expect(baseline.total > 0 and cuts.total >= RETAIN * baseline.total, "legacy cut removals exceed the allowed share")
	for rung in Ladder.RUNGS.size():
		var p := Ladder.racer(rung)
		var name: String = Ladder.RUNGS[rung]["rival"]
		var seed := hash(name)
		var before := _known_ids(graph, baseline, baseline.links(p["cuts"], seed, 0.0, 99.0, 0.0, {}, p["home"])[0])
		var after := _known_ids(graph, cuts, cuts.links(p["cuts"], seed, 0.0, 99.0, 0.0, {}, p["home"])[0])
		var owned := PackedStringArray()
		for i in baseline.first_link:
			var id := baseline.original_id[i]
			if before.has(id):
				var a := baseline.a[i]
				var b := baseline.b[i]
				owned.append("%d:%d:%d" % [id, a, b])
		if frozen:
			_expect(",".join(owned).sha256_text() == LEGACY_OWNERS[rung], "%s legacy cut ownership changed" % name)
		for id: int in after:
			_expect(before.has(id), "%s gained legacy cut %d" % [name, id])
		for i in cuts.first_link:
			var id := cuts.original_id[i]
			_expect(before.has(id) == after.has(id), "%s changed knowledge of surviving cut %d" % [name, id])
		_expect(after.size() >= RETAIN * before.size(), "%s retains only %d of %d cuts" % [name, after.size(), before.size()])
		print("race_cuts: %s %d -> %d viable legacy cuts" % [name, before.size(), after.size()])



## Sample the driven curves independently of the Python interval classifier.
func _footways(data: Dictionary, graph: LaneGraph, cuts: RaceCuts, committed: Dictionary) -> void:
	var grid := {}
	for path: Dictionary in data["paths"]:
		if path["k"] not in ["foot", "zebra"] or int(path.get("dk", -1)) >= 0:
			continue
		var p: Array = path["p"]
		var half := float(path["w"]) * 0.5
		for i in range(0, p.size() - 2, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			if a == b:
				continue
			var box := Rect2(a, Vector2.ZERO).expand(b).grow(half + FOOT_MARGIN)
			var segment := [a, b, half]
			for x in range(floori(box.position.x / FOOT_CELL), floori(box.end.x / FOOT_CELL) + 1):
				for z in range(floori(box.position.y / FOOT_CELL), floori(box.end.y / FOOT_CELL) + 1):
					var key := Vector2i(x, z)
					if not grid.has(key):
						grid[key] = []
					grid[key].append(segment)
	var rows := {}
	for cut: Array in committed["cuts"] + committed.get("rejected", []):
		var id := int(cut[5])
		_expect(cut.size() == 7 and not rows.has(id), "legacy cut without a unique original id")
		rows[id] = cut[6]
	for i in rows.size():
		_expect(rows.has(i), "legacy cut id %d is missing from the kept and rejected data" % i)
	_expect(rows[284] == ["along footway", "along footway"], "cut 284 still allows its pavement run")
	_expect(rows[364][1] == "pedestrian zone", "cut 364 still allows its pedestrian-zone approach")
	for id in [106, 152]:
		for spans: Array in rows[id]:
			_expect(not spans.is_empty(), "cut %d lost its lane-curve crossing spans" % id)
	for i in cuts.first_link:
		_check_direction(graph, grid, cuts.original_id[i], cuts.a[i], cuts.b[i], cuts.exits_ab[i])
		_check_direction(graph, grid, cuts.original_id[i], cuts.b[i], cuts.a[i], cuts.exits_ba[i])


func _check_direction(graph: LaneGraph, grid: Dictionary, id: int, from: int, to: int, exits: PackedInt32Array) -> void:
	if exits.is_empty():
		return
	var a := graph.node_pos[from]
	var direction := a.direction_to(graph.node_pos[to])
	var spans := RaceCuts.footways(Vector2i(from, to))
	var end := -INF
	_expect(spans.size() % 2 == 0, "cut %d has an unpaired span endpoint" % id)
	for k in range(0, spans.size() - 1, 2):
		_expect(spans[k] > end and spans[k + 1] > spans[k], "cut %d has unordered spans" % id)
		end = spans[k + 1]
	for curve in _variants(graph, from, exits):
		var steps := maxi(ceili(LaneGraph.bezier_length(curve) / FOOT_SAMPLE), 1)
		var run := 0.0
		var previous := curve[0]
		for j in range(1, steps + 1):
			var point := LaneGraph.bezier(curve, (j - 0.5) / steps)
			var next := LaneGraph.bezier(curve, float(j) / steps)
			var tangent := previous.direction_to(next)
			var step := previous.distance_to(next)
			previous = next
			var key := Vector2i(floori(point.x / FOOT_CELL), floori(point.y / FOOT_CELL))
			var parallel := false
			var crossing := false
			for foot: Array in grid.get(key, []):
				var c: Vector2 = foot[0]
				var d: Vector2 = foot[1]
				var dist := point.distance_to(Geometry2D.get_closest_point_to_segment(point, c, d))
				crossing = crossing or dist < foot[2] + FOOT_MARGIN - 0.04
				parallel = parallel or (dist < foot[2] - 0.04 and absf(tangent.dot(c.direction_to(d))) >= FOOT_PARALLEL + 0.002)
			run = run + step if parallel else 0.0
			_expect(run < 12.0 + FOOT_SAMPLE, "cut %d follows a pavement for %.2f m" % [id, run])
			if crossing:
				var s := (point - a).dot(direction)
				var covered := false
				for k in range(0, spans.size() - 1, 2):
					if s >= spans[k] - 0.04 and s <= spans[k + 1] + 0.04:
						covered = true
						break
				_expect(covered, "cut %d lacks a crossing span at %.2f m" % [id, s])


## IDs 515 and 516 can snap to one pair. Exercise overlap and a disjoint crossing on that pair
## even when the current surface classifier rejects both of their directions.
func _check_span_union(graph: LaneGraph) -> void:
	var originals := RaceCuts.new()
	originals.load_cuts(graph, RaceCuts.PATH, true)
	var left := originals.original_id.find(515)
	var right := originals.original_id.find(516)
	var pair := Vector2i(originals.b[left], originals.a[left])
	_expect(pair == Vector2i(originals.b[right], originals.a[right]), "cuts 515 and 516 no longer exercise a shared pair")
	RaceCuts._merge_spans(pair, PackedFloat32Array([2.0, 5.0, 10.0, 12.0]))
	RaceCuts._merge_spans(pair, PackedFloat32Array([4.0, 7.0]))
	_expect(RaceCuts.footways(pair) == PackedFloat32Array([2.0, 7.0, 10.0, 12.0]), "spans for a shared pair were overwritten")


func _knowledge() -> void:
	var half := 0
	for i in 1000:
		_expect(not RaceCuts.knows(i, 0.0, 7), "cut %d known at share 0" % i)
		_expect(RaceCuts.knows(i, 1.0, 7), "cut %d not known at share 1" % i)
		if RaceCuts.knows(i, 0.5, 7):
			half += 1
		_expect(RaceCuts.knows(i, 0.5, 7) == RaceCuts.knows(i, 0.5, 7), "cut %d known differently twice" % i)
	_expect(half > 380 and half < 620, "share 0.5 knows %d of 1000" % half)
	var shares := {}
	for i in Ladder.RUNGS.size():
		shares[Ladder.RUNGS[i]["id"]] = float(Ladder.racer(i)["cuts"])
	_expect(shares["sloik"] == 0.0, "Słoik knows shortcuts (he follows his satnav)")
	_expect(shares["zbyszek"] == 1.0, "Zbyszek doesn't know every shortcut")
	_expect(shares["halina"] < shares["seba"] and shares["seba"] < shares["zbyszek"], "the shortcut share doesn't rise Janusz -> Seba -> Zbyszek")
	_summary["knowledge"] = "share 0.5 knows %d/1000" % half


func _words() -> void:
	var n := 0
	for kind: String in Rivals.HUMAN_LINES:
		for line: Array in Rivals.HUMAN_LINES[kind]:
			n += 1
			_expect(line.size() == 2 and String(line[0]) != "" and String(line[1]) != "", "%s: a line without Polish and English" % kind)
			for w: String in line:
				_expect(w.length() <= MAX_WORDS, "%s: '%s' is over %d characters" % [kind, w, MAX_WORDS])
	_summary["words"] = "%d lines" % n


func _map() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary or not (data as Dictionary).has("graph"):
		_expect(false, "map/centrum.json has no lane graph")
		return
	var committed: Variant = JSON.parse_string(FileAccess.get_file_as_string(RaceCuts.PATH))
	if not _check_source(data, committed):
		return
	var map := FakeMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var cuts := RaceCuts.new()
	cuts.load_cuts(g)
	_retention(g, cuts, RaceCuts.PATH, true)
	_check_span_union(g)
	cuts.load_cuts(g)
	_footways(data, g, cuts, committed)
	_expect(cuts.first_link >= MIN_CUTS, "only %d shortcuts snap to the graph (at least %d)" % [cuts.first_link, MIN_CUTS])
	_expect(cuts.missed <= int(cuts.total * MAX_MISSED), "%d of %d shortcuts find no junction: re-run tools/race_cuts.py" % [cuts.missed, cuts.total])
	for i in cuts.first_link:  # (the race links after them: check_race_links.gd)
		_expect(cuts.a[i] != cuts.b[i], "cut %d joins a junction to itself" % i)
		_expect(cuts.length[i] >= MIN_LEN and cuts.length[i] <= MAX_LEN, "cut %d is %.0f m" % [i, cuts.length[i]])
	var both := cuts.links(1.0, 0)
	var table: Dictionary = both[0]
	var extra: Dictionary = both[1]
	# Targets: core junctions spread over the map (a fixed draw), as the race finishes are.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1944
	var core := PackedInt32Array()
	for n in g.node_pos.size():
		if g.node_scc[n] != 0 and not g.node_in[n].is_empty() and g.node_pos[n].length() < CENTRE:
			core.append(n)
	var starts := PackedInt32Array()
	for e in g.e_a.size():
		if g.node_scc[g.e_a[e]] != 0 and g.node_scc[g.e_b[e]] != 0 and g.e_class[e] <= 2 and g.e_bridge[e] == 0 and g.e_tn[e] < 0 \
				and g.node_pos[g.e_a[e]].length() < CENTRE:
			starts.append(e)
	var routes := 0
	var with_cut := 0
	var taken := 0
	var arrived := 0
	var saved := 0.0
	var tries := 0
	while routes < ROUTES and tries < ROUTES * 6:
		tries += 1
		var target := core[rng.randi() % core.size()]
		var e0 := starts[rng.randi() % starts.size()]
		var plain := g.distances_to(target, INF, false)
		var dist := g.distances_to(target, INF, false, extra)
		var left := g.remaining(plain, e0, g.e_s0[e0])
		if left < 600.0 or left > 1800.0:
			continue  # a race is 600-1800 m by road (rivals.gd _pick_finish)
		routes += 1
		var worse := 0
		var nearer := 0
		for n in dist.size():
			if dist[n] > plain[n] + 0.01:
				worse += 1
			elif dist[n] < plain[n] - 30.0:
				nearer += 1
		_expect(worse == 0, "route %d: shortcuts make %d junctions further from the finish" % [routes, worse])
		saved += left - g.remaining(dist, e0, g.e_s0[e0])
		var n_cuts := _drive(g, table, dist, e0, target)
		if n_cuts < 0 and OS.is_stdout_verbose():
			print("  no arrival: e%d (%.0f, %.0f) -> node %d (%.0f, %.0f)" % [e0, g.node_pos[g.e_a[e0]].x, g.node_pos[g.e_a[e0]].y, target, g.node_pos[target].x, g.node_pos[target].y])
		if n_cuts >= 0:
			arrived += 1
			taken += n_cuts
			if n_cuts > 0:
				with_cut += 1
	_expect(routes == ROUTES, "only %d races of 600-1800 m found" % routes)
	_expect(arrived == routes, "%d of %d racers never reached the finish" % [routes - arrived, routes])
	_expect(with_cut >= int(routes * MIN_SHARE), "a racer knowing every cut takes one on only %d of %d routes (at least %d %%)" % [with_cut, routes, int(MIN_SHARE * 100)])
	_summary["map"] = "%d shortcuts (%d unmatched), %d races: %d with a shortcut, %d taken, %.0f m saved on average" % [
			cuts.first_link, cuts.missed, routes, with_cut, taken, saved / maxf(routes, 1)]
	map.free()


## Drives from the start of edge e0 to `target` junction by junction as traffic.gd's racer chooses
## (the best road, or a shortcut by `best_cut`); the shortcuts taken, or -1 if it never arrives.
func _drive(g: LaneGraph, table: Dictionary, dist: PackedFloat32Array, e0: int, target: int) -> int:
	var e := e0
	var n_cuts := 0
	for step in 400:
		var n := g.e_b[e]
		if n == target:
			return n_cuts
		var best := -1
		var best_d := INF
		for f in g.node_out[n]:
			var cost: float = g.e_len[f] + dist[g.e_b[f]] + (60.0 if f == g.e_reverse[e] else 0.0)
			if cost < best_d:
				best_d = cost
				best = f
		if table.has(n):
			var cut := Traffic.best_cut(g, table[n], dist, best_d)
			if cut >= 0:
				n_cuts += 1
				e = cut
				continue
		if best < 0:
			return -1
		e = best
	return -1
