extends SceneTree
## Beta values (2026-11-04, docs/design/beta-values.md): the delivery's way-finding and clock,
## headless, from the committed map (map/centrum.json: the lane graph, the kebab stands placed as
## jobs.gd places them, the addresses):
##   1. the minimap route (route_line.gd) for 60 kebab orders from the stands, as jobs.gd picks them:
##      it starts on the car's lane, ends at the door's ring, follows the road (each step under 250 m,
##      its length within 15 % + 40 m of the order's road length), and from the wrong way (the
##      reverse lane) it still gets there;
##   2. the walk is cheap (the median under 1 ms; it runs once a second);
##   3. the heat's words (jobs.gd heat_hint): the seconds to warm and to cold from the decay rate,
##      each one line on the status card (40 characters at most);
##   4. NASTĘPNE (point_next_stand): from a delivery's door it picks the stand nearest by road,
##      points at it (has_target, stop_spot) and draws its route; the hud's route is cleared only
##      by its owner; it never points at a closed stand;
##   5. the stands file (data/kebab_stands.json, F 2026-12-10: orders only where the city is well
##      built): every `closed` line still matches a map stand (no stale line), every `new` stand is
##      placed and open, a closed stand's ring is hidden, at least MIN_OPEN stands stay open and the
##      guided first order's stand is one of them; each new stand's kiosk stands clear of the lanes
##      (KIOSK_LANE m), outside every building's outline and KIOSK_CLEAR m from every lamp, bench,
##      bin, advertising column and shelter of the map (the map's solids by its kiosk);
##      the guided delivery reaches its ring from the spawn and pickup with a left turn at
##      Świętokrzyska, permitted approach lanes, and no U-turn;
##   6. discover jobs PR 2 (job_places.gd): with the map's sites (built as the game builds them),
##      ORDERS_PER_STAND orders from every open stand and RIDES ŁUBER rides stay inside their bands,
##      the way there passes modelled sites for at least MIN_BUILT of its length (the median), more
##      than the same picks with no scoring; the scoring costs under SCORED_MAX of the unscored pick
##      and that one under UNSCORED_MAX of one road search (medians, timed next to each other);
##   7. discover jobs PR 4: a player who keeps taking orders (the visited map marked by each drive)
##      is sent over more new squares than when the pick ignores what was seen (by MIN_FRESH_GAIN),
##      the novelty fades to 0 once every well-built square is seen, and a notebook place near the
##      door adds JobPlaces.PLACE_W to the score.
## Prints "check_delivery: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_delivery.gd [-- --verbose]

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Rides := preload("res://scripts/rides.gd")
const Stories := preload("res://scripts/taxi_stories.gd")
const First10 := preload("res://scripts/first10.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const StopAssist := preload("res://scripts/stop_assist.gd")
const Fakes := preload("res://tools/fakes.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const JobPlaces := preload("res://scripts/job_places.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Notebook := preload("res://scripts/notebook.gd")
const FrontKit := preload("res://scripts/front_kit.gd")

## The fewest stands that may stay open (the plan keeps 27 of the map's 51, plus the new ones).
const MIN_OPEN := 20
## A new stand's kiosk (3.1 x 2.1 m): no lane within KIOSK_LANE m of its centre, no street solid within
## KIOSK_CLEAR m.
const KIOSK_LANE := 3.0
const KIOSK_CLEAR := 1.6
## A stand's kiosk keeps this far off the asphalt's edge (its body is ~1.2 m deep, F 2026-12-14).
const STAND_ROAD_CLEAR := 0.6
const ORDERS_PER_STAND := 10
const RIDES := 60
const MIN_BUILT := 0.7
## What a pick may cost, as a multiple of plainer work timed right beside it. Until 2026-12-23 it was
## 25 ms on the clock, and CI running three checks on one machine read 8 to 24 ms for the same work.
## Measured: a scored pick is 1.4 to 1.5 unscored ones, an unscored one 1.5 to 1.6 road searches,
## on a free machine and with four times more work than cores alike.
const SCORED_MAX := 2.0
const UNSCORED_MAX := 2.2
## A request normally takes one search from the car and one from boarding. Allow for
## retries and story scoring at the 90th percentile, using the nearby plain searches as the unit.
const DEAL_P90_MAX := 3.5
const MIN_FRESH_GAIN := 0.08
const CHAIN := 12
## 24 Dec: one set of rolls swings the gain by 15 points on the same map (6 to 20 over six sets), so one
## joined street failed it. The mean of three sets is measured; the gain asked for is the same.
const FRESH_ROLLS := 3


## A wallet that only knows the visited map (wallet.gd `seen`) and the notebook's finds.
class FakeNotes extends Node:
	var places: Array[Dictionary] = []


class SeenWallet extends Node:
	var cells := {}
	var best := {}
	var keep := {}
	var notes := {}
	var blind := false
	func seen(c: int) -> bool:
		return not blind and cells.has(c)

var problems: Array[String] = []
var verbose := false


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_delivery: FAIL (no map/centrum.json)")
		quit(1)
		return
	var map := Fakes.FlatMap.new()
	map.roof_level = -INF
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var world := Node3D.new()
	root.add_child(world)
	var jobs: Jobs = Jobs.new()
	jobs.graph = graph
	jobs.map = map
	jobs.dialogue = Fakes.Dialogue.new()
	world.add_child(jobs.dialogue)
	var origin: Array = data.get("origin", [52.234, 21.024])
	var rules := Jobs.stand_rules(origin)
	var fronts := Jobs.stand_fronts()
	var map_stands := PackedVector2Array()
	var pois: Array = data.get("pois", []).duplicate()
	var zag: Array = Zaglebie.extra_pois(origin)
	# The stands before the first of the rules' new ones: the map's and Zagłębie's (counted by
	# position, not by an `id`: the commerce bake's pois carry ids of their own, #1494).
	var before_new := pois.size() + zag.size()
	pois.append_array(zag)
	pois.append_array(rules["new"])
	var placed_map := 0
	var rings: Array[Vector2] = []   # every stand with room at its kerb, in the map's order, whatever its shop
	for k in pois.size():
		var p: Dictionary = pois[k]
		if k == before_new:
			placed_map = (jobs.get("_stands") as Array).size()
		match str(p["k"]):
			"kebab":
				var q := Jobs.stand_poi(p, rules, fronts)
				var at := Vector2(float(p["x"]), float(p["z"]))
				if not p.has("id") and not p.has("zag"):
					map_stands.append(at)
					if Zaglebie.replaces(origin, at):
						continue
				jobs.call("_add_stand", q, null, world)
				var half := float(p.get("w", 7.0)) * 0.5
				var kerb: Dictionary = jobs.call("_kerb", Vector2(p["door"][0], p["door"][1]), at, half, [2.4, 1.6, 3.4, 4.4])
				if not kerb.is_empty():
					rings.append(kerb["centre"] + kerb["side"] * maxf(half - 2.0, 0.0))
			"address":
				var door: Array = p["door"]
				jobs.get("_addresses").append({"name": p["name"], "door": Vector2(door[0], door[1]), "at": Vector2(p["x"], p["z"]),
						"office": p.has("o"), "d": String(p.get("d", ""))})
	jobs._add_first_customer()
	# What the map load does with the address book: cells only, no door snapped to a lane yet.
	jobs._index_addresses()
	_expect(jobs._address_lanes.is_empty(), "map load snaps no address door (%d snapped)" % jobs._address_lanes.size())
	var far_words := First10.later_words(-1.0, 1570.0)
	var near_words := First10.later_words(1200.0, 300.0)
	_expect("DALEKO" in str(far_words.body[0]) and "Far" in str(far_words.body[1]) and not ("DALEKO" in str(near_words.body[0])),
			"the card after LATER marks a far stand, and only a far one")
	var stands: Array = jobs.get("_stands")
	if before_new == pois.size():
		placed_map = stands.size()  # the rules add no new stand
	for s: Dictionary in stands:
		var ring: Vector3 = s["ring"]
		s["across"] = jobs._district_near(Vector2(ring.x, ring.z)) == "praga"
	_expect(stands.size() >= 40, "%d kebab stands placed (want 42)" % stands.size())
	var summary := {}
	summary["route"] = _check_routes(jobs, graph, stands)
	summary["heat"] = _check_heat(jobs)
	summary["next"] = _check_next(jobs, graph, stands)
	summary["stands"] = _check_stands_file(jobs, rules, map_stands, placed_map)
	summary["first_route"] = _check_first_route(jobs, graph, data)
	summary["new_clear"] = _check_new_clear(jobs, graph, data, placed_map)
	summary["off_road"] = _check_off_road(jobs, data, rules.get("carts", {}))
	summary["fronts"] = _check_fronts(jobs, rings, origin)
	summary["built"] = _check_built(jobs, graph, data)
	summary["offer_cost"] = _check_offer_cost(jobs, graph)
	_check_preview(jobs)
	_check_delivery_fallback(jobs)
	summary["fresh"] = _check_fresh(jobs, graph)
	jobs.car.free()
	jobs.hud.free()
	jobs.free()
	world.free()
	map.free()
	if problems.is_empty():
		print("check_delivery: OK (%s)" % ", ".join(summary.keys().map(func(k: String) -> String: return "%s %s" % [k, summary[k]])))
		quit(0)
	else:
		for p in problems:
			print("check_delivery: %s" % p)
		print("check_delivery: FAIL (%d problems)" % problems.size())
		quit(1)


## 1-2. The route of 60 orders, and from the reverse lane.
func _check_routes(jobs: Jobs, graph: LaneGraph, stands: Array) -> String:
	var rng := RandomNumberGenerator.new()
	var orders := 0
	var reversed := 0
	var worst := 0.0
	var times: Array[float] = []
	for n in 60:
		var i := (n * 7) % stands.size()
		var s: Dictionary = stands[i]
		rng.seed = n * 7907 + i * 131 + 3
		var from := Vector2(s["ring"].x, s["ring"].z)
		var pick: Dictionary = jobs.call("_pick_address", s["edge"], s["s"], from, JobPlaces.DELIVERY_MIN, JobPlaces.DELIVERY_MAX, rng,
				func(_a: Dictionary) -> bool: return true)
		if pick.is_empty() or not bool(pick["reached"]):
			continue
		orders += 1
		var ring: Vector3 = pick["ring"]
		var line := RouteLine.new(graph)
		line.to_lane(int(pick["edge"]), float(pick["s"]), Vector2(ring.x, ring.z))
		var t0 := Time.get_ticks_usec()
		var out := line.from_lane(int(s["edge"]), float(s["s"]))
		times.append(float(Time.get_ticks_usec() - t0) / 1000.0)
		_expect(not out.is_empty() and out[-1].distance_to(Vector2(ring.x, ring.z)) < 0.5,
				"order %d: a connected route reaches the ring" % n)
		var length := 0.0
		var step := 0.0
		for k in out.size() - 1:
			var d := out[k].distance_to(out[k + 1])
			length += d
			step = maxf(step, d)
		var road: float = pick["road"]
		var start: Vector2 = graph.point_at(int(s["edge"]), float(s["s"]))
		_expect(out[0].distance_to(start) < 0.5, "order %d: the route starts %.1f m from the stand's lane" % [n, out[0].distance_to(start)])
		# (A long straight edge has its points far apart: the longest on the map is under 250 m.)
		_expect(step < 250.0, "order %d (%s): a %.0f m jump in the route" % [n, pick["name"], step])
		_expect(absf(length - road) < road * 0.15 + 40.0, "order %d (%s): route %.0f m, road %.0f m" % [n, pick["name"], length, road])
		worst = maxf(worst, absf(length - road) / road)
		# The wrong way: from the reverse lane it turns round somewhere and still gets there.
		var rev: int = graph.e_reverse[int(s["edge"])]
		if rev >= 0:
			var back := PackedVector2Array()
			line.walk(rev, graph.e_len[rev] - float(s["s"]), back)
			var end_at: Vector2 = graph.point_at(int(pick["edge"]), float(pick["s"]))
			_expect(not back.is_empty() and back[back.size() - 1].distance_to(end_at) < 1.0,
					"order %d: from the reverse lane the route ends %.0f m from the door's lane" % [n,
					back[back.size() - 1].distance_to(end_at) if not back.is_empty() else INF])
			reversed += 1
		if verbose:
			print("order %d: stand %d -> %s, road %.0f m, route %.0f m, %d points" % [n, i, pick["name"], road, length, out.size()])
	_expect(orders >= 40, "only %d orders reached by road" % orders)
	times.sort()
	var median: float = times[times.size() / 2] if not times.is_empty() else 0.0
	_expect(median < 1.0, "the route's walk takes %.2f ms (median)" % median)
	return "%d orders (%d from the reverse lane), worst %.0f %% off the road length, walk %.2f ms" % [orders, reversed, worst * 100.0, median]


## 3. The heat's words.
func _check_heat(jobs: Jobs) -> String:
	jobs.set("_order", {"fair": 100.0})
	jobs.set("_heat", 1.0)
	var hot: Array = jobs.heat_hint()
	_expect(String(hot[0]).begins_with("Gorący jeszcze 50 s"), "heat 1.0, fair 100 s: '%s' (want 50 s hot)" % hot[0])
	jobs.set("_heat", 0.55)
	var warm: Array = jobs.heat_hint()
	_expect(String(warm[0]).begins_with("Ciepły jeszcze 25 s"), "heat 0.55: '%s' (want 25 s warm)" % warm[0])
	jobs.set("_heat", 0.2)
	var cold: Array = jobs.heat_hint()
	_expect(String(cold[0]).begins_with("Zimny"), "heat 0.2: '%s'" % cold[0])
	for l: Array in [hot, warm, cold]:
		# One line on the status card (the old hint, "Jedź do pomarańczowego światła", was 30).
		_expect(String(l[0]).length() <= 40 and String(l[1]).length() <= 40, "a heat line over 40 characters: %s" % [l])
	# Mirek's warm bag: the same kebab cools half as fast, and the seconds on the card say so.
	var w: Node = load("res://scripts/wallet.gd").new()
	w.persistent = false
	w.tune["bag"] = 1
	var had: Variant = jobs.wallet
	jobs.wallet = w
	jobs.set("_heat", 1.0)
	var bagged: Array = jobs.heat_hint()
	jobs.wallet = had
	w.free()
	_expect(String(bagged[0]).begins_with("Gorący jeszcze 100 s"), "heat 1.0 in the warm bag, fair 100 s: '%s' (want 100 s hot)" % bagged[0])
	_expect(is_equal_approx(Jobs.cool_rate(100.0, true) * 2.0, Jobs.cool_rate(100.0, false)), "the bag does not halve the cooling")
	return "hot 50 s, warm 25 s, cold; in the warm bag hot 100 s"


## 4. NASTĘPNE from a door: the nearest stand by road, pointed at, routed; the owner rule.
func _check_next(jobs: Jobs, graph: LaneGraph, stands: Array) -> String:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var car := CharacterBody3D.new()
	root.add_child(car)
	jobs.hud = hud
	jobs.car = car
	jobs.set("_route", RouteLine.new(graph))
	# Check disconnected doors too. Pick a connected door with a choice for the ranking test.
	var hit := []
	for a: Dictionary in jobs.get("_addresses"):
		var d: float = (a["door"] as Vector2).distance_to(Jobs.FIRST_STAND)
		if d < 300.0 or d > 700.0:
			continue
		var lane := graph.snap(a["door"], 30.0, Vector2.ZERO, true)
		if lane.is_empty():
			continue
		var at := graph.point_at(lane[0], lane[2])
		car.global_position = Vector3(at.x, 0.0, at.y)
		var dir := graph.direction(lane[0], lane[2])
		car.rotation.y = atan2(-dir.x, -dir.y)
		lane = graph.snap(at, 40.0, dir, true)
		if lane.is_empty():
			continue
		var roads := graph.distances_from(graph.e_b[lane[0]], false)
		var reachable := 0
		var short := 0
		for st: Dictionary in stands:
			if not st.open:
				continue
			var m := graph.trip(roads, lane[0], lane[2], st.edge, st.s)
			if is_finite(m):
				reachable += 1
				if m <= JobPlaces.DELIVERY_MAX and at.distance_to(Vector2(st.ring.x, st.ring.z)) >= Jobs.COOL_NEAR:
					short += 1
		if reachable == 0:
			_expect(jobs.preview_stand().is_empty() and jobs.point_next_stand() < 0, "unreachable stands hidden")
		if short >= 2:
			hit = lane
			break
	_expect(not hit.is_empty(), "no connected test door")
	if hit.is_empty():
		return "-"
	var i := jobs.point_next_stand()
	_expect(i >= 0, "NASTĘPNE picked no stand")
	if i < 0:
		return "-"
	# The nearest by road, checked against every stand.
	_expect(jobs.stand_open(i), "NASTĘPNE pointed at closed stand %d" % i)
	var dist := graph.distances_from(graph.e_b[int(hit[0])], false)
	var best := INF
	for s: Dictionary in stands:
		if not bool(s["open"]):
			continue
		best = minf(best, graph.trip(dist, int(hit[0]), float(hit[2]), int(s["edge"]), float(s["s"])))
	var mine: float = graph.trip(dist, int(hit[0]), float(hit[2]), int(stands[i]["edge"]), float(stands[i]["s"]))
	_expect(mine <= best + 0.5, "NASTĘPNE picked stand %d at %.0f m, the nearest is %.0f m" % [i, mine, best])
	_expect(jobs.pointing() and jobs.target_position() == stands[i]["ring"] and jobs.stop_spot() == stands[i]["ring"],
			"the pointer: pointing %s, target %s, stand ring %s" % [jobs.pointing(), jobs.target_position(), stands[i]["ring"]])
	_expect(hud.route.size() >= 2 and hud.route_owner == "jobs", "NASTĘPNE drew no route (%d points, owner '%s')" % [hud.route.size(), hud.route_owner])
	_expect(hud.route_ids.size() == hud.route.size() and not hud.route_ids.is_empty() and hud.route_ids[0] >= 0,
			"NASTĘPNE publishes the lane ids with the delivery route")
	var ring: Vector3 = stands[i]["ring"]
	if mine < INF:
		_expect(hud.route.size() >= 2 and hud.route[-1].distance_to(Vector2(ring.x, ring.z)) < 0.5, "the route ends at the reachable stand's ring")
	elif hud.route.size() >= 2:
		var edge := hud.route_ids[-1] if hud.route_ids.size() == hud.route.size() else -1
		_expect(edge >= 0 and hud.route[-1] == graph.point_at(edge, graph.e_len[edge]),
				"the disconnected route ends at the last lane point instead of appending the stand's ring")
	_expect(hud.toasts.size() == 1 and (mine >= INF or String(hud.toasts[0]).contains("%d m" % roundi(mine))), "the toast: %s" % [hud.toasts])
	# Another activity drew its own route since: the pointer's end leaves it alone.
	hud.set_minimap_route(PackedVector2Array([Vector2.ZERO, Vector2.ONE]), Color.WHITE, "rides")
	jobs.call("_route_off", true)
	_expect(hud.route.size() == 2 and hud.route_owner == "rides", "the jobs route's end wiped the ride's route")
	return "stand %d at %.0f m by road" % [i, mine] if mine < INF else "stand %d with a partial road route" % i


## Check the real road graph with the discovery grid loaded. A route can be ranked
## only after the graph supplies a finite way there.
func _check_preview(jobs: Jobs) -> void:
	jobs.clear_next_stand()
	var car := jobs.car
	var from := car.global_position
	var w := SeenWallet.new()
	jobs.wallet = w
	var options := jobs.stand_trips(Vector2(from.x, from.z), false, -1, true)
	options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.road) < float(b.road))
	_expect(options.size() > 1, "need two reachable stands at the test door")
	if options.size() > 1:
		var first := options[0]
		_expect(jobs.preview_stand().stand == first.stand, "when all stands are unseen the closest road trip wins")
		for trip in options:
			w.cells[JobPlaces.seen_cell(trip.at)] = true
		var outside := false
		for other in options.slice(1):
			w.best["kebab:%d:door" % other.stand] = 20.0
			var within := float(other.road) <= float(first.road) + 200.0 and (float(first.road) > 600.0 or float(other.road) <= 600.0)
			_expect(jobs.preview_stand().stand == (other.stand if within else first.stand),
					"a record only wins in the near window (%.0f vs %.0f m)" % [other.road, first.road])
			if JobPlaces.seen_cell(other.at) != JobPlaces.seen_cell(first.at):
				w.cells.erase(JobPlaces.seen_cell(first.at if within else other.at))
				_expect(jobs.preview_stand().stand == first.stand, "novelty cannot stretch the near window")
				w.cells[JobPlaces.seen_cell(first.at)] = true
				w.cells[JobPlaces.seen_cell(other.at)] = true
			w.best.clear()
			outside = outside or not within
		_expect(outside, "the test door has a stand outside the near window")
		car.global_position = Vector3(20000, 0, 20000)
		_expect(jobs.preview_stand().is_empty() and jobs.point_next_stand() < 0 and not jobs.pointing(),
				"no lane at the door must not yield a straight-line pickup")
		car.global_position = from
	jobs.wallet = null
	w.free()


## The bank preference cannot send an order far while another door fits. If only a far
## door is left, the ticket shows its distance and the phone's pay range includes it.
func _check_delivery_fallback(jobs: Jobs) -> void:
	var book := jobs._addresses
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for i in jobs._stands.size():
		if not jobs.stand_open(i):
			continue
		var st := jobs._stands[i]
		var from := Vector2(st.ring.x, st.ring.z)
		var any := func(_a: Dictionary) -> bool: return true
		var near := jobs._pick_address(st.edge, st.s, from, jobs._least_road(st.zag), 1000.0, rng, any, 0.0, true, false, true)
		var far := jobs._pick_address(st.edge, st.s, from, 1001.0, 2200.0, rng, any, 0.0, true, false, true)
		if near.is_empty() or far.is_empty():
			continue
		var seeded := jobs._make_kebab_order(i, 17)
		var repeated := jobs._make_kebab_order(i, 17)
		_expect(not seeded.is_empty() and seeded.get("door") == repeated.get("door") and seeded.get("road") == repeated.get("road"),
				"the same stand and seed repeat the same route with the full address book")
		jobs._addresses = [near, far]
		for n in 8:
			var order := jobs._make_kebab_order(i, n)
			var again := jobs._make_kebab_order(i, n)
			_expect(order.get("door") == near.door and again.get("door") == near.door, "both bank rolls and the same seed keep the fitting door")
		jobs._addresses = [far]
		var order := jobs._make_kebab_order(i, 0)
		_expect(order.get("door") == far.door, "a stand still offers its only reachable door beyond 1 km")
		if not order.is_empty():
			var ticket := jobs._order_ticket(order, Zaglebie.shop(st.zag))
			var chip: Array = ticket.chips[0]
			_expect("DALEKO" in chip[0] and "Far" in chip[1] and "km" in chip[1], "the long-order ticket announces the distance")
			var pay := jobs._hot_pay(order.road, st.zag)
			var span := jobs.hot_pay_range(i)
			_expect(pay >= span[0] and pay <= span[1], "the advertised fallback pay includes the longer order")
		jobs._addresses = book
		return
	_expect(false, "need a stand with a short and a long reachable door")


## 5. The stands file against the map.
func _check_stands_file(jobs: Jobs, rules: Dictionary, map_stands: PackedVector2Array, placed_map: int) -> String:
	var closed: PackedVector2Array = rules["closed"]
	var stale := 0
	for c in closed:
		var near := false
		for m in map_stands:
			near = near or m.distance_to(c) <= Jobs.CLOSED_R
		if not near:
			stale += 1
			_expect(false, "a closed line at %.0f, %.0f matches no map stand (stale line)" % [c.x, c.y])
	var stands: Array = jobs.get("_stands")
	var added: Array = rules["new"]
	_expect(stands.size() == placed_map + added.size(), "%d stands placed, want %d map + %d new" % [stands.size(), placed_map, added.size()])
	for i in stands.size():
		var st: Dictionary = stands[i]
		_expect((st["marker"] as Node3D).visible == bool(st["open"]), "stand %d: ring shown %s, open %s" % [i, (st["marker"] as Node3D).visible, st["open"]])
	for i in range(stands.size() - added.size(), stands.size()):
		_expect(jobs.stand_open(i), "new stand %d is closed" % i)
	_expect(jobs.open_count() >= MIN_OPEN, "only %d stands open (want %d)" % [jobs.open_count(), MIN_OPEN])
	_expect(jobs.first_stand() >= 0, "the guided first order's stand (by %s) is closed" % [Jobs.FIRST_STAND])
	# F 2026-12-14: the first stand comes to the new game's start (first10.gd START), not the start to
	# the stand: on the real map its ring is on the road just ahead of the start, in the first view.
	if jobs.first_stand() >= 0:
		var ring := jobs.stand_ring(jobs.first_stand())
		var h := deg_to_rad(First10.START_HEADING)
		var to := Vector2(ring.x, ring.z) - First10.START
		var ahead := to.dot(Vector2(sin(h), -cos(h)))
		var aside := absf(to.cross(Vector2(sin(h), -cos(h))))
		_expect(ahead > 15.0 and ahead < 60.0 and aside < 8.0,
				"the first stand's ring is %.0f m ahead and %.0f m aside of the start (want 15-60 m ahead, on the start's road)" % [ahead, aside])
	return "%d open of %d, %d closed lines, %d new" % [jobs.open_count(), stands.size(), closed.size(), added.size()]


func _check_first_route(jobs: Jobs, graph: LaneGraph, data: Dictionary) -> String:
	var i := jobs.first_stand()
	if i < 0:
		return "no first stand"
	var order := jobs._make_kebab_order(i, 0, true)
	_expect(order.get("id") == Jobs.FIRST_DOOR_ID and bool(order.get("reached", false)),
			"the opening stand must send the guided order to the reachable museum")
	if order.is_empty() or not bool(order.get("reached", false)):
		return "no reachable guided order"
	var h := deg_to_rad(First10.START_HEADING)
	var heading := Vector2(sin(h), -cos(h))
	# main.gd places the opening car in the kerb lane before handing over control.
	var spawn := graph.kerb_spot(First10.START, 12.0, heading)
	_expect(not spawn.is_empty(), "the opening spawn must snap in its driving direction")
	if spawn.is_empty():
		return "no spawn lane"
	var ring: Vector3 = order["ring"]
	var goal := Vector2(ring.x, ring.z)
	var edge: int = order["edge"]
	var s: float = order["s"]
	_check_first_stop(graph, edge, s, goal, Jobs.ARRIVE)
	var line := RouteLine.new(graph)
	line.to_lane(edge, s, goal)
	var pickup := jobs.stand_ring(i)
	_check_first_leg(line, spawn[0], heading, edge, goal, "spawn")
	var turn := _check_first_leg(line, Vector2(pickup.x, pickup.z), heading, edge, goal, "pickup")
	_check_left_lane(graph, data)
	_expect(turn.x < 0, "the first delivery is one straight street, no turn to miss (%d → %d)" % [turn.x, turn.y])
	return "%s, %.0f m from pickup" % [order["name"], order["road"]]


func _check_first_leg(line: RouteLine, at: Vector2, heading: Vector2, goal_edge: int, goal: Vector2, label: String) -> Vector2i:
	var graph := line.graph
	var path := line.candidate(at, heading)
	var metres := line.road_left(at, heading)
	_expect(metres >= 200.0 and metres <= 450.0, "%s: the first delivery is %.0f road metres" % [label, metres])
	var prev := -1
	var turn := Vector2i(-1, -1)
	for edge in line.ids:
		if edge < 0 or edge == prev:
			continue
		if prev >= 0:
			var deg := rad_to_deg(graph.direction(prev, graph.e_s1[prev]).angle_to(graph.direction(edge, graph.e_s0[edge])))
			_expect(edge in graph.node_out[graph.e_b[prev]], "%s: disconnected edges %d → %d" % [label, prev, edge])
			_expect(edge != graph.e_reverse[prev] and absf(deg) < RouteTrack.UTURN_DEG,
					"%s: first-delivery U-turn at %d → %d (%.1f°)" % [label, prev, edge, deg])
			var allowed := false
			for k in graph.e_lanes[prev]:
				allowed = allowed or graph.lane_allows(prev, k, edge)
			_expect(allowed, "%s: no lane permits %d → %d" % [label, prev, edge])
			if turn.x < 0 and absf(deg) >= RouteTrack.TURN_DEG:
				turn = Vector2i(prev, edge)
		prev = edge
	_expect(not path.is_empty() and path[-1].distance_to(goal) < 0.5 and prev == goal_edge,
			"%s: the first-delivery route must end at the ring" % label)
	var track := RouteTrack.new(graph)
	track.set_route(path, line.ids)
	_expect(track.turns.is_empty(), "%s: a navigation cue on the straight way to the museum (%s)" % [label, track.turns])
	for cue in track.turns:
		_expect(absf(float(cue["deg"])) < RouteTrack.UTURN_DEG,
				"%s: the first-delivery line bends back %.1f°" % [label, cue["deg"]])
	return turn


func _check_first_stop(graph: LaneGraph, edge: int, s: float, goal: Vector2, reach: float) -> void:
	var kerb := graph.point_at(edge, s, graph.lane_offset(edge, graph.e_lanes[edge] - 1))
	_expect(kerb.distance_to(goal) < reach - StopAssist.INSIDE,
			"the kerb lane reaches the guided stop and its assist")


## The left lane of northbound Marszałkowska lets a driver turn left at Świętokrzyska and go
## straight on, and is painted so. The first delivery went that way until 2027-01-01; players still do.
func _check_left_lane(graph: LaneGraph, data: Dictionary) -> void:
	var seen := 0
	for e in graph.e_name.size():
		if graph.e_name[e] != "Marszałkowska" or graph.direction(e, graph.e_s1[e]).y > -0.5:
			continue
		for f in graph.node_out[graph.e_b[e]]:
			var deg := rad_to_deg(graph.direction(e, graph.e_s1[e]).angle_to(graph.direction(f, graph.e_s0[f])))
			if graph.e_name[f] == "Świętokrzyska" and deg < -RouteTrack.TURN_DEG and deg > -135.0:
				_check_first_paint(graph, data, e, f)
				seen += 1
	_expect(seen == 1, "one way turns left from northbound Marszałkowska into Świętokrzyska (%d)" % seen)


func _check_first_paint(graph: LaneGraph, data: Dictionary, approach: int, left: int) -> void:
	var codes: Array = data["graph"]["edges"][approach].get("tl", [])
	_expect(not codes.is_empty() and codes[0] == "LT", "the opening approach explicitly marks lane 0 LT in the graph")
	var heading := graph.direction(approach, graph.e_s1[approach])
	var straight := -1
	for f in graph.node_out[graph.e_b[approach]]:
		if graph.e_name[f] == graph.e_name[approach] and absf(heading.angle_to(graph.direction(f, graph.e_s0[f]))) < 0.6:
			straight = f
			break
	_expect(straight >= 0 and graph.lane_allows(approach, 0, left) and graph.lane_allows(approach, 0, straight),
			"the leftmost approach lane allows the left and straight exits")
	var marked := false
	for symbol: Dictionary in data["symbols"]:
		if symbol.get("k") != "arrow":
			continue
		var at := Vector2(symbol["x"], symbol["z"])
		if at.distance_to(graph.node_pos[graph.e_b[approach]]) > 60.0:
			continue
		var d: Array = symbol["d"]
		var s := graph.project(approach, at)
		if s < graph.e_s1[approach] - 50.0 or s > graph.e_s1[approach] + 1.0:
			continue
		var lane := graph.point_at(approach, s, graph.lane_offset(approach, 0))
		if at.distance_to(lane) < 0.6 and Vector2(d[0], d[1]).dot(graph.direction(approach, s)) > 0.9:
			_expect(symbol.get("t") == "LT", "the leftmost approach lane paints left and straight")
			marked = true
	_expect(marked, "the leftmost approach lane has a painted arrow")


## 5b. The new stands' kiosks against the lanes, the buildings and the street solids of the map.
func _check_new_clear(jobs: Jobs, graph: LaneGraph, data: Dictionary, placed_map: int) -> String:
	var stands: Array = jobs.get("_stands")
	var kiosks: Array[Vector2] = []
	for i in range(placed_map, stands.size()):
		if not bool(stands[i]["pav"]):  # a shop front is on its house's own wall (_check_fronts)
			kiosks.append(Vector2(stands[i]["at"].x, stands[i]["at"].z))
	for k in kiosks:
		_expect(graph.snap(k, KIOSK_LANE).is_empty(), "a new stand's kiosk at %.0f, %.0f stands on a lane" % [k.x, k.y])
	var solids := 0
	for key in ["lamps", "benches", "bins", "columns", "shelters"]:
		var list: Array = data.get(key, [])
		var stride := 2 if key == "lamps" else 3
		for j in range(0, list.size() - 1, stride):
			var q := Vector2(float(list[j]), float(list[j + 1]))
			for k in kiosks:
				if q.distance_to(k) < KIOSK_CLEAR:
					solids += 1
					_expect(false, "a new stand's kiosk at %.0f, %.0f is %.1f m from a %s item" % [k.x, k.y, q.distance_to(k), key])
	for b: Dictionary in data.get("buildings", []):
		var flat: Array = b["p"]
		for k in kiosks:
			if absf(float(flat[0]) - k.x) > 400.0 or absf(float(flat[1]) - k.y) > 400.0:
				continue
			var poly := PackedVector2Array()
			for j in range(0, flat.size() - 1, 2):
				poly.append(Vector2(float(flat[j]), float(flat[j + 1])))
			if Geometry2D.is_point_in_polygon(k, poly):
				solids += 1
				_expect(false, "a new stand's kiosk at %.0f, %.0f stands inside a building" % [k.x, k.y])
	return "%d new kiosks clear" % kiosks.size() if solids == 0 else "%d solids hit" % solids


## F 2026-12-22 ("integrate them with some building ... not just generically scattered booths"): every stand is a
## front in a house, a pavilion of the Zagłębie, a booth its card names, or `gone`; no unnamed generic
## kiosk is left. A front is near its ring and faces its side of the street, no two stands share a
## name, and neighbours (LOOK_NEAR) don't share a look.
const FRONT_REACH := 45.0
const LOOK_NEAR := 200.0


func _check_fronts(jobs: Jobs, rings: Array[Vector2], origin: Array) -> String:
	var looks := {}
	for r: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(Jobs.FRONTS_PATH))["stores"]:
		if str(r["chain"]) == "kebab" and str(r["state"]) == "placed":
			looks[Vector2(r["door"][0], r["door"][1])] = str(r["fit"].get("look", ""))
	var deny: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))["names"]
	var names := {}
	var n := {"front": 0, "booth": 0, "gone": 0}
	var stands: Array = jobs.get("_stands")
	for i in stands.size():
		var st: Dictionary = stands[i]
		if str(st["zag"]) != "":
			continue
		if bool(st["gone"]):
			n["gone"] += 1
			_expect(not bool(st["open"]) and (st["node"] as Node3D).get_child_count() == 0, "stand %d is gone but open or still drawn" % i)
			continue
		var at := Vector2(st["at"].x, st["at"].z)
		var name := str(st["name"]) if bool(st["pav"]) else str(st.get("own_name", ""))
		n["front" if bool(st["pav"]) else "booth"] += 1
		_expect(name != "", "stand %d at %.0f, %.0f is a generic kiosk: give it a card (chain_cards/kebab.json) and re-run tools/chain_stores.py" % [i, at.x, at.y])
		_expect(not names.has(name), "two kebab stands are called %s" % name)
		names[name] = true
		_expect(not deny.has(name.to_lower()), "kebab stand %s is a real brand" % name)
		if bool(st["pav"]) and bool(st["open"]):
			var to := Vector2(st["ring"].x, st["ring"].z) - at
			var out := Vector2(-sin((st["node"] as Node3D).rotation.y), -cos((st["node"] as Node3D).rotation.y))
			_expect(to.length() < FRONT_REACH and to.dot(out) > 0.0, "%s's front is %.0f m from its ring, facing it %.2f" % [name, to.length(), to.normalized().dot(out)])
		elif bool(st["open"]) and not name.is_empty():
			# The shops' sector geometry is checked by check_chain_stores. A booth gets its mesh
			# when Jobs.setup applies its name, including on the Blocks level.
			jobs.name_stand(i, name, "")
			var booth := (st["node"] as Node3D).get_node_or_null("NamedStand") as MeshInstance3D
			_expect(booth != null and booth.is_visible_in_tree() and booth.layers != 0 and booth.mesh != null
					and booth.mesh.get_aabb().has_volume(),
					"%s at %s has an open ring but no booth mesh" % [name, at])
	for a: Vector2 in looks:
		for b: Vector2 in looks:
			if a != b and a.distance_to(b) < LOOK_NEAR:
				_expect(looks[a] != looks[b], "kebab fronts at %s and %s look the same (%s)" % [a, b, looks[a]])
	# Best times are saved by a stand's number: no front, booth or `gone` line may drop or move one in the list.
	_expect(rings.size() == stands.size(), "%d stands, %d kebab pois with room at the kerb: the saved numbers shift" % [stands.size(), rings.size()])
	for i in mini(rings.size(), stands.size()):
		_expect(Vector2(stands[i]["ring"].x, stands[i]["ring"].z).distance_to(rings[i]) < 0.1, "stand %d's ring is not its poi's: the order changed" % i)
	# The vendors' own lines: each named stand's tag goes to the stand with that board, and never to a `gone` one.
	var shops := Storefronts.new()
	shops.jobs = jobs
	var at := {}
	for id in ["u_zdzicha", "na_cienkim"]:
		for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/places.json"))["places"]:
			if str(p["id"]) == id:
				at[id] = {"at": Notebook.project(origin, p["near"][0], p["near"][1])}
	shops._kebab_boards(at)
	for id: String in at:
		var board: String = Storefronts.NAMED_STANDS[id][0]
		var tag: String = Storefronts.NAMED_STANDS[id][1]
		var with := []
		for i in stands.size():
			if str(stands[i]["tag"]) == tag:
				with.append(str(stands[i]["name"]))
		_expect(with == [board], "the vendor tag %s is on %s, want one stand, %s" % [tag, with, board])
	shops.free()
	for i in stands.size():
		if bool(stands[i]["gone"]):
			_expect(str(stands[i]["tag"]) == "" and jobs.stand_points()[i].x > 1.0e5 and (jobs.stand_frames()[i][0] as Vector3).x > 1.0e5,
					"gone stand %d can still get a tag, a courier or a guest" % i)
			_expect(jobs.stand_trips(Vector2(stands[i]["ring"].x, stands[i]["ring"].z), true, i).is_empty(), "gone stand %d is offered for a trip" % i)
	_expect(n["booth"] <= 5, "%d stands are booths; the rest belong in houses" % n["booth"])
	return "%d in houses, %d booths, %d gone" % [n["front"], n["booth"], n["gone"]]


## F 2026-12-14 ("the kebab stands on the street"): every stand's kiosk, old and new, off the asphalt: not
## inside a carriageway polygon (`carriage`), not on a street-parking strip, not within a road's half width.
## The lane graph alone (KIOSK_LANE) misses parking lanes and the outer half of a wide street.
func _check_off_road(jobs: Jobs, data: Dictionary, carts: Dictionary) -> String:
	var polys: Array = []
	for c: Dictionary in data.get("carriage", []):
		var flat: Array = c["p"]
		var poly := PackedVector2Array()
		for j in range(0, flat.size() - 1, 2):
			poly.append(Vector2(float(flat[j]), float(flat[j + 1])))
		polys.append([poly, Rect2(poly[0], Vector2.ZERO).expand(poly[0])])
		for q in poly:
			polys[-1][1] = (polys[-1][1] as Rect2).expand(q)
	var lines: Array = []  # [points, half width, what]
	for sp: Dictionary in data.get("street_parking", []):
		lines.append([sp["p"], float(sp.get("w", 2.0)) * 0.5, "parking"])
	for r: Dictionary in data.get("roads", []):
		if str(r.get("k", "")) != "service" and not bool(r.get("bridge", false)):
			lines.append([r["p"], float(r.get("w", 6.0)) * 0.5, "road " + str(r.get("name", ""))])
	var cart_lines := lines.duplicate()
	for r: Dictionary in data.get("roads", []):
		if str(r.get("k", "")) == "service" and not bool(r.get("bridge", false)) and not bool(r.get("tunnel", false)):
			cart_lines.append([r["p"], float(r.get("w", 6.0)) * 0.5, "service road"])
	for track: Dictionary in data.get("trams", []) + data.get("rails", []):
		cart_lines.append([track["p"], 1.55, "track"])
	var points: Array = []  # id, centre and margin around the centre, use the extra cart obstacles
	for s: Dictionary in jobs.get("_stands"):
		if not bool(s.get("pav", false)):
			points.append(["booth", Vector2(s["at"].x, s["at"].z), STAND_ROAD_CLEAR, false])
	var cart_clear := Vector2(FrontKit.CART.x, FrontKit.CART.z).length() * 0.5 + 0.07
	for id: String in carts:
		var at: Variant = carts[id]
		if at is Array and at.size() == 2 and (at[0] is float or at[0] is int) and (at[1] is float or at[1] is int):
			points.append([id, Vector2(at[0], at[1]), cart_clear, true])
		else:
			_expect(false, "%s: invalid cart position" % id)
	var bad: Array[String] = []
	for point in points:
		var at: Vector2 = point[1]
		var clear: float = point[2]
		var why := ""
		for pr: Array in polys:
			if not (pr[1] as Rect2).grow(clear).has_point(at):
				continue
			if Geometry2D.is_point_in_polygon(at, pr[0]):
				why = "inside the carriageway"
				break
			var poly: PackedVector2Array = pr[0]
			for j in poly.size():
				var e := at.distance_to(Geometry2D.get_closest_point_to_segment(at, poly[j], poly[(j + 1) % poly.size()]))
				if e < clear:
					why = "%.2f m off the carriageway's edge" % e
					break
			if why != "":
				break
		if why == "":
			for ln: Array in (cart_lines if point[3] else lines):
				var flat: Array = ln[0]
				if not point[3] and (absf(float(flat[0]) - at.x) > 600.0 or absf(float(flat[1]) - at.y) > 600.0):
					continue
				for j in range(0, flat.size() - 3, 2):
					var a := Vector2(float(flat[j]), float(flat[j + 1]))
					var b := Vector2(float(flat[j + 2]), float(flat[j + 3]))
					var d := at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b))
					if d < float(ln[1]) + clear:
						why = "%.1f m from the %s's middle (half width %.1f)" % [d, ln[2], float(ln[1])]
						break
				if why != "":
					break
		if why != "":
			bad.append("%s at %.1f, %.1f %s" % [point[0], at.x, at.y, why])
	if verbose or not bad.is_empty():
		for line in bad:
			print("check_delivery: stand on the road: " + line)
	_expect(bad.is_empty(), "%d kebab stands stand on the road (see above)" % bad.size())
	return "%d booths and carts off the asphalt" % points.size() if bad.is_empty() else "%d on the road" % bad.size()


## 6. The picks through the modelled city (job_places.gd), against the same picks unscored.
func _check_built(jobs: Jobs, graph: LaneGraph, data: Dictionary) -> String:
	var bm := Fakes.BuilderMap.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	bm._roof_x0 = float(bounds[0])
	bm._roof_z0 = float(bounds[1])
	bm._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / bm.ROOF_CELL)
	bm._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / bm.ROOF_CELL)
	var marks = Landmarks.new(bm, data)
	var t0 := Time.get_ticks_usec()
	jobs.places.build(marks.info, graph)
	var build_ms := (Time.get_ticks_usec() - t0) / 1000
	bm.free()
	_expect(jobs.places.ready, "the well-built grid has no sites")
	var stands: Array = jobs.get("_stands")
	var shares: Array[float] = []
	var plain: Array[float] = []
	var times: Array[float] = []
	var raw_times: Array[float] = []
	var scored_cost: Array[float] = []
	var unscored_cost: Array[float] = []
	for i in stands.size():
		if not jobs.stand_open(i):
			continue
		var s: Dictionary = stands[i]
		var from := Vector2(s["ring"].x, s["ring"].z)
		for n in ORDERS_PER_STAND:
			var t1 := Time.get_ticks_usec()
			var pick := jobs._make_kebab_order(i, n)
			times.append(float(Time.get_ticks_usec() - t1) / 1000.0)
			_expect(not pick.is_empty(), "open kebab stand %d at %s found no order for seed %d" % [i, from, n])
			if pick.is_empty():
				continue
			var road: float = pick["road"]
			var lo := jobs._least_road(s.zag)
			_expect(road >= lo and road <= 1000.0,
					"kebab stand %d at %s, order %d: %.0f m outside %.0f–1000 m" % [i, from, n, road, lo])
			shares.append(float(pick["built"]))
			# The same order with no scoring: the first door that fits, as before PR 2.
			jobs.places.ready = false
			var t2 := Time.get_ticks_usec()
			var raw := jobs._make_kebab_order(i, n)
			raw_times.append(float(Time.get_ticks_usec() - t2) / 1000.0)
			jobs.places.ready = true
			scored_cost.append(times[-1] / maxf(raw_times[-1], 0.001))
			var t3 := Time.get_ticks_usec()
			var dist := graph.distances_from(graph.e_b[int(s["edge"])], false)
			unscored_cost.append(raw_times[-1] / maxf(float(Time.get_ticks_usec() - t3) / 1000.0, 0.001))
			if not raw.is_empty():
				plain.append(maxf(jobs.places.trip_share(graph, dist, int(s["edge"]), float(s["s"]), graph.e_a[int(raw["edge"])], int(raw["edge"]), float(raw["s"])), 0.0) \
						if bool(raw["reached"]) else 0.0)
	# Audit (#1497): one known trip scored straight through trip_share is above 0 and is what the
	# pick stored, so a score that went all-zero can't pass on the medians.
	var known := -1
	for i in stands.size():
		if jobs.stand_open(i):
			known = i
			break
	if known >= 0:
		var ks: Dictionary = stands[known]
		var kp := jobs._make_kebab_order(known, 0)
		_expect(not kp.is_empty(), "the known trip from stand %d found no door" % known)
		if not kp.is_empty():
			var kd := graph.distances_from(graph.e_b[int(ks["edge"])], false)
			var direct: float = jobs.places.edge_share(graph, int(ks["edge"]), float(ks["s"]), float(kp["s"])) \
					if int(kp["edge"]) == int(ks["edge"]) and float(kp["s"]) >= float(ks["s"]) \
					else jobs.places.trip_share(graph, kd, int(ks["edge"]), float(ks["s"]), graph.e_a[int(kp["edge"])], int(kp["edge"]), float(kp["s"]))
			_expect(direct > 0.0 and is_equal_approx(direct, float(kp["built"])),
					"the known trip from stand %d: share %.2f, the pick stored %.2f (want the same, above 0)" % [known, direct, float(kp["built"])])
	var med := _median(shares)
	var med_plain := _median(plain)
	_expect(med >= MIN_BUILT, "kebab orders: the way passes modelled sites for a median %d %% (want %d %%)" % [roundi(med * 100.0), roundi(MIN_BUILT * 100.0)])
	_expect(med > med_plain, "kebab orders: scored %d %% is no better than unscored %d %%" % [roundi(med * 100.0), roundi(med_plain * 100.0)])
	_expect(_median(scored_cost) < SCORED_MAX, "a scored pick costs %.2f unscored ones (want under %.1f; %.1f ms)" % [_median(scored_cost), SCORED_MAX, _median(times)])
	_expect(_median(unscored_cost) < UNSCORED_MAX, "an unscored pick costs %.2f road searches (want under %.1f; %.1f ms)" % [_median(unscored_cost), UNSCORED_MAX, _median(raw_times)])
	# ŁUBER: rides from doors in the modelled centre, in the ride's band.
	var ride_shares: Array[float] = []
	var ride_out := 0
	var addrs: Array = jobs.get("_addresses")
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 17
	var tries := 0
	while ride_shares.size() < RIDES and tries < RIDES * 4:
		tries += 1
		var a: Dictionary = addrs[rng2.randi() % addrs.size()]
		if jobs.places.detail(a["door"]) < 0.5:
			continue
		var hit := graph.snap(a["door"], 30.0, Vector2.ZERO, true)
		if hit.is_empty():
			continue
		var pick: Dictionary = jobs.call("_pick_address", hit[0], hit[2], a["door"], JobPlaces.RIDE_MIN, JobPlaces.RIDE_MAX, rng2,
				func(b: Dictionary) -> bool: return b["d"] != "praga")
		if pick.is_empty():
			continue
		if float(pick["road"]) < JobPlaces.RIDE_MIN or float(pick["road"]) > JobPlaces.RIDE_MAX:
			ride_out += 1
		ride_shares.append(float(pick["built"]))
	_expect(ride_out == 0, "%d rides outside %d-%d m" % [ride_out, JobPlaces.RIDE_MIN, JobPlaces.RIDE_MAX])
	_expect(_median(ride_shares) >= MIN_BUILT, "rides: the way passes modelled sites for a median %d %%" % roundi(_median(ride_shares) * 100.0))
	return "%d sites in %d ms; orders %d, built %d %% (unscored %d %%), pick %.1f ms (unscored %.1f; cost x%.2f, x%.2f of a search); rides %d, built %d %%" % [marks.info.size(), build_ms,
			shares.size(), roundi(med * 100.0), roundi(med_plain * 100.0), _median(times), _median(raw_times), _median(scored_cost), _median(unscored_cost), ride_shares.size(), roundi(_median(ride_shares) * 100.0)]


## Exercise the production deal on both banks with story selection and the discovery grid on.
## Include empty requests and receipt previews, which can exhaust the retries.
func _check_offer_cost(jobs: Jobs, graph: LaneGraph) -> String:
	var rides := Rides.new()
	var wallet := SeenWallet.new()
	rides.graph = graph
	rides.jobs = jobs
	rides.map = jobs.map
	rides.dialogue = jobs.dialogue
	rides.wallet = wallet
	rides._stories = Stories.load_all()
	jobs.wallet = wallet
	var search_us: Array[float] = []
	var deal_us: Array[float] = []
	var pay_us: Array[float] = []
	var order_us: Array[float] = []
	var offers := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261231
	for i in 160:
		var e := rng.randi_range(0, graph.e_len.size() - 1)
		if graph.e_bridge[e] == 1 or graph.node_scc[graph.e_b[e]] == 0:
			continue
		var s := (graph.e_s0[e] + graph.e_s1[e]) * 0.5
		var p := graph.point_at(e, s)
		if not graph.in_play(p):
			continue
		var dir := graph.direction(e, s)
		for offset: float in [-9.0, -4.0, 0.0, 4.0, 9.0]:
			var probe := p + Vector2(-dir.y, dir.x) * offset
			_expect(JobPlaces.kerb_has_lane(graph, probe) == (not graph.snap(probe, 3.0).is_empty()),
					"the pavement probe agrees with the ordinary snap at %s" % probe)
		rides._offers = i
		var t := Time.get_ticks_usec()
		var offer := rides._deal([e, 0, s], p, i % 2 == 0)
		deal_us.append(float(Time.get_ticks_usec() - t))
		if not offer.is_empty():
			offers += 1
		t = Time.get_ticks_usec()
		graph.distances_from(graph.e_b[e], false)
		search_us.append(float(Time.get_ticks_usec() - t))
		var stand := i % jobs._stands.size()
		if jobs.stand_open(stand):
			t = Time.get_ticks_usec()
			jobs.hot_pay_range(stand)
			pay_us.append(float(Time.get_ticks_usec() - t))
			t = Time.get_ticks_usec()
			jobs._make_kebab_order(stand, i)
			order_us.append(float(Time.get_ticks_usec() - t))
	rides.free()
	jobs.wallet = null
	wallet.free()
	_expect(deal_us.size() >= 60 and offers >= 40 and pay_us.size() >= 20, "offer cost needs a spread of rides and stands")
	var unit := maxf(1.0, _median(search_us))
	var summary := PackedStringArray()
	for row: Array in [["Łuber", deal_us, DEAL_P90_MAX], ["hot pay", pay_us, UNSCORED_MAX], ["kebab", order_us, UNSCORED_MAX]]:
		var samples: Array = row[1]
		if samples.is_empty():
			continue
		samples.sort()
		var p90 := float(samples[int(samples.size() * 0.9)]) / unit
		_expect(p90 <= float(row[2]), "%s p90 costs %.2f plain road searches (want <= %.1f)" % [row[0], p90, row[2]])
		summary.append("%s p90 %.2fx" % [row[0], p90])
	return ", ".join(summary)


static func _median(v: Array[float]) -> float:
	if v.is_empty():
		return 0.0
	var c := v.duplicate()
	c.sort()
	return c[c.size() / 2]


## 7. New squares first: chains of orders from stand to stand, the visited map marked by each drive.
func _check_fresh(jobs: Jobs, graph: LaneGraph) -> String:
	var means: Array[float] = []
	var built: Array[float] = []
	for blind in [false, true]:
		var w := SeenWallet.new()
		w.blind = blind
		jobs.wallet = w
		var fresh_sum := 0.0
		var count := 0
		var stands: Array = jobs.get("_stands")
		var open: Array[int] = []
		for i in stands.size():
			if jobs.stand_open(i):
				open.append(i)
		# A chain from every open stand: the measure is the visited map's gain over the whole stand set. A
		# sample of the starts swings with what is built (14 Dec: three starts, 10 points by one added stand;
		# 23 Dec: eight starts, +6 where all 32 give +11, by nine new houses).
		for roll in FRESH_ROLLS:
			for start in open.size():
				w.cells.clear()
				var i: int = open[start]
				for n in CHAIN:
					var s: Dictionary = stands[i]
					var rng := RandomNumberGenerator.new()
					rng.seed = n * 7907 + i * 131 + 3 + roll * 1000003
					var pick: Dictionary = jobs.call("_pick_address", s["edge"], s["s"], Vector2(s["ring"].x, s["ring"].z), JobPlaces.DELIVERY_MIN, JobPlaces.DELIVERY_MAX, rng,
							func(_a: Dictionary) -> bool: return true)
					if pick.is_empty():
						break
					# The squares this drive passes, against what was seen before it (the same measure both ways).
					var cells := {}
					var dist := graph.distances_from(graph.e_b[int(s["edge"])], false)
					if bool(pick["reached"]):
						jobs.places.trip_share(graph, dist, int(s["edge"]), float(s["s"]), graph.e_a[int(pick["edge"])], int(pick["edge"]), float(pick["s"]), cells)
					var fresh := 0
					for c: int in cells:
						fresh += 0 if w.cells.has(c) else 1
						w.cells[c] = true
					fresh_sum += float(fresh) / float(maxi(cells.size(), 1))
					if not blind:
						built.append(float(pick["built"]))
					count += 1
					# The next stand: the open one nearest the door, not this one.
					var door: Vector2 = pick["door"]
					var best := -1
					var best_d := INF
					for k in open:
						var d := Vector2(stands[k]["ring"].x, stands[k]["ring"].z).distance_to(door)
						if k != i and d < best_d:
							best_d = d
							best = k
					i = best
		means.append(fresh_sum / float(maxi(count, 1)))
		jobs.wallet = null
		w.free()
	_expect(means[0] >= means[1] + MIN_FRESH_GAIN, "new squares per drive: %d %% with the visited map, %d %% without (want +%d)" % [
			roundi(means[0] * 100.0), roundi(means[1] * 100.0), roundi(MIN_FRESH_GAIN * 100.0)])
	_expect(_median(built) >= MIN_BUILT, "with the visited map the way still passes modelled sites for a median %d %%" % roundi(_median(built) * 100.0))
	# The novelty: 1 with nothing seen, 0 with every well-built square seen.
	_expect(is_equal_approx(jobs.places.novelty(func(_c: int) -> bool: return false), 1.0)
			and is_equal_approx(jobs.places.novelty(func(_c: int) -> bool: return true), 0.0), "the novelty's ends")
	_expect(is_equal_approx(JobPlaces.score(0.5, 0.5, 0.5, 1.0, true) - JobPlaces.score(0.5, 0.5, 0.5, 1.0, false), JobPlaces.PLACE_W),
			"a notebook place near the door adds PLACE_W")
	# Review fix (Codex, 2026-12-10): the bonus follows the notebook: a found place gives none.
	var ctx: Object = load("res://scripts/game_ctx.gd").new()
	var nb := FakeNotes.new()
	nb.places = [{"id": "a", "at": Vector2(5.0, 5.0)}, {"id": "b", "at": Vector2(500.0, 5.0)}, {"id": "c"}]
	var sw := SeenWallet.new()
	sw.notes = {"b": 20261210}
	ctx.set("notes", nb)
	var old_ctx: Variant = jobs.get("_ctx_ref")
	jobs.set("_ctx_ref", ctx)
	jobs.wallet = sw
	var unfound: PackedVector2Array = jobs.call("_unfound_places")
	_expect(unfound.size() == 1 and unfound[0] == Vector2(5.0, 5.0), "the notebook's unfound places: %s (want only a's)" % [unfound])
	sw.notes["a"] = 20261210
	_expect((jobs.call("_unfound_places") as PackedVector2Array).is_empty(), "a place found takes its bonus away")
	jobs.set("_ctx_ref", old_ctx)
	jobs.wallet = null
	nb.free()
	sw.free()
	if ctx is Node:
		ctx.free()
	return "new squares %d %% with the visited map, %d %% without, built %d %%" % [roundi(means[0] * 100.0), roundi(means[1] * 100.0), roundi(_median(built) * 100.0)]
