extends SceneTree
## Open Space Grand Prix's grey box (docs/design/chair-race.md section 11, as changed by the critique of
## 2026-11-30): chair_sim.gd's rules, chair_race.json, chair_match.gd's view budget, zones and camera,
## and chair_race.gd on the activity kit with fakes.gd's stand-ins. Prints `chair_race: OK` and exits 0,
## or each problem and its count and exits 1. A balance number outside its band is a
## `chairrace: WARN ...` line (the bands are the first run's, frozen here; F's phone session moves them).
##
##   C1  the same seed and inputs give the same state after every tick (3 seeds, both feels);
##   C2  both tracks: closed, their length, no radius under 3.0 m, half-width 1.5 m or more, the walls
##       never cross, the grid on the track; the tour: three bends or more under 0.8 of top speed, a
##       stretch of 25 m or more with none; prints each bend's radius;
##   C3  the scripted players' lap times alone (hold, clumsy, decent, ace) in that order, ace fastest;
##   C4  40 races of six run to the end with the decent script: everyone in inside 110 s, nobody's
##       distance stands still 4 s, nobody outside the walls (0.05 m), no NaN;
##   T   the table (critique 3.4): win, podium and median time per script over 100 seeds (ETAT, the tour,
##       the kick feel), each against its band; the bots alone (each win share, the spread of medians);
##       no rubber band (each bot's median with the player parked and with the ace racing within 2 %);
##   C6  no input at all: never outside the walls, the race ends at the cap;
##   C7  10,000 chairs thrown at the walls at up to 12 m/s: none outside after a tick, a spin exactly
##       when the speed into the wall is over spin_normal, the nose within 15° of the track after it;
##       the wall-rider (full lock, KICK held) slower than hold-only and sixth in 90 % (WARN);
##   C8  the start: perfect, good, late, too early (a wheel-spin), a thumb held through the lights;
##   C9  the data: every ui pair in both languages, no brand_denylist.json entry, `bank` set and its
##       value nowhere else in game/data;
##   C11 the view: at most 300 rects a frame at the grid and mid-race, the card drawn once and then held; the zones 44 pt or more, apart,
##       inside the safe area on a 19.5:9 and a 4:3 screen;
##   C13 the camera: over a lap of the decent script the look-ahead is 1.3 s or more on 95 % of ticks
##       (WARN under), and the chair and its point 1 s ahead never in a thumb shadow, on both screens;
##   K   chair_race.gd on the kit: the HUD aside, the car's process off, the city's 3D off, a race played
##       by the decent script to its card, then all of it back; `parse` of the flag and PT-72's DEV start;
##   W   the never-lift script and the pass behind Brajan (critique items 2 and 11): printed, WARN.
## The run time is printed (critique item 9).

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

## The table's seeds a script: 40 in tools/verify.sh (about 35 s); `-- --seeds=100` for the full table.
const SEEDS_DEFAULT := 40
const RECT_BUDGET := 300
## The table's bands, set from the first run (2026-11-30) and frozen: [win lo, win hi, podium lo,
## podium hi] in %, each at least 20 points wide (critique 3.4).
const BANDS := {
	"hold": [0, 20, 0, 20],
	"clumsy": [0, 20, 0, 20],
	"decent": [0, 20, 0, 30],
	"ace": [65, 100, 85, 100],
}

var seeds := SEEDS_DEFAULT
var _problems := 0
var _warns: PackedStringArray = []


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
	var t0 := Time.get_ticks_msec()
	var times := PackedStringArray()
	for part: Array in [["C9", _c9], ["C2", _c2], ["C1", _c1], ["C8", _c8], ["C7", _c7], ["C6", _c6], ["C3", _c3],
			["C4", _c4], ["table", _table], ["W", _extra], ["C11", _c11], ["C13", _c13], ["K", _kit]]:
		var t := Time.get_ticks_msec()
		(part[1] as Callable).call()
		times.append("%s %.1f" % [part[0], (Time.get_ticks_msec() - t) / 1000.0])
	print("chair_race: section times (s): " + ", ".join(times))
	print("chair_race: run time %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	for w in _warns:
		print("chairrace: WARN " + w)
	if _problems == 0:
		print("chair_race: OK")
		quit(0)
	else:
		print("chair_race: %d problem(s)" % _problems)
		quit(1)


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
	for k in ["title", "place", "lap", "coffee", "go", "last_lap", "finish", "dev_button", "start_queued"]:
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
	var hold: Array = []
	var rider: Array = []
	var sixth := 0
	var n := 40
	for k in n:
		hold.append(Sim.play(600 + k, {"player": Sim.script("hold")})["race_t"])
		var r := Sim.play(600 + k, {"player": Sim.script("wallrider")})
		rider.append(float(r["race_t"]))
		if int(r["place"]) == 6:
			sixth += 1
	var solo_hold := Sim.play(1, {"player": Sim.script("hold"), "chairs": 1})
	var solo_rider := Sim.play(1, {"player": Sim.script("wallrider"), "chairs": 1})
	var ok := not bool(solo_rider["finished"]) or float(solo_rider["time"]) > float(solo_hold["time"])
	if not ok:
		_fail("C7: the wall-rider (%.1f s) is not slower than hold-only (%.1f s)" % [float(solo_rider["time"]), float(solo_hold["time"])])
	print("chair_race: C7 wall-rider alone %s, hold-only alone %.1f s; the rider sixth in %d of %d races" % [
			"%.1f s" % float(solo_rider["time"]) if bool(solo_rider["finished"]) else "no finish in the cap",
			float(solo_hold["time"]), sixth, n])
	if sixth * 100 < 90 * n:
		_warn("C7: the wall-rider is sixth in %d of %d, want 90 %%" % [sixth, n])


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


# ---- C3: the scripts' laps ----

var _solo := {}


func _c3() -> void:
	var line := PackedStringArray()
	for feel in Sim.FEELS:
		var prev := 0.0
		for sc in ["ace", "decent", "clumsy", "hold"]:
			var r := Sim.play(1, {"player": Sim.script(sc), "chairs": 1, "feel": feel})
			var laps: PackedFloat64Array = r["laps"]
			if not bool(r["finished"]) or laps.size() != 3:
				_fail("C3: %s alone did not finish (%s)" % [sc, feel])
				continue
			var per := float(r["time"]) / 3.0
			if feel == "kick":
				_solo[sc] = per
				if per < prev - 0.05:
					_fail("C3: %s laps faster (%.2f s) than a better hand (%.2f s)" % [sc, per, prev])
				prev = per
			line.append("%s %s %.2f s/lap (walls %d)" % [feel, sc, per, int((r["walls"] as PackedInt32Array)[0])])
	print("chair_race: C3 alone: " + "; ".join(line))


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


# ---- the table (critique 3.4) ----

func _table() -> void:
	print("chair_race: the table, %d seeds a script, ETAT, the tour, the kick feel" % seeds)
	print("chair_race:   script   win %   podium %   median s   lap alone s")
	for sc in ["hold", "clumsy", "decent", "ace"]:
		var wins := 0
		var pod := 0
		var times: Array = []
		for k in seeds:
			var r := Sim.play(1000 + k, {"player": Sim.script(sc)})
			if int(r["place"]) == 1:
				wins += 1
			if int(r["place"]) <= 3:
				pod += 1
			if bool(r["finished"]):
				times.append(float(r["time"]))
		times.sort()
		var med := "%.1f" % float(times[times.size() / 2]) if not times.is_empty() else "-"
		print("chair_race:   %-8s %5d %10d %10s %13.2f" % [sc, wins * 100 / seeds, pod * 100 / seeds, med, float(_solo.get(sc, 0.0))])
		var b: Array = BANDS[sc]
		var w := wins * 100.0 / seeds
		var p := pod * 100.0 / seeds
		if w < float(b[0]) or w > float(b[1]) or p < float(b[2]) or p > float(b[3]):
			_warn("table: %s wins %.0f %% (band %d-%d), podium %.0f %% (band %d-%d)" % [sc, w, b[0], b[1], p, b[2], b[3]])
	# The bots alone, and with the ace racing: no rubber band.
	var alone := {}
	var with_ace := {}
	var wins_b := {}
	var n := 40
	for k in n:
		var a := Sim.play(3000 + k, {"parked": true})
		var c := Sim.play(3000 + k, {"player": Sim.script("ace"), "to_end": true})
		for i in range(1, 6):
			var id: String = a["ids"][i]
			if not alone.has(id):
				alone[id] = []
				with_ace[id] = []
			alone[id].append(float(a["finish"][i]))
			with_ace[id].append(float(c["finish"][i]))
			if int(a["places"][i]) == 1:
				wins_b[id] = int(wins_b.get(id, 0)) + 1
	var meds := PackedStringArray()
	var lo := INF
	var hi := -INF
	for id: String in alone:
		var x: Array = alone[id]
		var y: Array = with_ace[id]
		x.sort()
		y.sort()
		var ma := float(x[n / 2])
		var mc := float(y[n / 2])
		lo = minf(lo, ma)
		hi = maxf(hi, ma)
		var share := int(wins_b.get(id, 0)) * 100 / n
		meds.append("%s %.1f s, wins %d %%" % [id, ma, share])
		if ma > 0.0 and mc > 0.0 and absf(mc - ma) / ma > 0.02:
			_fail("T: %s's median is %.1f s alone and %.1f s with the ace racing (over 2 %%: a speed tied to the player?)" % [id, ma, mc])
		if share > 50 or share < 5:
			_warn("bots alone: %s wins %d %% (want 5 to 50)" % [id, share])
	print("chair_race: bots alone (%d seeds): %s; spread of medians %.1f s" % [n, "; ".join(meds), hi - lo])
	if hi - lo < 5.0 or hi - lo > 9.0:
		_warn("bots alone: the spread of the medians is %.1f s (want 5 to 9)" % (hi - lo))


# ---- W: the never-lift script, the pass behind Brajan ----

func _extra() -> void:
	var nl := Sim.play(1, {"player": Sim.script("nolift"), "chairs": 1})
	var dc := Sim.play(1, {"player": Sim.script("decent"), "chairs": 1})
	var nl_walls := int((nl["touches"] as PackedInt32Array)[0])
	var margin := (float(nl["time"]) - float(dc["time"])) / 3.0
	print("chair_race: W never-lift: %d wall contacts in 3 laps, %.2f s a lap behind the decent script" % [nl_walls, margin])
	if nl_walls < 6 or margin < 0.5:
		_warn("never-lift touches the walls %d times in 3 laps (want 6+) and loses %.2f s a lap (want 0.5+): in the kick feel a bend costs by the slide, not the wall" % [nl_walls, margin])
	var passed := 0
	var n := 100
	for k in n:
		var s := Sim.new(4000 + k, {"player": Sim.script("decent"), "grid": ["olek", "bozena", "aga", "brajan", "marek"]})
		s.keep_events = false
		var b := s.ids.find("brajan")
		while s.phase != Sim.DONE and s.laps_done[0] < 1:
			s.tick()
		if s.dist[0] > s.dist[b]:
			passed += 1
	print("chair_race: W the decent script from behind Brajan passes him within a lap in %d of %d" % [passed, n])
	if passed * 100 < 80 * n:
		_warn("the decent script passes Brajan within a lap in %d of %d (want 80)" % [passed, n])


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
			if share < 95.0:
				_warn("C13: on the %s at %s the look-ahead is 1.3 s+ on %.0f %% of ticks (want 95)" % [track, size, share])


# ---- K: the activity on the kit ----

## Play and close a race through the kit, including the real world gate and HUD cooldowns.
func _kit() -> void:
	var o := ChairRace.parse("gp:bot:seed:7:feel:roll:steer:point:track:oval:zoom:30:league:staz")
	if not (bool(o.get("go")) and bool(o.get("bot")) and int(o.get("seed")) == 7 and o.get("feel") == "roll"
			and o.get("steer") == "point" and o.get("track") == "oval" and float(o.get("zoom")) == 20.0 and o.get("league") == "staz"):
		_fail("K: --chairs parse gave %s" % o)
	if not ChairRace.parse("").is_empty() or not ChairRace.parse("0").is_empty():
		_fail("K: an empty or 0 flag should start nothing")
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
