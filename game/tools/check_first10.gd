extends SceneTree
## Loop 3h slice 4 and first hour step 3: the guided first minutes (first10.gd) and the First steps
## list (first_steps.gd), without the map. Checks that:
## - the beats a replay must see are the finger, the stand, the order, the choice card and the nine
##   intros, each window holds the first hour's time ("First hour for the beta", the hour as it
##   would play), and the windows are in order;
## - `guide_due` only on a fresh save (a job, złoty, a rung or a finished guide: never), or on one
##   where the guide began and has not finished (złoty earned since: still on); `first_launch` only
##   until the opening was seen; `restored` brings an earlier session's beats back (the kebab arrow
##   with no order counts as let go), so nothing is made twice;
## - players on a synthetic clock through `decide` and `met` (the director's rules) with a toy city
##   (a delivery takes 75 s, a race 60 s, a rescue 90 s, ...): an ordinary player (touches at once,
##   orders at 0:35, picks RACE, does what each intro offers) gets the choice card CHOICE_AFTER s
##   after the delivery, Janusz at once, every intro by its window's end, and all seven First steps;
##   a wanderer (never touches or orders, picks JUST DRIVE, says no to Janusz) gets the finger, the
##   arrow, the kebab let go at LURE_LATEST, the choice at LURE_LATEST + CHOICE_AFTER, then one
##   intro every NEXT_GAP s of free driving, Janusz only once, no garage without earnings and the
##   guide's end at GUIDE_END; a player who already flew and gave a lift is never told about the
##   helicopter or the rides (met, not fired); FLY asks for the helicopter at once,
##   RIDES for the ride; a player busy with a job gets the next intro only NEXT_GAP s after it; a
##   player who takes every Łuber request still meets every intro (the hold, `due`), and without
##   the hold does not (the test means something); the replay's scripted order fires at ORDER_AT; a
##   helicopter-only call brings the helicopter's toast at once; `judge` flags a late, a missing and
##   an early-fired beat;
## - the friends' calls wait for FRIENDS_STEPS steps or FRIENDS_AFTER s (at most 5 minutes, and not
##   again in a later session once opened), then NEW_FRIEND_GAP s after a
##   new friend (`friends_held`); the First steps' rewards (money each, a paint and the friends at the
##   third, the card, a paint and the respect at the seventh), an old save's quiet ticks
##   (`from_wallet`), the rows and the header for the map's list;
## - the first race's driver (the racer AI rebuild, step 2: rivals.gd `effort_of` and `pace_tick` on
##   ladder.gd's gentle day; the rubber band `first_speed` is gone): the effort follows the time gap
##   alone and stays between EFFORT_EASE and EFFORT_PUSH, a pushing rival makes more mistakes and
##   never passes the car's top, and in a 1-D race of 800 m her time moves at most 12 % whatever
##   the player does (nobody, 22 to 108 km/h, a stop of a minute, never moving), she holds her own
##   pace to the line, a faster player wins and one at town pace loses; PT-11: she waits at the
##   line for a player who sits still after START! (`first_start_step`: wait, the GO nudge,
##   release at FIRST_HOLD), and the stall nudge mid-race (`first_stall_due`) skips red-light
##   stops, the last stretch and comes at most FIRST_STALLS times;
## - the first win (Tajny klient's fresh save): its beats and outcome on synthetic facts, then the
##   real jobs.gd state with the real First10 on a clock (fix 2, 2026-12-10): an offer elsewhere
##   declined still brings the lure and a "skipped" result (the call comes), an unrelated paid job
##   is the win, the guided order on its way holds the lure, and the first paid job after a skip
##   opens HELI and the phone;
## - PT-30: the Powiśle arrow's spot comes from the real districts data (it read "at" off an index);
## - the words (the director's, Janusz's, the choice card's, the First steps', the end card's) in
##   Polish and English, each line at most 70 characters (a card's body at most 110), the repo's
##   name as README has it.
##   godot --headless --path game --script res://tools/check_first10.gd

const Access := preload("res://scripts/access.gd")
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Fakes := preload("res://tools/fakes.gd")
const First10 := preload("res://scripts/first10.gd")
const LessonSteps := preload("res://scripts/lesson_steps.gd")
const DriveControls := preload("res://scripts/drive_controls.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const Messages := preload("res://scripts/messages.gd")
const Rivals := preload("res://scripts/rivals.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Districts := preload("res://scripts/districts.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Rules := preload("res://scripts/ride_rules.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Car := preload("res://scripts/car.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const STEP := 0.2

var _problems := 0
var _summary: Array[String] = []


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		if _problems <= 30:
			print("FAIL: " + what)


## Exercise live input changes, both physical button positions and the distinct career locks.
func _welcome_hud() -> void:
	var old_scale := Access.text_scale
	var old_lang := Lang.code
	for pick: int in [0, 1]:
		Access.text_scale = 1.0 if pick == 0 else 1.25
		Lang.code = Lang.PL if pick == 0 else Lang.EN
		var vp := SubViewport.new()
		vp.size = Vector2i(2868, 1320)
		vp.disable_3d = true
		root.add_child(vp)
		var hud := Hud.new()
		vp.add_child(hud)
		var w := _fresh()
		First10.prepare_career(w)
		var g := First10.new()
		g.wallet = w
		g.hud = hud
		g.setup(false, false, true)
		g.begin()
		g._refresh_access()
		var expected := Rect2(954, 180, 960, 348) if pick == 0 else Rect2(906, 180, 1056, 396)
		for mode: String in ["gas", "arrows", "point", "key", "key_point", "pad", "pad_point"]:
			hud.set_scheme(DriveControls.POINT if mode.ends_with("point") else DriveControls.CLASSIC)
			hud.set_arrows_layout(mode == "arrows")
			hud.touch_off = mode.begins_with("key")
			hud.pad_mode = mode.begins_with("pad")
			g._first_win_tick({})
			await process_frame
			hud._layout()
			_expect(g.controls_line() == "fm_ctl_" + mode and hud.card_is(g), "welcome follows " + mode)
			# Classic touch also picks its steering here: the card grows by one row of pictures.
			var picks := mode in ["gas", "arrows"]
			var grown := expected.grow_individual(0.0, 0.0, 0.0, (Hud.STEER_TILE.y + Hud.GAP) * hud.pt if picks else 0.0)
			_expect(hud._card.get_global_rect().is_equal_approx(grown), "welcome geometry %s for %s" % [hud._card.get_global_rect(), mode])
			var welcome := hud._welcome
			if welcome == null:
				_expect(false, "missing compact welcome")
				break
			var tile := welcome.get_node_or_null("steer_slider" if mode == "arrows" else "steer_arrows") as Button
			_expect((tile != null) == picks, "the steering pictures are for Classic touch only: " + mode)
			if tile != null:
				var asked: Array = []
				var note := func(_key: String, value: Variant) -> void: asked.append(value)
				hud.steer_picked.connect(note)
				tile.pressed.emit()
				hud.steer_picked.disconnect(note)
				_expect(asked == [1 if mode == "arrows" else 0] and hud.card_is(g), "a picture asks for its control and keeps the card")
			_expect((welcome.get_child(0) as Label).text == FirstSteps.words("fm_tag")[pick] and (welcome.get_child(1) as Label).text == g.controls_words()[pick], "one tagline and " + mode)
		_expect(hud._vehicle_locked and not hud._phone_button.visible, "both locked initially")
		if hud._welcome != null:
			var go := hud._welcome.get_node("button0") as Button
			_expect(go.size.y == 132 and not hud._welcome.has_node("button1"), "welcome: one button, no way past the lesson")
			go.pressed.emit()
			_expect(not hud.card_is(g) and g.phase == "drive", "welcome pick %d goes to the stand" % pick)
		if pick == 1:
			_expect(not hud._phone_button.visible and hud._vehicle_locked, "GO keeps the phone for the first delivery")
			g._on_first_dropped("x")
			_expect(hud._phone_button.visible and hud._vehicle_locked and is_equal_approx(hud._vehicle_button.modulate.a, 0.45), "a let-go first order opens Phone alone")
		hud.clear_all()
		hud._vehicle_button.pressed.emit()
		var hint := str(hud._toast_item.get("text_en" if pick else "text_pl", ""))
		_expect(not hud.call_showing() and not hint.is_empty() and hud._toast.text == hint
				and ("from the map" in hint if pick else "Odblokujesz go" in hint),
				"locked HELI explains how to earn flight before and after the phone unlocks")
		hud.set_flying(true)
		_expect(not hud._vehicle_locked and not hud.refuse_locked(), "CAR stays available")
		hud.set_flying(false)
		w.intro[Wallet.LEGACY_FLIGHT if pick else First10.StoryArc.TAJNY_KEY] = 1 if pick else First10.StoryArc.TAJNY_DONE
		g._refresh_access()
		_expect(not hud._vehicle_locked and hud._vehicle_button.modulate.a == 1.0, "earned and legacy HELI")
		_check_delivery_hud(hud)
		g.free()
		vp.free()
		w.free()
	Access.text_scale = old_scale
	Lang.code = old_lang


## Published heat, Pause facts and the near-door cue use the same live order.
func _check_delivery_hud(hud: Hud) -> void:
	var jobs := Jobs.new()
	jobs.hud = hud
	jobs.courier = Jobs.CourierRace.new()
	jobs.pickup_status(620, false)
	hud._layout()
	var rect := hud.status_rect()
	_expect(rect.has_area() and hud._status_title.text == Lang.pick("Odbierz kebab", "Pick up kebab")
			and hud._status_clock.text == "GŁODNO" and not hud._status_track.visible, "pickup has no customer or heat")
	jobs.pickup_status(20, true)
	_expect(hud._status_title.text == Lang.pick("Wyląduj", "Land first"), "short airborne cue")
	jobs.pickup_status(20, false)
	_expect(hud._status_title.text == Lang.pick("Wjedź w krąg", "Drive into it"), "short stand cue")
	jobs.clear_pickup()
	jobs.stage = Jobs.Stage.DELIVER
	jobs._order = {"name": "Marszałkowska 136", "customer": "Krzysiek", "fair": 120.0, "ring": Vector3(100, 0, 20)}
	jobs.heat_frozen = true
	for percent: int in [100, 70, 69, 53, 42, 40, 39, 0]:
		jobs._heat = percent / 100.0
		var door := percent == 42
		jobs._kebab_status(8 if door else 343, ["Stań pod drzwiami", "Stop at the door"] if door else jobs.heat_hint())
		hud._layout()
		var facts := hud.status_now()
		var band := Lang.pick("GORĄCY", "HOT") if percent >= 70 else (Lang.pick("CIEPŁY", "WARM") if percent >= 40 else Lang.pick("ZIMNY", "COLD"))
		_expect(hud.status_rect() == rect and hud._status_clock.text == "%s %d%%" % [band, percent], "heat band and anchor at %d" % percent)
		_expect(hud._status_title.text == (Lang.pick("Stań pod drzwiami", "Stop at the door") if door else "Marszałkowska 136"), "door cue or full street at %d" % percent)
		_expect(facts.get("customer") == "Krzysiek" and facts.get("address") == "Marszałkowska 136" and facts.get("heat_frozen") and facts.get("heat_hint") == jobs.heat_hint(), "full delivery facts")
		if percent == 53:
			_expect("26 s" in facts.heat_hint[1], "warm tip window")
	jobs.hide_status()
	_expect(hud.status_now().is_empty(), "finished job leaves no Pause facts")
	jobs.courier.free()
	jobs.free()


func _initialize() -> void:
	_data()
	_due()
	_ordinary()
	_wanderer()
	_skipper()
	_picks()
	_busy()
	_rider()
	_scripted()
	_judge()
	_beta()
	_friends()
	_steps()
	_steps_saved_at_event()
	_effort()
	_words()
	_powisle()
	_first_win()
	_opening_career_walk()
	_skip_quiet_restart()
	_chapter_skip_access()
	_first_success()
	await process_frame  # the toy car joins the tree (the first win v2 drives it past the stand)
	await _welcome_hud()
	await _drive_lesson()
	_pickup_toast()
	_first_win_v2()
	_first_stand_headings()
	_first_stand_escape()
	_first_stand_timeout()
	_first_minute()
	_approaches()
	_janusz_side_offer()
	_retry_race()
	_later_two_things()
	_later_story_taken()
	_order_holds_janusz()
	_reminders()
	if _problems == 0:
		print("check_first10: OK (%s)" % ", ".join(_summary))
		quit(0)
	else:
		print("check_first10: %d problem(s)" % _problems)
		quit(1)


func _approaches() -> void:
	var g := First10.new()
	var rows := []
	g.stand_approach.connect(func(row: Dictionary) -> void: rows.append(row))
	g.sample_stand(Vector2(23, 0), 17, false)
	g.hint_word = "KEBAB"
	g.hint_presented()
	g.sample_stand(Vector2(9, 0), 14, false)
	g.sample_stand(Vector2(-28, 0), 7, false)
	g.sample_stand(Vector2(-71, 0), 6, false)
	g.sample_stand(Vector2(-80, 0), 6, false)
	_expect(rows == [{"outcome": "passed", "speed_band": "12_plus", "distance_band": "7_11", "seen": true}],
			"one pass uses the closest sample and the presented cue")
	g.sample_stand(Vector2(-20, 0), 10, false)
	g.sample_stand(Vector2(-75, 0), 15, false)
	g.sample_stand(Vector2(-5, 0), 2, true)
	g.sample_stand(Vector2(-4, 0), 1, true)
	g.sample_stand(Vector2(80, 0), 12, true)
	g.sample_stand(Vector2(90, 0), 12, true)
	g.sample_stand(Vector2(75, 0), 12, false)
	_expect(rows.size() == 3 and rows[1].outcome == "turned" and not rows[1].seen and rows[2].outcome == "entered"
			and rows[2].speed_band == "under_8", "turn-back, then one entry with no second pass on exit")
	g.free()


func _data() -> void:
	var want := ["finger", "stand", "order", "choice", "race", "trap", "rescue", "heli", "ride", "powisle", "garage"]
	_expect(First10.BEATS == want, "the beats: %s" % [First10.BEATS])
	for id: String in First10.INTROS:
		_expect(id in First10.BEATS or id == "kebab", "intro %s is a beat (or the kebab, met by the first delivery)" % id)
	# The first hour as it would play (the spec's table): the choice about 1:45, the race 2:00 to
	# 4:00, the police about 4:00, the first rescue about 5:00, the helicopter about 7:00, the garage
	# about 9:30.
	var times := {"finger": 5.0, "stand": 15.0, "order": 30.0, "choice": 105.0, "race": 150.0, "trap": 240.0,
			"rescue": 300.0, "heli": 420.0, "ride": 480.0, "powisle": 500.0, "garage": 570.0}
	for id: String in First10.BEATS:
		var w: Vector2 = First10.WINDOWS[id]
		_expect(w.x <= times[id] and times[id] <= w.y, "%s's window %s holds the hour's %.0f s" % [id, w, times[id]])
		_expect(w.x < w.y and w.y < First10.REPLAY_DEADLINE, "%s's window %s ends before the replay's deadline" % [id, w])
	for id: String in First10.INTRO_STEP:
		_expect(str(First10.INTRO_STEP[id]) in FirstSteps.IDS, "intro %s's step %s is a First step" % [id, First10.INTRO_STEP[id]])
	_expect(First10.CHOICE_CLOSE == 3 and First10.CHOICE_PICKS.size() == First10.CHOICE_CLOSE + 1
			and (First10.CHOICE_PICKS[First10.CHOICE_CLOSE] as Array).is_empty(),
			"the choice card: RACE, RIDES, FLY, one pick each, and the ✕ is JUST DRIVE (none)")
	# F's playtest 2026-11-16: the card comes sooner and stays longer, the garage follows the race.
	_expect(First10.CHOICE_LIFE == 30.0, "the choice card lives 30 s: %.0f" % First10.CHOICE_LIFE)
	_expect(First10.CHOICE_AFTER == 20.0 and First10.CHOICE_LATEST == 150.0, "pacing.json: the card 20 s after the delivery, 150 s at the latest: %.0f %.0f" % [First10.CHOICE_AFTER, First10.CHOICE_LATEST])
	_expect(First10.INTROS.find("garage") == First10.INTROS.find("race") + 1, "the garage is the intro right after the race: %s" % [First10.INTROS])
	_expect(First10.REPLAY_DEADLINE * 60.0 < 48000.0, "the replay judges before verify.sh's 48000 frames")
	_summary.append("%d beats" % First10.BEATS.size())


func _fresh() -> Wallet:
	var w := Wallet.new()
	w.persistent = false
	return w


func _lesson_guide(w: Wallet, hud: CanvasLayer, car: CharacterBody3D, director: First10.Activities, jobs: Node = null) -> First10:
	var ctx := First10.GameCtx.new()
	ctx.flags = {"first10_flag": false, "opening_drive": false, "autopilot": false, "show_title": true,
			"end_card_flag": false, "first_race_flag": false, "no_hints": false, "hint_flag": ""}
	ctx.wallet = w
	ctx.hud = hud
	ctx.car = car
	ctx.jobs = jobs
	var guide := First10.new()
	guide.install(ctx, director, null)
	return guide


## Exercise the touch and its mouse click through the viewport before the lesson can advance.
func _pause_during_gas(hud: Hud) -> void:
	hud._relayout()
	var presses: Array[bool] = []
	var opened := func() -> void: presses.append(true)
	hud.settings_pressed.connect(opened)
	var tap := InputEventScreenTouch.new()
	tap.position = hud._gear.get_global_rect().get_center()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = tap.position
	click.global_position = tap.position
	var aim := InputEventMouseMotion.new()
	aim.position = tap.position
	root.push_input(aim, true)
	var hovered := root.gui_get_hovered_control()
	for down: bool in [true, false]:
		tap.pressed = down
		click.pressed = down
		click.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		root.push_input(tap, true)
		root.push_input(click, true)
	_expect(presses.size() == 1 and hud.lesson_step() == LessonSteps.LessonStep.GAS and not hud._lesson_done,
			"lesson: Pause works once without completing GAS (presses %d, step %d, hovered %s)"
			% [presses.size(), hud.lesson_step(), hovered.name if hovered != null else &"none"])
	hud.settings_pressed.disconnect(opened)
	tap.position = Vector2(hud.safe_rect().get_center().x, hud._row_bottom() * 0.5)
	tap.pressed = true
	_expect(hud._lesson_input(tap), "lesson: a tap away from the controls is still consumed")
	tap.pressed = false
	tap.canceled = true
	hud._lesson_input(tap)


func _drive_lesson() -> void:
	var w := _fresh()
	First10.prepare_career(w)
	var hud := Hud.new()
	root.add_child(hud)
	await hud.setup_minimap({"areas": [], "roads": [], "landmarks": [], "bounds": [-900.0, -600.0, 900.0, 600.0]})
	hud.set_scheme(DriveControls.CLASSIC)
	var director := First10.Activities.new()
	var car := Car.new()
	var guide := _lesson_guide(w, hud, car, director)
	var events: Array[String] = []
	guide.lesson_hint.connect(func(id: String, how: String) -> void: events.append(id + ":" + how))
	guide.begin()
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == -1 and hud.cards_up(), "lesson: the welcome card comes first")
	guide._controls_pick()
	hud.messages.clear()
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.GAS and hud.spotlight_target() == "gas", "lesson: GAS on the first free drive")
	_pause_during_gas(hud)
	car.throttle = 1.0
	guide._lesson_frame(STEP)
	car.throttle = 0.0
	_expect(hud.lesson_step() == LessonSteps.LessonStep.GAS and hud._lesson_done and hud.spotlight_words() == First10.Hints.words_of("lesson_done_word"),
			"lesson: throttle displays the success word on GAS")
	guide._lesson_frame(0.49)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.GAS and hud._lesson_done, "lesson: GAS still shows success just before its hold ends")
	_expect(not w.intro.has(LessonSteps.STEP_KEY), "lesson: unfinished GAS still restarts at GAS")
	guide._lesson_frame(0.011)
	_expect(hud.lesson_step() == -1 and guide._lesson_step == LessonSteps.LessonStep.BRAKE,
			"lesson: after GAS the road is clear, with nothing up until the road asks for it")
	_expect(w.intro.get(LessonSteps.STEP_KEY) == LessonSteps.LessonStep.BRAKE, "lesson: GAS saves the next step")
	var resumed := _fresh()
	resumed.intro.assign(w.intro)
	var resumed_guide := _lesson_guide(resumed, null, car, director)
	_expect(resumed_guide._lesson_step == LessonSteps.LessonStep.BRAKE, "lesson: restarting resumes at BRAKE")
	resumed_guide.free()
	resumed.free()

	# The whole lesson in a row: HOW TO PLAY's replay, with no first delivery to teach it on.
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	hud.lesson_must = false
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.BRAKE and hud.spotlight_target() == "brake" and not hud._lesson_done,
			"lesson: without the first delivery BRAKE follows GAS at once")
	car.braking = true
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.BRAKE and hud._lesson_done, "lesson: BRAKE stays up when the brake is pressed")
	car.braking = false
	var tap := InputEventScreenTouch.new()
	tap.position = hud.safe_rect().get_center()
	tap.pressed = true
	hud._input(tap)
	tap.pressed = false
	hud._input(tap)
	_expect(guide._lesson_step == LessonSteps.LessonStep.STEER, "lesson: an outside tap skips the success hold immediately")
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER and hud.spotlight_target() == "steer" and not hud._lesson_done,
			"lesson: the tap advances to STEER")
	_expect(hud.spotlight_words() == First10.Hints.words_of("lesson_steer_gas"), "lesson: Classic STEER shows the swipe words")
	hud.set_arrows_layout(true)
	guide._lesson_frame(STEP)
	_expect(hud.spotlight_target() == "steer_arrows" and hud.spotlight_words() == First10.Hints.words_of("lesson_steer_arrows"),
			"lesson: switching to Arrows updates the text and spotlight")
	hud.set_arrows_layout(false)
	car.forward_speed = 0.0
	guide._lesson_frame(STEP)
	car.steer = DriveControls.STEER_DEAD * 0.5
	guide._lesson_frame(1.0)
	car.steer = 1.0
	guide._lesson_frame(0.1)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER and not hud._lesson_done,
			"lesson: a brush of the thumb, or steering inside the dead zone, cannot complete STEER")
	_expect(hud._lesson_sides == 0, "lesson: a brush leaves the arrow blinking")
	for i in 3:
		car.steer = 0.0 if i % 2 == 0 else -1.0
		guide._lesson_frame(0.12)
		car.steer = 1.0
		guide._lesson_frame(0.12)
		_expect(hud._lesson_sides == 0 and not hud._lesson_done, "lesson: taps and reversals cannot share a steering hold")
	guide._lesson_frame(First10.LESSON_STEER_HOLD)
	_expect(hud._lesson_sides == 1, "lesson: only the held arrow turns green")
	_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "lesson: one held turn at rest, without GAS, completes STEER")
	hud.steer_picked.emit("pads", 1)
	car.steer = 0.0
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER and not hud._lesson_done, "lesson: picking a control lets the player try it")
	events.erase("lesson_steer:slider")
	car.steer = -1.0
	guide._lesson_frame(First10.LESSON_STEER_HOLD)
	_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "lesson: a turn the other way completes STEER too")
	car.steer = 0.0
	guide._lesson_frame(0.2)
	hud.refuse_locked()
	guide._lesson_frame(float(First10.LESSON_DONE_HOLDS.max()))
	_expect(hud.lesson_step() == -1 and not w.intro.has(First10.LESSON_KEY)
			and w.intro.get(LessonSteps.STEP_KEY) == LessonSteps.LessonStep.STEER,
			"lesson: a covered confirmation cannot save completion")
	for frame in 60:
		hud._frame(0.25)
	guide._lesson_frame(STEP)
	_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "lesson: STEER restores its confirmation before spending time")
	guide._lesson_frame(0.49)
	_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "lesson: STEER keeps its remaining confirmation time")
	guide._lesson_frame(0.011)
	_expect(hud.lesson_step() == -1 and w.intro.get(First10.LESSON_KEY) == 1 and not w.intro.has(LessonSteps.STEP_KEY),
			"lesson: visible STEER confirmation saves completion and clears the cursor")
	_expect(events == ["lesson_gas:shown", "lesson_gas:done", "lesson_brake:shown", "lesson_brake:tap",
			"lesson_steer:shown", "lesson_steer:done"], "lesson: ordered hint events across interruptions %s" % [events])

	var saved := ConfigFile.new()
	_expect(saved.parse(w._save_config().encode_to_text()) == OK, "lesson: save serializes")
	var back := _fresh()
	First10.prepare_career(back)
	back.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	back.intro[First10.LESSON_KEY] = saved.get_value("intro", First10.LESSON_KEY, 0)
	guide.free()
	root.remove_child(hud)  # waits for the minimap's worker, which holds the HUD while it runs
	hud.free()
	hud = Hud.new()
	root.add_child(hud)
	guide = _lesson_guide(back, hud, car, director)
	guide._lesson_frame(STEP)
	_expect(guide._lesson_step == -1 and hud.lesson_step() == -1, "lesson: a completed save does not arm it again")
	guide._on_panel("tips_replay", 1)
	car.braking = false
	hud.set_scheme(DriveControls.CLASSIC)
	hud.set_keys_mode(true, true)
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == 0 and hud.spotlight_target() == "car" and "W" in hud.spotlight_words(),
			"lesson: replay from HOW TO PLAY picks up the current input mode")
	guide._on_lesson_tap(LessonSteps.LessonStep.GAS)
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.BRAKE and "S" in hud.spotlight_words(), "lesson: Classic keys use S for BRAKE")
	_expect(back.intro.get(LessonSteps.STEP_KEY) == LessonSteps.LessonStep.BRAKE, "lesson: HOW TO PLAY replay saves the next step")
	var replay_resume := _lesson_guide(back, null, car, director)
	_expect(replay_resume._lesson_step == LessonSteps.LessonStep.BRAKE, "lesson: an unfinished replay resumes at its saved step")
	replay_resume.free()
	guide._on_lesson_tap(LessonSteps.LessonStep.BRAKE)
	guide._lesson_frame(STEP)
	_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER and "A" in hud.spotlight_words() and "D" in hud.spotlight_words(),
			"lesson: Classic keys use A and D for STEER")
	var controls := DriveControls.new()
	for scheme: int in [DriveControls.POINT, DriveControls.FIXED]:
		if scheme == DriveControls.FIXED:
			guide._on_panel("tips_replay", 1)
			for step: int in [LessonSteps.LessonStep.GAS, LessonSteps.LessonStep.BRAKE]:
				guide._lesson_frame(STEP)
				guide._on_lesson_tap(step)
			guide._lesson_frame(STEP)
		hud.set_scheme(scheme)
		controls.scheme = scheme
		car.forward_speed = 5.0
		car.steer_now = 0.5
		controls.drive(car, Vector2.ZERO, false, {"left": true}, false, false, 0.0, STEP)
		guide._lesson_frame(STEP)
		car.steer_now = -0.5
		guide._lesson_frame(STEP)
		_expect(not hud._lesson_done, "lesson: wheel motion with one requested heading cannot complete STEER")
		controls.drive(car, Vector2.ZERO, false, {"right": true}, false, false, 0.0, STEP)
		guide._lesson_frame(STEP)
		_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "lesson: opposite headings complete STEER with the same wheel sign")
		if scheme == DriveControls.POINT:
			guide._lesson_frame(float(First10.LESSON_DONE_HOLDS.max()))
	_expect((hud._coach_skip_button.get_child(0) as Label).text == hud._skip_tips_word(),
			"lesson: the pill says it skips the tips, not just this lesson")
	hud.skip_tips()
	guide._lesson_frame(float(First10.LESSON_DONE_HOLDS.max()))
	_expect(hud.lesson_step() == -1 and guide._lesson_done_left == 0.0 and hud.tips_off
			and back.intro.get(First10.TIPS_OFF_KEY) == 1,
			"lesson: SKIP TIPS ends replay and saves tips_off")
	guide.free()
	hud.free()
	car.free()
	w.free()
	back.free()
	_road_lesson()
	await _unfinished_lesson_exits()
	_summary.append("drive lesson")


class RoadJobs extends Jobs:
	var turn := {}
	var door := Vector3(0, 0, -400)

	func first_turn() -> Dictionary:
		return turn

	func target_position() -> Vector3:
		return door


## The lesson on the first delivery (F 2026-12-22; 0 of 7 new players on build 21 did STEER or BRAKE,
## since the lesson hid while the order ran): BRAKE has no ticket of its own, STEER comes up before the
## order's turn although a job is on and the turn's arrow is up, says the side, is done by steering that
## way, and never comes up for a player who steers already.
func _road_lesson() -> void:
	for case: String in ["taught", "right", "known", "braked", "missed", "arrows", "gas covered"]:
		var w := _fresh()
		First10.prepare_career(w)
		var hud := Hud.new()
		root.add_child(hud)
		hud.set_scheme(DriveControls.CLASSIC)
		hud.set_arrows_layout(case == "arrows")
		var car := Car.new()
		root.add_child(car)
		var jobs := RoadJobs.new()
		var guide := _lesson_guide(w, hud, car, First10.Activities.new(), jobs)
		var events: Array[String] = []
		guide.lesson_hint.connect(func(id: String, how: String) -> void: events.append(id + ":" + how))
		guide.begin()
		guide._controls_pick()
		hud.messages.clear()
		guide._lesson_frame(STEP)
		if case == "gas covered":  # the pickup line took the ticket's place while the player drove off
			hud.coach_off("drive_lesson")
			car.throttle = 1.0
		else:
			guide._on_lesson_tap(LessonSteps.LessonStep.GAS)
		car.forward_speed = 12.0
		hud.set_speed(43)
		car.braking = case == "braked"
		guide._lesson_frame(STEP)
		car.braking = false
		guide._lesson_frame(STEP)
		_expect(guide._lesson_step != LessonSteps.LessonStep.GAS, "road %s: GAS is over once the car drives" % case)
		_expect(hud.lesson_step() == -1 and ("lesson_brake:done" in events) == (case == "braked"),
				"road %s: BRAKE is credited by braking, without a ticket" % case)
		if case == "known":
			car.steer = -0.6
			guide._lesson_frame(First10.LESSON_STEER_HOLD)
			car.steer = 0.0
		jobs.job = Jobs.Job.KEBAB
		jobs.stage = Jobs.Stage.DELIVER
		jobs._order = {"first": true}
		guide._on_first_delivery_started()
		guide.side_busy = func() -> bool: return true
		var side := 1 if case == "right" else -1
		jobs.turn = {"dist_m": 120.0, "side": side}
		guide._lesson_frame(STEP)
		_expect(hud.lesson_step() == -1 and guide._lesson_step == LessonSteps.LessonStep.STEER,
				"road %s: STEER waits for its turn" % case)
		_expect(not jobs.turn_line_ok.call(), "road %s: the vendor leaves the turn to the STEER cue" % case)
		hud.toast("Na skrzyżowaniu w lewo.", "Left at the junction.", Messages.QUEST_LINE)
		hud.messages.set_nav_turn_busy(true)
		if case == "known":
			car.steer = -0.6
			guide._lesson_frame(First10.LESSON_STEER_HOLD)
			car.steer = 0.0
		jobs.turn.dist_m = 38.0
		for frame in 3:
			guide._lesson_frame(STEP)
		if case == "known":
			_expect(hud.lesson_step() == -1 and guide._lesson_step == -1 and "lesson_steer:known" in events and not "lesson_steer:shown" in events,
					"road known: a player who steers already sees no STEER cue %s" % [events])
			_expect(jobs.turn_line_ok.call(), "road known: the vendor may say the turn again")
		else:
			var id := "lesson_%s_%s" % ["right" if side > 0 else "left", "arrows" if case == "arrows" else "gas"]
			_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER and hud._coach_words.text == First10.Hints.words_of(id)
					and hud._lesson_side == side and not hud._lesson_next.visible and not hud._lesson_choice_fits,
					"road %s: the cue before the turn says the side and nothing else (step %d, %s)" % [case, hud.lesson_step(), hud._coach_words.text])
			# Taps belong to the game under it: a tap neither ends the cue nor is swallowed.
			var tap := InputEventScreenTouch.new()
			tap.position = hud.safe_rect().get_center()
			tap.pressed = true
			var taken: bool = hud._lesson_input(tap)
			tap.pressed = false
			_expect(not taken and not hud._lesson_input(tap) and hud.lesson_step() == LessonSteps.LessonStep.STEER,
					"road %s: a tap goes to the game" % case)
			_expect((hud._coach_skip_button.get_child(0) as Label).text == hud._skip_tips_word(),
					"road %s: the pill says it skips the tips, not just this lesson" % case)
			car.steer = -1.0 if side < 0 else 1.0  # the wrong way (positive is left)
			guide._lesson_frame(First10.LESSON_STEER_HOLD)
			_expect(not hud._lesson_done and hud._lesson_sides == 0, "road %s: steering away does not turn an arrow green" % case)
			if case == "missed":
				car.steer = 0.0
				jobs.turn = {}
				guide._lesson_frame(STEP)
				_expect(hud.lesson_step() == -1 and guide._lesson_step == LessonSteps.LessonStep.STEER, "road missed: past the turn the cue goes, and waits for the next one")
				jobs.turn = {"dist_m": 30.0, "side": -1}
				guide._lesson_frame(STEP)
				guide._lesson_frame(STEP)
				_expect(hud.lesson_step() == LessonSteps.LessonStep.STEER, "road missed: the next turn teaches it")
				jobs.door = Vector3(0, 0, -30)
				guide._lesson_frame(STEP)
				_expect(hud.lesson_step() == -1, "road missed: the last metres belong to the door's own cue")
			else:
				car.steer = 1.0 if side < 0 else -1.0
				guide._lesson_frame(STEP)
				guide._lesson_frame(First10.LESSON_STEER_HOLD)
				_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "road %s: steering into the turn finishes it" % case)
				jobs.turn = {}
				guide._lesson_frame(STEP)
				_expect(hud.lesson_success_visible(LessonSteps.LessonStep.STEER), "road %s: the tick stays up through the turn" % case)
				guide._lesson_frame(1.0)
				_expect(guide._lesson_step == -1 and hud.coach_up() == "" and w.intro.get(First10.LESSON_KEY) == 1
						and events.slice(-2) == ["lesson_steer:shown", "lesson_steer:done"], "road %s: the lesson is saved as finished %s" % [case, events])
		guide.free()
		jobs.free()
		car.free()
		hud.free()
		w.free()
	_expect(First10.steer_due({"dist_m": 90.0, "side": -1}, 10.0, 300.0) == 0 and First10.steer_due({"dist_m": 90.0, "side": -1}, 20.0, 300.0) == -1
			and First10.steer_due({"dist_m": 140.0, "side": -1}, 40.0, 300.0) == 0 and First10.steer_due({}, 10.0, 300.0) == 0,
			"road: a faster car gets the STEER cue sooner, never far from the turn")


func _unfinished_lesson_exits() -> void:
	for reason in ["paid", "canceled", "tips off", "race", "race during replay"]:
		var w := _fresh()
		First10.prepare_career(w)
		var hud := Hud.new()
		root.add_child(hud)
		hud.set_scheme(DriveControls.CLASSIC)
		var car := Car.new()
		var jobs := Jobs.new()
		jobs.wallet = w
		var director := First10.Activities.new()
		var race := Rivals.new()
		director.add(race)
		if reason == "race during replay":
			w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
			w.intro[First10.LESSON_KEY] = 1
		var guide := _lesson_guide(w, hud, car, director, jobs)
		guide.begin()
		if reason == "race during replay":
			guide._on_panel("tips_replay", 1)
		else:
			guide._controls_pick()
		guide._lesson_frame(STEP)
		car.throttle = 1.0
		guide._lesson_frame(STEP)
		_expect(hud.lesson_step() == 0 and hud._lesson_done and not w.intro.has(First10.LESSON_KEY),
				"lesson: GAS success is visible before " + reason)
		_expect(hud.lesson_must == (reason != "race during replay") and hud.skip_tips_rect().has_area() != hud.lesson_must
				and hud._lesson_next.visible != hud.lesson_must, "lesson: the first delivery's has no way out, a replay does: " + reason)
		var writes := w.write_count()
		match reason:
			"paid":
				jobs.pay_result(20, 0, "kebab")
			"canceled":
				jobs.first_dropped.emit("x")
				await process_frame
			"tips off":
				guide._on_panel("tips", 0)
			"race", "race during replay":
				hud.show_banner("START", Color.WHITE)
				guide._lesson_frame(STEP)
				_expect(guide._lesson_step == 0 and w.write_count() == writes, "lesson: a banner alone cannot retire the lesson")
				race.race_committed.emit()
				_expect(guide._lesson_step == -1, "lesson: the race retires the lesson at commitment")
				hud.hide_banner()
		guide._lesson_frame(float(First10.LESSON_DONE_HOLDS.max()))
		var expected := Wallet.FIRST_WIN_PAID if reason in ["paid", "race during replay"] else Wallet.FIRST_WIN_SKIPPED
		var saved := w._save_config()
		_expect(hud.coach_up() == "" and guide._lesson_step == -1 and hud.lesson_step() == -1
				and guide._lesson_done_left == 0.0 and not hud._lesson_done and not hud._lesson_fx.visible
				and not w.intro.has(LessonSteps.STEP_KEY) and saved.get_value("intro", First10.LESSON_KEY, 0) == 1
				and w.write_count() == writes + 1,
				"exit retires the unfinished lesson and saves it once after " + reason)
		if reason != "tips off":
			_expect(saved.get_value("intro", First10.FIRST_WIN_KEY, 0) == expected, "opening outcome saved after " + reason)
		guide.free()
		race.free()
		jobs.free()
		car.free()
		hud.free()
		w.free()


## Walk the production opening and round-trip each durable milestone through Wallet's config.
func _opening_career_walk() -> void:
	var w := _fresh()
	First10.prepare_career(w)
	_check_career(w, "controls", true, false, false, "tajny")
	w.intro[First10.OPENED_KEY] = 1
	_check_career(w, "unpaid restart", true, false, false, "tajny")
	var guide := First10.new()
	guide.wallet = w
	guide.setup(false, true, true)
	guide._controls_pick()
	_check_career(w, "go", true, false, false, "tajny")
	_expect(not w.intro.has(Wallet.FIRST_WIN_KEY) and guide.phase == "drive" and w.zl == 0,
			"GO leads to the stand, not to Kebabulo's offer")
	guide._on_first_dropped("x")
	_check_career(w, "skip", false, true, false, "tajny")
	_expect(w.intro.get(Wallet.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and w.zl == 0, "a let-go first order saves its own outcome without payment")
	guide.free()
	w.reset(false)
	First10.prepare_career(w)
	guide = First10.new()
	guide.wallet = w
	guide.setup(false, true, true)
	w.pay(20, 0, "kebab")
	_check_career(w, "paid", false, true, false, "tajny")
	_expect(w.intro.get(Wallet.FIRST_WIN_KEY) == Wallet.FIRST_WIN_PAID and w.jobs == {"kebab": 1}, "one payment records one paid outcome")
	for count in [1, 2]:
		w.intro[First10.StoryArc.TAJNY_NO] = count
		_check_career(w, "refused %d" % count, false, true, false, "tajny")
	w.intro[First10.StoryArc.TAJNY_KEY] = 1
	_check_career(w, "accepted", false, true, false, "tajny")
	w.intro[First10.StoryArc.TAJNY_KEY] = 2
	_check_career(w, "bought checkpoint", false, true, false, "tajny")
	w.intro[First10.StoryArc.TAJNY_KEY] = First10.StoryArc.TAJNY_DONE
	_check_career(w, "settled", false, true, true, "tesla")
	guide.free()
	w.free()


## Restart after an immediate skip or a short parked session.
func _skip_quiet_restart() -> void:
	for played: float in [0.0, 5.0]:
		_check_skip_quiet_restart(played)


func _check_skip_quiet_restart(played: float) -> void:
	var w := _fresh()
	First10.prepare_career(w)
	var hud := QuietHud.new()
	var director := First10.Activities.new()
	var guide := _quiet_guide(w, hud, director)
	var track := {"channel": "ticker", "priority": Messages.RADIO, "coalesce_key": "track", "text_en": "Music"}
	guide.begin()
	guide._process(Messages.OPENING_CONTROL_S + 1.0)
	_expect(guide.holds_car() and First10.Activities.saved_foreground(w) == 0.0, "waiting on the controls card spends no Dispatch time")
	hud.press(1)
	_expect(not guide.holds_car() and hud.messages.request(track) == Messages.DROP, "skipping after a long wait still starts with radio quiet")
	guide._on_first_dropped("x")  # the skipped lesson's guided order let go at once: a skipped career
	guide._process(played)
	_expect(First10.Activities.saved_foreground(w) == played, "parked foreground play after skip counts (%.0f s)" % played)
	var saved := ConfigFile.new()
	_expect(saved.parse(w._save_config().encode_to_text()) == OK, "skip and foreground progress serialize together")
	_expect(saved.has_section("keep") == (played > 0.0), "the foreground section is written only after play (%.0f s)" % played)
	guide.free()
	hud.free()
	w.free()
	var back := _fresh()
	for key: String in saved.get_section_keys("intro"):
		back.intro[key] = saved.get_value("intro", key)
	for key: String in (saved.get_section_keys("keep") if saved.has_section("keep") else PackedStringArray()):
		back.keep[key] = saved.get_value("keep", key)
	hud = QuietHud.new()
	director = First10.Activities.new()
	guide = _quiet_guide(back, hud, director)
	_expect(not guide.first_win and hud.messages.request(track) == Messages.DROP, "continuing a skipped career quiets the title's track caption")
	guide.begin()
	guide._process(Messages.OPENING_CONTROL_S - played - 0.5)
	_expect(hud.messages.request(track) == Messages.DROP, "the remaining grace period still holds the automatic track")
	guide._process(0.5)
	_expect(hud.messages.request(track) == Messages.SHOW, "the automatic track releases at twenty playable seconds across both sessions")
	guide.free()
	hud.free()
	back.free()


## Only a committed Tajny skip ends the opening's reading state.
func _chapter_skip_access() -> void:
	var w := _fresh()
	First10.prepare_career(w)
	w.intro[Wallet.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	var hud := QuietHud.new()
	var director := First10.Activities.new()
	var guide := _quiet_guide(w, hud, director)
	var opening := Tajny.new()
	opening.active = true
	guide.link_tajny(opening)
	var stories := StoryQuests.new()
	stories.wallet = w
	stories.hud = hud
	stories.opening_available = First10.phone_available.bind(w)
	stories.tester_skip = func() -> bool: return true
	stories.bind_opening(opening.call_now)
	var id := First10.StoryArc.TAJNY_KEY
	var attempt := stories.skip_attempt(id)
	w.hold_save()
	_expect(attempt == 0 and not stories.skip_current(id, attempt) and hud.messages.opening_active and opening.active,
			"a refused chapter skip keeps the opening active")
	w.release_save()
	_expect(stories.skip_current(id, attempt) and not hud.messages.opening_active and not opening.active,
			"a committed Tajny skip immediately ends the opening reading state")
	_check_career(w, "Tajny skipped", false, true, true, "tesla")
	stories.free()
	guide.free()
	opening.free()
	hud.free()
	w.free()


## Install the guide with the scene's clock wiring. The caller owns the director.
func _quiet_guide(w: Wallet, hud: QuietHud, director: First10.Activities) -> First10:
	director.wallet = w
	var ctx := First10.GameCtx.new()
	ctx.flags = {"first10_flag": false, "opening_drive": false, "autopilot": false, "show_title": true,
			"end_card_flag": false, "first_race_flag": false, "no_hints": false, "hint_flag": ""}
	ctx.hud = hud
	ctx.wallet = w
	var guide := First10.new()
	guide.install(ctx, director, null)
	return guide


func _check_career(w: Wallet, label: String, lesson: bool, phone: bool, flight: bool, chapter: String) -> void:
	var saved := ConfigFile.new()
	_expect(saved.parse(w._save_config().encode_to_text()) == OK, "%s serializes" % label)
	var back := _fresh()
	for key: String in saved.get_section_keys("intro"):
		back.intro[key] = saved.get_value("intro", key)
	for key: String in (saved.get_section_keys("jobs") if saved.has_section("jobs") else PackedStringArray()):
		back.jobs[key] = saved.get_value("jobs", key)
	back.zl = int(saved.get_value("wallet", "zl"))
	_expect(First10.first_win_due(back) == lesson and First10.phone_available(back) == phone
			and First10.heli_available(back) == flight and First10.StoryArc.next_id(back.intro, back.jobs) == chapter
			and back.zl == w.zl and back.jobs == w.jobs, "%s restores the expected eligibility and payment" % label)
	back.free()


func _due() -> void:
	var w := _fresh()
	var director := Main.Activities.new()
	director.wallet = w
	w.intro[Main.Activities.StoryArc.OPENING_RULES] = 1
	_expect(not director.passive_admitted(), "the protected opening suppresses passive road scoring")
	w.intro.erase(Main.Activities.StoryArc.OPENING_RULES)
	_expect(First10.guide_due(w), "a fresh save gets the guide")
	w.intro["finger"] = 20261031
	_expect(First10.guide_due(w), "a save with only the finger seen gets the guide again")
	w.intro["done"] = 20261031
	_expect(not First10.guide_due(w), "a finished guide never comes back")
	w.intro.clear()
	w.jobs["kebab"] = 1
	_expect(not First10.guide_due(w), "a job done: no guide")
	w.jobs.clear()
	w.jobs["race"] = 1
	w.zl = 60
	_expect(not First10.guide_due(w), "złoty in hand: no guide")
	w.zl = 0
	w.jobs.clear()
	w.ladder["halina"] = 20261031
	_expect(not First10.guide_due(w), "a rung beaten: no guide")
	_expect(not First10.guide_due(null), "no wallet: no guide")
	# 2026-11-22: a guide once begun carries on in later sessions, whatever was earned since.
	w.ladder.clear()
	w.intro.clear()
	_expect(First10.first_launch(w), "a fresh save: the first launch (the opening)")
	# PT-80 (F 2026-12-03): Tajny klient takes the guide's place on a fresh save; the flyover stays.
	for want: Array in [[false, true, true], [false, false, false]]:
		var g := First10.new()
		g.wallet = w
		g.setup(bool(want[0]), bool(want[1]))
		_expect(not g.guide and g.opening == bool(want[2]), "no guide, opening wanted %s: the flyover %s" % [want[1], g.opening])
		g.free()
	w.intro[First10.GUIDE_KEY] = 20261122
	w.intro[First10.OPENED_KEY] = 20261122
	_expect(not First10.first_launch(w), "the opening seen: no flyover, no Palace start again")
	w.zl = 50
	w.jobs["kebab"] = 1
	_expect(First10.guide_due(w), "a guide begun carries on with a kebab and 50 zł in the save")
	_expect(not First10.first_launch(w), "... but not as a first launch")
	w.intro["done"] = 20261122
	_expect(not First10.guide_due(w), "a begun guide ends at done")
	var r := First10.restored({"finger": 1, "stand": 1, "fs_heli": 1, "beta_pick": 2, "guide": 1})
	_expect(r.has("finger") and r.has("stand") and r.has("lure") and not r.has("order"),
			"restored: finger, stand, and the kebab let go with no order: %s" % [r])
	_expect(not r.has("fs_heli") and not r.has("beta_pick") and not r.has("guide"), "restored: beats only: %s" % [r])
	r = First10.restored({"finger": 1, "stand": 1, "order": 1, "beta": 1, "choice": 1, "race": 1})
	_expect(not r.has("lure") and r.has("choice") and r.has("race"), "restored: an order taken is not a kebab let go: %s" % [r])
	_expect(First10.restored({"choice": 1}).has("race"), "restored: a seen side ticket never repeats the challenge")
	# The restored beats are not made again; the next intro comes after NEXT_GAP s of free driving.
	var f := {"free": true, "free_for": 0.0, "input": false, "delivered_t": -1.0, "want": [], "ways": {}}
	for id: String in r:
		f["ways"][id] = "saved"
	var now := First10.RESTORED_AT + 1.0
	var out := First10.decide(now, f, r)
	_expect(not "finger" in out and not "stand" in out and not "beta" in out and not "choice" in out,
			"a resumed session makes no beat again: %s" % [out])
	f["free_for"] = First10.NEXT_GAP
	out = First10.decide(now + First10.NEXT_GAP, f, r)
	_expect(out == ["trap"], "a resumed session (the race restored, nothing earned yet): the police next after NEXT_GAP s: %s" % [out])
	w.free()
	_summary.append("fresh saves, then resumed")


## A toy city for `decide` and `met`: the player's plan and how long things take.
class Toy:
	var t := 0.0
	var input_at := INF
	var order_at := INF       # pulls into the stand (or the director's scripted order)
	var deliver_s := 75.0
	var pick := 0             # the choice card's button (First10.CHOICE_BUTTONS); 3: the ✕, JUST DRIVE
	var says_no := false      # declines Janusz
	var job_from := INF       # an extra job of the player's own
	var job_to := INF
	var scripted := false
	var roof_call_at := INF
	var rescue_ok := true
	var flies_at := INF       # flies the helicopter by themselves at this second
	var flies := true         # flies when the guide says so (the heli intro)
	var takes_rides := true   # takes the ride the guide's intro offers
	var visits := true        # drives into the garage after its intro
	var rider := false        # takes every Łuber request (rides.gd: the next after ride_gap s of free driving)
	var ride_s := 150.0
	var ride_gap := 75.0
	var honour_hold := true   # the rides honour the guide's hold (false: as before the hold)
	var held := false         # set by _play from First10.due (first10.gd `_hold_offers`)
	# the state
	var offer_in := 30.0
	var ride_until := -1.0
	var rides_taken := 0
	var rode := false
	var ride_done := -1.0
	var ride_starts: Array[float] = []
	var ordered := false
	var delivered_t := -1.0
	var busy_until := -1.0
	var calling_until := -1.0
	var raced := false
	var race_end := INF
	var trap := false
	var police_at := INF
	var police := false
	var rang := false
	var rang_at := INF
	var rescued := false
	var rescue_end := INF
	var powisle := false
	var garage := false
	var garage_at := INF
	var garage_seen := false
	var earned := false
	var flown := false
	var want: Array[String] = []
	var free_for := 0.0
	var choice_seen := false
	var ways := {}
	var jobs_n := 0
	var jobs_at_intro := 0

	func steps() -> Array[String]:
		return FirstSteps.from_facts({"kebab": delivered_t >= 0.0, "ride": rode, "race": raced, "rescue": rang,
				"heli": flown, "police": police, "garage": garage_seen})

	func facts() -> Dictionary:
		var other := t < busy_until or (t >= job_from and t < job_to) or t < calling_until
		var busy := other or t < ride_until
		return {"input": t >= input_at, "free": not busy, "free_for": free_for,
				"ordered": ordered, "delivered_t": delivered_t,
				"raced": raced, "calling": t < calling_until, "trap": trap, "rang": rang,
				"rescued": rescued, "roof_call": t >= roof_call_at and not rescued,
				"powisle": powisle, "garage": garage, "earned": earned, "garage_ready": earned, "scripted": scripted,
				"steps": steps(), "want": want, "retry_t": 0.0, "ways": ways,
				"jobs_since": jobs_n > jobs_at_intro}

	## The world moves on by itself.
	func step() -> void:
		var free_now: bool = facts()["free"]
		if free_now and choice_seen:
			offer_in -= 0.2
		if held and honour_hold:
			offer_in = maxf(offer_in, 30.0)  # rides.gd HOLD_GAP
		if rider and choice_seen and offer_in <= 0.0 and free_now and not (held and honour_hold):
			_ride()
		if ride_until >= 0.0 and t >= ride_until and ride_until > ride_done:
			ride_done = ride_until
			jobs_n += 1
			rode = true
			earned = true
		if not ordered and t >= order_at:
			ordered = true
			busy_until = t + deliver_s
		if ordered and delivered_t < 0.0 and t >= busy_until:
			delivered_t = t
			jobs_n += 1
			earned = true
		if race_end != INF and t >= race_end and not raced:
			raced = true
			earned = true
		if raced and not trap and t >= race_end + 6.0:
			trap = true  # police.gd arms it FIRST_DELAY s after the race
			police_at = t + 30.0
		if trap and not police and t >= police_at:
			police = true  # the first contact: a stop of 10 s
			busy_until = maxf(busy_until, t + 10.0)
		if not rang and t >= rang_at:
			rang = true
			busy_until = t + 90.0
			rescue_end = t + 90.0
		if rang and not rescued and t >= rescue_end and rescue_ok:
			rescued = true
			jobs_n += 1
			earned = true
		if not garage and t >= garage_at:
			garage = true
			garage_seen = visits
		if not flown and t >= flies_at:
			flown = true
		if flown and t >= flies_at + 50.0:
			powisle = true  # the toy reaches the district during its flight

	func _ride() -> void:
		ride_until = t + ride_s
		offer_in = ride_gap
		rides_taken += 1
		ride_starts.append(t)

	## The director fired `id`: what follows in the toy.
	func on_fire(id: String) -> void:
		match id:
			"order":
				order_at = t
			"choice":
				choice_seen = true
				for p: String in First10.CHOICE_PICKS[pick]:
					want.append(p)
			"race":
				calling_until = t + (20.0 if says_no else 8.0)
				if not says_no:
					race_end = t + 8.0 + 60.0
					busy_until = race_end
			"trap":
				trap = true
				police_at = t + 30.0
			"rescue":
				rang_at = t + 12.0
			"heli":
				if flies:
					flies_at = minf(flies_at, t + 5.0)
			"ride":
				if takes_rides:
					_ride()
			"garage":
				garage_at = t + 0.3


## Plays `toy` for `seconds` through the director's rules: [fired (id -> s), how (id -> way)].
func _play(toy: Toy, seconds: float) -> Array:
	var done := {}
	var ways := toy.ways
	while toy.t < seconds:
		toy.step()
		toy.free_for = toy.free_for + STEP if toy.facts()["free"] else 0.0
		var f := toy.facts()
		toy.held = not First10.due(toy.t, f, done).is_empty()
		if not done.has("done"):
			for id in First10.met(f):
				if not done.has(id):
					done[id] = toy.t
					ways[id] = "met"
					toy.want.erase(id)
			for id in First10.decide(toy.t, f, done):
				if not done.has(id):
					done[id] = toy.t
					ways[id] = "fired"
					toy.want.erase(id)
					if id in First10.INTROS or id == "choice":
						toy.jobs_at_intro = toy.jobs_n
					toy.on_fire(id)
					if id == "choice" and toy.pick != 0:
						done["race"] = toy.t
						ways["race"] = "skipped"
		toy.t += STEP
	return [done, ways]


func _at(done: Dictionary, id: String) -> float:
	return float(done.get(id, -1.0))


## The intros fired, in the order they came: [id, second].
func _intro_times(done: Dictionary, ways: Dictionary) -> Array:
	var out: Array = []
	for id: String in First10.INTROS:
		if ways.get(id) == "fired":
			out.append([id, _at(done, id)])
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
	return out


func _ordinary() -> void:
	var toy := Toy.new()
	toy.input_at = 1.0
	toy.order_at = 35.0
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	var ways: Dictionary = r[1]
	var bad := First10.judge(done, ways)
	_expect(bad.is_empty(), "the ordinary player: %s" % [bad])
	_expect(ways.get("finger") == "met" and _at(done, "finger") < 2.0, "a touch at 1 s: no finger (%s)" % ways.get("finger"))
	_expect(ways.get("stand") == "fired" and absf(_at(done, "stand") - First10.STAND_AT) < 0.3, "the stand's arrow at 10 s: %.1f" % _at(done, "stand"))
	_expect(ways.get("order") == "met" and absf(_at(done, "order") - 35.0) < 0.3, "the order met at 35 s: %.1f" % _at(done, "order"))
	_expect(not done.has("lure"), "an order taken: the kebab is never let go (%.1f)" % _at(done, "lure"))
	var delivered := 35.0 + toy.deliver_s
	_expect(ways.get("choice") == "fired" and absf(_at(done, "choice") - (delivered + First10.CHOICE_AFTER)) < 0.5,
			"the choice card %.0f s after the delivery: %.1f" % [First10.CHOICE_AFTER, _at(done, "choice")])
	_expect(ways.get("race") == "fired" and _at(done, "race") - _at(done, "choice") < 0.5, "RACE: Janusz at once: %.1f" % _at(done, "race"))
	_expect(ways.get("trap") == "met", "the trap armed by the race, not an intro: %s" % ways.get("trap"))
	_expect(ways.get("rescue") == "fired" and ways.get("heli") == "fired" and _at(done, "heli") > _at(done, "rescue") + 90.0,
			"the helicopter after the rescue: %.1f" % _at(done, "heli"))
	_expect(ways.get("powisle") == "met", "Powiśle discovered at the boulevards: %s" % ways.get("powisle"))
	_expect(ways.get("garage") == "fired" and ways.get("kebab") == "met", "the garage an intro, the kebab met: %s %s" % [ways.get("garage"), ways.get("kebab")])
	var seq := _intro_times(done, ways)
	var spaced := true
	for i in range(1, seq.size()):
		if str(seq[i][0]) != "heli":  # the helicopter's toast comes with the rescue, never waits
			spaced = spaced and float(seq[i][1]) - float(seq[i - 1][1]) >= First10.NEXT_GAP - 0.01
	_expect(spaced, "the intros NEXT_GAP s apart at least: %s" % [seq])
	_expect(done.has("done") and _at(done, "done") < 800.0, "the guide ends once every intro came: %.1f" % _at(done, "done"))
	_expect(toy.steps().size() == FirstSteps.IDS.size(), "all seven First steps: %s" % [toy.steps()])
	_summary.append("ordinary %s" % _line(done))


func _wanderer() -> void:
	var toy := Toy.new()
	toy.pick = 3
	toy.says_no = true
	toy.rescue_ok = false
	toy.flies = false
	toy.takes_rides = false
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	var ways: Dictionary = r[1]
	_expect(ways.get("finger") == "fired" and absf(_at(done, "finger") - First10.FINGER_IDLE) < 0.3, "the finger at 4 s: %.1f" % _at(done, "finger"))
	_expect(ways.get("stand") == "fired" and absf(_at(done, "stand") - First10.STAND_AT) < 0.3, "the arrow at 10 s: %.1f" % _at(done, "stand"))
	_expect(not done.has("order"), "no order without the player (or the replay)")
	# First hour, step 1: the kebab is a lure; at LURE_LATEST its arrow goes, and the free minute
	# before the choice card starts there, as after a delivery.
	_expect(ways.get("lure") == "fired" and absf(_at(done, "lure") - First10.LURE_LATEST) < 0.3, "the kebab let go at 1:30: %.1f" % _at(done, "lure"))
	_expect(ways.get("choice") == "fired" and absf(_at(done, "choice") - (First10.LURE_LATEST + First10.CHOICE_AFTER)) < 0.3,
			"the choice card a free minute after the kebab was let go: %.1f" % _at(done, "choice"))
	_expect(ways.get("race") == "skipped" and _at(done, "race") == _at(done, "choice"),
			"JUST DRIVE consumes Janusz's invitation")
	_expect(ways.get("trap") == "fired" and ways.get("rescue") == "fired" and ways.get("heli") == "fired" and ways.get("ride") == "fired",
			"the trap, the call, the helicopter and the ride all come as intros: %s" % [_intro_times(done, ways)])
	_expect(ways.get("kebab") == "fired", "the stand's arrow once more for a player who never delivered: %s" % ways.get("kebab"))
	_expect(not done.has("garage"), "no earnings: no garage (%.1f)" % _at(done, "garage"))
	_expect(absf(_at(done, "done") - First10.GUIDE_END) < 0.3, "the guide ends at GUIDE_END: %.1f" % _at(done, "done"))
	_summary.append("wanderer %s" % _line(done))


## A player who flew and gave a lift before the guide got there is not told about either.
func _skipper() -> void:
	var toy := Toy.new()
	toy.input_at = 1.0
	toy.order_at = 35.0
	toy.flies_at = 20.0
	toy.pick = 3
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	var ways: Dictionary = r[1]
	_expect(ways.get("heli") == "met" and _at(done, "heli") < 21.0, "flown at 20 s: the helicopter's intro met, never told: %s %.1f" % [ways.get("heli"), _at(done, "heli")])
	_expect(ways.get("race") == "skipped", "JUST DRIVE leaves the race optional: %s" % ways.get("race"))
	_summary.append("skipper: heli %s at %.0f" % [ways.get("heli"), _at(done, "heli")])


## The choice card's picks offer the helicopter rescue and ŁUBER.
func _picks() -> void:
	var fly := Toy.new()
	fly.input_at = 1.0
	fly.order_at = 35.0
	fly.pick = 2
	var r := _play(fly, 600.0)
	var done: Dictionary = r[0]
	var ways: Dictionary = r[1]
	var c := _at(done, "choice")
	var fly_heli := _at(done, "heli")
	_expect(ways.get("heli") == "fired" and _at(done, "heli") - c < 0.5, "FLY: the helicopter at once: %.1f (card %.1f)" % [_at(done, "heli"), c])
	_expect(not done.has("tape") and First10.CHOICE_PICKS[2] == ["heli"], "FLY directs the player to rescue")
	_expect(ways.get("race") == "skipped", "FLY consumes Janusz's invitation")
	var ride := Toy.new()
	ride.input_at = 1.0
	ride.order_at = 35.0
	ride.pick = 1
	r = _play(ride, 600.0)
	done = r[0]
	ways = r[1]
	c = _at(done, "choice")
	_expect(ways.get("ride") == "fired" and _at(done, "ride") - c < 0.5, "RIDES: the first request at once: %.1f (card %.1f)" % [_at(done, "ride"), c])
	_expect(ways.get("race") == "skipped", "RIDES consumes Janusz's invitation")
	# due: the choice holds the offers before it comes; then the intro waiting, once a job was done.
	var f := {"free": true, "free_for": 5.0, "earned": true}
	_expect(First10.due(50.0, f, {"finger": 1.0}) == ["choice"], "before the choice card the guide holds the offers")
	_expect(First10.due(160.0, f, {"choice": 150.0}).is_empty(), "no job since the card: the requests may come")
	f["jobs_since"] = true
	_expect(First10.due(160.0, f, {"choice": 150.0}) == ["race"], "a job done since the card: held for Janusz: %s" % [First10.due(160.0, f, {"choice": 150.0})])
	_expect(First10.due(200.0, f, {"done": 900.0}).is_empty(), "nothing held once the guide is over")
	var owed := f.duplicate()
	owed["jobs_since"] = false
	owed["rescue_owed"] = true
	_expect(First10.due(430.0, owed, {"choice": 150.0, "rescue": 420.0}) == ["rescue"], "the rescue call let through and not rung yet: the offers wait for it")
	owed["rescue_owed"] = false
	_expect(First10.due(430.0, owed, {"choice": 150.0, "rescue": 420.0}).is_empty(), "the rescue call has rung: the offers are free")
	_summary.append("picks: FLY heli %.0f, RIDES ride %.0f" % [fly_heli, _at(done, "ride")])


func _busy() -> void:
	var toy := Toy.new()
	toy.input_at = 1.0
	toy.order_at = 35.0
	toy.pick = 3
	toy.job_from = 115.0  # the card is due 20 s after the first delivery (about 110 s): the job starts before it
	toy.job_to = 330.0
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	# The choice card was due during the job (about 130 s): it comes once the job is over.
	var due := 330.0
	_expect(_at(done, "choice") >= due - 0.01 and _at(done, "choice") < due + 1.0,
			"the choice card waits for the job (115-330 s): %.1f" % _at(done, "choice"))
	_expect(r[1].get("race") == "skipped" and _at(done, "race") == _at(done, "choice"),
			"JUST DRIVE leaves the race optional after the delay")
	_summary.append("busy: the card at %.0f s" % _at(done, "choice"))


## Run 12 (2026-11-03): a player who takes every Łuber request kept the first call waiting
## 83 s past its window. Once a job was done since the last intro the guide holds new requests
## (first10.gd `due`), so a rider meets every intro, with at most one ride between two of them;
## without the hold the rides crowd the intros out (the test means something).
func _rider() -> void:
	var make := func(hold: bool) -> Toy:
		var toy := Toy.new()
		toy.input_at = 1.0
		toy.order_at = 15.0
		toy.deliver_s = 20.0
		toy.rider = true
		toy.pick = 3
		toy.ride_gap = 30.0
		toy.honour_hold = hold
		return toy
	var toy: Toy = make.call(true)
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	var most := _rides_between(toy, done, r[1])
	var all := true
	for id: String in First10.INTROS:
		all = all and done.has(id) and _at(done, id) < First10.GUIDE_END
	_expect(all, "the rider meets every intro before GUIDE_END: %s" % _line(done))
	_expect(most <= 1, "at most one ride between two intros: %d" % most)
	_expect(toy.rides_taken >= 3, "the rider still gets rides between the intros: %d" % toy.rides_taken)
	var old: Toy = make.call(false)
	var o := _play(old, 1300.0)
	var old_most := _rides_between(old, o[0], o[1])
	var missing := 0
	for id: String in First10.INTROS:
		if not (o[0] as Dictionary).has(id) or _at(o[0], id) >= First10.GUIDE_END:
			missing += 1
	_expect(old_most >= 2 or missing > 0, "without the hold the rides crowd the intros out (the test means something): %d rides between two, %d never" % [old_most, missing])
	_summary.append("rider: %d rides, %s (without the hold: %d rides between two, %d intros never)" % [toy.rides_taken, _line(done), old_most, missing])


## The most rides the toy started between two intros the director made in a row.
func _rides_between(toy: Toy, done: Dictionary, ways: Dictionary) -> int:
	var seq := _intro_times(done, ways)
	var most := 0
	for i in range(1, seq.size()):
		var n := 0
		for at: float in toy.ride_starts:
			if at >= float(seq[i - 1][1]) and at < float(seq[i][1]):
				n += 1
		most = maxi(most, n)
	return most


func _scripted() -> void:
	var toy := Toy.new()
	toy.scripted = true
	var r := _play(toy, 1300.0)
	var done: Dictionary = r[0]
	var ways: Dictionary = r[1]
	_expect(ways.get("order") == "fired" and absf(_at(done, "order") - First10.ORDER_AT) < 0.3, "the replay's order at 15 s: %.1f" % _at(done, "order"))
	var bad := First10.judge(done, ways)
	_expect(bad.is_empty(), "the replay toy (no touch, the order scripted, RACE): %s" % [bad])
	_expect(ways.get("garage") == "fired", "the replay toy (it earns) still gets the garage intro: %s" % ways.get("garage"))
	var heli := Toy.new()
	heli.input_at = 1.0
	heli.roof_call_at = 100.0
	var h: Dictionary = _play(heli, 200.0)[0]
	_expect(absf(_at(h, "heli") - 100.0) < 0.3, "a helicopter-only call brings the helicopter's toast at once: %.1f" % _at(h, "heli"))
	_summary.append("replay toy OK")


func _judge() -> void:
	var done := {}
	var ways := {}
	for id: String in First10.BEATS:
		var w: Vector2 = First10.WINDOWS[id]
		done[id] = (w.x + w.y) * 0.5
		ways[id] = "fired"
	_expect(First10.judge(done, ways).is_empty(), "every beat mid-window passes")
	done["race"] = 400.0
	done["heli"] = 50.0
	done.erase("garage")
	done["done"] = First10.REPLAY_DEADLINE
	var due := {"garage": 300.0}
	var bad := First10.judge(done, ways, due)
	_expect(bad.size() == 3, "late race, early helicopter, missing garage: %s" % [bad])
	ways["heli"] = "met"
	_expect(First10.judge(done, ways, due).size() == 2, "a flight met early is fine")
	ways["heli"] = "fired"
	done["race"] = 200.0
	done["heli"] = 300.0
	# Nightlies 18-20 Dec 2026: the replay ends on 280-291 zł, under Mirek's 300 zł (#1617). A garage
	# that never became due is no problem; one due too late to be made before the verdict neither.
	_expect(First10.judge(done, ways).is_empty(), "the garage never due (under 300 zł): no problem: %s" % [First10.judge(done, ways)])
	_expect(First10.judge(done, ways, {"garage": First10.REPLAY_DEADLINE - 10.0}).is_empty(), "the garage due 10 s before the verdict: no problem yet")
	_expect(First10.judge(done, ways, {"garage": 500.0}).size() == 1, "the garage due at 500 s and never made: a problem")
	# Due late, it may come past its window (pacing), but not past DUE_GRACE.
	done["garage"] = 740.0 + First10.DUE_GRACE - 5.0
	_expect(First10.judge(done, ways, {"garage": 740.0}).is_empty(), "the garage due at 740 s, made within DUE_GRACE: fine")
	_expect(First10.judge(done, ways, {"garage": 500.0}).size() == 1, "the garage due at 500 s, made at %.0f s: late" % float(done["garage"]))
	# The rule DUE_ON stands on: the workshop has no recommendation under the Bolonez's price.
	_expect(First10.DUE_ON.has("garage") and First10.WINDOWS.has("garage"), "the garage is a due-on beat with a window")


## The six-tile beta card is retired (first 10 minutes plan row 4, 2026-12-10): no "beta" beat, its
## words and tiles gone, and the choice card is the one "what next?", CHOICE_AFTER s after the delivery.
func _beta() -> void:
	_expect(not "beta" in First10.BEATS and not First10.WINDOWS.has("beta"), "no beta beat: %s" % [First10.BEATS])
	var toy := Toy.new()
	toy.input_at = 1.0
	toy.order_at = 35.0
	var r := _play(toy, 300.0)
	var done: Dictionary = r[0]
	var delivered := 35.0 + toy.deliver_s
	_expect(not done.has("beta"), "the guide makes no beta card: %s" % [done.keys()])
	_expect(absf(_at(done, "choice") - (delivered + First10.CHOICE_AFTER)) < 0.3,
			"the choice card %.0f s after the delivery: %.1f" % [First10.CHOICE_AFTER, _at(done, "choice")])
	_expect(QuestBook.words("show_title")[1] == "show_title", "the beta card's words are gone from dialogue.json")
	_summary.append("no beta card, choice at +%.0f s" % First10.CHOICE_AFTER)


## The friends' calls during the guide (first10.gd `friends_held`, main.gd `_free_block`).
func _friends() -> void:
	var steps := int(First10.FRIENDS_STEPS)
	_expect(First10.friends_held(0, 60.0, -1.0), "no steps at 1:00: the friends wait")
	_expect(First10.friends_held(steps - 1, First10.FRIENDS_AFTER - 1.0, -1.0), "%d steps just before FRIENDS_AFTER: they wait" % (steps - 1))
	_expect(not First10.friends_held(steps, 200.0, -1.0), "%d steps: the friends may call" % steps)
	_expect(not First10.friends_held(0, First10.FRIENDS_AFTER, -1.0), "FRIENDS_AFTER s with no steps: they may call")
	_expect(First10.friends_held(steps, 400.0, 400.0 - First10.NEW_FRIEND_GAP + 1.0), "a new friend rang lately: the next waits")
	_expect(not First10.friends_held(steps, 400.0, 400.0 - First10.NEW_FRIEND_GAP), "NEW_FRIEND_GAP s after a new friend: the next may ring")
	_expect(First10.friends_held(steps, 400.0, -1.0, true), "an intro waits for its turn: it goes before a friend's call")
	_expect(not First10.friends_held(0, 10.0, -1.0, false, true), "opened in an earlier session: no steps, 10 s in, they may call")
	_expect(First10.FRIENDS_AFTER <= 300.0, "a player who skips the First steps gets calls within 5 minutes (FRIENDS_AFTER %.0f s, F 2026-11-22)" % First10.FRIENDS_AFTER)
	_expect(First10.FRIENDS_YIELD < First10.NEXT_GAP, "a call yields before the intro is due (%.0f < %.0f s)" % [First10.FRIENDS_YIELD, First10.NEXT_GAP])
	_expect(steps == FirstSteps.NOTICED_AT, "the friends open at the third step, the reward's party (%d, %d)" % [steps, FirstSteps.NOTICED_AT])
	_summary.append("friends after %d steps or %.0f s, one new every %.0f s" % [steps, First10.FRIENDS_AFTER, First10.NEW_FRIEND_GAP])


## first_steps.gd: the list, the rewards, an old save's quiet ticks, the rows for the map.
func _steps() -> void:
	_expect(FirstSteps.IDS == ["kebab", "ride", "race", "rescue", "heli", "police", "garage"], "the seven steps: %s" % [FirstSteps.IDS])
	var zl := 0
	var paints: Array = []
	var respect := 0
	for n in range(1, FirstSteps.IDS.size() + 1):
		var r := FirstSteps.reward(n)
		zl += int(r["zl"])
		respect += int(r["respect"])
		if str(r["paint"]) != "":
			paints.append(r["paint"])
		_expect(bool(r["noticed"]) == (n == FirstSteps.NOTICED_AT), "only the third tick opens the friends (%d)" % n)
		_expect(bool(r["card"]) == (n == FirstSteps.IDS.size()), "only the seventh brings the card (%d)" % n)
		_expect(int(r["zl"]) > 0, "every tick pays (%d)" % n)
	_expect(paints == [FirstSteps.NOTICED_PAINT, FirstSteps.ALL_PAINT] and respect == FirstSteps.RESPECT_ALL,
			"a paint at the third and the seventh, %d respect at the seventh: %s %d" % [FirstSteps.RESPECT_ALL, paints, respect])
	const Garage := preload("res://scripts/garage.gd")
	for p: String in paints:
		_expect(not Garage.find(p).is_empty(), "the gift paint %s is one of Mirek's" % p)
	var old := FirstSteps.from_wallet({"kebab": 3, "podwozka": 1, "sloik": 2}, {"halina": 20261101})
	_expect(old == ["kebab", "ride", "race"], "an old save ticks the kebab, the ride and the race quietly: %s" % [old])
	_expect(FirstSteps.from_wallet({}, {}).is_empty(), "a fresh save ticks nothing")
	_expect(FirstSteps.from_wallet({}, {}, true) == ["garage"], "a save with something bought at Mirek's ticks the garage quietly")
	_expect(not FirstSteps.bought({}, {"roof_tree": 1}, false) and FirstSteps.bought({}, {"wing": 1}, false),
			"a starter gift does not imply a visit, while a non-starter purchase does")
	# F 2026-12-10 ("always randomly an arrow to Mirek's garage"): the "what next?" arrow is help, not
	# a nag. A step gets it at most WHAT_NEXT_MAX times in the save, and the steps with no place never.
	var all_left: Array[String] = FirstSteps.left({})
	_expect(not "garage" in First10.what_next_ids(all_left, {}), "unaffordable workshop stays optional")
	var g := Garage.new()
	var guide := First10.new()
	guide.wallet = Wallet.new()
	guide.garage = g
	g.story_pending = func() -> bool: return true
	guide._next_free = First10.WHAT_NEXT
	guide._what_next_tick({"free": true})
	_expect(guide._next_free == 0.0 and not guide.hint_shown() and guide.wallet.intro.is_empty(), "story consumes no hint or cap")
	guide.wallet.free()
	guide.free()
	g.free()
	var wn := First10.what_next_ids(all_left, {}, true)
	_expect(wn == ["kebab", "race", "garage"], "what next: only the steps with a place: %s" % [wn])
	var wn_seen := {First10.WHAT_NEXT_KEY + "garage": First10.WHAT_NEXT_MAX}
	_expect(not "garage" in First10.what_next_ids(all_left, wn_seen, true), "what next: the garage shown WHAT_NEXT_MAX times is not pointed at again")
	_expect(First10.WHAT_NEXT_MAX >= 1 and First10.WHAT_NEXT_MAX <= 3, "what next: a few times a step, not for good (%d)" % First10.WHAT_NEXT_MAX)
	var only_garage: Array[String] = ["heli", "police", "garage"]
	var shown := 0
	var save := {}
	for i in 20:  # twenty "what next?" moments (30 min of free driving) with only the garage left
		var ids := First10.what_next_ids(only_garage, save, true)
		if ids.is_empty():
			break
		save[First10.WHAT_NEXT_KEY + ids[0]] = int(save.get(First10.WHAT_NEXT_KEY + ids[0], 0)) + 1
		shown += 1
	_expect(shown == First10.WHAT_NEXT_MAX, "what next: with only the garage left, its arrow comes %d times, not every 90 s for good (%d)" % [First10.WHAT_NEXT_MAX, shown])
	var intro := {"fs_ride": 130, "fs_heli": 400, "done": 20261115}
	_expect(FirstSteps.done(intro) == ["ride", "heli"] and FirstSteps.count(intro) == 2, "the save's ticks in the list's order")
	_expect(FirstSteps.left(intro).size() == 5 and not "ride" in FirstSteps.left(intro), "the steps left")
	var rows := FirstSteps.rows(intro)
	_expect(rows.size() == 7 and bool(rows[1]["done"]) and int(rows[1]["at"]) == 130 and not bool(rows[0]["done"]), "the rows for the map: %s" % [rows[1]])
	var h := FirstSteps.header(intro)
	_expect(h[0] == "PIERWSZE KROKI 2/7" and h[1] == "First steps 2/7", "the header: %s" % [h])
	_summary.append("first steps: %d zł, paints %s, %d respect" % [zl, paints, respect])


## A visit, as the garage signals it before the tree pauses.
class StepGarage extends Node:
	signal opened
	var mode := "mine"


## Reload directly after a paying job or garage open, without giving the guide a poll.
func _steps_saved_at_event() -> void:
	const PATH := "user://check_first10_steps.cfg"
	var w := Wallet.new()
	w.path = PATH
	w.intro = {"fs_heli": 1, "fs_police": 1}
	var garage := StepGarage.new()
	var guide := First10.new()
	guide.wallet = w
	guide.garage = garage
	guide.setup(false)
	guide.begin()
	w.pay(100, 0, "kebab")
	w.pay(50, 0, "podwozka")
	var loaded := Wallet.new()
	loaded.path = PATH
	loaded.load_save()
	_expect(loaded.zl == 250 and loaded.intro.has("fs_kebab") and loaded.intro.has("fs_ride")
			and loaded.paints.has(FirstSteps.NOTICED_PAINT),
			"the first kebab and ride save their step rewards and third-step paint before the next poll")
	garage.opened.emit()
	_expect(not w.intro.has("fs_garage"), "opening My Car does not count as a garage visit")
	garage.mode = "remote"
	garage.opened.emit()
	_expect(not w.intro.has("fs_garage"), "Mirek's roof screen in the street does not count as a garage visit")
	var gift := preload("res://scripts/garage.gd").new()
	gift.wallet = w
	gift.mode = "remote"
	gift.earn_gift(true)
	_expect(gift.take_gift("roof_tree") == "gift", "Mirek's gift can be taken before visiting the garage")
	gift.free()
	guide.free()
	w.free()
	loaded.free()
	w = Wallet.new()
	w.path = PATH
	w.load_save()
	guide = First10.new()
	guide.wallet = w
	guide.garage = garage
	guide.setup(false)
	guide.begin()
	_expect(not w.intro.has("fs_garage"), "a reloaded starter gift leaves the garage step open")
	garage.mode = "mirek"
	garage.opened.emit()
	loaded = Wallet.new()
	loaded.path = PATH
	loaded.load_save()
	_expect(loaded.intro.has("fs_garage") and loaded.zl == w.zl and loaded.zl == 300,
			"Mirek's visit and its reward survive a kill with the garage still open")
	guide.free()
	garage.free()
	w.free()
	loaded.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## A stand-in for a traffic driver: the fields race_session.gd `arm_racer` and `pace_tick` set.
class ToyRacer:
	var speed_factor := 1.0
	var accel_factor := 1.0
	var race_top := 0.0
	var race_p := 0.0
	var race_share := 1.0
	var race_accel := 0.0
	var race_brake := 0.0
	var race_lat := 0.0
	var race_effort := 1.0
	var race_corner := 1.0
	var race_boost := 1.0
	var race_still := 0.0
	var race_passes := 0
	var cuts := {}
	var race_mistake := 0.0
	var race_wrong := 0
	var race_block := 0.0
	var race_dare := 1.0
	var race_knot := 30.0
	var race_cross_wait := 6.0
	var race_rng: RandomNumberGenerator
	var cuts_taken := 0
	var links_taken := 0
	var hop_go := false
	var hops_taken := 0
	var hops_refused := 0
	var mistakes := 0
	var wrong_turns := 0
	var blocks := 0


## A 1-D race of `road` m, the guided first race in small: the player at `speed` m/s (0: no
## player at all; stopping `stop` s at half way; starting `late` s after START!), Janusz from 12 m
## behind on ladder.gd's gentle day (eased by `ease`) at the race session's effort (`arm_racer`, then
## `pace_tick` 5 times a second, as the game), pulling her race_accel towards her share of a main
## road's racing speed times her effort; `hold`: she waits at the line for the player to move
## (`first_start_step`, PT-11). Returns {lead: the player's lead at the finish in s (< 0: she
## won), time: her seconds from the moment she was let go, wait: her seconds at the line, lo and
## hi: her lowest and highest speed once up to it, as a share of her own straight-line pace}.
func _race(speed: float, stop := 0.0, road := 800.0, late := 0.0, hold := false, ease := 0.0) -> Dictionary:
	var toy := ToyRacer.new()
	var stats := RaceSession.arm_racer(toy, RaceSession.race_stats(0, true, ease), Ladder.pace(0), 30.0, {}, 1)
	var own: float = minf(toy.race_top, Traffic.RACE_CLASS_TOP[0]) * toy.race_share
	var pace := RaceSession.Pace.new()
	var held := false  # F 2026-11-16: she never waits at the line; `hold` is only kept for the callers
	var me := road
	var her := road + 12.0
	var v := 0.0
	var dt := 0.05
	var t := 0.0
	var k := 0.0
	var wait := 0.0
	var stopped := 0.0
	var lo := INF
	var hi := 0.0
	var up := false
	var her_time := -1.0
	while (me > 0.0 or her > 0.0) and t < 900.0:
		k += dt
		if k >= 0.2:
			k = 0.0
			RaceSession.pace_tick(pace, toy, float(stats["mistake"]), maxf(her, 0.0), maxf(me, 0.0) if speed > 0.0 else INF)
		var mine := speed if t >= late else 0.0
		if held:
			if Rivals.first_start_step(t, mine) == "release":
				held = false
				wait = t
		if her > 0.0:
			v = move_toward(v, 0.0 if held else own * toy.race_effort, toy.race_accel * dt)
			her -= v * dt
			if not held and v >= own * RaceSession.EFFORT_EASE - 0.01:
				up = true
			if up:
				lo = minf(lo, v / own)
				hi = maxf(hi, v / own)
			if her <= 0.0:
				her_time = t + dt - wait
		if me > 0.0 and speed > 0.0:
			if t < late:
				pass
			elif stop > 0.0 and me < road * 0.5 and stopped < stop:
				stopped += dt
			else:
				me -= speed * dt
				if me <= 0.0 and her > 0.0:
					# The player is home first: by how long, at her speed now.
					return {"lead": her / maxf(v, 0.1), "time": -1.0, "wait": wait, "lo": lo, "hi": hi}
		elif speed <= 0.0:
			me = 0.0 if her <= 0.0 else me
		t += dt
		if her <= 0.0 and speed > 0.0 and me > 0.0:
			# She is home first: the player's seconds still to drive.
			return {"lead": -me / speed, "time": her_time, "wait": wait, "lo": lo, "hi": hi}
	return {"lead": 0.0, "time": her_time, "wait": wait, "lo": lo, "hi": hi}


## Her time over the same 800 m whatever the player does (the race is driven on past the player's
## finish): the player at `speed`, stopping `stop` s at half way.
func _her_time(speed: float, stop := 0.0) -> float:
	var toy := ToyRacer.new()
	var stats := RaceSession.arm_racer(toy, RaceSession.race_stats(0, true, 0.0), Ladder.pace(0), 30.0, {}, 1)
	var own: float = minf(toy.race_top, Traffic.RACE_CLASS_TOP[0]) * toy.race_share
	var pace := RaceSession.Pace.new()
	var me := 800.0
	var her := 812.0
	var v := 0.0
	var dt := 0.05
	var t := 0.0
	var k := 0.0
	var stopped := 0.0
	while her > 0.0 and t < 900.0:
		k += dt
		if k >= 0.2:
			k = 0.0
			RaceSession.pace_tick(pace, toy, float(stats["mistake"]), her, maxf(me, 0.0) if speed > 0.0 else INF)
		v = move_toward(v, own * toy.race_effort, toy.race_accel * dt)
		her -= v * dt
		if stop > 0.0 and me < 400.0 and stopped < stop:
			stopped += dt
		else:
			me -= speed * dt
		t += dt
	return t


## The racer AI rebuild, step 2 (docs/design/race-ai.md 6): the first race's driver is ladder.gd's
## gentle day at rivals.gd's effort, and nothing in it is the player's speed.
func _effort() -> void:
	# The effort: the time gap alone, bounded both ways.
	_expect(RaceSession.effort_of(0.0) == 1.0 and RaceSession.effort_of(RaceSession.EASE_FROM) == 1.0 and RaceSession.effort_of(-RaceSession.PUSH_FROM) == 1.0,
			"level, just ahead or just behind: her own pace")
	_expect(is_equal_approx(RaceSession.effort_of(RaceSession.EASE_FULL), RaceSession.EFFORT_EASE) and is_equal_approx(RaceSession.effort_of(900.0), RaceSession.EFFORT_EASE),
			"far ahead she eases to EFFORT_EASE and no further: %.2f" % RaceSession.effort_of(900.0))
	_expect(is_equal_approx(RaceSession.effort_of(-RaceSession.PUSH_FULL), RaceSession.EFFORT_PUSH) and is_equal_approx(RaceSession.effort_of(-900.0), RaceSession.EFFORT_PUSH),
			"far behind she pushes to EFFORT_PUSH and no further: %.2f" % RaceSession.effort_of(-900.0))
	var falls := true
	for i in range(-40, 40):
		falls = falls and RaceSession.effort_of(i * 0.5 + 0.5) <= RaceSession.effort_of(i * 0.5) + 0.0001
	_expect(falls, "the further ahead, the less effort (never the other way)")
	_expect(RaceSession.EFFORT_EASE >= 0.85 and RaceSession.EFFORT_PUSH <= 1.1, "the effort stays within a tenth or so: %.2f-%.2f" % [RaceSession.EFFORT_EASE, RaceSession.EFFORT_PUSH])
	_expect(is_equal_approx(RaceSession.own_pace(30.0, 0.65), 30.0 * 0.65 * RaceSession.GAP_PACE) and RaceSession.own_pace(0.0, 0.65) == 5.0, "her seconds come from her own usual speed")
	# The gentle day and the easier rematch (ladder.gd).
	_expect(RaceSession.race_stats(0, true) == Ladder.FIRST_RACER and RaceSession.race_stats(0) == Ladder.racer(0), "the first race drives FIRST_RACER, her rung its own numbers")
	_expect(float(RaceSession.race_stats(0, true, 0.1)["share"]) < float(Ladder.FIRST_RACER["share"]), "an easier rematch is slower")
	# pace_tick: a pushing rival makes more mistakes, and the effort never takes a car past its top.
	var toy := ToyRacer.new()
	RaceSession.arm_racer(toy, RaceSession.race_stats(5, false, 0.0), Ladder.pace(5), 30.0, {}, 1)
	_expect(toy.race_rng != null and toy.race_top == 30.0 and is_equal_approx(toy.race_share, float(Ladder.racer(5)["share"])), "arm_racer: the player's top, the rung's share, its own dice")
	var pace := RaceSession.Pace.new()
	for i in 200:
		RaceSession.pace_tick(pace, toy, 0.1, 2000.0, 1000.0)
	# (Mike drives the road's full speed since step 4a: his push is all in the corners.)
	_expect(toy.race_effort * toy.race_share <= 1.0001 and is_equal_approx(toy.race_corner, RaceSession.EFFORT_PUSH),
			"far behind, Mike pushes through the corners but never past the car's top: %.3f of it, %.2f of his grip" % [toy.race_effort * toy.race_share, toy.race_corner])
	var room := ToyRacer.new()
	RaceSession.arm_racer(room, RaceSession.race_stats(4, false, 0.0), Ladder.pace(4), 30.0, {}, 1)
	var room_pace := RaceSession.Pace.new()
	for i in 200:
		RaceSession.pace_tick(room_pace, room, 0.1, 2000.0, 1000.0)
	_expect(is_equal_approx(room.race_effort, RaceSession.EFFORT_PUSH) and room.race_effort * room.race_share <= 1.0001 and is_equal_approx(room.race_corner, RaceSession.EFFORT_PUSH),
			"far behind, a rival with room under the car's top pushes on the straights too: %.3f of the car's top" % (room.race_effort * room.race_share))
	_expect(is_equal_approx(toy.race_mistake, 0.1 * RaceSession.PUSH_MISTAKES), "pushing: PUSH_MISTAKES times the mistakes: %.3f" % toy.race_mistake)
	# Catch-up (F 2026-11-19): far behind, past the car's top up to its `catch`; never by itself past.
	_expect(is_equal_approx(toy.race_boost, 1.0), "pace_tick with no catch-up asked: no boost (%.2f)" % toy.race_boost)
	var chase := ToyRacer.new()
	RaceSession.arm_racer(chase, RaceSession.race_stats(5, false, 0.0), Ladder.pace(5), 30.0, {}, 1)
	var chase_pace := RaceSession.Pace.new()
	for i in 200:
		RaceSession.pace_tick(chase_pace, chase, 0.1, 2000.0, 1000.0, RaceSession.catch_of(Ladder.racer(5)))
	_expect(is_equal_approx(chase.race_boost, RaceSession.CATCH_MAX) and is_equal_approx(chase.race_corner, RaceSession.EFFORT_PUSH * RaceSession.CATCH_MAX),
			"far behind, a rival speeds up to CATCH_MAX (%.2f) and pushes its grip with it (%.2f; traffic.gd caps it at GRIP_EFFORT_MOST)" % [chase.race_boost, chase.race_corner])
	_expect(is_equal_approx(Traffic.boosted(chase, 30.0), RaceSession.CATCH_TOP) and is_equal_approx(Traffic.boosted(chase, 20.0), 20.0 * RaceSession.CATCH_MAX) and Traffic.boosted(chase, 50.0) == 50.0,
			"the boost goes past the car's top up to CATCH_TOP only: %.1f, %.1f, %.1f" % [Traffic.boosted(chase, 30.0), Traffic.boosted(chase, 20.0), Traffic.boosted(chase, 50.0)])
	for i in 200:
		RaceSession.pace_tick(chase_pace, chase, 0.1, 1000.0 + RaceSession.own_pace(chase.race_top, chase.race_share) * RaceSession.CATCH_FROM * 0.9, 1000.0, RaceSession.catch_of(Ladder.racer(5)))
	_expect(is_equal_approx(chase.race_boost, 1.0), "on the player's tail (within CATCH_FROM s) the boost is gone: %.2f" % chase.race_boost)
	_expect(RaceSession.boost_of(0.0, RaceSession.CATCH_MAX) == 1.0 and RaceSession.boost_of(5.0, RaceSession.CATCH_MAX) == 1.0, "level or ahead: no boost")
	# F's playtest of 2026-11-22 ("Janusz's race I did easily"): her gentle day chases as hard as any rival.
	_expect(is_equal_approx(RaceSession.catch_of(Ladder.FIRST_RACER), RaceSession.CATCH_MAX),
			"Janusz's gentle day chases like the others: %.2f" % RaceSession.catch_of(Ladder.FIRST_RACER))
	_expect(RaceSession.catch_of(Ladder.racer(0), 0.1) < RaceSession.catch_of(Ladder.racer(0)), "an easier rematch chases less")
	pace = RaceSession.Pace.new()
	for i in 200:
		RaceSession.pace_tick(pace, toy, 0.1, 1000.0, 2000.0)
	_expect(is_equal_approx(toy.race_effort, RaceSession.EFFORT_EASE) and is_equal_approx(toy.race_mistake, 0.1), "far ahead: EFFORT_EASE, her usual mistakes")
	pace = RaceSession.Pace.new()
	RaceSession.pace_tick(pace, toy, 0.1, 1000.0, 2000.0)
	_expect(toy.race_effort >= 1.0 - RaceSession.EFFORT_RATE * 0.2 - 0.0001, "the effort moves slowly (EFFORT_RATE a second), no step")
	pace = RaceSession.Pace.new()
	RaceSession.pace_tick(pace, toy, 0.1, 1000.0, INF)
	_expect(toy.race_effort == 1.0, "no player: her own pace")
	# Her time is her own: 800 m against nobody, a slow, an ordinary and a fast player, one who
	# stops for a minute and one who never moves.
	var alone := _her_time(0.0)
	var worst := 0.0
	var lows := INF
	for case: Array in [[6.0, 0.0], [9.5, 0.0], [14.0, 0.0], [21.0, 0.0], [30.0, 0.0], [9.5, 60.0], [0.01, 0.0]]:
		var with := _her_time(case[0], case[1])
		var x := with / alone - 1.0
		if absf(x) > absf(worst):
			worst = x
		lows = minf(lows, x)
	_expect(absf(worst) <= 0.12, "her time moves at most 12 %% whatever the player does: %+.0f %%" % (worst * 100.0))
	var ordinary := _race(9.5)
	var fast := _race(26.0)
	var slow := _race(6.0)
	var stops := _race(26.0, 60.0)
	_expect(float(fast["lead"]) > 0.0, "a player faster than her wins: %.1f s" % fast["lead"])
	_expect(float(ordinary["lead"]) < -10.0 and float(slow["lead"]) < float(ordinary["lead"]), "a player at town pace loses, a slower one by more (she does not wait): %.1f s, %.1f s" % [ordinary["lead"], slow["lead"]])
	_expect(float(stops["lead"]) < 0.0, "a fast player who stops for a minute loses: %.1f s" % stops["lead"])
	for r: Dictionary in [ordinary, fast, slow, stops]:
		_expect(float(r["lo"]) >= RaceSession.EFFORT_EASE - 0.011 and float(r["hi"]) <= RaceSession.EFFORT_PUSH + 0.001,
				"once up to speed she holds %.2f to %.2f of her own pace to the line (no crawl, no lift-off): %.2f-%.2f" % [RaceSession.EFFORT_EASE, RaceSession.EFFORT_PUSH, r["lo"], r["hi"]])
	var eased := _race(0.0, 0.0, 800.0, 0.0, false, Ladder.EASE_MAX)
	_expect(float(eased["time"]) > alone * 1.05, "after three losses in a row she is slower: %.1f s against %.1f s" % [eased["time"], alone])
	# PT-11: a new player who sits still after START! (the agent in run 20261102-175913 lost so).
	var late_new := _race(26.0, 0.0, 800.0, 8.0, true)
	var long_s := Rivals.FIRST_HOLD + 8.0
	var long_new := _race(26.0, 0.0, 800.0, long_s, true)
	_expect(float(late_new["wait"]) == 0.0 and float(late_new["lead"]) < float(fast["lead"]),
			"8 s still at the start, she does not wait (F 2026-11-16): waited %.1f s, the player pays for it: %.1f s against %.1f s" % [late_new["wait"], late_new["lead"], fast["lead"]])
	_expect(float(long_new["wait"]) == 0.0 and float(long_new["lead"]) < float(late_new["lead"]),
			"%.0f s still: she is long gone, the player pays for all of it: waited %.1f s, %.1f s" % [long_s, long_new["wait"], long_new["lead"]])
	_expect(Rivals.first_start_step(0.5, 0.0) == "wait", "START! + 0.5 s, still: wait")
	_expect(Rivals.first_start_step(Rivals.FIRST_IDLE + 0.1, 0.5) == "nudge", "still past FIRST_IDLE: the GO nudge")
	_expect(Rivals.first_start_step(1.0, Rivals.FIRST_MOVE + 0.1) == "release", "the player moves: she goes")
	_expect(Rivals.first_start_step(Rivals.FIRST_HOLD, 0.0) == "release", "FIRST_HOLD s: she goes anyway")
	_expect(Rivals.first_stall_due(Rivals.FIRST_STALL, 0, 500.0), "stopped mid-race: the stall nudge")
	_expect(not Rivals.first_stall_due(Rivals.FIRST_STALL - 0.5, 0, 500.0), "a short stop (a red light): no nudge")
	_expect(not Rivals.first_stall_due(Rivals.FIRST_STALL, Rivals.FIRST_STALLS, 500.0), "at most FIRST_STALLS nudges")
	_expect(not Rivals.first_stall_due(60.0, 0, Rivals.FIRST_EASE - 1.0), "the last stretch: no nudge")
	_expect(Rivals.FIRST_GO_BANNER.length() <= 24, "the GO banner fits: %s" % Rivals.FIRST_GO_BANNER)
	_summary.append("start: she never waits at the line: 8 s still, player %+.1f s; %.0f s still, %+.1f s" % [late_new["lead"], long_s, long_new["lead"]])
	_summary.append("first race: her 800 m alone %.1f s, with any player %+.0f to %+.0f %%, %.2f-%.2f of her own pace; a fast player %+.1f s, town pace %+.1f s, a stop %+.1f s" % [
			alone, lows * 100.0, worst * 100.0 if worst > 0.0 else 0.0, minf(float(slow["lo"]), float(stops["lo"])), float(fast["hi"]), fast["lead"], ordinary["lead"], stops["lead"]])


func _words() -> void:
	var lines: Array = []
	for k in First10.LINES:
		lines.append(First10.LINES[k])
	for k in Rivals.FIRST_LINES:
		lines.append(Rivals.FIRST_LINES[k])
	for k: String in ["intro_kebab", "intro_ride", "what_next"]:
		lines.append(FirstSteps.words(k))
	for l: Array in lines:
		_expect(l.size() == 2 and str(l[0]) != "" and str(l[1]) != "" and str(l[0]) != str(l[1]), "Polish and English: %s" % [l])
		for x in l:
			_expect(str(x).length() <= 70, "at most 70 characters: %s (%d)" % [x, str(x).length()])
	for id: String in FirstSteps.IDS:
		var n: Array = FirstSteps.name_of(id)
		_expect(n.size() == 2 and str(n[0]) != str(n[1]) and str(n[0]).length() <= 40 and str(n[1]).length() <= 40,
				"a First step's line in Polish and English, at most 40 characters: %s" % [n])
		var tw := FirstSteps.tick_words(id, 7)
		_expect(str(tw[0]).length() <= 70 and str(tw[1]).length() <= 70, "the tick's toast at most 70 characters: %s" % [tw])
	for l: Array in [FirstSteps.words("choice_title"), FirstSteps.TITLE, FirstSteps.words("promise"), FirstSteps.words("noticed"),
			FirstSteps.words("all_title")]:
		_expect(l.size() == 2 and str(l[0]) != str(l[1]), "Polish and English: %s" % [l])
		for x in l:
			_expect(str(x).length() <= 70, "at most 70 characters: %s (%d)" % [x, str(x).length()])
	for l: Array in [FirstSteps.words("all_body")]:
		_expect(l.size() == 2 and str(l[0]) != str(l[1]), "a card's body in Polish and English: %s" % [l])
		for x in l:
			_expect(str(x).length() <= 110, "a card's body at most 110 characters: %s (%d)" % [x, str(x).length()])
	# The choice card (F's playtest 2026-11-16): every key is in dialogue.json (a missing one reads as its own name),
	# the numbers in the words are the game's (ladder stake and gain, Łuber's base fare, the route's km).
	for k: String in ["choice_title", "choice_body", "choice_race", "choice_ride", "choice_fly", "next_rival", "next_waits", "tick_race",
			"choice_stopped", "route_title", "route_body", "route_button", "retry_body", "retry_button", "retry_exit"]:
		var w: Array = FirstSteps.words(k)
		_expect(w.size() == 2 and str(w[0]) != k and str(w[1]) != k and str(w[0]) != str(w[1]), "dialogue.json first_steps has %s in both languages: %s" % [k, w])
	var cw := First10.choice_words(0.8)
	var stake := int(Ladder.RUNGS[0]["stake"])
	_expect(cw["title"][0] == "JANUSZ MRUGA" and cw["title"][1] == "Janusz is flashing you", "the choice card's title: %s" % [cw["title"]])
	_expect(cw["body"][0].begins_with("„Do Palmy, kto pierwszy?”") and "0,8 km" in cw["body"][0] and "%d zł" % stake in cw["body"][0]
			and "%d respektu" % Ladder.WIN_GAIN in cw["body"][0], "the Polish body has the route (0,8), the stake and the gain: %s" % cw["body"][0])
	_expect("0.8 km" in cw["body"][1] and "%d zł" % stake in cw["body"][1] and "%d respect." % Ladder.WIN_GAIN in cw["body"][1]
			and "First of six rivals" in cw["body"][1], "the English body: %s" % cw["body"][1])
	_expect(stake == 60 and Ladder.WIN_GAIN == 100, "the reward is 60 zł and 100 respect (the ladder's data)")
	var bs: PackedStringArray = cw["buttons"]
	_expect(bs.size() == 3 and bs[0] == "ŚCIGAJ SIĘ · +%d zł|START RACE · +%d zł" % [stake, stake], "START RACE button: %s" % [bs])
	_expect(bs[1] == "Łuber · od %d zł|Give a lift · from %d zł" % [int(Rules.BASE), int(Rules.BASE)] and int(Rules.BASE) == 25, "the ride chip is from Rules.BASE: %s" % [bs])
	_expect(bs[2] == "Lot ratunkowy|Helicopter rescue", "the fly chip names the existing rescue: %s" % [bs])
	_expect(First10.choice_words(-1.0)["body"][1].contains("? km"), "an unknown route reads as ? km, never an invented number")
	for l: Array in [cw["body"], cw["title"]]:
		for x in l:
			_expect(str(x).length() <= 110, "the choice card's text at most 110 characters: %s" % x)
	for b: String in [FirstSteps.ALL_BUTTON] + Array(bs):
		_expect(b.get_slice_count("|") == 2 and b.get_slice("|", 0).length() <= 30, "a button's two words: %s" % b)
	var tr := FirstSteps.tick_words("race", 3, true)
	_expect(not "garaż" in tr[0] and not "garage" in tr[1], "the race pays without directing to the garage")
	_expect(not "rivals" in FirstSteps.words("all_body")[1], "7/7 celebrates the rewards")
	for l: Array in [First10.END_TITLE, First10.END_BODY, First10.END_FREE]:
		_expect(l.size() == 2 and str(l[0]) != str(l[1]), "the end card in Polish and English: %s" % [l])
		for x in l:
			_expect(str(x).length() <= 100, "an end card line at most 100 characters: %s" % x)
	var w := First10.end_words()
	_expect(w.size() == 4 and First10.REPO in w[1], "the repo's name on the card (the shared line under the Polish)")
	_expect("OpenStreetMap" in w[1] and "GUGiK" in w[1], "the credits on the card (the shared line)")
	_expect(First10.REPO in w[3] and "OpenStreetMap" in w[3], "UI-F12: the credits and repo in the English body too")
	var readme := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../README.md").simplify_path())
	if readme != "":
		_expect(("https://" + First10.REPO) in readme, "README names %s" % First10.REPO)
	_expect(First10.END_BUTTON.get_slice("|", 0) == "JEDŹ DALEJ" and First10.END_BUTTON.get_slice("|", 1) == "FREE ROAM", "the button: %s" % First10.END_BUTTON)
	_summary.append("words")


func _line(done: Dictionary) -> String:
	var parts := PackedStringArray()
	for id: String in First10.BEATS:
		parts.append("%s %s" % [id.substr(0, 2), str(roundi(_at(done, id))) if done.has(id) else "-"])
	return " ".join(parts)


## PT-30: the Powiśle beat's arrow, from the real districts data.
func _powisle() -> void:
	var d := Districts.new()
	var f := First10.new()
	_expect(f.powisle_at() == Vector3.INF, "no districts: no Powiśle arrow")
	if not d.load_data():
		_expect(false, "districts data loads")
	else:
		f.districts = d
		var at := f.powisle_at()
		var want: Vector2 = d.districts[int(d.by_id["powisle"])]["at"]
		_expect(at != Vector3.INF and Vector2(at.x, at.z).distance_to(want) < 0.01, "the Powiśle arrow at the district's label: %s" % at)
		_summary.append("Powiśle arrow at %.0f, %.0f" % [at.x, at.z])
	f.free()
	d.free()


## Engagement plan 2026-12-12: a won rival race is a first success (F's question 1: HELI and the phone
## open with it), and a fast approach to the guided stand gets the lift-off line, at most twice.
func _first_success() -> void:
	var w := _fresh()
	_expect(not Wallet.first_success(w), "a fresh save has no first success")
	w.jobs["race"] = 1
	_expect(Wallet.first_success(w) and w.jobs_done() == 0, "a won race is a first success, job totals unchanged")
	var w2 := _fresh()
	w2.jobs["kebab"] = 1
	_expect(Wallet.first_success(w2), "a paid delivery is a first success")
	_expect(Wallet.is_success_kind("race") and Wallet.is_success_kind("kebab") and not Wallet.is_success_kind("courier")
			and not Wallet.is_success_kind("meet_drag"), "race and jobs open HELI, other NOT_JOBS payouts don't")
	var fast := First10.SLOW_SPEED + 3.0
	_expect(First10.slow_due(First10.SLOW_NEAR - 5.0, fast, true, 0, false, false), "fast near the stand: the lift-off line")
	_expect(not First10.slow_due(First10.SLOW_NEAR + 5.0, fast, true, 0, false, false), "far from the stand: no line")
	_expect(not First10.slow_due(First10.SLOW_NEAR - 5.0, First10.SLOW_SPEED - 3.0, true, 0, false, false), "slow enough: no line")
	_expect(not First10.slow_due(10.0, fast, false, 0, false, false), "told this approach: not again until PASS_FAR")
	_expect(not First10.slow_due(10.0, fast, true, First10.SLOW_TELLS, false, false), "at most SLOW_TELLS a launch")
	_expect(not First10.slow_due(10.0, fast, true, 0, true, false) and not First10.slow_due(10.0, fast, true, 0, false, true),
			"no line with the order on or after the first delivery")
	_expect(First10.SLOW_SPEED < Jobs.FIRST_PULL_IN_SPEED and First10.SLOW_NEAR < First10.PASS_FAR,
			"no speed is refused by the stand without the lift-off line (SLOW_SPEED under its catch speed), re-arms past PASS_FAR")
	_expect(First10.slow_due(First10.SLOW_NEAR - 5.0, (First10.SLOW_SPEED + Jobs.FIRST_PULL_IN_SPEED) / 2.0 + 0.6, true, 0, false, false),
			"a car just over the catch speed (12-13 m/s) near the stand hears the line")
	_expect(str(FirstSteps.words("stand_slow")[0]) != "" and str(FirstSteps.words("stand_slow")[1]) != "", "stand_slow words in PL and EN")
	# Onboarding phase 2 (13 Dec): the stand's cue on the real control: lift, then brake when too late.
	var catch := Jobs.FIRST_PULL_IN_SPEED
	_expect(First10.stand_cue(First10.SLOW_NEAR - 5.0, First10.SLOW_SPEED + 1.0, true, false, false, false) == "lift", "closing fast: lift off")
	_expect(First10.stand_cue(First10.BRAKE_NEAR - 2.0, catch + 2.0, true, false, false, false) == "brake_stand", "near and over the catch speed: brake")
	_expect(First10.stand_cue(First10.BRAKE_NEAR - 2.0, (First10.SLOW_SPEED + catch) / 2.0, true, false, false, false) == "lift", "near, under the catch speed: lifting is enough")
	_expect(First10.stand_cue(10.0, First10.SLOW_SPEED - 0.5, true, false, false, true) == "", "slow enough: the cue goes")
	_expect(First10.stand_cue(10.0, catch + 2.0, false, false, false, false) == "", "leaving: no new cue")
	_expect(First10.stand_cue(10.0, catch + 2.0, false, false, false, true) == "brake_stand", "a cue up stays while still too fast")
	_expect(First10.stand_cue(10.0, catch + 2.0, true, true, false, true) == "" and First10.stand_cue(10.0, catch + 2.0, true, false, true, true) == "",
			"the order on or a delivery ended: the cue goes")
	for id: String in ["lift_gas", "lift_point", "lift_key", "lift_pad", "brake_stand", "door_lift", "door_brake", "welcome_gas", "welcome_point", "welcome_key", "welcome_pad",
			"lift_pad_point", "lift_key_point", "welcome_pad_point", "welcome_key_point"]:
		var cw: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/tips.json")) as Dictionary)["hints"].get(id, {})
		_expect(str(cw.get("pl", "")) != "" and str(cw.get("en", "")) != "" and str(cw.get("pl", "")).split(" ").size() <= 8 \
				and str(cw.get("en", "")).length() <= 42, "stand cue %s: both languages, 8 words, 42 chars" % id)
	# Hunt 14 Dec: the moving "stand" line was 10 to 13 words, over the moving burst, so it never showed while driving.
	for key: String in ["stand"]:
		for lang in 2:
			var wc: int = Messages.word_count(str(First10.LINES[key][lang]))
			_expect(wc <= Messages.BURST, "first10 line '%s' fits the moving burst (%d words, burst %d)" % [key, wc, Messages.BURST])
	w.free()
	w2.free()
	_summary.append("first success: race win counts, lift-off line")


## F 2026-12-07 (the "First 10 minutes" plan): on Tajny klient's fresh save the first kebab comes
## before his call. The beats, the outcome, the save rule and the call's wait.
func _first_win() -> void:
	var w := _fresh()
	_expect(First10.first_win_due(w), "a fresh save gets the first win")
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	_expect(not First10.first_win_due(w), "a saved first win (even skipped) is never run again")
	var w2 := _fresh()
	w2.jobs["kebab"] = 1
	_expect(not First10.first_win_due(w2), "a save with a job done skips the first win")
	# The stand objective starts in drive. Pickup text follows the phase transition.
	var f := {"free": true, "input": false, "ordered": false, "delivered_t": -1.0, "paid": false, "phase": "drive",
			"moved": false, "idle": 0.0, "arrow_driven": 0.0, "stand_d": 30.0}
	_expect(First10.first_win_decide(0.0, f, {}) == ["stand"], "GO activates the stand objective")
	var stand := {"stand": 0.0}
	f["idle"] = First10.FIRST_FINGER_IDLE
	_expect(First10.first_win_decide(5.0, f, stand) == ["finger"], "the finger for a car that stood %.0f s after the card" % First10.FIRST_FINGER_IDLE)
	f["moved"] = true
	_expect(First10.first_win_decide(5.0, f, stand).is_empty(), "no finger once the car moved")
	f["phase"] = "pickup"
	_expect(First10.first_win_decide(9.0, f, stand).is_empty(), "pickup keeps the existing stand beat")
	f["idle"] = 600.0
	_expect(First10.first_win_decide(700.0, f, {"stand": 9.0, "finger": 1.0}).is_empty(), "standing still never makes the lure (no call for a car that waits)")
	f["stand_d"] = First10.PASS_FAR + 30.0
	f["passed"] = true
	_expect(First10.first_win_decide(40.0, f, {"stand": 9.0, "finger": 1.0}).is_empty(), "driving past the stand is no skip: the arrow turns them back")
	f["arrow_driven"] = First10.LURE_LATEST
	_expect(Array(First10.first_win_decide(120.0, f, {"stand": 9.0, "finger": 1.0})) == ["lure"], "the lure after %.0f s driven since the arrow" % First10.LURE_LATEST)
	f["arrow_driven"] = 10.0
	f["stand_d"] = First10.LURE_AWAY
	_expect(Array(First10.first_win_decide(30.0, f, {"stand": 9.0, "finger": 1.0})) == ["lure"], "the lure once %.0f m from the stand" % First10.LURE_AWAY)
	var busy := f.duplicate()
	busy["free"] = false
	_expect(First10.first_win_decide(200.0, busy, {"finger": 4.0}).is_empty(), "no arrow and no lure while something else is on")
	var ordered := f.duplicate()
	ordered["ordered"] = true
	_expect(First10.first_win_decide(200.0, ordered, {"stand": 2.0, "finger": 4.0}).is_empty(), "no lure once the order is on")
	# The phases (pure).
	var p := {"ordered": false, "delivered_t": -1.0, "driven": First10.DRIVE_FREE_S - 0.2}
	_expect(First10.phase_next("controls", p) == "controls" and First10.phase_next("", p) == "", "the card ends only on its buttons; an ended first minute stays ended")
	_expect(First10.phase_next("drive", p) == "drive", "no pickup text before %.0f s driven" % First10.DRIVE_FREE_S)
	p["driven"] = First10.DRIVE_FREE_S
	_expect(First10.phase_next("drive", p) == "pickup", "the pickup phase after %.0f s driven" % First10.DRIVE_FREE_S)
	p["ordered"] = true
	_expect(First10.phase_next("pickup", p) == "deliver" and First10.phase_next("drive", p) == "deliver", "the guided order on: the delivery step")
	p["delivered_t"] = 50.0
	_expect(First10.phase_next("deliver", p) == "" and First10.phase_next("pickup", p) == "", "a delivery ended (paid or let go): the first minute is over")
	# The outcome.
	_expect(First10.first_win_result(f, {"stand": 2.0}) == "", "the first win runs until paid or let go")
	_expect(First10.first_win_result(f, {"stand": 2.0, "lure": 90.0}) == "skipped", "the lure made: skipped (the call comes, HELI waits)")
	var paid := ordered.duplicate()
	paid["delivered_t"] = 70.0
	paid["paid"] = true
	_expect(First10.first_win_result(paid, {"stand": 2.0}) == "paid", "a paid delivery is the win")
	var gone := ordered.duplicate()
	gone["delivered_t"] = 70.0
	_expect(First10.first_win_result(gone, {"stand": 2.0}) == "skipped", "a guided order let go is no win, but the call comes")
	_expect(First10.first_win_result(paid, {"stand": 2.0, "lure": 90.0}) == "paid", "a paid delivery wins over a lure the same tick")
	var after := f.duplicate()
	after["delivered_t"] = 70.0
	after["paid"] = true
	after["arrow_driven"] = First10.LURE_LATEST
	_expect(First10.first_win_decide(200.0, after, {"stand": 2.0, "finger": 4.0}).is_empty(),
			"no lure once a paid job ended (the win, not the lure's toast)")
	_summary.append("first win")
	w.free()
	w2.free()
	_first_win_runs()


## Fix 2 (2026-12-10): the first win against the real Jobs (jobs.gd: its order state and getters, no
## city) and the real First10 (`setup`, `facts`, `tick`) on a synthetic clock; only the HUD is a toy.
## Before the fix, an offer at another stand that the player declined kept "ordered" true (jobs.gd
## `orders_started` > 0): no lure, no result, and Kebabulo's call (tajny_klient.gd `wait_first`)
## waited for the whole session. Also: an unrelated paid job is the win, and after a skipped win
## the first paid job opens HELI and the phone.
func _first_win_runs() -> void:
	# 1. An offer at another stand, NOT NOW, drive on: the lure comes, the result is "skipped".
	var r := _win_rig()
	var g: First10 = r["g"]
	var jobs: Jobs = r["jobs"]
	var hud: ToyHud = r["hud"]
	var w: Wallet = r["w"]
	_expect(g.first_win and g.first_win_waits(), "a fresh save runs the first win")
	_expect(jobs.pinned == 0, "the first stand's order is the guided one: pinned %d" % jobs.pinned)
	_win_clock(g, 20.0)
	_offer(jobs, 1, false)
	_win_clock(g, 26.0)
	_expect(not g.fired.has("lure") and g.first_win_waits(), "nothing while the other stand's card is up")
	jobs.stage = Jobs.Stage.NONE  # NOT NOW (jobs.gd `_card_pressed`, then `_ended`)
	jobs.job = Jobs.Job.NONE
	_expect(jobs.orders_started() == 1 and not jobs.first_on(), "the old rule's trap is set: an order made, not the guided one")
	_win_clock(g, First10.LURE_LATEST + 10.0)  # the other stand's card held the arrow's clock 6 s
	_expect(g.fired.has("lure"), "the lure comes after a declined offer elsewhere")
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and not g.first_win_waits(),
			"the first win ends skipped, so Kebabulo may call: %s" % w.intro.get(First10.FIRST_WIN_KEY, "-"))
	_expect(not hud.vehicle_shown, "a skipped first win keeps HELI and the phone hidden")
	_expect(not hud.toasts.is_empty() and hud.toasts[-1] == str(FirstSteps.words("fm_wait")[0]), "the lure publishes the closing explanation")
	# 1b. The first paid job of any kind after the skip opens them.
	w.pay(60, 0, "sloik")
	_expect(hud.vehicle_shown, "the first paid job after a skipped win opens HELI and the phone")
	_win_free(r)
	# 2. An offer elsewhere accepted and paid: the first win is "paid", with no lure.
	r = _win_rig()
	g = r["g"]
	jobs = r["jobs"]
	hud = r["hud"]
	w = r["w"]
	_win_clock(g, 20.0)
	_offer(jobs, 1, false)
	jobs.stage = Jobs.Stage.DELIVER  # GO!
	_win_clock(g, First10.LURE_LATEST + 10.0)
	_expect(not g.fired.has("lure") and g.first_win_waits(), "no lure while the other stand's kebab is on its way")
	w.pay(80, 10, "kebab")
	# Astra review v3 F06: the win is in the payment's own write, before any tick (a quit on the receipt keeps it).
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_PAID and not g.first_win_waits(), "the paid win is saved with the payment: %s" % w.intro.get(First10.FIRST_WIN_KEY, "-"))
	jobs.stage = Jobs.Stage.RESULT
	_win_clock(g, First10.LURE_LATEST + 12.0)
	jobs.stage = Jobs.Stage.NONE
	jobs.job = Jobs.Job.NONE
	_win_clock(g, First10.LURE_LATEST + 14.0)
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_PAID, "an unrelated paid job is the first win: %s" % w.intro.get(First10.FIRST_WIN_KEY, "-"))
	_expect(not g.fired.has("lure"), "no lure's toast over the win")
	_expect(hud.vehicle_shown, "the win opens HELI and the phone")
	_win_free(r)
	# 2b. Code review 13 Dec: a rival win is the first success too (it opens HELI), so the guide's win is "paid", not skipped.
	r = _win_rig()
	g = r["g"]
	jobs = r["jobs"]
	hud = r["hud"]
	w = r["w"]
	_win_clock(g, 20.0)
	w.pay(120, 10, "race")
	_win_clock(g, First10.LURE_LATEST + 14.0)
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_PAID, "a rival win is the first win: %s" % w.intro.get(First10.FIRST_WIN_KEY, "-"))
	_win_free(r)
	# 3. The guided order itself on its way at LURE_LATEST: no lure, the first win waits for it.
	r = _win_rig()
	g = r["g"]
	jobs = r["jobs"]
	_win_clock(g, 20.0)
	_offer(jobs, 0, true)
	jobs.stage = Jobs.Stage.DELIVER
	_expect(jobs.first_on(), "jobs.gd `first_on`: the guided order on its way")
	_win_clock(g, First10.LURE_LATEST + 10.0)
	_expect(not g.fired.has("lure") and g.first_win_waits(), "the guided order on its way holds the lure")
	_win_free(r)
	_summary.append("first win runs")


## Build 20 plan v3 T1, the first win v2 and the "not now" path. Each part fails on the code before it:
## - B20-4: the run starts ~40 m before the first stand (it was ~340 m back), the stand ahead of it.
## - B20-6, A09: driving past the stand ends the first win at once ("passed": the lure, Kebabulo's call),
##   and driving off the guided order's open card lets it go instead of taking it.
## - B20-5: the first delivery's card is the win and the money with one button (no NASTĘPNE).
## - B20-7, A07: after Kebabulo's first NOT NOW, Janusz's race alone (START RACE or ✕) within seconds,
##   while the call gate (300 s after a turned-down call) is still shut.
## - B20-8: the rivals' RACE prompts wait while Kebabulo's call is due and not answered.
func _first_win_v2() -> void:
	# The start: the stand ~40 m straight ahead. F 2026-12-14: the start is the one new players had
	# before build 20 (Marszałkowska between Złota and Sienkiewicza); a closer stand moves to it, the
	# start does not move to a stand.
	_expect(First10.START.distance_to(Vector2(-961.6, 95.0)) < 5.0,
			"the new game's start moved to %s: F keeps it on Marszałkowska by Złota; move the first stand instead" % First10.START)
	var stand := Jobs.FIRST_STAND
	var heading := Vector2(sin(deg_to_rad(First10.START_HEADING)), -cos(deg_to_rad(First10.START_HEADING)))
	var to := stand - First10.START
	_expect(to.length() < 70.0 and to.normalized().dot(heading) > 0.75,
			"the run starts close before the first stand, facing it: %.0f m, dot %.2f" % [to.length(), to.normalized().dot(heading)])
	# First minute v3: driving past the stand is no skip any more (B20-6 is reversed by F 2026-12-14: the
	# arrow turns them back); leaving LURE_AWAY m away is, with one line, so Kebabulo still calls.
	var r := _win_rig()
	var g: First10 = r["g"]
	var w: Wallet = r["w"]
	var car: CharacterBody3D = r["car"]
	var ring: Vector3 = (r["jobs"] as Jobs).stand_ring(0)
	car.position = ring + Vector3(0, 0, 10.0)
	_win_clock(g, 4.0)
	car.position = ring - Vector3(0, 0, First10.PASS_FAR + 5.0)
	_win_clock(g, 14.0)
	_expect(not g.fired.has("lure") and g.first_win_waits(), "past the stand with no order: nothing lost, the arrow stays")
	car.position = ring - Vector3(0, 0, First10.LURE_AWAY + 5.0)
	_win_clock(g, 16.0)
	_expect(g.fired.has("lure") and w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and not g.first_win_waits(),
			"%.0f m away with no order: one line, the first win ends skipped, so Kebabulo calls (%s)" % [First10.LURE_AWAY, w.intro.get(First10.FIRST_WIN_KEY, "-")])
	_expect(not (r["jobs"] as Jobs).first_hold and (r["hud"] as ToyHud).toasts.size() >= 2, "the stands are free again and the wait line was said")
	_win_free(r)
	# The guided order's open card: driving off lets it go, an ordinary one goes; parked through the
	# countdown takes it.
	_expect(Jobs.order_step(true, true, false) == "drop" and Jobs.order_step(false, true, false) == "go",
			"driving off the guided order lets it go (A09); an ordinary order is taken (PT-13)")
	_expect(Jobs.order_step(true, false, true) == "go" and Jobs.order_step(true, false, false) == "",
			"parked through the countdown takes it; before that it waits")
	# Onboarding phase 2 (13 Dec): the first ticket asks; unanswered it closes to free driving.
	_expect(Jobs.order_step(true, false, true, true) == "drop" and Jobs.order_step(true, false, false, true) == "",
			"the asking first ticket is never started by the clock: it closes after FIRST_ORDER_WAIT")
	_expect(Jobs.FIRST_ORDER_WAIT >= 12.0 and Jobs.FIRST_ORDER_COUNT <= 5, "the first ticket gives time to read and counts only its last seconds")
	_expect(First10.door_cue(First10.SLOW_NEAR - 5.0, First10.DOOR_LIFT_OVER + 2.0, true, false) == "door_lift", "the door: closing fast, slow down")
	_expect(First10.door_cue(First10.BRAKE_NEAR - 5.0, First10.DOOR_LIFT_OVER + 2.0, true, false) == "door_brake", "the door: near and fast, brake")
	_expect(First10.door_cue(First10.BRAKE_NEAR - 5.0, (First10.DOOR_BRAKE_OVER + First10.DOOR_LIFT_OVER) * 0.5, true, false) == "door_brake",
			"the door: near between the brake and lift speeds still says brake")
	_expect(First10.input_id("lift", DriveControls.CLASSIC, true, false) == "lift_pad" and First10.input_id("lift", 0, true, false) == "lift_pad_point"
			and First10.input_id("welcome", 0, false, true) == "welcome_key_point" and First10.input_id("welcome", DriveControls.CLASSIC, false, false) == "welcome_gas",
			"cue words follow the scheme as well as the input (Point/Fixed: the stick and keys aim)")
	_expect(First10.door_cue(10.0, Jobs.ARRIVE_SPEED - 1.0, true, true) == "" and First10.door_cue(30.0, 14.0, false, false) == "",
			"the door: slow enough or leaving, no cue")
	_expect(First10.DOOR_LIFT_OVER > Jobs.ARRIVE_SPEED and First10.DOOR_BRAKE_OVER > Jobs.ARRIVE_SPEED, "the door's cues sit over its stop speed")
	# P4 (13 Dec): back after 72 h, a car left standing gets one cue; a driver who sets off sees nothing.
	_expect(First10.welcome_step(First10.WELCOME_IDLE - 0.5, false, true, false) == "" and First10.welcome_step(First10.WELCOME_IDLE, false, true, false) == "show",
			"welcome: after WELCOME_IDLE s standing, not before")
	_expect(First10.welcome_step(1.0, true, true, false) == "drop" and First10.welcome_step(9.0, false, true, true) == "drop"
			and First10.welcome_step(9.0, false, false, false) == "", "welcome: driving or tips off drop it, a busy moment waits")
	_expect(First10.WELCOME_AWAY_S == 72 * 3600, "welcome: three days away")
	_expect(Jobs.pulls_in(Jobs.FIRST_PULL_IN - 1.0, Jobs.FIRST_PULL_IN_SPEED - 1.0, true) and not Jobs.pulls_in(Jobs.FIRST_PULL_IN - 1.0, Jobs.FIRST_PULL_IN_SPEED - 1.0, false),
			"the first stand's pull-in is wider and faster than an ordinary one's")
	# The first delivery's card.
	_expect(Array(Jobs.result_buttons(true)).size() == 1 and Array(Jobs.result_buttons(false)).size() == 2,
			"the first delivery's card has one button, no NASTĘPNE: %s" % [Jobs.result_buttons(true)])
	_expect(str(Jobs.result_title(true, 0.9)[1]).begins_with("First kebab"), "its title is the win")
	# Kebabulo's first NOT NOW: Janusz's race alone, at once, with the call gate shut.
	r = _win_rig()
	g = r["g"]
	var hud: ToyHud = r["hud"]
	w = r["w"]
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	hud.calls_ok = false  # 300 s after a turned-down call (pacing.json calls.decline_gap)
	var toy_riv := ToyRivals.new()
	toy_riv.stage = true
	g.rivals = toy_riv
	_win_clock(g, 30.0)
	g.later_choice()
	_win_clock(g, 30.0 + 1.0)
	_expect(toy_riv.guide_hold, "in the seconds before Janusz's offer no rival's own prompt takes her slot (review)")
	_win_clock(g, 30.0 + First10.LATER_DELAY + 1.0)
	_expect(g._choice_up and hud.card != "", "Janusz's offer is up %.0f s after the NOT NOW, call gate shut (A07)" % (First10.LATER_DELAY + 1.0))
	_expect(toy_riv.guide_hold, "and while it is up")
	_expect(hud.buttons == 1 and hud.card_close() == 1, "one offer: START RACE and the ✕ (B20-7), %d buttons" % hud.buttons)
	hud.press_card_close()
	_expect(not g._choice_up and int(w.intro.get("choice_pick", 0)) == First10.CHOICE_PICKS.size(), "its ✕ is JUST DRIVE, saved once")
	_win_clock(g, g.t + 1.0)
	_expect(not toy_riv.guide_hold, "answered: the rivals' prompts come again")
	toy_riv.free()
	_expect(First10.choice_index(2, false) == 2 and First10.choice_close(false) == First10.CHOICE_CLOSE, "the guide's card keeps its four answers")
	_win_free(r)
	# The rivals' prompts wait for Kebabulo's answer.
	r = _win_rig()
	g = r["g"]
	w = r["w"]
	var riv := Rivals.new()
	g.rivals = riv
	var tk := ToyTajny.new()
	g.link_tajny(tk)
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	_win_clock(g, 20.0)
	_expect(riv.guide_hold, "after the first win, while Kebabulo is not answered: no rival's RACE prompt (B20-8)")
	tk.held = false
	_win_clock(g, 21.0)
	_expect(not riv.guide_hold, "answered: the prompts come again")
	riv.free()
	tk.free()
	_win_free(r)
	_summary.append("first win v2")


## A failed placement stays quiet. A staged ticket expires quietly or starts on an explicit press.
func _janusz_side_offer() -> void:
	for decision in ["failed", "expired", "started", "displaced"]:
		var r := _win_rig()
		var g: First10 = r.g
		var hud: ToyHud = r.hud
		var w: Wallet = r.w
		g._first_win_end("skipped")  # Kebabulo's answer can only follow a finished lesson.
		var riv := ToyRivals.new()
		riv.stage = decision != "failed"
		g.rivals = riv
		var events: Array[String] = []
		g.beat.connect(func(id: String, how: String, _at: float) -> void:
			if id == "janusz":
				events.append(how))
		g.later_choice()
		_win_clock(g, First10.LATER_DELAY + 0.5)
		if decision == "failed":
			_expect(not hud.cards_up() and not g.hint_shown() and events == ["failed"],
					"no lane: no fallback card or route")
		else:
			_expect(hud.card_is(g) and hud.side and not hud.card_modal and hud.card_optional,
					"Janusz appears as an optional side ticket")
			if decision == "started":
				hud.press(0)
			elif decision == "displaced":
				hud.show_card("New offer", "", PackedStringArray(["OK"]), Color.WHITE)
				g.tick()
				_expect(hud.card == "New offer", "displacement keeps the incoming offer")
			else:
				_win_clock(g, g.t + First10.CHOICE_LIFE + 0.5)
			_expect(events == [decision], "Janusz reports one %s event (%s)" % [decision, events])
		_expect(not g.hint_shown() and riv.called_out < 0 and not riv.waiting,
				"the ticket closes without setting a route or holding the rival")
		_expect(riv.started == (decision == "started"), "only explicit acceptance starts the race")
		_expect(w.intro.has("choice"), "the single invitation is consumed")
		_win_free(r)
		riv.free()


## LATER to Kebabulo's call: a short race and a short order on one card, whichever of them can be had.
func _later_two_things() -> void:
	for case: String in ["race", "order", "close", "no janusz", "never stops", "no stand", "busy"]:
		var r := _win_rig()
		var g: First10 = r.g
		var hud: ToyHud = r.hud
		var w: Wallet = r.w
		var riv := ToyRivals.new()
		riv.stage = case != "no janusz"
		riv.stopped = case != "never stops"
		g.rivals = riv
		var stands := ToyStands.new()
		if case == "no stand":
			stands.offer = {}
		var real_jobs: Node = g.jobs
		g._first_win_end("skipped")
		g.jobs = stands
		var events: Array[String] = []
		g.beat.connect(func(id: String, how: String, _at: float) -> void:
			if id == "later":
				events.append(how))
		var tk := ToyPutOff.new()
		tk.declines = 1
		tk.held = false
		g.link_tajny(tk)
		tk.put_off.emit()
		_win_clock(g, g.t + First10.LATER_DELAY - 1.0)
		_expect(not hud.cards_up(), "later %s: no card on the call's heels" % case)
		_win_clock(g, g.t + 1.5 + (First10.CHOICE_HALINA_WAIT if case == "never stops" else 0.0))
		var count := 1 if case in ["no janusz", "never stops", "no stand"] else 2
		_expect(hud.card_is(g) and hud.side and hud.card_optional and hud.buttons == count and hud.card_close() == count,
				"later %s: a side card with %d buttons and a ✕ (%d)" % [case, count, hud.buttons])
		match case:
			"race", "no stand": hud.press(0)
			"order": hud.press(1)
			"no janusz", "never stops": hud.press(0)
			"close": hud.press_card_close()
			"busy": _win_clock(g, g.t + First10.CHOICE_LIFE + 0.5)
		_expect(riv.started == (case in ["race", "no stand"]) and not riv.waiting, "later %s: the race starts only when asked for" % case)
		_expect(stands.taken == (case in ["order", "no janusz", "never stops"]), "later %s: so does the order" % case)
		if case != "no stand":  # that one is Janusz's own card (`_janusz_side_offer`)
			_expect(events == ["shown", {"race": "race", "order": "order", "no janusz": "order", "never stops": "order", "close": "exit", "busy": "expired"}[case]],
					"later %s: told once (%s)" % [case, events])
		_expect(not hud.cards_up() and w.intro.has("choice"), "later %s: the card is gone and used up" % case)
		_expect(riv.cooled == (case in ["order", "close", "busy"]), "later %s: Janusz does not ask again at once" % case)
		if stands.taken:
			g.tick()
			_expect(riv.guide_hold, "later %s: no roadside offer on the way to the stand" % case)
			stands.taken = false  # the stand took the order
		tk.put_off.emit()
		_win_clock(g, g.t + First10.LATER_DELAY + First10.CHOICE_HALINA_WAIT + 1.0)
		_expect(not hud.cards_up() and not riv.guide_hold, "later %s: a second LATER brings no second card" % case)
		g.jobs = real_jobs
		_win_free(r)
		riv.free()
		stands.free()
		tk.free()


## LATER, then the player rings Kebabulo back before the card is due, or starts anything else from the map: the
## card must neither wait for its end nor come over it.
func _later_story_taken() -> void:
	# Before Janusz is sent for, and while he rolls up; by Kebabulo's chapter, and by START on another poster.
	for way: Array in [[0.0, true], [First10.LATER_DELAY + 0.5, true], [0.0, false], [First10.LATER_DELAY + 0.5, false]]:
		var wait: float = way[0]
		var r := _win_rig()
		var g: First10 = r.g
		var riv := ToyRivals.new()
		riv.stage = true
		g.rivals = riv
		var stands := ToyStands.new()
		var real_jobs: Node = g.jobs
		g._first_win_end("skipped")
		g.jobs = stands
		riv.stopped = false
		var tk := ToyPutOff.new()
		tk.declines = 1
		tk.held = false
		g.link_tajny(tk)
		tk.put_off.emit()
		_win_clock(g, g.t + wait)
		if way[1]:
			tk.saved = 1
		else:
			g.yield_road()
		_win_clock(g, g.t + First10.LATER_DELAY + First10.CHOICE_HALINA_WAIT + 2.0)
		_expect(not r.hud.cards_up() and not riv.waiting and not riv.guide_hold, "later, %s after %.1f s: no card, no offers held" % ["story taken" if way[1] else "START on the map", wait])
		g.jobs = real_jobs
		_win_free(r)
		riv.free()
		stands.free()
		tk.free()


class ToyPutOff extends ToyTajny:
	signal put_off


class ToyStands extends Node:
	var offer := {"stand": 3, "road": 223.0}
	var taken := false
	func short_offer() -> Dictionary:
		return offer
	func short_on() -> bool:
		return taken
	func take_short(what: Dictionary) -> bool:
		taken = what == offer
		return taken
	func ride_offered() -> bool:
		return false
	func orders_started() -> int:
		return 1
	func stand_ring(_i: int) -> Vector3:
		return Vector3.INF


## A saved choice beat leaves one staging retry, with the same side ticket if Janusz can stop.
func _retry_race() -> void:
	var r := _win_rig(false, {First10.FIRST_WIN_KEY: Wallet.FIRST_WIN_PAID})
	var g: First10 = r.g
	var hud: ToyHud = r.hud
	var w: Wallet = r.w
	var riv := ToyRivals.new()
	g.rivals = riv
	var outcomes: Array[String] = []
	var record := func(id: String, how: String, _t: float) -> void:
		if id == "janusz":
			outcomes.append(how)
	g.beat.connect(record)
	var tk := ToyTajny.new()
	tk.declines = 1
	tk.held = false
	g.link_tajny(tk)
	_win_clock(g, First10.RETRY_DELAY + 0.5)
	_expect(not hud.cards_up() and outcomes.is_empty(), "loading after a Kebabulo refusal leaves Janusz independent")
	g.later_choice()
	_win_clock(g, g.t + First10.LATER_DELAY + 0.5)
	_expect(not hud.cards_up() and not g.hint_shown() and outcomes == ["failed"],
			"no lane: the first search ends quietly")
	_expect(w.intro.has("choice") and not w.intro.has("choice_pick") and w.intro.get(First10.RETRY_KEY) == 1,
			"no lane: the choice beat is consumed and the staging retry is saved")
	g.later_choice()
	_win_clock(g, g.t + First10.LATER_DELAY + 0.5)
	_expect(outcomes == ["failed"], "the retry waits for another launch")
	var pending := w.intro.duplicate()
	_win_free(r)
	tk.free()
	riv.free()

	for decision in ["started", "exit", "failed", "expired"]:
		outcomes.clear()
		r = _win_rig(false, pending)
		g = r.g
		hud = r.hud
		w = r.w
		riv = ToyRivals.new()
		riv.stage = decision != "failed"
		g.rivals = riv
		g.beat.connect(record)
		var choice_events: Array[String] = []
		g.race_choice.connect(func(_owner: Object, result: String, source: String) -> void:
			choice_events.append("%s:%s" % [result, source]))
		_win_clock(g, First10.RETRY_DELAY + 0.5)
		if decision == "failed":
			_expect(not hud.cards_up(), "retry with no lane also ends quietly")
		else:
			_expect(hud.card_is(g) and hud.side and not hud.card_modal and hud.card_optional
					and hud.button_words.size() == 1 and "START RACE" in hud.button_words[0],
					"reload restores the retry after a saved choice beat as a staged side ticket")
			if decision == "started":
				hud.press(0)
				_expect(w.intro.get("choice_pick") == 1, "accepting the retry saves the race choice")
			elif decision == "exit":
				hud.press_card_close()
				_expect(w.intro.get("choice_pick") == First10.CHOICE_PICKS.size(), "closing the retry saves just drive")
			else:
				_win_clock(g, g.t + First10.CHOICE_LIFE + 0.5)
		g.tick()
		_expect(outcomes == [decision] and riv.started == (decision == "started"),
				"the saved retry reports one %s event (%s)" % [decision, outcomes])
		if decision in ["started", "exit"]:
			var result := "accepted" if decision == "started" else "refused"
			_expect(choice_events == ["shown:retry", result + ":retry"],
					"telemetry distinguishes a saved retry from a first invitation")
		_expect(not hud.cards_up() and not g.hint_shown() and riv.called_out < 0 and not riv.waiting and not riv.guide_hold,
				"the retry releases the slot and rival")
		_expect(w.intro.get(First10.RETRY_KEY, 0) == 0 and w.intro.get("choice") == pending["choice"],
				"finishing the retry clears its save flag and preserves the original choice beat")
		if decision in ["expired", "failed"]:
			_expect(not w.intro.has("choice_pick"), "an unanswered retry claims no player choice")
		_win_free(r)
		riv.free()


## The rivals as First10 asks them, with nobody near (no roll-up, no call-out): the card shows alone.
class ToyRivals extends Node:
	var stage := false
	var waiting := false
	var stopped := true
	var started := false
	var spot := Vector2.INF
	var moving_at := Vector2.INF
	var rival := 0
	var called_out := -1
	var guide_hold := false
	var first_result := ""
	var state := 0
	func busy() -> bool:
		return false
	func raced() -> bool:
		return false
	func first_waiting() -> bool:
		return waiting
	func first_stopped() -> bool:
		return waiting and stopped
	func first_start() -> bool:
		waiting = false
		started = true
		return true
	func racing() -> bool:
		return started
	func call_first(_name := "", _prompt := true, _near := false) -> bool:
		waiting = stage
		return waiting
	func first_route_m() -> float:
		return 800.0 if waiting else -1.0
	var cooled := false
	func first_decline(_quiet := false, cool := false) -> void:
		waiting = false
		cooled = cool
	func call_out(i: int) -> Vector2:
		called_out = i if spot != Vector2.INF else -1
		return spot
	func index_of(_name: String) -> int:
		return 0

	func rival_at(_name: String) -> Vector2:
		return moving_at


func _order_holds_janusz() -> void:
	var r := _win_rig()
	var g: First10 = r.g
	var hud: ToyHud = r.hud
	var riv := ToyRivals.new()
	riv.stage = true
	riv.stopped = false
	g.rivals = riv
	var held := [true]
	g.automatic_offers_held = func() -> bool: return held[0]
	g.later_choice()
	_win_clock(g, First10.LATER_DELAY + 0.5)
	_expect(not hud.cards_up() and not riv.waiting and g._later_due, "an accepted phone order keeps Janusz's invitation pending")
	held[0] = false
	g.tick()
	_expect(riv.waiting and g._choice_pending, "Janusz can roll up after the order clears")
	held[0] = true
	riv.stopped = true
	g.tick()
	_expect(not hud.cards_up() and g._choice_pending, "a new food order also holds a staged invitation")
	held[0] = false
	g.tick()
	_expect(hud.card_is(g), "the staged invitation appears once the order route clears")
	_win_free(r)
	riv.free()


func _reminders() -> void:
	var r := _win_rig()
	var g: First10 = r.g
	var w: Wallet = r.w
	var jobs: Jobs = r.jobs
	var hud: ToyHud = r.hud
	var car := CharacterBody3D.new()
	root.add_child(car)
	g.car = car
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	var kebab_key := First10.WHAT_NEXT_KEY + "kebab"
	# An earlier declined order leaves the session counter high with no order in progress.
	jobs._orders = 1
	g._next_free = First10.WHAT_NEXT
	g.tick()
	_expect(g.hint_shown() and g.hint_word == "KEBAB" and not w.intro.has(kebab_key) and hud.toasts.is_empty(),
			"a queued reminder has yet to use a display or send a toast")
	g.t = g.hint_until + 0.1
	g.tick()
	_expect(not g.hint_shown() and not w.intro.has(kebab_key), "a covered reminder can expire without using a display")
	g._next_free = First10.WHAT_NEXT
	g.tick()
	g.hint_presented()
	g.hint_presented()
	g.tick()
	_expect(g.hint_shown() and w.intro.get(kebab_key, 0) == 1 and hud.toasts.size() == 1,
			"one actual display counts once and earlier declined orders don't spend the reminder")
	_offer(jobs, 0, false)
	g.tick()
	_expect(not g.hint_shown() and w.intro.get(kebab_key, 0) == First10.WHAT_NEXT_MAX,
			"a new order at the pointed stand completes the reminder")
	jobs.stage = Jobs.Stage.NONE
	var riv := ToyRivals.new()
	riv.moving_at = Vector2(80, 60)
	g.rivals = riv
	g._next_free = First10.WHAT_NEXT
	g.tick()
	_expect(g.hint_at == Vector3(80, 0, 60), "the Janusz reminder starts at the rival's current position")
	riv.moving_at = Vector2(95, 85)
	g.tick()
	_expect(g.hint_at == Vector3(95, 0, 85), "the live reminder follows Janusz")
	riv.moving_at = Vector2.INF
	g.tick()
	_expect(not g.hint_shown(), "the reminder clears when Janusz leaves the map")
	_win_free(r)
	riv.free()
	car.free()


func _pickup_toast() -> void:
	const FRAME := 1.0 / 60.0
	for approach: String in ["steady", "early_brake", "late_brake", "miss", "order"]:
		var w: Wallet = _fresh()
		First10.prepare_career(w)
		var hud: Hud = Hud.new()
		root.add_child(hud)
		hud.set_scheme(DriveControls.CLASSIC)
		var car: Car = Car.new()
		root.add_child(car)
		var jobs: Jobs = Jobs.new()
		var ring: Vector3 = Vector3(Jobs.FIRST_STAND.x, 0.0, Jobs.FIRST_STAND.y)
		jobs._stands.append({"at": ring, "ring": ring})
		var g: First10 = _lesson_guide(w, hud, car, First10.Activities.new(), jobs)
		g.begin()
		g._controls_pick()
		g._lesson_frame(STEP)
		g._on_lesson_tap(0)
		g._lesson_frame(STEP)
		_expect(hud.lesson_step() == -1 and g._lesson_step == LessonSteps.LessonStep.BRAKE,
				"pickup: BRAKE is left to the stand's own cue on the approach")

		car.vel = Vector3.FORWARD * 5.0
		car.position = ring + Vector3.BACK * (First10.STAND_SOON + 2.0)
		hud.set_speed(18)
		g._first_win_tick({"free": true})
		var early_brake := approach == "early_brake"
		car.position = ring + Vector3.BACK * (First10.BRAKE_NEAR + 2.0)
		car.vel = Vector3.FORWARD * 11.0
		if early_brake:
			car.position = ring + Vector3.BACK * (First10.BRAKE_NEAR - 1.0)
			car.vel = Vector3.FORWARD * (Jobs.FIRST_PULL_IN_SPEED + 1.0)
		g._first_win_tick({"free": true})
		_expect(g.phase == "pickup" and g.fired.has("stand"), "pickup: approaching the stand issues the instruction")
		if early_brake:
			g._lesson_frame(STEP)
			_expect(hud.coach_up() == "brake_stand" and hud._coach_ticket.is_visible_in_tree()
					and hud.messages.queued("toast") == 1,
					"pickup: the urgent stand-braking cue keeps its priority")
			car.vel = Vector3.FORWARD * 5.0
			g._first_win_tick({"free": true})
			g._lesson_frame(STEP)
			hud._frame(STEP)

		hud._relayout()
		var words: Array = FirstSteps.words("fm_pickup")
		var expected: String = Lang.pick(str(words[0]), str(words[1]))
		_expect(hud._toast_box.is_visible_in_tree() and hud._toast.text == expected, "pickup: the instruction is visible")
		if approach in ["late_brake", "miss", "order"]:
			for frame in 30:
				g._lesson_frame(FRAME)
				hud._frame(FRAME)
			var remaining: float = hud._toast_left
			var pickup_id: String = g._pickup_toast_id
			car.position = ring + Vector3.BACK * (First10.BRAKE_NEAR - 1.0)
			car.vel = Vector3.FORWARD * (Jobs.FIRST_PULL_IN_SPEED + 1.0)
			hud.set_speed(roundi(car.vel.length() * 3.6))
			g._first_win_tick({"free": true})
			g._lesson_frame(FRAME)
			_expect(hud.coach_up() == "brake_stand" and hud._coach_ticket.is_visible_in_tree(),
					"pickup: the late braking cue is visible")
			_expect(hud.messages.has_request(pickup_id) and not hud._toast_box.is_visible_in_tree(),
					"pickup: late urgent braking interrupts and queues the instruction")
			for frame in 60:
				g._lesson_frame(FRAME)
				hud._frame(FRAME)
			if approach == "order":
				g._on_first_delivery_started()
			elif approach == "miss":
				car.position = ring + Vector3.FORWARD * (First10.SLOW_NEAR + 1.0)
			else:
				car.vel = Vector3.FORWARD * 5.0
				hud.set_speed(18)
			g._first_win_tick({"free": true, "ordered": approach == "order"})
			hud._frame(FRAME)
			hud._relayout()
			if approach == "order":
				_expect(g.phase == "deliver" and not hud.messages.has_request(pickup_id)
						and not hud._toast_box.is_visible_in_tree(), "pickup: delivery withdraws the queued instruction")
				for frame in 20:
					g._lesson_frame(STEP)
					hud._frame(STEP)
				_expect(hud.lesson_step() == -1 and g._lesson_step >= 0,
						"pickup: STEER stays hidden, not retired, while the delivery has no turn near")
			else:
				_expect(hud.coach_up() == "" and hud._toast_box.is_visible_in_tree() and hud._toast.text == expected
						and absf(hud._toast_left - remaining) <= FRAME + 0.001,
						"pickup: the instruction returns with its remaining reading time after %s" % approach)
		if approach != "order":
			var survives: bool = true
			for frame in ceili(hud._toast_left / STEP):
				g._lesson_frame(STEP)
				survives = survives and hud._toast_box.is_visible_in_tree() and hud._toast.text == expected and hud.lesson_step() == -1
				hud._frame(STEP)
			_expect(survives, "pickup: the instruction stays visible through subsequent lesson frames")
			if approach == "miss":
				car.vel = Vector3.FORWARD * 5.0
				hud.set_speed(18)
			for frame in ceili(Messages.CAPTION_GAP / STEP) + 1:
				hud._frame(STEP)
				g._lesson_frame(STEP)
			_expect(not hud._toast_box.is_visible_in_tree() and hud.lesson_step() == -1,
					"pickup: nothing more to read after the instruction finishes (%s)" % approach)
		g.free()
		jobs.free()
		car.free()
		hud.free()
		w.free()


## Exercise the production target publisher and HUD geometry as soon as GO releases the car.
func _first_stand_headings() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1266, 585)
	root.add_child(viewport)
	var game := Main.new()
	game.view = SubViewportContainer.new()
	game.hud = Hud.new()
	viewport.add_child(game.hud)
	var hud := game.hud as Hud
	game.car = Car.new()
	viewport.add_child(game.car)
	game.car.position = Vector3(First10.START.x, 0.0, First10.START.y)
	game.cam = Camera3D.new()
	game.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	game.cam.size = 28.0
	viewport.add_child(game.cam)
	game.cam.make_current()
	var jobs := Jobs.new()
	var ring := Vector3(Jobs.FIRST_STAND.x, 0.0, Jobs.FIRST_STAND.y)
	jobs._stands.append({"at": ring, "ring": ring})
	var arrow_was := Access.arrow
	Access.arrow = Access.ARROW_DIRECTION
	for yaw: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		var w := _fresh()
		First10.prepare_career(w)
		game.wallet = w
		var g := _lesson_guide(w, hud, game.car, game.activities, jobs)
		game.first10 = g
		var stand_beats: Array[float] = []
		g.beat.connect(func(id: String, _how: String, at: float) -> void:
			if id == "stand":
				stand_beats.append(at))
		g.begin()
		game.car.rotation.y = yaw
		var forward := -game.car.basis.z
		var focus := game.car.position + forward * 8.0
		game.cam.look_at_from_position(focus - forward * 40.0 + Vector3.UP * 24.0, focus)
		g.card_pressed(0)
		g._lesson_frame(STEP)
		game._show_target()
		hud._relayout()
		var edge := hud.edge_pointer()
		var pin: bool = hud._target_visible and hud._pin_shown(hud._target_inside())
		var edge_visible: bool = not edge.is_empty() and (edge["bounds"] as Rect2).has_area()
		_expect(hud.markers.destination == Vector2(ring.x, ring.z) and (pin or edge_visible),
				"GO heading %.0f° publishes the stand's map destination and lays out a pin or edge pointer" % rad_to_deg(yaw))
		_expect(hud.lesson_step() == 0 and g._pickup_toast_id == "" and stand_beats == [0.0],
				"GO heading %.0f° shares the screen with GAS, fires one stand beat and holds the pickup text" % rad_to_deg(yaw))
		Access.arrow = Access.ARROW_OFF
		_expect(hud.edge_pointer().is_empty(), "the first stand respects edge arrows off")
		Access.arrow = Access.ARROW_DIRECTION
		g.free()
		w.free()
	Access.arrow = arrow_was
	jobs.free()
	game.view.free()
	game.free()
	viewport.free()


func _first_stand_escape() -> void:
	var saved := {"opening_rules": 1, "tajny_owed": 1}
	var r := _win_rig(false, saved)
	var g: First10 = r.g
	var jobs: Jobs = r.jobs
	var w: Wallet = r.w
	var hud: ToyHud = r.hud
	var car := CharacterBody3D.new()
	r.car = car
	root.add_child(car)
	g.car = car
	g._lesson_step = 0
	var tajny := Tajny.new()
	tajny.wallet = w
	tajny.active = true
	g.link_tajny(tajny)
	g.card_pressed(0)
	car.velocity = Vector3.RIGHT * 5.0
	var ring := jobs.stand_ring(jobs.first_stand())
	car.position = ring + Vector3.RIGHT * (First10.LURE_AWAY - 1.0)
	_win_clock(g, First10.TICK)
	_expect(g.first_win_waits() and g.phase == "drive" and g._lesson_step == 0,
			"399 m during the unfinished lesson stays in drive")
	car.position = ring + Vector3.RIGHT * First10.LURE_AWAY
	_win_clock(g, 2.0 * First10.TICK)
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and jobs.pinned == -1
			and not g.hint_shown() and hud.toasts.is_empty(),
			"400 m during the unfinished lesson retires the first stand objective and order quietly")
	_expect(w.keep.has(Tajny.WIN_CALL_KEY) and not tajny._receipt_open,
			"the drive-away exit queues Kebabulo's invitation without a receipt")
	tajny.free()
	_win_free(r)


func _first_stand_timeout() -> void:
	var r := _win_rig(false, {"opening_rules": 1, "tajny_owed": 1})
	var g: First10 = r.g
	var w: Wallet = r.w
	var car := CharacterBody3D.new()
	r.car = car
	root.add_child(car)
	g.car = car
	car.position = Vector3(First10.START.x, 0.0, First10.START.y)
	car.velocity = Vector3.FORWARD * 5.0
	g.card_pressed(0)
	g._lesson_step = LessonSteps.LessonStep.GAS
	_win_clock(g, First10.LURE_LATEST + First10.DRIVE_FREE_S + 1.0)
	_expect(g.first_win_waits() and g._arrow_driven == 0.0 and g.hint_shown(),
			"more than 90 s of driving with GAS still up spends none of the drop clock")
	g._lesson_step = LessonSteps.LessonStep.BRAKE  # what is left is taught by the road, not in its way
	var ticks := roundi(First10.LURE_LATEST / First10.TICK)
	for _tick in ticks - 1:
		g.tick()
	_expect(g.first_win_waits(), "a tick short of 90 s of driving with nothing to learn on screen keeps the order")
	g.tick()
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and r.jobs.pinned == -1,
			"90 s of driving after GAS skips and retires the order")
	_win_free(r)


## First minute v3 (F 2026-12-14, doc "First minute v3", every-case table): the real director on a
## synthetic clock, a stand-in car (position and speed set by hand) and the real Jobs' holds.
func _first_minute() -> void:
	# Step 1: the card, the car held; doing nothing for 700 s fires nothing and no call comes.
	var r := _win_rig(false)
	var g: First10 = r["g"]
	var jobs: Jobs = r["jobs"]
	var hud: ToyHud = r["hud"]
	var w: Wallet = r["w"]
	var car := CharacterBody3D.new()
	car.position = Vector3(First10.START.x, 0.0, First10.START.y)
	g.car = car
	r["car"] = car
	_expect(g.phase == "controls" and g.holds_car() and hud.card_is(g) and jobs.first_hold and jobs.first_guided,
			"step 1: the controls card is up, the car held, the stands held, the guided handover on")
	_expect(hud.buttons == 1, "the card has one button, JEDŹMY! (%d)" % hud.buttons)
	_win_clock(g, 700.0)
	_expect(g.phase == "controls" and g.first_win_waits() and not g.hint_shown() and not hud.finger and hud.toasts.is_empty(),
			"step 1, nothing pressed for 700 s: still the card alone; no arrow, finger, toast or call (%s)" % [hud.toasts])
	hud.hide_card()  # something else took the card down
	_win_clock(g, 701.0)
	_expect(hud.card_is(g), "the controls card comes back when something else took it down")
	# JEDŹMY!, parked: the objective stays live and the finger waits for FIRST_FINGER_IDLE.
	g.card_pressed(0)
	_expect(g.phase == "drive" and not g.holds_car() and hud.card == "", "JEDŹMY!: the free drive, the car let go, the card gone")
	_win_clock(g, 701.0 + First10.FIRST_FINGER_IDLE - 0.5)
	_expect(not hud.finger, "no finger before %.0f s standing" % First10.FIRST_FINGER_IDLE)
	_win_clock(g, 701.0 + First10.FIRST_FINGER_IDLE + 0.3)
	_expect(hud.finger, "the finger after %.0f s standing" % First10.FIRST_FINGER_IDLE)
	_win_clock(g, 900.0)
	_expect(g.phase == "drive" and g.hint_shown() and not jobs.first_hold and jobs.first_only
			and g.first_win_waits() and hud.toasts.is_empty(),
			"parked after JEDŹMY! for 3 min: objective and ring live, no pickup text or lure (%s)" % [hud.toasts])
	# Driving away from the stand delays the pickup instruction.
	car.position = Vector3(First10.START.x, 0.0, First10.START.y + 40.0)  # behind the start: never closing
	car.velocity = Vector3(0, 0, 6.0)
	_win_clock(g, 900.0 + First10.DRIVE_FREE_S - 0.6)
	_expect(g.phase == "drive" and g.hint_shown() and hud.toasts.is_empty(), "no pickup text before %.0f s driven" % First10.DRIVE_FREE_S)
	_win_clock(g, 900.0 + First10.DRIVE_FREE_S + 0.4)
	_expect(g.phase == "pickup" and g.hint_shown() and g.hint_word == "KEBAB" and not jobs.first_hold and jobs.first_only,
			"%.0f s driven: pickup text with the existing stand objective and ring" % First10.DRIVE_FREE_S)
	_expect(hud.toasts.size() == 1 and hud.toasts[0] == str(FirstSteps.words("fm_pickup")[0]), "one line: %s" % [hud.toasts])
	for line: String in hud.toasts + hud.toasts_en:
		_expect(line.split(" ").size() <= 6, "the pickup line is short: %s" % line)
	# Pickup, standing still for 700 s: the arrow stays, no lure, no call.
	car.velocity = Vector3.ZERO
	_win_clock(g, 1700.0)
	_expect(g.phase == "pickup" and g.hint_shown() and not g.fired.has("lure") and g.first_win_waits(),
			"the arrow stays while the car stands (it outlives HINT_S), no lure, no call")
	jobs.first_delivery_started.emit()
	_expect(g.phase == "deliver" and not g.hint_shown() and not hud.card_is(g), "instant handover retires pickup without a second choice")
	_win_free(r)
	# Driving up to the stand: the pickup text comes early, within STAND_SOON m and closing.
	r = _win_rig(false)
	g = r["g"]
	car = CharacterBody3D.new()
	g.car = car
	r["car"] = car
	var ring: Vector3 = (r["jobs"] as Jobs).stand_ring(0)
	car.position = Vector3(First10.START.x, 0.0, First10.START.y)
	car.velocity = Vector3(0, 0, -8.0)
	var drive_at: Array[float] = []
	g.beat.connect(func(id: String, _how: String, at: float) -> void:
		if id == "fm_drive":
			drive_at.append(at))
	g.card_pressed(0)
	_win_clock(g, 1.0)
	_expect(drive_at == [0.0], "pressing JEDŹMY! at session start begins free drive at 0.0 s")
	_expect(g.phase == "drive" and g.assist_at() == ring, "driving off from the start: free drive with stand assist")
	car.position = ring + Vector3(0, 0, First10.STAND_SOON - 2.0)
	_win_clock(g, 1.4)
	_expect(g.phase == "pickup" and g.hint_shown(), "closing within %.0f m of the stand: pickup text now, before %.0f s (Astra review F01)" % [First10.STAND_SOON, First10.DRIVE_FREE_S])
	_expect(g.assist_at() == ring, "the stop assist takes the first stand's ring in the pickup step")
	_win_free(r)
	# Astra round 2 R12, R06: no friend or rescue call into the unfinished lesson; a dropped guided order
	# ends it at once (saved), even while something else is busy. Parked: the lesson waits on.
	var ms_script := GDScript.new()
	ms_script.source_code = "extends Node\nvar lesson_hold := false\n"
	ms_script.reload()
	var ms: Node = ms_script.new()
	r = _win_rig(false)
	g = r["g"]
	w = r["w"]
	_win_clock(g, 700.0)
	_expect(g.first_win_waits() and g.friends_wait(), "R12: 700 s into the lesson the friends' calls still wait")
	# The toy rescue line only for the phase switches (the director's tick asks the real one more).
	g.missions = ms
	g._to_phase("pickup")
	_expect(ms.lesson_hold, "Autopilot C06: the rescue line's countdown stands still in the lesson")
	g._hint((r["jobs"] as Jobs).stand_ring(0), "KEBAB", First10.HINT_S)
	g._on_first_dropped("x")
	_expect(w.intro.get(First10.FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED and not g.first_win_waits() and not g.friends_wait(),
			"R06: a dropped guided order ends the first win at once: %s" % w.intro.get(First10.FIRST_WIN_KEY, "-"))
	var saved := w.intro.duplicate()
	_expect(w.write_count() > 0, "dropping the opening order saves the skipped outcome")
	_expect(not ms.lesson_hold, "the rescue line runs again once the lesson is over")
	_expect(not g.hint_shown(), "the ended lesson clears its pickup arrow immediately")
	g.missions = null
	ms.free()
	_win_free(r)
	# Continue a governed career with a fresh Jobs instance. The skipped outcome is final.
	saved["opening_rules"] = 1
	r = _win_rig(false, saved)
	g = r["g"]
	jobs = r["jobs"]
	hud = r["hud"]
	_expect(jobs.pinned == -1 and not g.hint_shown() and not jobs.first_guided and not jobs.first_only and not jobs.first_hold,
			"continue after a dropped production order: the stand has no short order or objective")
	_expect(not g.first_win_waits() and not g.guided() and hud.card == "",
			"continue after a dropped opening order: the lesson does not restart or hold calls")
	var resumed_car := CharacterBody3D.new()
	root.add_child(resumed_car)
	r.car = resumed_car
	g.car = resumed_car
	_win_clock(g, First10.WHAT_NEXT + First10.TICK)
	_expect(not g.hint_shown(), "the automatic First Steps reminder does not restore the skipped stand objective")
	_win_free(r)
	r = _win_rig(false, saved, {"race": 1})
	jobs = r["jobs"]
	_expect(jobs.pinned == -1, "a saved first success clears the need to restore the opening order")
	_win_free(r)
	# Pure: the controls line per input, every one short.
	for id: String in ["fm_ctl_gas", "fm_ctl_arrows", "fm_ctl_point", "fm_ctl_key", "fm_ctl_key_point", "fm_ctl_pad", "fm_ctl_pad_point",
			"fm_title", "fm_tag", "fm_go", "fm_pickup", "fm_handover", "fm_door", "fm_exhibit", "fm_door_cold", "fm_city", "fm_wait"]:
		var words: Array = FirstSteps.words(id)
		_expect(str(words[0]) != id and str(words[1]) != "", "dialogue.json has %s" % id)
		for l: String in words:
			_expect(l.split(" ").size() <= 8, "first-minute words are short (F: minimal): %s" % l)
	_expect(First10.input_id("fm_ctl", DriveControls.CLASSIC, false, false) == "fm_ctl_gas" and First10.input_id("fm_ctl", DriveControls.CLASSIC, true, false) == "fm_ctl_pad",
			"the controls line follows the input")
	_summary.append("first minute v3")


## Chapter 1's opening as First10 sees it (tajny_klient.gd: `holds_opening`, the links it sets).
class ToyTajny extends Node:
	var active := true
	var saved := 0
	var declines := 0
	var held := true
	var open_quests: Callable
	var wait_first: Callable
	func holds_opening() -> bool:
		return held


## A fresh save, a Jobs with two stands (0 at the first stand, 1 elsewhere), the toy HUD with HELI and
## the phone hidden as Tajny klient hides them, and First10 set up for the first win and begun.
func _win_rig(moving := true, saved := {}, paid := {}) -> Dictionary:
	var w := _fresh()
	w.intro = saved.duplicate()
	w.jobs = paid.duplicate()
	var jobs: Jobs = Jobs.new()
	var at := Vector3(Jobs.FIRST_STAND.x, 0.0, Jobs.FIRST_STAND.y)
	var far := at + Vector3(600.0, 0.0, 0.0)
	jobs._stands.append({"at": at, "ring": at})
	jobs._stands.append({"at": far, "ring": far})
	var hud := ToyHud.new()
	hud.set_vehicle_shown(false)
	var g := First10.new()
	g.wallet = w
	g.hud = hud
	g.jobs = jobs
	g.job_on = func() -> bool: return jobs.stage != Jobs.Stage.NONE
	g.setup(false, false, true)
	g.begin()
	hud.input_ms = 1  # the player touched: no finger
	# First minute v3: the controls card is up and the car held; JEDŹMY!, a car driving at 5 m/s by the
	# start, and the free drive done, so the arrow comes on the first look (the phases: `_first_minute`).
	if moving:
		_expect(g.holds_car() and hud.card_is(g), "the first win opens on the controls card, the car held")
		g.card_pressed(0)
		var car := CharacterBody3D.new()
		root.add_child(car)
		car.position = Vector3(First10.START.x, 0.0, First10.START.y)
		car.velocity = Vector3(0, 0, 5.0)
		g.car = car
		g._driven = First10.DRIVE_FREE_S
		return {"w": w, "jobs": jobs, "hud": hud, "g": g, "car": car}
	return {"w": w, "jobs": jobs, "hud": hud, "g": g}


func _win_free(r: Dictionary) -> void:
	var rig_car: Variant = r.get("car")
	if rig_car is Node and is_instance_valid(rig_car):
		(rig_car as Node).free()
	for k: String in ["g", "jobs", "hud", "w"]:
		(r[k] as Object).free()


## An order offered at stand `i` (jobs.gd `_begin_kebab`'s state, without the card): the count goes
## up at the offer, before GO or NOT NOW.
func _offer(jobs: Jobs, i: int, first: bool) -> void:
	jobs._orders += 1
	jobs.job = Jobs.Job.KEBAB
	jobs.stage = Jobs.Stage.ORDER
	jobs._order = {"stand": i, "first": first}
	if i == jobs.pinned:
		jobs.pinned = -1


## Runs First10's clock to second `until`, a look every TICK s (as `_process`).
func _win_clock(g: First10, until: float) -> void:
	while g.t < until:
		g.t += First10.TICK
		g.tick()


## The HUD calls the first win makes, on the shared stand-in (fakes.gd `Hud`: toasts, cards, calls);
## `shown` is HELI and the phone (hud.gd `set_vehicle_shown`), plus the ghost finger and `offer_ok`.
class ToyHud extends Fakes.Hud:
	var input_ms := 0
	## The real hud parents the art and frees it with the card; the toy has no card, so it frees it.
	func set_card_art(a: Control, _left := false, _below := false) -> void:
		if a != null:
			a.free()
	func set_card_lead(_i: int) -> void:
		pass
	var finger := false
	func ghost_finger(on: bool) -> void:
		finger = on
	func finger_shown() -> bool:
		return finger
	func set_vehicle_shown(on: bool) -> void:
		vehicle_shown = on
	func offer_ok() -> bool:
		return true


class QuietHud extends ToyHud:
	func _init() -> void:
		messages = Messages.new()
