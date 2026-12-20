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
const BotLines := preload("res://scripts/chair3d/bot_lines.gd")
const BotDriver := preload("res://scripts/chair3d/bot_driver.gd")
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
	_bot_lines()
	_bot_tactics()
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
				or not solo._streams.is_empty() or solo._rng != start_rng or not solo._bots.is_empty():
			_fail.append("solo race acquired Cup state or consumed a bot draw")
	_tray_streams()


func _tray_streams() -> void:
	var base := Race.new({"seed": 2008, "rules": "v2"})
	var extra := Race.new({"seed": 2008, "rules": "v2"})
	extra.time = 10.0
	extra.tick = 11
	var bot: BotDriver = extra._bots[1]
	var me := extra.player()
	var first_items := [5, 7, 2, 6, 3, 4, 0, 5]
	var last_items := [0, 7, 2, 6, 0, 5, 8, 5]
	for i in first_items.size():
		base.trays[0].active = false
		base.trays[0].respawn = Race.TICK
		base._documents(Race.TICK)
		for j in i + 1:
			extra.tick += 12
			extra.time += 2.0
			extra._bot_view.capture(extra)
			bot.drive(extra._bot_view, extra)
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


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_fail.append(message)


func _bot_lines() -> void:
	var race := Race.new({"rules": "v2"})
	var lines: RefCounted = BotLines.get_shared()
	_expect(lines.static_bytes() <= 65536, "bot line cache exceeds 64 KiB")
	var error: String = lines.validation_error()
	_expect(error.is_empty(), error)
	var boundaries := [0.0, CupRules.OPENING_END, CupRules.OPENING_PANEL, CupRules.WOOD_START, 76.0,
		109.0, CupRules.WOOD_END, CupRules.COPIER_FIRST, CupRules.COPIER_SECOND,
		CupRules.RAMP_START, CupRules.RAMP_PANEL, CupRules.RAMP_END,
		CupRules.PANTRY_S - BotLines.PANTRY_CLEAR, CupRules.PANTRY_S, CupRules.PANTRY_S + BotLines.PANTRY_CLEAR,
		CupRules.BOARD_CHOICE, CupRules.BOARD_DOOR, CupRules.BOARD_END,
		CupRules.INSPECTION_CHOICE, CupRules.INSPECTION_COAST, CupRules.INSPECTION_END, race.L]
	for lap in range(1, 4):
		for id in 3:
			for boundary: float in boundaries:
				for direction: float in [-1.0, 1.0]:
					var s := (lap - 1) * race.L + boundary
					var before: float = lines.lane(id, lap, lines.station(s - direction * .01))
					var after: float = lines.lane(id, lap, lines.station(s + direction * .01))
					_expect(absf(before - after) <= .0061, "line %d lap %d jumps at %.3f m" % [id, lap, boundary])
					_check_feature_lane(boundary, after, lap, id)
			var wood: float = lines.lane(id, lap, lines.station(86.0))
			if id == 0:
				_expect(wood < CupRules.WOOD_EDGE, "wood should be accessible between the benches")
			if lap < 3:
				var end: float = lines.lane(id, lap, lines.station(race.L - .01))
				var start: float = lines.lane(id, lap + 1, lines.station(.01))
				_expect(absf(start - end) < .0061, "lap change jumps across finish")
	var bot: BotDriver = race._bots[1]
	_expect(bot._goal(0, 1, 4.99, 1.05) > 0.0 and bot._goal(0, 1, 5.01, 1.05) < 0.0,
		"opening does not preserve grid side through 5 m")
	print("chair3d sim: bot line cache %d bytes, three laps of bidirectional feature probes" % lines.static_bytes())


func _check_feature_lane(boundary: float, x: float, lap: int, id: int) -> void:
	match boundary:
		CupRules.COPIER_FIRST:
			_expect(absf(x - CupRules.COPIER_FIRST_X) >= 1.30, "first copier intersects bot line")
		CupRules.COPIER_SECOND:
			_expect(lap == 1 or absf(x - CupRules.COPIER_SECOND_X) >= 1.30, "second copier intersects bot line")
		CupRules.RAMP_START, CupRules.RAMP_PANEL, CupRules.RAMP_END:
			_expect(id != 2 or (x >= 2.85 and absf(x - BotLines.RAMP_LANE) < .02), "ramp approach misses its panel")
		CupRules.PANTRY_S:
			_expect(absf(x - CupRules.PANTRY_X) >= BotLines.PANTRY_CLEAR - .00001, "pantry intersects bot line")
		CupRules.BOARD_DOOR, CupRules.BOARD_END:
			_expect(x >= BotLines.BOARD_RIGHT if id == 2 else x <= BotLines.BOARD_LEFT, "boardroom line crosses divider")
		CupRules.INSPECTION_COAST, CupRules.INSPECTION_END:
			_expect(lap == 1 or id != 0 or x <= BotLines.INSPECTION_OUTSIDE, "outside inspection line cuts inside")


func _traffic_fixture() -> Race:
	var race := Race.new({"rules": "v2", "seed": 2008})
	race.time = 2.0
	race.props.clear()
	for r: Race.Rider in race.riders:
		r.finish = 1.0
		r.delay = 0.0
	return race


func _place(race: Race, slot: int, s: float, x: float, v: float) -> Race.Rider:
	var r: Race.Rider = race.riders[slot]
	r.finish = 0.0
	r.s = s
	r.x = x
	r.v = v
	r.lap = maxi(1, floori(s / race.L) + 1)
	return r


func _drive(race: Race, slot: int, tick: int, time: float) -> BotDriver:
	race.tick = tick
	race.time = time
	race._bot_view.capture(race)
	var bot: BotDriver = race._bots[slot]
	bot.drive(race._bot_view, race)
	return bot


func _bot_tactics() -> void:
	var race := _traffic_fixture()
	_place(race, 1, 20.0, 0.0, 15.0)
	var front := _place(race, 0, 25.0, 0.0, 10.0)
	var blocker := _place(race, 7, 20.2, -1.45, 15.0)
	var bot := _drive(race, 1, 11, 2.0)
	_expect(bot.state == BotDriver.OVERTAKE and bot.pass_side == 1.0, "blocked left lane should pass on right")
	blocker.finish = 1.0
	front.s = 18.0
	_drive(race, 1, 23, 2.34)
	_expect(bot.state == BotDriver.OVERTAKE and bot.pass_side == 1.0, "pass switched side or exited before .55 s")
	_drive(race, 1, 35, 2.56)
	_expect(bot.state == BotDriver.CRUISE, "pass did not exit after .20 s clear and .55 s hold")

	race = _traffic_fixture()
	var me := _place(race, 1, 20.0, 0.0, 14.0)
	front = _place(race, 0, 25.0, 0.0, 14.0)
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot.state == BotDriver.CRUISE, "pass entered without a closing gap")
	me.v = 14.66
	_drive(race, 1, 23, 2.1)
	_expect(bot.state == BotDriver.OVERTAKE, "closing gap did not trigger a pass")
	front.s = 31.01
	_drive(race, 1, 24, 2.11)
	_expect(bot.state == BotDriver.CRUISE and is_equal_approx(bot._pass_after, 3.91), "escaped target should abort with cooldown")

	race = _traffic_fixture()
	me = _place(race, 1, 20.0, 0.0, 14.0)
	_place(race, 0, 25.0, 0.0, 14.0)
	me.draft_cue = .5
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot.state == BotDriver.OVERTAKE and bot.target_slot == 0, "successful tow did not authorize a pass")
	_place(race, 2, 46.0, 0.0, 15.0)
	_place(race, 3, 52.0, 0.0, 13.0)
	var other := _drive(race, 2, 22, 2.09)
	var side := bot.pass_side
	_drive(race, 1, 23, 2.1)
	_expect(other.state == BotDriver.OVERTAKE and bot.state == BotDriver.OVERTAKE and bot.pass_side == side,
		"simultaneous passes did not retain independent commitments")

	race = _traffic_fixture()
	me = _place(race, 1, race.L + 20.0, 0.0, 16.0)
	_place(race, 0, 22.0, 0.0, 12.0)
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot._front == 0 and bot._race_front == -1 and bot._attack == -1 and bot.state == BotDriver.CRUISE,
		"lapped rider must be physical traffic only")
	race = _traffic_fixture()
	me = _place(race, 1, 231.0, 1.7, 15.0)
	me.meeting = true
	_place(race, 0, 233.0, .12, 13.0)
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot._near.is_empty() and bot.line == 2 and bot.state == BotDriver.CRUISE, "split boardroom branches see each other")
	me = _place(race, 1, 210.0, 1.7, 16.0)
	me.meeting = false
	race._bot_view.capture(race)
	var pose := race._bot_view.poses[1]
	race._bot_view.time = 1.85
	_expect(not bot._board_open(race._bot_view, pose, 210.0), "door route lacked .25 s open margin")
	race._bot_view.badge_until = 3.11
	_expect(bot._board_open(race._bot_view, pose, 210.0), "badge with open margin failed to allow door route")
	race._bot_view.time = 37.81
	pose.v = 14.8
	_expect(not bot._board_open(race._bot_view, pose, 223.12), "inner line could arrive before the next opening")

	race = _traffic_fixture()
	me = _place(race, 1, 20.0, 0.0, 13.0)
	var rear := _place(race, 0, 16.0, 0.0, 14.2)
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot.state == BotDriver.DEFEND and absf(bot._defend_x - me.x) <= .65, "closing rear did not enter bounded defence")
	_place(race, 2, 20.5, 1.5, 13.0)
	rear.s = 18.5
	_drive(race, 1, 12, 2.01)
	_expect(bot.state == BotDriver.CRUISE and is_equal_approx(bot._defend_after, 5.51),
		"defence continued with an alongside rider")

	race = _traffic_fixture()
	me = _place(race, 1, 20.0, 0.0, 8.0)
	me.snag = .4
	me.snag_dir = -1.0
	bot = _drive(race, 1, 11, 2.0)
	_expect(bot.state == BotDriver.RECOVER and bot.command.steer == .62 and not bot.command.drift
		and bot.command.back == 0 and not bot.command.recover, "snag did not countersteer into recovery")
	me.snag = 0.0
	me.s += .8
	_drive(race, 1, 12, 2.01)
	me.s += 2.9
	_drive(race, 1, 54, 2.37)
	_expect(bot.state == BotDriver.CRUISE, "recovery did not exit after .35 s stable")

	race = _traffic_fixture()
	me = _place(race, 1, 20.0, 0.0, 0.0)
	bot = _drive(race, 1, 11, 2.0)
	_drive(race, 1, 23, 2.75)
	_expect(bot.state == BotDriver.RECOVER and not bot.command.recover, "stopped chair did not wait for 1.25 s")
	blocker = _place(race, 0, 20.0, 0.0, 0.0)
	_drive(race, 1, 24, 3.25)
	_expect(not bot.command.recover, "reset into occupied location")
	blocker.finish = 1.0
	_drive(race, 1, 25, 3.26)
	_expect(bot.command.recover and me.stats.recoveries == 0, "stopped chair needs one legal Recover command")
	_drive(race, 1, 26, 3.27)
	_expect(not bot.command.recover and is_equal_approx(bot._recover_after, 9.26), "Recover edge repeated within cooldown")
	_inspection_commands()
	_bot_isolation()
	print("chair3d sim: shared snapshot, tactical states and slot overrides probed")


func _inspection_commands() -> void:
	var race := _traffic_fixture()
	var r := _place(race, 1, race.L + CupRules.INSPECTION_CHOICE, -2.8, 14.0)
	var bot: BotDriver = race._bots[1]
	bot.line = 0
	_drive(race, 1, 11, 2.0)
	r.s = race.L + CupRules.INSPECTION_COAST + .01
	_drive(race, 1, 12, 2.01)
	_expect(bot._outside and bot.command.gas, "committed outside route should keep the gas")
	r.x = -2.5
	_drive(race, 1, 13, 2.02)
	r.x = -2.8
	r.s = race.L + CupRules.INSPECTION_END - .01
	_drive(race, 1, 14, 2.03)
	_expect(not bot.command.gas and not bot.command.drift and bot.command.back == 0 and not bot.command.brake,
		"inspection fallback should coast through the exit")
	r.s += .02
	_drive(race, 1, 15, 2.04)
	_expect(bot.command.gas, "inspection coasting continued after the exit")


func _script_state(objects: Array) -> Array:
	var values := []
	for obj: RefCounted in objects:
		for prop: Dictionary in obj.get_property_list():
			if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var value: Variant = obj.get(prop.name)
				values.append(value.duplicate(true) if value is Dictionary or value is Array else value)
	return values


func _bot_isolation() -> void:
	var race := _traffic_fixture()
	var me := _place(race, 1, 20.0, 0.0, 14.0)
	_place(race, 0, 25.0, 0.0, 10.0)
	_place(race, 2, 35.0, 0.0, 14.0)
	var others := race.riders + race.props + race.trays + [race._bots[2], race._bots[2].command]
	var before := _script_state(others)
	var cmd: Race.Cmd = race._bots[1].command
	var streams := race._streams.duplicate()
	var bot := _drive(race, 1, 11, 2.0)
	_expect(before == _script_state(others) and race.events.is_empty() and bot.command == cmd,
		"controller changed shared state or replaced its command")
	streams[1] = CupRules.advance(CupRules.advance(streams[1]))
	_expect(streams == race._streams, "controller used a different slot's stream")
	var before_bot := _script_state([bot, cmd])
	var old_s := me.s
	var driver := Race.Cmd.new()
	driver.brake = true
	var human := Race.Cmd.new()
	human.gas = true
	race.tick = 9
	race.step(Race.TICK, human, [null, driver])
	_expect(me.brake and _script_state([bot, cmd]) == before_bot, "by_slot did not bypass the selected bot")
	_expect(race._bot_view.poses[1].s == old_s and me.s > old_s and race._bots[2].command.gas and race.player().gas,
		"by_slot bypassed a different bot or exposed a mid-tick pose")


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
