extends SceneTree
## The railway end to end (F 2026-12-06, "run the trains end to end, find where it breaks"):
## walks every track the trains run on (trains.gd's pieces, both city paths' map index) every
## STEP m and measures what a player sees break:
##   STEP_V  the rails' height jumps more than 0.15 m within one metre;
##   GRADE   the line climbs or falls more than MAX_GRADE over 20 m (real main lines stay under
##           ~2.5 %; a 4 % run is a ramp a train never takes);
##   WOBBLE  the profile bends (second difference over 10 m) more than 0.25 m: a bump the DEM's
##           platforms or kerbs made, which a real track never has;
##   TRAIN   a running train's car (trains.gd, 20 simulated minutes on the real map) stands more
##           than 0.15 m off the rails' height under its front, middle or rear (it floats over them
##           or sinks into them), counted per car end per second;
##   BURIED  the builder's own rail layers (gravel, ballast and sleepers, rails: the triangles
##           _build_rail_beds and _build_rails emit) where the drawn ground hides them from the
##           camera (its depth over the layer's bias at the 30° pitch, check_drape's rule), in m2 of
##           each layer, map-wide; SUNK is the same with any physical depth over 2 cm;
##   CLEAR   a deck over the track leaves less than 5.6 m (catenary; trains 4.4 m): the deficit;
##   OVER    a street's or a path's deck (not the railway's own) at the track's height or under it
##           by less than a train's height: the train runs on the bridge or through it, not under
##           it (beta tester, build 20, "pociąg przejechał po moście na Woli zamiast pod nim": the
##           outer tracks rode at the Towarowa slab's level at Plac Zawiszy before #1464). CLEAR
##           counts only gaps over 0.5 m, so this case had no guard. Any one fails;
##   HELD    a track in the cutting (rail_cut.gd) drawn more than HELD m over its floor: a street's
##           apron or landing holds the ground up there, so the street covers the track (build 20,
##           Plac Zawiszy: its beds tore through the paving); make it a covered way (Trains.COVERED);
##   PHASE   where one track runs on (a bend, or two pieces joined end to end, no switch), the
##           ballast's sleepers (ground.gdshader, every 0.65 m along street.x) out of step by more
##           than PHASE_TOL m between the two sides: the track visibly jumps (Powiśle reel
##           2026-12-10). More than PHASE_LOOPS fail, not only a cell worse than its baseline;
##   KINK    an island platform's edge (rail_yard.gd) off the straight line through the edge two
##           samples each side by more than KINK_TOL m: the island follows the footway's jogs, not
##           its tracks (build 20 M2 item 4, Główna's west end). Any one fails;
##   TIPS    Powiśle's platform slabs, indexed tops and ballast must meet at the shortened ends;
##   MAST    a catenary mast or gantry leg (map_builder.catenary_plan, the builder's own spots)
##           stands in a platform (mapped or an island the yard found), under a deck or a roof, or
##           a gantry's beam runs through a roof (why 4, build 20 M2: Ochota's hall).
##   HALL    Warszawa Ochota's hall deck not at the street's level beside it (build 20 M2: it stood
##           on the cutting's floor), whatever the baseline.
## Prints totals per kind and the worst spots (with x,z for shots); --csv=PATH writes every
## finding. The gate (Astra's critique of the plan: a city-wide total lets a new break at one
## station hide behind a fix at another) is per 50 m cell and kind against
## tools/check_rail_network_baseline.json: a cell worse than its baseline (+5 % and a small
## slack) or a new cell fails, and so does too little coverage (tracks, km, mast feet, train
## samples). Fixes lower the baseline with --record. ~1 min.
##   godot --headless --path game --script res://tools/check_rail_network.gd [-- --record] [--path=runtime|prebuilt] [--csv=/tmp/rail.csv]
## docs/design/rail-network.md is the plan these numbers drive.

const MapBuilder := preload("res://scripts/map_builder.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Trains := preload("res://scripts/trains.gd")
const Railway := preload("res://scripts/landmarks/railway.gd")
const INDEX_JSON := "res://map/index.json"
const INDEX_SCENE := "res://map/index.res"

const STEP := 1.0
const MAX_GRADE := 0.035
const CLEARANCE := 5.6
## OVER: a road or path deck within this far under the rails' height cuts through the train's body.
const TRAIN_HEIGHT := 4.4
## HELD: a track more than this over its cutting's floor.
const HELD := 1.0
const BASELINE := "../tools/check_rail_network_baseline.json"
const CELL := 50.0
## A cell may grow by this share and this much (m, m2, car-end samples) before it fails.
const SLACK_SHARE := 0.05
const SLACK := 3.0
## Coverage floors: a run under these measured nothing worth gating.
const MIN_TRACKS := 200
const MIN_KM := 35.0
const MIN_FEET := 300
const MIN_CAR_SAMPLES := 20000
const GLOWNA_END := Vector2(-2835.0, 1066.1)
const POWISLE_TIPS := [Vector2(362, -22), Vector2(370, -11)]

var _path := "runtime"
var _csv := ""
var _record := false
var cells := {}   # "KIND i,j" -> amount
var rows: Array = []   # [kind, x, z, value, piece]
var counts := {}
var worst := {}
var area_total := {}
var area_hid := {}
var area_sunk := {}
var hid_cells := {}
## Gantry beams through a roof (build 20 M2): each one fails, whatever the baseline.
var beams: Array[Vector2] = []
## Station halls on a deck over the cutting standing on the rails (build 20 M2, F 2026-12-10:
## Warszawa Ochota's floor came out at the cutting's floor, 6 m under the street).
var halls: Array[String] = []
var platform_problems: Array[String] = []
var kink_samples := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--path="):
			_path = a.trim_prefix("--path=")
		elif a == "--record":
			_record = true
		elif a.begins_with("--csv="):
			_csv = a.trim_prefix("--csv=")
	var t0 := Time.get_ticks_msec()
	var map := _open_map(_path == "prebuilt")
	if map == null:
		quit(1)
		return
	print("check_rail_network: map open in %d ms" % (Time.get_ticks_msec() - t0))
	var data: Dictionary = map.data
	var rails: Array = Trains.service_rails(data.get("rails", []))
	var total := 0.0
	var seen := {}
	for ri in rails.size():
		var r: Dictionary = rails[ri]
		var pts := PackedVector2Array()
		var f: Array = r["p"]
		for i in range(0, f.size() - 1, 2):
			pts.append(Vector2(f[i], f[i + 1]))
		var key := "%.1f,%.1f|%.1f,%.1f" % [pts[0].x, pts[0].y, pts[pts.size() - 1].x, pts[pts.size() - 1].y]
		if seen.has(key):
			continue
		seen[key] = true
		total += _walk(map, pts, int(r.get("dk", -1)), ri)
	_masts(map)
	_kinks(map)
	_station_halls(map)
	_layers(map)
	_map = map
	_t0 = t0
	_seen = seen.size()
	_total = total


func _cell_add(kind: String, p: Vector2, amount: float) -> void:
	var key := "%s %d,%d" % [kind, floori(p.x / CELL), floori(p.y / CELL)]
	cells[key] = float(cells.get(key, 0.0)) + amount


func _note(kind: String, p: Vector2, v: float, track: int) -> void:
	_cell_add(kind, p, 1.0)
	counts[kind] = int(counts.get(kind, 0)) + 1
	rows.append([kind, p.x, p.y, v, track])
	var w: Array = worst.get(kind, [0.0, 0.0, 0.0, -1])
	if absf(v) > absf(w[0]):
		worst[kind] = [v, p.x, p.y, track]


func _walk(map: MapBuilder, pts: PackedVector2Array, dk: int, ri: int) -> float:
	var cum := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		cum.append(cum[i - 1] + pts[i].distance_to(pts[i - 1]))
	var length := cum[cum.size() - 1]
	if length < 2.0:
		return 0.0
	var n := int(length / STEP) + 1
	var ps := PackedVector2Array()
	var hs := PackedFloat32Array()
	var k := 0
	for s_i in n + 1:
		var s := minf(s_i * STEP, length)
		while k < pts.size() - 2 and cum[k + 1] < s:
			k += 1
		var seg := cum[k + 1] - cum[k]
		var p := pts[k].lerp(pts[k + 1], (s - cum[k]) / seg if seg > 0.0001 else 0.0)
		ps.append(p)
		hs.append(map.deck_height(dk, p.x, p.y))
	for i in ps.size():
		var s := i * STEP
		var p := ps[i]
		if i > 0 and absf(hs[i] - hs[i - 1]) > 0.15:
			_note("STEP_V", p, hs[i] - hs[i - 1], ri)
		if i >= 20 and i % 5 == 0:
			var g := (hs[i] - hs[i - 20]) / 20.0
			if absf(g) > MAX_GRADE:
				_note("GRADE", p, g, ri)
		if i >= 10 and i + 10 < ps.size() and i % 5 == 0:
			var bend := hs[i] - (hs[i - 10] + hs[i + 10]) * 0.5
			if absf(bend) > 0.25:
				_note("WOBBLE", p, bend, ri)
		# Build 20 (Plac Zawiszy): a track in the cutting drawn over its floor, held up at a street's
		# height by an apron or a landing where the street covers it: its beds tore through the paving.
		# Such a stretch is a covered way (Trains.COVERED), not a track drawn under the street.
		if dk < 0 and map._cut.has(p):
			var c: Vector3 = map._cut.at(p.x, p.y, map._grid_height(p.x, p.y))
			if c.y >= 0.5 and c.y < 1.5 and hs[i] - c.x > HELD:
				_note("HELD", p, hs[i] - c.x, ri)
		for top: float in map._decks_at(p.x, p.y):
			var gap := top - hs[i]
			if gap > 0.5 and gap < CLEARANCE:
				_note("CLEAR", p, CLEARANCE - gap, ri)
		for top: float in map._decks_at(p.x, p.y, null, true):
			var gap := top - hs[i]
			if gap <= 0.5 and gap > -TRAIN_HEIGHT:
				_note("OVER", p, gap, ri)
	return length


func _in_tunnel(p: Vector2) -> bool:
	for t: Array in Trains.all_tunnels():
		if Geometry2D.is_point_in_polygon(p, PackedVector2Array(t)):
			return true
	return false


## Warszawa Ochota's hall (railway.gd och_hall_frame, och_deck_levels) on the real terrain: +u
## must point to the street (the ground OCH_PROBE m out on that side at least 3 m over the
## cutting's floor under the hall) and the deck must be the street's level, not the floor's.
func _station_halls(map: MapBuilder) -> void:
	var ground := map.terrain_height
	for l: Dictionary in map.data.get("landmarks", []):
		if str(l.get("name", "")) != Railway.OCH_OSM:
			continue
		var q := PackedVector2Array()
		var f: Array = l["p"]
		for i in range(0, f.size() - 1, 2):
			q.append(Vector2(f[i], f[i + 1]))
		var fr := Railway.och_hall_frame(q, ground)
		var o: Vector2 = fr[0]
		var out: Vector2 = o + (fr[1] as Vector2) * (float(fr[3]) + Railway.OCH_PROBE)
		var street: float = ground.call(out.x, out.y)
		var floor_y: float = Railway.och_deck_levels(fr, ground).y
		var sector := _sector(map, _sector_key(o))
		var top := _top_faces(sector, Railway.OCH_CONCRETE.lightened(0.05))
		sector.free()
		var deck := _top_at(top, o)
		print("  HALL    %s: built deck %.1f m, street %.1f m, cutting floor %.1f m" % [Railway.OCH_OSM, deck, street, floor_y])
		if street - floor_y < 3.0:
			halls.append("HALL: %s's +u side (%.0f,%.0f) is no street over the cutting (%.1f m vs floor %.1f m)" % [Railway.OCH_OSM, out.x, out.y, street, floor_y])
		if is_nan(deck) or absf(deck - street) > 0.8:
			halls.append("HALL: %s's built deck at %.1f m, the street beside it at %.1f m" % [Railway.OCH_OSM, deck, street])
		return
	halls.append("HALL: no %s landmark outline in the map" % Railway.OCH_OSM)


## The builder's own mast and gantry feet (map_builder.catenary_plan): each tested against the
## mapped platforms, the islands the yard found (`_yard.base_at`), the decks and the roofs over it.
func _masts(map: MapBuilder) -> void:
	var plats: Array[PackedVector2Array] = []
	for pl in map.data.get("platforms", []):
		var q := PackedVector2Array()
		var f: Array = pl["p"]
		for i in range(0, f.size() - 1, 2):
			q.append(Vector2(f[i], f[i + 1]))
		if q.size() >= 3:
			plats.append(q)
	var plan := map.catenary_plan()
	var feet: Array = []
	for m: Array in plan.get("masts", []):
		feet.append([(m[0] as Vector2) + (m[1] as Vector2) * MapBuilder.MAST_OUT, float(m[3])])
	for row: Array in plan.get("gantries", []):
		var y := -INF
		for r: Array in row:
			y = maxf(y, float(r[3]))
		var legs := MapBuilder.gantry_feet(row)
		for q: Vector2 in legs:
			feet.append([q, y])
		# Build 20 M2: the beam between the legs runs through no roof (Ochota's hall).
		var hit: Vector2 = map.beam_hit(legs[0], legs[1], y)
		if hit != Vector2.INF:
			_note("MAST", hit, 4.0, -1)
			beams.append(hit)
	for fy: Array in feet:
		var foot: Vector2 = fy[0]
		var y: float = fy[1]
		var why := 0.0
		for pl in plats:
			if Geometry2D.is_point_in_polygon(foot, pl):
				why = 1.0
		if why == 0.0 and map._yard != null and not is_nan(map._yard.base_at(foot)):
			why = 1.0
		for top: float in map._decks_at(foot.x, foot.y):
			if top > y + 1.0 and top < y + MapBuilder.CATENARY_H + 3.0:
				why = 2.0
		var roof: float = map.roof_height(foot.x, foot.y)
		if why == 0.0 and roof > y + 1.0 and roof < y + MapBuilder.CATENARY_H + 3.0:
			why = 3.0
		if why > 0.0:
			_note("MAST", foot, why, -1)
	counts["MAST_ALL"] = feet.size()


## The builder's rail layers (map_builder _build_rail_beds at bias 0.2, _build_rails at 0.46, as in
## build), each triangle sampled at four points (check_drape's rule): hidden from the 30° camera
## when the drawn ground's height over it, halved, reaches its bias; sunk when it is under it at all.
const PITCH_SIN := 0.5
const LAYER_NAMES := {8: "rails", 9: "ballast", 15: "gravel"}
## The sleepers' step (ground.gdshader) and how far out of it two sides of a join may be.
## A footway jog kinked an edge 2-3 m; a real island tapering where its tracks close in bends
## its edge up to 0.5 m over 12 m (Główna's west islands).
const KINK_TOL := 0.6
const SLEEPER_STEP := 0.65
const PHASE_TOL := 0.05
const MIN_PHASE_JOINS := 500
## Where a ring of track closes (both pieces at a join already placed from their other ends,
## MapBuilder.rail_phases) the last join cannot match: one today (Stadion, 2182,-2069). The bug
## this guards made 1,214.
const PHASE_LOOPS := 2

func _layers(map: MapBuilder) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	map._cover_on = false
	map._drape_bias = 0.2
	map._build_rail_beds(st)
	map._drape_bias = 0.46
	map._build_rails(st)
	map._drape_bias = -1.0
	var arr := st.commit_to_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	_phase(map, v, uv, arr[Mesh.ARRAY_TEX_UV2])
	for t in range(0, v.size(), 3):
		var id := int(round(uv[t].y))
		if not LAYER_NAMES.has(id):
			continue
		var bias := uv[t].x
		var a := v[t]
		var b := v[t + 1]
		var c := v[t + 2]
		var area := absf((b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)) * 0.5
		var centre := (a + b + c) / 3.0
		var key: String = LAYER_NAMES[id]
		area_total[key] = float(area_total.get(key, 0.0)) + area
		for q: Vector3 in [centre, (centre + a) * 0.5, (centre + b) * 0.5, (centre + c) * 0.5]:
			var over: float = map._drawn_height(q.x, q.z) - q.y
			if over > 0.02:
				area_sunk[key] = float(area_sunk.get(key, 0.0)) + area * 0.25
				_cell_add("SUNK_" + key, Vector2(q.x, q.z), area * 0.25)
			if over * PITCH_SIN >= bias:
				area_hid[key] = float(area_hid.get(key, 0.0)) + area * 0.25
				_cell_add("HID_" + key, Vector2(q.x, q.z), area * 0.25)
				var cell := Vector2i(floori(q.x / 50.0), floori(q.z / 50.0))
				hid_cells[cell] = float(hid_cells.get(cell, 0.0)) + area * 0.25
				rows.append(["BURIED_" + key, q.x, q.z, over, -1])


## KINK: locate each planned edge sample in the built slab, then measure its deviation from
## the chord two samples each side. Check Główna's walkers and Powiśle's slab ends in the same pass.
func _kinks(map: MapBuilder) -> void:
	var powisle := _sector_key(POWISLE_TIPS[0])
	var keys := {_sector_key(GLOWNA_END): true, powisle: true}
	for pl: Dictionary in map._yard.platforms:
		var pts: PackedVector2Array = pl["p"]
		for k in pts.size() - 1:
			keys[_sector_key((pts[k] + pts[k + 1]) * 0.5)] = true
	var vertices := {}
	var glow_top := PackedVector3Array()
	for key: Vector2i in keys:
		var sector := _sector(map, key)
		var top := _top_faces(sector, MapBuilder.PLATFORM_TILES)
		if key == powisle:
			_powisle_platforms(map, top, _top_faces(sector, Color(MapBuilder.SURFACE_STYLE["ballast"][0])))
		sector.free()
		for v: Vector3 in top:
			var p := Vector2(v.x, v.z)
			var cell := Vector2i(p.floor())
			var points: PackedVector2Array = vertices.get(cell, PackedVector2Array())
			points.append(p)
			vertices[cell] = points
		if key == _sector_key(GLOWNA_END):
			glow_top = top
	for pl: Dictionary in map._yard.platforms:
		var pts: PackedVector2Array = pl["p"]
		var n := pts.size()
		for side: float in [1.0, -1.0]:
			var hw: PackedFloat32Array = pl["l"] if side > 0.0 else pl["r"]
			var e := PackedVector2Array()
			for k in n:
				var d := (pts[mini(k + 1, n - 1)] - pts[maxi(k - 1, 0)]).normalized()
				var p := pts[k] + Vector2(-d.y, d.x) * side * hw[k]
				e.append(_edge_vertex(vertices, p))
			if Vector2.INF in e:
				platform_problems.append("KINK: built platform edge missing near %s" % pts[0])
				continue
			for k in range(2, n - 2):
				kink_samples += 1
				var off := Geometry2D.get_closest_point_to_segment(e[k], e[k - 2], e[k + 2]).distance_to(e[k])
				if off > KINK_TOL:
					_note("KINK", e[k], off, -1)
	_platform_walkers(map, glow_top)


## The removed ends expose ballast. A few metres back, each slab still carries the indexed top.
func _powisle_platforms(map: MapBuilder, top: PackedVector3Array, ballast: PackedVector3Array) -> void:
	for tip: Vector2 in POWISLE_TIPS:
		if not is_nan(_top_at(top, tip)) or not is_nan(map.platform_top(tip.x, tip.y)):
			platform_problems.append("TIPS: Powiśle slab or indexed top still at %s" % tip)
		if is_nan(_top_at(ballast, tip)):
			platform_problems.append("TIPS: missing ballast at %s" % tip)
		var p := tip + Vector2(-7, 4)
		var slab := _top_at(top, p)
		var indexed := map.platform_top(p.x, p.y)
		if is_nan(slab) or is_nan(indexed) or absf(slab - indexed) > 0.02:
			platform_problems.append("TIPS: Powiśle slab %.2f, indexed top %.2f at %s" % [slab, indexed, p])
		if not is_nan(_top_at(ballast, p)):
			platform_problems.append("TIPS: ballast overlaps the Powiśle slab at %s" % p)


## Match a planned station along the edge with its nearby built vertex.
func _edge_vertex(vertices: Dictionary, p: Vector2) -> Vector2:
	var cell := Vector2i(p.floor())
	var best := Vector2.INF
	var distance := 0.8
	for x in range(cell.x - 1, cell.x + 2):
		for z in range(cell.y - 1, cell.y + 2):
			for v: Vector2 in vertices.get(Vector2i(x, z), PackedVector2Array()):
				var gap := p.distance_to(v)
				if gap < distance:
					distance = gap
					best = v
	return best


## Sample the last metres of the trimmed Główna footway using the ordinary pedestrian setup.
func _platform_walkers(map: MapBuilder, faces: PackedVector3Array) -> void:
	for path: Dictionary in map.data.get("paths", []):
		var flat: Array = path["p"]
		if path["k"] != "foot" or flat.size() < 4 or not Vector2(flat[-2], flat[-1]).is_equal_approx(GLOWNA_END):
			continue
		var people := Pedestrians.new()
		people.setup(map, null, null, {"paths": [path]})
		var length: float = people._len[0]
		var on := 0
		var off := 0
		var worst_gap := 0.0
		for i in 17:
			var s := length - 0.5 * i
			var p: Vector2 = people._at(0, s)
			var top := _top_at(faces, p)
			if is_nan(top):
				off += 1
				top = map.deck_height(-1, p.x, p.y)
			else:
				on += 1
			worst_gap = maxf(worst_gap, absf(people._height(0, s, p) - top))
		people.free()
		if on < 2 or off < 2:
			platform_problems.append("WALK: Główna platform end has %d samples on the slab and %d off" % [on, off])
		if worst_gap > 0.25:
			platform_problems.append("WALK: Główna walker height differs from the built surface by %.2f m at the trimmed end" % worst_gap)
		return
	platform_problems.append("WALK: missing Główna footway ending at %s" % GLOWNA_END)


func _sector_key(p: Vector2) -> Vector2i:
	return Vector2i((p / MapBuilder.SECTOR).floor())


## Open the sector through the city path under test.
func _sector(map: MapBuilder, key: Vector2i) -> Node3D:
	if _path == "prebuilt":
		var scene := load(MapBuilder.SECTOR_DIR + MapBuilder.sector_name(key) + ".scn") as PackedScene
		return scene.instantiate() as Node3D if scene != null else Node3D.new()
	return map.build_sector(key, false, false)


## Upward faces in the deck or slab's vertex colour (mesh colours are stored in eight bits).
func _top_faces(sector: Node3D, colour: Color) -> PackedVector3Array:
	var faces := PackedVector3Array()
	for node: Node in sector.get_children():
		var instance := node as MeshInstance3D
		if instance == null or instance.mesh == null:
			continue
		for surface in instance.mesh.get_surface_count():
			var arrays := instance.mesh.surface_get_arrays(surface)
			if arrays[Mesh.ARRAY_NORMAL] == null or arrays[Mesh.ARRAY_COLOR] == null:
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			for k in range(0, verts.size() if indices.is_empty() else indices.size(), 3):
				var i := k if indices.is_empty() else indices[k]
				var col := colours[i]
				if normals[i].y < 0.9 or absf(col.r - colour.r) > 0.005 or absf(col.g - colour.g) > 0.005 or absf(col.b - colour.b) > 0.005:
					continue
				for j in range(k, k + 3):
					faces.append(instance.transform * verts[j if indices.is_empty() else indices[j]])
	return faces


## Height of a built top at a plan point, or NAN where there is no face.
func _top_at(faces: PackedVector3Array, p: Vector2) -> float:
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(Vector3(p.x, 100.0, p.y),
				Vector3(p.x, -100.0, p.y), faces[i], faces[i + 1], faces[i + 2])
		if hit != null:
			return (hit as Vector3).y
	return NAN


## PHASE: at every point where one track runs on (a polyline's inner vertex, or an end shared by
## exactly two polylines), the ballast triangles over it (their street.x, interpolated there) must
## agree on where the sleepers fall, modulo SLEEPER_STEP. A switch (three or more ends) is left out.
func _phase(map: MapBuilder, v: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array) -> void:
	var grid := {}
	for t in range(0, v.size(), 3):
		if int(round(uv[t].y)) != 9:
			continue
		var lo := Vector2(minf(v[t].x, minf(v[t + 1].x, v[t + 2].x)), minf(v[t].z, minf(v[t + 1].z, v[t + 2].z)))
		var hi := Vector2(maxf(v[t].x, maxf(v[t + 1].x, v[t + 2].x)), maxf(v[t].z, maxf(v[t + 1].z, v[t + 2].z)))
		for cx in range(floori(lo.x / 4.0), floori(hi.x / 4.0) + 1):
			for cz in range(floori(lo.y / 4.0), floori(hi.y / 4.0) + 1):
				var c := Vector2i(cx, cz)
				var list: PackedInt32Array = grid.get(c, PackedInt32Array())
				list.append(t)
				grid[c] = list
	var rails: Array = Trains.trim_rails(map.data.get("rails", []))
	var degree := {}
	for r in rails:
		var f: Array = r["p"]
		for k: Vector2i in [MapBuilder._rail_key(f[0], f[1]), MapBuilder._rail_key(f[f.size() - 2], f[f.size() - 1])]:
			degree[k] = int(degree.get(k, 0)) + 1
	# Each polyline's segments by 4 m cell: a point within a ballast's width of a third track (a
	# switch's diverging leg, a crossing) sees that track's ballast too, and is left out.
	var segs := {}
	for ri in rails.size():
		var f: Array = rails[ri]["p"]
		for i in range(0, f.size() - 3, 2):
			var a := Vector2(f[i], f[i + 1])
			var b := Vector2(f[i + 2], f[i + 3])
			for cx in range(floori((minf(a.x, b.x) - 3.0) / 4.0), floori((maxf(a.x, b.x) + 3.0) / 4.0) + 1):
				for cz in range(floori((minf(a.y, b.y) - 3.0) / 4.0), floori((maxf(a.y, b.y) + 3.0) / 4.0) + 1):
					var list: Array = segs.get(Vector2i(cx, cz), [])
					list.append([ri, a, b])
					segs[Vector2i(cx, cz)] = list
	var seen := {}
	for ri in rails.size():
		var f: Array = rails[ri]["p"]
		var n := f.size() / 2
		for i in n:
			var key := MapBuilder._rail_key(f[i * 2], f[i * 2 + 1])
			if (i == 0 or i == n - 1) and int(degree.get(key, 0)) != 2:
				continue
			if seen.has(key):
				continue
			seen[key] = true
			var p := Vector2(f[i * 2], f[i * 2 + 1])
			var near := {ri: true}
			for sg: Array in segs.get(Vector2i(floori(p.x / 4.0), floori(p.y / 4.0)), []):
				if Geometry2D.get_closest_point_to_segment(p, sg[1], sg[2]).distance_to(p) < 3.0:
					near[sg[0]] = true
			var at_end := i == 0 or i == n - 1
			if near.size() > (2 if at_end else 1):
				continue
			var us := PackedFloat32Array()
			for t: int in grid.get(Vector2i(floori(p.x / 4.0), floori(p.y / 4.0)), PackedInt32Array()):
				var a := Vector2(v[t].x, v[t].z)
				var b := Vector2(v[t + 1].x, v[t + 1].z)
				var c := Vector2(v[t + 2].x, v[t + 2].z)
				var den := (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
				if absf(den) < 1e-6:
					continue
				var w0 := ((b.y - c.y) * (p.x - c.x) + (c.x - b.x) * (p.y - c.y)) / den
				var w1 := ((c.y - a.y) * (p.x - c.x) + (a.x - c.x) * (p.y - c.y)) / den
				var w2 := 1.0 - w0 - w1
				if w0 < -1e-4 or w1 < -1e-4 or w2 < -1e-4:
					continue
				us.append(w0 * uv2[t].x + w1 * uv2[t + 1].x + w2 * uv2[t + 2].x)
			if us.size() < 2:
				continue
			counts["PHASE_SEEN"] = int(counts.get("PHASE_SEEN", 0)) + 1
			var off := 0.0
			for j in range(1, us.size()):
				var d := fposmod(us[j] - us[0], SLEEPER_STEP)
				off = maxf(off, minf(d, SLEEPER_STEP - d))
			if off > PHASE_TOL:
				_note("PHASE", p, off, ri)


## Real trains on the real map: 20 simulated minutes at 2 updates a second, every car end checked
## against the rails' height there (deck_height on the track's deck).
func _trains(map: MapBuilder) -> void:
	var t: Trains = Trains.new()
	root.add_child(t)
	t.setup(map, map.data)
	t.view_reach = 1e6
	var dt := 0.5
	var cars := 0
	for k in int(20.0 * 60.0 / dt):
		t.step(dt)
		for tr: Trains.Train in t.trains:
			if not tr.active:
				continue
			for ci in tr.cars.size():
				var body := tr.cars[ci]
				if not body.visible:
					continue
				cars += 1
				var half := (body.get_child(0) as Node3D).scale.z * Trains.CAR * 0.5
				var fwd := -body.global_transform.basis.z.normalized()
				var o := body.global_transform.origin
				for e in [-half, 0.0, half]:
					var q := Vector2(o.x + fwd.x * e, o.z + fwd.z * e)
					var y: float = o.y + fwd.y * e - 0.15  # the car's floor line at this end (pitched)
					var rail := _rail_y(map, t, tr, q, y)
					if is_nan(rail):
						continue
					if absf(y - rail) > 0.15:
						_note("TRAIN", q, y - rail, tr.kind)
					# OVER on the running train itself (F 2026-12-19: follow every train end to end).
					for top: float in map._decks_at(q.x, q.y, null, true):
						if top - y <= 0.5 and top - y > -TRAIN_HEIGHT:
							_note("OVER", q, top - y, tr.kind)
	counts["TRAIN_SAMPLES"] = cars
	t.queue_free()


## The rails' height at q on the train's own pieces (the nearest piece of its trail).
func _rail_y(map: MapBuilder, t: Trains, tr: Trains.Train, q: Vector2, y: float) -> float:
	var best := INF
	var dk := -1
	for j in tr.trail:
		var pr := t._project(j, q)
		if pr.y < best:
			best = pr.y
			dk = t._deck[j]
	if best > 2.0:
		return NAN
	return map.deck_height(dk, q.x, q.y)


func _open_map(prebuilt: bool) -> MapBuilder:
	var map: MapBuilder
	if prebuilt:
		var scene := load(INDEX_SCENE) as PackedScene
		if scene == null:
			print("check_rail_network: no map/index.res (tools/setup_map.sh)")
			return null
		map = scene.instantiate() as MapBuilder
		root.add_child(map)
		SectorStreamer.ready_prebuilt(map)
	else:
		var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON))
		if not index is Dictionary:
			print("check_rail_network: no map/index.json (tools/setup_map.sh)")
			return null
		map = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
		map.data = map.index_data
	return map


var _map: MapBuilder
var _t0 := 0
var _seen := 0
var _total := 0.0
var _done := false


## The trains run once the tree is up (their cars' poses are global transforms).
func _process(_delta: float) -> bool:
	if _done or _map == null:
		return false
	_done = true
	var map := _map
	var t0 := _t0
	var total := _total
	_trains(map)
	print("check_rail_network: %d tracks, %.1f km walked in %d ms (%s)" % [_seen, total / 1000.0, Time.get_ticks_msec() - t0, _path])
	for key in ["gravel", "ballast", "rails"]:
		print("  BURIED  %-8s %7.0f m2 hidden, %7.0f m2 sunk, of %7.0f m2" % [key, float(area_hid.get(key, 0.0)), float(area_sunk.get(key, 0.0)), float(area_total.get(key, 0.0))])
	print("  MAST    %d of %d feet; TRAIN %d of %d car-end samples" % [int(counts.get("MAST", 0)), int(counts.get("MAST_ALL", 0)), int(counts.get("TRAIN", 0)), int(counts.get("TRAIN_SAMPLES", 0)) * 3])
	print("  KINK    %d built edge samples checked" % kink_samples)
	for k in ["STEP_V", "GRADE", "WOBBLE", "TRAIN", "CLEAR", "OVER", "HELD", "PHASE", "KINK", "MAST"]:
		var w: Array = worst.get(k, [0.0, 0.0, 0.0, -1])
		print("  %-7s %6d m  worst %.2f at %.0f,%.0f (track %d)" % [k, int(counts.get(k, 0)), w[0], w[1], w[2], w[3]])
	if _csv != "":
		var fa := FileAccess.open(_csv, FileAccess.WRITE)
		fa.store_line("kind,x,z,value,track")
		for row in rows:
			fa.store_line("%s,%.1f,%.1f,%.3f,%d" % row)
		fa.close()
	map.free()
	quit(_gate())
	return false


## The per-cell gate (or, with --record, the new baseline). 0 passes.
func _gate() -> int:
	var problems: Array[String] = []
	if _seen < MIN_TRACKS or _total / 1000.0 < MIN_KM:
		problems.append("coverage: %d tracks, %.1f km" % [_seen, _total / 1000.0])
	for hit: Vector2 in beams:
		problems.append("MAST: a gantry's beam runs through a roof at %.0f,%.0f (map_builder beam_hit)" % [hit.x, hit.y])
	problems.append_array(halls)
	problems.append_array(platform_problems)
	if kink_samples == 0:
		problems.append("KINK: no built island platform edge samples checked")
	if int(counts.get("MAST_ALL", 0)) < MIN_FEET:
		problems.append("coverage: %d mast feet" % int(counts.get("MAST_ALL", 0)))
	if int(counts.get("KINK", 0)) > 0:
		problems.append("KINK: %d island platform edge samples off their line (worst %s)" % [int(counts["KINK"]), str(worst.get("KINK"))])
	if int(counts.get("OVER", 0)) > 0:
		problems.append("OVER: %d m of track at or over a street's deck, the train runs on the bridge (worst %s)" % [int(counts["OVER"]), str(worst.get("OVER"))])
	if int(counts.get("PHASE", 0)) > PHASE_LOOPS:
		problems.append("PHASE: %d joins with the sleepers out of step (worst %s)" % [int(counts["PHASE"]), str(worst.get("PHASE"))])
	if int(counts.get("PHASE_SEEN", 0)) < MIN_PHASE_JOINS:
		problems.append("coverage: %d sleeper joins checked" % int(counts.get("PHASE_SEEN", 0)))
	if int(counts.get("TRAIN_SAMPLES", 0)) < MIN_CAR_SAMPLES:
		problems.append("coverage: %d car samples" % int(counts.get("TRAIN_SAMPLES", 0)))
	if _record:
		if not problems.is_empty():
			print("check_rail_network: not recorded, " + "; ".join(problems))
			return 1
		var out := {}
		var keys := cells.keys()
		keys.sort()
		for k: String in keys:
			out[k] = snappedf(float(cells[k]), 0.1)
		var fa := FileAccess.open(BASELINE, FileAccess.WRITE)
		fa.store_string(JSON.stringify(out, "\t", true) + "\n")
		fa.close()
		print("check_rail_network: OK (recorded %d cells)" % out.size())
		return 0
	var base: Variant = JSON.parse_string(FileAccess.get_file_as_string(BASELINE)) if FileAccess.file_exists(BASELINE) else null
	if not base is Dictionary:
		problems.append("no baseline %s (run with --record)" % BASELINE)
	else:
		var worse := 0
		for k: String in cells:
			var now := float(cells[k])
			var was := float((base as Dictionary).get(k, 0.0))
			if now > was * (1.0 + SLACK_SHARE) + SLACK:
				worse += 1
				if worse <= 20:
					problems.append("%s: %.1f, baseline %.1f" % [k, now, was])
		if worse > 20:
			problems.append("... %d cells worse in all" % worse)
		var better := 0
		for k: String in base:
			if float(cells.get(k, 0.0)) < float(base[k]) * (1.0 - SLACK_SHARE) - SLACK:
				better += 1
		if better > 0:
			print("check_rail_network: %d cells better than the baseline (lower it: --record)" % better)
	if problems.is_empty():
		print("check_rail_network: OK (%d cells within the baseline)" % cells.size())
		return 0
	for p in problems:
		print("  PROBLEM " + p)
	# The summary line carries the first problems: CI logs show only the lines this check prefixes.
	var names := PackedStringArray()
	for p in problems.slice(0, 12):
		names.append(p.get_slice(":", 0))
	print("check_rail_network: %d problems (%s)" % [problems.size(), "; ".join(names)])
	return 1
