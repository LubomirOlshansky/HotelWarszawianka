extends SceneTree
## The sightseeing bus (bus_tour.gd, road_ribbon.gd, ogorek.gd; docs/design/bus-tours.md) on the activity kit, the
## real director, the real wallet and the committed lane graph; the bus is moved along its way by the check.
##  B1 the words: both languages everywhere, short enough for their place, every tag the script asks for is there;
##  B2 the ways: each starts on a lane, every circle and house is in order on it, photo stretches end before the next
##     circle, no two lines of the guide start on top of each other, and the bus fits models.gd's car codes;
##  B3 all three tours driven whole: every circle and every house, slow for the photos and right answers: five stars,
##     paid once, the stamp kept, and the player's own car back; the second time the other claim is asked;
##  B4 a careless one: fast past the photos, hits and wrong answers: still finished and paid, never under one star;
##     a hit is one hit however long it scrapes, and a slow or a soft one is none;
##  B7 the view: one height on the road and no jerk, at a circle it settles on the place and afterwards lets go of it,
##     it leans to the house whichever way the camera looks, and the zoom buttons are away only during a tour, when a
##     pinch changes and saves nothing;
##  B8 a tap: the house she asks for is found by a tap on it and by no other, is told anyway once passed, and any house
##     of the tour, any landmark and a plain house each get an answer;
##  B5 the way left: the planner's route takes over, a shortcut is taken as driven, a circle left behind is skipped,
##     the tow puts the bus back on the way;
##  B6 the ✕ at every stage: nothing paid, no stamp, nothing left in the street, the player's car back, no helicopter
##     meanwhile; and the phone names the nearest tour not driven yet.
##   godot --headless --path game --script res://tools/check_bus_tours.gd -- --nosave
const Garage := preload("res://scripts/garage.gd")
const RealCar := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Models := preload("res://scripts/models.gd")
const Ogorek := preload("res://scripts/ogorek.gd")
const BusTour := preload("res://scripts/bus_tour.gd")
const StartCircle := preload("res://scripts/start_circle.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const First10 := preload("res://scripts/first10.gd")
const Main := preload("res://scripts/main.gd")
const Chatter := preload("res://scripts/chatter.gd")

const DT := 1.0 / 20.0
const SCRATCH := "user://check_bus_tours.cfg"
## Letters: a line spoken over the road, a claim or a story on its card, a circle's name in the status line.
const LINE_CHARS := 100
const CLAIM_CHARS := 95
const STORY_CHARS := 110
const NAME_CHARS := 22
## A house's name beside the guide's, and one of two answers on its button.
const SIGHT_CHARS := 27
const ANSWER_CHARS := 27
## Metres a second the view may slide over the ground beside the bus's own way, on the road and on its way to a circle.
const SLIDE := 30.0
const OWN := "coupe"
## Metres of road "we've just passed it" and the story of the house after it need.
const FOUND_M := 90.0
## Metres of the guide's own time between two houses: at a bus's speed the first line must be out.
const TALK_KMH := 32.0
## Metres on the tour with nothing, and what the view shows while a house glows: to a side, and ahead.
const SILENCE := 280.0
const SIDE := 103.0
const AHEAD := 50.0


class FlatMap extends Fakes.FlatMap:
	func drive_height(_x: float, _z: float, _near: float) -> float:
		return 0.0


class Car extends CharacterBody3D:
	signal bumped(collider: Object, speed: float)
	var vel := Vector3.ZERO
	var model := OWN
	func set_model(id: String) -> void:
		model = id
	func borrowed() -> bool:
		return RealCar.BORROWED.has(model)
	func reset_motion() -> void:
		vel = Vector3.ZERO


var bad: Array[String] = []
var _bench: RaceBench
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Wallet
var _bubbles: Fakes.Bubbles
var _car: Car
var _director: Activities
var _q: BusTour
var _kmh := 0.0
var _flying := false
## Whether the check taps the houses she asks for (first a wrong place), and where the view stood a tick ago.
var _seeks := false
var _eye := Vector2.INF


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_bus_tours: OK (skipped: %s)" % _bench.error)
		quit(0)
		return
	_forget_file()
	_words()
	_open()
	_check_rival_swap()
	_ways()
	_phone()
	for t: Dictionary in _q.tours:
		_whole(t)
	_touched(_q.tours[0])
	_search_taps()
	_bumped_clue()
	_careless(_q.tours[0])
	_lost(_q.tours[1])
	_passed_last_stop()
	_given_up(_q.tours[2])
	_pinches()
	_world.free()
	_bench.close()
	_forget_file()
	if bad.is_empty():
		print("check_bus_tours: OK")
	for b in bad:
		print("check_bus_tours: " + b)
	quit(0 if bad.is_empty() else 1)


func _forget_file() -> void:
	for path: String in [SCRATCH, SCRATCH.replace(".cfg", ".bak.cfg")]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- B1 the words ----------------------------------------------------------------------------------

func _pair(p: Variant, most: int, where: String) -> void:
	_ok(p is Array and (p as Array).size() == 2 and str(p[0]) != "" and str(p[1]) != "", "B1 %s: not in both languages" % where)
	for s: String in p:
		_ok(s.length() <= most, "B1 %s: %d letters, over %d: %s" % [where, s.length(), most, s])


func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BusTour.TOURS))
	_pair(d["skip"], LINE_CHARS, "skip")
	for kind: String in d["riders"]:
		for l: Array in d["riders"][kind]:
			_pair(l, LINE_CHARS, "riders " + kind)
	for l: Array in d["lost"]:
		_pair(l, LINE_CHARS, "lost")
	for l: Array in d["plain"]:
		_pair(l, LINE_CHARS, "plain")
	for t: Dictionary in d["tours"]:
		for l: Array in t["talk"]:
			_pair(l, LINE_CHARS, "%s talk" % t["id"])
		_ok((t["sights"] as Array).any(func(s: Dictionary) -> bool: return s.has("find")), "B1 %s: nothing to find" % t["id"])
		_pair(t["name"], NAME_CHARS + 6, t["id"])
		_pair(t["about"], LINE_CHARS, t["id"])
		for s: Dictionary in t["sights"]:
			var where := "%s/%s" % [t["id"], s["id"]]
			_pair(s["line"], LINE_CHARS, where)
			for l: Array in s.get("more", []) + ([s["find"]] if s.has("find") else []):
				_pair(l, LINE_CHARS, where)
			_ok(not s.has("find") or s.has("name"), "B1 %s: to find, but it has no name" % where)
			if s.has("name"):
				_pair(s["name"], SIGHT_CHARS, where)
		for s: Dictionary in t["stops"]:
			var id := "%s/%s" % [t["id"], s["id"]]
			_pair(s["name"], NAME_CHARS, id)
			for l: Array in s.get("more", []):
				_pair(l, LINE_CHARS, id)
			if s == t["stops"][-1]:
				_ok(s.has("story") and not s.has("claims"), "B1 %s: the last circle ends the tour with a story" % id)
				_pair(s["story"], STORY_CHARS, id)
				continue
			_ok(s.get("claims", []).size() == 2, "B1 %s: not two claims, one for each time round" % id)
			for c: Dictionary in s.get("claims", []):
				_pair(c["claim"], CLAIM_CHARS, id)
				_pair(c["story"], STORY_CHARS, id)
				if c.has("more"):
					_pair(c["more"], LINE_CHARS, id)
				for a: Array in c.get("answers", []):
					_pair(a, ANSWER_CHARS, id)
				_ok(c["true"] is bool, "B1 %s: a claim neither true nor made up" % id)
		var truths := (t["stops"] as Array).filter(func(s: Dictionary) -> bool: return s.has("claims")).map(func(s: Dictionary) -> bool: return s["claims"][0]["true"])
		_ok(true in truths and false in truths, "B1 %s: always the same answer the first time round" % t["id"])
	var tags := {}
	for l: Array in (JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json")) as Dictionary)[BusTour.WORDS]:
		tags[str((l[2] as Dictionary)["only"])] = true
	for m: RegExMatch in RegEx.create_from_string("_w\\(\"([a-z_]+)\"").search_all(FileAccess.get_file_as_string("res://scripts/bus_tour.gd")):
		_ok(tags.has(m.get_string(1)) or m.get_string(1) == "bye_", "B1 dialogue.json bus_tour has no '%s'" % m.get_string(1))
	for t: String in ["was_true", "was_false", "hit", "miss", "bye_good", "bye_bad"]:
		_ok(tags.has(t), "B1 dialogue.json bus_tour has no '%s'" % t)


# --- B2 the ways ------------------------------------------------------------------------------------

func _open() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_bubbles = Fakes.Bubbles.new()
	_car = Car.new()
	var sfx := Fakes.Sfx.new()
	var dialogue := Fakes.Dialogue.new()
	var map := FlatMap.new()
	for n: Node in [_hud, _wallet, dialogue, sfx, _bubbles, _car, map]:
		_world.add_child(n)
	_director = Activities.new()
	_director.world_free = func() -> bool: return true
	_director.wallet = _wallet
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = dialogue
	ctx.sfx = sfx
	ctx.bubbles = _bubbles
	ctx.map = map
	ctx.graph = _bench.graph
	ctx.car = _car
	ctx.vehicle = func() -> Array: return [_car.global_position, _kmh, _flying, _kmh / 3.6]
	ctx.hour = func() -> float: return 12.0
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_car.global_position = at
		_car.rotation.y = yaw
	_q = BusTour.new()
	_ok(_q.install(ctx), "the tours install")
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_q.log_on = false
	_q.opening_settled = func() -> bool: return true
	_director.add(_q)
	_q.joined(ctx)


func _ways() -> void:
	_get_in(_q.tours[0])  # its ribbon
	_q.drop(true)
	_ok(Ogorek.FIXED == Models.FIXED and Ogorek.LIT_WINDOW == Models.LIT_WINDOW and Ogorek.LIT_SIGN == Models.LIT_SIGN and Ogorek.HERO == Models.HERO,
			"B2 ogorek.gd's part codes are not models.gd's")
	_ok(Models.ogorek_meshes().size() <= 3, "B2 the bus is more than three draw calls")
	for t: Dictionary in _q.tours:
		var way: PackedVector2Array = t["way"]
		_ok(not _bench.graph.snap(way[0], 6.0, way[1] - way[0], false, true).is_empty(), "B2 %s does not start on a street" % t["id"])
		var last := 0.0
		for s: Dictionary in t["stops"]:
			_ok(float(s["m"]) > last + 150.0 and float(s["m"]) <= float(t["m"]) + 1.0, "B2 %s: the circle %s at %.0f m is out of order" % [t["id"], s["id"], s["m"]])
			last = s["m"]
			for h: Dictionary in t["sights"]:
				if h.has("photo"):
					_ok(float(h["photo"][1]) < float(s["m"]) - 8.0 or float(h["photo"][0]) > float(s["m"]) + 8.0,
							"B2 %s: the photo stretch of %s runs through the circle %s" % [t["id"], h["id"], s["id"]])
		for h: Dictionary in t["sights"]:
			if h.has("find"):
				for s: Dictionary in t["stops"]:
					_ok(float(s["m"]) < float(h["m"]) or float(s["m"]) > float(h["by"]) + FOUND_M, "B2 %s: the circle %s cuts off what she tells of %s, driven past" % [t["id"], s["id"], h["id"]])
		_quiet(t)
		var free := 0.0
		for h: Dictionary in t["sights"]:
			var m := float(h["m"])
			_ok(m >= free - BusTour.LATE, "B2 %s: %s at %.0f m comes while she is still on the one before (to %.0f m)" % [t["id"], h["id"], m, free])
			_ok((h["ring"] as PackedVector2Array).size() >= 3 or not h.get("outline", true) or not h.has("at"), "B2 %s: no house glows for %s" % [t["id"], h["id"]])
			free = m + (Chatter.read_time(str(h["line"][0])) + BusTour.BREATH) * TALK_KMH / 3.6


## Never long without a word, a picture or a circle; and a house whose foot glows is on the screen when she names it.
func _quiet(t: Dictionary) -> void:
	var at: Array[float] = [0.0]
	for s: Dictionary in t["stops"]:
		at.append(float(s["m"]))
	for h: Dictionary in t["sights"]:
		at.append(float(h["m"]))
		if h.has("photo"):
			at.append(float(h["photo"][0]))
		if (h["ring"] as PackedVector2Array).is_empty():
			continue
		_q._ribbon.lay(t["way"], 0.0, func(_x: float, _z: float, _y: float) -> float: return 0.0)
		var talk := Chatter.read_time(str(h["line"][0])) * TALK_KMH / 3.6
		var here: Array = _q._ribbon.spot(float(h["by"]) + 10.0 if h.has("find") else float(h["m"]) + talk * 0.6)
		var d: Vector2 = here[1]
		var p := Vector2((here[0] as Vector3).x, (here[0] as Vector3).z)
		var seen := false
		var ring: PackedVector2Array = h["ring"]
		for i in ring.size():
			for k in 5:
				var to := ring[i].lerp(ring[(i + 1) % ring.size()], k / 5.0) - p
				seen = seen or (absf(to.dot(Vector2(-d.y, d.x))) < SIDE and to.dot(d) > -AHEAD * 0.6 and to.dot(d) < AHEAD)
		_ok(seen, "B2 %s: %s glows where nobody sees it" % [t["id"], h["id"]])
	at.sort()
	for i in at.size() - 1:
		_ok(at[i + 1] - at[i] < SILENCE, "B2 %s: %.0f m from %.0f with nothing to hear or do" % [t["id"], at[i + 1] - at[i], at[i]])


## The phone: nearest first, the ones not driven before the driven; always one from
## the first kebab on (F 2026-12-27).
func _phone() -> void:
	var a: Dictionary = _q.tours[0]
	var o := _q.phone_offer(a["at"])
	_ok(str(o.get("entry", {}).get("id", "")).ends_with(a["id"]), "B6 beside the first bus the phone names another: %s" % o)
	_wallet.keep_set(BusTour.KEEP, {a["id"]: [3, 1]})
	o = _q.phone_offer(a["at"])
	_ok(not str(o.get("entry", {}).get("id", "")).ends_with(a["id"]), "B6 the phone names a tour already driven before a new one")
	_wallet.keep_set(BusTour.KEEP, {})
	_ok(_q.quest_entries().size() == _q.tours.size(), "B6 not every tour is in QUESTS")
	# A new player: shut during the first delivery, open with the phone, long before Kebabulo's chapter is done.
	var intro: Dictionary = _wallet.intro.duplicate()
	_wallet.intro = {StoryArc.OPENING_RULES: 1}
	_ok(_q.phone_offer(a["at"]).is_empty(), "B6 a tour is offered during the first delivery")
	_q._show_marks(false)
	_wallet.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	_ok(not _q.phone_offer(a["at"]).is_empty(), "B6 no tour in the phone right after the first kebab")
	_wallet.intro = intro
	_q._show_marks(true)


# --- the driver ------------------------------------------------------------------------------------

func _tick(seconds := DT) -> void:
	for i in maxi(roundi(seconds / DT), 1):
		_q._process(DT)
		_look_on()


## B7: the view's slide since the last tick, less the bus's own way.
func _look_on() -> void:
	if _q.phase != Activity.Phase.RUN:
		_eye = Vector2.INF
		return
	var v := _q.close_shot(_car.global_position)
	var eye := Vector2(v.x, v.z) - _flat(_car.global_position) * (1.0 - _q._posed_share())
	if _eye != Vector2.INF and _q._posed_share() == 0.0:
		_ok(eye.distance_to(_eye) < SLIDE * DT, "B7 the view jerks: %.1f m in a tick at %.0f m" % [eye.distance_to(_eye), _q._m])
		_ok(_q.tilt().y == 0.0 and _q.turn_view(12.0) == 12.0, "B7 the view leans or turns on the road")
	_eye = eye if _q._posed_share() == 0.0 else Vector2.INF


## A finger on the ground point `p`, as main.gd hands it on.
func _tap(p: Vector2, info := {}) -> bool:
	_q._tap_t = 0.0
	var from := Vector3(p.x + 20.0, 90.0, p.y + 60.0)
	return _q.tapped(from, (Vector3(p.x, 0.5, p.y) - from).normalized(), info)


func _seek_now() -> void:
	var s: Dictionary = _q._seek
	var n := _q.found
	_ok(_tap(_flat(_car.global_position) - Vector2(300.0, 300.0)) and _q.found == n and _q._seek == s, "B8 a tap elsewhere finds %s" % s["id"])
	_ok(str(_q._said["kind"]) == "tap", "B8 a wrong tap gets no answer")
	if not s.get("outline", true):
		_ok(_tap(Vector2(s["at"][0], s["at"][1] + 10.0)) and _q.found == n, "B8 a tap on the pavement before %s finds it" % s["id"])
	_ok(not "35" in _hud.status, "B8 the photo hint holds up her answer")
	var picked := {}
	if s["id"] == "zlota":
		picked = {"key": "zlota44"}
	elif s["id"] == "mickiewicz":
		picked = {"key": "mickiewicz"}
	_ok(_tap(Vector2(s["at"][0], s["at"][1]), picked) and _q.found == n + 1 and _q._seek.is_empty(), "B8 a tap on %s doesn't find it" % s["id"])


## Put the guide at the named search stretch, with the first words of its clue on screen.
func _start_clue(tour: String, sight: String) -> void:
	_get_in(_q._by_id(tour))
	_q._hush()
	_q._queue.clear()
	var sights: Array = _q._sights()
	for i in sights.size():
		if sights[i]["id"] == sight:
			_q._sight = i
			_q._m = float(sights[i]["m"])
			_at(_q._m)
			_q._next_sight()
			_q._speak(_q._queue.pop_front())
			return
	_ok(false, "B8 no search for " + sight)


## Main forwards the city pick along with the ray, including rays whose ground point is off the sight.
func _search_taps() -> void:
	_start_clue("szklo", "zlota")
	var dir := Vector3(-1.0, -1.0, 0.0).normalized()
	var upper := Vector3(-1478.0, 150.0, 315.0)
	_q.tapped(upper - dir * 100.0, dir, {"key": "zlota44", "name": "Złota 44"})
	_ok(_q.found == 1 and _q._seek.is_empty(), "H1 a tap high on Złota 44 misses the quiz answer")
	_q.drop(true)
	_start_clue("trakt", "mickiewicz")
	_q.tapped(Vector3(-626.0, 100.0, -1067.0), Vector3.DOWN, {})
	_ok(_q.found == 0 and not _q._seek.is_empty(), "H3 pavement beside Mickiewicz counts as the monument")
	_q._tap_t = 0.0
	_q.tapped(Vector3(-626.0, 100.0, -1078.0), Vector3.DOWN, {"key": "mickiewicz", "name": "Mickiewicz"})
	_ok(_q.found == 1 and _q._seek.is_empty(), "H3 the plinth does not count as the monument")
	_q.drop(true)


## A bump can delay a clue. Its replay stays anonymous, and solving the search cancels the replay.
func _bumped_clue() -> void:
	for solve_first: bool in [false, true]:
		_start_clue("trakt", "krzyz")
		var clue: Array = _q._said["line"]
		var sight: Dictionary = _q._seek
		_q._kmh = BusTour.HIT_KMH + 1.0
		_car.bumped.emit(null, BusTour.HIT + 1.0)
		_ok(_q.stars == BusTour.STARS - 1, "H2 the bump did not interrupt the clue")
		if solve_first:
			_tap(Vector2(sight["at"][0], sight["at"][1]))
			_ok(_q.found == 1, "H2 the search was not solved before replay")
			_ok(not _q._queue.any(func(l: Dictionary) -> bool: return l["line"] == clue), "H2 a solved clue is still queued")
		else:
			for i in 3:
				_q._voice(_q._left + DT)
			_q._voice(DT)
			_ok(_q._said["line"] == clue and _q._head == _q._guide_name() and _q._glow == 0.0,
					"H2 the replayed clue names or highlights its answer")
		_q.drop(true)


## MY CAR keeps the starting car while a rival race is on.
func _check_rival_swap() -> void:
	const Rivals := preload("res://scripts/rivals.gd")
	var rival := Rivals.new()
	_car.get_parent().add_child(rival)
	rival.add_to_group(&"rivals")  # _ready does it in the game
	rival.set_process(false)
	rival.state = Rivals.State.RACE
	_ok(Garage.car_races(_car, null), "MONEY-01: a rival race must block MY CAR")
	rival.state = Rivals.State.CRUISE
	_ok(not Garage.car_races(_car, null), "MONEY-01: cruising rivals leave MY CAR available")
	rival.free()


func _get_in(t: Dictionary) -> void:
	# Driven into at speed the circle asks by itself (start_circle.gd); after a no the button stays for a bus that stands.
	_q.starts = StartCircle.new()
	_kmh = 50.0
	_car.global_position = Vector3(t["at"].x + 60.0, 0.0, t["at"].y)
	_tick(1.0)
	_ok(_q.phase == Activity.Phase.IDLE, "%s: a card 60 m from the bus" % t["id"])
	_car.global_position = Vector3(t["at"].x, 0.0, t["at"].y)
	_tick(1.0)
	_ok(_q.phase == Activity.Phase.OFFER, "%s: no card for a car that drives into the circle" % t["id"])
	_hud.press(1)
	_kmh = 0.0
	_tick(1.0)
	_ok(_hud.pill_shown(BusTour.PILL), "%s: no button beside the bus" % t["id"])
	_flying = true  # hunt 24 E1: HELI, then the button before it is refreshed
	_hud.context_pressed.emit(BusTour.PILL)
	_ok(_q.phase == Activity.Phase.IDLE, "%s: the bus is boarded from the air" % t["id"])
	_flying = false
	_tick(1.0)
	_hud.context_pressed.emit(BusTour.PILL)
	_ok(_q.phase == Activity.Phase.OFFER, "%s: the button shows no card" % t["id"])
	_hud.press(0)
	_ok(_q.phase == Activity.Phase.RUN and _car.model == "ogorek", "%s: a yes does not put the player in the bus" % t["id"])
	_ok(Garage.car_races(_car, null), "%s: MY CAR can swap the bus for another car mid-tour" % t["id"])
	_ok(_q._parked == null and _q._guide == null, "%s: the parked bus is still there while its twin drives" % t["id"])


## Along the way from here to metre `to` (kept off the line by `aside`) at `kmh`, slower on photo stretches when `slow`.
func _drive_to(to: float, kmh: float, slow: bool, aside := 0.0) -> void:
	var m := _q._m
	while m < to:
		_kmh = kmh
		for s: Dictionary in _q._sights():
			if slow and s.has("photo") and m > float(s["photo"][0]) - 8.0 and m < float(s["photo"][1]) + 4.0:
				_kmh = minf(kmh, 25.0)
		m = minf(m + _kmh / 3.6 * DT, to)
		_at(m, aside)
		_tick()
		if _seeks and not _q._seek.is_empty():
			_seek_now()


func _at(m: float, aside := 0.0) -> void:
	var s: Array = _q._ribbon.spot(m)
	var d: Vector2 = s[1]
	_car.global_position = (s[0] as Vector3) + Vector3(-d.y, 0.0, d.x) * aside


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _stand() -> void:
	_kmh = 0.0
	_tick(1.0)


## Every circle to the last one's goodbye; answers right or wrong. The claims that were asked.
func _circles(kmh: float, slow: bool, right: bool) -> Array:
	var asked := []
	while _q.stage == BusTour.Stage.DRIVE and asked.size() < 9:
		_drive_to(float(_q._stops()[_q._stop]["m"]), kmh, slow)
		_stand()
		if _q.stage != BusTour.Stage.ASK:
			break
		asked.append(_q._claim["claim"][0])
		_settled()
		_ok(not _hud.status.contains("★") or not _hud.side, "the status line stays up behind the claim")
		_hud.press(0 if bool(_q._claim["true"]) == right else 1)
		_ok(_q.stage == BusTour.Stage.STORY, "an answer tells no story")
		_hud.press(0)
		_ok(_q.stage == BusTour.Stage.STORY and _hud.side, "a double tap on the answer skips the story")
		_tick(1.0)
		_hud.press(0)
		_ok(_q.stage != BusTour.Stage.STORY, "DRIVE ON doesn't drive on")
		_tick(BusTour.LEAVE + 0.2)
		_ok(not _hud.pedals_hidden, "B7 no pedals after DRIVE ON")
		_ok(_q._posed_share() == 0.0, "B7 the view stays at the circle left behind")
	_tick(45.0)
	_ok(_q.stage == BusTour.Stage.BILL, "the last circle ends in no receipt (stage %d)" % _q.stage)
	return asked


## B7: at a circle the view comes down to the place and stands at an angle in front of it.
func _settled() -> void:
	_tick(BusTour.SETTLE + 0.2)
	var v := _q.close_shot(_car.global_position)
	var look: Array = _q._posed["look"]
	_ok(_hud.pedals_hidden, "B7 the pedals of a held bus take the card's room")
	_ok(is_equal_approx(_q.tilt().y, 1.0) and _q.tilt().x < 45.0, "B7 %s: the view does not come down" % _q._posed["id"])
	_ok(Vector2(v.x - float(look[0]), v.z - float(look[1])).length() < float(_q._posed.get("tall", BusTour.VIEW_STOP)) * BusTour.CARD_ASIDE + 1.0, "B7 %s: the view stands %.0f m from the place" % [_q._posed["id"], Vector2(v.x - float(look[0]), v.z - float(look[1])).length()])
	_ok(not _tap(Vector2(look[0], look[1])) or _q.stage == BusTour.Stage.ASK, "B8 a tap behind the card answers it")


## B7: the view leans to the house she tells of whichever way the camera looks beside the bus.
func _leans(house: Dictionary) -> void:
	var cam := Camera3D.new()
	_world.add_child(cam)
	cam.make_current()
	var to := (Vector2(house["at"][0], house["at"][1]) - _flat(_car.global_position)).normalized()
	for turn: float in [0.0, 90.0, 180.0, 270.0]:
		cam.rotation = Vector3(deg_to_rad(-50.0), _car.rotation.y + deg_to_rad(turn), 0.0)
		_q._lean = Vector2.ZERO
		_q._lean_v = Vector2.ZERO
		_tap(Vector2(house["at"][0], house["at"][1]))
		for i in 20:
			_q._camera(DT)
		var v := _q.close_shot(_car.global_position)
		var by := Vector2(v.x, v.z) - _flat(_car.global_position)
		_ok(by.dot(to) > 1.0, "B7 the view leans away from %s with the camera turned by %.0f" % [house["id"], turn])
	cam.free()
	_eye = Vector2.INF


## B7: fingers on the glass, through main.gd's own way: during a tour they change and save no zoom.
class ZoomHud extends CanvasLayer:
	var zoom_held := false
	var pinches := 0
	func count_pinch(_wallet: Node) -> void:
		pinches += 1


func _pinches() -> void:
	var main := Main.new()
	var hud := ZoomHud.new()
	main.hud = hud
	main.settings.persistent = false
	main.base_size = 40.0
	main.settings.view = 40.0
	for held: bool in [true, false]:
		hud.zoom_held = held
		for i in 3:
			main._on_pinch(1.0 / 1.9)
		_ok((main.base_size == 40.0 and main.settings.view == 40.0 and hud.pinches == 0) == held, "B7 a pinch %s" % ("during a tour changes the player's own zoom" if held else "after a tour does nothing"))
		main._zoom_view(-1)
		_ok(not held or main.settings.view == 40.0, "B7 a zoom step during a tour is saved")
	hud.free()
	main.free()


## B8: what a tap gets while nothing is asked for.
func _touched(t: Dictionary) -> void:
	_get_in(t)
	_tick(30.0)
	var said := {}
	var house: Dictionary = (t["sights"] as Array).filter(func(s: Dictionary) -> bool: return s.has("at") and s.has("more"))[0]
	for i in 2:
		_ok(_tap(Vector2(house["at"][0], house["at"][1])) and _q._said["sight"] == house, "B8 a tap on %s gets another answer" % house["id"])
		said[_q._said["line"][0]] = true
	_leans(house)
	_ok(said.size() == 2, "B8 a second tap on %s says the same again" % house["id"])
	var far := Vector2(9000.0, 9000.0)
	_tap(far, {"name": "Dom", "pl": "Opis.", "en": "Words.", "box": Rect2(far, Vector2(20, 20))})
	_ok(_q._said["line"] == ["Opis.", "Words."] and (_q._said["sight"]["ring"] as PackedVector2Array).size() == 4, "B8 a landmark's own words are not said")
	_tap(far)
	_ok(_q._said["line"] in _q._words["plain"], "B8 a plain house gets no answer")
	_ok(_q.stage == BusTour.Stage.DRIVE and _q.stars == BusTour.STARS, "B8 a tap changes the tour")
	_ok(_hud.zoom_held, "B7 the zoom buttons are there during a tour, where they do nothing")
	_q.drop(true)
	_ok(not _hud.pedals_hidden, "B7 no pedals after a tour")
	_ok(not _hud.zoom_held, "B7 the zoom buttons stay away after a tour")
	_ok(not _tap(far), "B8 a tap is taken after the tour")


# --- B3, B4 ------------------------------------------------------------------------------------------

func _whole(t: Dictionary) -> void:
	var id: String = t["id"]
	var said := {}
	var first := []
	for time in 2:
		var zl := _wallet.zl
		_bubbles.clear()
		_get_in(t)
		_seeks = time == 0
		var claims := _circles(34.0, true, true)
		_seeks = false
		var finds := (t["sights"] as Array).filter(func(s: Dictionary) -> bool: return s.has("find")).size()
		_ok(_q.found == (finds if time == 0 else 0), "B8 %s: %d of %d houses found" % [id, _q.found, finds])
		_ok(claims.size() == t["stops"].size() - 1, "B3 %s: %d claims for %d circles" % [id, claims.size(), t["stops"].size()])
		_ok(_q.stars == BusTour.STARS and _q.right == claims.size(), "B3 %s: a perfect drive is %d stars, %d right" % [id, _q.stars, _q.right])
		var photos := (t["sights"] as Array).filter(func(s: Dictionary) -> bool: return s.has("photo")).size()
		_ok(_q.flashes == photos * BusTour.FLASHES, "B3 %s: %d flashes on %d slow stretches" % [id, _q.flashes, photos])
		_ok(_q._sight == t["sights"].size(), "B3 %s: she told %d of %d houses" % [id, _q._sight, t["sights"].size()])
		var got := _wallet.zl - zl
		_hud.press(0)
		_ok(_q.phase == Activity.Phase.IDLE and _car.model == OWN, "B3 %s: after the receipt the player is still in the bus" % id)
		_ok(got > 0 and _wallet.zl - zl == got, "B3 %s: paid %d, then %d" % [id, got, _wallet.zl - zl])
		_ok(_q.best(id) == [BusTour.STARS, time + 1], "B3 %s: the stamp is %s" % [id, _q.best(id)])
		if time == 0:
			first = claims
			said["zl"] = got
		else:
			_ok(said["zl"] > got, "B3 %s: the second time pays %d, the first paid %d" % [id, got, said["zl"]])
			for c: String in claims:
				_ok(not c in first, "B3 %s: the same claim the second time: %s" % [id, c])


func _careless(t: Dictionary) -> void:
	var zl := _wallet.zl
	_get_in(t)
	_drive_to(60.0, 50.0, false)
	_kmh = 50.0
	_tick()
	_car.bumped.emit(null, 1.0)
	_ok(_q.stars == 5, "B4 a kerb's tap costs a star")
	_kmh = 5.0
	_tick()
	_car.bumped.emit(null, 6.0)
	_ok(_q.stars == 5, "B4 being hit while standing costs a star")
	_kmh = 50.0
	_tick()
	for i in 6:
		_car.bumped.emit(null, 6.0)
		_tick()
	_ok(_q.stars == 4, "B4 one scrape is %d hits" % (5 - _q.stars))
	for i in 8:
		_tick(5.0)
		_car.bumped.emit(null, 6.0)
	_ok(_q.stars == 1, "B4 a rough ride falls to %d stars" % _q.stars)
	_circles(55.0, false, false)
	_ok(_q.stars == 1 and _q.right == 0 and _q.flashes == 0, "B4 fast and wrong: %d stars, %d right, %d flashes" % [_q.stars, _q.right, _q.flashes])
	_hud.press(0)
	_ok(_wallet.zl > zl and _q.best(t["id"])[0] == BusTour.STARS, "B4 the worst tour is not paid, or it took the old stars away")


# --- B5, B6 --------------------------------------------------------------------------------------------

func _lost(t: Dictionary) -> void:
	_get_in(t)
	_drive_to(100.0, 40.0, true)
	_ok(_hud.route_owner == "bus_tour", "B5 the line is not on the minimap")
	_at(100.0, 60.0)
	_tick(0.5)
	_ok(_q._off and _q.target_arrow() and _hud.route_owner != "bus_tour", "B5 60 m off the way the planner's route does not take over")
	_ok(_flat(_q.target_position()).distance_to(_flat(_q._ribbon.spot(160.0)[0])) < 1.0, "B5 off the way it leads to the far circle, not back to the line")
	_tick(BusTour.BACK_S)
	_ok(_hud.pill_shown(BusTour.PILL), "B5 lost for a while: no button back to the route")
	_hud.context_pressed.emit(BusTour.PILL)
	_ok(not _q._off and _q.stars == 5 and not _hud.pill_shown(BusTour.PILL), "B5 the button does not put the bus on the way for free")
	_at(100.0, 60.0)
	_tick(0.5)
	_at(130.0, 0.0)
	_tick(0.5)
	_ok(not _q._off and absf(_q._m - 130.0) < 3.0, "B5 back on the way it is not taken as on it")
	# A shortcut past the first circle.
	_at(float(t["stops"][0]["m"]) + BusTour.PASSED + 20.0)
	_kmh = 40.0
	_tick(0.5)
	_ok(_q._stop == 1 and _q.stage == BusTour.Stage.DRIVE, "B5 a circle left behind is still the target")
	_at(_q._m, 80.0)
	_tick(0.5)
	var stars := _q.stars
	_ok(_q.recover_player(), "B5 the tow does not come for the bus")
	_tick(0.5)
	_ok(not _q._off and _q.stars == stars - 1, "B5 after the tow the bus is not on the way, or it cost %d stars" % (stars - _q.stars))
	_ok(_flat(_q.target_position()).distance_to(_flat(_q._ribbon.spot(float(_q._stops()[_q._stop]["m"]))[0])) < 1.0, "B5 after the tow the arrow still shows the way back, not the next circle")
	_q.drop(true)
	# A hit just before the ✕ does not cover the next tour's first one.
	_get_in(t)
	_kmh = 50.0
	_tick()
	_car.bumped.emit(null, 6.0)
	_q.drop(true)
	_ok(_q.quest_name().is_empty(), "B5 QUESTS names a tour that is over")
	_tick(1.0)
	_get_in(t)
	_ok(_q.quest_name() == t["name"], "B5 QUESTS has no name for the tour under way")
	_kmh = 50.0
	_tick()
	_car.bumped.emit(null, 6.0)
	_ok(_q.stars == 4, "B5 a hit in the tour before covers this one's (%d stars)" % _q.stars)
	_q.drop(true)


## The glass tour's last stop lies before the end of its ribbon.
func _passed_last_stop() -> void:
	var tour: Dictionary = _q.tours.filter(func(t: Dictionary) -> bool: return t["id"] == "szklo")[0]
	_get_in(tour)
	_q._stop = _q._stops().size() - 1
	var stop_m := float(_q._stops()[_q._stop]["m"])
	_q._aim()
	_q._m = stop_m
	_at(float(_q._ribbon.metres[-1]))
	_kmh = 20.0
	_tick(0.5)
	var distance := _flat(_car.global_position).distance_to(_flat(_q.target_position()))
	_ok(_q.stage == BusTour.Stage.DRIVE and not _q._off and distance > BusTour.QUEUE,
			"ACT-02: the bus is past the final circle and still on the route")
	_ok(absf(float(_hud.distance.trim_suffix(" m")) - distance) < 2.0,
			"ACT-02: the status shows the distance back to the final stop")
	_at(stop_m)
	_stand()
	_ok(_q.stage == BusTour.Stage.LAST, "ACT-02: returning to the circle still arrives")
	_q.drop(true)


func _given_up(t: Dictionary) -> void:
	var zl := _wallet.zl
	var kept := _q.best(t["id"])
	for stage: int in [BusTour.Stage.DRIVE, BusTour.Stage.ASK, BusTour.Stage.STORY, BusTour.Stage.LAST]:
		_get_in(t)
		_ok(not _q.grounded().is_empty(), "B6 the helicopter may take off with a bus full of people")
		_drive_to(80.0, 40.0, true)
		if stage == BusTour.Stage.LAST:
			_q._stop = t["stops"].size() - 1
			_q._aim()
		if stage != BusTour.Stage.DRIVE:
			_at(float(_q._stops()[_q._stop]["m"]))
			_stand()
		if stage == BusTour.Stage.STORY:
			_hud.press(0)
		_ok(_q.stage == stage, "B6 not at stage %d but %d" % [stage, _q.stage])
		_q.drop(true)
		_ok(_q.phase == Activity.Phase.IDLE and _car.model == OWN and _wallet.zl == zl and _q.best(t["id"]) == kept,
				"B6 given up at stage %d: still in the bus, paid or stamped" % stage)
		_ok(_hud.card == "" and _hud.status == "" and _hud.route_owner != "bus_tour" and _q.grounded().is_empty(),
				"B6 given up at stage %d: something is left on the screen" % stage)
		for n: Node in _q._ribbon.get_children():
			_ok((n as MeshInstance3D).mesh.get_surface_count() == 0, "B6 given up at stage %d: the line or the glow is left in the street" % stage)
		_tick(1.5)
