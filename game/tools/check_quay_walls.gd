extends SceneTree
## The quay walls along the river (F, 2026-12-11: the Bella Wiślana deck "hangs straight down into the
## water"): where OpenStreetMap maps a waterfront railing (`lines` ty `rail_waterfront`), the bank under
## it is a built quay: a flat top up to the railing and a vertical wall down from it. The 10 m terrain
## grid blurs such a wall into a slope a few metres wide, so the railing stood half way down a bank
## sloping into the water, and whatever stands on the quay's edge with it.
##
## Every 1 m along every waterfront railing (the city's own heights, map_builder.gd `terrain_height`
## with the SUNKEN floors): the ground 1.5 m to each side and under the railing. Where the two sides
## differ by more than DROP (a level change across the railing: a quay edge), the railing should stand
## on the higher side's level: a point where it stands more than SAG under it is on a slope (the
## defect). Counts the slope's metres over the whole map, prints the places (runs of samples), and
## fails above SLOPE_MAX: the ones fixed may not come back, the rest wait for their own quay
## (docs/BACKLOG.md). ~30 s (the map's heights only, no sectors built).
##   godot --headless --path game --script res://tools/check_quay_walls.gd [-- --verbose --without=PREFIX]
## --without=PREFIX drops the SUNKEN floors whose key starts with it (the before count of a fix).

const MapBuilder := preload("res://scripts/map_builder.gd")
const MAP_PATH := "res://map/centrum.json"
const INDEX_PATH := "res://map/index.json"
## A level change across the railing bigger than this makes its line a quay edge (m).
const DROP := 1.0
## The railing's ground more than this under the higher side: it stands on a slope (m).
const SAG := 0.3
## How far to each side the two levels are read (m).
const SIDE := 1.5
## Sampling step along a railing (m).
const STEP := 1.0
## The slope's metres the map may still hold: 2026-12-11, 763 m before the Bella Wiślana quay (SUNKEN
## `bella_quay_*`), 583 m after it: the boulevard's quay north-west to the Old Town (-44..-379, -1264..-1686,
## 474 m), the Patton steps' walkway railing (27 m, its rows below it), and 82 m in four runs elsewhere (by
## (1259, -1236), (539, -1526) and (-605, -2060); `--verbose` lists them).
const SLOPE_MAX := 583

var map: Node3D
var _frames := 0


func _initialize() -> void:
	map = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH)), ShaderMaterial.new(), ShaderMaterial.new())
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--without="):
			var prefix := a.trim_prefix("--without=")
			var kept: Array[Dictionary] = []
			for sk: Dictionary in map._sunk:
				if not str(sk["key"]).begins_with(prefix):
					kept.append(sk)
			print("check_quay_walls: without %d SUNKEN floors (%s*)" % [map._sunk.size() - kept.size(), prefix])
			map._sunk = kept


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 2:
		return false
	var verbose := "--verbose" in OS.get_cmdline_user_args()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	var lines := 0
	var metres := 0.0
	var edge := 0
	var slope := 0
	var places: Array[String] = []
	for l: Dictionary in data.get("lines", []):
		if str(l.get("ty", "")) != "rail_waterfront":
			continue
		lines += 1
		var flat: Array = l["p"]
		var run := 0
		var run_at := Vector2.ZERO
		for i in range(0, flat.size() - 3, 2):
			var a := Vector2(flat[i], flat[i + 1])
			var b := Vector2(flat[i + 2], flat[i + 3])
			var length := a.distance_to(b)
			if length < 0.01:
				continue
			metres += length
			var d := (b - a) / length
			var n := Vector2(-d.y, d.x)
			var k := 0
			while k * STEP < length:
				var p := a + d * (k * STEP + STEP * 0.5)
				k += 1
				var h0: float = map.terrain_height(p.x, p.y)
				var hl: float = map.terrain_height(p.x + n.x * SIDE, p.y + n.y * SIDE)
				var hr: float = map.terrain_height(p.x - n.x * SIDE, p.y - n.y * SIDE)
				var hi := maxf(hl, hr)
				var bad := false
				if hi - minf(hl, hr) > DROP:
					edge += 1
					bad = hi - h0 > SAG
				if bad:
					slope += 1
					if run == 0:
						run_at = p
					run += 1
				elif run > 0:
					places.append("%d m from %s" % [run, run_at.round()])
					run = 0
		if run > 0:
			places.append("%d m from %s" % [run, run_at.round()])
	print("check_quay_walls: %d waterfront railings, %.0f m; %d m along a quay edge, %d m of it on a slope (max %d)" % [
			lines, metres, edge, slope, SLOPE_MAX])
	if verbose or slope > SLOPE_MAX:
		for s in places:
			print("  railing on a slope: " + s)
	if slope > SLOPE_MAX:
		print("check_quay_walls: FAIL, %d m of waterfront railing on a slope into the water (max %d)" % [slope, SLOPE_MAX])
		quit(1)
	else:
		print("check_quay_walls: OK")
		quit(0)
	return true
