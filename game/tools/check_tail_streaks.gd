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
##   3. traffic.gd builds its beams with `twin` and sets `soft_fan`.
## No map, no renderer (CI quick).
## Prints `check_tail_streaks: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_tail_streaks.gd

const Models := preload("res://scripts/models.gd")

var _fails: PackedStringArray = []


func _init() -> void:
	for spec: Array in [["car", 2.325, 0.6], ["bus", 9.0, 0.85]]:
		_check_mesh(spec[0], Models.headlight_pools(spec[1], spec[2], 13.0, true, 0.42, null, true), spec[1])
	var glow := FileAccess.get_file_as_string("res://shaders/glow.gdshader")
	if not glow.contains("float tail = max(player, float(soft_fan)) * step(0.0, VERTEX.z);"):
		_fail("glow.gdshader: traffic (soft_fan) tails are not shortened and wet-gated like the player's")
	if not glow.contains("smooth_beam = max(player, float(soft_fan));"):
		_fail("glow.gdshader: the cars' headlight fans are banded again on some nights (F: smooth always)")
	if not glow.contains("COLOR.a *= mix(1.0, wet * (1.0 + 0.65 * braking), tail);"):
		_fail("glow.gdshader: the red tail streaks are no longer wet-only")
	var traffic := FileAccess.get_file_as_string("res://scripts/traffic.gd")
	if not (traffic.contains("0.42, null, true)") and traffic.contains("set_instance_shader_parameter(&\"soft_fan\", true)")):
		_fail("traffic.gd: beams not built with twin=true and soft_fan")
	if _fails.is_empty():
		print("check_tail_streaks: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_tail_streaks: FAIL ", f)
		quit(1)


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


func _fail(msg: String) -> void:
	_fails.append(msg)
