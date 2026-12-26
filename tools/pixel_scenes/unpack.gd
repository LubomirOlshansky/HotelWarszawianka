extends SceneTree
## Writes packed scenes back out as raw pictures (RGB, one after another) and a list of their sizes, so that a new
## film can be cut from an old one (invites.py).
##   godot --headless --path game --script <repo>/tools/pixel_scenes/unpack.gd -- --nosave --out=DIR NAME [NAME ...]


func _initialize() -> void:
	var to := ""
	var names: Array[String] = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			to = a.trim_prefix("--out=")
		elif not a.begins_with("--"):
			names.append(a)
	DirAccess.make_dir_recursive_absolute(to)
	var sizes := {}
	for n in names:
		var film := (load("res://art/scenes/%s.res" % n) as PixelReel).player()
		var out := FileAccess.open("%s/%s.rgb" % [to, n], FileAccess.WRITE)
		for i in film.count():
			film.show(i)
			var rgb := film.image.duplicate() as Image
			rgb.convert(Image.FORMAT_RGB8)
			out.store_buffer(rgb.get_data())
		sizes[n] = [film.count(), film.image.get_height(), film.image.get_width()]
	FileAccess.open(to + "/sizes.json", FileAccess.WRITE).store_string(JSON.stringify(sizes))
	quit()
