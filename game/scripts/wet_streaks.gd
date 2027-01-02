class_name WetStreaks
extends MultiMeshInstance3D
## ADR-0036: the street lamps' reflections on the wet streets at night. One MultiMesh of flat cards
## (one draw call), one card per lamp near the view; wet_streaks.gdshader puts each at the lamp's
## mirror point for the camera's pitch and yaw and stretches it into a broken streak, on wet road and
## paving only, strongest over the standing water the surface map holds.
##
## Its data: every loaded sector's "wet_lamps" meta (map_builder.gd `_wet_lamp_records`: the lamp
## heads the sector owns, saved with the prebuilt scene, so both city paths read the same list; the
## whole city's map with --monolithic), fed by main.gd `_on_sector_ready` (during loading and once
## visible) and dropped when the root leaves the tree. main.gd calls `update` every frame with the
## camera, its focus, the shader's wetness and the night's lights_on; the cards are rebuilt only when
## the view moves or turns, the zoom or the loaded sectors change. Hidden (no draw call) unless the
## street is wet at night. The cap per quality tier is `Tiers.QUALITY` "streaks".

## Floats per lamp record: head x, y, z, the ground's height under it, colour r, g, b.
const STRIDE := 7
const RoadPosts := preload("res://scripts/road_posts.gd")
## Rebuild when the focus moves this far (m), the view turns this much (the forward's dot) or the
## zoom changes this share.
const MOVE := 12.0
const TURN := 0.999
const ZOOM := 0.05
## The wetness at which the shader starts fading in, shared with its material.
const WET_ONSET := 0.2
const LIGHTS_ONSET := 0.02

var cap := 256
var shown := 0
## The shown cards' feet and lamp heights (x, ground y, z, h), the same as the MultiMesh holds; kept
## because a headless run's MultiMesh stores nothing (check_wet_streaks reads these).
var feet := PackedVector4Array()
var _buf := PackedFloat32Array()  # the MultiMesh buffer: 12 transform + 4 custom floats a card
var _roots := {}  # instance id -> [root, PackedFloat32Array, bounds, hidden head offsets]
var _dirty := true
var _focus := Vector3(INF, 0.0, INF)
var _fwd := Vector3.ZERO
var _size := 0.0
var _viewport := Vector2.ZERO


func _init() -> void:
	name = "WetStreaks"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = 256
	mm.visible_instance_count = 0
	multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/wet_streaks.gdshader")
	mat.set_shader_parameter(&"wet_onset", WET_ONSET)
	mat.render_priority = 1  # after the post-process quad, as the car beams
	material_override = mat
	visible = false
	add_to_group(RoadPosts.DARK_GROUP)


## Register the lamp heads once and refresh their selection once the streamer shows the root.
func add_sector(root: Node3D) -> void:
	if root == null or not root.has_meta(&"wet_lamps"):
		return
	var id := root.get_instance_id()
	if _roots.has(id):
		if root.is_visible_in_tree():
			_dirty = true
		return
	var rec := root.get_meta(&"wet_lamps") as PackedFloat32Array
	if rec.size() / STRIDE > 0xFFFF or _roots.size() >= 0xFF:
		push_warning("wet_streaks: %s has too many lamps or sectors for the packed keys" % root.name)
		return
	_roots[id] = [root, rec, _bounds(rec), {}]
	if not root.tree_exiting.is_connected(_on_root_gone):
		root.tree_exiting.connect(_on_root_gone.bind(id), CONNECT_ONE_SHOT)
	_dirty = true


## A falling lamp's head should disappear from the reflection selection immediately.
func set_post_head_hidden(root: Node3D, offset: int, hidden: bool) -> void:
	var entry: Array = _roots.get(root.get_instance_id(), [])
	if entry.is_empty():
		return
	var heads: Dictionary = entry[3]
	if hidden:
		heads[offset] = true
	else:
		heads.erase(offset)
	_dirty = true


## Feet and heads, so the sector test covers every street elevation and lamp height.
func _bounds(rec: PackedFloat32Array) -> AABB:
	if rec.size() < STRIDE:
		return AABB()
	var box := AABB(Vector3(rec[0], rec[3], rec[2]), Vector3.ZERO)
	for i in range(0, rec.size() - STRIDE + 1, STRIDE):
		box = box.expand(Vector3(rec[i], rec[i + 3], rec[i + 2]))
		box = box.expand(Vector3(rec[i], rec[i + 1], rec[i + 2]))
	return box


## Whether a loaded street lamp's head hangs over the rectangle round `middle`: `half` m along `dir` and across
## it (its post is a short arm away, so the caller's rectangle allows for that).
func lamp_over(middle: Vector2, dir: Vector2, half: Vector2) -> bool:
	var reach := half.length()
	for entry: Array in _roots.values():
		var box: AABB = entry[2]
		if not Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(reach).has_point(middle):
			continue
		var rec: PackedFloat32Array = entry[1]
		var hidden: Dictionary = entry[3]
		for i in range(0, rec.size() - STRIDE + 1, STRIDE):
			if hidden.has(i):
				continue
			var x := rec[i] - middle.x
			if absf(x) < reach:
				var d := Vector2(x, rec[i + 2] - middle.y)
				if absf(d.dot(dir)) < half.x and absf(d.cross(dir)) < half.y:
					return true
	return false


func _on_root_gone(id: int) -> void:
	_roots.erase(id)
	_dirty = true


## The quality tier's cap (Tiers "streaks").
func set_cap(n: int) -> void:
	n = clampi(n, 0, 1024)
	if n == cap:
		return
	cap = n
	multimesh.instance_count = n
	multimesh.visible_instance_count = 0
	_dirty = true


## Every frame: show the cards when the street is wet at night, rebuild them when the view changed.
func update(cam: Camera3D, focus: Vector3, wet: float, lights: float) -> void:
	var on := cam != null and wet > WET_ONSET and lights > LIGHTS_ONSET and cap > 0
	if not on:
		visible = false
		return
	visible = true
	var fwd := -cam.global_transform.basis.z
	var size := cam.size if cam.projection == Camera3D.PROJECTION_ORTHOGONAL else 60.0
	var margin := _move(size)
	var moved := focus.distance_squared_to(_focus) > margin * margin
	var viewport := cam.get_viewport().get_visible_rect().size
	# Near the horizon a small tilt change zooms the footprint long before TURN fires.
	var zoomed := absf(size - _size) > _size * ZOOM or absf(fwd.y - _fwd.y) > absf(_fwd.y) * ZOOM
	if _dirty or moved or fwd.dot(_fwd) < TURN or zoomed or viewport != _viewport:
		_viewport = viewport
		_rebuild(cam, focus, fwd, size, margin)


## How far the focus may move before a rebuild: MOVE at the driving zoom, a tenth of the view when
## zoomed out (the reach holds the same margin, so no card goes missing in between).
func _move(size: float) -> float:
	return maxf(MOVE, size * 0.1)


## Limit for a near-horizontal camera below Promo's minimum pitch (audit #1512).
const GROUND_AHEAD := 600.0


## The `cap` lamps nearest the view's centre, inside the view's reach plus the farthest a lamp's
## streak lands from its foot. Sectors whose lamps all lie out of reach are skipped whole; the rest
## go into one packed key list (distance², sector slot, lamp), sorted natively only when there are
## more than `cap`; the cards are written to the MultiMesh in one buffer.
func _rebuild(cam: Camera3D, focus: Vector3, fwd: Vector3, size: float, margin: float) -> void:
	_dirty = false
	_focus = focus
	_fwd = fwd
	_size = size
	# The orthographic view projected onto a horizontal street. At Promo's lowest tilt
	# (5°) its height stretches by 11.5, while its width is unchanged.
	var camera := cam.get_camera_transform()
	var half_view := cam.get_camera_projection().get_viewport_half_extents()
	var tilt := maxf(-fwd.y, 0.08)
	var half_ground := Vector2(half_view.x, half_view.y / tilt) + Vector2.ONE * margin
	var side := Vector2(camera.basis.x.x, camera.basis.x.z)
	var forward := Vector2(side.y, -side.x)
	var shift := Vector2(fwd.x, fwd.z).length() / tilt
	# Start on the centre ray beside the focus, then intersect each lamp's own street.
	var limit := GROUND_AHEAD if -fwd.y < 0.08 else cam.far
	var origin := camera.origin + fwd * (focus - camera.origin).dot(fwd)
	var centre := Vector2(origin.x, origin.z)
	var reach := half_ground.length()
	var recs: Array[PackedFloat32Array] = []
	var keys := PackedInt64Array()
	for id in _roots:
		var entry: Array = _roots[id]
		if not is_instance_valid(entry[0]) or not (entry[0] as Node3D).is_visible_in_tree():
			continue
		var box: AABB = entry[2]
		var c := centre + forward * clampf((origin.y - box.get_center().y) * shift, -limit, limit)
		var height := maxf(box.size.y, 0.5)
		# Include the centre's travel across the sector's elevations and the longest card.
		var pad := reach + 0.5 * height * shift + _card_reach(height, shift)
		if not Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(pad).has_point(c):
			continue
		var slot := recs.size()
		if slot > 0xFF:
			break  # the packed key holds 256 sectors in reach; more (never seen) keeps the nearest found so far
		var rec: PackedFloat32Array = entry[1]
		recs.append(rec)
		var across_limit := half_ground.x + 0.55 + 0.06 * height
		var hidden: Dictionary = entry[3]
		for i in range(0, rec.size() - STRIDE + 1, STRIDE):
			if hidden.has(i):
				continue
			var delta := Vector2(rec[i], rec[i + 2]) - centre
			var across := delta.dot(side)
			if absf(across) > across_limit:
				continue
			var along := delta.dot(forward) - clampf((origin.y - rec[i + 3]) * shift, -limit, limit)
			var h := maxf(rec[i + 1] - rec[i + 3], 0.5)
			if along >= -half_ground.y - 0.8 and along <= half_ground.y + _card_reach(h, shift):
				var d := across * across + along * along
				keys.append((int(d) << 24) | (slot << 16) | (i / STRIDE))
	if keys.size() > cap:
		keys.sort()
	var n := mini(keys.size(), cap)
	feet.resize(n)
	if _buf.size() != multimesh.instance_count * 16:
		_buf.resize(multimesh.instance_count * 16)
		_buf.fill(0.0)
	var bounds := AABB()
	var tallest := 0.5
	for k in n:
		var key := keys[k]
		var rec := recs[(key >> 16) & 0xFF]
		var i := int(key & 0xFFFF) * STRIDE
		var y := rec[i + 3] + 0.06
		var height := rec[i + 1] - rec[i + 3]
		var h := maxf(height, 0.5)
		var foot := Vector3(rec[i], y, rec[i + 2])
		bounds = bounds.expand(foot) if k > 0 else AABB(foot, Vector3.ZERO)
		tallest = maxf(tallest, h)
		feet[k] = Vector4(rec[i], y, rec[i + 2], h)
		var o := k * 16
		_buf[o] = 1.0; _buf[o + 1] = 0.0; _buf[o + 2] = 0.0; _buf[o + 3] = rec[i]
		# The shader tests the same lamp-head position as the halo, then lowers the card to the road.
		_buf[o + 4] = 0.0; _buf[o + 5] = 1.0; _buf[o + 6] = 0.0; _buf[o + 7] = rec[i + 1]
		_buf[o + 8] = 0.0; _buf[o + 9] = 0.0; _buf[o + 10] = 1.0; _buf[o + 11] = rec[i + 2]
		_buf[o + 12] = rec[i + 4]; _buf[o + 13] = rec[i + 5]; _buf[o + 14] = rec[i + 6]; _buf[o + 15] = height
	multimesh.buffer = _buf
	multimesh.visible_instance_count = n
	shown = n
	custom_aabb = bounds.grow(_card_reach(tallest, shift)) if n > 0 else AABB()


## wet_streaks.gdshader: mirror displacement, full stretch and a bound on the half-width.
func _card_reach(h: float, shift: float) -> float:
	return h * shift + 3.8 + 1.5 * h + 0.55 + 0.06 * h
