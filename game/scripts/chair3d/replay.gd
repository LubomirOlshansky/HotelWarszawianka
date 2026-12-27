extends RefCounted
## Circle Back's incident replay (the web game's replay.js `Recorder` and main.js `replay`): during a cup the
## floor keeps 30 snapshots a second of what the view draws (riders, furniture, trays, hazards and door),
## scores the player's own events by the original's annotation table, and after the race plays back the
## best one from 5.8 s before it to 5.1 s after, slowed through the moment itself. The snapshots are poses,
## not a re-run of the race: the sim (0.3 ms a tick on a Mac) is far too slow to fast-forward on a phone.

const Race := preload("res://scripts/chair3d/race.gd")

## One snapshot every EVERY ticks (120 / 4 = 30 a second; the web game keeps 24).
const EVERY := 4
const BEFORE := 5.8
const AFTER := 5.1
## Every PRUNE snapshots the tape drops what no clip can use: only the last BEFORE s (a moment still to
## come may score) and the best clip's span stay, so a race of any length holds about 700 snapshots
## (about 1 MB with eight riders) and never more than MAX_FRAMES (audit, the next part of #1692).
const PRUNE := 150
const MAX_FRAMES := 1200
## The fields of a rider the stage and the rig read (stage.gd `draw`, rider_rig.gd `update`).
const RIDER := ["s", "x", "y", "yaw", "v", "vx", "lap", "seat", "phase", "charge", "lean", "suspension",
		"glance", "glancing", "spin", "snag", "snag_dir", "brace", "surge", "boost", "punch", "nitro_time",
		"busy", "brake", "gas", "drifting", "kick", "terminated"]
## The furniture's pose (stage.gd `_draw_props`, `_obstruction`).
const PROP := ["s", "x", "y", "yaw", "pitch", "roll", "flip"]
## replay.js `annotations`: [score, words key] by event type (the player's own events only).
const SCORE := {"flip": [94, "inc_flip"], "perfect": [76, "inc_perfect"], "snag": [53, "inc_snag"],
		"save": [69, "inc_save"], "spin": [48, "inc_spin"], "busy": [59, "inc_busy"], "caught": [89, "inc_caught"],
		"paper": [55, "inc_paper"], "jump": [44, "inc_jump"], "shortcut": [42, "inc_shortcut"], "block": [38, "inc_block"],
		"hit": [27, "inc_hit"], "pass": [36, "inc_pass"], "finish": [30, "inc_finish"], "near": [32, "inc_near"],
		"circle": [91, "inc_circle"], "fired": [121, "inc_fired"]}
## The events a replay plays again through the floor's sound (main.js `replayEvent`).
const HEARD := ["bump", "hit", "flip", "shove", "pass", "perfect", "boost", "spin", "circle", "kick", "jump", "land",
		"near", "save", "caught", "busy", "paper", "snag", "pickup", "use", "finish", "block", "warning"]

## After the rider and prop fields: time until badge expiry, signed tray item IDs (+1 to keep them nonzero),
## then visible hazards as [s, x, signed life]. Positive means active tray or flying mail.
const HAZARD_FIELDS := 3
var frames: Array[PackedFloat32Array] = []
## [time, event] for the events HEARD, every rider's.
var events: Array = []
## The best incident: {t, score, key, name}; empty until one scores.
var best := {}
var _rider_types := PackedInt32Array()
var _lost := {}


## A snapshot after a tick (floor.gd `_tick`): every EVERY ticks.
func capture(race: RefCounted) -> void:
	if race.tick % EVERY != 0:
		return
	var hazard_count := 0
	for p: Race.Hazard in race.hazards:
		hazard_count += int(p.life > 0.0)
	var f := PackedFloat32Array()
	f.resize(2 + race.riders.size() * RIDER.size() + race.props.size() * PROP.size()
			+ race.trays.size() + HAZARD_FIELDS * hazard_count)
	f[0] = race.time
	var i := 1
	if _rider_types.is_empty():
		for name: String in RIDER:
			_rider_types.append(typeof(race.riders[0].get(name)))
	for r: RefCounted in race.riders:
		for name: String in RIDER:
			f[i] = float(r.get(name))
			i += 1
	for b: RefCounted in race.props:
		for name: String in PROP:
			f[i] = float(b.get(name))
			i += 1
	f[i] = race.badge_until - race.time
	i += 1
	for p: Race.Tray in race.trays:
		f[i] = (p.item + 1) * (1 if p.active else -1)
		i += 1
	for p: Race.Hazard in race.hazards:
		if p.life > 0.0:
			f[i] = p.s
			f[i + 1] = p.x
			f[i + 2] = p.life if p.mail else -p.life
			i += HAZARD_FIELDS
	frames.append(f)
	if frames.size() % PRUNE == 0 or frames.size() > MAX_FRAMES:
		_prune(race.time)


func _prune(now: float) -> void:
	var lo := INF
	var hi := -INF
	if not best.is_empty():
		lo = float(best["t"]) - BEFORE
		hi = float(best["t"]) + AFTER
	var keep: Array[PackedFloat32Array] = []
	for f: PackedFloat32Array in frames:
		if f[0] >= now - BEFORE - .1 or (f[0] >= lo and f[0] <= hi):
			keep.append(f)
	if keep.size() > MAX_FRAMES:
		keep = keep.slice(keep.size() - MAX_FRAMES)
	frames = keep
	var heard: Array = []
	for e: Array in events:
		if float(e[0]) >= now - BEFORE - .1 or (float(e[0]) >= lo and float(e[0]) <= hi):
			heard.append(e)
	events = heard

## Consume the event on its own tick, while the rider state needed to score it is still available.
func note(e: Dictionary, race: RefCounted) -> void:
	var type := str(e.get("type", ""))
	var t := int(e["tick"]) * Race.TICK
	var slot := int(e.get("slot", -1))
	if type in HEARD and (slot == 0 or type not in ["warning", "block"]):
		events.append([t, e.duplicate()])
	if slot != 0:
		if type == "pass" and int(e.get("seat", -1)) == 0 and slot >= 0 and slot < race.riders.size():
			_lost = {"id": int(race.riders[slot].id), "t": t}  # replay.js `lost`: a rival took the player's place
		return
	if not SCORE.has(type):
		return
	var score: int = SCORE[type][0]
	var key: String = SCORE[type][1]
	var who := -1
	if type == "pass":
		who = int(e.get("other", -1))
		key = "inc_overtook"
		if bool(e.get("kick", false)):
			score = 77
			key = "inc_backwards"
		elif bool(e.get("wide", false)):
			score = 73
			key = "inc_three_abreast"
		if bool(e.get("credit", false)):
			score = 86
			key = "inc_credit"
		if not _lost.is_empty() and int(_lost["id"]) == who and t - float(_lost["t"]) <= 5.0:
			score = 112
			key = "inc_reclaimed"
	if type == "finish" and bool(e.get("kick", false)):
		score = 85
		key = "inc_backwards_line"
	if type == "busy":
		var busy := 0
		for k: RefCounted in race.riders:
			busy += 1 if k.busy else 0
		if busy > 3:
			score = 90
			key = "inc_team_at_work"
	if type == "flip" and int(e.get("id", -1)) == 9:
		score = 115
		key = "inc_slide_deck"
	if score > int(best.get("score", 0)):
		best = {"t": t, "score": score, "key": key, "who": who, "kmh": int(e.get("kmh", 0))}


## The clip's start and end in race time, or an empty clip when nothing scored or nothing was kept.
func clip() -> Vector2:
	if best.is_empty() or frames.size() < 2:
		return Vector2.ZERO
	var t: float = best["t"]
	return Vector2(maxf(frames[0][0], t - BEFORE), minf(frames[frames.size() - 1][0], t + AFTER))


## The playback's speed at race time `t`: slowed through the moment (main.js, `emphasis`), unless reduced.
func speed(t: float, reduced: bool) -> float:
	if best.is_empty() or reduced or str(best["key"]) == "inc_finish":
		return 1.0
	var off: float = t - float(best["t"])
	if off <= -.16 or off >= .49:
		return 1.0
	return .48 + .52 * minf(1.0, pow(maxf(0.0, off - .165) / .325, 4.0))


## The index of the last snapshot at or before `t`.
func index_at(t: float) -> int:
	var lo := 0
	var hi := frames.size() - 1
	while lo < hi:
		var mid := (lo + hi + 1) >> 1
		if frames[mid][0] <= t:
			lo = mid
		else:
			hi = mid - 1
	return lo


## Puts snapshot `i` on a race built with the same options. The second pose of a blend changes only
## riders, keeping doors, trays, hazards and props on the snapshot the replay clock has reached.
func apply(i: int, race: RefCounted, riders_only := false) -> void:
	var f: PackedFloat32Array = frames[clampi(i, 0, frames.size() - 1)]
	var k := 1
	for r: RefCounted in race.riders:
		for j in RIDER.size():
			var v: float = f[k]
			match _rider_types[j]:
				TYPE_BOOL:
					r.set(RIDER[j], v > .5)
				TYPE_INT:
					r.set(RIDER[j], roundi(v))
				_:
					r.set(RIDER[j], v)
			k += 1
	if riders_only:
		return
	race.time = f[0]
	for b: RefCounted in race.props:
		for name: String in PROP:
			b.set(name, f[k] > .5 if name == "flip" else f[k])
			k += 1
	race.badge_until = race.time + f[k]
	k += 1
	for p: Race.Tray in race.trays:
		var item := int(f[k])
		p.active = item > 0
		p.item = absi(item) - 1
		k += 1
	var hazards: Array = race.hazards
	var count := (f.size() - k) / HAZARD_FIELDS
	while hazards.size() < count:
		hazards.append(Race.Hazard.new())
	hazards.resize(count)
	for p: Race.Hazard in hazards:
		p.s = f[k]
		p.x = f[k + 1]
		p.mail = f[k + 2] > 0.0
		p.life = absf(f[k + 2])
		k += HAZARD_FIELDS
