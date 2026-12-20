extends SceneTree
## Circle Back's pack on lap two (padel retrospective P2, P18; the traces README "How close was the pack"):
## 16 seeds (2001-2016) × Standard and Two challengers × three driving policies (fast, drift, ordinary),
## Denis on Mesh task with Factory casters. For every post-step sample on lap two: the smallest gap in
## race progress to any other chair, alone when over 8 m. Compared row by row with the original's
## tools/fixtures/chair3d/paired-cups.csv (rank, finish, lap-two samples alone), and summarised with
## the gaps, the longest alone stretch, bumps, passes and time leading, so a later "challenge" pack can
## be judged on the same numbers. Measures race progress only, not what a person sees (README).
##
##   godot --headless --path game --script res://tools/check_chair3d_pack.gd -- --nosave [--policy=P] [--seeds=N] [--rules=challenge]
## Single races are compared too, but only reported: the platform libm and V8 round sin, cos, exp and
## atan2 differently in the last bit for 4 to 18 % of arguments, and a contact-rich race amplifies one
## bit into a different order late on lap three (retrospective P20; 90 of 96 races are identical). Ghosts
## are 24 Hz samples, never replayed inputs, so this does not reach players. The guard is the pack
## itself: alone share, finish and rank per policy and rules within a small margin of the original.
## Prints `chair3d pack: OK` and exits 0, or the groups that differ and exits 1.

## Allowed difference of a group's mean from the original: alone share (points), finish (s), rank.
const MARGIN := {"alone": 2.0, "finish": 0.3, "rank": 0.25}

const Stage := preload("res://scripts/chair3d/stage.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const POLICIES := {"rc": "fast", "drift": "drift", "ordinary": "ordinary"}

var _fail: Array[String] = []


func _init() -> void:
	_art_budget()
	var only := ""
	var seeds := 16
	var rules := "standard"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--policy="):
			only = a.trim_prefix("--policy=")
		elif a.begins_with("--seeds="):
			seeds = int(a.trim_prefix("--seeds="))
		elif a.begins_with("--rules="):
			rules = a.trim_prefix("--rules=")
	var path := ProjectSettings.globalize_path("res://").path_join("../tools/fixtures/chair3d/paired-cups.csv").simplify_path()
	var ref := {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_fail.append("fixture missing: tools/fixtures/chair3d/paired-cups.csv")
	else:
		var head := f.get_csv_line()
		while not f.eof_reached():
			var line := f.get_csv_line()
			if line.size() < head.size():
				continue
			var row := {}
			for i in head.size():
				row[head[i]] = line[i]
			ref["%s/%s/%s" % [row["policy"], row["seed"], row["duel"]]] = row
	var summary := {}
	var diverged := 0
	for name: String in POLICIES:
		if only != "" and name != only:
			continue
		for duel in [0, 1]:
			var rows: Array = []
			for seed in range(2001, 2001 + seeds):
				var m := run(name, seed, duel == 1, rules)
				rows.append(m)
				var key := "%s/%d/%d" % [name, seed, duel]
				if rules == "standard" and ref.has(key):
					var want: Dictionary = ref[key]
					if int(want["rank"]) != m["rank"] or absf(float(want["finish_s"]) - m["finish"]) > 1e-3 \
							or int(want["lap2_alone_samples"]) != m["alone"] or int(want["lap2_samples"]) != m["samples"]:
						diverged += 1
						print("chair3d pack: note %s diverges: rank %d/%s finish %.5f/%s alone %d/%s of %d/%s" % [key, m["rank"], want["rank"],
							m["finish"], want["finish_s"], m["alone"], want["lap2_alone_samples"], m["samples"], want["lap2_samples"]])
			if rules == "standard":
				_compare(name, duel, rows, ref, seeds)
			summary["%s/%d" % [name, duel]] = rows
			_print_summary(name, duel, rows)
	if rules == "standard":
		print("chair3d pack: %d single races differ from the original after lap two (information)" % diverged)
	if _fail.is_empty():
		print("chair3d pack: OK")
		quit(0)
	else:
		for x in _fail:
			print("chair3d pack: FAIL ", x)
		quit(1)


func _art_budget() -> void:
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
	print("chair3d pack: art %.2f MiB, props %d surfaces/%d triangles, skyline %d/%d full and %d/%d Low" %
		[bytes / 1048576.0, total.x, total.y, full.x, full.y, low.x, low.y])


static func _surface_counts(mesh: ArrayMesh) -> Vector2i:
	var triangles := 0
	for i in mesh.get_surface_count():
		var indices := mesh.surface_get_array_index_len(i)
		triangles += (indices if indices > 0 else mesh.surface_get_array_len(i)) / 3
	return Vector2i(mesh.get_surface_count(), triangles)


## One Cup with the player driven by `policy_name`; lap-two measurements.
static func run(policy_name: String, seed: int, duel: bool, rules := "standard") -> Dictionary:
	var race: RefCounted = Race.new({"id": 8, "chair": 0, "kit": 0, "seed": seed, "duel": duel, "rules": rules})
	var pilot: RefCounted = Pilots.new(POLICIES[policy_name])
	var me: RefCounted = race.player()
	var samples := 0
	var alone := 0
	var run_alone := 0
	var longest := 0
	var gaps: Array = []
	var near := 0
	var bumps := 0
	var passes := 0
	var leading := 0
	var tick := 0
	while not race.done and tick < 120 * 165:
		race.step(Race.TICK, pilot.command(race, tick))
		tick += 1
		for e: Dictionary in race.events:
			if e["slot"] == 0 and me.lap == 2:
				if e["type"] == "bump" and int(e["other"]) >= 0:
					bumps += 1
				elif e["type"] == "pass":
					passes += 1
		race.events.clear()
		if me.lap == 2 and me.finish <= 0.0:
			samples += 1
			var best := INF
			for o: RefCounted in race.riders:
				if o != me:
					best = minf(best, absf(o.s - me.s))
			gaps.append(best)
			if best > 8.0:
				alone += 1
				run_alone += 1
				longest = maxi(longest, run_alone)
			else:
				run_alone = 0
				near += 1
			if me.rank == 1:
				leading += 1
	gaps.sort()
	return {"rank": me.rank, "finish": me.finish, "samples": samples, "alone": alone, "longest": longest / 120.0,
		"median_gap": gaps[gaps.size() / 2] if not gaps.is_empty() else 0.0, "p90_gap": gaps[int(gaps.size() * .9)] if not gaps.is_empty() else 0.0,
		"near_s": near / 120.0, "bumps": bumps, "passes": passes, "leading": 100.0 * leading / maxf(1.0, samples)}


## The group's means against the same seeds in the original's CSV.
func _compare(name: String, duel: int, rows: Array, ref: Dictionary, seeds: int) -> void:
	var want := {"alone": 0.0, "finish": 0.0, "rank": 0.0}
	var got := {"alone": 0.0, "finish": 0.0, "rank": 0.0}
	for i in seeds:
		var w: Dictionary = ref.get("%s/%d/%d" % [name, 2001 + i, duel], {})
		if w.is_empty():
			_fail.append("%s/%d/%d missing from the fixture" % [name, 2001 + i, duel])
			return
		var m: Dictionary = rows[i]
		want["alone"] += 100.0 * float(w["lap2_alone_samples"]) / maxf(1.0, float(w["lap2_samples"])) / seeds
		want["finish"] += float(w["finish_s"]) / seeds
		want["rank"] += float(w["rank"]) / seeds
		got["alone"] += 100.0 * m["alone"] / maxf(1.0, m["samples"]) / seeds
		got["finish"] += m["finish"] / seeds
		got["rank"] += float(m["rank"]) / seeds
	for k: String in MARGIN:
		if absf(got[k] - want[k]) > MARGIN[k]:
			_fail.append("%s duel %d: mean %s %.3f, original %.3f" % [name, duel, k, got[k], want[k]])


static func _mean(rows: Array, key: String) -> float:
	var t := 0.0
	for r: Dictionary in rows:
		t += float(r[key])
	return t / maxf(1.0, rows.size())


func _print_summary(name: String, duel: int, rows: Array) -> void:
	var pct: Array = []
	for r: Dictionary in rows:
		pct.append(100.0 * r["alone"] / maxf(1.0, r["samples"]))
	pct.sort()
	var mean_pct := 0.0
	for p: float in pct:
		mean_pct += p
	mean_pct /= maxf(1.0, pct.size())
	print("chair3d pack: %-8s duel %d  alone mean %5.1f%% median %5.1f%%  longest alone %5.2f s  near %5.2f s  median gap %5.1f m  p90 gap %5.1f m  bumps %.2f  passes %.2f  leading %5.1f%%  finish %.2f s  rank %.2f" % [
		name, duel, mean_pct, pct[pct.size() / 2] if pct.size() % 2 == 1 else (pct[pct.size() / 2 - 1] + pct[pct.size() / 2]) / 2.0,
		_mean(rows, "longest"), _mean(rows, "near_s"), _mean(rows, "median_gap"), _mean(rows, "p90_gap"), _mean(rows, "bumps"),
		_mean(rows, "passes"), _mean(rows, "leading"), _mean(rows, "finish"), _mean(rows, "rank")])
