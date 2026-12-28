extends RefCounted
## PLAY NOW's START (play_now.gd, the full map): a ring can give its offer after a jump to a clear lane.
## DRIVE THERE pins it instead. Other missions offer a route or start where the player is.
## Statics over main.gd (`m`), which owns the quest pin.

const PlayNow := preload("res://scripts/play_now.gd")
const Activity := preload("res://scripts/activity.gd")
const Messages := preload("res://scripts/messages.gd")


## Joins the map's signals to the game (main.gd `_wire_full_map`, once).
static func wire(m: Node) -> void:
	m.hud.full_map.play_started.connect(func(o: Dictionary, drive: bool) -> void: go(m, o, drive))
	if m.play_stats != null:
		m.hud.full_map.play_noted.connect(m.play_stats.play_now)
	if m.garage != null:
		m.hud.full_map.my_car_gift = m.garage.my_car_gift  # beside the posters too


## The friend picked with START greets on arrival (main.gd `_build_stories`, once).
static func wire_stories(m: Node) -> void:
	m.stories.start_wish = func() -> String: return str(m.quest_pin.get("start_story", ""))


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


## START takes the available offer at the ring. DRIVE THERE and failed jumps leave a route.
## A request without a ring starts where the player is.
static func go(m: Node, o: Dictionary, drive := false) -> void:
	if m.first10 != null:
		m.first10.yield_road()
	if m.rivals != null:
		m.rivals.drop_prompt()
	var e: Dictionary = o["place"]
	if e.is_empty():
		if m.quest_pin.has("start_story"):
			m.quest_pin = {}
		print("play now: %s asked for" % o["id"])
		if str(o["ask"].get("action", "")) == "story":
			story(m, str(o["ask"]["story"]), func(id: String) -> bool: return m.stories.play_now(id, int(o["stage"]) > 0))
		elif str(o["key"]) == "race":
			var rung := int(o["ask"].get("rung", -1))
			if rung == 0 and m.rivals != null:
				if not m.rivals.play_first():
					var w := PlayNow.QuestBook.words("play_busy")
					m.hud.toast(w[0], w[1], Messages.ALERT)
			else:
				m._call_rival_out(rung)
		else:
			m._on_quest_picked(o["ask"])
		return
	if not drive and not m.flying and PlayNow.has_drive(o) and _ring_offer(m, e):
		m.quest_pin = {}
		return
	var way := e.duplicate()
	way["taken"] = true  # not only shown on the map: its line has a ✕, and other offers wait
	if str(e["group"]) == "story" and str(e["id"]).begins_with("start_"):
		way["start_story"] = str(e["id"]).trim_prefix("start_")
	m._on_quest_picked(way)
	print("play now: %s, the way to %s" % [o["id"], e["at"]])


## The ring's owner chooses the ordinary street offer. A failed jump leaves the road route available.
static func _ring_offer(m: Node, e: Dictionary) -> bool:
	var owner := str(e["ring_offer"])
	if owner == "story":
		return m.stories != null and m.stories.offer_at(str(e["id"]).trim_prefix("start_"), m._teleport_from_map)
	for a: Activity in m.activities.list:
		if a.tag == owner:
			return a.offer_at(e["at"], m._teleport_from_map)
	return false


## Questline `id` begins by `how` (stories.start: QUESTS' CALL; stories.play_now: START), or a toast says why not.
static func story(m: Node, id: String, how: Callable) -> void:
	if m.first10 != null:
		m.first10.yield_road()
	var replaying: bool = m.stories.admitted(id, true)
	if not bool(how.call(id)):
		m.hud.toast("Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first", Messages.ALERT)
	elif not replaying or m.quest_pin.has("start_story"):
		m.quest_pin = {}
