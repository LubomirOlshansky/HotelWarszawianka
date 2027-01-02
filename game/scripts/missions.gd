extends "res://scripts/activity.gd"
## Rescue missions. A call comes in for a person at a real place on the map: the
## roof of a named building, a named street, a park or square, a Vistula beach or
## sandbar. The player gets there, holds still next to them for a moment, then
## brings them to a real hospital before the clock runs out. Every place comes
## from the baked map data (landmarks, roads and pois in centrum.json). The person
## says a line when picked up, the crew another at the hospital (dialogue.gd), and
## a rescue pays złoty and respect (wallet.gd). Loop 2e: no card at the start: a call comes in
## during play (FIRST_CALL seconds in, then NEXT_CALL after each one ends or is put off) and
## rings in the call card like any friend's call (since the one offer slot, F 2026-12-10; before, it
## waited on the HUD's context button, WEZWANIE, until the player opened it).
##
## M1 (TD-1's last activity): an activity of the kit (activity.gd). Its stages (`State`, which
## police.gd reads by number) ride on the kit's phases: IDLE and CLOSED are IDLE (the countdown,
## `_idle_tick`), RINGING is RING (the pill: `pill_call`, `_show_ring`, no time limit), OFFER is
## OFFER (the call card), PICKUP, DROPOFF and RESULT are RUN (`_run_tick`, the result card). Its
## two cards are its own (`hud.own_card`); the result card waits for a press, the call card for the
## kit's `card_life`. The director (activities.gd) knows it: the arrow, the stop assist and the M and K
## keys find it there, and another activity's run holds its countdown or puts its call off (activity.gd
## `rescue_calls`) where each of them wrote `paused` and called `close()` before. 2026-11-15 (one
## activity at a time): M and the ZADANIA list ask the director's `free_now`, a run ends through the kit's
## `_end` (`_end_run`: TRY AGAIN, NEXT CALL, FREE ROAM) and the ✕ comes through the director.

## Loop 3g-2 (police.md 8.1): a call was accepted (police.gd ends a chase).
signal accepted

const Gamepad := preload("res://scripts/gamepad.gd")  # the pad's A in the call toast (2026-11-03)
const Messages := preload("res://scripts/messages.gd")
const Haptics := preload("res://scripts/haptics.gd")
const Lang := preload("res://scripts/lang.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
## Where the people wait and the hospitals (the second half of this script until TD-1's step M0).
const Places := preload("res://scripts/rescue_places.gd")

const HOLD_TIME := 1.5
const CAR_REACH := StopAssist.RING          # stop this close to the person...
const CAR_STOPPED := StopAssist.STOP_SPEED  # ...going no faster than this (m/s)
const HELI_REACH := 8.0      # hover or land this close...
const HELI_LOW := 4.0        # ...with the skids no higher above the person than this
const PICKUP_COLOUR := Color("#ffc23a")
const DROPOFF_COLOUR := Color("#56d68a")
## Colour-safe (access.gd): the drop-off turns blue, so pickup and drop-off differ in more than
## green against amber.
const DROPOFF_SAFE := Color("#4aa3ff")
const FAIL_COLOUR := Color("#e2574c")
## The ring in the call card (one offer slot, PR 2): who calls and what about, before the call's own card.
const CALLER := "Dyspozytor 112|Dispatch 112"

## Mission n is of kind ORDER[(n - 1) % 4] (rescue_places.gd `Kind`), so --mission=2 is always a roof.
const ORDER := [Places.Kind.STREET, Places.Kind.ROOF, Places.Kind.RIVER, Places.Kind.PARK]
const TITLES := ["STREET RESCUE", "ROOF RESCUE", "RIVER RESCUE", "PARK RESCUE"]
## Loop 2e: the cards, the status and the toasts in Polish, the English under it.
const TITLES_PL := ["RATUNEK NA ULICY", "RATUNEK NA DACHU", "RATUNEK NAD WISŁĄ", "RATUNEK W PARKU"]
enum State { IDLE, OFFER, CLOSED, PICKUP, DROPOFF, RESULT, RINGING }
## The kit's phase of each stage (the `state` setter keeps them in step).
const PHASE_OF := {State.IDLE: Phase.IDLE, State.CLOSED: Phase.IDLE, State.RINGING: Phase.RING, State.OFFER: Phase.OFFER,
		State.PICKUP: Phase.RUN, State.DROPOFF: Phase.RUN, State.RESULT: Phase.RUN}
## Loop 2e: seconds of play before the first call comes in, and between calls (first guesses;
## docs/DEMO.md 6.2 puts the first rescue at 4:00 in the scripted first ten minutes).
static var FIRST_CALL: float = Pacer.num("rescue", "first_call")
static var NEXT_CALL: float = Pacer.num("rescue", "next_call")
## The dispatcher tries again this long (s) after a friend's better mission took the turn (`better_first`).
const BETTER_WAIT := 5.0

var state := State.IDLE:
	set(s):
		state = s
		phase = PHASE_OF[s]
var number := 0
var total_score := 0
## Where the player is, kept by tick(); new calls come from places near it.
var player := Vector3.ZERO
## Set by the game: where the vehicle's cabin is (the kit's `wallet` and `dialogue` too).
var vehicle_anchor: Callable
## Who needs rescuing: first names only.
const NAMES := ["Ania", "Kuba", "Ola", "Tomek", "Zosia", "Bartek", "Magda", "Piotrek", "Ewa", "Marek"]
const KIDS := ["Staś", "Zuzia", "Antek", "Hania"]

## The places of each kind, the peacock's roof and the hospitals (rescue_places.gd), built in `setup`.
var places := Places.new()
## This session has rescued the peacock (rescue_places.gd `peacock`, once per session).
var _peacock_done := false
var _mission: Dictionary = {}
var _time_left := 0.0
var _limit := 0.0
var _hold := 0.0
var _pickup: Node3D
var wet := false
var _dropoff: Node3D
## Loop 2e: seconds until the next call comes in (counted only while nothing else runs).
var _call_in := -1.0
## Loop MW-6: Spacer (spacer.gd): no call comes in by itself, and a rescue runs without its clock.
var calls_off := false
## Loop 3h slice 4: the guided first 10 minutes (first10.gd) hold the first call until its beat
## (about 4:00, after the first race): the countdown stands still while this is on.
var held := false
## Code review 13 Dec (S1): the ZADANIA list's rescue rows are helicopter-only calls, so they wait for the
## Flight eligibility for the helicopter-only calls in QUESTS.
var heli_open: Callable = func() -> bool: return true
## G12: the calls that come in by themselves follow the vehicle (flying: heli-only places;
## driving: places the car reaches). Off for --mission and the checks, which ask for a kind.
var line_split := false
var _flying := false
## The vehicle's speed (m/s), kept by tick() for the run's frame.
var _speed := 0.0
## G12 part 2: the next call is a helicopter's (the ZADANIA list's "rescue call" row), once.
var _want_heli := false
## G12c: the next call is the peacock's (the ZADANIA list's "Pan Paw" row), once.
var _want_peacock := false
## How long the call card waits for a press (s): the kit's `card_life`, read before `setup` sets the
## pill's (INF) (2026-11-15: the card waited for ever before, and held everything while it did).
var _offer_life := 0.0


## Wires the rescue line from the game (activity.gd `install`; main.gd's `_build_world` until TD-4
## b12): the base gives it the HUD, the wallet, the map and the clock. Never off: every run has it.
## G12: the calls that come in by themselves follow the vehicle, except under --mission. The person's
## line hangs over the vehicle's cabin (`vehicle_anchor`), higher over the helicopter.
func install(ctx: GameCtx) -> bool:
	super(ctx)
	line_split = ctx.flags.start_mission == 0  # G12: calls follow the vehicle (quest_lines.gd)
	player = ctx.car.global_position
	var vehicle_now := ctx.vehicle
	vehicle_anchor = func() -> Vector3:
		var v: Array = vehicle_now.call()
		return (v[0] as Vector3) + Vector3(0, 4.0 if v[2] else 2.2, 0)
	return true


## Its setup takes frames (the places of each kind), so main.gd awaits `setup` itself right after the
## install, as before (`_install` does not wait).
func setup_in(_ctx: GameCtx) -> void:
	pass


## The places from `data` (the map's roads, landmarks and pois), the two beacons in `world`, the
## HUD's buttons. Not the kit's `setup(world)`: the line has no beacon of the kit's and no clock of
## its own; it is ticked by main.gd (`tick`) at its old place in the frame.
func setup(map_node: Node3D, data := {}, world: Node3D = null, hud_layer: CanvasLayer = null) -> void:
	map = map_node
	hud = hud_layer
	tag = "rescue"
	colour = PICKUP_COLOUR
	_offer_life = card_life  # the call card's, the kit's own (`offer`, `_show_ring`)
	pill_call = true
	flown = true  # either vehicle: the arrow shows in the air too, and main.gd's autopilot has its own drive
	set_process(false)
	places.map = map_node
	var t0 := Time.get_ticks_msec()
	places.collect_road_names(data["roads"])
	await LoadYield.tick("missions roads")
	await places.find_roofs(data.get("landmarks", []))
	await LoadYield.tick("missions roofs")
	places.find_peacock()
	await LoadYield.tick("missions peacock")
	places.find_streets(data["roads"])
	await LoadYield.tick("missions streets")
	places.find_pois(data.get("pois", []))
	await LoadYield.tick("missions pois")
	var by_kind: Dictionary = places.by_kind
	print("missions: %d roofs (peacock %s), %d streets, %d riverside, %d parks, %d hospitals in %d ms" % [
			by_kind[Places.Kind.ROOF].size(), str(places.peacock.get("short", "none")), by_kind[Places.Kind.STREET].size(),
			by_kind[Places.Kind.RIVER].size(), by_kind[Places.Kind.PARK].size(), places.hospitals.size(), Time.get_ticks_msec() - t0])
	# Sweep 2: the haptic engine is built now, while the city loads, not at the first call.
	var t1 := Time.get_ticks_usec()
	if warm_haptics():
		print("haptics: engine built and starting in %.1f ms (sweep 2)" % ((Time.get_ticks_usec() - t1) / 1000.0))
	await LoadYield.tick("missions haptics")

	_pickup = Beacon.new()
	world.add_child(_pickup)
	_pickup.setup(PICKUP_COLOUR, Color("#e8762e"))
	_pickup.pattern = Beacon.Pattern.DASHED  # colour-safe: someone waiting (beacon.gd)
	_dropoff = Beacon.new()
	world.add_child(_dropoff)
	# The plain green: the beacon tints it blue itself under colour-safe, also when the
	# setting changes mid-call (it was fixed at load before).
	_dropoff.setup(DROPOFF_COLOUR, Color("#f2efe8"))
	_dropoff.waving = false
	hud.pill_pressed.connect(func(): offer(number + 1))
	hud.abort_pressed.connect(abort)


# --- the flow -------------------------------------------------------------------

## Shows the call card for mission n.
func offer(n: int) -> void:
	if places.hospitals.is_empty() or _held():
		return
	_end_run()
	number = n
	_mission = _make(n)
	state = State.OFFER
	_t = 0.0
	card_life = _offer_life  # the kit's life for a call card (`_refused`)
	_pickup.visible = false
	_dropoff.visible = false
	hud.hide_status()
	hud.hide_pill()
	var limit := _limit_for(_mission)
	var where := _where(_mission["pos"])
	hud.show_card("WEZWANIE %d · %s" % [n, TITLES_PL[_mission["kind"]]],
			"%s\nOd ciebie: %s · Szpital: %s · czas %s" % [_mission["text_pl"], where[0], _mission["hospital"]["name"], _clock(limit)],
			PackedStringArray(OFFER_BUTTONS), PICKUP_COLOUR, false,
			"Call %d · %s" % [n, TITLES[_mission["kind"]].to_lower()],
			"%s About %s of you. Get them to the hospital in %s." % [_mission["gloss"], where[1], _clock(limit)])
	hud.own_card(self)
	if intent != "auto":
		offer_step("offer", "shown", intent if intent != "" else "world")


const COMPASS_PL := ["na północ", "na północny wschód", "na wschód", "na południowy wschód", "na południe", "na południowy zachód", "na zachód", "na północny zachód"]
const COMPASS_EN := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]


## Where `at` lies from the player: [Polish, English] such as "ok. 420 m na północ" / "420 m north"
## (map +x is east, -z is north). The card said only the street, so nobody knew which way to go.
func _where(at: Vector3) -> Array:
	var d := Vector2(at.x - player.x, at.z - player.z)
	var metres := int(round(d.length() / 10.0)) * 10
	var i := int(round(fposmod(rad_to_deg(atan2(d.x, -d.y)), 360.0) / 45.0)) % 8
	return ["ok. %d m %s" % [metres, COMPASS_PL[i]], "%d m %s" % [metres, COMPASS_EN[i]]]


## Offers mission n and accepts it at once (the --mission flag). With no n: the kit's start, the
## call taken (`accept`: the director hears it, then `_begin`).
func start(n := -1) -> void:
	if n < 0:
		super.start()
		return
	intent = "auto"
	offer(n)
	print("rescue call %d: %s" % [n, _mission.get("short", "?")])
	accept()


func accept() -> void:
	if _mission.is_empty():
		return
	var retry := state == State.RESULT
	_end_run()  # TRY AGAIN: the failed run ends before the same call starts again
	if retry:
		intent = "retry"
		offer_step("retry", "accepted", choice_source())
	start()


## The call taken (ACCEPT, TRY AGAIN, the guide, the flag): to the person, the clock from here.
func _begin() -> void:
	state = State.PICKUP
	_limit = _limit_for(_mission)
	_time_left = _limit
	_hold = 0.0
	hud.hide_card()
	_dropoff.visible = false
	_pickup.waving = true
	_pickup.recolour(target_colour())
	_pickup.place(_mission["pos"], HELI_REACH if _mission["heli"] else _reach())
	if _flying or _mission["heli"]:
		_run_tick(0.0)
	hud.toast("Jedziemy! " + ("Tylko helikopterem." if _mission["heli"] else "Autem albo helikopterem."),
			"Go! " + ("Take the helicopter." if _mission["heli"] else "Car or helicopter."))
	accepted.emit()


## Loop 3g-2 (police.md 8.1): seconds added to the rescue clock (the police escort's +10 s).
func add_time(seconds: float) -> void:
	if has_target():
		_time_left += seconds
		print("rescue clock +%.0f s (%s left)" % [seconds, _clock(_time_left)])


## Loop 3g-2, --escort: the person is aboard at once (a pickup's call goes straight to the drop-off).
func board() -> void:
	if state == State.PICKUP and not _mission["heli"]:
		_picked_up()


## Hides the card; the next call comes in NEXT_CALL seconds later (loop 2e: it was a RESCUE
## CALLS button waiting on screen).
func close() -> void:
	close_offer("displaced", "world")
	intent = ""
	_end_run()
	state = State.CLOSED
	_call_in = NEXT_CALL
	_pickup.visible = false
	_dropoff.visible = false
	hud.hide_card()
	hud.hide_status()
	hud.hide_pill()


## Loop 2e: the game starts with nothing on screen; the first call comes in `first` seconds
## later (FIRST_CALL by default, --call-in=S).
func quiet_start(first := -1.0) -> void:
	close()
	_call_in = first if first >= 0.0 else FIRST_CALL


## Loop 3h slice 4: the next call comes in `seconds` from now (first10.gd's rescue beat), unless
## one is on or ringing already. Returns true when the countdown was set.
func ring_in(seconds: float) -> bool:
	if state != State.CLOSED and state != State.IDLE:
		return false
	state = State.CLOSED
	_call_in = seconds
	return true


## G12 part 2: a rescue call may be asked for now (the ZADANIA list's row): no call on, ringing
## or counting down past the guide's hold, calls not switched off, and no other activity of the kit on
## (the director's `free_now`, 2026-11-15: the list offered the call during a tour).
func can_request() -> bool:
	if not bool(opening_settled.call()):
		return false
	if hud != null and hud.has_method("vehicle_available") and not bool(hud.vehicle_available(true)):
		return false
	if _chase_on():
		return false
	return (state == State.CLOSED or state == State.RINGING) and not calls_off and not held and not _held() \
			and not places.hospitals.is_empty() and bool(free_now.call()) and bool(heli_open.call())


## A chase takes every offer card down (activities.gd `chase_started`) and holds no kit slot, so
## neither the dispatch key nor QUESTS may put a rescue card up in one.
func _chase_on() -> bool:
	return hud != null and hud.has_method("context_now") and int(hud.context_now()) >= Messages.CHASE


## G12 part 2: the ZADANIA list's rescue row: a call only the helicopter reaches (a roof or a sandbar,
## Lines.kind_for / prefer as if flying) on the card now, ACCEPT / SKIP / LATER as any call.
func request_call(heli := true) -> void:
	if not can_request():
		return
	_want_heli = heli
	intent = "quests"
	offer(number + 1)
	_want_heli = false


## G12c: the peacock is still on its roof this session (the ZADANIA list offers its call).
func peacock_open() -> bool:
	return not places.peacock.is_empty() and not _peacock_done


## The roof is fixed once the city is loaded. The dot opens the existing SIDE JOBS request.
func peacock_map_mark() -> Dictionary:
	if not peacock_open() or not can_request():
		return {}
	var roof: Vector3 = places.peacock["pos"]
	var blurb := QuestBook.words("job_peacock_about")
	return {"layer": MapMarkers.Layer.STORY, "at": Vector2(roof.x, roof.z), "colour": Lines.HELI_COLOUR,
			"group": "story", "key": "peacock", "extra": {"id": "job_peacock", "name": Places.PEACOCK_NAME,
			"blurb": Lang.pick(str(blurb[0]), str(blurb[1]))}}


## G12c: the ZADANIA list's peacock row: Pan Paw's roof call on the card now, from anywhere on the
## map (not only within PEACOCK_REACH), ACCEPT / SKIP / LATER as any call.
func request_peacock() -> void:
	if not can_request() or not peacock_open():
		return
	_want_peacock = true
	intent = "quests"
	offer(number + 1)
	_want_peacock = false


## Loop 3h slice 4: the call on the card or under way can only be reached by the helicopter
## (first10.gd unlocks it then, even before the first rescue is done).
func call_needs_heli() -> bool:
	return (state == State.OFFER or state == State.PICKUP) and bool(_mission.get("heli", false))


## Loop 3h slice 4: the seconds until the next call (-1: none counting).
func call_in() -> float:
	return _call_in


# --- sweep 2: the first call's hitch --------------------------------------------------------
## The first rescue call's hitch (61 ms on the iPhone 11, 100-117 ms on the Pro Max) is its
## buzz, as far as the Mac can tell: there the call costs 0.3 ms of script, compiles no
## pipeline and its frame is an ordinary one, and the buzz is the only part that does
## anything different on the phone. On iOS the first Input.vibrate_handheld builds Core
## Haptics' engine (CHHapticEngine init, a synchronous handshake with the system's haptic
## server) and starts it inside that frame; the engine shuts itself down when idle, so a
## later buzz starts it again. The engine is built at load instead (behind the loading
## screen) and started without waiting (startWithCompletionHandler), and started again
## HAPTICS_LEAD seconds before each call rings. Every other buzz (bumps, jobs, races) finds
## the engine built too.
const HAPTICS_LEAD := 2.0


## Builds the haptic engine if it isn't yet and starts it without waiting (haptics.gd warm();
## the engine's singleton exists on iPhone builds only; elsewhere this does nothing). True when it ran.
static func warm_haptics() -> bool:
	return Haptics.warm()
# --- end sweep 2 ---------------------------------------------------------------------------


## Loop 2e: a call came in. Since the one offer slot (F 2026-12-10, PR 2): it rings in the call card
## like every friend's call, ODBIERZ / ODRZUĆ, for the kit's `card_life`; a call nobody answers goes to
## the phone's inbox (activities.gd) and the next comes in half the wait. It no longer waits on the
## context button: F landed the helicopter and found WEZWANIE there with no idea what it was.
func _ring() -> void:
	if places.hospitals.is_empty():
		return
	ring()


## The dispatcher's call (the kit's call card words; the phone's inbox keeps them for a call nobody answered).
func _call_card() -> Dictionary:
	return {"who": CALLER, "about": QuestBook.words("rescue_call")}  # dialogue.json quest_book


## The kit's ring, as the rescue line's: the dispatcher's call card (its buttons come here: `own_card`),
## the news ticker out, a buzz.
func _show_ring() -> void:
	state = State.RINGING
	card_life = _offer_life
	var c := _call_card()
	# The dispatcher's line (CallOrigin.LINE): its unanswered calls never count as a friend refused.
	hud.show_call(str(c["who"]), str(c["about"][0]), PICKUP_COLOUR, str(c["about"][1]), "",
			PackedStringArray(CALL_BUTTONS), CallOrigin.LINE)
	_own_card()
	hud.ticker_out()
	# Sweep 2: the buzz is timed so the phone's log shows the call's hitch is gone (it was
	# the haptic engine starting inside this frame: warm_haptics()).
	var t0 := Time.get_ticks_usec()
	Access.buzz(40, 0.5)
	print("rescue call ringing (buzz %.1f ms)" % ((Time.get_ticks_usec() - t0) / 1000.0))


## Keyboard: M answers the card's first button (the director asks, activities.gd `primary`). True
## while its card is up, held or not (the key goes no further, as before the kit).
func primary() -> bool:
	if not hud.card_is(self) or (state != State.OFFER and state != State.RESULT and state != State.RINGING):
		return false
	if not _held():
		hud.press_card(0)
	return true


## M with nothing else to take it (main.gd `_primary`, after the context button): the next call on
## the card now, a ringing one too; not while another activity of the kit is on (the director's
## `free_now`, as every other activity's call obeys; 2026-11-15: M offered a call during a tour).
func call_now() -> void:
	if bool(opening_settled.call()) and not _held() and not _chase_on() and (state == State.CLOSED or state == State.RINGING) and bool(free_now.call()):
		offer(number + 1)


## K / X skips a call or presses the result card's second button (FREE ROAM on success).
func secondary() -> bool:
	if not hud.card_is(self) or (state != State.OFFER and state != State.RESULT and state != State.RINGING):
		return false
	if not _held():
		hud.press_card(1)
	return true


## The line's cards are its own (`hud.own_card`): the HUD sends their buttons here.
func card_pressed(index: int) -> void:
	_on_card(index)


## The ✕ on the status line: the rescue is called off (the failure card).
func abort() -> void:
	if takes_abort():
		_finish("quit", ["Akcja odwołana.", "You called the rescue off."])


## The ✕ calls the rescue off while it sends the player somewhere (the director asks, activities.gd `abort`).
func takes_abort() -> bool:
	return has_target()


## Card buttons: an offer is the one answer BIORĘ / NIE TERAZ (ADR-0037: NIE TERAZ closes it, the next
## call comes on its own clock), a success NEXT CALL / FREE ROAM, a failure TRY AGAIN / NEXT CALL / FREE ROAM.
func _on_card(index: int) -> void:
	if state == State.RINGING or (state == State.OFFER and index != 0):
		close_offer("accepted" if index == 0 else "refused", choice_source())
	if state == State.RINGING:
		# The dispatcher's ring: ODBIERZ opens the call's own card, ODRZUĆ puts it off (a no).
		_hide_own_card()
		if index == 0:
			_call_said("taken")
			offer(number + 1)
		else:
			_call_said("declined")
			close()
		return
	if state == State.RESULT and end_how == "done":
		index += 1  # no TRY AGAIN button
	if state == State.OFFER:
		if index == 0:
			accept()
		else:
			close()
	elif state == State.RESULT:
		if index == 0:
			accept()  # the same call again, timed from here
		elif index == 1:
			offer(number + 1)
		else:
			close()


func has_target() -> bool:
	return state == State.PICKUP or state == State.DROPOFF


## The kit's `_end` clears its own beacon; the line has none of the kit's (its two go with its stages:
## `offer`, `close`, `_begin`).
func clear_target() -> void:
	pass


## The camera's look at a new target (main.gd `_new_target`).
func target_source() -> String:
	return "rescue"


## The minimap's star in place of a pin while the first minutes' guide runs, as before the kit.
func main_target(guide: bool) -> bool:
	return guide


func target_position() -> Vector3:
	return _mission["pos"] if state == State.PICKUP else _mission["hospital"]["pos"]


## Where the car should stop now (stop_assist.gd; Vector3.INF: nowhere, e.g. a helicopter-only
## pickup).
func stop_spot() -> Vector3:
	if not has_target() or (state == State.PICKUP and _mission["heli"]):
		return Vector3.INF
	return target_position()


func _dropoff_colour() -> Color:
	return DROPOFF_SAFE if Access.color_safe else DROPOFF_COLOUR


func target_colour() -> Color:
	if state == State.PICKUP:
		return Lines.HELI_COLOUR if bool(_mission.get("heli", false)) else PICKUP_COLOUR
	return _dropoff_colour()


## True while the person still waits somewhere only the helicopter reaches.
func needs_heli() -> bool:
	return state == State.PICKUP and _mission["heli"]


## Runs the clock and checks for pick-up and hand-over. `pos` is the vehicle
## (the bottom of the skids for the helicopter), `speed` its speed in m/s. main.gd calls it at the
## line's old place in its frame; it runs the kit's frame (`_idle_tick`, `_run_tick`).
func tick(dt: float, pos: Vector3, speed: float, flying: bool) -> void:
	player = pos
	var changed := flying != _flying
	_flying = flying
	_speed = speed
	if changed and has_target():
		if state == State.PICKUP:
			_pickup.place(_mission["pos"], HELI_REACH if _mission["heli"] else _reach())
		else:
			_dropoff.place(_mission["hospital"]["pos"], _reach())
	_process(dt)


## The target ring follows the reach of the vehicle that has to stop in it.
func _reach() -> float:
	return HELI_REACH if _flying else CAR_REACH


## The countdown to the next call (CLOSED), while nothing holds it.
func _idle_tick(dt: float) -> void:
	if state != State.CLOSED or _held() or _call_in < 0.0 or calls_off or held or bool(order_holds_offers.call()):
		return
	if not bool(auto_admitted.call()):
		return
	# Sweep 2: start the haptic engine a moment before the call (it stops itself when idle).
	if _call_in >= HAPTICS_LEAD and _call_in - dt < HAPTICS_LEAD:
		warm_haptics()
	_call_in -= dt
	if _call_in < 0.0:
		# The message director (hud-messages.md, F 2026-11-11): a rescue rings only when the
		# HUD's call gate says so (free roam, settled, spaced from any other call, past the quiet
		# time after a finish), and not straight again while another's call waits (TD-3's variety:
		# `_ring_turn`); till then it waits at zero (`call_waits`).
		# Codex review 2026-12-10 (finding 1): the call card is the one offer slot, so the
		# dispatcher waits while any card is up (a friend's greeting at a quest marker included),
		# as every other caller does through `free_now`; another's ringing call holds it in `my_turn`.
		if not _call_gate() or (hud.has_method("cards_up") and bool(hud.cards_up())):
			_call_in = 0.0
			_waited = _session
		elif bool(better_first.call()):
			_call_in = BETTER_WAIT
		elif not _ring_turn():
			_call_in = 0.0
		else:
			_ring()


## The run: the clock, the pick-up and the hand-over (nothing on the result card).
func _run_tick(dt: float) -> void:
	if not has_target():
		return
	var pos := player
	var speed := _speed
	var flying := _flying
	if not calls_off:
		_time_left -= dt
		hud.tick_clock(_time_left)
	if _time_left <= 0.0:
		_finish("timeout", ["Czas minął. Przejęła inna załoga.", "Out of time. Another crew took over."])
		return
	var target := target_position()
	var d := Vector2(pos.x - target.x, pos.z - target.z).length()
	var dy := pos.y - target.y
	var picking := state == State.PICKUP
	var ok := false
	var hint := ["", ""]
	if picking and _mission["heli"] and not flying:
		hint = ["Wybierz HELI", "Select HELI"]
	elif d > 40.0:
		hint = QuestBook.words("rescue_to_pickup" if picking else "rescue_to_hospital")
	elif flying:
		ok = d <= HELI_REACH and dy < HELI_LOW and dy > -1.0
		if dy <= -1.0:
			hint = QuestBook.words("flight_climb")
		elif dy >= HELI_LOW:
			hint = ["▼ Zejdź poniżej 4 m", "▼ Descend below 4 m"]
		elif d > HELI_REACH:
			hint = ["Leć nad krąg", "Move over the ring"]
	else:
		ok = not wet and d <= CAR_REACH and speed < CAR_STOPPED and absf(dy) < 2.5
		if d > CAR_REACH:
			hint = ["Stań w kręgu", "Stop inside the ring"]
		elif speed >= CAR_STOPPED:
			hint = ["Stań, żeby ich zabrać", "Stop to pick them up"] if picking else ["Stań, żeby ich przekazać", "Stop to hand them over"]
	if ok:
		_hold += dt
		hint = ["Nie ruszaj się… zabieramy", "Hold still… picking up"] if picking else ["Nie ruszaj się… przekazujemy", "Hold still… handing over"]
	else:
		_hold = 0.0
	if _hold >= HOLD_TIME:
		_hold = 0.0
		if picking:
			_picked_up()
		else:
			_finish("done")
		return
	var where: String = _mission["short_pl"] if picking else _mission["hospital"]["name"]
	var air: bool = flying or _mission["heli"]
	var facts := {"owner": get_instance_id(), "goal": Vector2(target.x, target.z), "action": hint,
			"nav_goal": target, "nav_source": nav_source(), "urgent": not air and d <= 40.0}
	if air:
		var title := QuestBook.words("flight_rescue_pickup" if picking else "flight_rescue_hospital")
		facts.merge({"address": Lang.pick(title[0], title[1]), "tip_row": true, "flight": true})
	hud.show_status(("ODBIÓR · " if picking else "DO SZPITALA · ") + where, _clock(_time_left), "%d m" % roundi(d),
			hint[0], _hold / HOLD_TIME, target_colour(), "", {}, hint[1], false, facts)


func _picked_up() -> void:
	state = State.DROPOFF
	_pickup.visible = false
	var h: Dictionary = _mission["hospital"]
	_dropoff.place(h["pos"], _reach())
	hud.toast("Zabrani! Teraz: " + h["name"], "Picked up! Now to " + h["name"])
	Access.buzz(60, 0.6)
	if dialogue != null and vehicle_anchor.is_valid():
		dialogue.say(vehicle_anchor, _mission["who"], "rescue_person", _tag(), 4.5, PICKUP_COLOUR, 0.0)


## Which rescue lines fit this call: "roof", "street", "river", "child" or "square".
func _tag() -> String:
	match int(_mission["kind"]):
		Places.Kind.ROOF:
			return "peacock" if _mission.get("peacock", false) else "roof"
		Places.Kind.RIVER:
			return "river"
		Places.Kind.PARK:
			return "child" if _mission["child"] else "square"
	return "street"


## `why`: [Polish, English] (a failure's reason).
func _finish(how: String, why: Array = []) -> void:
	end_how = how
	state = State.RESULT
	print("rescue %s: %s, %s left" % ["done" if how == "done" else "failed", _mission["short"], _clock(_time_left)])
	hud.hide_status()
	if how == "done":
		var route := _flat(_mission["pos"], _mission["hospital"]["pos"])
		if _mission.get("peacock", false):
			_peacock_done = true
		var score := 500 + int(_time_left) * 10 + int(route / 4.0)
		total_score += score
		var pay := roundi(score * 0.08)
		if wallet != null:
			pay_result(pay, 40, "rescue")
		# The patient stands with the hospital crew; the light goes out.
		var at: Vector3 = _mission["hospital"]["pos"]
		_dropoff.place(at, CAR_REACH + 2.0, false, true)
		_pickup.waving = false
		_pickup.place(at + Vector3(1.6, 0, 0.8), HELI_REACH, false, true)
		# Astra bug hunt 2026-12-07 E25: the HUD displays only the selected language.
		hud.show_card("URATOWANI", "Cali i zdrowi: %s.\nCzas %s z %s · punkty +%d (razem %d) · +%d zł" % [
				_mission["hospital"]["name"], _clock(_limit - _time_left), _clock(_limit), score, total_score, pay],
				PackedStringArray(["NEXT CALL", "FREE ROAM"]), _dropoff_colour(), false, "Rescued",
				"Safe and sound: %s.\nTime %s of %s · score +%d (%d total) · +%d zł" % [
						_mission["hospital"]["name"], _clock(_limit - _time_left), _clock(_limit), score, total_score, pay])
		hud.own_card(self)
		Access.buzz(120, 0.8)
		hud.cue("win")
		if dialogue != null:
			dialogue.say(_dropoff, "Ratownik", "rescue_done", "peacock" if _mission.get("peacock", false) else "", 5.0, _dropoff_colour(), 3.6)
	else:
		_pickup.visible = false
		_dropoff.visible = false
		# PT-96: the player's own ✕ is not "too late": only the clock running out is.
		var title: Array = ["AKCJA ODWOŁANA", "Called off"] if how == "quit" else ["ZA PÓŹNO", "Too late"]
		hud.show_card(title[0], "%s Punkty razem: %d." % [why[0], total_score],
				PackedStringArray(["TRY AGAIN", "NEXT CALL", "FREE ROAM"]), FAIL_COLOUR, false, title[1],
				"%s Score total %d." % [why[1], total_score])
		hud.own_card(self)
		hud.cue("fail")


## The call for mission n: a place of its kind a short trip from the player
## (a seeded pick, so the same start gives the same call), and a hospital.
func _make(n: int) -> Dictionary:
	var kind: int = ORDER[(n - 1) % ORDER.size()]
	var fly := _flying or _want_heli
	if line_split or _want_heli:
		kind = Lines.kind_for(kind, fly)
	if (_want_peacock and peacock_open()) or (kind == Places.Kind.ROOF and peacock_open() \
			and _flat(player, places.peacock["pos"]) <= Places.PEACOCK_REACH):
		var pm: Dictionary = places.peacock.duplicate()
		pm["hospital"] = places.hospital_for(places.peacock)
		pm["who"] = Places.PEACOCK_NAME
		return pm
	var list: Array = places.by_kind[kind]
	if list.is_empty():
		list = places.by_kind[Places.Kind.STREET]
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 17
	if line_split or _want_heli:
		list = Lines.prefer(list, fly)
	var by_distance := list.duplicate()
	by_distance.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _flat(player, a["pos"]) < _flat(player, b["pos"]))
	var near := by_distance.filter(func(p: Dictionary) -> bool: return _flat(player, p["pos"]) >= 150.0 and _flat(player, p["pos"]) <= 1100.0)
	if near.size() < 3:
		# Nothing much in reach (the river from the west end): one of the three nearest.
		near = by_distance.filter(func(p: Dictionary) -> bool: return _flat(player, p["pos"]) >= 60.0).slice(0, 3)
	if near.is_empty():
		near = by_distance
	var place: Dictionary = near[rng.randi() % near.size()]
	var m := place.duplicate()
	m["hospital"] = places.hospital_for(place)
	m["who"] = KIDS[rng.randi() % KIDS.size()] if place["child"] else NAMES[rng.randi() % NAMES.size()]
	return m


## A fair time: the straight-line trip at a city pace, the climb to a roof, and slack.
func _limit_for(m: Dictionary) -> float:
	var route := _flat(player, m["pos"]) + _flat(m["pos"], m["hospital"]["pos"])
	var pos: Vector3 = m["pos"]
	var climb := maxf(0.0, pos.y - map.ground_height(pos.x, pos.z)) / 5.0
	var t := 35.0 + route / (17.0 if m["heli"] else 9.5) + climb
	return ceilf(t / 5.0) * 5.0


# --- the director and the guide (M1) ------------------------------------------------

## The run (under way or its result card) is over: it ends through the kit's `_end`, as every
## activity's does, so the director hears it (`on_end`) before what comes next (the next call's card,
## FREE ROAM, TRY AGAIN's new run). 2026-11-15: the line left its run without an end, and TRY AGAIN
## started a second over the first. Nothing when no run is on.
func _end_run() -> void:
	if phase == Phase.RUN:
		_end(0.0)


## The call card went unanswered for the kit's `card_life` (activity.gd `_process`; the card is down):
## put off as LATER does, the next call in half the wait, as the kit's other calls nobody answered.
func _refused(timed_out: bool) -> void:
	if timed_out and (state == State.OFFER or state == State.RINGING):
		close()
		_call_in = NEXT_CALL * 0.5

## Another activity's run (`calls_held`, its `rescue_calls`), or one of main.gd's own holds through the
## director (the phone bench's minute, a boat ride: `hold_calls`). While held the countdown stands still
## and nothing opens a call.
func _held() -> bool:
	return lesson_hold or bool(calls_held.call())


## The guided first minute runs (first10.gd `_to_phase`, Autopilot 14 Dec C06: "Dispatch 112" rang at
## 600 s into a parked lesson, when Kebabulo's opening hold ran out): the countdown stands still.
var lesson_hold := false


## A job's or a race's run starts or ends, or a boat ride (the director: their `rescue_calls` RESTART):
## the call is put off (the pill, the card and the status line down), the next NEXT_CALL away, as each
## did by name.
func calls_put_off() -> void:
	close()


## The questline friend walked up (main.gd): a call still ringing is put off.
func put_off() -> void:
	set_aside()


## A competing action puts dispatch back on its usual call clock.
func set_aside() -> void:
	if state != State.RINGING:
		return
	_interrupt_ring()
	_call_said("displaced")
	close()


## The dispatcher's offer keeps its state and call clock in sync when displaced.
func withdraw() -> void:
	if state == State.OFFER:
		close()
		_call_in = NEXT_CALL * 0.5


## The guide's questions (first10.gd): the pill is up; the result card is up.
func ringing() -> bool:
	return state == State.RINGING


func result_up() -> bool:
	return state == State.RESULT


## The guide's replay takes the ringing call: the next call's card, accepted at once.
func answer() -> void:
	close_offer("accepted", "auto")
	intent = "auto"
	offer(number + 1)
	accept()


# --- helpers --------------------------------------------------------------------

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _clock(seconds: float) -> String:
	var s := maxi(0, ceili(seconds))
	return "%d:%02d" % [s / 60, s % 60]
