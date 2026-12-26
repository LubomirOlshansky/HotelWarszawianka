extends RefCounted
## Indexed patches for the reel models. Each batch has one material and transform.
## Columns run in u, rows in v. By default du cross dv is the outside.
var p := PackedVector3Array()
var n := PackedVector3Array()
var uv := PackedVector2Array()
var ids := PackedInt32Array()
var bones := PackedInt32Array()
var weights := PackedFloat32Array()
var colors := PackedColorArray()


static func material(color: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	mat.metallic = metal
	return mat


static func shader(code: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = code
	return mat


func attach(parent: Node3D, label: String, mat: Material, pivot := Vector3.ZERO) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = p
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = ids
	if not bones.is_empty():
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
	if not colors.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = label
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = -pivot
	parent.add_child(mi)
	return mi


func grid(rows: Array, flip := false, wrap := false) -> void:
	var w: int = rows[0].size()
	var h := rows.size()
	for i in h:
		var row: PackedVector3Array = rows[i]
		var prev: PackedVector3Array = rows[maxi(i - 1, 0)]
		var next: PackedVector3Array = rows[mini(i + 1, h - 1)]
		for j in w:
			var l := j - 1 if j > 0 else (w - 2 if wrap else 0)
			var r := j + 1 if j < w - 1 else (1 if wrap else w - 1)
			var du := row[r] - row[l]
			var dv := next[j] - prev[j]
			# Collapsed rings at poles and corners still need a tangent.
			if du.length_squared() < 1e-16:
				du = next[r] - next[l] + prev[r] - prev[l]
			if dv.length_squared() < 1e-16:
				dv = next[r] - prev[r] + next[l] - prev[l]
			var normal := du.cross(dv).normalized()
			var a := p.size()
			p.append(row[j])
			n.append(-normal if flip else normal)
			uv.append(Vector2(float(j) / (w - 1), float(i) / (h - 1)))
			if j < w - 1 and i < h - 1:
				var b := a + (1 if flip else w)
				var d := a + (w if flip else 1)
				# A grid can shear considerably around an armhole or a
				# window corner. Split across the shorter diagonal there.
				var c := a + w + 1
				if row[j].distance_squared_to(next[j + 1]) > row[j + 1].distance_squared_to(next[j]):
					ids.append_array([a, b, d, b, c, d])
				else:
					ids.append_array([a, b, c, a, c, d])


func patch(cols: int, rows: int, point: Callable, flip := false, wrap := false) -> void:
	var net := []
	for i in rows + 1:
		var row := PackedVector3Array()
		for j in cols + 1:
			row.append(point.call(float(j) / cols, float(i) / rows))
		net.append(row)
	grid(net, flip, wrap)


static func perpendicular(axis: Vector3) -> Vector3:
	return (Vector3.UP if absf(axis.y) < 0.95 else Vector3.BACK).cross(axis).normalized()


## Parallel transport keeps trim from twisting at steep corners.
func tube(path: PackedVector3Array, radius: float, sides := 10, capped := true) -> void:
	var net := []
	var closed := path[0].is_equal_approx(path[-1])
	var x := perpendicular(path[0].direction_to(path[1]))
	for i in path.size():
		var a := path[i - 1] if i else (path[-2] if closed else path[0])
		var b := path[i + 1] if i + 1 < path.size() else (path[1] if closed else path[-1])
		var axis := a.direction_to(b)
		if axis.is_zero_approx():
			continue
		if absf(x.dot(axis)) > 0.999:
			x = perpendicular(axis)
		var y := axis.cross(x).normalized()
		x = y.cross(axis)
		var ring := PackedVector3Array()
		for k in sides + 1:
			var t := TAU * k / sides
			ring.append(path[i] + radius * (x * cos(t) + y * sin(t)))
		net.append(ring)
	if closed:
		net[-1] = net[0]
	grid(net, false, true)
	if capped and not closed:
		for end: int in [0, -1]:
			var cap := PackedVector3Array()
			cap.resize(sides + 1)
			cap.fill(path[end])
			grid([net[end], cap], end == 0, true)


## (distance along axis, radius), progressing from the far side to the near face.
func turn(at: Vector3, axis: Vector3, section: Array, sides := 64, stretch := 1.0) -> void:
	var x := perpendicular(axis)
	var y := axis.cross(x)
	var net := []
	for s: Vector2 in section:
		var ring := PackedVector3Array()
		for k in sides + 1:
			var a := TAU * k / sides
			ring.append(at + axis * s.x + (x * cos(a) * stretch + y * sin(a)) * s.y)
		net.append(ring)
	grid(net, false, true)


static func spow(x: float, power: float) -> float:
	return signf(x) * pow(absf(x), power) if absf(x) > 1e-7 else 0.0


func cushion(at: Vector3, radii: Vector3, power := 0.32, rotation := Basis.IDENTITY) -> void:
	patch(40, 20, func(u: float, v: float) -> Vector3:
		var a := PI * (v - 0.5)
		var r := spow(cos(a), power)
		var d := Vector3(spow(sin(TAU * u), power) * r, spow(sin(a), power), spow(cos(TAU * u), power) * r)
		return at + rotation * (radii * d), false, true)
