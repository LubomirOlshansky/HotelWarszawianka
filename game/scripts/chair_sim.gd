extends RefCounted
## Open Space Grand Prix, the office-chair race on floor 45 of the Spire (docs/design/chair-race.md as
## changed by the critique of 2026-11-30; PR 1, the grey box): the pure rules. A deterministic 60 Hz
## sim, seeded, no nodes, no engine time; chair_match.gd draws it and feeds the thumbs in (the sim/view
## split of pong_sim.gd and decks_sim.gd).
##
## Units: metres and seconds on the track's floor plate (u drawn left to right, v top to bottom). A
## track of chair_race.json "tracks" is a path of straights and arcs, sampled every ~0.25 m (`cx`, the
## left-hand normals `nx` that point to the inside of this clockwise loop, half-widths `hwx`, signed
## curvature `kx`); sample 0 is the start line. The walls are the centre line offset by the half-width
## each side, the whole collision set: a chair's circle is held inside them (`_walls`).
##
## Two feels (critique item 3), the same input: `kick` (the default: the seat swivels freely, the travel
## follows the nose with a lag, a slide scrubs speed, a kick pushes along the nose, a tap as the stride
## ends is IN TIME and stronger, a held thumb kicks by itself a bit weaker) and `roll` (the spec's own:
## a turning circle that widens with speed, KICK held on the COFFEE bar). Every chair shares every number;
## a bot is five skill numbers (`corner`, `line`, `rhythm`, `react`, `mistake`), the league moves them,
## never a speed. Nothing reads the gap to the player (decisions.md: no rubber band).
##
## Chairs 0..n-1; chair 0 is the player's (the last grid slot), the bots in a seeded grid order. A chair
## with a brain (a bot's row, a script of "scripts" on chair 0 for shots, runs and checks) drives itself
## through the same `steer` and `kick` a thumb gives; chair 0 without one reads `in_steer[0]` (-1..1)
## and `in_kick[0]` (held), set by the view before each `tick()`. With the player's chair driven, the
## race ends at its finish and the rest are placed by distance (critique item 10).
##
## Output: `events` (Array of {"name": ..., more}), drained by the view: count, go, start (grade),
## kick, rhythm, pad, lap, last_lap, finish, wall, spin, shove, over. `stats` counts them by name.
##
## Cost: six chairs a tick, each located on the line by a hill-climb of a sample or two, held to its two
## walls there and tested against the other five; nothing allocated in a tick but the events.

const HZ := 60
const DT := 1.0 / 60.0
const DATA := "res://data/chair_race.json"
## Resample step of the centre line (m).
const STEP := 0.25
## The bots read the tightest radius this far ahead (m), and a bend under BEND_R this close starts one.
const AHEAD_M := 12.0
const BEND_M := 5.0
const BEND_R := 6.0
const FEELS := ["kick", "roll"]
const TRACKS := ["tour", "oval"]
const LEAGUES := ["gentle", "staz", "etat", "zarzad"]
const START_NONE := "none"
## A brain's steer per radian off its aim (the kick feel; the roll feel 3).
static var STEER_GAIN := 1.5

const GRID := 0
const RACE := 1
const DONE := 2

## Common numbers (chair_race.json "tune") and each feel's ("feels").
const TUNABLES := ["radius", "wall_keep", "wall_bounce", "hit_v", "hit_lock", "scrape", "spin_normal", "spin_s",
		"spin_keep", "spin_immune", "chair_bounce", "chair_keep", "count_step", "count_rematch", "perfect_window",
		"perfect_boost", "good_window", "good_boost", "boost_fade", "early_spin", "pad_boost", "pad_s",
		"finish_grace", "race_cap",
		"swivel", "grip", "scrub", "kick_dv", "stride", "rhythm_window", "rhythm_gain", "hold_every", "hold_gain",
		"roll", "top", "drag", "bend_acc",
		"accel_roll", "accel_kick", "coast", "turn", "coffee_drain", "coffee_refill", "coffee_lock"]

## chair_race.json and the built tracks, once a run.
static var _table: Dictionary = {}
static var _tracks: Dictionary = {}

# --- the track (shared arrays of `_tracks[id]`) ---
var track_id := "tour"
var cx := PackedVector2Array()
var nx := PackedVector2Array()
var hwx := PackedFloat64Array()
var kx := PackedFloat64Array()
var rmin_ahead := PackedFloat64Array()
var bend_ahead := PackedByteArray()
var count := 0
var ds := STEP
var length := 0.0
var laps := 3
## Pads: [s0, s1, lat, half-width] each.
var pads: Array = []

# --- tuning (data; see chair_race.json) ---
var feel := "kick"
var league := "etat"
var radius := 0.38
var wall_keep := 0.6
var wall_bounce := 0.3
var hit_v := 1.0
var hit_lock := 0.3
var scrape := 6.0
var spin_normal := 4.0
var spin_s := 0.6
var spin_keep := 0.5
var spin_immune := 1.0
var chair_bounce := 0.5
var chair_keep := 0.9
var count_step := 0.8
var count_rematch := 0.5
var perfect_window := 0.10
var perfect_boost := 3.0
var good_window := 0.20
var good_boost := 1.5
var boost_fade := 1.2
var early_spin := 0.3
var pad_boost := 2.5
var pad_s := 0.8
var finish_grace := 15.0
var race_cap := 120.0
var swivel := 270.0
var grip := 3.0
var scrub := 4.0
var kick_dv := 2.2
var stride := 0.45
var rhythm_window := 0.08
var rhythm_gain := 1.2
var hold_every := 0.52
var hold_gain := 0.8
var roll := 4.5
var top := 9.0
var drag := 1.3
var bend_acc := 16.0
var accel_roll := 5.0
var accel_kick := 9.0
var coast := 3.0
var turn := 150.0
var coffee_drain := 0.25
var coffee_refill := 0.08
var coffee_lock := 0.25

# --- input (set by the view before each tick) ---
var in_steer := PackedFloat64Array()
var in_kick: Array[bool] = []
var in_item: Array[bool] = []

# --- state ---
var rng := RandomNumberGenerator.new()
var seed_used := 0
var n := 6
var phase := GRID
## Chair 0 stands on the grid out of the race (the bots alone).
var parked := false
## The race runs on after the player's finish until everyone is in (the checks).
var to_end := false
var ticks := 0
## The race clock: seconds since GO (negative on the grid).
var race_t := 0.0
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var head := PackedFloat64Array()
var spd := PackedFloat64Array()
## The roll feel's COFFEE bar (0..1); `dry` while an empty bar refills to coffee_lock.
var coffee := PackedFloat64Array()
var dry: Array[bool] = []
## Sample index, metres along the track since the line (negative on the grid), lateral offset (m).
var idx := PackedInt32Array()
var dist := PackedFloat64Array()
var lat := PackedFloat64Array()
var spin_t := PackedFloat64Array()
var immune_t := PackedFloat64Array()
var stall_t := PackedFloat64Array()
var lock_t := PackedFloat64Array()
## The extra speed of a start or a pad, and its fade (m/s a second).
var boost_v := PackedFloat64Array()
var boost_fall := PackedFloat64Array()
## Since the last kick (s), the stride clock.
var stride_t := PackedFloat64Array()
var laps_done := PackedInt32Array()
var lap_start := PackedFloat64Array()
var best_lap := PackedFloat64Array()
## Chair 0's lap times.
var lap_times := PackedFloat64Array()
## Finish time (s since GO, -1 not yet) and the place (0 until known).
var finish_t := PackedFloat64Array()
var place := PackedInt32Array()
var spins := PackedInt32Array()
var walls := PackedInt32Array()
## Wall contacts begun (a hit or a scrape), and whether the chair touches one now.
var touches := PackedInt32Array()
var _touching: Array[bool] = []
var kicks := PackedInt32Array()
var in_rhythm := PackedInt32Array()
var start_grade: PackedStringArray = []
## Each chair's brain (a bot's row with its league, a script, or {} for the thumb) and its id.
var brain: Array[Dictionary] = []
var ids: PackedStringArray = []
var finished_n := 0
var end_at := INF
# the start: the last press on the grid (race_t), the kick held last tick, whether the start is graded
var _press_at := PackedFloat64Array()
var _was_kick: Array[bool] = []
var _graded: Array[bool] = []
# the pads a chair took this lap (bits)
var _pad_bits := PackedInt32Array()
# the brains: steering delay line, line offset and its aim, the bend memory, the next tap, the start
var _lag_buf: Array[PackedFloat64Array] = []
var _lag_i := 0
var _off := PackedFloat64Array()
var _off_to := PackedFloat64Array()
var _off_t := PackedFloat64Array()
var _in_bend: Array[bool] = []
var _err_bend := PackedFloat64Array()
var _tap_at := PackedFloat64Array()
var _react := PackedFloat64Array()
var _tap_down := PackedInt32Array()
var _grip_k := 0.0

# --- output ---
var events: Array[Dictionary] = []
## Keep every event in `events` until the view drains it (false: the check's long runs).
var keep_events := true
var stats: Dictionary = {}


## chair_race.json, read once.
static func table() -> Dictionary:
	if _table.is_empty():
		var f := FileAccess.open(DATA, FileAccess.READ)
		if f == null:
			push_error("chair_sim.gd: %s missing" % DATA)
			return {}
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_table = d
		else:
			push_error("chair_sim.gd: %s does not parse" % DATA)
	return _table


## A [pl, en] label of "ui" with {bank} filled in (["", ""] when missing).
static func ui(key: String) -> Array:
	var u: Dictionary = table().get("ui", {})
	var p: Array = u.get(key, ["", ""])
	var bank: Array = table().get("bank", ["", ""])
	return [str(p[0]).replace("{bank}", str(bank[0])), str(p[1]).replace("{bank}", str(bank[1]))]


## A bot's row of "bots" by id ({} when none).
static func bot(id: String) -> Dictionary:
	for b: Dictionary in table().get("bots", []):
		if str(b.get("id", "")) == id:
			return b
	return {}


## A scripted player of "scripts" ({} when none), with its id.
static func script(id: String) -> Dictionary:
	var s: Dictionary = (table().get("scripts", {}) as Dictionary).get(id, {})
	if s.is_empty():
		return {}
	var d := s.duplicate()
	d["id"] = id
	return d


## Track `id` built from its path: {cx, nx, hwx, kx, rmin, bend, count, ds, length, laps, pads, plate,
## core, end_gap (how far the path's end misses its start, m), arcs ([radius, degrees] each)}.
static func track(id: String) -> Dictionary:
	if _tracks.has(id):
		return _tracks[id]
	var t: Dictionary = (table().get("tracks", {}) as Dictionary).get(id, {})
	if t.is_empty():
		push_error("chair_sim.gd: no track '%s'" % id)
		return {}
	var st: Array = t.get("start", [0, 0, 0])
	var p := Vector2(float(st[0]), float(st[1]))
	var h := deg_to_rad(float(st[2]))
	var fine := PackedVector2Array([p])
	var fw := PackedFloat64Array()
	var arcs: Array = []
	var path: Array = t.get("path", [])
	fw.append(float((path[0] as Array)[2]) if not path.is_empty() else 2.0)
	var sub := 0.05
	for e: Array in path:
		var hw := float(e[e.size() - 1])
		if str(e[0]) == "s":
			var l := float(e[1])
			var k := maxi(1, ceili(l / sub))
			for j in k:
				p += Vector2.from_angle(h) * (l / k)
				fine.append(p)
				fw.append(hw)
		else:
			var r := float(e[1])
			var a := deg_to_rad(float(e[2]))
			arcs.append([r, float(e[2])])
			var k := maxi(1, ceili(absf(a) * r / sub))
			for j in k:
				var dh := a / k
				# The chord of a small arc step (exact on the circle).
				p += Vector2.from_angle(h + dh * 0.5) * (2.0 * r * sin(absf(dh) * 0.5))
				h += dh
				fine.append(p)
				fw.append(hw)
	var end_gap := fine[fine.size() - 1].distance_to(fine[0])
	fine.remove_at(fine.size() - 1)
	fw.remove_at(fw.size() - 1)
	var fc := fine.size()
	var acc := PackedFloat64Array()
	acc.resize(fc + 1)
	acc[0] = 0.0
	for i in fc:
		acc[i + 1] = acc[i] + fine[i].distance_to(fine[(i + 1) % fc])
	var length_m := acc[fc]
	var cnt := maxi(16, roundi(length_m / STEP))
	var step := length_m / cnt
	var c := PackedVector2Array()
	var hwr := PackedFloat64Array()
	var j := 0
	for i in cnt:
		var s := i * step
		while j < fc - 1 and acc[j + 1] < s:
			j += 1
		var f := (s - acc[j]) / maxf(acc[j + 1] - acc[j], 1e-9)
		c.append(fine[j].lerp(fine[(j + 1) % fc], f))
		hwr.append(fw[j])
	# Half-widths eased over 2 m where they change.
	var ease := maxi(1, roundi(1.0 / step))
	var hws := PackedFloat64Array()
	for i in cnt:
		var sum := 0.0
		for k in range(-ease, ease + 1):
			sum += hwr[posmod(i + k, cnt)]
		hws.append(sum / (2 * ease + 1))
	# Sample 0 at the line.
	var ln: Array = t.get("line", st)
	var lp := Vector2(float(ln[0]), float(ln[1]))
	var best := 0
	for i in cnt:
		if c[i].distance_squared_to(lp) < c[best].distance_squared_to(lp):
			best = i
	var ccx := PackedVector2Array()
	var hwx2 := PackedFloat64Array()
	for i in cnt:
		ccx.append(c[(i + best) % cnt])
		hwx2.append(hws[(i + best) % cnt])
	var nn := PackedVector2Array()
	var tg := PackedVector2Array()
	for i in cnt:
		var tt := (ccx[(i + 1) % cnt] - ccx[(i - 1 + cnt) % cnt]).normalized()
		tg.append(tt)
		nn.append(Vector2(-tt.y, tt.x))
	var kk := PackedFloat64Array()
	for i in cnt:
		kk.append((tg[(i + 1) % cnt] - tg[(i - 1 + cnt) % cnt]).dot(nn[i]) / (2.0 * step))
	var rmin := PackedFloat64Array()
	var bend := PackedByteArray()
	var ahead := ceili(AHEAD_M / step)
	var bend_n := ceili(BEND_M / step)
	for i in cnt:
		var r := INF
		var b := 0
		for k in ahead:
			var rr := 1.0 / maxf(absf(kk[(i + k) % cnt]), 1e-4)
			r = minf(r, rr)
			if k <= bend_n and rr < BEND_R:
				b = 1
		rmin.append(r)
		bend.append(b)
	var pd: Array = []
	for q: Dictionary in t.get("pads", []):
		var s0 := float(q.get("s", 0.0))
		var half := float(q.get("len", 1.5)) * 0.5
		pd.append([s0 - half, s0 + half, float(q.get("lat", 0.0)), float(q.get("w", 1.0)) * 0.5])
	var plate := PackedVector2Array()
	for q: Array in t.get("plate", []):
		plate.append(Vector2(float(q[0]), float(q[1])))
	var core: Array = t.get("core", [])
	var core_r := Rect2()
	if core.size() == 4:
		core_r = Rect2(float(core[0]), float(core[1]), float(core[2]) - float(core[0]), float(core[3]) - float(core[1]))
	var out := {"id": id, "count": cnt, "ds": step, "length": length_m, "laps": int(t.get("laps", 3)),
			"end_gap": end_gap, "arcs": arcs, "cx": ccx, "nx": nn, "hwx": hwx2, "kx": kk, "rmin": rmin,
			"bend": bend, "pads": pd, "plate": plate, "core": core_r}
	_tracks[id] = out
	return out


## The track's tangent at sample i.
func tangent(i: int) -> Vector2:
	var q := nx[posmod(i, count)]
	return Vector2(q.y, -q.x)


## The radius of the centre line at sample i (m; INF on a straight).
func radius_at(i: int) -> float:
	var k := absf(kx[posmod(i, count)])
	return 1.0 / k if k > 1e-6 else INF


## A bend's limit speed for the feel (m/s): the speed at which the travel can still follow a bend of
## radius r (`kick`: the lateral grip `bend_acc`; `roll`: the turn rule's circle).
func limit_speed(r: float) -> float:
	if feel == "roll":
		return sqrt(r * deg_to_rad(turn) * roll)
	return sqrt(bend_acc * r)


## A race. `opts`: track ("tour"), feel ("kick"), league ("etat"), chairs (6), player (chair 0's brain:
## a script's row, or {} for the thumb), parked (chair 0 out of the race), grid (bot ids for the slots
## from pole), rematch (the short countdown), to_end (run on after the player's finish), tune (numbers
## by key over the data's).
func _init(seed_value: int, opts: Dictionary = {}) -> void:
	seed_used = seed_value
	rng.seed = seed_value
	track_id = str(opts.get("track", "tour"))
	if not track_id in TRACKS:
		track_id = "tour"
	feel = str(opts.get("feel", "kick"))
	if not feel in FEELS:
		feel = "kick"
	league = str(opts.get("league", "etat"))
	var tr := track(track_id)
	cx = tr["cx"]
	nx = tr["nx"]
	hwx = tr["hwx"]
	kx = tr["kx"]
	rmin_ahead = tr["rmin"]
	bend_ahead = tr["bend"]
	count = int(tr["count"])
	ds = float(tr["ds"])
	length = float(tr["length"])
	laps = int(tr["laps"])
	pads = tr["pads"]
	var tune: Dictionary = opts.get("tune", {})
	var tab: Dictionary = (table().get("tune", {}) as Dictionary).duplicate()
	tab.merge((table().get("feels", {}) as Dictionary).get(feel, {}), true)
	for key: String in TUNABLES:
		var v: Variant = tune.get(key, tab.get(key, null))
		if v != null:
			set(key, float(v))
	if bool(opts.get("rematch", false)):
		count_step = count_rematch
	_grip_k = 1.0 - exp(-grip * DT)
	var bots: Array = table().get("bots", [])
	n = clampi(int(opts.get("chairs", 6)), 1, 1 + bots.size())
	parked = bool(opts.get("parked", false))
	to_end = bool(opts.get("to_end", false))
	var order: Array[int] = []
	for i in n - 1:
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var tmp := order[i]
		order[i] = order[k]
		order[k] = tmp
	var want_grid: Array = opts.get("grid", [])
	if not want_grid.is_empty():
		for i in n - 1:
			var at := want_grid.find(str((bots[i] as Dictionary).get("id", "")))
			order[i] = at if at >= 0 else i
	var g: Dictionary = table().get("grid", {})
	var across := float(g.get("across", 1.2))
	var rows := float(g.get("rows", 3.0))
	var behind := float(g.get("behind", 3.0))
	var lg: Dictionary = (table().get("leagues", {}) as Dictionary).get(league, {})
	var player: Dictionary = opts.get("player", {})
	_lag_buf.resize(n)
	for i in n:
		var b: Dictionary = player if i == 0 else _with_league(bots[i - 1] as Dictionary, lg)
		brain.append(b)
		ids.append("you" if i == 0 else str(b.get("id", "bot")))
		# Grid slots from pole: the player last, the bots in the seeded (or given) order.
		var slot := n - 1 if i == 0 else order[i - 1]
		var back := behind + rows * float(slot / 2)
		var side := across * 0.5 * (1.0 if slot % 2 == 0 else -1.0)
		var at := posmod(-roundi(back / ds), count)
		pos.append(cx[at] + nx[at] * side)
		vel.append(Vector2.ZERO)
		head.append(tangent(at).angle())
		spd.append(0.0)
		coffee.append(1.0)
		dry.append(false)
		idx.append(at)
		dist.append(-back)
		lat.append(side)
		spin_t.append(0.0)
		immune_t.append(0.0)
		stall_t.append(0.0)
		lock_t.append(0.0)
		boost_v.append(0.0)
		boost_fall.append(0.0)
		stride_t.append(stride)
		lap_start.append(0.0)
		best_lap.append(INF)
		finish_t.append(-1.0)
		laps_done.append(0)
		place.append(0)
		spins.append(0)
		walls.append(0)
		touches.append(0)
		_touching.append(false)
		kicks.append(0)
		in_rhythm.append(0)
		start_grade.append(START_NONE)
		in_steer.append(0.0)
		in_kick.append(false)
		in_item.append(false)
		_press_at.append(INF)
		_was_kick.append(false)
		_graded.append(false)
		_pad_bits.append(0)
		var buf := PackedFloat64Array()
		buf.resize(16)
		buf.fill(0.0)
		_lag_buf[i] = buf
		_off.append(side)
		_off_to.append(0.0)
		_off_t.append(0.0)
		_in_bend.append(false)
		_err_bend.append(0.0)
		_tap_at.append(0.0)
		_tap_down.append(0)
		_react.append(_start_plan(b))
	race_t = -3.0 * count_step


## A bot's row with its league's skill moves (never a speed).
static func _with_league(b: Dictionary, lg: Dictionary) -> Dictionary:
	var d := b.duplicate()
	for k: String in ["corner", "rhythm", "react"]:
		if lg.has(k):
			d[k] = float(d.get(k, 0.0)) + float(lg[k])
	if lg.has("mistake_x"):
		d["mistake"] = float(d.get("mistake", 0.0)) * float(lg["mistake_x"])
	d["rhythm"] = clampf(float(d.get("rhythm", 0.0)), 0.0, 1.0)
	return d


## When a brain presses at the start (s after GO; negative: on the grid). Olek jumps one race in four.
func _start_plan(b: Dictionary) -> float:
	if b.is_empty():
		return INF
	if b.has("react_ok"):
		return float(b["react"]) if rng.randf() < float(b["react_ok"]) else float(b.get("react_bad", 0.35))
	if rng.randf() < float(b.get("early", 0.0)):
		return -0.4
	return float(b.get("react", 0.2)) + (rng.randf_range(-0.04, 0.04) if b.has("tag") else 0.0)


func _ev(name: String, more: Dictionary = {}) -> void:
	if keep_events:
		var e := more.duplicate() if not more.is_empty() else {}
		e["name"] = name
		events.append(e)
	stats[name] = int(stats.get(name, 0)) + 1


# ---- the tick ----

## One 60 Hz step.
func tick() -> void:
	if phase == DONE:
		return
	ticks += 1
	_lag_i = (_lag_i + 1) % 16
	var was_t := race_t
	race_t += DT
	if phase == GRID:
		var step_now := floori((race_t + 3.0 * count_step) / count_step + 1e-6)
		var step_was := floori((was_t + 3.0 * count_step) / count_step + 1e-6)
		if ticks == 1:
			_ev("count", {"step": 1})
		elif step_now != step_was and step_now <= 2:
			_ev("count", {"step": step_now + 1})
		for i in n:
			var k := _input(i).y > 0.5
			if k and not _was_kick[i]:
				_press_at[i] = race_t
			_was_kick[i] = k
		if race_t >= -1e-9:
			race_t = 0.0
			phase = RACE
			_ev("go")
			for i in n:
				_go(i)
		return
	for i in n:
		if i == 0 and parked:
			continue
		_drive(i)
	_shoves()
	for i in n:
		if i == 0 and parked:
			continue
		_walls(i)
		_progress(i)
	if race_t >= end_at or race_t >= race_cap or finished_n >= n - (1 if parked else 0):
		_end()


## GO: grade a press made on the grid (critique item 8). Within good_window before GO counts as the
## start kick; one further back and let go is TOO EARLY (a short wheel-spin); a thumb resting on KICK
## through the countdown starts normally.
func _go(i: int) -> void:
	if _press_at[i] == INF:
		return
	var early := -_press_at[i]
	if early <= good_window + 1e-9:
		_grade(i, early)
	elif not _was_kick[i]:
		stall_t[i] = early_spin
		_graded[i] = true
		start_grade[i] = "early"
		_ev("start", {"chair": i, "grade": "early"})
	else:
		_graded[i] = true
		start_grade[i] = "held"


func _grade(i: int, off: float) -> void:
	_graded[i] = true
	var g := "late"
	var dv := 0.0
	if off <= perfect_window + 1e-9:
		g = "perfect"
		dv = perfect_boost
	elif off <= good_window + 1e-9:
		g = "good"
		dv = good_boost
	start_grade[i] = g
	if dv > 0.0:
		_boost(i, dv, boost_fade)
	_ev("start", {"chair": i, "grade": g})


## A boost of `dv` m/s that fades over `fade` s (the start, a pad): added at once and to the top.
func _boost(i: int, dv: float, fade: float) -> void:
	if dv > boost_v[i]:
		var add := dv - boost_v[i]
		boost_v[i] = dv
		boost_fall[i] = dv / maxf(fade, 0.01)
		var nose := Vector2.from_angle(head[i])
		vel[i] += (vel[i].normalized() if vel[i].length_squared() > 0.01 else nose) * add
		spd[i] = vel[i].length()


## Chair i's (steer, kick held) this tick: its brain's, or the thumb's.
func _input(i: int) -> Vector2:
	if not brain[i].is_empty() or finish_t[i] >= 0.0:
		return _bot(i)
	return Vector2(clampf(in_steer[i], -1.0, 1.0), 1.0 if in_kick[i] else 0.0)


func _drive(i: int) -> void:
	var inp := _input(i)
	var steer := inp.x
	var held := inp.y > 0.5
	var press := held and not _was_kick[i]
	_was_kick[i] = held
	# The start kick just after GO (critique item 8).
	if press and not _graded[i]:
		_grade(i, race_t)
	elif not _graded[i] and race_t > good_window:
		# No press in the window: a late start (no boost, no penalty).
		_graded[i] = true
		start_grade[i] = "late"
	if boost_v[i] > 0.0:
		boost_v[i] = maxf(0.0, boost_v[i] - boost_fall[i] * DT)
	immune_t[i] -= DT
	lock_t[i] -= DT
	if stall_t[i] > 0.0:
		stall_t[i] -= DT
		vel[i] = Vector2.ZERO
		spd[i] = 0.0
		return
	if spin_t[i] > 0.0:
		_spin_step(i)
	elif feel == "roll":
		_roll_step(i, steer, held)
	else:
		_kick_step(i, steer, held, press)
	pos[i] += vel[i] * DT


## The `kick` feel: the seat swivels at `swivel`, a kick pushes along the nose; the travel follows the
## nose at `grip`, a slide scrubs speed, drag eases it towards `roll` (plus a boost).
func _kick_step(i: int, steer: float, held: bool, press: bool) -> void:
	var h := wrapf(head[i] + steer * deg_to_rad(swivel) * DT, -PI, PI)
	head[i] = h
	var nose := Vector2.from_angle(h)
	stride_t[i] += DT
	var v := vel[i]
	if lock_t[i] <= 0.0:
		var dv := 0.0
		if press:
			var st := stride_t[i]
			dv = kick_dv * minf(1.0, (st / stride) * (st / stride))
			if absf(st - stride) <= rhythm_window + 1e-9:
				dv *= rhythm_gain
				in_rhythm[i] += 1
				_ev("rhythm", {"chair": i})
		elif held and stride_t[i] >= hold_every - 1e-9:
			dv = kick_dv * hold_gain
		if dv > 0.0:
			v += nose * dv
			stride_t[i] = 0.0
			kicks[i] += 1
			_ev("kick", {"chair": i, "dv": dv})
	var s := v.length()
	s += (roll + boost_v[i] - s) * (1.0 - exp(-drag * DT))
	if v.length_squared() > 1e-6:
		s = maxf(0.0, s - scrub * absf(sin(v.angle_to(nose))) * DT)
	s = minf(s, top + boost_v[i])
	var dir := v.normalized() if v.length_squared() > 1e-6 else nose
	v = (dir * s).lerp(nose * s, _grip_k)
	vel[i] = v
	spd[i] = v.length()


## The `roll` feel (the spec's): a turning circle that widens over `roll`, KICK held on the COFFEE bar.
func _roll_step(i: int, steer: float, held: bool) -> void:
	if dry[i] and coffee[i] >= coffee_lock:
		dry[i] = false
	var kicking := held and not dry[i] and lock_t[i] <= 0.0
	if kicking:
		coffee[i] = maxf(0.0, coffee[i] - coffee_drain * DT)
		if coffee[i] <= 0.0:
			dry[i] = true
		stride_t[i] += DT
		if stride_t[i] >= stride:
			stride_t[i] = 0.0
			kicks[i] += 1
	else:
		coffee[i] = minf(1.0, coffee[i] + coffee_refill * DT)
	var target := (top if kicking else roll) + boost_v[i]
	var s := spd[i]
	if s < target:
		s = minf(target, s + (accel_kick if kicking else accel_roll) * DT)
	else:
		s = maxf(target, s - coast * DT)
	var rate := deg_to_rad(turn) * (1.0 if s <= roll else roll / s)
	head[i] = wrapf(head[i] + steer * rate * DT, -PI, PI)
	var nose := Vector2.from_angle(head[i])
	var v := vel[i]
	v = nose * s if v.length_squared() < 1e-6 else v.normalized() * s
	v = v.lerp(nose * s, _grip_k)
	vel[i] = v
	spd[i] = v.length()


## A spin: no steering, no kick; the chair slides on along the track and its seat turns; it ends facing
## the track's way, with spin_immune s before another (critique item 7).
func _spin_step(i: int) -> void:
	spin_t[i] -= DT
	head[i] = wrapf(head[i] + TAU * 1.5 / spin_s * DT, -PI, PI)
	var t := tangent(idx[i])
	var s := maxf(0.0, spd[i] - 1.0 * DT)
	vel[i] = t * s
	spd[i] = s
	if spin_t[i] <= 0.0:
		head[i] = t.angle()
		immune_t[i] = spin_immune


# ---- the brains ----

## A brain's (steer, kick held): aim at the line ahead (its error, the racing line for a script that
## has it), take each bend at `corner` of its limit speed, kick in rhythm by `rhythm`, start by `react`.
func _bot(i: int) -> Vector2:
	var b := brain[i]
	if b.has("steer"):
		return Vector2(float(b["steer"]), 1.0)
	var s := spd[i]
	var at := idx[i]
	var ahead := posmod(at + roundi((3.0 + 0.3 * s) / ds), count)
	var hw := hwx[ahead]
	var room := hw - radius - 0.1
	# The line: a wander of +-`line` m that moves at 1 m/s, a new aim each second.
	var line := float(b.get("line", 0.0))
	_off_t[i] -= DT
	if _off_t[i] <= 0.0:
		_off_t[i] = 1.0
		_off_to[i] = rng.randf_range(-line, line) if line > 0.0 else 0.0
	_off[i] = move_toward(_off[i], _off_to[i], 1.0 * DT)
	var off := _off[i]
	if bool(b.get("racing", false)):
		off += _turn_sign(ahead) * 0.5 * hw
	# A chair just ahead on that line: pass it on the side with more room.
	for j in n:
		if j == i or (j == 0 and parked):
			continue
		var gap := dist[j] - dist[i]
		if gap > 0.0 and gap < 2.5 and absf(lat[j] - off) < 0.85:
			off = lat[j] + (0.9 if lat[j] < 0.0 else -0.9)
	off = clampf(off, -room, room)
	var target := cx[ahead] + nx[ahead] * off
	var err := wrapf((target - pos[i]).angle() - head[i], -PI, PI)
	var steer := clampf(err * (STEER_GAIN if feel == "kick" else 3.0), -1.0, 1.0)
	# The hand's delay: the steer of `lag` s ago.
	var buf := _lag_buf[i]
	buf[_lag_i] = steer
	var back := clampi(roundi(float(b.get("lag", 0.0)) * HZ), 0, 15)
	steer = buf[(_lag_i - back + 16) % 16]
	if phase == GRID:
		steer = 0.0
	if finish_t[i] >= 0.0:
		return Vector2(steer, 0.0)
	if bool(b.get("hold", false)):
		return Vector2(steer, 1.0)
	# The start: one press at `react` s after GO (before it: on the grid).
	if phase == GRID or race_t < 0.25:
		var down := race_t >= _react[i] and race_t < _react[i] + 3.0 * DT
		return Vector2(steer, 1.0 if down else 0.0)
	# The bend ahead: its limit times `corner`, once a bend a mistake (in too fast).
	var bend := bend_ahead[at] == 1
	if bend and not _in_bend[i]:
		_err_bend[i] = 0.2 if rng.randf() < float(b.get("mistake", 0.0)) else 0.0
	_in_bend[i] = bend
	var corner := float(b.get("corner", 1.0)) + (_err_bend[i] if bend else 0.0)
	var want := s < minf(top, corner * limit_speed(rmin_ahead[at])) - 0.15
	if feel == "roll":
		return Vector2(steer, 1.0 if want else 0.0)
	# The kick feel: a tap when the stride is back (in time by `rhythm`, else late), let go at once.
	if _tap_down[i] > 0:
		_tap_down[i] -= 1
		return Vector2(steer, 1.0)
	if want and stride_t[i] >= _tap_at[i]:
		_tap_down[i] = 1
		var in_time := rng.randf() < float(b.get("rhythm", 0.5))
		_tap_at[i] = stride + (0.0 if in_time else rng.randf_range(0.1, 0.25))
		return Vector2(steer, 1.0)
	return Vector2(steer, 0.0)


## +1 when the track ahead of sample i turns towards the inside, -1 the other way, 0 straight.
func _turn_sign(i: int) -> float:
	var k := 0.0
	for j in range(0, 24, 4):
		k += kx[(i + j) % count]
	return 1.0 if k > 0.05 else (-1.0 if k < -0.05 else 0.0)


# ---- contacts ----

## Chair against chair: pushed apart, a shove along the line between them, never a spin.
func _shoves() -> void:
	var r2 := 2.0 * radius
	for a in n:
		if a == 0 and parked:
			continue
		for b in range(a + 1, n):
			var d := pos[b] - pos[a]
			var l2 := d.length_squared()
			if l2 >= r2 * r2 or l2 < 1e-12:
				continue
			var l := sqrt(l2)
			var q := d / l
			var push := (r2 - l) * 0.5
			pos[a] -= q * push
			pos[b] += q * push
			var rel := (vel[b] - vel[a]).dot(q)
			if rel < 0.0:
				var j := -(1.0 + chair_bounce) * rel * 0.5
				# A bump (over 1 m/s closing) costs both chair_keep of their speed; a nudge only shoves.
				var keep := chair_keep if -rel > 1.0 else 1.0
				vel[a] = (vel[a] - q * j) * keep
				vel[b] = (vel[b] + q * j) * keep
				spd[a] = vel[a].length()
				spd[b] = vel[b].length()
				if -rel > 1.0:
					_ev("shove", {"a": a, "b": b, "rel": -rel})


## Where chair i is on the line: (lateral offset, half-width there, sample + fraction). The sample is a
## hill-climb from the last.
func _locate(i: int) -> Vector3:
	var p := pos[i]
	var at := idx[i]
	var best := p.distance_squared_to(cx[at])
	for k in 8:
		var fw := p.distance_squared_to(cx[(at + 1) % count])
		var bw := p.distance_squared_to(cx[(at - 1 + count) % count])
		if fw < best and fw <= bw:
			at = (at + 1) % count
			best = fw
		elif bw < best:
			at = (at - 1 + count) % count
			best = bw
		else:
			break
	idx[i] = at
	var a := cx[at]
	var nxt := cx[(at + 1) % count]
	var i0 := at
	var seg_a := a
	var seg_b := nxt
	if (p - a).dot(nxt - a) < 0.0:
		i0 = (at - 1 + count) % count
		seg_a = cx[i0]
		seg_b = a
	var ab := seg_b - seg_a
	var t := clampf((p - seg_a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
	var q := seg_a + ab * t
	var nn := Vector2(-ab.y, ab.x).normalized()
	return Vector3((p - q).dot(nn), lerpf(hwx[i0], hwx[(i0 + 1) % count], t), float(i0) + t)


## The walls (critique item 7): the chair's circle held inside the half-width. Into the wall at over
## `hit_v` is a hit: wall_keep of the speed along it, a bounce, the kick locked hit_lock s, and over
## `spin_normal` a spin (not within spin_immune s of the last). Slower is a scrape: the speed into the
## wall goes and `scrape` m/s² comes off while touching.
func _walls(i: int) -> void:
	for pass_n in 2:
		var l := _locate(i)
		var d := l.x
		var lim := l.y - radius
		if absf(d) <= lim:
			lat[i] = d
			if pass_n == 0:
				_touching[i] = false
			return
		if pass_n == 0 and not _touching[i]:
			_touching[i] = true
			touches[i] += 1
		var at := int(l.z) % count
		var out := nx[at] * signf(d)
		pos[i] -= out * (absf(d) - lim)
		if pass_n > 0:
			continue
		var v := vel[i]
		var vn := v.dot(out)
		if vn <= 0.0:
			continue
		var tang := v - out * vn
		if vn > hit_v:
			var spin := vn > spin_normal and immune_t[i] <= 0.0 and spin_t[i] <= 0.0
			if spin:
				v = tangent(at) * maxf(0.0, v.dot(tangent(at))) * spin_keep
				spin_t[i] = spin_s
				spins[i] += 1
			else:
				v = tang * wall_keep - out * vn * wall_bounce
				lock_t[i] = hit_lock
			walls[i] += 1
			_ev("wall", {"chair": i, "vn": vn, "spin": spin})
			if spin:
				_ev("spin", {"chair": i})
		else:
			var ts := tang.length()
			v = tang * (maxf(0.0, ts - scrape * DT) / ts) if ts > 1e-6 else Vector2.ZERO
			stats["scrape"] = int(stats.get("scrape", 0)) + 1
		vel[i] = v
		spd[i] = v.length()
	lat[i] = _locate(i).x


## Metres along the track, the pads, the laps, the finish.
func _progress(i: int) -> void:
	var s := float(idx[i]) * ds
	var was := fposmod(dist[i], length)
	var step := s - was
	if step > length * 0.5:
		step -= length
	elif step < -length * 0.5:
		step += length
	dist[i] += step
	# Pads: once a lap each, inside its rect in track terms.
	for p in pads.size():
		var pd: Array = pads[p]
		if s >= float(pd[0]) and s <= float(pd[1]) and absf(lat[i] - float(pd[2])) <= float(pd[3]) + radius * 0.5:
			if _pad_bits[i] & (1 << p) == 0:
				_pad_bits[i] |= 1 << p
				_boost(i, pad_boost, pad_s)
				_ev("pad", {"chair": i, "pad": p})
	var k := floori(dist[i] / length)
	if k <= laps_done[i] or finish_t[i] >= 0.0:
		return
	laps_done[i] = k
	_pad_bits[i] = 0
	var lt := race_t - lap_start[i]
	lap_start[i] = race_t
	best_lap[i] = minf(best_lap[i], lt)
	if i == 0:
		lap_times.append(lt)
	_ev("lap", {"chair": i, "lap": k, "time": lt, "place": place_of(i)})
	if k >= laps:
		finish_t[i] = race_t
		finished_n += 1
		place[i] = finished_n
		if finished_n == 1:
			end_at = race_t + finish_grace
		_ev("finish", {"chair": i, "place": finished_n, "time": race_t})
		# The player's own finish ends the race: the card comes at once (critique item 10).
		if i == 0 and not parked and not to_end:
			end_at = race_t
	elif k == laps - 1 and i == 0:
		_ev("last_lap")


## Everyone placed: the finishers by time, the rest by distance.
func _end() -> void:
	var rest: Array[int] = []
	for i in n:
		if finish_t[i] < 0.0 and not (i == 0 and parked):
			rest.append(i)
	rest.sort_custom(func(a: int, b: int) -> bool: return dist[a] > dist[b] or (dist[a] == dist[b] and a < b))
	var p := finished_n
	for i in rest:
		p += 1
		place[i] = p
	phase = DONE
	_ev("over", {"place": place[0], "time": finish_t[0]})


## The ✕: the race ends now, the player not finished.
func abort() -> void:
	if phase == DONE:
		return
	finish_t[0] = -1.0
	_end()


# ---- queries ----

## Chair i's place now (1 the leader): the finishers by finish order, the rest by distance.
func place_of(i: int) -> int:
	if place[i] > 0:
		return place[i]
	var p := 1
	for j in n:
		if j == i or (j == 0 and parked):
			continue
		if place[j] > 0 or dist[j] > dist[i] or (dist[j] == dist[i] and j < i):
			p += 1
	return p


## The lap chair i is on (1..laps).
func lap_of(i: int) -> int:
	return clampi(laps_done[i] + 1, 1, laps)


## The countdown's lit LEDs (1..3) on the grid; 3 after GO.
func leds() -> int:
	if phase != GRID:
		return 3
	return clampi(floori((race_t + 3.0 * count_step) / count_step) + 1, 1, 3)


## The card's gap: [seconds, the other chair] to the chair just ahead (2nd and down) or just behind
## (the winner: the runner-up's distance short over its speed). [0, -1] when there is none.
func gap() -> Array:
	var me := place[0]
	if me <= 0:
		return [0.0, -1]
	for j in range(1, n):
		if me > 1 and place[j] == me - 1:
			var t := finish_t[0] - finish_t[j] if finish_t[j] >= 0.0 and finish_t[0] >= 0.0 else 0.0
			return [maxf(0.0, t), j]
		if me == 1 and place[j] == 2:
			var short := float(laps) * length - dist[j]
			var t2 := short / maxf(spd[j], 1.0) if finish_t[j] < 0.0 else finish_t[j] - finish_t[0]
			return [maxf(0.0, t2), j]
	return [0.0, -1]


## The race's result for the card, the log and the checks.
func result() -> Dictionary:
	return {"place": place[0], "time": finish_t[0], "finished": finish_t[0] >= 0.0, "best_lap": best_lap[0],
			"laps": lap_times.duplicate(), "places": place.duplicate(), "finish": finish_t.duplicate(),
			"best": best_lap.duplicate(), "ids": ids, "spins": spins.duplicate(), "walls": walls.duplicate(),
			"touches": touches.duplicate(), "kicks": kicks[0], "in_rhythm": in_rhythm[0], "start": start_grade[0], "race_t": race_t, "gap": gap(),
			"track": track_id, "feel": feel, "seed": seed_used}


## A digest of the whole state (C1).
func digest() -> String:
	return "%d|%s|%s|%s|%s|%s|%s" % [ticks, var_to_str(pos), var_to_str(vel), var_to_str(head), var_to_str(coffee),
			var_to_str(dist), var_to_str(place)]


## A whole race played by its brains (chair 0 by `opts.player`), for the checks.
static func play(seed_value: int, opts: Dictionary = {}) -> Dictionary:
	var s := new(seed_value, opts)
	s.keep_events = false
	var guard := int((s.race_cap + 10.0) * HZ)
	while s.phase != DONE and guard > 0:
		s.tick()
		guard -= 1
	return s.result()
