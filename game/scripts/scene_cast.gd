extends Node3D
## A reusable cast for fixed places and street skits. Compiles local keys once, plays its
## clips and draws them in two MultiMeshes, one of people and one of things (scene_props.gd). It also keeps
## them out from under the player's car: whoever stands in its way leaps clear and walks back afterwards.
## The scene's owner decides when a clip plays.
##
## A scene: "id", "at" [x, z] its middle, "along" [x, z] the street's way, "surface" "ground" or "top" (a bridge
## deck), "radius" the room it takes (m), "look" [along, across, up] the point a driver must see ("far_look" the other end of a long one: either will do), "hours" [from, to],
## "things" a set of scene_props.gd, "lines" its group in dialogue.json, "loop" and "act" seconds, "cues"
## [second of the act, "sound", name] or [second, "say", member, tag], "talk" and "talk_after" [member, tag] in
## turn, "solid" [along, across, width, height, depth] one box a car hits.
## A member of "cast": "id", "thing" (none: a person), "role", "paint", "trousers" 0..1, "size", "held" (whose hand),
## "escape" [[along, across]...] where it leaps to, "fall" (its act is not eased), and the clips "loop", "act",
## "after" and "leave" (a goodbye, played once like the act; none: the loop), each a list of keys
##   [second, along, across, turn, pose, up, lean]
## in metres and degrees: across grows towards the road; a turn of 0 faces the road, 90 along the street; a pose is
## one of scene_props.gd POSES or "gone"; up is over the ground; a lean above 0 goes back, or rolls
## around the forward axis if the member has "roll". A clip starts from
## wherever its member is, so a surprise can start at any moment.

const MapBuilder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Props := preload("res://scripts/scene_props.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Walkers := preload("res://scripts/pedestrians.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

enum Clip { LOOP, ACT, AFTER, LEAVE }
const CLIP_KEYS := ["loop", "act", "after", "leave"]
## The clips played once and then held; the others go round and round.
const ONCE := [Clip.ACT, Clip.LEAVE]
## Numbers a key: second, x, ground, z, turn (radians, the map's), pose, up, lean (radians).
const STRIDE := 8
const RUN := 8
const GONE := 9
## A clip takes over from where everybody stands in this long (s).
const BLEND := 0.35
const AFTER_LOOP := 6.0
## The car clears a person by this much past its side (m); they walk back at this pace (m/s) once it is
## this far away (m), and look at it until then.
const CLEAR := 1.2
const WALK_BACK := 1.5
const CAR_GONE := 9.0
## A horn's start: up and down once.
const HOP := 0.32
const HOP_TIME := 0.4
## The balloons may rise this far (m).
const TALL := 40.0

## What a member is doing: its clip, a leap, waiting for the car to go, walking back.
enum Stand { CLIP, LEAP, WAIT, BACK }

var spec := {}
var middle := Vector3.ZERO
var look := Vector3.ZERO
var far_look := Vector3.ZERO
var clip := Clip.LOOP
var clock := 0.0
## People who leapt from the car since the scene woke (the check, the spoiled scene).
var leaps := 0
var face_at := Vector3.INF
var _follow := {}

var _origin := Vector2.ZERO
var _along := Vector2.RIGHT
var _across := Vector2.DOWN
var _ids := {}
var _local_clips: Array[Array] = []
var _height_points := PackedVector2Array()
var _heights := PackedFloat32Array()
var _clips: Array[Array] = []
var _local_escape: Array[PackedVector2Array] = []
var _stretch := PackedVector3Array()
var _mount := PackedVector3Array()
var _skit := false
## Drawn by scene_people.gd's figures.
var _remodel := false
var _is_person := PackedByteArray()
var _slot := PackedInt32Array()
var _size := PackedFloat32Array()
var _held := PackedInt32Array()
var _fall := PackedByteArray()
var _roll := PackedByteArray()
var _outfit := PackedFloat32Array()
var _still_outfit := PackedFloat32Array()
var _escape: Array[PackedVector2Array] = []
## Where each one is drawn now: [position, turn, pose, up, lean].
var _pos := PackedVector3Array()
var _turn := PackedFloat32Array()
var _pose := PackedInt32Array()
var _up := PackedFloat32Array()
var _lean := PackedFloat32Array()
## The same at the last change of clip.
var _from: Array = []
var _stand := PackedByteArray()
var _leap_t := PackedFloat32Array()
var _leap_a := PackedVector3Array()
var _leap_b := PackedVector3Array()
var _leap_up := PackedFloat32Array()
var _hop := 0.0
var _walk_phase := 0.0
var _people: MultiMeshInstance3D
var _things: MultiMeshInstance3D
var _people_buf := PackedFloat32Array()
var _things_buf := PackedFloat32Array()
## A thing was written since they were last sent.
var _things_moved := true
var _body: StaticBody3D


## Compile local clips and allocate the cast once. Fixed places may supply their height here.
func setup(entry: Dictionary, height := Callable()) -> void:
	assert(spec.is_empty())
	spec = entry
	_skit = spec.has("room")
	name = str(spec["id"]).to_pascal_case()
	var cast: Array = spec["cast"]
	var n := cast.size()
	_remodel = _skit or (spec.has("surface") and _fits_people(cast))
	for i in n:
		_ids[cast[i]["id"]] = i
	for member: String in spec.get("follow", []):
		_follow[_ids[member]] = true
	var people := 0
	var things := 0
	var names: Array = Props.SETS[spec["things"]]
	var height_indices := {}
	for i in n:
		var row: Dictionary = cast[i]
		var person: bool = not row.has("thing")
		_is_person.append(1 if person else 0)
		_slot.append(people if person else things)
		people += int(person)
		things += int(not person)
		_size.append(float(row.get("size", 1.0)))
		var stretch: Array = row.get("stretch", [1.0, 1.0, 1.0])
		_stretch.append(Vector3(stretch[0], stretch[1], stretch[2]))
		var mount: Array = row.get("mount", [0.0, 0.0, 0.0])
		_mount.append(Vector3(mount[0], mount[1], mount[2]))
		_held.append(int(_ids[row["held"]]) if row.has("held") else -1)
		_fall.append(int(row.get("fall", false)))
		_roll.append(int(row.get("roll", false)))
		var out := PackedVector2Array()
		for p: Array in row.get("escape", []):
			out.append(Vector2(p[0], p[1]))
		_local_escape.append(out)
		_escape.append(out.duplicate())
		var clips := []
		var world := []
		for key: String in CLIP_KEYS:
			var local := _compile(row.get(key, []), height_indices)
			clips.append(local)
			world.append(local.duplicate())
		_local_clips.append(clips)
		_clips.append(world)
	_heights.resize(_height_points.size())
	_pos.resize(n)
	_leap_a.resize(n)
	_leap_b.resize(n)
	_leap_up.resize(n)
	_turn.resize(n)
	_pose.resize(n)
	_up.resize(n)
	_lean.resize(n)
	_stand.resize(n)
	_leap_t.resize(n)
	var walk := Models.material().duplicate() as ShaderMaterial
	walk.set_shader_parameter("walk", 0.16)
	_people = _mesh(Props.people(_skit, _remodel) if people > 0 else null, people, walk)
	_things = _mesh(Props.things(spec["things"]), things, Models.material())
	_people_buf.resize(people * 16)
	_things_buf.resize(things * 16)
	for i in n:
		var row: Dictionary = cast[i]
		var person := _is_person[i] == 1
		var style := ScenePeople.role(str(row.get("role", row["id"]))) if person and _remodel else []
		var paint := Color(str(row["paint"])) if row.has("paint") else (style[2] as Color if not style.is_empty() else Color.WHITE)
		var trousers := float(row.get("trousers", -1.0))
		var outfit := ScenePeople.outfit(style, trousers) if not style.is_empty() else float(row.get("trousers", 0.1))
		_outfit.append(outfit)
		_still_outfit.append(Walkers.pose_alpha(outfit, 0))
		var buf := _people_buf if person else _things_buf
		var b := _slot[i] * 16
		buf[b + 12] = paint.r
		buf[b + 13] = paint.g
		buf[b + 14] = paint.b
		buf[b + 15] = 0.0 if _is_person[i] == 1 else float(names.find(cast[i]["thing"]))
		if _is_person[i] == 1:
			_people_buf = buf
		else:
			_things_buf = buf
	if _remodel and not _skit:
		# Here, in the load: a landing asks for them in a driving frame.
		ScenePeople.low(ScenePeople.Pose.LEAP, Basis.IDENTITY)
		ScenePeople.low(ScenePeople.Pose.CATCH, Basis.IDENTITY)
	if spec.has("solid"):
		_solid(spec["solid"])
	visible = false
	if height.is_valid():
		bind(Vector2(spec["at"][0], spec["at"][1]), Vector2(spec["along"][0], spec["along"][1]), height)


## Reuse the meshes and body at a new origin. The explicit roadward axis allows either kerb
## and either direction along it without reflecting the rendered meshes.
func bind(at: Vector2, along: Vector2, height: Callable, across := Vector2.ZERO) -> void:
	sleep()
	_origin = at
	_along = along.normalized()
	_across = across.normalized() if across != Vector2.ZERO else Vector2(-_along.y, _along.x)
	middle = _spot(0.0, 0.0, height)
	var l: Array = spec["look"]
	look = _spot(l[0], l[1], height) + Vector3.UP * float(l[2])
	l = spec.get("far_look", l)
	far_look = _spot(l[0], l[1], height) + Vector3.UP * float(l[2])
	for i in _height_points.size():
		var key := _height_points[i]
		var flat := _flat(key.x, key.y)
		_heights[i] = height.call(flat.x, flat.y)
	var yaw_zero := atan2(-_across.x, -_across.y)
	var yaw_sign := -signf(_across.cross(_along))
	for i in _local_clips.size():
		var escapes := _escape[i]
		for j in escapes.size():
			var p := _local_escape[i][j]
			escapes[j] = _flat(p.x, p.y)
		_escape[i] = escapes
		for c in CLIP_KEYS.size():
			var local: PackedFloat32Array = _local_clips[i][c]
			var world: PackedFloat32Array = _clips[i][c]
			for j in range(0, local.size(), STRIDE):
				var flat := _flat(local[j + 1], local[j + 3])
				world[j + 1] = flat.x
				world[j + 2] = _heights[int(local[j + 2])]
				world[j + 3] = flat.y
				world[j + 4] = yaw_zero + yaw_sign * local[j + 4]
			_clips[i][c] = world
	if _body != null:
		var box: Array = spec["solid"]
		_body.position = _spot(box[0], box[1], height) + Vector3.UP * float(box[3]) * 0.5
		_body.rotation.y = atan2(-_across.x, -_across.y)
	var r := float(spec["radius"]) + (0.0 if _skit else 12.0)
	var bounds := AABB(middle - Vector3(r, 2.0, r), Vector3(r * 2.0, float(spec.get("height", TALL)) + 2.0, r * 2.0))
	_people.multimesh.custom_aabb = bounds
	_things.multimesh.custom_aabb = bounds
	_pos.fill(middle)
	_turn.fill(0.0)
	_pose.fill(0)
	_up.fill(0.0)
	_lean.fill(0.0)
	_leap_a.fill(Vector3.ZERO)
	_leap_b.fill(Vector3.ZERO)
	_leap_up.fill(0.0)
	_reset()


## The scene wakes: everybody at the start of the loop.
func wake() -> void:
	_reset()
	visible = true
	if _body != null:
		_body.collision_layer = 1
	pose(0.0)


func _reset() -> void:
	leaps = 0
	_hop = 0.0
	_walk_phase = 0.0
	face_at = Vector3.INF
	_stand.fill(Stand.CLIP)
	_leap_t.fill(0.0)
	clip = Clip.LOOP
	clock = 0.0
	_from.clear()


func sleep() -> void:
	visible = false
	if _body != null:
		_body.collision_layer = 0


func play(to: Clip) -> void:
	_from = [_pos.duplicate(), _turn.duplicate(), _up.duplicate(), _lean.duplicate()]
	clip = to
	clock = 0.0


## The current clip's length (s).
func length() -> float:
	return float(spec["act"]) if clip == Clip.ACT else (float(spec["loop"]) if clip == Clip.LOOP else AFTER_LOOP)


## Where `member` stands now.
func at(member: String) -> Vector3:
	return _pos[_ids[member]]


## The mouth for a line, following the member's animated lift and size.
func head(member: String) -> Vector3:
	var i: int = _ids[member]
	return _pos[i] + Vector3.UP * (_up[i] + 1.9 * _stretch[i].y * _size[i])


## `member` is drawn now.
func shown(member: String) -> bool:
	return _pose[_ids[member]] != GONE


## The horn: everybody on foot starts.
func hop() -> void:
	_hop = HOP_TIME


## The player's car (its middle, m/s on the ground): whoever is in its way leaps clear. Returns how many.
func dodge(car: Vector3, vel: Vector2, half_w := 0.9) -> int:
	var speed := vel.length()
	var c := Vector2(car.x, car.z)
	var out := 0
	for i in _pos.size():
		if _escape[i].is_empty() or _pose[i] == GONE:
			continue
		var d := Vector2(_pos[i].x, _pos[i].z) - c
		if _stand[i] == Stand.WAIT and d.length() > CAR_GONE and _back_is_clear(i, c):
			_stand[i] = Stand.BACK
		if speed * 3.6 < Walkers.DIVE_KMH or _stand[i] == Stand.LEAP or absf(_pos[i].y - car.y) > Walkers.DIVE_LEVEL:
			continue
		var fwd := vel / speed
		var side := Vector2(-fwd.y, fwd.x)
		var lat := d.dot(side)
		if not Walkers.in_the_way(d.dot(fwd), lat, speed * Walkers.DIVE_LOOK + 2.5, half_w):
			continue
		_leap(i, _landing(i, c, side, lat, half_w + CLEAR))
		out += 1
	leaps += out
	return out


## Whether member `i`'s place in the clip is clear of the car's middle `c`.
func _back_is_clear(i: int, c: Vector2) -> bool:
	var k := _sample(i)
	return Vector2(float(k[0].x), float(k[0].z)).distance_to(c) > CAR_GONE * 0.7


## Where they leap: the listed spot furthest from the car's line, or, when that is still in its way, straight
## out to the side they are on.
func _landing(i: int, c: Vector2, side: Vector2, lat: float, clear: float) -> Vector2:
	var best := Vector2.INF
	var far := -1.0 if _skit else clear
	for p in _escape[i]:
		var l := absf((p - c).dot(side))
		if l >= far:
			far = l
			best = p
	if best != Vector2.INF:
		return best
	return Vector2(_pos[i].x, _pos[i].z) + side * (clear * (1.0 if lat >= 0.0 else -1.0) - lat)


func _leap(i: int, to: Vector2) -> void:
	_stand[i] = Stand.LEAP
	_leap_t[i] = 0.0
	_leap_a[i] = _pos[i]
	_leap_up[i] = _up[i]
	_leap_b[i] = Vector3(to.x, _pos[i].y, to.y)


## Moves everything `dt` s on and draws it.
func pose(dt: float) -> void:
	clock += dt
	_hop = maxf(0.0, _hop - dt)
	_walk_phase += dt * 9.0
	var blend := smoothstep(0.0, 1.0, clock / BLEND) if not _from.is_empty() else 1.0
	for i in _pos.size():
		if _held[i] < 0:
			_step(i, dt, blend)
	for i in _pos.size():
		if _held[i] >= 0:
			_step(i, dt, blend)
	InstanceBuffers.send(_people.multimesh.get_rid(), _people_buf)
	if _things_moved:
		_things_moved = false
		InstanceBuffers.send(_things.multimesh.get_rid(), _things_buf)


func _step(i: int, dt: float, blend: float) -> void:
	var k := _sample(i)
	var to: Vector3 = k[0]
	var turn: float = k[1]
	var pose_now: int = k[2]
	var up: float = k[3]
	var lean: float = k[4]
	if blend < 1.0:
		to = (_from[0][i] as Vector3).lerp(to, blend)
		turn = lerp_angle(_from[1][i], turn, blend)
		up = lerpf(_from[2][i], up, blend)
		lean = lerpf(_from[3][i], lean, blend)
	if _stand[i] != Stand.CLIP:
		_step_away(i, dt, to, turn, pose_now)
		return
	if face_at.is_finite() and _follow.has(i):
		var offset := face_at - to
		turn = lerp_angle(_turn[i], atan2(-offset.x, -offset.z), minf(1.0, 10.0 * dt))
	var h := _held[i]
	if h >= 0 and _mount[i] != Vector3.ZERO:
		turn = _turn[h]
		var offset := Basis(Vector3.UP, turn) * _mount[i]
		to = _pos[h] + Vector3(offset.x, 0.0, offset.z)
		up = _up[h] + offset.y
		if _pose[h] == GONE:
			pose_now = GONE
	elif h >= 0 and clip != Clip.ACT and _stand[h] != Stand.CLIP:
		# In the hand of somebody who leapt: it goes with them.
		to = _pos[h]
		up = _up[h]
	if _hop > 0.0 and not _escape[i].is_empty():
		up += HOP * sin(PI * (1.0 - _hop / HOP_TIME))
	_put(i, to, turn, pose_now, up, lean)


## Leaping, waiting for the car to go, walking back to `home`.
func _step_away(i: int, dt: float, home: Vector3, home_turn: float, home_pose: int) -> void:
	if _stand[i] == Stand.LEAP:
		_leap_t[i] += dt
		var e := _leap_t[i]
		var u := clampf(e / Walkers.DIVE_T, 0.0, 1.0)
		var way := _leap_b[i] - _leap_a[i]
		var turn := atan2(-way.x, -way.z) if way.length_squared() > 0.01 else _turn[i]
		var spot := _leap_a[i].lerp(_leap_b[i], 1.0 - (1.0 - u) * (1.0 - u))
		if _skit:
			# The tight strip has space for an upright hop along the kerb.
			var along := _along if Vector2(way.x, way.z).dot(_along) >= 0.0 else -_along
			_put(i, spot, atan2(-along.x, -along.y), 0,
					_leap_up[i] * (1.0 - u) + 0.32 * sin(PI * u), 0.0)
			if u >= 1.0:
				_stand[i] = Stand.WAIT
			return
		var kind := Walkers.DiveKind.ATHLETIC if _is_person[i] == 1 else Walkers.DiveKind.UNIMPRESSED
		var sample := Walkers.dive_sample(e, kind)
		var x := Walkers.dive_place(sample, turn, _remodel)
		var shape: int = {Walkers.POSE_LEAP: Props.POSES["leap"], Walkers.POSE_CATCH: Props.POSES["down"]}.get(int(sample[0]), 0)
		_pos[i] = spot
		_turn[i] = turn
		_pose[i] = shape
		_up[i] = x.origin.y
		_lean[i] = 0.0
		_write(i, Transform3D(x.basis, x.origin + spot), shape, false)
		if e >= Walkers.DIVE_ALL:
			_stand[i] = Stand.WAIT
		return
	if _stand[i] == Stand.WAIT:
		var face := middle - _pos[i]
		_put(i, _pos[i], lerp_angle(_turn[i], atan2(-face.x, -face.z), minf(1.0, dt * 6.0)), Props.POSES["up"] if not _skit and _leap_t[i] < Walkers.DIVE_ALL + 1.4 else 0, 0.0, 0.0)
		_leap_t[i] += dt
		return
	var left := Vector3(home.x - _pos[i].x, 0.0, home.z - _pos[i].z)
	var step := WALK_BACK * dt
	if left.length() <= step:
		_stand[i] = Stand.CLIP
		_put(i, home, home_turn, home_pose, 0.0, 0.0)
		return
	var on := _pos[i] + left.normalized() * step
	on.y = lerpf(_pos[i].y, home.y, step / left.length())
	_put(i, on, atan2(-left.x, -left.z), 0, 0.05 * absf(sin(_walk_phase)), 0.0, true)


func _put(i: int, to: Vector3, turn: float, pose_now: int, up: float, lean: float, walking := false) -> void:
	# A clip's "walk" swings the legs on the move. A skit's "run" can also run in place.
	if pose_now == RUN:
		pose_now = 0
		walking = true
	var moved := Vector2(to.x - _pos[i].x, to.z - _pos[i].z).length_squared()
	walking = walking or (pose_now == 0 and up == 0.0 and moved > 0.0001)
	_pos[i] = to
	_turn[i] = turn
	_pose[i] = pose_now
	_up[i] = up
	_lean[i] = lean
	var bas := Basis(Vector3.UP, turn) * Basis(Vector3.BACK if _roll[i] else Vector3.RIGHT, lean)
	if pose_now == GONE:
		bas = Basis.from_scale(Vector3.ZERO)
	var foot := to + Vector3.UP * up
	if not _skit and (pose_now == Props.POSES["leap"] or pose_now == Props.POSES["down"]):
		foot.y += maxf(0.0, ScenePeople.low(ScenePeople.POSES[ScenePeople.Family.PLACE][pose_now], bas) if _remodel else Walkers.pose_low(pose_now, bas))
	_write(i, Transform3D(bas * Basis.from_scale(_stretch[i] * _size[i]), foot), pose_now, walking)


func _write(i: int, x: Transform3D, shape: int, walking: bool) -> void:
	var b := _slot[i] * 16
	var person := _is_person[i] == 1
	var buf := _people_buf if person else _things_buf
	for r in 3:
		buf[b + r * 4] = x.basis.x[r]
		buf[b + r * 4 + 1] = x.basis.y[r]
		buf[b + r * 4 + 2] = x.basis.z[r]
		buf[b + r * 4 + 3] = x.origin[r]
	if not person:
		_things_moved = true
	else:
		buf[b + 15] = _outfit[i] if walking else _still_outfit[i] + (shape if shape != GONE else 0)


## Member `i`'s place in the current clip: [position, turn, pose, up, lean].
func _sample(i: int) -> Array:
	var keys: PackedFloat32Array = _clips[i][clip]
	var period := length()
	if keys.is_empty():
		keys = _clips[i][Clip.LOOP]
		period = float(spec["loop"])
	return sample(keys, clock, period, not clip in ONCE or keys == _clips[i][Clip.LOOP], _fall[i] == 1 and clip in ONCE)


## A clip's keys at `t`: held before the first and after the last, or round and round.
static func sample(keys: PackedFloat32Array, t: float, period: float, round_and_round: bool, linear := false) -> Array:
	var n := keys.size() / STRIDE
	if round_and_round and period > 0.0:
		t = fposmod(t, period)
	var a := 0
	while a + 1 < n and keys[(a + 1) * STRIDE] <= t:
		a += 1
	var b := a + 1
	var t1 := 0.0
	if b < n:
		t1 = keys[b * STRIDE]
	elif round_and_round:
		b = 0
		t1 = period + keys[0]
	else:
		b = a
	var t0 := keys[a * STRIDE]
	var u := clampf((t - t0) / (t1 - t0), 0.0, 1.0) if t1 > t0 else 0.0
	if not linear:
		u = u * u * (3.0 - 2.0 * u)
	var p := a * STRIDE
	var q := b * STRIDE
	return [Vector3(lerpf(keys[p + 1], keys[q + 1], u), lerpf(keys[p + 2], keys[q + 2], u), lerpf(keys[p + 3], keys[q + 3], u)),
			lerp_angle(keys[p + 4], keys[q + 4], u), int(keys[p + 5]), lerpf(keys[p + 6], keys[q + 6], u), lerpf(keys[p + 7], keys[q + 7], u)]


## A fixed cast uses the place family if all its people use the poses it can draw.
static func _fits_people(cast: Array) -> bool:
	for row: Dictionary in cast:
		if row.has("thing"):
			continue
		for clip_name: String in CLIP_KEYS:
			for key: Array in row.get(clip_name, []):
				if key.size() > 4 and key[4] not in ["", "gone"] and not Props.POSES.has(key[4]):
					return false
	return true


## Local metre keys, with numeric poses and radians, kept for every later bind.
func _compile(rows: Array, height_indices: Dictionary) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var poses := Props.SKIT_POSES if _skit else Props.POSES
	for r: Array in rows:
		var word: String = r[4] if r.size() > 4 else ""
		if word != "" and word != "gone" and not poses.has(word):
			push_error("scene %s: no pose called %s" % [spec["id"], word])
		var at := Vector2(r[1], r[2])
		if not height_indices.has(at):
			height_indices[at] = _height_points.size()
			_height_points.append(at)
		out.append_array([float(r[0]), at.x, float(height_indices[at]), at.y, deg_to_rad(float(r[3])),
				float(GONE if word == "gone" else int(poses.get(word, 0))), float(r[5]) if r.size() > 5 else 0.0,
				deg_to_rad(float(r[6])) if r.size() > 6 else 0.0])
	return out


func _flat(a: float, c: float) -> Vector2:
	return _origin + _along * a + _across * c


func _spot(a: float, c: float, height: Callable) -> Vector3:
	var p := _flat(a, c)
	return Vector3(p.x, float(height.call(p.x, p.y)), p.y)


func _mesh(mesh: ArrayMesh, count: int, material: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = count
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# Their shadows follow the quality level with the lamps' and signs' (main.gd _apply_extras).
	mmi.add_to_group(MapBuilder.SMALL_CASTERS)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if Tiers.small_shadows() \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


func _solid(s: Array) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(s[2], s[3], s[4])
	var shape := CollisionShape3D.new()
	shape.shape = box
	_body = StaticBody3D.new()
	if _skit:
		_body.set_meta(&"solid", &"prop")
	_body.collision_layer = 0
	_body.collision_mask = 0
	_body.add_child(shape)
	add_child(_body)
