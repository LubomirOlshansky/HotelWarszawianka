extends Node3D
## Circle Back's floor 38 drawn: the owner's exported art (res://art/chair3d/*.scn, tools/chair3d/export_art.mjs),
## the afternoon light, the eight chairs and the 24 furniture bodies posed from the race, and the chase camera
## (docs/design/chair3d-spec.md "Camera"). It reads the race and the clock's `alpha()`; it never changes the
## race. Everything here lives in its own World3D (floor.gd's SubViewport), so the city is untouched.
##
## Light units: three.js lights of intensity I light like Godot energy I/π (Godot multiplies energy by π and
## divides the Lambert term by π; three only divides), so the reference's 2.98 sun is 0.95 here.
##
## Cost per frame: one pose per chair (8 nodes), 24 furniture transforms, one camera; the art is static and
## culled in 24 m chunks.

const Track := preload("res://scripts/chair3d/track.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const Access := preload("res://scripts/access.gd")

## Each batch contributes one opaque surface. The tray batches share the same fixed locations.
const HAZARD_CAPACITY := 32

## Reference look: background, fog, light colours and intensities (three.js units).
const BACKGROUND := Color("#ffdcae")
const FOG := Color("#f8d8ae")
const SUN := Color("#ffce95")
const SUN_I := 2.98
const RIM := Color("#a8d8ff")
const RIM_I := 1.05
const HEMI_SKY := Color("#e3f4ff")
const HEMI_GROUND := Color("#a28271")
const HEMI_I := 1.32

## Image-based light (scene.environmentIntensity) and the exposure: three's ACES scales by 1/0.6 first.
const ENV_I := 0.41
const EXPOSURE := 0.9
## three's FogExp2 at 0.0075 is 1 - exp(-(0.0075 d)^2): 9 % at 40 m, 39 % at 94 m. Godot's exponential fog is
## 1 - exp(-k d); 0.0035 gives 13 % at 40 m and 28 % at 94 m, the nearest single value over the chase view.
const FOG_DENSITY := 0.0035

## The chase camera (spec "Camera"): metres, degrees, per second.
const FOLLOW := 3.04
const HEIGHT := 1.36
const AIM := 4.85
const FOV := 53.0
const FOV_SPEED := 7.7
const FOV_PULSE := 7.1
const FOV_RATE := 48.0

var track: RefCounted = Track.get_shared()
var camera: Camera3D
var sun: DirectionalLight3D
var reduced := false
## Per slot: the rider's root node, and the pose before the last tick for the blend.
var riders: Array[Node3D] = []
## Per slot: its meshes, faded when the rider sits between the camera and the player (stage.js `draw`).
var _meshes: Array = []
var _prev: Array = []
## The floor's moving pieces by name (dynamic.scn), and the boardroom lamp's own material.
var _dyn := {}
var _lamp: Material
## Per slot: the rig that poses its rider (rider_rig.gd).
var _rigs: Array = []
var _time := 0.0
var _state := "race"
var props: Array[Node3D] = []
var _pulse := 0.0
var _lift := 0.0
var _bounce := 0.0
var _base_fov := FOV
var _target := Vector3.ZERO
var _mode := ""
var _ghost_rider: Node3D
var _ghost_rig: RefCounted
var _documents: MultiMesh
var _empty_trays: MultiMesh
var _mail: MultiMesh
var _puddles: MultiMesh
var _tray_poses: Array[Transform3D] = []
## The ghost's one flat material (stage.js `model(r, ghost)`: 0x7affed at 23.5 %, no depth write).
const GHOST := Color(0.478, 1.0, 0.929, 0.235)


## Loads the floor, office, props and skyline, and the riders of `race` (ids and chairs).
## Logs each build step (floor.gd sets it for the test pilot).
var trace := false
## Features and art parts left out (floor.gd `off`), set before build() creates them.
var skip := PackedStringArray()
var profile := Tiers.floor38(Tiers.HIGH)
var baked_meshes: Dictionary = {}
var _env: Environment
var _seat_contacts: MultiMeshInstance3D
var _office: Node3D
var _office_layered := false
var _office_details: Array[MeshInstance3D] = []
var _skyline: Dictionary[MeshInstance3D, ArrayMesh] = {}


func build(race: RefCounted) -> void:
	_environment()
	for part in ["floor", "office", "city"]:
		if part in skip:
			continue
		if part == "office":
			_build_office(profile.office_close_m > 0.0)
			continue
		_trace("load " + part)
		var scene := SharedArt.scene(part)
		if scene == null:
			continue
		var node := scene.instantiate()
		_trace("bake " + part)
		if not baked_meshes.has(part):
			baked_meshes[part] = {}
		SharedArt.bake(node, false, baked_meshes[part], baked_meshes)
		if part == "city":
			for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
				_skyline[mesh] = mesh.mesh
		_trace("add " + part)
		add_child(node)
		# The skyline ignores the office fog like the reference's city: its materials are packed with
		# fog off (pack_chair3d_art.gd), never switched here, as a switch makes a new shader on the main
		# thread (shared_art.gd `request_all`).
	_trace("dynamic")
	var ds: PackedScene = null if "dynamic" in skip else SharedArt.scene("dynamic")
	if ds != null:
		var root := ds.instantiate()
		SharedArt.textures(root, baked_meshes)
		add_child(root)
		for what in ["glassDoor", "lamp", "director", "speaker", "sculpture", "revolve", "flicker", "jammed0", "jammed1"]:
			_dyn[what] = root.find_child(what, true, false)
		var lamp: Node = _dyn.get("lamp")
		if lamp != null:
			var mesh := lamp.find_children("*", "MeshInstance3D", true, false)
			if not mesh.is_empty():
				_lamp = (mesh[0] as MeshInstance3D).get_active_material(0)
				_lamp = _lamp.duplicate() if _lamp != null else StandardMaterial3D.new()
				(mesh[0] as MeshInstance3D).material_override = _lamp
	_trace("props")
	var ps: PackedScene = null if "props" in skip else SharedArt.scene("props")
	if ps != null:
		var root := ps.instantiate()
		SharedArt.textures(root, baked_meshes)
		add_child(root)
		for i in 24:
			var n := root.find_child("prop_%d" % i, true, false) as Node3D
			props.append(n)
	_trace("riders")
	for r: RefCounted in race.riders:
		var node: Node3D = RiderRig.compose(int(r.id), int(r.chair), baked_meshes)
		add_child(node)
		riders.append(node)
		var rig := RiderRig.new()
		rig.setup(node, int(r.id), int(r.chair))
		_rigs.append(rig)
		_meshes.append(node.find_children("*", "GeometryInstance3D", true, false))
		_prev.append([r.s, r.x, r.y, r.yaw])
	_trace("camera")
	_ghost_rider = null
	if ghost_who.x >= 0:
		_make_ghost(ghost_who.x, ghost_who.y)
	camera = Camera3D.new()
	# The project interpolates physics; this camera is placed every drawn frame, so it must not be.
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.near = 0.035
	camera.far = 2400.0
	camera.fov = FOV
	add_child(camera)
	camera.current = true
	if not race.trial:
		_build_documents(race)
	apply_profile(profile)


## One vertex-coloured mesh per silhouette, with no transparent surfaces or shadow passes.
func _build_documents(race: RefCounted) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = .72
	var mint := Color("#7de5c6")
	var paper := Color("#fffdf5")
	var red := Color("#9d3026")
	var tray := SurfaceTool.new()
	tray.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		_box(tray, Vector3(.12, .052, .49), Vector3(side * .39, .08, 0.0), mint)
	_box(tray, Vector3(.9, .045, .095), Vector3(0.0, .08, .23), mint)
	_box(tray, Vector3(.59, .028, .37), Vector3(0.0, .106, .0), Color("#c9f4e4"))
	var corner := PrismMesh.new()
	corner.size = Vector3(.17, .13, .015)
	_mesh_part(tray, corner, Transform3D(Basis(Vector3.RIGHT, PI / 2.0).rotated(Vector3.UP, -.25),
			Vector3(.20, .129, -.125)), paper)
	_documents = _document_batch("DocumentTrays", tray.commit(), material, race.trays.size())
	var empty := SurfaceTool.new()
	empty.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(empty, Vector3(.9, .018, .52), Vector3(0.0, .021, 0.0), Color("#467f77"))
	_box(empty, Vector3(.76, .007, .38), Vector3(0.0, .032, 0.0), Color("#284e4a"))
	_empty_trays = _document_batch("EmptyTrays", empty.commit(), material, race.trays.size())
	for p: Race.Tray in race.trays:
		_tray_poses.append(_document_pose(p.s, p.x, 0.0))
	var mail := SurfaceTool.new()
	mail.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(mail, Vector3(.85, .055, .5), Vector3.ZERO, paper)
	for side in [-1.0, 1.0]:
		_box(mail, Vector3(.385, .012, .038), Vector3(side * .155, .03, -.019), red, side * .57)
	var wet := SurfaceTool.new()
	wet.begin(Mesh.PRIMITIVE_TRIANGLES)
	var water := CylinderMesh.new()
	water.top_radius = 1.0
	water.bottom_radius = 1.0
	water.height = .012
	water.radial_segments = 20
	water.rings = 0
	_mesh_part(wet, water, Transform3D(Basis.from_scale(Vector3(1.15, 1.0, .9)), Vector3(0.0, .025, 0.0)),
			Color("#678e9e"))
	var sign_mesh := PrismMesh.new()
	sign_mesh.size = Vector3(.56, .53, .16)
	_mesh_part(wet, sign_mesh, Transform3D(Basis.IDENTITY, Vector3(0.0, .285, 0.0)), Color("#ffd05b"))
	_box(wet, Vector3(.055, .14, .014), Vector3(0.0, .335, .087), Color("#3c3426"))
	_box(wet, Vector3(.055, .045, .014), Vector3(0.0, .22, .087), Color("#3c3426"))
	var mail_count := 0
	var wet_count := 0
	for p: Race.Hazard in race.hazards:
		mail_count += int(p.mail)
		wet_count += int(not p.mail)
	_mail = _document_batch("ReplyAll", mail.commit(), material, maxi(HAZARD_CAPACITY, mail_count))
	_puddles = _document_batch("WetFloor", wet.commit(), material, maxi(HAZARD_CAPACITY, wet_count))
	_draw_documents(race)


## Bake each coloured piece into the batch's single surface.
static func _box(surface: SurfaceTool, size: Vector3, center: Vector3, color: Color, yaw := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_mesh_part(surface, mesh, Transform3D(Basis(Vector3.UP, yaw), center), color)


static func _mesh_part(surface: SurfaceTool, mesh: PrimitiveMesh, pose: Transform3D, color: Color) -> void:
	var arrays := mesh.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var normal_basis := pose.basis.inverse().transposed()
	for i: int in arrays[Mesh.ARRAY_INDEX]:
		surface.set_color(color)
		surface.set_normal((normal_basis * normals[i]).normalized())
		surface.add_vertex(pose * vertices[i])


func _document_batch(label: String, mesh: ArrayMesh, material: Material, capacity: int) -> MultiMesh:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = capacity
	batch.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = batch
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)
	return batch


func _document_pose(s: float, x: float, height: float) -> Transform3D:
	var a: PackedFloat64Array = track.at(s, x)
	return Transform3D(Basis(Vector3.UP, a[4]), Vector3(a[0], height, a[1]))


## Compact active instances into the front of each pool. A crowded fixture can grow a batch in place.
func _draw_documents(race: RefCounted) -> void:
	if _documents == null:
		return
	var active := 0
	var empty := 0
	for i in _tray_poses.size():
		if race.trays[i].active:
			_documents.set_instance_transform(active, _tray_poses[i])
			active += 1
		else:
			_empty_trays.set_instance_transform(empty, _tray_poses[i])
			empty += 1
	_documents.visible_instance_count = active
	_empty_trays.visible_instance_count = empty
	var mail_count := 0
	var wet_count := 0
	for p: Race.Hazard in race.hazards:
		if p.life > 0.0:
			mail_count += int(p.mail)
			wet_count += int(not p.mail)
	if mail_count > _mail.instance_count:
		_mail.instance_count = maxi(mail_count, 2 * _mail.instance_count)
	if wet_count > _puddles.instance_count:
		_puddles.instance_count = maxi(wet_count, 2 * _puddles.instance_count)
	var mail_index := 0
	var wet_index := 0
	for p: Race.Hazard in race.hazards:
		if p.life <= 0.0:
			continue
		if p.mail:
			_mail.set_instance_transform(mail_index, _document_pose(p.s, p.x, .24))
			mail_index += 1
		else:
			_puddles.set_instance_transform(wet_index, _document_pose(p.s, p.x, 0.0))
			wet_index += 1
	_mail.visible_instance_count = mail_index
	_puddles.visible_instance_count = wet_index


## The Time Trial's ghost (ghost.gd): the run's rider in one flat see-through mint, without a shadow, built once on the
## first frame it shows (the web game's `model(r, ghost)`), hidden when `r` is null (no ghost, or past its end).
## The countdown's caster shot (stage.js `frame`, intro): from beside the front caster the camera swings out
## past the heel and up to the chase view in INTRO_S; `intro_t` is the seconds since the countdown began
## (floor.gd), `skip_intro` Skip's press (hud.gd).
const INTRO_S := 1.02
var intro_t := -1.0
var skip_intro := false


func _caster(s: float, x: float) -> void:
	var a: PackedFloat64Array = track.at(s, x)
	var f := clampf((intro_t - .23) / .65, 0.0, 1.0)
	var e := f * f * (3.0 - 2.0 * f)
	var arc := 2.0 * e - e * e
	var vp := get_viewport().get_visible_rect().size
	var aspect := vp.x / maxf(1.0, vp.y)
	var narrow := clampf((1.0 - aspect) / .54, 0.0, 1.0)
	camera.position = Vector3(a[0] + .145 + .525 * arc, .056 + .154 * arc, a[1] - .266 - .844 * e * e)
	_target = Vector3(a[0] + .042, .042, a[1] - .346).lerp(Vector3(a[0] + .175, .113, a[1] - .48), arc)
	camera.fov = 29.0 + 18.0 * e + narrow * (26.0 - 13.0 * e)
	_base_fov = camera.fov
	camera.look_at(_target, Vector3.UP)
	_mode = "caster"


## The ghost a Time Trial will race ([id, chair]; x < 0 none), set by floor.gd before `build`.
var ghost_who := Vector2i(-1, -1)


func draw_ghost(r: RefCounted, dt: float) -> void:
	if r == null:
		if _ghost_rider != null:
			_ghost_rider.visible = false
		return
	if _ghost_rider == null:
		_make_ghost(int(r.id), int(r.chair))
	_ghost_rider.visible = true
	var a: PackedFloat64Array = track.at(r.s, r.x)
	_ghost_rider.position = Vector3(a[0], r.y, a[1])
	_ghost_rider.rotation = Vector3(0.0, a[4] + r.yaw, 0.0)
	_ghost_rig.update(r, _time, dt, 0.0)


## The ghost rider and its see-through material, made hidden while the stage builds (`ghost_who`), never on a
## racing frame: a new material compiles its shaders, and on the main thread mid-race Godot 4.7.2 can stall
## (audit, #1692). Its cloth is not swept (`setup(low)` and the sweep off): a flat mint shape needs no folds.
func _make_ghost(id: int, chair: int) -> void:
	_ghost_rider = RiderRig.compose(clampi(id, 0, 9), clampi(chair, 0, 5), baked_meshes)
	add_child(_ghost_rider)
	_ghost_rider.visible = false
	_ghost_rig = RiderRig.new()
	_ghost_rig.setup(_ghost_rider, clampi(id, 0, 9), clampi(chair, 0, 5), true)
	_ghost_rig.set("_cloth_on", false)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_color = GHOST
	for m: Node in _ghost_rider.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).material_override = mat
		(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The build's steps in the log, only with `trace` on (the test pilot's runs: a phone that hangs shows where).
func _trace(what: String) -> void:
	if trace:
		print("chairs3d: build %s at %d ms" % [what, Time.get_ticks_msec()])


func _environment() -> void:
	var env := Environment.new()
	_env = env
	# The studio panorama (stage.js `studio`): window bank, marble bounce, ceiling tubes, one warm lamp. It
	# lights and reflects at the reference's 0.41; the background stays the flat afternoon colour.
	var sky := Sky.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = ImageTexture.create_from_image(studio())
	sky.sky_material = pano
	env.sky = sky
	env.background_mode = Environment.BG_COLOR
	env.background_color = BACKGROUND
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = HEMI_SKY.lerp(HEMI_GROUND, 0.35)
	env.ambient_light_energy = HEMI_I / PI
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = EXPOSURE
	env.fog_enabled = not "fog" in skip
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = FOG
	env.fog_density = FOG_DENSITY
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.light_color = SUN
	sun.light_energy = SUN_I / PI
	sun.look_at_from_position(Vector3(-23, 19, -9), Vector3.ZERO, Vector3.UP)
	add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.light_color = RIM
	rim.light_energy = RIM_I / PI
	rim.look_at_from_position(Vector3(6, 5, 14), Vector3.ZERO, Vector3.UP)
	add_child(rim)


func _build_office(layered: bool) -> void:
	if _office != null:
		remove_child(_office)
		_office.queue_free()
	_office_details.clear()
	_office_layered = layered
	_trace("load office")
	var scene := SharedArt.scene("office")
	if scene == null:
		_office = null
		return
	_office = scene.instantiate()
	var variants: Dictionary = baked_meshes.get_or_add("office", {})
	_trace("bake office")
	SharedArt.bake(_office, layered, variants.get_or_add(layered, {}), baked_meshes)
	_trace("add office")
	add_child(_office)
	if layered:
		for mesh: MeshInstance3D in _office.find_children("*", "MeshInstance3D", true, false):
			if mesh.has_meta("office_detail"):
				_office_details.append(mesh)


func apply_profile(next_profile: Dictionary) -> void:
	profile = next_profile
	_env.fog_enabled = not "fog" in skip
	sun.shadow_enabled = profile.shadow_m > 0.0 and not "shadow" in skip
	sun.directional_shadow_max_distance = maxf(0.1, profile.shadow_m)
	sun.directional_shadow_mode = profile.shadow_mode
	if "office" not in skip and _office_layered != (profile.office_close_m > 0.0):
		_build_office(profile.office_close_m > 0.0)
	for rig: RiderRig in _rigs:
		rig.detail_m = profile.detail_m
		rig.proxy_m = profile.proxy_m
	for mesh in _office_details:
		var close: bool = mesh.get_meta("office_detail") == SharedArt.OfficeDetail.CLOSE
		mesh.visibility_range_end = profile.office_close_m if close else profile.office_mid_m
	if profile.simple_city and _seat_contacts == null:
		var mesh := SharedArt.seat_contact(baked_meshes)
		var batch := _document_batch("SeatContacts", mesh, mesh.surface_get_material(0), riders.size())
		_seat_contacts = get_node("SeatContacts")
		batch.visible_instance_count = riders.size()
	if _seat_contacts != null:
		_seat_contacts.visible = profile.simple_city
	for node in _skyline:
		var original := _skyline[node]
		var skyline := _simple_skyline(original) if profile.simple_city else original
		if node.mesh != skyline:
			var overrides: Array[Material] = []
			for i in node.get_surface_override_material_count():
				overrides.append(node.get_surface_override_material(i))
			node.mesh = skyline
			for i in overrides.size():
				node.set_surface_override_material(i, overrides[i])
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _simple_skyline(original: ArrayMesh) -> ArrayMesh:
	var simple: Dictionary = baked_meshes.get_or_add("simple_city", {})
	if simple.has(original):
		return simple[original]
	var mesh := ArrayMesh.new()
	for i in original.get_surface_count():
		var arrays := original.surface_get_arrays(i)
		if original.surface_get_array_index_len(i) > 600:
			SharedArt.simplify_indices(arrays, 31.0)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		mesh.surface_set_material(i, original.surface_get_material(i))
	simple[original] = mesh
	return mesh


## stage.js `studio()`: the 256 × 128 linear HDR lat-long the reference lights its materials with, already
## scaled by its environment intensity (the reflections read the sky at energy 1).
static func studio() -> Image:
	var img := Image.create(256, 128, false, Image.FORMAT_RGBH)
	for y in 128:
		for x in 256:
			var window := x % 18 < 16 and y > 51 and y < 91 and (x < 76 or x > 161)
			var c := Color(2.1, 2.1, 2.25) if window else (Color(.59, .48, .34) if y < 50 else Color(.16, .19, .2))
			if y > 98 and y < 104 and x % 32 < 22:
				c = Color(6, 5.6, 4.7)
			if x > 119 and x < 131 and y > 53 and y < 84:
				c = Color(4.5, 2.4, .95)
			# three's lat-long has v up; Godot's panorama row 0 is the top.
			img.set_pixel(x, 127 - y, c * ENV_I)
	return img


## The pose of every slot before the tick that is about to run (the clock's on_tick calls this first).
func remember(race: RefCounted) -> void:
	for i in race.riders.size():
		var r: RefCounted = race.riders[i]
		_prev[i] = [r.s, r.x, r.y, r.yaw]


## Draws `race` at blend `alpha` between the last two ticks; `dt` the frame's wall time.
func draw(race: RefCounted, alpha: float, dt: float, state := "race") -> void:
	_state = state
	for i in riders.size():
		var r: RefCounted = race.riders[i]
		var p: Array = _prev[i]
		var s: float = p[0] + track.diff(r.s, p[0]) * alpha
		var x: float = lerpf(p[1], r.x, alpha)
		var y: float = lerpf(p[2], r.y, alpha)
		var yaw: float = lerp_angle(p[3], r.yaw, alpha)
		var a: PackedFloat64Array = track.at(s, x)
		riders[i].position = Vector3(a[0], y, a[1])
		riders[i].rotation = Vector3(0.0, a[4] + yaw, 0.0)
		if _seat_contacts != null and _seat_contacts.visible:
			var contact := Transform3D(Basis.IDENTITY, Vector3(a[0], .017, a[1]))
			_seat_contacts.multimesh.set_instance_transform(i, contact)
	_time += dt
	var me0: RefCounted = race.riders[0]
	for i in riders.size():
		var k: RefCounted = race.riders[i]
		_rigs[i].update(k, _time, dt, absf(track.diff(k.s, me0.s)))
	_draw_world(race)
	_draw_documents(race)
	_draw_props(race)
	var me: RefCounted = race.riders[0]
	_obstruction(race, dt)
	var p0: Array = _prev[0]
	_camera(me, p0[0] + track.diff(me.s, p0[0]) * alpha, lerpf(p0[1], me.x, alpha), lerpf(p0[2], me.y, alpha), dt, state)
	_place_sun(me)


## The camera rises over chairs just ahead or between it and the player, and those between fade
## (stage.js `draw`: obstruction to lift, and the overlap alpha), so the player is never hidden.
func _obstruction(race: RefCounted, dt: float) -> void:
	var me: RefCounted = race.riders[0]
	var obstruction := 0.0
	for i in range(1, race.riders.size()):
		var a: RefCounted = race.riders[i]
		var d: float = track.diff(a.s, me.s)
		if d > -1.0 and d < 7.0 and absf(a.x - me.x) < 1.65:
			obstruction += .21
		if d > -4.7 and d < 0.0 and absf(a.x - me.x) < 1.04:
			obstruction += .78
		var alpha := 1.0
		if d < -.68 and d > -4.55:
			alpha = 1.0 - .80 * clampf((.88 - absf(a.x - me.x)) / .5, 0.0, 1.0) * clampf((-d - .68) * 1.76, 0.0, 1.0)
		for m: GeometryInstance3D in _meshes[i]:
			m.transparency = 1.0 - alpha
	for b: RefCounted in (race.props if "props" in race else []):
		if b.flip and absf(track.diff(b.s, me.s)) < 4.0:
			obstruction += .41
	_lift += (minf(.83, obstruction) - _lift) * (1.0 - exp(-dt * 5.7))


## The floor's moving pieces, as the reference's `updateWorld` moves them: the boardroom's glass door
## slides open five seconds in every eight (or while a badge holds it) with its lamp green, amber at the
## end and red when shut; the director watches the inspection from lap 2; the speaker steps aside for
## passing chairs; the atrium sculpture and the planter turn; the board flickers in the countdown; a
## chair squashes the paper stacks it rolls over.
func _draw_world(race: RefCounted) -> void:
	if _dyn.is_empty():
		return
	var r: RefCounted = race.riders[0]
	var t: float = race.time
	var s: float = track.wrap_s(r.s)
	var active: bool = r.lap > 1 or race.appeal
	var phase := fmod(t + 2.0, 8.0)
	var open: bool = t < race.badge_until or phase < 5.0
	var door: Node3D = _dyn.get("glassDoor")
	if door != null:
		var slide := 1.0 if open else maxf(0.0, maxf(1.0 - (phase - 5.0) * 4.5, (phase - 7.77) / .23))
		var ll: PackedFloat64Array = track.at(226.0, 2.95)
		door.position = Vector3(ll[0] + cos(ll[4]) * 4.39 * slide, 0.0, ll[1] - sin(ll[4]) * 4.39 * slide)
		door.visible = slide < 1.0 and not (s >= 226.0 and s < 232.0 and r.x > .82)
	if _lamp is BaseMaterial3D:
		(_lamp as BaseMaterial3D).albedo_color = (Color("#84ffad") if phase < 3.96 else Color("#ffbc47")) if open else Color("#ff4139")
	var director: Node3D = _dyn.get("director")
	if director != null:
		var look := active and s >= 281.0 and s <= 321.0
		var attention := minf(1.0, minf((s - 281.0) / 4.0, (321.0 - s) / 4.0)) if look else 0.0
		var m: PackedFloat64Array = track.at(310.0, 6.48 - .77 * attention)
		director.visible = active
		director.position = Vector3(m[0], 0.0, m[1])
		director.rotation.y = m[4] - PI / 2.0 + .035 * sin(2.0 * t)
	var speaker: Node3D = _dyn.get("speaker")
	if speaker != null:
		var lane := 4.86
		for k: RefCounted in race.riders:
			lane = maxf(lane, 4.86 + .25 * clampf((8.0 - absf(track.diff(k.s, 239.0))) / 4.0, 0.0, 1.0))
		var sp: PackedFloat64Array = track.at(239.0, lane)
		speaker.position = Vector3(sp[0], 0.0, sp[1])
		speaker.rotation.y = sp[4] - .89 + .18 * sin(t * 2.7)
	if _dyn.get("sculpture") != null:
		(_dyn["sculpture"] as Node3D).rotation.y = t * .22
	if _dyn.get("revolve") != null:
		(_dyn["revolve"] as Node3D).rotation.y = t * .71
	if _dyn.get("flicker") != null:
		(_dyn["flicker"] as Node3D).visible = _state != "count" or fmod(t * 8.6, 1.0) > .33
	for j in 2:
		var b: Node3D = _dyn.get("jammed%d" % j)
		if b == null:
			continue
		var a := 151.0 if j == 1 else 145.0
		var x := -2.5 if j == 1 else -.6
		b.visible = j == 0 or active
		var f := 1.0
		for k: RefCounted in race.riders:
			var d: float = track.diff(k.s, a)
			if d >= -.38 and d < 2.8 and absf(k.x - x) < 1.17:
				f = maxf(.03, (d - 1.5) / 1.3)
				break
		b.scale.y = f


func _draw_props(race: RefCounted) -> void:
	var bodies: Array = race.props if "props" in race else []
	for i in mini(props.size(), bodies.size()):
		var n := props[i]
		if n == null:
			continue
		var b: RefCounted = bodies[i]
		var a: PackedFloat64Array = track.at(b.s, b.x)
		var half: float = b.h * 0.5
		var frame := Transform3D(Basis(Vector3.UP, a[4] + b.yaw), Vector3(a[0], 0.0, a[1]))
		var tilt := Transform3D(Basis.from_euler(Vector3(b.pitch, 0.0, b.roll), EULER_ORDER_YXZ), Vector3(0.0, half + b.y, 0.0))
		n.transform = frame * tilt * Transform3D(Basis.IDENTITY, Vector3(0.0, -half, 0.0))


## The reference's impulse of a boost or nitro on the camera (motion.js `impact`).
static func impact(r: RefCounted) -> float:
	var age: float = .34 - r.surge
	var gain: float = r.punch if r.punch != 0.0 else .62
	return minf(1.0, minf(1.0, age / .069) * minf(1.0, r.surge / .19) * gain + .21 * minf(1.0, maxf(r.nitro_time, r.boost) / .25))


## The follow camera (stage.js `frame`, race and count states); a portrait view (the original's 720 × 1280
## recording, a vertical reel) sits further back with a taller view (`vertical`: 4.06 m, fov 65).
func _camera(r: RefCounted, s: float, x: float, y_ride: float, dt: float, state: String) -> void:
	var calm := Access.calm
	if state == "count" and not skip_intro and not calm and intro_t >= 0.0 and intro_t < INTRO_S:
		_caster(s, x)
		return
	var speed := clampf(r.v / 22.0, 0.0, 1.39)
	var requested := 0.0 if calm else impact(r)
	_pulse = requested if _mode != state or calm else _pulse + (requested - _pulse) * (1.0 - exp(-dt * 12.0))
	var turn: float = track.curve_at(s + 4.0, 7.0)
	var size := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(16, 9)
	var vertical := size.x < size.y
	var d := (4.06 if vertical else FOLLOW) + (0.0 if calm else speed * .28 + _pulse * .15)
	var y := HEIGHT + (.09 if calm else -.095 * speed) + _lift
	var lane := clampf(x, -4.18, 4.18)
	var base: PackedFloat64Array = track.at(s - d, lane)
	var eye := Vector3(base[0], y + y_ride * .36, base[1])
	var q: PackedFloat64Array = track.at(s + AIM, clampf(x * .94 + turn * 5.0, -4.2, 4.2))
	var target := Vector3(q[0], .43 + y_ride * .24, q[1])
	var fov := (65.0 if vertical else FOV) + (2.0 if calm else FOV_SPEED * speed)
	var change := (calm and not is_equal_approx(_base_fov, fov)) or _mode != state or camera.position.distance_to(eye) > 3.0
	var follow := 1.0 if change else 1.0 - exp(-dt * 21.0)
	camera.position = camera.position.lerp(eye, follow)
	_target = _target.lerp(target, follow)
	_base_fov = fov if change else _base_fov + (fov - _base_fov) * (1.0 - exp(-dt * 6.0))
	var zoom := _base_fov + _pulse * FOV_PULSE
	camera.fov = zoom if change or calm else camera.fov + clampf((zoom - camera.fov) * (1.0 - exp(-dt * 33.0)), -dt * FOV_RATE, dt * FOV_RATE)
	camera.look_at(_target, Vector3.UP)
	_mode = state


## The sun's shadow follows the player like the reference's 20 m shadow box.
func _place_sun(r: RefCounted) -> void:
	var p: PackedFloat64Array = track.at(r.s, r.x)
	sun.look_at_from_position(Vector3(p[0] - 23.0, 19.0, p[1] - 9.0), Vector3(p[0], 0.0, p[1]), Vector3.UP)
