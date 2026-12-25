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

const NAME := "MOST WANTED"  # "most" is a bridge

const BLACK := Color("#17171a")
const CABINET := Color("#1c1c20")
const CONE := Color("#3b3b42")
const STEEL := Color("#6d7178")
const RED := Color("#ff2417")
const WHITE := Color("#fff4e6")
const GREEN := Color("#29ff6a")

## A move takes two beats and is baked in this many steps: at 150 BPM one step is one picture of a 30 fps film.
const SKIN := Color("#b0866b")  # pale and tired, not tanned
const STEPS := 48  # twelve pictures a beat
const BEATS := 4.0
enum Move { MARCH, STOMP, PUMP, SLICE, SWING, KICK, FIST, HEAD, NOD, UP, FAN, PHONE, STILL, DJ, CARRY, SIT, REST, POINT }
const MOVES := 18
## What a dancer wears, a bit each (the figure's own meaning for actor.gdshader's looks).
const LOOK_SLING := 0
const LOOK_CARGO := 1
const LOOK_BRAID := 2
const LOOK_SHADES := 3
const LOOK_SHORTS := 4
const LOOK_CAP := 5
const LOOK_BUNS := 6
const LOOK_FAIR := 7
const LOOK_BARE := 8  # bare arms
const LOOK_CROP := 9
## Bare tubes at the loudspeakers: [x, metres long, tilt].
const TUBES := [[-7.0, 2.6, 0.12], [-4.9, 1.9, -0.1], [-2.15, 2.4, 0.05], [2.2, 2.4, -0.06], [4.85, 2.7, 0.14], [6.95, 1.9, -0.16]]
const HAZE_TUBES := 12
const HAZE_FIRE := 18
const HAZE_LOW := 24
const HAZE_JET := 38
const HAZES := 48
const CLODS := 56
## How the crowd shares the moves out, before and after the drop.
const SHARE: Array[int] = [Move.MARCH, Move.STOMP, Move.SWING, Move.MARCH, Move.SLICE, Move.PUMP, Move.STOMP, Move.KICK, Move.MARCH, Move.HEAD, Move.SWING, Move.FIST, Move.NOD, Move.STOMP, Move.PUMP, Move.SLICE]

## A figure made for one shot (dancer()'s third argument): the river police, and the pair that dances close to the lens.
enum Kit { NONE, POLICE, GIRL, BOY }
const COP_MOVES: Array[int] = [Move.STILL, Move.NOD, Move.MARCH, Move.PUMP]
## Where the two officers stand on the boat's deck.
const DECK: Array[Vector3] = [Vector3(-0.3, 1.02, 1.95), Vector3(-0.3, 1.02, 3.25)]
## The river's level under this bridge.
const RIVER := -23.0
const LAMP := Vector3(-0.75, 3.35, -0.9)  # the searchlight on the boat's roof

const CLOTHS := ["#17171a", "#1c1c20", "#141416", "#232327", "#1a1a1f", "#2b2b30", "#151518", "#38383d"]
## The sheet of sand lies this far over the drawn ground.
const SAND := 0.14
const LASERS := 22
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
var _kits := {}  # Vector2i(kit, move) -> its pictures
var _key: SpotLight3D
var _river: ShaderMaterial
var _search: SpotLight3D
var _blue: OmniLight3D
var _phones: MultiMesh
var _lenses: Array[PackedFloat32Array] = []
var _t := 0.0
var _sign: StandardMaterial3D
var _sky: ShaderMaterial
var _far := false
var _tubes: MultiMesh
var _water: ShaderMaterial
var _fence: MeshInstance3D
var _pier: MeshInstance3D  ## the dark pier over the inlet, only for lenses that look away from the stage
var _clods: MultiMesh
var _fire: OmniLight3D
var _drum := Vector3(-9.6, 0.0, 15.0)
## Crates round the drum: x, the way they face, z.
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
		for col in 3:
			var x := side * (2.9 + col * 1.32)
			var g := _ground(x, 0.6)
			var tall := 4 if col < 2 else 3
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
	# The name, over the lamps' bar: lit letters, one tube a pixel.
	var wide := PixelFont.width(NAME)
	var px := 9.6 / wide
	var sign := Body.new()
	PixelFont.each_pixel(NAME, 0, func(x: int, row: int) -> void:
		if (x * 7 + row * 13) % 23 == 0:
			return  # dead pixels
		sign.block(Transform3D.IDENTITY, Vector3((x - wide * 0.5 + 0.5) * px, g0 + 7.8 - row * px * 1.2, 1.2), Vector3(px * 0.9, px * 1.08, 0.1), Models.fin(Color.WHITE)))
	b = Body.new()
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 7.8 - 3.0 * px * 1.2, 1.1), Vector3(wide * px + 0.7, px * 9.6, 0.08), Models.fin(Color("#08080a")))
	_add(b.s)
	_sign = StandardMaterial3D.new()
	_sign.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add(sign.s).material_override = _sign
	_drum.y = _ground(_drum.x, _drum.z) + SAND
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
			var f := Models.fin(Color("#3b3024").lerp(Color("#574935"), tone).lerp(Color("#3c5232"), 0.75 * smoothstep(0.6, 1.05, edge)))
			s.tri(p[0], p[1], p[2], f, Vector3.UP)
			s.tri(p[0], p[2], p[3], f, Vector3.UP)
	# The drawn roads are pulled towards the camera (ground.gdshader): so is the sand that covers one.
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
	view.z += min(1.0, -view.z * 0.25);
	vec4 near = PROJECTION_MATRIX * view;  // its depth only: a lens would move the sheet itself
	POSITION.z = near.z / near.w * POSITION.w;
}
void fragment() {
	// Trodden mud: lumps and boot prints, wet where it lies low.
	float h = mud(at.xz);
	vec2 e = vec2(0.03, 0.0);
	vec2 g = vec2(mud(at.xz + e.xy) - h, mud(at.xz + e.yx) - h) / e.x;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(-g.x, 6.0, -g.y)), 0.0)).xyz);
	float wet = smoothstep(0.44, 0.2, h);
	ALBEDO = pow(COLOR.rgb, vec3(2.2)) * mix(0.2, 1.3, smoothstep(0.12, 0.72, h));
	ROUGHNESS = mix(0.95, 0.45, wet);
	SPECULAR = mix(0.1, 0.35, wet);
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
varying vec3 at;
void vertex() {
	at = VERTEX;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	view.z += min(mix(0.6, 2.4, smoothstep(5.0, 9.0, length(VERTEX.xz - vec2(6.0, 46.5)))), -view.z * 0.2);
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
	ALBEDO = vec3(0.0016, 0.0032, 0.006) * (1.0 + tide) + crest * gusts * gusts * (vec3(0.004, 0.008, 0.014) + glow * bank * smoothstep(20.0, 4.0, abs(p.x)) * 0.45 + blue * 0.6 * smoothstep(18.0, 3.0, length(p - vec2(6.0, 46.5))));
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
		o.position = Vector3(-7.0 if i % 2 == 0 else 7.0, roof * 0.62, 7.0 + 14.0 * (i / 2))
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
	var level := 0.0 if broken else 0.16 + 0.84 * kick
	for i in BEAMS:
		var from := _lamp_at(i)
		var k := i / float(BEAMS - 1) * 2.0 - 1.0
		var swing := sin(beats * PI / 4.0 + k * (1.4 if dropped else 0.6))
		var to := Vector3(from.x + k * 6.0 + swing * 9.0, (3.0 if i % 2 == 0 else -0.6) + 1.5 * cos(beats * PI / 8.0 + i), 26.0)
		if dropped and int(beats) % 2 == i % 2:
			to.y += 7.0
		_shafts.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(3.0, 30.0, 3.0)), from))
		_shafts.set_instance_color(i, Color(main, 0.5 * level))
		if i % 2 == 0:
			var s := _spots[i / 2]
			s.position = from
			s.basis = _dir(from, to) * Basis(Vector3.RIGHT, PI / 2.0)
			s.light_color = main
			s.light_energy = 11.0 * level * dim
	# Lasers: a flat fan over the heads from both ends of the bar, still before the break, sweeping after it.
	for i in LASERS:
		var half := LASERS / 2
		var side := -1.0 if i < half else 1.0
		var k := (i % half) / float(half - 1) * 2.0 - 1.0
		var from := Vector3(side * 6.2, 4.6, 1.5)
		var lift := 0.045 + (0.04 * sin(beats * PI / 2.0 + side) if dropped else 0.03 * sin(beats * PI / 4.0))
		var ang := k * (0.62 + (0.2 * sin(beats * PI / 4.0) if dropped else 0.0)) - side * 0.3
		var to := from + Vector3(sin(ang), lift + 0.05 * absf(k), cos(ang)) * 60.0
		_rays.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(0.028, 60.0, 0.028)), from))
		var on := not broken and (dropped or int(bar) != 2)
		if dropped and int(beats * 2.0) % 4 == 3:
			on = i % 2 == 0
		_rays.set_instance_color(i, Color(GREEN, 0.9 if on else 0.0))
	for i in _washes.size():
		var w := _washes[i]
		w.light_color = main if i < 2 or not dropped else RED
		w.light_energy = 0.0 if broken else (0.7 + 4.6 * (kick if i < 2 else _hit(beats + 0.5)))
	_front.light_color = RED.lerp(WHITE, 0.25)
	for w in _washes:
		w.light_energy *= dim
	_front.light_energy = 0.25 if broken else (2.0 + 2.5 * kick) * dim
	# The strobe: the drop's first bar, and the last beat of every fourth bar.
	var flash := (dropped and into < 3.0) or (not broken and int(beats) % 16 == 15)
	var white := 1.0 if flash and fposmod(beats, 1.0) < 0.34 else 0.0  # 2.5 a second: under three is safe for everyone's eyes
	if dropped and into >= 1.25:
		white *= 0.4  # one full flash on the drop
	_strobe.light_energy = 7.0 * white
	_key.light_energy = 0.0
	if l.size() > 9 and l[9] > 0.0:
		_key.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(l[4])) * Basis(Vector3.RIGHT, deg_to_rad(l[5]) - 0.12), Vector3(l[1] + 0.8, l[2] + 1.0, l[3]))
		_key.light_energy = 1.6 * l[9] * (0.6 if broken else 0.1 + 0.9 * _hit(beats, 1.4))
		# The officers stand in white light until the drop: then the rave's red reaches them.
		_key.light_color = Color("#ff5a45") if dropped and l[8] > 0.0 else Color("#ffc79a")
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
		_search.light_energy = 60.0 if broken else 5.0
		_blue.light_energy = 5.0 if int(beats * 2.0) % 2 == 0 else 0.0
		var long := lamp.distance_to(to) * 1.25
		_shafts.set_instance_transform(BEAMS, Transform3D(basis_to * Basis.from_scale(Vector3(long * 0.045, long, long * 0.045)), lamp))
		var close := clampf(Vector3(l[1], l[2], l[3]).distance_to(lamp) / 60.0 - 0.15, 0.03, 1.0)
		_shafts.set_instance_color(BEAMS, Color(Color("#dfeaff"), (2.4 if broken else 1.1) * lerpf(0.12, 1.0, close)))
	# The boat's own lights in the damp air: the lamp, the blue flash, and the flash on the water.
	var near := clampf(Vector3(l[1], l[2], l[3]).distance_to(lamp) / 60.0 - 0.15, 0.03, 1.0)  # beside it the glow is only a small one
	var blue := int(beats * 2.0) % 2 == 0  # 2.5 flashes a second
	for i in 3:
		var size: Vector3 = [Vector3(9.0, 9.0, 1.0), Vector3(17.0, 12.0, 1.0), Vector3(7.0, 17.0, 1.0)][i]
		_haze.set_instance_transform(9 + i, Transform3D(Basis.from_scale(size * lerpf(0.25, 1.0, near)), lamp + Vector3(0, [0.0, 0.6, -6.5][i], 0)))
		var c: Color = [Color("#eaf2ff"), Color("#2f63ff"), Color("#2f63ff")][i]
		var a: float = [2.2 if broken else 0.5, 1.7 if blue else 0.15, 0.7 if blue else 0.05][i]
		_haze.set_instance_color(9 + i, Color(c, a * lerpf(0.3 if i == 0 else 0.6, 1.0, near) if _boat != null and _boat.visible else 0.0))
	_pose_dirt(beats, kick, broken, dropped, into)
	var glow := 0.12 if broken else 0.62 + 0.38 * kick
	_sign.albedo_color = Color(Color("#fff0e0") * glow, 1.0) if white < 0.9 else Color(1, 1, 1)
	for i in 9:
		var z := 3.0 + 3.6 * i
		var c := main.lerp(WHITE, 0.6 * white)
		_haze.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(26.0, 9.0, 1.0)), Vector3(sin(i * 2.1 + beats * 0.05) * 5.0, 3.2 + 0.6 * sin(i * 1.3), z)))
		_haze.set_instance_color(i, Color(c, (0.012 if broken else 0.035 + 0.06 * kick) + 0.10 * white))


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


## What a rave in the mud leaves lying round: pallets, crates, a burning drum, cans, bags, a van that brought it all.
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
		b.turned(Transform3D(Basis.IDENTITY, Vector3(x, top + 0.15, 1.36)), [[0.0, 0.06, 0.06], [0.012, 0.06, 0.06], [0.012, 0.0, 0.0]], 10, Models.fin(Color("#ff5a2a"), Models.LIT_SIGN))
		b.block(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(x, top + 0.19, 1.66)), Vector3.ZERO, Vector3(0.36, 0.02, 0.17), Models.fin(Color("#5fb4ff"), Models.LIT_SIGN))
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
	# The drum with a fire in it, crates to sit on.
	var d := _drum
	b.turned(Transform3D(Basis.IDENTITY, d), [[0.0, 0.29, 0.29], [0.28, 0.29, 0.29], [0.3, 0.31, 0.31], [0.32, 0.29, 0.29], [0.58, 0.29, 0.29], [0.6, 0.31, 0.31], [0.62, 0.29, 0.29], [0.88, 0.29, 0.29], [0.88, 0.24, 0.24], [0.7, 0.24, 0.24]], 12, Models.fin(Color("#5b3a28")))
	b.turned(Transform3D(Basis.IDENTITY, d + Vector3(0, 0.74, 0)), [[0.0, 0.25, 0.25], [0.02, 0.0, 0.0]], 10, Models.fin(Color("#ff8a2c"), Models.LIT_SIGN))
	for i in 7:
		var a := TAU * i / 7.0
		b.block(Transform3D(Basis.IDENTITY, d), Vector3(cos(a) * 0.292, 0.2, sin(a) * 0.292), Vector3(0.07, 0.07, 0.07), Models.fin(Color("#ff7a22"), Models.LIT_SIGN))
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
	b.block(v, Vector3(0, 1.3, 2.02), Vector3(1.6, 1.6, 0.05), Models.fin(Color("#ffb45e"), Models.LIT_SIGN))  # its lit hold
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
	_fire = OmniLight3D.new()
	_fire.omni_range = 9.0
	_fire.light_color = Color("#ff8a3a")
	_fire.position = d + Vector3(0, 1.3, 0)
	add_child(_fire)


## The far pier and the lawns behind the crowd, seen from the stage: a fence with a sheet, sprayed over. Only there.
func _build_fence() -> void:
	var b := Body.new()
	for i in 12:
		var x := -16.5 + 3.0 * i
		b.block(Transform3D.IDENTITY, Vector3(x, _ground(0.0, 39.0) + 4.2, 39.0 + 0.12 * (i % 2)), Vector3(3.02, 8.4, 0.05), Models.fin(Color("#141317") if i % 2 else Color("#19181c")))
	var at := Transform3D(Basis(Vector3.UP, PI), Vector3(0, _ground(0.0, 39.0), 38.9))
	for q: Array in [["DZIK", -8.0, 4.6, 5.2, "#b9b4a8", 0.06], ["148%", 1.6, 5.1, 4.0, "#a3262a", 0.05], ["WWA", 8.6, 4.3, 4.4, "#3f7d74", 0.1], ["PRAGA", -2.2, 3.7, 3.2, "#c7a53a", 0.12], ["ELO", 5.4, 3.3, 1.9, "#b9b4a8", 0.08], ["KTO PYTA", -11.8, 3.2, 3.6, "#8f6fae", 0.1]]:
		_letters(b, at * Transform3D(Basis(Vector3.BACK, 0.05 * sin(float(q[1]))), Vector3(q[1], float(q[2]) + 2.2, 0)), q[0], q[3], Color(String(q[4])), q[5])
		for i in 7:  # the paint ran
			b.block(at, Vector3(float(q[1]) + (i - 3) * float(q[3]) * 0.14, float(q[2]) + 2.2 - float(q[3]) * 0.35 - 0.2, 0.0), Vector3(0.035, 0.3 + 0.35 * absf(sin(i * 2.3 + float(q[1]))), 0.01), Models.fin(Color(String(q[4])).darkened(0.35)))
	_fence = _add(b.s)
	# The far pier over the inlet, behind the police: black with damp and old paint.
	b = Body.new()
	var foot := RIVER - position.y
	b.block(Transform3D.IDENTITY, Vector3(0, foot + 6.0, 57.6), Vector3(44.0, 13.0, 0.1), Models.fin(Color("#07080c")))
	for q: Array in [["PRAGA", 7.4, 3.6, 3.8, "#1c2c33"], ["WWA", 1.2, 3.2, 2.6, "#331a1d"], ["ELO", 13.0, 3.0, 2.4, "#2d2a1b"]]:
		_letters(b, Transform3D(Basis(Vector3.UP, PI), Vector3(q[1], foot + float(q[2]), 57.5)), q[0], q[3], Color(String(q[4])), 0.08)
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


## Black water in the trodden mud: it takes the lamps' light and shines most where one looks along it.
func _build_puddles(rng: RandomNumberGenerator) -> void:
	var s := Models.Shape.new()
	var f := Models.fin(Color.BLACK)
	for i in 34:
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
uniform vec3 glow = vec3(0.0);
varying vec3 at;
void vertex() {
	at = VERTEX;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	view.z += min(1.03, -view.z * 0.27);  // as the mud under it
	vec4 near = PROJECTION_MATRIX * view;
	POSITION.z = near.z / near.w * POSITION.w;
}
void fragment() {
	float along = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float broken = 0.55 + 0.45 * sin(at.x * 5.0 + sin(at.z * 9.0) * 0.8);
	ALBEDO = vec3(0.004, 0.004, 0.005);
	ROUGHNESS = 0.3;
	SPECULAR = 0.5;
	EMISSION = glow * along * broken * smoothstep(44.0, 4.0, at.z);
}"""
	_water = ShaderMaterial.new()
	_water.shader = sh
	_add(s).material_override = _water


## The drum's fire, the tubes, the smoke on the ground and the jets on the drop.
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
	var lick := 0.75 + 0.15 * sin(beats * 4.7) + 0.1 * sin(beats * 7.9 + 1.0)
	_fire.light_energy = 3.4 * lick
	for i in 6:
		var h := fposmod(beats * 0.55 + i / 6.0, 1.0)
		_haze.set_instance_transform(HAZE_FIRE + i, Transform3D(Basis.from_scale(Vector3(0.75 * (1.1 - h), 0.95 * (1.2 - h), 1.0)), _drum + Vector3(0.12 * sin(i * 2.4 + beats), 0.8 + 1.0 * h, 0.1 * cos(i * 1.7))))
		_haze.set_instance_color(HAZE_FIRE + i, Color(Color("#ffb347").lerp(Color("#ff3d0c"), h), 1.5 * (1.0 - h)))
	# Smoke lies on the mud and takes the lamps' red.
	for i in 14:
		var x := fposmod(i * 7.3 + beats * 0.22 * (1.0 if i % 2 == 0 else -0.7), 30.0) - 15.0
		var z := 3.0 + 2.6 * i
		_haze.set_instance_transform(HAZE_LOW + i, Transform3D(Basis.from_scale(Vector3(13.0, 2.4 + 0.4 * sin(i * 1.9), 1.0)), Vector3(x, _ground(x, z) + 1.55, z)))
		_haze.set_instance_color(HAZE_LOW + i, Color(RED.lerp(Color("#ff8a5a"), 0.25), 0.03 if broken else 0.07 + 0.09 * kick))
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		var age := into - 1.0 - 0.03 * i if dropped else -1.0
		var h := clampf(age * 1.6, 0.0, 1.0)
		_haze.set_instance_transform(HAZE_JET + i, Transform3D(Basis.from_scale(Vector3.ONE * (1.2 + 4.5 * h)), Vector3(side * (8.0 + 0.8 * h), 1.2 + (2.0 + 0.9 * (i / 2)) * sqrt(h) * 1.5, 5.2)))
		_haze.set_instance_color(HAZE_JET + i, Color(Color("#ffd8cc"), 0.26 * (1.0 - h) if age > 0.0 else 0.0))
	_river.set_shader_parameter(&"glow", Vector3(1.0, 0.12, 0.05) * (0.02 if broken else 0.25 + 0.5 * kick))
	_river.set_shader_parameter(&"blue", Vector3(0.1, 0.25, 1.0) * (0.9 if _boat != null and _boat.visible and int(beats * 2.0) % 2 == 0 else 0.0))
	_water.set_shader_parameter(&"glow", Vector3(1.0, 0.1, 0.05) * (0.03 if broken else 0.12 + 0.28 * kick))


# --- people -------------------------------------------------------------------------------------

## A hand's way through the cycle: on beat i it is at keys[i], waits there, and snaps over just before the next.
static func _snap(keys: Array[Vector3], u: float) -> Vector3:
	var i := int(floor(u))
	return keys[posmod(i, keys.size())].lerp(keys[posmod(i + 1, keys.size())], smoothstep(0.45, 0.96, u - i))


## One picture of a move. The moves were read frame by frame from reels of people dancing to hard techno (2026-12-25):
## the high-knee march with driving elbows, arms pumped up and then pointed at the beat, forearms that slice across the
## chest, the wide stance with both arms swung to one side, hands behind the head. Four beats, then again.
static func dancer(move: int, k: int, kit := Kit.NONE) -> Models.Shape:
	var b := Body.new()
	var u := float(k) / STEPS * BEATS
	var i0 := int(u)
	var f := u - i0
	var down := _hit(u, 1.6)  # the body falls on the beat and comes up after it
	var half := sin(PI * u)  # + in the even beats, - in the odd ones
	var arc := pow(maxf(sin(PI * f), 0.0), 0.8)
	var hips := Vector3(half * 0.05, 0.975 - 0.075 * down, 0)
	var turn := Vector3(0, half * 0.22, 0)
	var lean := -6.0 - 7.0 * down
	var nod := -16.0 * down
	var feet: Array[Vector3] = [Vector3(0.15, 0.105, 0.03), Vector3(-0.15, 0.105, 0.03)]
	var pitch := [0.0, 0.0]
	var hands: Array[Vector3] = [Vector3(0.3, 1.12, -0.24), Vector3(-0.3, 1.12, -0.24)]
	var pole := [Vector3.ZERO, Vector3.ZERO]
	var long := true
	var phone := false
	var up := maxf(half, 0.0)
	var other := maxf(-half, 0.0)
	match move:
		Move.MARCH:  # knees to the belt, a hop on the standing leg, the other arm punches forward
			var a := i0 % 2
			hips = Vector3(0, 0.915 + 0.07 * arc, 0)
			feet[1 - a].y += 0.045 * arc
			feet[a] = Vector3(0.12 if a == 0 else -0.12, 0.105 + 0.43 * arc, 0.03 - 0.3 * arc)
			pitch[a] = 0.55 * arc
			turn = Vector3(0, half * 0.34, 0)
			lean = -5.0 - 5.0 * arc
			nod = -12.0 * down
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				var fore := -half * s
				hands[i] = Vector3(s * (0.3 - 0.16 * maxf(fore, 0.0)), 1.1 + 0.24 * maxf(fore, 0.0) + 0.05 * maxf(-fore, 0.0), -0.12 - 0.36 * fore)
				pole[i] = Vector3(s * 0.6, -0.4, 0.9)
		Move.STOMP:  # wide and low, twice on each foot, the shoulders dropping with it
			var a := (i0 / 2) % 2
			var s := 1.0 if a == 0 else -1.0
			var over := sin(PI * u * 0.5 + PI * 0.25) * 1.2
			hips = Vector3(-clampf(over, -1.0, 1.0) * 0.09, 0.9 - 0.075 * down, 0)
			feet = [Vector3(0.25, 0.105, 0.0), Vector3(-0.25, 0.105, 0.0)]
			feet[a] += Vector3(-s * 0.04, 0.25 * arc, -0.12 * arc)
			lean = -13.0 - 7.0 * down
			turn = Vector3(0, over * 0.2, clampf(over, -1.0, 1.0) * 0.14)
			hands = [Vector3(0.34, 1.02 + 0.2 * up, -0.2 - 0.18 * up), Vector3(-0.34, 1.02 + 0.2 * other, -0.2 - 0.18 * other)]
			pole = [Vector3(1.0, -0.2, 0.5), Vector3(-1.0, -0.2, 0.5)]
		Move.PUMP:  # both arms up for two beats, then a finger at the loudspeakers, right and left
			long = false
			var high := 1.96 - 0.24 * down
			hands[0] = _snap([Vector3(0.34, high, -0.1), Vector3(0.28, high, -0.14), Vector3(0.14, 1.5, -0.56), Vector3(0.24, 1.26, -0.26)], u)
			hands[1] = _snap([Vector3(-0.34, high, -0.1), Vector3(-0.28, high, -0.14), Vector3(-0.24, 1.26, -0.26), Vector3(-0.14, 1.5, -0.56)], u)
			hips.x = half * 0.09
			feet = [Vector3(0.19, 0.105 + 0.1 * other, 0.02), Vector3(-0.19, 0.105 + 0.1 * up, 0.02)]
			pitch = [0.4 * other, 0.4 * up]
			lean = -2.0 - 5.0 * down
			turn.y = half * 0.26
		Move.SLICE:  # forearms across the chest like blades, one lies and one stands
			hands[0] = _snap([Vector3(-0.1, 1.34, -0.34), Vector3(0.2, 1.68, -0.28), Vector3(-0.12, 1.2, -0.34), Vector3(0.36, 1.52, -0.26)], u)
			hands[1] = _snap([Vector3(-0.2, 1.68, -0.28), Vector3(0.1, 1.34, -0.34), Vector3(-0.36, 1.52, -0.26), Vector3(0.12, 1.2, -0.34)], u)
			pole = [Vector3(1.0, -0.25, 0.1), Vector3(-1.0, -0.25, 0.1)]
			hips.x = half * 0.11
			feet = [Vector3(0.2, 0.105 + 0.09 * other, 0.0), Vector3(-0.2, 0.105 + 0.09 * up, 0.0)]
			turn = Vector3(0, half * 0.3, -half * 0.08)
			lean = -5.0 - 4.0 * down
		Move.SWING:  # legs wide, both arms thrown to one side and to the other
			var c := cos(PI * u)
			c = signf(c) * pow(absf(c), 0.6)
			hips = Vector3(-c * 0.12, 0.885 - 0.04 * down, 0)
			feet = [Vector3(0.29, 0.105, 0.0), Vector3(-0.29, 0.105, 0.0)]
			feet[0].y += 0.07 * maxf(c, 0.0) * arc
			feet[1].y += 0.07 * maxf(-c, 0.0) * arc
			turn = Vector3(0, -c * 0.55, c * 0.12)
			lean = -12.0 - 4.0 * down
			hands = [Vector3(0.13 + c * 0.42, 1.0 + 0.1 * absf(c), -0.26), Vector3(-0.13 + c * 0.42, 1.0 + 0.1 * absf(c), -0.26)]
			nod = -10.0 * down
		Move.KICK:
			long = false
			feet = [Vector3(0.12, 0.105 + 0.24 * up, 0.0 - 0.46 * up), Vector3(-0.12, 0.105 + 0.24 * other, 0.0 - 0.46 * other)]
			pitch = [-0.5 * up, -0.5 * other]
			hands = [Vector3(0.36 - 0.24 * up, 1.0 + 0.16 * up, -0.2 - 0.2 * up), Vector3(-0.36 + 0.24 * other, 1.0 + 0.16 * other, -0.2 - 0.2 * other)]
			hips.y = 0.93 + 0.05 * arc
			lean = -2.0 - 6.0 * down
			turn.y = half * 0.4
		Move.FIST:
			long = false
			feet[0] = Vector3(0.17, 0.105 + 0.12 * up, 0.03 - 0.06 * up)
			feet[1] = Vector3(-0.17, 0.105 + 0.12 * other, 0.03 - 0.06 * other)
			hands[0] = Vector3(0.3, 1.95 - 0.3 * (1.0 - down), -0.28 - 0.2 * down)
			hands[1] = Vector3(-0.28, 1.1 + 0.08 * down, -0.22)
			turn = Vector3(0, half * 0.16, 0.08)
			lean = -6.0 - 6.0 * down
		Move.HEAD:  # hands behind the head, the hips go round
			hips = Vector3(0.11 * sin(PI * u * 0.5), 0.93 - 0.05 * down, 0.05 * cos(PI * u * 0.5))
			feet = [Vector3(0.19, 0.105, 0.0), Vector3(-0.19, 0.105, 0.0)]
			turn = Vector3(0, 0.25 * sin(PI * u * 0.5), -0.1 * sin(PI * u * 0.5))
			hands = [Vector3(0.09, 1.62 - 0.04 * down, 0.1), Vector3(-0.09, 1.62 - 0.04 * down, 0.1)]
			pole = [Vector3(1.0, 0.5, -0.3), Vector3(-1.0, 0.5, -0.3)]
			lean = 2.0 - 4.0 * down
			nod = 6.0 - 12.0 * down
		Move.NOD:
			hips.y = 0.965 - 0.04 * down
			lean = -8.0 - 5.0 * down
			nod = -28.0 * down
			turn.y = half * 0.1
			feet[i0 % 2].y += 0.05 * arc
			hands = [Vector3(0.21, 0.96, -0.12), Vector3(-0.21, 0.96, -0.12)]
		Move.UP:
			long = false
			hips.y = 0.945 + 0.1 * arc - 0.03 * down
			for i in 2:
				feet[i].y += 0.13 * arc
				pitch[i] = 0.55 * arc
			hands = [Vector3(0.33, 1.98 - 0.16 * down, -0.14 - 0.1 * down), Vector3(-0.36, 1.93 - 0.16 * down, -0.14 - 0.1 * down)]
			lean = 2.0 - 5.0 * down
			nod = 8.0 - 12.0 * down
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
			hands = [Vector3(0.12, 1.86, -0.34), Vector3(-0.25, 1.05, -0.2)]
			phone = true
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
			feet[1].y += 0.07 * arc
			hands = [Vector3(0.46, 1.13, -0.42), Vector3(-0.1 - 0.16 * float(i0 % 2), 1.14 + 0.03 * half, -0.46)]
			if u >= 2.0:
				hands[0] = Vector3(0.34, 1.98 - 0.14 * down, -0.2)  # a hand up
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
			hands = [Vector3(0.34, 1.08 - 0.42 * (1.0 - down), -0.2), _snap([Vector3(-0.3, 0.98, -0.4), Vector3(-0.55, 0.9, -0.1), Vector3(-0.1, 0.72, -0.5), Vector3(-0.55, 0.9, -0.1)], u)]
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
			feet[i0 % 2].y += 0.05 * arc
			turn = Vector3(0, half * 0.24, -half * 0.05)
			lean = -5.0 - 5.0 * down
			nod = -14.0 * down
			hands = [_snap([Vector3(0.24, 1.3, -0.5), Vector3(0.3, 1.06, -0.36), Vector3(0.16, 1.32, -0.52), Vector3(0.3, 1.06, -0.36)], u),
					_snap([Vector3(-0.3, 1.06, -0.36), Vector3(-0.24, 1.3, -0.5), Vector3(-0.3, 1.06, -0.36), Vector3(-0.16, 1.32, -0.52)], u)]
			pole = [Vector3(0.5, -1.0, 0.3), Vector3(-0.5, -1.0, 0.3)]
	var black := Models.fin(BLACK)
	var skin := Models.fin(SKIN)
	var boot := Models.fin(Color("#2b2119"))  # black once
	var sole := Models.fin(Color("#4a3a28"))
	var bare := func(c: Color) -> Array: return Models.fin(c, Models.FIXED, Models.LOOK + LOOK_BARE)
	var cargo := Models.fin(Color("#202024"), Models.FIXED, Models.LOOK + LOOK_CARGO)
	var shorts := Models.fin(SKIN, Models.FIXED, Models.LOOK + LOOK_SHORTS)
	var pelvis := Transform3D(Basis.from_euler(turn * -0.4), hips)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(s * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, feet[i], RiderModels.THIGH, RiderModels.SHIN, Vector3(s * 0.25, 0, -1))
		RiderModels._leg(b, hip, knee, feet[i], black, black, 1.02)
		# Wide cargo trousers over them, a pocket on the thigh; or shorts: bare knees over high socks.
		b.limb(hip, knee, feet[i], [0.0, 0.108, 0.118], [0.106, 0.112], [-0.02, 0.112, 0.124], cargo, Models.fin(Color("#2a231c"), Models.FIXED, Models.LOOK + LOOK_CARGO))
		b.block(Body.along(hip, knee), Vector3(s * 0.115, 0.27, 0.0), Vector3(0.05, 0.17, 0.15), cargo)
		b.prism(Body.along(hip, knee), [[0.2, 0.088, 0.1], [0.43, 0.08, 0.088]], shorts)
		b.prism(Body.along(knee, feet[i]), [[0.0, 0.08, 0.088], [0.17, 0.076, 0.083]], shorts)
		# Heavy boots.
		b.prism(Body.along(knee, feet[i]), [[0.25, 0.072, 0.078], [0.44, 0.068, 0.074]], boot, 0.3)
		RiderModels._shoe(b, feet[i], pitch[i], boot)
		b.block(Transform3D(Basis(Vector3.RIGHT, -float(pitch[i])), feet[i]), Vector3(0, -0.095, -0.065), Vector3(0.135, 0.035, 0.31), sole)
	RiderModels._pelvis(b, pelvis, black)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	b.prism(chest, RiderModels._trunk(0.52, 1.0, -0.08), Models.fin(Color.WHITE, Models.PAINT, Models.NOT_LOOK + LOOK_CROP), 0.3)
	b.prism(chest, [[-0.02, 0.15, 0.115], [0.2, 0.146, 0.108], [0.3, 0.16, 0.112]], Models.fin(SKIN, Models.FIXED, Models.LOOK + LOOK_CROP), 0.3)
	b.prism(chest, [[0.27, 0.0, 0.0], [0.27, 0.172, 0.128], [0.42, 0.2, 0.13], [0.52, 0.09, 0.075], [0.52, 0.0, 0.0]], Models.fin(Color.WHITE, Models.PAINT, Models.LOOK + LOOK_CROP), 0.3)
	var neck := Transform3D(Basis.from_euler(turn * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3 + nod)), chest * Vector3(0, 0.52, 0))
	var top := RiderModels.skull(neck)
	RiderModels._head(b, neck, skin)
	RiderModels._hair(b, top, Models.fin(Color("#15100e"), Models.FIXED, Models.NOT_LOOK + LOOK_FAIR))
	RiderModels._hair(b, top, Models.fin(Color("#d8c39a"), Models.FIXED, Models.LOOK + LOOK_FAIR))
	RiderModels._cap(b, top, Models.fin(BLACK, Models.FIXED, Models.LOOK + LOOK_CAP))
	# A sleek braid down the back, thrown about by the turns.
	var braid := Models.fin(Color("#15100e"), Models.FIXED, Models.LOOK + LOOK_BRAID)
	var b0 := top * Vector3(0, 0.27, 0.09)
	var b1 := top * Vector3(half * 0.05, 0.16, 0.2)
	var b2 := chest * Vector3(half * 0.12, 0.2 + 0.06 * arc, 0.21 + 0.04 * arc)
	b.tube(b0, b1, 0.045, braid, 5)
	b.tube(b1, b2, 0.042, braid, 5, 0.02)
	for s: float in [-1.0, 1.0]:  # two buns
		b.ball(top.translated_local(Vector3(s * 0.065, 0.315, 0.02)), Vector3(0.045, 0.045, 0.045), 6, Models.fin(Color("#15100e"), Models.FIXED, Models.LOOK + LOOK_BUNS))
	# Eyes and a straight mouth, or narrow glasses that wrap round the head, at night, with the lamps in them.
	for x: float in [-0.034, 0.034]:
		b.block(top, Vector3(x, 0.16, -0.093), Vector3(0.026, 0.014, 0.012), Models.fin(Color("#120d0b"), Models.FIXED, Models.NOT_LOOK + LOOK_SHADES))
	b.block(top, Vector3(0, 0.102, -0.078), Vector3(0.045, 0.009, 0.012), Models.fin(Color("#5c3a30")))
	b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.06), Vector3(0, 0.142, -0.005)), [[0.0, 0.0, 0.0], [0.0, 0.088, 0.104], [0.036, 0.09, 0.106], [0.036, 0.0, 0.0]], Models.fin(Color("#050506"), Models.FIXED, Models.LOOK + LOOK_SHADES), 0.35)
	b.block(top, Vector3(0, 0.168, -0.112), Vector3(0.11, 0.006, 0.006), Models.fin(Color("#ff5a3c"), Models.LIT_SIGN, Models.LOOK + LOOK_SHADES))
	# A bag on a strap across the chest.
	var sling := Models.fin(Color("#34343a"), Models.FIXED, Models.LOOK + LOOK_SLING)
	b.prism(chest * Transform3D(Basis(Vector3.BACK, 0.72), Vector3(0, 0.27, 0.0)), [[-0.02, 0.0, 0.0], [-0.02, 0.245, 0.152], [0.02, 0.245, 0.152], [0.02, 0.0, 0.0]], sling, 0.3)
	b.block(chest, Vector3(0.05, 0.22, 0.18), Vector3(0.27, 0.15, 0.09), sling)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(s * 0.24, 0.42, 0.0)
		var high: bool = hands[i].y > sh.y + 0.12
		var to: Vector3 = pole[i]
		if to == Vector3.ZERO:
			to = Vector3(s * (0.7 if high else 0.22), -0.6 if not high else 0.0, 0.3 if not high else -0.5)
		var el := RiderModels._joint(sh, hands[i], RiderModels.UPPER, RiderModels.FORE, to)
		var wrist := el + (hands[i] - el).limit_length(RiderModels.FORE)
		RiderModels._arm(b, sh, el, wrist, Models.fin(Color.WHITE, Models.PAINT, Models.NOT_LOOK + LOOK_BARE), 0.98 if long else 0.6, Models.fin(SKIN, Models.FIXED, Models.NOT_LOOK + LOOK_BARE), skin)
		RiderModels._arm(b, sh, el, wrist, bare.call(SKIN), 0.98, skin, [], 0.92)
		if i == 0:
			b.prism(Body.along(sh, el), [[0.13, 0.062, 0.066], [0.17, 0.062, 0.066]], Models.fin(Color("#0b0b0d"), Models.FIXED, Models.LOOK + LOOK_SLING))
		if move == Move.PUMP or move == Move.FIST or move == Move.POINT:  # a finger at the sky
			b.block(Body.along(el, wrist), Vector3(0, el.distance_to(wrist) + 0.13, 0), Vector3(0.026, 0.1, 0.026), skin)
		if kit == Kit.GIRL:  # gloves without fingers, spikes on the wrist
			b.prism(Body.along(el, wrist), [[0.13, 0.05, 0.05], [el.distance_to(wrist) + 0.05, 0.046, 0.05]], black, 0.3)
			b.prism(Body.along(el, wrist), [[0.17, 0.056, 0.056], [0.2, 0.056, 0.056]], Models.fin(Color("#a7abb2")))
		if move == Move.FAN and i == 0:
			var tilt := 0.5 * sin(TAU * u)
			for r in 7:
				var a := lerpf(-1.15, 1.15, r / 6.0) + tilt
				b.block(Transform3D(Basis(Vector3.BACK, -a), wrist + Vector3(0, 0.05, -0.02 - 0.004 * (r % 2))), Vector3(0, 0.2, 0), Vector3(0.13, 0.36, 0.008), Models.fin(Color("#101013") if r % 2 == 0 else Color("#26262b")))
	match kit:
		Kit.POLICE: _police(b, chest, top)
		Kit.GIRL: _girl(b, pelvis, chest, top, half, arc, feet)
		Kit.BOY: _boy(b, chest, top)
	if phone:
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, -0.02), Vector3(0.09, 0.17, 0.02), black)
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, 0.0), Vector3(0.08, 0.15, 0.012), Models.fin(Color("#cfe0ff"), Models.LIT_SIGN))
	if move == Move.DJ:
		for s: float in [-1.0, 1.0]:
			b.block(top, Vector3(s * 0.098, 0.18, 0.0), Vector3(0.04, 0.085, 0.075), Models.fin(Color("#3a3a40")))
		b.block(top, Vector3(0, 0.325, 0.0), Vector3(0.2, 0.02, 0.04), Models.fin(Color("#3a3a40")))
	return b.s


## The river police: a yellow vest with grey bands, the word on its back and front, a flat cap with a white top.
static func _police(b: Body, chest: Transform3D, top: Transform3D) -> void:
	var vest := Models.fin(Color("#d3e02c"))
	b.prism(chest, [[0.06, 0.0, 0.0], [0.06, 0.196, 0.148], [0.3, 0.205, 0.152], [0.46, 0.185, 0.14], [0.5, 0.1, 0.09], [0.5, 0.0, 0.0]], vest, 0.3)
	for y: float in [0.1, 0.24]:
		b.prism(chest, [[y, 0.0, 0.0], [y, 0.212, 0.158], [y + 0.045, 0.212, 0.158], [y + 0.045, 0.0, 0.0]], Models.fin(Color("#dfe6ea")), 0.3)
	_letters(b, chest * Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0.158)), "POLICJA", 0.3, Color("#1a2c55"))
	_letters(b, chest * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.4, -0.158)), "POLICJA", 0.2, Color("#1a2c55"))
	b.prism(top, [[0.19, 0.0, 0.0], [0.19, 0.098, 0.115], [0.235, 0.098, 0.115], [0.235, 0.0, 0.0]], Models.fin(Color("#14203c")), 0.35)
	b.prism(top, [[0.235, 0.0, 0.0], [0.235, 0.105, 0.12], [0.275, 0.14, 0.155], [0.29, 0.13, 0.145], [0.29, 0.0, 0.0]], Models.fin(Color("#e8ebee")), 0.35)
	b.block(top, Vector3(0, 0.2, -0.145), Vector3(0.15, 0.014, 0.09), Models.fin(Color("#0a0c12")))
	b.block(top, Vector3(0, 0.225, -0.119), Vector3(0.035, 0.035, 0.012), Models.fin(Color("#d9c26a")))
	b.block(top, Vector3(0, 0.122, -0.092), Vector3(0.075, 0.02, 0.02), Models.fin(Color("#3a2a1e")))  # a moustache
	for s: float in [-1.0, 1.0]:  # a radio and a torch on the belt
		b.block(chest, Vector3(s * 0.19, 0.0, 0.02), Vector3(0.06, 0.14, 0.09), Models.fin(Color("#0d0f14")))


## Her: a pleated skirt, a chain on it, long socks, a strap round the thigh, goggles pushed up, a fair ponytail that flies.
static func _girl(b: Body, pelvis: Transform3D, chest: Transform3D, top: Transform3D, half: float, arc: float, feet: Array[Vector3]) -> void:
	var cloth := Models.fin(Color("#121215"))
	var skin := Models.fin(SKIN)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(s * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, feet[i], RiderModels.THIGH, RiderModels.SHIN, Vector3(s * 0.25, 0, -1))
		b.prism(Body.along(hip, knee), [[0.1, 0.086, 0.098], [0.43, 0.079, 0.086]], skin)
		b.prism(Body.along(hip, knee), [[0.27, 0.09, 0.101], [0.295, 0.09, 0.101]], cloth)
		b.block(Body.along(hip, knee), Vector3(s * 0.09, 0.282, 0), Vector3(0.02, 0.045, 0.045), Models.fin(Color("#a7abb2")))
		b.prism(Body.along(knee, feet[i]), [[0.02, 0.079, 0.087], [0.3, 0.074, 0.08]], cloth)
		b.prism(Body.along(knee, feet[i]), [[0.045, 0.081, 0.089], [0.065, 0.081, 0.089]], Models.fin(Color("#c9ccd2")))
	for i in 14:  # the pleats
		var a := TAU * i / 14.0
		var out := 0.05 * arc + 0.03 * sin(a * 2.0 + half * 3.0)
		b.block(pelvis * Transform3D(Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, -0.34 - out * 2.0), Vector3(cos(a) * 0.17, 0.03, sin(a) * 0.135)), Vector3(0, -0.11, 0.0), Vector3(0.082, 0.26, 0.016), cloth if i % 2 else Models.fin(Color("#1e1e23")))
	b.prism(pelvis, [[0.1, 0.158, 0.122], [0.15, 0.156, 0.12]], Models.fin(Color("#2c2c31")), 0.3)
	for i in 7:  # a chain from the belt
		var a := -0.5 + i * 0.32
		b.block(pelvis, Vector3(cos(a) * 0.2, 0.05 - 0.06 * sin(PI * i / 6.0), -sin(a) * 0.17), Vector3(0.022, 0.022, 0.022), Models.fin(Color("#b9bdc4")))
	b.prism(chest, [[0.5, 0.062, 0.062], [0.53, 0.06, 0.06]], cloth, 0.3)  # a choker
	b.prism(top * Transform3D(Basis(Vector3.RIGHT, 0.28), Vector3(0, 0.215, -0.012)), [[0.0, 0.0, 0.0], [0.0, 0.095, 0.108], [0.03, 0.096, 0.11], [0.03, 0.0, 0.0]], Models.fin(Color("#1b1b1f")), 0.35)
	for s: float in [-1.0, 1.0]:
		b.turned(top * Transform3D(Basis(Vector3.RIGHT, -1.15), Vector3(s * 0.042, 0.232, -0.1)), [[0.0, 0.036, 0.036], [0.028, 0.034, 0.034], [0.028, 0.0, 0.0]], 8, Models.fin(Color("#7a7f88")))
		b.turned(top * Transform3D(Basis(Vector3.RIGHT, -1.15), Vector3(s * 0.042, 0.232, -0.1)), [[0.03, 0.025, 0.025], [0.031, 0.0, 0.0]], 8, Models.fin(Color("#5a3a26")))
	var fair := Models.fin(Color("#a8946c"))
	var root := top * Vector3(0, 0.29, 0.07)
	var mid := top * Vector3(half * 0.09, 0.33 + 0.03 * arc, 0.2)
	b.ball(Transform3D(Basis.IDENTITY, root), Vector3(0.04, 0.04, 0.04), 6, cloth)
	b.tube(root, mid, 0.04, fair, 6, 0.055)
	b.tube(mid, top * Vector3(half * 0.2, 0.12 + 0.12 * arc, 0.3), 0.055, fair, 6, 0.012)


## Him: a rolled black hat and a chain, and a face that has never enjoyed anything.
static func _boy(b: Body, chest: Transform3D, top: Transform3D) -> void:
	b.prism(top, [[0.19, 0.0, 0.0], [0.19, 0.101, 0.116], [0.235, 0.103, 0.118], [0.24, 0.093, 0.107], [0.3, 0.08, 0.092], [0.33, 0.04, 0.045], [0.33, 0.0, 0.0]], Models.fin(Color("#1d1d22")), 0.35)
	b.prism(top, [[0.19, 0.0, 0.0], [0.19, 0.106, 0.121], [0.228, 0.106, 0.121], [0.228, 0.0, 0.0]], Models.fin(Color("#26262c")), 0.35)
	for x: float in [-0.034, 0.034]:  # brows, drawn together
		b.block(top * Transform3D(Basis(Vector3.BACK, -x * 9.0), Vector3(x, 0.182, -0.097)), Vector3.ZERO, Vector3(0.042, 0.011, 0.014), Models.fin(Color("#1c1310")))
	for i in 7:
		var a := PI * (0.12 + 0.76 * i / 6.0)
		b.block(chest, Vector3(cos(a) * 0.1, 0.5 - 0.13 * sin(a), -0.115 - 0.02 * sin(a)), Vector3(0.022, 0.016, 0.014), Models.fin(Color("#6d7178")))


## Black, but nobody the same: vests and bare arms, crop tops, wide trousers or shorts over boots, a bag on a strap.
static func _outfit(rng: RandomNumberGenerator) -> int:
	var look := 0
	var hair := rng.randf()
	if hair < 0.16:
		look |= 1 << LOOK_CAP
	elif hair < 0.44:
		look |= 1 << LOOK_BRAID
	elif hair < 0.54:
		look |= 1 << LOOK_BUNS
	elif hair < 0.72:
		look |= 1 << LOOK_FAIR
	if rng.randf() < 0.55:
		look |= 1 << LOOK_BARE
		if rng.randf() < 0.5:
			look |= 1 << LOOK_CROP
	var legs := rng.randf()
	if legs < 0.5:
		look |= 1 << LOOK_CARGO
	elif legs < 0.72:
		look |= 1 << LOOK_SHORTS
	if rng.randf() < 0.42:
		look |= 1 << LOOK_SHADES
	if rng.randf() < 0.3:
		look |= 1 << LOOK_SLING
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
		if Vector2(_drum.x, _drum.z).distance_to(p) < 2.6 or Vector2(14.6, 8.5).distance_to(p) < 3.6:
			continue
		var blocked := false
		for l: Array in spec.get("lens", []):  # nobody stands in the camera
			blocked = blocked or (float(l[2]) < 8.0 and Vector2(l[1], l[3]).distance_to(p) < 1.7)
		for q: Array in spec.get("pair", []):
			blocked = blocked or Vector2(q[0], q[1]).distance_to(p) < 1.25 or (absf(float(q[0]) - p.x) < 0.7 and absf(float(q[1]) + 1.6 - p.y) < 1.6)
		for q: Array in spec.get("heroes", []):
			blocked = blocked or Vector2(q[0], q[1]).distance_to(p) < 0.95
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
				"move": move, "off": (rng.randi() % 4) * STEPS / 4 + (rng.randi() % 3 - 1), "look": look, "s": rng.randf_range(0.93, 1.07),
				"paint": Color(CLOTHS[rng.randi() % CLOTHS.size()]), "late": rng.randf()})
	# The ones the low cameras look at: [x, z, turn from the loudspeakers, move, beats late, look].
	for q: Array in spec.get("heroes", []):
		_people.append({"p": Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.06, q[1]), "yaw": atan2(q[0], q[1]) + deg_to_rad(q[2]), "move": Move.keys().find(String(q[3])),
				"off": int(float(q[4]) * STEPS / BEATS), "look": int(q[5]), "s": 1.0, "paint": Color(CLOTHS[_people.size() % 3]), "late": 1.0})
	# Three on somebody's shoulders.
	for q: Vector2 in [Vector2(-2.2, 12.2), Vector2(4.8, 19.0), Vector2(-1.2, 24.5)]:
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
		for m: int in [move, Move.STILL, Move.UP]:
			_add_kit(kit, m, 1)
		_people.append({"p": Vector3(q[0], _ground(q[0], q[1]) + SAND + 0.06, q[1]), "yaw": deg_to_rad(q[2]), "move": move, "off": 0, "s": 1.0 if kit == Kit.BOY else 0.94,
				"look": (1 << LOOK_BARE) | (1 << LOOK_CARGO if kit == Kit.BOY else 1 << LOOK_CROP), "paint": Color(CLOTHS[0]), "late": 0.0, "kit": kit})
	for m in MOVES:
		for k in STEPS:
			if k > 0 and m == Move.STILL:
				_pools.append(_multi(_pools[-1].mesh, Models.material(), 0, false, true))
			else:
				_pools.append(_multi(_mesh_of(dancer(m, k)), Models.material(), 0, false, true))
	_counts.resize(_pools.size())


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
	mm.visible_instance_count = mm.instance_count
	mm.set_instance_transform(i, at)
	mm.set_instance_custom_data(i, Color(paint.r, paint.g, paint.b, 16.0 * look + 2.0))


func _pose_people(beats: float) -> void:
	var bar := beats / 4.0
	var broken := _in_break(beats)
	var at := float(spec.get("break", 1e6))
	var dropped := bar >= at + 1.0
	var rows: Array[Array] = []
	rows.resize(_pools.size())
	for p: Dictionary in _people:
		var move: int = p["move"]
		var paired := move == Move.CARRY or move == Move.SIT or move == Move.REST
		if broken and move != Move.PHONE and not paired:
			move = Move.STILL  # nobody moves while the searchlight passes
		elif dropped and move != Move.DJ and move != Move.PHONE and move != Move.FAN and not paired and bar < at + 3.0 and float(p["late"]) < 0.5:
			move = Move.UP
		var step := posmod(int(floor(beats / BEATS * STEPS + 0.001)) + int(p["off"]), STEPS)
		var id := move * STEPS + (0 if move == Move.STILL else (10 if broken and paired else step))
		if rows[id] == null:
			rows[id] = []
		var o: Vector3 = p["p"]
		var yaw: float = p["yaw"]
		if broken and (move == Move.STILL or move == Move.CARRY or move == Move.SIT) and _boat != null and p["move"] != Move.DJ:
			var to := _boat.position - o
			yaw = lerp_angle(yaw, atan2(-to.x, -to.z), smoothstep(0.0, 0.22, bar - at - 0.12 * float(p["late"])))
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
	_key.light_color = Color("#ffc79a")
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
	for m in COP_MOVES:
		_add_kit(Kit.POLICE, m, DECK.size())


## A patrol boat of the river police, 9.4 m, its bow at -z: a dark blue hull with a yellow and white band and a grey
## fender, a lit wheelhouse with the light bar on it, rails, and an open deck behind for the crew.
static func _police_boat() -> Models.Shape:
	var b := Body.new()
	var navy := Models.fin(Color("#17336b"))
	var white := Models.fin(Color("#e6e9ea"))
	var grey := Models.fin(Color("#9aa1a8"))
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
	for s: float in [-1.0, 1.0]:
		_letters(b, Transform3D(Basis(Vector3.UP, s * PI * 0.5) * Basis(Vector3.RIGHT, 0.12), Vector3(s * 1.47, 0.62, 1.7)), "POLICJA", 3.4, Color("#f4f6f7"))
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
		b.pipe([Vector3(s * 1.4, 1.62, 1.1), Vector3(s * 1.4, 1.62, 4.1)], 0.028, rail)  # to the knee: the crew must be seen
		for z: float in [1.1, 2.6, 4.1]:
			b.tube(Vector3(s * 1.4, 1.62, z), Vector3(s * 1.4, 1.02, z), 0.022, rail)
	for i in 10:
		var a := TAU * i / 10.0
		b.block(Transform3D(Basis(Vector3.RIGHT, -a), Vector3(-1.1, 1.62 + 0.24 * sin(a), 0.3 + 0.24 * cos(a))), Vector3.ZERO, Vector3(0.08, 0.1, 0.17), Models.fin(Color("#e2632a") if i % 5 else Color("#f0f0ec")))
	b.tube(Vector3(0.9, 1.05, 4.1), Vector3(0.9, 2.5, 4.3), 0.02, rail)
	for i in 2:
		b.block(Transform3D.IDENTITY, Vector3(0.9, 2.42 - 0.17 * i, 4.6), Vector3(0.012, 0.17, 0.55), Models.fin(Color("#f0f0ec") if i == 0 else Color("#c8262b")))
	return b.s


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
	_boat.transform = Transform3D(Basis(Vector3.UP, atan2(float(w[0]) - float(w[1]), 0.0)) * Basis(Vector3.BACK, 0.012 * sin(_t * 1.3)), Vector3(lerpf(w[0], w[1], u), y, w[2]))
	var blue := int(beats * 2.0) % 2
	for i in 2:
		_beacon[i].visible = blue == i
	if not _boat.visible:
		return
	# Straight faces all through: they look, one of them starts to nod, and on the drop they are on duty no more.
	var toward := atan2(-(0.0 - _boat.position.x), -(18.0 - _boat.position.z))
	for i in DECK.size():
		var o := _boat.transform * DECK[i]
		var move := Move.STILL
		if bar >= at + 1.0:
			move = Move.MARCH if bar < at + 1.5 or bar >= at + 2.0 else Move.PUMP
		elif bar >= at + 0.55 + 0.2 * i:
			move = Move.NOD
		_pose_kit(Kit.POLICE, move, posmod(int(floor(beats / BEATS * STEPS + 0.001)), STEPS), i, Transform3D(Basis(Vector3.UP, toward + 0.1 * (0.5 - i)), o), (1 << LOOK_CARGO) if i == 0 else 0, Color("#16264c"))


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
	# The far sectors the picture lives from (the Palace's) stand in full.
	for key: String in spec.get("far", []):
		var full := load("res://map/sectors/%s.scn" % key) as PackedScene
		if full == null:
			push_warning("rave: no sector " + key)
			continue
		_map.add_child(full.instantiate())
		for g: Node in _map.find_children(key.replace("s_", "p_"), "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visible = false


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
	_pier.visible = absf(l[4]) > 90.0
	_fence.visible = absf(l[4]) > 90.0 and not (l.size() > 8 and l[8] > 0.0)  # a ninth number: the river stands open
	var u := clampf((bar - l[0]) / maxf(until - l[0], 0.01), 0.0, 1.0)
	var yaw := deg_to_rad(l[4])
	var look := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(l[5]))
	var o := Vector3(l[1], l[2], l[3]) - Basis(Vector3.UP, yaw).z * (l[7] if l.size() > 7 else 0.0) * u
	if l[2] < 8.0:  # down among the people somebody holds the camera
		var still := 0.35 if _in_break(bar * 4.0) else 1.0
		var hit := 0.0 if _in_break(bar * 4.0) else _hit(bar * 4.0, 3.0)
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
