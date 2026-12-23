extends Node3D
## The Bolonez for filming only (F 2026-12-22, "only for the reel, you see it close"): --film-car
## puts this body on the player's Bolonez, and a reel's rig can add one with `make()`. No player
## ever builds it: it has a shader of its own (film_car.gdshader, with a ray march behind the glass)
## and some 60,000 triangles, against 10,000 in the game's detailed body (models.gd Bolonez, ADR-0042).
##
## The body is one smooth shell lofted from sections along the car; its panel gaps, windows, lamps
## and grille are outlines in the shader, in metres on the car. The rest (bumpers, mouldings,
## mirrors, wipers, plates, badges, exhaust) is small rounded parts. Sizes: the MR '93 drawing and
## photos of the real car (length 4.318, width 1.65, height 1.42, axles 2.509 apart).
##
## The wheels turn and steer, and the shutter smears them, all from how the node itself moves, so
## a rig only has to move the car. The front is -Z.

const Models := preload("res://scripts/models.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const SHADER := preload("res://shaders/film_car.gdshader")
const FONT := preload("res://fonts/ui/IBMPlexSans-SemiBold.ttf")

## The line of post.gdshader that decides whether a pixel mirrors the street.
const MIRROR_TEST := "if (abs(n.y) > 0.92 && strength > 0.01) {"
## And the one its picture of the street is finished at.
const TAIL_LINE := "	COLOR.a *= mix(1.0, wet * (1.0 + 0.65 * braking), tail);"
## The tail lamps in the wet road: a long soft smear under each, broken up by the water, gone well
## before its own edge. The game's streaks are six triangles each, a hard red dart from a few metres.
const TAIL_SMEAR := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
global uniform float lights_on;
global uniform float wetness;
uniform float brake = 0.0;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += 0.45;  // over the road's own layers (ground.gdshader), not over the wheels
	POSITION = PROJECTION_MATRIX * view;
}
void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float across = exp(-x * x * 7.0) * (1.0 - x * x);
	float along = smoothstep(0.0, 0.16, UV.y) * exp(-UV.y * 2.6) * (1.0 - UV.y);
	float water = 0.6 + 0.4 * value_noise(world.xz * vec2(9.0, 9.0));
	float a = across * along * water * smoothstep(0.1, 0.6, wetness) * lights_on;
	ALBEDO = vec3(1.0, 0.07, 0.04) * a * 0.34 * (1.0 + 0.65 * brake);
}
"""
const BEFORE_SKY := "	if (sky_amount > 0.0 && texture(depth_tex, SCREEN_UV).r <= 0.0) {"
## The dark under the car and, darkest, where each tyre meets the road: no light of the night reaches there.
const CONTACT := """	{
		vec3 at_car = (film_from_world * vec4((INV_VIEW_MATRIX * vec4(vc, 1.0)).xyz, 1.0)).xyz;
		if (abs(at_car.y) < 0.12 && abs(at_car.x) < 2.0 && abs(at_car.z) < 3.4) {
			float belly = length(max(abs(at_car.xz) - vec2(0.60, 1.80), vec2(0.0)));
			float light = 1.0 - 0.72 * (1.0 - smoothstep(0.0, 0.50, belly));
			float axle = at_car.z < -0.09 ? -1.349 : 1.16;
			vec2 patch_at = vec2((abs(at_car.x) - 0.665) / 0.15, (at_car.z - axle) / 0.21);
			// The tyre's own curve stands over the patch and keeps its light, or it would end in a flat black line.
			float dz = min(abs(at_car.z - axle), 0.28);
			float curve = 0.295 - sqrt(0.087 - dz * dz) + 0.012;
			light = mix(light * (1.0 - 0.90 * exp(-dot(patch_at, patch_at))), 1.0, smoothstep(0.35, 0.85, at_car.y / curve));
			col *= mix(light, 1.0, smoothstep(0.05, 0.12, abs(at_car.y)));
		}
	}
"""

## UV.x: the parts of film_car.gdshader.
const BODY := 0
const PLASTIC := 1
const TYRE := 2
const RIM := 3
const CHROME := 4
const SOLID := 5
const FOG := 6
const MIRROR := 7

const AXLE_F := -1.349
const AXLE_R := 1.16
const RADIUS := 0.295
## Half the track, to the middle of a tyre.
const TRACK_F := 0.687
const TRACK_R := 0.676
## The part of a frame the shutter is open (180 degrees).
const SHUTTER := 0.5
## Where no drawn road is found under a wheel: the asphalt's nominal height over the ground (map_builder.gd).
const ON_ROAD := MapBuilder.Y_ROAD
## How far the road under the car is read (m), and how far it may lie over the height the car is placed at.
const READ_ROAD := 26.0
const ROAD_OVER := 0.30
## A loaded tyre's flat.
const SQUASH := 0.003
## The wipers: a sweep there and back in seconds, front and rear, and how far round they go. The shader
## wipes the drops off along the same arcs.
const WIPE_FRONT := 1.35
const WIPE_REAR := 2.1
const ARC_FRONT := 1.45
const ARC_REAR := 1.75
## Metres along the glass for a metre of z.
const RAKE_FRONT := 1.274
const RAKE_REAR := 1.12
## The fastest a wheel is shown to turn, radians a second: 23 degrees in a frame of 1/30 s, under a third of
## the way from spoke to spoke. By the second, so a take drawn at 240 frames and averaged turns the same.
const MOST_SPIN := 12.0
## WWA for Warsaw (F, 2026-12-22). Four digits after three letters is no real plate's length.
const PLATE_TEXT := "WWA 0200"

## (z, height of the shoulder where the flank ends) and (z, height of the top at its outer edge).
const BELT: Array[Vector2] = [Vector2(-2.07, 0.782), Vector2(-1.91, 0.820), Vector2(-1.42, 0.868),
		Vector2(-0.94, 0.890), Vector2(0.4, 0.893), Vector2(1.80, 0.890), Vector2(1.95, 0.880), Vector2(2.07, 0.848)]
const TOP: Array[Vector2] = [Vector2(-2.07, 0.796), Vector2(-1.91, 0.836), Vector2(-1.42, 0.886),
		Vector2(-1.04, 0.905), Vector2(-0.945, 0.911), Vector2(-0.900, 0.935), Vector2(-0.42, 1.314), Vector2(-0.36, 1.350),
		Vector2(-0.26, 1.376), Vector2(0.08, 1.390), Vector2(0.72, 1.381), Vector2(1.00, 1.360), Vector2(1.10, 1.330),
		Vector2(1.18, 1.289), Vector2(1.77, 0.991), Vector2(1.84, 0.957), Vector2(1.95, 0.918), Vector2(2.07, 0.868)]

## Where the wheels stand, as the driving code below reads it: the other filmed cars (film_fleet.gd) set their own.
var axles := Vector2(AXLE_F, AXLE_R)  ## front, rear (z)
var tracks := Vector2(TRACK_F, TRACK_R)
var radii := Vector2(RADIUS, RADIUS)

var _mat: ShaderMaterial
## Everything the car is made of, lifted onto the drawn road and leaning with its slope.
var _ride: Node3D
var _down: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0]
var _plane := Vector3.ZERO  # heave, pitch, roll as slopes
var _settled := false
var _tris: Dictionary = {}  # 2 m cell -> the drawn road's triangles over it
var _read_at := Vector3.INF
var _blades: MeshInstance3D
var _wipe := 0.0
var _post: ShaderMaterial
var _smear: ShaderMaterial
var _beams: MeshInstance3D  # the game's own lamp light on the road, its tail streaks left out
var _wheels: Array[Node3D] = []
var _hubs: Array[Node3D] = []
var _rims: Array[MeshInstance3D] = []
var _was := Vector3.INF
var _was_yaw := 0.0
var _turn := 0.0
var _steer := 0.0


## A filmed Bolonez in this paint. `glow`: how much the paint lights itself at night (the game's
## own car: car.gd HERO_PAINT).
static func make(paint: Color, glow := 1.0) -> Node3D:
	var car: Node3D = (load("res://scripts/film_car.gd") as GDScript).new()
	car.name = "FilmBolonez"
	car._build(paint, glow)
	# Read here, not in dev_flags.gd: only this file, which no build ships, knows the film.
	for arg: String in (preload("res://scripts/release.gd") as GDScript).game_args():
		if arg.begins_with("--film-tint="):
			car.set_tint(float(arg.trim_prefix("--film-tint=")))
	return car


## Dark film on all the windows, for a take that asks for it: 0 clear glass, 0.85 nobody to be seen inside.
func set_tint(amount: float) -> void:
	_mat.set_shader_parameter("film_tint", clampf(amount, 0.0, 1.0))


func set_paint(paint: Color, glow: float) -> void:
	_mat.set_shader_parameter("paint", paint)
	_mat.set_shader_parameter("paint_glow", glow)


## 0..1: the brake lights.
func set_brake(amount: float) -> void:
	_mat.set_shader_parameter("brake", amount)
	_smear.set_shader_parameter("brake", amount)


## Turntables only: lamps of its own, and rain on the body without the weather.
func set_studio(water: float) -> void:
	_mat.set_shader_parameter("studio", 1.0)
	_mat.set_shader_parameter("wet_min", water)


## A set speed and wheel angle for a still picture.
func pose_wheels(blur: float, steer: float) -> void:
	set_process(false)
	_show_wheels(blur, steer)


func _build(paint: Color, glow: float) -> void:
	_ride = Node3D.new()
	add_child(_ride)
	_add_smears()
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	set_paint(paint, glow)
	var body := Part.new()
	_shell(body)
	_add(body)
	var trim := Part.new()
	for side: float in [-1.0, 1.0]:
		trim.mirror = side
		_side_trim(trim, side)
		_arch(trim, AXLE_F)
		_arch(trim, AXLE_R)
	trim.mirror = 1.0
	_bumper(trim, -1.0)
	_bumper(trim, 1.0)
	_front(trim)
	_rear(trim)
	_top(trim)
	_under(trim)
	_add(trim)
	_letters()
	_blades = MeshInstance3D.new()
	_blades.material_override = _mat
	_ride.add_child(_blades)
	pose_wipers(0.0)
	for front: bool in [true, false]:
		for side: float in [-1.0, 1.0]:
			_wheel(front, side)


func _add(part: Part) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = part.mesh()
	mi.material_override = _mat
	_ride.add_child(mi)


func _add_smears() -> void:
	_smear = ShaderMaterial.new()
	_smear.shader = Shader.new()
	_smear.shader.code = TAIL_SMEAR
	_smear.render_priority = 1  # after the post pass, as glow.gdshader
	for side: float in [-1.0, 1.0]:
		var quad := PlaneMesh.new()
		quad.size = Vector2(1.1, 3.4)
		var smear := MeshInstance3D.new()
		smear.mesh = quad
		smear.material_override = _smear
		smear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smear.position = Vector3(side * 0.70, 0.02, 1.95 + quad.size.y * 0.5)
		_ride.add_child(smear)


## The beams mesh beside this car (car.gd's or a reel rig's) keeps its headlights and loses its streaks.
func _take_streaks() -> void:
	if _beams != null or get_parent() == null:
		return
	for node: Node in get_parent().get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.get_instance_shader_parameter(&"player_beams") != true:
			continue
		_beams = mi
		var own := mi.material_override as ShaderMaterial
		if own == null or not own.shader.code.contains(TAIL_LINE):
			push_error("film_car: glow.gdshader's tail line has changed; its hard red streaks stay")
			return
		var bare := own.duplicate() as ShaderMaterial
		bare.shader = Shader.new()
		bare.shader.code = own.shader.code.replace(TAIL_LINE, "	COLOR.a *= 1.0 - tail;")
		mi.material_override = bare


func _process(dt: float) -> void:
	_keep_dry()
	_take_streaks()
	var at := global_position
	if not _settled:
		_stand(dt)
	if _was == Vector3.INF or dt <= 0.0 or at.distance_to(_was) > 20.0:
		_was = at
		_was_yaw = global_rotation.y
		return
	var ahead := -global_basis.z.normalized()
	var way := (at - _was).dot(ahead)
	var bend := wrapf(global_rotation.y - _was_yaw, -PI, PI)
	_was = at
	_was_yaw = global_rotation.y
	# At 45 km/h five spokes pass faster than a film's frames can follow: they smear, stand still or
	# run backwards. The eye gets the most turn a frame can still show going forwards.
	var step := clampf(way / radii.y, -MOST_SPIN * dt, MOST_SPIN * dt)
	_turn = wrapf(_turn + step, 0.0, TAU)
	var want := clampf(atan2(bend * (axles.y - axles.x), maxf(absf(way), 0.02)), -0.5, 0.5) if absf(way) > 0.01 else _steer
	_steer = lerpf(_steer, want, 1.0 - exp(-dt * 8.0))
	_show_wheels(step * SHUTTER, _steer)
	_stand(dt)
	_wipe_rain(dt)


## Each tyre on the road that is really drawn under it. A car is placed by the ground's smooth height,
## the asphalt is a coarse sheet 5 to 18 cm over it (measured on the reel's streets): nobody sees that from
## the game's camera, a few metres away the tyres are cut off.
func _stand(dt: float) -> void:
	var game := get_tree().current_scene
	var city: Node = game.get("map") as Node if game != null else null
	if city == null:
		return
	if _read_at == Vector3.INF or global_position.distance_to(_read_at) > READ_ROAD * 0.5:
		_read_road(city)
	var soft := 1.0 - exp(-dt / 0.015) if _settled else 1.0
	for i in 4:
		var x := (tracks.x if i < 2 else tracks.y) * (-1.0 if i % 2 == 0 else 1.0)
		# The highest of the tread's two edges and its middle, so no edge cuts in on a cambered street.
		var over := -INF
		for edge: float in [-0.08, 0.0, 0.08]:
			over = maxf(over, _road_over(global_transform * Vector3(x + edge, 0.0, axles.x if i < 2 else axles.y)))
		_down[i] = lerpf(_down[i], over, soft)
	var nose := (_down[0] + _down[1]) * 0.5
	var tail := (_down[2] + _down[3]) * 0.5
	var pitch := (nose - tail) / (axles.y - axles.x)
	var roll := (_down[1] + _down[3] - _down[0] - _down[2]) / (2.0 * (tracks.x + tracks.y))
	var want := Vector3((nose + tail) * 0.5 + pitch * (axles.x + axles.y) * 0.5, pitch, roll)
	_plane = _plane.lerp(want, 1.0 - exp(-dt / 0.15) if _settled else 1.0)
	_settled = true
	_ride.position.y = _plane.x
	_ride.rotation = Vector3(atan(_plane.y), 0.0, atan(_plane.z))
	# The body rides the average, the springs take the rest.
	for i in 4:
		var h := _hubs[i]
		h.position.y = (radii.x if i < 2 else radii.y) - SQUASH + _down[i] - (_plane.x - _plane.y * h.position.z + _plane.z * h.position.x)


## How far the drawn road lies over this point.
func _road_over(at: Vector3) -> float:
	var best := -INF
	var tris: PackedVector3Array = _tris.get(Vector2i(floori(at.x / 2.0), floori(at.z / 2.0)), PackedVector3Array())
	for k in range(0, tris.size(), 3):
		var a := tris[k]
		var b := tris[k + 1]
		var c := tris[k + 2]
		var den := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(den) < 1e-9:
			continue
		var u := ((b.z - c.z) * (at.x - c.x) + (c.x - b.x) * (at.z - c.z)) / den
		var w := ((c.z - a.z) * (at.x - c.x) + (a.x - c.x) * (at.z - c.z)) / den
		if u < -1e-4 or w < -1e-4 or u + w > 1.0001:
			continue
		var over := a.y * u + b.y * w + c.y * (1.0 - u - w) - at.y
		if over < ROAD_OVER and over > -0.15:
			best = maxf(best, over)
	return best if best > -INF else ON_ROAD


## The street's own triangles round the car, by 2 m cells.
func _read_road(city: Node) -> void:
	_read_at = global_position
	_tris.clear()
	var here := Rect2(global_position.x - READ_ROAD, global_position.z - READ_ROAD, READ_ROAD * 2.0, READ_ROAD * 2.0)
	for node: Node in city.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var place := mi.global_transform
		var box := place * mi.get_aabb()
		if not here.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)):
			continue
		var mat := mi.get_active_material(0) as ShaderMaterial
		if mat == null or mat.shader == null or not mat.shader.resource_path.ends_with("ground.gdshader"):
			continue
		var faces := mi.mesh.get_faces()
		for k in range(0, faces.size(), 3):
			var a := place * faces[k]
			var b := place * faces[k + 1]
			var c := place * faces[k + 2]
			var lo := Vector2(minf(a.x, minf(b.x, c.x)), minf(a.z, minf(b.z, c.z)))
			var hi := Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.z, maxf(b.z, c.z)))
			if hi.x < here.position.x or lo.x > here.end.x or hi.y < here.position.y or lo.y > here.end.y:
				continue
			lo = lo.max(here.position)
			hi = hi.min(here.end)
			for cx in range(floori(lo.x / 2.0), floori(hi.x / 2.0) + 1):
				for cz in range(floori(lo.y / 2.0), floori(hi.y / 2.0) + 1):
					var key := Vector2i(cx, cz)
					var cell: PackedVector3Array = _tris.get(key, PackedVector3Array())
					cell.append_array(PackedVector3Array([a, b, c]))
					_tris[key] = cell
	if _tris.is_empty():
		push_warning("film_car: no drawn road found at %s; the tyres stand at its nominal height" % global_position)


## The wipers run while it rains, on seconds, and park when it stops.
func _wipe_rain(dt: float) -> void:
	var weather: Variant = get_tree().current_scene.get("weather")
	var rains: bool = weather is Node and float((weather as Node).get("amount")) > 0.05
	if rains:
		_wipe += dt
		_mat.set_shader_parameter("wiping", 1.0)
	elif _wipe > 0.0:
		_wipe = 0.0
		_mat.set_shader_parameter("wiping", 0.0)
	else:
		return
	pose_wipers(_wipe)


## The wet street's mirror (post.gdshader) takes every level pixel over a puddle for the puddle: from
## the game's camera it is a glint, a metre away a red speckle on the tyres, the arches and the
## bonnet. While this car is on set the screen runs a copy of that shader which leaves the car's own
## box out; the players' shader stays as it is.
# WORKAROUND(arch): TD-54, the mirror cannot tell a car from the street under it.
func _keep_dry() -> void:
	if _post == null:
		var game := get_tree().current_scene
		_post = game.get("post_mat") as ShaderMaterial if game != null else null
		if _post == null:
			return
		var code := _post.shader.code
		if not code.contains(MIRROR_TEST) or not code.contains(BEFORE_SKY):
			push_error("film_car: post.gdshader's lines have changed; the car will speckle in the rain and cast no contact shadow")
			return
		if not code.contains("film_from_world"):
			var dry := Shader.new()
			dry.code = code.replace(BEFORE_SKY, CONTACT + BEFORE_SKY).replace(MIRROR_TEST, "vec3 on_car = abs((film_from_world * vec4(world, 1.0)).xyz - vec3(0.0, 0.83, 0.0));\n"
					+ "		if (all(lessThan(on_car, vec3(0.95, 0.79, 2.3)))) {\n			strength = 0.0;\n		}\n		" + MIRROR_TEST) \
					.replace("void fragment() {", "uniform mat4 film_from_world;\nvoid fragment() {")
			_post.shader = dry
	_post.set_shader_parameter(&"film_from_world", Projection(_ride.global_transform.affine_inverse()))


func _show_wheels(blur: float, steer: float) -> void:
	for i in _wheels.size():
		if i < 2:
			_hubs[i].rotation.y = steer
		_wheels[i].rotation.x = -_turn
		for mi: MeshInstance3D in _wheels[i].get_children():
			mi.set_instance_shader_parameter(&"spin_blur", absf(blur))
			mi.set_instance_shader_parameter(&"spin_angle", -_turn)


# ---- the shell ----

## A smooth curve through (z, value) points that never overshoots them.
static func _curve(keys: Array[Vector2], z: float) -> float:
	var n := keys.size()
	if z <= keys[0].x:
		return keys[0].y
	if z >= keys[n - 1].x:
		return keys[n - 1].y
	var i := 0
	while z > keys[i + 1].x:
		i += 1
	var h := keys[i + 1].x - keys[i].x
	var s := (keys[i + 1].y - keys[i].y) / h
	var m0 := s if i == 0 else _slope(keys, i)
	var m1 := s if i == n - 2 else _slope(keys, i + 1)
	var t := (z - keys[i].x) / h
	return keys[i].y * (1.0 + 2.0 * t) * (1.0 - t) * (1.0 - t) + m0 * h * t * (1.0 - t) * (1.0 - t) \
			+ keys[i + 1].y * t * t * (3.0 - 2.0 * t) + m1 * h * t * t * (t - 1.0)


static func _slope(keys: Array[Vector2], i: int) -> float:
	var h0 := keys[i].x - keys[i - 1].x
	var h1 := keys[i + 1].x - keys[i].x
	var a := (keys[i].y - keys[i - 1].y) / h0
	var b := (keys[i + 1].y - keys[i].y) / h1
	if a * b <= 0.0:
		return 0.0
	var w0 := 2.0 * h1 + h0
	var w1 := h1 + 2.0 * h0
	return (w0 + w1) / (w0 / a + w1 / b)


## The car narrows a little towards the nose and the tail.
static func _plan(z: float) -> float:
	return 1.0 - 0.026 * smoothstep(-1.3, -2.1, z) - 0.030 * smoothstep(1.2, 2.1, z)


## Half the body's width at height y on the flank (below the shoulder), with the wheel arches' swell.
static func _flank_x(z: float, y: float) -> float:
	var x := 0.800 + 0.016 * smoothstep(0.22, 0.52, y)
	# The crease that runs under the door handles from lamp to lamp.
	x += 0.0035 * smoothstep(0.664, 0.680, y) - 0.0075 * smoothstep(0.684, 0.702, y)
	x -= maxf(y - 0.69, 0.0) * 0.13 + 0.25 * maxf(y - 0.80, 0.0) * maxf(y - 0.80, 0.0)
	for axle: float in [AXLE_F, AXLE_R]:
		var d := Vector2(z - axle, maxf(y - RADIUS, 0.0)).length() - 0.352
		x += 0.013 * (1.0 - smoothstep(0.0, 0.075, d))
	return x * _plan(z)


## The nose leans back and bows round in plan; so does the tail. Everything fixed to them follows.
static func _rake(p: Vector3) -> Vector3:
	var f := smoothstep(-1.86, -2.07, p.z)
	var r := smoothstep(1.90, 2.07, p.z)
	var ax := minf(absf(p.x) / 0.8, 1.1)
	p.z += f * ((p.y - 0.56) * 0.20 + 0.055 * ax * ax * ax)
	p.z -= r * ((p.y - 0.56) * 0.13 + 0.040 * ax * ax * ax)
	return p


## The half section at z from the sill up and over to the middle of the roof, drawn in by `inset`.
func _section(z: float, inset: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var belt := _curve(BELT, z)
	var top := _curve(TOP, z)
	var plan := _plan(z)
	var foot := 0.235
	for i in 15:
		var y := lerpf(foot, 0.655, i / 14.0)
		out.append(Vector2(_flank_x(z, y), y))
	for i in 15:
		var y := lerpf(0.664, belt - 0.014, i / 14.0)
		out.append(Vector2(_flank_x(z, y), y))
	# Round the shoulder on to the foot of the glass.
	var a := out[out.size() - 1]
	var lean := 0.31
	var foot_x := (0.763 - (belt + 0.012 - 0.909) * lean) * plan
	var b := Vector2(foot_x, belt + 0.012)
	var corner := Vector2(lerpf(a.x, b.x, 0.35), belt + 0.004)
	for i in range(1, 5):
		var t := i / 4.0
		out.append(a.lerp(corner, t).lerp(corner.lerp(b, t), t))
	# Up the glass, a touch barrelled.
	var rail := Vector2((0.763 - (top - 0.909) * lean) * plan, top)
	var rise := maxf(rail.y - b.y, 0.0)
	var bend := minf(0.034, rise * 0.45)
	var up_dir := (rail - b).normalized() if rise > 0.004 else Vector2(-1.0, 0.0)
	var high := rail - up_dir * bend
	for i in range(1, 13):
		var t := i / 12.0
		var p := b.lerp(high, t)
		p.x += sin(t * PI) * 0.007 * smoothstep(0.1, 0.4, rise)
		out.append(p)
	# The rain gutter's corner, then the crown.
	var over := 0.055
	var crown := 0.030
	var inner := Vector2(rail.x - over, top + crown * (1.0 - pow((rail.x - over) / rail.x, 2.0)))
	for i in range(1, 7):
		var t := i / 6.0
		out.append(high.lerp(rail, t).lerp(rail.lerp(inner, t), t))
	for i in range(1, 15):
		var x := inner.x * (1.0 - i / 14.0)
		var y := top + crown * (1.0 - pow(x / rail.x, 2.0))
		if z < -0.90:
			# The bonnet's raised middle, its two pressed edges closing towards the badge.
			var edge := 0.300 + (z + 2.07) * 0.075
			y += 0.010 * (1.0 - smoothstep(edge - 0.018, edge + 0.018, x)) * smoothstep(-2.09, -1.95, z) * smoothstep(-0.92, -1.05, z)
		out.append(Vector2(x, y))
	if inset > 0.0:
		for i in out.size():
			var p := out[i]
			out[i] = Vector2(maxf(p.x - inset, 0.0) if p.x > 0.0 else 0.0, p.y - inset * smoothstep(0.62, 0.8, p.y))
	return out


func _shell(s: Part) -> void:
	var stations: Array[Vector2] = []  # (z, inset)
	const ROUND := 0.032
	for i in 7:
		var a := PI * 0.5 * (1.0 - i / 6.0)
		stations.append(Vector2(-2.07 + ROUND * (1.0 - sin(a)), ROUND * (1.0 - cos(a))))
	var z := -2.02
	while z < 2.03:
		stations.append(Vector2(z, 0.0))
		# Finer over the nose, the screen's foot and header, the tail.
		var fine := z < -1.84 or (z > -0.98 and z < -0.86) or (z > -0.46 and z < -0.20) or (z > 0.98 and z < 1.22) or z > 1.74
		z += 0.0125 if fine else 0.03
	for i in range(6, -1, -1):
		var a := PI * 0.5 * (1.0 - i / 6.0)
		stations.append(Vector2(2.07 - ROUND * (1.0 - sin(a)), ROUND * (1.0 - cos(a))))
	var rows: Array[PackedVector3Array] = []
	for st in stations:
		var half := _section(st.x, st.y)
		var row := PackedVector3Array()
		for p in half:
			row.append(Vector3(p.x, p.y, st.x))
		for i in range(half.size() - 2, -1, -1):
			row.append(Vector3(-half[i].x, half[i].y, st.x))
		rows.append(row)
	s.grid(rows, BODY, 1.0, Color.WHITE, Vector3(0, 0.7, 0), _rake)
	for e: int in [0, rows.size() - 1]:
		var ring := rows[e]
		var face: Array[PackedVector3Array] = []
		var n := ring.size()
		for i in (n + 1) / 2:
			var row := PackedVector3Array()
			for k in 25:
				row.append(ring[i].lerp(ring[n - 1 - i], k / 24.0))
			face.append(row)
		s.grid(face, BODY, 1.0, Color.WHITE, Vector3(0, 0.7, 0), _rake)


## The arch's rolled lip and the dark wheelhouse behind it (right side; the part mirrors it).
func _arch(s: Part, axle: float) -> void:
	var lip: Array[PackedVector3Array] = []
	var well: Array[PackedVector3Array] = []
	for i in 45:
		var t := (i - 6) / 32.0
		var a := clampf(t, 0.0, 1.0) * PI
		var drop := maxf(maxf(-t, t - 1.0), 0.0) * 0.32
		var c := Vector2(axle - cos(a) * 0.352, RADIUS + sin(a) * 0.352 - drop)
		var inward := Vector2(cos(a), -sin(a))
		var x := _flank_x(c.x, c.y)
		var row := PackedVector3Array()
		for k in 7:
			var b := PI * k / 6.0
			var q := c + inward * (0.006 - cos(b) * 0.006)
			row.append(Vector3(x + sin(b) * 0.007 + 0.002, q.y, q.x))
		row.append(Vector3(x - 0.020, c.y + inward.y * 0.012, c.x + inward.x * 0.012))
		lip.append(row)
		var deep := PackedVector3Array()
		for k in 5:
			deep.append(Vector3(x - 0.018 - 0.30 * k / 4.0, c.y + inward.y * 0.008, c.x + inward.x * 0.008))
		deep.append(Vector3(x - 0.318, RADIUS - 0.03, axle))
		well.append(deep)
	s.grid(lip, SOLID, 0.6, Color("#1a1112"), Vector3(0.6, RADIUS, axle), Callable(), -1.0)
	s.grid(well, SOLID, 0.0, Color("#0b0b0c"), Vector3(0.6, RADIUS, axle), Callable(), -1.0)


# ---- the parts fixed to it ----

func _side_trim(s: Part, side: float) -> void:
	var black := Color("#212226")
	# Three rub strips, each following the flank.
	for span: Vector2 in [Vector2(-0.985, -0.845), Vector2(-0.825, 0.138), Vector2(0.158, 0.790)]:
		var rows: Array[PackedVector3Array] = []
		for i in 19:
			var z := lerpf(span.x, span.y, i / 18.0)
			var tip := minf(i, 18 - i)
			var out := 0.013 * (0.35 if tip == 0 else (0.85 if tip == 1 else 1.0))
			var row := PackedVector3Array()
			for q: Vector2 in [Vector2(0.504, -0.004), Vector2(0.506, 0.6), Vector2(0.514, 1.0), Vector2(0.530, 1.05), Vector2(0.532, 0.82), Vector2(0.536, 0.82), Vector2(0.538, 1.05),
					Vector2(0.558, 1.0), Vector2(0.566, 0.6), Vector2(0.568, -0.004)]:
				row.append(Vector3(_flank_x(z, q.x) + q.y * out, q.x, z))
			rows.append(row)
		s.grid(rows, PLASTIC, 0.95, black, Vector3(0, 0.53, 0))
	# The sill's plastic skirt.
	var sill: Array[PackedVector3Array] = []
	for i in 25:
		var z := lerpf(AXLE_F + 0.350, AXLE_R - 0.350, i / 24.0)
		var row := PackedVector3Array()
		for q: Vector2 in [Vector2(0.330, 0.0), Vector2(0.326, 0.008), Vector2(0.310, 0.013), Vector2(0.262, 0.012), Vector2(0.232, -0.004), Vector2(0.215, -0.045), Vector2(0.213, -0.16)]:
			row.append(Vector3(_flank_x(z, q.x) + q.y, q.x, z))
		sill.append(row)
	s.grid(sill, PLASTIC, 0.95, black, Vector3(0, 0.4, 0))
	# Mud flaps, hung behind the arches, swinging back a little.
	for axle: float in [AXLE_F, AXLE_R]:
		var flap: Array[PackedVector3Array] = []
		for i in 5:
			var y := lerpf(0.330, 0.115, i / 4.0)
			var back := axle + 0.352 + pow(i / 4.0, 2.0) * 0.035
			var row := PackedVector3Array()
			for q: Vector2 in [Vector2(0.60, 0.0), Vector2(0.60, 0.008), Vector2(0.812, 0.008), Vector2(0.812, 0.0), Vector2(0.60, 0.0)]:
				row.append(Vector3(q.x, y, back + q.y))
			flap.append(row)
		s.grid(flap, SOLID, 0.25, Color("#17181a"), Vector3(0.7, 0.2, axle + 0.36))
	# The mirror: a foot in the window's corner, the housing, its glass.
	s.blob(Vector3(0.790, 0.995, -0.690), Vector3(0.036, 0.030, 0.050), 3.0, PLASTIC, 0.95, black)
	s.blob(Vector3(0.872, 1.022, -0.678), Vector3(0.094, 0.056, 0.046), 3.4, PLASTIC, 0.95, black, Vector3(0, 0.12, 0))
	s.blob(Vector3(0.872, 1.022, -0.641), Vector3(0.082, 0.045, 0.012), 7.0, MIRROR, 1.0, Color.WHITE, Vector3(0, 0.12, 0))
	# The gutter along the roof.
	var gutter := PackedVector3Array()
	for i in 41:
		var z := lerpf(-0.40, 1.10, i / 40.0)
		var top := _curve(TOP, z)
		gutter.append(Vector3((0.763 - (top - 0.909) * 0.31) * _plan(z) + 0.001, top - 0.004, z))
	s.tube(gutter, 0.0052, SOLID, 0.5, Color("#141416"))
	if side < 0.0:
		# The fuel flap's lock.
		s.disc(Vector3(_flank_x(1.802, 0.705) + 0.001, 0.705, 1.802), Vector3.RIGHT, 0.008, 0.002, CHROME, Color("#b9bdc2"))


## A bumper swept round its plan: from one arch, round the corner, across, and back to the other.
func _bumper(s: Part, dir: float) -> void:
	var axle := AXLE_F if dir < 0.0 else AXLE_R
	var end := 2.146 if dir < 0.0 else 2.158
	var path: Array[Vector2] = []  # (x, |z|)
	var nrm: Array[Vector2] = []
	const R := 0.115
	const W := 0.826
	var bow := func(x: float) -> float: return 0.045 * pow(absf(x) / W, 2.4)
	for i in 14:
		path.append(Vector2(W, lerpf(absf(axle) + 0.12, end - R - 0.045, i / 13.0)))
		nrm.append(Vector2(1, 0))
	for i in range(1, 12):
		var a := PI * 0.5 * i / 12.0
		path.append(Vector2(W - R + cos(a) * R, end - R - 0.045 + sin(a) * R + 0.010 * i / 12.0))
		nrm.append(Vector2(cos(a), sin(a)))
	for i in 29:
		var x := lerpf(W - R, -(W - R), i / 28.0)
		path.append(Vector2(x, end - bow.call(x)))
		nrm.append(Vector2(signf(x) * 0.13 * pow(absf(x) / W, 1.4), 1.0).normalized())
	for i in range(24, -1, -1):
		path.append(Vector2(-path[i].x, path[i].y))
		nrm.append(Vector2(-nrm[i].x, nrm[i].y))
	# (height, how far out): the chin, the face, the step for the rubber, the shelf under the lamps.
	var rows: Array[Vector2] = [Vector2(0.236, -0.150), Vector2(0.226, -0.085), Vector2(0.232, -0.060), Vector2(0.262, -0.046), Vector2(0.318, -0.026),
			Vector2(0.352, -0.012), Vector2(0.366, -0.002), Vector2(0.384, 0.003), Vector2(0.430, 0.006), Vector2(0.474, 0.004), Vector2(0.488, -0.001),
			Vector2(0.493, -0.007), Vector2(0.500, -0.007), Vector2(0.505, -0.001), Vector2(0.522, -0.002), Vector2(0.536, -0.009), Vector2(0.546, -0.022), Vector2(0.552, -0.045), Vector2(0.554, -0.105)]
	var grid: Array[PackedVector3Array] = []
	for i in path.size():
		var row := PackedVector3Array()
		for r in rows:
			var p := path[i] + nrm[i] * r.y
			row.append(Vector3(p.x, r.x, dir * p.y))
		grid.append(row)
	s.grid(grid, PLASTIC, 0.5, Color("#26272b"), Vector3(0, 0.4, 0))


func _front(s: Part) -> void:
	var black := Color("#212226")
	# The intake under the plate: a dark slot with two bars.
	s.blob(Vector3(0, 0.312, -2.114), Vector3(0.33, 0.034, 0.02), 9.0, SOLID, 0.0, Color("#050506"))
	for y: float in [0.300, 0.322]:
		s.blob(Vector3(0, y, -2.128), Vector3(0.325, 0.0045, 0.012), 5.0, PLASTIC, 0.95, black)
	for side: float in [-1.0, 1.0]:
		s.mirror = side
		# Fog lamps in their own housings, with the grid over the glass.
		s.blob(Vector3(0.537, 0.305, -2.098), Vector3(0.108, 0.054, 0.052), 6.0, PLASTIC, 0.95, black)
		s.blob(Vector3(0.537, 0.305, -2.140), Vector3(0.090, 0.040, 0.014), 7.0, FOG, 1.0, Color.WHITE)
		for i in 4:
			var x := 0.537 - 0.054 + 0.036 * i
			s.tube(PackedVector3Array([Vector3(x, 0.262, -2.152), Vector3(x, 0.348, -2.152)]), 0.0022, SOLID, 0.4, Color("#141416"))
		for y: float in [0.292, 0.318]:
			s.tube(PackedVector3Array([Vector3(0.446, y, -2.153), Vector3(0.628, y, -2.153)]), 0.0022, SOLID, 0.4, Color("#141416"))
	s.mirror = 1.0
	# The badge: a ring with a small diamond in it, no maker's mark.
	var at := _rake(Vector3(0, 0.690, -2.07)) + Vector3(0, 0, -0.006)
	s.ring(at, Vector3(0, 0.2, -1).normalized(), 0.036, 0.0055, CHROME, Color("#cfd3d6"))
	s.disc(at + Vector3(0, 0, 0.002), Vector3(0, 0.2, -1).normalized(), 0.034, 0.003, SOLID, Color("#0c0c0e"))
	var d := at + Vector3(0, 0, -0.005)
	s.grid([PackedVector3Array([d + Vector3(0, 0.026, 0), d + Vector3(0.012, 0, 0)]), PackedVector3Array([d + Vector3(-0.012, 0, 0), d + Vector3(0, -0.026, 0)])],
			CHROME, 1.0, Color("#cfd3d6"), Vector3(0, 0.69, 0))
	_plate(s, Vector3(0, 0.425, -2.158), -1.0)
	# The towing eye.
	s.ring(Vector3(0.30, 0.232, -2.08), Vector3(1, 0, 0), 0.020, 0.006, SOLID, Color("#1a1a1c"))


func _rear(s: Part) -> void:
	var black := Color("#212226")
	var on := _rake(Vector3(0, 0.707, 2.07))
	_plate(s, on + Vector3(0, 0, 0.006), 1.0)
	# The plate's lamp in its bar and the hatch's latch.
	var bar := _rake(Vector3(0, 0.803, 2.07))
	s.blob(bar, Vector3(0.150, 0.012, 0.020), 4.0, PLASTIC, 0.95, black)
	for x: float in [-0.09, 0.09]:
		s.blob(bar + Vector3(x, -0.009, 0.004), Vector3(0.022, 0.006, 0.010), 4.0, FOG, 1.0, Color.WHITE)
	var lock_at := _rake(Vector3(0, 0.603, 2.07))
	s.disc(lock_at, Vector3(0, 0, 1), 0.012, 0.005, CHROME, Color("#b9bdc2"))
	# Two finger pulls moulded in the bumper's shelf.
	for x: float in [-0.13, 0.13]:
		s.blob(Vector3(x, 0.547, 2.120), Vector3(0.055, 0.009, 0.020), 4.0, SOLID, 0.3, Color("#0c0c0e"))
	# The exhaust: a pipe turned down at its end, sooty inside, and the silencer it comes from.
	var pipe := PackedVector3Array([Vector3(0.40, 0.232, 1.60), Vector3(0.405, 0.230, 1.85), Vector3(0.41, 0.226, 2.02), Vector3(0.412, 0.214, 2.10), Vector3(0.413, 0.196, 2.155)])
	s.tube(pipe, 0.0215, CHROME, 0.6, Color("#77736e"), true)
	s.tube(PackedVector3Array([Vector3(0.4127, 0.2015, 2.139), Vector3(0.4131, 0.1948, 2.158)]), 0.0175, SOLID, 0.0, Color("#050505"))
	s.blob(Vector3(0.36, 0.225, 1.62), Vector3(0.12, 0.062, 0.21), 3.0, SOLID, 0.35, Color("#2c2a28"))


func _plate(s: Part, at: Vector3, dir: float) -> void:
	# 520 x 114 mm in a black frame, two bolts, the blue band at the reader's left.
	var lean := -0.13 if dir > 0.0 else 0.0
	s.blob(at, Vector3(0.270, 0.066, 0.008), 14.0, PLASTIC, 0.95, Color("#141517"), Vector3(lean, 0, 0))
	s.blob(at + Vector3(0, 0, dir * 0.004), Vector3(0.260, 0.057, 0.0065), 20.0, SOLID, 0.55, Color("#d9d9d4"), Vector3(lean, 0, 0))
	s.blob(at + Vector3(-0.2385 * dir, 0, dir * 0.0044), Vector3(0.0205, 0.0545, 0.0065), 14.0, SOLID, 0.55, Color("#123c9c"), Vector3(lean, 0, 0))
	for x: float in [-0.12, 0.12]:
		s.disc(at + Vector3(x * dir, 0.040, dir * 0.0105 - 0.005), Vector3(0, 0, dir), 0.0055, 0.003, CHROME, Color("#c5c8cb"))


func _top(s: Part) -> void:
	var black := Color("#151518")
	# Two washer jets on the bonnet, the wipers parked to the right, the rear one on its spindle.
	for x: float in [-0.33, 0.33]:
		s.blob(Vector3(x, _roof(x, -1.12) + 0.004, -1.12), Vector3(0.012, 0.007, 0.018), 2.6, SOLID, 0.5, black)
	# The rear glass sits in a moulded lip at its foot.
	var lip := PackedVector3Array()
	for i in 25:
		var x := lerpf(-0.60, 0.60, i / 24.0)
		lip.append(Vector3(x, _roof(x, 1.80) + 0.001, 1.80))
	s.tube(lip, 0.006, SOLID, 0.5, black)
	# The aerial at the front of the roof, leaning back.
	var foot := Vector3(-0.30, _roof(-0.30, -0.27), -0.27)
	s.blob(foot, Vector3(0.016, 0.010, 0.022), 2.4, SOLID, 0.5, black)
	s.tube(PackedVector3Array([foot, foot + Vector3(0, 0.17, 0.18), foot + Vector3(0, 0.33, 0.38)]), 0.0024, CHROME, 0.8, Color("#4b4d50"))


## A still of them at work.
func show_wiping(t: float) -> void:
	_mat.set_shader_parameter("wiping", 1.0)
	pose_wipers(t)


## The three wipers `t` seconds into their sweeps: 0 is parked.
func pose_wipers(t: float) -> void:
	_mat.set_shader_parameter("wipe_t", t)
	var s := Part.new()
	var front := ARC_FRONT * (0.5 - 0.5 * cos(TAU * t / WIPE_FRONT))
	for x: float in [-0.56, 0.04]:
		_wiper(s, Vector2(x, -0.915), Vector2(0.30, 0.053), Vector2(0.06, 0.035), Vector2(0.56, 0.077), RAKE_FRONT, front)
	var rear := ARC_REAR * (0.5 - 0.5 * cos(TAU * t / WIPE_REAR))
	_wiper(s, Vector2(-0.235, 1.835), Vector2(0.365, -0.145), Vector2(0.115, -0.123), Vector2(0.610, -0.167), -RAKE_REAR, rear)
	_blades.mesh = s.mesh()


## One wiper: the elbow and the blade's ends as they lie parked, from the pivot in (x, z), swung by
## `turn` up the glass and laid on it again. `rake`: metres up the glass for a metre of z.
func _wiper(s: Part, pivot: Vector2, elbow: Vector2, from: Vector2, to: Vector2, rake: float, turn: float) -> void:
	var steel := Color("#6a6b70")  # wet black paint under street lamps: it has to show against a dark cabin
	var on := func(p: Vector2, h: float) -> Vector3:
		var q := Vector2(p.x, p.y * rake).rotated(turn)
		var at := pivot + Vector2(q.x, q.y / rake)
		return Vector3(at.x, _roof(at.x, at.y) + h, at.y)
	s.disc(on.call(Vector2.ZERO, 0.0), Vector3(0, 1, -0.4 * signf(rake)).normalized(), 0.015, 0.022, SOLID, steel)
	var arm := PackedVector3Array()
	for i in 9:
		arm.append(on.call(elbow * (i / 8.0), 0.016 + 0.012 * sin(PI * i / 8.0)))
	s.tube(arm, 0.0062, SOLID, 0.9, steel)
	var blade := PackedVector3Array()
	var spine := PackedVector3Array()
	for i in 17:
		var p := from.lerp(to, i / 16.0)
		blade.append(on.call(p, 0.005))
		spine.append(on.call(p, 0.009 + 0.010 * sin(PI * i / 16.0)))
	s.tube(blade, 0.0042, SOLID, 0.2, Color("#08080a"))
	s.tube(spine, 0.0040, SOLID, 0.9, steel)


## The height of the car's top at (x, z).
func _roof(x: float, z: float) -> float:
	var top := _curve(TOP, z)
	var edge := (0.763 - (top - 0.909) * 0.31) * _plan(z)
	return top + 0.030 * (1.0 - pow(absf(x) / edge, 2.0))


func _under(s: Part) -> void:
	var dark := Color("#0a0a0b")
	s.blob(Vector3(0, 0.255, 0), Vector3(0.62, 0.055, 2.06), 9.0, SOLID, 0.0, dark)
	s.blob(Vector3(0, 0.250, -0.10), Vector3(0.785, 0.040, 0.86), 9.0, SOLID, 0.0, dark)
	# The live rear axle and the front beam, seen low through the arches.
	s.tube(PackedVector3Array([Vector3(-0.60, RADIUS, AXLE_R), Vector3(0.60, RADIUS, AXLE_R)]), 0.040, SOLID, 0.1, Color("#151414"))
	s.blob(Vector3(0, RADIUS - 0.02, AXLE_R), Vector3(0.11, 0.11, 0.12), 2.2, SOLID, 0.1, Color("#151414"))
	s.tube(PackedVector3Array([Vector3(-0.60, 0.235, AXLE_F), Vector3(0.60, 0.235, AXLE_F)]), 0.030, SOLID, 0.1, Color("#151414"))


## The plates' letters, the badges on the hatch and the "Karo" script behind the quarter glass.
func _letters() -> void:
	var ink := Color("#0d0d10")
	var tail := _rake(Vector3(0, 0.707, 2.07))
	_text(PLATE_TEXT, 0.070, Vector3(-0.020, 0.425, -2.1692), PI, 0.0, ink, 0.79)
	_text(PLATE_TEXT, 0.070, tail + Vector3(0.020, 0.0, 0.0168), 0.0, -0.13, ink, 0.79)
	_text("PL", 0.022, Vector3(0.2385, 0.397, -2.1694), PI, 0.0, Color("#e8e8e4"), 1.0)
	_text("PL", 0.022, tail + Vector3(-0.2385, -0.028, 0.0208), 0.0, -0.13, Color("#e8e8e4"), 1.0)
	var silver := Color("#e3e5e6")
	# The maker and the model as the garage sells them (upgrades.gd), without the trim.
	var maker := str(Upgrades.car("bolonez").get("name", ["", ""])[0]).rsplit(" ", true, 1)[0].to_upper()
	for badge: Array in [[maker, -0.390, 0.026], ["1.6 LPG", 0.450, 0.026]]:
		var at := _rake(Vector3(float(badge[1]), 0.0, 2.07))
		at = Vector3(at.x, 0.850, _rake(Vector3(float(badge[1]), 0.850, 2.07)).z)
		_text(str(badge[0]), float(badge[2]), at + Vector3(0, 0, 0.0042), 0.0, -0.13, silver, 1.0, 0.9)
	var s := Part.new()
	for badge: Vector2 in [Vector2(-0.390, 0.104), Vector2(0.450, 0.066)]:
		var back := _rake(Vector3(badge.x, 0.850, 2.07))
		s.blob(back, Vector3(badge.y, 0.0165, 0.0035), 14.0, SOLID, 0.7, Color("#111114"), Vector3(-0.13, 0, 0))
	# K a r o, one pen stroke each, read from the tail towards the nose on the left side and from
	# the nose to the tail on the right.
	var strokes: Array[PackedVector2Array] = [
			PackedVector2Array([Vector2(0.02, 0.0), Vector2(0.05, 0.05), Vector2(0.085, 0.105)]),
			PackedVector2Array([Vector2(0.135, 0.108), Vector2(0.10, 0.075), Vector2(0.055, 0.052), Vector2(0.085, 0.035), Vector2(0.105, 0.003), Vector2(0.125, 0.0), Vector2(0.14, 0.012)]),
			PackedVector2Array([Vector2(0.195, 0.045), Vector2(0.175, 0.052), Vector2(0.152, 0.035), Vector2(0.148, 0.010), Vector2(0.162, 0.0), Vector2(0.182, 0.018), Vector2(0.196, 0.046), Vector2(0.19, 0.012), Vector2(0.200, 0.0), Vector2(0.215, 0.012), Vector2(0.232, 0.050)]),
			PackedVector2Array([Vector2(0.232, 0.050), Vector2(0.228, 0.004), Vector2(0.234, 0.028), Vector2(0.250, 0.048), Vector2(0.264, 0.044)]),
			PackedVector2Array([Vector2(0.300, 0.048), Vector2(0.278, 0.036), Vector2(0.272, 0.012), Vector2(0.286, 0.0), Vector2(0.306, 0.010), Vector2(0.314, 0.032), Vector2(0.302, 0.048), Vector2(0.318, 0.042), Vector2(0.345, 0.052)])]
	for side: float in [-1.0, 1.0]:
		s.mirror = side
		for pen in strokes:
			var line := PackedVector3Array()
			for i in pen.size() - 1:
				var p0 := pen[maxi(i - 1, 0)]
				var p3 := pen[mini(i + 2, pen.size() - 1)]
				for k in 6:
					var q := pen[i].cubic_interpolate(pen[i + 1], p0, p3, k / 6.0)
					line.append(_script_at(q, side))
			line.append(_script_at(pen[pen.size() - 1], side))
			s.tube(line, 0.0030, SOLID, 0.9, Color("#e6cf8c"))
	_add(s)


func _script_at(q: Vector2, side: float) -> Vector3:
	# On the left flank a reader standing beside the car has the nose at the left.
	var z := 1.555 + q.x * 0.62 if side < 0.0 else 1.555 + (0.345 - q.x) * 0.62
	var y := 0.795 + q.y * 0.62
	return Vector3(_flank_x(z, y) + 0.001, y, z)


func _text(words: String, size: float, at: Vector3, yaw: float, lean: float, ink: Color, squeeze: float, gloss := 0.7) -> void:
	var tm := TextMesh.new()
	tm.font = FONT
	tm.text = words
	tm.font_size = 64
	# TextMesh's em is font_size * pixel_size; a capital is 0.70 of it.
	tm.pixel_size = size / 0.70 / 64.0
	tm.depth = 0.0022
	tm.curve_step = 1.0
	var s := Part.new()
	var b := Basis.from_euler(Vector3(lean, yaw, 0.0)) * Basis.from_scale(Vector3(squeeze, 1, 1))
	var arr := tm.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var ids: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	s.raw(verts, norms, ids, Transform3D(b, at), SOLID, gloss, ink)
	_add(s)


# ---- wheels ----

func _wheel(front: bool, side: float) -> void:
	var hub := Node3D.new()
	hub.position = Vector3(side * (TRACK_F if front else TRACK_R), RADIUS, AXLE_F if front else AXLE_R)
	_ride.add_child(hub)
	var spin := Node3D.new()
	hub.add_child(spin)
	_hubs.append(hub)
	_wheels.append(spin)
	var tyre := Part.new()
	tyre.mirror = side
	# 185/70 R13: crowned tread, bulging walls, the bead. (offset outwards, radius)
	var wall: Array[Vector2] = [Vector2(-0.080, 0.17), Vector2(-0.090, 0.21), Vector2(-0.094, 0.245), Vector2(-0.088, 0.275), Vector2(-0.078, 0.289), Vector2(-0.066, 0.2935)]
	var tread: Array[Vector2] = [Vector2(-0.066, 0.2935), Vector2(-0.040, 0.2950), Vector2(-0.013, 0.2955), Vector2(0.013, 0.2955), Vector2(0.040, 0.2950), Vector2(0.066, 0.2935)]
	var face: Array[Vector2] = [Vector2(0.066, 0.2935), Vector2(0.074, 0.291), Vector2(0.083, 0.283), Vector2(0.090, 0.268), Vector2(0.0935, 0.245), Vector2(0.093, 0.232), Vector2(0.090, 0.221), Vector2(0.086, 0.213),
			Vector2(0.080, 0.208), Vector2(0.074, 0.204)]
	for prof: Array[Vector2] in [wall, tread, face]:
		tyre.lathe(prof, 72, TYRE, Color("#3b3b3e"), prof == tread)
	var rim := Part.new()
	rim.mirror = side
	# A deep polished lip, then the face the shader cuts its forked spokes, rivets and bolts in, the cap.
	# Two inches up on the factory's 13: the same tyre outside, a lower wall.
	rim.lathe([Vector2(0.074, 0.2047), Vector2(0.083, 0.2036), Vector2(0.086, 0.2007), Vector2(0.083, 0.1978), Vector2(0.072, 0.1955), Vector2(0.060, 0.1926), Vector2(0.056, 0.1856)], 72, CHROME, Color("#b9bcc1"))
	rim.lathe([Vector2(0.056, 0.1856), Vector2(0.057, 0.1740), Vector2(0.062, 0.1601), Vector2(0.069, 0.1334), Vector2(0.074, 0.1067), Vector2(0.077, 0.0812),
			Vector2(0.078, 0.0603), Vector2(0.079, 0.0394), Vector2(0.087, 0.0302), Vector2(0.090, 0.0197), Vector2(0.090, 0.0000)], 72, RIM, Color("#a9adb2"))
	for p: Part in [tyre, rim]:
		var mi := MeshInstance3D.new()
		mi.mesh = p.mesh()
		mi.material_override = _mat
		spin.add_child(mi)


## Triangles with smooth normals in the film shader's layout: UV = (part, gloss), CUSTOM0 = the point
## before the nose and tail were raked.
class Part:
	extends RefCounted

	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var rest := PackedFloat32Array()
	var ids := PackedInt32Array()
	## -1 puts what follows on the left side.
	var mirror := 1.0

	## A sheet of points, smooth all over. It faces away from `middle` (`facing` -1: towards it).
	## `bend` moves the points after their rest places are kept.
	func grid(rows: Array[PackedVector3Array], part: int, gloss: float, colour: Color, middle: Vector3,
			bend := Callable(), facing := 1.0) -> void:
		var n := rows.size()
		var m := rows[0].size()
		var at := PackedVector3Array()
		at.resize(n * m)
		for i in n:
			for j in m:
				at[i * m + j] = bend.call(rows[i][j]) if bend.is_valid() else rows[i][j]
		var sum := PackedVector3Array()
		sum.resize(n * m)
		var tris := PackedInt32Array()
		var vote := 0.0
		for i in n - 1:
			for j in m - 1:
				var a := i * m + j
				for t: Array in [[a, a + 1, a + m + 1], [a, a + m + 1, a + m]]:
					var c := (at[t[1]] - at[t[0]]).cross(at[t[2]] - at[t[0]])
					if c.length_squared() < 1e-18:
						continue
					vote += c.dot((at[t[0]] + at[t[1]] + at[t[2]]) / 3.0 - middle)
					for k: int in t:
						sum[k] += c
					tris.append_array(PackedInt32Array(t))
		var flip := vote * facing < 0.0
		var base := pos.size()
		for k in n * m:
			var v := sum[k].normalized() * (-1.0 if flip else 1.0)
			var r := rows[k / m][k % m]
			_vertex(at[k], v, r, part, gloss, colour)
		_faces(tris, base, flip)

	func _vertex(p: Vector3, v: Vector3, r: Vector3, part: int, gloss: float, colour: Color) -> void:
		var s := Vector3(mirror, 1, 1)
		pos.append(p * s)
		nrm.append(v * s)
		col.append(colour)
		uv.append(Vector2(part, gloss))
		rest.append_array(PackedFloat32Array([r.x * mirror, r.y, r.z]))

	## Godot's front faces are clockwise.
	func _faces(tris: PackedInt32Array, base: int, flip: bool) -> void:
		var swap := flip == (mirror < 0.0)
		for i in range(0, tris.size(), 3):
			ids.append(base + tris[i])
			ids.append(base + tris[i + (2 if swap else 1)])
			ids.append(base + tris[i + (1 if swap else 2)])

	## Any mesh, placed by `x`.
	func raw(verts: PackedVector3Array, norms: PackedVector3Array, tris: PackedInt32Array, x: Transform3D, part: int, gloss: float, colour: Color) -> void:
		var base := pos.size()
		var nb := x.basis.inverse().transposed()
		for i in verts.size():
			var p := x * verts[i]
			_vertex(p, (nb * norms[i]).normalized(), p, part, gloss, colour)
		for t in tris:
			ids.append(base + t)

	## A rounded block: a ball at `power` 2, nearly a box at 10.
	func blob(centre: Vector3, half: Vector3, power: float, part: int, gloss: float, colour: Color, turn := Vector3.ZERO) -> void:
		var rows: Array[PackedVector3Array] = []
		var b := Basis.from_euler(turn)
		var steps := 16 if power < 8.0 else 20
		for i in steps + 1:
			var v := PI * (float(i) / steps - 0.5)
			var row := PackedVector3Array()
			for j in steps * 2 + 1:
				var u := TAU * j / (steps * 2.0)
				var d := Vector3(cos(v) * cos(u), sin(v), cos(v) * sin(u))
				# Along the longest axis of a flat block the rings still meet its corners.
				var k := pow(pow(absf(d.x), power) + pow(absf(d.y), power) + pow(absf(d.z), power), -1.0 / power)
				row.append(centre + b * (d * k * half))
			rows.append(row)
		grid(rows, part, gloss, colour, centre)

	func tube(line: PackedVector3Array, radius: float, part: int, gloss: float, colour: Color, hollow := false) -> void:
		var rows: Array[PackedVector3Array] = []
		var n := line.size()
		var up := Vector3.UP
		for i in n:
			var along := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
			if absf(along.dot(up)) > 0.95:
				up = Vector3.RIGHT if absf(along.x) < 0.9 else Vector3.BACK
			var a := along.cross(up).normalized()
			var b := a.cross(along)
			var ring := PackedVector3Array()
			for k in 11:
				var t := TAU * k / 10.0
				ring.append(line[i] + (a * cos(t) + b * sin(t)) * radius)
			if i == 0 and not hollow:
				rows.append(_dot(line[0], 11))
			rows.append(ring)
			if i == n - 1 and not hollow:
				rows.append(_dot(line[i], 11))
		# Outwards is away from the tube's own middle, piece by piece.
		for i in rows.size() - 1:
			var mid := Vector3.ZERO
			for p in rows[i]:
				mid += p
			for p in rows[i + 1]:
				mid += p
			mid /= 22.0
			if i == 0 and not hollow:
				mid = line[1]
			elif i == rows.size() - 2 and not hollow:
				mid = line[n - 2]
			grid([rows[i], rows[i + 1]], part, gloss, colour, mid)

	func _dot(p: Vector3, n: int) -> PackedVector3Array:
		var out := PackedVector3Array()
		for i in n:
			out.append(p)
		return out

	func _around(axis: Vector3) -> Basis:
		var a := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
		return Basis(a, a.cross(axis), axis)

	func disc(centre: Vector3, axis: Vector3, radius: float, height: float, part: int, colour: Color) -> void:
		var b := _around(axis)
		var rows: Array[PackedVector3Array] = []
		for q: Vector2 in [Vector2(1.0, 0.0), Vector2(1.0, 0.75), Vector2(0.88, 1.0), Vector2(0.0, 1.0)]:
			var row := PackedVector3Array()
			for k in 25:
				var t := TAU * k / 24.0
				row.append(centre + b * Vector3(cos(t) * radius * q.x, sin(t) * radius * q.x, height * q.y))
			rows.append(row)
		grid(rows, part, 0.7, colour, centre)

	func ring(centre: Vector3, axis: Vector3, radius: float, thick: float, part: int, colour: Color) -> void:
		var b := _around(axis)
		var rows: Array[PackedVector3Array] = []
		for i in 33:
			var t := TAU * i / 32.0
			var c := Vector3(cos(t), sin(t), 0.0)
			var row := PackedVector3Array()
			for k in 9:
				var a := TAU * k / 8.0
				row.append(centre + b * (c * (radius + cos(a) * thick) + Vector3(0, 0, sin(a) * thick)))
			rows.append(row)
		grid(rows, part, 0.9, colour, centre)

	## Turned about the axle: `profile` is (outwards, radius). `across`: gloss carries the place
	## across the tread, 0 to 1.
	func lathe(profile: Array[Vector2], sides: int, part: int, colour: Color, across := false) -> void:
		var base := pos.size()
		var n := profile.size()
		for i in n:
			var d := profile[mini(i + 1, n - 1)] - profile[maxi(i - 1, 0)]
			var out := Vector2(-d.y, d.x).normalized()  # (outwards, radial)
			for k in sides + 1:
				var t := TAU * k / sides
				var r := Vector3(0, sin(t), cos(t))
				var p := Vector3(profile[i].x, 0, 0) + r * profile[i].y
				_vertex(p, Vector3(out.x, 0, 0) + r * out.y, p, part, float(i) / (n - 1) if across else 0.4, colour)
		var tris := PackedInt32Array()
		for i in n - 1:
			for k in sides:
				var a := base + i * (sides + 1) + k
				tris.append_array(PackedInt32Array([a, a + 1, a + sides + 2, a, a + sides + 2, a + sides + 1]))
		# Wind each by its normals.
		for i in range(0, tris.size(), 3):
			var c := (pos[tris[i + 1]] - pos[tris[i]]).cross(pos[tris[i + 2]] - pos[tris[i]])
			var good := c.dot(nrm[tris[i]] + nrm[tris[i + 1]] + nrm[tris[i + 2]]) < 0.0
			ids.append(tris[i])
			ids.append(tris[i + (1 if good else 2)])
			ids.append(tris[i + (2 if good else 1)])

	func mesh() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pos
		arr[Mesh.ARRAY_NORMAL] = nrm
		arr[Mesh.ARRAY_COLOR] = col
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_CUSTOM0] = rest
		arr[Mesh.ARRAY_INDEX] = ids
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		return m
