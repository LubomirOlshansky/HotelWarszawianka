extends SceneTree
## R1 race classes (F 2026-11-23): the class of each car and tune (D hatch ... S tuned Kurakan),
## the rungs' classes (Janusz and Słoik D, the starter car's), the rivals one class up against a
## faster car and never down, the pay a third less a class over, the pack race a class a night.
## Loop 3h slice 3: the rival ladder (ladder.gd) and the final race's route (trzy_mosty.gd).
## Checks that:
## - the rungs are the six rivals of rivals.gd in order of stake (Janusz 60 ... Mike 300, the same
##   stakes as RIVALS), the respect thresholds are 0/100/220/340/480/640 and 850 for the final,
##   and the pace rises up the ladder (Janusz 1.25 ... Mike 1.5);
## - the gating on a fresh in-memory wallet: only Janusz open; a locked rung says what is missing
##   ("NAJPIERW JANUSZ", "SZACUNEK 220") and cannot be won; race wins alone (+100 each) are not
##   enough past the second rung; the whole ladder walked to the final and `final_won`; open_count
##   only grows; next_rung; the full map's rows (★ / → / ·, the final "w nocy" by day);
##   (these with `any_order` off: the old ladder behind ladder.gd ANY_ORDER);
## - The Six (first hour step 5, ANY_ORDER on): all six open on a fresh save, the final not; any
##   order, no respect; missing() counts the six; next_rung the easiest not beaten; the final after
##   the sixth; the pips 1 to 6; each home area inside the map; the RYWALE title and rows;
## - every rival has a refusal line and Seba's final lines are there, Polish and English, at most
##   70 characters each;
## - difficulty from skill (the racer AI rebuild, step 2): every racer's skill is inside the
##   player's own car and over the floor, no rubber band is left, the gentle day is gentler than
##   Janusz's rung, the slowest racer at its least effort is over the race bench's crawl line; the
##   easier rematch (`ease_of`, `eased`) and the streak of lost races (`lost_streak`,
##   `note_result`: per rival, a win ends it, saved in [keep], cleared by a new game, --nosave
##   writes nothing); Janusz's gentle day until she is beaten once (`gentle`);
## - the save: the record round-trips through a scratch file; a v2 file without [ladder] (slices
##   1-2) and a v1 file load as nothing beaten with their money kept; --nosave writes nothing;
##   --ladder=N's preset;
## - with the committed map data (map/centrum.json; skipped without it): the three bridges are found
##   in the lane graph, going east, west, east; each leg routes; the shortest way from each span's
##   near end to its far end is the span itself; the finish is by the stadium, the start by Rondo
##   Daszyńskiego; a checkpoint counts on the deck and not 10 m under it or 30 m aside; PT-8: where
##   Janusz rolls up for the first race is behind the car on a lane its way, never in front.
##   godot --headless --path game --script res://tools/check_ladder.gd

const Ladder := preload("res://scripts/ladder.gd")
const Lang := preload("res://scripts/lang.gd")
const TrzyMosty := preload("res://scripts/trzy_mosty.gd")
const Rivals := preload("res://scripts/rivals.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Wallet := preload("res://scripts/wallet.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const Traffic := preload("res://scripts/traffic.gd")
const SCRATCH := "user://check_ladder_scratch.cfg"
const MAX_WORDS := 70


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
	_data()
	_classes()
	_gating()
	_any_order()
	_words()
	_race_hud()
	_save()
	_rematch()
	_levels()
	await _route()
	_cleanup()
	if _problems == 0:
		print("ladder: OK (%s)" % ", ".join(PackedStringArray(_summary.values())))
		quit(0)
	else:
		print("check_ladder: %d problem(s)" % _problems)
		quit(1)


func _classes() -> void:
	# The cars of docs/design/garage-and-cars.md 0a with no tuning and with the engine (+4 % top,
	# +8 % pull a level, upgrades.gd PARTS).
	var cars := [["hatch", 1.0, 1.0, 0], ["hatch + engine 1", 1.04, 1.08, 1], ["hatch + engine 3", 1.12, 1.24, 2],
			["TT (plan)", 1.12, 1.2, 2], ["TT + engine 3", 1.12 * 1.12, 1.2 * 1.24, 3], ["Kurakan", 1.22, 1.5, 3],
			["Kurakan + engine 2", 1.22 * 1.08, 1.5 * 1.16, 4]]
	for c: Array in cars:
		var got := Ladder.car_class(float(c[1]), float(c[2]))
		_expect(got == int(c[3]), "class of %s: %s, want %s" % [c[0], Ladder.CLASS_NAMES[got], Ladder.CLASS_NAMES[int(c[3])]])
	_expect(Ladder.race_class(0) == 0 and Ladder.race_class(1) == 0, "Janusz and Słoik are not the starter car's class D")
	var last := 0
	for i in Ladder.RUNGS.size():
		_expect(Ladder.race_class(i) >= last, "rung %d's class drops (%d after %d)" % [i, Ladder.race_class(i), last])
		last = Ladder.race_class(i)
	_expect(Ladder.race_class(Ladder.FINAL) >= last and Ladder.race_class(-1) == -1, "the final's class or the no-class race")
	# The starter car meets the race's class; a car above it meets one class up, never more; below, as is.
	_expect(is_equal_approx(Ladder.class_top(0, 0), 30.0 * Ladder.PullCurve.TOP), "a D race against the hatch is not today's 30 m/s")
	_expect(Ladder.rival_class(0, 3) == 1 and Ladder.rival_class(2, 0) == 2 and Ladder.rival_class(-1, 2) == 2 and Ladder.rival_class(3, 4) == 4,
			"the rivals' class against a faster or slower car")
	_expect(is_equal_approx(Ladder.over_pay(1, 1), 1.0) and is_equal_approx(Ladder.over_pay(1, 0), 1.0) and is_equal_approx(Ladder.over_pay(0, 1), 2.0 / 3.0)
			and is_equal_approx(Ladder.over_pay(0, 2), 1.0 / 3.0) and is_equal_approx(Ladder.over_pay(0, 4), 1.0 / 3.0) and is_equal_approx(Ladder.over_pay(-1, 4), 1.0),
			"the pay a class over")
	_expect(Ladder.club_class(1) == 0 and Ladder.club_class(2) == 1 and Ladder.club_class(9) == Ladder.CLUB_CLASS_MAX, "the pack race's class by night")
	for k in Ladder.CLASS_TOP.size() - 1:
		_expect(float(Ladder.CLASS_TOP[k + 1]) > float(Ladder.CLASS_TOP[k]), "class tops do not rise")
	_expect(float(Ladder.CLASS_TOP[-1]) <= 42.0, "the S class over the catch-up's top (race_session.gd CATCH_TOP)")
	_summary["classes"] = "%d car classes" % cars.size()


func _fresh() -> Wallet:
	var w := Wallet.new()
	w.persistent = false
	return w


func _data() -> void:
	_expect(Ladder.RUNGS.size() == 6 and Ladder.FINAL == 6, "%d rungs, final %d" % [Ladder.RUNGS.size(), Ladder.FINAL])
	var want := [0, 100, 220, 340, 480, 640]
	var stakes := []
	for i in Ladder.RUNGS.size():
		var r: Dictionary = Ladder.RUNGS[i]
		_expect(Ladder.threshold(i) == want[i], "%s: respect %d, not %d" % [r["rival"], Ladder.threshold(i), want[i]])
		stakes.append(int(r["stake"]))
		if i > 0:
			_expect(int(r["stake"]) > int(Ladder.RUNGS[i - 1]["stake"]), "%s's stake does not rise" % r["rival"])
			_expect(Ladder.pace(i).x > Ladder.pace(i - 1).x, "%s's pace does not rise" % r["rival"])
		_skill(str(r["rival"]), Ladder.racer(i))
		# The same rival and stake as rivals.gd.
		var found := false
		for rv: Dictionary in Rivals.RIVALS:
			if rv["name"] == r["rival"]:
				found = true
				_expect(int(rv["stake"]) == int(r["stake"]), "%s: stake %d in the ladder, %d in RIVALS" % [r["rival"], r["stake"], rv["stake"]])
		_expect(found, "%s is not in rivals.gd" % r["rival"])
		_expect(Ladder.rung_of(str(r["rival"])) == i, "rung_of(%s)" % r["rival"])
	_expect(stakes == [60, 90, 120, 150, 200, 300], "stakes %s" % [stakes])
	_expect(Ladder.threshold(Ladder.FINAL) == 850, "the final needs %d" % Ladder.threshold(Ladder.FINAL))
	_expect(is_equal_approx(Ladder.pace(0).x, 1.25) and is_equal_approx(Ladder.pace(5).x, 1.5), "pace Janusz %.2f, Mike %.2f" % [Ladder.pace(0).x, Ladder.pace(5).x])
	_expect(Ladder.rung_of("Nobody") == -1 and is_equal_approx(Ladder.pace(-1).x, Ladder.DEFAULT_PACE), "an unknown rival")
	# The designer pass (docs/design/pay-tables.md): the full respect once per rung, a rematch less.
	_expect(Ladder.race_gain(0, true) == 100 and Ladder.race_gain(5, true) == 100, "a first win's respect")
	_expect(Ladder.race_gain(Ladder.FINAL, true) == Ladder.FINAL_GAIN, "the final's first win")
	_expect(Ladder.race_gain(0, false) == Ladder.REMATCH_GAIN and Ladder.race_gain(Ladder.FINAL, false) == Ladder.REMATCH_GAIN, "a rematch's respect")
	_expect(Ladder.REMATCH_GAIN * 3 < Ladder.WIN_GAIN, "a rematch pays %d respect, near a job's, not a rung's" % Ladder.REMATCH_GAIN)
	# The racer AI rebuild, step 2 (docs/design/race-ai.md 6): difficulty from skill. The racers off
	# the rungs too; the gentle day is gentler than Janusz's rung in every skill; and no racer can
	# crawl: the floor of the share times the least effort stays over the race bench's crawl line.
	_skill("the final's Seba", Ladder.FINAL_RACER)
	_skill("the default racer", Ladder.DEFAULT_RACER)
	_skill("Janusz's gentle day", Ladder.FIRST_RACER)
	_expect(Ladder.racer(Ladder.FINAL) == Ladder.FINAL_RACER and Ladder.racer(-1) == Ladder.DEFAULT_RACER, "racer(FINAL) and racer(-1)")
	# Racer AI step 6b part 1b: the night club's eight (street_meet.gd's pack race), every key of a
	# racer, locals with no wrong-way hop, and nobody over the player's car.
	_expect(Ladder.CLUB.size() == 8, "the club has %d racers (want 8: the ring's six, Darek, Lena)" % Ladder.CLUB.size())
	for i in Ladder.CLUB.size():
		var row: Dictionary = Ladder.CLUB[i]
		for k: String in Ladder.DEFAULT_RACER:
			_expect(row.has(k), "the club's racer %d has no %s" % [i, k])
		var c := Ladder.club(i)
		_skill("the club's racer %d" % i, c)
		_expect(float(c["hops"]) == 0.0 and int(c["wrong"]) == 0 and not bool(c["phone"]) and float(c["cuts"]) == 1.0 and float(c["yards"]) == 1.0,
				"the club's racer %d: a local with no hop, wrong turn or phone" % i)
		_expect(float(c["share"]) <= 1.0 and float(c["lat"]) <= 16.5 and float(c["race_accel"]) <= 13.5 and float(c["brake"]) <= 13.0,
				"the club's racer %d over the ladder's best (share %.2f, lat %.1f, pull %.1f, brake %.1f)" % [i, c["share"], c["lat"], c["race_accel"], c["brake"]])
		_expect(float(c["block"]) >= 0.2 and float(c["block"]) <= 0.4, "the club's racer %d: block %.2f (they defend, never ram)" % [i, c["block"]])
	# Racer AI step 6b part 2: the police chaser (police/chase_route.gd), every key of a racer, the
	# chase's own top in full (share 1), a patrol car on the roads only, no mistake, no block.
	for k: String in Ladder.DEFAULT_RACER:
		_expect(Ladder.POLICE.has(k), "the police racer has no %s" % k)
	_skill("the police chaser", Ladder.POLICE)
	_expect(float(Ladder.POLICE["share"]) == 1.0 and float(Ladder.POLICE["cuts"]) == 0.0 and float(Ladder.POLICE["yards"]) == 0.0
			and float(Ladder.POLICE["hops"]) == 0.0 and int(Ladder.POLICE["wrong"]) == 0 and float(Ladder.POLICE["mistake"]) == 0.0
			and float(Ladder.POLICE["block"]) == 0.0 and not bool(Ladder.POLICE["phone"]), "the police racer: share 1, roads only, no mistake, block or phone")
	# Racer AI step 6b part 3: the crazy drivers (crazy_route.gd), a row by kind, every key of a
	# racer, traffic.gd's own block and mistake, a wrong-way hop for the Pasatini only, no wrong turn.
	_expect(Ladder.CRAZY.size() == 3, "the crazy drivers have %d rows (want 3: taxi, courier, Pasatini)" % Ladder.CRAZY.size())
	for i in Ladder.CRAZY.size():
		var row: Dictionary = Ladder.CRAZY[i]
		for k: String in Ladder.DEFAULT_RACER:
			_expect(row.has(k), "the crazy driver %d has no %s" % [i + 1, k])
		_skill("the crazy driver %d" % (i + 1), row)
		_expect(is_equal_approx(float(row["block"]), float(Traffic.CRAZY_BLOCK[i + 1])) and is_equal_approx(float(row["mistake"]), float(Traffic.CRAZY_MISTAKE[i + 1])),
				"the crazy driver %d: block %.2f, mistake %.2f (traffic.gd CRAZY_BLOCK, CRAZY_MISTAKE)" % [i + 1, row["block"], row["mistake"]])
		_expect(int(row["wrong"]) == 0 and (float(row["hops"]) == 0.0) == (i + 1 != 3), "the crazy driver %d: wrong %d, hops %.1f (a hop for the Pasatini only)" % [i + 1, row["wrong"], row["hops"]])
	# F's playtest of 2026-11-22: the gentle day drives her rung's numbers (only her caution is gentler).
	for k: String in ["share", "race_accel", "brake", "lat"]:
		_expect(float(Ladder.FIRST_RACER[k]) <= float(Ladder.racer(0)[k]), "the gentle day's %s is over her rung's" % k)
	_expect(float(Ladder.FIRST_RACER["caution"]) >= float(Ladder.racer(0)["caution"]), "the gentle day is less careful in traffic than her rung")
	_expect(Ladder.SHARE_MIN * RaceSession.EFFORT_EASE >= RaceBench.CRAWL_SHARE,
			"the slowest racer at its least effort is under the bench's crawl line: %.2f x %.2f < %.2f" % [Ladder.SHARE_MIN, RaceSession.EFFORT_EASE, RaceBench.CRAWL_SHARE])
	# An easier rematch: EASE_STEP a loss in a row, EASE_MAX at most, on the straights and in the corners.
	_expect(Ladder.ease_of(0) == 0.0 and Ladder.ease_of(-2) == 0.0 and is_equal_approx(Ladder.ease_of(1), Ladder.EASE_STEP)
			and is_equal_approx(Ladder.ease_of(3), Ladder.EASE_MAX) and is_equal_approx(Ladder.ease_of(40), Ladder.EASE_MAX), "ease_of: %.2f, %.2f, %.2f" % [Ladder.ease_of(1), Ladder.ease_of(3), Ladder.ease_of(40)])
	var mike := Ladder.racer(5)
	var soft := Ladder.eased(mike, 0.1)
	_expect(Ladder.eased(mike, 0.0) == mike, "no ease: the same racer")
	_expect(is_equal_approx(float(soft["share"]), float(mike["share"]) * 0.9) and is_equal_approx(float(soft["lat"]), float(mike["lat"]) * 0.81)
			and soft["race_accel"] == mike["race_accel"] and soft["brake"] == mike["brake"] and soft["block"] == mike["block"],
			"eased 10 %%: share %.3f, lat %.2f" % [soft["share"], soft["lat"]])
	_expect(is_equal_approx(float(Ladder.racer(5)["share"]), float(mike["share"])) and float(Ladder.RUNGS[5]["share"]) == float(mike["share"]), "easing changed the rung itself")
	var tired := Ladder.FIRST_RACER.duplicate()
	tired["share"] = 0.65
	_expect(is_equal_approx(float(Ladder.eased(tired, Ladder.EASE_MAX)["share"]), Ladder.SHARE_MIN), "a slow gentle day eased to the floor: %.3f" % Ladder.eased(tired, Ladder.EASE_MAX)["share"])
	_expect(float(Ladder.eased(Ladder.FIRST_RACER, Ladder.EASE_MAX)["share"]) >= Ladder.SHARE_MIN, "the gentle day, eased most, stays over the floor: %.3f" % Ladder.eased(Ladder.FIRST_RACER, Ladder.EASE_MAX)["share"])
	_expect(is_equal_approx(float(Ladder.eased({"share": 0.5, "lat": 5.0}, 0.1)["share"]), 0.5), "a share under the floor is not raised by easing")
	_summary["data"] = "stakes %s, pace %.2f-%.2f, respect +%d first win, +%d rematch, skill share %.2f-%.2f (the gentle day %.2f, floor %.2f)" % [
			stakes, Ladder.pace(0).x, Ladder.pace(5).x, Ladder.WIN_GAIN, Ladder.REMATCH_GAIN, Ladder.racer(0)["share"], Ladder.racer(5)["share"], Ladder.FIRST_RACER["share"], Ladder.SHARE_MIN]


## A racer's skill is inside the player's own car (the race bench's Honest car limits) and over
## the floor, and nothing of the rubber band is left in it. The ladder's order is not one number's
## (Słoik is quicker on the straights than Bartek and slower round the corners): the race bench's
## Skill ladder mark holds the order of the times.
func _skill(who: String, s: Dictionary) -> void:
	_expect(float(s["share"]) >= Ladder.SHARE_MIN and float(s["share"]) <= 1.0, "%s: share %.2f" % [who, s["share"]])
	# `race_accel` is on the old car's scale (pull_curve.gd OLD_A0); RaceSession.arm_racer turns it
	# into the shared curve's a0, never past the player's hatch (check_car_balance holds that).
	_expect(float(s["race_accel"]) > 0.0 and float(s["race_accel"]) <= RaceBench.PullCurve.OLD_A0, "%s: pull %.1f m/s²" % [who, s["race_accel"]])
	_expect(float(s["brake"]) > 0.0 and float(s["brake"]) <= RaceBench.PLAYER_BRAKE, "%s: brake %.1f m/s²" % [who, s["brake"]])
	_expect(float(s["lat"]) > 0.0 and float(s["lat"]) <= RaceBench.PLAYER_GRIP, "%s: grip %.1f m/s²" % [who, s["lat"]])
	_expect(not s.has("band") and not s.has("aim"), "%s still has a rubber band" % who)
	_expect(float(s["mistake"]) >= 0.0 and float(s["mistake"]) * RaceSession.PUSH_MISTAKES <= 0.5, "%s: mistakes %.2f a corner" % [who, s["mistake"]])


func _gating() -> void:
	var w := _fresh()
	var l := Ladder.new()
	l.any_order = false  # the old ladder: its gates and order
	l.wallet = w
	_expect(l.is_open(0) and not l.is_open(1) and l.open_count() == 1, "fresh: open %d" % l.open_count())
	_expect(l.missing(1)[0] == "NAJPIERW JANUSZ" and l.missing(1)[1] == "beat Janusz z Paszatem first", "missing(1): %s" % [l.missing(1)])
	_expect(l.missing(0)[0] == "", "missing(0) on an open rung")
	_expect(not l.win(1), "a locked rung was won")
	_expect(l.next_rung() == 0, "next %d" % l.next_rung())
	# Race wins alone: +100 each.
	var seen := l.open_count()
	var stuck_at := -1
	for i in Ladder.RUNGS.size():
		if not l.is_open(i):
			stuck_at = i
			break
		_expect(l.win(i, 20261031), "rung %d not won" % i)
		w.respect += 100
		_expect(l.open_count() >= seen, "open_count fell")
		seen = l.open_count()
	_expect(stuck_at == 2, "race wins alone got stuck at rung %d (want 2: Bartek needs 220)" % stuck_at)
	_expect(l.missing(2)[0] == "SZACUNEK 220" and l.missing(2)[1] == "respect 220", "missing(2): %s" % [l.missing(2)])
	_expect(not l.win(2), "Bartek won at respect %d" % w.respect)
	# The rest of the way, with the respect from other activities.
	for i in range(2, Ladder.RUNGS.size()):
		w.respect = maxi(w.respect, Ladder.threshold(i))
		_expect(l.is_open(i) and l.win(i), "rung %d at respect %d" % [i, w.respect])
	_expect(l.next_rung() == Ladder.FINAL and not l.is_open(Ladder.FINAL), "the final open at respect %d" % w.respect)
	_expect(l.missing(Ladder.FINAL)[0] == "SZACUNEK 850", "missing(final): %s" % [l.missing(Ladder.FINAL)])
	var day: Array = l.rows(false)
	_expect(day.size() == 7 and str(day[6][0]).contains("szacunek") and day[6][1] == "next", "rows before the final: %s" % [day[6]])
	w.respect = 850
	_expect(l.is_open(Ladder.FINAL) and l.open_count() == 7, "the final at 850")
	day = l.rows(false)
	var night: Array = l.rows(true)
	_expect(str(day[6][0]).contains("w nocy") and not str(day[6][0]).contains("at night") and str(night[6][0]).contains("Rondo Daszyńskiego"), "the final's row: %s / %s" % [day[6][0], night[6][0]])
	Lang.set_code("en")
	_expect(str(l.rows(false)[6][0]).contains("at night") and not str(l.rows(false)[6][0]).contains("w nocy"), "the final's row in English: %s" % [l.rows(false)[6][0]])
	Lang.set_code("pl")
	_expect(str(day[0][0]).begins_with("★ ") and day[0][1] == "won", "a beaten row: %s" % [day[0]])
	_expect(not l.final_won() and l.win(Ladder.FINAL, 20261031) and l.final_won() and l.next_rung() == Ladder.FINAL + 1, "the final won")
	_expect(not l.win(Ladder.FINAL), "the final won twice")
	_expect(str(l.rows(true)[6][0]).begins_with("★ "), "the final's row once won")
	# The rows of a fresh ladder: Janusz next and open, the rest locked.
	var w2 := _fresh()
	var l2 := Ladder.new()
	l2.any_order = false  # the old ladder: its gates and order
	l2.wallet = w2
	var rows: Array = l2.rows(true)
	_expect(rows[0][1] == "next" and str(rows[0][0]).contains("otwarty") and rows[1][1] == "locked" and rows[6][1] == "locked", "fresh rows: %s" % [rows])
	# The cost of the 5 Hz look at the prompt (is_open on every rung).
	var t0 := Time.get_ticks_usec()
	for k in 1000:
		l2.open_count()
	_summary["cost"] = "open_count %.1f µs" % ((Time.get_ticks_usec() - t0) / 1000.0)
	w.free()
	w2.free()


## The Six (first hour step 5, ladder.gd ANY_ORDER): on a fresh wallet all six are open and the
## final is not; each can be beaten in any order; missing() says how many of six; next_rung is the
## easiest not beaten; the final opens after the sixth whatever the respect; the pips run 1 to 6;
## every rival has a home area inside the map; the rows and the title ("RYWALE n/6").
func _any_order() -> void:
	_expect(Ladder.ANY_ORDER, "ANY_ORDER is on for the beta")
	var w := _fresh()
	var l := Ladder.new()
	l.wallet = w
	_expect(l.any_order, "a new ladder is in any order")
	for i in Ladder.RUNGS.size():
		_expect(l.is_open(i), "fresh: %s open" % Ladder.RUNGS[i]["rival"])
		_expect(Ladder.pips(i) == i + 1 and Ladder.pip_text(i) == "•".repeat(i + 1), "%s: %d pips" % [Ladder.RUNGS[i]["rival"], Ladder.pips(i)])
		var d := Ladder.den(i)
		var at: Vector2 = d[0]
		_expect(at.x > -3100.0 and at.x < 2150.0 and at.y > -2750.0 and at.y < 1700.0 and str(d[1]) != "" and str(d[2]) != "",
				"%s's home %s inside the map" % [Ladder.RUNGS[i]["rival"], d])
	_expect(not l.is_open(Ladder.FINAL) and l.open_count() == 6, "fresh: open %d, the final shut" % l.open_count())
	_expect(l.missing(Ladder.FINAL)[1] == "beat all six first · 0/6", "missing(final): %s" % [l.missing(Ladder.FINAL)])
	_expect(l.title() == ["RYWALE 0/6", "RIVALS 0/6"], "title %s" % [l.title()])
	var rows: Array = l.rows(false)
	_expect(rows.size() == 7 and rows[5][1] == "open" and str(rows[5][0]).begins_with("•••••• Mordor Mike") and rows[6][1] == "locked",
			"fresh rows: %s" % [rows])
	# Mike first, then the rest backwards: any order, no respect needed.
	_expect(l.win(5, 20261115) and l.beaten_count() == 1 and l.next_rung() == 0, "Mike first: next %d" % l.next_rung())
	for i in [4, 3, 2, 1]:
		_expect(l.win(i, 20261115), "rung %d won out of order at respect %d" % [i, w.respect])
	_expect(l.next_rung() == 0 and not l.is_open(Ladder.FINAL) and l.missing(Ladder.FINAL)[1] == "beat all six first · 5/6",
			"five beaten: next %d, %s" % [l.next_rung(), l.missing(Ladder.FINAL)])
	_expect(l.win(0, 20261115) and l.beaten_count() == 6 and l.is_open(Ladder.FINAL) and l.next_rung() == Ladder.FINAL and w.respect == 0,
			"all six at respect %d: the final open" % w.respect)
	_expect(l.title()[0] == "RYWALE 6/6" and str(l.rows(true)[6][0]).contains("Rondo Daszyńskiego"), "six: %s / %s" % [l.title(), l.rows(true)[6]])
	_expect(l.win(Ladder.FINAL, 20261115) and l.final_won(), "the final won")
	_summary["any_order"] = "The Six: all open, any order, final after six"
	w.free()


func _words() -> void:
	for rv: Dictionary in Rivals.RIVALS:
		var no: Array = rv.get("refuse", [])
		_expect(no.size() == 2, "%s has no refusal line" % rv["name"])
		for t in no:
			_expect(str(t) != "" and str(t).length() <= MAX_WORDS, "%s: refusal of %d characters" % [rv["name"], str(t).length()])
	for key in ["wait", "challenge", "win", "lose"]:
		var pair: Array = Rivals.FINAL_LINES.get(key, [])
		_expect(pair.size() == 2, "final line %s missing" % key)
		for t in pair:
			_expect(str(t) != "" and str(t).length() <= MAX_WORDS, "final %s: %d characters" % [key, str(t).length()])


## Beta values (street races R5): the gap in seconds and its words.
func _race_hud() -> void:
	_expect(absf(Rivals.time_gap(40.0, 22.2) - 1.8) < 0.05, "40 m at 80 km/h: %.2f s (want 1.8)" % Rivals.time_gap(40.0, 22.2))
	_expect(absf(Rivals.time_gap(-40.0, 0.0) - 5.0) < 0.01, "40 m standing: %.2f s (want 5.0, the 8 m/s floor)" % Rivals.time_gap(-40.0, 0.0))
	var behind: Array = Rivals.gap_words("Janusz z Paszatem", 40.0, 2.43, true)
	_expect(behind[0] == "Janusz z Paszatem 2,4 s za tobą" and behind[1] == "Janusz z Paszatem 2.4 s behind", "gap words behind: %s" % [behind])
	var ahead: Array = Rivals.gap_words("Mordor Mike", 40.0, 1.0, false)
	_expect(String(ahead[0]).ends_with("1,0 s przed tobą"), "gap words ahead: %s" % [ahead])
	var level: Array = Rivals.gap_words("Seba z Pragi", 3.0, 0.1, true)
	_expect(String(level[0]).ends_with("łeb w łeb!"), "gap words level: %s" % [level])
	_summary["race_hud"] = "gap in seconds"


func _save() -> void:
	_cleanup()
	var w := Wallet.new()
	w.path = SCRATCH
	var l := Ladder.new()
	l.any_order = false  # the old ladder: its gates and order
	l.wallet = w
	_expect(l.win(0, 20261031), "win(0) on the scratch wallet")
	w.respect = 850
	for i in range(1, Ladder.RUNGS.size()):
		l.win(i, 20261031)
	l.win(Ladder.FINAL, 20261031)
	w.save()
	var b := Wallet.new()
	b.path = SCRATCH
	b.load_save()
	_expect(b.ladder == w.ladder and b.ladder.size() == 7 and int(b.ladder.get("trzy_mosty", 0)) == 20261031, "round trip: %s" % [b.ladder])
	var lb := Ladder.new()
	lb.any_order = false  # the old ladder: its gates and order
	lb.wallet = b
	_expect(lb.final_won() and lb.next_rung() == Ladder.FINAL + 1, "the loaded ladder")
	b.reset()
	_expect(b.ladder.is_empty(), "reset() kept the ladder")
	w.free()
	b.free()
	# A v2 file of slices 1-2 (no [ladder]) and a v1 file: nothing beaten, the money kept.
	for version in [2, 1]:
		_cleanup()
		var cfg := ConfigFile.new()
		if version == 2:
			cfg.set_value("save", "version", 2)
		cfg.set_value("wallet", "zl", 777)
		cfg.set_value("wallet", "respect", 420)
		cfg.save(SCRATCH)
		var o := Wallet.new()
		o.path = SCRATCH
		o.load_save()
		var lo := Ladder.new()
		lo.any_order = false  # the old ladder: its gates and order
		lo.wallet = o
		_expect(o.zl == 777 and o.respect == 420 and o.ladder.is_empty() and lo.next_rung() == 0 and lo.is_open(0) and not lo.is_open(1),
				"a v%d file without [ladder]: %d zł, %s" % [version, o.zl, o.ladder])
		o.free()
	# --nosave: nothing written.
	_cleanup()
	var n := Wallet.new()
	n.path = SCRATCH
	n.persistent = false
	var ln := Ladder.new()
	ln.any_order = false  # the old ladder: its gates and order
	ln.wallet = n
	ln.win(0)
	n.respect = 400
	ln.win(1)
	_expect(n.ladder.size() == 2 and not FileAccess.file_exists(SCRATCH), "--nosave: %s, file %s" % [n.ladder, FileAccess.file_exists(SCRATCH)])
	# --ladder=N.
	ln.preset(3)
	_expect(n.ladder.size() == 3 and ln.next_rung() == 3 and n.respect == 400 and ln.is_open(3), "--ladder=3: %s, respect %d" % [n.ladder, n.respect])
	n.respect = 0
	ln.preset(6)
	_expect(ln.next_rung() == Ladder.FINAL and n.respect == 850 and ln.is_open(Ladder.FINAL), "--ladder=6: respect %d" % n.respect)
	# First hour step 4: the map list's chips (the old ladder: beaten, the next open, the rest locked;
	# any order: all six open, no gate), and the final waiting for the night.
	ln.preset(3)
	var ch: Array = ln.chips().map(func(c: Dictionary) -> String: return str(c["state"]))
	_expect(ch == ["won", "won", "won", "open", "locked", "locked"] and not ln.final_waits_night(), "chips (old ladder, 3 beaten): %s" % [ch])
	ln.any_order = true
	ch = ln.chips().map(func(c: Dictionary) -> String: return str(c["state"]))
	_expect(ch == ["won", "won", "won", "open", "open", "open"] and str(ln.chips()[0]["short"]) == "JANUSZ" \
			and str(ln.chips()[5]["pips"]) == "••••••", "chips (any order, 3 beaten): %s" % [ch])
	ln.preset(6)
	_expect(ln.final_waits_night(), "all six beaten: the final waits for the night")
	ln.preset(7)
	_expect(not ln.final_waits_night(), "the final won: no night offer")
	ln.any_order = false
	ln.preset(0)
	_expect(n.ladder.is_empty() and ln.next_rung() == 0, "--ladder=0")
	_expect(not FileAccess.file_exists(SCRATCH), "--nosave wrote a file")
	n.free()
	_summary["save"] = "round trip, v2/v1 without [ladder], --nosave"


## The racer AI rebuild, step 2: the races lost in a row to a rival (the easier rematch) and
## Janusz's gentle day until she is beaten once.
## The player's rivals level (docs/design/race-difficulty.md): EASIER eases on top of the rematch
## (at most EASE_TOP, never under SHARE_MIN or LAT_MIN) with no catch-up; HARDER is the clean day
## (half the mistakes, more pull and braking up to the ladder's best) and never raises the share or
## the corner grip, so the car's limits and the bench's grip mark (×GRIP_EFFORT_MOST) still hold; the
## guided first race takes no level and the gentle day no HARDER.
func _levels() -> void:
	var before := _problems
	var settings_like := {"rivals": Ladder.HARDER}
	_expect(Ladder.level_of(null) == Ladder.NORMAL and Ladder.level_of(settings_like) == Ladder.HARDER \
			and Ladder.level_of({"rivals": 7}) == Ladder.HARDER and Ladder.level_of({"rivals": -3}) == Ladder.EASIER, "level_of")
	_expect(is_equal_approx(Ladder.race_ease(Ladder.NORMAL, 0), 0.0) and is_equal_approx(Ladder.race_ease(Ladder.HARDER, 0), 0.0) \
			and is_equal_approx(Ladder.race_ease(Ladder.EASIER, 0), Ladder.LEVEL_EASE[0]), "race_ease by level")
	_expect(is_equal_approx(Ladder.race_ease(Ladder.HARDER, 2), Ladder.ease_of(2)), "HARDER keeps the rematch's kindness")
	_expect(is_equal_approx(Ladder.race_ease(Ladder.EASIER, 9), Ladder.EASE_TOP), "EASIER and the rematch together stop at EASE_TOP")
	_expect(is_equal_approx(Ladder.race_ease(Ladder.EASIER, 0, true), 0.0), "the guided first race takes no level")
	_expect(Ladder.at_level(Ladder.FIRST_RACER, Ladder.HARDER, true) == Ladder.FIRST_RACER \
			and Ladder.at_level(Ladder.FIRST_RACER, Ladder.EASIER, true, true) == Ladder.FIRST_RACER, "the gentle day takes no HARDER, the first race nothing")
	var grip_top := 0.0
	for i in range(-1, Ladder.RUNGS.size()):
		grip_top = maxf(grip_top, float(Ladder.racer(i)["lat"]))
	grip_top = maxf(grip_top, float(Ladder.FINAL_RACER["lat"]))
	var profiles: Array = []
	for i in Ladder.RUNGS.size():
		profiles.append(["rung %d" % i, Ladder.racer(i)])
	profiles.append(["final", Ladder.FINAL_RACER])
	for k in Ladder.CLUB.size():
		profiles.append(["club %d" % k, Ladder.club(k)])
	var easy_prev := -1.0
	var hard_prev := -1.0
	for row: Array in profiles:
		var who: String = row[0]
		var p: Dictionary = row[1]
		var easy := RaceSession.race_stats_of(Ladder.at_level(p, Ladder.EASIER), Ladder.race_ease(Ladder.EASIER, 3))
		var hard := RaceSession.race_stats_of(Ladder.at_level(p, Ladder.HARDER), Ladder.race_ease(Ladder.HARDER, 0))
		_skill("%s easier" % who, easy)
		_skill("%s harder" % who, hard)
		_expect(float(easy["share"]) >= minf(float(p["share"]), Ladder.SHARE_MIN) and float(easy["lat"]) >= minf(float(p["lat"]), Ladder.LAT_MIN), "%s easier: share %.2f lat %.1f" % [who, easy["share"], easy["lat"]])
		_expect(float(easy["share"]) <= float(p["share"]) and float(easy["lat"]) <= float(p["lat"]), "%s easier is not faster" % who)
		_expect(is_equal_approx(RaceSession.catch_of(easy, Ladder.race_ease(Ladder.EASIER, 3)), 1.0), "%s easier: no catch-up" % who)
		_expect(is_equal_approx(float(hard["share"]), float(p["share"])) and is_equal_approx(float(hard["lat"]), float(p["lat"])), "%s harder raised the share or the grip" % who)
		_expect(float(hard["race_accel"]) >= float(p["race_accel"]) and float(hard["race_accel"]) <= maxf(float(p["race_accel"]), Ladder.HARD_ACCEL_TOP) \
				and float(hard["brake"]) >= float(p["brake"]) and float(hard["brake"]) <= maxf(float(p["brake"]), Ladder.HARD_BRAKE_TOP), "%s harder pull %.1f brake %.1f" % [who, hard["race_accel"], hard["brake"]])
		_expect(float(hard["mistake"]) <= float(p["mistake"]) and is_equal_approx(RaceSession.catch_of(hard), RaceSession.catch_of(p)), "%s harder: fewer mistakes, the same catch-up" % who)
		_expect(float(hard["lat"]) * Traffic.GRIP_EFFORT_MOST <= RaceBench.PLAYER_GRIP + 0.001 or float(p["lat"]) * Traffic.GRIP_EFFORT_MOST > RaceBench.PLAYER_GRIP, "%s harder corners past the car" % who)
		if who.begins_with("rung"):
			# The six keep their order of skill on every level (the share, the rung's fastest straight).
			_expect(float(easy["share"]) >= easy_prev - 0.08 and float(hard["share"]) >= hard_prev - 0.08, "%s out of order" % who)
			easy_prev = float(easy["share"])
			hard_prev = float(hard["share"])
	_summary["levels"] = "rivals levels %s" % ("OK" if _problems == before else "WRONG")


func _rematch() -> void:
	var w := _fresh()
	var l := Ladder.new()
	l.wallet = w
	_expect(l.lost_streak(0) == 0 and l.gentle(0), "a fresh save: no race lost, Janusz on her gentle day")
	_expect(not l.gentle(1) and not l.gentle(5) and not l.gentle(Ladder.FINAL) and not l.gentle(-1), "only Janusz has a gentle day")
	l.note_result(0, false)
	l.note_result(0, false)
	_expect(l.lost_streak(0) == 2 and is_equal_approx(Ladder.ease_of(l.lost_streak(0)), 2.0 * Ladder.EASE_STEP), "two lost in a row: %d" % l.lost_streak(0))
	_expect(l.lost_streak(1) == 0, "another rival's streak is its own")
	for i in 5:
		l.note_result(0, false)
	_expect(l.lost_streak(0) == 7 and is_equal_approx(Ladder.ease_of(l.lost_streak(0)), Ladder.EASE_MAX), "seven lost: the ease stays at EASE_MAX")
	l.note_result(0, true)
	_expect(l.lost_streak(0) == 0 and not w.keep.has(Ladder.LOST_KEY + "halina"), "a win ends the streak: %s" % [w.keep])
	l.note_result(0, true)
	_expect(l.lost_streak(0) == 0, "a second win in a row")
	l.note_result(Ladder.FINAL, false)
	_expect(l.lost_streak(Ladder.FINAL) == 1 and w.keep.has(Ladder.LOST_KEY + Ladder.FINAL_ID), "the final has its streak too")
	l.note_result(-1, false)
	l.note_result(Ladder.FINAL + 1, false)
	_expect(w.keep.size() == 1 and l.lost_streak(-1) == 0 and l.lost_streak(Ladder.FINAL + 1) == 0, "a race outside the ladder keeps no streak: %s" % [w.keep])
	_expect(l.gentle(0), "not beaten yet (a noted result is not a rung's win): still gentle")
	l.win(0)
	_expect(not l.gentle(0), "beaten once: her rung's own numbers from now on")
	w.free()
	# No wallet: nothing lost, nothing kept, no crash.
	var bare := Ladder.new()
	bare.note_result(0, false)
	_expect(bare.lost_streak(0) == 0 and bare.gentle(0), "a ladder with no wallet")
	# The streak is in the save ([keep]), a win takes it out, and a new game clears it.
	_cleanup()
	var a := Wallet.new()
	a.path = SCRATCH
	var la := Ladder.new()
	la.wallet = a
	la.note_result(1, false)
	la.note_result(1, false)
	var b := Wallet.new()
	b.path = SCRATCH
	b.load_save()
	var lb := Ladder.new()
	lb.wallet = b
	_expect(lb.lost_streak(1) == 2, "the streak is saved: %d" % lb.lost_streak(1))
	lb.note_result(1, true)
	var c := Wallet.new()
	c.path = SCRATCH
	c.load_save()
	_expect(not c.keep.has(Ladder.LOST_KEY + "sloik"), "a win takes the streak out of the save: %s" % [c.keep])
	la.note_result(2, false)
	a.reset()
	_expect(la.lost_streak(2) == 0, "a new game clears the streaks")
	a.free()
	b.free()
	c.free()
	_cleanup()
	# --nosave: counted for the session, nothing written.
	var n := Wallet.new()
	n.path = SCRATCH
	n.persistent = false
	var ln := Ladder.new()
	ln.wallet = n
	ln.note_result(0, false)
	_expect(ln.lost_streak(0) == 1 and not FileAccess.file_exists(SCRATCH), "--nosave: the streak counts and nothing is written")
	n.free()
	_summary["rematch"] = "easier rematch %d %% a loss in a row, %d %% at most, saved; Janusz gentle until beaten" % [roundi(Ladder.EASE_STEP * 100.0), roundi(Ladder.EASE_MAX * 100.0)]


func _route() -> void:
	if not FileAccess.file_exists("res://map/centrum.json"):
		_summary["route"] = "no map data: route skipped"
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary or not (data as Dictionary).has("graph"):
		_expect(false, "map/centrum.json has no lane graph")
		return
	var map := FakeMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var t := TrzyMosty.new()
	_expect(t.build(g, data), "the route does not build: %s" % t.error)
	if t.checkpoints.size() != 3:
		_expect(false, "%d checkpoints" % t.checkpoints.size())
		map.free()
		return
	var names := []
	for k in 3:
		var c: Dictionary = t.checkpoints[k]
		var e: int = c["edge"]
		names.append(str(c["pl"]))
		_expect(g.e_name[e] == TrzyMosty.BRIDGES[k]["road"] and g.e_bridge[e] == 1, "checkpoint %d is on %s" % [k, g.e_name[e]])
		var dx: float = g.node_pos[g.e_b[e]].x - g.node_pos[g.e_a[e]].x
		_expect(dx * (1 if k != 1 else -1) > 0.0, "bridge %d crossed the wrong way (dx %.0f)" % [k, dx])
		_expect(g.e_len[e] > 300.0, "%s's span is %.0f m" % [c["pl"], g.e_len[e]])
		# The shortest way from the span's near end to its far end is the span.
		var d := g.distances_to(g.e_b[e])
		_expect(absf(d[g.e_a[e]] - g.e_len[e]) < 1.0, "%s: from its near end %.0f m, the span %.0f m" % [c["pl"], d[g.e_a[e]], g.e_len[e]])
		var p: Vector3 = c["pos"]
		_expect(t.passed(k, p) and not t.passed(k, p + Vector3(30.0, 0.0, 0.0)) and not t.passed(k, p + Vector3(0.0, -10.0, 0.0)),
				"checkpoint %d: on it, 30 m aside, 10 m under" % k)
		_expect(not t.passed(k + 1 if k < 2 else 0, p), "checkpoint %d counts at the next one" % k)
		var hint: Vector2 = TrzyMosty.BRIDGES[k]["hint"]
		_expect(hint.distance_to(Vector2(p.x, p.z)) < 60.0, "bridge %d's hint is %.0f m from its checkpoint" % [k, hint.distance_to(Vector2(p.x, p.z))])
	_expect(t.legs.size() == 7, "%d legs" % t.legs.size())
	var total := 0.0
	var prev: int = g.e_b[t.start_lane[0]]
	for n in t.legs:
		var d := g.distances_to(n)
		_expect(d[prev] < INF, "leg to node %d does not route" % n)
		total += d[prev]
		prev = n
	var stadium := Vector2.INF
	for poi: Dictionary in data.get("pois", []):
		if str(poi.get("name", "")) == TrzyMosty.FINISH_POI:
			stadium = Vector2(float(poi["x"]), float(poi["z"]))
	var fp: Vector3 = t.finish["pos"]
	_expect(Vector2(fp.x, fp.z).distance_to(stadium) <= TrzyMosty.FINISH_REACH, "the finish is %.0f m from the stadium" % Vector2(fp.x, fp.z).distance_to(stadium))
	_expect(Vector2(t.start_pos.x, t.start_pos.z).distance_to(TrzyMosty.START_HINT) < 100.0, "the start is %.0f m from START_HINT" % Vector2(t.start_pos.x, t.start_pos.z).distance_to(TrzyMosty.START_HINT))
	_expect(total > 5000.0 and total < 15000.0, "the route is %.0f m" % total)
	_summary["route"] = "%s, %.1f km" % [" → ".join(PackedStringArray(names)), total / 1000.0]
	await process_frame  # the car below needs the tree (global_position)
	_first_call(g)
	map.free()


## PT-8 (docs/PLAYTEST.md): where Janusz rolls up for the first race (rivals.gd `_spot_behind`).
## At the end of one-way Hoża by Mokotowska facing west she was put 12 m in FRONT of the car on the
## 3 m street and held there (the car crawled into her for the whole prompt). Each case: a spot
## [x, z, compass heading, whether a spot must be found]; a spot found must be behind the car by
## at least half the distance asked for, on a lane running the car's way.
func _first_call(g: LaneGraph) -> void:
	var cases := [
		[-125.0, 676.0, -70.0, false, "PT-8: Hoża's end facing west (two-way Hoża's lane starts 9 m ahead)"],
		[-125.0, 676.0, 110.0, true, "PT-8: Hoża's end facing east, with the one-way"],
		[-150.0, 682.0, 110.0, true, "two-way Hoża facing east"],
	]
	var r := Rivals.new()
	var c := CharacterBody3D.new()
	root.add_child(c)
	r.graph = g
	r.car = c
	var ok := 0
	for k: Array in cases:
		c.global_position = Vector3(k[0], 0.0, k[1])
		c.rotation.y = -deg_to_rad(float(k[2]))
		var heading := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
		for back: float in [Rivals.FIRST_BACK, 12.0]:
			var spot: Array = r._spot_behind(back)
			if spot.is_empty():
				_expect(not k[3] or back < Rivals.FIRST_BACK, "%s: no spot %.0f m behind" % [k[4], back])
				continue
			var e: int = spot[0]
			var q: Vector2 = g.point_at(e, float(spot[2]), g.lane_offset(e, int(spot[1])))
			var rel := q - Vector2(k[0], k[1])
			_expect(rel.dot(heading) <= -0.5 * back, "%s: the %.0f m spot is %.0f m ahead" % [k[4], back, rel.dot(heading)])
			_expect(g.direction(e, float(spot[2])).dot(heading) > 0.5, "%s: the %.0f m spot's lane runs against the car" % [k[4], back])
			ok += 1
	c.free()
	r.free()
	_summary["first_call"] = "Janusz's roll-up spot: %d placed behind, PT-8 none in front" % ok


func _cleanup() -> void:
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	for v in [1, 2]:
		var bak := SCRATCH.get_basename() + ".v%d.cfg" % v
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(bak))
