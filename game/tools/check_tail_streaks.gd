extends SceneTree
## Wet-night rear lights on every car (F, 2026-12-10, on the reel takes: "we have rear lights only
## on our car, not on the others"). PR #1448 gave the player's road-light mesh two red streaks behind
## the rear lamps, but traffic kept one round red blob behind the middle of the car. The root cause
## was a fork in Models.headlight_pools: only a mesh built with `player_lamps` got streaks, and the
## glow shader shortened and wet-gated only `player_beams`. This check keeps one path:
##   1. a traffic mesh (`twin`) has two streaks, one each side of the car, with UV.y 0..1 along them,
##      and no red vertex on the car's centre line (the old blob);
##   2. glow.gdshader treats `soft_fan` meshes' tails like the player's (shortened, wet only), and
##      every car's headlight fan is smooth on every night, dry too (F, 2026-12-10);
##   3. every road vehicle builds its beams with twin lamp geometry and enables its smooth fan.
##   4. the player's headlight glow and spotlight have intermediate energies at dusk.
## No map, no renderer (CI quick).
## Prints `check_tail_streaks: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_tail_streaks.gd

const Models := preload("res://scripts/models.gd")
const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Lorries := preload("res://scripts/lorries.gd")

var _fails: PackedStringArray = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	for kind in Models.TRAFFIC.size():
		var template := float(Traffic.LENGTH[kind]) * 0.5
		var spread := 0.85 if kind == Traffic.Kind.BUS else 0.6
		var mesh := Models.headlight_pools(template, spread, 13.0, true, 0.42, null, true)
		_check_mesh("family %d" % kind, mesh, template)
		for shape in Models.TRAFFIC[kind].size():
			var row: Dictionary = Models.TRAFFIC[kind][shape]
			_check_roots(mesh, template, Traffic.beam_half_lengths(kind), shape + 8, row)
	var glow := FileAccess.get_file_as_string("res://shaders/glow.gdshader")
	var decode := RegEx.create_from_string("int shape = ([^;]+);").search(glow)
	var shape := Expression.new()
	if decode == null or shape.parse(decode.get_string(1).replace("INSTANCE_CUSTOM.a", "alpha"), ["alpha"]) != OK:
		_fail("glow.gdshader: could not read the fleet shape decoder")
	else:
		for alpha in 512:
			if shape.execute([float(alpha)], null, false) != (alpha & 3):
				_fail("glow.gdshader: the road pools read lamp flags as shape")
				break
	if not glow.contains("INSTANCE_CUSTOM.a < 0.0") or glow.count("INSTANCE_CUSTOM") != 4 \
			or not glow.contains("if (tail > 0.5 && INSTANCE_CUSTOM.b >= 2.0 * float(LORRY_LIVERY))"):
		_fail("glow.gdshader: only the fleet shape, lifted-car visibility and a lorry's trailer may read custom data")
	if not glow.contains("float tail = max(player, float(soft_fan)) * step(0.0, VERTEX.z);"):
		_fail("glow.gdshader: traffic (soft_fan) tails are not shortened and wet-gated like the player's")
	if not glow.contains("smooth_beam = max(player, float(soft_fan));"):
		_fail("glow.gdshader: the cars' headlight fans are banded again on some nights (F: smooth always)")
	if not glow.contains("COLOR.a *= mix(1.0, wet * (1.0 + 0.65 * braking), tail);"):
		_fail("glow.gdshader: the red tail streaks are no longer wet-only")
	if decode == null or not decode.get_string(1).contains("& 31") \
			or not glow.contains("fleet_template_half - fleet_half[shape]") \
			or not glow.contains("mix(offset, -offset, tail)") \
			or glow.find("VERTEX.z += mix(offset, -offset, tail)") > glow.find("VERTEX.z -= tail * UV.y"):
		_fail("glow.gdshader: fleet roots must select the packed shape before shortening the tails")
	var traffic := FileAccess.get_file_as_string("res://scripts/traffic.gd")
	if not traffic.contains('set_instance_shader_parameter(&"fleet_half", beam_half_lengths(k))') \
			or not traffic.contains('set_instance_shader_parameter(&"fleet_template_half", LENGTH[k] * 0.5)'):
		_fail("traffic beam instances must receive the family lengths and template half-length")
	_check_callers("res://scripts")
	_check_player_headlights()
	if _fails.is_empty():
		print("check_tail_streaks: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_tail_streaks: FAIL ", f)
		quit(1)


## Exercise the real car's light setter after the lamp materials and spotlight exist.
func _check_player_headlights() -> void:
	var car := Car.new()
	root.add_child(car)
	var beam_verts: PackedVector3Array = car._night_beams.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if car.tail_starts.size() != 2 or car.tail_starts[0].x >= 0.0 or car.tail_starts[1].x <= 0.0:
		_fail("car.gd: the player must expose a wet mark anchor under each tail light")
	for at in car.tail_starts:
		if not beam_verts.has(at):
			_fail("car.gd: a wet mark anchor must match the fitted tail streak's root")
	var spot := car._spot
	var lamp := car._headlights[0]
	var spot_day := spot.light_energy
	var lamp_day := lamp.emission_energy_multiplier
	if spot.visible or not is_zero_approx(spot_day):
		_fail("car.gd: the daytime spot must be hidden and have zero energy")
	car.lights = 0.3
	var spot_dusk := spot.light_energy
	var lamp_dusk := lamp.emission_energy_multiplier
	if not spot.visible:
		_fail("car.gd: the dusk spot is hidden")
	car.lights = 0.305
	if spot.light_energy != spot_dusk or lamp.emission_energy_multiplier != lamp_dusk:
		_fail("car.gd: a light change under 0.01 updated the spotlight or lamp")
	car.flash_lights()
	car._process(0.01)
	if not is_equal_approx(lamp.emission_energy_multiplier, 4.0) or spot.light_energy != spot_dusk:
		_fail("car.gd: a manual flash must brighten only the headlamps")
	car._process(0.6)
	if lamp.emission_energy_multiplier != lamp_dusk:
		_fail("car.gd: a manual flash must return to the dusk emission")
	car.lights = 1.0
	if not (spot_day < spot_dusk and spot_dusk < spot.light_energy):
		_fail("car.gd: the spotlight must fade between its day and night energies")
	if not (lamp_day < lamp_dusk and lamp_dusk < lamp.emission_energy_multiplier):
		_fail("car.gd: the headlamps must fade between their day and night energies")
	car.lights = 0.005
	car.lights = 0.0
	if spot.visible or not is_zero_approx(spot.light_energy) or not is_zero_approx(lamp.emission_energy_multiplier):
		_fail("car.gd: the last step to day must turn off the spotlight and headlamps")
	car.free()


## Walk the game scripts so new vehicles cannot bring back the centre disc or banded fan.
func _check_callers(dir: String) -> void:
	var calls := RegEx.create_from_string(
		"(?:(\\w+)\\.mesh\\s*=\\s*)?\\b\\w+\\.headlight_pools\\s*\\((?<args>(?:[^()]++|\\((?&args)\\))*)\\)")
	var twin := RegEx.create_from_string(",\\s*true\\s*,[^,]+,\\s*null\\s*,\\s*true\\s*$")
	# A player beam can choose the single fan and expose the fitted anchors to wet marks.
	var player := RegEx.create_from_string(",\\s*true\\s*,[^,]+,\\s*(?!null\\b)\\w+\\s*(,\\s*false\\s*,[^,]+(,\\s*\\w+)?\\s*)?$")
	for file: String in DirAccess.get_files_at(dir):
		if not file.ends_with(".gd") or file == "trams.gd":
			continue
		var path := dir.path_join(file)
		var source := FileAccess.get_file_as_string(path)
		for call: RegExMatch in calls.search_all(source):
			var args := call.get_string("args")
			var mesh := call.get_string(1)
			var is_twin := twin.search(args) != null
			var is_player := player.search(args) != null
			var mesh_instance := RegEx.create_from_string("\\b(\\w+)\\.multimesh\\s*=\\s*%s\\b" % mesh).search(source)
			if mesh_instance != null:
				mesh = mesh_instance.get_string(1)
			var param := "soft_fan" if is_twin else "player_beams"
			var smooth := RegEx.create_from_string(
				'\\b%s\\.set_instance_shader_parameter\\(\\s*&?"%s"\\s*,\\s*true\\s*\\)' % [mesh, param])
			if not (is_twin or is_player) or mesh.is_empty() or smooth.search(source) == null:
				var line := source.substr(0, call.get_start()).count("\n") + 1
				_fail("%s:%d: use twin and soft_fan, or player lamps and player_beams" % [path, line])
	for child: String in DirAccess.get_directories_at(dir):
		_check_callers(dir.path_join(child))


func _check_mesh(name: String, mesh: ArrayMesh, half_length: float) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	if uvs.size() != verts.size():
		_fail("%s: the mesh has no UV per vertex (the shader cannot shorten the streaks)" % name)
		return
	var left := 0
	var right := 0
	var max_uv := 0.0
	for i in verts.size():
		var p := verts[i]
		if p.z < half_length - 0.01 or colors[i].g > 0.5:
			continue
		if absf(p.x) < 0.2 and colors[i].a > 0.0:
			_fail("%s: a lit red vertex on the centre line at %s (the old blob)" % [name, p])
		if p.x < 0.0:
			left += 1
		else:
			right += 1
		max_uv = maxf(max_uv, uvs[i].y)
	if left == 0 or right == 0:
		_fail("%s: tail streaks left %d right %d vertices (want both sides)" % [name, left, right])
	if absf(max_uv - 1.0) > 0.01:
		_fail("%s: streak UV.y runs to %.2f, not 1" % [name, max_uv])


## A lorry's origin is its hitch (lorries.gd): its nose is lengths[shape] ahead and glow.gdshader moves
## its streaks on to LORRY_REAR behind it.
func _check_roots(mesh: ArrayMesh, template: float, lengths: Vector4, packed: int, row: Dictionary) -> void:
	var offset := template - lengths[packed % 4]
	var half: float = row.size.z * 0.5
	var nose := half
	var tail := half
	var behind := 0.0
	if row.name == "lorry":
		nose = Lorries.FRONT
		tail = Lorries.REAR
		behind = Lorries.REAR - lengths[packed % 4]
	var fan := -INF
	var roots := Vector2(INF, INF)
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in verts.size():
		var p := verts[i]
		if p.z < 0.0:
			fan = maxf(fan, p.z + offset)
		elif is_zero_approx(uvs[i].y):
			var side := 0 if p.x < 0.0 else 1
			roots[side] = minf(roots[side], p.z - offset + behind)
	if absf(fan + nose + 0.2) > 0.01 or absf(roots.x - tail) > 0.01 or absf(roots.y - tail) > 0.01:
		_fail("%s: fan %.3f and streak roots %s do not meet nose %.3f and tail %.3f" % [row.name, fan, roots, nose, tail])


func _fail(msg: String) -> void:
	_fails.append(msg)
