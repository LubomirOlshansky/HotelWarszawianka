extends SceneTree
## The way onto the padel court (padel_door.gd): the choice of pixel or 3D offers both and gives up
## nothing when the player backs out, a first match of a visit is handed over once, practice never,
## an open match comes back in its own mode, and ten visits to the 3D court leave nothing behind.
##   godot --headless --path game --script res://tools/check_padel_door.gd -- --nosave

const Door := preload("res://scripts/padel_door.gd")
const Main := preload("res://scripts/main.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Trend := preload("res://scripts/trend_job.gd")

class SnapshotWallet extends Wallet:
	var snapshots: Array[ConfigFile] = []

	func _write_config(cfg: ConfigFile) -> void:
		snapshots.append(cfg)

## Stands for the city under the court: counts the touches that got past it.
class Under extends Node:
	var seen := 0
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			seen += 1

## Hunt 24 D01: main's own way in, with a door that only notes whether the HUD still held a pedal.
class NoteDoor extends Door:
	var let_go := false
	func enter(_i: Dictionary) -> void:
		let_go = hud.released

class PedalHud extends CanvasLayer:
	var released := false
	func release_all() -> void:
		released = true

class StubCar extends CharacterBody3D:
	var vel := Vector3.ZERO
	var forward_speed := 0.0

var door: Door
var purse := Wallet.new()
## How many visits opened the first-time lesson.
var lessons := 0
var ends: Array = []
var covers: Array = []
var games: Array = []
var bad := 0


func _initialize() -> void:
	_go.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad += 1
		print("padel door: FAIL ", what)


func _info(indoor: bool, story: bool, more := {}) -> Dictionary:
	var d := {"partner": "Kuba", "rivals": ["Prezes", "Zbyszek"], "hour": 12.0, "seed": 5, "indoor": indoor, "story": story,
		"on_game": func(g: Array) -> void: games.append(g)}
	d.merge(more)
	return d


## A brake held while the court takes the screen never hears the finger lift: the empty car reversed after the match.
func _pedals() -> void:
	var game := Main.new()
	var to := NoteDoor.new()
	game.hud = PedalHud.new()
	game.car = StubCar.new()
	to.hud = game.hud
	game.padel = to
	game._enter_padel({})
	_ok(to.let_go and not game.hud.visible, "the court opened with the HUD's pedals still held")
	for n: Node in [to, game.hud, game.car, game]:
		n.free()


func _enter(d: Dictionary) -> void:
	ends.clear()
	games.clear()
	covers.clear()
	door.enter(d)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	root.size = Vector2i(844, 390)
	var before := Performance.get_monitor(Performance.MEMORY_STATIC)
	purse.persistent = false
	root.add_child(purse)
	door = Door.new()
	door.wallet = purse
	root.add_child(door)
	door.done.connect(func(a: int, b: int, s: Dictionary) -> void: ends.append([a, b, s]))
	door.covered.connect(func(on: bool) -> void: covers.append(on))
	_pedals()
	await _pixels()
	_deciding_point()
	await _pixel_end()
	await _back_while_loading()
	await _choice()
	await _leaves_lesson()
	await _difficulty()
	await _training()
	await _counting()
	await _coming_back()
	await _failed_art()
	await _ten_visits()
	var stays := (Performance.get_monitor(Performance.MEMORY_STATIC) - before) / 1048576.0
	print("padel door: both courts left behind %.1f MB" % stays)
	_ok(lessons >= 1, "no first visit opened the lesson")
	_ok(not Door.settled(2, 99, 0.1) and not Door.settled(9, Door.SETTLE_FRAMES - 1, 1.0) and Door.settled(Door.SETTLE_MIN, Door.SETTLE_FRAMES, 0.2)
			and Door.settled(0, 0, Door.SETTLE_MAX), "the court shows only once drawn and quiet, and never later than SETTLE_MAX")
	# The 4.7.2 shader-lock deadlock (threaded_art.gd): the court and athletes come in on worker threads only.
	var Art := load("res://scripts/threaded_art.gd")
	_ok(Art.ready(Door.ART_3D), "the 3D court's art is held after the visits")
	_ok(Art.main_loads == 0, "3D padel art loaded on the main thread %d times (threaded_art.gd)" % Art.main_loads)
	_ok(stays < 60.0, "the courts are let go when the visit ends (%.1f MB stays)" % stays)
	if bad == 0:
		print("padel door: OK")
	door.queue_free()
	purse.queue_free()
	# The sound server lets go of the last sounds on its own clock.
	for i in 12:
		OS.delay_msec(25)
		await process_frame
	quit(1 if bad > 0 else 0)


## Without the 3D court on offer everything is as it was, and nothing of it is loaded or saved.
func _pixels() -> void:
	_enter(_info(false, true))
	_ok(door.inside and door.pick == null and door.pixel.inside, "no offer: straight to the pixel match")
	_ok(covers == [true], "no offer: the court covers the city at once")
	_ok(purse.keep.is_empty() and not ResourceLoader.has_cached(Door.COURT3D), "no offer: nothing saved, no 3D loaded")
	door.pixel._finish(2, 1)
	_ok(ends.size() == 1 and ends[0][0] == 2 and ends[0][1] == 1 and not ends[0][2]["quit"] and not door.inside, "no offer: the pixel result passes through")
	_ok(covers == [true, false], "no offer: the city shows again")
	var open := {Door.KEY: {"open_deska_story": {"look": "pixel", "games": [1, 0]}}}
	purse.keep = open.duplicate(true)
	_enter(_info(false, true))
	_ok(door.pixel.sim.games == [0, 0], "CH-01 a new story visit leaves abandoned pixel games behind")
	door.pixel._finish(0, 0, true)
	purse.keep = open
	_enter(_info(false, true, {"games": [1, 0]}))
	_ok(door.pixel.sim.games == [1, 0], "CH-01 a story visit with kept games resumes them")
	door.pixel._finish(1, 0, true)
	purse.keep = {}


## Every save around the deciding point can be the last one before the app closes.
func _deciding_point() -> void:
	var save := SnapshotWallet.new()
	var job := Trend.new()
	job.wallet = save
	job.phase = Trend.Phase.RUN
	job.order = {"stage": "arcade", "road": 1400.0, "late": true, "flew": true, "seed": 51}
	door.wallet = save
	var info := _info(false, true)
	info["on_game"] = job._padel_game
	_enter(info)
	door._on_pixel_game([1, 0])
	_ok(door._saved().has("open_deska_story") and save.keep.get(Trend.PADEL_GAMES_KEY, [0])[0] == 1,
			"DESKA deciding point: the first game is recoverable")
	save.snapshots.clear()
	door.pixel.finished.emit(2, 0, {})
	var decided := false
	for cfg: ConfigFile in save.snapshots:
		var court: Dictionary = cfg.get_value("keep", Door.KEY, {})
		var games_kept: Array = cfg.get_value("keep", Trend.PADEL_GAMES_KEY, [])
		var payable := games_kept == [2, 0, 51, {"road": 1400.0, "late": true, "flew": true}]
		_ok(court.has("open_deska_story") or payable,
				"DESKA deciding point: retiring the open match must leave a payable result in the same save")
		decided = decided or (not court.has("open_deska_story") and payable)
	_ok(decided, "DESKA deciding point: the final score and original payout terms are recoverable")
	door.pixel._finish(2, 0)
	door.wallet = purse
	job.free()
	save.free()


## A pixel match with the job's pay, played to its end through the door: the result card with the pay, a
## rematch that pays nothing, and an × whose tap stays off the city under it.
func _pixel_end() -> void:
	var city := Under.new()
	root.add_child(city)
	var pay := func(us: int, them: int) -> Dictionary: return {"zl": 10 * us + them, "respect": us}
	for story: bool in [true, false]:
		_enter(_info(false, story, {"reward": pay}))
		var px: Node = door.pixel
		# Off the clock: the card's hold is real time.
		px.set_process(false)
		if not story:
			px._menu = true
			px._open_menu()
			px._choose(&"cup")
		_pixel_win(px)
		_ok(px.stage == &"result" and px._result.get("won", false), "a decided pixel match shows its result (story %s): %s" % [story, px.stage])
		_ok(str(px._result.get("pay", "")).contains("20"), "the pixel result shows the job's pay: %s" % px._result.get("pay", "none"))
		await _frames(2)
		if story:
			px._choose(&"leave")
		else:
			_ok(int(door._saved()["cup"]["round"]) == 1, "a won pixel cup round moves the ladder on")
			px._choose(&"cup")
			_ok(px.stage == &"play" and px.pair == 1, "the next cup round is the next pair")
			_pixel_win(px)
			_ok(px._result.get("pay", "") == px.Words.shared("pay_friendly"), "the visit's second match pays: %s" % px._result.get("pay", ""))
			px._choose(&"club")
			_ok(px.stage == &"menu", "back to the start screen from the result")
			city.seen = 0
			var touch := InputEventScreenTouch.new()
			touch.position = px._quit_c()
			touch.pressed = true
			root.push_input(touch)
			_ok(not door.inside and city.seen == 0, "the × leaves (%s) and its tap reached the city %d times" % [not door.inside, city.seen])
		_ok(ends.size() == 1 and ends[0][0] == 2 and ends[0][1] == 0 and not ends[0][2].get("quit", false), "a pixel match is handed over once: %s" % [ends])
	city.queue_free()
	purse.keep.clear()
	ends.clear()


## Your pair wins every point, by the sim's own scoring, until the card is up.
func _pixel_win(px: Node) -> void:
	px._howto = false
	px.sim.end_warmup()
	for i in 4000:
		if px.stage == &"result":
			return
		if px.sim.phase == px.PadelSim.Phase.PLAY and px.sim.decided() < 0:
			px.sim._point(0, "winner")
		px._stop = 0.0
		if px.sim.over():
			# The card waits in real time: count it from the engine's start.
			px._end_t = 0.0
			OS.delay_msec(5)
		px._process(0.05)
		if px.sim.held and px.sim.phase == px.PadelSim.Phase.SERVE:
			px._press(px.PadelSim.Shot.DRIVE)


func _choice() -> void:
	door.offer_3d = true
	for indoor: bool in [false, true]:
		for how: String in ["close", "key"]:
			_enter(_info(indoor, not indoor))
			await _frames(2)
			_ok(door.pick != null and door.pick.cards.size() == 2 and covers.is_empty(), "the choice shows both over the city")
			_ok(door.pick.last == &"pixel", "a save from before the choice: pixel is highlighted")
			if how == "close":
				door.pick.close.pressed.emit()
			else:
				var e := InputEventAction.new()
				e.action = "ui_cancel"
				e.pressed = true
				door.pick._input(e)
			_ok(ends.size() == 1 and ends[0][2].get("cancelled", false) and not door.inside and games.is_empty(), "backing out by %s: cancelled, once" % how)
			_ok(purse.keep.is_empty(), "backing out saves nothing")
			await _frames(1)
	_enter(_info(true, false))
	await _frames(1)
	door.pick.cards[0].pressed.emit()
	_ok(door.pixel.inside and door.pick == null, "pixel chosen")
	door.pixel._finish(0, 2)
	await _visit(_info(false, false))
	_ok(door.court != null and StringName(door.court.stage) == &"title", "3D in free play opens on the club's title")
	_ok(covers == [true], "3D covers the city")
	door.court._on_menu(&"leave", {})
	_ok(ends.size() == 1 and ends[0][2].get("cancelled", false) and door.court == null, "left from the title: nothing was played %s" % [ends])
	_enter(_info(false, false))
	await _frames(1)
	_ok(door.pick.last == &"3d" and door.pick.cards.size() == 2, "the last choice is highlighted, both are on offer")
	door.pick.close.pressed.emit()


## Back while the 3D court loads: out at once, cancelled, nothing saved; going straight in again opens one
## court, not two (the backed-out visit's load must not open its court in the next visit).
func _back_while_loading() -> void:
	door.offer_3d = true
	_enter(_info(false, false))
	await _frames(1)
	door.pick.cards[1].pressed.emit()
	var loading: bool = door.court == null and not load("res://scripts/threaded_art.gd").ready(Door.ART_3D)
	print("padel door: backing out with the art %s" % ("still loading" if loading else "already in"))
	_ok(door.pick != null and door.pick._waiting, "the pick waits for the court")
	var e := InputEventAction.new()
	e.action = "ui_cancel"
	e.pressed = true
	door.pick._input(e)
	_ok(ends.size() == 1 and ends[0][2].get("cancelled", false) and not door.inside and door.court == null, "Back while loading: out, cancelled %s" % [ends])
	_ok(covers == [true, false], "Back while loading: the city shows again %s" % [covers])
	_ok(purse.keep.get(Door.KEY, {}).get("open_deska") == null, "Back while loading saves no open match")
	_enter(_info(false, false))
	await _frames(1)
	door.pick.cards[1].pressed.emit()
	for i in 600:
		if door.court != null:
			break
		await process_frame
	await _frames(10)
	var courts := door.get_children().filter(func(c: Node) -> bool: return c.get_script() != null and (c.get_script() as Script).resource_path == Door.COURT3D)
	_ok(door.court != null and courts.size() == 1, "in again after Back: one court (%d)" % courts.size())
	if door.court != null:
		door.court._on_menu(&"leave", {})
	await _frames(2)
	_ok(not door.inside and door.court == null, "left the court after Back")
	# The picks above saved "3d" as the last choice; the next tests start from a save from before the choice.
	purse.keep.clear()
	ends.clear()


## Goes in by the 3D card and waits for the court.
func _visit(d: Dictionary, confirm: bool = true) -> void:
	_enter(d)
	await _frames(1)
	if door.pick != null and door.court == null and not door.pick._done:
		door.pick.cards[1].pressed.emit()
	for i in 120:
		if door.court != null:
			break
		await process_frame
	# F 2026-12-20: the court enters under the opening card, lifted over the court's own layer, and the
	# card goes only once the court has drawn and settled (padel_door.gd `_reveal`), never the same frame.
	if door.court != null and door.pick != null:
		_ok(door.pick.layer > int(door.court.layer), "the opening card is under the court's layer while it settles")
		for i in 60:
			if door.pick == null:
				break
			await process_frame
		_ok(door.pick == null, "the opening card never left the settled court")
	elif door.court != null:
		_ok(false, "the opening card was dropped the frame the court entered (black court under its HUD on the phone)")
	if confirm and door.court != null and door.court._menus.screen() == &"difficulty":
		_tap_menu(&"start")
	# Skip saves the lesson as seen and goes on to what was asked for.
	if confirm and door.court != null and StringName(door.court.mode) == &"lesson":
		lessons += 1
		door.court._skip_lesson()
		_ok(bool((door._saved().get("settings", {}) as Dictionary).get("lesson", false)), "a skipped lesson is not saved as seen")


func _tap_menu(id: StringName) -> void:
	var menus: Control = door.court._menus
	var tween: Tween = menus.get("_tween")
	if tween != null and tween.is_valid():
		tween.kill()
	var ui: Control = menus.get("_ui")
	ui.position = Vector2.ZERO
	ui.modulate.a = 1.0
	menus.reveal(id)
	var rects: Dictionary = menus.layout()
	_ok(rects.has(id), "no %s on the %s sheet" % [id, menus.screen()])
	if rects.has(id):
		for down: bool in [true, false]:
			var touch := InputEventScreenTouch.new()
			touch.position = (rects[id] as Rect2).get_center()
			touch.pressed = down
			root.push_input(touch)


## Review W4: "Leave match" in the first lesson started the match. It leaves, and nothing is played or learned.
func _leaves_lesson() -> void:
	var old: Dictionary = purse.keep.duplicate(true)
	purse.keep = {}
	await _visit(_info(false, true), false)
	_tap_menu(&"start")
	_ok(door.court.mode == &"lesson", "first story opens the lesson")
	door.court.toggle_pause()
	door.court._on_menu(&"quit_match", {})
	_ok(not door.inside and ends.size() == 1 and ends[0][2].get("cancelled", false) and games.is_empty(), "leaving the lesson did not leave the court unplayed: %s" % [ends])
	_ok(not (door._saved().get("settings", {}) as Dictionary).get("lesson", false), "a lesson left half-way is saved as learned")
	purse.keep = old
	await _frames(2)


## A first-time story visit makes a real choice, then skips the lesson through its own button.
func _difficulty() -> void:
	var old: Dictionary = purse.keep.duplicate(true)
	purse.keep = {}
	await _visit(_info(false, true), false)
	var menus: Control = door.court._menus
	_ok(menus.screen() == &"difficulty" and not door._begun, "fresh story has a difficulty sheet before began")
	if menus.screen() == &"difficulty":
		_tap_menu(&"lvl2")
		_ok(not door._begun and not door._saved().has("preferred_level"), "selecting without Start did not save or begin")
		_tap_menu(&"start")
	_ok(door.court.mode == &"lesson" and not door._begun, "first story opens the lesson before competitive play")
	if door.court.mode == &"lesson":
		var skip: Rect2 = door.court._hud.layout()["lesson_skip_hit"]
		for down: bool in [true, false]:
			var touch := InputEventScreenTouch.new()
			touch.position = skip.get_center()
			touch.pressed = down
			door.court._unhandled_input(touch)
	if door.court.mode == &"story":
		_ok(bool((door._saved().get("settings", {}) as Dictionary).get("swipe_seen", false)), "the lesson's Skip did not save the swipe demo as seen")
	_ok(door.court.mode == &"story" and door.court.sim.difficulty == 2 and door._begun, "the lesson kept the confirmed Elite level")
	_ok(door._saved().get("preferred_level") == 2, "confirmed Elite was saved")
	door.court._on_menu(&"quit_match", {})
	await _visit(_info(false, true), false)
	menus = door.court._menus
	_ok(menus.screen() == &"difficulty" and menus.get("_level") == 2, "Elite is preselected on the next story visit")
	if menus.screen() == &"difficulty":
		_tap_menu(&"lvl1")
		_ok(menus.back(), "the story difficulty sheet handles Back")
	else:
		door.court._on_menu(&"quit_match", {})
	_ok(ends.size() == 1 and ends[0][2].get("cancelled", false) and covers == [true, false]
		and games.is_empty() and door.court == null and not door.inside, "Back on difficulty cancels and uncovers the city once")
	_ok(door._saved().get("preferred_level") == 2 and not door._saved().has("open_deska_story"), "Back saves neither Tour nor an open match")
	await _visit(_info(true, false))
	_tap_menu(&"match")
	_ok(door.court._menus.get("_level") == 2, "Elite is preselected on the walk-in match sheet")
	_tap_menu(&"lvl1")
	_tap_menu(&"start")
	_ok(door.court.sim.difficulty == 1 and door._saved().get("preferred_level") == 1, "walk-in Start saves and uses Tour")
	door.court._on_menu(&"leave", {})
	purse.keep = old


## A real 1v1 training win and loss flow through simulator scoring and the match's booking path.
func _training() -> void:
	var old: Dictionary = purse.keep.duplicate(true)
	purse.keep[Door.KEY] = {"play": "3d", "settings": {"lesson": true, "swipe_seen": true, "intro": false}, "streaks": [1, 2, 3]}
	await _visit(_info(true, false))
	for team: int in [0, 1]:
		_tap_menu(&"practice")
		_tap_menu(&"training")
		_tap_menu(&"lvl1")
		_tap_menu(&"start")
		_ok(door.court.sim.score.mode == &"training", "1v1 training uses competitive scoring")
		_points(12, team)
		_ok(door.court.sim.score.finished and door.court.sim.score.winner == team, "a real training match finished")
		for frame: int in 180:
			if door.court.stage == &"result":
				break
			door.court._advance(1.0 / 30.0)
		_ok(door.court.stage == &"result", "1v1 training shows its result")
		_ok(door._saved().get("streaks") == [1, 2, 3] and games.is_empty(), "training finish for team %d changed the competitive streak or booked pay" % team)
		_tap_menu(&"to_title")
	_tap_menu(&"leave")
	_ok(ends.size() == 1 and ends[0][2].get("cancelled", false), "training leaves without a competitive result")
	purse.keep = old



## Review OP21-E4: a court file that failed to load once (low memory) is asked again on the next visit, not held
## as broken until the app restarts.
func _failed_art() -> void:
	var Art := load("res://scripts/threaded_art.gd")
	var athlete: String = Door.ART_3D[1]
	Art._hold(athlete, null)
	_ok(not Art.failed(Door.ART_3D).is_empty(), "the planted failed load is not seen as failed")
	await _visit(_info(true, false))
	_ok(door.court != null and Art.failed(Door.ART_3D).is_empty(), "a visit after a failed court load did not load it again")
	if door.court != null:
		_tap_menu(&"leave")


func _win(us: int, them: int) -> void:
	var s: RefCounted = door.court.sim.score
	s.games = Vector2i(us, them)
	s.winner = 0 if us > them else 1
	s.finished = true
	if not door.court.mode in door.PRACTICE:
		door.court._book()
	door.court._finish()


## Our pair wins points by the simulation's own rules, and the match hears of them as in play.
func _points(n: int, team: int = 0) -> void:
	var sim: RefCounted = door.court.sim
	for i in n:
		sim._events = [] as Array[Dictionary]
		sim._point(team, &"Double bounce", Vector3.ZERO)
		for e: Dictionary in sim._events:
			door.court._on_event(e)


func _counting() -> void:
	# Kuba's match: no title, first to two, one result.
	await _visit(_info(false, true))
	_ok(StringName(door.court.mode) == &"story" and StringName(door.court.stage) != &"title", "Kuba's match starts itself, first to two")
	_win(2, 1)
	_ok(ends.is_empty() and games == [[2, 1]], "the result is kept while its screen is open")
	door.court._on_menu(&"to_title", {})
	_ok(ends.size() == 1 and ends[0][0] == 2 and ends[0][1] == 1 and not ends[0][2]["quit"], "Kuba's match is handed over once: %s" % [ends])
	await _visit(_info(false, true))
	door.court._on_menu(&"quit_match", {})
	_ok(ends.size() == 1 and ends[0][2]["quit"] and not ends[0][2].get("cancelled", false), "Kuba's match left early: a quit, not a loss")
	# Free play: practice does not count, the first match does, the second does not.
	await _visit(_info(true, false))
	for mode: StringName in [&"practice", &"target"]:
		door.court._begin(mode, 0)
		_win(3, 0)
	_ok(games.is_empty() and ends.is_empty(), "practice is never counted")
	# The result screen shows the job's own sum for the match that pays, and nothing for a rematch.
	door._info["reward"] = func(us: int, them: int) -> Dictionary: return {"zl": 10 * us + them, "respect": us}
	door.court._begin(&"quick", 1)
	_win(1, 3)
	_ok(door._reward() == {"zl": 2, "respect": 0}, "the first match's result shows %s" % door._reward())
	door.court._begin(&"quick", 1)
	_win(3, 0)
	_ok(door._reward().is_empty(), "a rematch's result shows pay: %s" % door._reward())
	door.court._on_menu(&"leave", {})
	_ok(games == [[0, 2]] and ends.size() == 1 and ends[0][0] == 0 and ends[0][1] == 2, "the visit's first match counts, once: %s %s" % [games, ends])
	_ok(ends[0][2].get("played") == ["gemy 1:3", "games 1-3"], "the job is told a score nobody played: %s" % [ends[0][2].get("played")])


func _coming_back() -> void:
	# The phone closes the app in the middle of Kuba's match: the door is gone, the save stays.
	await _visit(_info(false, true))
	_points(4)
	_ok(door.court.sim.score.games == Vector2i(1, 0) and games == [[1, 0]], "each open game of Kuba's match is told to the job")
	var saved := purse.keep.duplicate(true)
	door.court._on_menu(&"quit_match", {})
	purse.keep = saved.duplicate(true)
	await _visit(_info(false, true, {"games": [1, 0]}), false)
	_ok(door.court != null and door.court.sim.score.games == Vector2i(1, 0) and door.court.sim.score.service_game == 1, "Kuba's 3D match goes on in 3D at 1:0")
	_ok(door.court._menus.screen() != &"difficulty", "resumed story skips the difficulty sheet")
	_points(4)
	_ok(door.court.sim.score.finished and games == [[2, 0]], "the last point books the match at once, before its result is on show: %s" % [games])
	door.court.stage = &"play"
	door.court._controls.replay_requested.emit()
	_ok(StringName(door.court.stage) == &"play", "a decided match does not go into a replay it can't come back from")
	door.court._on_menu(&"quit_match", {})
	_ok(ends.size() == 1 and ends[0][0] == 2 and not ends[0][2]["quit"], "leaving on the last point card still wins Kuba's match: %s" % [ends])
	purse.keep = {}
	_enter(_info(false, true, {"games": [1, 0]}))
	_ok(door.pixel.inside and door.pick == null, "an open match from an old save goes on in pixels")
	door.pixel._finish(1, 0, true)
	purse.keep = {}
	# A pixel match closed in the middle goes on in pixels, with its pair and kind; its cup is the 3D court's.
	purse.keep[Door.KEY] = {"cup": {"round": 2, "titles": 1}}
	_enter(_info(false, false))
	await _frames(1)
	door.pick.cards[0].pressed.emit()
	_ok(door.pixel.stage == &"menu" and int(door.pixel.cup["round"]) == 2, "a free pixel visit opens on its start screen, the cup shared")
	door.pixel._choose(&"cup")
	door.pixel._on_game.call([1, 0])
	saved = purse.keep.duplicate(true)
	door.pixel._finish(1, 0, true)
	purse.keep = saved
	_enter(_info(false, false))
	_ok(door.pick == null and door.pixel.stage == &"play" and door.pixel.pair == 2 and door.pixel.mode == &"cup" and int(door.pixel.sim.games[0]) == 1,
		"a pixel cup round goes on where it stood: %s %d" % [door.pixel.stage, door.pixel.pair])
	# Hunt 24 D05: a free match picked up again keeps the club's buttons on its result.
	var ways := (door.pixel._make_result()["buttons"] as Array).map(func(b: Array) -> StringName: return b[0])
	_ok(ways.has(&"club"), "a free pixel match picked up again has no way back to the club on its result: %s" % [ways])
	door.pixel._finish(1, 0, true)
	purse.keep = {}
	await _visit(_info(true, false))
	door.court._begin(&"full", 2)
	door.court.sim.resume(Vector2i(2, 2), Vector2i(1, 0), 10, -1)
	door.court.tally.smashes = 5
	_points(4)
	_ok(games.is_empty(), "free play's open games stay out of the first-to-two save")
	saved = purse.keep.duplicate(true)
	(saved[Door.KEY] as Dictionary)["preferred_level"] = 1
	door.court._on_menu(&"leave", {})
	purse.keep = saved
	# Hunt 24 D04: with 3D gone (a lower picture level) only the pixel start screen is shown, then closed: the open match waits (below).
	door.offer_3d = false
	_enter(_info(true, false))
	_ok(door.pixel.inside and door.pixel.stage == &"menu", "without 3D a free visit opens the pixel start screen")
	door.pixel.leave()
	door.offer_3d = true
	# A visit to the other court in between, in pixels, touches nothing here.
	_enter(_info(false, false))
	await _frames(1)
	door.pick.cards[0].pressed.emit()
	door.pixel._finish(0, 2)
	await _visit(_info(true, false))
	var s: RefCounted = door.court.sim.score
	_ok(s.service_game == 11 and s.ends == 1 and door.court.tally.smashes == 5 and door.court.tally.points.x == 4, "service, ends and numbers go on too: %d %d %s" % [s.service_game, s.ends, door.court.tally.points])
	_ok(StringName(door.court.mode) == &"full" and s.games == Vector2i(3, 2) and s.sets == Vector2i(1, 0), "a free match goes on where it stood")
	_ok(door.court.sim.difficulty == 2 and door.court._menus.screen() != &"difficulty"
		and door._saved().get("preferred_level") == 1, "resume keeps its own difficulty and skips the sheet")
	door.court._on_menu(&"leave", {})
	purse.keep = {}


func _ten_visits() -> void:
	var nodes := 0
	var objects := 0
	var memory := 0.0
	for i in 11:
		await _visit(_info(i % 2 == 1, false))
		door.court._begin(&"quick", 0)
		await _frames(30)
		door.court._on_menu(&"leave", {})
		await _frames(6)
		if i == 1:
			nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			objects = int(Performance.get_monitor(Performance.OBJECT_COUNT))
			memory = Performance.get_monitor(Performance.MEMORY_STATIC)
	var now := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var now_o := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var grown := (Performance.get_monitor(Performance.MEMORY_STATIC) - memory) / 1048576.0
	print("padel door: after ten visits %d nodes (%d), %d objects (%d), %+.2f MB" % [now, nodes, now_o, objects, grown])
	_ok(now == nodes and int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) == 0, "no node stays behind")
	_ok(now_o <= objects + 20 and grown < 2.0, "ten visits do not pile up objects or memory")
	_ok(AudioServer.bus_count < 30, "no audio bus stays behind (%d)" % AudioServer.bus_count)
