extends Node3D
## A techno rave under a bridge for a still-shot reel (still_reel.gd "rave", F 2026-12-25: "a techno rave somewhere under
## a bridge, on the Praga side"). Videos only. A wall of loudspeakers stands against a stone pier, a DJ on a scaffold
## table before it, a crowd in black in front, lamps and lasers under the girders. The reel's clock drives it all:
## `pose(t)`, and every move sits on the music's beat, so the picture can be cut to the track.
##
## The reel file's line: "rave": {
##   "at": [x, z] and "facing": degrees the loudspeakers look (0 north, clockwise),
##   "bpm", "bars": how many bars of four beats the show has, "break": the bar (from 0) without a kick,
##   "crowd": how many dancers, "deep" and "wide": metres of the dance floor before the booth,
##   "roof": metres from the ground to the girders over the booth,
##   "lens": [[bar, right, up, back, yaw, pitch, fov, metres it rolls forward], ...]: from that bar on a real lens in the
##     rave's own metres (yaw 0 looks at the loudspeakers, + to the left) films, instead of the game's camera,
##   "heroes": [[x, back, degrees turned, move, beats late, look bits], ...]: dancers placed by hand before a low lens,
##   "far": ["s_X_Z", ...]: far map sectors shown in full (a landmark on the skyline),
##   "boat": [x, z, x, z]: the river police's way in the show's length}
## AW_LENS="r,u,b,yaw,pitch,fov,roll" tries another lens without touching the file.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Body := RiderModels.Body
const TramFleet := preload("res://scripts/tram_fleet.gd")
const OldTram := preload("res://scripts/old_tram.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const BoarModels := preload("res://scripts/boar_models.gd")

const NAME := "LEKKO TECHNO"  # F, 2026-12-26

const BLACK := Color("#17171a")
const CABINET := Color("#1c1c20")
const CONE := Color("#3b3b42")
const STEEL := Color("#6d7178")
const RED := Color("#ff2417")
const WHITE := Color("#fff4e6")
const SMOKE := Color("#7a6f78")
const GREEN := Color("#29ff6a")

const SKIN := Color("#a68f82")  # pale and tired, not tanned
## Bake one bar so each beat lands on an exact film picture, including the wrap back to zero.
const STEPS := 52  # thirteen pictures a beat
const BEATS := 4.0
enum Move { MARCH, STOMP, PUMP, SLICE, SWING, KICK, FIST, HEAD, NOD, UP, FAN, PHONE, STILL, DJ, CARRY, SIT, REST, POINT,
		GROOVE, SWEEP, TURN, COP_NOD, COP_DANCE, COP_LOOK }
const MOVES := Move.COP_DANCE + 1  # COP_LOOK is the officers' alone
## What a dancer wears, a bit each (the figure's own meaning for actor.gdshader's looks).
const LOOK_TEE := 0
const LOOK_CARGO := 1
const LOOK_BRAID := 2  ## Long ponytail
const LOOK_SHADES := 3
const LOOK_SHORTS := 4
const LOOK_CAP := 5
const LOOK_JACKET := 6  ## Track jacket and bob
const LOOK_FAIR := 7  ## Low bun
const LOOK_BARE := 8  # bare arms
const LOOK_CROP := 9
## Bare tubes at the loudspeakers: [x, metres long, tilt].
const TUBES := [[-7.0, 2.6, 0.12], [-4.9, 1.9, -0.1], [-2.15, 2.4, 0.05], [2.2, 2.4, -0.06], [4.85, 2.7, 0.14], [6.95, 1.9, -0.16]]
const HAZE_TUBES := 12
const HAZE_LOW := 18
const HAZE_JET := 32
const HAZES := 42
const CLODS := 56
## Eight small steps, nine full moves and three hand accents before the fan and phone draws.
const SHARE: Array[int] = [
	Move.NOD, Move.GROOVE, Move.NOD, Move.GROOVE, Move.NOD, Move.GROOVE, Move.NOD, Move.GROOVE,
	Move.MARCH, Move.STOMP, Move.SWING, Move.MARCH, Move.SLICE, Move.STOMP, Move.KICK, Move.SWEEP, Move.TURN,
	Move.PUMP, Move.POINT, Move.FIST,
]

## A figure made for one shot (dancer()'s third argument): the river police, and the pair that dances close to the lens.
enum Kit { NONE, POLICE, GIRL, BOY,
		ANGLER, GRANNY, COURIER, CLERK, UNCLE, FLAMINGO, BRIDE, TRACKSUIT }  # from ANGLER on: the odd ones, each with a body of their own
const PER_BEAT := STEPS / BEATS
const COP_TAKE := 156  ## pictures of the officers' take: twelve beats, the last four of them over and over
const COP_ROW := 1000  ## their row in _kits: this plus the officer's number
const PEEK := 1.2  ## the second officer's look at the first
## Where the two officers stand on the boat's deck.
const DECK: Array[Vector3] = [Vector3(-0.3, 1.02, 1.95), Vector3(-0.3, 1.02, 3.25)]
## The river's level under this bridge.
const RIVER := -23.0
const LAMP := Vector3(-0.75, 3.35, -0.9)  # the searchlight on the boat's roof

const CLOTHS := ["#17171a", "#1c1c20", "#141416", "#232327", "#1a1a1f", "#26262b", "#0c0c0e", "#303035"]
## The sheet of sand lies this far over the drawn ground.
const SAND := 0.14
const HALO := 0.07  ## how strong a street lamp's halo may be in the film
const LASERS := 6
const BEAMS := 8

var spec := {}
var beat := 0.4
var _map: Node
var _people: Array[Dictionary] = []
var _pools: Array[MultiMesh] = []
var _counts := PackedInt32Array()
var _cones: MultiMesh
var _cabinets: Array[Node3D] = []
var _rays: MultiMesh
var _shafts: MultiMesh
var _haze: MultiMesh
var _spots: Array[SpotLight3D] = []
var _washes: Array[OmniLight3D] = []
var _strobe: OmniLight3D
var _front: OmniLight3D
var _boat: Node3D
var _beacon: Array[MeshInstance3D] = []
var _boar: MultiMesh
var _piglet: MultiMesh
var _piglet_at := Transform3D.IDENTITY
var _collar: MeshInstance3D
var _grips: Array[MeshInstance3D] = []
var _kits := {}  # Vector2i(kit, move) -> its pictures
var _key: SpotLight3D
var _river: ShaderMaterial
var _search: SpotLight3D
var _blue: OmniLight3D
var _phones: MultiMesh
var _lenses: Array[PackedFloat32Array] = []
var _t := 0.0
var _sky: ShaderMaterial
var _far := false
var _tubes: MultiMesh
var _fence: MeshInstance3D
var _pier: MeshInstance3D  ## the dark pier over the inlet, only for lenses that look away from the stage
var _clods: MultiMesh
## Crates by the bank: x, the way they face, z.
var _seats: Array[Vector3] = [Vector3(-11.0, -1.2, 14.2), Vector3(-10.9, -2.0, 16.1), Vector3(-9.4, 3.1, 16.7)]


func setup(d: Dictionary, map: Node) -> void:
	name = "RaveShow"
	process_priority = 1000  # after main.gd has set its own camera
	spec = d
	_map = map
	beat = 60.0 / float(d.get("bpm", 150))
	var at: Array = d["at"]
	var y := float(map.call("terrain_height", at[0], at[1]))
	transform = Transform3D(Basis(Vector3.UP, PI - deg_to_rad(float(d.get("facing", 0.0)))), Vector3(at[0], y, at[1]))
	for v: Array in d.get("lens", []):
		_lenses.append(PackedFloat32Array(v))
	if OS.has_environment("AW_LENS"):
		_lenses = [PackedFloat32Array([0.0] + Array(OS.get_environment("AW_LENS").split_floats(",")))]
	_build_stage()
	_build_lamps()
	_build_people()
	_build_boat()
	pose(0.0)
	if OS.has_environment("AW_LENS_MAP"):
		survey()


## The ground at a spot of the show's own floor, in the show's own height.
func _ground(x: float, z: float) -> float:
	var w := transform * Vector3(x, 0.0, z)
	var h := float(_map.call("terrain_height", w.x, w.z))
	if _map.has_method("_drawn_height"):
		h = maxf(h, float(_map.call("_drawn_height", w.x, w.z)))
	return h - position.y


# --- the stage ----------------------------------------------------------------------------------

func _build_stage() -> void:
	var b := Body.new()
	var box := Models.fin(CABINET)
	var steel := Models.fin(STEEL)
	# Two stacks each side: subs at the foot, tops over them, set down by people in a hurry.
	var cones: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for side: float in [-1.0, 1.0]:
		for col in 2:
			var x := side * (2.9 + col * 1.32)
			var g := _ground(x, 0.6)
			var tall := 3
			for row in tall:
				var h := 1.22
				var turn := Basis(Vector3.UP, rng.randf_range(-0.05, 0.05) - side * 0.1)
				var xf := Transform3D(turn, Vector3(x + rng.randf_range(-0.03, 0.03), g + row * h, 0.6))
				b.block(xf, Vector3(0, h * 0.5, 0), Vector3(1.24, h - 0.05, 1.1), box if rng.randf() < 0.7 else Models.fin(Color("#33291d")))
				for dx: float in [-0.6, 0.6]:  # worn metal corners
					for dy: float in [0.06, h - 0.06]:
						b.block(xf, Vector3(dx, dy, 0.54), Vector3(0.09, 0.09, 0.06), Models.fin(Color("#5c6067")))
				if rng.randf() < 0.75:  # a sticker, half torn off
					b.block(xf * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.4, 0.4)), Vector3(rng.randf_range(-0.42, 0.42), rng.randf_range(0.12, 0.24), 0.553)), Vector3.ZERO, Vector3(rng.randf_range(0.12, 0.26), 0.1, 0.01),
							Models.fin([Color("#d8d2c4"), Color("#c9b53a"), Color("#b3352c"), Color("#3f8f7c")][rng.randi() % 4]))
				if row < 2:
					cones.append(xf * Transform3D(Basis.from_scale(Vector3(0.5, 0.5, 0.5)), Vector3(0, h * 0.5, 0.56)))
				else:
					for i in 2:
						cones.append(xf * Transform3D(Basis.from_scale(Vector3(0.26, 0.26, 0.3)), Vector3(-0.29 + 0.58 * i, h * 0.32, 0.56)))
					b.block(xf, Vector3(0, h * 0.74, 0.55), Vector3(0.9, 0.3, 0.05), Models.fin(Color("#0b0b0d")))
			# A strap holds the pile together, more or less.
			var sx := x + rng.randf_range(-0.2, 0.2)
			b.block(Transform3D.IDENTITY, Vector3(sx, g + tall * 0.61, 1.2), Vector3(0.05, tall * 1.22, 0.02), Models.fin(Color("#c2611c")))
	# The booth: a scaffold table with a cloth, two decks and a mixer; the lamps' bar over it on two stands.
	var g0 := _ground(0.0, 1.0)
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 0.35, 0.8), Vector3(4.2, 0.7, 2.2), Models.fin(Color("#2a241d")))
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 0.34, -1.2), Vector3(4.6, 0.68, 2.2), Models.fin(Color("#221d18")))
	# Behind it black sheeting on ropes, slashed and written on, and two tops hung in its corners.
	for i in 9:
		b.block(Transform3D(Basis(Vector3.UP, 0.06 * (1 if i % 2 else -1)), Vector3(-4.4 + 1.1 * i, g0 + 3.2, -0.88 + 0.02 * (i % 2))), Vector3.ZERO, Vector3(1.2, 6.2, 0.03), Models.fin(Color("#0f0f12") if i % 2 else Color("#17171b")))
	_letters(b, Transform3D(Basis(Vector3.BACK, 0.05), Vector3(-0.1, g0 + 3.95, -0.8)), "KTO PYTA", 1.1, Color("#c9c4b6"))
	_letters(b, Transform3D(Basis(Vector3.BACK, -0.04), Vector3(0.12, g0 + 3.52, -0.8)), "NIE TANCZY", 1.3, Color("#c9c4b6"))
	for side: float in [-1.0, 1.0]:
		var hung := Transform3D(Basis(Vector3.UP, side * -0.5) * Basis(Vector3.RIGHT, 0.35), Vector3(side * 1.95, g0 + 4.35, -0.2))
		b.block(hung, Vector3.ZERO, Vector3(0.95, 0.62, 0.6), Models.fin(CABINET))
		for x: float in [-0.22, 0.22]:
			b.turned(hung * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0, 0.31)), [[0.0, 0.19, 0.19], [0.02, 0.18, 0.18], [-0.05, 0.07, 0.07], [-0.02, 0.0, 0.0]], 12, Models.fin(CONE))
		b.tube(hung * Vector3(0, 0.3, 0), Vector3(side * 1.95, g0 + 5.65, 1.1), 0.02, steel)
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 1.22, 1.45), Vector3(3.0, 1.06, 0.7), Models.fin(BLACK))
	for x: float in [-6.9, 6.9]:
		var g := _ground(x, 1.2)
		b.tube(Vector3(x, g, 1.2), Vector3(x, g0 + 5.9, 1.2), 0.07, steel)
		for a: float in [-0.8, 0.8]:
			b.tube(Vector3(x, g + 1.3, 1.2), Vector3(x + a, _ground(x + a, 1.2), 1.2), 0.04, steel)
	for y: float in [5.6, 5.95]:
		b.tube(Vector3(-7.1, g0 + y, 1.2), Vector3(7.1, g0 + y, 1.2), 0.06, steel)
	for i in 14:
		b.tube(Vector3(-7.0 + i, g0 + 5.6 + 0.35 * (i % 2), 1.2), Vector3(-6.0 + i, g0 + 5.6 + 0.35 * ((i + 1) % 2), 1.2), 0.03, steel)
	for i in BEAMS:
		b.block(Transform3D(Basis(Vector3.RIGHT, 0.5), _lamp_at(i)), Vector3.ZERO, Vector3(0.34, 0.4, 0.34), Models.fin(BLACK))
	# The generator at the side, its cable to the stacks, two crates.
	var gx := 10.5
	var gg := _ground(gx, 3.0)
	b.block(Transform3D.IDENTITY, Vector3(gx, gg + 0.55, 3.0), Vector3(1.5, 0.9, 0.9), Models.fin(Color("#c8412e")))
	b.block(Transform3D.IDENTITY, Vector3(gx, gg + 0.12, 3.0), Vector3(1.7, 0.2, 1.05), Models.fin(BLACK))
	b.pipe([Vector3(gx, gg + 0.15, 2.4), Vector3(gx - 1.6, _ground(gx - 1.6, 2.2) + 0.06, 2.2), Vector3(6.0, _ground(6.0, 1.4) + 0.06, 1.4)], 0.04, Models.fin(Color("#d98a1f")))
	for i in 3:
		b.block(Transform3D(Basis(Vector3.UP, 0.3 * i), Vector3(gx - 0.4 + 0.75 * i, _ground(gx, 4.4), 4.4 + 0.2 * i)), Vector3(0, 0.2, 0), Vector3(0.6, 0.4, 0.42), Models.fin(Color("#33405a") if i != 1 else Color("#6b2c2c")))
	_add(b.s)
	_build_cloth(g0)
	_build_sand()
	_build_dirt()
	# The loudspeakers' cones move with the kick.
	var disc := Body.new()
	var facing := Basis(Vector3.RIGHT, PI / 2.0)
	disc.turned(Transform3D(facing, Vector3.ZERO), [[0.0, 1.0, 1.0], [0.06, 0.96, 0.96], [-0.1, 0.4, 0.4], [-0.02, 0.0, 0.0]], 12, Models.fin(CONE))
	_cones = _multi(_mesh_of(disc.s), Models.material(), cones.size(), false, true)
	for i in cones.size():
		_cones.set_instance_transform(i, cones[i])
		_cones.set_instance_custom_data(i, Color(1, 1, 1, 0))
	set_meta("cones", cones)


## The bank here is trodden sand (the game has grass and a paved path): a sheet over the floor, its edge uneven.
## The name over the stage: a black cloth tied to the lamps' bar by hand, creased and sagging, the words on it in white
## spray paint (F, 2026-12-26). It hangs before the bar and the wires, so nothing crosses the letters.
func _build_cloth(g0: float) -> void:
	var wide := 6.6
	var high := 1.7
	var nx := 66
	var ny := 16
	var at := func(i: int, j: int) -> Vector3:
		var u := i / float(nx)
		var v := j / float(ny)
		var tie := absf(sin(u * PI * 5.0))  # held at six places, hanging through between them
		var y := g0 + 5.78 - v * high - 0.13 * tie * (1.0 - 0.6 * v) - 0.05 * sin(u * 4.0) * v
		var fold := 0.05 * sin(u * 31.0 + v * 2.2) * (0.35 + 0.65 * v) + 0.035 * sin(u * 13.0 - v * 5.0) + 0.03 * sin(v * 9.0 + u * 7.0)
		return Vector3((u - 0.5) * wide * (1.0 - 0.02 * v), y, 1.72 + fold)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in nx:
		for j in ny:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				st.set_uv(Vector2((i + q.x) / float(nx), (j + q.y) / float(ny)))
				st.add_vertex(at.call(i + q.x, j + q.y))
	st.index()
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(_spray(NAME))
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true  # enough to be read when the lamps are off
	mat.emission_texture = mat.albedo_texture
	mat.emission_energy_multiplier = 0.3
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)
	var b := Body.new()
	var rope := Models.fin(Color("#b9b3a4"))
	for k in 6:
		var top: Vector3 = at.call(roundi(k * nx / 5.0), 0)
		b.tube(top + Vector3(0, -0.04, 0), Vector3(top.x + 0.05 * sin(k * 2.0), g0 + 6.0, 1.22), 0.014, rope)
		b.block(Transform3D(Basis(Vector3.BACK, 0.5 * sin(k * 3.1)), top + Vector3(0.0, 0.0, 0.03)), Vector3.ZERO, Vector3(0.07, 0.09, 0.05), rope)
	_add(b.s)


## Words sprayed by one unsteady hand: soft round dabs along each letter's strokes, a mist beside them, some paint that ran.
static func _spray(text: String) -> Image:
	var size := Vector2i(1320, 340)
	var img := Image.create(size.x, size.y, true, Image.FORMAT_RGB8)
	img.fill(Color("#0b0b0d"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 138
	var strokes := {
		"L": [[0, 0, 0, 1, 0.62, 0.98]], "E": [[0.62, 0.02, 0, 0, 0, 1, 0.64, 0.98], [0, 0.5, 0.5, 0.47]],
		"K": [[0, 0, 0.02, 1], [0.62, 0, 0.03, 0.56, 0.66, 1]], "T": [[-0.04, 0.03, 0.7, 0], [0.33, 0, 0.35, 1]],
		"H": [[0, 0, 0, 1], [0.62, 0, 0.64, 1], [0, 0.52, 0.62, 0.48]], "N": [[0, 1, 0.02, 0, 0.6, 1, 0.62, 0]],
		"O": [[0.33, 0, 0.1, 0.12, 0, 0.5, 0.1, 0.88, 0.33, 1, 0.56, 0.88, 0.66, 0.5, 0.56, 0.12, 0.3, 0.01]],
		"C": [[0.62, 0.14, 0.36, 0, 0.1, 0.12, 0, 0.5, 0.1, 0.88, 0.36, 1, 0.64, 0.84]]}
	var dab := func(c: Vector2, r: float, strength: float) -> void:
		for y in range(maxi(0, int(c.y - r)), mini(size.y, int(c.y + r) + 1)):
			for x in range(maxi(0, int(c.x - r)), mini(size.x, int(c.x + r) + 1)):
				var a := smoothstep(1.0, 0.72, Vector2(x, y).distance_to(c) / r) * strength
				if a > 0.0:
					img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color("#eceae2"), a))
	var x := 62.0
	for ch in text:
		if ch == " ":
			x += 58.0
			continue
		var h := 218.0 + rng.randf_range(-12.0, 12.0)
		var o := Vector2(x, 58.0 + rng.randf_range(-10.0, 10.0))
		var tilt := rng.randf_range(-0.05, 0.05)
		for line: Array in strokes[ch]:
			var last := Vector2.ZERO
			for k in range(0, line.size(), 2):
				var p := (Vector2(float(line[k]) * 124.0, float(line[k + 1]) * h) + Vector2(rng.randf_range(-4.0, 4.0), rng.randf_range(-4.0, 4.0))).rotated(tilt) + o
				if k > 0:
					var n := int(last.distance_to(p) / 5.0) + 1
					for i in n:
						var c := last.lerp(p, i / float(n))
						dab.call(c, 14.5 + rng.randf_range(-1.0, 1.0), 0.85)
						if rng.randf() < 0.5:  # the mist
							dab.call(c + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(14.0, 30.0), rng.randf_range(1.2, 2.6), 0.55)
				last = p
			if rng.randf() < 0.6:  # it ran
				var long := rng.randf_range(16.0, 46.0)
				for i in int(long / 3.0):
					dab.call(last + Vector2(0, 8.0 + i * 3.0), 3.6 - 1.4 * i * 3.0 / long, 0.9)
		x += 124.0 * 0.66 + 27.0
	img.generate_mipmaps()
	return img


func _build_sand() -> void:
	var s := Models.Shape.new()
	var step := 0.75
	var inside := func(x: float, z: float) -> bool:
		var e := Vector2(x / 17.5, (z - 20.0) / 22.0)
		return pow(absf(e.x), 3.0) + pow(absf(e.y), 3.0) < 1.0 + 0.13 * sin(x * 0.9 + z * 0.35) + 0.1 * sin(z * 0.8 - x * 0.4)
	for i in range(-28, 28):
		for j in range(-4, 64):
			var x := i * step
			var z := j * step
			if not inside.call(x + step * 0.5, z + step * 0.5):
				continue
			var p: Array[Vector3] = []
			for c: Vector2 in [Vector2(x, z), Vector2(x + step, z), Vector2(x + step, z + step), Vector2(x, z + step)]:
				var j2 := c + Vector2(sin(c.y * 3.1 + c.x), cos(c.x * 2.7 - c.y)) * 0.2
				p.append(Vector3(j2.x, _ground(j2.x, j2.y) + SAND, j2.y))
			var tone := 0.5 + 0.5 * sin(x * 2.3 + z * 1.7) * sin(z * 0.9 - x)
			var edge := pow(absf(x / 17.5), 3.0) + pow(absf((z - 20.0) / 22.0), 3.0)
			var f := Models.fin(Color("#322f2b").lerp(Color("#4a463f"), tone).lerp(Color("#3c5232"), 0.75 * smoothstep(0.6, 1.05, edge)))
			s.tri(p[0], p[1], p[2], f, Vector3.UP)
			s.tri(p[0], p[2], p[3], f, Vector3.UP)
	# Not pulled towards the camera like the city's ground: that hid everybody's feet and shins (F, 2026-12-26). The city's
	# own ground is left out under it instead (_clear_ground).
	var sh := Shader.new()
	sh.code = """shader_type spatial;
varying vec3 at;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float lumps(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float mud(vec2 p) {
	float h = lumps(p * 1.3) * 0.45 + lumps(p * 4.1) * 0.3 + lumps(p * 11.0) * 0.25;
	vec2 c = floor(p / 0.46);
	float turn = hash(c + 3.7) * 6.283;
	vec2 q = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * (fract(p / 0.46) - 0.5) * 0.46;
	float boot = 1.0 - smoothstep(0.8, 1.05, length(q / vec2(0.06 - 0.012 * step(q.y, 0.0), 0.155)));
	return h - boot * step(0.35, hash(c)) * (0.2 + 0.12 * step(0.5, fract(q.y * 26.0)));
}
void vertex() {
	at = VERTEX;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
}
void fragment() {
	// Trodden sand: lumps and boot prints, only damp where it lies low, so it never shines in the lamps' colour.
	float h = mud(at.xz);
	vec2 e = vec2(0.03, 0.0);
	vec2 g = vec2(mud(at.xz + e.xy) - h, mud(at.xz + e.yx) - h) / e.x;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(-g.x, 6.0, -g.y)), 0.0)).xyz);
	float wet = smoothstep(0.44, 0.2, h);
	ALBEDO = pow(COLOR.rgb, vec3(2.2)) * mix(0.2, 1.3, smoothstep(0.12, 0.72, h));
	ROUGHNESS = mix(0.97, 0.8, wet);
	SPECULAR = mix(0.04, 0.12, wet);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_add(s).material_override = mat
	_build_bank(mat)


## Round the rave nothing is a park: a rough meadow with trodden ways instead of the game's lawn and paved path, the
## river black in its inlet, and between them stones, driftwood and reeds in place of a kerb.
func _build_bank(mat: ShaderMaterial) -> void:
	var land := Models.Shape.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var water := Models.Shape.new()
	var step := 1.25
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var near := func(flat: Array) -> PackedVector2Array:  # an outline in the show's own frame, if any of it is here
		var out := PackedVector2Array()
		var close := false
		for k in range(0, flat.size() - 1, 2):
			var v := transform.affine_inverse() * Vector3(flat[k], 0.0, flat[k + 1])
			out.append(Vector2(v.x, v.z))
			close = close or Vector2(v.x, v.z - 30.0).length() < 90.0
		return out if close else PackedVector2Array()
	var pools: Array[PackedVector2Array] = []
	for a: Dictionary in city["areas"]:
		if a["k"] == "water":
			var o: PackedVector2Array = near.call(a["p"])
			if not o.is_empty():
				pools.append(o)
	var wet := func(x: float, z: float) -> bool:
		for o in pools:
			if Geometry2D.is_point_in_polygon(Vector2(x, z), o):
				return true
		return false
	var level := RIVER - position.y
	var edge: Array[Vector3] = []
	# The drawn shore has a wall and a stone kerb: earth slid over them, uneven, down into the water.
	for ring in pools:
		var o := ring.duplicate()
		o.append(ring[0])
		var last: Array[Vector3] = []
		for k in o.size() - 1:
			var m := maxi(1, roundi(o[k].distance_to(o[k + 1]) / 1.1))
			for i in m:
				var c := o[k].lerp(o[k + 1], float(i) / m)
				if c.length() > 100.0:
					last = []
					continue
				var out := (o[k + 1] - o[k]).normalized().orthogonal()
				if not wet.call(c.x + out.x * 0.8, c.y + out.y * 0.8):
					out = -out
				var bump := sin(c.x * 1.3 + c.y * 0.7) + 0.6 * sin(c.y * 2.1 - c.x)
				var w := transform * Vector3(c.x, 0, c.y)
				var crest := maxf(_ground(c.x, c.y), float(_map.call("_shore_wall_top", Vector2(w.x, w.z), float(_map.call("terrain_height", w.x, w.z)))) - position.y) + 0.12 + 0.1 * bump
				if absf(c.x) < 16.0 and c.y < 48.0:  # where the crowd comes down to the water it is trodden low
					crest = minf(crest, _ground(c.x - out.x * 2.0, c.y - out.y * 2.0) + 0.62 + 0.04 * bump)
				var row: Array[Vector3] = []
				for q: Vector2 in [Vector2(2.6 + 0.7 * bump, level - 0.25), Vector2(1.1 + 0.3 * bump, lerpf(level, crest, 0.45)), Vector2(0.2, crest), Vector2(-1.3, crest - 0.05), Vector2(-2.9 - 0.4 * bump, 1e6)]:
					var g := c + out * q.x
					row.append(Vector3(g.x, q.y if q.y < 1e5 else _ground(g.x, g.y) + SAND - 0.02, g.y))
				if not last.is_empty():
					for j in 4:
						var f := Models.fin([Color("#25211a"), Color("#3a3327"), Color("#39351f"), Color("#2b3019")][j].lightened(0.03 * (1.0 + bump)))
						land.tri(last[j], last[j + 1], row[j + 1], f, Vector3.UP)
						land.tri(last[j], row[j + 1], row[j], f, Vector3.UP)
				last = row
				edge.append(row[1])
	var meadow: Array[Vector3] = []
	for i in range(-36, 48):
		for j in range(-18, 66):
			var x := i * step
			var z := j * step
			if pow(absf((x + 0.6) / 17.5), 3.0) + pow(absf((z - 19.4) / 22.0), 3.0) < 0.62:
				continue  # the mud lies here
			var p: Array[Vector3] = []
			var low := 0
			for c: Vector2 in [Vector2(x, z), Vector2(x + step, z), Vector2(x + step, z + step), Vector2(x, z + step)]:
				var c2 := c + Vector2(sin(c.y * 2.1 + c.x), cos(c.x * 1.7 - c.y)) * 0.3
				low += int(wet.call(c2.x, c2.y))
				p.append(Vector3(c2.x, _ground(c2.x, c2.y) + SAND - 0.03, c2.y))
			if low > 0:
				var q: Array[Vector3] = []
				for v in p:
					q.append(Vector3(v.x, level, v.z))
				var f := Models.fin(Color.BLACK)
				water.tri(q[0], q[1], q[2], f, Vector3.UP)
				water.tri(q[0], q[2], q[3], f, Vector3.UP)
			if low == 0:
				# A way from the path to the music, trodden by three hundred pairs of boots, and one down to the water.
				var way := minf(absf(z - 34.0 + (x - 14.0) * 0.12 + 1.6 * sin(x * 0.3)), absf(z - 12.0 - (x - 14.0) * 0.5 + sin(x * 0.4)) if x > 10.0 else 99.0)
				var tone := 0.5 + 0.5 * sin(x * 0.7 + z * 0.31) * sin(z * 0.53 - x * 0.2)
				var grass := Color("#1c2417").lerp(Color("#2f3a20"), tone).lerp(Color("#4a4030"), smoothstep(2.4, 0.8, way))
				var f := Models.fin(grass)
				land.tri(p[0], p[1], p[2], f, Vector3.UP)
				land.tri(p[0], p[2], p[3], f, Vector3.UP)
				if way > 1.6 and rng.randf() < 0.75 and (absf(x) > 15.0 or z < -2.0):
					meadow.append(p[0] + Vector3(rng.randf(), 0, rng.randf()))
	_add(land).material_override = mat
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;
uniform vec3 glow = vec3(0.0);
uniform vec3 blue = vec3(0.0);
uniform vec2 boat = vec2(6.0, 46.5);
varying vec3 at;
void vertex() {
	at = VERTEX;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	view.z += min(mix(0.6, 2.4, smoothstep(5.0, 9.0, length(VERTEX.xz - boat))), -view.z * 0.2);
	vec4 near = PROJECTION_MATRIX * view;
	POSITION.z = near.z / near.w * POSITION.w;
}
void fragment() {
	vec2 p = at.xz;
	float a = sin(p.x * 0.45 + TIME * 0.9 + 1.7 * sin(p.y * 1.1)) + sin(p.y * 6.3 - TIME * 1.6 + 1.6 * sin(p.x * 0.9)) + 0.8 * sin(p.x * 2.3 + p.y * 9.1 + TIME * 2.4);
	float crest = smoothstep(1.1, 2.4, a);
	float bank = smoothstep(62.0, 39.0, at.z);  // the rave's red lies on the water in broken strips
	float gusts = 0.5 + 0.5 * sin(p.x * 0.31 + 2.0 * sin(p.y * 0.17)) * sin(p.y * 0.43 + p.x * 0.12 + TIME * 0.15);  // calm water between them
	float tide = 0.5 + 0.5 * sin(p.x * 0.23 - p.y * 0.4 + TIME * 0.3);
	ALBEDO = vec3(0.0016, 0.0032, 0.006) * (1.0 + tide) + crest * gusts * gusts * (vec3(0.004, 0.008, 0.014) + glow * bank * smoothstep(20.0, 4.0, abs(p.x)) * 0.45 + blue * 0.6 * smoothstep(18.0, 3.0, length(p - boat)));
}"""
	_river = ShaderMaterial.new()
	_river.shader = sh
	_add(water).material_override = _river
	# Reeds in clumps, stones and a few logs along the waterline.
	var b := Body.new()
	for k in edge.size():
		var e := edge[k]
		if absf(e.x) < 11.0 and e.z < 45.0:  # trodden flat where the crowd ends
			if rng.randf() < 0.5:
				b.ball(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), e), Vector3(0.3, 0.16, 0.22) * rng.randf_range(0.6, 1.5), 6, Models.fin(Color("#3b3a38").darkened(rng.randf() * 0.4)))
			continue
		if sin(e.x * 0.45 + 1.0) + sin(e.z * 0.61) > -0.5:
			for i in 9:
				var o := e + Vector3(rng.randf_range(-0.9, 0.9), -0.1, rng.randf_range(-0.9, 0.9))
				var h := rng.randf_range(1.1, 2.5)
				var tip := o + Vector3(rng.randf_range(-0.35, 0.35), h, rng.randf_range(-0.35, 0.35))
				b.tube(o, tip, 0.035, Models.fin(Color("#4a5230").lerp(Color("#7a6d42"), rng.randf())), 3, 0.012)
				if i % 3 == 0:
					b.tube(tip, tip + (tip - o).normalized() * 0.3, 0.055, Models.fin(Color("#4b3421")), 4)
		else:
			for i in 3:
				b.ball(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), e + Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.7, 0.7))), Vector3(0.5, 0.3, 0.38) * rng.randf_range(0.5, 1.4), 6, Models.fin(Color("#57554f").darkened(rng.randf() * 0.45)))
	for q: Vector3 in meadow:
		for i in 3:
			var o := q + Vector3(rng.randf_range(-0.5, 0.5), -0.05, rng.randf_range(-0.5, 0.5))
			b.tube(o, o + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.35, 0.95), rng.randf_range(-0.2, 0.2)), 0.05, Models.fin(Color("#2c3a1c").lerp(Color("#5b5a34"), rng.randf())), 3, 0.01)
	# Bikes thrown down by the way in, one on another.
	for i in 16:
		var x := 19.0 + i * 0.95 + rng.randf_range(-0.2, 0.2)
		var z := 29.4 + sin(i * 1.7) * 0.5
		var at := Transform3D(Basis(Vector3.UP, 0.25 + rng.randf_range(-0.25, 0.25)) * Basis(Vector3.BACK, rng.randf_range(0.1, 0.35) if i % 5 else 1.35), Vector3(x, _ground(x, z) + SAND, z))
		var paint := Models.fin([Color("#a3262a"), Color("#c8ccd2"), Color("#2e5a7a"), Color("#1c1c20"), Color("#c79a2b")][i % 5])
		var tyre := Models.fin(Color("#0f0f11"))
		for wz: float in [-0.52, 0.52]:
			for t in 10:
				var a := TAU * t / 10.0
				var c := TAU * (t + 1) / 10.0
				b.tube(at * Vector3(0, 0.34 + 0.33 * sin(a), wz + 0.33 * cos(a)), at * Vector3(0, 0.34 + 0.33 * sin(c), wz + 0.33 * cos(c)), 0.022, tyre)
		b.pipe([at * Vector3(0, 0.34, 0.52), at * Vector3(0, 0.86, 0.22), at * Vector3(0, 0.82, -0.4), at * Vector3(0, 0.34, -0.52), at * Vector3(0, 0.98, -0.36)], 0.022, paint)
		b.pipe([at * Vector3(0, 0.86, 0.22), at * Vector3(0, 0.32, 0.02), at * Vector3(0, 0.82, -0.4)], 0.022, paint)
		b.tube(at * Vector3(-0.27, 1.02, -0.36), at * Vector3(0.27, 1.02, -0.36), 0.018, tyre)
		b.block(at, Vector3(0, 0.93, 0.24), Vector3(0.12, 0.05, 0.25), tyre)
		b.block(at, Vector3(0, 0.75, 0.62), Vector3(0.04, 0.04, 0.03), Models.fin(Color("#ff3020"), Models.LIT_SIGN))
	_add(b.s)


func _lamp_at(i: int) -> Vector3:
	return Vector3(lerpf(-6.3, 6.3, i / float(BEAMS - 1)), 5.35, 1.35)


func _mesh_of(s: Models.Shape) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = s.pos
	arrays[Mesh.ARRAY_NORMAL] = s.nrm
	arrays[Mesh.ARRAY_COLOR] = s.col
	arrays[Mesh.ARRAY_TEX_UV] = s.uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


func _add(s: Models.Shape) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_of(s)
	mi.material_override = Models.material()
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi


func _multi(mesh: Mesh, mat: Material, n: int, colours: bool, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colours
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-300, -60, -300), Vector3(600, 160, 600))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	return mm


# --- light --------------------------------------------------------------------------------------

## Light one can see in the smoke: added to the picture, brightest where the shaft is looked through.
static func _air(soft_round: bool) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
void vertex() {
	%s
}
void fragment() {
	float a = COLOR.a;
	%s
	ALBEDO = COLOR.rgb * a;
}""" % ["MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);" if soft_round else "",
			"a *= pow(clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0), 1.8);" if soft_round else "a *= pow(abs(dot(normalize(NORMAL), VIEW)), 1.6);"]
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = 1  # after the post quad, as glow.gdshader's lights
	return m


## A shaft along +y, one metre long and one wide at its far end.
static func _shaft(near: float, fade: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 16
	var rings := [[0.0, near, 1.0], [0.12, lerpf(near, 1.0, 0.12), 0.62], [0.45, lerpf(near, 1.0, 0.45), 0.24], [1.0, 1.0, 0.0 if fade else 0.5]]
	for r in rings.size() - 1:
		for i in n:
			for q: Array in [[r, i], [r, i + 1], [r + 1, i + 1], [r, i], [r + 1, i + 1], [r + 1, i]]:
				var a := TAU * int(q[1]) / n
				var ring: Array = rings[q[0]]
				st.set_color(Color(1, 1, 1, ring[2]))
				st.set_normal(Vector3(cos(a), 0, sin(a)))
				st.add_vertex(Vector3(cos(a) * float(ring[1]), ring[0], sin(a) * float(ring[1])))
	return st.commit()


func _no_shadow() -> void:
	(get_child(get_child_count() - 1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_lamps() -> void:
	_shafts = _multi(_shaft(0.1, true), _air(false), BEAMS + 1, true, false)
	_no_shadow()
	_rays = _multi(_shaft(1.0, false), _air(false), LASERS, true, false)
	_no_shadow()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_haze = _multi(quad, _air(true), HAZES, true, false)
	_no_shadow()
	for i in 4:
		var s := SpotLight3D.new()
		s.spot_range = 48.0
		s.spot_angle = 24.0
		s.spot_attenuation = 0.7
		s.shadow_enabled = i % 3 == 0
		add_child(s)
		_spots.append(s)
	var roof := float(spec.get("roof", 9.0))
	for i in 4:  # up under the girders, down the dance floor
		var o := OmniLight3D.new()
		o.omni_range = 20.0
		o.position = Vector3(-7.0 if i % 2 == 0 else 7.0, roof * (0.82 if i < 2 else 0.7), 5.0 + 17.0 * (i / 2))
		add_child(o)
		_washes.append(o)
	_front = OmniLight3D.new()  # on the stacks and the pier behind them
	_front.omni_range = 17.0
	_front.position = Vector3(0.0, 4.4, 5.5)
	add_child(_front)
	_strobe = OmniLight3D.new()
	_strobe.omni_range = 55.0
	_strobe.position = Vector3(0.0, 6.5, 4.0)
	add_child(_strobe)


static func _dir(from: Vector3, to: Vector3) -> Basis:
	var y := (to - from).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


## 1 on the beat, falling away before the next.
static func _hit(beats: float, sharp := 3.0) -> float:
	return pow(1.0 - fposmod(beats, 1.0), sharp)


func _pose_lamps(beats: float) -> void:
	var bar := beats / 4.0
	var broken := _in_break(beats)
	var dropped := bar >= float(spec.get("break", 1e6)) + 1.0
	var into := bar - float(spec.get("break", 1e6))  # 0..1 through the break
	var kick := 0.0 if broken else _hit(beats)
	var main := RED
	var l := _lens(bar)
	var dim := minf(l[9], 1.0) if l.size() > 9 and l[9] > 0.0 else 1.0  # close to the lens the lamps would burn the skin out
	var high := l[2] > 8.0  # from the high camera the dance floor is small: it gets twice the light
	var level := 0.0 if broken else 0.16 + 0.84 * kick
	for i in BEAMS:
		var from := _lamp_at(i)
		var k := i / float(BEAMS - 1) * 2.0 - 1.0
		var swing := sin(beats * PI / 4.0 + k * (1.4 if dropped else 0.6))
		var to := Vector3(from.x + k * 6.0 + swing * 7.0, (6.5 if i % 2 == 0 else 3.4) + 1.2 * cos(beats * PI / 8.0 + i), 26.0)  # along the girders and over the heads, not on the sand
		if dropped and int(beats) % 2 == i % 2:
			to.y += 7.0
		_shafts.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(3.0, 30.0, 3.0)), from))
		_shafts.set_instance_color(i, Color(main, 0.2 * level))
		if i % 2 == 0:
			var s := _spots[i / 2]
			s.position = from
			s.basis = _dir(from, to) * Basis(Vector3.RIGHT, PI / 2.0)
			s.light_color = main
			s.light_energy = 3.2 * level * dim
	# One cheap laser at the bar's end, a narrow fan over the heads, and only after the drop.
	for i in LASERS:
		var side := -1.0
		var k := i / float(LASERS - 1) * 2.0 - 1.0
		var from := Vector3(side * 6.2, 4.6, 1.5)
		var lift := 0.045 + (0.04 * sin(beats * PI / 2.0 + side) if dropped else 0.03 * sin(beats * PI / 4.0))
		var ang := k * (0.3 + (0.1 * sin(beats * PI / 4.0) if dropped else 0.0)) - side * 0.3
		var to := from + Vector3(sin(ang), lift + 0.05 * absf(k), cos(ang)) * 60.0
		_rays.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(0.028, 60.0, 0.028)), from))
		var on := dropped and not high
		if dropped and int(beats * 2.0) % 4 == 3:
			on = i % 2 == 0
		_rays.set_instance_color(i, Color(GREEN, 0.4 if on else 0.0))
	for i in _washes.size():
		var w := _washes[i]
		# Two red ones near the rig, up under the girders; farther back only the night's own cold light.
		w.light_color = main.lerp(WHITE, 0.3) if i < 2 else Color("#8fa6d8")
		w.light_energy = (0.0 if broken else 0.5 + 1.9 * kick) if i < 2 else 0.85
	_front.light_color = RED.lerp(WHITE, 0.68)  # near white: the sand before the stage must not glow
	for w in _washes:
		w.light_energy *= dim * (2.2 if high else 1.0)
	_front.light_energy = 0.25 if broken else (1.6 + 2.2 * kick) * dim
	# The strobe: after the drop on every beat, before it on the last beat of a bar; from above on every other beat.
	var flash := (dropped and into < 3.0) or (not broken and int(beats) % 4 == 3) or (high and int(beats) % 2 == 1)
	var white := 1.0 if flash and fposmod(beats, 1.0) < 0.34 else 0.0  # 2.5 a second: under three is safe for everyone's eyes
	if dropped and into >= 1.25:
		white *= 0.4  # one full flash on the drop
	_strobe.light_energy = 7.0 * white * (1.0 if dropped or high else 0.6)
	_key.light_energy = 0.0
	if l.size() > 9 and l[9] > 0.0:
		_key.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(l[4])) * Basis(Vector3.RIGHT, deg_to_rad(l[5]) - 0.12), Vector3(l[1] + 0.8, l[2] + 1.0, l[3]))
		_key.light_energy = (2.4 if dropped else 1.6) * l[9] * (0.6 if broken else 0.1 + 0.9 * _hit(beats, 1.4))
		# The officers stand in white light until the drop: then the rave's red reaches them.
		_key.light_color = Color("#e4e9ff").lerp(Color("#ff5a45"), smoothstep(1.0, 1.5, into) if l[8] > 0.0 else 0.0)
	# The river police's searchlight in the break: across the crowd, once, slowly.
	var look := -1.0
	if broken:
		look = clampf(into, 0.0, 1.0)
	elif dropped and _boat != null:
		look = 1.0
	var lamp := _boat.position + LAMP if _boat != null else Vector3(-60, 3, 30)
	_search.position = lamp
	_search.light_energy = 0.0
	_blue.light_energy = 0.0
	_shafts.set_instance_color(BEAMS, Color(0, 0, 0, 0))
	if look >= 0.0:
		var to := Vector3(lerpf(-1.0, -11.0, smoothstep(0.0, 0.8, look)), 0.8, lerpf(31.0, 24.0, smoothstep(0.0, 0.8, look)))
		if dropped:  # and then it is one more lamp of the show
			to = Vector3(9.0 * sin(beats * PI / 2.0), 3.6 + 1.2 * cos(beats * PI), 6.0)
		var basis_to := _dir(lamp, to)
		_search.basis = basis_to * Basis(Vector3.RIGHT, PI / 2.0)
		_search.light_energy = 60.0 if broken else 1.6  # on the pier's wall it is a pool of light, not a moon
		_blue.light_energy = 5.0 if int(beats * 2.0) % 2 == 0 else 0.0
		var long := lamp.distance_to(to) * 1.25
		_shafts.set_instance_transform(BEAMS, Transform3D(basis_to * Basis.from_scale(Vector3(long * 0.045, long, long * 0.045)), lamp))
		var close := clampf(Vector3(l[1], l[2], l[3]).distance_to(lamp) / 60.0 - 0.15, 0.03, 1.0)
		_shafts.set_instance_color(BEAMS, Color(Color("#dfeaff"), (2.4 if broken else 1.1) * lerpf(0.0, 1.0, close)))
		if dropped and absf(l[4]) > 90.0 and not (l.size() > 8 and l[8] > 0.0):  # from the stage one would see the beam's blunt end
			_shafts.set_instance_color(BEAMS, Color(0, 0, 0, 0))
	# The boat's own lights in the damp air: the lamp, the blue flash, and the flash on the water.
	var near := clampf(Vector3(l[1], l[2], l[3]).distance_to(lamp) / 60.0 - 0.15, 0.03, 1.0)  # beside it the glow is only a small one
	var blue := int(beats * 2.0) % 2 == 0  # 2.5 flashes a second
	for i in 3:
		var size: Vector3 = [Vector3(9.0, 9.0, 1.0), Vector3(17.0, 12.0, 1.0), Vector3(7.0, 17.0, 1.0)][i]
		_haze.set_instance_transform(9 + i, Transform3D(Basis.from_scale(size * lerpf(0.25, 1.0, near)), lamp + Vector3(0, [0.0, 0.6, -6.5][i], 0)))
		var c: Color = [Color("#eaf2ff"), Color("#2f63ff"), Color("#2f63ff")][i]
		var a: float = [2.2 if broken else 0.5, 1.7 if blue else 0.15, 0.7 if blue else 0.05][i]
		_haze.set_instance_color(9 + i, Color(c, a * lerpf(0.3 if i == 0 else 0.05, 1.0, near) if _boat != null and _boat.visible and into >= 0.0 else 0.0))
	_pose_dirt(beats, kick, broken, dropped, into)
	for i in 9:
		var z := 3.0 + 3.6 * i
		var c := SMOKE.lerp(main, 0.45 if i < 3 else 0.12).lerp(WHITE, 0.6 * white)
		_haze.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(26.0, 9.0, 1.0)), Vector3(sin(i * 2.1 + beats * 0.05) * 5.0, 3.2 + 0.6 * sin(i * 1.3), z)))
		_haze.set_instance_color(i, Color(c, (0.012 if broken else 0.013 + 0.02 * kick) + 0.03 * white))


func _in_break(beats: float) -> bool:
	var bar := beats / 4.0
	var at := float(spec.get("break", 1e6))
	return bar >= at and bar < at + 1.0


# --- dirt ---------------------------------------------------------------------------------------

## Letters of small boxes on a plane, some of them missing, as paint and old lamps are.
static func _letters(b: Body, xf: Transform3D, text: String, wide: float, colour: Color, gone := 0.0, part := Models.FIXED) -> void:
	var px := wide / PixelFont.width(text)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(text)
	PixelFont.each_pixel(text, 0, func(x: int, row: int) -> void:
		if rng.randf() >= gone:
			b.block(xf, Vector3((x + 0.5) * px - wide * 0.5, -row * px * 1.15, 0), Vector3(px * 0.96, px * 1.1, 0.012), Models.fin(colour.darkened(rng.randf() * 0.25), part)))


## What a rave in the mud leaves lying round: pallets, crates, cans, bags, a van that brought it all.
func _build_dirt() -> void:
	var b := Body.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var wood := Models.fin(Color("#6e5a40"))
	var worn := Models.fin(Color("#54442f"))
	var pallet := func(at: Transform3D) -> void:
		for i in 5:
			b.block(at, Vector3(-0.5 + 0.25 * i, 0.13, 0), Vector3(0.16, 0.025, 0.8), wood if i % 2 == 0 else worn)
		for i in 3:
			b.block(at, Vector3(0, 0.06, -0.35 + 0.35 * i), Vector3(1.2, 0.1, 0.1), worn)
	var g0 := _ground(0.0, 1.0)
	# Pallets before the booth, on their edges, and the sheet somebody painted.
	for i in 3:
		pallet.call(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.06), Vector3(-1.25 + 1.25 * i, g0 + 0.42, 1.92)))
		pallet.call(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.02), Vector3(-1.25 + 1.25 * i, g0 + 1.2, 1.86)))
	b.block(Transform3D(Basis(Vector3.BACK, 0.03), Vector3(0, g0 + 1.2, 2.06)), Vector3.ZERO, Vector3(3.3, 0.62, 0.02), Models.fin(Color("#8d877a")))
	_letters(b, Transform3D(Basis(Vector3.BACK, 0.03), Vector3(0, g0 + 1.4, 2.08)), "NIE MA NAS TU", 3.0, Color("#141212"), 0.03)
	# The decks and the mixer, seen from the DJ's side.
	var top := g0 + 1.75
	for x: float in [-1.14, -0.62, 0.62, 1.14]:
		b.block(Transform3D.IDENTITY, Vector3(x, top + 0.06, 1.45), Vector3(0.46, 0.12, 0.6), Models.fin(Color("#26262b")))
		b.turned(Transform3D(Basis.IDENTITY, Vector3(x, top + 0.12, 1.36)), [[0.0, 0.17, 0.17], [0.03, 0.165, 0.165], [0.03, 0.0, 0.0]], 14, Models.fin(Color("#80848c")))
		b.turned(Transform3D(Basis.IDENTITY, Vector3(x, top + 0.15, 1.36)), [[0.0, 0.06, 0.06], [0.012, 0.06, 0.06], [0.012, 0.0, 0.0]], 10, Models.fin(Color("#5e2a1c"), Models.LIT_SIGN))
		b.block(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(x, top + 0.19, 1.66)), Vector3.ZERO, Vector3(0.36, 0.02, 0.17), Models.fin(Color("#2a5276"), Models.LIT_SIGN))
		b.block(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(x, top + 0.205, 1.655)), Vector3.ZERO, Vector3(0.3, 0.02, 0.035), Models.fin(Color("#ffe9a0"), Models.LIT_SIGN))
		for i in 3:
			b.block(Transform3D.IDENTITY, Vector3(x - 0.18 + 0.07 * i, top + 0.13, 1.2), Vector3(0.045, 0.02, 0.045), Models.fin([Color("#37e06a"), Color("#ffb020"), Color("#d9dde2")][i], Models.LIT_SIGN))
	b.block(Transform3D.IDENTITY, Vector3(0, top + 0.07, 1.45), Vector3(0.44, 0.14, 0.58), Models.fin(Color("#1d1d21")))
	for i in 4:
		for j in 4:
			b.block(Transform3D.IDENTITY, Vector3(-0.15 + 0.1 * i, top + 0.155, 1.36 + 0.085 * j), Vector3(0.036, 0.035, 0.036), Models.fin(Color("#c9ccd2") if j > 0 else Color("#e8482f")))
		b.block(Transform3D.IDENTITY, Vector3(-0.15 + 0.1 * i, top + 0.155, 1.24), Vector3(0.028, 0.03, 0.05), Models.fin(Color("#e9e9ea")))
	for i in 6:
		b.block(Transform3D.IDENTITY, Vector3(0.0, top + 0.15, 1.3 + 0.03 * i), Vector3(0.03, 0.012, 0.02), Models.fin(Color("#37e06a") if i < 4 else Color("#ff3b2a"), Models.LIT_SIGN))
	# Bottles, a can, tape, wires down the front and the back.
	for q: Array in [[-1.43, 1.62, "#3a5c33"], [1.42, 1.7, "#b9bcc4"], [1.45, 1.55, "#a3262a"], [-1.44, 1.3, "#c7d8e6"]]:
		b.turned(Transform3D(Basis.IDENTITY, Vector3(q[0], top, q[1])), [[0.0, 0.034, 0.034], [0.15, 0.034, 0.034], [0.18, 0.015, 0.015], [0.22, 0.015, 0.015], [0.22, 0.0, 0.0]], 6, Models.fin(Color(String(q[2]))))
	for i in 7:
		var x := -1.0 + 0.33 * i
		b.pipe([Vector3(x, top + 0.04, 1.76), Vector3(x + 0.05, top - 0.25, 1.86), Vector3(x + rng.randf_range(-0.3, 0.3), g0 + 0.72, 1.2), Vector3(signf(x + 0.01) * 2.5, g0 + 0.1, 1.3)], 0.013, Models.fin([Color("#0c0c0e"), Color("#c2611c"), Color("#9aa0a8")][i % 3]))
	# Cables from the bar, sagging, and along the ground over the mud.
	for i in 6:
		var x := -6.0 + 2.4 * i
		b.pipe([Vector3(x, g0 + 5.6, 1.25), Vector3(x + 0.6, g0 + 5.05, 1.3), Vector3(x + 1.2, g0 + 4.98, 1.3), Vector3(x + 2.0, g0 + 5.55, 1.25)], 0.022, Models.fin(Color("#0b0b0d")))
	for side: float in [-1.0, 1.0]:
		var pts: Array = []
		for i in 9:
			var x := side * (2.4 + 1.1 * i)
			var z := 1.6 + 0.35 * sin(i * 1.9 + side)
			pts.append(Vector3(x, _ground(x, z) + SAND + 0.04, z))
		b.pipe(pts, 0.035, Models.fin(Color("#c2611c") if side > 0.0 else Color("#101012")))
	# Crates to sit on, in a ring by the bank.
	for q: Vector3 in _seats:
		var at := Transform3D(Basis(Vector3.UP, q.y + rng.randf_range(-0.3, 0.3)), Vector3(q.x, _ground(q.x, q.z) + SAND, q.z))
		b.block(at, Vector3(0, 0.2, 0.1), Vector3(0.5, 0.4, 0.38), Models.fin([Color("#7a2320"), Color("#25405e"), Color("#5e5b22")][rng.randi() % 3]))
		b.block(at, Vector3(0, 0.27, 0.1), Vector3(0.52, 0.05, 0.4), Models.fin(Color("#141416")))
	for q: Array in [[8.6, 5.2, 0.4], [8.7, 5.25, 0.55], [-10.6, 4.2, 1.2], [-10.5, 4.3, 0.9], [11.8, 15.0, 0.2]]:
		pallet.call(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], _ground(q[0], q[1]) + SAND + (0.15 if q[2] in [0.55, 0.9] else 0.0), q[1])))
	# A lost shopping trolley: every bank of the Vistula has one.
	var tr := Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, 1.45), Vector3(12.6, _ground(12.6, 19.0) + SAND + 0.3, 19.0))
	var wire := Models.fin(Color("#8b9097"))
	for y: float in [0.45, 0.62, 0.8, 0.98]:
		var w := 0.22 + 0.06 * y
		b.pipe([Vector3(-w, y, -0.4) , Vector3(w, y, -0.4), Vector3(w, y, 0.4), Vector3(-w, y, 0.4), Vector3(-w, y, -0.4)].map(func(p: Vector3) -> Vector3: return tr * p), 0.012, wire)
	for x: float in [-0.25, 0.0, 0.25]:
		for z: float in [-0.4, -0.13, 0.13, 0.4]:
			b.tube(tr * Vector3(x, 0.45, z), tr * Vector3(x, 0.98, z), 0.01, wire)
	for x: float in [-0.22, 0.22]:
		b.pipe([tr * Vector3(x, 0.08, -0.4), tr * Vector3(x, 0.1, 0.42), tr * Vector3(x, 1.05, 0.5)], 0.016, wire)
	# The van that is officially moving somebody's furniture.
	var v := Transform3D(Basis(Vector3.UP, 0.32), Vector3(14.6, _ground(14.6, 8.5) + SAND, 8.5))
	var paint := Models.fin(Color("#8f8d86"))
	b.prism(v * Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, 1.3, -1.6)), [[-3.6, 0.0, 0.0], [-3.6, 0.95, 0.95], [0.2, 0.95, 0.95], [0.55, 0.9, 0.6, -0.32], [1.4, 0.88, 0.36, -0.55], [1.4, 0.0, 0.0, -0.55]], paint)
	b.block(v, Vector3(0, 0.55, -0.4), Vector3(1.94, 0.35, 5.0), Models.fin(Color("#4b4438")))  # mud up to the sills
	for x: float in [-0.93, 0.93]:
		for z: float in [-2.2, 1.2]:
			RiderModels._drum(b, v * Vector3(x, 0.36, z), 0.36, 0.13, Models.fin(Color("#101012")))
	b.block(v, Vector3(0, 1.3, 2.02), Vector3(1.6, 1.6, 0.05), Models.fin(Color("#4d3823"), Models.LIT_SIGN))  # its lit hold
	for q: Array in [[-0.45, 0.8, 0.7], [0.3, 0.72, 0.55], [0.35, 1.3, 0.5]]:
		b.block(v, Vector3(q[0], q[1], 2.12), Vector3(0.62, q[2], 0.2), Models.fin(CABINET))
	for x: float in [-1.0, 1.0]:
		b.block(v * Transform3D(Basis(Vector3.UP, x * 0.5), Vector3(x * 0.95, 1.3, 2.05)), Vector3(x * 0.42, 0, 0.1), Vector3(0.85, 1.75, 0.05), paint)
		var sideways := v * Transform3D(Basis(Vector3.UP, x * PI * 0.5), Vector3(x * 0.96, 1.72, 0.25))
		_letters(b, sideways, "PRZEPROWADZKI", 3.1, Color("#1f3c74"), 0.02)
	# Cans, cups, bottles and bags trodden into the mud.
	for i in 520:
		var x := rng.randf_range(-15.0, 15.0)
		var z := rng.randf_range(3.0, 38.0)
		if i < 60:  # thicker where a low lens looks
			var low: Array = (spec.get("lens", []) as Array).filter(func(l: Array) -> bool: return float(l[2]) < 1.0)
			if not low.is_empty():
				var l: Array = low[i % low.size()]
				x = float(l[1]) + rng.randf_range(-1.3, 1.3)
				z = float(l[3]) - rng.randf_range(0.9, 4.0)
		var at := Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.BACK, PI * 0.5), Vector3(x, _ground(x, z) + SAND + 0.05, z))
		if (spec.get("lens", []) as Array).any(func(l: Array) -> bool: return float(l[2]) < 8.0 and Vector2(l[1], l[3]).distance_to(Vector2(x, z)) < 2.2):
			continue  # a can at the lens is a white lump
		match i % 5:
			0, 1:
				b.turned(at, [[-0.07, 0.0, 0.0], [-0.07, 0.036, 0.036], [0.07, 0.036, 0.036], [0.07, 0.0, 0.0]], 6, Models.fin([Color("#b9bcc4"), Color("#a3262a"), Color("#c79a2b"), Color("#2f6a3c")][rng.randi() % 4]))
			2:
				b.turned(at, [[-0.06, 0.0, 0.0], [-0.06, 0.03, 0.03], [0.07, 0.048, 0.048]], 6, Models.fin(Color("#cfcac0")))
			3:
				b.block(at, Vector3.ZERO, Vector3(0.012, 0.22, 0.3), Models.fin(Color("#8d8a84").darkened(rng.randf() * 0.5)))
			4:
				b.turned(at, [[-0.12, 0.0, 0.0], [-0.12, 0.034, 0.034], [0.05, 0.034, 0.034], [0.09, 0.014, 0.014], [0.15, 0.014, 0.014]], 6, Models.fin(Color("#3f5f33") if rng.randf() < 0.5 else Color("#5a3a1c")))
	for i in 9:  # full bags by the booth's side and the van
		var x := 12.2 + rng.randf_range(-0.8, 0.8) if i < 5 else -11.4 + rng.randf_range(-0.7, 0.7)
		var z := (13.0 if i < 5 else 6.4) + rng.randf_range(-0.7, 0.7)
		b.ball(Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(x, _ground(x, z) + SAND + 0.2, z)), Vector3(0.34, 0.3, 0.3), 6, Models.fin(Color("#0d0d10") if i % 3 else Color("#2b4a7a")))
	_add(b.s)
	_build_puddles(rng)
	_build_fence()
	var lump := BoxMesh.new()
	lump.size = Vector3.ONE
	var dirt := StandardMaterial3D.new()
	dirt.vertex_color_use_as_albedo = true
	_clods = _multi(lump, dirt, CLODS, true, false)
	# Bare tubes leaning on the loudspeakers, a wire each.
	var tube := Body.new()
	tube.turned(Transform3D.IDENTITY, [[0.0, 0.0, 0.0], [0.0, 0.035, 0.035], [1.0, 0.035, 0.035], [1.0, 0.0, 0.0]], 6, Models.fin(Color.WHITE))
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	_tubes = _multi(_mesh_of(tube.s), glow, TUBES.size(), true, false)
	_no_shadow()
	for i in TUBES.size():
		_tubes.set_instance_transform(i, _tube_at(i))


## The far pier and the lawns behind the crowd, seen from the stage: a fence with a sheet, sprayed over. Only there.
func _build_fence() -> void:
	var b := Body.new()
	for i in 12:
		var x := -16.5 + 3.0 * i
		b.block(Transform3D.IDENTITY, Vector3(x, _ground(0.0, 39.0) + 4.2, 39.0 + 0.12 * (i % 2)), Vector3(3.02, 8.4, 0.05), Models.fin(Color("#141317") if i % 2 else Color("#19181c")))
	var at := Transform3D(Basis(Vector3.UP, PI), Vector3(0, _ground(0.0, 39.0), 38.9))
	for q: Array in [["DZIK", -8.0, 4.6, 5.2, "#b9b4a8", 0.06], ["148%", 1.6, 5.1, 4.0, "#a3262a", 0.05], ["WWA", 8.6, 4.3, 4.4, "#3f7d74", 0.1], ["PRAGA", -2.2, 3.7, 3.2, "#c7a53a", 0.0], ["ELO", 5.4, 3.3, 1.9, "#b9b4a8", 0.08], ["KTO PYTA", -11.8, 3.2, 3.6, "#8f6fae", 0.1]]:
		_letters(b, at * Transform3D(Basis(Vector3.BACK, 0.05 * sin(float(q[1]))), Vector3(q[1], float(q[2]) + 2.2, 0)), q[0], q[3], Color(String(q[4])), q[5])
		for i in 7:  # the paint ran
			b.block(at, Vector3(float(q[1]) + (i - 3) * float(q[3]) * 0.14, float(q[2]) + 2.2 - float(q[3]) * 0.35 - 0.2, 0.0), Vector3(0.035, 0.3 + 0.35 * absf(sin(i * 2.3 + float(q[1]))), 0.01), Models.fin(Color(String(q[4])).darkened(0.35)))
	_fence = _add(b.s)
	# The far pier over the inlet, behind the police: black with damp.
	b = Body.new()
	var foot := RIVER - position.y
	b.block(Transform3D.IDENTITY, Vector3(0, foot + 6.0, 57.6), Vector3(44.0, 13.0, 0.1), Models.fin(Color("#07080c")))
	_pier = _add(b.s)
	_pier.visible = false
	_fence.visible = false


## Mud thrown up by the boots nearest to a low camera, on every beat.
func _pose_clods(beats: float) -> void:
	var heroes: Array = (spec.get("heroes", []) as Array).filter(func(q: Array) -> bool: return String(q[3]) in ["MARCH", "STOMP", "KICK"])
	var f := fposmod(beats, 1.0) * beat
	for i in CLODS:
		var a := Color(0.12, 0.085, 0.055)
		if heroes.is_empty() or _in_break(beats):
			_clods.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var q: Array = heroes[i % heroes.size()]
		var n := float(i) + floorf(beats) * 7.0
		var way := n * 2.399
		var v := Vector3(cos(way), 0.0, sin(way)) * (0.6 + 1.3 * fposmod(n * 0.618, 1.0)) + Vector3.UP * (1.6 + 1.5 * fposmod(n * 0.37, 1.0))
		var o := Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.05, q[1]) + v * f + Vector3.DOWN * 4.9 * f * f * 1.6
		var size := 0.018 + 0.03 * fposmod(n * 0.71, 1.0)
		_clods.set_instance_transform(i, Transform3D(Basis(Vector3(0.6, 0.8, 0).normalized(), n + f * 14.0) * Basis.from_scale(Vector3.ONE * size), o))
		_clods.set_instance_color(i, a)


## Where a tube stands: [x, height, tilt sideways].
func _tube_at(i: int) -> Transform3D:
	var q: Array = TUBES[i]
	var x: float = q[0]
	return Transform3D(Basis(Vector3.BACK, float(q[2])) * Basis(Vector3.RIGHT, -0.08) * Basis.from_scale(Vector3(1.0, float(q[1]), 1.0)), Vector3(x, _ground(x, 1.5) + 0.12, 1.5))


## A few damp hollows in the sand, dark and dull: lit water under red lamps reads as lava (F, 2026-12-26).
func _build_puddles(rng: RandomNumberGenerator) -> void:
	var s := Models.Shape.new()
	var f := Models.fin(Color.BLACK)
	for i in 11:
		var c := Vector2(rng.randf_range(-13.0, 13.0), rng.randf_range(3.5, 39.0))
		var r := rng.randf_range(0.5, 1.7)
		if c.distance_to(Vector2(-3.9, 17.0)) < 4.0:
			continue  # not under the pair at the lens
		var ring: Array[Vector3] = []
		for k in 14:
			var a := TAU * k / 14.0
			var q := c + Vector2(cos(a) * 1.35, sin(a)) * r * (0.72 + 0.28 * sin(a * 3.0 + i) * cos(a * 2.0 - i * 1.7))
			ring.append(Vector3(q.x, _ground(q.x, q.y) + SAND + 0.035, q.y))
		var mid := Vector3(c.x, _ground(c.x, c.y) + SAND + 0.035, c.y)
		for k in 14:
			s.tri(mid, ring[k], ring[(k + 1) % 14], f, Vector3.UP)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	view.z += min(0.02, -view.z * 0.01);  // just over the sand
	vec4 near = PROJECTION_MATRIX * view;
	POSITION.z = near.z / near.w * POSITION.w;
}
void fragment() {
	ALBEDO = vec3(0.012, 0.0105, 0.009);
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_add(s).material_override = mat


## The tubes, the smoke on the ground and the jets on the drop.
func _pose_dirt(beats: float, kick: float, broken: bool, dropped: bool, into: float) -> void:
	for i in TUBES.size():
		var on := (int(beats) + i * 2) % 3 == 0 and not broken
		if dropped:
			on = (int(beats) + i) % 2 == 0
		var a := 0.06
		if on:
			a = 1.0
		elif i == 2:  # the one with a bad contact
			a = 0.35 if sin(beats * 5.3) + sin(beats * 3.1) > 0.9 else 0.06
		_tubes.set_instance_color(i, Color(0.86, 0.95, 1.0) * maxf(a, 0.05))
		var mid := _tube_at(i) * Vector3(0, 0.5, 0)
		_haze.set_instance_transform(HAZE_TUBES + i, Transform3D(Basis.from_scale(Vector3(2.4, 4.4, 1.0)), mid))
		_haze.set_instance_color(HAZE_TUBES + i, Color(Color("#cfe6ff"), 0.5 * a if a > 0.1 and not _fence.visible else 0.0))  # from behind the glow would cut into the stage
	# Thin smoke drifts over the sand, grey, with only a breath of the lamps' colour.
	for i in 14:
		var x := fposmod(i * 7.3 + beats * 0.22 * (1.0 if i % 2 == 0 else -0.7), 30.0) - 15.0
		var z := 3.0 + 2.6 * i
		_haze.set_instance_transform(HAZE_LOW + i, Transform3D(Basis.from_scale(Vector3(13.0, 2.4 + 0.4 * sin(i * 1.9), 1.0)), Vector3(x, _ground(x, z) + 1.55, z)))
		_haze.set_instance_color(HAZE_LOW + i, Color(SMOKE, 0.022 if broken else 0.03 + 0.012 * kick))
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		var age := into - 1.0 - 0.03 * i if dropped else -1.0
		var h := clampf(age * 1.6, 0.0, 1.0)
		_haze.set_instance_transform(HAZE_JET + i, Transform3D(Basis.from_scale(Vector3.ONE * (1.2 + 4.5 * h)), Vector3(side * (8.0 + 0.8 * h), 1.2 + (2.0 + 0.9 * (i / 2)) * sqrt(h) * 1.5, 5.2)))
		_haze.set_instance_color(HAZE_JET + i, Color(Color("#e8e4e0"), 0.2 * (1.0 - h) if age > 0.0 else 0.0))
	_river.set_shader_parameter(&"glow", Vector3(1.0, 0.3, 0.2) * (0.01 if broken else 0.05 + 0.07 * kick))
	_river.set_shader_parameter(&"blue", Vector3(0.1, 0.25, 1.0) * (0.9 if _boat != null and _boat.visible and beats / 4.0 >= float(spec.get("break", 4)) and int(beats * 2.0) % 2 == 0 else 0.0))


# --- people -------------------------------------------------------------------------------------

## Interpolate through the wrap with the same tangent on both sides. The hand can follow
## through past a key while the shoulder has already started back the other way.
static func _snap(keys: Array[Vector3], u: float) -> Vector3:
	var i := floori(u)
	var n := keys.size()
	return keys[posmod(i, n)].cubic_interpolate(keys[posmod(i + 1, n)],
			keys[posmod(i - 1, n)], keys[posmod(i + 2, n)], u - i)


## One picture of a four-beat phrase. Keep planted ankles in floor space. For the dancing
## arms, key the wrists in the trunk's frame so a turn carries the elbows past the ribs.
## `mixed` is a pose to build instead of the move's own (_cop_stance()).
static func dancer(move: int, k: int, kit := Kit.NONE, mixed := {}) -> Models.Shape:
	var b := Body.new()
	var p := mixed if not mixed.is_empty() else _stance(move, k)
	var hips: Vector3 = p["hips"]
	var turn: Vector3 = p["turn"]
	var lean: float = p["lean"]
	var nod: float = p["nod"]
	var feet: Array[Vector3] = p["feet"]
	var pitch: Array[float] = p["pitch"]
	var hands: Array[Vector3] = p["hands"]
	var pole: Array[Vector3] = p["pole"]
	var phone := move == Move.PHONE
	var u: float = p["u"]
	var half: float = p["half"]
	var arc: float = p["arc"]
	if kit >= Kit.ANGLER:
		_odd(b, kit, p)
		return b.s
	var black := Models.fin(BLACK)
	var skin := Models.fin(SKIN)
	var officer := kit == Kit.POLICE
	var close := kit == Kit.GIRL or kit == Kit.BOY or move == Move.DJ
	var crowd := not officer and not close
	var boot := Models.fin(Color("#2b2119") if officer else Color("#101013"))
	var sole := Models.fin(Color("#4a3a28") if officer else Color("#26262b"))
	var cargo := Models.fin(Color("#202024"), Models.FIXED, 0.0 if close else Models.LOOK + LOOK_CARGO)
	var shorts := Models.fin(SKIN, Models.FIXED, Models.LOOK + LOOK_SHORTS)
	var denim := Models.fin(Color("#303035"), Models.FIXED, 0.0 if close else Models.NOT_LOOK + LOOK_SHORTS)
	var pelvis := Transform3D(Basis.from_euler(turn * -0.4), hips)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(s * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, feet[i], RiderModels.THIGH, RiderModels.SHIN, Vector3(s * 0.25, 0, -1))
		if officer:
			RiderModels._leg(b, hip, knee, feet[i], black, black, 1.02)
			b.limb(hip, knee, feet[i], [0.0, 0.108, 0.118], [0.106, 0.112], [-0.02, 0.112, 0.124], cargo, Models.fin(Color("#2a231c"), Models.FIXED, Models.LOOK + LOOK_CARGO))
			b.block(Body.along(hip, knee), Vector3(s * 0.115, 0.27, 0.0), Vector3(0.05, 0.17, 0.15), cargo)
			b.prism(Body.along(knee, feet[i]), [[0.25, 0.072, 0.078], [0.44, 0.068, 0.074]], boot, 0.3)
		else:
			var thigh := Body.along(hip, knee)
			var shin := Body.along(knee, feet[i])
			if crowd:
				b.limb(hip, knee, feet[i], [0.21, 0.07, 0.08], [0.056, 0.061], [-0.07, 0.039, 0.045], shorts, shorts)
				b.prism(thigh, [[0.0, 0.095, 0.111], [0.265, 0.092, 0.102], [0.265, 0.0, 0.0]], Models.fin(BLACK, Models.FIXED, Models.LOOK + LOOK_SHORTS))
			## Keep the ankle folds in the same frame as limb's mitred knee, even in a high kick.
			var cuff := Transform3D(Basis(Quaternion(thigh.basis.y, shin.basis.y)) * thigh.basis, feet[i])
			if kit != Kit.GIRL:
				b.limb(hip, knee, feet[i], [0.0, 0.095, 0.109], [0.089, 0.097], [-0.14, 0.089, 0.097], denim, denim, true)
				b.prism(cuff, [[-0.14, 0.089, 0.097], [0.018, 0.092, 0.099], [0.018, 0.0, 0.0]], denim)
			if crowd or kit == Kit.GIRL:
				b.limb(hip, knee, feet[i], [-0.005, 0.108, 0.12], [0.116, 0.125], [-0.14, 0.103, 0.112], cargo, cargo, true)
				b.prism(cuff, [[-0.14, 0.103, 0.112], [-0.093, 0.118, 0.127, 0.009], [-0.064, 0.101, 0.11],
						[-0.03, 0.114, 0.126, -0.008], [0.027, 0.096, 0.104], [0.027, 0.0, 0.0]], cargo)
				b.block(thigh, Vector3(s * 0.119, 0.25, -0.01), Vector3(0.035, 0.158, 0.156), cargo)
				var flap := thigh.translated_local(Vector3(s * 0.139, 0.185, -0.01))
				b.s.quad(flap * Vector3(0, -0.02, -0.078), flap * Vector3(0, -0.02, 0.078), flap * Vector3(0, 0.02, 0.078),
						flap * Vector3(0, 0.02, -0.078), Models.fin(Color("#151518"), Models.FIXED, cargo[1].y), thigh.basis.x * s)
			b.prism(shin, [[0.277, 0.0, 0.0], [0.277, 0.062, 0.071], [0.45, 0.068, 0.078]], boot)
		RiderModels._shoe(b, feet[i], pitch[i], boot)
		b.block(Transform3D(Basis(Vector3.RIGHT, -float(pitch[i])), feet[i]), Vector3(0, -0.095, -0.065), Vector3(0.135, 0.035, 0.31), sole)
	RiderModels._pelvis(b, pelvis, black)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	var neck := Transform3D(Basis.from_euler(turn * 0.3) * Basis(Vector3.UP, float(p["look"])) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3 + nod)), chest * Vector3(0, 0.52, 0))
	var top := RiderModels.skull(neck) if officer else neck
	var fitted := Models.fin(Color.WHITE, Models.PAINT, Models.NOT_LOOK + LOOK_BARE)
	var tee := Models.fin(Color.WHITE, Models.PAINT, 0.0 if close else Models.LOOK + LOOK_TEE)
	var jacket := Models.fin(Color("#242429"), Models.FIXED, Models.LOOK + LOOK_JACKET)
	if officer:
		b.prism(chest, RiderModels._trunk(0.52, 1.0, -0.08), Models.fin(Color.WHITE, Models.PAINT, Models.NOT_LOOK + LOOK_CROP), 0.3)
		RiderModels._head(b, neck, skin)
		RiderModels._hair(b, top, Models.fin(Color("#15100e"), Models.FIXED, Models.NOT_LOOK + LOOK_FAIR))
		for x: float in [-0.034, 0.034]:
			b.block(top, Vector3(x, 0.16, -0.093), Vector3(0.026, 0.014, 0.012), Models.fin(Color("#120d0b"), Models.FIXED, Models.NOT_LOOK + LOOK_SHADES))
		b.block(top, Vector3(0, 0.102, -0.078), Vector3(0.045, 0.009, 0.012), Models.fin(Color("#5c3a30")))
	else:
		## High rise, with the belt on the waist so it follows the exposed midriff.
		b.prism(chest, [[-0.078, 0.18, 0.127], [0.134, 0.144, 0.106], [0.134, 0.0, 0.0]], black, 0.32)
		b.prism(chest, [[0.101, 0.157, 0.115], [0.137, 0.147, 0.11]], Models.fin(Color("#0c0c0e")), 0.32)
		b.block(chest, Vector3(0, 0.119, -0.115), Vector3(0.043, 0.025, 0.009), Models.fin(Color("#666361")))
		if kit != Kit.BOY:
			var tank := Models.fin(Color.WHITE, Models.PAINT)
			if crowd or kit == Kit.GIRL:
				b.prism(chest, [[0.116, 0.138, 0.1], [0.288, 0.153, 0.108]], Models.fin(SKIN, Models.FIXED, 0.0 if close else Models.LOOK + LOOK_CROP), 0.35)
			if kit != Kit.GIRL:
				b.prism(chest, [[0.128, 0.143, 0.105], [0.27, 0.16, 0.115]], Models.fin(Color.WHITE, Models.PAINT, 0.0 if close else Models.NOT_LOOK + LOOK_CROP), 0.35)
			b.prism(chest, [[0.27, 0.0, 0.0], [0.27, 0.16, 0.115], [0.414, 0.183, 0.126], [0.414, 0.0, 0.0]], tank, 0.35)
			b.prism(chest, [[0.402, 0.173, 0.11], [0.464, 0.191, 0.093], [0.515, 0.072, 0.063], [0.515, 0.0, 0.0]], skin, 0.4)
			for side: float in [-1.0, 1.0]:
				b.prism(chest.translated_local(Vector3(side * 0.106, 0, 0)), [[0.405, 0.023, 0.113], [0.46, 0.021, 0.101], [0.513, 0.019, 0.055], [0.513, 0.0, 0.0]], tank)
			## Narrow ribs on the front panel.
			var rib := Models.fin(Color("#bcbcc1"), Models.PAINT)
			for j in range(-3, 4):
				var x := 0.021 * j
				b.s.quad(chest * Vector3(x, 0.273, -0.116), chest * Vector3(x + 0.003, 0.273, -0.116),
						chest * Vector3(x + 0.003, 0.406, -0.127), chest * Vector3(x, 0.406, -0.127), rib, -chest.basis.z)
		if crowd:
			b.prism(chest, [[0.39, 0.19, 0.13], [0.462, 0.205, 0.116], [0.525, 0.08, 0.075], [0.525, 0.0, 0.0]], fitted)
			## Open track jacket, two front panels with a dull zip either side of the tank.
			b.block(chest, Vector3(0, 0.287, 0.13), Vector3(0.339, 0.338, 0.059), jacket)
			for side: float in [-1.0, 1.0]:
				var panel := chest.translated_local(Vector3(side * 0.13, 0, 0))
				b.prism(panel, [[0.106, 0.0, 0.0], [0.106, 0.067, 0.144], [0.394, 0.094, 0.158], [0.514, 0.065, 0.083], [0.514, 0.0, 0.0]], jacket)
				var zip := Models.fin(Color("#58585b"), Models.FIXED, Models.LOOK + LOOK_JACKET)
				var hem := chest * Vector3(side * 0.063, 0.106, -0.145)
				var lapel := chest * Vector3(side * 0.036, 0.394, -0.159)
				var collar := chest * Vector3(side * 0.065, 0.514, -0.084)
				var tape := chest.basis.x * side * 0.005
				b.s.quad(hem, hem + tape, lapel + tape, lapel, zip, -chest.basis.z)
				b.s.quad(lapel, lapel + tape, collar + tape, collar, zip, -chest.basis.z)
		if crowd or kit == Kit.BOY:
			b.prism(chest, [[-0.078, 0.0, 0.0], [-0.078, 0.196, 0.142], [0.45, 0.206, 0.134], [0.531, 0.08, 0.074], [0.531, 0.0, 0.0]], tee, 0.29)
		## Life-size head, with a short chin, a few planes for the nose and a visible neck.
		b.prism(neck, [[-0.042, 0.053, 0.052], [0.116, 0.046, 0.05]], skin, 0.4)
		b.prism(top, [[0.068, 0.0, 0.0, -0.023], [0.068, 0.044, 0.055, -0.023], [0.138, 0.076, 0.092],
				[0.225, 0.077, 0.092]], skin, 0.48)
		b.prism(top, [[0.126, 0.0, 0.0, -0.092], [0.13, 0.012, 0.012, -0.098], [0.161, 0.006, 0.007, -0.091]], skin)
		b.s.quad(top * Vector3(-0.017, 0.105, -0.087), top * Vector3(0.017, 0.105, -0.087),
				top * Vector3(0.012, 0.101, -0.086), top * Vector3(-0.012, 0.101, -0.086), Models.fin(Color("#73463b")), -top.basis.z)
		var hair := Models.fin(Color("#211915"), Models.FIXED, 0.0 if close else Models.NOT_LOOK + LOOK_FAIR)
		var crown := top * Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0, 0.19, 0.004))
		var cut := [[0.0, 0.0, 0.0], [0.0, 0.082, 0.105], [0.066, 0.078, 0.093, -0.012], [0.096, 0.0, 0.0, -0.016]]
		b.prism(crown, cut, hair, 0.42)
		if close:
			for side: float in [-1.0, 1.0]:
				b.ball(top.translated_local(Vector3(side * 0.076, 0.144, 0.009)), Vector3(0.013, 0.023, 0.016), 6, skin)
		if crowd:
			var fair := Models.fin(Color("#917958"), Models.FIXED, Models.LOOK + LOOK_FAIR)
			b.prism(crown, cut, fair, 0.42)
			b.ball(top.translated_local(Vector3(0, 0.149, 0.109)), Vector3(0.049, 0.044, 0.047), 6, fair)
			var cap := Models.fin(Color("#101012"), Models.FIXED, Models.LOOK + LOOK_CAP)
			b.prism(top, [[0.198, 0.0, 0.0], [0.198, 0.092, 0.114], [0.285, 0.081, 0.094], [0.315, 0.0, 0.0]], cap, 0.37)
			b.block(top, Vector3(0, 0.2, -0.133), Vector3(0.146, 0.009, 0.102), cap)
			var pony := Models.fin(Color("#211915"), Models.FIXED, Models.LOOK + LOOK_BRAID)
			var tie := top * Vector3(0, 0.196, 0.086)
			var fall := top * Vector3(half * 0.043, 0.14, 0.186)
			b.tube(tie, fall, 0.027, pony, 5, 0.04)
			b.tube(fall, chest * Vector3(half * 0.116, 0.21 + 0.06 * arc, 0.21 + 0.04 * arc), 0.04, pony, 5, 0.012)
			## Blunt brown bob, cut away from the cheeks.
			var bob := Models.fin(Color("#483129"), Models.FIXED, Models.LOOK + LOOK_JACKET)
			b.prism(top, [[0.074, 0.0, 0.0, 0.04], [0.074, 0.099, 0.076, 0.04], [0.203, 0.093, 0.091, 0.025], [0.28, 0.065, 0.081], [0.293, 0.0, 0.0]], bob, 0.32)
			for x: float in [-0.032, 0.032]:
				b.s.quad(top * Vector3(x - 0.009, 0.162, -0.093), top * Vector3(x + 0.009, 0.162, -0.093),
						top * Vector3(x + 0.007, 0.156, -0.093), top * Vector3(x - 0.007, 0.156, -0.093),
						Models.fin(Color("#291b15"), Models.FIXED, Models.NOT_LOOK + LOOK_SHADES), -top.basis.z)
		## Separate convex lenses. The high outer rim turns back into the arm, leaving the cheeks clear.
		var mark := 0.0 if close else Models.LOOK + LOOK_SHADES
		var glass := Models.fin(Color("#08090b"), Models.FIXED, mark)
		var frame := Models.fin(Color("#18191d"), Models.FIXED, mark)
		var glint := Models.fin(Color("#515b67"), Models.FIXED, mark)
		var front := -top.basis.z
		for side: float in [-1.0, 1.0]:
			## Outline in millimetres, starting at the low nose corner.
			var rim: Array[Vector3] = [Vector3(9, 150, -106), Vector3(14, 165, -107), Vector3(35, 174, -104), Vector3(60, 176, -90),
					Vector3(68, 170, -80), Vector3(66, 156, -82), Vector3(53, 145, -95), Vector3(28, 146, -105)]
			if close:
				rim.insert(7, Vector3(42, 145, -101))
				rim.append(Vector3(15, 147, -107))
				rim.insert(5, Vector3(68, 163, -80))
				rim.insert(3, Vector3(49, 176, -98))
			for j in rim.size():
				rim[j] = top * (rim[j] * Vector3(side, 1, 1) * 0.001)
			var centre := top * Vector3(side * 0.039, 0.16, -0.106)
			for j in rim.size():
				b.s.tri(centre, rim[j], rim[(j + 1) % rim.size()], glass, front)
			var hinge := 5 if close else 4
			var bend := top * Vector3(side * 0.081, 0.166, -0.051)
			var ear := top * Vector3(side * 0.082, 0.159, 0.021)
			var edge := rim[hinge - 1]
			var shine := front * 0.0006
			b.s.tri(edge.lerp(rim[hinge - 2], 0.7).lerp(centre, 0.2) + shine, edge.lerp(centre, 0.17) + shine,
					edge.lerp(centre, 0.36) + shine, glint, front)
			if close:
				b.pipe([rim[1], rim[2], rim[3], rim[4], rim[5], bend, ear, top * Vector3(side * 0.077, 0.146, 0.042)], 0.0025, frame, 5)
				b.tube(rim[1], top * Vector3(0, 0.168, -0.109), 0.0021, frame, 5)
			else:
				var up_edge := top.basis.y * 0.0035
				for j in range(1, 4):
					b.s.quad(rim[j], rim[j + 1], rim[j + 1] + up_edge, rim[j] + up_edge, frame, front)
				var out := top.basis.x * side
				b.s.quad(rim[4], bend, bend + up_edge, rim[4] + up_edge, frame, out)
				b.s.quad(bend, ear, ear + up_edge, bend + up_edge, frame, out)
		if crowd:
			b.s.quad(top * Vector3(-0.015, 0.162, -0.108), top * Vector3(0.015, 0.162, -0.108),
					top * Vector3(0.015, 0.166, -0.108), top * Vector3(-0.015, 0.166, -0.108), frame, front)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(s * (0.24 if officer else 0.203), 0.42, 0.0)
		var high: bool = hands[i].y > sh.y + 0.12
		var to: Vector3 = pole[i]
		if to == Vector3.ZERO:
			to = Vector3(s * (0.7 if high else 0.22), -0.6 if not high else 0.0, 0.3 if not high else -0.5)
		var el := RiderModels._joint(sh, hands[i], RiderModels.UPPER, RiderModels.FORE, to)
		var wrist := el + (hands[i] - el).limit_length(RiderModels.FORE)
		if officer:
			RiderModels._arm(b, sh, el, wrist, fitted, 0.98, Models.fin(SKIN, Models.FIXED, Models.NOT_LOOK + LOOK_BARE), skin)
		else:
			var bare := Models.fin(SKIN, Models.FIXED, 0.0 if close else Models.LOOK + LOOK_BARE)
			b.limb(sh, el, wrist, [-0.042, 0.051, 0.055], [0.04, 0.044], [0.0, 0.026, 0.032], bare, bare, true)
			if crowd:
				b.limb(sh, el, wrist, [-0.044, 0.056, 0.06], [0.046, 0.05], [0.0, 0.032, 0.038], fitted, fitted, true)
				b.limb(sh, el, wrist, [-0.056, 0.08, 0.084], [0.069, 0.075], [0.0, 0.04, 0.045], jacket, jacket, true)
			if crowd or kit == Kit.BOY:
				b.prism(Body.along(sh, el), [[-0.057, 0.0, 0.0], [-0.057, 0.083, 0.087], [0.268, 0.085, 0.091], [0.268, 0.0, 0.0]], tee)
			var length := el.distance_to(wrist)
			b.prism(Body.along(el, wrist), [[length - 0.016, 0.027, 0.034], [length + 0.03, 0.036, 0.045], [length + 0.1, 0.033, 0.042], [length + 0.1, 0.0, 0.0]], skin)
		if move == Move.PUMP or move == Move.FIST or move == Move.POINT:
			var finger := Vector3(0.026, 0.1, 0.026) if officer else Vector3(0.018, 0.085, 0.018)
			b.block(Body.along(el, wrist), Vector3(0, el.distance_to(wrist) + 0.13, 0), finger, skin)
		if move == Move.FAN and i == 0:
			var tilt := 0.5 * sin(TAU * u)
			for r in 7:
				var a := lerpf(-1.15, 1.15, r / 6.0) + tilt
				b.block(Transform3D(Basis(Vector3.BACK, -a), wrist + Vector3(0, 0.05, -0.02 - 0.004 * (r % 2))), Vector3(0, 0.2, 0), Vector3(0.13, 0.36, 0.008), Models.fin(Color("#101013") if r % 2 == 0 else Color("#26262b")))
	match kit:
		Kit.POLICE: _police(b, chest, top)
		Kit.GIRL: _girl(b, chest, top, half, arc)
		Kit.BOY: _boy(b, chest)
	if phone:
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, -0.02), Vector3(0.09, 0.17, 0.02), black)
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, 0.0), Vector3(0.08, 0.15, 0.012), Models.fin(Color("#cfe0ff"), Models.LIT_SIGN))
	if move == Move.DJ:
		for s: float in [-1.0, 1.0]:
			b.block(top, Vector3(s * 0.094, 0.179, 0.0), Vector3(0.04, 0.085, 0.075), Models.fin(Color("#3a3a40")))
			b.tube(top * Vector3(s * 0.097, 0.21, 0), top * Vector3(s * 0.072, 0.289, 0), 0.012, black)
		b.block(top, Vector3(0, 0.289, 0.0), Vector3(0.154, 0.014, 0.028), black)
	return b.s

## A move's pose at picture k: the hips, turn (rad), lean, nod (degrees), the head's own turn, ankles, wrists, elbow poles.
static func _stance(move: int, k: int) -> Dictionary:
	var u := float(k) / STEPS * BEATS
	var beat := floori(u)
	var f := u - beat
	var bar := TAU * u / BEATS
	var bounce := TAU * u
	# A short compression straddles the kick. The lamps' instantaneous _hit would pop here.
	var down := pow(0.5 + 0.5 * cos(bounce), 1.5)
	var half := sin(PI * u)
	var arc := sin(PI * f)
	arc *= 0.6 + 0.4 * arc
	var free := 1 - beat % 2
	var weight := half * (1.0 + 0.08 * cos(bar))
	var trail := sin(PI * (u - 0.13))
	var hips := Vector3(0.05 * weight, 0.95 - 0.055 * down, 0)
	var turn := Vector3(0, 0.16 * half, -0.045 * weight)
	var lean := -6.0 - 6.0 * down
	var nod := -4.0 - 12.0 * pow(0.5 + 0.5 * cos(bounce - 0.48), 2.0)
	var feet: Array[Vector3] = [Vector3(0.15, 0.105, 0.03), Vector3(-0.15, 0.105, 0.03)]
	var pitch: Array[float] = [0.0, 0.0]
	var hands: Array[Vector3] = [Vector3(0.3, 1.12, -0.24), Vector3(-0.3, 1.12, -0.24)]
	var pole: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var local_arms := false
	var up := maxf(half, 0.0)
	var other := maxf(-half, 0.0)
	match move:
		Move.MARCH, Move.COP_DANCE:
			# A 2.04–3.88. Spring off the ball of the supporting foot, catch the body
			# on it again while the other knee is still high, then change feet.
			var formal := move == Move.COP_DANCE
			var hop := pow(maxf(0.0, sin(TAU * (f - 0.04))), 2.0)
			var lift := arc * (0.41 if formal else 0.415 + 0.024 * sin(bar))
			hips = Vector3(0.105 * half, 0.961 - 0.082 * down + 0.032 * hop - 0.044 * arc * arc, 0.025 * arc)
			feet = [Vector3(0.12, 0.105, 0), Vector3(-0.12, 0.105, 0)]
			feet[beat % 2].y += 0.047 * hop
			pitch[beat % 2] = 0.16 * hop
			feet[free] += Vector3(0.028 * half, lift, -(0.16 + 0.085 * sin(bounce)) * arc)
			pitch[free] = 0.77 * arc
			turn = Vector3(0, 0.22 * half, -0.065 * half)
			lean = -2.0 - 13.0 * arc * arc
			nod = 2.0 - 13.0 * arc * arc - 3.0 * sin(bar)
			local_arms = true
			if formal:
				turn *= 0.18
				lean = -1.0
				nod = 0.0
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				if formal:
					hands[i] = Vector3(s * 0.292, 0.075, -0.143 - 0.035 * s * trail)
					pole[i] = Vector3(s * 0.4, -0.6, 0.8)
				else:
					# Both elbows drive together. Round the corners of the stroke and
					# let one fist trail the other by a picture over the raised knee.
					var stroke := bounce - 0.46 * i
					var forward := 0.5 - 0.5 * cos(stroke)
					hands[i] = Vector3(s * (0.35 - 0.135 * forward * forward),
							0.22 - 0.13 * cos(stroke + 0.45) + 0.032 * s * trail, 0.064 - 0.35 * forward)
					pole[i] = Vector3(s * (1.0 + 0.19 * sin(stroke)), -0.21 + 0.35 * sin(stroke), 0.66)
		Move.STOMP, Move.SWEEP, Move.TURN:
			# B 0.24–2.08 and 7.56–9.40. Keep the outside boot down for two
			# kicks. The other lands close on the first, wide on the second.
			var wide := 0.33 if move == Move.SWEEP else 0.295
			var side := 1.0 if beat < 2 else -1.0
			var across := sin(bar)
			var shift := across * (1.35 - 0.35 * across * across)
			var close := 0.5 - 0.5 * cos(PI * u)
			var inward := beat % 2 == 0
			free = 1 if beat < 2 else 0
			feet = [Vector3(wide, 0.105, 0), Vector3(-wide, 0.105, 0)]
			feet[free] += Vector3(side * (wide + 0.025) * close, (0.2 if inward else 0.105) * arc, -0.07 * close)
			pitch[free] = (0.48 if inward else 0.28) * arc
			hips = Vector3((wide - 0.055) * shift, 0.9 - 0.078 * down, 0.035 - 0.045 * close)
			turn = Vector3(0, -0.55 * sin(bar - 0.62), -0.16 * shift)
			lean = -9.0 - 8.0 * down - 3.0 * across
			local_arms = true
			if move == Move.SWEEP:
				hips.y -= 0.043
				turn.z *= 1.45
			elif move == Move.TURN:
				# Step forward and face across the floor on the inside tap.
				feet[free].z -= 0.16 * close
				hips.z -= 0.09 * close
				turn.y = -0.26 - 0.65 * sin(bar - 0.52)
				lean -= 3.0 * shift
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				var t := u - 0.12 - 2.0 * i
				var swing: Vector3
				if move == Move.SWEEP:
					# B 8.72 and C 8.12. Only one arm opens all the way each bar.
					swing = _snap([Vector3(0.34, 0.08, -0.16), Vector3(0.24, 0.23, -0.32),
							Vector3(0.4, 0.10, 0.025), Vector3(0.73, 0.48, -0.08)], t)
					if i == 0:
						swing = swing.lerp(Vector3(0.31, 0.14, -0.19), 0.55)
				elif move == Move.TURN:
					swing = _snap([Vector3(0.22, 0.23, -0.31), Vector3(0.39, 0.05, 0.12),
							Vector3(0.31, 0.10, 0.06), Vector3(0.47, 0.34, -0.26)], t)
				else:
					swing = _snap([Vector3(0.08, 0.28, -0.31), Vector3(0.38, 0.01, -0.13),
							Vector3(0.405, 0.10, -0.02), Vector3(0.15, 0.32, -0.35)], t)
				hands[i] = Vector3(s * swing.x, swing.y + 0.036 * sin(bar + i), swing.z)
				pole[i] = Vector3(s * 0.85, -0.52, 0.72)
		Move.SLICE, Move.SWING, Move.KICK:
			# B 9.36–11.20. Change legs on every kick. Let the unloaded knee
			# fold in, with the heel flicking out late on the wider variation.
			var flick := move == Move.KICK
			var width := 0.19 if move == Move.SLICE else 0.245
			hips = Vector3((width - 0.045) * weight, 0.913 - 0.073 * down, 0.018 * arc)
			feet = [Vector3(width, 0.105, 0.015), Vector3(-width, 0.105, 0.015)]
			feet[free] += Vector3(0.085 * half, (0.235 if flick else 0.125) * arc, -0.075 * arc)
			pitch[free] = 0.36 * arc
			if flick:
				var out := smoothstep(0.22, 0.72, f) * arc * arc
				feet[free] += Vector3((-0.18 if free == 0 else 0.18) * out, 0, -0.22 * out)
				pitch[free] -= 0.69 * out
			turn = Vector3(0, (0.47 if move == Move.SWING else 0.32) * half, -0.14 * weight)
			lean = -8.0 - 7.0 * down + 2.0 * sin(bar)
			local_arms = true
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				var reach := 0.5 + 0.5 * s * trail
				var wrist: Vector3
				if move == Move.SLICE:
					wrist = Vector3(0.35 - 0.425 * reach * reach, 0.08 + 0.29 * reach, -0.08 - 0.26 * reach)
				elif move == Move.SWING:
					wrist = Vector3(0.74 - 0.54 * reach, 0.43 - 0.18 * sin(reach * PI), -0.055 - 0.245 * reach)
				else:
					wrist = Vector3(0.36 - 0.17 * reach * reach, 0.07 + 0.18 * reach, 0.08 - 0.4 * reach)
				hands[i] = Vector3(s * wrist.x, wrist.y + 0.047 * sin(bar + i), wrist.z)
				pole[i] = Vector3(s * 0.84, -0.5, 0.68)
		Move.NOD, Move.GROOVE, Move.PUMP, Move.FIST, Move.UP:
			# B 16.68–18.52, reduced to a two-step. The chin dips first and the
			# shoulder follows. Save a single high accent for the drop.
			var small := move == Move.NOD
			var shrug := 0.5 + 0.5 * cos(bounce - 1.05)
			hips = Vector3(0.097 * weight, 0.955 - (0.034 if small else 0.055) * down, 0)
			feet[free] += Vector3(0.027 * half, (0.043 if small else 0.073) * arc, -0.035 * arc)
			pitch[free] = 0.13 * arc
			turn = Vector3(0, (0.11 if small else 0.21) * half, -0.07 * trail + 0.04 * shrug)
			lean = -5.0 - 5.0 * shrug
			nod = -4.0 - (17.0 if small else 11.0) * down
			local_arms = true
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				var curl := 0.5 + 0.5 * s * trail
				var accent := 0.0
				if move == Move.GROOVE:
					# Every other step both fists come in together, then the elbows pull back.
					curl = 0.5 + 0.5 * cos(PI * (u - 0.12 - 0.08 * i))
					accent = 0.24 * curl
				elif move == Move.PUMP:
					accent = curl * (0.62 + 0.38 * sin(bar))
				elif move == Move.FIST and i == 0:
					accent = pow(0.5 + 0.5 * sin(bar - 0.3), 3.0)
				elif move == Move.UP and i == 1:
					accent = 1.23 * pow(0.5 - 0.5 * cos(bar - 0.38), 2.0)
				var bend := (0.045 if small else 0.14) * curl
				hands[i] = Vector3(s * (0.31 - 0.05 * curl), 0.015 + bend + 0.019 * s + 0.46 * accent,
						-0.095 - bend - 0.13 * accent)
				pole[i] = Vector3(s * 0.48, -0.68, 0.74 - 0.8 * accent)
		Move.COP_NOD:
			var give := pow(0.5 + 0.5 * cos(bounce - 1.15), 2.0)
			hips = Vector3(0.012 * give, 0.973 - 0.012 * give, 0)
			turn = Vector3(0, 0.025 * give, -0.038 * give)
			lean = -1.8 * give
			nod = -10.0 * down
			hands = [Vector3(0.29, 0.89, -0.06), Vector3(-0.42, 1.02, -0.18)]
			pole = [Vector3(0.35, -0.5, 0.8), Vector3(-0.82, -0.55, 0.72)]
		Move.COP_LOOK:  # like a post; _cop_stance() turns the head
			hips = Vector3(0, 0.975, 0)
			turn = Vector3.ZERO
			lean = 0.0
			nod = 0.0
			hands = [Vector3(0.29, 0.89, -0.06), Vector3(-0.42, 1.02, -0.18)]
			pole = [Vector3(0.35, -0.5, 0.8), Vector3(-0.82, -0.55, 0.72)]
		Move.HEAD:  # hands behind the head, the hips go round
			hips = Vector3(0.11 * sin(PI * u * 0.5), 0.93 - 0.05 * down, 0.05 * cos(PI * u * 0.5))
			feet = [Vector3(0.19, 0.105, 0.0), Vector3(-0.19, 0.105, 0.0)]
			turn = Vector3(0, 0.25 * sin(PI * u * 0.5), -0.1 * sin(PI * u * 0.5))
			local_arms = true
			hands = [Vector3(0.14, 0.68, 0.17), Vector3(-0.14, 0.68, 0.17)]
			pole = [Vector3(1.0, 0.5, -0.3), Vector3(-1.0, 0.5, -0.3)]
			lean = 2.0 - 4.0 * down
			nod = 6.0 - 12.0 * down
		Move.FAN:  # a big black fan cracked open over the head
			hips = Vector3(half * 0.1, 0.95 - 0.05 * down, 0)
			feet = [Vector3(0.17, 0.105 + 0.08 * other, 0.0), Vector3(-0.17, 0.105 + 0.08 * up, 0.0)]
			turn = Vector3(0, half * 0.2, 0)
			hands = [Vector3(0.36 + 0.07 * sin(TAU * u), 1.74, -0.22), Vector3(-0.32, 1.2 + 0.1 * half, -0.24)]
		Move.PHONE:
			hips.y = 0.975 - 0.02 * down
			lean = -2.0
			nod = 4.0
			turn.y = 0.0
			hands = [Vector3(0.16, 1.795, -0.31), Vector3(-0.25, 1.05, -0.2)]
		Move.STILL:
			hips = Vector3(0, 0.975, 0)
			turn = Vector3.ZERO
			lean = 0.0
			nod = 0.0
			hands = [Vector3(0.27, 0.84, -0.03), Vector3(-0.27, 0.84, -0.03)]
		Move.DJ:
			hips.y = 0.965 - 0.06 * down
			lean = -9.0 - 4.0 * down
			nod = 2.0 - 15.0 * down
			feet[free].y += 0.07 * arc
			var wave := smoothstep(-0.72, 0.72, -sin(bar))
			hands = [Vector3(0.46, 1.13, -0.42).lerp(Vector3(0.34, 1.84 - 0.08 * down, -0.2), wave),
					Vector3(-0.18 + 0.08 * half, 1.14 + 0.03 * half, -0.46)]
			pole[0] = Vector3(0.85, -0.6, 0.2)
		Move.CARRY:
			hips = Vector3(0, 0.965 - 0.04 * down, 0)
			turn = Vector3.ZERO
			lean = 0.0
			nod = 0.0
			feet = [Vector3(0.18, 0.105 + 0.05 * up, 0.0), Vector3(-0.18, 0.105 + 0.05 * other, 0.0)]
			hands = [Vector3(0.2, 1.3, -0.3), Vector3(-0.2, 1.3, -0.3)]
		Move.SIT:  # on somebody's shoulders: the origin is the seat
			hips = Vector3(0, 0.1 - 0.04 * down, 0.04)
			feet = [Vector3(0.17, -0.36 - 0.04 * down, -0.26), Vector3(-0.17, -0.36 - 0.04 * down, -0.26)]
			pitch = [0.4, 0.4]
			turn = Vector3(0, half * 0.25, 0.1 * half)
			hands = [Vector3(0.34, 0.918 - 0.248 * (1.0 - down), -0.2), _snap([Vector3(-0.3, 0.86, -0.28), Vector3(-0.55, 0.9, -0.1), Vector3(-0.14, 0.72, -0.35), Vector3(-0.55, 0.9, -0.1)], u)]
			pole = [Vector3(1.0, 0.0, -0.4), Vector3(-1.0, 0.0, -0.4)]
			lean = 4.0
			nod = 4.0 - 8.0 * down
		Move.REST:  # on a crate, elbows on the knees
			hips = Vector3(0, 0.52, 0.1)
			feet = [Vector3(0.24, 0.105, -0.34), Vector3(-0.24, 0.105 + 0.04 * arc, -0.34)]
			turn = Vector3.ZERO
			lean = -34.0 - 2.0 * down
			nod = 14.0 - 12.0 * down
			hands = [Vector3(0.12, 0.72, -0.5), Vector3(-0.12, 0.72, -0.5)]
		Move.POINT:  # hardly moves his feet: two fingers count the beat out at the loudspeakers
			hips = Vector3(half * 0.06, 0.96 - 0.05 * down, 0)
			feet[free].y += 0.05 * arc
			turn = Vector3(0, half * 0.24, -half * 0.05)
			lean = -5.0 - 5.0 * down
			nod = -14.0 * down
			hands = [_snap([Vector3(0.24, 1.3, -0.5), Vector3(0.3, 1.06, -0.36), Vector3(0.16, 1.32, -0.52), Vector3(0.3, 1.06, -0.36)], u),
					_snap([Vector3(-0.3, 1.06, -0.36), Vector3(-0.24, 1.3, -0.5), Vector3(-0.3, 1.06, -0.36), Vector3(-0.16, 1.32, -0.52)], u)]
			pole = [Vector3(0.5, -1.0, 0.3), Vector3(-0.5, -1.0, 0.3)]
	if local_arms:
		var torso := Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean))
		for i in 2:
			hands[i] = hips + torso * hands[i]
			pole[i] = torso * pole[i]
	return {"move": move, "u": u, "half": half, "arc": arc, "down": down, "hips": hips, "turn": turn, "lean": lean, "nod": nod,
			"feet": feet, "pitch": pitch, "hands": hands, "pole": pole, "look": 0.0}


## An officer's pose `n` pictures after the lamps snap on: one unbroken take, each move growing out of the one before (F,
## 2026-12-26: "should be one video"). He looks the wrong way, the head snaps round, he stares; the first starts to nod, his
## colleague looks at him and nods too; the knees come up on the drop, a little more on every beat, and last the arms.
static func _cop_stance(i: int, n: int) -> Dictionary:
	var b := n / PER_BEAT
	var k := posmod(n + i * STEPS / 4, STEPS)
	var pose := _stance(Move.COP_LOOK, k)
	var late := 0.3 * i
	for layer: Array in [[Move.COP_NOD, 2.9 + 2.2 * late, 3.35 + 2.0 * late], [Move.COP_DANCE, 3.8 + late, 4.9 + late], [Move.PUMP, 6.0 + 2.0 * late, 7.0 + 2.0 * late]]:
		var w := smoothstep(float(layer[1]), float(layer[2]), b)
		if w <= 0.0:
			continue
		var next := _stance(layer[0], k)
		for part: String in ["hips", "turn", "lean", "nod"]:
			pose[part] = lerp(pose[part], next[part], w)
		for part: String in ["feet", "pitch", "hands", "pole"]:
			for side in 2:
				pose[part][side] = lerp(pose[part][side], next[part][side], w)
	var look := lerpf(1.15 - 0.25 * i, 0.0, smoothstep(2.2 + 0.05 * i, 2.4 + 0.05 * i, b))
	if i == 1:
		look = lerpf(look, PEEK, smoothstep(3.0, 3.22, b) * (1.0 - smoothstep(3.6, 3.85, b)))
	pose["look"] = look
	return pose



## The river police: a yellow vest with grey bands and no word on it (F, 2026-12-26), a flat cap with a white top.
static func _police(b: Body, chest: Transform3D, top: Transform3D) -> void:
	var vest := Models.fin(Color("#d3e02c"))
	b.prism(chest, [[0.06, 0.0, 0.0], [0.06, 0.196, 0.148], [0.3, 0.205, 0.152], [0.46, 0.185, 0.14], [0.5, 0.1, 0.09], [0.5, 0.0, 0.0]], vest, 0.3)
	for y: float in [0.1, 0.24]:
		b.prism(chest, [[y, 0.0, 0.0], [y, 0.212, 0.158], [y + 0.045, 0.212, 0.158], [y + 0.045, 0.0, 0.0]], Models.fin(Color("#dfe6ea")), 0.3)
	b.prism(top, [[0.19, 0.0, 0.0], [0.19, 0.098, 0.115], [0.235, 0.098, 0.115], [0.235, 0.0, 0.0]], Models.fin(Color("#14203c")), 0.35)
	b.prism(top, [[0.235, 0.0, 0.0], [0.235, 0.105, 0.12], [0.275, 0.14, 0.155], [0.29, 0.13, 0.145], [0.29, 0.0, 0.0]], Models.fin(Color("#e8ebee")), 0.35)
	b.block(top, Vector3(0, 0.2, -0.145), Vector3(0.15, 0.014, 0.09), Models.fin(Color("#0a0c12")))
	b.block(top, Vector3(0, 0.225, -0.119), Vector3(0.035, 0.035, 0.012), Models.fin(Color("#d9c26a")))
	b.block(top, Vector3(0, 0.122, -0.092), Vector3(0.075, 0.02, 0.02), Models.fin(Color("#3a2a1e")))  # a moustache
	for s: float in [-1.0, 1.0]:  # a radio and a torch on the belt
		b.block(chest, Vector3(s * 0.19, 0.0, 0.02), Vector3(0.06, 0.14, 0.09), Models.fin(Color("#0d0f14")))


## A high tie, with the weight of the ponytail swinging behind the cropped tank.
static func _girl(b: Body, chest: Transform3D, top: Transform3D, half: float, arc: float) -> void:
	var hair := Models.fin(Color("#211915"))
	var tie := top * Vector3(0, 0.222, 0.092)
	var crest := top * Vector3(half * 0.04, 0.238 + 0.02 * arc, 0.16)
	var mid := chest * Vector3(half * 0.087, 0.525 + 0.04 * arc, 0.197)
	var tip := chest * Vector3(half * 0.163, 0.242 + 0.084 * arc, 0.221 + 0.064 * arc)
	b.prism(top, [[0.115, 0.0, 0.0, 0.062], [0.127, 0.061, 0.034, 0.06], [0.21, 0.079, 0.057, 0.048], [0.263, 0.05, 0.038, 0.045]], hair, 0.42)
	b.ball(Transform3D(Basis.IDENTITY, tie), Vector3(0.033, 0.032, 0.036), 8, Models.fin(Color("#0c0c0e")))
	b.tube(tie, crest, 0.025, hair, 7, 0.037)
	b.ball(Transform3D(Basis.IDENTITY, crest), Vector3(0.036, 0.037, 0.035), 7, hair)
	b.tube(crest, mid, 0.037, hair, 7, 0.043)
	b.tube(mid, tip, 0.043, hair, 7, 0.01)
	b.tube(mid, tip + Vector3(0.021, -0.026, 0.01), 0.024, hair, 5, 0.002)
	b.prism(chest, [[0.269, 0.162, 0.117], [0.287, 0.166, 0.12]], Models.fin(Color("#0e0e11")), 0.35)


## The odd ones of the crowd. `p` is dancer()'s pose: the hips, turn (rad), lean and nod (degrees), both ankles, wrists and elbow poles
## in the figure's own space (it faces -z, i = 0 is its +x side), and the beat's own curves.
static func _odd(b: Body, kit: int, p: Dictionary) -> void:
	match kit:
		Kit.ANGLER: _angler(b, p)
		Kit.GRANNY: _granny(b, p)
		Kit.COURIER: _courier(b, p)
		Kit.CLERK: _clerk(b, p)
		Kit.UNCLE: _uncle(b, p)
		Kit.FLAMINGO: _flamingo(b, p)
		Kit.BRIDE: _bride(b, p)
		Kit.TRACKSUIT: _tracksuit(b, p)


static func _oa_chest(p: Dictionary) -> Transform3D:
	return Transform3D(Basis.from_euler(p.turn) * Basis(Vector3.RIGHT, deg_to_rad(p.lean)), p.hips)


## Keep the twelve-point rims and glints of the close portraits.
static func _oa_glasses(b: Body, top: Transform3D) -> void:
	var glass := Models.fin(Color("#08090b"))
	var frame := Models.fin(Color("#18191d"))
	var glint := Models.fin(Color("#515b67"))
	var front := -top.basis.z
	for side: float in [-1.0, 1.0]:
		var rim: Array[Vector3] = [Vector3(9, 150, -106), Vector3(14, 165, -107), Vector3(35, 174, -104),
				Vector3(49, 176, -98), Vector3(60, 176, -90), Vector3(68, 170, -80), Vector3(68, 163, -80),
				Vector3(66, 156, -82), Vector3(53, 145, -95), Vector3(42, 145, -101), Vector3(28, 146, -105), Vector3(15, 147, -107)]
		for j in rim.size():
			rim[j] = top * (rim[j] * Vector3(side, 1, 1) * 0.001)
		var centre := top * Vector3(side * 0.039, 0.16, -0.106)
		for j in rim.size():
			b.s.tri(centre, rim[j], rim[(j + 1) % rim.size()], glass, front)
		var edge := rim[4]
		var shine := front * 0.0006
		b.s.tri(edge.lerp(rim[3], 0.7).lerp(centre, 0.2) + shine, edge.lerp(centre, 0.17) + shine,
				edge.lerp(centre, 0.36) + shine, glint, front)
		b.pipe([rim[1], rim[2], rim[3], rim[4], rim[5], top * Vector3(side * 0.081, 0.166, -0.051),
				top * Vector3(side * 0.082, 0.159, 0.021), top * Vector3(side * 0.077, 0.146, 0.042)], 0.0025, frame, 5)
		b.tube(rim[1], top * Vector3(0, 0.168, -0.109), 0.0021, frame, 5)


static func _oa_face(b: Body, p: Dictionary, chest: Transform3D, kit: int) -> Transform3D:
	var skin := Models.fin(SKIN)
	var neck := Vector3(0, 0.49, -0.046) if kit == Kit.GRANNY else Vector3(0, 0.52, 0)
	var top := Transform3D(Basis.from_euler(p.turn * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(p.lean * 0.3 + p.nod)), chest * neck)
	b.prism(top, [[-0.048, 0.053, 0.052], [0.116, 0.046, 0.05]], skin, 0.4)
	b.prism(top, [[0.068, 0.0, 0.0, -0.023], [0.068, 0.044, 0.055, -0.023], [0.105, 0.064, 0.078, -0.009]],
			Models.fin(Color("#827972")) if kit == Kit.ANGLER else skin, 0.48)
	b.prism(top, [[0.105, 0.064, 0.078, -0.009], [0.138, 0.076, 0.092], [0.225, 0.077, 0.092]], skin, 0.48)
	b.prism(top, [[0.126, 0.0, 0.0, -0.092], [0.13, 0.012, 0.012, -0.098], [0.161, 0.006, 0.007, -0.091]], skin)
	b.s.quad(top * Vector3(-0.018, 0.105, -0.089), top * Vector3(0.018, 0.105, -0.089),
			top * Vector3(0.013, 0.101, -0.088), top * Vector3(-0.013, 0.101, -0.088), Models.fin(Color("#73463b")), -top.basis.z)
	for side: float in [-1.0, 1.0]:
		b.ball(top.translated_local(Vector3(side * 0.076, 0.144, 0.009)), Vector3(0.013, 0.023, 0.016), 6, skin)
	_oa_glasses(b, top)
	return top


static func _oa_legs(b: Body, p: Dictionary, kit: int, cloth: Array, shoe: Array) -> void:
	var pelvis := Transform3D(Basis.from_euler(p.turn * -0.4), p.hips)
	var other := Transform3D.IDENTITY
	RiderModels._pelvis(b, pelvis, cloth)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(side * 0.091, -0.02, 0)
		var foot: Vector3 = p.feet[i]
		var pitch: float = p.pitch[i]
		# The toe, 22 cm ahead of the ankle, is the lowest point when the heel lifts.
		foot.y = maxf(foot.y, 0.11 * cos(pitch) + 0.22 * sin(pitch))
		var knee := RiderModels._joint(hip, foot, RiderModels.THIGH, RiderModels.SHIN, Vector3(side * 0.25, 0, -1))
		var thigh := Body.along(hip, knee)
		var shin := Body.along(knee, foot)
		var boot := Transform3D(Basis(Vector3.RIGHT, -pitch), foot)
		match kit:
			Kit.ANGLER:
				b.limb(hip, knee, foot, [0.0, 0.096, 0.11], [0.084, 0.093], [-0.12, 0.067, 0.07], cloth, cloth, true)
				b.prism(shin, [[0.1, 0.0, 0.0], [0.1, 0.098, 0.105], [0.16, 0.093, 0.1],
						[0.37, 0.074, 0.083], [0.46, 0.071, 0.075], [0.46, 0.0, 0.0]], shoe, 0.28)
				b.prism(shin, [[0.1, 0.101, 0.108], [0.128, 0.1, 0.107]], Models.fin(Color("#353c2d")), 0.28)
				b.block(boot, Vector3(0, -0.059, -0.07), Vector3(0.155, 0.068, 0.294), shoe)
			Kit.GRANNY:
				# Two skirts of the coat part at the knees when she marches.
				var wool := Models.fin(Color("#4a3839"))
				b.limb(hip, knee, foot, [0.0, 0.078, 0.087], [0.063, 0.071], [0.03, 0.046, 0.052], wool, wool)
				b.prism(thigh, [[-0.026, 0.0, 0.0], [-0.026, 0.113, 0.139], [0.34, 0.128, 0.149], [0.475, 0.137, 0.156],
						[0.475, 0.0, 0.0]], cloth, 0.29)
				if i == 0:
					other = thigh
				else:
					for face: float in [-1.0, 1.0]:
						var waist := Vector3(0, 0, face * 0.143)
						var hem := Vector3(0, 0.377, face * 0.154)
						b.s.quad(other * waist, thigh * waist, thigh * hem, other * hem, cloth, face * (other.basis.z + thigh.basis.z))
			Kit.COURIER:
				b.limb(hip, knee, foot, [0.0, 0.086, 0.097], [0.062, 0.071], [0.02, 0.043, 0.05], cloth, cloth, true)
				b.prism(shin, [[0.245, 0.068, 0.076], [0.27, 0.066, 0.075]], Models.fin(Color("#9ea8a7")))
				b.prism(shin, [[0.27, 0.066, 0.075], [0.44, 0.052, 0.058]], shoe)
			Kit.CLERK:
				b.limb(hip, knee, foot, [0.0, 0.097, 0.107], [0.083, 0.089], [-0.095, 0.076, 0.08], cloth, cloth, true)
				var cuff := Transform3D(Basis(Quaternion(thigh.basis.y, shin.basis.y)) * thigh.basis, foot)
				b.prism(cuff, [[-0.095, 0.076, 0.08], [-0.064, 0.09, 0.094, -0.013], [-0.04, 0.078, 0.084],
						[0.016, 0.084, 0.09], [0.016, 0.0, 0.0]], cloth)
		RiderModels._shoe(b, foot, pitch, shoe)
		var width := 0.16 if kit == Kit.ANGLER else 0.14
		b.block(boot, Vector3(0, -0.096, -0.066), Vector3(width, 0.027, 0.308), Models.fin(Color("#121214")))


## Solve for the centre of the closed hand so a grip can be shared with a prop.
static func _oa_arm(b: Body, p: Dictionary, chest: Transform3D, i: int, kit: int, sleeve: Array, grip: Vector3) -> void:
	var side := 1.0 if i == 0 else -1.0
	var sh := chest * Vector3(side * (0.221 if kit == Kit.ANGLER else 0.205), 0.423, 0)
	var pole: Vector3 = p.pole[i]
	if pole == Vector3.ZERO:
		pole = Vector3(side * 0.3, -0.6, 0.5)
	if kit == Kit.COURIER:
		pole = chest.basis * Vector3(side, -0.48, 0.14)
	if kit == Kit.ANGLER:
		pole = chest.basis * (Vector3(0.74, -0.46, 0.92) if i == 0 else Vector3(-1, -0.48, 0.51))
	var el := RiderModels._joint(sh, grip, RiderModels.UPPER, RiderModels.FORE + 0.048, pole)
	var arm := Body.along(el, grip)
	var reach := 0.089 if kit == Kit.ANGLER and i == 0 else 0.048
	var wrist := grip - arm.basis.y * reach
	var skin := Models.fin(SKIN)
	if kit == Kit.CLERK:
		b.limb(sh, el, wrist, [-0.04, 0.067, 0.078], [0.05, 0.055], [0.0, 0.028, 0.034], sleeve, skin, true)
		b.prism(arm, [[-0.052, 0.067, 0.07], [0.028, 0.064, 0.068], [0.042, 0.057, 0.059], [0.042, 0.0, 0.0]], sleeve, 0.28)
		b.prism(arm, [[-0.007, 0.068, 0.072], [0.006, 0.068, 0.071]], Models.fin(Color("#bac1c5")), 0.28)
	elif kit == Kit.COURIER:
		b.limb(sh, el, wrist, [-0.044, 0.061, 0.066], [0.046, 0.05], [0.0, 0.031, 0.035], sleeve, sleeve, true)
		b.prism(Body.along(sh, el), [[0.113, 0.058, 0.064], [0.136, 0.057, 0.063]], Models.fin(Color("#bbc3bf")))
	else:
		b.limb(sh, el, wrist, [-0.05, 0.071, 0.077], [0.055, 0.06], [0.0, 0.044, 0.05], sleeve, sleeve, true)
		var cuff := Transform3D(arm.basis, wrist)
		b.prism(cuff, [[-0.054, 0.058, 0.062], [0.005, 0.05, 0.055], [0.005, 0.0, 0.0]], sleeve)
		if kit == Kit.ANGLER:
			_oa_checks(b, Body.along(sh, el))
		elif i == 0:
			_oa_handbag(b, p, el)
	var fist := Transform3D(arm.basis, grip)
	b.prism(fist, [[-reach - 0.018, 0.028, 0.034], [-0.021, 0.036, 0.045], [0.036, 0.035, 0.041],
			[0.054, 0.026, 0.033], [0.054, 0.0, 0.0]], skin)
	b.ball(fist.translated_local(Vector3(-side * 0.03, -0.006, -0.021)), Vector3(0.016, 0.032, 0.018), 5, skin)


## The shirt's warp and weft follow the upper arm, even on the upswing.
static func _oa_checks(b: Body, arm: Transform3D) -> void:
	var twill := Models.fin(Color("#595244"))
	var red := Models.fin(Color("#603637"))
	for j in 5:
		var y := 0.009 + j * 0.054
		var r := 0.071 - y * 0.042
		b.prism(arm, [[y, r, r + 0.007], [y + 0.013, r, r + 0.007]], twill)
	for face in 4:
		var panel := arm.rotated_local(Vector3.UP, face * PI * 0.5)
		var z := -0.074 if face % 2 else -0.081
		for x: float in [-0.035, 0.017]:
			b.s.quad(panel * Vector3(x, -0.014, z), panel * Vector3(x + 0.012, -0.014, z),
					panel * Vector3(x + 0.012, 0.26, z + 0.011), panel * Vector3(x, 0.26, z + 0.011), red, -panel.basis.z)


static func _oa_rod(b: Body, p: Dictionary, grip: Vector3) -> void:
	var cork := Models.fin(Color("#987652"))
	var graphite := Models.fin(Color("#444b46"))
	var metal := Models.fin(Color("#888c88"))
	var beat: float = TAU * p.u
	var flex := 0.0 if p.move == Move.STILL else sin(beat - 0.85)
	var shaft := Body.along(grip, grip + Vector3(0.44, 1, -0.28))
	b.turned(shaft, [[-0.18, 0.0, 0.0], [-0.18, 0.021, 0.021], [0.16, 0.017, 0.017], [0.16, 0.0, 0.0]], 7, cork)
	# Reel foot, spool and crank.
	b.tube(shaft * Vector3(0, 0.095, 0), shaft * Vector3(0, 0.095, -0.074), 0.012, metal)
	var reel := shaft.translated_local(Vector3(0, 0.095, -0.081))
	b.turned(reel, [[-0.045, 0.0, 0.0], [-0.032, 0.036, 0.036], [0.02, 0.042, 0.042], [0.02, 0.0, 0.0]], 8, graphite)
	b.turned(reel, [[0.018, 0.031, 0.031], [0.058, 0.031, 0.031], [0.058, 0.0, 0.0]], 8, metal)
	b.pipe([reel.origin, reel * Vector3(0.053, 0, 0), reel * Vector3(0.053, -0.046, 0), reel * Vector3(0.083, -0.046, 0)], 0.007, graphite)
	var prev := shaft * Vector3(0, 0.155, 0)
	for j in range(1, 9):
		var t := j / 8.0
		var tip := shaft * Vector3(0.15 * t * t, 0.155 + 2.64 * t, -(0.29 + 0.085 * flex) * t * t * t)
		var r := 0.016 - 0.01 * t
		b.tube(prev, tip, r + 0.00125, graphite, 6, r)
		b.tube(tip.lerp(prev, 0.07), tip, r + 0.002, metal, 6)
		prev = tip
	var sway := 0.0 if p.move == Move.STILL else sin(beat - 1.5)
	var cork_at := prev + Vector3(0.065 * sway, -0.67, -0.045 * sway)
	b.tube(prev, cork_at, 0.0026, Models.fin(Color("#bcc0b4")))
	b.ball(Transform3D(Basis.IDENTITY, cork_at), Vector3(0.024, 0.053, 0.024), 6, Models.fin(Color("#db3824")))
	b.tube(cork_at, cork_at + Vector3.DOWN * 0.084, 0.009, Models.fin(WHITE))


static func _angler(b: Body, p: Dictionary) -> void:
	var chest := _oa_chest(p)
	var bib := Models.fin(Color("#314335"))
	var khaki := Models.fin(Color("#887e58"))
	var flap := Models.fin(Color("#a09771"))
	var shirt := Models.fin(Color("#302e2c"))
	_oa_legs(b, p, Kit.ANGLER, bib, Models.fin(Color("#19251f")))
	b.prism(chest, [[-0.075, 0.191, 0.143], [0.33, 0.194, 0.145], [0.33, 0.0, 0.0]], bib, 0.32)
	b.prism(chest, [[0.31, 0.181, 0.134], [0.447, 0.195, 0.12], [0.522, 0.082, 0.069], [0.522, 0.0, 0.0]], shirt, 0.3)
	b.block(chest, Vector3(0, 0.251, 0.137), Vector3(0.341, 0.399, 0.039), khaki)
	for side: float in [-1.0, 1.0]:
		var panel := chest.translated_local(Vector3(side * 0.137, 0, 0))
		b.prism(panel, [[0.05, 0.0, 0.0], [0.05, 0.082, 0.159], [0.406, 0.079, 0.157],
				[0.505, 0.051, 0.094], [0.505, 0.0, 0.0]], khaki, 0.22)
		for j in 3:
			var y := 0.123 + 0.118 * j
			var w := 0.137 - 0.012 * j
			b.block(panel, Vector3(0, y, -0.171), Vector3(w, 0.093, 0.046), khaki)
			b.block(panel, Vector3(0, y + 0.034, -0.195), Vector3(w + 0.005, 0.036, 0.012), flap)
			b.block(panel, Vector3(0, y + 0.029, -0.202), Vector3(0.013, 0.013, 0.005), shirt)
		var strap := chest.translated_local(Vector3(side * 0.05, 0, 0))
		b.prism(strap, [[0.297, 0.018, 0.155], [0.41, 0.018, 0.149], [0.515, 0.018, 0.079], [0.515, 0.0, 0.0]], bib)
		b.block(strap, Vector3(0, 0.338, -0.156), Vector3(0.043, 0.046, 0.016), shirt)
		b.block(strap, Vector3(0, 0.335, -0.166), Vector3(0.029, 0.008, 0.005), flap)
	var top := _oa_face(b, p, chest, Kit.ANGLER)
	var grey := Models.fin(Color("#b6b2a6"))
	for side: float in [-1.0, 1.0]:
		b.tube(top * Vector3(0, 0.118, -0.098), top * Vector3(side * 0.041, 0.107, -0.089), 0.012, grey, 6, 0.008)
		b.ball(top.translated_local(Vector3(side * 0.066, 0.166, 0.052)), Vector3(0.023, 0.037, 0.046), 6, grey)
	var olive := Models.fin(Color("#656842"))
	b.turned(top, [[0.199, 0.0, 0.0], [0.181, 0.154, 0.171], [0.19, 0.155, 0.172], [0.225, 0.106, 0.124],
			[0.305, 0.089, 0.101], [0.31, 0.0, 0.0]], 12, olive)
	b.turned(top, [[0.224, 0.108, 0.126], [0.243, 0.104, 0.121]], 12, Models.fin(Color("#434530")))
	# Keep the butt outside the ribs as he draws the fist across his chest.
	var hand: Vector3 = chest.affine_inverse() * p.hands[0]
	hand.x = clampf(hand.x, 0.376, 0.622)
	hand.y = minf(hand.y, 0.43)
	hand.z = minf(hand.z, -0.232)
	var grip := chest * hand
	_oa_arm(b, p, chest, 0, Kit.ANGLER, shirt, grip)
	_oa_arm(b, p, chest, 1, Kit.ANGLER, shirt, p.hands[1])
	_oa_rod(b, p, grip)


static func _oa_handbag(b: Body, p: Dictionary, el: Vector3) -> void:
	var leather := Models.fin(Color("#392623"))
	var brass := Models.fin(Color("#ad9262"))
	var swing := 0.0 if p.move == Move.STILL else 0.19 * sin(PI * (p.u - 0.19))
	var bag := Transform3D(Basis(Vector3.RIGHT, swing), el)
	b.pipe([bag * Vector3(0.122, -0.21, -0.089), bag * Vector3(0, 0.048, -0.058),
			bag * Vector3(0, 0.073, 0), bag * Vector3(0, 0.048, 0.058), bag * Vector3(0.122, -0.21, 0.089)], 0.011, leather)
	var purse := bag.translated_local(Vector3(0.138, -0.03, 0))
	b.prism(purse, [[-0.361, 0.0, 0.0], [-0.361, 0.073, 0.138], [-0.224, 0.066, 0.144],
			[-0.168, 0.037, 0.11], [-0.168, 0.0, 0.0]], leather, 0.24)
	b.block(purse, Vector3(0, -0.169, 0), Vector3(0.019, 0.013, 0.218), brass)
	b.ball(purse.translated_local(Vector3(0, -0.158, 0)), Vector3(0.017, 0.015, 0.017), 5, brass)


static func _oa_trolley(b: Body, grip: Vector3, floor_y: float) -> void:
	var chrome := Models.fin(Color("#979d9e"))
	var rubber := Models.fin(Color("#24232a"))
	var blue := Models.fin(Color("#304872"))
	var milk := Models.fin(Color("#dbded7"))
	var check := Models.fin(Color("#859fbe"))
	var cart := Transform3D(Basis.IDENTITY, Vector3(grip.x - 0.244, floor_y, grip.z - 0.139))
	var bar := Vector3(0, grip.y - floor_y, 0.139)
	b.tube(cart * (bar - Vector3.RIGHT * 0.152), grip + Vector3.RIGHT * 0.063, 0.022, rubber, 6)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.131
		b.tube(cart * Vector3(x, 0.107, 0.139), cart * (bar + Vector3.RIGHT * x), 0.012, chrome)
		var at := cart * Vector3(side * 0.197, 0.103, 0.092)
		RiderModels._drum(b, at, 0.111, 0.024, rubber)
		RiderModels._drum(b, at, 0.056, 0.027, chrome)
	b.block(cart, Vector3(0, 0.138, 0), Vector3(0.363, 0.041, 0.287), rubber)
	b.block(cart, Vector3(0, 0.449, 0), Vector3(0.348, 0.59, 0.26), blue)
	# Gingham round all four faces. The two sets of pale threads cross in white.
	for j in 4:
		var face := cart.rotated_local(Vector3.UP, j * PI * 0.5)
		var w := 0.174 if j % 2 == 0 else 0.13
		var z := -0.131 if j % 2 == 0 else -0.175
		for row in 8:
			for col in (5 if j % 2 == 0 else 4):
				if row % 2 == 0 and col % 2 == 0:
					continue
				var dx := 2 * w / (5 if j % 2 == 0 else 4)
				var a := Vector3(col * dx - w, 0.156 + row * 0.073, z)
				var across := Vector3.RIGHT * dx
				var up := Vector3.UP * 0.073
				b.s.quad(face * a, face * (a + across), face * (a + across + up), face * (a + up),
						milk if row % 2 and col % 2 else check, -face.basis.z)
	b.block(cart, Vector3(0, 0.718, -0.055), Vector3(0.359, 0.067, 0.167), blue)
	b.block(cart, Vector3(0, 0.712, -0.143), Vector3(0.043, 0.051, 0.013), rubber)
	var stem := cart * Vector3(-0.175, 0.933, 0.021)
	b.tube(cart * Vector3(-0.08, 0.73, 0.041), stem, 0.031, Models.fin(Color("#d4d9af")), 6, 0.037)
	for j in 4:
		var leaf := stem + Vector3(-0.17 + 0.087 * j, 0.16 + 0.073 * sin(j), 0.063 * cos(3 * j))
		b.tube(stem, leaf, 0.037, Models.fin(Color("#517449") if j % 2 else Color("#779457")), 4, 0.012)


static func _granny(b: Body, p: Dictionary) -> void:
	# Scale about the floor. Direct faces (lenses, checks) go through Shape.
	var scale := 1.52 / (0.975 + 0.49 + 0.3113)
	b.root = Transform3D.IDENTITY.scaled(Vector3.ONE * scale)
	b.s.xform = b.root
	var chest := _oa_chest(p)
	var coat := Models.fin(Color("#50232f"))
	var plum := Models.fin(Color("#77395f"))
	var pearl := Models.fin(Color("#b2a085"))
	_oa_legs(b, p, Kit.GRANNY, coat, Models.fin(Color("#2a2020")))
	b.prism(chest, [[-0.14, 0.224, 0.167], [0.159, 0.193, 0.158], [0.349, 0.208, 0.161],
			[0.439, 0.202, 0.13], [0.487, 0.132, 0.102, -0.02], [0.501, 0.0, 0.0, -0.03]], coat, 0.38)
	for j in 5:
		b.ball(chest.translated_local(Vector3(0.023, -0.081 + 0.105 * j, -0.165)), Vector3(0.019, 0.019, 0.011), 6, pearl)
	for side: float in [-1.0, 1.0]:
		b.ball(chest.translated_local(Vector3(side * 0.174, 0.392, 0.014)), Vector3(0.096, 0.087, 0.126), 8, coat)
		b.tube(chest * Vector3(side * 0.085, 0.482, -0.094), chest * Vector3(side * 0.025, 0.374, -0.153),
				0.053, Models.fin(Color("#66303e")), 6, 0.029)
	var top := _oa_face(b, p, chest, Kit.GRANNY)
	var snow := Models.fin(Color("#d4d0c4"))
	for j in 11:
		var a := lerpf(-2.18, 2.18, j / 10.0)
		var at := Vector3(0.081 * sin(a), 0.148 - 0.039 * cos(a) + 0.014 * (j % 2), 0.089 * cos(a))
		b.ball(top.translated_local(at), Vector3(0.034, 0.047, 0.037), 5, snow)
	b.turned(top, [[0.188, 0.0, 0.0], [0.191, 0.105, 0.119], [0.227, 0.109, 0.125]], 10, snow)
	var hat := top.translated_local(Vector3(-0.012, 0.217, 0)).rotated_local(Vector3.BACK, 0.136)
	b.turned(hat, [[-0.015, 0.0, 0.0], [-0.014, 0.115, 0.128], [0.012, 0.144, 0.145],
			[0.045, 0.138, 0.141], [0.076, 0.073, 0.073], [0.08, 0.0, 0.0]], 12, plum)
	b.tube(hat * Vector3(0, 0.078, 0), hat * Vector3(0, 0.094, 0), 0.01, plum, 6)
	var free: Vector3 = chest.affine_inverse() * p.hands[0]
	free.x = maxf(0.32, free.x)
	free.z = minf(-0.29, free.z)
	free.y = maxf(0.153, free.y)
	_oa_arm(b, p, chest, 0, Kit.GRANNY, coat, chest * free)
	var hop: float = 0.0 if p.move == Move.STILL else 0.04 * p.down / scale
	var reach: Vector3 = p.hands[1]
	var grip := Vector3(minf(-0.387, p.hips.x - 0.413), 1.043 + hop, -0.163 + reach.z * 0.21)
	_oa_arm(b, p, chest, 1, Kit.GRANNY, coat, grip)
	_oa_trolley(b, grip, hop)
	b.root = Transform3D.IDENTITY
	b.s.xform = Transform3D.IDENTITY


## Print just the outward faces of the same lettering on the lid and back.
static func _oa_print(b: Body, pack: Transform3D) -> void:
	var ink := Body.new()
	_letters(ink, Transform3D.IDENTITY, "WIOZE", 0.384, Color("#f1fff7"))
	var back := pack.translated_local(Vector3(0, 0.14, 0.236))
	var lid := pack * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.53), Vector3(0, 0.239, 0.043))
	for i in range(0, ink.s.pos.size(), 3):
		if ink.s.nrm[i].z > 0.99:
			for at: Transform3D in [back, lid]:
				b.s.tri(at * ink.s.pos[i], at * ink.s.pos[i + 1], at * ink.s.pos[i + 2], Models.fin(ink.s.col[i]), at.basis.z)


static func _oa_pack(b: Body, p: Dictionary, chest: Transform3D) -> void:
	# Let the load settle in the straps a picture and a half after the kick.
	var delay := 1.5 * BEATS / STEPS
	var beat: float = TAU * (p.u - delay)
	var compression := pow(0.5 + 0.5 * cos(beat), 1.5)
	var travel := 0.055
	match p.move:
		Move.STILL: travel = 0.0
		Move.NOD: travel = 0.034
		Move.STOMP: travel = 0.078
		Move.SWING: travel = 0.073
		Move.MARCH: travel = 0.082
	var lag: float = travel * (p.down - compression)
	if p.move == Move.MARCH:
		var late := absf(sin(beat * 0.5))
		late *= 0.6 + 0.4 * late
		lag += 0.044 * (p.arc * p.arc - late * late)
		lag += 0.032 * (pow(maxf(0, sin(beat - TAU * 0.04)), 2) - pow(maxf(0, sin(TAU * (p.u - 0.04))), 2))
	var pack := chest.translated_local(Vector3(0, 0.315 + lag, 0.408))
	var teal := Models.fin(Color("#10b8ad"))
	var tape := Models.fin(Color("#97e5d9"))
	var binding := Models.fin(Color("#186460"))
	var web := Models.fin(Color("#303437"))
	var silver := Models.fin(Color("#bdcccc"))
	b.block(pack, Vector3(0, -0.025, 0), Vector3(0.48, 0.43, 0.48), teal)
	b.block(pack, Vector3(0, 0.212, 0), Vector3(0.48, 0.056, 0.48), teal)
	b.block(pack, Vector3(0, 0.181, 0), Vector3(0.484, 0.014, 0.484), binding)
	b.block(pack, Vector3(0, -0.107, 0), Vector3(0.484, 0.066, 0.484), tape)
	b.block(pack, Vector3(0, -0.228, 0), Vector3(0.484, 0.024, 0.484), binding)
	_oa_print(b, pack)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.123
		var strap := chest.translated_local(Vector3(x, 0, 0))
		b.prism(strap, [[0.132, 0.029, 0.122], [0.36, 0.032, 0.144], [0.465, 0.033, 0.121],
				[0.522, 0.033, 0.079], [0.522, 0.0, 0.0]], web)
		b.prism(strap, [[0.218, 0.016, 0.134], [0.36, 0.017, 0.147], [0.454, 0.017, 0.127]], silver)
		b.block(strap, Vector3(0, 0.197, -0.131), Vector3(0.069, 0.035, 0.021), web)
		for j in 2:
			var start := strap * Vector3(0, 0.146 if j == 0 else 0.491, 0.086)
			var end := pack * Vector3(x, -0.134 if j == 0 else 0.185, -0.222)
			b.tube(start, end, 0.035, web)
		b.block(pack, Vector3(side * 0.241, 0.137, -0.135), Vector3(0.012, 0.112, 0.054), binding)


static func _courier(b: Body, p: Dictionary) -> void:
	var chest := _oa_chest(p)
	var jersey := Models.fin(Color("#202126"))
	var lycra := Models.fin(Color("#121317"))
	var orange := Models.fin(Color("#e86a21"))
	_oa_legs(b, p, Kit.COURIER, lycra, jersey)
	b.prism(chest, [[-0.056, 0.178, 0.132], [0.144, 0.152, 0.111], [0.388, 0.189, 0.13],
			[0.455, 0.207, 0.112], [0.52, 0.074, 0.069], [0.52, 0.0, 0.0]], jersey, 0.32)
	b.prism(chest, [[0.094, 0.166, 0.123], [0.128, 0.161, 0.118]], lycra, 0.3)
	b.tube(chest * Vector3(0, 0.13, -0.12), chest * Vector3(0, 0.412, -0.135), 0.005, lycra)
	_oa_pack(b, p, chest)
	var top := _oa_face(b, p, chest, Kit.COURIER)
	b.turned(top, [[0.183, 0.0, 0.0], [0.183, 0.102, 0.124], [0.208, 0.108, 0.131]], 12, lycra)
	b.turned(top, [[0.2, 0.0, 0.0], [0.2, 0.119, 0.153, 0.01], [0.244, 0.118, 0.151, 0.01],
			[0.294, 0.083, 0.111, 0.009], [0.315, 0.0, 0.0]], 12, orange)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		for j in 2:
			var vent := top.translated_local(Vector3(side * (0.034 + 0.045 * j), 0.293 - 0.018 * j, 0.003))
			b.ball(vent, Vector3(0.012, 0.016, 0.092 - j * 0.014), 6, lycra)
		var buckle := top * Vector3(side * 0.066, 0.104, 0)
		b.pipe([top * Vector3(side * 0.086, 0.202, -0.047), buckle, top * Vector3(side * 0.092, 0.207, 0.068)], 0.007, lycra)
		b.tube(buckle, top * Vector3(side * 0.038, 0.067, -0.042), 0.008, lycra)
		# Leave the elbows free of the two front corners of the box.
		var hand: Vector3 = chest.affine_inverse() * p.hands[i]
		hand.z = minf(hand.z, -0.052)
		_oa_arm(b, p, chest, i, Kit.COURIER, jersey, chest * hand)


static func _oa_tie(b: Body, p: Dictionary, top: Transform3D) -> void:
	var silk := Models.fin(Color("#972f36"))
	var stripe := Models.fin(Color("#d9b588"))
	var band := top.rotated_local(Vector3.FORWARD, 0.047)
	b.prism(band, [[0.18, 0.0, 0.0], [0.18, 0.085, 0.101], [0.22, 0.087, 0.103], [0.22, 0.0, 0.0]], silk, 0.45)
	for j in 3:
		var x := -0.044 + j * 0.031
		b.s.quad(band * Vector3(x, 0.18, -0.102), band * Vector3(x + 0.008, 0.18, -0.102),
				band * Vector3(x + 0.027, 0.22, -0.104), band * Vector3(x + 0.019, 0.22, -0.104), stripe, -band.basis.z)
	var knot := band * Vector3(0.037, 0.198, 0.099)
	b.ball(Transform3D(band.basis, knot), Vector3(0.042, 0.032, 0.038), 7, silk)
	# The wide blade and narrow tail separate at the knot. Carry the ripple out to each point.
	for side: float in [-1.0, 1.0]:
		var length := 0.52 if side > 0 else 0.337
		var a := knot
		var edge := top.basis.y * 0.017
		for j in range(1, 9):
			var t := j / 8.0
			var wave := 0.0 if p.move == Move.STILL else sin(TAU * p.u - 3.5 * t + side)
			var tip := knot + top.basis * Vector3(side * length * 0.59 * t, t * (0.06 * wave - 0.103 * t + 0.049 * side), length * 0.81 * t)
			var width := lerpf(0.017, 0.039 if side > 0 else 0.021, t)
			var next := top.basis * Vector3(0.47 * wave, 1, -0.22 * wave) * width
			var out := top.basis * Vector3(0.81, 0, -side * 0.59)
			for normal: Vector3 in [out, -out]:
				if j == 8:
					b.s.tri(a - edge, a + edge, tip, silk, normal)
				else:
					b.s.quad(a - edge, a + edge, tip + next, tip - next, silk, normal)
					var offset := normal * 0.001
					b.s.quad((a - edge).lerp(tip - next, 0.13) + offset, (a + edge).lerp(tip + next, 0.51) + offset,
							(a + edge).lerp(tip + next, 0.69) + offset, (a - edge).lerp(tip - next, 0.31) + offset, stripe, normal)
			a = tip
			edge = next


static func _oa_badge(b: Body, p: Dictionary, chest: Transform3D) -> void:
	var cord := Models.fin(Color("#263e58"))
	var swing := 0.0 if p.move == Move.STILL else 0.28 * sin(PI * (p.u - 0.17))
	var lift: float = 0.0 if p.move == Move.STILL else 0.029 * p.arc
	var clip := Vector3(0.26 * sin(swing), 0.462 - 0.26 * cos(swing), -0.166 - lift)
	for side: float in [-1.0, 1.0]:
		b.pipe([chest * Vector3(side * 0.067, 0.52, -0.058), chest * Vector3(side * 0.084, 0.456, -0.128),
				chest * Vector3(side * 0.067 + clip.x * 0.31, 0.377, -0.144), chest * clip], 0.009, cord)
	var card := chest * Transform3D(Basis(Vector3.BACK, swing), clip)
	b.block(card, Vector3.ZERO, Vector3(0.017, 0.031, 0.013), Models.fin(STEEL))
	b.block(card, Vector3(0, -0.045, 0), Vector3(0.099, 0.071, 0.009), cord)
	b.block(card, Vector3(0, -0.05, -0.005), Vector3(0.091, 0.05, 0.003), Models.fin(Color("#e1dbc6")))
	b.block(card, Vector3(0.024, -0.05, -0.008), Vector3(0.027, 0.036, 0.003), Models.fin(Color("#888580")))
	b.block(card, Vector3(-0.018, -0.045, -0.008), Vector3(0.039, 0.008, 0.003), cord)


static func _clerk(b: Body, p: Dictionary) -> void:
	var chest := _oa_chest(p)
	var pants := Models.fin(Color("#353843"))
	var leather := Models.fin(Color("#30231e"))
	var poplin := Models.fin(Color("#e1e1db"))
	var fold := Models.fin(Color("#c6cdd0"))
	_oa_legs(b, p, Kit.CLERK, pants, leather)
	b.prism(chest, [[-0.08, 0.184, 0.139], [0.081, 0.17, 0.124], [0.081, 0.0, 0.0]], pants, 0.22)
	b.prism(chest, [[0.044, 0.179, 0.131], [0.079, 0.175, 0.13]], leather, 0.22)
	b.block(chest, Vector3(0, 0.061, -0.134), Vector3(0.059, 0.038, 0.013), Models.fin(STEEL))
	b.prism(chest, [[0.074, 0.16, 0.119], [0.126, 0.19, 0.14], [0.213, 0.178, 0.126],
			[0.416, 0.203, 0.131], [0.462, 0.192, 0.114], [0.522, 0.074, 0.068], [0.522, 0.0, 0.0]], poplin, 0.3)
	# One shirt tail hanging over the belt, the other still tucked in.
	var tail := chest.translated_local(Vector3(0.097, 0, 0)).rotated_local(Vector3.FORWARD, 0.12)
	b.prism(tail, [[-0.091, 0.0, 0.0], [-0.091, 0.084, 0.156], [0.027, 0.107, 0.149],
			[0.132, 0.091, 0.141], [0.162, 0.073, 0.113]], poplin, 0.26)
	b.prism(chest, [[0.448, 0.0, 0.0, -0.102], [0.504, 0.06, 0.04, -0.057], [0.524, 0.065, 0.054, -0.035]], Models.fin(SKIN))
	for j in 5:
		b.ball(chest.translated_local(Vector3(0, 0.137 + j * 0.069, -0.133)), Vector3(0.006, 0.006, 0.006), 5, fold)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var collar := chest.translated_local(Vector3(side * 0.057, 0, 0))
		b.prism(collar, [[0.416, 0.0, 0.0, -0.144], [0.48, 0.052, 0.023, -0.105],
				[0.534, 0.023, 0.058, -0.038], [0.534, 0.0, 0.0]], fold)
		_oa_arm(b, p, chest, i, Kit.CLERK, poplin, p.hands[i])
	_oa_badge(b, p, chest)
	var top := _oa_face(b, p, chest, Kit.CLERK)
	var hair := Models.fin(Color("#30231c"))
	b.prism(top, [[0.104, 0.0, 0.0, 0.072], [0.126, 0.064, 0.036, 0.064], [0.217, 0.081, 0.065, 0.039]], hair, 0.4)
	b.prism(top, [[0.213, 0.078, 0.096], [0.256, 0.066, 0.086], [0.273, 0.0, 0.0]], Models.fin(Color("#1e1714")), 0.38)
	for i in 2:
		var lock := top.translated_local(Vector3(-0.027 if i == 0 else 0.06, 0, 0))
		var w := 0.057 if i == 0 else 0.023
		b.prism(lock, [[0.214, 0.0, 0.0], [0.214, w, 0.098], [0.249, w * 0.97, 0.096, -0.005],
				[0.281 - 0.015 * i, w * 0.72, 0.067], [0.286 - 0.015 * i, 0.0, 0.0]], hair, 0.32)
	_oa_tie(b, p, top)


## The close-up glasses from dancer(), including the little return over each ear.
static func _ob_glasses(b: Body, top: Transform3D) -> void:
	var glass := Models.fin(Color("#08090b"))
	var frame := Models.fin(Color("#18191d"))
	var glint := Models.fin(Color("#515b67"))
	var front := -top.basis.z
	for side: float in [-1.0, 1.0]:
		var rim: Array[Vector3] = [Vector3(9, 150, -106), Vector3(14, 165, -107), Vector3(35, 174, -104), Vector3(49, 176, -98),
				Vector3(60, 176, -90), Vector3(68, 170, -80), Vector3(68, 163, -80), Vector3(66, 156, -82),
				Vector3(53, 145, -95), Vector3(42, 145, -101), Vector3(28, 146, -105), Vector3(15, 147, -107)]
		for j in rim.size():
			rim[j] = top * (rim[j] * Vector3(side, 1, 1) * 0.001)
		var centre := top * Vector3(side * 0.039, 0.16, -0.106)
		for j in rim.size():
			b.s.tri(centre, rim[j], rim[(j + 1) % rim.size()], glass, front)
		var edge := rim[4]
		var shine := front * 0.0006
		b.s.tri(edge.lerp(rim[3], 0.7).lerp(centre, 0.2) + shine, edge.lerp(centre, 0.17) + shine,
				edge.lerp(centre, 0.36) + shine, glint, front)
		b.pipe([rim[1], rim[2], rim[3], rim[4], rim[5], top * Vector3(side * 0.081, 0.166, -0.051),
				top * Vector3(side * 0.082, 0.159, 0.021), top * Vector3(side * 0.077, 0.146, 0.042)], 0.0025, frame, 5)
		b.tube(rim[1], top * Vector3(0, 0.168, -0.109), 0.0021, frame, 5)


static func _ob_chest(p: Dictionary) -> Transform3D:
	return Transform3D(Basis.from_euler(p.turn) * Basis(Vector3.RIGHT, deg_to_rad(p.lean)), p.hips)


static func _ob_head(b: Body, p: Dictionary, chest: Transform3D, hair: Array) -> Transform3D:
	var top := Transform3D(Basis.from_euler(p.turn * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(p.lean * 0.3 + p.nod)),
			chest * Vector3(0, 0.52, 0))
	var skin := Models.fin(SKIN)
	b.prism(top, [[-0.046, 0.055, 0.052], [0.116, 0.047, 0.05]], skin, 0.4)
	b.prism(top, [[0.068, 0.0, 0.0, -0.023], [0.068, 0.044, 0.055, -0.023], [0.138, 0.076, 0.092],
			[0.21, 0.078, 0.094], [0.254, 0.06, 0.077], [0.272, 0.0, 0.0]], skin, 0.48)
	b.prism(top, [[0.126, 0.0, 0.0, -0.092], [0.13, 0.012, 0.012, -0.098], [0.161, 0.006, 0.007, -0.091]], skin)
	b.s.quad(top * Vector3(-0.019, 0.105, -0.087), top * Vector3(0.019, 0.105, -0.087),
			top * Vector3(0.013, 0.101, -0.086), top * Vector3(-0.013, 0.101, -0.086), Models.fin(Color("#73463b")), -top.basis.z)
	for side: float in [-1.0, 1.0]:
		b.ball(top.translated_local(Vector3(side * 0.076, 0.144, 0.009)), Vector3(0.013, 0.023, 0.016), 6, skin)
	if not hair.is_empty():
		b.prism(top, [[0.122, 0.058, 0.032, 0.06], [0.196, 0.082, 0.062, 0.04],
				[0.211, 0.083, 0.101], [0.26, 0.078, 0.09], [0.286, 0.0, 0.0]], hair, 0.42)
	_ob_glasses(b, top)
	return top


## Two inlaid tapes on the outer bevel. Carry the same section round the knee or elbow,
## so neither stripe slides to the inside as the limb folds.
static func _ob_stripes(b: Body, a: Vector3, joint: Vector3, end: Vector3, side: float, sleeve: bool, navy: Array) -> void:
	var upper := (joint - a).normalized()
	var lower := (end - joint).normalized()
	var frame := Basis(Quaternion(Vector3.DOWN, upper))
	var bend := Basis(Quaternion(upper, lower))
	var mid := Basis(Quaternion.IDENTITY.slerp(bend.get_rotation_quaternion(), 0.5))
	var width := Vector3(0.077, 0.063, 0.042) if sleeve else Vector3(0.1, 0.085, 0.065)
	var start := a - upper * (0.047 if sleeve else 0.026)
	var finish := end - lower * (0.0 if sleeve else 0.018)
	var outline := [Vector2(1, -0.36), Vector2(0.92, -0.44), Vector2(0.74, -0.62), Vector2(0.62, -0.74),
			Vector2(0.44, -0.92), Vector2(0.36, -1), Vector2(-0.6, -1), Vector2(-1, -0.6),
			Vector2(-1, 0.6), Vector2(-0.6, 1), Vector2(0.6, 1), Vector2(1, 0.6)]
	var tape := Models.fin(Color("#e4e6e4"))
	var sheen := Models.fin(Color("#273954"))
	var prev: Array[Vector3] = []
	for i in outline.size() + 1:
		var q: Vector2 = outline[i % outline.size()]
		var r := frame * Vector3(q.x * side, 0, q.y)
		var row: Array[Vector3] = [start + r * width.x, joint + mid * r * width.y, finish + bend * r * width.z]
		if i > 0:
			var cloth := tape if i == 2 or i == 4 else (sheen if i == 7 or i == 11 else navy)
			for j in 2:
				b.s.quad(prev[j], row[j], row[j + 1], prev[j + 1], cloth, mid * r)
			b.s.tri(start, prev[0], row[0], navy, -upper)
			b.s.tri(finish, row[2], prev[2], navy, lower)
		prev = row
	var cuff := Transform3D(Body.along(joint, end).basis, finish)
	b.turned(cuff, [[-0.04, width.z * 1.19, width.z * 1.19], [0.008, width.z, width.z]], 8, Models.fin(Color("#101b30")))


static func _ob_shoe(b: Body, ankle: Vector3, pitch: float, kit: int, shin: Transform3D) -> void:
	var foot := Transform3D(Basis(Vector3.RIGHT, -pitch), ankle)
	var sock := Models.fin(Color("#e3e2da"))
	var leather := Models.fin(Color("#5d3b29"))
	var boot := Models.fin(Color("#161519"))
	var sole := Models.fin(Color("#302e31"))
	if kit == Kit.UNCLE:
		sole = Models.fin(Color("#412f25"))
		b.prism(shin, [[0.16, 0.0, 0.0], [0.16, 0.063, 0.07], [0.191, 0.064, 0.071],
				[0.39, 0.051, 0.055], [0.45, 0.054, 0.056]], sock, 0.28)
		RiderModels._shoe(b, ankle, pitch, sock)
		b.block(foot, Vector3(0, -0.036, 0.077), Vector3(0.134, 0.037, 0.022), leather)
		for z: float in [-0.146, -0.055]:
			var y := -0.014 if z < -0.1 else 0.003
			b.block(foot, Vector3(0, y, z), Vector3(0.15, 0.017, 0.047), leather)
			for x: float in [-0.071, 0.071]:
				b.block(foot, Vector3(x, y - 0.04, z), Vector3(0.012, 0.089, 0.047), leather)
	elif kit == Kit.TRACKSUIT:
		sole = Models.fin(Color("#b7babd"))
		RiderModels._shoe(b, ankle, pitch, Models.fin(Color("#ebebea")))
		b.prism(foot, [[-0.049, 0.07, 0.103, -0.029], [0.038, 0.058, 0.065], [0.038, 0.0, 0.0]], sock, 0.32)
		for j in 3:
			b.block(foot, Vector3(0, 0.02 - 0.009 * j, -0.063 - 0.02 * j), Vector3(0.092, 0.009, 0.011), sole)
	else:
		b.prism(shin, [[0.233, 0.0, 0.0], [0.233, 0.077, 0.084], [0.268, 0.079, 0.086],
				[0.394, 0.067, 0.07], [0.46, 0.072, 0.078]], boot, 0.29)
		RiderModels._shoe(b, ankle, pitch, boot)
		b.prism(foot, [[-0.067, 0.074, 0.124, -0.04], [0.03, 0.069, 0.076], [0.03, 0.0, 0.0]], boot, 0.3)
		for j in 4:
			b.block(shin, Vector3(0, 0.285 + j * 0.03, 0.084 - j * 0.003), Vector3(0.078, 0.009, 0.01), sole)
	b.prism(foot, [[-0.105, 0.0, 0.0, -0.066], [-0.105, 0.077, 0.156, -0.066],
			[-0.082 if kit == Kit.UNCLE else -0.065, 0.079, 0.156, -0.066],
			[-0.082 if kit == Kit.UNCLE else -0.065, 0.0, 0.0, -0.066]], sole, 0.18)


static func _ob_legs(b: Body, p: Dictionary, kit: int, cloth: Array) -> Array[Vector3]:
	var pelvis := Transform3D(Basis.from_euler(p.turn * -0.4), p.hips)
	var knees: Array[Vector3] = []
	var skin := Models.fin(SKIN)
	RiderModels._pelvis(b, pelvis, cloth)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(side * 0.09, -0.02, 0)
		if kit == Kit.UNCLE:
			hip.y -= 0.036
		var ankle: Vector3 = p.feet[i]
		var pitch: float = p.pitch[i]
		# Lowest corner of the sole, including the toe as it tips down.
		ankle.y = maxf(ankle.y, 0.105 * cos(pitch) + 0.222 * sin(pitch) + 0.0001)
		var spread := 0.72 if kit == Kit.TRACKSUIT and p.move == Move.GROOVE else 0.25
		var knee := RiderModels._joint(hip, ankle, RiderModels.THIGH, RiderModels.SHIN, Vector3(side * spread, 0, -1))
		knees.append(knee)
		if kit == Kit.TRACKSUIT:
			_ob_stripes(b, hip, knee, ankle, side, false, cloth)
		else:
			var fat := 1.18 if kit == Kit.FLAMINGO else 1.0
			var bare := 0.0 if kit == Kit.BRIDE else 0.14
			b.limb(hip, knee, ankle, [bare, 0.075 * fat, 0.08 * fat], [0.057 * fat, 0.063 * fat],
					[-0.06, 0.035, 0.04], skin, skin)
			if kit != Kit.BRIDE:
				var hem := 0.37 if kit == Kit.UNCLE else 0.215
				b.prism(Body.along(hip, knee), [[0.03, 0.0, 0.0], [0.03, 0.088, 0.085],
						[hem - 0.027, 0.092, 0.102], [hem, 0.095, 0.105], [hem, 0.0, 0.0]], cloth, 0.24)
		_ob_shoe(b, ankle, pitch, kit, Body.along(knee, ankle))
	return knees


## The grip is on the finished hand, after limiting reach. Leave space outside the
## stepping knee for the bags and outside the skirt for the bouquet.
static func _ob_arm(b: Body, p: Dictionary, chest: Transform3D, kit: int, i: int, knee: Vector3, cloth: Array) -> Transform3D:
	var side := 1.0 if i == 0 else -1.0
	var strong := kit == Kit.FLAMINGO
	var jacket := kit == Kit.TRACKSUIT
	var shoulder := chest * Vector3(side * (0.232 if strong else 0.202), 0.433, 0)
	var local: Vector3 = chest.affine_inverse() * p.hands[i]
	var pole: Vector3 = p.pole[i]
	if pole.is_zero_approx():
		pole = chest.basis * Vector3(side * 0.45, -0.4, 0.65)
	var elbow: Vector3
	var wrist: Vector3
	if jacket and p.move == Move.GROOVE:
		elbow = knee + Vector3(0, 0.123, 0.012)
		wrist = elbow + Vector3(-side * 0.084, -0.106 + 0.034 * sin(TAU * p.u - i), -0.228)
	else:
		var outside := 0.255
		if strong:
			outside = 0.342
			local.z = minf(local.z - 0.07, -0.19)
			local.y = maxf(0.36, 0.324 + 0.52 * local.y)
			pole = chest.basis * Vector3(side, -0.35, 0.25)
		elif kit == Kit.BRIDE:
			outside = 0.422 if i == 0 else 0.39
			local.y = maxf(0.154, local.y)
		elif kit == Kit.UNCLE:
			outside = 0.445 if i == 1 else 0.298
		elif i == 1:
			outside = 0.333
		if (kit == Kit.BRIDE and i == 0) or (not strong and kit != Kit.BRIDE and i == 1):
			# Tuck the elbow back to give the load room in front of the wrist.
			pole = chest.basis * Vector3(side * 0.48, -0.24, 1)
			local.z = minf(local.z, -0.137)
		local.x = side * maxf(outside, side * local.x)
		var target := chest * local
		elbow = RiderModels._joint(shoulder, target, RiderModels.UPPER, RiderModels.FORE, pole)
		if strong:
			elbow.y = maxf(elbow.y, chest.origin.y + 0.334)
			target.y = maxf(target.y, chest.origin.y + 0.37)
		wrist = elbow + (target - elbow).limit_length(RiderModels.FORE)
	var skin := Models.fin(SKIN)
	if jacket:
		_ob_stripes(b, shoulder, elbow, wrist, side, true, cloth)
	elif strong:
		var upper := Body.along(shoulder, elbow)
		var lower := Body.along(elbow, wrist)
		b.ball(upper, Vector3(0.094, 0.09, 0.096), 8, skin)
		b.turned(upper, [[0.015, 0.079, 0.077], [0.137, 0.082, 0.091], [shoulder.distance_to(elbow), 0.051, 0.052]], 8, skin)
		b.ball(lower, Vector3(0.055, 0.054, 0.056), 6, skin)
		b.turned(lower, [[0.0, 0.053, 0.052], [0.082, 0.062, 0.067], [elbow.distance_to(wrist), 0.034, 0.037]], 8, skin)
	else:
		var fat := 1.12 if kit == Kit.UNCLE else 0.93
		b.limb(shoulder, elbow, wrist, [-0.025, 0.052 * fat, 0.056 * fat],
				[0.039 * fat, 0.044 * fat], [0.0, 0.027, 0.032], skin, skin, true)
		b.ball(Transform3D(chest.basis, shoulder), Vector3(0.061, 0.059, 0.068) * fat, 8, skin)
	var grip := wrist + (wrist - elbow).normalized() * 0.049
	var fist := Transform3D(Body.along(elbow, wrist).basis, grip)
	b.ball(fist, Vector3(0.045, 0.07, 0.052), 8, skin)
	b.ball(fist.translated_local(Vector3(-side * 0.026, 0.001, -0.029)), Vector3(0.02, 0.033, 0.019), 5, skin)
	return fist


static func _uncle(b: Body, p: Dictionary) -> void:
	var chest := _ob_chest(p)
	var shorts := Models.fin(Color("#b49e7d"))
	var vest := Models.fin(Color("#e2e1d9"))
	var grey := Models.fin(Color("#817d77"))
	var gold := Models.fin(Color("#c5a05b"))
	var knees := _ob_legs(b, p, Kit.UNCLE, shorts)
	b.prism(chest, [[-0.085, 0.18, 0.135], [0.094, 0.183, 0.145]], shorts, 0.28)
	b.prism(chest, [[0.055, 0.187, 0.149], [0.096, 0.187, 0.149]], Models.fin(Color("#50392b")), 0.28)
	b.block(chest, Vector3(0, 0.075, -0.151), Vector3(0.057, 0.035, 0.009), gold)
	for side: float in [-1.0, 1.0]:
		b.block(chest, Vector3(side * 0.096, 0.073, -0.15), Vector3(0.021, 0.056, 0.012), shorts)
	# The front of the vest stretches farther than the back.
	var belly := [[0.092, 0.182, 0.144], [0.139, 0.213, 0.179, -0.034], [0.202, 0.218, 0.191, -0.046],
			[0.312, 0.195, 0.156, -0.029], [0.405, 0.19, 0.134], [0.405, 0.0, 0.0]]
	b.prism(chest, belly, vest, 0.45)
	var rib := Models.fin(Color("#bdbdb7"))
	for j in range(-5, 6):
		var prev := Vector3.ZERO
		for k in 5:
			var row: Array = belly[k]
			var point := chest * Vector3(j * 0.09 * row[1], row[0], -row[2] - 0.001 + (row[3] if row.size() > 3 else 0.0))
			var edge := chest.basis.x * 0.003
			if k > 0:
				b.s.quad(prev, prev + edge, point + edge, point, rib, -chest.basis.z)
			prev = point
	b.prism(chest, [[0.4, 0.186, 0.129], [0.458, 0.197, 0.105], [0.517, 0.069, 0.068], [0.517, 0.0, 0.0]], Models.fin(SKIN), 0.37)
	var top := _ob_head(b, p, chest, [])
	for side: float in [-1.0, 1.0]:
		b.prism(chest.translated_local(Vector3(side * 0.115, 0, 0)), [[0.4, 0.033, 0.137], [0.468, 0.03, 0.112],
				[0.509, 0.024, 0.062], [0.509, 0.0, 0.0]], vest, 0.15)
		b.pipe([chest * Vector3(side * 0.062, 0.522, -0.039), chest * Vector3(side * 0.076, 0.478, -0.103),
				chest * Vector3(side * 0.053, 0.417, -0.134), chest * Vector3(0, 0.383, -0.149)], 0.003, gold, 5)
		b.prism(top.translated_local(Vector3(side * 0.071, 0, 0)), [[0.138, 0.008, 0.041, 0.029],
				[0.191, 0.013, 0.064, 0.018], [0.221, 0.008, 0.055, 0.02], [0.232, 0.0, 0.0, 0.041]], grey, 0.32)
		var whiskers := top * Transform3D(Basis(Vector3.BACK, -side * 0.22), Vector3(side * 0.023, 0.117, -0.094))
		b.prism(whiskers, [[-0.015, 0.0, 0.0], [-0.012, 0.026, 0.013], [0.008, 0.021, 0.014],
				[0.013, 0.0, 0.0]], grey, 0.3)
	b.prism(top, [[0.12, 0.047, 0.02, 0.071], [0.19, 0.07, 0.032, 0.07], [0.221, 0.062, 0.026, 0.069],
			[0.23, 0.0, 0.0, 0.062]], grey, 0.4)
	_ob_arm(b, p, chest, Kit.UNCLE, 0, knees[0], vest)
	var grip := _ob_arm(b, p, chest, Kit.UNCLE, 1, knees[1], vest).origin
	# The load follows the change of foot half a beat later.
	var lag := 0.0 if p.move == Move.STILL else sin(PI * (p.u - 0.5))
	var bag := Transform3D(Basis.from_euler(Vector3(0.28 * lag, p.turn.y - 0.34, -0.45 - 0.11 * lag)), grip)
	var plastic := Models.fin(Color("#d9dedd"))
	var blue := Models.fin(Color("#3c6795"))
	for side: float in [-1.0, 1.0]:
		b.pipe([grip, bag * Vector3(side * 0.044, -0.02, 0), bag * Vector3(side * 0.081, -0.135, -0.04)], 0.013, plastic, 5)
		b.tube(bag * Vector3(side * 0.044, -0.02, 0), bag * Vector3(side * 0.081, -0.135, 0.04), 0.012, plastic, 5)
	var folds := [[-0.437, 0.0, 0.0], [-0.429, 0.126, 0.08], [-0.376, 0.141, 0.092], [-0.317, 0.143, 0.09],
			[-0.26, 0.139, 0.087], [-0.202, 0.13, 0.078], [-0.125, 0.103, 0.049], [-0.125, 0.0, 0.0]]
	for j in folds.size() - 1:
		b.prism(bag, [folds[j], folds[j + 1]], blue if j == 2 or j == 4 else plastic, 0.22)


static func _flamingo(b: Body, p: Dictionary) -> void:
	var chest := _ob_chest(p)
	var black := Models.fin(Color("#111114"))
	var skin := Models.fin(SKIN)
	var knees := _ob_legs(b, p, Kit.FLAMINGO, black)
	b.prism(chest, [[-0.085, 0.18, 0.133], [0.092, 0.155, 0.114]], black, 0.32)
	b.prism(chest, [[0.082, 0.154, 0.111], [0.208, 0.164, 0.112], [0.319, 0.208, 0.137],
			[0.415, 0.231, 0.15], [0.47, 0.228, 0.116], [0.534, 0.077, 0.072], [0.534, 0.0, 0.0]], skin, 0.36)
	b.prism(chest, [[0.308, 0.209, 0.139], [0.348, 0.218, 0.145]], black, 0.36)
	for side: float in [-1.0, 1.0]:
		var strap := chest.translated_local(Vector3(side * 0.119, 0, 0))
		b.prism(strap, [[0.316, 0.019, 0.143], [0.416, 0.019, 0.155], [0.477, 0.019, 0.122],
				[0.52, 0.019, 0.067], [0.52, 0.0, 0.0]], black)
		b.block(strap, Vector3(0, 0.391, -0.155), Vector3(0.046, 0.013, 0.009), Models.fin(STEEL))
	_ob_head(b, p, chest, [])
	for i in 2:
		_ob_arm(b, p, chest, Kit.FLAMINGO, i, knees[i], black)

	var pink := Models.fin(Color("#e77699"))
	var coral := Models.fin(Color("#ca5378"))
	var blush := Models.fin(Color("#f097ae"))
	var moving: bool = p.move != Move.STILL
	var bob := -cos(TAU * p.u - 0.93) if moving else 0.0
	var roll := sin(PI * (p.u - 0.18)) if moving else 0.0
	var lift: float = 0.18 * p.arc if p.move == Move.MARCH else 0.0
	var ring := Transform3D(Basis.from_euler(Vector3(lift + 0.044 * bob, p.turn.y, 0.06 * roll)),
			chest * Vector3(0, 0.073, 0) + Vector3.UP * (0.042 + 0.021 * bob))
	# Closed section round the waist, 525 mm from centre to the outside seam.
	b.turned(ring, [[0.0, 0.525, 0.525], [0.078, 0.478, 0.478], [0.108, 0.383, 0.383], [0.064, 0.307, 0.307],
			[0.0, 0.249, 0.249], [-0.073, 0.29, 0.29], [-0.108, 0.383, 0.383], [-0.078, 0.478, 0.478],
			[0.0, 0.525, 0.525]], 20, pink)
	b.turned(ring, [[0.0, 0.118, 0.091, 0.417], [0.093, 0.088, 0.063, 0.484], [0.162, 0.0, 0.0, 0.562]], 8, coral)
	for side: float in [-1.0, 1.0]:
		var wing := ring * Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(side * 0.412, 0.057, 0.019))
		b.ball(wing, Vector3(0.088, 0.068, 0.196), 7, blush)
	b.turned(ring, [[0.016, 0.113, 0.107, -0.402], [0.112, 0.081, 0.086, -0.435], [0.194, 0.061, 0.067, -0.411],
			[0.26, 0.056, 0.064, -0.366], [0.319, 0.059, 0.062, -0.381], [0.357, 0.064, 0.066, -0.416]], 9, pink)
	var head := ring * Transform3D(Basis(Vector3.UP, -0.83), Vector3(0.024, 0.364, -0.443))
	b.ball(head, Vector3(0.091, 0.086, 0.112), 10, pink)
	for side: float in [-1.0, 1.0]:
		b.ball(head.translated_local(Vector3(side * 0.079, 0.017, -0.034)), Vector3(0.011, 0.016, 0.016), 5, black)
	b.turned(head, [[-0.057, 0.04, 0.041, -0.166], [0.003, 0.053, 0.055, -0.132],
			[0.033, 0.038, 0.037, -0.092], [0.039, 0.0, 0.0, -0.085]], 7, Models.fin(Color("#f2d1b2")))
	b.turned(head, [[-0.119, 0.0, 0.0, -0.171], [-0.089, 0.027, 0.029, -0.18],
			[-0.057, 0.04, 0.041, -0.166]], 7, black)


static func _bride(b: Body, p: Dictionary) -> void:
	var chest := _ob_chest(p)
	var ivory := Models.fin(Color("#f1ede3"))
	var satin := Models.fin(Color("#d3cdc4"))
	var hair := Models.fin(Color("#2b201d"))
	var knees := _ob_legs(b, p, Kit.BRIDE, ivory)
	b.prism(chest, [[-0.065, 0.173, 0.122], [0.145, 0.132, 0.095], [0.28, 0.148, 0.106],
			[0.362, 0.18, 0.137, -0.014], [0.406, 0.175, 0.122], [0.406, 0.0, 0.0]], ivory, 0.38)
	b.prism(chest, [[0.399, 0.168, 0.119], [0.459, 0.189, 0.092], [0.512, 0.07, 0.061], [0.512, 0.0, 0.0]], Models.fin(SKIN), 0.38)
	for side: float in [-1.0, 1.0]:
		b.prism(chest.translated_local(Vector3(side * 0.126, 0, 0)), [[0.395, 0.014, 0.113], [0.46, 0.014, 0.097],
				[0.5, 0.014, 0.052], [0.5, 0.0, 0.0]], ivory)
	b.prism(chest, [[0.111, 0.146, 0.108], [0.146, 0.141, 0.104]], satin, 0.3)
	_ob_skirt(b, p, chest, knees)
	var top := _ob_head(b, p, chest, hair)
	b.ball(top.translated_local(Vector3(0, 0.133, 0.116)), Vector3(0.073, 0.066, 0.062), 8, hair)
	# Gather the veil into a comb above the bun and let the lower folds trail the shoulders.
	var drift := Vector3.ZERO if p.move == Move.STILL else Vector3(0.044 * p.half, 0.044 * p.arc, 0)
	var prev: Array[Vector3] = []
	for j in 13:
		var t := (j - 6) / 6.0
		var fold := 0.026 * (j % 2)
		var row: Array[Vector3] = [top * Vector3(0.062 * t, 0.255 - 0.025 * t * t, 0.066 + 0.2 * fold),
				top * Vector3(0.144 * t, 0.146, 0.197 - 0.123 * t * t + fold),
				chest * (Vector3(0.211 * t, 0.357 + 0.064 * t * t, 0.239 - 0.115 * t * t + fold) + drift)]
		if j > 0:
			for k in 2:
				# Follow the fold as it turns edge-on to the shoulders.
				var out := (row[k + 1] - prev[k]).cross(row[k] - prev[k + 1])
				b.s.quad(prev[k], row[k], row[k + 1], prev[k + 1], ivory, out)
				b.s.quad(prev[k], row[k], row[k + 1], prev[k + 1], satin, -out)
		prev = row
	var grip := _ob_arm(b, p, chest, Kit.BRIDE, 0, knees[0], ivory).origin
	_ob_arm(b, p, chest, Kit.BRIDE, 1, knees[1], ivory)
	var posy := Transform3D(chest.basis * Basis.from_euler(Vector3(-0.32, 0, -0.42)), grip)
	var leaf := Models.fin(Color("#46583b"))
	var red := Models.fin(Color("#ab343c"))
	b.tube(posy * Vector3(0, -0.102, 0), grip, 0.024, leaf, 7)
	b.turned(posy, [[0.0, 0.016, 0.016], [0.075, 0.022, 0.022], [0.145, 0.096, 0.096]], 8, leaf)
	b.turned(posy, [[0.039, 0.025, 0.025], [0.078, 0.025, 0.025]], 8, ivory)
	for j in 6:
		var a := TAU * j / 6
		var bud := posy.translated_local(Vector3(0.068 * cos(a), 0.151 + 0.008 * (j % 2), 0.068 * sin(a)))
		b.ball(bud, Vector3(0.047, 0.048, 0.047), 7, red if j % 2 == 0 else ivory)
	b.ball(posy.translated_local(Vector3(0, 0.183, 0)), Vector3(0.052, 0.054, 0.052), 7, ivory)


## Each flounce grows out of the one below. The front hem rides up over a marching knee.
static func _ob_skirt(b: Body, p: Dictionary, chest: Transform3D, knees: Array[Vector3]) -> void:
	var sway := 0.0 if p.move == Move.STILL else sin(PI * (p.u - 0.23))
	var forward := maxf(0.0, chest.origin.z - minf(knees[0].z, knees[1].z))
	var rise := maxf(0.0, maxf(knees[0].y, knees[1].y) - chest.origin.y + 0.39)
	var layers := [Models.fin(Color("#ddd9d4")), Models.fin(Color("#ebe7e0")), Models.fin(Color("#f5f1e9"))]
	var trim := Models.fin(Color("#c6bfba"))
	var prev: Array[Vector3] = []
	for j in 25:
		var a := TAU * j / 24
		var out := Vector3(cos(a), 0, sin(a))
		var waist := chest * Vector3(out.x * 0.147, 0.13, out.z * 0.107)
		var hem := chest.origin + Vector3(0.043 * sway, -0.391 + 0.041 * sway * out.x, -0.48 * forward)
		hem += Vector3(0.48 * out.x, minf(0.48, 1.55 * rise) * smoothstep(0.0, 0.87, -out.z), (0.37 + 0.44 * forward) * out.z)
		var row: Array[Vector3] = []
		for tier in 3:
			var t := 1.0 - tier * 0.24
			var fold := 0.032 * (j % 2)
			var edge := waist.lerp(hem, t) + out * (0.052 * tier + fold)
			var start := waist if tier == 2 else waist.lerp(hem, t - 0.24) + out * (0.052 * (tier + 1) + fold - 0.028)
			row.append(start)
			row.append(edge + Vector3.UP * 0.017 - out * 0.005)
			row.append(edge)
			if j > 0:
				var k := tier * 3
				b.s.quad(prev[k], row[k], row[k + 1], prev[k + 1], layers[tier], out + Vector3.UP)
				b.s.quad(prev[k + 1], row[k + 1], edge, prev[k + 2], trim, out)
		prev = row


static func _tracksuit(b: Body, p: Dictionary) -> void:
	if p.move == Move.GROOVE:
		# Sit back behind the heels. The knees carry the elbows through the bounce.
		p = p.duplicate()
		p.hips = Vector3(0.019 * p.half, 0.465 - 0.058 * p.down, 0.197)
		p.turn = Vector3(0, 0.07 * p.half, 0)
		p.lean = -28.0 - 4.0 * p.down
		p.nod = 9.0 - 8.0 * p.down
		p.feet = [Vector3(0.28, 0.105, -0.083), Vector3(-0.28, 0.105, -0.083)]
		p.pitch = [0.0, 0.0]
	var chest := _ob_chest(p)
	var navy := Models.fin(Color("#24427e"))
	var knit := Models.fin(Color("#1b3160"))
	var zip := Models.fin(Color("#84909d"))
	var knees := _ob_legs(b, p, Kit.TRACKSUIT, navy)
	b.prism(chest, [[-0.08, 0.0, 0.0], [-0.08, 0.188, 0.139], [-0.018, 0.187, 0.138]], knit, 0.28)
	b.prism(chest, [[-0.022, 0.186, 0.137], [0.043, 0.209, 0.152], [0.101, 0.188, 0.14],
			[0.402, 0.213, 0.144], [0.471, 0.207, 0.119], [0.53, 0.087, 0.081]], navy, 0.29)
	b.prism(chest, [[0.507, 0.123, 0.1], [0.589, 0.088, 0.086], [0.589, 0.0, 0.0]], knit, 0.37)
	b.pipe([chest * Vector3(0, -0.064, -0.14), chest * Vector3(0, 0.043, -0.156),
			chest * Vector3(0, 0.101, -0.144), chest * Vector3(0, 0.403, -0.148),
			chest * Vector3(0, 0.472, -0.123), chest * Vector3(0, 0.51, -0.105), chest * Vector3(0, 0.584, -0.09)], 0.005, zip)
	b.block(chest, Vector3(0, 0.565, -0.099), Vector3(0.014, 0.039, 0.009), zip)
	var top := _ob_head(b, p, chest, Models.fin(Color("#342820")))
	b.prism(top, [[0.194, 0.0, 0.0], [0.194, 0.094, 0.111], [0.221, 0.096, 0.114],
			[0.266, 0.095, 0.12, 0.015], [0.292, 0.058, 0.08], [0.3, 0.0, 0.0]], navy, 0.41)
	b.prism(top, [[0.196, 0.0, 0.0, 0.133], [0.196, 0.089, 0.074, 0.133],
			[0.208, 0.089, 0.074, 0.133], [0.208, 0.0, 0.0, 0.133]], knit, 0.34)
	b.block(top, Vector3(0, 0.209, -0.113), Vector3(0.089, 0.018, 0.007), knit)
	b.block(top, Vector3(0.025, 0.209, -0.119), Vector3(0.016, 0.019, 0.006), zip)
	var webbing := Models.fin(Color("#101114"))
	var belt := [Vector3(-0.162, 0.487, -0.104), Vector3(-0.083, 0.393, -0.151),
			Vector3(0.136, 0.208, -0.15), Vector3(0.204, 0.148, -0.079),
			Vector3(0.203, 0.144, 0.094), Vector3(0.121, 0.209, 0.15),
			Vector3(-0.088, 0.398, 0.151), Vector3(-0.162, 0.487, 0.104), Vector3(-0.162, 0.498, 0)]
	belt.append(belt[0])
	for j in belt.size() - 1:
		var a: Vector3 = chest * belt[j]
		var c: Vector3 = chest * belt[j + 1]
		b.block(Body.along(a, c), Vector3(0, a.distance_to(c) * 0.5, 0), Vector3(0.041, a.distance_to(c) + 0.014, 0.017), webbing)
	var pouch := chest * Transform3D(Basis(Vector3.BACK, -0.53), Vector3(-0.016, 0.348, -0.167))
	b.prism(pouch, [[-0.073, 0.0, 0.0], [-0.073, 0.084, 0.044], [0.041, 0.138, 0.055],
			[0.068, 0.132, 0.042], [0.068, 0.0, 0.0]], webbing, 0.27)
	b.block(pouch, Vector3(0, 0.027, -0.055), Vector3(0.193, 0.007, 0.005), Models.fin(Color("#505156")))
	b.block(pouch, Vector3(-0.07, 0.013, -0.06), Vector3(0.011, 0.031, 0.006), zip)
	_ob_arm(b, p, chest, Kit.TRACKSUIT, 0, knees[0], navy)
	var fist := _ob_arm(b, p, chest, Kit.TRACKSUIT, 1, knees[1], navy)
	var bag := Transform3D(Basis.looking_at(fist.basis.y, Vector3.UP), fist.origin)
	var paper := Models.fin(Color("#bd9665"))
	b.prism(bag, [[-0.097, 0.0, 0.0], [-0.097, 0.046, 0.032], [0.0, 0.032, 0.023],
			[0.102, 0.059, 0.037]], paper, 0.14)
	b.prism(bag, [[0.087, 0.062, 0.04], [0.109, 0.062, 0.04], [0.105, 0.054, 0.034]], Models.fin(Color("#d3af7c")), 0.14)
	b.block(bag, Vector3(0, 0.093, 0), Vector3(0.109, 0.009, 0.066), webbing)
	for j in 9:
		var seed := bag * Transform3D(Basis(Vector3.BACK, sin(j * 3.7)), Vector3((j % 3 - 1) * 0.031, 0.103, (floori(j / 3.0) - 1) * 0.02))
		b.turned(seed, [[-0.013, 0.0, 0.0], [0.0, 0.008, 0.007], [0.015, 0.0, 0.0]], 4, Models.fin(Color("#413a31")))


## A fine gunmetal chain on the oversized tee.
static func _boy(b: Body, chest: Transform3D) -> void:
	var chain := Models.fin(Color("#878686"))
	for side: float in [-1.0, 1.0]:
		b.pipe([chest * Vector3(side * 0.075, 0.535, -0.035), chest * Vector3(side * 0.083, 0.491, -0.114),
				chest * Vector3(side * 0.067, 0.448, -0.148), chest * Vector3(side * 0.039, 0.397, -0.15),
				chest * Vector3(0, 0.375, -0.151)], 0.0032, chain, 5)


## One mask per dancer. Keep the draw count in step with the seeded positions and moves.
static func _outfit(rng: RandomNumberGenerator) -> int:
	var look := 0
	var hair := rng.randf()
	if hair < 0.15:
		look |= 1 << LOOK_CAP
	elif hair < 0.39:
		look |= 1 << LOOK_BRAID
	elif hair < 0.54:
		look |= 1 << LOOK_JACKET
	elif hair < 0.67:
		look |= 1 << LOOK_FAIR
	var style := rng.randf()
	if style < 0.55:
		look |= 1 << LOOK_BARE
		if rng.randf() < 0.48:
			look |= 1 << LOOK_CROP
	var legs := rng.randf()
	if legs < 0.55:
		look |= 1 << LOOK_CARGO
	elif legs < 0.6:
		look |= 1 << LOOK_SHORTS
	if rng.randf() < 0.85:
		look |= 1 << LOOK_SHADES
	var loose := rng.randf()
	if look & (1 << LOOK_JACKET):
		look |= 1 << LOOK_BARE
	elif style >= 0.55 and loose < 0.64:
		look |= (1 << LOOK_BARE) | (1 << LOOK_TEE)
	return look


func _build_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260828
	var n := int(spec.get("crowd", 170))
	var wide := float(spec.get("wide", 11.0))
	var deep := float(spec.get("deep", 26.0))
	var taken: Array[Vector2] = []
	var tries := 0
	while _people.size() < n and tries < 20000:
		tries += 1
		# Thick at the loudspeakers, loose at the back.
		var far := pow(rng.randf(), 1.35)
		var p := Vector2(rng.randf_range(-1.0, 1.0) * wide * (0.75 + 0.25 * far), 4.0 + far * deep)
		var gap := lerpf(0.62, 0.9, far)
		var free := true
		for q in taken:
			if q.distance_to(p) < gap:
				free = false
				break
		if not free:
			continue
		taken.append(p)
		if Vector2(14.6, 8.5).distance_to(p) < 3.6:
			continue
		var blocked := false
		for l: Array in spec.get("lens", []):  # nobody stands in the camera
			blocked = blocked or (float(l[2]) < 8.0 and Vector2(l[1], l[3]).distance_to(p) < 1.7)
		for q: Array in spec.get("pair", []):
			blocked = blocked or Vector2(q[0], q[1]).distance_to(p) < 1.25 or (absf(float(q[0]) - p.x) < 0.7 and absf(float(q[1]) + 1.6 - p.y) < 1.6)
		for q: Array in spec.get("heroes", []):
			blocked = blocked or Vector2(q[0], q[1]).distance_to(p) < 0.95
		for q: Array in spec.get("odd", []):  # room round each, and nobody between them and their camera
			blocked = blocked or Vector2(q[0], q[1]).distance_to(p) < 1.35 or (absf(float(q[0]) - p.x) < 1.1 and p.y < float(q[1]) and p.y > float(q[1]) - float(spec.get("odd_room", 4.0)))
		if blocked:
			continue
		var look := _outfit(rng)
		var move := SHARE[rng.randi() % SHARE.size()]
		if rng.randf() < 0.05:
			move = Move.FAN
		if move == Move.NOD and p.y > 22.0:
			move = Move.MARCH  # the nearest ones to the camera dance
		if rng.randf() < 0.05:
			move = Move.PHONE
		_people.append({"p": Vector3(p.x, _ground(p.x, p.y) + SAND + 0.06, p.y), "yaw": atan2(p.x, p.y) + rng.randf_range(-0.45, 0.45),
				"move": move, "off": (rng.randi() % 4) * STEPS / 4 + (rng.randi() % 5 - 2), "look": look, "s": rng.randf_range(0.93, 1.07),
				"paint": Color(CLOTHS[rng.randi() % CLOTHS.size()]), "late": rng.randf()})
	# The ones the low cameras look at: [x, z, turn from the loudspeakers, move, beats late, look].
	for q: Array in spec.get("heroes", []):
		_people.append({"p": Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.06, q[1]), "yaw": atan2(q[0], q[1]) + deg_to_rad(q[2]), "move": Move.keys().find(String(q[3])),
				"off": int(float(q[4]) * STEPS / BEATS), "look": int(q[5]), "s": 1.0, "paint": Color(CLOTHS[_people.size() % 3]), "late": 1.0})
	# Three on somebody's shoulders.
	for q: Vector2 in [Vector2(-6.8, 13.4), Vector2(4.8, 19.0), Vector2(-1.2, 24.5)]:
		var at := Vector3(q.x, _ground(q.x, q.y) + SAND + 0.06, q.y)
		var yaw := atan2(q.x, q.y)
		_people.append({"p": at, "yaw": yaw, "move": Move.CARRY, "off": 0, "look": 1 << LOOK_CARGO, "s": 1.06, "paint": Color(CLOTHS[3]), "late": 1.0})
		_people.append({"p": at + Vector3(0, 1.5, 0), "yaw": yaw, "move": Move.SIT, "off": 0, "look": (1 << LOOK_BARE) | (1 << LOOK_CROP) | (1 << LOOK_SHADES) | (1 << LOOK_BRAID), "s": 0.96, "paint": Color(CLOTHS[0]), "late": 1.0})
	for q in _seats:
		_people.append({"p": Vector3(q.x, _ground(q.x, q.z) + SAND, q.z), "yaw": q.y, "move": Move.REST, "off": 0, "look": _outfit(rng), "s": 1.0, "paint": Color(CLOTHS[1]), "late": 1.0})
	_people.append({"p": Vector3(0.1, _ground(0.0, 1.0) + 0.7, 0.72), "yaw": PI, "move": Move.DJ, "off": 0, "look": (1 << LOOK_BARE) | (1 << LOOK_SHADES), "s": 1.04, "paint": Color(CLOTHS[0]), "late": 0.0})
	# On their way in along the trodden way, some of them dancing already.
	for i in 22:
		var x := 16.5 + i * 1.35 + rng.randf_range(-0.4, 0.4)
		var z := 34.0 - (x - 14.0) * 0.12 - 1.6 * sin(x * 0.3) + rng.randf_range(-0.9, 0.9)
		_people.append({"p": Vector3(x, _ground(x, z) + SAND, z), "yaw": PI * 0.5 + rng.randf_range(-0.4, 0.4), "move": [Move.NOD, Move.MARCH, Move.REST, Move.NOD, Move.PHONE][i % 5] if i % 5 != 2 else Move.FIST,
				"off": rng.randi() % STEPS, "look": _outfit(rng), "s": rng.randf_range(0.94, 1.06), "paint": Color(CLOTHS[rng.randi() % CLOTHS.size()]), "late": 1.0})
	# The ones who always get behind the decks.
	for q: Array in spec.get("booth", []):
		var up := 0.7
		_people.append({"p": Vector3(q[0], _ground(q[0], maxf(q[1], 0.0)) + up, q[1]), "yaw": PI + deg_to_rad(q[2]), "move": Move.keys().find(String(q[3])),
				"off": int(float(q[4]) * STEPS / BEATS), "look": int(q[5]), "s": 1.0, "paint": Color(CLOTHS[_people.size() % 3]), "late": 1.0})
	for q: Array in spec.get("pair", []):
		var kit: int = Kit.keys().find(String(q[4]))
		var move: int = Move.keys().find(String(q[3]))
		for m: int in [move, Move.STILL, Move.UP, Move.NOD]:
			_add_kit(kit, m, 1)
		_people.append({"p": Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.06, q[1]), "yaw": deg_to_rad(q[2]), "move": move, "off": 0, "s": 1.0 if kit == Kit.BOY else 0.94,
				"look": (1 << LOOK_BARE) | (1 << LOOK_CARGO if kit == Kit.BOY else 1 << LOOK_CROP), "paint": Color(CLOTHS[0]), "late": 0.0, "kit": kit})
	# The odd ones: [x, z, turn from the loudspeakers, move, who, beats late]; "BOAR" is the wild boar, who only nods.
	for q: Array in spec.get("odd", []):
		var at := Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.06, q[1])
		var yaw := atan2(float(q[0]), float(q[1])) + deg_to_rad(q[2])
		if String(q[4]) == "PIGLET":
			_build_piglet(q)
			continue
		if String(q[4]) == "BOAR":
			_build_boar(Transform3D(Basis(Vector3.UP, yaw), at))
			continue
		var kit: int = Kit.keys().find(String(q[4]))
		var move: int = Move.keys().find(String(q[3]))
		for m: int in [move, Move.STILL, Move.UP, Move.NOD]:
			_add_kit(kit, m, 1)
		_people.append({"p": at, "yaw": yaw, "move": move, "off": int(float(q[5]) * STEPS / BEATS), "s": 1.0, "look": 0, "paint": Color(CLOTHS[0]), "late": 0.0, "kit": kit})
	for m in MOVES:
		for k in STEPS:
			if k > 0 and m == Move.STILL:
				_pools.append(_multi(_pools[-1].mesh, Models.material(), 0, false, true))
			else:
				_pools.append(_multi(_mesh_of(dancer(m, k)), Models.material(), 0, false, true))
	_counts.resize(_pools.size())


## Warsaw's own guest: a wild boar with a glow stick for a collar.
func _build_boar(at: Transform3D) -> void:
	_boar = _multi(BoarModels.mesh(), BoarModels.material(), 1, false, true)
	at.basis *= Basis.from_scale(Vector3.ONE * 0.86)
	_boar.set_instance_transform(0, at)
	var b := Body.new()
	var glow := Models.fin(Color("#7dffb0"), Models.LIT_SIGN)
	var ring: Array[Vector3] = []
	for k in 13:
		var a := TAU * k / 12.0
		ring.append(Vector3(sin(a) * 0.355, 0.72 + cos(a) * 0.36, -0.3 + 0.03 * cos(a)))
	b.pipe(ring, 0.016, glow, 5)
	_collar = _add(b.s)
	_collar.transform = at


## A striped young one on a pile of crates in the crowd, who dances on every beat (F, 2026-12-26: "one more small boar
## somewhere in the background, dancing too").
func _build_piglet(q: Array) -> void:
	var g := _ground(q[0], q[1]) + SAND
	var b := Body.new()
	for i in 3:
		var crate := Transform3D(Basis(Vector3.UP, 0.12 * (i - 1) + deg_to_rad(q[2])), Vector3(q[0], g + 0.31 * i, q[1]))
		var red := Models.fin([Color("#8c2320"), Color("#25405e"), Color("#8c2320")][i])
		b.block(crate, Vector3(0, 0.155, 0), Vector3(0.62, 0.3, 0.46), red)
		b.block(crate, Vector3(0, 0.2, 0), Vector3(0.64, 0.07, 0.48), Models.fin(Color("#111114")))
	_add(b.s)
	_piglet = _multi(BoarModels.mesh(), BoarModels.material(), 1, false, true)
	_piglet_at = Transform3D(Basis(Vector3.UP, atan2(float(q[0]), float(q[1])) + deg_to_rad(q[2])), Vector3(q[0], g + 0.93, q[1]))


func _pose_boar(beats: float) -> void:
	if _boar == null:
		return
	var down := pow(0.5 + 0.5 * cos(TAU * beats), 1.5)
	var still := _in_break(beats)
	if _piglet != null:  # hops on the beat and swings its behind, first one way, then the other
		var f := fposmod(beats, 1.0)
		var hop := 0.0 if still else 0.13 * sin(PI * f)
		var way := 0.0 if still else 0.42 * sin(PI * beats)
		_piglet.set_instance_transform(0, _piglet_at * Transform3D(Basis(Vector3.UP, way) * Basis(Vector3.RIGHT, 0.0 if still else 0.2 * cos(TAU * f)) * Basis.from_scale(Vector3.ONE * 0.9), Vector3(0, hop, 0)))
		_piglet.set_instance_custom_data(0, BoarModels.custom(BoarModels.PIGLET, fposmod(beats / 2.0, 1.0), 0.0 if still else 0.5, 0.0, true, 0.6))
	_boar.set_instance_custom_data(0, BoarModels.custom(BoarModels.SOW, fposmod(beats / 4.0, 1.0), 0.0, 0.0 if still else 0.42 * down, true, 0.5))


## The pictures of one move for a made figure, `n` of them at most.
func _add_kit(kit: int, move: int, n: int) -> void:
	if _kits.has(Vector2i(kit, move)):
		return
	var row: Array[MultiMesh] = []
	for k in (1 if move == Move.STILL else STEPS):
		row.append(_multi(_mesh_of(dancer(move, k, kit)), Models.material(), n, false, true))
		row[-1].visible_instance_count = 0
	_kits[Vector2i(kit, move)] = row


func _pose_kit(kit: int, move: int, step: int, i: int, at: Transform3D, look: int, paint: Color) -> void:
	var mm: MultiMesh = _kits[Vector2i(kit, move)][0 if move == Move.STILL else step]
	if mm.visible_instance_count == 0:  # the others of this kit may be at another picture: none of them shows here yet
		mm.visible_instance_count = mm.instance_count
		for k in mm.instance_count:
			mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ZERO), at.origin))
	mm.set_instance_transform(i, at)
	mm.set_instance_custom_data(i, Color(paint.r, paint.g, paint.b, 16.0 * look + 2.0))


func _pose_people(beats: float) -> void:
	_pose_boar(beats)
	var bar := beats / 4.0
	var broken := _in_break(beats)
	var at := float(spec.get("break", 1e6))
	var dropped := bar >= at + 1.0
	var rows: Array[Array] = []
	rows.resize(_pools.size())
	for p: Dictionary in _people:
		var move: int = p["move"]
		var paired := move == Move.CARRY or move == Move.SIT or move == Move.REST
		var lit := false
		if broken and _boat != null:  # the lamps snap on and everybody stands still, all at once (F, 2026-12-26)
			lit = bar - at > 0.04 * float(p["late"]) and move != Move.DJ
		if lit and move != Move.PHONE and not paired:
			move = Move.STILL
		elif broken and move != Move.PHONE and move != Move.DJ and not paired:
			move = Move.NOD
		elif dropped and move != Move.DJ and move != Move.PHONE and move != Move.FAN and not paired and bar < at + 2.0 and float(p["late"]) < 0.16:
			move = Move.UP
		var step := posmod(int(floor(beats / BEATS * STEPS + 0.001)) + int(p["off"]), STEPS)
		var id := move * STEPS + (0 if move == Move.STILL else (10 if broken and paired else step))
		if rows[id] == null:
			rows[id] = []
		var o: Vector3 = p["p"]
		var yaw: float = p["yaw"]
		if lit:
			var to := _boat.position - o
			yaw = lerp_angle(yaw, atan2(-to.x, -to.z), smoothstep(0.0, 0.12, bar - at - 0.04 * float(p["late"])))
		if p.has("kit"):
			_pose_kit(p["kit"], move, step, 0, Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * float(p["s"])), o), p["look"], p["paint"])
			continue
		rows[id].append([Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * float(p["s"])), o), p])
	for id in _pools.size():
		var row: Array = rows[id] if rows[id] != null else []
		var mm := _pools[id]
		if mm.instance_count < row.size():
			mm.instance_count = row.size()
		mm.visible_instance_count = row.size()
		for i in row.size():
			var p: Dictionary = row[i][1]
			var c: Color = p["paint"]
			mm.set_instance_transform(i, row[i][0])
			mm.set_instance_custom_data(i, Color(c.r, c.g, c.b, 16.0 * int(p["look"]) + 2.0))


# --- the river ----------------------------------------------------------------------------------

func _build_boat() -> void:
	_search = SpotLight3D.new()
	_search.spot_range = 130.0
	_search.spot_angle = 3.6
	_search.spot_attenuation = 0.4
	_search.light_color = Color("#dfeaff")
	add_child(_search)
	_blue = OmniLight3D.new()  # the boat's blue lamp on whoever stands at the water's side
	_blue.omni_range = 34.0
	_blue.light_color = Color("#2f63ff")
	_blue.position = Vector3(6.0, 2.2, 42.0)
	add_child(_blue)
	_key = SpotLight3D.new()  # what a phone's lamp and the bar's white do to whoever dances at the lens
	_key.spot_range = 9.0
	_key.spot_angle = 38.0
	_key.light_color = Color("#e4e9ff")
	add_child(_key)
	if not spec.has("boat"):
		return
	_boat = Node3D.new()
	add_child(_boat)
	var hull := _add(_police_boat())
	hull.reparent(_boat, false)
	for i in 2:
		var b := Body.new()
		b.block(Transform3D.IDENTITY, Vector3((i * 2 - 1) * 0.42, 3.27, 0.2), Vector3(0.62, 0.2, 0.3), Models.fin(Color("#4d86ff"), Models.LIT_SIGN))
		var mi := _add(b.s)
		mi.reparent(_boat, false)
		_beacon.append(mi)
	# A grab rail at each officer's left hand: COP_NOD rests it there.
	var grab := Body.new()
	var bar := Models.fin(Color("#c3c8cd"))
	for z: float in [-0.42, 0.12]:
		grab.tube(Vector3(-0.42, 0.0, z), Vector3(-0.42, 0.97, z), 0.02, bar)
	grab.tube(Vector3(-0.42, 0.97, -0.46), Vector3(-0.42, 0.97, 0.16), 0.024, bar)
	for i in DECK.size():
		var mi := _add(grab.s)
		mi.reparent(_boat, false)
		_grips.append(mi)
		mi.transform = Transform3D(Basis(Vector3.UP, _watch(i) - atan2(float(spec["boat"][0]) - float(spec["boat"][1]), 0.0)), DECK[i])
	for i in DECK.size():
		var row: Array[MultiMesh] = []
		for n in COP_TAKE:
			row.append(_multi(_mesh_of(dancer(Move.COP_DANCE, 0, Kit.POLICE, _cop_stance(i, n))), Models.material(), 1, false, true))
			row[-1].visible_instance_count = 0
		_kits[Vector2i(Kit.POLICE, COP_ROW + i)] = row


## A patrol boat of the river police, 9.4 m, its bow at -z: a dark blue hull with a yellow and white band and a grey
## fender, a lit wheelhouse with the light bar on it, rails, and an open deck behind for the crew.
static func _police_boat() -> Models.Shape:
	var b := Body.new()
	var navy := Models.fin(Color("#17336b"))
	var white := Models.fin(Color("#e6e9ea"))
	var grey := Models.fin(Color("#4a5057"))
	var rail := Models.fin(Color("#c3c8cd"))
	# Stations from the bow: z, half the deck's width, half the keel's, the deck's height.
	var st := [[-5.2, 0.03, 0.02, 1.62], [-4.4, 0.62, 0.3, 1.5], [-3.2, 1.12, 0.7, 1.34], [-1.4, 1.42, 1.1, 1.18], [1.0, 1.5, 1.25, 1.08], [4.2, 1.45, 1.25, 1.05]]
	for i in st.size() - 1:
		var p: Array = st[i]
		var q: Array = st[i + 1]
		for s: float in [-1.0, 1.0]:
			var at := func(r: Array, h: float) -> Vector3:  # h: 0 at the keel, 1 at the deck
				return Vector3(s * lerpf(r[2], r[1], pow(h, 0.7)), lerpf(-0.35, r[3], h), float(r[0]) + (0.5 * (1.0 - h) if i == 0 and r == p else 0.0))
			for band: Array in [[0.0, 0.62, navy], [0.62, 0.74, Models.fin(Color("#f2c230"))], [0.74, 0.88, white], [0.88, 1.0, Models.fin(Color("#2b2f36"))]]:
				b.s.quad(at.call(p, band[0]), at.call(q, band[0]), at.call(q, band[1]), at.call(p, band[1]), band[2], Vector3(s, 0.1, -0.2))
			b.tube(at.call(p, 0.95) + Vector3(s * 0.04, 0, 0), at.call(q, 0.95) + Vector3(s * 0.04, 0, 0), 0.075, Models.fin(Color("#31353c")), 6)
		b.s.quad(Vector3(-p[1], p[3] - 0.03, p[0]), Vector3(p[1], p[3] - 0.03, p[0]), Vector3(q[1], q[3] - 0.03, q[0]), Vector3(-q[1], q[3] - 0.03, q[0]), grey, Vector3.UP)
	b.s.quad(Vector3(-1.25, -0.35, 4.2), Vector3(1.25, -0.35, 4.2), Vector3(1.45, 1.05, 4.2), Vector3(-1.45, 1.05, 4.2), navy, Vector3.BACK)
	b.block(Transform3D.IDENTITY, Vector3(0, 0.75, 4.45), Vector3(0.62, 1.1, 0.5), Models.fin(Color("#15171b")))  # the engine
	b.block(Transform3D.IDENTITY, Vector3(0, 1.36, 4.42), Vector3(0.7, 0.3, 0.62), Models.fin(Color("#23262c")))
	# The working deck: tread plates with worn edges, a hatch, a box, a coiled rope, cleats, wet boot prints.
	var tread := Models.fin(Color("#5b626a"))
	var worn := Models.fin(Color("#6f767e"))
	for i in 5:
		for s: float in [-1.0, 1.0]:
			var c := Vector3(s * 0.64, 1.055, 1.42 + i * 0.6)
			b.block(Transform3D.IDENTITY, c, Vector3(1.24, 0.02, 0.57), tread)
			for k in 7:  # the raised ribs, one way and the other in turn
				b.block(Transform3D(Basis(Vector3.UP, 0.7 if (k + i) % 2 else -0.7), c + Vector3(-0.51 + 0.17 * k, 0.012, 0.0)), Vector3.ZERO, Vector3(0.03, 0.012, 0.36), worn)
	b.block(Transform3D.IDENTITY, Vector3(0.62, 1.08, 2.6), Vector3(0.7, 0.03, 0.7), Models.fin(Color("#30353b")))
	b.block(Transform3D.IDENTITY, Vector3(0.62, 1.1, 2.86), Vector3(0.2, 0.03, 0.05), rail)
	b.block(Transform3D.IDENTITY, Vector3(1.08, 1.27, 1.62), Vector3(0.42, 0.42, 0.8), Models.fin(Color("#d3601f")))  # life jackets
	b.block(Transform3D.IDENTITY, Vector3(1.08, 1.5, 1.62), Vector3(0.46, 0.05, 0.84), Models.fin(Color("#e9e4d8")))
	b.block(Transform3D.IDENTITY, Vector3(1.1, 1.2, 2.32), Vector3(0.4, 0.28, 0.4), Models.fin(Color("#23262c")))
	for ring in 3:
		var turns: Array = []
		for k in 13:
			turns.append(Vector3(0.98, 1.1 + 0.045 * ring, 3.72) + Vector3(cos(TAU * k / 12.0), 0, sin(TAU * k / 12.0)) * (0.27 - 0.03 * ring))
		b.pipe(turns, 0.026, Models.fin(Color("#c9b98f")))
	for s: float in [-1.0, 1.0]:
		for z: float in [1.35, 3.9]:
			b.block(Transform3D.IDENTITY, Vector3(s * 1.33, 1.1, z), Vector3(0.07, 0.09, 0.07), rail)
			b.block(Transform3D.IDENTITY, Vector3(s * 1.33, 1.16, z), Vector3(0.06, 0.04, 0.3), rail)
	# The wheelhouse: posts, warm light inside, the wheel's console and one more at it.
	var g := -1.7
	var e := 1.05
	b.block(Transform3D.IDENTITY, Vector3(0, 1.42, (g + e) * 0.5), Vector3(2.1, 0.66, e - g), white)
	b.block(Transform3D.IDENTITY, Vector3(0, 1.5, (g + e) * 0.5), Vector3(2.13, 0.14, e - g + 0.03), Models.fin(Color("#17336b")))
	b.block(Transform3D.IDENTITY, Vector3(0, 2.93, (g + e) * 0.5 + 0.1), Vector3(2.3, 0.16, e - g + 0.5), white)
	b.block(Transform3D.IDENTITY, Vector3(0, 2.84, (g + e) * 0.5), Vector3(1.7, 0.03, 1.8), Models.fin(Color("#ffdca0"), Models.LIT_SIGN))
	for x: float in [-1.02, 1.02]:
		for z: float in [g + 0.03, -0.4, e - 0.03]:
			b.block(Transform3D.IDENTITY, Vector3(x, 2.3, z), Vector3(0.09, 1.16, 0.09), white)
		b.s.side_rect(x * 0.97, -signf(x), 1.76, 2.84, g, e, Models.fin(Color("#5d4c33"), Models.LIT_SIGN))
	b.block(Transform3D.IDENTITY, Vector3(0, 1.95, g + 0.35), Vector3(1.5, 0.4, 0.4), Models.fin(Color("#23262c")))
	b.block(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.35, 2.2, g + 0.45)), Vector3.ZERO, Vector3(0.5, 0.3, 0.03), Models.fin(Color("#58d0a0"), Models.LIT_SIGN))
	b.prism(Transform3D(Basis.IDENTITY, Vector3(-0.4, 1.7, -0.5)), [[0.0, 0.2, 0.13], [0.55, 0.23, 0.14], [0.66, 0.08, 0.08]], Models.fin(Color("#1b2a50")), 0.3)
	b.prism(Transform3D(Basis.IDENTITY, Vector3(-0.4, 2.38, -0.52)), [[0.0, 0.07, 0.08], [0.2, 0.09, 0.1], [0.24, 0.12, 0.13], [0.3, 0.1, 0.11], [0.3, 0.0, 0.0]], Models.fin(Color("#a3775c")), 0.3)
	# On the roof: the light bar's foot, a mast with a radar, the searchlight.
	b.block(Transform3D.IDENTITY, Vector3(0, 3.1, 0.2), Vector3(1.5, 0.16, 0.36), Models.fin(Color("#1b1d22")))
	b.tube(Vector3(0, 3.0, 0.85), Vector3(0, 4.3, 0.95), 0.045, rail, 5)
	b.block(Transform3D(Basis(Vector3.UP, 0.5), Vector3(0, 3.95, 0.8)), Vector3.ZERO, Vector3(1.1, 0.1, 0.14), white)
	b.block(Transform3D.IDENTITY, Vector3(0, 4.33, 0.95), Vector3(0.09, 0.1, 0.09), Models.fin(Color.WHITE, Models.LIT_SIGN))
	b.block(Transform3D.IDENTITY, LAMP + Vector3(0.0, -0.3, 0), Vector3(0.1, 0.3, 0.1), Models.fin(Color("#1b1d22")))
	b.turned(Transform3D(Basis(Vector3.BACK, PI * 0.5), LAMP), [[-0.24, 0.0, 0.0], [-0.2, 0.14, 0.14], [0.1, 0.23, 0.23], [0.1, 0.0, 0.0]], 10, Models.fin(Color("#23262c")))
	# Rails round the bow and the deck, two rings of cork, a flag.
	for s: float in [-1.0, 1.0]:
		b.pipe([Vector3(0, 2.25, -5.0), Vector3(s * 0.6, 2.15, -4.3), Vector3(s * 1.08, 2.0, -3.2), Vector3(s * 1.36, 1.9, -1.9)], 0.028, rail)
		for q: Vector3 in [Vector3(s * 0.6, 2.15, -4.3), Vector3(s * 1.08, 2.0, -3.2), Vector3(s * 1.36, 1.9, -1.9)]:
			b.tube(q, q - Vector3(0, 0.75, 0), 0.022, rail)
		if s > 0.0:  # the side to the bank is open: the crew must be seen
			b.pipe([Vector3(1.4, 1.62, 1.1), Vector3(1.4, 1.62, 4.1)], 0.028, rail)
			for z: float in [1.1, 2.6, 4.1]:
				b.tube(Vector3(1.4, 1.62, z), Vector3(1.4, 1.02, z), 0.022, rail)
	for i in 10:
		var a := TAU * i / 10.0
		b.block(Transform3D(Basis(Vector3.RIGHT, -a), Vector3(-1.1, 1.62 + 0.24 * sin(a), 0.3 + 0.24 * cos(a))), Vector3.ZERO, Vector3(0.08, 0.1, 0.17), Models.fin(Color("#e2632a") if i % 5 else Color("#f0f0ec")))
	b.tube(Vector3(0.9, 1.05, 4.1), Vector3(0.9, 2.5, 4.3), 0.02, rail)
	for i in 2:
		b.block(Transform3D.IDENTITY, Vector3(0.9, 2.42 - 0.17 * i, 4.6), Vector3(0.012, 0.17, 0.55), Models.fin(Color("#f0f0ec") if i == 0 else Color("#c8262b")))
	return b.s


## The way an officer faces: from where the boat stops, at the middle of the crowd.
func _watch(i: int, at := Vector3.ZERO, l := PackedFloat32Array()) -> float:
	if l.size() > 11:  # in their own shot: straight into the lens
		return atan2(at.x - l[1], at.z - l[3])
	var w: Array = spec["boat"]
	return atan2(float(w[1]), float(w[2]) - 18.0) + 0.1 * (0.5 - i)


## The boat comes in from the side in the bar before the break, stands off the bank with its side to the crowd, and stays.
func _pose_boat(beats: float) -> void:
	if _boat == null:
		return
	var w: Array = spec["boat"]  # x it comes from, x it stops at, z; the bow points where it goes
	var at := float(spec.get("break", 4))
	var bar := beats / 4.0
	var u := clampf((bar - at + 1.6) / 1.7, 0.0, 1.0)
	u = 1.0 - (1.0 - u) * (1.0 - u)
	var y := RIVER - position.y + 0.02 * sin(_t * 1.7)
	_boat.visible = bar > at - 1.6
	var l := _lens(bar)
	var off := Vector3(l[10], 0, l[11]) if l.size() > 11 else Vector3.ZERO  # a close shot may take the boat to where the bridge stands behind it
	_boat.transform = Transform3D(Basis(Vector3.UP, atan2(float(w[0]) - float(w[1]), 0.0)) * Basis(Vector3.BACK, 0.012 * sin(_t * 1.3)), Vector3(lerpf(w[0], w[1], u), y, w[2]) + off)
	_blue.position = _boat.position + Vector3(0, 0, -4.5) + Vector3.UP * (2.2 - _boat.position.y)
	_river.set_shader_parameter(&"boat", Vector2(_boat.position.x, _boat.position.z))
	var lit := bar >= at  # it comes in dark; the lamps snap on with the beat the music stops at
	var blue := int(beats * 2.0) % 2
	for i in 2:
		_beacon[i].visible = lit and blue == i
	if not _boat.visible:
		return
	var n := maxi(int(floor((beats - at * 4.0) * PER_BEAT + 0.001)), 0)
	if n >= COP_TAKE:
		n = COP_TAKE - STEPS + (n - COP_TAKE) % STEPS
	for i in DECK.size():
		var o := _boat.transform * DECK[i]
		var facing := Basis(Vector3.UP, _watch(i, o, l))
		_grips[i].global_basis = global_basis * facing  # the rail his hand rests on
		_pose_kit(Kit.POLICE, COP_ROW + i, n, 0, Transform3D(facing, o), (1 << LOOK_CARGO) if i == 0 else 0, Color("#16264c"))


# --- the clock ----------------------------------------------------------------------------------

func pose(t: float) -> void:
	_t = t
	var beats := t / beat + 0.001
	for row: Array in _kits.values():
		for mm: MultiMesh in row:
			mm.visible_instance_count = 0
	_pose_boat(beats)
	_pose_lamps(beats)
	_pose_people(beats)
	_pose_clods(beats)
	var push := 0.0 if _in_break(beats) else _hit(beats, 2.0) * 0.12
	var cones: Array[Transform3D] = get_meta("cones")
	for i in cones.size():
		_cones.set_instance_transform(i, cones[i].translated_local(Vector3(0, 0, push)))


## The city beyond the loaded streets is plain dark shapes: seen through a lens at night they get lit rooms.
func _light_far() -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;
varying vec3 at;
varying vec3 wall;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wall = COLOR.rgb;
}
void fragment() {
	vec3 n = normalize(cross(dFdx(at), dFdy(at)));  // the far shapes carry no normals
	vec2 g = vec2((abs(n.x) > abs(n.z) ? at.z : at.x) / 3.4, at.y / 3.8);
	vec2 f = abs(fract(g) - 0.5);
	float on = step(0.72, hash(floor(g) + 9.1)) * step(f.x, 0.36) * step(f.y, 0.3);
	ALBEDO = wall * vec3(0.05, 0.055, 0.09) + vec3(1.0, 0.76, 0.46) * mix(0.25, 0.5, hash(floor(g) * 0.37)) * on
			* step(abs(n.y), 0.4) * step(8.0, at.y);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var n := 0
	for g: Node in _map.find_children("p_*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).material_override = mat
		n += 1
	print("rave: far shapes lit: ", n)
	# The street lamps' halos are made for the view from above: in a lens they are moons over the bridge.
	for h: Node in _map.find_children("LampHalos", "Node3D", true, false):
		for g in h.get_children():
			var halo := (g as GeometryInstance3D).material_override as ShaderMaterial
			if halo != null:
				halo.set_shader_parameter(&"strength", HALO)
	_build_glow()
	_clear_ground()
	# The far sectors the picture lives from (the Palace's) stand in full.
	for key: String in spec.get("far", []):
		var full := load("res://map/sectors/%s.scn" % key) as PackedScene
		if full == null:
			push_warning("rave: no sector " + key)
			continue
		_map.add_child(full.instantiate())
		for g: Node in _map.find_children(key.replace("s_", "p_"), "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visible = false


## The city's drawn paths and kerbs are pulled towards the camera and shine through the sand from far off: inside the
## rig's own ground, which covers all of it, the city's is left out.
func _clear_ground() -> void:
	var made := {}
	for n: Node in _map.find_children("*", "MeshInstance3D", true, false):
		var g := n as MeshInstance3D
		var old := g.material_override as ShaderMaterial
		if old == null and g.mesh != null and g.mesh.get_surface_count() > 0:
			old = g.mesh.surface_get_material(0) as ShaderMaterial
		if old == null or old.shader == null or not old.shader.resource_path.ends_with("/ground.gdshader"):
			continue
		if not (g.global_transform * g.get_aabb()).grow(5.0).intersects(AABB(global_position - Vector3(90, 40, 90), Vector3(180, 80, 180))):
			continue
		if not made.has(old):
			var sh := Shader.new()
			sh.code = old.shader.code.replace("void fragment() {", "uniform mat4 stage;\nvoid fragment() {\n\tvec2 rig = (stage * INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;\n\tif (rig.x > -43.0 && rig.x < 57.5 && rig.y > -20.5 && rig.y < 79.5) discard;")
			var mat := old.duplicate() as ShaderMaterial
			mat.shader = sh
			mat.set_shader_parameter(&"stage", Projection(global_transform.affine_inverse()))
			made[old] = mat
		g.material_override = made[old]
	print("rave: ground left out under the rig: ", made.size())


## The city's own light on the low clouds behind the towers: no stars, but not a black hole either.
func _build_glow() -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;  // solid: post.gdshader paints its sky wherever nothing has depth
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	float h = 1.0 - UV.y;
	vec2 p = vec2(UV.x * 26.0, h * 17.0);
	float n = 0.55 * noise(p) + 0.3 * noise(p * 2.1 + 7.0) + 0.15 * noise(p * 4.3 + 3.0);
	float cloud = smoothstep(0.42, 0.74, n);
	float low = exp(-h * 5.5);
	float town = 0.55 + 0.45 * exp(-pow((UV.x - 0.5) * 7.0, 2.0));
	ALBEDO = vec3(0.0035, 0.005, 0.016) + (vec3(0.20, 0.115, 0.085) * low * (0.75 + 0.5 * cloud) + vec3(0.045, 0.034, 0.05) * cloud * exp(-h * 1.6)) * town * smoothstep(1.0, 0.75, h);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var quad := QuadMesh.new()
	quad.size = Vector2(7000, 1500)
	var g := MeshInstance3D.new()
	g.mesh = quad
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_map.add_child(g)
	var out := (transform.basis * (Basis(Vector3.UP, deg_to_rad(_lenses[0][4])) * Vector3.FORWARD)).normalized()
	g.look_at_from_position(global_position + out * 3600.0 + Vector3.UP * 730.0, global_position + Vector3.UP * 730.0, Vector3.UP)


func _lens(bar: float) -> PackedFloat32Array:
	var l := _lenses[0]
	for q in _lenses:
		if bar >= q[0]:
			l = q
	return l


func _process(_dt: float) -> void:
	if not _far:
		_far = true
		_light_far()
	# No sky full of stars: Warsaw has none (F, 2026-12-23).
	if _sky == null:
		for n: Node in get_viewport().find_children("*", "MeshInstance3D", true, false):
			var m := (n as MeshInstance3D).material_override as ShaderMaterial
			if m != null and m.shader != null and m.shader.resource_path.ends_with("/post.gdshader"):
				_sky = m
				break
	if _sky != null:
		_sky.set_shader_parameter(&"stars", 0.0)
	var cam := get_viewport().get_camera_3d()
	if cam == null or _lenses.is_empty():
		return
	var bar := _t / (beat * 4.0) + 0.001
	var l := _lenses[0]
	var until := float(spec.get("bars", 8))
	for i in _lenses.size():
		if bar >= _lenses[i][0]:
			l = _lenses[i]
			until = _lenses[i + 1][0] if i + 1 < _lenses.size() else float(spec.get("bars", 8))
	_pier.visible = false
	_fence.visible = absf(l[4]) > 90.0 and not (l.size() > 8 and l[8] > 0.0)  # a ninth number: the river stands open
	var u := clampf((bar - l[0]) / maxf(until - l[0], 0.01), 0.0, 1.0)
	var yaw := deg_to_rad(l[4])
	var look := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(l[5]))
	var o := Vector3(l[1], l[2], l[3]) - Basis(Vector3.UP, yaw).z * (l[7] if l.size() > 7 else 0.0) * u
	if l[2] < 8.0:  # down among the people somebody holds the camera
		var into := bar - float(spec.get("break", 1e6))
		var calm := smoothstep(-0.1, 0.0, into) * (1.0 - smoothstep(1.0, 1.75, into))
		var still := 1.0 - 0.65 * calm
		var hit := (1.0 - calm) * _hit(bar * 4.0, 3.0)
		o += Vector3(sin(_t * 2.3) + 0.5 * sin(_t * 5.1), sin(_t * 3.1 + 1.0) + 0.4 * sin(_t * 6.3) - 0.8 * hit, 0.0) * 0.035 * still
		look = look * Basis(Vector3.BACK, 0.012 * sin(_t * 1.9) * still) * Basis(Vector3.RIGHT, (0.006 * sin(_t * 2.7) + 0.009 * hit) * still)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = l[6]
	cam.near = 0.3
	cam.far = 4000.0
	cam.global_transform = transform * Transform3D(look, o)


## The heights of the floor round the booth, for choosing the spot (AW_LENS_MAP=1).
func survey() -> void:
	for z in range(-4, 72, 6):
		var row := "z %3d:" % z
		for x in range(-36, 37, 6):
			row += " %6.2f" % (_ground(x, z) + position.y)
		print(row)


# --- the trams on the bridge --------------------------------------------------------------------

## The newest tram for a night picture, three cars from the front: open windows with a lit saloon behind them (seats,
## yellow poles, people on their way home), doors of glass, a black mask in a yellow frame with the line in lamps over it.
static func tram_meshes(line: String) -> Array:
	return [_tram_car(0, line), _tram_car(1, line), _tram_car(2, line)]


static func _tram_car(part: int, line: String) -> ArrayMesh:
	var b := Body.new()
	var s := b.s
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(line) + part
	var cab := part != 1
	var yellow := Models.fin(Color("#f0b916"))
	var red := Models.fin(Color("#c4202a"))
	var dark := Models.fin(Color("#101114"))
	var frame := Models.fin(Color("#17181c"))
	var pole := Models.fin(Color("#d69a10"), Models.LIT_SIGN)
	var lit := func(c: String) -> Array: return Models.fin(Color(c), Models.LIT_SIGN)
	var W := 1.2
	var hl := 5.25
	var n := 8
	var rf := 1.05 if cab else 0.12
	var ol := OldTram._outline(W, hl, rf, 0.12, n)
	var top := ol.duplicate()
	if cab:
		for i in range(1, n + 2):
			top[i].y += 0.45
	# The roof: a yellow line, then red shoulders, and the machines on it behind a red screen.
	OldTram._band(s, top, top, 2.92, 3.04, yellow)
	var r1 := OldTram._inset(top, 0.1)
	var r2 := OldTram._inset(top, 0.34)
	OldTram._band(s, top, r1, 3.04, 3.26, red)
	OldTram._band(s, r1, r2, 3.26, 3.38, red)
	OldTram._cap(s, r2, 3.38, Models.fin(Color("#8f1a22")))
	for q: Array in [[-1.6, 2.2], [1.5, 2.6]]:
		b.prism(Transform3D(Basis.IDENTITY, Vector3(0, 3.36, q[0])), [[0.0, 0.8, q[1] * 0.5], [0.24, 0.74, q[1] * 0.5 - 0.08], [0.24, 0.0, 0.0]], Models.fin(Color("#a9a9a6")), 0.12)
		for i in 3:
			b.block(Transform3D.IDENTITY, Vector3(0, 3.61, float(q[0]) + (i - 1) * 0.5), Vector3(1.1, 0.03, 0.2), dark)
	# Along the side: [middle, half its width, is it a door].
	var z0 := -hl + rf + (0.55 if cab else 0.1)
	var z1 := hl - 0.25
	var doors: Array = [-2.05, 2.25] if cab else [-2.9, 2.9]
	var holes: Array = []
	var from := z0
	for dz: float in doors + [1e6]:
		var to := minf(dz - 0.72, z1)
		var k := maxi(1, roundi((to - from) / 1.3))
		for i in k:
			if to - from > 0.4:
				holes.append([from + (i + 0.5) * (to - from) / k, (to - from) / k * 0.5, false])
		if dz < 1e5:
			holes.append([dz, 0.72, true])
		from = dz + 0.72
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * W
		for h: Array in holes:
			var a: float = h[0] - h[1]
			var e: float = h[0] + h[1]
			if h[2]:  # a door: two leaves of glass down to the step, a lamp over it
				b.block(Transform3D.IDENTITY, Vector3(x, 0.38, h[0]), Vector3(0.05, 0.14, e - a), dark)
				for z: float in [a + 0.03, h[0], e - 0.03]:
					b.block(Transform3D.IDENTITY, Vector3(x, 1.65, z), Vector3(0.05, 2.45, 0.05 if z == h[0] else 0.07), frame)
				b.block(Transform3D.IDENTITY, Vector3(x, 2.8, h[0]), Vector3(0.05, 0.22, e - a), frame)
				b.block(Transform3D.IDENTITY, Vector3(x + sgn * 0.02, 2.8, h[0]), Vector3(0.04, 0.04, 0.5), lit.call("#7dff9a"))
				for l: float in [-0.12, 0.12]:
					b.block(Transform3D.IDENTITY, Vector3(x - sgn * 0.03, 1.35, float(h[0]) + l), Vector3(0.03, 1.1, 0.035), pole)
			else:
				s.side_rect(x, sgn, 0.4, 1.02, a, e, yellow)
				s.side_rect(x + sgn * 0.004, sgn, 0.52, 0.56, a, e, dark)
				s.side_rect(x, sgn, 1.02, 1.12, a, e, frame)
				s.side_rect(x, sgn, 2.72, 2.92, a, e, frame)
				for z: float in [a, e]:
					b.block(Transform3D.IDENTITY, Vector3(x, 1.9, z), Vector3(0.05, 1.7, 0.09), frame)
				if e - a > 0.9:
					b.block(Transform3D.IDENTITY, Vector3(x, 2.42, h[0]), Vector3(0.03, 0.035, e - a), frame)  # the vent
				s.side_rect(x - sgn * 0.05, -sgn, 0.45, 1.1, a, e, lit.call("#6b6557"))  # the wall inside
			# The far window from inside: the saloon in dark glass.
			s.side_rect(x - sgn * 0.03, -sgn, 1.1 if not h[2] else 0.5, 2.74, a + 0.05, e - 0.05, lit.call("#3f352a"))
		s.side_rect(x, sgn, 0.4, 2.92, z1, hl - 0.1, yellow)
		s.side_rect(x, sgn, 0.24, 0.4, z0 - 0.3, hl - 0.1, dark)
	# The saloon: floor, a ceiling with two lines of lamps, seats, poles, people.
	s.quad(Vector3(-W, 0.44, z0), Vector3(W, 0.44, z0), Vector3(W, 0.44, hl), Vector3(-W, 0.44, hl), lit.call("#4a463f"), Vector3.UP)
	s.quad(Vector3(-W, 2.86, z0), Vector3(W, 2.86, z0), Vector3(W, 2.86, hl), Vector3(-W, 2.86, hl), lit.call("#8d8368"), Vector3.DOWN)
	for x: float in [-0.55, 0.55]:
		b.block(Transform3D.IDENTITY, Vector3(x, 2.83, (z0 + z1) * 0.5), Vector3(0.16, 0.04, z1 - z0 - 0.3), lit.call("#fff1cf"))
	b.block(Transform3D.IDENTITY, Vector3(0, 1.65, z0), Vector3(2.3, 2.45, 0.05), lit.call("#5d574a"))  # the driver's wall, or the joint
	b.block(Transform3D.IDENTITY, Vector3(0, 2.4, z0 + 0.05), Vector3(0.6, 0.3, 0.05), lit.call("#7fb7ff"))
	var coats := ["#2f4a63", "#54323a", "#3d4a33", "#6a5a44", "#2a2a30", "#5c5a62", "#7a3a22", "#33305a"]
	for h: Array in holes:
		var z: float = h[0]
		for sgn: float in [-1.0, 1.0]:
			if not h[2] and float(h[1]) > 0.4:
				b.block(Transform3D.IDENTITY, Vector3(sgn * 0.82, 0.92, z), Vector3(0.5, 0.1, 0.46), lit.call("#8f1f25"))
				b.block(Transform3D.IDENTITY, Vector3(sgn * 0.82, 1.25, z + 0.24), Vector3(0.5, 0.66, 0.08), lit.call("#a4262c"))
				b.block(Transform3D.IDENTITY, Vector3(sgn * 0.82, 1.6, z + 0.24), Vector3(0.52, 0.06, 0.1), pole)
			b.block(Transform3D.IDENTITY, Vector3(sgn * 0.45, 1.65, z + float(h[1]) - 0.1), Vector3(0.05, 2.4, 0.05), pole)
			if rng.randf() < (0.62 if not h[2] else 0.45):
				var stand: float = 0.44 if h[2] else 0.36
				var at := Transform3D(Basis(Vector3.UP, rng.randf_range(-0.7, 0.7)), Vector3(sgn * (0.8 if not h[2] else 0.35), stand + rng.randf_range(-0.03, 0.04), z))
				var coat: Array = lit.call(coats[rng.randi() % coats.size()])
				if h[2]:
					b.block(at, Vector3(0, 0.42, 0), Vector3(0.3, 0.84, 0.22), lit.call("#1d1e24"))
				b.prism(at, [[0.62, 0.17, 0.12], [1.2, 0.22, 0.13], [1.34, 0.08, 0.08]], coat, 0.3)
				b.prism(at, [[1.36, 0.07, 0.08], [1.5, 0.095, 0.11], [1.62, 0.07, 0.08], [1.62, 0.0, 0.0]], lit.call("#a87a5e" if rng.randf() < 0.8 else "#6d4a38"), 0.3)
				b.prism(at, [[1.53, 0.0, 0.0], [1.53, 0.1, 0.115], [1.66, 0.075, 0.085], [1.66, 0.0, 0.0]], lit.call(["#2a1c14", "#7c6238", "#15151a", "#5a5a60"][rng.randi() % 4]), 0.3)
				if rng.randf() < 0.35:  # a phone lights a face
					b.block(at, Vector3(0.05, 1.12, -0.26), Vector3(0.08, 0.14, 0.02), lit.call("#d6e6ff"))
	if cab:
		_tram_face(b, ol, top, n, part == 2, line, z0)
	else:
		# One arm to the wire.
		b.block(Transform3D.IDENTITY, Vector3(0, 3.66, 0.0), Vector3(1.2, 0.1, 1.0), dark)
		b.tube(Vector3(0, 3.7, 0.5), Vector3(0, 4.35, -0.75), 0.05, dark, 5)
		b.tube(Vector3(0, 4.35, -0.75), Vector3(0, 5.0, 0.2), 0.035, dark, 5)
		for z: float in [0.08, 0.32]:
			b.block(Transform3D.IDENTITY, Vector3(0, 5.02, z), Vector3(1.5, 0.04, 0.05), dark)
	# The joint to the next car, the bogie with its wheels.
	for i in 4:
		b.block(Transform3D.IDENTITY, Vector3(0, 1.72, hl - 0.04 + 0.11 * i), Vector3(2.18 - 0.12 * (i % 2), 2.7, 0.09), Models.fin(Color("#1c1d21")))
	for z: float in ([-1.0] if cab else [0.0]):
		b.block(Transform3D.IDENTITY, Vector3(0, 0.26, z), Vector3(2.0, 0.3, 2.3), dark)
		for x: float in [-0.95, 0.95]:
			for w: float in [-0.75, 0.75]:
				RiderModels._drum(b, Vector3(x, 0.3, z + w), 0.3, 0.08, Models.fin(Color("#3a3c42")))
	return s.mesh()


static func _tram_face(b: Body, ol: PackedVector2Array, top: PackedVector2Array, n: int, rear: bool, line: String, z0: float) -> void:
	var s := b.s
	var yellow := Models.fin(Color("#f0b916"))
	var mask := Models.fin(Color("#0d0e11"))
	var half := n * 0.5
	var bare := PackedVector2Array(ol)
	for k in n:
		var a := bare[1 + k]
		var e := bare[2 + k]
		var ta := top[1 + k]
		var te := top[2 + k]
		var d := (k + 0.5 - half) / half
		var outer := k == 0 or k == n - 1
		TramFleet._lift_pane(s, a, e, 0.3, 1.02, yellow, 0.0, 0.0)
		TramFleet._lift_pane(s, a, e, 0.2, 0.34, mask, 0.0, 0.01)
		TramFleet._rake_pane(s, a, e, ta, te, 1.0, 2.96, yellow, 0.0, 0.0)
		if not outer:
			TramFleet._rake_pane(s, a, e, ta, te, 1.0 + 0.14 * d * d, 2.88 - 0.12 * d * d, mask, 0.0, 0.02)
			# Through the windscreen: the driver's dim light, and the driver.
			TramFleet._rake_pane(s, a, e, ta, te, 1.32, 2.42, Models.fin(Color("#2b2d30") if absf(d) > 0.4 else Color("#37332b"), Models.LIT_SIGN), 0.0, 0.03)
		if k in [3, 4]:
			TramFleet._rake_pane(s, a, e, ta, te, 1.32, 1.86, Models.fin(Color("#15171c")), 0.22 if k == 3 else 0.5, 0.04)
		# The dark smile under the mask, the lamps as slanted eyes at its ends.
		var y := 0.52 + 0.16 * d * d
		TramFleet._lift_pane(s, a, e, y, y + 0.1, mask, 0.0, 0.02)
		if k == 1 or k == n - 2:
			var lamp := Models.fin(Models.TAIL, Models.TAIL_LAMP) if rear else Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP)
			TramFleet._lift_pane(s, a, e, 0.74, 0.96, mask, 0.0, 0.02)
			TramFleet._lift_pane(s, a, e, 0.79, 0.91, lamp, 0.12, 0.035)
	_letters(b, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.2), Vector3(0, 2.78, -5.25 + 0.3)), line, 1.45, Color("#ffb43a"), 0.0, Models.LIT_SIGN)
	for sgn: float in [-1.0, 1.0]:
		var x := sgn * 1.2
		s.side_rect(x, sgn, 0.3, 1.02, -4.2, z0, yellow)
		s.side_rect(x, sgn, 1.02, 2.92, -4.2, z0, mask)
		_letters(b, Transform3D(Basis(Vector3.UP, sgn * PI * 0.5), Vector3(x + sgn * 0.02, 2.66, (z0 - 4.2) * 0.5)), line.get_slice(" ", 0), 0.36, Color("#ffb43a"), 0.0, Models.LIT_SIGN)
		b.tube(Vector3(x, 2.75, -4.3), Vector3(sgn * 1.42, 2.7, -4.45), 0.025, mask)
		b.block(Transform3D.IDENTITY, Vector3(sgn * 1.42, 2.5, -4.45), Vector3(0.08, 0.36, 0.14), mask)
