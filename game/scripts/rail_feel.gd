extends Node
## The car over tram rails (F, 2026-12-31): each axle that crosses a track knocks once in the hand
## (Access.buzz) and in the ear, and the body rocks on its springs, so a double track reads as
## "ta-tam, ta-tam" at the car's own speed. Along a rail there is one soft touch; on a track's own
## bed (sleepers and gravel, `trams[].bed`) the car trembles, and the hand's part of that fades
## after BED_HAND_S, because a buzz that never ends goes numb. Only the look, the sound and the
## buzz: speed, grip and steering are untouched.
##
## The rails are the map's own lines (`trams`), filed by cell once at load; away from a track a step
## costs one dictionary look-up. main.gd makes it after the sound.

const Access := preload("res://scripts/access.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Haptics := preload("res://scripts/haptics.gd")

const CELL := 16.0
## A rail from the track's centre line (map_builder.gd _build_trams draws them there).
const RAIL := 0.72
## The wheels from the car's middle: the front axle ahead, the back one behind, and across. WHEELS has the
## lent vehicles whose own are elsewhere (ogorek.gd AXLES, models.gd player_bike_meshes).
const WHEELS_CAR := Vector3(1.25, 1.25, 0.7)
const WHEELS := {"ogorek": Vector3(2.35, 2.1, 1.02), "bike": Vector3(0.88, 0.88, 0.02)}
## An axle's next rail is the same track's while its centre line lies within SAME_TRACK of the last
## one's and the axle has gone less than SAME_WAY since.
const SAME_TRACK := 1.0
const SAME_WAY := 8.0
## A track further than this from the car's middle has no wheel on it, for the longest of them (the bus).
const NEAR := RAIL + 2.35 + 1.02 + 0.5
const SLOWEST := 1.5
## Full strength from this speed (m/s).
const FULL_V := 14.0
## Under this sine of the angle to the rail the wheel runs along it instead of over it.
const ALONG := 0.17
const ALONG_GAP := 0.6
## A step longer than this is a tow or a jump across the map, not a drive.
const JUMP := 5.0
## The car stands on the track's level within this (a bridge or a tunnel over the track is not on it).
const LEVEL := 0.8
const HAND_MS := 45
const HAND_CROSS := Vector2(0.58, 0.85)
const HAND_ALONG := 0.55
## Knocks closer than the phone can play apart (haptics.gd GAP_USEC; a car's two axles over 128 km/h) wait
## their turn this long at most, then are dropped.
const PULSE_LATE := 0.2
const BED_REACH := 1.6
const BED_GAP := 0.3
const BED_HAND_S := 1.8
const BED_REST_S := 3.0

var car: CharacterBody3D
var sfx: Node
var map: Node3D
## Knocks given so far, by axle (the check reads them), and trembles in the hand on a track's bed.
var knocks := 0
var touches := 0
var trembles := 0

## Per piece of track: its ends, its deck (-1: the ground) and whether it is a bed's.
var _a := PackedVector2Array()
var _b := PackedVector2Array()
var _dk := PackedInt32Array()
var _bed := PackedByteArray()
var _cells := {}
## The four wheels at the last step: front left, front right, back left, back right.
var _was := PackedVector2Array()
## Per axle, the way driven since its last rail and that rail's piece of track.
var _since := PackedFloat32Array([INF, INF])
var _last := PackedInt32Array([-1, -1])
## Per axle, the way its wheels moved over that rail: coming back over it is a new crossing.
var _way := PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
## Pulses waiting for the hand: (strength, seconds left to play it).
var _pulses: Array[Vector2] = []
## Where a bed's sleepers lie under something smooth, by cell: a road or a footway paved over it
## (`tram_xings`), grass or slabs.
var _paved := {}
var _hit_id := -1
var _along_wait := 0.0
var _bed_t := 0.0
var _off_t := BED_REST_S
var _bed_wait := 0.0


static func build(world: Node, player: CharacterBody3D, city: Node3D, sounds: Node, data: Dictionary) -> Node:
	var feel: Node = load("res://scripts/rail_feel.gd").new()
	feel.name = "RailFeel"
	feel.car = player
	feel.map = city
	feel.sfx = sounds
	feel.pave(data.get("tram_xings", []))
	# A stretch laid in grass or slabs (tram_look.gd) has no sleepers under the wheels either.
	if city is MapBuilder:
		for s: Dictionary in (load("res://scripts/tram_look.gd") as GDScript).load_table(city)["stretches"]:
			if s["kind"] in ["GREEN", "SLABS"]:
				feel.smooth(s["ring"])
	feel.file(data.get("trams", []))
	player.relocated.connect(feel.forget)
	world.add_child(feel)
	return feel


## The car was put somewhere else (a tow, a job's start): its wheels crossed nothing on the way.
func forget() -> void:
	_was.clear()
	_since.fill(INF)
	_pulses.clear()


## Files the paved crossings by cell: as map_builder.gd _build_tram_crossings draws them.
func pave(crossings: Array) -> void:
	for x: Dictionary in crossings:
		var ring := PackedVector2Array()
		var p: Array = x.get("foot", x["p"])
		for i in range(0, p.size() - 1, 2):
			ring.append(Vector2(p[i], p[i + 1]))
		var rings: Array[PackedVector2Array] = [ring]
		if not x.has("foot"):
			rings = Geometry2D.offset_polyline(ring, float(x["w"]) * 0.5, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT)
		for r in rings:
			smooth(r)


## Files one outline that has no sleepers on top.
func smooth(ring: PackedVector2Array) -> void:
	var box := Rect2(ring[0], Vector2.ZERO)
	for q in ring:
		box = box.expand(q)
	for z in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
		for x in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
			var key := Vector2i(x, z)
			if not _paved.has(key):
				_paved[key] = []
			_paved[key].append(ring)


func _on_paving(p: Vector2) -> bool:
	for r: PackedVector2Array in _paved.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
		if Geometry2D.is_point_in_polygon(p, r):
			return true
	return false


## Files the tracks by cell, cut where a bed begins and ends.
func file(tracks: Array) -> void:
	for t: Dictionary in tracks:
		var p: Array = t["p"]
		var beds: Array = t.get("bed", [])
		var run := 0.0
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			var length := a.distance_to(b)
			if length < 0.01:
				continue
			var cuts: Array[float] = [0.0, length]
			for bed: Array in beds:
				for s: float in bed:
					if s - run > 0.01 and s - run < length - 0.01:
						cuts.append(s - run)
			cuts.sort()
			for k in cuts.size() - 1:
				var mid := run + (cuts[k] + cuts[k + 1]) * 0.5
				var q := a.lerp(b, (cuts[k] + cuts[k + 1]) * 0.5 / length)
				var on_bed := beds.any(func(bed: Array) -> bool: return mid >= float(bed[0]) and mid <= float(bed[1]))
				_file_piece(a.lerp(b, cuts[k] / length), a.lerp(b, cuts[k + 1] / length), int(t.get("dk", -1)),
						on_bed and not MapBuilder.green_track(q))
			run += length


func _file_piece(a: Vector2, b: Vector2, dk: int, bed: bool) -> void:
	var id := _a.size()
	_a.append(a)
	_b.append(b)
	_dk.append(dk)
	_bed.append(int(bed))
	# Every cell within a car's reach of the piece, so a step looks up only the car's own cell.
	var box := Rect2(a, Vector2.ZERO).expand(b).grow(NEAR)
	for z in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
		for x in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
			var key := Vector2i(x, z)
			if not _cells.has(key):
				_cells[key] = PackedInt32Array()
			_cells[key].append(id)


func _physics_process(dt: float) -> void:
	if car != null and car.is_inside_tree():
		step(dt)


func step(dt: float) -> void:
	var at := Vector2(car.global_position.x, car.global_position.z)
	_along_wait -= dt
	_bed_wait -= dt
	_off_t += dt
	if _off_t > BED_REST_S:
		_bed_t = 0.0
	var ids: PackedInt32Array = _cells.get(Vector2i(floori(at.x / CELL), floori(at.y / CELL)), PackedInt32Array())
	ids = _near(ids, at)
	_play_pulses(dt)
	if ids.is_empty() or car.parked or car.in_water or not car.visible or car.collision_mask == 0:
		_was.clear()
		_since.fill(INF)
		return
	var fwd := Vector2(-car.global_transform.basis.z.x, -car.global_transform.basis.z.z).normalized()
	var side := Vector2(-fwd.y, fwd.x)
	var at_wheels: Vector3 = WHEELS.get(car.model, WHEELS_CAR)
	var front := at + fwd * at_wheels.x
	var back := at - fwd * at_wheels.y
	side *= at_wheels.z
	var now := PackedVector2Array([front - side, front + side, back - side, back + side])
	var was := _was
	_was = now
	if was.size() != 4 or was[0].distance_to(now[0]) > JUMP:
		_since.fill(INF)
		return
	var speed := (now[0] + now[1]).distance_to(was[0] + was[1]) * 0.5 / dt
	if speed < SLOWEST:
		return
	for axle in 2:
		var hit := _axle_hit(ids, was, now, axle * 2)
		_since[axle] += was[axle * 2].distance_to(now[axle * 2])
		if hit.x > 0.0:
			_answer(axle, hit, speed, now[axle * 2] - was[axle * 2])
	_tremble(ids, at, speed, dt)


## Of the cell's pieces of track, those the car can reach with a wheel.
func _near(ids: PackedInt32Array, at: Vector2) -> PackedInt32Array:
	var out := PackedInt32Array()
	for id in ids:
		if at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, _a[id], _b[id])) < NEAR * NEAR:
			out.append(id)
	return out


## The hardest rail an axle's two wheels went over in this step: (the sine of its angle, -1 left
## wheel, 1 right, 0 both), ZERO for none.
func _axle_hit(ids: PackedInt32Array, was: PackedVector2Array, now: PackedVector2Array, first: int) -> Vector2:
	var best := 0.0
	var sides := [false, false]
	for w in 2:
		var p := was[first + w]
		var q := now[first + w]
		var way := p.distance_to(q)
		if way < 0.001:
			continue
		for id in ids:
			var dir := _b[id] - _a[id]
			var length := dir.length()
			dir /= length
			var d0 := dir.cross(p - _a[id])
			var d1 := dir.cross(q - _a[id])
			for rail: float in [-RAIL, RAIL]:
				if (d0 - rail) * (d1 - rail) > 0.0 or d0 == d1:
					continue
				var s := (p.lerp(q, (rail - d0) / (d1 - d0)) - _a[id]).dot(dir)
				if s < 0.0 or s > length or not _on_level(id, q):
					continue
				sides[w] = true
				var sine := minf(absf(d1 - d0) / way, 1.0)
				if sine > best:
					best = sine
					_hit_id = id
	return Vector2(maxf(best, 0.001), float(sides[1]) - float(sides[0])) if sides[0] or sides[1] else Vector2.ZERO


func _on_level(id: int, p: Vector2) -> bool:
	return absf(map.deck_height(_dk[id], p.x, p.y) - car.global_position.y) < LEVEL


func _answer(axle: int, hit: Vector2, speed: float, way: Vector2) -> void:
	var hard := clampf(speed / FULL_V, 0.25, 1.0)
	if hit.x < ALONG:
		if _along_wait <= 0.0:
			_along_wait = ALONG_GAP
			touches += 1
			car.rail_knock(0.0, hit.y * 0.35 * hard)
			Access.buzz(HAND_MS, HAND_ALONG)
		return
	var same := _since[axle] < SAME_WAY and _way[axle].dot(way) > 0.0 and _same_track(_last[axle], _hit_id)
	_way[axle] = way
	_since[axle] = 0.0
	_last[axle] = _hit_id
	var k := hit.x * hard
	# The nose lifts over the front axle's rail, the tail over the back one's.
	car.rail_knock((k if axle == 0 else -k) * (0.5 if same else 1.0), hit.y * k * 0.6)
	if same:
		return
	knocks += 1
	_bed_wait = BED_GAP
	_pulses.append(Vector2(lerpf(HAND_CROSS.x, HAND_CROSS.y, k) * (1.0 if axle == 0 else 0.9), PULSE_LATE))
	_play_pulses(0.0)
	if sfx != null:
		sfx.play("rail_knock", linear_to_db(clampf(k, 0.3, 1.0)), 1.0 if axle == 0 else 0.92)


## The hand's knocks one by one, each when the last has ended. A crash's own buzz goes straight to
## haptics.gd and wins over them.
func _play_pulses(dt: float) -> void:
	for i in range(_pulses.size() - 1, -1, -1):
		_pulses[i].y -= dt
		if _pulses[i].y < 0.0:
			_pulses.remove_at(i)
	if not _pulses.is_empty() and Haptics.ready():
		Access.buzz(HAND_MS, _pulses.pop_front().x)


func _same_track(one: int, other: int) -> bool:
	if one < 0 or one == other:
		return one == other
	var near := Geometry2D.get_closest_points_between_segments(_a[one], _b[one], _a[other], _b[other])
	return near[0].distance_to(near[1]) < SAME_TRACK


## On a track's own bed: the sleepers under the wheels.
func _tremble(ids: PackedInt32Array, at: Vector2, speed: float, dt: float) -> void:
	if _bed_wait > 0.0:
		return
	for id in ids:
		if _bed[id] == 0:
			continue
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, _a[id], _b[id])) > BED_REACH or not _on_level(id, at):
			continue
		if _on_paving(at):
			return
		_bed_wait = BED_GAP
		_off_t = 0.0
		var k := clampf(speed / FULL_V, 0.25, 1.0)
		car.rail_knock((0.3 if int(_bed_t / BED_GAP) % 2 == 0 else -0.3) * k, 0.12 * k)
		_bed_t += BED_GAP + dt
		if _bed_t < BED_HAND_S:
			trembles += 1
			Access.buzz(HAND_MS, HAND_ALONG)
		return

