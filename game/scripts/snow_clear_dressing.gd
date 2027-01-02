extends Node3D
## Temporary things around the plow job: a snowman, a chair saving a bay, and the slippered driver.
## The city's bollards get boxes for the duration of the job. The city already owns the lamp plinths.

const MdmSquare := preload("res://scripts/mdm_square.gd")
const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")

var _owner: MeshInstance3D


func setup(gags: Dictionary, ground: Callable, worksite: Rect2) -> void:
	var st := _surface()
	_snowman(st, _at(gags["snowman"], ground))
	_chair(st, _at(gags["chair"], ground))
	_mesh(st.commit())
	var person := _surface()
	Props.add_person(person, Transform3D.IDENTITY, Color("#a1474c"), Color("#93abbb"))
	for side: float in [-1.0, 1.0]:
		Models.box(person, Vector3(side * 0.11, 0.065, -0.09), Vector3(0.18, 0.13, 0.34), Color("#bd654e"))
	_owner = _mesh(person.commit())
	_owner.position = _at(gags["slippers"], ground)
	_owner.rotation.y = PI * 0.5
	_owner.hide()
	var body := StaticBody3D.new()
	body.set_meta(&"solid", &"landmark")
	add_child(body)
	var shape := CylinderShape3D.new()
	shape.radius = 0.22
	shape.height = 0.58
	for span: Array in MdmSquare.BOLLARD_SPANS:
		for i: int in int(span[2]):
			var p: Vector2 = (span[0] as Vector2).lerp(span[1], float(i) / maxi(1, int(span[2]) - 1))
			if worksite.has_point(p):
				var hit := CollisionShape3D.new()
				hit.shape = shape
				hit.position = Vector3(p.x, float(ground.call(p.x, p.y)) + shape.height * 0.5, p.y)
				body.add_child(hit)


func show_owner() -> void:
	_owner.show()


func reset() -> void:
	_owner.hide()


## One combined vertex-colour mesh for the two props, with the person hidden until heard.
func _mesh(mesh: ArrayMesh) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance


static func _surface() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(Models.material())
	return st


static func _at(pair: Array, ground: Callable) -> Vector3:
	return Vector3(float(pair[0]), float(ground.call(pair[0], pair[1])), float(pair[1]))


static func _snowman(st: SurfaceTool, at: Vector3) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 9
	sphere.rings = 3
	var arrays := sphere.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	st.set_color(Color("#e3f3fa"))
	st.set_uv(Vector2(Models.FIXED, 0.0))
	for ball: Vector2 in [Vector2(0.43, 0.51), Vector2(0.99, 0.39), Vector2(1.47, 0.29)]:
		var centre := at + Vector3.UP * ball.x
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			st.set_normal(normals[i])
			st.add_vertex(centre + vertices[i] * (ball.y * 2.0))
	var coal := Color("#283445")
	for x: float in [-0.1, 0.1]:
		Models.box(st, at + Vector3(x, 1.51, -0.255), Vector3.ONE * 0.055, coal)
	Models.box(st, at + Vector3(0, 1.44, -0.32), Vector3(0.065, 0.065, 0.19), Color("#ef8e40"))
	Models.box(st, at + Vector3(0, 1.2, 0), Vector3(0.62, 0.09, 0.62), Color("#aa3c4a"))


static func _chair(st: SurfaceTool, at: Vector3) -> void:
	var wood := Color("#ad7544")
	Models.box(st, at + Vector3(0, 0.49, 0), Vector3(0.49, 0.07, 0.5), wood)
	Models.box(st, at + Vector3(0, 0.83, 0.23), Vector3(0.49, 0.23, 0.05), wood)
	for x: float in [-0.21, 0.21]:
		Models.box(st, at + Vector3(x, 0.24, -0.21), Vector3(0.06, 0.48, 0.06), wood)
		Models.box(st, at + Vector3(x, 0.46, 0.21), Vector3(0.06, 0.92, 0.06), wood)
