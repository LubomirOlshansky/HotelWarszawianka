extends "res://scripts/river/river_model_parts.gd"
## Moving low-poly things in one mesh: draw a part between `move` and `still` and it turns about its joint in
## the vertex shader (river_life.gdshader). The frame `xform` applies to joints and axes too.
##
##     move(shoulder, Vector3.RIGHT, 0.6, 1.5)        # rocks 0.6 rad either way, 1.5 times a second
##     beam(shoulder, hand, 0.12, RED)
##     still()

const LifeShader := preload("res://shaders/river_life.gdshader")
const COATS := ["#ff4124", "#01c7d8", "#ffd334", "#fff9e2", "#4062f3", "#2adc94", "#ff3677", "#fff7e3", "#a867ee", "#ff8725"]
const SKINS := ["#e4aa80", "#bc7c56", "#efbc8d", "#ae6c49"]
const HAIR := ["#543828", "#2e2a2c", "#c08645", "#d4c6ac"]
const SIDES := [-1.0, 1.0]

## A crowd is one mesh drawn many times: what has this colour takes each copy's own (INSTANCE_CUSTOM.yzw), and
## INSTANCE_CUSTOM.x shifts its beat, so two copies of one person neither match nor march in step.
const OWN := Color(1.0, 0.0, 1.0)

static var _life: ShaderMaterial

var _joints := PackedFloat32Array()
var _turns := PackedFloat32Array()
var _beats := PackedVector2Array()
var _joint := Vector4.ZERO
var _turn := Vector4.ZERO
var _beat := Vector2.ZERO


## The one material of everything that moves here. river_scene.gd sets its clock and its heroes.
static func life() -> ShaderMaterial:
	if _life == null:
		_life = ShaderMaterial.new()
		_life.shader = LifeShader
	return _life


static func forget() -> void:
	_life = null


## What is drawn next turns `angle` (rad) about `joint` round `axis`, `rate` times a second from `phase` (0 to 1),
## and hops `hop` m. `calm` is the share left with no boat near; -1 raises it when one comes and lowers it again.
func move(joint: Vector3, axis: Vector3, angle: float, rate: float, phase := 0.0, hop := 0.0, calm := 0.35) -> void:
	_fill()
	var at := xform * joint
	var turn := (xform.basis * axis).normalized() * angle if angle != 0.0 else Vector3.ZERO
	_joint = Vector4(at.x, at.y, at.z, hop)
	_turn = Vector4(turn.x, turn.y, turn.z, calm)
	_beat = Vector2(rate, phase)


func still() -> void:
	_fill()
	_joint = Vector4.ZERO
	_turn = Vector4.ZERO
	_beat = Vector2.ZERO


## Gives every vertex drawn since the last call the joint that was set for it. A part that doesn't move still
## keeps its place as the joint, so it knows how near a boat is.
func _fill() -> void:
	for i in range(_beats.size(), pos.size()):
		_joints.append_array(PackedFloat32Array([_joint.x, _joint.y, _joint.z, _joint.w]))
		_turns.append_array(PackedFloat32Array([_turn.x, _turn.y, _turn.z, _turn.w]))
		_beats.append(_beat)


## Takes over everything another sheet drew, so both end up in one mesh.
func take(other: RefCounted) -> void:
	_fill()
	other._fill()
	pos.append_array(other.pos)
	nrm.append_array(other.nrm)
	col.append_array(other.col)
	_joints.append_array(other._joints)
	_turns.append_array(other._turns)
	_beats.append_array(other._beats)


func finish() -> ArrayMesh:
	_fill()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = nrm
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_TEX_UV2] = _beats
	arrays[Mesh.ARRAY_CUSTOM0] = _joints
	arrays[Mesh.ARRAY_CUSTOM1] = _turns
	var made := ArrayMesh.new()
	if pos.is_empty():
		return made
	var format := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) \
			| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
	made.surface_set_material(0, life())
	return made


func _limb(a: Vector3, end: Vector3, width: float, ink: Color) -> void:
	var frame := axes(a.direction_to(end))
	var u := frame.x * width * 0.5
	var v := frame.y * width * 0.5
	for s: float in SIDES:
		q(a + u * s - v, a + u * s + v, end + u * s + v, end + u * s - v, ink, u * s)
		q(a + v * s - u, a + v * s + u, end + v * s + u, end + v * s - u, ink, v * s)
	q(end - u - v, end + u - v, end + u + v, end - u + v, ink, end - a)


## A person facing +Z, the frame at the soles, or at the seat for one who sits. `act`: cheer (jumps, both arms
## up), wave, clap, shout (a hand at the mouth), dance, phone, towel, drink, drum, lean, watch.
func person(frame: Transform3D, id: int, act: String, seated := false, coat := "") -> void:
	var before := xform
	var size := 0.95 + 0.14 * absf(sin(id * 0.761))
	var shirt := Color(coat if coat != "" else str(COATS[(id * 7) % COATS.size()]))
	var skin := Color(SKINS[id % 4])
	var trousers := INK if id % 3 else STEEL
	var phase := fposmod(id * 0.618, 1.0)
	var rate := 1.5 + 0.5 * fposmod(id * 0.37, 1.0)
	var hip := 0.08 if seated else 0.84
	xform = before * frame * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), Vector3.ZERO)
	var hop := 0.0
	if not seated:
		hop = {"cheer": 0.42, "dance": 0.22, "wave": 0.1, "towel": 0.2, "clap": 0.06}.get(act, 0.0) as float
	# Legs hop with the body: a jump, not a stretch.
	move(Y * hip, Z, 0.09 if act == "dance" else 0.0, rate, phase, hop)
	for s: float in SIDES:
		var top := X * s * 0.112 + Y * hip
		if seated:
			var knee := top + Z * 0.4
			_limb(top, knee, 0.17, trousers)
			_limb(knee, knee - Y * 0.44 + Z * 0.03, 0.15, trousers)
		else:
			_limb(top, X * s * 0.13 + Y * 0.05, 0.17, trousers)
			b(Vector3(s * 0.13, 0.05, 0.04), Vector3(0.16, 0.1, 0.25), WHITE if id % 2 else INK)
	var neck := Vector3(0, hip + 0.56, 0.1 if act in ["lean", "shout"] else 0.0)
	beam(Y * hip, neck, 0.44, shirt, 0.27)
	var head := neck + Vector3(0, 0.16, 0.04)
	b(head, Vector3(0.25, 0.29, 0.24), skin)
	var hat := id % 4 == 0
	b(head + Vector3(0, 0.13, -0.02), Vector3(0.28, 0.1, 0.26), RED if hat else Color(HAIR[(id / 3) % 4]))
	if hat:
		b(head + Vector3(0, 0.1, 0.17), Vector3(0.24, 0.03, 0.14), RED)
	if id % 5 == 0:
		b(head + Vector3(0, 0.03, 0.125), Vector3(0.26, 0.07, 0.02), INK)
	for s: float in SIDES:
		_arm(neck + Vector3(0.25 * s, -0.07, 0), s, act, id, shirt, skin, rate, phase, hop, head)
	still()
	xform = before


func _arm(shoulder: Vector3, s: float, act: String, id: int, shirt: Color, skin: Color, rate: float, phase: float,
		hop: float, head: Vector3) -> void:
	var left := s < 0.0
	var hand := shoulder + Vector3(0.09 * s, -0.55, 0.06)
	var axis := Z
	var angle := 0.05
	var calm := 0.35
	match act:
		"cheer", "dance":
			angle = -2.5 * -s if act == "cheer" else -2.1 * -s
			calm = -1.0
			phase += 0.25 * float(left)
		"wave":
			if not left or id % 3 == 0:
				hand = shoulder + Vector3(0.2 * s, 0.5, 0.05)
				angle = 0.55
				calm = 0.5
		"clap":
			hand = shoulder + Vector3(-0.17 * s, -0.12, 0.42)
			axis = Y
			angle = 0.35 * s
			rate *= 2.0
		"shout":
			if not left:
				hand = head + Vector3(0.14, -0.05, 0.16)
				angle = 0.08
			else:
				hand = shoulder + Vector3(-0.25, 0.45, 0.12)
				angle = 0.5
		"phone":
			hand = head + Vector3(0.1 * s, -0.04, 0.34)
			angle = 0.03
		"towel":
			hand = shoulder + Vector3(0.16 * s, 0.52, 0.03)
			angle = 0.4
		"drink":
			if not left:
				hand = shoulder + Vector3(-0.05, -0.1, 0.42)
				axis = X
				angle = -0.35
				calm = 0.8
				rate *= 0.4
		"drum":
			hand = shoulder + Vector3(-0.08 * s, -0.35, 0.36)
			axis = X
			angle = 0.5
			rate *= 2.0
			phase += 0.5 * float(left)
		"lean":
			hand = shoulder + Vector3(0.05 * s, -0.28, 0.42)
	move(shoulder, axis, angle, rate, phase, hop, calm)
	var elbow := shoulder.lerp(hand, 0.52) + Vector3(0.05 * s, -0.04, -0.02)
	_limb(shoulder, elbow, 0.14, shirt)
	_limb(elbow, hand, 0.11, skin)
	if act == "phone" and not left:
		b(hand + Vector3(-0.1, 0.02, 0.03), Vector3(0.2, 0.12, 0.02), INK)
	elif act == "drink" and not left:
		pipe(hand + Y * -0.04, hand + Y * 0.16, 0.045, GOLD, 5)
	elif act == "towel":
		if not left:
			b(hand + Vector3(-0.26, -0.02, 0.03), Vector3(0.6, 0.36, 0.03), WHITE if id % 2 else RED)
	elif act == "drum" and not left:
		beam(hand, hand + Vector3(-0.05, -0.12, 0.2), 0.03, WOOD)
