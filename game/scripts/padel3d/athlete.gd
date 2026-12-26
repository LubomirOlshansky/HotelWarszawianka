## One athlete on court: turns what the simulation says (place, speed, the coming contact, the hit)
## into a body. Feet are planted on the court and step, never slide; the torso and hands follow
## motion.gd; the arm is solved so the racket face is on the ball at the contact tick.
## The bodies are blocks (cube_cast.gd), so the recorded moves are played up for them (F 2026-12-25): a
## bouncy run, a lean into it, a big wind-up, a head that squashes and lags behind, and a face.
## Pictures only: nothing here reaches back into the rules.
extends Node3D

const Motion := preload("res://scripts/padel3d/motion.gd")
const Cast := preload("res://scripts/padel3d/cast.gd")
const CubeCast := preload("res://scripts/padel3d/cube_cast.gd")
const Art := preload("res://scripts/threaded_art.gd")
const SHADER := preload("res://shaders/padel3d_athlete.gdshader")
const TICKS := 120.0
## Where the ball sits on the racket face, from the hand: forehand face and backhand face.
const FACE := {1: Vector3(-0.0625, -0.077, -0.259), -1: Vector3(0.0385, -0.077, -0.259)}
const THIGH := 0.455
const SHIN := 0.45
const UPPER_ARM := 0.318
const FOREARM := 0.263
const ANKLE := 0.095
## A foot's way through a step, from the recordings: progress along the ground, and height.
const PATH := [0.0, 0.02, 0.07, 0.17, 0.31, 0.46, 0.62, 0.79, 0.94, 1.0, 1.0]
const RISE := [0.0, 0.31, 0.58, 0.76, 0.85, 0.87, 0.84, 0.73, 0.53, 0.27, 0.0]
const TILT := [0.0, -0.5, -0.82, -1.0, -0.74, -0.28, 0.03, 0.1, 0.0]
const STEP_TICKS := 27.0
const SPLIT_TICKS := 21.0
const HOME := 0.31
const HOME_TURN := 0.23
## Reactions, in body space (metres, facing -z): how far the back bends forward, how much the hips
## sink, then for the racket hand and the free hand its place, where the fingers point and its elbow.
## `beat` is a small movement up and down that keeps it alive, `leap` a jump, `down` drops the eyes. A dance
## goes to a second pose `to` and back every `time` ticks; `sway` moves the hips aside, `twist` turns the
## chest; `spin` is a full turn every so many ticks, `fall` drops the whole body on its back.
const EMOTES := {
	&"fist": {"bend": 0.10, "sink": 0.04, "beat": 0.05, "leap": 0.0, "down": false,
		"racket": [Vector3(0.36, 0.86, -0.10), Vector3(0.15, -0.8, -0.6), Vector3(0.50, 1.10, 0.10)],
		"free": [Vector3(-0.27, 1.34, -0.34), Vector3(0.1, 1.0, -0.15), Vector3(-0.46, 1.05, -0.10)]},
	&"jump": {"bend": -0.06, "sink": 0.0, "beat": 0.03, "leap": 0.24, "down": false,
		"racket": [Vector3(0.38, 1.92, -0.12), Vector3(0.15, 1.0, -0.1), Vector3(0.56, 1.58, 0.0)],
		"free": [Vector3(-0.38, 1.92, -0.12), Vector3(-0.15, 1.0, -0.1), Vector3(-0.56, 1.58, 0.0)]},
	&"head_hands": {"bend": 0.24, "sink": 0.04, "beat": 0.0, "leap": 0.0, "down": true,
		"racket": [Vector3(0.34, 0.84, -0.22), Vector3(0.1, -0.9, -0.4), Vector3(0.46, 1.08, 0.02)],
		"free": [Vector3(-0.08, 1.63, -0.30), Vector3(0.5, 0.85, 0.1), Vector3(-0.40, 1.34, -0.24)]},
	&"sulk": {"bend": 0.34, "sink": 0.05, "beat": 0.0, "leap": 0.0, "down": true,
		"racket": [Vector3(0.30, 0.78, -0.24), Vector3(0.0, -1.0, -0.1), Vector3(0.38, 1.06, -0.04)],
		"free": [Vector3(-0.30, 0.78, -0.24), Vector3(0.0, -1.0, -0.1), Vector3(-0.38, 1.06, -0.04)]},
	&"knees": {"bend": 0.72, "sink": 0.12, "beat": 0.02, "leap": 0.0, "down": true,
		"racket": [Vector3(0.24, 0.64, -0.36), Vector3(0.1, -0.7, -0.7), Vector3(0.42, 0.92, -0.20)],
		"free": [Vector3(-0.24, 0.64, -0.36), Vector3(0.1, -0.8, -0.5), Vector3(-0.42, 0.92, -0.20)]},
	&"racket": {"bend": 0.08, "sink": 0.0, "beat": 0.02, "leap": 0.0, "down": true,
		"racket": [Vector3(0.13, 1.12, -0.40), Vector3(-0.35, 1.0, -0.1), Vector3(0.42, 1.02, -0.06)],
		"free": [Vector3(-0.14, 1.34, -0.42), Vector3(0.6, 0.6, -0.4), Vector3(-0.42, 1.10, -0.08)]},
	&"dab": {"bend": 0.22, "sink": 0.06, "beat": 0.0, "leap": 0.0, "down": true, "time": 26.0, "twist": 0.35, "sway": 0.05,
		"racket": [Vector3(0.70, 1.80, -0.02), Vector3(0.75, 0.66, 0.0), Vector3(0.50, 1.58, 0.05)],
		"free": [Vector3(0.16, 1.68, -0.36), Vector3(0.85, 0.45, -0.1), Vector3(-0.30, 1.50, -0.42)],
		"to": {"bend": 0.02, "sink": 0.0, "twist": -0.2, "sway": -0.05,
			"racket": [Vector3(0.46, 1.10, -0.26), Vector3(0.2, 0.9, -0.4), Vector3(0.50, 1.00, 0.05)],
			"free": [Vector3(-0.44, 1.12, -0.26), Vector3(-0.2, 0.9, -0.4), Vector3(-0.50, 1.00, 0.05)]}},
	&"floss": {"bend": 0.06, "sink": 0.05, "beat": 0.0, "leap": 0.0, "down": false, "time": 13.0, "twist": 0.22, "sway": -0.12,
		"racket": [Vector3(0.62, 0.90, 0.10), Vector3(0.3, -0.95, 0.0), Vector3(0.46, 1.14, 0.12)],
		"free": [Vector3(0.20, 0.90, -0.36), Vector3(0.5, -0.85, -0.1), Vector3(-0.16, 1.10, -0.32)],
		"to": {"bend": 0.06, "sink": 0.05, "twist": -0.22, "sway": 0.12,
			"racket": [Vector3(-0.20, 0.90, -0.36), Vector3(-0.5, -0.85, -0.1), Vector3(0.16, 1.10, -0.32)],
			"free": [Vector3(-0.62, 0.90, 0.10), Vector3(-0.3, -0.95, 0.0), Vector3(-0.46, 1.14, 0.12)]}},
	&"muscles": {"bend": -0.08, "sink": 0.02, "beat": 0.02, "leap": 0.0, "down": false, "time": 34.0, "twist": 0.18, "sway": 0.0,
		"racket": [Vector3(0.44, 1.74, -0.06), Vector3(-0.3, 0.95, 0.0), Vector3(0.62, 1.42, 0.0)],
		"free": [Vector3(-0.44, 1.74, -0.06), Vector3(0.3, 0.95, 0.0), Vector3(-0.62, 1.42, 0.0)],
		"to": {"bend": 0.26, "sink": 0.08, "twist": -0.18, "sway": 0.0,
			"racket": [Vector3(0.14, 1.02, -0.36), Vector3(-0.8, -0.5, -0.1), Vector3(0.56, 1.18, -0.02)],
			"free": [Vector3(-0.14, 1.02, -0.36), Vector3(0.8, -0.5, -0.1), Vector3(-0.56, 1.18, -0.02)]}},
	&"belly": {"bend": -0.24, "sink": 0.03, "beat": 0.0, "leap": 0.0, "down": false, "time": 14.0, "twist": 0.08, "sway": 0.03,
		"racket": [Vector3(0.40, 1.16, -0.34), Vector3(-0.3, -0.7, -0.4), Vector3(0.54, 1.18, 0.02)],
		"free": [Vector3(-0.17, 1.06, -0.30), Vector3(0.8, -0.3, -0.2), Vector3(-0.50, 1.16, 0.0)],
		"to": {"bend": -0.24, "sink": 0.03, "twist": -0.08, "sway": -0.03,
			"racket": [Vector3(0.40, 1.02, -0.34), Vector3(-0.3, -0.7, -0.4), Vector3(0.54, 1.14, 0.02)],
			"free": [Vector3(-0.36, 1.10, -0.44), Vector3(0.8, -0.3, -0.2), Vector3(-0.54, 1.18, -0.06)]}},
	&"spin": {"bend": -0.05, "sink": 0.0, "beat": 0.0, "leap": 0.22, "down": false, "spin": 52.0,
		"racket": [Vector3(0.44, 1.86, -0.05), Vector3(0.3, 1.0, 0.0), Vector3(0.58, 1.54, 0.0)],
		"free": [Vector3(-0.44, 1.86, -0.05), Vector3(-0.3, 1.0, 0.0), Vector3(-0.58, 1.54, 0.0)]},
	&"shrug": {"bend": 0.05, "sink": 0.02, "beat": 0.0, "leap": 0.0, "down": false, "time": 30.0, "twist": 0.0, "sway": 0.0,
		"racket": [Vector3(0.50, 1.18, -0.24), Vector3(0.8, 0.3, -0.4), Vector3(0.36, 0.98, 0.05)],
		"free": [Vector3(-0.50, 1.18, -0.24), Vector3(-0.8, 0.3, -0.4), Vector3(-0.36, 0.98, 0.05)],
		"to": {"bend": 0.12, "sink": 0.05, "twist": 0.0, "sway": 0.0,
			"racket": [Vector3(0.38, 0.92, -0.20), Vector3(0.4, -0.6, -0.5), Vector3(0.42, 1.08, 0.08)],
			"free": [Vector3(-0.38, 0.92, -0.20), Vector3(-0.4, -0.6, -0.5), Vector3(-0.42, 1.08, 0.08)]}},
	&"tantrum": {"bend": -0.04, "sink": 0.0, "beat": 0.0, "leap": 0.0, "down": true, "time": 15.0, "twist": 0.0, "sway": 0.0,
		"racket": [Vector3(0.36, 1.66, -0.26), Vector3(0.0, 1.0, -0.2), Vector3(0.50, 1.40, -0.02)],
		"free": [Vector3(-0.36, 1.66, -0.26), Vector3(0.0, 1.0, -0.2), Vector3(-0.50, 1.40, -0.02)],
		"to": {"bend": 0.42, "sink": 0.12, "twist": 0.0, "sway": 0.0,
			"racket": [Vector3(0.30, 0.86, -0.50), Vector3(0.0, -0.8, -0.6), Vector3(0.44, 1.10, -0.10)],
			"free": [Vector3(-0.30, 0.86, -0.50), Vector3(0.0, -0.8, -0.6), Vector3(-0.44, 1.10, -0.10)]}},
	&"cry": {"bend": 0.26, "sink": 0.05, "beat": 0.03, "leap": 0.0, "down": true,
		"racket": [Vector3(0.30, 0.84, -0.24), Vector3(0.0, -1.0, -0.2), Vector3(0.40, 1.08, 0.0)],
		"free": [Vector3(-0.05, 1.56, -0.42), Vector3(0.7, 0.6, 0.1), Vector3(-0.42, 1.28, -0.28)]},
	&"faint": {"bend": -0.02, "sink": 0.0, "beat": 0.0, "leap": 0.0, "down": false, "fall": true,
		"racket": [Vector3(0.66, 1.34, 0.02), Vector3(1.0, 0.2, 0.0), Vector3(0.44, 1.30, 0.10)],
		"free": [Vector3(-0.66, 1.34, 0.02), Vector3(-1.0, 0.2, 0.0), Vector3(-0.44, 1.30, 0.10)]},
}
## How far the shorts and the skirt go with the thigh: less, and a wide stance pokes through the hem.
const CLOTH := 0.78
const EMOTE_TICKS := 20.0
## Taking a point well: a smile or a shout; the other reactions are sad.
const HAPPY: Array[StringName] = [&"fist", &"jump", &"dab", &"floss", &"muscles", &"belly", &"spin"]
## The fall on the back: how long it takes, and how thick the body is that then lies there (m).
const FALL_TICKS := 34.0
const LYING := 0.17


class Foot:
	## 1 right, -1 left.
	var out: int
	var at := Vector3.ZERO
	var turn := 0.0
	var tilt := 0.0
	var from := Vector3.ZERO
	var from_turn := 0.0
	## Ticks into the step, or -1 while planted.
	var step := -1.0
	## Ticks since it came down.
	var down := 99.0
	var length := STEP_TICKS
	var hop := false


var size := 1.0
var motion: Motion
var place := Vector3.ZERO
var side := 1
var speed := Vector2.ZERO
var ball := Vector3(0, 1, 0)

var _bones: Skeleton3D
var _id: Dictionary[StringName, int] = {}
var _rest: Dictionary[StringName, Vector3] = {}
var _feet: Array[Foot] = [Foot.new(), Foot.new()]
var _last_foot := 0
var _stance := PackedFloat32Array()
var _was_speed := Vector2.ZERO
## The speed the body shows: the rules may stop a player dead when a point ends.
var _eased := Vector2.ZERO
var _push := Vector2.ZERO
var _features := PackedFloat32Array()
var _pose := PackedFloat32Array()
var _stroke := PackedFloat32Array()
var _at_hit := PackedFloat32Array()
var _other := PackedFloat32Array()
var _held := PackedFloat32Array()
var _fade := 0.0
## The point is won: the free arm goes up (match3d.gd sets it, the pose eases in and out).
var cheer := false
var _cheer := 0.0
## What the player shows between points (EMOTES), or nothing. match3d.gd sets it; it eases in and out.
var emote: StringName = &""
var _showing: StringName = &""
var _shown := 0.0
var _emote_ticks := 0.0
var _key: StringName = &""
var _hand := 1
## The swing this one took over from, when it was on the same side: both run on while they blend.
var _before: StringName = &""
var _swap := 0.0
## Ticks from contact (negative before it) and how much of the stroke shows.
var _ticks := 999.0
var _when := 0.0
var _weight := 0.0
var _struck := false
var _aimed := false
## The contact in body space, and after the hit where it was in the world.
var _contact := Vector3.ZERO
var _contact_world := Vector3.ZERO
var _head := Vector2.ZERO
var _placed := false
## How far both feet are off the court to reach a high ball, in the model's size.
var hop := 0.0
## A jump for joy: it lifts the whole body.
var _leap := 0.0
## A turn on the spot (radians) and the fall on the back (0 stands, 1 lies).
var _spin := 0.0
var _fallen := 0.0
## Something to jump away from is near (match3d.gd): the mouth is open.
var scared := false
## The head as jelly: how flat it is pressed and how far it hangs behind to one side, each on a spring.
var _flat := 0.0
var _flat_speed := 0.0
var _lag := 0.0
var _lag_speed := 0.0
## The clock of the small bounce of someone waiting, and of the eyelids (ticks).
var _life := 0.0
var _blink := 200.0
var _mat: ShaderMaterial
var _face := Vector3i.ZERO


func setup(key: String, moves: Motion) -> void:
	motion = moves
	# Held by threaded_art.gd since the door loaded it on a worker thread (the 4.7.2 deadlock); a check that
	# builds an athlete alone loads it here.
	var scene := (Art.take("res://art/padel3d/athletes/%s.glb" % Cast.model(key)) as PackedScene).instantiate() as Node3D
	add_child(scene)
	_bones = scene.find_children("*", "Skeleton3D", true, false)[0]
	var above := _bones.get_parent() as Node3D
	while above != self:
		# The mesh and its rest pose are already in metres: the node's scale only tells the size.
		size *= above.scale.x
		above.scale = Vector3.ONE
		above = above.get_parent() as Node3D
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		m.material_override = _mat
		CubeCast.wear(key, m)
		# The bones move far from the rest pose the box was measured in.
		m.custom_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 4, 4))
	for i in _bones.get_bone_count():
		_id[StringName(_bones.get_bone_name(i))] = i
		_rest[StringName(_bones.get_bone_name(i))] = _bones.get_bone_global_rest(i).origin / size
	_life = float(hash(key) % 400)
	_feet[0].out = 1
	_feet[1].out = -1
	_features.resize(Motion.FEATURES)
	for a: PackedFloat32Array in [_pose, _stroke, _at_hit, _other, _held]:
		a.resize(Motion.SIZE)


## Stand here at once: a new point, or a change of ends.
func put(at: Vector3, facing: int) -> void:
	place = at
	side = facing
	speed = Vector2.ZERO
	_was_speed = speed
	_eased = speed
	_push = Vector2.ZERO
	_key = &""
	_before = &""
	_weight = 0.0
	_fade = 0.0
	# The last point is over: its stroke and its raised arm must not hold back the new one's first swing.
	cheer = false
	_cheer = 0.0
	emote = &""
	_showing = &""
	_shown = 0.0
	_struck = false
	_aimed = false
	_ticks = 999.0
	_spin = 0.0
	_fallen = 0.0
	_flat = 0.0
	_flat_speed = 0.0
	_lag = 0.0
	_lag_speed = 0.0
	for f in _feet:
		f.step = -1.0
		f.at = _home(f, 0.0)
		f.turn = -HOME_TURN * f.out
		f.tilt = 0.0
	_placed = true
	_shape(0.0)


## An opponent has just hit: both feet hop, so the first step can go either way.
func split() -> void:
	for f in _feet:
		if f.step < 0.0:
			_lift(f, SPLIT_TICKS, true)


## The ball will be met at tick `when`, at `reach` from the feet (right, up, forward).
func aim(kind: StringName, when: float, reach: Vector3) -> void:
	if _struck and _ticks < 26.0:
		return
	var hand := 1 if reach.x >= 0.0 else -1
	var key := motion.find(kind, hand)
	var to := Vector3(reach.x, reach.y, -reach.z) / size
	# The same swing for another ball is a new swing.
	var again := absf(when - _when) > 4.0 or _contact.distance_to(to) > 0.25
	if key != _key or _struck or again:
		_change(key, hand, again)
	_contact = to if not _aimed else _contact.lerp(to, 0.25)
	_aimed = true
	_when = when


## Nothing to prepare for any more.
func rest() -> void:
	_aimed = false


## The racket met the ball at tick `when`, at `point` in the world.
func strike(kind: StringName, when: float, point: Vector3) -> void:
	var local := _body(point)
	var hand := 1 if local.x >= 0.0 else -1
	var key := motion.find(kind, hand)
	if key != _key or _struck:
		_change(key, hand)
	_contact = local
	_contact_world = point
	_struck = true
	_aimed = false
	_when = when
	_ticks = 0.0
	_weight = 1.0
	_flat_speed += 0.028


func _change(key: StringName, hand: int, retimed := false) -> void:
	if _key != &"" and hand == _hand and not _struck and not retimed:
		_before = _key
		_swap = 1.0
	else:
		_held = _pose.duplicate()
		_fade = 1.0
		_before = &""
	_key = key
	_hand = hand
	_struck = false
	_aimed = false


## World to body space: feet at the origin, facing -z, in the model's size.
func _body(point: Vector3) -> Vector3:
	var d := (point - place) / size
	return Vector3(d.x * side, d.y, d.z * side)


func _world(local: Vector3) -> Vector3:
	return place + Vector3(local.x * side, local.y, local.z * side) * size


## Where a foot (0 right, 1 left) is now.
func foot(k: int) -> Vector3:
	return _feet[k].at + Vector3(0.0, hop * size, 0.0)


## Stands at ease: before a match and on the title, weight going slowly from foot to foot.
func lounge(seconds: float) -> void:
	_stand()
	for i in Motion.SIZE:
		_pose[i] = motion.waiting[i]
	var sway := 0.045 * sin(seconds * 1.1)
	_pose[1] -= 0.018 * (1.0 - cos(seconds * 4.4))
	_pose[0] += sway
	_pose[12] += sway * 0.5
	_feet[0].at = _world(Vector3(0.183, 0.0, 0.219))
	_feet[1].at = _world(Vector3(-0.183, 0.0, -0.219))
	_feet[0].turn = deg_to_rad(-32.0)
	_feet[1].turn = deg_to_rad(-6.0)
	_lag = 0.09 * sin(seconds * 1.1 - 0.7)
	_flat = 0.03 * sin(seconds * 4.4 - 0.6)
	_show_face(CubeCast.EYES_SHUT if fmod(seconds, 3.1) > 2.98 else CubeCast.EYES_OPEN, CubeCast.MOUTH_SMILE, CubeCast.BROWS_CALM)
	_skeleton(0.0)


## Draw the moment `now`, in ticks of the match (a frame usually falls between two).
func move(dt: float, now: float) -> void:
	if not _placed:
		put(place, side)
	var ticks := dt * TICKS
	if dt > 0.0:
		_eased = _eased.move_toward(speed, 0.3 * ticks)
		_push = _push.lerp(((_eased - _was_speed) / dt).limit_length(32.0), minf(1.0, ticks / 8.0))
		_was_speed = _eased
	_ticks = now - _when
	if _struck:
		_contact = _body(_contact_world)
		if _ticks > 60.0:
			_struck = false
			_key = &""
	_walk(ticks)
	_shape(ticks)
	_stand()
	_wobble(ticks)
	_look_alive(ticks)
	_skeleton(ticks)


## The whole body on its place: turned to the net, and spinning or lying down if it takes the point that way.
func _stand() -> void:
	var turn := Basis(Vector3.UP, (0.0 if side > 0 else PI) + _spin)
	position = place + Vector3(0.0, LYING * size * _fallen, 0.0)
	basis = turn * Basis(Vector3.RIGHT, PI * 0.5 * _fallen) if _fallen > 0.0 else turn


## The head's two springs. A hit and a landing press it flat, a start and a stop leave it behind.
func _wobble(ticks: float) -> void:
	var left := minf(ticks, 12.0)
	var hang := clampf(-_push.x * side * 0.011, -0.3, 0.3)
	while left > 0.0:
		var h := minf(left, 2.0)
		_flat_speed += (-_flat * 0.05 - _flat_speed * 0.13) * h
		_flat = clampf(_flat + _flat_speed * h, -0.22, 0.26)
		_lag_speed += ((hang - _lag) * 0.03 - _lag_speed * 0.14) * h
		_lag += _lag_speed * h
		left -= h


## The face: shut eyes now and then, a cross brow over a stroke, an open mouth at the hit, and the point's
## joy or grief.
func _look_alive(ticks: float) -> void:
	_blink -= ticks
	if _blink < -14.0:
		# Everyone has an own rhythm, from where the clock of the bounce is.
		_blink = 190.0 + fmod(_life * 7.3, 260.0)
	var lids := CubeCast.EYES_SHUT if _blink < 0.0 else CubeCast.EYES_OPEN
	var lips := CubeCast.MOUTH_FLAT
	var brow := CubeCast.BROWS_CALM
	if scared:
		lids = CubeCast.EYES_OPEN
		lips = CubeCast.MOUTH_SHOUT
		brow = CubeCast.BROWS_SAD
	elif _shown > 0.3:
		if _showing in HAPPY:
			lips = CubeCast.MOUTH_SHOUT if fmod(_emote_ticks, 70.0) < 44.0 else CubeCast.MOUTH_SMILE
		else:
			lips = CubeCast.MOUTH_SHOUT if _showing == &"tantrum" or _showing == &"cry" else CubeCast.MOUTH_SAD
			brow = CubeCast.BROWS_CROSS if _showing == &"tantrum" else CubeCast.BROWS_SAD
			if _showing == &"faint" or _showing == &"cry":
				lids = CubeCast.EYES_SHUT
	elif _cheer > 0.3:
		lips = CubeCast.MOUTH_SMILE
	elif _key != &"" and _weight > 0.35 and _ticks < 34.0:
		brow = CubeCast.BROWS_CROSS
		if _ticks > -9.0:
			lips = CubeCast.MOUTH_SHOUT
	_show_face(lids, lips, brow)


func _show_face(lids: int, lips: int, brow: int) -> void:
	var want := Vector3i(lids, lips, brow)
	if want == _face or _mat == null:
		return
	_face = want
	_mat.set_shader_parameter("eyes", lids)
	_mat.set_shader_parameter("mouth", lips)
	_mat.set_shader_parameter("brows", brow)


# Feet ---------------------------------------------------------------------------------------------

## Where a foot wants to stand, `ahead` ticks from now.
func _home(f: Foot, ahead: float) -> Vector3:
	# Running brings the feet under the body, and running sideways crosses them.
	var pace := speed.length()
	var across := absf(speed.x) / maxf(pace, 0.1)
	var width := lerpf(HOME, lerpf(0.19, 0.02, across * across), smoothstep(2.0, 4.8, pace))
	var stand := Vector3(width * f.out, 0.0, 0.0)
	if _key != &"" and _weight > 0.0:
		var k := 0 if f.out > 0 else 2
		stand = stand.lerp(Vector3(_stance[k], 0.0, _stance[k + 1]), _weight)
	var drift := Vector3(speed.x, 0.0, speed.y) * (ahead / TICKS + 0.065)
	var at := _world(stand) + drift
	at.y = 0.0
	return at


func _home_turn(f: Foot) -> float:
	var turn := -HOME_TURN * f.out
	if _key != &"" and _weight > 0.0:
		turn = lerp_angle(turn, _stance[4 if f.out > 0 else 5], _weight)
	return turn


func _lift(f: Foot, length: float, hop := false) -> void:
	f.from = f.at
	f.from.y = 0.0
	f.from_turn = f.turn
	f.step = 0.0
	f.length = length
	f.hop = hop


## The stance the feet step into. It slides over when the stroke changes, so a foot in the air does
## not jump to the other side's stance.
func _settle(ticks: float) -> void:
	if _key == &"":
		return
	var want: PackedFloat32Array = motion.swing(_key).stance
	if _stance.is_empty() or _weight <= 0.0:
		_stance = want.duplicate()
		return
	for i in _stance.size():
		_stance[i] = move_toward(_stance[i], want[i], 0.035 * ticks)


func _walk(ticks: float) -> void:
	_settle(ticks)
	var pace := speed.length()
	for n in 2:
		var f := _feet[n]
		if f.step < 0.0:
			f.down += ticks
			continue
		f.step += ticks
		var u := minf(f.step / f.length, 1.0)
		var goal := _home(f, f.length - f.step)
		var reach := Vector2(goal.x - f.from.x, goal.z - f.from.z).length() / size
		f.at = f.from.lerp(goal, _curve(PATH, u))
		f.at.y = _curve(RISE, u) * (0.075 if f.hop else 0.055 + 0.115 * minf(reach, 1.9)) * size
		f.turn = lerp_angle(f.from_turn, _home_turn(f), _curve(PATH, u))
		f.tilt = _curve(TILT, u) * (0.05 if f.hop else clampf(reach * 0.35, 0.05, 0.45))
		if u >= 1.0:
			f.step = -1.0
			f.down = 0.0
			f.at.y = 0.0
			f.tilt = 0.0
			_last_foot = n
			# Every landing shakes the head a little, a hop of both feet more.
			_flat_speed += 0.014 if f.hop else 0.006 * minf(pace / 4.0, 1.0)
	# On the move the second foot leaves well before the first is down; standing, it waits.
	var gap := lerpf(13.0, 16.0, clampf((pace - 1.0) / 3.0, 0.0, 1.0)) if pace > 0.3 else 99.0
	var stay := lerpf(8.0, 10.0, clampf((pace - 1.0) / 3.0, 0.0, 1.0))
	var order: Array[int] = [1 - _last_foot, _last_foot]
	for n in order:
		var f := _feet[n]
		var other := _feet[1 - n]
		if f.step >= 0.0:
			continue
		var left := Vector2(f.at.x - place.x, f.at.z - place.z).length() / size
		if left < 0.75 and (f.down < stay or (other.step >= 0.0 and other.step < gap)):
			continue
		var goal := _home(f, STEP_TICKS if pace > 0.3 else 0.0)
		var off := Vector2(goal.x - f.at.x, goal.z - f.at.z).length() / size
		if off > 0.13:
			_lift(f, STEP_TICKS if off > 0.3 else SPLIT_TICKS)
			break


static func _curve(table: Array, u: float) -> float:
	var at := clampf(u, 0.0, 1.0) * (table.size() - 1)
	var i := mini(int(at), table.size() - 2)
	return lerpf(table[i], table[i + 1], at - i)


# Torso and hands ----------------------------------------------------------------------------------

func _shape(ticks: float) -> void:
	var a := _body(_feet[0].at)
	var b := _body(_feet[1].at)
	var v := _eased * side
	var p := _push * side
	var f := _features
	f[0] = 1.0
	f[1] = v.x
	f[2] = v.y
	f[3] = v.length()
	f[4] = a.x - b.x
	f[5] = a.z - b.z
	f[6] = (a.x + b.x) * 0.5
	f[7] = (a.z + b.z) * 0.5
	f[8] = (a.y + b.y) * 0.5
	f[9] = clampf((ball.x - place.x) * side / 5.0, -2.0, 2.0)
	f[10] = p.x / 20.0
	f[11] = p.y / 20.0
	f[12] = absf(place.z) / 10.0
	motion.running(f, _pose)
	_play_up(a, b, v, ticks)
	var want := 0.0
	if _key != &"" and (_struck or _aimed):
		want = 1.0 - smoothstep(42.0, 60.0, _ticks)
		if _key != &"serve+1":
			want *= smoothstep(-60.0, -44.0, _ticks)
	_weight = move_toward(_weight, want, ticks / 10.0)
	if _key != &"" and _weight > 0.0:
		_swing(_key, _stroke)
		if _before != &"":
			_swap = maxf(0.0, _swap - ticks / 14.0)
			_swing(_before, _other)
			var part := smoothstep(0.0, 1.0, _swap)
			for i in Motion.SIZE:
				_stroke[i] = lerpf(_stroke[i], _other[i], part)
			if _swap == 0.0:
				_before = &""
		for i in Motion.SIZE:
			_pose[i] = lerpf(_pose[i], _stroke[i], _weight)
	elif not _aimed:
		_key = &""
	if _fade > 0.0:
		_fade = maxf(0.0, _fade - ticks / 12.0)
		var keep := smoothstep(0.0, 1.0, _fade)
		for i in Motion.SIZE:
			_pose[i] = lerpf(_pose[i], _held[i], keep)
	_cheer = move_toward(_cheer, 1.0 if cheer else 0.0, ticks / 26.0)
	if _cheer > 0.0:
		_raise_arm(smoothstep(0.0, 1.0, _cheer))
	_react(ticks)
	if _struck and _fade > 0.0 and absf(_ticks) < 12.0:
		# Keep the body transition while the hitting hand meets the ball through a late swing change.
		var near := exp(-_ticks * _ticks / 81.0)
		var hand := _contact - _hand_basis(_pose, 12) * (FACE[_hand] as Vector3)
		for k in 3:
			_pose[12 + k] = lerpf(_pose[12 + k], hand[k], near)


## The recorded run and wait, played up for blocks: the hips ride the steps up and roll with them, the free
## arm swings, the body leans into its way, and someone who waits bounces on the toes. A stroke covers all
## of it, so the racket still meets the ball where the recording has it.
func _play_up(right: Vector3, left: Vector3, v: Vector2, ticks: float) -> void:
	_life += ticks
	var pace := smoothstep(0.8, 3.6, v.length())
	var rise := (right.y + left.y) * 0.5
	var roll := clampf(right.y - left.y, -0.22, 0.22)
	_pose[1] += (rise * 0.55 - 0.02) * pace - 0.02 * (1.0 - cos(_life * 0.105)) * (1.0 - pace)
	_pose[3] += clampf(v.y * 0.024, -0.13, 0.13)
	_pose[5] += roll * 0.75 - clampf(v.x * 0.024, -0.13, 0.13)
	_pose[11] -= roll * 1.1
	var swing := clampf(right.z - left.z, -0.7, 0.7) * pace
	_pose[26] += swing * 0.3
	_pose[25] += absf(swing) * 0.08
	_pose[14] -= swing * 0.10


## Ease the reaction asked for in, and the one before it out first.
func _react(ticks: float) -> void:
	if _showing != emote and _shown <= 0.0:
		_showing = emote
		_emote_ticks = 0.0
	_shown = move_toward(_shown, 1.0 if emote != &"" and _showing == emote else 0.0, ticks / EMOTE_TICKS)
	_leap = 0.0
	_spin = 0.0
	if _shown <= 0.0 or not EMOTES.has(_showing):
		_fallen = 0.0
		return
	_emote_ticks += ticks
	var e: Dictionary = EMOTES[_showing]
	var part := smoothstep(0.0, 1.0, _shown)
	var beat := float(e.beat) * sin(_emote_ticks * 0.16)
	# How far a dance is over in its second pose; it snaps there and holds.
	var over := 0.0
	var other: Dictionary = e
	if e.has("to"):
		other = e["to"]
		over = smoothstep(0.18, 0.82, absf(fposmod(_emote_ticks / float(e.time) + 1.0, 2.0) - 1.0))
	var bend := lerpf(e.bend, other.bend, over)
	_pose[0] += lerpf(e.get("sway", 0.0), other.get("sway", 0.0), over) * part
	_pose[1] -= lerpf(e.sink, other.sink, over) * part
	# A turn about +x leans back, so bending forward is negative; the small of the back takes a third.
	_pose[6] = lerpf(_pose[6], -bend * 0.34, part)
	_pose[9] = lerpf(_pose[9], -bend * 0.66, part)
	_pose[10] = lerpf(_pose[10], lerpf(e.get("twist", 0.0), other.get("twist", 0.0), over), part)
	for hand in 2:
		var at := 12 + 12 * hand
		var want: Array = e["racket" if hand == 0 else "free"]
		var next: Array = other["racket" if hand == 0 else "free"]
		var fingers := (want[1] as Vector3).normalized().slerp((next[1] as Vector3).normalized(), over)
		var z := -fingers
		var x := Vector3.RIGHT if hand == 0 else Vector3.LEFT
		x = (x - z * x.dot(z)).normalized()
		var numbers: Array[Vector3] = [(want[0] as Vector3).lerp(next[0], over) + Vector3.UP * beat, x, z, (want[2] as Vector3).lerp(next[2], over)]
		for k in 4:
			for n in 3:
				_pose[at + k * 3 + n] = lerpf(_pose[at + k * 3 + n], numbers[k][n], part)
	if float(e.leap) > 0.0:
		var before := sin((_emote_ticks - ticks) * 0.075)
		var up := sin(_emote_ticks * 0.075)
		_leap = float(e.leap) * part * absf(up)
		if before * up < 0.0:
			_flat_speed += 0.03
	if e.has("spin"):
		_spin = TAU * _emote_ticks / float(e["spin"]) * part
	if e.has("fall"):
		var t := clampf(_emote_ticks / FALL_TICKS, 0.0, 1.0)
		# Slowly out of balance, then all at once, with one small bounce off the turf.
		_fallen = pow(minf(t / 0.8, 1.0), 2.6) - (0.07 * sin(PI * (t - 0.8) / 0.2) if t > 0.8 else 0.0)
		_fallen *= part


## The racket sinks to the side and the open hand goes up beside the head, waving a little.
func _raise_arm(part: float) -> void:
	for i in range(12, 24):
		_pose[i] = lerpf(_pose[i], motion.waiting[i], part)
	var wave := 0.05 * sin(_ticks * 0.11)
	var up: Array[Vector3] = [Vector3(-0.36 + wave, 1.93, -0.16), Vector3(-1.0, 0.0, 0.1), Vector3(0.1, 0.0, 1.0), Vector3(-0.56, 1.56, -0.02)]
	for k in 4:
		for n in 3:
			_pose[24 + k * 3 + n] = lerpf(_pose[24 + k * 3 + n], up[k][n], part)


## One swing's pose now, with the hand carried the last centimetres so the face is on the ball at tick 0.
func _swing(key: StringName, out: PackedFloat32Array) -> void:
	motion.striking(key, _ticks, _contact, out)
	var near := exp(-_ticks * _ticks / 81.0)
	# A bigger wind-up and follow-through than the recording's; the hand is where it was, so the hit is true.
	out[10] *= 1.0 + 0.35 * (1.0 - near)
	if near < 0.01:
		return
	motion.striking(key, 0.0, _contact, _at_hit)
	var miss := _contact - _hand_basis(_at_hit, 12) * (FACE[_hand] as Vector3) - _three(_at_hit, 12)
	for k in 3:
		out[12 + k] += miss[k] * near
		out[21 + k] += miss[k] * near * 0.5


static func _three(a: PackedFloat32Array, i: int) -> Vector3:
	return Vector3(a[i], a[i + 1], a[i + 2])


static func _turn(a: PackedFloat32Array, i: int) -> Basis:
	var r := _three(a, i)
	var angle := r.length()
	return Basis(r / angle, angle) if angle > 0.0001 else Basis.IDENTITY


static func _hand_basis(a: PackedFloat32Array, i: int) -> Basis:
	var z := _three(a, i + 6).normalized()
	var x := _three(a, i + 3)
	x = (x - z * x.dot(z)).normalized()
	return Basis(x, z.cross(x), z)


# Bones --------------------------------------------------------------------------------------------

func _skeleton(ticks: float) -> void:
	var hips := _turn(_pose, 3)
	var root := _three(_pose, 0)
	var waist := hips * _turn(_pose, 6)
	var chest := waist * _turn(_pose, 9)
	var ankles: Array[Vector3] = []
	var soles: Array[Basis] = []
	for f in _feet:
		var sole := Basis(Vector3.UP, f.turn) * Basis(Vector3.RIGHT, f.tilt)
		soles.append(sole)
		var at := _body(f.at)
		# The foot rolls over its toes, so the heel rises as it tilts.
		at.y += ANKLE + 0.14 * sin(absf(minf(f.tilt, 0.0)))
		ankles.append(at)
	# Never ask a leg for more than it has: sit lower instead...
	root.y -= _short(root, hips, ankles)
	# A ball the arm can't reach is met by leaning the whole body in.
	var spine := hips * (_rest[&"lumbar"] - _rest[&"pelvis"]) + waist * (_rest[&"chest"] - _rest[&"lumbar"])
	var stretch := _three(_pose, 12) - (root + spine + chest * (_rest[&"arm1"] - _rest[&"chest"]))
	var over := stretch.length() - (UPPER_ARM + FOREARM) * 0.99
	if over > 0.0:
		root += stretch.normalized() * minf(over, 0.52)
	# ...unless the ball is above them: then both feet leave the court.
	hop = _short(root, hips, ankles) if over > 0.0 else 0.0
	hop += _leap
	root.y += _leap
	ankles[0].y += hop
	ankles[1].y += hop
	_bones.set_bone_pose_position(_id[&"pelvis"], root * size)
	_bend(&"pelvis", hips)
	for k in 2:
		var tail := "1" if k == 0 else "-1"
		var hip := root + hips * (_rest[StringName("hip" + tail)] - _rest[&"pelvis"])
		var fwd := -soles[k].z
		fwd.y = 0.0
		var two := _limb(hip, ankles[k], THIGH, SHIN, (fwd.normalized() - hips.z * 0.6).normalized(), -1.0)
		_bend(StringName("hip" + tail), hips.inverse() * two[0])
		_bend(StringName("knee" + tail), two[0].inverse() * two[1])
		_bend(StringName("ankle" + tail), two[1].inverse() * soles[k])
		# Shorts and skirt follow the thigh most of the way.
		_bend(StringName("cloth" + tail), Basis.IDENTITY.slerp(hips.inverse() * two[0], CLOTH))
	_bend(&"lumbar", hips.inverse() * waist)
	_bend(&"chest", waist.inverse() * chest)
	var chest_at := root + spine
	for k in 2:
		var tail := "1" if k == 0 else "-1"
		var i := 12 + 12 * k
		var shoulder := chest_at + chest * (_rest[StringName("arm" + tail)] - _rest[&"chest"])
		var hand := _three(_pose, i)
		var two := _limb(shoulder, hand, UPPER_ARM, FOREARM, _three(_pose, i + 9) - shoulder, 1.0)
		_bend(StringName("arm" + tail), chest.inverse() * two[0])
		_bend(StringName("elbow" + tail), two[0].inverse() * two[1])
		_bend(StringName("hand" + tail), two[1].inverse() * _hand_basis(_pose, i))
	_look(ticks, chest, chest_at)


## How much too short the legs are to stand on these ankles.
func _short(root: Vector3, hips: Basis, ankles: Array[Vector3]) -> float:
	var short := 0.0
	for k in 2:
		var leg := ankles[k] - (root + hips * (_rest[&"hip1" if k == 0 else &"hip-1"] - _rest[&"pelvis"]))
		var flat := Vector2(leg.x, leg.z).length()
		short = maxf(short, -leg.y - sqrt(maxf(0.04, pow((THIGH + SHIN) * 0.995, 2.0) - flat * flat)))
	return short


func _look(ticks: float, chest: Basis, chest_at: Vector3) -> void:
	var to := _body(ball) - (chest_at + chest * (_rest[&"head"] - _rest[&"chest"]))
	var facing := atan2(-chest.z.x, chest.z.z)
	var want := Vector2(clampf(wrapf(atan2(to.x, -to.z) - facing, -PI, PI), -0.82, 0.82),
			clampf(asin(clampf(to.normalized().y, -1.0, 1.0)) * 0.9 - 0.02, -0.7, 0.9))
	if _shown > 0.0 and EMOTES.has(_showing) and bool(EMOTES[_showing].down):
		want = want.lerp(Vector2(0.0, -0.55), _shown)
	_head = _head.lerp(want, 1.0 - exp(-ticks / 7.0))
	var head := Basis(Vector3.UP, -(facing + _head.x)) * Basis(Vector3.RIGHT, _head.y) * Basis(Vector3.BACK, _lag)
	_bend(&"head", chest.inverse() * head)
	_bones.set_bone_pose_scale(_id[&"head"], Vector3(1.0 + _flat * 0.55, 1.0 - _flat, 1.0 + _flat * 0.55))


func _bend(bone: StringName, turn: Basis) -> void:
	_bones.set_bone_pose_rotation(_id[bone], turn.get_rotation_quaternion())


## Two bones that hang along -y in the rest pose, bent so the far end is at `to` and the joint points
## to `pole`. `back` is 1 when the joint bends towards +z (elbow), -1 towards -z (knee).
static func _limb(from: Vector3, to: Vector3, a: float, b: float, pole: Vector3, back: float) -> Array[Basis]:
	var line := to - from
	var far := clampf(line.length(), absf(a - b) + 0.01, (a + b) * 0.9995)
	var dir := line.normalized()
	var out := pole - dir * pole.dot(dir)
	out = out.normalized() if out.length_squared() > 0.000001 else dir.cross(Vector3.RIGHT).normalized()
	var along := (a * a - b * b + far * far) / (2.0 * far)
	var joint := dir * along + out * sqrt(maxf(0.0, a * a - along * along))
	var x := (-dir).cross(out * back).normalized()
	var result: Array[Basis] = []
	for bone: Vector3 in [joint, dir * far - joint] as Array[Vector3]:
		var y := -bone.normalized()
		result.append(Basis(x, y, x.cross(y)))
	return result


## --- for the replay: the whole pose as numbers --------------------------------------------------

## Place, turn and hips (10 numbers), then a quaternion for every bone.
func pose_size() -> int:
	return 10 + _bones.get_bone_count() * 4


func save_pose(to: PackedFloat32Array) -> void:
	var turn := quaternion
	var hips := _bones.get_bone_pose_position(_id[&"pelvis"])
	to.append_array([position.x, position.y, position.z, turn.x, turn.y, turn.z, turn.w, hips.x, hips.y, hips.z])
	for i in _bones.get_bone_count():
		var q := _bones.get_bone_pose_rotation(i)
		to.append(q.x)
		to.append(q.y)
		to.append(q.z)
		to.append(q.w)


## Where a foot (0 right, 1 left) is in the pose on show, also in a replay.
func foot_shown(k: int) -> Vector3:
	var ankle := _bones.get_bone_global_pose(_id[&"ankle1" if k == 0 else &"ankle-1"]).origin
	return _bones.global_transform * ankle - Vector3(0.0, ANKLE * size, 0.0)


## `k` of the way from the pose at `a` to the one at `b`. A jump to a new point is not smeared.
func load_pose(d: PackedFloat32Array, a: int, b: int, k: float) -> void:
	var p0 := Vector3(d[a], d[a + 1], d[a + 2])
	var p1 := Vector3(d[b], d[b + 1], d[b + 2])
	if p0.distance_to(p1) > 0.6:
		k = 0.0
	position = p0.lerp(p1, k)
	quaternion = _quat(d, a + 3).slerp(_quat(d, b + 3), k)
	_bones.set_bone_pose_position(_id[&"pelvis"], Vector3(d[a + 7], d[a + 8], d[a + 9]).lerp(Vector3(d[b + 7], d[b + 8], d[b + 9]), k))
	for i in _bones.get_bone_count():
		_bones.set_bone_pose_rotation(i, _quat(d, a + 10 + i * 4).slerp(_quat(d, b + 10 + i * 4), k))


static func _quat(d: PackedFloat32Array, i: int) -> Quaternion:
	return Quaternion(d[i], d[i + 1], d[i + 2], d[i + 3]).normalized()
