extends "res://scripts/drift_stadium.gd"
## Bokiem na Narodowym, the side quest itself (F 2026-11-26: a side quest under ZADANIA / QUESTS, not a story
## chapter; docs/design/drift-narodowy.md 0b.5; on the steered car since 2026-12-26, docs/plans/2026-12-26-drift-rebuild.md).
## An activity of the kit by way of the stadium (drift_stadium.gd, the venue: its floor, cars, camera and
## practice), so one activity joins the director and the venue owner (venues.gd) with one line of main.gd.
##   - The gate: Darek „Bawarka" calls only once the first night meet is done (quest_book.gd's completion
##     mark for "meet"), FIRST_CALL s after it opens, again
##     NEXT_CALL s after a no (pacing.json "bokiem"), through the kit's `_ring_turn` and the call gate; never
##     again once the quest is won (the kit's `story_closed`: the MISSIONS RULE). Until the gate opens the
##     questline is not on the map nor in QUESTS (story_quests.gd `shown`).
##   - The call (WCHODZĘ / NIE DZIŚ) sends the player to the night meet's car park "Parking pod Narodowym"
##     (street_meet.gd MEETS `narodowy`); stopping in its ring opens the stadium (never in a chase: „Najpierw
##     zgub ogon”). Darek also waits there in person (story_quests.gd's start), and QUESTS phones him.
##   - Inside: ROZGRZEWKA (a run without points, Lena's tips by what the car does, over early after a WARM_HOLD s
##     slide and one swing), KWALIFIKACJE (a run's total against q_line, best kept, PONÓW without limit; WYJDŹ after a
##     run short of it: out, 100 zł), FINAŁ (two runs against Hrabia, drift_tandem.gd: run 1 he leads, run 2 you
##     lead; the live bar TY vs HRABIA; a draw is one more pair), the result card.
##   - Pay (wallet.gd): a win 800 zł, 150 respect and the "Bokiem" paint (garage.gd PAINTS `bokiem`) and
##     the quest done, on the result card; a lost final 250 zł and out in qualifying 100 zł, each once
##     ever (`keep` LOST_PAID_KEY, OUT_PAID_KEY); the rematch starts at the final (`keep` FINAL_KEY); a draw
##     is within DRAW_SHARE of the larger total; ✕ inside: back at the gate, nothing paid.
##   - TORY (docs/plans/2026-12-26-drift-tracks.md): after the win the questline is "Bokiem: trening" in QUESTS, the
##     same car on four tracks (drift_picker.gd), three stars on each (drift_stars.gd: the best run, the stars and their
##     money in `keep`). The card of a failed qualifying and of a lost final goes there too, to practise, and back.
##     A run without the finish is no best, no star and no cut. Hrabia's share goes by the best qualifying (QUALI_KEY)
##     alone, so practising never makes him harder.
## Words: dialogue.json "bokiem" (each line's `who`), the stadium's words in drift_tracks.json.
## Add-ons: Dialogue Manager not used (a two-button call and the stadium's cards; no branching scene);
## Beehave not used (Hrabia drives a recorded lap, drift_tandem.gd).
## Flags (dev_flags.gd): --drift=quest (the gate forced open, Darek calls at once), --drift=quest:bot (the
## whole quest played by itself: the call answered, the car put at the gate, the test driver of drift_pilot.gd
## drives, every card pressed; it logs "drift: quest over: ..."), --drift=final:bot (the same, straight to the final as a
## rematch), --drift=free:<track> (straight onto that track, no chooser; with :bot it drives itself).

const DriftStars := preload("res://scripts/drift_stars.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const Notebook := preload("res://scripts/notebook.gd")
const GameTimeX := preload("res://scripts/game_time.gd")
const Lang := preload("res://scripts/lang.gd")

## The final and the points, with the stadium (drift_stadium.gd `_part`).
static var DriftTandem: GDScript:
	get: return _part("drift_tandem")
static var DriftPoints: GDScript:
	get: return _part("drift_points")

const ID := "bokiem"
## The car park by the stadium, Bokiem's own (it was street_meet.gd's MEETS "narodowy" row, which the
## night meet's build-23 move to the left bank takes away; the drift stays at the stadium).
const GATE_SPOT := {"name": ["Parking pod Narodowym", "The car park by the National Stadium"], "ll": [52.241117, 21.043449]}
const PRIZE_ZL := 800
const PRIZE_RESPECT := 150
const LOST_ZL := 250
const OUT_ZL := 100
const PAINT_ID := "bokiem"
## wallet.gd `keep`: the best qualifying run, and "qualified once" (a rematch starts at the final). BEST_KEY is an old
## save's: the first game's points, only a sign that the stadium was open already.
const QUALI_KEY := "bokiem_quali"
const BEST_KEY := "bokiem_best_osemka"
const NO_HOURS := Vector2(-1.0, -1.0)
const FINAL_KEY := "bokiem_final"
## wallet.gd `keep`: the finals lost in a row, for the easier rematch (drift_tandem.gd EASE).
const FINAL_LOST_KEY := "bokiem_final_lost"
## The warm-up ends early after a slide held this long (s) and one swing, and by itself after WARM_LIMIT.
const WARM_HOLD := 1.6
const WARM_LIMIT := 60.0
## Lena's tips come at most this often (s) and show this long.
const TIP_GAP := 5.0
const TIP_S := 4.4
## Her tips' limits: too shallow (°) for SHALLOW_S s, too deep (°), no slide at all after NO_SLIDE s.
const SHALLOW := 26.0
const SHALLOW_S := 0.9
const TOO_DEEP := 72.0
const NO_SLIDE := 12.0
## Final totals within this share of the larger one are a draw: one more pair.
const DRAW_SHARE := 0.01
## wallet.gd `keep`: the consolation money is paid once ever (a lost final's, a short qualifying's).
const LOST_PAID_KEY := "bokiem_lost_paid"
const OUT_PAID_KEY := "bokiem_out_paid"
## "Najpierw zgub ogon" at most this often (s).
const TAIL_EVERY := 3.0
## Stopped in the gate's ring: under this (km/h).
const STOP_KMH := 8.0
## --drift=quest:bot: the cards are pressed this long after they show (s).
const BOT_CARD := 1.5
## --drift=quest:bot: the finals it plays before it gives up (the verify step wants the win).
const BOT_TRIES := 4

static var HOURS: Vector2 = Pacer.span("bokiem", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("bokiem", "first_call")
static var NEXT_CALL: Vector2 = Pacer.span("bokiem", "next_call")
static var RETRY: float = Pacer.num("bokiem", "retry")

enum Stage { NONE, DRIVE, WARMUP, QUALI, FINAL, PODIUM }

## The questline's def as story_quests.gd keeps it (main.gd sets it after `stories.add`): its name turns
## into "Bokiem: trening" once the quest is won.
var story: Dictionary = {}
## The car park's ring (map x, z); INF without the map's origin.
var gate := Vector2.INF
var stage := Stage.NONE
## This visit is the practice (the DEV page, --drift=free, or the questline once won).
var practice := false
## The qualifying cut (drift_tracks.json "event") and the board's other names.
var q_line := 1500
var board: Array = []
## What the stadium calls on arrival (the check counts it).
var enter_hook: Callable
## The run's outcome once closed: "won", "lost", "out", "quit".
var outcome := ""
var quali_runs := 0
var quali_best := 0
## The final: its attempt (picks Hrabia's laps), the run of the pair (1, 2), the tiebreak pairs, the totals.
var final_try := 0
var final_run := 1
var pair := 0
var you_runs: Array[int] = []
var him_runs: Array[int] = []
## Every [tag, pl, en, who] said this session (check_drift_event E7).
var said_lines: Array = []
## The questline's gate opened by itself (check and the --drift=quest flags).
var force_gate := false
var quest_bot := false
var police: Node
var dialogue_node: Node

## On the tracks (TORY), and the stage the player came from: NONE for the practice, QUALI or FINAL to go back to.
var touring := false
var _home := Stage.NONE
var _track := TRACK
var _next_mark := 0
var _told := false
## The tracks whose rival has already had a laugh this visit.
var _teased: Array[String] = []

var _call_in := INF
var _gate_was := false
var _dev_in := false
var _rng := RandomNumberGenerator.new()
## The warm-up's longest slide and the one it is in (s).
var _warm_t := 0.0
var _slide_t := 0.0
var _warm_said := {}
## A spin or a wall came while Lena spoke: she says that next.
var _owed := ""
var _tip_t := 0.0
var _shallow_t := 0.0
var _says: Array = []
var _bot_t := 0.0
var _paid := 0
var _lost_paid := false
## The win is paid on the result card (final_result), not on ODBIERZ.
var _won_paid := false
var _story_fresh := false
var _tail_t := 0.0


# --- the wiring ----------------------------------------------------------------------------------

func _init() -> void:
	rescue_calls = RescueCalls.HOLD  # Darek's night holds the rescue line's countdown (0b.5, E6)


func install(ctx: GameCtx) -> bool:
	if not super(ctx):
		return false
	tag = "drift"
	dialogue_node = ctx.dialogue
	police = ctx.police
	run_hours = HOURS
	var org: Array = ctx.data.get("origin", []) if ctx.data is Dictionary else []
	if org.size() == 2:
		gate = gate_point(org)
	_rng.randomize()
	return true


## The car park's name [pl, en].
static func gate_name() -> Array:
	return GATE_SPOT["name"]


## The car park's ring on the map from the map's origin ([lat, lon]).
static func gate_point(org: Array) -> Vector2:
	if org.size() != 2:
		return Vector2.INF
	return Notebook.project(org, float(GATE_SPOT["ll"][0]), float(GATE_SPOT["ll"][1]))


func setup(world: Node3D) -> void:
	super.setup(world)
	enter_hook = _enter_stadium
	var ev: Dictionary = DriftLine.data().get("event", {})
	q_line = int(ev.get("q_line", q_line))
	board = ev.get("board", [])


func joined(ctx: GameCtx) -> void:
	super.joined(ctx)
	var parts := _flag.split(":")
	if parts.is_empty() or not parts[0] in ["quest", "final"]:
		return
	force_gate = true
	quest_bot = parts.has("bot")
	autopilot = autopilot or quest_bot
	_bot = _bot or quest_bot
	if parts[0] == "final" and wallet != null:
		wallet.keep[FINAL_KEY] = 1
	get_tree().create_timer(1.5).timeout.connect(func() -> void:
		if phase == Phase.IDLE:
			_log("quest: the call (%s)" % _flag)
			ring())


## The questline for story_quests.gd (main.gd `_build_stories`, one line): its name, Darek, the gate.
func story_def() -> Dictionary:
	var call := _words("call")
	var name := quest_name()
	return {"id": ID, "pl": str(name[0]), "en": str(name[1]), "who": [StreetMeet.FRIEND, StreetMeet.FRIEND],
			"hello": [call[0], call[1]], "at": gate, "colour": colour, "hours": HOURS, "days": [],
			"call": ring, "meet": meet, "busy": busy, "idle": idle, "shown": shown, "practice_progress": _practice_progress}


## The questline's name now: the quest, or "Bokiem: trening" once won.
func quest_name() -> Array:
	return DriftLine.word("practice") if won() else DriftLine.word("quest_name")


## The quest was won (the kit's `story_closed`, main.gd: wallet.gd `intro` qdone_bokiem).
func won() -> bool:
	return story_closed_now(ID)


## The questline shows on the map and in QUESTS: its gate is open (or it was won).
func shown() -> bool:
	return gate_open() or won()


## A finished night meet opens the gate after the drag. Older Bokiem progress keeps it open.
func gate_open() -> bool:
	return force_gate or (wallet != null and (QuestBook.is_done(wallet.intro, "meet")
			or wallet.keep.has(BEST_KEY) or wallet.keep.has(FINAL_KEY)
			or wallet.intro.has(QuestBook.RUN_KEY + ID)))


# --- the call ------------------------------------------------------------------------------------

## Darek's own clock (pacing.json "bokiem"): FIRST_CALL s after the gate opens, NEXT_CALL after a no or
## a run that did not win, RETRY while something holds it; never once the quest is won (`_ring_turn`).
func _idle_tick(dt: float) -> void:
	if not _story_fresh:
		_story_fresh = true
		_refresh_story()  # main.gd wires story_closed after story_def(): the name and the hello now
	if won() or not gate_open():
		return
	if not _gate_was:
		_gate_was = true
		_call_in = _rng.randf_range(FIRST_CALL.x, FIRST_CALL.y)
		_log("gate open: Darek calls in %.0f s" % _call_in)
	_call_in -= dt
	if _call_in > 0.0:
		return
	_call_in = RETRY
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		return
	if not force_hours and not GameTimeX.may_call(HOURS, float(clock.call())):
		return
	if not free_now.call():
		return
	if _ring_turn(ID) and ring():
		_call_in = INF


## The questline's name, Darek's hello at the gate and the call card's invite as the quest stands now
## (won: "Bokiem: trening"; a final lost: the rematch). After a reload and after each visit.
func _refresh_story() -> void:
	var n := quest_name()
	invites[ID] = [str(n[0]), str(n[1])]
	if story.is_empty():
		return
	story["pl"] = str(n[0])
	story["en"] = str(n[1])
	var progress := _practice_progress()
	story["blurb"] = progress.get("next", DriftLine.word("blurb"))
	var hi: Array = _call_card()["about"]
	story["hello"] = [hi[0], hi[1]]


func _call_card() -> Dictionary:
	var w := _words("practice" if won() else ("rematch" if _rematch() else "call"))
	var next: Array = _practice_progress().get("next", [])
	return {"who": StreetMeet.FRIEND, "about": [w[0], w[1]] if next.is_empty() else
			["%s\n%s" % [w[0], next[0]], "%s\n%s" % [w[1], next[1]]]}


func _offer_card() -> Dictionary:
	var name := quest_name()
	var body := _words("car") if not won() and not _rematch() else _words("gate")
	var next: Array = _practice_progress().get("next", [])
	var about := [body[0], body[1]] if next.is_empty() else ["%s\n%s" % [body[0], next[0]], "%s\n%s" % [body[1], next[1]]]
	return {"title": [str(name[0]).to_upper(), str(name[1]).to_upper()], "body": about, "face": StreetMeet.FRIEND}


func _refused(timed_out: bool) -> void:
	var w := _words("decline")
	hud.toast(w[0], w[1])
	_call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)
	_log("call %s: Darek calls again in %.0f s" % ["rang out" if timed_out else "turned down", _call_in])


## The next call still comes on Darek's own clock when the offer is displaced.
func withdraw() -> void:
	if phase == Phase.OFFER:
		_call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y) * 0.5
	super.withdraw()


## A rematch is due: qualified once, not won yet.
func _rematch() -> bool:
	return wallet != null and int(wallet.keep.get(FINAL_KEY, 0)) > 0 and not won()


# --- the run -------------------------------------------------------------------------------------

## The DEV page's BOKIEM is the practice (the stadium's own), never the quest.
func _ask_in() -> void:
	_dev_in = true
	run_hours = NO_HOURS  # a test drive leaves the city's clock alone; the quest is an evening
	super._ask_in()
	run_hours = HOURS
	if phase != Phase.RUN:
		_dev_in = false


func _begin() -> void:
	practice = _dev_in or _flag.begins_with(FREE) or won()
	outcome = ""
	_paid = 0
	_lost_paid = false
	if practice:
		run_story = ""  # a practice before the win must not close the quest (activity.gd `finish`)
		stage = Stage.NONE
		if not _dev_in and won() and gate != Vector2.INF:
			_to_gate()  # Bokiem: trening from QUESTS: drive to the gate first
			return
		_enter_stadium()
		return
	_to_gate()


func _to_gate() -> void:
	stage = Stage.DRIVE
	if not practice and not _rematch():
		var w := _words("gate")
		hud.toast(w[0], w[1])
	if gate == Vector2.INF:
		_arrive()
		return
	set_target(gate)
	if quest_bot and _player_car != null:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if stage == Stage.DRIVE and phase == Phase.RUN:
				var y := _ground(gate)
				_player_car.global_position = Vector3(gate.x, y + 0.05, gate.y)
				_player_car.set("vel", Vector3.ZERO)
				_player_car.set("forward_speed", 0.0)
				_player_car.reset_physics_interpolation()
				_log("quest: the car put at the gate %.0f, %.0f" % [gate.x, gate.y]))
	_log("quest: to the gate %.0f, %.0f" % [gate.x, gate.y])


func _run_tick(_dt: float) -> void:
	if stage != Stage.DRIVE:
		return
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false]
	var at: Vector3 = v[0]
	var far := Vector2(at.x, at.z).distance_to(gate) if at != Vector3.INF else INF
	var name := gate_name()
	status(str(quest_name()[0]).to_upper(), "", "%d m" % int(far) if far != INF else "", [name[0], name[1]], 0.0)
	if far <= arrive and float(v[1]) <= STOP_KMH and not bool(v[2]):
		if police != null and police.has_method("chasing") and bool(police.chasing()):
			if Time.get_ticks_msec() / 1000.0 >= _tail_t:
				_tail_t = Time.get_ticks_msec() / 1000.0 + TAIL_EVERY
				var w := DriftLine.word("tail")
				hud.toast(str(w[0]), str(w[1]))
			return
		_arrive()


func _arrive() -> void:
	stage = Stage.NONE
	clear_target()
	hide_status()
	_log("quest: at the gate, in")
	if enter_hook.is_valid():
		enter_hook.call()


func stop_spot() -> Vector3:
	return _target if stage == Stage.DRIVE else Vector3.INF


func grounded() -> Array:
	return DriftLine.word("grounded") if inside() else []


func _can_abort() -> bool:
	return stage == Stage.DRIVE


## Into the stadium at the gate: the practice, the warm-up, or (a rematch) the final.
func _entered() -> void:
	_ui.stage = ""
	_ui.retry_on = true
	_ui.scored = true
	_ui.bar_on = false
	_ui.goal = ""
	touring = false
	quali_runs = 0  # this visit's: the last one's must not make its ✕ a short qualifying
	quali_best = 0
	_told = not practice  # the quest has Lena for that
	_home = Stage.NONE
	if practice:
		touring = true
		_track = TRACK
		var asked := ""
		for part in _flag.split(":"):
			if part in DriftLine.ids():
				asked = part
		if asked != "" or _bot:
			_track = asked if asked != "" else TRACK
			_go_track()
		else:
			_track = _next_track()
			_open_tracks()
		return
	lay(TRACK)
	best = _best_run()  # Ósemka's: the last visit may have ended on another track
	if _rematch():
		_open_final()
	else:
		_start_warmup()


## TORY: the chooser over the standing car.
func _open_tracks() -> void:
	if not touring:
		_track = _next_track()
	touring = true
	drive.over = true
	stage = Stage.NONE
	best = 0
	_ui.hide_result()
	_ui.stage = _w("tracks")
	_ui.goal = ""
	_ui.scored = true
	_ui.quiet()
	_ui.sheet.open(wallet.keep if wallet != null else {}, _track, {Stage.QUALI: "quali", Stage.FINAL: "rematch"}.get(_home, ""))


## The same recommendation on Darek's card, the map and the track chooser.
func _next_track() -> String:
	var id := DriftStars.next_track(wallet.keep if wallet != null else {})
	return _track if id == "" else id


func _practice_progress() -> Dictionary:
	if not won() or wallet == null:
		return {}
	var save: Dictionary = wallet.keep
	var tracks := DriftLine.ids().size()
	var count := DriftStars.kept_in_all(save)
	var total := tracks * DriftStars.EACH
	var id := DriftStars.next_track(save)
	var facts := {"tally": QuestBook.fmt("play_drift_tally", [tracks, count, total]),
			"compact": QuestBook.fmt("play_drift_compact", [count, total]), "missing": id != ""}
	if id != "":
		var track: Dictionary = DriftLine.data()["tracks"][id]
		var mask := DriftStars.kept(save, id)
		for i in DriftStars.EACH:
			if not mask & (1 << i):
				var goal: Array = DriftPicker.goal_words(track["goals"][i], track["rival"])
				facts["next"] = QuestBook.fmt("v_drift_next", [track["name"], goal])
				break
	return facts


## Onto the chosen track.
func _go_track() -> void:
	lay(_track)
	best = _best_run()
	_ui.stage = DriftUi.pick(line.title)
	_ui.hide_result()
	_new_run()
	if not _told:  # once a visit, on the first track
		_told = true
		_ui.say("", DriftUi.w("free_tip"), 9.0)


## Back from the tracks to where the quest stood.
func _go_home() -> void:
	touring = false
	_ui.hide_result()
	_ui.goal = ""
	lay(TRACK)
	drive.wait_at(0.0)
	if _home == Stage.FINAL:
		_open_final()
		return
	stage = Stage.QUALI
	best = quali_best
	_ui.stage = _w("quali")
	_ui.show_card(_quali_board(), [["start", "start"], ["tracks", "tracks"]])


func _start_warmup() -> void:
	stage = Stage.WARMUP
	_warm_t = 0.0
	_warm_said = {}
	_owed = ""
	_ui.stage = _w("warmup")
	_ui.scored = false
	_queue_say("tip")
	_new_run()
	_log("quest: warm-up")


func _new_run() -> void:
	_shallow_t = 0.0
	_warm_t = 0.0
	_slide_t = 0.0
	_bot_t = 0.0
	_next_mark = 0
	if stage == Stage.WARMUP:
		super._new_run()
		drive.limit = WARM_LIMIT
	elif stage == Stage.FINAL:
		if drive.make_rival():
			_cars.append(drive.rival)
			_flood_lit(drive.rival)
		var lap := final_try + pair * 2 + final_run
		_clock = 0.0
		drive.start(DriftTandem.make(final_run, lap, maxi(quali_best, int(wallet.keep.get(QUALI_KEY, 0)) if wallet != null else 0), finals_lost()))
		_apply_tiers()
		hud.cue("go")
		_log("final: run %d (pair %d, try %d, his lap %d at %.0f %%)" % [final_run, pair, final_try, lap % DriftTandem.laps().size(), drive.duel.share * 100.0])
	else:
		super._new_run()


# --- the frame ------------------------------------------------------------------------------------

func _tick_more(dt: float, said: Array[String]) -> void:
	if stage == Stage.WARMUP:
		_warm_frame(dt, said)
	elif stage == Stage.QUALI:
		# Lena's first bank and first zone of a qualifying visit.
		for what in said:
			var tag_ := "zone" if what == "zona" else "bank"
			if (what == "zona" or what.begins_with("bank")) and not _warm_said.has(tag_):
				_warm_said[tag_] = true
				_queue_say(tag_)
	elif touring:
		_track_frame()


## The track's trick counts live under the time, and Wisła says which bridge comes.
func _track_frame() -> void:
	var g: Array = line.goals[DriftStars.TRICK]
	_ui.goal = "%s %d / %d%s" % [_w("live_" + str(g[0])), DriftStars.has(g, drive.points), int(g[1]), " m" if str(g[0]) == "slide" else ""]
	if _next_mark < line.marks.size() and drive.points.s >= float(line.segments[int(line.marks[_next_mark][0])]["s0"]) - 6.0:
		_ui.say("", str(line.marks[_next_mark][1]), 2.4)
		_next_mark += 1


## The practice's bot goes again by itself; the quest's presses the cards.
func bot_again() -> bool:
	return stage == Stage.NONE


## Lena's tips by what the car does, one at a time, and the warm-up's early end.
func _warm_frame(dt: float, said: Array[String]) -> void:
	_tip_t -= dt
	var deg := absf(rad_to_deg(drive.body.angle()))
	var v: float = drive.body.speed()
	var sliding: bool = deg > DriftPoints.FROM and v > DriftPoints.SLOW
	_slide_t = _slide_t + dt if sliding else 0.0
	_warm_t = maxf(_warm_t, _slide_t)
	_shallow_t = _shallow_t + dt if sliding and deg < SHALLOW else 0.0
	var swung: bool = drive.points.swings > 0
	if _warm_t >= WARM_HOLD and swung:
		_queue_say("warm_done")
		_warm_over()
		return
	if said.any(func(w: String) -> bool: return w == "spin" or w.begins_with("lost")):
		_owed = "spin"
	elif _owed == "" and not _warm_said.has("warm_wall") and said.any(func(w: String) -> bool: return w.begins_with("hit")):
		_owed = "warm_wall"
	var tip := ""
	if _owed != "":
		tip = _owed
	elif deg > TOO_DEEP and v > DriftPoints.SLOW:
		tip = "warm_deep"
	elif swung and sliding:
		tip = "transition"
	elif _warm_t >= WARM_HOLD and sliding:  # it was said to a car that stood after a spin
		tip = "warm_flick"
	elif _shallow_t > SHALLOW_S:
		tip = "warm_shallow"
	elif drive.clock > NO_SLIDE and _warm_t < 0.3:
		tip = "warm_hand"
	elif not sliding and v > 9.0 and line.bend_ahead(drive.points.s, 14.0) != 0:
		tip = "warm_kick"
	if tip == "" or _tip_t > 0.0 or _ui.saying() or not _says.is_empty() or (_warm_said.has(tip) and tip != "spin"):
		return
	_warm_said[tip] = true
	_owed = ""
	_tip_t = TIP_GAP
	var l := _words(tip)
	_ui.say(str(l[2]), Lang.pick(str(l[0]), str(l[1])), TIP_S)


func _warm_over() -> void:
	drive.over = true
	stage = Stage.QUALI
	_ui.stage = _w("quali")
	_ui.scored = true
	_ui.show_card(_quali_board(), [["start", "start"]])
	_queue_say("bjorn")
	_queue_say("kaska")  # the board's two names, each with a line
	_log("quest: warm-up over (%.1f s, %d swings), qualifying" % [drive.clock, drive.points.swings])


## The qualifying card's board: the cut and the other two names with their scores.
func _quali_board() -> String:
	var lines := PackedStringArray(["%s · %s %s" % [_w("quali"), _w("q_line"), DriftUi.num(q_line)], ""])
	for b: Array in board:
		lines.append("%s  %s" % [str(b[0]), DriftUi.num(int(b[1]))])
	if quali_best > 0:
		lines.append("%s  %s" % [_w("you"), DriftUi.num(quali_best)])
	return "\n".join(lines)


## The final's live bar: the runs so far, this one's bank and the pile still at stake (a KONTAKT or a spin drops it).
func _bar_frame() -> void:
	_ui.retry_on = not stage in [Stage.FINAL, Stage.PODIUM]
	_ui.bar_on = stage == Stage.FINAL and not _ui.result_up()
	if not _ui.bar_on:
		return
	var live: bool = not drive.over and drive.duel != null
	_ui.bar_you = _sum(you_runs) + (roundi(drive.points.total + drive.points.pile) if live else 0)
	_ui.bar_him = _sum(him_runs) + (roundi(drive.duel.his) if live else 0)


func _process(dt: float) -> void:
	super(dt)
	if not inside() or _ui == null:
		return
	_bar_frame()
	if not _says.is_empty() and not _ui.saying():
		var l: Array = _says.pop_front()
		_ui.say(str(l[2]), Lang.pick(str(l[0]), str(l[1])), TIP_S)
	if quest_bot and _ui.result_up():
		_bot_t += dt
		if _bot_t >= BOT_CARD:
			_bot_t = 0.0
			_ui.press_card(bot_button(_ui.card_ids(), quali_runs, final_try))
	else:
		_bot_t = 0.0


## The test bot's press: the way on, PONÓW up to three qualifying runs, REWANŻ up to BOT_TRIES finals, else WYJDŹ.
static func bot_button(ids: PackedStringArray, runs_done: int, tries := 0) -> String:
	for id in ["take", "start", "to_final", "next", "again"]:
		if id in ids:
			return id
	if "retry" in ids and runs_done < 3:
		return "retry"
	if "rematch" in ids and tries < BOT_TRIES:
		return "rematch"
	return "leave" if "leave" in ids else (ids[0] if not ids.is_empty() else "")


# --- the cards inside ------------------------------------------------------------------------------

func _run_card(total: int, fresh: bool) -> void:
	match stage:
		Stage.NONE:
			_track_card(total, fresh)
		Stage.WARMUP:
			_warm_over()
		Stage.QUALI:
			quali_runs += 1
			if finished:
				quali_best = maxi(quali_best, total)
				_keep_best(QUALI_KEY, total)
				_keep_best(DriftStars.run_key(TRACK), total)
			if finished and total >= q_line:
				_keep_final()  # won now, whichever way the player leaves from here
				_ui.show_card("%s\n%s · %s\n%s %s" % [_w("passed"), _w("run"), DriftUi.num(total), _w("q_line"), DriftUi.num(q_line)], [["to_final", "to_final"]])
				_queue_say("quali_pass")
				hud.cue("win")
			else:
				_ui.show_card("%s\n%s · %s\n%s %s · %s %s" % [_w("short" if finished else "no_finish"), _w("run"), DriftUi.num(total), _w("q_line"), DriftUi.num(q_line),
						_w("best"), DriftUi.num(quali_best)], [["retry", "retry"], ["tracks", "tracks"], ["leave", "leave"]])
				_queue_say("retry" if drive.points.spins + drive.points.hits == 0 else "retry_rough")
				hud.cue("fail")
			_log("qualifying: run %d, %d (cut %d, best %d)" % [quali_runs, total, q_line, quali_best])
		Stage.FINAL:
			var duel: RefCounted = drive.duel
			you_runs.append(total)
			him_runs.append(roundi(duel.his))
			_log("final: run %d over: you %d, Hrabia %d (%d contacts, %d gifts, close %.1f s)" % [final_run, total, roundi(duel.his),
					duel.contacts, duel.gifts, duel.close_s])
			if final_run == 1:
				final_run = 2
				_ui.show_card("%s\n%s %s · %s %s" % [_w("run2"), _w("you"), DriftUi.num(_sum(you_runs)), _w("hrabia"), DriftUi.num(_sum(him_runs))], [["next", "start"]])
				_queue_say("hrabia_run2")
			else:
				final_result(_sum(you_runs), _sum(him_runs))


## A track's run: its points, what it earned, the goals with their stars.
func _track_card(total: int, fresh: bool) -> void:
	var save: Dictionary = wallet.keep if wallet != null else {}
	var got := DriftStars.earned(line.goals, drive.points) if finished else 0
	var hold := wallet != null and wallet.has_method("hold_save")
	if hold:
		wallet.hold_save()
	var paid: Array = DriftStars.take(save, line.key, got)
	if fresh:
		_keep_best(DriftStars.run_key(line.key), total)
	if int(paid[1]) > 0 and wallet != null:
		wallet.pay(int(paid[1]), int(paid[2]), "")
		_paid += int(paid[1])
		wallet.save()
	if hold:
		wallet.release_save()
	var head := "%s · %s" % [_w("no_finish" if not finished else "record" if fresh else "run"), DriftUi.num(total)]
	if fresh:
		best = total
	var lines := PackedStringArray()
	lines.append(DriftPicker.goals_text(line, DriftStars.kept(save, line.key), "\n", drive.points))
	if int(paid[0]) != 0:
		lines.append("")
		lines.append("%s  %s%s" % [_w("new_star") if DriftStars.count(paid[0]) == 1 else _w("new_stars") % DriftStars.count(paid[0]),
				_w("paid") % DriftUi.num(int(paid[1])), "" if int(paid[2]) == 0 else "\n" + _w("all_stars")])
		_fire_flames()
		_wave()
	_ui.show_card("\n".join(lines), [["retry", "retry"], ["tracks", "tracks"], ["leave", "leave"]], head)
	_rival_says(int(paid[0]), DriftStars.kept(save, line.key))
	hud.cue("win" if finished else "fail")
	_log("track %s: %d, stars %s, new %d, paid %d" % [line.key, total, DriftStars.line_of(DriftStars.kept(save, line.key)), DriftStars.count(paid[0]), int(paid[1])])


## The track's rival about it: once when beaten, and once a visit while not.
func _rival_says(fresh: int, kept: int) -> void:
	var bit := 1 << DriftStars.RIVAL
	if fresh & bit:
		_queue_say(line.key + "_won")
	elif not kept & bit and not line.key in _teased:
		_teased.append(line.key)
		_queue_say(line.key + "_lost")


## The pair's two runs are in: a win, a loss or a draw (one more pair).
func final_result(you: int, him: int) -> void:
	_ui.bar_on = false
	var line_t := "%s %s · %s %s" % [_w("you"), DriftUi.num(you), _w("hrabia"), DriftUi.num(him)]
	var how := final_outcome(you, him)
	if how == "draw":
		_ui.show_card("%s\n%s" % [_w("draw"), line_t], [["again", "again"]])
		_queue_say("draw")
		_log("final: a draw %d to %d, one more pair" % [you, him])
		return
	if how == "won":
		stage = Stage.PODIUM
		_award()  # paid and done here: the card only closes (Fable's review)
		_ui.show_card("%s\n%s\n\n%s" % [_w("won"), line_t, _prize_words()], [["take", "take"], ["tracks", "tracks"]])
		_queue_say("hrabia_lost")
		_queue_say("podium")
		_fire_flames()
		_wave()
		hud.cue("win")
	else:
		var paid := 0
		if wallet != null:
			wallet.keep_set(FINAL_LOST_KEY, finals_lost() + 1)
		if not _lost_paid and wallet != null and int(wallet.keep.get(LOST_PAID_KEY, 0)) == 0:
			wallet.keep[LOST_PAID_KEY] = 1  # once ever, not a tap to drain
			paid = LOST_ZL
			_paid += LOST_ZL
			wallet.pay(LOST_ZL, 0, "")
		_lost_paid = true
		var tail := "\n\n%s" % (DriftUi.w("paid") % DriftUi.num(paid)) if paid > 0 else ""
		_ui.show_card("%s\n%s%s" % [_w("lost_final"), line_t, tail], [["rematch", "rematch"], ["tracks", "tracks"], ["leave", "leave"]])
		_queue_say("hrabia_won")
		hud.cue("fail")
	_log("final: %s %d to %d" % [how, you, him])


## Finals lost to Hrabia in a row (a win clears it).
func finals_lost() -> int:
	return int(wallet.keep.get(FINAL_LOST_KEY, 0)) if wallet != null else 0


## A final's totals: "draw" within DRAW_SHARE of the larger, else "won" or "lost" (T8 counts with it).
static func final_outcome(you: int, him: int) -> String:
	if absi(you - him) <= roundi(DRAW_SHARE * maxi(you, him)):
		return "draw"
	return "won" if you > him else "lost"


## The win: 800 zł, 150 respect and the paint, and the questline marked done (story_finished), once.
func _award() -> void:
	if _won_paid:
		return
	_won_paid = true
	_paid += PRIZE_ZL
	var hold := wallet != null and wallet.has_method("hold_save")
	if hold:
		wallet.hold_save()
	if wallet != null:
		var paints: Variant = wallet.get("paints")
		if paints is Dictionary:
			(paints as Dictionary)[PAINT_ID] = int(Time.get_date_string_from_system().replace("-", ""))
		pay_result(PRIZE_ZL, PRIZE_RESPECT, ID, "won")
	if run_story != "" and story_finished.is_valid():
		story_finished.call(run_story)
	run_story = ""
	if wallet != null:
		wallet.keep_set(FINAL_LOST_KEY, null)
	if hold:
		wallet.release_save()


func _prize_words() -> String:
	var w := DriftLine.word("prize")
	return Lang.pick(str(w[0]) % [DriftUi.num(PRIZE_ZL), PRIZE_RESPECT], str(w[1]) % [DriftUi.num(PRIZE_ZL), PRIZE_RESPECT])


func _card_button(id: String) -> void:
	if touring and id in ["start", "quali", "rematch"]:
		if id == "start":
			_track = _ui.sheet.chosen
			_go_track()
		else:
			_go_home()
		return
	match id:
		"tracks":
			if not touring:
				_home = stage
			_open_tracks()
		"start", "next":
			_ui.hide_result()
			_new_run()
		"to_final", "rematch":
			_open_final()
		"again":
			pair += 1
			final_run = 1
			you_runs.clear()
			him_runs.clear()
			_ui.hide_result()
			_new_run()
		"take":
			_close("won")


## The final's first card: Hrabia's words, START.
func _open_final() -> void:
	stage = Stage.FINAL
	final_try += 1
	final_run = 1
	pair = 0
	you_runs.clear()
	him_runs.clear()
	_lost_paid = false
	_won_paid = false
	_keep_final()
	drive.over = true
	_ui.stage = _w("final")
	_ui.scored = true
	_ui.show_card(_w("run1"), [["start", "start"]])
	_queue_say("hrabia_intro")
	_queue_say("chase")
	_log("final: try %d" % final_try)


## The way to the final is open for good: the next visit starts there (`_rematch`).
func _keep_final() -> void:
	if wallet != null and int(wallet.keep.get(FINAL_KEY, 0)) == 0:
		wallet.keep[FINAL_KEY] = 1
		wallet.save()


## PONÓW: the practice's and the qualifying's without limit, the warm-up's again; none in the final.
func _retry() -> void:
	if not inside() or stage in [Stage.FINAL, Stage.PODIUM] or _ui.sheet.visible:
		return
	_ui.hide_result()
	_new_run()


## ✕ and WYJDŹ: the practice's end; WYJDŹ on a short qualifying card is out (100 zł), on a lost final's
## card the loss; the ✕ anywhere else is back at the gate with nothing paid (E5).
func _leave() -> void:
	if phase != Phase.RUN:
		return
	if stage == Stage.NONE:  # on the tracks: out of a run to the chooser's stage, and out as from the card that led here
		_close({Stage.QUALI: "out", Stage.FINAL: "lost", Stage.PODIUM: "won"}.get(_home, "practice"))
		return
	var card: bool = _ui.result_up()
	if card and stage == Stage.QUALI and quali_runs > 0 and quali_best < q_line:
		_close("out")
	elif card and stage == Stage.FINAL and _lost_paid:
		_close("lost")
	elif card and stage == Stage.PODIUM:
		_close("won")
	else:
		_close("quit")


## The run ends at the gate: what it pays, the toast, the log line, the questline's state.
func _close(how: String) -> void:
	outcome = how
	_exit_stadium()
	var w: Array = []
	match how:
		"won":
			_award()  # already paid on the card; a check that closes straight away pays here
			var p := DriftLine.word("prize")
			w = [str(p[0]) % [DriftUi.num(PRIZE_ZL), PRIZE_RESPECT], str(p[1]) % [DriftUi.num(PRIZE_ZL), PRIZE_RESPECT]]
		"out":
			if wallet != null and int(wallet.keep.get(OUT_PAID_KEY, 0)) == 0:
				wallet.keep[OUT_PAID_KEY] = 1  # once ever
				_paid += OUT_ZL
				wallet.pay(OUT_ZL, 0, "")
			var o := _words("out")
			w = [o[0], o[1]]
		"lost":
			var r := _words("rematch")
			w = [r[0], r[1]]
	if not w.is_empty():
		hud.toast(str(w[0]), str(w[1]))
	print("drift: quest over: %s, paid %d zł, qualifying %d runs (best %d, cut %d), final %s" % [how, _paid, quali_runs, quali_best, q_line,
			"%s to %s" % [_sum(you_runs), _sum(him_runs)] if not you_runs.is_empty() else "not driven"])
	end_how = "quit" if how == "quit" else "done"
	run_story = ""  # a win's was closed by _award
	_end(call_cool)
	_refresh_story()  # the name ("Bokiem: trening") and Darek's hello at the gate: the rematch, the practice
	if how != "won" and how != "practice":
		_call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)


func _ended() -> void:
	super._ended()
	if _call_in == INF and not won():
		_call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)  # ✕ on the drive must not silence Darek for good
	stage = Stage.NONE
	touring = false
	_home = Stage.NONE
	_dev_in = false
	_says.clear()


## The warm-up has no points, and the final's are paid by its own rules.
func _counts() -> bool:
	return stage in [Stage.NONE, Stage.QUALI]


func _cheers(total: int) -> bool:
	return touring or stage == Stage.PODIUM or (stage == Stage.QUALI and total >= q_line)


func _best_run() -> int:
	return int(wallet.keep.get(DriftStars.run_key(line.key), 0)) if wallet != null else best


func _keep_best(key: String, total: int) -> void:
	if wallet != null and total > int(wallet.keep.get(key, 0)):
		wallet.keep_set(key, total)


# --- words ---------------------------------------------------------------------------------------

## A line of dialogue.json "bokiem" with `tag`: [pl, en, who] ([tag, tag, ""] when it is missing).
func _words(tag_: String) -> Array:
	var l: Array = []
	if dialogue_node != null and dialogue_node.has_method("line"):
		l = dialogue_node.line(ID, tag_, true)
	if l.size() < 2:
		push_warning("drift_event.gd: no line '%s' in dialogue.json \"%s\"" % [tag_, ID])
		return [tag_, tag_, ""]
	var notes: Dictionary = l[2] if l.size() > 2 and l[2] is Dictionary else {}
	var out := [str(l[0]), str(l[1]), str(notes.get("who", ""))]
	said_lines.append([tag_] + out)
	return out


func _queue_say(tag_: String) -> void:
	_says.append(_words(tag_))


func _w(id: String) -> String:
	return DriftUi.w(id)


static func _sum(a: Array[int]) -> int:
	var n := 0
	for x in a:
		n += x
	return n
