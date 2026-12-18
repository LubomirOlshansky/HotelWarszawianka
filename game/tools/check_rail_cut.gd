extends SceneTree
## F (2026-12-03, by Varso): the WKD line's slot beside Aleje Jerozolimskie ran at the street's
## height (rail_cut.gd held only the cutting west of Żelazna), the tracks between the carriageways,
## OSM's fences standing on them, and the car park round it lay on railway gravel. The map's data
## alone (no meshes, no window), the runtime builder's heights:
##
## 1. The WKD slot (rail_cut.gd WKD_BOX): every track sample outside the tunnels lies in the
##    cutting, the ground on it at the set floor (FLOORS), SLOT_DEEP m or more under the street
##    beside it, the sides walls (no bank), and both ends end at a tunnel mouth (Trains.MOUTHS).
## 2. Aleje Jerozolimskie's carriageway and the car park beside the slot keep the street's height
##    (the cut never reaches them): STREET points within FLAT m of the grid.
## 3. OSM's fences along the slot are down in the cutting (map_builder.gd `in_cutting`), so they
##    are left out; the fences of the street round it are not.
## 4. The cutting west of Żelazna is still there (CUT_MIN_KM of track in it).
## 5. The car park (tools/varso_lot.py): its lots are asphalt, the railway land is not gravel.
## 6. The cut's bounds are one box per region (rail_cut.gd `boxes`): the ground between the WKD
##    slot and the cutting west of Żelazna is in none, so its strips stay cheap (one box spanning
##    both made s_-4_1 19 % heavier: check_sector_weight).
##
## 7. Nothing else is down there (F, 2026-12-03: "what is that", "a kind of road going down"): every
##    point of WKD_BOX lower than the street by over a metre lies within WIDE m of a WKD track (the
##    floor ran on 23 m into the street at the crossover), and the street beside the slot stands at
##    STREET_MIN or more (the 10 m grid's dip sank it 2 m: map_builder.gd GRID_HOLD_BOXES).
## 8. Nothing pokes out of the walls' faces and nothing dips behind them: on a walled side, RailCut.WKD_COPING_FROM + 0.2 m past
##    the floor's edge (behind the face, under its top) the ground lies at the street's level, by the
##    service bridges too (their approach fills stood out of the faces as tan shards; the old hidden dip
##    down to the floor under the coping let a car drive over the wall and fall, F 2026-12-17).
## 9. No road or footway drops into the slot (F's photo of the car park's entrance, 2026-12-03): every
##    road and path point inside WKD_BOX, every 0.5 m, drives at STREET_MIN - 1 m or more unless it is over a
##    tunnel. The two service bridges were OSM's 8 m decks over a slot 12 m from rim to rim, so their
##    south ends stood over the floor: the car dropped 7 m (tools/varso_lot.py SLOT_BRIDGES).
## 10. The banks end at the mapped retaining walls (build 20 M2): behind OSM's walls and parapets over
##    the cutting the ground is level (it ran on down the bank: Ochota's white jagged slope). Gated in
##    WALL_BOX, counted elsewhere.
##
## The slot's place comes from the map: the WKD samples are the baked rails inside WKD_BOX, so a
## re-bake that moves the tracks out of it fails step 1 (under 30 samples, or not on the floor).
##
## Prints `check_rail_cut: OK` or the failures and exit 1. ~15 s.
##   godot --headless --path game --script res://tools/check_rail_cut.gd [-- --verbose]

const MapBuilder := preload("res://scripts/map_builder.gd")
const RailCut := preload("res://scripts/rail_cut.gd")
const Trains := preload("res://scripts/trains.gd")
const MAP_PATH := "res://map/centrum.json"
const SLOT_DEEP := 5.5
const FLAT := 0.6
const CUT_MIN_KM := 3.0
const WIDE := 7.5        ## m from a track: its floor (1.5), the wall's foot (WALL_W 3.0), a 2 m sub-cell and 1 m slack
const STREET_MIN := 13.8
const WALL_NEAR := 1.5   ## m behind a mapped wall (step 10) ...
const WALL_BACK := 2.5   ## ... level with the ground this much further back
const WALL_LEVEL := 1.0
## Where step 10 fails (Ochota's wall and parapet along Aleje Jerozolimskie, F's build 20 shot);
## elsewhere it counts (a bank over a short garden wall, two walls one behind the other).
const WALL_BOX := Rect2(-2310.0, 885.0, 150.0, 60.0)
## At 2 m spacing, require a stretch of wall at Ochota to reach the level test.
const MIN_OCHOTA_WALL_SAMPLES := 20
const MOUTH_R := 12.0    ## m: the tunnel mouth's own portal and its flared walls (the tracks fan out there)
## [x, z, what]: the street's own height beside the slot.
const STREET := [
	[-1690.0, 703.0, "the car park north of the slot"],
	[-1740.0, 705.0, "the car park's west part"],
	[-1660.0, 745.0, "Aleje Jerozolimskie's north carriageway"],
	[-1720.0, 768.0, "Aleje Jerozolimskie's north carriageway, west"],
	[-1585.0, 692.0, "the street over the slot's covered east end"],
	[-1800.0, 768.0, "the street over the WKD tunnel by Plac Starynkiewicza"],
	[-1690.6, 737.5, "the parking strip south of the slot by the crossover (sank 2 m)"],
	[-1682.0, 747.3, "the parking strip, where the crossover's floor ran out to"],
	[-1700.0, 742.0, "the strip by the service bridges"],
]


## Whether p lies within MOUTH_R of a tunnel mouth (the tracks fan out and the walls flare there).
## Whether a cut sample (kind, past the nearest track's floor) lies where the ground must already be the
## coping's: on a bank or wall strip, WKD_COPING_FROM behind the wall's face (another track may be the
## nearest one and put the sample nearer its floor, where the rail beds still lie).
static func _under_coping(a: Vector3, setback: float) -> bool:
	return a.y >= 1.5 and a.z - setback >= RailCut.WKD_COPING_FROM


func _near_mouth(p: Vector2) -> bool:
	for m: Vector2 in Trains.MOUTHS:
		if m.distance_to(p) < MOUTH_R:
			return true
	return false


func _initialize() -> void:
	var verbose := "--verbose" in OS.get_cmdline_user_args()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	var map: Node3D = MapBuilder.new()
	root.add_child(map)
	map._setup(data, ShaderMaterial.new(), ShaderMaterial.new())
	var fails: Array[String] = []
	var cut = map._cut
	var floor_h := float((RailCut.FLOORS[0] as Array)[1])

	# 1. The slot.
	var samples := 0
	var down := 0
	var walled := 0
	var shards := 0
	for t: Dictionary in cut.tracks:
		var pts: PackedVector2Array = t["p"]
		var c: PackedByteArray = t["cut"]
		var w: PackedVector2Array = t["w"]
		for k in pts.size():
			var p := pts[k]
			if not RailCut.WKD_BOX.has_point(p) or map._over_tunnel(p.x, p.y):
				continue
			samples += 1
			var g: float = map._grid_height(p.x, p.y)
			var h: float = map.terrain_height(p.x, p.y)
			var street := maxf(g, 14.0)
			if c[k] == 1 and absf(h - floor_h) < 0.3 and street - h >= SLOT_DEEP:
				down += 1
			elif verbose or fails.size() < 12:
				fails.append("the WKD track at (%.0f, %.0f) lies at %.2f m (floor %.1f, street %.1f, in the cut %d)" % [
						p.x, p.y, h, floor_h, street, c[k]])
			if w[k].x > 0.5 or w[k].y > 0.5:
				walled += 1
			if k + 1 < pts.size():
				var d := (pts[k + 1] - p).normalized()
				var nm := Vector2(-d.y, d.x)
				var fw := float(t.get("fw", RailCut.FLOOR_W))
				for side in 2:
					if (w[k].x if side == 0 else w[k].y) < 0.5:
						continue
					var sv := Vector2.ZERO
					if t.has("s"):
						sv = (t["s"] as PackedVector2Array)[k]
					var q: Vector2 = p + nm * (1.0 if side == 0 else -1.0) * (fw + (sv.x if side == 0 else sv.y) + RailCut.WKD_COPING_FROM + 0.2)
					if map._over_tunnel(q.x, q.y):
						continue
					var hq: float = map.terrain_height(q.x, q.y)
					# The coping slab over the wall is the street's ground (F, 2026-12-17: a car drove over the
					# north wall by the car park and fell 6.4 m through the hidden dip under the slab): the ground
					# behind the face stands at the street's level, neither under it nor poking over it.
					if (hq > street + 0.6 or (hq < street - 0.6 and _under_coping(cut.at(q.x, q.y, street), sv.x if side == 0 else sv.y))) and not _near_mouth(q):
						shards += 1
						if shards <= 6:
							fails.append("behind the wall's face at (%.0f, %.0f) the ground stands at %.2f m, the street at %.2f: %s" % [
									q.x, q.y, hq, street, "it dips under the coping (a car falls in)" if hq < street else "it pokes out of the wall"])
	if samples < 30:
		fails.append("only %d WKD track samples in the slot (rail_cut.gd WKD_BOX)" % samples)
	if walled * 10 < samples * 8:
		fails.append("the slot is walled at %d of %d samples (the sides are walls: WALLED)" % [walled, samples])
	var mouths := 0
	for q: Vector2 in Trains.MOUTHS:
		if not RailCut.WKD_BOX.grow(20.0).has_point(q):
			continue
		for r in Trains.trim_rails(data.get("rails", [])):
			var f: Array = r["p"]
			var n := f.size()
			if Vector2(f[0], f[1]).distance_to(q) < Trains.PORTAL_R or Vector2(f[n - 2], f[n - 1]).distance_to(q) < Trains.PORTAL_R:
				mouths += 1
				break
	if mouths < 2:
		fails.append("the slot's tracks end at %d tunnel mouths, not 2" % mouths)

	# 2. The street round it.
	for s: Array in STREET:
		var x := float(s[0])
		var z := float(s[1])
		var g: float = map._grid_height(x, z)
		var h: float = map.terrain_height(x, z)
		if absf(h - g) > FLAT or h < STREET_MIN:
			fails.append("%s (%.0f, %.0f) lies at %.2f m, the grid %.2f (the street %.1f or more)" % [s[2], x, z, h, g, STREET_MIN])

	# 3. OSM's fences on the slot's edges.
	var dropped := 0
	var kept := 0
	for l: Dictionary in data.get("lines", []):
		if str(l.get("k", "")) != "fence":
			continue
		var pts: PackedVector2Array = map._pts(l["p"])
		var inside := 0
		for p in pts:
			inside += int(RailCut.WKD_BOX.has_point(p))
		if inside * 2 <= pts.size():
			continue
		if str(l.get("hz", "")) == "railway":
			if map.in_cutting(l["p"]):
				dropped += 1
			else:
				fails.append("the slot's fence at (%.0f, %.0f) is drawn: it stands on the cutting's edge, not in it" % [pts[0].x, pts[0].y])
		elif map.in_cutting(l["p"]):
			kept += 1
	if dropped < 2:
		fails.append("%d of the slot's fences found down in the cutting, not 2 or more" % dropped)

	# 4. West of Żelazna.
	var west := 0
	for t: Dictionary in cut.tracks:
		var pts: PackedVector2Array = t["p"]
		var c: PackedByteArray = t["cut"]
		for k in pts.size():
			if RailCut.BOX.has_point(pts[k]):
				west += c[k]
	if west * RailCut.STEP < CUT_MIN_KM * 1000.0:
		fails.append("the cutting west of Żelazna holds %.1f km of track, under %.1f" % [west * RailCut.STEP / 1000.0, CUT_MIN_KM])

	# 5. The car park.
	var lots := 0
	for s: Dictionary in data.get("surfaces", []):
		if s.has("lot") and str(s.get("k", "")) == "parking":
			lots += 1
		if str(s.get("k", "")) == "ballast" and Geometry2D.is_point_in_polygon(Vector2(-1700.0, 680.0), map._pts(s["p"])):
			fails.append("the railway land by Varso is gravel (tools/varso_lot.py)")
	if lots < 4:
		fails.append("%d of Varso's lots are asphalt, not 4 (tools/varso_lot.py)" % lots)

	# 7. Nothing down in the slot's box but the slot.
	var wkd: Array[PackedVector2Array] = []
	for t: Dictionary in cut.tracks:
		var pts: PackedVector2Array = t["p"]
		var inside := 0
		for q in pts:
			inside += int(RailCut.WKD_BOX.has_point(q))
		if inside > 0:
			wkd.append(pts)
	var stray := 0
	var bx := RailCut.WKD_BOX.position.x
	while bx < RailCut.WKD_BOX.end.x:
		var bz := RailCut.WKD_BOX.position.y
		while bz < RailCut.WKD_BOX.end.y:
			var q := Vector2(bx, bz)
			var by_mouth := false
			for m: Vector2 in Trains.MOUTHS:
				by_mouth = by_mouth or q.distance_to(m) < MOUTH_R
			if not by_mouth and not map._over_tunnel(bx, bz) and map.terrain_height(bx, bz) < STREET_MIN - 1.0:
				var near := INF
				for pts: PackedVector2Array in wkd:
					for k in pts.size() - 1:
						near = minf(near, q.distance_to(Geometry2D.get_closest_point_to_segment(q, pts[k], pts[k + 1])))
				if near > WIDE:
					stray += 1
					if stray <= 6:
						fails.append("(%.0f, %.0f) lies at %.1f m, %.1f m from the WKD's tracks: the slot's floor runs out into the street" % [bx, bz, map.terrain_height(bx, bz), near])
			bz += 1.0
		bx += 1.0

	# 9. No road drops into the slot.
	var drops := 0
	var driven := 0
	for r: Dictionary in data.get("roads", []) + data.get("paths", []):
		var flat: Array = r["p"]
		for i in range(0, flat.size() - 3, 2):
			var a := Vector2(flat[i], flat[i + 1])
			var b := Vector2(flat[i + 2], flat[i + 3])
			if not RailCut.WKD_BOX.intersects(Rect2(a, Vector2.ZERO).expand(b)):
				continue
			var n := maxi(1, ceili(a.distance_to(b) / 0.5))
			for k in n + 1:
				var q := a.lerp(b, float(k) / n)
				if not RailCut.WKD_BOX.has_point(q) or map._over_tunnel(q.x, q.y):
					continue
				driven += 1
				var y: float = map.drive_height(q.x, q.y, STREET_MIN + 2.0)
				if y < STREET_MIN - 1.0:
					drops += 1
					if drops <= 6:
						fails.append("%s at (%.1f, %.1f) drives at %.2f m: it drops into the slot (a bridge short of the rim?)" % [
								String(r.get("k", "road")), q.x, q.y, y])
	if driven < 100:
		fails.append("only %d road samples in the slot's box" % driven)

	# 10. The banks end at the mapped retaining walls (build 20 M2, Ochota): the grid's bank ran 8-11 m
	# wide, past OSM's wall and parapet along Aleje Jerozolimskie, so the pavement was draped down it
	# as a white jagged slope. Behind a mapped wall over the cutting the ground is level: within
	# WALL_LEVEL of the ground WALL_BACK m further back (the street side, the higher one).
	var walls_seen := 0
	var ochota_walls_seen := 0
	var walls_sloped := 0
	var walls_failed := 0
	for poly: PackedVector2Array in map._cut_walls():
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			if a.distance_to(b) < 0.5:
				continue
			var d := (b - a).normalized()
			var nm := Vector2(-d.y, d.x)
			var o := 1.0
			while o < a.distance_to(b) - 0.99:
				var q := a + d * o
				o += 2.0
				if not cut.has(q) or map._over_tunnel(q.x, q.y):
					continue
				var c: Vector3 = cut.at(q.x, q.y, map._grid_height(q.x, q.y))
				if c.y < 1.5 or c.y > 2.5:
					continue  # not on a bank (its shoulder past the rim is the grid's own fall)
				var hi := nm if map.terrain_height(q.x + nm.x * 8.0, q.y + nm.y * 8.0) > map.terrain_height(q.x - nm.x * 8.0, q.y - nm.y * 8.0) else -nm
				# A bank that tops out within WALL_NEAR + 0.5 m behind an unused wall: the wall stands on
				# its rim (a short bank by a siding's butt end west of Plac Zawiszy), not across it.
				var r2 := q + hi * (WALL_NEAR + 0.5)
				var c2: Vector3 = cut.at(r2.x, r2.y, map._grid_height(r2.x, r2.y))
				if cut.wall_band(q.x, q.y) == INF and (c2.y < 1.5 or c2.y > 2.5):
					continue
				# Where a wall is drawn on that side, measure from behind its top band (the ground
				# climbs to the rim under it), not from OSM's line.
				var near := WALL_NEAR
				var r0 := q + hi * near
				var band: float = cut.wall_band(r0.x, r0.y)
				if band < INF and band < 0.0:
					near += minf(-band, 4.0)
				var near_h: float = map.terrain_height(q.x + hi.x * near, q.y + hi.y * near)
				var back_h: float = map.terrain_height(q.x + hi.x * (near + WALL_BACK), q.y + hi.y * (near + WALL_BACK))
				var gated := WALL_BOX.has_point(q)
				walls_seen += 1
				if gated:
					ochota_walls_seen += 1
				if back_h - near_h > WALL_LEVEL:
					walls_sloped += 1
					if gated:
						walls_failed += 1
					if gated and walls_failed <= 6:
						fails.append("behind the mapped wall at (%.1f, %.1f) the ground lies %.1f m under the ground %.1f m further back: the bank runs on past the wall (rail_cut.gd `_wall_across`)" % [
								q.x, q.y, back_h - near_h, WALL_BACK])
	if ochota_walls_seen < MIN_OCHOTA_WALL_SAMPLES:
		fails.append("only %d mapped wall samples at Ochota (need at least %d)" % [ochota_walls_seen, MIN_OCHOTA_WALL_SAMPLES])

	# 6. Per-region bounds.
	if cut.boxes.size() != RailCut.BOXES.size():
		fails.append("the cut has %d region boxes, not %d (rail_cut.gd boxes)" % [cut.boxes.size(), RailCut.BOXES.size()])
	for q: Vector2 in [Vector2(-1850.0, 1000.0), Vector2(-1700.0, 900.0)]:
		if cut.has(q) or cut.touches(Rect2(q, Vector2.ONE)):
			fails.append("(%.0f, %.0f), between the WKD slot and the west cutting, counts as near the cut" % [q.x, q.y])

	print("check_rail_cut counts: WKD %d samples, %d down, %d walled, %d mouths; %d slot fences left out; west %.1f km; %d lots; %d road samples, %d drop; %d mapped wall samples, %d sloped (at Ochota %d samples, %d sloped)" % [
			samples, down, walled, mouths, dropped, west * RailCut.STEP / 1000.0, lots, driven, drops, walls_seen, walls_sloped, ochota_walls_seen, walls_failed])
	if fails.is_empty():
		print("check_rail_cut: OK")
		quit(0)
		return
	for f in fails:
		print("  FAIL " + f)
	print("check_rail_cut: %d problems" % fails.size())
	quit(1)
