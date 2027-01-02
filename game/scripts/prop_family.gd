extends RefCounted
## One mesh of up to four props for a scene's single draw (models.gd `family`), packed in whole arrays instead of
## vertex by vertex through a SurfaceTool: a scene's kit is built while the game loads, and this is most of its time.

const Models := preload("res://scripts/models.gd")


## Props that share nothing. In each slot one prop stands and the others are folded to the ground.
static func apart(parts: Array[Models.Shape]) -> ArrayMesh:
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	var uv := PackedVector2Array()
	var visible: Array[PackedFloat32Array] = []
	var hidden: Array[PackedFloat32Array] = []
	for i in parts.size():
		var part := parts[i]
		var points := part.pos
		var ns := part.nrm
		var show := PackedFloat32Array()
		var hide := PackedFloat32Array()
		var collapsed := PackedVector3Array()
		show.resize(points.size() * 4)
		hide.resize(show.size())
		collapsed.resize(points.size())
		positions.append_array(points if i == 0 else collapsed)
		normals.append_array(ns)
		colours.append_array(part.col)
		for finish: Vector2 in part.uv:
			uv.append(finish + Vector2(Models.MORPH, 0))
		var previous := Vector3.ZERO
		var packed := 0.0
		for j in points.size():
			var p := points[j]
			var n := ns[j]
			if n != previous:
				packed = Models._pack_normal(n)
				previous = n
			var k := j * 4
			show[k] = p.x
			show[k + 1] = p.y
			show[k + 2] = p.z
			show[k + 3] = packed
		visible.append(show)
		hidden.append(hide)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var format := 0
	for ch in 3:
		var pose := ch + 1 if ch + 1 < parts.size() else 0
		var channel := PackedFloat32Array()
		for i in parts.size():
			channel.append_array(visible[i] if i == pose else hidden[i])
		arrays[Mesh.ARRAY_CUSTOM0 + ch] = channel
		format |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	return _indexed(arrays, format)


## Shapes that already line up triangle for triangle; a triangle that isn't `solid` in a shape is folded there.
static func aligned(shapes: Array) -> ArrayMesh:
	var base: Models.Shape = shapes[0]
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = base.pos
	arrays[Mesh.ARRAY_NORMAL] = base.nrm
	arrays[Mesh.ARRAY_COLOR] = base.col
	var uv := base.uv.duplicate()
	for i in uv.size():
		uv[i] += Vector2(Models.MORPH, 0)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	for i in range(1, 4):
		var shape: Models.Shape = shapes[i]
		var data := PackedFloat32Array()
		data.resize(shape.pos.size() * 4)
		for t in shape.solid.size():
			if shape.solid[t] == 0:
				continue
			var v := t * 3
			var normal := Models._pack_normal(shape.nrm[v])
			for k in range(v, v + 3):
				var p := shape.pos[k]
				var o := k * 4
				data[o] = p.x
				data[o + 1] = p.y
				data[o + 2] = p.z
				data[o + 3] = normal
		arrays[Mesh.ARRAY_CUSTOM0 + i - 1] = data
	var flags := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
			| Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
			| Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
	return _indexed(arrays, flags)


## The corners that triangles share are kept once: a third less memory for the same picture.
static func _indexed(arrays: Array, format: int) -> ArrayMesh:
	var loose := ArrayMesh.new()
	loose.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
	var st := SurfaceTool.new()
	st.create_from(loose, 0)
	st.index()
	return st.commit(null, format)
