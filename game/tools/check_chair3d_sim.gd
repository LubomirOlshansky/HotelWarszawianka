extends SceneTree
## Circle Back's race against the original's recordings (docs/qa/chair3d/padel-retro.md P1, P3, P19).
## Free simulation: each case starts at tick 0 from the manifest's setup and applies only the saved
## commands; the expected states are read only to compare, never fed back. Reports, per case, the first
## divergent tick (position over 5 cm or speed over 0.1 m/s), the first event that differs, and the
## finish. The short probes must match exactly (event ticks within one tick); the eight-rider cups are
## reported, not gated, because one contact that lands a tick apart compounds (the traces' README).
##
## Fixtures: the compact file tools/fixtures/chair3d/probes.json (committed, outside res:// so it never
## ships) always runs; a missing fixture is a failure, not a skip (P19). The full traces (`--traces=DIR`,
## the unpacked Goldmen-Snacks-Reference-Traces folder, never committed) add the long cases.
##
##   godot --headless --path game --script res://tools/check_chair3d_sim.gd -- --nosave [--traces=DIR] [--case=NAME]
## Prints `chair3d sim: OK` and exits 0, or the failures and exits 1.

const Race := preload("res://scripts/chair3d/race.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const PROBES := ["launch-brake", "nitro-tap", "nitro-hold", "kick-early", "kick-good", "pad-centre", "pad-miss"]
const POS_TOL := 0.05
const SPEED_TOL := 0.1

var _fail: Array[String] = []


func _init() -> void:
	var dir := ""
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--traces="):
			dir = a.trim_prefix("--traces=")
		elif a.begins_with("--case="):
			only = a.trim_prefix("--case=")
	var fixture := ProjectSettings.globalize_path("res://").path_join("../tools/fixtures/chair3d/probes.json").simplify_path()
	var cases: Array = []
	if FileAccess.file_exists(fixture):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(fixture))
		if data is Dictionary:
			for c: Dictionary in data["cases"]:
				if only == "" or c["id"] == only:
					cases.append(c)
	elif dir == "":
		_fail.append("fixture missing: tools/fixtures/chair3d/probes.json")
	if dir != "":
		cases = _from_traces(dir, only)
	for c: Dictionary in cases:
		_run_case(c)
	_spec_probes()
	_documents_probe()
	_cup_streams()
	if _fail.is_empty():
		print("chair3d sim: OK")
		quit(0)
	else:
		for f in _fail:
			print("chair3d sim: FAIL ", f)
		quit(1)


func _cup_streams() -> void:
	# Seed, stream index, warmed state, then the first two draws as uint32s.
	for vector: Array in [
		[0, 1, 350025589, 2158830160, 448106863],
		[2008, 7, 3831704147, 2054171542, 1730473469],
		[2008, 8, 1313263252, 2563401955, 3802904806],
		[2008, 37, 1292921329, 151214748, 3773871435],
		[2008, 38, 3069447730, 660445161, 1551335476],
		[0xffffffff, 45, 1048791824, 227681071, 2524346050],
	]:
		var state := CupRules.stream_state(vector[0], vector[1])
		for i in range(2, vector.size()):
			if state != vector[i]:
				_fail.append("stream vector %d/%d at index %d" % [vector[0], vector[1], i])
			state = CupRules.advance(state)
	var ref := Race.new({"id": 8, "seed": 2008, "duel": true})
	for level: String in CupRules.LEVELS:
		var race := Race.new({"id": 8, "seed": 2008, "duel": true, "rules": "v2", "level": level})
		if race.cup_config.level != level or race.candidates != ref.candidates:
			_fail.append("Cup setup changed for " + level)
		for slot in ref.riders.size():
			var r: Race.Rider = race.riders[slot]
			var want: Race.Rider = ref.riders[slot]
			if [r.id, r.chair, r.delay, r.s, r.x] != [want.id, want.chair, want.delay, want.s, want.x]:
				_fail.append("roster or grid changed for %s slot %d" % [level, slot])
		for i in ref.trays.size():
			if race.trays[i].item != ref.trays[i].item:
				_fail.append("initial tray %d changed for %s" % [i, level])
	for opts: Dictionary in [{"trial": true}, {"trial": true, "appeal": true}, {"trial": true, "cupHandling": true}]:
		opts["rules"] = "v2"
		var solo := Race.new(opts)
		var start_rng := solo._rng
		solo.step(Race.TICK, null, [null])
		if not solo.cup_config.is_empty() or solo.riders.size() != 1 or not solo.trays.is_empty() \
				or not solo._streams.is_empty() or solo._rng != start_rng:
			_fail.append("solo race acquired Cup state or consumed a bot draw")
	_tray_streams()


func _tray_streams() -> void:
	var base := Race.new({"seed": 2008, "rules": "v2"})
	var extra := Race.new({"seed": 2008, "rules": "v2"})
	extra.time = 10.0
	var bot: Race.Rider = extra.riders[1]
	var me := extra.player()
	var first_items := [5, 7, 2, 6, 3, 4, 0, 5]
	var last_items := [0, 7, 2, 6, 0, 5, 8, 5]
	for i in first_items.size():
		base.trays[0].active = false
		base.trays[0].respawn = Race.TICK
		base._documents(Race.TICK)
		for j in i + 1:
			bot.decision = 0.0
			extra._bot_v2(bot)
		var last: Race.Tray = extra.trays.back()
		me.s = last.s
		me.x = last.x
		me.item = -1
		extra._trays(me, Race.TICK)
		var wait := .55 + float(CupRules.advance(CupRules.stream_state(2008, 38))) / CupRules.UINT32_SIZE * .68
		if last.active or (i == 0 and me.item_wait != wait):
			_fail.append("pickup wait did not use slot 0's stream")
		extra._documents(1.25)
		extra.trays[0].active = false
		extra.trays[0].respawn = Race.TICK
		extra._documents(Race.TICK)
		if base.trays[0].item != first_items[i] or extra.trays[0].item != first_items[i] or last.item != last_items[i]:
			_fail.append("tray respawn %d changed after extra decisions or a different tray pickup" % (i + 1))
	if base._streams[1] == extra._streams[1] or base._streams[2] != extra._streams[2]:
		_fail.append("slot 1 bot did not consume its own decision stream")


## Cases from the unpacked reference folder: manifest + inputs/state/events CSVs.
func _from_traces(dir: String, only: String) -> Array:
	var out: Array = []
	var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("manifest.json")))
	if not m is Dictionary:
		_fail.append("no manifest in " + dir)
		return out
	for sc: Dictionary in m["scenarios"]:
		if only != "" and sc["id"] != only:
			continue
		var base := dir.path_join(sc["id"])
		var c := {"id": sc["id"], "options": sc["options"], "initial": sc.get("initial", {}),
			"result": sc["result"], "inputs": _csv(base.path_join("inputs.csv")), "field": _csv(base.path_join("field.csv")),
			"states": _csv(base.path_join("state.csv")), "events": _csv(base.path_join("events.csv"))}
		out.append(c)
	return out


func _csv(path: String) -> Array:
	var rows: Array = []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return rows
	var head := f.get_csv_line()
	while not f.eof_reached():
		var line := f.get_csv_line()
		if line.size() < head.size():
			continue
		var row := {}
		for i in head.size():
			row[head[i]] = line[i]
		rows.append(row)
	return rows


func _cmd(row: Dictionary) -> Race.Cmd:
	var c := Race.Cmd.new()
	c.steer = float(row["steer_q127"]) / 127.0
	c.gas = row["gas"] == "1"
	c.brake = row["brake"] == "1"
	c.drift = row["drift"] == "1"
	c.back = 1 if row["back"] == "1" else 0
	c.item = row["item"] == "1"
	c.recover = row["recover"] == "1"
	c.nitro = row["nitro"] == "1"
	c.sustain = row["sustain"] == "1"
	return c


func _race_for(c: Dictionary) -> RefCounted:
	var race: RefCounted = Race.new(c["options"])
	var me: RefCounted = race.player()
	var init: Dictionary = c["initial"]
	for key in init:
		match key:
			"s": me.s = float(init[key])
			"x": me.x = float(init[key])
			"v": me.v = float(init[key])
			"nitro": me.nitro = float(init[key])
			"cp": me.cp = int(init[key])
	return race


func _run_case(c: Dictionary) -> void:
	var race: RefCounted = _race_for(c)
	var me: RefCounted = race.player()
	var inputs: Array = c["inputs"]
	var states: Array = c["states"]
	var expected: Array = c["events"]
	var probe: bool = c["id"] in PROBES
	var first_div := -1
	var div_note := ""
	var worst_pos := 0.0
	var worst_v := 0.0
	var mine: Array = []
	var by_tick := {}
	for st: Dictionary in states:
		by_tick[int(st["tick"])] = st
	var field := {}
	for fr: Dictionary in c.get("field", []):
		var key := int(fr["tick"])
		if not field.has(key):
			field[key] = []
		field[key].append(fr)
	var field_div := -1
	var t0: Variant = by_tick.get(0)
	if t0 != null and (absf(float(t0["s"]) - me.s) > 1e-6 or absf(float(t0["x"]) - me.x) > 1e-6):
		_fail.append("%s: tick 0 differs" % c["id"])
	for row: Dictionary in inputs:
		var tick := int(row["tick"])
		race.step(Race.TICK, _cmd(row))
		for e: Dictionary in race.events:
			if e["slot"] == 0 and e["type"] != "step" and e["type"] != "nitroGain":  # nitroGain: the later edition's HUD event
				mine.append(e)
		race.events.clear()
		if field_div < 0 and field.has(tick):
			for fr: Dictionary in field[tick]:
				var o: RefCounted = race.riders[int(fr["slot"])]
				if o.id != int(fr["id"]) or absf(o.s - float(fr["s"])) > POS_TOL or absf(o.x - float(fr["x"])) > POS_TOL or absf(o.v - float(fr["v"])) > SPEED_TOL:
					field_div = tick
					break
		var st: Variant = by_tick.get(tick)
		if st == null:
			continue
		var dp := maxf(absf(float(st["s"]) - me.s), absf(float(st["x"]) - me.x))
		var dv := absf(float(st["v"]) - me.v)
		if first_div < 0 and (dp > POS_TOL or dv > SPEED_TOL):
			first_div = tick
			div_note = "s %.4f/%.4f x %.4f/%.4f v %.4f/%.4f" % [me.s, float(st["s"]), me.x, float(st["x"]), me.v, float(st["v"])]
		if first_div < 0:
			worst_pos = maxf(worst_pos, dp)
			worst_v = maxf(worst_v, dv)
		if race.done and race.complete:
			break
	# events in order, by kind and tick
	var first_event := ""
	var n := mini(mine.size(), expected.size())
	for i in n:
		var a: Dictionary = mine[i]
		var b: Dictionary = expected[i]
		if a["type"] != b["event"] or absi(int(a["tick"]) - int(b["tick"])) > 1:
			first_event = "#%d mine %s@%d ref %s@%s" % [i, a["type"], a["tick"], b["event"], b["tick"]]
			break
	if first_event == "" and mine.size() != expected.size():
		first_event = "count mine %d ref %d" % [mine.size(), expected.size()]
	var fin: float = me.finish
	var ref_fin: Variant = c["result"].get("finishSeconds")
	print("chair3d sim: %-16s ticks %5d  first divergence %s  field %s  worst before %.6f m %.6f m/s  events %s  finish %.6f / %s" % [
		c["id"], inputs.size(), str(first_div) + (" (" + div_note + ")" if first_div >= 0 else ""), str(field_div), worst_pos, worst_v,
		"match" if first_event == "" else first_event, fin, str(ref_fin)])
	if probe and (first_div >= 0 or first_event != ""):
		_fail.append("%s: probe diverged (%s / %s)" % [c["id"], first_div, first_event])


## The supplied probes' stated outcomes, independent of the CSVs (traces README "First checks"), driven
## by hand-written commands: a held nitro takes its second charge on tick 41, a kick released in its window
## earns Full Circle on tick 85 and an early one does not, the right start panel credits a centre run
## once and a run past its edge never.
func _spec_probes() -> void:
	var setup := {"id": 0, "chair": 0, "kit": 0, "seed": 2008, "trial": true}
	# nitro: tap (1 tick) vs hold (whole run)
	for hold in [false, true]:
		var race: RefCounted = _probe_race(setup, 15.0, 0.0, 16.0)
		var second := -1
		var used := 0
		for t in range(1, 261):
			var c := Race.Cmd.new()
			c.gas = true
			c.back = 0
			c.nitro = t == 1
			c.sustain = hold or t == 1
			race.step(Race.TICK, c)
			for e: Dictionary in race.events:
				if e["type"] == "boost" and e["cause"] in ["nitro", "double"]:
					used += 1
					if e["cause"] == "double":
						second = e["tick"]
			race.events.clear()
		if hold and (second != 41 or used != 2):
			_fail.append("nitro hold: second charge on tick %d, %d charges (want 41, 2)" % [second, used])
		if not hold and used != 1:
			_fail.append("nitro tap spent %d charges (want 1)" % used)
	# kick: release after 0.3 s (early) and after 0.7 s (in the window)
	for good in [false, true]:
		var race: RefCounted = _probe_race(setup, 15.0, 0.0, 16.0)
		var circle := -1
		var release := 84 if good else 36
		for t in range(1, 151):
			var c := Race.Cmd.new()
			c.gas = true
			c.back = 1 if t < release + 1 and t > 0 else 0
			race.step(Race.TICK, c)
			for e: Dictionary in race.events:
				if e["type"] == "circle":
					circle = e["tick"]
			race.events.clear()
		if good and circle != 85:
			_fail.append("good kick: Full Circle on tick %d (want 85)" % circle)
		if not good and circle >= 0:
			_fail.append("early kick earned Full Circle on tick %d" % circle)
	# panel: the right opening of the start pair, centre and just outside
	for lane in [1.05, 2.17, 1.05 + 1.05 + 0.02]:
		var race: RefCounted = _probe_race(setup, 9.0, lane, 19.0)
		var hits := 0
		for t in range(1, 61):
			var c := Race.Cmd.new()
			c.gas = true
			c.back = 0
			race.step(Race.TICK, c)
			for e: Dictionary in race.events:
				if e["type"] == "approved":
					hits += 1
					if e["gain"] > 24:
						_fail.append("panel gave %d hundredths" % e["gain"])
			race.events.clear()
		var want := 1 if lane == 1.05 else 0
		if hits != want:
			_fail.append("panel at lane %.2f credited %d times (want %d)" % [lane, hits, want])


func _probe_race(setup: Dictionary, s: float, x: float, v: float) -> RefCounted:
	var race: RefCounted = Race.new(setup)
	var me: RefCounted = race.player()
	me.s = s
	me.x = x
	me.v = v
	me.cp = 1
	me.nitro = 2.0
	return race


## Check the live document transitions consumed by the stage and incident tape.
func _documents_probe() -> void:
	var race := Race.new()
	var me: Race.Rider = race.player()
	var tray: Race.Tray = race.trays[0]
	var cmds: Array[Race.Cmd] = []
	for r: Race.Rider in race.riders:
		cmds.append(Race.Cmd.new())
	me.s = tray.s
	me.x = tray.x
	var item := tray.item
	race.step(Race.TICK, null, cmds)
	if tray.active or me.item != item or not is_equal_approx(tray.respawn, 1.25):
		_fail.append("Cup tray did not disappear for 1.25 seconds on pickup")
	me.s = 0.0
	for tick in 149:
		race.step(Race.TICK, null, cmds)
	if tray.active:
		_fail.append("Cup tray respawned before its 1.25 second timer")
	race.step(Race.TICK, null, cmds)
	# Accumulating the timer can leave a sub-tick positive remainder after 150 subtractions.
	if not tray.active and tray.respawn < 1e-9:
		race.step(Race.TICK, null, cmds)
	if not tray.active:
		_fail.append("Cup tray missed its 1.25 second respawn")
	for i in range(1, race.riders.size()):
		race.riders[i].s = 60.0 + i * 3.0
	var mail := Race.Hazard.new()
	mail.s = .02
	mail.x = 1.6
	mail.life = 2.0 * Race.TICK
	mail.owner = me.id
	var wet := Race.Hazard.new()
	wet.mail = false
	wet.s = 200.0
	wet.x = 0.0
	wet.life = .1
	wet.owner = -1
	race.hazards.assign([mail, wet])
	me.s = wet.s
	me.x = wet.x
	me.y = .5
	race.step(Race.TICK, null, cmds)
	if race.hazards.size() != 2 or not is_equal_approx(mail.s, race.L + .02 - 7.0 * Race.TICK) or me.wet > 0.0:
		_fail.append("Reply All failed to wrap or Wet Floor hit a rider above 0.4 metres")
	me.y = 0.0
	race.step(Race.TICK, null, cmds)
	if race.hazards.size() != 1 or race.hazards[0] != wet or me.wet <= 0.0:
		_fail.append("Reply All failed to expire or Wet Floor missed a rider at floor level")
