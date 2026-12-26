extends RefCounted
## The drive's block models. Origins are at the waterline, +Z is forward.
## The scene uses these factories so a finished set can enter through the same source.

const Models := preload("res://scripts/models.gd")
const HULL := Color(0.32, 0.36, 0.36)
const PALE := Color(0.72, 0.74, 0.71)
const DARK := Color(0.17, 0.20, 0.21)
const ORANGE := Color(0.89, 0.42, 0.17)

static func _boxes(parts: Array, bob := false) -> Mesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for piece: Array in parts:
		Models.box(surface, piece[0], piece[1], piece[2], Models.FIXED, 1.0 if bob else 0.0)
	return surface.commit()


static func _object(parts: Array) -> Node3D:
	var node := MeshInstance3D.new()
	node.mesh = _boxes(parts)
	node.material_override = Models.material()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func boat(kind: String) -> Node3D:
	match kind:
		"kamil":
			return _object([[Vector3(0, 0.13, 0), Vector3(1.15, 0.65, 3.2), PALE],
				[Vector3(0, 0.56, -0.18), Vector3(0.65, 0.3, 1.35), DARK]])
		"zdzisiek":
			return _object([[Vector3(0, 0.25, 0), Vector3(2.85, 1.15, 6.8), HULL],
				[Vector3(0, 1.15, -0.8), Vector3(2.2, 0.8, 2.5), PALE]])
		"szymek":
			return _object([[Vector3(0, 0.1, 0), Vector3(2.4, 0.8, 6.6), PALE],
				[Vector3(0, 0.72, 0.01), Vector3(1.7, 0.48, 1.8), HULL]])
		_:
			return _object([[Vector3(0, 0.16, 0), Vector3(2.4, 0.8, 6.2), HULL],
				[Vector3(0, 0.61, 0.27), Vector3(1.85, 0.4, 1.6), PALE],
				[Vector3(0, 0.55, -2.82), Vector3(0.64, 0.65, 0.55), DARK]])


static func float_piece() -> Mesh:
	return _boxes([[Vector3(-0.57, 0.0, 0), Vector3(1.14, 0.65, 0.65), PALE],
		[Vector3(0.57, 0.0, 0), Vector3(1.14, 0.65, 0.65), ORANGE],
		[Vector3.ZERO, Vector3(2.4, 0.09, 0.09), DARK]], true)


static func pennant() -> Mesh:
	return _boxes([[Vector3(0, 0.66, 0), Vector3(0.055, 1.32, 0.055), DARK],
		[Vector3(0.25, 1.22, 0), Vector3(0.5, 0.25, 0.065), ORANGE]], true)


static func board(kind: String) -> Mesh:
	var parts: Array = [[Vector3(0, 1.3, 0), Vector3(0.13, 2.6, 0.13), DARK],
		[Vector3(0, 2.89, 0), Vector3(2.35, 1.42, 0.16), DARK]]
	var directions: Array = [1.0, -1.0] if kind == "fork" else [1.0 if kind == "left" else -1.0]
	for side: float in directions:
		var y := 2.87 if directions.size() == 1 else 2.87 + side * 0.26
		parts.append([Vector3(0, y, -0.1), Vector3(1.48, 0.15, 0.06), PALE])
		for k in 4:
			parts.append([Vector3(side * (0.73 - k * 0.1), y, -0.1), Vector3(0.13, 0.18 + k * 0.13, 0.07), PALE])
	return _boxes(parts)


static func sprat() -> Node3D:
	return _object([[Vector3.ZERO, Vector3(6, 0.8, 15), DARK],
		[Vector3(0, 2.15, 0), Vector3(4.3, 3.6, 12.4), PALE],
		[Vector3(0, 2.65, -6.4), Vector3(4.7, 1.0, 2.8), HULL],
		[Vector3(-2.19, 2.95, 4.3), Vector3(0.18, 0.65, 0.65), DARK],
		[Vector3(2.19, 2.95, 4.3), Vector3(0.18, 0.65, 0.65), DARK]])


static func jetty() -> Node3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.box(surface, Vector3(0, -0.36, 0), Vector3(6, 0.6, 7), DARK, Models.FIXED)
	surface.append_from(_boxes([[Vector3.ZERO, Vector3(6, 0.21, 7), HULL]]), 0,
			Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 0.28, 0)))
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	node.material_override = Models.material()
	return node


static func dredger() -> Node3D:
	return _object([[Vector3(0, 0.15, 0), Vector3(7, 1.3, 20), DARK],
		[Vector3(0, 2, -4), Vector3(4, 2.7, 6), HULL], [Vector3(0, 4, 2), Vector3(0.65, 6, 0.65), PALE],
		[Vector3(0, 6.65, 4), Vector3(0.65, 0.65, 6), PALE]])


static func water_tram() -> Node3D:
	return _object([[Vector3(0, 0.25, 0), Vector3(6, 1.25, 24), HULL],
		[Vector3(0, 1.85, -1), Vector3(4.9, 2.6, 17), PALE],
		[Vector3(0, 2.35, -1), Vector3(4.98, 0.65, 16.8), DARK]])


static func pontoon() -> Node3D:
	return _object([[Vector3(0, 0.2, 0), Vector3(5, 0.85, 18), HULL],
		[Vector3(0, 0.72, 0), Vector3(4.8, 0.22, 17.8), PALE]])


static func start_pontoon() -> Node3D:
	return _object([[Vector3(0, 0.26, 0), Vector3(6, 1, 11), HULL],
		[Vector3(0, 0.86, 0), Vector3(5.8, 0.22, 10.8), PALE],
		[Vector3(0, 2.03, 0), Vector3(0.65, 1.85, 0.45), DARK],
		[Vector3(0, 3.14, 0), Vector3(0.45, 0.42, 0.45), PALE]])


static func sandbank() -> Node3D:
	return _object([[Vector3(0.4, -0.1, 0), Vector3(4.2, 0.7, 24), HULL],
		[Vector3(0.6, 0.14, 1.0), Vector3(3.4, 0.7, 12), PALE],
		[Vector3(0.6, 0.64, 1.9), Vector3(0.5, 0.35, 0.9), DARK],
		[Vector3(-0.42, 0.64, 3.8), Vector3(0.5, 0.35, 0.9), DARK],
		[Vector3(0.5, 0.64, -1.8), Vector3(0.5, 0.35, 0.9), DARK]])
