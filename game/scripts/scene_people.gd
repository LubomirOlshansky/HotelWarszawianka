extends RefCounted
## Street-event figures. A few broad clothes and head shapes identify the cast from the road.
## The actor material picks an outfit and pose inside one draw.

const Models := preload("res://scripts/models.gd")
const Riders := preload("res://scripts/rider_models.gd")
const Body := Riders.Body

enum Look { VEST, POLICE_CAP, HELMET, CAP, BERET, LONG_HAIR, COAT, APRON, BOARD, MEDIC }
enum Pose { STAND, UP, POINT, SIT, LEAP, CATCH }
enum Family { SKIT, ROAD, PLACE }

const LOOK_COUNT := 10
const VEST := 1 << Look.VEST
const HARD_HAT := 1 << Look.HELMET
const BOARD := 1 << Look.BOARD
const DARK := 0.125
const BLACK := 0.375
const GREY := 0.625
const TAN := 0.875

## Look mask, trousers palette, and default cloth colour. The cast can supply a different paint.
const ROLES := {
	"officer": [VEST | (1 << Look.POLICE_CAP), DARK, Color("#d8e845")],
	"guard": [(1 << Look.CAP), DARK, Color("#38435c")],
	"medic": [VEST | (1 << Look.MEDIC), BLACK, Color("#d3342d")],
	"worker": [VEST | HARD_HAT, GREY, Color("#f2a329")],
	"boss": [HARD_HAT, BLACK, Color("#f1e5cc")],
	"inspector": [HARD_HAT | BOARD, DARK, Color("#f5edda")],
	"operator": [VEST | HARD_HAT, BLACK, Color("#e5bb35")],
	"courier": [(1 << Look.CAP), DARK, Color("#d9643f")],
	"seller": [(1 << Look.APRON), TAN, Color("#e97448")],
	"driver": [0, GREY, Color("#54768d")],
	"owner": [(1 << Look.COAT), GREY, Color("#cb819f")],
	"witness": [BOARD, TAN, Color("#7c9381")],
	"lady": [(1 << Look.LONG_HAIR) | (1 << Look.COAT), GREY, Color("#ce638b")],
	"director": [(1 << Look.BERET), BLACK, Color("#416caa")],
	"actor": [(1 << Look.LONG_HAIR), GREY, Color("#b76887")],
	"passenger": [(1 << Look.BERET) | (1 << Look.COAT), GREY, Color("#a55048")],
	"customer": [(1 << Look.COAT), TAN, Color("#7fa7c9")],
	"guest": [0, DARK, Color("#6d797c")],
}

## Existing dialogue tags stay with their scenes. These tags share another role's clothes.
const TAG_ROLES := {
	"waver": "officer", "gawker": "witness", "adviser": "worker",
	"first": "customer", "second": "guest", "third": "guest", "fourth": "customer",
	"groom": "guest", "best_man": "guest", "maid1": "lady", "maid2": "lady",
	"mover1": "worker", "mover2": "worker", "neighbour": "guest",
}

const POSES := [
	[Pose.STAND, Pose.UP, Pose.POINT, Pose.SIT],
	[Pose.STAND, Pose.STAND, Pose.LEAP, Pose.CATCH],
	[Pose.STAND, Pose.UP, Pose.LEAP, Pose.CATCH],
]
const INK := Color("#302a30")
const HAIR := Color("#583a2f")
const SKIN := Color("#e1ac82")
const CREAM := Color("#f6ede0")

static var _shapes: Dictionary[Pose, Models.Shape] = {}
static var _meshes: Dictionary[Family, ArrayMesh] = {}
static var _head_parts: Models.Shape
static var _shoes: Array[Models.Shape] = []
static var _clothes_parts: Dictionary[bool, Models.Shape] = {}


static func role(tag: String) -> Array:
	return ROLES.get(TAG_ROLES.get(tag, tag), ROLES["guest"])


## The fractional trousers code stays inside its quarter when the look is added to alpha.
static func outfit(style: Array, trousers := -1.0) -> float:
	var palette: float = style[1]
	if trousers >= 0.0:
		palette = (floorf(fposmod(trousers, 1.0) * 4.0) + 0.5) * 0.25
	return 16.0 * float(style[0]) + palette


static func mesh(which: Family) -> ArrayMesh:
	if not _meshes.has(which):
		if which == Family.ROAD:
			_meshes[which] = _road_mesh(mesh(Family.PLACE))
		else:
			var family: Array[Models.Shape] = []
			for pose: Pose in POSES[which]:
				family.append(shape(pose))
			_meshes[which] = Models.family(family)
			_shapes.clear()  # only the finished mesh is kept
	return _meshes[which]


## Places raise both arms in slot 1. Road casts repeat slot 0 there.
## Share the three other poses and the indexed triangles from the place family.
static func _road_mesh(places: ArrayMesh) -> ArrayMesh:
	var arrays := places.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var stand := PackedFloat32Array()
	stand.resize(points.size() * 4)
	for i in points.size():
		var p := points[i]
		var k := i * 4
		stand[k] = p.x
		stand[k + 1] = p.y
		stand[k + 2] = p.z
		stand[k + 3] = Models._pack_normal(normals[i])
	arrays[Mesh.ARRAY_CUSTOM0] = stand
	var mesh_out := ArrayMesh.new()
	mesh_out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, places.surface_get_format(0))
	return mesh_out


static func shape(pose: Pose) -> Models.Shape:
	if not _shapes.has(pose):
		_shapes[pose] = _build(pose)
	return _shapes[pose]


static var _contact: Dictionary[Pose, PackedVector3Array] = {}


## How far below his ground point this figure in `pose`, turned by `bas`, reaches (negative: he is above it).
## Coats and hats don't count: they give way.
static func low(pose: Pose, bas: Basis) -> float:
	if not _contact.has(pose):
		var built := shape(pose)
		var points := PackedVector3Array()
		for i in built.pos.size():
			if built.uv[i].y < Models.LOOK:
				points.append(built.pos[i])
		_contact[pose] = points
	var deepest := INF
	for q in _contact[pose]:
		deepest = minf(deepest, (bas * q).y)
	return -deepest


## The fixed outfit marks also let the skit check test the silhouette that the shader draws.
static func shows(mark: Vector2, look: int) -> bool:
	if mark.x > Models.TROUSERS or mark.y < Models.LOOK:
		return true
	var without := mark.y >= Models.NOT_LOOK
	var bit := int(mark.y - (Models.NOT_LOOK if without else Models.LOOK))
	return bool(look & (1 << bit)) != without


static func _look(colour: Color, bit: Look, part := Models.FIXED, worn := true) -> Array:
	return Models.fin(colour, part, (Models.LOOK if worn else Models.NOT_LOOK) + bit)


## Local forward is -Z. Standing poses share planted shoes and a slight lean over one hip.
static func _build(pose: Pose) -> Models.Shape:
	var b := Body.new()
	if _head_parts == null:
		var template := Body.new()
		_head(template, Transform3D.IDENTITY)
		_head_parts = template.s
		for side: float in [1.0, -1.0]:
			var shoe := Body.new()
			_shoe(shoe, side)
			_shoes.append(shoe.s)
	var seated := pose == Pose.SIT or pose == Pose.CATCH
	if not _clothes_parts.has(seated):
		var template := Body.new()
		_clothes(template, seated)
		_clothes_parts[seated] = template.s
	var hips := Vector3(0.025, 0.91, 0.0)
	var lean := Vector3(0, -0.06, -0.065)
	var feet: Array[Vector3] = [Vector3(0.13, 0.095, 0.045), Vector3(-0.12, 0.095, -0.065)]
	var elbows: Array[Vector3] = [Vector3(0.305, 1.17, 0.017), Vector3(-0.29, 1.17, 0.015)]
	var hands: Array[Vector3] = [Vector3(0.30, 0.98, -0.095), Vector3(-0.32, 0.94, -0.055)]
	var knees := Vector3(0, 0, -1)
	match pose:
		Pose.UP:
			elbows = [Vector3(0.395, 1.53, -0.015), Vector3(-0.39, 1.52, 0.02)]
			hands = [Vector3(0.405, 1.79, -0.10), Vector3(-0.41, 1.74, -0.14)]
		Pose.POINT:
			elbows[0] = Vector3(0.29, 1.205, -0.175)
			hands[0] = Vector3(0.19, 1.21, -0.39)
		Pose.SIT:
			hips = Vector3(0, 0.485, 0.035)
			lean = Vector3(-0.045, -0.015, 0)
			feet = [Vector3(0.125, 0.095, -0.35), Vector3(-0.12, 0.095, -0.32)]
			elbows = [Vector3(0.25, 0.78, -0.145), Vector3(-0.27, 0.74, -0.095)]
			hands = [Vector3(0.19, 1.065, -0.242), Vector3(-0.19, 0.61, -0.28)]
			knees = Vector3(0, 0.72, -0.75)
		Pose.LEAP:
			lean = Vector3(-0.31, 0.065, -0.06)
			feet = [Vector3(0.16, 0.64, -0.66), Vector3(-0.16, 0.25, 0.49)]
			elbows = [Vector3(0.41, 1.53, -0.12), Vector3(-0.405, 1.47, -0.08)]
			hands = [Vector3(0.53, 1.75, -0.31), Vector3(-0.55, 1.69, -0.24)]
		Pose.CATCH:
			hips = Vector3(0, 0.16, 0.13)
			lean = Vector3(0.19, -0.1, -0.16)
			feet = [Vector3(0.175, 0.095, -0.59), Vector3(-0.15, 0.095, -0.68)]
			elbows = [Vector3(0.35, 0.51, -0.21), Vector3(-0.32, 0.42, 0.23)]
			hands = [Vector3(0.39, 0.56, -0.405), Vector3(-0.415, 0.10, 0.27)]
			knees = Vector3(0, 1, -0.18)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var hip := hips + Vector3(side * 0.092, -0.075, 0)
		var knee := Riders._joint(hip, feet[i], 0.425, 0.408, knees + Vector3.RIGHT * side * 0.14)
		var cloth := Models.fin(Color.WHITE, Models.TROUSERS, side)
		b.limb(hip, knee, feet[i], [0.0, 0.093, 0.096], [0.072, 0.078], [-0.016, 0.05, 0.057], cloth, cloth)
		_dress(b.s, _shoes[i], Transform3D(Basis.IDENTITY, feet[i]))
	b.prism(Transform3D(Basis.IDENTITY, hips), [[-0.12, 0.155, 0.08], [0.03, 0.16, 0.084]], Models.fin(Color.WHITE, Models.TROUSERS), 0.36)
	var chest := Transform3D(Basis.from_euler(lean), hips)
	_dress(b.s, _clothes_parts[seated], chest)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(side * 0.208, 0.41, 0.0)
		var sleeve := Models.fin(Color("#c6b8b3"), Models.PAINT)
		b.limb(sh, elbows[i], hands[i], [-0.036, 0.082, 0.079], [0.064, 0.066], [-0.01, 0.047, 0.05], sleeve, sleeve, true)
		var palm := Body.along(elbows[i], hands[i])
		palm.origin = hands[i]
		b.prism(palm, [[-0.027, 0.044, 0.05], [0.062, 0.047, 0.055], [0.098, 0, 0, -0.012]], Models.fin(SKIN))
		if i == 0:
			var grip := palm * Transform3D(Basis(Vector3.UP, 0.26), Vector3(0.018, 0.055, -0.047))
			b.block(grip, Vector3(0.0, 0.0, -0.015), Vector3(0.14, 0.19, 0.044), _look(Color("#55434a"), Look.BOARD))
			b.s.xform = grip
			b.s.quad(Vector3(-0.052, -0.069, -0.038), Vector3(0.052, -0.069, -0.038),
					Vector3(0.052, 0.063, -0.038), Vector3(-0.052, 0.063, -0.038),
					_look(CREAM, Look.BOARD), Vector3.FORWARD)
			b.s.xform = Transform3D.IDENTITY
	var head := Transform3D(Basis.from_euler(lean * 0.36), chest * Vector3(0, 0.532, -0.004))
	_dress(b.s, _head_parts, head)
	return b.s


## The cap, cloth and shoe facets are built once and moved with each pose in bulk.
static func _dress(to: Models.Shape, part: Models.Shape, frame: Transform3D) -> void:
	to.pos.append_array(frame * part.pos)
	to.nrm.append_array(Transform3D(frame.basis, Vector3.ZERO) * part.nrm)
	to.col.append_array(part.col)
	to.uv.append_array(part.uv)
	to.flip.append_array(part.flip)
	to.solid.append_array(part.solid)


static func _shoe(b: Body, side: float) -> void:
	var sole := Transform3D(Basis(Vector3.UP, -0.105 * side), Vector3.DOWN * 0.095)
	var rings := [[0.0, 0, 0], [0.0, 0.077, 0.148, -0.041],
			[0.07, 0.074, 0.139, -0.036], [0.128, 0.057, 0.09, 0.004], [0.128, 0, 0]]
	b.turned(sole, rings, 6, Models.fin(INK, Models.FIXED, side))


## The reflective rows share the vest and medic jacket. The everyday shirt covers them,
## since the existing shader only folds paint, fixed cloth and trousers with a look bit.
static func _clothes(b: Body, seated: bool) -> void:
	var chest := Transform3D.IDENTITY
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var reflective := Models.fin(Color("#c9c5ae"), Models.LIT_SIGN)
	var plain := _look(Color.WHITE, Look.VEST, Models.PAINT, false)
	var rings := [[-0.11, 0.232, 0.172], [0.052, 0.196, 0.114], [0.103, 0.195, 0.114],
			[0.193, 0.211, 0.125], [0.245, 0.225, 0.13], [0.434, 0.271, 0.147],
			[0.537, 0.103, 0.075]]
	b.turned(chest, [[-0.11, 0, 0], rings[0], rings[1]], 6, paint)
	b.turned(chest, [rings[2], rings[3]], 6, paint)
	b.turned(chest, [rings[4], rings[5], rings[6]], 6, paint)
	for i in [1, 3]:
		var low: Array = rings[i]
		var high: Array = rings[i + 1]
		b.turned(chest, [low, high], 6, reflective)
		b.turned(chest, [[low[0] - 0.002, low[1] + 0.003, low[2] + 0.003],
				[high[0] + 0.002, high[1] + 0.003, high[2] + 0.003]], 6, plain)
	# A cream shoulder stripe makes the medic's red jacket read from both approaches.
	b.turned(chest, [[0.389, 0.268, 0.148], [0.444, 0.263, 0.148]], 6, _look(CREAM, Look.MEDIC))
	var drop := 0.065 if seated else 0.33
	b.turned(chest, [[-drop, 0, 0], [-drop, 0.252, 0.165], [-0.04, 0.226, 0.139]],
			6, _look(Color("#eecec7"), Look.COAT, Models.PAINT))
	# The apron uses one broad front panel that tapers into the bib.
	b.prism(chest, [[-drop, 0, 0, -0.145], [-drop, 0.174, 0.04, -0.145],
			[0.33, 0.102, 0.039, -0.133], [0.36, 0, 0, -0.11]], _look(Color("#8fbd9b"), Look.APRON))


## Large hat shapes keep their crown and peak even at the far end of the approach.
static func _head(b: Body, head: Transform3D) -> void:
	b.prism(head, [[-0.035, 0.067, 0.062], [0.113, 0.057, 0.057]], Models.fin(SKIN))
	b.turned(head, [[0.052, 0, 0, -0.022], [0.076, 0.107, 0.108, -0.013],
			[0.201, 0.121, 0.115, 0.002], [0.249, 0, 0]], 6, Models.fin(SKIN))
	var crown := head * Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3(0, 0.211, 0.012))
	b.turned(crown, [[-0.029, 0.138, 0.133], [0.055, 0.133, 0.126],
			[0.101, 0, 0]], 6, Models.fin(HAIR))
	b.prism(head, [[-0.195, 0, 0, 0.077], [-0.195, 0.107, 0.055, 0.079],
			[0.207, 0.113, 0.071, 0.067]], _look(HAIR, Look.LONG_HAIR))
	b.turned(head, [[0.195, 0.179, 0.205, -0.028], [0.252, 0.151, 0.156],
			[0.319, 0.095, 0.102], [0.35, 0, 0]], 6, _look(Color.WHITE, Look.HELMET, Models.PAINT))
	b.turned(head, [[0.20, 0.141, 0.136], [0.29, 0.169, 0.149, -0.006],
			[0.324, 0, 0]], 6, _look(CREAM, Look.POLICE_CAP))
	_peak(b, head, Look.POLICE_CAP, INK)
	b.turned(head, [[0.196, 0.141, 0.13], [0.264, 0.136, 0.127],
			[0.315, 0, 0]], 6, _look(Color("#4e4853"), Look.CAP))
	_peak(b, head, Look.CAP, Color("#393743"))
	var tilt := head * Transform3D(Basis(Vector3.FORWARD, 0.21), Vector3(0.024, 0, 0.012))
	b.turned(tilt, [[0.225, 0.133, 0.124], [0.282, 0.179, 0.157],
			[0.343, 0, 0]], 8, _look(Color("#843f50"), Look.BERET))


static func _peak(b: Body, head: Transform3D, bit: Look, colour: Color) -> void:
	var brim := head * Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.208, -0.135))
	b.turned(brim, [[-0.021, 0, 0], [-0.021, 0.14, 0.104],
			[0.024, 0.136, 0.1], [0.024, 0, 0]], 6, _look(colour, bit))
