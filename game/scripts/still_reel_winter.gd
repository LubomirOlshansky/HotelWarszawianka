extends RefCounted
## The winter props of a still-shot reel (still_reel.gd): the snow plough, the Christmas tree on a car's roof,
## sledges with a child on them, the snowman and what flies when somebody throws or shovels snow. Videos
## only, like the rig itself. F 2026-12-24: "which winter activities can all go there".
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint".

const Models := preload("res://scripts/models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const SNOW := Color("#f4f7fb")
const ORANGE := Color("#e8741e")
const NEEDLES: Array[Color] = [Color("#1f5a37"), Color("#2a6b42")]
const IDS := ["plough", "bauble", "rink", "sleigh", "show_roof_tree", "tree", "sledge", "tow_sledge", "empty_sledge", "snowman", "snowball", "snowfall", "bobble", "skis", "shovel", "drift", "snowcap", "broom", "show_maluch_red", "star", "cleared"]


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"plough": _plough(s)
		"show_roof_tree": _spruce(s, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.42, -1.05)), 4.2, 0.9, false)
		"tree": _spruce(s, Transform3D.IDENTITY, 4.2, 1.35, true)
		"sledge": return _sledge(true)
		"tow_sledge": return _sledge(false)
		"empty_sledge": return _sledge(false, false)
		"show_maluch_red": return _maluch()
		"star":  # the carollers' star on its pole
			s.box(Vector3(0.3, 1.5, -0.3), Vector3(0.06, 2.2, 0.06), Models.fin(Color("#8a5a2c")))
			for turn in 2:
				var xf := Transform3D(Basis(Vector3.BACK, PI * 0.25 * turn), Vector3(0.3, 2.8, -0.3))
				var c: Array[Vector3] = [Vector3(-0.55, 0, 0), Vector3(0, 0.55, 0), Vector3(0.55, 0, 0), Vector3(0, -0.55, 0)]
				for z: float in [-0.08 - 0.04 * turn, 0.08 + 0.04 * turn]:
					var gold := Models.fin(Color("#ffcf33") if turn == 0 else Color("#e8382c"))
					s.quad(xf * (c[0] + Vector3(0, 0, z)), xf * (c[1] + Vector3(0, 0, z)), xf * (c[2] + Vector3(0, 0, z)), xf * (c[3] + Vector3(0, 0, z)), gold, Vector3(0, 0, signf(z)))
		"bauble": _bauble(s)
		"rink": _rink(s)
		"sleigh": _sleigh(s)
		"snowman": _snowman(s)
		"snowball": _lump(s, Vector3.ZERO, 0.24, Models.fin(SNOW))
		"snowfall":  # a slab of roof snow that breaks up as it goes
			for k: Array in [[-1.1, 0.0, 0.5], [-0.3, 0.35, 0.62], [0.5, -0.1, 0.55], [1.2, 0.3, 0.42], [0.1, 0.95, 0.35], [-0.8, 0.9, 0.3], [0.9, 1.1, 0.26]]:
				_lump(s, Vector3(k[0], k[1], 0.0), k[2], Models.fin(SNOW))
		"bobble":  # a woolly hat with a bobble, worn 1.62 m up
			_lump(s, Vector3(0.0, 0.05, 0.0), 0.17, Models.fin(Color.WHITE, Models.PAINT))
			_lump(s, Vector3(0.0, 0.25, 0.0), 0.09, Models.fin(SNOW))
		"skis":
			for x: float in [-0.13, 0.13]:
				s.box(Vector3(x, 0.05, -0.1), Vector3(0.1, 0.05, 1.9), Models.fin(Color.WHITE, Models.PAINT))
				s.box(Vector3(x * 3.2, 0.62, 0.12), Vector3(0.04, 1.2, 0.04), Models.fin(Color("#3a3f46")))
		"shovel", "broom":
			s.box(Vector3(0.0, 0.72, -0.42), Vector3(0.05, 1.1, 0.05), Models.fin(Color("#b98a4e")))
			s.box(Vector3(0.0, 0.16, -0.5), Vector3(0.56, 0.3, 0.12), Models.fin(Color("#d8342c") if id == "shovel" else Color("#c79a3a")))
		"drift":  # what the plough's blade pushes ahead and to the kerb
			for k: Array in [[-0.9, 0.0, 0.34], [-0.2, -0.3, 0.42], [0.6, -0.55, 0.5], [1.35, -0.7, 0.42]]:
				_lump(s, Vector3(k[0], 0.2, k[1]), k[2], Models.fin(SNOW))
		"cleared":  # where a roof has just been shovelled: its own colour, in "paint", with a ragged edge
			for k: Array in [[0.0, 0.0, 1.5, 1.7], [0.16, 0.5, 1.6, 0.9], [-0.18, -0.45, 1.5, 1.0]]:
				s.box(Vector3(k[0], 0.05 + 0.012 * absf(k[1]), k[1]), Vector3(k[2], 0.08, k[3]), Models.fin(Color.WHITE, Models.PAINT))
		"snowcap":  # last night's snow on a roof nobody has brushed
			s.box(Vector3(0.0, 0.07, 0.0), Vector3(1.05, 0.16, 1.25), Models.fin(SNOW))
	return s.mesh()


## show_cars.gd's small car in its other factory colour, without the suitcase: the tree lies there.
static func _maluch() -> ArrayMesh:
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/show_cars/maluch.json"))
	spec["inks"].merge({"paint": "#a81f25", "seam": "#5e1014"}, true)
	spec["add"] = (spec["add"] as Array).filter(func(d: Dictionary) -> bool: return not d["ink"] in ["case", "strap"])
	return ShowCars._build(spec)


## An eight-sided lump: round enough at 11 pixels a metre.
static func _lump(s: Models.Shape, at: Vector3, r: float, f: Array) -> void:
	var rings := [[-0.8, 0.55], [-0.1, 1.0], [0.45, 0.85], [0.9, 0.35]]
	for i in rings.size():
		var a: Array = rings[i]
		var b: Array = rings[i + 1] if i + 1 < rings.size() else [0.95, 0.0]
		for k in 8:
			var u := Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0))
			var v := Vector3(cos(TAU * (k + 1) / 8.0), 0.0, sin(TAU * (k + 1) / 8.0))
			var up := Vector3.UP * r
			s.quad(at + u * r * a[1] + up * a[0], at + v * r * a[1] + up * a[0], at + v * r * b[1] + up * b[0], at + u * r * b[1] + up * b[0], f,
					(u + v) * 0.5 + Vector3.UP * (float(b[0]) + float(a[0])) * 0.5)


## A spruce in four skirts, `h` tall and `r` wide at the foot; with lights and a star when it is dressed.
static func _spruce(s: Models.Shape, xf: Transform3D, h: float, r: float, dressed: bool) -> void:
	for x: float in [-0.07, 0.07]:
		s.quad(xf * Vector3(x, 0.0, -0.07), xf * Vector3(x, 0.0, 0.07), xf * Vector3(x, h * 0.2, 0.07), xf * Vector3(x, h * 0.2, -0.07), Models.fin(Color("#6d4a2c")), xf.basis * Vector3(signf(x), 0, 0))
	for t in 4:
		var y0 := h * (0.1 + 0.2 * t)
		var y1 := minf(y0 + h * 0.38, h)
		var wide := r * (1.0 - 0.22 * t)
		for k in 8:
			var u := Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0))
			var v := Vector3(cos(TAU * (k + 1) / 8.0), 0.0, sin(TAU * (k + 1) / 8.0))
			var top := Vector3(0.0, y1, 0.0)
			s.tri(xf * (u * wide + Vector3.UP * y0), xf * (v * wide + Vector3.UP * y0), xf * top, Models.fin(NEEDLES[(k + t) % 2]), xf.basis * (u + v + Vector3.UP * 0.6))
			s.tri(xf * (u * wide + Vector3.UP * y0), xf * (v * wide + Vector3.UP * y0), xf * (Vector3.UP * (y0 + 0.12)), Models.fin(NEEDLES[k % 2]), xf.basis * Vector3.DOWN)
			if dressed and (k + t) % 2 == 0:
				var at := xf * (u * wide * 0.92 + Vector3.UP * (y0 + 0.12))
				s.box(at, Vector3.ONE * 0.2, Models.fin([Color("#e8283c"), Color("#f2c230"), Color("#f4f4f0")][(k / 2 + t) % 3]))
	if dressed:
		s.box(xf * Vector3(0.0, h + 0.1, 0.0), Vector3(0.36, 0.36, 0.12), Models.fin(Color("#ffd84a")))


## The city tree's bauble, 1 m in radius round its own middle (the cast scales it): a gold belt and pale spots, so that
## one sees it roll, and the cap it hung on.
static func _bauble(s: Models.Shape) -> void:
	var at := func(ring: int, seg: int) -> Vector3:
		var a := PI * ring / 12.0
		var b := TAU * seg / 16.0
		return Vector3(cos(a), sin(a) * cos(b), sin(a) * sin(b))
	for ring in 12:
		for seg in 16:
			var c := Color("#d3202b") if (ring + seg) % 2 == 0 else Color("#e2333b")
			if ring in [5, 6]:
				c = Color("#ffc93a") if seg % 4 < 2 else Color("#fff3d0")
			elif ring in [2, 9] and seg % 4 == 0:
				c = Color("#fff3d0")
			var p: Array[Vector3] = [at.call(ring, seg), at.call(ring, seg + 1), at.call(ring + 1, seg + 1), at.call(ring + 1, seg)]
			if ring > 0:
				s.tri(p[0], p[1], p[2], Models.fin(c), p[0] + p[2])
			if ring < 11:
				s.tri(p[0], p[2], p[3], Models.fin(c), p[0] + p[2])
	s.box(Vector3(1.05, 0.0, 0.0), Vector3(0.22, 0.34, 0.34), Models.fin(Color("#d9a520")))


## An ice rink for a square, 17 by 11 m, with its boards.
static func _rink(s: Models.Shape) -> void:
	s.box(Vector3(0.0, 0.12, 0.0), Vector3(17.0, 0.24, 11.0), Models.fin(Color("#a9d4ea")))
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(0.0, 0.5, side * 5.6), Vector3(17.4, 1.0, 0.2), Models.fin(Color("#d8342c")))
		s.box(Vector3(side * 8.6, 0.5, 0.0), Vector3(0.2, 1.0, 11.4), Models.fin(Color("#2257d6")))


## A red sleigh with a driver in a red coat and a sack; whoever pulls it is a mover or a cast of its own.
static func _sleigh(s: Models.Shape) -> void:
	var red := Models.fin(Color("#c8202a"))
	var gold := Models.fin(Color("#ffc93a"))
	for x: float in [-0.6, 0.6]:
		s.box(Vector3(x, 0.08, -0.1), Vector3(0.1, 0.12, 3.2), gold)
		s.box(Vector3(x, 0.45, -1.65), Vector3(0.1, 0.8, 0.12), gold)
	s.box(Vector3(0.0, 0.6, 0.1), Vector3(1.4, 0.5, 2.5), red)
	s.box(Vector3(0.0, 1.05, 1.25), Vector3(1.4, 0.9, 0.2), red)
	s.box(Vector3(0.0, 1.2, 0.75), Vector3(1.1, 1.0, 0.8), Models.fin(Color("#8a5a2c")))
	s.box(Vector3(0.0, 1.3, -0.2), Vector3(0.75, 0.95, 0.6), Models.fin(Color("#e8283c")))
	s.box(Vector3(0.0, 1.95, -0.2), Vector3(0.42, 0.42, 0.42), Models.fin(SNOW))
	s.box(Vector3(0.0, 2.25, -0.2), Vector3(0.46, 0.24, 0.46), Models.fin(Color("#e8283c")))


## A wooden sledge, 1.1 m long, with a child sitting on it or without one but with its rope.
static func _sledge(free: bool, child := true) -> ArrayMesh:
	var b := RiderModels.Body.new()
	var wood := Models.fin(Color("#a8662f"))
	for x: float in [-0.22, 0.22]:
		b.s.box(Vector3(x, 0.09, 0.0), Vector3(0.07, 0.1, 1.25), wood)
		b.s.box(Vector3(x, 0.24, -0.62), Vector3(0.07, 0.3, 0.08), wood)
	b.s.box(Vector3(0.0, 0.26, 0.05), Vector3(0.56, 0.07, 1.05), Models.fin(Color("#c98a48")))
	if not free:
		b.s.box(Vector3(0.0, 0.42, -1.1), Vector3(0.04, 0.04, 1.0), Models.fin(Color("#e8e2d2")))
	b.root = Transform3D(Basis.from_scale(Vector3.ONE * 0.86), Vector3(0.0, 0.2, 0.12))
	if child:
		PeopleModels._person(b, PeopleModels.Pose.CATCH, 0)
	return b.s.mesh()


static func _snowman(s: Models.Shape) -> void:
	var snow := Models.fin(SNOW)
	_lump(s, Vector3(0.0, 0.62, 0.0), 0.8, snow)
	_lump(s, Vector3(0.0, 1.62, 0.0), 0.6, snow)
	_lump(s, Vector3(0.0, 2.42, 0.0), 0.43, snow)
	s.box(Vector3(0.0, 2.05, 0.0), Vector3(0.95, 0.18, 0.95), Models.fin(Color("#d8342c")))
	s.box(Vector3(0.3, 1.72, -0.55), Vector3(0.2, 0.62, 0.1), Models.fin(Color("#d8342c")))
	s.box(Vector3(0.0, 2.44, -0.6), Vector3(0.1, 0.1, 0.5), Models.fin(Color("#f08a2c")))
	for x: float in [-0.15, 0.15]:
		s.box(Vector3(x, 2.6, -0.4), Vector3(0.09, 0.09, 0.08), Models.fin(Color("#17181c")))
	s.box(Vector3(0.0, 2.84, 0.0), Vector3(0.92, 0.08, 0.92), Models.fin(Color("#26282e")))
	s.box(Vector3(0.0, 3.1, 0.0), Vector3(0.56, 0.5, 0.56), Models.fin(Color("#26282e")))
	for x: float in [-1.0, 1.0]:
		s.box(Vector3(x * 0.95, 1.85, 0.0), Vector3(0.95, 0.07, 0.07), Models.fin(Color("#6d4a2c")))


## The city's plough: an orange lorry with a salt bin, the blade turned to the kerb, amber lamps.
static func _plough(s: Models.Shape) -> void:
	var orange := Models.fin(ORANGE)
	var dark := Models.fin(Color("#26282e"))
	s.box(Vector3(0.0, 0.62, 0.3), Vector3(2.1, 0.4, 7.0), dark)
	s.box(Vector3(0.0, 1.3, -2.45), Vector3(2.4, 1.1, 1.9), orange)
	s.box(Vector3(0.0, 2.3, -2.4), Vector3(2.3, 0.95, 1.75), orange)
	s.box(Vector3(0.0, 2.3, -3.29), Vector3(2.05, 0.75, 0.04), Models.fin(Color("#26323d")))
	for x: float in [-1.0, 1.0]:
		s.box(Vector3(x * 1.16, 2.3, -2.5), Vector3(0.04, 0.7, 1.1), Models.fin(Color("#26323d")))
		s.box(Vector3(x * 0.75, 2.92, -2.4), Vector3(0.36, 0.26, 0.36), Models.fin(Color("#ffb020")))
		s.box(Vector3(x * 1.21, 1.75, 1.2), Vector3(0.03, 0.34, 4.4), Models.fin(Color("#f4f4f0")))
	# The bin, wider at the rim, with salt in it, and the spreader behind.
	s.box(Vector3(0.0, 1.35, 1.2), Vector3(1.9, 1.1, 4.4), orange)
	s.box(Vector3(0.0, 2.0, 1.2), Vector3(2.36, 0.7, 4.6), orange)
	s.box(Vector3(0.0, 2.36, 1.2), Vector3(2.0, 0.06, 4.2), Models.fin(Color("#d9d2c4")))
	s.box(Vector3(0.0, 0.8, 3.95), Vector3(0.9, 0.5, 0.5), Models.fin(Color("#8d9298")))
	# The blade: yellow, its left end forward, so that the snow goes to the right-hand kerb.
	for i in 6:
		var u := (i + 0.5) / 6.0 - 0.5
		s.box(Vector3(u * 3.1, 0.55, -4.35 + u * 1.1), Vector3(0.56, 0.95, 0.3), Models.fin(Color("#f2c230") if i % 2 == 0 else Color("#26282e")))
	var r := 0.5
	for z: float in [-2.4, 1.5, 2.8]:
		for x: float in [-1.0, 1.0]:
			s.wheel(Vector3(x * 1.05, r * cos(PI / 6.0), z), r, 0.34, 6, x, Models.fin(Models.TYRE), Models.fin(Models.HUB))


## Bare winter crowns for the film. The game draws a leafless crown as a small closed ball of twig colour, right for
## a phone; filmed big and still it reads as a grey stone on a stick. So the city's shared crown mesh gets boughs and
## twigs instead of the ball, and its shadow the same. The limbs are foliage.gdshader's own (map_builder.gd `_limb`):
## it bends them into each kind's silhouette and lays the snow on top. Videos only: about 900 triangles a tree.
static func bare_trees(map: Node) -> void:
	if map == null or not map.has_method("set_tree_detail"):
		return
	map.call("set_tree_detail", true, true)
	# Oaks and willows let go of their leaves last, and a half-bare tree has half its boughs: here every one is bare.
	var leaf := map.get("leaf_material") as ShaderMaterial
	if leaf != null:
		var look := (map.call("_tree_look_texture") as ImageTexture).get_image()
		for kind in 9:  # map_builder.gd TreeKind, the broadleaf ones
			look.set_pixel(kind, 2, Color(0.0, 0.0, 0.0, 0.0))
		leaf.set_shader_parameter("tree_look", ImageTexture.create_from_image(look))
	var arrays := _bare_crown(map)
	var shadow := load("res://map/shared/broadleaf_shadow.res") as ArrayMesh if ResourceLoader.exists("res://map/shared/broadleaf_shadow.res") else null
	for crown: ArrayMesh in [map.get("broadleaf_mesh"), shadow]:
		if crown == null:
			continue
		crown.clear_surfaces()
		crown.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)


## Snow on the land past the map's edge (map_edge.gd), which keeps its summer green in the game's winter: its flat faces
## turn white and its fir-like trees are dusted. The river (the only blue-green flat face) stays.
static func snowy_edge(map: Node) -> void:
	var edge := map.find_child("MapEdge", true, false) if map != null else null
	if edge == null:
		return
	for piece: MeshInstance3D in edge.get_children():
		var arrays := piece.mesh.surface_get_arrays(0)
		var inks: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in inks.size():
			var ink := inks[i]
			if ink.b > ink.r + 0.08:
				continue
			if normals[i].y > 0.75:
				inks[i] = Color("#e6eaf0")
			elif ink.g > ink.r and ink.g > ink.b:
				inks[i] = Color("#59655c").lerp(Color("#e6eaf0"), 0.55 * clampf(normals[i].y + 0.35, 0.0, 1.0))
		arrays[Mesh.ARRAY_COLOR] = inks
		var white := ArrayMesh.new()
		white.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		piece.mesh = white


static func _bare_crown(map: Node) -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var middle := Vector3(0.0, 4.3, 0.0)
	var half := Vector3(2.4, 2.6, 2.4)
	var foot := Vector3(0.0, 1.7, 0.0)
	# The last number of each limb, 1.0, is map_builder's classic limb (its bark mark).
	map.call("_limb", st, foot - Vector3(0.0, 0.4, 0.0), Vector3(0.05, 4.4, 0.0), 0.17, 0.09, 1.0)
	for k in 9:  # boughs, the last two nearly upright
		var yaw := k * 2.399963
		var rise := lerpf(-0.12, 0.95, k / 8.0)
		var dir := Vector3(cos(yaw) * sqrt(1.0 - rise * rise), rise, sin(yaw) * sqrt(1.0 - rise * rise))
		var from := Vector3(0.0, 2.0 + 0.27 * k, 0.0)
		var tip := middle + dir * half * 0.93
		var elbow := from.lerp(tip, 0.48) + Vector3(0.0, 0.16, 0.0)
		map.call("_limb", st, from, elbow, 0.1, 0.07, 1.0)
		map.call("_limb", st, elbow, tip, 0.07, 0.035, 1.0)
		for j in 5:  # branches off the bough, each with two twigs
			var root := from.lerp(elbow, 0.75) if j == 0 else elbow.lerp(tip, 0.1 + 0.2 * (j - 1))
			var turn := (0.75 + 0.12 * (j % 3)) * (1.0 if j % 2 == 0 else -1.0)
			var out := (dir.rotated(Vector3.UP, turn) + Vector3(0.0, 0.3 - 0.15 * (j % 3), 0.0)).normalized()
			var end := _inside(root + out * (1.45 - 0.13 * j), middle, half)
			map.call("_limb", st, root, end, 0.05, 0.028, 1.0)
			for side: float in [-1.0, 1.0]:
				var twig := (out.rotated(Vector3.UP, 0.7 * side) + Vector3(0.0, 0.25 * side, 0.0)).normalized()
				var start := root.lerp(end, 0.55 + 0.12 * side)
				map.call("_limb", st, start, _inside(start + twig * 0.75, middle, half), 0.032, 0.022, 1.0)
	return st.commit().surface_get_arrays(0)


## `p` pulled back into the crown's egg.
static func _inside(p: Vector3, middle: Vector3, half: Vector3) -> Vector3:
	var far := ((p - middle) / half).length()
	return p if far < 0.98 else middle + (p - middle) * (0.98 / far)


## One shovelful of snow as its lumps, each a "cast" row of its own: 20 of different sizes that spread as they fall and
## fine powder that hangs behind them. Snow on snow is invisible, so throw it past a dark or shaded wall.
## `row`: "id" and "throw": {"start": second, "at": [x, z], "y": roof height, "to": [x, z] metres a second, "drop": metres
## down to where it lands, "lumps", "powder"}. "air": true where it flies off something that stands in it (a wheel's spray).
static func thrown(row: Dictionary) -> Array[Dictionary]:
	var way: Dictionary = row["throw"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(row["id"]))
	var to := Vector2(way["to"][0], way["to"][1])
	var side := to.orthogonal().normalized()
	var lumps := int(way.get("lumps", 20))
	var out: Array[Dictionary] = []
	for i in lumps + int(way.get("powder", 16)):
		var fine := i >= lumps
		var apart := rng.randf_range(-0.9, 0.9)
		var at := Vector2(way["at"][0], way["at"][1]) + side * apart * 0.6
		var speed := to * rng.randf_range(0.6, 1.25) + side * apart * 0.8
		var start := float(way["start"]) + (rng.randf_range(0.05, 0.5) if fine else rng.randf_range(0.0, 0.45))
		var up := rng.randf_range(1.2, 3.2)
		var fastest := rng.randf_range(3.0, 5.0) if fine else rng.randf_range(10.0, 14.0)
		var spin := rng.randf_range(-200.0, 200.0)
		var high := 0.0
		var keys := []
		var step := 0
		while high > -float(way["drop"]) and step < 325:
			var t := step * 0.02
			if step % 10 == 0:
				keys.append([start + t, at.x, at.y, spin * t, 0, high])
			up = maxf(-fastest, up - 9.8 * 0.02)
			high += up * 0.02
			at += speed * exp(-t * 0.35) * 0.02
			step += 1
		keys.append([start + step * 0.02, at.x, at.y, spin * step * 0.02, 0, maxf(high, -float(way["drop"]))])
		out.append({"id": "%s_%d" % [row["id"], i], "mesh": "snowball", "y": way["y"], "linear": true, "keys": keys,
				"scale": rng.randf_range(0.45, 0.8) if fine else rng.randf_range(1.0, 2.6), "hide": [keys[-1][0], keys[0][0]],
				"behind": "thrown snow leaves the shovel and lands on snow", "air": bool(row.get("air", false))})
	return out
