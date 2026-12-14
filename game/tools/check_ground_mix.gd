extends SceneTree
## G9: RG8 occlusion survives the slice merge, with transparent alpha wherever asphalt is absent.

const MapBuilder := preload("res://scripts/map_builder.gd")


func _initialize() -> void:
	var map := MapBuilder.new()
	var rg := PackedByteArray([4, 27, 63, 80, 115, 146, 183, 211])
	var ao := Image.create_from_data(2, 2, false, Image.FORMAT_RG8, rg)
	var empty := map._ao_with_ground(ao, Vector2i.ZERO, 1.0)
	var expected_empty := PackedByteArray([4, 27, 0, 0, 63, 80, 0, 0, 115, 146, 0, 0, 183, 211, 0, 0])
	if empty.get_format() != Image.FORMAT_RGBA8 or empty.get_data() != expected_empty:
		_fail(map, "missing ground mix must preserve RG and zero BA")
		return

	map._grounds_size = Vector2i(2, 2)
	map._grounds = PackedByteArray([0, 0, 79, 160, 12, 255, 255, 0])
	# Start one metre into the coarse grid. Fine texel centres straddle both coarse boundaries.
	var mixed := map._ao_with_ground(ao, Vector2i.ONE, 1.0)
	var expected_mixed := PackedByteArray([4, 27, 0, 0, 63, 80, 79, 160, 115, 146, 12, 255, 183, 211, 255, 0])
	if mixed.get_format() != Image.FORMAT_RGBA8 or mixed.get_data() != expected_mixed:
		_fail(map, "ground mix must sample coarse texels at the fine texel centres and preserve RG")
		return
	map.free()
	print("check_ground_mix: OK")
	quit()


func _fail(map: Node, why: String) -> void:
	map.free()
	printerr("check_ground_mix: FAIL G9: " + why)
	quit(1)
