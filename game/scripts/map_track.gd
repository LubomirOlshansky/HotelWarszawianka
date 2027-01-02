extends RefCounted
## The full map's track and "?" marks (F's ask 2026-11-16, after the Witcher 3's map and
## GTA; docs/architecture/map-markers.md "Track and ?"). Pure state and rules, no nodes:
## full_map.gd draws and taps, main.gd feeds it, game/tools/check_hud.gd and check_map_track.gd
## drive it.
##
## TRACK. The tracked thing is the quest pin (main.gd `quest_pin`, full_map.gd `quest_pick`): SHOW
## ON MAP on the QUESTS screen, ROUTE on a questline's dot or TRACK on a "?" pins it, STOP TRACKING
## lets it go. What is new is only that the pin is kept across sessions (this instance: the save's
## [intro] section, one key "track_<id>", no wallet version change) and that the full map shows it
## gold on the map and on the NEXT line.
## The pin is the registry's TARGET mark whenever no activity has a target of its own
## (main.gd `_show_target` -> `_put_target`), and so the road route (target_route.gd) follows it.
##
## FILTERS (2026-11-16) went with the legend on 2026-11-17 (F: "make the map minimalistic"; the
## QUESTS screen, quest_book.gd, lists what the map no longer does).
##
## "?" MARKS. A First step not done whose map point nothing else shows: `unknown_marks` gives its
## UNKNOWN-layer mark (group "unknown", owner OWNER), a tap on it tells the step's teaser line
## (dialogue.json first_steps `unknown_<id>`) and offers TRACK. Only the steps that have a fixed
## place (PLACED): the others (a ride, a race, the police) have none.

const Lines := preload("res://scripts/quest_lines.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")

## The save's [intro] key prefix: "track_<sanitised id>".
const KEY := "track_"
## Old value 1 for a kebab stand could be a map pin or an order with a lost hold. Stand routes
## use 2, and any fixed place reserved with START uses 3.
const STAND_PREFIX := "kebab_"
const STAND_MAP_PIN := 2
const START_PIN := 3
## The registry owner and group of the "?" marks.
const OWNER := "unknown"
const GROUP := "unknown"
## The First steps that have a fixed place, and the line (vehicle) that reaches it.
const PLACED := ["garage", "heli"]
## The "?" mark's colour (the map's gold).
const COLOUR := Color("#f0b429")
## A saved id that never resolves is let go after this many tries (main.gd `_story_tick`, 4 a second).
const TRIES := 40

## The tracked id the save holds, waiting for the world to offer it again ("" none); `tried` counts.
var pending := ""
var tried := 0
## The id tracked now ("" none), and whether it changed since the last `save_to`.
var tracked := ""
var dirty := false
var _mode := 1


## A saved key's tail for `id`: letters, digits, "_" and "-" only (ConfigFile keys).
static func clean(id: String) -> String:
	var out := ""
	for ch in id:
		out += ch if (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9") or ch == "_" or ch == "-" else "_"
	return out


## A pin can be kept across sessions if it is a fixed place. Food orders last for this session.
static func keepable(pin: Dictionary) -> bool:
	return not pin.is_empty() and str(pin.get("id", "")) != "" and pin.get("at", Vector2.INF) != Vector2.INF \
			and not (str(pin.get("group", "")) in Lines.MOVING) and str(pin.get("action", "")) == "" and not bool(pin.get("order", false))


## START reserves the place and, for a chapter, asks its friend to greet on arrival.
static func start_pin(place: Dictionary) -> Dictionary:
	var pin := place.merged({"taken": true})
	if str(place["group"]) == "story" and str(place["id"]).begins_with("start_"):
		pin["start_story"] = str(place["id"]).trim_prefix("start_")
	return pin


## The save's tracked id from `intro` ("" none): the first restorable "track_" key.
func load_from(intro: Dictionary) -> void:
	pending = ""
	_mode = 1
	for key: String in intro:
		if key.begins_with(KEY):
			var value := int(intro[key])
			if key.begins_with(KEY + STAND_PREFIX) and value not in [STAND_MAP_PIN, START_PIN]:
				continue
			pending = key.trim_prefix(KEY)
			_mode = START_PIN if value == START_PIN else _route_mode(pending)
			break
	tracked = pending
	tried = 0
	dirty = false


## Unpaused play time in milliseconds. Keep fractions so the hold lasts equally long at any frame rate.
var clock_ms := 0.0
## When the pin became a taken food order or bus tour on the play clock. -1 when neither is held.
var _order_ms := -1.0
const BOARDING_MS := 20000
var _boarding_ms := 0.0
var _was_tour := false


## Main advances the hold clock only while the game processes.
func tick(dt: float) -> void:
	clock_ms += dt * 1000.0


## A food order the player took on the phone is on its way (F's playtest 2026-12-10: a race offer
## popped up on the drive to the order): main.gd's `_free_block` holds the offers and calls for it as
## for an activity's run, and `hud.quest_on` gives the maps their focus, for Lines.ORDER_HOLD s at
## most (quest_lines.gd `order_holds`), so a forgotten order never silences the city.
func order_on(p: Dictionary) -> bool:
	return _order_ms >= 0.0 and Lines.order_holds(p, (clock_ms - _order_ms) / 1000.0)


## The player is on the way to work taken on the phone: a food order, or a bus tour ("tour"), which has no
## pickup card and gives the maps no focus. Other offers and calls wait, as long as for an order. At the bus
## the pin goes, and they wait BOARDING_MS more: a call due by then would take the button's place.
func holds_offers(p: Dictionary) -> bool:
	return order_on(p) or clock_ms < _boarding_ms or (_order_ms >= 0.0 and bool(p.get("tour", false)) and clock_ms - _order_ms < Lines.ORDER_HOLD * 1000.0)


## The pin changed (main.gd's `quest_pin` setter): a place that can be kept is tracked, anything
## else lets the track go. True when the saved key changed. A taken order starts its hold here.
## Bumped on every pin pick (also the same place again), so a route leg knows it is a new one.
var generation := 0


func pin(p: Dictionary) -> bool:
	generation += 1
	_boarding_ms = clock_ms + BOARDING_MS if _was_tour and p.is_empty() else 0.0
	_was_tour = bool(p.get("tour", false))
	_order_ms = clock_ms if bool(p.get("order", false)) or bool(p.get("tour", false)) else -1.0
	pending = ""
	var now := clean(str(p.get("id", ""))) if keepable(p) else ""
	var mode := START_PIN if now != "" and p.get("taken", false) else _route_mode(now)
	if now == tracked and mode == _mode:
		return false
	tracked = now
	_mode = mode
	dirty = true
	return true


## Writes the tracked id into `intro` (one key at most); wallet.gd saves the section.
func save_to(intro: Dictionary) -> void:
	for key: String in intro.keys():
		if key.begins_with(KEY):
			intro.erase(key)
	if tracked != "":
		intro[KEY + tracked] = _mode
	dirty = false


static func _route_mode(id: String) -> int:
	return STAND_MAP_PIN if id.begins_with(STAND_PREFIX) else 1


## One try at the saved id: the entry among `lists` (each an Array of quest entries) whose cleaned
## id it is, or {} (the world has not offered it yet or any more). It lets go after TRIES tries.
func resolve(lists: Array) -> Dictionary:
	if pending == "":
		return {}
	tried += 1
	for list: Array in lists:
		for e: Dictionary in list:
			if keepable(e) and clean(str(e["id"])) == pending:
				pending = ""
				return start_pin(e) if _mode == START_PIN else e
	if tried >= TRIES:
		pending = ""
	return {}


## The "?" marks as the registry takes them (`put_all(OWNER, ...)`): for each step of PLACED not
## ticked in `intro` whose place is in `places` (step -> map point) and not already `shown`
## (step -> true when a mark of its own is on the map: the garage's diamond).
static func unknown_marks(intro: Dictionary, places: Dictionary, shown: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in PLACED:
		var at: Vector2 = places.get(id, Vector2.INF)
		if intro.has(FirstSteps.KEY + id) or at == Vector2.INF or bool(shown.get(id, false)):
			continue
		out.append({"layer": MapMarkers.Layer.UNKNOWN, "at": at, "colour": COLOUR, "group": GROUP, "key": id,
				"extra": {"step": id}})
	return out


## The pin a tap on step `id`'s "?" offers: its place, the step's name, the vehicle's line.
static func entry_of(id: String, at: Vector2) -> Dictionary:
	var name: Array = FirstSteps.name_of(id)
	return Lines.entry("unknown_" + id, GROUP, Lines.Line.HELI if id == "heli" else Lines.Line.CAR, str(name[0]), str(name[1]), at, COLOUR)


## The teaser line of step `id` ([pl, en]; dialogue.json first_steps `unknown_<id>`).
static func teaser(id: String) -> Array:
	return FirstSteps.words("unknown_" + id)
