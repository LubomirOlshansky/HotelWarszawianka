extends RefCounted
## Ordinary moving fleet. Swatches are sRGB; actor.gdshader linearizes them after unpacking.
## Each row has cabin weight, seven paint bucket weights and the contrast-roof percentage.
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
