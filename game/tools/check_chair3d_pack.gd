extends SceneTree
## Measures the lap-two pack and the completed field for the three reference pilots.
## Run with --nosave, after the engine arguments. See docs/qa/chair3d/pack.md for selectors.

const MARGIN := {"alone": 2.0, "finish": 0.3, "rank": 0.25}
const FIXTURE := "res://../tools/fixtures/chair3d/paired-cups.csv"
const Stage := preload("res://scripts/chair3d/stage.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const POLICIES := {"rc": "fast", "drift": "drift", "ordinary": "ordinary"}
const COUNTS := {"rider_contacts": 0, "wall_contacts": 0, "furniture_collisions": 0, "passes": 0,
	"door_denials": 0, "spins": 0, "recoveries": 0, "document_use": 0, "document_hits": 0,
	"nitro_spent": 0, "shortcuts": 0}
const COUNT_EVENTS := {"pass": "passes", "door": "door_denials", "spin": "spins", "recover": "recoveries",
	"use": "document_use", "hit": "document_hits", "fired": "document_hits", "shortcut": "shortcuts",
	"shove": "furniture_collisions", "flip": "furniture_collisions"}

var _fail: Array[String] = []


func _init() -> void:
	var opts := _options(OS.get_cmdline_user_args())
	if opts.is_empty():
		_report_exit()
		return
	var revision := "rules=%s cup_field=%d" % [opts.rules, CupRules.FIELD_REVISIONS[opts.rules]]
	var ref := _reference() if opts.rules == CupRules.REFERENCE else {}
	var groups := _selection(opts)
	if not _fail.is_empty():
		_report_exit(revision)
		return
	_art_budget(revision)
	var diverged := 0
	for group: Array in groups:
		var rows: Array[Dictionary] = []
		for setup: Dictionary in group:
			var m := run(setup)
			if m.is_empty():
				_fail.append("%s did not finish the full field by 165 s" % setup.key)
				continue
			rows.append(m)
			if ref.has(setup.key):
				diverged += int(_note_difference(setup.key, m, ref[setup.key]))
		if rows.size() != group.size():
			continue
		if opts.rules == CupRules.REFERENCE:
			_compare(group, rows, ref)
		_print_summary(revision, opts, group[0], rows)
	if opts.rules == CupRules.REFERENCE:
		print("chair3d pack: %s, %d individual races differ from the fixture (information)" % [revision, diverged])
	_report_exit(revision)


func _report_exit(revision := "") -> void:
	var label := " " + revision if not revision.is_empty() else ""
	if _fail.is_empty():
		print("chair3d pack: OK" + label)
	else:
		for message: String in _fail:
			print("chair3d pack: FAIL%s %s" % [label, message])
	quit(0 if _fail.is_empty() else 1)


func _options(args: PackedStringArray) -> Dictionary:
	var opts := {"rules": CupRules.REFERENCE, "level": CupRules.DEFAULT_LEVEL,
		"policy": "all", "duel": "both", "suite": "quick", "seeds": "", "case": ""}
	var seen := {}
	for arg: String in args:
		var parts := arg.split("=", true, 1)
		var key := parts[0].trim_prefix("--")
		if not arg.begins_with("--") or seen.has(key) \
				or (key != "nosave" and (parts.size() != 2 or not opts.has(key) or parts[1].is_empty())) \
				or (key == "nosave" and parts.size() != 1):
			_fail.append("unknown, duplicate or malformed argument %s" % arg)
			return {}
		seen[key] = true
		if key != "nosave":
			opts[key] = parts[1]
	opts.rules = CupRules.rules_name(opts.rules)
	var allowed := {"rules": CupRules.FIELD_REVISIONS, "level": CupRules.LEVELS,
		"duel": ["0", "1", "both"], "policy": ["all"] + POLICIES.keys(), "suite": ["quick", "tune", "holdout"]}
	for key: String in allowed:
		if opts[key] not in allowed[key]:
			_fail.append("invalid --%s=%s" % [key, opts[key]])
	if not _fail.is_empty():
		return {}
	var max_seeds := 16
	if opts.rules == CupRules.REFERENCE:
		if opts.suite != "quick":
			_fail.append("reference uses the 96 frozen Cups in --suite=quick")
	else:
		max_seeds = {"quick": 4, "tune": 64, "holdout": 128}[opts.suite]
		if opts.suite == "tune":
			if not seen.has("duel"):
				opts.duel = "0"
			elif opts.duel != "0":
				_fail.append("the tune suite uses --duel=0")
		if opts.suite == "holdout" and opts.duel == "1":
			max_seeds = 64
	if seen.has("seeds") and (not opts.seeds.is_valid_int() or int(opts.seeds) < 1 or int(opts.seeds) > max_seeds):
		_fail.append("--seeds must be an integer in 1..%d for this selection" % max_seeds)
	opts.seeds = int(opts.seeds) if seen.has("seeds") else max_seeds
	return opts if _fail.is_empty() else {}


func _selection(opts: Dictionary) -> Array:
	var groups := []
	for policy: String in POLICIES:
		if opts.policy != "all" and policy != opts.policy:
			continue
		for duel: int in [0, 1]:
			if opts.duel != "both" and duel != int(opts.duel):
				continue
			var count: int = opts.seeds
			if opts.rules == CupRules.V2:
				if opts.suite == "quick" and duel == 1 and policy != "drift":
					continue
				if opts.suite == "holdout" and duel == 1:
					count = mini(count, 64)
			var group := []
			for i in count:
				var idx := i + (64 if opts.suite == "holdout" else 0)
				var seed := 2001 + i if opts.rules == CupRules.REFERENCE else 1 + (17011 + 104729 * idx) % 1000000
				var key := "%s/%d/%d" % [policy, seed, duel]
				if opts.case.is_empty() or opts.case == key:
					group.append({"key": key, "policy": policy, "seed": seed, "duel": bool(duel),
						"rules": opts.rules, "level": opts.level, "id": 8, "chair": 0, "kit": 0})
			if not group.is_empty():
				groups.append(group)
	if groups.is_empty():
		_fail.append("no races match the requested selection")
	return groups


func _reference() -> Dictionary:
	var f := FileAccess.open(FIXTURE, FileAccess.READ)
	if f == null:
		_fail.append("fixture missing: tools/fixtures/chair3d/paired-cups.csv")
		return {}
	var head := f.get_csv_line()
	var required := ["policy", "seed", "duel", "driver", "chair", "kit", "rank", "finish_s",
		"lap2_samples", "lap2_alone_samples"]
	for column: String in required:
		if head.count(column) != 1:
			_fail.append("expected one fixture column named " + column)
			return {}
	var ref := {}
	var line_no := 1
	while f.get_position() < f.get_length():
		line_no += 1
		var line := f.get_csv_line()
		if line.size() != head.size():
			_fail.append("invalid fixture row %d" % line_no)
			return {}
		var row := {}
		for i in head.size():
			row[head[i]] = line[i]
		var key := "%s/%s/%s" % [row.policy, row.seed, row.duel]
		if ref.has(key):
			_fail.append("duplicate fixture row " + key)
			return {}
		if not _valid_reference_row(row):
			_fail.append("invalid fixture row %d (%s)" % [line_no, key])
			return {}
		ref[key] = row
	for policy: String in POLICIES:
		for duel in [0, 1]:
			for seed in range(2001, 2017):
				var key := "%s/%d/%d" % [policy, seed, duel]
				if not ref.has(key):
					_fail.append("missing fixture case " + key)
					return {}
	return ref


static func _valid_reference_row(row: Dictionary) -> bool:
	for key in ["seed", "rank", "lap2_samples", "lap2_alone_samples"]:
		if not row[key].is_valid_int():
			return false
	return row.policy in POLICIES and str(int(row.seed)) == row.seed and int(row.seed) in range(2001, 2017) \
		and row.duel in ["0", "1"] \
		and row.driver == "8" and row.chair == "0" and row.kit == "0" and int(row.rank) in range(1, 9) \
		and row.finish_s.is_valid_float() and float(row.finish_s) > 0.0 and float(row.finish_s) <= 165.0 \
		and int(row.lap2_samples) in range(1, 165 * Race.HZ + 1) \
		and int(row.lap2_alone_samples) in range(int(row.lap2_samples) + 1)


func _art_budget(revision: String) -> void:
	var bytes := 0
	for part in SharedArt.FILES:
		bytes += FileAccess.get_file_as_bytes(SharedArt.ART + part + ".scn").size()
	if bytes > 10 * 1048576:
		_fail.append("packed floor art exceeds 10 MiB")
	var props := (load(SharedArt.ART + "props.scn") as PackedScene).instantiate()
	var total := Vector2i.ZERO
	for i in 24:
		var body := props.find_child("prop_%d" % i, true, false) as Node3D
		if body == null:
			_fail.append("packed prop body %d is missing" % i)
			continue
		var counts := Vector2i.ZERO
		for child: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			if child.mesh != null:
				counts += _surface_counts(child.mesh)
		if counts.x < 1 or counts.x > 2:
			_fail.append("packed prop body %d has %d surfaces" % [i, counts.x])
		total += counts
	props.free()
	if total.x > 48 or total.y > 65000:
		_fail.append("props exceed 48 surfaces or 65,000 stored triangles")
	var city := (load(SharedArt.ART + "city.scn") as PackedScene).instantiate()
	var stage := Stage.new()
	var full := Vector2i.ZERO
	var low := Vector2i.ZERO
	for child: MeshInstance3D in city.find_children("*", "MeshInstance3D", true, false):
		full += _surface_counts(child.mesh)
		var simple := stage._simple_skyline(child.mesh)
		low += _surface_counts(simple)
		for i in simple.get_surface_count():
			var mat := simple.surface_get_material(i) as BaseMaterial3D
			if mat == null or not mat.disable_fog or mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				_fail.append("Low skyline needs fogless opaque surfaces")
	stage.free()
	city.free()
	if full.x > 6 or low.x > 6 or low.y > 10000:
		_fail.append("skyline exceeds six draws or Low exceeds 10,000 triangles")
	print("chair3d pack: art %.2f MiB, props %d surfaces/%d triangles, skyline %d/%d full and %d/%d Low (%s)" %
		[bytes / 1048576.0, total.x, total.y, full.x, full.y, low.x, low.y, revision])


static func _surface_counts(mesh: ArrayMesh) -> Vector2i:
	var triangles := 0
	for i in mesh.get_surface_count():
		var indices := mesh.surface_get_array_index_len(i)
		triangles += (indices if indices > 0 else mesh.surface_get_array_len(i)) / 3
	return Vector2i(mesh.get_surface_count(), triangles)


static func run(setup: Dictionary) -> Dictionary:
	var race := Race.new(setup)
	var pilot := Pilots.new(POLICIES[setup.policy])
	var me := race.player()
	var samples := 0
	var alone := 0
	var run_alone := 0
	var longest := 0
	var gaps: Array[float] = []
	var leading := 0
	var field := COUNTS.duplicate()
	var player := COUNTS.duplicate()
	var lap2 := COUNTS.duplicate()
	var result := {}
	while not race.complete and race.tick < 165 * Race.HZ:
		race.step(Race.TICK, pilot.command(race, race.tick) if not race.done else null)
		_count_events(race.events, field, player, lap2, me.lap == 2)
		race.events.clear()
		if race.done and result.is_empty():
			result = {"rank": me.rank, "finish": me.finish, "finish_progress_gap_m": _progress_gap(race)}
		if me.lap == 2 and me.finish <= 0.0:
			samples += 1
			var gap := _progress_gap(race)
			gaps.append(gap)
			if gap > 8.0:
				alone += 1
				run_alone += 1
				longest = maxi(longest, run_alone)
			else:
				run_alone = 0
			leading += int(me.rank == 1)
	if not race.complete:
		return {}
	var nearest_finish := INF
	for other: Race.Rider in race.riders:
		if other != me:
			nearest_finish = minf(nearest_finish, absf(other.finish - result.finish))
	for counts: Dictionary in [field, player, lap2]:
		counts["collisions"] = counts.rider_contacts + counts.wall_contacts + counts.furniture_collisions
	gaps.sort()
	result.merge({"samples": samples, "alone": alone, "longest": longest * Race.TICK,
		"median_gap": gaps[gaps.size() / 2] if not gaps.is_empty() else 0.0,
		"p90_gap": gaps[int(gaps.size() * .9)] if not gaps.is_empty() else 0.0,
		"near_s": (samples - alone) * Race.TICK, "leading": 100.0 * leading / maxf(1.0, samples),
		"winner_gap_s": result.finish - race.order[0].finish, "nearest_finish_gap_s": nearest_finish,
		"field": field, "player": player, "lap2": lap2})
	return result


static func _progress_gap(race: Race) -> float:
	var me := race.player()
	var gap := INF
	for other: Race.Rider in race.riders:
		if other != me:
			gap = minf(gap, absf(other.s - me.s))
	return gap


static func _count_events(events: Array, field: Dictionary, player: Dictionary, lap2: Dictionary, on_lap2: bool) -> void:
	var seen_bumps := {}
	for e: Dictionary in events:
		var counter: String = COUNT_EVENTS.get(e.type, "")
		var involves_player: bool = e.slot == 0
		match e.type:
			"bump":
				if e.other == -1:
					counter = "wall_contacts"
				else:
					if seen_bumps.has(e.seq):
						continue
					seen_bumps[e.seq] = true
					counter = "rider_contacts"
					involves_player = involves_player or e.seat == 0
			"boost":
				if e.cause in ["nitro", "double"]:
					counter = "nitro_spent"
			"fired":
				involves_player = e.seat == 0
		if not counter.is_empty():
			field[counter] += 1
			if involves_player:
				player[counter] += 1
				if on_lap2:
					lap2[counter] += 1


static func _note_difference(key: String, m: Dictionary, want: Dictionary) -> bool:
	if int(want.rank) == m.rank and absf(float(want.finish_s) - m.finish) <= 1e-3 \
			and int(want.lap2_alone_samples) == m.alone and int(want.lap2_samples) == m.samples:
		return false
	print("chair3d pack: note %s diverges: rank %d/%s finish %.5f/%s alone %d/%s of %d/%s" % [
		key, m.rank, want.rank, m.finish, want.finish_s, m.alone, want.lap2_alone_samples, m.samples, want.lap2_samples])
	return true


func _compare(group: Array, rows: Array[Dictionary], ref: Dictionary) -> void:
	var want := {"alone": 0.0, "finish": 0.0, "rank": 0.0}
	var got := want.duplicate()
	for i in rows.size():
		var w: Dictionary = ref[group[i].key]
		var m := rows[i]
		want.alone += 100.0 * float(w.lap2_alone_samples) / float(w.lap2_samples)
		want.finish += float(w.finish_s)
		want.rank += float(w.rank)
		got.alone += 100.0 * m.alone / maxf(1.0, m.samples)
		got.finish += m.finish
		got.rank += m.rank
	for metric: String in MARGIN:
		if absf(got[metric] - want[metric]) / rows.size() > MARGIN[metric]:
			_fail.append("%s duel %d: mean %s %.3f, original %.3f" % [
				group[0].policy, int(group[0].duel), metric, got[metric] / rows.size(), want[metric] / rows.size()])


static func _mean(rows: Array[Dictionary], key: String) -> float:
	var sum := 0.0
	for r: Dictionary in rows:
		sum += float(r[key])
	return sum / rows.size()


func _print_summary(revision: String, opts: Dictionary, setup: Dictionary, rows: Array[Dictionary]) -> void:
	var alone_pct: Array[float] = []
	var streaks: Array[float] = []
	var wins := 0
	var podiums := 0
	var alone_sum := 0.0
	for r: Dictionary in rows:
		var share: float = 100.0 * r.alone / maxf(1.0, r.samples)
		alone_pct.append(share)
		alone_sum += share
		streaks.append(r.longest)
		wins += int(r.rank == 1)
		podiums += int(r.rank <= 3)
	alone_pct.sort()
	streaks.sort()
	var n := rows.size()
	var label := "%s level=%s suite=%s policy=%s duel=%d" % [revision, opts.level, opts.suite, setup.policy, int(setup.duel)]
	print("chair3d pack: %s n=%d wins=%d podiums=%d rank=%.2f finish=%.2fs winner_gap=%.2fs nearest_finish_gap=%.2fs nearest_progress_at_finish=%.2fm" % [
		label, n, wins, podiums, _mean(rows, "rank"), _mean(rows, "finish"), _mean(rows, "winner_gap_s"),
		_mean(rows, "nearest_finish_gap_s"), _mean(rows, "finish_progress_gap_m")])
	print("chair3d pack: %s lap2 alone mean=%.1f%% median=%.1f%% longest mean=%.2fs p90=%.2fs near=%.2fs median_gap=%.1fm p90_gap=%.1fm leading=%.1f%%" % [
		label, alone_sum / n, (alone_pct[(n - 1) / 2] + alone_pct[n / 2]) / 2.0, _mean(rows, "longest"),
		streaks[ceili(n * .9) - 1], _mean(rows, "near_s"), _mean(rows, "median_gap"), _mean(rows, "p90_gap"), _mean(rows, "leading")])
	for scope in ["field", "player", "lap2"]:
		var means := {}
		for metric: String in rows[0][scope]:
			var sum := 0
			for r: Dictionary in rows:
				sum += int(r[scope][metric])
			means[metric] = snappedf(float(sum) / n, .01)
		print("chair3d pack: %s %s mean counts %s" % [label, scope, JSON.stringify(means)])
