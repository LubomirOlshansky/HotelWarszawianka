extends "res://scripts/film_car.gd"
## The other close-up cars for filming (F 2026-12-23: "a bigger group, tuned, sporty and ordinary, in
## colours", for reels only): `create("rauta", "roz")` gives a reel's rig one of them. No player
## ever builds them; every export leaves this file, its shader and data/film_cars/ out.
##
## A car is one file, data/film_cars/<id>.json, in metres (drawings in millimetres), the nose at -z:
##   axle, track, wheels   where the wheels stand ([front, rear]) and what they are
##   body                  the curves its smooth shell is lofted from: see `_section`
##   art                   what is drawn on it, per view: "side", "front", "rear", "top". See `_picture`
##   parts                 solid pieces on it: bumpers, wings, lamps, mirrors. See `_piece`
##   paints                its paint jobs: the colour, the finish, stripes and stickers of their own
## The wheels turn, steer and blur and the car stands on the drawn road as the Bolonez does (film_car.gd).

const FLEET_SHADER := preload("res://shaders/film_fleet.gdshader")
const DIR := "res://data/film_cars/"
const FAT_FONT := preload("res://fonts/title/PixelifySans.ttf")
const SERIF := preload("res://fonts/ui/IBMPlexSerif-Bold.ttf")

const LAMP := 6
const PAINT := 8
const CARBON := 9
const LENS := 10
const PART := {"plastic": PLASTIC, "chrome": CHROME, "solid": SOLID, "lamp": LAMP, "mirror": MIRROR, "paint": PAINT, "carbon": CARBON, "lens": LENS}
## What a drawn thing is made of: its colours in the `what` and `skin` layers (film_fleet.gdshader).
const STUFF := {
	"paint": ["#000080", "#000000"], "matt": ["#000080", "#ff0000"], "satin": ["#000080", "#990000"], "glass": ["#ff0080", "#000000"],
	"lamp": ["#00ff80", "#000000"], "chrome": ["#000080", "#00ff00"], "gap": ["#000020", "#ff0000"], "carbon": ["#000080", "#0000ff"],
	"low": ["#00004c", ""], "high": ["#0000b4", ""]}
## Millimetres of the car to a pixel of its pictures.
const FINE := 1.12
## The most cars whose contact shadows one picture holds.
const MOST := 24

## The post pass's dark under each filmed car, as film_car.gd's CONTACT for a set of them.
const FLEET_CONTACT := """	for (int i = 0; i < fleet_n; i++) {
		vec3 at_car = (fleet_from_world[i] * vec4((INV_VIEW_MATRIX * vec4(vc, 1.0)).xyz, 1.0)).xyz;
		if (abs(at_car.y) < 0.12 && abs(at_car.x) < 2.0 && abs(at_car.z) < 3.4) {
			vec4 d = fleet_wheels[i];  // front and rear axle, half the track, a tyre's radius
			float belly = length(max(abs(at_car.xz) - vec2(d.z - 0.06, max(-d.x, d.y) + 0.45), vec2(0.0)));
			float light = 1.0 - 0.72 * (1.0 - smoothstep(0.0, 0.50, belly));
			float axle = at_car.z < (d.x + d.y) * 0.5 ? d.x : d.y;
			vec2 patch_at = vec2((abs(at_car.x) - d.z) / 0.16, (at_car.z - axle) / 0.21);
			float dz = min(abs(at_car.z - axle), d.w * 0.95);
			float curve = d.w - sqrt(d.w * d.w - dz * dz) + 0.012;
			light = mix(light * (1.0 - 0.90 * exp(-dot(patch_at, patch_at))), 1.0, smoothstep(0.35, 0.85, at_car.y / curve));
			col *= mix(light, 1.0, smoothstep(0.05, 0.12, abs(at_car.y)));
		}
	}
"""
const FLEET_DRY := """for (int i = 0; i < fleet_n; i++) {
			vec3 on_it = abs((fleet_from_world[i] * vec4(world, 1.0)).xyz - vec3(0.0, 0.83, 0.0));
			if (all(lessThan(on_it, vec3(1.05, 0.79, 2.4)))) {
				strength = 0.0;
			}
		}
		"""

static var _fleet: Array[Node3D] = []
static var _specs: Dictionary = {}
static var _pictures: Dictionary = {}
static var _road_cells: Dictionary = {}  # shared by all: 2 m cell -> the drawn road's triangles over it
static var _road_read: Dictionary = {}  # meshes already in it

var spec: Dictionary
var _keys: Dictionary = {}  # curve name -> Array[Vector2]
var _z0 := 0.0
var _z1 := 0.0
var _half_track := 0.7


## The cars there are, and each one's paint jobs.
static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


static func paints(id: String) -> PackedStringArray:
	return PackedStringArray((_spec(id).get("paints", {}) as Dictionary).keys())


## A filmed car; no paint named is its first.
static func create(id: String, paint := "") -> Node3D:
	var data := _spec(id)
	if data.is_empty():
		push_error("film_fleet: no %s%s.json" % [DIR, id])
		return null
	var jobs: Dictionary = data["paints"]
	if paint == "":
		paint = jobs.keys()[0]
	if not jobs.has(paint):
		push_error("film_fleet: %s has no paint job %s" % [id, paint])
		return null
	var car: Node3D = (load("res://scripts/film_fleet.gd") as GDScript).new()
	car.name = "Film_%s_%s" % [id, paint]
	car._make(data, id, paint)
	return car


static func _spec(id: String) -> Dictionary:
	if not _specs.has(id):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + id + ".json")) if id.is_valid_identifier() else null
		_specs[id] = data if data is Dictionary else {}
	return _specs[id]


func _enter_tree() -> void:
	_fleet.append(self)


func _exit_tree() -> void:
	_fleet.erase(self)


## By day (0) or by night (1) in the turntable, with this much water on the body.
func set_studio_light(night: float, water: float) -> void:
	_mat.set_shader_parameter("studio", 1.0)
	_mat.set_shader_parameter("studio_night", night)
	_mat.set_shader_parameter("wet_min", water)


func _make(data: Dictionary, id: String, paint: String) -> void:
	spec = data
	var job: Dictionary = spec["paints"][paint]
	var body: Dictionary = spec["body"]
	for k: String in body:
		if body[k] is Array and (body[k] as Array).size() > 0 and body[k][0] is Array:
			var line: Array[Vector2] = []
			for p: Array in body[k]:
				line.append(Vector2(p[0], p[1]))
			_keys[k] = line
	_z0 = body["z"][0]
	_z1 = body["z"][1]
	axles = _pair(spec["axle"])
	tracks = _pair(spec["track"])
	var w: Dictionary = spec["wheels"]
	radii = _pair(w["r"])
	_half_track = (tracks.x + tracks.y) * 0.5
	_ride = Node3D.new()
	add_child(_ride)
	_mat = ShaderMaterial.new()
	_mat.shader = FLEET_SHADER
	_set_look(body, job, w)
	for view: String in ["left", "right", "front", "rear", "top"]:
		var key := "%s/%s/%s" % [id, paint, view]
		if not _pictures.has(key):
			_pictures[key] = _picture(view, job)
		for i in 3:
			_mat.set_shader_parameter(view + ["_ink", "_what", "_skin"][i], _pictures[key][i])
	var shell := Part.new()
	_loft(shell)
	_add(shell)
	var solid := Part.new()
	for side: float in [-1.0, 1.0]:
		solid.mirror = side
		_opening(solid, 0, job)
		_opening(solid, 1, job)
	solid.mirror = 1.0
	_belly(solid)
	for piece: Dictionary in (spec["parts"] as Array) + (job.get("parts", []) as Array):
		if piece.has("not") and paint in piece["not"]:
			continue
		for side: float in ([-1.0, 1.0] if piece.get("mx", false) else [1.0]):
			solid.mirror = side
			_piece(solid, piece, job)
	solid.mirror = 1.0
	_add(solid)
	_plates(job)
	_tail_smears()
	for front: bool in [true, false]:
		for side: float in [-1.0, 1.0]:
			_road_wheel(front, side, job)


func _set_look(body: Dictionary, job: Dictionary, w: Dictionary) -> void:
	var set_it := func(k: String, v: Variant) -> void: _mat.set_shader_parameter(k, v)
	set_it.call("pic_z", Vector2(_z0 - 0.1, _z1 + 0.1))
	set_it.call("pic_half", float(body["half"]) + 0.05)
	set_it.call("pic_tall", float(body["tall"]) + 0.05)
	set_it.call("front_to", float(body["front_to"]))
	set_it.call("rear_to", float(body["rear_to"]))
	set_it.call("arch_f", _arch_of(0))
	set_it.call("arch_r", _arch_of(1))
	var cab: Dictionary = spec["cabin"]
	set_it.call("cabin_at", _vec(cab["at"]))
	set_it.call("cabin_size", _vec(cab["size"]))
	set_it.call("seats", Color(str(job.get("seats", "#5b5e66"))))
	set_it.call("cage", 1.0 if job.has("cage") else 0.0)
	set_it.call("cage_ink", Color(str(job.get("cage", "#ffffff"))))
	set_it.call("finish", ["gloss", "flip", "matt", "chrome"].find(str(job.get("finish", "gloss"))))
	set_it.call("base_paint", Color(str(job["paint"])))
	set_it.call("flip", Color(str(job.get("flip", "#ffffff"))))
	set_it.call("flake", float(job.get("flake", 0.2)))
	set_it.call("rim_kind", ["steel", "petal", "basket", "six", "blower"].find(str(job.get("rim", w.get("rim", "six")))))
	set_it.call("rim_ink", Color(str(job.get("rim_ink", "#b9bcc1"))))
	set_it.call("rim_edge", Color(str(job.get("rim_edge", "#d5d8dc"))))
	set_it.call("rim_metal", float(job.get("rim_metal", 0.0)))
	set_it.call("caliper", Color(str(job.get("caliper", "#c81e14"))))
	set_it.call("tyre_word", Color(str(job.get("tyre_word", "#4a4a4e"))))


static func _pair(a: Array) -> Vector2:
	return Vector2(a[0], a[1])


static func _vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## (z, y, radius) of a wheel's opening.
func _arch_of(i: int) -> Vector3:
	var a: Array = spec["body"]["arch"][i]
	return Vector3(axles.x if i == 0 else axles.y, a[0], a[1])


func _at(k: String, z: float) -> float:
	return _curve(_keys[k], z)


# ---- the shell ----

## The body's half width at height y of the flank: `wide` along the car, drawn in by `flank`
## (share of the way from the sill to the shoulder, metres in), swollen over the wheels.
func _skin_x(z: float, y: float) -> float:
	var foot := _at("foot", z)
	var t := clampf((y - foot) / maxf(_at("belt", z) - foot, 0.01), 0.0, 1.0)
	var x := _at("wide", z) - _curve(_keys["flank"], t)
	for i in 2:
		var a := _arch_of(i)
		var s: Array = spec["body"]["swell"][i]  # how far out, over how many metres
		var d := Vector2(z - a.x, maxf(y - a.y, 0.0)).length() - a.z
		x += float(s[0]) * (1.0 - smoothstep(0.0, float(s[1]), d))
	return x


## The bonnet's and the boot's height at x: `belt` at the shoulder, `crown` higher in the middle, or
## `dip` lower between two raised wings.
func _deck(z: float, x: float, edge: float) -> float:
	var q := minf(absf(x) / edge, 1.0)
	return _at("belt", z) + _at("crown", z) * (1.0 - q * q) - _at("dip", z) * (1.0 - smoothstep(0.60, 0.92, q))


## The half section at z from the sill round to the middle of the top. Curves over z: `wide`, `foot`
## (the lower edge), `belt` (the shoulder's height), `round` (its radius), `glass` (half width at
## the foot of the side windows), `top` (the roof's edge; at or under `belt` there is no cabin), and
## the numbers `lean` (metres in for a metre up the side glass), `rail` (the roof edge's radius), `roof` (its crown).
func _half_ring(z: float, inset: float) -> PackedVector2Array:
	var body: Dictionary = spec["body"]
	var out := PackedVector2Array()
	var foot := _at("foot", z)
	var belt := _at("belt", z)
	var r := _at("round", z)
	for i in 30:
		var y := lerpf(foot, belt - r, i / 29.0)
		out.append(Vector2(_skin_x(z, y), y))
	var low := out[29]
	var edge := low.x - r
	for i in range(1, 11):
		var a := PI * 0.5 * i / 11.0
		out.append(Vector2(edge + cos(a) * r, belt - r + sin(a) * r))
	var foot_x := minf(_at("glass", z), edge - 0.012)
	for i in 8:
		var x := lerpf(edge, foot_x, i / 8.0)
		out.append(Vector2(x, _deck(z, x, edge)))
	var base := Vector2(foot_x, _deck(z, foot_x, edge))
	# Outside the curve there is no cabin, however low the bonnet runs there.
	var spans: Array = body["top"]
	var rise := _at("top", z) - base.y if z > float(spans[0][0]) and z < float(spans[-1][0]) else -1.0
	var house := PackedVector2Array()
	var rail := Vector2(foot_x - maxf(rise, 0.0) * float(body["lean"]), base.y + maxf(rise, 0.0))
	var bend := minf(float(body["rail"]), maxf(rise, 0.0) * 0.45)
	var high := rail - (rail - base).normalized() * bend if rise > 0.004 else rail
	for i in 12:
		var t := i / 11.0
		var p := base.lerp(high, t)
		p.x += sin(t * PI) * float(body.get("barrel", 0.008)) * smoothstep(0.1, 0.4, rise)
		house.append(p)
	var crown := float(body["roof"])
	var over := bend * 1.4 + 0.01
	var inner := Vector2(rail.x - over, rail.y + crown * (1.0 - pow((rail.x - over) / rail.x, 2.0)))
	for i in range(1, 9):
		var t := i / 8.0
		house.append(high.lerp(rail, t).lerp(rail.lerp(inner, t), t))
	for i in range(1, 17):
		var x := inner.x * (1.0 - i / 16.0)
		house.append(Vector2(x, rail.y + crown * (1.0 - pow(x / rail.x, 2.0))))
	var g := smoothstep(0.0, 0.05, rise)
	for i in house.size():
		var x := foot_x * (1.0 - float(i) / (house.size() - 1))
		out.append(Vector2(x, _deck(z, x, edge)).lerp(house[i], g))
	if inset > 0.0:
		var tall := out[out.size() - 1].y - foot
		for i in out.size():
			var p := out[i]
			out[i] = Vector2(p.x * (1.0 - inset / low.x), p.y + inset * (1.0 - 2.0 * clampf((p.y - foot) / tall, 0.0, 1.0)))
	return out


## The nose and the tail: `nose` and `tail` say how far back they stand at each height (y, metres),
## `bow` how far they curve back towards the corners ([front, power, rear, power]), over the last `ends` metres.
func _rake_it(p: Vector3) -> Vector3:
	var body: Dictionary = spec["body"]
	var bow: Array = body["bow"]
	var ends: Array = body["ends"]
	var q := absf(p.x) / float(body["half"])
	var f := smoothstep(_z0 + float(ends[0]), _z0, p.z)
	var r := smoothstep(_z1 - float(ends[1]), _z1, p.z)
	if f > 0.0:
		p.z += f * (_curve(_keys["nose"], p.y) + float(bow[0]) * pow(q, float(bow[1])))
	if r > 0.0:
		p.z -= r * (_curve(_keys["tail"], p.y) + float(bow[2]) * pow(q, float(bow[3])))
	return p


func _loft(s: Part) -> void:
	var round_f: float = spec["body"]["edge"][0]
	var round_r: float = spec["body"]["edge"][1]
	var stations: Array[Vector2] = []
	for i in 9:
		var a := PI * 0.5 * (1.0 - i / 8.0)
		stations.append(Vector2(_z0 + round_f * (1.0 - sin(a)), round_f * (1.0 - cos(a))))
	var z := _z0 + round_f + 0.01
	while z < _z1 - round_r - 0.005:
		stations.append(Vector2(z, 0.0))
		z += 0.0155
	for i in range(8, -1, -1):
		var a := PI * 0.5 * (1.0 - i / 8.0)
		stations.append(Vector2(_z1 - round_r * (1.0 - sin(a)), round_r * (1.0 - cos(a))))
	var rows: Array[PackedVector3Array] = []
	for st in stations:
		var half := _half_ring(st.x, st.y)
		var row := PackedVector3Array()
		for p in half:
			row.append(Vector3(p.x, p.y, st.x))
		for i in range(half.size() - 2, -1, -1):
			row.append(Vector3(-half[i].x, half[i].y, st.x))
		rows.append(row)
	s.grid(rows, BODY, 1.0, Color.WHITE, Vector3(0, 0.6, 0), _rake_it)
	for e: int in [0, rows.size() - 1]:
		var ring := rows[e]
		var face: Array[PackedVector3Array] = []
		var n := ring.size()
		for i in (n + 1) / 2:
			var row := PackedVector3Array()
			for k in 33:
				row.append(ring[i].lerp(ring[n - 1 - i], k / 32.0))
			face.append(row)
		s.grid(face, BODY, 1.0, Color.WHITE, Vector3(0, 0.6, 0), _rake_it)


## A wheel's opening (right side): the rolled lip, the dark well, and a flare bolted round it if the
## car has them: [how wide a band, how far out, its stuff, its colour, bolts].
func _opening(s: Part, i: int, job: Dictionary) -> void:
	var a := _arch_of(i)
	var lip: Array[PackedVector3Array] = []
	var well: Array[PackedVector3Array] = []
	var flare: Array[PackedVector3Array] = []
	var f: Array = spec["body"].get("flare", [[], []])[i]
	var drop_to := a.y - maxf(_at("foot", a.x), 0.05)
	for k in 53:
		var t := (k - 6) / 40.0
		var ang := clampf(t, 0.0, 1.0) * PI
		var drop := maxf(maxf(-t, t - 1.0), 0.0) / 0.15 * drop_to
		var c := Vector2(a.x - cos(ang) * a.z, a.y + sin(ang) * a.z - drop)
		var inward := Vector2(cos(ang), -sin(ang))
		var x := _skin_x(c.x, c.y)
		var row := PackedVector3Array()
		for j in 7:
			var b := PI * j / 6.0
			var q := c + inward * (0.006 - cos(b) * 0.006)
			row.append(Vector3(x + sin(b) * 0.005 + 0.001, q.y, q.x))
		row.append(Vector3(x - 0.020, c.y + inward.y * 0.012, c.x + inward.x * 0.012))
		lip.append(row)
		var deep := PackedVector3Array()
		for j in 5:
			deep.append(Vector3(x - 0.018 - 0.34 * j / 4.0, c.y + inward.y * 0.008, c.x + inward.x * 0.008))
		deep.append(Vector3(x - 0.358, a.y - 0.03, a.x))
		well.append(deep)
		if not f.is_empty():
			var band := PackedVector3Array()
			var wide := float(f[0])
			var reach := float(f[1]) * (1.0 if drop == 0.0 else 1.0 - 0.35 * drop / maxf(drop_to, 0.01))
			for q: Vector2 in [Vector2(1.0, -0.004), Vector2(1.0, 0.06), Vector2(0.92, 0.16), Vector2(0.75, 0.36), Vector2(0.55, 0.60), Vector2(0.35, 0.80), Vector2(0.18, 0.93), Vector2(0.06, 0.99), Vector2(0.0, 1.0),
					Vector2(-0.03, 0.96), Vector2(-0.04, 0.85), Vector2(-0.04, -0.2)]:
				var at := c - inward * (q.x * wide)
				var skin := _skin_x(at.x, maxf(at.y, _at("foot", a.x))) if q.x > 0.0 else x
				band.append(Vector3(lerpf(skin, maxf(skin, x), 0.5) + q.y * reach, at.y, at.x))
			flare.append(band)
			if k >= 6 and k <= 46 and (k - 6) % 5 == 0 and bool(f[4]):
				var at := c - inward * (0.86 * wide)
				s.disc(Vector3(_skin_x(at.x, at.y) + reach * 0.22, at.y, at.x), Vector3(1, 0, 0), 0.011, 0.006, SOLID, Color("#c9ccd0"))
	s.grid(lip, SOLID, 0.4, Color("#141416"), Vector3(0.6, a.y, a.x), Callable(), -1.0)
	s.grid(well, SOLID, 0.0, Color("#0b0b0c"), Vector3(0.6, a.y, a.x), Callable(), -1.0)
	if not flare.is_empty():
		s.grid(flare, PART[f[2]], 1.0 if f[2] != "plastic" else 0.5, _ink(str(f[3]), job), Vector3(0.2, a.y - 0.1, a.x))


func _belly(s: Part) -> void:
	var foot := _at("foot", 0.0)
	var half := _at("wide", 0.0)
	var dark := Color("#0a0a0b")
	s.blob(Vector3(0, foot + 0.05, (_z0 + _z1) * 0.5), Vector3(half * 0.70, 0.045, (_z1 - _z0) * 0.5 - 0.22), 9.0, SOLID, 0.0, dark)
	s.blob(Vector3(0, foot + 0.045, (axles.x + axles.y) * 0.5), Vector3(half - 0.05, 0.035, (axles.y - axles.x) * 0.5 - radii.x - 0.06), 9.0, SOLID, 0.0, dark)
	for i in 2:
		var z := axles.x if i == 0 else axles.y
		s.tube(PackedVector3Array([Vector3(-_half_track + 0.1, radii[i], z), Vector3(_half_track - 0.1, radii[i], z)]), 0.032, SOLID, 0.1, Color("#151414"))


## The height of the car's top at (x, z).
func _roof(x: float, z: float) -> float:
	var ring := _half_ring(z, 0.0)
	for i in range(ring.size() - 1, 30, -1):
		if ring[i - 1].x >= absf(x):
			return lerpf(ring[i].y, ring[i - 1].y, (absf(x) - ring[i].x) / maxf(ring[i - 1].x - ring[i].x, 1e-5))
	return ring[30].y


# ---- what is drawn on it ----

func _ink(name: String, job: Dictionary) -> Color:
	if name.begins_with("$"):
		return Color(str(job.get(name.trim_prefix("$"), "#ff00ff")))
	return Color(name)


## One view of the car as three textures: ink, what, skin. The paint job's own drawing (`art`) goes on the
## bare paint, the car's own (gaps, glass, lamps) over it, the job's `over` last.
##
## Everything is in millimetres on the car: side (z, y), front and rear (x, y), top (x, z). One thing drawn is
##   {"p": an SVG path | "r": [x, y, w, h, corner] | "c": [x, y, radius] | "l": [x, y, x, y, ...] with "w" its width
##    | "t": words, "at": [x, y], "h": capital height},  "k" colour ("$name": the job's), "m" STUFF (paint),
##    "o" how solid (1), "w" on a shape: only its outline this wide
##   "mx": also at -x; "s": "L" or "R", that side only; "turn": degrees; "skew": degrees of slant; "font": "fat", "serif"
func _picture(view: String, job: Dictionary) -> Array[ImageTexture]:
	var body: Dictionary = spec["body"]
	var half := (float(body["half"]) + 0.05) * 1000.0
	var tall := (float(body["tall"]) + 0.05) * 1000.0
	var long := (_z1 - _z0 + 0.2) * 1000.0
	var from := (_z0 - 0.1) * 1000.0
	var size := Vector2(half * 2.0, tall)
	var place := "matrix(1 0 0 -1 %f %f)" % [half, tall]
	if view == "left" or view == "right":
		size = Vector2(long, tall)
		place = "matrix(1 0 0 -1 %f %f)" % [-from, tall]
	elif view == "top":
		size = Vector2(half * 2.0, long)
		place = "matrix(1 0 0 1 %f %f)" % [half, -from]
	var name := "side" if view in ["left", "right"] else view
	var things: Array = (job.get("art", {}) as Dictionary).get(name, []) + (spec["art"] as Dictionary).get(name, []) + (job.get("over", {}) as Dictionary).get(name, [])
	var base := Color(str(job["paint"])).to_html(false)
	var bare := "#ff0000" if job.get("finish", "") == "matt" else "#000000"
	var layers: Array[String] = ["", "", ""]
	for thing: Dictionary in things:
		if thing.has("s") and (thing["s"] == "L") != (view == "left"):
			continue
		if thing.has("if") and not job.has(thing["if"]):
			continue
		var stuff: Array = STUFF[thing.get("m", "paint")]
		var ink := "#" + _ink(str(thing.get("k", "#050506")), job).to_html(false)
		for flip: float in ([1.0, -1.0] if thing.get("mx", false) else [1.0]):
			for i in 3:
				var c: String = [ink, stuff[0], stuff[1]][i]
				if i == 0 and thing.get("m", "") in ["low", "high"] or c == "":
					continue
				if i == 2 and c == "#000000":
					c = bare if thing.get("m", "paint") == "paint" else c
				layers[i] += _svg_thing(thing, c, flip, view)
	var out: Array[ImageTexture] = []
	for i in 3:
		var back: String = ["#" + base, "#000080", bare][i]
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><rect width="%d" height="%d" fill="%s"/><g transform="%s">%s</g></svg>' % [
				size.x, size.y, size.x, size.y, size.x, size.y, back, place, layers[i]]
		var img := Image.new()
		var err := img.load_svg_from_string(svg, 1.0 / FINE)
		if err != OK:
			push_error("film_fleet: the %s picture does not draw (%s)" % [view, error_string(err)])
			img = Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.convert(Image.FORMAT_RGB8)
		img.generate_mipmaps()
		out.append(ImageTexture.create_from_image(img))
	return out


func _svg_thing(d: Dictionary, colour: String, flip: float, view: String) -> String:
	var style := 'fill="%s"' % colour
	if d.has("w"):
		style = 'fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="%s"' % [colour, d["w"], d.get("cap", "round")]
	if d.has("o"):
		style += ' opacity="%s"' % d["o"]
	var shape := ""
	if d.has("p"):
		shape = '<path d="%s" %s/>' % [d["p"], style]
	elif d.has("r"):
		var r: Array = d["r"]
		shape = '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" %s/>' % [r[0], r[1], r[2], r[3], r[4] if r.size() > 4 else 0, style]
	elif d.has("c"):
		shape = '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" %s/>' % [d["c"][0], d["c"][1], d["c"][2], d["c"][3] if (d["c"] as Array).size() > 3 else d["c"][2], style]
	elif d.has("l"):
		var pts := PackedStringArray()
		for v: float in d["l"]:
			pts.append(str(v))
		shape = '<polyline points="%s" %s/>' % [" ".join(pts), style]
	elif d.has("t"):
		# Read from outside the car: the right side's and the front's pictures are seen in a mirror.
		var seen := -1.0 if view in ["right", "front"] else 1.0
		var up := 1.0 if view != "top" else -1.0
		shape = '<g transform="translate(%s %s) rotate(%s) scale(%s %s) skewX(%s)"><path d="%s" fill-rule="nonzero" %s/></g>' % [
				float(d["at"][0]) * flip, d["at"][1], float(d.get("turn", 0.0)) * seen, seen * float(d.get("wide", 1.0)), up, -float(d.get("skew", 0.0)) * -1.0, _words(str(d["t"]), float(d["h"]), str(d.get("font", ""))), style]
		return shape
	if d.has("turn"):
		var c: Array = d.get("about", [0, 0])
		shape = '<g transform="rotate(%s %s %s)">%s</g>' % [d["turn"], c[0], c[1], shape]
	return '<g transform="scale(-1 1)">%s</g>' % shape if flip < 0.0 else shape


## Words as an SVG path, centred on (0, 0) in both directions, `tall` the height of a capital.
static func _words(text: String, tall: float, face: String) -> String:
	var font: Font = {"fat": FAT_FONT, "serif": SERIF}.get(face, FONT)
	var ts := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	line.add_string(text, font, 256)
	var out := ""
	var wide := 0.0
	var cap := 0.0
	for g: Dictionary in ts.shaped_text_get_glyphs(line.get_rid()):
		var outline := ts.font_get_glyph_contours(g["font_rid"], 256, g["index"])
		if outline.has("points"):
			var pts: PackedVector3Array = outline["points"]  # y runs down
			var start := 0
			for end: int in outline["contours"]:
				out += _outline(pts.slice(start, end + 1), wide + (g["offset"] as Vector2).x)
				start = end + 1
			for p in pts:
				cap = maxf(cap, -p.y)
		wide += float(g["advance"])
	var k := tall / maxf(cap, 1.0)
	# Scaled here so the caller's transform stays plain.
	var re := RegEx.create_from_string("-?[0-9]+\\.[0-9]+ -?[0-9]+\\.[0-9]+")
	var done := ""
	var at := 0
	for m in re.search_all(out):
		var xy := m.get_string().split(" ")
		done += out.substr(at, m.get_start() - at) + "%.2f %.2f" % [(float(xy[0]) - wide * 0.5) * k, (-float(xy[1]) - cap * 0.5) * k]
		at = m.get_end()
	return done + out.substr(at)


## One closed outline of a letter (z of a point: 1 on the line, 0 a conic's handle).
static func _outline(p: PackedVector3Array, x: float) -> String:
	var n := p.size()
	if n < 3:
		return ""
	var first := 0
	while first < n and p[first].z != TextServer.CONTOUR_CURVE_TAG_ON:
		first += 1
	if first == n:
		return ""
	var out := "M%.2f %.2f" % [p[first].x + x, p[first].y]
	var i := 1
	while i <= n:
		var a := p[(first + i) % n]
		if a.z == TextServer.CONTOUR_CURVE_TAG_ON:
			out += "L%.2f %.2f" % [a.x + x, a.y]
		elif a.z == TextServer.CONTOUR_CURVE_TAG_OFF_CUBIC:
			var b := p[(first + i + 1) % n]
			var c := p[(first + i + 2) % n]
			out += "C%.2f %.2f %.2f %.2f %.2f %.2f" % [a.x + x, a.y, b.x + x, b.y, c.x + x, c.y]
			i += 2
		else:
			var b := p[(first + i + 1) % n]
			var end := Vector2(b.x, b.y)
			if b.z == TextServer.CONTOUR_CURVE_TAG_OFF_CONIC:
				end = (Vector2(a.x, a.y) + end) * 0.5
			else:
				i += 1
			out += "Q%.2f %.2f %.2f %.2f" % [a.x + x, a.y, end.x + x, end.y]
		i += 1
	return out + "Z"


# ---- the solid pieces ----

## One piece: {"k": kind, "m": its stuff (PART), "g": gloss, "c": colour, "mx": both sides, ...} and by kind
##   blob   at, half, pow, turn (degrees)
##   tube   pts, r, open; disc, ring   at, dir, r, h
##   sweep  a profile [[y, out], ...] carried round a path [[x, z], ...] seen from above (right half; "mx" for both)
##   wing   at (its middle), half span, chord, thick, tilt (degrees), ends [height, depth]
##   sheet  rows of points, a panel facing away from `from`
##   round  a round lamp: at, dir, r, deep, c its light, g how bright, ring its colour
## A height of null lies on the car's top.
func _piece(s: Part, d: Dictionary, job: Dictionary) -> void:
	var stuff: int = PART[d.get("m", "plastic")]
	var gloss: float = d.get("g", 0.5)
	var ink := _ink(str(d.get("c", "#1b1c1f")), job)
	match str(d["k"]):
		"blob":
			var turn := _vec(d.get("turn", [0, 0, 0])) * PI / 180.0
			s.blob(_spot(d["at"]), _vec(d["half"]), float(d.get("pow", 4.0)), stuff, gloss, ink, turn)
		"tube":
			var line := PackedVector3Array()
			for p: Array in d["pts"]:
				line.append(_spot(p))
			s.tube(_smooth(line, int(d.get("steps", 6))), float(d["r"]), stuff, gloss, ink, d.get("open", false))
		"disc":
			s.disc(_spot(d["at"]), _vec(d["dir"]).normalized(), float(d["r"]), float(d.get("h", 0.004)), stuff, ink)
		"ring":
			s.ring(_spot(d["at"]), _vec(d["dir"]).normalized(), float(d["r"]), float(d["h"]), stuff, ink)
		"sweep":
			_sweep(s, d, stuff, gloss, ink)
		"wing":
			_wing(s, d, stuff, gloss, ink, job)
		"sheet":
			var rows: Array[PackedVector3Array] = []
			for r: Array in d["rows"]:
				var row := PackedVector3Array()
				for p: Array in r:
					row.append(_spot(p))
				rows.append(row)
			s.grid(rows, stuff, gloss, ink, _vec(d["from"]))
		"round":
			_round_lamp(s, d, gloss, ink)
		_:
			push_error("film_fleet: no such piece: %s" % d["k"])


func _spot(p: Array) -> Vector3:
	if p[1] == null:
		return Vector3(p[0], _roof(p[0], p[2]) + (float(p[3]) if p.size() > 3 else 0.0), p[2])
	return Vector3(p[0], p[1], p[2])


static func _smooth(line: PackedVector3Array, steps: int) -> PackedVector3Array:
	if line.size() < 3 or steps < 2:
		return line
	var out := PackedVector3Array()
	for i in line.size() - 1:
		for k in steps:
			out.append(line[i].cubic_interpolate(line[i + 1], line[maxi(i - 1, 0)], line[mini(i + 2, line.size() - 1)], float(k) / steps))
	out.append(line[line.size() - 1])
	return out


func _sweep(s: Part, d: Dictionary, stuff: int, gloss: float, ink: Color) -> void:
	var pts := PackedVector3Array()
	for p: Array in d["path"]:
		pts.append(Vector3(p[0], p[2] if p.size() > 2 else 0.0, p[1]))
	pts = _smooth(pts, int(d.get("steps", 6)))
	var rows: Array[PackedVector3Array] = []
	var mid := _vec(d.get("from", [0, 0.4, 0]))
	for i in pts.size():
		var along := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
		if i == 0 and absf(pts[0].x) < 0.001:
			along = Vector3(1, 0, 0)
		var out := Vector3(-along.z, 0, along.x).normalized()
		if out.dot(pts[i] - mid) < 0.0:
			out = -out
		var row := PackedVector3Array()
		for q: Array in d["prof"]:
			row.append(pts[i] + out * float(q[1]) + Vector3(0, q[0], 0))
		rows.append(row)
	s.grid(rows, stuff, gloss, ink, mid)


func _wing(s: Part, d: Dictionary, stuff: int, gloss: float, ink: Color, job: Dictionary) -> void:
	var at := _vec(d["at"])
	var half: float = d["half"]
	var chord: float = d["chord"]
	var thick: float = d["thick"]
	var tilt := deg_to_rad(float(d.get("tilt", 6.0)))
	var rows: Array[PackedVector3Array] = []
	for i in 25:
		var x := lerpf(-half, half, i / 24.0)
		var row := PackedVector3Array()
		var dip := float(d.get("dip", 0.0)) * (1.0 - pow(absf(x) / half, 2.0))
		for k in 25:
			var a := TAU * k / 24.0
			var c := cos(a) * 0.5  # -0.5 leading, 0.5 trailing
			var h := sin(a) * thick * 0.5 * (1.0 - 0.55 * (c + 0.5)) - thick * 0.8 * (1.0 - 4.0 * c * c) * 0.5
			row.append(at + Vector3(x, h * cos(tilt) + c * chord * sin(tilt) - dip, c * chord * cos(tilt) - h * sin(tilt)))
		rows.append(row)
	s.grid(rows, stuff, gloss, ink, at)
	if d.has("ends"):
		for x: float in [-half, half]:
			s.blob(at + Vector3(x, -0.01, 0.01), Vector3(0.0045, float(d["ends"][0]) * 0.5, float(d["ends"][1]) * 0.5), 12.0, PART[d.get("end_m", d.get("m", "plastic"))], gloss, _ink(str(d.get("end_c", d.get("c", "#1b1c1f"))), job), Vector3(tilt * 0.5, 0, 0))


func _round_lamp(s: Part, d: Dictionary, bright: float, light: Color) -> void:
	var at := _spot(d["at"])
	var axis := _vec(d["dir"]).normalized()
	var r: float = d["r"]
	var deep: float = d.get("deep", 0.3)
	var b := s._around(axis)
	var bowl: Array[PackedVector3Array] = []
	for i in 13:
		var t := i / 12.0
		var row := PackedVector3Array()
		for k in 41:
			var a := TAU * k / 40.0
			row.append(at + b * Vector3(cos(a) * r * t, sin(a) * r * t, r * deep * (1.0 - t * t)))
		bowl.append(row)
	var first := s.col.size()
	s.grid(bowl, LAMP, bright, light, at - axis * r * 2.0)
	# The bulb, the reflector's rings round it, the dark edge.
	for i in 13:
		var shade: float = [1.25, 1.15, 0.62, 0.55, 0.66, 0.60, 0.72, 0.66, 0.78, 0.74, 0.62, 0.40, 0.22][i]
		for k in 41:
			s.col[first + i * 41 + k] = Color(light.r * shade, light.g * shade, light.b * shade)
	s.ring(at, axis, r + float(d.get("rim", 0.008)) * 0.6, float(d.get("rim", 0.008)), PART[d.get("ring_m", "chrome")], Color(str(d.get("ring", "#d5d8dc"))))


## The number plates: "plate" of the paint job on the places of `plates` ([y, z, lean in degrees] front and rear).
func _plates(job: Dictionary) -> void:
	var words := str(job.get("plate", PLATE_TEXT))
	var s := Part.new()
	for i in 2:
		var where: Variant = spec["plates"][i]
		if where == null:
			continue
		var dir := -1.0 if i == 0 else 1.0
		var at := Vector3(0, where[0], where[1])
		var lean := deg_to_rad(float(where[2])) * -dir
		var b := Basis.from_euler(Vector3(lean, 0, 0))
		s.blob(at, Vector3(0.268, 0.064, 0.007), 14.0, PLASTIC, 0.6, Color("#141517"), Vector3(lean, 0, 0))
		s.blob(at + b * Vector3(0, 0, dir * 0.004), Vector3(0.260, 0.057, 0.006), 20.0, SOLID, 0.5, Color("#dfe0dc"), Vector3(lean, 0, 0))
		s.blob(at + b * Vector3(-0.2385 * dir, 0, dir * 0.0044), Vector3(0.0205, 0.0545, 0.006), 14.0, SOLID, 0.5, Color("#123c9c"), Vector3(lean, 0, 0))
		var yaw := PI if i == 0 else 0.0
		var tip := -lean if i == 0 else lean
		_text(words, 0.070, at + b * Vector3(0.020 * dir, 0, dir * 0.0098), yaw, tip, Color("#0d0d10"), minf(0.79, 6.4 / words.length()))
		_text("PL", 0.022, at + b * Vector3(-0.2385 * dir, -0.028, dir * 0.0102), yaw, tip, Color("#e8e8e4"), 1.0)
	_add(s)


# ---- wheels ----

func _road_wheel(front: bool, side: float, job: Dictionary) -> void:
	var i := 0 if front else 1
	var w: Dictionary = spec["wheels"]
	var hub := Node3D.new()
	hub.position = Vector3(side * tracks[i], radii[i], axles[i])
	_ride.add_child(hub)
	# Stance: the wheel's top leans in.
	var lean := Node3D.new()
	lean.rotation.z = side * deg_to_rad(float(w.get("camber", [0, 0])[i]))
	hub.add_child(lean)
	var spin := Node3D.new()
	lean.add_child(spin)
	_hubs.append(hub)
	_wheels.append(spin)
	var r := radii[i]
	var rim: float = w["rim_r"][i]
	var half: float = w["wide"][i] * 0.5
	var lip: float = w["lip"][i]
	var bulge := float(w.get("bulge", 0.010))
	var wall := r - rim
	var tyre := Part.new()
	tyre.mirror = side
	var inner: Array[Vector2] = [Vector2(-half + 0.01, rim - 0.02), Vector2(-half - bulge * 0.6, rim + wall * 0.3), Vector2(-half - bulge, rim + wall * 0.55), Vector2(-half, r - 0.018), Vector2(-half + 0.012, r - 0.005), Vector2(-half + 0.026, r - 0.001)]
	var tread: Array[Vector2] = []
	for k in 7:
		var q := k / 6.0 * 2.0 - 1.0
		tread.append(Vector2(q * (half - 0.026), r + 0.0008 - 0.0018 * q * q))
	var face: Array[Vector2] = [Vector2(half - 0.026, r - 0.001), Vector2(half - 0.012, r - 0.005), Vector2(half, r - 0.018), Vector2(half + bulge * 0.8, rim + wall * 0.68), Vector2(half + bulge, rim + wall * 0.50), Vector2(half + bulge * 0.8, rim + wall * 0.30),
			Vector2(half + 0.001, rim + wall * 0.12), Vector2(half - 0.006, rim + 0.002)]
	for prof: Array[Vector2] in [inner, tread, face]:
		tyre.lathe(prof, 80, TYRE, Color("#343437"), prof == tread)
	var metal := Part.new()
	metal.mirror = side
	var edge := half - 0.004
	metal.lathe([Vector2(edge - 0.004, rim + 0.004), Vector2(edge + 0.004, rim + 0.003), Vector2(edge + 0.007, rim - 0.001), Vector2(edge + 0.003, rim - 0.005), Vector2(edge - 0.008, rim - 0.009),
			Vector2(edge - lip * 0.5, rim - 0.011), Vector2(edge - lip, rim - 0.015)], 80, CHROME if job.get("lip", "chrome") == "chrome" else PAINT, Color("#c4c7cc") if job.get("lip", "chrome") == "chrome" else Color(str(job["lip"])))
	var f := rim - 0.014
	var deep := edge - lip
	var hat := float(w.get("dish", [0.02, 0.02])[i])  # the hub stands this much proud of the rim's edge of the face
	var dome: Array[Vector2] = []
	for k in 11:
		var t := 1.0 - k / 10.0
		dome.append(Vector2(deep + hat * (1.0 - t * t), f * t))
	metal.lathe(dome, 80, RIM, Color.WHITE)
	for p: Part in [tyre, metal]:
		var mi := MeshInstance3D.new()
		mi.mesh = p.mesh()
		mi.material_override = _mat
		mi.set_instance_shader_parameter(&"rim_r", f)
		mi.set_instance_shader_parameter(&"tyre_r", r)
		spin.add_child(mi)


# ---- on set ----

func _tail_smears() -> void:
	_add_smears()
	for node in _ride.get_children():
		var mi := node as MeshInstance3D
		if mi != null and mi.material_override == _smear:
			mi.position.x = signf(mi.position.x) * float(spec.get("tail_x", 0.65))
			mi.position.z += _z1 - 2.07


func pose_wipers(_t: float) -> void:
	pass  # parked


## One read of each street mesh does for every filmed car.
func _read_road(city: Node) -> void:
	_read_at = global_position
	_tris = _road_cells
	var here := Rect2(global_position.x - READ_ROAD, global_position.z - READ_ROAD, READ_ROAD * 2.0, READ_ROAD * 2.0)
	for node: Node in city.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or _road_read.has(mi.get_instance_id()) or not mi.is_visible_in_tree():
			continue
		var place := mi.global_transform
		var box := place * mi.get_aabb()
		if not here.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)):
			continue
		var mat := mi.get_active_material(0) as ShaderMaterial
		if mat == null or mat.shader == null or not mat.shader.resource_path.ends_with("ground.gdshader"):
			continue
		_road_read[mi.get_instance_id()] = true
		var faces := mi.mesh.get_faces()
		for k in range(0, faces.size(), 3):
			var t := PackedVector3Array([place * faces[k], place * faces[k + 1], place * faces[k + 2]])
			var lo := Vector2(minf(t[0].x, minf(t[1].x, t[2].x)), minf(t[0].z, minf(t[1].z, t[2].z)))
			var hi := Vector2(maxf(t[0].x, maxf(t[1].x, t[2].x)), maxf(t[0].z, maxf(t[1].z, t[2].z)))
			if (hi - lo).x > 400.0 or (hi - lo).y > 400.0:
				continue
			for cx in range(floori(lo.x / 2.0), floori(hi.x / 2.0) + 1):
				for cz in range(floori(lo.y / 2.0), floori(hi.y / 2.0) + 1):
					var key := Vector2i(cx, cz)
					var cell: PackedVector3Array = _road_cells.get(key, PackedVector3Array())
					cell.append_array(t)
					_road_cells[key] = cell


## The first car of the set keeps the screen's copy of the post pass for all of them (film_car.gd `_keep_dry`).
# WORKAROUND(arch): TD-54, the mirror cannot tell a car from the street under it.
func _keep_dry() -> void:
	if _fleet.is_empty() or _fleet[0] != self:
		return
	if _post == null:
		var game := get_tree().current_scene
		_post = game.get("post_mat") as ShaderMaterial if game != null else null
		if _post == null:
			return
		var code := _post.shader.code
		if not code.contains(MIRROR_TEST) or not code.contains(BEFORE_SKY):
			push_error("film_fleet: post.gdshader's lines have changed; the cars cast no contact shadow")
			return
		if not code.contains("fleet_from_world"):
			var dry := Shader.new()
			dry.code = code.replace(BEFORE_SKY, FLEET_CONTACT + BEFORE_SKY).replace(MIRROR_TEST, FLEET_DRY + MIRROR_TEST) \
					.replace("void fragment() {", "uniform int fleet_n = 0;\nuniform mat4 fleet_from_world[%d];\nuniform vec4 fleet_wheels[%d];\nvoid fragment() {" % [MOST, MOST])
			_post.shader = dry
	var back: Array[Projection] = []
	var wheels: Array[Vector4] = []
	for car in _fleet.slice(0, MOST):
		if car.is_visible_in_tree():
			back.append(Projection((car._ride as Node3D).global_transform.affine_inverse()))
			wheels.append(Vector4(car.axles.x, car.axles.y, car._half_track, car.radii.y))
	_post.set_shader_parameter(&"fleet_n", back.size())
	while back.size() < MOST:
		back.append(Projection.IDENTITY)
		wheels.append(Vector4.ZERO)
	_post.set_shader_parameter(&"fleet_from_world", back)
	_post.set_shader_parameter(&"fleet_wheels", wheels)
