extends MeshInstance3D
## One cabin-relative draw for the water, rubber and its contact history. There is
## no render target to keep alive when the driver's seat is out of view.

const Cabin := preload("res://scripts/cabin.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Access := preload("res://scripts/access.gd")
## Loaded with the pane: a `preload` here leaves an engine load token at exit (TD-22).
const FULL := "res://shaders/windscreen.gdshader"

## A half starts at its eased endpoint. Duration zero reports a stop or an
## intermittent pause, and elapsed time lets the mixer catch up to this frame.
signal wiper_motion(duration: float, elapsed: float, knock: bool)

## Pivot and rubber radii in pane metres, followed by parked and raised angles
## anticlockwise from the right. Match the rubber and travel to each opening.
const FITS := {
	"hatch": [
		[Vector4(-0.56, 0.101, 0.032, 0.500), Vector2(5.0, 98.0)],
		[Vector4(0.07, 0.103, 0.032, 0.470), Vector2(5.0, 104.0)],
	],
	"bolonez": [
		[Vector4(-0.55, 0.099, 0.032, 0.455), Vector2(5.0, 100.0)],
		[Vector4(0.08, 0.101, 0.032, 0.470), Vector2(5.0, 104.0)],
	],
	"mjata": [
		[Vector4(-0.48, 0.045, 0.026, 0.355), Vector2(4.0, 106.0)],
		[Vector4(0.13, 0.046, 0.026, 0.330), Vector2(5.0, 101.0)],
	],
	"tt": [
		[Vector4(-0.46, 0.047, 0.027, 0.505), Vector2(4.0, 99.0)],
		[Vector4(0.10, 0.052, 0.027, 0.480), Vector2(7.0, 107.0)],
	],
	"paszat": [
		[Vector4(-0.58, 0.110, 0.032, 0.500), Vector2(5.0, 97.0)],
		[Vector4(0.05, 0.112, 0.032, 0.505), Vector2(5.0, 97.0)],
	],
	"kadilak": [
		[Vector4(-0.68, 0.150, 0.035, 0.630), Vector2(3.0, 51.0)],
		[Vector4(0.05, 0.150, 0.035, 0.625), Vector2(3.0, 51.0)],
	],
	"gr86": [
		[Vector4(-0.54, 0.056, 0.030, 0.545), Vector2(5.0, 91.0)],
		[Vector4(0.08, 0.064, 0.030, 0.455), Vector2(7.0, 107.0)],
	],
	"porsza": [
		[Vector4(-0.44, 0.066, 0.028, 0.470), Vector2(5.0, 96.0)],
		[Vector4(0.08, 0.070, 0.028, 0.445), Vector2(5.0, 104.0)],
	],
	"bawarka": [
		[Vector4(-0.57, 0.050, 0.031, 0.540), Vector2(5.0, 93.0)],
		[Vector4(0.06, 0.054, 0.031, 0.540), Vector2(5.0, 93.0)],
	],
	"mruczelago": [
		[Vector4(-0.57, 0.044, 0.030, 0.590), Vector2(4.0, 91.0)],
		[Vector4(0.10, 0.050, 0.030, 0.545), Vector2(5.0, 101.0)],
	],
}
const HALF_WIDTH := 0.006
const LIP := 0.023
const HEADER_CLEARANCE := 0.010
const SHELF_CLEARANCE := 0.009
## A small depth-only setback keeps the swinging boar's rear silhouette in
## front of the water. XY projection and pane-space contact stay on the glass.
const DEPTH_SETBACK := 0.13

const HALF_SECONDS := Vector2(0.65, 0.34)
const DRIZZLE_GAP := 4.0
const DRY_SECONDS := 1.2
const REWET_SECONDS := Vector2(4.5, 1.5)
const MAX_STEP := 0.25
const FLOW_SMOOTH := 4.0
const FLOW_SPEED := 30.0
const FLOW_Y := Vector2(-0.012, 0.080)
const FLOW_X := Vector2(0.001, 0.009)
const CALM_FLOW := 0.35

static var _simple_shader: Shader

var warmed := false
var foot: Vector3
var up: Vector3
var _rubber: Array[Vector4] = []
var _sweeps: Array[Vector2] = []
var _full := ShaderMaterial.new()
var _simple := ShaderMaterial.new()
var _preview_material: Material
var _live_visible := false
var _stroke := Stroke.new()
var _speed := 0.0
var _offset := Vector2.ZERO


class Stroke:
	## Keep the active and preceding half-stroke even at rest. For any point
	## the preceding stroke's exit is the inverse of the active stroke's entry.
	enum { PARKED, OUT, BACK, REST }
	var phase := PARKED
	var time := 0.0
	var start := 0.0
	var duration := 0.0
	var returning := false
	var previous_end := 0.0
	var previous_duration := 0.0
	var strength := 0.0
	var stopped := -1.0
	var parked_at := 0.0
	var last_pending := false

	func _start_half(at: float, back: bool) -> void:
		previous_end = start + duration
		previous_duration = duration
		start = at
		duration = lerpf(HALF_SECONDS.x, HALF_SECONDS.y, strength)
		returning = back
		phase = BACK if back else OUT

	## Clock events use the frame's rain sample and exact half-stroke endpoints.
	## An active round trip always finishes before the queued final round trip.
	func advance(dt: float, rain: float) -> void:
		var before := time
		if rain > 0.0:
			strength = rain
			stopped = -1.0
			last_pending = false
			if phase == PARKED:
				_start_half(before, false)
				return  # The first wet frame shows the parked blades.
		elif stopped < 0.0:
			if phase == PARKED:
				return
			stopped = before
			last_pending = true
		time += dt
		var end := start + duration
		if phase == OUT and time >= end:
			_start_half(end, true)
		elif phase == BACK and time >= end:
			if stopped >= 0.0 and not last_pending:
				parked_at = end
				phase = PARKED
			else:
				phase = REST
		if phase == REST:
			var rest := DRIZZLE_GAP * pow(1.0 - strength, 3.0) if not last_pending else 0.0
			var next := maxf(end + rest, before)
			if time >= next:
				last_pending = false
				_start_half(next, false)

	func film() -> float:
		if strength == 0.0:
			return 0.0
		return 1.0 if phase != PARKED else 1.0 - smoothstep(0.0, DRY_SECONDS, time - parked_at)

	func travel() -> float:
		var u := clampf((time - start) / maxf(duration, 0.001), 0.0, 1.0)
		return (1.0 - cos(PI * u)) * 0.5


func _init() -> void:
	name = "Windscreen"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()


## The header is seen from the driver's eye. Clip each station interval
## independently so a shaped header can recess again beyond a low station.
func fit(cabin: Cabin, id: String) -> void:
	var low := cabin.glass_low
	var high := cabin.glass_high
	foot = Vector3(0.0, low.y, low.z)
	var rise := Vector3(0.0, high.y - low.y, high.z - low.z)
	up = rise.normalized()
	var height := rise.length()
	var plane := Plane(Vector3.RIGHT.cross(up), foot)
	var floor := LIP
	var crossing: Variant = plane.intersects_segment(cabin.glass_shelf[0], cabin.glass_shelf[1])
	if crossing is Vector3:
		floor = maxf(floor, (crossing - foot).dot(up) + SHELF_CLEARANCE)
	var trim := float(Cabin.PROFILES[id][Cabin.PILLAR]) * 0.5 + LIP
	var lo := lerpf(low.x, high.x, floor / height) - trim
	var hi := lerpf(high.x, low.x, LIP / height) - trim
	var opening := PackedVector2Array([Vector2(-lo, floor), Vector2(lo, floor),
			Vector2(hi, height - LIP), Vector2(-hi, height - LIP)])
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stations := cabin.glass_opening
	if stations.is_empty():
		_add_section(builder, opening)
	else:
		var section := opening
		var eye := cabin.eye
		for i in stations.size():
			var seam := Plane((stations[i] - eye).cross(Vector3.UP).normalized(), eye)
			var left := _clip(section, seam, false)
			if i > 0:
				var clearance := Vector3.DOWN * HEADER_CLEARANCE
				var header := Plane((stations[i - 1] + clearance - eye).cross(stations[i] + clearance - eye).normalized(), eye)
				left = _clip(left, header, true)
			_add_section(builder, left)
			section = _clip(section, seam, true)
		_add_section(builder, section)
	mesh = builder.commit()
	var full := load(FULL) as Shader
	if _simple_shader == null:
		_simple_shader = Shader.new()
		_simple_shader.code = full.code.replace("shader_type spatial;", "shader_type spatial;\n#define SIMPLE_GLASS")
	_full.shader = full
	_simple.shader = _simple_shader
	for i in 2:
		var blade: Array = FITS[id][i]
		_rubber.append(blade[0])
		var degrees: Vector2 = blade[1]
		_sweeps.append(degrees * (PI / 180.0))
	for material: ShaderMaterial in [_full, _simple]:
		material.render_priority = 3
		material.set_shader_parameter(&"blade_one", _rubber[0])
		material.set_shader_parameter(&"blade_two", _rubber[1])
		material.set_shader_parameter(&"rubber_width", HALF_WIDTH)
		material.set_shader_parameter(&"depth_setback", DEPTH_SETBACK)
	material_override = _full


func on_glass(p: Vector2) -> Vector3:
	return foot + Vector3.RIGHT * p.x + up * p.y


func _clip(polygon: PackedVector2Array, plane: Plane, positive: bool) -> PackedVector2Array:
	var clipped := PackedVector2Array()
	var side := 1.0 if positive else -1.0
	for i in polygon.size():
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		var da := plane.distance_to(on_glass(a))
		var db := plane.distance_to(on_glass(b))
		if da * side >= 0.0:
			clipped.append(a)
		if da * db < 0.0:
			clipped.append(a.lerp(b, da / (da - db)))
	return clipped


func _add_section(builder: SurfaceTool, polygon: PackedVector2Array) -> void:
	for i in range(1, polygon.size() - 1):
		for p: Vector2 in [polygon[0], polygon[i], polygon[i + 1]]:
			builder.set_uv(p)
			builder.add_vertex(on_glass(p))


## A warm pane stays hidden during subsequent previews, with the live stroke
## and its material ready to return when the driving camera takes over.
func begin_preview() -> void:
	_preview_material = material_override
	hide()


## The covered camera submits both transparent pipelines. Zero alpha keeps
## even the diagnostic pane out of the covered draw.
func warm_preview(simple: bool) -> void:
	var material := _simple if simple else _full
	material.set_shader_parameter(&"warming", true)
	material_override = material
	show()


func finish_preview() -> void:
	if _preview_material == null:
		return
	material_override = _preview_material
	_preview_material = null
	_full.set_shader_parameter(&"warming", false)
	_simple.set_shader_parameter(&"warming", false)
	visible = _live_visible


## Called on a genuine camera handoff or season change, so the next entry
## starts with fresh water and a parked mechanism.
func leave() -> void:
	if visible or _stroke.strength > 0.0:
		if _stroke.phase == Stroke.OUT or _stroke.phase == Stroke.BACK:
			wiper_motion.emit(0.0, 0.0, false)
		_live_visible = false
		hide()
		_stroke = Stroke.new()
		_offset = Vector2.ZERO
		_speed = 0.0


## Only the final Inside frame calls this. Oversized deltas are discarded so
## a stalled frame comes back to the same place in the stroke.
func drive(dt: float, rain: float, speed: float, mode: String) -> void:
	if _preview_material != null:
		return
	if _stroke.strength == 0.0 and rain <= 0.0 and mode != "debug":
		return
	var step := dt if dt <= MAX_STEP else 0.0
	var phase: int = _stroke.phase
	var start := _stroke.start
	_stroke.advance(step, rain)
	if mode != "debug":
		_report_motion(phase, start)
	var film := _stroke.film()
	if film <= 0.0 and mode != "debug":
		leave()
		return
	var blocks := Tiers.blocks or Tiers.level == Tiers.BLOCKS
	var material := _simple if blocks or mode == "simple" or not bool(Tiers.value(Tiers.level, "lens_windscreen_full", true)) else _full
	if material_override != material:
		material_override = material
	material.set_shader_parameter(&"debug_pane", mode == "debug")
	if mode != "debug":
		var flow := _flow(step, speed)
		var time := _stroke.time
		var wet_at := time if _stroke.stopped < 0.0 else _stroke.stopped
		material.set_shader_parameter(&"rain", Vector4(time, wet_at, _stroke.strength, film))
		material.set_shader_parameter(&"rewet", lerpf(REWET_SECONDS.x, REWET_SECONDS.y, _stroke.strength))
		material.set_shader_parameter(&"stroke", Vector4(_stroke.start, _stroke.duration, _stroke.previous_end, _stroke.previous_duration))
		var travel := _stroke.travel()
		material.set_shader_parameter(&"angles_one", _angles(_sweeps[0], travel))
		material.set_shader_parameter(&"angles_two", _angles(_sweeps[1], travel))
		material.set_shader_parameter(&"draw_blades", mode != "noblades")
		material.set_shader_parameter(&"motion", Vector4(_offset.x, _offset.y, flow.x, flow.y))
		material.set_shader_parameter(&"stretch", 0.0 if Access.calm else _speed)
		if material == _simple:
			material.set_shader_parameter(&"blocks", blocks)
	_live_visible = true
	show()


## The renderer and the mixer use the same endpoints, including the knock at
## park. Drizzle can rest there, so its next outward rub begins without a knock.
func _report_motion(phase: int, start: float) -> void:
	if phase == _stroke.phase and start == _stroke.start:
		return
	if _stroke.phase == Stroke.OUT or _stroke.phase == Stroke.BACK:
		var knock := _stroke.returning or phase == Stroke.BACK
		wiper_motion.emit(_stroke.duration, _stroke.time - _stroke.start, knock)
	elif phase == Stroke.BACK:
		wiper_motion.emit(0.0, _stroke.time - (_stroke.start + _stroke.duration), true)


func _flow(dt: float, speed: float) -> Vector2:
	_speed = lerpf(_speed, clampf(absf(speed) / FLOW_SPEED, 0.0, 1.0), 1.0 - exp(-FLOW_SMOOTH * dt))
	var flow := Vector2(lerpf(FLOW_X.x, FLOW_X.y, _speed), lerpf(FLOW_Y.x, FLOW_Y.y, _speed))
	if Access.calm:
		flow = Vector2(FLOW_X.x, FLOW_Y.x) * CALM_FLOW
	_offset += flow * dt
	return flow


func _angles(sweep: Vector2, travel: float) -> Vector3:
	var a := sweep.y if _stroke.returning else sweep.x
	var b := sweep.x if _stroke.returning else sweep.y
	return Vector3(a, b, lerpf(a, b, travel))
