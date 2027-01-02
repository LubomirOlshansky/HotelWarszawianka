extends SceneTree
## Orthographic contact sheet of the exact paint polygons, rasterized headlessly without the city.
## Pass --out=FILE to choose the PNG. Seeds 14 and 15 show the normal and mirrored layouts.

const Art := preload("res://scripts/blank_wall_murals.gd")
const TILE := Vector2i(400, 255)
const GAP := 16


func _initialize() -> void:
	var path := "res://../build/pics/murals.png"
	var mirrored := false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			path = arg.trim_prefix("--out=")
		elif arg == "--mirrored":
			mirrored = true
	var size := TILE * Vector2i(3, 2) + Vector2i(4, 3) * GAP
	var sheet := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	sheet.fill(Color("d6cec0"))
	for i in Art.MOTIFS.size():
		var offset := Vector2(Vector2i(i % 3, i / 3) * (TILE + Vector2i.ONE * GAP) + Vector2i.ONE * GAP)
		var shapes := Art.paint(Art.MOTIFS[i], 15 if mirrored else 14)
		shapes.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var triangle_count := 0
		for shape: Array in shapes:
			var p: PackedVector2Array = shape[2]
			var indices := Geometry2D.triangulate_polygon(p)
			if indices.is_empty():
				push_error("preview_blank_wall_murals: invalid polygon in " + Art.MOTIFS[i])
				quit(1)
				return
			triangle_count += indices.size() / 3
			for j in p.size():
				p[j] = offset + Vector2(p[j].x, 1.0 - p[j].y) * Vector2(TILE)
			_paint(sheet, p, shape[1])
		print("%s: %d triangles" % [Art.MOTIFS[i], triangle_count])
	var err := sheet.save_png(path)
	print("preview_blank_wall_murals: %s" % ("OK" if err == OK else error_string(err)))
	quit(0 if err == OK else 1)


## Scanline spans sample pixel centres, keeping both sides of a shared edge continuous.
static func _paint(image: Image, polygon: PackedVector2Array, colour: Color) -> void:
	var box := Rect2(polygon[0], Vector2.ZERO)
	for p: Vector2 in polygon:
		box = box.expand(p)
	for y in range(floori(box.position.y), ceili(box.end.y)):
		var scan := y + 0.5
		var crossings := PackedFloat32Array()
		var a := polygon[-1]
		for b: Vector2 in polygon:
			if (a.y <= scan) != (b.y <= scan):
				crossings.append(lerpf(a.x, b.x, inverse_lerp(a.y, b.y, scan)))
			a = b
		crossings.sort()
		for k in range(0, crossings.size(), 2):
			for x in range(ceili(crossings[k] - 0.5), ceili(crossings[k + 1] - 0.5)):
				image.set_pixel(x, y, colour)
