extends SceneTree
## The two quest lines (quest_lines.gd, G12): car quests hide while flying, heli-only quests always
## show; a flying player's calls turn into roof calls and a driver's roof calls into park calls
## (the street and river kinds stay); `prefer` never returns an empty list; a heli-only rescue
## takes the HELI colour and a rescue the car reaches the amber pickup; the ride start button's
## reach is wider than the stop ring (G10). G12 part 2, the ZADANIA lists: each tab lists only its
## line, requests first, then places nearest first, one per group (three cassettes), at most
## MAX_ROWS; the distance text and compass point; the pin is reached within PIN_REACH. G12c: the
## quest under way leads its tab. G12b: the pad's D-pad pick (`pad_move`) wraps round. First hour
## step 4, the one map list (`sections`): the sections in order, only Now while something runs,
## First steps cut to STEPS_SHOWN (places nearest first, then requests, then words), Around town
## one per kind with the requests first and no rivals, Friends only once opened, the final in
## Rivals. Prints `check_quest_lines: OK`, exits 1 on a problem.
##   godot --headless --path game --script res://tools/check_quest_lines.gd

const Lines := preload("res://scripts/quest_lines.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const Missions := preload("res://scripts/missions.gd")
const Rides := preload("res://scripts/rides.gd")
const StopAssist := preload("res://scripts/stop_assist.gd")
const Main := preload("res://scripts/main.gd")
const Jobs := preload("res://scripts/jobs.gd")
const TakenWay := preload("res://scripts/taken_way.gd")
const Fakes := preload("res://tools/fakes.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const CourierRace := preload("res://scripts/courier_race.gd")


class OrderHud extends Fakes.Hud:
	var messages := Main.Messages.new()
	var quest_focus := false

	var arrow := false
	var arrow_metres := -1

	func set_target(_at: Vector2, _label: String, _colour: Color, show_arrow: bool, metres := -1) -> void:
		arrow = show_arrow
		arrow_metres = metres


class OrderCar extends CharacterBody3D:
	var vel := Vector3.ZERO


## Use a fixed customer so the check exercises the pull-in and order card without loading the city.
class OrderJobs extends Jobs:
	var fail := false
	func _make_kebab_order(i: int, _n: int, _first := false) -> Dictionary:
		if fail:
			return {}
		return {"stand": i, "road": 800.0, "name": "Door", "customer": "Customer", "across": false,
				"ring": Vector3(800, 0, 0), "reached": false, "edge": -1, "finish": -1, "s": 0.0}

class Waiting extends Main.Activity:
	var waits := false
	func awaits_player() -> bool:
		return waits
	func let_go() -> void:
		waits = false


var _problems := 0


func _expect(what: String, ok: bool) -> void:
	if not ok:
		_problems += 1
		print("check_quest_lines: %s" % what)


func _initialize() -> void:
	_expect("car quests show while driving", Lines.shows(Lines.Line.CAR, false))
	_expect("car quests hide while flying", not Lines.shows(Lines.Line.CAR, true))
	_expect("heli quests show while flying", Lines.shows(Lines.Line.HELI, true))
	_expect("a taken heli quest still shows to a driver", Lines.shows(Lines.Line.HELI, false))
	_expect("heli-only mission is HELI", Lines.of_mission({"heli": true}) == Lines.Line.HELI)
	_expect("a car-reachable mission is CAR", Lines.of_mission({"heli": false}) == Lines.Line.CAR)
	for k in 4:
		var fly := Lines.kind_for(k, true)
		var drive := Lines.kind_for(k, false)
		_expect("flying never gets street or park (kind %d -> %d)" % [k, fly], fly == 1 or fly == 2)
		_expect("driving never gets a roof (kind %d -> %d)" % [k, drive], drive != 1)
	var a := {"heli": true}
	var b := {"heli": false}
	_expect("flying prefers heli places", Lines.prefer([a, b], true) == [a])
	_expect("driving prefers car places", Lines.prefer([a, b], false) == [b])
	_expect("an empty preferred half falls back to the list", Lines.prefer([a], false) == [a])
	_expect("heli colour differs from the pickup and the ride", Lines.HELI_COLOUR != Missions.PICKUP_COLOUR \
			and Lines.HELI_COLOUR != Rides.COLOUR)
	_expect("START RIDE reaches beyond the stop ring", Rides.START_REACH > StopAssist.RING)
	_lists()
	_sections()
	_order_arrival.call_deferred()


## A GŁODNO route and its hold last until the selected stand actually opens the card, or time runs out.
func _order_arrival() -> void:
	var main := Main.new()
	var rig := Node3D.new()
	root.add_child(rig)
	var car := OrderCar.new()
	main.car = car
	main.heli = Node3D.new()
	main.cam = Camera3D.new()
	main.cam.position.z = 20.0
	main.view = SubViewportContainer.new()
	main.map = Fakes.FlatMap.new()
	var hud := OrderHud.new()
	main.hud = hud
	var jobs := OrderJobs.new()
	jobs.car = car
	jobs.hud = hud
	jobs.dialogue = Fakes.Dialogue.new()
	jobs.courier = CourierRace.new()
	jobs._route = RouteLine.new(null)
	jobs.is_job = true
	jobs.cards_hold = false
	jobs._beacon = Jobs.Beacon.new()
	rig.add_child(jobs._beacon)
	jobs._beacon.setup(jobs.colour, jobs.dark)
	main.jobs = jobs
	main.activities.add(jobs)
	jobs.chosen_pin = func() -> Dictionary: return main.quest_pin
	jobs.pickup_failed.connect(main._on_quest_picked.bind({}))
	var stand := Vector3.ZERO
	var kiosk := Node3D.new()
	var marker := Node3D.new()
	jobs._stands.append({"open": true, "ring": stand, "at": stand, "cool": false, "node": kiosk,
			"marker": marker, "name": "", "tag": "", "zag": ""})
	for node: Node in [car, main.heli, main.cam, main.view, main.map, hud, jobs.dialogue, kiosk, marker]:
		rig.add_child(node)
	jobs.add_child(jobs.courier)
	var order := Lines.entry("kebab_0_0", "kebab", Lines.Line.CAR, "Kebab", "Kebab", Vector2.ZERO, Color.ORANGE)
	order["order"] = true
	order["stand"] = 0
	main.quest_pin = order
	main.heli.position = Vector3(20, 5, 0)
	main.flying = true
	main._show_target()
	_expect("pickup arrow and line agree in flight", hud.arrow and hud.arrow_metres == 20
			and hud.hint_en == Jobs.PhoneRules.words("pickup_air")[1] and hud.distance == "20 m")
	main.quest_pin = Lines.entry("other", "garage", Lines.Line.CAR, "M", "M", Vector2.ONE, Color.RED)
	_expect("replacement clears pickup only", hud.status_title == "" and not main.activities.abort())
	main.quest_pin = order
	main.flying = false
	main._show_target()
	_expect("confirmed drop clears the hold", main.activities.abort() and main.quest_pin.is_empty() and hud.status_title == ""
			and jobs.idle() and not jobs.first_gone and jobs.pinned == -1 and not main.activities.automatic_offers_held())
	_expect("cancelling inside the ring cannot reopen a job", jobs._stands[0].cool)
	jobs._stands[0].cool = false
	main.quest_pin = order
	car.position = Vector3(20, 0, 0)
	jobs._look_for_work()
	main._show_target()
	_expect("landing keeps the pickup arrow, route and hold", hud.arrow and hud.markers.target() == Vector2.ZERO and main.tracking.order_on(main.quest_pin))
	var now := main._quest_now()
	_expect("QUESTS names the held counter and offers QUIT", now.order and now.at == order.at and now.en.contains(order.en)
			and main._quest_quit_name() == Jobs.PhoneRules.words("pickup_title"))
	var aborts := [0]
	hud.abort_pressed.connect(func() -> void: aborts[0] += 1)
	main._quit_quest()
	_expect("one confirmed pickup quit cannot also abort a run", main.quest_pin.is_empty() and aborts[0] == 0 and hud.status_title == "")
	jobs._stands[0].cool = false
	main.quest_pin = order
	car.position = Vector3(5, 0, 0)
	car.vel = Vector3(20, 0, 0)
	jobs._look_for_work()
	main._show_target()
	_expect("driving past the stand at speed keeps the GŁODNO route and hold",
			hud.markers.target() == Vector2.ZERO and main.tracking.order_on(main.quest_pin) and not hud.card_showing())
	main.quest_pin = order
	car.vel = Vector3.ZERO
	jobs.fail = true
	jobs._look_for_work()
	_expect("no customer releases reservation", main.quest_pin.is_empty() and hud.status_title.is_empty())
	jobs.fail = false
	jobs._stands[0].cool = false
	main.quest_pin = order
	# While A is reserved the other counters neither glow nor take the car (F 2026-12-27).
	var second := jobs._stands[0].duplicate()
	second.marker = Node3D.new()
	rig.add_child(second.marker)
	second.ring = Vector3(100, 0, 0)
	second.at = second.ring
	jobs._stands.append(second)
	jobs._shown_for = {}  # shown before this one was built
	car.position = second.ring
	jobs._look_for_work()
	_expect("with an order taken another counter is dark and starts nothing", jobs.idle() and not hud.card_showing()
			and marker.visible and not second.marker.visible)
	# On the way to a start the player asked for (a rival's ring) no counter works at all, until the ✕.
	var rival := Waiting.new()
	rig.add_child(rival)
	rival.waits = true
	main.activities.add(rival)
	main.quest_pin = {}
	jobs._look_for_work()
	_expect("on the way to a rival's ring the counters are dark and start nothing", jobs.idle() and not hud.card_showing()
			and not marker.visible and not second.marker.visible)
	_expect("the ✕ lets the waiting one go", main.activities.abort() and not rival.waits)
	# START on the map: the way to a taken place, named with its metres and ✕ (F 2026-12-27: they want to drive there).
	var way := TakenWay.new()
	rig.add_child(way)
	way.hud = hud
	way.vehicle = func() -> Array: return [car.global_position, 0.0, main.flying, 0.0]
	main.activities.add(way)
	var pub := Lines.entry("pub", "crawl", Lines.Line.CAR, "Beer pong", "Beer pong", Vector2(400, 0), Color.GREEN)
	main.quest_pin = pub
	_expect("a place only shown on the map holds nothing", not main.activities.automatic_offers_held() and main._quest_quit_name().is_empty())
	pub["taken"] = true
	main.quest_pin = pub
	jobs._look_for_work()
	main._show_target()
	_expect("on the way to a taken place the counters are dark and start nothing", jobs.idle() and not hud.card_showing()
			and not marker.visible and not second.marker.visible and main.activities.automatic_offers_held())
	_expect("its line has the name and the metres (%s, %s)" % [hud.status_title, hud.distance], hud.status_title.contains("Beer pong")
			and hud.distance == "300 m" and main._quest_quit_name() == ["Beer pong", "Beer pong"])
	main.flying = true
	_expect("in the air it waits without holding anything", not main.activities.automatic_offers_held())
	main.flying = false
	main._quit_quest()
	_expect("its ✕ takes the pin and the line away", main.quest_pin.is_empty() and hud.status_title == ""
			and not main.activities.automatic_offers_held())
	main.quest_pin = pub
	car.position = Vector3(360, 0, 0)
	main._show_target()
	way._tick(0.1)
	_expect("40 m out the reservation still shows its status and holds offers", main.quest_pin == pub
			and main.activities.automatic_offers_held() and hud.status_title.contains("Beer pong")
			and main._quest_quit_name() == ["Beer pong", "Beer pong"])
	_expect("40 m out the cancel button clears the reservation", main.activities.abort()
			and main.quest_pin.is_empty() and hud.status_title.is_empty())
	car.position = Vector3(390, 0, 0)
	pub["group"] = "garage"  # a place with no arrival action: the pin goes near it
	main.quest_pin = pub
	main._show_target()
	_expect("arriving ends the hold, so the place can start", main.quest_pin.is_empty() and not main.activities.automatic_offers_held())
	_expect("no call comes up over the place just reached", hud.messages.quiet())
	car.position = second.ring
	var counter := Lines.entry("k", "kebab", Lines.Line.CAR, "Kebab", "Kebab", Vector2(second.ring.x, second.ring.z), Color.ORANGE)
	counter["taken"] = true
	second.cool = true
	main.quest_pin = counter
	jobs._look_for_work()
	_expect("a taken counter alone is lit on the way", second.marker.visible and not marker.visible)
	main.quest_pin = {}
	second.cool = false
	jobs._look_for_work()
	_expect("in free drive the counter works again", hud.card_is(jobs) and jobs.stage == Jobs.Stage.ORDER)
	jobs._abandon("test")
	jobs._close_result()
	rival.waits = false
	second.cool = false
	jobs._stands[0].cool = false
	main.quest_pin = order
	# B taken before A was reserved: quit B from QUESTS while parked at A.
	jobs._begin_kebab(1, 0)
	main._show_target()
	hud.press(0)
	_expect("B is underway and A remains reserved", jobs.stage == Jobs.Stage.DELIVER and main.quest_pin == order)
	car.position = stand
	var before := hud.toasts_en.size()
	main._quit_quest()
	_expect("successful QUIT shows the dropped result without a refusal", jobs.stage == Jobs.Stage.RESULT
			and hud.card_is(jobs) and hud.toasts_en.size() == before and main.quest_pin == order)
	main._quit_quest()
	_expect("QUIT on a result is blocked", hud.toasts_en.back() == Main.QuestBook.words("quit_blocked")[1]
			and hud.card_is(jobs) and main.quest_pin == order)
	hud.press(0)
	main._show_target()
	_expect("A still has a stop hint after closing B", hud.hint_en == Jobs.PhoneRules.words("pickup_enter")[1])
	jobs._look_for_work()
	main._show_target()
	_expect("A opens without driving away and releases the route and hold",
			hud.card_is(jobs) and hud.status_title.is_empty() and main.quest_pin.is_empty() and not main.tracking.order_on(main.quest_pin))
	var other := order.duplicate()
	other["at"] = Vector2(100, 0)
	main.quest_pin = other
	main._show_target()
	_expect("a different stand's card leaves the selected order alone", main.quest_pin == other)
	_expect("an unrelated run owns abort", not main._drop_food_pickup() and main.quest_pin == other)
	main.tracking._order_ms -= int((Lines.ORDER_HOLD + 1.0) * 1000.0)
	car.position = Vector3(50, 0, 0)
	main._show_target()
	_expect("expiry releases and notifies once", main.quest_pin.is_empty() and hud.toasts_en.count("Order expired") == 1)
	# A start the player chose: its pin waits in front of the circle, can be taken off, and goes with the start.
	var starts: RefCounted = main._ctx.starts
	main._wire_activity_start_gates()
	var rally := Lines.entry("rally", "rally", Lines.Line.CAR, "R", "R", Vector2(35, 0), Color.RED)
	main.quest_pin = rally
	main._show_target()
	_expect("15 m short of its circle a chosen start is still on the map", main.quest_pin == rally and starts.chosen(Vector2(35, 0)))
	main._on_quest_picked({})
	_expect("STOP TRACKING there takes the choice back", main.quest_pin.is_empty() and not starts.chosen(Vector2(35, 0)))
	main.quest_pin = rally
	starts.rest(Vector2(35, 0))
	_expect("the start takes its pin off", main.quest_pin.is_empty())
	jobs.free()
	rig.free()
	main.free()
	if _problems == 0:
		print("check_quest_lines: OK")
		quit(0)
	else:
		quit(1)


## F's playtest 2026-12-10: a car place the player picked (the phone's GŁODNO order, taken in the
## helicopter) shows its arrow and target in the air too, is not "reached" by flying over it (the pin
## was gone after the landing: no route, no arrow), and a taken order holds the other offers (a race
## offer came up on the way) for ORDER_HOLD s at most. main.gd must use these rules where it draws
## the pin (`_show_target`), gives the director its offer hold (`Activities.new`) and sets the maps' focus (`quest_on`).
func _taken_pin(e: Array) -> void:
	var stand: Dictionary = e[1]
	var over := Vector2(0, -300)
	_expect("a picked car place shows while flying", Lines.pin_shows(stand, true) and Lines.pin_shows(stand, false))
	_expect("a request or no pin shows no target", not Lines.pin_shows(e[3], false) and not Lines.pin_shows({}, true))
	var garage := stand.duplicate()
	garage["group"] = "garage"
	_expect("a car place is not reached by flying over it", not Lines.pin_reached(garage, over, true) and not Lines.pin_reached(stand, over, true))
	_expect("a car place is reached on the ground", Lines.pin_reached(garage, over, false))
	_expect("a stand's pin stays until its order starts", not Lines.pin_reached(stand, over, false))
	var call := Lines.entry("roof", "rescue", Lines.Line.HELI, "Dach", "Roof", Vector2(10, 0), Color.WHITE)
	_expect("a heli place is reached from the air", Lines.pin_reached(call, Vector2(10, 0), true))
	var order := stand.duplicate()
	order["order"] = true
	_expect("a taken order holds the offers", Lines.order_holds(order, 0.0) and Lines.order_holds(order, Lines.ORDER_HOLD - 1.0))
	_expect("an order lets go after ORDER_HOLD", not Lines.order_holds(order, Lines.ORDER_HOLD + 1.0))
	_expect("a plain tracked place holds nothing", not Lines.order_holds(stand, 0.0) and not Lines.order_holds({}, 0.0))
	var track := MapTrack.new()
	track.pin(order)
	_expect("the track holds a taken order", track.order_on(order))
	track.pin(stand)
	_expect("a plain pin after the order ends its hold", not track.order_on(stand))
	# A tour taken on the phone (F 2026-12-27: three calls and rides cut in on one drive to the bus).
	var tour := stand.merged({"tour": true})
	track.pin(tour)
	_expect("the way to a taken tour holds offers without being a food order", track.holds_offers(tour) and not track.order_on(tour))
	track._order_ms -= int((Lines.ORDER_HOLD + 1.0) * 1000.0)
	_expect("a forgotten tour lets go after ORDER_HOLD", not track.holds_offers(tour))
	track.pin({})
	_expect("offers still wait while the player stops at the bus", track.holds_offers({}))
	track._boarding_ms = Time.get_ticks_msec()
	_expect("offers come back when the player doesn't board", not track.holds_offers({}))
	track.pin(stand)
	_expect("a plain pin holds no offers", not track.holds_offers(stand))
	tour["group"] = "bus_tour"
	_expect("a taken tour stays pinned until its start circle has used it", not Lines.pin_reached(tour, tour["at"]))
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect("main.gd draws the quest pin by Lines.pin_shows, not by its line", src.contains("Lines.pin_shows(quest_pin, flying)") \
			and not src.contains("Lines.shows(int(quest_pin[\"line\"]), flying)"))
	_expect("main.gd tests the pin's reach with `flying`", src.contains("Lines.pin_reached(quest_pin, Vector2(at_q.x, at_q.z), flying)"))
	# 2026-12-11 review: the hold moved from `_free_block` into the director's automatic-offer gate,
	# so rivals and ŁUBER see it too (check_rivals.gd and check_ride_play.gd play it).
	_expect("the director holds the offers while an order is on", src.contains("Activities.new(func() -> bool: return tracking.holds_offers(quest_pin), _drop_food_pickup,"))
	# Not `automatic_offers_held`: a taken tour holds offers too, and with focus its own bus and circle would hide.
	_expect("main.gd `quest_on` counts an order and a waiting race as quest focus", src.contains("activities.focus(_quest_running() or tracking.order_on(quest_pin) or activities.awaited() != null, missions)"))


## G12 part 2: the lists' rules (quest_lines.gd `rows`, `far_text`, `pin_reached`).
func _lists() -> void:
	var c := Color.WHITE
	var e: Array = [
		Lines.entry("k1", "kebab", Lines.Line.CAR, "Kebab A", "Kebab A", Vector2(0, -900), c),
		Lines.entry("k2", "kebab", Lines.Line.CAR, "Kebab B", "Kebab B", Vector2(0, -300), c),
		Lines.entry("s1", "sloik", Lines.Line.CAR, "Słoiki", "Jars", Vector2(1500, 0), c),
		Lines.entry("ride", "ride", Lines.Line.CAR, "Łuber", "Ride", Vector2.INF, c, "ride"),
		Lines.entry("g", "garage", Lines.Line.CAR, "Warsztat", "Garage", Vector2(-50, 0), c),
		Lines.entry("call", "call", Lines.Line.HELI, "Wezwanie", "Call", Vector2.INF, c, "call"),
	]
	for i in 5:
		e.append(Lines.entry("c%d" % i, "cassette", Lines.Line.HELI, "Kaseta", "Cassette", Vector2(100.0 * (i + 1), 0), c))
	var car := Lines.rows(e, Lines.Line.CAR, Vector2.ZERO)
	var ids := car.map(func(r: Dictionary) -> String: return str(r["id"]))
	_expect("car tab: requests first, then nearest, one kebab (%s)" % [ids], ids == ["ride", "g", "k2", "s1"])
	var heli := Lines.rows(e, Lines.Line.HELI, Vector2.ZERO)
	var hids := heli.map(func(r: Dictionary) -> String: return str(r["id"]))
	_expect("heli tab: the call, then three nearest cassettes (%s)" % [hids], hids == ["call", "c0", "c1", "c2"])
	_expect("no car quest on the heli tab", heli.all(func(r: Dictionary) -> bool: return int(r["line"]) == Lines.Line.HELI))
	_expect("at most MAX_ROWS rows", Lines.rows(e, Lines.Line.CAR, Vector2.ZERO, 2).size() == 2 and Lines.MAX_ROWS <= 4)
	_expect("a request has no distance", car[0]["far"] == ["", ""])
	_expect("300 m north reads '300 m płn.' / '300 m N' (%s)" % [car[2]["far"]], car[2]["far"] == ["300 m płn.", "300 m N"])
	_expect("1.5 km east reads '1,5 km wsch.' / '1.5 km E' (%s)" % [car[3]["far"]], car[3]["far"] == ["1,5 km wsch.", "1.5 km E"])
	_expect("south-west is 5", Lines.compass(Vector2.ZERO, Vector2(-10, 10)) == 5)
	_expect("the pin is reached within PIN_REACH", Lines.pin_reached(e[4], Vector2(-50 + Lines.PIN_REACH - 1.0, 0)))
	_expect("the pin is not reached farther", not Lines.pin_reached(e[4], Vector2(-50 + Lines.PIN_REACH + 5.0, 0)))
	_expect("a request is never 'reached'", not Lines.pin_reached(e[3], Vector2.ZERO))
	_expect("no pin is never reached", not Lines.pin_reached({}, Vector2.ZERO))
	_taken_pin(e)
	# G12c: the quest under way leads its tab, with its distance; a moving group is named.
	var now := Lines.entry("now", "now", Lines.Line.CAR, "Teraz · zlecenie", "Now · job", Vector2(0, -500), c, Lines.NOW)
	var with_now := Lines.rows(e + [now], Lines.Line.CAR, Vector2.ZERO)
	_expect("the quest under way leads the tab (%s)" % [with_now.map(func(r: Dictionary) -> String: return str(r["id"]))],
			str(with_now[0]["id"]) == "now" and with_now[0]["far"] == ["500 m płn.", "500 m N"])
	_expect("a rival's pin moves with them", "rival" in Lines.MOVING)
	# G12b: the pad's pick: the first step down picks the first row, up the last; it wraps round.
	_expect("pad: down from none is row 0", Lines.pad_move(-1, 4, 1) == 0)
	_expect("pad: up from none is the last row", Lines.pad_move(-1, 4, -1) == 3)
	_expect("pad: down from the last wraps to 0", Lines.pad_move(3, 4, 1) == 0)
	_expect("pad: up from 0 wraps to the last", Lines.pad_move(0, 4, -1) == 3)
	_expect("pad: an empty tab picks nothing", Lines.pad_move(0, 0, 1) == -1)
	_expect("pad: a pick past a shrunk tab restarts", Lines.pad_move(5, 2, 1) == 0)


## First hour step 4: the one map list's sections (quest_lines.gd `sections`).
func _sections() -> void:
	var c := Color.WHITE
	var ride := Lines.entry("ride", "ride", Lines.Line.CAR, "Łuber", "Ride", Vector2.INF, c, "ride")
	var garage := Lines.entry("garage", "garage", Lines.Line.CAR, "Mirek", "Mirek", Vector2(0, -200), c)
	var k1 := Lines.entry("k1", "kebab", Lines.Line.CAR, "Kebab A", "Kebab A", Vector2(0, -900), c)
	var e: Array = [
		ride, garage, k1,
		Lines.entry("k2", "kebab", Lines.Line.CAR, "Kebab B", "Kebab B", Vector2(0, -1300), c),
		Lines.entry("call", "call", Lines.Line.HELI, "Wezwanie", "Call", Vector2.INF, c, "call"),
		Lines.entry("c1", "cassette", Lines.Line.HELI, "Kaseta", "Tape", Vector2(50, 0), c),
		Lines.entry("rival", "rival", Lines.Line.CAR, "Rywal", "Rival", Vector2(10, 10), c),
		Lines.entry("final", "final", Lines.Line.CAR, "Trzy mosty", "Three bridges", Vector2(800, 0), c),
		Lines.entry("st", "story", Lines.Line.STORY, "Wątek", "Story", Vector2(100, 0), c, "story"),
	]
	var race := Lines.entry("step_race", "rival", Lines.Line.CAR, "", "", Vector2.INF, c, Lines.RIVAL_CALL)
	var steps: Array = [
		{"id": "kebab", "pl": "Kebab", "en": "Kebab", "entry": k1},
		{"id": "ride", "pl": "Podwieź", "en": "Lift", "entry": ride},
		{"id": "race", "pl": "Wyścig", "en": "Race", "entry": race},
		{"id": "heli", "pl": "Heli", "en": "Heli", "entry": {}},
		{"id": "garage", "pl": "Warsztat", "en": "Garage", "entry": garage},
	]
	var secs := Lines.sections(e, Lines.Line.CAR, Vector2.ZERO, steps, false)
	var keys: Array = secs.map(func(x: Dictionary) -> String: return str(x["key"]))
	_expect("the list's sections in order, no friends before the third step (%s)" % [keys],
			keys == ["steps", "town", "rivals", "collection"])
	var st: Array = secs[0]["rows"]
	var sid: Array = st.map(func(x: Dictionary) -> String: return str(x["step"]))
	_expect("First steps shows three: the places nearest first, then the requests (%s)" % [sid],
			sid == ["garage", "kebab", "ride"])
	_expect("a step row takes the step's own words", str(st[0]["en"]) == "Garage" and not bool(st[0]["label"]))
	var few := Lines.sections(e, Lines.Line.CAR, Vector2.ZERO, [steps[3]], false)
	_expect("a step done by a button is words, not a row", bool((few[0]["rows"] as Array)[0]["label"]))
	var town: Array = secs[1]["rows"]
	var tid: Array = town.map(func(x: Dictionary) -> String: return str(x["id"]))
	_expect("Around town: requests, the car's places one per kind, then the heli's, no rivals, none First steps shows (%s)" % [tid],
			tid == ["call", "c1"])
	var fl: Array = secs[2]["rows"]
	_expect("the final is a row of Rivals", fl.size() == 1 and str(fl[0]["id"]) == "final")
	var flying := Lines.sections(e, Lines.Line.HELI, Vector2.ZERO, [], true)
	var ftown: Array = (flying.filter(func(x: Dictionary) -> bool: return x["key"] == "town")[0] as Dictionary)["rows"]
	_expect("flying: the heli's places lead Around town", str(ftown[2]["id"]) == "c1")
	var fkeys: Array = flying.map(func(x: Dictionary) -> String: return str(x["key"]))
	_expect("no First steps left: no section; Friends once opened (%s)" % [fkeys],
			fkeys == ["town", "rivals", "friends", "collection"])
	var now := Lines.entry("now", "now", Lines.Line.HELI, "Teraz", "Now", Vector2(0, 50), c, Lines.NOW)
	var ns := Lines.sections([now], Lines.Line.CAR, Vector2.ZERO, steps, true)
	_expect("something under way: only Now, its one row", ns.size() == 1 and str(ns[0]["key"]) == "now" \
			and (ns[0]["rows"] as Array).size() == 1)
