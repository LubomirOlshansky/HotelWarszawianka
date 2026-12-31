## The 3D match's players out of simple blocks (F 2026-12-25: square people in both padels, "why load the
## processor"): a big cube for a head, a block of shirt, short square limbs with cut edges. The bodies move
## on the four rigs; only the skin of the rig is made here, one surface a player, racket and all. The face has a few eyes, mouths and brows at once, and athlete.gd picks which of them show.
extends RefCounted

const Cast := preload("res://scripts/padel3d/cast.gd")
## The shader's material numbers (padel3d_athlete.gdshader), in the vertex colour's alpha.
const KNIT := 0.0
const SKIN := 0.2
const HAIR := 0.4
const LEATHER := 0.6
const EYES := 0.8
const RACKET := 1.0
const DARK := Color("1c1e26")
const WHITE := Color("f6f4ee")
const LIP := Color("7a3034")
## Parts of the face, in UV.x: only the one of its kind that the shader is told to show has a size.
const EYES_OPEN := 1
const EYES_SHUT := 2
const MOUTH_SMILE := 3
const MOUTH_FLAT := 4
const MOUTH_SHOUT := 5
const MOUTH_SAD := 6
const BROWS_CALM := 7
const BROWS_CROSS := 8
const BROWS_SAD := 9
## The heads are this much bigger than the blocks below say.
const BIG := 1.1
const SKIRTS := ["mia", "ines"]
## The head bone's height on the rig the blocks were measured on: the rigs differ in size, and so do they.
const RIG_HEAD := 1.66
const SHARP := 0.0125

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _b := PackedInt32Array()
var _at := {}
var _uv := PackedVector2Array()
var _bind := {}
var _s := 1.0
## The part of the face the next blocks belong to (0 always shows), and how they lean in it.
var _part := 0
var _lean := Basis.IDENTITY


## Swap `player`'s mesh for the blocks of `key`, on the same skin.
static func wear(key: String, player: MeshInstance3D) -> void:
	var made := new()
	made._measure(player.skin)
	made._person(key)
	player.mesh = made._join()


func _measure(skin: Skin) -> void:
	for i in skin.get_bind_count():
		var bone := String(skin.get_bind_name(i))
		_bind[bone] = i
		_at[bone] = skin.get_bind_pose(i).affine_inverse().origin
	_s = (_at["head"] as Vector3).y / RIG_HEAD


## A block with cut edges (a small one, `cut` under SHARP, is a plain box: 12 triangles, not 44), its middle at `at` and `size` across, both in the rig's metres, moved by `bone`.
func _block(bone: String, at: Vector3, size: Vector3, col: Color, stuff: float, cut := 0.014) -> void:
	var h := size * 0.5 * _s
	var e := minf(cut * _s, minf(h.x, minf(h.y, h.z)) * 0.6)
	var c := Color(col, stuff)
	var signs: Array[float] = [-1.0, 1.0]
	if cut < SHARP:
		for axis in 3:
			for s in signs:
				var ring: Array[Vector3] = []
				for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
					var d := Vector3.ZERO
					d[axis] = s * h[axis]
					d[(axis + 1) % 3] = k.x * h[(axis + 1) % 3]
					d[(axis + 2) % 3] = k.y * h[(axis + 2) % 3]
					ring.append(at + _lean * d)
				_face(ring, at, c, bone)
		return
	# The three points of a corner, one on each face that meets there.
	var p := func(x: float, y: float, z: float, axis: int) -> Vector3:
		var q := Vector3(x * h.x, y * h.y, z * h.z)
		for a in 3:
			if a != axis:
				q[a] -= signf(q[a]) * e
		return at + _lean * q
	for axis in 3:
		var u := (axis + 1) % 3
		var w := (axis + 2) % 3
		for s in signs:
			var ring: Array[Vector3] = []
			for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var d := Vector3.ZERO
				d[axis] = s
				d[u] = k.x
				d[w] = k.y
				ring.append(p.call(d.x, d.y, d.z, axis))
			_face(ring, at, c, bone)
		# The cut edges that run along this axis.
		for a in signs:
			for b in signs:
				var ring: Array[Vector3] = []
				for k: Array in [[-1.0, u], [1.0, u], [1.0, w], [-1.0, w]]:
					var d := Vector3.ZERO
					d[axis] = k[0]
					d[u] = a
					d[w] = b
					ring.append(p.call(d.x, d.y, d.z, k[1]))
				_face(ring, at, c, bone)
	for x in signs:
		for y in signs:
			for z in signs:
				_face([p.call(x, y, z, 0), p.call(x, y, z, 1), p.call(x, y, z, 2)] as Array[Vector3], at, c, bone)


## One flat face, turned away from the block's middle.
func _face(ring: Array[Vector3], middle: Vector3, c: Color, bone: String) -> void:
	var n := (ring[2] - ring[0]).cross(ring[1] - ring[0]).normalized()
	if n.dot(ring[0] - middle) < 0.0:
		ring.reverse()
		n = -n
	for i in range(1, ring.size() - 1):
		for q: Vector3 in [ring[0], ring[i], ring[i + 1]] as Array[Vector3]:
			_v.append(q)
			_n.append(n)
			_c.append(c)
			_b.append(int(_bind[bone]))
			_uv.append(Vector2(_part, 0.0))


## A limb's block from joint `from` to joint `to`, `part` of the way (0..1), `wide` across.
func _limb(bone: String, from: Vector3, to: Vector3, part: Vector2, wide: float, col: Color, stuff: float) -> void:
	var a := from.lerp(to, part.x)
	var b := from.lerp(to, part.y)
	var d := (b - a).abs() / _s
	_block(bone, (a + b) * 0.5, Vector3(maxf(wide, d.x), maxf(wide, d.y), maxf(wide, d.z)), col, stuff)


func _person(key: String) -> void:
	var who := Cast.person(key)
	var rig := Cast.model(key)
	var dyes: Array = who["wear"]
	var on: Dictionary = who.get("on", {})
	var top := Color(dyes[0])
	var low := Color(dyes[1])
	var hair := Color(dyes[2])
	var skin := Color(dyes[3])
	var wide: float = who.get("wide", 1.0)
	var skirt := rig in SKIRTS
	var pelvis: Vector3 = _at["pelvis"]
	var chest: Vector3 = _at["chest"]
	var neck: Vector3 = _at["head"]
	var arms: float = (_at["arm1"] as Vector3).y
	# The trunk: one block of shirt over one of shorts, a belly for those who have one.
	var foot_of_shirt := pelvis.y + 0.05 * _s
	_block("chest", Vector3(neck.x, (foot_of_shirt + arms) * 0.5 + 0.045 * _s, chest.z), Vector3(0.36 * wide, (arms - foot_of_shirt) / _s + 0.09, 0.235 * wide), top, KNIT, 0.03)
	if wide > 1.15:
		_block("chest", Vector3(neck.x, foot_of_shirt + 0.12 * _s, chest.z - 0.07 * _s), Vector3(0.34 * wide, 0.24, 0.24 * wide), top, KNIT, 0.05)
	_block("pelvis", pelvis + Vector3(0, -0.01, 0) * _s, Vector3(0.35 * wide, 0.17, 0.235 * wide), low, KNIT, 0.02)
	_block("chest", Vector3(neck.x, arms + 0.10 * _s, neck.z), Vector3(0.12, 0.08, 0.12), skin, SKIN)
	for tail: String in ["1", "-1"]:
		var hip: Vector3 = _at["hip" + tail]
		var knee: Vector3 = _at["knee" + tail]
		var ankle: Vector3 = _at["ankle" + tail]
		if skirt:
			_limb("cloth" + tail, hip, knee, Vector2(-0.05, 0.42), 0.19, low, KNIT)
		else:
			_limb("hip" + tail, hip, knee, Vector2(-0.02, 0.62), 0.165, low, KNIT)
		_limb("hip" + tail, hip, knee, Vector2(0.1, 1.04), 0.125, skin, SKIN)
		_limb("knee" + tail, knee, ankle, Vector2(-0.04, 0.72), 0.12, skin, SKIN)
		_limb("knee" + tail, knee, ankle, Vector2(0.66, 1.0), 0.128, WHITE, KNIT)
		_block("ankle" + tail, Vector3(ankle.x, ankle.y * 0.5, ankle.z - 0.05 * _s), Vector3(0.14, ankle.y / _s, 0.29), WHITE, LEATHER, 0.02)
		_block("ankle" + tail, Vector3(ankle.x, 0.012 * _s, ankle.z - 0.05 * _s), Vector3(0.15, 0.024, 0.30), top, LEATHER, 0.006)
		var shoulder: Vector3 = _at["arm" + tail]
		var elbow: Vector3 = _at["elbow" + tail]
		var hand: Vector3 = _at["hand" + tail]
		_limb("arm" + tail, shoulder, elbow, Vector2(-0.16, 0.6), 0.14, top, KNIT)
		_limb("arm" + tail, shoulder, elbow, Vector2(0.3, 1.05), 0.105, skin, SKIN)
		_limb("elbow" + tail, elbow, hand, Vector2(-0.05, 1.1), 0.10, skin, SKIN)
	_racket(top)
	_head(neck, on, hair, skin, skirt)


## The racket in the right hand: a plate with stepped corners, as round as squares get, the rim in the
## colour of the shirt. Its two faces are where athlete.gd's FACE meets the ball.
func _racket(rim: Color) -> void:
	var hand: Vector3 = _at["hand1"]
	var put := func(at: Vector3, size: Vector3, c: Color) -> void:
		_block("hand1", hand + at * _s, size, c, RACKET, 0.008)
	var face := Vector3(-0.012, -0.078, -0.262)
	# A big bright face in a dark edge, so that it is seen from the far side of a dark court.
	put.call(face, Vector3(0.036, 0.35, 0.22), DARK)
	put.call(face, Vector3(0.037, 0.235, 0.36), DARK)
	put.call(face, Vector3(0.042, 0.295, 0.175), rim)
	put.call(face, Vector3(0.043, 0.185, 0.305), rim)
	put.call(face + Vector3(0.0, 0.0, -0.03), Vector3(0.047, 0.065, 0.065), WHITE)
	put.call(Vector3(-0.012, -0.012, -0.045), Vector3(0.034, 0.045, 0.20), DARK.lightened(0.15))


## The cube, 0.36 m a side, and what grows or sits on it. It looks to -z.
func _head(neck: Vector3, on: Dictionary, hair: Color, skin: Color, long: bool) -> void:
	var mid := neck + Vector3(0, 0.205, -0.01) * _s
	var put := func(x: float, y: float, z: float, w: float, h: float, d: float, c: Color, stuff := HAIR, cut := 0.012) -> void:
		_block("head", mid + Vector3(x, y, z) * _s * BIG, Vector3(w, h, d) * BIG, c, stuff, cut)
	put.call(0, 0, 0, 0.36, 0.36, 0.34, skin, SKIN, 0.03)
	put.call(0, -0.03, -0.18, 0.05, 0.05, 0.04, skin.darkened(0.08), SKIN, 0.01)
	_face_parts(put, hair.darkened(0.25), on.has("moustache"))
	if on.has("bald"):
		for side: float in [-1.0, 1.0]:
			put.call(0.175 * side, 0.02, 0.05, 0.04, 0.15, 0.25, hair)
		put.call(0, 0.02, 0.165, 0.36, 0.15, 0.04, hair)
	else:
		put.call(0, 0.165, 0.012, 0.39, 0.09, 0.37, hair)
		put.call(0, 0.03, 0.155, 0.385, 0.26, 0.07, hair)
		for side: float in [-1.0, 1.0]:
			put.call(0.18 * side, 0.06, 0.05, 0.035, 0.16, 0.2, hair)
	if long:
		put.call(0, -0.10, 0.19, 0.16, 0.28, 0.08, hair)
	if on.has("quiff"):
		put.call(-0.03, 0.225, -0.07, 0.31, 0.10, 0.22, hair)
		put.call(-0.07, 0.25, -0.16, 0.20, 0.08, 0.08, hair.lightened(0.12))
	if on.has("bun"):
		put.call(0, 0.27, 0.09, 0.15, 0.14, 0.15, hair)
	if on.has("glasses"):
		for side: float in [-1.0, 1.0]:
			put.call(0.085 * side, 0.025, -0.186, 0.13, 0.10, 0.016, DARK, EYES, 0.006)
			put.call(0.085 * side + 0.025, 0.045, -0.196, 0.035, 0.03, 0.004, Color("8fc6e0"), EYES, 0.001)
			put.call(0.183 * side, 0.03, -0.07, 0.012, 0.022, 0.22, DARK, LEATHER, 0.003)
		put.call(0, 0.03, -0.186, 0.05, 0.022, 0.012, DARK, LEATHER, 0.003)
	if on.has("moustache"):
		put.call(0, -0.085, -0.182, 0.20, 0.045, 0.035, Color(on["moustache"]), HAIR, 0.008)
	for band: String in ["band", "visor"]:
		if on.has(band):
			put.call(0, 0.115, 0.0, 0.40, 0.05, 0.38, Color(on[band]), LEATHER)
	if on.has("visor"):
		put.call(0, 0.10, -0.24, 0.34, 0.022, 0.16, Color(on["visor"]), LEATHER, 0.006)
	for cap: String in ["cap", "cap_back"]:
		if on.has(cap):
			put.call(0, 0.185, 0.01, 0.405, 0.135, 0.39, Color(on[cap]), LEATHER, 0.03)
			put.call(0, 0.13, -0.26 if cap == "cap" else 0.28, 0.32, 0.025, 0.18, Color(on[cap]).darkened(0.15), LEATHER, 0.006)
	if on.has("bucket"):
		put.call(0, 0.20, 0.0, 0.38, 0.14, 0.36, Color(on["bucket"]), LEATHER, 0.03)
		put.call(0, 0.13, 0.0, 0.52, 0.03, 0.50, Color(on["bucket"]).darkened(0.1), LEATHER, 0.008)
	if on.has("camera"):
		put.call(0, 0.20, -0.20, 0.13, 0.10, 0.12, DARK, LEATHER)
		put.call(0, 0.20, -0.265, 0.06, 0.06, 0.02, Color("7ac4e6"), EYES, 0.006)


## Every eye, mouth and brow this face can make. Under a moustache only the shout shows.
func _face_parts(put: Callable, brow: Color, moustache: bool) -> void:
	for side: float in [-1.0, 1.0]:
		_part = EYES_OPEN
		put.call(0.085 * side, 0.02, -0.171, 0.05, 0.09, 0.02, DARK, EYES, 0.004)
		put.call(0.085 * side + 0.010, 0.045, -0.179, 0.018, 0.024, 0.012, WHITE, EYES, 0.002)
		_part = EYES_SHUT
		put.call(0.085 * side, 0.005, -0.171, 0.075, 0.018, 0.016, DARK, EYES, 0.003)
		for part: Array in [[BROWS_CALM, 0.0, 0.092], [BROWS_CROSS, -0.42, 0.082], [BROWS_SAD, 0.36, 0.098]]:
			_part = part[0]
			_lean = Basis(Vector3.BACK, -float(part[1]) * side)
			put.call(0.088 * side, part[2], -0.174, 0.095, 0.026, 0.022, brow, HAIR, 0.004)
			_lean = Basis.IDENTITY
	_part = MOUTH_SHOUT
	put.call(0.0, -0.118, -0.170, 0.12, 0.085, 0.012, LIP.darkened(0.35), SKIN, 0.006)
	put.call(0.0, -0.090, -0.176, 0.085, 0.018, 0.006, WHITE, SKIN, 0.002)
	put.call(0.0, -0.145, -0.176, 0.06, 0.022, 0.006, Color("d8606a"), SKIN, 0.003)
	if not moustache:
		_part = MOUTH_FLAT
		put.call(0.0, -0.11, -0.171, 0.10, 0.022, 0.012, LIP, SKIN, 0.003)
		for bend: Array in [[MOUTH_SMILE, 1.0], [MOUTH_SAD, -1.0]]:
			_part = bend[0]
			put.call(0.0, -0.11 - 0.006 * float(bend[1]), -0.171, 0.11, 0.026, 0.012, LIP, SKIN, 0.003)
			for side: float in [-1.0, 1.0]:
				put.call(0.064 * side, -0.11 + 0.012 * float(bend[1]), -0.171, 0.026, 0.028, 0.012, LIP, SKIN, 0.003)
	_part = 0


## The blocks in one surface.
func _join() -> ArrayMesh:
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(_v.size() * 4)
	weights.resize(_v.size() * 4)
	for i in _v.size():
		bones[i * 4] = _b[i]
		weights[i * 4] = 1.0
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = _v
	out[Mesh.ARRAY_NORMAL] = _n
	out[Mesh.ARRAY_COLOR] = _c
	out[Mesh.ARRAY_TEX_UV] = _uv
	out[Mesh.ARRAY_BONES] = bones
	out[Mesh.ARRAY_WEIGHTS] = weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return mesh
