extends Node3D
## The Pawilon Tańca reel's street life (F 2026-12-11), --reel=pawilon: for the frame F shoots from over
## the Vistula (`--cam=175.3,-14.1,-972.8 --yaw=165.6 --pitch=-14.1 --size=131.3`, the 9:16 guide; evening), 8 cyclists
## and 2 e-scooters riding both ways along the boulevard's shared promenade by the pavilion, a row of
## parked cars along both kerbs of Wybrzeże Kościuszkowskie by BUW, and a few slow cars on that road
## (one a lime-green parody supercar, loud_cars.gd's wedge repainted, no taxi sign). All of it is posed
## from one clock (never driven: no lane graph, no AI), on the existing meshes and the one actor
## material: 4 MultiMeshes (bikes, scooters, cars, the supercar). Videos and stills only: built by
## promo_mode.gd `make_video_rigs` when the flag is given, nothing otherwise. The camera is not
## touched (use --cam / --yaw / --pitch / --size).

const Models := preload("res://scripts/models.gd")
const Boat := preload("res://scripts/boat.gd")
const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

## The boulevard's wide foot path (centrum.json paths, w 5.0), x, z.
const PROMENADE := [
	[202.0, -1074.0], [206.0, -1071.0], [246.0, -1035.0], [259.0, -1023.0], [269.0, -1015.0],
	[285.0, -1000.0], [307.0, -980.0], [310.0, -976.0], [322.0, -968.0], [335.0, -959.0], [359.0, -935.0],
]
## Wybrzeże Kościuszkowskie from the pavilion's end to BUW's corner with Lipowa (centrum.json roads
## 2017 and 2501, 7 m, two lanes), x, z.
const STREET := [
	[95.0, -1050.0], [124.0, -1014.0], [140.0, -994.0], [171.0, -956.0], [181.0, -943.0], [217.0, -899.0],
	[257.0, -848.0], [265.0, -836.0], [272.0, -828.0], [279.0, -821.0], [310.0, -783.0], [330.0, -759.0],
]
## The promenade stretch the riders work (m), centred on the pavilion's middle.
const BEAT := 250.0
const PAVILION := Vector2(205.0, -1012.0)
## Riders: [speed m/s, start phase 0..1, shirt, kind 0 bike / 1 Rowerilo / 2 cargo / 3 e-scooter].
const RIDERS := [
	[5.2, 0.05, "#d8362f", 0], [6.4, 0.30, "#2f6fd0", 1], [4.4, 0.52, "#f2c230", 0], [5.8, 0.77, "#35a85a", 0],
	[4.8, 0.15, "#f08a2c", 2], [6.8, 0.62, "#e8e8e4", 1], [5.5, 0.90, "#8f4fb5", 0], [4.2, 0.40, "#1f2a3c", 0],
	[6.0, 0.20, "#d8362f", 3], [5.0, 0.70, "#2f6fd0", 3],
]
## Parked cars: spacing along the kerb (m), the kerb's offset from the centreline (m), the share left empty.
const PARK_STEP := 10.5
const PARK_OFFSET := 2.6
const PARK_FROM := 190.0
const PARK_TO := 290.0
## The pool's size: the most cars the row can hold, both kerbs.
const PARK_CAP := 22
## Slow cars: [speed m/s, start phase 0..1, side +1 / -1 (right of travel), shape 0..3 or -1 the supercar, paint].
const SLOW := [
	[7.0, 0.10, 1.0, 0, "#b8bcc0"], [8.0, 0.55, 1.0, 2, "#2f4566"], [6.5, 0.30, -1.0, 1, "#2b2c2f"],
	[7.5, 0.75, -1.0, 3, "#e9e9e6"], [8.6, 0.42, -1.0, -1, "#98e000"],
]
## A driving car's offset from the centreline (m).
const DRIVE_OFFSET := 1.0
## The motor boat (F 2026-12-11, "the scripted boat going in the water"): a runabout cruising
## along the river past the pavilion BOAT_OUT m out from the quay, at BOAT_SPEED m/s, abreast of the pavilion BOAT_MID s into the take (the still's frame), its wake
## a flat foam V behind it.
const BOAT_OUT := 85.0
## Where it is at BOAT_MID (the vertical clip's first frames): m along the line from the pavilion's
## abreast point, at the vertical frame's left edge; it then runs right, across the frame in ~10 s.
const BOAT_AT := -40.5
## The runabout drawn larger than the race's (a bigger day cruiser at the reel's wide zoom).
const BOAT_SCALE := 1.8
const BOAT_SPEED := 9.0
const BOAT_MID := 4.5
const FOAM := Color("#ffffff")
## The wake's foam (see _draw_wake): a patch dropped every WAKE_STEP s, gone after WAKE_LIFE s, the
## arms thrown out at WAKE_SIDE m/s (about the Kelvin angle at BOAT_SPEED), drawn WAKE_Y m over the
## water's rest level (the river shader's ripples rise above it); the stern is BOAT_STERN m behind the hull's middle, the bow BOAT_BOW m ahead of the stern.
const WAKE_STEP := 0.05
const WAKE_LIFE := 6.0
const WAKE_SIDE := 3.0
const WAKE_Y := 0.45
const BOAT_STERN := 4.3
const BOAT_BOW := 8.0

## The roof garden for the take (F 2026-12-11, v4 pins 2 and 3): at 20:10 BUW's garden is shut (crowds.gd
## DECKS buw_lookout 8-20), so the drum's railing stood empty and nobody walked the lawn. The rig holds
## the lookout's site open GARDEN_OPEN to GARDEN_CLOSE (the game's hours stay), and a few strollers walk the
## garden's new paths (powisle.gd BUW_PATHS 4 to 6, no mapped footway reaches the deck there so the city's
## walkers never do). GARDEN_UP: the deck over the terrain, with the paving's 0.12.
const GARDEN_OPEN := 14.0
const GARDEN_CLOSE := 24.0
const GARDEN_UP := 15.12
## The paths the strollers walk, x, z (BUW_PATHS' last three).
const GARDEN_PATHS := [
	[[147.5, -947.3], [142.5, -947.7], [137.5, -947.5]],
	[[143.5, -947.6], [143.2, -953.0], [139.5, -958.0], [133.0, -961.5]],
	[[144.0, -947.6], [146.0, -943.0], [142.5, -940.2]],
]
## Strollers: [path, speed m/s, start phase 0..1, side offset m, shirt, trousers 0..1].
const STROLLERS := [
	[0, 1.1, 0.10, 0.5, "#d8362f", 0.3], [0, 0.9, 0.65, -0.5, "#e8e8e4", 0.7],
	[1, 1.2, 0.20, 0.4, "#2f6fd0", 0.2], [1, 1.0, 0.70, -0.4, "#f2c230", 0.8],
	[1, 1.3, 0.45, 0.5, "#35a85a", 0.5], [2, 1.0, 0.30, 0.4, "#8f4fb5", 0.4],
	[2, 1.2, 0.80, -0.4, "#f08a2c", 0.6],
]

## People on the balconies of the white blocks behind (F 2026-12-11: "someone standing on the balconies of the
## houses behind"): leszczynska.gd wk_blocks_a's three pavilions, their front (WK_A_FROM to WK_A_TO, u along it, v out
## to the street), each floor's slab top at ground + K45_FIRST + K45_STOREY k; the balconies run the whole front, 2 m deep.
const BAL_FROM := Vector2(255.3, -822.6)
const BAL_TO := Vector2(176.1, -925.3)
const BAL_BLOCKS := [[0.1, 34.7], [51.9, 82.0], [99.1, 129.7]]
const BAL_RUNS := [[0.0, 1.0, 2.0], [0.0, 1.0, 2.0], [0.0, 1.0, 2.0], [0.0, 1.0, 2.0]]
## [block, floor 0..3, place in its balcony run 0..1, pose 0 standing at the rail / 1 leaning on it / 2 looking at a
## phone, shirt, trousers 0..1]; the pairs stand a stride apart.
const BAL_PEOPLE := [
	[2, 1, 0.22, 0, "#e8e8e4", 0.3], [2, 1, 0.30, 0, "#d8362f", 0.7], [2, 2, 0.62, 1, "#2f6fd0", 0.2],
	[2, 3, 0.45, 2, "#f2c230", 0.5], [2, 0, 0.80, 0, "#8f4fb5", 0.4], [1, 2, 0.40, 0, "#35a85a", 0.6],
	[1, 3, 0.22, 1, "#f08a2c", 0.3], [1, 1, 0.52, 0, "#e8e8e4", 0.8], [1, 1, 0.60, 0, "#2f6fd0", 0.4],
	[0, 2, 0.70, 2, "#d8362f", 0.5], [0, 3, 0.45, 0, "#e8e8e4", 0.2],
]
## How far in from the glass rail they stand (m), and the lean's tilt (rad).
const BAL_REACH := 0.45
const BAL_LEAN := 0.22

var _map: Node = null
var _main: Node = null
var _t := 0.0
var _prom := Curve2D.new()
var _street := Curve2D.new()
var _beat0 := 0.0
var _bikes: MultiMesh
var _scoots: MultiMesh
var _cars: MultiMesh
var _super: MultiMesh
var _parked: Array = []  ## [position Vector2, yaw, shape, paint Color]
var _boat_line := Curve2D.new()
var _garden: Array[Curve2D] = []
var _walkers: MultiMesh
var _bal: MultiMesh
var _bal_at: Array[Vector3] = []  ## each balcony person's spot: x, floor-slab y, z
var _bal_dir := Vector2.ZERO
var _garden_y := 0.0
var _garden_held := false
var _boat: Node3D
var _water_y := 0.0
var _wake: MeshInstance3D
var _wake_mat: StandardMaterial3D


## Builds the rig under `world`; `v` is the --reel list (["pawilon", ...]).
static func make(_v: PackedStringArray, map: Node, world: Node3D, m: Node) -> Node3D:
	var r: Node3D = (load("res://scripts/promo_reel_pawilon.gd") as GDScript).new()
	r.name = "PromoReelPawilon"
	r._map = map
	r._main = m
	# Posed every frame from the clock: no physics interpolation (the project has it on).
	r.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(r)
	r._build()
	return r


func _ground(p: Vector2) -> float:
	return float(_map.call("ground_height", p.x, p.y)) if _map != null else 0.0


func _line(pts: Array) -> Curve2D:
	var c := Curve2D.new()
	for k: Array in pts:
		c.add_point(Vector2(k[0], k[1]))
	c.bake_interval = 0.5
	return c


func _build() -> void:
	_prom = _line(PROMENADE)
	_street = _line(STREET)
	_beat0 = clampf(_prom.get_closest_offset(PAVILION) - BEAT * 0.5, 0.0, maxf(_prom.get_baked_length() - BEAT, 0.0))
	_bikes = _new_mm(CityLife.bike_mesh(), 8)
	_scoots = _new_mm(CityLife.scooter_mesh(), 2)
	_cars = _new_mm(Models.traffic_mesh(0), PARK_CAP + SLOW.size() - 1)
	_super = _new_mm(Models.traffic_mesh(1), 1)
	_lay_parked()
	_build_boat()
	_build_garden()
	_build_balconies()
	_place(0.0)


func _new_mm(mesh: ArrayMesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = n
	InstanceBuffers.whiten(mm)
	# Instances start at the origin: a box of their own, or the whole pool is culled away from the quay.
	mm.custom_aabb = AABB(Vector3(-100.0, -20.0, -1300.0), Vector3(600.0, 100.0, 600.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Models.material()
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	return mm


## The kerb rows, once: a car every PARK_STEP m (a hash picks shape, paint and gaps), left and right,
## a hand's breadth of jitter in the spot and the angle so the row is not a ruler.
func _lay_parked() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260710
	var n := 0
	for side: float in [1.0, -1.0]:
		var s := PARK_FROM + (0.0 if side > 0.0 else PARK_STEP * 0.5)
		while s < PARK_TO and n < PARK_CAP:
			var shape := rng.randi_range(0, 3)
			var paints: Array = Models.TRAFFIC[0][shape]["paint"]
			var colour := Color(paints[rng.randi_range(0, paints.size() - 1)])
			var gap := rng.randf() < 0.12
			var jitter := rng.randf_range(-0.8, 0.8)
			var skew := rng.randf_range(-0.03, 0.03)
			if not gap:
				var f := _frame(_street, s + jitter)
				var p: Vector2 = f[0] + (f[2] as Vector2) * side * PARK_OFFSET
				# Both rows face the way the near lane goes (the side's traffic direction).
				var dir: Vector2 = f[1] if side > 0.0 else -(f[1] as Vector2)
				_parked.append([p, atan2(-dir.x, -dir.y) + skew, shape, colour])
				n += 1
			s += PARK_STEP + rng.randf_range(-0.4, 1.2)


## A curve's point, forward direction and right-of-travel direction (x, z; z south) at offset `s`.
func _frame(c: Curve2D, s: float) -> Array:
	var span_m := c.get_baked_length()
	var d := clampf(s, 0.0, span_m)
	var p := c.sample_baked(d)
	var q := c.sample_baked(minf(d + 1.5, span_m))
	var r := c.sample_baked(maxf(d - 1.5, 0.0))
	var fwd := (q - r).normalized()
	return [p, fwd, Vector2(-fwd.y, fwd.x)]


## The boat's line: the promenade pushed out over the water (away from the quay, to the camera's
## side) BOAT_OUT m, and the runabout with its wake on one node.
func _build_boat() -> void:
	var out := Vector2(0.249, -0.969)
	for k: Array in PROMENADE:
		var p := Vector2(k[0], k[1])
		var f := _frame(_prom, _prom.get_closest_offset(p))
		var n: Vector2 = f[2]
		if n.dot(out) < 0.0:
			n = -n
		_boat_line.add_point(p + n * BOAT_OUT)
	_boat_line.bake_interval = 0.5
	var mid := _boat_line.sample_baked(_boat_line.get_closest_offset(PAVILION))
	_water_y = float(_map.call("terrain_height", mid.x, mid.y)) if _map != null and _map.has_method("terrain_height") else _ground(mid)
	_boat = Node3D.new()
	_boat.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_boat)
	var hull := MeshInstance3D.new()
	hull.mesh = Boat.runabout_mesh(Color("#c8302c"), Color("#b08a5a"), Color("#f2f2ee"), Color("#3a2a20"))
	hull.material_override = Models.material()
	_boat.add_child(hull)
	_wake = MeshInstance3D.new()
	_wake.mesh = ImmediateMesh.new()
	_wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wake.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_wake_mat = StandardMaterial3D.new()
	_wake_mat.vertex_color_use_as_albedo = true
	_wake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_wake_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_wake_mat.roughness = 0.9
	# Drawn after the river (itself see-through): sorted by the node's origin, far off at the map's
	# middle, the foam went under the water (the cloud smoke's lesson: render_priority + an AABB).
	_wake_mat.render_priority = 1
	# A little of its own light: lit only by the evening sky the foam read lavender, not white.
	_wake_mat.emission_enabled = true
	_wake_mat.emission = Color(0.85, 0.82, 0.78)
	_wake_mat.emission_energy_multiplier = 0.35
	_wake.custom_aabb = AABB(Vector3(-5000.0, -100.0, -5000.0), Vector3(10000.0, 200.0, 10000.0))
	add_child(_wake)


## The wake (F 2026-12-11: "dynamic, not just a texture"): foam patches dropped behind the boat
## every WAKE_STEP s and left where they fell on the water. Each one drifts out sideways (the two
## Kelvin arms at +-WAKE_SIDE m/s, the prop wash slower and wider), grows, rocks and fades over
## WAKE_LIFE s, so the V opens behind the boat and the water closes up again far astern. Bow spray
## flicks out and up from the hull's sides. Everything is a function of the take's clock `t` (one
## ImmediateMesh rebuilt each frame): the same frame renders the same foam.
func _draw_wake(t: float, stern: Vector2, dirb: Vector2) -> void:
	var im := _wake.mesh as ImmediateMesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _wake_mat)
	var side := Vector2(-dirb.y, dirb.x)
	var y := _water_y + WAKE_Y
	var k_now := floori(t / WAKE_STEP)
	var n := int(WAKE_LIFE / WAKE_STEP)
	for i in range(n):
		var k := k_now - i
		var age := t - float(k) * WAKE_STEP
		if age < 0.0 or age > WAKE_LIFE:
			continue
		var u := age / WAKE_LIFE
		# Where the stern was when this patch was dropped (the boat runs straight at BOAT_SPEED).
		var at := stern - dirb * BOAT_SPEED * age
		var fade := pow(1.0 - u, 1.6)
		for lane in [-1, 0, 1]:
			var h := _hash(k * 3 + lane + 7)
			var h2 := _hash(k * 5 + lane * 11 + 3)
			var c := at
			var r := 0.0
			var a := 0.0
			if lane == 0:
				# Prop wash: churned white at the stern, a widening, wandering band behind.
				c += side * (h - 0.5) * (0.8 + 3.5 * u) + dirb * (h2 - 0.5) * 1.2
				r = 1.1 + 2.6 * sqrt(u) + 0.5 * h2
				a = fade * (0.7 + 0.3 * sin(t * 6.0 + h * 40.0)) * (1.0 if u > 0.1 else 1.3)
			else:
				# A Kelvin arm: thrown out to its side, a crest that breaks into patches.
				c += side * float(lane) * (1.0 + WAKE_SIDE * age + 0.6 * sin(age * 3.0 + h * 9.0)) + dirb * (h - 0.5) * 0.8
				# broken into whitecap clumps: a third of the drops leave a gap of open water
				if h < 0.33:
					continue
				r = 0.45 + 1.1 * u + 0.35 * h2
				a = fade * (0.5 + 0.5 * sin(t * 5.0 + h2 * 30.0))
			_foam_patch(im, Vector3(c.x, y + 0.002 * float(i % 7), c.y), r, h * TAU + t * (0.3 + h2), a)
	# Bow spray: droplets thrown out and up from both sides of the bow, falling back within 0.6 s.
	var bow := stern + dirb * BOAT_BOW
	var kd := floori(t / 0.03)
	for j in range(20):
		var kk := kd - j
		var age := t - float(kk) * 0.03
		var hs := _hash(kk * 13 + 1)
		var sd := -1.0 if hs < 0.5 else 1.0
		var v_out := 2.5 + 2.0 * _hash(kk * 17 + 2)
		var v_up := 2.0 + 1.5 * _hash(kk * 19 + 4)
		var p := bow - dirb * (BOAT_SPEED * age + 1.5 * _hash(kk * 23 + 5)) + side * sd * (1.0 + v_out * age)
		var hy := v_up * age - 4.9 * age * age
		if hy < 0.0:
			continue
		_foam_patch(im, Vector3(p.x, y + hy, p.y), 0.25 + 0.2 * hs, hs * TAU, 0.9 * (1.0 - age / 0.6))
	im.surface_end()


## One foam patch: a ragged flat hexagon on the water, `r` m across its middle, turned by `rot`,
## alpha `a`; its rim a shade bluer so overlapping patches read as churned water, not one disc.
static func _foam_patch(im: ImmediateMesh, c: Vector3, r: float, rot: float, a: float) -> void:
	if a <= 0.01:
		return
	var mid := Color(FOAM.r, FOAM.g, FOAM.b, clampf(a, 0.0, 1.0))
	var rim := Color(0.80, 0.88, 0.92, clampf(a * 0.35, 0.0, 1.0))
	for s in range(6):
		var a0 := rot + TAU * float(s) / 6.0
		var a1 := rot + TAU * float(s + 1) / 6.0
		var r0 := r * (0.75 + 0.5 * _hash(int(rot * 100.0) + s))
		var r1 := r * (0.75 + 0.5 * _hash(int(rot * 100.0) + (s + 1) % 6))
		im.surface_set_normal(Vector3.UP)
		im.surface_set_color(mid)
		im.surface_add_vertex(c)
		im.surface_set_color(rim)
		im.surface_add_vertex(c + Vector3(cos(a0) * r0, 0.0, sin(a0) * r0))
		im.surface_set_color(rim)
		im.surface_add_vertex(c + Vector3(cos(a1) * r1, 0.0, sin(a1) * r1))


## A repeatable 0..1 from an integer (the take's foam is the same every render).
static func _hash(n: int) -> float:
	var x := (n * 374761393 + 668265263) & 0x7fffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0x7fffffff
	return float(x & 0xffff) / 65535.0


## The garden's strollers: one MultiMesh of the city's person mesh (the pedestrians' material copy, legs
## swinging), posed from the take's clock in `_place`.
func _build_garden() -> void:
	for pts: Array in GARDEN_PATHS:
		_garden.append(_line(pts))
	var at := Vector2(147.0, -947.3)
	_garden_y = (float(_map.call("terrain_height", at.x, at.y)) if _map != null and _map.has_method("terrain_height") else _ground(at)) + GARDEN_UP
	_walkers = MultiMesh.new()
	_walkers.transform_format = MultiMesh.TRANSFORM_3D
	_walkers.use_custom_data = true
	InstanceBuffers.prepare(_walkers)
	_walkers.mesh = Models.person_mesh()
	_walkers.instance_count = STROLLERS.size()
	InstanceBuffers.whiten(_walkers)
	_walkers.custom_aabb = AABB(Vector3(100.0, -40.0, -1000.0), Vector3(100.0, 100.0, 100.0))
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.16)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _walkers
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)


## Holds the lookout's crowd site open for the take, once crowds.gd has built its sites (they come after
## this rig); the hours are the site's own dictionary entries, the game's table (DECKS) is untouched.
func _hold_garden_open() -> void:
	var crowds: Object = _main.get("crowds") if _main != null else null
	if crowds == null:
		return
	var by_id: Dictionary = crowds.get("by_id")
	if not by_id.has("buw_lookout"):
		return
	var site: Dictionary = (crowds.get("sites") as Array)[int(by_id["buw_lookout"])]
	site["open"] = GARDEN_OPEN
	site["close"] = GARDEN_CLOSE
	site["dirty"] = true
	_garden_held = true


## Strollers on the garden's paths, each walking its path to the end and back, facing the way it goes.
func _place_strollers(t: float) -> void:
	for i in STROLLERS.size():
		var sp: Array = STROLLERS[i]
		var c := _garden[int(sp[0])]
		var span_m := c.get_baked_length()
		var pp := _pingpong(float(sp[1]) * t + float(sp[2]) * span_m * 2.0, span_m)
		var f := _frame(c, float(pp[0]))
		var dir: Vector2 = f[1] if bool(pp[1]) else -(f[1] as Vector2)
		var p: Vector2 = f[0] + (f[2] as Vector2) * float(sp[3])
		var xf := Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)), Vector3(p.x, _garden_y, p.y))
		var col := Color(sp[4])
		_walkers.set_instance_transform(i, xf)
		_walkers.set_instance_custom_data(i, Color(col.r, col.g, col.b, float(sp[5])))


## The balcony people: one more MultiMesh of the person mesh with a still material (no leg swing), spots fixed once
## from the blocks' front and the ground under them, posed every frame with a small idle sway.
func _build_balconies() -> void:
	var a := (BAL_TO - BAL_FROM).normalized()
	var b := Vector2(-a.y, a.x)
	_bal_dir = b
	var g := INF
	for blk: Array in BAL_BLOCKS:
		for u: float in [blk[0], blk[1]]:
			for v: float in [0.0, -22.0]:
				var q := BAL_FROM + a * u + b * v
				var h := float(_map.call("terrain_height", q.x, q.y)) if _map != null and _map.has_method("terrain_height") else _ground(q)
				g = minf(g, h)
	if g == INF:
		g = 0.0
	for pp: Array in BAL_PEOPLE:
		var blk: Array = BAL_BLOCKS[int(pp[0])]
		var k := int(pp[1])
		var run: Array = BAL_RUNS[k]
		var f0: float = run[0]
		var f1: float = run[1]
		if int(pp[0]) == 1:
			var keep := f0
			f0 = 1.0 - f1
			f1 = 1.0 - keep
		var span: float = float(blk[1]) - float(blk[0]) - 1.6
		var ua: float = float(blk[0]) + 0.8 + span * f0
		var ub: float = float(blk[0]) + 0.8 + span * f1
		var u := lerpf(ua, ub, float(pp[2]))
		var v := float(run[2]) - BAL_REACH + (0.15 if int(pp[3]) == 1 else 0.0)
		var q := BAL_FROM + a * u + b * v
		_bal_at.append(Vector3(q.x, g + 4.4 + 3.65 * float(k), q.y))
	_bal = MultiMesh.new()
	_bal.transform_format = MultiMesh.TRANSFORM_3D
	_bal.use_custom_data = true
	InstanceBuffers.prepare(_bal)
	_bal.mesh = Models.person_mesh()
	_bal.instance_count = BAL_PEOPLE.size()
	InstanceBuffers.whiten(_bal)
	_bal.custom_aabb = AABB(Vector3(150.0, -40.0, -950.0), Vector3(120.0, 100.0, 140.0))
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.0)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _bal
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)


## Posed from the take's clock: facing the street (a phone reader a little aside), a leaner tipped forward over
## the rail, each with a slow sway of its own.
func _place_balconies(t: float) -> void:
	for i in _bal_at.size():
		var pp: Array = BAL_PEOPLE[i]
		var at := _bal_at[i]
		var pose := int(pp[3])
		var sway := sin(t * 0.8 + float(i) * 1.9)
		var yaw := atan2(-_bal_dir.x, -_bal_dir.y) + 0.07 * sway + (0.55 if pose == 2 else 0.0)
		var tilt := 0.0
		if pose == 1:
			tilt = -BAL_LEAN
		elif pose == 2:
			tilt = -0.12
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt + 0.02 * sway)
		var side := Vector2(-_bal_dir.y, _bal_dir.x) * (0.03 * sway)
		var col := Color(pp[4])
		_bal.set_instance_transform(i, Transform3D(basis, Vector3(at.x + side.x, at.y, at.z + side.y)))
		_bal.set_instance_custom_data(i, Color(col.r, col.g, col.b, float(pp[5])))


func _process(dt: float) -> void:
	_hold_clock()
	if _main != null and not bool(_main.get("_started")):
		return
	_t += dt
	if not _garden_held:
		_hold_garden_open()
	_place(_t)


## The take's light stands still (F 2026-12-11, v5: "the time changes, the shadows drift"): the game
## clock runs 30x, so a 14 s take moved the sun 7 game minutes. Held at --clock every frame (the
## story tick and Promo mode may set the speed back); only this rig, only with --reel=pawilon.
func _hold_clock() -> void:
	if _main == null:
		return
	var tod: Variant = _main.get("tod")
	if tod is Object and tod != null:
		(tod as Object).set("speed", 0.0)
		(tod as Object).set("hold_speed", 0.0)


## Triangle wave: where a ping-pong rider is after travelling `d` m on a stretch of `span_m` m, and
## whether he is going forward.
static func _pingpong(d: float, span_m: float) -> Array:
	var m := fposmod(d, span_m * 2.0)
	return [m, true] if m <= span_m else [span_m * 2.0 - m, false]


## A transform on the ground at `p`: yaw, nose pitched to the slope over `span` m.
func _pose(p: Vector2, yaw: float, span: float) -> Transform3D:
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var hf := _ground(p + fwd * span * 0.5)
	var hb := _ground(p - fwd * span * 0.5)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, atan2(hf - hb, span))
	return Transform3D(basis, Vector3(p.x, (hf + hb) * 0.5, p.y))


func _place(t: float) -> void:
	var nb := 0
	var ns := 0
	for r: Array in RIDERS:
		var pp := _pingpong(float(r[0]) * t + float(r[1]) * BEAT * 2.0, BEAT)
		var fwd := bool(pp[1])
		var f := _frame(_prom, _beat0 + float(pp[0]))
		var dir: Vector2 = f[1] if fwd else -(f[1] as Vector2)
		var right := Vector2(-dir.y, dir.x)
		var p: Vector2 = f[0] + right * 1.1
		var xf := _pose(p, atan2(-dir.x, -dir.y), 1.6)
		var c := Color(r[2])
		if int(r[3]) == 3:
			_scoots.set_instance_transform(ns, xf)
			_scoots.set_instance_custom_data(ns, Color(c.r, c.g, c.b, 0.0))
			ns += 1
		else:
			_bikes.set_instance_transform(nb, xf)
			_bikes.set_instance_custom_data(nb, Color(c.r, c.g, c.b, float(r[3])))
			nb += 1
	var n := 0
	for k: Array in _parked:
		_cars.set_instance_transform(n, _pose(k[0], float(k[1]), 3.6))
		var c: Color = k[3]
		_cars.set_instance_custom_data(n, Color(c.r, c.g, c.b, float(k[2])))
		n += 1
	var span_m := _street.get_baked_length()
	for sl: Array in SLOW:
		var fwd := float(sl[2]) > 0.0
		var d := fposmod(float(sl[0]) * t + float(sl[1]) * span_m, span_m)
		var f := _frame(_street, d if fwd else span_m - d)
		var dir: Vector2 = f[1] if fwd else -(f[1] as Vector2)
		var p: Vector2 = f[0] + (f[2] as Vector2) * (DRIVE_OFFSET if fwd else -DRIVE_OFFSET)
		var xf := _pose(p, atan2(-dir.x, -dir.y), 3.6)
		var c := Color(sl[4])
		if int(sl[3]) < 0:
			_super.set_instance_transform(0, xf)
			_super.set_instance_custom_data(0, Color(c.r, c.g, c.b, float(Models.TAXI_SUPERCAR)))
		else:
			_cars.set_instance_transform(n, xf)
			_cars.set_instance_custom_data(n, Color(c.r, c.g, c.b, float(sl[3])))
			n += 1
	_place_strollers(t)
	_place_balconies(t)
	if _boat != null:
		# A straight run along the river's line at the pavilion (no clamp at the line's ends: a clamped
		# boat sat still at the line's start until its time came).
		var fb := _frame(_boat_line, _boat_line.get_closest_offset(PAVILION))
		var dirb: Vector2 = -(fb[1] as Vector2)
		var pb: Vector2 = (fb[0] as Vector2) - dirb * BOAT_AT + dirb * BOAT_SPEED * (t - BOAT_MID)
		_boat.transform = Transform3D(Basis(Vector3.UP, atan2(dirb.x, dirb.y)) * Basis(Vector3.RIGHT, -0.05).scaled(Vector3.ONE * BOAT_SCALE), Vector3(pb.x, _water_y, pb.y))
		_draw_wake(t, pb - dirb * BOAT_STERN, dirb)
	# Unused slots (a thinner row than the pool) are hidden, not left at the origin.
	_cars.visible_instance_count = n
	_bikes.visible_instance_count = nb
	_scoots.visible_instance_count = ns
