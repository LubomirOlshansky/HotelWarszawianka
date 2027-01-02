extends SceneTree
## Every running activity against every offer, in the real game (architecture audit 2026-12-22, step 4).
##
## The other activity checks build one activity on a stand-in HUD, so a gate that lives in main.gd, in
## the real HUD or in the phone is never asked, and a fix can pass its check and do nothing in the game
## (#1838). This one boots main.tscn on the prebuilt city and asks the real screen, phone, message
## director and activity director:
##
##   rows      what is on: every activity in `activities.list`, started by the ways a player has
##             (its call answered on the card, a pull-in, a walk-up), and the moments between
##             (`_moments`): a call that rings, an offer card, a friend at the car, a food order
##             taken in the phone, a police chase;
##   columns   what may come: every call by its own clock and each chapter's owed call (`_clocks`),
##             every place in the street that starts something when the car stops there (`_places`),
##             every QUESTS row and phone button that starts something (`_buttons`).
##
## What must hold in each cell:
##   - the run stays on, the same run, and nothing else rings, offers or starts;
##   - a button the player can press does what it says, or says why not: never silence, never an
##     enabled button that ends in "busy", and what it brought is still there a moment later;
##   - once the run is over nothing is left holding the next start.
## The first row has nothing on, and there every column must really come: a column that no longer fires
## would otherwise pass in every row. An activity that no column starts fails the check: give it one in
## `_clocks` or `_places`.
## Then every mission the full map's PLAY NOW can offer (play_now.gd) is started by its START, and one of them
## from the air: it must bring its own card, call, door or run, never an empty street.
## Not here: the trend job's roadside fares (they need a crowd at one door; check_trend_job.gd).
##
## Run, one part at a time (each about four minutes, so CI runs them side by side):
##   godot --headless --path game --fixed-fps 30 --script res://tools/check_offer_pairs.gd
##       -- --nosave --notitle --prebuilt --pairs-part=runs|moments [--pairs-row=NAME] [--pairs-log]
## Use `--pairs-part=starts` for just the reserved bus, counter and rival arrivals after the handoff.
## Use `--pairs-part=handoff` for the restored boar offer alone, without loading the city.

const PauseReasons := preload("res://scripts/pause_reasons.gd")
const Activity := preload("res://scripts/activity.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Rules := preload("res://scripts/phone_rules.gd")
const Rivals := preload("res://scripts/rivals.gd")
const BoatRace := preload("res://scripts/boat_race.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const Tapczan := preload("res://scripts/tapczan.gd")
const TajnyKlient := preload("res://scripts/tajny_klient.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const BusTour := preload("res://scripts/bus_tour.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const StartCircle := preload("res://scripts/start_circle.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const Napkin := preload("res://scripts/napkin.gd")
const First10 := preload("res://scripts/first10.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
const Fakes := preload("res://tools/fakes.gd")
const PlayNow := preload("res://scripts/play_now.gd")
const PlayStart := preload("res://scripts/play_start.gd")

const START_FRAMES := 9000
## A clock set this far (s) does not come due during the check.
const NEVER := 1.0e6
const REFUSED := ["Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first"]
## The callers' own clocks, by the name each script gives its countdown.
const COUNTDOWNS := ["_next_call", "call_in", "_call_in", "_offer_in", "tease_in"]
## The activities with no call of their own: they start from a place in the street, by the owed call
## or by a rival's approach, all columns of their own.
const NO_CLOCK := ["rival race", "jobs", "shisha", "chairs", "tapczan", "closed_race", "rally", "bus_tour", "boar_rush", "toilets", "night", "river", "way"]
## The way to a place taken with START on the map (taken_way.gd) holds the others back and never runs: check_quest_lines.gd has it.
const NEVER_RUNS := ["way"]
## Frames a caller or a place is given in the first row; the other rows wait as long as it took there.
const PATIENCE := 240
const MARGIN := 10
const SEARCHES := 8
## Frames the last thing may take to go (a door's button looks for the car four times a second).
const SETTLE := 60

var g: Node
var hud: CanvasLayer
var acts: RefCounted
var fails := 0
var cells := 0
var log_on := false
var only := ""
## "runs", "moments", "starts" for the focused regressions, or both matrices when empty.
var part := ""
var home := Transform3D.IDENTITY
var columns := {}
var buttons := {}
## Frames each column took to come in the first row.
var took := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pairs-row="):
			only = a.trim_prefix("--pairs-row=")
		elif a.begins_with("--pairs-part="):
			part = a.trim_prefix("--pairs-part=")
		log_on = log_on or a == "--pairs-log"
	_run()


func _run() -> void:
	await process_frame
	_restored_boar_offer()
	if part == "handoff":
		print("offer_pairs: OK" if fails == 0 else "offer_pairs: %d FAILED" % fails)
		quit(0 if fails == 0 else 1)
		return
	g = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(g)
	current_scene = g
	var n := 0
	while not bool(g._started) and n < START_FRAMES:
		await process_frame
		n += 1
	if not bool(g._started):
		_fail("boot", "the game did not start in %d frames" % START_FRAMES)
		quit(1)
		return
	# A prebuilt city brings its own ground material: paint a race or the night meet lays with another one stays under the road
	# when the view goes behind the car.
	if g._ctx.ground_mat == null or g._ctx.ground_mat != g.map.flat_material:
		_fail("boot", "the activities' ground material is not the city's (main.gd _ctx.ground_mat)")
	hud = g.hud
	acts = g.activities
	home = g.car.global_transform
	# What main.gd hands every activity is really there: a lambda written on one line swallows the rest of that line,
	# and the street race lost its camera without an error (2026-12-24).
	for p: Dictionary in g._ctx.get_property_list():
		if p["type"] == TYPE_CALLABLE and not (g._ctx.get(p["name"]) as Callable).is_valid():
			_fail("the activities' ctx", "`%s` is not set" % p["name"])
	if g._ctx.walkers == null:
		_fail("the activities' ctx", "`walkers` is not set")
	g.wallet.intro[Napkin.DAWN_KEY] = 1  # the story's end card came long ago
	g.wallet.zl = 100000
	await _clear()
	await _frames(30)
	await _startup_guards()
	if part != "moments":
		await _reserved_starts()
	if part != "starts":
		await _matrix()
	print("offer_pairs: %d cells" % cells)
	print("offer_pairs: OK" if fails == 0 else "offer_pairs: %d FAILED" % fails)
	# The last scene still plays (a chase's sounds and cards): let it go before the engine does.
	columns.clear()
	buttons.clear()
	g.queue_free()
	await _frames(SETTLE)
	quit(0 if fails == 0 else 1)


func _matrix() -> void:
	await _control()
	buttons = _buttons()
	if part != "moments":
		for name: String in buttons:
			_career(buttons[name].get("next", ""))
			if name == "phone luber":
				_luber_fixture()
			_pacing_shut()
			await _press("nothing on, %s" % name, buttons[name], true, false)
			await _clear()
		await _play_now()
		await _play_end_card()
		await _play_seen()
		await _play_past_prompt()
		await _play_story_arrival()
		await _play_chairs_arrival()
		await _taken_ways()
		await _rows()
	if part != "runs":
		await _moments()


func _restored_boar_offer() -> void:
	var game := Main.new()
	var rig := Node3D.new()
	root.add_child(rig)
	game.hud = Hud.new()
	game.map = Fakes.FlatMap.new()
	game.car = Main.Car.new()
	game.heli = Main.Heli.new()
	for node: Node in [game.hud, game.map, game.car, game.heli]:
		rig.add_child(node)
	var boars := BoarRush.new()
	var w := Wallet.new()
	w.persistent = false
	w.intro = {Wallet.LEGACY_FLIGHT: 1, Wallet.DELIVERY_CHOICE_KEY: First10.DeliveryPick.STORY,
			StoryArc.TAJNY_KEY: StoryArc.TAJNY_DONE}
	game.wallet = w
	boars.wallet = w
	boars.hud = game.hud
	game.activities.world_free = func() -> bool: return true
	game.activities.add(boars)
	var guide := First10.new()
	guide.wallet = w
	guide._running = true
	guide._boars = boars
	game.hud.set_vehicle_shown(true)
	guide._delivery_tick()
	cells += 1
	if not game.hud.card_is(boars) or boars.phase != Activity.Phase.OFFER:
		_fail("restored boar offer", "the saved handoff did not show the boar offer")
	else:
		game._toggle_vehicle()
		if game.flying:
			_fail("restored boar offer", "HELI took off while the car hunt was on offer")
		boars.card_pressed(1)
		if not game.flying:
			game._toggle_vehicle()
			if not game.flying:
				_fail("restored boar offer", "HELI stayed locked after declining the offer")
	guide.free()
	boars.free()
	w.free()
	game.free()
	rig.free()


func _reserved_starts() -> void:
	_career("")
	var index := -1
	for i in g.jobs._stands.size():
		if g.jobs.stand_open(i) and i != g.jobs.pinned:
			index = i
			break
	if index < 0:
		_fail("reserved starts", "no ordinary kebab stand")
		return
	var counter: Dictionary = g.jobs.stand_entry(index)
	var stand: Dictionary = g.jobs._stands[index]
	var rescue: Activity = g.missions
	cells += 1
	g.phone.open()
	_take("ogorek")
	if not g.quest_pin.get("tour", false):
		_fail("booked bus", "OGÓREK did not pin a tour")
	else:
		_pacing_open()
		acts._foreground = acts.RESCUE_FOREGROUND
		rescue._call_in = 0.05
		rescue._idle_tick(0.1)
		if rescue._call_in != 0.05 or rescue.phase != Activity.Phase.IDLE:
			_fail("booked bus", "Dispatch 112 advanced its countdown on the way to the bus")
		if rescue.phase == Activity.Phase.RING:
			rescue.close()
		rescue._call_in = NEVER
		_put_at(counter["at"])
		stand["cool"] = false
		g.jobs._look_for_work()
		if not g.jobs.idle() or not g.quest_pin.get("tour", false):
			_fail("booked bus", "a kebab stand interrupted the booking")
		else:
			var bus := g.phone._bus_tours() as BusTour
			_put_at(g.quest_pin["at"])
			bus._spot_poll = 0.0
			bus._idle_tick(0.25)
			if not bus.busy() or not g.quest_pin.is_empty():
				_fail("booked bus", "the reserved bus did not use its pin and start")
	await _clear()
	g.tracking._boarding_ms = 0  # the grace period at the bus has passed
	_pacing_open()
	rescue._call_in = 0.05
	rescue._idle_tick(0.1)
	if rescue.phase != Activity.Phase.RING:
		_fail("booked bus", "Dispatch 112 did not resume after the reservation")
	rescue.close()
	rescue._call_in = NEVER

	cells += 1
	_put_at(counter["at"])
	stand["cool"] = false
	g.jobs._look_for_work()
	if not hud.card_is(g.jobs):
		_fail("declined counter", "the free stand did not offer an order")
	else:
		hud.press_card(1)
		if not stand["cool"] or not g.jobs.idle():
			_fail("declined counter", "declining the order did not cool the stand")
		PlayStart.go(g, {"id": counter["id"], "place": counter})
		g.jobs._look_for_work()
		if not hud.card_is(g.jobs):
			_fail("declined counter", "START did not reopen the order with the car still there")
	await _clear()

	cells += 1
	_career("")
	g._call_rival_out(0)
	if not _rival_waits():
		_fail("called-out race", "the rival did not reserve a ring")
	else:
		_chase()
		var at: Vector3 = g.rivals._out_pos
		_put(Transform3D(home.basis, at))
		g.rivals._out_tick(0.1)
		if not g.police.chasing() or not _rival_waits():
			_fail("called-out race", "the reserved race started during a chase")
		g.police._end("shift")
		g.rivals._out_tick(0.1)
		if not g.rivals.racing():
			_fail("called-out race", "the reserved race did not start once the chase cleared")
	await _clear()


func _fail(where: String, what: String) -> void:
	fails += 1
	print("  FAIL %s: %s" % [where, what])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


# --- the save and the clocks -------------------------------------------------------------------

## The save of a player whose next chapter is `next` ("" the story is over).
func _career(next: String) -> void:
	var before := true
	for id: String in StoryArc.ids():
		before = before and id != next
		for key: String in [StoryArc.DONE_KEY, StoryArc.PRESENTED_KEY, StoryArc.STARTED_KEY, StoryArc.RUN_KEY, StoryArc.GOLD_KEY]:
			g.wallet.intro.erase(key + id)
		if before:
			g.wallet.intro[StoryArc.DONE_KEY + id] = 1
	g.wallet.intro[StoryArc.TAJNY_KEY] = StoryArc.TAJNY_DONE if next != StoryArc.TAJNY_KEY else 0
	g.wallet.jobs.erase("meet_drag")
	g.wallet.jobs.erase("boat_race")
	g.wallet.intro.erase(StoryArc.TAJNY_NO)
	g.wallet.intro.erase(TajnyKlient.ADVANCE_USED)
	TajnyKlient.retire_checkpoint(g.wallet.intro, g.wallet.keep)
	g.tajny.saved = TajnyKlient.Saved.NONE if next == StoryArc.TAJNY_KEY else TajnyKlient.Saved.DONE
	g.tajny.active = next == StoryArc.TAJNY_KEY
	g.stories._clear_owed()
	g.stories._seen = StoryArc.recorded_count(g.wallet.intro, g.wallet.jobs)


## No caller comes by itself.
func _hush() -> void:
	for a: Activity in acts.list:
		for v: String in COUNTDOWNS:
			if v in a:
				a.set(v, NEVER)
	for i in g.rivals._cooldown.size():
		g.rivals._cooldown[i] = NEVER
	if g.rivals.state == Rivals.State.PROMPT:
		g.rivals.state = Rivals.State.CRUISE
		hud.hide_challenge()
	g.trend_job._call_rest = 0.0
	g.trend_job._kawa_rest = 0.0
	g.trend_job._deski_at = NEVER
	g.trend_job._dz_at = NEVER
	g.trend_job._kawa_at = NEVER
	g.stories._clear_owed()


## The message director's waits between calls are over: what still holds an offer is a gate, not a timer.
func _pacing_open() -> void:
	var m: RefCounted = hud.messages
	for v: String in ["_calm_since", "_done_at", "_card_at", "_call_at"]:
		m.set(v, -NEVER)
	m.declines = 0


## A run ended and a card closed this moment. That holds the calls that come by themselves, never a
## button the player presses.
func _pacing_shut() -> void:
	var m: RefCounted = hud.messages
	for v: String in ["_calm_since", "_done_at", "_card_at", "_call_at"]:
		m.set(v, m.clock)


## The free WORK cell checks the manual gate, so give its bounded search a fixed
## lane and deal at the city spawn. The test still goes through WORK to find and take it.
func _luber_fixture() -> void:
	var at := Vector2(-911.6, 278.6)
	_put(Transform3D(Basis(Vector3.UP, -2.787), Vector3(at.x, g.map.ground_height(at.x, at.y) + 0.05, at.y)))
	var rides: Node = g.rides
	rides._rng.seed = 20261113
	rides._base = 4242
	rides._offers = 0
	rides._deals_since_long_story = 0


## WORK's own gate gives the reason even while the automatic HUD gate is held shut.
func _luber_why(fare_found: bool) -> String:
	var rides: Node = g.rides
	var blocker := str(rides.start_blocker.call())
	return "ride blocker: %s, idle: %s, free: %s, fare found: %s" % [
			blocker if blocker != "" else "clear", rides.idle(), rides._free(), fare_found]


## The buttons of the starts that stand in the street, whose press opens the offer.
func _start_buttons() -> Array:
	var out := [ChairRace.PILL, Tapczan.PILL, BusTour.PILL, BoarRush.PILL]
	for a: Activity in acts.list:
		if a is ClosedRace:
			out.append(a.spot_pill)
	return out


## Everything that is not idle: a run, a ring, an offer, a friend's card, a rival's prompt, a door's button.
func _on() -> PackedStringArray:
	var out := PackedStringArray()
	for a: Activity in acts.list:
		if a.phase != Activity.Phase.IDLE:
			out.append("%s %s" % [a.tag, ["idle", "rings", "offers", "runs"][a.phase]])
	if g.stories.greeting >= 0:
		out.append("%s walks up" % g.stories.defs[g.stories.greeting]["id"])
	if g.rivals.state == Rivals.State.PROMPT:
		out.append("rival prompt")
	for p: String in ["boat"] + _start_buttons():
		if hud.pill_shown(p):
			out.append("%s button" % p)
	if out.is_empty() and hud.card_showing():
		out.append("a card of %s" % hud._card_owner)
	return out


## What holds the player now, for a failure's line.
func _why() -> String:
	return "on: %s; gate: %s; context %d, quest %s, chase %s, flying %s, inside %s, HUD %s, %s" % [", ".join(_on()), g._free_block(), hud.messages.context,
			hud.quest_on.call(), g.police.chasing(), g.flying, g.venues.inside_name(), hud.visible, g.car.global_position]


## Ends whatever is on and puts the car back.
func _clear() -> void:
	if g.police.chasing():
		g.police._end("shift")
	paused = false
	if hud.phone_open():
		hud.phone_hub.close()
	if g.garage.is_open():
		g.garage.close_card()
	if hud.card_showing() and not hud._card_owner is Activity:
		hud.press_card(_last_button())
	for a: Activity in acts.list:
		if a.phase == Activity.Phase.RING or a.phase == Activity.Phase.OFFER:
			a.card_pressed(1)
	var n := 0
	while acts.current() != null and n < PATIENCE:
		# The ✕, and then the way out a result card gives: its last button.
		if not acts.abort() and hud.card_is(acts.current()):
			hud.press_card(_last_button())
		await process_frame
		n += 1
	if acts.current() != null:
		_leave_room(acts.current())
	if g.stories.greeting >= 0:
		g.stories._withdraw("the check")
	g.stories._greeted.clear()
	g.quest_pin = {}
	g.rivals.first_decline(true)
	if g.flying:
		g._set_flying(false)
	_put(home)
	_hush()
	# A film outlived its run and kept the game stopped behind it (2026-12-31).
	if g._pause.held(PauseReasons.SCENE) and acts.current() == null:
		_fail("a run ended", "its film still holds the game's pause")
		g._pause.release(PauseReasons.SCENE)
	for i in SETTLE:
		await process_frame
		if _on().is_empty():
			return


func _startup_guards() -> void:
	var before := fails
	if g.trains == null or g.sfx == null or g.trains.sfx != g.sfx:
		_fail("boot", "the real game's trains must use its sound system")
	g._open_fotka()
	await _frames(2)
	if not g.fotka.is_open() or not g.rides.away:
		_fail("Fotka", "an open viewfinder must hold ride offers")
	g.fotka.close()
	await _frames(2)
	if g.rides.away:
		_fail("Fotka", "closing the viewfinder must release ride offers")
	if not g._teleport_refusal().is_empty():
		_fail("BENCH", "the fixture must be free before the chase")
	var still: Transform3D = g.car.global_transform
	g.police.phase = Main.Police.Phase.CHASE
	g._start_phone_bench()
	if g._phone_bench or g.car.global_transform != still:
		_fail("BENCH", "a police chase must block the bench before it moves the car")
	if g._phone_bench:
		g._end_phone_bench(false)
	g.police.phase = Main.Police.Phase.CALM
	if fails == before:
		print("offer_pairs: train sound wiring, Fotka ride gate and BENCH refusal passed")


func _last_button() -> int:
	return maxi(0, hud._card_buttons.get_child_count() - 1)


## A run inside a room has no ✕ of the HUD's: the room's own way out.
func _leave_room(a: Activity) -> void:
	if g.padel != null and a == g.trend_job:
		g.padel._on_cancel()
	else:
		a.finish("quit")


func _put(at: Transform3D) -> void:
	g.car.relocate(at)


func _put_at(at: Vector2) -> void:
	_put(Transform3D(home.basis, Vector3(at.x, g.map.ground_height(at.x, at.y) + 0.05, at.y)))


# --- the columns -------------------------------------------------------------------------------

## name -> {"due": what makes that caller come (called every frame while the check waits for it),
## "is": what then shows in `_on`, "next": the save's next chapter, "at": where the car stands}.
func _clocks() -> Dictionary:
	var out := {}
	for a: Activity in acts.list:
		if NO_CLOCK.has(a.tag):
			continue
		var chapter := StoryArc.TAJNY_KEY if a == g.tajny else ""
		for id: String in a.invites:
			if StoryArc.number(id) > 0:
				chapter = id
		out["%s's clock" % a.tag] = {"due": _due.bind(a), "is": a.tag, "next": chapter}
	for id: String in StoryArc.ids():
		if id != StoryArc.TAJNY_KEY:
			out["%s owed" % id] = {"due": _owe, "is": g.stories._chapter_activity(id).tag, "next": id, "owed": true}
	return out


func _due(a: Activity) -> void:
	a.force_hours = true
	for v: String in COUNTDOWNS:
		if v in a:
			a.set(v, 0.0)
	for v: String in ["auto", "force"]:
		if v in a and a != g.shisha:
			a.set(v, true)
	if a == g.rides:
		a._played = NEVER
	if a == g.trend_job:
		a._deski_at = 0.0
		a._call_rest = 0.0
		a._played = maxf(a._played, 1000.0)
	if a.tag == "mirek":
		g.wallet.keep.erase(g.garage.INVITE)
		g.wallet.keep.erase(g.garage.GIFT)
		g.wallet.tune.clear()
		g.garage.earn_gift()
	if a == g.tajny:
		a._due = 0.0


func _owe() -> void:
	g.stories._owed_in = 0.0
	g.stories._owed_left = 100.0


func _places() -> Dictionary:
	var out := {}
	for i in g.jobs._stands.size():
		if g.jobs.stand_open(i):
			out["kebab stand"] = {"is": "jobs", "at": _flat(g.jobs._stands[i]["ring"])}
			break
	if not g.jobs._stations.is_empty():
		out["jars"] = {"is": "jobs", "at": _flat(g.jobs._stations[0]["ring"])}
	for d: Dictionary in g.stories.defs:
		if (d["at"] as Vector2).is_finite():
			var id := str(d["id"])
			out["%s in person" % id] = {"is": id, "at": d["at"], "def": d, "next": id if StoryArc.number(id) > 0 else "",
					"due": func() -> void: g.stories._greeted.clear()}
	if g.jobs.roundup != null:  # parked: not in the game unless its flag is on
		g.jobs.roundup.force = true
		out["round-up depot"] = {"is": g.jobs.roundup.tag, "at": _flat(g.jobs.roundup.depots[0]["at"])}
	# A start circle asks by itself when the car drives in (start_circle.gd).
	out["pub door"] = _circle("tapczan", Tapczan.ring_point())
	out["chairs door"] = _circle("chairs", ChairRace.RING)
	for a: Activity in g.activities.list:
		if a is ClosedRace:  # the street race and what extends it: the rally stage (rally.gd)
			out["street start of " + a.tag] = _circle(a.tag, a._spots[0]["at"])
		elif a is BoarRush:
			out["boar trailer's circle"] = _circle(a.tag, a._start_at())
	out["tour bus stop"] = _circle("bus_tour", g.activities.list.filter(func(a: Activity) -> bool: return a is BusTour)[0].tours[0]["at"])
	out["shisha spot"] = {"is": "shisha", "at": _flat(g.shisha.spot), "due": func() -> void: g.shisha._spot_armed = true}
	out["rival ahead"] = {"is": "rival prompt", "due": _rival_near}
	# A button the player presses, so a food order on its way does not hold it (main.gd `_free_block`).
	out["TRACK on the DEV page"] = {"is": "closed_race", "pressed": true, "due": hud.settings_panel.changed.emit.bind("closed_race", 1)}
	out["DZIKI on the DEV page"] = {"is": "boar_rush", "pressed": true, "due": hud.settings_panel.changed.emit.bind("boar_rush", 1)}
	out["Puchar Wisły on the DEV page"] = {"is": "river", "pressed": true, "due": hud.settings_panel.river_race_requested.emit}
	out["KIBELKI on the DEV page"] = {"is": "toilets", "pressed": true, "due": hud.settings_panel.changed.emit.bind("toilets", 1)}
	out["NOCNA TRASA on the DEV page"] = {"is": "night", "pressed": true, "due": hud.settings_panel.changed.emit.bind("night_tour", 1)}
	return out


func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## The start circle at `at` of the activity `tag`. Its due: the car comes from the street and the circle was not turned
## down lately (this check puts the car straight into it, again and again).
func _circle(tag: String, at: Vector2) -> Dictionary:
	var starts: RefCounted = g._ctx.starts
	return {"is": tag, "at": at, "asks": true, "due": func() -> void:
		starts._places.erase(at)
		starts._place(at, Vector2.INF)}


## The circles of the street's starts are 8 m wide: a car that stands in one stands in no other.
func _circles_apart() -> void:
	var spots := {"pub door": Tapczan.ring_point(), "chairs door": ChairRace.RING}
	for a: Activity in g.activities.list:
		if a is ClosedRace:
			for s: Dictionary in a._spots:
				spots["%s %s" % [a.tag, s["id"]]] = s["at"]
		elif a is BusTour:
			for t: Dictionary in a.tours:
				spots["bus %s" % t["id"]] = t["at"]
		elif a is BoarRush:
			spots["boar round-up"] = a._start_at()
	for a: String in spots:
		for b: String in spots:
			var d := (spots[a] as Vector2).distance_to(spots[b])
			if a < b and d < 2.0 * StartCircle.R:
				_fail("%s, %s" % [a, b], "their start circles overlap: %.1f m apart" % d)
	# Its pin stays on the map up to the start, or a choice could not be taken back in front of the circle.
	for a: Activity in g.activities.list:
		for e: Dictionary in a.quest_entries() if a.has_method("quest_entries") else []:
			if (e["at"] as Vector2) in spots.values() and not str(e["group"]) in QuestLines.STARTS:
				_fail(str(e["id"]), "a start circle whose group is not in quest_lines.gd STARTS")


## A rival drives up beside the car.
func _rival_near() -> void:
	var r: Activity = g.rivals
	r._rest_t = 0.0
	if r._cooldown[0] <= 0.0:
		return
	var p := _flat(g.car.global_position)
	var hit: Array = g.graph.snap(p, 120.0, Vector2.ZERO, true)
	if hit.is_empty():
		return
	g.traffic.teleport(r._drivers[0], hit[0], hit[1], hit[2])
	r._cooldown[0] = 0.0


# --- nothing on: every column comes ------------------------------------------------------------

func _control() -> void:
	columns = _clocks().merged(_places())
	_circles_apart()
	for name: String in columns:
		var c: Dictionary = columns[name]
		_set_up(c)
		var n := 0
		while n < PATIENCE and _on().is_empty():
			_pacing_open()
			_make_due(c)
			await process_frame
			n += 1
		took[name] = n
		var seen := " + ".join(_on())
		if log_on:
			print("control %s: %s after %d frames %s" % [name, seen, n, "" if seen != "" else g._free_block()])
		if not seen.contains(c["is"]):
			_fail("nothing on, %s" % name, "%s did not come (%s) %s" % [c["is"], seen, _why()])
		await _clear()
		if not _on().is_empty():
			_fail(name, "cannot clear %s" % [_on()])


func _set_up(c: Dictionary) -> void:
	_career(c.get("next", ""))
	if c.has("owed"):
		g.stories._queue_owed(c["next"])
	if c.has("at"):
		_put_at(c["at"])


func _make_due(c: Dictionary) -> void:
	if c.has("due"):
		(c["due"] as Callable).call()


# --- the player's own buttons -------------------------------------------------------------------

## The words that turn a press down (dialogue.json `phone_hub`, main.gd `_on_quest_picked`).
func _refused() -> bool:
	for w: Array in [Rules.words("stale"), Rules.words("busy"), Rules.words("missed_expired"), REFUSED]:
		if hud.messages.has_request("toast:%s\n%s" % [w[0], w[1]]):
			return true
	return false


## Forget a refusal already read, so the next press has to say its own.
func _forget_refusals() -> void:
	for w: Array in [Rules.words("stale"), Rules.words("busy"), Rules.words("missed_expired"), REFUSED]:
		hud.messages.dismiss_toast(w[0], w[1])


## name -> {"row", "story" or "phone": what is pressed, "next": the save's next chapter}: every row QUESTS lists,
## every questline and chapter, and the phone's rows that start something.
func _buttons() -> Dictionary:
	var out := {}
	for id: String in ["call", "peacock"]:
		out["QUESTS %s" % id] = {"row": id}
	for d: Dictionary in g.stories.defs:
		if (d.get("call", Callable()) as Callable).is_valid():
			var id := str(d["id"])
			out["QUESTS %s" % id] = {"story": id, "next": id if StoryArc.number(id) > 0 else ""}
	for what: String in ["luber", "glodno", "story", "missed"]:
		out["phone %s" % what] = {"phone": what, "next": "chairs" if what == "story" else ""}
	return out


## The tap on button `b` as the screens show it now, invalid when it is not there or is off.
func _tap(b: Dictionary) -> Callable:
	if b.has("story"):
		return g._on_quest_picked.bind({"id": b["story"], "action": "story", "story": b["story"]})
	if b.has("row"):
		for e: Dictionary in g._quest_entries():
			if e.get("action", "") == b["row"]:
				return g._on_quest_picked.bind(e)
		return Callable()
	if b["phone"] == "missed":
		acts._answered(_tour(), "rang_out")
	g.phone.open()
	if not hud.phone_open():
		return Callable()
	var model: Dictionary = Rules.model(g.phone._suggestion)
	match b["phone"]:
		"luber", "glodno":
			g.phone._app("work")
			var card := hud.phone_hub.find_child("take_" + str(b["phone"]), true, false) as Button
			if card != null and not card.disabled:
				return _take.bind(b["phone"])
		"story":
			var story: Dictionary = model["story"]
			if str(story.get("action", "")) in ["call", "callback", "retry", "resume"]:
				return g.phone._next.bind("story", str(story["id"]))
		"missed":
			for m: Dictionary in model["missed"]:
				return g.phone._call_back.bind(m["tag"], m["story"])
	return Callable()


## Button `b` pressed while `before` is on. A questline's row can always be pressed, so it may be turned
## down with a word; a phone button that is on, or a row only listed when it can start, has to start.
## `free`: nothing is on, so every button is there and starts. `taken`: what is on (a run, a chase) stays, and nothing starts beside it.
func _press(where: String, b: Dictionary, free: bool, taken: bool) -> void:
	cells += 1
	var before := _on()
	var order: bool = acts.automatic_offers_held()
	var tap := _tap(b)
	var luber: bool = free and b.get("phone", "") == "luber"
	var why := _luber_why.bind(g.phone._offers.has("luber")) if luber else _why
	if tap.is_valid():
		_forget_refusals()
		tap.call()
		var said := _refused()
		await _frames(2)
		var now := _on()
		var came: bool = now != before or acts.automatic_offers_held() != order
		if now.size() > 1 or (taken and came):
			_fail(where, "%s became %s%s" % [before, now, " (%s)" % why.call() if luber else ""])
		elif not came and not said:
			_fail(where, "pressed, and nothing happens (%s)" % why.call())
		elif came and not taken and b.has("next") and not now.is_empty() and now[0].ends_with(" rings"):
			# The friend the player called is answered: the offer comes, or the run it leads to.
			hud.press_card(0)
			await _frames(3)
			if _on().size() != 1:
				_fail(where, "%s, answered, and it is gone (%s)" % [now, why.call()])
		elif not came and (free or not b.has("story")):
			_fail(where, "the button is on, and the answer is no (%s)" % why.call())
	elif free:
		_fail(where, "the button is not there or is off (%s)" % why.call())
	if hud.phone_open():
		hud.phone_hub.close()
	acts._inbox = []


## Every mission PLAY NOW can offer, at every point of the story, by its START on the real map.
func _play_now() -> void:
	var done := {}
	var flown := false
	var held := {}
	for next: String in [""] + Array(StoryArc.ids()):
		_career(next)
		var ids := _pool().map(func(o: Dictionary) -> String: return str(o["id"]))
		if log_on:
			print("PLAY NOW, next %s: %s" % [next, ", ".join(ids)])
		for id: String in ids:
			var key := id + (next if id.begins_with("arc_") and id.ends_with("_" + next) else "")
			if done.has(key) or (only != "" and not id.contains(only)):
				continue
			done[key] = true
			await _play_start(id, next, false)
			var kind := id.get_slice("_", 0)
			if not held.has(kind):  # one of each kind over Janusz, who drives up after the first order
				held[kind] = true
				await _play_start(id, next, false, true)
			if not flown and id.begins_with("story_"):
				flown = true
				await _play_start(id, next, true)


## START on a mission with a start circle: other offers wait on the way (taken_way.gd), and at the circle it begins. The
## maps' focus that comes with the wait hid the circle itself (2026-12-27).
func _taken_ways() -> void:
	var places := {}
	for next: String in ["", "padel"]:
		_career(next)
		var entries := _pool().map(func(o: Dictionary) -> Dictionary: return o["place"])
		for a: Activity in acts.list:
			entries.append_array(a.quest_entries() if a.has_method("quest_entries") else [])
		for e: Dictionary in entries:
			# A friend waits at the next chapter's start only.
			if str(e.get("group", "")) in QuestLines.STARTS and not places.has(e["group"]) and (e["group"] != "story" or str(e["id"]) == "start_" + next):
				places[e["group"]] = [e, next]
	for group: String in places:
		if only != "" and not group.contains(only):
			continue
		cells += 1
		var e: Dictionary = places[group][0]
		_career(places[group][1])
		_pacing_open()
		var at: Vector2 = e["at"]
		_put_at(at + Vector2(StartCircle.GONE + 40.0, 0.0))
		PlayStart.go(g, {"id": e["id"], "place": e})
		await _frames(MARGIN)
		if not acts.automatic_offers_held() or not hud.quest_on.call():
			_fail("the way to %s" % group, "other offers don't wait (%s)" % _why())
		_put_at(at + Vector2(StartCircle.R + 6.0, 0.0))
		await _frames(SETTLE)
		_put_at(at)
		var n := 0
		while _on().is_empty() and n < PATIENCE:
			await process_frame
			n += 1
		if _on().is_empty():
			_fail("the way to %s" % group, "at its circle nothing begins (%s)" % _why())
		elif group in QuestLines.FARE_STARTS and not hud.card_is(g.trend_job):
			_fail("the way to %s" % group, "the chosen roadside request did not open (%s)" % _why())
		elif not g.quest_pin.is_empty():
			_fail("the way to %s" % group, "it began and the pin stays (%s, %s)" % [", ".join(_on()), g.quest_pin])
		else:
			print("the way to %s: %s" % [group, ", ".join(_on())])
		await _clear()


## A given-up order's end card is still up: PLAY NOW waits for its OK, or its START would be refused.
func _play_end_card() -> void:
	cells += 1
	_career("")
	var fm: Control = hud.full_map
	for x: Dictionary in _pool():
		if str(x["id"]) == "job_kebab":
			g._open_full_map()
			fm._play_start(x)
			_put_at(x["at"])  # and the player has driven there
	var n := 0
	while not acts.job_on() and n < PATIENCE:
		await process_frame
		n += 1
	acts.abort()
	await process_frame
	g._open_full_map()
	if not hud.card_showing() or not acts.job_on():
		_fail("PLAY NOW over an end card", "no end card came (%s)" % _why())
	elif fm._play.open_up():
		_fail("PLAY NOW over an end card", "it offers a START that is refused: %s" % [g._teleport_refusal()])
	fm.close()
	await _clear()
	g._open_full_map()
	if not fm._play.open_up() and not fm._play.folded:
		_fail("PLAY NOW after an end card", "it did not come back (%s)" % _why())
	fm.close()


## The statistics hear "shown" once an opening, on the map's very first list and when the folded bar is opened, and
## before any START.
func _play_seen() -> void:
	cells += 1
	_career("")
	var stats: Node = g.play_stats
	var begun: bool = stats._begun
	var mode: int = stats.mode
	stats._begun = true
	stats.mode = stats.Mode.LOG
	stats.tracked.clear()
	hud.full_map.free()  # the game's very first map, joined to the statistics as it opens
	hud.full_map = null
	var shown := func() -> int:
		return stats.tracked.filter(func(e: Dictionary) -> bool: return e.event == "play_now" and e.props.how == "shown").size()
	g._open_full_map()
	var fm: Control = hud.full_map
	_expect_seen(shown.call(), 1, "opened with its posters")
	fm._play.fold(true)
	fm.close()
	stats.tracked.clear()
	g._open_full_map()
	_expect_seen(shown.call(), 0, "opened folded")
	for i in 2:
		fm._play.fold(false)
		await process_frame
		_expect_seen(shown.call(), 1, "its bar opened, time %d" % (i + 1))
		fm._play.fold(true)
	fm._play.fold(false)
	fm.close()
	stats._begun = begun
	stats.mode = mode


func _expect_seen(got: int, want: int, how: String) -> void:
	if got != want:
		_fail("PLAY NOW in the statistics", "%s: shown %d times, want %d" % [how, got, want])


## A street rival's challenge that nobody answered is up: START on another race still calls its rival into the ring.
func _play_past_prompt() -> void:
	cells += 1
	_career("")
	_pacing_shut()
	var race := {}
	for x: Dictionary in _pool():
		if str(x["id"]).begins_with("rival_"):
			race = x
	if race.is_empty():
		_fail("PLAY NOW over a street rival's prompt", "no race on offer (%s)" % _why())
		return
	g.rivals.rival = 0
	g.rivals.state = Rivals.State.PROMPT
	hud.full_map._play_start(race)
	if not _rival_waits():
		_fail("PLAY NOW over a street rival's prompt", "START does not show the way to the race (%s)" % _why())
	g.quest_pin = {}
	g.rivals.end_call_out()
	await _clear()


## The rival called out stands in the ring and the pin leads there.
func _rival_waits() -> bool:
	return g.rivals.called_out >= 0 and not g.rivals.racing() and str(g.quest_pin.get("id", "")) == "rival"


func _pool() -> Array[Dictionary]:
	g._open_full_map()
	var fm: Control = hud.full_map
	var out := PlayNow._pool(fm.tabs, fm.car)
	fm.close()
	return out


func _play_story_arrival() -> void:
	var def: Dictionary = g.stories.defs[g.stories.find("padel")]
	var at: Vector2 = def["at"]
	var away := at + Vector2(0, 50)
	for replaying: bool in [false, true]:
		cells += 1
		_career("" if replaying else "padel")
		_pacing_shut()
		g.stories.step()  # settle the previous run's greeting state while the car is still away
		var offer := {}
		for o: Dictionary in _pool():
			if o["id"] == "arc_padel":
				offer = o
		var where := "START replay on arrival" if replaying else "START after a decline"
		if offer.is_empty() or (offer["place"] as Dictionary).is_empty():
			_fail(where, "no Padel poster with a place")
			continue
		_put_at(at)
		g.stories.step()
		if replaying:
			if g.stories.talking():
				_fail(where, "the finished chapter greeted without START")
			await _clear()
			for cancel: bool in [true, false]:
				g._open_full_map()
				hud.full_map._play_start(offer)
				g._open_full_map()
				if cancel:
					hud.full_map._untrack()
				else:
					hud.full_map._pin(offer["place"])
				hud.full_map.close()
				_put_at(at)
				g.stories.step()
				if g.stories.talking():
					_fail(where, "the finished chapter greeted after its START pin was dropped or replaced")
				await _clear()
			_put_at(away)
		else:
			if not hud.card_is(g.stories):
				_fail(where, "no first greeting to decline (%s)" % _why())
				await _clear()
				continue
			hud.press_card(1)
		g._open_full_map()
		hud.full_map._play_start(offer)
		if replaying:
			_put_at(at)
		g._show_target()
		g.stories.step()
		if not hud.card_is(g.stories) or g.stories.defs[g.stories.greeting]["id"] != "padel":
			_fail(where, "Padel's friend did not greet (%s)" % _why())
		elif replaying:
			hud.press_card(0)
			if acts.current() != g.trend_job or not g.trend_job.replay_run:
				_fail(where, "accepting the greeting did not start a replay (%s)" % _why())
			else:
				print("offer_pairs: START on arrival starts the chosen replay")
		else:
			print("offer_pairs: START after a decline greets while the car is still there")
		await _clear()


## Aga and the staff-door circle share the same point. The chapter's poster gives the greeting even if the door looks first.
func _play_chairs_arrival() -> void:
	_career("chairs")
	var offer := {}
	for o: Dictionary in _pool():
		if o["id"] == "arc_chairs":
			offer = o
	var at: Vector2 = offer.get("at", Vector2.INF)
	cells += 1
	if at == Vector2.INF:
		_fail("START on the chair chapter", "no chapter poster with a place")
		return
	_put_at(at + Vector2(0.0, 55.0))
	g._open_full_map()
	hud.full_map._play_start(offer)
	_put_at(at)
	g.chairs._door_tick(1.0)
	g.stories.step()
	if _on() != PackedStringArray(["chairs walks up"]) or not g.quest_pin.is_empty():
		_fail("START on the chair chapter", "its friend did not use the pin alone (%s)" % _why())
	await _clear()


func _play_start(id: String, next: String, from_air: bool, janusz := false) -> void:
	cells += 1
	_career(next)
	_pacing_shut()  # what the player presses waits for no timer
	if from_air:
		g._take_off(30.0)
	var where := "PLAY NOW %s%s%s" % [id, " from the air" if from_air else "", " while Janusz drives up" if janusz else ""]
	if janusz and not g.rivals.call_first("Janusz z Paszatem", false):
		_fail(where, "he could not be sent (%s)" % _why())
	var o := {}
	for x: Dictionary in _pool():
		if str(x["id"]) == id:
			o = x
	if o.is_empty():
		_fail(where, "it is not on offer any more (%s)" % _why())
		return
	g._open_full_map()
	var stood: Vector3 = g.car.global_position
	hud.full_map._play_start(o)
	if hud.full_map_open():
		_fail(where, "the map stayed open (%s)" % _why())
		hud.full_map.close()
	# One with a place: the way there, and the car stays where it is (START once set it down among the pub's terrace
	# tables; F 2026-12-27). What begins at the place is the other columns' matter.
	if not (o["place"] as Dictionary).is_empty():
		if _flat(g.car.global_position).distance_to(_flat(stood)) > 1.0 or g.flying != from_air:
			_fail(where, "START moved the player instead of showing the way (%s to %s)" % [stood, g.car.global_position])
		elif str(g.quest_pin.get("id", "")) != str(o["place"]["id"]):
			_fail(where, "START shows no way to it (the pin: %s, %s)" % [g.quest_pin.get("id", "none"), _why()])
		elif g.rivals.first_waiting():
			_fail(where, "Janusz still holds the road")
		if id == "job_boar_rush" and not from_air:
			await _frames(2)
			var fm: Control = hud.full_map
			var ppm: float = fm.ppm
			fm.ppm = fm.pt  # zoom close enough to separate the pin from the road's endpoint
			var road: PackedVector2Array = fm._route_to(fm.to_screen(o["at"]))
			fm.ppm = ppm
			if hud.markers.target() != o["at"] or g.target_route.road_m <= 0.0 or road.is_empty():
				_fail(where, "the full map has no road route for the boar pin (%s)" % _why())
			else:
				print("offer_pairs: boar START publishes its mission pin and road route")
		g.quest_pin = {}
		await _clear()
		return
	if id.begins_with("rival_"):  # the way to the ring too: the race begins there, not under the car
		if not _rival_waits():
			_fail(where, "START shows no way to the race (%s)" % _why())
		elif not from_air and _flat(g.car.global_position).distance_to(_flat(stood)) > 1.0:
			_fail(where, "START moved the car instead of showing the way to the race")
		elif g.flying or g.rivals.first_waiting():
			_fail(where, "still in the air, or Janusz still holds the road")
		g.quest_pin = {}
		g.rivals.end_call_out()
		await _clear()
		return
	var n := 0
	while _on().is_empty() and n < PATIENCE:
		await process_frame
		n += 1
	var now := _on()
	if now.size() != 1:
		_fail(where, "started, and what came is %s (%s)" % [now, _why()])
	elif not now.is_empty() and now[0].ends_with(" rings") and str(o["ask"].get("action", "")) == "story":
		_fail(where, "START made the phone ring instead of opening the offer")
	elif from_air and g.flying:
		_fail(where, "still in the air")
	elif g.rivals.first_waiting():
		_fail(where, "Janusz still holds the road")
	elif log_on:
		print("  %s: %s after %d frames, %.0f m from its start" % [where, now, n,
				_flat(g.car.global_position).distance_to(o["at"]) if o["at"] != Vector2.INF else 0.0])
	await _clear()


func _tour() -> Activity:
	return g.dekalog_tour if acts.current() != g.dekalog_tour else g.kino_tour


## WORK's card `key` is tapped.
func _take(key: String) -> void:
	for i in SEARCHES:  # nobody near is an answer too: the player looks again
		if g.phone._offers.has(key):
			break
		g.phone._app("work")
	g.phone._taken(key)


# --- something on ------------------------------------------------------------------------------

## Each way in that came in the first row, once per activity and questline, is taken: its card, prompt
## or door is pressed until it runs, and every other column is tried on that run.
func _rows() -> void:
	var done := {}
	var ran := {}
	for name: String in columns:
		if only != "" and not name.contains(only):
			continue
		var a := await _enter(name)
		if a == null and g.garage.is_open() and g.garage.mode == "remote":
			for mirek: Activity in acts.list:  # his card opens the roof screen, there is no run
				if mirek.tag == "mirek":
					ran[mirek] = true
			await _clear()
			if g._free_block(true, true) != "" or not _on().is_empty() or not hud.visible:
				_fail(name, "the roof screen closed, and something still holds the next start: %s" % _why())
			continue
		if a == null:
			_fail(name, "its offer was taken and it does not run: %s" % _why())
			await _clear()
			continue
		ran[a] = true
		var key := "%s %s %s" % [a.tag, a.run_story, name if a == g.jobs else ""]
		if not done.has(key):
			done[key] = true
			var c := cells
			await _row(name, a)
			print("row %s: %s, %d cells%s" % [name, key, cells - c, "" if _in_the_car() else " (not in the car)"])
		await _clear()
		if g._free_block(true, true) != "" or not _on().is_empty() or not hud.visible:
			_fail(name, "over, and something still holds the next start: %s" % _why())
	for a: Activity in acts.list:
		if only == "" and not ran.has(a) and not NEVER_RUNS.has(a.tag):
			_fail(a.tag, "no column starts it, so its run was never tried")


## Every column against the run `a`.
func _row(row: String, a: Activity) -> void:
	for name: String in columns:
		var c: Dictionary = columns[name]
		if c["is"] == a.tag or a.invites.has(c["is"]) or (c.has("owed") and a.run_story == c["next"]):
			continue  # its own offer
		if c.has("at") and not _in_the_car():
			continue
		cells += 1
		var serial := a.run_serial
		var at: Transform3D = g.car.global_transform
		# A friend on foot comes to the car: driving it to each of them would load that part of the
		# city again for every pair. The first row meets them all where they really stand.
		var spot: Vector2 = c["def"]["at"] if c.has("def") else Vector2.INF
		if c.has("def"):
			c["def"]["at"] = _flat(at.origin)
			c = c.duplicate()
			c.erase("at")
		_set_up(c)
		for i in int(took[name]) + MARGIN:
			_pacing_open()
			_make_due(c)
			await process_frame
			if _broken(a, serial):
				break
		if spot != Vector2.INF:
			c["def"]["at"] = spot
		if _broken(a, serial):
			_fail("%s, %s" % [row, name], "now on: %s" % [", ".join(_on())])
			await _clear()
			_hush()
			a = await _enter(row)
			if a == null:
				_fail(row, "does not start a second time: %s" % _why())
				return
		elif c.has("at"):
			_put(at)
		_hush()
	if hud.visible and not hud.away:
		for name: String in buttons:
			await _press("%s, %s" % [row, name], buttons[name], false, true)


# --- between offers ----------------------------------------------------------------------------

## The moments when nothing runs yet and the player is not simply free. name -> {"enter": the column that
## comes and stays unanswered (or how it begins), "answer": its call is answered and its offer card is up,
## "keeps": nothing that comes by itself may take its place, "shut": no button starts anything either}.
func _moments() -> void:
	var moments := {
		"a friend rings": {"enter": "kino's clock", "keeps": true},
		"the next chapter rings": {"enter": "boat owed", "keeps": true},
		"the rescue line rings": {"enter": "rescue's clock", "keeps": true},
		"an answered call's offer": {"enter": "kino's clock", "answer": true, "keeps": true},
		"a friend at the car": {"enter": "vipkac_shop in person", "keeps": true},
		"a ride request": {"enter": "podwózka's clock"},
		"a food order": {"begin": _order, "is_on": func() -> bool: return acts.automatic_offers_held(), "keeps": true},
		"a police chase": {"begin": _chase, "is_on": func() -> bool: return g.police.chasing(), "keeps": true, "shut": true},
	}
	for name: String in moments:
		if only != "" and not name.contains(only):
			continue
		var c := cells
		await _moment(name, moments[name])
		print("moment %s: %d cells" % [name, cells - c])


func _order() -> void:
	g.phone.open()
	_take("glodno")


func _chase() -> void:
	g.police._test_chase(1)
	if not g.police.chasing():  # every patrol car is already out: the nearest one comes
		g.police._start_chase(1, null, "test")


func _moment(row: String, m: Dictionary) -> void:
	for name: String in columns:
		var c: Dictionary = columns[name]
		if m.has("enter") and columns[m["enter"]]["is"] == c["is"]:
			continue  # its own offer
		if row == "a food order" and c["is"] == "jobs":
			continue  # the order is picked up there
		cells += 1
		await _begin_moment(m)
		var before := _on()
		if not _moment_on(m, before):
			_fail(row, "does not begin: %s" % _why())
			return
		if c.has("def"):
			c["def"]["at"] = _flat(g.car.global_position)
		elif c.has("at"):
			_put_at(c["at"])
		if c.has("owed"):
			g.stories._queue_owed(c["next"])
		# A circle takes the car away from a friend who stands at another place: then it may ask.
		var by_itself: bool = c.has("asks") and row != "a friend at the car" or not c.has("at") and not c.has("pressed")
		for i in int(took[name]) + MARGIN:
			_pacing_open()
			_make_due(c)
			_hold_card()
			await process_frame
			var now := _on()
			# A circle's button for a car that stands there is the player's to press.
			var harmless: bool = c.has("asks") and before.is_empty() and now.size() == 1 and now[0] == "%s button" % c["is"]
			if now.size() > 1 or (now != before and not harmless and by_itself and m.has("keeps") and _moment_on(m, before)):
				_fail("%s, %s" % [row, name], "%s became %s" % [before, now])
				await _clear()
				break
		if c.has("def"):
			c["def"]["at"] = c["at"]
		await _clear()
	if row == "a police chase":
		# The dispatch key itself (main.gd `_primary`): not a button on a screen, so not in `buttons`.
		await _begin_moment(m)
		var before := _on()
		cells += 1
		for i in 2:
			g._primary()
			await _frames(2)
		if _on() != before:
			_fail("%s, M twice" % row, "%s became %s" % [before, _on()])
		await _clear()
	for name: String in buttons:
		await _begin_moment(m)
		if not m.has("enter") or StoryArc.number(columns[m["enter"]]["next"]) == 0:
			_career(buttons[name].get("next", ""))  # the player's story is not over in every moment
		await _press("%s, %s" % [row, name], buttons[name], false, m.has("shut"))
		await _clear()
		if not m.has("keeps") or not buttons[name].has("story") or not buttons[name].has("next") or m.has("enter"):
			continue
		await _begin_moment(m)  # and the same questline again by a player whose story is over
		await _press("%s, %s again" % [row, name], buttons[name], false, m.has("shut"))
		await _clear()


func _begin_moment(m: Dictionary) -> void:
	if m.has("begin"):
		_career("")
		(m["begin"] as Callable).call()
		await _frames(2)
		return
	var c: Dictionary = columns[m["enter"]]
	_set_up(c)
	for i in PATIENCE:
		_pacing_open()
		_make_due(c)
		await process_frame
		if not _on().is_empty():
			break
	if m.has("answer"):
		hud.press_card(0)
	_hush()


func _moment_on(m: Dictionary, before: PackedStringArray) -> bool:
	return bool((m["is_on"] as Callable).call()) if m.has("is_on") else before.size() == 1


## The card up now does not run out while the check looks.
func _hold_card() -> void:
	for a: Activity in acts.list:
		if a.phase == Activity.Phase.RING or a.phase == Activity.Phase.OFFER:
			a._t = 0.0
	g.stories._greet_t = 0.0


## The run is no longer the only thing on, or no longer the same run.
func _broken(a: Activity, serial: int) -> bool:
	return a.phase != Activity.Phase.RUN or a.run_serial != serial or _on().size() != 1


func _in_the_car() -> bool:
	return hud.visible and not g.flying and g.venues.inside_name() == "" and not (g.boat_race != null and g.boat_race.boating())


## The activity that runs once `name`'s offer is accepted (null: it never ran).
func _enter(name: String) -> Activity:
	var c: Dictionary = columns[name]
	_set_up(c)
	for i in PATIENCE:
		_pacing_open()
		if _on().is_empty():
			_make_due(c)
		await process_frame
		var a: Activity = acts.current()
		if a != null and a.phase == Activity.Phase.RUN:
			# A run that begins with a film is tried once the player has tapped it away: under the film the
			# game stands still and the HUD, with every button, is hidden (the cow's, 2026-12-26).
			if a.pixel_scenes != null and not a.pixel_scenes is PixelTalk:
				a.pixel_scenes._age = PixelScene.GRACE
				a.pixel_scenes.skip()
			return a
		if g.garage.is_open():
			return null
		if hud.card_showing():
			hud.press_card(0)
		elif g.rivals.state == Rivals.State.PROMPT:
			hud.challenge_pressed.emit()
		elif _start_buttons().any(hud.pill_shown):
			hud.press_pill()
	return null
