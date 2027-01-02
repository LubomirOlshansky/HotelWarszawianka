extends RefCounted
## Cast and vehicle layouts for crash_scenes.gd. Loading builds the resources; the owner
## chooses the site and advances every clip, cue, observation and cleanup.

const Cast := preload("res://scripts/scene_cast.gd")
const Props := preload("res://scripts/scene_props.gd")
const Models := preload("res://scripts/models.gd")
const Fleet := preload("res://scripts/fleet_looks.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Traffic := preload("res://scripts/traffic.gd")
const FILE := "res://data/street_skits.json"
const LINES := "street_skits"
const COMING_UP := 40.0
const SPEECH_NEAR := 12.0
const SPEECH_FAR := 45.0
const READ_REACH := 55.0
const POSE_STEP := 1.0 / 30.0

static var _catalog := {}

var _variants := {}
var _streams := {}
var _bags := {}
var _last := {}

var cast: Cast
var ending := {}
var mouths := {}
var _car_starts := PackedVector3Array()
var _car_axes: Basis


static func catalog() -> Dictionary:
	if _catalog.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if not data is Dictionary or not data.get("skits") is Array:
			push_error("street skits: cannot read catalogue")
			_catalog = {"on": false, "kinds": {}}
			return _catalog
		var kinds := {}
		for row: Variant in data["skits"]:
			if not row is Dictionary or not valid(row) or kinds.has(row["id"]):
				push_error("street skits: invalid or duplicate entry")
				continue
			kinds[row["id"]] = row
		_catalog = {"on": data.get("on", false), "kinds": kinds}
	return _catalog


static func entry(kind: String) -> Dictionary:
	return catalog()["kinds"].get(kind, {})


static func room(kind: String) -> Vector2:
	var row := entry(kind)
	return Vector2(row["span"], row["depth"]) if not row.is_empty() else Vector2.ZERO


static func family(kind: String) -> StringName:
	return StringName(entry(kind).get("family", kind))


static func open(kind: String, hour: float) -> bool:
	var hours: Array = entry(kind).get("hours", [])
	if hours.is_empty():
		return false
	var h := fposmod(hour, 24.0)
	return (h >= float(hours[0]) and h < float(hours[1])) if hours[0] < hours[1] else (h >= float(hours[0]) or h < float(hours[1]))


static func weight(kind: String) -> float:
	return float(entry(kind).get("share", 0.0)) if catalog()["on"] else 0.0


## Validate the catalogue before building pools. The headless guard also checks the whole swept
## footprint and the dialogue, which need the compiled casts and the actual vehicle sizes.
static func valid(row: Dictionary) -> bool:
	if String(row.get("id", "")).is_empty() or row.get("room") != "kerb":
		return false
	if float(row.get("span", 0)) <= 0 or float(row.get("depth", 0)) <= 0 or float(row.get("height", 0)) <= 0:
		return false
	var overhang := float(row.get("roof_overhang", 0.0))
	if overhang < 0.0 or overhang > 0.5:
		return false
	if not Props.SETS.has(row.get("things")) or String(row.get("family", "")).is_empty():
		return false
	var hours: Array = row.get("hours", [])
	if hours.size() != 2 or hours[0] < 0 or hours[0] >= 24 or hours[1] < 0 or hours[1] > 24 or hours[0] == hours[1]:
		return false
	var act := float(row.get("act", 0))
	var payoff := float(row.get("payoff", 0))
	if row.get("look", []).size() != 3 or float(row.get("loop", 0)) <= 0.0 or payoff <= 0.0 or payoff > act or act > 2.0:
		return false
	var members := {}
	var people := {}
	for member: Dictionary in row.get("cast", []):
		var id := String(member.get("id", ""))
		if id.is_empty() or members.has(id) or not _valid_clip(member.get("loop", []), row["loop"]):
			return false
		members[id] = true
		if member.has("thing"):
			if member["thing"] not in Props.SETS[row["things"]]:
				return false
		else:
			people[id] = true
			if member.get("escape", []).is_empty():
				return false
	for member: Dictionary in row["cast"]:
		if member.has("held") and not people.has(member["held"]):
			return false
	var roles := {}
	for car: Dictionary in row.get("cars", []):
		if roles.has(car["role"]) or int(car["kind"]) not in [0, 2] or car["at"].size() != 3:
			return false
		if int(car["shape"]) < 0 or int(car["shape"]) >= Models.TRAFFIC[int(car["kind"])].size():
			return false
		if int(car.get("livery", 0)) not in range(Fleet.LIVERIES.size()):
			return false
		roles[car["role"]] = true
	var endings: Array = row.get("endings", [])
	if people.is_empty() or endings.size() < 2:
		return false
	var ids := {}
	for end: Dictionary in endings:
		if ids.has(end["id"]) or end.get("act", {}).is_empty() or end.get("talk", []).size() != 1:
			return false
		ids[end["id"]] = true
		for id: String in end["act"]:
			if not members.has(id) or not _valid_clip(end["act"][id], row["act"]):
				return false
		var last_cue := -1.0
		for cue: Array in end["talk"]:
			if cue.size() != 3 or cue[0] < last_cue or cue[0] < 0 or cue[0] > act or not people.has(cue[1]) or String(cue[2]).is_empty():
				return false
			last_cue = float(cue[0])
		for id: String in end.get("follow", []):
			if not members.has(id):
				return false
		for id: String in end.get("moves", {}):
			if not roles.has(id) or end["moves"][id].size() != 3:
				return false
	return true


static func _valid_clip(keys: Array, duration: float) -> bool:
	var previous := -1.0
	for key: Array in keys:
		if key.size() != 7 or float(key[0]) <= previous or float(key[0]) > duration:
			return false
		if key[4] != "gone" and not Props.SKIT_POSES.has(key[4]):
			return false
		previous = float(key[0])
	return not keys.is_empty() and keys[0][0] == 0


func setup(parent: Node, seed_value: int) -> void:
	var seed_rng := RandomNumberGenerator.new()
	if seed_value < 0:
		seed_rng.randomize()
		seed_value = seed_rng.randi()
	_bags.clear()
	_last.clear()
	for kind: String in catalog()["kinds"]:
		if weight(kind) <= 0.0:
			continue
		var stream := RandomNumberGenerator.new()
		stream.seed = seed_value ^ kind.hash()
		_streams[kind] = stream
		if _variants.has(kind):
			continue
		var base := entry(kind)
		var variants: Array[Cast] = []
		for end: Dictionary in base["endings"]:
			var spec := base.duplicate()
			var people: Array = base["cast"].duplicate(true)
			spec["cast"] = people
			spec["follow"] = end.get("follow", [])
			spec["radius"] = room(kind).length() * 0.5 + 0.5
			for member: Dictionary in people:
				if end["act"].has(member["id"]):
					member["act"] = end["act"][member["id"]]
			var player := Cast.new()
			player.setup(spec)
			parent.add_child(player)
			variants.append(player)
		_variants[kind] = variants


func enabled(kind: String) -> bool:
	return _variants.has(kind) and weight(kind) > 0.0


## Peek until a payoff is credited. The failed search, abandoned take or exhausted car pool
## leaves the same ending available for the next opportunity.
func next_ending(kind: String) -> int:
	var bag: Array = _bags.get(kind, [])
	if bag.is_empty():
		bag = range(entry(kind)["endings"].size())
		var rng: RandomNumberGenerator = _streams[kind]
		for i in range(bag.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var held: int = bag[i]
			bag[i] = bag[j]
			bag[j] = held
		if bag.back() == _last.get(kind, -1):
			bag.push_front(bag.pop_back())
		_bags[kind] = bag
	return int(bag.back())


func witnessed(kind: String, index: int) -> void:
	var bag: Array = _bags[kind]
	if not bag.is_empty() and bag.back() == index:
		_last[kind] = bag.pop_back()


func mirror(kind: String) -> bool:
	return _streams[kind].randi_range(0, 1) == 1


## End-on layouts keep the driving axis. Their mirror reflects across the centre
## of the verified strip, so a prop facing upstream keeps facing the approach.
static func axes(lay: Dictionary, mirrored: bool, end_on := false) -> Basis:
	var along: Vector2 = lay["along"]
	var across: Vector2 = -lay["out"]
	if mirrored:
		if end_on:
			across = -across
		else:
			along = -along
	return Basis(Vector3(along.x, 0.0, along.y), Vector3.UP, Vector3(across.x, 0.0, across.y))


static func facing(basis: Basis, turn: float) -> float:
	var way := basis * Vector3(sin(deg_to_rad(turn)), 0.0, cos(deg_to_rad(turn)))
	return atan2(-way.x, -way.z)


## Frustum planes first, including the true far plane. Within a lens, only opaque cover
## across the footprint and at several heights can conceal a stage.
static func hidden(lay: Dictionary, cam: Camera3D, map: Node3D) -> bool:
	if cam == null:
		return true
	var mid: Vector2 = lay["mid"]
	var room_size: Vector2 = lay["skit_room"]
	var axes_at := axes(lay, false)
	var ground: float = map.ground_height(mid.x, mid.y)
	var centre := Vector3(mid.x, ground, mid.y)
	var span := room_size.x * 0.5
	var depth := room_size.y * 0.5 + float(lay.get("roof_overhang", 0.0))
	var top := float(lay["height"])
	const BELOW := 0.35
	var box_middle := centre + Vector3.UP * (top - BELOW) * 0.5
	for plane: Plane in cam.get_frustum():
		var normal := plane.normal
		var extent := absf(normal.dot(axes_at.x)) * span + absf(normal.y) * (top + BELOW) * 0.5 + absf(normal.dot(axes_at.z)) * depth
		if plane.distance_to(box_middle) > extent:
			return true
	if cam.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return false
	var columns := ceili(room_size.x / 2.5)
	var rows := ceili(room_size.y / 2.5)
	for i in columns + 1:
		for j in rows + 1:
			for h: float in [top, top * 0.5, 0.25]:
				var p := centre + axes_at * Vector3(lerpf(-span, span, float(i) / columns), h,
						lerpf(-depth, depth, float(j) / rows))
				if not FollowCamera.screened(map, p, cam.global_position):
					return false
	return true


## Use the traffic pool transactionally. All cars are off-lane before the cast can wake.
func acquire(kind: String, index: int, lay: Dictionary, mirrored: bool, pool: Node3D,
		e: int, lane: int, height: Callable) -> Array:
	var base := entry(kind)
	var end: Dictionary = base["endings"][index]
	var basis := axes(lay, mirrored, bool(base.get("end_on", false)))
	var mid: Vector2 = lay["mid"]
	var drivers := []
	for row: Dictionary in base["cars"]:
		var a: Array = row["at"]
		var p := Vector3(mid.x, 0.0, mid.y) + basis * Vector3(a[0], 0.0, a[1])
		p.y = float(height.call(p.x, p.z)) + float(a[2])
		var yaw := facing(basis, float(row["turn"]))
		var s: float = lay["s"]
		var d: Traffic.Driver = pool.add_parked_car(e, s, p, yaw, lane, int(row["shape"]), Color(row["paint"]), int(row["kind"]))
		if d == null:
			for acquired: Traffic.Driver in drivers:
				pool.drop_parked(acquired)
			return []
		var width := float(row.get("width", d.size.x))
		d.width_scale = width / d.size.x
		d.size.x = width
		pool.park(d, e, s, p, yaw)
		if bool(row.get("hazard", false)):
			d.hazard = true
			d.indicator = Traffic.Indicator.HAZARDS
		var liveries: Dictionary = end.get("liveries", {})
		var livery := int(liveries.get(row["role"], row.get("livery", 0)))
		if livery > 0:
			pool.paint_courier(d, livery)
		drivers.append(d)
	return drivers


func bind(kind: String, index: int, lay: Dictionary, mirrored: bool, height: Callable, drivers: Array) -> void:
	cast = _variants[kind][index]
	ending = entry(kind)["endings"][index]
	_car_axes = axes(lay, mirrored, bool(cast.spec.get("end_on", false)))
	cast.bind(lay["mid"], Vector2(_car_axes.x.x, _car_axes.x.z), height, Vector2(_car_axes.z.x, _car_axes.z.z))
	cast.wake()
	_car_starts.resize(drivers.size())
	for i in drivers.size():
		_car_starts[i] = drivers[i].pos


func move_cars(pool: Node3D, drivers: Array) -> void:
	var moves: Dictionary = ending.get("moves", {})
	if moves.is_empty():
		return
	var start := float(ending.get("move_at", 0.0))
	var u := smoothstep(start, cast.length(), cast.clock)
	var rows: Array = cast.spec["cars"]
	for i in drivers.size():
		if not moves.has(rows[i]["role"]):
			continue
		var a: Array = moves[rows[i]["role"]]
		var d: Traffic.Driver = drivers[i]
		d.pos = _car_starts[i] + _car_axes * Vector3(a[0], a[2], a[1]) * u
		pool.update_near_occupant(d.near_occupant, d.pos, Vector3.ZERO, d.yaw, Vector2(d.length, d.size.x))


func lead() -> Vector3:
	return cast.look if cast != null else Vector3.INF


func say(dialogue: Node, member: String, tag: String) -> void:
	if dialogue == null:
		return
	if not mouths.has(member):
		var player := cast
		mouths[member] = func() -> Vector3: return player.head(member)
	dialogue.say_reaction(mouths[member], "", LINES, tag, 2.8, Color("#ffc21a"), 3.0, true, "street_skit")


func hush(dialogue: Node) -> void:
	if dialogue != null and dialogue.bubbles != null:
		for mouth: Callable in mouths.values():
			dialogue.bubbles.hush(mouth)
	mouths.clear()


func clear(dialogue: Node) -> void:
	hush(dialogue)
	cast.sleep()
	cast = null
	ending = {}
