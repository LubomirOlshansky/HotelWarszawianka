extends RefCounted
## The web loop (2026-10-30): sends a MultiMesh's whole buffer (12 transform floats and 4 custom
## floats an instance) so it draws the same on every renderer. The Compatibility renderer (the
## web build's WebGL 2; Godot 4.7.2's gles3 scene.glsl) multiplies an instanced mesh's vertex
## COLOR by the instance colour even when the MultiMesh has no colours, and multimesh_set_buffer
## then leaves the custom data's raw bits in that slot: traffic and pedestrians came out green.
## There the MultiMeshes these feed carry colours too (all white), and each buffer is widened to
## 20 floats an instance on the way out. Mobile and Forward+ (the phone) pass straight through.

## True on the Compatibility renderer: prepare() adds colours and send() widens.
static var widen := RenderingServer.get_current_rendering_method() == "gl_compatibility"
static var _wide := PackedFloat32Array()


## Before `instance_count` is set (a MultiMesh with custom data and no colours).
static func prepare(mm: MultiMesh) -> void:
	if widen:
		mm.use_colors = true


## After `instance_count` is set, for a MultiMesh written instance by instance
## (set_instance_custom_data): its colour slots start unset, so they are made white.
static func whiten(mm: MultiMesh) -> void:
	if widen:
		for i in mm.instance_count:
			mm.set_instance_color(i, Color.WHITE)


## The rows of `buf` that draw anything, one after the other, for a set whose slots are mostly empty: an empty
## slot (all zeros) is folded to a point but its whole mesh still goes through the vertex shader. `order` is the
## caller's, kept between frames: a row keeps its place while it lives (actor.gdshader takes a walker's step from
## the instance's number), and the last row moves into a hole. Returns a whole
## buffer with those rows first; `order.size()` is the set's visible count.
static func living(buf: PackedFloat32Array, order: PackedInt32Array) -> PackedFloat32Array:
	var n := buf.size() / 16
	var known := PackedByteArray()
	known.resize(n)
	var i := 0
	while i < order.size():
		var row := order[i]
		if row < n and _drawn(buf, row):
			known[row] = 1
			i += 1
		else:
			order[i] = order[order.size() - 1]
			order.resize(order.size() - 1)
	for row in n:
		if known[row] == 0 and _drawn(buf, row):
			order.append(row)
	var out := PackedFloat32Array()
	for row in order:
		out.append_array(buf.slice(row * 16, row * 16 + 16))
	out.resize(buf.size())  # the renderer takes a whole buffer
	return out


static func _drawn(buf: PackedFloat32Array, row: int) -> bool:
	var b := row * 16
	return buf[b] != 0.0 or buf[b + 1] != 0.0 or buf[b + 2] != 0.0


## The whole buffer, 16 floats an instance, as the scripts write it. None for no instances: the renderer has no
## buffer for an empty MultiMesh and prints an error for each write to it.
static func send(rid: RID, buf: PackedFloat32Array) -> void:
	if buf.is_empty():
		return
	if not widen:
		RenderingServer.multimesh_set_buffer(rid, buf)
		return
	var n := buf.size() / 16
	if _wide.size() < n * 20:
		_wide.resize(n * 20)
		_wide.fill(1.0)  # the colour slots stay white
	elif _wide.size() > n * 20:
		_wide.resize(n * 20)
	for i in n:
		var a := i * 16
		var b := i * 20
		for k in 12:
			_wide[b + k] = buf[a + k]
		_wide[b + 16] = buf[a + 12]
		_wide[b + 17] = buf[a + 13]
		_wide[b + 18] = buf[a + 14]
		_wide[b + 19] = buf[a + 15]
	RenderingServer.multimesh_set_buffer(rid, _wide)
