extends SceneTree
## v0.8 landmarks, checked without looking: for every landmark, is it solid for the car
## (rays at bumper height from all round hit a wall near its outline), does the
## helicopter's roof grid hold its shape (tallest cell, the cells round the spire), does a
## tap from the camera find it, and where would a roof rescue on it land.
##   godot --headless --path game --script res://tools/check_landmarks.gd [-- --grid=OUT.png]
## --grid writes the landmarks' roof-grid cells (4 m, one colour per landmark, red = id)
## and their info (bounds) for tools/overlay_landmarks.py, which lays them over the
## orthophoto.

## Sites that are only ground-level dressing (no part over about 2 m): the heli test expects it to
## fly over them, not to be stopped. bulwary_basen (K7, 2026-11-02): the splash pool, its 0.3 m
## rim and fish on 0.55 m plinths, under 2 m in all.
## bazar (2026-11-02): Bazar Różyckiego's stalls and kiosks stand 2.5-3.4 m, under the 6 m floor the heli flies at.
## mirow_stalls (2026-12-24): the tarps by Hala Gwardii and the park stand 2.5-2.9 m.
## plac_centralny (2026-11-05): the flat striped field stands under the heli's 6 m floor. Its lamps left the list on
## 2026-11-15: the candelabras are 7.3 m granite columns and stop a low heli like any monument.
## monkey_love (2026-11-07): the garden cabins stand under 4 m.
## port_wtw (2026-11-07): Port Czerniakowski's boathouse stands 3.6-5 m to the eaves. port_halls and
## port_basin left the list in the 3D Tiles refit (2026-12-03, #1295): the halls now hold the 7.4 m
## two-storey workshop and the basin solid houseboats (collision rings like the river's houseboats),
## so both stop a 6 m heli like any building.
## Towarowa 22 is a quarter: its box's middle is the printing hall's open frame and the 28 m tanks
## block, under the heli's 45 m; its towers stand at the box's west edge and stop it there.
## Strzelnica Legia (2026-12-04): the tallest roof-grid cell is 4.6 m above ground, below the 6 m flight floor.
## Katakumby: the shallow gallery ridge is below the 6 m flight floor.
## bulwar_plac (2026-12-23): the fountain, the beach, the sails and the wooden pavilion are 4.1 m at most, under the 6 m floor.
const FLY_OVER := ["monkey_love", "port_wtw", "pp_basin", "bulwary_basen", "bulwar_plac", "bulwar_stone_a", "bulwar_stone_b", "bulwar_solec", "bulwar_kopernik", "statki_powisle", "bazar", "mirow_stalls", "noho", "stacja_muzeum", "nocny", "kolejowa", "plac_centralny", "sunken", "underpass", "tarasy_plaza", "schodki_wisla", "bulwar_syrenka", "bulwar_syrenka_bary", "plyta_desantu", "barka_wirek", "strzelnica_legia", "katakumby", "punkt_widokowy"]  # plyta_desantu: three low beach huts 200 m apart; barka_wirek: an open timber platform whose middle is deck chairs and pallets (2026-11-19); punkt_widokowy: an open stepped plaza, its walls are the steps and a 1.4 m landing (2026-12-11)
## Monuments lower than the heli's 6 m floor (the monuments pass, part 2): it flies at this height
## instead, so their bronze and stone have to stop it.
const LOW_MONUMENTS := {"maly_powstaniec": 1.5, "starzynski": 2.5, "umschlagplatz": 2.5, "pomnik_wschod": 3.0, "obeliski": 6.0}

## Row 213: approach each sculpture below its top from nearby open ground. A long approach
## can stop at a surrounding building before it tests the sculpture.
const SCULPTURE_APPROACH := {
	"pomnik_reagana": 1.5,
	"pomnik_dmowskiego": 2.5,
	"pomnik_roweckiego": 3.0,
	"pomnik_paderewskiego": 1.5,
	"pomnik_korfantego": 2.0,
	"pomnik_daszynskiego": 2.0,
	"pomnik_kosciuszki": 6.0,
	"pomnik_solidarnosci": 1.0,
	"memorial_wolnego_slowa": 1.5,
}

## Row 221: aim, start and altitude for the courtyard and street approaches.
## A long approach or the tallest grid cell can test a neighbouring roof.
const PRAGA_APPROACH := {
	"gis": [Vector2(784.0, -2110.0), Vector2(775.0, -2118.0), 13.0],
	"poczta_praga": [Vector2(733.8, -2228.0), Vector2(756.0, -2240.0), 8.0],
	"burke": [Vector2(2127.3, -2520.3), Vector2(2117.0, -2521.5), 4.5],
}

## Rows 230–237: take off from the street or yard and aim just inside the model's roof.
## Nearby roofs can intercept the longer approach. A taller neighbour shares cells at Prosta.
const MODEL_APPROACH := {
	# Approach over Elektoralna, with both courts behind the target.
	"urzad_miar": [Vector2(-1563.7, -833.9), Vector2(-1552.7, -814.8), 11.5],
	"branicki_ns": [Vector2(-218.0, 176.0), Vector2(-208.3, 202.8), 8.0],
	# The relocated hall and No. 6 both face a clear approach from Aleje.
	"sowa": [Vector2(-62.6, 155.8), Vector2(-59.0, 174.0), 4.5],
	"jerozolimskie6": [Vector2(-35.8, 140.2), Vector2(-27.5, 162.0), 10.5],
	"m1": [Vector2(536.0, -2756.0), Vector2(554.0, -2769.0), 14.0],
	"m2": [Vector2(-2460.0, 1171.0), Vector2(-2476.0, 1163.0), 11.0],
	"m3": [Vector2(-3078.0, -228.0), Vector2(-3084.0, -247.0), 15.0],
	"m4": [Vector2(-2535.0, 1327.0), Vector2(-2553.0, 1317.0), 11.0],
	"m5": [Vector2(-447.0, 515.0), Vector2(-464.0, 520.0), 12.0],
	"m6": [Vector2(-1310.0, 1132.0), Vector2(-1328.0, 1138.0), 14.0],
	"m8": [Vector2(-854.0, -230.0), Vector2(-848.0, -211.0), 12.0],
	"m9": [Vector2(-2843.0, 508.0), Vector2(-2847.0, 490.0), 13.0],
	"m10": [Vector2(-2323.0, -2070.0), Vector2(-2313.0, -2058.0), 9.0],
	"m11": [Vector2(559, -1875), Vector2(559, -1897), 15.0],
	"m12": [Vector2(-2558, -1989), Vector2(-2576, -1989), 6.0],
	"m13": [Vector2(275, -618), Vector2(253, -618), 10.0],
	"m14": [Vector2(-2903, -523), Vector2(-2903, -501), 14.0],
	"m15": [Vector2(-1351, 1463), Vector2(-1329, 1463), 8.0],
	"m16": [Vector2(595, -2610), Vector2(617, -2610), 6.0],
	"m17": [Vector2(-2373, 1422), Vector2(-2395, 1422), 8.0],
	"m18": [Vector2(-1599, -2689), Vector2(-1577, -2689), 6.0],
	"m19": [Vector2(1511, -2426), Vector2(1495, -2442), 11.0],
	"m20": [Vector2(-472, 640), Vector2(-494, 640), 10.0],
	"m21": [Vector2(-2923, -23), Vector2(-2902, -23), 4.5],
	"m22": [Vector2(-95, -1257), Vector2(-77, -1271), 8.0],
	"m23": [Vector2(447, -165), Vector2(468, -153), 8.0],
	"m24": [Vector2(-557, 635), Vector2(-562, 618), 10.0],
	"m25": [Vector2(1309, -1788), Vector2(1320, -1774), 10.0],
	"m26": [Vector2(-2761, -1916), Vector2(-2751, -1898), 5.0],
	"m28": [Vector2(-3107, -1545), Vector2(-3085, -1540), 8.0],
	"m29": [Vector2(-909, -259), Vector2(-891, -266), 9.0],
	"m30": [Vector2(-285, 1030), Vector2(-268, 1035), 11.0],
	"m31": [Vector2(-2061, -1933), Vector2(-2059, -1951), 10.0],
	"m32": [Vector2(-2273, -36), Vector2(-2256, -42), 10.0],
	"m33": [Vector2(-380, 531), Vector2(-391, 550), 8.0],
	"m34": [Vector2(-2986, 162), Vector2(-2968, 162), 12.0],
	"m35": [Vector2(1795, -1461), Vector2(1795, -1479), 8.0],
	"nar_wybrzeze": [Vector2(1491, -134), Vector2(1491, -152), 3.0],
	"m37": [Vector2(2037, -1511), Vector2(2037, -1493), 9.0],
	"m38": [Vector2(-2137, 308), Vector2(-2142, 291), 12.0],
	"m39": [Vector2(-2213, 331), Vector2(-2217, 313), 9.0],
	"gdanska_huts": [Vector2(-1976.3, -2727.8), Vector2(-1976.0, -2710.0), 2.0],  # 4.6 m brick huts: from further off the station yard stops the heli first
	"m40": [Vector2(-1082, 1560), Vector2(-1082, 1542), 7.0],
}

var map: Node3D
var _frames := 0


func _initialize() -> void:
	# Loop 3c: the streamed city, every sector built from its file (the runtime path).
	map = load("res://scripts/sector_streamer.gd").open_whole(root, "--prebuilt" in OS.get_cmdline_user_args())


func _physics_process(_delta: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	# Exit 1 on a failure, so tools/verify.sh and CI see it without reading the line.
	quit(0 if _check() == 0 else 1)
	return true


func _check() -> int:
	var space: PhysicsDirectSpaceState3D = map.get_world_3d().direct_space_state
	var rescue: RefCounted = load("res://scripts/rescue_places.gd").new()
	rescue.map = map
	var data: Dictionary = map.data
	var failures := 0
	for k in map.landmark_info.size():
		var info: Dictionary = map.landmark_info[k]
		if info["pl"] == "":
			continue  # a skin with no card (Królewska's block) is off the picking grid on purpose
		var c: Vector2 = info["centre"]
		# The tallest roof-grid cell near the centre, and what a tap straight down finds.
		var tallest := -INF
		var at := c
		var box: Rect2 = info["box"]
		for dz in range(0, int(box.size.y) + 1, 4):
			for dx in range(0, int(box.size.x) + 1, 4):
				var x := box.position.x + dx
				var z := box.position.y + dz
				if map.landmark_at(x, z) == k and map.roof_height(x, z) > tallest:
					tallest = map.roof_height(x, z)
					at = Vector2(x, z)
		c = at  # a site of several pieces (the bridge's towers): test at its tallest one
		var ground: float = map.terrain_height(c.x, c.y)
		# A tap from the game's camera angle (30° down) aimed just under the cell's top.
		var aim := Vector3(at.x, tallest - 1.0, at.y)
		var tap: int = map.pick_landmark(aim + Vector3(0.0, 500.0, 866.0), Vector3(0.0, -0.5, -0.866))
		# Hidden from the camera by a building in front (the PZU Tower behind Q22) or a
		# neighbour's roof in the cell next to it (BUW's east edge): a tap from straight above.
		var above := ""
		if tap != k:
			var hid := tap
			tap = map.pick_landmark(Vector3(at.x, tallest + 500.0, at.y), Vector3.DOWN)
			if tap == k:
				above = " (from above: %s in front)" % (map.landmark_info[hid]["name"] if hid >= 0 else "a neighbour's roof")
		# A car driving in from 12 directions (2 m steps at bumper height over the ground,
		# from 220 m out to the centre, or from past the site's far corner when it is bigger,
		# such as Arkadia's 300 m block): does a wall stop it before the middle?
		var reach := 220.0
		for corner in [box.position, box.end, Vector2(box.position.x, box.end.y), Vector2(box.end.x, box.position.y)]:
			reach = maxf(reach, c.distance_to(corner) + 10.0)
		# 2026-12-05 (#1376, the natural banks lost their wall): the steps over the water are skipped
		# (a car there sinks and is towed); a ray that crossed the water and that nothing then stops
		# on the land is left out, with its share of the 12 (`wet`). Before, the bank's invisible wall
		# "stopped" it.
		# The barges and the footbridge stand in the river: their own allowances below count the water.
		var afloat: bool = str(info["key"]).begins_with("barka_") or info["key"] in ["dworzec_wodny", "kladka", "barki_solec"]
		var hits := 0
		var wet := 0
		for d in 12:
			var dir := Vector2.from_angle(TAU * d / 12.0)
			var r := reach
			var crossed := false
			var hit := false
			while r > 4.0:
				var p0 := c + dir * r
				var p1 := c + dir * (r - 2.0)
				r -= 2.0
				var g1: float = map.terrain_height(p1.x, p1.y)
				if not afloat and map.in_water(p1.x, p1.y, g1) and map.drive_height(p1.x, p1.y, 0.0) < g1 + 0.5:
					crossed = true
					continue
				var q := PhysicsRayQueryParameters3D.create(Vector3(p0.x, map.drive_height(p0.x, p0.y, 0.0) + 0.8, p0.y),
						Vector3(p1.x, map.drive_height(p1.x, p1.y, 0.0) + 0.8, p1.y))
				if not space.intersect_ray(q).is_empty():
					hit = true
					break
			if hit:
				hits += 1
			elif crossed:
				wet += 1
		print("%-22s tallest cell %5.1f m above ground at %s · tap finds %s · car rays stopped %d/%d%s" % [
				info["name"], tallest - ground, at.round(), ("it" + above) if tap == k else "id %d" % tap, hits, 12 - wet,
				(" (%d over the water, left out)" % wet) if wet > 0 else ""])
		# A moored barge (barka_*, and the floating Dworzec Wodny) lies in the river: only the rays from the bank side meet a car's
		# way, the others start over the water (2026-11-02, the first CI map run: 7-8 of 12).
		# The Powiśle gate towers (powisle_towers) flank the Aleje: rays from along the road pass between them.
		var need := 8 if info["key"] == "powisle_towers" else 10
		if str(info["key"]).begins_with("barka_") or info["key"] in ["dworzec_wodny", "barki_solec"]:
			need = 5  # Dworzec Wodny floats at the boulevard's edge like the barges
		if info["key"] == "kladka":
			need = 6  # the footbridge (2026-11-20): rays over the river pass under its deck between the supports
		if tap != k or hits < maxi(need - wet, 1):
			failures += 1
	# Roof rescues that the landmarks' outlines now give (the rescue line's own search, rescue_places.gd).
	for l in data.get("landmarks", []):
		if l["name"] in ["Pałac Kultury i Nauki", "Rotunda PKO", "Varso Tower", "Złote Tarasy"]:
			var poly := PackedVector2Array()
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				poly.append(Vector2(flat[i], flat[i + 1]))
			var spot: Vector3 = rescue.flat_roof(poly)
			if spot == Vector3.INF:
				print("roof rescue on %s: none (no flat roof 20 m up)" % l["name"])
			else:
				print("roof rescue on %s: %s, %d m up, landmark cell %d" % [l["name"], spot.round(),
						roundi(spot.y - map.ground_height(spot.x, spot.z)), map.landmark_at(spot.x, spot.z)])
	# The Palace's spire: the cells round it stand to its top, so the helicopter can't
	# fly through its base; the helicopter's own test (top_height over its radius).
	for l in map.landmark_info:
		if l["key"] == "palace":
			var best := -INF
			var spire := Vector2.ZERO
			var c: Vector2 = l["centre"]
			for dz in range(-80, 81, 2):
				for dx in range(-80, 81, 2):
					var h: float = map.roof_height(c.x + dx, c.y + dz)
					if h > best:
						best = h
						spire = Vector2(c.x + dx, c.y + dz)
			var g: float = map.terrain_height(spire.x, spire.y)
			print("Palace spire cell %s: top %.1f m above ground; heli top_height there at r=3: %.1f m; 12 m off: %.1f m" % [
					spire.round(), best - g, map.top_height(spire.x, spire.y, 3.0) - g, map.top_height(spire.x + 12.0, spire.y, 3.0) - g])
	failures += _fly_checks()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--grid="):
			var img := Image.create(map._roof_nx, map._roof_nz, false, Image.FORMAT_RGBA8)
			for j in map._roof_nz:
				for i in map._roof_nx:
					var id: int = map._pick.decode_u16((j * map._roof_nx + i) * 2)  # 16-bit ids, two bytes a cell
					if id > 0:
						img.set_pixel(i, j, Color8(id * 30, 255, 0, 255))
			img.save_png(arg.trim_prefix("--grid="))
			var meta := FileAccess.open(arg.trim_prefix("--grid=").get_basename() + ".json", FileAccess.WRITE)
			var names: Array = []
			for l in map.landmark_info:
				names.append([l["key"], l["name"], l["centre"].x, l["centre"].y])
			meta.store_string(JSON.stringify({"x0": map._roof_x0, "z0": map._roof_z0, "cell": map.ROOF_CELL, "landmarks": names}))
			print("grid written to ", arg.trim_prefix("--grid="))
	print("landmark check: %s" % ("OK" if failures == 0 else "%d FAILED" % failures))
	return failures


## The approach speed (m/s): 0.8 of the old 35 m/s top. Build 20 made the top 50 m/s; at 40 m/s a 6 m
## heli stepped up over Wisełka's and the port halls' low edges instead of meeting them. This flight
## proves the roof grid is solid, so it keeps its speed whatever the top is.
const APPROACH_SPEED := 28.0
## The helicopter (heli.gd, stepped by hand at 60 Hz) flies at 45 m straight at each
## landmark from 220 m out: it must be stopped before any cell whose top is over its
## skids; then it lands on open ground beside the landmark and must touch down there.
func _fly_checks() -> int:
	var Heli = load("res://scripts/heli.gd")
	var failures := 0
	for k in map.landmark_info.size():
		var info: Dictionary = map.landmark_info[k]
		var box: Rect2 = info["box"]
		var c: Vector2 = box.get_center()
		if info["key"] == "poniatowski":
			c = Vector2(935.0, -128.0)  # the west pair
		elif info["key"] == "swieto":
			c = Vector2(755.0, -910.9)  # the pylon at 45 m (the site is a long strip: its middle is open air)
		elif info["key"] == "palac_pod_blacha":
			c = Vector2(-528.0, -1468.0)  # the copper-roofed pavilion, east of the open court
		elif info["key"] == "arkady":
			c = Vector2(-560.0, -1606.0)  # the arcades' middle (the box holds the gardens: its middle is a lawn)
		elif info["key"] == "babka":
			c = Vector2(-2718.0, -2258.0)  # the tower (the box holds its office block's courtyard: its middle is open air)
		elif info["key"] == "spire":
			c = Vector2(-2721.0, 202.0)  # the tower (the box covers Plac Europejski north to the round garden)
		elif info["key"] == "koneser_works":
			c = Vector2(1494.0, -2385.0)  # the tall Rektyfikacja hall east of the open square
		elif info["key"] == "mpwik":
			c = Vector2(-1952.0, 951.0)  # the east wing on Starynkiewicza Square
		elif info["key"] == "dom_dziennikarza":
			c = Vector2(-42.0, -6.0)  # the main roof south of Foksal
		elif info["key"] == "allegro":
			c = Vector2(2154.0, -1369.0)  # the north apartment bar, across the open centre of the U
		elif info["key"] == "katakumby":
			c = Vector2(-3074.0, -2029.5)  # the gallery roof on the playable east end
		if str(info["key"]).begins_with("bulwary_"):
			continue  # the boulevards' 3.6 m pavilions, 2.6 m containers and 25 cm decks: the heli hovers over them
		if info.get("gone", false):
			continue  # a barge OSM still maps that is gone (river.gd BARGE_GONE): nothing built to stop the heli
		if str(info["key"]).begins_with("mw_"):
			continue  # the metro stations' wells (2026-11-26): holes in the pavement under 2.6 m canopies, the heli hovers over them; their neighbours' towers are their own sites' checks
		var heli: Node3D = Heli.new()
		heli.ground_height = map.ground_height
		heli.top_height = map.top_height
		heli.bounds = map.bounds
		heli.auto_lift = false  # this flight proves the roof grid is solid; the lift (ADR-0026) would fly over it
		root.add_child(heli)
		# Fly at half the landmark's height (45 m at most), so it has to stop at its walls.
		var top := 0.0
		var top_at := c
		for dz in range(0, int(box.size.y) + 1, 4):
			for dx in range(0, int(box.size.x) + 1, 4):
				var x := box.position.x + dx
				var z := box.position.y + dz
				if map.landmark_at(x, z) == k:
					var h: float = map.roof_height(x, z) - map.terrain_height(x, z)
					if h > top:
						top = h
						top_at = Vector2(x, z)
		if info["key"] in ["elektrownia", "stadion_pkp", "ostrogski", "mpw", "equator2", "bulwary_pawilony", "bulwary_bary", "umschlagplatz", "pomnik_wschod", "obeliski"]:
			c = top_at  # open yards, platforms, rows along the river (Ostrogski's courtyard between its two blocks), Umschlagplatz's open enclosure, the Eastern memorial's long low track, the two obelisks 350 m apart: the box's middle is air, aim at the tallest cell
		if info["key"] in ["urzad_marszalkowski", "arte_praga", "medyczna", "stawki_triangle"]:
			c = top_at  # Aim at the building itself where the box includes a court or other roofs.
		if info["key"] in ["port_halls", "szarytki_zaulek"]:
			c = top_at  # the box's middle is open yard: the heli passed only by sliding 26 m past it into a wall; with the firmer brakes (ADR-0026) it hovers in the yard, so aim at the building
		var alt := clampf(top * 0.5, 6.0, 45.0)
		if info["key"] == "arkady":
			alt = 5.0  # the arcade wall stands 7.5 m over the Lower Garden; the castle's roofs in the box are higher
		elif info["key"] == "zamek":
			alt = 22.0  # the Clock Tower's thin helm (56 m) would lift the heli over the 25 m roofs into the yard
		elif info["key"] == "arkadia":
			alt = 12.0  # the sign tower's 49 m crown would lift the heli over the 21 m deck it aims at
		elif info["key"] == "sienkiewicza4":
			alt = 10.0  # the tenement stands 20.8-24.1 m; a taller block in its box would lift the heli over it
		elif info["key"] == "tr":
			alt = 6.0  # a building site: the cranes are thin, the theatre's closed floors stand 9 m
		elif info["key"] == "sw_anna":
			alt = 8.0  # the bell tower's trim (38 m) stands in the box but away from the nave the heli aims at
		elif str(info["key"]).begins_with("church_"):
			alt = 6.0  # the kit's towers (25-34 m) stand at the front, away from the nave the heli aims at (eave 7.5 m and up)
		elif str(info["key"]).begins_with("barka_"):
			alt = 4.0  # the decks stand 6.6-6.7 m: at the 6 m floor the heli skims over the rail
		elif info["key"] == "dtc":
			alt = 10.0  # the 17.5 m stores share roof cells with the Eastern Wall's 70 m slabs behind them
		elif info["key"] == "syrenka_powisle" or info["key"] == "dworzec_wodny":
			alt = 3.0  # the statue stands 5.1 m, the water station's roof 4 m: a 6 m heli flies over them
		elif info["key"] == "schodki_wisla":
			alt = 12.0  # ground-level steps; the way in from the river passes the 7.2 m bar barges moored before them
		elif info["key"] == "bulwar_stone_b":
			alt = 12.0  # low steps and quays; the way in over the river meets the footbridge beside them at 6 m
		elif info["key"] == "defilad_ramp":
			alt = 12.0  # ground-level walls: the heli is stopped by the Palace forecourt's blocks on its way in, not by the ramp
		elif info["key"] == "underpass":
			alt = 35.0  # ground-level stairs; the way in from the east crosses Jerozolimskie's 25 m tenements
		elif info["key"] == "bella_italia":
			alt = 3.0  # the restaurant pavilion stands 4.3 m; since its site took in the flat sand deck (2026-12-11) the box's middle is open deck, and at 6 m the heli flew over the roof to it
		elif info["key"] == "wszystkich":
			alt = 14.0  # the towers' crosses (56 m) would lift the heli over the 26 m ridges it aims at (eave 16-17 m)
		elif info["key"] == "biskupow_krakowskich":
			alt = 16.0  # the 14 m offices east of the crossing stop a 10 m heli 115 m out; at 16 m it clears them and meets the palace's 14-20 m copper roof
		elif info["key"] == "jablonowskich":
			alt = 12.0  # the clock tower (47 m) would lift the heli over the 14 m cornice and 21.5 m mansards it aims at
		elif info["key"] == "tarasy":
			alt = 15.0  # the wave stands 30 m; the towers in its box (110 m) would lift the heli over it
		elif info["key"] == "radisson_coll":
			alt = 20.0  # the hotel stands 31.5-40 m; its west link meets PZU Tower, whose 92 m cell at the seam would lift the heli over it
		elif info["key"] == "cyfryzacja":
			alt = 12.0  # the ministry stands 16.65 m; its west end is a few metres from Centrum Królewska, whose 54 m cell would lift the heli over it
		elif info["key"] == "towarowa25":
			alt = 5.0  # the low block stands 8.7 m; the 36 m office behind it shares its box and would lift the heli over it
		elif info["key"] == "wschodnia_podm":
			alt = 4.0  # the suburban hall stands 4.3-4.8 m to its eaves (folds 7.1 m); the 14 m Koleje Mazowieckie office in its box lifts the default over it
		elif info["key"] == "port_halls":
			alt = 2.5  # the six halls stand 3.4-7.4 m: the 6 m floor flies over most of them (before ADR-0026 the slow brakes slid it into the 7.4 m workshop)
		elif info["key"] == "zoo_akwarium":
			alt = 4.5  # The aquarium's 6.3 m roof is within STEP of the default 6 m approach.
		elif info["key"] == "carwash_slominskiego":
			alt = 2.0  # a one-storey shed (5.5 m to the top): the 6 m floor flies over it
		elif LOW_MONUMENTS.has(info["key"]):
			alt = LOW_MONUMENTS[info["key"]]
		var dir := Vector2(1, 0.35).normalized()
		var start := c + dir * maxf(box.size.length() * 0.5 + 60.0, 160.0)
		match info["key"]:
			"koneser_works":
				dir = Vector2.LEFT  # Approach the hall from the square.
				start = c + dir * 26.0
			"mpwik":
				dir = Vector2.RIGHT
				start = c + dir * 26.0
			"dom_dziennikarza", "allegro", "katakumby":
				dir = Vector2.UP  # Fly in from open ground inside the city edge.
				start = c + dir * 22.0
			"bulwar_solec", "barki_solec":
				# Approach from open water between the bridges. Fly over the steps and
				# test the tug at wheelhouse height (the boats' box centre is in the water).
				dir = Vector2(0.829, -0.5592)
				alt = 12.0
				if info["key"] == "barki_solec":
					c = Vector2(917.98, -294.04)
					alt = 3.0
				start = c + dir * 75.0
			"bulwar_syrenka":
				start = c + dir * 150.0  # Over the open river: 274 m out is the railway bridge's deck.
			"urzad_marszalkowski":
				dir = Vector2.DOWN  # Approach from inside the map, south of the Brechta wing.
				start = c + dir * 36.0
		var row_approach: Array = MODEL_APPROACH.get(info["key"], [])
		var approach: Array = PRAGA_APPROACH.get(info["key"], row_approach)
		if not approach.is_empty():
			c = approach[0]
			start = approach[1]
			alt = approach[2]
			dir = (start - c).normalized()
		var sculpture := SCULPTURE_APPROACH.has(info["key"])
		if sculpture:
			c = top_at
			alt = SCULPTURE_APPROACH[info["key"]]
			dir = _sculpture_direction(c, alt, heli)
			start = c + dir * 18.0
		heli.place(Vector3(start.x, map.ground_height(start.x, start.y) + alt, start.y), 0.0, alt)
		var inside := false
		var blocked := false
		for f in 900:
			var p: Vector3 = heli.global_position
			var to := Vector2(c.x - p.x, c.y - p.z)
			heli.input_dir = Vector3(to.x, 0, to.y).normalized() * minf(0.8, APPROACH_SPEED / float(heli.MAX_SPEED))
			heli._physics_process(1.0 / 60.0)
			blocked = blocked or heli.blocked
			var q: Vector3 = heli.global_position
			if map.roof_height(q.x, q.z) > q.y + 1.0:
				inside = true
		var stop: Vector3 = heli.global_position
		# Then down onto open ground: back off along the way it came until the ground is clear.
		var spot := Vector2(stop.x, stop.z)
		var g0: float = map.ground_height(spot.x, spot.y)
		while map.top_height(spot.x, spot.y, 3.0) > map.ground_height(spot.x, spot.y) + 0.5 and spot.distance_to(c) < 400.0:
			spot += dir * 4.0
		heli.place(Vector3(spot.x, map.ground_height(spot.x, spot.y) + 30.0, spot.y), 0.0, 30.0)
		heli.landing = true
		var landed := false
		for f in 900:
			heli._physics_process(1.0 / 60.0)
			if not heli.landing:
				landed = true  # heli.gd clears `landing` as it touches down
				break
		var ground: float = map.ground_height(spot.x, spot.y)
		# A site that is all ground-level dressing (FLY_OVER) has no wall to stop the heli: it must
		# fly over it (never inside) and land beside it, like any other.
		var over: bool = info["key"] in FLY_OVER
		var ok := (blocked != over) and not inside and landed and absf(heli.global_position.y - ground) < 0.6
		var stopped_at := Vector2(stop.x, stop.z).distance_to(c)
		if sculpture:
			ok = ok and top > alt + heli.STEP and stopped_at <= 10.0
		if not approach.is_empty():
			ok = ok and stopped_at < start.distance_to(c) - 1.0
		if not row_approach.is_empty():
			# Require a clear spawn and a stop close to, and below, this card's roof.
			ok = (ok and stopped_at <= 15.0 and map.landmark_at(c.x, c.y) == k
					and stop.y + heli.STEP < map.roof_height(c.x, c.y)
					and map.top_height(start.x, start.y, heli.RADIUS) <= map.ground_height(start.x, start.y) + alt)
		if not ok:
			print("  blocked %s, went inside %s, landed %s, skids %.2f m over the ground" % [blocked, inside, landed, heli.global_position.y - ground])
		print("%-22s heli at %d m: %s, stopped %d m from the middle, %d m up; landed beside it %d m from the middle: %s" % [
				info["name"], roundi(alt), ("blocked" if blocked else "NOT blocked") + (" (flown over by design)" if over else ""), roundi(stopped_at),
				roundi(stop.y - g0), roundi(spot.distance_to(c)), "yes" if landed else "NO"])
		if not ok:
			failures += 1
		heli.free()
	return failures


func _sculpture_direction(at: Vector2, alt: float, heli: Node3D) -> Vector2:
	var bounds: Rect2 = map.bounds.grow(-heli.PAD)
	for i in 8:
		var dir := Vector2.from_angle(i * TAU / 8.0)
		if not bounds.has_point(at + dir * 18.0):
			continue
		var clear := true
		for distance in range(11, 19):
			var p := at + dir * distance
			if map.top_height(p.x, p.y, heli.RADIUS) > map.ground_height(p.x, p.y) + alt:
				clear = false
				break
		if clear:
			return dir
	return Vector2.RIGHT
