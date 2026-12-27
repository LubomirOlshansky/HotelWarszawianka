extends Node3D
## The police scene of the speakers' mission (speaker_lift.gd, F 2026-12-26: "you lower them and see the scene of the
## rave with the police"; docs/design/heli-speakers.md): the reel's rave under Most Śląsko-Dąbrowski, live, about 17 s.
## From the river with the centre behind it, down into the crowd; the river police put their light on it and the player
## has one thing to do, CISZA!: the music stops and everybody stands still. The officers stare, one starts to nod to
## nothing, lifts a finger and brings it down on the beat, and the bass is back. Nothing fails: late, the music stops by
## itself and Pani Krysia dances one step too many.
##
## It stands on a set of its own far off the map (PLACE), so it costs the same on every phone and nothing of the city
## is in its picture; the meshes come from art/rave/party.res (tools/bake_rave_party.gd). The game stands still under it
## (GameCtx.live_up); it runs on, moves the game's camera and gives it back as it was. speaker_lift.gd loads this script only
## on a run (launch memory, TD-55).
## Cost: 15 to 30 draw calls, no city; three lights without shadows.

signal finished

const Models := preload("res://scripts/models.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Sfx := preload("res://scripts/sfx.gd")

const PLACE := Vector3(9000.0, 0.0, -9000.0)
const SEED := 20261226
const CROWD := 110
const STEP_BEATS := 2.0   ## the stored moves come round every two beats
const RIVER := -1.7
const LAYER := 30
const GRACE := 0.8        ## s from the start in which nothing skips

enum Part { WIDE, PARTY, LIGHT, SILENCE, DROP, OVER }
## How long each lasts (s); LIGHT ends at the tap, and by itself after its time. The silence is SILENCE_BEATS long: the
## officers' take in it (tools/bake_rave_party.gd _officer()) ends with a finger coming down on the first beat.
const LASTS: Array[float] = [2.6, 3.0, 2.6, RavePartyArt.SILENCE_BEATS * 60.0 / 138.05, 6.4, 0.0]
## In the silence the picture goes to the officers after this long.
const TO_COPS := 1.45
## So long the late one dances on in the silence.
const TOO_LATE := 1.1

## [part, from (s), the eye, where it looks, lens (degrees), how it moves (m a second)].
const SHOTS: Array[Array] = [
	[Part.WIDE, 0.0, Vector3(43, 16, 84), Vector3(-7, 11, -10), 42.0, Vector3(-1.2, -1.6, -3.4)],
	[Part.PARTY, 0.0, Vector3(1.0, 2.5, 21.0), Vector3(-1.4, 2.5, 0), 48.0, Vector3(-0.1, 0, -0.7)],
	[Part.PARTY, 1.6, Vector3(0.5, 1.25, 9.6), Vector3(0.2, 1.25, 16), 52.0, Vector3(0.25, 0, 0)],
	[Part.LIGHT, 0.0, Vector3(3.4, 2.0, 30.5), Vector3(5.0, 1.2, 46), 44.0, Vector3(0, 0, 0.7)],
	[Part.SILENCE, 0.0, Vector3(0.7, 1.35, 9.4), Vector3(0.3, 1.25, 16), 52.0, Vector3(0, 0, 0.12)],
	[Part.SILENCE, TO_COPS, Vector3(3.1, 0.75, 41.3), Vector3(3.0, 0.55, 46), 38.0, Vector3(0, 0, 0.13)],
	[Part.DROP, 0.0, Vector3(3.1, 0.75, 41.8), Vector3(3.0, 0.55, 46), 38.0, Vector3(0, 0, 0)],
	[Part.DROP, 2.6, Vector3(3.0, 1.35, 50.6), Vector3(0.9, 1.7, 10), 52.0, Vector3(0, 0, -0.3)],
	[Part.DROP, 4.6, Vector3(1.4, 2.7, 20.5), Vector3(-1.6, 2.4, 0), 48.0, Vector3(0, 0.1, -0.9)],
]
## The guests a low lens looks at: [who, move, x, z, turn from the loudspeakers (degrees)].
const GUESTS: Array[Array] = [["GRANNY", "STOMP", 1.35, 12.9, 0.0], ["UNCLE", "SWING", -1.5, 13.4, 6.0], ["FLAMINGO", "MARCH", -0.15, 15.2, 0.0]]
const BOAR_AT := Vector3(2.9, 0, 14.6)
## The loudspeakers the player brought, and Mati on top of them.
const STACK_AT := Vector3(-6.3, 0.06, 4.6)
const MATI_AT := Vector3(-6.3, 2.39, 4.6)
## The boat: where it comes from and stops (x), and how far out; the officers on its deck, in its own measures.
const BOAT := Vector3(-34.0, 6.0, 46.5)
## Over the officers' shoulders the far city stands this much further round, so the Palace clears the pier.
const CITY_TURN := 0.14
## The second officer is a little shorter than the first.
const SHORTER := 0.93
const DECK: Array[Vector3] = [Vector3(-0.3, 1.02, 1.95), Vector3(-0.3, 1.02, 3.25)]
const LAMP := Vector3(-0.75, 3.35, -0.9)
const CLOTHS: Array[Color] = [Color("#17171a"), Color("#1c1c20"), Color("#141416"), Color("#232327"), Color("#26262b"), Color("#0c0c0e"), Color("#303035")]
## The looks a dancer may have, a bit each (rave_show.gd LOOK_*): cap, long tail, bob, bun; bare arms, crop top,
## cargo trousers, shades.
const HAIR: Array[int] = [0, 1 << 5, 1 << 2, 1 << 6, 1 << 7, 0]
const DRESS: Array[int] = [1 << 8, (1 << 8) | (1 << 9), (1 << 8) | 1, 0]
const SHADES := 1 << 3
const CARGO := 1 << 1

## The music (speaker_lift.gd's player, on a bus that the held world doesn't silence), its beats a second and first beat.
var music: AudioStreamPlayer
var bps := 138.05 / 60.0
var part := Part.WIDE
var t := 0.0
## The tap came in time. Nobody loses anything without it.
var in_time := false
var words := {}
## A check turns the clock itself.
var by_hand := false

var _art: RavePartyArt
var _cam: Camera3D
var _was := {}
var _beats := 0.0
var _age := 0.0
var _hushed_at := -INF    ## _age at CISZA!: a hasty second tap on it doesn't skip the officers
var _pools := {}       # "CROWD_MARCH" -> [MultiMesh of each picture]
var _people: Array[Dictionary] = []
var _singles := {}     # a guest's or an officer's one mesh
var _boat: Node3D
var _city: Node3D
var _tram: Node3D
var _beacons: Array[MeshInstance3D] = []
var _beam: MeshInstance3D
var _shafts: MultiMesh
var _search: SpotLight3D
var _eye := Vector3.ZERO
var _stage_light: OmniLight3D
var _face_light: OmniLight3D
var _boar: MultiMesh
var _sky: ShaderMaterial    ## the game's post pass, which paints the sky; null on a check
var _ui: Taps
var _button: Button
var _skip: Label


## Everything on its place; `cam` is the game's camera, which this scene borrows.
func setup(art: RavePartyArt, cam: Camera3D) -> void:
	name = "RaveScene"
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000  # after main.gd's own camera, should it run
	position = PLACE
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_art = art
	_cam = cam
	for n in cam.get_children():  # main.gd hangs the post pass's quad on it
		var m := (n as MeshInstance3D).material_override as ShaderMaterial if n is MeshInstance3D else null
		if m != null and m.shader != null and m.shader.resource_path.ends_with("/post.gdshader"):
			_sky = m
	for id: String in ["ground", "water", "bridge", "stage"]:
		_thing(id, self)
	_city = _thing("city", self)
	_thing("stack", self).transform = Transform3D(Basis(Vector3.UP, 0.5), STACK_AT)
	var cloth := _thing("cloth", self)
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = art.cloth
	paint.roughness = 1.0
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.emission_enabled = true  # read with the lamps off too
	paint.emission_texture = art.cloth
	paint.emission_energy_multiplier = 0.35
	cloth.material_override = paint
	_build_people()
	_build_boat()
	_build_lights()


func _thing(id: String, parent: Node3D) -> MeshInstance3D:
	return _shown(_art.things[id], parent)


func _shown(mesh: Mesh, parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Models.material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(m)
	return m


func _many(mesh: Mesh, mat: Material, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = mat == Models.glow_material()
	mm.mesh = mesh
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-20, -3, -5), Vector3(40, 9, 60))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.visible = false
	add_child(node)
	return mm


# --- the people ---------------------------------------------------------------------------------

func _build_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var moves: Array[String] = ["GROOVE", "MARCH", "STOMP", "PUMP"]
	var each := {}
	var tries := 0
	while _people.size() < CROWD and tries < 6000:
		tries += 1
		# Thick at the loudspeakers, loose at the back.
		var far := pow(rng.randf(), 1.25)
		var at := Vector2(rng.randf_range(-1.0, 1.0) * lerpf(9.0, 12.5, far), 3.6 + far * 33.0)
		if not _free(at, lerpf(0.8, 1.15, far)):
			continue
		var move := moves[rng.randi() % moves.size()]
		each[move] = int(each.get(move, 0)) + 1
		var look := HAIR[rng.randi() % HAIR.size()] | DRESS[rng.randi() % DRESS.size()] | (CARGO if rng.randf() < 0.6 else 0) | (SHADES if rng.randf() < 0.85 else 0)
		var yaw := atan2(at.x, at.y) + rng.randf_range(-0.4, 0.4)
		var pose := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * rng.randf_range(0.93, 1.07)), Vector3(at.x, 0.06, at.y))
		var c := CLOTHS[rng.randi() % CLOTHS.size()]
		_people.append({"move": move, "at": pose, "off": float(rng.randi() % 2), "ink": Color(c.r, c.g, c.b, 16.0 * look + 2.0), "late": rng.randf()})
	for move: String in moves + (["STILL"] as Array[String]):
		var row: Array[MultiMesh] = []
		for mesh: ArrayMesh in _art.figures["CROWD_" + move]:
			row.append(_many(mesh, Models.material(), CROWD if move == "STILL" else int(each.get(move, 0))))
		_pools[move] = row
	for g: Array in GUESTS:
		var m := _shown(null, self)
		m.transform = Transform3D(Basis(Vector3.UP, atan2(float(g[2]), float(g[3])) + deg_to_rad(g[4])), Vector3(g[2], 0.06, g[3]))
		_singles[g[0]] = m
	_singles["MATI"] = _shown(null, self)
	_singles["MATI"].transform = Transform3D(Basis(Vector3.UP, PI + 0.5), MATI_AT)
	_singles["DJ"] = _shown(null, self)
	_singles["DJ"].transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0.1, 0.7, 0.72))
	_boar = _many(BoarModels.mesh(), BoarModels.material(), 1)
	_boar.visible_instance_count = 1
	_boar.set_instance_transform(0, Transform3D(Basis(Vector3.UP, 0.25).scaled(Vector3.ONE * 0.86), BOAR_AT))


## Room for one more at `at`: not on somebody, not in a lens, not before a guest, not in the van.
func _free(at: Vector2, gap: float) -> bool:
	for p in _people:
		var o: Vector3 = (p["at"] as Transform3D).origin
		if Vector2(o.x, o.z).distance_to(at) < gap:
			return false
	for g: Array in GUESTS:
		var by := Vector2(g[2], g[3])
		if by.distance_to(at) < 1.3 or (absf(by.x - at.x) < 1.2 and at.y < by.y and at.y > 8.0):
			return false
	for s: Array in SHOTS:
		var eye: Vector3 = s[2]
		if eye.y < 4.0 and Vector2(eye.x, eye.z).distance_to(at) < 2.5:
			return false
	if absf(at.x) < 1.9 and at.y < 9.0:  # the DJ's banner is read between them
		return false
	if Vector2(STACK_AT.x, STACK_AT.z).distance_to(at) < 2.4:
		return false
	return Vector2(BOAR_AT.x, BOAR_AT.z).distance_to(at) > 1.9 and Vector2(14.6, 8.5).distance_to(at) > 3.4


func _pose_people() -> void:
	var still := part == Part.SILENCE
	var used := {}
	for p in _people:
		var row: Array = _pools["STILL" if still else p["move"]]
		var k := 0 if still else _picture(row.size(), float(p["off"]))
		var mm: MultiMesh = row[k]
		var i := int(used.get(mm, 0))
		used[mm] = i + 1
		mm.set_instance_transform(i, _turned(p) if still else p["at"])
		mm.set_instance_custom_data(i, p["ink"])
	for row: Array in _pools.values():
		for mm: MultiMesh in row:
			mm.visible_instance_count = int(used.get(mm, 0))
	for n in get_children():
		if n is MultiMeshInstance3D:
			n.visible = (n as MultiMeshInstance3D).multimesh.visible_instance_count > 0
	for g: Array in GUESTS:
		var off: bool = still and not (g[0] == "GRANNY" and not in_time and t < TOO_LATE)
		_figure(g[0], "%s_%s" % [g[0], "STILL" if off else g[1]], t * bps if still else _beats)
	_figure("MATI", "MATI_STILL" if still else "MATI_PUMP" if part == Part.DROP else "MATI_GROOVE", _beats)
	_figure("DJ", "CROWD_DJ", 0.0 if still else _beats)
	var down := pow(0.5 + 0.5 * cos(TAU * _beats), 1.5)
	_boar.set_instance_custom_data(0, BoarModels.custom(BoarModels.SOW, fposmod(_beats / 4.0, 1.0), 0.0, 0.0 if still else 0.42 * down, true, 0.5))


## In the silence they turn to the light, not all in the same instant.
func _turned(p: Dictionary) -> Transform3D:
	var at: Transform3D = p["at"]
	var to := _boat.position - at.origin
	var from := at.basis.get_euler().y
	var yaw := lerp_angle(from, atan2(-to.x, -to.z), 0.85 * smoothstep(0.12 * float(p["late"]), 0.3 + 0.3 * float(p["late"]), t))
	return Transform3D(Basis(Vector3.UP, yaw).scaled(at.basis.get_scale()), at.origin)


func _picture(n: int, off := 0.0) -> int:
	return posmod(int(floor((_beats + off) / STEP_BEATS * n + 0.001)), n)


func _figure(id: String, row: String, beats: float) -> void:
	var pictures: Array = _art.figures[row]
	(_singles[id] as MeshInstance3D).mesh = pictures[posmod(int(floor(beats / STEP_BEATS * pictures.size() + 0.001)), pictures.size())]


# --- the river police ---------------------------------------------------------------------------

func _build_boat() -> void:
	_boat = Node3D.new()
	add_child(_boat)
	_thing("boat", _boat)
	for i in 2:
		var s := Models.Shape.new()
		s.box(Vector3((i * 2 - 1) * 0.42, 3.27, 0.2), Vector3(0.62, 0.2, 0.3), Models.fin(Color("#4d86ff"), Models.LIT_SIGN), true)
		_beacons.append(_shown(s.mesh(), _boat))
	for i in DECK.size():
		_singles["COP%d" % i] = _shown(null, _boat)
		_thing("grip", _singles["COP%d" % i])
	_boat.basis = Basis(Vector3.UP, -PI * 0.5)


func _pose_boat() -> void:
	var u := 0.0
	match part:
		Part.WIDE: u = 0.0
		Part.PARTY: u = smoothstep(0.4, 3.0, t) * 0.92
		Part.LIGHT: u = 0.92 + 0.08 * smoothstep(0.0, 1.2, t)
		_: u = 1.0
	_boat.position = Vector3(lerpf(BOAT.x, BOAT.y, u), RIVER + 0.02 * sin(_age * 1.7), BOAT.z)
	var lit := part >= Part.LIGHT
	for i in 2:
		_beacons[i].visible = lit and (Access.calm or int(_age * 4.0) % 2 == i)  # calm: both burn steady
	_beam.visible = lit
	_search.visible = lit
	if lit:
		var from := _boat.position + _boat.basis * LAMP
		var sweep := sin(_age * 0.9) * 2.5 if part != Part.SILENCE else 0.0
		var to := Vector3(0.6 + sweep, 1.0, 14.0)
		_beam.transform = _along(from, to, _eye)
		_search.look_at_from_position(PLACE + from, PLACE + to, Vector3.UP)
	for i in DECK.size():
		var cop: MeshInstance3D = _singles["COP%d" % i]
		# Whichever way the boat lies they stand with their faces to the crowd, and in their own shot to the lens.
		cop.transform = Transform3D(_boat.basis.inverse() * Basis(Vector3.UP, 0.12 * (0.5 - i)).scaled(Vector3.ONE * (SHORTER if i == 1 else 1.0)), DECK[i])
		_pose_cop(i)


## Straight faces all through: one take from the silence on, whose last beats go round.
func _pose_cop(i: int) -> void:
	(_singles["COP%d" % i] as MeshInstance3D).mesh = _art.figures["COP%d" % i][cop_picture(i)]


## Which picture of his take officer `i` is at.
func cop_picture(i: int) -> int:
	var since := 0.0
	if part == Part.SILENCE:
		since = t * bps
	elif part > Part.SILENCE:
		since = RavePartyArt.SILENCE_BEATS + t * bps
	var size: int = _art.figures["COP%d" % i].size()
	var n := maxi(int((since - RavePartyArt.COP_FROM) * RavePartyArt.PER_BEAT + 0.001), 0)
	return n if n < size else size - RavePartyArt.COP_LOOP + (n - size) % RavePartyArt.COP_LOOP


# --- light --------------------------------------------------------------------------------------

func _build_lights() -> void:
	_stage_light = OmniLight3D.new()
	_stage_light.omni_range = 34.0
	_stage_light.omni_attenuation = 0.8
	_stage_light.position = Vector3(0, 6.4, 7.0)
	_face_light = OmniLight3D.new()
	_face_light.omni_range = 15.0
	_face_light.light_color = Color("#ffe6cf")
	_search = SpotLight3D.new()
	_search.spot_range = 70.0
	_search.spot_angle = 17.0
	_search.spot_attenuation = 0.5
	_search.light_color = Color("#e6eeff")
	_search.light_energy = 9.0
	for l: Light3D in [_stage_light, _face_light, _search]:
		l.shadow_enabled = false
		add_child(l)
	_beam = MeshInstance3D.new()
	_beam.mesh = _shaft(0.08, 0.17)
	_beam.material_override = Models.glow_material()
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_beam)
	_shafts = _many(_shaft(0.085, 0.4), Models.glow_material(), 8)
	_shafts.visible_instance_count = 8


## A shaft of light in the damp air: one flat metre along -z, brightest at the lamp, turned to the lens by _along().
static func _shaft(wide: float, strong: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var alongs: Array[float] = [0.0, 0.08, 0.3, 1.0]
	for i in alongs.size() - 1:
		for k: float in [-1.0, 1.0]:
			for q: Array in [[0.0, i], [0.0, i + 1], [1.0, i + 1], [0.0, i], [1.0, i + 1], [1.0, i]]:
				var out: float = q[0]
				var far: float = alongs[q[1]]
				st.set_color(Color(1, 1, 1, (1.0 - out) * strong * pow(1.0 - far, 1.6)))
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2.ZERO)
				st.add_vertex(Vector3(k * out * lerpf(0.006, wide, far), 0, -far))
	return st.commit()


static func _along(from: Vector3, to: Vector3, eye: Vector3) -> Transform3D:
	var back := from - to
	var side := back.cross(eye - from)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var far := back.length()
	return Transform3D(Basis(side * far, back.cross(side), back), from)


func _pose_lights() -> void:
	var kick := 0.0 if Access.calm else pow(1.0 - fposmod(_beats, 1.0), 2.5)
	var silent := part == Part.SILENCE
	var cold := part >= Part.LIGHT and part != Part.DROP
	_stage_light.light_color = Color("#ff6a52") if not silent else Color("#7f8fb8")
	_stage_light.light_energy = 1.6 if silent else 4.0 + 4.5 * kick * (1.6 if part == Part.DROP else 1.0)
	var shot := _shot()
	var eye: Vector3 = shot[2]
	_face_light.position = eye + Vector3(-1.6, 1.9, 0)
	var red := part == Part.DROP and eye.z > 40.0  # the stage's light reaches the officers with the bass
	_face_light.light_color = Color("#cfdcff") if cold else Color("#ff7a5c") if red else Color("#ffe2c8")
	_face_light.light_energy = (2.6 if not red else 2.4 + 5.0 * kick) if eye.y < 4.0 else 0.0
	# The lamps over the stage: fans of red and white that swing on the beat, dark while everybody stands still.
	for i in 8:
		var x := (i - 3.5) * 0.85
		var swing := sin(_beats * PI * 0.25 + i * 0.9) * 5.0
		var to := Vector3(x * 2.6 + swing, 0.2 if i % 2 == 0 else 7.0, 13.0)
		var power := 0.0 if silent else 0.4 if Access.calm else (0.35 + 0.65 * kick) if (int(_beats) + i) % 2 == 0 else 0.12
		_shafts.set_instance_transform(i, _along(Vector3(x, 5.9, 1.5), to, _eye))
		_shafts.set_instance_color(i, (Color("#ff4a36") if i % 3 != 0 else Color("#ffe9d8")) * Color(1, 1, 1, power))


## Its own dry night, whatever the weather over the city: the same picture for everybody.
static func _night() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#10121f")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#8f9cd0")
	e.ambient_light_energy = 0.95
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	return e


# --- the clock ----------------------------------------------------------------------------------

## `host` holds the button and the skip word: the screen itself, not the city's own viewport this scene is in.
func begin(host: Node = null) -> void:
	part = Part.WIDE
	t = 0.0
	_age = 0.0
	_hushed_at = -INF
	in_time = false
	_was = {"projection": _cam.projection, "at": _cam.global_transform, "near": _cam.near, "far": _cam.far, "size": _cam.size, "fov": _cam.fov, "env": _cam.environment}
	_cam.environment = _night()
	_was["stars"] = _sky.get_shader_parameter(&"stars") if _sky != null else null
	if host != null:
		_build_ui(host)
	step(0.0)


func _process(dt: float) -> void:
	if not by_hand and part != Part.OVER and not _was.is_empty():
		step(minf(dt, 0.1))


## `dt` seconds on: the parts, the poses, the light and the lens.
func step(dt: float) -> void:
	_age += dt
	t += dt
	if part != Part.SILENCE:
		_beats = _heard() if music != null and music.playing and not by_hand else _beats + dt * bps
	if part < Part.OVER and t >= LASTS[part]:
		_next()
	if part == Part.OVER:
		return
	if _sky != null:
		_sky.set_shader_parameter(&"stars", 0.0)  # Warsaw's sky has none to see (F, 2026-12-23)
	_look()
	_pose_boat()
	_pose_people()
	_pose_lights()
	if _button != null:
		_button.visible = part == Part.LIGHT
		_button.pivot_offset = _button.size * 0.5
		_button.scale = Vector2.ONE * (1.0 + 0.06 * pow(1.0 - fposmod(_beats, 1.0), 2.0))
		_skip.visible = _age > GRACE and part != Part.LIGHT


func _heard() -> float:
	return (music.get_playback_position() + AudioServer.get_time_since_last_mix()) * bps


func _next() -> void:
	t = 0.0
	part = (part + 1) as Part
	match part:
		Part.LIGHT:
			Sfx.ui("police_lamp")
		Part.SILENCE:
			if music != null:
				music.stream_paused = true
		Part.DROP:
			_beats = 0.0
			if music != null:
				music.stream_paused = false
				music.play(0.0)
			Sfx.ui("scene_cheer")
			Access.buzz(60, 0.8)
		Part.OVER:
			_close()


## The player's tap: the music goes off.
func hush() -> void:
	if part == Part.LIGHT:
		in_time = true
		_hushed_at = _age
		Access.buzz(40, 0.6)
		_next()
		step(0.0)


func skip() -> void:
	if part != Part.OVER and _age > maxf(GRACE, _hushed_at + GRACE):
		part = Part.OVER
		_close()


## The picture and the sound go back to the game.
func _close() -> void:
	if _was.is_empty():
		return
	give_back()
	if music != null:
		music.stream_paused = false
	finished.emit()


## The camera as it was; also when the scene is taken away in the middle.
func give_back() -> void:
	if _was.is_empty() or not is_instance_valid(_cam):
		return
	_cam.projection = _was["projection"]
	_cam.near = _was["near"]
	_cam.far = _was["far"]
	_cam.size = _was["size"]
	_cam.fov = _was["fov"]
	_cam.environment = _was["env"]
	_cam.global_transform = _was["at"]
	if _sky != null:
		_sky.set_shader_parameter(&"stars", _was["stars"])
	_was = {}
	if _ui != null:
		_ui.queue_free()
		_ui = null
		_button = null


func _exit_tree() -> void:
	give_back()


func _shot() -> Array:
	var now := SHOTS[0]
	for s in SHOTS:
		if s[0] < part or (s[0] == part and t >= float(s[1])):
			now = s
	return now


func _look() -> void:
	var s := _shot()
	var since := t - float(s[1]) if s[0] == part else t
	var eye: Vector3 = s[2] + (s[5] as Vector3) * since
	if eye.y < 4.0:  # down there somebody holds the camera
		var alive := 0.3 if part == Part.SILENCE else 1.0
		var hit := 0.0 if part == Part.SILENCE else pow(1.0 - fposmod(_beats, 1.0), 3.0)
		eye += Vector3(sin(_age * 2.3), sin(_age * 3.1 + 1.0) - 0.9 * hit, 0.0) * 0.03 * alive * Access.shake()
	_eye = eye
	_city.rotation.y = CITY_TURN if part == Part.DROP and eye.z > 47.0 else 0.0
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.fov = s[4]
	_cam.near = 0.2
	_cam.far = 3200.0
	_cam.look_at_from_position(PLACE + eye, PLACE + (s[3] as Vector3), Vector3.UP)


# --- the screen ---------------------------------------------------------------------------------

func _build_ui(host: Node) -> void:
	_ui = Taps.new()
	_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	_ui.layer = LAYER
	_ui.pressed = _pressed
	host.add_child(_ui)
	var screen := host.get_viewport().get_visible_rect().size
	var m := ScreenPoints.measure(screen)
	var pt: float = m["pt"]
	_button = Button.new()
	_button.text = words["hush"]
	_button.focus_mode = Control.FOCUS_NONE
	_button.mouse_filter = Control.MOUSE_FILTER_IGNORE  # the whole screen is the button
	_button.add_theme_font_override("font", UiKit.font_for(700))
	_button.add_theme_font_size_override("font_size", roundi(34 * pt))
	for state: String in ["normal", "hover", "pressed"]:
		var red := UiKit.ALERT if state != "pressed" else UiKit.ALERT.darkened(0.2)
		var box := UiKit.box(red, red, pt, 18.0, 1.0, 18.0)
		box.content_margin_left = 44 * pt
		box.content_margin_right = 44 * pt
		_button.add_theme_stylebox_override(state, box)
	_button.add_theme_color_override("font_color", UiKit.ON_ALERT)
	_ui.add_child(_button)
	_button.reset_size()
	_button.position = Vector2((screen.x - _button.size.x) * 0.5, screen.y - _button.size.y - 34 * pt)
	_button.visible = false
	_skip = Label.new()
	_skip.text = words["skip"]
	_skip.add_theme_font_override("font", UiKit.font_for(500))
	_skip.add_theme_font_size_override("font_size", roundi(14 * pt))
	_skip.add_theme_color_override("font_outline_color", UiKit.ON_ALERT)
	_skip.add_theme_constant_override("outline_size", roundi(5 * pt))
	_skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_skip)
	_skip.reset_size()
	_skip.position = Vector2(screen.x - _skip.size.x - 30 * pt, 18 * pt)


## A tap anywhere is the button's while it shows, and skips the scene otherwise; so do a key, a pad's button and Back.
func _pressed(back: bool) -> void:
	if part == Part.LIGHT and not back:
		hush()
	elif part != Part.LIGHT or back:
		skip()


## The screen's own layer: it hears the taps, where the city's viewport does not.
class Taps:
	extends CanvasLayer

	var pressed: Callable

	func _input(event: InputEvent) -> void:
		# Godot sends a touch a second time as a mouse press: counted twice, CISZA! also skipped the scene.
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		var down: bool = (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey
				or event is InputEventJoypadButton) and event.is_pressed() and not event.is_echo()
		if not down:
			return
		get_viewport().set_input_as_handled()
		pressed.call(false)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_WM_GO_BACK_REQUEST:
			pressed.call(true)
