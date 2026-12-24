extends SceneTree
## Writes a pixel scene's packed frames (pack.py's folder) as the game's resource (pixel_reel.gd).
##   godot --headless --path game --script <repo>/tools/pixel_scenes/pack.gd -- --nosave --in=DIR --out=res://art/scenes/NAME.res

const Reel := preload("res://scripts/pixel_reel.gd")


func _initialize() -> void:
	var from := ""
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--in="):
			from = a.trim_prefix("--in=")
		elif a.begins_with("--out="):
			to = a.trim_prefix("--out=")
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + "/scene.json"))
	var reel := Reel.new()
	reel.size = Vector2i(int(info["w"]), int(info["h"]))
	reel.fps = float(info["fps"])
	reel.first = FileAccess.get_file_as_bytes(from + "/first.webp")
	for i in (info["at"] as Array).size():
		var path := from + "/%03d.webp" % i
		reel.frames.append(FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray())
		reel.at.append(int(info["at"][i][0]))
		reel.at.append(int(info["at"][i][1]))
	var err := ResourceSaver.save(reel, to)
	print(
		(
			"pixel scene %s: %d frames, %d KB (%s)"
			% [to, reel.frames.size(), FileAccess.get_file_as_bytes(to).size() / 1024, error_string(err)]
		)
	)
	quit(0 if err == OK else 1)
