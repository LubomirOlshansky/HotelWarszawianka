extends RefCounted
## A sow and her piglets cross a straight piece of road on the street-moment beat. Traffic owns
## their stop lines. The family has no physics bodies and uses the park boars' single toy mesh.

const Models := preload("res://scripts/boar_models.gd")
const Boars := preload("res://scripts/dziki_rules.gd")
const Buffers := preload("res://scripts/instance_buffers.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Ahead := preload("res://scripts/route_ahead.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")

const KIND := &"boar_crossing"
const COUNT := 7
const HARD_END := 12.0
## The old four-lane crossing cleared in 7.5 s. Keep that limit if nobody comes within waiting range.
const UNATTENDED_END := 7.5
const UNATTENDED_EXIT := 3.2
const START_NEAR := 55.0
const START_FAR := 85.0
const ARRIVE := 24.0
const WAIT_NEAR := 40.0
const WAIT_MAX := 6.0
const LEAVE_TIME := 4.0
const BOLT_NEAR := 12.0
const BUNCH_GAP := 1.35
## The piglets trot one behind another after the sow: metres back to the first and between them, and how far each
## strays to its side. Pairs side by side ran into one shape behind the car.
const YOUNG := 3
## Who waits this near behind the end of the way is in sight there (m); the box in _site keeps BEND clear.
const STAND_BACK := 1.0
const FIRST_GAP := 1.8
const FILE_GAP := 1.35
const STRAY := 0.1
## Once across they run on along the pavement, off the lanes, until nobody sees them: m/s, how far at most, and
## the metres over which the last sight of them shrinks away (45 m on that is a few pixels).
const RUN := 4.2
const RUN_FAR := 45.0
## They leave the crossing on a quarter circle of this radius (m): round a sharp corner the pairs ran up on each other.
const BEND := 1.4
const RUN_LEAST := 20.0
const FADE := 3.0
## How fast one grows to its size where it steps out (a share a second).
const GROW := 1.6
## The size they start from: who still has it was never drawn. (A 32-bit array holds 0.25 exactly.)
const UNSEEN := 0.25
## The kerbstone stands above the ground's height: they step over it this high (m), from this far away.
const KERB_LIFT := 0.06
const KERB_REACH := 0.7
## Where that is, from the end of the way (VERGE is the whole step from the lane).
const KERB_IN := 1.25
## They keep clear of trunks and posts: the run may lie this much further from the kerb (m), swung to over its first
## SWING metres. A pair is WIDE m from its middle to a flank. The trees are read SCAN a frame.
const ASIDE: Array[float] = [0.0, -1.2, 0.7, 1.4, 2.1, 2.8, 3.5]
const SWING := 4.0
const WIDE := 0.85
const SCAN := 2400
## Metres either way along the kerb that the family needs free of trees for its corner.
const TURN_ROOM := 2.0
const TURN_BACK := 0.38
const SOW_SCALE := 1.15
const PIGLET_SCALE := 1.25
const MOUTH := 13.0
const VERGE := 1.5
const COLOUR := Color("#d1a56c")

var life: Node
var on := true
var ready_at := 0.0
var sent := 0
var age := 0.0
var site := {}
var positions := PackedVector3Array()
var fleeing := false
var _rails: Array[PackedVector2Array] = []
var _rail_bounds: Array[Rect2] = []
var _parks: Array[PackedVector2Array] = []
var _park_bounds: Array[Rect2] = []
var _family: Array[Dictionary] = []
var _cursor := PackedFloat32Array()
var _phases := PackedFloat32Array()
var _grown := PackedFloat32Array()
var _escape := PackedFloat32Array()
## Each animal's metres along the pavement after its crossing, the end it left by, and its coat.
var _beyond := PackedFloat32Array()
var _left_by := PackedInt32Array()
var _tones := PackedFloat32Array()
## Where the pavement run goes: the edge, its place, the way (1 or -1) and the metres of road there.
var _run := {}
var _leaving := false
## The map's trees (six numbers each, shared with the map), the next one to read, those by this road as (s, off).
var _trees := PackedFloat32Array()
var _tree_i := -1
var _trunks := PackedVector2Array()
## The line being judged (both sides' lines in one row) and the fewest things in the way on this side so far.
var _line_i := 0
var _fewest := 0
var _look_t := 0.0
var _mm: MultiMesh
var _instance: RID
var _material: ShaderMaterial
var _buf := PackedFloat32Array()
var _pause_at := INF
var _arrive_at := INF
var _leave_at := INF
var _clear_at := INF
var _walk_out := 0.0
var _tail_turn := 0.0
var _stopped := 0.0
var _last_closing := 0.0
var _honk_until := -INF
var _said := false
var _player_near := false
var _last_horn := 0.0
var _honks := 0
var _honk_limit := 2
var _speaker: Traffic.Driver
var _speaker_generation := -1


func _init(owner: Node) -> void:
	life = owner


func setup(world: World3D, data: Dictionary) -> void:
	for row: Dictionary in data.get("trams", []):
		if int(row.get("dk", -1)) < 0:
			_index_shape(row["p"], _rails, _rail_bounds)
	for row: Dictionary in data.get("areas", []):
		if String(row.get("k", "")) in ["park", "grass", "wood"]:
			_index_shape(row["p"], _parks, _park_bounds)
	var trees: Variant = data.get("trees3d")
	if trees is PackedFloat32Array:
		_trees = trees
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	Buffers.prepare(_mm)
	_mm.mesh = Models.mesh()
	_mm.instance_count = COUNT
	_mm.visible_instance_count = 0
	_buf.resize(COUNT * 16)
	_cursor.resize(COUNT)
	_phases.resize(COUNT)
	_grown.resize(COUNT)
	_escape.resize(COUNT)
	_beyond.resize(COUNT)
	_left_by.resize(COUNT)
	_tones.resize(COUNT)
	positions.resize(COUNT)
	_material = Models.material().duplicate() as ShaderMaterial
	_material.set_shader_parameter(&"street_family", true)
	if world != null:
		_instance = RenderingServer.instance_create2(_mm.get_rid(), world.scenario)
		RenderingServer.instance_geometry_set_material_override(_instance, _material.get_rid())
		RenderingServer.instance_geometry_set_cast_shadows_setting(_instance, RenderingServer.SHADOW_CASTING_SETTING_OFF)
		RenderingServer.instance_set_visible(_instance, false)


func dispose() -> void:
	if (active() or leaving()) and is_instance_valid(life.traffic):
		var traffic: Traffic = life.traffic
		traffic.crossing_lines = {}
	if _instance.is_valid():
		RenderingServer.free_rid(_instance)
		_instance = RID()


static func _index_shape(flat: Array, shapes: Array[PackedVector2Array], bounds: Array[Rect2]) -> void:
	if flat.size() < 4:
		return
	var points := PackedVector2Array()
	var box := Rect2(Vector2(flat[0], flat[1]), Vector2.ZERO)
	for i in range(0, flat.size() - 1, 2):
		var p := Vector2(flat[i], flat[i + 1])
		points.append(p)
		box = box.expand(p)
	shapes.append(points)
	bounds.append(box)


func active() -> bool:
	return not site.is_empty()


## The encounter ended and the family is still running to or along the pavement.
func leaving() -> bool:
	return _leaving


## Metres behind the sow's place for animal `i`.
static func _back(i: int) -> float:
	return 0.0 if i == 0 else FIRST_GAP + FILE_GAP * float(i - 1)


func rested() -> bool:
	return life._clock >= ready_at


## Aim five seconds down the route, with room for the family to step out from the verge.
func send(v: Array, near: bool, peers: Array) -> bool:
	if not on or life._big_out() or life._peer_active() or not rested() or not _family.is_empty() or life._quiet_new(v) or _mm == null:
		return false
	var car: Node3D = life.car
	var facing := -car.global_basis.z
	var p: Vector3 = v[0]
	var ask := Ahead.Request.new()
	ask.arrival = Vector2(START_NEAR, START_FAR)
	var wanted := clampf(float(v[1]) / 3.6 * 5.0, START_NEAR, START_FAR)
	ask.end_room = MOUTH
	var best := {}
	var best_score := INF
	for c: Dictionary in Ahead.candidates(life.graph, {}, p, Vector2(facing.x, facing.z), 1.0, ask):
		var trial := _site(c["edge"], c["s"], c["lane"])
		if trial.is_empty():
			continue
		var at := _flat(trial["mid"])
		var gap := at.distance_to(_flat(p))
		if gap < START_NEAR - 0.1 or gap > START_FAR or (not near and not Rules.site_free(at, true, life._recency, peers)):
			continue
		var score := absf(gap - wanted) - 5.0 * int(trial["verge"])
		if score < best_score:
			best_score = score
			best = trial
	if best.is_empty():
		return false
	_begin(best)
	return true


func _site(e: int, s: float, lane := 0) -> Dictionary:
	var g: LaneGraph = life.graph
	var traffic: Traffic = life.traffic
	var mid := g.point_at(e, s)
	var direction := g.direction(e, s)
	var side := Vector2(-direction.y, direction.x)
	var low := g.lane_offset(e, 0) - g.e_lw[e] * 0.5
	var high := g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5
	var lines: Dictionary[int, float] = {e: s}
	var rev := g.e_reverse[e]
	if rev >= 0:
		var rs := g.project(rev, mid)
		var other := g.point_at(rev, rs)
		var shift := (other - mid).dot(side)
		if other.distance_to(mid) > 4.0 or g.direction(rev, rs).dot(direction) > -0.98:
			return {}
		lines[rev] = rs
		low = minf(low, shift - g.lane_offset(rev, g.e_lanes[rev] - 1) - g.e_lw[rev] * 0.5)
		high = maxf(high, shift - g.lane_offset(rev, 0) + g.e_lw[rev] * 0.5)
	for edge: int in lines:
		var at := lines[edge]
		if g.e_lanes[edge] > 2 or g.e_tn[edge] >= 0 or g.e_dk[edge] >= 0 or g.e_bridge[edge] != 0 				or at < g.e_s0[edge] + MOUTH or at > g.e_s1[edge] - MOUTH 				or g.closed_at(edge, at - 5.0) or g.closed_at(edge, at + 5.0) 				or g.direction(edge, at - 9.0).dot(g.direction(edge, at + 9.0)) < 0.98 				or not g.crossing_site_clear(edge, at, 5.0):
			return {}
	# Endpoints stand on the pavement. Painted lane centres give the edges even on an asymmetric way.
	var start := mid + side * (low - VERGE)
	var finish := mid + side * (high + VERGE)
	var span := start.distance_to(finish)
	if span > 19.0 or _rails_cross(start, finish) or not traffic.crossing_clear(lines, true):
		return {}
	if _under_tree(start, direction) or _under_tree(finish, direction):
		return {}
	var y := g.height(e, s)
	var from := _verge(start, -side, y, lines)
	var to := _verge(finish, side, y, lines)
	if from < 0 or to < 0:
		return {}
	# Start from the kerb closest to the player's lane, so the sow reaches it before the driver.
	var lane_centre := g.point_at(e, s, g.lane_offset(e, lane))
	var to_lane := start.distance_to(lane_centre)
	if to_lane > span * 0.5 or (is_equal_approx(to_lane, span * 0.5) and from < to):
		to_lane = finish.distance_to(lane_centre)
		var swap := start
		start = finish
		finish = swap
	var a := _on_ground(start, y)
	var b := _on_ground(finish, y)
	var world := traffic.get_world_3d()
	if world != null:
		# As wide as the family: a ray down the middle let the piglets brush a lamp post.
		var box := BoxShape3D.new()
		box.size = Vector3(WIDE * 2.0, 0.3, a.distance_to(b) + BEND * 2.0)
		var ask := PhysicsShapeQueryParameters3D.new()
		ask.shape = box
		ask.collision_mask = 1
		ask.transform = Transform3D(Basis.looking_at(b - a), (a + b) * 0.5 + Vector3.UP * 0.6)
		if not world.direct_space_state.intersect_shape(ask, 1).is_empty():
			return {}
	return {"start": a, "finish": b, "mid": Vector3(mid.x, y, mid.y), "span": span, "wait": to_lane, "lines": lines, "verge": maxi(from, to)}


## A trunk may stand where the family steps up or turns along the pavement: it would walk through it.
func _under_tree(kerb: Vector2, along: Vector2) -> bool:
	var map: Node3D = life.traffic.map
	if map == null or not map.has_method("crown_over"):
		return false
	for metres: float in [0.0, -TURN_ROOM, TURN_ROOM]:
		var p := kerb + along * metres
		if map.crown_over(p.x, p.y):
			return true
	return false


func _rails_cross(from: Vector2, to: Vector2) -> bool:
	var box := Rect2(from, Vector2.ZERO).expand(to).grow(2.0)
	for i in _rails.size():
		if not _rail_bounds[i].grow(1.8).intersects(box):
			continue
		var rail := _rails[i]
		for j in rail.size() - 1:
			var near := Geometry2D.get_closest_points_between_segments(from, to, rail[j], rail[j + 1])
			if near[0].distance_squared_to(near[1]) < 2.25:
				return true
	return false


## Keep the pavement clear of adjoining roads and shores. Prefer a park, then a wide verge.
func _verge(p: Vector2, out: Vector2, y: float, edges: Dictionary[int, float]) -> int:
	var traffic: Traffic = life.traffic
	var g: LaneGraph = life.graph
	var map := traffic.map
	if not g.in_play(p) or (map != null and map.has_method("shore_distance") and map.shore_distance(p.x, p.y) > 0.0):
		return -1
	for metres: float in [0.0, 3.0]:
		var q := p + out * metres
		var hit := g.snap(q, 3.0, Vector2.ZERO, false, false, false, false, y)
		if not hit.is_empty() and not edges.has(hit[0]):
			return -1 if metres == 0.0 else 0
	var behind := p + out * 3.0
	for i in _parks.size():
		if _park_bounds[i].has_point(behind) and Geometry2D.is_point_in_polygon(behind, _parks[i]):
			return 2
	if map != null and map.has_method("ground_mix_at"):
		var mix: Vector2 = map.ground_mix_at(behind)
		if mix.x > 0.35:
			return 2
		if mix.y > 0.3:
			return 0
	return 1


func _on_ground(p: Vector2, road_y: float) -> Vector3:
	var map: Node3D = life.traffic.map
	var y: float = map.ground_height(p.x, p.y) if map != null else road_y
	return Vector3(p.x, clampf(y + 0.04, road_y - 0.1, road_y + 0.2), p.y)


func _begin(chosen: Dictionary) -> void:
	site = chosen
	age = 0.0
	fleeing = false
	_honks = 0
	_pause_at = INF
	_arrive_at = INF
	_leave_at = INF
	_clear_at = HARD_END
	_stopped = 0.0
	_last_closing = 0.0
	_honk_until = -INF
	_said = false
	_player_near = false
	_speaker = null
	_speaker_generation = -1
	_last_horn = -INF
	var rng: RandomNumberGenerator = life._rng
	_family = Boars.family(rng, COUNT, false, 5)
	_family.resize(YOUNG + 1)
	_honk_limit = rng.randi_range(2, 3)
	positions.fill(Vector3.INF)
	for i in _family.size():
		_cursor[i] = -0.35 - _back(i)
		_tones[i] = _family[i]["tone"]
	_phases.fill(0.0)
	_grown.fill(UNSEEN)
	_beyond.fill(0.0)
	_left_by.fill(0)
	_leaving = false
	_run = _way_out()
	_tree_i = 0
	_line_i = 0
	_trunks.clear()
	var traffic: Traffic = life.traffic
	traffic.crossing_lines = site["lines"]
	life._recency.reset_action()
	sent += 1
	_mm.custom_aabb = AABB(site["start"], Vector3.ZERO).expand(site["finish"]).grow(float(_run["far"]) + 2.5)
	if _instance.is_valid():
		RenderingServer.instance_set_visible(_instance, true)
	var serial := sent
	_report(Exposure.Stage.PLACED)
	_report(Exposure.Stage.ACTION, func() -> Array[Vector3]:
		return [positions[0], positions[1]] if active() and sent == serial else [])
	life._log("boars %d on %s, %s" % [sent, life.graph.e_name[traffic.crossing_lines.keys()[0]], str(site["mid"])])


## Away from the player where the road goes on far enough, else past him: he is soon beyond them.
func _way_out() -> Dictionary:
	var g: LaneGraph = life.graph
	var lines: Dictionary[int, float] = site["lines"]
	var e: int = lines.keys()[0]
	var s := lines[e]
	var mid := _flat(site["mid"])
	var away := 1.0 if g.direction(e, s).dot(mid - _flat(life.car.global_position)) >= 0.0 else -1.0
	var ahead := g.e_s1[e] - s if away > 0.0 else s - g.e_s0[e]
	var back := g.e_s1[e] - g.e_s0[e] - ahead
	if ahead < RUN_LEAST and back > ahead:
		away = -away
		ahead = back
	var ends: Array[Vector3] = [site["start"], site["finish"]]
	var direction := g.direction(e, s)
	var side := Vector2(-direction.y, direction.x)
	return {"edge": e, "s": s, "way": away, "far": minf(ahead, RUN_FAR), "ends": ends,
			"off": [(_flat(ends[0]) - mid).dot(side), (_flat(ends[1]) - mid).dot(side)],
			"across": _flat(ends[1] - ends[0]).normalized(), "aside": [0.0, 0.0]}


## Read the trees by the road a slice a frame, then choose the clearest line on each side. Long done before
## the first of them is across.
func _look_for_trunks() -> void:
	var mid := _flat(site["mid"])
	var reach: float = float(_run["far"]) + 6.0
	var stop := mini(_trees.size() - 5, _tree_i + SCAN * 6)
	var g: LaneGraph = life.graph
	var e: int = _run["edge"]
	while _tree_i < stop:
		var x := _trees[_tree_i] - mid.x
		if absf(x) < reach and absf(_trees[_tree_i + 1] - mid.y) < reach:
			var p := Vector2(_trees[_tree_i], _trees[_tree_i + 1])
			var s := g.project(e, p)
			var d := g.direction(e, s)
			_trunks.append(Vector2(s, (p - g.point_at(e, s)).dot(Vector2(-d.y, d.x))))
		_tree_i += 6
	if _tree_i < _trees.size() - 5:
		return
	# One line a frame: each asks the physics some ten times.
	var end := _line_i / ASIDE.size()
	var more := ASIDE[_line_i % ASIDE.size()]
	if more == 0.0:
		_fewest = 1 << 20
	var hits := _in_the_way(end, more)
	if hits < _fewest:
		_fewest = hits
		_run["aside"][end] = more
	_line_i = (end + 1) * ASIDE.size() if hits == 0 else _line_i + 1
	if _line_i >= ASIDE.size() * 2:
		_tree_i = -1


## Trunks, posts and walls on the run from `end` with `more` metres aside.
func _in_the_way(end: int, more: float) -> int:
	var hits := 0
	var far: float = _run["far"]
	for t in _trunks:
		var out: float = (t.x - float(_run["s"])) * float(_run["way"])
		if out > -WIDE and out < far and absf(t.y - _off(end, more, out)) < WIDE:
			hits += 1
	var world: World3D = life.traffic.get_world_3d()
	if world == null:
		return hits
	var box := BoxShape3D.new()
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = box
	var g: LaneGraph = life.graph
	var y: float = _run["ends"][end].y
	var last := _on_run(g, end, more, 0.0)
	var out := 0.0
	while out < far:
		out = minf(out + 5.0, far)
		var here := _on_run(g, end, more, out)
		var way := here - last
		var middle := (here + last) * 0.5
		box.size = Vector3(WIDE * 1.4, 0.5, way.length())
		var ground: float = _ground(Vector3(middle.x, y, middle.y), y)
		ask.transform = Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.y)), Vector3(middle.x, ground + 0.7, middle.y))
		hits += world.direct_space_state.intersect_shape(ask, 4).size()
		last = here
	return hits


## How far from the road's middle line the run lies `along` metres down the road: round the bend, then to its line.
func _off(end: int, more: float, along: float) -> float:
	var off: float = _run["off"][end]
	var left := maxf(BEND - along, 0.0)
	return off + signf(off) * (sqrt(maxf(BEND * BEND - left * left, 0.0)) + more * smoothstep(BEND, BEND + SWING, along))


## The point `out` metres of trotting from the end of the crossing.
func _on_run(g: LaneGraph, end: int, more: float, out: float) -> Vector2:
	var along := BEND * (1.0 - cos(minf(out / BEND, PI * 0.5))) + maxf(out - BEND * PI * 0.5, 0.0)
	return g.point_at(_run["edge"], float(_run["s"]) + float(_run["way"]) * along, _off(end, more, along))


## The first horn holds the look for a beat, then another sends the family on. A horn in the
## danger zone still scares them away immediately.
func honk(at: Vector3) -> void:
	if not active() or fleeing or at.distance_squared_to(site["mid"]) > Boars.HORN_M * Boars.HORN_M:
		return
	var p := _flat(at)
	var line := Geometry2D.get_closest_point_to_segment(p, _flat(site["start"]), _flat(site["finish"]))
	if p.distance_squared_to(line) <= BOLT_NEAR * BOLT_NEAR:
		_flee(site["span"])
		return
	if is_finite(_leave_at):
		return
	if is_finite(_honk_until):
		_depart()
	else:
		_honk_until = age + 1.0
		_report(Exposure.Stage.RESPONDED)


func _flee(span: float) -> void:
	if fleeing:
		return
	fleeing = true
	for i in _family.size():
		_escape[i] = 0.0 if _cursor[i] < span * 0.5 else span
	_report(Exposure.Stage.RESPONDED)
	if life.sfx != null:
		life.sfx.play_at("boar_grunt", site["mid"])


func _depart() -> void:
	_leave_at = age
	var limit := HARD_END if _player_near else UNATTENDED_END
	_clear_at = minf(limit, minf(_arrive_at, age) + LEAVE_TIME)
	var tail := _family.size() - 1
	var span: float = site["span"]
	_tail_turn = maxf(0.0, _cursor[tail] - 0.7)
	_walk_out = maxf(1.8, (span - _cursor[tail - 1] + BUNCH_GAP) / maxf(_clear_at - age - 0.25, 0.1))


## Use closing speed to start the bolt well before a fast car reaches the stripe. A driver
## already braking to a stop outside the danger zone can still see the sow waiting.
func _approach(dt: float, here: Vector2, vel: Vector2, from: Vector2, to: Vector2, span: float) -> bool:
	var nearest := Geometry2D.get_closest_point_to_segment(here, from, to)
	var gap := here.distance_to(nearest)
	var closing := vel.dot(nearest - here) / maxf(gap, 0.01)
	var brake := maxf((_last_closing - closing) / dt, 0.0)
	_last_closing = closing
	var too_fast := closing > 2.0 and gap < 4.5 + closing and closing * closing > 2.0 * brake * (gap - BOLT_NEAR)
	if closing > 0.65 and (gap <= BOLT_NEAR or too_fast):
		_flee(span)
	var soon := here + vel * maxf(dt * 2.0, 0.12)
	var sweep := Geometry2D.get_closest_points_between_segments(here, soon, from, to)
	if sweep[0].distance_squared_to(sweep[1]) < 4.2 * 4.2:
		return false
	_player_near = _player_near or gap <= WAIT_NEAR
	_stopped = _stopped + dt if gap <= WAIT_NEAR and vel.length_squared() <= 0.65 * 0.65 else 0.0
	if not is_finite(_arrive_at):
		if gap <= ARRIVE:
			_arrive_at = age
		elif _stopped >= 1.0:
			_arrive_at = age - _stopped
	return true


func frame(dt: float) -> void:
	if dt <= 0.0:
		return
	age = minf(age + dt, HARD_END)
	if _tree_i >= 0:
		_look_for_trunks()
	var traffic: Traffic = life.traffic
	if age >= _clear_at or not traffic.crossing_clear(traffic.crossing_lines, false):
		end()
		return
	var car: Node3D = life.car
	var me := car.global_position
	var from: Vector3 = site["start"]
	var to: Vector3 = site["finish"]
	var span: float = site["span"]
	var hold_m: float = site["wait"]
	var here := _flat(me)
	if absf(me.y - from.y) < 2.0 and not _approach(dt, here, _flat(traffic.player_vel), _flat(from), _flat(to), span):
		end()
		return
	if not fleeing and not is_finite(_leave_at) and is_finite(_pause_at):
		var timed_out := age - _pause_at >= WAIT_MAX
		var unattended := not _player_near and age >= UNATTENDED_END - UNATTENDED_EXIT
		if timed_out or unattended or (is_finite(_arrive_at) and age >= _honk_until):
			_depart()
	var dir := _flat(to - from).normalized()
	var yaw := Boars.yaw_of(dir)
	var drawn := 0
	var crossing := 0
	for i in _family.size():
		var old := _cursor[i]
		var t := _advance(i, old, hold_m, span, dt)
		_cursor[i] = t
		if t < -STAND_BACK or t >= span or (fleeing and t == 0.0):
			positions[i] = Vector3.INF
			if t >= span or old > 0.0 or _beyond[i] > 0.0 or (t == 0.0 and _grown[i] > UNSEEN):
				_left_by[i] = 1 if t >= span else 0
				drawn = _run_on(i, drawn, dt)
			continue
		crossing += 1
		var at := from.lerp(to, t / span) + _beside(i, dir)
		at.y += _over_kerb(minf(t, span - t))
		positions[i] = at
		# The cursor is stored rounded: one that stands still may seem to back up by less than a hair.
		var face := yaw + PI if t < old - 0.0005 else yaw
		var speed := absf(t - old) / dt
		var size := SOW_SCALE if i == 0 else PIGLET_SCALE
		var waiting := not fleeing and not is_finite(_leave_at) and is_finite(_pause_at)
		var look := 0.0
		if i == 0 and waiting:
			var head := Boars.yaw_of((here - _flat(at)).normalized())
			look = clampf(wrapf(head - yaw, -PI, PI), -1.38, 1.38) * clampf((age - _pause_at) * 5.0, 0.0, 1.0)
		var sits := waiting and speed <= 0.02 and (i == _family.size() - 1 or (i == 0 and age < _honk_until))
		# They come out of the verge at 55 m or more: grown in half a second, not from one frame to the next.
		_grown[i] = minf(1.0, _grown[i] + dt * GROW)
		_draw(i, drawn, at, face, size * _grown[i], speed, dt, look, sits, not fleeing)
		drawn += 1
	if crossing == 0 and (fleeing or is_finite(_leave_at)):
		end()
		return
	if drawn > 0:
		_mm.visible_instance_count = drawn
		Buffers.send(_mm.get_rid(), _buf)


## The lift over the kerbstone, `far` metres from the nearer end of the way.
static func _over_kerb(far: float) -> float:
	return KERB_LIFT * clampf(1.5 - 1.5 * absf(far - KERB_IN) / KERB_REACH, 0.0, 1.0)


## Animal `i`'s step to its side of the file, across the way `dir`.
func _beside(i: int, dir: Vector2) -> Vector3:
	if i == 0:
		return Vector3.ZERO
	return Vector3(-dir.y, 0.0, dir.x) * (STRAY if i % 2 == 0 else -STRAY)


func _draw(i: int, slot: int, at: Vector3, face: float, size: float, speed: float, dt: float, look: float, sits: bool,
		calm: bool) -> void:
	var kind := Models.SOW if i == 0 else Models.PIGLET
	var grown := SOW_SCALE if i == 0 else PIGLET_SCALE
	var gait := Models.gait(speed, grown, kind)
	if i == 0 and calm:
		gait = minf(gait, 1.0)
	if speed > 0.02:
		_phases[i] = fposmod(_phases[i] + speed * dt / Models.stride(gait, grown, kind), 1.0)
	else:
		_phases[i] = Models.idle(_phases[i], dt)
	var custom := Models.custom(kind, _phases[i], gait, 0.0, i > 0, _tones[i])
	custom.b = look
	if sits:
		custom.a += 4.0
	CityLife.put(_buf, slot, at, face, Vector3.ONE * size, custom, custom.a)


## One step of animal `i` along the pavement, drawn at `slot`. Gives the next free slot.
func _run_on(i: int, slot: int, dt: float) -> int:
	var far: float = _run["far"]
	# As fast as those still on the road, or they run into the one in front.
	_beyond[i] += maxf(RUN, _walk_out if _beyond[i] < SWING and not fleeing else 0.0) * dt
	var out := _beyond[i]
	if out >= far:
		return slot
	var g: LaneGraph = life.graph
	var e: int = _run["edge"]
	var s: float = _run["s"]
	var way: float = _run["way"]
	var corner: Vector3 = _run["ends"][_left_by[i]]
	var along := g.direction(e, s + way * out) * way
	var p := _on_run(g, _left_by[i], _run["aside"][_left_by[i]], out)
	var turn := clampf(out / (BEND * PI * 0.5), 0.0, 1.0)
	var across: Vector2 = _run["across"] * (1.0 if _left_by[i] == 1 else -1.0)
	var at := Vector3(p.x, corner.y, p.y) + _beside(i, across.slerp(along, turn))
	at.y = _on_ground(_flat(at), corner.y).y if out < 6.0 else _ground(at, corner.y)
	_draw(i, slot, at, lerp_angle(Boars.yaw_of(across), Boars.yaw_of(along), turn),
			(SOW_SCALE if i == 0 else PIGLET_SCALE) * clampf((far - out) / FADE, 0.05, 1.0), RUN, dt, 0.0, false, false)
	return slot + 1


func _ground(at: Vector3, road_y: float) -> float:
	var map: Node3D = life.traffic.map
	return map.ground_height(at.x, at.z) + 0.04 if map != null else road_y


## The family after end(): those still between the kerbs hurry over, then all run off along the pavement.
func run_off(dt: float) -> void:
	if dt <= 0.0 or not _leaving:
		return
	var from: Vector3 = _run["ends"][0]
	var to: Vector3 = _run["ends"][1]
	var span := from.distance_to(to)
	var across: Vector2 = _run["across"]
	var drawn := 0
	var in_road := false
	for i in COUNT:
		if _left_by[i] < 0:
			continue
		var t := _cursor[i]
		var goal := span * float(_left_by[i])
		if not is_equal_approx(t, goal):
			_cursor[i] = move_toward(t, goal, Boars.SPEED[Boars.FLEE] * dt)
			in_road = in_road or (_cursor[i] > 0.0 and _cursor[i] < span)
			var face := Boars.yaw_of(across if _left_by[i] == 1 else -across)
			_draw(i, drawn, from.lerp(to, _cursor[i] / span) + _beside(i, across), face, SOW_SCALE if i == 0 else PIGLET_SCALE,
					Boars.SPEED[Boars.FLEE], dt, 0.0, false, false)
			drawn += 1
		else:
			drawn = _run_on(i, drawn, dt)
	var traffic: Traffic = life.traffic
	if not in_road and not traffic.crossing_lines.is_empty():
		traffic.crossing_lines = {}
	_look_t += dt
	if drawn == 0 or (not in_road and _look_t >= 0.25 and not _in_view(drawn)):
		_hide()
		return
	_mm.visible_instance_count = drawn
	Buffers.send(_mm.get_rid(), _buf)


func _in_view(drawn: int) -> bool:
	_look_t = 0.0
	var cam: Camera3D = life.traffic.cam
	if cam == null or not cam.is_inside_tree():
		return false
	for k in drawn:
		if cam.is_position_in_frustum(Vector3(_buf[k * 16 + 3], _buf[k * 16 + 7] + 0.4, _buf[k * 16 + 11])):
			return true
	return false


func _hide() -> void:
	_leaving = false
	_mm.visible_instance_count = 0
	if _instance.is_valid():
		RenderingServer.instance_set_visible(_instance, false)


func _advance(i: int, old: float, hold_m: float, span: float, dt: float) -> float:
	if fleeing:
		return old if (old < 0.0 and _grown[i] == UNSEEN) or old >= span else move_toward(old, _escape[i], Boars.SPEED[Boars.FLEE] * dt)
	if not is_finite(_leave_at):
		# Who has no room behind the sow yet stays in the verge until the file moves on.
		var place := hold_m - _back(i)
		var target := place if i > 0 and place < 0.0 else maxf(0.05, place)
		var pace := maxf(1.55, hold_m / 2.7) + (0.18 if i > 0 else 0.0)
		var next := move_toward(old, target, pace * dt)
		if i == 0 and next >= target and not is_finite(_pause_at):
			_pause_at = age
		return next
	if i < _family.size() - 1:
		return minf(span, old + _walk_out * dt)
	if age - _leave_at < TURN_BACK:
		return move_toward(old, _tail_turn, 3.4 * dt)
	var ahead := _cursor[i - 1] + _beyond[i - 1]  # it may be off the road and running on already
	var limit := clampf(ahead - BUNCH_GAP, old, span)
	return minf(limit, old + maxf(Boars.SPEED[Boars.FLEE], (span - old) / maxf(_clear_at - age - 0.08, dt)) * dt)


func step(dt: float, v: Array) -> void:
	var traffic: Traffic = life.traffic
	var me: Vector3 = v[0]
	if life._quiet_new(v):
		end()
		return
	var visible := positions[0].is_finite() and positions[1].is_finite() 			and traffic.moment_visible(positions[0], me.y) and traffic.moment_visible(positions[1], me.y)
	life._recency.observe(visible, dt, KIND, _flat(site["mid"]), true)
	if not _said and _stopped >= 0.2 and not fleeing:
		var waiting := traffic.crossing_waiter(null, me)
		if waiting != null:
			life._street_line(waiting, "boar_crossing", COLOUR)
			_said = true
	if fleeing or age < 1.8 or _honks >= _honk_limit or age - _last_horn < 1.1:
		return
	var driver := traffic.crossing_waiter(_speaker if _speaker != null and _speaker.generation == _speaker_generation else null)
	if driver == null:
		driver = traffic.crossing_waiter()
	if driver == null:
		return
	_honks += 1
	_last_horn = age
	if life.sfx != null:
		life.sfx.try_traffic_horn(driver.pos, false, -3.0, Sfx.HornReason.BOAR_CROSSING)

	_speaker = driver
	_speaker_generation = driver.generation


func end() -> void:
	var traffic: Traffic = life.traffic
	var in_road := false
	if active():
		# Who never stepped out stays unseen; the rest leave by the nearer end.
		var span: float = site["span"]
		for i in COUNT:
			var t := _cursor[i]
			if t <= 0.0 and _beyond[i] <= 0.0 and _grown[i] == UNSEEN:
				_left_by[i] = -1
			elif t < span and _beyond[i] <= 0.0:
				_left_by[i] = int(t >= span * 0.5)
				in_road = in_road or t > 0.0
	if not in_road:
		traffic.crossing_lines = {}
	_family.clear()
	site = {}
	positions.fill(Vector3.INF)
	_leaving = true
	_look_t = 0.0
	life._rest_crossing()
	_report(Exposure.Stage.CLEARED)
	life._log("boars clear in %.2f s" % age)


func _report(stage: Exposure.Stage, anchor: Variant = null) -> void:
	Exposure.report(&"road_life", KIND, sent, stage, anchor, false, "", Exposure.Moment.MAJOR, 2)


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
