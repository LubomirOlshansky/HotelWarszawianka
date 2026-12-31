extends SceneTree
## The city objects plan, step 4 (docs/design/drivable-city-build.md item 5; docs/design/
## drivable-city.md rule R2, "solid looks solid"): every collider face of the city held against
## what is drawn there. The runtime builder (map_builder.gd build_sector) keeps each `_solid` call
## with its site's hint (`note_solids`: [class, faces, drawn]), and the check builds a second,
## check-only physics body of the sector's drawing: every mesh's triangles (the tiles round the
## sector too, `note_reach`, so a drawing over the border is whole) and every MultiMesh
## instance's box, on a layer of its own. Then, over the faces whose centre lies in the sector
## (each face in one sector, as the colliders are cut):
##   K  every class is one solidity.gd knows;
##   L  a hard class (answer H) whose site says its drawing is under R2_LOW m (`h`): PT-47's kind,
##      a 0.2 m kerb that kept a 1.9 m wall's collider;
##   B  the plan test: along each collider's foot every STEP m, something drawn at least R2_LOW m
##      over the surface (and under the car's roof, BAND) within R2_OUT m in plan; a stretch
##      with nothing is "bare" (the collider stands more than R2_OUT m outside its drawing, or
##      on nothing). A collider with more than BARE_MAX m of it fails. Sites that stand on their
##      drawing's own outline (`same`: buildings, LoD2, barriers, platforms) are taken at their
##      word unless --all (which tests them too: the hints' proof);
##   N  invisible on purpose (`none`) only for a reason this check knows: the pocket walls, the
##      PT-40 lead-ins, the PT-18 rail joins; everything else invisible fails B. A `soft` note
##      (step 7: a fence or hedge that breaks, soft_things.gd) has no collider at all: it is
##      counted apart (the "soft" line) and kept out of the class rows and the reach body;
##   P  the pocket-wall audit (map_builder.gd _bridge_pockets): both ends within POCKET_END m of
##      a drawn face or a block's wall ("at"; up to POCKET_NEAR, "<1m", leaves a gap no car enters
##      and passes too), and the gap a slit under POCKET_SLIT m, a notch, or a fairing before a step;
##      the PT-17 bays (up to 30 m wide, 2.5 m deep) on the allow-list by rule. A pocket with an
##      end on open ground is the bug the census asked about;
##   T  the other way round (2026-12-22, the systems audit's step 2): from the sector's streets a car
##      drives everywhere the colliders let it (drive_through.gd), and where its middle can stand
##      inside something drawn at bumper height (0.4 to 1.2 m over the surface) for 3 m or more, the
##      player drives through a wall. The place scripts' dressing (places.gd) is in it, on both sides.
##      No finding by rule: small furniture and trees (ghosts by decision), stair flights (the car
##      rides steps), soft fences, hedges and low walls (they break). Not seen: a drawing less than
##      half a car (0.9 m) in front of its collider, and what only a tunnel's service way reaches.
##      The places known when it was written are in drive_through_known.tsv, each a box and a reason
##      ("todo": nobody has closed it yet). A hole outside them, or one that has grown, fails; a line
##      whose hole is closed is named in the output, to be deleted with the fix. Never add a "todo" line to pass: give the
##      thing its collider, or write the decision that lets the car through.
## ALLOW holds the allowed findings, each with its reason, by rule (a decision), never by place;
## the overhangs (O) are counted only.
##
## Prints the counts per class and kind and `check_colliders: OK (...)` (exit 0), or the findings
## and exit 1. Default: the SECTORS (check_solids.gd's six and eight more), about 1.5 min; --all
## every sector and the `same` sites too (~11 min in the cloud). --through: kind T alone on every sector;
## --part=K/N the Kth of N shares of them (verify.sh's through-1 to through-4).
##   godot --headless --path game --script res://tools/check_colliders.gd [-- --all --through --part=K/N --sectors=i,j;i,j
##       --verbose --review=DIR --prebuilt --hotel-porch-only]
## The Hotel Warszawa sweep includes its saved sector when available. --prebuilt requires saved
## sectors for all the local landmark sweeps. --hotel-porch-only runs the visual probes alone.
## --review=DIR writes pockets.tsv (every pocket wall: sector, x, z, kind, length, ends' gaps,
## verdict), findings.tsv (every finding, allowed or not) and through.tsv (kind T's in the known list's
## columns) there.

const MapBuilder := preload("res://scripts/map_builder.gd")
const LandmarksShared := preload("res://scripts/landmarks/shared.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Railway := preload("res://scripts/landmarks/railway.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const Praga2 := preload("res://scripts/landmarks/praga2.gd")
const Muranow := preload("res://scripts/landmarks/muranow.gd")
const Florianska := preload("res://scripts/landmarks/florianska.gd")
const FlorianSquare := preload("res://scripts/florian_square.gd")
const BarrierRules := preload("res://scripts/barrier_rules.gd")
const Solidity := preload("res://scripts/solidity.gd")
const Places := preload("res://scripts/places.gd")
const DriveThrough := preload("res://tools/drive_through.gd")
const Powstancow := preload("res://scripts/landmarks/powstancow.gd")

## check_solids.gd's six (the stadium's grounds, Marszałkowska and the spawn, Poniatowski's
## viaduct and the river) and four more: the Old Town (-2,-3), Powiśle and Tamka (0,-1),
## Centralna's cutting and the tram stops on Aleje (-3,0), Praga by Most Śląsko-Dąbrowski (0,-2).
## The extra sectors cover the local landmark sweeps.
## Stair flights that a site draws over the bank itself, not the map's `steps` (kind T: a car rides steps):
## [one end, the other end, half the width].
const SITE_FLIGHTS := [
	[Vector2(2.1, -1255.4), Vector2(72.2, -1196.7), 7.4],  # bulwar_plac.gd BP_STEPS
]
const WKD_OCHOTA_SECTOR := Vector2i(-5, 1)
const RESORT_SECTOR := Vector2i(-3, -3)
const VARSO_SECTOR := Vector2i(-4, 1)
const PATTON_SECTOR := Vector2i(0, -3)
const ANNEX_SECTOR := Vector2i(0, -1)  # the Powiśle club's glazed annex (railway.gd)
const RINK_SECTOR := Vector2i(-2, -4)  # the Rynek's ice rink (old_town_xmas.gd)
const TARGOWA_SECTOR := Vector2i(1, -5)  # Targowa 74's portico gates (praga2.gd), R20-M1
const MURANOW_SECTOR := Vector2i(-4, -3)  # Kino Muranów's granite stairs (muranow.gd), R20-M2
const GIELDA_SECTOR := Vector2i(-3, -2)  # the Giełda rotunda (old_town.gd BANK_ROT), R17-M1
const FLORIAN_SECTOR := Vector2i(0, -4)  # Plac Weteranów's slab on columns and the Skorupka statue (florianska.gd)
## The Kruczkowskiego gate towers by Poniatowski's viaduct (river.gd kruczk_towers): the street
## doors at the south-east tower's foot are drawn on whole stone (Street View: no passage
## through it), so the collider is whole where the footway meets the base.
const WIDOK_SECTOR := Vector2i(-2, 0)  # Widok under Krucza 51 (aleje_mid.gd)
const LESZCZYNSKA_SECTOR := Vector2i(0, -2)  # Leszczyńska's north lane (leszczynska.gd)
const HOTEL_SECTOR := Vector2i(-2, -1)  # Hotel Warszawa's porch (powstancow.gd)
const KRT_SECTOR := Vector2i(0, 0)
const KRT_DOOR := Vector2(465.91, 33.92)      # in the south-west house's block, behind the café door
const KRT_STONE := Vector2(464.83, 30.64)     # the same block on the deck side
const KRT_ALONG := Vector2(0.9493, -0.3144)   # river.gd KRT_AXIS, along the deck
const SECTORS: Array[Vector2i] = [Vector2i(3, -1), Vector2i(2, -1), Vector2i(-2, 0), Vector2i(-2, 1),
		Vector2i(0, 0), Vector2i(1, -1), Vector2i(-2, -3), Vector2i(0, -1), Vector2i(-3, 0), Vector2i(0, -2),
		WKD_OCHOTA_SECTOR, RESORT_SECTOR, VARSO_SECTOR, PATTON_SECTOR, RINK_SECTOR, GIELDA_SECTOR, FLORIAN_SECTOR]
## A drawing under this is no drawing for a hard class (m; PT-47's planter kerbs drew 0.2 m).
const R2_LOW := 0.3
## R2: no collider more than this outside its drawing in plan (m).
const R2_OUT := 0.5
## The plan test's spacing along a collider's foot (m).
const STEP := 1.0
## Kind T: an instanced prop shorter than this (m) is small furniture, a ghost by decision.
const PROP_LONG := 2.0
## Kind T: the places already known (a repair list and the allowed ones), and how far a place may
## grow and still be the same one: its box (m), and its area (a share, and m2 on top). The area is what
## catches a wall opened beside a known hole, where the two run together (the Giełda rotunda's did).
const KNOWN := "res://tools/drive_through_known.tsv"
const KNOWN_NEAR := 4.0
const KNOWN_GROW := 1.1
const KNOWN_SPARE := 6.0
## A collider fails B with more bare foot than this (m): one or two samples (a slope's corner
## under a parked car, a drape's last cell at a run's end) are the sampling's own grain; they
## are counted in the table (bare), not failed.
const BARE_MAX := 2.0
## What counts as drawn at a sample: something from R2_LOW over the surface up to this (m): the
## car's body, not a deck or a roof overhead.
const BAND_TOP := 1.6
## A bare sample with a drawing from BAND_TOP up to this over it within R2_OUT stands under an
## overhang (an arcade, a building lifted on posts, a gallery): counted on its own (O).
const OVER_TOP := 8.0
## The pocket audit: an end within this of a drawn face (m), a slit under this (m: the car's width).
const POCKET_END := 0.3
## A pocket's end this near a face leaves a gap under half the car's width: no car gets in.
const POCKET_NEAR := 1.0
const POCKET_SLIT := 1.9
## A fairing's longest (map_builder.gd: STEP_TAPER * STEP_MAX = 3.6 m back along the wall, to a
## corner up to 1.5 m ahead and 0.6 m out: 5.1 m) and a notch's widest mouth (POCKET_MOUTH).
const POCKET_FAIRING := 5.2
const POCKET_NOTCH := 4.5
## The check's drawing body: on this layer only (the city's colliders are on 1); the buildings'
## colliders for the pocket audit on WALL_LAYER.
const DRAW_LAYER := 1 << 19
const WALL_LAYER := 1 << 20
const SOLID_LAYER := 1 << 21
## Kind T (drive_through.gd): the drawing without what is a ghost by decision, and the soft lines.
const THROUGH_LAYER := 1 << 22
const SOFT_LAYER := 1 << 23
## The reach test (`_reachable`).
const REACH_SIDE := 0.4
const REACH_RAYS := 12
const REACH_FAR := 150.0
## The classes a pocket wall may end on (a block's walls: map_builder.gd _bridge_pockets bridges
## their outlines, a landmark's mapped ring among them).
const BLOCK_CLASSES := [&"building", &"lod2", &"small_building", &"landmark"]
## The findings allowed, all by rule (a decision, not a place): [finding kind, class or pocket
## kind, the longest such finding allowed (m; 0: any), reason].
const ALLOW := [
	["P", "bay", 0.0, "PT-17 (2026-11-03): a bay up to 30 m wide and 2.5 m deep in a block's front, closed at its mouth so a car sliding along it is not thrown between the piers; wider than the car on purpose"],
	["N", "taper", 0.0, "PT-40 (2026-11-07): the collider-only lead-in at a Poniatowski approach wall's open end, behind the tower's own collider, so a car glances back onto the road"],
	["N", "join", 0.0, "PT-18: the shallow V behind a gap under 1.5 m between two drawn guard rails' ends on a deck (a gap narrower than the car: R2's own exception)"],
	["N", "deck_gap", 0.0, "a 3D-mapped bridge's joined side (map_builder.gd _build_decks): drawn as a 0.22 m kerb on the piece's edge, solid over the drop into the gap to the next piece; a structure edge (R1)"],
	["L", "platform", 0.0, "PT-1 (2026-11-07): a platform's sides stand 1.5 m over its top so a car off the tracks slides along instead of climbing onto the shelter; the slab is drawn level at its outline's lowest ground (OSM has no heights), so on a slope its high end sinks and the side stands over the ground there: the tram-island Open Question (step 4: 0 contacts in set A)"],
	["B", "landmark", 30.0, "a landmark's collider is its mapped outline (the street blocks' `raw`, a model's footprint); where the model is set back from it (an arcade, a recessed ground floor, a gate, a court's mouth) the ring closes the recess like a PT-17 bay, up to a bay's 30 m; fitting the rings to the models is an Open Question"],
]

var problems: Array[String] = []
var verbose := false
var test_all := false
var test_prebuilt := false
var review := ""
var keys: Array[Vector2i] = []
var runtime: Node3D
var _i := -1
var _phase := 0
var _built: Node3D
var _drawing: StaticBody3D
var _space: PhysicsDirectSpaceState3D
var _q := PhysicsShapeQueryParameters3D.new()
var _cyl := CylinderShape3D.new()
var _ray := PhysicsRayQueryParameters3D.new()
var _t0 := 0
## Per class: [notes, faces, samples, bare samples, failing notes, samples under an overhang,
## bare samples no car reaches].
var per := {}
## Findings: [kind, class, x, z, metres or length, detail, allowed reason or ""].
var findings: Array = []
var pocket_rows := PackedStringArray()
var pockets := {}
var low_hard := {}
var skipped_same := 0
## Kind T: the places the car reached.
var driven := 0
## --through: kind T alone, over every sector unless --sectors names some; --part=K/N takes every
## Nth of them from the Kth (1 to N), so the whole city can run in pieces side by side.
var only_through := false
var part := Vector2i(0, 1)
## The places kind T already knows (KNOWN), by sector: [box, why, seen in this run, a place in it,
## the m2 of holes it may still take].
var known := {}
var through_rows := PackedStringArray()
var _places: Node3D
## Step 7's soft lines (notes with `none: soft`, no collider): per class [segments, faces].
var soft := {}
var _ready_points: Array[Vector3] = []
## The ground under each collider vertex of the sector, as its build read it.
var _g_at := {}
## --probe=X,Z: that point's sector only, and every collider within PROBE_R of it printed with its
## samples (what is drawn round each, by height band and radius).
var probe := Vector2(INF, INF)
const PROBE_R := 3.0


## The red carpet stays open at bumper height from the square to the recessed lobby wall on Blocks
## (here, not in check_tiers: it needs the sector split, which the quick tier does not make).
func _check_block_hotel_porch(sector: Node3D, building: Material, source: String) -> void:
	var origin := LandmarksShared.HW_O
	var axis := LandmarksShared.HW_A
	var out := Vector2(-axis.y, axis.x)
	var centre := origin + axis * (LandmarksShared.HW_PORCH.x + LandmarksShared.HW_PORCH.y) * 0.5
	var start := centre + out * (LandmarksShared.HW_PORCH_DEPTH + 1.8)
	var end := centre + out * (LandmarksShared.HW_PORCH_BACK + 0.3)
	var y: float = runtime.terrain_height(start.x, start.y) + 0.65
	var from := Vector3(start.x, y, start.y)
	var to := Vector3(end.x, y, end.y)
	var under := centre + out * (LandmarksShared.HW_PORCH_DEPTH - 0.45)
	var lintel_low := Vector3(under.x, y + 1.0, under.y)
	var lintel_high := lintel_low + Vector3.UP * 5.0
	var has_lintel := false
	var before := problems.size()
	for child in sector.get_children():
		var node := child as MeshInstance3D
		if not BlockCity.is_building(node, building):
			continue
		var box := node.mesh.get_aabb()
		if box.intersects_segment(from, to) == null and box.intersects_segment(lintel_low, lintel_high) == null:
			continue
		if source == "prebuilt Blocks" and not node.mesh.has_meta(BlockCity.BUILT):
			problems.append("blocks: Hotel Warszawa porch is missing its saved Blocks piece")
			continue
		var faces := node.mesh.get_faces()
		if _block_mesh_hit(faces, from, to):
			problems.append("blocks: %s Hotel Warszawa mesh closes the centre porch bay" % source)
		has_lintel = has_lintel or _block_mesh_hit(faces, lintel_low, lintel_high)
	if not has_lintel:
		problems.append("blocks: %s Hotel Warszawa mesh loses the porch lintel" % source)
	if problems.size() == before:
		print("check_colliders: %s Hotel Warszawa porch open, lintel present" % source)


## Read the saved piece through the production loader, before the handoff can convert a missing piece.
func _check_saved_hotel_porch() -> void:
	if not ResourceLoader.exists(SectorStreamer.INDEX_SCENE):
		if test_prebuilt:
			problems.append("blocks: no prebuilt city for Hotel Warszawa porch (run bake_city.gd)")
		return
	var index := load(SectorStreamer.INDEX_SCENE) as PackedScene
	if index == null:
		problems.append("blocks: cannot load the prebuilt city index for Hotel Warszawa")
		return
	var saved := index.instantiate() as MapBuilder
	var streamer := SectorStreamer.new()
	streamer.prebuilt = true
	streamer.map = saved
	var before := Tiers.blocks
	Tiers.blocks = true
	streamer._make(HOTEL_SECTOR)
	Tiers.blocks = before
	if streamer._task_root == null:
		problems.append("blocks: cannot load the saved Hotel Warszawa sector")
	else:
		_check_block_hotel_porch(streamer._task_root, saved.building_material, "prebuilt Blocks")
		streamer._task_root.free()
		streamer._task_root = null
	streamer.free()
	saved.free()


func _block_mesh_hit(faces: PackedVector3Array, from: Vector3, to: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(from, to, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


func _initialize() -> void:
	# W2 of the walls look: --barriers=classic|typed builds the city in that look (the palette's by default).
	Solidity.barrier_look_from(OS.get_cmdline_user_args())
	CityBarriers.fence_v2 = "--fence-v2" in OS.get_cmdline_user_args()
	CityBarriers.soft_off = "--no-soft" in OS.get_cmdline_user_args()
	var only := ""
	var porch_only := "--hotel-porch-only" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a == "--verbose":
			verbose = true
		elif a == "--all":
			test_all = true
		elif a == "--through":
			only_through = true
		elif a.begins_with("--part="):
			var kn := a.trim_prefix("--part=").split("/")
			part = Vector2i(int(kn[0]) - 1, int(kn[1]))
		elif a == "--prebuilt":
			test_prebuilt = true
		elif a.begins_with("--sectors="):
			only = a.trim_prefix("--sectors=")
		elif a.begins_with("--review="):
			review = a.trim_prefix("--review=")
		elif a.begins_with("--probe="):
			var xz := a.trim_prefix("--probe=").split(",")
			probe = Vector2(float(xz[0]), float(xz[1]))
			only = "%d,%d" % [floori(probe.x / MapBuilder.SECTOR), floori(probe.y / MapBuilder.SECTOR)]
	if test_prebuilt:
		var issue := CityBarriers.prebuilt_rules_issue()
		if issue != "":
			print("check_colliders: " + issue)
			quit(1)
			return
	_t0 = Time.get_ticks_msec()
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	if only != "":
		for pair in only.split(";"):
			var ij := pair.split(",")
			keys.append(Vector2i(int(ij[0]), int(ij[1])))
	elif test_all or only_through:
		for k: Array in index["sectors"]["keys"]:
			keys.append(Vector2i(int(k[0]), int(k[1])))
	else:
		keys = SECTORS.duplicate()
	var mine: Array[Vector2i] = []
	for i in range(part.x, keys.size(), part.y):
		mine.append(keys[i])
	keys = mine
	if keys.is_empty():
		print("check_colliders: no sector to check (--part is K/N, K from 1 to N)")
		quit(1)
		return
	runtime = MapBuilder.new()
	runtime.name = "City"
	root.add_child(runtime)
	runtime.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	if porch_only or (only == "" and not test_all and not only_through):
		var hotel: Node3D = runtime.build_sector(HOTEL_SECTOR)
		if not porch_only:
			_check_landmark_sweeps(hotel, HOTEL_SECTOR)
		_check_block_hotel_porch(hotel, runtime.building_material, "detailed")
		BlockCity.convert(hotel, runtime.building_material)
		_check_block_hotel_porch(hotel, runtime.building_material, "runtime Blocks")
		hotel.free()
		_check_saved_hotel_porch()
	if porch_only:
		for problem in problems:
			print("  " + problem)
		print("check_colliders: " + ("OK (Hotel Warszawa porch)" if problems.is_empty() else "FAIL (Hotel Warszawa porch)"))
		runtime.free()
		quit(0 if problems.is_empty() else 1)
		return
	runtime.note_solids = true
	runtime.note_reach = 1
	_q.shape = _cyl
	_q.collision_mask = DRAW_LAYER
	_q.collide_with_areas = false
	_ray.collision_mask = SOLID_LAYER
	_ray.hit_back_faces = true
	_build_places()
	_read_known()
	pocket_rows.append("sector\tx\tz\tkind\tlength\tend_a\tend_b\tverdict")


func _physics_process(_delta: float) -> bool:
	if not is_instance_valid(runtime):
		return true
	if _phase == 0:
		_i += 1
		if _i >= keys.size():
			_finish()
			return true
		var t := Time.get_ticks_msec()
		runtime.solid_notes.clear()
		_built = runtime.build_sector(keys[_i])
		if not only_through:
			_check_landmark_sweeps(_built, keys[_i])
		_drawing = _draw_body(_built)
		_wall_body(_drawing, runtime.solid_notes)
		root.add_child(_drawing)
		if verbose:
			print("  %s built in %d ms" % [keys[_i], Time.get_ticks_msec() - t])
		_phase = 1
		return false
	if _phase < 3:
		_phase += 1
		return false
	_space = _drawing.get_world_3d().direct_space_state
	# The drawing body must answer before the sector is judged: its own triangles, hit where they
	# are (a physics frame or more after a big body went in).
	var missed := 0
	for c: Vector3 in _ready_points:
		_cyl.radius = 0.05
		_cyl.height = 0.1
		_q.transform = Transform3D(Basis(), c)
		if _space.intersect_shape(_q, 1).is_empty():
			missed += 1
	if missed > 0 and _phase < 60:
		_phase += 1
		return false
	if missed > 0:
		problems.append("%s: the check's drawing body missed %d of its own %d test points" % [keys[_i], missed, _ready_points.size()])
	if verbose and _phase > 3:
		print("  %s: the drawing answered after %d frames" % [keys[_i], _phase - 1])
	var t2 := Time.get_ticks_msec()
	_check_sector(keys[_i])
	if verbose:
		print("  %s checked in %d ms" % [keys[_i], Time.get_ticks_msec() - t2])
	root.remove_child(_drawing)
	_drawing.free()
	_built.free()
	runtime.solid_notes.clear()
	_phase = 0
	return false


## Sweep the actual landmark collision faces in the runtime sector and its saved counterpart.
func _check_landmark_sweeps(sector: Node3D, key: Vector2i) -> void:
	if key not in [WKD_OCHOTA_SECTOR, RESORT_SECTOR, KRT_SECTOR, VARSO_SECTOR, PATTON_SECTOR, RINK_SECTOR, ANNEX_SECTOR, GIELDA_SECTOR, TARGOWA_SECTOR, MURANOW_SECTOR, FLORIAN_SECTOR, WIDOK_SECTOR, LESZCZYNSKA_SECTOR, HOTEL_SECTOR]:
		return
	_landmark_sweeps(sector, key, "runtime")
	if not test_prebuilt and key != HOTEL_SECTOR:
		return
	var path := MapBuilder.SECTOR_DIR + MapBuilder.sector_name(key) + ".scn"
	var scene := load(path) as PackedScene if ResourceLoader.exists(path) else null
	if scene == null:
		if test_prebuilt:
			problems.append("%s: no prebuilt sector for landmark sweeps (tools/setup_map.sh)" % key)
		return
	var saved := scene.instantiate() as Node3D
	_landmark_sweeps(saved, key, "prebuilt")
	saved.free()


## Probe the landmarks at car height on each approach, including the gaps between posts.
func _landmark_sweeps(sector: Node3D, key: Vector2i, source: String) -> void:
	if key == WKD_OCHOTA_SECTOR:
		var axis := Railway.WKD_OCH_A
		var across := Vector2(-axis.y, axis.x)
		var origin := Railway.WKD_OCH_O
		var mid := origin + axis * 23.9 + across * 4.0
		var low: float = runtime.terrain_height(mid.x, mid.y) + 1.0
		# The shop wall spans roughly 13.2 to 16.0 m above the map datum here.
		var high := 14.5
		if _landmark_hit(sector, mid, axis, low):
			problems.append("%s WKD Ochota: landmark blocks the track under the kiosks" % source)
		if not _landmark_hit(sector, mid, axis, high):
			problems.append("%s WKD Ochota: no collision at kiosk level" % source)
	elif key == HOTEL_SECTOR:
		var axis := Powstancow.HW_A
		var out := Vector2(-axis.y, axis.x)
		var mid := Powstancow.HW_O + axis * 0.35 + out * 2.6
		var y: float = runtime.ground_height(mid.x, mid.y) + 0.65
		if _landmark_hit(sector, mid, out * 1.65, y):
			problems.append("%s Hotel Warszawa: a wall across the centre porch bay" % source)
		if not _landmark_hit(sector, mid - out * 2.6, out * 0.5, y):
			problems.append("%s Hotel Warszawa: no collision at the back of the porch" % source)
		for u: float in [-1.8, 1.8]:
			# Between the back wall and the tubs, so only the pier can stop the probe.
			if not _landmark_hit(sector, mid + axis * u - out * 0.85, out * 0.55, y):
				problems.append("%s Hotel Warszawa: no collision at the porch pier (%.1f)" % [source, u])
	elif key == WIDOK_SECTOR:
		var mid := Vector2(-569.0, 271.35)
		var y: float = runtime.terrain_height(mid.x, mid.y) + 1.0
		var along := Vector2(0.947, -0.321)
		if _landmark_hit(sector, mid, along * 7.0, y):
			problems.append("%s Widok: a wall across the lane under Krucza 51" % source)
		if not _landmark_hit(sector, mid, along.orthogonal() * 5.0, y):
			problems.append("%s Widok: no walls along the passage under Krucza 51" % source)
	elif key == LESZCZYNSKA_SECTOR:
		var lane := Vector2(230.0, -798.8)
		if _landmark_hit(sector, lane, Vector2(0.8, 0.6), runtime.terrain_height(lane.x, lane.y) + 0.35):
			problems.append("%s Leszczyńska: something solid in the lane at %s" % [source, lane])
	elif key == KRT_SECTOR:
		var y: float = runtime.terrain_height(KRT_DOOR.x, KRT_DOOR.y) + 1.0
		# 4 m either way: the block is 6.2 m wide, so the sweep reaches its walls from inside
		# (the face test sees walls, not volumes).
		for p: Vector2 in [KRT_DOOR, KRT_STONE]:
			if not _landmark_hit(sector, p, KRT_ALONG * 4.0, y):
				problems.append("%s Kruczkowskiego: no collision round the south-west house at %s" % [source, p])
	elif key == PATTON_SECTOR:
		# Cross the retaining face at car height from both the Bella deck and the lower steps.
		var seam := Vector2(209.7, -1075.6)
		var across := Vector2(0.74, 0.67)
		for side: Vector2 in [seam - across, seam + across]:
			var y: float = runtime.terrain_height(side.x, side.y) + 1.0
			if not _landmark_hit(sector, seam, across, y):
				problems.append("%s Patton: no collision at the Bella quay wall from %s" % [source, side])
		# The Kładka's first boardwalk shares this sector. Its low bench must still stop a car.
		var bench := Vector2(73.0, -1331.0)
		var walk: float = runtime.ground_height(bench.x, bench.y)
		if not _landmark_hit(sector, bench, Vector2(0.64, 0.77), walk + 0.35, "Solid_prop"):
			problems.append("%s Kładka: no collision at the boardwalk bench" % source)
	elif key == ANNEX_SECTOR:
		var annex := Vector2(405.5, -13.5)
		var ay: float = runtime.terrain_height(annex.x, annex.y) + 1.0
		if not _landmark_hit(sector, annex, Vector2.from_angle(deg_to_rad(-48.0)) * 1.5, ay):
			problems.append("%s Powiśle club: no collision at the glazed annex" % source)
	elif key == RINK_SECTOR:
		# Code review 13 Dec: the rink's way in is open (the old disc collider closed it with an invisible wall),
		# its boards and the skate hire still stop a car. u = (cos yaw, sin yaw), the way in is towards -u.
		var o := Vector2(-806.5, -1745.5)
		var u := Vector2(cos(0.853), sin(0.853))
		var y: float = runtime.terrain_height(o.x, o.y) + 1.0
		var gap := o - u * 15.0
		# The rink stands at Christmas only: its walls are the set's body, never the square's own.
		var xmas := NodePath(MapBuilder.XMAS_BODY + "landmark")
		if _landmark_hit(sector, gap, -u * 1.0, y, xmas):
			problems.append("%s Rynek rink: an invisible wall across the way in" % source)
		var board := o + u * 15.0
		if not _landmark_hit(sector, board, u * 1.0, y, xmas):
			problems.append("%s Rynek rink: no collision at the boards" % source)
		if _landmark_hit(sector, board, u * 1.0, y):
			problems.append("%s Rynek rink: the boards stay solid once Christmas is over" % source)
	elif key == GIELDA_SECTOR:
		# R17-M1: the rotunda's drum is a solid at street level all round, not only its two wings.
		var c := Vector2(-1479.7, -894.85)
		for deg: float in [90.0, 180.0, 270.0]:
			var dir := Vector2.from_angle(deg_to_rad(deg))
			var face := c + dir * 12.2
			var gy: float = runtime.terrain_height(face.x, face.y) + 1.0
			if not _landmark_hit(sector, face, dir * 1.0, gy):
				problems.append("%s Giełda: no collision at the rotunda drum, %d deg" % [source, int(deg)])
	elif key == TARGOWA_SECTOR:
		# R20-M1: the gate between the middle columns of the portico is closed iron, so a car coming
		# in along the service approach (the portico's axis) is stopped there.
		var gate := Praga2.T74_ORIGIN + Praga2.T74_AXIS * 5.9 + Vector2(-Praga2.T74_AXIS.y, Praga2.T74_AXIS.x) * 30.0
		var gy: float = runtime.terrain_height(gate.x, gate.y) + 1.0
		if not _landmark_hit(sector, gate, Praga2.T74_AXIS * 1.5, gy):
			problems.append("%s Targowa 74: no collision across the portico's middle gate" % source)
		# R20-M3: one barrier owns the Solidarności frontage. The site's garden railing stands at local
		# v = 59.6 from u = 51.2 to 106.3 (praga2.gd _t74_garden_fence); a mapped fence line lying along
		# it must be left out by the wall builder (SITE_WALLS), or both are built.
		if source == "runtime":
			var walls := CityBarriers.new(runtime)
			var n := Vector2(-Praga2.T74_AXIS.y, Praga2.T74_AXIS.x)
			var along := 0
			# The sector builder carries no lines; the city's own file does.
			var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
			for l: Dictionary in city.get("lines", []):
				if str(l.get("k", "")) != "fence":
					continue
				var p: Array = l["p"]
				var on_it := p.size() >= 4
				for k in range(0, p.size() - 1, 2):
					var d := Vector2(p[k], p[k + 1]) - Praga2.T74_ORIGIN
					if absf(d.dot(n) - 59.6) > 0.5 or d.dot(Praga2.T74_AXIS) < 50.0 or d.dot(Praga2.T74_AXIS) > 107.5:
						on_it = false
				if on_it:
					along += 1
					if (walls._site_wall(p) as Array).is_empty():
						problems.append("Targowa 74: a mapped fence line at (%.1f, %.1f) doubles the site's garden railing" % [p[0], p[1]])
			if along == 0:
				problems.append("Targowa 74: no mapped fence line along the garden front (R20-M3's guard has gone stale)")
	elif key == MURANOW_SECTOR:
		# R20-M2: the granite flights are solid; a car at the foot of the south flight stops at it.
		var foot := Muranow.KM_O + Muranow.KM_U * 23.44 + Muranow.KM_V * -7.0
		var my: float = runtime.terrain_height(foot.x, foot.y) + 1.0
		if not _landmark_hit(sector, foot, Muranow.KM_U * 1.0, my):
			problems.append("%s Muranów: no collision at the foot of the south stairs" % source)
	elif key == FLORIAN_SECTOR:
		_florian_sweeps(sector, source)
	elif key == VARSO_SECTOR:
		var post := Vector2(-1561.2, 683.6)
		var bay := Vector2(-1562.4, 683.0)
		var across := Vector2(-1.0, 2.0).normalized()
		var y: float = runtime.terrain_height(post.x, post.y) + 1.0
		if not _landmark_hit(sector, post, across, y):
			problems.append("%s Varso WKD: no collision at the canopy column" % source)
		if _landmark_hit(sector, bay, across, y):
			problems.append("%s Varso WKD: landmark blocks the open canopy bay" % source)
	else:
		var post := Vector2(-1144.04, -1082.64)
		var along := Vector2(12.4, -6.2).normalized()
		var across := Vector2(-along.y, along.x)
		var bay := post - along * 1.6
		var y: float = runtime.terrain_height(post.x, post.y) + 1.0
		if not _landmark_hit(sector, post, across, y):
			problems.append("%s Resort: no collision at the pergola post" % source)
		if _landmark_hit(sector, bay, across, y):
			problems.append("%s Resort: landmark blocks the open pergola bay" % source)


## Plac Weteranów's slab stands on open columns: from outside, a car gets in between two of them as far as
## the core, and a column stops it (the whole outline was a wall, half a metre before the columns). The
## Skorupka statue's bottom step stops a car on every side where it is drawn.
func _florian_sweeps(sector: Node3D, source: String) -> void:
	var ring := PackedVector2Array()
	for k in range(0, Florianska.WETERANOW_RING.size(), 2):
		ring.append(Vector2(Florianska.WETERANOW_RING[k], Florianska.WETERANOW_RING[k + 1]))
	var deep: float = Florianska.WETERANOW_DEEP
	# The front to the square; the slab's other sides lie in the next sector.
	var a := ring[3]
	var b := ring[0]
	var into := (b - a).normalized().orthogonal()
	var mid := (a + b) * 0.5
	if into.dot((ring[0] + ring[1] + ring[2] + ring[3]) / 4.0 - mid) < 0.0:
		into = -into
	var y: float = runtime.terrain_height(mid.x, mid.y) + 0.9
	# From 1.5 m before the front to 0.3 m before the core, then on into it.
	var reach := (1.5 + deep - 0.3) * 0.5
	for body: NodePath in [^"Solid_landmark", ^"Solid_building", ^"Solid_lod2"]:
		if _landmark_hit(sector, mid + into * (reach - 1.5), into * reach, y, body):
			problems.append("%s Plac Weteranów: an invisible wall between the slab's columns (%s)" % [source, body])
	if not _landmark_hit(sector, mid + into * deep, into * 0.5, y):
		problems.append("%s Plac Weteranów: no collision at the core behind the columns" % source)
	var post := a.move_toward(b, 0.4 + (a.distance_to(b) - 0.8) / 3.0) + into * 0.6
	if not _landmark_hit(sector, post, into, y):
		problems.append("%s Plac Weteranów: no collision at a column" % source)
	if source != "runtime":
		return  # the statue is a place script's: built the same over both cities
	var at := FlorianSquare.STATUE
	var step: Vector3 = FlorianSquare.STATUE_STEPS[0]
	var ahead := FlorianSquare.WALK_DIR.normalized()
	for turn in 4:
		var edge := at + ahead.rotated(turn * PI / 2.0) * (step.x * 0.5 - 0.1)
		for up: float in [0.3, 0.9]:  # the car's box starts 0.2 m over the ground
			if not _place_solid_at(Vector3(edge.x, runtime.ground_height(edge.x, edge.y) + up, edge.y)):
				problems.append("Skorupka statue: a car drives into the bottom step (side %d, %.1f m up)" % [turn, up])


## Whether a place script's box collider holds the point.
func _place_solid_at(p: Vector3) -> bool:
	for body: StaticBody3D in _places.find_children("*", "StaticBody3D", true, false):
		if body.position.distance_squared_to(p) > 400.0:
			continue
		for cs: CollisionShape3D in body.find_children("*", "CollisionShape3D", true, false):
			var box := cs.shape as BoxShape3D
			if box != null and AABB(box.size * -0.5, box.size).has_point((body.transform * cs.transform).affine_inverse() * p):
				return true
	return false


## A horizontal sweep through `p` against the chosen class's double-sided triangles.
func _landmark_hit(sector: Node3D, p: Vector2, d: Vector2, y: float, path: NodePath = ^"Solid_landmark") -> bool:
	var body := sector.get_node_or_null(path)
	if body == null:
		return false
	var a := Vector3(p.x - d.x, y, p.y - d.y)
	var b := Vector3(p.x + d.x, y, p.y + d.y)
	for child: CollisionShape3D in body.get_children():
		var shape := child.shape as ConcavePolygonShape3D
		var faces := _local(child, sector) * shape.get_faces()
		for i in range(0, faces.size(), 3):
			if Geometry3D.segment_intersects_triangle(a, b, faces[i], faces[i + 1], faces[i + 2]) != null:
				return true
	return false


## The place scripts' dressing (places.gd), built once for the whole run as the game builds it: its
## bodies stop the car of kind T, its merged meshes are part of what is drawn.
func _build_places() -> void:
	_places = Places.new()
	root.add_child(_places)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	# Awaits nothing without a loading screen; what a place keeps for later (the clock, the car) is not called.
	_places.build(runtime, {"data": data, "logs": {}, "clock": func() -> float: return 12.0,
			"focus": func() -> Vector3: return Vector3.ZERO, "vehicle": func() -> Array: return [Vector3.ZERO, 0.0, false]})
	var firm := StaticBody3D.new()
	firm.collision_layer = THROUGH_LAYER
	firm.collision_mask = 0
	for mi: MeshInstance3D in _places.sector_meshes + _places.summer_meshes + _places.winter_meshes + _places.xmas_meshes:
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(mi.mesh.get_faces())
		var cs := CollisionShape3D.new()
		cs.shape = shape
		firm.add_child(cs)
	for b: StaticBody3D in _places.find_children("*", "StaticBody3D", true, false):
		b.collision_layer |= SOLID_LAYER
	_places.add_child(firm)
	_places.process_mode = Node.PROCESS_MODE_DISABLED


## The sector's drawing as one check-only body: each mesh's triangles, each MultiMesh instance's box.
func _draw_body(sector: Node3D) -> StaticBody3D:
	_ready_points.clear()
	var body := StaticBody3D.new()
	body.name = "R2Drawing"
	body.collision_layer = DRAW_LAYER
	body.collision_mask = 0
	var firm := StaticBody3D.new()  # kind T's drawing: the same shapes less the ghosts
	firm.collision_layer = THROUGH_LAYER
	firm.collision_mask = 0
	body.add_child(firm)
	var props := PackedVector3Array()
	var trees: Array = []
	for k: String in ["trunk", "broadleaf", "broadleaf_shadow", "conifer"]:
		trees.append(runtime._shared.get(k))
	for n in sector.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		# The lamps' night halos are light, not a thing.
		if not g.visible or g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY \
				or str(sector.get_path_to(g)).contains("LampHalos"):
			continue
		var xf := _local(g, sector)
		if g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
			var faces := (g as MeshInstance3D).mesh.get_faces()
			if faces.is_empty():
				continue
			if xf != Transform3D.IDENTITY:
				faces = xf * faces
			var stride := maxi(1, faces.size() / 3 / 40) * 3
			for i in range(0, faces.size() - 2, stride):
				_ready_points.append((faces[i] + faces[i + 1] + faces[i + 2]) / 3.0)
			var shape := ConcavePolygonShape3D.new()
			shape.backface_collision = true
			shape.set_faces(faces)
			var cs := CollisionShape3D.new()
			cs.shape = shape
			body.add_child(cs)
			if g.material_override != runtime.flat_material:  # the ground and the roads: what it drives on
				firm.add_child(cs.duplicate())
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
			var mm := (g as MultiMeshInstance3D).multimesh
			if mm.mesh == null:
				continue
			var box := mm.mesh.get_aabb()
			if box.size.y < R2_LOW:
				continue
			var shape := BoxShape3D.new()
			shape.size = box.size.max(Vector3(0.02, 0.02, 0.02))
			# Kind T takes the prop's own triangles: a lamp's box is as long as its arm, its foot is a pole.
			var long := not mm.mesh in trees and maxf(box.size.x, box.size.z) >= PROP_LONG
			# map_builder.gd notes the instances (`r2_spots`): a headless run keeps no MultiMesh data.
			var spots: Array = g.get_meta(&"r2_spots", [])
			if spots.is_empty():
				for k in mm.instance_count:
					spots.append(mm.get_instance_transform(k))
			for t: Transform3D in spots:
				var cs := CollisionShape3D.new()
				cs.shape = shape
				cs.transform = xf * t * Transform3D(Basis(), box.get_center())
				body.add_child(cs)
				if long:
					props.append_array(xf * t * mm.mesh.get_faces())
	if not props.is_empty():
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(props)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		firm.add_child(cs)
	return body


## The block classes' collider faces as shapes of the drawing body on WALL_LAYER, for the pocket
## audit: a pocket that ends on a building's collider ring closes a gap between colliders even
## where the ring stands off its drawing (that is the ring's own B finding).
## And every collider face on SOLID_LAYER, for the reach test (`_reachable`).
func _wall_body(body: StaticBody3D, notes: Array) -> void:
	var faces := PackedVector3Array()
	var every := PackedVector3Array()
	var gives := PackedVector3Array()
	for note: Array in notes:
		if str((note[2] as Dictionary).get("none", "")) == "soft":
			gives.append_array(note[1])
			continue
		if StringName(note[0]) in BLOCK_CLASSES:
			faces.append_array(note[1])
		every.append_array(note[1])
	for pair: Array in [[faces, WALL_LAYER], [every, SOLID_LAYER], [gives, SOFT_LAYER]]:
		if (pair[0] as PackedVector3Array).is_empty():
			continue
		var walls := StaticBody3D.new()
		walls.collision_layer = pair[1]
		walls.collision_mask = 0
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(pair[0])
		var cs := CollisionShape3D.new()
		cs.shape = shape
		walls.add_child(cs)
		body.add_child(walls)


## Whether a car can reach a collider at p (its plan normal n) from either side: a side is shut
## when every one of REACH_RAYS level rays from REACH_SIDE m out, at car height, meets a collider
## within REACH_FAR m (inside a building's ring, a closed court). A collider no car can reach is
## no driving matter: its bare samples are counted apart (inside).
func _reachable(p: Vector2, n: Vector2, ref: float) -> bool:
	for side: float in [1.0, -1.0]:
		var q := p + n * side * REACH_SIDE
		var from := Vector3(q.x, ref + 1.0, q.y)
		var shut := true
		for k in REACH_RAYS:
			var d := Vector2.from_angle(TAU * k / REACH_RAYS)
			_ray.from = from
			_ray.to = from + Vector3(d.x, 0.0, d.y) * REACH_FAR
			if _space.intersect_ray(_ray).is_empty():
				shut = false
				break
		if not shut:
			return true
	return false


## `n`'s transform relative to `top` (the sector root, not in the tree).
func _local(n: Node3D, top: Node3D) -> Transform3D:
	var xf := n.transform
	var p := n.get_parent()
	while p != null and p != top:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf


## T: from the sector's roads the car drives wherever the colliders let it (drive_through.gd); where
## its middle ends up inside something drawn at bumper height, the player drives through a wall.
func _check_through(key: Vector2i) -> void:
	var drive := DriveThrough.new()
	drive.map = runtime
	drive.space = _space
	drive.solid_mask = SOLID_LAYER
	drive.drawn_mask = THROUGH_LAYER
	drive.soft_mask = SOFT_LAYER
	var file: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MapBuilder.SECTOR_DIR + "%d_%d.json" % [key.x, key.y]))
	for f: Dictionary in file.get("steps", []):
		var p: Array = f["p"]
		for i in range(0, p.size() - 3, 2):
			drive.rides.append([Vector2(p[i], p[i + 1]), Vector2(p[i + 2], p[i + 3]), clampf(float(f.get("w", 2.4)), 1.0, 30.0) * 0.5])
	for flight: Array in SITE_FLIGHTS:
		drive.rides.append(flight)
	for sk: Dictionary in runtime._sunk:
		if sk.get("style") in ["stair", "seats"]:
			drive.ride_rings.append(sk["ring"])
	for g: Dictionary in drive.find(key, file.get("roads", [])):
		var at: Vector2 = g["at"]
		var box: Rect2 = g["box"]
		var site := _site_at(at)
		var why := _known_at(key, box, int(g["cells"]))
		_find("T", StringName(site), at, g["length"], "drawn and not solid, %d m2 (%d over the bonnet), %d m from a street, car at %.1f m" % [
				g["cells"], g["tall"], g["away"], g["y"]])
		(findings[-1] as Array)[6] = why
		through_rows.append("%d,%d\t%d\t%d\t%d\t%d\t%d\t%d\t%d\t%d\t%d\t%d\t%s\t%s" % [key.x, key.y, at.x, at.y, box.position.x, box.position.y,
				box.end.x, box.end.y, g["length"], g["cells"], g["tall"], g["away"], site, why if why != "" else "todo"])
	driven += drive.reached
	# A car that gets nowhere finds nothing: that must not pass as "no holes".
	if drive.reached == 0 and drive.starts > 0:
		problems.append("%s: kind T's car reached no place, from %d road points" % [key, drive.starts])


## The known places (KNOWN, its head names the columns). `why` is "todo" for a hole nobody has closed
## yet, else the decision that lets the car through there.
func _read_known() -> void:
	for line in FileAccess.get_file_as_string(KNOWN).split("\n"):
		if line.is_empty() or line.begins_with("#"):
			continue
		var c := line.split("\t")
		if c.size() != 13:
			problems.append("%s: a line without its 13 columns: %s" % [KNOWN.get_file(), line])
			continue
		if not known.has(c[0]):
			known[c[0]] = []
		var from := Vector2(float(c[3]), float(c[4]))
		(known[c[0]] as Array).append([Rect2(from, Vector2(float(c[5]), float(c[6])) - from), c[12], false, "%s,%s" % [c[1], c[2]],
				float(c[8]) * KNOWN_GROW + KNOWN_SPARE])


## Why a hole is known: it lies whole in a known one's box grown by KNOWN_NEAR and fits what is left of
## that one's area (the pieces of a half-closed hole share it). The line whose box is nearest to it
## counts. "" for a new hole, or a known one that has grown.
func _known_at(key: Vector2i, box: Rect2, cells: int) -> String:
	var best: Array = []
	var off := INF
	for k: Array in known.get("%d,%d" % [key.x, key.y], []):
		var b: Rect2 = k[0]
		if float(k[4]) < cells or not b.grow(KNOWN_NEAR).encloses(box):
			continue
		var d := b.position.distance_to(box.position) + b.end.distance_to(box.end)
		if d < off:
			off = d
			best = k
	if best.is_empty():
		return ""
	best[2] = true
	best[4] = float(best[4]) - cells
	return best[1]


## The landmark site a place lies in, by the smallest site box round it; "city" outside them all.
func _site_at(p: Vector2) -> String:
	var best := "city"
	var area := INF
	for s: Dictionary in runtime._marks.sites:
		var box: Rect2 = s["box"]
		if box.has_point(p) and box.get_area() < area:
			area = box.get_area()
			best = s["key"]
	return best


func _check_sector(key: Vector2i) -> void:
	var t := Time.get_ticks_msec()
	_check_through(key)
	if verbose:
		print("  %s driven in %d ms" % [key, Time.get_ticks_msec() - t])
	if only_through:
		return
	var rect := Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2(MapBuilder.SECTOR, MapBuilder.SECTOR))
	# The ground under every collider vertex as the build read it (map_builder.gd notes it).
	_g_at.clear()
	for note: Array in runtime.solid_notes:
		var vs: PackedVector3Array = note[1]
		var gs: PackedFloat32Array = note[3]
		for i in vs.size():
			_g_at[Vector2i(roundi(vs[i].x * 20.0), roundi(vs[i].z * 20.0))] = gs[i]
	for note: Array in runtime.solid_notes:
		var cls := StringName(note[0])
		var all: PackedVector3Array = note[1]
		var drawn: Dictionary = note[2]
		var faces := PackedVector3Array()
		for i in range(0, all.size() - 2, 3):
			var c := (all[i] + all[i + 1] + all[i + 2]) / 3.0
			if rect.has_point(Vector2(c.x, c.z)):
				faces.append_array([all[i], all[i + 1], all[i + 2]])
		if faces.is_empty():
			continue
		var response := str(drawn.get("barrier_response", ""))
		var tier := int(drawn.get("barrier_tier", BarrierRules.Tier.GHOST))
		var swept := str(drawn.get("none", "")) == "soft"
		if response != "" and (response not in ["S", "H"] or (tier == BarrierRules.Tier.HAZARD and response != "H")
				or swept != (response == "S" and not CityBarriers.soft_off)):
			_find("R", cls, _plan_mid(faces), _plan_length(faces), "unexpected faces for fence response %s (tier %d)" % [response, tier])
		if swept:
			var sr: Array = soft.get(cls, [0, 0])
			sr[0] += 1
			sr[1] += faces.size() / 3
			soft[cls] = sr
			continue
		if probe.x < INF:
			_probe(cls, faces, drawn)
		if not per.has(cls):
			per[cls] = [0, 0, 0, 0, 0, 0, 0]
		var row: Array = per[cls]
		row[0] += 1
		row[1] += faces.size() / 3
		var at := _plan_mid(faces)
		# K: the class.
		if not Solidity.is_known(cls):
			_find("K", cls, at, 0.0, "class not in solidity.gd")
			continue
		var hard := Solidity.answer(cls) == "H"
		# N, P: invisible on purpose.
		if drawn.has("none"):
			var why := str(drawn["none"])
			if why == "pocket":
				_pocket(key, faces, str(drawn.get("kind", "")))
			elif why in ["taper", "join", "deck_gap"]:
				_find("N", StringName(why), at, _plan_length(faces), str(cls))
			else:
				_find("N", cls, at, _plan_length(faces), "invisible for an unknown reason: %s" % why)
			continue
		# Protected edges stay hard at every height. A no-soft build restores the
		# faces of the shallow stretches the sweep would otherwise handle.
		var shallow_answer := tier == BarrierRules.Tier.HAZARD or (CityBarriers.soft_off and response == "S")
		var drawn_min := minf(R2_LOW, float(drawn.get("h", R2_LOW)) * 0.5) if shallow_answer else R2_LOW
		# L: the site's own drawn height, where the collider stands out of the surface.
		if drawn.has("h") and hard:
			var h := float(drawn["h"])
			var proud := _proud(faces)
			if h < R2_LOW and proud > R2_LOW and not shallow_answer:
				_find("L", cls, at, _plan_length(faces), "drawn %.2f m, the collider %.2f m over the surface" % [h, proud])
			elif h < 0.8 and proud > R2_LOW:
				low_hard[cls] = int(low_hard.get(cls, 0)) + 1
		if drawn.get("same", false) and not test_all:
			skipped_same += 1
			continue
		# B: the plan test.
		var bare := 0
		var under := 0
		var samples := 0
		var worst := Vector2.ZERO
		var gap := 0.0
		for seg in _foot(faces, cls == &"lod2"):
			var a: Vector2 = seg[0]
			var b: Vector2 = seg[1]
			var y0: float = seg[2]
			var length := a.distance_to(b)
			var n := maxi(1, ceili(length / STEP))
			for k in n:
				var p := a.lerp(b, (k + 0.5) / n)
				var ref := _surface(lerpf(seg[3], seg[4], (k + 0.5) / n), y0)
				samples += 1
				if not _drawn_at(p, ref, R2_OUT, drawn_min):
					if _drawn_at(p, ref, R2_OUT, BAND_TOP, OVER_TOP):
						under += 1
						continue
					if not _reachable(p, (b - a).orthogonal().normalized(), ref):
						row[6] += 1
						continue
					bare += 1
					var g := _gap(p, ref)
					if g >= gap:
						gap = g
						worst = p
		row[2] += samples
		row[3] += bare
		row[5] += under
		if float(under) * STEP > BARE_MAX:
			_find("O", cls, at, float(under) * STEP, "under an overhang%s" % ((", site " + str(drawn["site"])) if drawn.has("site") else ""))
		if float(bare) * STEP > BARE_MAX:
			row[4] += 1
			_find("B", cls, worst, float(bare) * STEP, "%d of %d samples bare, the drawing %s%s" % [bare, samples, _gap_text(gap),
					(", site " + str(drawn["site"])) if drawn.has("site") else ""])


func _probe(cls: StringName, faces: PackedVector3Array, drawn: Dictionary) -> void:
	var near := false
	for seg in _foot(faces):
		near = near or Geometry2D.get_closest_point_to_segment(probe, seg[0], seg[1]).distance_to(probe) < PROBE_R
	if not near:
		return
	print("  PROBE %s %s, %d faces" % [cls, drawn, faces.size() / 3])
	for seg in _foot(faces):
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var n := maxi(1, ceili(a.distance_to(b) / STEP))
		for k in n:
			var p := a.lerp(b, (k + 0.5) / n)
			if p.distance_to(probe) > PROBE_R:
				continue
			var ref := _surface(lerpf(seg[3], seg[4], (k + 0.5) / n), seg[2])
			var row := PackedStringArray()
			for r: float in [0.3, 0.5, 1.0, 2.0, 4.0]:
				row.append("r%.1f %s%s" % [r, "car" if _drawn_at(p, ref, r) else "-", "+over" if _drawn_at(p, ref, r, BAND_TOP, OVER_TOP) else ""])
			print("    (%.1f, %.1f) foot %.2f surface %.2f: %s" % [p.x, p.y, seg[2], ref, ", ".join(row)])


## The pocket audit for one pocket wall (its two triangles: a quad from a to b).
func _pocket(key: Vector2i, faces: PackedVector3Array, kind: String) -> void:
	var seg: Array = _foot(faces)[0]
	var a: Vector2 = seg[0]
	var b: Vector2 = seg[1]
	var length := a.distance_to(b)
	var gaps: Array[float] = []
	for e in 2:
		var p: Vector2 = seg[e]
		var ref: float = seg[3 + e]
		var at_face := _drawn_at(p, ref, POCKET_END) or _drawn_at(p, ref, POCKET_END, BAND_TOP, OVER_TOP)
		if not at_face:
			_q.collision_mask = WALL_LAYER
			at_face = _drawn_at(p, ref, POCKET_END)
			_q.collision_mask = DRAW_LAYER
		if not at_face and not _drawn_at(p, ref, POCKET_NEAR):
			_q.collision_mask = WALL_LAYER
			var near := _drawn_at(p, ref, POCKET_NEAR)
			_q.collision_mask = DRAW_LAYER
			gaps.append(POCKET_END if near else 9.9)
		else:
			gaps.append(0.0 if at_face else POCKET_END)
	var verdict := ""
	var ends_ok := gaps[0] < POCKET_NEAR and gaps[1] < POCKET_NEAR
	if not ends_ok:
		verdict = "open_end"
	elif kind == "slit":
		verdict = "slit" if _inside_gap(a, b, seg[3], seg[4]) else "wide_slit"
	elif kind == "notch":
		verdict = "notch" if length <= POCKET_NOTCH + 0.01 else "wide_notch"
	elif kind == "fairing":
		verdict = "fairing" if length <= POCKET_FAIRING else "long_fairing"
	elif kind == "bay":
		verdict = "bay"
	else:
		verdict = "unknown_kind"
	pockets[verdict] = int(pockets.get(verdict, 0)) + 1
	var mid := (a + b) * 0.5
	pocket_rows.append("%d,%d\t%.1f\t%.1f\t%s\t%.2f\t%s\t%s\t%s" % [key.x, key.y, mid.x, mid.y, kind, length,
			_gap_word(gaps[0]), _gap_word(gaps[1]), verdict])
	if verdict in ["slit", "notch", "fairing"]:
		return
	_find("P", StringName(verdict if verdict != "bay" else "bay"), mid, length, "%s, %.2f m, ends %s / %s" % [kind, length,
			_gap_word(gaps[0]), _gap_word(gaps[1])])


## A slit's wall lies in a gap under POCKET_SLIT: every metre of it within half that of a drawing.
func _inside_gap(a: Vector2, b: Vector2, ga: float, gb: float) -> bool:
	var n := maxi(1, ceili(a.distance_to(b) / STEP))
	for k in range(1, n):
		var p := a.lerp(b, float(k) / n)
		if not _drawn_at(p, lerpf(ga, gb, float(k) / n), POCKET_SLIT * 0.5):
			return false
	return true


static func _gap_word(g: float) -> String:
	return "at" if g == 0.0 else ("<1m" if g < 1.0 else "open")


## How far the nearest drawing is from a bare sample: under 1, 2 or 4 m (the value), else 99.
func _gap(p: Vector2, ref: float) -> float:
	for r: float in [1.0, 2.0, 4.0]:
		if _drawn_at(p, ref, r):
			return r
	return 99.0


static func _gap_text(g: float) -> String:
	return "nowhere within 4 m" if g > 4.0 else "within %.0f m" % g


## How far the collider stands out of the surface at its foot (m, the most along it).
func _proud(faces: PackedVector3Array) -> float:
	var most := -INF
	for i in range(0, faces.size() - 2, 3):
		var top := maxf(faces[i].y, maxf(faces[i + 1].y, faces[i + 2].y))
		var y0 := minf(faces[i].y, minf(faces[i + 1].y, faces[i + 2].y))
		for v in [faces[i], faces[i + 1], faces[i + 2]]:
			most = maxf(most, top - _surface(_ground(Vector2(v.x, v.z)), y0))
	return most


## Whether something drawn at least R2_LOW over `ref` (and under ref + BAND_TOP) lies within `r`
## of p in plan.
func _drawn_at(p: Vector2, ref: float, r: float, lo := R2_LOW, hi := BAND_TOP) -> bool:
	_cyl.radius = r
	_cyl.height = hi - lo
	_q.transform = Transform3D(Basis(), Vector3(p.x, ref + (lo + hi) * 0.5, p.y))
	return not _space.intersect_shape(_q, 1).is_empty()


## The surface a car stands on by a collider's foot `y0` (its lowest point there), `g` the ground
## there: the ground when it is near the foot (a collider is sunk 0.2-1 m into it), else the
## foot's own level (on a deck, in a tunnel).
static func _surface(g: float, y0: float) -> float:
	if g >= y0 - 0.1 and g <= y0 + 1.2:
		return g
	return y0 + 0.3


## The ground at a collider vertex as the build read it (`_g_at`), else as the map reads it now.
func _ground(p: Vector2) -> float:
	var g: Variant = _g_at.get(Vector2i(roundi(p.x * 20.0), roundi(p.y * 20.0)))
	return float(g) if g != null else float(runtime.terrain_height(p.x, p.y))


## A collider's foot in plan: per triangle, its plan's longest stretch [a, b, lowest y, the ground
## at a, at b]; the two
## halves of a wall quad give one stretch (kept once).
func _foot(faces: PackedVector3Array, high_skip := false) -> Array:
	var out: Array = []
	var seen := {}
	for i in range(0, faces.size() - 2, 3):
		var v: Array[Vector3] = [faces[i], faces[i + 1], faces[i + 2]]
		var best := -1.0
		var a := Vector2.ZERO
		var b := Vector2.ZERO
		for j in 3:
			var p := Vector2(v[j].x, v[j].z)
			var q := Vector2(v[(j + 1) % 3].x, v[(j + 1) % 3].z)
			if p.distance_to(q) > best:
				best = p.distance_to(q)
				a = p
				b = q
		var y0 := minf(v[0].y, minf(v[1].y, v[2].y))
		var ga := _ground(a)
		var gb := _ground(b)
		if high_skip and y0 > (ga + gb) * 0.5 + BAND_TOP + 0.5:
			continue  # an LoD2 wall's upper triangle: over any car on the ground
		var key := "%d,%d,%d,%d" % [roundi(minf(a.x, b.x) * 20), roundi(minf(a.y, b.y) * 20), roundi(maxf(a.x, b.x) * 20), roundi(maxf(a.y, b.y) * 20)]
		if seen.has(key):
			continue
		seen[key] = true
		out.append([a, b, y0, ga, gb])
	return out


func _plan_mid(faces: PackedVector3Array) -> Vector2:
	var c := Vector3.ZERO
	for v in faces:
		c += v
	c /= faces.size()
	return Vector2(c.x, c.z)


func _plan_length(faces: PackedVector3Array) -> float:
	var total := 0.0
	for seg: Array in _foot(faces):
		total += (seg[0] as Vector2).distance_to(seg[1])
	return total


func _find(kind: String, what: StringName, at: Vector2, metres: float, detail: String) -> void:
	var why := "counted only: a stretch under an overhang is drawn over the car, not beside it" if kind == "O" else ""
	for a: Array in ALLOW:
		if a[0] == kind and StringName(a[1]) == what and (float(a[2]) == 0.0 or metres <= float(a[2])):
			why = a[3]
			break
	findings.append([kind, what, at.x, at.y, metres, detail, why])


func _finish() -> void:
	var by_kind := {}
	var allowed := {}
	var open: Array = []
	for f: Array in findings:
		var k := "%s %s" % [f[0], f[1]]
		if f[6] == "":
			by_kind[k] = int(by_kind.get(k, 0)) + 1
			open.append(f)
		else:
			allowed[k] = int(allowed.get(k, 0)) + 1
	var names := per.keys()
	names.sort()
	var faces := 0
	var notes := 0
	for cls in names:
		var r: Array = per[cls]
		notes += int(r[0])
		faces += int(r[1])
		print("  %-14s %6d colliders %7d faces, plan test %7d samples, %5d bare, %4d failing, %5d under an overhang, %5d bare out of reach" % [cls, r[0], r[1], r[2], r[3], r[4], r[5], r[6]])
	var pk := pockets.keys()
	pk.sort()
	var pl := PackedStringArray()
	for k in pk:
		pl.append("%s %d" % [k, pockets[k]])
	print("  pockets: " + ", ".join(pl))
	print("  hard and drawn 0.3-0.8 m (R2 wants 0.8 m; later steps): %s" % [low_hard])
	print("  soft (step 7, no collider: soft_things.gd breaks them), [segments, faces] per class: %s" % [soft])
	print("  'same' sites taken at their word: %d%s" % [skipped_same, "" if test_all else " (--all tests them)"])
	var gone := PackedStringArray()
	for key in keys:
		for k: Array in known.get("%d,%d" % [key.x, key.y], []):
			if not k[2]:
				gone.append(k[3])
	print("  drive-through (T): the car reached %d places of 1 m2; known and closed now, take them out of %s: %s" % [
			driven, KNOWN.get_file(), ", ".join(gone) if not gone.is_empty() else "none"])
	for k in allowed:
		print("  allowed %s: %d" % [k, allowed[k]])
	if not review.is_empty():
		DirAccess.make_dir_recursive_absolute(review)
		var f := FileAccess.open(review.path_join("pockets.tsv"), FileAccess.WRITE)
		f.store_string("\n".join(pocket_rows) + "\n")
		f.close()
		var g := FileAccess.open(review.path_join("findings.tsv"), FileAccess.WRITE)
		g.store_line("kind\tclass\tx\tz\tm\tdetail\tallowed")
		for fd: Array in findings:
			g.store_line("%s\t%s\t%.1f\t%.1f\t%.1f\t%s\t%s" % [fd[0], fd[1], fd[2], fd[3], fd[4], fd[5], fd[6]])
		g.close()
		var h := FileAccess.open(review.path_join("through.tsv"), FileAccess.WRITE)
		h.store_string("\n".join(through_rows) + "\n")
		h.close()
		print("  review files in %s" % review)
	open.sort_custom(func(x: Array, y: Array) -> bool: return float(x[4]) > float(y[4]))
	for f: Array in open.slice(0, 40 if verbose else 15):
		print("  FINDING %s %s at --at=%.0f,%.0f: %.1f m, %s" % [f[0], f[1], f[2], f[3], f[4], f[5]])
	runtime.free()
	for p in problems:
		print("  PROBLEM " + p)
	if open.is_empty() and problems.is_empty():
		print("check_colliders: OK (%d sectors, %d colliders, %d faces in %d classes; %d findings allowed by rule; %d ms)" % [
				keys.size(), notes, faces, names.size(), findings.size(), Time.get_ticks_msec() - _t0])
		quit(0)
	else:
		print("check_colliders: %d findings (%s), %d problems" % [open.size(), by_kind, problems.size()])
		quit(1)
