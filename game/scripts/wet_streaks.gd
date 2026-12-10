class_name WetStreaks
extends MultiMeshInstance3D
## ADR-0035: the street lamps' reflections on the wet streets at night. One MultiMesh of flat cards
## (one draw call), one card per lamp near the view; wet_streaks.gdshader puts each at the lamp's
## mirror point for the camera's pitch and yaw and stretches it into a broken streak, on wet road and
## paving only, strongest over the standing water the surface map holds.
##
## Its data: every loaded sector's "wet_lamps" meta (map_builder.gd `_wet_lamp_records`: the lamp
## heads the sector owns, saved with the prebuilt scene, so both city paths read the same list; the
## whole city's map with --monolithic), fed by main.gd `_on_sector_ready` (twice a sector: once is
## enough) and dropped when the root leaves the tree. main.gd calls `update` every frame with the
## camera, its focus, the weather's wetness and the night's lights_on; the cards are rebuilt only when
## the view moves or turns, the zoom or the loaded sectors change. Hidden (no draw call) unless the
## street is wet at night. The cap per quality tier is `Tiers.QUALITY` "streaks".

## Floats per lamp record: head x, y, z, the ground's height under it, colour r, g, b.
const STRIDE := 7
## Rebuild when the focus moves this far (m), the view turns this much (the forward's dot) or the
## zoom changes this share.
const MOVE := 12.0
const TURN := 0.999
const ZOOM := 0.05
## Shown from this wetness and lights_on up (the shader fades in continuously above it).
const SHOW := 0.02

var cap := 256
var shown := 0
## The shown cards' feet and lamp heights (x, ground y, z, h), the same as the MultiMesh holds; kept
## because a headless run's MultiMesh stores nothing (check_wet_streaks reads these).
var feet := PackedVector4Array()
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
	mat.render_priority = 1  # after the post-process quad, as the car beams
	material_override = mat
	visible = false


## A sector is in: its lamp heads join the list (the same root twice is once).
func add_sector(root: Node) -> void:
	if root == null or not root.has_meta(&"wet_lamps"):
		return
	var id := root.get_instance_id()
	if _roots.has(id):
		return
	_roots[id] = [root, root.get_meta(&"wet_lamps") as PackedFloat32Array]
	if not root.tree_exiting.is_connected(_on_root_gone):
		root.tree_exiting.connect(_on_root_gone.bind(id), CONNECT_ONE_SHOT)
	_dirty = true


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
	var on := cam != null and wet > SHOW and lights > SHOW and cap > 0
	if not on:
		visible = false
		return
	visible = true
	var fwd := -cam.global_transform.basis.z
	var size := cam.size if cam.projection == Camera3D.PROJECTION_ORTHOGONAL else 60.0
	var moved := Vector2(focus.x - _focus.x, focus.z - _focus.z).length() > MOVE
	if _dirty or moved or fwd.dot(_fwd) < TURN or absf(size - _size) > _size * ZOOM:
		_rebuild(focus, fwd, size)


## The `cap` lamps nearest the view's centre, inside the view's reach plus the farthest a lamp's
## streak lands from its foot, nearest first (a stable order, so a card does not jump).
func _rebuild(focus: Vector3, fwd: Vector3, size: float) -> void:
	_dirty = false
	_focus = focus
	_fwd = fwd
	_size = size
	var shift := minf(10.0 * Vector2(fwd.x, fwd.z).length() / maxf(-fwd.y, 0.08), 70.0)
	var reach := size * 1.1 + shift + 12.0
	var c := Vector2(focus.x, focus.z)
	var near: Array = []  # [distance², record array, index]
	for id in _roots:
		var entry: Array = _roots[id]
		if not is_instance_valid(entry[0]) or not (entry[0] as Node3D).is_visible_in_tree():
			continue
		var rec: PackedFloat32Array = entry[1]
		for i in range(0, rec.size() - STRIDE + 1, STRIDE):
			var d := c.distance_squared_to(Vector2(rec[i], rec[i + 2]))
			if d < reach * reach:
				near.append([d, rec, i])
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var n := mini(near.size(), cap)
	feet.resize(n)
	for k in n:
		var rec: PackedFloat32Array = near[k][1]
		var i: int = near[k][2]
		var h := maxf(rec[i + 1] - rec[i + 3], 0.5)
		feet[k] = Vector4(rec[i], rec[i + 3] + 0.06, rec[i + 2], h)
		multimesh.set_instance_transform(k, Transform3D(Basis(), Vector3(rec[i], rec[i + 3] + 0.06, rec[i + 2])))
		multimesh.set_instance_custom_data(k, Color(rec[i + 4], rec[i + 5], rec[i + 6], h))
	multimesh.visible_instance_count = n
	shown = n
	custom_aabb = AABB(Vector3(c.x - reach - 80.0, focus.y - 60.0, c.y - reach - 80.0),
			Vector3(2.0 * (reach + 80.0), 140.0, 2.0 * (reach + 80.0)))
