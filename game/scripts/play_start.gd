extends RefCounted
## PLAY NOW's START (play_now.gd, the full map): takes the mission. One with a place on the map becomes the pin and the
## player drives there (F 2026-12-27; it used to set the car down at the place itself, for the pub among its terrace
## tables, where it could not get out); one that begins by a call or a card begins where the player is.
## Statics over main.gd (`m`), which owns the car, the helicopter and the jump (`_lane_spot`, `_free_car_spot`).

const StoryQuests := preload("res://scripts/story_quests.gd")
const Messages := preload("res://scripts/messages.gd")
const QuestBook := preload("res://scripts/quest_book.gd")


## Joins the map's signals to the game (main.gd `_wire_full_map`, once).
static func wire(m: Node) -> void:
	m.hud.full_map.play_started.connect(func(o: Dictionary) -> void: go(m, o))
	if m.play_stats != null:
		m.hud.full_map.play_noted.connect(m.play_stats.play_now)
	if m.garage != null:
		m.hud.full_map.my_car_gift = m.garage.my_car_gift  # beside the posters too


## The friend picked with START greets on arrival, and then the pin has done its work (main.gd `_build_stories`, once).
static func wire_stories(m: Node) -> void:
	m.stories.start_wish = func() -> String: return str(m.quest_pin.get("start_story", ""))
	m.stories.start_arrived.connect(func() -> void: m.quest_pin = {})


## The first receipt's choice (tajny_klient.gd `receipt_answer`; F 2026-12-26, "the map opens with three missions"): the
## full map with the posters and one line that says what to do. False when the map can't open now.
static func first_choice(m: Node) -> bool:
	m._open_full_map()
	if not m.hud.full_map_open():
		return false
	var map: Control = m.hud.full_map
	map.closed.connect(func() -> void: m.tajny.map_closed.call_deferred(), CONNECT_ONE_SHOT)  # after START has begun its mission
	map.first_choice()
	return true


## Offer `o` starts: one with a place shows the way there, by car or from the air, and the car stays where it is; a
## friend's by their offer card, with no phone to answer first (START was the yes); another request by its own (a car
## mission asked for from the air gets the car back first).
static func go(m: Node, o: Dictionary) -> void:
	if m.first10 != null:
		m.first10.yield_road()
	if m.rivals != null:
		m.rivals.drop_prompt()
	var e: Dictionary = o["place"]
	if e.is_empty():
		if m.flying and str(o["kind"]) != "heli" and not put(m, Vector2(m.heli.global_position.x, m.heli.global_position.z)):
			_no_room(m)
			return
		if m.quest_pin.has("start_story"):
			m.quest_pin = {}
		print("play now: %s asked for" % o["id"])
		if str(o["ask"].get("action", "")) == "story":
			story(m, str(o["ask"]["story"]), func(id: String) -> bool: return m.stories.play_now(id, int(o["stage"]) > 0))
		elif str(o["key"]) == "race":
			m._call_rival_out(int(o["ask"].get("rung", -1)))
		else:
			m._on_quest_picked(o["ask"])
		return
	var way := e.duplicate()
	way["taken"] = true  # not only shown on the map: its line has a ✕, and other offers wait
	if str(e["group"]) == "story" and str(e["id"]).begins_with("start_"):
		way["start_story"] = str(e["id"]).trim_prefix("start_")
	m._on_quest_picked(way)
	print("play now: %s, the way to %s" % [o["id"], e["at"]])


## Questline `id` begins by `how` (stories.start: QUESTS' CALL; stories.play_now: START), or a toast says why not.
static func story(m: Node, id: String, how: Callable) -> void:
	if m.first10 != null:
		m.first10.yield_road()
	var replaying: bool = m.stories.admitted(id, true)
	if not bool(how.call(id)):
		m.hud.toast("Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first", Messages.ALERT)
	elif not replaying or m.quest_pin.has("start_story"):
		m.quest_pin = {}


static func _no_room(m: Node) -> void:
	var w := QuestBook.words("play_no_room")
	m.hud.toast(str(w[0]), str(w[1]))


## The car on the lane nearest to map point `at`, turned as it runs, or the nearest free place to that. Only ever a
## lane: a spot free of walls may still have no way out. False (and nothing moves) when there is none.
static func put(m: Node, at: Vector2) -> bool:
	var p := Vector3(at.x, m.map.drive_height(at.x, at.y, m.map.terrain_height(at.x, at.y) + 0.5), at.y)
	var lane: Array = m._lane_spot(p, m.car.rotation.y)
	if lane.is_empty():
		lane = m._node_spot(p)
	if lane.is_empty():
		return false
	p = lane[0]
	var yaw: float = lane[1]
	var to: Vector3 = m._free_car_spot(p, yaw)
	if to == Vector3.INF:
		return false
	if m.flying:
		m.heli.landing = false
		m._set_flying(false)
		if m.phone != null:
			m.phone.close_flight_hook()
	if m.buses != null:
		m.buses.cancel_race()
	m.car.relocate(Transform3D(Basis(Vector3.UP, yaw), to + Vector3(0.0, 0.05, 0.0)))
	m._cut_camera()
	return true
