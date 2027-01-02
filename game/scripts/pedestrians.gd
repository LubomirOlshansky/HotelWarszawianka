extends Node3D
## Pedestrians: tiny people walking the footways near the camera, one MultiMesh
## (shirt and trousers colours per person, legs swing in actor.gdshader). They
## appear and vanish out of view like the traffic, walk along a footway, carry on
## into a footway that joins it, or turn back at a dead end.

const ViewGraphics := preload("res://scripts/view_graphics.gd")
const Models := preload("res://scripts/models.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const MapBuilderStatic := preload("res://scripts/map_builder.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")

const MAX := 60
## Loop 3g-1: people who stand still at a spot (the speed traps' officers), in the same MultiMesh
## after the walkers (police.md section 12: +0 draw calls). Loop 3g-2: slots 0-2 the day's trap
## officers, 3 the first contact's officer, 4-11 the city guards (police/guards.gd).
const FIXED := 12
## Loop MW-4: guests (city_life.gd: the dog walkers, runners, Kolka, the Hyrax loop, the dog's
## photographers) after the fixed people, written by their owner: +0 draw calls.
const GUESTS := 48
## The first stop rows: people waiting under a bus shelter's roof (buses.gd `WAIT_SLOTS`).
const SHELTERED := 10
## Custom alpha's bit 3 marks a sheltered passenger for the umbrella mesh and actor pose.
const SHELTERED_ALPHA := 8.0
## The night-buses loop: people waiting at the bus stops (buses.gd `set_stop`), after the guests:
## +0 draw calls.
const STOPS := 16
## Road and pavement casts share a separate batch, hidden between scenes.
const SCENE := 7
const CELL := 48.0
const MARGIN := 20.0
const AHEAD_SHARE := 0.4
const GROUP_SHARE := 0.2
const AHEAD_LATERAL := 38.0
const AHEAD_SEARCH := 12.0
const AHEAD_MIN_SPEED := 2.0
const AHEAD_OCCUPANCY_COST := 64.0
const SPAWN_CLEAR_SQ := 1.2 * 1.2
const RECYCLE_WAIT := 1.5
const RECYCLE_BEHIND := 25.0
const SHIRTS := ["#d8432f", "#2f6fb5", "#e0b23a", "#3b8f5a", "#f2efe8", "#7a4fa8", "#e57aa0", "#2b2c2f", "#c96b2c", "#5aa9c9", "#9c2f3a", "#e8e4d8"]

var map: Node3D
var cam: Camera3D
## The weather (main.gd's Weather): in the rain everybody carries an umbrella (Models.umbrella_twin).
var weather: Node
var traffic: Node3D
var _walker_index: WalkerIndex
## Whether the PAVEMENT layer holds this frame's walkers (cleared once when nobody reads it).
var _published := false
## Quality (v0.9): at most this many people (High: MAX).
var limit := MAX
## How long the last update took, for --bench.
var last_usec := 0

var _pts := PackedVector2Array()
var _cum := PackedFloat32Array()
var _first := PackedInt32Array()
var _count := PackedInt32Array()
var _len := PackedFloat32Array()
var _width := PackedFloat32Array()
## The bridge deck a footway is on (-1: the ground).
var _deck := PackedInt32Array()
## Constant lift over the ground, or lift sampled within a retained island platform.
var _lift := PackedFloat32Array()
var _island := PackedByteArray()
## TD-31 PR 4: the map has portal lids to read (`lid_height`; a stub map may not).
var _street := false
## TD-31 PR 4: a ground footway over a portal lid (the square over a tunnel's mouth): its height every
## LID_STEP metres, carried along it as a car's is (`_carry_lids`), by footway index.
var _lid_h := {}
const LID_STEP := 0.5
## A walker steps onto a lid, or off it, within this of the ground it walks on (a kerb's step).
const LID_REACH := 0.5
## Loop 2b: a deck footway's height every DECK_STEP metres along it (filled on first use):
## asking the deck solver per walker per frame cost ~1 ms on a bridge.
var _deck_h: Array[PackedFloat32Array] = []
const DECK_STEP := 4.0
## Footways meeting each end: per path, [paths joining the start], [paths joining the end].
var _joins_start: Array[PackedInt32Array] = []
var _joins_end: Array[PackedInt32Array] = []
var _grid := {}
## Pairs of footway and segment indices in each cell, for forward projections.
var _ahead_grid: Dictionary[Vector2i, PackedInt32Array] = {}
## Loop 10a: the stretch of each footway people walk, `_lo` to `_hi` metres along it: a
## footway that runs into the water at an end (a beach path down to the river) stops a metre
## short of it and people turn back there; one that crosses water in between (a pond, a
## fountain) nobody walks (`_hi` < 0). Worked out the first time someone could walk it
## (`_looked`; every half metre along it: too slow for all 5,000 at the start).
var _lo := PackedFloat32Array()
var _hi := PackedFloat32Array()
var _looked := PackedByteArray()

## Walkers, struct of arrays.
var _path := PackedInt32Array()
var _s := PackedFloat32Array()
var _dir := PackedFloat32Array()
var _speed := PackedFloat32Array()
var _off := PackedFloat32Array()
## F's scooter chaos (2026-11-19, docs/design/kukuryznik.md): a walker's leap out of a Kukuryźnik's
## way, its time left (s) and the side offset it jumps to.
var _jump := PackedFloat32Array()
var _jump_to := PackedFloat32Array()
const JUMP_T := 0.45
const JUMP_H := 0.32
## Fun drives lane C (F 2026-12-10): the player's car coming at a walker (DIVE_KMH or more, inside
## its half width + DIVE_PAD of the car's line, DIVE_LOOK s ahead, on its level) makes him dive clear:
## a leap (sideways done in DIVE_T s) to DIVE_CLEAR past the car's side (onto the verge, up to
## DIVE_VERGE past the footway's edge), then he walks on and drifts back onto his footway. Nobody is
## ever hit and the dive pays nothing: the reaction is the joke (Astra's tone rule). Same MultiMesh:
## +0 draw calls.
## F 20 Dec ("they just lie down"), Astra 6.3 reactions plan section 2, Opus-reviewed: the figure
## swaps to its own poses (Models.walker_family: leap, catch) while his hips rise DIVE_RISE across, he
## lands on a hand and his seat, looks, springs up and turns back to his way, all in DIVE_ALL s.
## Four kinds of walker (dive_kind): athletic, careful (no sit, a second bound), theatrical, and the
## unimpressed one's small quick hop. In rain only careful (an umbrella never sits down).
const DIVE_KMH := 12.0
const DIVE_LOOK := 1.0
const DIVE_PAD := 0.8
const DIVE_CLEAR := 1.1
const DIVE_VERGE := 0.9
const DIVE_LEVEL := 2.5
const DIVE_T := 0.5
const DIVE_ALL := 1.38
const DIVE_RISE := 0.62
const DIVE_PITCH := 0.7
## The beats (s into the dive): the leap, the catch on the ground, up, turning back to his way.
const LEAP_FROM := 0.08
const CATCH_FROM := 0.5
const UP_FROM := 0.91
const BACK_FROM := 1.16
## walker_family's shapes: walking (0 and 1, so his own alpha 0..1 keeps him walking), leap, catch.
const POSE_STILL := 1
const POSE_LEAP := 2
const POSE_CATCH := 3
## The kinds: their share of 20 (by slot and path, never the population's RNG) and leap height.
enum DiveKind { ATHLETIC, CAREFUL, THEATRICAL, UNIMPRESSED }
const KIND_RISE := [1.15, 0.55, 1.0, 0.35]
## The pelvis the leap pitches about (feet are the origin).
const PELVIS := Vector3(0, 0.9, 0)
## Every vertex of each walker_family shape (the dive's ground contact: his lowest point as turned).
static var _pose_points: Array[PackedVector3Array] = []
var _dive_kind := PackedByteArray()
var _dive_generations := {}
## A walker off his footway after a dive walks back onto it at this many m/s sideways.
const DRIFT_BACK := 0.5
## Fun drives lane C: a walker's dive (time left of DIVE_ALL), where it starts and lands (along his
## footway and across it), and the way he faces while it lasts.
var _dive := PackedFloat32Array()
var _dive_s := PackedVector2Array()
var _dive_o := PackedVector2Array()
var _dive_yaw := PackedFloat32Array()
## Dives so far (the check, the log).
var dives := 0
var _phase := PackedFloat32Array()
var _alive := PackedByteArray()
## Walkers born so far (each one's look comes from it, Models.person_look).
var _births := 0
var _pos := PackedVector3Array()
## 1: stands beside a car that crosses the pavement (traffic.gd `across`) until it is gone.
var _waits := PackedByteArray()
var _across: Array = []
## Metres they keep from its sides.
const ACROSS_GAP := 0.5
var _alive_count := 0
var _filled := false
var _full_time := 0.0
var _mm: MultiMesh
## Which row of `_buf` each drawn place holds (instance_buffers.gd `living`).
var _order := PackedInt32Array()
var _mmi: MultiMeshInstance3D
## The people's umbrellas (+1 draw call while it rains).
var _umb: MultiMeshInstance3D
var _buf := PackedFloat32Array()
## Loop MW-4: the guests handed over by take_guests, merged into _buf before the next send.
var _guest_buf := PackedFloat32Array()
var _guests_new := false
## Videos only (film_riders.gd): given the guests, answers with those it does not draw itself.
var guest_filter := Callable()
## The night-buses loop: the stop figures' instances (STOPS × 16), the buffer's tail.
var _stop_buf := PackedFloat32Array()
var _stops_new := false
## Scene slots keep their own buffer and fill one draw only while the scene stands.
var _scene_buf := PackedFloat32Array()
var _scene_order := PackedInt32Array()
var _scene_sent := PackedFloat32Array()
var _scene_mmi: MultiMeshInstance3D
var _scene_dirty := false
## What `reserve` keeps clear of walkers: id -> (x, z, radius), and the footways' stretches in it.
var _kept := {}
var _kept_on := {}
var _rng := RandomNumberGenerator.new()
## First scene item 6 (docs/design/first-scene.md, 2026-11-02): busy pavements. While the view's
## centre is inside a busy box, the walkers' target is `limit` × BUSY_BOOST (never above MAX: the
## same MultiMesh, +0 draw calls) and BUSY_SHARE of the spawns pick a point on the busy footways
## (set_busy: Marszałkowska's two pavements by the start) instead of anywhere in the view, so the
## first frame has people on both pavements. F's LIM photos (2026-11-06): more than one busy
## place (add_busy: the pavement and the tram stop in front of Centrum LIM); each point keeps its
## place's index (`_busy_b`) and a spawn only takes points of the place under the view.
const BUSY_BOOST := 1.6
const BUSY_SHARE := 0.6
## Points on the busy footways every BUSY_STEP m: the footway and the distance along it.
const BUSY_STEP := 3.0
var _busy_boxes: Array[Rect2] = []
var _busy_b := PackedInt32Array()
var _busy_i := PackedInt32Array()
## The underpasses' ways in (map_builder SUNKEN `walk`, F 2026-11-06: "people going in and out"):
## footways from the street down a sunken stair and on through the passage's mouth, their last
## metres under the street (hidden). A walker reaching that end goes in (PORTAL_IN of them leave,
## the rest turn back later), and PORTAL_SHARE of the spawns come out of one whose mouth is in
## view. Their footways' `_deck` is PORTAL (heights from the sunken floors, carried on past the
## mouth, every metre in `_deck_h`).
var _portals := PackedInt32Array()
const PORTAL := -2
const PORTAL_IN := 0.7
const PORTAL_SHARE := 0.12
var _busy_s := PackedFloat32Array()


func setup(map_node: Node3D, camera: Camera3D, traffic_node: Node3D, data: Dictionary, seed_value := 1611) -> void:
	map = map_node
	_street = map != null and map.has_method("lid_height")
	var has_islands := map != null and map.has_method("is_island_footway")
	cam = camera
	traffic = traffic_node
	if traffic != null and "walker_index" in traffic:
		_walker_index = traffic.walker_index
		_across = traffic.across  # the same array, kept up to date there
		_walker_index.add_publisher(_publish_now)
	_rng.seed = seed_value
	var water: Array[PackedVector2Array] = []
	var water_box: Array[Rect2] = []
	for a in data.get("areas", []):
		if a["k"] == "water":
			var ring := _poly(a["p"])
			if ring.size() < 3:
				continue
			water.append(ring)
			water_box.append(MapBuilderStatic._poly_box(ring).grow(0.01))
	var ends := {}
	var crossings := {}
	for p in data.get("paths", []):
		await LoadYield.tick("pedestrian footways")  # the loading bar
		if p["k"] != "foot":
			continue
		var line := _poly(p["p"])
		if line.size() < 2:
			continue
		# Footways in the river (mapped across it, not on a bridge deck): nobody walks there.
		var dk := int(p.get("dk", -1))
		var mid := line[line.size() / 2]
		var wet := false
		if dk < 0:
			for w in water.size():
				# The box first (2026-12-22): the river's ring has thousands of points (0.8 s of the
				# launch), and the engine's test alone called a path 2.5 km from a pond wet.
				if water_box[w].has_point(mid) and Geometry2D.is_point_in_polygon(mid, water[w]):
					wet = true
					break
		if wet:
			continue
		var i := _first.size()
		if _street and dk == -1 and Rect2(-976, -1840, 48, 63).has_point(line[0]):
			# The Freta and court ways stop at opposite jambs of the mapped
			# building. Join their local copies through the new passage.
			if line[-1].distance_to(Vector2(-955.7, -1835.2)) < 0.1:
				line.append(Vector2(-952.7, -1836.0))
			if line[0] in [Vector2(-962.7, -1833.4), Vector2(-959.8, -1834.1), Vector2(-959.3, -1834.3),
					Vector2(-952.7, -1836.0), Vector2(-931.5, -1829.4), Vector2(-931.8, -1834.0)]:
				if line[0] != Vector2(-959.8, -1834.1) or line[-1] == Vector2(-959.3, -1834.3):
					crossings[i] = MapBuilderStatic.Landmarks.BARB_STREET
			elif line[0] in [MapBuilderStatic.CityBarriers.PODWALE_BRIDGE, Vector2(-965.4, -1781.4), Vector2(-964.2, -1780.4)]:
				crossings[i] = MapBuilderStatic.CityBarriers.PODWALE_LEVEL
		_first.append(_pts.size())
		_count.append(line.size())
		var run := 0.0
		for k in line.size():
			if k > 0:
				run += line[k].distance_to(line[k - 1])
			_pts.append(line[k])
			_cum.append(run)
		_len.append(run)
		_width.append(float(p["w"]))
		_deck.append(dk)
		var island := dk < 0 and has_islands and bool(map.call("is_island_footway", line))
		_island.append(int(island))
		_lift.append(float(map.call("footway_lift", line)) if dk < 0 and not island and map != null and map.has_method("footway_lift") else 0.0)
		_deck_h.append(PackedFloat32Array())
		_joins_start.append(PackedInt32Array())
		_joins_end.append(PackedInt32Array())
		for k in [0, line.size() - 1]:
			var key := Vector2i(roundi(line[k].x), roundi(line[k].y))
			if not ends.has(key):
				ends[key] = []
			ends[key].append(i * 2 + (0 if k == 0 else 1))
		var s := 0.0
		while s <= run:
			var key := _cell(_at(i, s))
			if not _grid.has(key):
				_grid[key] = PackedInt32Array()
			if _grid[key].is_empty() or _grid[key][_grid[key].size() - 1] != i:
				_grid[key].append(i)
			s += CELL * 0.5
		_index_ahead_segments(i)
	_carry_lids()
	# Reuse the sampled height cache. Beyond each landing the path rises
	# onto terrain again. Keep the walking line between the stone stops.
	for i: int in crossings:
		var samples := PackedFloat32Array()
		var n := maxi(2, ceili(_len[i] / LID_STEP) + 1)
		for k in n:
			var p := _at(i, _len[i] * k / (n - 1))
			samples.append(maxf(crossings[i], map.deck_height(-1, p.x, p.y)))
		_lid_h[i] = samples
		_width[i] = minf(_width[i], 1.25)
	# The underpasses' ways in: a footway each, joined at its street end like the mapped ones.
	for e: Dictionary in MapBuilderStatic.SUNKEN:
		var walk := PackedVector2Array(e.get("walk", []))
		if walk.size() < 2:
			continue
		var i := _first.size()
		_first.append(_pts.size())
		_count.append(walk.size())
		var run := 0.0
		for k in walk.size():
			if k > 0:
				run += walk[k].distance_to(walk[k - 1])
			_pts.append(walk[k])
			_cum.append(run)
		_len.append(run)
		_width.append(2.0)
		_deck.append(PORTAL)
		_deck_h.append(PackedFloat32Array())
		_joins_start.append(PackedInt32Array())
		_joins_end.append(PackedInt32Array())
		var key := Vector2i(roundi(walk[0].x), roundi(walk[0].y))
		if not ends.has(key):
			ends[key] = []
		ends[key].append(i * 2)
		_portals.append(i)
		var s := 0.0
		while s <= run:
			var cell := _cell(_at(i, s))
			if not _grid.has(cell):
				_grid[cell] = PackedInt32Array()
			if _grid[cell].is_empty() or _grid[cell][_grid[cell].size() - 1] != i:
				_grid[cell].append(i)
			s += CELL * 0.5
	for key in ends:
		var list: Array = ends[key]
		for a in list:
			for b in list:
				if a / 2 != b / 2:
					(_joins_start if a % 2 == 0 else _joins_end)[a / 2].append(b)
	_lo.resize(_first.size())
	_hi.resize(_first.size())
	_looked.resize(_first.size())
	_looked.fill(0)
	_path.resize(MAX)
	_s.resize(MAX)
	_dir.resize(MAX)
	_speed.resize(MAX)
	_off.resize(MAX)
	_jump.resize(MAX)
	_jump_to.resize(MAX)
	_dive.resize(MAX)
	_dive.fill(0.0)
	_dive_s.resize(MAX)
	_dive_o.resize(MAX)
	_dive_yaw.resize(MAX)
	_dive_kind.resize(MAX)
	_waits.resize(MAX)
	_phase.resize(MAX)
	_alive.resize(MAX)
	_alive.fill(0)
	_pos.resize(MAX)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	InstanceBuffers.prepare(_mm)
	_mm.mesh = Models.walker_family()
	pose_low(POSE_STILL, Basis.IDENTITY)  # builds the dive's contact table now, not on the first dive (audit 20 Dec)
	_mm.instance_count = MAX + FIXED + GUESTS + STOPS
	# Loop MW-4: the whole demo map (the guests stand at Plac Zbawiciela, z 1600, and beyond).
	_mm.custom_aabb = AABB(Vector3(-6000, -300, -6000), Vector3(12000, 900, 12000))
	_buf.resize((MAX + FIXED + GUESTS + STOPS) * 16)
	_buf.fill(0.0)
	_stop_buf.resize(STOPS * 16)
	_stop_buf.fill(0.0)
	_scene_buf.resize(SCENE * 16)
	_scene_buf.fill(0.0)
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.16)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	_mmi = mmi
	_umb = Models.umbrella_twin(mmi)
	_scene_mmi = MultiMeshInstance3D.new()
	_scene_mmi.name = "ScenePeople"
	_scene_mmi.material_override = mat
	_scene_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene_mmi.hide()
	# Here, in the load: reading the shared figures back is too much for a driving frame.
	var scene_mm := MultiMesh.new()
	scene_mm.transform_format = MultiMesh.TRANSFORM_3D
	scene_mm.use_custom_data = true
	InstanceBuffers.prepare(scene_mm)
	scene_mm.mesh = ScenePeople.mesh(ScenePeople.Family.ROAD)
	scene_mm.instance_count = SCENE
	scene_mm.visible_instance_count = 0
	scene_mm.custom_aabb = _mm.custom_aabb
	_scene_mmi.multimesh = scene_mm
	add_child(_scene_mmi)


## Loop 10a: nobody walks footway i: it crosses the water at ground level between its ends,
## or what is left of it out of the water is under 4 m (a point a metre or more past the
## water's edge counts as water: map_builder.shore_distance).
func is_wet(i: int) -> bool:
	_look(i)
	return _hi[i] < 0.0


## Loop 10a: works out footway i's walkable stretch [_lo, _hi] (see `_lo`).
func _look(i: int) -> void:
	if _looked[i] == 1:
		return
	_looked[i] = 1
	_lo[i] = 0.0
	_hi[i] = _len[i]
	if _deck[i] != -1:
		return
	var first := -1.0
	var last := -1.0
	var dry_between := false
	var s := 0.0
	while s <= _len[i] + 0.25:
		var q := _at(i, minf(s, _len[i]))
		if map.shore_distance(q.x, q.y) >= 1.0:
			if first < 0.0:
				first = s
			elif s - last > 0.75:
				dry_between = true
			last = s
		s += 0.5
	if first < 0.0:
		return
	var head := first <= 0.25
	var tail := last >= _len[i] - 0.25
	if dry_between or (head and tail) or (not head and not tail):
		_hi[i] = -1.0  # through the water, or in it at both ends
		return
	if head:
		_lo[i] = last + 1.0
	else:
		_hi[i] = first - 1.0
	if _hi[i] - _lo[i] < 4.0:
		_hi[i] = -1.0


## Loop 10a: someone can step onto footway i at its start (or end): that end is walkable.
func _enterable(i: int, at_start: bool) -> bool:
	_look(i)
	return _hi[i] >= 0.0 and (_lo[i] <= 0.0 if at_start else _hi[i] >= _len[i])


func _poly(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(0, flat.size() - 1, 2):
		out.append(Vector2(flat[k], flat[k + 1]))
	return out


func _cell(p: Vector2) -> int:
	return (floori(p.x / CELL) + 512) * 1024 + floori(p.y / CELL) + 512


func _index_ahead_segments(i: int) -> void:
	var first := _first[i]
	for k in range(first, first + _count[i] - 1):
		var a := _pts[k]
		var b := _pts[k + 1]
		if a.distance_squared_to(b) < 0.000001:
			continue
		var lo := Vector2i((a.min(b) / CELL).floor())
		var hi := Vector2i((a.max(b) / CELL).floor())
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				var cell := Vector2i(x, z)
				if not _ahead_grid.has(cell):
					_ahead_grid[cell] = PackedInt32Array()
				_ahead_grid[cell].append(i)
				_ahead_grid[cell].append(k)


func _segment_at(i: int, s: float) -> int:
	var k := _first[i]
	var last := k + _count[i] - 2
	while k < last and _cum[k + 1] < s:
		k += 1
	return k


func _at(i: int, s: float, off := 0.0) -> Vector2:
	var k := _segment_at(i, s)
	var a := _pts[k]
	var b := _pts[k + 1]
	var seg := _cum[k + 1] - _cum[k]
	var dir := (b - a).normalized()
	return a.lerp(b, clampf((s - _cum[k]) / seg, 0.0, 1.0) if seg > 0.0001 else 0.0) + Vector2(-dir.y, dir.x) * off


## First scene item 6: the busy footways. `origin`, `s_axis` and `t_axis` make a street frame (s
## along it, t across it, unit axes); every footway point whose (s, t) falls in one of `bands`
## ([s0, s1, t0, t1] each) is a busy spawn point; `box` (world x, z) is where the boost applies.
## Returns how many points it found. Looks only at the footways in the grid cells under the box.
func set_busy(origin: Vector2, s_axis: Vector2, t_axis: Vector2, bands: Array, box: Rect2) -> int:
	_busy_boxes.clear()
	_busy_b.clear()
	_busy_i.clear()
	_busy_s.clear()
	return add_busy(origin, s_axis, t_axis, bands, box)


## One more busy place (as set_busy, keeping the others): returns its number of points.
func add_busy(origin: Vector2, s_axis: Vector2, t_axis: Vector2, bands: Array, box: Rect2) -> int:
	var zone := _busy_boxes.size()
	_busy_boxes.append(box)
	var before := _busy_i.size()
	var seen := {}
	var x := box.position.x
	while x <= box.end.x + CELL:
		var z := box.position.y
		while z <= box.end.y + CELL:
			for i: int in _grid.get(_cell(Vector2(x, z)), PackedInt32Array()):
				if seen.has(i):
					continue
				seen[i] = true
				if is_wet(i):
					continue
				var u := _lo[i]
				while u <= _hi[i]:
					var q := _at(i, u) - origin
					var qs := q.dot(s_axis)
					var qt := q.dot(t_axis)
					for b: Array in bands:
						if qs >= float(b[0]) and qs <= float(b[1]) and qt >= float(b[2]) and qt <= float(b[3]):
							_busy_i.append(i)
							_busy_s.append(u)
							_busy_b.append(zone)
							break
					u += BUSY_STEP
			z += CELL
		x += CELL
	return _busy_i.size() - before


## The busy place under the view's centre (-1: none).
func _busy_zone() -> int:
	if _busy_i.is_empty() or traffic == null:
		return -1
	for z in _busy_boxes.size():
		if _busy_boxes[z].has_point(traffic.view_centre):
			return z
	return -1


## First scene item 6: the view's centre is over the busy pavements (the walkers' boost is on).
func busy_now() -> bool:
	return _busy_zone() >= 0


## First scene item 6: how many walkers are within `reach` m (along their footway) of a busy
## footway point: the people on the start's pavements, for the check and the log.
func busy_count(reach := 4.0) -> int:
	var n := 0
	for k in MAX:
		if _alive[k] == 0:
			continue
		for j in _busy_i.size():
			if _busy_i[j] == _path[k] and absf(_busy_s[j] - _s[k]) <= reach:
				n += 1
				break
	return n


## Loop 2b: how many people walk now (the bench).
func alive_count() -> int:
	return _alive_count


## Loop 3g-1: puts fixed person `i` (0..FIXED-1) at `at` facing `yaw` (radians, like a car's),
## in a `shirt` and trousers from the palette (`trousers` 0..1: actor.gdshader TROUSERS).
func set_fixed(i: int, at: Vector3, yaw: float, shirt: Color, trousers: float) -> void:
	var b := (MAX + i) * 16
	var c := cos(yaw)
	var s := sin(yaw)
	_buf[b] = c
	_buf[b + 1] = 0.0
	_buf[b + 2] = s
	_buf[b + 3] = at.x
	_buf[b + 4] = 0.0
	_buf[b + 5] = 1.0
	_buf[b + 6] = 0.0
	_buf[b + 7] = at.y
	_buf[b + 8] = -s
	_buf[b + 9] = 0.0
	_buf[b + 10] = c
	_buf[b + 11] = at.z
	_buf[b + 12] = shirt.r
	_buf[b + 13] = shirt.g
	_buf[b + 14] = shirt.b
	_buf[b + 15] = trousers


## A mapped footway runs under `p`. The default margin serves the police clamp.
func on_footway(p: Vector2, margin := 1.0) -> bool:
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var list = _grid.get(_cell(p + Vector2(dx, dz) * CELL * 0.5))
			if list == null:
				continue
			for i: int in list:
				var k := _first[i]
				for j in _count[i] - 1:
					var a := _pts[k + j]
					var b := _pts[k + j + 1]
					var q := Geometry2D.get_closest_point_to_segment(p, a, b)
					if q.distance_to(p) < _width[i] * 0.5 + margin:
						return true
	return false


func clear_fixed(i: int) -> void:
	for k in 12:
		_buf[(MAX + i) * 16 + k] = 0.0


## Loop MW-4 (the cost cut): all the guests at once, `buf` in this buffer's layout (GUESTS × 16
## floats, as set_fixed writes them), put in before the next send; city_life.gd's writes.
func take_guests(buf: PackedFloat32Array) -> void:
	_guest_buf = guest_filter.call(buf) if guest_filter.is_valid() else buf
	_guests_new = true


## The umbrellas' copy of the drawn buffer: the people waiting under a bus shelter (the first
## SHELTERED stop rows) have none, an open one stuck out of the roof (31 Dec 2026).
func _no_umbrella_under_roofs(drawn: PackedFloat32Array) -> PackedFloat32Array:
	var out := drawn.duplicate()
	for k in _order.size():
		if fposmod(drawn[k * 16 + 15], 16.0) >= SHELTERED_ALPHA:
			for j: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
				out[k * 16 + j] = 0.0
	return out


## The night-buses loop: stop figure `i` (0..STOPS-1) at `at` facing `yaw` (as set_fixed).
func set_stop(i: int, at: Vector3, yaw: float, shirt: Color, trousers: float) -> void:
	var b := i * 16
	var c := cos(yaw)
	var s := sin(yaw)
	# Waiting people show looks too (a bag, a phone...), the same one for a slot.
	var a := trousers + 16.0 * Models.person_look(7001 + i)
	if i < SHELTERED:
		a += SHELTERED_ALPHA
	var row := PackedFloat32Array([c, 0.0, s, at.x, 0.0, 1.0, 0.0, at.y, -s, 0.0, c, at.z, shirt.r, shirt.g, shirt.b, a])
	for k in 16:
		_stop_buf[b + k] = row[k]
	_stops_new = true


func clear_stop(i: int) -> void:
	for k in 12:
		_stop_buf[i * 16 + k] = 0.0
	_stops_new = true


## Scene person `i` (0..SCENE-1) at `at` facing `yaw`. The alpha carries trousers, pose and outfit.
func set_scene(i: int, at: Vector3, yaw: float, shirt: Color, trousers: float) -> void:
	var c := cos(yaw)
	var s := sin(yaw)
	var row := PackedFloat32Array([c, 0.0, s, at.x, 0.0, 1.0, 0.0, at.y, -s, 0.0, c, at.z, shirt.r, shirt.g, shirt.b, trousers])
	for k in 16:
		_scene_buf[i * 16 + k] = row[k]
	_queue_scene()


func clear_scene(i: int) -> void:
	if _scene_buf[i * 16 + 5] == 0.0:
		return
	for k in 12:
		_scene_buf[i * 16 + k] = 0.0
	_queue_scene()


## Coalesce a cast's writes, including a clear and a new cast in the same tick.
func _queue_scene() -> void:
	if not _scene_dirty:
		_scene_dirty = true
		_draw_scene.call_deferred()


func _draw_scene() -> void:
	_scene_dirty = false
	if _scene_buf == _scene_sent:
		return  # a cast that stands still
	_scene_sent = _scene_buf.duplicate()
	var drawn := InstanceBuffers.living(_scene_buf, _scene_order)
	_scene_mmi.visible = not _scene_order.is_empty()
	var mm := _scene_mmi.multimesh
	if _scene_order.is_empty():
		mm.visible_instance_count = 0
		return
	InstanceBuffers.send(mm.get_rid(), drawn)
	mm.visible_instance_count = _scene_order.size()
	# Only as wide as the cast, so a scene behind the camera is not drawn. The last row is never a hole.
	var last := (_scene_order.size() - 1) * 16
	var box := AABB(Vector3(drawn[last + 3], drawn[last + 7], drawn[last + 11]), Vector3.ZERO)
	for i in _scene_order.size():
		if _scene_order[i] >= 0:
			box = box.expand(Vector3(drawn[i * 16 + 3], drawn[i * 16 + 7], drawn[i * 16 + 11]))
	mm.custom_aabb = box.grow(2.5)


signal person_disturbed


## The night-buses loop (the player's horn): walkers within `r` m of `at` walking towards it turn
## round. Returns how many did. With `run` (m/s) all of them take to their heels, for as long as they are there.
## A finite `level` leaves out walkers on another deck.
func startle(at: Vector2, r: float, run := 0.0, level := INF) -> int:
	var n := 0
	for k in MAX:
		if _alive[k] == 0:
			continue
		var q := Vector2(_pos[k].x, _pos[k].z)
		if (is_finite(level) and absf(_pos[k].y - level) > DIVE_LEVEL) or q.distance_squared_to(at) > r * r:
			continue
		var i := _path[k]
		_speed[k] = maxf(_speed[k], run)
		var ahead := _at(i, clampf(_s[k] + _dir[k], _lo[i], _hi[i]))
		if ahead.distance_squared_to(at) < q.distance_squared_to(at):
			_dir[k] = -_dir[k]
			n += 1
	if n > 0:
		person_disturbed.emit()
	return n


## F's scooter chaos (2026-11-19): walkers within `r` m of a Kukuryźnik at `at` heading `dir` (unit)
## and ahead of it leap to the far side of their footway (a hop of JUMP_H, JUMP_T s), and the ones
## walking into it turn round. Returns how many leapt (the shout's chance is the caller's).
func leap(at: Vector2, dir: Vector2, r: float, related := false, level := INF) -> int:
	var n := 0
	var side := Vector2(-dir.y, dir.x)
	for k in MAX:
		if _alive[k] == 0 or _jump[k] > 0.0 or _dive[k] > 0.0:
			continue
		var q := Vector2(_pos[k].x, _pos[k].z)
		var d := q - at
		if d.length_squared() > r * r or d.dot(dir) < -0.5 or (is_finite(level) and absf(_pos[k].y - level) > DIVE_LEVEL):
			continue
		var i := _path[k]
		var w := _width[i] * 0.45
		# Away from the scooter's line: to the side the walker is already on, as far as the footway goes.
		var here := _at(i, _s[k], _off[k])
		var more := _at(i, _s[k], _off[k] + 0.5)
		var out := 1.0 if (more - here).dot(side) * signf(d.dot(side) + 0.001) > 0.0 else -1.0
		_jump_to[k] = clampf(_off[k] + out * 1.2, -w, w)
		_jump[k] = JUMP_T
		var ahead := _at(i, clampf(_s[k] + _dir[k], _lo[i], _hi[i]))
		if ahead.distance_squared_to(at) < q.distance_squared_to(at):
			_dir[k] = -_dir[k]
		n += 1
	if related and n > 0:
		person_disturbed.emit()
	return n


## Fun drives lane C: the player's car at `car` (its middle) moving `vel` (m/s on the ground), `half_w`
## m to each side of its line: every walker in its way over the next DIVE_LOOK s dives clear (see
## DIVE_KMH). Returns where the new divers were (city_life.gd says a line for the first).
func dive(car: Vector3, vel: Vector2, half_w := 0.9) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var speed := vel.length()
	if speed * 3.6 < DIVE_KMH or _alive.size() < MAX:
		return out
	var fwd := vel / speed
	var side := Vector2(-fwd.y, fwd.x)
	var c := Vector2(car.x, car.z)
	var reach := speed * DIVE_LOOK + 2.5
	for k in MAX:
		if _alive[k] == 0 or _dive[k] > 0.0:
			continue
		var p := _pos[k]
		if absf(p.y - car.y) > DIVE_LEVEL:
			continue  # on a bridge over the car or down in an underpass
		var d := Vector2(p.x, p.z) - c
		var along := d.dot(fwd)
		var lat := d.dot(side)
		if in_the_way(along, lat, reach, half_w):
			_dive_from(k, side, lat, half_w)
			out.append(p)
			if Exposure.active != null:
				_report_dive(k)
	if not out.is_empty():
		person_disturbed.emit()
	return out


func _report_dive(k: int) -> void:
	var generation := dives
	_dive_generations[k] = generation
	var anchor := func() -> Variant:
		if _alive[k] == 0 or _dive[k] <= 0.0 or _dive_generations[k] != generation:
			return null
		return _pos[k] if visible else Vector3.INF
	Exposure.active.record_pulse(&"city_life", &"walker_dive", "player_pass", anchor, DIVE_ALL, true, 1.25, Exposure.Moment.NOTABLE)


## Fun drives lane C: a walker `along` m ahead of the car's middle and `lat` m off its line is in its
## way (`reach` m ahead at most, a little behind its middle too: its back half).
static func in_the_way(along: float, lat: float, reach: float, half_w: float) -> bool:
	return along >= -2.0 and along <= reach and absf(lat) <= half_w + DIVE_PAD


## The dive `e` s in for a walker of `kind`: [walker_family shape, hips' rise over the ground (m), forward
## pitch (radians)]. Pure, for the checks.
static func dive_sample(e: float, kind: int) -> Array:
	if e < LEAP_FROM or e >= DIVE_ALL:
		return [POSE_STILL, 0.0, 0.0]
	var rise: float = DIVE_RISE * KIND_RISE[kind]
	if e < CATCH_FROM:
		var v := (e - LEAP_FROM) / (CATCH_FROM - LEAP_FROM)
		if kind == DiveKind.UNIMPRESSED:
			return [POSE_STILL, rise * sin(PI * v), 0.0]
		var pitch := DIVE_PITCH * smoothstep(0.0, 1.0, v) * (0.35 if kind == DiveKind.CAREFUL else 1.0)
		return [POSE_LEAP, rise * sin(PI * v), pitch]
	if kind == DiveKind.CAREFUL:
		# A second, smaller bound, then straight on.
		var w := clampf((e - CATCH_FROM) / 0.25, 0.0, 1.0)
		return [POSE_LEAP if w < 1.0 else POSE_STILL, 0.15 * sin(PI * w), 0.0]
	if kind == DiveKind.UNIMPRESSED or e >= UP_FROM:
		# Up with a little spring (6 % overshoot of a step).
		var u := clampf((e - UP_FROM) / (BACK_FROM - UP_FROM), 0.0, 1.0)
		return [POSE_STILL, 0.05 * sin(PI * u) if kind != DiveKind.UNIMPRESSED else 0.0, 0.0]
	# On the ground: a hand and his seat take it, one small rebound, a look back.
	var r := clampf((e - CATCH_FROM - 0.05) / 0.12, 0.0, 1.0)
	return [POSE_CATCH, 0.1 * sin(PI * r), 0.0]


## Where a diving figure stands over his ground point (feet at the origin): dive_sample's `look`
## lifted, pitched about his pelvis and facing `yaw`, never through the ground. `scene`: a street scene's figure.
static func dive_place(look: Array, yaw: float, scene := false) -> Transform3D:
	var bas := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -float(look[2]))
	var at := Vector3(0.0, float(look[1]), 0.0) + PELVIS - bas * PELVIS
	at.y = maxf(at.y, ScenePeople.low(ScenePeople.POSES[ScenePeople.Family.PLACE][maxi(0, look[0])], bas)
			if scene and look[0] >= POSE_LEAP else pose_low(look[0], bas))
	return Transform3D(bas, at)


## A walker's kind from his slot and way (stable, not the population's RNG): 30 % athletic, 30 %
## careful, 25 % theatrical, 15 % unimpressed; careful while it rains.
static func dive_kind(slot: int, path: int, raining: bool) -> int:
	if raining:
		return DiveKind.CAREFUL
	var k := (slot * 7 + path * 3) % 20
	return DiveKind.ATHLETIC if k < 6 else (DiveKind.CAREFUL if k < 12 else (DiveKind.THEATRICAL if k < 17 else DiveKind.UNIMPRESSED))


## How far below his feet' level the figure in walker_family `shape`, turned by `bas`, reaches
## (negative: his lowest point is above them).
static func pose_low(shape: int, bas: Basis) -> float:
	if _pose_points.is_empty():
		for points: Models.Shape in Models.walker_shapes():
			_pose_points.append(points.pos)
	var low := INF
	for q: Vector3 in _pose_points[shape]:
		low = minf(low, (bas * q).y)
	return -low


## A walker's alpha that shows walker_family `shape` with his legs still and his trousers kept
## (actor.gdshader: shape = alpha - 4 rounded, no swing from 2 up, trousers from fract): 4 + shape + f,
## f his trousers' 0..1 folded to -0.5..0.5. walk_alpha gets his own back. Both keep his look
## (Models.person_look, the alpha's 16s) as it was.
static func pose_alpha(a: float, shape: int) -> float:
	var look := floorf(a / 16.0) * 16.0
	var tr := walk_alpha(a - look)
	return look + 4.0 + shape + (tr if tr < 0.5 else tr - 1.0)


static func walk_alpha(a: float) -> float:
	var look := floorf(a / 16.0) * 16.0
	a -= look
	if a < 3.5:
		return look + a
	var f := a - roundf(a)
	return look + (f if f >= 0.0 else f + 1.0)


## A dive or a cartoon landing keeps the body's low path out of the city's roof cells.
static func dive_clear(city: Node3D, from: Vector3, to: Vector3, reach: float) -> bool:
	if city == null:
		return true
	var a := from + Vector3.UP * 0.45
	var b := to + Vector3.UP * 0.45
	var side := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized() * reach
	if side == Vector3.ZERO:
		side = Vector3.RIGHT * reach
	if city.has_method("roof_line_clear"):
		return city.roof_line_clear(a + side, b + side) and city.roof_line_clear(a, b) \
				and city.roof_line_clear(a - side, b - side)
	return city.roof_height(b.x, b.z) < b.y


## Fun drives lane C: walker k `lat` m off the car's line (`side` its left) dives to DIVE_CLEAR past
## the car's side: the side he is on, unless the other gets him clearly further (a footway's end, a
## narrow one). The leap's way is split along and across his footway, the landing kept on it or its
## verge.
func _dive_from(k: int, side: Vector2, lat: float, half_w: float) -> void:
	var i := _path[k]
	var s := _s[k]
	var t := (_at(i, minf(s + 0.5, _len[i])) - _at(i, maxf(s - 0.5, 0.0))).normalized()
	var n := Vector2(-t.y, t.x)
	var edge := _width[i] * 0.5 + DIVE_VERGE
	var here := _at(i, s, _off[k])
	var best := -INF
	var to_s := s
	var to_o := _off[k]
	for sgn: float in ([1.0, -1.0] if lat >= 0.0 else [-1.0, 1.0]):
		var e := side * sgn * (half_w + DIVE_CLEAR - lat * sgn)
		var ts := clampf(s + e.dot(t), _lo[i], _hi[i])
		var to := clampf(_off[k] + e.dot(n), -edge, edge)
		var land := _at(i, ts, to)
		var clear := absf(lat + (land - here).dot(side))
		if clear > best + 0.25 and dive_clear(map, Vector3(here.x, _height(i, s, here), here.y),
				Vector3(land.x, _height(i, ts, land), land.y), 0.24):
			best = clear
			to_s = ts
			to_o = to
	var way := _at(i, to_s, to_o) - here
	_dive[k] = DIVE_ALL
	_dive_s[k] = Vector2(s, to_s)
	_dive_o[k] = Vector2(_off[k], to_o)
	_dive_yaw[k] = atan2(-way.x, -way.y) if way.length_squared() > 0.0001 else 0.0
	_jump[k] = 0.0
	_waits[k] = 0
	_dive_kind[k] = dive_kind(k, i, _umb != null and _umb.visible)
	_buf[k * 16 + 15] = pose_alpha(_buf[k * 16 + 15], POSE_STILL)
	dives += 1


## Fun drives lane C: walker n's dive, `dt` s on: across to his landing (eased out, done in DIVE_T s),
## his figure posed and lifted by dive_sample (pitched about his pelvis, never through the ground),
## turning back to his way at the end; then his own alpha back (legs walking again).
func _dive_walk(n: int, dt: float) -> void:
	var left := maxf(0.0, _dive[n] - dt)
	_dive[n] = left
	var b := n * 16
	if left <= 0.0:
		_buf[b + 15] = walk_alpha(_buf[b + 15])
	var e := DIVE_ALL - left
	var u := clampf(e / DIVE_T, 0.0, 1.0)
	var ease := 1.0 - (1.0 - u) * (1.0 - u)
	var i := _path[n]
	var s := lerpf(_dive_s[n].x, _dive_s[n].y, ease)
	_s[n] = s
	_off[n] = lerpf(_dive_o[n].x, _dive_o[n].y, ease)
	var q := _at(i, s, _off[n])
	var ground := _height(i, s, q)
	_pos[n] = Vector3(q.x, ground, q.y)
	var look: Array = dive_sample(e, _dive_kind[n])
	var yaw := _dive_yaw[n]
	if e > BACK_FROM:
		var k := _segment_at(i, s)
		var way := (_pts[k + 1] - _pts[k]) * _dir[n]
		if way.length_squared() > 0.0001:
			yaw = lerp_angle(yaw, atan2(-way.x, -way.y), smoothstep(BACK_FROM, DIVE_ALL, e))
	var x := dive_place(look, yaw)
	var bas := x.basis
	var at := x.origin + Vector3(q.x, ground, q.y)
	if left > 0.0:
		_buf[b + 15] = pose_alpha(_buf[b + 15], look[0])
	for r in 3:
		_buf[b + r * 4] = bas.x[r]
		_buf[b + r * 4 + 1] = bas.y[r]
		_buf[b + r * 4 + 2] = bas.z[r]
	_buf[b + 3] = at.x
	_buf[b + 7] = at.y
	_buf[b + 11] = at.z


## The people index's flip to wanted (walker_index.gd set_wanted): today's walkers where they
## stand, before this frame's walk. Their step joins at the next _process (one frame unpredicted).
func _publish_now() -> void:
	_walker_index.clear(WalkerIndex.Layer.PAVEMENT)
	_published = false
	if _alive.size() < MAX or not is_visible_in_tree():
		return
	_published = true
	for n in MAX:
		if _alive[n] == 1:
			_walker_index.add(WalkerIndex.Layer.PAVEMENT, _pos[n])


func _process(dt: float) -> void:
	# setup() awaits between the footways; _alive is sized only after them (PT-58).
	# Keep the last walker publication on paused frames and divide only by a finite positive dt.
	if not is_finite(dt) or dt <= 0.0 or _first.is_empty() or _alive.size() < MAX:
		return
	var t0 := Time.get_ticks_usec()
	# Use the traffic's view of the ground (centre, axes, half size).
	var centre: Vector2 = traffic.view_centre
	var right: Vector2 = traffic.view_right
	var ahead: Vector2 = traffic.view_ahead
	var half: Vector2 = traffic.view_half + Vector2.ONE * MARGIN
	if not traffic.view_switch:
		_cull_far(centre, right, ahead, half, traffic.birth_front)
	# Advance existing walkers before placing births. Each birth writes its validated pose directly
	# to this frame's buffer, even at a join where walking can change the offset and elevation.
	# Births join the people index on their next frame (the cut look covers the gap).
	var publish := _walker_index != null and _walker_index.wanted and is_visible_in_tree()
	if publish:
		_walker_index.clear(WalkerIndex.Layer.PAVEMENT)
		_published = true
		for n in MAX:
			if _alive[n] == 1:
				var before := _pos[n]
				_walk(n, dt)
				if _alive[n] == 1:
					var step := (_pos[n] - before) / dt
					_walker_index.add(WalkerIndex.Layer.PAVEMENT, _pos[n], step.limit_length(4.0))
	else:
		# Nobody reads the index (no shortcut-taking racer out): main's plain loop, no per-walker
		# bookkeeping (Mac bench #1573 r4: people +0.06 ms with it), and one clear on the flip.
		if _published:
			_walker_index.clear(WalkerIndex.Layer.PAVEMENT)
			_published = false
		for n in MAX:
			if _alive[n] == 1:
				_walk(n, dt)
	var busy := ViewGraphics.overhead_size(cam) < 160.0 and busy_now()
	var target := _target(busy)
	if _filled and target > 0 and _alive_count == target:
		_full_time += dt
	else:
		_full_time = 0.0
	var recycle := _full_time + 0.000001 >= RECYCLE_WAIT
	if not traffic.view_switch and (_alive_count != target or recycle):
		var player: Vector3 = traffic.player_pos
		var car := Vector2(player.x, player.z)
		var vel3: Vector3 = traffic.player_vel
		var vel := Vector2(vel3.x, vel3.z) if traffic.player_on_road else Vector2.ZERO
		var forward := vel.normalized() if vel.length_squared() >= AHEAD_MIN_SPEED * AHEAD_MIN_SPEED else ahead
		if _alive_count > target:
			_trim(target, car, forward, true)
			_trim(target, car, forward, false)
		if recycle:
			_full_time = 0.0
			var retire := _rear_walker(car, forward)
			if retire >= 0:
				_try_spawn_ahead(player, vel, forward, centre, right, ahead, half, 1, retire)
		var tries := 6 if _filled else 300
		for k in tries:
			if _alive_count >= target:
				break
			if _filled and _rng.randf() < AHEAD_SHARE:
				_try_spawn_ahead(player, vel, forward, centre, right, ahead, half, target - _alive_count)
			elif not _portals.is_empty() and _rng.randf() < PORTAL_SHARE:
				_try_spawn_portal(centre, right, ahead, half)
			elif busy and _rng.randf() < BUSY_SHARE:
				_try_spawn_busy(centre, right, ahead, half, not _filled)
			else:
				_try_spawn(centre, right, ahead, half, not _filled)
	_filled = true
	if _guests_new or _stops_new:
		# The guests are the buffer's tail, then the stop figures: cut them off, append theirs
		# (native copies).
		if _guest_buf.size() != GUESTS * 16:
			_guest_buf.resize(GUESTS * 16)
		_guests_new = false
		_stops_new = false
		_buf.resize((MAX + FIXED) * 16)
		_buf.append_array(_guest_buf)
		_buf.append_array(_stop_buf)
	var drawn := InstanceBuffers.living(_buf, _order)
	InstanceBuffers.send(_mm.get_rid(), drawn)
	_mm.visible_instance_count = _order.size()
	var wet := weather != null and bool(weather.raining())
	if wet:
		Models.rain_sync(_umb, _mmi, true, _no_umbrella_under_roofs(drawn))
	elif _umb.visible:
		Models.rain_sync(_umb, _mmi, false)
	last_usec = Time.get_ticks_usec() - t0


func _target(busy: bool) -> int:
	# Tiny people mean nothing in a wide view; fewer of them there.
	if busy:
		return mini(MAX, roundi(limit * BUSY_BOOST))
	return limit if ViewGraphics.overhead_size(cam) < 160.0 else int(limit * 0.5)


func _cull_far(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2, clear_front := -INF) -> void:
	var front := maxf(half.y, clear_front + AHEAD_SEARCH + 8.0) + 25.0
	var back := -half.y - 25.0
	var side := half.x + 25.0
	for n in MAX:
		if _alive[n] == 0:
			continue
		var p := _pos[n]
		var q := Vector2(p.x, p.z) - centre
		var along := q.dot(ahead)
		var far := absf(q.dot(right)) > side or along < back or along > front
		if far and _dive[n] <= 0.0 and _jump[n] <= 0.0 and not traffic.birth_visible(p, 1.8):
			_kill(n)


func _trim(target: int, car: Vector2, forward: Vector2, behind_only: bool) -> void:
	for n in MAX:
		if _alive_count <= target:
			break
		if _alive[n] == 0 or _dive[n] > 0.0 or _jump[n] > 0.0:
			continue
		if behind_only and (Vector2(_pos[n].x, _pos[n].z) - car).dot(forward) >= 0.0:
			continue
		if not traffic.birth_visible(_pos[n], 1.8):
			_kill(n)


func _rear_walker(car: Vector2, forward: Vector2) -> int:
	var retire := -1
	var furthest := RECYCLE_BEHIND
	for n in MAX:
		if _alive[n] == 0 or _dive[n] > 0.0 or _jump[n] > 0.0:
			continue
		var behind := (car - Vector2(_pos[n].x, _pos[n].z)).dot(forward)
		if behind >= furthest and not traffic.birth_visible(_pos[n], 1.8):
			retire = n
			furthest = behind
	return retire


func _exit_tree() -> void:
	if _walker_index != null:
		_walker_index.clear(WalkerIndex.Layer.PAVEMENT)


## The ground under a walker at `s` along footway `i` (at `q`): the terrain, or the deck's
## height from samples along the footway (bridge decks rise and fall slowly).
func _height(i: int, s: float, q: Vector2) -> float:
	if _deck[i] == -1:
		var lift: float = map.island_footway_lift(q) if _island[i] != 0 else _lift[i]
		var lid: PackedFloat32Array = _lid_h.get(i, PackedFloat32Array())
		if lid.is_empty():
			return map.deck_height(-1, q.x, q.y) + lift
		var g := clampf(s / maxf(_len[i], 0.001), 0.0, 1.0) * (lid.size() - 1)
		var g0 := mini(floori(g), lid.size() - 2)
		return lerpf(lid[g0], lid[g0 + 1], g - g0) + lift
	var h := _deck_h[i]
	if h.is_empty() and _deck[i] == PORTAL:
		# A way in: the ground (the sunken floor) every metre while in a sunken ring, then that
		# floor carried on through the mouth and under the street.
		var n := maxi(2, ceili(_len[i]) + 1)
		h.resize(n)
		var last := NAN
		for k in n:
			var at := _at(i, _len[i] * k / (n - 1))
			if is_nan(last) or MapBuilderStatic.in_sunken(at.x, at.y):
				last = map.deck_height(-1, at.x, at.y)
			h[k] = last
		_deck_h[i] = h
	elif h.is_empty():
		var n := maxi(2, ceili(_len[i] / DECK_STEP) + 1)
		h.resize(n)
		for k in n:
			var at := _at(i, _len[i] * k / (n - 1))
			h[k] = map.deck_height(_deck[i], at.x, at.y)
		_deck_h[i] = h
	var f := clampf(s / maxf(_len[i], 0.001), 0.0, 1.0) * (h.size() - 1)
	var k0 := mini(floori(f), h.size() - 2)
	return lerpf(h[k0], h[k0 + 1], f - k0)


## TD-31 PR 4: the ground footways that cross a portal lid get their heights carried along them: from
## an end off the lid, a walker steps onto the lid where it lies within LID_REACH of the ground it
## walks on and stays on it while it lasts. A footway down in the cut beside the road keeps to the
## ground (Trasa Łazienkowska's lid is 6 m over its footway there); one on the square walks over the
## mouth instead of 11 m down in it (the W-Z's under Plac Zamkowy).
func _carry_lids() -> void:
	_lid_h.clear()
	if not _street:
		return
	var boxes: Array = map.call("lid_boxes")
	if boxes.is_empty():
		return
	for i in _first.size():
		if _deck[i] != -1:
			continue
		var box := Rect2(_pts[_first[i]], Vector2.ZERO)
		for k in _count[i]:
			box = box.expand(_pts[_first[i] + k])
		var near := false
		for b: Rect2 in boxes:
			near = near or b.grow(1.0).intersects(box)
		if not near:
			continue
		var n := maxi(2, ceili(_len[i] / LID_STEP) + 1)
		var ground := PackedFloat32Array()
		var lids := PackedFloat32Array()
		var start := -1
		for k in n:
			var at := _at(i, _len[i] * k / (n - 1))
			ground.append(map.deck_height(-1, at.x, at.y))
			lids.append(map.lid_height(at.x, at.y))
			if start < 0 and lids[k] == -INF:
				start = k
		if start < 0:
			continue  # all of it on a lid: no way on from the ground to carry (a 3 m stub over Trasa's mouth)
		var h := PackedFloat32Array()
		h.resize(n)
		h[start] = ground[start]
		for k in range(start + 1, n):
			h[k] = _lid_step(h[k - 1], ground[k], lids[k])
		for k in range(start - 1, -1, -1):
			h[k] = _lid_step(h[k + 1], ground[k], lids[k])
		# A stretch on the lid it cannot step off again (a ledge over the dip by the mouth) stays on
		# the ground: no walker drops off a lid's edge.
		var k := 0
		while k < n:
			if h[k] == ground[k]:
				k += 1
				continue
			var a := k
			while k < n and h[k] != ground[k]:
				k += 1
			var ok := (a == 0 or absf(h[a] - h[a - 1]) <= LID_REACH) and (k == n or absf(h[k - 1] - h[k]) <= LID_REACH)
			if not ok:
				for m in range(a, k):
					h[m] = ground[m]
		var changed := false
		for m in n:
			changed = changed or h[m] != ground[m]
		if changed:
			_lid_h[i] = h


static func _lid_step(prev: float, ground: float, lid: float) -> float:
	return lid if lid != -INF and lid > ground and absf(lid - prev) <= LID_REACH else ground


func _try_spawn(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2, anywhere: bool) -> void:
	var l := Vector2(_rng.randf_range(-half.x, half.x), _rng.randf_range(-half.y, half.y))
	var p := centre + right * l.x + ahead * l.y
	var list = _grid.get(_cell(p))
	if list == null:
		return
	var i: int = list[_rng.randi() % list.size()]
	if is_wet(i):
		return
	_spawn_on(i, _rng.randf_range(_lo[i], _hi[i]), centre, right, ahead, half, anywhere)


## Roll in [0, 1]. `vel` is zero when the vehicle is off the road.
static func ahead_point(car: Vector2, vel: Vector2, view_ahead: Vector2, roll: float) -> Vector2:
	var speed := vel.length()
	if speed < AHEAD_MIN_SPEED:
		return car + view_ahead * lerpf(15.0, 30.0, roll)
	return car + vel / speed * clampf(speed * lerpf(2.0, 5.0, roll), 15.0, 80.0)


static func group_size(roll: float) -> int:
	if roll < 0.65:
		return 2
	if roll < 0.90:
		return 3
	return 4 if roll < 0.98 else 5


func _try_spawn_ahead(player: Vector3, vel: Vector2, forward: Vector2, centre: Vector2, right: Vector2,
		ahead: Vector2, half: Vector2, free: int, retire := -1) -> void:
	var car := Vector2(player.x, player.z)
	var goal := ahead_point(car, vel, ahead, _rng.randf())
	var side := Vector2(-forward.y, forward.x)
	var origin := car + side * _rng.randf_range(-AHEAD_LATERAL, AHEAD_LATERAL)
	# Exit the padded view rectangle along the car's line, through whichever edge it meets.
	var zoom := ViewGraphics.overhead_size(cam)
	var width := (half.x - MARGIN) * 2.0 if zoom == 0.0 else zoom
	var edge := half - Vector2.ONE * MARGIN + Vector2(width * 0.06, (half.y - MARGIN) * 0.12)
	var local := origin - centre
	var across := forward.dot(right)
	var along := forward.dot(ahead)
	## On a long straight, probe past the clear lens to find an unseen footway.
	var clear_front: float = traffic.birth_front
	if along > 0.0 and clear_front + 6.0 > edge.y:
		edge.y = clear_front + 6.0
		half.y = maxf(half.y, clear_front + AHEAD_SEARCH + 8.0)
	var sx := (signf(across) * edge.x - local.dot(right)) / across if absf(across) > 0.001 else INF
	var sy := (signf(along) * edge.y - local.dot(ahead)) / along if absf(along) > 0.001 else INF
	var exit_dist := minf(sx, sy)
	if not is_finite(exit_dist) or exit_dist < 0.0:
		return
	var p := origin + forward * clampf(car.distance_to(goal), exit_dist + 2.0, exit_dist + 7.0)
	var pick := _ahead_footway(p, car, forward, player.y, centre, right, ahead, half)
	if pick.x < 0.0:
		return
	var size := group_size(_rng.randf()) if free > 1 and _rng.randf() < GROUP_SHARE else 1
	_spawn_ahead(int(pick.x), pick.y, size if size <= free else 1, player.y, centre, right, ahead, half, retire)


## Project onto the indexed segments near the probe and favor stretches with fewer walkers.
func _ahead_footway(p: Vector2, car: Vector2, forward: Vector2, level: float, centre: Vector2,
		right: Vector2, ahead: Vector2, half: Vector2) -> Vector2:
	var best := Vector2(-1.0, 0.0)
	var best_score := INF
	var reach := Vector2.ONE * AHEAD_SEARCH
	var lo := Vector2i(((p - reach) / CELL).floor())
	var hi := Vector2i(((p + reach) / CELL).floor())
	var occupants: Dictionary[int, Array] = {}
	for n in MAX:
		if _alive[n] == 1 and Vector2(_pos[n].x, _pos[n].z).distance_squared_to(p) <= 625.0:
			var i := _path[n]
			if not occupants.has(i):
				occupants[i] = []
			occupants[i].append(_s[n])
	var seen := {}
	for x in range(lo.x, hi.x + 1):
		for z in range(lo.y, hi.y + 1):
			var ids = _ahead_grid.get(Vector2i(x, z))
			if ids == null:
				continue
			for entry in range(0, ids.size(), 2):
				var i: int = ids[entry]
				var k: int = ids[entry + 1]
				if seen.has(k):
					continue
				seen[k] = true
				var a := _pts[k]
				var d := _pts[k + 1] - a
				var t := clampf((p - a).dot(d) / d.length_squared(), 0.0, 1.0)
				var q := a + d * t
				var dist := p.distance_squared_to(q)
				if dist >= minf(best_score, AHEAD_SEARCH * AHEAD_SEARCH) or (q - car).dot(forward) <= 0.0 or not _in_spawn_band(q, centre, right, ahead, half):
					continue
				var s := lerpf(_cum[k], _cum[k + 1], t)
				var score := dist
				if occupants.has(i):
					for other_s: float in occupants[i]:
						if absf(other_s - s) <= AHEAD_SEARCH:
							score += AHEAD_OCCUPANCY_COST
				if score >= best_score or is_wet(i) or s < _lo[i] or s > _hi[i]:
					continue
				var at := Vector3(q.x, _height(i, s, q), q.y)
				if Exposure.on_level(at, level) and not traffic.birth_visible(at, 1.8):
					best = Vector2(i, s)
					best_score = score
	return best


func _spawn_ahead(i: int, s: float, size: int, level: float, centre: Vector2, right: Vector2,
		ahead: Vector2, half: Vector2, retire := -1) -> void:
	if size > MAX - _alive_count + int(retire >= 0):
		return
	var spacing := _rng.randf_range(1.25, 1.6) if size > 1 else 0.0
	var start := s - spacing * (size - 1) * 0.5
	if start < _lo[i] or start + spacing * (size - 1) > _hi[i]:
		return
	var positions := PackedVector3Array()
	var offsets := PackedFloat32Array()
	for j in size:
		var at_s := start + j * spacing
		if _is_kept(i, at_s):
			return
		var off := _rng.randf_range(-0.3, 0.3) * _width[i]
		var q := _at(i, at_s, off)
		var pos := Vector3(q.x, _height(i, at_s, q), q.y)
		if not Exposure.on_level(pos, level) or traffic.birth_visible(pos, 1.8) or not _in_spawn_band(q, centre, right, ahead, half):
			return
		for other: Vector3 in positions:
			if pos.distance_squared_to(other) < SPAWN_CLEAR_SQ:
				return
		if not _spawn_clear(pos):
			return
		positions.append(pos)
		offsets.append(off)
	var dir := 1.0 if _rng.randf() < 0.5 else -1.0
	var speed := _rng.randf_range(1.0, 1.6)
	if retire >= 0:
		_kill(retire)
	for j in size:
		_place_walker(_alive.find(0), i, start + j * spacing, offsets[j], positions[j], dir, speed)


func _spawn_clear(pos: Vector3) -> bool:
	for n in MAX:
		if _alive[n] == 1 and pos.distance_squared_to(_pos[n]) < SPAWN_CLEAR_SQ:
			return false
	return true


func _in_spawn_band(q: Vector2, centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2) -> bool:
	var local := q - centre
	return absf(local.dot(right)) <= half.x and absf(local.dot(ahead)) <= half.y


## First scene item 6: a spawn at a random busy footway point (set_busy), a metre or two either way.
func _try_spawn_busy(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2, anywhere: bool) -> void:
	var zone := _busy_zone()
	var k := _rng.randi() % _busy_i.size()
	for t in 24:
		if _busy_b[k] == zone:
			break
		k = _rng.randi() % _busy_i.size()
	if _busy_b[k] != zone:
		return
	var i := _busy_i[k]
	_spawn_on(i, clampf(_busy_s[k] + _rng.randf_range(-1.5, 1.5), _lo[i], _hi[i]), centre, right, ahead, half, anywhere)


## A walker on footway `i` at `s` m along it, if that is inside the view's band and (once the view
## is filled) out of sight.
func _spawn_on(i: int, s: float, centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2, anywhere: bool,
		dir := 0.0) -> void:
	if _is_kept(i, s):
		return
	var off := _rng.randf_range(-0.3, 0.3) * _width[i]
	var q := _at(i, s, off)
	var pos := Vector3(q.x, _height(i, s, q), q.y)
	if not anywhere and traffic.birth_visible(pos, 1.8):
		return
	if not _in_spawn_band(q, centre, right, ahead, half) or not _spawn_clear(pos):
		return
	var n := _alive.find(0)
	if n < 0:
		return
	var heading := dir if dir != 0.0 else (1.0 if _rng.randf() < 0.5 else -1.0)
	_place_walker(n, i, s, off, pos, heading, _rng.randf_range(1.0, 1.6))


func _place_walker(n: int, i: int, s: float, off: float, pos: Vector3, dir: float, speed: float) -> void:
	_alive[n] = 1
	_alive_count += 1
	_path[n] = i
	_s[n] = s
	_dir[n] = dir
	_speed[n] = speed
	_off[n] = off
	_jump[n] = 0.0
	_dive[n] = 0.0
	_waits[n] = 0
	_phase[n] = _rng.randf() * TAU
	var k := _segment_at(i, s)
	var heading := (_pts[k + 1] - _pts[k]) * dir
	_write_walk_pose(n, pos, atan2(-heading.x, -heading.y))
	var shirt := Color(SHIRTS[_rng.randi() % SHIRTS.size()])
	var b := n * 16
	_buf[b + 12] = shirt.r
	_buf[b + 13] = shirt.g
	_buf[b + 14] = shirt.b
	# His look (a bag, a pack, a phone, long hair, a coat) from a count of births, not the RNG.
	_births += 1
	_buf[b + 15] = _rng.randf() * 0.99 + 16.0 * Models.person_look(_births * 131 + n)


## Someone coming up out of an underpass: at the hidden end of a way in whose mouth is in the view's
## band, walking out (hidden there, so the on-screen test is skipped).
func _try_spawn_portal(centre: Vector2, right: Vector2, ahead: Vector2, half: Vector2) -> void:
	var i := _portals[_rng.randi() % _portals.size()]
	if not _in_spawn_band(_at(i, _len[i]), centre, right, ahead, half):
		return
	_look(i)
	_spawn_on(i, _len[i] - 0.2, centre, right, ahead, half, true, -1.0)


## A scene takes `r` m round `at` of the pavement (place_scenes.gd): nobody is put there and whoever comes up to
## it turns back. Called while the spot is out of sight, so whoever is inside goes.
func reserve(id: StringName, at: Vector2, r: float) -> void:
	_kept[id] = Vector3(at.x, at.y, r)
	_cut_kept()
	for n in _alive.size():
		if _alive[n] == 1 and _is_kept(_path[n], _s[n]):
			_kill(n)


func release(id: StringName) -> void:
	_kept.erase(id)
	_cut_kept()


## The footways' stretches inside the reserved rounds: footway -> [from, to] pairs (m along it).
func _cut_kept() -> void:
	_kept_on.clear()
	for round_: Vector3 in _kept.values():
		var c := Vector2(round_.x, round_.y)
		var ways := {}
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for i in _grid.get(_cell(c + Vector2(dx, dz) * CELL), PackedInt32Array()):
					ways[i] = true
		for i: int in ways:
			var from := INF
			var to := -INF
			var s := 0.0
			while s <= _len[i]:
				if _at(i, s).distance_to(c) < round_.z:
					from = minf(from, s)
					to = maxf(to, s)
				s += 0.5
			if from <= to:
				_kept_on[i] = _kept_on.get(i, []) + [Vector2(from, to)]


func _is_kept(i: int, s: float) -> bool:
	return _kept_on.has(i) and _kept_on[i].any(func(r: Vector2) -> bool: return s >= r.x and s <= r.y)


func _kill(n: int) -> void:
	_alive[n] = 0
	_alive_count -= 1
	for k in 12:
		_buf[n * 16 + k] = 0.0


func _walk(n: int, dt: float) -> void:
	if _dive[n] > 0.0:
		_dive_walk(n, dt)
		return
	var i := _path[n]
	var s := _s[n] + _dir[n] * _speed[n] * dt
	if _deck[i] == PORTAL and s > _len[i] and _rng.randf() < PORTAL_IN:
		_kill(n)  # gone down into the passage, out of sight under the street
		return
	if s < _lo[i] or s > _hi[i]:
		# Carry on into a footway that joins here, else turn back (loop 10a: also a metre
		# short of the water).
		var end := (s < _lo[i] and _lo[i] <= 0.0) or (s > _hi[i] and _hi[i] >= _len[i])
		var joins := (_joins_start[i] if s < _lo[i] else _joins_end[i]) if end else PackedInt32Array()
		var j := joins[_rng.randi() % joins.size()] if not joins.is_empty() else -1
		if j >= 0 and _enterable(j / 2, j % 2 == 0) and not _is_kept(j / 2, 0.0 if j % 2 == 0 else _len[j / 2]):
			i = j / 2
			_path[n] = i
			_dir[n] = 1.0 if j % 2 == 0 else -1.0
			s = 0.0 if j % 2 == 0 else _len[i]
		else:
			_dir[n] = -_dir[n]
			s = clampf(s, _lo[i], _hi[i])
	if not _across.is_empty() and _jump[n] <= 0.0 and _car_in_way(_pos[n], _at(i, s, _off[n])):
		if _waits[n] == 0:
			_waits[n] = 1
			_buf[n * 16 + 15] = pose_alpha(_buf[n * 16 + 15], POSE_STILL)
		return
	if _waits[n] == 1:
		_waits[n] = 0
		_buf[n * 16 + 15] = walk_alpha(_buf[n * 16 + 15])
	if not _kept_on.is_empty() and _kept_on.has(i):
		for r: Vector2 in _kept_on[i]:
			if s > r.x and s < r.y:
				# Up to a scene's place: back the way they came (or the short way out of it). One that takes the
				# footway's whole end is left by its other end.
				_dir[n] = 1.0 if (s > (r.x + r.y) * 0.5 and r.y < _hi[i]) or r.x <= _lo[i] else -1.0
	_s[n] = s
	var hop := 0.0
	if _jump[n] > 0.0:
		var jt := maxf(0.0, _jump[n] - dt)
		_jump[n] = jt
		_off[n] = move_toward(_off[n], _jump_to[n], dt * 4.0)
		hop = sin(PI * (1.0 - jt / JUMP_T)) * JUMP_H
	elif absf(_off[n]) > _width[i] * 0.45:
		# Back onto the footway after a dive onto its verge.
		_off[n] = move_toward(_off[n], signf(_off[n]) * _width[i] * 0.45, dt * DRIFT_BACK)
	var q := _at(i, s, _off[n])
	_phase[n] += dt * 9.0
	var y := _height(i, s, q) + absf(sin(_phase[n])) * 0.05 + hop
	var step := Vector2(q.x - _pos[n].x, q.y - _pos[n].z)
	var yaw := atan2(-step.x, -step.y) if step.length_squared() > 0.000001 else 0.0
	_write_walk_pose(n, Vector3(q.x, y, q.y), yaw)


## A car across the pavement in the walker's next step towards it. One it has caught may walk on out.
func _car_in_way(from: Vector3, to: Vector2) -> bool:
	for d: Object in _across:
		var at: Vector3 = d.pos
		if absf(at.x - to.x) > 5.0 or absf(at.z - to.y) > 5.0 or absf(at.y - from.y) > 2.0:
			continue
		var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
		var room := Vector2(d.size.x * 0.5 + ACROSS_GAP, d.length * 0.5 + ACROSS_GAP)
		var a := Vector2(from.x - at.x, from.z - at.z)
		var b := to - Vector2(at.x, at.z)
		var side := absf(b.dot(fwd.orthogonal()))
		if side < room.x and absf(b.dot(fwd)) < room.y and side < absf(a.dot(fwd.orthogonal())) \
				and not (absf(a.dot(fwd.orthogonal())) < d.size.x * 0.5 and absf(a.dot(fwd)) < d.length * 0.5):
			return true
	return false


func _write_walk_pose(n: int, pos: Vector3, yaw: float) -> void:
	_pos[n] = pos
	var c := cos(yaw)
	var sn := sin(yaw)
	var b := n * 16
	_buf[b] = c
	_buf[b + 1] = 0.0
	_buf[b + 2] = sn
	_buf[b + 3] = pos.x
	_buf[b + 4] = 0.0
	_buf[b + 5] = 1.0
	_buf[b + 6] = 0.0
	_buf[b + 7] = pos.y
	_buf[b + 8] = -sn
	_buf[b + 9] = 0.0
	_buf[b + 10] = c
	_buf[b + 11] = pos.z
