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
## Part 2: the river at the quay walls' feet, flat to the wall (WET_STEP below).
## Part 3: `sunk_floor`'s cells find the same floor as a walk over every sunken place (`_sunk_lookup`).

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
## Part 2 (F, 2026-12-11: "one vertical concrete wall from the deck straight down into the river ... the water
## meets it in a straight line"): every river floor at a quay wall's foot (map_builder.gd SUNKEN `water`,
## `quay_water_*`) is checked over its whole ring every WET_STEP m: the drawn ground there (what the water is
## laid on) at most WET_TOL over the river's level (the median of the grid's nodes in the water round it), so no
## bank stands up out of the water and the water lies flat to the wall; and along the edges it shares with a
## quay (the deck, the steps' bottom tread) the map's water area reaches the wall (tools/quay_water.py: OSM's
## bank ran 3 m off it). Before the fix (`--without=quay_water`; the old map's bank 3.1 m off the deck's wall
## and 0.4 m off the tread): 11,374 of 15,415 samples over the water (up to 5.4 m, the grid's bank under the
## deck's wall), the wall's whole 246 m off the water; after: none.
const WET_STEP := 0.5
const WET_TOL := 0.05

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
	var wet := _river_floors(data, verbose)
	var lost := _sunk_lookup()
	if slope > SLOPE_MAX:
		print("check_quay_walls: FAIL, %d m of waterfront railing on a slope into the water (max %d)" % [slope, SLOPE_MAX])
		quit(1)
	elif wet > 0:
		print("check_quay_walls: FAIL, %d problems where a quay wall meets the river" % wet)
		quit(1)
	elif lost > 0:
		print("check_quay_walls: FAIL, sunk_floor's cells miss a sunken floor at %d points" % lost)
		quit(1)
	else:
		print("check_quay_walls: OK")
		quit(0)
	return true


## Part 2 (see WET_STEP): the river floors at the quay walls' feet. Returns the problems found.
func _river_floors(data: Dictionary, verbose: bool) -> int:
	var water: Array[PackedVector2Array] = []
	for a: Dictionary in data.get("areas", []):
		if str(a.get("k", "")) == "water":
			water.append(map._pts(a["p"]))
	var problems := 0
	var rings := 0
	var samples := 0
	var high := 0
	var worst := 0.0
	var worst_at := Vector2.ZERO
	var wall_m := 0.0
	var dry_m := 0.0
	var dry_at: Array[String] = []
	for e: Dictionary in MapBuilder.SUNKEN:
		if not bool(e.get("water", false)):
			continue
		rings += 1
		var ring := PackedVector2Array(e["ring"])
		var box := Rect2(ring[0], Vector2.ZERO)
		for q in ring:
			box = box.expand(q)
		var level := _river_level(box, water)
		# The drawn ground over the whole ring and just inside its edges.
		var pts: Array[Vector2] = []
		var x := box.position.x + WET_STEP * 0.5
		while x < box.end.x:
			var z := box.position.y + WET_STEP * 0.5
			while z < box.end.y:
				if Geometry2D.is_point_in_polygon(Vector2(x, z), ring):
					pts.append(Vector2(x, z))
				z += WET_STEP
			x += WET_STEP
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var length := a.distance_to(b)
			if length < 0.01:
				continue
			var d := (b - a) / length
			var n := Vector2(-d.y, d.x)
			if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.05, ring):
				n = -n
			# The wall: an edge whose outside is a quay's floor (another SUNKEN ring, not a river floor).
			var mid_out := (a + b) * 0.5 - n * 0.3
			var wall: bool = map.sunk_floor(mid_out.x, mid_out.y) < INF and not map.in_quay_water(mid_out.x, mid_out.y)
			var t := WET_STEP * 0.5
			while t < length:
				var p := a + d * t
				pts.append(p + n * 0.05)
				if wall:
					wall_m += WET_STEP
					var w := p + n * 0.3
					var on_water := false
					for poly in water:
						if Geometry2D.is_point_in_polygon(w, poly):
							on_water = true
							break
					if not on_water:
						dry_m += WET_STEP
						if dry_at.size() < 12:
							dry_at.append(str(w.round()))
				t += WET_STEP
		for p in pts:
			samples += 1
			var over: float = map._drawn_height(p.x, p.y) - level
			if over > WET_TOL:
				high += 1
				if over > worst:
					worst = over
					worst_at = p
	print("check_quay_walls: %d river floors at quay walls, %d samples of the drawn ground, %d over the water (worst %.2f m at %s); %.0f m of wall, %.0f m of it off the water" % [
			rings, samples, high, worst, worst_at.round(), wall_m, dry_m])
	if verbose or dry_m > 0.0:
		for s in dry_at:
			print("  no water at the wall's foot: " + s)
	if rings == 0 or wall_m <= 0.0:
		print("  no river floor at a quay wall's foot (map_builder.gd SUNKEN `water`): the Bella Wiślana quay's is gone")
		problems += 1
	if high > 0:
		problems += high
	if dry_m > 0.0:
		problems += ceili(dry_m)
	return problems


## The river's level by a ring: the median of the terrain grid's nodes in the water within RIVER_REACH m of
## its box (the grid as the map holds it, held nodes and all).
const RIVER_REACH := 40.0
func _river_level(box: Rect2, water: Array[PackedVector2Array]) -> float:
	var step := float(map._terrain["step"])
	var x0 := float(map._terrain["x0"])
	var z0 := float(map._terrain["z0"])
	var nx := int(map._terrain["nx"])
	var r := box.grow(RIVER_REACH)
	var hs: Array[float] = []
	for j in range(ceili((r.position.y - z0) / step), floori((r.end.y - z0) / step) + 1):
		for i in range(ceili((r.position.x - x0) / step), floori((r.end.x - x0) / step) + 1):
			var p := Vector2(x0 + i * step, z0 + j * step)
			for poly in water:
				if Geometry2D.is_point_in_polygon(p, poly):
					hs.append(map._t_h[j * nx + i])
					break
	if hs.is_empty():
		return INF
	hs.sort()
	return hs[hs.size() / 2]


## `sunk_floor` looks a sunken place up by cell (2026-12-22, for the launch): it must find what a walk
## over every place finds, also after one is added to or dropped from the list. Returns the points where
## it does not: each ring's corners and middle, and a 1 m step round each.
## The cells must also be there before anyone asks, on both city paths: the streamer's thread reads them.
func _sunk_lookup() -> int:
	var lost := _sunk_early()
	lost += _sunk_misses()
	var all: Array[Dictionary] = map._sunk.duplicate()
	map._sunk = all.slice(0, all.size() - 1)
	lost += _sunk_misses()
	map._sunk.append(all[-1])
	lost += _sunk_misses()
	print("check_quay_walls: sunk_floor's cells: %d of %d sunken places, %d points wrong" % [map._sunk.size(), all.size(), lost])
	return lost


func _sunk_misses() -> int:
	var lost := 0
	for at: Dictionary in map._sunk:
		var ring: PackedVector2Array = (at["grown"] as PackedVector2Array).duplicate()
		ring.append((at["box"] as Rect2).get_center())
		for q in ring:
			for step: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var p := q + step
				var want := INF
				for sk: Dictionary in map._sunk:
					if (sk["box"] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, sk["grown"]):
						want = minf(want, map.sunk_level(sk, p))
				if map.sunk_floor(p.x, p.y, true) != want:
					lost += 1
	return lost


## 1 for each city path whose set-up leaves the cells to be made at the first question, which the
## streamer's thread and the main thread can ask at once.
func _sunk_early() -> int:
	var late := 0
	var runtime := MapBuilder.new()
	runtime._terrain = map._terrain
	runtime._t_h = map._t_h
	runtime._load_sunken()
	late += int(runtime._sunk.is_empty() or runtime._sunk_cells_of != runtime._sunk.size())
	runtime.free()
	var prebuilt := MapBuilder.new()  # as the saved index comes in: the list, and no cells
	prebuilt._sunk = map._sunk
	prebuilt.heights_version = MapBuilder.HEIGHTS_VERSION
	prebuilt._rail_state = map._rail_state
	prebuilt.hydrate_heights()
	late += int(prebuilt._sunk_cells_of != prebuilt._sunk.size())
	prebuilt.free()
	if late > 0:
		print("check_quay_walls: sunk_floor's cells are not made before the first question on %d city paths" % late)
	return late
