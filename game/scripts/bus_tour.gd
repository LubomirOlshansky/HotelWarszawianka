extends "res://scripts/activity.gd"
## OGÓREK: the sightseeing bus (docs/design/bus-tours.md; F 2026-12-25: "you drive, and a guide tells you about the
## houses"). Three stops in the city, each with an old bus and pani Lucyna. The player takes the wheel and follows the
## line on the road (road_ribbon.gd); she talks about each house as it comes on screen, whose foot glows meanwhile; on
## the lit stretches the passengers take pictures if the bus is slow; at each circle she makes a claim and the player
## says whether it is true. Nothing fails: hits cost stars, stars are the tip.
##
## An activity of the kit and a side job (`is_job`) with no call: it starts at its stop, or from the phone's OGÓREK app,
## which pins one. The routes are baked (tools/bake_bus_routes.py, data/bus_routes.json) from data/bus_tours.json, which
## holds every word she says; the short words around them are dialogue.json `bus_tour`. The bus is car.gd's own model
## "ogorek"; the player's car comes back wherever the tour ends. Saved: `wallet.keep.bus_tours`, {tour: [stars, times]}.
##
## Test starts: --bus-tour=stand[:ID] the car in the stop's circle; =go[:ID[:METRE]] a tour under way.

const TourWords := preload("res://scripts/dialogue.gd")
const Ribbon := preload("res://scripts/road_ribbon.gd")
const Ogorek := preload("res://scripts/ogorek.gd")
const Models := preload("res://scripts/models.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const QuestLines := preload("res://scripts/quest_lines.gd")
const WaySketch := preload("res://scripts/way_sketch.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Lang := preload("res://scripts/lang.gd")

const TOURS := "res://data/bus_tours.json"
const ROUTES := "res://data/bus_routes.json"
const WORDS := "bus_tour"
const KEEP := "bus_tours"
const PILL := "bus_tour"

enum Stage { NONE, DRIVE, ASK, STORY, LAST, BILL }

## The stop in the street: seen from, a yes within, and slower than.
const SPOT_SEEN := 150.0
const SPOT_NEAR := 9.0
const SPOT_LEFT := 26.0
const SPOT_KMH := 6.0
const SPOT_POLL := 0.25
const SPOT_R := 5.5

## The circles on the way: half the bus's length more than a car's.
const RING := 9.0
const STAND_KMH := 9.0
const STAND_S := 0.3
## A circle left this far behind (m) is skipped.
const PASSED := 45.0
## Off the way this far (m) the planner leads back to the next circle; on it again within BACK.
const OFF := 32.0
const BACK := 14.0
## The way back joins this far (m) past where the bus left it; after BACK_S s off it a button offers to put it there.
const REJOIN := 60.0
const BACK_S := 6.0
## In the queue at the lights before a circle: standing this near (m) for this long (s) is arriving.
const QUEUE := 20.0
const QUEUE_S := 1.5
const TICK := 0.1
const ROUTE_S := 0.5

## What she says: a line that would start this late (m) is dropped, the breath after each (s).
const LATE := 60.0
const LATE_FIRST := 95.0       # the first one waits for her good morning
## More about the same house, and small talk about the city, only while the next thing on the way is far enough: this
## many s at the bus's speed (at least TALK_MPS m/s) after the line would end. Small talk waits CALM s of silence.
const ROOM := 1.0
const TALK_MPS := 6.0
const CALM := 3.5
## "Find it": she describes a house ahead and the player taps it. A tap this near its walls (m) is on it.
const TAP_NEAR := 7.0
const TAP_ROUND := 13.0        # and round a thing with no walls of its own
const TAP_TOP := 60.0          # m: walls count to this height
const TAP_GAP := 0.6           # s between two taps
const BREATH := 0.9
const GLOW_IN := 0.5
const GLOW_OUT := 1.2
## The view on the road (m tall): one height for the whole way (F 2026-12-26: "the camera changes too sharply, I fly
## about"), and how far it leans to the house she talks about (m, across the screen and up it), LEAN_S s of ease.
const VIEW := 70.0
const VIEW_MOST := 5.0
const LEAN := Vector2(28.0, 8.0)
const LEAN_S := 1.8
## At a circle the view goes down to the place in SETTLE s and stands there at its own angle: PITCH degrees over the
## ground, `tall` m, from the side of the road or from `yaw`, turning SWAY degrees to and fro. It is back in LEAVE s.
const VIEW_STOP := 64.0
const PITCH := 30.0
const SETTLE := 2.6
const LEAVE := 2.0
const SWAY := 5.0
const SWAY_S := 24.0
const CARD_ASIDE := 0.38       # of the height: the card covers the right of the screen

const STARS := 5
const HIT := 3.0               # m/s lost: a hit the passengers feel
const HIT_KMH := 10.0
const HIT_GAP := 4.0            # one jam is one hit
const FLASH_KMH := 35.0
## Seconds the story stays whatever is tapped: its button stands where the answer's stood, and a double tap skipped it.
const READ_S := 0.8
const FLASHES := 3
const FLASH_S := 0.09
const SMOOTH := 900.0          # m without a hit: they say so once
const BOT_SPEED := 12.0

var bubbles: Control
var graph: RefCounted
var sfx: Node
var stage := Stage.NONE
var tours: Array = []
var stars := STARS
var flashes := 0
var right := 0
var asked := 0

var _words := {}
var _place_car: Callable
var _car_view: Callable
var _hour: Callable
var _flag := ""
var _world: Node3D
var _ribbon: Ribbon
var _tour := {}
var _m := 0.0
var _stop := 0
var _sight := 0
var _off := false
var _stand := 0.0
var _off_s := 0.0
var _circle := Vector3.ZERO    # the next circle on the way (`_target` is the way back while off it)
var _tick_t := 0.0
var _route_t := 0.0
var _kmh := 0.0
var _hit_t := 0.0
var _clean_m := 0.0
var _smooth_said := false
var _own := ""
var _first := true
var _claim := {}
var _verdict: Array = []  # the title of the story after an answer
var _photo := {}               # stretch -> flashes taken on it
var _flash: MeshInstance3D
var _flash_t := 0.0
var _bot_m := 0.0              # the test driver's own metre
## The camera: how much of it is the circle's own view (0 to 1), which circle's, how long it has stood there, the yaw it
## came from, and its lean on the road with the speed it leans at (m on the screen, across and up).
var _pose := 0.0
var _posed := {}
var _pose_t := 0.0
var _lean := Vector2.ZERO
var _lean_v := Vector2.ZERO
var _seek := {}                # the house to find, {} when none is asked for
var found := 0
var _calm := 0.0               # s of silence so far
var _talk := 0                 # her small talk: the next line, and how many are left
var _talks := 0
var _tap_t := 0.0
var _taps := {}                # sight -> how many of its lines the player's taps have brought
var _plain := 0
var _head := ""                # the speaker's line as shown, to take it down by

## The voice: what is being said, what waits, and the house that glows for it.
var _said := {}
var _left := 0.0
var _queue: Array[Dictionary] = []
var _lit := {}
var _glow := 0.0
var _turn := {}                # riders' lines: kind -> how many said

## The stop in the street the player is near.
var _spot := {}
var _spot_poll := 0.0
var _shown := false
var _parked: Node3D
var _guide: Node3D


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.bus_tour_flag)
	if _flag == "0" or ctx.graph == null or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "BusTour"
	tag = "bus_tour"
	is_job = true
	arrive = RING
	first_call = INF
	bubbles = ctx.bubbles
	graph = ctx.graph
	sfx = ctx.sfx
	car = ctx.car
	vehicle = ctx.vehicle
	_place_car = ctx.place_car
	_car_view = ctx.car_view
	_hour = ctx.hour
	autopilot = ctx.flags.autopilot
	log_on = _flag != ""
	_load()
	colour = Color(str(_words["colour"]))
	dark = Color(str(_words["dark"]))
	return true


## The tours with their baked ways: `way` the points, `m` its length.
func _load() -> void:
	_words = JSON.parse_string(FileAccess.get_file_as_string(TOURS))
	var routes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROUTES))
	for t: Dictionary in _words["tours"]:
		var r: Dictionary = routes[t["id"]]
		var way := PackedVector2Array()
		for i in range(0, r["p"].size(), 2):
			way.append(Vector2(r["p"][i], r["p"][i + 1]))
		var tour := {"id": str(t["id"]), "name": t["name"], "about": t["about"], "way": way, "m": float(r["m"]), "at": way[0], "stops": [], "sights": [], "talk": t.get("talk", [])}
		for i in t["stops"].size():
			tour["stops"].append((t["stops"][i] as Dictionary).merged({"m": float(r["stops"][i]), "ring": _points(r["glows"][i])}))
		for i in t["sights"].size():
			var s := (t["sights"][i] as Dictionary).merged(r["sights"][i], true)
			s["ring"] = _points(s.get("ring", []))
			tour["sights"].append(s)
		(tour["sights"] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["m"]) < float(b["m"]))
		tours.append(tour)


static func _points(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(0, flat.size(), 2):
		out.append(Vector2(flat[k], flat[k + 1]))
	return out


func setup(world: Node3D) -> void:
	super(world)
	_world = world
	hud.context_pressed.connect(func(who: String) -> void:
		if who == PILL and phase == Phase.RUN and _off:
			_m = _ribbon.nearest(_flat(car.global_position), _m, float(_stops()[_stop]["m"]) - RING * 2.0).x
			_put_on_way()
			_aim()
		elif who == PILL and phase == Phase.IDLE and not _spot.is_empty():
			hud.hide_pill()
			# The button is up to SPOT_POLL old: a helicopter that took off since then can't board.
			var v: Array = vehicle.call()
			if bool(v[2]) or Vector2(v[0].x, v[0].z).distance_to(_spot["at"]) > SPOT_NEAR:
				return
			intent = "meet"
			_offer())
	car.bumped.connect(_on_bump)


func joined(ctx: GameCtx) -> void:
	# The bus is longer than a car: the traffic and the walkers keep off all of it.
	if ctx.traffic != null:
		ctx.car.refitted.connect(ctx.traffic.fit_player)
	if ctx.life != null:
		ctx.car.refitted.connect(ctx.life.fit_car)
	_show_marks(_open())
	if _flag != "" and _flag != "1":
		get_tree().create_timer(1.5).timeout.connect(_test_start)


func _test_start() -> void:
	var parts := _flag.split(":")
	var tour := _by_id(parts[1]) if parts.size() > 1 else (tours[0] as Dictionary)
	var way: PackedVector2Array = tour["way"]
	var d := way[1] - way[0]
	_place_car.call(Vector3(way[0].x, _ground(way[0]), way[0].y), atan2(-d.x, -d.y))
	if parts[0] == "stand":
		return
	_spot = tour
	start()
	if parts.size() > 2:
		_m = float(parts[2])
		while _stop < _stops().size() - 1 and float(_stops()[_stop]["m"]) < _m:
			_stop += 1
		while _sight < _sights().size() and float(_sights()[_sight]["m"]) < _m:
			_sight += 1
		_queue.clear()
		_put_on_way()
		_aim()


func _by_id(id: String) -> Dictionary:
	for t: Dictionary in tours:
		if t["id"] == id:
			return t
	return tours[0]


func _stops() -> Array:
	return _tour["stops"]


func _sights() -> Array:
	return _tour["sights"]


func _w(key: String) -> Array:
	return TourWords.words(WORDS, key)


func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1]))


# --- the stops in the street, the maps and the phone -----------------------------------------------

func _open() -> bool:
	return _flag != "" or bool(opening_settled.call())


## False until Kebabulo's chapter is done or skipped: the phone then says so (phone_rules.gd `job_off`).
func tours_open() -> bool:
	return _open()


## [stars, times] of a tour so far.
func best(id: String) -> Array:
	var kept: Variant = wallet.keep.get(KEEP, {}) if wallet != null else {}
	var row: Variant = kept.get(id, [0, 0]) if kept is Dictionary else [0, 0]
	return [int(row[0]), int(row[1])] if row is Array and (row as Array).size() == 2 else [0, 0]


func _show_marks(on: bool) -> void:
	_shown = on
	if hud.get("markers") == null:
		return
	var marks: Array = []
	for t: Dictionary in tours if on else []:
		marks.append({"key": t["id"], "layer": MapMarkers.Layer.SERVICE, "at": t["at"], "colour": colour, "shape": MapIcons.POI_BUS,
				"group": tag, "extra": {"name": _pick(t["name"])}})
	hud.markers.put_all(tag, marks)


func _entry(t: Dictionary) -> Dictionary:
	return QuestLines.entry("bus_tour_%s" % t["id"], tag, QuestLines.Line.CAR, str(t["name"][0]), str(t["name"][1]), t["at"], colour)


func quest_entries() -> Array:
	return tours.map(_entry) if _shown else []


## The phone's OGÓREK: the nearest tour not driven yet, else the nearest. {} when there is none now.
func phone_offer(from: Vector2) -> Dictionary:
	# Not `_shown`: it waits for the next tick, and none comes while the phone is open (a chapter skipped there).
	if not _open() or phase != Phase.IDLE:
		return {}
	var sorted := tours.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var new_a: bool = best(a["id"])[1] == 0
		var new_b: bool = best(b["id"])[1] == 0
		return new_a if new_a != new_b else from.distance_squared_to(a["at"]) < from.distance_squared_to(b["at"]))
	var t: Dictionary = sorted[0]
	return {"entry": _entry(t), "name": t["name"], "far": [QuestLines.far_text(from, t["at"], true), QuestLines.far_text(from, t["at"], false)],
			"pay": int(_words["pay"]["first" if best(t["id"])[1] == 0 else "again"])}


func _idle_tick(dt: float) -> void:
	_spot_poll -= dt
	if _spot_poll > 0.0 or not vehicle.is_valid():
		return
	_spot_poll = SPOT_POLL
	if _open() != _shown:
		_show_marks(_open())
	var v: Array = vehicle.call()
	var p := Vector2(v[0].x, v[0].z)
	var near := {}
	if _shown and not bool(v[2]):
		for t: Dictionary in tours:
			if p.distance_to(t["at"]) < SPOT_SEEN:
				near = t
	# While the player is on something else its target stands alone in the street, unless this stop is that target.
	var focus: Variant = hud.get("quest_on")
	if not near.is_empty() and focus is Callable and (focus as Callable).is_valid() and bool((focus as Callable).call()):
		near = {}
	if near != _spot:
		_show_spot(near)
	var stands: bool = not near.is_empty() and p.distance_to(near["at"]) < SPOT_NEAR and float(v[1]) < SPOT_KMH
	if stands and str(start_blocker.call()) == "" and (hud.pill_shown(PILL) or hud.pill_free_for(PILL)):
		if not hud.pill_shown(PILL):
			var w := _w("pill")
			hud.show_pill(str(w[0]), str(w[1]), PILL)
	elif hud.pill_shown(PILL):
		hud.hide_pill()


## The parked bus on the kerb, the guide beside it and the circle in the lane; {} takes them away.
func _show_spot(t: Dictionary) -> void:
	_spot = t
	for n: Node3D in [_parked, _guide]:
		if n != null:
			n.queue_free()
	_parked = null
	_guide = null
	if _mark != null:
		_mark.visible = false
	if t.is_empty():
		return
	var way: PackedVector2Array = t["way"]
	var at := way[0]
	var d := (way[1] - way[0]).normalized()
	var side := Vector2(-d.y, d.x)
	set_mark(Vector3(at.x, _ground(at), at.y), SPOT_R, colour)
	var kerb := at + side * _kerb(at, d)
	var stand := kerb + side * 0.5 + d * 9.0
	_parked = Node3D.new()
	var meshes := Models.ogorek_meshes()
	for m in meshes:
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = Models.material()
		_parked.add_child(mi)
	_world.add_child(_parked)
	_parked.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(stand.x, _ground(stand), stand.y))
	var g := kerb + side * 1.2 + d * 2.0
	_guide = Beacon.new()
	_world.add_child(_guide)
	_guide.setup(colour, Color("#b8433a"))
	_guide.place(Vector3(g.x, _ground(g), g.y), 1.0, false, true)


## How far to the right of `at` the street ends.
func _kerb(at: Vector2, d: Vector2) -> float:
	var lane: Array = graph.snap(at, 8.0, d, false, true)
	if lane.is_empty():
		return 3.0
	var e: int = lane[0]
	var edge: Vector2 = graph.point_at(e, lane[2], graph.lane_offset(e, graph.e_lanes[e] - 1) + graph.e_lw[e] * 0.5)
	return clampf((edge - at).dot(Vector2(-d.y, d.x)), 1.5, 12.0)


func _offer_card() -> Dictionary:
	var t := _spot
	var body := []
	var row := best(t["id"])
	for lang in 2:
		var text := "%s\n%s" % [t["about"][lang], str(_w("facts")[lang]) % [("%.1f" % (float(t["m"]) / 1000.0)).replace(".", "," if lang == 0 else "."), t["stops"].size()]]
		body.append(text + (" · " + star_text(row[0]) if row[1] > 0 else ""))
	return {"title": [str(t["name"][0]).to_upper(), str(t["name"][1]).to_upper()], "body": body}


## The offer with the way drawn on it.
func _offer() -> void:
	super()
	if phase == Phase.OFFER and hud.has_method("set_card_art"):
		var art := WaySketch.new()
		art.setup(_spot["way"], colour, float(hud.pt))
		for s: Dictionary in _spot["stops"]:
			art.dots.append((_spot["way"] as PackedVector2Array)[mini(int(float(s["m"]) / 4.0), _spot["way"].size() - 1)])
		hud.set_card_art(art, true)


static func star_text(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(STARS - n)


# --- the tour --------------------------------------------------------------------------------------

func _begin() -> void:
	var t := _spot
	_show_spot({})
	_spot_poll = 0.0
	if hud.pill_shown(PILL):
		hud.hide_pill()
	_tour = t
	stage = Stage.DRIVE
	_m = 0.0
	_stop = 0
	_sight = 0
	_off = false
	_stand = 0.0
	_clean_m = 0.0
	_smooth_said = false
	stars = STARS
	_hit_t = 0.0
	flashes = 0
	right = 0
	asked = 0
	found = 0
	_seek = {}
	_calm = 0.0
	_talks = (t["talk"] as Array).size()
	_talk = best(t["id"])[1] * 4
	_pose = 0.0
	_posed = {}
	_lean = Vector2.ZERO
	_lean_v = Vector2.ZERO
	_photo = {}
	_taps = {}
	_queue.clear()
	_said = {}
	_left = 0.0
	_lit = {}
	_glow = 0.0
	_first = best(t["id"])[1] == 0
	if _ribbon == null:
		_ribbon = Ribbon.new()
		_ribbon.colour = colour
		_world.add_child(_ribbon)
	_ribbon.lay(t["way"], _ground(t["at"]), map.drive_height)
	_own = car.model
	hud.hold_zoom(true)  # the tour has its own view: − and + would do nothing
	car.set_model("ogorek")
	_put_on_way()
	sfx.play("door_swish")
	var now: float = _hour.call() if _hour.is_valid() else 12.0
	_say_later(_guide_name(), _w("hello" if now >= 5.0 and now < 18.0 else "evening"))
	_say_later(_guide_name(), _w("tap"))
	_aim()


## The bus on the way at metre `_m`, facing along it.
func _put_on_way() -> void:
	var s := _ribbon.spot(_m)
	var d: Vector2 = s[1]
	_place_car.call(s[0], atan2(-d.x, -d.y))
	car.reset_motion()
	_off = false
	_off_s = 0.0
	if hud.pill_shown(PILL):
		hud.hide_pill()


func _aim() -> void:
	var s := _ribbon.spot(float(_stops()[_stop]["m"]))
	set_target(Vector2(s[0].x, s[0].z), false, s[0], RING)
	_target.y = s[0].y
	_circle = _target
	_stand = 0.0
	_route_t = 0.0


func _run_tick(dt: float) -> void:
	var v: Array = vehicle.call()
	_kmh = float(v[1])
	_hit_t -= dt
	_voice(dt)
	match stage:
		Stage.LAST:
			if _left <= 0.0 and _queue.is_empty():
				_bill()
			return
		Stage.DRIVE:
			_drive(v[0], dt)


func _drive(at: Vector3, dt: float) -> void:
	# In the circle, standing.
	var stop: Dictionary = _stops()[_stop]
	var far := Vector2(at.x - _circle.x, at.z - _circle.z).length() if absf(at.y - _circle.y) < 4.0 else INF
	_stand = _stand + dt if far < QUEUE and _kmh < STAND_KMH else 0.0
	if _stand > (STAND_S if far < RING else QUEUE_S):
		_arrived(stop)
		return
	if _off:
		_off_s += dt
		if _off_s > BACK_S and not hud.pill_shown(PILL) and hud.pill_free_for(PILL):
			var w := _w("back")
			hud.show_pill(str(w[0]), str(w[1]), PILL)
	_tick_t -= dt
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	_follow(Vector2(at.x, at.z))
	if float(stop["m"]) < _m - PASSED and _stop < _stops().size() - 1:
		_log("stop %s skipped" % stop["id"])
		_say_later(_guide_name(), _words["skip"])
		_stop += 1
		_aim()
	_photos()
	if not _seek.is_empty() and _m > float(_seek["by"]):
		_found(false)
	_show(at)


## Where the bus is on the way. Off it the line stays where it is, and the planner leads to the next circle.
func _follow(p: Vector2) -> void:
	var here := _ribbon.nearest(p, _m - 25.0, _m + 70.0)
	if here.y > (BACK if _off else OFF):
		here = _ribbon.nearest(p, _m, _tour["m"])  # a shortcut: anywhere further on
	var off := here.y > (BACK if _off else OFF)
	if off != _off:
		_off = off
		_route_t = 0.0
		if off:
			# target_route.gd draws its own way, to where the line goes on: the next circle can be streets away.
			hud.clear_minimap_route(tag)
			var back := _ribbon.spot(minf(_m + REJOIN, float(_stops()[_stop]["m"])))
			_off_s = 0.0
			_riders("off")
			set_target(_flat(back[0]), false, back[0], SPOT_R)
			_target.y = back[0].y
		else:
			if hud.pill_shown(PILL):
				hud.hide_pill()
			_aim()
	if off:
		return
	_clean_m += maxf(here.x - _m, 0.0)
	_m = maxf(here.x, _m - 1.0)
	if _clean_m > SMOOTH and not _smooth_said:
		_smooth_said = true
		_riders("smooth")


## The line, the minimap's route and the status line.
func _show(at: Vector3) -> void:
	var stop_m: float = _stops()[_stop]["m"]
	var stretches: Array[Vector2] = []
	var hint := ["", ""]
	for s: Dictionary in _sights():
		if s.has("photo"):
			var ph := Vector2(s["photo"][0], s["photo"][1])
			if _m < ph.y and ph.x < _m + 130.0:
				stretches.append(ph)
				if _m > ph.x - 70.0:
					hint = _w("slow")
	# While she asks for a house there is no other job, and no hint holds up her question, or her answer to a tap.
	if not _seek.is_empty():
		hint = _w("find")
	if _left > 0.0 and str(_said.get("kind", "")) in ["find", "tap", "got"]:
		hint = ["", ""]
	_ribbon.show_line(_m, stop_m, 0.7 if _glow > 0.5 else 1.0, stretches)
	_route_t -= TICK
	if _route_t <= 0.0 and not _off:
		_route_t = ROUTE_S
		var pts := PackedVector2Array([Vector2(at.x, at.z)])
		for i in range(_ribbon.metres.bsearch(_m), _ribbon.way.size()):
			if _ribbon.metres[i] > stop_m:
				break
			pts.append(_ribbon.way[i])
		pts.append(Vector2(_target.x, _target.z))
		publish_route(pts, colour, tag, PackedInt32Array(), target_position())
	var left := maxf(stop_m - _m, 0.0) if not _off else Vector2(at.x - _target.x, at.z - _target.z).length()
	status(_pick(_stops()[_stop]["name"] if not _off else _w("way_back")), star_text(stars), "%d m" % roundi(left), hint, clampf(_m / float(_tour["m"]), 0.0, 1.0),
			Color(0, 0, 0, 0), "%d/%d" % [_stop + 1, _stops().size()])


# --- the photos ---------------------------------------------------------------------------------------

func _photos() -> void:
	for i in _sights().size():
		var s: Dictionary = _sights()[i]
		if not s.has("photo") or _m < float(s["photo"][0]) or _off:
			continue
		var share := (_m - float(s["photo"][0])) / (float(s["photo"][1]) - float(s["photo"][0]))
		var row: Array = _photo.get(i, [0, 0])  # [chances gone, flashes]
		if row[0] > FLASHES:
			continue
		if share < 1.0:
			var due := int(share * FLASHES) + 1
			if due > row[0]:
				row[0] = due
				if _kmh < FLASH_KMH:
					row[1] += 1
					flashes += 1
					_flash_now()
		else:
			_log("photo %s: %d" % [s["id"], row[1]])
			if row[1] >= 2 and stars < STARS:
				stars += 1
				hud.cue("ping")
			if row[0] > 0:  # else the bus came in past it: nobody had the time to look
				_riders("photo" if row[1] > 0 else "miss")
			row[0] = FLASHES + 1
		_photo[i] = row


## The passengers' cameras: white squares behind the windows for a moment. With Calm on, only the click.
func _flash_now() -> void:
	sfx.play("phone_shutter")
	if Access.calm:
		return
	if _flash == null:
		_flash = MeshInstance3D.new()
		_flash.mesh = _flash_mesh()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color.WHITE
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_flash.material_override = mat
		_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		car.add_child(_flash)
	_flash.visible = true
	_flash_t = FLASH_S


static func _flash_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		for z: float in [-2.0, -0.3, 1.6]:
			var x := side * (Ogorek.HALF.x + 0.05)
			for q: Array in [[Vector3(x, 1.5, z), Vector3(0, 0.3, 0)], [Vector3(side * 0.82, 2.76, z + 0.5), Vector3(-side * 0.22, 0.12, 0)]]:
				var up: Vector3 = q[1]
				var along := Vector3(0, 0, 0.3)
				for v: Vector3 in [q[0] - along - up, q[0] + along - up, q[0] + along + up, q[0] - along - up, q[0] + along + up, q[0] - along + up]:
					st.add_vertex(v)
	return st.commit()


# --- the voice -------------------------------------------------------------------------------------------

func _guide_name() -> String:
	return str(_words["guide"])


## A line waits its turn. `sight`: the house that glows while it is said.
func _say_later(who: String, line: Array, sight := {}, kind := "") -> void:
	_queue.append(_line(who, line, sight, kind))


func _line(who: String, line: Array, sight := {}, kind := "") -> Dictionary:
	return {"kind": kind, "who": who, "line": line, "sight": sight, "tint": colour if who == _guide_name() else Color("#9fd3ff")}


## The next line of the passengers' `kind`, in turn.
func _riders(kind: String) -> void:
	var lines: Array = _words["riders"][kind]
	var n := int(_turn.get(kind, 0))
	_turn[kind] = n + 1
	_say_later(_pick(_w("riders")), lines[n % lines.size()], {}, kind)


## One voice at a time: what waits first, then the next house on the way, then more about the last one, then small talk.
func _voice(dt: float) -> void:
	_left -= dt
	if _said.has("sight") and not (_said["sight"] as Dictionary).is_empty():
		_lit = _said["sight"]
	_glow = move_toward(_glow, 1.0 if _left > BREATH and not _lit.is_empty() and _said.get("sight", {}) == _lit and str(_said["kind"]) != "find" else 0.0,
			dt / (GLOW_IN if _left > BREATH else GLOW_OUT))
	if stage in [Stage.ASK, Stage.STORY]:
		_glow = 1.0  # the place the view stands at
	_ribbon.show_ring(_lit.get("ring", PackedVector2Array()), _glow, map.ground_height)
	if _left > 0.0:
		return
	var last := _said
	_said = {}
	if stage == Stage.DRIVE and not _off:
		if _queue.is_empty():
			_next_sight()
		if _queue.is_empty() and _seek.is_empty():
			_go_on(last, dt)
	if _queue.is_empty():
		return
	_calm = 0.0
	_speak(_queue.pop_front())


## The next house of the tour, if the bus has come to it and not long passed it.
func _next_sight() -> void:
	while _seek.is_empty() and _sight < _sights().size() and float(_sights()[_sight]["m"]) <= _m:
		var s: Dictionary = _sights()[_sight]
		_sight += 1
		if _m - float(s["m"]) > (LATE if _sight > 1 else LATE_FIRST):
			_log("sight %s: too late" % s["id"])
			continue
		if s.has("find"):
			_seek = s
			_say_later(_guide_name(), s["find"], s, "find")
		else:
			_say_later(_pick(_w("riders")) if s.has("who") else _guide_name(), s["line"], s)
		return


## Nothing waits: more about the house she has just named, else, after a while, small talk, as long as it ends before the
## next thing on the way. At the lights or in a jam she so tells more, and a fast bus hears less.
func _go_on(last: Dictionary, dt: float) -> void:
	var s: Dictionary = last.get("sight", {})
	var more: Array = s.get("more", []) if str(last.get("kind", "")) in ["", "more", "found"] else []
	var n := int(last.get("part", 0))
	if n < more.size() and _room(more[n]):
		var l := _line(_guide_name(), more[n], s, "more")
		l["part"] = n + 1
		_queue.append(l)
		return
	_calm += dt
	if _calm < CALM or _talks <= 0:
		return
	var talk: Array = _tour["talk"]
	var line: Array = talk[_talk % talk.size()]
	if _room(line):
		_talk += 1
		_talks -= 1
		_say_later(_guide_name(), line)


## Whether a line said now ends before the next house, photo or circle.
func _room(line: Array) -> bool:
	var next := float(_stops()[_stop]["m"])
	for i in range(_sight, _sights().size()):
		next = minf(next, float(_sights()[i]["m"]))
		break
	return next - _m > (Chatter.read_time(_pick(line)) + ROOM) * maxf(_kmh / 3.6, TALK_MPS)


func _speak(l: Dictionary) -> void:
	_said = l
	var text := _pick(_said["line"])
	var sight: Dictionary = _said["sight"]
	var quiet: float = 3.0 if bool(sight.get("quiet", false)) else 0.0
	_said["took"] = Chatter.read_time(text)
	_left = float(_said["took"]) + BREATH + quiet
	# Whose line it is, and while a house glows its name and side: "Pani Lucyna · po lewej: Hotel Polonia".
	_said["head"] = str(_said["who"])
	if sight.has("name") and str(_said["kind"]) != "find" and stage == Stage.DRIVE:
		var side := int(sight.get("side", 0))
		_said["head"] += " · " + ("" if side == 0 else _pick(_w("right" if side > 0 else "left")) + " ") + _pick(sight["name"])
	_head = str(_said["head"])
	if str(_said["kind"]) in ["find", "tap", "got"] and stage == Stage.DRIVE:
		_show(car.global_position)  # its hint goes first: one message at a time
	bubbles.say(car, _head, str(_said["line"][0]), str(_said["line"][1]), float(_said["took"]), _said["tint"], 4.4, Chatter.QUEST, "bus_tour")
	_log("%s: %s" % [_said["head"], text])


## The line that is up, off the screen.
func _hush() -> void:
	if _head != "":
		bubbles.forget(_head)
	_head = ""


## A hit: a star less, a passenger's word, and the guide picks her thread up again.
func _on_bump(_collider: Object, speed: float) -> void:
	if phase != Phase.RUN or stage != Stage.DRIVE or speed < HIT or _kmh < HIT_KMH or _hit_t > 0.0:
		return
	_hit_t = HIT_GAP
	_clean_m = 0.0
	if stars > 1:
		stars -= 1
	hud.cue("fail")
	var cut := _said if _left > BREATH and str(_said.get("who", "")) == _guide_name() else {}
	if bool((cut.get("sight", {}) as Dictionary).get("quiet", false)):
		return  # nobody talks over this one
	var half_said: bool = not cut.is_empty() and _left < float(cut["took"]) * 0.5 + BREATH
	var waiting := _queue.filter(func(l: Dictionary) -> bool: return not l["kind"] in ["bump", "lost"])
	_queue.clear()
	_left = 0.0
	_hush()
	_riders("bump")
	if not cut.is_empty():
		var lost: Array = _words["lost"]
		_say_later(_guide_name(), lost[int(_turn["bump"]) % lost.size()], {}, "lost")
		if not half_said:
			_say_later(_guide_name(), cut["line"], cut["sight"])
	_queue.append_array(waiting)


# --- the circles ------------------------------------------------------------------------------------------

func _arrived(stop: Dictionary) -> void:
	_m = maxf(_m, float(stop["m"]))
	_ribbon.hide_line()
	_hush()
	_queue.clear()
	_said = {}
	_left = 0.0
	_seek = {}
	_posed = stop
	_pose_t = 0.0
	hud.cue("checkpoint")
	sfx.play("door_swish")
	if hud.pill_shown(PILL):
		hud.hide_pill()
	hud.set_pedals_hidden(true)  # the bus is held, and the card needs their room beside the place
	_lit = stop
	_glow = 1.0
	_ribbon.show_ring(stop["ring"], _glow, map.ground_height)
	_log("stop %s" % stop["id"])
	if stop.has("claims"):
		var claims: Array = stop["claims"]
		_claim = claims[best(_tour["id"])[1] % claims.size()]
		stage = Stage.ASK
		hide_status()
		# A passenger's question is asked by a passenger; the buttons are two answers, or TRUE and MADE UP.
		card_face = _pick(_w("riders")) if _claim.has("who") else _guide_name()
		var two: Array = _claim.get("answers", [_w("true"), _w("false")])
		show_side_card(_upper(stop["name"]), _claim["claim"], PackedStringArray(["%s|%s" % two[0].slice(0, 2), "%s|%s" % two[1].slice(0, 2)]), 0.0, Color(0, 0, 0, 0), true)  # two like buttons: neither looks like the answer
		return
	stage = Stage.LAST
	hide_status()
	clear_target()
	_say_later(_guide_name(), stop["story"], stop)
	for l: Array in stop.get("more", []):
		_say_later(_guide_name(), l, stop)


static func _upper(pair: Array) -> Array:
	return [str(pair[0]).to_upper(), str(pair[1]).to_upper()]


func _card_pressed(index: int) -> void:
	match stage:
		Stage.ASK:
			var ok := (index == 0) == bool(_claim["true"])
			asked += 1
			if ok:
				right += 1
			hud.cue("checkpoint" if ok else "fail")
			stage = Stage.STORY
			var head := _w(("was_true" if bool(_claim["true"]) else "was_false")) if not _claim.has("answers") else ["", ""]
			var how := _w("hit" if ok else "miss")
			_verdict = [("%s %s" % [head[0], how[0]]).strip_edges(), ("%s %s" % [head[1], how[1]]).strip_edges()]
			_story_card()
			_riders("right" if ok else "wrong")
		Stage.STORY:
			if _t < READ_S:
				_story_card()
				return
			stage = Stage.DRIVE
			hud.set_pedals_hidden(false)
			_stop += 1
			_aim()
		Stage.BILL:
			finish()


func _story_card() -> void:
	card_face = _guide_name()
	var more: Array = _claim.get("more", _posed.get("more", [["", ""]])[0])
	var body := []
	for lang in 2:
		body.append(("%s\n\n%s" % [_claim["story"][lang], more[lang]]).strip_edges())
	show_side_card(_verdict, body, PackedStringArray(["%s|%s" % _w("drive_on")]))


## The autopilot answers right (`true`: the first of the two buttons is the answer).
func _auto_button() -> int:
	return 0 if stage != Stage.ASK or bool(_claim["true"]) else 1


func _bill() -> void:
	stage = Stage.BILL
	var pay: Dictionary = _words["pay"]
	var rows := [[_w("pay_tour"), int(pay["first"] if _first else pay["again"])], [_w("pay_stars"), int(pay["star"]) * stars],
			[_w("pay_photos"), int(pay["photo"]) * flashes], [_w("pay_quiz"), int(pay["quiz"]) * (right + found)]]
	var total := 0
	var lines: Array = []
	for r: Array in rows:
		total += r[1]
		if r[1] > 0:
			lines.append([r[0], Wallet.money(r[1])])
	var old := best(_tour["id"])
	var kept: Dictionary = (wallet.keep.get(KEEP, {}) as Dictionary).duplicate() if wallet.keep.get(KEEP, {}) is Dictionary else {}
	kept[_tour["id"]] = [maxi(stars, old[0]), old[1] + 1]
	wallet.hold_save()
	wallet.keep_set(KEEP, kept)
	pay_and_bank(total, int(pay["respect"]), tag)
	wallet.release_save()
	card_ticket = {"big": "+" + Wallet.money(total), "stars": star_text(stars), "lines": lines, "body": true, "width": 330.0}
	card_face = _guide_name()
	show_card(_upper(_tour["name"]), _w("bye_%s" % ("good" if stars >= 4 else "bad")), PackedStringArray(["%s|%s" % _w("done")]))
	_log("done: %d stars, %d flashes, %d of %d right, %d found, %d" % [stars, flashes, right, asked, found, total])


# --- the bus in the game's hands ------------------------------------------------------------------------------

func _tick(dt: float) -> void:
	_tap_t -= dt
	if phase == Phase.RUN:
		_camera(dt)
	if _flash_t > 0.0:
		_flash_t -= dt
		if _flash_t <= 0.0:
			_flash.visible = false


## The bus stands while a card or her last word holds it.
func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN or stage == Stage.DRIVE:
		return
	c.target_dir = Vector3.ZERO
	c.steer = 0.0
	c.throttle = 0.0
	c.nitro_on = false
	c.braking = true
	c.parked = true


## The camera's own ease: the lean on the road as on a soft spring, and the way down to a circle's view and back.
func _camera(dt: float) -> void:
	dt = minf(dt, 0.1)
	var stands := stage in [Stage.ASK, Stage.STORY, Stage.LAST, Stage.BILL]
	_pose_t += dt
	_pose = move_toward(_pose, 1.0 if stands else 0.0, dt / (SETTLE if stands else LEAVE))
	var want := Vector2.ZERO
	if stage == Stage.DRIVE and _left > 0.0 and not _off and (_said.get("sight", {}) as Dictionary).has("at") and str(_said["kind"]) != "find":
		var at: Array = _said["sight"]["at"]
		var across := _across()
		var to := Vector2(at[0], at[1]) - _flat(car.global_position)
		want = Vector2(to.dot(across), to.dot(Vector2(across.y, -across.x))).clamp(-LEAN, LEAN)
	var k := 2.0 / LEAN_S
	_lean_v += ((want - _lean) * k * k - _lean_v * 2.0 * k) * dt
	_lean += _lean_v * dt


## The screen's right on the ground: the lean is measured and laid on along it, whichever way the bus faces.
func _across() -> Vector2:
	var cam := get_viewport().get_camera_3d()
	return Vector2(cam.global_basis.x.x, cam.global_basis.x.z).normalized() if cam != null else Vector2.RIGHT


## Eased 0 to 1.
func _posed_share() -> float:
	return smoothstep(0.0, 1.0, _pose) if not _posed.is_empty() else 0.0


## The yaw (radians) a circle's place is looked at from: its own, else from the bus's side of it.
func _stop_yaw() -> float:
	var look: Array = _posed["look"]
	var from := _flat(car.global_position) - Vector2(look[0], look[1])
	return (deg_to_rad(float(_posed["yaw"])) if _posed.has("yaw") else atan2(from.x, from.y)) + deg_to_rad(SWAY) * sin(_pose_t * TAU / SWAY_S)


## One height on the road, leaning a little to the house she names; at a circle the place itself, left of the card.
func close_shot(focus: Vector3) -> Vector4:
	if phase != Phase.RUN:
		return super(focus)
	var tall := VIEW
	var across := _across()
	var by := across * _lean.x + Vector2(across.y, -across.x) * _lean.y
	var road := focus + Vector3(by.x, 0.0, by.y)
	var share := _posed_share()
	if share > 0.0:
		var look: Array = _posed["look"]
		var size := float(_posed.get("tall", VIEW_STOP))
		var yaw := _stop_yaw()
		var aside := Vector2(cos(yaw), -sin(yaw)) * size * CARD_ASIDE if stage != Stage.LAST else Vector2.ZERO
		road = road.lerp(Vector3(look[0] + aside.x, map.ground_height(look[0], look[1]) + float(look[2]), look[1] + aside.y), share)
		tall = lerpf(VIEW, size, share)
	var wide := clampf(tall / maxf(float(_car_view.call()) if _car_view.is_valid() else tall, 1.0), 0.3, VIEW_MOST)
	return Vector4(road.x, road.y, road.z, wide)


func turn_view(yaw: float, _from_above := false) -> float:
	var share := _posed_share() if phase == Phase.RUN else 0.0
	return rad_to_deg(lerp_angle(deg_to_rad(yaw), _stop_yaw(), share)) if share > 0.0 else yaw


func tilt() -> Vector3:
	return Vector3(float(_posed.get("pitch", PITCH)), _posed_share(), 1.0) if phase == Phase.RUN and not _posed.is_empty() else Vector3.ZERO


## At a circle the see-through window, which on the road opens on the car, would cut a hole in the place itself: it opens
## high up before the place, where nothing stands. A place with `front` has it on the ground that many metres before it.
func shows(pos: Vector3) -> Vector3:
	if phase != Phase.RUN or _posed_share() < 0.5:
		return pos
	var look: Array = _posed["look"]
	var yaw := _stop_yaw()
	var front := float(_posed.get("front", 150.0))
	var up := 0.0 if _posed.has("front") else front * tan(deg_to_rad(float(_posed.get("pitch", PITCH))))
	return Vector3(look[0] + sin(yaw) * front, map.ground_height(look[0], look[1]) + up, look[1] + cos(yaw) * front)


# --- a tap on a house --------------------------------------------------------------------------------------

## A tap on the city (main.gd `_on_tap`, through the director): the ray it is, and the landmark it meets ({} none, with
## its card's name and words). The house she asks for, a house of this tour, any other landmark of the city, or a plain one.
func tapped(origin: Vector3, dir: Vector3, info: Dictionary) -> bool:
	if phase != Phase.RUN:
		return false
	if stage != Stage.DRIVE or _tap_t > 0.0 or dir.y > -0.01:
		return true
	_tap_t = TAP_GAP
	if not _seek.is_empty():
		# The one she asks for is paid: a thing with no walls has to be tapped itself, not the pavement round it.
		if _hit(_seek, origin, dir, car.global_position.y, TAP_NEAR):
			_found(true)
			return true
		var no: Array = _w("not_that") if str(info.get("name", "")) != "" else _w("not_it")
		_answer([str(no[0]).replace("%s", str(info.get("name", ""))), str(no[1]).replace("%s", str(info.get("name", "")))], {})
		return true
	for i in _sights().size():
		var s: Dictionary = _sights()[i]
		if s.has("at") and _hit(s, origin, dir, car.global_position.y):
			# A house she has told of already: what she knows besides, a piece a tap.
			var lines: Array = [s["line"]] + s.get("more", [])
			var n: int = _taps.get(i, 1 if i < _sight else 0)
			_taps[i] = n + 1
			_answer(lines[n % lines.size()], s)
			return true
	if str(info.get("pl", "")) != "":
		var box: Rect2 = info["box"]
		var ring := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])
		var c := box.get_center()
		_answer([info["pl"], info["en"] if str(info["en"]) != "" else info["pl"]], {"at": [c.x, c.y], "ring": ring, "name": [info["name"], info["name"]]})
		return true
	var plain: Array = _words["plain"]
	_answer(plain[_plain % plain.size()], {})
	_plain += 1
	return true


## Her answer to a tap goes before all that waits; the line it cut is said again, unless most of it was out.
func _answer(line: Array, sight: Dictionary) -> void:
	if bool((_said.get("sight", {}) as Dictionary).get("quiet", false)) and _left > 0.0:
		return  # nobody talks over this one
	if not _said.is_empty() and _left > float(_said["took"]) * 0.5 + BREATH and not str(_said["kind"]) in ["tap", "talk", "more"]:
		_queue.push_front(_said)
	_hush()
	hud.cue("tick")
	_speak(_line(_guide_name(), line, sight, "tap"))


## The search is over: she tells what the house is, found or driven past.
func _found(ok: bool) -> void:
	var s := _seek
	_seek = {}
	_log("find %s: %s" % [s["id"], ok])
	_queue = _queue.filter(func(l: Dictionary) -> bool: return l["kind"] != "find")
	if ok:
		found += 1
		hud.cue("ping")
	_say_later(_pick(_w("riders")) if ok else _guide_name(), _w("found" if ok else "passed"), s if ok else {}, "got" if ok else "")
	_say_later(_guide_name(), s["line"], s, "found")
	if ok:
		_hush()
		_left = 0.0


## Whether a ray goes through the walls of a sight (its outline up to TAP_TOP, TAP_NEAR m generous), or within `round_m` of
## the foot of one without walls.
static func _hit(s: Dictionary, origin: Vector3, dir: Vector3, ground: float, round_m := TAP_ROUND) -> bool:
	var ring: PackedVector2Array = s.get("ring", PackedVector2Array())
	var at := Vector2(s["at"][0], s["at"][1])
	var y := ground + TAP_TOP
	while y >= ground:
		var p := origin + dir * ((origin.y - y) / -dir.y)
		var q := Vector2(p.x, p.z)
		if ring.size() >= 3:
			if Geometry2D.is_point_in_polygon(q, ring):
				return true
			for i in ring.size():
				if Geometry2D.get_closest_point_to_segment(q, ring[i], ring[(i + 1) % ring.size()]).distance_to(q) < TAP_NEAR:
					return true
		elif y < ground + 14.0 and q.distance_to(at) < round_m:
			return true
		y -= 2.0
	return false


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func target_arrow() -> bool:
	return _off or _m > float(_stops()[_stop]["m"]) + RING


## QUESTS and the full map name the tour under way.
func quest_name() -> Array:
	return _tour["name"] if phase == Phase.RUN else []


func grounded() -> Array:
	return _w("no_heli") if phase == Phase.RUN else []


## The tow truck brings the bus back onto the way, for a star.
func recover_player() -> bool:
	if phase != Phase.RUN:
		return false
	if stage == Stage.DRIVE:
		_put_on_way()
		_aim()
		stars = maxi(stars - 1, 1)
		var w := _w("towed")
		hud.toast(str(w[0]), str(w[1]))
	return true


func _quit_words() -> Array:
	return _w("quit")


## A test run's driver: along the way, slow where they take pictures, standing in every circle.
func drive_player() -> bool:
	if phase != Phase.RUN:
		return false
	var dt := get_process_delta_time()
	var go := BOT_SPEED
	for s: Dictionary in _sights():
		if s.has("photo") and _m > float(s["photo"][0]) - 10.0 and _m < float(s["photo"][1]):
			go = 7.0
	if stage != Stage.DRIVE or float(_stops()[_stop]["m"]) - _m < 1.0:
		go = 0.0
	_bot_m = clampf(_bot_m, _m - 2.0, _m + 4.0) + go * dt
	var s := _ribbon.spot(_bot_m)
	var d: Vector2 = s[1]
	car.collision_mask = 0
	car.global_position = s[0] + Vector3(0, 0.05, 0)
	car.rotation.y = atan2(-d.x, -d.y)
	car.vel = Vector3(d.x, 0.0, d.y) * go
	car.throttle = 0.0
	car.target_dir = Vector3.ZERO
	car.reset_physics_interpolation()
	return true


## However it ends: the player's own car where the bus stood.
func _ended() -> void:
	if stage == Stage.NONE:
		return
	stage = Stage.NONE
	_queue.clear()
	_said = {}
	if hud.pill_shown(PILL):
		hud.hide_pill()
	_hush()
	hud.hold_zoom(false)
	hud.set_pedals_hidden(false)
	hud.clear_minimap_route(tag)
	_ribbon.hide_line()
	_ribbon.show_ring(PackedVector2Array(), 0.0, map.ground_height)
	if _flash != null:
		_flash.visible = false
	if car.model == "ogorek":
		car.set_model(_own)
		car.reset_motion()
		if end_how == "done":
			var w := _w("car_back")
			hud.toast(str(w[0]), str(w[1]))
	_spot_poll = 1.0
