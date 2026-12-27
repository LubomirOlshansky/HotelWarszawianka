extends RefCounted
## PLAY NOW's START (play_now.gd, the full map): takes the mission. One with a place on the map becomes the pin and the
## player drives there (F 2026-12-27; it used to set the car down at the place itself, for the pub among its terrace
## tables, where it could not get out); one that begins by a call or a card begins where the player is.
## Statics over main.gd (`m`), which owns the car, the helicopter and the jump (`_lane_spot`, `_free_car_spot`).

const StoryQuests := preload("res://scripts/story_quests.gd")
const Messages := preload("res://scripts/messages.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Rivals := preload("res://scripts/rivals.gd")
const Ladder := preload("res://scripts/ladder.gd")


## Joins the map's signals to the game (main.gd `_wire_full_map`, once).
static func wire(m: Node) -> void:
	m.hud.full_map.play_started.connect(func(o: Dictionary) -> void: go(m, o))
	if m.play_stats != null:
		m.hud.full_map.play_noted.connect(m.play_stats.play_now)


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
		print("play now: %s asked for" % o["id"])
		if str(o["ask"].get("action", "")) == "story":
			story(m, str(o["ask"]["story"]), func(id: String) -> bool: return m.stories.play_now(id, int(o["stage"]) > 0))
		elif str(o["key"]) == "race":
			race(m, int(o["ask"].get("rung", -1)))
		else:
			m._on_quest_picked(o["ask"])
		return
	m._on_quest_picked(e)
	print("play now: %s, the way to %s" % [o["id"], e["at"]])


## Questline `id` begins by `how` (stories.start: QUESTS' CALL; stories.play_now: START), or a toast says why not.
static func story(m: Node, id: String, how: Callable) -> void:
	if m.first10 != null:
		m.first10.yield_road()
	var replaying: bool = m.stories.admitted(id, true)
	if not bool(how.call(id)):
		m.hud.toast("Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first", Messages.ALERT)
	elif not replaying:
		m.quest_pin = {}


## The race with the rival on `rung` begins at once, from the lane by the car: START was the yes, as for every other
## mission. (The rival used to wait in a ring some 400 m of road away, and on the way there a ride's card and
## Kebabulo's call came up over the race the player had picked.) With no lane here, or an officer at the window, the rival waits in the ring.
static func race(m: Node, rung: int) -> void:
	if m.rivals != null and rung >= 0 and rung < Ladder.RUNGS.size() and m._teleport_refusal().is_empty() \
			and (m.police == null or m.police.can_stage_drag()) \
			and put(m, Vector2(m.car.global_position.x, m.car.global_position.z)) \
			and m.rivals.start_called(Rivals.index_of(str(Ladder.RUNGS[rung]["rival"]))):
		m.quest_pin = {}
		return
	m._call_rival_out(rung)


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
