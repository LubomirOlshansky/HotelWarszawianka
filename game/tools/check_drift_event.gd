extends SceneTree
## Bokiem na Narodowym, the side quest (drift_event.gd) and the final's tandem (drift_tandem.gd), on the steered car
## (docs/plans/2026-12-26-drift-rebuild.md; docs/design/drift-narodowy.md 0b.5 for the story). No city: the pure tandem at
## 60 Hz with the test driver of drift_pilot.gd, and the event with the stand-ins of fakes.gd (the HUD, the wallet; the
## real dialogue.gd for the words) entering the real stadium. Checks that:
## - T (the tandem): T1 Hrabia's laps go from the grid to the line, on the track, with no jump, no wall and no spin; T2 in
##   run 1 he waits for a player who falls behind and stays ahead of a good one; T3 in run 2 he never drives into a player who slows down or stops, and
##   goes round one who stays parked; T4 a touch from behind him costs half the pile once, however long it is held, a
##   touch by him nothing; T5 a spin gives him GIFT; T6 close behind him a metre pays BOOST; T7 whole finals: a good
##   driver wins most, a clumsy one loses most at first and wins some once the losses ease him; T8 the same finals twice
##   are the same; T9 after the player's finish he rolls out and stops, his points fixed;
## - Q (the cut): a late driver's median is over q_line, a clumsy one passes it in some runs and not in all;
## - E (the event): E1 locked until the first night meet's chapter is done, a call within FIRST_CALL after it;
##   E2 WCHODZĘ sets the gate's target, stopping in its ring calls the stadium's hook once; E3 short
##   qualifying runs and WYJDŹ pay 100 zł (once ever) and keep the quest open; a run over the cut goes to the final;
##   E4 a win pays 800 zł, 150 respect and the paint, closes the quest and saves on its card (and Darek
##   never rings again by his clock; QUESTS still starts the practice); a loss pays 250 zł once ever and
##   offers REWANŻ, which starts at the final; a draw (within 1 %) is one more pair; a fresh event on a won
##   wallet is "Bokiem: trening" with the practice's hello, after a lost final the rematch's; E5 ✕ inside,
##   on run 2's card, on the podium (the win kept) and on the drive (Darek rings again later); E6 the rescue calls are HOLD; no way in during a chase; E7 every line the event says comes from
##   dialogue.json "bokiem" with both languages and a speaker; the stadium's words have both;
## - W the warm-up ends early after a held slide and one swing, with Lena's tips by what the car does, and has no points; its
##   run over the line ends it too.
## Prints `check_drift_event: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_drift_event.gd

const Wallet := preload("res://scripts/wallet.gd")
const DriftStars := preload("res://scripts/drift_stars.gd")
const Models := preload("res://scripts/models.gd")
const Fakes := preload("res://tools/fakes.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")
const Pilot := preload("res://scripts/drift_pilot.gd")
const Yard := preload("res://scripts/drift_yard.gd")
const T := preload("res://scripts/drift_tandem.gd")
const DriftEvent := preload("res://scripts/drift_event.gd")
const Activity := preload("res://scripts/activity.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const Garage := preload("res://scripts/garage.gd")

const DT := 1.0 / 60.0
## The drivers, as [the angle they want, how late (s), how shaky].
const GOOD := [42.0, 0.1, 0.0]
const LATE := [38.0, 0.28, 0.25]
const CLUMSY := [25.0, 0.25, 0.4]
const FINALS := 3
const CUTS := 5

## The tags drift_event.gd asks dialogue.json "bokiem" for.
const TAGS := ["call", "car", "gate", "decline", "practice", "rematch", "out", "tip", "retry", "retry_rough", "bank", "transition", "zone", "spin",
		"warm_kick", "warm_shallow", "warm_deep", "warm_flick", "warm_hand", "warm_wall", "warm_done", "quali_pass", "chase", "draw", "podium", "bjorn", "kaska",
		"hrabia_intro", "hrabia_run2", "hrabia_lost", "hrabia_won",
		"patelnia_won", "patelnia_lost", "osemka_won", "osemka_lost", "agrafka_won", "agrafka_lost", "wisla_won", "wisla_lost"]
## The 13 lines of 0b.5 (the second tip as critique change 11 has it; its retry line about the wall dropped).
const OB_TAGS := ["call", "car", "gate", "tip", "bank", "transition", "zone", "spin", "bjorn", "hrabia_lost", "out", "retry"]
const WORDS := ["warmup", "quali", "final", "start", "to_final", "rematch", "again", "next", "take", "q_line", "you", "hrabia",
		"close", "contact", "gap", "off_track", "gift", "parked", "run1", "run2", "won", "lost_final", "draw", "passed", "short", "prize", "paid", "practice",
		"quest_name", "tail", "blurb", "tracks", "no_finish", "new_star", "new_stars", "all_stars", "goal_reach", "goal_swings", "goal_chain", "goal_slide", "goal_yanks",
		"live_swings", "live_chain", "live_slide", "live_yanks"]


## The wallet with what the event reads beyond fakes.gd's (which has the jobs and the intro): the paints.
class EventWallet extends Fakes.Wallet:
	var paints := {}


class Police extends Node:
	var chase := false

	func chasing() -> bool:
		return chase


var fails: Array[String] = []
var line: RefCounted
var ground: Body.Ground
var world: Node3D
var dlg: Node
var _file_lines := {}
var _said := 0


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_drift_event")
	_go.call_deferred()


func _go() -> void:
	line = DriftLine.load_track("osemka")
	ground = Yard.ground(line)
	_laps()
	_tandem_rules()
	_finals()
	_cut()
	world = Node3D.new()
	root.add_child(world)
	dlg = Dialogue.new()
	root.add_child(dlg)
	_words()
	_e1_gate()
	_e2_drive()
	_e3_qualifying()
	_e4_final()
	_check_draw_pair()
	_check_final_write()
	_check_track_write()
	_e5_quit()
	_e6_holds()
	_e8_tracks()
	_next_star()
	_warmup()
	_e7_lines()
	if fails.is_empty():
		print("check_drift_event: OK")
		quit(0)
	else:
		for f in fails:
			print("check_drift_event: FAIL " + f)
		print("check_drift_event: %d problems" % fails.size())
		quit(1)


func _fail(what: String) -> void:
	fails.append(what)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fail(what)


# --- T: the tandem ---------------------------------------------------------------------------------

func _laps() -> void:
	var laps := T.laps()
	_expect(laps.size() >= 3, "T1: %d laps recorded" % laps.size())
	for k in laps.size():
		var lap: T.Lap = laps[k]
		var worst := 0.0
		var off := 0.0
		var deepest := 0.0
		var walls := 0
		var was := lap.place(0.0)
		for i in int(lap.seconds() * 60.0):
			var at := lap.place(i * DT)
			worst = maxf(worst, at.distance_to(was) * 60.0)
			if lap.value(lap.s, i * DT) < line.length - 2.0:  # past it he rolls out
				off = maxf(off, absf((line.project(at) as Vector2).y))
			var way := lap.place(i * DT + 0.05) - lap.place(i * DT - 0.05)
			if way.length() > 0.2:
				deepest = maxf(deepest, absf(rad_to_deg(way.angle_to(DriftLine.dir(lap.facing(i * DT))))))
			walls += int(ground.contact(at, 0.9).z > 0.0)
			was = at
		print("check_drift_event: T1 lap %d: %.1f s, %.0f points, up to %.0f km/h, %.0f°, %.1f m off the line" % [k, lap.seconds(), lap.total(), worst * 3.6, deepest, off])
		_expect(absf(lap.s[0] - T.CHASE_AT) < 1.5 and lap.s[lap.s.size() - 1] > line.length - 2.0, "T1: lap %d goes from %.0f to %.0f m" % [k, lap.s[0], lap.s[lap.s.size() - 1]])
		_expect(worst < 35.0 and off < 7.5 and walls == 0 and deepest < 100.0, "T1: lap %d: %.0f m/s, %.1f m off, %d frames in a wall, %.0f°" % [k, worst, off, walls, deepest])
		_expect(lap.total() > 2500.0, "T1: lap %d pays only %.0f" % [k, lap.total()])


## A run of the final with `how` (Callable(body, points, t, tandem)) at the player's controls.
func _drive(run: int, lap: int, how: Callable, seconds := 60.0, best := 3000.0, losses := 0) -> Dictionary:
	var d: T = T.make(run, lap, best, losses)
	d.ground = ground
	var b := Body.new()
	b.place(line.at(d.your_start()), line.yaw_at(d.your_start()))
	var p := Points.new()
	p.start_at(d.your_start())
	var out := {"front": INF, "d": d, "b": b, "p": p, "near": INF, "rate": 1.0, "said": PackedStringArray()}
	var t := 0.0
	while t < seconds and not p.finished:
		how.call(b, p, t, d)
		b.step(DT, ground)
		p.tick(b, line, DT)
		d.step(DT, b, p)
		t += DT
		out["near"] = minf(out["near"], d.apart)
		if t > 3.0 and not d.done:
			out["front"] = minf(out["front"], d.ahead)
			out["rate"] = minf(out["rate"], d.rate)
		(out["said"] as PackedStringArray).append_array(d.said)
	p.bank()
	out["you"] = p.total
	return out


func _pilot(kind: Array, sd: int) -> Pilot:
	var d := Pilot.new()
	d.want = kind[0]
	d.late = kind[1]
	d.shake = kind[2]
	d.rng.seed = sd
	return d


func _driver(kind: Array, sd: int) -> Callable:
	var d := _pilot(kind, sd)
	return func(b: Body, p: Points, _t: float, t: T) -> void:
		d.rival = t.him if t != null else null
		d.drive(b, line, ground, p.s, DT)


func _tandem_rules() -> void:
	# T2: run 1, a player who idles along at a walk.
	var slow := _drive(1, 1, func(b: Body, _p: Points, _t: float, _d: T) -> void: b.gas = 1.0 if b.speed() < 4.0 else 0.0, 12.0)
	_expect(slow["rate"] < T.WAIT_RATE + 0.02, "T2: he waits for a slow player (his pace %.2f)" % slow["rate"])
	# ... and a good driver keeps him in front: he hurries, or run 1 is no chase (a fast player was past him in 5 s).
	var fast := _drive(1, 1, _driver(GOOD, 1))
	_expect(fast["front"] > 1.0 and (fast["d"] as T).close_s > 0.5, "T2: a good driver gets past him in run 1 (%.1f m, close %.1f s)" % [fast["front"], (fast["d"] as T).close_s])
	# T3: run 2, a player who drives off and then stops dead on the line for good.
	var stop := func(b: Body, p: Points, t: float, _d: T) -> void:
		b.gas = 1.0 if t < 3.5 else 0.0
		b.brake = 1.0 if t >= 3.5 and b.u > 0.3 else 0.0
		b.steer = clampf(float(line.yaw_at(p.s + 6.0)) - b.yaw, -1.0, 1.0)
	var held := _drive(2, 1, stop, 6.5)
	_expect(held["near"] > 4.2 and (held["d"] as T).contacts == 0, "T3: behind a braking player he comes to %.1f m, %d contacts" % [held["near"], (held["d"] as T).contacts])
	var parked := _drive(2, 1, stop, 45.0)
	var pd: T = parked["d"]
	_expect(pd.parked and pd.done and pd.contacts == 0 and parked["near"] > 1.7, "T3: parked %s, he finished %s, %d contacts, passed at %.1f m" % [pd.parked, pd.done, pd.contacts, parked["near"]])
	_expect(float(parked["you"]) < pd.his, "T3: parking loses the run (%.0f to %.0f)" % [parked["you"], pd.his])
	# T4: run 1, a car pushed into his tail and kept there.
	var d: T = T.make(1, 1, 3000.0)
	var b := Body.new()
	var p := Points.new()
	p.start_at(4.0)
	p.pile = 400.0
	p.mult = 3.0
	for i in 60:
		b.place(d.him.pos - d.him.ahead() * 3.0, d.him.yaw, d.him.speed() + 6.0)
		d.step(DT, b, p)
	_expect(d.contacts == 1 and absf(p.pile - 200.0) < 1.0 and p.mult < 3.0, "T4: a held touch: %d contacts, the pile %.0f of 400" % [d.contacts, p.pile])
	d = T.make(2, 1, 3000.0)
	p = Points.new()
	p.start_at(T.LEAD_AT)
	p.pile = 400.0
	b.place(d.him.pos + d.him.ahead() * 3.2, d.him.yaw, -3.0)
	d.step(DT, b, p)
	_expect(d.contacts == 1 and p.pile == 400.0, "T4: with him behind a touch costs you nothing (%d, %.0f)" % [d.contacts, p.pile])
	# T5
	var before := d.his
	p.spins += 1
	b.place(d.him.pos + d.him.ahead() * 30.0, d.him.yaw)
	d.step(DT, b, p)
	_expect("gift" in d.said and d.his - before >= T.GIFT * d.share, "T5: your spin gives him %.0f" % (d.his - before))
	# T6
	d = T.make(1, 1, 3000.0)
	p = Points.new()
	b.place(d.him.pos - d.him.ahead() * (T.CLOSE - 1.0), d.him.yaw, 12.0)
	d.step(DT, b, p)
	_expect(d.close and p.boost == T.BOOST and "close" in d.said, "T6: close behind him pays ×%.1f" % p.boost)
	b.place(d.him.pos - d.him.ahead() * (T.CLOSE + 4.0), d.him.yaw, 12.0)
	d.step(DT, b, p)
	_expect(not d.close and p.boost == 1.0, "T6: further back pays ×%.1f" % p.boost)
	# T9: the run ends, he is still on his way.
	var end := _drive(1, 1, _driver(GOOD, 1), 10.0)
	d = end["d"]
	d.finish()
	var fixed := d.his
	_expect(absf(fixed - d.lap.total() * d.share) < 400.0, "T9: he gets his whole lap (%.0f of %.0f)" % [fixed, d.lap.total() * d.share])
	for i in 60 * 40:
		(end["b"] as Body).gas = 0.0
		d.step(DT, end["b"], end["p"])
	_expect(d.his == fixed and d.him.speed() < 0.5 and ground.contact(d.him.pos, 0.6).z <= 0.0, "T9: he stops past the line (%.1f m/s), his points %.0f then %.0f" % [d.him.speed(), fixed, d.his])


## Whole finals by a kind of driver: [won, drawn, lost].
func _final(kind: Array, sd: int, losses: int, best: float) -> Array:
	var you := 0.0
	var him := 0.0
	for run in [1, 2]:
		var r := _drive(run, sd + run, _driver(kind, sd * 2 + run), 60.0, best, losses)
		var d: T = r["d"]
		d.finish()
		you += float(r["you"])
		him += d.his
	return [roundi(you), roundi(him)]


func _finals() -> void:
	var wins := {}
	for row: Array in [["good", GOOD, 4000.0], ["clumsy", CLUMSY, 1700.0]]:
		var n := 0
		var eased := 0
		var all := PackedStringArray()
		for sd in FINALS:
			var r := _final(row[1], sd, 0, row[2])
			n += int(DriftEvent.final_outcome(r[0], r[1]) == "won")
			# All his points go by his share, so the kindest rematch of the same driving is this one's, eased.
			eased += int(DriftEvent.final_outcome(r[0], roundi(r[1] * float(T.EASE[2]))) == "won")
			all.append("%d:%d" % r)
		wins[row[0]] = [n, eased]
		print("check_drift_event: T7 finals, %s: %d of %d won, %d when eased (%s)" % [row[0], n, FINALS, eased, ", ".join(all)])
	_expect(int(wins["good"][0]) >= FINALS - 1, "T7: a good driver wins %d of %d" % [wins["good"][0], FINALS])
	_expect(int(wins["clumsy"][0]) < FINALS, "T7: a clumsy driver wins every first final")
	_expect(int(wins["clumsy"][1]) >= 1, "T7: a clumsy driver wins none of %d once eased" % FINALS)
	_expect(is_equal_approx(T.share_of(1700.0, 4000.0, 2), T.share_of(1700.0, 4000.0, 0) * float(T.EASE[2])) and T.share_of(9e9, 4000.0, 0) == T.SHARE.y, "T7: two losses ease him, a great best run does not lift him over his lap")
	var again := _drive(1, 1, _driver(GOOD, 1), 60.0, 4000.0)
	var twice := _drive(1, 1, _driver(GOOD, 1), 60.0, 4000.0)
	_expect(again["you"] == twice["you"] and (again["d"] as T).his == (twice["d"] as T).his, "T8: the same run twice differs")


func _cut() -> void:
	var q := int(DriftLine.data().get("event", {}).get("q_line", 0))
	var got := {}
	for row: Array in [["late", LATE], ["clumsy", CLUMSY]]:
		var all: Array[int] = []
		for sd in CUTS:
			var how := _driver(row[1], sd)
			var b := Body.new()
			var p := Points.new()
			b.place(line.at(0.0), line.yaw_at(0.0))
			var t := 0.0
			while t < 60.0 and not p.finished:
				how.call(b, p, t, null)
				b.step(DT, ground)
				p.tick(b, line, DT)
				t += DT
			p.bank()
			all.append(roundi(p.total))
		all.sort()
		got[row[0]] = all
		print("check_drift_event: Q the cut %d, a %s driver's runs %s" % [q, row[0], all])
	_expect(int(got["late"][CUTS / 2]) > q, "Q: a late driver's median is under the cut")
	_expect(int(got["clumsy"][CUTS - 1]) > q and int(got["clumsy"][0]) < q, "Q: the cut is not between a clumsy driver's worst and best")


# --- E: the event ----------------------------------------------------------------------------------

## An event as main.gd wires it, with stand-ins; `where` is the player's place and speed (the check moves it).
func _event(where: Dictionary, intro := {}) -> DriftEvent:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var w := EventWallet.new()
	w.intro = intro
	root.add_child(w)
	var ev := DriftEvent.new()
	ev.hud = hud
	ev.wallet = w
	ev.dialogue_node = dlg
	ev.log_on = true
	ev.tag = "drift"
	ev.colour = Color.ORANGE
	ev.gate = Vector2(1326.0, -787.0)
	ev.vehicle = func() -> Array: return [where["at"], where["kmh"], false, 0.0]
	ev.clock = func() -> float: return 22.0
	var car := Fakes.Car.new()
	world.add_child(car)
	ev._player_car = car
	ev.story_closed = func(id: String) -> bool: return QuestBook.is_done(w.intro, id)
	ev.story_finished = func(id: String) -> void: QuestBook.mark_done(w.intro, id)
	ev.invites = {"bokiem": ["Bokiem na Narodowym", "Sideways at the Narodowy"]}
	world.add_child(ev)
	ev.setup(world)
	ev.set_process(false)  # the check steps it
	ev.set_physics_process(false)
	return ev


## Every line the event said is a line of dialogue.json "bokiem" with both languages and a speaker (E7).
func _free(ev: DriftEvent) -> void:
	if _file_lines.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
		for l: Variant in (d.get("bokiem", []) if d is Dictionary else []):
			_file_lines[str(l[0])] = str(l[1])
	for l: Array in ev.said_lines:
		_said += 1
		_expect(_file_lines.get(str(l[1]), "") == str(l[2]) and str(l[3]) != "", "E7: said a line that is not dialogue.json's: %s" % [l])
	ev.hud.queue_free()
	ev.wallet.queue_free()
	ev._player_car.queue_free()
	if ev._ui_layer != null:
		ev._ui_layer.queue_free()
	ev.queue_free()


func _e1_gate() -> void:
	var where := {"at": Vector3(0, 0, 0), "kmh": 0.0}
	var ev := _event(where)
	var def := ev.story_def()
	# First 10 minutes plan row 7 (2026-12-10): before a night meet it is a locked RACES row only (how to open it), no FRIENDS row.
	var locked := QuestBook.story_facts([def], [22.0, 5], {})
	var tabs := QuestBook.tabs({"stories": locked})
	_expect(not StoryQuests.shown(def) and locked.size() == 1 and bool(locked[0].get("locked", false))
			and QuestBook.find(tabs, "story_" + str(def["id"]))[0] == "" and QuestBook.find(tabs, "race_" + str(def["id"]))[0] == "rivals",
			"E1: before a night meet the questline is only a locked RACES row in QUESTS")
	for k in 3600 * 2:
		ev._idle_tick(0.5)
	_expect(ev.phase == Activity.Phase.IDLE, "E1: Darek rang before the first night meet")
	# Quitting after the middle race leaves its wallet credit but no chapter result.
	ev.wallet.jobs["meet_race"] = 1
	for k in 3600 * 2:
		ev._idle_tick(0.5)
	_expect(not ev.gate_open() and not StoryQuests.shown(def) and ev.idle(),
			"E1: quitting the meet after the race leaves Bokiem locked and Darek quiet")
	for key: String in [DriftEvent.BEST_KEY, DriftEvent.FINAL_KEY]:
		ev.wallet.keep[key] = 1
		_expect(ev.gate_open() and StoryQuests.shown(def), "E1: an old save with %s still shows Bokiem" % key)
		ev.wallet.keep.erase(key)
	var run_key := QuestBook.RUN_KEY + DriftEvent.ID
	ev.wallet.intro[run_key] = 1
	_expect(ev.gate_open() and StoryQuests.shown(def), "E1: a saved Bokiem run mark keeps the gate open")
	ev.wallet.intro.erase(run_key)
	QuestBook.mark_done(ev.wallet.intro, "meet")
	var t := 0.0
	while ev.phase == Activity.Phase.IDLE and t < DriftEvent.FIRST_CALL.y + DriftEvent.RETRY + 1.0:
		ev._idle_tick(0.25)
		t += 0.25
	_expect(ev.phase == Activity.Phase.RING and t >= DriftEvent.FIRST_CALL.x, "E1: after a night meet Darek rings at %.0f s (want %.0f-%.0f)" % [t, DriftEvent.FIRST_CALL.x, DriftEvent.FIRST_CALL.y])
	_expect(StoryQuests.shown(def) and QuestBook.story_facts([def], [22.0, 5], {}).size() == 1, "E1: after a night meet the questline is in QUESTS")
	# A no: he rings again after NEXT_CALL, not before.
	ev.card_pressed(1)
	var t2 := 0.0
	while ev.phase == Activity.Phase.IDLE and t2 < DriftEvent.NEXT_CALL.y + DriftEvent.RETRY + 1.0:
		ev._idle_tick(0.5)
		t2 += 0.5
	_expect(ev.phase == Activity.Phase.RING and t2 >= DriftEvent.NEXT_CALL.x, "E1: after a no he rings again at %.0f s (want %.0f-%.0f)" % [t2, DriftEvent.NEXT_CALL.x, DriftEvent.NEXT_CALL.y])
	_expect((ev.hud as Fakes.Hud).toasts.size() > 0, "E1: a no gets Darek's line")
	# Build 23 moves the night meet off the stadium (street_meet.gd MEETS): Bokiem keeps its own car park,
	# so its name and ring never depend on a meet row (a missing row put the gate at INF, silently).
	var gname := DriftEvent.gate_name()
	var gat := DriftEvent.gate_point([52.2297, 21.0122])
	_expect(gname.size() == 2 and str(gname[0]) != "" and str(gname[1]) != "" and gat.is_finite(),
			"E1: Bokiem's car park has its own name and point, not a street_meet MEETS row")
	_free(ev)


func _e2_drive() -> void:
	var where := {"at": Vector3(900, 0, -400), "kmh": 30.0}
	var ev := _event(where, {"qdone_meet": 1})
	var entered := [0]
	ev.enter_hook = func() -> void: entered[0] += 1
	ev.ring()
	ev.card_pressed(0)  # the call: answered
	var hud := ev.hud as Fakes.Hud
	_expect(ev.phase == Activity.Phase.OFFER and hud.button_words == PackedStringArray(Activity.OFFER_BUTTONS),
			"E2: the offer's buttons are %s (want the one answer, BIORĘ / NIE TERAZ)" % hud.button_words)
	ev.card_pressed(0)  # WCHODZĘ
	var tp := ev.target_position()
	_expect(ev.phase == Activity.Phase.RUN and Vector2(tp.x, tp.z).distance_to(ev.gate) < 0.01, "E2: WCHODZĘ sets the gate's target (%s)" % tp)
	for k in 30:
		ev._run_tick(DT)
	_expect(entered[0] == 0, "E2: entered before the gate")
	where["at"] = Vector3(ev.gate.x + 2.0, 0.0, ev.gate.y)
	where["kmh"] = 20.0
	ev._run_tick(DT)
	_expect(entered[0] == 0, "E2: entered at 20 km/h (must stop in the ring)")
	where["kmh"] = 2.0
	for k in 30:
		ev._run_tick(DT)
	_expect(entered[0] == 1, "E2: stopping in the ring calls the stadium's hook %d times (want once)" % entered[0])
	_expect(ev.rescue_calls == Activity.RescueCalls.HOLD, "E6: the rescue calls are HOLD")
	_free(ev)


## An event in the stadium (the real one) at the stage the quest's run has reached.
func _inside() -> DriftEvent:
	var where := {"at": Vector3.ZERO, "kmh": 0.0}
	var ev := _event(where, {"qdone_meet": 1})
	where["at"] = Vector3(ev.gate.x, 0.0, ev.gate.y)
	ev.ring()
	ev.card_pressed(0)
	ev.card_pressed(0)
	ev._run_tick(DT)
	return ev


func _e3_qualifying() -> void:
	var ev := _inside()
	_expect(ev.inside() and ev.stage == DriftEvent.Stage.WARMUP, "E3: in at the gate, the warm-up first (inside %s, stage %d)" % [ev.inside(), ev.stage])
	_expect((ev._player_car as Node).process_mode == Node.PROCESS_MODE_DISABLED, "E5: the car waits at the gate with its process off")
	ev._warm_over()
	_expect(ev.stage == DriftEvent.Stage.QUALI and "start" in ev._ui.card_ids(), "E3: qualifying's card with START")
	ev._card_button("start")
	ev.run_over(1000, true)
	_expect("retry" in ev._ui.card_ids() and "leave" in ev._ui.card_ids(), "E3: a short run offers PONÓW and WYJDŹ (%s)" % ev._ui.card_ids())
	ev._retry()
	ev.run_over(ev.q_line + 500, false)
	_expect(not "to_final" in ev._ui.card_ids() and ev.quali_best == 1000, "E3: a run without the finish passes the cut (%s, best %d)" % [ev._ui.card_ids(), ev.quali_best])
	ev._retry()
	ev.run_over(1200, true)
	ev._leave()
	var w := ev.wallet as EventWallet
	_expect(ev.outcome == "out" and w.money == DriftEvent.OUT_ZL and not ev.won() and ev.phase == Activity.Phase.IDLE,
			"E3: two short runs and WYJDŹ: %s, %d zł (want out, %d), quest open %s" % [ev.outcome, w.money, DriftEvent.OUT_ZL, not ev.won()])
	_expect(int(w.keep.get(DriftEvent.QUALI_KEY, 0)) == 1200 and int(w.keep.get(DriftStars.run_key("osemka"), 0)) == 1200, "E3: the best run is kept (%s)" % w.keep)
	_free(ev)
	# The 100 zł is paid once ever: out again on a wallet that had it pays nothing.
	ev = _inside()
	ev.wallet.keep[DriftEvent.OUT_PAID_KEY] = 1
	ev._warm_over()
	ev._card_button("start")
	ev.run_over(1000, true)
	ev._leave()
	_expect(ev.outcome == "out" and (ev.wallet as EventWallet).money == 0, "E3: a second out pays %d zł (want 0: once ever)" % (ev.wallet as EventWallet).money)
	_free(ev)
	ev = _inside()
	ev._warm_over()
	ev._card_button("start")
	ev.run_over(ev.q_line + 10, true)
	_expect("to_final" in ev._ui.card_ids(), "E3: a run over the cut offers DO FINAŁU (%s)" % ev._ui.card_ids())
	_expect(ev._rematch() and (ev.wallet as EventWallet).saves > 0, "E3: leaving at that card loses the final")
	ev._card_button("to_final")
	_expect(ev.stage == DriftEvent.Stage.FINAL and int(ev.wallet.keep.get(DriftEvent.FINAL_KEY, 0)) == 1, "E3: DO FINAŁU opens the final and remembers it")
	_free(ev)


## The extra pair starts from zero, and a small win in that pair settles the final.
func _check_draw_pair() -> void:
	var ev := _inside()
	ev._open_final()
	ev.you_runs.assign([10000, 10000])
	ev.him_runs.assign([10000, 10000])
	ev.final_result(DriftEvent._sum(ev.you_runs), DriftEvent._sum(ev.him_runs))
	ev._card_button("again")
	ev._bar_frame()
	_expect(ev.you_runs.is_empty() and ev.him_runs.is_empty() and ev._ui.bar_you == 0 and ev._ui.bar_him == 0,
			"E4: the drawn pair leaked into the next pair")
	ev.drive.duel.his = 10000
	ev.run_over(10000, true)
	ev._card_button("start")
	ev.drive.duel.his = 10190
	ev.run_over(10500, true)
	_expect("take" in ev._ui.card_ids(), "E4: a 20500–20190 extra pair by itself should win the final")
	_free(ev)


## Use the real Wallet on a file that belongs only to this check.
func _settlement_wallet(ev: DriftEvent, name: String) -> Wallet:
	var old: EventWallet = ev.wallet
	var w := Wallet.new()
	w.path = "user://check_drift_%s_%d.cfg" % [name, OS.get_process_id()]
	w.intro = old.intro.duplicate(true)
	ev.wallet = w
	old.queue_free()
	return w


func _reload_wallet(w: Wallet) -> Wallet:
	var saved := Wallet.new()
	saved.path = w.path
	saved.load_save()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w.path))
	return saved


## A completed final reloads with its prize, paint and completion together.
func _check_final_write() -> void:
	var ev := _inside()
	var w := _settlement_wallet(ev, "final")
	var story := StoryQuests.new()
	story.wallet = w
	ev.story_closed = func(id: String) -> bool: return QuestBook.is_done(w.intro, id)
	ev.story_finished = story.mark_result.bind(false)
	ev.run_story = DriftEvent.ID
	ev._open_final()
	w.keep[DriftEvent.FINAL_LOST_KEY] = 2
	var before := w.write_count()
	ev.final_result(30000, 20000)
	_expect(w.write_count() == before + 1, "SV01: the final prize took %d writes" % (w.write_count() - before))
	var saved := _reload_wallet(w)
	_expect(saved.zl == DriftEvent.PRIZE_ZL and saved.respect == DriftEvent.PRIZE_RESPECT
			and saved.paints.has(DriftEvent.PAINT_ID) and QuestBook.is_done(saved.intro, DriftEvent.ID)
			and not saved.keep.has(DriftEvent.FINAL_LOST_KEY), "SV01: the reloaded final prize, paint or completion is missing")
	saved.free()
	story.free()
	_free(ev)


## A record with a single new star keeps the score, the star and its pay in one write.
func _check_track_write() -> void:
	var ev := _inside()
	var w := _settlement_wallet(ev, "track")
	ev._warm_over()
	ev._card_button("tracks")
	ev._ui.sheet.choose("wisla")
	ev._ui.press_card("start")
	var total := 1600
	ev.drive.points.finished = true
	ev.drive.points.total = total
	var before := w.write_count()
	ev.run_over(total, true)
	_expect(w.write_count() == before + 1, "SV06: the star and record took %d writes" % (w.write_count() - before))
	var saved := _reload_wallet(w)
	_expect(DriftStars.kept(saved.keep, "wisla") == 1 and saved.zl == DriftStars.STAR_ZL
			and int(saved.keep.get(DriftStars.run_key("wisla"), 0)) == total, "SV06: the reloaded record, star or reward is missing")
	saved.free()
	_free(ev)


func _e4_final() -> void:
	# A win.
	var ev := _inside()
	ev._open_final()
	ev._card_button("start")
	_expect(ev.drive.duel != null and ev.drive.duel.run == 1 and ev.drive.rival != null and ev.drive.rival.visible, "E4: the final's run 1 with Hrabia's car")
	var looks: Array = []
	for c: Node3D in [ev.drive.car, ev.drive.rival]:
		looks.append((((c.get("_body_mesh") as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray))
	# Painted metal only: both cars carry the same blue stripe on their plates.
	var metal: PackedVector2Array = ((ev.drive.rival.get("_body_mesh") as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	var same := 0
	for i in (looks[0] as PackedColorArray).size():
		same += int(metal[i].x == Models.HERO and looks[0][i] == looks[1][i] and looks[0][i].v > 0.4 and looks[0][i].v < 0.9 and looks[0][i].s > 0.5 and looks[0][i].h > 0.5 and looks[0][i].h < 0.7)
	_expect(looks[0] != looks[1] and same == 0, "E4: Hrabia's car wears the player's blue (%d points)" % same)
	ev._bar_frame()
	_expect(ev._ui.bar_on and not ev._ui.retry_on, "PT-105: the final shows the battle's totals, and no PONÓW")
	var saves := (ev.wallet as EventWallet).saves
	ev.wallet.keep[DriftEvent.FINAL_LOST_KEY] = 3
	ev.final_result(30000, 20000)
	_expect(ev.finals_lost() == 0, "E4: a win clears the finals lost in a row (%d)" % ev.finals_lost())
	var w := ev.wallet as EventWallet
	_expect("tracks" in ev._ui.card_ids(), "E4: a win's card shows the way to the tracks (%s)" % ev._ui.card_ids())
	_expect("take" in ev._ui.card_ids(), "E4: a win's card has ODBIERZ (%s)" % ev._ui.card_ids())
	_expect(w.money == DriftEvent.PRIZE_ZL and w.respect == DriftEvent.PRIZE_RESPECT and w.paints.has(DriftEvent.PAINT_ID) and ev.won() and w.saves > saves,
			"E4: a win is paid, done and saved on its card, before ODBIERZ: %d zł, %d respect, paints %s, done %s, saves %d→%d" % [w.money, w.respect, w.paints, ev.won(), saves, w.saves])
	ev._card_button("take")
	_expect(w.money == DriftEvent.PRIZE_ZL and ev.outcome == "won", "E4: ODBIERZ only closes (%d zł, %s)" % [w.money, ev.outcome])
	_expect(not Garage.find(DriftEvent.PAINT_ID).is_empty() and Garage.rule(DriftEvent.PAINT_ID, "red", 0, w.paints, 0) == "switch", "E4: the Bokiem paint is in the garage and owned")
	_expect(str(ev.quest_name()[0]) == str(DriftLine.word("practice")[0]), "E4: after the win the questline is %s" % [ev.quest_name()])
	# Never again by his clock; QUESTS still starts the practice.
	for k in 4000:
		ev._idle_tick(0.5)
	_expect(ev.phase == Activity.Phase.IDLE, "E4: Darek rang by his clock after the quest was won")
	_expect(not ev._ring_turn(DriftEvent.ID), "E4: the kit's ring turn refuses a won quest")
	ev.ring()
	ev.card_pressed(0)
	ev.card_pressed(0)
	_expect(ev.practice and ev.run_story == "", "E4: QUESTS' call after the win is the practice (practice %s)" % ev.practice)
	_free(ev)
	# A loss, the rematch, a draw.
	ev = _inside()
	ev._open_final()
	ev.final_result(10000, 20000)
	w = ev.wallet as EventWallet
	_expect(w.money == DriftEvent.LOST_ZL and "rematch" in ev._ui.card_ids(), "E4: a loss pays %d zł (want 250) and offers REWANŻ (%s)" % [w.money, ev._ui.card_ids()])
	ev._card_button("rematch")
	_expect(ev.finals_lost() == 1, "E4: a lost final counts once for the easier rematch (%d)" % ev.finals_lost())
	ev._card_button("start")
	_expect(ev.drive.duel.share < T.share_of(0.0, ev.drive.duel.lap.total(), 0) and is_equal_approx(ev.drive.duel.share, T.share_of(0.0, ev.drive.duel.lap.total(), 1)), "E4: the rematch's Hrabia is eased (%.2f of his lap)" % ev.drive.duel.share)
	_expect(ev.stage == DriftEvent.Stage.FINAL and ev.final_try == 2, "E4: REWANŻ starts the final again (try %d)" % ev.final_try)
	ev.final_result(20000, 20020)
	_expect("again" in ev._ui.card_ids(), "E4: a draw offers JESZCZE RAZ (%s)" % ev._ui.card_ids())
	ev._card_button("again")
	_expect(ev.pair == 1 and ev.stage == DriftEvent.Stage.FINAL, "E4: a draw is one more pair")
	ev.final_result(1000, 20000)
	ev._leave()
	_expect(ev.outcome == "lost" and not ev.won() and w.money == DriftEvent.LOST_ZL, "E4: a second loss pays nothing more: %s, %d zł (want %d)" % [ev.outcome, w.money, DriftEvent.LOST_ZL])
	_free(ev)
	# Once ever: a wallet that had the 250 zł gets none on a new visit's loss.
	ev = _inside()
	ev.wallet.keep[DriftEvent.LOST_PAID_KEY] = 1
	ev._open_final()
	ev.final_result(1000, 20000)
	_expect((ev.wallet as EventWallet).money == 0 and "rematch" in ev._ui.card_ids(), "E4: a loss after the paid one pays %d zł (want 0)" % (ev.wallet as EventWallet).money)
	_free(ev)
	# A draw is within 1 % of the larger total.
	_expect(DriftEvent.final_outcome(30000, 29800) == "draw" and DriftEvent.final_outcome(30000, 29600) == "won" and DriftEvent.final_outcome(29600, 30000) == "lost",
			"E4: a draw within 1 %% (30000-29800 %s, 30000-29600 %s)" % [DriftEvent.final_outcome(30000, 29800), DriftEvent.final_outcome(30000, 29600)])
	# After a reload: a won quest's name, invite and hello are the practice's (main.gd wires story_closed after story_def).
	ev = _event({"at": Vector3.ZERO, "kmh": 0.0}, {"qdone_meet": 1})
	ev.story = ev.story_def()
	QuestBook.mark_done((ev.wallet as EventWallet).intro, DriftEvent.ID)
	ev._idle_tick(0.1)
	var pr := DriftLine.word("practice")
	_expect(str(ev.story["pl"]) == str(pr[0]) and str(ev.invites[DriftEvent.ID][0]) == str(pr[0]) and _is_line([str(ev.story["hello"][0]).get_slice("\n", 0)], "practice"),
			"E4: a fresh event on a won wallet: %s, invite %s, hello %s" % [ev.story["pl"], ev.invites[DriftEvent.ID], ev.story["hello"]])
	_free(ev)
	# ...and a final lost before: the rematch's hello.
	ev = _event({"at": Vector3.ZERO, "kmh": 0.0}, {"qdone_meet": 1})
	ev.story = ev.story_def()
	ev.wallet.keep[DriftEvent.FINAL_KEY] = 1
	ev._idle_tick(0.1)
	_expect(_is_line(ev.story["hello"], "rematch"), "E4: after a lost final Darek's hello is the rematch's (%s)" % [ev.story["hello"]])
	_free(ev)
	# The rematch from QUESTS starts at the final.
	ev = _inside()
	ev.wallet.keep[DriftEvent.FINAL_KEY] = 1
	ev._close("quit")
	ev.ring()
	ev.card_pressed(0)
	ev.card_pressed(0)
	ev._run_tick(DT)
	_expect(ev.inside() and ev.stage == DriftEvent.Stage.FINAL, "E4: a rematch starts at the final (stage %d)" % ev.stage)
	_free(ev)


func _e5_quit() -> void:
	var ev := _inside()
	ev._warm_over()
	ev._card_button("start")
	ev._leave()  # the ✕ mid-run
	var w := ev.wallet as EventWallet
	_expect(ev.outcome == "quit" and w.money == 0 and not ev.inside() and (ev._player_car as Node).process_mode == Node.PROCESS_MODE_INHERIT
			and ev.hud.visible, "E5: ✕ inside: %s, %d zł, inside %s, car process %d" % [ev.outcome, w.money, ev.inside(), (ev._player_car as Node).process_mode])
	_free(ev)
	# ✕ on run 2's card (the final under way): quit, nothing paid, the final kept for a rematch.
	ev = _inside()
	ev._open_final()
	ev._card_button("start")
	ev.you_runs.append(9000)
	ev.him_runs.append(8000)
	ev.final_run = 2
	ev._ui.show_card("run 2", [["next", "next"]])
	ev._leave()
	w = ev.wallet as EventWallet
	_expect(ev.outcome == "quit" and w.money == 0 and not ev.won() and ev._rematch(), "E5: ✕ on run 2's card: %s, %d zł, rematch %s" % [ev.outcome, w.money, ev._rematch()])
	_free(ev)
	# ✕ on the podium card: the win stays (paid on the card).
	ev = _inside()
	ev._open_final()
	ev.final_result(30000, 20000)
	ev._leave()
	w = ev.wallet as EventWallet
	_expect(ev.outcome == "won" and w.money == DriftEvent.PRIZE_ZL and ev.won(), "E5: ✕ on the podium: %s, %d zł, won %s" % [ev.outcome, w.money, ev.won()])
	_free(ev)
	# ✕ on the drive to the gate: Darek calls again later, not never.
	var where := {"at": Vector3(900, 0, -400), "kmh": 30.0}
	ev = _event(where, {"qdone_meet": 1})
	ev._idle_tick(0.1)
	ev.ring()
	ev.card_pressed(0)
	ev.card_pressed(0)
	_expect(ev.stage == DriftEvent.Stage.DRIVE and ev.takes_abort(), "E5: on the drive the ✕ takes the run (stage %d)" % ev.stage)
	ev.abort()
	var t := 0.0
	while ev.phase == Activity.Phase.IDLE and t < DriftEvent.NEXT_CALL.y + DriftEvent.RETRY + 1.0:
		ev._idle_tick(0.5)
		t += 0.5
	_expect(ev.phase == Activity.Phase.RING, "E5: ✕ on the drive, Darek rings again at %.0f s (want by %.0f)" % [t, DriftEvent.NEXT_CALL.y])
	_free(ev)


## `pair` (a [pl, en]) is one of dialogue.json "bokiem"'s lines tagged `tag_`.
func _is_line(pair: Variant, tag_: String) -> bool:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for l: Variant in (d.get("bokiem", []) if d is Dictionary else []):
		if (l as Array).size() > 2 and str((l[2] as Dictionary).get("only", "")) == tag_ and str(l[0]) == str(pair[0]):
			return true
	return false


func _e6_holds() -> void:
	var where := {"at": Vector3.ZERO, "kmh": 0.0}
	var ev := _event(where, {"qdone_meet": 1})
	var pol := Police.new()
	pol.chase = true
	root.add_child(pol)
	ev.police = pol
	var entered := [0]
	ev.enter_hook = func() -> void: entered[0] += 1
	where["at"] = Vector3(ev.gate.x, 0.0, ev.gate.y)
	ev.ring()
	ev.card_pressed(0)
	ev.card_pressed(0)
	ev._run_tick(DT)
	_expect(entered[0] == 0 and (ev.hud as Fakes.Hud).toasts.size() > 0, "E6: no way in during a chase (a toast says lose the tail)")
	pol.chase = false
	ev._run_tick(DT)
	_expect(entered[0] == 1, "E6: in once the chase is over")
	pol.queue_free()
	_free(ev)


## E8: the tracks from the quest and back: a failed qualifying and a lost final go there to practise.
func _e8_tracks() -> void:
	var ev := _inside()
	var w := ev.wallet as EventWallet
	ev._warm_over()
	ev._card_button("start")
	ev.run_over(1000, true)
	ev._ui.press_card("tracks")
	_expect(ev.touring and ev._ui.card_ids() == PackedStringArray(["start", "quali"]), "E8: TORY after a short run: %s" % ev._ui.card_ids())
	ev._ui.sheet.choose("wisla")
	ev._ui.press_card("start")
	_expect(ev.line.key == "wisla" and ev.stage == DriftEvent.Stage.NONE, "E8: onto Wisła (%s)" % ev.line.key)
	ev.drive.points.finished = true
	ev.drive.points.total = 9000.0
	ev.drive.points.swings = 9
	ev.drive.finish()
	_expect(w.money == 2 * DriftStars.STAR_ZL and DriftStars.kept(w.keep, "wisla") == 5 and int(w.keep.get(DriftStars.run_key("wisla"), 0)) == 9000,
			"E8: two stars on Wisła pay %d zł (%s)" % [w.money, w.keep])
	ev._ui.press_card("retry")
	ev.drive.points.total = 9900.0
	ev.run_over(9900, false)
	_expect(int(w.keep.get(DriftStars.run_key("wisla"), 0)) == 9000 and w.money == 2 * DriftStars.STAR_ZL, "E8: a run without the finish is a best run or pays (%s)" % w.keep)
	_expect(int(w.keep.get(DriftEvent.QUALI_KEY, 0)) == 1000 and ev.quali_best == 1000, "E8: practising changes the qualifying's best, so Hrabia (%s)" % w.keep)
	ev._ui.press_card("tracks")
	ev._ui.press_card("quali")
	_expect(not ev.touring and ev.stage == DriftEvent.Stage.QUALI and ev.line.key == "osemka" and "start" in ev._ui.card_ids(), "E8: back to the qualifying on Ósemka (%s, stage %d)" % [ev.line.key, ev.stage])
	ev._card_button("start")
	ev.run_over(ev.q_line + 10, true)
	ev._card_button("to_final")
	ev.final_result(1000, 20000)
	ev._ui.press_card("tracks")
	_expect(ev._ui.card_ids() == PackedStringArray(["start", "rematch"]), "E8: TORY after a lost final: %s" % ev._ui.card_ids())
	ev._ui.sheet.choose("agrafka")
	ev._ui.press_card("start")
	ev._ui.show_card("x", [["tracks", "tracks"]])
	ev._ui.press_card("tracks")
	ev._ui.press_card("rematch")
	ev._card_button("start")
	_expect(ev.stage == DriftEvent.Stage.FINAL and ev.line.key == "osemka" and ev.drive.duel != null and ev.finals_lost() == 1, "E8: REWANŻ from the tracks is the final on Ósemka (%s, %d lost)" % [ev.line.key, ev.finals_lost()])
	_expect(not ev.won(), "E8: practising closes the quest")
	_free(ev)
	# ✕ in the chooser, then in again on the same run of the game: nothing of the last visit is left.
	ev = _inside()
	ev._open_final()
	ev.final_result(1000, 20000)
	ev.wallet.keep[DriftStars.run_key("wisla")] = 9000
	ev.wallet.keep[DriftEvent.QUALI_KEY] = 1000
	ev._ui.press_card("tracks")
	ev._ui.sheet.choose("wisla")
	ev._ui.press_card("start")
	ev._card_button("tracks")
	ev.quali_runs = 2
	ev._leave()
	_expect(not ev._ui.result_up(), "E8: the chooser stays open after the stadium is left")
	ev._enter_stadium()
	_expect(ev.stage == DriftEvent.Stage.FINAL and not ev._ui.sheet.visible and "start" in ev._ui.card_ids(), "E8: the chooser lies over the rematch's card (%s)" % ev._ui.card_ids())
	_expect(ev.quali_runs == 0 and ev.line.key == "osemka" and ev.best == ev._best_run() and ev.best != 9000, "E8: the next visit starts with the last one's runs or best (%d, %d)" % [ev.quali_runs, ev.best])
	_free(ev)
	# ✕ on a track after a short qualifying is out, as from its card.
	ev = _inside()
	ev._warm_over()
	ev._card_button("start")
	ev.run_over(1000, true)
	ev._ui.press_card("tracks")
	ev._leave()
	_expect(ev.outcome == "out" and (ev.wallet as EventWallet).money == DriftEvent.OUT_ZL and not ev.won(), "E8: ✕ on the tracks: %s, %d zł" % [ev.outcome, (ev.wallet as EventWallet).money])
	_free(ev)


## A stadium winner sees the chooser's next unearned goal on Darek's map pin, QUESTS and his offer.
func _next_star() -> void:
	var ev := _event({"at": Vector3.ZERO, "kmh": 0.0}, {"qdone_bokiem": 1})
	ev.story = ev.story_def()
	var keep: Dictionary = ev.wallet.keep
	var ids := DriftLine.ids()
	for id: String in ids:
		keep[DriftStars.stars_key(id)] = 7
	var id := "agrafka"
	keep[DriftStars.stars_key(id)] = 5
	ev._refresh_story()
	var ln := DriftLine.load_track(id)
	var goal: Array = ev.DriftPicker.goal_words(ln.goals[1], ln.rival)
	var pin: Array = ev.story["blurb"]
	var offer: Array = ev._offer_card()["body"]
	var invite: Array = ev._call_card()["about"]
	for i in 2:
		_expect(str(ln.title[i]) in str(pin[i]) and str(goal[i]) in str(pin[i]) and pin[i] in offer[i] and pin[i] in invite[i],
				"E9: Darek and the map agree on Agrafka's remaining star")
	var facts := QuestBook.story_facts([ev.story], [22.0, 1], ev.wallet.intro)
	var rows := QuestBook.tabs({"stories": facts})
	var at := QuestBook.find(rows, "race_bokiem")
	for tab: Dictionary in rows:
		if tab["key"] == at[0]:
			_expect(tab["items"][at[1]]["sub"] == pin, "E9: QUESTS names the same goal")
	keep[DriftStars.stars_key(id)] = 7
	ev._refresh_story()
	_expect(ev._practice_progress()["tally"][1] == "4 tracks · 12/12 stars" and
			not ev._practice_progress().has("next") and not str(ev._call_card()["about"][1]).contains(str(goal[1])),
			"E9: an earned star retires the invitation goal")
	_free(ev)


## W: the warm-up in the real stadium, the frames stepped by hand: by the test driver, whose slide
## two thumbs then swing over; by him alone to the line, by nobody but the gas.
func _warmup() -> void:
	var ev := _inside()
	ev.drive.pad.arrows = true
	ev.drive.bot = _pilot(GOOD, 1)
	var frames := 0
	var over_to := ""
	while ev.stage == DriftEvent.Stage.WARMUP and frames < 60 * 45:
		if over_to == "" and ev._warm_t >= DriftEvent.WARM_HOLD:
			over_to = "right" if ev.drive.body.angle() > 0.0 else "left"
			ev.drive.bot = null
			ev.drive.pad.driven = false
		ev.drive.pad._fingers = {0: "gas", 1: over_to}
		_step(ev)
		frames += 1
	print("check_drift_event: W a slide and a swing end the warm-up at %.1f s; Lena said %s" % [ev.drive.clock, _tags(ev)])
	_expect(ev.stage == DriftEvent.Stage.QUALI and ev.drive.clock < 15.0 and ev.drive.points.swings > 0, "W: the warm-up ends early after a slide and a swing (%.1f s, stage %d)" % [ev.drive.clock, ev.stage])
	_expect(_tags(ev).has("tip") and _tags(ev).has("warm_done"), "W: Lena's lines (%s)" % [_tags(ev)])
	_free(ev)
	ev = _inside()
	ev.drive.bot = _pilot(GOOD, 1)
	frames = 0
	while ev.stage == DriftEvent.Stage.WARMUP and frames < 60 * 45:
		_step(ev)
		frames += 1
	print("check_drift_event: W a whole lap ends it at %.1f s; Lena said %s" % [ev.drive.clock, _tags(ev)])
	_expect(ev.stage == DriftEvent.Stage.QUALI and ev.drive.clock < 40.0 and _tags(ev).has("warm_flick"), "W: the line ends the warm-up (%.1f s, stage %d, %s)" % [ev.drive.clock, ev.stage, _tags(ev)])
	_expect(ev.best == 0 and not ev.wallet.keep.has(DriftEvent.QUALI_KEY), "W: the warm-up is not a best run")
	_free(ev)
	# A spin while Lena is speaking: she says so next (it was lost, and a car spinning on its spot heard nothing).
	ev = _inside()
	for i in 30:
		_step(ev)
	var spun: Array[String] = ["spin"]
	var speaking: bool = ev._ui.saying()
	ev._tick_more(DT, spun)
	for i in 60 * 6:
		_step(ev)
	_expect(speaking and _tags(ev).has("spin"), "W: who spins hears about it (%s)" % [_tags(ev)])
	_free(ev)
	# A player who never slides hears about the handbrake; one who hits the wall, about the wall. It ends by itself.
	ev = _inside()
	frames = 0
	while ev.stage == DriftEvent.Stage.WARMUP and frames < 60 * 80:
		ev.drive.pad._fingers = {0: "gas"}
		_step(ev)
		frames += 1
	_expect(ev.stage == DriftEvent.Stage.QUALI and absf(ev.drive.clock - DriftEvent.WARM_LIMIT) < 1.0, "W: the gas alone: over after %.0f s (stage %d)" % [ev.drive.clock, ev.stage])
	_expect(_tags(ev).has("warm_kick") and _tags(ev).has("warm_wall"), "W: the gas alone hears %s" % [_tags(ev)])
	_free(ev)


func _step(ev: DriftEvent) -> void:
	ev._physics_process(DT)
	ev._ui._process(DT)
	ev._process(DT)


## The tags of what was said so far.
func _tags(ev: DriftEvent) -> Array:
	var out := {}
	for l: Array in ev.said_lines:
		out[str(l[0])] = true
	return out.keys()


func _words() -> void:
	for id: String in WORDS:
		var w := DriftLine.word(id)
		_expect(w.size() >= 2 and str(w[0]) != "" and str(w[1]) != "" and str(w[0]) != id, "E7: the stadium's word %s has both languages" % id)


func _e7_lines() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var group: Array = d.get("bokiem", []) if d is Dictionary else []
	var tags := {}
	for l: Variant in group:
		var ok: bool = l is Array and (l as Array).size() == 3 and str(l[0]) != "" and str(l[1]) != "" and l[2] is Dictionary and l[2].has("who") and l[2].has("only")
		_expect(ok, "E7: a \"bokiem\" line without both languages, a tag and a speaker: %s" % [l])
		if ok:
			tags[str(l[2]["only"])] = true
	for t: String in TAGS:
		_expect(tags.has(t), "E7: dialogue.json \"bokiem\" has no %s line" % t)
	for t: String in OB_TAGS:
		_expect(tags.has(t), "E7: 0b.5's %s line is missing" % t)
	_expect(group.size() >= 13, "E7: %d \"bokiem\" lines (0b.5 has 13)" % group.size())
	print("check_drift_event: E7 %d \"bokiem\" lines, %d tags; the events said %d lines, all from the file" % [group.size(), tags.size(), _said])
