extends "res://scripts/activity.gd"
## Bar crawl (F's ask 2026-11-04, docs/design/bar-crawl.md): drive a company through three bars
## before they close. An activity of the kit (activity.gd): the call, the offer, the cards, the
## target, the ✕ and the end are the kit's; the crawl itself is here.
##
## **The call.** At night (20:00-04:00 on the game clock), with nothing else on, a group rings
## (GROUPS in data/bar_crawl.json: a hen party, a stag night, students after exams, a team after
## launch day): ODBIERZ / ODRZUĆ, then the route and its clock, JEDZIEMY! / NIE DZIŚ. The group
## waits at a kerb 250-600 m away (the dashed amber ring). The call has its own clock: so many
## seconds of free play at night (`call_in`), not of the session.
##
## **The crawl.** Once they are in, the clock runs: the sum of each leg's allowance (`leg_time`) and
## the stays. Three bars in a row (ROUTES: the existing parody fascias on Nowogrodzka, Mazowiecka,
## Wilcza, under the Powiśle viaduct, on the boulevard, the Party House, Praga and THE TAPCZAN on
## Sienkiewicza), each a stop
## ring at the kerb nearest its door. At the first two the group goes in for a round (STAY s) and
## you wait at the kerb: the stay counts down only within WAIT_R of the ring (drive off and the mood
## drops while they stand on the pavement). The third bar is the night's end: they stay there.
## The mood (0-100, starts at MOOD_START): a knock (the car's `bumped`) or a hard stop lowers it,
## smooth driving lifts it. Out of time: "ostatnie zamówienia", the crawl ends where it is and they
## pay for the bars they got to. ✕ gives up (they walk).
##
## **Pay** (`pay_for`): per bar reached, plus a tip by mood and an on-time bonus when all three
## were made. The rescue calls (missions.gd) wait while it runs (`rescue_calls` HOLD); nothing else starts
## from the offer card to the result card's close (the director, activities.gd).
##
## Cost: the crawl steps four times a second (TICK; the hard-stop rule is written for that step);
## one beacon; no new meshes.
##
## Flags (main.gd): --crawl-call (the group rings a second in, any hour), --crawl-route=ID,
## --crawl-group=ID, --crawl=0 (none of it), --crawl-log.

const Notebook := preload("res://scripts/notebook.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Rave := preload("res://scripts/rave.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const KebabStand := preload("res://scripts/kebab_stand.gd")
const KebabStandUi := preload("res://scripts/kebab_stand_ui.gd")

const DATA_PATH := "res://data/bar_crawl.json"
const COLOUR := Color("#ff8a3d")        ## the crawl's colour: last-orders orange
const PICK_COLOUR := Color("#ffc23a")   ## the group waiting (the rides' amber)
const BUBBLE := Color("#ffb070")

## The routes: id, the name on the card [pl, en], three stops. A stop is a storefront sign id
## (its [lat, lon] from Storefronts' tables, or the viaduct's game coordinates) or `ll` for a
## place without a sign table; `name` is what the HUD shows.
const ROUTES := [
	{"id": "klasyczna", "name": ["Klasyczna", "The Classic"], "stops": [
		{"sign": "nowo_kwarta", "name": "KWARTA"},
		{"sign": "maz_tygrys", "name": "TYGRYS JAZZ"},
		{"sign": "wil_muza", "name": "MUZA NA BIS"}]},
	{"id": "nad_woda", "name": ["Nad wodą", "By the River"], "stops": [
		{"sign": "maz_szkic", "name": "SZKIC NOCĄ"},
		{"sign": "via_qbar", "name": "Q-BAR POD WIADUKTEM"},
		{"ll": [52.2412, 21.0318], "name": "CUDAK NA BULWARZE"}]},
	{"id": "odwazni", "name": ["Dla odważnych", "For the Brave"], "stops": [
		{"sign": "wil_goraczka", "name": "GORĄCZKA PIĄTKOWA"},
		{"sign": "bar_newtwice", "name": "NEWTWICE"},
		{"sign": "maz_enklawka", "name": "ENKLAWKA"}]},
	{"id": "praga", "name": ["Na drugą stronę", "Over the River"], "stops": [
		{"sign": "nowo_schron", "name": "SCHRON PIWNY"},
		{"sign": "praga_swiat", "name": "ŚWIAT PO PRASKU"},
		{"sign": "praga_kufel", "name": "POD KUFLEM ZA ROGIEM"}]},
	# F (2026-11-24): THE TAPCZAN, the craft-beer pub on Sienkiewicza 4 (landmarks site `tapczan`),
	# its terrace at the kerb; then the craft taps of Nowogrodzka and Poznańska.
	{"id": "kraftowa", "name": ["Kraftowa", "The Craft Route"], "stops": [
		{"ll": [52.23438, 21.012551], "name": "THE TAPCZAN"},
		{"sign": "nowo_kraftownia", "name": "KRAFTOWNIA"},
		{"sign": "wil_macki", "name": "MACKI I KUFLE"}],
		# The night ends with a kebab "na ostro" at Kemal's 2D stand (docs/design/crawl-kebab.md).
		"kebab": {"sign": "kemal_kebab", "name": "KEBAB U KEMALA"}},
]

## The kebab stop (a route's `kebab`): the stand, the sauce they mostly want ("na ostro": OSTRY,
## KEBAB_HOT_P of nights), and what the kebab pays on top of the bars (`kebab_pay`): złoty for their
## dish, their sauce and the pour (dry is a dry kebab, the jacket is sauce on the back seat), respect
## for the exact one well poured. The kebab leg has its own clock (`leg_time`), started at the last bar.
const KEBAB_STAND := "kemal"
const KEBAB_HOT := 2
const KEBAB_HOT_P := 0.7
const KEBAB_DISH := 15
const KEBAB_SAUCE := 10
const KEBAB_POUR := {"good": 5, "dry": -5, "jacket": -10}
const KEBAB_RESPECT := 10

## The call's window (wraps past midnight) and the free-play seconds before the first and the
## next call.
static var HOURS: Vector2 = Pacer.span("crawl", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("crawl", "first_call")
static var NEXT_CALL: Vector2 = Pacer.span("crawl", "next_call")
## A call that could not ring tries again this long after (s).
static var RETRY: float = Pacer.num("crawl", "retry")
const RING_LIFE := 25.0
## The pickup: a kerb this far from the player.
const PICK_FROM := 250.0
const PICK_TO := 600.0
## Stopping: within R m of the ring, under STOP_KMH, for HOLD s.
const PICK_R := 7.0
const BAR_R := 9.0
const STOP_KMH := 9.0
const HOLD := 0.8
## The stay inside a bar (s), counted while the car is within WAIT_R m of the ring.
const STAY := 15.0
const WAIT_R := 30.0
## The clock per leg: the straight distance x DETOUR at LEG_SPEED m/s, plus LEG_SLACK s.
const DETOUR := 1.6
const LEG_SPEED := 10.0
const LEG_SLACK := 20.0
## Mood: the start, a knock (over BUMP_SPEED m/s; once per BUMP_GAP s), a hard stop (a drop of
## BRAKE_KMH km/h in one 0.25 s tick from over 20 km/h), smooth driving (+CALM per CALM_EVERY s over
## 15 km/h), waiting away from the bar (per s).
const MOOD_START := 70.0
const BUMP_SPEED := 2.0
const BUMP_GAP := 1.0
const BUMP_MOOD := 7.0
const BRAKE_KMH := 9.0
const BRAKE_MOOD := 3.0
const CALM := 1.0
const CALM_EVERY := 8.0
const AWAY_MOOD := 1.5
const LATE_AT := 45.0
## The group talks every TALK_GAP s in the car (the leg's line first).
const TALK_GAP := Vector2(12.0, 18.0)
## Pay: per bar, the tip at full mood, the on-time bonus; respect per bar and for a happy finish.
const PER_BAR := 35
const TIP := 60
const ON_TIME := 40
const RESPECT_BAR := 10
const RESPECT_HAPPY := 20
const RESULT_LIFE := 14.0
const TICK := 0.25

## The run's stages (the kit's phases come before them: idle, the call, the offer).
enum Stage { PICKUP, DRIVE, WAIT, RESULT, COUNTER }

var bubbles: Control
var graph: LaneGraph
var origin := [52.234, 21.024]
## The call's timer runs (off in test runs but for the flags).
var auto := true
## --crawl-route / --crawl-group: the next crawl's.
var force_route := ""
var force_group := ""
## A check's seed for the groups, routes and kerbs it draws; -1: a new one every run.
var rng_seed := -1

var stage := Stage.PICKUP
## Seconds of free play at night until the group rings.
var call_in := 0.0
## The routes found on this map: ROUTES' entries with stops: [{name, at: kerb}] (all three found).
var routes: Array[Dictionary] = []
var groups: Array = []
## The crawl now: the route and group (indices), the pickup kerb, the bar reached next (0..2).
var route := -1
var group := -1
var pickup := {}
var bar := 0
var mood := MOOD_START
var time_left := 0.0
var stay_left := 0.0
var crawls := 0
var last_pay := {}
## On the kebab leg (after the last bar of a route with a `kebab` stop), and the night's order
## (dish, sauce) for the stand.
var kebab_leg := false
var kebab_wish := Vector2i(-1, -1)
## (bool) -> void: the city's 3D drawn or not while the stand is up (GameCtx.city_drawn).
var city_drawn: Callable
var _stand_ui: KebabStandUi

var _rng := RandomNumberGenerator.new()
## The step's clock, and the step that is due this frame (s; 0: none).
var _step_t := 0.0
var _due := 0.0
## The vehicle at the step that is due: position, km/h.
var _at := Vector3.ZERO
var _kmh := 0.0
var _hold_t := 0.0
var _talk_t := 0.0
var _said_leg := -1
var _said_late := false
var _bump_t := 0.0
var _calm_t := 0.0
var _last_kmh := 0.0


func _init() -> void:
	tag = "crawl"
	colour = COLOUR
	rescue_calls = RescueCalls.HOLD  # the rescue calls wait for the crawl and go on after it (the director)
	dark = Color("#2a2320")
	card_life = RING_LIFE
	clock = func() -> float: return 22.0


func setup(world: Node3D) -> void:
	super.setup(world)
	if rng_seed >= 0:
		_rng.seed = rng_seed
	else:
		_rng.randomize()
	call_in = _rng.randf_range(FIRST_CALL.x, FIRST_CALL.y)
	groups = load_groups()
	if graph != null:
		routes = find_routes(graph, map, origin)
	var names := PackedStringArray()
	for r in routes:
		names.append(String(r["id"]))
	_log("%d routes (%s), %d groups; first call in %.0f s" % [routes.size(), ", ".join(names), groups.size(), call_in])


## Its wiring (TD-4 b, once main.gd's `_build_crawl`): none with --no-traffic or --crawl=0.
## --crawl-route=ID and --crawl-group=ID pick the night, --crawl-log prints it.
func install(ctx: GameCtx) -> bool:
	if ctx.traffic == null or ctx.graph == null or ctx.flags.crawl_flag == "0":
		return false
	super(ctx)
	run_hours = HOURS
	name = "BarCrawl"
	bubbles = ctx.bubbles
	graph = ctx.graph as LaneGraph
	origin = ctx.data.get("origin", [52.234, 21.024])
	log_on = ctx.flags.crawl_log
	auto = ctx.flags._crawl_auto
	autopilot = ctx.flags.autopilot
	force_route = ctx.flags.crawl_route
	force_group = ctx.flags.crawl_group
	vehicle = ctx.vehicle
	clock = ctx.hour
	city_drawn = ctx.city_drawn
	car = ctx.car
	return true


## The car's bumps shake the group (`on_bump`); --crawl=call (or --crawl-call) rings a second into
## the drive, at any hour.
func joined(ctx: GameCtx) -> void:
	ctx.car.bumped.connect(func(_c: Object, speed: float) -> void: on_bump(speed))
	if ctx.flags.crawl_flag == "call":
		get_tree().create_timer(1.0).timeout.connect(func() -> void: ring())


# --- the rules (static: check_bar_crawl.gd runs them) -----------------------------------------

## The groups' table (data/bar_crawl.json), [] when missing.
static func load_groups() -> Array:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		return []
	var d: Variant = JSON.parse_string(f.get_as_text())
	return (d as Dictionary).get("groups", []) if d is Dictionary else []


## The call may come at this hour.
static func call_hours(hour: float) -> bool:
	return Rave.in_hours(hour, HOURS)


## A stop's point on the map (game x, z): its sign's [lat, lon] (or the viaduct's game point), or
## its own `ll`; Vector2.INF when unknown.
static func stop_point(stop: Dictionary, org: Array) -> Vector2:
	if stop.has("ll"):
		return Notebook.project(org, float(stop["ll"][0]), float(stop["ll"][1]))
	var id: String = stop.get("sign", "")
	if Storefronts.VIADUKT.has(id):
		return Storefronts.VIADUKT[id][0]
	for table: Dictionary in [Storefronts.NOWOGRODZKA, Storefronts.MAZOWIECKA, Storefronts.WILCZA,
			Storefronts.PRAGA, Storefronts.HYPE]:
		if table.has(id):
			var ll: Array = table[id]
			return Notebook.project(org, float(ll[0]), float(ll[1]))
	return Vector2.INF


## The routes on this map: each ROUTES entry with every stop's kerb (the nearest ground road
## within 120 m); a route missing a stop is left out.
static func find_routes(g: LaneGraph, m: Node3D, org: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r: Dictionary in ROUTES:
		var stops: Array = []
		for s: Dictionary in r["stops"]:
			var p := stop_point(s, org)
			if p == Vector2.INF:
				break
			var kerb := Rave.kerb_near(g, p, 120.0)
			if kerb.is_empty():
				break
			stops.append({"name": s["name"], "at": kerb})
		if stops.size() == (r["stops"] as Array).size():
			var e := r.duplicate(true)
			e["stops"] = stops
			e.erase("kebab")
			if r.has("kebab"):
				var kp := stop_point(r["kebab"], org)
				var kk := Rave.kerb_near(g, kp, 120.0) if kp != Vector2.INF else {}
				if not kk.is_empty():
					e["kebab"] = {"name": r["kebab"]["name"], "at": kk}
			out.append(e)
	return out


## The clock for one leg of `metres` straight (s).
static func leg_time(metres: float) -> float:
	return metres * DETOUR / LEG_SPEED + LEG_SLACK


## The whole crawl's clock: the legs from the pickup through the bars, and the stays at all but
## the last bar.
static func budget(points: Array) -> float:
	var t := 0.0
	for i in range(1, points.size()):
		t += leg_time((points[i - 1] as Vector2).distance_to(points[i]))
	return t + STAY * maxi(points.size() - 2, 0)


## What the kebab pays on top of the bars (pure): [zł, respect]. Their dish, their sauce and the
## pour (KEBAB_POUR); never under 0; respect only for the exact kebab, well poured.
static func kebab_pay(dish_ok: bool, sauce_ok: bool, pour: String) -> Array:
	var zl := (KEBAB_DISH if dish_ok else 0) + (KEBAB_SAUCE if sauce_ok else 0) + int(KEBAB_POUR.get(pour, 0))
	return [maxi(zl, 0), KEBAB_RESPECT if dish_ok and sauce_ok and pour == "good" else 0]


## The night's order (pure, from `rng`): a dish of `dishes`, and OSTRY KEBAB_HOT_P of nights, else
## one of the other `sauces`.
static func kebab_order(rng: RandomNumberGenerator, dishes: int, sauces: int) -> Vector2i:
	var d := rng.randi() % maxi(dishes, 1)
	if sauces <= 1 or rng.randf() < KEBAB_HOT_P:
		return Vector2i(d, mini(KEBAB_HOT, maxi(sauces - 1, 0)))
	var c := rng.randi() % (sauces - 1)
	return Vector2i(d, c if c < KEBAB_HOT else c + 1)


## [zł, respect] for `done` of `total` bars at `mood`, and whether all were made in time.
static func pay_for(done: int, total: int, m: float, on_time: bool) -> Array:
	var all := done >= total
	var zl := PER_BAR * done
	var respect := RESPECT_BAR * done
	if all:
		zl += roundi(TIP * clampf(m, 0.0, 100.0) / 100.0)
		if on_time:
			zl += ON_TIME
		if m >= 70.0:
			respect += RESPECT_HAPPY
	return [zl, respect]


## The mood's word on the status: [pl, en].
static func mood_word(m: float) -> Array:
	if m >= 80.0:
		return ["szampański", "sparkling"]
	if m >= 55.0:
		return ["wesoły", "cheerful"]
	if m >= 30.0:
		return ["tak sobie", "so-so"]
	return ["ponury", "gloomy"]


## m:ss
static func clock_text(s: float) -> String:
	var t := maxi(ceili(s), 0)
	return "%d:%02d" % [t / 60, t % 60]


# --- the call -----------------------------------------------------------------------------------

## Every frame: the crawl's step comes due four times a second, and while idle the call's own
## clock runs on it (the seconds of free play at night).
func _tick(dt: float) -> void:
	_due = 0.0
	_step_t += dt
	if _step_t < TICK:
		return
	_due = _step_t
	_step_t = 0.0
	_last_kmh = _kmh
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	_at = v[0]
	_kmh = v[1]
	_bump_t = maxf(_bump_t - _due, 0.0)
	if phase == Phase.IDLE and auto and _may_call() and _hours_now():
		call_in -= _due
		# Not again straight after its own call while another's waits (TD-3's variety): retry.
		if call_in <= 0.0 and not (_ring_turn() and ring()):
			call_in = RETRY


## The kit's session clock is not the crawl's: see `_tick`.
func _idle_tick(_dt: float) -> void:
	pass


func _may_call() -> bool:
	return bool(free_now.call()) and not routes.is_empty() and not groups.is_empty()


## By day too (game_time.gd `by_day`, F 2026-11-19): a yes jumps the clock to HOURS (`run_hours`).
func _hours_now() -> bool:
	return GameTime.may_call(HOURS, float(clock.call()))


## The group rings (--crawl-call too). False with no routes or groups, or unless idle.
func ring() -> bool:
	if routes.is_empty() or groups.is_empty() or phase != Phase.IDLE:
		return false
	group = _rng.randi() % groups.size()
	route = _rng.randi() % routes.size()
	for i in groups.size():
		if String(groups[i].get("id", "")) == force_group:
			group = i
	for i in routes.size():
		if String(routes[i]["id"]) == force_route:
			route = i
	return _ring_group()


func inbox_details() -> Dictionary:
	if group < 0 or route < 0:
		return {}
	return {"group": _group().get("id", ""), "route": routes[route]["id"]}


func ring_from_inbox(entry: Dictionary) -> bool:
	if phase != Phase.IDLE:
		return false
	var group_id := str(entry.get("group", ""))
	var route_id := str(entry.get("route", ""))
	if group_id == "" or route_id == "":
		return false
	var saved_group := groups.find_custom(func(g: Dictionary) -> bool: return g.get("id") == group_id)
	var saved_route := routes.find_custom(func(r: Dictionary) -> bool: return r.get("id") == route_id)
	if saved_group < 0 or saved_route < 0:
		return false
	group = saved_group
	route = saved_route
	return _ring_group()


func _ring_group() -> bool:
	_log("call: %s, route %s" % [_group().get("id", ""), routes[route]["id"]])
	return super.ring()


func _call_card() -> Dictionary:
	var n := _group_name()
	return {"who": String(n[0]) + "|" + String(n[1]),
			"about": ["Grupa na wieczór. Mówią wszyscy naraz.", "A night-out group. All talking at once."]}


## The offer: the route, its bars and the clock; the pickup kerb. {} when no kerb is found.
func _offer_card() -> Dictionary:
	if not _find_pickup():
		return {}
	var r: Dictionary = routes[route]
	var stops: Array = r["stops"]
	var bars := PackedStringArray()
	for s: Dictionary in stops:
		bars.append(String(s["name"]))
	var c: Array = _group().get("call", ["", ""])
	var body_pl := String(c[0]).replace("{route}", "„%s”" % r["name"][0]).replace("{bars}", str(stops.size()))
	var body_en := String(c[1]).replace("{route}", "\"%s\"" % r["name"][1]).replace("{bars}", str(stops.size()))
	var t := clock_text(budget(_points()))
	body_pl += " %s. Czas: %s." % [" → ".join(bars), t]
	body_en += " %s. Time: %s." % [" → ".join(bars), t]
	if r.has("kebab"):
		body_pl += " Potem kebab u Kemala!"
		body_en += " Then a kebab at Kemal's!"
	var n := _group_name()
	_log("offer: pickup at %d,%d, clock %s" % [roundi(pickup["at"].x), roundi(pickup["at"].z), t])
	return {"title": [String(n[0]), String(n[1])], "body": [body_pl, body_en], "face": String(n[1])}


## A kerb for the group to wait at, PICK_FROM..PICK_TO m from the player (wider if none).
func _find_pickup() -> bool:
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var from := Vector2((v[0] as Vector3).x, (v[0] as Vector3).z)
	pickup = Rave.kerb_ring(graph, from, PICK_FROM, PICK_TO, Vector2.ZERO, _rng)
	if pickup.is_empty():
		pickup = Rave.kerb_ring(graph, from, 120.0, PICK_TO * 1.5, Vector2.ZERO, _rng)
	return not pickup.is_empty()


func _refused(timed_out: bool) -> void:
	if timed_out:
		hud.toast("Nieodebrane połączenie: %s" % _group_name()[0], "Missed call: %s" % _group_name()[1])
	elif phase == Phase.RING:
		hud.toast("Odrzucono. Pojadą tramwajem. Głośno.", "Declined. They'll take the tram. Loudly.")
	else:
		hud.toast("„Trudno! Zamówimy kogoś z aplikacji. On na pewno nie zna barów.”", "\"Fine! We'll get someone off the app. He won't know the bars.\"")


# --- the crawl ----------------------------------------------------------------------------------

## JEDZIEMY!: the group waiting at the kerb (the dashed ring).
func _begin() -> void:
	if pickup.is_empty() and (route < 0 or group < 0 or not _find_pickup()):
		drop(false)  # started with no call before it and no kerb to be found
		return
	stage = Stage.PICKUP
	_hold_t = 0.0
	var side: Vector3 = pickup["side"]
	_beacon.recolour(PICK_COLOUR)
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.waving = true
	set_target(Vector2(pickup["at"].x, pickup["at"].z), true, Vector3(side.x, pickup["at"].y, side.z), PICK_R)
	hud.toast("Jedź po grupę", "Go and pick up the group")
	_log("accepted")


## Four times a second while the crawl is on (no card of its own up).
func _run_tick(_dt: float) -> void:
	if _due <= 0.0:
		return
	var dt := _due
	match stage:
		Stage.PICKUP:
			var p: Vector3 = pickup["at"]
			_status_to(_at, p, "Zatrzymaj się przy grupie", "Stop by the group", PICK_COLOUR, false)
			if _arrived(dt, _at, _kmh, p, PICK_R):
				_board()
		Stage.DRIVE, Stage.WAIT:
			time_left -= dt
			hud.tick_clock(time_left)
			_drive_mood(dt, _kmh)
			if time_left <= 0.0:
				_result(false)
				return
			if time_left < LATE_AT and not _said_late:
				_said_late = true
				_say(_group().get("late", []))
			if stage == Stage.DRIVE:
				_drive(dt, _at, _kmh)
			else:
				_wait(dt, _at)


## The kerb the car stops at (the ring stands on the pavement beside it), at the road's height.
func target_position() -> Vector3:
	if not has_target():
		return Vector3.INF
	return pickup["at"] if stage == Stage.PICKUP else _stop()["at"]["at"]


func target_colour() -> Color:
	return PICK_COLOUR if phase == Phase.RUN and stage == Stage.PICKUP else COLOUR


## No stop assist at the crawl's kerbs (as before the kit: the stop is the player's to make).
func stop_spot() -> Vector3:
	return Vector3.INF


## In the car: the clock starts.
func _board() -> void:
	bar = 0
	mood = MOOD_START
	time_left = budget(_points())
	_said_leg = -1
	_said_late = false
	_talk_t = 3.0
	_calm_t = 0.0
	_say(_group().get("board", []))
	_to_bar()
	_log("boarded: clock %s" % clock_text(time_left))


## The ring at the next bar.
func _to_bar() -> void:
	var k: Dictionary = _stop()["at"]
	var side: Vector3 = k["side"]
	_beacon.recolour(COLOUR)
	_beacon.pattern = Beacon.Pattern.SOLID
	_beacon.waving = false
	set_target(Vector2(k["at"].x, k["at"].z), false, Vector3(side.x, k["at"].y, side.z), BAR_R)
	stage = Stage.DRIVE
	_hold_t = 0.0


func _drive(dt: float, at: Vector3, kmh: float) -> void:
	_talk(dt)
	var to: Vector3 = _stop()["at"]["at"]
	var bar_name := String(_stop()["name"])
	_status_to(at, to, "Stań pod %s" % bar_name, "Pull up outside %s" % bar_name, COLOUR, true)
	if _arrived(dt, at, kmh, to, BAR_R):
		_log("bar %d (%s) at %s left, mood %.0f" % [bar + 1, _stop()["name"], clock_text(time_left), mood])
		if kebab_leg:
			_open_counter()
			return
		if bar >= (routes[route]["stops"] as Array).size() - 1:
			if routes[route].has("kebab"):
				_to_kebab()
			else:
				_result(true)
			return
		stage = Stage.WAIT
		stay_left = STAY
		_say_pick("in")


## Waiting at the kerb: the stay counts down near the bar, the mood drops away from it.
func _wait(dt: float, at: Vector3) -> void:
	var to: Vector3 = _stop()["at"]["at"]
	var d := Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z))
	var near := d <= WAIT_R
	if near:
		stay_left -= dt
	else:
		mood = maxf(mood - AWAY_MOOD * dt, 0.0)
	var hint := ["Czekaj przy krawężniku: są w %s" % _stop()["name"], "Wait at the kerb: they're in %s" % _stop()["name"]] if near \
			else ["Wracaj pod bar! Zaraz wyjdą", "Back to the bar! They're coming out"]
	status(_title(), clock_text(time_left), clock_text(stay_left), hint, 1.0 - stay_left / STAY)
	if stay_left <= 0.0:
		bar += 1
		_say_pick("out")
		_talk_t = 6.0
		_to_bar()


## Mood from the driving: hard stops and smooth cruising (the knocks come from `bumped`).
func _drive_mood(dt: float, kmh: float) -> void:
	if _last_kmh > 20.0 and _last_kmh - kmh > BRAKE_KMH:
		mood = maxf(mood - BRAKE_MOOD, 0.0)
	if kmh > 15.0:
		_calm_t += dt
		if _calm_t >= CALM_EVERY:
			_calm_t = 0.0
			mood = minf(mood + CALM, 100.0)


## The car hit something (car.gd `bumped`, main.gd wires it): only with the group in the car.
func on_bump(speed: float) -> void:
	if phase != Phase.RUN or not stage in [Stage.DRIVE, Stage.WAIT] or speed < BUMP_SPEED or _bump_t > 0.0:
		return
	_bump_t = BUMP_GAP
	mood = maxf(mood - BUMP_MOOD, 0.0)
	_say_pick("bump")


## The crawl ends: `made` true at the last bar, false when the clock ran out. The result card
## closes by itself (RESULT_LIFE) or with OK.
## On the kebab leg the bars were all made in time (locked at the last bar): out of its own clock
## the night ends made all the same, with no kebab (`kebab` "late"); after the stand, `kebab` is
## "good" or "bad" and `kp` its pay ([zł, respect], `kebab_pay`) on top.
func _result(made: bool, kebab := "", kp: Array = [0, 0]) -> void:
	if kebab_leg and not made:
		made = true
		kebab = "late"
	var total := (routes[route]["stops"] as Array).size()
	var done := total if made else bar
	var p := pay_for(done, total, mood, made)
	p = [int(p[0]) + int(kp[0]), int(p[1]) + int(kp[1])]
	last_pay = {"zl": p[0], "respect": p[1], "done": done, "total": total, "mood": roundi(mood), "on_time": made,
			"kebab_zl": int(kp[0])}
	if wallet != null and p[0] > 0:
		pay_result(p[0], p[1], "crawl")
	clear_target()
	hide_status()
	stage = Stage.RESULT
	crawls += 1
	var q: Array = _group().get("end_good" if made else "end_late", ["", ""])
	if kebab != "":
		# The kebab's line instead of the night's quote (the card stays its size).
		var k: Array = ["„Kemal już zamknął. Kebab jutro.”", "\"Kemal had closed. Kebab tomorrow.\""] if kebab == "late" \
				else _group().get("kebab_good" if kebab == "good" else "kebab_bad", ["", ""])
		q = ["„%s”" % k[0], "\"%s\"" % k[1]] if kebab != "late" else k
	var mw := mood_word(mood)
	var pl := "%s %d z %d barów, nastrój: %s. Za kurs %d zł, +%d szacunku." % [q[0], done, total, mw[0], p[0], p[1]]
	var en := "%s %d of %d bars, mood: %s. %d zł for the ride, +%d respect." % [q[1], done, total, mw[1], p[0], p[1]]
	if int(kp[0]) > 0:
		pl = pl.replace(" zł, +", " zł (kebab %d zł), +" % int(kp[0]))
		en = en.replace(" zł for the ride", " zł for the ride (kebab %d zł)" % int(kp[0]))
	last_pay["kebab"] = kebab
	var title := ["RAJD PO BARACH", "BAR CRAWL"] if made else ["OSTATNIE ZAMÓWIENIA", "LAST ORDERS"]
	show_card(title, [pl, en], PackedStringArray(["OK"]), RESULT_LIFE)
	hud.cue("win" if made else "fail")
	_log("end: %s, %d/%d bars, mood %.0f, +%d zł +%d respect" % ["made it" if made else "out of time", done, total, mood, p[0], p[1]])


## OK on the result card (or its life ran out).
func _card_pressed(_index: int) -> void:
	finish()


func _quit_words() -> Array:
	return ["Grupa idzie dalej pieszo. Śpiewając.", "The group walks on. Singing."]


## Back to free play: the calls back on, the next call later.
func _ended() -> void:
	_close_counter()
	kebab_leg = false
	kebab_wish = Vector2i(-1, -1)
	pickup = {}
	route = -1
	group = -1
	bar = 0
	_hold_t = 0.0
	call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)
	_log("next call in %.0f s" % call_in)


# --- helpers ----------------------------------------------------------------------------------

func _group() -> Dictionary:
	return groups[group] if group >= 0 and group < groups.size() else {}


func _group_name() -> Array:
	return _group().get("name", ["GRUPA", "THE GROUP"])


func _stop() -> Dictionary:
	return routes[route]["kebab"] if kebab_leg else (routes[route]["stops"] as Array)[bar]


## The pickup and the bars as game points (x, z), for the clock.
func _points() -> Array:
	var out: Array = [Vector2(pickup["at"].x, pickup["at"].z)]
	for s: Dictionary in routes[route]["stops"]:
		out.append(Vector2(s["at"]["at"].x, s["at"]["at"].z))
	return out


func _title() -> String:
	var r: Dictionary = routes[route]
	if kebab_leg:
		return "%s · KEBAB" % String(r["name"][0]).to_upper()
	return "%s · %d/%d" % [String(r["name"][0]).to_upper(), bar + 1, (r["stops"] as Array).size()]


# --- the kebab stop (docs/design/crawl-kebab.md) ------------------------------------------------

## Out of the last bar on a kebab route, at once: "Na kebab! Na ostro!". The bars are made (and in
## time); the kebab leg gets its own clock, the order is rolled and shouted in the car.
func _to_kebab() -> void:
	var from: Vector3 = _stop()["at"]["at"]  # the last bar's kerb (before `kebab_leg` turns `_stop` to Kemal's)
	kebab_leg = true
	var to: Vector3 = routes[route]["kebab"]["at"]["at"]
	time_left = leg_time(Vector2(from.x, from.z).distance_to(Vector2(to.x, to.z)))
	_said_late = false
	var n := (KebabStand.stand_of(KEBAB_STAND).get("dishes", []) as Array).size()
	var m := (KebabStand.stand_of(KEBAB_STAND).get("sauces", []) as Array).size()
	kebab_wish = kebab_order(_rng, n, m)
	_say(_group().get("kebab", []))
	_talk_t = 10.0
	_to_bar()
	_log("to the kebab: %s, the order %d/%d, %s on its clock" % [_stop()["name"], kebab_wish.x, kebab_wish.y, clock_text(time_left)])


## At Kemal's kerb: the 2D stand for the crew's order (their ticket, their tab), the world held
## (kebab_stand_ui.gd `hold_world`, the one copy); the clock stops while it is up. WYJDŹ: `_counter_done`.
func _open_counter() -> void:
	stage = Stage.COUNTER
	hide_status()
	if bubbles != null and bubbles.has_method("clear"):
		bubbles.clear()
	if _stand_ui == null:
		_stand_ui = KebabStandUi.new()
		_stand_ui.name = "KebabStand"
		var host: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
		host.add_child(_stand_ui)
		_stand_ui.finished.connect(_counter_done)
	_stand_ui.wire(hud, wallet, autopilot, log_on)
	_stand_ui.hold(car, hud, city_drawn)
	_stand_ui.open(KEBAB_STAND, false, kebab_wish, "crew")
	_log("the kebab counter: dish %d, hot, %s left" % [kebab_wish.x, clock_text(time_left)])


## WYJDŹ: the kebab's pay, then the night's end.
func _counter_done(r: Dictionary) -> void:
	_stand_ui.release()
	if phase != Phase.RUN or stage != Stage.COUNTER:
		return
	var dish_ok := int(r.get("dish", -1)) == kebab_wish.x
	var sauce_ok := int(r.get("sauce", -1)) == kebab_wish.y
	var pour := str(r.get("pour", "good"))
	var kp := kebab_pay(dish_ok, sauce_ok, pour)
	_log("the kebab: dish %s, sauce %s, pour %s: +%d zł, +%d respect" % [dish_ok, sauce_ok, pour, int(kp[0]), int(kp[1])])
	_result(true, "good" if int(kp[1]) > 0 else "bad", kp)


## The stand taken down with the run, any way it ends (`_ended`).
func _close_counter() -> void:
	if _stand_ui != null and _stand_ui.inside:
		_stand_ui.hide_now()


func _status_to(at: Vector3, to: Vector3, hint: String, hint_en: String, tint: Color, crawl: bool) -> void:
	var m := roundi(Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)))
	var title := _title() if crawl else String(_group_name()[0])
	var mw := mood_word(mood)
	var h := hint
	var h_en := hint_en
	if crawl:
		h = "%s · nastrój: %s" % [hint, mw[0]]
		h_en = "%s · mood: %s" % [hint_en, mw[1]]
	status(title, clock_text(time_left) if crawl else "", "%d m" % m, [h, h_en], _hold_t / HOLD, tint)


func _arrived(dt: float, at: Vector3, kmh: float, to: Vector3, r: float) -> bool:
	if Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)) <= r and kmh < STOP_KMH:
		_hold_t += dt
	else:
		_hold_t = 0.0
	if _hold_t >= HOLD:
		_hold_t = 0.0
		return true
	return false


## The leg's own line once per leg, then the odd repeat from the leg lines.
func _talk(dt: float) -> void:
	_talk_t -= dt
	if _talk_t > 0.0:
		return
	_talk_t = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
	var ride: Array = _group().get("ride", [])
	if ride.is_empty():
		return
	var leg := bar
	if _said_leg != leg and leg < ride.size():
		if _say(ride[leg]):
			_said_leg = leg


func _say_pick(lines_tag: String) -> void:
	var lines: Array = _group().get(lines_tag, [])
	if not lines.is_empty():
		_say(lines[_rng.randi() % lines.size()])


## A line over the car (the group is in it), through the chatter budget.
func _say(l: Array) -> bool:
	if bubbles == null or l.size() < 2:
		return false
	var anchor := func() -> Vector3:
		var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
		return v[0]
	var ok: bool = bubbles.say(anchor, String(_group().get("speaker", "")), String(l[0]), String(l[1]), 4.2, BUBBLE, 2.2)
	if ok:
		_log("says: %s" % l[1])
	return ok
