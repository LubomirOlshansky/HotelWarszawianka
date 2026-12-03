extends SceneTree
## Open Space Grand Prix (docs/design/chair-race.md section 11, as changed by the critique of 2026-11-30;
## PR 2a "the race", section 13 with critique-2 of 2026-12-03): chair_sim.gd's rules, chair_race.json,
## chair_match.gd's view budget, zones and camera, and chair_race.gd on the activity kit with fakes.gd's
## stand-ins. Prints `chair_race: OK` and exits 0, or each problem and its count and exits 1.
##
##   C1  the same seed and inputs give the same state after every tick (3 seeds, both feels);
##   C2  both tracks: closed, their length, no radius under 3.0 m, half-width 1.5 m or more, the walls
##       never cross, the grid on the track; the tour: three bends or more under 0.9 of top speed, a
##       stretch of 25 m or more with none;
##   BT  the bend table (critique-2 item 1): per bend the centre line's radius, the steered path's least
##       radius and the planned limit at the base `use` and the ace's, the planned limit within 5 % of
##       sqrt(bend_acc x that radius); each script and each bot (every league) alone over three laps: no
##       spin, wall contacts within its budget (ceil(mistake x bends x laps); hold one a lap);
##   C4  races of six run to the end with the decent script: everyone in inside 110 s, nobody's
##       distance stands still 4 s, nobody outside the walls (0.05 m), no NaN;
##   C6  no input at all: never outside the walls, the race ends at the cap;
##   C7  10,000 chairs thrown at the walls at up to 12 m/s: none outside after a tick, a spin exactly
##       when the speed into the wall is over spin_normal, the nose within 15° of the track after it;
##   C8  the start: perfect, good, late, too early (a wheel-spin), a thumb held through the lights;
##   C9  the data: every ui pair in both languages, no brand_denylist.json entry, `bank` set and its
##       value nowhere else in game/data;
##   C11 the view: at most 300 rects a frame at the grid and mid-race, the card drawn once and then held;
##       the zones 44 pt or more, apart, inside the safe area on a 19.5:9 and a 4:3 screen;
##   C13 the camera: the chair and its point 1 s ahead never in a thumb shadow (both screens);
##   K   chair_race.gd on the kit: the HUD aside, the car's process off, the city's 3D off, a race played
##       by the decent script to its card, then all of it back; `parse` of the flag, PT-72's DEV start and
##       the DEV page's league ladder (gentle until a win, then STAŻ, ETAT after a podium, ZARZĄD after a
##       win);
##   B1-B7, B10 the bands of section 13.2 that belong to PR 2a (the tour, the kick feel, no items or
##       hazards: they arrive in 2b with B8 and B9), as moved by 13.6 where the measured model asked;
##   RH  the rhythm pays on the stride (critique-2 item 3): taps every `stride` s hold at least 0.3 m/s
##       more than taps 0.09 s early (still IN TIME) and 0.11 s late (no bonus);
##   KQ  no queue at the kitchen (critique-2 item 6): the decent script's lap-1 time through the kitchen
##       (s 85 to 126) at most 1.5 s over its lap-2 time in 80 % of ETAT races;
##   RB  no rubber band: each bot's median with the player parked and with the ace racing within 2 %
##       (the slipstream off, critique-2 item 10).
##
## Two runs (critique-2 item 10). The quick one (tools/verify.sh, the default): B1, B2, B3, B10, BT, RB
## and two cells of B4 (gentle decent, ETAT decent) at 40 seeds, a cell failing only 10 points outside its
## band. The gate, `-- --full`: the four leagues at 100 seeds, every band of 2a failing on its edge, its
## table printed for the PR; run it whenever chair_sim.gd or chair_race.json changes. `-- --seeds=N`
## sets the seeds of either. Races run on the worker threads (each its own sim and brain streams, so the
## same seed gives the same race on any thread). The run time is printed.

const Sim := preload("res://scripts/chair_sim.gd")
const Match := preload("res://scripts/chair_match.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const Fakes := preload("res://tools/fakes.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Activities := preload("res://scripts/activities.gd")
const Hud := preload("res://scripts/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Main := preload("res://scripts/main.gd")
const Messages := preload("res://scripts/messages.gd")

const SEEDS_QUICK := 40
const SEEDS_FULL := 100
const RECT_BUDGET := 300
## The quick run fails a B4 cell only this many points outside its band (critique-2 item 10).
const QUICK_SLACK := 10.0
const SCRIPTS := ["hold", "clumsy", "decent", "ace"]
## B4 (13.2 as moved in 13.6): per league and script, "win" and "pod" [lo, hi] in %, "back" the least %
## of races in fifth or sixth place.
const B4 := {
	"gentle": {"decent": {"win": [60, 85]}, "clumsy": {"win": [20, 45], "pod": [55, 100]},
			"hold": {"pod": [20, 50]}, "ace": {"win": [90, 100]}},
	"staz": {"decent": {"win": [45, 65]}, "clumsy": {"pod": [40, 65]}, "hold": {"pod": [0, 25]},
			"ace": {"win": [85, 100]}},
	"etat": {"decent": {"win": [20, 40], "pod": [55, 90]}, "clumsy": {"pod": [15, 35]}, "hold": {"back": 70},
			"ace": {"win": [85, 100]}},
	"zarzad": {"decent": {"win": [0, 10], "pod": [20, 40]}, "ace": {"win": [35, 55]}},
}
## B1 laps alone (s a lap, the 3-lap race over 3, median of B1_SEEDS) and the ace's lead over decent.
## Moved in 13.6: hold set again from its 6.4 m/s cruise (critique-2 item 4d), the rest 0.5 s later
## (critique-2 item 3's note: the bands leaned a second fast of the model).
const B1 := {"hold": [21.5, 23.5], "clumsy": [20.5, 22.5], "decent": [19.5, 21.5], "ace": [18.0, 20.0]}
const B1_ACE_LEAD := 1.2
const B1_SEEDS := 5
## B2: the ace alone with one skill taken away loses at least this (s a lap; the start: s a race).
const B2 := {"rhythm": 0.4, "centre": 0.4, "pads": 0.3, "start": 0.25, "kick_turn": 0.4}
## B3 (moved, 13.6; the slide is the brake, critique-2 item 5): the naive never-lift hand (points its nose,
## no hold on the slip) pays at least B3_CONTACTS wall contacts a lap and laps B3_ACE or more behind the
## ace; the slide-braker (never lifts, holds its slip) laps no more than B3_SLIDE s behind the lifting
## decent script; the wall-rider is sixth in 90 %. A contact is one episode since 2a's finish (chair_sim.gd
## CONTACT_GAP: a bounce off and back in one bend counts once), so the line is 1.0 a lap, not 13.2's 2.
const B3_CONTACTS := 1.0
const B3_SLIDE := 0.5
const B3_ACE := 0.3

var seeds := SEEDS_QUICK
var full := false
var only := PackedStringArray()
var _problems := 0
var _warns: PackedStringArray = []
## Lap alone of each script (B1), and the table's rows for the doc.
var _solo := {}


func _fail(msg: String) -> void:
	_problems += 1
	print("chair_race: PROBLEM " + msg)


func _warn(msg: String) -> void:
	_warns.append(msg)


func _initialize() -> void:
	_go.call_deferred()


## Deferred: the root is in the tree only after _initialize (the views need a viewport).
func _go() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = maxi(10, int(a.get_slice("=", 1)))
		elif a == "--full":
			full = true
			seeds = SEEDS_FULL
		elif a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = maxi(10, int(a.get_slice("=", 1)))
	var t0 := Time.get_ticks_msec()
	_warm()
	var times := PackedStringArray()
	for part: Array in [["C9", _c9], ["C2", _c2], ["BT", _bt], ["C1", _c1], ["C8", _c8], ["C7", _c7], ["C6", _c6],
			["B1", _b1], ["B2", _b2], ["B3", _b3], ["C4", _c4], ["B4", _b4], ["RB", _rb], ["B6", _b6],
			["C11", _c11], ["C13", _c13], ["B10", _b10], ["RH", _rh], ["KQ", _kq], ["K", _kit]]:
		if not only.is_empty() and not str(part[0]) in only:
			continue
		var t := Time.get_ticks_msec()
		(part[1] as Callable).call()
		times.append("%s %.1f" % [part[0], (Time.get_ticks_msec() - t) / 1000.0])
	print("chair_race: section times (s): " + ", ".join(times))
	print("chair_race: run time %.1f s (%s, %d seeds, %d worker threads)" % [(Time.get_ticks_msec() - t0) / 1000.0,
			"full" if full else "quick", seeds, OS.get_processor_count()])
	for w in _warns:
		print("chairrace: WARN " + w)
	if _problems == 0:
		print("chair_race: OK")
		quit(0)
	else:
		print("chair_race: %d problem(s)" % _problems)
		quit(1)


## The shared caches (the data, the tracks, every plan and cap a race here will ask for) built on the
## main thread before any worker reads them.
func _warm() -> void:
	Sim.table()
	for id in Sim.TRACKS:
		Sim.track(id)
	for lg in Sim.LEAGUES:
		for sc in ["hold", "clumsy", "decent", "ace", "nolift", "slider"]:
			Sim.new(1, {"league": lg, "player": Sim.script(sc)})
	Sim.new(1, {"player": _with(Sim.script("ace"), {"use": 0.0}), "chairs": 1})


static func _with(b: Dictionary, more: Dictionary) -> Dictionary:
	var d := b.duplicate()
	d.merge(more, true)
	return d


# ---- the runner: races on the worker threads ----

## One race to the end (everyone in or the grace), with the player's place changes counted (B6).
static func _race(seed_value: int, opts: Dictionary) -> Dictionary:
	var o := opts.duplicate()
	o["to_end"] = true
	var s := Sim.new(seed_value, o)
	s.keep_events = false
	var changes := 0
	var last := -1
	var guard := int((s.race_cap + 20.0) * Sim.HZ)
	while s.phase != Sim.DONE and guard > 0:
		s.tick()
		guard -= 1
		if s.phase == Sim.RACE and not s.parked and s.finish_t[0] < 0.0 and s.ticks % 6 == 0:
			var p := s.place_of(0)
			if last > 0 and p != last:
				changes += 1
			last = p
	var r := s.result()
	r["changes"] = changes
	return r


## Races of `jobs` ([seed, opts] each) on the worker threads, results in order.
func _many(jobs: Array) -> Array:
	var out: Array = []
	out.resize(jobs.size())
	var lock := Mutex.new()
	var one := func(k: int) -> void:
		var r := _race(int((jobs[k] as Array)[0]), (jobs[k] as Array)[1] as Dictionary)
		lock.lock()
		out[k] = r
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(one, jobs.size(), -1, true, "chair races")
	WorkerThreadPool.wait_for_group_task_completion(task)
	return out


## The player's finish margin to the nearest place either side (s), and the winner's lead.
static func _margins(r: Dictionary) -> Vector2:
	var fin: PackedFloat64Array = r["finish"]
	var me := fin[0]
	if me < 0.0:
		return Vector2(INF, INF)
	var near := INF
	var lead := INF
	for j in range(1, fin.size()):
		var t := fin[j] if fin[j] >= 0.0 else INF
		near = minf(near, absf(t - me))
		if t > me:
			lead = minf(lead, t - me)
	return Vector2(near, lead if int(r["place"]) == 1 else 0.0)


static func _median(x: Array) -> float:
	if x.is_empty():
		return INF
	var y := x.duplicate()
	y.sort()
	return float(y[y.size() / 2])


# ---- C9: the data ----

func _c9() -> void:
	var tab := Sim.table()
	if tab.is_empty():
		_fail("C9: chair_race.json does not load")
		return
	for k: String in (tab.get("ui", {}) as Dictionary):
		var p: Array = tab["ui"][k]
		if p.size() != 2 or str(p[0]).strip_edges() == "" or str(p[1]).strip_edges() == "":
			_fail("C9: ui '%s' is not a pair in both languages" % k)
	for k in ["title", "place", "lap", "coffee", "go", "last_lap", "finish", "dev_button", "start_queued", "hint_kick",
			"hint_slide", "league_gentle", "league_staz", "league_etat", "league_zarzad"]:
		if not (tab.get("ui", {}) as Dictionary).has(k):
			_fail("C9: ui '%s' missing" % k)
	var bank: Array = tab.get("bank", [])
	if bank.size() != 2 or str(bank[0]) == "" or str(bank[1]) == "":
		_fail("C9: `bank` is not set")
		return
	var deny := _denylist()
	var words := PackedStringArray()
	_strings(tab, words)
	for w in words:
		var low := w.to_lower()
		for d in deny:
			var re := RegEx.create_from_string("(^|[^\\p{L}])" + _escape(d) + "($|[^\\p{L}])")
			if re.search(low) != null:
				_fail("C9: '%s' names '%s' (brand_denylist.json)" % [w, d])
	var name := str(bank[1])
	for f in DirAccess.get_files_at("res://data"):
		if not f.ends_with(".json"):
			continue
		var text := FileAccess.get_file_as_string("res://data/" + f)
		var n := text.count(name)
		var allowed := 2 if f == "chair_race.json" else 0
		if n > allowed:
			_fail("C9: the bank's name is written %d time(s) in %s (only `bank` may hold it)" % [n, f])


func _denylist() -> PackedStringArray:
	var out := PackedStringArray()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	if d is Dictionary:
		for k in ["names", "rejected"]:
			for s: Variant in (d as Dictionary).get(k, []):
				out.append(str(s).to_lower())
	return out


func _escape(s: String) -> String:
	var out := ""
	for ch in s:
		out += ("\\" + ch) if ".^$*+?()[]{}|\\".contains(ch) else ch
	return out


func _strings(v: Variant, out: PackedStringArray) -> void:
	if v is String:
		out.append(v)
	elif v is Array:
		for x: Variant in v:
			_strings(x, out)
	elif v is Dictionary:
		for k: Variant in v:
			if str(k) != "_about":
				_strings(v[k], out)


# ---- C2: the tracks ----

func _c2() -> void:
	for id in Sim.TRACKS:
		var tr := Sim.track(id)
		if tr.is_empty():
			_fail("C2: no track %s" % id)
			continue
		var s := Sim.new(1, {"track": id})
		var len_ok: Vector2 = Vector2(125, 145) if id == "tour" else Vector2(38, 46)
		if float(tr["end_gap"]) > 0.05:
			_fail("C2: %s does not close (%.2f m)" % [id, float(tr["end_gap"])])
		if s.length < len_ok.x or s.length > len_ok.y:
			_fail("C2: %s is %.1f m long, want %.0f to %.0f" % [id, s.length, len_ok.x, len_ok.y])
		var rmin := INF
		var hwmin := INF
		for i in s.count:
			rmin = minf(rmin, s.radius_at(i))
			hwmin = minf(hwmin, s.hwx[i])
			if s.hwx[i] * absf(s.kx[i]) >= 0.95:
				_fail("C2: %s's inner wall folds at sample %d" % [id, i])
				break
		if rmin < 2.99:
			_fail("C2: %s has a radius of %.2f m" % [id, rmin])
		if hwmin < 1.5:
			_fail("C2: %s is %.2f m wide each side" % [id, hwmin])
		# The walls never cross: two parts of the track further apart along it than their widths
		# are at least their half-widths apart.
		var crossing := false
		var win := ceili(8.0 / s.ds)
		for i in range(0, s.count, 2):
			for j in range(i + win, s.count - win + i if i < win else s.count, 2):
				if s.cx[i].distance_to(s.cx[j]) < s.hwx[i] + s.hwx[j] + 0.1:
					_fail("C2: %s's walls meet near %s and %s" % [id, s.cx[i].round(), s.cx[j].round()])
					crossing = true
					break
			if crossing:
				break
		for i in s.n:
			if absf(s.lat[i]) + s.radius > s.hwx[s.idx[i]]:
				_fail("C2: %s's grid slot of chair %d is off the track" % [id, i])
		# Bends: runs of samples whose limit is under the top speed; their least radius.
		var bends: Array = []
		var tight := 0
		var in_bend := false
		var r_b := INF
		var run := 0.0
		var best_run := 0.0
		for k in s.count * 2:
			var i := k % s.count
			var lim := s.limit_speed(s.radius_at(i))
			var b := lim < s.top
			if b and not in_bend:
				in_bend = true
				r_b = INF
			if b:
				r_b = minf(r_b, s.radius_at(i))
				run = 0.0
			else:
				run += s.ds
				best_run = maxf(best_run, run)
				if in_bend:
					in_bend = false
					if k >= s.count:
						bends.append(r_b)
						if s.limit_speed(r_b) < 0.9 * s.top:
							tight += 1
			if k >= s.count * 2 - 1 and in_bend:
				bends.append(r_b)
		var radii := PackedStringArray()
		for r: float in bends:
			radii.append("%.2f" % r)
		print("chair_race: C2 %s: %.1f m, %d samples, half-width from %.2f m, least radius %.2f m (a bot's limit there %.2f of top); bends (least radius, m): %s; longest stretch with no bend %.0f m" % [
				id, s.length, s.count, hwmin, rmin, s.limit_speed(rmin) / s.top, ", ".join(radii), minf(best_run, s.length)])
		if id == "tour":
			if tight < 3:
				_fail("C2: the tour has %d bends under 0.9 of top speed, want 3+" % tight)
			if best_run < 25.0:
				_fail("C2: the tour's longest stretch with no bend is %.0f m, want 25+" % best_run)


# ---- C1: determinism ----

func _c1() -> void:
	for feel in Sim.FEELS:
		for seed_value in [3, 17, 401]:
			var a := Sim.new(seed_value, {"feel": feel})
			var b := Sim.new(seed_value, {"feel": feel})
			a.keep_events = false
			b.keep_events = false
			var t := 0
			while a.phase != Sim.DONE and t < 120 * 60:
				# A scripted thumb on chair 0: a weave and a tap every 27 ticks.
				for s: Sim in [a, b]:
					s.in_steer[0] = sin(t * 0.05)
					s.in_kick[0] = t % 27 < 3
				a.tick()
				b.tick()
				t += 1
				if hash(var_to_bytes([a.pos, a.vel, a.head, a.coffee])) != hash(var_to_bytes([b.pos, b.vel, b.head, b.coffee])):
					_fail("C1: %s seed %d parts at tick %d" % [feel, seed_value, t])
					break
			if a.digest() != b.digest():
				_fail("C1: %s seed %d ends differently" % [feel, seed_value])


# ---- C8: the start ----

func _start_case(press_at: float, release_at: float) -> Sim:
	var s := Sim.new(5, {"chairs": 1})
	while s.race_t < 1.5:
		var t := s.race_t + Sim.DT
		s.in_kick[0] = t >= press_at and t < release_at
		s.tick()
	return s


func _c8() -> void:
	var cases := [
		["perfect", -0.05, 0.3, false],
		["good", 0.15, 0.4, false],
		["late", 0.35, 0.6, false],
		["early", -1.0, -0.8, true],
		["held", -1.5, 9.0, false],
	]
	for c: Array in cases:
		var s := _start_case(float(c[1]), float(c[2]))
		if s.start_grade[0] != str(c[0]):
			_fail("C8: a press at %.2f s gave '%s', want '%s'" % [float(c[1]), s.start_grade[0], str(c[0])])
	var p := _start_case(-0.05, 0.3)
	var h := _start_case(-1.5, 9.0)
	var e := _start_case(-1.0, -0.8)
	if p.dist[0] <= h.dist[0] + 0.5:
		_fail("C8: the perfect start is not ahead of the held thumb at 1.5 s (%.2f against %.2f m)" % [p.dist[0], h.dist[0]])
	if e.dist[0] >= h.dist[0]:
		_fail("C8: TOO EARLY is not behind the held thumb at 1.5 s")


# ---- C7: walls ----

func _c7() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var bad := 0
	var wrong_spin := 0
	var spun := 0
	var hits := 0
	for feel in Sim.FEELS:
		for k in 5000:
			var s := Sim.new(k + 1, {"chairs": 1, "feel": feel, "rematch": true})
			s.keep_events = true
			while s.phase == Sim.GRID:
				s.tick()
			var i := rng.randi_range(0, s.count - 1)
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var hw := s.hwx[i]
			s.idx[0] = i
			s.pos[0] = s.cx[i] + s.nx[i] * side * (hw - s.radius - rng.randf_range(0.0, 0.15))
			var ang := rng.randf_range(-PI, PI)
			var v := Vector2.from_angle(ang) * rng.randf_range(0.0, 12.0)
			s.vel[0] = v
			s.spd[0] = v.length()
			s.head[0] = ang
			s.events.clear()
			s.tick()
			var l := s._locate(0)
			if absf(l.x) + s.radius > l.y + 0.05:
				bad += 1
			for e: Dictionary in s.events:
				if str(e["name"]) == "wall":
					hits += 1
					var over := float(e["vn"]) > s.spin_normal
					if bool(e["spin"]) != over:
						wrong_spin += 1
					if bool(e["spin"]):
						spun += 1
						# Run the spin out: the nose within 15° of the track.
						while s.spin_t[0] > 0.0 and s.phase != Sim.DONE:
							s.tick()
						var off := absf(wrapf(s.head[0] - s.tangent(s.idx[0]).angle(), -PI, PI))
						if off > deg_to_rad(15.0):
							_fail("C7: %s: after a spin the nose is %.0f° off the track" % [feel, rad_to_deg(off)])
	if bad > 0:
		_fail("C7: %d of 10,000 chairs outside the walls after a tick" % bad)
	if wrong_spin > 0:
		_fail("C7: %d hits spun (or not) against the spin_normal rule" % wrong_spin)
	if spun == 0 or hits == spun:
		_fail("C7: %d hits, %d spins: the rule is not exercised" % [hits, spun])
	print("chair_race: C7 10,000 chairs at the walls: %d hits, %d spins, %d outside" % [hits, spun, bad])


# ---- C6: no input ----

func _c6() -> void:
	var s := Sim.new(9, {"chairs": 1})
	var out := false
	while s.phase != Sim.DONE:
		s.tick()
		var l := s._locate(0)
		if absf(l.x) + s.radius > l.y + 0.05:
			out = true
	if out:
		_fail("C6: a chair with no input left the walls")
	if s.race_t < s.race_cap - 0.01:
		_fail("C6: with no input the race ended at %.1f s, not the cap" % s.race_t)


# ---- C4: races of six to the end ----

func _c4() -> void:
	var still := 0
	var outside := 0
	var late := 0
	var nan := 0
	var n := 40
	for k in n:
		var s := Sim.new(2000 + k, {"player": Sim.script("decent"), "to_end": true})
		s.keep_events = false
		var mark := PackedFloat64Array()
		mark.resize(6)
		var mark_t := PackedFloat64Array()
		mark_t.resize(6)
		while s.phase != Sim.DONE:
			s.tick()
			if s.phase == Sim.GRID:
				continue
			for i in s.n:
				var p := s.pos[i]
				if is_nan(p.x) or is_nan(p.y):
					nan += 1
				if s.ticks % 6 == 0:
					var l := s._locate(i)
					if absf(l.x) + s.radius > l.y + 0.05:
						outside += 1
				if s.finish_t[i] < 0.0:
					if s.dist[i] > mark[i] + 0.5 or s.race_t - mark_t[i] < 0.001:
						mark[i] = s.dist[i]
						mark_t[i] = s.race_t
					elif s.race_t - mark_t[i] > 4.0:
						still += 1
						mark_t[i] = s.race_t
		for i in s.n:
			if s.finish_t[i] < 0.0 or s.finish_t[i] > 110.0:
				late += 1
	if still > 0:
		_fail("C4: a chair stood still 4 s, %d time(s)" % still)
	if outside > 0:
		_fail("C4: %d chair-ticks outside the walls" % outside)
	if late > 0:
		_fail("C4: %d chair(s) not in within 110 s" % late)
	if nan > 0:
		_fail("C4: NaN positions")


# ---- BT: the bend table, and each brain alone ----

func _bt() -> void:
	var s0 := Sim.new(1, {})
	var k := {"bend_acc": s0.bend_acc, "radius": s0.radius, "top": s0.top, "drag": s0.drag, "roll": s0.roll}
	var tr := Sim.track("tour")
	var bt: Array = tr["bends"]
	var ace_use := float(Sim.script("ace").get("use", s0.line_use))
	var plans: Array = [Sim.plan("tour", 0.0, k), Sim.plan("tour", s0.line_use, k), Sim.plan("tour", ace_use, k)]
	print("chair_race: BT the tour's %d bends (s from the line; the steered path's least radius and the planned limit: the centre line, use %.2f (the bots), use %.2f (the ace)):" % [
			bt.size(), s0.line_use, ace_use])
	for b in bt.size():
		var bb: Dictionary = bt[b]
		var row := PackedStringArray()
		for pl: Dictionary in plans:
			var st: Array = (pl["bends"] as Array)[b]
			var want := sqrt(s0.bend_acc * float(st[1]))
			if absf(float(st[2]) - want) > 0.05 * want:
				_fail("BT: bend %d's planned limit %.2f m/s is not sqrt(bend_acc x %.2f m) = %.2f" % [b, float(st[2]), float(st[1]), want])
			row.append("%.2f m %.2f m/s" % [float(st[1]), float(st[2])])
		print("chair_race:   %d  s %5.1f to %5.1f  %s%3.0f°  centre r %.2f  |  %s" % [b, fposmod(int(bb["s0"]) * s0.ds, s0.length),
				fposmod(int(bb["s1"]) * s0.ds, s0.length), "+" if float(bb["sign"]) > 0.0 else "-", float(bb["deg"]),
				float(bb["r"]), "  |  ".join(row)])
	print("chair_race: BT the plans' own laps at their caps: %.2f, %.2f, %.2f s" % [float(plans[0]["lap"]), float(plans[1]["lap"]),
			float(plans[2]["lap"])])
	# Each brain alone, three laps: no spin, the wall contacts within its mistakes.
	var rows: Array = []
	for sc in SCRIPTS:
		rows.append([sc, Sim.script(sc), "etat"])
	for lg in Sim.LEAGUES:
		for bb: Dictionary in Sim.table().get("bots", []):
			rows.append(["%s/%s" % [lg, bb["id"]], Sim._with_league(bb, (Sim.table()["leagues"] as Dictionary)[lg]), lg])
	var jobs: Array = []
	for row: Array in rows:
		for sd in 3:
			jobs.append([11 + sd, {"player": row[1], "chairs": 1, "league": row[2]}])
	var res := _many(jobs)
	var line := PackedStringArray()
	for ri in rows.size():
		var row: Array = rows[ri]
		var b: Dictionary = row[1]
		var budget := ceili(float(b.get("mistake", 0.0)) * bt.size() * 3) if not bool(b.get("hold", false)) else 3
		var contacts: Array = []
		var spins := 0
		for sd in 3:
			var r: Dictionary = res[ri * 3 + sd]
			contacts.append(int((r["touches"] as PackedInt32Array)[0]))
			spins += int((r["spins"] as PackedInt32Array)[0])
			if not bool(r["finished"]):
				_fail("BT: %s alone did not finish" % row[0])
		var med := int(_median(contacts))
		line.append("%s %d (%d)" % [row[0], med, budget])
		if spins > 0:
			_fail("BT: %s alone spun %d time(s) in 3 races" % [row[0], spins])
		if med > budget:
			_fail("BT: %s alone touches the walls %d times in 3 laps (median), its mistakes allow %d" % [row[0], med, budget])
	print("chair_race: BT alone, wall contacts in 3 laps (median of 3; budget): " + ", ".join(line))


# ---- B1: the laps alone ----

func _b1() -> void:
	var jobs: Array = []
	for sc in SCRIPTS:
		for sd in B1_SEEDS:
			jobs.append([1 + sd, {"player": Sim.script(sc), "chairs": 1}])
	for sc in ["ace", "decent", "hold"]:
		jobs.append([1, {"player": Sim.script(sc), "chairs": 1, "feel": "roll"}])
	var res := _many(jobs)
	var line := PackedStringArray()
	for si in SCRIPTS.size():
		var sc: String = SCRIPTS[si]
		var laps: Array = []
		var worst_walls := 0
		var spins := 0
		for sd in B1_SEEDS:
			var r: Dictionary = res[si * B1_SEEDS + sd]
			laps.append(float(r["time"]) / 3.0 if bool(r["finished"]) else INF)
			worst_walls = maxi(worst_walls, int((r["walls"] as PackedInt32Array)[0]))
			spins += int((r["spins"] as PackedInt32Array)[0])
		var per := _median(laps)
		_solo[sc] = per
		var band: Array = B1[sc]
		line.append("%s %.2f (%.1f to %.1f)" % [sc, per, float(band[0]), float(band[1])])
		if per < float(band[0]) or per > float(band[1]):
			_fail("B1: %s laps alone in %.2f s, band %.1f to %.1f" % [sc, per, float(band[0]), float(band[1])])
		if sc == "hold" and (worst_walls > 3 or spins > 0):
			_fail("B1: hold-only hits a wall %d times in 3 laps (one a lap at most) and spins %d" % [worst_walls, spins])
	print("chair_race: B1 laps alone, s (median of %d, the 3-lap race over 3): %s" % [B1_SEEDS, "; ".join(line)])
	var lead := float(_solo["decent"]) - float(_solo["ace"])
	if lead < B1_ACE_LEAD:
		_fail("B1: the ace laps only %.2f s under decent, want %.1f" % [lead, B1_ACE_LEAD])
	var roll := PackedStringArray()
	for k in 3:
		var r: Dictionary = res[SCRIPTS.size() * B1_SEEDS + k]
		roll.append("%s %s" % [["ace", "decent", "hold"][k], "%.2f" % (float(r["time"]) / 3.0) if bool(r["finished"]) else "no finish"])
	print("chair_race: B1 the roll feel (frozen, printed only): " + ", ".join(roll))


# ---- B2: the ace's skill budget ----

func _b2() -> void:
	var ace := Sim.script("ace")
	var cases := {
		"base": [ace, {}],
		"rhythm": [_with(ace, {"rhythm": 0.6}), {}],
		"centre": [_with(ace, {"use": 0.0}), {}],
		"pads": [ace, {"pad_boost": 0.0}],
		"start": [_with(ace, {"react": 0.3}), {}],
		"kick_turn": [_with(ace, {"kick_turn": false}), {"kick_turn": 0.0}],
	}
	var jobs: Array = []
	for key: String in cases:
		for sd in B1_SEEDS:
			jobs.append([1 + sd, {"player": (cases[key] as Array)[0], "chairs": 1, "tune": (cases[key] as Array)[1]}])
	var res := _many(jobs)
	var med := {}
	var ci := 0
	for key: String in cases:
		var t: Array = []
		for sd in B1_SEEDS:
			var r: Dictionary = res[ci * B1_SEEDS + sd]
			t.append(float(r["time"]) if bool(r["finished"]) else INF)
		med[key] = _median(t)
		ci += 1
	var line := PackedStringArray()
	for key: String in B2:
		var d := float(med[key]) - float(med["base"])
		if key != "start":
			d /= 3.0
		var unit := "s a race" if key == "start" else "s a lap"
		line.append("%s %+.2f %s (want %.2f+)" % [key, d, unit, float(B2[key])])
		if d < float(B2[key]):
			_fail("B2: the ace without '%s' loses only %.2f %s, want %.2f or more" % [key, d, unit, float(B2[key])])
	print("chair_race: B2 the ace alone, one skill taken away: " + "; ".join(line))


# ---- B3: never lifting, riding the wall ----

func _b3() -> void:
	var jobs: Array = []
	for sd in B1_SEEDS:
		jobs.append([1 + sd, {"player": Sim.script("nolift"), "chairs": 1}])
	for sd in B1_SEEDS:
		jobs.append([1 + sd, {"player": Sim.script("slider"), "chairs": 1}])
	jobs.append([1, {"player": Sim.script("wallrider"), "chairs": 1}])
	var n_r := mini(seeds, 40) if not full else seeds
	for k in n_r:
		jobs.append([600 + k, {"player": Sim.script("wallrider")}])
	var res := _many(jobs)
	var laps: Array = []
	var contacts: Array = []
	var slide: Array = []
	for sd in B1_SEEDS:
		var r: Dictionary = res[sd]
		laps.append(float(r["time"]) / 3.0 if bool(r["finished"]) else INF)
		contacts.append(int((r["touches"] as PackedInt32Array)[0]) / 3.0)
		var q: Dictionary = res[B1_SEEDS + sd]
		slide.append(float(q["time"]) / 3.0 if bool(q["finished"]) else INF)
	var nl := _median(laps)
	var nc := _median(contacts)
	var sl := _median(slide)
	var dec := float(_solo.get("decent", INF))
	var ace := float(_solo.get("ace", INF))
	print("chair_race: B3 never-lift, naive: %.2f s a lap, %.1f wall contacts a lap; the slide-braker %.2f; decent (lifts) %.2f, ace %.2f" % [
			nl, nc, sl, dec, ace])
	if nc < B3_CONTACTS:
		_fail("B3: the naive never-lift touches the walls %.1f times a lap, want %.1f or more" % [nc, B3_CONTACTS])
	if nl - ace < B3_ACE:
		_fail("B3: the naive never-lift is only %.2f s a lap slower than the ace, want %.1f or more" % [nl - ace, B3_ACE])
	if sl - dec > B3_SLIDE:
		_fail("B3: the slide-braker laps %.2f s behind the lifting decent script, want %.1f at most (critique-2 item 5)" % [sl - dec, B3_SLIDE])
	var at := 2 * B1_SEEDS
	var solo: Dictionary = res[at]
	var sixth := 0
	for k in n_r:
		if int((res[at + 1 + k] as Dictionary)["place"]) == 6:
			sixth += 1
	var hold_lap := float(_solo.get("hold", 0.0))
	print("chair_race: B3 the wall-rider alone %s, hold-only %.2f s a lap; sixth in %d of %d races" % [
			"%.2f s a lap" % (float(solo["time"]) / 3.0) if bool(solo["finished"]) else "no finish in the cap", hold_lap, sixth, n_r])
	if bool(solo["finished"]) and float(solo["time"]) / 3.0 <= hold_lap:
		_fail("B3: the wall-rider is not slower than hold-only")
	if sixth * 100 < 90 * n_r:
		_fail("B3: the wall-rider is sixth in %d of %d, want 90 %%" % [sixth, n_r])


# ---- B4 the table, B5 the bots alone, B7 close (and B6's place changes, B10's race length) ----

var _decent_etat := INF


func _b4() -> void:
	var leagues: Array = Sim.LEAGUES if full else ["gentle", "etat"]
	var slack := 0.0 if full else QUICK_SLACK
	print("chair_race: B4 the table, %d seeds a cell, the tour, the kick feel, no items or hazards%s" % [seeds,
			"" if full else " (quick: two cells fail %d points outside their band)" % int(QUICK_SLACK)])
	print("chair_race:   league  script    win %   podium %   5th-6th %   median s   place changes   margin s")
	for lg: String in leagues:
		var scripts: Array = SCRIPTS if full else ["decent"]
		var jobs: Array = []
		for sc: String in scripts:
			for k in seeds:
				jobs.append([1000 + k, {"player": Sim.script(sc), "league": lg}])
		var res := _many(jobs)
		var ace_med := INF
		for si in scripts.size():
			var sc: String = scripts[si]
			var wins := 0
			var pod := 0
			var back := 0
			var times: Array = []
			var changes: Array = []
			var leads: Array = []
			var close := 0
			for k in seeds:
				var r: Dictionary = res[si * seeds + k]
				var p := int(r["place"])
				wins += 1 if p == 1 else 0
				pod += 1 if p <= 3 else 0
				back += 1 if p >= 5 else 0
				if bool(r["finished"]):
					times.append(float(r["time"]))
				changes.append(int(r["changes"]))
				var mg := _margins(r)
				if p == 1 and mg.y < INF:
					leads.append(mg.y)
				if mg.x < 1.0:
					close += 1
			var w := wins * 100.0 / seeds
			var pd := pod * 100.0 / seeds
			var bk := back * 100.0 / seeds
			var med := _median(times)
			if sc == "ace":
				ace_med = med
			if sc == "decent" and lg == "etat":
				_decent_etat = med
			print("chair_race:   %-7s %-8s %5.0f %10.0f %11.0f %10.1f %15d %10s" % [lg, sc, w, pd, bk, med, int(_median(changes)),
					"%.2f" % _median(leads) if not leads.is_empty() else "-"])
			var band: Dictionary = (B4.get(lg, {}) as Dictionary).get(sc, {})
			if band.has("win") and (w < float(band["win"][0]) - slack or w > float(band["win"][1]) + slack):
				_fail("B4: %s %s wins %.0f %%, band %d to %d" % [lg, sc, w, band["win"][0], band["win"][1]])
			if band.has("pod") and (pd < float(band["pod"][0]) - slack or pd > float(band["pod"][1]) + slack):
				_fail("B4: %s %s is on the podium %.0f %%, band %d to %d" % [lg, sc, pd, band["pod"][0], band["pod"][1]])
			if band.has("back") and bk < float(band["back"]) - slack:
				_fail("B4: %s %s is fifth or sixth %.0f %%, want %d+" % [lg, sc, bk, band["back"]])
			if not full:
				continue
			# B7 close, B6 the place changes.
			if lg == "gentle" and sc == "decent":
				var ml := _median(leads)
				# Moved in 13.6: 3.5 at most (B4 puts the gentle field at the clumsy hand's pace, 3.8 s
				# behind the decent one, so decent's wins there are by about 3 s).
				if leads.is_empty() or ml < 0.5 or ml > 3.5:
					_fail("B7: decent's median winning margin in gentle is %.2f s, want 0.5 to 3.5" % ml)
			if lg == "etat" and sc == "decent":
				if close * 100 < 40 * seeds:
					_fail("B7: %d of %d of decent's ETAT races end under 1.0 s from the next place, want 40 %%" % [close, seeds])
				if _median(changes) < 4:
					_fail("B6: decent's place changes %d times in the median ETAT race, want 4+" % int(_median(changes)))
		if full:
			_b5(lg, ace_med)


## B5: the bots alone in a league.
func _b5(lg: String, ace_med: float) -> void:
	var jobs: Array = []
	for k in seeds:
		jobs.append([3000 + k, {"parked": true, "league": lg}])
	var res := _many(jobs)
	var fin := {}
	var wins := {}
	var pods := {}
	var spins := {}
	for r: Dictionary in res:
		for i in range(1, 6):
			var id: String = r["ids"][i]
			if not fin.has(id):
				fin[id] = []
			(fin[id] as Array).append(float(r["finish"][i]) if float(r["finish"][i]) >= 0.0 else 999.0)
			wins[id] = int(wins.get(id, 0)) + (1 if int(r["places"][i]) == 1 else 0)
			pods[id] = int(pods.get(id, 0)) + (1 if int(r["places"][i]) <= 3 else 0)
			spins[id] = int(spins.get(id, 0)) + int((r["spins"] as PackedInt32Array)[i])
	var lo := INF
	var hi := -INF
	var tens := 0
	var line := PackedStringArray()
	for id: String in fin:
		var m := _median(fin[id])
		lo = minf(lo, m)
		hi = maxf(hi, m)
		var share := int(wins[id]) * 100.0 / seeds
		tens += 1 if share >= 10.0 else 0
		line.append("%s %.1f s, wins %.0f %%, podium %.0f %%" % [id, m, share, int(pods[id]) * 100.0 / seeds])
		if share > 50.0:
			_fail("B5: %s: %s wins %.0f %% of the bots' races, want 50 at most" % [lg, id, share])
	print("chair_race: B5 %s, the bots alone: %s; spread %.1f s" % [lg, "; ".join(line), hi - lo])
	if hi - lo < 5.0 or hi - lo > 9.0:
		_fail("B5: %s: the bots' medians spread %.1f s, want 5 to 9" % [lg, hi - lo])
	# Moved in 13.6: in gentle two (B4's hold podium there needs three bots at the held gear's pace).
	var want_tens := 2 if lg == "gentle" else 3
	if tens < want_tens:
		_fail("B5: %s: %d bots win 10 %% or more, want %d" % [lg, tens, want_tens])
	# Moved in 13.6: Bożena's podium share comes from the others' crashes, and the crashes come with
	# PR 2b's items and hazards; in 2a she must hold her line: never spun.
	if int(spins.get("bozena", 0)) > 0:
		_fail("B5: %s: Bożena spun %d time(s), want none" % [lg, int(spins.get("bozena", 0))])
	# Moved in 13.6: ZARZĄD is where the best bot meets the ace (B4 there wants the ace to win 35 to
	# 55 %), so the 1.5 s gap holds below it only.
	if lg != "zarzad" and lo - ace_med < 1.5:
		_fail("B5: %s: the best bot's median %.1f s is %.1f s behind the ace's %.1f, want 1.5+" % [lg, lo, lo - ace_med, ace_med])


# ---- RB: no rubber band ----

func _rb() -> void:
	var n := mini(seeds, 40) if not full else seeds
	var off := {"tow_kick": 1.0, "tow_top": 0.0}
	var jobs: Array = []
	for k in n:
		jobs.append([3000 + k, {"parked": true, "tune": off}])
		jobs.append([3000 + k, {"player": Sim.script("ace"), "tune": off}])
	var res := _many(jobs)
	var alone := {}
	var with_ace := {}
	for k in n:
		var a: Dictionary = res[2 * k]
		var c: Dictionary = res[2 * k + 1]
		for i in range(1, 6):
			var id: String = a["ids"][i]
			if not alone.has(id):
				alone[id] = []
				with_ace[id] = []
			(alone[id] as Array).append(float(a["finish"][i]))
			(with_ace[id] as Array).append(float(c["finish"][i]))
	var line := PackedStringArray()
	for id: String in alone:
		var ma := _median(alone[id])
		var mc := _median(with_ace[id])
		line.append("%s %.1f / %.1f" % [id, ma, mc])
		if ma > 0.0 and mc > 0.0 and absf(mc - ma) / ma > 0.02:
			_fail("RB: %s's median is %.1f s alone and %.1f s with the ace racing (over 2 %%: a speed tied to the player?)" % [id, ma, mc])
	print("chair_race: RB each bot's median, the player parked / the ace racing (%d seeds, ETAT, no slipstream): %s" % [n, ", ".join(line)])


# ---- B6: a race, not a queue ----

func _b6() -> void:
	if not full:
		return
	var passed := [0, 0]
	var n := seeds
	var lock := Mutex.new()
	var one := func(k: int) -> void:
		var s := Sim.new(4000 + k, {"player": Sim.script("decent"), "grid": ["olek", "bozena", "aga", "brajan", "marek"]})
		s.keep_events = false
		var b := s.ids.find("brajan")
		var got := [false, false]
		while s.phase != Sim.DONE and s.laps_done[0] < 2:
			s.tick()
			for lap in 2:
				if not got[lap] and s.laps_done[0] <= lap and s.dist[0] > s.dist[b]:
					got[lap] = true
		lock.lock()
		for lap in 2:
			passed[lap] += 1 if got[lap] else 0
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(one, n, -1, true, "chair pass")
	WorkerThreadPool.wait_for_group_task_completion(task)
	print("chair_race: B6 the decent script from behind Brajan passes him within a lap in %d of %d, within two in %d" % [passed[0], n, passed[1]])
	# 13.2's band, within one lap (13.6: met once a pass goes PASS_W wide and waits for a straight).
	if passed[0] * 100 < 80 * n:
		_fail("B6: the decent script passes Brajan within a lap in %d of %d, want 80 %%" % [passed[0], n])


# ---- RH: the rhythm pays on the stride ----

## Chair 0 alone, kicked straight ahead every `period` s (the kick step only: no track, no walls); its
## mean speed over the last 10 s of 20.
func _cadence(period: float) -> float:
	var s := Sim.new(1, {"chairs": 1})
	while s.phase == Sim.GRID:
		s.tick()
	s.head[0] = 0.0
	s.vel[0] = Vector2(s.roll, 0.0)
	s.spd[0] = s.roll
	s.stride_t[0] = s.stride
	var every := roundi(period * Sim.HZ)
	var sum := 0.0
	var n := 20 * Sim.HZ
	for k in n:
		s._kick_step(0, 0.0, k % every == 0, k % every == 0)
		if k >= n / 2:
			sum += s.spd[0]
	return sum / (n - n / 2)


func _rh() -> void:
	var s := Sim.new(1, {"chairs": 1})
	var on := _cadence(s.stride)
	var early := _cadence(s.stride - 0.09)
	var late := _cadence(s.stride + 0.11)
	print("chair_race: RH taps alone on a straight: on the stride %.2f m/s, 0.09 s early %.2f, 0.11 s late %.2f (on the stride 0.3+ over both)" % [
			on, early, late])
	if on - early < 0.3 or on - late < 0.3:
		_fail("RH: taps on the stride hold %.2f m/s, 0.09 s early %.2f, 0.11 s late %.2f: the stride does not pay 0.3 more" % [on, early, late])


# ---- KQ: no queue at the kitchen ----

func _kq() -> void:
	var n := mini(seeds, 40) if not full else seeds
	var tk: Array = []
	tk.resize(n)
	var one := func(k: int) -> void:
		var s := Sim.new(5000 + k, {"player": Sim.script("decent"), "league": "etat"})
		s.keep_events = false
		var t_in := [INF, INF]
		var t_out := [INF, INF]
		while s.phase != Sim.DONE and s.laps_done[0] < 2:
			s.tick()
			if s.phase != Sim.RACE:
				continue
			var lap := s.laps_done[0]
			var u := s.dist[0] - lap * s.length
			if u >= 85.0 and t_in[lap] == INF:
				t_in[lap] = s.race_t
			if u >= 126.0 and t_out[lap] == INF:
				t_out[lap] = s.race_t
		tk[k] = (t_out[0] - t_in[0]) - (t_out[1] - t_in[1])
	var task := WorkerThreadPool.add_group_task(one, n, -1, true, "chair kitchen")
	WorkerThreadPool.wait_for_group_task_completion(task)
	var ok := 0
	for d: float in tk:
		ok += 1 if d <= 1.5 else 0
	print("chair_race: KQ the decent script's lap-1 kitchen against lap 2 (ETAT, %d seeds): median %+.2f s, at most 1.5 s over in %d" % [
			n, _median(tk), ok])
	if ok * 100 < 80 * n:
		_fail("KQ: the decent script's lap-1 kitchen is 1.5 s over its lap 2 in %d of %d races, want 80 %% within" % [n - ok, n])


# ---- B10: the length ----

func _b10() -> void:
	var again := Match.RESULT_AFTER + 3.0 * float((Sim.table()["tune"] as Dictionary).get("count_rematch", 0.5))
	print("chair_race: B10 decent's median ETAT race %.1f s (58 to 66); AGAIN to GO %.1f s (5 at most)" % [_decent_etat, again])
	if _decent_etat < 58.0 or _decent_etat > 66.0:
		_fail("B10: decent's median ETAT race is %.1f s, want 58 to 66" % _decent_etat)
	if again > 5.0:
		_fail("B10: AGAIN to GO takes %.1f s, want 5 at most" % again)


# ---- C11: the view ----

func _c11() -> void:
	for c: Array in [[Vector2(2532, 1170), 3.0], [Vector2(2048, 1536), 2.0]]:
		var size: Vector2 = c[0]
		var p := float(c[1])
		var z := Match.zones(size, p)
		var safe := _safe(size)
		var names: Array = z.keys()
		for k: String in names:
			var r: Rect2 = z[k]
			if r.size.x < 44.0 * p - 0.01 or r.size.y < 44.0 * p - 0.01:
				_fail("C11: at %s the %s zone is %.0f x %.0f pt, under 44" % [size, k, r.size.x / p, r.size.y / p])
			if not safe.grow(0.5).encloses(r):
				_fail("C11: at %s the %s zone leaves the safe area: %s" % [size, k, r])
		for i in names.size():
			for j in range(i + 1, names.size()):
				if (z[names[i]] as Rect2).grow(-0.5).intersects((z[names[j]] as Rect2).grow(-0.5)):
					_fail("C11: at %s the %s and %s zones overlap" % [size, names[i], names[j]])
	var old := root.size
	root.size = Vector2i(2532, 1170)
	for track in Sim.TRACKS:
		var v := Match.new()
		root.add_child(v)
		v.track = track
		v.auto = "decent"
		var top := 0
		var top_at := ""
		var card := 0
		v.start(21)
		var got := [0]
		v.finished.connect(func(_r: Dictionary) -> void: got[0] += 1)
		v.auto = ""
		var frames := 0
		while v.inside and frames < 9000:
			# The thumbs' first seconds: the hints and no auto driver.
			if frames == 300:
				v.sim.brain[0] = Sim.script("decent")
			v._process(1.0 / 60.0)
			frames += 1
			if v.inside and v.sim.phase == Sim.DONE and v._done_t >= Match.RESULT_AFTER:
				# The card: drawn once, then the viewport holds it (no rects a frame).
				card = maxi(card, v.count_rects())
				if frames % 5 == 0 and not v.frozen:
					_fail("C11: the card is still redrawn every frame on the %s" % track)
			elif v.inside and frames % 5 == 0:
				var r := v.count_rects()
				if r > top:
					top = r
					top_at = "the grid" if v.sim.phase == Sim.GRID else "the race at %.1f s" % v.sim.race_t
			if v.sim != null and v.sim.phase == Sim.DONE and v._done_t > 1.0:
				break
		if v.sim == null or v.sim.phase != Sim.DONE or got[0] != 1:
			_fail("C11: the %s race did not reach its card (finished %d)" % [track, got[0]])
		if top > RECT_BUDGET:
			_fail("C11: %d rects in one frame on the %s (%s), the budget is %d" % [top, track, top_at, RECT_BUDGET])
		if v.W != 467:
			_fail("C11: the canvas is %d wide at 2532x1170, want 467" % v.W)
		print("chair_race: C11 the %s: at most %d rects a frame (%s); the card %d rects once" % [track, top, top_at, card])
		# AGAIN from the card: a new race at the short countdown.
		v._again()
		if v.sim == null or v.sim.phase != Sim.GRID or absf(v.sim.count_step - v.sim.count_rematch) > 1e-6:
			_fail("C11: AGAIN did not start a rematch")
		v.leave()
		if v.inside or v.is_processing():
			_fail("C11: the ✕ did not close the view")
		v.queue_free()
	root.size = old


func _safe(size: Vector2) -> Rect2:
	return preload("res://scripts/screen_points.gd").measure(size)["safe"]


# ---- C13: the camera ----

func _c13() -> void:
	for c: Array in [[Vector2(2532, 1170), 3.0], [Vector2(2048, 1536), 2.0]]:
		var size: Vector2 = c[0]
		var p := float(c[1])
		var w := Match.canvas_w(size)
		var view := Vector2(w, Match.H) / Match.ZOOM_DEFAULT
		var shadows := Match.shadows_m(size, p, Match.ZOOM_DEFAULT)
		for track in Sim.TRACKS:
			var s := Sim.new(1, {"player": Sim.script("decent"), "chairs": 1, "track": track})
			s.keep_events = false
			var box := Match.plate_box(track)
			var cam := s.pos[0]
			var ticks := 0
			var good := 0
			var under := 0
			while s.phase != Sim.DONE:
				s.tick()
				cam = Match.cam(cam, s.pos[0], s.vel[0], Sim.DT, box, view, shadows)
				if s.phase == Sim.GRID or s.spd[0] < 1.0:
					continue
				ticks += 1
				if Match.look_ahead(cam, s.pos[0], s.vel[0], view) >= 1.3:
					good += 1
				var tl := cam - view * 0.5
				for q: Vector2 in [s.pos[0], s.pos[0] + s.vel[0]]:
					var at := q - tl
					for r in shadows:
						if r.has_point(at):
							under += 1
			var share := good * 100.0 / maxf(ticks, 1)
			print("chair_race: C13 %s at %s: look-ahead 1.3 s+ on %.0f %% of ticks; %d ticks with the chair or its next second under a thumb" % [track, size, share, under])
			if under > 0:
				_fail("C13: on the %s at %s the chair or its point 1 s ahead sat under a thumb %d tick(s)" % [track, size, under])
			# B10: the tour's look-ahead fails under 95 %; the oval's is printed only.
			if share < 95.0 and track == "tour":
				_fail("B10/C13: on the tour at %s the look-ahead is 1.3 s+ on %.0f %% of ticks (want 95)" % [size, share])


# ---- K: the activity on the kit ----

## Play and close a race through the kit, including the real world gate and HUD cooldowns.
func _kit() -> void:
	var o := ChairRace.parse("gp:bot:seed:7:feel:roll:steer:point:track:oval:zoom:30:league:staz")
	if not (bool(o.get("go")) and bool(o.get("bot")) and int(o.get("seed")) == 7 and o.get("feel") == "roll"
			and o.get("steer") == "point" and o.get("track") == "oval" and float(o.get("zoom")) == 20.0 and o.get("league") == "staz"):
		_fail("K: --chairs parse gave %s" % o)
	if not ChairRace.parse("").is_empty() or not ChairRace.parse("0").is_empty():
		_fail("K: an empty or 0 flag should start nothing")
	# The DEV page's ladder: gentle until a win, STAŻ until a podium, ETAT until a win; never down.
	for c: Array in [["gentle", 2, true, "gentle"], ["gentle", 1, true, "staz"], ["gentle", 1, false, "gentle"],
			["staz", 3, true, "etat"], ["staz", 4, true, "staz"], ["etat", 2, true, "etat"], ["etat", 1, true, "zarzad"],
			["zarzad", 6, true, "zarzad"]]:
		var got := ChairRace.next_league(str(c[0]), int(c[1]), bool(c[2]))
		if got != str(c[3]):
			_fail("K: after P%d in %s the ladder gives %s, want %s" % [int(c[1]), c[0], got, c[3]])
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	root.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var hud := Hud.new()
	var wallet := Fakes.Wallet.new()
	var map := Fakes.FlatMap.new()
	var car := Main.Car.new()
	for node: Node in [hud, wallet, map, car]:
		world.add_child(node)
	var drawn := [true]
	var in_air := [false]
	var ctx := GameCtx.new()
	ctx.flags = {"chairs_flag": "gp:bot:seed:5", "chairs_log": false, "solo_site": "", "autopilot": false}
	ctx.hud = hud
	ctx.wallet = wallet
	ctx.map = map
	ctx.world = world
	ctx.city_drawn = func(on: bool) -> void: drawn[0] = on
	ctx.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, in_air[0]]
	ctx.hour = func() -> float: return 12.0
	var a := ChairRace.new()
	if not a.install(ctx):
		_fail("K: install refused a plain flag")
		return
	a._car_body = car
	world.add_child(a)
	a.setup(world)
	a.set_process(false)
	if a.race_view.get_parent() != hud.get_parent():
		_fail("K: the race view is not beside the HUD (the city's SubViewport stops drawing while it plays)")
	var main := Main.new()
	main.hud = hud
	main.car = car
	main._started = true
	main.moments = Main.CameraShots.new()
	var director: Activities = main.activities
	director.world_free = main._world_free
	director.player_world_block = main._free_block.bind(false, true, true)
	director.finished = hud.messages.finished
	director.add(a)
	# PT-72: a real blocker can expire a DEV request, and a press from the air is refused.
	main.moments.state = Main.CameraShots.OPEN
	a._ask_in()
	a._idle_tick(21.0)
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: a stale request started after 20 seconds")
	in_air[0] = true
	a._ask_in()
	in_air[0] = false
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: an airborne request started after landing")
	hud.messages.tick(60.0, Messages.FREE)
	hud.show_card("Card", "", PackedStringArray(["OK"]), Color.WHITE)
	hud.visible = false
	a._ask_in()
	hud.visible = true
	a._idle_tick(0.1)
	hud._relayout()
	var words := Sim.ui("start_queued")
	if not a.idle() or a.start_blocker.call() != "a card or a rescue call is up" or not hud._toast_box.is_visible_in_tree() \
			or hud._toast.text != Lang.pick(str(words[0]), str(words[1])):
		_fail("PT-72: the blocked DEV press did not wait and show its queue toast when the HUD returned")
	hud.hide_card()
	main.moments.state = Main.CameraShots.OPEN
	hud.messages.tick(19.0, Messages.FREE)
	a._idle_tick(19.0)
	if not a.idle() or a.start_blocker.call() != "loading, camera moment or chase" or hud.messages.spaced() or director.may_start(a):
		_fail("PT-72: the queued start crossed the camera gate or the card cooldown was missing")
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.inside() or hud.visible or car.process_mode != Node.PROCESS_MODE_DISABLED or drawn[0]:
		_fail("K: inside: the HUD, the car's process or the city's 3D still on")
	var frames := 0
	while a.phase == a.Phase.RUN and frames < 9000:
		a.race_view._process(1.0 / 60.0)
		frames += 1
	if a.phase != a.Phase.IDLE or not hud.visible or car.process_mode != Node.PROCESS_MODE_INHERIT or not drawn[0]:
		_fail("K: after the race: phase %d, HUD %s, the city %s" % [a.phase, hud.visible, drawn[0]])
	if not hud.messages.quiet() or director.may_start(a):
		_fail("PT-72: finishing did not hold the automatic offers")
	a._ask_in()
	if not a.inside():
		_fail("PT-72: the DEV press waited for the finish cooldown")
	a.finish()
	main.moments.state = Main.CameraShots.OPEN
	a._flag_start_pending = true  # the flag's timer has elapsed
	a._idle_tick(0.1)
	if not a.idle():
		_fail("PT-72: the flag started during the opening")
	main.moments.state = Main.CameraShots.IDLE
	a._idle_tick(0.1)
	if not a.inside():
		_fail("PT-72: the due flag did not start after the camera released control")
	a.finish()
	main.moments.free()
	main.free()
	ctx.flags = {"chairs_flag": "0", "chairs_log": false, "solo_site": "", "autopilot": false}
	var b := ChairRace.new()
	if b.install(ctx):
		_fail("K: --chairs=0 should keep it out")
	b.free()
	print("chair_race: PT-72 card spacing, finish quiet, DEV queue, flag camera hold, expiry and air refusal checked")
	print("chair_race: K the activity: in, a race of %d frames to its card, out" % frames)
	vp.queue_free()
