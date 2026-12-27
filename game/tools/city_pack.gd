extends RefCounted
## The city bake's final pass over Godot's RSCC containers. Larger zstd blocks share more
## history while staying seekable by the stock resource loader.

const LEVEL_SETTING := "compression/formats/zstd/compression_level"
const BLOCK_SIZE := 65536
const SAVE_BLOCK_SIZE := 4096
const MAGIC := "RSCC"
const HEADER_SIZE := 16
const MODE := FileAccess.COMPRESSION_ZSTD


static func city_files() -> Array[String]:
	var paths: Array[String] = ["res://map/index.res", "res://map/proxies.scn"]
	_collect("res://map/sectors", paths)
	_collect("res://map/shared", paths)
	return paths


static func _collect(dir: String, paths: Array[String]) -> void:
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() in ["res", "scn"]:
			paths.append(dir.path_join(file))
	for child in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(child), paths)


static func pack_files(paths: Array[String]) -> Error:
	if ProjectSettings.get_setting_with_override(LEVEL_SETTING) != 19:
		push_error("bake_city: %s must be 19 in the editor" % LEVEL_SETTING)
		return ERR_INVALID_PARAMETER
	var start := Time.get_ticks_msec()
	# Workers only assign their own slot in the pre-sized array and touch their own file.
	var results := []
	results.resize(paths.size())
	if not paths.is_empty():
		var pack := func(i: int) -> void: results[i] = _pack_file(paths[i])
		var group := WorkerThreadPool.add_group_task(pack, paths.size(), -1, true)  # high priority: low gets a third of the threads
		WorkerThreadPool.wait_for_group_task_completion(group)
	var count := 0
	var before := 0
	var after := 0
	for i in paths.size():
		var result: Variant = results[i]
		if result == null:
			push_error("bake_city: packing stopped on %s" % paths[i])
			return FAILED
		if result.x == ERR_SKIP:
			continue
		if result.x != OK:
			push_error("bake_city: packing %s: %s" % [paths[i], error_string(result.x)])
			return result.x
		count += 1
		before += result.y
		after += result.z
	print("bake_city: packed %d files %.1f -> %.1f MB in %.1f s" % [
			count, before / 1e6, after / 1e6, (Time.get_ticks_msec() - start) / 1000.0])
	return OK


## Error, original byte count, packed byte count. A skipped file is read but never rewritten.
static func _pack_file(path: String) -> Vector3i:
	var source := FileAccess.get_file_as_bytes(path)
	var raw := _unpack(source)
	if raw.is_empty():
		return Vector3i(ERR_FILE_CORRUPT, 0, 0)
	if source.decode_u32(8) == BLOCK_SIZE:
		return Vector3i(ERR_SKIP, source.size(), source.size())
	var packed := _pack(raw)
	if _unpack(packed) != raw:
		return Vector3i(ERR_INVALID_DATA, 0, 0)
	# Publish only a complete, verified file. A failed write leaves the original file in place.
	var tmp := path + ".packing"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return Vector3i(FileAccess.get_open_error(), 0, 0)
	var written := file.store_buffer(packed)
	file.close()
	var err := ERR_FILE_CANT_WRITE
	if written and FileAccess.get_size(tmp) == packed.size():
		err = DirAccess.rename_absolute(tmp, path)
	if err != OK:
		DirAccess.remove_absolute(tmp)
	return Vector3i(err, source.size(), packed.size())


## RSCC holds the mode, the block size and the raw size, then the compressed sizes and the
## blocks. The table includes a final empty block when the raw size is an exact multiple.
@warning_ignore("integer_division")
static func _unpack(bytes: PackedByteArray) -> PackedByteArray:
	var footer := bytes.size() - MAGIC.length()
	if footer < HEADER_SIZE or bytes.slice(0, 4).get_string_from_ascii() != MAGIC \
			or bytes.slice(footer).get_string_from_ascii() != MAGIC or bytes.decode_u32(4) != MODE:
		return PackedByteArray()
	var block_size := bytes.decode_u32(8)
	var total := bytes.decode_u32(12)
	if block_size not in [SAVE_BLOCK_SIZE, BLOCK_SIZE] or total == 0:
		return PackedByteArray()
	var count := total / block_size + 1
	var offset := HEADER_SIZE + count * 4
	if offset > footer:
		return PackedByteArray()
	var raw := PackedByteArray()
	for i in count:
		var size := bytes.decode_u32(HEADER_SIZE + i * 4)
		var length := mini(block_size, total - raw.size())
		if size == 0 or offset + size > footer:
			return PackedByteArray()
		if length > 0:
			var block := bytes.slice(offset, offset + size).decompress(length, MODE)
			if block.size() != length:
				return PackedByteArray()
			raw.append_array(block)
		offset += size
	return raw if offset == footer else PackedByteArray()


@warning_ignore("integer_division")
static func _pack(raw: PackedByteArray) -> PackedByteArray:
	var count := raw.size() / BLOCK_SIZE + 1
	var packed := MAGIC.to_ascii_buffer()
	packed.resize(HEADER_SIZE + count * 4)
	packed.encode_u32(4, MODE)
	packed.encode_u32(8, BLOCK_SIZE)
	packed.encode_u32(12, raw.size())
	for i in count:
		var block := raw.slice(i * BLOCK_SIZE, (i + 1) * BLOCK_SIZE)
		# PackedByteArray.compress returns no bytes for empty input. Write an empty zstd frame.
		var compressed := "28b52ffd2000010000".hex_decode() if block.is_empty() else block.compress(MODE)
		packed.encode_u32(HEADER_SIZE + i * 4, compressed.size())
		packed.append_array(compressed)
	packed.append_array(MAGIC.to_ascii_buffer())
	return packed
