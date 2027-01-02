extends SceneTree
## The arcade padel match at WTS DESKA (padel_sim.gd, padel_match.gd; docs/design/padel.md).
## Checks that:
## - the trajectory solver lands a ball where it was aimed and clears the net;
## - SEEDS whole matches with the human on autopilot each end (one side two games) inside MATCH_MAX
##   s of play, with no stuck rally, real rallies (on average RALLY_MIN hits or more), both pairs
##   winning points, smashes and balls off the glass across the set, the score always legal
##   (0/15/30/40, the golden point at 40:40);
## - an idle human (no taps) loses every point it should play: the rivals win 2:0;
## - the committed swing (critique-padel.md 3.1): a tap books the best contact the ball's flight offers
##   and grades its timing against the closing ring (CZYSTO, DOBRZE, ...). Three hands, SEEDS matches
##   each: a tap on the ring (45 ms error) wins at least 55%, a clumsy one (110 ms) fewer, a button
##   masher at most 25%; each prints its win rate, its share of the pair's balls and the match time;
## - the CZYSTO window in play (PT-61): taps 0.05, 0.08 and 0.11 s early or late, at a steady 60 fps
##   and at a jittery 30-60 fps, book the error the tap really made (within one frame), and only the
##   0.05 s ones grade CZYSTO;
## - the rules: a ball into the net, one into the glass before its bounce, a second bounce and a
##   ball over the fence after the bounce each give the point to the right side;
## - the match's view (padel_match.gd) has every line in Polish and English (dialogue.json group
##   padel_match, one key each in PadelMatch.KEYS).
##   godot --headless --path game --script res://tools/check_padel.gd

const PadelSim := preload("res://scripts/padel_sim.gd")
const PadelMatch := preload("res://scripts/padel_match.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Pairs := preload("res://scripts/padel_pairs.gd")
const Figures := preload("res://scripts/padel_px/figures.gd")
const Court := preload("res://scripts/padel_px/court.gd")
const Words := preload("res://scripts/padel_px/words.gd")
const PadelShots := preload("res://tools/padel_shots.gd")

const SEEDS := 24
const STEP := 1.0 / 60.0
const MATCH_MAX := 900.0
const RALLY_MIN := 5.0
const DECENT_S := 0.045
const CLUMSY_S := 0.11

var fails: Array[String] = []


func _initialize() -> void:
	await process_frame
	_pad()
	_shots_out()
	_solver()
	_grades()
	_window()
	_matches()
	_idle()
	_hands()
	_warmup()
	_rules()
	await _settle()
	_steer()
	_score_log()
	_lines()
	_art()
	_visit()
	_guests()
	if fails.is_empty():
		print("check_padel: OK")
	for f in fails:
		print("check_padel: FAIL " + f)
	# The sound server lets go of the last sounds on its own clock; quitting before that reads as a leak.
	for i in 12:
		OS.delay_msec(25)
		await process_frame
	quit(0 if fails.is_empty() else 1)


## The first match and its warm-up can be played without a touch or key.
func _pad() -> void:
	var old_size := root.size
	root.size = Vector2i(1280, 720)
	var view := PadelMatch.new()
	root.add_child(view)
	view.enter({"howto": true})
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	view._input(a)
	if view._howto or not view.sim.warming():
		_fail("E14: pad A did not dismiss Padel's how-to into the warm-up")
	view._input(a)
	var lob := InputEventJoypadButton.new()
	lob.button_index = JOY_BUTTON_X
	lob.pressed = true
	view._input(lob)
	if view._hit_press <= 0.0 or view._lob_press <= 0.0:
		_fail("E14: Padel A and X did not swing and lob")
	var first := InputEventScreenTouch.new()
	first.position = Vector2(160.0, 530.0)
	first.pressed = true
	view._input(first)
	var drag := InputEventScreenDrag.new()
	drag.position = first.position + Vector2(20.0, 0.0)
	view._input(drag)
	var second := InputEventScreenTouch.new()
	second.index = 1
	second.position = first.position + Vector2(40.0, 0.0)
	second.pressed = true
	view._input(second)
	second.pressed = false
	view._input(second)
	drag.position = first.position + Vector2(10.0, 0.0)
	view._input(drag)
	if not view._stick_on or view._stick_base != first.position or view._stick_knob != drag.position:
		_fail("IN-08 padel must keep the first steering touch when another finger lifts")
	first.pressed = false
	view._input(first)
	var motion := InputEventJoypadMotion.new()
	preload("res://scripts/gamepad.gd").install()
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = 1.0
	Input.parse_input_event(motion.duplicate() as InputEventJoypadMotion)
	Input.flush_buffered_events()
	view._process(STEP)
	if view.sim.stick.x <= 0.5:
		_fail("E14: the left stick did not move the Padel player")
	motion.axis_value = 0.0
	Input.parse_input_event(motion.duplicate() as InputEventJoypadMotion)
	Input.flush_buffered_events()
	for what: int in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_PAUSED]:
		var key := InputEventKey.new()
		key.keycode = KEY_W
		key.pressed = true
		view._input(key)
		var touch := InputEventScreenTouch.new()
		touch.index = 5
		touch.position = Vector2(4.0, root.get_visible_rect().size.y * 0.8)
		touch.pressed = true
		view._input(touch)
		if view._keys == Vector2.ZERO or not view._stick_on:
			_fail("MAC-5: fixture did not capture Padel's key and touch stick")
		view.notification(what)
		if view._keys != Vector2.ZERO or view._stick_on or not view._touches.is_empty() or view._pad_stick != Vector2.ZERO:
			_fail("MAC-5: Padel kept a held control after notification %d" % what)
		# Hunt 24 D02: under a call or the notification shade the ball flew on and the rivals took the points.
		var before: float = view._t
		var clock: float = view.sim.time
		for k in 30:
			view._process(STEP)
		view.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		view._process(STEP)
		if view._t != before or view.sim.time != clock or (view._music != null and not view._music.stream_paused):
			_fail("D02: the match played on without the player after notification %d" % what)
		view._hit_press = 0.0
		view._input(a)  # the tap that wakes it swings at nothing
		if view._hit_press > 0.0:
			_fail("D02: the tap that brings the match back also swung")
		view._process(STEP)
		if view._t == before or (view._music != null and view._music.stream_paused):
			_fail("D02: a tap did not bring the match back after notification %d" % what)
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	view._input(back)
	if not view.inside or not view.quit_armed():
		_fail("build 20 T2: one pad B left the match (a second ✕ confirms it)")
	view._input(back)
	if view.inside:
		_fail("E14: pad B (twice) did not leave Padel")
		view.leave()
	view.free()
	root.size = old_size


## Build 20 plan T2 (Astra hunt A02, A21, A25): the match is settled on the point that decides it: a
## ✕ from there on hands back the result (it was a quit, no pay, the chapter open, for 2.2 s + 4 s);
## before it, one ✕ only arms and a second gives up; the court's viewport stops rendering on the way
## out; a reused view starts with no stale TWOJA! cue.
func _settle() -> void:
	var view := PadelMatch.new()
	root.add_child(view)
	view._build()
	view._music = null  # a silent court: players started and freed within a few frames leak their playbacks
	view._amb = null
	view._sounds = {}
	var got: Array = []
	view.done.connect(func(a: int, b: int, st: Dictionary) -> void: got.append([a, b, bool(st.get("quit", false))]))
	for winner in 2:
		got.clear()
		view._yours_t = 999.0
		view.enter({"seed": 3})
		await process_frame
		if view._t - view._yours_t < 0.7:
			_fail("A25: a reused view shows the last match's TWOJA! cue")
		if view._vp.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
			_fail("A21: the court's viewport does not render while the match is on")
		view._skip_warmup()
		var sim := view.sim
		sim.games = [1, 0] if winner == 0 else [0, 1]
		sim.points = [3, 0] if winner == 0 else [0, 3]
		sim.phase = PadelSim.Phase.PLAY
		if sim.decided() != -1:
			_fail("decided() before the deciding point: %d" % sim.decided())
		view.leave()
		if not got.is_empty() or not view.quit_armed():
			_fail("build 20 T2: one ✕ mid-match ended it (%s)" % [got])
		view._quit_arm = -100000.0  # the first tap has run out: a later ✕ arms again
		sim._point(winner, "winner")
		if sim.decided() != winner or sim.final_games() != ([2, 0] if winner == 0 else [0, 2]):
			_fail("decided() %d / final_games() %s on the deciding point" % [sim.decided(), sim.final_games()])
		view.leave()
		if got != [[2, 0, false]] and winner == 0 or got != [[0, 2, false]] and winner == 1:
			_fail("A02: a ✕ right after the deciding point (team %d) gave %s, not the settled result" % [winner, got])
		if view._vp.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			_fail("A21: the court's viewport still renders after the match")
	# Two ✕ before the end: given up, a quit with the games as they stood.
	got.clear()
	view.enter({"seed": 4})
	await process_frame
	view._skip_warmup()
	view.sim.games = [1, 0]
	view.leave()
	view.leave()
	if got != [[1, 0, true]]:
		_fail("two ✕ mid-match did not give it up as a quit: %s" % [got])
	# Astra hunt A14: a match brought back after a cold app close starts at its games, no warm-up,
	# and each game that leaves it open is told to the owner (who keeps it).
	got.clear()
	var told: Array = []
	view.enter({"seed": 5, "games": [1, 1], "howto": true, "on_game": func(g: Array) -> void: told.append(g)})
	await process_frame
	if view.sim.games != [1, 1] or view.sim.warming() or view._howto:
		_fail("A14: the resumed match is at %s, warm-up %s, how-to %s (want 1:1, none)" % [view.sim.games, view.sim.warming(), view._howto])
	view.sim._game(0)
	view._process(0.0)
	if not told.is_empty():
		_fail("A14: the deciding game was told as an open one: %s" % [told])
	view.leave()
	view.enter({"seed": 6, "on_game": func(g: Array) -> void: told.append(g)})
	await process_frame
	view._skip_warmup()
	view.sim._game(1)
	view._process(0.0)
	if told != [[0, 1]]:
		_fail("A14: an open game was not told to the owner: %s" % [told])
	view.leave()
	view.leave()
	view.free()
	for i in 3:
		await process_frame  # the audio server lets go of the court's streams


## B20-36 (F 2026-12-10, "it feels automatic"): the held stick runs your player where it points,
## whatever the auto-run planned; let go and the auto-run takes you back to its target. The partner
## and the rivals never follow your stick.
func _steer() -> void:
	var sim := _fresh()
	var me := sim.players[0]
	var mate := sim.players[1]
	me.pos = Vector2(4.0, 5.0)
	me.target = Vector2(4.0, 2.0)  # the auto-run wants you towards the near fence
	me.react = 0.0
	mate.target = mate.pos
	var mate0 := mate.pos
	sim.stick = Vector2(0.0, 1.0)  # the thumb pushes away from the camera
	for i in 30:
		sim._players_step(STEP)
	if not sim.steering() or me.pos.y < 5.5:
		_fail("B20-36: the held stick did not run you away from the camera (y %.2f, the auto-run's target y 2)" % me.pos.y)
	if mate.pos.distance_to(mate0) > 0.05:
		_fail("B20-36: the partner followed your stick")
	sim.stick = Vector2.ZERO
	var y0 := me.pos.y
	for i in 60:
		sim._players_step(STEP)
	if sim.steering() or me.pos.y > y0 - 1.0:
		_fail("B20-36: let go, the auto-run did not take you back towards its target (y %.2f from %.2f)" % [me.pos.y, y0])
	var auto := _fresh()
	auto.auto_human = true
	auto.stick = Vector2(0.0, 1.0)
	auto.players[0].pos = Vector2(4.0, 5.0)
	auto.players[0].target = Vector2(4.0, 2.0)
	auto.players[0].react = 0.0
	for i in 30:
		auto._players_step(STEP)
	if auto.players[0].pos.y > 5.0:
		_fail("B20-36: the autopilot human followed a stick")


func _fail(s: String) -> void:
	fails.append(s)


## The tap's grade: CZYSTO inside CLEAN_S, then 0.8, 0.6, 0.4, early or late alike.
func _grades() -> void:
	var want := [[0.0, 1.0], [PadelSim.CLEAN_S - 0.005, 1.0], [-PadelSim.CLEAN_S - 0.005, 0.8], [PadelSim.GOOD_S - 0.005, 0.8],
			[-PadelSim.GOOD_S - 0.005, 0.6], [PadelSim.OK_S - 0.005, 0.6], [0.3, 0.4], [-0.3, 0.4]]
	for w: Array in want:
		if not is_equal_approx(PadelSim.grade(float(w[0])), float(w[1])):
			_fail("grade(%.3f) is %.1f, want %.1f" % [float(w[0]), PadelSim.grade(float(w[0])), float(w[1])])


## PT-61: the window in a real rally. A tap is pressed on the first frame where the ring is `e` s (or
## less) from closing. Every tap's grade must follow the error it really made (CZYSTO only inside
## CLEAN_S); where the ring was already up and steady the frame before, that error must be `e` within
## one frame, so at 60 fps a tap 0.08 or 0.11 s off is never CZYSTO (at 30 fps a 0.11 s one never is). Taps on a ring that only just appeared or
## jumped (the contact moved as you ran) are counted and printed, not failed.
func _window() -> void:
	for jitter: bool in [false, true]:
		for e: float in [0.05, 0.08, 0.11, -0.05, -0.08, -0.11]:
			var tot := [0, 0, 0, 0]
			for seed in 6:
				var r := _window_run(seed, e, jitter)
				for i in 4:
					tot[i] += int(r[i])
			var tag := "%+.2f s%s" % [e, " jittery" if jitter else ""]
			print("check_padel: window %s: %d steady taps, %d clean, %d on a new or moved ring, %d graded wrong" % [tag, tot[0], tot[1], tot[2], tot[3]])
			if tot[0] < 50:
				_fail("window %s: only %d steady taps" % [tag, tot[0]])
			if tot[3] > 0:
				_fail("window %s: %d taps graded against the wrong error or band" % [tag, tot[3]])
			if absf(e) <= 0.05 and not jitter and tot[1] < tot[0]:
				_fail("window %s: only %d of %d steady taps were CZYSTO" % [tag, tot[1], tot[0]])
			# A frame's lateness can carry a 0.08 s tap into the window at 30 fps, never a 0.11 s one.
			var dt_max := 1.0 / 30.0 if jitter else STEP
			if absf(e) - dt_max > PadelSim.CLEAN_S and tot[1] > 0:
				_fail("window %s: %d steady taps were CZYSTO" % [tag, tot[1]])


## One match tapping `e` s off the ring; returns [steady taps, of them clean, taps on a new or moved
## ring, taps graded wrong].
func _window_run(seed: int, e: float, jitter: bool) -> Array:
	var sim := PadelSim.new()
	sim.setup(seed, "Kuba", ["Prezes", "Zbyszek"])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 13 + 1
	var out := [0, 0, 0, 0]
	var pressed_at := NAN
	var steady := false
	var prev_cue := -1.0
	var dt := STEP
	var dt_max := 1.0 / 30.0 if jitter else STEP
	var t := 0.0
	while not sim.over() and t < MATCH_MAX:
		if sim.phase == PadelSim.Phase.PLAY:
			var me := sim.players[0]
			if sim.cue_at >= 0.0 and me.swing < 0.0 and me.cool <= 0.0 and sim.cue_left() <= e:
				pressed_at = sim.cue_left()
				steady = prev_cue >= 0.0 and absf(sim.cue_at - prev_cue) < 0.01
				sim.press(PadelSim.Shot.DRIVE)
		if sim.phase == PadelSim.Phase.SERVE and sim.server == 0 and sim.phase_t > 0.5:
			sim.press(PadelSim.Shot.DRIVE)
		prev_cue = sim.cue_at if sim.cue_left() > e else -1.0
		dt = rng.randf_range(1.0 / 60.0, 1.0 / 30.0) if jitter else STEP
		sim.step(dt)
		t += dt
		for ev: Array in sim.events:
			var d: Dictionary = ev[1]
			if String(ev[0]) != "hit" or int(d["who"]) != 0 or int(d["shot"]) == PadelSim.Shot.SERVE:
				continue
			if is_nan(pressed_at) or absf(float(d["err"])) < 0.0001:
				continue
			var err := float(d["err"])
			var clean := bool(d["clean"])
			var wrong := absf(err - pressed_at) > 0.0005 or clean != (absf(err) <= PadelSim.CLEAN_S)
			if steady:
				out[0] += 1
				out[1] += 1 if clean else 0
				wrong = wrong or absf(err - e) > dt_max + 0.002
			else:
				out[2] += 1
			if wrong:
				out[3] += 1
				print("check_padel: window %+.2f seed %d t %.2f: pressed %.3f, err %.3f, clean %s" % [e, seed, sim.time, pressed_at, err, clean])
			pressed_at = NAN
		sim.events.clear()
	return out


func _solver() -> void:
	var from := Vector3(3.0, 2.5, 1.0)
	var to := Vector2(16.0, 7.0)
	var v := PadelSim.solve(from, to, 0.8)
	var b := PadelSim.BallState.new()
	b.p = from
	b.v = v
	var t := 0.0
	var landed := Vector2.INF
	var cleared := false
	while t < 3.0:
		var ev := b.step(1.0 / 240.0)
		t += 1.0 / 240.0
		if ev == "cross":
			cleared = true
		if ev == "net":
			break
		if ev == "floor":
			landed = Vector2(b.p.x, b.p.y)
			break
	if not cleared:
		_fail("solver: a drive from the baseline did not clear the net")
	elif landed == Vector2.INF or landed.distance_to(to) > 0.6:
		_fail("solver: aimed at %s, landed at %s" % [to, landed])


## One match. `bot`: "auto" the human on autopilot (the AI plays you), "idle" no taps, "mash" taps four times a second, "decent" / "clumsy" tap on the ring with a normal error
## of DECENT_S / CLUMSY_S seconds.
func _play(seed: int, bot: String) -> PadelSim:
	var sim := PadelSim.new()
	sim.auto_human = bot == "auto"
	sim.setup(seed, "Kuba", ["Prezes", "Zbyszek"])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 7 + 3
	var sigma := DECENT_S if bot == "decent" else CLUMSY_S
	var t := 0.0
	var noise := 0.0
	var ball_n := -1
	while not sim.over() and t < MATCH_MAX:
		if sim.phase == PadelSim.Phase.PLAY:
			var me := sim.players[0]
			if bot == "mash":
				if me.swing < 0.0 and me.cool <= 0.0 and int(sim.time * 60.0) % 15 == 0:
					sim.press(PadelSim.Shot.DRIVE)
			elif bot == "decent" or bot == "clumsy":
				if sim.rally_hits != ball_n:
					ball_n = sim.rally_hits
					noise = rng.randfn(0.0, sigma)
				if sim.cue_at >= 0.0 and me.swing < 0.0 and sim.time >= sim.cue_at - PadelSim.LEAD + noise:
					sim.press(PadelSim.Shot.DRIVE)
		if (bot == "mash" or bot == "decent" or bot == "clumsy") and sim.phase == PadelSim.Phase.SERVE and sim.server == 0 and sim.phase_t > 0.5:
			sim.press(PadelSim.Shot.DRIVE)
		sim.step(STEP)
		t += STEP
		_score_ok(sim, seed)
		sim.events.clear()
	if not sim.over():
		_fail("seed %d: the match did not end in %.0f s (games %s, points %s)" % [seed, MATCH_MAX, sim.games, sim.points])
	return sim


func _score_ok(sim: PadelSim, seed: int) -> void:
	for k in 2:
		if int(sim.points[k]) > PadelSim.POINTS_TO_GAME or int(sim.games[k]) > PadelSim.GAMES_TO_WIN:
			_fail("seed %d: an illegal score %s / %s" % [seed, sim.points, sim.games])


func _matches() -> void:
	var hits := 0
	var mine := 0
	var pair := 0
	var rallies := 0
	var won := [0, 0]
	var smashes := 0
	var glass := 0
	var times := []
	for seed in SEEDS:
		var sim := _play(seed, "auto")
		if sim.stalls > 0:
			_fail("seed %d: %d rallies got stuck" % [seed, sim.stalls])
		hits += int(sim.stats["hits"])
		mine += int(sim.stats["your_hits"])
		pair += int(sim.stats["pair_hits"])
		rallies += int(sim.stats["rallies"])
		smashes += int(sim.stats["smashes"])
		glass += int(sim.stats["glass"])
		won[0 if int(sim.games[0]) > int(sim.games[1]) else 1] += 1
		times.append(sim.time)
	var avg := float(hits) / maxf(rallies, 1)
	print("check_padel: %d matches, %d rallies, %.1f hits a rally, matches won %s, %d smashes, %d off the glass, %.0f-%.0f s, you (autopilot) play %.0f%% of the pair's balls" % [SEEDS, rallies, avg, won, smashes, glass, times.min(), times.max(), 100.0 * mine / maxf(pair, 1)])
	if avg < RALLY_MIN:
		_fail("rallies too short: %.1f hits on average" % avg)
	if won[0] == 0 or won[1] == 0:
		_fail("one pair won every match: %s" % [won])
	if smashes == 0 or glass == 0:
		_fail("no smash (%d) or no ball off the glass (%d)" % [smashes, glass])


func _idle() -> void:
	var sim := _play(7, "idle")
	if int(sim.games[1]) != 2 or int(sim.games[0]) != 0:
		_fail("an idle human should lose 0:2, got %s" % [sim.games])


## Three hands against the same rivals, SEEDS matches each: a tap on the ring (decent, clumsy) and the
## old tap-the-moment-it-is-in-reach. Prints the win rate, your share of the pair's balls, the match
## time and the taps; the timing must matter (decent > clumsy > rim).
func _hands() -> void:
	var rates := {}
	for bot: String in ["decent", "clumsy", "mash"]:
		var won := 0
		var mine := 0
		var pair := 0
		var clean := 0
		var times := []
		for seed in SEEDS:
			var sim := _play(100 + seed, bot)
			if int(sim.games[0]) > int(sim.games[1]):
				won += 1
			mine += int(sim.stats["your_hits"])
			pair += int(sim.stats["pair_hits"])
			clean += int(sim.stats["clean"])
			times.append(sim.time)
		rates[bot] = float(won) / SEEDS
		var avg_t := 0.0
		for x: float in times:
			avg_t += x
		avg_t /= times.size()
		print("check_padel: %s hand wins %d of %d, plays %.0f%% of the pair's balls, %.1f clean a match, %.0f s a match (%.0f-%.0f)" % [bot, won, SEEDS,
				100.0 * mine / maxf(pair, 1), float(clean) / SEEDS, avg_t, times.min(), times.max()])
		if mine < 20:
			_fail("%s: made only %d hits in %d matches" % [bot, mine, SEEDS])
	if float(rates["decent"]) < 0.55:
		_fail("a hand that taps on the ring (45 ms) won only %.0f%% of matches" % (100.0 * float(rates["decent"])))
	if float(rates["clumsy"]) >= float(rates["decent"]):
		_fail("timing does not matter: clumsy %.0f%%, decent %.0f%%" % [100.0 * float(rates["clumsy"]), 100.0 * float(rates["decent"])])
	if float(rates["mash"]) > 0.25:
		_fail("a button masher won %.0f%% of matches" % (100.0 * float(rates["mash"])))


## The warm-up (the how-to's three feeds): nothing counts, it ends by itself after WARM_BALLS hits
## (or WARM_MAX s for a hand that never taps), then a whole match is played from 0:0.
func _warmup() -> void:
	for bot: String in ["decent", "idle"]:
		var sim := PadelSim.new()
		sim.setup(5, "Kuba", ["Prezes", "Zbyszek"], true)
		if not sim.warming():
			_fail("warm-up: did not start")
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = 9
		var t := 0.0
		var ball_n := -1
		var noise := 0.0
		while sim.warming() and t < PadelSim.WARM_MAX + 10.0:
			if bot == "decent" and sim.phase == PadelSim.Phase.PLAY:
				if sim.rally_hits != ball_n:
					ball_n = sim.rally_hits
					noise = rng.randfn(0.0, DECENT_S)
				if sim.cue_at >= 0.0 and sim.players[0].swing < 0.0 and sim.time >= sim.cue_at - PadelSim.LEAD + noise:
					sim.press(PadelSim.Shot.DRIVE)
			sim.step(STEP)
			t += STEP
			if int(sim.points[0]) + int(sim.points[1]) > 0:
				_fail("warm-up (%s): a point counted (%s)" % [bot, sim.points])
				return
			sim.events.clear()
		if sim.warming():
			_fail("warm-up (%s): still on after %.0f s" % [bot, t])
		elif bot == "decent" and t > 25.0:
			_fail("warm-up: three timed hits took %.0f s" % t)
		if int(sim.stats["hits"]) != 0 or sim.server != sim.server_index():
			_fail("warm-up (%s): the match did not start fresh (stats %s, server %d)" % [bot, sim.stats, sim.server])
		print("check_padel: warm-up (%s hand) over in %.1f s" % [bot, t])


func _rules() -> void:
	# A ball into the net: the hitter's side loses.
	var sim := _fresh()
	sim.ball.p = Vector3(8.0, 5.0, 0.5)
	sim.ball.v = Vector3(8.0, 0.0, 0.0)
	_run_point(sim)
	_expect(sim, 1, "into the net")
	# Straight into the far glass: long.
	sim = _fresh()
	sim.ball.p = Vector3(9.0, 5.0, 2.0)
	sim.ball.v = Vector3(30.0, 0.0, 1.0)
	_run_point(sim)
	_expect(sim, 1, "into the glass before the bounce")
	# A ball that bounces twice on the far side with nobody there: the hitter wins.
	sim = _fresh()
	for pl in sim.players:
		if pl.team == 1:
			pl.pos = Vector2(19.5, 9.5)
			pl.target = pl.pos
			pl.planned = false
	sim.ball.p = Vector3(9.0, 2.0, 1.2)
	sim.ball.v = PadelSim.solve(sim.ball.p, Vector2(13.0, 2.0), 0.9)
	sim.players[2].will_reach = false
	sim.players[3].will_reach = false
	_run_point(sim, true)
	_expect(sim, 0, "a second bounce")


## PT-75: the log printed the game-winning point with the old score (40:15, games [0, 0]).
func _score_log() -> void:
	var sim := _fresh()
	sim.points = [1, 3]
	sim.ball.p = Vector3(8.0, 5.0, 0.5)
	sim.ball.v = Vector3(8.0, 0.0, 0.0)
	_run_point(sim)
	var got := sim.score_text()
	if sim.point_team != 1 or got != "game them, games [0, 1]":
		_fail("score log: the game-winning point reads '%s' (team %d)" % [got, sim.point_team])
	sim = _fresh()
	sim.points = [1, 2]
	if sim.score_text() != "15:30, games [0, 0]":
		_fail("score log: a plain point reads '%s'" % sim.score_text())


func _fresh() -> PadelSim:
	var sim := PadelSim.new()
	sim.setup(3, "Kuba", ["Prezes", "Zbyszek"])
	sim.held = false
	sim.live = true
	sim.phase = PadelSim.Phase.PLAY
	sim.last_team = 0
	sim.crossed = false
	sim.bounces = 0
	sim.serve_ball = false
	return sim


func _run_point(sim: PadelSim, freeze := false) -> void:
	var t := 0.0
	while sim.phase == PadelSim.Phase.PLAY and t < 10.0:
		if freeze:
			for pl in sim.players:
				pl.planned = false
		sim.step(STEP)
		t += STEP


func _expect(sim: PadelSim, team: int, what: String) -> void:
	if sim.phase != PadelSim.Phase.POINT or sim.point_team != team:
		_fail("rules, %s: expected the point to team %d, got phase %d team %d (%s)" % [what, team, sim.phase, sim.point_team, sim.reason])


func _lines() -> void:
	for key: String in PadelMatch.KEYS:
		var row: Array = PadelMatch.lines_of(key)
		if row.is_empty():
			_fail("lines: %s has no words in dialogue.json group %s" % [key, PadelMatch.GROUP])
		for pair: Array in row:
			if pair.size() != 2 or String(pair[0]) == "" or String(pair[1]) == "":
				_fail("lines: %s has a line without Polish or English" % key)
			# PT-100: the match draws its words in the city's pixel font, capitals; a sign it lacks vanishes.
			for t in pair:
				_glyphs(key, String(t))
	# The words it shares with the 3D court, and what the five pairs say.
	for pair in Pairs.PAIRS:
		for what: String in ["d", "won", "lost"]:
			_glyphs(pair["id"], Words.pair(pair["id"], what))
		for name: String in pair["names"]:
			_glyphs(pair["id"], name)
	for key: String in ["cup", "cup_won", "cup_ahead", "cup_stay", "cup_again", "cup_next", "rematch", "to_title", "leave", "next_up",
			"pay_friendly", "pay_sum", "w_petarda", "w_petarda_touch", "w_petarda_keys", "w_petarda_pad"]:
		_glyphs(key, Words.shared(key, {"zl": 120, "respect": 8}))


func _glyphs(key: String, text: String) -> void:
	var gone := PixelFont.missing(text.to_upper())
	if text == "" or gone != "":
		_fail("lines: %s '%s' is empty or uses %s, which the pixel font has no glyph for" % [key, text, gone])


## The drawn sheets are the ones the code cuts: every person of every pair and of your side, every light.
func _art() -> void:
	var next := 0
	for move: StringName in Figures.MOVES:
		if int(Figures.MOVES[move][0]) != next:
			_fail("art: the move %s starts at %d, not %d" % [move, Figures.MOVES[move][0], next])
		next += int(Figures.MOVES[move][1])
	if next != Figures.PICTURES:
		_fail("art: the moves have %d pictures, a sheet %d" % [next, Figures.PICTURES])
	var who: Array = ["you"] + Figures.FRIENDS
	for pair in Pairs.PAIRS:
		who += pair["players"]
	for key: String in who:
		var sheet: Texture2D = load(Figures.SHEET % key)
		if sheet == null or Vector2i(sheet.get_size()) != Vector2i(Figures.COLS, ceili(float(Figures.PICTURES) / Figures.COLS)) * Figures.CELL:
			_fail("art: %s has no sheet of %d pictures" % [key, Figures.PICTURES])
	for indoor: bool in [false, true]:
		for h in 24:
			var light: Texture2D = load(Court.SHEET % Court.light_at(h, indoor))
			if light == null or Vector2i(light.get_size()) != Court.SHEET_SIZE:
				_fail("art: no court for %d:00%s" % [h, " in the hall" if indoor else ""])


## A free visit: the start screen, a cup round lost and won, the result's buttons, the flame. The cup is
## told once, on the deciding point; the start screen's X leaves the club.
func _visit() -> void:
	var view := PadelMatch.new()
	root.add_child(view)
	var kept: Array = []
	var ended: Array = []
	var out: Array = []
	view.keep.connect(func(key: String, value: Variant) -> void: kept.append([key, value]))
	view.finished.connect(func(a: int, b: int, _s: Dictionary) -> void: ended.append([a, b]))
	view.done.connect(func(a: int, b: int, s: Dictionary) -> void: out.append([a, b, s["quit"]]))
	view.enter({"menu": true, "cup": {"round": 1, "titles": 0}, "mode": "match"})
	if view.stage != &"menu":
		_fail("visit: a free visit does not open on the start screen")
	view._process(STEP)
	view._choose(&"cup")
	view._start_warmup()
	view._skip_warmup()
	if view.stage != &"play" or view.pair != 1 or view.mode != &"cup":
		_fail("visit: the cup's button does not start round two")
	view.sim.bars[0] = 1.0
	view._arm()
	if not view.sim.armed:
		_fail("visit: a full flame does not arm")
	for round_won: bool in [false, true]:
		_decide(view, 0 if round_won else 1)
		var want := 2 if round_won else 1
		if view.stage != &"result" or kept.size() != ended.size() or int(kept[-1][1]["round"]) != want:
			_fail("visit: after a round %s the cup stands at %s" % ["won" if round_won else "lost", kept])
		view._choose(&"cup")
		if view.stage != &"play" or view.pair != want:
			_fail("visit: the result's button starts pair %d, not %d" % [view.pair, want])
	_decide(view, 0)
	view._choose(&"club")
	if view.stage != &"menu" or ended.size() != 3 or not out.is_empty():
		_fail("visit: back to the club: %s, %d matches told, %s" % [view.stage, ended.size(), out])
	view.leave()
	if view.inside or out.size() != 1:
		_fail("visit: the start screen's X does not leave the club")
	view.free()


## The boar, the courier and the granny: each comes in through a rally, a ball they stop is played again with no
## point to anybody and the same server, and each goes home. Nobody comes in the warm-up or on a golden point.
func _guests() -> void:
	var view := PadelMatch.new()
	view.auto_play = true
	root.add_child(view)
	view.enter({"seed": 5})
	var g := view._guest
	for kind: StringName in g.KINDS:
		var let_seen := false
		for tries in 40:
			var sim := view.sim
			if sim.decided() >= 0 or sim.over():
				view._start()
				sim = view.sim
			g.reset(view._rng)
			sim.points = [1, 1]
			for i in 1200:
				view._process(STEP)
				if sim.phase == PadelSim.Phase.PLAY and sim.rally_hits >= 2 and not g.here():
					break
			if sim.phase != PadelSim.Phase.PLAY:
				continue
			g.come(kind, sim)
			var server := sim.server
			var points: Array = sim.points.duplicate()
			var games: Array = sim.games.duplicate()
			var stopped := false
			for i in 1500:
				view._process(STEP)
				stopped = stopped or sim.reason == "let" and sim.phase == PadelSim.Phase.POINT
				if stopped and sim.phase == PadelSim.Phase.SERVE and not let_seen:
					let_seen = true
					if sim.points != points or sim.games != games or sim.server != server:
						_fail("guest: the %s stopped the ball and the score went from %s to %s" % [kind, points, sim.points])
				if not g.here():
					break
			if g.here():
				_fail("guest: the %s never goes home" % kind)
			if let_seen:
				break
		if not let_seen:
			_fail("guest: the %s never stops a ball in 40 rallies" % kind)
	# Nobody walks in on a warm-up ball or on a golden point.
	g.reset(view._rng)
	for i in 9:
		g.point()
	var last := view.sim
	last.phase = PadelSim.Phase.PLAY
	last.rally_hits = 5
	last.points = [3, 3]
	g.tick(STEP, last)
	last.points = [1, 1]
	last.warm_on = true
	g.tick(STEP, last)
	if g.here():
		_fail("guest: the %s walks in on a golden point or in the warm-up" % g.kind)
	view.free()


## Give the match to `team` and let the view run to its result card.
func _decide(view: PadelMatch, team: int) -> void:
	view.sim.games[team] = PadelSim.GAMES_TO_WIN
	view.sim.point_team = team
	view.sim.phase = PadelSim.Phase.OVER
	for i in 20:
		view._process(STEP)
		view._end_t -= 500.0
		if view.stage == &"result":
			return


## K17-9: padel_shots.gd's --out stays inside the checkout (default ../shots/padel is fine).
func _shots_out() -> void:
	var p := "/work/repo/game"
	if PadelShots.resolve_out("../shots/padel", p) != "/work/repo/shots/padel":
		_fail("padel_shots: the default out is not kept")
	if PadelShots.resolve_out("../../shots", p) != "":
		_fail("padel_shots: --out above the checkout is not refused")
	if PadelShots.resolve_out("../../../etc", p) != "":
		_fail("padel_shots: --out far above the checkout is not refused")
	if PadelShots.resolve_out("/tmp/x", p) != "/tmp/x":
		_fail("padel_shots: an absolute --out is not kept")
