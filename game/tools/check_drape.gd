extends SceneTree
## Loop 3b-2: what the ground hides, and what an area hides, over the whole map, from the
## builder's own meshes.
##
## 1. The bare ground poking through the flat areas laid on it (the water, the grass and parks,
##    plazas, sand). The ground is the terrain grid's two triangles per 10 m cell
##    (map_builder._build_ground); an area drawn in pieces whose planes don't follow the grid's
##    folds dips under the ground there, and the ground shows through as jagged beige patches
##    (the river's "torn paper sandbars", lumps in the parks). Each area triangle is sampled at
##    four points (its centroid and half way from it to each corner, a quarter of its area
##    each); a sample more than POKE m under the ground counts.
## 2. A thin strip laid over an area (footways and paving, cycle paths, steps, the natural banks'
##    wet bands and foam, the sandbars' rims) hidden by it: a strip piece is a plane through
##    terrain points that sags over the grid's folds, and where it sags further than its depth
##    bias and height lift it over the area under it, the area covers it (the Praga beach's
##    footpath came out in dashes when the beach became sand). With the camera's 30° pitch a
##    point's depth towards the camera is height * PITCH_SIN + its bias; a strip sample counts
##    when an area triangle under it (the same x, z) is as near the camera or nearer.
##
## 3. The railway's flat layers in the cutting west of Centralna (rail_cut.gd's box): the floor, the
##    tracks' gravel shoulders and dark beds, the rails. Where the drawn ground stands over one of
##    them by more than twice its depth bias (the 30° pitch), the beige ground shows through it
##    (F's phone videos, 2026-11-07: the ground tore through the ballast and cut the rails into
##    crawling dashes from the helicopter). Under RAIL_ALLOWED m2 each; the rest of the map's track
##    under RAIL_CITY_ALLOWED (the sleepers behind Powiśle's club, F's reel pins, 10-11 Dec).
##
## 4. The asphalt's wear (map_builder.gd `_wear_strip`: wheel tracks and the gutter by the kerb) is road
##    colour in its own strips. Its drawn triangles lie on the road's: a sample with no asphalt within
##    WEAR_EDGE m is paint past the road ("seen" when no kerb top hides it; Marszałkowska at -1086, -205).
##    A track ends where a gutter begins; where the two still share ground the gutter is nearer the camera
##    by WEAR_ORDER m or more, so the shades never fight for a pixel (Zieleniecka at 1757, -927).
##
## Prints the area per kind and `check_drape: OK` when every kind has under ALLOWED m2 (strips:
## ALLOWED_STRIPS); else exit 1. ~12 s (6 s of it building the city).
##   godot --headless --path game --script res://tools/check_drape.gd [-- --verbose]
## --verbose lists the 20 worst places (x, z, kind, how far).
## -- --sectors=i,j;i,j [--prebuilt] : pass 4 alone on those sectors as the streamed city builds them (or on
## the saved ones), but for SECTOR_EDGE m by their borders, where the neighbour holds the road.

const MapBuilder := preload("res://scripts/map_builder.gd")
const MAP_PATH := "res://map/centrum.json"
const POKE := 0.1
const ALLOWED := 1.0
## Strips: one footbridge's ramp (deck group 12 at -18, -281, the ramp's end 0.46 m under the park
## it lands in: the deck solver's, not the drape's) hides ~2 m2 of itself; anything more fails.
const ALLOWED_STRIPS := 5.0
## Loop 3d-1: strips not counted here, each with why (centre, radius in metres).
const EXCUSED := [
	# The cycle footbridge over Trasa Łazienkowska's trench by Plac Na Rozdrożu: the deck solver
	# can't give it its clearance over the trench the 10 m grid doesn't show (the bake warns), so
	# its ramps end 0.1-0.2 m under the grass they land in: loop 3e's structure (DEMO 4.6).
	[Vector2(382.0, 1505.0), 45.0],
]
const KINDS := {1: "grass and parks", 2: "plazas", 3: "water", 16: "sand"}
## The areas' pass: depth biases up to this (the areas 0.01, the sandbars' fill 0.02).
const AREA_BIAS_MAX := 0.065
## The strips checked against them: depth biases above the areas' and up to this (footways and
## steps 0.1, the banks' bands and foam 0.07 / 0.09, the sandbars' rims 0.07, paving 0.08).
const STRIP_BIAS_MAX := 0.2
## main.gd camera_pitch is -30°: a metre up is half a metre nearer the camera.
const PITCH_SIN := 0.5
## No area stands more than this over the ground (the sandbars' fill: Y_AREA + 0.012) or has a
## bias over AREA_BIAS_MAX: a strip sample clear of that is clear of every area.
const AREA_TOP_Y := 0.032
const CELL := 8.0
## Pass 3: the cutting's box (rail_cut.gd BOX), the layers and the area each may lose (m2; rails
## 6 and 6 m2 after the fix, 5,872, 687 and 30 before it; gravel: 318).
const RAIL_BOX := Rect2(-3140.0, 740.0, 1250.0, 460.0)
const RAILS := {8: "rails", 9: "track beds", 15: "track gravel and the cutting's floor"}
const RAIL_ALLOWED := 400.0
## Pass 3 outside the cutting (Powiśle behind the club, F's reel pins 10-11 Dec: 10 m bed pieces sagged
## under the grid's triangles and the ground covered the sleepers; map_builder.gd RAIL_GRID_BENT).
const RAIL_CITY_ALLOWED := 400.0
## Pass 4: the layers, the slack at the asphalt's edge and between the two strips (m, m towards the
## camera), and the area that may fail (m2 of the city's million: slits between the road's own pieces, 34 to 36 on 2026-12-24).
const ROAD := 6
const KERB := 14
const TRACK := 24
const GUTTER := 25
const WEAR_EDGE := 0.05
const WEAR_ORDER := 0.004
const SECTOR_EDGE := 14.0
const WEAR_OFF_ALLOWED := 60.0
const WEAR_TIE_ALLOWED := 5.0
const STRIPS := {4: "footways and paving", 5: "cycle paths", 10: "steps", 17: "wet bands and rims", 18: "foam lines"}


func _initialize() -> void:
	var verbose := "--verbose" in OS.get_cmdline_user_args()
	var t0 := Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sectors="):
			_check_sectors(a.trim_prefix("--sectors="), "--prebuilt" in OS.get_cmdline_user_args(), verbose)
			return
	var map: Node3D = MapBuilder.new()
	root.add_child(map)
	var flat := ShaderMaterial.new()
	map.build(MAP_PATH, ShaderMaterial.new(), flat)
	var poked := {}
	var total := {}
	var hidden := {}
	var strips := {}
	var rail_hid := {}
	var rail_total := {}
	var city_hid := {}
	var city_total := {}
	var worst: Array = []
	# The areas' triangles (a, b, c each) and their bias; the strip samples some area could hide
	# (x, y, z and bias), with their kind and share of area, and the cells they are in.
	var tris := PackedVector3Array()
	var tri_bias := PackedFloat32Array()
	var cand := PackedVector3Array()
	var cand_bias := PackedFloat32Array()
	var cand_info: Array = []
	var cand_cells := {}
	var flats := _wear_layers()
	for c in map.get_children():
		var mi := c as MeshInstance3D
		if mi == null or mi.material_override != flat or mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count := idx.size() if idx.size() > 0 else v.size()
			for t in range(0, count, 3):
				var i0 := idx[t] if idx.size() > 0 else t
				var id := int(round(uv[i0].y))
				var bias := uv[i0].x
				var area_pass := KINDS.has(id) and bias >= 0.0 and bias <= AREA_BIAS_MAX
				var strip := STRIPS.has(id) and bias > AREA_BIAS_MAX and bias <= STRIP_BIAS_MAX
				var rail := RAILS.has(id) and bias > STRIP_BIAS_MAX - 0.05 and bias <= 0.5
				if flats.has(id) and bias >= 0.0:
					(flats[id] as Flat).add(v[i0], v[idx[t + 1] if idx.size() > 0 else t + 1], v[idx[t + 2] if idx.size() > 0 else t + 2], bias)
				if not area_pass and not strip and not rail:
					continue
				var a := v[i0]
				var b := v[idx[t + 1] if idx.size() > 0 else t + 1]
				var cc := v[idx[t + 2] if idx.size() > 0 else t + 2]
				var area := absf((b.x - a.x) * (cc.z - a.z) - (cc.x - a.x) * (b.z - a.z)) * 0.5
				var centre := (a + b + cc) / 3.0
				if rail:
					var in_cut := RAIL_BOX.has_point(Vector2(centre.x, centre.z))
					var tot: Dictionary = rail_total if in_cut else city_total
					var hid: Dictionary = rail_hid if in_cut else city_hid
					tot[id] = float(tot.get(id, 0.0)) + area
					for p: Vector3 in [centre, (centre + a) * 0.5, (centre + b) * 0.5, (centre + cc) * 0.5]:
						var over: float = map._drawn_height(p.x, p.z) - p.y
						if over * PITCH_SIN >= bias:
							hid[id] = float(hid.get(id, 0.0)) + area * 0.25
							if verbose:
								worst.append([over, p.x, p.z, RAILS[id]])
					continue
				if area_pass:
					total[id] = float(total.get(id, 0.0)) + area
					tris.append_array([a, b, cc])
					tri_bias.append(bias)
				else:
					strips[id] = float(strips.get(id, 0.0)) + area
				for p: Vector3 in [centre, (centre + a) * 0.5, (centre + b) * 0.5, (centre + cc) * 0.5]:
					var ground: float = map._drawn_height(p.x, p.z)  # map round 2: the drawn ground (it follows the aprons)
					if area_pass:
						var depth := ground - p.y
						if depth > POKE:
							poked[id] = float(poked.get(id, 0.0)) + area * 0.25
							if verbose:
								worst.append([depth, p.x, p.z, KINDS[id]])
					elif (ground + AREA_TOP_Y) * PITCH_SIN + AREA_BIAS_MAX >= p.y * PITCH_SIN + bias:
						cand.append(p)
						cand_bias.append(bias)
						cand_info.append([id, area * 0.25])
						cand_cells[Vector2i(floori(p.x / CELL), floori(p.z / CELL))] = true
	# The area triangles over the cells the candidates are in.
	var cells := {}
	for k in tri_bias.size():
		var a := tris[k * 3]
		var b := tris[k * 3 + 1]
		var cc := tris[k * 3 + 2]
		var lo := Vector2(minf(a.x, minf(b.x, cc.x)), minf(a.z, minf(b.z, cc.z)))
		var hi := Vector2(maxf(a.x, maxf(b.x, cc.x)), maxf(a.z, maxf(b.z, cc.z)))
		for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
			for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
				var key := Vector2i(cx, cz)
				if cand_cells.has(key):
					var list: PackedInt32Array = cells.get(key, PackedInt32Array())
					list.append(k)
					cells[key] = list
	for n in cand.size():
		var p := cand[n]
		var near := p.y * PITCH_SIN + cand_bias[n]
		var excused := false
		for ex: Array in EXCUSED:
			if Vector2(p.x, p.z).distance_to(ex[0]) <= float(ex[1]):
				excused = true
		if excused:
			continue
		for k: int in cells.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), PackedInt32Array()):
			var a := tris[k * 3]
			var b := tris[k * 3 + 1]
			var cc := tris[k * 3 + 2]
			var w := Geometry3D.get_triangle_barycentric_coords(Vector3(p.x, 0.0, p.z), Vector3(a.x, 0.0, a.z),
					Vector3(b.x, 0.0, b.z), Vector3(cc.x, 0.0, cc.z))
			if w.x < -0.0001 or w.y < -0.0001 or w.z < -0.0001 or w == Vector3.ZERO:
				continue
			var short := (a.y * w.x + b.y * w.y + cc.y * w.z) * PITCH_SIN + tri_bias[k] - near
			if short >= 0.0:
				var id: int = cand_info[n][0]
				hidden[id] = float(hidden.get(id, 0.0)) + float(cand_info[n][1])
				if verbose:
					worst.append([short / PITCH_SIN, p.x, p.z, STRIPS[id]])
				break
	var fails := 0
	for id in KINDS:
		var p := float(poked.get(id, 0.0))
		print("check_drape: %s: %.0f m2 of %.0f m2 under the ground by more than %.1f m" % [KINDS[id], p,
				float(total.get(id, 0.0)), POKE])
		if p >= ALLOWED:
			fails += 1
	for id in STRIPS:
		var h := float(hidden.get(id, 0.0))
		print("check_drape: %s: %.0f m2 of %.0f m2 hidden by an area under them" % [STRIPS[id], h, float(strips.get(id, 0.0))])
		if h >= ALLOWED_STRIPS:
			fails += 1
	for id in RAILS:
		var h := float(rail_hid.get(id, 0.0))
		print("check_drape: %s in the cutting: %.0f m2 of %.0f m2 under the ground" % [RAILS[id], h, float(rail_total.get(id, 0.0))])
		if h >= RAIL_ALLOWED:
			fails += 1
	for id in RAILS:
		var h := float(city_hid.get(id, 0.0))
		print("check_drape: %s outside the cutting: %.0f m2 of %.0f m2 under the ground" % [RAILS[id], h, float(city_total.get(id, 0.0))])
		if h >= RAIL_CITY_ALLOWED:
			fails += 1
	fails += _check_wear(flats, verbose)
	if verbose:
		worst.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		for w in worst.slice(0, 20):
			print("  %.2f m at %.0f, %.0f (%s)  --at=%.0f,%.0f" % [w[0], w[1], w[2], w[3], w[1], w[2]])
	print("check_drape: %s in %d ms" % ["OK" if fails == 0 else "%d kinds fail" % fails, Time.get_ticks_msec() - t0])
	map.free()
	quit(0 if fails == 0 else 1)


func _wear_layers() -> Dictionary:
	return {ROAD: Flat.new(), KERB: Flat.new(), TRACK: Flat.new(), GUTTER: Flat.new()}


## Pass 4 on a few sectors, built as the streamer builds them or read from the saved scenes.
func _check_sectors(list: String, prebuilt: bool, verbose: bool) -> void:
	var map: Node3D = MapBuilder.new()
	root.add_child(map)
	var flat := ShaderMaterial.new()
	if not prebuilt:
		map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json")), ShaderMaterial.new(), flat)
	var flats := _wear_layers()
	for part in list.split(";", false):
		var ij := part.split(",")
		var key := Vector2i(int(ij[0]), int(ij[1]))
		var sector: Node3D
		if prebuilt:
			sector = (load(MapBuilder.SECTOR_DIR + MapBuilder.sector_name(key) + ".scn") as PackedScene).instantiate()
		else:
			sector = map.build_sector(key)
		var inner := Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2.ONE * MapBuilder.SECTOR).grow(-SECTOR_EDGE)
		for mi: MeshInstance3D in sector.find_children("*", "MeshInstance3D", true, false):
			var mat := mi.material_override as ShaderMaterial
			if mi.mesh == null or mat == null or not (mat == flat or (prebuilt and mat.shader != null and mat.shader.resource_path.contains("ground"))):
				continue
			for s in mi.mesh.get_surface_count():
				var arr := mi.mesh.surface_get_arrays(s)
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
				for t in range(0, idx.size(), 3):
					var id := int(round(uv[idx[t]].y))
					var mid := (v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0
					if flats.has(id) and uv[idx[t]].x >= 0.0 and (id == ROAD or id == KERB or inner.has_point(Vector2(mid.x, mid.z))):
						(flats[id] as Flat).add(v[idx[t]], v[idx[t + 1]], v[idx[t + 2]], uv[idx[t]].x)
		sector.free()
	var fails := _check_wear(flats, verbose)
	print("check_drape: %s (the wear in sectors %s, %s)" % ["OK" if fails == 0 else "%d kinds fail" % fails, list, "saved" if prebuilt else "built"])
	map.free()
	quit(0 if fails == 0 else 1)


## Pass 4: the wear strips on the asphalt, and the gutter over the track. Returns the failures.
func _check_wear(flats: Dictionary, verbose: bool) -> int:
	var road: Flat = flats[ROAD]
	var kerb: Flat = flats[KERB]
	var tracks: Flat = flats[TRACK]
	var fails := 0
	for id: int in [GUTTER, TRACK]:
		var strip: Flat = flats[id]
		var total := 0.0
		var off := 0.0
		var seen := 0.0
		var shared := 0.0
		var ties := 0.0
		var spots: Array = []
		var tie_spots: Array = []
		for k in strip.bias.size():
			var a := strip.tris[k * 3]
			var b := strip.tris[k * 3 + 1]
			var c := strip.tris[k * 3 + 2]
			var area := absf((b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)) * 0.5
			var mid := (a + b + c) / 3.0
			total += area
			# The corners and the sides' middles, a hair inside: the strip's own edge is what leaves the road.
			for p: Vector3 in [a, b, c, (a + b) * 0.5, (b + c) * 0.5, (c + a) * 0.5]:
				var q := p.move_toward(mid, 0.02)
				if not road.near(q, WEAR_EDGE):
					off += area / 6.0
					if kerb.nearest(q) == -INF:
						seen += area / 6.0
						spots.append([area / 6.0, q.x, q.z])
				if id == GUTTER:
					var track := tracks.nearest(q)
					if track > -INF and tracks.holds(q, WEAR_EDGE):
						shared += area / 6.0
						if q.y * PITCH_SIN + strip.bias[k] - track < WEAR_ORDER:
							ties += area / 6.0
							tie_spots.append([area / 6.0, q.x, q.z])
		print("check_drape: %s: %.0f m2 of %.0f m2 past the asphalt (%.0f m2 of it seen beside the kerb), %d triangles" % [
				"gutters" if id == GUTTER else "wheel tracks", off, total, seen, strip.bias.size()])
		if off >= WEAR_OFF_ALLOWED:
			fails += 1
		if id == GUTTER:
			print("check_drape: gutters over wheel tracks: %.0f m2 of %.0f m2 shared without a clear order" % [ties, shared])
			if ties >= WEAR_TIE_ALLOWED:
				fails += 1
		if verbose:
			for list: Array in [spots, tie_spots]:
				list.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
				for w: Array in list.slice(0, 12):
					print("  %s %.2f m2 --at=%.1f,%.1f" % ["past the asphalt" if list == spots else "no order", w[0], w[1], w[2]])
	return fails


## One flat layer's triangles on a grid, read in plan.
class Flat:
	const STOREY := 1.0
	var tris := PackedVector3Array()
	var bias := PackedFloat32Array()
	var _cells: Dictionary[Vector2i, Array] = {}

	func add(a: Vector3, b: Vector3, c: Vector3, at_bias: float) -> void:
		var k := bias.size()
		tris.append(a)
		tris.append(b)
		tris.append(c)
		bias.append(at_bias)
		for cz in range(floori(minf(a.z, minf(b.z, c.z)) / CELL), floori(maxf(a.z, maxf(b.z, c.z)) / CELL) + 1):
			for cx in range(floori(minf(a.x, minf(b.x, c.x)) / CELL), floori(maxf(a.x, maxf(b.x, c.x)) / CELL) + 1):
				var key := Vector2i(cx, cz)
				if not _cells.has(key):
					_cells[key] = []
				_cells[key].append(k)

	## How near the camera the layer's top lies at p (its height's share and its bias); -INF: not there.
	func nearest(p: Vector3) -> float:
		var best := -INF
		for k: int in _cells.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), []):
			var y := _height(k, p)
			if y > -INF:
				best = maxf(best, y * PITCH_SIN + bias[k])
		return best

	## Whether the layer is at p in plan, at any height, or within `slack` m of it.
	func near(p: Vector3, slack: float) -> bool:
		for d: Vector3 in [Vector3.ZERO, Vector3(slack, 0, 0), Vector3(-slack, 0, 0), Vector3(0, 0, slack), Vector3(0, 0, -slack)]:
			if _at(p + d, INF):
				return true
		return false

	## Whether the layer holds p and `slack` m round it: not only its edge.
	func holds(p: Vector3, slack: float) -> bool:
		return _at(p) and _at(p + Vector3(slack, 0, 0)) and _at(p - Vector3(slack, 0, 0)) \
				and _at(p + Vector3(0, 0, slack)) and _at(p - Vector3(0, 0, slack))

	func _at(p: Vector3, reach := STOREY) -> bool:
		for k: int in _cells.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), []):
			if _height(k, p, reach) > -INF:
				return true
		return false

	## Triangle k's height over or under p, -INF when it is not there or `reach` m or more away: a bridge's
	## road is not the street's below it.
	func _height(k: int, p: Vector3, reach := STOREY) -> float:
		var a := tris[k * 3]
		var b := tris[k * 3 + 1]
		var c := tris[k * 3 + 2]
		if not Geometry2D.point_is_inside_triangle(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)):
			return -INF
		var w := Geometry3D.get_triangle_barycentric_coords(Vector3(p.x, 0.0, p.z), Vector3(a.x, 0.0, a.z),
				Vector3(b.x, 0.0, b.z), Vector3(c.x, 0.0, c.z))
		var y := a.y * w.x + b.y * w.y + c.y * w.z
		return y if absf(y - p.y) < reach else -INF
