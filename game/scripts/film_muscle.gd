extends Node3D
## The 1973 Colonnade coupe for reel rigs and --film-muscle. Metres, front -Z.
## The fenders, arches, hood and deck share the same longitudinal sections. The left
## door and its frameless glass swing together about the front edge of the opening.

const FilmCar := preload("res://scripts/film_car.gd")
const Release := preload("res://scripts/release.gd")

const PAINT := Color("#acb2b8")
const Surface := preload("res://tools/film_surface.gd")
const AXLES := [-1.55, 1.30]
const WHEELBASE := 2.85
const TRACK := 0.798
const RADIUS := 0.346
const ARCH_WIDTH := 0.423
const ROCKER := 0.235
const NOSE := -2.435
const END := 2.495
const DOOR_FRONT := -0.832
const DOOR_BACK := 0.739
const DOOR_HINGE := Vector3(-0.902, 0.0, DOOR_FRONT)
const ROOF_FRONT := -0.269
const ROOF_BACK := 0.536
const PILLAR_TOP := 0.46
const DECK := 1.651
const BUMPER_REACH := 2.595
const HANDLE := Vector2(0.604, 0.793)

# Longitudinal stations in metres. The waist rolls in below the glass, the
# character line falls towards the tail independently of both wheel crowns.
const BELT: Array[Vector2] = [
	Vector2(NOSE, 0.851), Vector2(-2.25, 0.884), Vector2(-1.56, 0.927), Vector2(DOOR_FRONT, 0.936),
	Vector2(0, 0.928), Vector2(0.63, 0.934), Vector2(1.22, 0.958), Vector2(DECK, 0.943),
	Vector2(2.29, 0.878), Vector2(END, 0.836)]
const WIDTH: Array[Vector2] = [
	Vector2(NOSE, 0.913), Vector2(-2.29, 0.938), Vector2(-1.63, 0.956), Vector2(-0.89, 0.924),
	Vector2(-0.06, 0.911), Vector2(0.62, 0.929), Vector2(1.36, 0.961), Vector2(2.04, 0.95), Vector2(END, 0.917)]
const CREASE: Array[Vector2] = [
	Vector2(NOSE, 0.712), Vector2(-1.57, 0.74), Vector2(-0.78, 0.714), Vector2(0.55, 0.688),
	Vector2(1.32, 0.72), Vector2(1.93, 0.678), Vector2(END, 0.652)]

const LENS_SHADER := """shader_type spatial;
global uniform float lights_on;
uniform float studio = 0.0;
uniform float brake = 0.0;
uniform int kind;
void fragment() {
	vec2 p = UV;
	float r = length(p);
	float line = kind == 0 ? p.x * 44.0 : r * 15.0;
	float freq = 1.0 - smoothstep(0.24, 0.9, fwidth(line));
	float fresnel_ring = cos(line * 6.283185) * freq;
	float prism = 0.76 + fresnel_ring * 0.18 + 0.06 * cos(62.83 * p.y);
	float focus = exp(-5.0 * r * r);
	vec3 hue = kind == 0 ? vec3(1.0, 0.86, 0.62) : (kind == 1 ? vec3(1.0, 0.027, 0.009) : vec3(1.0, 0.30, 0.032));
	float energy = kind == 0 ? 1.45 : (kind == 1 ? 0.82 + brake : 0.39);
	ALBEDO = hue * (0.12 + 0.28 * prism);
	ROUGHNESS = 0.16 + prism * 0.12;
	EMISSION = hue * max(lights_on, studio) * energy * prism * (0.56 + 1.1 * focus + 0.54 * smoothstep(0.75, 0.92, r));
}
"""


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
	# Clear takes can still reveal the driver. At the normal filming tint,
	# write depth so the opposite pane and seats cannot bleed through.
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if tint >= 0.5 else BaseMaterial3D.TRANSPARENCY_ALPHA
	var color := Color("#34495e").lerp(Color("#080f19"), tint)
	color.a = lerpf(0.14, 1.0, smoothstep(0.0, 0.5, tint))
	_glass.albedo_color = color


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
	var at := _side(-1, HANDLE.x, HANDLE.y) + Vector3.LEFT * 0.026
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


func _reflections() -> void:
	var code := FilmCar.TAIL_SMEAR.replace("uniform float brake = 0.0;",
			"uniform float brake = 0.0;\nuniform float studio = 0.0;\nuniform float studio_wet = 0.0;")
	code = code.replace("0.6, wetness) * lights_on", "0.6, max(wetness, studio_wet)) * max(lights_on, studio)")
	_smear = Surface.shader(code)
	_smear.render_priority = 1
	for side: float in [-1.0, 1.0]:
		var plane := PlaneMesh.new()
		plane.size = Vector2(0.98, 3.25)
		var smear := MeshInstance3D.new()
		smear.mesh = plane
		smear.material_override = _smear
		add_child(smear)
		smear.position = Vector3(side * 0.676, 0.024, END + 0.5 * plane.size.y)
		smear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build(paint: Color, glow: float) -> void:
	_paint = Surface.material(paint, 0.29, 0.47)
	_paint.clearcoat_enabled = true
	_paint.clearcoat = 0.58
	_paint.clearcoat_roughness = 0.19
	_paint.emission_enabled = true
	set_paint(paint, glow)
	_chrome = Surface.shader(CHROME_SHADER)
	_rubber = Surface.material(Color("#151619"), 0.8)
	_dish = Surface.shader(WHEEL_SHADER)
	_glass = Surface.material(Color.WHITE, 0.105)
	_glass.metallic_specular = 0.78
	_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass.render_priority = 1
	set_tint(0.54)
	_head = Surface.shader(LENS_SHADER)
	_tail = Surface.shader(LENS_SHADER)
	_amber = Surface.shader(LENS_SHADER)
	_tail.set_shader_parameter("kind", 1)
	_amber.set_shader_parameter("kind", 2)
	_door = Node3D.new()
	_door.name = "DriverDoor"
	add_child(_door)
	_door.position = DOOR_HINGE
	var shell := Surface.new()
	var trim := Surface.new()
	var dark := Surface.new()
	var glass := Surface.new()
	var stop_lamps := Surface.new()
	var park_lamps := Surface.new()
	for side: float in [-1, 1]:
		_flanks(side, shell, dark, trim, park_lamps, stop_lamps)
		_door_panel(side, shell, dark, trim, glass)
	_roof(shell, glass, trim, dark)
	for end: float in [-1, 1]:
		_caps(end, shell, dark)
		_bumper(end, trim, dark)
	_front(dark, trim, park_lamps)
	_rear(shell, dark, trim, stop_lamps)
	_interior(trim, dark)
	shell.attach(self, "Coachwork", _paint)
	dark.attach(self, "SealsWellsAndUnderbody", _rubber)
	trim.attach(self, "Brightwork", _chrome)
	glass.attach(self, "Glazing", _glass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_reflections()
	for z: float in AXLES:
		for side: float in [-1, 1]:
			_wheel(z, side)


static func _belt(z: float) -> float:
	return FilmCar._curve(BELT, z)


static func _sill(z: float) -> float:
	return ROCKER + 0.075 * smoothstep(1.72, 2.5, z) + 0.034 * smoothstep(1.98, 2.44, -z)


static func _waist(z: float) -> float:
	return FilmCar._curve(WIDTH, z) - 0.087


static func _crease(z: float) -> float:
	return FilmCar._curve(CREASE, z)


# Two curvatures meet in the sharp highlight down the doors. The second
# swelling follows the perimeter of the arch, including its vertical returns.
static func _side(side: float, z: float, y: float) -> Vector3:
	return _flank_point(side, z, y, _crease(z), _belt(z), FilmCar._curve(WIDTH, z))


static func _flank_point(side: float, z: float, y: float, c: float, top: float, width: float) -> Vector3:
	var a := maxf((c - y) / (c - _sill(z)), 0.0)
	var b := maxf((y - c) / (top - c), 0.0)
	var x := width - 0.024 * a - 0.061 * a * a * a - 0.025 * b - 0.062 * pow(b, 5)
	var dz := z - float(AXLES[0 if z < 0 else 1])
	var r := Vector2(dz, maxf(0, y - 0.325)).length()
	x += (0.017 + 0.052 * a * a) * (1.0 - smoothstep(0.426, 0.512, r))
	return _roll(Vector3(side * x, y, z))


static func _roll(q: Vector3) -> Vector3:
	# The nose peaks in the middle. The tail folds under below the lamps.
	q.z += smoothstep(2.08, -NOSE, -q.z) * (0.042 * pow(absf(q.x), 5) + 0.014 * absf(q.x))
	q.z -= smoothstep(2.10, END, q.z) * (0.047 * pow(absf(q.x), 6)
			+ 0.102 * smoothstep(0.661, 0.854, q.y) + 0.071 * (1.0 - smoothstep(0.425, 0.635, q.y)))
	return q


static func _arch(z: float, axle: float) -> float:
	var u := minf(1, absf(z - axle) / ARCH_WIDTH)
	return 0.325 + 0.411 * sqrt(1.0 - u * u)


func _flanks(side: float, shell: Surface, dark: Surface, trim: Surface,
		park: Surface, stop_lights: Surface) -> void:
	for axle: float in AXLES:
		var start := NOSE if axle < 0 else DOOR_BACK + 0.003
		var stop := DOOR_FRONT - 0.003 if axle < 0 else END
		var cuts := [start, axle - ARCH_WIDTH, axle + ARCH_WIDTH, stop]
		for part in 3:
			var net := []
			var lip := PackedVector3Array()
			var inside := PackedVector3Array()
			var count := 88 if part == 1 else 26
			for k in count + 1:
				var f := float(k) / count
				var z := lerpf(cuts[part], cuts[part + 1], 0.5 - 0.5 * cos(PI * f) if part == 1 else f)
				var low := _arch(z, axle) if part == 1 else _sill(z)
				net.append(_section(side, z, low))
				if part == 1:
					var pt := _side(side, z, low)
					lip.append(pt)
					inside.append(Vector3(0.61 * side, low, z))
			shell.grid(net, side < 0)
			if part == 1:
				for idx: int in [0, -1]:
					var z := lip[idx].z
					lip.insert(0 if idx == 0 else lip.size(), _side(side, z, _sill(z)))
					inside.insert(0 if idx == 0 else inside.size(), Vector3(0.61 * side, _sill(z), z))
				trim.tube(lip, 0.007)
				dark.grid([lip, inside], side < 0)
				var base := PackedVector3Array()
				for pt in inside:
					base.append(Vector3(pt.x, 0.234, pt.z))
				dark.grid([base, inside], side > 0)
		# Fold the lower edge into the floor on either side of the opening.
		for k: int in [0, 2]:
			dark.patch(1, 24, func(u: float, v: float) -> Vector3:
				var z := lerpf(cuts[k], cuts[k + 1], v)
				var edge := _side(side, z, _sill(z))
				return edge.lerp(Vector3(side * 0.599, 0.239, z), u), side > 0)
	var sill := PackedVector3Array()
	for i in 51:
		sill.append(_side(side, lerpf(-1.11, 0.85, i / 50.0), ROCKER + 0.009))
	trim.tube(sill, 0.012)
	shell.patch(3, 64, func(u: float, v: float) -> Vector3:
		return _side(side, lerpf(DOOR_FRONT, DOOR_BACK, v), lerpf(ROCKER, 0.266, u)), side < 0)
	dark.cushion(Vector3(0.781 * side, 0.252, -0.13), Vector3(0.059, 0.035, 0.974))
	# Paired vertical side markers.
	for z: float in [-2.23, 2.287]:
		for shift: float in [-0.026, 0.026]:
			var pos := _side(side, z + shift, 0.56)
			var turn := Basis(Vector3.RIGHT, 0.22 if z > 0 else -0.04)
			trim.cushion(pos, Vector3(0.009, 0.062, 0.023), 0.23, turn)
			dark.cushion(pos + Vector3.RIGHT * side * 0.005, Vector3(0.009, 0.057, 0.019), 0.24, turn)
			var marker := park if z < 0 else stop_lights
			marker.cushion(pos + Vector3.RIGHT * side * 0.012, Vector3(0.006, 0.053, 0.015), 0.26, turn)


static func _section(side: float, z: float, low: float) -> PackedVector3Array:
	var line := PackedVector3Array()
	var c := _crease(z)
	var top := _belt(z)
	var width := FilmCar._curve(WIDTH, z)
	var waist := maxf(low + 0.0001, c)
	for i in 13:
		line.append(_flank_point(side, z, lerpf(low, waist, i / 12.0), c, top, width))
	for i in 14:
		line.append(_flank_point(side, z, lerpf(waist, top, (i + 1) / 14.0), c, top, width))
	return line


static func _deck(z: float, u: float) -> Vector3:
	return _roll(Vector3(u * _waist(z), _belt(z) + _crown(z, u), z))


static func _crown(z: float, u: float) -> float:
	var a := absf(u)
	var crown := 0.022 * (1.0 - pow(a, 4))
	if z < 0:
		# Raised fender shoulders, twin pressed ridges and centre spear.
		var t := smoothstep(0.84, 1.28, -z)
		crown += t * (0.024 * (1.0 - smoothstep(0.0, 0.044, a))
				+ 0.021 * smoothstep(0.56, 0.67, a) - 0.023 * smoothstep(0.68, 0.76, a)
				+ 0.002 * smoothstep(0.76, 1, a))
	return crown


func _caps(end: float, shell: Surface, gaps: Surface) -> void:
	var front := end < 0
	var edge := NOSE if front else END
	var foot := DOOR_FRONT if front else DECK
	var deck := []
	for i in 61:
		var z := lerpf(foot, edge, i / 60.0)
		var w := _waist(z)
		var y := _belt(z)
		var strip := PackedVector3Array()
		for j in 113:
			var u := j / 56.0 - 1
			strip.append(_roll(Vector3(w * u, y + _crown(z, u), z)))
		deck.append(strip)
	shell.grid(deck, not front)
	var net := []
	for h in 37:
		var row := PackedVector3Array()
		var t := h / 36.0
		var y := lerpf(_sill(edge), _belt(edge), t)
		var width := _side(1, edge, y).x
		for i in 113:
			var u := i / 56.0 - 1
			var rise := _crown(edge, u)
			var q := _roll(Vector3(width * u, y + rise * pow(t, 8), edge))
			if not front:
				# Dished sockets and a soft ledge beneath the trunk lid.
				var dx := minf(absf(absf(q.x) - 0.55), absf(absf(q.x) - 0.769))
				var r := Vector2(dx * 0.93, q.y - 0.652).length()
				q.z -= 0.042 * (1 - smoothstep(0.064, 0.126, r)) + _lid_step(q.x, y)
			row.append(q)
		net.append(row)
	shell.grid(net, front)
	var return_edge := PackedVector3Array()
	for q: Vector3 in net[0]:
		return_edge.append(Vector3(q.x * 0.7, 0.24, end * 2.31))
	gaps.grid([net[0], return_edge], end > 0)
	for s: float in [-1, 1]:
		var seam := PackedVector3Array()
		for i in 57:
			var z := lerpf(foot, edge, i / 56.0)
			seam.append(_deck(z, s * (0.774 if front else 0.763)))
		gaps.tube(seam, 0.0034)
	var shut := PackedVector3Array()
	for i in 65:
		shut.append(_deck(foot + end * 0.058, 0.77 * (i / 32.0 - 1.0)))
	gaps.tube(shut, 0.0034)


static func _rail(z: float) -> float:
	return 1.311 - 0.019 * pow((z - 0.101) / 0.47, 4)


static func _window(side: float, z: float, h: float) -> Vector3:
	var rail := clampf(z, ROOF_FRONT, ROOF_BACK)
	var x := lerpf(_waist(z), 0.697 - 0.024 * rail * rail, h) + 0.014 * sin(PI * h)
	return Vector3(side * x, lerpf(_belt(z), _rail(rail), h), z)


static func _roofline(z: float, u: float) -> Vector3:
	var crown := 0.028 * (1 - u * u) + 0.023 * (1 - pow(u, 12))
	return _window(u, z, 1) + Vector3.UP * crown


static func _screen(end: float, u: float, h: float) -> Vector3:
	var foot := DOOR_FRONT if end < 0 else DECK
	var header := ROOF_FRONT if end < 0 else ROOF_BACK
	var z := lerpf(foot, header, h)
	var arc := sin(h * PI) * (1.0 - u * u)
	var q := _window(u, z, h)
	q.y += lerpf(_deck(foot, u).y - _belt(foot), _roofline(header, u).y - _rail(header), h) + 0.012 * arc
	q.z += end * 0.036 * arc
	return q


func _roof(shell: Surface, glass: Surface, trim: Surface, dark: Surface) -> void:
	shell.patch(112, 38, func(u: float, v: float) -> Vector3:
		return _roofline(lerpf(ROOF_FRONT, ROOF_BACK, v), 2 * u - 1), true)
	for side: float in [-1, 1]:
		var gutter := PackedVector3Array()
		for i in 31:
			gutter.append(_roofline(lerpf(ROOF_FRONT, ROOF_BACK, i / 30.0), side))
		trim.tube(gutter, 0.009)
	for end: float in [-1, 1]:
		# Carry the painted sail around the corner onto the sloping rear
		# surface. The bright reveal follows the inset glass on all four sides.
		# Split on the deck's 112 columns and the side panels' 40 rows.
		var span := 45.0 / 56.0 if end > 0 else 1.0
		var top := 0.90 if end > 0 else 1.0
		if end > 0:
			shell.patch(112, 4, func(u: float, v: float) -> Vector3:
				return _screen(end, 2 * u - 1, lerpf(top, 1, v)))
			for side: float in [-1, 1]:
				shell.patch(11, 36, func(u: float, v: float) -> Vector3:
					return _screen(end, side * lerpf(span, 1, u), v * top), side < 0)
		glass.patch(90 if end > 0 else 56, 36 if end > 0 else 24, func(u: float, v: float) -> Vector3:
			return _screen(end, (2 * u - 1) * span, v * top), end < 0)
		for k: float in [-1, 1]:
			var edge := PackedVector3Array()
			var seal := PackedVector3Array()
			for i in 57:
				edge.append(_screen(end, (i / 28.0 - 1) * span, (k + 1) * 0.5 * top))
				seal.append(_screen(end, k * span, i / 56.0 * top))
			trim.tube(edge, 0.012)
			dark.tube(seal, 0.015)
			for i in seal.size():
				seal[i] += Vector3(k * 0.009, 0.003, end * 0.005)
			trim.tube(seal, 0.01)
		if end < 0:
			for x: float in [-0.84, 0.0]:
				var blade := PackedVector3Array()
				for i in 23:
					blade.append(_screen(-1, x + i * 0.031, 0.07 + 0.035 * i / 22.0) + Vector3.UP * 0.009)
				dark.tube(blade, 0.006)
				dark.tube([_screen(-1, x + 0.62, 0), blade[11]], 0.009)


# Each panel is ruled in (z, fraction of pillar height). Cut a rounded
# trapezoid from it, keeping the roof/screen boundaries exactly coincident.
func _side_glazing(side: float, quarter: bool, shell: Surface, glass: Surface, trim: Surface, seal: Surface) -> void:
	var rim := PackedVector3Array()
	var outer := PackedVector3Array()
	var pane := []
	for j in 41:
		var t := j / 40.0
		var h := lerpf(0.105, 0.78, t) if quarter else lerpf(0.032, 0.885, t)
		var corner := pow(1.0 - sin(PI * t), 8)
		var l := lerpf(DOOR_BACK, PILLAR_TOP, t)
		var r := lerpf(DECK, ROOF_BACK, t)
		var a := lerpf(0.812, 0.58, t) + 0.017 * corner
		var b := lerpf(1.314, 0.68, t) + 0.032 * sin(PI * t) - lerpf(0.046, 0.021, t) * corner
		if not quarter:
			r = l
			l = lerpf(DOOR_FRONT, ROOF_FRONT, t)
			a = lerpf(-0.719, -0.252, t) + 0.049 * corner
			b = lerpf(0.681, 0.46, t) + 0.021 * sin(PI * t) - 0.039 * corner
		var row := PackedVector3Array()
		for i in 41:
			var z := lerpf(a, b, i / 40.0)
			row.append(_window(side, z, h))
		pane.append(row)
		rim.append(row[0])
		outer.append(_window(side, l, t))
		if j == 40:
			for i in range(1, 40):
				rim.append(row[i])
				outer.append(_window(side, lerpf(l, r, i / 40.0), 1))
	for j in range(40, -1, -1):
		rim.append(pane[j][-1])
		outer.append(_window(side, lerpf(DECK, ROOF_BACK, j / 40.0) if quarter else lerpf(DOOR_BACK, PILLAR_TOP, j / 40.0), j / 40.0))
	for i in range(39, -1, -1):
		rim.append(pane[0][i])
		outer.append(_window(side, lerpf(DOOR_BACK, DECK, i / 40.0) if quarter else lerpf(DOOR_FRONT, DOOR_BACK, i / 40.0), 0))
	glass.grid(pane, side > 0)
	shell.grid([rim, outer], side > 0, true)
	if not quarter:
		# Fold the fixed B pillar into the jamb behind the frameless door.
		var post := PackedVector3Array()
		var inside := PackedVector3Array()
		for j in range(40, -1, -1):
			var pt: Vector3 = pane[j][-1]
			post.append(pt)
			inside.append(pt + Vector3(-side * 0.048, 0, 0.012))
		shell.grid([post, inside], side < 0)
	rim = _moulding(rim)
	seal.tube(rim, 0.0078)
	for i in rim.size():
		rim[i].x += side * 0.007
	trim.tube(rim, 0.0065)


## Space the samples by distance before rounding the corners. Near the top of
## the quarter light, forty glass columns converge into just six centimetres.
static func _moulding(line: PackedVector3Array) -> PackedVector3Array:
	var curve := Curve3D.new()
	for point in line:
		curve.add_point(point)
	var length := curve.get_baked_length()
	var count := ceili(length / 0.012)
	var rim := PackedVector3Array()
	for i in count:
		rim.append(curve.sample_baked(length * i / count))
	for pass_index in 4:
		var src := rim.duplicate()
		for i in count:
			rim[i] = 0.25 * (src[i - 1] + 2 * src[i] + src[(i + 1) % count])
	rim.append(rim[0])
	return rim


func _door_panel(side: float, shell: Surface, dark: Surface, trim: Surface, glass: Surface) -> void:
	_side_glazing(side, true, shell, glass, trim, dark)
	var moving := side < 0
	var metal := Surface.new() if moving else shell
	var black := Surface.new() if moving else dark
	var bright := Surface.new() if moving else trim
	var pane := Surface.new() if moving else glass
	_side_glazing(side, false, shell, pane, bright, black)
	var rows := []
	var cap := PackedVector3Array()
	var inner := PackedVector3Array()
	for i in 65:
		var z := lerpf(DOOR_FRONT + 0.003, DOOR_BACK - 0.003, i / 64.0)
		var line := _section(side, z, 0.268)
		rows.append(line)
		cap.append(line[-1])
		inner.append(Vector3(side * 0.772, _belt(z) - 0.005, z))
	metal.grid(rows, moving)
	black.grid([cap, inner], side > 0)
	bright.tube(cap, 0.01)
	for idx: int in [0, -1]:
		var line: PackedVector3Array = rows[idx]
		var back := PackedVector3Array()
		var seam := PackedVector3Array()
		for pt in line:
			back.append(Vector3(0.775 * side, pt.y, pt.z))
			seam.append(pt + Vector3.BACK * (0.003 if idx else -0.003))
		metal.grid([line, back], (idx==0)==(side > 0))
		black.tube(seam, 0.004)
	black.cushion(Vector3(side * 0.807, 0.588, -0.044), Vector3(0.052, 0.318, 0.779), 0.13)
	black.cushion(Vector3(side * 0.732, 0.586, 0.05), Vector3(0.036, 0.041, 0.35))
	bright.tube([Vector3(side * 0.75, 0.693, 0.15), Vector3(side * 0.71, 0.66, 0.015), Vector3(side * 0.75, 0.608, -0.03)], 0.012)
	var at := _side(side, HANDLE.x, HANDLE.y)
	var out := Vector3.RIGHT * side
	black.cushion(at, Vector3(0.011, 0.024, 0.085))
	bright.cushion(at + out * 0.017, Vector3(0.014, 0.014, 0.082), 0.34)
	bright.turn(_side(side, 0.642, 0.739), out, [Vector2(0, 0.015), Vector2(0.009, 0.014), Vector2(0.01, 0)], 24)
	black.tube([_side(side, 0.642, 0.735) + out * 0.011, _side(side, 0.642, 0.744) + out * 0.011], 0.002)
	# Stalk, painted bullet shell, gasket and slightly angled mirror.
	var root_at := _side(side, -0.525, 0.9)
	var mirror := Vector3(side * 1.005, 1.01, -0.548)
	bright.cushion(root_at, Vector3(0.021, 0.023, 0.072))
	bright.tube([root_at, root_at + out * 0.045 + Vector3.UP * 0.009, mirror - Vector3.UP * 0.03], 0.017)
	var yaw := Basis(Vector3.UP, -side * 0.24)
	metal.cushion(mirror, Vector3(0.092, 0.052, 0.064), 0.64, yaw)
	black.cushion(mirror + yaw.z * 0.039, Vector3(0.084, 0.048, 0.028), 0.57, yaw)
	bright.cushion(mirror + yaw.z * 0.058, Vector3(0.079, 0.041, 0.01), 0.53, yaw)
	if moving:
		metal.attach(_door, "DoorSkin", _paint, DOOR_HINGE)
		black.attach(_door, "DoorCard", _rubber, DOOR_HINGE)
		bright.attach(_door, "LatchAndTrim", _chrome, DOOR_HINGE)
		pane.attach(_door, "FramelessGlass", _glass, DOOR_HINGE).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _bumper(end: float, trim: Surface, dark: Surface) -> void:
	var rear := end > 0
	var height := 0.392 if rear else 0.371
	# Rolled upper lip, projecting rub rail and kicked-in lower apron.
	var section := [Vector2(0.181, 0.081), Vector2(0.092, 0.097), Vector2(0.045, 0.099),
			Vector2(0.016, 0.093), Vector2(0.005, 0.082), Vector2(0.001, 0.071),
			Vector2(0, 0.043), Vector2(0.005, 0.032), Vector2(0.021, 0.026),
			Vector2(0.024, 0.016), Vector2(0.036, -0.076), Vector2(0.048, -0.092),
			Vector2(0.070, -0.098), Vector2(0.175, -0.095)]
	var net := []
	var strip := PackedVector3Array()
	for i in range(-72, 73):
		var t := absf(i / 60.0)
		var turn := maxf(t - 1, 0) * PI * 2.5
		var x := 0.884 * minf(t, 1) + 0.085 * sin(turn)
		var z := BUMPER_REACH - 0.048 * minf(t, 1) - 0.085 * (1 - cos(turn))
		var y := height + (0.037 * (1 - smoothstep(0.275, 0.339, x)) if rear else 0.0)
		var row := PackedVector3Array()
		for d: Vector2 in section:
			var wrap := minf(d.x, 0.062)
			row.append(Vector3(signf(i) * (x - wrap * sin(turn)), y + d.y, end * (z - wrap * cos(turn) - (d.x - wrap))))
		net.append(row)
		strip.append(row[7])
	trim.grid(net, end < 0)
	dark.tube(strip, 0.005)
	var plate := Vector3(0, height - 0.013, end * (BUMPER_REACH + 0.009))
	dark.cushion(plate, Vector3(0.244, 0.065, 0.014), 0.13)
	var enamel := Surface.new()
	enamel.cushion(plate + Vector3.BACK * end * 0.014, Vector3(0.237, 0.056, 0.004), 0.13)
	var white := Surface.material(Color("#dbdedb"), 0.43)
	white.emission_enabled = true  # a lit plate, so the word reads in a night shot
	white.emission = Color("#dbdedb")
	white.emission_energy_multiplier = 0.45
	enamel.attach(self, "Enamel", white)
	var label := Label3D.new()
	label.text = "DRIVE"
	label.font_size = 92
	label.pixel_size = 0.00121
	label.outline_size = 0
	label.modulate = Color("#11171d")
	label.shaded = false
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.double_sided = false
	label.position = plate + Vector3.BACK * end * 0.021
	label.rotation.y = PI if end < 0 else 0.0
	add_child(label)
	for s: float in [-1, 1]:
		for d: float in [0.212, 0.544, 0.84]:
			var bolt := plate + Vector3(s * d, 0.022, end * (0.019 if d < 0.3 else -0.009 - 0.048 * d))
			trim.turn(bolt, Vector3.BACK * end, [Vector2(0, 0.009), Vector2(0.005, 0.008), Vector2(0.007, 0)], 16)


static func _lens(batch: Surface, at: Vector3, end: float, radius: float) -> void:
	var first := batch.p.size()
	var section := [Vector2(-0.01, radius), Vector2(0.003, radius), Vector2(0.006, radius * 0.965),
			Vector2(0.006, 0.87 * radius), Vector2(0.003, 0.83 * radius)]
	for i in 33:
		var f := 0.81 * (1 - i / 32.0)
		section.append(Vector2(0.023 - 0.023 * f * f, f * radius))
	batch.turn(at, Vector3.BACK * end, section, 80)
	for i in range(first, batch.p.size()):
		var d := batch.p[i] - at
		batch.uv[i] = Vector2(d.x, d.y) / radius


func _front(dark: Surface, trim: Surface, amber: Surface) -> void:
	var head := Surface.new()
	var grille := Surface.new()
	dark.cushion(Vector3(0, 0.631, -2.449), Vector3(0.613, 0.143, 0.028), 0.14)
	for i in range(-22, 23):
		var x := i * 0.0268
		var z := -2.5 + 0.026 * absf(x)
		grille.tube([Vector3(x, 0.505, z), Vector3(x, 0.756, z)], 0.0028 if i % 5 else 0.004, 6)
	for i in 12:
		var y := 0.502 + i * 0.023
		grille.tube([Vector3(-0.603, y, -2.486), Vector3(0, y, -2.504), Vector3(0.603, y, -2.486)], 0.0025, 6)
	grille.attach(self, "EggCrate", Surface.material(Color("#484b4a"), 0.35, 0.5))
	for y: float in [0.489, 0.771]:
		trim.tube([Vector3(-0.611, y, -2.49), Vector3(0, y, -2.507), Vector3(0.611, y, -2.49)], 0.009)
	for s: float in [-1, 1]:
		trim.tube([Vector3(s * 0.607, 0.49, -2.49), Vector3(s * 0.607, 0.77, -2.49)], 0.009)
		var center := Vector3(s * 0.748, 0.704, -2.456)
		trim.cushion(center + Vector3.BACK * 0.031, Vector3(0.14, 0.14, 0.048), 0.26)
		dark.cushion(center, Vector3(0.129, 0.129, 0.023), 0.27)
		trim.turn(center, Vector3.FORWARD, [Vector2(0.015, 0.122), Vector2(0.031, 0.119),
				Vector2(0.037, 0.115), Vector2(0.037, 0.108), Vector2(0.032, 0.102), Vector2(0.023, 0.1)])
		_lens(head, center + Vector3.FORWARD * 0.03, -1, 0.101)
		dark.cushion(Vector3(s * 0.75, 0.512, -2.438), Vector3(0.148, 0.047, 0.019), 0.22)
		for y: float in [0.503, 0.543]:
			trim.tube([Vector3(s * 0.61, y, -2.47), Vector3(s * 0.884, y, -2.441)], 0.005)
		var light := Vector3(s * 0.745, 0.346, -2.53)
		trim.cushion(light, Vector3(0.108, 0.048, 0.008))
		dark.cushion(light + Vector3.FORWARD * 0.005, Vector3(0.103, 0.043, 0.009))
		amber.cushion(light + Vector3.FORWARD * 0.012, Vector3(0.094, 0.035, 0.009))
	head.attach(self, "SealedBeams", _head)
	amber.attach(self, "ParkLights", _amber)


static func _lid_step(x: float, y: float) -> float:
	return 0.017 * (1 - smoothstep(0.47, 0.57, absf(x))) * smoothstep(0.62, 0.66, y) * (1 - smoothstep(0.739, 0.822, y))


func _rear(shell: Surface, dark: Surface, trim: Surface, lamps: Surface) -> void:
	var reverse := Surface.new()
	for s: float in [-1, 1]:
		for x: float in [0.55, 0.769]:
			var center := Vector3(s * x, 0.652, END - 0.047 * pow(x, 6))
			# Painted brow merges back into the rolled-down deck. The
			# polished reveal curls back into a narrow black gasket.
			shell.turn(center, Vector3.BACK, [Vector2(-0.104, 0.12), Vector2(-0.034, 0.111),
					Vector2(-0.009, 0.103), Vector2(0.001, 0.098), Vector2(0.002, 0.093)], 80, 1.064)
			dark.turn(center, Vector3.BACK, [Vector2(-0.012, 0.095), Vector2(0.003, 0.095),
					Vector2(0.004, 0.089), Vector2(-0.012, 0.07)], 80, 1.058)
			trim.turn(center, Vector3.BACK, [Vector2(-0.004, 0.091), Vector2(0.009, 0.09),
					Vector2(0.011, 0.087), Vector2(0.01, 0.084), Vector2(0.002, 0.08), Vector2(-0.008, 0.074)], 80, 1.053)
			_lens(lamps, center - Vector3.BACK * 0.011, 1, 0.075)
			trim.turn(center, Vector3.BACK, [Vector2(-0.006, 0.062), Vector2(-0.002, 0.061),
					Vector2(0.001, 0.059), Vector2(-0.005, 0.058)], 72)
			if x < 0.6:
				reverse.turn(center, Vector3.BACK, [Vector2(0.004, 0.035), Vector2(0.011, 0.033), Vector2(0.014, 0)])
		var lid := PackedVector3Array()
		for q: Vector2 in [Vector2(0, 0.664), Vector2(0.392, 0.664), Vector2(0.421, 0.669),
				Vector2(0.437, 0.717), Vector2(0.463, 0.755), Vector2(0.501, 0.778), Vector2(0.546, 0.783),
				Vector2(0.635, 0.783), Vector2(0.635, 0.83), Vector2(0.635, 0.852)]:
			var point := _roll(Vector3(s * q.x, q.y, END))
			point.z -= _lid_step(q.x, q.y)
			lid.append(point)
		dark.tube(lid, 0.004)
		var tip := Vector3(0.61 * s, 0.253, END - 0.045)
		trim.turn(tip, Vector3.BACK, [Vector2(-0.124, 0.034), Vector2(-0.008, 0.034),
				Vector2(0.0, 0.033), Vector2(0.0, 0.029), Vector2(-0.04, 0.029)], 48)
		dark.turn(tip, Vector3.BACK, [Vector2(-0.06, 0.03), Vector2(-0.017, 0.029), Vector2(-0.017, 0)], 48)
	trim.turn(Vector3(0, 0.738, 2.432), Vector3.BACK, [Vector2(0, 0.019), Vector2(0.011, 0.018), Vector2(0.013, 0)], 32)
	lamps.attach(self, "FresnelTails", _tail)
	reverse.attach(self, "ReversePrisms", Surface.material(Color("#dbcac3"), 0.23, 0.12))


func _interior(trim: Surface, dark: Surface) -> void:
	var vinyl := Surface.new()
	dark.patch(48, 24, func(u: float, v: float) -> Vector3:
		return _roofline(lerpf(ROOF_FRONT, ROOF_BACK, v), u * 2 - 1) - Vector3.UP * 0.009)
	dark.cushion(Vector3(0, 0.252, 0.03), Vector3(0.635, 0.048, 2.392), 0.14)
	dark.cushion(Vector3(0, 0.753, -0.836), Vector3(0.806, 0.118, 0.202), 0.28)
	dark.cushion(Vector3(0, 0.85, 1.42), Vector3(0.78, 0.057, 0.279), 0.25)
	vinyl.cushion(Vector3(0, 0.491, 0.84), Vector3(0.735, 0.091, 0.304))
	vinyl.cushion(Vector3(0, 0.69, 1.158), Vector3(0.728, 0.201, 0.112), 0.42, Basis(Vector3.RIGHT, 0.24))
	for s: float in [-1, 1]:
		var x := s * 0.45
		var tilt := Basis(Vector3.RIGHT, 0.19)
		vinyl.cushion(Vector3(x, 0.392, -0.017), Vector3(0.247, 0.082, 0.308))
		vinyl.cushion(Vector3(x, 0.698, 0.257), Vector3(0.24, 0.303, 0.087), 0.38, tilt)
		vinyl.cushion(Vector3(x, 1.028, 0.315), Vector3(0.16, 0.081, 0.066), 0.43, tilt)
		for i in range(-4, 5):
			var at := Vector3(x + i * 0.041, 0.69, 0.172)
			dark.tube([at - tilt.y * 0.204, at + tilt.y * 0.212], 0.003)
	var hub := Vector3(-0.452, 0.787, -0.481)
	var axis := Vector3(0, 0.52, 0.854).normalized()
	var ring := PackedVector3Array()
	for i in 73:
		var a := TAU * i / 72
		var pt := hub + (Vector3.RIGHT * cos(a) + axis.cross(Vector3.RIGHT) * sin(a)) * 0.18
		ring.append(pt)
		if i in [0, 36, 54]:
			trim.tube([hub, pt], 0.014)
	dark.tube(ring, 0.014, 14)
	dark.tube([hub - axis * 0.37, hub], 0.036)
	vinyl.turn(hub, axis, [Vector2(-0.024, 0.054), Vector2(0.024, 0.052), Vector2(0.034, 0)])
	dark.tube([Vector3(0, 1.293, -0.297), Vector3(0, 1.202, -0.372)], 0.009)
	dark.cushion(Vector3(0, 1.195, -0.378), Vector3(0.12, 0.038, 0.018))
	vinyl.attach(self, "PleatedVinyl", Surface.material(Color("#443c36"), 0.54))


func _wheel(z: float, side: float) -> void:
	var hub := Node3D.new()
	hub.position = Vector3(side * TRACK, RADIUS, z)
	add_child(hub)
	if z < 0:
		_steering.append(hub)
	var wheel := Node3D.new()
	wheel.name = "WheelSpin"
	hub.add_child(wheel)
	_wheels.append(wheel)
	var axis := Vector3.RIGHT * side
	var tire := Surface.new()
	var rubber := [Vector2(-0.087, 0.198), Vector2(-0.109, 0.238), Vector2(-0.117, 0.283),
			Vector2(-0.112, 0.312), Vector2(-0.098, 0.336), Vector2(-0.078, 0.345)]
	for x: float in [-0.054, -0.018, 0.018, 0.054]:
		rubber.append_array([Vector2(x - 0.005, RADIUS), Vector2(x - 0.003, 0.339), Vector2(x + 0.003, 0.339), Vector2(x + 0.005, RADIUS)])
	rubber.append_array([Vector2(0.077, 0.345), Vector2(0.091, 0.341), Vector2(0.104, 0.331),
			Vector2(0.116, 0.305), Vector2(0.12, 0.283), Vector2(0.118, 0.248), Vector2(0.108, 0.217), Vector2(0.096, 0.195)])
	tire.turn(Vector3.ZERO, axis, rubber, 96)
	for d: Vector2 in [Vector2(0.115, 0.299), Vector2(0.118, 0.259), Vector2(0.112, 0.23)]:
		tire.turn(Vector3.ZERO, axis, [d + Vector2(0, 0.004), d + Vector2(0.004, 0.002), d + Vector2(0.004, -0.002), d - Vector2(0, 0.004)], 96)
	tire.attach(wheel, "MouldedSidewalls", _rubber)
	var rim := Surface.new()
	rim.turn(Vector3.ZERO, axis, [Vector2(-0.102, 0), Vector2(-0.104, 0.196), Vector2(-0.096, 0.201),
			Vector2(0.097, 0.204), Vector2(0.111, 0.208), Vector2(0.119, 0.206), Vector2(0.121, 0.198),
			Vector2(0.116, 0.193), Vector2(0.091, 0.189), Vector2(0.068, 0.176), Vector2(0.059, 0.166)], 96)
	rim.turn(Vector3.ZERO, axis, [Vector2(0.082, 0.056), Vector2(0.12, 0.055), Vector2(0.127, 0.05),
			Vector2(0.129, 0.039), Vector2(0.126, 0.036), Vector2(0.13, 0.031), Vector2(0.134, 0)])
	for i in 5:
		var a := (i + 0.5) * TAU / 5
		rim.turn(Vector3(0, 0.075 * cos(a), 0.075 * sin(a)), axis, [Vector2(0.067, 0.012),
				Vector2(0.102, 0.013), Vector2(0.105, 0.01), Vector2(0.105, 0)], 6)
	rim.attach(wheel, "PolishedRim", _chrome)
	var dish := Surface.new()
	dish.turn(Vector3.ZERO, axis, [Vector2(0.064, 0.18), Vector2(0.053, 0.164), Vector2(0.053, 0.135),
			Vector2(0.061, 0.11), Vector2(0.083, 0.096), Vector2(0.091, 0.081), Vector2(0.091, 0)], 96)
	dish.attach(wheel, "RecessedSteel", _dish)
