extends SceneTree
## The race bench's check (docs/design/race-ai.md, "How we test it"; F 2026-11-09: "racing is the
## big part of the app ... build something progressive and reliable"). Headless, from the committed
## map (map/centrum.json), seeded, no city: runs a matrix of races with tools/race_bench.gd (the
## real traffic and the game's own race code), prints one line a race and the pass marks, and
## holds the marks against the ones recorded for its matrix in data/race_bench.json:
##   - a mark recorded "pass" that fails is a problem (exit 1): a change made the racers worse;
##   - a mark recorded "fail" that passes prints "racebench: WARN ..." (verify.sh shows WARN):
##     record the win with tools/race_bench.sh --write in the same change;
##   - a mark recorded "fail" that fails is the known state of the rebuild, listed in the OK line;
##   - a mark recorded "once:<machine>" passed on that machine only and is not held yet. A mark
##     that counts races among the town's cars is recorded "pass" only when it has passed on two
##     machines (Linux and macOS: a race in traffic is another draw of the town's cars on each,
##     docs/design/race-ai.md 7.5): `--write` on the first records "once:Linux", `--write` on the
##     other turns that into "pass", and a fail on either puts it back to "fail";
##   - a mark recorded "unsteady" is not held either way: it passes with one draw of the town's
##     cars and fails with the next, and the step that fixes it has not been built (the quick
##     matrix's Passes traffic: 8.3 s or 2.2 s behind a slower car with the same driver). It is set
##     by hand in data/race_bench.json, `--write` leaves it, and the step that owns the mark
##     records it as a pass when it passes with room to spare.
## The quick matrix (the default: the prototype race Powiśle -> Plac Trzech Krzyży with Pani
## Janusz, under a minute) is what tools/verify.sh and CI run; `--full` adds the second start, the
## guided first race under every situation, two more draws of the traffic, all six rivals, and
## the first race to the Palace, a finish whose circle another road runs through (a few minutes;
## tools/race_bench.sh).
##   godot --headless --path game --script res://tools/check_race_bench.gd [-- OPTIONS]
##   --full          the full matrix          --only=TEXT   only races whose id contains TEXT
##   --trace         once a second, what the rival does (use with --only)
##   --json=PATH     write every race's numbers to PATH (a file outside the repo's tracked data)
##   --against=PATH  show an earlier run's numbers (its --json file) beside this run's
##   --write         record this run's marks (its matrix's) in data/race_bench.json
##   --list          print the races' ids and quit
##   --part=K/N      run only every Nth race of the matrix, from the Kth (0 to N-1): its races go to
##                   --json and no mark is judged (tools/race_bench.sh --jobs=N runs the N parts
##                   side by side)
##   --merge=A,B,..  run no race: judge the races of these --part files together, as one run
## With Godot's own --verbose (before the --) every car driven through is printed where it happens.
## --real-car runs the graph-only Car harness at --fixed-fps 60. See tools/race_bench.sh for
## cohort, catch and run-count filters, --jobs=N, --guard and --collide=PRESET.
## Prints "check_race_bench: OK (...)" or the problems (exit 1).

const RealCarBench := preload("res://tools/real_car_bench.gd")
const Settings := preload("res://scripts/settings.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const Models := preload("res://scripts/models.gd")
const BASELINE := "res://data/race_bench.json"
const JANUSZ := "Janusz z Paszatem"
const SEBA := "Seba z Pragi"
## The full matrix's other draws of the town's cars (a spec's `seed`), beside each race's own.
const DRAWS := [3, 4]
const REAL_ROW := "real-car result "
const RaceSession := preload("res://scripts/race_session.gd")
const Traffic := preload("res://scripts/traffic.gd")

var _bench: RaceBench
var _results: Array = []
var _by_id := {}
var _problems: Array[String] = []
## Races that did not run to their end (a script error): a problem, never an OK.
var _broken := 0
## --against: the earlier run's races and marks by id.
var _before := {}
var _before_marks := {}
## --merge: the seconds the parts' races took, added up.
var _merged_secs := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if _option(args, "real-draw", "") != "":
		preload("res://tools/fakes.gd").require_fixed_fps(self, "check_race_bench")
	_run()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var draw := _option(args, "real-draw", "")
	if draw != "":
		await _run_real_draw(draw, "--trace" in args)
		return
	if "--real-car" in args:
		_run_real(args)
		return
	var full := "--full" in args
	var only := ""
	var json_path := ""
	var part := -1
	var parts := 1
	var merge := PackedStringArray()
	for a in args:
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
		elif a.begins_with("--json="):
			json_path = a.trim_prefix("--json=")
		elif a.begins_with("--part="):
			part = int(a.trim_prefix("--part=").get_slice("/", 0))
			parts = maxi(int(a.trim_prefix("--part=").get_slice("/", 1)), 1)
		elif a.begins_with("--merge="):
			merge = a.trim_prefix("--merge=").split(",", false)
		elif a.begins_with("--against="):
			_load_before(a.trim_prefix("--against="))
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_race_bench: %s" % _bench.error)
		quit(1)
		return
	var specs := _matrix(full)
	for k in specs.size():
		specs[k]["n"] = k
	if only != "":
		specs = specs.filter(func(s: Dictionary) -> bool: return RaceBench.race_id(s).contains(only))
	if part >= 0:
		specs = specs.filter(func(s: Dictionary) -> bool: return int(s["n"]) % parts == part)
	if "--list" in args:
		for s: Dictionary in specs:
			print(RaceBench.race_id(s))
		_bench.close()
		quit(0)
		return
	if specs.is_empty():
		print("check_race_bench: no race's id contains '%s' (--list prints the ids)" % only)
		_bench.close()
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	if merge.is_empty():
		if only == "" and part < 0:
			_sporting_replay()
		for s: Dictionary in specs:
			s["trace"] = "--trace" in args
			if not _race(s):
				_broken += 1
	var secs := (Time.get_ticks_msec() - t0) / 1000.0
	if not merge.is_empty():
		# (The parts' own seconds, added up: what the races took, not the wait for them.)
		secs = 0.0
		_broken = specs.size() - _merge(merge)
		secs = _merged_secs
	_bench.close()
	if part >= 0:
		# A part of a run: its races only (the marks are judged over all the parts, --merge).
		if json_path != "":
			_write_json(json_path, {"part": part, "seconds": secs, "races": _results})
		print("check_race_bench: part %d of %d, %d races in %.0f s%s" % [part, parts, _results.size(), secs, ", %d did not run" % _broken if _broken > 0 else ""])
		quit(1 if _broken > 0 else 0)
		return
	for c in root.get_children():
		c.queue_free()
	await process_frame
	# Every race of the matrix has to have run. (Found on the Mac, 2026-11-09: on a clone Godot had
	# never imported, the game's scripts did not load, no race ran, and this check said OK.)
	if _broken > 0:
		_problems.append("%d of %d races did not run (a script error above? a clone Godot has never opened needs `godot --headless --path game --import` first; tools/race_bench.sh and tools/verify.sh do it)" % [
				_broken, specs.size()])

	var marks := RaceBench.judge(_results)
	var matrix := "full" if full else "quick"
	# --write records what this run found, so its marks are not held against the old record
	# (a race that could not run stays a problem).
	var writing := "--write" in args and only == ""
	var recorded := _recorded(matrix, writing)
	var passing := PackedStringArray()
	var known := PackedStringArray()
	var unsteady := PackedStringArray()
	var once := PackedStringArray()
	print("")
	for m: Dictionary in marks:
		var want := String(recorded.get(m["id"], "?"))
		var now := "not run" if m["pass"] == null else ("pass" if m["pass"] else "FAIL")
		print("  %-16s %-8s recorded %-10s %s%s" % [m["title"], now, want, m["value"], "  [%s]" % m["worst"] if m["worst"] != "" else ""])
		if _before_marks.has(m["id"]) and String(_before_marks[m["id"]]["value"]) != String(m["value"]):
			print("  %-16s %-8s before: %s" % ["", "", _before_marks[m["id"]]["value"]])
		if m["pass"] == null:
			# A mark with a record that a whole run of its matrix cannot judge: its races are gone.
			if recorded.has(m["id"]) and only == "":
				_problems.append("%s is recorded as %s and this run did not judge it" % [m["title"], want])
			continue
		if want == "unsteady":
			unsteady.append("%s (%s this run)" % [m["title"], "passes" if m["pass"] else "fails"])
		elif want.begins_with("once:"):
			once.append("%s (%s here; passed on %s)" % [m["title"], "passes" if m["pass"] else "fails", want.trim_prefix("once:")])
			if only == "" and not writing and (not m["pass"] or want != "once:" + OS.get_name()):
				print("racebench: WARN %s %s on %s and is recorded as passing on %s only: record it (tools/race_bench.sh --write)" % [
						m["title"], "passes" if m["pass"] else "fails", OS.get_name(), want.trim_prefix("once:")])
		elif m["pass"]:
			passing.append(m["title"])
			if want == "fail" and only == "" and not writing:
				print("racebench: WARN %s now passes: record it in game/data/race_bench.json (tools/race_bench.sh --write)" % m["title"])
		else:
			known.append(m["title"])
			if want != "fail" and only == "" and not writing:
				_problems.append("%s fails and is recorded as %s: %s [%s]" % [m["title"], want, m["value"], m["worst"]])
	# Racer AI step 6b part 2: the police chase, old against new on clear roads, a line a chaser.
	var table: PackedStringArray = RaceBench.chase_balance(_results.filter(func(r: Dictionary) -> bool: return r.get("tuning", "") == "chase" and not r.has("error")))["table"]
	if not table.is_empty():
		print("\n  The police chase, old / new on clear roads:")
		for line in table:
			print("    " + line)
	# Racer AI step 6b part 3: the crazy drivers, old against new on clear roads, a line a pair.
	var crazy_table: PackedStringArray = RaceBench.crazy_pace(_results.filter(func(r: Dictionary) -> bool: return r.get("tuning", "") == "crazy" and not r.has("error")))["table"]
	if not crazy_table.is_empty():
		print("\n  The crazy drivers, old / new on clear roads:")
		for line in crazy_table:
			print("    " + line)
	for r: Dictionary in _results:
		if r.has("error"):
			_problems.append(String(r["error"]))
	if json_path != "":
		_write_json(json_path, {"matrix": matrix, "seconds": secs, "marks": marks, "races": _results})
	if writing:
		_record(matrix, marks)
	if _problems.is_empty():
		print("check_race_bench: OK (%s matrix, %d races in %.0f s · pass: %s · known fails of the rebuild: %s%s%s)" % [
				matrix, _results.size(), secs, ", ".join(passing) if not passing.is_empty() else "none",
				", ".join(known) if not known.is_empty() else "none",
				" · unsteady, not held: %s" % ", ".join(unsteady) if not unsteady.is_empty() else "",
				" · passed on one machine, not held: %s" % ", ".join(once) if not once.is_empty() else ""])
		quit(0)
	else:
		for p in _problems:
			print("  PROBLEM " + p)
		print("check_race_bench: %d problems, the first: %s" % [_problems.size(), _problems[0]])
		quit(1)


func _sporting_replay() -> void:
	var spec := _spec("Janusz z Paszatem", "ladder", "tamka", "clear", "none")
	var reference := _bench.race(spec)
	if not reference.get("finished", false):
		_problems.append("Janusz's reference sporting replay did not finish")
	spec["sporting_body"] = true
	var before := Models.rich_road
	for rich: bool in [false, true]:
		Models.rich_road = rich
		var replay := _bench.race(spec)
		for key: String in ["finished", "time", "top_kmh", "edges", "edge_s", "winner"]:
			if not reference.has(key) or not replay.has(key) or reference[key] != replay[key]:
				_problems.append("Janusz sporting replay differs at %s (%s detail)" % [key, "rich" if rich else "lean"])
	Models.rich_road = before
	print("racebench: Janusz replay compared with lean and rich sporting bodies")


## The races to run. Quick: the prototype race from Tamka (where F raced) with Janusz z Paszatem: a
## ladder race on clear roads against every test player, in heavy traffic, with the street
## blocked and with a crash; the guided first race; the three forced routes from Leszczyńska;
## one race twice; Janusz alone in three more draws of the traffic. Full: both starts and both tunings under everything, all six rivals, and the
## guided first race to the Palace from Marszałkowska (RaceBench.PALACE: the finish's circle).
func _matrix(full: bool) -> Array:
	var out: Array = []
	for player: String in RaceBench.PLAYERS:
		out.append(_spec(JANUSZ, "ladder", "tamka", "clear", player))
	for player: String in (RaceBench.PLAYERS if full else ["none", "stopped", "average", "follower"]):
		out.append(_spec(JANUSZ, "ladder", "tamka", "heavy", player))
	for situation: String in ["blocked", "crash"]:
		for player: String in (["none", "average", "follower"] if full else ["none"]):
			out.append(_spec(JANUSZ, "ladder", "tamka", situation, player))
	for player: String in (RaceBench.PLAYERS if full else ["none", "stopped", "average", "follower"]):
		out.append(_spec(JANUSZ, "first", "tamka", "clear", player))
	# Route sense: the free choice from Leszczyńska and each of the three routes forced.
	out.append(_spec(JANUSZ, "ladder", "leszczynska", "clear", "none"))
	for route: String in RaceBench.ROUTES:
		var s := _spec(JANUSZ, "ladder", "leszczynska", "clear", "none")
		s["via"] = RaceBench.ROUTES[route]
		s["via_name"] = route
		out.append(s)
	# The same race twice (heavy traffic: the most there is to differ).
	out.append(_spec(JANUSZ, "ladder", "tamka", "heavy", "average"))
	# Racer AI step 5b: the wrong-way hop (one block of one-way Żelazna): Seba dares it on clear
	# roads and refuses it with a car parked on the street, Zbyszek does not dare it.
	for pair: Array in [[SEBA, "clear"], [SEBA, "parked"], ["Taksiarz Zbyszek", "clear"]]:
		var hop := _spec(pair[0], "ladder", RaceBench.HOP_START, pair[1], "none")
		hop["finish"] = RaceBench.HOP_FINISH
		out.append(hop)
	# The pro (RaceBench.PRO, F 2026-11-19): the best a real player does, against Janusz (her rung
	# and the guided first race), and in the full matrix against every rung.
	for tuning: String in ["ladder", "first"]:
		out.append(_spec(JANUSZ, tuning, "tamka", "clear", RaceBench.PRO))
	if full:
		for rung: Dictionary in RaceBench.Ladder.RUNGS:
			if rung["rival"] != JANUSZ:
				out.append(_spec(rung["rival"], "ladder", "tamka", "clear", RaceBench.PRO))
		for tuning: String in ["ladder", "first"]:
			out.append(_spec(JANUSZ, tuning, "leszczynska", "clear", RaceBench.PRO))
	if not full:
		# Janusz alone in other draws of the town's cars: what one race in traffic with a player is
		# held against (RaceBench.INDEPENDENCE_ONE).
		for draw: int in [1, 2, 3]:
			var s := _spec(JANUSZ, "ladder", "tamka", "heavy", "none")
			s["seed"] = draw
			s["reference"] = true
			out.append(s)
		out.append_array(_pack_matrix(false))
		out.append_array(_chase_matrix(false))
		out.append_array(_crazy_matrix(false))
		return out
	# Route sense in traffic: the free choice from Leszczyńska is in the loop below.
	for route: String in RaceBench.ROUTES:
		var s := _spec(JANUSZ, "ladder", "leszczynska", "heavy", "none")
		s["via"] = RaceBench.ROUTES[route]
		s["via_name"] = route
		out.append(s)
	# Two more draws of the town's cars.
	for draw: int in [1, 2]:
		for player: String in ["none", "average"]:
			var s := _spec(JANUSZ, "ladder", "tamka", "heavy", player)
			s["seed"] = draw
			out.append(s)
	for situation: String in ["heavy", "blocked", "crash"]:
		for player: String in (RaceBench.PLAYERS if situation == "heavy" else ["none", "average"]):
			out.append(_spec(JANUSZ, "first", "tamka", situation, player))
	for tuning: String in ["ladder", "first"]:
		for situation: String in RaceBench.SITUATIONS:
			for player: String in RaceBench.PLAYERS:
				if tuning == "ladder" and situation == "clear" and player == "none":
					continue
				if situation in ["blocked", "crash"] and not player in ["none", "average"]:
					continue
				if situation == "parked":
					continue  # the hop course's own situation (step 5b, below)
				out.append(_spec(JANUSZ, tuning, "leszczynska", situation, player))
	for rung: Dictionary in RaceBench.Ladder.RUNGS:
		if rung["rival"] == JANUSZ:
			continue
		for situation: String in ["clear", "heavy"]:
			for player: String in ["none", "stopped", "average"]:
				out.append(_spec(rung["rival"], "ladder", "tamka", situation, player))
	# A finish whose circle another road runs through: the first race to the Palace as the whole
	# game ran it, on clear roads and in traffic, alone and with a player about.
	for situation: String in ["clear", "heavy"]:
		for player: String in ["none", "average"]:
			var s := _spec(JANUSZ, "first", RaceBench.PALACE_START, situation, player)
			s["finish"] = RaceBench.PALACE
			out.append(s)
	# Step 4b's courses (docs/design/race-ai.md 7.1; each had only been measured with a scratch
	# spec). Every rung alone on clear roads on the two other courses: the ladder holds on a
	# course with a choice of routes and on a wide, short one.
	for rung: Dictionary in RaceBench.Ladder.RUNGS:
		if rung["rival"] != JANUSZ:
			out.append(_spec(rung["rival"], "ladder", "leszczynska", "clear", "none"))
		var s := _spec(rung["rival"], "ladder", RaceBench.PALACE_START, "clear", "none")
		s["finish"] = RaceBench.PALACE
		out.append(s)
	# A wide street (Marszałkowska to the Palace, two and three lanes each way) in Busy traffic
	# with a player who never leaves the line: the rival is out of the town's cars all the way
	# and pays the delay it expects there, which was fitted on narrower streets.
	for player: String in ["none", "stopped", "average"]:
		var s := _spec(SEBA, "ladder", RaceBench.PALACE_START, "heavy", player)
		s["finish"] = RaceBench.PALACE
		out.append(s)
	# The whole game's `--race=0`: Seba from the map's spawn to the Palace, on clear roads and in
	# the game's own Low traffic.
	for situation: String in ["clear", "low"]:
		for player: String in (["none", "average"] if situation == "low" else ["none"]):
			var s := _spec(SEBA, "ladder", RaceBench.SPAWN_START, situation, player)
			s["finish"] = RaceBench.PALACE
			out.append(s)
	# Low traffic on the prototype race, alone and with the average player.
	for player: String in ["none", "average"]:
		out.append(_spec(JANUSZ, "ladder", "tamka", "low", player))
		out.append(_spec(JANUSZ, "first", "tamka", "low", player))
	# The final's last stretch: from the middle of Most Poniatowskiego to Trzy mosty's finish.
	for situation: String in ["clear", "low"]:
		out.append(_spec(RaceBench.FINAL_RIVAL, "final", RaceBench.FINAL_START, situation, "none"))
	# Racer AI step 5: the race through a yard (race links), on clear roads and in Low traffic: Janusz
	# and Zbyszek know the yard, Słoik knows none.
	for who: String in [JANUSZ, "Słoik z Radomia", "Taksiarz Zbyszek"]:
		for situation: String in ["clear", "low"]:
			var s := _spec(who, "ladder", RaceBench.YARD_START, situation, "none")
			s["finish"] = RaceBench.YARD_FINISH
			out.append(s)
	# Racer AI step 5b: the rest of the hop course (Seba and Zbyszek on clear roads and Seba with
	# a car parked on the street are in the quick matrix): Mike dares it too, Janusz does not;
	# and all four in Low traffic.
	for who: String in [SEBA, "Mordor Mike", "Taksiarz Zbyszek", JANUSZ]:
		for situation: String in ["clear", "parked", "low"]:
			if situation != "low" and (who == SEBA or (who == "Taksiarz Zbyszek" and situation == "clear")):
				continue
			var s := _spec(who, "ladder", RaceBench.HOP_START, situation, "none")
			s["finish"] = RaceBench.HOP_FINISH
			out.append(s)
	# Other draws of the town's cars: every race in traffic above again with each of DRAWS, so a
	# mark that counts them is read over three draws and not one (Independence: a pair's time
	# over its draws; the contact counts: draw by draw). Draws 3 and 4 are the ones in which
	# step 3's and step 4a's rival turned back behind a player's car that only waited.
	# (The race run twice is in the list twice: each draw of it once.)
	var seen := {}
	for s: Dictionary in out.duplicate():
		if RaceBench._in_traffic(s) and not s.has("seed") and not s.has("via"):
			for draw: int in DRAWS:
				var again: Dictionary = s.duplicate()
				again["seed"] = draw
				var id := RaceBench.race_id(again)
				if not seen.has(id):
					seen[id] = true
					out.append(again)
	# Racer AI step 6b part 1b: the night club's pack (last, so the races above keep their numbers).
	out.append_array(_pack_matrix(true))
	# Racer AI step 6b part 2: the police chase, old and new (after the pack, for the same reason).
	out.append_array(_chase_matrix(true))
	# Racer AI step 6b part 3: the crazy drivers, old and new (after the chase, for the same reason).
	out.append_array(_crazy_matrix(true))
	return out


## Seed indices are shared across catch modes and builds.
func _real_matrix(args: PackedStringArray) -> Array[Dictionary]:
	var traffic := _option(args, "traffic", Settings.TRAFFIC_KEYS[Settings.DEFAULT_TRAFFIC])
	var level := Settings.TRAFFIC_KEYS.find("busy" if traffic == "heavy" else traffic)
	if level < 0:
		return []
	if "--guard" in args:
		return [_real_spec("guided", "pro", "on", 1, level), _real_spec("guided", "pro", "on", 2, level),
				_real_spec("guided", "pro", "off", 1, level), _real_spec("mike", "novice", "on", 0, level)]
	var only := _option(args, "only", "")
	var cohort := _option(args, "cohort", "")
	var catch := _option(args, "catch", "")
	var count := _option(args, "runs", "3")
	var specs: Array[Dictionary] = []
	if (cohort != "" and cohort not in RealCarBench.COHORTS) or (catch != "" and catch not in ["on", "off"]):
		return specs
	if not count.is_valid_int() or int(count) < 1:
		return specs
	for scenario: String in RealCarBench.SCENARIOS:
		for c: String in RealCarBench.COHORTS if cohort == "" else [cohort]:
			for mode: String in ["on", "off"] if catch == "" else [catch]:
				for draw in int(count):
					var spec := _real_spec(scenario, c, mode, draw, level, "--stock" in args)
					if only == "" or String(spec["id"]).contains(only):
						specs.append(spec)
	return specs


static func _real_spec(scenario: String, cohort: String, catch: String, draw: int, traffic_level: int, stock := false) -> Dictionary:
	var build := "stock" if stock else "class"
	return {"id": "%s/%s/%s/%s/%d" % [scenario, cohort, catch, build, draw],
			"scenario": scenario, "cohort": cohort, "catch": catch, "build": build, "seed": draw,
			"traffic_level": traffic_level}


static func _option(args: PackedStringArray, key: String, fallback: String) -> String:
	var prefix := "--%s=" % key
	for a: String in args:
		if a.begins_with(prefix):
			return a.trim_prefix(prefix)
	return fallback


## One race per process, including a fresh physics world and fresh script statics. Each worker
## runs disjoint draws, and results go back in matrix order for every worker count.
static func _real_worker(specs: Array[Dictionary], first: int, stride: int, trace: bool) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for k in range(first, specs.size(), stride):
		var spec := specs[k]
		var flags := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
				"--fixed-fps", "60", "--quit-after", "140000", "--script", "res://tools/check_race_bench.gd",
				"--", "--nosave", "--real-draw=" + Marshalls.utf8_to_base64(JSON.stringify(spec))])
		if trace:
			flags.append("--trace")
		var output := []
		var code := OS.execute(OS.get_executable_path(), flags, output, true)
		var result: Variant = null
		for line: String in ("".join(output)).split("\n", false):
			if line.begins_with(REAL_ROW):
				result = JSON.parse_string(line.trim_prefix(REAL_ROW))
			elif not line.begins_with("Godot Engine"):
				print(line)
		var row := spec.duplicate()
		if code == 0 and result is Dictionary and result.get("id") == spec["id"]:
			row = result
		else:
			row["error"] = "draw process returned no valid result (exit %d)" % code
		row["n"] = k
		rows.append(row)
		print("real-car %s · player %s s · rival %s s · boost %.3f · %s" % [
				row["id"], row.get("player_s"), row.get("rival_s"), float(row.get("max_boost", 0.0)),
				row.get("error", "rivals %d finished, %d DNF · longest stall %.2f s · %d recovery episodes · finite %s, jumps %d, unsticks %d" % [
					row.get("rival_finishes", 0), row.get("rival_dnfs", 0), row.get("longest_rival_stall_s", 0.0),
					row.get("recovery_episodes", 0), row.get("finite", false), row.get("player_jumps", -1), row.get("unsticks", -1)])])
	return rows


func _real_draws(specs: Array[Dictionary], jobs: int, trace: bool) -> Array[Dictionary]:
	var count := mini(jobs, specs.size())
	if count == 1:
		return _real_worker(specs, 0, 1, trace)
	var workers: Array[Thread] = []
	for k in count:
		var worker := Thread.new()
		var err := worker.start(_real_worker.bind(specs, k, count, trace))
		if err == OK:
			workers.append(worker)
		else:
			_problems.append("cannot start real-car worker %d (%s)" % [k, error_string(err)])
	var rows: Array[Dictionary] = []
	for worker: Thread in workers:
		rows.append_array(worker.wait_to_finish())
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["n"]) < int(b["n"]))
	return rows


func _run_real_draw(draw: String, trace: bool) -> void:
	var spec: Variant = JSON.parse_string(Marshalls.base64_to_utf8(draw))
	if spec is not Dictionary or Engine.physics_ticks_per_second != 60:
		print("check_race_bench: FAIL real-car draw needs a race spec and 60 Hz physics")
		quit(1)
		return
	seed(int(spec["seed"]))
	var bench := RaceBench.new()
	if not bench.open(root):
		print("check_race_bench: FAIL %s" % bench.error)
		quit(1)
		return
	var real := RealCarBench.new(bench, self)
	var row := await real.run(spec, trace)
	bench.close()
	print(REAL_ROW + JSON.stringify(row, "", false, true))
	quit()


## Real-car measurements and the quick guard share the draw runner.
func _run_real(args: PackedStringArray) -> void:
	var guard := "--guard" in args
	var specs := _real_matrix(args)
	var preset := RealCarBench.Car.CollideRules.parse(_option(args, "collide", String(RealCarBench.COLLISION_PRESET)))
	if preset != RealCarBench.COLLISION_PRESET:
		for spec: Dictionary in specs:
			spec["collide"] = String(preset)
	var jobs := _option(args, "jobs", "1")
	if specs.is_empty() or not jobs.is_valid_int() or int(jobs) < 1:
		print("check_race_bench: FAIL invalid real-car filters, traffic level, run count or worker count")
		quit(2)
		return
	if "--list" in args:
		for spec: Dictionary in specs:
			print(spec["id"])
		quit(0)
		return
	var json_path := _option(args, "json", "")
	var md_path := _option(args, "markdown", "")
	var wall0 := Time.get_ticks_msec()
	var trace := "--trace" in args
	var rows := _real_draws(specs, 1 if guard else int(jobs), trace)
	for row: Dictionary in rows:
		if row.has("error"):
			_problems.append("%s · %s" % [row["id"], row["error"]])
	if guard and _problems.is_empty():
		_guard_real(specs, rows, preset)
		# Reverse two different draws and dispatch them on two workers. Compare by draw, including
		# the nonzero seed that previously changed with its position in the batch.
		var replay := _real_draws([specs[1], specs[0]], 2, trace)
		if replay.size() == 2:
			for k in replay.size():
				var original := rows[1 - k].duplicate()
				original["n"] = k
				if replay[k] != original:
					_problems.append("%s · replay differs with reversed draws and two workers" % original["id"])
	var summary := _real_summary(rows)
	var traffic_name: String = Settings.TRAFFIC_NAMES[int(specs[0]["traffic_level"])]
	if json_path != "":
		_write_json(json_path, {"map": "graph-only", "traffic": traffic_name, "physics_hz": 60,
				"collision_preset": String(preset),
				"races": rows, "summary": summary})
	if md_path != "":
		var file := FileAccess.open(md_path, FileAccess.WRITE)
		if file == null:
			_problems.append("cannot write %s" % md_path)
		else:
			file.store_string(_real_markdown(summary, rows, traffic_name))
	for problem: String in _problems:
		print("check_race_bench: FAIL %s" % problem)
	var result := "OK" if _problems.is_empty() else "FAIL"
	# (The CI job log shows only this line, so it carries the first reason.)
	print("check_race_bench: %s (real-car %s, %d races, graph-only, %.1f s)%s" % [
			result, "guard" if guard else "bench", rows.size(), (Time.get_ticks_msec() - wall0) / 1000.0,
			"" if _problems.is_empty() else " · " + _problems[0]])
	quit(0 if _problems.is_empty() else 1)


## Medium's guided finishes in physics ticks, in the order of the three guided guard draws.
const MEDIUM_TICKS: Array[int] = [2454, 3533, 2454]
## A guided race is chaotic: 0.1 mm at the start moves its finish between 45 and 59 s, and two kinds of CPU
## drive two different races. So what one start may do by bad luck counts only when it is there again from one
## of these starts (m aside). A missed finish, a jump or a broken number fails at once.
const OTHER_STARTS: Array[float] = [0.001, -0.001]
## The game kicks a car free that queued cars have wedged for 1.5 s (car.gd `_unstick`, nothing fixed near).
## That is its job, and it came as often with Medium as with Mid2: in 1 of 32 races with other traffic each,
## and in 4 and 2 of 50 starts of one race (2026-12-31). One draw of the guard may need it, once.
const MOST_KICKS := 1
const MOST_KICKED_DRAWS := 1


## The guard gates physical validity and the requested bench settings.
func _guard_real(specs: Array[Dictionary], rows: Array[Dictionary], preset: StringName) -> void:
	var kicked := 0
	for k in rows.size():
		var r := rows[k]
		kicked += int(r["unsticks"] > 0)
		var broken := _real_broken(r, preset)
		if broken != "":
			_problems.append("%s · %s" % [r["id"], broken])
			continue
		var luck := _real_luck(r, k, preset)
		if luck == "":
			continue
		var others: Array[Dictionary] = []
		for aside: float in OTHER_STARTS:
			var spec := specs[k].duplicate()
			spec["nudge"] = aside
			others.append(spec)
		print("real-car %s · %s: driven again from %d other starts" % [r["id"], luck, others.size()])
		for o: Dictionary in _real_draws(others, 2, false):
			var again: String = String(o["error"]) if o.has("error") else _real_broken(o, preset)
			if again == "":
				again = _real_luck(o, k, preset)
			if again != "":
				_problems.append("%s · %s, and from %.3f m aside: %s" % [r["id"], luck, o["nudge"], again])
	if kicked > MOST_KICKED_DRAWS:
		_problems.append("a rescue kick in %d of %d draws, more than %d" % [kicked, rows.size(), MOST_KICKED_DRAWS])
	if rows[3]["phone_s"] == null:
		_problems.append("Mike's phone event did not fire")
	_guard_final_finish()


## What no start may do ("" when all is well).
func _real_broken(r: Dictionary, preset: StringName) -> String:
	if r["player_dnf"] or r["rival_dnfs"] != 0 or not r["finite"] or r["player_jumps"] != 0 or r["rival_jumps"] != 0:
		return "expected two finite finishes without a jump (player out %s, rivals out %d, finite %s, jumps %d and %d)" % [
				r["player_dnf"], r["rival_dnfs"], r["finite"], r["player_jumps"], r["rival_jumps"]]
	if float(r["player_s"]) <= 0.0 or float(r["rival_s"]) <= 0.0:
		return "nonpositive crossing time"
	if r["player_collision_preset"] != preset or r["traffic_collision_preset"] != preset:
		return "player and traffic must both use %s" % preset
	var boost := float(r["max_boost"])
	var cap := float(r["opponents"][0]["catch_cap"])
	if (r["catch"] == "off" and (boost != 1.0 or cap != 1.0)) or (r["catch"] == "on" and (boost > 1.6 or cap > 1.6)):
		return "unexpected boost %.6f" % boost
	var trace: Dictionary = r.get("trace", {})
	if trace.get("sample_hz") != 5 or trace.get("rivals", []).size() != r["opponents"].size():
		return "expected a 5 Hz trace for each rival"
	return ""


## What one unlucky start may do, but not every start ("" when it didn't).
func _real_luck(r: Dictionary, k: int, preset: StringName) -> String:
	if r["unsticks"] > MOST_KICKS:
		return "%d rescue kicks" % r["unsticks"]
	if preset == RealCarBench.Car.CollideRules.MID2 and k < MEDIUM_TICKS.size() \
			and roundi(float(r["player_s"]) * 60.0) > MEDIUM_TICKS[k] + 60:
		return "%.1f s, more than 1 s behind Medium" % r["player_s"]
	return ""


func _guard_final_finish() -> void:
	var bench := RaceBench.new()
	if not bench.open(root):
		_problems.append("cannot open the final finish fixture · %s" % bench.error)
		return
	var real := RealCarBench.new(bench, self)
	var course := real._build_course("final")
	if course.is_empty():
		_problems.append("cannot build the final finish fixture")
		bench.close()
		return
	var goal: Vector3 = course["goal"]
	var checkpoints := PackedFloat64Array([1.0, 2.0, 3.0])
	# Cross on and between rank ticks, with Seba a frame before, alongside, or after.
	for frame: int in [240, 241]:
		var t := (frame + 1) * RealCarBench.DT
		for rival_offset: int in [-1, 0, 1]:
			var session := RaceSession.new()
			session.legs = course["legs"]
			session.home_circle = false
			var rival := RaceSession.Racer.new()
			rival.d = Traffic.Driver.new()
			rival.started = true
			rival.leg = session.legs.size() - 1
			session.racers.append(rival)
			if rival_offset < 0:
				rival.d.arrived = true
				real._advance_finishes(session, course, goal, checkpoints, t - RealCarBench.DT, false)
			rival.d.arrived = rival_offset <= 0
			var place := real._advance_finishes(session, course, goal, checkpoints, t, true)
			if place != (2 if rival_offset < 0 else 1) or rival.home != (rival_offset <= 0):
				_problems.append("final finish · wrong place or finish frame (frame %d, Seba offset %d, player place %d)" %
						[frame, rival_offset, place])
	bench.close()


## Aggregates include every draw in the win and DNF counts. Gaps use paired finishes only.
static func _real_summary(rows: Array[Dictionary]) -> Array[Dictionary]:
	var groups := {}
	for row: Dictionary in rows:
		if row.has("error"):
			continue
		var id := String(row["id"]).rsplit("/", false, 1)[0]
		if not groups.has(id):
			groups[id] = []
		groups[id].append(row)
	var summary: Array[Dictionary] = []
	for id: String in groups:
		var races: Array = groups[id]
		var gaps: Array[float] = []
		var players: Array[float] = []
		var rivals: Array[float] = []
		var places: Array[float] = []
		var wins := 0
		var close := 0
		var player_dnfs := 0
		var rival_dnfs := 0
		var reversals := 0
		var visible := 0.0
		var stall := 0.0
		for row: Dictionary in races:
			if row["gap_s"] != null:
				gaps.append(row["gap_s"])
				close += int(absf(row["gap_s"]) < 2.0)
			if row["player_s"] != null:
				players.append(row["player_s"])
				places.append(row["place"])
			if row["rival_s"] != null:
				rivals.append(row["rival_s"])
			wins += int(row["place"] == 1)
			player_dnfs += int(row["player_dnf"])
			rival_dnfs += int(row["rival_dnfs"])
			reversals += int(row["lead_reversals"])
			visible += float(row["visible_s"])
			stall += float(row["stall_s"])
		gaps.sort()
		summary.append({"id": id, "runs": races.size(), "wins": wins, "win_rate": float(wins) / races.size(),
				"gap_median_s": _median(gaps), "gap_iqr_s": _percentile(gaps, 0.75) - _percentile(gaps, 0.25) if not gaps.is_empty() else null,
				"player_median_s": _median(players), "rival_median_s": _median(rivals), "place_median": _median(places),
				"close": close, "player_dnfs": player_dnfs, "rival_dnfs": rival_dnfs,
				"lead_mean": float(reversals) / races.size(), "visible_mean_s": visible / races.size(), "stall_mean_s": stall / races.size()})
	return summary


static func _percentile(sorted: Array[float], p: float) -> float:
	var k := p * (sorted.size() - 1)
	return lerpf(sorted[floori(k)], sorted[ceili(k)], fmod(k, 1.0))


static func _median(samples: Array[float]) -> Variant:
	if samples.is_empty():
		return null
	samples.sort()
	return _percentile(samples, 0.5)


static func _number(value: Variant) -> String:
	return "—" if value == null else "%.1f" % float(value)


static func _real_markdown(summary: Array[Dictionary], rows: Array[Dictionary], traffic_name: String) -> String:
	var lines := PackedStringArray([
		"Graph-only real-car races at 60 Hz in %s traffic with Mid collisions for both player and traffic. Gap is rival minus player in seconds. For the meet, rival time is the first opponent across. Times, gap and place are medians. Reversals, visibility and player stalls are means." % traffic_name,
		"", "| Scenario / cohort / catch / build | Wins / N | Player s | Rival s | Gap s | IQR s | Player / rival DNFs | Close | Place | Lead reversals | Visible s | Stall s |",
		"|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|"])
	for r: Dictionary in summary:
		lines.append("| %s | %d/%d | %s | %s | %s | %s | %d / %d | %d | %s | %s | %s | %s |" % [
				r["id"], r["wins"], r["runs"], _number(r["player_median_s"]), _number(r["rival_median_s"]),
				_number(r["gap_median_s"]), _number(r["gap_iqr_s"]), r["player_dnfs"], r["rival_dnfs"], r["close"],
				_number(r["place_median"]), _number(r["lead_mean"]), _number(r["visible_mean_s"]), _number(r["stall_mean_s"])])
	lines.append_array(["", "A rival stall counts consecutive racing frames below 0.5 m/s in either direction.",
			"", "| Race | Rival finishes | Rival DNFs | Longest rival stall (s) | Recovery episodes |",
			"|---|---:|---:|---:|---:|"])
	for r: Dictionary in rows:
		if not r.has("error"):
			lines.append("| %s | %d | %d | %.2f | %d |" % [r["id"], r["rival_finishes"], r["rival_dnfs"],
					r["longest_rival_stall_s"], r["recovery_episodes"]])
	lines.append_array(["", "## Rival traces", "",
		"Stalls require one second below 1 m/s with less than 0.2 m of travel per sample. Tram, walker/cut and signal waits are counted separately. Reasons show episodes / seconds. Bypasses show visible / unseen firings.",
		"", "| Draw | Rival | Sampled s | Stalls / stuck s | Waits / wait s | Reasons | Cross ignore | Squeeze | Shoulder | U-turn exits | Route replacements | Lead changes |",
		"|---|---|---:|---:|---:|---|---:|---:|---:|---:|---:|---:|"])
	for row: Dictionary in rows:
		for rival: Dictionary in row.get("trace", {}).get("rivals", []):
			var reasons := PackedStringArray()
			for reason: String in rival["reasons"]:
				var count: Dictionary = rival["reasons"][reason]
				if count["seconds"] > 0.0:
					reasons.append("%s %d / %.1f" % [reason.replace("_", " "), count["episodes"], count["seconds"]])
			var cells := PackedStringArray([row["id"], rival["name"], _number(rival["sampled_s"]),
				"%d / %.1f" % [rival["stall_episodes"], rival["stuck_s"]], "%d / %.1f" % [rival["wait_episodes"], rival["wait_s"]],
				", ".join(reasons) if not reasons.is_empty() else "—"])
			for kind: String in ["cross_ignore", "squeeze", "shoulder"]:
				var count: Dictionary = rival["bypasses"][kind]
				cells.append("%d / %d" % [count["visible"], count["unseen"]])
			cells.append_array(["%d" % rival["uturn_exits"], "%d" % rival["route_replacements"], "%d" % rival["lead_changes"]])
			lines.append("| " + " | ".join(cells) + " |")
	return "\n".join(lines) + "\n"


## The night club's pack race (RaceBench `pack`: a row per racer, and on clear roads alone each
## racer by itself first). Quick: on clear roads alone. Full: clear roads and Busy traffic, alone
## and with the average test player.
func _pack_matrix(full: bool) -> Array:
	var out: Array = []
	for situation: String in (["clear", "heavy"] if full else ["clear"]):
		for player: String in (["none", "average"] if full else ["none"]):
			out.append({"rival": "club", "tuning": "pack", "start_name": RaceBench.PACK_START, "situation": situation, "player": player})
	return out


## The police chase (RaceBench `chase`: a row per chaser). Quick: one chaser on the racers' driver
## after the average player on clear roads. Full: every course, clear roads and Busy traffic, the
## average and the fast player, one and two chasers, the old driver and the new.
func _chase_matrix(full: bool) -> Array:
	var out: Array = []
	if not full:
		out.append({"rival": "chase", "tuning": "chase", "mode": "new", "course": "powisle", "situation": "clear", "player": "average", "chasers": 1})
		return out
	for course: String in RaceBench.CHASE_COURSES:
		for situation: String in ["clear", "heavy"]:
			for player: String in RaceBench.CHASE_PLAYERS:
				for n in [1, 2]:
					for mode: String in ["old", "new"]:
						out.append({"rival": "chase", "tuning": "chase", "mode": mode, "course": course, "situation": situation, "player": player, "chasers": n})
	return out


## The crazy drivers (RaceBench `crazy`: a row a race). Quick: the taxi on the racers' driver with
## the average player on clear roads from the avenue (the spawn where the two meet). Full: every kind, spawn, clear roads and Busy traffic, no
## player and the average one, the old driver and the new.
func _crazy_matrix(full: bool) -> Array:
	var out: Array = []
	var spawns: Array = RaceBench.CRAZY_SPAWNS.keys()
	if not full:
		out.append({"rival": "crazy", "tuning": "crazy", "crazy": 1, "mode": "new", "spawn": "avenue", "situation": "clear", "player": "average"})
		return out
	for kind in [1, 2, 3]:
		for spawn: String in spawns:
			for situation: String in ["clear", "heavy"]:
				for player: String in RaceBench.CRAZY_PLAYERS:
					for mode: String in ["old", "new"]:
						out.append({"rival": "crazy", "tuning": "crazy", "crazy": kind, "mode": mode, "spawn": spawn, "situation": situation, "player": player})
	return out


func _spec(rival: String, tuning: String, start: String, situation: String, player: String) -> Dictionary:
	return {"rival": rival, "tuning": tuning, "start": RaceBench.STARTS[start], "start_name": start, "situation": situation, "player": player}


## Runs one race (first the clear one it is planned from, for a wall or a wreck) and prints it.
## False when its code stopped on a script error (printed above): nothing to judge.
func _race(spec: Dictionary) -> bool:
	var situation := String(spec["situation"])
	if situation == "blocked" or situation == "crash":
		var plan := spec.duplicate()
		plan["situation"] = "clear"
		plan["player"] = "none"
		plan.erase("trace")
		var ref_id := RaceBench.race_id(plan)
		if not _by_id.has(ref_id):
			# (A reference race of its own, not one of the matrix's: n -1, so a run in parts
			# does not count it twice.)
			plan["n"] = -1
			_race(plan)
		if not _by_id.has(ref_id):
			return false
		var edges := PackedInt32Array(_by_id[ref_id].get("edges", []))
		if situation == "blocked":
			spec["wall"] = _bench.plan_wall(spec, edges)
		else:
			spec["wreck"] = _bench.plan_wreck(spec, edges)
	if spec.get("tuning", "") == "chase":
		# The police chase: a row per chaser, each printed as a race.
		var all := true
		for row: Dictionary in _bench.chase(spec):
			all = _row(row, spec) and all
		return all
	if spec.get("tuning", "") == "crazy":
		return _row(_bench.crazy(spec), spec)
	if spec.get("tuning", "") == "pack":
		# The pack: a row per racer, each printed as a race.
		var ok := true
		for row: Dictionary in _bench.pack(spec):
			ok = _row(row, spec) and ok
		return ok
	return _row(_bench.race(spec), spec)


## One race's row (`race`, or a racer's of `pack`): kept and printed.
func _row(r: Dictionary, spec: Dictionary) -> bool:
	if not r.has("id"):
		return false
	r["n"] = int(spec.get("n", -1))
	_results.append(r)
	if r.has("error"):
		print("  %s: %s" % [r["id"], r["error"]])
		return true
	var ratio := ""
	if not _by_id.has(r["id"]):
		_by_id[r["id"]] = r
	var base: Dictionary = _by_id.get("%s/none" % String(r["id"]).get_slice("/via-", 0).rsplit("/", true, 1)[0], {})
	if not base.is_empty() and base["finished"] and r["finished"] and not r.has("via"):
		ratio = "x%.2f" % ((float(r["time"]) - float(r["hold_s"])) / maxf(float(base["time"]) - float(base["hold_s"]), 1.0))
	var extras := PackedStringArray()
	if float(r["hold_s"]) > 0.0:
		extras.append("waited %.0f s at the line" % r["hold_s"])
	if float(r["boxed_s"]) >= 1.0:
		extras.append("boxed in %.0f s behind the player's stopped car, no lane to pass in" % r["boxed_s"])
	if int(r.get("turned_back", 0)) > 0:
		var how := PackedStringArray()
		var back: Array = r.get("back", [])
		if 5 in back:
			how.append("a U-turn in the street")
		if 3 in back or 4 in back:
			how.append("backed out to the junction behind")
		extras.append("turned back %d times%s" % [r["turned_back"], " (%s)" % ", ".join(how) if not how.is_empty() else ""])
	if float(r.get("away_s", 0.0)) >= 1.0:
		extras.append("out of the town's cars %.0f s, paid %.1f s of the delay it expects there" % [r["away_s"], r["away_paid_s"]])
	if r.has("player_time"):
		extras.append("the player home in %.1f s" % r["player_time"])
	if int(r["overlaps"]) > 0:
		extras.append("THROUGH %d cars (%s)" % [r["overlaps"], ", ".join(PackedStringArray(r["overlap_log"]))])
	if int(r["slips"]) > 0:
		extras.append("%d slips (%d seen)" % [r["slips"], r["slips_seen"]])
	if int(r["jumps"]) > 0:
		extras.append("put elsewhere by the game %d times (%d seen)" % [r["jumps"], r["jumps_seen"]])
	if int(r["touches"]) > 0:
		extras.append("touched %d cars" % r["touches"])
	if int(r["hard_stops"]) > 0:
		extras.append("stopped dead %d times (%s)" % [r["hard_stops"], ", ".join(PackedStringArray(r["hard_log"]))])
	if float(r["lat_max"]) > RaceBench.PLAYER_GRIP:
		extras.append("sideways %.0f m/s²: %s" % [r["lat_max"], r["lat_at"]])
	if int(r["overtaken"]) > 0:
		extras.append("passed by %d town cars" % r["overtaken"])
	if r.has("wall"):
		extras.append("wall on %s (its way %d m, the best other way %d m, turning round at the wall %d m)" % [r["wall"]["street"], r["wall"]["base_m"], r["wall"]["alt_m"], r["wall"]["turn_m"]])
	if r.has("wreck"):
		extras.append("wreck on %s, knocked at %.0f s" % [r["wreck"]["street"], r.get("knock_s", -1.0)])
	if float(r.get("plan_s", 0.0)) > 0.0 and r["finished"] and r["situation"] == "clear":
		extras.append("the plan's clock %.1f s (%+.0f %%)" % [r["plan_s"], (float(r["plan_s"]) / maxf(float(r["time"]) - float(r["hold_s"]), 1.0) - 1.0) * 100.0])
	if r.get("tuning", "") == "chase":
		extras.append("gap %s m (along the roads %s) at %s s, closest %.0f m, %s, %d rams, %d times in front, the chase's script %.2f ms at most a frame, %.3f median" % [
				",".join(PackedStringArray(r["gap_m"].map(func(v): return "%.0f" % v))), ",".join(PackedStringArray(r["road_gap_m"].map(func(v): return "%.0f" % v))),
				",".join(PackedStringArray(RaceBench.CHASE_AT.map(func(v): return "%.0f" % v))), r["closest_m"],
				"escaped at %.1f s" % r["escape_s"] if float(r["escape_s"]) >= 0.0 else "no escape", r["rams"], r["ahead"], r["chase_most_ms"], r["chase_median_ms"]])
	if r.get("tuning", "") == "crazy":
		extras.append("%d cut-ins near the player, %d reds run, %d fares (%d dropped), the crazy drivers' script %.2f ms at most a frame, %.3f median" % [
				r["cut_ins"], r["reds_run"], r["fares"], r["fares_dropped"], r["crazy_most_ms"], r["crazy_median_ms"]])
	if r.has("session_most_usec"):
		extras.append("place %d · the session's work %.2f ms at most in a frame, %.1f ms at the start" % [int(r.get("place", 0)), float(r["session_most_usec"]) / 1000.0, float(r["session_start_usec"]) / 1000.0])
	if _before.has(r["id"]):
		var b: Dictionary = _before[r["id"]]
		extras.append("before: %s%.1f s, crawl %.1f s, behind %.1f s, through %d cars" % [
				"" if b["finished"] else "DNF ", float(b["time"]), float(b["crawl_longest_s"]), float(b["behind_room_longest_s"]), int(b["overlaps"])])
	print("  %-46s %s %6.1f s %-6s %3.0f km/h (top %3.0f) · crawl %5.1f s (longest %5.1f) · behind %4.1f s · stood %4.1f s · passed %d · effort x%.2f-%.2f · %s · %.0f cars, %.1f s%s" % [
			r["id"], "    " if r["finished"] else "DNF ", r["time"], ratio, r["mean_kmh"], r["top_kmh"], r["crawl_s"], r["crawl_longest_s"],
			r["behind_room_longest_s"], r["stopped_s"], r["passes"], r["pace_lo"], r["pace_hi"], " > ".join(PackedStringArray(r["streets"])),
			r["cars"], float(r["wall_ms"]) / 1000.0, "\n      " + " · ".join(extras) if not extras.is_empty() else ""])
	return true


## --merge: the races of a run made in parts (`--part` files), in the matrix's order. A reference
## race a part ran for itself (n -1) is not one of the matrix's and is left out. Returns the
## matrix's races found.
func _merge(paths: PackedStringArray) -> int:
	var all: Array = []
	for path in paths:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		if not parsed is Dictionary:
			_problems.append("cannot read %s" % path)
			continue
		all.append_array(parsed.get("races", []))
		_merged_secs += float(parsed.get("seconds", 0.0))
	all = all.filter(func(r: Dictionary) -> bool: return int(r.get("n", -1)) >= 0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["n"]) < int(b["n"]))
	_results = all
	return all.size()


## --against: an earlier run's races and marks (the file --json wrote).
func _load_before(path: String) -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not parsed is Dictionary:
		_problems.append("cannot read %s" % path)
		return
	for r: Dictionary in parsed.get("races", []):
		if not _before.has(r["id"]):
			_before[r["id"]] = r
	for m: Dictionary in parsed.get("marks", []):
		_before_marks[m["id"]] = m


## The marks recorded for `matrix` ("quick" or "full"): {mark id: "pass" | "fail" | "unsteady"}.
## None recorded is a problem, unless this run is the one that records them (`writing`).
func _recorded(matrix: String, writing: bool) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BASELINE)) if FileAccess.file_exists(BASELINE) else null
	if parsed is Dictionary and (parsed as Dictionary).get(matrix) is Dictionary:
		return parsed[matrix]
	if not writing:
		_problems.append("%s has no marks for the %s matrix (record them: tools/race_bench.sh --write)" % [BASELINE, matrix])
	return {}


## --write: this run's marks become the ones recorded for its matrix (a mark this run did not
## judge keeps its record, and so does one recorded "unsteady"; the other matrix's stay as they are).
func _record(matrix: String, marks: Array) -> void:
	var doc := {}
	if FileAccess.file_exists(BASELINE):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BASELINE))
		if parsed is Dictionary:
			doc = parsed
	var gates: Dictionary = doc[matrix] if doc.get(matrix) is Dictionary else {}
	for m: Dictionary in marks:
		var was := str(gates.get(m["id"], ""))
		if m["pass"] == null or was == "unsteady":
			continue
		if not m["pass"]:
			gates[m["id"]] = "fail"
		elif was == "pass" or not m.get("traffic", false) or (was.begins_with("once:") and was != "once:" + OS.get_name()):
			gates[m["id"]] = "pass"
		else:
			# A mark that counts races in traffic, passing here for the first time: one machine's
			# draw of the town's cars. The other machine's --write makes it a pass.
			gates[m["id"]] = "once:" + OS.get_name()
			print("check_race_bench: %s passes on %s; it is recorded as a pass when it also passes on the other machine (tools/race_bench.sh --write there)" % [m["title"], OS.get_name()])
	doc["about"] = "The race bench's pass marks as recorded (docs/design/race-ai.md, game/tools/check_race_bench.gd), for the quick matrix (verify and CI) and the full one (tools/race_bench.sh): a mark recorded pass that fails is a problem; one recorded fail that passes is a warning until it is recorded here (tools/race_bench.sh --write); one recorded once:<machine> counts races in traffic and has passed on that machine only (--write on the other machine makes it a pass; not held until then); one recorded unsteady (set by hand: it passes or fails with the draw of the town's cars, and its step is not built) is not held and --write leaves it."
	doc[matrix] = gates
	_write_json(BASELINE, doc)
	print("check_race_bench: recorded the %s matrix's marks in %s" % [matrix, BASELINE])


func _write_json(path: String, doc: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_problems.append("cannot write %s" % path)
		return
	f.store_string(JSON.stringify(doc, "\t", false) + "\n")
	f.close()
