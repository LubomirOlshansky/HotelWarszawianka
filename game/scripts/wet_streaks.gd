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
var _roots := {}  # instance id -> [root, PackedFloat32Array]
var _dirty := true
var _focus := Vector3(INF, 0.0, INF)
var _fwd := Vector3.ZERO
var _size := 0.0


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
	_roots[id] = [root, rec, _bounds(rec)]
	if not root.tree_exiting.is_connected(_on_root_gone):
		root.tree_exiting.connect(_on_root_gone.bind(id), CONNECT_ONE_SHOT)
	_dirty = true


## The lamps' extent on the ground (x, z), to skip a sector out of reach whole.
func _bounds(rec: PackedFloat32Array) -> Rect2:
	if rec.size() < STRIDE:
		return Rect2(Vector2(INF, INF), Vector2.ZERO)
	var box := Rect2(rec[0], rec[2], 0.0, 0.0)
	for i in range(0, rec.size() - STRIDE + 1, STRIDE):
		box = box.expand(Vector2(rec[i], rec[i + 2]))
	return box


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
	if _dirty or moved or fwd.dot(_fwd) < TURN or absf(size - _size) > _size * ZOOM:
		_rebuild(cam, focus, fwd, size, margin)


## How far the focus may move before a rebuild: MOVE at the driving zoom, a tenth of the view when
## zoomed out (the reach holds the same margin, so no card goes missing in between).
func _move(size: float) -> float:
	return maxf(MOVE, size * 0.1)


## How far ahead of the focus the view's ground centre may sit (`_rebuild`).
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
	var shift := minf(10.0 * Vector2(fwd.x, fwd.z).length() / maxf(-fwd.y, 0.08), 70.0)
	var reach := size * 1.1 + shift + margin
	var r2 := reach * reach
	# The centre ray reaches street level well ahead of an elevated focus.
	var origin := cam.get_camera_transform().origin
	var ground := origin - fwd * (origin.y / fwd.y) if origin.y >= 0.0 and fwd.y < -0.001 else focus
	# A near-flat pitch would put that point kilometres away and stretch the reach and the culling box
	# with it (audit #1512): it stays within GROUND_AHEAD of the focus (the heli at 300 m needs ~520 m).
	var ahead := Vector2(ground.x - focus.x, ground.z - focus.z)
	if ahead.length() > GROUND_AHEAD:
		ahead = ahead.normalized() * GROUND_AHEAD
		ground = Vector3(focus.x + ahead.x, 0.0, focus.z + ahead.y)
	var c := Vector2(ground.x, ground.z)
	var recs: Array[PackedFloat32Array] = []
	var keys := PackedInt64Array()
	for id in _roots:
		var entry: Array = _roots[id]
		if not is_instance_valid(entry[0]) or not (entry[0] as Node3D).is_visible_in_tree():
			continue
		var box: Rect2 = entry[2]
		if box.grow(reach).has_point(c) == false:
			continue
		var slot := recs.size()
		if slot > 0xFF:
			break  # the packed key holds 256 sectors in reach; more (never seen) keeps the nearest found so far
		var rec: PackedFloat32Array = entry[1]
		recs.append(rec)
		for i in range(0, rec.size() - STRIDE + 1, STRIDE):
			var d := c.distance_squared_to(Vector2(rec[i], rec[i + 2]))
			if d < r2:
				keys.append((int(d) << 24) | (slot << 16) | (i / STRIDE))
	if keys.size() > cap:
		keys.sort()
	var n := mini(keys.size(), cap)
	feet.resize(n)
	if _buf.size() != multimesh.instance_count * 16:
		_buf.resize(multimesh.instance_count * 16)
		_buf.fill(0.0)
	for k in n:
		var key := keys[k]
		var rec := recs[(key >> 16) & 0xFF]
		var i := int(key & 0xFFFF) * STRIDE
		var y := rec[i + 3] + 0.06
		var h := maxf(rec[i + 1] - rec[i + 3], 0.5)
		feet[k] = Vector4(rec[i], y, rec[i + 2], h)
		var o := k * 16
		_buf[o] = 1.0; _buf[o + 1] = 0.0; _buf[o + 2] = 0.0; _buf[o + 3] = rec[i]
		_buf[o + 4] = 0.0; _buf[o + 5] = 1.0; _buf[o + 6] = 0.0; _buf[o + 7] = y
		_buf[o + 8] = 0.0; _buf[o + 9] = 0.0; _buf[o + 10] = 1.0; _buf[o + 11] = rec[i + 2]
		_buf[o + 12] = rec[i + 4]; _buf[o + 13] = rec[i + 5]; _buf[o + 14] = rec[i + 6]; _buf[o + 15] = h
	multimesh.buffer = _buf
	multimesh.visible_instance_count = n
	shown = n
	custom_aabb = AABB(Vector3(c.x - reach - 80.0, ground.y - 60.0, c.y - reach - 80.0),
			Vector3(2.0 * (reach + 80.0), 140.0, 2.0 * (reach + 80.0)))
