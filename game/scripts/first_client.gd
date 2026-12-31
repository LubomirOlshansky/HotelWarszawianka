extends MeshInstance3D
## Borys waits beside the filmed first delivery. One skinned actor mesh, with only the raised
## glove and sleeve turning at the elbow. Jobs owns the order and tells him when the ring moves.
## See docs/landmarks/specs/swieto30.md.

const Models := preload("res://scripts/models.gd")
const PAVILION_SPOT := Vector2(-1200.4, -96.65)
const APPROACH := Vector2(-0.951, 0.309)
const ELBOW := Vector3(-0.296, 1.275, 0.095)
const COAT := Color("#242229")
const GLOVE := Color("#fff4dc")
const SKIN := Color("#d6a78a")
const SCARF := Color("#ffd21f")
const HAIR := Color("#aeadac")
const GLASSES := Color("#c83230")

## SoftThings owns the current parking layout, including cars the player has pushed.
var parking: Node
var handed_over := false
var _age := 0.0
var _wave := Skeleton3D.new()
var _home := Vector3.ZERO


func _ready() -> void:
	# One stationary bone holds the body. The forearm has its own pivot in the same surface.
	_wave.name = "Elbow"
	add_child(_wave)
	_wave.add_bone("body")
	_wave.add_bone("sleeve")
	_wave.set_bone_parent(1, 0)
	_wave.set_bone_rest(1, Transform3D(Basis.IDENTITY, ELBOW))
	_wave.reset_bone_poses()
	skeleton = NodePath("Elbow")
	skin = _wave.create_skin_from_rest_transforms()
	mesh = _make_mesh()
	material_override = Models.material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scale = Vector3.ONE * 1.35


## The original ring uses the surveyed gap in the bays. A moved ring uses the new road's right side.
func place(map: Node3D, ring: Vector3, heading := APPROACH, original := false) -> void:
	_home = ring
	var right := Vector2(-heading.y, heading.x)
	var at := PAVILION_SPOT if original else Vector2(ring.x, ring.z) + heading * 4.0 + right * 3.2
	var pos := Vector3(at.x, map.terrain_height(at.x, at.y), at.y)
	if parking != null:
		# Try the original spot first, then the pavement immediately around it.
		const BODY := Vector3(1.1, 2.4, 1.1)
		for shift: Vector2 in [Vector2.ZERO, heading * 2.0, -heading * 2.0, right * 2.0, right * 3.5]:
			var x := at + shift
			var foot: float = map.terrain_height(x.x, x.y)
			var centre := Vector3(x.x, foot + BODY.y * 0.5, x.y)
			if parking.overlaps_car_box(Transform3D(Basis.IDENTITY, centre), BODY):
				continue
			if shift != Vector2.ZERO and map.top_height(x.x, x.y, 0.5) > foot + 0.5:
				continue
			pos = Vector3(x.x, foot, x.y)
			break
	global_position = pos
	rotation.y = atan2(-heading.x, -heading.y)


## True once the player has left the delivered exhibit behind. While at a distance, only check
## range. There are no mesh updates or skeleton poses until the car is within waving distance.
func step(dt: float, car_at: Vector3) -> bool:
	var offset := car_at - global_position
	var distance_sq := offset.x * offset.x + offset.z * offset.z
	if handed_over:
		var away := car_at - _home
		return away.x * away.x + away.z * away.z > 40.0 * 40.0
	if distance_sq < 90.0 * 90.0:
		_age += dt
		if distance_sq > 0.25:
			rotation.y = atan2(offset.x, offset.z)
		_wave.set_bone_pose_rotation(1, Quaternion(Vector3.BACK, sin(_age * 3.3) * 0.18))
	return false


func _make_mesh() -> ArrayMesh:
	var shape := Models.Shape.new()
	var coat := Models.fin(COAT)
	var glove := Models.fin(GLOVE)
	for x: float in [-0.105, 0.105]:
		shape.box(Vector3(x, 0.077, 0.052), Vector3(0.168, 0.154, 0.31), coat)
		shape.box(Vector3(x, 0.423, 0.0), Vector3(0.153, 0.68, 0.16), Models.fin(COAT.lightened(0.07)))
	shape.box(Vector3(0.0, 0.955, 0.0), Vector3(0.423, 0.95, 0.245), coat, true)
	shape.box(Vector3(0.0, 1.372, 0.107), Vector3(0.15, 0.25, 0.095), glove)
	shape.box(Vector3(0.0, 1.466, 0.015), Vector3(0.154, 0.18, 0.167), glove)
	# The banana-yellow scarf: a black coat alone was lost against the parked cars and the hedge.
	var scarf := Models.fin(SCARF)
	shape.box(Vector3(0.0, 1.452, 0.02), Vector3(0.27, 0.11, 0.25), scarf)
	shape.box(Vector3(0.075, 1.16, 0.142), Vector3(0.11, 0.56, 0.05), scarf)
	shape.box(Vector3(0.235, 1.153, 0.008), Vector3(0.122, 0.451, 0.14), coat)
	shape.box(Vector3(0.235, 0.918, 0.025), Vector3(0.095, 0.116, 0.111), Models.fin(SKIN))
	shape.xform = Transform3D(Basis(Vector3.RIGHT, -0.41), Vector3(-0.25, 1.316, 0.04))
	shape.box(Vector3.ZERO, Vector3(0.13, 0.155, 0.205), coat)
	shape.xform = Transform3D.IDENTITY

	_head(shape)
	var arm := shape.pos.size()
	shape.xform = Transform3D(Basis(Vector3.BACK, 0.37), ELBOW)
	shape.box(Vector3(0.0, 0.107, 0.0), Vector3(0.115, 0.25, 0.119), coat)
	shape.box(Vector3(0.0, 0.263, 0.015), Vector3(0.118, 0.16, 0.075), glove)
	shape.box(Vector3(0.069, 0.236, 0.021), Vector3(0.041, 0.084, 0.061), glove)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in shape.pos.size():
		surface.set_normal(shape.nrm[i])
		surface.set_color(shape.col[i])
		surface.set_uv(shape.uv[i])
		surface.set_bones(PackedInt32Array([int(i >= arm), 0, 0, 0]))
		surface.set_weights(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
		surface.add_vertex(shape.pos[i])
	surface.index()
	return surface.commit()


## Faceted hair and face, with two round red spectacle rims proud of the cheeks.
func _head(shape: Models.Shape) -> void:
	const SIDES := 8
	var skin_tone := Models.fin(SKIN)
	var hair_tone := Models.fin(HAIR)
	var chin := Vector3(0.0, 1.505, 0.016)
	var crown := Vector3(0.0, 1.785, 0.003)
	for i in SIDES:
		var a := TAU * (i + 0.5) / SIDES
		var b := a + TAU / SIDES
		var p := Vector3(cos(a) * 0.119, 0.0, sin(a) * 0.12)
		var q := Vector3(cos(b) * 0.119, 0.0, sin(b) * 0.12)
		var cheeks := Vector3(0.0, 1.59, 0.006)
		var temple_p := p + Vector3(0.0, 1.73 if p.z > 0.0 else 1.67, 0.002)
		var temple_q := q + Vector3(0.0, 1.73 if q.z > 0.0 else 1.67, 0.002)
		shape.quad(chin + p * 0.65, chin + q * 0.65, cheeks + q, cheeks + p, skin_tone, p + q)
		shape.quad(cheeks + p, cheeks + q, temple_q, temple_p, skin_tone, p + q)
		shape.quad(temple_p, temple_q, crown + q * 0.75, crown + p * 0.75, hair_tone, p + q)
		shape.tri(crown + p * 0.75, crown + q * 0.75, crown, hair_tone, Vector3.UP)
	shape.box(Vector3(0.0, 1.607, 0.129), Vector3(0.034, 0.041, 0.045), skin_tone)
	var rims := Models.fin(GLASSES)
	var lens := Models.fin(Color("#514046"))
	for x: float in [-0.061, 0.061]:
		var c := Vector3(x, 1.663, 0.128)
		for i in SIDES:
			var a := Vector3(cos(TAU * i / SIDES), sin(TAU * i / SIDES), 0.0)
			var b := Vector3(cos(TAU * (i + 1) / SIDES), sin(TAU * (i + 1) / SIDES), 0.0)
			shape.quad(c + a * 0.054, c + b * 0.054, c + b * 0.033, c + a * 0.033, rims, Vector3.BACK)
			shape.tri(c, c + a * 0.033, c + b * 0.033, lens, Vector3.BACK)
	shape.box(Vector3(0, 1.669, 0.13), Vector3(0.033, 0.018, 0.008), rims)
