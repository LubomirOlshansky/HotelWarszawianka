extends RefCounted
## Ordinary moving fleet. Swatches are sRGB; actor.gdshader linearizes them after unpacking.
## Each row has cabin weight, seven paint bucket weights and the contrast-roof percentage.
const PixelFont := preload("res://scripts/pixel_font.gd")
const CAR_ROWS := [
	[[19, [18, 17, 21, 12, 15, 9, 8], 10], [10, [15, 20, 15, 12, 16, 12, 10], 20], [7, [20, 21, 19, 9, 15, 9, 7], 36]],
	[[13, [21, 18, 30, 11, 10, 5, 5], 2], [8, [21, 18, 24, 12, 13, 6, 6], 6], [5, [16, 10, 23, 22, 12, 9, 8], 0]],
	[[15, [20, 18, 26, 13, 11, 6, 6], 4], [6, [16, 11, 22, 24, 11, 8, 8], 0], [1, [21, 23, 26, 11, 8, 7, 4], 5]],
	[[8, [22, 20, 26, 9, 11, 7, 5], 16], [5, [21, 22, 20, 9, 14, 8, 6], 38], [3, [18, 17, 23, 16, 12, 7, 7], 3]],
]
const VAN_ROWS := [
	[[100, [15, 46, 10, 13, 9, 4, 3], 0]],
	[[100, [12, 58, 6, 13, 6, 3, 2], 0]],
]
const SWATCHES := [
	Color(0x626973ff), Color(0x787570ff), Color(0x535861ff), Color(0x888d90ff),
	Color(0xe7e6deff), Color(0xf3f2edff), Color(0xe1e6eaff), Color(0xefede3ff),
	Color(0x25282eff), Color(0x302d31ff), Color(0x242b2bff), Color(0x333439ff),
	Color(0xb8bec6ff), Color(0xc8c9c3ff), Color(0xa7b2b9ff), Color(0xbdc8ceff),
	Color(0x3d536eff), Color(0x566f90ff), Color(0x7994aeff), Color(0x475976ff),
	Color(0x385849ff), Color(0x487775ff), Color(0x788665ff), Color(0x629188ff),
	Color(0x937452ff), Color(0xb9a487ff), Color(0x765670ff), Color(0x967a74ff),
]
## Courier liveries (F 2026-12-23): parodies, `id` a parcel locker brand of chains.json or a row
## of couriers.json (courier_name()). `body` is the van's paint, `accent` its bands, `ink` its name
## on the flanks; `share` is out of 100 ordinary panel and box vans. Entry 0 is a tradesman's plain
## van. Red and orange stay muted: they belong to the player's car and the jobs.
const LIVERIES := [
	{"id": "", "share": 30},
	{"id": "skrytkomat", "share": 25, "body": Color(0x2f7a45ff), "accent": Color(0xf0c63cff), "ink": Color(0xf4f3eeff)},
	{"id": "depesza", "share": 15, "body": Color(0xeeede8ff), "accent": Color(0x992f3cff), "ink": Color(0x992f3cff)},
	{"id": "zolty_box", "share": 12, "body": Color(0xe3b92fff), "accent": Color(0x9c2f38ff), "ink": Color(0x7d1f28ff)},
	{"id": "adagio_box", "share": 10, "body": Color(0x34373eff), "accent": Color(0xcf7a3aff), "ink": Color(0xe8934aff)},
	{"id": "golab", "share": 8, "body": Color(0x36527cff), "accent": Color(0xd5dbe2ff), "ink": Color(0xf4f3eeff)},
]
## Long-haul lorries (F 2026-12-23, lorries.gd): parody hauliers, `id` a row of hauliers.json. `body`
## is the trailer's colour, `accent` its bands, `ink` the name; `cabs` the cab paints they run
## (LORRY_CABS), `trailers` their trailers (0 curtain-sider, 1 fridge, 2 container, 3 tanker);
## `share` is out of 100 lorries. Real road colours, none of them bright (F: no toy paint). Their
## livery ids follow the couriers' (LIVERIES).
const LORRY_LIVERIES := [
	{"id": "januszpol", "share": 22, "body": Color(0xd9d9d3ff), "accent": Color(0x2c3f5eff), "ink": Color(0x2c3f5eff), "cabs": [0, 0, 1], "trailers": [0]},
	{"id": "kraben", "share": 16, "body": Color(0x2f5a5eff), "accent": Color(0xd8d2c0ff), "ink": Color(0xe9e6dbff), "cabs": [4, 4, 0], "trailers": [0]},
	{"id": "juz_jade", "share": 16, "body": Color(0x5a6068ff), "accent": Color(0xc9a24aff), "ink": Color(0xe8d9a8ff), "cabs": [2, 5, 3], "trailers": [0]},
	{"id": "spioch", "share": 14, "body": Color(0x2e3c58ff), "accent": Color(0xb9c2ccff), "ink": Color(0xe6e4dbff), "cabs": [1, 5, 0], "trailers": [0, 1]},
	{"id": "pieropol", "share": 12, "body": Color(0xe6e6e1ff), "accent": Color(0x55704bff), "ink": Color(0x48633fff), "cabs": [0, 7], "trailers": [1]},
	{"id": "bursztyn", "share": 12, "body": Color(0x7b4a38ff), "accent": Color(0x4f3127ff), "ink": Color(0xe3cfa6ff), "cabs": [5, 2, 7], "trailers": [2]},
	{"id": "kompot", "share": 8, "body": Color(0xb4b9bdff), "accent": Color(0x6b2f3dff), "ink": Color(0x6b2f3dff), "cabs": [3, 0], "trailers": [3]},
]
## White, navy, graphite, burgundy, petrol, silver, mustard, cream.
const LORRY_CABS := [
	Color(0xe6e6e2ff), Color(0x2c3e5cff), Color(0x3a3d42ff), Color(0x642a34ff),
	Color(0x2d5f63ff), Color(0xa6abb0ff), Color(0xa9853aff), Color(0xd6cbb1ff),
]
## The names texture's size in pixel-font pixels: one row of text per courier, then per haulier.
const NAME_COLS := 64
const NAME_ROWS := PixelFont.LINE
const TABLE_SIZE := 10000
static var _tables: Array[PackedInt32Array] = []


## Each entry has five swatch bits, two finish bits, then the cabin bank.
## Each 10000-entry table apportions its rows by cumulative rounding, so every roll is used.
static func _table(rows: Array, finishes: bool) -> PackedInt32Array:
	var table := PackedInt32Array()
	var weight := 0
	for row: Array in rows:
		weight += row[0]
	var cabin_end := 0
	var cabin_weight := 0
	for cabin in rows.size():
		var row: Array = rows[cabin]
		cabin_weight += row[0]
		var first := cabin_end
		cabin_end = roundi(float(TABLE_SIZE * cabin_weight) / weight)
		var bucket_weight := 0
		var contrast_end := 0
		var chrome_end := 0
		for bucket: int in row[1].size():
			bucket_weight += row[1][bucket]
			for shade in 4:
				var swatch := 4 * bucket + shade
				var portion: float = bucket_weight - row[1][bucket] * (3 - shade) / 4.0
				var end := first + roundi((cabin_end - first) * portion / 100.0)
				var count := end - table.size()
				var next_contrast := roundi((end - first) * row[2] / 100.0)
				var next_chrome := roundi((end - first - next_contrast) * 0.35) if finishes else 0
				var contrast := next_contrast - contrast_end
				var chrome := next_chrome - chrome_end
				contrast_end = next_contrast
				chrome_end = next_chrome
				var contrast_id := 2 if SWATCHES[swatch].get_luminance() >= 0.48 else 3
				for slot in count:
					var finish := contrast_id if slot < contrast else int(slot < contrast + chrome)
					table.append(swatch | (finish << 5) | (cabin << 7))
	return table


static func _static_init() -> void:
	for rows: Array in CAR_ROWS:
		_tables.append(_table(rows, true))
	for rows: Array in VAN_ROWS:
		_tables.append(_table(rows, false))


static func sample(shape: int, roll: int, van := false) -> int:
	return _tables[shape + (CAR_ROWS.size() if van else 0)][roll % TABLE_SIZE]


static func pack(paint: Color, cabin: int, finish: int) -> Color:
	return Color(paint.r + 2.0 * cabin, paint.g + 2.0 * finish, paint.b, paint.a)


## The livery for a spawn's `roll` (no dice of its own, so seeded traffic stays the same).
static func livery(roll: int) -> int:
	var left := roll % 100
	for id in LIVERIES.size():
		left -= LIVERIES[id]["share"]
		if left < 0:
			return id
	return 0


## A van's livery rides in the blue channel (actor.gdshader unpacks it); cars use red and green.
static func pack_livery(id: int) -> Color:
	var body: Color = LIVERIES[id]["body"]
	return Color(body.r, body.g, body.b + 2.0 * id, body.a)


## The haulier for a lorry's `roll` (0 to 99).
static func pick_lorry(roll: int) -> int:
	for id in LORRY_LIVERIES.size():
		roll -= LORRY_LIVERIES[id]["share"]
		if roll < 0:
			return id
	return 0


## A livery id's row: a courier's, or a haulier's after them.
static func _row(id: int) -> Dictionary:
	return LIVERIES[id] if id < LIVERIES.size() else LORRY_LIVERIES[id - LIVERIES.size()]


static func courier_name(id: int) -> String:
	var key: String = _row(id)["id"]
	for file: Array in [["res://data/chains.json", "chains"], ["res://data/couriers.json", "couriers"],
			["res://data/hauliers.json", "hauliers"]]:
		var rows: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file[0]))[file[1]]
		if rows.has(key):
			return rows[key]["name"]
	return ""


## actor.gdshader's courier uniforms: the bands' and names' colours, and every name drawn once in
## the pixel font (one row each), so a van's flank is one quad instead of hundreds of triangles.
static func dress_material(material: ShaderMaterial) -> void:
	var count := LIVERIES.size() - 1 + LORRY_LIVERIES.size()
	var image := Image.create_empty(NAME_COLS, NAME_ROWS * count, false, Image.FORMAT_L8)
	var accents := PackedColorArray()
	var inks := PackedColorArray()
	for id in range(1, count + 1):
		accents.append(_row(id)["accent"])
		inks.append(_row(id)["ink"])
		var text := courier_name(id)
		var top := NAME_ROWS * (id - 1)
		PixelFont.each_pixel(text, (NAME_COLS - PixelFont.width(text)) / 2, func(col: int, row: int) -> void:
			image.set_pixel(col, top + row, Color.WHITE))
	image.generate_mipmaps()
	material.set_shader_parameter("courier_names", ImageTexture.create_from_image(image))
	material.set_shader_parameter("courier_accent", accents)
	material.set_shader_parameter("courier_ink", inks)
	material.set_shader_parameter("lorry_cabs", PackedColorArray(LORRY_CABS))


## Skip reserved shapes even when randf() hits its inclusive upper endpoint.
static func body_shape(shapes: Array, pick: float) -> int:
	var last := 0
	var boundary := 0.0
	for i in shapes.size():
		var share: float = shapes[i]["share"]
		if share <= 0.0:
			continue
		last = i
		boundary += share
		if pick < boundary:
			return i
	return last
