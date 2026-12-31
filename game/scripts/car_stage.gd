extends SubViewportContainer
## One private world and the room mock's gift camera. The UI frames the tray with a lens shift.
## Only a drag turns the display car. The room and car render only over the paused city.

const Models := preload("res://scripts/models.gd")
const Room := preload("res://scripts/garage_room.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const CAM_EYE := Vector3(1.0, 2.25, 9.0)
const CAM_AT := Vector3(0.75, 0.1, 0.0)
const CAM_FOV := 33.0
const START_YAW := PI + 0.85
const WALL_TOP := Vector3(0.0, 5.1, Room.Z)
const DRAG_TURN := 0.012

## --garage-log: how long the opening and each LOG_FRAMES frames on the screen took.
const LOG_FRAMES := 300

var mode := "garage"
var _log_last := 0
var _log_first := true
var _log_ms := PackedFloat32Array()
var _cam: Camera3D
var _vp: SubViewport
var _world: Node3D
var _mirek: MeshInstance3D
var _neon_sign: MeshInstance3D
var _car_root: Node3D
var _mirror_root: Node3D
var _body: MeshInstance3D
var _mirror: MeshInstance3D
var _toy: MeshInstance3D
var _toy_head: MeshInstance3D
var _glow_pad: MeshInstance3D
var _yaw := START_YAW
var _mouse_drag := false
var _touch := -1
var _limit := INF
var _min_x := 0.0
var _top := 0.0
var _low := false
var _body_profile := PackedVector3Array()
var _toy_profile := PackedVector3Array()
var _kind := ""
var _paint := Color.WHITE
var _stripe := Color.WHITE
var _wing := false
var _roof := ""
var _neon := false
var _rich := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	visibility_changed.connect(_update_mode)
	resized.connect(_frame_car)
	_build_world()


func _process(_dt: float) -> void:
	_update_mode()
	if _log_last > 0:
		_log_frame()


## Log from `began` (µs), the moment the screen was asked for.
func log_from(began: int) -> void:
	_log_last = began
	_log_first = true
	_log_ms.clear()


func _log_frame() -> void:
	var now := Time.get_ticks_usec()
	_log_ms.append((now - _log_last) * 0.001)
	_log_last = now
	if _log_first and _log_ms.size() == 5:
		_log_first = false
		print("garage stage: opened, first frames %s ms" % ", ".join(Array(_log_ms).map(func(ms: float) -> String: return "%.1f" % ms)))
		_log_ms.clear()
	elif _log_ms.size() == LOG_FRAMES:
		var sorted := _log_ms.duplicate()
		sorted.sort()
		print("garage stage: %d frames, p50 %.1f p95 %.1f max %.1f ms, %d draws" % [LOG_FRAMES, sorted[LOG_FRAMES / 2],
				sorted[LOG_FRAMES * 95 / 100], sorted[-1],
				RenderingServer.viewport_get_render_info(_vp.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
				RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
		_log_ms.clear()


func _update_mode() -> void:
	var on := is_visible_in_tree() and get_tree().paused
	var update := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if _vp.render_target_update_mode != update:
		_vp.render_target_update_mode = update
	set_process(is_visible_in_tree())
	if not on:
		_log_last = 0
		_mouse_drag = false
		_touch = -1


func set_mode(value: String) -> void:
	mode = value
	if _rich != Models.rich_road:
		_world.free()
		_kind = ""
		_build_world()
	show_mirek(true)
	_yaw = START_YAW
	_turn()


## Mirek stands by the door of his workshop under his neon. He steps aside when the car's numbers take
## his place, and the neon goes with him, because the tabs would cut through its letters.
func show_mirek(on: bool) -> void:
	_mirek.visible = on and mode != "mine"
	_neon_sign.visible = _mirek.visible


func _build_world() -> void:
	_rich = Models.rich_road
	_vp.msaa_3d = Viewport.MSAA_2X if _rich else Viewport.MSAA_DISABLED
	_world = Node3D.new()
	_vp.add_child(_world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#15131c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b3a9c9")
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	_world.add_child(we)
	_cam = Camera3D.new()
	_cam.fov = CAM_FOV
	_world.add_child(_cam)
	_cam.look_at_from_position(CAM_EYE, CAM_AT)
	_cam.current = true

	var key := DirectionalLight3D.new()
	key.light_color = Color("#ffe3bd")
	key.light_energy = 1.25
	key.light_specular = 0.35
	key.rotation_degrees = Vector3(-50, -22, 0)
	key.shadow_enabled = false
	_world.add_child(key)

	var baked := _coloured(1.0, 0.0)
	baked.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var room := Room.build(_rich)
	_mesh(_world, room[0], baked)
	_mirek = _mesh(_world, room[1], baked)
	_neon_sign = _mesh(_world, room[2], baked)
	_mirror_root = null
	_mirror = null
	if _rich:
		var glass := _coloured(0.55, 0.5)
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.albedo_color.a = 0.84
		_mesh(_world, Room.mirror_cover(), glass)
		_mirror_root = Node3D.new()
		_mirror_root.position = Vector3(Room.CAR_AT.x, Room.PAD_Y - 0.006, Room.CAR_AT.z)
		_mirror_root.scale = Vector3(1.0, -1.0, 1.0)
		_world.add_child(_mirror_root)
		_mirror = _mesh(_mirror_root, null, _coloured(0.45, 0.4))

	_car_root = Node3D.new()
	_car_root.position = Room.CAR_AT
	_world.add_child(_car_root)
	_body = _mesh(_car_root, null, _coloured(0.30, 0.7))
	_mesh(_car_root, null, _flat(Color("#fff6d8")))
	_mesh(_car_root, null, _flat(Color("#ff3a2a")))
	_mesh(_car_root, null, _body.material_override).position.y = Models.SPOILER_LIFT
	_pad(_car_root, Color(0.01, 0.01, 0.02, 0.67), Vector2(3.0, 4.6), 0.002)
	_glow_pad = _pad(_car_root, Color(UiKit.NEON_CYAN, 0.76), Vector2(3.5, 5.2), 0.005, true)
	_toy = null
	_toy_head = null


func set_car(kind: String, paint: Color, stripe: Color, wing := false, neon := false, roof := "") -> void:
	_neon = neon
	_glow_pad.visible = neon
	if kind == _kind and paint == _paint and stripe == _stripe and wing == _wing and roof == _roof:
		return
	_kind = kind
	_paint = paint
	_stripe = stripe
	_wing = wing
	_roof = roof
	var coat := Models.fin(_paint, Models.HERO, 1.0)
	var meshes := Models.player_meshes(coat, Models.fin(_stripe, Models.HERO, 0.3), _kind, _wing, _rich, _roof)
	for i in 3:
		(_car_root.get_child(i) as MeshInstance3D).mesh = meshes[i]
	var spoiler := _car_root.get_child(3) as MeshInstance3D
	spoiler.mesh = Models.tt_spoiler(coat) if kind == "player_tt" else null
	_body_profile = _profile(meshes[0])
	if spoiler.mesh != null:
		_body_profile.append_array(_profile(spoiler.mesh, spoiler.transform))
	if _mirror != null:
		_mirror.mesh = meshes[0]
	_frame_car()


## The existing close view of the dashboard boar uses the car's place and lighting.
func show_boar(on: bool) -> void:
	if on and _toy == null:
		const Cabin := preload("res://scripts/cabin.gd")
		var body := Models.Shape.new()
		var head := Models.Shape.new()
		head.xform.origin = Cabin.NECK
		Cabin.mascot(body, head, Vector3.ZERO, true)
		_toy = _mesh(_world, body.mesh(), _body.material_override)
		_toy.position = Room.CAR_AT
		_toy.rotation.y = 0.73
		_toy.scale = Vector3.ONE * 13.0
		_toy_head = _mesh(_toy, head.mesh(), _body.material_override)
		_toy_profile = _profile(_toy.mesh)
		_toy_profile.append_array(_profile(_toy_head.mesh, _toy_head.transform))
	if _toy != null:
		_toy.visible = on
	_car_root.visible = not on
	if _mirror_root != null:
		_mirror_root.visible = not on
	_frame_car()


func looks() -> Array[bool]:
	return [_wing, _neon]


func roof_load() -> String:
	return _roof


func yaw() -> float:
	return _yaw


func _turn() -> void:
	_car_root.rotation.y = _yaw
	if _mirror_root != null:
		_mirror_root.rotation.y = _yaw
	_frame_car()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch < 0:
			_touch = event.index
		elif not event.pressed and _touch == event.index:
			_touch = -1
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_drag = event.pressed
		accept_event()
	elif (event is InputEventScreenDrag and event.index == _touch) or (event is InputEventMouseMotion and _mouse_drag and _touch < 0):
		_yaw = wrapf(_yaw + event.relative.x * DRAG_TURN / maxf(1.0, size.y / 390.0), -PI, PI)
		_turn()
		accept_event()


## Limits in screen pixels. The camera stays on its mount while the lens frames the open area.
## `low` sets the car on the bottom limit, so that the wall with the things to pick shows over it.
func frame(top: float, bottom: float, left: float = 0.0, low := false) -> void:
	_low = low
	_top = top
	_limit = bottom
	_min_x = left
	_frame_car()


func _frame_car() -> void:
	if _body == null or _body.mesh == null or size.x < 2.0 or size.y < 2.0:
		return
	var points := _camera_points()
	var lens := tan(deg_to_rad(CAM_FOV * 0.5)) * maxf(1.0, (2.15 if _low else 1.65) * size.y / size.x)
	var fit := Rect2(Vector2(_min_x, _top), Vector2(size.x - _min_x - 4.0, minf(size.y, _limit) - _top))
	if fit.size.x < 1.0 or fit.size.y < 1.0:
		return
	var half := size * 0.5
	# With the camera fixed, the closest corner moves farthest per metre of lens shift.
	# Intersect each corner's allowable offsets. Widen only if the available aperture needs it.
	for attempt in 8:
		var lo := Vector2(-INF, -INF)
		var hi := Vector2(INF, INF)
		var metres := lens / half.y
		for p: Vector3 in points:
			var z := -p.z * metres
			lo.x = maxf(lo.x, p.x - (fit.end.x - half.x) * z)
			hi.x = minf(hi.x, p.x - (fit.position.x - half.x) * z)
			lo.y = maxf(lo.y, p.y - (half.y - fit.position.y) * z)
			hi.y = minf(hi.y, p.y - (half.y - fit.end.y) * z)
		if lo.x <= hi.x and lo.y <= hi.y:
			_cam.fov = rad_to_deg(2.0 * atan(lens))
			_cam.h_offset = clampf(0.0, lo.x, hi.x)
			# Setting the car low must not lift the lens over the top of the wall, into the dark roof.
			var wall := _cam.global_transform.affine_inverse() * WALL_TOP
			_cam.v_offset = clampf(wall.y + wall.z * lens, lo.y, hi.y) if _low else clampf(0.0, lo.y, hi.y)
			return
		lens *= 1.12


## Keep tight upper bounds for a roof load without drawing every body vertex during a drag.
## Each vertical band is enclosed on its own, so the full-width body does not extend up to the load.
func _profile(mesh: Mesh, transform := Transform3D.IDENTITY) -> PackedVector3Array:
	const BANDS := 8
	var points: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var box := mesh.get_aabb()
	var ranges: Array[AABB] = []
	var used: Array[bool] = []
	ranges.resize(BANDS)
	used.resize(BANDS)
	used.fill(false)
	for p: Vector3 in points:
		var band := clampi(int(BANDS * (p.y - box.position.y) / maxf(0.001, box.size.y)), 0, BANDS - 1)
		ranges[band] = ranges[band].expand(p) if used[band] else AABB(p, Vector3.ZERO)
		used[band] = true
	var out := PackedVector3Array()
	for band in BANDS:
		if used[band]:
			for i in 8:
				out.append(transform * ranges[band].get_endpoint(i))
	return out


func _camera_points() -> PackedVector3Array:
	var posing := _toy != null and _toy.visible
	var local := _toy_profile if posing else _body_profile
	var root := _toy if posing else _car_root
	var camera_space := _cam.global_transform.affine_inverse() * root.global_transform
	var out := PackedVector3Array()
	out.resize(local.size())
	for i in local.size():
		out[i] = camera_space * local[i]
	return out


## Where a place in the room is on the screen. Worked out from the lens, because the viewport only
## takes its real size a frame after the first opening.
func project(at: Vector3) -> Vector2:
	var p := _cam.global_transform.affine_inverse() * at
	var scale_at := size.y * 0.5 / (-p.z * tan(deg_to_rad(_cam.fov * 0.5)))
	return size * 0.5 + Vector2(p.x - _cam.h_offset, _cam.v_offset - p.y) * scale_at


## The projected outline bounds of the visible preview, used by layout and its guards.
func preview_rect() -> Rect2:
	var placing_toy := _toy != null and _toy.visible
	var root := _toy if placing_toy else _car_root
	var profile := _toy_profile if placing_toy else _body_profile
	var rect := Rect2()
	for i in profile.size():
		var p := project(root.global_transform * profile[i])
		rect = Rect2(p, Vector2.ZERO) if i == 0 else rect.expand(p)
	return rect


func _pad(parent: Node3D, colour: Color, footprint: Vector2, y: float, additive := false) -> MeshInstance3D:
	var m := _flat(Color.WHITE)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = 1
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var gradient := Gradient.new()
	gradient.set_color(0, colour)
	gradient.set_color(1, Color(colour, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0)
	texture.width = 64
	texture.height = 64
	m.albedo_texture = texture
	var plane := PlaneMesh.new()
	plane.size = footprint
	var pad := _mesh(parent, plane, m)
	pad.position.y = y
	return pad


func _mesh(parent: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _coloured(rough: float, specular: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	m.metallic_specular = specular
	return m


func _flat(colour: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = colour
	return m
