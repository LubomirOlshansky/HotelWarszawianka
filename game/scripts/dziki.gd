extends Node
## Wild boar families (dziki) walking the city's parks and the green by the river, mostly at dusk and
## night (F 2026-12-20: "boars that run round the city in little groups, in the parks, and scare
## people a bit"). Plan and review: /mnt/project-files/codex/2026-12-20-boars/ (slice 1).
##
## One family at a time near the player (a sow and two to six young by the quality tier, tiers.gd
## `boars`), on a park's own footpaths (found at load from the map's park areas round the sites in
## game/data/dziki.json, cut where the ground is under a deck or by the water). The sow walks, grazes
## and trots; the young follow her trail; one lags now and then and sprints after the rest. The car
## coming at them, or the horn (buses.gd HORN_GROUP), sends them off; a touch makes one hop aside and
## squeal. Nobody is hurt and nothing is paid (the tone rule). Walkers near them turn away or hop
## aside through pedestrians.gd's `startle` and `leap` (the people's owner keeps how).
##
## Drawn by one MultiMesh of boar_models.gd's toy boars (F 2026-12-23), whose shader walks them by
## the metres each one covers: one draw call while a family is out, none else. The rules are dziki_rules.gd
## (checked by check_dziki.gd); this script keeps the state and talks to the owners.

const Rules := preload("res://scripts/dziki_rules.gd")
const Buses := preload("res://scripts/buses.gd")
const Tiers := preload("res://scripts/tiers.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Weather := preload("res://scripts/weather.gd")
const CityLife := preload("res://scripts/city_life.gd")

## OFF none; AUTO by the hour and place; FORCE one at once out of view, whatever the hour; SHOW
## (shots) one at once on the path nearest the view, in sight.
enum { OFF, AUTO, FORCE, SHOW }

const DATA := "res://data/dziki.json"

## How often the family decides (s): state changes, the car, the walkers. Movement runs every frame.
const DECIDE := 0.125
## A new family is looked for this often (s) while none is out.
const LOOK := 1.0
## A family starts this far from the view's focus (m), out of the camera's view.
const START_NEAR := 45.0
const START_FAR := 130.0
## A site is in play when the focus is within its reach plus this (m).
const SITE_PAD := 120.0
## A family leaves (out of view) past this distance (m), or after LIFE s.
const GONE_M := 190.0
const LIFE := 150.0
## Seconds between families, and before the same site has one again.
const REST := 60.0
const SITE_REST := 360.0
## The walkers' reactions: a leap within LEAP_R of a trotting or fleeing family, else a turn within
## STARTLE_R; a line at most every LINE_GAP s (through the chatter budget).
const LEAP_R := 5.0
const STARTLE_R := 6.5
const LINE_GAP := 35.0
## A grunt or squeal at most every SOUND_GAP s.
const SOUND_GAP := 5.0
## The young: one lags for LAG_T s (min, max) about every LAG_EVERY s.
const LAG_T := Vector2(1.6, 2.8)
const LAG_EVERY := 14.0
## The tier's cap on animals when tiers.gd has none.
const BOARS := 5
## The most animals the drawing holds (tiers.gd `boars` stays under it).
const DRAW_MAX := 8
const BUBBLE := Color("#c9a26b")

## Set by main.gd before setup().
var map: Node
var dialogue: Node
var sfx: Node
## () -> Vector3: the view's focus.
var focus: Callable
## () -> Array: [position, km/h, flying, yaw, height over ground, velocity (Vector3)] (city_life.gd's).
var vehicle: Callable
## () -> int: time_of_day.gd look_mode (DAY, DAWN, DUSK, NIGHT).
var look: Callable
## () -> bool winter; () -> float rain 0..1.
var winter: Callable
var rain: Callable
## () -> bool: true while nothing ambient may start (the first-minutes guide).
var hold: Callable
## (p: Vector3, height: float) -> bool: on screen (traffic.gd on_screen).
var on_screen: Callable
## (at: Vector2, r: float) -> int and (at: Vector2, dir: Vector2, r: float) -> int: pedestrians.gd's.
var startle: Callable
var leap: Callable
var mode := AUTO
## --boar-site=ID: only this site (and a forced family starts there).
var site_only := ""
var log_on := false
var seed_value := 2012

## Counters for the checks and --boar-log.
var families := 0
var scares := 0
var touches := 0
var reactions := 0
var lines := 0
var spent_usec := 0

var _rng := RandomNumberGenerator.new()
## Per site: {id, name, at, r, w, routes: Array[PackedVector2Array], cums, heights}.
var _sites: Array[Dictionary] = []
var _site_rest: Dictionary = {}
var _rest := 0.0
var _look_t := 0.0
var _decide_t := 0.0
var _line_t := 0.0
var _sound_t := 0.0

## The family out now (empty when none).
var _fam: Array[Dictionary] = []
var _site := -1
var _route := -1
var _pts := PackedVector2Array()
var _cum := PackedFloat32Array()
var _hts := PackedFloat32Array()
var _s := 0.0
var _dir := 1
var _state := Rules.WALK
var _state_t := 0.0
var _age := 0.0
var _unseen := 0.0
var _trail := PackedVector3Array()
var _trail_last := Vector2.INF
var _pos := PackedVector2Array()
## The family's MultiMesh and its buffer, written in place: drawing allocates nothing per frame.
var _mm: MultiMesh
var _mmi: MultiMeshInstance3D
var _buf := PackedFloat32Array()
var _size := PackedFloat32Array()
var _hop := PackedVector2Array()
var _hop_t := PackedFloat32Array()
var _lag := -1
var _lag_t := 0.0
var _lag_next := 0.0
var _last_focus := Vector3.INF
var _heard := Vector3.INF


## Made and wired by main.gd right after city life (`m` is main): none without city life (its
## `vehicle`) or with --boars=off. It takes city life's load yield first (main.gd's `_build_*`
## lines are a ratchet, so main calls this in the yield's place) and its own at the end.
static func build(m: Node, data: Dictionary, world: Node3D) -> Node:
	await LoadYield.tick("_build_city_life")
	if m.life == null or m.flags.boars_flag == OFF:
		return null
	var d: Node = load("res://scripts/dziki.gd").new()
	d.name = "Dziki"
	d.map = m.map
	d.dialogue = m.dialogue
	d.sfx = m.sfx
	d.mode = m.flags.boars_flag
	d.site_only = m.flags.boar_site
	d.log_on = m.flags.boar_log
	d.focus = func() -> Vector3: return m.cam_focus
	d.vehicle = m.life.vehicle
	d.look = m.tod.look_mode
	d.winter = func() -> bool: return m.weather != null and m.weather.season == Weather.SEASON_WINTER
	d.rain = func() -> float: return m.weather.wet if m.weather != null else 0.0
	d.hold = m._guide_on
	if m.traffic != null:
		d.on_screen = m.traffic.on_screen
	if m.walkers != null:
		d.startle = m.walkers.startle
		d.leap = m.walkers.leap
	world.add_child(d)
	await d.setup(data, load_sites())
	await LoadYield.tick("dziki")
	return d


## Finds every site's paths. `data` is the map's (paths, areas); `sites` is dziki.json's list.
func setup(data: Dictionary, sites: Array) -> void:
	_rng.seed = seed_value
	add_to_group(Buses.HORN_GROUP)
	_build_drawing()
	# Each line's points and box once: every site made them again for the whole city's footways.
	var parks: Array = []
	for a: Dictionary in data.get("areas", []):
		if str(a.get("k", "")) == "park":
			var poly := _poly(a["p"])
			parks.append([poly, _rect(poly)])
	var foot: Array = []
	for p: Dictionary in data.get("paths", []):
		if str(p.get("k", "")) == "foot":
			var pts := _poly(p["p"])
			foot.append([pts, _rect(pts)])
	for s: Dictionary in sites:
		if site_only != "" and str(s["id"]) != site_only:
			continue
		var site := _find_routes(s, parks, foot)
		if not (site["routes"] as Array).is_empty():
			_sites.append(site)
		await LoadYield.tick("dziki %s" % s["id"])
	var n := 0
	for site in _sites:
		n += (site["routes"] as Array).size()
	print("dziki: %d sites, %d routes, cap %d, mode %d" % [_sites.size(), n, cap(), mode])


## The park paths round one site: the foot paths' stretches inside a park area within the site's
## reach, cut where the ground is under a deck or by the water. `parks` and `foot` are [points, box].
func _find_routes(s: Dictionary, parks: Array, foot: Array) -> Dictionary:
	var at := Vector2(float(s["x"]), float(s["z"]))
	var r := float(s.get("r", 150.0))
	var box := Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0)
	var near: Array[PackedVector2Array] = []
	for a: Array in parks:
		if (a[1] as Rect2).intersects(box):
			near.append(a[0])
	var ok := func(p: Vector2) -> bool:
		if p.distance_to(at) > r:
			return false
		var inside := false
		for poly in near:
			if Geometry2D.is_point_in_polygon(p, poly):
				inside = true
				break
		if not inside:
			return false
		return _ground_ok(p)
	var routes: Array[PackedVector2Array] = []
	for f: Array in foot:
		if (f[1] as Rect2).intersects(box):
			routes.append_array(Rules.pieces(f[0], ok))
	var cums: Array[PackedFloat32Array] = []
	var heights: Array[PackedFloat32Array] = []
	for pts in routes:
		cums.append(Rules.lengths(pts))
		var h := PackedFloat32Array()
		h.resize(pts.size())
		for k in pts.size():
			h[k] = _height(pts[k])
		heights.append(h)
	return {"id": str(s["id"]), "name": str(s.get("name", s["id"])), "at": at, "r": r,
			"w": float(s.get("w", 1.0)), "routes": routes, "cums": cums, "heights": heights}


## Ground a boar may stand on: not under a deck (the top differs from the terrain), not in the water
## (shore_distance is 0 on dry land, metres into the water past the edge).
func _ground_ok(p: Vector2) -> bool:
	if map == null:
		return true
	if map.has_method("shore_distance") and float(map.shore_distance(p.x, p.y)) > 0.0:
		return false
	if map.has_method("ground_height") and map.has_method("deck_height"):
		if float(map.ground_height(p.x, p.y)) - float(map.deck_height(-1, p.x, p.y)) > 0.4:
			return false
	return true


func _height(p: Vector2) -> float:
	if map != null and map.has_method("deck_height"):
		return float(map.deck_height(-1, p.x, p.y))
	return 0.0


static func _poly(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(0, flat.size() - 1, 2):
		out.append(Vector2(float(flat[k]), float(flat[k + 1])))
	return out


static func _rect(pts: PackedVector2Array) -> Rect2:
	if pts.is_empty():
		return Rect2()
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r


## The sites of game/data/dziki.json ([] with an error if it is missing or broken).
static func load_sites() -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not d is Dictionary or not (d as Dictionary).get("sites", null) is Array:
		push_error("dziki.gd: %s missing or broken" % DATA)
		return []
	return d["sites"]


func sites_found() -> int:
	return _sites.size()


func site_ids() -> Array[String]:
	var out: Array[String] = []
	for s in _sites:
		out.append(str(s["id"]))
	return out


## The most animals a family may have at the quality level applied now. Read each time: main.gd builds
## the boars before it sets the level, and the player or Auto can change it later.
func cap() -> int:
	return clampi(int(Tiers.value(Tiers.level, "boars", BOARS)), 3, 8)


## The youngest at the back of the family go when the level drops under its size (never below a sow
## and MIN_YOUNG).
func _trim() -> void:
	var most := maxi(cap(), 1 + Rules.MIN_YOUNG)
	if _fam.size() <= most:
		return
	_fam.resize(most)
	_pos.resize(most)
	_size.resize(most)
	_hop.resize(most)
	_hop_t.resize(most)
	if _lag >= most:
		_lag = -1


## True while a family is out.
func out() -> bool:
	return not _fam.is_empty()


## Where the animals are now (3D), sow first.
func animals() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in _fam.size():
		out.append(Vector3(_pos[i].x, _y_at(i), _pos[i].y))
	return out


func state_name() -> String:
	return Rules.STATE_NAMES[_state] if out() else "none"


func _process(dt: float) -> void:
	if mode == OFF or dt <= 0.0 or _sites.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	_clock += dt
	var f3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	# A jump of the view (a tow, a teleport, the heli's cut): the family goes at once.
	if out() and _last_focus != Vector3.INF and f3.distance_to(_last_focus) > 80.0:
		_retire("jump")
	_last_focus = f3
	_rest = maxf(0.0, _rest - dt)
	_line_t = maxf(0.0, _line_t - dt)
	_sound_t = maxf(0.0, _sound_t - dt)
	if not out():
		_look_t += dt
		if _look_t >= LOOK:
			_try_start(f3, _look_t)
			_look_t = 0.0
	if out() and log_on:
		_log_t += dt
		if _log_t >= 2.0:
			_log_t = 0.0
			print("dziki: %s at %s, focus %s, %.0f us/frame" % [state_name(), str(animals()[0].snapped(Vector3.ONE * 0.1)), str(f3.snapped(Vector3.ONE)), float(spent_usec - _log_us) / maxf(1.0, float(Engine.get_process_frames() - _log_f))])
			_log_us = spent_usec
			_log_f = Engine.get_process_frames()
	if out():
		_trim()
		_decide_t += dt
		if _decide_t >= DECIDE:
			_decide(f3, _decide_t)
			_decide_t = 0.0
		if out():
			_move(dt)
			# Not sent while the whole family has been out of view for a moment.
			if _unseen < 0.5:
				_draw()
	spent_usec += Time.get_ticks_usec() - t0


# --- starting and ending ---------------------------------------------------------------------------

func _try_start(f3: Vector3, waited: float) -> void:
	if _rest > 0.0 and mode < FORCE:
		return
	if hold.is_valid() and bool(hold.call()) and mode < FORCE:
		return
	if mode < FORCE and vehicle.is_valid():
		var veh: Array = vehicle.call()
		if veh.size() > 2 and bool(veh[2]):
			return
	var f := Vector2(f3.x, f3.z)
	var cands: Array[int] = []
	var total := 0.0
	for i in _sites.size():
		var s := _sites[i]
		if f.distance_to(s["at"]) > float(s["r"]) + SITE_PAD:
			continue
		if mode < FORCE and float(_site_rest.get(s["id"], 0.0)) > _age_clock():
			continue
		cands.append(i)
		total += float(s["w"])
	if cands.is_empty():
		return
	if mode < FORCE:
		var lk: int = int(look.call()) if look.is_valid() else 0
		var wt: bool = bool(winter.call()) if winter.is_valid() else false
		var rn: float = float(rain.call()) if rain.is_valid() else 0.0
		var per_s := Rules.rate(lk, wt, rn) / 60.0 * minf(total, 1.5)
		if _rng.randf() >= per_s * waited:
			return
	var pick := _rng.randf() * total
	var si := cands[0]
	for i in cands:
		pick -= float(_sites[i]["w"])
		if pick <= 0.0:
			si = i
			break
	_start(si, f, f3)


## A family at site `si`: on a route with a point START_NEAR..START_FAR from the focus out of view,
## heading towards the focus.
func _start(si: int, f: Vector2, f3: Vector3) -> void:
	var s := _sites[si]
	var routes: Array = s["routes"]
	var order: Array[int] = []
	for k in routes.size():
		order.append(k)
	_shuffle(order)
	for k in order:
		var pts: PackedVector2Array = routes[k]
		var cum: PackedFloat32Array = s["cums"][k]
		var hts: PackedFloat32Array = s["heights"][k]
		var start := -1
		if mode == SHOW:
			var bd := INF
			for j in pts.size():
				var d := pts[j].distance_to(f)
				if d < bd:
					bd = d
					start = j
			if bd > 25.0:
				continue
		for j in (pts.size() if start < 0 else 0):
			var d := pts[j].distance_to(f)
			if d < START_NEAR or d > START_FAR:
				continue
			if _seen(Vector3(pts[j].x, hts[j], pts[j].y)):
				continue
			start = j
			break
		if start < 0:
			continue
		_site = si
		_route = k
		_pts = pts
		_cum = cum
		_hts = hts
		_s = cum[start]
		var ahead := Rules.along(pts, cum, _s + 5.0)
		_dir = 1 if ahead.distance_to(f) < pts[start].distance_to(f) else -1
		var wt: bool = bool(winter.call()) if winter.is_valid() else false
		_fam = Rules.family(_rng, cap(), wt)
		_state = Rules.WALK
		_state_t = _rng.randf_range(Rules.LASTS[Rules.WALK].x, Rules.LASTS[Rules.WALK].y)
		_age = 0.0
		_unseen = 0.0
		_lag = -1
		_lag_next = _rng.randf_range(4.0, LAG_EVERY)
		# The trail behind the sow, filled along the route so the young stand on the path.
		_trail = PackedVector3Array()
		for m in Rules.TRAIL_N:
			var q := Rules.along(pts, cum, _s - float(_dir) * Rules.TRAIL_STEP * float(m))
			_trail.append(Vector3(q.x, _route_h(_s - float(_dir) * Rules.TRAIL_STEP * float(m)), q.y))
		_trail_last = pts[start]
		_pos = PackedVector2Array()
		_size = PackedFloat32Array()
		_hop = PackedVector2Array()
		_hop_t = PackedFloat32Array()
		for m: Dictionary in _fam:
			var tp := Rules.on_trail(_trail, float(m["gap"]))
			_pos.append(Vector2(tp.x, tp.z) + _side_of(m, 0.0))
			_size.append(Rules.bulk(m))
			_hop.append(Vector2.ZERO)
			_hop_t.append(0.0)
		families += 1
		if log_on:
			print("dziki: family of %d at %s (route %d, %.0f m)" % [_fam.size(), s["id"], k, cum[cum.size() - 1]])
		return


func _retire(why: String) -> void:
	if log_on:
		print("dziki: family gone (%s) after %.0f s" % [why, _age])
	if _site >= 0:
		_site_rest[_sites[_site]["id"]] = _age_clock() + SITE_REST
	_fam = []
	_site = -1
	_rest = REST
	if _mmi != null:
		_mm.visible_instance_count = 0
		_mmi.visible = false


var _clock := 0.0
var _log_t := 0.0
## The route's heading at the sow, this frame.
var _head := Vector2.ZERO
var _log_us := 0
var _log_f := 0


func _age_clock() -> float:
	return _clock


func _shuffle(a: Array[int]) -> void:
	for k in range(a.size() - 1, 0, -1):
		var j := _rng.randi_range(0, k)
		var tmp := a[k]
		a[k] = a[j]
		a[j] = tmp


func _seen(p: Vector3) -> bool:
	if on_screen.is_valid():
		return bool(on_screen.call(p, 1.0))
	return false


# --- deciding --------------------------------------------------------------------------------------

func _decide(f3: Vector3, dt: float) -> void:
	_age += dt
	var f := Vector2(f3.x, f3.z)
	var any_seen := false
	var mid := Vector2.ZERO
	for i in _fam.size():
		mid += _pos[i]
		if not any_seen and _seen(Vector3(_pos[i].x, _y_at(i), _pos[i].y)):
			any_seen = true
	mid /= float(_fam.size())
	_unseen = 0.0 if any_seen else _unseen + dt
	var veh: Array = vehicle.call() if vehicle.is_valid() else []
	var flying := veh.size() > 2 and bool(veh[2])
	# Out of view, the family goes when it is far or old, and also while the player flies or the
	# first-minutes guide / a mission holds the city quiet (no pop in view; no new family either).
	var quiet := mode < FORCE and (flying or (hold.is_valid() and bool(hold.call())))
	if not any_seen and (mid.distance_to(f) > GONE_M or (_age > LIFE and _unseen > 2.0) or quiet):
		_retire("far" if mid.distance_to(f) > GONE_M else ("quiet" if quiet else "old"))
		return
	# The car.
	if not veh.is_empty() and not flying and veh[0] != Vector3.INF:
		var c3: Vector3 = veh[0]
		var c := Vector2(c3.x, c3.z)
		var v3: Vector3 = veh[5] if veh.size() > 5 and veh[5] is Vector3 else Vector3.ZERO
		var v := Vector2(v3.x, v3.z)
		var nearest := 0
		var best := INF
		for i in _fam.size():
			var d := _pos[i].distance_to(c)
			if d < best:
				best = d
				nearest = i
			if _hop_t[i] <= 0.0 and Rules.touches(Vector3(_pos[i].x, _y_at(i), _pos[i].y), c3):
				_hop[i] = Rules.hop_dir(_pos[i], c, v) * Rules.HOP_M
				_hop_t[i] = Rules.HOP_T
				touches += 1
				_sound("boar_squeal", Vector3(_pos[i].x, _y_at(i), _pos[i].y), true)
				_flee_from(c)
				_say("hit", Vector3(_pos[i].x, _y_at(i), _pos[i].y))
		var th := Rules.threat(_pos[nearest], c, v)
		if th == 2 and _state != Rules.FLEE:
			_flee_from(c)
		elif th == 1 and (_state == Rules.GRAZE or _state == Rules.WALK):
			_set_state(Rules.ALERT)
	# The horn heard since the last decision.
	if _heard != Vector3.INF:
		var h := Vector2(_heard.x, _heard.z)
		_heard = Vector3.INF
		if mid.distance_to(h) < Rules.HORN_M:
			_sound("boar_grunt", Vector3(_pos[0].x, _y_at(0), _pos[0].y), true)
			_flee_from(h)
			_say("horn", Vector3(mid.x, _y_at(0), mid.y))
	# The state's own clock.
	_state_t -= dt
	if _state_t <= 0.0:
		_next_state()
	# The route's end: turn round (or, out of view, go).
	var end := _cum[_cum.size() - 1]
	if (_dir > 0 and _s >= end - 0.5) or (_dir < 0 and _s <= 0.5):
		if not any_seen and _age > 20.0:
			_retire("end")
			return
		_dir = -_dir
		_set_state(Rules.GRAZE)
	# The lagging young one.
	_lag_next -= dt
	if _lag < 0 and _lag_next <= 0.0 and _fam.size() > 2 and (_state == Rules.WALK or _state == Rules.TROT):
		_lag = _fam.size() - 1
		_lag_t = _rng.randf_range(LAG_T.x, LAG_T.y)
	if _lag >= 0:
		_lag_t -= dt
		if _lag_t <= 0.0:
			_sound("boar_squeal", Vector3(_pos[_lag].x, _y_at(_lag), _pos[_lag].y), false)
			_lag = -1
			_lag_next = _rng.randf_range(LAG_EVERY * 0.7, LAG_EVERY * 1.4)
	# The walkers.
	if any_seen:
		_people(mid)


func _next_state() -> void:
	match _state:
		Rules.ALERT, Rules.FLEE:
			_set_state(Rules.TROT if _rng.randf() < 0.5 else Rules.WALK)
		Rules.GRAZE:
			_set_state(Rules.WALK if _rng.randf() < 0.8 else Rules.TROT)
		Rules.TROT:
			_set_state(Rules.WALK)
		_:
			_set_state(Rules.GRAZE if _rng.randf() < 0.45 else (Rules.TROT if _rng.randf() < 0.3 else Rules.WALK))


func _set_state(st: int) -> void:
	_state = st
	var l: Vector2 = Rules.LASTS[st]
	_state_t = _rng.randf_range(l.x, l.y)
	if st == Rules.TROT and _rng.randf() < 0.5:
		_sound("boar_grunt", Vector3(_pos[0].x, _y_at(0), _pos[0].y), false)


func _flee_from(from: Vector2) -> void:
	var h := Rules.heading(_pts, _cum, _s) * float(_dir)
	var away := Rules.away_dir(h, _pos[0], from)
	if away < 0:
		_dir = -_dir
	if _state != Rules.FLEE:
		scares += 1
	_set_state(Rules.FLEE)


## The walkers near the family: a hop aside in front of a running family, a turn away near a calm one;
## a line now and then (who says it is the chatter's choice).
func _people(mid: Vector2) -> void:
	var n := 0
	var running := _state == Rules.TROT or _state == Rules.FLEE
	if running and leap.is_valid():
		var hd := Rules.heading(_pts, _cum, _s) * float(_dir)
		n += int(leap.call(_pos[0], hd, LEAP_R))
	if startle.is_valid():
		n += int(startle.call(mid, STARTLE_R))
	if n > 0:
		reactions += n
		_say("see", Vector3(mid.x, _y_at(0), mid.y))


func _say(tag: String, at: Vector3) -> void:
	if dialogue == null or _line_t > 0.0:
		return
	var spot := at + Vector3(0.0, 2.2, 0.0)
	var said: Array = dialogue.say_ambient(func() -> Vector3: return spot, "", "dziki", tag, 4.0, BUBBLE, 2.2, true)
	if not said.is_empty():
		lines += 1
		_line_t = LINE_GAP


func _sound(name: String, at: Vector3, now: bool) -> void:
	if sfx == null or (_sound_t > 0.0 and not now):
		return
	_sound_t = SOUND_GAP
	if sfx.has_method("play_at"):
		sfx.play_at(name, at)


## The player's horn at `at` (buses.gd `honk` through HORN_GROUP, after its rate limit).
func honk(at: Vector3) -> void:
	if out():
		_heard = at


# --- moving ----------------------------------------------------------------------------------------

func _move(dt: float) -> void:
	var speed: float = Rules.SPEED[_state]
	var end := _cum[_cum.size() - 1]
	_s = clampf(_s + float(_dir) * speed * dt, 0.0, end)
	# The sow: on the path, a little off it while grazing.
	var p := Rules.along(_pts, _cum, _s)
	var graze := sin(_age * 0.7) * 0.9 if _state == Rules.GRAZE else 0.0
	var h := Rules.heading(_pts, _cum, _s)
	_head = h
	var want := p + Vector2(-h.y, h.x) * graze
	_pos[0] = Rules.arrive(_pos[0], want, maxf(speed, 0.6) * 1.4, dt) + _hop_step(0, dt)
	# The trail.
	if _trail_last.distance_to(_pos[0]) >= Rules.TRAIL_STEP:
		_trail.insert(0, Vector3(_pos[0].x, _route_h(_s), _pos[0].y))
		if _trail.size() > Rules.TRAIL_N:
			_trail.resize(Rules.TRAIL_N)
		_trail_last = _pos[0]
	# The young: their place on the trail, the lagging one stopped.
	for i in range(1, _fam.size()):
		var m := _fam[i]
		var tp := Rules.on_trail(_trail, float(m["gap"]))
		var target := Vector2(tp.x, tp.z) + _side_of(m, _age)
		var top := maxf(speed, 0.5) * Rules.FOLLOW_FAST * float(m["speed"])
		if _pos[i].distance_to(target) > Rules.LAG_M:
			top += Rules.CATCH_UP
		if i == _lag:
			top = 0.15
		_pos[i] = Rules.arrive(_pos[i], target, top, dt) + _hop_step(i, dt)
	for i in _fam.size():
		_pos[i] += Rules.apart(_pos, i, _size)
	# Their facing: along their motion, kept between frames.
	for i in _fam.size():
		var m := _fam[i]
		var last: Vector2 = m.get("last", _pos[i])
		var mv := _pos[i] - last
		if mv.length() > 0.004:
			m["yaw"] = lerp_angle(float(m.get("yaw", Rules.yaw_of(mv))), Rules.yaw_of(mv), clampf(dt * 8.0, 0.0, 1.0))
		m["moving"] = lerpf(float(m.get("moving", 0.0)), mv.length() / dt, clampf(dt * 10.0, 0.0, 1.0))
		_stride(m, mv.length(), dt)
		m["last"] = _pos[i]


func _hop_step(i: int, dt: float) -> Vector2:
	if _hop_t[i] <= 0.0:
		return Vector2.ZERO
	var step := minf(dt, _hop_t[i])
	_hop_t[i] -= step
	return _hop[i] * (step / Rules.HOP_T)


func _side_of(m: Dictionary, t: float) -> Vector2:
	if bool(m["sow"]):
		return Vector2.ZERO
	var h := _head if _head != Vector2.ZERO else Rules.heading(_pts, _cum, _s)
	var side := float(m["side"]) * (0.6 + 0.4 * sin(t * 0.9 + float(m["gap"]) * 2.0))
	if _state == Rules.FLEE or _state == Rules.TROT:
		side *= 0.5
	return Vector2(-h.y, h.x) * side


func _route_h(s: float) -> float:
	var n := _pts.size()
	if s <= 0.0:
		return _hts[0]
	if s >= _cum[n - 1]:
		return _hts[n - 1]
	var lo := 0
	var hi := n - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if _cum[mid] <= s:
			lo = mid
		else:
			hi = mid
	var seg := _cum[hi] - _cum[lo]
	return lerpf(_hts[lo], _hts[hi], (s - _cum[lo]) / seg if seg > 0.0 else 0.0)


## Animal i's height: the trail's nearest sample (the route's ground, read once at load).
func _y_at(i: int) -> float:
	if i == 0 or _trail.is_empty():
		return _route_h(_s)
	return Rules.on_trail(_trail, float(_fam[i]["gap"])).y


## One animal's legs and nose: the stride goes on by the metres it moved, so a hoof on the ground stays
## there; the nose goes down while the family feeds.
func _stride(m: Dictionary, metres: float, dt: float) -> void:
	var kind: int = BoarModels.SOW if bool(m["sow"]) else BoarModels.PIGLET
	var size: float = m["scale"]
	var pace: float = m["moving"]
	var still := pace < 0.06
	var phase: float = m.get("phase", m["tone"])
	m["phase"] = BoarModels.idle(phase, dt) if still else BoarModels.step(phase, metres, pace, size, kind)
	var ease_in := clampf(dt * 8.0, 0.0, 1.0)
	m["gait"] = lerpf(float(m.get("gait", 0.0)), 0.0 if still else BoarModels.gait(pace, size, kind), ease_in)
	m["nose"] = move_toward(float(m.get("nose", 0.0)), 1.0 if _state == Rules.GRAZE and pace < 0.8 else 0.0, dt * 1.6)


func _build_drawing() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	InstanceBuffers.prepare(_mm)
	_mm.mesh = BoarModels.mesh()
	_mm.instance_count = DRAW_MAX
	_mm.visible_instance_count = 0
	_buf.resize(DRAW_MAX * 16)
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Boars"
	_mmi.multimesh = _mm
	_mmi.material_override = BoarModels.material()
	_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mmi.visible = false
	# Their shadows follow the quality level with the lamps' and signs' (main.gd _apply_extras).
	_mmi.add_to_group(MapBuilder.SMALL_CASTERS)
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(Tiers.value(Tiers.level, "small_shadows", false)) \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mmi)


func _draw() -> void:
	if _mm == null:
		return
	var n := mini(_fam.size(), DRAW_MAX)
	var box := AABB()
	for i in n:
		var m := _fam[i]
		var at := Vector3(_pos[i].x, _y_at(i), _pos[i].y)
		var sow: bool = m["sow"]
		var c := BoarModels.custom(BoarModels.SOW if sow else BoarModels.PIGLET, float(m.get("phase", 0.0)), float(m.get("gait", 0.0)),
				smoothstep(0.0, 1.0, float(m.get("nose", 0.0))), bool(m["extra"]), float(m["tone"]))
		CityLife.put(_buf, i, at, float(m.get("yaw", 0.0)), Vector3.ONE * float(m["scale"]), c, c.a)
		box = AABB(at, Vector3.ZERO) if i == 0 else box.expand(at)
	_mm.visible_instance_count = n
	InstanceBuffers.send(_mm.get_rid(), _buf)
	_mm.custom_aabb = box.grow(2.0)
	_mmi.visible = n > 0


# --- tests -----------------------------------------------------------------------------------------

## --boars=force: a family now at the nearest site (or --boar-site), whatever the hour.
func force_now() -> void:
	var f3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	if out():
		_retire("forced")
	_rest = 0.0
	var best := -1
	var bd := INF
	for i in _sites.size():
		var d := Vector2(f3.x, f3.z).distance_to(_sites[i]["at"])
		if d < bd:
			bd = d
			best = i
	if best >= 0:
		_start(best, Vector2(f3.x, f3.z), f3)


## Where a family of site `id` would be good to look at (its longest route's middle), for shots.
func site_view(id: String) -> Vector3:
	for s in _sites:
		if s["id"] != id:
			continue
		var best := -1
		var bl := 0.0
		for k in (s["routes"] as Array).size():
			var cum: PackedFloat32Array = s["cums"][k]
			if cum[cum.size() - 1] > bl:
				bl = cum[cum.size() - 1]
				best = k
		if best >= 0:
			var q := Rules.along(s["routes"][best], s["cums"][best], bl * 0.5)
			return Vector3(q.x, float(s["heights"][best][0]), q.y)
	return Vector3.INF
