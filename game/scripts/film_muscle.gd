extends Node3D
## The 1973 Colonnade coupe for reel rigs and --film-muscle. Metres, front -Z.
## The fenders, arches, hood and deck share the same longitudinal sections. The left
## door and its frameless glass swing together about the front edge of the opening.

const FilmCar := preload("res://scripts/film_car.gd")
const Release := preload("res://scripts/release.gd")

const PAINT := Color("#a0acb9")
const WHEELBASE := 2.84
const AXLES := [-1.42, 1.42]
const TRACK := 0.825
const RADIUS := 0.362
const ARCH_WIDTH := 0.445
const ROCKER := 0.245
const END := 2.56
const SHOULDER := 0.82
const BUMPER_REACH := 2.727
const DOOR_FRONT := -0.93
const DOOR_BACK := 0.58
const DOOR_HINGE := Vector3(-0.917, 0.0, DOOR_FRONT)
const ROOF_FRONT := -0.38
const ROOF_BACK := 0.59
const DECK := 1.46

const BELT: Array[Vector2] = [
	Vector2(-END, 0.820), Vector2(-2.32, 0.842), Vector2(-1.53, 0.861),
	Vector2(DOOR_FRONT, 0.836), Vector2(0.32, 0.834), Vector2(1.19, 0.905),
	Vector2(1.62, 0.896), Vector2(2.29, 0.839), Vector2(END, 0.806),
]
const WIDTH: Array[Vector2] = [
	Vector2(-END, 0.929), Vector2(-2.31, 0.963), Vector2(-1.51, 1.034),
	Vector2(-0.88, 0.947), Vector2(0.27, 0.934), Vector2(1.40, 1.043),
	Vector2(1.98, 1.007), Vector2(2.34, 0.970), Vector2(END, 0.935),
]

const CHROME_SHADER := """shader_type spatial;
void fragment() {
	vec3 reflection = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, normalize(NORMAL));
	float horizon = exp(-abs(reflection.y - 0.10) * 13.0);
	float sky = smoothstep(0.20, 0.83, reflection.y);
	ALBEDO = vec3(0.82, 0.85, 0.88);
	METALLIC = 0.86;
	ROUGHNESS = 0.13;
	// A little sky and horizon in scenes lit without a reflection probe.
	EMISSION = vec3(0.83, 0.90, 1.0) * (0.021 + 0.15 * horizon + 0.062 * sky);
}
"""

const LENS_SHADER := """shader_type spatial;
global uniform float lights_on;
uniform vec4 lens : source_color;
uniform vec4 light_color : source_color;
uniform float energy = 1.0;
uniform float brake = 0.0;
uniform float studio = 0.0;
varying vec2 at;
void vertex() { at = VERTEX.xy; }
void fragment() {
	float flutes = mix(0.88, 1.0, sin(at.x * 760.0) * 0.5 + 0.5);
	float rings = mix(0.90, 1.0, sin(at.y * 520.0) * 0.5 + 0.5);
	float fine = 1.0 - smoothstep(0.001, 0.004, max(fwidth(at.x), fwidth(at.y)));
	float glass = mix(0.93, flutes * rings, fine);
	ALBEDO = lens.rgb * glass;
	ROUGHNESS = 0.19;
	EMISSION = light_color.rgb * glass * max(lights_on, studio) * (energy + brake);
}
"""

const WHEEL_SHADER := """shader_type spatial;
uniform float blur = 0.0;
varying vec2 at;
void vertex() { at = VERTEX.yz; }
void fragment() {
	float radius = length(at);
	float angle = atan(at.y, at.x);
	float core = 0.0;
	float bevel = 0.0;
	float pixel = clamp(fwidth(radius), 0.0005, 0.006);
	// Five oval slots in the dish. The chrome lip and centre cap are modelled.
	for (int i = 0; i < 9; i++) {
		float sample_angle = angle + (float(i) / 8.0 - 0.5) * blur;
		float sector = (fract(sample_angle * 0.7957747 + 0.5) - 0.5) * 1.256637;
		vec2 hole = vec2((radius - 0.135) / 0.032, sector / 0.34);
		float edge = length(hole) + 0.10 * hole.x * abs(hole.y);
		core += 1.0 - smoothstep(0.86 - pixel * 28.0, 0.86 + pixel * 28.0, edge);
		bevel += 1.0 - smoothstep(1.01 - pixel * 28.0, 1.01 + pixel * 28.0, edge);
	}
	core /= 9.0;
	bevel /= 9.0;
	ALBEDO = mix(mix(vec3(0.80, 0.83, 0.87), vec3(0.40, 0.45, 0.50), bevel),
			vec3(0.008, 0.009, 0.012), core);
	METALLIC = 0.84 * (1.0 - core);
	ROUGHNESS = mix(0.16, 0.74, core);
	EMISSION = vec3(0.052, 0.060, 0.067) * (1.0 - bevel);
}
"""

const GRILLE_SHADER := """shader_type spatial;
varying vec2 at;
void vertex() { at = VERTEX.xy; }
void fragment() {
	vec2 cells = abs(fract(at * vec2(37.0, 69.0)) - 0.5);
	vec2 fade = clamp(fwidth(at) * vec2(37.0, 69.0), vec2(0.02), vec2(0.4));
	vec2 ribs = smoothstep(vec2(0.43) - fade, vec2(0.43) + fade, cells);
	ALBEDO = mix(vec3(0.012, 0.015, 0.019), vec3(0.25, 0.29, 0.33), max(ribs.x, ribs.y));
	METALLIC = max(ribs.x, ribs.y) * 0.75;
	ROUGHNESS = 0.4;
}
"""

var _paint: StandardMaterial3D
var _glass: StandardMaterial3D
var _chrome: ShaderMaterial
var _rubber: StandardMaterial3D
var _head: ShaderMaterial
var _tail: ShaderMaterial
var _amber: ShaderMaterial
var _smear: ShaderMaterial
var _dish: ShaderMaterial
var _door: Node3D
var _steering: Array[Node3D] = []
var _wheels: Array[Node3D] = []
var _was := Vector3.INF
var _yaw := 0.0
var _spin := 0.0
var _steer := 0.0


static func make(paint: Color, glow := 1.0) -> Node3D:
	var car := new()
	car.name = "FilmMuscle"
	car._build(paint, glow)
	for arg: String in Release.game_args():
		if arg.begins_with("--film-tint="):
			car.set_tint(float(arg.trim_prefix("--film-tint=")))
	return car


func set_paint(paint: Color, glow: float) -> void:
	_paint.albedo_color = paint
	_paint.emission = paint
	_paint.emission_energy_multiplier = 0.028 * maxf(glow, 0.0)


func set_tint(amount: float) -> void:
	var tint := clampf(amount, 0.0, 1.0)
	_glass.albedo_color = Color(0.15, 0.22, 0.30, 0.29).lerp(Color(0.035, 0.055, 0.082, 1.0), tint)


func set_brake(amount: float) -> void:
	var brake := clampf(amount, 0.0, 1.0)
	_tail.set_shader_parameter("brake", brake * 2.1)
	_smear.set_shader_parameter("brake", brake)


## Still photography can set its own lamps and wet road without changing the world's uniforms.
func set_studio(water: float) -> void:
	for lamp: ShaderMaterial in [_head, _tail, _amber, _smear]:
		lamp.set_shader_parameter("studio", 1.0)
	_smear.set_shader_parameter("studio_wet", clampf(water, 0.0, 1.0))


func set_door(amount: float) -> void:
	_door.rotation.y = -deg_to_rad(66.0) * clampf(amount, 0.0, 1.0)


## The actor can take hold of the same latch as the door swings.
func door_handle() -> Vector3:
	var at := Vector3(-_flank(0.41, 0.765) - 0.018, 0.765, 0.41)
	return _door.transform * (at - DOOR_HINGE)


## A static shutter and steering pose, like film_car.gd. Blur is in radians.
func pose_wheels(blur: float, steer: float) -> void:
	set_process(false)
	_show_wheels(blur, steer)


func _process(dt: float) -> void:
	if _was != Vector3.INF and dt > 0.0 and global_position.distance_to(_was) < 20.0:
		var way := (global_position - _was).dot(-global_basis.z.normalized())
		var bend := wrapf(global_rotation.y - _yaw, -PI, PI)
		var turn := clampf(way / RADIUS, -12.0 * dt, 12.0 * dt)
		var steer := 0.0
		if absf(way) > 0.001:
			steer = clampf(atan(bend * WHEELBASE / way), -0.5, 0.5)
		_spin = wrapf(_spin - turn, -PI, PI)
		_steer = lerpf(_steer, steer, 1.0 - exp(-dt * 8.0))
		_show_wheels(turn * 0.5, _steer)
	_was = global_position
	_yaw = global_rotation.y


func _show_wheels(blur: float, steer: float) -> void:
	for hub in _steering:
		hub.rotation.y = steer
	for wheel in _wheels:
		wheel.rotation.x = _spin
	_dish.set_shader_parameter("blur", clampf(absf(blur), 0.0, TAU / 5.0))


func _build(paint: Color, glow: float) -> void:
	_paint = _material(paint, 0.56, 0.25)
	_paint.clearcoat_enabled = true
	_paint.clearcoat = 0.66
	_paint.clearcoat_roughness = 0.16
	_paint.emission_enabled = true
	set_paint(paint, glow)
	_glass = _material(Color.WHITE, 0.12, 0.14)
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass.render_priority = 1
	set_tint(0.58)
	_chrome = _shader(CHROME_SHADER)
	_rubber = _material(Color("#18191c"), 0.0, 0.88)
	_head = _lens(Color("#cccaba"), Color("#fff2d6"), 1.85)
	_tail = _lens(Color("#911b16"), Color("#ff3322"), 0.95)
	_amber = _lens(Color("#b36723"), Color("#ff9935"), 0.42)
	_dish = _shader(WHEEL_SHADER)
	_shell()
	_cabin()
	_details()
	_reflections()
	for i in AXLES.size():
		for side: float in [-1.0, 1.0]:
			_wheel(AXLES[i], side, i == 0)


static func _material(color: Color, metal: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metal
	mat.roughness = rough
	return mat


static func _shader(code: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = code
	return mat


static func _lens(color: Color, emits: Color, energy: float) -> ShaderMaterial:
	var mat := _shader(LENS_SHADER)
	mat.set_shader_parameter("lens", color)
	mat.set_shader_parameter("light_color", emits)
	mat.set_shader_parameter("energy", energy)
	return mat


static func _mesh(parent: Node3D, label: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = label
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _add(parent: Node3D, label: String, part: FilmCar.Part, mat: Material) -> MeshInstance3D:
	return _mesh(parent, label, part.mesh(), mat)


static func _belt(z: float) -> float:
	return FilmCar._curve(BELT, z)


## The shoulder turns in at the crease. Separate front and rear swells die into the door.
static func _flank(z: float, y: float) -> float:
	var u := clampf((y - ROCKER) / (_belt(z) - ROCKER), 0.0, 1.0)
	return FilmCar._curve(WIDTH, z) - 0.095 * pow(1.0 - u, 2.8) - 0.39 * maxf(u - SHOULDER, 0.0)


static func _rake(p: Vector3) -> Vector3:
	var end := smoothstep(2.25, END, absf(p.z))
	p.z -= signf(p.z) * end * 0.046 * pow(absf(p.x) / 0.93, 4.0)
	return p


static func _stations(from: float, to: float, arch: bool) -> PackedFloat32Array:
	var zs := PackedFloat32Array()
	var steps := ceili((to - from) / 0.085)
	for i in steps + 1:
		zs.append(lerpf(from, to, float(i) / steps))
	if arch:
		for axle: float in AXLES:
			for i in 21:
				var z := axle - cos(PI * i / 20.0) * ARCH_WIDTH
				if z > from and z < to:
					zs.append(z)
	zs.sort()
	return zs


static func _arch_floor(z: float) -> float:
	for axle: float in AXLES:
		var t := (z - axle) / ARCH_WIDTH
		if absf(t) < 1.0:
			return ROCKER + 0.513 * sqrt(1.0 - t * t)
	return ROCKER


func _side(part: FilmCar.Part, from: float, to: float, arches: bool, y_low := ROCKER) -> void:
	var lower: Array[PackedVector3Array] = []
	var upper: Array[PackedVector3Array] = []
	for z in _stations(from, to, arches):
		var foot := _arch_floor(z) if arches else y_low
		var crease := maxf(foot, lerpf(ROCKER, _belt(z), SHOULDER))
		var flank := PackedVector3Array()
		var shoulder := PackedVector3Array()
		for j in 8:
			var side_y := lerpf(foot, crease, j / 7.0)
			var top_y := lerpf(crease, _belt(z), j / 7.0)
			flank.append(Vector3(_flank(z, side_y), side_y, z))
			shoulder.append(Vector3(_flank(z, top_y), top_y, z))
		lower.append(flank)
		upper.append(shoulder)
	for rows: Array[PackedVector3Array] in [lower, upper]:
		part.grid(rows, 0, 0.0, Color.WHITE, Vector3(0.0, 0.55, 0.0), _rake)


static func _deck_y(z: float, u: float, hood: bool) -> float:
	var belt := _belt(z)
	var across := absf(u)
	if not hood:
		return belt + 0.036 * (1.0 - pow(across, 4.0))
	var t := inverse_lerp(-END, DOOR_FRONT, z)
	var flat := lerpf(0.842, _belt(DOOR_FRONT) + 0.036, t)
	var pressing := 0.013 * sin(PI * t) * (1.0 - smoothstep(0.51, 0.58, across))
	var hood_y := lerpf(flat + pressing, belt, smoothstep(0.69, 1.0, across))
	var cowl_y := belt + 0.036 * (1.0 - pow(across, 4.0))
	return lerpf(hood_y, cowl_y, smoothstep(0.92, 1.0, t))


func _deck(part: FilmCar.Part, from: float, to: float, hood: bool) -> void:
	var rows: Array[PackedVector3Array] = []
	for z in _stations(from, to, false):
		var row := PackedVector3Array()
		for i in 49:
			var u := (i - 24) / 24.0
			row.append(Vector3(u * _flank(z, _belt(z)), _deck_y(z, u, hood), z))
		rows.append(row)
	part.grid(rows, 0, 0.0, Color.WHITE, Vector3(0.0, 0.36, 0.0), _rake)


func _shell() -> void:
	var body := FilmCar.Part.new()
	var wells := FilmCar.Part.new()
	var bright := FilmCar.Part.new()
	var tail_panel := FilmCar.Part.new()
	for side: float in [-1.0, 1.0]:
		body.mirror = side
		wells.mirror = side
		bright.mirror = side
		_side(body, -END, DOOR_FRONT - 0.005, true)
		_side(body, DOOR_BACK + 0.005, END, true)
		for axle: float in AXLES:
			var lip := PackedVector3Array()
			var inside := PackedVector3Array()
			for i in 25:
				var a := PI * i / 24.0
				var z := axle - ARCH_WIDTH * cos(a)
				var y := _arch_floor(z)
				var x := _flank(z, y)
				lip.append(Vector3(x + 0.002, y + 0.002, z))
				inside.append(Vector3(x - 0.24, y - 0.02, z))
			bright.tube(lip, 0.007, 0, 0.0, Color.WHITE)
			wells.grid([lip, inside], 0, 0.0, Color.WHITE, Vector3(0.80, 0.94, axle))
		var sill := PackedVector3Array()
		for z: float in [DOOR_FRONT - 0.04, -0.6, 0.0, 0.4, DOOR_BACK + 0.04]:
			sill.append(Vector3(_flank(z, ROCKER) - 0.007, ROCKER + 0.005, z))
		bright.tube(sill, 0.011, 0, 0.0, Color.WHITE)
	body.mirror = 1.0
	_deck(body, -END, DOOR_FRONT, true)
	_deck(body, DECK, END, false)
	var nose: Array[PackedVector3Array] = []
	for j in 13:
		var height := j / 12.0
		var y := lerpf(ROCKER, _belt(-END), height)
		var row := PackedVector3Array()
		for i in 49:
			var u := (i - 24) / 24.0
			row.append(Vector3(_flank(-END, y) * u, lerpf(y, _deck_y(-END, u, true), pow(height, 24.0)), -END))
		nose.append(row)
	body.grid(nose, 0, 0.0, Color.WHITE, Vector3(0.0, 0.50, 0.0), _rake)
	_tail_recess(body, tail_panel)
	_add(self, "LoftedBody", body, _paint)
	_add(self, "RecessedTailPanel", tail_panel, _material(Color("#303841"), 0.32, 0.43))
	_add(self, "Wheelhouses", wells, _rubber)
	_add(self, "ArchAndSillTrim", bright, _chrome)
	var floor := FilmCar.Part.new()
	floor.blob(Vector3(0.0, 0.267, 0.03), Vector3(0.77, 0.045, 2.22), 5.0, 0, 0.0, Color.WHITE)
	_add(self, "Floorpan", floor, _rubber)


## Each row follows the outer skin or one edge of the inset. Split the sheet at
## the inset floor so the painted overhang and shadowed panel meet at the bevel.
func _tail_recess(body: FilmCar.Part, panel: FilmCar.Part) -> void:
	var rows: Array[PackedVector3Array] = []
	var heights := [ROCKER, 0.427, 0.510, 0.548, 0.750, 0.778, _belt(END)]
	for j in heights.size():
		var y: float = heights[j]
		var width := _flank(END, y)
		var row := PackedVector3Array()
		for i in 49:
			var u := (i - 24) / 24.0
			var inner := absf(u) <= 0.875
			var depth := 0.076 if j in [3, 4] and inner else 0.0
			var crown := _deck_y(END, u, false) - _belt(END) if j == heights.size() - 1 else 0.0
			var point := _rake(Vector3(u * width, y + crown, END))
			point.z -= depth
			row.append(point)
		rows.append(row)
	var inside := Vector3(0.0, 0.64, 2.25)
	body.grid(rows.slice(0, 4), 0, 0.0, Color.WHITE, inside)
	body.grid(rows.slice(4), 0, 0.0, Color.WHITE, inside)
	body.grid([rows[3].slice(0, 4), rows[4].slice(0, 4)], 0, 0.0, Color.WHITE, inside)
	body.grid([rows[3].slice(45), rows[4].slice(45)], 0, 0.0, Color.WHITE, inside)
	panel.grid([rows[3].slice(3, 46), rows[4].slice(3, 46)], 0, 0.0, Color.WHITE, inside)


static func _roof_x(z: float) -> float:
	return lerpf(0.645, 0.59, smoothstep(0.18, 0.68, z))


static func _roof_y(x: float, z: float) -> float:
	return 1.37 - 0.035 * pow(x / _roof_x(z), 2.0) - 0.013 * pow((z - 0.08) / 0.54, 4.0)


static func _side_point(z: float, y: float) -> Vector3:
	var base := _belt(z)
	var rail := clampf(z, ROOF_FRONT, ROOF_BACK)
	var u := clampf((y - base) / (_roof_y(_roof_x(rail), rail) - base), 0.0, 1.0)
	return Vector3(_flank(z, base) - u * (_flank(z, base) - _roof_x(rail)) + 0.021 * sin(PI * u), y, z)


## A side-glass patch in (z, y), sampled into the curved shoulder and roof rail.
func _side_patch(part: FilmCar.Part, corners: Array[Vector2]) -> PackedVector3Array:
	var rows: Array[PackedVector3Array] = []
	for i in 9:
		var t := i / 8.0
		var a := corners[0].lerp(corners[3], t)
		var b := corners[1].lerp(corners[2], t)
		var row := PackedVector3Array()
		for j in 13:
			var q := a.lerp(b, j / 12.0)
			row.append(_side_point(q.x, q.y))
		rows.append(row)
	part.grid(rows, 0, 0.0, Color.WHITE, Vector3(0.0, 1.04, 0.0))
	var border := PackedVector3Array()
	border.append_array(rows[0])
	for i in range(1, rows.size()):
		border.append(rows[i][-1])
	for i in range(rows[-1].size() - 2, -1, -1):
		border.append(rows[-1][i])
	for i in range(rows.size() - 2, -1, -1):
		border.append(rows[i][0])
	return border


func _cabin() -> void:
	var roof := FilmCar.Part.new()
	var glass := FilmCar.Part.new()
	var bright := FilmCar.Part.new()
	var rows: Array[PackedVector3Array] = []
	for z in _stations(ROOF_FRONT, ROOF_BACK, false):
		var row := PackedVector3Array()
		for i in 19:
			var x := _roof_x(z) * (i - 9.0) / 9.0
			row.append(Vector3(x, _roof_y(x, z), z))
		rows.append(row)
	roof.grid(rows, 0, 0.0, Color.WHITE, Vector3(0.0, 0.90, 0.0))
	_screen(glass, bright, DOOR_FRONT, ROOF_FRONT)
	_screen(glass, bright, DECK, ROOF_BACK)
	for side: float in [-1.0, 1.0]:
		glass.mirror = side
		roof.mirror = side
		bright.mirror = side
		var front_base := Vector2(DOOR_FRONT, _belt(DOOR_FRONT))
		var header := Vector2(ROOF_FRONT, _roof_y(_roof_x(ROOF_FRONT), ROOF_FRONT))
		var rear_header := Vector2(ROOF_BACK, _roof_y(_roof_x(ROOF_BACK), ROOF_BACK))
		var rear_base := Vector2(DECK, _belt(DECK))
		# A and B pillars and the wide sail panel around the inset quarter window.
		_side_patch(roof, [front_base, Vector2(-0.844, 0.858),
				Vector2(-0.324, 1.303), header])
		var header_rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for i in 17:
			var z := lerpf(-0.324, 0.485, i / 16.0)
			header_rows[0].append(_side_point(z, lerpf(1.303, 1.332, i / 16.0)))
			header_rows[1].append(Vector3(_roof_x(z), _roof_y(_roof_x(z), z), z))
		roof.grid(header_rows, 0, 0.0, Color.WHITE, Vector3(0.0, 1.18, 0.0))
		_side_patch(roof, [Vector2(0.52, 0.843), Vector2(0.622, 0.858),
				Vector2(0.582, 1.301), Vector2(0.485, 1.332)])
		var quarter_tip := Vector2(1.205, _belt(1.205) + 0.018)
		var quarter := _side_patch(glass, [Vector2(0.622, 0.858), quarter_tip,
				Vector2(0.674, 1.239), Vector2(0.582, 1.301)])
		bright.tube(quarter, 0.011, 0, 0.0, Color.WHITE)
		_side_patch(roof, [Vector2(0.585, _belt(0.585)), rear_base,
				quarter_tip, Vector2(0.622, 0.858)])
		_side_patch(roof, [rear_base, rear_header, Vector2(0.674, 1.239), quarter_tip])
		_side_patch(roof, [Vector2(0.582, 1.301), Vector2(0.674, 1.239), rear_header,
				Vector2(0.485, 1.332)])
		var drip := PackedVector3Array()
		for z in _stations(ROOF_FRONT, ROOF_BACK, false):
			drip.append(Vector3(_roof_x(z), _roof_y(_roof_x(z), z), z))
		bright.tube(drip, 0.009, 0, 0.0, Color.WHITE)
		_make_door(side)
	_add(self, "RoofAndPillars", roof, _paint)
	_add(self, "WindscreenAndQuarterGlass", glass, _glass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(self, "WindowTrim", bright, _chrome)

	var upholstery := FilmCar.Part.new()
	for x: float in [-0.47, 0.47]:
		upholstery.blob(Vector3(x, 0.376, 0.03), Vector3(0.225, 0.098, 0.338), 4.0, 0, 0.0, Color.WHITE)
		upholstery.blob(Vector3(x, 0.745, 0.284), Vector3(0.227, 0.334, 0.095), 4.0, 0, 0.0, Color.WHITE, Vector3(0.14, 0, 0))
	upholstery.blob(Vector3(0.0, 0.742, -0.94), Vector3(0.77, 0.105, 0.23), 4.0, 0, 0.0, Color.WHITE)
	upholstery.blob(Vector3(0.0, 0.456, 1.015), Vector3(0.71, 0.14, 0.41), 4.0, 0, 0.0, Color.WHITE)
	upholstery.blob(Vector3(0.0, 0.68, 1.335), Vector3(0.70, 0.22, 0.12), 4.0, 0, 0.0, Color.WHITE)
	upholstery.ring(Vector3(-0.46, 0.85, -0.68), Vector3(0.0, 0.62, 0.78), 0.172, 0.016, 0, Color.WHITE)
	_add(self, "CabinUpholstery", upholstery, _material(Color("#282628"), 0.0, 0.9))


func _screen(part: FilmCar.Part, bright: FilmCar.Part, foot: float, header: float) -> void:
	var rows: Array[PackedVector3Array] = []
	var front := foot < 0.0
	for i in 11:
		var t := i / 10.0
		var row := PackedVector3Array()
		var edge := _side_point(lerpf(foot, header, t),
				lerpf(_belt(foot), _roof_y(_roof_x(header), header), t)).x
		for j in 21:
			var u := (j - 10.0) / 10.0
			var bulge := sin(t * PI) * (1.0 - u * u) * 0.043
			var z := lerpf(foot, header, t) + (bulge if not front else -bulge)
			var y := lerpf(_belt(foot) + 0.036 * (1.0 - pow(absf(u), 4.0)), _roof_y(u * _roof_x(header), header), t)
			row.append(Vector3(edge * u, y, z))
		rows.append(row)
	part.grid(rows, 0, 0.0, Color.WHITE, Vector3(0.0, 0.63, 0.0))
	bright.tube(rows[0], 0.012, 0, 0.0, Color.WHITE)
	bright.tube(rows[-1], 0.011, 0, 0.0, Color.WHITE)
	for col: int in [0, 20]:
		var line := PackedVector3Array()
		for row in rows:
			line.append(row[col])
		bright.tube(line, 0.011, 0, 0.0, Color.WHITE)


func _make_door(side: float) -> void:
	var hinge := Node3D.new()
	hinge.name = "DriverDoor" if side < 0.0 else "PassengerDoor"
	hinge.position = DOOR_HINGE if side < 0.0 else DOOR_HINGE * Vector3(-1.0, 1.0, 1.0)
	add_child(hinge)
	if side < 0.0:
		_door = hinge
	var panel := FilmCar.Part.new()
	panel.mirror = side
	_side(panel, DOOR_FRONT + 0.006, DOOR_BACK - 0.006, false, ROCKER + 0.015)
	_add(hinge, "DoorSkin", panel, _paint).position = -hinge.position

	var lining := FilmCar.Part.new()
	lining.mirror = side
	lining.blob(Vector3(0.843, 0.55, -0.175), Vector3(0.037, 0.281, 0.725), 6.0, 0, 0.0, Color.WHITE)
	lining.blob(Vector3(0.802, 0.61, -0.106), Vector3(0.05, 0.039, 0.27), 5.0, 0, 0.0, Color.WHITE)
	_add(hinge, "InnerDoor", lining, _rubber).position = -hinge.position

	var window := FilmCar.Part.new()
	window.mirror = side
	var trim := FilmCar.Part.new()
	trim.mirror = side
	var rim := _side_patch(window, [Vector2(-0.844, 0.858), Vector2(0.523, 0.850),
			Vector2(0.485, 1.332), Vector2(-0.324, 1.303)])
	trim.tube(rim, 0.010, 0, 0.0, Color.WHITE)
	var belt := PackedVector3Array()
	for z in _stations(DOOR_FRONT + 0.006, DOOR_BACK - 0.006, false):
		belt.append(Vector3(_flank(z, _belt(z)), _belt(z) + 0.002, z))
	trim.tube(belt, 0.012, 0, 0.0, Color.WHITE)
	trim.blob(Vector3(_flank(0.41, 0.765) + 0.007, 0.765, 0.41), Vector3(0.012, 0.014, 0.066), 5.0, 0, 0.0, Color.WHITE)
	trim.blob(Vector3(0.949, 0.923, -0.678), Vector3(0.098, 0.045, 0.049), 4.0, 0, 0.0, Color.WHITE)
	trim.tube(PackedVector3Array([Vector3(0.872, 0.848, -0.690), Vector3(0.926, 0.91, -0.680)]), 0.018, 0, 0.0, Color.WHITE)
	_add(hinge, "DoorFittings", trim, _chrome).position = -hinge.position
	var pane := _add(hinge, "DoorGlass", window, _glass)
	pane.position = -hinge.position
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _details() -> void:
	var chrome := FilmCar.Part.new()
	var rubber := FilmCar.Part.new()
	var head := FilmCar.Part.new()
	var tail := FilmCar.Part.new()
	var amber := FilmCar.Part.new()
	var grille := FilmCar.Part.new()
	var grille_rim := PackedVector3Array([
		Vector3(-0.610, 0.533, -2.594), Vector3(0.610, 0.533, -2.594),
		Vector3(0.610, 0.780, -2.594), Vector3(-0.610, 0.780, -2.594)])
	grille.grid([grille_rim.slice(0, 2), PackedVector3Array([grille_rim[3], grille_rim[2]])],
			0, 0.0, Color.WHITE, Vector3(0.0, 0.65, -2.3))
	_add(self, "BlackCrosshatchGrille", grille, _shader(GRILLE_SHADER))
	for i in grille_rim.size():
		var a := grille_rim[i] + Vector3(0.0, 0.0, -0.009)
		var b := grille_rim[(i + 1) % grille_rim.size()] + Vector3(0.0, 0.0, -0.009)
		chrome.tube(PackedVector3Array([a, b]), 0.013, 0, 0.0, Color.WHITE)
	var bumpers := FilmCar.Part.new()
	for end: float in [-1.0, 1.0]:
		_bumper(bumpers, end)
		_plate(end)
	chrome.tube(PackedVector3Array([Vector3(-0.850, 0.531, 2.534), Vector3(-0.76, 0.532, 2.539),
			Vector3(0.0, 0.533, 2.554), Vector3(0.76, 0.532, 2.539), Vector3(0.850, 0.531, 2.534)]),
			0.010, 0, 0.0, Color.WHITE)
	for side: float in [-1.0, 1.0]:
		var light := Vector3(side * 0.747, 0.667, -2.597)
		chrome.blob(light + Vector3(0, 0, 0.042), Vector3(0.121, 0.125, 0.049), 8.0, 0, 0.0, Color.WHITE)
		rubber.disc(light + Vector3(0, 0, 0.016), Vector3.FORWARD, 0.107, 0.028, 0, Color.WHITE)
		chrome.ring(light + Vector3(0, 0, -0.017), Vector3.FORWARD, 0.094, 0.010, 0, Color.WHITE)
		head.disc(light + Vector3(0, 0, -0.011), Vector3.FORWARD, 0.086, 0.013, 0, Color.WHITE)
		for x: float in [0.559, 0.764]:
			var at := _rake(Vector3(side * x, 0.650, END)) - Vector3(0, 0, 0.076)
			_tail_bezel(chrome, at)
			tail.disc(at + Vector3(0, 0, 0.025), Vector3.BACK, 0.071, 0.012, 0, Color.WHITE)
		rubber.blob(Vector3(side * 0.762, 0.388, -2.688), Vector3(0.100, 0.035, 0.024), 8.0, 0, 0.0, Color.WHITE)
		amber.blob(Vector3(side * 0.762, 0.388, -2.709), Vector3(0.084, 0.024, 0.011), 7.0, 0, 0.0, Color.WHITE)
		amber.blob(Vector3(side * (_flank(-2.21, 0.57) + 0.002), 0.57, -2.21),
				Vector3(0.009, 0.029, 0.066), 5.0, 0, 0.0, Color.WHITE)
		tail.blob(Vector3(side * (_flank(2.24, 0.56) + 0.002), 0.56, 2.24),
				Vector3(0.009, 0.040, 0.033), 5.0, 0, 0.0, Color.WHITE)
		var tip := Vector3(side * 0.640, 0.268, 2.746)
		chrome.tube(PackedVector3Array([tip - Vector3(0, -0.046, 0.49), tip - Vector3(0, 0, 0.17), tip]),
				0.046, 0, 0.0, Color.WHITE, true)
		chrome.ring(tip, Vector3.BACK, 0.042, 0.006, 0, Color.WHITE)
		rubber.disc(tip - Vector3(0, 0, 0.060), Vector3.BACK, 0.041, 0.008, 0, Color.WHITE)
	_add(self, "ChromeBumpers", bumpers, _chrome)
	_add(self, "ChromeBezelsAndExhaust", chrome, _chrome)
	_add(self, "LampBucketsAndExhaustInteriors", rubber, _rubber)
	_add(self, "RoundHeadlights", head, _head)
	_add(self, "FourTailLamps", tail, _tail)
	_add(self, "AmberMarkers", amber, _amber)
	var wipers := FilmCar.Part.new()
	for x: float in [-0.47, 0.11]:
		wipers.tube(PackedVector3Array([Vector3(x, 0.877, -0.932),
				Vector3(x + 0.255, 0.939, -0.842)]), 0.007, 0, 0.0, Color.WHITE)
		wipers.tube(PackedVector3Array([Vector3(x + 0.066, 0.929, -0.86),
				Vector3(x + 0.435, 0.946, -0.833)]), 0.008, 0, 0.0, Color.WHITE)
	_add(self, "ParkedWipers", wipers, _rubber)


func _bumper(part: FilmCar.Part, end: float) -> void:
	# The near-flat face is framed by bevels and the ends curl back into the quarters.
	var rows: Array[PackedVector3Array] = []
	for i in 49:
		var u := (i - 24) / 24.0
		var z := BUMPER_REACH - 0.257 * pow(absf(u), 9.0)
		var row := PackedVector3Array()
		for p: Vector2 in [Vector2(0.317, -0.129), Vector2(0.306, -0.035), Vector2(0.321, -0.012),
				Vector2(0.343, 0.000), Vector2(0.394, 0.002), Vector2(0.467, 0.001),
				Vector2(0.495, -0.012), Vector2(0.507, -0.037), Vector2(0.500, -0.132)]:
			row.append(Vector3(u * 0.974, p.x, end * (z + p.y)))
		rows.append(row)
	var inside := Vector3(0.0, 0.406, end * 2.40)
	part.grid(rows, 0, 0.0, Color.WHITE, inside)
	for tip: PackedVector3Array in [rows[0], rows[-1]]:
		var back := PackedVector3Array()
		for p in tip:
			back.append(Vector3(p.x * 0.95, p.y, end * 2.38))
		part.grid([tip, back], 0, 0.0, Color.WHITE, inside)


func _tail_bezel(part: FilmCar.Part, at: Vector3) -> void:
	var rows: Array[PackedVector3Array] = []
	# Outer barrel, rolled lip, then the inward taper down to the recessed lens.
	for p: Vector2 in [Vector2(0.104, -0.004), Vector2(0.100, 0.038), Vector2(0.095, 0.060),
			Vector2(0.085, 0.068), Vector2(0.077, 0.062), Vector2(0.072, 0.037)]:
		var row := PackedVector3Array()
		for i in 33:
			var a := TAU * i / 32.0
			row.append(at + Vector3(cos(a) * p.x, sin(a) * p.x, p.y))
		rows.append(row)
	part.grid(rows, 0, 0.0, Color.WHITE, at - Vector3(0.0, 0.0, 0.018))


func _plate(end: float) -> void:
	var plate := FilmCar.Part.new()
	plate.blob(Vector3(0.0, 0.404, end * (BUMPER_REACH + 0.008)),
			Vector3(0.239, 0.057, 0.011), 9.0, 0, 0.0, Color.WHITE)
	_add(self, "Plate", plate, _material(Color("#d7d9d4"), 0.05, 0.50))
	var label := Label3D.new()
	label.text = "WA 0200"
	label.font_size = 58
	label.pixel_size = 0.00139
	label.outline_size = 0
	label.modulate = Color("#15191e")
	label.shaded = true
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.alpha_scissor_threshold = 0.3
	label.double_sided = false
	label.position = Vector3(0.0, 0.407, end * (BUMPER_REACH + 0.024))
	label.rotation.y = PI if end < 0.0 else 0.0
	add_child(label)


func _wheel(z: float, side: float, front: bool) -> void:
	var hub := Node3D.new()
	hub.name = "FrontHub" if front else "RearHub"
	hub.position = Vector3(side * TRACK, RADIUS, z)
	add_child(hub)
	if front:
		_steering.append(hub)
	var wheel := Node3D.new()
	wheel.name = "WheelSpin"
	hub.add_child(wheel)
	_wheels.append(wheel)
	var tyre := FilmCar.Part.new()
	tyre.mirror = side
	tyre.lathe([Vector2(-0.119, 0.206), Vector2(-0.132, 0.264), Vector2(-0.130, 0.316),
			Vector2(-0.113, 0.348), Vector2(-0.082, RADIUS), Vector2(0.081, RADIUS),
			Vector2(0.111, 0.352), Vector2(0.130, 0.322), Vector2(0.136, 0.278),
			Vector2(0.127, 0.224), Vector2(0.115, 0.205)], 44, 0, Color.WHITE)
	_add(wheel, "Tyre", tyre, _rubber)
	var chrome := FilmCar.Part.new()
	chrome.mirror = side
	chrome.lathe([Vector2(0.111, 0.208), Vector2(0.129, 0.206), Vector2(0.136, 0.200),
			Vector2(0.13, 0.192), Vector2(0.113, 0.183), Vector2(0.102, 0.176)], 36, 0, Color.WHITE)
	chrome.disc(Vector3(0.124, 0, 0), Vector3.RIGHT, 0.056, 0.018, 0, Color.WHITE)
	for i in 5:
		var a := TAU * i / 5.0
		chrome.disc(Vector3(0.112, sin(a) * 0.075, cos(a) * 0.075), Vector3.RIGHT, 0.011, 0.011, 0, Color.WHITE)
	_add(wheel, "RimLipCapAndLugs", chrome, _chrome)
	var dish := FilmCar.Part.new()
	dish.mirror = side
	dish.lathe([Vector2(0.104, 0.184), Vector2(0.095, 0.162), Vector2(0.091, 0.108),
			Vector2(0.107, 0.071), Vector2(0.123, 0.046), Vector2(0.123, 0.0)], 36, 0, Color.WHITE)
	_add(wheel, "FiveSlotDish", dish, _dish)


func _reflections() -> void:
	var code := FilmCar.TAIL_SMEAR.replace("uniform float brake = 0.0;",
			"uniform float brake = 0.0;\nuniform float studio = 0.0;\nuniform float studio_wet = 0.0;")
	code = code.replace("0.6, wetness) * lights_on", "0.6, max(wetness, studio_wet)) * max(lights_on, studio)")
	_smear = _shader(code)
	_smear.render_priority = 1
	for side: float in [-1.0, 1.0]:
		var plane := PlaneMesh.new()
		plane.size = Vector2(0.98, 3.25)
		var smear := _mesh(self, "WetTailSmear", plane, _smear)
		smear.position = Vector3(side * 0.676, 0.024, END + 0.5 * plane.size.y)
		smear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
