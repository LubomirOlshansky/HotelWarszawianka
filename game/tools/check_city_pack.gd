extends SceneTree
## Exercise the final packing pass with an ordinary resource and no map or renderer.

const CityPack := preload("res://tools/city_pack.gd")
const PATH := "user://check_city_pack.res"
const PAYLOAD := &"city_payload"


func _initialize() -> void:
	var problem := _check()
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)
	if problem.is_empty():
		print("check_city_pack: OK (Godot load, 64 KiB header, skip and corrupt header)")
	else:
		print("check_city_pack: FAIL " + problem)
	quit(0 if problem.is_empty() else 1)


func _check() -> String:
	var resource := Resource.new()
	var payload := PackedByteArray()
	payload.resize(2 * CityPack.BLOCK_SIZE)
	for i in payload.size():
		payload[i] = i % 111
	resource.set_meta(PAYLOAD, payload)
	if ResourceSaver.save(resource, PATH, ResourceSaver.FLAG_COMPRESS) != OK:
		return "could not save fixture"
	# Make the serialized data an exact multiple of the new block size, including its metadata.
	var original := FileAccess.get_file_as_bytes(PATH)
	if original.decode_u32(8) != 4096:
		return "fixture should start with Godot's 4 KiB blocks"
	payload.resize(payload.size() - (original.decode_u32(12) % CityPack.BLOCK_SIZE))
	resource.set_meta(PAYLOAD, payload)
	if ResourceSaver.save(resource, PATH, ResourceSaver.FLAG_COMPRESS) != OK:
		return "could not save block-aligned fixture"
	if CityPack.pack_files([PATH]) != OK:
		return "could not pack fixture"
	var packed := FileAccess.get_file_as_bytes(PATH)
	if packed.slice(0, 4).get_string_from_ascii() != "RSCC" or packed.decode_u32(8) != 65536:
		return "packed resource needs an RSCC header with 64 KiB blocks"
	if packed.decode_u32(12) != 2 * CityPack.BLOCK_SIZE:
		return "fixture misses the exact block boundary (%d -> %d bytes)" % [original.decode_u32(12), packed.decode_u32(12)]
	var loaded := ResourceLoader.load(PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	if loaded == null or loaded.get_meta(PAYLOAD) != payload:
		return "Godot loaded different content from the packed resource"
	if CityPack._pack_file(PATH).x != ERR_SKIP or FileAccess.get_file_as_bytes(PATH) != packed:
		return "the second pass must skip the packed resource"
	packed.encode_u32(8, 0)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null or not file.store_buffer(packed):
		return "could not write corrupt fixture"
	file.close()
	if CityPack._pack_file(PATH).x != ERR_FILE_CORRUPT or FileAccess.get_file_as_bytes(PATH) != packed:
		return "a corrupt header must be refused without changing the file"
	return ""
