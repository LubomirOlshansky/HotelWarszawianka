extends Node3D
## Builds the city: terrain, parks, paths, roads with lane markings and tram
## rails laid over it, GUGiK LoD2 buildings (plus OpenStreetMap extrusions where
## LoD2 has nothing), trees, the collision the car drives against, and a grid of
## roof heights the helicopter flies over.

# Godot treats clockwise triangles as front faces, so a front face's
# (b - a) x (c - a) points away from the viewer.
const CLOCKWISE_FRONT := true
const BlockCity := preload("res://scripts/block_city.gd")
const Tiers := preload("res://scripts/tiers.gd")
const FacadeKit := preload("res://scripts/facade_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Neon := preload("res://scripts/neon_signs.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const CityMaps := preload("res://scripts/city_maps.gd")
## Loop 2c: the parked cars' mesh and paints come from the vehicles' models (one source).
const Models := preload("res://scripts/models.gd")
const FurnitureModels := preload("res://scripts/furniture_models.gd")
const RoadPosts := preload("res://scripts/road_posts.gd")
const TreeRoom := preload("res://scripts/tree_room.gd")
const PropRoom := preload("res://scripts/prop_room.gd")
var _posts := RoadPosts.Layout.new()
const FURNITURE_KINDS := ["lamp.led.single", "sign.d6"]
const FURNITURE_KEYS := ["furniture_kinds", "furniture", "furniture_heads", "furniture_suppressed",
		"furniture_signs", "furniture_payloads"]
const Tamka := preload("res://scripts/tamka.gd")
const PowisleHouses := preload("res://scripts/powisle_houses.gd")
const Trains := preload("res://scripts/trains.gd")
const RailCut := preload("res://scripts/rail_cut.gd")
const RailYard := preload("res://scripts/rail_yard.gd")
const StationLines := preload("res://scripts/station_lines.gd")
const SmallBuildings := preload("res://scripts/small_buildings.gd")
const MapEdge := preload("res://scripts/map_edge.gd")
const EdgeRoadworks := preload("res://scripts/edge_roadworks.gd")
## The city objects plan, step 1: the solid classes every collider face is filed under (`_solid`).
const Solidity := preload("res://scripts/solidity.gd")
## Step 2: the wall builder (walls, fences, hedges, rails, guard rails; their looks are the
## palette's barrier types). One per map (`barriers`).
const CityBarriers := preload("res://scripts/city_barriers.gd")
## W4 of the walls look: the panels' numbers and rows texture, and their MultiMesh buffers.
const PanelRule := preload("res://scripts/panel_rule.gd")
const BarrierCull := preload("res://scripts/barrier_cull.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
## W9 of the walls look: the marks on walls (graffiti, stains, ivy, slogans, banners) and their atlas.
const WallMarks := preload("res://scripts/wall_marks.gd")
const StreetAds := preload("res://scripts/street_ads.gd")
## Pasaż Wiecha's white Y masts stand in place of the map's lamps there (first_scene.gd PASAZ).
const FirstScene := preload("res://scripts/first_scene.gd")
const PalaceBasins := preload("res://scripts/palace_basins.gd")
## A chain front stands on the pavement this far out from its wall (m).
const CHAIN_FOOT := 1.5


## The chain stores' fronts (chain-shops plan v2, 2026-12-20): the kit and the store table.
const FrontKit := preload("res://scripts/front_kit.gd")
const ChainCatalogue := preload("res://scripts/chain_catalogue.gd")
const CHAIN_STORES := "res://data/chain_stores.json"
## Tile size for instanced things (trees, lamps, parked cars). Loop 2b: 512 m (was 256): one
## MultiMesh is one draw call, and the iPhone pays per draw call, not per instance.
const INSTANCE_TILE := 512.0
## A batch of more than this many triangles in a sector is cut in four (INSTANCE_CELL m cells), so
## the trees, lamps and parked cars outside the view and its shadows stay out of the frame
## (2026-12-22, graphics.md "Tiles"); a lighter one isn't worth the draw calls.
const INSTANCE_CELL := 256.0
const INSTANCE_SPLIT := 5000
## Loop 2b: things under a metre tall (benches, bins, bike racks) cast no sun shadow (a few
## texels at most) and hide when the view is wider than FINE_VIEW metres, where
## they are under two pixels: the group "fine_detail".
const FINE_GROUP := "fine_detail"
const FINE_VIEW := 170.0
const INSTANCE_PAD := 20.0  # stored on every tile, including prebuilt sectors
## Separate persistent groups for the three decorative batches, in increasing detail.
## Chopin benches and storefronts follow only FINE_GROUP, including on prebuilt sectors.
const STREET_GROUPS: Array[StringName] = [&"ordinary_benches", &"bike_racks", &"bins"]
## Static ordinary benches only. Keep the nearest distance to the next
## threshold so motion inside that radius costs no walk over loaded batches.
var _bench_bounds: Dictionary[MultiMeshInstance3D, AABB] = {}
var _bench_far: Dictionary[MultiMeshInstance3D, bool] = {}
var _bench_at := Vector3.INF
var _bench_range := 0.0
var _bench_safe := INF
var _fine_shown := true
var _street_detail := STREET_GROUPS.size()
var _hide_trees := false
var _hide_props := false
var _no_small_casters := false
var _no_casters := false
## Loop 2b: lamps, signals, parked cars, advertising columns and shelters: they cast sun shadows
## on High only (main.gd QUALITY); the group "small_casters".
const SMALL_CASTERS := "small_casters"

## Landmarks 0.3 (2026-10-31): the site key of `--solo=KEY` (main.gd); while set, a run builds
## that landmark alone (no ground, roads, buildings, trees or props) for the judge's unlit and
## silhouette shots. Static, because the streamer makes the builder. Runtime path only.
static var solo_site := ""
## Direction of the Śródmieście street grid (Marszałkowska), for paving on open areas.
const CITY_GRID := Vector2(0.342, 0.940)
## Ground-shader layer ids (UV.y).
const L_GROUND := 0.0
const L_GREEN := 1.0
const L_PLAZA := 2.0
const L_WATER := 3.0
const L_FOOT := 4.0
const L_CYCLE := 5.0
const L_ROAD := 6.0
const L_MARK := 7.0
const L_RAIL := 8.0
const L_BALLAST := 9.0
const L_STEPS := 10.0
const L_FLOWERS := 11.0
const L_DIRT := 12.0
const L_PLAY := 13.0
const L_ISLAND := 14.0
const L_GRAVEL := 15.0
## Loop 3b-2: dry sand (beaches, sandbars), the wet band of a natural bank or a sandbar's rim
## (its colour from the vertex: sand or earth) and the foam line on the waterline.
const L_SAND := 16.0
const L_WET := 17.0
const L_FOAM := 18.0
## Loop 3b-2: the tram bed's concrete track slabs (joints across it every 3 m).
const L_TRAMBED := 19.0
## First-scene item 5 (2026-11-02): the tactile warning pads where a crossing meets a kerb.
const L_TACTILE := 20.0
## Smooth roads loop 7 (F's ChatGPT target, 2026-11-05): a tram track's sleepers on its own bed.
const L_SLEEPERS := 21.0
## Asphalt lots and their accepted bays share the ground mesh and asphalt shading.
const L_LOT := 22.0
const L_LOT_BAY := 23.0
## A lane's worn wheel tracks and the dirt by the kerb (tools/road_layers.py): strips of the road's own
## asphalt that the shader darkens by the distance from their middle (UV2.y).
const L_TRACK := 24.0
const L_GUTTER := 25.0
const LOTS_FILE := "res://map/lots.json"
const GROUND_POC_FILE := "res://data/ground_poc.json"
const GROUND_CLASSES_FILE := "res://data/ground_classes.json"
const PHOTO_GROUND_STYLE := {
	"lawn": [L_GREEN, "park"],
	"paving": [L_FOOT, "pavement"],
	"asphalt": [L_LOT, "road"],
	"dirt": [L_DIRT, "photo_dirt"],
}
const BED_HEIGHT := 0.10
const BED_KERB_WIDTH := 0.12

const Y_GROUND := 0.0
const Y_AREA := 0.02
## Each green kind's height over Y_AREA (merging loop 3c): a fixed order where they overlap,
## park under grass under pitch, all under the sand (0.006 and up) and over the plazas (0).
const GREEN_Y := {"park": 0.0035, "grass": 0.004, "pitch": 0.005}
## The stadium's grass embankment (_build_areas) under the plazas (Y_AREA) and over the ground.
const BANK_Y := -0.008
const Y_PATH := 0.04
const Y_ROAD := 0.06
const Y_MARK := 0.08

const COL := {
	"ground": Color("#bdb6a3"),
	# The empty ground's pavement grey (ground.gdshader PAVEMENT; the far proxies draw it).
	"pavement": Color(0.61, 0.63, 0.67),
	"plaza": Color("#d9d1bf"),
	"park": Color("#7fb04f"),
	"grass": Color("#8fbd58"),
	"pitch": Color("#6fa94f"),
	"water": Color("#5ea8d8"),
	"road": Color("#4f535a"),
	"road_minor": Color("#4f535a"),
	# R3 of docs/design/start-area-real.md: Warsaw's footways are light grey concrete, not sand.
	"foot": Color("#dddcd6"),
	"photo_dirt": Color("#a48b6a"),
	"cycle": Color("#c86e5c"),
	"mark": Color("#f4f1e8"),
	"rail": Color("#3d3a37"),
}
const FACADES := ["#e9dcc2", "#d8c6a6", "#cfc4b2", "#e3c993", "#c9b08e", "#b9bec4", "#d9b98f", "#b59c7e", "#e6dccd", "#c98f6b", "#a8a49d", "#d6a77a"]
## RF4 (OsmRoofs): the pitched roofs' districts: aged copper, red sheet metal, ceramic tile.
const PATINA := "#6f9c88"
const RED_SHEET := "#93493b"
const TILE_RED := "#a85a40"
const MDM_REACH := 430.0   ## m from Plac Konstytucji: Marszałkowska's socialist-realist blocks
const ROOFS := ["#8d8882", "#7d726a", "#9b9187", "#72777c", "#857a70"]
## Darker fallback walls for generic towers. The old palette still tints explicit colours
## and supplies the wall-derived roof when no roof colour was mapped.
const TALL_WALLS := ["#3b536b", "#455e74", "#374f67", "#506779"]
const TALL_COLOUR_TINTS := ["#8fb4cb", "#9fbfd2", "#7ea4bd", "#a9c3cf"]
const CANOPY_SUMMER := ["#4e8a3b", "#5d9a44", "#437c36", "#6aa64c", "#5a8f3e"]
## Trees thread (2026-11-15): the far sectors' tree blobs (sector_proxies.gd) in mid-November, the
## near crowns' mix (TREE_LOOK) seen from afar: bare twigs, yellow and russet leaves, a little green.
const CANOPY_NOVEMBER := ["#86694f", "#8a7d6a", "#b39c4a", "#a48a4c", "#775c47", "#c2a23c", "#8e6438", "#7d7a4a"]

## "autumn" or "summer": picks the leaf colours.
var season := "autumn"
var data: Dictionary
## Tree crowns; the game feeds it the car position so crowns can open up around the car.
@export_storage var leaf_material: ShaderMaterial
## Perf thread (2026-11-19): the broadleaf crowns' shared mesh (map/shared/broadleaf.res in the prebuilt
## city: every tile draws this one resource), so `set_tree_detail` can swap its surface at runtime.
## Not stored in index.res: a new dependency there leaves one more of the engine's load tokens at
## exit (TD-22, the boot run's 21; 22 on CI, 2026-11-21); the prebuilt city loads it by path instead.
var broadleaf_mesh: ArrayMesh
const BROADLEAF_RES := "res://map/shared/broadleaf.res"
## The materials the game updates every frame (car position for the see-through hole).
@export_storage var building_material: ShaderMaterial
@export_storage var flat_material: ShaderMaterial
## W4 of the walls look: the light fences' panels (panel.gdshader; `_build_panels`). main.gd sets
## its `holes` from the quality level (tiers.gd panel_holes).
@export_storage var panel_material: ShaderMaterial
## Every material that opens a see-through hole around the car (trees, parked cars, panels).
@export_storage var fade_materials: Array[ShaderMaterial] = []
## The chain stores' fronts' material (chain_front.gdshader): main.gd _update_ghost gives it the
## occlusion ghost's values with the building's (kept in the prebuilt index like fade_materials).
@export_storage var chain_front_material: ShaderMaterial
## The parody ads' one material (street_ads.gd).
@export_storage var street_ads_material: ShaderMaterial
## W9 of the walls look: the walls' slogans and banners (wall_mark.gdshader, `_build_marks`; null under
## classic). main.gd gives it the building material's see-through hole and ghost, so a word goes with
## the wall it is painted on.
@export_storage var marks_material: ShaderMaterial
## F (2026-11-08): the materials of what stands on the ground over a tunnel and goes with the
## tunnel cutaway (tunnel_cut.gdshaderinc): the trees' crowns and trunks, parked cars, the street
## lamps and their halos, the benches and bins. Ground and buildings are set beside them.
@export_storage var cut_materials: Array[ShaderMaterial] = []
## The street-lamp light map's rectangle (tools/bake_lights.py; _warm_at reads it).
@export_storage var light_rect := Vector4(0, 0, 1, 1)
## v0.9: the surface map's rectangle (tools/bake_water.py: distance to the shore, the river's
## flow, what reflects, bridge-deck heights; the ground shader and the post pass read it).
@export_storage var water_rect := Vector4(0, 0, 1, 1)
var _water_triangles := PackedVector3Array()
var _water_indexed := false
## Loop 3d-2b: the AO, lamp-light and surface maps reach the GPU per sector (city_maps.gd): their
## grids, "fine" (the AO and lamp-light maps) and "surface", each x0, z0, metres a texel, 0. The
## whole images stay on the CPU only while sectors are built (map_slices), never in index.res.
@export_storage var map_grids := {}
## Loop 3d-2b: per sector key, how many of its meshes and MultiMeshes tools/bake_city.gd saved as
## files of their own (map/sectors/s_<i>_<j>/<n>.res): the streamer's worker loads them one a
## frame before the sector's scene, so the GPU buffers they make reach the renderer a few a frame.
@export_storage var sector_pieces := {}
## Loop 3d-2b: the loaded sectors' map slices on the GPU (sector_streamer.gd, or main.gd for
## --monolithic: every sector's).
var city_maps: CityMaps
## Loop 3d-2b: the AO and surface maps' files and sizes: a sector's slices are read from them
## (rows of the file), so the whole maps never sit in memory (the lamp-light map's image does,
## for the lamp heads' colours).
var _ao_file := ""
var _ao_size := Vector2i.ZERO
## Green and asphalt bytes on the aligned 2 m grid, for slices and proxy colours.
var _grounds := PackedByteArray()
var _grounds_size := Vector2i.ZERO
const GROUNDS_PX := 2.0
var _water_file := ""
var _water_size := Vector2i.ZERO
## 2026-12-05: the natural banks' runs (beaches, green banks: no wall, the car drives in) and their
## boxes grown by 8 m, kept for the prebuilt game too (index.json's `shore` is the builder's alone):
## natural_bank, beach_spot.
@export_storage var _natural_runs: Array[PackedVector2Array] = []
@export_storage var _natural_boxes: Array[Rect2] = []
## Loop 10a: the surface map's shore distance (its R channel: a quarter metre per step inside
## water, 0 on dry land), one byte per texel, kept on the CPU for the car's water test
## (`shore_distance`); stored zstd-packed so the prebuilt city carries it too (the export
## leaves water.bin out), unpacked on first use.
@export_storage var _shore_zip := PackedByteArray()
@export_storage var _shore_size := Vector2i.ZERO
var _shore := PackedByteArray()
var _light_image: Image
var _resolved_furniture := false
## Lamps the light bake added where OpenStreetMap maps none (the bridges): x, z, yaw.
var _extra_lamps := PackedFloat32Array()
var _lod2_footprints: Array = []
var _tree_room := TreeRoom.new()
## This build's fences, posts, stops and parked cars, for the benches and bins that must keep out of them.
var _prop_room := PropRoom.new()
var _ad_cases: Array = []  # the street_ads.json cases that stand free here (street_ads.gd settle)
## Loop 3c: stored, so the prebuilt index (map/index.res) has the map's rectangle too.
@export_storage var bounds: Rect2
## Map north (2026-10-31): the parts of `bounds` that are not map (centrum.json `outside`; today
## the north-east corner, east of the extension to Rondo Radosława and Arkadia). Each holds a
## corner of `bounds` (tools/map_shape.py, the bakes' twin of in_map, map_outline, clip_to_map).
@export_storage var outside: Array[Rect2] = []
## The city objects plan, step 1: the collider's faces (three vertices each) by solid class
## ({StringName: PackedVector3Array}, a class of solidity.gd), filled through `_solid`.
var _solids := {}
## The Christmas set (landmarks.gd XMAS_SITES): its own meshes, `SolidXmas_<class>` bodies and signs, all in
## this persistent group, so `show_xmas` takes them away and puts them back on both city paths.
const XMAS_SET := &"xmas_set"
const XMAS_BODY := "SolidXmas_"
## Whether the set stands now (weather.gd `xmas`): the life round it (skaters, shoppers, the crowd at
## the tree) reads it here. A city is built with it.
var xmas_shown := true
## Roof-grid cells the set covers: [roof height with it, without it, the tap grid's id with it, without it].
@export_storage var _xmas_cells: Dictionary = {}
var _xmas_solids := {}
var _xmas_on := false          # the set is being built now
var _xmas_scratch := {}        # `_xmas_cells` of the build at hand
var _xmas_under := PackedFloat32Array()  # the roof grid set aside while the set is built
## The city objects plan, step 4 (rule R2, game/tools/check_colliders.gd): when the check sets
## `note_solids`, every `_solid` call is kept in `solid_notes` as [class, faces, drawn, ground] (the
## faces as given, the call site's hint about its drawing: `_solid`; the ground under each
## vertex as the build read it), so the check can hold each
## collider against what is drawn there. Off in the game and the bakes: nothing is kept, and the
## faces are the same either way.
var note_solids := false
var solid_notes: Array = []
## Step 4, the check only: a sector build keeps the triangles of this many 256 m tiles round its
## own 2 x 2 (chunked_surface.gd `only`), so a drawing that crosses the sector's border is there
## whole beside the collider faces the sector keeps. 0 in the game.
var note_reach := 0

## Terrain heights in metres relative to the bake's base height; empty means a flat world.
@export_storage var _terrain: Dictionary = {}
@export_storage var _t_h := PackedFloat32Array()
## While the flat layers are built, triangles are subdivided and laid onto the
## ground. The value is the depth bias (metres towards the camera) that keeps a
## layer above the one under it; -1 means "not draping".
var _drape_bias := -1.0
## Ground-shader layer id written to UV.y (see ground.gdshader) and the second UV:
## along/across metres for paths and roads (paving runs with the street), the
## building style seed and wall top for facades.
var _layer := 0.0
var _axis := Vector2.ZERO
var _axis_origin := Vector2.ZERO
## The street.y of a strip's centre line, taken off its UV2 (the ballast's, `_strip`).
var _across0 := 0.0
## The ballast's street.x shift: street.x is the distance run along the track (from `_along_start`
## at the polyline's first point), not each segment's own world projection, so the sleepers keep
## their 0.65 m step over a bend and across a join (Powiśle reel 2026-12-10: they jumped there).
var _along0 := 0.0
var _along_start := 0.0
var _uv2 := Vector2.ZERO
## Bridge decks (tools/bake_roads.py): pieces with a height every few metres, one per
## bridge road, footway, tram track or railway, in groups (one structure each). Each
## piece: pts, cum (metres along), h, l/r (corridor left/right of its line), g (group),
## k (road, path, tram, rail), o (per point: 1 = left side outer, 2 = right side outer),
## box (bounds, for quick rejection).
@export_storage var _decks: Array[Dictionary] = []
## Loop 3d-1: per deck piece, 1 if its start meets another piece's end of the same deck, 2 its
## end (a joint: no ramp foot there; the outside of its bend is a seam, `_make_seams`); made with
## the cells.
@export_storage var _deck_joints := PackedByteArray()
## Loop 3a (R1): the approaches of the bridges (tools/bake_roads.py `fills`: abutments,
## embankments, the ways onto a bridge where the 10 m terrain grid blurs the abutment into a
## slope): pieces like the decks' (pts, cum, h, l, r) that correct the ground under their
## corridor, so the road, its markings, the lanes and the car there sit on the solved
## profile instead of the blur. `terrain_height` includes them; the ground mesh does not.
@export_storage var _fills: Array[Dictionary] = []
## Fill segments per FILL_CELL cell (cell key -> piece << 12 | segment), built on load.
@export_storage var _fill_cells := {}
## Covered street fills (tools/rail_covers.py): a paved top over the preserved railway floor.
@export_storage var _street_plates: Array[Dictionary] = []
@export_storage var _plate_boxes: Array[Rect2] = []  # their outlines' boxes, in the same order
var _no_aprons := PackedInt32Array()
## Loop 3b: the aprons (tools/bake_structures.py `aprons`: where a deck's or tunnel's end meets
## the ground, the ground blends from the end's flat height to the terrain): per apron x0, z0,
## the unit direction, the length, the end's height, left and right reach, the inside part's
## length; and per cell.
@export_storage var _aprons: Array[PackedFloat32Array] = []
## An apron (of a map baked without `i`) starts this far inside the structure's end (the ground
## held under it there).
const APRON_IN := 4.0
## Map round 2 (D5): an apron fades out over this past its corridor's sides.
const APRON_TAPER := 3.0
@export_storage var _apron_cells := {}
const FILL_CELL := 16.0
## Loop 3a (R4): tunnel pieces (tools/bake_roads.py `tunnels`): pts, h, g (one tunnel each).
## Only their heights are used so far (the lane graph's tunnel edges); loop 3b builds them.
@export_storage var _tunnels: Array[Dictionary] = []
## While a flat layer is built: the deck group it lies on (-1: the terrain).
var _dk := -1
## Loop 3b: ...or the tunnel it lies in (-1: none).
var _tn := -1
var _has_lod2 := false
## Building tops on a grid of ROOF_CELL squares (NO_ROOF in the open), so the
## helicopter can treat buildings as solid without a physics query per frame.
const ROOF_CELL := 4.0
const NO_ROOF := -1000.0
@export_storage var _roof := PackedFloat32Array()
@export_storage var _roof_x0 := 0.0
@export_storage var _roof_z0 := 0.0
@export_storage var _roof_nx := 0
@export_storage var _roof_nz := 0
## The see-through gate's tree crowns (F 2026-12-19, `_mark_crowns`): two bytes per roof-grid cell, the
## lowest crown base and the highest crown top over it, in CROWN_STEP m from CROWN_Y0 (0: no crown).
## The map's ground runs about -24 to 19 m and crowns reach 47 m over it, inside the 127 m a byte holds.
## 3 MB for the whole map (1.5 M cells), which a float grid would make 12.
const CROWN_Y0 := -40.0
const CROWN_STEP := 0.5
const CROWN_REACH := 0.8
@export_storage var _crown := PackedByteArray()
## v0.8 landmarks (landmarks.gd): what each one's info card says, and which landmark
## (1-based, 0 for none) covers each roof-grid cell, for tapping.
@export_storage var landmark_info: Array[Dictionary] = []
@export_storage var _pick := PackedByteArray()  # a 16-bit id per cell, two bytes each (landmarks.gd pick_grid)
## The loading fix (2026-10-31): what colour tops each roof-grid cell, for the proxies
## (sector_proxies.gd), from the same buildings the sectors are built from: the roof's colour where
## a roof gives the cell its height (RGBA8, 0 for none), and the colour of a wall standing in it.
## Recorded only while `proxy_colours` is on (tools/bake_city.gd, or the runtime path when it makes
## the proxies itself): not saved, not in the exported game.
var proxy_colours := false
var roof_rgba := PackedInt32Array()
var wall_rgba := PackedInt32Array()
var _scratch_rgba := PackedInt32Array()
var _scratch_wall := PackedInt32Array()

# --- Loop 3c: sectors -------------------------------------------------------------------
## The city in 512 m sectors (docs/DEMO.md 2.4): tools/bake_sectors.py splits the map data
## into map/index.json (the whole map's: lane graph, decks, tunnels, points of interest...)
## and map/sectors/<i>_<j>.json (each sector's features, a border-crossing one in both);
## `build_sector` builds one sector from its file and keeps only the triangles, instances
## and collider faces whose centre lies in it, so the sectors together are what `build`
## makes in one go (tools/check_streaming.gd compares them). sector_streamer.gd loads them.
const SECTOR := 512.0
const SECTOR_DIR := "res://map/sectors/"
## The split's margin (tools/bake_sectors.py MARGIN): a sector's file holds what lies this
## close to it, so what it builds may reach this far (the landmarks and bridges it builds).
const SECTOR_MARGIN := 48.0
## The game's data for the whole map (index.json: what traffic, missions, the minimap read),
## kept in the prebuilt index (map/index.res) so the exported game needs no JSON.
@export_storage var index_data: Dictionary = {}
## Per sector key: Vector2(lowest ground - 15 m, highest roof or treetop), for the streamer's
## view test (a tall tower in a sector off the view's ground can still stand in the view).
@export_storage var sector_heights: Dictionary = {}
## Loop 3d-2b: per sector key, its highest ground (the far level: a sector whose ground and low
## buildings are out of the view, only its towers in it).
@export_storage var sector_ground: Dictionary = {}
## While one sector is built: it, its square, the square grown by the split's margin, its
## 2 x 2 tiles, and the roof grid its buildings mark (merged into _roof for its own cells).
var _in_sector := false
var _sector := Vector2i.ZERO
var _sector_rect := Rect2()
var _near := Rect2()
var _scratch_roof := PackedFloat32Array()
## The node the builder's meshes and bodies go under: this one, or the sector being built.
var _out: Node3D
## Whether a sector's build writes its cells of the roof and picking grids (build_sector).
var _merge := true
## `--solo=KEY` of a kept skin (SKINS): its skin, while _build_lod2 builds only its buildings.
var _solo_skin: Dictionary = {}
## The landmark sites, found once from the index (the streamed city).
var _marks
## The city objects plan, step 2: the wall builder (city_barriers.gd), which draws the walls,
## fences, hedges, rails and guard rails into the building surface through this map.
var barriers = CityBarriers.new(self)
## The water's edge runs over the whole map, found once (the streamed city): [poly, side, kind, box].
var _global_shore: Array = []
## The terrain grid's smooth normals, found once.
var _gn := PackedVector3Array()
## Materials and meshes every sector shares (trees, lamps, signals, parked cars, props,
## halos, neon), made once: one per city, never one per sector.
var _shared := {}
## The placed rows of game/data/chain_stores.json (tools/chain_stores.py), read once on the main
## thread at setup (`_load_chain_stores`): a sector built on the streamer's worker only reads them.
var _chain_stores: Array = []


func build(path: String, building_mat: ShaderMaterial, flat_mat: ShaderMaterial) -> Dictionary:
	_out = self
	# The monolithic diagnostic reads the same layer that the splitter files by support.
	var whole: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_setup(whole, building_mat, flat_mat)
	_check_furniture(false)
	# Streamed builds get the same filtered lots through their sector JSON.
	if FileAccess.file_exists(LOTS_FILE):
		var lot_bake: Variant = JSON.parse_string(FileAccess.get_file_as_string(LOTS_FILE))
		if lot_bake is Dictionary:
			data["lots"] = lot_bake["lots"]
			_append_kerb_cuts(lot_bake.get("lot_entries", []))
			var pits: Array = []
			for pit: Array in lot_bake.get("tree_pits", []):
				pits.append_array(pit)
			data["tree_pits"] = pits
			_apply_lot_edits(data["lots"], lot_bake.get("tree_edits", []))
		elif lot_bake is Array:
			data["lots"] = lot_bake
			_apply_lot_edits(lot_bake)
	_freeze_heights()
	_soft_cars = PackedFloat64Array()
	_soft_guard = PackedFloat64Array()
	# v0.8: the landmarks replace whatever LoD2 or OpenStreetMap lump stood in their place.
	var marks := Landmarks.new(self, data)
	_marks = marks
	landmark_info = marks.info
	_load_chain_stores()   # the whole city (--monolithic, check_streaming's reference) has the chain fronts too
	_build_parts(marks, false)
	_keep_xmas_cells(marks.pick_grid())
	_build_collision()
	_index_raised()
	# Step 7: the whole city's soft lines (soft_things.gd reads them from here with --monolithic).
	var soft: Dictionary = barriers.soft_data()
	if not soft.is_empty():
		set_meta(&"soft", soft)
		_soft_bodies(self, soft)  # TD-26: and their hard colliders, on (the fences are hard by default)
	# Step 8a: the whole city's parked cars (pushed, soft_things.gd).
	var cars := soft_cars_data()
	if not cars.is_empty():
		set_meta(&"soft_cars", cars)
	# ADR-0036: the whole city's street-lamp heads for the wet streaks.
	if not _wet_lamps.is_empty():
		set_meta(&"wet_lamps", _wet_lamps)
	if Tiers.blocks:
		BlockCity.convert(self, building_material)
	return data


static func _has_furniture(records: Dictionary) -> bool:
	for key: String in FURNITURE_KEYS:
		if records.has(key):
			return true
	return false


static func _flat_furniture(rows: Variant, stride: int) -> bool:
	if not rows is Array or rows.size() % stride != 0:
		return false
	for value: Variant in rows:
		if (not value is float and not value is int) or not is_finite(float(value)):
			return false
	return true


static func valid_furniture_signs(records: Dictionary) -> bool:
	var kinds: Variant = records.get("furniture_kinds")
	if not kinds is Dictionary or kinds.get("version") != 1 or kinds.get("ids") != FURNITURE_KINDS:
		return false
	var signs: Variant = records.get("furniture_signs")
	if not _flat_furniture(signs, 7) or records.get("furniture_payloads") != [{"code": "D-6"}]:
		return false
	for i in range(0, signs.size(), 7):
		if signs[i + 3] != 1 or signs[i + 4] != 0 or signs[i + 5] != -1 or signs[i + 6] != 0:
			return false
	return true


static func _valid_furniture_supports(records: Dictionary) -> bool:
	var lamps: Variant = records.get("furniture", [])
	var heads: Variant = records.get("furniture_heads", [])
	var drops: Variant = records.get("furniture_suppressed", [])
	if not _flat_furniture(lamps, 7) or not _flat_furniture(heads, 6) or not _flat_furniture(drops, 2):
		return false
	if lamps.size() * 6 != heads.size() * 7:
		return false
	var sockets := {}
	for i in range(0, lamps.size(), 7):
		var id: float = lamps[i + 6]
		if lamps[i + 3] != 0 or lamps[i + 4] != 0 or lamps[i + 5] != -1 \
				or id < 0 or id != floorf(id) or sockets.has(id):
			return false
		var basis := Basis(Vector3.UP, lamps[i + 2])
		sockets[id] = Vector3(lamps[i], 0.0, lamps[i + 1]) + basis * FurnitureModels.LED_SINGLE_HEAD
	var seen := {}
	for i in range(0, heads.size(), 6):
		var id: float = heads[i + 4]
		var actual := Vector3(heads[i], heads[i + 2], heads[i + 1])
		if heads[i + 3] != 0 or heads[i + 5] != 0 or seen.has(id) or not sockets.has(id) \
				or actual.distance_to(sockets[id]) > 0.002:
			return false
		seen[id] = true
	var legacy := {}
	var mapped: Array = records.get("lamps", [])
	for i in range(0, mapped.size(), 2):
		legacy[Vector2(mapped[i], mapped[i + 1])] = true
	for i in range(0, drops.size(), 2):
		if not legacy.erase(Vector2(drops[i], drops[i + 1])):
			return false
	return true


static func _legacy_furniture(records: Dictionary) -> void:
	for key: String in FURNITURE_KEYS:
		records.erase(key)


func _check_furniture(streamed: bool) -> void:
	if not _has_furniture(data):
		return
	var has_supports := data.has("furniture") and data.has("furniture_heads") and data.has("furniture_suppressed")
	var complete := has_supports if not streamed else not (data.has("furniture")
			or data.has("furniture_heads") or data.has("furniture_suppressed"))
	if complete and valid_furniture_signs(data) and _valid_furniture_supports(data) and _light_image != null:
		_resolved_furniture = true
		return
	push_error("map: invalid pilot furniture or lights.bin; using legacy furniture (rebuild the map and split)")
	_legacy_furniture(data)


## The diagnostic monolithic build starts from centrum.json. Streamed builds
## already have these source-row edits applied by tools/bake_sectors.py.
func _apply_lot_edits(lots: Array, edits: Array = []) -> void:
	var tree_edits := {}
	var car_drops := {}
	var car_moves := {}
	for lot: Dictionary in lots:
		for edit: Array in lot.get("t", []):
			tree_edits[int(edit[0])] = edit
		for row: Variant in lot.get("c", []):
			car_drops[int(row)] = true
		for edit: Array in lot.get("cm", []):
			car_moves[int(edit[0])] = edit
	for edit: Array in edits:
		tree_edits[int(edit[0])] = edit
	if not car_drops.is_empty() or not car_moves.is_empty():
		var cars: Array = data.get("parked", [])
		var kept: Array = []
		for i in range(0, cars.size(), 4):
			var row := i / 4
			if car_drops.has(row):
				continue
			if car_moves.has(row):
				var edit: Array = car_moves[row]
				kept.append_array([edit[1], edit[2], edit[3], cars[i + 3]])
			else:
				kept.append_array(cars.slice(i, i + 4))
		data["parked"] = kept
	if not tree_edits.is_empty():
		var trees: Array = data.get("trees3d", [])
		var crowns: Array = data.get("trees3d_crown", [])
		var kinds: Array = data.get("trees3d_kind", [])
		var kept_trees: Array = []
		var kept_crowns: Array = []
		var kept_kinds: Array = []
		for i in range(0, trees.size(), 6):
			var row := i / 6
			var tree := trees.slice(i, i + 6)
			if tree_edits.has(row):
				var edit: Array = tree_edits[row]
				if edit.size() == 1:
					continue
				tree[0] = edit[1]
				tree[1] = edit[2]
			kept_trees.append_array(tree)
			if row < crowns.size():
				kept_crowns.append(crowns[row])
			if row < kinds.size():
				kept_kinds.append(kinds[row])
		data["trees3d"] = kept_trees
		data["trees3d_crown"] = kept_crowns
		data["trees3d_kind"] = kept_kinds


## Loop 3c: the streamed city's global part (both city paths): what `build` sets up first,
## then what every sector build shares: the landmark sites and their info cards (from the
## index's `site_parts`), the water's edge, the kerbs and islands the car feels, the shared
## materials and meshes, and the walls at the map's edge.
func setup_streamed(index: Dictionary, building_mat: ShaderMaterial, flat_mat: ShaderMaterial) -> void:
	_out = self
	_setup(index, building_mat, flat_mat)
	_check_furniture(true)
	index_data = index
	# `areas`: the lawns of the University Library's roof garden (landmarks.gd _find_buw);
	# `platforms`: Powiśle's canopies stand on its platforms (landmarks.gd _find_powisle).
	# `kladka`: the footbridge's layout (tools/kladka.py; landmarks/kladka.gd).
	_marks = Landmarks.new(self, {"landmarks": index.get("landmarks", []), "towers": index.get("towers", []),
			"buildings": index.get("site_parts", []), "areas": index.get("areas", []),
			"platforms": index.get("platforms", []), "kladka": index.get("kladka", {}),
			"steps": index.get("steps_wide", [])})
	landmark_info = _marks.info
	_pick.resize(_roof_nx * _roof_nz * 2)
	_pick.fill(0)
	_index_decks()
	_freeze_heights()
	_ground_normals()
	_global_shore = _find_shore_lines()
	_natural_runs.clear()
	_natural_boxes.clear()
	for line in _global_shore:
		if int(line[2]) != 0:
			_natural_runs.append(line[0])
			_natural_boxes.append(_poly_box(line[0]).grow(8.0))
	_index_raised()
	_make_shared()
	_load_chain_stores()
	# The walls look's switch-on (2026-12-05): every sector build asks GpuQuirks.panels() (city_barriers.gd
	# build_barriers, under the default look panels), and its first answer reads the adapter's name from
	# the RenderingServer, a call that waits for the main thread. Read here, on the main thread, before the
	# streamer's worker builds a sector (check_worker_build: the worker's build of s_-3_0 hung without it).
	GpuQuirks.lite()
	_build_edge_walls()
	var edge: Node3D = MapEdge.build(self)
	if edge != null:
		add_child(edge)
	# 2026-11-02: roadworks close every road that leaves the map (edge_roadworks.gd).
	var works: Node3D = EdgeRoadworks.build(self)
	if works != null:
		add_child(works)


## TD-31 PR 3 (docs/design/heights.md 4.3, 4.5): the seams. The bake lays a bridge's road, tram and
## footway as separate pieces (decks, and fills on the approaches) with open strips between them, up
## to ~4.5 m, and end to end where a deck hands over to its approach or the next piece; the drawn deck
## runs whole across them, but the heights did not, and the car fell through (7cab93e4: 1,848 points
## at 0.5 m on the viaducts; PT-41's 15 cm slit; Most Świętokrzyski's joint). Until now `drive_height`
## searched for the far side on every read (STRIP, FILL_SEAM, DECK_JOINT_SLACK: deleted). Here every such strip
## is found once at setup (`_seam_from`: a level within SEAM_STEP of the edge's lies at most
## SEAM_REACH out, and from a side the ground between is more than SEAM_DROP under it) and kept as a
## quad of heights: height only, never drawn and never a collider, read by `_drive_level` beside the
## decks, and saved in the prebuilt index (docs/design/heights.md 4.6).
const SEAM_REACH := 4.5
const SEAM_STEP := 1.2
## A side's seam needs the ground right past it more than this under it (the walk's FALL is 1 m;
## Most Poniatowskiego's approaches leave slits over 1.1 and 1.75 m drops that FILL_SEAM held), and
## its far level at least half this over that ground.
const SEAM_DROP := 0.5
## Edge samples this far apart along a piece; each seam quad is this wide along the edge (+ overlap).
const SEAM_ALONG := 1.0
const SEAM_OVERLAP := 0.15
const SEAM_CELL := 4.0
## The march out from an edge: fine first (PT-41's slit is 0.15 m; deck 14 at Andersa hands over to
## its approach's fill across a 1 cm crack), then 0.25 m.
const SEAM_OUT: Array[float] = [0.002, 0.02, 0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5,
		2.75, 3.0, 3.25, 3.5, 3.75, 4.0, 4.25, 4.5]
## 12 floats a seam: four corners (x, z, h), the first two on the edge it starts from.
@export_storage var _seams := PackedFloat32Array()
@export_storage var _seam_cells := {}


func _make_seams() -> void:
	_seams = PackedFloat32Array()
	_seam_cells = {}
	_seam_pieces.clear()
	_seam_fill_of = PackedInt32Array()
	for d: Dictionary in _decks:
		_seam_pieces.append(d)
		_seam_fill_of.append(-1)
	for fi in _fills.size():
		if not bool(_fills[fi]["s"]):
			_seam_pieces.append(_fills[fi])  # an approach: it raises the ground to its profile (PT-41's slits)
			_seam_fill_of.append(fi)
	# Every piece on its own worker (the readers only read: every other store is frozen by now), each
	# into its own list, joined in piece order: the same seams on any number of cores.
	_seam_out.clear()
	_seam_out.resize(_seam_pieces.size())
	var task := WorkerThreadPool.add_group_task(_seam_piece, _seam_pieces.size(), -1, true, "TD-31 seams")
	WorkerThreadPool.wait_for_group_task_completion(task)
	for quads: PackedFloat32Array in _seam_out:
		for o in range(0, quads.size(), 12):
			_add_seam([Vector2(quads[o], quads[o + 1]), Vector2(quads[o + 3], quads[o + 4]),
					Vector2(quads[o + 6], quads[o + 7]), Vector2(quads[o + 9], quads[o + 10])],
					[quads[o + 2], quads[o + 5], quads[o + 8], quads[o + 11]])
	_seam_pieces.clear()
	_seam_out.clear()


var _seam_pieces: Array[Dictionary] = []
var _seam_fill_of := PackedInt32Array()
var _seam_out: Array[PackedFloat32Array] = []


## The seams out of piece pi's sides and ends (a worker task: writes only _seam_out[pi]).
func _seam_piece(pi: int) -> void:
	var d: Dictionary = _seam_pieces[pi]
	var pts: PackedVector2Array = d["pts"]
	var hs: PackedFloat32Array = d["h"]
	var quads := PackedFloat32Array()
	if hs.size() != pts.size() or pts.size() < 2 or d.get("at_grade", false):
		return
	var self_deck := pi if pi < _decks.size() else -1
	var cand: Array[Dictionary] = []
	var cand_k := PackedInt32Array()
	var l := float(d["l"])
	var r := float(d["r"])
	for k in pts.size() - 1:
		var a := pts[k]
		var ab := pts[k + 1] - a
		var seg := ab.length()
		if seg < 0.01:
			continue
		var t := ab / seg
		var n := Vector2(-t.y, t.x)  # the "r" side (lat > 0, as _decks_at measures it)
		_seam_gather(a, pts[k + 1], maxf(l, r), self_deck, _seam_fill_of[pi], cand, cand_k)
		var steps := maxi(1, ceili(seg / SEAM_ALONG))
		for i in steps + 1 if not cand.is_empty() else 0:
			var u := float(i) / steps
			var c := a + ab * u
			var h := lerpf(hs[k], hs[k + 1], u)
			_seam_from(c + n * r, n, t, h, cand, cand_k, quads)
			_seam_from(c - n * l, -n, t, h, cand, cand_k, quads)
		# The ends: across the piece's width, out along its line (a hand-over to the next piece or
		# its approach, and the outside of a bend between two pieces).
		for end in 2:
			if (end == 0 and k != 0) or (end == 1 and k != pts.size() - 2):
				continue
			var e := a if end == 0 else pts[k + 1]
			var he := hs[k] if end == 0 else hs[k + 1]
			var out := -t if end == 0 else t
			var across := maxi(1, ceili((l + r) / SEAM_ALONG))  # evenly, both corners included
			for i in across + 1:
				_seam_from(e + n * lerpf(-l, r, float(i) / across), out, n, he, cand, cand_k, quads, true)
	_seam_out[pi] = quads


## The other pieces' segments near the stretch a..b (from the deck and approach cells within its
## widest half width + SEAM_REACH), gathered once a stretch into cand / cand_k (piece, segment).
func _seam_gather(a: Vector2, b: Vector2, half: float, self_deck: int, self_fill: int,
		cand: Array[Dictionary], cand_k: PackedInt32Array) -> void:
	cand.clear()
	cand_k.clear()
	var pad := half + SEAM_REACH + 1.0
	var lo := a.min(b) - Vector2(pad, pad)
	var hi := a.max(b) + Vector2(pad, pad)
	var seen := {}
	for cz in range(floori(lo.y / DECK_CELL), floori(hi.y / DECK_CELL) + 1):
		for cx in range(floori(lo.x / DECK_CELL), floori(hi.x / DECK_CELL) + 1):
			for code: int in _deck_any.get(Vector2i(cx, cz), PackedInt32Array()):
				if code >> 12 != self_deck and not seen.has(code) and not _decks[code >> 12].get("at_grade", false):
					seen[code] = true
					cand.append(_decks[code >> 12])
					cand_k.append(code & 4095)
	for cz in range(floori(lo.y / FILL_CELL), floori(hi.y / FILL_CELL) + 1):
		for cx in range(floori(lo.x / FILL_CELL), floori(hi.x / FILL_CELL) + 1):
			for code: int in _fill_cells.get((cx + 1024) * 4096 + cz + 1024, PackedInt32Array()):
				var key := code | (1 << 30)
				if code >> 12 != self_fill and not seen.has(key) and not bool(_fills[code >> 12]["s"]):
					seen[key] = true
					cand.append(_fills[code >> 12])
					cand_k.append(code & 4095)


## One seam out from edge point `e` (height h) along `out`, `along` the edge's direction: when the
## level just past the edge drops more than SEAM_DROP and a level within SEAM_STEP of h lies at most
## SEAM_REACH out, a quad from the edge to it (12 floats onto quads). A side looks only where another
## piece near its level lies within reach (`_seam_near`: most sides face open air). An end always
## looks and always joins the first level within SEAM_STEP, even one that seems to meet it: an end
## hands over to the next piece or to ground raised to its level, and the two can leave a crack
## finer than any probe (deck 14 at Andersa: 2 mm between the deck's end and its approach's fill,
## where the car read the ground 3 m down).
func _seam_from(e: Vector2, out: Vector2, along: Vector2, h: float, cand: Array[Dictionary],
		cand_k: PackedInt32Array, quads: PackedFloat32Array, end := false) -> void:
	if not end:
		var near := INF
		var band := SEAM_STEP + SEAM_DROP
		for i in cand.size():
			near = minf(near, _seam_near(cand[i], cand_k[i], e, out, h, band))
		if near > SEAM_REACH:
			return  # no other piece near this level within reach: open air or a level far off
	# From a side, the far level must stand clear of the strip's floor (else it is the floor).
	var floor_up := -INF
	if not end:
		var first := _seam_level(e + out * SEAM_OUT[0], h)
		if first >= h - SEAM_DROP:
			return  # no drop past the side: the next piece overlaps, or the ground meets it
		floor_up = first + SEAM_DROP * 0.5
	for t: float in SEAM_OUT:
		var q := e + out * t
		var lv := _seam_level(q, h)
		if absf(lv - h) <= SEAM_STEP and lv >= floor_up:
			var w := along * (SEAM_ALONG * 0.5 + SEAM_OVERLAP)
			var back := -out * SEAM_OVERLAP  # a little into both pieces: no sliver at either edge
			var f := q + out * SEAM_OVERLAP
			var corners: Array[Vector2] = [e - w + back, e + w + back, f + w, f - w]
			for i in 4:
				quads.append(corners[i].x)
				quads.append(corners[i].y)
				quads.append(h if i < 2 else lv)  # the first two on the edge it starts from
			return


## How far segment k of piece d's corridor side is from e (its line less its wider half width, at
## least 0), INF when its heights are not within `band` of h or it lies behind e (not out along `out`).
static func _seam_near(d: Dictionary, k: int, e: Vector2, out: Vector2, h: float, band: float) -> float:
	var hs: PackedFloat32Array = d["h"]
	var pts: PackedVector2Array = d["pts"]
	if k + 1 >= hs.size() or k + 1 >= pts.size():
		return INF
	if minf(hs[k], hs[k + 1]) - band > h or h > maxf(hs[k], hs[k + 1]) + band:
		return INF
	var c := Geometry2D.get_closest_point_to_segment(e, pts[k], pts[k + 1])
	var w := maxf(float(d["l"]), float(d["r"]))
	if (c - e).dot(out) < -w:
		return INF  # behind the edge: the piece's other side, or a parallel piece beyond it
	return maxf(0.0, c.distance_to(e) - w)


## The level a car at height h would drive at q before any seam (the decks, the ground with its
## approaches, a tunnel's floor): `_drive_level` without the kerbs (islands and medians are indexed
## after the seams on a fresh setup and before them on a stale index's rebuild: the seams must not
## depend on which).
func _seam_level(q: Vector2, h: float) -> float:
	return _drive_level(q.x, q.y, h, false)


func _add_seam(c: Array, hs: Array) -> void:
	var id := _seams.size() / 12
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for i in 4:
		var p: Vector2 = c[i]
		_seams.append(p.x)
		_seams.append(p.y)
		_seams.append(float(hs[i]))
		lo = lo.min(p)
		hi = hi.max(p)
	for cz in range(floori(lo.y / SEAM_CELL), floori(hi.y / SEAM_CELL) + 1):
		for cx in range(floori(lo.x / SEAM_CELL), floori(hi.x / SEAM_CELL) + 1):
			var key := Vector2i(cx, cz)
			var list: PackedInt32Array = _seam_cells.get(key, PackedInt32Array())
			list.append(id)
			_seam_cells[key] = list


## The highest seam at (x, z) no higher than `reach`, or -INF: the quad's two triangles, its height
## across them.
func _seam_at(x: float, z: float, reach: float) -> float:
	if _seam_cells.is_empty():
		return -INF
	var best := -INF
	var p := Vector2(x, z)
	for id: int in _seam_cells.get(Vector2i(floori(x / SEAM_CELL), floori(z / SEAM_CELL)), PackedInt32Array()):
		var o := id * 12
		var c0 := Vector2(_seams[o], _seams[o + 1])
		var c1 := Vector2(_seams[o + 3], _seams[o + 4])
		var c2 := Vector2(_seams[o + 6], _seams[o + 7])
		var c3 := Vector2(_seams[o + 9], _seams[o + 10])
		var h := _tri_height(p, c0, c1, c2, _seams[o + 2], _seams[o + 5], _seams[o + 8])
		if is_nan(h):
			h = _tri_height(p, c0, c2, c3, _seams[o + 2], _seams[o + 8], _seams[o + 11])
		if not is_nan(h) and h <= reach and h > best:
			best = h
	return best


## The height at p of the triangle (a, b, c) with heights (ha, hb, hc), NAN outside it.
static func _tri_height(p: Vector2, a: Vector2, b: Vector2, c: Vector2, ha: float, hb: float, hc: float) -> float:
	var v0 := b - a
	var v1 := c - a
	var v2 := p - a
	var den := v0.x * v1.y - v1.x * v0.y
	if absf(den) < 0.000001:
		return NAN
	var wb := (v2.x * v1.y - v1.x * v2.y) / den
	var wc := (v0.x * v2.y - v2.x * v0.y) / den
	if wb < -0.0001 or wc < -0.0001 or wb + wc > 1.0001:
		return NAN
	return ha + (hb - ha) * wb + (hc - ha) * wc


## TD-31 (docs/design/heights.md 4.2): every height store is made here, at setup, never on first use
## by a reader, and saved in the prebuilt index (@export_storage): the deck cells, joints and feet,
## the sunken floors, the decks over the railway cutting, the drawn ground's fine cells and the
## University Library's garden ring. A reader then only reads, on any thread (the NaN car, #880),
## and the phone loads exactly what the bake made (#824: 685 samples differed when four of these
## were made again on the phone). check_walk's PATHS and bake_city's _same_heights hold it.
func _freeze_heights() -> void:
	if _deck_feet.size() != _decks.size():
		_index_deck_feet()
	_fine_index()
	_library_lookup()
	if not _plat_ready:
		_index_platforms()
	# Last: the seams read the levels through `_drive_level`, every store above frozen first.
	var t0 := Time.get_ticks_msec()
	if _seam_cells.is_empty():
		_make_seams()
		print("map: %d seams between level pieces in %d ms (TD-31)" % [_seams.size() / 12, Time.get_ticks_msec() - t0])
	# After the seams (a version-2 index has its seams and no lids: they are added to them here).
	if _lid_from < 0:
		_make_lids()
		print("map: %d lid quads over tunnel mouths (TD-31 PR 4)" % [_seams.size() / 12 - _lid_from])
	heights_version = HEIGHTS_VERSION


## TD-31 PR 4: a portal lid (`_portal_lid`, the square's surface over a tunnel's inner apron, where the
## height field holds the open mouth at the road's height) is a level too: a car on Plac Zamkowy over
## the W-Z's east mouth fell 11 m through the drawn lid to the tunnel's floor (check_walk's portal
## probe). Kept with the seams (height only, never drawn here, never a collider): `_drive_level` takes
## it within the car's step (a car down in the tunnel, 11 m under it, never does), `ground_height` as
## the ground. After the seams, so the seams never read it.
func _make_lids() -> void:
	_lid_from = _seams.size() / 12
	for lid: Array in _portal_lid_list():
		var rows := _portal_lid_rows(lid[0], lid[1], lid[2], lid[3], lid[4], lid[5], lid[7], true)
		for i in rows.size() - 1:
			for j in rows[i].size() - 1:
				var q: Array[Vector3] = [rows[i][j], rows[i + 1][j], rows[i + 1][j + 1], rows[i][j + 1]]
				_add_seam([Vector2(q[0].x, q[0].z), Vector2(q[1].x, q[1].z), Vector2(q[2].x, q[2].z), Vector2(q[3].x, q[3].z)],
						[q[0].y, q[1].y, q[2].y, q[3].y])


## The first lid quad in `_seams` (every quad from it on is a lid's).
@export_storage var _lid_from := -1


## TD-31 PR 4: the highest portal lid at (x, z), or -INF: the ground of the square over a tunnel's
## mouth, where the height field holds the open mouth at the road's height.
func lid_height(x: float, z: float) -> float:
	if _lid_from < 0 or _seam_cells.is_empty():
		return -INF
	var best := -INF
	var p := Vector2(x, z)
	for id: int in _seam_cells.get(Vector2i(floori(x / SEAM_CELL), floori(z / SEAM_CELL)), PackedInt32Array()):
		if id < _lid_from:
			continue
		var o := id * 12
		var c0 := Vector2(_seams[o], _seams[o + 1])
		var c2 := Vector2(_seams[o + 6], _seams[o + 7])
		var h := _tri_height(p, c0, Vector2(_seams[o + 3], _seams[o + 4]), c2, _seams[o + 2], _seams[o + 5], _seams[o + 8])
		if is_nan(h):
			h = _tri_height(p, c0, c2, Vector2(_seams[o + 9], _seams[o + 10]), _seams[o + 2], _seams[o + 8], _seams[o + 11])
		if not is_nan(h) and h > best:
			best = h
	return best


## TD-31 PR 4: the boxes of the portal lids, one a lid (pedestrians.gd tests its footways against them).
func lid_boxes() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if _lid_from < 0:
		return out
	for id in range(_lid_from, _seams.size() / 12):
		var o := id * 12
		var box := Rect2(Vector2(_seams[o], _seams[o + 1]), Vector2.ZERO)
		for k in [3, 6, 9]:
			box = box.expand(Vector2(_seams[o + k], _seams[o + k + 1]))
		var merged := false
		for j in out.size():
			if out[j].grow(1.0).intersects(box):
				out[j] = out[j].merge(box)
				merged = true
				break
		if not merged:
			out.append(box)
	return out


## TD-31 PR 4: the street level at (x, z) for someone on the ground (a walker on an untagged footway):
## the terrain, or a portal lid over it (the W-Z's mouths under Plac Zamkowy and Mariensztat).
func street_height(x: float, z: float) -> float:
	return maxf(terrain_height(x, z), lid_height(x, z))


## TD-31: the version of the saved height stores. A prebuilt index made before them (or with another
## set) is stale: hydrate_heights says so and makes them again, so a stale index on a dev machine
## still drives; the bake and check_map_data's stamps keep the shipped one current.
const HEIGHTS_VERSION := 6
@export_storage var heights_version := 0


## The prebuilt city: the cut's and the yard's objects from their saved state (RailCut and RailYard
## are not resources; `_rail_state` holds all they know). Nothing is sampled or made again here.
func hydrate_heights() -> void:
	_index_sunk()  # the one lookup not saved: here, before the streamer's thread reads heights
	if heights_version != HEIGHTS_VERSION or _rail_state.is_empty():
		# WORKAROUND(arch): a stale index (baked before TD-31's saved stores) is made again, loudly; see TD-31.
		push_error("map: the prebuilt index's heights are version %d, not %d (baked before TD-31 PR 2): run tools/setup_map.sh" % [
				heights_version, HEIGHTS_VERSION])
		_load_sunken()
		if _rail_state.is_empty():
			_load_cut()
		else:
			_hydrate_rail()
		_index_cut_decks()
		_plat_ready = false
		_freeze_heights()
		return
	_hydrate_rail()


func _hydrate_rail() -> void:
	_cut = RailCut.new()
	_cut.restore(_rail_state.get("cut", {}))
	_yard = RailYard.new()
	_yard.restore(_rail_state.get("yard", {}))


## Loop 3c: each sector's lowest ground (- 20 m: tunnels, the river bed) and its highest roof
## or treetop (the terrain + 40 m at least), from the finished roof grid: the streamer loads a
## sector whose box meets the camera's view (sector_streamer.gd).
func measure_sectors() -> void:
	sector_heights.clear()
	sector_ground.clear()
	var step := float(_terrain.get("step", 10.0))
	for k: Array in index_data.get("sectors", {}).get("keys", []):
		var key := Vector2i(int(k[0]), int(k[1]))
		var rect := clip_to_map(Rect2(Vector2(key) * SECTOR, Vector2(SECTOR, SECTOR)))
		var lo := INF
		var hi := -INF
		var z := rect.position.y
		while z <= rect.end.y:
			var x := rect.position.x
			while x <= rect.end.x:
				var g := _grid_height(x, z)
				lo = minf(lo, g)
				hi = maxf(hi, g)
				x += step
			z += step
		var top := hi + 40.0
		var i0 := clampi(floori((rect.position.x - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
		var i1 := clampi(floori((rect.end.x - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
		var j0 := clampi(floori((rect.position.y - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
		var j1 := clampi(floori((rect.end.y - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				top = maxf(top, _roof[j * _roof_nx + i])
		sector_heights[key] = Vector2((lo if lo < INF else 0.0) - 20.0, top + 2.0)
		sector_ground[key] = hi if hi > -INF else 0.0


## Loop 3c: the key of the sector holding a point.
static func sector_of(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / SECTOR), floori(z / SECTOR))


# --- Map north (2026-10-31): the map's shape, `bounds` without its `outside` corners ---------

## An outside part as the map grown by d metres sees it: its sides on the bounds move out with
## them, its inner sides in (tools/map_shape.py Shape.grow).
func _outside_grown(o: Rect2, d: float) -> Rect2:
	var x0 := o.position.x - d if o.position.x <= bounds.position.x else o.position.x + d
	var z0 := o.position.y - d if o.position.y <= bounds.position.y else o.position.y + d
	var x1 := o.end.x + d if o.end.x >= bounds.end.x else o.end.x - d
	var z1 := o.end.y + d if o.end.y >= bounds.end.y else o.end.y - d
	return Rect2(x0, z0, x1 - x0, z1 - z0)


## Map north: whether p lies on the map grown by `pad` metres (shrunk for pad < 0): inside the
## bounds and in no outside part.
func in_map(p: Vector2, pad := 0.0) -> bool:
	if not bounds.grow(pad).has_point(p):
		return false
	for o in outside:
		var g := _outside_grown(o, pad)
		if p.x > g.position.x and p.x < g.end.x and p.y > g.position.y and p.y < g.end.y:
			return false
	return true


## Map north: the map's outline grown by `pad`: the bounds' corners clockwise from the north-west
## (+z south), each corner an outside part holds replaced by the part's inner corner and the two
## points where its sides meet the bounds (six points with the north extension).
func map_outline(pad := 0.0) -> PackedVector2Array:
	var r := bounds.grow(pad)
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var out := PackedVector2Array()
	for k in 4:
		var c: Vector2 = corners[k]
		var notch := Rect2()
		var found := false
		for o in outside:
			var g := _outside_grown(o, pad)
			if c.x >= g.position.x - 0.01 and c.x <= g.end.x + 0.01 and c.y >= g.position.y - 0.01 and c.y <= g.end.y + 0.01:
				notch = g
				found = true
		if not found:
			out.append(c)
			continue
		var ix := notch.end.x if is_equal_approx(c.x, r.position.x) else notch.position.x
		var iz := notch.end.y if is_equal_approx(c.y, r.position.y) else notch.position.y
		var prev: Vector2 = corners[(k + 3) % 4]
		var nxt: Vector2 = corners[(k + 1) % 4]
		out.append(Vector2(ix, c.y) if is_equal_approx(prev.y, c.y) else Vector2(c.x, iz))
		out.append(Vector2(ix, iz))
		out.append(Vector2(ix, c.y) if is_equal_approx(nxt.y, c.y) else Vector2(c.x, iz))
	return out


## Map north: rect cut to the map: to the bounds, then by any outside part that spans it whole
## in one direction (one that only bites a corner of it leaves it as it is).
func clip_to_map(rect: Rect2) -> Rect2:
	var r := rect.intersection(bounds)
	for o in outside:
		if not r.intersects(o):
			continue
		if o.position.y <= r.position.y and o.end.y >= r.end.y:
			if o.position.x <= r.position.x and o.end.x >= r.end.x:
				return Rect2(r.position, Vector2.ZERO)
			if o.position.x <= r.position.x:
				r = Rect2(o.end.x, r.position.y, r.end.x - o.end.x, r.size.y)
			elif o.end.x >= r.end.x:
				r = Rect2(r.position.x, r.position.y, o.position.x - r.position.x, r.size.y)
		elif o.position.x <= r.position.x and o.end.x >= r.end.x:
			if o.position.y <= r.position.y:
				r = Rect2(r.position.x, o.end.y, r.size.x, r.end.y - o.end.y)
			elif o.end.y >= r.end.y:
				r = Rect2(r.position.x, r.position.y, r.size.x, o.position.y - r.position.y)
	return r


## Map north: whether the 10 m ground cell [x, x + step] x [z, z + step] lies wholly in an outside
## part (no ground there; a cell across the outline is drawn, as on the box's own edges).
func _cell_outside(x: float, z: float, step: float) -> bool:
	for o in outside:
		var g := o.grow(0.01)
		# A side on the bounds runs on past them (the grid's last row reaches past the map's edge).
		var x0 := -INF if o.position.x <= bounds.position.x + 0.05 else g.position.x
		var z0 := -INF if o.position.y <= bounds.position.y + 0.05 else g.position.y
		var x1 := INF if o.end.x >= bounds.end.x - 0.05 else g.end.x
		var z1 := INF if o.end.y >= bounds.end.y - 0.05 else g.end.y
		if x >= x0 and x + step <= x1 and z >= z0 and z + step <= z1:
			return true
	return false


static func sector_name(key: Vector2i) -> String:
	return "s_%d_%d" % [key.x, key.y]


## The quit fix (CI's firstlife EXIT HANG, 2026-11-27): set by the main thread when the game quits
## (sector_streamer.gd _exit_tree) while a sector builds on the worker. The build stops at its next
## step (`_cancelled`) and hands back a partial root, which the streamer frees; without it the main
## thread waited up to a whole sector's build (33-63 s on 2 cores, more on a slow runner) before it
## could exit. Only a sector build reads it; a whole-map build (bake_city, the editor) never stops.
var cancel_build := false


## Whether a sector build was told to stop (`cancel_build`).
func _cancelled() -> bool:
	return cancel_build and _in_sector


## `_cancelled` inside the flat layers: the drape's state goes back to what it is between builds
## (check_stream_quit.gd builds a sector after a stopped one and compares it with a fresh build).
func _flat_cancelled() -> bool:
	if not _cancelled():
		return false
	_cover_on = false
	_cover_reset()
	_drape_bias = -1.0
	_dk = -1
	_layer = L_GROUND
	return true


## Loop 3c: one sector from map/sectors/<i>_<j>.json, under a new node (not in the tree):
## ground, roads and markings, buildings and the landmarks' parts in it, trees, lamps,
## signals, parked cars and props, and its colliders. Its cells of the roof and picking grids
## go into the map's. Needs `setup_streamed`. `roofs_only`: no nodes, only those cells (the
## runtime path's pass over the whole map, which missions, eggs and the helicopter read).
## `merge` false leaves the map's grids alone (a sector built on a worker thread after that
## pass: the grids are complete, and the main thread reads them meanwhile).
func build_sector(key: Vector2i, roofs_only := false, merge := true) -> Node3D:
	var root := Node3D.new()
	root.name = sector_name(key)
	var path := SECTOR_DIR + "%d_%d.json" % [key.x, key.y]
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not parsed is Dictionary:
		push_error("map: no sector file %s (run tools/bake_sectors.py)" % path)
		return root
	var whole := data
	data = parsed
	if _has_furniture(data):
		if _resolved_furniture and not _valid_furniture_supports(data):
			push_error("map: invalid pilot supports in %s; using legacy furniture in this sector" % path)
			_legacy_furniture(data)
		elif not _resolved_furniture:
			_legacy_furniture(data)
	trim_powisle_platforms(data.get("platforms", []))
	_out = root
	_in_sector = true
	_sector = key
	_sector_rect = Rect2(Vector2(key) * SECTOR, Vector2(SECTOR, SECTOR))
	# What the sector's file reaches (tools/bake_sectors.py: its buildings' surroundings, for
	# their shop signs): the landmarks and the water's edge in it are built too.
	var ctx: Array = data.get("context", [])
	_near = Rect2(ctx[0], ctx[1], ctx[2] - ctx[0], ctx[3] - ctx[1]) if ctx.size() == 4 else _sector_rect.grow(SECTOR_MARGIN)
	_solids.clear()
	_xmas_solids.clear()
	_soft_cars = PackedFloat64Array()
	_soft_guard = PackedFloat64Array()
	# The lazy cache filled from `data`, which is this sector's file: kept from an earlier sector it would
	# hold that sector's roads and make the result depend on the build order (check_sector_order.gd).
	_data_streets.clear()
	_scratch_roof.resize(_roof.size())
	_scratch_roof.fill(NO_ROOF)
	if proxy_colours:
		_open_colours()
		_scratch_rgba.resize(_roof.size())
		_scratch_rgba.fill(0)
		_scratch_wall.resize(_roof.size())
		_scratch_wall.fill(0)
	_merge = merge
	_build_parts(_marks, roofs_only)
	if not roofs_only and not _cancelled():
		_build_collision()
		# Loop 3d-2b: the sector's slices of the baked maps travel with it (saved in its scene).
		var slices := map_slices(key)
		if not slices.is_empty():
			root.set_meta("map_slices", slices)
		# Step 7: the sector's soft lines (fences and hedges that break: soft_things.gd), saved with
		# the prebuilt scene, so both city paths read the same list when the sector loads.
		var soft: Dictionary = barriers.soft_data()
		if not soft.is_empty():
			root.set_meta(&"soft", soft)
			# TD-26: and their hard colliders, built here on the worker (and saved with the prebuilt
			# scene) instead of on the main thread at every load: soft_things.gd only turns them off.
			_soft_bodies(root, soft)
		# Step 8a: and its parked cars, which are pushed (soft_things.gd), the same way.
		var cars := soft_cars_data()
		if not cars.is_empty():
			root.set_meta(&"soft_cars", cars)
		# ADR-0036: and its street-lamp heads, for the wet streaks (wet_streaks.gd).
		if not _wet_lamps.is_empty():
			root.set_meta(&"wet_lamps", _wet_lamps)
	if merge and not _cancelled():
		_keep_xmas_cells(_marks.pick_grid())
		_merge_roofs()
		if not xmas_shown:
			_swap_xmas_cells()  # the merge wrote the city as it is built, with the set
	_merge = true
	_solids.clear()
	_xmas_solids.clear()
	_wet_lamps = PackedFloat32Array()
	_data_streets.clear()
	data = whole
	_out = self
	_in_sector = false
	return root


## Loop 3c: everything but the colliders, in build order (one sector or the whole map).
func _build_parts(marks, roofs_only: bool) -> void:
	if solo_site != "":
		if solo_site.begins_with("furniture:"):
			return  # The dev harness puts a single fixture in the capture world.
		# Landmarks 0.3: one site's triangles and nothing else (`marks.build`'s `only`).
		var solo_walls := _new_surface()
		solo_walls.none = roofs_only
		marks.build(solo_walls, _near if _in_sector else Rect2(), solo_site)
		# A kept skin (SKINS) builds no triangles of its own: it recolours LoD2's mass, so the
		# turntable shows its LoD2 building(s) alone, in the skin (`_solo_skin` in _build_lod2).
		_solo_skin = marks.skin_of(solo_site)
		if not _solo_skin.is_empty():
			_build_lod2(solo_walls, marks)
		_solo_skin = {}
		if not roofs_only:
			_add_mesh(solo_walls, building_material, true)
			if solo_site == "mdm":
				_make_shared()
				var heads: Array[Transform3D] = []
				var glows: Array[Color] = []
				var supports: Array[Vector3] = []
				_place_mdm_candelabras(heads, glows, supports)
				_build_lamp_halos(heads, glows, supports)
				_build_landmark_signs(marks)
			# The lit turntable and facade sheets need the same sign batch as the city view.
			elif building_material.get_shader_parameter("look") == null:
				_build_landmark_signs(marks)
		return
	if not roofs_only:
		_posts = RoadPosts.Layout.new()
		_prop_room = PropRoom.new()
		var flat := _new_surface()
		# Loop 3d-2a: the ground is built last, so it can leave out what the flat layers on it
		# cover whole (`_cover_on`: they note their outlines while they are laid).
		_cover_reset()
		# Wide gaps between the depth biases: two layers that fit a slope with different
		# triangles can differ by a few centimetres, and must not poke through each other.
		# Loop 3b-2: the areas lie exactly on the ground's own triangles (_fill_on_grid), so their
		# few millimetres of height order them over the ground and each other without a depth bias
		# to speak of (0.05 before); the thin strips laid over them (paths at 0.1) keep a margin for
		# their pieces' sag over the grid's folds (game/tools/check_drape.gd counts it).
		_drape_bias = 0.009
		_build_photo_ground(flat)
		_drape_bias = 0.01
		_cover_on = true
		_build_areas(flat)
		_build_lots(flat)
		if _flat_cancelled():
			return
		_build_portal_lids(flat)
		_build_cut_banks(flat)
		_cover_on = false
		# The sandbars over the water (fill 0.02, rim 0.07, foam 0.09) and the natural banks' wet
		# bands and foam (0.07, 0.09), under the paving and the paths.
		_drape_bias = 0.02
		_build_sandbars(flat)
		_drape_bias = 0.07
		_build_banks(flat)
		_cover_on = true
		_drape_bias = 0.08
		_build_surfaces(flat)
		if _flat_cancelled():
			return
		_drape_bias = 0.1
		_build_paths(flat)
		if _flat_cancelled():
			return
		_build_ground_details(flat)
		_build_tree_pits(flat)
		_build_steps(flat)
		# The cutting's floor under the tracks' gravel shoulders (0.18): it had their bias, the
		# same layer at the same height, and the two greys z-fought (F's phone videos, 2026-11-07).
		_drape_bias = 0.16
		_build_cut_floor(flat)
		_drape_bias = 0.2
		_build_rail_beds(flat)
		_drape_bias = 0.3
		_build_roads(flat)
		if _flat_cancelled():
			return
		_build_tunnel_roads(flat)
		_build_carriageways(flat)
		if _flat_cancelled():
			return
		_cover_on = false
		_drape_bias = 0.34
		_build_islands(flat)
		_build_medians(flat)
		# Smooth roads loop 7: the sleepers over the tram bed, the crossings over them, and the
		# cycle crossings (0.36) and kerbs over both.
		_drape_bias = 0.35
		_build_tram_sleepers(flat)
		_drape_bias = 0.355
		_build_tram_crossings(flat)
		_drape_bias = 0.357
		_build_tram_noses(flat)
		_drape_bias = 0.05
		_build_road_gaps(flat)
		_drape_bias = 0.36
		_build_kerbs(flat)
		if _flat_cancelled():
			return
		_build_shore_stone(flat)
		_drape_bias = 0.38
		_build_markings(flat)
		if _flat_cancelled():
			return
		_build_symbols(flat)
		_build_crossings(flat)
		_build_tactile(flat)
		_drape_bias = 0.46
		_build_trams(flat)
		_build_rails(flat)
		_drape_bias = -1.0
		_dk = -1
		_build_ground(flat)
		_cover_reset()
		if _flat_cancelled():
			return
		_add_mesh(flat, flat_material, false)

	var walls := _new_surface()
	walls.none = roofs_only
	marks.block_fit = BlockFit.new()  # this build's measured roofs over modelled blocks (block_fit.gd)
	var keep := _build_lod2(walls, marks)
	if _cancelled():
		return
	var t_parts := Time.get_ticks_msec()
	_build_buildings(walls, keep, marks)
	if _cancelled():
		return
	if not _in_sector:
		print("buildings: %d floating parts: %d lowered (%d to the ground), %d tiny left out · %d ms" % [floating_parts,
				floating_parts - floating_dropped, floating_to_ground, floating_dropped, Time.get_ticks_msec() - t_parts])
	var xmas := _new_surface()
	xmas.none = roofs_only
	marks.xmas_st = xmas
	_xmas_scratch.clear()
	marks.build(walls, _near if _in_sector else Rect2())
	marks.xmas_st = null
	if _cancelled():
		return
	if not roofs_only:
		_aviation_lamps(marks.aviation_for_halos())
	if not _in_sector:
		_pick = marks.pick_grid()
	elif _merge:
		_merge_pick(marks.pick_grid())
	if not _in_sector or _merge:
		_mark_crowns()
	if roofs_only:
		return
	_build_platforms(walls)
	barriers.build_barriers(walls)
	_build_panels()
	_build_marks()
	_uv2 = Vector2(0.5, -1.0)
	_build_pkin_bushes(walls)
	_uv2 = Vector2.ZERO
	_build_stair_flights(walls)
	barriers.build_city_walls(walls)
	if _cancelled():
		return
	_build_bridge_structures(walls)
	_build_walls(walls)
	_build_portals(walls)
	_build_rail_portals(walls)
	_build_cutting(walls)
	_build_yard_platforms(walls)
	_build_footbridge_stairs(walls)
	_build_station_furniture(walls)
	_build_catenary(walls)
	_build_tram_catenary(walls)
	_build_rail_signals(walls)
	_build_srednicowy(walls)
	_build_poniatowski(walls)
	_build_lazienkowski(walls)
	_build_slasko(walls)
	_build_powisle(walls)
	_build_kruczk_rail(walls)
	_build_garage_doors(walls)
	_build_garage_mouths(walls)
	barriers.build_guard_rails(walls)
	_build_shore()
	if _cancelled():
		return
	_add_mesh(walls, building_material, true)
	_add_mesh(xmas, building_material, true, XMAS_SET)
	_build_neon(keep, marks)
	_build_landmark_signs(marks)
	_build_landmark_signs(marks, true)
	if _cancelled():
		return

	_build_trees()
	if _cancelled():
		return
	_build_street_furniture()
	_posts.save(_out)
	if _cancelled():
		return
	_build_props()
	_posts = RoadPosts.Layout.new()
	_build_chain_fronts()
	_bridge_pockets(keep, marks)


## Loop 3c: a chunked surface keeping only the sector's tiles while one is built.
func _new_surface() -> Chunked:
	var st := Chunked.new()
	if _in_sector:
		var n := Chunked.PER_SECTOR
		var more := Vector2i.ONE * (note_reach * n / 2)
		st.only = Rect2i(_sector * n - more, Vector2i(n, n) + more * 2)
	return st


## Loop 3c: the sector's own cells (their centres in it) of the roof grid its build marked.
func _merge_roofs() -> void:
	var r := _cell_range()
	for j in range(r.position.y, r.end.y):
		for i in range(r.position.x, r.end.x):
			var k := j * _roof_nx + i
			if _scratch_roof[k] > _roof[k]:
				_roof[k] = _scratch_roof[k]
			if proxy_colours:
				if _scratch_rgba[k] != 0:
					roof_rgba[k] = _scratch_rgba[k]
				if _scratch_wall[k] != 0:
					wall_rgba[k] = _scratch_wall[k]


## Loop 3c: the sector's own cells of the landmarks' picking grid.
func _merge_pick(grid: PackedByteArray) -> void:
	var r := _cell_range()
	for j in range(r.position.y, r.end.y):
		for i in range(r.position.x, r.end.x):
			var k := (j * _roof_nx + i) * 2
			_pick[k] = grid[k]
			_pick[k + 1] = grid[k + 1]


## Loop 3c: the roof-grid cells whose centres lie in the sector being built (i, j from, to).
func _cell_range() -> Rect2i:
	var i0 := clampi(ceili((_sector_rect.position.x - _roof_x0) / ROOF_CELL - 0.5), 0, _roof_nx)
	var i1 := clampi(ceili((_sector_rect.end.x - _roof_x0) / ROOF_CELL - 0.5), 0, _roof_nx)
	var j0 := clampi(ceili((_sector_rect.position.y - _roof_z0) / ROOF_CELL - 0.5), 0, _roof_nz)
	var j1 := clampi(ceili((_sector_rect.end.y - _roof_z0) / ROOF_CELL - 0.5), 0, _roof_nz)
	return Rect2i(i0, j0, i1 - i0, j1 - j0)


## Loop 3c: whether a triangle (or a piece) can have its centre in the sector being built
## (its box meets the sector): the drape skips the rest before the costly height lookups.
func _touches(a: Vector3, b: Vector3, c: Vector3, pad := 0.01) -> bool:
	var r := _sector_rect
	return maxf(a.x, maxf(b.x, c.x)) >= r.position.x - pad and minf(a.x, minf(b.x, c.x)) <= r.end.x + pad \
			and maxf(a.z, maxf(b.z, c.z)) >= r.position.y - pad and minf(a.z, minf(b.z, c.z)) <= r.end.y + pad


## Loop 3c: the bounds, roof grid, surface maps, terrain, approaches, aprons, decks and
## tunnels from a map's data (the whole map's, or the index's).
func _setup(d: Dictionary, building_mat: ShaderMaterial, flat_mat: ShaderMaterial,
		terrain_path := "res://map/terrain.json") -> void:
	building_material = building_mat
	flat_material = flat_mat
	data = d
	_resolved_furniture = false
	_water_triangles.clear()
	_water_indexed = false
	trim_powisle_platforms(data.get("platforms", []))
	var b: Array = data["bounds"]
	bounds = Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1])
	outside.clear()
	for o: Array in data.get("outside", []):
		outside.append(Rect2(o[0], o[1], float(o[2]) - float(o[0]), float(o[3]) - float(o[1])))
	_roof_x0 = bounds.position.x
	_roof_z0 = bounds.position.y
	# Map north: the 4 m roof grid keeps the box's own cells (its lines through the box's north-west
	# corner, which an outside part's inner edge marks): grown from the extension's edge, every
	# cell of the box moved 1.8 m and the helicopter's heights, the roof rescues and the landmarks'
	# tap cells with it (check_landmarks: the Presidential Palace's tallest cell lost its tap).
	for o in outside:
		if o.position.y <= bounds.position.y + 0.05 and o.end.y < bounds.end.y:
			_roof_z0 = o.end.y - ceilf((o.end.y - bounds.position.y) / ROOF_CELL - 1e-4) * ROOF_CELL
		if o.position.x <= bounds.position.x + 0.05 and o.end.x < bounds.end.x:
			_roof_x0 = o.end.x - ceilf((o.end.x - bounds.position.x) / ROOF_CELL - 1e-4) * ROOF_CELL
	# North-east corner (2026-12-03): once the corner is grafted and `outside` is empty, the map keeps
	# the anchor the outline gave it (centrum.json "roof_anchor", written by tools/graft_corner.py), so
	# every roof cell of the old map stays where it was.
	var anchor: Array = data.get("roof_anchor", [])
	if anchor.size() == 2:
		_roof_x0 = float(anchor[0])
		_roof_z0 = float(anchor[1])
	_roof_nx = ceili((bounds.end.x - _roof_x0) / ROOF_CELL)
	_roof_nz = ceili((bounds.end.y - _roof_z0) / ROOF_CELL)
	_roof.resize(_roof_nx * _roof_nz)
	_roof.fill(NO_ROOF)
	_crown.resize(_roof_nx * _roof_nz * 2)
	_crown.fill(0)
	map_grids.clear()
	_load_ground_details()
	_load_photo_ground()
	_load_ao()
	_load_grounds()
	_load_water()
	_load_lights()
	_set_floodlit(building_material)
	if FileAccess.file_exists(terrain_path):
		_terrain = JSON.parse_string(FileAccess.get_file_as_string(terrain_path))
		_t_h = PackedFloat32Array(_terrain["h"])
		_terrain.erase("h")  # both are saved with the map, so a phone held the heights twice (5.5 MB)
		_hold_grid()

	_load_fills()
	_load_sunken()
	_load_cut()
	_load_aprons()
	_load_decks()
	_index_cut_decks()
	_load_tunnels()


## `group`: a persistent group for the meshes (the prebuilt sector keeps it).
func _add_mesh(st, material: Material, shadows: bool, group := &"") -> void:
	for mesh in st.meshes(true):
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if group != &"":
			mi.add_to_group(group, true)
		_out.add_child(mi)


## The Christmas set is being built (common.gd `_xmas_begin`): its roof heights go into an empty grid.
func xmas_open() -> void:
	_xmas_on = true
	_xmas_under = _scratch_roof if _in_sector else _roof
	var own := PackedFloat32Array()
	own.resize(_xmas_under.size())
	own.fill(NO_ROOF)
	if _in_sector:
		_scratch_roof = own
	else:
		_roof = own


## The set is built: its heights join the city's (what is built next sees it standing, as the baked
## map always did) and each of its cells keeps what is there without it. `pick`: the set's own
## picking cells, joined into `under`, the landmarks' grid, which it returns. `box` holds the whole set, in plan.
func xmas_close(box: Rect2, pick: PackedByteArray, under: PackedByteArray) -> PackedByteArray:
	var own := _scratch_roof if _in_sector else _roof
	var i0 := clampi(floori((box.position.x - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
	var i1 := clampi(floori((box.end.x - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
	var j0 := clampi(floori((box.position.y - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
	var j1 := clampi(floori((box.end.y - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var k := j * _roof_nx + i
			var id := pick.decode_u16(k * 2)
			if own[k] == NO_ROOF and id == 0:
				continue
			var bare := _xmas_under[k]
			var bare_id := under.decode_u16(k * 2)
			if _xmas_scratch.has(k):  # another part of the set stands here already
				var was: Array = _xmas_scratch[k]
				bare = was[1] if bare <= float(was[0]) else bare
				bare_id = was[3] if bare_id == int(was[2]) else bare_id
			_xmas_under[k] = maxf(bare, own[k])
			if id != 0:
				under.encode_u16(k * 2, id)
			_xmas_scratch[k] = [_xmas_under[k], bare, under.decode_u16(k * 2), bare_id]
	if _in_sector:
		_scratch_roof = _xmas_under
	else:
		_roof = _xmas_under
	_xmas_under = PackedFloat32Array()
	_xmas_on = false
	return under


## The Christmas set's cells of the build at hand (a sector: its own) into `_xmas_cells`, with what was
## built over them since: another landmark's roof or tap cell stays when the set goes.
func _keep_xmas_cells(grid: PackedByteArray) -> void:
	if _xmas_scratch.is_empty():
		return
	var r := _cell_range() if _in_sector else Rect2i(0, 0, _roof_nx, _roof_nz)
	var built := _scratch_roof if _in_sector else _roof
	for k: int in _xmas_scratch:
		if not r.has_point(Vector2i(k % _roof_nx, k / _roof_nx)):
			continue
		var c: Array = _xmas_scratch[k]
		var id := grid.decode_u16(k * 2)
		_xmas_cells[k] = [built[k], built[k] if built[k] > float(c[0]) else c[1], id, id if id != int(c[2]) else c[3]]
	_xmas_scratch.clear()


## The Christmas set stands (`on`) or is gone: every loaded sector's, its cells of the roof and
## picking grids (the helicopter's heights, the taps), the garlands and chandeliers of Krakowskie.
func show_xmas(on: bool) -> void:
	xmas_shown = on
	_swap_xmas_cells()
	for m: ShaderMaterial in cut_materials:
		m.set_shader_parameter("fairy_lights", 1.0 if on else 0.0)
	if is_inside_tree():
		for n in get_tree().get_nodes_in_group(XMAS_SET):
			show_xmas_node(n, xmas_shown)


## Main thread only, as every write of `_roof`, `_pick` and `_xmas_cells`: the streamer's worker builds with
## `merge` off, so it marks its own scratch grids and never merges (sector_streamer.gd).
func _swap_xmas_cells() -> void:
	for k: int in _xmas_cells:
		var c: Array = _xmas_cells[k]
		_roof[k] = c[0] if xmas_shown else c[1]
		_pick.encode_u16(k * 2, c[2] if xmas_shown else c[3])


## A sector comes in (sector_streamer.gd, before its nodes join the city and again once all are in).
func show_xmas_in(sector: Node) -> void:
	for n in sector.get_children():
		if n.is_in_group(XMAS_SET):
			show_xmas_node(n, xmas_shown)


## A node built outside the sectors (a place's market crowd, its horse cab's body) joins the set.
func join_xmas(n: Node) -> void:
	n.add_to_group(XMAS_SET)
	show_xmas_node(n, xmas_shown)


## A hidden body still stops a car, so a body goes by its layer.
static func show_xmas_node(n: Node, on: bool) -> void:
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 1 if on else 0
	elif n is Node3D:
		(n as Node3D).visible = on


## The baked occlusion map (tools/bake_ao.py): red the buildings' shade (the occlusion ghost
## lifts it), green the parked cars' and trees'. Loop 3d-2b: kept as an image for the sectors'
## slices (map_slices); the ground shader reads them per sector (city_maps.gdshaderinc).
func _load_ao() -> void:
	if not FileAccess.file_exists("res://map/ao.bin"):
		return
	var bytes := FileAccess.get_file_as_bytes("res://map/ao.bin")
	var w := bytes.decode_u32(0)
	var h := bytes.decode_u32(4)
	var x0 := bytes.decode_float(8)
	var z0 := bytes.decode_float(12)
	var px := bytes.decode_float(16)
	# Loop 1: two bytes per metre (the buildings' shade, then the parked cars' and trees').
	if bytes.size() < 20 + w * h * 2:
		push_error("map: ao.bin is a one-byte map (re-run tools/bake_ao.py)")
		return
	_ao_file = "res://map/ao.bin"
	_ao_size = Vector2i(w, h)
	map_grids["fine"] = Vector4(x0, z0, px, 0.0)


## The baked bare-ground mix (tools/bake_ground_mix.py). Missing data leaves both channels zero.
func _load_grounds() -> void:
	_grounds = PackedByteArray()
	_grounds_size = Vector2i.ZERO
	if not map_grids.has("fine") or not FileAccess.file_exists("res://map/grounds.bin"):
		return
	var bytes := FileAccess.get_file_as_bytes("res://map/grounds.bin")
	if bytes.size() < 20:
		push_warning("map: grounds.bin has no grid header (re-run tools/bake_ground_mix.py)")
		return
	var size := Vector2i(bytes.decode_u32(0), bytes.decode_u32(4))
	var fine: Vector4 = map_grids["fine"]
	var expected := Vector2i(ceili(_ao_size.x * fine.z / GROUNDS_PX),
			ceili(_ao_size.y * fine.z / GROUNDS_PX))
	if size != expected or bytes.decode_float(8) != fine.x or bytes.decode_float(12) != fine.y \
			or bytes.decode_float(16) != GROUNDS_PX or bytes.size() != 20 + size.x * size.y * 2:
		push_warning("map: grounds.bin does not fit ao.bin's grid (re-run tools/bake_ground_mix.py)")
		return
	_grounds_size = size
	_grounds = bytes.slice(20)


## Green and asphalt at a world point for the far proxy, using the nearest coarse texel.
func ground_mix_at(xz: Vector2) -> Vector2:
	if _grounds.is_empty():
		return Vector2.ZERO
	var fine: Vector4 = map_grids["fine"]
	var coarse := (xz - Vector2(fine.x, fine.y)) / GROUNDS_PX
	var x := clampi(floori(coarse.x), 0, _grounds_size.x - 1)
	var z := clampi(floori(coarse.y), 0, _grounds_size.y - 1)
	var at := 2 * (z * _grounds_size.x + x)
	# tools/bake_ground_mix.py uses 1 for parking shade supplied by a polygon.
	var asphalt := 255 if _grounds[at + 1] == 1 else _grounds[at + 1]
	return Vector2(0.0 if ground_detail_box.has_point(xz) else _grounds[at], asphalt) / 255.0


## The surface map (tools/bake_water.py): RGBA per 2 m. Loop 3d-2b: kept as an image for the
## sectors' slices; the ground shader and the post pass read them per sector.
func _load_water() -> void:
	if not FileAccess.file_exists("res://map/water.bin"):
		return
	var bytes := FileAccess.get_file_as_bytes("res://map/water.bin")
	var w := bytes.decode_u32(0)
	var h := bytes.decode_u32(4)
	var x0 := bytes.decode_float(8)
	var z0 := bytes.decode_float(12)
	var px := bytes.decode_float(16)
	var image := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bytes.slice(20, 20 + w * h * 4))
	_water_file = "res://map/water.bin"
	_water_size = Vector2i(w, h)
	water_rect = Vector4(x0, z0, w * px, h * px)
	map_grids["surface"] = Vector4(x0, z0, px, 0.0)
	# Loop 10a: the R channel alone, for the car's water test (the convert keeps red).
	var red := image.duplicate() as Image
	red.convert(Image.FORMAT_R8)
	_shore = red.get_data()
	_shore_size = Vector2i(w, h)
	_shore_zip = _shore.compress(FileAccess.COMPRESSION_ZSTD)


## The baked lamps (x, z, yaw) without the ones beside a lamp that Nowy Świat's own dressing puts up: two poles
## side by side in one flower tub.
static func _off_place_lamps(lamps: PackedFloat32Array) -> PackedFloat32Array:
	var own := PackedVector2Array()
	for piece: Vector3 in dressing(["lamp"]):
		own.append(Vector2(piece.x, piece.y))
	var out := PackedFloat32Array()
	for i in range(0, lamps.size() - 2, 3):
		var at := Vector2(lamps[i], lamps[i + 1])
		if not Array(own).any(func(p: Vector2) -> bool: return p.distance_squared_to(at) < 9.0):
			out.append_array(lamps.slice(i, i + 3))
	return out


const DRESSING := "res://data/places/nowy_swiat_street.json"
## What nowy_swiat_street.gd stands on the pavement -> the radius a parked car keeps out of.
const DRESSING_ROOM := {"tub": 0.5, "lamp": 0.1, "bin": 0.25, "rack": 0.6, "bench": 0.5, "column": 0.6, "kiosk": 1.2, "bollard": 0.08, "cafe": 1.1}


## Nowy Świat's hand-placed pieces of these kinds: x, z, radius.
static func dressing(kinds: Array) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for part: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(DRESSING)) as Dictionary)["parts"]:
		for season: String in ["fixed", "summer"]:
			var pieces: Dictionary = part.get(season, {})
			for kind: String in kinds:
				for rows: Array in (pieces.get(kind, {}) as Dictionary).values():
					for row: Array in rows:
						out.append(Vector3(row[0], row[1], DRESSING_ROOM[kind]))
	return out


## The baked street-lamp pools (tools/bake_lights.py): two bytes per metre, the streets' warm white
## and the neutral white (night plan C2). Kept as an image: each lamp's head glows in its pool's colour, and (loop 3d-2b)
## the sectors' slices come from it. Its grid is the AO map's.
func _load_lights() -> void:
	_light_image = null
	_extra_lamps = PackedFloat32Array()
	var path := "res://map/lights.bin"
	if not FileAccess.file_exists(path):
		return
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 24:
		push_error("map: truncated lights.bin")
		return
	var w := bytes.decode_u32(0)
	var h := bytes.decode_u32(4)
	var x0 := bytes.decode_float(8)
	var z0 := bytes.decode_float(12)
	var px := bytes.decode_float(16)
	var end := 20 + w * h * 2
	if w <= 0 or h <= 0 or w > 16384 or h > 16384 or px <= 0 or not is_finite(px) \
			or not is_finite(x0) or not is_finite(z0) or bytes.size() < end + 4:
		push_error("map: invalid lights.bin grid")
		return
	var n := bytes.decode_u32(end)
	if bytes.size() != end + 4 + n * 12:
		push_error("map: invalid lights.bin lamp trailer")
		return
	if map_grids.has("fine") and (Vector2i(w, h) != _ao_size
			or not Vector4(x0, z0, px, 0.0).is_equal_approx(map_grids["fine"])):
		push_error("map: lights.bin's grid differs from ao.bin's (re-run tools/bake_lights.py)")
		return
	_light_image = Image.create_from_data(w, h, false, Image.FORMAT_RG8, bytes.slice(20, end))
	light_rect = Vector4(x0, z0, w * px, h * px)
	_extra_lamps = _off_place_lamps(bytes.slice(end + 4).to_float32_array())


## The street-lamp posts inside `r`, from both lists: centrum.json's "lamps" and the bake's own at the
## end of lights.bin. For what mustn't stand in a post (crowds.gd's tram platforms).
func lamps_in(r: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var list: Array = data.get("lamps", [])
	for i in range(0, list.size() - 1, 2):
		var p := Vector2(list[i], list[i + 1])
		if r.has_point(p):
			out.append(p)
	for i in range(0, _extra_lamps.size() - 2, 3):
		var p := Vector2(_extra_lamps[i], _extra_lamps[i + 1])
		if r.has_point(p):
			out.append(p)
	return out


## Loop 3d-2b: a sector's slices of the AO, lamp-light and surface maps ([ao, light, surface],
## city_maps.gd cut), or [] when the whole maps aren't loaded (the prebuilt index: its sectors
## carry their slices).
func map_slices(key: Vector2i) -> Array:
	if _ao_file == "" or _water_file == "":
		return []
	var fine: Vector4 = map_grids["fine"]
	var ao := _slice_from_file(_ao_file, _ao_size, 2, Image.FORMAT_RG8, fine, key)
	var water := _slice_from_file(_water_file, _water_size, 4, Image.FORMAT_RGBA8, map_grids["surface"], key)
	if ao == null or water == null:
		return []
	var start := Vector2i(CityMaps.slice_start(key.x * SECTOR, fine.x, fine.z),
			CityMaps.slice_start(key.y * SECTOR, fine.y, fine.z))
	var light := CityMaps.cut(_light_image, fine, key) if _light_image != null \
			else Image.create_empty(ao.get_width(), ao.get_height(), false, Image.FORMAT_RG8)
	return [_ao_with_ground(ao, start, fine.z), light, water]


## Copy RG occlusion and sample BA at the centres of the fine texels, including slice margins.
## Image.convert would fill alpha with 255, making a missing ground map read as solid asphalt.
func _ao_with_ground(ao: Image, start: Vector2i, px: float) -> Image:
	var rg := ao.get_data()
	var width := ao.get_width()
	var height := ao.get_height()
	var rgba := PackedByteArray()
	rgba.resize(width * height * 4)
	var has_grounds := not _grounds.is_empty()
	var columns := PackedInt32Array()
	if has_grounds:
		columns.resize(width)
		for x in width:
			columns[x] = 2 * clampi(floori((start.x + x + 0.5) * px / GROUNDS_PX), 0, _grounds_size.x - 1)
	# Zero the green channel at the fine texel centres. The road mix and both AO
	# channels keep their original values, including the margins shared by slices.
	var green_cut := Rect2i()
	if ground_detail_box.has_area():
		var grid: Vector4 = map_grids["fine"]
		var origin := Vector2(grid.x, grid.y) + (Vector2(start) + Vector2(0.5, 0.5)) * px
		var lo := Vector2i(((ground_detail_box.position - origin) / px).ceil())
		var hi := Vector2i(((ground_detail_box.end - origin) / px).ceil())
		green_cut = Rect2i(lo, hi - lo).intersection(Rect2i(0, 0, width, height))
	for z in height:
		var ground_row := 0
		var cut_row := z >= green_cut.position.y and z < green_cut.end.y
		if has_grounds:
			var coarse_z := clampi(floori((start.y + z + 0.5) * px / GROUNDS_PX), 0, _grounds_size.y - 1)
			ground_row = 2 * coarse_z * _grounds_size.x
		for x in width:
			var at := (z * width + x) * 4
			rgba[at] = rg[at >> 1]
			rgba[at + 1] = rg[(at >> 1) + 1]
			if has_grounds:
				var coarse_at := ground_row + columns[x]
				if not cut_row or x < green_cut.position.x or x >= green_cut.end.x:
					rgba[at + 2] = _grounds[coarse_at]
				rgba[at + 3] = _grounds[coarse_at + 1]
	return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, rgba)


## Loop 3d-2b: a sector's slice of a baked map file (20-byte header, then `bpp` bytes a texel, row
## by row): only the rows and columns the slice reaches inside the map are read, then cut as from
## the whole image (city_maps.gd cut, the map's edge repeated past it).
func _slice_from_file(path: String, size: Vector2i, bpp: int, format: Image.Format, grid: Vector4, key: Vector2i) -> Image:
	var n := CityMaps.slice_texels(grid.z)
	var tx := CityMaps.slice_start(key.x * SECTOR, grid.x, grid.z)
	var tz := CityMaps.slice_start(key.y * SECTOR, grid.y, grid.z)
	var x0 := clampi(tx, 0, size.x - 1)
	var x1 := clampi(tx + n, x0 + 1, size.x)
	var z0 := clampi(tz, 0, size.y - 1)
	var z1 := clampi(tz + n, z0 + 1, size.y)
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var data := PackedByteArray()
	for z in range(z0, z1):
		f.seek(20 + (z * size.x + x0) * bpp)
		data.append_array(f.get_buffer((x1 - x0) * bpp))
	var part := Image.create_from_data(x1 - x0, z1 - z0, false, format, data)
	# The part as if it were the whole map: its grid starts at its first texel.
	return CityMaps.cut(part, Vector4(grid.x + x0 * grid.z, grid.y + z0 * grid.z, grid.z, 0.0), key)


## Loop 3d-2b: the slices on the GPU for `keys` (every sector of the whole city when `all`, for
## --monolithic), the arrays sized for `count` sectors (city_maps.gd).
func open_maps(keys: Array[Vector2i], count: int) -> void:
	city_maps = CityMaps.new()
	city_maps.setup(keys, map_grids.get("fine", Vector4(0, 0, 1, 0)), map_grids.get("surface", Vector4(0, 0, 2, 0)), count)


## Loop 3d-2b, --monolithic: the whole city's sectors' slices all on the GPU at once.
func open_maps_whole() -> void:
	var keys: Array[Vector2i] = []
	var a := sector_of(bounds.position.x - SECTOR_MARGIN, bounds.position.y - SECTOR_MARGIN)
	var b := sector_of(bounds.end.x + SECTOR_MARGIN, bounds.end.y + SECTOR_MARGIN)
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			keys.append(Vector2i(i, j))
	open_maps(keys, keys.size())
	for key in keys:
		city_maps.attach(key, map_slices(key))
		city_maps.show(key)


## The streets' warm-white channel (true) or the neutral-white one (false) at a point of the light map.
func _warm_at(x: float, z: float) -> bool:
	if _light_image == null:
		return true
	var i := clampi(int((x - light_rect.x) / light_rect.z * _light_image.get_width()), 0, _light_image.get_width() - 1)
	var j := clampi(int((z - light_rect.y) / light_rect.w * _light_image.get_height()), 0, _light_image.get_height() - 1)
	var c := _light_image.get_pixel(i, j)
	return c.r >= c.g


## The Palace of Culture's floodlights: its centre and reach, from its outline.
func _set_floodlit(material: Material) -> void:
	if not (material is ShaderMaterial):
		return
	for l in data.get("landmarks", []):
		if l["name"] != "Pałac Kultury i Nauki":
			continue
		var pts := _pts(l["p"])
		var centre := Vector2.ZERO
		for q in pts:
			centre += q
		centre /= maxf(pts.size(), 1)
		var reach := 0.0
		for q in pts:
			reach = maxf(reach, q.distance_to(centre))
		(material as ShaderMaterial).set_shader_parameter("floodlit", Vector4(centre.x, centre.y, reach + 12.0, 0.0))
		return

# --- heights ------------------------------------------------------------------

## Asked about 40 times a frame by people and traffic, so the covered streets' boxes are looked at here, without a
## call (the plate lookup for every question was part of batch 3's +0.27 ms of scripts on the A56, 2027-01-01).
func terrain_height(x: float, z: float) -> float:
	var h := _terrain_under_plate(x, z)
	for box in _plate_boxes:
		if box.has_point(Vector2(x, z)):
			return _plate_level(Vector2(x, z), h)
	return h


## The railway floor, banks and original approaches below a covered street.
func _terrain_under_plate(x: float, z: float) -> float:
	var h := _fill_height(x, z)
	# Most of the city has no apron near: the cell is asked first, before the cutting's dearer questions.
	var list: PackedInt32Array = _apron_cells.get((floori(x / FILL_CELL) + 1024) * 4096 + floori(z / FILL_CELL) + 1024,
			_no_aprons)
	if list.is_empty() or not is_nan(_slot_floor(x, z)):
		return h
	# Nor over the tracks' own floor outside a tunnel (build 20: Plac Zawiszy's west mouth, where an
	# apron's blend lifted the outer track 1.9 m; `_fill_height` the same for its corridor).
	if _cut.has(Vector2(x, z)) and not _over_tunnel(x, z) and _deep_floor(x, z, _fill_height_base(x, z)):
		return h
	# Loop 3b: an apron where a structure's end meets the ground: under its last APRON_IN metres
	# the ground is held under the end's height, then it blends from that height (flat across,
	# as the deck or tunnel is) to the terrain.
	for k in list:
		var a: PackedFloat32Array = _aprons[k]
		var along := (x - a[0]) * a[2] + (z - a[1]) * a[3]
		var lat := (z - a[1]) * a[2] - (x - a[0]) * a[3]
		# Map round 2 (D5): past the corridor's sides the apron fades out over APRON_TAPER (it
		# stopped at a 0.65 m step inside a carriageway wider than the deck at the viaduct's west
		# end; the drawn ground follows a slope, not a step).
		var out := maxf(-a[6] - lat, lat - a[7])
		if along >= 0.0 and along <= a[4] and out < APRON_TAPER:
			var target := minf(h, a[5]) if along < a[8] else lerpf(a[5], h, (along - a[8]) / (a[4] - a[8]))
			h = target if out <= 0.0 else lerpf(target, h, out / APRON_TAPER)
	return h


func _plate_level(p: Vector2, base: float) -> float:
	var h := base
	for plate: Dictionary in _street_plates:
		if not (plate["box"] as Rect2).has_point(p):
			continue
		var level: float = plate["level"]
		if level <= h:
			continue
		var ring: PackedVector2Array = plate["ring"]
		if not Geometry2D.is_point_in_polygon(p, ring):
			# The ground drape clips onto the ring. Roundoff must leave its edge at street level.
			var on_edge := false
			for i in ring.size():
				if Geometry2D.get_closest_point_to_segment(p, ring[i - 1], ring[i]).distance_squared_to(p) < 0.000004:
					on_edge = true
					break
			if not on_edge:
				continue
		var along := (p - (plate["start"] as Vector2)).dot(plate["dir"])
		var blend: Vector2 = plate["blend"]
		var weight := clampf(minf(along / blend.x, (float(plate["length"]) - along) / blend.y), 0.0, 1.0)
		h = lerpf(h, level, weight)
	return h


## Track geometry at a covered street keeps its original height below the roof.
func rail_height(g: int, x: float, z: float) -> float:
	return _terrain_under_plate(x, z) if g < 0 else deck_height(g, x, z)


## The grid raised to any approach whose corridor holds the point (terrain_height before the
## aprons), then the railway cutting's floor and banks (`_cut`, rail_cut.gd): the floor never
## rises over the ground; a bank or its shoulder replaces the grid unless an approach raised it.
func _fill_height(x: float, z: float) -> float:
	var h := _fill_height_base(x, z)
	if not _cut.has(Vector2(x, z)):
		return h
	# Under an island platform (rail_yard.gd) the ground is the tracks' bed: the 10 m grid keeps
	# the old platforms as a blurred 0.5-0.8 m rise, which the new slab sits on, not in.
	var yb := _yard.base_at(Vector2(x, z))
	if not is_nan(yb):
		return minf(h, yb)
	# A bridge over the cut lands on its rims: no bank cut into the ground at a deck's end (the
	# apron's corridor, from 3 m under the deck on), or the car drops off it (check_drive).
	# On the floor of a slot whose floor is known (rail_cut.gd FLOORS: the WKD's by Varso) the cut
	# wins over the approaches of the decks across it: its two service bridges are 8 m decks whose
	# approaches the bake starts at their middle, so they filled the slot under them (F 2026-12-03).
	# Behind the slot's walls the approaches keep the deck ends' ground as anywhere else.
	var fl := _slot_floor(x, z)
	if not is_nan(fl):
		return fl
	# An apron never holds the ground over the tracks' own floor (`_deep_floor`): the street that
	# covered them at Plac Zawiszy is a covered way now (Trains.COVERED, build 20), and
	# outside it a footway's apron at the slab's corner held a ragged lip over the outer track.
	if _near_apron(x, z) and not _deep_floor(x, z, h):
		return h
	# Over a tunnel or covered way (Trains.all_tunnels) the ground is solid: the cutting ends at the mouth, and a
	# street over the tunnel's roof never sinks into the bank of a track that ended under it
	# (Żelazna by the cross-city tunnel's west mouth, F 2026-11-16).
	if _over_tunnel(x, z):
		return h
	var land := _landing_blend(x, z, _deep_floor(x, z, h))
	if land <= 0.0:
		return h
	var g := _grid_height(x, z)
	var c: Vector3 = _cut.at(x, z, g)
	if c.y < 0.5:
		return h
	if land < 1.0:
		# Blending out of a landing's ring: no step at its edge (check_drape).
		c.x = lerpf(h, c.x, land)
	if c.y < 1.5:
		# On the floor the tracks' smooth floor wins even within half a metre of the grid (railway
		# step 1, 2026-12-06: the grid's 0.5 m ripples every 10 m under Ochota's tracks were ridden
		# as a wobble). It used to be left to the grid there for check_drape's areas; see ADR-0020.
		return minf(h, c.x)
	# Below a set-back wall the wall holds the ground (rail_cut.gd HELD_KIND): Ochota's footway along
	# the wall's top lifted 3 m terraces in front of its face (build 20 M2).
	if c.y > 2.0 and c.y < 2.5:
		return c.x
	if h > g + 0.05:
		return h
	# By a bridge over the cut the bank never digs under the grid: its abutment stands on the
	# rim (Grójecka's viaduct by Ochota: the lanes ran off the deck end onto the bank).
	if c.x < g and _by_cut_deck(x, z):
		return g
	return c.x


## The cut's height where (x, z) lies on the floor or behind the wall of a slot whose floor is known
## (rail_cut.gd FLOORS), else NAN: there the cut wins over the decks' approaches (`_fill_height`).
func _slot_floor(x: float, z: float) -> float:
	var p := Vector2(x, z)
	if not _cut.has(p) or not RailCut.has_known_floor(p) or _over_tunnel(x, z):
		return NAN
	var c: Vector3 = _cut.at(x, z, _grid_height(x, z))
	# The floor and the walls' foot (kind 2 behind a wall's face): the service bridges' approach
	# fills poked out of the wall faces as tan shards (F's shot, 2026-12-03).
	return c.x if c.y >= 0.5 and c.y < 2.5 else NAN


## Whether (x, z) lies in one of Trains.all_tunnels() (the rails are cut there, `trim_rails`).
func _over_tunnel(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for t: Array in _tunnel_polys:
		if not (t[0] as Rect2).has_point(p) or not Geometry2D.is_point_in_polygon(p, t[1]):
			continue
		# Within TUNNEL_CAP of the line the rails are cut on, the cutting runs on: the mouth's floor
		# and the end wall stand there (the rails' own trimmed ends lie on the line).
		var poly: PackedVector2Array = t[1]
		var near := false
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < TUNNEL_CAP:
				near = true
				break
		if not near:
			return true
	return false


## Whether a mapped fence or wall stands down in the railway cutting (rail_cut.gd): most of its
## points and midpoints on the cutting's floor or walls, 2 m or more under the grid. OSM draws the
## WKD slot's fences by Varso on its edges, 7.5 m apart, inside the floor the tracks need: they
## stood on the floor between the trains (F 2026-12-03). The cutting draws its own walls, parapets
## and fences (`_build_cutting`), so these are left out (city_barriers.gd build_barriers).
func in_cutting(flat: Array) -> bool:
	if _cut.tracks.is_empty() or flat.size() < 4:
		return false
	var pts := _pts(flat)
	var probes := PackedVector2Array()
	for i in pts.size():
		probes.append(pts[i])
		if i + 1 < pts.size():
			probes.append((pts[i] + pts[i + 1]) * 0.5)
	var down := 0
	for q in probes:
		if not _cut.has(q):
			continue
		var g := _grid_height(q.x, q.y)
		var c: Vector3 = _cut.at(q.x, q.y, g)
		if c.y >= 0.5 and c.y < 2.5 and c.x < g - 2.0:
			down += 1
	return down * 2 > probes.size()


## How far into a tunnel's polygon the cutting still shapes the ground (the mouth is 3.5 m deep,
## rail_cut.gd's floor reaches FLOOR_W past a track's end, then its end wall). Less lifts the grid's
## 2 m cells into a ridge in front of the mouth; the headwall's roof (RAIL_MOUTH_DEEP) covers the
## strip from above, where an open slot showed between the headwall and the street (F 2026-11-17).
const TUNNEL_CAP := 6.0


## [box, polygon] a tunnel, made when the builder is made (read from the streamer's thread too).
var _tunnel_polys: Array = _make_tunnel_polys()


static func _make_tunnel_polys() -> Array:
	var out: Array = []
	for t: Array in Trains.all_tunnels():
		var poly := PackedVector2Array(t)
		var r := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			r = r.expand(q)
		out.append([r, poly])
	return out


## Deck segments over the cut box by 16 m cell (_index_cut_decks, after the decks load).
@export_storage var _cut_deck_cells := {}
const CUT_DECK_REACH := 7.0


func _index_cut_decks() -> void:
	_cut_deck_cells.clear()
	_cut_landings.clear()
	for d: Dictionary in _decks:
		if d.get("at_grade", false) or not _cut.touches((d["box"] as Rect2).grow(20.0)):
			continue
		var pts: PackedVector2Array = d["pts"]
		var w := maxf(float(d["l"]), float(d["r"])) + CUT_DECK_REACH
		var hs: PackedFloat32Array = d["h"]
		for k: int in [0, pts.size() - 1]:
			if hs.size() == pts.size() and absf(hs[k] - _grid_height(pts[k].x, pts[k].y)) < 2.0:
				# A footbridge's landing (negative radius) never holds the tracks' floor up
				# (`_fill_height`); a street's may: the street there covers the line.
				var foot := 1.0 if str(d.get("k", "")) != "path" else -1.0
				_cut_landings.append(Vector3(pts[k].x, pts[k].y, foot * (maxf(float(d["l"]), float(d["r"])) + 4.0)))
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var lo := a.min(b) - Vector2.ONE * w
			var hi := a.max(b) + Vector2.ONE * w
			for cz in range(floori(lo.y / 16.0), floori(hi.y / 16.0) + 1):
				for cx in range(floori(lo.x / 16.0), floori(hi.x / 16.0) + 1):
					var list: PackedVector3Array = _cut_deck_cells.get(Vector2i(cx, cz), PackedVector3Array())
					list.append_array(PackedVector3Array([Vector3(a.x, a.y, w), Vector3(b.x, b.y, w)]))
					_cut_deck_cells[Vector2i(cx, cz)] = list


## Whether (x, z) is on the cutting's floor (rail_cut.gd kind 1) more than LANDING_OVER_FLOOR
## under `h`: the tracks' own bed, which no apron or landing raises.
func _deep_floor(x: float, z: float, h: float) -> bool:
	var c: Vector3 = _cut.at(x, z, _grid_height(x, z))
	return c.y >= 0.5 and c.y < 1.5 and h - c.x > LANDING_OVER_FLOOR


## The cutting's floor this far under the ground is the tracks' own bed (`_deep_floor`).
const LANDING_OVER_FLOOR := 1.0


## Where a deck over the cut box lands on the ground (an end within 2 m of the grid): the ground
## round it keeps its height, cut or not (the car rolls off the deck there).
@export_storage var _cut_landings := PackedVector3Array()


## 0 within a landing's ring, rising to 1 over LANDING_BLEND past it.
const LANDING_BLEND := 6.0


func _landing_blend(x: float, z: float, deep := false) -> float:
	var t := 1.0
	for e in _cut_landings:
		if deep:
			# On the tracks' own floor no landing holds the ground: a footbridge's (railway step 1,
			# Ochota), nor a street's (build 20: where a street covers the tracks it is a covered
			# way, Trains.COVERED; its corner held the outer track 6 m up at Plac Zawiszy's mouth).
			continue
		var r := absf(e.z) + LANDING_BLEND
		if absf(x - e.x) < r and absf(z - e.y) < r:
			t = minf(t, clampf((Vector2(x - e.x, z - e.y).length() - absf(e.z)) / LANDING_BLEND, 0.0, 1.0))
	return t


func _by_cut_deck(x: float, z: float) -> bool:
	var list: PackedVector3Array = _cut_deck_cells.get(Vector2i(floori(x / 16.0), floori(z / 16.0)), PackedVector3Array())
	var p := Vector2(x, z)
	for k in range(0, list.size(), 2):
		var a := Vector2(list[k].x, list[k].y)
		var b := Vector2(list[k + 1].x, list[k + 1].y)
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < list[k].z:
			return true
	return false


func _near_apron(x: float, z: float) -> bool:
	if _apron_cells.is_empty():
		return false
	var list: PackedInt32Array = _apron_cells.get((floori(x / FILL_CELL) + 1024) * 4096 + floori(z / FILL_CELL) + 1024,
			PackedInt32Array())
	for k in list:
		var a: PackedFloat32Array = _aprons[k]
		var along := (x - a[0]) * a[2] + (z - a[1]) * a[3]
		var lat := (z - a[1]) * a[2] - (x - a[0]) * a[3]
		if along >= -3.0 and along <= a[4] and lat >= -a[6] - 1.0 and lat <= a[7] + 1.0:
			return true
	return false


func _fill_height_base(x: float, z: float) -> float:
	return _fill_base(x, z, false)


## Whether a ground profile's corridor ("s" fills) set the ground at (x, z) (`_fill_base`).
func _set_hit_at(x: float, z: float) -> bool:
	return _fill_base(x, z, true) > 0.5


## The ground with the grid's approaches at (x, z): its height, or with `hit` 1.0 where a ground
## profile set it and 0.0 where not. Everything it works with is local (the NaN car, 2026-11-16):
## it used to say "a profile set it" through a member, `_set_hit`, written here and read back two
## lines later. The runtime city builds its sectors on the streamer's thread (sector_streamer.gd
## `_make`, the ground's `_drawn_corner`) while the car reads its height on the main thread, so the
## other thread's write could land between the two and the height came back as this function's
## NAN (set_h). A NaN y set through global_position makes the car's whole origin NaN under its
## parent: the first-10 replay's `car: state not a number` (check_height_threads.gd).
func _fill_base(x: float, z: float, hit: bool) -> float:
	var h := _grid_height(x, z)
	# A sunken place's floor (SUNKEN) wins over the grid and the approaches; a raised one (`raise`: a
	# quay's flat top the grid blurs into a slope) also where it is higher.
	if _sunk_box.has_point(Vector2(x, z)):
		var f := sunk_floor(x, z)
		if f < h or (f < INF and sunk_raised(x, z)):
			return 0.0 if hit else f
	if _fill_cells.is_empty():
		return 0.0 if hit else h
	var codes: PackedInt32Array = _fill_cells.get((floori(x / FILL_CELL) + 1024) * 4096 + floori(z / FILL_CELL) + 1024,
			PackedInt32Array())
	if codes.is_empty():
		return 0.0 if hit else h
	# Loop 3a: inside an approach's corridor the ground is its profile (never lower).
	# Loop 3e: inside a ground profile's ("s": the 1 m NMT's level of a way by a structure,
	# tools/bake_roads.py `_ground_profiles`) it is that level, up or down: the nearest one's,
	# its corridor with round joins (a disc at each vertex).
	var p := Vector2(x, z)
	var set_h := NAN
	var set_d := INF
	for code in codes:
		var d: Dictionary = _fills[code >> 12]
		var k := code & 4095
		var pts: PackedVector2Array = d["pts"]
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := ab.length_squared()
		if l2 < 0.000001:
			continue
		var hs: PackedFloat32Array = d["h"]
		var is_set: bool = d["s"]
		if is_set:
			var w := minf(float(d["l"]), float(d["r"]))
			var da := p.distance_to(a)
			if da <= w and da < set_d:
				set_h = hs[k]
				set_d = da
			var db := p.distance_to(pts[k + 1])
			if db <= w and db < set_d:
				set_h = hs[k + 1]
				set_d = db
		var u := (p - a).dot(ab) / l2
		if not is_set and ((u < 0.0 and k > 0) or (u > 1.0 and k < pts.size() - 2)):
			# TD-31: an approach's corridor has round joins too. Past one segment's end and before
			# the next one's start, on the outside of a bend, lies a wedge neither segment holds:
			# Most Poniatowskiego's west approach bends there and the car fell 1.3 m into it
			# (926.8, -130.2, a fall since the walk check's first run). Within the narrower half
			# width of the bend's vertex it is the vertex's level, where that stands more than
			# SEAM_DROP over the ground (an embankment; a fill a few cm over the grid keeps its
			# wedge, as the drawn ground under it does).
			var vi := k if u < 0.0 else k + 1
			var pv := p - pts[vi]
			if hs[vi] > h + SEAM_DROP and pv.length() <= minf(float(d["l"]), float(d["r"])) \
					and pv.dot(pts[vi] - pts[vi - 1]) > 0.0 and pv.dot(pts[vi + 1] - pts[vi]) < 0.0:
				h = hs[vi]  # past the segment in and before the segment out: the wedge itself
			continue
		if (u < 0.0 and k > 0) or (u > 1.0 and k < pts.size() - 2) or u < -0.05 or u > 1.05:
			continue
		var t := clampf(u, 0.0, 1.0)
		var lat := ab.cross(p - a) / sqrt(l2)
		if lat >= -float(d["l"]) and lat <= float(d["r"]):
			var v := lerpf(hs[k], hs[k + 1], t)
			if is_set:
				if absf(lat) < set_d:
					set_h = v
					set_d = absf(lat)
			else:
				h = maxf(h, v)
	if not is_nan(set_h):
		return 1.0 if hit else set_h
	return 0.0 if hit else h


## The GUGiK terrain grid alone (the two triangles per cell `_build_ground` draws).
func _grid_height(x: float, z: float) -> float:
	if _t_h.is_empty():
		return 0.0
	var step := float(_terrain["step"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	var fx := clampf((x - float(_terrain["x0"])) / step, 0.0, nx - 1.0001)
	var fz := clampf((z - float(_terrain["z0"])) / step, 0.0, nz - 1.0001)
	var i := int(fx)
	var j := int(fz)
	var u := fx - i
	var v := fz - j
	var h00 := _t_h[j * nx + i]
	var h10 := _t_h[j * nx + i + 1]
	var h01 := _t_h[(j + 1) * nx + i]
	var h11 := _t_h[(j + 1) * nx + i + 1]
	# The same two triangles per cell that _build_ground draws.
	if u >= v:
		return h00 + (h10 - h00) * u + (h11 - h10) * v
	return h00 + (h11 - h01) * u + (h01 - h00) * v


## The top surface at a point: the terrain, or the highest bridge deck over it.
func ground_height(x: float, z: float) -> float:
	var h := terrain_height(x, z)
	for d in _decks_at(x, z):
		h = maxf(h, d)
	return maxf(h, _seam_at(x, z, INF))  # a seam is a deck there (a start on PT-41's slit stands on it)


## Where a vehicle at height `near_y` drives: of the terrain and the decks over the
## point, the highest one it can step onto (a ramp rises gently; a deck 5 m over the
## road stays overhead). The car and the skid marks use it.
## F (2026-11-13, a screenshot at Most Poniatowskiego's west end): the bake lays a bridge's road,
## tram and footway as separate pieces with open strips between them where the drawn deck runs
## whole across; a car crossing one read the ground 5-10 m down and fell under the bridge. Those
## strips, the slits between approaches (PT-41) and the wedges at joints are seams now, found once
## at setup (`_make_seams`, TD-31); this used to search for the far side on every read (STRIP).
func drive_height(x: float, z: float, near_y: float) -> float:
	return _drive_level(x, z, near_y)


## The level a vehicle at near_y drives at (x, z): the decks, the seams, the ground, a tunnel floor.
func _drive_level(x: float, z: float, near_y: float, kerbs := true) -> float:
	var best := _terrain_under_plate(x, z)
	var plate := _plate_level(Vector2(x, z), best)
	if plate <= near_y + 1.2:
		best = plate
	var on_ground := true
	var feet := []
	var hs := _decks_at(x, z, feet)
	for k in hs.size():
		var d := hs[k]
		# G6: on a ramp's foot (its first DECK_FOOT metres from an end that stands on the ground)
		# a car on the ground beside it climbs on even where that ground lies lower than the
		# slab's step (it came in at an angle, off the approach's fill: it drove under the slab).
		var reach := near_y + 1.2
		if bool(feet[k]) and near_y >= d - DECK_FOOT_UP:
			reach = d
		if d <= reach and d > best:
			best = d
			on_ground = false
	# TD-31 PR 3: a seam (a strip between two pieces at about one level, `_make_seams`) is a deck there.
	var sh := _seam_at(x, z, near_y + 1.2)
	if sh > best:
		best = sh
		on_ground = false
	# Loop 3b: in a tunnel's corridor, a vehicle down at its floor drives the floor.
	var t := tunnel_floor(x, z, near_y)
	if not is_nan(t):
		return t
	# Loop 3b-2: on a traffic island or a grass median the car rides KERB_UP higher.
	if kerbs and on_ground and not _raise_cells.is_empty():
		best += raise_at(x, z)
	return best


## Loop 3b-2: kerbs you feel. The raised ground at street level: traffic islands and grass
## medians and traced lawn pads, and the kerb lines, in RAISE_CELL cells.
## Stored in the scene so the prebuilt city has them too. drive_height lifts the car
## onto a raised surface; the car (car.gd kerb_feel) loses a
## little speed with a bounce when it hops a kerb line and rolls slower on the raised ground.
## Traffic keeps to its lanes (lane_graph heights) and never feels them.
const RAISE_CELL := 8.0
@export_storage var _raise_polys: Array[PackedVector2Array] = []
@export_storage var _raise_heights := PackedFloat32Array()
@export_storage var _raise_cells := {}
@export_storage var _kerb_segs := PackedVector2Array()
@export_storage var _kerb_cells := {}


func _index_raised() -> void:
	_raise_polys.clear()
	_raise_heights.clear()
	_raise_cells.clear()
	_kerb_segs.clear()
	_kerb_cells.clear()
	var raised: Array[PackedVector2Array] = []
	# The outlines a car hops: a median is stored as a strip of quads (its height), but only the
	# strip's own edge is a kerb, never the seams between its cross-sections.
	var rings: Array[PackedVector2Array] = []
	for a in data.get("islands", []):
		if int(a.get("dk", -1)) < 0:
			raised.append(_pts(a["p"]))
			rings.append(raised[-1])
	for m in data.get("medians", []):
		if m["k"] != "grass" or int(m.get("dk", -1)) >= 0:
			continue
		var s4: Array = m["s"]
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in range(0, s4.size() - 3, 4):
			left.append(Vector2(s4[i], s4[i + 1]))
			right.append(Vector2(s4[i + 2], s4[i + 3]))
			if i > 0:
				var k := left.size() - 1
				raised.append(PackedVector2Array([left[k - 1], right[k - 1], right[k], left[k]]))
		right.reverse()
		left.append_array(right)
		rings.append(left)
	var roadside_count := raised.size()
	raised.append_array(_ground_beds)
	rings.append_array(_ground_beds)
	for i in raised.size():
		var poly := raised[i]
		if poly.size() < 3:
			continue
		var id := _raise_polys.size()
		_raise_polys.append(poly)
		_raise_heights.append(KERB_UP if i < roadside_count else BED_HEIGHT)
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		for cz in range(floori(box.position.y / RAISE_CELL), floori(box.end.y / RAISE_CELL) + 1):
			for cx in range(floori(box.position.x / RAISE_CELL), floori(box.end.x / RAISE_CELL) + 1):
				var key := Vector2i(cx, cz)
				var list: PackedInt32Array = _raise_cells.get(key, PackedInt32Array())
				list.append(id)
				_raise_cells[key] = list
	for ring in rings:
		if ring.size() < 3:
			continue
		for i in ring.size():
			_add_ring_kerb(ring[i], ring[(i + 1) % ring.size()])
	for k in data.get("kerbs", []):
		if int(k.get("dk", -1)) < 0:
			for line in _road_kerb_runs(_pts(k["p"])):
				_add_kerb_line(line)


## One edge of a raised outline as a kerb line, but for the stretches (RING_STEP m each) where the raised
## ground runs on over it.
const RING_STEP := 2.0
func _add_ring_kerb(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / RING_STEP))
	var from := -1
	for k in n + 1:
		var kerb := k < n and not _level_across(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n))
		if kerb and from < 0:
			from = k
		elif not kerb and from >= 0:
			_add_kerb_line(PackedVector2Array([a.lerp(b, float(from) / n), a.lerp(b, float(k) / n)]))
			from = -1


## Whether the raised ground runs on at one height over the outline's edge a-b (a median that starts
## where another ends): there is no kerb to hop there.
func _level_across(a: Vector2, b: Vector2) -> bool:
	var off := (b - a).normalized().orthogonal() * 0.15
	for t: float in [0.2, 0.5, 0.8]:
		var p := a.lerp(b, t)
		var h := raise_at(p.x + off.x, p.y + off.y)
		if h <= 0.0 or h != raise_at(p.x - off.x, p.y - off.y):
			return false
	return true


func _add_kerb_line(poly: PackedVector2Array) -> void:
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		if a.distance_squared_to(b) < 0.0004:
			continue
		var id := _kerb_segs.size() / 2
		_kerb_segs.append(a)
		_kerb_segs.append(b)
		var lo := a.min(b)
		var hi := a.max(b)
		for cz in range(floori(lo.y / RAISE_CELL), floori(hi.y / RAISE_CELL) + 1):
			for cx in range(floori(lo.x / RAISE_CELL), floori(hi.x / RAISE_CELL) + 1):
				var key := Vector2i(cx, cz)
				var list: PackedInt32Array = _kerb_cells.get(key, PackedInt32Array())
				list.append(id)
				_kerb_cells[key] = list


## The amount a raised surface stands above the road at (x, z).
func raise_at(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var ids: Variant = _raise_cells.get(Vector2i(floori(x / RAISE_CELL), floori(z / RAISE_CELL)))
	if ids == null:
		return 0.0
	for id: int in ids:
		if Geometry2D.is_point_in_polygon(p, _raise_polys[id]):
			return _raise_heights[id] if id < _raise_heights.size() else KERB_UP
	return 0.0


## Loop 3b-2: for a car that moved from `from` to `to` at height y: x = the raise under `to`
## (raise_at), y = 1 if the move crossed a kerb line. Nothing on a deck or in a tunnel (the car
## more than a little over or under the street).
func kerb_feel(from: Vector2, to: Vector2, y: float) -> Vector2:
	if _kerb_cells.is_empty() and _raise_cells.is_empty():
		return Vector2.ZERO
	var g := terrain_height(to.x, to.y)
	if y > g + KERB_UP + 0.4 or y < g - 0.4:
		return Vector2.ZERO
	var crossed := 0.0
	var c0 := Vector2i(floori(from.x / RAISE_CELL), floori(from.y / RAISE_CELL))
	var c1 := Vector2i(floori(to.x / RAISE_CELL), floori(to.y / RAISE_CELL))
	for cz in range(mini(c0.y, c1.y), maxi(c0.y, c1.y) + 1):
		for cx in range(mini(c0.x, c1.x), maxi(c0.x, c1.x) + 1):
			for id: int in _kerb_cells.get(Vector2i(cx, cz), PackedInt32Array()):
				if Geometry2D.segment_intersects_segment(from, to, _kerb_segs[id * 2], _kerb_segs[id * 2 + 1]) != null:
					crossed = 1.0
					break
			if crossed > 0.0:
				break
		if crossed > 0.0:
			break
	return Vector2(raise_at(to.x, to.y), crossed)


## Loop 3b: the floor of the tunnel whose corridor holds (x, z), for a vehicle at height
## near_y that is at it (within 1.2 m); NAN otherwise (on the street over a tunnel, the
## street; at the portal the floor meets the open road's height).
func tunnel_floor(x: float, z: float, near_y: float) -> float:
	if _tunnels.is_empty():
		return NAN
	var p := Vector2(x, z)
	for d in _tunnels:
		if not (d["box"] as Rect2).has_point(p):
			continue
		var hit := _deck_hit(d, p)
		if hit.z > 0.0 and near_y <= hit.x + 1.2 and near_y >= hit.x - 1.2:
			return hit.x
	return NAN


## Loop 3b: the floor of a tunnel whose corridor holds (x, z), whatever the height (NAN when
## none): main.gd's --tunnel start.
func tunnel_floor_under(x: float, z: float) -> float:
	for d in _tunnels:
		if (d["box"] as Rect2).has_point(Vector2(x, z)):
			var hit := _deck_hit(d, Vector2(x, z))
			if hit.z > 0.0:
				return hit.x
	return NAN


## Loop 3b: a vehicle at (x, y, z) is inside a tunnel (on its floor, more than 2 m under the
## ground): main.gd shows the car through the ground then (its x-ray).
func in_tunnel(x: float, z: float, y: float) -> bool:
	var t := tunnel_floor(x, z, y)
	return not is_nan(t) and terrain_height(x, z) - t > 2.0


## F (2026-11-08): the tunnel cutaway's corridor round a vehicle at (x, y, z) in a tunnel: the
## tunnel's centre line from `reach` m behind it to `reach` m ahead, as `chords` chords (a.xz, b.xz)
## with each one's left and right half width less TUNNEL_CUT_INSET (so the cut edge lies just inside
## the side walls, whose tops stand 0.2 m under the ground: no gap over a wall's top shows the void
## outside). Empty when the vehicle is not in a tunnel. tunnel_cut.gdshaderinc uses it (main.gd);
## the result is [chords (PackedVector4Array), half widths (PackedVector2Array), the floor's height].
const TUNNEL_CUT_INSET := 0.3
func tunnel_cut_chords(x: float, z: float, y: float, reach: float, chords: int) -> Array:
	var p := Vector2(x, z)
	for d in _tunnels:
		if not (d["box"] as Rect2).has_point(p):
			continue
		var hit := _deck_hit(d, p)
		if hit.z <= 0.0 or y > hit.x + 1.2 or y < hit.x - 1.2 or terrain_height(x, z) - hit.x <= 2.0:
			continue
		var pts: PackedVector2Array = d["pts"]
		var cum: PackedFloat32Array = d["cum"]
		# The vehicle's distance along the line: its nearest chord's, projected.
		var along := 0.0
		var best := INF
		for k in pts.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, pts[k], pts[k + 1])
			var d2 := q.distance_squared_to(p)
			if d2 < best:
				best = d2
				along = cum[k] + q.distance_to(pts[k])
		var s0 := maxf(along - reach, 0.0)
		var s1 := minf(along + reach, cum[cum.size() - 1])
		var segs := PackedVector4Array()
		var sides := PackedVector2Array()
		var l := float(d["l"]) + 0.3 - TUNNEL_CUT_INSET
		var r := float(d["r"]) + 0.3 - TUNNEL_CUT_INSET
		var prev := _line_at(pts, cum, s0)
		for k in range(1, chords + 1):
			var nxt := _line_at(pts, cum, lerpf(s0, s1, float(k) / float(chords)))
			segs.append(Vector4(prev.x, prev.y, nxt.x, nxt.y))
			sides.append(Vector2(l, r))
			prev = nxt
		return [segs, sides, hit.x]
	return []


## The point `s` m along a polyline with running lengths `cum`.
func _line_at(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	for k in pts.size() - 1:
		if s <= cum[k + 1] or k == pts.size() - 2:
			var span := cum[k + 1] - cum[k]
			return pts[k].lerp(pts[k + 1], clampf((s - cum[k]) / span, 0.0, 1.0) if span > 0.0 else 0.0)
	return pts[0]


## GAMEPLAY_PLAN 3.5 (0.3): a bridge or viaduct deck stands between the point `at` (the car's
## middle) and the camera, `to_cam` the unit direction up to it (the ortho camera's back axis):
## the ray meets a deck's slab (from UNDER_DECK_SLAB under its road to its parapet's top) between
## UNDER_DECK and UNDER_DECK_TOP m over the point. Trasa Łazienkowska over Łazienkowska and
## Myśliwiecka, Most Łazienkowski's land spans, the Poniatowski viaduct: main.gd shows the car
## through the deck then, as in a tunnel. A car beside a deck, or under one the camera sees past,
## stays drawn as it is. Up to ~18 deck lookups (drive_height does one): main.gd asks every
## DECK_XRAY_EVERY frames.
func deck_hides(at: Vector3, to_cam: Vector3) -> bool:
	if to_cam.y < 0.05 or _decks.is_empty():
		return false
	if _deck_cells.is_empty():
		_index_decks()
	# Most of the map has no deck near: the deck cells along the ray first (4 points, under a
	# cell apart), the costly corridor tests only if one holds a deck.
	var any := false
	for k in 4:
		var q := at + to_cam * (lerpf(UNDER_DECK, UNDER_DECK_TOP, k / 3.0) / to_cam.y)
		if _deck_any.has(Vector2i(floori(q.x / DECK_CELL), floori(q.z / DECK_CELL))):
			any = true
			break
	if not any:
		return false
	var h := UNDER_DECK
	while h <= UNDER_DECK_TOP:
		var p := at + to_cam * (h / to_cam.y)
		var y := at.y + h
		for d in _decks_at(p.x, p.z):
			if y >= d - UNDER_DECK_SLAB and y <= d + 1.0:
				return true
		h += UNDER_DECK_SLAB * 0.75
	return false


## A dry post pass can still march rays over water. Use the mapped polygons so
## an inland view does not match the bounding rectangle of a bend in the river.
func water_in_view(camera: Camera3D) -> bool:
	if camera == null:
		return false
	if not _water_indexed:
		_water_indexed = true
		var whole := index_data if not index_data.is_empty() else data
		for area: Dictionary in whole.get("areas", []):
			if area["k"] == "water":
				_index_reflective_water(area["p"])
		for ring: Array in whole.get("reflection_fountains", []):
			_index_reflective_water(ring)
		for surface: Dictionary in whole.get("surfaces", []):
			if surface["k"] == "fountain":
				_index_reflective_water(surface["p"])
	var planes := camera.get_frustum()
	for i in range(0, _water_triangles.size(), 3):
		var inside := true
		for plane in planes:
			# The shader reads a filtered surface map, and the water mesh follows the terrain grid.
			if minf(plane.distance_to(_water_triangles[i]), minf(plane.distance_to(_water_triangles[i + 1]),
					plane.distance_to(_water_triangles[i + 2]))) > 2.0:
				inside = false
				break
		if inside:
			return true
	return false


func _index_reflective_water(flat: Array) -> void:
	var ring := _pts(flat)
	if ring.size() > 1 and ring[0] == ring[-1]:
		ring.resize(ring.size() - 1)
	var vertices := PackedVector3Array()
	for p in ring:
		vertices.append(Vector3(p.x, terrain_height(p.x, p.y), p.y))
	for i in Geometry2D.triangulate_polygon(ring):
		_water_triangles.append(vertices[i])


## Loop 10a: how far into the water (river, pond or fountain) a point lies, in metres from
## the nearest dry texel, interpolated between the 2 m texels' centres; 0 on dry land and
## off the map. Four byte reads: cheap enough for the car every frame.
func shore_distance(x: float, z: float) -> float:
	if _shore.is_empty():
		if _shore_zip.is_empty():
			return 0.0
		_shore = _shore_zip.decompress(_shore_size.x * _shore_size.y, FileAccess.COMPRESSION_ZSTD)
	var px := water_rect.z / maxf(_shore_size.x, 1)
	var fx := (x - water_rect.x) / px - 0.5
	var fz := (z - water_rect.y) / px - 0.5
	var i := floori(fx)
	var j := floori(fz)
	if i < 0 or j < 0 or i >= _shore_size.x - 1 or j >= _shore_size.y - 1:
		return 0.0
	var k := j * _shore_size.x + i
	var u := fx - i
	var near := lerpf(_shore[k], _shore[k + 1], u)
	var far := lerpf(_shore[k + _shore_size.x], _shore[k + _shore_size.x + 1], u)
	return lerpf(near, far, fz - j) * 0.25


## Loop 10a: how far past the water's edge a vehicle's centre must be to count as in the water
## (metres, from shore_distance). The first water texel's centre lies 0-2 m past the mapped
## edge, so this is ~1-2.5 m in: a car stopped by the shore edge (its centre a metre or two
## inland) never counts, a car that rolled in does.
const WET := 2.5


## Loop 10a: a vehicle at height y over (x, z) is in the water: well past the water's edge
## and down at the water's level (a bridge deck over the river is not the water).
func in_water(x: float, z: float, y: float) -> bool:
	if shore_distance(x, z) < WET or y >= terrain_height(x, z) + 0.5:
		return false
	# A vehicle on a tunnel's floor, under the river's edge, is under the water, not in it
	# (Tunel Wisłostrady at (527,-671): the car "splashed" and was towed).
	return not in_tunnel(x, z, y)


## Loop 10a: the nearest dry point to (x, z) inside the edge walls (the point itself when it
## is dry): 72 rays out, each jumping ahead by the water's own distance to the shore (shore
## distance is a distance field: a few hundred lookups even from mid-river).
func nearest_dry(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	if shore_distance(x, z) == 0.0:
		return p
	var best := p
	var best_r := 800.0
	for k in 72:
		var d := Vector2.from_angle(TAU * k / 72.0)
		var r := 0.0
		while r < best_r:
			var q := p + d * r
			if not in_map(q, -6.0):
				break
			var w := shore_distance(q.x, q.y)
			if w == 0.0:
				best_r = r
				best = q
				break
			r += maxf(w - 2.0, 1.0)
	return best


## 2026-12-05: where the tow puts a car back on the natural bank it drove in from when no lane is
## near (a wide beach: Poniatówka's lane is 230 m off through the trees): BEACH_BACK m inland of
## `dry` (where it last stood on dry land), away from `wet` (where it sank), facing inland;
## [position, yaw], or [] when `dry` is not by a natural bank or that is not dry ground inside the
## map (then the caller takes the nearest junction).
const BEACH_BACK := 8.0
func beach_spot(dry: Vector3, wet: Vector3) -> Array:
	var d := Vector2(dry.x - wet.x, dry.z - wet.z)
	if dry == Vector3.INF or d.length() < 0.1 or not natural_bank(Vector2(dry.x, dry.z), BEACH_BACK):
		return []
	d = d.normalized()
	for back in [BEACH_BACK, BEACH_BACK * 0.5, 0.0]:
		var p: Vector2 = Vector2(dry.x, dry.z) + d * back
		if in_map(p, -6.0) and shore_distance(p.x, p.y) == 0.0 and not in_water(p.x, p.y, dry.y):
			return [Vector3(p.x, drive_height(p.x, p.y, dry.y), p.y), atan2(-d.x, -d.y)]
	return []


## 2026-12-05: whether (x, z) is within `reach` m of a natural bank's run (a beach or a green
## bank: no stone, no wall; the car drives in there on purpose). check_water.gd's part 1 and 4.
func natural_bank(p: Vector2, reach := 8.0) -> bool:
	for k in _natural_runs.size():
		if not _natural_boxes[k].grow(maxf(reach - 8.0, 0.0)).has_point(p):
			continue
		var poly := _natural_runs[k]
		for i in poly.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, poly[i], poly[i + 1]).distance_to(p) <= reach:
				return true
	return false


## Heights of the deck pieces whose corridor holds the point (usually none). With `feet`, also
## whether each one is on a ramp's foot there (G6: `_index_deck_feet`), in the same order.
## `skip_rail` leaves out the railway's own decks (kind "rail"): what stands over or under a track.
func _decks_at(x: float, z: float, feet = null, skip_rail := false) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if _decks.is_empty():
		return out
	if _deck_cells.is_empty():
		_index_decks()
	var codes: PackedInt32Array = _deck_any.get(Vector2i(floori(x / DECK_CELL), floori(z / DECK_CELL)), PackedInt32Array())
	if codes.is_empty():
		return out
	var p := Vector2(x, z)
	# The nearest segment of each piece near here, then whether p is in its corridor.
	var near := {}
	for code in codes:
		var i := code >> 12
		var k := code & 4095
		var pts: PackedVector2Array = _decks[i]["pts"]
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := maxf(ab.length_squared(), 0.000001)
		var u := (p - a).dot(ab) / l2
		var d2 := p.distance_squared_to(a + ab * clampf(u, 0.0, 1.0))
		if not near.has(i) or d2 < float(near[i][0]):
			near[i] = [d2, k, u]
	for i: int in near:
		var d: Dictionary = _decks[i]
		if d.get("at_grade", false) or (skip_rail and str(d.get("k", "road")) == "rail"):
			continue
		var k: int = near[i][1]
		var u: float = near[i][2]
		var pts: PackedVector2Array = d["pts"]
		if (k == 0 and u < 0.0) or (k == pts.size() - 2 and u > 1.0):
			# Past the deck's end. On the outside of a bend at a joint a point can be past one
			# piece's end and before the next one's start (loop 3d-1: Most Świętokrzyski's pylon
			# joint dropped the car 7.6 m to the river): a seam holds that wedge (TD-31).
			continue
		var ab := pts[k + 1] - pts[k]
		var lat := ab.cross(p - pts[k]) / maxf(ab.length(), 0.001)
		if lat >= -float(d["l"]) and lat <= float(d["r"]):
			var hs: PackedFloat32Array = d["h"]
			out.append(lerpf(hs[k], hs[k + 1], clampf(u, 0.0, 1.0)))
			if feet != null:
				if _deck_feet.is_empty():
					_index_deck_feet()
				var cum: PackedFloat32Array = d["cum"]
				var s := cum[k] + clampf(u, 0.0, 1.0) * (cum[k + 1] - cum[k])
				(feet as Array).append(((_deck_feet[i] & 1) != 0 and s <= DECK_FOOT)
						or ((_deck_feet[i] & 2) != 0 and cum[cum.size() - 1] - s <= DECK_FOOT))
	return out


## Whether (x, z) lies on Kładka Abakanowicz or within 2 m of its edge (tools/kladka.py's `kl` pieces):
## what the bake stood on the living street it was (lamp posts) does not stand there.
func _on_kladka(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for d: Dictionary in _decks:
		if int(d["kl"]) == 0 or not (d["box"] as Rect2).grow(2.0).has_point(p):
			continue
		var pts: PackedVector2Array = d["pts"]
		for k in pts.size() - 1:
			var ab := pts[k + 1] - pts[k]
			var u := clampf((p - pts[k]).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
			if p.distance_to(pts[k] + ab * u) < maxf(float(d["l"]), float(d["r"])) + 2.0:
				return true
	return false


## Whether every point of a plan line lies on Wiadukt Markiewicza's ring (landmarks/karowa.gd
## `mk_covers`): the bake's deck, walls and portals there are left to the landmark.
static func _on_markiewicz(pts: PackedVector2Array) -> bool:
	if pts.is_empty():
		return false
	for p in pts:
		if not Landmarks.mk_covers(p):
			return false
	return true


## Karowa's lamps are tall black posts with a curved hook and a hanging head (the single pendant;
## Mapillary 2019-2026), from the viaduct's west end down the loop and the lower road to the bend
## at the escarpment's foot (KAROWA_LANTERNS), and up the street past 14/16 and 18 (KAROWA_UPPER).
## Points [x, z] of the street's line.
const KAROWA_LANTERNS := [Vector2(-358.0, -918.0), Vector2(-345.0, -903.0), Vector2(-330.0, -899.0),
		Vector2(-308.0, -910.0), Vector2(-298.0, -930.0), Vector2(-305.0, -960.0), Vector2(-330.0, -984.0),
		Vector2(-352.0, -976.0), Vector2(-358.0, -962.0), Vector2(-348.0, -945.0), Vector2(-338.0, -935.0),
		Vector2(-322.0, -905.0), Vector2(-316.0, -888.0), Vector2(-296.0, -886.0), Vector2(-283.0, -907.0),
		Vector2(-276.0, -930.0), Vector2(-280.0, -950.0), Vector2(-293.0, -974.0)]
const KAROWA_UPPER := [Vector2(-356.0, -916.0), Vector2(-384.0, -954.0), Vector2(-401.0, -962.0),
		Vector2(-417.0, -960.0), Vector2(-489.0, -920.0)]
const KAROWA_LANTERN_REACH := 9.0


## The pendant fixture [yaw, kind] of a lamp at `at` on Karowa, its hook towards the street's
## line; empty for a lamp that is not on Karowa.
static func _karowa_fixture(at: Vector2) -> Array:
	if at.x < -495.0 or at.x > -265.0 or at.y < -995.0 or at.y > -875.0:
		return []
	var best := KAROWA_LANTERN_REACH
	var to := Vector2.ZERO
	for line: Array in [KAROWA_LANTERNS, KAROWA_UPPER]:
		for i in line.size() - 1:
			var c := Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])
			if c.distance_to(at) < best:
				best = c.distance_to(at)
				to = c - at
	if best >= KAROWA_LANTERN_REACH:
		return []
	return [atan2(-to.y, to.x), "single_pendant"]


## The height of deck group g at a point (its nearest piece, projected onto it), or the
## terrain for g < 0. Things baked onto a bridge (markings, kerbs, tram tracks) use it.
## PT-18: the nearest point of deck group g's centrelines to p (p itself when there is none).
func _deck_centre(g: int, p: Vector2) -> Vector2:
	if _deck_cells.is_empty():
		_index_decks()
	var best := INF
	var out := p
	var cell := Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for code: int in _deck_cells.get(Vector3i(cell.x + dx, cell.y + dz, g), PackedInt32Array()):
				var pts: PackedVector2Array = _decks[code >> 12]["pts"]
				var k := code & 4095
				var a := pts[k]
				var ab := pts[k + 1] - a
				var q := a + ab * clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
				if p.distance_squared_to(q) < best:
					best = p.distance_squared_to(q)
					out = q
	return out


## The height of deck group g's piece nearest (x, z) (the terrain for g < 0). TD-31 PR 4: `lanes`
## reads only the group's road and tram pieces, as a lane does (lane_graph `surface`): a group can
## hold a footway at another level, and Andersa's viaduct lanes read the path under it, 6.5 m down
## (check_walk LEVEL). Every piece if the group has no road or tram piece near.
func deck_height(g: int, x: float, z: float, lanes := false) -> float:
	if g < 0:
		return terrain_height(x, z)
	if _deck_cells.is_empty():
		_index_decks()
	var p := Vector2(x, z)
	var best := INF
	var h := terrain_height(x, z)
	var path := false
	var cell := Vector2i(floori(x / DECK_CELL), floori(z / DECK_CELL))
	# Segments of the group's pieces in this cell and around it; the far ones only if none.
	for pass_ in 2:
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for code: int in _deck_cells.get(Vector3i(cell.x + dx, cell.y + dz, g), PackedInt32Array()):
					var d: Dictionary = _decks[code >> 12]
					if lanes and not _lane_piece(d):
						continue
					var k := code & 4095
					var pts: PackedVector2Array = d["pts"]
					var a := pts[k]
					var ab := pts[k + 1] - a
					var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
					var d2 := p.distance_squared_to(a + ab * t)
					if d2 < best:
						best = d2
						var hs: PackedFloat32Array = d["h"]
						h = terrain_height(x, z) if d.get("at_grade", false) else lerpf(hs[k], hs[k + 1], t)
						path = d["k"] == "path" and not d.get("at_grade", false)
		if best < INF:
			if path and _plat_ready:
				var top := platform_top(x, z, true, g)
				if not is_nan(top) and absf(top - h) < 1.5:
					return top
			return h
		for d in _decks:
			if int(d["g"]) == g and (not lanes or _lane_piece(d)):
				var hit := _deck_hit(d, p)
				if hit.y < best:
					best = hit.y
					h = terrain_height(x, z) if d.get("at_grade", false) else hit.x
		if lanes and best == INF:
			return deck_height(g, x, z)
		return h
	return h


## A deck piece traffic drives on: a road's or a tram's (not a footway's or a railway's).
static func _lane_piece(d: Dictionary) -> bool:
	var k := str(d.get("k", "road"))
	return k == "road" or k == "tram"


## GAMEPLAY_PLAN 3.5 (deck_hides): the camera ray's heights over the car tested for a deck (from
## over the car's roof to the highest flyover over a street) and a deck's slab and girders under
## its road.
const UNDER_DECK := 2.5
const UNDER_DECK_TOP := 24.0
const UNDER_DECK_SLAB := 1.6

const DECK_CELL := 16.0
## (cell x, cell z, group) -> segment codes (piece << 12 | segment), built on first use;
## and per cell, every segment whose corridor reaches into it.
@export_storage var _deck_cells := {}
@export_storage var _deck_any := {}
## G6 (F: "when I was entering the bridge I went down under it"): a road deck piece's end that is
## no joint and stands within DECK_FOOT_STEP of the ground under its middle is a ramp's foot
## (bit 1 the first end, 2 the last). The ground beside the approach's fill can lie 1.5-2.4 m
## lower (Most Poniatowskiego's north ramps, Towarowa over the cutting, Wybrzeże Szczecińskie):
## a car coming in at an angle there was more than 1.2 m under the slab and drove on under it.
## On the first DECK_FOOT metres of a foot, a car up to DECK_FOOT_UP under the slab climbs on.
## check_drive's entries pass drives onto every foot across the deck's width.
@export_storage var _deck_feet := PackedByteArray()
const DECK_FOOT := 10.0
const DECK_FOOT_UP := 3.0
const DECK_FOOT_STEP := 1.2


func _index_deck_feet() -> void:
	if _deck_cells.is_empty():
		_index_decks()
	_deck_feet.resize(_decks.size())
	_deck_feet.fill(0)
	for i in _decks.size():
		var d: Dictionary = _decks[i]
		if String(d.get("k", "road")) != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		var n := pts.size()
		for end in 2:
			var bit := 1 if end == 0 else 2
			if (_deck_joints[i] & bit) != 0:
				continue
			var p := pts[0] if end == 0 else pts[n - 1]
			var h := hs[0] if end == 0 else hs[n - 1]
			if h - terrain_height(p.x, p.y) <= DECK_FOOT_STEP:
				_deck_feet[i] |= bit


func _index_decks() -> void:
	# Loop 3d-1: which piece ends meet another piece's end of the same deck (a joint).
	_deck_joints.resize(_decks.size())
	_deck_joints.fill(0)
	for i in _decks.size():
		var pi: PackedVector2Array = _decks[i]["pts"]
		for j in _decks.size():
			if j == i or int(_decks[j]["g"]) != int(_decks[i]["g"]):
				continue
			var pj: PackedVector2Array = _decks[j]["pts"]
			for e in [pj[0], pj[pj.size() - 1]]:
				if pi[0].distance_to(e) < 0.6:
					_deck_joints[i] |= 1
				if pi[pi.size() - 1].distance_to(e) < 0.6:
					_deck_joints[i] |= 2
	for i in _decks.size():
		var d: Dictionary = _decks[i]
		var pts: PackedVector2Array = d["pts"]
		var g := int(d["g"])
		var reach := maxf(float(d["l"]), float(d["r"])) + 1.0
		for k in pts.size() - 1:
			var lo := pts[k].min(pts[k + 1]) - Vector2.ONE * reach
			var hi := pts[k].max(pts[k + 1]) + Vector2.ONE * reach
			for cz in range(floori(lo.y / DECK_CELL), floori(hi.y / DECK_CELL) + 1):
				for cx in range(floori(lo.x / DECK_CELL), floori(hi.x / DECK_CELL) + 1):
					var key := Vector3i(cx, cz, g)
					var list: PackedInt32Array = _deck_cells.get(key, PackedInt32Array())
					list.append((i << 12) | k)
					_deck_cells[key] = list
					var key2 := Vector2i(cx, cz)
					var any: PackedInt32Array = _deck_any.get(key2, PackedInt32Array())
					any.append((i << 12) | k)
					_deck_any[key2] = any


## Against one deck piece: (height at the nearest point, squared distance to it,
## 1 if the point is inside its corridor else 0).
func _deck_hit(d: Dictionary, p: Vector2, parallel_to := Vector2.ZERO) -> Vector3:
	var pts: PackedVector2Array = d["pts"]
	var cum: PackedFloat32Array = d["cum"]
	var hs: PackedFloat32Array = d["h"]
	var best := INF
	var height := 0.0
	var inside := 0.0
	for k in pts.size() - 1:
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := ab.length_squared()
		if l2 < 0.000001:
			continue
		if parallel_to != Vector2.ZERO and absf(ab.dot(parallel_to)) < 0.8 * sqrt(l2):
			continue
		var u := (p - a).dot(ab) / l2
		var t := clampf(u, 0.0, 1.0)
		var q := a + ab * t
		var d2 := p.distance_squared_to(q)
		if d2 < best:
			best = d2
			height = lerpf(hs[k], hs[k + 1], t)
			var lat := ab.cross(p - a) / sqrt(l2)  # right of the line is +
			var along := cum[k] + t * (cum[k + 1] - cum[k])
			var ends := (k == 0 and u < 0.0) or (k == pts.size() - 2 and u > 1.0)
			inside = 1.0 if not ends and along >= 0.0 and lat >= -float(d["l"]) and lat <= float(d["r"]) else 0.0
	return Vector3(height, best, inside)


## F, 2026-11-05: footbridges over a road in a trench (Aleja Armii Ludowej, (380, 1500)) or over
## the Ochota cutting ((-2170, 880), (-2324, 927)) came down to the floor under them: the bake
## solved their height off the 10 m grid, which has the trench's floor between its two rims, so the
## deck sank 4-6 m below its ends onto the road or the tracks. A path deck whose lowest point
## sits within SAG_ON_GROUND of the ground and under the straight line between its ends by more
## than SAG_DIP is lifted onto that line (never lowered), a level bridge over the gap.
const SAG_DIP := 2.0
const SAG_ON_GROUND := 0.6


func _lift_sagging_deck(pts: PackedVector2Array, cum: PackedFloat32Array, hs: PackedFloat32Array) -> void:
	var n := pts.size()
	var total := cum[n - 1]
	if n < 3 or total < 1.0 or hs.size() != n:
		return
	var worst := 0.0
	var at := -1
	for i in range(1, n - 1):
		var dip := lerpf(hs[0], hs[n - 1], cum[i] / total) - hs[i]
		if dip > worst:
			worst = dip
			at = i
	if worst < SAG_DIP or hs[at] - terrain_height(pts[at].x, pts[at].y) > SAG_ON_GROUND:
		return
	for i in range(1, n - 1):
		hs[i] = maxf(hs[i], lerpf(hs[0], hs[n - 1], cum[i] / total))


## Footbridges over a rail yard (F, 2026-11-06: the kładka over Warszawa Główna, from Kolejowa
## to the towers on Jerozolimskie, came down to the ballast twice where OSM ties the stairs to
## its platforms): a path deck crossing RAIL_BRIDGE_MIN tracks holds RAIL_BRIDGE_CLEAR over the
## highest of them from its first track to its last (the catenary under it), its ends climbing
## to that from where they land. Each: {"pts", "cum", "h", "a", "b"} (the level run's ends along
## it), for the stairs and lifts down to the platforms (_build_footbridge_stairs).
const RAIL_BRIDGE_MIN := 4
const RAIL_BRIDGE_CLEAR := 7.4
var _rail_bridges: Array[Dictionary] = []


func _lift_rail_footbridge(pts: PackedVector2Array, cum: PackedFloat32Array, hs: PackedFloat32Array) -> void:
	var n := pts.size()
	if n < 2 or hs.size() != n:
		return
	var box := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q)
	var first := INF
	var last := -INF
	var top := -INF
	var count := 0
	for r: Dictionary in data.get("rails", []):
		if r.has("dk") and int(r["dk"]) >= 0:
			continue
		var f: Array = r["p"]
		for i in range(0, f.size() - 3, 2):
			var a := Vector2(f[i], f[i + 1])
			var b := Vector2(f[i + 2], f[i + 3])
			if not box.grow(1.0).intersects(Rect2(a, Vector2.ZERO).expand(b)):
				continue
			for k in n - 1:
				var x: Variant = Geometry2D.segment_intersects_segment(pts[k], pts[k + 1], a, b)
				if x == null:
					continue
				var along := cum[k] + pts[k].distance_to(x)
				first = minf(first, along)
				last = maxf(last, along)
				top = maxf(top, terrain_height((x as Vector2).x, (x as Vector2).y))
				count += 1
	if count < RAIL_BRIDGE_MIN:
		return
	var level := top + RAIL_BRIDGE_CLEAR
	var total := cum[n - 1]
	var a0 := maxf(first - 3.0, 0.0)
	var b0 := minf(last + 3.0, total)
	for i in n:
		var c := cum[i]
		var want := level
		if c < a0:
			want = lerpf(hs[0], level, c / a0)
		elif c > b0:
			want = lerpf(level, hs[n - 1], (c - b0) / maxf(total - b0, 0.01))
		hs[i] = maxf(hs[i], want)
	_rail_bridges.append({"pts": pts, "cum": cum, "h": hs, "a": a0, "b": b0})


func _load_decks() -> void:
	_decks.clear()
	_rail_bridges.clear()
	var data_decks: Dictionary = data.get("decks", {})
	var bridges := {}
	for piece: Dictionary in data_decks.get("pieces", []):
		if not _lane_piece(piece):
			continue
		var pts := _pts(piece["p"])
		for i in pts.size():
			if float(piece["h"][i]) - terrain_height(pts[i].x, pts[i].y) > 2.0:
				bridges[piece["g"]] = true
				break
	for piece in data_decks.get("pieces", []):
		var pts := _pts(piece["p"])
		var cum := PackedFloat32Array([0.0])
		for k in range(1, pts.size()):
			cum.append(cum[k - 1] + pts[k].distance_to(pts[k - 1]))
		var box := Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			box = box.expand(q)
		var reach := maxf(float(piece["l"]), float(piece["r"])) + 1.0
		var hs := PackedFloat32Array(piece["h"])
		var at_grade := false
		# A street's slab over a short tunnel (`st`) keeps the bake's level: its footways are the
		# street's pavement, not a footbridge held clear of the catenary (Plac Zawiszy, F 2026-11-16:
		# they stood 0.5 m proud of the slab between the tram and the carriageways).
		# The footbridge's pieces (tools/kladka.py `kl`) keep the bake's profile: its bays lie on the
		# main deck's line at the main deck's heights, and the landmark is built on them.
		if String(piece["k"]) == "path" and int(piece.get("st", 0)) != 1 and int(piece.get("kl", 0)) == 0:
			_lift_sagging_deck(pts, cum, hs)
			_lift_rail_footbridge(pts, cum, hs)
			# A bridge-tagged continuation that runs on the ground, e.g. the pavement under
			# the Andersa flyover. Keep its level for walkers, with no structural slab or rails.
			at_grade = bridges.has(piece["g"])
			for i in pts.size() if at_grade else 0:
				var q := pts[i]
				var mid := q.lerp(pts[maxi(0, i - 1)], 0.5)
				var mid_h := (hs[i] + hs[maxi(0, i - 1)]) * 0.5
				if absf(hs[i] - terrain_height(q.x, q.y)) > 0.35 or absf(mid_h - terrain_height(mid.x, mid.y)) > 0.35:
					at_grade = false
					break
		_decks.append({"pts": pts, "cum": cum, "h": hs, "l": float(piece["l"]),
				"r": float(piece["r"]), "g": int(piece["g"]), "k": String(piece["k"]),
				"o": PackedByteArray(piece.get("o", [])), "box": box.grow(reach),
				"rail": String(piece.get("rail", "")), "lp": PackedFloat32Array(piece.get("lp", [])),
				"st": int(piece.get("st", 0)) == 1, "kl": int(piece.get("kl", 0)), "at_grade": at_grade})


# --- sunken places ---------------------------------------------------------------------------

## Sunken places (F's aerial and photos, 2026-11-05): ground metres under the street within a
## few metres, which the 10 m GUGiK grid can only draw as a blurred slope (the Patelnia by Metro
## Centrum lay in a soft bowl; the Rotunda's stair to the underpass was a walled box at street
## level). Each: `ring`, the plan outline (the retaining walls' line); the floor falls from the
## grid's height at `a` (a stair's top) to `hb` at `b` (its foot), flat past either end, or lies
## flat at `hb` when `a` == `b`; `sub`, the drawn ground's sub-cells per 10 m cell there.
## terrain_height (the car, people, props) takes the floor inside the ring; the drawn ground
## (`_drawn_corner`) takes it over the ring grown by one sub-cell's diagonal, so no sub-cell's
## slope shows inside the walls (the band outside is under the coping the landmark site `sunken`
## lays, landmarks.gd, with the walls, stair treads and railings). A wall line (`lines` k wall)
## lying on a ring is the site's, so city_barriers.gd build_barriers leaves it out (SINK_WALL_REACH).
## Patelnia: the plaza (centrum.json `areas` k plaza) and Metro Centrum's pavilions (`landmarks`
## "Metro Centrum"), floor 10.0 (the grid's own bottom there, 9.9-10.2); its north-east stair to
## Marszałkowska (`steps` between the walls) and the wide west stair ("Schody Kokota"). Rotunda:
## the wedge between the planters north-west of Rotunda PKO, the stair down to its lower floor and
## the underpass (`steps` 11 m, 3.6 m down, then the landing under the Rotunda's edge).
const SUNKEN := [
	{"key": "patelnia", "sub": 10, "hb": 10.0, "a": Vector2(-911.5, 400.0), "b": Vector2(-911.5, 400.0),
		"ring": [Vector2(-884.1, 424.3), Vector2(-883.7, 422.1), Vector2(-884.9, 416.0), Vector2(-886.1, 410.0),
			Vector2(-887.7, 402.3), Vector2(-888.3, 401.5), Vector2(-885.5, 393.2), Vector2(-889.4, 376.1),
			Vector2(-892.8, 376.6), Vector2(-897.1, 377.7), Vector2(-901.5, 368.3), Vector2(-909.8, 372.5),
			Vector2(-928.5, 381.4), Vector2(-939.0, 386.2), Vector2(-934.3, 395.7), Vector2(-938.6, 397.7),
			Vector2(-933.2, 408.9), Vector2(-935.7, 410.1), Vector2(-938.1, 411.2), Vector2(-937.3, 413.6),
			Vector2(-937.3, 414.5), Vector2(-938.0, 416.3), Vector2(-939.5, 417.6), Vector2(-938.5, 420.5),
			Vector2(-937.4, 423.5), Vector2(-935.7, 422.9), Vector2(-931.4, 422.3), Vector2(-926.2, 422.4),
			Vector2(-919.0, 424.0), Vector2(-913.2, 425.9), Vector2(-908.4, 426.7), Vector2(-904.0, 426.6),
			Vector2(-894.9, 424.9), Vector2(-889.3, 424.2), Vector2(-886.2, 424.1)]},
	{"key": "patelnia_ne", "sub": 10, "hb": 10.0, "a": Vector2(-893.2, 367.0), "b": Vector2(-891.0, 377.0),
		"ring": [Vector2(-894.7, 368.2), Vector2(-891.3, 367.5), Vector2(-889.4, 376.1), Vector2(-892.8, 376.6)]},
	{"key": "patelnia_kokota", "sub": 10, "hb": 10.0, "a": Vector2(-952.4, 425.4), "b": Vector2(-938.6, 420.4),
		"ring": [Vector2(-939.5, 417.6), Vector2(-944.5, 419.4), Vector2(-951.8, 422.0), Vector2(-953.0, 426.9),
			Vector2(-949.7, 427.7), Vector2(-935.7, 422.9), Vector2(-937.4, 423.5), Vector2(-938.5, 420.5)]},
	{"key": "rotunda_stair", "sub": 10, "hb": NAN, "drop": 3.6, "a": Vector2(-819.6, 366.3), "b": Vector2(-815.5, 377.4),
		"ring": [Vector2(-820.5, 366.4), Vector2(-819.1, 365.9), Vector2(-813.4, 363.8), Vector2(-808.3, 377.8),
			Vector2(-810.0, 380.0), Vector2(-811.4, 382.2), Vector2(-812.4, 384.3), Vector2(-813.1, 386.8)]},
	# The underpass under Aleje Jerozolimskie at Emilii Plater (F, 2026-11-06: "add stairs and
	# arrange it like in real life with people going in and out"; site `underpass`, spec
	# docs/landmarks/specs/underpass-emilii-plater.md). `at`/`top`: a lower flight's top lies `top`
	# under the grid at `at` (the flight above's own top); `style` the edge (granite parapet, or a
	# low parapet under a steel canopy); `walk` the walkers' way from the street down and on under
	# the street through the mouth (its last point hidden in the passage, pedestrians.gd).
	# The north-east well in the lawn (the mapped walls, line 421): a flight down to a landing,
	# a second flight on south into the passage under the pavement.
	{"key": "epl_ne", "site": "underpass", "style": "parapet", "sub": 20, "hb": NAN, "drop": 1.7,
		"a": Vector2(-1254.1, 550.2), "b": Vector2(-1252.3, 555.6),
		"ring": [Vector2(-1256.0, 551.2), Vector2(-1251.6, 549.8), Vector2(-1249.8, 554.7), Vector2(-1245.3, 553.2),
			Vector2(-1244.3, 556.2), Vector2(-1243.3, 559.1), Vector2(-1247.9, 560.7), Vector2(-1253.3, 562.6),
			Vector2(-1255.4, 556.4), Vector2(-1254.4, 556.1)]},
	{"key": "epl_ne_low", "site": "underpass", "style": "parapet", "sub": 20, "hb": NAN, "drop": 1.9,
		"at": Vector2(-1254.1, 550.2), "top": 1.7, "a": Vector2(-1250.4, 561.6), "b": Vector2(-1248.1, 568.4),
		"ring": [Vector2(-1247.9, 560.7), Vector2(-1245.6, 567.6), Vector2(-1248.1, 568.4), Vector2(-1249.8, 569.0),
			Vector2(-1252.0, 562.5), Vector2(-1253.2, 562.9), Vector2(-1253.3, 562.6)],
		"walk": [Vector2(-1254.1, 550.2), Vector2(-1252.3, 555.6), Vector2(-1250.4, 561.6), Vector2(-1248.1, 568.4),
			Vector2(-1246.8, 572.2)]},
	# The north-west box on Centralna's forecourt (line 419): one flight south from footway 8754's end.
	{"key": "epl_nw", "site": "underpass", "style": "parapet", "sub": 20, "hb": NAN, "drop": 3.6,
		"a": Vector2(-1309.3, 579.9), "b": Vector2(-1307.0, 586.5),
		"ring": [Vector2(-1307.0, 579.1), Vector2(-1304.2, 587.1), Vector2(-1306.4, 587.9), Vector2(-1308.7, 588.7),
			Vector2(-1311.5, 581.0), Vector2(-1311.6, 580.7)],
		"walk": [Vector2(-1309.3, 579.9), Vector2(-1307.0, 586.5), Vector2(-1305.1, 591.7)]},
	# The north pavement's flight (steps 76) under its dark steel-and-glass canopy.
	{"key": "epl_n", "site": "underpass", "style": "canopy_dark", "sub": 20, "hb": NAN, "drop": 3.6,
		"a": Vector2(-1227.5, 572.7), "b": Vector2(-1239.0, 576.7),
		"ring": [Vector2(-1227.7, 571.3), Vector2(-1241.3, 576.0), Vector2(-1240.4, 578.7), Vector2(-1226.8, 573.9)],
		"walk": [Vector2(-1227.5, 572.7), Vector2(-1239.0, 576.7), Vector2(-1244.7, 578.7)]},
	# The south pavement's two flights to Warszawa Śródmieście (steps 36, 220) under green canopies.
	{"key": "epl_s1", "site": "underpass", "style": "canopy_green", "sub": 20, "hb": NAN, "drop": 3.6,
		"a": Vector2(-1247.6, 619.9), "b": Vector2(-1236.4, 616.2),
		"ring": [Vector2(-1247.4, 621.3), Vector2(-1234.1, 616.9), Vector2(-1234.9, 614.2), Vector2(-1248.3, 618.7)],
		"walk": [Vector2(-1247.6, 619.9), Vector2(-1236.4, 616.2), Vector2(-1230.7, 614.3)]},
	{"key": "epl_s2", "site": "underpass", "style": "canopy_green", "sub": 20, "hb": NAN, "drop": 3.6,
		"a": Vector2(-1215.4, 609.1), "b": Vector2(-1226.7, 612.9),
		"ring": [Vector2(-1215.6, 607.7), Vector2(-1229.0, 612.2), Vector2(-1228.1, 614.9), Vector2(-1214.7, 610.3)],
		"walk": [Vector2(-1215.4, 609.1), Vector2(-1226.7, 612.9), Vector2(-1232.4, 614.8)]},
	# The entry ramp of the APCOA car park on Plac Defilad (F, 2026-11-09, Street View: a ramp
	# between pink-tiled walls down under the plaza, GARAGE_MOUTHS' hood at its foot). Before this
	# the mapped walls (`lines` wall 6411, 6412) and a flat road fill (`fills` 445 at the pit's
	# 10.6 m) drew a grey slab over the grid's blurred pit. Now the corridor between the walls' inner
	# faces is a ramp from the street (13.0 m) down 3.5 m to the hood's floor (9.5 m); `rim` holds
	# the pink walls up to the real street (12.8 m) where the grid's pit dips under it; the site
	# `defilad_ramp` draws the walls, the surface and the sign gantry (landmarks.gd). The last 4 m of
	# the ring lie under the hood. The grid's pit lies below the profile only within ~0.2 m.
	{"key": "defilad_ramp", "site": "defilad_ramp", "style": "ramp", "sub": 20, "hb": NAN, "drop": 3.5, "rim": 12.8,
		"a": Vector2(-1004.35, 222.0), "b": Vector2(-993.7, 252.35),
		"ring": [Vector2(-1007.8, 222.0), Vector2(-1000.9, 222.0), Vector2(-990.7, 251.3), Vector2(-989.3, 255.3),
			Vector2(-995.3, 257.4), Vector2(-996.7, 253.4)]},
	# The entry ramp of the car park under Plac Powstańców Warszawy (F's photos, 2026-11-16: a
	# straight ramp between bare concrete walls standing about a metre over the square, down to the
	# mouth in its south end wall under the WJAZD board; refs/kilinski_plac). Before this the mapped
	# wall U (`lines` wall_stone) stood round the 10 m grid's blurred pit, an asphalt road wandering
	# down it to a roller shutter half way (R9's `garage_doors`, left out inside a ramp ring now).
	# The ring is the walls' line (the west wall's kink kept, so the mapped walls are the site's);
	# the floor falls 3.5 m from the top on the square's east road to the mouth, the last 4 m under
	# GARAGE_MOUTHS' hood. `tile`, `floor` and `rise`: this ramp's own concrete, setts and wall height.
	{"key": "powstancow_ramp", "site": "powstancow_ramp", "style": "ramp", "sub": 20, "hb": NAN, "drop": 3.5,
		"rim": 12.9, "tile": Color("#cdcac2"), "floor": Color("#8b8d8e"), "rise": 1.0,
		"a": Vector2(-725.05, -186.6), "b": Vector2(-717.6, -161.4),
		"ring": [Vector2(-727.1, -186.6), Vector2(-723.0, -186.6), Vector2(-714.44, -162.57), Vector2(-713.1, -158.8),
			Vector2(-719.5, -156.6), Vector2(-720.8, -160.39), Vector2(-726.3, -176.4)]},
	# Złote Tarasy's sunken plaza (F, 2026-11-11: "the place on the level below now looks like a
	# hole"; GUGiK orthophoto refs/tarasy, F's photos): the square one floor under the street on the
	# station side, ringed by the railing OpenStreetMap maps (lines fence 29 round its top, the
	# fountain's fence 15 on its south side), shops in the curved wall under the upper terrace, and
	# the great stair west from Emilii Plater's pavement down to it between the terrace's railing
	# and the station forecourt's wall (lines wall 18). Its floor is the 10 m grid's pit (8.5-8.6 m);
	# GRID_HOLD lifts the grid's nodes round it to the street, so only the rings sink. Site
	# `tarasy_plaza` (landmarks.gd): the walls, the shopfronts, the treads, the café umbrellas.
	{"key": "tarasy_plaza", "site": "tarasy_plaza", "style": "shops", "sub": 20, "hb": 8.6,
		"a": Vector2(-1408.0, 478.0), "b": Vector2(-1408.0, 478.0),
		"ring": [Vector2(-1383.2, 465.4), Vector2(-1387.6, 463.4), Vector2(-1391.8, 462.0), Vector2(-1395.9, 460.7),
			Vector2(-1400.5, 459.7), Vector2(-1402.3, 459.9), Vector2(-1403.8, 460.2), Vector2(-1407.6, 461.8),
			Vector2(-1411.5, 464.3), Vector2(-1413.8, 466.7), Vector2(-1416.9, 470.0), Vector2(-1419.4, 472.5),
			Vector2(-1422.1, 474.6), Vector2(-1426.4, 476.8), Vector2(-1429.0, 477.8), Vector2(-1431.0, 478.5),
			Vector2(-1431.9, 479.5), Vector2(-1432.2, 480.8), Vector2(-1432.2, 482.6), Vector2(-1431.4, 484.1),
			Vector2(-1430.3, 485.6), Vector2(-1426.7, 488.5), Vector2(-1422.1, 491.5), Vector2(-1416.7, 493.4),
			Vector2(-1414.1, 494.8), Vector2(-1409.4, 495.1), Vector2(-1406.4, 495.0), Vector2(-1403.0, 494.5),
			Vector2(-1400.4, 493.7), Vector2(-1396.5, 492.2), Vector2(-1394.3, 491.0), Vector2(-1392.1, 489.6),
			Vector2(-1390.2, 488.1), Vector2(-1388.5, 486.4), Vector2(-1386.7, 484.5), Vector2(-1385.4, 482.7),
			Vector2(-1384.1, 480.7), Vector2(-1383.0, 478.8)]},
	{"key": "tarasy_stair", "site": "tarasy_plaza", "style": "rail", "sub": 20, "hb": 8.6,
		"a": Vector2(-1356.0, 472.8), "b": Vector2(-1383.1, 472.0),
		"ring": [Vector2(-1383.2, 465.4), Vector2(-1377.3, 466.7), Vector2(-1370.2, 467.5), Vector2(-1362.8, 467.9),
			Vector2(-1355.4, 469.1), Vector2(-1356.2, 476.3), Vector2(-1359.4, 477.3), Vector2(-1363.1, 478.6),
			Vector2(-1367.1, 480.1), Vector2(-1370.6, 481.5), Vector2(-1374.2, 483.1), Vector2(-1377.8, 484.9),
			Vector2(-1381.3, 486.7), Vector2(-1386.7, 484.5), Vector2(-1385.4, 482.7), Vector2(-1384.1, 480.7),
			Vector2(-1383.0, 478.8)]},
	# Schodki nad Wisłą (F, 2026-11-19; plan /schodki/PLAN.md, spec docs/landmarks/specs/schodki_wisla.md):
	# the concrete seating steps along the left bank, ~195 m, which OSM maps only as 12 narrow walking
	# flights (the grid between them is a smooth slope). Measured from terrain.json and the bake's
	# `steps` and `shore` (local frame: C (445, -862), along-river u (0.665, 0.747), water v (0.747, -0.665)):
	# the flights' tops lie on a line v = -5.9 + 0.039 (u + 10) where the grid is -17.7..-17.9 m (-18.2..-18.4
	# west of u -36), their feet at the shore; the quay at the shore line is the grid's -21.9..-22.2 m, 1.1-1.3
	# over the river (-23.1, the water is drawn on the ground). So: the top edge on that line, `hb` -21.9, ten
	# rows of 0.41 m (`rows`), the ring's water side the shore line 0.4 m inland (the shore stone stands on it),
	# the rows ending 2-3 m before it (`b` on the foot line v = 4.5 + 0.0436 (u + 36)), the quay flat past `b`.
	# Two entries: the shore turns at u -36..-55 (v 7 -> 2), so the band west of it has its own a-b axis, its top
	# `at` the east one's so the two share one height. The site `schodki_wisla` (landmarks/river.gd) draws them.
	{"key": "schodki_wisla", "site": "schodki_wisla", "style": "seats", "sub": 10, "hb": -21.9, "rows": 10,
		"a": Vector2(458.2, -840.3), "b": Vector2(466.6, -848.5),
		"ring": [Vector2(415.9, -884.3), Vector2(513.1, -783.3), Vector2(523.6, -792.8), Vector2(508.0, -810.6),
			Vector2(490.7, -826.9), Vector2(426.0, -893.3)]},
	{"key": "schodki_wisla_w", "site": "schodki_wisla", "style": "seats", "sub": 10, "hb": -21.9, "rows": 10,
		"at": Vector2(458.2, -840.3), "a": Vector2(394.8, -904.3), "b": Vector2(401.8, -911.7),
		"ring": [Vector2(373.0, -925.1), Vector2(415.8, -884.2), Vector2(426.0, -893.3), Vector2(410.1, -904.0),
			Vector2(382.6, -933.7)]},
	# The Arka, Stadion Narodowy's east entrance (F's photos, 2026-11-21: "the ground that goes to the
	# entrance is flat ground"): a level cut into the embankment, narrowing from the plaza to the
	# headwall with the arch (landmarks/praga.gd _stadium_arka), between granite cheek walls under the
	# two flights. The 10 m grid drew it as a slope rising to the headwall. The ring: the cut's floor
	# between the cheeks (OSM's slivers beside the flights), from 1 m out on the plaza to just behind
	# the headwall's slab; the floor the grid's own at the mouth. Its site is the stadium's.
	{"key": "arka_cut", "site": "stadium", "style": "parapet", "sub": 10, "hb": -17.1, "bare": true,
		"a": Vector2(1650.0, -703.5), "b": Vector2(1650.0, -703.5),
		"ring": [Vector2(1643.6, -716.2), Vector2(1658.7, -690.9), Vector2(1629.3, -682.7), Vector2(1621.8, -695.4)]},
	# Rondo Dmowskiego's twelve open stairwells down to the underpass (F, 2026-11-26: "does this
	# stairs go down or is it flat?"; they were painted strips at street level). Each ring is the
	# well's rectangle on the mapped walls (RONDO_WELLS in landmarks/centre.gd; the wall lines on it
	# are the site's), its mouth (`a`) open at the street, the flight down 3.5 m to a 1.6 m landing,
	# the passage's dark opening in the deep end (`walk`). Site `rondo_wells`, style "rail": coping
	# and the dark steel railing round the drop, treads, collision.
	{"key": "rondo_w0", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-776.6, 471.4), "b": Vector2(-782.5, 475.5),
		"ring": [Vector2(-777.9, 469.5), Vector2(-785.1, 474.5), Vector2(-782.5, 478.3), Vector2(-775.3, 473.3)],
		"walk": [Vector2(-776.6, 471.4), Vector2(-782.5, 475.5), Vector2(-785.5, 477.5)]},
	{"key": "rondo_w1", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-848.4, 519.0), "b": Vector2(-851.2, 511.9),
		"ring": [Vector2(-845.8, 518.0), Vector2(-849.1, 509.4), Vector2(-854.4, 511.4), Vector2(-851.1, 520.0)],
		"walk": [Vector2(-848.4, 519.0), Vector2(-851.2, 511.9), Vector2(-852.5, 508.5)]},
	{"key": "rondo_w2", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-790.5, 417.8), "b": Vector2(-797.5, 418.1),
		"ring": [Vector2(-790.6, 414.8), Vector2(-799.3, 415.2), Vector2(-799.0, 421.2), Vector2(-790.3, 420.8)],
		"walk": [Vector2(-790.5, 417.8), Vector2(-797.5, 418.1), Vector2(-801.1, 418.3)]},
	{"key": "rondo_w3", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-789.3, 495.2), "b": Vector2(-789.6, 488.2),
		"ring": [Vector2(-786.5, 495.1), Vector2(-786.9, 486.5), Vector2(-792.5, 486.7), Vector2(-792.1, 495.3)],
		"walk": [Vector2(-789.3, 495.2), Vector2(-789.6, 488.2), Vector2(-789.7, 484.6)]},
	{"key": "rondo_w4", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-818.3, 409.3), "b": Vector2(-813.7, 415.2),
		"ring": [Vector2(-820.8, 411.3), Vector2(-815.2, 418.4), Vector2(-810.2, 414.5), Vector2(-815.8, 407.4)],
		"walk": [Vector2(-818.3, 409.3), Vector2(-813.7, 415.2), Vector2(-811.5, 418.0)]},
	{"key": "rondo_w5", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-862.1, 410.6), "b": Vector2(-862.0, 418.6),
		"ring": [Vector2(-864.2, 410.6), Vector2(-864.1, 420.2), Vector2(-859.8, 420.2), Vector2(-859.9, 410.6)],
		"walk": [Vector2(-862.1, 410.6), Vector2(-862.0, 418.6), Vector2(-861.9, 422.2)]},
	{"key": "rondo_w6", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-789.3, 437.7), "b": Vector2(-796.3, 438.7),
		"ring": [Vector2(-789.7, 434.8), Vector2(-798.3, 435.9), Vector2(-797.5, 441.8), Vector2(-788.9, 440.7)],
		"walk": [Vector2(-789.3, 437.7), Vector2(-796.3, 438.7), Vector2(-799.9, 439.1)]},
	{"key": "rondo_w7", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-881.0, 484.7), "b": Vector2(-873.5, 484.6),
		"ring": [Vector2(-881.0, 486.6), Vector2(-871.9, 486.5), Vector2(-872.0, 482.6), Vector2(-881.1, 482.7)],
		"walk": [Vector2(-881.0, 484.7), Vector2(-873.5, 484.6), Vector2(-870.0, 484.5)]},
	{"key": "rondo_w8", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-810.4, 503.7), "b": Vector2(-811.2, 496.7),
		"ring": [Vector2(-808.4, 503.5), Vector2(-809.4, 494.9), Vector2(-813.4, 495.3), Vector2(-812.4, 503.9)],
		"walk": [Vector2(-810.4, 503.7), Vector2(-811.2, 496.7), Vector2(-811.6, 493.1)]},
	{"key": "rondo_w9", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-885.3, 400.9), "b": Vector2(-883.8, 407.9),
		"ring": [Vector2(-887.9, 401.5), Vector2(-886.2, 410.0), Vector2(-880.9, 408.9), Vector2(-882.6, 400.4)],
		"walk": [Vector2(-885.3, 400.9), Vector2(-883.8, 407.9), Vector2(-883.1, 411.4)]},
	{"key": "rondo_w10", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-881.9, 434.1), "b": Vector2(-881.2, 426.1),
		"ring": [Vector2(-879.0, 434.3), Vector2(-878.2, 424.8), Vector2(-884.0, 424.3), Vector2(-884.8, 433.8)],
		"walk": [Vector2(-881.9, 434.1), Vector2(-881.2, 426.1), Vector2(-880.9, 422.5)]},
	{"key": "rondo_w11", "site": "rondo_wells", "style": "rail", "sub": 20, "hb": NAN, "drop": 3.5,
		"a": Vector2(-868.8, 503.5), "b": Vector2(-861.6, 504.2),
		"ring": [Vector2(-869.1, 506.3), Vector2(-860.2, 507.1), Vector2(-859.7, 501.5), Vector2(-868.6, 500.7)],
		"walk": [Vector2(-868.8, 503.5), Vector2(-861.6, 504.2), Vector2(-858.0, 504.5)]},
	# The other stations' open wells (F, 2026-11-26: "can we make the others we have on the map", "sink
	# them and adapt them to the real stairs that are there"): every flight OSM tags as going down
	# under the street, as Rondo Dmowskiego's. Rings from the mapped walls round each well, OSM's
	# canopy roof parts (Rondo ONZ) or, where nothing is mapped, the flights and Google 3D Tiles
	# (2026-11-26); the drop from the flights' steps (0.165 m risers) up to 0.55 of the run and 5 m;
	# the look per station from Street View (refs/metro_wells, never committed): M1's granite
	# parapets (Metro Centrum's north exits with pink marble inside, Ratusz Arsenał, Politechnika's
	# rough stone), M2's dark granite under glass (Ratusz's tram-stop exits, Centrum Nauki Kopernik,
	# Rondo ONZ's west well) or a coloured glass canopy (Rondo ONZ teal, Rondo Daszyńskiego red,
	# Nowy Świat-Uniwersytet violet). Site per station (`mw_cen` ...), landmarks/centre.gd
	# METRO_WELLS_BOXES; made by a one-off script from centrum.json (thread "Sink the other metro
	# and underpass stairs").
	{"key": "mw_cen_1", "site": "mw_cen", "style": "parapet", "sub": 20, "hb": NAN, "drop": 3.8, "tile": Color("#c2a294"),
		"a": Vector2(-923.4, 169.0), "b": Vector2(-921.4, 176.5),
		"ring": [Vector2(-921.1, 168.2), Vector2(-918.8, 177.1), Vector2(-923.2, 178.2), Vector2(-925.4, 169.4)],
		"walk": [Vector2(-923.4, 169.0), Vector2(-921.4, 176.5), Vector2(-920.7, 179.1)]},
	{"key": "mw_cen_2", "site": "mw_cen", "style": "parapet", "sub": 20, "hb": NAN, "drop": 4.1, "tile": Color("#c2a294"),
		"a": Vector2(-963.2, 176.3), "b": Vector2(-960.3, 184.1),
		"ring": [Vector2(-961.3, 175.4), Vector2(-957.9, 184.5), Vector2(-961.9, 186.0), Vector2(-965.3, 177.0)],
		"walk": [Vector2(-963.2, 176.3), Vector2(-960.3, 184.1), Vector2(-959.4, 186.7)]},
	{"key": "mw_cen_3", "site": "mw_cen", "style": "parapet", "sub": 20, "hb": NAN, "drop": 4.0, "tile": Color("#c2a294"),
		"a": Vector2(-914.6, 195.7), "b": Vector2(-917.3, 188.3),
		"ring": [Vector2(-916.7, 196.7), Vector2(-920.0, 188.1), Vector2(-915.9, 186.5), Vector2(-915.5, 186.4), Vector2(-912.2, 195.0)],
		"walk": [Vector2(-914.6, 195.7), Vector2(-917.3, 188.3), Vector2(-918.2, 185.8)]},
	{"key": "mw_cen_4", "site": "mw_cen", "style": "parapet", "sub": 20, "hb": NAN, "drop": 3.8, "tile": Color("#c2a294"),
		"a": Vector2(-949.0, 215.1), "b": Vector2(-951.7, 207.6),
		"ring": [Vector2(-951.0, 216.1), Vector2(-954.2, 207.2), Vector2(-950.1, 205.7), Vector2(-946.9, 214.5)],
		"walk": [Vector2(-949.0, 215.1), Vector2(-951.7, 207.6), Vector2(-952.6, 205.0)]},
	{"key": "mw_onz_1", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#5f9b98"),
		"a": Vector2(-1731.9, 167.9), "b": Vector2(-1734.3, 161.4),
		"ring": [Vector2(-1733.1, 168.6), Vector2(-1736.0, 160.8), Vector2(-1731.7, 159.2), Vector2(-1728.8, 167.0)],
		"walk": [Vector2(-1731.9, 167.9), Vector2(-1734.3, 161.4), Vector2(-1735.2, 158.9)]},
	{"key": "mw_onz_2", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.8, "roof": Color("#5f9b98"),
		"a": Vector2(-1750.2, 173.9), "b": Vector2(-1755.5, 167.2),
		"ring": [Vector2(-1751.0, 174.7), Vector2(-1757.1, 166.9), Vector2(-1755.3, 165.5), Vector2(-1749.2, 173.3)],
		"walk": [Vector2(-1750.2, 173.9), Vector2(-1755.5, 167.2), Vector2(-1757.2, 165.1)]},
	{"key": "mw_onz_3", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#5f9b98"),
		"a": Vector2(-1808.6, 149.8), "b": Vector2(-1801.7, 148.8),
		"ring": [Vector2(-1809.2, 146.6), Vector2(-1801.0, 145.4), Vector2(-1800.4, 149.9), Vector2(-1808.6, 151.0)],
		"walk": [Vector2(-1808.6, 149.8), Vector2(-1801.7, 148.8), Vector2(-1799.1, 148.4)]},
	{"key": "mw_onz_4", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.8, "roof": Color("#5f9b98"),
		"a": Vector2(-1696.8, 155.1), "b": Vector2(-1698.5, 146.8),
		"ring": [Vector2(-1698.0, 155.6), Vector2(-1700.0, 145.9), Vector2(-1697.5, 145.4), Vector2(-1695.5, 155.1)],
		"walk": [Vector2(-1696.8, 155.1), Vector2(-1698.5, 146.8), Vector2(-1699.1, 144.2)]},
	{"key": "mw_onz_5", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#5f9b98"),
		"a": Vector2(-1686.9, 98.3), "b": Vector2(-1691.7, 103.2),
		"ring": [Vector2(-1684.3, 100.5), Vector2(-1690.2, 106.4), Vector2(-1693.3, 103.3), Vector2(-1687.5, 97.4)],
		"walk": [Vector2(-1686.9, 98.3), Vector2(-1691.7, 103.2), Vector2(-1693.6, 105.1)]},
	{"key": "mw_onz_6", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.0, "roof": Color("#5f9b98"),
		"a": Vector2(-1697.2, 55.8), "b": Vector2(-1704.2, 55.4),
		"ring": [Vector2(-1697.2, 60.0), Vector2(-1705.6, 59.5), Vector2(-1705.3, 54.2), Vector2(-1696.9, 54.7)],
		"walk": [Vector2(-1697.2, 55.8), Vector2(-1704.2, 55.4), Vector2(-1706.9, 55.2)]},
	{"key": "mw_onz_7", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.5, "roof": Color("#5f9b98"),
		"a": Vector2(-1739.0, 29.3), "b": Vector2(-1735.5, 36.6),
		"ring": [Vector2(-1737.6, 28.4), Vector2(-1733.5, 36.9), Vector2(-1736.4, 38.4), Vector2(-1740.6, 29.9)],
		"walk": [Vector2(-1739.0, 29.3), Vector2(-1735.5, 36.6), Vector2(-1734.3, 39.0)]},
	{"key": "mw_onz_8", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.8, "roof": Color("#5f9b98"),
		"a": Vector2(-1798.5, 42.7), "b": Vector2(-1798.6, 51.2),
		"ring": [Vector2(-1797.7, 42.5), Vector2(-1797.8, 52.4), Vector2(-1799.4, 52.4), Vector2(-1799.3, 42.5)],
		"walk": [Vector2(-1798.5, 42.7), Vector2(-1798.6, 51.2), Vector2(-1798.6, 53.9)]},
	{"key": "mw_onz_9", "site": "mw_onz", "style": "glass", "sub": 20, "hb": NAN, "drop": 5.0,
		"a": Vector2(-1818.8, 110.5), "b": Vector2(-1809.5, 107.5),
		"ring": [Vector2(-1818.5, 111.9), Vector2(-1808.0, 108.5), Vector2(-1808.4, 107.1), Vector2(-1808.9, 105.7), Vector2(-1819.4, 109.1)],
		"walk": [Vector2(-1818.8, 110.5), Vector2(-1809.5, 107.5), Vector2(-1807.0, 106.6)]},
	{"key": "mw_onz_10", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#5f9b98"),
		"a": Vector2(-1824.9, 97.0), "b": Vector2(-1819.1, 93.3),
		"ring": [Vector2(-1826.3, 95.3), Vector2(-1819.3, 90.8), Vector2(-1816.8, 94.7), Vector2(-1823.7, 99.2)],
		"walk": [Vector2(-1824.9, 97.0), Vector2(-1819.1, 93.3), Vector2(-1816.8, 91.9)]},
	{"key": "mw_onz_11", "site": "mw_onz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.3, "roof": Color("#5f9b98"),
		"a": Vector2(-1758.1, 34.7), "b": Vector2(-1755.0, 42.1),
		"ring": [Vector2(-1756.2, 33.7), Vector2(-1752.6, 42.4), Vector2(-1756.7, 44.1), Vector2(-1760.3, 35.4)],
		"walk": [Vector2(-1758.1, 34.7), Vector2(-1755.0, 42.1), Vector2(-1753.9, 44.6)]},
	{"key": "mw_dasz_1", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#a3203a"),
		"a": Vector2(-2832.8, 469.9), "b": Vector2(-2840.1, 471.8),
		"ring": [Vector2(-2832.1, 471.7), Vector2(-2840.8, 474.1), Vector2(-2841.8, 470.2), Vector2(-2833.1, 467.9)],
		"walk": [Vector2(-2832.8, 469.9), Vector2(-2840.1, 471.8), Vector2(-2842.7, 472.5)]},
	{"key": "mw_dasz_2", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#a3203a"),
		"a": Vector2(-2878.2, 485.0), "b": Vector2(-2870.9, 483.0),
		"ring": [Vector2(-2879.5, 481.1), Vector2(-2870.8, 478.7), Vector2(-2869.3, 484.3), Vector2(-2877.9, 486.7)],
		"walk": [Vector2(-2878.2, 485.0), Vector2(-2870.9, 483.0), Vector2(-2868.3, 482.3)]},
	{"key": "mw_dasz_3", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.3, "roof": Color("#a3203a"),
		"a": Vector2(-2760.3, 457.8), "b": Vector2(-2752.7, 456.8),
		"ring": [Vector2(-2760.7, 456.1), Vector2(-2751.8, 455.0), Vector2(-2751.0, 461.4), Vector2(-2759.9, 462.5)],
		"walk": [Vector2(-2760.3, 457.8), Vector2(-2752.7, 456.8), Vector2(-2750.1, 456.5)]},
	{"key": "mw_dasz_4", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#a3203a"),
		"a": Vector2(-2845.7, 424.9), "b": Vector2(-2852.8, 427.7),
		"ring": [Vector2(-2844.8, 426.7), Vector2(-2853.1, 430.0), Vector2(-2854.6, 426.3), Vector2(-2846.2, 422.9)],
		"walk": [Vector2(-2845.7, 424.9), Vector2(-2852.8, 427.7), Vector2(-2855.3, 428.7)]},
	{"key": "mw_dasz_5", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.3, "roof": Color("#a3203a"),
		"a": Vector2(-2771.6, 416.3), "b": Vector2(-2764.3, 414.3),
		"ring": [Vector2(-2772.3, 414.5), Vector2(-2763.7, 412.1), Vector2(-2762.6, 415.9), Vector2(-2771.3, 418.3)],
		"walk": [Vector2(-2771.6, 416.3), Vector2(-2764.3, 414.3), Vector2(-2761.7, 413.6)]},
	{"key": "mw_dasz_6", "site": "mw_dasz", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.9, "roof": Color("#a3203a"),
		"a": Vector2(-2890.8, 438.2), "b": Vector2(-2883.5, 436.1),
		"ring": [Vector2(-2891.8, 435.7), Vector2(-2883.1, 433.2), Vector2(-2881.7, 438.4), Vector2(-2890.3, 440.9)],
		"walk": [Vector2(-2890.8, 438.2), Vector2(-2883.5, 436.1), Vector2(-2880.4, 437.3)]},
	{"key": "mw_ra_1", "site": "mw_ratusz", "style": "rail", "sub": 20, "hb": NAN, "drop": 2.6,
		"a": Vector2(-1588.5, -1234.7), "b": Vector2(-1590.7, -1239.3),
		"ring": [Vector2(-1590.5, -1233.7), Vector2(-1594.8, -1242.8), Vector2(-1590.8, -1244.7), Vector2(-1586.5, -1235.4)],
		"walk": [Vector2(-1588.5, -1234.7), Vector2(-1590.7, -1239.3), Vector2(-1593.5, -1245.1)]},
	{"key": "mw_ra_2", "site": "mw_ratusz", "style": "rail", "sub": 20, "hb": NAN, "drop": 2.6,
		"a": Vector2(-1553.6, -1252.3), "b": Vector2(-1560.3, -1249.0),
		"ring": [Vector2(-1554.8, -1255.1), Vector2(-1562.7, -1251.3), Vector2(-1560.1, -1245.8), Vector2(-1552.1, -1249.6)],
		"walk": [Vector2(-1553.6, -1252.3), Vector2(-1560.3, -1249.0), Vector2(-1562.8, -1247.9)]},
	{"key": "mw_ra_3", "site": "mw_ratusz", "style": "rail", "sub": 20, "hb": NAN, "drop": 4.5,
		"a": Vector2(-1511.1, -1119.0), "b": Vector2(-1514.7, -1126.3),
		"ring": [Vector2(-1512.5, -1118.0), Vector2(-1516.8, -1126.6), Vector2(-1513.7, -1128.2), Vector2(-1509.4, -1119.6)],
		"walk": [Vector2(-1511.1, -1119.0), Vector2(-1514.7, -1126.3), Vector2(-1516.0, -1128.7)]},
	{"key": "mw_ra_4", "site": "mw_ratusz", "style": "rail", "sub": 20, "hb": NAN, "drop": 4.3,
		"a": Vector2(-1566.1, -1188.6), "b": Vector2(-1562.2, -1180.0),
		"ring": [Vector2(-1564.5, -1189.6), Vector2(-1559.9, -1179.7), Vector2(-1563.3, -1178.1), Vector2(-1568.0, -1188.0)],
		"walk": [Vector2(-1566.1, -1188.6), Vector2(-1562.2, -1180.0), Vector2(-1561.1, -1177.5)]},
	{"key": "mw_ra_5", "site": "mw_ratusz", "style": "rail", "sub": 20, "hb": NAN, "drop": 4.5,
		"a": Vector2(-1521.8, -1191.8), "b": Vector2(-1528.5, -1187.5),
		"ring": [Vector2(-1520.6, -1190.3), Vector2(-1528.5, -1185.3), Vector2(-1530.5, -1188.4), Vector2(-1522.6, -1193.4)],
		"walk": [Vector2(-1521.8, -1191.8), Vector2(-1528.5, -1187.5), Vector2(-1530.8, -1186.0)]},
	{"key": "mw_ra_6", "site": "mw_ratusz", "style": "glass", "sub": 20, "hb": NAN, "drop": 4.3,
		"a": Vector2(-1510.7, -1175.2), "b": Vector2(-1518.2, -1170.5),
		"ring": [Vector2(-1509.8, -1173.9), Vector2(-1518.3, -1168.4), Vector2(-1520.0, -1171.4), Vector2(-1511.5, -1176.8)],
		"walk": [Vector2(-1510.7, -1175.2), Vector2(-1518.2, -1170.5), Vector2(-1520.5, -1169.1)]},
	{"key": "mw_ra_7", "site": "mw_ratusz", "style": "glass", "sub": 20, "hb": NAN, "drop": 4.5,
		"a": Vector2(-1503.6, -1159.8), "b": Vector2(-1511.6, -1156.4),
		"ring": [Vector2(-1502.8, -1158.4), Vector2(-1512.0, -1154.3), Vector2(-1513.4, -1157.4), Vector2(-1504.2, -1161.5)],
		"walk": [Vector2(-1503.6, -1159.8), Vector2(-1511.6, -1156.4), Vector2(-1514.1, -1155.3)]},
	{"key": "mw_nsu_1", "site": "mw_nsu", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 3.6, "roof": Color("#4a3f86"),
		"a": Vector2(-517.4, -285.8), "b": Vector2(-515.4, -279.0),
		"ring": [Vector2(-515.8, -286.5), Vector2(-513.3, -278.4), Vector2(-516.7, -277.4), Vector2(-519.2, -285.5)],
		"walk": [Vector2(-517.4, -285.8), Vector2(-515.4, -279.0), Vector2(-514.6, -276.5)]},
	{"key": "mw_nsu_2", "site": "mw_nsu", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.0, "roof": Color("#4a3f86"),
		"a": Vector2(-506.0, -289.2), "b": Vector2(-503.8, -281.8),
		"ring": [Vector2(-504.4, -289.9), Vector2(-501.8, -281.1), Vector2(-505.2, -280.1), Vector2(-507.8, -288.9)],
		"walk": [Vector2(-506.0, -289.2), Vector2(-503.8, -281.8), Vector2(-503.1, -279.2)]},
	{"key": "mw_nsu_3", "site": "mw_nsu", "style": "canopy_glass", "sub": 20, "hb": NAN, "drop": 4.7, "roof": Color("#4a3f86"),
		"a": Vector2(-548.2, -303.1), "b": Vector2(-539.5, -305.7),
		"ring": [Vector2(-548.9, -304.7), Vector2(-538.8, -307.7), Vector2(-537.8, -304.3), Vector2(-547.9, -301.3)],
		"walk": [Vector2(-548.2, -303.1), Vector2(-539.5, -305.7), Vector2(-536.9, -306.4)]},
	{"key": "mw_poli_1", "site": "mw_poli", "style": "parapet", "sub": 20, "hb": NAN, "drop": 3.8, "tile": Color("#a89f8f"),
		"a": Vector2(-594.0, 1579.6), "b": Vector2(-594.7, 1586.6),
		"ring": [Vector2(-592.2, 1579.6), Vector2(-593.0, 1587.9), Vector2(-596.4, 1587.6), Vector2(-595.6, 1579.3)],
		"walk": [Vector2(-594.0, 1579.6), Vector2(-594.7, 1586.6), Vector2(-594.9, 1589.3)]},
	{"key": "mw_poli_2", "site": "mw_poli", "style": "parapet", "sub": 20, "hb": NAN, "drop": 2.6, "tile": Color("#a89f8f"),
		"a": Vector2(-555.6, 1584.3), "b": Vector2(-556.3, 1590.9),
		"ring": [Vector2(-553.9, 1584.3), Vector2(-554.7, 1592.3), Vector2(-558.0, 1591.9), Vector2(-557.2, 1583.9)],
		"walk": [Vector2(-555.6, 1584.3), Vector2(-556.3, 1590.9), Vector2(-556.5, 1593.6)]},
	{"key": "mw_poli_3", "site": "mw_poli", "style": "parapet", "sub": 20, "hb": NAN, "drop": 4.0, "tile": Color("#a89f8f"),
		"a": Vector2(-595.9, 1622.6), "b": Vector2(-595.1, 1612.7),
		"ring": [Vector2(-593.6, 1622.8), Vector2(-592.8, 1611.4), Vector2(-597.3, 1611.1), Vector2(-598.1, 1622.6)],
		"walk": [Vector2(-595.9, 1622.6), Vector2(-595.1, 1612.7), Vector2(-594.9, 1609.7)]},
	{"key": "mw_poli_4", "site": "mw_poli", "style": "parapet", "sub": 20, "hb": NAN, "drop": 3.6, "tile": Color("#a89f8f"),
		"a": Vector2(-557.4, 1626.7), "b": Vector2(-556.6, 1617.3),
		"ring": [Vector2(-555.0, 1626.8), Vector2(-554.6, 1616.2), Vector2(-558.9, 1616.2), Vector2(-559.0, 1626.8)],
		"walk": [Vector2(-557.4, 1626.7), Vector2(-556.6, 1617.3), Vector2(-556.4, 1614.5)]},
	{"key": "mw_cnk_1", "site": "mw_cnk", "style": "glass", "sub": 20, "hb": NAN, "drop": 2.6,
		"a": Vector2(481.8, -643.2), "b": Vector2(477.5, -639.5),
		"ring": [Vector2(483.0, -642.1), Vector2(477.6, -637.5), Vector2(473.8, -642.0), Vector2(479.2, -646.6)],
		"walk": [Vector2(481.8, -643.2), Vector2(477.5, -639.5), Vector2(475.5, -637.7)]},
	{"key": "mw_cnk_2", "site": "mw_cnk", "style": "glass", "sub": 20, "hb": NAN, "drop": 2.6,
		"a": Vector2(432.3, -625.8), "b": Vector2(436.6, -620.7),
		"ring": [Vector2(433.8, -627.2), Vector2(440.2, -619.3), Vector2(437.3, -617.0), Vector2(430.7, -624.7)],
		"walk": [Vector2(432.3, -625.8), Vector2(436.6, -620.7), Vector2(439.6, -616.9)]},
	# The WKD Warszawa Śródmieście entrance by Varso (build 20 map row M1, F 2026-12-10: "the car
	# park hole"): the two flights under the curved canopy (steps 114 and 157, 25 and 24 risers)
	# fall from the pavement in the canopy's waist out to its two round ends, where the passages run
	# on under the street. Before this they lay drawn on the flat pavement and the canopy was a
	# thick dark block; the site `mw_varso` draws the walls, treads and the thin canopy on columns.
	{"key": "mw_varso_e", "site": "mw_varso", "style": "parapet", "sub": 20, "hb": NAN, "drop": 4.0,
		"a": Vector2(-1556.8, 681.3), "b": Vector2(-1548.6, 678.4),
		"ring": [Vector2(-1556.3, 683.5), Vector2(-1546.5, 680.0), Vector2(-1548.0, 675.9), Vector2(-1557.8, 679.3)],
		"walk": [Vector2(-1556.8, 681.3), Vector2(-1548.6, 678.4), Vector2(-1546.1, 677.5)]},
	{"key": "mw_varso_w", "site": "mw_varso", "style": "parapet", "sub": 20, "hb": NAN, "drop": 4.0,
		"a": Vector2(-1566.1, 684.6), "b": Vector2(-1574.4, 687.5),
		"ring": [Vector2(-1566.5, 682.4), Vector2(-1576.4, 685.9), Vector2(-1575.0, 690.0), Vector2(-1565.1, 686.6)],
		"walk": [Vector2(-1566.1, 684.6), Vector2(-1574.4, 687.5), Vector2(-1576.9, 688.4)]},
	# Punkt widokowy, the stepped viewing plaza south-east of the Pawilon Tańca (2026-12-11, spec
	# docs/landmarks/specs/punkt_widokowy.md; Google 3D Tiles refs/pawilon_scene, Mapillary and Panoramax
	# refs/punkt_widokowy): the upper striped terrace at the park's level (the 10 m grid's -13.8..-14.4)
	# falls to the lower plaza on the boulevard (the grid's own -16.8) by a long seat flight (`pw_steps`),
	# a raised landing (`pw_box`, -15.4) reached by seat rows from the terrace (`pw_steps_k`, its walking
	# stair OSM's 260.9,-987.8), by its north-west stair from the plaza (`pw_box_nw`) and by a short flight
	# from the park's ledge (`pw_steps_e`), and a second seat flight south-east (`pw_steps_se`; OSM's
	# stone wall stands on its top). OSM maps only stubs. The grid blurred the 2.8 m drop over 20 m;
	# GRID_HOLD holds the nodes by the flights' tops at the terrace's level, these rings cut the rest
	# down. Site `punkt_widokowy` (landmarks/river.gd) draws the rows, the landing, the paving bands, the
	# masts and the bollards; the seat flights seat crowds.gd's sitters (STEPS_KEYS).
	{"key": "pw_steps", "site": "punkt_widokowy", "style": "seats", "sub": 10, "hb": -16.8, "rows": 6,
		"a": Vector2(248.8, -1004.9), "b": Vector2(251.2, -1007.6),
		"ring": [Vector2(239.5, -1013.3), Vector2(258.1, -996.5), Vector2(260.9, -999.6), Vector2(242.4, -1016.4)]},
	# Its top starts 0.25 m along from the long flight's end, so the two copings don't overlap.
	{"key": "pw_steps_k", "site": "punkt_widokowy", "style": "seats", "sub": 10, "hb": -15.4, "rows": 3,
		"a": Vector2(261.9, -988.0), "b": Vector2(264.2, -989.1),
		"ring": [Vector2(258.17, -996.62), Vector2(258.17, -996.28), Vector2(265.6, -979.5), Vector2(267.5, -981.6), Vector2(261.2, -996.9),
			Vector2(261.4, -997.2), Vector2(260.2, -998.9)]},
	{"key": "pw_steps_e", "site": "punkt_widokowy", "style": "seats", "sub": 10, "hb": -15.4, "rows": 3,
		"a": Vector2(272.7, -982.1), "b": Vector2(270.4, -984.2),
		"ring": [Vector2(276.1, -985.9), Vector2(268.2, -977.2), Vector2(265.6, -979.5), Vector2(267.5, -981.6),
			Vector2(273.5, -988.2)]},
	{"key": "pw_steps_se", "site": "punkt_widokowy", "style": "seats", "sub": 10, "hb": -16.8, "rows": 6,
		"a": Vector2(286.3, -970.4), "b": Vector2(289.0, -973.3),
		"ring": [Vector2(273.7, -981.8), Vector2(299.7, -958.3), Vector2(302.8, -961.7), Vector2(276.8, -985.2)]},
	{"key": "pw_box", "site": "punkt_widokowy", "style": "floor", "sub": 10, "hb": -15.4,
		"a": Vector2(266.9, -992.1), "b": Vector2(266.9, -992.1),
		"ring": [Vector2(263.8, -999.9), Vector2(273.5, -988.2), Vector2(267.5, -981.6), Vector2(261.2, -996.9)]},
	# `ha`: its top is the landing's floor, not the grid's height at `a`.
	{"key": "pw_box_nw", "site": "punkt_widokowy", "style": "stair", "sub": 10, "hb": -16.8, "ha": -15.4,
		"a": Vector2(262.6, -998.6), "b": Vector2(261.2, -999.9),
		"ring": [Vector2(262.5, -1001.4), Vector2(263.8, -999.9), Vector2(261.4, -997.2), Vector2(260.2, -998.9)]},
	{"key": "pw_plaza", "site": "punkt_widokowy", "style": "floor", "sub": 5, "hb": -16.8,
		"a": Vector2(270.0, -1000.0), "b": Vector2(270.0, -1000.0),
		"ring": [Vector2(242.4, -1016.4), Vector2(260.9, -999.6), Vector2(262.5, -1001.4), Vector2(263.8, -999.9),
			Vector2(273.5, -988.2), Vector2(302.8, -961.7), Vector2(316.4, -976.8), Vector2(256.1, -1031.5)]},
	# The Patton quay steps (Bulwar gen. George'a Smitha Pattona; F, 2026-12-11, his Google oblique
	# refs/pawilon_scene/stairs and the 3D Tiles top view): long concrete seat rows from the kiosk
	# promenade down to the water, from the plaza's north-west end (u -31.5 of its frame) to the Bella
	# Wiślana deck's south-east end (u -97.1; the rings stop at u -95.5, the end wall's cap fills the rest), 64 m. The top view shows six rows, a ~2 m walkway (OSM's
	# footway 6098 and the waterfront railing on its edge), three rows and a narrow quay; the grid drew
	# it as one 4.7 m slope (-17.1 to -21.8). In the frame: the top edge v 11.6, six 1.1 m treads to
	# the walkway (v 18.2..19.5, -20.3), three 1.25 m treads to the quay (v 23.25, -21.9, the schodki's
	# quay over the river's -23.1) and the quay to 0.4 m inside OSM's shore line (as `schodki_wisla`; the
	# bottom tread, standing in the water since 2026-12-11: tools/quay_water.py, `quay_water_*` below):
	# nine 0.53 m risers. The lower band has no coping or lamps of its own (`coping`). The rings' ends are
	# given to 1 cm so the two bands' end walls run on in one line (landmarks/river.gd `_pw_cheeks`). Walking stairs:
	# shared.gd SCHODKI_FLIGHTS (the south-east one along the plaza's wall, OSM's 677 by the barge).
	{"key": "pw_quay_steps", "site": "punkt_widokowy", "style": "seats", "sub": 10, "hb": -20.3, "rows": 6,
		"a": Vector2(230.4, -1051.5), "b": Vector2(234.8, -1056.4),
		"ring": [Vector2(207.02, -1072.68), Vector2(254.44, -1029.73), Vector2(259.74, -1035.59), Vector2(212.32, -1078.53)]},
	{"key": "pw_quay_low", "site": "punkt_widokowy", "style": "seats", "sub": 10, "ha": -20.3, "hb": -21.9, "rows": 3,
		"coping": false, "a": Vector2(235.7, -1057.4), "b": Vector2(238.2, -1060.2),
		"ring": [Vector2(212.32, -1078.53), Vector2(259.74, -1035.59), Vector2(264.58, -1040.93), Vector2(216.65, -1083.31)]},
	# The Bella Wiślana quay, north-west of the Patton steps (F, 2026-12-11: "this platform with umbrellas, it
	# hangs straight down into the water... ours is made wrong"; his Google aerial and the 3D Tiles
	# refs/bella_italia, refs/pawilon_scene): one flat quay top at the promenade's level from the steps' end wall
	# (`pw_quay_*`'s north-west edge) 180 m to the stair OSM maps at its far end (steps 690): the restaurant's
	# sand deck, then the planter strip, ending at the river in a vertical concrete wall that OSM's waterfront
	# railing (lines 1494) runs along. The 10 m grid drew its last 5 m as a slope from -17.1 into the water (the
	# deck's slab hung over it, the sand area lay on it). `raise`: this floor wins over the grid where it is
	# higher too (the slope under it is lifted, so people, props and the car stand level on it; the drawn
	# ground stays the grid's, hidden under the site's slab, so no sub-cells). Its wall line is the railing
	# 0.25 m riverwards; its inner edge v 11.5 of the pavilion's frame, where the promenade's grid is -17.02..-17.14.
	# The wall drops straight into the river (`quay_water_*` below): there is no lower quay or walk under it.
	{"key": "bella_quay_top", "site": "bella_italia", "style": "floor", "raise": true, "sub": 10, "hb": -17.05,
		"a": Vector2(180.0, -1110.0), "b": Vector2(180.0, -1110.0),
		"ring": [Vector2(206.28, -1071.86), Vector2(215.11, -1081.61), Vector2(214.03, -1082.54), Vector2(195.03, -1099.24),
			Vector2(165.23, -1124.74), Vector2(151.73, -1136.34), Vector2(150.43, -1137.54), Vector2(146.23, -1141.04),
			Vector2(134.43, -1150.94), Vector2(124.43, -1159.24), Vector2(122.83, -1160.54), Vector2(119.33, -1163.54),
			Vector2(117.63, -1164.94), Vector2(111.83, -1169.84), Vector2(77.73, -1198.34), Vector2(77.55, -1198.50),
			Vector2(69.65, -1189.31)]},
	# The river at the foot of that wall and of the Patton steps' bottom tread (F, 2026-12-11, his Google aerial
	# refs/bella_quay/f_aerial_quay.png and the 3D Tiles renders refs/bella_quay/3dtiles: one vertical concrete wall
	# from the deck into the water, no lower walk, only the steps go down to it). tools/quay_water.py brings OSM's
	# riverbank (3.1 m off the wall, 0.4 m off the tread) to the wall's foot; under it the 10 m grid still sloped
	# from the deck's -17 to the river over 8-25 m (the nodes just past the wall -18.7..-22.1), so the water laid
	# on it climbed the bank in a wavy line. These floors lie at the river's level (the median of the grid's river
	# nodes here, -23.13) from the wall's foot out to where the grid is at it (13 m off the deck, 15-20 m off the
	# steps): the drawn ground and the water on it lie flat and meet the wall and the tread in a straight line,
	# their grown outline (sub 5: 2.8 m) under the deck's and the tread's slabs, whose walls reach down to it.
	# In ~30 m pieces: the drawn ground takes a ring's sub-cells over its whole box. Guard:
	# game/tools/check_quay_walls.gd (the drawn ground riverward of the wall at the river's level).
	{"key": "quay_water_0", "site": "punkt_widokowy", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(258.0, -1058.0), "b": Vector2(258.0, -1058.0),
		"ring": [Vector2(264.58, -1040.93), Vector2(240.62, -1062.12), Vector2(251.88, -1074.86), Vector2(277.83, -1055.91)]},
	{"key": "quay_water_1", "site": "punkt_widokowy", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(234.0, -1079.0), "b": Vector2(234.0, -1079.0),
		"ring": [Vector2(240.62, -1062.12), Vector2(216.65, -1083.31), Vector2(226.59, -1094.55), Vector2(251.88, -1074.86)]},
	{"key": "quay_water_2", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(212.0, -1092.0), "b": Vector2(212.0, -1092.0),
		"ring": [Vector2(216.65, -1083.31), Vector2(215.11, -1081.61), Vector2(214.03, -1082.54), Vector2(195.03, -1099.24),
			Vector2(203.45, -1109.15), Vector2(225.26, -1093.05)]},
	{"key": "quay_water_3", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(192.0, -1111.0), "b": Vector2(192.0, -1111.0),
		"ring": [Vector2(195.03, -1099.24), Vector2(180.13, -1111.99), Vector2(188.55, -1121.90), Vector2(203.45, -1109.15)]},
	{"key": "quay_water_4", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(177.0, -1123.0), "b": Vector2(177.0, -1123.0),
		"ring": [Vector2(180.13, -1111.99), Vector2(165.23, -1124.74), Vector2(173.65, -1134.65), Vector2(188.55, -1121.90)]},
	{"key": "quay_water_5", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(152.0, -1141.0), "b": Vector2(152.0, -1141.0),
		"ring": [Vector2(165.23, -1124.74), Vector2(151.73, -1136.34), Vector2(150.43, -1137.54), Vector2(146.23, -1141.04),
			Vector2(134.43, -1150.94), Vector2(142.85, -1160.85), Vector2(173.65, -1134.65)]},
	{"key": "quay_water_6", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(124.0, -1164.0), "b": Vector2(124.0, -1164.0),
		"ring": [Vector2(134.43, -1150.94), Vector2(124.43, -1159.24), Vector2(122.83, -1160.54), Vector2(119.33, -1163.54),
			Vector2(117.63, -1164.94), Vector2(111.83, -1169.84), Vector2(120.25, -1179.75), Vector2(142.85, -1160.85)]},
	{"key": "quay_water_7", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(107.0, -1182.0), "b": Vector2(107.0, -1182.0),
		"ring": [Vector2(111.83, -1169.84), Vector2(94.78, -1184.09), Vector2(103.20, -1194.00), Vector2(120.25, -1179.75)]},
	{"key": "quay_water_8", "site": "bella_italia", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(88.0, -1197.0), "b": Vector2(88.0, -1197.0),
		"ring": [Vector2(94.78, -1184.09), Vector2(77.73, -1198.34), Vector2(77.55, -1198.50), Vector2(85.97, -1208.41),
			Vector2(103.20, -1194.00)]},
	# Kino Muranów's square (F, 2026-12-20: "the cinema doors are buried"; build/km2/brief.md): the 10 m
	# grid has nodes on the podium and the cinema's roof right at its foot, so the ground ramped 1-5 m up
	# the whole 170 m front (2.1 m at the doors, two thirds of the glass under it). Site-owned floors from
	# 0.3 m inside the walls out to where the grid lies at the natural level of the square (measured on the
	# grid, landmarks/muranow.gd KM_* frame (u along the front, v out to the square)): 8.10 at the doors
	# (u -8..8), the square's own fall and rise either side, the north wing 8.8-8.95, the south wing 8.95-9.3,
	# the south pavilion 9.4-10.35; `km_fore_282` the rise up OSM's flight 282 (8.55 -> 8.88). Each floor is
	# linear along u (`ha` at `a`, `hb` at `b`) and meets its neighbours' levels, and every outer edge meets the
	# grid within 0.1 m (game/tools/check_site_ground.gd). `km_fountain`: the fountain's own flat floor (the grid
	# bumps to 8.9 under it); its grown edge stays clear of the metro flights' ends north of it (277, 10.7 m).
	{"key": "km_fore_n_pav", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.95, "hb": 8.90,
		"a": Vector2(-1701.93, -1281.51), "b": Vector2(-1694.91, -1268.72),
		"ring": [Vector2(-1703.72, -1280.52), Vector2(-1696.70, -1267.73), Vector2(-1693.11, -1269.70), Vector2(-1700.13, -1282.49)]},
	{"key": "km_fore_n_wing", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.90, "hb": 8.80,
		"a": Vector2(-1696.39, -1267.90), "b": Vector2(-1677.83, -1234.09),
		"ring": [Vector2(-1703.18, -1264.17), Vector2(-1684.62, -1230.36), Vector2(-1671.04, -1237.81), Vector2(-1689.61, -1271.63)]},
	{"key": "km_fore_n_diag", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.80, "hb": 8.70,
		"a": Vector2(-1671.48, -1237.57), "b": Vector2(-1668.06, -1231.35),
		"ring": [Vector2(-1682.43, -1231.56), Vector2(-1679.01, -1225.34), Vector2(-1657.11, -1237.37), Vector2(-1660.53, -1243.58)]},
	{"key": "km_fore_n_flight", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.70, "hb": 8.18,
		"a": Vector2(-1665.17, -1232.94), "b": Vector2(-1659.35, -1222.34),
		"ring": [Vector2(-1673.23, -1228.51), Vector2(-1667.41, -1217.92), Vector2(-1651.29, -1226.77), Vector2(-1657.11, -1237.37)]},
	{"key": "km_fore_n_door", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.18, "hb": 8.10,
		"a": Vector2(-1655.58, -1224.41), "b": Vector2(-1653.76, -1221.08),
		"ring": [Vector2(-1659.44, -1222.29), Vector2(-1657.61, -1218.96), Vector2(-1649.90, -1223.20), Vector2(-1651.73, -1226.53)]},
	{"key": "km_fore_doors", "site": "kino_muranow", "style": "floor", "sub": 5, "hb": 8.10,
		"a": Vector2(-1649.91, -1214.07), "b": Vector2(-1649.91, -1214.07),
		"ring": [Vector2(-1657.61, -1218.96), Vector2(-1649.91, -1204.95), Vector2(-1642.21, -1209.18), Vector2(-1649.90, -1223.20)]},
	{"key": "km_fore_s_door", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.10, "hb": 8.20,
		"a": Vector2(-1646.06, -1207.06), "b": Vector2(-1644.23, -1203.74),
		"ring": [Vector2(-1649.91, -1204.95), Vector2(-1648.09, -1201.62), Vector2(-1640.38, -1205.85), Vector2(-1642.21, -1209.18)]},
	{"key": "km_fore_s_flight", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.20, "hb": 8.55,
		"a": Vector2(-1648.26, -1201.52), "b": Vector2(-1644.13, -1193.99),
		"ring": [Vector2(-1656.58, -1196.95), Vector2(-1652.45, -1189.42), Vector2(-1635.80, -1198.56), Vector2(-1639.94, -1206.09)]},
	{"key": "km_fore_282", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.55, "hb": 8.88,
		"a": Vector2(-1644.13, -1193.99), "b": Vector2(-1642.88, -1191.71),
		"ring": [Vector2(-1652.45, -1189.42), Vector2(-1651.20, -1187.14), Vector2(-1634.55, -1196.28), Vector2(-1635.80, -1198.56)]},
	{"key": "km_fore_s_diag", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.88, "hb": 8.95,
		"a": Vector2(-1645.94, -1190.03), "b": Vector2(-1642.33, -1183.46),
		"ring": [Vector2(-1657.33, -1183.78), Vector2(-1653.72, -1177.20), Vector2(-1630.95, -1189.71), Vector2(-1634.55, -1196.28)]},
	{"key": "km_fore_s_wing", "site": "kino_muranow", "style": "floor", "sub": 5, "ha": 8.95, "hb": 9.30,
		"a": Vector2(-1649.65, -1179.44), "b": Vector2(-1631.32, -1146.07),
		"ring": [Vector2(-1655.21, -1176.39), Vector2(-1636.88, -1143.01), Vector2(-1625.76, -1149.12), Vector2(-1644.09, -1182.50)]},
	{"key": "km_fore_s_pav", "site": "kino_muranow", "style": "floor", "sub": 10, "ha": 9.40, "hb": 10.35,
		"a": Vector2(-1631.28, -1146.09), "b": Vector2(-1624.21, -1133.21),
		"ring": [Vector2(-1631.98, -1145.71), Vector2(-1624.91, -1132.83), Vector2(-1623.51, -1133.60), Vector2(-1630.58, -1146.47)]},
	# The Syrenka's wall and slopes (2026-12-23, aerial and street photos): the square's edge falls 2.9 m to the plaza
	# within 5 m at a wall and two sett slopes, where the 10 m grid had one long ramp. Site `syrenka_powisle`.
	{"key": "sy_foot", "site": "syrenka_powisle", "style": "floor", "sub": 10, "hb": -16.62,
		"a": Vector2(554.57, -695.28), "b": Vector2(554.57, -695.28),
		"ring": [Vector2(547.07, -695.38), Vector2(549.37, -697.38), Vector2(540.19, -707.95), Vector2(545.13, -712.25), Vector2(560.87, -694.13), Vector2(553.63, -687.83)]},
	{"key": "sy_north", "site": "syrenka_powisle", "style": "floor", "sub": 10, "ha": -13.85, "hb": -16.62,
		"a": Vector2(541.95, -700.21), "b": Vector2(544.78, -702.67),
		"ring": [Vector2(537.35, -705.49), Vector2(540.19, -707.95), Vector2(549.37, -697.38), Vector2(546.54, -694.92)]},
	{"key": "sy_corner", "site": "syrenka_powisle", "style": "floor", "sub": 10, "ha": -14.3, "hb": -16.62,
		"a": Vector2(558.11, -685.11), "b": Vector2(558.43, -691.61),
		"ring": [Vector2(553.32, -687.57), Vector2(560.12, -693.47), Vector2(563.40, -689.70), Vector2(559.58, -686.78), Vector2(555.16, -685.46)]},
	# The boulevard from Most Świętokrzyski to the railway bridge (F, 2026-12-23: "these boulevards are not yet
	# redone"; docs/areas/bulwar_syrenka.md, GUGiK's current orthophoto and 1 m terrain): the 10 m grid drew the
	# bank as one slope from the plaza (-17.1) into the river. West, by the Syrenka: a 3 m wall down to a walkway
	# (-20.3), five rows to the lower quay (-21.9) and the river. Middle, by the water station: a wide terrace at the
	# walkway's level with four rows sunk into its edge, a stair and a long ramp up to the plaza between two walls.
	# East: six 0.53 m rows over 7.8 m and 234 m along, the quay at their foot, then a green bank down to the water
	# (tools/bulwar_syrenka_ground.py moves the river's edge there). `quay_water_bs_*`: the river flat at the quay
	# walls' foot. The walls stand on OSM's own lines, so city_barriers.gd leaves those out. Site `bulwar_syrenka`.
	{"key": "bs_w_walk", "site": "bulwar_syrenka", "style": "floor", "sub": 10, "hb": -20.3,
		"a": Vector2(569.84, -730.50), "b": Vector2(569.84, -730.50),
		"ring": [Vector2(536.45, -767.64), Vector2(602.00, -692.30), Vector2(603.22, -693.36), Vector2(537.67, -768.70)]},
	{"key": "bs_w_rows", "site": "bulwar_syrenka", "style": "seats", "sub": 10, "ha": -20.3, "hb": -21.9, "ride": true, "rows": 5, "coping": false,
		"a": Vector2(570.45, -731.03), "b": Vector2(574.52, -734.58),
		"ring": [Vector2(537.67, -768.70), Vector2(603.22, -693.36), Vector2(608.00, -697.40), Vector2(564.35, -748.22), Vector2(555.93, -757.97),
			Vector2(544.70, -770.90)]},
	{"key": "bs_m_stair", "site": "bulwar_syrenka", "style": "stair", "sub": 10, "ha": -17.1, "hb": -20.3,
		"a": Vector2(600.95, -691.40), "b": Vector2(605.22, -686.50),
		"ring": [Vector2(599.90, -690.50), Vector2(602.00, -692.30), Vector2(606.27, -687.40), Vector2(604.17, -685.60)]},
	{"key": "bs_m_terrace", "site": "bulwar_syrenka", "style": "floor", "sub": 10, "hb": -20.3,
		"a": Vector2(621.33, -670.28), "b": Vector2(621.33, -670.28),
		"ring": [Vector2(602.00, -692.30), Vector2(608.00, -697.40), Vector2(641.50, -656.60), Vector2(638.60, -654.20), Vector2(652.88, -640.60),
			Vector2(646.20, -636.40), Vector2(642.90, -640.80), Vector2(618.60, -671.40), Vector2(618.50, -671.60), Vector2(614.40, -676.60),
			Vector2(610.90, -680.90), Vector2(609.00, -679.40), Vector2(606.10, -683.00), Vector2(604.17, -685.60), Vector2(606.27, -687.40)]},
	{"key": "bs_m_rows", "site": "bulwar_syrenka", "style": "seats", "sub": 10, "ha": -20.3, "hb": -21.9, "ride": true, "rows": 4, "coping": false,
		"a": Vector2(620.17, -673.75), "b": Vector2(623.03, -676.10),
		"ring": [Vector2(609.38, -686.89), Vector2(630.96, -660.61), Vector2(635.29, -664.17), Vector2(613.71, -690.44)]},
	{"key": "bs_m_ramp", "site": "bulwar_syrenka", "style": "floor", "sub": 10, "ha": -20.3, "hb": -17.1,
		"a": Vector2(617.60, -670.80), "b": Vector2(642.20, -640.20),
		"ring": [Vector2(616.60, -670.10), Vector2(618.60, -671.40), Vector2(642.90, -640.80), Vector2(641.50, -639.60)]},
	{"key": "bs_s_rows", "site": "bulwar_syrenka", "style": "seats", "sub": 10, "ha": -17.1, "hb": -20.3, "ride": true, "rows": 6,
		"a": Vector2(712.62, -538.98), "b": Vector2(718.92, -543.58),
		"ring": [Vector2(643.44, -633.70), Vector2(782.00, -444.00), Vector2(791.45, -450.90), Vector2(652.88, -640.60)]},
	{"key": "bs_s_bank", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "ha": -20.3, "hb": -23.13,
		"a": Vector2(722.48, -546.17), "b": Vector2(727.16, -549.60),
		"ring": [Vector2(638.60, -654.20), Vector2(652.88, -640.60), Vector2(791.45, -450.90), Vector2(801.38, -458.16), Vector2(662.82, -647.86),
			Vector2(648.00, -662.00), Vector2(641.50, -656.60)]},
	{"key": "quay_water_bs_0", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "hb": -23.2, "water": true,
		"a": Vector2(559.81, -764.15), "b": Vector2(559.81, -764.15),
		"ring": [Vector2(544.70, -770.90), Vector2(564.35, -748.22), Vector2(574.91, -757.41), Vector2(555.26, -780.09)]},
	{"key": "quay_water_bs_1", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "hb": -23.2, "water": true,
		"a": Vector2(580.56, -740.10), "b": Vector2(580.56, -740.10),
		"ring": [Vector2(564.35, -748.22), Vector2(586.20, -722.80), Vector2(596.76, -731.99), Vector2(574.91, -757.41)]},
	{"key": "quay_water_bs_2", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "hb": -23.2, "water": true,
		"a": Vector2(602.38, -714.69), "b": Vector2(602.38, -714.69),
		"ring": [Vector2(586.20, -722.80), Vector2(607.60, -697.87), Vector2(618.56, -706.59), Vector2(596.76, -731.99)]},
	{"key": "quay_water_bs_3", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "hb": -23.2, "water": true,
		"a": Vector2(621.66, -691.79), "b": Vector2(621.66, -691.79),
		"ring": [Vector2(607.60, -697.87), Vector2(624.75, -677.00), Vector2(635.31, -686.19), Vector2(618.56, -706.59)]},
	{"key": "quay_water_bs_4", "site": "bulwar_syrenka", "style": "floor", "sub": 5, "hb": -23.2, "water": true,
		"a": Vector2(638.41, -671.39), "b": Vector2(638.41, -671.39),
		"ring": [Vector2(624.75, -677.00), Vector2(641.50, -656.60), Vector2(652.06, -665.79), Vector2(635.31, -686.19)]},
	# Stone boulevard (bulwar_stone.gd). Each slab starts along its river face, in upstream order.
	# The promenade crosses the grid in both directions. Raise the blurred shore and cut the inland
	# rise too (cut requests fine cells under a raised slab). The low walk splits again under the bridge.
	# The staircase rings start along a side of the flight. Their ride planes and the green seat bands
	# run from a to b, with the same row count as the visible treads and the crowd plan.
	{"key": "stone_a_walk", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -20.3, "raise": true,
		"a": Vector2(-353.50, -1659.60), "b": Vector2(-353.50, -1659.60),
		"ring": [Vector2(-353.50, -1659.60), Vector2(-342.40, -1643.40), Vector2(-326.80, -1621.00), Vector2(-305.50, -1590.90),
			Vector2(-304.48, -1585.54), Vector2(-293.49, -1571.00), Vector2(-274.55, -1546.20), Vector2(-255.15, -1522.95),
			Vector2(-258.03, -1520.17), Vector2(-284.00, -1551.67), Vector2(-294.65, -1565.71), Vector2(-307.36, -1583.05),
			Vector2(-332.96, -1619.49), Vector2(-351.94, -1646.62), Vector2(-356.50, -1656.68)]},
	{"key": "stone_a_quay", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -21.9, "raise": true,
		"a": Vector2(-300.00, -1583.50), "b": Vector2(-300.00, -1583.50),
		"ring": [Vector2(-300.00, -1583.50), Vector2(-287.00, -1566.70), Vector2(-272.00, -1547.70), Vector2(-253.30, -1524.70),
			Vector2(-255.15, -1522.95), Vector2(-274.55, -1546.20), Vector2(-293.49, -1571.00), Vector2(-304.48, -1585.54),
			Vector2(-305.50, -1590.90)]},
	{"key": "stone_a_463", "site": "bulwar_stone_a", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(-245.31, -1511.18), "b": Vector2(-255.94, -1522.18),
		"ring": [Vector2(-253.30, -1524.70), Vector2(-243.49, -1512.93), Vector2(-247.22, -1509.34), Vector2(-258.03, -1520.17)]},
	{"key": "stone_a_landing", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -17.05, "raise": true,
		"a": Vector2(-243.49, -1512.93), "b": Vector2(-243.49, -1512.93),
		"ring": [Vector2(-243.49, -1512.93), Vector2(-241.00, -1509.90), Vector2(-231.35, -1498.11), Vector2(-233.27, -1496.26),
			Vector2(-247.22, -1509.34)]},
	{"key": "stone_a_2004", "site": "bulwar_stone_a", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(-232.40, -1497.09), "b": Vector2(-228.23, -1492.78),
		"ring": [Vector2(-231.35, -1498.11), Vector2(-227.41, -1493.57), Vector2(-229.31, -1491.73), Vector2(-233.27, -1496.26)]},
	{"key": "stone_a_pier", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -20.3, "raise": true,
		"a": Vector2(-227.41, -1493.57), "b": Vector2(-227.41, -1493.57),
		"ring": [Vector2(-227.41, -1493.57), Vector2(-220.50, -1485.80), Vector2(-222.30, -1484.20), Vector2(-229.31, -1491.73)]},
	{"key": "stone_a_top", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -17.05, "raise": true, "cut": true,
		"a": Vector2(-356.50, -1656.68), "b": Vector2(-356.50, -1656.68),
		"ring": [Vector2(-356.50, -1656.68), Vector2(-351.94, -1646.62), Vector2(-332.96, -1619.49), Vector2(-307.36, -1583.05),
			Vector2(-294.65, -1565.71), Vector2(-284.00, -1551.67), Vector2(-258.03, -1520.17), Vector2(-247.22, -1509.34),
			Vector2(-233.27, -1496.26), Vector2(-229.31, -1491.73), Vector2(-222.30, -1484.20), Vector2(-215.95, -1477.53),
			Vector2(-199.59, -1459.27), Vector2(-154.70, -1407.80), Vector2(-172.23, -1390.88), Vector2(-175.12, -1395.32), Vector2(-220.77, -1442.99), Vector2(-218.45, -1445.22), Vector2(-227.06, -1454.42), Vector2(-243.68, -1482.86),
			Vector2(-248.13, -1487.46), Vector2(-250.65, -1485.03), Vector2(-276.35, -1511.65), Vector2(-277.79, -1510.26), Vector2(-297.89, -1533.94),
			Vector2(-305.40, -1548.93), Vector2(-309.26, -1559.11), Vector2(-324.18, -1579.45), Vector2(-339.30, -1588.48),
			Vector2(-366.68, -1628.49), Vector2(-369.52, -1644.10)]},
	{"key": "stone_a_garden", "site": "bulwar_stone_a", "style": "seats", "sub": 5, "hb": -17.05, "raise": true, "cut": true, "ha": -14.3, "rows": 5, "ride": true,
		"a": Vector2(-274.44, -1499.59), "b": Vector2(-269.40, -1504.45),
		"ring": [Vector2(-276.35, -1511.65), Vector2(-262.11, -1496.90), Vector2(-264.16, -1488.94), Vector2(-281.38, -1506.78)]},
	{"key": "stone_a_garden_e", "site": "bulwar_stone_a", "style": "seats", "sub": 5, "hb": -17.05, "raise": true, "cut": true, "ha": -14.3, "rows": 5, "ride": true,
		"a": Vector2(-257.07, -1481.61), "b": Vector2(-252.04, -1486.47),
		"ring": [Vector2(-258.63, -1493.30), Vector2(-250.65, -1485.03), Vector2(-255.68, -1480.17), Vector2(-260.68, -1485.35)]},
	{"key": "stone_a_474", "site": "bulwar_stone_a", "style": "stair", "sub": 5, "hb": -17.05, "raise": true, "ha": -14.3, "rows": 16, "ride": true,
		"a": Vector2(-264.02, -1488.80), "b": Vector2(-258.98, -1493.66),
		"ring": [Vector2(-258.63, -1493.30), Vector2(-260.68, -1485.35), Vector2(-264.16, -1488.94), Vector2(-262.11, -1496.90)]},
	{"key": "stone_a_bridge", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-366.68, -1628.49), "b": Vector2(-366.68, -1628.49),
		"ring": [Vector2(-366.68, -1628.49), Vector2(-339.30, -1588.48), Vector2(-341.53, -1586.33), Vector2(-368.98, -1626.27)]},
	{"key": "stone_a_crest", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-305.40, -1548.93), "b": Vector2(-305.40, -1548.93),
		"ring": [Vector2(-305.40, -1548.93), Vector2(-297.89, -1533.94), Vector2(-277.79, -1510.26), Vector2(-281.38, -1506.78),
			Vector2(-255.70, -1480.15), Vector2(-245.61, -1469.74), Vector2(-237.09, -1455.16),
			Vector2(-255.08, -1473.79), Vector2(-284.26, -1504.00), Vector2(-303.64, -1528.39), Vector2(-313.75, -1540.87)]},
	# The one-way lane comes down from the embankment to the promenade between the two parts of the crest. It and
	# the promenade beside it take 1 m cells, so the drawn ground under the lane is not pulled down to the promenade.
	{"key": "stone_a_side", "site": "bulwar_stone_a", "style": "floor", "sub": 10, "hb": -17.05, "raise": true, "cut": true,
		"a": Vector2(-248.13, -1487.46), "b": Vector2(-248.13, -1487.46),
		"ring": [Vector2(-248.13, -1487.46), Vector2(-243.68, -1482.86), Vector2(-227.06, -1454.42), Vector2(-218.45, -1445.22),
			Vector2(-220.77, -1442.99), Vector2(-224.92, -1447.31), Vector2(-229.69, -1452.86), Vector2(-246.31, -1481.29),
			Vector2(-253.01, -1477.40), Vector2(-255.68, -1480.17), Vector2(-250.65, -1485.03)]},
	{"key": "stone_a_ramp", "site": "bulwar_stone_a", "style": "floor", "sub": 10, "hb": -17.05, "raise": true, "cut": true, "ha": -14.3,
		"a": Vector2(-232.21, -1451.40), "b": Vector2(-248.83, -1479.84),
		"ring": [Vector2(-246.31, -1481.29), Vector2(-229.69, -1452.86), Vector2(-234.20, -1450.24), Vector2(-245.61, -1469.74), Vector2(-253.01, -1477.40)]},
	{"key": "stone_a_crest_e", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-229.69, -1452.86), "b": Vector2(-229.69, -1452.86),
		"ring": [Vector2(-229.69, -1452.86), Vector2(-224.92, -1447.31), Vector2(-175.12, -1395.32), Vector2(-172.23, -1390.88), Vector2(-175.10, -1388.10), Vector2(-233.10, -1450.89)]},
	# The second plaza. Two flights flank the recessed landing. Beyond it 687 leads down to the
	# narrow quay under the pavilions. The landward ramp climbs behind the cycle path.
	{"key": "stone_b_tip", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -17.05, "raise": true,
		"a": Vector2(-154.70, -1407.80), "b": Vector2(-154.70, -1407.80),
		"ring": [Vector2(-154.70, -1407.80), Vector2(-152.45, -1409.64), Vector2(-140.15, -1395.64), Vector2(-139.42, -1395.04),
			Vector2(-141.28, -1393.24)]},
	{"key": "stone_b_693", "site": "bulwar_stone_b", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(-139.77, -1394.70), "b": Vector2(-128.38, -1382.91),
		"ring": [Vector2(-139.42, -1395.04), Vector2(-126.46, -1384.76), Vector2(-129.35, -1381.97), Vector2(-141.28, -1393.24)]},
	{"key": "stone_b_landing", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -20.3, "raise": true,
		"a": Vector2(-126.46, -1384.76), "b": Vector2(-126.46, -1384.76),
		"ring": [Vector2(-126.46, -1384.76), Vector2(-120.45, -1379.99), Vector2(-123.42, -1377.13), Vector2(-129.35, -1381.97)]},
	{"key": "stone_b_692", "site": "bulwar_stone_b", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(-117.70, -1374.73), "b": Vector2(-121.66, -1378.83),
		"ring": [Vector2(-120.45, -1379.99), Vector2(-115.90, -1376.57), Vector2(-119.10, -1373.37), Vector2(-123.42, -1377.13)]},
	{"key": "stone_b_point", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -17.05, "raise": true,
		"a": Vector2(-115.90, -1376.57), "b": Vector2(-115.90, -1376.57),
		"ring": [Vector2(-115.90, -1376.57), Vector2(-114.13, -1377.58), Vector2(-107.05, -1364.44), Vector2(-96.10, -1354.16),
			Vector2(-99.87, -1350.51), Vector2(-119.10, -1373.37)]},
	{"key": "stone_b_687", "site": "bulwar_stone_b", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(-97.72, -1352.60), "b": Vector2(-89.80, -1344.40),
		"ring": [Vector2(-96.10, -1354.16), Vector2(-87.78, -1346.35), Vector2(-91.56, -1342.70), Vector2(-99.87, -1350.51)]},
	{"key": "stone_b_walk", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -20.3, "raise": true,
		"a": Vector2(-87.78, -1346.35), "b": Vector2(-87.78, -1346.35),
		"ring": [Vector2(-87.78, -1346.35), Vector2(-41.30, -1302.60), Vector2(-44.83, -1299.13), Vector2(-55.20, -1308.72),
			Vector2(-53.32, -1310.81), Vector2(-80.39, -1336.10), Vector2(-82.41, -1334.16), Vector2(-91.56, -1342.70)]},
	{"key": "stone_b_top", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -17.05, "raise": true, "cut": true,
		"a": Vector2(-154.70, -1407.80), "b": Vector2(-154.70, -1407.80),
		"ring": [Vector2(-154.70, -1407.80), Vector2(-141.28, -1393.24), Vector2(-129.35, -1381.97), Vector2(-123.42, -1377.13),
			Vector2(-119.10, -1373.37), Vector2(-99.87, -1350.51), Vector2(-91.56, -1342.70), Vector2(-82.41, -1334.16),
			Vector2(-80.39, -1336.10), Vector2(-53.32, -1310.81), Vector2(-55.20, -1308.72), Vector2(-44.83, -1299.13),
			Vector2(-41.30, -1302.60), Vector2(-19.03, -1283.17), Vector2(-35.84, -1266.94), Vector2(-61.16, -1278.77),
			Vector2(-120.91, -1340.63), Vector2(-123.79, -1337.85), Vector2(-138.38, -1352.95), Vector2(-134.49, -1356.70),
			Vector2(-141.58, -1364.04), Vector2(-143.66, -1362.03), Vector2(-146.44, -1364.90), Vector2(-148.24, -1363.17),
			Vector2(-152.96, -1368.06), Vector2(-149.08, -1371.81), Vector2(-162.28, -1385.48), Vector2(-165.44, -1382.42),
			Vector2(-172.23, -1390.88)]},
	{"key": "stone_b_garden", "site": "bulwar_stone_b", "style": "seats", "sub": 5, "hb": -17.05, "raise": true, "cut": true, "ha": -14.3, "rows": 5, "ride": true,
		"a": Vector2(-159.91, -1375.25), "b": Vector2(-156.03, -1379.00),
		"ring": [Vector2(-162.28, -1385.48), Vector2(-149.08, -1371.81), Vector2(-152.96, -1368.06), Vector2(-166.16, -1381.72)]},
	{"key": "stone_b_garden_e", "site": "bulwar_stone_b", "style": "seats", "sub": 5, "hb": -17.05, "raise": true, "cut": true, "ha": -14.3, "rows": 5, "ride": true,
		"a": Vector2(-139.76, -1354.39), "b": Vector2(-135.88, -1358.14),
		"ring": [Vector2(-137.41, -1359.72), Vector2(-134.49, -1356.70), Vector2(-138.38, -1352.95), Vector2(-141.29, -1355.97)]},
	{"key": "stone_b_473", "site": "bulwar_stone_b", "style": "stair", "sub": 5, "hb": -17.05, "raise": true, "ha": -14.3, "rows": 15, "ride": true,
		"a": Vector2(-143.24, -1357.99), "b": Vector2(-139.35, -1361.74),
		"ring": [Vector2(-137.41, -1359.72), Vector2(-141.29, -1355.97), Vector2(-145.46, -1360.29), Vector2(-141.58, -1364.04)]},
	{"key": "stone_b_1420", "site": "bulwar_stone_b", "style": "stair", "sub": 5, "hb": -17.05, "raise": true, "ha": -15.1, "rows": 11, "ride": true,
		"a": Vector2(-144.74, -1360.98), "b": Vector2(-147.52, -1363.86),
		"ring": [Vector2(-146.44, -1364.90), Vector2(-143.66, -1362.03), Vector2(-145.46, -1360.29), Vector2(-148.24, -1363.17)]},
	{"key": "stone_b_ramp", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -17.05, "raise": true, "ha": -14.3,
		"a": Vector2(-62.60, -1277.38), "b": Vector2(-122.35, -1339.24),
		"ring": [Vector2(-120.91, -1340.63), Vector2(-61.16, -1278.77), Vector2(-64.04, -1275.99), Vector2(-123.79, -1337.85)]},
	{"key": "stone_b_crest", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-172.23, -1390.88), "b": Vector2(-172.23, -1390.88),
		"ring": [Vector2(-172.23, -1390.88), Vector2(-165.44, -1382.42), Vector2(-166.16, -1381.72), Vector2(-64.04, -1275.99),
			Vector2(-66.27, -1273.83), Vector2(-168.39, -1379.57), Vector2(-175.10, -1388.10)]},
	# By the footbridge only the upper bank changes. The two deck heads and the mapped stair
	# interrupt the parapet. Beyond the cycle ramp the wall steps back behind the line of trees.
	{"key": "stone_b_head", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-61.16, -1278.77), "b": Vector2(-61.16, -1278.77),
		"ring": [Vector2(-61.16, -1278.77), Vector2(-35.84, -1266.94), Vector2(-30.75, -1259.47), Vector2(-36.53, -1252.58),
			Vector2(-64.04, -1275.99)]},
	{"key": "stone_b_field", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(-17.38, -1238.07), "b": Vector2(-17.38, -1238.07),
		"ring": [Vector2(-17.38, -1238.07), Vector2(29.35, -1198.86), Vector2(37.69, -1187.03), Vector2(55.31, -1172.24),
			Vector2(53.58, -1170.17), Vector2(35.96, -1184.96), Vector2(26.65, -1195.64), Vector2(-20.08, -1234.85)]},
	{"key": "stone_b_field_e", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -14.3, "raise": true,
		"a": Vector2(59.14, -1169.03), "b": Vector2(59.14, -1169.03),
		"ring": [Vector2(59.14, -1169.03), Vector2(130.38, -1109.25), Vector2(127.81, -1106.18), Vector2(57.41, -1166.96)]},
	{"key": "stone_b_fork", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -13.4, "raise": true,
		"a": Vector2(-29.49, -1253.19), "b": Vector2(-29.49, -1253.19),
		"ring": [Vector2(-29.49, -1253.19), Vector2(-18.76, -1244.19), Vector2(-21.98, -1240.36), Vector2(-32.70, -1249.36)]},
	# Water strips along the actual water polygon, extending 17 m into the channel so the
	# grid slope ends under water. Local wet grid medians are -23.34..-23.21 m. Share vertices across turns and with the slab edges above.
	{"key": "quay_water_stone_a0", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -23.33, "water": true,
		"a": Vector2(-353.50, -1659.60), "b": Vector2(-353.50, -1659.60),
		"ring": [Vector2(-353.50, -1659.60), Vector2(-342.40, -1643.40), Vector2(-326.80, -1621.00), Vector2(-305.50, -1590.90),
			Vector2(-293.27, -1602.71), Vector2(-341.27, -1671.41)]},
	{"key": "quay_water_stone_a1", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -23.33, "water": true,
		"a": Vector2(-305.50, -1590.90), "b": Vector2(-305.50, -1590.90),
		"ring": [Vector2(-305.50, -1590.90), Vector2(-300.00, -1583.50), Vector2(-287.00, -1566.70), Vector2(-272.00, -1547.70),
			Vector2(-253.30, -1524.70), Vector2(-241.07, -1536.51), Vector2(-293.27, -1602.71)]},
	{"key": "quay_water_stone_a2", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -23.33, "water": true,
		"a": Vector2(-253.30, -1524.70), "b": Vector2(-253.30, -1524.70),
		"ring": [Vector2(-253.30, -1524.70), Vector2(-241.00, -1509.90), Vector2(-230.20, -1496.70), Vector2(-220.50, -1485.80),
			Vector2(-222.30, -1484.20), Vector2(-210.07, -1496.01), Vector2(-241.07, -1536.51)]},
	{"key": "quay_water_stone_a3", "site": "bulwar_stone_a", "style": "floor", "sub": 5, "hb": -23.33, "water": true,
		"a": Vector2(-222.30, -1484.20), "b": Vector2(-222.30, -1484.20),
		"ring": [Vector2(-222.30, -1484.20), Vector2(-215.95, -1477.53), Vector2(-199.59, -1459.27), Vector2(-154.70, -1407.80),
			Vector2(-142.47, -1419.61), Vector2(-210.07, -1496.01)]},
	{"key": "quay_water_stone_b0", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -23.26, "water": true,
		"a": Vector2(-154.70, -1407.80), "b": Vector2(-154.70, -1407.80),
		"ring": [Vector2(-154.70, -1407.80), Vector2(-152.45, -1409.64), Vector2(-140.15, -1395.64), Vector2(-115.90, -1376.57),
			Vector2(-114.13, -1377.58), Vector2(-101.90, -1389.39), Vector2(-142.47, -1419.61)]},
	{"key": "quay_water_stone_b1", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -23.26, "water": true,
		"a": Vector2(-114.13, -1377.58), "b": Vector2(-114.13, -1377.58),
		"ring": [Vector2(-114.13, -1377.58), Vector2(-107.05, -1364.44), Vector2(-94.82, -1376.25), Vector2(-101.90, -1389.39)]},
	{"key": "quay_water_stone_b2", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -23.26, "water": true,
		"a": Vector2(-107.05, -1364.44), "b": Vector2(-107.05, -1364.44),
		"ring": [Vector2(-107.05, -1364.44), Vector2(-41.30, -1302.60), Vector2(-29.07, -1314.41), Vector2(-94.82, -1376.25)]},
	{"key": "quay_water_stone_b3", "site": "bulwar_stone_b", "style": "floor", "sub": 5, "hb": -23.26, "water": true,
		"a": Vector2(-41.30, -1302.60), "b": Vector2(-41.30, -1302.60),
		"ring": [Vector2(-41.30, -1302.60), Vector2(-19.03, -1283.17), Vector2(-6.80, -1294.98), Vector2(-29.07, -1314.41)]},
	# Join paths 3233 and 3774 to the railway end of the existing steps.
	{"key": "solec_join_low", "site": "bulwar_solec", "style": "floor", "sub": 10, "raise": true, "ha": -18.99, "hb": -20.45,
		"a": Vector2(786.1652, -447.1366), "b": Vector2(789.2632, -442.5439),
		"ring": [Vector2(787.0771, -447.7517), Vector2(790.3077, -443.2485), Vector2(788.4839, -442.0183), Vector2(785.2533, -446.5214)]},
	{"key": "solec_join_high", "site": "bulwar_solec", "style": "floor", "sub": 10, "raise": true, "ha": -17.12, "hb": -17.4,
		"a": Vector2(779.6576, -442.7468), "b": Vector2(782.7555, -438.1542),
		"ring": [Vector2(780.5695, -443.3620), Vector2(783.7752, -438.8420), Vector2(781.9514, -437.6118), Vector2(778.7457, -442.1317)]},
	# Plan C. Follow the water polygon through the break between shore runs 208 and 207.
	# The short first floor closes the corner between quay_water_0 and the restaurant berth.
	{"key": "quay_water_bk_0", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(264.58, -1040.93), "b": Vector2(264.58, -1040.93),
		"ring": [Vector2(264.58, -1040.93), Vector2(283.60, -1024.70), Vector2(298.03, -1039.39), Vector2(277.83, -1055.91)]},
	{"key": "quay_water_bk_1", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(283.60, -1024.70), "b": Vector2(283.60, -1024.70),
		"ring": [Vector2(283.60, -1024.70), Vector2(315.02, -996.30), Vector2(328.91, -1010.45), Vector2(298.03, -1039.39)]},
	{"key": "quay_water_bk_2", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(315.02, -996.30), "b": Vector2(315.02, -996.30),
		"ring": [Vector2(315.02, -996.30), Vector2(347.00, -967.40), Vector2(361.04, -981.68), Vector2(328.91, -1010.45)]},
	{"key": "quay_water_bk_3", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(347.00, -967.40), "b": Vector2(347.00, -967.40),
		"ring": [Vector2(347.00, -967.40), Vector2(382.60, -933.70), Vector2(396.70, -948.04), Vector2(361.04, -981.68)]},
	# Along paths 6103 and 6098. Each bay starts along its river edge. The walk continues
	# through both landings. Narrow flights take their own rings so the crowd keeps clear.
	{"key": "bk_quay", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -21.9, "raise": true, "cut": true,
		"a": Vector2(264.58, -1040.93), "b": Vector2(264.58, -1040.93),
		"ring": [Vector2(264.58, -1040.93), Vector2(283.60, -1024.70), Vector2(347.00, -967.40), Vector2(382.60, -933.70),
			Vector2(381.04, -932.30), Vector2(365.46, -946.91), Vector2(363.72, -948.56), Vector2(343.15, -967.86),
			Vector2(326.90, -982.28), Vector2(325.11, -983.89), Vector2(274.98, -1029.18), Vector2(273.19, -1030.79),
			Vector2(263.21, -1039.42)]},
	{"key": "bk_walk", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -20.3, "raise": true, "cut": true,
		"a": Vector2(261.09, -1037.08), "b": Vector2(261.09, -1037.08),
		"ring": [Vector2(261.09, -1037.08), Vector2(270.05, -1029.16), Vector2(271.84, -1027.55), Vector2(321.80, -982.38),
			Vector2(323.59, -980.77), Vector2(341.46, -966.15), Vector2(362.64, -945.90), Vector2(364.38, -944.24),
			Vector2(378.91, -930.39), Vector2(376.79, -928.49), Vector2(363.03, -942.01), Vector2(361.32, -943.69),
			Vector2(339.99, -964.65), Vector2(336.42, -961.01), Vector2(328.83, -970.84), Vector2(330.52, -972.56),
			Vector2(316.40, -976.80), Vector2(318.84, -982.07), Vector2(269.23, -1026.75), Vector2(267.44, -1028.36),
			Vector2(262.10, -1026.06), Vector2(256.10, -1031.50), Vector2(259.74, -1035.59)]},
	{"key": "bk_apron", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -17.05, "raise": true, "cut": true,
		"a": Vector2(269.23, -1026.75), "b": Vector2(269.23, -1026.75),
		"ring": [Vector2(269.23, -1026.75), Vector2(318.84, -982.07), Vector2(316.40, -976.80), Vector2(263.88, -1024.45)]},
	{"key": "bk_top", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -17.05, "raise": true, "cut": true,
		"a": Vector2(314.72, -975.08), "b": Vector2(314.72, -975.08),
		"ring": [Vector2(314.72, -975.08), Vector2(328.83, -970.84), Vector2(336.42, -961.01), Vector2(359.10, -938.72),
			Vector2(360.81, -937.04), Vector2(373.00, -925.10), Vector2(368.78, -920.80), Vector2(332.21, -956.73),
			Vector2(312.73, -973.07)]},
	{"key": "bk_stone_w", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "cut": true,
		"a": Vector2(265.57, -1033.12), "b": Vector2(267.69, -1035.55),
		"ring": [Vector2(263.21, -1039.42), Vector2(273.19, -1030.79), Vector2(270.05, -1029.16), Vector2(261.09, -1037.08)]},
	{"key": "bk_676_low", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 9, "ride": true,
		"a": Vector2(270.94, -1028.36), "b": Vector2(273.17, -1030.82),
		"ring": [Vector2(273.19, -1030.79), Vector2(274.98, -1029.18), Vector2(271.84, -1027.55), Vector2(270.05, -1029.16)]},
	{"key": "bk_stone", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "cut": true,
		"a": Vector2(296.82, -1004.97), "b": Vector2(299.05, -1007.44),
		"ring": [Vector2(274.98, -1029.18), Vector2(325.11, -983.89), Vector2(321.80, -982.38), Vector2(271.84, -1027.55)]},
	{"key": "bk_679", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 9, "ride": true,
		"a": Vector2(322.69, -981.57), "b": Vector2(324.94, -984.05),
		"ring": [Vector2(325.11, -983.89), Vector2(326.90, -982.28), Vector2(323.59, -980.77), Vector2(321.80, -982.38)]},
	{"key": "bk_low_w", "site": "bulwar_kopernik", "style": "seats", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 3, "ride": true,
		"a": Vector2(332.52, -973.46), "b": Vector2(334.37, -975.63),
		"ring": [Vector2(326.90, -982.28), Vector2(343.15, -967.86), Vector2(341.46, -966.15), Vector2(323.59, -980.77)]},
	{"key": "bk_low", "site": "bulwar_kopernik", "style": "seats", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 3, "ride": true,
		"a": Vector2(352.05, -956.02), "b": Vector2(353.80, -957.86),
		"ring": [Vector2(343.15, -967.86), Vector2(363.72, -948.56), Vector2(362.64, -945.90), Vector2(341.46, -966.15)]},
	{"key": "bk_678_low", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 9, "ride": true,
		"a": Vector2(363.51, -945.07), "b": Vector2(365.35, -947.01),
		"ring": [Vector2(363.72, -948.56), Vector2(365.46, -946.91), Vector2(364.38, -944.24), Vector2(362.64, -945.90)]},
	{"key": "bk_low_e", "site": "bulwar_kopernik", "style": "seats", "sub": 5, "hb": -21.9, "raise": true, "ha": -20.3, "rows": 3, "ride": true,
		"a": Vector2(371.64, -937.32), "b": Vector2(373.55, -939.33),
		"ring": [Vector2(365.46, -946.91), Vector2(381.04, -932.30), Vector2(378.91, -930.39), Vector2(364.38, -944.24)]},
	{"key": "bk_676", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(262.99, -1025.25), "b": Vector2(266.54, -1029.18),
		"ring": [Vector2(267.44, -1028.36), Vector2(269.23, -1026.75), Vector2(263.88, -1024.45), Vector2(262.10, -1026.06)]},
	{"key": "bk_675", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(315.56, -975.94), "b": Vector2(329.68, -971.70),
		"ring": [Vector2(316.40, -976.80), Vector2(330.52, -972.56), Vector2(328.83, -970.84), Vector2(314.72, -975.08)]},
	{"key": "bk_rows", "site": "bulwar_kopernik", "style": "seats", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 6, "ride": true,
		"a": Vector2(347.76, -949.87), "b": Vector2(351.33, -953.50),
		"ring": [Vector2(339.99, -964.65), Vector2(361.32, -943.69), Vector2(359.10, -938.72), Vector2(336.42, -961.01)]},
	{"key": "bk_678", "site": "bulwar_kopernik", "style": "stair", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 18, "ride": true,
		"a": Vector2(359.96, -937.88), "b": Vector2(363.53, -941.52),
		"ring": [Vector2(361.32, -943.69), Vector2(363.03, -942.01), Vector2(360.81, -937.04), Vector2(359.10, -938.72)]},
	{"key": "bk_rows_e", "site": "bulwar_kopernik", "style": "seats", "sub": 5, "hb": -20.3, "raise": true, "ha": -17.05, "rows": 6, "ride": true,
		"a": Vector2(366.91, -931.07), "b": Vector2(370.47, -934.70),
		"ring": [Vector2(363.03, -942.01), Vector2(376.79, -928.49), Vector2(373.00, -925.10), Vector2(360.81, -937.04)]},
	# Plan B. The crest starts at stone_b_field_e. Path 323 climbs between the field
	# stones and the grey setts, meeting the upper walk just before pw_steps.
	{"key": "bk_crest", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -14.3, "raise": true, "cut": true,
		"a": Vector2(130.38, -1109.25), "b": Vector2(130.38, -1109.25),
		"ring": [Vector2(130.38, -1109.25), Vector2(131.51, -1101.25), Vector2(169.21, -1067.78), Vector2(185.18, -1053.21),
			Vector2(225.51, -1017.27), Vector2(223.46, -1014.82), Vector2(183.06, -1050.68), Vector2(128.93, -1098.19),
			Vector2(127.81, -1106.18)]},
	{"key": "bk_ramp", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -14.3, "raise": true, "ha": -16.65, "cut": true,
		"a": Vector2(188.01, -1056.58), "b": Vector2(229.37, -1021.87),
		"ring": [Vector2(188.59, -1057.27), Vector2(229.53, -1022.06), Vector2(225.51, -1017.27), Vector2(187.43, -1055.89)]},
	{"key": "bk_head", "site": "bulwar_kopernik", "style": "floor", "sub": 5, "hb": -14.3, "raise": true, "cut": true,
		"a": Vector2(229.53, -1022.06), "b": Vector2(229.53, -1022.06),
		"ring": [Vector2(229.53, -1022.06), Vector2(239.50, -1013.30), Vector2(235.60, -1008.68), Vector2(225.51, -1017.27)]},
	# Solec (plan E, bulwar_solec.gd). Each straight length starts at the shore, runs upstream,
	# then returns along the inland edge of path 3774. The six rows start 2.2 m from that edge.
	# Hold both walks even where the grid sags. The drawn slope stays under the seats.
	{"key": "solec_rows_0", "site": "bulwar_solec", "style": "seats", "sub": 10, "ha": -17.4, "hb": -20.45,
		"ride": true, "raise": true, "rows": 6, "coping": false, "a": Vector2(842.1716, -357.0094), "b": Vector2(846.5686, -360.1471),
		"ring": [Vector2(791.4020, -443.9866), Vector2(807.8404, -426.1261), Vector2(820.6670, -407.8799), Vector2(837.0407, -382.0148),
			Vector2(851.6735, -361.6095), Vector2(865.7305, -342.0221), Vector2(871.7538, -333.4682), Vector2(869.8720, -332.1988),
			Vector2(886.6769, -308.1443), Vector2(888.4178, -309.3186), Vector2(898.6330, -295.9451), Vector2(901.9450, -291.7862),
			Vector2(899.8492, -290.0830), Vector2(907.0758, -279.5665), Vector2(898.7443, -273.9465), Vector2(781.9514, -437.6118)]},
	{"key": "solec_rows_1", "site": "bulwar_solec", "style": "seats", "sub": 10, "ha": -17.4, "hb": -20.45,
		"ride": true, "raise": true, "rows": 6, "coping": false, "a": Vector2(910.7166, -260.3107), "b": Vector2(915.1764, -263.3552),
		"ring": [Vector2(907.0758, -279.5665), Vector2(915.0515, -267.9751), Vector2(917.1488, -269.3899), Vector2(929.1564, -251.8215),
			Vector2(929.4950, -251.2659), Vector2(919.0413, -244.2144), Vector2(898.7443, -273.9465)]},
	{"key": "solec_rows_2", "site": "bulwar_solec", "style": "seats", "sub": 10, "ha": -17.4, "hb": -20.45,
		"ride": true, "raise": true, "rows": 6, "coping": false, "a": Vector2(932.6079, -226.8291), "b": Vector2(937.1772, -229.7115),
		"ring": [Vector2(929.4950, -251.2659), Vector2(941.4861, -231.6117), Vector2(952.4169, -213.6547), Vector2(942.5270, -206.9834),
			Vector2(919.0413, -244.2144)]},
	{"key": "solec_rows_3", "site": "bulwar_solec", "style": "seats", "sub": 10, "ha": -17.4, "hb": -20.45,
		"ride": true, "raise": true, "rows": 6, "coping": false, "a": Vector2(953.9153, -191.0840), "b": Vector2(958.6467, -193.7259),
		"ring": [Vector2(952.4169, -213.6547), Vector2(953.9785, -211.0894), Vector2(967.7128, -186.5801), Vector2(971.7698, -179.5464),
			Vector2(961.6560, -172.7242), Vector2(942.5270, -206.9834)]},
	# Area 13561, including the two returns on shore 266. Carry the flat river under the outer tug.
	{"key": "quay_water_solec", "site": "bulwar_solec", "style": "floor", "sub": 5, "hb": -23.13, "water": true,
		"a": Vector2(899.0050, -312.7210), "b": Vector2(899.0050, -312.7210),
		"ring": [Vector2(807.8404, -426.1261), Vector2(820.6670, -407.8799), Vector2(837.0407, -382.0148), Vector2(851.6735, -361.6095),
			Vector2(865.7305, -342.0221), Vector2(871.7538, -333.4682), Vector2(869.8720, -332.1988), Vector2(886.6769, -308.1443),
			Vector2(888.4178, -309.3186), Vector2(898.6330, -295.9451), Vector2(901.9450, -291.7862), Vector2(899.8492, -290.0830),
			Vector2(907.0758, -279.5665), Vector2(915.0515, -267.9751), Vector2(917.1488, -269.3899), Vector2(929.1564, -251.8215),
			Vector2(929.4950, -251.2659), Vector2(941.4861, -231.6117), Vector2(952.4169, -213.6547), Vector2(953.9785, -211.0894),
			Vector2(967.7128, -186.5801), Vector2(989.7476, -201.4436), Vector2(828.6980, -440.1956)]},
	{"key": "km_fountain", "site": "kino_muranow", "style": "floor", "sub": 10, "hb": 8.45,
		"a": Vector2(-1636.83, -1221.60), "b": Vector2(-1636.83, -1221.60),
		"ring": [Vector2(-1632.59, -1213.89), Vector2(-1630.74, -1215.25), Vector2(-1629.30, -1217.04), Vector2(-1628.38, -1219.14), Vector2(-1628.03, -1221.41), Vector2(-1628.28, -1223.69), Vector2(-1629.12, -1225.83), Vector2(-1630.47, -1227.68), Vector2(-1632.27, -1229.12), Vector2(-1634.37, -1230.04), Vector2(-1636.64, -1230.39), Vector2(-1638.92, -1230.14), Vector2(-1641.06, -1229.31), Vector2(-1642.91, -1227.95), Vector2(-1644.35, -1226.16), Vector2(-1645.27, -1224.06), Vector2(-1645.62, -1221.79), Vector2(-1645.37, -1219.50), Vector2(-1644.53, -1217.37), Vector2(-1643.18, -1215.51), Vector2(-1641.38, -1214.08), Vector2(-1639.28, -1213.15), Vector2(-1637.01, -1212.81), Vector2(-1634.73, -1213.06)]},
]
## Grid nodes held up to the street (the 10 m grid's pit at Złote Tarasy's plaza pulled the upper
## terrace, the stair's sides and the station forecourt down into a crater): [node, at least m].
## Inside a SUNKEN ring its floor still wins (sunk_floor is lower); round it the street stays level.
const GRID_HOLD := [
	[Vector2(-1406.1, 460.4), 14.6], [Vector2(-1396.1, 460.4), 14.6],
	[Vector2(-1416.1, 470.4), 14.6], [Vector2(-1406.1, 470.4), 14.6], [Vector2(-1396.1, 470.4), 14.6],
	[Vector2(-1386.1, 470.4), 14.6], [Vector2(-1376.1, 470.4), 14.6], [Vector2(-1366.1, 470.4), 14.7],
	[Vector2(-1426.1, 480.4), 14.6], [Vector2(-1416.1, 480.4), 14.6], [Vector2(-1406.1, 480.4), 14.6],
	[Vector2(-1396.1, 480.4), 14.6], [Vector2(-1386.1, 480.4), 14.8], [Vector2(-1376.1, 480.4), 15.2],
	[Vector2(-1366.1, 480.4), 15.6], [Vector2(-1416.1, 490.4), 15.0], [Vector2(-1406.1, 490.4), 15.5],
	[Vector2(-1396.1, 490.4), 15.8], [Vector2(-1386.1, 490.4), 15.9], [Vector2(-1416.1, 500.4), 15.5],
	# The obelisk's semicircle north of the Palace (F, 2026-11-17: "here should be the obelisk, not
	# some hole"): level paving on the real square, but the grid dips to 6.9-11.8 m there against
	# the square's 13.6-14.9 m round it. Held to the level of the nodes round the pit, rising
	# gently towards the Palace (tools/defilad_obelisk.py takes the mapped wall loop and ramp off).
	[Vector2(-1176.1, 10.4), 13.6], [Vector2(-1166.1, 10.4), 13.6], [Vector2(-1156.1, 10.4), 13.65],
	[Vector2(-1186.1, 20.4), 13.8], [Vector2(-1176.1, 20.4), 14.0], [Vector2(-1166.1, 20.4), 14.0],
	[Vector2(-1156.1, 20.4), 13.9], [Vector2(-1146.1, 20.4), 13.8], [Vector2(-1146.1, 30.4), 14.5],
	# Wybrzeże Gdańskie where main's map used to end (z -2045.6; the north-east area, PR #1319,
	# F 2026-12-05 "fix the step first"): the 10 m grid's river-bank nodes 5 m east of the
	# carriageway's edge (-17.7 and -16.7 m) pulled the drawn ground under the road's east half
	# up to 0.87 m below its profile (wybrzeze_gdanskie_m646_m2038 at -14.74, check_walk HOLE
	# -33 -102). Held at the road's level; the bank starts at the next nodes east, as it does
	# north and south of here.
	[Vector2(-636.1, -2039.6), -14.75], [Vector2(-636.1, -2049.6), -14.75],
	# Punkt widokowy (2026-12-11, SUNKEN `pw_*`): the plaza's nodes next to the flights' tops, which
	# pulled the upper terrace's edge down into a 2.8 m slope; each held at the mean of the terrace's
	# nodes beside it. Every point their cells reach below the tops lies in a `pw_*` ring (the rings cut
	# it back down); outside them the terrace rises at most 0.26 m (the north-west flight's end).
	[Vector2(243.9, -1009.6), -13.79], [Vector2(253.9, -1009.6), -13.98], [Vector2(263.9, -1009.6), -14.28],
	[Vector2(263.9, -999.6), -13.97], [Vector2(263.9, -989.6), -13.97], [Vector2(273.9, -989.6), -14.19],
	[Vector2(283.9, -989.6), -14.32], [Vector2(283.9, -979.6), -14.25], [Vector2(293.9, -979.6), -14.4],
	[Vector2(293.9, -969.6), -14.35],
	# Hold the nodes under the promenade's inland edge. bk_top cuts the river side back
	# down to the rows and the last held cell meets schodki_wisla_w at its own top.
	[Vector2(313.9, -979.6), -17.05], [Vector2(323.9, -969.6), -17.05], [Vector2(333.9, -959.6), -17.05],
	[Vector2(343.9, -949.6), -17.05], [Vector2(353.9, -939.6), -17.05], [Vector2(363.9, -929.6), -17.05],
	# The Patton quay steps (SUNKEN `pw_quay_steps`): two nodes just past the top edge (-17.42, -17.61)
	# sagged the kiosk promenade by up to 0.4 m towards the rows from u -95 to -70; held at the level of
	# the top-edge nodes beside them (-17.12..-17.15), the rings cut the rest down.
	[Vector2(223.9, -1059.6), -17.13], [Vector2(213.9, -1069.6), -17.15],
	# The car park and pavement by the WKD entrance at Varso (build 20 map row M1, F 2026-12-10: "the
	# car park hole", white slopes): GUGiK's grid holds the stair wells and the WKD's buried mouth as
	# pits 6-8 m deep under the 14.2-14.8 m pavement (-1566 670 at 7.9, -1586 680 at 6.2, -1596 680
	# at 9.8, -1576 680 at 12.6); each held at the mean of the nodes round it. The flights' own wells
	# are SUNKEN `mw_varso_*`, cut back down inside their rings.
	[Vector2(-1566.1, 670.4), 14.5], [Vector2(-1576.1, 680.4), 14.35], [Vector2(-1586.1, 680.4), 14.3],
	[Vector2(-1596.1, 680.4), 14.2],
	# The boulevard by the Syrenka (2026-12-23, SUNKEN `bs_*`): the nodes at and just past the river wall and the
	# steps' top, which sagged the plaza's edge by up to 3 m; the rings cut the rest back down.
	[Vector2(533.9, -759.6), -17.12],
	[Vector2(543.9, -759.6), -17.12], [Vector2(553.9, -759.6), -17.12], [Vector2(543.9, -749.6), -17.12], [Vector2(553.9, -749.6), -17.12],
	[Vector2(563.9, -749.6), -17.12], [Vector2(553.9, -739.6), -17.12], [Vector2(563.9, -739.6), -17.12], [Vector2(573.9, -739.6), -17.12],
	[Vector2(563.9, -729.6), -17.12], [Vector2(573.9, -729.6), -17.12], [Vector2(583.9, -729.6), -17.12], [Vector2(573.9, -719.6), -17.12],
	[Vector2(583.9, -719.6), -17.12], [Vector2(593.9, -719.6), -17.12], [Vector2(583.9, -709.6), -17.12], [Vector2(593.9, -709.6), -17.12],
	[Vector2(603.9, -709.6), -17.12], [Vector2(583.9, -699.6), -17.12], [Vector2(593.9, -699.6), -17.12], [Vector2(603.9, -699.6), -17.12],
	[Vector2(593.9, -689.6), -17.12], [Vector2(603.9, -689.6), -17.12], [Vector2(613.9, -689.6), -17.12], [Vector2(603.9, -679.6), -17.12],
	[Vector2(613.9, -679.6), -17.12], [Vector2(613.9, -669.6), -17.12], [Vector2(623.9, -669.6), -17.12], [Vector2(623.9, -659.6), -17.12],
	[Vector2(633.9, -659.6), -17.12], [Vector2(623.9, -649.6), -17.12], [Vector2(633.9, -649.6), -17.12], [Vector2(643.9, -649.6), -17.12],
	[Vector2(633.9, -639.6), -17.12], [Vector2(643.9, -639.6), -17.12], [Vector2(653.9, -639.6), -17.12], [Vector2(643.9, -629.6), -17.12],
	[Vector2(653.9, -629.6), -17.12], [Vector2(653.9, -619.6), -17.12], [Vector2(663.9, -619.6), -17.12], [Vector2(663.9, -609.6), -17.12],
	[Vector2(673.9, -609.6), -17.12], [Vector2(673.9, -599.6), -17.12], [Vector2(683.9, -599.6), -17.12], [Vector2(673.9, -589.6), -17.12],
	[Vector2(683.9, -589.6), -17.12], [Vector2(683.9, -579.6), -17.12], [Vector2(693.9, -579.6), -17.12], [Vector2(693.9, -569.6), -17.12],
	[Vector2(703.9, -569.6), -17.12], [Vector2(693.9, -559.6), -17.12], [Vector2(703.9, -559.6), -17.12], [Vector2(713.9, -559.6), -17.12],
	[Vector2(703.9, -549.6), -17.12], [Vector2(713.9, -549.6), -17.12], [Vector2(713.9, -539.6), -17.12], [Vector2(723.9, -539.6), -17.12],
	[Vector2(723.9, -529.6), -17.12], [Vector2(733.9, -529.6), -17.12], [Vector2(723.9, -519.6), -17.12], [Vector2(733.9, -519.6), -17.12],
	[Vector2(733.9, -509.6), -17.12], [Vector2(743.9, -509.6), -17.12], [Vector2(743.9, -499.6), -17.12], [Vector2(753.9, -499.6), -17.12],
	[Vector2(743.9, -489.6), -17.12], [Vector2(753.9, -489.6), -17.12], [Vector2(763.9, -489.6), -17.12], [Vector2(753.9, -479.6), -17.12],
	[Vector2(763.9, -479.6), -17.12], [Vector2(763.9, -469.6), -17.12], [Vector2(773.9, -469.6), -17.12], [Vector2(773.9, -459.6), -17.12],
	[Vector2(783.9, -459.6), -17.12], [Vector2(773.9, -449.6), -17.12], [Vector2(783.9, -449.6), -17.12], [Vector2(783.9, -439.6), -17.12],
]


## Lifts the GRID_HOLD nodes (the nearest grid node to each) to their level, never lowering one.
func _hold_grid() -> void:
	var step := float(_terrain["step"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	for e: Array in GRID_HOLD:
		var at: Vector2 = e[0]
		var i := roundi((at.x - float(_terrain["x0"])) / step)
		var j := roundi((at.y - float(_terrain["z0"])) / step)
		if i < 0 or j < 0 or i >= nx or j >= nz:
			continue
		_t_h[j * nx + i] = maxf(_t_h[j * nx + i], float(e[1]))
	# Boxes held at a level (GRID_HOLD_BOXES): every node in them, never lowered.
	var x0 := float(_terrain["x0"])
	var z0 := float(_terrain["z0"])
	for e: Array in GRID_HOLD_BOXES:
		var r: Rect2 = e[0]
		for j in range(maxi(0, ceili((r.position.y - z0) / step)), mini(nz, floori((r.end.y - z0) / step) + 1)):
			for i in range(maxi(0, ceili((r.position.x - x0) / step)), mini(nx, floori((r.end.x - x0) / step) + 1)):
				_t_h[j * nx + i] = maxf(_t_h[j * nx + i], float(e[1]))
	for e: Array in GRID_HOLD_RINGS:
		var ring := PackedVector2Array(e[0])
		var r := Rect2(ring[0], Vector2.ZERO)
		for q in ring:
			r = r.expand(q)
		for j in range(maxi(0, ceili((r.position.y - z0) / step)), mini(nz, floori((r.end.y - z0) / step) + 1)):
			for i in range(maxi(0, ceili((r.position.x - x0) / step)), mini(nx, floori((r.end.x - x0) / step) + 1)):
				if Geometry2D.is_point_in_polygon(Vector2(x0 + i * step, z0 + j * step), ring):
					_t_h[j * nx + i] = clampf(_t_h[j * nx + i], float(e[1]), float(e[2]))


## [box, level]: grid nodes held at the street's level. The WKD's slot by Varso (rail_cut.gd
## WKD_BOX) is 7.5 m wide, under the 10 m grid's spacing, so GUGiK's grid holds it as a soft
## 1-7 m dip that sank the street, the parking strip and the car park beside it by up to 2 m
## (F, 2026-12-03: "a kind of road going down"). The street there stands at 14.0-14.5 m; the slot
## itself is carved by the cutting (rail_cut.gd FLOORS, WALLED), not the grid (check_rail_cut).
const GRID_HOLD_BOXES: Array = [[RailCut.WKD_BOX, 14.0]]
## Turned plots held between two levels, [ring, at least m, at most m]. Towarowa 22 (2026-12-24): GUGiK flew
## over the building pits and earth heaps, 2 m under and 1 m over the streets round them (12.2-13.3 m); the
## finished quarter is level paving. The second ring is the strip along Towarowa, whose carriageway lies
## at 12.2-12.5 m (held at 12.6 m it bulged under the traffic, check_walk SAG); the third is the pit's edge
## by Prosta, where the street is lower too. Nodes a street stands on must keep the street's own level.
const GRID_HOLD_RINGS: Array = [
	# Stone boulevard street lip (the lower paths are cut back down inside their own rings).
	[[Vector2(-299.32, -1532.56), Vector2(-257.00, -1485.85), Vector2(-249.08, -1493.49), Vector2(-236.58, -1480.54), Vector2(-218.09, -1445.57), Vector2(-170.21, -1393.11), Vector2(-61.88, -1278.07),
			Vector2(-66.20, -1273.90), Vector2(-123.50, -1333.95), Vector2(-124.79, -1341.05), Vector2(-155.00, -1373.04), Vector2(-162.04, -1374.58), Vector2(-175.24, -1388.25), Vector2(-257.96, -1471.02), Vector2(-305.08, -1527.00)], -14.3, -14.22],
	# Keep the grass verge beside Solec's upper walk where the ten-metre grid blurs the bank.
	[[Vector2(788.5005, -442.0294), Vector2(905.2934, -278.3642), Vector2(925.5904, -248.6320), Vector2(949.0761, -211.4011),
		Vector2(968.2051, -177.1419), Vector2(957.5939, -169.9841), Vector2(938.4649, -204.2434), Vector2(914.9792, -241.4743),
		Vector2(894.6822, -271.2064), Vector2(777.8893, -434.8717)], -17.4, -17.35],
	[[Vector2(-2608.3, 469.3), Vector2(-2337.4, 377.7), Vector2(-2262.5, 599.4), Vector2(-2533.4, 691.0)], 12.6, 13.4],
	[[Vector2(-2621.6, 473.7), Vector2(-2608.3, 469.3), Vector2(-2533.4, 691.0), Vector2(-2546.7, 695.4)], 12.25, 13.4],
	[[Vector2(-2585.6, 445.8), Vector2(-2527.8, 426.2), Vector2(-2523.0, 440.5), Vector2(-2580.8, 460.0)], 12.2, 13.4],
]


## How far past a ring's grown outline the drawn ground's cells go fine (a sub-cell touching it).
const SINK_MARGIN := 0.5
## A wall line's segment with both ends this close to a sunken ring's edge is the site's.
const SINK_WALL_REACH := 0.6
## The rings as built: {"key", "ring", "grown", "box", "a", "b", "ha", "hb", "sub", "site", "style", "walk", "coping"
## (a seat band's coping and lamps on its top edge, `_schodki_top`; false for a band whose top is another's walkway),
## "raise", "water" (a river floor at a quay wall's foot, `in_quay_water`), "ride" (seating rows a car rides over, `sunk_ride`)}.
@export_storage var _sunk: Array[Dictionary] = []
@export_storage var _sunk_box := Rect2()
## The raised rings' (`raise`) boxes merged: `sunk_raised` asks nothing outside it (every ground fill's
## triangle asks it three times).
@export_storage var _raise_box := Rect2()


func _load_sunken() -> void:
	_sunk.clear()
	_index_sunk()
	_sunk_box = Rect2()
	_raise_box = Rect2()
	if _t_h.is_empty():
		return
	for e: Dictionary in SUNKEN:
		var at: Vector2 = e.get("at", e["a"])
		var sk := sunk_entry(e, _grid_height(at.x, at.y), float(_terrain["step"]))
		_sunk.append(sk)
		_sunk_box = sk["box"] if not _sunk_box.has_area() else _sunk_box.merge(sk["box"])
		if sk["raise"]:
			_raise_box = sk["box"] if not _raise_box.has_area() else _raise_box.merge(sk["box"])
	_index_sunk()


## SUNKEN's plan entry `key` (ring, a, b, drop; no heights), or {}: for crowds.gd's seat plans.
static func sunk_spec(key: String) -> Dictionary:
	for e: Dictionary in SUNKEN:
		if str(e["key"]) == key:
			return e
	return {}


## One SUNKEN entry as built, its stair's top at height `ha` less its `top` (a flat floor: `hb`, or
## the top less its `drop`); `step` the terrain grid's cell. The landmark checks' stub maps build theirs with this.
static func sunk_entry(e: Dictionary, ha: float, step: float) -> Dictionary:
	var ring := PackedVector2Array(e["ring"])
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	var sub := int(e["sub"])
	var grown_list := Geometry2D.offset_polygon(ring, step / sub * 1.42, Geometry2D.JOIN_MITER)
	var grown: PackedVector2Array = grown_list[0] if not grown_list.is_empty() else ring
	var box := Rect2(grown[0], Vector2.ZERO)
	for q in grown:
		box = box.expand(q)
	ha -= float(e.get("top", 0.0))
	# `ha`: a stair whose top is another ring's floor (Punkt widokowy's landing), not the grid's.
	if e.has("ha"):
		ha = float(e["ha"])
	var hb := float(e["hb"])
	if is_nan(hb):
		hb = ha - float(e["drop"])
	# A ramp between mapped walls (style "ramp"): the ring grown past those walls' thickness, so the
	# wall lines inside it are the site's (`_walls_in_ramp`).
	var wide := PackedVector2Array()
	if str(e.get("style", "")) == "ramp":
		var wl := Geometry2D.offset_polygon(ring, 1.4, Geometry2D.JOIN_MITER)
		wide = wl[0] if not wl.is_empty() else ring
	return {"key": e["key"], "ring": ring, "grown": grown, "wide": wide, "box": box, "a": e["a"], "b": e["b"], "ha": ha, "hb": hb, "sub": sub,
			"site": e.get("site", "sunken"), "style": e.get("style", "rail"), "walk": PackedVector2Array(e.get("walk", [])),
			"rows": int(e.get("rows", 0)), "rim": float(e.get("rim", -INF)), "tile": e.get("tile", Color(0, 0, 0, 0)),
			"floor": e.get("floor", Color(0, 0, 0, 0)), "rise": float(e.get("rise", -1.0)),
			"bare": bool(e.get("bare", false)), "roof": e.get("roof", Color(0, 0, 0, 0)),
			"cut": bool(e.get("cut", false)), "coping": bool(e.get("coping", true)), "raise": bool(e.get("raise", false)), "water": bool(e.get("water", false)), "ride": bool(e.get("ride", false))}


## The sunken places by SUNK_CELL m cell, for `sunk_floor`: every ground height inside their common
## box (most of the centre) walked all of them, a second of the launch (2026-12-22). Made on the main
## thread wherever `_sunk` is filled (`_load_sunken`, `hydrate_heights`, plac.gd `install_dig_cut`), all
## before the streamer's thread starts, so the threads only read it: two of them giving a Dictionary to
## one variable at once can crash. `sunk_floor` makes it again only for a check that drops places.
const SUNK_CELL := 32.0
var _sunk_cells := {}
var _sunk_cells_of := -1


## Whoever changes `_sunk` calls this, before any other thread reads heights.
func _index_sunk() -> void:
	var cells := {}
	for sk: Dictionary in _sunk:
		if not sk.has("box"):
			continue  # a check's bare ring (check_barrier_rules.gd): no floor to give
		var box: Rect2 = sk["box"]
		for i in range(floori(box.position.x / SUNK_CELL), floori(box.end.x / SUNK_CELL) + 1):
			for j in range(floori(box.position.y / SUNK_CELL), floori(box.end.y / SUNK_CELL) + 1):
				var cell := Vector2i(i, j)
				if not cells.has(cell):
					cells[cell] = []
				(cells[cell] as Array).append(sk)
	_sunk_cells = cells
	_sunk_cells_of = _sunk.size()


## A sunken ring's floor at a point (its ring, or `grown` its ring grown for the drawn ground),
## the lowest of those holding it; INF where none does.
func sunk_floor(x: float, z: float, grown := false) -> float:
	var p := Vector2(x, z)
	var best := INF
	if _sunk_cells_of != _sunk.size():
		_index_sunk()
	for sk: Dictionary in _sunk_cells.get(Vector2i(floori(x / SUNK_CELL), floori(z / SUNK_CELL)), []):
		if not (sk["box"] as Rect2).has_point(p):
			continue
		if not Geometry2D.is_point_in_polygon(p, sk["grown"] if grown else sk["ring"]):
			continue
		best = minf(best, sunk_level(sk, p) if grown or not sk["ride"] else sunk_ride(sk, p))
	return best


## True when plan point (x, z) lies in a raised SUNKEN ring (`raise`, `grown` its grown outline): a floor
## that wins over the grid where it is higher too (the Bella Wiślana quay's top over the grid's slope).
func sunk_raised(x: float, z: float, grown := false) -> bool:
	var p := Vector2(x, z)
	if not _raise_box.has_point(p):
		return false
	for sk: Dictionary in _sunk:
		if sk.get("raise", false) and (sk["box"] as Rect2).has_point(p) \
				and Geometry2D.is_point_in_polygon(p, sk["grown"] if grown else sk["ring"]):
			return true
	return false


## True when plan point (x, z) lies in a river floor ring (SUNKEN `water`: the river's level at a quay
## wall's foot, `quay_water_*`): open water, nothing stands on it.
func in_quay_water(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if _sunk.is_empty() or not _sunk_box.has_point(p):
		return false
	for sk: Dictionary in _sunk:
		if sk.get("water", false) and (sk["box"] as Rect2).has_point(p) \
				and Geometry2D.is_point_in_polygon(p, sk["ring"]):
			return true
	return false


## True when plan point (x, z) lies in a SUNKEN ring's grown outline (its drawn floor).
func _in_sunk_grown(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if _sunk.is_empty() or not _sunk_box.has_point(p):
		return false
	for sk: Dictionary in _sunk:
		if (sk["box"] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, sk["grown"]):
			return true
	return false


## True when plan point p lies in a "bare" SUNKEN ring's grown outline: a paved cut whose floor
## carries no lawn (the Arka's approach, F's photos 2026-11-21). Green fills skip it.
func _in_bare(p: Vector2) -> bool:
	if _sunk.is_empty() or not _sunk_box.has_point(p):
		return false
	for sk: Dictionary in _sunk:
		if sk.get("bare", false) and (sk["box"] as Rect2).has_point(p) \
				and Geometry2D.is_point_in_polygon(p, sk["grown"]):
			return true
	return false


## The floor of sunken ring `sk` at plan point p (from its stair's top to its foot, flat past them).
static func sunk_level(sk: Dictionary, p: Vector2) -> float:
	var a: Vector2 = sk["a"]
	var ab: Vector2 = (sk["b"] as Vector2) - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return float(sk["hb"])
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return lerpf(float(sk["ha"]), float(sk["hb"]), t)


## Seating rows a car rides over (`ride`): half a tread behind `sunk_level`'s slope, so the wheels cut through
## the middle of each row's drawn edge, not its foot (check_colliders.gd kind T: 0.5 m rows stood over the
## bumper). The drawn ground keeps `sunk_level`, under the treads.
static func sunk_ride(sk: Dictionary, p: Vector2) -> float:
	var a: Vector2 = sk["a"]
	var ab: Vector2 = (sk["b"] as Vector2) - a
	var t := (p - a).dot(ab) / ab.length_squared() - 0.5 / float(sk["rows"])
	return lerpf(float(sk["ha"]), float(sk["hb"]), clampf(t, 0.0, 1.0))


## The railway cutting west of Centralna (rail_cut.gd), from every rail of the map (the index's in
## streamed mode), the tunnel's stretch cut away as trains.gd does.
var _cut = RailCut.new()


## Platforms OSM maps only as footways between two tracks (rail_yard.gd).
var _yard = RailYard.new()


## A constant footway lift over the ground, for a platform ring or the library roof garden.
func footway_lift(line: PackedVector2Array) -> float:
	if line.size() < 2:
		return 0.0
	if line[0].distance_to(line[-1]) < 1.0 and _yard.lifts.has(RailYard.key(line)):
		return RailYard.HEIGHT
	# F (2026-11-13): people on the University Library's roof garden (landmarks.gd garden_lift)
	if not _buw_looked:
		_library_lookup()
	return Landmarks.garden_lift(line, _library_ring) if _library_ring.size() >= 3 else 0.0


## Open footways inferred as platforms may continue beyond the retained slab.
func is_island_footway(line: PackedVector2Array) -> bool:
	return line.size() >= 2 and line[0].distance_to(line[-1]) >= 1.0 and _yard.lifts.has(RailYard.key(line))


## The lift at a walker's position on an inferred platform footway.
func island_footway_lift(p: Vector2) -> float:
	return _yard.island_lift(p)


## The University Library's outline for footway_lift (`_freeze_heights`; a stub map that never ran
## it looks it up on the first ask).
func _library_lookup() -> void:
	for l: Dictionary in data.get("landmarks", []):
		if l.get("name", "") == "Biblioteka Uniwersytecka":
			_library_ring = _pts(l["p"])
	_buw_looked = true


## The University Library's outline for footway_lift, looked up once.
@export_storage var _library_ring := PackedVector2Array()
@export_storage var _buw_looked := false


## The cut's and the yard's state (RailCut / RailYard `state`), saved with the prebuilt index so the
## phone's city has the cutting's and the platforms' heights without sampling the grid again
## (`hydrate_heights`; making them takes ~0.6 s in the cloud).
@export_storage var _rail_state := {}


## OSM's retaining walls for the cutting (rail_cut.gd `setup`): walls, and the concrete parapets that
## stand on one (build 20 M2: Ochota's precast wall and parapet along Aleje Jerozolimskie).
## The index carries them as "cut_walls" (tools/bake_sectors.py): its builder has no lines.
func _cut_walls() -> Array:
	var out: Array = []
	for l: Dictionary in data.get("cut_walls", data.get("lines", [])):
		var k := str(l.get("k", ""))
		if k == "wall" or (k == "fence" and str(l.get("ty", "")).begins_with("parapet")):
			out.append(_pts(l["p"]))
	return out


func _load_cut() -> void:
	_cut = RailCut.new()
	_yard = RailYard.new()
	_yard.setup(data.get("paths", []), Trains.trim_rails(data.get("rails", [])), data.get("platforms", []))
	_rail_state = {"cut": _cut.state(), "yard": _yard.state()}
	if _t_h.is_empty():
		return
	var t0 := Time.get_ticks_msec()
	_yard.set_bases(_grid_height)
	_cut.setup(Trains.trim_rails(data.get("rails", [])), _grid_height, _cut_walls())
	var samples := 0
	for t: Dictionary in _cut.tracks:
		for c in (t["cut"] as PackedByteArray):
			samples += c
	var runs := _cut.edges()
	var walled := 0
	var banked := 0
	for r: Dictionary in runs:
		for w in (r["wall"] as PackedByteArray):
			walled += w
			banked += 1 - w
	_rail_state = {"cut": _cut.state(), "yard": _yard.state()}
	print("rail yard: %d footways are island platforms, %d footway rings platform outlines" % [_yard.platforms.size(), _yard.rings.size()])
	print("rail cut: %d tracks, %d samples in the cutting (%.1f km), %d edge runs (%d bank, %d wall samples), %d ms" % [
			_cut.tracks.size(), samples, samples * RailCut.STEP / 1000.0, runs.size(), banked, walled, Time.get_ticks_msec() - t0])


## Whether plan point (x, z) lies in a SUNKEN ring (static: no map needed; the prebuilt path's
## street props ask before the city is loaded).
static func in_sunken(x: float, z: float) -> bool:
	for e: Dictionary in SUNKEN:
		if Geometry2D.is_point_in_polygon(Vector2(x, z), PackedVector2Array(e["ring"])):
			return true
	return false


## Whether (x, z) lies in a SUNKEN ring or within `reach` m of one (a metro entrance point on a
## well's rim: storefronts.gd draws no stair prop of its own there, F 2026-12-01).
static func near_sunken(x: float, z: float, reach: float) -> bool:
	var p := Vector2(x, z)
	for e: Dictionary in SUNKEN:
		var ring := PackedVector2Array(e["ring"])
		if Geometry2D.is_point_in_polygon(p, ring):
			return true
		for i in ring.size():
			var q := Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])
			if q.distance_to(p) < reach:
				return true
	return false


## Whether plan point p lies in a SUNKEN ring of style "ramp" (static: the plan rings only).
static func _in_ramp_ring(p: Vector2) -> bool:
	for e: Dictionary in SUNKEN:
		if str(e.get("style", "")) == "ramp" and Geometry2D.is_point_in_polygon(p, PackedVector2Array(e["ring"])):
			return true
	return false


## Whether every point of a wall line lies inside a ramp ring grown by the walls' thickness (the
## mapped walls along the car park ramp: its site draws the pink walls instead).
func _walls_in_ramp(pts: PackedVector2Array) -> bool:
	for sk: Dictionary in _sunk:
		var wide: PackedVector2Array = sk["wide"]
		if wide.is_empty():
			continue
		var all_in := true
		for q in pts:
			if not Geometry2D.is_point_in_polygon(q, wide):
				all_in = false
				break
		if all_in:
			return true
	return false


## Whether wall segment a-b lies on a sunken ring's edge (the site walls it).
func _on_sunk_edge(a: Vector2, b: Vector2) -> bool:
	if not _sunk_box.grow(1.0).has_point(a):
		return false
	for sk: Dictionary in _sunk:
		var ring: PackedVector2Array = sk["ring"]
		var near_a := false
		var near_b := false
		for i in ring.size():
			var p := ring[i]
			var q := ring[(i + 1) % ring.size()]
			near_a = near_a or Geometry2D.get_closest_point_to_segment(a, p, q).distance_to(a) < SINK_WALL_REACH
			near_b = near_b or Geometry2D.get_closest_point_to_segment(b, p, q).distance_to(b) < SINK_WALL_REACH
		if near_a and near_b:
			return true
	return false


## Loop 3a (R1): the approaches' pieces and their cell index (`terrain_height` reads them).
func _load_fills() -> void:
	_fills.clear()
	_fill_cells.clear()
	_street_plates.clear()
	_plate_boxes.clear()
	for piece in data.get("fills", []):
		var pts := _pts(piece["p"])
		if piece.has("plate"):
			var ring := _pts(piece["plate"])
			var axis := pts[1] - pts[0]
			var blend: Array = piece["blend"]
			_street_plates.append({"ring": ring, "box": _poly_box(ring).grow(0.002),
					"start": pts[0], "dir": axis.normalized(), "length": axis.length(),
					"level": float(piece["h"][0]), "blend": Vector2(blend[0], blend[1])})
			_plate_boxes.append(_street_plates[-1]["box"])
			continue
		var i := _fills.size()
		_fills.append({"pts": pts, "h": PackedFloat32Array(piece["h"]), "l": float(piece["l"]), "r": float(piece["r"]),
				"s": int(piece.get("s", 0)) == 1})
		var reach := maxf(float(piece["l"]), float(piece["r"])) + 0.5
		for k in pts.size() - 1:
			var lo := pts[k].min(pts[k + 1]) - Vector2.ONE * reach
			var hi := pts[k].max(pts[k + 1]) + Vector2.ONE * reach
			for cz in range(floori(lo.y / FILL_CELL), floori(hi.y / FILL_CELL) + 1):
				for cx in range(floori(lo.x / FILL_CELL), floori(hi.x / FILL_CELL) + 1):
					var key := (cx + 1024) * 4096 + cz + 1024
					var list: PackedInt32Array = _fill_cells.get(key, PackedInt32Array())
					list.append((i << 12) | k)
					_fill_cells[key] = list


## Loop 3b (R6): retaining walls where an approach (a fill) stands above the ground beside it
## (tools/bake_structures.py `walls`): a stone face (roads; concrete under tracks) from the
## ground outside to the fill's top, a light coping, and on roads where the drop is a metre or
## more a parapet with its inner face; solid where the bake says so (not where a way joins the
## approach). Into the walls' tile meshes, like the slabs. The same runs line the tunnels
## (kind "tunnel": dark, from the floor up, solid only inside) and their open ramps (kind
## "concrete", facing the road in its trench). Loop 3a drew plain faces
## (`_build_fill_sides`, still used for a map baked without `walls`).
const WALL_STONE := Color("#a69d8f")
const WALL_CONCRETE := Color("#a59f95")
const WALL_COPING := Color("#c9c4b8")
const WALL_TUNNEL := Color("#6e6a63")
const WALL_PARAPET := 0.9
## W7 of the walls look (walls doc 4.2, 6.5: the retaining walls' looks are the heavy kit's last
## item): under a look other than classic (solidity.gd barrier_look) the coping has a lip, its
## outer edge WALL_LIP m proud of the face and WALL_LIP_H m deep, so a retaining wall reads capped
## from the road below. Classic draws the walls as ever.
const WALL_LIP := 0.06
const WALL_LIP_H := 0.15


func _build_walls(st) -> void:
	if not data.has("walls"):
		_build_fill_sides(st)
		return
	_uv2 = Vector2(0.5, -1.0)
	var lip := Solidity.barrier_look() != &"classic"
	# PT-40: the Poniatowski towers' zones (the sectors' files leave them in the index).
	var towers: Array = data.get("towers", index_data.get("towers", []))
	for w: Dictionary in data["walls"]:
		var pts := _pts(w["p"])
		# Stone boulevard replaces the retaining faces under the road parapets and the bridge walk.
		if str(w.get("rp", "")) in ["wislostrada_bednarska_w", "wislostrada_bednarska_n"] or pts[0].distance_to(Vector2(-320.67, -1599.29)) < 0.1:
			continue
		if _on_markiewicz(pts):
			continue  # Wiadukt Markiewicza's faces and passages (landmarks/karowa.gd) and their colliders
		if Landmarks.mk_approach(pts):
			continue  # F (2026-11-21): no retaining walls at the mouths of Wiadukt Markiewicza's passages
		var tops: Array = w["t"]
		var lows: Array = w["b"]
		var flags: Array = w["f"]
		var tunnel: bool = w["k"] == "tunnel"
		var face := WALL_STONE if w["k"] == "stone" else (WALL_TUNNEL if tunnel else WALL_CONCRETE)
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var dir := (b - a) / length
			var out := Vector2(-dir.y, dir.x)
			var n := Vector3(out.x, 0.0, out.y)
			var flag := int(flags[i])
			var ta := float(tops[i]) - (0.2 if tunnel else 0.0)
			var tb := float(tops[i + 1]) - (0.2 if tunnel else 0.0)
			var lift := WALL_PARAPET if flag & 2 else 0.0
			# Blocks: every other stretch a shade lighter, so a long wall reads as masonry.
			var col := face.lightened(0.04) if i % 2 == 0 else face.darkened(0.03)
			_quad(st, Vector3(a.x, float(lows[i]) - 0.3, a.y), Vector3(b.x, float(lows[i + 1]) - 0.3, b.y),
					Vector3(b.x, tb + lift, b.y), Vector3(a.x, ta + lift, a.y), n, col)
			# The coping (and the parapet's top), WALL_OUT wide back to the fill's corridor.
			var ai := a - out * 0.3
			var bi := b - out * 0.3
			if not tunnel:
				_quad(st, Vector3(a.x, ta + lift, a.y), Vector3(b.x, tb + lift, b.y), Vector3(bi.x, tb + lift, bi.y),
						Vector3(ai.x, ta + lift, ai.y), Vector3.UP, WALL_COPING)
				if lip:
					var ao := a + out * WALL_LIP
					var bo := b + out * WALL_LIP
					_quad(st, Vector3(ao.x, ta + lift - WALL_LIP_H, ao.y), Vector3(bo.x, tb + lift - WALL_LIP_H, bo.y),
							Vector3(bo.x, tb + lift, bo.y), Vector3(ao.x, ta + lift, ao.y), n, WALL_COPING.darkened(0.08))
					_quad(st, Vector3(a.x, ta + lift, a.y), Vector3(b.x, tb + lift, b.y), Vector3(bo.x, tb + lift, bo.y),
							Vector3(ao.x, ta + lift, ao.y), Vector3.UP, WALL_COPING)
			if lift > 0.0:
				_quad(st, Vector3(ai.x, ta - 0.05, ai.y), Vector3(bi.x, tb - 0.05, bi.y), Vector3(bi.x, tb + lift, bi.y),
						Vector3(ai.x, ta + lift, ai.y), -n, face.lightened(0.08))
			if flag & 4:
				# Inside a tunnel: solid from its floor to over a bus, not up to the street above.
				var fa := float(lows[i])
				var fb := float(lows[i + 1])
				_solid(&"tunnel", [Vector3(a.x, fa - 1.0, a.y), Vector3(b.x, fb - 1.0, b.y), Vector3(b.x, fb + 4.5, b.y),
						Vector3(a.x, fa - 1.0, a.y), Vector3(b.x, fb + 4.5, b.y), Vector3(a.x, fa + 4.5, a.y)], R2_SAME)
			elif flag & 1:
				var y0a := float(lows[i]) - 1.0
				var y0b := float(lows[i + 1]) - 1.0
				_solid(&"struct_wall", [Vector3(a.x, y0a, a.y), Vector3(b.x, y0b, b.y), Vector3(b.x, tb + 1.6, b.y),
						Vector3(a.x, y0a, a.y), Vector3(b.x, tb + 1.6, b.y), Vector3(a.x, ta + 1.6, a.y)], R2_SAME)
				# PT-40: a solid run's open end by a Poniatowski tower gets a lead-in.
				if i == 0 or not int(flags[i - 1]) & 1:
					_wall_taper(a, -dir, out, y0a, ta + 1.6, towers)
				if i == pts.size() - 2 or not int(flags[i + 1]) & 1:
					_wall_taper(b, dir, out, y0b, tb + 1.6, towers)
	_uv2 = Vector2.ZERO


## PT-40 (Autopilot, 2026-11-07): on each abutment of Most Poniatowskiego the approach's
## retaining wall runs along the walk between the kerb and the tower group (landmarks.gd
## `_pt_group`), 0.5-1.2 m out from the tower's collider, and its solid run ends square a metre
## past the kerb. A car on the kerb lane with its wheels over the kerb (the autopilot cut onto
## the walk at 58-60 km/h) met that end head on and stopped dead. Inside a tower's zone each
## open end of a solid run gets a collider-only lead-in: from the end, WALL_TAPER_LEN on past it
## and WALL_TAPER_IN over to the wall's outer (tower) side, behind the tower's own collider, so a
## car meeting it glances back onto the road instead.
const WALL_TAPER_LEN := 8.0
const WALL_TAPER_IN := 1.2
## ...and from this far under its top (the wall's top + 1.6 m) up: 1 m under the walk.
const WALL_TAPER_DEEP := 2.6
## How many lead-ins the build added (check_stuck_spots prints it).
var wall_tapers := 0


## The lead-in at wall end `e`, `on` the way past the end, `out` the wall's outer side.
func _wall_taper(e: Vector2, on: Vector2, out: Vector2, y0: float, top: float, towers: Array) -> void:
	var inside := false
	for t: Dictionary in towers:
		inside = inside or Geometry2D.is_point_in_polygon(e, _pts(t["zone"]))
	if not inside:
		return
	var f := e + on * WALL_TAPER_LEN + out * WALL_TAPER_IN
	# Only round the approach's own level: past a river end the lead-in hangs over the boulevard
	# road that runs under the deck (check_drive: Wybrzeże's lane at 939, -152).
	y0 = maxf(y0, top - WALL_TAPER_DEEP)
	_solid(&"struct_wall", [Vector3(e.x, y0, e.y), Vector3(f.x, y0, f.y), Vector3(f.x, top, f.y),
			Vector3(e.x, y0, e.y), Vector3(f.x, top, f.y), Vector3(e.x, top, e.y)], R2_TAPER)
	wall_tapers += 1


## Loop 3b: a frame at each tunnel portal (`tunnels.frames`, tools/bake_structures.py): a
## concrete headwall over the mouth up to the ground above it, two posts and a dark mouth a
## little inside (the tunnel's road and walls show in it); the headwall and posts are solid.
const PORTAL_CONCRETE := Color("#b3ada3")
const PORTAL_DARK := Color("#1f1d22")
const PORTAL_MOUTH := 4.8


func _build_portals(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	var lids := _portal_lid_list()
	for f: Dictionary in data.get("tunnels", {}).get("frames", []):
		var c := Vector2(float(f["c"][0]), float(f["c"][1]))
		if Landmarks.mk_covers(c, 1.0):
			continue  # the arches of Wiadukt Markiewicza (landmarks/karowa.gd) are its mouths
		var d := Vector2(float(f["d"][0]), float(f["d"][1]))
		var side := Vector2(-d.y, d.x)
		var w := float(f["w"])
		var y := float(f["y"])
		var top := maxf(float(f["top"]), y + PORTAL_MOUTH + 0.8) + 0.6
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var head := c + d * 0.5
		# The headwall over the mouth, the posts either side, the mouth's dark back.
		_box_oriented(st, Vector3(head.x, (y + PORTAL_MOUTH + top) * 0.5, head.y), basis,
				Vector3(w + 2.4, top - y - PORTAL_MOUTH, 1.0), PORTAL_CONCRETE)
		for sgn in [-1.0, 1.0]:
			var p: Vector2 = head + side * sgn * (w * 0.5 + 0.6)
			_box_oriented(st, Vector3(p.x, (y - 0.5 + y + PORTAL_MOUTH) * 0.5, p.y), basis,
					Vector3(1.2, PORTAL_MOUTH + 0.5, 1.0), PORTAL_CONCRETE.darkened(0.06))
		var back := c + d * 3.0
		var l0 := back - side * w * 0.5
		var r0 := back + side * w * 0.5
		_quad(st, Vector3(l0.x, y - 0.2, l0.y), Vector3(r0.x, y - 0.2, r0.y), Vector3(r0.x, y + PORTAL_MOUTH, r0.y),
				Vector3(l0.x, y + PORTAL_MOUTH, l0.y), Vector3(-d.x, 0.0, -d.y), PORTAL_DARK)
		# The headwall's front face is solid (the street above can't drive off into the ramp).
		var a := head - d * 0.5 - side * (w * 0.5 + 1.2)
		var b := head - d * 0.5 + side * (w * 0.5 + 1.2)
		_solid(&"portal", [Vector3(a.x, y + PORTAL_MOUTH, a.y), Vector3(b.x, y + PORTAL_MOUTH, b.y), Vector3(b.x, top + 1.6, b.y),
				Vector3(a.x, y + PORTAL_MOUTH, a.y), Vector3(b.x, top + 1.6, b.y), Vector3(a.x, top + 1.6, a.y)])
		for lid: Array in lids:
			if (lid[6] as Vector2).distance_to(c) < 0.01:
				_portal_wings(st, lid, c, d, side, w, y, top, basis)
				_lid_walls(st, lid)
	_wislostrada_portal(st)
	_uv2 = Vector2.ZERO


## TD-31 PR 4: a lid (a level now) runs on past the headwall's ends over the cut's banks (the apron's
## taper, 1.8 m a side at the W-Z): a wing wall each side, from the mouth's top up past the lid, solid, so
## a car on the square stops at it instead of dropping 5-11 m into the cut beside the headwall.
func _portal_wings(st, lid: Array, c: Vector2, d: Vector2, side: Vector2, w: float, y: float, top: float, basis: Basis) -> void:
	var o: Vector2 = lid[0]
	var u: Vector2 = lid[1]
	var n := Vector2(-u.y, u.x)
	var inner := float(lid[2])
	var lat0 := (c - o).dot(n)
	for sgn: float in [-1.0, 1.0]:
		var reach := float(lid[3]) if (side * sgn).dot(n) > 0.0 else float(lid[4])
		var from := w * 0.5 + 1.2
		var to := reach + absf(lat0) + 0.3
		if to <= from + 0.05:
			continue
		var high := top
		var k := 0.0
		while k <= 1.0:
			var lat := lat0 + (side * sgn).dot(n) * lerpf(from, to, k)
			high = maxf(high, _lid_point(o, u, n, inner, lat, float(lid[3]), float(lid[4]), float(lid[5]), float(lid[7])).y)
			k += 0.25
		high += 1.0
		# Like the headwall, from the mouth's top up: the lanes run on under it beside the mouth.
		var low := y + PORTAL_MOUTH
		var mid := c + d * 0.5 + side * sgn * (from + to) * 0.5
		_box_oriented(st, Vector3(mid.x, (low + high) * 0.5, mid.y), basis, Vector3(to - from, high - low, 1.0), PORTAL_CONCRETE)
		var a := c + side * sgn * from
		var b := c + side * sgn * to
		_solid(&"portal", [Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, high + 0.6, b.y),
				Vector3(a.x, low, a.y), Vector3(b.x, high + 0.6, b.y), Vector3(a.x, high + 0.6, a.y)])


## TD-31 PR 4: a parapet on every metre of a lid's back and sides that stands over LID_LEDGE above the
## ground past it (the cut road beside the Trasa Łazienkowska's mouths, the dip behind a short tunnel's
## lid), up to PARAPET_UP over the lid, drawn in the headwall's concrete and solid: a car on the lid meets
## a wall there, not a drop.
const LID_LEDGE := 1.0
const PARAPET_UP := 0.9
const PARAPET_CLEAR := 3.0  ## m: a lid edge higher than this over the ground has a road's clearance under it


func _lid_walls(st, lid: Array) -> void:
	var o: Vector2 = lid[0]
	var u: Vector2 = lid[1]
	var n := Vector2(-u.y, u.x)
	var inner := float(lid[2])
	var left := float(lid[3])
	var right := float(lid[4])
	var top := float(lid[5])
	var mouth := float(lid[7])
	var edges: Array = []  # [start, end, outward] in (along, lat)
	edges.append([Vector2(-LID_PAST, -right), Vector2(-LID_PAST, left), -u])
	edges.append([Vector2(-LID_PAST, left), Vector2(inner, left), n])
	edges.append([Vector2(-LID_PAST, -right), Vector2(inner, -right), -n])
	for e: Array in edges:
		var e0: Vector2 = e[0]
		var e1: Vector2 = e[1]
		var out: Vector2 = e[2]
		var steps := maxi(1, ceili(e0.distance_to(e1) / LID_STEP))
		var prev := Vector3.ZERO
		var prev_lo := 0.0
		var prev_ledge := false
		for k in steps + 1:
			var al_lat := e0.lerp(e1, float(k) / steps)
			var q := _lid_point(o, u, n, al_lat.x, al_lat.y, left, right, top, mouth)
			var past := Vector2(q.x, q.z) + out * 0.3
			var ground := terrain_height(past.x, past.y)
			var surface := q.y + LID_UNDER
			var ledge := surface - ground > LID_LEDGE
			# Down to the ground where it stands low; over a road in the cut (the lid there is at least
			# the mouth's height up) only a fascia, so the traffic under it passes; never down into the
			# tunnel's or the cut's clearance.
			var lo := ground - 0.2 if surface - ground <= PARAPET_CLEAR else surface - 0.6
			lo = maxf(lo, mouth - 0.6)
			if k > 0 and (ledge or prev_ledge):
				# One run along the edge, its top and foot following the lid (no steps between metres).
				var a := Vector2(prev.x, prev.z) - out * 0.15
				var b := Vector2(q.x, q.z) - out * 0.15
				var ha := prev.y + LID_UNDER + PARAPET_UP
				var hb := surface + PARAPET_UP
				var t := out * 0.15
				var nrm := Vector3(out.x, 0.0, out.y)
				_quad(st, Vector3(a.x + t.x, prev_lo, a.y + t.y), Vector3(b.x + t.x, lo, b.y + t.y), Vector3(b.x + t.x, hb, b.y + t.y),
						Vector3(a.x + t.x, ha, a.y + t.y), nrm, PORTAL_CONCRETE)
				_quad(st, Vector3(b.x - t.x, lo, b.y - t.y), Vector3(a.x - t.x, prev_lo, a.y - t.y), Vector3(a.x - t.x, ha, a.y - t.y),
						Vector3(b.x - t.x, hb, b.y - t.y), -nrm, PORTAL_CONCRETE)
				_quad(st, Vector3(a.x - t.x, ha, a.y - t.y), Vector3(a.x + t.x, ha, a.y + t.y), Vector3(b.x + t.x, hb, b.y + t.y),
						Vector3(b.x - t.x, hb, b.y - t.y), Vector3.UP, PORTAL_CONCRETE.lightened(0.08))
				_solid(&"portal", [Vector3(a.x, prev_lo, a.y), Vector3(b.x, lo, b.y), Vector3(b.x, hb + 0.6, b.y),
						Vector3(a.x, prev_lo, a.y), Vector3(b.x, hb + 0.6, b.y), Vector3(a.x, ha + 0.6, a.y)])
			prev = q
			prev_lo = lo
			prev_ledge = ledge


## The Wisłostrada tunnel's north mouth by the University Library (F, 2026-11-20, the street photos):
## one wide beige concrete portal over both carriageways, not two frames. The pier between the two
## mouths, a fascia band along the whole headwall, the green lane signs over each lane, and the grass
## lid over the tunnel's first metres: the terrain's cells over the mouth fell away in a sawtooth and
## showed the dark under it (the hole F saw). Only these two frames (PORTAL_WISLA_AT).
const PORTAL_WISLA_AT := Vector2(157.4, -1052.0)
const PORTAL_WISLA_BEIGE := Color("#cfc2a4")
const PORTAL_WISLA_SIGN := Color("#1f6b4a")
const PORTAL_LID := 14.0
const PORTAL_LID_GRASS := Color("#87af7a")  # renders like the terrain grass beside it


func _wislostrada_portal(st) -> void:
	var frames: Array = []
	for f: Dictionary in data.get("tunnels", {}).get("frames", []):
		if Vector2(float(f["c"][0]), float(f["c"][1])).distance_to(PORTAL_WISLA_AT) < 12.0:
			frames.append(f)
	if frames.size() != 2:
		return
	var d := Vector2(float(frames[0]["d"][0]), float(frames[0]["d"][1])).normalized()
	var side := Vector2(-d.y, d.x)
	var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
	var lo := INF
	var hi := -INF
	var y := INF
	var top := -INF
	var o := Vector2(float(frames[0]["c"][0]), float(frames[0]["c"][1]))
	var lid := PackedVector2Array()
	var mouths: Array[Vector2] = []  # (offset across, half width)
	for f: Dictionary in frames:
		var c := Vector2(float(f["c"][0]), float(f["c"][1]))
		var w := float(f["w"])
		var s := (c - o).dot(side)
		lo = minf(lo, s - w * 0.5 - 1.2)
		hi = maxf(hi, s + w * 0.5 + 1.2)
		y = minf(y, float(f["y"]))
		top = maxf(top, maxf(float(f["top"]), float(f["y"]) + PORTAL_MOUTH + 0.8) + 0.6)
		mouths.append(Vector2(s, w * 0.5))
		for sg: float in [-1.0, 1.0]:
			for along: float in [-0.1, PORTAL_LID]:
				lid.append(c + d * along + side * sg * (w * 0.5 + 1.8))
	var at := func(s: float, along: float) -> Vector2:
		return o + side * s + d * along
	# the pier between the mouths, from the road to the headwall's top
	mouths.sort_custom(func(m0: Vector2, m1: Vector2) -> bool: return m0.x < m1.x)
	var g0 := mouths[0].x + mouths[0].y + 0.6
	var g1 := mouths[1].x - mouths[1].y - 0.6
	if g1 > g0:
		var pc: Vector2 = at.call((g0 + g1) * 0.5, 0.5)
		_box_oriented(st, Vector3(pc.x, (y - 0.5 + top) * 0.5, pc.y), basis, Vector3(g1 - g0, top - y + 0.5, 1.0), PORTAL_WISLA_BEIGE)
	# the fascia along the whole front and a coping on top
	var fc: Vector2 = at.call((lo + hi) * 0.5, -0.05)
	_box_oriented(st, Vector3(fc.x, y + PORTAL_MOUTH + 0.7, fc.y), basis, Vector3(hi - lo, 1.6, 0.2), PORTAL_WISLA_BEIGE)
	var cc: Vector2 = at.call((lo + hi) * 0.5, 0.4)
	_box_oriented(st, Vector3(cc.x, top + 0.15, cc.y), basis, Vector3(hi - lo + 0.4, 0.3, 1.4), PORTAL_WISLA_BEIGE.lightened(0.08))
	# the green lane signs over each lane, a white arrow on each
	for m: Vector2 in mouths:
		var lanes := maxi(2, roundi(m.y * 2.0 / 3.5))
		for k in lanes:
			var s := m.x - m.y + (float(k) + 0.5) * m.y * 2.0 / float(lanes)
			var p: Vector2 = at.call(s, -0.2)
			_box_oriented(st, Vector3(p.x, y + PORTAL_MOUTH + 0.75, p.y), basis, Vector3(0.9, 0.9, 0.12), PORTAL_WISLA_SIGN)
			var q: Vector2 = at.call(s, -0.27)
			_box_oriented(st, Vector3(q.x, y + PORTAL_MOUTH + 0.72, q.y), basis, Vector3(0.14, 0.5, 0.04), Color(0.95, 0.96, 0.94))
	# the grass lid over the tunnel's first metres, just under the ground there: it shows only where
	# the terrain's cells fell away
	var hull := Geometry2D.convex_hull(lid)
	if hull.size() > 3:
		hull.resize(hull.size() - 1)
		var tri := Geometry2D.triangulate_polygon(hull)
		for k in range(0, tri.size(), 3):
			var p0 := hull[tri[k]]
			var p1 := hull[tri[k + 1]]
			var p2 := hull[tri[k + 2]]
			var h := top - 0.35
			_tri(st, Vector3(p0.x, h, p0.y), Vector3(p1.x, h, p1.y), Vector3(p2.x, h, p2.y), Vector3.UP, PORTAL_LID_GRASS)


## A road tunnel's mouth under higher ground (the W-Z's under Plac Zamkowy, F 2026-11-22: "a hole by
## the square over the tunnel"): the apron at the mouth (tools/bake_structures.py `place_aprons`)
## holds the ground at the road's height over the tunnel's first APRON_IN metres, so the mouth stays
## open in the height field. From above that was an open pit behind the headwall, 11 m deep down to
## the road, the plaza's paving sunk into it, and its sides sloping in under the square. The lid is
## the tunnel's roof there: the ground layer the square would have without the apron (the grid,
## the approaches and profiles, never the apron, and never under the ground over the mouth), from
## the headwall back past the pit's far slope
## and across the apron's whole reach. It lies LID_UNDER under that surface, so it shows only where
## the ground fell away, in the colour and shader layer of what lies over the mouth (the area there,
## or the bare ground). Flat layer, no collision, no draw call (the flat mesh). The Wisłostrada's
## north mouth keeps its own lid (`_wislostrada_portal`); Wiadukt Markiewicza's arches have none.
const LID_UNDER := 0.06
const LID_STEP := 1.0
const LID_PAST := 5.0  ## m, the lid reaches this far inside past the apron's start (its slope, the grid's dip)
const LID_BLEND := 3.0  ## m, the lid's back and sides come down to the ground past them over this


func _build_portal_lids(st) -> void:
	var keep_layer := _layer
	for lid: Array in _portal_lid_list():
		var c: Vector2 = lid[6]
		if _in_sector and not _near.grow(30.0).has_point(c):
			continue
		_portal_lid(st, lid[0], lid[1], lid[2], lid[3], lid[4], lid[5], lid[7])
	_layer = keep_layer


## Every portal lid: [o, u, inner, left, right, top, frame centre, the mouth's top] (the W-Z's under Plac Zamkowy and
## any other mouth with an inner apron; not the Wisłostrada's north mouth or Wiadukt Markiewicza's).
func _portal_lid_list() -> Array:
	var out := []
	if _t_h.is_empty() or _aprons.is_empty():
		return out
	for f: Dictionary in data.get("tunnels", {}).get("frames", []):
		var c := Vector2(float(f["c"][0]), float(f["c"][1]))
		if Landmarks.mk_covers(c, 1.0) or c.distance_to(PORTAL_WISLA_AT) < 12.0:
			continue
		for a: PackedFloat32Array in _aprons:
			var o := Vector2(a[0], a[1])
			var u := Vector2(a[2], a[3])
			var inner := a[8]
			if inner < 1.0 or (o + u * inner).distance_to(c) > 1.0:
				continue
			out.append([o, u, inner, a[6] + APRON_TAPER, a[7] + APRON_TAPER, float(f["top"]), c, float(f["y"]) + PORTAL_MOUTH])
	return out


## One lid over apron start `o`, outward `u`: from LID_PAST inside the start to under the headwall
## (0.5 m inside the mouth), `left` / `right` across (the apron's left is +n, as terrain_height's).
## Never under `top`, the ground over the mouth (the frame's): the 10 m grid itself dips over the
## mouth (its cells reach the open cut in front), so the square's own surface there sags too.
func _portal_lid(st, o: Vector2, u: Vector2, inner: float, left: float, right: float, top: float, mouth: float) -> void:
	var mid := o + u * inner * 0.5
	var col: Color = COL["pavement"]  # bare ground round it is the pavement grey (ground.gdshader PAVEMENT)
	_layer = L_GROUND
	for ar in data["areas"]:
		var poly := _pts(ar["p"])
		if Geometry2D.is_point_in_polygon(mid, poly):
			var k: String = ar["k"]
			col = COL.get(k, col)
			_layer = L_PLAZA if k == "plaza" else (L_WATER if k == "water" else L_GREEN)
			if k == "plaza":
				break
	var pts := _portal_lid_rows(o, u, inner, left, right, top, mouth)
	for i in pts.size() - 1:
		for j in pts[i].size() - 1:
			var p00 := pts[i][j]
			var p01 := pts[i][j + 1]
			var p10 := pts[i + 1][j]
			var p11 := pts[i + 1][j + 1]
			_lid_tri(st, p00, p10, p11, col)
			_lid_tri(st, p00, p11, p01, col)


## The lid's points, LID_STEP apart (rows along `u`, from LID_PAST inside the apron's start to under
## the headwall, or `to_mouth` on to its solid front face at the mouth): what it draws and, TD-31 PR 4,
## the level a car on the square drives at (`_make_lids`, up to the headwall's collider).
func _portal_lid_rows(o: Vector2, u: Vector2, inner: float, left: float, right: float, top: float,
		mouth: float, to_mouth := false) -> Array[PackedVector3Array]:
	var n := Vector2(-u.y, u.x)
	var along0 := -LID_PAST
	var along1 := inner - 0.5
	var steps_a := maxi(1, ceili((along1 - along0) / LID_STEP))
	var steps_l := maxi(1, ceili((left + right) / LID_STEP))
	var pts: Array[PackedVector3Array] = []
	for i in steps_a + 2:
		if i == steps_a + 1 and not to_mouth:
			break
		# The drawn lid's rows, and for the level one more at the headwall's solid face (the same
		# triangles under it, so the car rides on what is drawn).
		var al := lerpf(along0, along1, float(i) / steps_a) if i <= steps_a else inner
		var row := PackedVector3Array()
		for j in steps_l + 1:
			row.append(_lid_point(o, u, n, al, lerpf(-right, left, float(j) / steps_l), left, right, top, mouth))
		pts.append(row)
	return pts


## One lid point. TD-31 PR 4: the back and the sides come down to the ground past them over LID_BLEND
## (the grid dips round a mouth: the flat lid stood 2-7 m over it there, a ledge to drive and walk off
## once it became a level), but never under the mouth's top: the apron's road and its lanes run under the
## lid's whole width, and their traffic must never reach it. Where that leaves an edge standing over the
## cut, `_lid_walls` puts a parapet on it.
func _lid_point(o: Vector2, u: Vector2, n: Vector2, al: float, lat: float, left: float, right: float,
		top: float, mouth: float) -> Vector3:
	var p := o + u * al + n * lat
	var h := maxf(minf(_grid_height(p.x, p.y), _fill_height(p.x, p.y)), top)
	var b := o + u * (-LID_PAST - 0.3) + n * lat
	h = lerpf(maxf(terrain_height(b.x, b.y), mouth), h, smoothstep(0.0, LID_BLEND, al + LID_PAST))
	var to_left := left - lat
	var to_right := lat + right
	var edge := o + u * al + n * ((left + 0.3) if to_left < to_right else -(right + 0.3))
	h = lerpf(maxf(terrain_height(edge.x, edge.y), mouth), h, smoothstep(0.0, LID_BLEND, minf(to_left, to_right)))
	# Never under the drawn ground at the point itself: the blend aims at the ground past the edge,
	# and where the ground rises towards the edge (the Kopernik tunnel's mouths on Wybrzeże
	# Kościuszkowskie) the lid sank up to 0.19 m under the grass it meets (check_drape).
	h = maxf(h, _drawn_height(p.x, p.y))
	return Vector3(p.x, h - LID_UNDER, p.y)


## A lid triangle in the flat layers' vertex format (_emit_draped's: no bias, the layer id, the
## street axes), wound to face up.
func _lid_tri(st, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var p := [a, b, c]
	if ((p[1] - p[0]).cross(p[2] - p[0]).dot(Vector3.UP) > 0.0) == CLOCKWISE_FRONT:
		p = [p[0], p[2], p[1]]
	var axis := CITY_GRID
	for v: Vector3 in p:
		st.set_color(col)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.0, _layer))
		st.set_uv2(Vector2(v.x * axis.x + v.z * axis.y, -v.x * axis.y + v.z * axis.x))
		st.add_vertex(v)


## The railway cutting west of Centralna (rail_cut.gd, F 2026-11-06): its banks in grass and its
## floor in ballast (flat layers), and on the walls surface the concrete retaining walls where the
## cutting is too narrow for a bank (by the tunnel's mouth) and the fence along every bank's top,
## both solid, both broken where a street or footway meets them.
const CUT_FLOOR := Color("#7b7368")
const CUT_FENCE := Color("#7d838a")
const CUT_PARAPET := 1.05
const CUT_PILASTER := 6.0


func _build_cut_banks(st) -> void:
	if _cut.tracks.is_empty():
		return
	var keep := _layer
	_layer = L_GREEN
	_rail_drape = true
	var streets := _cut_street_cells()
	for run: Dictionary in _cut.edges():
		var toe: PackedVector2Array = run["toe"]
		var top: PackedVector2Array = run["top"]
		var wall: PackedByteArray = run["wall"]
		var setb: PackedFloat32Array = run["s"]
		var outs: PackedVector2Array = run["out"]
		for k in toe.size() - 1:
			var hi_k := top[k]
			var hi_k1 := top[k + 1]
			if wall[k] == 1 or wall[k + 1] == 1:
				# A set-back wall (rail_cut.gd SETBACK_MIN): grass from the toe to its foot.
				if wall[k] == 0 or wall[k + 1] == 0 or setb[k] <= 0.0 or setb[k + 1] <= 0.0:
					continue
				hi_k = toe[k] + outs[k] * setb[k]
				hi_k1 = toe[k + 1] + outs[k + 1] * setb[k + 1]
			var quad := PackedVector2Array([toe[k], toe[k + 1], hi_k1, hi_k])
			# A path or street down the bank keeps its own surface (check_drape: the grass lay
			# over the Ochota footbridge's foot).
			var mid := (toe[k] + toe[k + 1] + top[k] + top[k + 1]) * 0.25
			if _cut_by_street(streets, mid) or _cut_by_street(streets, top[k]) or _cut_by_street(streets, toe[k]):
				continue
			if Geometry2D.is_polygon_clockwise(quad):
				quad.reverse()
			_fill_on_grid(st, quad, Y_AREA + BANK_Y, COL["grass"])
	_rail_drape = false
	_layer = keep


## The cutting's floor between its tracks: ballast, under the tracks' own beds.
func _build_cut_floor(st) -> void:
	if _cut.tracks.is_empty():
		return
	var keep := _layer
	_layer = L_GRAVEL
	_exact_strip = true
	_rail_drape = true
	for t: Dictionary in _cut.tracks:
		var pts: PackedVector2Array = t["p"]
		var cut: PackedByteArray = t["cut"]
		var run := PackedVector2Array()
		for k in pts.size():
			if cut[k] == 1:
				run.append(pts[k])
			elif run.size() > 0:
				if run.size() >= 2:
					_strip(st, run, float(t.get("fw", RailCut.FLOOR_W)) * 2.0, Y_PATH, CUT_FLOOR, false)
				run = PackedVector2Array()
		if run.size() >= 2:
			_strip(st, run, float(t.get("fw", RailCut.FLOOR_W)) * 2.0, Y_PATH, CUT_FLOOR, false)
	_exact_strip = false
	_rail_drape = false
	_layer = keep


## Street and footway segments near the cutting (16 m cells), for the walls' and fences' gaps.
func _cut_street_cells() -> Dictionary:
	var cells := {}
	for key in ["roads", "paths", "trams"]:
		for r: Dictionary in data.get(key, []):
			var poly := _pts(r["p"])
			var w := float(r.get("w", 3.0)) * 0.5
			for i in poly.size() - 1:
				var a := poly[i]
				var b := poly[i + 1]
				if not _cut.has(a, 10.0) and not _cut.has(b, 10.0):
					continue
				var lo := a.min(b) - Vector2.ONE * (w + 3.0)
				var hi := a.max(b) + Vector2.ONE * (w + 3.0)
				for cz in range(floori(lo.y / 16.0), floori(hi.y / 16.0) + 1):
					for cx in range(floori(lo.x / 16.0), floori(hi.x / 16.0) + 1):
						var list: Array = cells.get(Vector2i(cx, cz), [])
						list.append([a, b, w])
						cells[Vector2i(cx, cz)] = list
	return cells


## Whether a street or footway meets the cutting's wall top at p. `run` is the wall's direction there
## (ZERO: any street counts). In the WKD slot's box (F, 2026-12-17: the car drove over the slot's
## north wall by the Varso car park and fell 6.4 m: the car park's service aisles and the footway run
## along the rim, within a street's width of the wall top, so its parapet was left off) a street that
## runs along the wall (under WALL_PARALLEL_COS off its line) does not count: only one that crosses it
## or ends on it, a bridge or a stair, leaves the gap.
const WALL_PARALLEL_COS := 0.8


func _cut_by_street(cells: Dictionary, p: Vector2, run := Vector2.ZERO) -> bool:
	var slot := run != Vector2.ZERO and RailCut.WKD_BOX.has_point(p)
	for seg: Array in cells.get(Vector2i(floori(p.x / 16.0), floori(p.y / 16.0)), []):
		var q := Geometry2D.get_closest_point_to_segment(p, seg[0], seg[1])
		if q.distance_to(p) < float(seg[2]) + 1.5:
			if slot:
				var sd: Vector2 = (seg[1] - seg[0]).normalized()
				if absf(sd.dot(run)) > WALL_PARALLEL_COS:
					continue
			return true
	return false


func _build_cutting(st) -> void:
	if _cut.tracks.is_empty():
		return
	var streets := _cut_street_cells()
	_uv2 = Vector2(0.5, -1.0)
	for run: Dictionary in _cut.edges():
		var toe: PackedVector2Array = run["toe"]
		var top: PackedVector2Array = run["top"]
		var fh: PackedFloat32Array = run["fh"]
		var rh: PackedFloat32Array = run["rh"]
		var outs: PackedVector2Array = run["out"]
		var wall: PackedByteArray = run["wall"]
		var setb: PackedFloat32Array = run["s"]
		var fence := PackedVector2Array()
		var along := 0.0
		for k in toe.size():
			var wdir := (top[k + 1] - top[k]).normalized() if k + 1 < toe.size() else Vector2.ZERO
			var free := not _cut_by_street(streets, top[k], wdir)
			var mine := _draws(top[k])
			# The fence along a bank's top, in runs between the streets and the walls.
			if wall[k] == 0 and free and mine:
				fence.append(top[k])
			else:
				if fence.size() >= 2:
					barriers.railing_along(st, fence, 1.7, 0.0, CUT_FENCE, CUT_FENCE.darkened(0.2), true, &"railing")
				fence = PackedVector2Array()
				if wall[k] == 0 and free and mine and k > 0:
					fence.append(top[k])
			if k == toe.size() - 1:
				break
			var seg := toe[k].distance_to(toe[k + 1])
			if wall[k] == 1 and wall[k + 1] == 1 and seg > 0.05:
				var mid := (toe[k] + toe[k + 1]) * 0.5
				if mine or _draws(mid):
					if _draws(mid):
						# Set back (rail_cut.gd SETBACK_MIN): the face stands on the grass's top.
						_cut_wall_piece(st, toe[k] + outs[k] * setb[k], toe[k + 1] + outs[k + 1] * setb[k + 1], outs[k], outs[k + 1],
								RailCut.wall_foot(fh[k], rh[k], setb[k]), RailCut.wall_foot(fh[k + 1], rh[k + 1], setb[k + 1]),
								rh[k], rh[k + 1], free and not _cut_by_street(streets, top[k + 1], (top[k + 1] - top[k]).normalized()), along)
			along += seg
		if fence.size() >= 2:
			barriers.railing_along(st, fence, 1.7, 0.0, CUT_FENCE, CUT_FENCE.darkened(0.2), true, &"railing")
	_uv2 = Vector2.ZERO


## One piece of retaining wall from a to b (its face over the floor's edge, `out` towards the
## street): the face from under the floor to the parapet's top, the parapet's cap and back, the
## wall's top (a concrete band WALL_W wide over the ground's climb behind it), a pilaster every
## CUT_PILASTER m, the parapet solid where no street meets it.
func _cut_wall_piece(st, a: Vector2, b: Vector2, oa: Vector2, ob: Vector2, fa: float, fb: float, ra: float, rb: float,
		parapet: bool, along: float) -> void:
	var lift := CUT_PARAPET if parapet else 0.12
	var ta := ra + lift
	var tb := rb + lift
	var a1 := a + oa * 0.3
	var b1 := b + ob * 0.3
	var a2 := a + oa * (RailCut.WALL_W + 0.4)
	var b2 := b + ob * (RailCut.WALL_W + 0.4)
	var nin := Vector3(-(oa.x + ob.x), 0.0, -(oa.y + ob.y)).normalized()
	_quad(st, Vector3(a.x, fa - 0.3, a.y), Vector3(b.x, fb - 0.3, b.y), Vector3(b.x, tb, b.y), Vector3(a.x, ta, a.y),
			nin, WALL_CONCRETE)
	# A darker plinth band over the floor (the drainage channel's kerb).
	var pa := a - Vector2(nin.x, nin.z) * 0.02
	var pb := b - Vector2(nin.x, nin.z) * 0.02
	_quad(st, Vector3(pa.x, fa - 0.3, pa.y), Vector3(pb.x, fb - 0.3, pb.y), Vector3(pb.x, fb + 0.6, pb.y),
			Vector3(pa.x, fa + 0.6, pa.y), nin, WALL_CONCRETE.darkened(0.18))
	_quad(st, Vector3(a.x, ta, a.y), Vector3(b.x, tb, b.y), Vector3(b1.x, tb, b1.y), Vector3(a1.x, ta, a1.y), Vector3.UP, WALL_COPING)
	_quad(st, Vector3(a1.x, ra + 0.1, a1.y), Vector3(b1.x, rb + 0.1, b1.y), Vector3(b2.x, rb + 0.1, b2.y),
			Vector3(a2.x, ra + 0.1, a2.y), Vector3.UP, WALL_COPING.darkened(0.08))
	if parapet:
		_quad(st, Vector3(a1.x, ra + 0.1, a1.y), Vector3(b1.x, rb + 0.1, b1.y), Vector3(b1.x, tb, b1.y), Vector3(a1.x, ta, a1.y),
				-nin, WALL_CONCRETE.darkened(0.05))
		_solid(&"struct_wall", [Vector3(a1.x, ra - 0.5, a1.y), Vector3(b1.x, rb - 0.5, b1.y), Vector3(b1.x, tb + 1.5, b1.y),
				Vector3(a1.x, ra - 0.5, a1.y), Vector3(b1.x, tb + 1.5, b1.y), Vector3(a1.x, ta + 1.5, a1.y)], {"same": true, "h": lift})
	# The top band's outer edge, down to the street's ground.
	_quad(st, Vector3(a2.x, ra - 0.6, a2.y), Vector3(b2.x, rb - 0.6, b2.y), Vector3(b2.x, rb + 0.1, b2.y),
			Vector3(a2.x, ra + 0.1, a2.y), -nin, WALL_CONCRETE.darkened(0.05))
	# Pilasters where a multiple of CUT_PILASTER falls on the piece.
	var seg := a.distance_to(b)
	var next := ceilf(along / CUT_PILASTER) * CUT_PILASTER
	while next < along + seg:
		var t := (next - along) / seg
		var p := a.lerp(b, t)
		var d := (b - a) / seg
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var lo := lerpf(fa, fb, t) - 0.3
		var hi := lerpf(ta, tb, t)
		_box_oriented(st, Vector3(p.x + nin.x * 0.12, (lo + hi) * 0.5, p.y + nin.z * 0.12), basis,
				Vector3(0.24, hi - lo, 0.7), WALL_CONCRETE.darkened(0.07))
		next += CUT_PILASTER


## Island platforms OSM maps as footways (rail_yard.gd): the tiled top RailYard.HEIGHT over the
## ground between the two tracks' edges, white edge bands and the yellow line 0.9 m in, the
## sides down to the ballast, a lamp every PLATFORM_LAMP m down the middle.
const PLATFORM_LAMP := 24.0


func _build_yard_platforms(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	for pl: Dictionary in _yard.platforms:
		var pts: PackedVector2Array = pl["p"]
		var hl: PackedFloat32Array = pl["l"]
		var hr: PackedFloat32Array = pl["r"]
		var n := pts.size()
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		var nms := PackedVector2Array()
		var ys := PackedFloat32Array()
		for k in n:
			var nm := RailYard._normal(pts, k)
			nms.append(nm)
			left.append(pts[k] + nm * hl[k])
			right.append(pts[k] - nm * hr[k])
			ys.append(terrain_height(pts[k].x, pts[k].y) + RailYard.HEIGHT)
		var run := 0.0
		for k in n - 1:
			var mid := (pts[k] + pts[k + 1]) * 0.5
			var seg := pts[k].distance_to(pts[k + 1])
			if not _draws(mid):
				run += seg
				continue
			var y0 := ys[k]
			var y1 := ys[k + 1]
			_quad(st, Vector3(left[k].x, y0, left[k].y), Vector3(left[k + 1].x, y1, left[k + 1].y),
					Vector3(right[k + 1].x, y1, right[k + 1].y), Vector3(right[k].x, y0, right[k].y), Vector3.UP, PLATFORM_TILES)
			for side in 2:
				var e0 := left[k] if side == 0 else right[k]
				var e1 := left[k + 1] if side == 0 else right[k + 1]
				var in0 := -nms[k] if side == 0 else nms[k]
				var in1 := -nms[k + 1] if side == 0 else nms[k + 1]
				for band: Array in [[0.0, 0.35, PLATFORM_EDGE], [0.85, 0.99, PLATFORM_LINE], [1.1, 1.5, PLATFORM_TACTILE]]:
					var a0 := e0 + in0 * float(band[0])
					var a1 := e1 + in1 * float(band[0])
					var b0 := e0 + in0 * float(band[1])
					var b1 := e1 + in1 * float(band[1])
					_quad(st, Vector3(a0.x, y0 + 0.006, a0.y), Vector3(a1.x, y1 + 0.006, a1.y), Vector3(b1.x, y1 + 0.006, b1.y),
							Vector3(b0.x, y0 + 0.006, b0.y), Vector3.UP, band[2])
				var g0 := ys[k] - RailYard.HEIGHT - 0.3
				var g1 := ys[k + 1] - RailYard.HEIGHT - 0.3
				var out := Vector3(-in0.x - in1.x, 0.0, -in0.y - in1.y).normalized()
				_quad(st, Vector3(e0.x, g0, e0.y), Vector3(e1.x, g1, e1.y), Vector3(e1.x, y1, e1.y), Vector3(e0.x, y0, e0.y),
						out, PLATFORM_TILES.darkened(0.25))
			# A lamp where a multiple of PLATFORM_LAMP falls on this piece.
			var next := ceilf((run + 6.0) / PLATFORM_LAMP) * PLATFORM_LAMP - 6.0
			if next < run + seg and next >= run:
				var p := pts[k].lerp(pts[k + 1], (next - run) / seg)
				var y := lerpf(y0, y1, (next - run) / seg)
				_box_oriented(st, Vector3(p.x, y + 2.7, p.y), Basis.IDENTITY, Vector3(0.14, 5.4, 0.14), MAST_COL)
				_box_oriented(st, Vector3(p.x, y + 5.45, p.y), Basis(Vector3.UP, atan2(-nms[k].x, -nms[k].y)),
						Vector3(0.3, 0.16, 1.4), MAST_COL.darkened(0.2))
			run += seg
		# The two ends' faces.
		for k: int in [0, n - 1]:
			if not _draws(pts[k]):
				continue
			var g := ys[k] - RailYard.HEIGHT - 0.3
			var d := (pts[mini(k + 1, n - 1)] - pts[maxi(k - 1, 0)]).normalized() * (-1.0 if k == 0 else 1.0)
			_quad(st, Vector3(left[k].x, g, left[k].y), Vector3(right[k].x, g, right[k].y), Vector3(right[k].x, ys[k], right[k].y),
					Vector3(left[k].x, ys[k], left[k].y), Vector3(d.x, 0.0, d.y), PLATFORM_TILES.darkened(0.25))
	for ring: PackedVector2Array in _yard.rings:
		var c := Vector2.ZERO
		for q in ring:
			c += q
		c /= ring.size()
		if not _draws(c, _box_of_pts(ring).size.length()):
			continue
		_platform_slab(st, ring, RailYard.HEIGHT)
	_uv2 = Vector2.ZERO


## Station furniture (F, 2026-11-06: "the infrastructure for all the stations on my map, with
## people, trains stopping"): along every railway platform (OSM's 0.9 m slabs beside a track,
## rail_yard.gd's islands at Główna) lamp masts, glass shelters where no station roof stands
## over it, benches, bins and the blue station name boards. The benches and bins join the
## street's MultiMeshes (_build_props: no new draw call); the rest is built into the walls.
## The waiting people are trains.gd's (_gather).
const STATION_LAMP := 24.0
const STATION_BENCH := 16.0
const STATION_BOARD := 48.0
const STATION_SHELTER := 64.0
## A track this close beside a platform's edge: its side faces it.
const STATION_TRACK_SIDE := 4.0
const STATION_BOARD_COL := Color("#1d3c78")
const STATION_FRAME := Color("#3d4146")
const STATION_GLASS := Color("#9fbac6")
## Where a station's own roof covers its platforms (landmarks.gd): no shelter under it.
## Rect2s; Warszawa Wschodnia's platform roofs (WSC_CANOPY_X, to the map's edge), Stadion's
## canopies (STP_CANOPY from its hall), Ochota's saddle pavilion.
const STATION_ROOFED := [Rect2(1855.0, -2050.0, 270.0, 230.0), Rect2(1300.0, -1330.0, 100.0, 100.0),
		Rect2(-2335.0, 905.0, 45.0, 45.0)]
var _station_benches: Array[Transform3D] = []
var _station_bins: Array[Transform3D] = []


func _station_roofed(p: Vector2) -> bool:
	for r: Rect2 in STATION_ROOFED:
		if r.has_point(p):
			return true
	return false


func _build_station_furniture(st) -> void:
	_station_benches.clear()
	_station_bins.clear()
	var tracks := StationLines.tracks(Trains.trim_rails(data.get("rails", [])))
	_uv2 = Vector2(0.5, -1.0)
	for line: Array in StationLines.lines(data.get("platforms", []), tracks, _yard, terrain_height):
		var pts: PackedVector2Array = line[0]
		var tops: PackedFloat32Array = line[1]
		var halves: PackedFloat32Array = line[2]
		var cum := PackedFloat32Array([0.0])
		for k in pts.size() - 1:
			cum.append(cum[k] + pts[k].distance_to(pts[k + 1]))
		var total := cum[cum.size() - 1]
		if total < 25.0:
			continue
		# The shelters' places: the middle and every STATION_SHELTER either way.
		var shelters := PackedFloat32Array()
		var at := total * 0.5
		while at - STATION_SHELTER > 12.0:
			at -= STATION_SHELTER
		while at < total - 12.0:
			shelters.append(at)
			at += STATION_SHELTER
		var boards := PackedFloat32Array()
		at = 24.0
		while at < total - 8.0:
			boards.append(at)
			at += STATION_BOARD
		if not bool(line[3]):
			at = 6.0
			while at < total - 4.0:
				var f := _station_at(pts, tops, halves, cum, at)
				_station_lamp(st, f)
				at += STATION_LAMP
		for s in boards:
			_station_board(st, _station_at(pts, tops, halves, cum, s))
		var placed := PackedFloat32Array()
		for s in shelters:
			var f := _station_at(pts, tops, halves, cum, s)
			if float(f[3]) < 2.0 or _station_roofed(f[0]):
				continue
			_station_shelter(st, f, tracks)
			placed.append(s)
		at = 10.0
		var n := 0
		while at < total - 6.0:
			var clear := true
			for s in placed:
				clear = clear and absf(at - s) > 5.0
			for s in boards:
				clear = clear and absf(at - s) > 3.0
			if clear:
				_station_seat(_station_at(pts, tops, halves, cum, at), tracks, n % 2 == 0)
				n += 1
			at += STATION_BENCH
	_uv2 = Vector2.ZERO


## The platform at `s` along its centre line: [point, top, direction, half width].
func _station_at(pts: PackedVector2Array, tops: PackedFloat32Array, halves: PackedFloat32Array,
		cum: PackedFloat32Array, s: float) -> Array:
	var k := clampi(cum.bsearch(s) - 1, 0, pts.size() - 2)
	var f := clampf((s - cum[k]) / maxf(cum[k + 1] - cum[k], 0.01), 0.0, 1.0)
	return [pts[k].lerp(pts[k + 1], f), lerpf(tops[k], tops[k + 1], f), (pts[k + 1] - pts[k]).normalized(),
			lerpf(halves[k], halves[k + 1], f)]


## Which sides of the platform at `f` a track runs along: Vector2i(left, right), 1 for a track.
func _station_sides(f: Array, tracks: Array) -> Vector2i:
	var p: Vector2 = f[0]
	var d: Vector2 = f[2]
	var nm := Vector2(-d.y, d.x)
	var reach := float(f[3]) + 2.0
	return Vector2i(1 if StationLines.near_track(p + nm * reach, tracks) < STATION_TRACK_SIDE else 0,
			1 if StationLines.near_track(p - nm * reach, tracks) < STATION_TRACK_SIDE else 0)


func _station_lamp(st, f: Array) -> void:
	var p: Vector2 = f[0]
	if not _draws(p):
		return
	var y := float(f[1])
	var d: Vector2 = f[2]
	_box_oriented(st, Vector3(p.x, y + 2.7, p.y), Basis.IDENTITY, Vector3(0.14, 5.4, 0.14), MAST_COL)
	_box_oriented(st, Vector3(p.x, y + 5.45, p.y), Basis(Vector3.UP, atan2(-d.x, -d.y) + PI * 0.5),
			Vector3(0.3, 0.16, 1.4), MAST_COL.darkened(0.2))
	_file_mast(Vector3(p.x, y, p.y), 0.07)


## The station's name board: a blue panel with a white band (the name's line) on two posts.
func _station_board(st, f: Array) -> void:
	var p: Vector2 = f[0]
	if not _draws(p):
		return
	var y := float(f[1])
	var d: Vector2 = f[2]
	var b := Basis(Vector3.UP, atan2(-d.y, d.x))
	for sx: float in [-1.35, 1.35]:
		var q := p + d * sx
		_box_oriented(st, Vector3(q.x, y + 1.35, q.y), b, Vector3(0.08, 2.7, 0.08), STATION_FRAME)
		_file_mast(Vector3(q.x, y, q.y), 0.04)
	_box_oriented(st, Vector3(p.x, y + 2.55, p.y), b, Vector3(3.0, 0.62, 0.08), STATION_BOARD_COL)
	_box_oriented(st, Vector3(p.x, y + 2.55, p.y), b, Vector3(2.3, 0.12, 0.1), Color("#f2f2ee"))


## A platform shelter: a flat roof on four posts, a glass wall down the middle (across the back
## on a platform with a track on one side only), a bench on each open side.
func _station_shelter(st, f: Array, tracks: Array) -> void:
	var p: Vector2 = f[0]
	var y := float(f[1])
	var d: Vector2 = f[2]
	var nm := Vector2(-d.y, d.x)
	var sides := _station_sides(f, tracks)
	var half := minf(float(f[3]) - 0.9, 1.4)
	# One track: the glass along the far side, the roof leaning over the track side.
	var shift := 0.0
	if sides.x + sides.y == 1:
		shift = -half * 0.6 if sides.x == 1 else half * 0.6
	var b := Basis(Vector3.UP, atan2(-d.y, d.x))
	var wall := p + nm * shift
	if _draws(p):
		_box_oriented(st, Vector3(p.x, y + 2.75, p.y), b, Vector3(6.4, 0.14, half * 2.0 + 0.6), STATION_FRAME)
		_box_oriented(st, Vector3(p.x, y + 2.83, p.y), b, Vector3(6.0, 0.04, half * 2.0 + 0.3), STATION_GLASS.darkened(0.15))
		for sx: float in [-2.9, 2.9]:
			for sz: float in [-half, half]:
				var q := p + d * sx + nm * sz
				_box_oriented(st, Vector3(q.x, y + 1.35, q.y), b, Vector3(0.1, 2.7, 0.1), STATION_FRAME)
		_box_oriented(st, Vector3(wall.x, y + 1.3, wall.y), b, Vector3(5.6, 2.0, 0.05), STATION_GLASS)
		_box_oriented(st, Vector3(wall.x, y + 0.1, wall.y), b, Vector3(5.7, 0.12, 0.08), STATION_FRAME)
	# The benches under it, facing out from the glass towards each track.
	var yaw := atan2(-d.y, d.x)
	for side: int in [1, -1]:
		if sides.x + sides.y == 1 and (side == 1) != (sides.x == 1):
			continue
		var q := wall + nm * side * 0.45
		_station_benches.append(Transform3D(Basis(Vector3.UP, yaw + (PI if side == 1 else 0.0)), Vector3(q.x, y, q.y)))


## Benches along the open platform: back to back on an island, facing the track on a side
## platform; a bin beside every other one.
func _station_seat(f: Array, tracks: Array, bin: bool) -> void:
	var p: Vector2 = f[0]
	var y := float(f[1])
	var d: Vector2 = f[2]
	var nm := Vector2(-d.y, d.x)
	if float(f[3]) < 1.7:
		return
	var sides := _station_sides(f, tracks)
	var yaw := atan2(-d.y, d.x)
	for side: int in [1, -1]:
		var one := sides.x + sides.y == 1
		if one and (side == 1) != (sides.x == 1):
			continue
		# On a side platform the bench stands back from the edge, towards the far side.
		var q := p + nm * side * (0.3 if not one else -minf(float(f[3]) - 1.6, 1.2))
		_station_benches.append(Transform3D(Basis(Vector3.UP, yaw + (PI if side == 1 else 0.0)), Vector3(q.x, y, q.y)))
	if bin:
		var q := p + d * 1.4
		_station_bins.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(q.x, y, q.y)))


## The rail footbridges' (_rail_bridges) glass parapets along their level run, and where one
## crosses a platform (rail_yard.gd's, a footway ring's, OSM's), a stair down to it along the
## platform and a glass lift shaft on the other side of the deck (F, 2026-11-06; the 2021
## street photos of the Główna kładka show concrete stair and lift towers onto each island).
const BRIDGE_GLASS := Color("#6f8791")
const BRIDGE_STEEL := Color("#4a4f55")
const STAIR_COL := Color("#9a9893")


func _build_footbridge_stairs(st) -> void:
	if _rail_bridges.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	# Each platform: [axis segments (pairs), top height].
	var plats: Array = []
	for pl: Dictionary in _yard.platforms:
		var pp: PackedVector2Array = pl["p"]
		plats.append([pp, false, -1.0])
	for ring: PackedVector2Array in _yard.rings:
		plats.append([ring, true, _min_ground(ring) + RailYard.HEIGHT])
	for a in data.get("platforms", []):
		if float(a["h"]) >= 0.7:
			var poly := _pts(a["p"])
			if poly.size() >= 3:
				plats.append([poly, true, _min_ground(poly) + float(a["h"]) + 0.1])
	for br: Dictionary in _rail_bridges:
		var pts: PackedVector2Array = br["pts"]
		var cum: PackedFloat32Array = br["cum"]
		var hs: PackedFloat32Array = br["h"]
		var a0: float = br["a"]
		var b0: float = br["b"]
		var box := Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			box = box.expand(q)
		# The parapets: a glass pane 1.15 m high on a steel kerb, a steel handrail on top.
		for k in pts.size() - 1:
			if cum[k + 1] < a0 or cum[k] > b0:
				continue
			var mid := (pts[k] + pts[k + 1]) * 0.5
			if not _draws(mid):
				continue
			var d := pts[k + 1] - pts[k]
			if d.length() < 0.05:
				continue
			d = d.normalized()
			var nm := Vector2(-d.y, d.x)
			for side: float in [-1.0, 1.0]:
				var o := nm * side * 1.45
				var p0 := pts[k] + o
				var p1 := pts[k + 1] + o
				var y0 := hs[k]
				var y1 := hs[k + 1]
				var out := Vector3(nm.x * side, 0.0, nm.y * side)
				for nn: Vector3 in [out, -out]:
					_quad(st, Vector3(p0.x, y0 + 0.2, p0.y), Vector3(p1.x, y1 + 0.2, p1.y), Vector3(p1.x, y1 + 1.15, p1.y),
							Vector3(p0.x, y0 + 1.15, p0.y), nn, BRIDGE_GLASS)
					_quad(st, Vector3(p0.x, y0 - 0.45, p0.y), Vector3(p1.x, y1 - 0.45, p1.y), Vector3(p1.x, y1 + 0.2, p1.y),
							Vector3(p0.x, y0 + 0.2, p0.y), nn, BRIDGE_STEEL)
				var c := (p0 + p1) * 0.5
				_box_oriented(st, Vector3(c.x, (y0 + y1) * 0.5 + 1.2, c.y), Basis(Vector3.UP, atan2(d.x, d.y)),
						Vector3(0.08, 0.1, p0.distance_to(p1) + 0.05), BRIDGE_STEEL)
		# Stairs and lifts onto the platforms it crosses.
		for plat: Array in plats:
			var poly: PackedVector2Array = plat[0]
			var closed: bool = plat[1]
			var pb := Rect2(poly[0], Vector2.ZERO)
			for q in poly:
				pb = pb.expand(q)
			if not pb.grow(2.0).intersects(box):
				continue
			var hits: Array = []  # [point, edge direction, along the bridge]
			var m := poly.size() if closed else poly.size() - 1
			for e in m:
				var e0 := poly[e]
				var e1 := poly[(e + 1) % poly.size()]
				for k in pts.size() - 1:
					var x: Variant = Geometry2D.segment_intersects_segment(pts[k], pts[k + 1], e0, e1)
					if x != null:
						hits.append([x, (e1 - e0).normalized(), cum[k] + pts[k].distance_to(x)])
			if hits.is_empty():
				continue
			var at := Vector2.ZERO
			var along := 0.0
			for hh: Array in hits:
				at += hh[0]
				along += float(hh[2])
			at /= hits.size()
			along /= hits.size()
			if along < a0 or along > b0:
				continue
			if not _draws(at):
				continue
			# A station hall's site has its own way down (Warszawa Ochota: the stairs from the hall
			# onto the island under it; F 2026-12-10 build 20 M2, "remove this building": a lift
			# shaft stood on the platform under the bridge, which the real station has not).
			if _marks != null and _marks.replaces(at):
				continue
			var axis: Vector2 = hits[0][1]
			var top := float(plat[2]) if float(plat[2]) >= 0.0 else terrain_height(at.x, at.y) + RailYard.HEIGHT
			var k := cum.bsearch(along) - 1
			k = clampi(k, 0, pts.size() - 2)
			var level := lerpf(hs[k], hs[k + 1], clampf((along - cum[k]) / maxf(cum[k + 1] - cum[k], 0.01), 0.0, 1.0))
			_platform_stair(st, at, axis, top, level)
			_lift_shaft(st, at - axis * 3.2, axis, top, level)
	_uv2 = Vector2.ZERO


func _min_ground(poly: PackedVector2Array) -> float:
	var g := INF
	for q in poly:
		g = minf(g, terrain_height(q.x, q.y))
	return g


## A stair from the deck (level `level` at `at`) down along `axis` onto the platform top `top`:
## treads 0.17 m by 0.3 m, 2.4 m wide, glass side panes, a steel stringer.
func _platform_stair(st, at: Vector2, axis: Vector2, top: float, level: float) -> void:
	var rise := level - top
	if rise < 1.0:
		return
	var n := ceili(rise / 0.17)
	var tread := 0.3
	var start := at + axis * 1.6
	var basis := Basis(Vector3.UP, atan2(axis.x, axis.y))
	var side := Vector2(-axis.y, axis.x)
	for j in n:
		var y := level - (j + 1) * rise / n
		var c := start + axis * (tread * (j + 0.5))
		_box_oriented(st, Vector3(c.x, y - 0.2 + rise / n * 0.5, c.y), basis, Vector3(2.4, 0.4 + rise / n, tread + 0.02), STAIR_COL)
	var end := start + axis * tread * n
	for sd: float in [-1.0, 1.0]:
		var o := side * sd * 1.22
		var p0 := start + o
		var p1 := end + o
		var nn := Vector3(side.x * sd, 0.0, side.y * sd)
		for nf: Vector3 in [nn, -nn]:
			_quad(st, Vector3(p0.x, level - 0.5, p0.y), Vector3(p1.x, top - 0.5, p1.y), Vector3(p1.x, top + 1.0, p1.y),
					Vector3(p0.x, level + 1.0, p0.y), nf, BRIDGE_GLASS)
	# The landing under the deck's edge.
	_box_oriented(st, Vector3(at.x + axis.x * 0.8, level - 0.2, at.y + axis.y * 0.8), basis, Vector3(2.6, 0.4, 1.8), STAIR_COL)


## A lift shaft by the deck: a glass box on steel corners from the platform `top` to over the
## deck, its machine room a dark cap.
func _lift_shaft(st, c: Vector2, axis: Vector2, top: float, level: float) -> void:
	var basis := Basis(Vector3.UP, atan2(axis.x, axis.y))
	var h := level + 3.0 - top
	_box_oriented(st, Vector3(c.x, top + h * 0.5, c.y), basis, Vector3(2.3, h, 2.3), BRIDGE_GLASS.darkened(0.15))
	for cx: float in [-1.15, 1.15]:
		for cz: float in [-1.15, 1.15]:
			var q := c + Vector2(-axis.y, axis.x) * cx + axis * cz
			_box_oriented(st, Vector3(q.x, top + h * 0.5, q.y), basis, Vector3(0.16, h + 0.02, 0.16), BRIDGE_STEEL)
	_box_oriented(st, Vector3(c.x, level + 3.1, c.y), basis, Vector3(2.5, 0.4, 2.5), BRIDGE_STEEL.darkened(0.2))
	# The bridge from the deck's edge to the lift's door.
	var d := c + axis * 1.6
	_box_oriented(st, Vector3(d.x, level - 0.2, d.y), basis, Vector3(2.0, 0.4, 1.4), STAIR_COL)


## A railway platform's slab on polygon `poly`, `h` over its lowest ground: tiles, the white
## edge band, the yellow line 0.9 m in and the tactile strip, its sides down to the ballast.
func _platform_slab(st, poly: PackedVector2Array, h: float) -> void:
	var ground := INF
	for q in poly:
		ground = minf(ground, terrain_height(q.x, q.y))
	var top := ground + h
	_fill(st, poly, top, PLATFORM_TILES)
	var ring := poly.duplicate()
	ring.append(poly[0])
	_strip(st, ring, 0.35, top + 0.006, PLATFORM_EDGE, false)
	for inset: Array in [[-0.9, 0.14, PLATFORM_LINE], [-1.25, 0.4, PLATFORM_TACTILE]]:
		for inner: PackedVector2Array in Geometry2D.offset_polygon(poly, float(inset[0]), Geometry2D.JOIN_MITER):
			if Geometry2D.is_polygon_clockwise(inner):
				continue
			var loop := inner.duplicate()
			loop.append(inner[0])
			_strip(st, loop, float(inset[1]), top + 0.01, inset[2], false)
	for i in poly.size():
		var p0 := poly[i]
		var p1 := poly[(i + 1) % poly.size()]
		var e := p1 - p0
		if e.length() < 0.05:
			continue
		var n := Vector3(e.y, 0.0, -e.x).normalized()
		_quad(st, Vector3(p0.x, ground - 0.3, p0.y), Vector3(p1.x, ground - 0.3, p1.y), Vector3(p1.x, top, p1.y),
				Vector3(p0.x, top, p0.y), n, PLATFORM_TILES.darkened(0.25))


## The railway's tunnel mouths (L3 of docs/design/railway.md): where the cross-city tunnel's
## tracks end in the map (west of Ochota's cutting, under Powiśle's upper pavilion, trains.gd
## PORTALS), a concrete headwall over a dark mouth 6.4 m high (the catenary's height), two
## posts and the dark back a few metres in, across all the tracks that end there. The trains
## slide in and out of it (trains.gd cuts them at the tracks' ends).
const RAIL_MOUTH := 6.4
## How far back from the rails' ends a mouth's headwall and roof reach: past TUNNEL_CAP and the slope
## up to the solid ground behind it (the dark back stands at 3.5 m).
const RAIL_MOUTH_DEEP := 8.0
## A street slab's underside under its top (the slab top 0.08 m under the ways, 1.3 m thick).
const DECK_UNDER := 1.38


func _build_rail_portals(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	for q: Vector2 in Trains.MOUTHS:
		if not _draws(q):
			continue  # a sector holds every rail it touches whole: one sector owns each mouth
		var ends := PackedVector2Array()
		var dir := Vector2.ZERO
		var y := INF
		for r in Trains.trim_rails(data.get("rails", [])):
			var poly := _pts(r["p"])
			if poly.size() < 2:
				continue
			for k: int in [0, poly.size() - 1]:
				if poly[k].distance_to(q) < Trains.PORTAL_R:
					ends.append(poly[k])
					var inner := poly[1] if k == 0 else poly[poly.size() - 2]
					dir += (poly[k] - inner).normalized()
					y = minf(y, rail_height(int(r.get("dk", -1)), poly[k].x, poly[k].y))
		if ends.size() < 2 or dir.length() < 0.5:
			continue
		var d := dir.normalized()
		var side := Vector2(-d.y, d.x)
		var lo := INF
		var hi := -INF
		var along := -INF
		var c := Vector2.ZERO
		for e in ends:
			c += e
		c /= ends.size()
		for e in ends:
			lo = minf(lo, (e - c).dot(side))
			hi = maxf(hi, (e - c).dot(side))
			along = maxf(along, (e - c).dot(d))
		var mid := c + side * (lo + hi) * 0.5 + d * along
		var w := hi - lo + 5.0
		var inside := mid + d * 10.0
		var top := maxf(terrain_height(inside.x, inside.y), y + RAIL_MOUTH + 1.0) + 0.5
		var mouth_h := RAIL_MOUTH
		# Under a street's slab (Plac Zawiszy, build 20) the slab is the mouth's roof and its edge
		# the headwall: the mouth stops under the slab's underside, no block over the street.
		var slab := INF
		var plate := _plate_level(inside, y)
		var roofed := plate > y + 2.0
		if roofed:
			slab = plate - DECK_UNDER
		for t: float in _decks_at(inside.x, inside.y):
			if t > y + 2.0:
				slab = minf(slab, t - DECK_UNDER)
		if slab < INF:
			mouth_h = minf(RAIL_MOUTH, slab - y)
			top = maxf(y + mouth_h, plate)
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var head := mid + d * 0.6
		# The headwall runs back over the whole mouth (its front at the rails' ends, its back past the
		# dark back wall): the mouth is roofed, so from above the street's ground meets the headwall
		# with no slot down into the mouth (F 2026-11-17, Żelazna; TUNNEL_CAP).
		var roof := mid + d * (RAIL_MOUTH_DEEP * 0.5)
		if top - y - mouth_h > 0.05:
			_box_oriented(st, Vector3(roof.x, (y + mouth_h + top) * 0.5 + 0.01, roof.y), basis,
					Vector3(w + 2.4, top - y - mouth_h, RAIL_MOUTH_DEEP), PORTAL_CONCRETE)
		if roofed:
			var reach := w * 0.5 - 2.5
			var rail := PackedVector2Array([head - side * reach, head + side * reach])
			barriers.railing_along(st, rail, 1.1, 0.0, PORTAL_CONCRETE, CUT_FENCE.darkened(0.2),
					true, &"guard_deck", DECK_RAIL_BARS, top)
		for sgn in [-1.0, 1.0]:
			var p: Vector2 = head + side * sgn * (w * 0.5 + 0.6)
			_box_oriented(st, Vector3(p.x, (y - 0.5 + top) * 0.5, p.y), basis, Vector3(1.2, top - y + 0.5, 1.2),
					PORTAL_CONCRETE.darkened(0.06))
		# The WKD slot's mouths (F, 2026-12-17: a car came off the car park's edge into the open floor
		# beside the headwall and fell 6.4 m): the floor runs on under the roof box, past the last wall
		# piece, with the street 6 m over it and nothing standing at its sides. Solid flanks along the
		# roof box, the height of the posts and a car's reach over the street.
		if RailCut.WKD_BOX.has_point(q):
			for sgn in [-1.0, 1.0]:
				var fa: Vector2 = head + side * sgn * (w * 0.5 + 0.6)
				var fb: Vector2 = fa + d * RAIL_MOUTH_DEEP
				_solid(&"portal", [Vector3(fa.x, y - 0.3, fa.y), Vector3(fb.x, y - 0.3, fb.y), Vector3(fb.x, top + 1.5, fb.y),
						Vector3(fa.x, y - 0.3, fa.y), Vector3(fb.x, top + 1.5, fb.y), Vector3(fa.x, top + 1.5, fa.y)])
		var back := mid + d * 3.5
		var l0 := back - side * w * 0.5
		var r0 := back + side * w * 0.5
		_quad(st, Vector3(l0.x, y - 0.3, l0.y), Vector3(r0.x, y - 0.3, r0.y), Vector3(r0.x, y + mouth_h, r0.y),
				Vector3(l0.x, y + mouth_h, l0.y), Vector3(-d.x, 0.0, -d.y), PORTAL_DARK)
		# The mouth's inner walls and roof, from the headwall to the dark back.
		for sgn in [-1.0, 1.0]:
			var a: Vector2 = mid + side * sgn * w * 0.5
			var b: Vector2 = back + side * sgn * w * 0.5
			var n := Vector3(-side.x * sgn, 0.0, -side.y * sgn)
			_quad(st, Vector3(a.x, y - 0.3, a.y), Vector3(b.x, y - 0.3, b.y), Vector3(b.x, y + mouth_h, b.y),
					Vector3(a.x, y + mouth_h, a.y), n, PORTAL_DARK.lightened(0.1))
		var la := mid - side * w * 0.5
		var ra := mid + side * w * 0.5
		_quad(st, Vector3(la.x, y + mouth_h, la.y), Vector3(ra.x, y + mouth_h, ra.y), Vector3(r0.x, y + mouth_h, r0.y),
				Vector3(l0.x, y + mouth_h, l0.y), Vector3.DOWN, PORTAL_DARK)
	_uv2 = Vector2.ZERO


## The railway's overhead line (L2 of docs/design/railway.md): a steel mast where a track crosses
## a CATENARY_STEP grid line (so masts stand in step on parallel tracks and in every sector alike),
## on the track's outer side (the side with no other track within reach), its arm out over the
## track, and the contact wire along every track 5.6 m over the rails. Into the walls' surface
## (no draw call of its own); the feet also go in the roadside-post list.
const CATENARY_STEP := 55.0
const CATENARY_H := 5.6
const MAST_H := 7.4
const MAST_OUT := 2.9
const MAST_COL := Color("#6c7176")
const WIRE_COL := Color("#2a2c2f")


func _build_catenary(st) -> void:
	var plan := catenary_plan()
	if plan.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	for w: Array in plan["wires"]:
		var p0: Vector2 = w[0]
		var p1: Vector2 = w[1]
		if not _draws((p0 + p1) * 0.5):
			continue  # the sector holding the piece's middle draws it
		var y0 := float(w[2]) + CATENARY_H
		var y1 := float(w[3]) + CATENARY_H
		_wire(st, Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), w[4] * 0.05)
	for row: Array in plan["gantries"]:
		_gantry(st, row)
	for m: Array in plan["masts"]:
		var p: Vector2 = m[0]
		if _draws(p):
			_mast(st, p, m[1], m[2], m[3])
	_uv2 = Vector2.ZERO


## Where the catenary goes (railway rework step 0, 2026-12-06: one answer for the builder and
## check_rail_network): {"wires": [[p0, p1, y0, y1, normal]] (rails' heights, pieces of up to 10 m),
## "gantries": [row] (a row is [[p, normal, dir, rails' y]] across side-by-side tracks: a portal
## with a leg MAST_OUT beyond each outer track), "masts": [[p, out, dir, y]] (a lone track's mast,
## its foot at p + out * MAST_OUT)}. Empty without rails.
func catenary_plan() -> Dictionary:
	# The whole map's rails, as for the signals: a sector's own file ends 48 m past its edge, so a
	# wide portal on the edge was a row of six tracks in one sector and of four in the next, and its
	# far leg stood in neither.
	var whole: Dictionary = index_data if _in_sector and index_data.has("rails") else data
	var near := _sector_rect.grow(96.0)
	var rails: Array = Trains.service_rails(whole.get("rails", []))
	if rails.is_empty():
		return {}
	var wires: Array = []
	var gantries: Array = []
	var masts: Array = []
	var crossings := {}
	var plats := _mast_platforms()
	# Every track's segments in 8 m cells, to find a neighbouring track beside a mast.
	var grid := {}
	for r in rails:
		var poly := _pts(r["p"])
		for i in poly.size() - 1:
			if _in_sector and not near.intersects(Rect2(poly[i], Vector2.ZERO).expand(poly[i + 1]).grow(0.1)):
				continue
			for p: Vector2 in [poly[i], poly[i + 1], (poly[i] + poly[i + 1]) * 0.5]:
				var key := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
				var segs: PackedVector2Array = grid.get(key, PackedVector2Array())
				segs.append_array(PackedVector2Array([poly[i], poly[i + 1]]))
				grid[key] = segs
	for r in rails:
		var poly := _pts(r["p"])
		var dk := int(r.get("dk", -1))
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			var len := a.distance_to(b)
			if len < 0.05 or (_in_sector and not near.intersects(Rect2(a, Vector2.ZERO).expand(b).grow(0.1))):
				continue
			var d := (b - a) / len
			var n := Vector2(-d.y, d.x)
			# The wire, in pieces of up to 10 m, each end at the rails' height.
			var pieces := maxi(1, ceili(len / 10.0))
			for k in pieces:
				var p0 := a.lerp(b, float(k) / pieces)
				var p1 := a.lerp(b, float(k + 1) / pieces)
				if not _draws((p0 + p1) * 0.5):
					continue  # only the sector that draws it asks its heights
				wires.append([p0, p1, rail_height(dk, p0.x, p0.y), rail_height(dk, p1.x, p1.y), n])
			# Masts where the segment crosses a grid line across it.
			var axis := 0 if absf(d.x) >= absf(d.y) else 1
			var u0 := a[axis]
			var u1 := b[axis]
			var g0 := ceili(minf(u0, u1) / CATENARY_STEP)
			var g1 := floori(maxf(u0, u1) / CATENARY_STEP)
			for g in range(g0, g1 + 1):
				var t := (g * CATENARY_STEP - u0) / (u1 - u0) if absf(u1 - u0) > 0.001 else 0.0
				var p := a.lerp(b, clampf(t, 0.0, 1.0))
				if _in_sector and not near.has_point(p):
					continue
				var key := Vector3i(axis, g, dk)
				var list: Array = crossings.get(key, [])
				list.append([p, n, d, rail_height(dk, p.x, p.y)])
				crossings[key] = list
	# Each grid line's crossings in rows across the tracks: two or more tracks side by side get a
	# portal (a mast beyond each outer track and a lattice beam over them all, F 2026-11-06: the
	# masts stood only beside the outer tracks and the wires over the inner ones hung from
	# nothing), a lone track its mast on its free side.
	for key: Vector3i in crossings:
		var list: Array = crossings[key]
		var along := 1 - key.x  # the grid line runs along the other axis
		list.sort_custom(func(l: Array, r: Array) -> bool: return (l[0] as Vector2)[along] < (r[0] as Vector2)[along])
		var row: Array = []
		for k in list.size() + 1:
			if k < list.size() and (row.is_empty() or _same_row(row[row.size() - 1][0], list[k][0], plats)):
				row.append(list[k])
				continue
			if row.size() >= 2:
				if _place_gantry(row, plats):
					gantries.append(row)
			elif row.size() == 1:
				var p: Vector2 = row[0][0]
				var n: Vector2 = row[0][1]
				var y: float = row[0][3]
				for side: float in [1.0, -1.0]:
					if _track_near(grid, p + n * side * 4.5, 2.5):
						continue
					var reach := _mast_reach(p, n * side, y, plats)
					if reach > 0.0:
						masts.append([p, n * side * (reach / MAST_OUT), row[0][2], y])
						break
			row = [] if k >= list.size() else [list[k]]
	return {"wires": wires, "gantries": gantries, "masts": masts}


## Railway step 1 (Ochota, 2026-12-06): no mast stands on a platform or under a deck. Two tracks
## either side of an island platform share one portal over it (real stations do), a leg that
## would stand on a side platform steps out past its back edge (up to MAST_REACH_MAX), and a mast
## or portal whose foot is under a deck over the line (a street slab, the hall) is not built: the
## wire hangs from the deck there. check_rail_network MAST counts what is left.
const PLATFORM_SPAN := 16.0
const GANTRY_SLIDE := 20.0
const MAST_REACH_MAX := 9.0


## Platform outlines (OSM areas) for the mast rules; the yard's island platforms come from `_yard`.
func _mast_platforms() -> Array[PackedVector2Array]:
	var whole: Dictionary = index_data if _in_sector and index_data.has("platforms") else data
	var out: Array[PackedVector2Array] = []
	for pl in whole.get("platforms", []):
		var q := PackedVector2Array()
		var f: Array = pl["p"]
		for i in range(0, f.size() - 1, 2):
			q.append(Vector2(f[i], f[i + 1]))
		if q.size() >= 3:
			out.append(q)
	return out


func _on_platform(p: Vector2, plats: Array[PackedVector2Array]) -> bool:
	if _yard != null and not is_nan(_yard.base_at(p)):
		return true
	for pl in plats:
		if Geometry2D.is_point_in_polygon(p, pl):
			return true
	return false


## A deck over the line low enough to hold the wire (its top within the mast's height).
func _under_deck(p: Vector2, y: float) -> bool:
	for top: float in _decks_at(p.x, p.y):
		if top > y + 1.0 and top < y + CATENARY_H + 3.0:
			return true
	return false


## Two crossings of one grid line share a portal: side by side, or either side of a platform.
func _same_row(a: Vector2, b: Vector2, plats: Array[PackedVector2Array]) -> bool:
	var gap := a.distance_to(b)
	return gap < GANTRY_GAP or (gap < PLATFORM_SPAN and _on_platform((a + b) * 0.5, plats))


## A mast's reach from its track (MAST_OUT, or past a platform's back edge), or 0 where none fits.
func _mast_reach(p: Vector2, out: Vector2, y: float, plats: Array[PackedVector2Array]) -> float:
	var reach := MAST_OUT
	while _on_platform(p + out * reach, plats):
		reach += 0.5
		if reach > MAST_REACH_MAX:
			return 0.0
	if reach > MAST_OUT:
		reach += 0.6
	return 0.0 if _under_deck(p + out * reach, y) else reach


## Sets a portal's legs' reach (`gantry_feet`) off the platforms; false where a leg is under a deck.
func _place_gantry(row: Array, plats: Array[PackedVector2Array]) -> bool:
	# Square to the tracks: the row's crossings lie on a world grid line, which runs skew across
	# tracks that are not parallel to an axis (Ochota's ran 18 degrees off, the portals spanned
	# 40 m on a slant). Each one slides along its own track onto the line through the row's
	# middle crossing, square to its track (up to GANTRY_SLIDE).
	var mid: Array = row[row.size() / 2]
	var p0: Vector2 = mid[0]
	var d0: Vector2 = mid[2]
	for i in row.size():
		var r: Array = (row[i] as Array).duplicate()
		var dr: Vector2 = r[2]
		var c := dr.dot(d0)
		if absf(c) > 0.5:
			var t := -((r[0] as Vector2) - p0).dot(d0) / c
			if absf(t) <= GANTRY_SLIDE:
				r[0] = (r[0] as Vector2) + dr * t
		row[i] = r
	row.sort_custom(func(l: Array, r: Array) -> bool: return ((l[0] as Vector2) - p0).dot(mid[1]) < ((r[0] as Vector2) - p0).dot(mid[1]))
	var first: Vector2 = row[0][0]
	var last: Vector2 = row[row.size() - 1][0]
	var across := (last - first).normalized()
	var y := -INF
	for r: Array in row:
		y = maxf(y, float(r[3]))
	if first.distance_to(last) < 1.0:
		return false
	var r0 := _mast_reach(first, -across, y, plats)
	var r1 := _mast_reach(last, across, y, plats)
	if r0 <= 0.0 or r1 <= 0.0:
		return false
	if beam_hit(first - across * r0, last + across * r1, y) != Vector2.INF:
		return false  # the beam would run through a roof (a station hall): the wire hangs from it
	(row[0] as Array).append(r0)
	(row[row.size() - 1] as Array).append(r1)
	return true


## Build 20 map row M2 (2026-12-10): Ochota's hall had a portal's beam through its roof, because
## only the legs were tested. The first point along a portal's beam (a to b, every half roof cell)
## inside something built that stands through the beam's band, or Vector2.INF: a landmark's model
## (`_marks.replaces`, the hall) on ground under the beam's top, or the roof grid's top over the
## beam's bottom and under BEAM_ROOF_MAX over the rails. A deck there is `_under_deck`'s case
## (the wire hangs from it), not a hit. check_rail_network notes the same test (MAST, why 4).
const BEAM_ROOF_MAX := 16.0
func beam_hit(a: Vector2, b: Vector2, y: float) -> Vector2:
	var bottom := y + CATENARY_H + 0.9
	var top := y + CATENARY_H + 1.7
	var n := maxi(2, ceili(a.distance_to(b) / (ROOF_CELL * 0.5)))
	for k in range(1, n):
		var p := a.lerp(b, float(k) / n)
		var deck := false
		for d: float in _decks_at(p.x, p.y):
			if d > y + 1.0:
				deck = true
		if deck:
			continue
		if _marks != null and _marks.replaces(p) and terrain_height(p.x, p.y) < top:
			return p
		var r := _built_roof(p.x, p.y)
		if r > bottom and r < y + BEAM_ROOF_MAX:
			return p
	return Vector2.INF


## A gantry row's two legs (x, z): MAST_OUT beyond its outer tracks (`_gantry`).
static func gantry_feet(row: Array) -> Array[Vector2]:
	var first: Vector2 = row[0][0]
	var last: Vector2 = row[row.size() - 1][0]
	var across := (last - first).normalized()
	var r0: float = row[0][4] if (row[0] as Array).size() > 4 else MAST_OUT
	var r1: float = row[row.size() - 1][4] if (row[row.size() - 1] as Array).size() > 4 else MAST_OUT
	return [first - across * r0, last + across * r1]


## Tracks this close where they cross a grid line share a portal.
const GANTRY_GAP := 9.0


## Railway audit (F, 2026-11-07): the line had no signals. A colour-light signal stands on the
## right of each track (trains keep right in Poland) SIGNAL_PAST m beyond each end of a railway
## platform, facing the trains about to leave it, and SIGNAL_MOUTH m before each tunnel mouth for
## the trains going in. Where another track is on that side the signal is a dwarf between the
## two (real yards do the same). A grey mast, a black head on a white-rimmed board with three
## lenses (green, amber, red; green or red lit, steady), all in the walls surface (no draw call
## of its own); the lit lens glows at night (M_LAMP_CODE). Not solid, like the catenary.
const SIGNAL_PAST := 8.0
const SIGNAL_MOUTH := 25.0
const SIGNAL_OUT := 2.6
const SIGNAL_DWARF_OUT := 2.05
const SIGNAL_NEAR := 5.0
const SIGNAL_MAST := Color("#8b9095")
const SIGNAL_HEAD := Color("#1b1c1e")
const SIGNAL_RIM := Color("#ecebe6")
const SIGNAL_GREEN := Color("#3df07a")
const SIGNAL_RED := Color("#ff3b2c")
const SIGNAL_OFF := [Color("#1f3d2a"), Color("#4a3a17"), Color("#3e1714")]


## Where the signals stand: [point, the direction of the trains it faces, the rails' height, dwarf,
## red]. Both city paths and every sector find the same list (a sector keeps its own points).
static var _signal_cache: Array = []
static var _signal_key := -1


func rail_signal_spots() -> Array:
	# The whole map's rails and platforms (a sector's file holds only its own; the index keeps
	# them all for trains.gd), found once per map: every sector's build asks for the same list.
	var whole: Dictionary = index_data if _in_sector and index_data.has("rails") else data
	var rails: Array = Trains.service_rails(whole.get("rails", []))
	if rails.is_empty():
		return []
	var key: int = rails.size() * 1000 + (whole.get("platforms", []) as Array).size()
	if key == _signal_key:
		return _signal_cache
	var spots := _find_signal_spots(rails, whole.get("platforms", []))
	_signal_key = key
	_signal_cache = spots
	return spots


func _find_signal_spots(rails: Array, platforms: Array) -> Array:
	var grid := {}
	var samples := {}   # 32 m cell -> [[point, tangent, dk]]
	for r in rails:
		var poly := _pts(r["p"])
		var dk := int(r.get("dk", -1))
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			var len := a.distance_to(b)
			if len < 0.05:
				continue
			# The segment in every 8 m cell it passes (sampled every 4 m), once per cell.
			var cells := {}
			var m := maxi(1, ceili(len / 4.0))
			for k in m + 1:
				var q := a.lerp(b, float(k) / m)
				cells[Vector2i(floori(q.x / 8.0), floori(q.y / 8.0))] = true
			for key: Vector2i in cells:
				var segs: PackedVector2Array = grid.get(key, PackedVector2Array())
				segs.append_array(PackedVector2Array([a, b]))
				grid[key] = segs
			var n := maxi(1, ceili(len / 2.0))
			for k in n:
				var sp := a.lerp(b, (k + 0.5) / n)
				var cell := Vector2i(floori(sp.x / 32.0), floori(sp.y / 32.0))
				var list: Array = samples.get(cell, [])
				list.append([sp, (b - a) / len, dk])
				samples[cell] = list
	var wanted: Array = []   # [point on the track, travel direction, dk]
	for pl in platforms:
		if float(pl.get("h", 0.0)) < 0.9:
			continue
		var poly := _pts(pl["p"])
		if poly.size() < 3:
			continue
		# The platform's axis: its longest edge.
		var axis := Vector2.ZERO
		var c := Vector2.ZERO
		for i in poly.size():
			var e := poly[(i + 1) % poly.size()] - poly[i]
			if e.length() > axis.length():
				axis = e
			c += poly[i]
		c /= poly.size()
		if axis.length() < 20.0:
			continue
		axis = axis.normalized()
		var side := Vector2(-axis.y, axis.x)
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		box = box.grow(SIGNAL_NEAR + 1.0)
		# Tracks beside it: samples within SIGNAL_NEAR of its edge, running along it, grouped by
		# their offset across it.
		var tracks: Array = []   # [offset, lo, hi, dk]
		var near: Array = []
		for cy in range(floori(box.position.y / 32.0), floori(box.end.y / 32.0) + 1):
			for cx in range(floori(box.position.x / 32.0), floori(box.end.x / 32.0) + 1):
				near.append_array(samples.get(Vector2i(cx, cy), []))
		for sm: Array in near:
			var p: Vector2 = sm[0]
			if not box.has_point(p) or absf((sm[1] as Vector2).dot(axis)) < 0.95:
				continue
			if Geometry2D.is_point_in_polygon(p, poly) or _poly_dist(poly, p) > SIGNAL_NEAR:
				continue
			var off := (p - c).dot(side)
			var u := (p - c).dot(axis)
			var hit := false
			for t: Array in tracks:
				if absf(float(t[0]) - off) < 1.2:
					t[1] = minf(t[1], u)
					t[2] = maxf(t[2], u)
					hit = true
					break
			if not hit:
				tracks.append([off, u, u, sm[2]])
		for t: Array in tracks:
			if float(t[2]) - float(t[1]) < 30.0:
				continue
			for e: float in [-1.0, 1.0]:
				var u := (float(t[2]) + SIGNAL_PAST) if e > 0.0 else (float(t[1]) - SIGNAL_PAST)
				wanted.append([c + axis * u + side * float(t[0]), axis * e, int(t[3])])
	# The tunnel mouths: each track's end there, walked back SIGNAL_MOUTH m.
	for q: Vector2 in Trains.MOUTHS:
		for r in rails:
			var poly := _pts(r["p"])
			if poly.size() < 2:
				continue
			for k: int in [0, poly.size() - 1]:
				if poly[k].distance_to(q) >= Trains.PORTAL_R:
					continue
				var path := poly.duplicate() if k == poly.size() - 1 else _reversed(poly)
				var left := SIGNAL_MOUTH
				var j := path.size() - 1
				while j > 0 and path[j].distance_to(path[j - 1]) < left:
					left -= path[j].distance_to(path[j - 1])
					j -= 1
				if j == 0:
					continue
				var dir := (path[j] - path[j - 1]).normalized()
				wanted.append([path[j] - dir * left, dir, int(r.get("dk", -1))])
	var spots: Array = []
	for w: Array in wanted:
		var d: Vector2 = w[1]
		# On the track itself (its height there, not the street's over a platform's end), and the
		# track runs on past it (no signal facing a buffer stop).
		var on: Variant = _rail_sample_near(samples, w[0], d)
		if on == null or _rail_sample_near(samples, (on[0] as Vector2) + d * 20.0, d) == null:
			continue
		var p: Vector2 = on[0]
		w[2] = on[2]
		var right := Vector2(-d.y, d.x)
		var dup := false
		for o: Array in spots:
			if (o[4] as Vector2).distance_to(p) < 6.0 and (o[1] as Vector2).dot(d) > 0.7:
				dup = true
				break
		if dup:
			continue
		# A main signal where it stands clear of every track, else a dwarf between two tracks
		# (on the right, or the left as a last resort), else none.
		var at := Vector2.INF
		var dwarf := false
		for o: float in [SIGNAL_OUT, SIGNAL_OUT + 0.6]:
			if at == Vector2.INF and not _track_within(grid, p + right * o, 2.4):
				at = p + right * o
		if at == Vector2.INF:
			dwarf = true
			for o: float in [SIGNAL_DWARF_OUT, 2.25, 1.95, -SIGNAL_DWARF_OUT, -2.25, -1.95]:
				if at == Vector2.INF and not _track_within(grid, p + right * o, 1.85):
					at = p + right * o
		if at == Vector2.INF:
			continue
		var red := fposmod(sin(p.x * 12.9898 + p.y * 78.233) * 43758.5453, 1.0) < 0.3
		spots.append([at, d, rail_height(int(w[2]), p.x, p.y), dwarf, p, red])
	return spots


## Whether any track's centre line passes within reach of p (the grid's 8 m cells round it).
func _track_within(grid: Dictionary, p: Vector2, reach: float) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var segs: PackedVector2Array = grid.get(Vector2i(floori(p.x / 8.0) + dx, floori(p.y / 8.0) + dy), PackedVector2Array())
			for i in range(0, segs.size(), 2):
				if Geometry2D.get_closest_point_to_segment(p, segs[i], segs[i + 1]).distance_to(p) < reach:
					return true
	return false


## The rail sample nearest p (within 2.5 m) running along d either way, or null.
func _rail_sample_near(samples: Dictionary, p: Vector2, d: Vector2) -> Variant:
	var best: Variant = null
	var best_d := 2.5
	for cy in range(floori((p.y - 3.0) / 32.0), floori((p.y + 3.0) / 32.0) + 1):
		for cx in range(floori((p.x - 3.0) / 32.0), floori((p.x + 3.0) / 32.0) + 1):
			for sm: Array in samples.get(Vector2i(cx, cy), []):
				var dist := (sm[0] as Vector2).distance_to(p)
				if dist < best_d and absf((sm[1] as Vector2).dot(d)) > 0.9:
					best_d = dist
					best = sm
	return best


func _reversed(poly: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(poly.size() - 1, -1, -1):
		out.append(poly[i])
	return out


func _poly_dist(poly: PackedVector2Array, p: Vector2) -> float:
	var best := INF
	for i in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		best = minf(best, q.distance_to(p))
	return best


func _build_rail_signals(st) -> void:
	for sp: Array in rail_signal_spots():
		var at: Vector2 = sp[0]
		if not _draws(at):
			continue
		var d: Vector2 = sp[1]
		var y: float = sp[2]
		var dwarf: bool = sp[3]
		var red: bool = sp[5]
		_uv2 = Vector2(0.5, -1.0)
		# Local +Z faces the trains coming (against d), +X to the track's right.
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var fwd := Vector3(-d.x, 0.0, -d.y)
		var p3 := Vector3(at.x, y, at.y)
		_box_oriented(st, p3 + Vector3(0, 0.1, 0), basis, Vector3(0.6, 0.45, 0.6), PORTAL_CONCRETE)
		var lenses: Array[float] = []
		var h0: float
		var h1: float
		if dwarf:
			h0 = 0.35
			h1 = 1.15
			lenses = [0.95, 0.55]
		else:
			h0 = 4.0
			h1 = 5.6
			_box_oriented(st, p3 + Vector3(0, 2.35, 0), basis, Vector3(0.16, 4.5, 0.16), SIGNAL_MAST)
			# The number plate on the mast (white, a black band).
			_box_oriented(st, p3 + Vector3(0, 2.6, 0) + fwd * 0.09, basis, Vector3(0.34, 0.42, 0.03), SIGNAL_RIM)
			_box_oriented(st, p3 + Vector3(0, 2.6, 0) + fwd * 0.1, basis, Vector3(0.34, 0.1, 0.03), SIGNAL_HEAD)
			lenses = [5.25, 4.8, 4.35]
			_file_mast(p3 + Vector3.UP * 0.1, 0.08)
		var mid := (h0 + h1) * 0.5
		_box_oriented(st, p3 + Vector3(0, mid, 0), basis, Vector3(0.42, h1 - h0, 0.24), SIGNAL_HEAD)
		_box_oriented(st, p3 + Vector3(0, mid, 0) + fwd * 0.13, basis, Vector3(0.66, h1 - h0 + 0.24, 0.03), SIGNAL_RIM)
		_box_oriented(st, p3 + Vector3(0, mid, 0) + fwd * 0.145, basis, Vector3(0.52, h1 - h0 + 0.1, 0.03), SIGNAL_HEAD)
		for k in lenses.size():
			# Main: green, amber, red from the top; a dwarf: green over red.
			var role := k if not dwarf else (0 if k == 0 else 2)
			var lit := (role == 2) if red else (role == 0)
			var col: Color = (SIGNAL_RED if role == 2 else SIGNAL_GREEN) if lit else SIGNAL_OFF[role]
			_uv2 = Vector2(M_LAMP_CODE, 0.0) if lit else Vector2(0.5, -1.0)
			_box_oriented(st, p3 + Vector3(0, lenses[k], 0) + fwd * 0.17, basis, Vector3(0.24, 0.24, 0.04), col)
			# A hood over each lens.
			_uv2 = Vector2(0.5, -1.0)
			_box_oriented(st, p3 + Vector3(0, lenses[k] + 0.15, 0) + fwd * 0.24, basis, Vector3(0.3, 0.04, 0.16), SIGNAL_HEAD)
	_uv2 = Vector2.ZERO


## A portal over a row of tracks ([point, normal, dir, rails' height] each, in order across): a
## lattice mast MAST_OUT beyond each outer track, two chords between them over the wires with
## verticals and diagonals, and a dropper down to each track's wire.
func _gantry(st, row: Array) -> void:
	var first: Vector2 = row[0][0]
	var last: Vector2 = row[row.size() - 1][0]
	var mid := (first + last) * 0.5
	if not _draws(mid, first.distance_to(last) * 0.5 + 8.0):  # over six tracks it is wider than SEAM_DRAW
		return
	var across := (last - first).normalized()
	var y := -INF
	for r: Array in row:
		y = maxf(y, float(r[3]))
	var legs := gantry_feet(row)
	var a := legs[0]
	var b := legs[1]
	var span := a.distance_to(b)
	var d: Vector2 = row[0][2]
	var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
	var beam_basis := Basis(Vector3.UP, atan2(-across.x, -across.y))
	var lo := y + CATENARY_H + 0.9
	var hi := y + CATENARY_H + 1.7
	for p: Vector2 in [a, b]:
		var foot := minf(rail_height(-1, p.x, p.y), y)
		_box_oriented(st, Vector3(p.x, (foot - 0.3 + hi + 0.2) * 0.5, p.y), basis, Vector3(0.45, hi + 0.5 - foot, 0.45), MAST_COL)
		_file_mast(Vector3(p.x, foot - 0.3, p.y), 0.225)
		_box_oriented(st, Vector3(p.x, foot + 0.15, p.y), basis, Vector3(0.9, 0.5, 0.9), PORTAL_CONCRETE)
	var c := (a + b) * 0.5
	for h: float in [lo, hi]:
		_box_oriented(st, Vector3(c.x, h, c.y), beam_basis, Vector3(0.14, 0.14, span), MAST_COL.darkened(0.1))
	# The lattice: a vertical every ~1.6 m, a diagonal in every other bay.
	var bays := maxi(2, roundi(span / 1.6))
	for k in bays + 1:
		var p := a.lerp(b, float(k) / bays)
		_box_oriented(st, Vector3(p.x, (lo + hi) * 0.5, p.y), beam_basis, Vector3(0.07, hi - lo, 0.07), MAST_COL.darkened(0.1))
		if k < bays and k % 2 == 0:
			var q := a.lerp(b, float(k + 1) / bays)
			var m := (p + q) * 0.5
			var len := sqrt(p.distance_squared_to(q) + (hi - lo) * (hi - lo))
			var tilt := Basis(Vector3.UP, atan2(-across.x, -across.y)) * Basis(Vector3.RIGHT, atan2(hi - lo, p.distance_to(q)))
			_box_oriented(st, Vector3(m.x, (lo + hi) * 0.5, m.y), tilt, Vector3(0.06, 0.06, len), MAST_COL.darkened(0.1))
	for r: Array in row:
		var p: Vector2 = r[0]
		var wy := float(r[3]) + CATENARY_H
		_box_oriented(st, Vector3(p.x, (wy + lo) * 0.5, p.y), basis, Vector3(0.05, lo - wy, 0.05), WIRE_COL)
		_box_oriented(st, Vector3(p.x, wy + 0.15, p.y), basis, Vector3(0.06, 0.06, 1.4), WIRE_COL)


func _track_near(grid: Dictionary, p: Vector2, reach: float) -> bool:
	var segs: PackedVector2Array = grid.get(Vector2i(floori(p.x / 8.0), floori(p.y / 8.0)), PackedVector2Array())
	for i in range(0, segs.size(), 2):
		var a := segs[i]
		var ab := segs[i + 1] - a
		var l2 := ab.length_squared()
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 0.000001 else 0.0
		if p.distance_to(a + ab * t) < reach:
			return true
	return false


## One mast `out` of the track at p (rails at height y): an H-section post, the arm back over the
## track at the wire's height and a stay above it.
func _mast(st, p: Vector2, out: Vector2, d: Vector2, y: float) -> void:
	var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
	# `out` is MAST_OUT long's multiple: longer where the foot steps past a platform (_mast_reach).
	var reach := out.length() * MAST_OUT
	var foot := p + out * MAST_OUT
	_box_oriented(st, Vector3(foot.x, y + MAST_H * 0.5 - 0.3, foot.y), basis, Vector3(0.32, MAST_H + 0.6, 0.32), MAST_COL)
	_file_mast(Vector3(foot.x, y - 0.6, foot.y), 0.16)
	var arm := basis.rotated(Vector3.UP, 0.0)
	var mid := p + out * MAST_OUT * 0.5
	var sideways := Basis(Vector3.UP, atan2(-out.x, -out.y))
	_box_oriented(st, Vector3(mid.x, y + CATENARY_H + 0.35, mid.y), sideways, Vector3(0.12, 0.12, reach + 0.4), MAST_COL.darkened(0.15))
	_box_oriented(st, Vector3(mid.x, y + CATENARY_H + 1.2, mid.y), sideways, Vector3(0.08, 0.08, reach + 0.2), MAST_COL.darkened(0.15))
	_box_oriented(st, Vector3(p.x, y + CATENARY_H + 0.2, p.y), arm, Vector3(0.06, 0.4, 0.06), WIRE_COL)


## A piece of contact wire from a to b, a flat strip `side` to each side: 10 to 12 cm wide, so that it shows
## from above. Seen from a car that is a beam over the road, so each corner carries its own way to the middle as
## UV = WIRE_UV + offset * WIRE_UV_SCALE (no other face has a UV.y near that), and the building shaders draw the
## strip thinner the nearer it is to a street lens (`thin_wire`).
const WIRE_UV := Vector2(-20.0, -9000.0)
const WIRE_UV_SCALE := 100.0


func _wire(st, a: Vector3, b: Vector3, side: Vector2) -> void:
	var off := Vector3(side.x, 0.0, side.y)
	var left := WIRE_UV - side * WIRE_UV_SCALE
	var right := WIRE_UV + side * WIRE_UV_SCALE
	_tri(st, a - off, b - off, b + off, Vector3.UP, WIRE_COL, left, left, right)
	_tri(st, a - off, b + off, a + off, Vector3.UP, WIRE_COL, left, right, right)


## Tram stops and tracks (F, 2026-11-07): Warsaw's tram overhead line (sieć trakcyjna), which the
## tracks never had. The contact wire TRAM_WIRE_H m over every tram track; where a track crosses a
## TRAM_POLE_STEP grid line (so poles stand in step on both tracks of a pair, in every sector
## alike) the tracks there are one row: a pair with room between them (a median with the poles
## down its middle, like Jerozolimskie's and Marszałkowska's) gets one pole between the tracks with
## an arm out over each; otherwise a pole on each side at the first free spot outside the tracks
## and off every road's ribbon (the median's edge, or the pavement where the tracks run in the
## street) with a span wire across, or one pole and an arm when only one side is free. Into the
## walls' surface (no draw call of its own); drive-through like the lamps. On a bridge deck the poles stand
## at the deck's height (Poniatowskiego's on its pavements, the span wires across the carriageways).
const TRAM_WIRE_H := 5.6
const TRAM_POLE_STEP := 36.0
const TRAM_POLE_H := 7.8
const TRAM_POLE_COL := Color("#5f6668")
const TRAM_ARM_COL := Color("#4b5153")
## A pole keeps this far from a track's centre line (the tram is 2.4 m wide).
const TRAM_POLE_CLEAR := 1.65
## The farthest a side pole stands from its outer track, and the longest span wire.
const TRAM_POLE_REACH := 14.0
const TRAM_SPAN_MAX := 34.0
## A side pole this near its outer track stands beside it (a median, a verge).
const TRAM_POLE_NEAR := 4.5
## Tracks this close where they cross a grid line share a row.
const TRAM_ROW_GAP := 7.0


func _build_tram_catenary(st) -> void:
	var trams: Array = data.get("trams", [])
	if trams.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	var tgrid := {}
	for t in trams:
		var poly := _pts(t["p"])
		var dk := int(t.get("dk", -1))
		var track: Dictionary = tgrid.get_or_add(dk, {})
		for i in poly.size() - 1:
			_seg_cells(track, poly[i], poly[i + 1], 0.0, 8.0, TRAM_POLE_CLEAR)
	var rgrid := {}
	for r in data.get("roads", []):
		var poly := _pts(r["p"])
		var dk := int(r.get("dk", -1))
		var road: Dictionary = rgrid.get_or_add(dk, {})
		var half := float(r.get("w", 6.0)) * 0.5
		for i in poly.size() - 1:
			_seg_cells(road, poly[i], poly[i + 1], half, 16.0, 0.3)
	var crossings := {}
	for t in trams:
		var poly := _pts(t["p"])
		var dk := int(t.get("dk", -1))
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			var len := a.distance_to(b)
			if len < 0.05:
				continue
			var d := (b - a) / len
			var n := Vector2(-d.y, d.x)
			var pieces := maxi(1, ceili(len / 10.0))
			for k in pieces:
				var p0 := a.lerp(b, float(k) / pieces)
				var p1 := a.lerp(b, float(k + 1) / pieces)
				if not _draws((p0 + p1) * 0.5):
					continue
				var y0 := deck_height(dk, p0.x, p0.y) + TRAM_WIRE_H
				var y1 := deck_height(dk, p1.x, p1.y) + TRAM_WIRE_H
				_wire(st, Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), n * 0.06)
			var axis := 0 if absf(d.x) >= absf(d.y) else 1
			var u0 := a[axis]
			var u1 := b[axis]
			for g in range(ceili(minf(u0, u1) / TRAM_POLE_STEP), floori(maxf(u0, u1) / TRAM_POLE_STEP) + 1):
				var f := (g * TRAM_POLE_STEP - u0) / (u1 - u0) if absf(u1 - u0) > 0.001 else 0.0
				var p := a.lerp(b, clampf(f, 0.0, 1.0))
				var key := Vector3i(axis, g, dk)
				var list: Array = crossings.get(key, [])
				list.append([p, d, deck_height(dk, p.x, p.y), dk])
				crossings[key] = list
	for key: Vector3i in crossings:
		var list: Array = crossings[key]
		var along := 1 - key.x
		list.sort_custom(func(l: Array, r: Array) -> bool: return (l[0] as Vector2)[along] < (r[0] as Vector2)[along])
		var row: Array = []
		for k in list.size() + 1:
			if k < list.size() and (row.is_empty() or (list[k][0] as Vector2).distance_to(row[row.size() - 1][0]) < TRAM_ROW_GAP):
				row.append(list[k])
				continue
			if not row.is_empty():
				_tram_pole_row(st, row, tgrid[key.z], rgrid.get(key.z, {}))
			row = [] if k >= list.size() else [list[k]]
	_uv2 = Vector2.ZERO


## Adds segment a-b (with a payload `half`: a road's half width) to every `cell` m cell its box,
## grown by `half`, touches: flat [a, b, Vector2(half, 0)] triples.
func _seg_cells(grid: Dictionary, a: Vector2, b: Vector2, half: float, cell: float, pad := 0.0) -> void:
	var box := Rect2(a, Vector2.ZERO).expand(b).grow(half + pad)
	for cz in range(floori(box.position.y / cell), floori(box.end.y / cell) + 1):
		for cx in range(floori(box.position.x / cell), floori(box.end.x / cell) + 1):
			var key := Vector2i(cx, cz)
			var segs: PackedVector2Array = grid.get(key, PackedVector2Array())
			segs.append_array(PackedVector2Array([a, b, Vector2(half, 0.0)]))
			grid[key] = segs


## Whether p is within `reach` (+ each segment's own half width) of a segment in `grid`.
func _seg_near(grid: Dictionary, p: Vector2, reach: float, cell: float) -> bool:
	var segs: PackedVector2Array = grid.get(Vector2i(floori(p.x / cell), floori(p.y / cell)), PackedVector2Array())
	for i in range(0, segs.size(), 3):
		var a := segs[i]
		var ab := segs[i + 1] - a
		var l2 := ab.length_squared()
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 0.000001 else 0.0
		if p.distance_to(a + ab * t) < reach + segs[i + 2].x:
			return true
	return false


## Where a tram pole may stand: clear of every track, off every road's asphalt and not through a stop's
## shelter (Aleje Jerozolimskie by Centralna: the pole came out of the roof).
func _tram_pole_free(p: Vector2, tgrid: Dictionary, rgrid: Dictionary) -> bool:
	var list: Array = data.get("shelters", [])
	for i in range(0, list.size() - 2, 3):
		var d := p - Vector2(list[i], list[i + 1])
		if absf(d.x) < 4.0 and absf(d.y) < 4.0 and SHELTER_FOOTPRINT.grow(0.4).has_point(d.rotated(float(list[i + 2]))):
			return false
	return not _seg_near(tgrid, p, TRAM_POLE_CLEAR, 8.0) and not _seg_near(rgrid, p, 0.3, 16.0)


## A viaduct's catenary can stand on its platform, deck or joint. The street below is a
## separate pole layout, even where its lanes or tracks cross in plan.
func _tram_pole_foot(p: Vector2, dk: int, rails: float) -> float:
	if dk < 0:
		return terrain_height(p.x, p.y)
	var top := platform_top(p.x, p.y, true, dk)
	if not is_nan(top):
		return top
	var hit := _platform_deck_edge(Vector2i(dk, 0), p)
	if hit.w <= -0.15:
		return hit.z
	if _other_piece_at(-1, dk, p):
		return deck_height(dk, p.x, p.y)
	var seam := _seam_at(p.x, p.y, rails + 1.2)
	return seam if hit.w < SEAM_REACH and absf(seam - rails) <= 1.2 else NAN


## One row of tracks crossing a grid line ([point, dir, rails' height, deck] each, in order across).
func _tram_pole_row(st, row: Array, tgrid: Dictionary, rgrid: Dictionary) -> void:
	if row.size() > 4:
		return  # a junction's fan of curves: its wires hang from the rows before and after
	var first: Vector2 = row[0][0]
	var last: Vector2 = row[row.size() - 1][0]
	var mid := (first + last) * 0.5
	if not _draws(mid):
		return
	var d: Vector2 = row[0][1]
	for r: Array in row:
		if absf((r[1] as Vector2).dot(d)) < 0.9:
			return  # tracks crossing at an angle (a junction): no pole in the middle of it
	var y := -INF
	var dk := int(row[0][3])
	for r: Array in row:
		y = maxf(y, float(r[2]))
	var across := Vector2(-d.y, d.x)
	if row.size() >= 2:
		across = (last - first).normalized()
	var wire := y + TRAM_WIRE_H
	# A pair with room between: one pole in the middle, an arm out over each track.
	var mid_foot := _tram_pole_foot(mid, dk, y)
	if row.size() == 2 and first.distance_to(last) >= 2.0 * TRAM_POLE_CLEAR and not is_nan(mid_foot) and _tram_pole_free(mid, tgrid, rgrid):
		_tram_pole(st, mid, mid_foot, wire)
		_tram_arm(st, first - across * 0.4, last + across * 0.4, wire + 0.55)
		for r: Array in row:
			var q: Vector2 = r[0]
			_tram_arm(st, q, q, wire + 0.55, 0.55)
		return
	var sides: Array = []
	for s: Array in [[first, -1.0], [last, 1.0]]:
		var found := Vector2.INF
		var off := TRAM_POLE_CLEAR + 0.4
		while off <= TRAM_POLE_REACH:
			var p: Vector2 = (s[0] as Vector2) + across * float(s[1]) * off
			if _tram_pole_free(p, tgrid, rgrid) and not is_nan(_tram_pole_foot(p, dk, y)):
				found = p
				break
			off += 0.5
		sides.append(found)
	var a: Vector2 = sides[0]
	var b: Vector2 = sides[1]
	# A pole beside its track (on the median) wins over one across a carriageway: the span wire
	# crosses the road only where the tracks run in it (no free spot near either side).
	var near_a := a != Vector2.INF and a.distance_to(first) <= TRAM_POLE_NEAR
	var near_b := b != Vector2.INF and b.distance_to(last) <= TRAM_POLE_NEAR

	if near_a and not near_b:
		b = Vector2.INF
	elif near_b and not near_a:
		a = Vector2.INF
	if a != Vector2.INF and b != Vector2.INF and a.distance_to(b) <= TRAM_SPAN_MAX:
		_tram_pole(st, a, _tram_pole_foot(a, dk, y), wire)
		_tram_pole(st, b, _tram_pole_foot(b, dk, y), wire)
		# Flat like the contact wire: a box here is a beam across the picture when the lens behind the car is at its height.
		_wire(st, Vector3(a.x, wire + 0.7, a.y), Vector3(b.x, wire + 0.7, b.y), (b - a).normalized().orthogonal() * 0.025)
		for r: Array in row:
			var q: Vector2 = r[0]
			_tram_arm(st, q, q, wire + 0.7, 0.7)
		return
	var pole := a if a != Vector2.INF else b
	if pole == Vector2.INF:
		return
	var far := last if pole == a else first
	if pole.distance_to(far) > TRAM_POLE_REACH:
		return
	_tram_pole(st, pole, _tram_pole_foot(pole, dk, y), wire)
	_tram_arm(st, pole, far + (far - pole).normalized() * 0.4, wire + 0.55)
	for r: Array in row:
		var q: Vector2 = r[0]
		_tram_arm(st, q, q, wire + 0.55, 0.55)


## A tubular steel tram pole at p, from `foot` to a little over the wire, on a concrete footing.
func _tram_pole(st, p: Vector2, foot: float, wire: float) -> void:
	var top := maxf(foot + TRAM_POLE_H, wire + 1.2)
	_box_oriented(st, Vector3(p.x, (foot - 0.3 + top) * 0.5, p.y), Basis(), Vector3(0.24, top - foot + 0.3, 0.24), TRAM_POLE_COL)
	_file_mast(Vector3(p.x, foot - 0.3, p.y), 0.12)
	_box_oriented(st, Vector3(p.x, foot + 0.12, p.y), Basis(), Vector3(0.42, 0.24, 0.42), PORTAL_CONCRETE)


## A horizontal arm from a to b at height h, `size` m thick; a == b makes a dropper
## from h down `size` m (to the wire).
func _tram_arm(st, a: Vector2, b: Vector2, h: float, size := 0.1) -> void:
	if a.distance_to(b) < 0.01:
		# Two crossed strips that thin with the wires they hold, or they hang in the air alone near the lens.
		var down := Vector3(0.0, -size, 0.0)
		for side: Vector2 in [Vector2(0.025, 0.0), Vector2(0.0, 0.025)]:
			_wire(st, Vector3(a.x, h, a.y), Vector3(a.x, h, a.y) + down, side)
		return
	var dir := (b - a).normalized()
	var c := (a + b) * 0.5
	_box_oriented(st, Vector3(c.x, h, c.y), Basis(Vector3.UP, atan2(-dir.x, -dir.y)), Vector3(size, size, a.distance_to(b)),
			TRAM_ARM_COL)


## Railway L4 (Mac photo check 2026-11-01): Most Średnicowy, the cross-city line's bridge over
## the Vistula. The real one is steel arch-truss spans (a shallow arch for the bottom chord,
## verticals and diagonals under the deck) on a few massive stone piers; the bake gives it the
## rows of thin piers every road bridge gets. Over the river and the Praga floodplain those are
## skipped (`_srednicowy_skips`) and this draws granite piers with cutwaters and the trusses
## between them, in the walls surface (no new draw calls). Found from the deck piece that starts
## at MS_A; a bake without it keeps the thin piers.
const MS_A := Vector2(746.8, -389.1)
## Along the bridge from MS_A: the stone piers (the bake's pier rows at 96, 172 ... 476 m).
const MS_PIERS: Array[float] = [96.0, 172.0, 248.0, 324.0, 400.0, 476.0]
## Across it (from MS_A's track, + towards the north-east side): the four truss planes, two per
## pair of tracks, and the piers' sides.
const MS_TRUSS: Array[float] = [-10.9, -3.5, -1.3, 5.7]
const MS_SIDE := Vector2(-13.0, 7.8)
const MS_HALF := 3.5        ## half a pier's thickness along the bridge
const MS_DEPTH_END := 8.0   ## truss depth over a pier (the arch's springing)
const MS_DEPTH_MID := 2.4   ## and at mid-span (the arch's crown)
const MS_PANELS := 10
const MS_STEEL := Color("#58625d")
const MS_STONE := Color("#a59d90")


## The bridge's frame [origin, along, across, deck group], or [] when the bake has no such deck.
func _srednicowy_frame() -> Array:
	for d: Dictionary in _decks:
		if d["k"] != "rail":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(MS_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			var u := (pts[pts.size() - 1] - pts[0]).normalized()
			return [pts[0], u, Vector2(-u.y, u.x), int(d["g"])]
	return []


## True for a bake pier the stone piers and trusses replace.
func _srednicowy_skips(f: Array, c: Vector2) -> bool:
	if f.is_empty():
		return false
	var q: Vector2 = c - f[0]
	var s: float = q.dot(f[1])
	var t: float = q.dot(f[2])
	return s > MS_PIERS[0] - 20.0 and s < MS_PIERS[MS_PIERS.size() - 1] + 20.0 and t > MS_SIDE.x - 2.0 and t < MS_SIDE.y + 2.0


func _build_srednicowy(st) -> void:
	var f := _srednicowy_frame()
	if f.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	var g: int = f[3]
	var u3 := Vector3(u.x, 0.0, u.y)
	var n3 := Vector3(n.x, 0.0, n.y)
	var mid_t := (MS_SIDE.x + MS_SIDE.y) * 0.5
	for s: float in MS_PIERS:
		var c := o + u * s + n * mid_t
		if not _draws(c):
			continue
		var top := deck_height(g, c.x, c.y) - 1.4 - MS_DEPTH_END - 0.45
		_ms_pier(st, o, u, n, s, top)
	for k in MS_PIERS.size() - 1:
		var s0: float = MS_PIERS[k] + MS_HALF
		var s1: float = MS_PIERS[k + 1] - MS_HALF
		for t: float in MS_TRUSS:
			var tops: Array[Vector3] = []
			var bots: Array[Vector3] = []
			for i in MS_PANELS + 1:
				var a := float(i) / MS_PANELS
				var p := o + u * lerpf(s0, s1, a) + n * t
				var yt := deck_height(g, p.x, p.y) - 1.4
				var depth := MS_DEPTH_MID + (MS_DEPTH_END - MS_DEPTH_MID) * pow(2.0 * a - 1.0, 2.0)
				tops.append(Vector3(p.x, yt, p.y))
				bots.append(Vector3(p.x, yt - depth, p.y))
			for i in MS_PANELS:
				var m := (tops[i] + bots[i + 1]) * 0.5
				if not _draws(Vector2(m.x, m.z)):
					continue  # the sector holding the panel's middle draws it
				_ms_strut(st, tops[i] + Vector3.DOWN * 0.4, tops[i + 1] + Vector3.DOWN * 0.4, 0.6, 0.8, n3)
				_ms_strut(st, bots[i], bots[i + 1], 0.7, 0.9, n3)
				if i > 0:
					_ms_strut(st, bots[i], tops[i], 0.45, 0.45, n3)
				# Diagonals falling towards mid-span, as in a Pratt truss.
				if i * 2 < MS_PANELS:
					_ms_strut(st, tops[i], bots[i + 1], 0.35, 0.35, n3)
				else:
					_ms_strut(st, bots[i], tops[i + 1], 0.35, 0.35, n3)
			# The end posts over the piers.
			for i in [0, MS_PANELS]:
				var e: Vector3 = bots[i]
				if _draws(Vector2(e.x, e.z)):
					_ms_strut(st, bots[i] + Vector3.DOWN * 0.45, tops[i], 0.7, 0.7, n3)
		# Cross beams between each pair's two planes at the bottom chord, every other panel point.
		for pair in [[MS_TRUSS[0], MS_TRUSS[1]], [MS_TRUSS[2], MS_TRUSS[3]]]:
			for i in range(1, MS_PANELS, 2):
				var a := float(i) / MS_PANELS
				var s := lerpf(s0, s1, a)
				var p0 := o + u * s + n * float(pair[0])
				var p1 := o + u * s + n * float(pair[1])
				var pm := (p0 + p1) * 0.5
				if not _draws(pm):
					continue
				var depth := MS_DEPTH_MID + (MS_DEPTH_END - MS_DEPTH_MID) * pow(2.0 * a - 1.0, 2.0)
				var y := deck_height(g, pm.x, pm.y) - 1.4 - depth
				_ms_strut(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), 0.4, 0.5, u3)
	_uv2 = Vector2.ZERO


## A steel member from a to b, w wide (along `side`, horizontal) and h deep.
func _ms_strut(st, a: Vector3, b: Vector3, w: float, h: float, side: Vector3) -> void:
	var z := b - a
	var length := z.length()
	if length < 0.05:
		return
	z /= length
	var x := (side - z * side.dot(z)).normalized()
	var basis := Basis(x, z.cross(x), z)
	_box_oriented(st, (a + b) * 0.5, basis, Vector3(w, h, length), MS_STEEL)


## One granite pier at s along the bridge, from below the ground to `top`: a long block across
## the bridge's whole width with a pointed cutwater at each end, a paler cap, solid for the car.
func _ms_pier(st, o: Vector2, u: Vector2, n: Vector2, s: float, top: float) -> void:
	var local := [Vector2(-MS_HALF, MS_SIDE.x), Vector2(0.0, MS_SIDE.x - 2.5), Vector2(MS_HALF, MS_SIDE.x),
			Vector2(MS_HALF, MS_SIDE.y), Vector2(0.0, MS_SIDE.y + 2.5), Vector2(-MS_HALF, MS_SIDE.y)]
	var c := o + u * s + n * (MS_SIDE.x + MS_SIDE.y) * 0.5
	var ground := INF
	var poly := PackedVector2Array()
	var cap := PackedVector2Array()
	for q: Vector2 in local:
		var p := o + u * (s + q.x) + n * q.y
		poly.append(p)
		cap.append(p + (p - c).normalized() * 0.45)
		ground = minf(ground, terrain_height(p.x, p.y))
	var y0 := ground - 1.5
	var y1 := top - 0.7
	for ring in [[poly, y0, y1, MS_STONE], [cap, y1, top, MS_STONE.lightened(0.12)]]:
		var pts: PackedVector2Array = ring[0]
		var lo: float = ring[1]
		var hi: float = ring[2]
		var col: Color = ring[3]
		for i in pts.size():
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			var e := (b - a).normalized()
			var nn := Vector2(e.y, -e.x)
			if nn.dot((a + b) * 0.5 - c) < 0.0:
				nn = -nn
			# Courses: the shaft in bands a shade apart every 1.2 m, as dressed stone reads.
			var y := lo
			var band := 0
			while y < hi - 0.01:
				var y2 := minf(y + 1.2, hi) if pts == poly else hi
				var shade := col.darkened(0.06) if band % 2 == 1 else col
				_quad(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y2, b.y), Vector3(a.x, y2, a.y),
						Vector3(nn.x, 0.0, nn.y), shade)
				y = y2
				band += 1
		_fill(st, pts, hi, col.lightened(0.05))
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_solid(&"pier", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, top, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])


## Most Śląsko-Dąbrowski's river spans (F's photos SD-1..SD-4, 2026-11-07). The 1949 bridge lies
## on the stone piers of the Kierbedź bridge (1864): six steel spans of plate girders, their
## bottom flanges arched (deep over the piers, shallow at mid-span), grey-green under a deck whose
## edge is painted red, and a red railing of plain vertical bars. The bake gives it the rows of
## thin piers every road bridge gets; between the two land supports it keeps (SD_ENDS) those are
## skipped (`_slasko_skips`) and this draws the stone piers, the girders and the railing in the
## walls surface (no new draw calls). The piers stand on the rubble islands OpenStreetMap maps
## round two of them (s ~247 and ~317), every ~70 m; their exact places are estimates.
## Along the bridge from SD_A (its Praga end): the land supports kept, and the stone piers.
const SD_ENDS := Vector2(24.0, 476.0)
const SD_PIERS: Array[float] = [107.0, 177.0, 247.0, 317.0, 387.0]
## Across it from the carriageway's axis (+ north, downstream): the girder webs.
const SD_GIRDERS: Array[float] = [-9.4, -6.7, -4.0, -1.3, 1.3, 4.0, 6.7, 9.2]
const SD_SIDE := 12.5         ## the pier's straight sides end here; the cutwaters run past them
const SD_NOSE := 4.5          ## a cutwater's length past the side
const SD_HALF := 2.4          ## half a pier's thickness along the bridge
const SD_SLAB := 1.38         ## the slab's underside under the road (map_builder's deck slab)
const SD_DEPTH_PIER := 5.2    ## girder depth over a stone pier
const SD_DEPTH_END := 1.4     ## over a land support
const SD_DEPTH_MID := 1.5     ## and at mid-span
const SD_PANELS := 12
const SD_RAIL_STEP := 0.6
const SD_STEEL := Color("#6f7a74")
const SD_STONE := Color("#a39d92")
const SD_RED := Color("#9b2d2b")


## The bridge's frame [origin at SD_A on the carriageway's axis, along, across, deck group], or []
## when the bake has no such deck.
func _slasko_frame() -> Array:
	for d: Dictionary in _decks:
		if d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(SD_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			var u := (pts[pts.size() - 1] - pts[0]).normalized()
			return [pts[0], u, Vector2(-u.y, u.x), int(d["g"])]
	return []


## True for a bake pier the stone piers and plate girders replace.
func _slasko_skips(f: Array, c: Vector2) -> bool:
	if f.is_empty():
		return false
	var q: Vector2 = c - f[0]
	var s: float = q.dot(f[1])
	return s > SD_ENDS.x + 4.0 and s < SD_ENDS.y - 4.0 and absf(q.dot(f[2])) < SD_SIDE + SD_NOSE


func _build_slasko(st) -> void:
	var f := _slasko_frame()
	if f.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	var g: int = f[3]
	var u3 := Vector3(u.x, 0.0, u.y)
	var n3 := Vector3(n.x, 0.0, n.y)
	for s: float in SD_PIERS:
		var c := o + u * s
		if not _draws(c):
			continue
		var top := INF
		for t: float in SD_GIRDERS:
			var p := o + u * s + n * t
			top = minf(top, deck_height(g, p.x, p.y) - SD_SLAB - SD_DEPTH_PIER - 0.3)
		_sd_pier(st, o, u, n, s, top)
	# The spans: from a land support or a pier's face to the next.
	var stops: Array[float] = [SD_ENDS.x + 0.8]
	var deep: Array[float] = [SD_DEPTH_END]
	for s: float in SD_PIERS:
		stops.append_array([s - SD_HALF, s + SD_HALF])
		deep.append_array([SD_DEPTH_PIER, SD_DEPTH_PIER])
	stops.append(SD_ENDS.y - 0.8)
	deep.append(SD_DEPTH_END)
	for k in range(0, stops.size(), 2):
		var s0: float = stops[k]
		var s1: float = stops[k + 1]
		for t: float in SD_GIRDERS:
			var tops: Array[Vector3] = []
			var bots: Array[Vector3] = []
			for i in SD_PANELS + 1:
				var a := float(i) / SD_PANELS
				var p := o + u * lerpf(s0, s1, a) + n * t
				var yt := deck_height(g, p.x, p.y) - SD_SLAB
				var e: float = deep[k] if a < 0.5 else deep[k + 1]
				var depth := SD_DEPTH_MID + (e - SD_DEPTH_MID) * pow(2.0 * a - 1.0, 2.0)
				tops.append(Vector3(p.x, yt, p.y))
				bots.append(Vector3(p.x, yt - depth, p.y))
			for i in SD_PANELS:
				var m := (tops[i] + bots[i + 1]) * 0.5
				if not _draws(Vector2(m.x, m.z)):
					continue  # the sector holding the panel's middle draws it
				# The web, both faces; the bottom flange; a stiffener at each panel point.
				for sgn: float in [1.0, -1.0]:
					var w: Vector3 = n3 * 0.06 * sgn
					_lz_quad(st, tops[i] + w, tops[i + 1] + w, bots[i + 1] + w, bots[i] + w, n3 * sgn, SD_STEEL)
				_pn_strut(st, bots[i], bots[i + 1], 0.6, 0.25, n3, SD_STEEL.darkened(0.12))
				if i > 0:
					_pn_strut(st, bots[i], tops[i], 0.32, 0.14, n3, SD_STEEL.darkened(0.06))
		# Cross frames between neighbouring girders, at the third points.
		for j in SD_GIRDERS.size() - 1:
			for a: float in [1.0 / 3.0, 2.0 / 3.0]:
				var s := lerpf(s0, s1, a)
				var p0 := o + u * s + n * SD_GIRDERS[j]
				var p1 := o + u * s + n * SD_GIRDERS[j + 1]
				var pm := (p0 + p1) * 0.5
				if not _draws(pm):
					continue
				var y := deck_height(g, pm.x, pm.y) - SD_SLAB - SD_DEPTH_MID * 0.6
				_pn_strut(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), 0.25, 0.3, u3, SD_STEEL.darkened(0.1))
	_sd_edges(st, o, u, n, g)
	_uv2 = Vector2.ZERO


## Along both walks' outer edges: the deck's edge painted grey below and red at the top, and the
## red railing of vertical bars on the parapet (photo SD-4).
func _sd_edges(st, o: Vector2, u: Vector2, n: Vector2, g: int) -> void:
	for d: Dictionary in _decks:
		if d["k"] != "path" or int(d["g"]) != g:
			continue
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		var reach := float(d["l"]) + 0.2  # the slab's outer edge (map_builder's deck slab)
		var side := signf((pts[0] - o).dot(n))
		var carry := 0.0  # metres since the last bar
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var dir := (b - a) / length
			var out := Vector2(-dir.y, dir.x)
			if out.dot(n) * side < 0.0:
				out = -out
			var out3 := Vector3(out.x, 0.0, out.y)
			var p0 := a + out * (reach + 0.04)
			var p1 := b + out * (reach + 0.04)
			var pm := (p0 + p1) * 0.5
			var sm := (pm - o).dot(u)
			if sm < SD_ENDS.x - 18.0 or sm > SD_ENDS.y + 30.0:
				carry += length
				continue
			if not _draws(pm):
				carry += length
				continue
			var y0 := hs[i] - 0.08
			var y1 := hs[i + 1] - 0.08
			_quad(st, Vector3(p0.x, y0 - 1.32, p0.y), Vector3(p1.x, y1 - 1.32, p1.y), Vector3(p1.x, y1 - 0.15, p1.y),
					Vector3(p0.x, y0 - 0.15, p0.y), out3, SD_STEEL.lightened(0.05))
			_quad(st, Vector3(p0.x, y0 - 0.15, p0.y), Vector3(p1.x, y1 - 0.15, p1.y), Vector3(p1.x, y1 + 0.56, p1.y),
					Vector3(p0.x, y0 + 0.56, p0.y), out3, SD_RED)
			# The railing on the parapet's top: a top rail, and the bars.
			var r0 := a + out * (reach - 0.15)
			var r1 := b + out * (reach - 0.15)
			_pn_strut(st, Vector3(r0.x, y0 + 1.3, r0.y), Vector3(r1.x, y1 + 1.3, r1.y), 0.08, 0.07, out3, SD_RED)
			var at := SD_RAIL_STEP - carry
			while at < length:
				var q := r0.lerp(r1, at / length)
				var y := lerpf(y0, y1, at / length)
				var w := Vector2(dir.x, dir.y) * 0.03
				for sgn: float in [1.0, -1.0]:
					var f: Vector2 = out * 0.03 * sgn
					_lz_quad(st, Vector3(q.x - w.x + f.x, y + 0.55, q.y - w.y + f.y), Vector3(q.x + w.x + f.x, y + 0.55, q.y + w.y + f.y),
							Vector3(q.x + w.x + f.x, y + 1.27, q.y + w.y + f.y), Vector3(q.x - w.x + f.x, y + 1.27, q.y - w.y + f.y),
							out3 * sgn, SD_RED.darkened(0.1))
				at += SD_RAIL_STEP
			carry = length - (at - SD_RAIL_STEP)


## One stone pier at s along the bridge (photos SD-1, SD-2): a block across the whole deck in
## dressed courses with a cutwater at each end whose top slopes down to its point, a paler cap,
## solid for the car.
func _sd_pier(st, o: Vector2, u: Vector2, n: Vector2, s: float, top: float) -> void:
	var c := o + u * s
	var ground := INF
	var at := func(q: Vector2) -> Vector2: return o + u * (s + q.x) + n * q.y
	var shaft := PackedVector2Array([at.call(Vector2(-SD_HALF, -SD_SIDE)), at.call(Vector2(SD_HALF, -SD_SIDE)),
			at.call(Vector2(SD_HALF, SD_SIDE)), at.call(Vector2(-SD_HALF, SD_SIDE))])
	var tips: Array[Vector2] = [at.call(Vector2(0.0, -SD_SIDE - SD_NOSE)), at.call(Vector2(0.0, SD_SIDE + SD_NOSE))]
	for p in shaft:
		ground = minf(ground, terrain_height(p.x, p.y))
	for p in tips:
		ground = minf(ground, terrain_height(p.x, p.y))
	var y0 := ground - 1.5
	var y1 := top - 0.6
	var low := y1 - 5.0  # the cutwaters' points
	# The shaft's long faces, in courses.
	for k: Array in [[1, 2], [3, 0]]:
		var a := shaft[int(k[0])]
		var b := shaft[int(k[1])]
		var nn := ((a + b) * 0.5 - c).normalized()
		var y := y0
		var band := 0
		while y < y1 - 0.01:
			var y2 := minf(y + 1.1, y1)
			_lz_quad(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y2, b.y), Vector3(a.x, y2, a.y),
					Vector3(nn.x, 0.0, nn.y), SD_STONE.darkened(0.06) if band % 2 == 1 else SD_STONE)
			y = y2
			band += 1
	# The cutwaters: two faces each from the shaft's corners to the point, the sloped top.
	for e in 2:
		var tip := tips[e]
		var c0 := shaft[1] if e == 0 else shaft[3]
		var c1 := shaft[0] if e == 0 else shaft[2]
		for corner: Vector2 in [c0, c1]:
			var nn := ((corner + tip) * 0.5 - c).normalized()
			_lz_quad(st, Vector3(corner.x, y0, corner.y), Vector3(tip.x, y0, tip.y), Vector3(tip.x, low, tip.y),
					Vector3(corner.x, y1, corner.y), Vector3(nn.x, 0.0, nn.y), SD_STONE.darkened(0.03))
		var mid := (c0 + c1) * 0.5
		var up := Vector3((tip - mid).normalized().x * 0.6, 1.0, (tip - mid).normalized().y * 0.6).normalized()
		_lz_quad(st, Vector3(c0.x, y1, c0.y), Vector3(c1.x, y1, c1.y), Vector3(tip.x, low, tip.y), Vector3(tip.x, low, tip.y),
				up, SD_STONE.lightened(0.1))
	# The cap: a paler course over the shaft, a little proud of it.
	var cap := PackedVector2Array()
	for p in shaft:
		cap.append(p + (p - c).normalized() * 0.35)
	for i in 4:
		var a := cap[i]
		var b := cap[(i + 1) % 4]
		var nn := ((a + b) * 0.5 - c).normalized()
		_lz_quad(st, Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y),
				Vector3(nn.x, 0.0, nn.y), SD_STONE.lightened(0.12))
	_fill(st, cap, top, SD_STONE.lightened(0.15))
	var ring := PackedVector2Array([shaft[0], tips[0], shaft[1], shaft[2], tips[1], shaft[3]])
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_solid(&"pier", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, top, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])


## Most Łazienkowski's cycle bridges (F, 2026-11-07: "why does the bike path hang in the air on
## its own?"). Since 2017 two steel footbridges, one on each side, hang under the river bridge on
## brackets at the level of its steel box girders' bottom (ZDM's 2016 programme: "na wspornikach w
## poziomie dolnym skrzynek"). OpenStreetMap gives them as their own decks; the deck solver put
## them at the river's clearance, 9-12 m under the road, and tools/cycle_hang.py hangs them 4 m
## under it (F's photos LZ-1, LZ-3c). The bake built them as slabs on their own posts, so
## they floated in the air beside the bridge. Under each carriageway this draws the box girder
## (its sides from the slab's underside down to the cycle deck's level) and every LZ_BRACKET_STEP
## a bracket from the girder's foot out under the cycle deck with a strut; the cycle decks' own
## posts are left out (`_lazienkowski_skips`). Found from the cycle decks' pieces that start at
## LZ_CYCLE; the girders' colour is a placeholder until F's photos (BACKLOG "Bridges audit").
const LZ_CYCLE: Array[Vector2] = [Vector2(1971.8, 858.2), Vector2(1974.2, 883.5)]
const LZ_BOX_HALF := 3.8        ## half a box girder's width, under its carriageway's axis
const LZ_REACH := 9.0           ## a carriageway's axis this close to the cycle deck carries it
const LZ_MAX_DEPTH := 10.0      ## no girder where the cycle deck is further under the road (the ramps)
const LZ_BRACKET_STEP := 6.0
const LZ_HANG := 2.0            ## and none where the cycle deck runs this close over the ground (it lies on it)
const LZ_STEEL := Color("#7d8790")


## The cycle decks' indices in _decks (empty when the bake has none).
func _lazienkowski_cycle() -> Array[int]:
	var out: Array[int] = []
	for di in _decks.size():
		var d: Dictionary = _decks[di]
		if d["k"] != "path":
			continue
		var pts: PackedVector2Array = d["pts"]
		for a: Vector2 in LZ_CYCLE:
			if pts[0].distance_to(a) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 300.0:
				out.append(di)
	return out


## True for a bake post holding up one of the cycle decks (not the bridge's own piers).
func _lazienkowski_skips(cycle: Array[int], p: Dictionary) -> bool:
	var c := Vector2(float(p["c"][0]), float(p["c"][1]))
	var top := float(p["y"][1])
	for di in cycle:
		var d: Dictionary = _decks[di]
		if not (d["box"] as Rect2).has_point(c):
			continue
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		for i in pts.size() - 1:
			var ab := pts[i + 1] - pts[i]
			var t := clampf((c - pts[i]).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
			if c.distance_to(pts[i] + ab * t) < float(d["l"]) + 1.5 and top < lerpf(hs[i], hs[i + 1], t) + 0.5:
				return true
	return false


## The nearest carriageway over `p` that stands higher than `y` + 3 m: [axis point, road height,
## signed distance of p from the axis (+ to the axis's right)], or [] when none is within LZ_REACH.
func _lz_carriageway(p: Vector2, y: float) -> Array:
	var best := LZ_REACH
	var out: Array = []
	for d: Dictionary in _decks:
		if d["k"] != "road" or not (d["box"] as Rect2).grow(LZ_REACH).has_point(p):
			continue
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		for i in pts.size() - 1:
			var ab := pts[i + 1] - pts[i]
			var len2 := ab.length_squared()
			if len2 < 0.0001:
				continue
			var t := clampf((p - pts[i]).dot(ab) / len2, 0.0, 1.0)
			var q := pts[i] + ab * t
			var dist := p.distance_to(q)
			var h := lerpf(hs[i], hs[i + 1], t)
			if dist < best and h > y + 3.0:
				best = dist
				var dir := ab / sqrt(len2)
				out = [q, h, (p - q).dot(Vector2(-dir.y, dir.x))]
	return out


## A steel member from a to b, w by w across.
func _lz_member(st, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var z := b - a
	var length := z.length()
	if length < 0.01:
		return
	z /= length
	var x := Vector3.UP.cross(z)
	if x.length() < 0.01:
		x = Vector3.RIGHT
	x = x.normalized()
	_box_oriented(st, (a + b) * 0.5, Basis(x, z.cross(x), z), Vector3(w, w, length), col)


## A quad wound to face `n` whichever way round its corners come (the map's winding: the cross
## of its first two edges points away from n), so both cycle bridges' girders face out.
func _lz_quad(st, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		_quad(st, a, d, c, b, n, col)
	else:
		_quad(st, a, b, c, d, n, col)


func _build_lazienkowski(st) -> void:
	var cycle := _lazienkowski_cycle()
	if cycle.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	for di in cycle:
		var d: Dictionary = _decks[di]
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		var half := float(d["l"])
		var next := 0.0
		var s := 0.0
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var mid := (a + b) * 0.5
			var ca := _lz_carriageway(a, hs[i])
			var cb := _lz_carriageway(b, hs[i + 1])
			if ca.is_empty() or cb.is_empty() or not _draws(mid):
				s += length
				continue
			var ra: float = ca[1]
			var rb: float = cb[1]
			if ra - hs[i] > LZ_MAX_DEPTH or rb - hs[i + 1] > LZ_MAX_DEPTH \
					or hs[i] - terrain_height(a.x, a.y) < LZ_HANG or hs[i + 1] - terrain_height(b.x, b.y) < LZ_HANG:
				s += length
				continue
			# The girder: its axis under the carriageway's, its sides towards and away from the
			# cycle deck, from the slab's underside to just under the cycle deck, and its bottom.
			var side := signf(float(ca[2]))
			var qa: Vector2 = ca[0]
			var qb: Vector2 = cb[0]
			var out := (a - qa).normalized()
			var ta := ra - 1.4
			var tb := rb - 1.4
			var ba := hs[i] - 0.45
			var bb := hs[i + 1] - 0.45
			for k in [-1.0, 1.0]:
				var fa: Vector2 = qa + out * LZ_BOX_HALF * k
				var fb: Vector2 = qb + out * LZ_BOX_HALF * k
				var n := Vector3(out.x * k, 0.0, out.y * k)
				_lz_quad(st, Vector3(fa.x, ba, fa.y), Vector3(fb.x, bb, fb.y), Vector3(fb.x, tb, fb.y), Vector3(fa.x, ta, fa.y), n,
						LZ_STEEL if k > 0.0 else LZ_STEEL.darkened(0.12))
				# A stiffener line along the side, a third of the way down.
				var sa := lerpf(ta, ba, 0.35)
				var sb := lerpf(tb, bb, 0.35)
				var ea: Vector2 = fa + out * k * 0.06
				var eb: Vector2 = fb + out * k * 0.06
				_lz_quad(st, Vector3(ea.x, sa - 0.12, ea.y), Vector3(eb.x, sb - 0.12, eb.y), Vector3(eb.x, sb + 0.12, eb.y),
						Vector3(ea.x, sa + 0.12, ea.y), n, LZ_STEEL.lightened(0.1))
			var ia: Vector2 = qa - out * LZ_BOX_HALF
			var ib: Vector2 = qb - out * LZ_BOX_HALF
			var oa: Vector2 = qa + out * LZ_BOX_HALF
			var ob: Vector2 = qb + out * LZ_BOX_HALF
			_lz_quad(st, Vector3(ia.x, ba, ia.y), Vector3(oa.x, ba, oa.y), Vector3(ob.x, bb, ob.y), Vector3(ib.x, bb, ib.y), Vector3.DOWN,
					LZ_STEEL.darkened(0.25))
			# Brackets: a cross beam from the girder's foot out under the cycle deck to its far
			# edge, and a strut from higher up the girder down to that edge.
			while next <= s + length:
				var f := (next - s) / length
				var p := a.lerp(b, f)
				var y := lerpf(hs[i], hs[i + 1], f)
				var q := qa.lerp(qb, f)
				var foot := q + out * LZ_BOX_HALF
				var tip := p + out * (half + 0.3)
				var yr := lerpf(ra, rb, f) - 1.4
				_lz_member(st, Vector3(foot.x, y - 0.4, foot.y), Vector3(tip.x, y - 0.4, tip.y), 0.3, LZ_STEEL.darkened(0.1))
				_lz_member(st, Vector3(foot.x, lerpf(yr, y, 0.45), foot.y), Vector3(tip.x, y - 0.3, tip.y), 0.2, LZ_STEEL.darkened(0.1))
				next += LZ_BRACKET_STEP
			s += length
	_uv2 = Vector2.ZERO


## The river bridge's piers (F's photos LZ-1, LZ-2, 2026-11-07): under each span's end a pair of
## broad concrete columns, one under each carriageway's box girder, where the bake set rows of
## thin piers every 38 m. Along the westbound carriageway from LZ_ROAD_A (its east end); the five
## spans' ends are estimates from the photos, the river's banks and the paths under the bridge.
const LZ_ROAD_A := Vector2(1869.1, 899.4)
const LZ_PIERS: Array[float] = [-100.0, -20.8, 58.4, 137.6, 216.8, 296.0]
const LZ_COLUMNS: Array[float] = [0.0, -10.2]   ## across from that carriageway's axis (+ north)
const LZ_COLUMN := Vector2(6.4, 4.2)             ## a column's size across and along the bridge
const LZ_CONCRETE := Color("#aaa69d")


## The bridge's frame [origin, along, across, road group], or [] when the bake has no such deck.
func _lazienkowski_frame() -> Array:
	for d: Dictionary in _decks:
		if d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(LZ_ROAD_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 300.0:
			var u := (pts[pts.size() - 1] - pts[0]).normalized()
			return [pts[0], u, Vector2(-u.y, u.x), int(d["g"])]
	return []


## True for a bake pier under the carriageways that the column pairs replace.
func _lazienkowski_road_skips(f: Array, c: Vector2) -> bool:
	if f.is_empty():
		return false
	var q: Vector2 = c - f[0]
	var s: float = q.dot(f[1])
	var t: float = q.dot(f[2])
	return s > LZ_PIERS[0] - 4.0 and s < LZ_PIERS[LZ_PIERS.size() - 1] + 4.0 and t > -16.0 and t < 6.0


## The column pairs, solid for the car; each up to its box girder's bottom (just under the cycle
## decks' level, `_build_lazienkowski`), or to the slab where the cycle deck lies near the ground
## and no girder is drawn.
func _build_lazienkowski_piers(st, cycle: Array[int]) -> void:
	var f := _lazienkowski_frame()
	if f.is_empty() or cycle.is_empty():
		return
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	var g: int = f[3]
	var cg := int(_decks[cycle[0]]["g"])
	for s: float in LZ_PIERS:
		for t: float in LZ_COLUMNS:
			var c := o + u * s + n * t
			if not _draws(c):
				continue
			var ground := terrain_height(c.x, c.y)
			var road := deck_height(g, c.x, c.y)
			var bike := deck_height(cg, c.x, c.y)
			var top := bike - 0.45 if bike - ground >= LZ_HANG and road - bike <= LZ_MAX_DEPTH else road - 1.4
			_pier(st, {"c": [c.x, c.y], "d": [u.x, u.y], "s": [LZ_COLUMN.x, LZ_COLUMN.y],
					"y": [ground - 1.5, top - 0.5], "k": "pier"}, LZ_CONCRETE)
			_pier(st, {"c": [c.x, c.y], "d": [u.x, u.y], "s": [LZ_COLUMN.x + 0.5, LZ_COLUMN.y + 0.5],
					"y": [top - 0.5, top], "k": "cap"}, LZ_CONCRETE)


## Most Poniatowskiego's river spans (CITY_INVENTORY #14), from the Mac photo set (report
## docs/landmarks/photo-reports/poniatowski.md, spec docs/landmarks/specs/poniatowski.md): a
## steel deck-arch bridge, 506 m (Szyller, Marszewski and Paszkowski, 1914; the spans rebuilt
## after 1915 and 1944). The bake gives it pairs of thin concrete posts every 38 m like any road
## bridge; over the river those are skipped (`_poniatowski_skips`) and this draws the grey granite
## piers with rounded cutwaters and, between them, grey steel open-web arch ribs under the deck
## (the rib, posts and diagonal bracing up to a straight deck girder), the red fascia girder and
## the black cast-iron balustrade along both edges, and over each pier a granite pedestal with
## a cartouche standing out of the railing; in the walls surface (no new draw call).
## Found from the north carriageway's deck piece that starts at PN_A; a bake without it keeps the
## thin posts. The towers on the abutments are landmarks.gd's (`_build_towers`).
const PN_A := Vector2(939.4, -132.6)
## From PN_A to the bridge's frame: along it back to the west towers' line, across to its axis.
const PN_BACK := 8.9
const PN_AXIS := -6.67
## Along the bridge from the west towers' line (the east towers stand at 515.6 m): the abutments'
## river faces (the stone walls the bake seats there) and the river piers. The report reads three
## pier centres off the orthophoto, (1036, -171), (1106, -195), (1178, -219), and estimates two
## more on the east floodplain every ~72 m in x, (1250, -243), (1322, -267); the gravel rubble
## OpenStreetMap maps round piers (s 163-195, 252-276) and the terrain grid's ridges (s 178, 265)
## agree. F's look check (2026-11-03): the bridge has 8 spans, so 7 piers. The Mac's check of photos
## 22 and 1 and the ortho (/mnt/project-files/poniatowski_piers.md) found the west-bank pier at the
## waterline under a coat-of-arms pedestal, about (985, -159) ±8 m (s ~58): it stands at s 64, the
## nearest place within that clear of the bank promenade's footway and cycle path (measured with the
## piers' outline +0.4 m); the 7th on the east floodplain, about (1375, -284) ±15 m (s 467, clear).
const PN_ENDS := Vector2(6.0, 509.5)
const PN_PIERS: Array[float] = [64.0, 109.9, 183.9, 259.8, 335.7, 411.6, 467.0]
## Across the bridge from its axis (+ towards the south): the four girder planes (under the
## footways' outer edges and between the carriageways and the tram tracks) and the piers' sides.
const PN_GIRDERS: Array[float] = [-12.4, -4.6, 4.6, 12.4]
const PN_SIDE := 12.0       ## the pier's straight sides end here; the cutwaters round past them
## The deck's outer edges (the walks' outer parapets, map_builder's deck pieces: the walk's
## half width + 1.6 m), north and south: the fascia girder and the railing on them.
const PN_EDGE := Vector2(-14.7, 14.45)
const PN_RAIL_STEP := 2.4
const PN_PEDESTAL_HALF := 1.53
const PN_ARMORIAL: Array[int] = [0, 1, 5, 6]
const PN_HALF := 4.5        ## half a pier's thickness along the bridge (photo 29: ~9 m)
const PN_SLAB := 1.3        ## the deck's road surface over the girders' top chord
const PN_DEPTH_END := 7.5   ## girder depth at a pier (the arch's springing)
const PN_DEPTH_MID := 1.6   ## and at mid-span (the arch's crown)
const PN_PANELS := 12
const PN_STEEL := Color("#758690")
const PN_STONE := Color("#797a78")
const PN_FASCIA := Color("#b74c57")
const PN_IRON := Color("#1f1f22")


## The bridge's frame [origin on its axis at the west towers, along, across, deck group], or []
## when the bake has no such deck.
func _poniatowski_frame() -> Array:
	for d: Dictionary in _decks:
		if d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(PN_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			var u := (pts[pts.size() - 1] - pts[0]).normalized()
			var n := Vector2(-u.y, u.x)
			return [pts[0] - u * PN_BACK + n * PN_AXIS, u, n, int(d["g"])]
	return []


## True for a bake pier the stone piers and arch girders replace (the river part).
func _poniatowski_skips(f: Array, c: Vector2) -> bool:
	if f.is_empty():
		return false
	var q: Vector2 = c - f[0]
	var s: float = q.dot(f[1])
	var t: float = q.dot(f[2])
	return s > PN_ENDS.x and s < PN_ENDS.y and absf(t) < PN_SIDE + PN_HALF + 2.0


func _build_poniatowski(st) -> void:
	var f := _poniatowski_frame()
	if f.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	var g: int = f[3]
	var u3 := Vector3(u.x, 0.0, u.y)
	var n3 := Vector3(n.x, 0.0, n.y)
	var caps: Array[float] = []
	for s: float in PN_PIERS:
		var c := o + u * s
		var top := INF
		for t: float in PN_GIRDERS:
			var p := o + u * s + n * t
			top = minf(top, deck_height(g, p.x, p.y) - PN_SLAB - PN_DEPTH_END - 0.45)
		caps.append(top)
		if _draws(c):
			_pn_pier(st, o, u, n, s, top)
	var stops: Array[float] = [PN_ENDS.x]
	for s: float in PN_PIERS:
		stops.append(s - PN_HALF)
		stops.append(s + PN_HALF)
	stops.append(PN_ENDS.y)
	for k in range(0, stops.size(), 2):
		var s0: float = stops[k]
		var s1: float = stops[k + 1]
		var plate := k >= 4 and k <= 10  # spans 3 through 6
		for t: float in PN_GIRDERS:
			var tops: Array[Vector3] = []
			var bots: Array[Vector3] = []
			for i in PN_PANELS + 1:
				var a := float(i) / PN_PANELS
				var p := o + u * lerpf(s0, s1, a) + n * t
				var yt := deck_height(g, p.x, p.y) - PN_SLAB
				var depth := PN_DEPTH_MID + (PN_DEPTH_END - PN_DEPTH_MID) * pow(2.0 * a - 1.0, 2.0)
				tops.append(Vector3(p.x, yt, p.y))
				bots.append(Vector3(p.x, yt - depth, p.y))
			for i in PN_PANELS:
				if not _pn_reaches(bots[i], bots[i + 1], 0.7):
					continue
				_pn_strut(st, tops[i] + Vector3.DOWN * 0.35, tops[i + 1] + Vector3.DOWN * 0.35, 0.6, 0.7, n3)
				if plate:
					_pn_plate_rib(st, bots[i], bots[i + 1], n3)
					if i > 0:
						_pn_strut(st, bots[i] + Vector3.UP * 0.95, tops[i], 0.23, 0.24, n3)
					continue
				# The wider upper flange puts the new steel above the original clearance line.
				_pn_strut(st, bots[i], bots[i + 1], 0.8, 1.1, n3)
				var lip := Vector3.UP * 0.42
				for side: float in [-1.0, 1.0]:
					var inner := n3 * side * 0.34 + lip
					var edge := n3 * side * 0.51 + Vector3.UP * 0.54
					_quad(st, bots[i] + inner, bots[i + 1] + inner, bots[i + 1] + edge,
							bots[i] + edge, (Vector3.UP * 0.17 - n3 * side * 0.12).normalized(), PN_STEEL.lightened(0.11))
				if i > 0:
					_pn_strut(st, bots[i], tops[i], 0.4, 0.4, n3)
				# Each lattice panel has the same N between its verticals.
				_pn_strut(st, bots[i], tops[i + 1], 0.3, 0.3, n3)
			for i in [0, PN_PANELS]:
				var e: Vector3 = bots[i]
				if _pn_reaches(e, e, 0.5):
					_pn_strut(st, bots[i] + Vector3.DOWN * 0.45, tops[i], 0.48 if plate else 0.8, 0.8, n3)
		# Cross bracing between neighbouring girders at the arch rib, every other panel point.
		for j in PN_GIRDERS.size() - 1:
			for i in range(1, PN_PANELS, 2):
				var a := float(i) / PN_PANELS
				var s := lerpf(s0, s1, a)
				var p0 := o + u * s + n * PN_GIRDERS[j]
				var p1 := o + u * s + n * PN_GIRDERS[j + 1]
				var pm := (p0 + p1) * 0.5
				if not _pn_reaches(Vector3(p0.x, 0.0, p0.y), Vector3(p1.x, 0.0, p1.y), 0.3):
					continue
				var depth := PN_DEPTH_MID + (PN_DEPTH_END - PN_DEPTH_MID) * pow(2.0 * a - 1.0, 2.0)
				var y := deck_height(g, pm.x, pm.y) - PN_SLAB - depth
				_pn_strut(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), 0.35, 0.45, u3)
	_pn_edges(st, o, u, n, g, caps)
	_uv2 = Vector2.ZERO


## Chunked assigns each triangle by its own centroid. Emit whole pieces in both touching sectors
## so the panel at a sector seam cannot lose one of its triangles.
func _pn_reaches(a: Vector3, b: Vector3, margin: float) -> bool:
	if not _in_sector:
		return true
	var p := Vector2(a.x, a.z)
	var q := Vector2(b.x, b.z)
	return Rect2(p.min(q), (p - q).abs()).grow(margin).intersects(_sector_rect)


## Deep plates share cross-sections at each panel seam. The extra depth rises into the spandrel,
## leaving the original clearance below the arch.
func _pn_plate_rib(st, a: Vector3, b: Vector3, across: Vector3) -> void:
	var lo := Vector3.DOWN * 0.40
	var hi := Vector3.UP * 1.05
	var edge := across * 0.44
	for side: float in [-1.0, 1.0]:
		var offset := edge * side
		_quad(st, a + lo + offset, b + lo + offset, b + hi + offset, a + hi + offset, across * side, PN_STEEL)
	_quad(st, a + hi - edge, b + hi - edge, b + hi + edge, a + hi + edge, Vector3.UP, PN_STEEL.lightened(0.13))
	_quad(st, a + lo - edge, b + lo - edge, b + lo + edge, a + lo + edge, Vector3.DOWN, PN_STEEL.darkened(0.12))


## The fascia follows the original walk. Split the ornamental panels at each stone pedestal
## so the bottom rail and the final upright end against the stone, even in a short panel.
func _pn_edges(st, o: Vector2, u: Vector2, n: Vector2, g: int, caps: Array[float]) -> void:
	var up := Vector3.UP
	var u3 := Vector3(u.x, 0.0, u.y)
	for e: float in [PN_EDGE.x, PN_EDGE.y]:
		var out := n * signf(e)
		var out3 := Vector3(out.x, 0.0, out.y)
		var ends: Array[float] = [PN_ENDS.x]
		for i: int in PN_ARMORIAL:
			ends.append(PN_PIERS[i] - PN_PEDESTAL_HALF)
			ends.append(PN_PIERS[i] + PN_PEDESTAL_HALF)
		ends.append(PN_ENDS.y)
		for i in ends.size() - 1:
			var count := ceili((ends[i + 1] - ends[i]) / PN_RAIL_STEP)
			for j in count:
				var p0 := o + u * lerpf(ends[i], ends[i + 1], float(j) / count) + n * e
				var p1 := o + u * lerpf(ends[i], ends[i + 1], float(j + 1) / count) + n * e
				if not _pn_reaches(Vector3(p0.x, 0.0, p0.y), Vector3(p1.x, 0.0, p1.y), 0.25):
					continue
				var a := Vector3(p0.x, deck_height(g, p0.x, p0.y), p0.y)
				var b := Vector3(p1.x, deck_height(g, p1.x, p1.y), p1.y)
				var af := a + out3 * 0.08
				var bf := b + out3 * 0.08
				_quad(st, af - up * 1.35, bf - up * 1.35, bf + up * 0.50, af + up * 0.50, out3, PN_FASCIA)
				if i % 2 == 0:
					_pn_panel(st, a - out3 * 0.15, b - out3 * 0.15, out3, j == count - 1)
		for i: int in PN_ARMORIAL:
			var c := o + u * PN_PIERS[i] + n * e + out * 0.15
			var p := Vector3(c.x, 0.0, c.y)
			if not _pn_reaches(p, p, 2.5):
				continue
			var y := deck_height(g, c.x, c.y)
			_pn_pedestal(st, Vector3(c.x, y, c.y), u3, out3, caps[i])


## The rail's cast panels read as a row of roundels with bowed ties down to the lower rail.
## Face strips on both sides keep that rhythm at bridge scale within the span budget.
func _pn_panel(st, a: Vector3, b: Vector3, out: Vector3, end: bool) -> void:
	var up := Vector3.UP
	_pn_strut(st, a + up * 1.20, b + up * 1.20, 0.09, 0.12, out, PN_IRON)
	_pn_trim(st, a + up * 0.55, b + up * 0.55, out, 0.06, PN_IRON, true)
	_pn_strut(st, a + up * 0.50, a + up * 1.23, 0.12, 0.10, out, PN_IRON)
	if end:
		_pn_strut(st, b + up * 0.50, b + up * 1.23, 0.12, 0.10, out, PN_IRON)
	var along := (b - a).normalized()
	var centre := (a + b) * 0.5 + up * 1.04
	var radius := minf(0.14, a.distance_to(b) * 0.16)
	for k in 6:
		var t0 := TAU * k / 6.0
		var t1 := TAU * (k + 1) / 6.0
		_pn_trim(st, centre + (along * cos(t0) + up * sin(t0)) * radius,
				centre + (along * cos(t1) + up * sin(t1)) * radius, out, 0.026, PN_IRON, true)
	for side: float in [-1.0, 1.0]:
		var foot := centre + along * side * radius * 2.8 - up * 0.49
		var knee := centre + along * side * radius * 1.25 - up * 0.29
		var hook := centre + along * side * radius * 0.65 - up * radius * 0.72
		_pn_trim(st, foot, knee, out, 0.031, PN_IRON, true)
		_pn_trim(st, knee, hook, out, 0.031, PN_IRON, true)


## A narrow metal or relief strip, with a separate back face when the walk sees both sides.
func _pn_trim(st, a: Vector3, b: Vector3, out: Vector3, width: float, col: Color, both := false) -> void:
	var edge := (b - a).cross(out).normalized() * (width * 0.5)
	var offset := out * 0.014
	_quad(st, a - edge + offset, b - edge + offset, b + edge + offset, a + edge + offset, out, col)
	if both:
		_quad(st, b - edge - offset, a - edge - offset, a + edge - offset, b + edge - offset, -out, col)


## Under the parapet a bell-footed pilaster carries the flaring corbels. Above it the scroll shoulders
## frame a carved shield, a turret cap and one ball, as in the close view of the Kalisz cartouche.
func _pn_pedestal(st, c: Vector3, along: Vector3, out: Vector3, pier_top: float) -> void:
	var up := Vector3.UP
	var basis := Basis(out, up, along)
	var stone := PN_STONE.lightened(0.13)
	var plinth := PN_STONE.darkened(0.09)
	var footing := pier_top - c.y - 0.06
	var seat := c - out * 0.40
	var levels: Array[Vector3] = [Vector3(footing, 2.25, 1.10), Vector3(footing + 0.20, 2.25, 1.10),
			Vector3(footing + 0.58, 1.96, 0.98), Vector3(footing + 1.20, 1.58, 0.85),
			Vector3(-1.58, 1.58, 0.85)]
	for i in levels.size() - 1:
		var lower := levels[i]
		var upper := levels[i + 1]
		for k in 8:
			var t0 := TAU * k / 8.0
			var t1 := TAU * (k + 1) / 8.0
			var a := seat + up * lower.x + along * (cos(t0) * lower.y) + out * (sin(t0) * lower.z)
			var b := seat + up * lower.x + along * (cos(t1) * lower.y) + out * (sin(t1) * lower.z)
			var p := seat + up * upper.x + along * (cos(t0) * upper.y) + out * (sin(t0) * upper.z)
			var q := seat + up * upper.x + along * (cos(t1) * upper.y) + out * (sin(t1) * upper.z)
			var normal := (b - a).cross(p - a).normalized()
			var radial := along * cos((t0 + t1) * 0.5) + out * sin((t0 + t1) * 0.5)
			_quad(st, a, b, q, p, normal if normal.dot(radial) > 0.0 else -normal, stone)
	for tier: Vector3 in [Vector3(-1.50, 1.78, 3.22), Vector3(-1.19, 1.97, 3.44), Vector3(-0.88, 2.29, 3.66)]:
		_box_oriented(st, c + up * tier.x - out * 0.20, basis, Vector3(tier.y, 0.34, tier.z), plinth.lerp(stone, tier.z * 0.26))
	_box_oriented(st, c - up * 0.54 - out * 0.18, basis, Vector3(2.35, 0.36, 3.79), stone)
	_box_oriented(st, c + up * 0.065, basis, Vector3(1.33, 0.87, 2.0 * PN_PEDESTAL_HALF), stone)
	var face := c + out * 0.665
	var points: Array[Vector2] = [Vector2(-PN_PEDESTAL_HALF, 0.83), Vector2(-1.23, 0.99),
			Vector2(-0.91, 1.46), Vector2(-0.68, 1.61), Vector2(0.68, 1.61),
			Vector2(0.91, 1.46), Vector2(1.23, 0.99), Vector2(PN_PEDESTAL_HALF, 0.83)]
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var f0 := face + along * a.x
		var f1 := face + along * b.x
		var t0 := f0 + up * a.y
		var t1 := f1 + up * b.y
		var back := out * 1.33
		_quad(st, f0 + up * 0.50, f1 + up * 0.50, t1, t0, out, stone)
		_quad(st, f1 + up * 0.50 - back, f0 + up * 0.50 - back, t0 - back, t1 - back, -out, stone.darkened(0.06))
		_quad(st, t0, t1, t1 - back, t0 - back, (up - along * (b.y - a.y) / (b.x - a.x)).normalized(), stone.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		var edge := face + along * PN_PEDESTAL_HALF * side
		_quad(st, edge + up * 0.50, edge + up * 0.83, edge + up * 0.83 - out * 1.33,
				edge + up * 0.50 - out * 1.33, along * side, stone)
		var curl := face + along * side * 0.85 + up * 1.35 + out * 0.042
		for k in 7:
			var t0 := TAU * k / 6.0
			var t1 := TAU * (k + 1) / 6.0
			var r0 := lerpf(0.17, 0.055, float(k) / 7.0)
			var r1 := lerpf(0.17, 0.055, float(k + 1) / 7.0)
			_pn_trim(st, curl + (along * side * cos(t0) + up * sin(t0)) * r0,
					curl + (along * side * cos(t1) + up * sin(t1)) * r1, out, 0.064, plinth)
	var shield := face + out * 0.094
	var outline: Array[Vector2] = [Vector2(-0.57, 1.46), Vector2(0.57, 1.46), Vector2(0.55, 0.72),
			Vector2(0.37, 0.50), Vector2(0.0, 0.36), Vector2(-0.37, 0.50), Vector2(-0.55, 0.72)]
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var p := shield + along * a.x + up * a.y
		var q := shield + along * b.x + up * b.y
		_tri(st, p, q, shield + up * 0.91, out, stone.lightened(0.18))
		var normal := (along * (a.y - b.y) + up * (b.x - a.x)).normalized()
		_quad(st, p, q, q - out * 0.10, p - out * 0.10, normal, stone.darkened(0.16))
	# A relief silhouette stays in the stone palette and reads at the scale of the pier.
	var relief := shield + out * 0.032
	for segment: Vector4 in [Vector4(-0.29, 1.12, 0.19, 1.05), Vector4(0.15, 1.04, 0.30, 1.22),
			Vector4(0.29, 1.19, 0.40, 1.16), Vector4(-0.24, 1.07, -0.29, 0.77),
			Vector4(-0.12, 1.03, -0.07, 0.81), Vector4(0.12, 1.03, 0.13, 0.75),
			Vector4(0.19, 1.03, 0.30, 0.85), Vector4(-0.26, 1.09, -0.39, 1.22)]:
		_pn_trim(st, relief + along * segment.x + up * segment.y,
				relief + along * segment.z + up * segment.w, out, 0.078, plinth)
	_box_oriented(st, c + up * 1.73, basis, Vector3(1.49, 0.24, 1.58), stone.lightened(0.13))
	_pn_crown(st, c + up * 1.85, along, out, 0.58, 0.46, stone, false)
	_pn_crown(st, c + along * 1.37 + up * 0.92, along, out, 0.18, 0.31, stone.lightened(0.06), true)


## A six-sided turret top or the two tapered halves of a stone ball, clipped into its seat.
func _pn_crown(st, foot: Vector3, along: Vector3, out: Vector3, radius: float, h: float, stone: Color, ball: bool) -> void:
	var mid_scale := 1.0 if ball else 0.80
	var bottom_scale := 0.60 if ball else 1.0
	var head_scale := 0.34 if ball else 0.98
	var top := foot + Vector3.UP * h
	for k in 6:
		var a0 := TAU * k / 6.0
		var a1 := TAU * (k + 1) / 6.0
		var p := (along * cos(a0) + out * sin(a0)) * radius
		var q := (along * cos(a1) + out * sin(a1)) * radius
		var n := (p + q).normalized()
		var m := foot + Vector3.UP * (h * (0.47 if ball else 0.79))
		_quad(st, foot + p * bottom_scale, foot + q * bottom_scale, m + q * mid_scale, m + p * mid_scale, n, stone)
		_quad(st, m + p * mid_scale, m + q * mid_scale, top + q * head_scale, top + p * head_scale, n, stone.lightened(0.08))
		_tri(st, top, top + p * head_scale, top + q * head_scale, Vector3.UP, stone.lightened(0.14))


## A steel member from a to b, w wide (along `side`, horizontal) and h deep.
func _pn_strut(st, a: Vector3, b: Vector3, w: float, h: float, side: Vector3, col := PN_STEEL) -> void:
	var z := b - a
	var length := z.length()
	if length < 0.05:
		return
	z /= length
	var x := (side - z * side.dot(z)).normalized()
	_box_oriented(st, (a + b) * 0.5, Basis(x, z.cross(x), z), Vector3(w, h, length), col)


## One granite pier at s along the bridge, from below the river bed to `top`: a block across the
## whole deck with a rounded cutwater at each end, a paler cap, dressed courses, solid.
func _pn_pier(st, o: Vector2, u: Vector2, n: Vector2, s: float, top: float) -> void:
	var local: Array[Vector2] = []
	for end in [-1.0, 1.0]:
		for k in 5:
			var ang := PI * k / 4.0
			local.append(Vector2(-cos(ang) * PN_HALF * end, end * (PN_SIDE + sin(ang) * PN_HALF)))
	var c := o + u * s
	var ground := INF
	var poly := PackedVector2Array()
	var cap := PackedVector2Array()
	for q: Vector2 in local:
		var p := o + u * (s + q.x) + n * q.y
		poly.append(p)
		cap.append(p + (p - c).normalized() * 0.45)
		ground = minf(ground, terrain_height(p.x, p.y))
	# Keep the full footprint at the flared foot and pull the body in from it. The cap bells
	# back out to its existing perimeter. The collider below still uses the original ring.
	var y0 := ground - 1.5
	var body := PackedVector2Array()
	var sill := PackedVector2Array()
	for p: Vector2 in poly:
		var ray := (p - c).normalized()
		body.append(p - ray * 0.42)
		sill.append(p - ray * 0.12)
	var cap_bottom := top - 0.84
	var base_top := minf(ground + 0.66, cap_bottom - 0.56)
	_pn_pier_band(st, poly, poly, c, y0, base_top - 0.53, PN_STONE.darkened(0.14))
	_pn_pier_band(st, poly, sill, c, base_top - 0.53, base_top - 0.32, PN_STONE)
	_pn_pier_band(st, sill, body, c, base_top - 0.32, base_top, PN_STONE.lightened(0.07))
	var courses := maxi(1, ceili((cap_bottom - base_top) / 1.12))
	for k in courses:
		var low := lerpf(base_top, cap_bottom, float(k) / courses)
		var high := lerpf(base_top, cap_bottom, float(k + 1) / courses)
		_pn_pier_band(st, body, body, c, low, low + 0.065, PN_STONE.darkened(0.26))
		_pn_pier_band(st, body, body, c, low + 0.065, high, PN_STONE, k)
	_pn_pier_band(st, body, sill, c, cap_bottom, top - 0.50, PN_STONE.darkened(0.04))
	_pn_pier_band(st, sill, cap, c, top - 0.50, top - 0.16, PN_STONE.lightened(0.15))
	_pn_pier_band(st, cap, cap, c, top - 0.16, top, PN_STONE.lightened(0.08))
	_fill(st, cap, top, PN_STONE.lightened(0.17))
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_solid(&"pier", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, top, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])


## A strip of granite around the cutwater. On the body, staggered block widths and cool grey
## tones carry the masonry across the long faces without a texture or separate stones.
func _pn_pier_band(st, bottom: PackedVector2Array, upper: PackedVector2Array, centre: Vector2,
		low: float, high: float, stone: Color, course := -1) -> void:
	for i in bottom.size():
		var j := (i + 1) % bottom.size()
		var a := bottom[i]
		var b := bottom[j]
		var edge := (b - a).normalized()
		var n := Vector2(edge.y, -edge.x)
		if n.dot((a + b) * 0.5 - centre) < 0.0:
			n = -n
		var normal := Vector3(n.x, 0.0, n.y)
		if course < 0:
			normal = normal * (high - low) + Vector3.UP * (a - upper[i]).dot(n)
			normal = normal.normalized()
		var count := maxi(1, roundi(a.distance_to(b) / 3.0)) if course >= 0 else 1
		var prev := 0.0
		for k in count:
			var next := (k + (0.71 if course % 2 == 0 else 1.20)) / count if k + 1 < count else 1.0
			var p := a.lerp(b, prev)
			var q := a.lerp(b, next)
			var s := upper[i].lerp(upper[j], prev)
			var t := upper[i].lerp(upper[j], next)
			var col := stone.darkened(0.025 * posmod(i * 7 + k * 3 + course * 11, 5)) if course >= 0 else stone
			_quad(st, Vector3(p.x, low, p.y), Vector3(q.x, low, q.y), Vector3(t.x, high, t.y),
					Vector3(s.x, high, s.y), normal, col)
			prev = next


## Most Poniatowskiego's viaduct over Powiśle (the photo report's "viaduct" section, photos 17, 19,
## 20, 32 and ortho_west): west of the towers the deck runs on for ~700 m from the escarpment by
## the National Museum to Wybrzeże Kościuszkowskie as a reinforced-concrete arch viaduct, wide
## shallow arches with thick ribbed spandrels in light grey concrete #b8b6b0, its pier buildings
## (OpenStreetMap's buildings at the deck's edges, kept: the arches spring from their sides)
## flanking the big arches over Kruczkowskiego and Solec, a big arch over Wybrzeże at the east
## end, and Al. 3 Maja beside and under it. The bake gives it a flat slab on pairs of thin posts;
## this draws, along both outer edges (the parapets' plane), the arcade: square pilaster piers
## from the ground to the slab with a plinth and an impost band, a segmental arch between each
## pair (the spandrel wall from the slab down to the arch, its inner face and soffit, a paler
## archivolt ring, vertical ribs on the spandrels) and a cornice under the slab. In the walls
## surface (no new draw call); the pilasters are solid from the ground to the slab.
## Found from the deck piece that starts at PV_A (the carriageway heading east), whose deck group
## is the viaduct's; a bake without it keeps the slab on posts.
const PV_A := Vector2(449.1, 30.6)
## The frame's range along (s, from PV_A towards the towers): the deck ends at -272 (the west
## abutment's fill) and 426 (the fill on to the west towers, at s ~510).
const PV_S := Vector2(-275.0, 435.0)
## The piers along each side, [s, half length, kind]: 0 a pilaster (solid), 1 a pier building
## (OpenStreetMap's, drawn as a building: the arches spring from its sides), 2 the west
## abutment pier (solid), 3 the east one standing in the fill (drawn only). Spans ~19 m, set
## with tools' measurement (2026-11-03) so that every solid pier stands at least 0.05 m clear of
## the half width (+1 m for roads, +0.4 m for footways) of every way on the ground under the
## edge: Kruczkowskiego (s 26), Solec (s 239-276), Wybrzeże Kościuszkowskie (s 400-426) and
## their footways pass under the big arches; Al. 3 Maja runs under the south edge from s 295,
## where that side's arcade stands back on PV_INSET instead.
const PV_NORTH: Array[Vector3] = [Vector3(-264.0, 1.5, 2), Vector3(-244.9, 1.2, 0), Vector3(-225.7, 1.2, 0),
		Vector3(-206.6, 1.2, 0), Vector3(-187.4, 1.2, 0), Vector3(-168.3, 1.2, 0), Vector3(-149.1, 1.2, 0),
		Vector3(-130.0, 1.2, 0), Vector3(-114.9, 1.2, 0), Vector3(-91.7, 1.2, 0), Vector3(-72.6, 1.2, 0),
		Vector3(-53.4, 1.2, 0), Vector3(-35.3, 1.2, 0), Vector3(-19.1, 1.2, 0), Vector3(11.0, 7.0, 1),
		Vector3(48.5, 6.5, 1), Vector3(73.0, 1.2, 0), Vector3(91.0, 1.2, 0), Vector3(109.0, 1.2, 0), Vector3(127.0, 1.2, 0),
		Vector3(145.0, 1.2, 0), Vector3(163.0, 1.2, 0), Vector3(181.0, 1.2, 0), Vector3(199.0, 1.2, 0),
		Vector3(224.0, 7.0, 1), Vector3(288.0, 7.0, 1), Vector3(313.3, 1.2, 0), Vector3(331.7, 1.2, 0),
		Vector3(350.0, 1.2, 0), Vector3(368.3, 1.2, 0), Vector3(404.5, 1.2, 0), Vector3(427.4, 1.4, 3)]
const PV_SOUTH: Array[Vector3] = [Vector3(-264.0, 1.5, 2), Vector3(-244.9, 1.2, 0), Vector3(-225.7, 1.2, 0),
		Vector3(-206.6, 1.2, 0), Vector3(-187.4, 1.2, 0), Vector3(-168.3, 1.2, 0), Vector3(-149.1, 1.2, 0),
		Vector3(-130.0, 1.2, 0), Vector3(-110.9, 1.2, 0), Vector3(-91.7, 1.2, 0), Vector3(-72.6, 1.2, 0),
		Vector3(-53.4, 1.2, 0), Vector3(-35.3, 1.2, 0), Vector3(-19.1, 1.2, 0), Vector3(11.0, 7.0, 1),
		Vector3(48.5, 6.5, 1), Vector3(73.0, 1.2, 0), Vector3(91.0, 1.2, 0), Vector3(109.0, 1.2, 0),
		Vector3(127.0, 1.2, 0), Vector3(145.0, 1.2, 0), Vector3(163.0, 1.2, 0), Vector3(181.0, 1.2, 0),
		Vector3(199.0, 1.2, 0), Vector3(224.0, 7.0, 1), Vector3(289.0, 7.0, 1), Vector3(313.3, 1.2, 0),
		Vector3(331.7, 1.2, 0), Vector3(350.0, 1.2, 0), Vector3(368.3, 1.2, 0), Vector3(382.7, 1.2, 0),
		Vector3(427.4, 1.4, 3)]
## The south arcade's plane from s INSET.x on: t = INSET.y (the deck overhangs Al. 3 Maja).
const PV_INSET := Vector2(296.0, 0.0)
const PV_RING := 1.6        ## the arch ring's (and the spandrel wall's) thickness
const PV_PROUD := 0.4       ## how far a pilaster stands out of the arcade's plane
const PV_CLEAR := 4.5       ## the arches' springing at least this over the ground
const PV_CROWN := 1.0       ## spandrel depth at the crown, under the slab
const PV_RIB := 3.2         ## spacing of the spandrels' ribs
const PV_CONCRETE := Color("#b8b6b0")
## F's look check (2026-11-03): the deck is steel and rests on two rows of reinforced-concrete arch
## ribs with struts (photo 19); the engineering study counts 27 arched spans and 4 spans carried
## otherwise. Each row here: 31 spans, the PV_BEAMS by the west abutment (where the deck is lowest
## over the escarpment's foot) on deep steel girders, the 27 others open ribs. The north row's
## piers at s -19.1 and 404.5 (measured clear like the rest) give it the south row's count.
const PV_BEAMS := 4
const PV_RIB_CROWN := 0.9    ## the rib's depth at the crown
const PV_RIB_SPRING := 1.8   ## and at the springings
const PV_STRUT := 0.55       ## a strut's thickness along the span
const PV_GIRDER := 1.1       ## the steel edge girder's depth under the slab
const PV_BEAM_GIRDER := 1.9  ## a beam span's girder
const PV_STEEL := Color("#8e979c")
## Photo 17: the bays between Kruczkowskiego's and Solec's pier buildings (s range) are closed by
## rendered walls with doors and windows, PV_INFILL_IN in from the arcade's face (behind the rib).
const PV_INFILL := Vector2(52.0, 220.0)
const PV_INFILL_IN := 0.9
const PV_INFILL_RENDER := Color("#cfc9bc")
## F (2026-11-03): bars and restaurants in the closed bays. [side, the bay's middle s]; their
## neon fascias are storefronts.gd VIADUKT, the people outside crowds.gd VIADUKT (parody names).
const PV_BARS: Array[Vector2] = [Vector2(-1, 100.0), Vector2(-1, 154.0), Vector2(1, 82.0), Vector2(1, 118.0), Vector2(1, 172.0)]
const PV_BAR_GLASS := Color("#d99a52")
const PV_DARK_GLASS := Color("#3a434c")
const PV_TABLE := Color("#ece6d8")
const PV_CHAIR := Color("#5b4636")
const PV_PARASOL := Color("#efe6cf")
const M_LAMP_CODE := 10.0   ## building.gdshader M_LAMP: the colour glows at night


## The viaduct's frame [origin, along, across, deck group, the north edge's t per metre of s
## from PV_S.x, the south one's], or [] when the bake has no such deck.
func _powisle_frame() -> Array:
	for d: Dictionary in _decks:
		if d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(PV_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			var u := (pts[pts.size() - 1] - pts[0]).normalized()
			var n := Vector2(-u.y, u.x)
			var g := int(d["g"])
			# The outer edges: the outermost piece's parapet line at each metre along.
			var bins := int(PV_S.y - PV_S.x) + 1
			var lo := PackedFloat32Array()
			var hi := PackedFloat32Array()
			lo.resize(bins)
			hi.resize(bins)
			lo.fill(INF)
			hi.fill(-INF)
			for e: Dictionary in _decks:
				if int(e["g"]) != g:
					continue
				var ep: PackedVector2Array = e["pts"]
				for k in ep.size() - 1:
					var a := ep[k] - pts[0]
					var b := ep[k + 1] - pts[0]
					var sa := a.dot(u)
					var sb := b.dot(u)
					if absf(sb - sa) < 0.01:
						continue
					# Left of the piece's direction is -t when it heads +u, +t when it heads back.
					var left := float(e["l"]) + 0.2
					var right := float(e["r"]) + 0.2
					var fwd := sb > sa
					for i in range(maxi(0, ceili(minf(sa, sb) - PV_S.x)), mini(bins - 1, floori(maxf(sa, sb) - PV_S.x)) + 1):
						var f := (i + PV_S.x - sa) / (sb - sa)
						var t := lerpf(a.dot(n), b.dot(n), f)
						lo[i] = minf(lo[i], t - (left if fwd else right))
						hi[i] = maxf(hi[i], t + (right if fwd else left))
			return [pts[0], u, n, g, lo, hi]
	return []


## The arcade's plane (t) on one side (-1 north, +1 south) at s.
func _pv_plane(f: Array, side: int, s: float) -> float:
	if side > 0 and s >= PV_INSET.x:
		return PV_INSET.y
	var edge: PackedFloat32Array = f[4] if side < 0 else f[5]
	var i := clampi(roundi(s - PV_S.x), 0, edge.size() - 1)
	var t := edge[i]
	if is_inf(t):
		# Past a piece's end: the nearest metre that has one.
		for k in range(1, 12):
			for j in [i - k, i + k]:
				if j >= 0 and j < edge.size() and not is_inf(edge[j]):
					return edge[j]
		return 0.0
	return t


## True for a bake post the arcade replaces (within 3 m of an arcade's plane).
func _powisle_skips(f: Array, c: Vector2) -> bool:
	if f.is_empty():
		return false
	var q: Vector2 = c - f[0]
	var s: float = q.dot(f[1])
	if s < PV_S.x or s > PV_S.y:
		return false
	var t: float = q.dot(f[2])
	return absf(t - _pv_plane(f, -1, s)) < 3.0 or absf(t - _pv_plane(f, 1, s)) < 3.0


func _build_powisle(st) -> void:
	var f := _powisle_frame()
	if f.is_empty():
		return
	_uv2 = Vector2(0.5, -1.0)
	for side in [-1, 1]:
		var piers: Array[Vector3] = PV_NORTH if side < 0 else PV_SOUTH
		for k in piers.size():
			_pv_pier(st, f, side, piers[k], k)
			if k + 1 < piers.size():
				_pv_span(st, f, side, piers[k].x + piers[k].y, piers[k + 1].x - piers[k + 1].y, k)
	_uv2 = Vector2.ZERO


## The cross-city line's bridge over Kruczkowskiego by Warszawa Powiśle (F's reel ask and his
## note on the build-20 M3 sheet, 2026-12-10: "two tunnels"): a masonry viaduct under the four
## tracks with two arches, one over each of Kruczkowskiego's carriageways (the north-bound one
## with the cycle path, the south-bound one with the footway), a pier between them and the
## abutments into the embankment either side (3D Tiles orbits refs/powisle_club, street photos
## refs/powisle_club/street). The bake gave it a slab on two pairs of thin piers; those are
## skipped here (`_kruczk_rail_skips`). Frame: KR_O on the bridge's middle, +u along the tracks
## (east-north-east), +v across them (south-south-east, the club's side).
const KR_O := Vector2(413.0, -59.6)
const KR_U := Vector2(0.8, -0.6)
const KR_SPAN := Vector2(-16.0, 28.5)    ## the faces' ends along u (the deck pieces run -22 to 28.6)
const KR_HALF := 9.4                     ## the faces across the tracks (v = ±), under the slab's edges
## The arches [u0, u1] (Kruczkowskiego's carriageways at u -0.5 and 17.7, the cycle path at -5.5,
## the footway at 24.5): the pier between them u 8.0-10.5.
const KR_ARCHES: Array[Vector2] = [Vector2(-9.0, 8.0), Vector2(10.5, 27.5)]
const KR_SPRING := 3.0                   ## the arches spring this far over the road
const KR_CROWN := 0.9                    ## and keep this much masonry under the slab at the crown
const KR_STONE := Color("#cdb795")       ## the faces: weathered sandstone-beige (3D Tiles, photos)
const KR_VAULT := Color("#8d8476")       ## the vaults' soffits, sooty
const KR_RING := Color("#ddd0b6")        ## the arch rings' paler voussoirs


## The rail deck group over the bridge, or -1 when the bake has none there.
func _kruczk_rail_group() -> int:
	var probe := KR_O + Vector2(-KR_U.y, KR_U.x) * -5.3
	for d: Dictionary in _decks:
		if d["k"] != "rail":
			continue
		var pts: PackedVector2Array = d["pts"]
		for q in pts:
			if q.distance_to(probe) < 6.0:
				return int(d["g"])
	return -1


## True for a bake pier the masonry arches replace.
func _kruczk_rail_skips(c: Vector2) -> bool:
	var q := c - KR_O
	var s := q.dot(KR_U)
	var t := q.dot(Vector2(-KR_U.y, KR_U.x))
	return s > KR_SPAN.x and s < KR_SPAN.y and absf(t) < KR_HALF + 1.5


## The arch's intrados over the road at u, or NAN outside the arches (a segment of a circle
## from the springing to the crown).
func _kr_arch_y(u: float, ground: float, soffit: float) -> float:
	for a: Vector2 in KR_ARCHES:
		if u < a.x or u > a.y:
			continue
		var h := (a.y - a.x) * 0.5
		var spring := ground + KR_SPRING
		var rise := maxf(0.5, soffit - KR_CROWN - spring)
		var r := (h * h + rise * rise) / (2.0 * rise)
		var x := u - (a.x + a.y) * 0.5
		return spring + sqrt(maxf(0.0, r * r - x * x)) - (r - rise)
	return NAN


func _build_kruczk_rail(st) -> void:
	var grp := _kruczk_rail_group()
	if grp < 0:
		return
	_uv2 = Vector2(0.5, -1.0)
	var u := KR_U
	var v := Vector2(-u.y, u.x)
	var at := func(s: float, t: float) -> Vector2:
		return KR_O + u * s + v * t
	var soffit := func(s: float) -> float:
		var p: Vector2 = at.call(s, 0.0)
		return deck_height(grp, p.x, p.y) - 1.4
	var ground := func(s: float) -> float:
		var p: Vector2 = at.call(s, 0.0)
		return minf(terrain_height(p.x, p.y), terrain_height(p.x + v.x * KR_HALF, p.y + v.y * KR_HALF))
	var road_g := float(ground.call(-0.5))
	var road_g2 := float(ground.call(17.7))
	var step := 1.0
	var n := int((KR_SPAN.y - KR_SPAN.x) / step)
	for side: float in [-1.0, 1.0]:
		var out := Vector3(v.x, 0.0, v.y) * side
		for i in n:
			var s0 := KR_SPAN.x + i * step
			var s1 := s0 + step
			var mid: Vector2 = at.call((s0 + s1) * 0.5, side * KR_HALF)
			if not _draws(mid):
				continue
			var rg := road_g if s0 < 9.0 else road_g2
			var top0: float = soffit.call(s0)
			var top1: float = soffit.call(s1)
			var a0 := _kr_arch_y(s0, rg, top0)
			var a1 := _kr_arch_y(s1, rg, top1)
			var b0: float = a0 if not is_nan(a0) else float(ground.call(s0)) - 0.4
			var b1: float = a1 if not is_nan(a1) else float(ground.call(s1)) - 0.4
			if not is_nan(a0) and is_nan(a1):
				b1 = rg + KR_SPRING
			if is_nan(a0) and not is_nan(a1):
				b0 = rg + KR_SPRING
			if top0 - b0 < 0.05 and top1 - b1 < 0.05:
				continue
			var p0: Vector2 = at.call(s0, side * KR_HALF)
			var p1: Vector2 = at.call(s1, side * KR_HALF)
			# The face, a cornice band under the slab and the paler ring round each arch.
			_quad(st, Vector3(p0.x, b0, p0.y), Vector3(p1.x, b1, p1.y), Vector3(p1.x, top1 - 0.6, p1.y),
					Vector3(p0.x, top0 - 0.6, p0.y), out, KR_STONE)
			var c0: Vector2 = p0 + v * side * 0.25
			var c1: Vector2 = p1 + v * side * 0.25
			_quad(st, Vector3(c0.x, top0 - 0.6, c0.y), Vector3(c1.x, top1 - 0.6, c1.y), Vector3(c1.x, top1 + 0.05, c1.y),
					Vector3(c0.x, top0 + 0.05, c0.y), out, KR_RING.darkened(0.05))
			_quad(st, Vector3(p0.x, top0 - 0.6, p0.y), Vector3(p1.x, top1 - 0.6, p1.y), Vector3(c1.x, top1 - 0.6, c1.y),
					Vector3(c0.x, top0 - 0.6, c0.y), Vector3.DOWN, KR_STONE.darkened(0.2))
			if not is_nan(a0) and not is_nan(a1):
				var r0: Vector2 = p0 + v * side * 0.12
				var r1: Vector2 = p1 + v * side * 0.12
				_quad(st, Vector3(r0.x, a0, r0.y), Vector3(r1.x, a1, r1.y), Vector3(r1.x, a1 + 0.9, r1.y),
						Vector3(r0.x, a0 + 0.9, r0.y), out, KR_RING)
				_quad(st, Vector3(p0.x, a0, p0.y), Vector3(p1.x, a1, p1.y), Vector3(r1.x, a1, r1.y),
						Vector3(r0.x, a0, r0.y), Vector3.DOWN, KR_RING.darkened(0.15))
	# The vaults (their soffits face down into the road) and the walls under the springing.
	for a: Vector2 in KR_ARCHES:
		var rg := road_g if a.x < 9.0 else road_g2
		var m := int(ceil((a.y - a.x) / 0.8))
		for i in m:
			var s0 := lerpf(a.x, a.y, float(i) / m)
			var s1 := lerpf(a.x, a.y, float(i + 1) / m)
			var mid: Vector2 = at.call((s0 + s1) * 0.5, 0.0)
			if not _draws(mid):
				continue
			var y0 := _kr_arch_y(s0, rg, soffit.call(s0))
			var y1 := _kr_arch_y(s1, rg, soffit.call(s1))
			var q0: Vector2 = at.call(s0, -KR_HALF)
			var q1: Vector2 = at.call(s1, -KR_HALF)
			var w0: Vector2 = at.call(s0, KR_HALF)
			var w1: Vector2 = at.call(s1, KR_HALF)
			var nrm := Vector3(KR_U.x * (y1 - y0), -(s1 - s0), KR_U.y * (y1 - y0)).normalized()
			_quad(st, Vector3(q0.x, y0, q0.y), Vector3(w0.x, y0, w0.y), Vector3(w1.x, y1, w1.y), Vector3(q1.x, y1, q1.y), nrm, KR_VAULT)
		for e: float in [a.x, a.y]:
			var into := 1.0 if e == a.x else -1.0   # the wall faces into the arch
			var c: Vector2 = at.call(e, 0.0)
			if not _draws(c):
				continue
			var q0: Vector2 = at.call(e, -KR_HALF)
			var q1: Vector2 = at.call(e, KR_HALF)
			var top := rg + KR_SPRING
			_quad(st, Vector3(q0.x, rg - 0.4, q0.y), Vector3(q1.x, rg - 0.4, q1.y), Vector3(q1.x, top, q1.y), Vector3(q0.x, top, q0.y),
					Vector3(KR_U.x, 0.0, KR_U.y) * into, KR_STONE.darkened(0.1))
	# The solid masonry: the abutments and the pier between the arches.
	var solids: Array[Vector2] = [Vector2(KR_SPAN.x, KR_ARCHES[0].x), Vector2(KR_ARCHES[0].y, KR_ARCHES[1].x),
			Vector2(KR_ARCHES[1].y, KR_SPAN.y)]
	for b: Vector2 in solids:
		var c: Vector2 = at.call((b.x + b.y) * 0.5, 0.0)
		if not _draws(c):
			continue
		var y0 := float(ground.call((b.x + b.y) * 0.5)) - 1.0
		var y1: float = soffit.call((b.x + b.y) * 0.5)
		var ring: Array[Vector2] = [at.call(b.x, -KR_HALF), at.call(b.y, -KR_HALF), at.call(b.y, KR_HALF), at.call(b.x, KR_HALF)]
		for k in 4:
			var p := ring[k]
			var q := ring[(k + 1) % 4]
			_solid(&"pier", [Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y),
					Vector3(p.x, y0, p.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y)])
	_uv2 = Vector2.ZERO


## A point on side's arcade plane at s, `out` metres outwards of it (towards the street).
func _pv_at(f: Array, side: int, s: float, out := 0.0) -> Vector2:
	var o: Vector2 = f[0]
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	return o + u * s + n * (_pv_plane(f, side, s) + side * out)


## The slab's underside over side's plane at s.
func _pv_soffit(f: Array, side: int, s: float) -> float:
	var p := _pv_at(f, side, s)
	return deck_height(int(f[3]), p.x, p.y) - 1.38


## One pier: a pilaster or an abutment pier (with its plinth, impost band and collider); a pier
## building is OpenStreetMap's (not drawn here).
func _pv_pier(st, f: Array, side: int, p: Vector3, k: int) -> void:
	var kind := int(p.z)
	if kind == 1:
		return
	var c := _pv_at(f, side, p.x, (PV_PROUD - PV_RING) * 0.5)
	if not _draws(c):
		return
	var u: Vector2 = f[1]
	var n: Vector2 = f[2]
	var u3 := Vector3(u.x, 0.0, u.y)
	var n3 := Vector3(n.x, 0.0, n.y)
	var basis := Basis(n3, Vector3.UP, -u3)
	var ground := INF
	for q in [_pv_at(f, side, p.x - p.y, PV_PROUD), _pv_at(f, side, p.x + p.y, PV_PROUD),
			_pv_at(f, side, p.x - p.y, -PV_RING), _pv_at(f, side, p.x + p.y, -PV_RING)]:
		ground = minf(ground, terrain_height(q.x, q.y))
	var top := _pv_soffit(f, side, p.x)
	var across := PV_RING + PV_PROUD
	var y0 := ground - 0.5
	_box_oriented(st, Vector3(c.x, (y0 + top) * 0.5, c.y), basis, Vector3(across, top - y0, p.y * 2.0), PV_CONCRETE)
	# Plinth, and the impost band the arches spring from.
	var spring := _pv_spring(f, side, p.x)
	_box_oriented(st, Vector3(c.x, ground + 0.4, c.y), basis, Vector3(across + 0.3, 1.8, p.y * 2.0 + 0.3), PV_CONCRETE.darkened(0.12))
	_box_oriented(st, Vector3(c.x, spring - 0.2, c.y), basis, Vector3(across + 0.24, 0.4, p.y * 2.0 + 0.24), PV_CONCRETE.lightened(0.1))
	if kind == 3:
		return
	var corners: Array[Vector2] = []
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		corners.append(c + u * q.x * p.y + n * q.y * across * 0.5)
	for i in 4:
		var a := corners[i]
		var b := corners[(i + 1) % 4]
		_solid(&"pier", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, top, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])


## The springing height at a pier: the impost of the arches either side (the lower of the two
## spans' own, so the band is one height round the pier).
func _pv_spring(f: Array, side: int, s: float) -> float:
	var piers: Array[Vector3] = PV_NORTH if side < 0 else PV_SOUTH
	var best := INF
	for k in piers.size():
		if absf(piers[k].x - s) > 0.01:
			continue
		if k > 0:
			best = minf(best, _pv_arch(f, side, piers[k - 1].x + piers[k - 1].y, s - piers[k].y).y)
		if k + 1 < piers.size():
			best = minf(best, _pv_arch(f, side, s + piers[k].y, piers[k + 1].x - piers[k + 1].y).y)
	return best if best < INF else _pv_soffit(f, side, s) - PV_CROWN - 3.0


## A span's arch between pier faces s0 and s1: [crown height, springing height] (a segmental
## arch, its rise at most 0.3 of the span, springing at least PV_CLEAR over the highest ground
## under it, or a flat lintel PV_CROWN + 1 m deep where the deck is too low for an arch).
func _pv_arch(f: Array, side: int, s0: float, s1: float) -> Vector2:
	var crown := INF
	var ground := -INF
	for i in 9:
		var s := lerpf(s0, s1, i / 8.0)
		crown = minf(crown, _pv_soffit(f, side, s) - PV_CROWN)
		for o in [PV_PROUD, -PV_RING]:
			var q := _pv_at(f, side, s, o)
			ground = maxf(ground, terrain_height(q.x, q.y))
	var spring := maxf(crown - 0.3 * (s1 - s0), ground + PV_CLEAR)
	return Vector2(crown, minf(spring, crown - 1.0))


## One span between pier faces s0 and s1 (F's look check, 2026-11-03, photos 17 and 19): an open
## reinforced-concrete arch rib with square struts standing on it up to the steel edge girder that
## carries the deck (photo 19: the spandrels are open, the sky shows between the struts); one of
## the PV_BEAMS spans by the west abutment instead rests on a deep steel girder alone; a bay inside
## PV_INFILL is closed by a rendered wall under its arch with an arched door and windows (photo 17),
## a bar's (PV_BARS) lit from inside, with café tables in front.
func _pv_span(st, f: Array, side: int, s0: float, s1: float, k: int) -> void:
	var span := s1 - s0
	if span < 2.0:
		return
	var mid := _pv_at(f, side, (s0 + s1) * 0.5)
	if not _draws(mid):
		return  # the sector holding the span's middle draws it
	var n: Vector2 = f[2]
	var u: Vector2 = f[1]
	var out3 := Vector3(n.x, 0.0, n.y) * side
	var down := Vector3(0.0, -1.0, 0.0)
	var basis := Basis(Vector3(n.x, 0.0, n.y), Vector3.UP, -Vector3(u.x, 0.0, u.y))
	var segs := clampi(roundi(span / 1.6), 8, 28)
	var face := PackedVector2Array()   # on the plane
	var back := PackedVector2Array()   # the rib's inner side
	var tops := PackedFloat32Array()
	for i in segs + 1:
		var s := lerpf(s0, s1, float(i) / segs)
		face.append(_pv_at(f, side, s))
		back.append(_pv_at(f, side, s, -PV_RING))
		tops.append(_pv_soffit(f, side, s))
	var beam := k < PV_BEAMS
	var arch := _pv_arch(f, side, s0, s1)
	var crown := arch.x
	var rise := crown - arch.y
	var girder := PV_BEAM_GIRDER if beam else PV_GIRDER
	# The steel edge girder under the slab, the length of the span: its face 0.15 m proud, its foot.
	for i in segs:
		var a := face[i] + n * side * 0.15
		var b := face[i + 1] + n * side * 0.15
		_quad(st, Vector3(a.x, tops[i] - girder, a.y), Vector3(b.x, tops[i + 1] - girder, b.y), Vector3(b.x, tops[i + 1], b.y),
				Vector3(a.x, tops[i], a.y), out3, PV_STEEL)
		var ia := back[i]
		var ib := back[i + 1]
		_quad(st, Vector3(a.x, tops[i] - girder, a.y), Vector3(b.x, tops[i + 1] - girder, b.y), Vector3(ib.x, tops[i + 1] - girder, ib.y),
				Vector3(ia.x, tops[i] - girder, ia.y), down, PV_STEEL.darkened(0.3))
		_quad(st, Vector3(ia.x, tops[i] - girder, ia.y), Vector3(ib.x, tops[i + 1] - girder, ib.y), Vector3(ib.x, tops[i + 1], ib.y),
				Vector3(ia.x, tops[i], ia.y), -out3, PV_STEEL.darkened(0.2))
	# The stiffeners on the girder's face, one every PV_RIB.
	var stiff := maxi(1, floori(span / PV_RIB))
	for r in stiff + 1:
		var s := s0 + span * r / stiff
		var p := _pv_at(f, side, s, 0.2)
		var y1 := _pv_soffit(f, side, s)
		_box_oriented(st, Vector3(p.x, y1 - girder * 0.5, p.y), basis, Vector3(0.1, girder, 0.18), PV_STEEL.lightened(0.08))
	if beam or rise < 0.6:
		return
	# The rib: an arch ring PV_RING wide across, deep PV_RIB_CROWN at the crown thickening to
	# PV_RIB_SPRING at the springings, its back clamped under the girder.
	var radius := (span * span * 0.25 + rise * rise) / (2.0 * rise)
	var under := PackedFloat32Array()   # the intrados
	var over := PackedFloat32Array()    # the extrados
	for i in segs + 1:
		var x := lerpf(s0, s1, float(i) / segs) - (s0 + s1) * 0.5
		var y := crown - radius + sqrt(maxf(radius * radius - x * x, 0.0))
		var e := pow(absf(x) / (span * 0.5), 2.0)
		under.append(y)
		over.append(minf(y + lerpf(PV_RIB_CROWN, PV_RIB_SPRING, e), tops[i] - girder))
	var rib := PV_CONCRETE
	for i in segs:
		var a := face[i]
		var b := face[i + 1]
		var ia := back[i]
		var ib := back[i + 1]
		_quad(st, Vector3(a.x, under[i], a.y), Vector3(b.x, under[i + 1], b.y), Vector3(b.x, over[i + 1], b.y),
				Vector3(a.x, over[i], a.y), out3, rib)
		_quad(st, Vector3(ia.x, under[i], ia.y), Vector3(ib.x, under[i + 1], ib.y), Vector3(ib.x, over[i + 1], ib.y),
				Vector3(ia.x, over[i], ia.y), -out3, rib.darkened(0.25))
		_quad(st, Vector3(a.x, under[i], a.y), Vector3(b.x, under[i + 1], b.y), Vector3(ib.x, under[i + 1], ib.y),
				Vector3(ia.x, under[i], ia.y), down, rib.darkened(0.18))
		_quad(st, Vector3(a.x, over[i], a.y), Vector3(b.x, over[i + 1], b.y), Vector3(ib.x, over[i + 1], ib.y),
				Vector3(ia.x, over[i], ia.y), Vector3.UP, rib.lightened(0.05))
	# The struts: square posts on the rib's back up to the girder, PV_RIB apart, open between.
	var struts := floori(span / PV_RIB)
	for r in struts:
		var s := s0 + span * (r + 0.5) / struts
		var x := s - (s0 + s1) * 0.5
		var e := pow(absf(x) / (span * 0.5), 2.0)
		var y0 := crown - radius + sqrt(maxf(radius * radius - x * x, 0.0)) + lerpf(PV_RIB_CROWN, PV_RIB_SPRING, e) - 0.1
		var y1 := _pv_soffit(f, side, s) - girder
		if y1 - y0 < 0.3:
			continue
		var p := _pv_at(f, side, s, -PV_RING * 0.5)
		_box_oriented(st, Vector3(p.x, (y0 + y1) * 0.5, p.y), basis, Vector3(PV_RING - 0.2, y1 - y0, PV_STRUT), PV_CONCRETE.lightened(0.03))
	if (s0 + s1) * 0.5 < PV_INFILL.x or (s0 + s1) * 0.5 > PV_INFILL.y:
		return
	_pv_infill(st, f, side, s0, s1, under, segs)


## A closed bay (photo 17): a rendered wall PV_INFILL_IN in from the plane, from the ground up to
## the rib's intrados, with an arched door in the middle and a window either side; a bar's bay
## (PV_BARS) has warm glass lit from inside (M_LAMP glows at night), the rest dark glass; every
## wall is solid (`_solid`), so the bars' neon signs (storefronts.gd VIADUKT) find it.
func _pv_infill(st, f: Array, side: int, s0: float, s1: float, under: PackedFloat32Array, segs: int) -> void:
	var n: Vector2 = f[2]
	var u: Vector2 = f[1]
	var out3 := Vector3(n.x, 0.0, n.y) * side
	var basis := Basis(Vector3(n.x, 0.0, n.y), Vector3.UP, -Vector3(u.x, 0.0, u.y))
	var ground := INF
	for i in segs + 1:
		var q := _pv_at(f, side, lerpf(s0, s1, float(i) / segs), -PV_INFILL_IN)
		ground = minf(ground, terrain_height(q.x, q.y))
	var y0 := ground - 0.3
	for i in segs:
		var a := _pv_at(f, side, lerpf(s0, s1, float(i) / segs), -PV_INFILL_IN)
		var b := _pv_at(f, side, lerpf(s0, s1, float(i + 1) / segs), -PV_INFILL_IN)
		_quad(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, under[i + 1], b.y),
				Vector3(a.x, under[i], a.y), out3, PV_INFILL_RENDER)
	# The wall is solid: one rectangle up to the springing (the rib's foot) is enough for the car.
	var wa := _pv_at(f, side, s0, -PV_INFILL_IN)
	var wb := _pv_at(f, side, s1, -PV_INFILL_IN)
	var wt := minf(under[0], under[segs]) + 1.0
	_solid(&"struct_wall", [Vector3(wa.x, y0, wa.y), Vector3(wb.x, y0, wb.y), Vector3(wb.x, wt, wb.y),
			Vector3(wa.x, y0, wa.y), Vector3(wb.x, wt, wb.y), Vector3(wa.x, wt, wa.y)])
	var bar := _pv_bar(side, (s0 + s1) * 0.5)
	var glass := PV_BAR_GLASS if bar else PV_DARK_GLASS
	var midd := (s0 + s1) * 0.5
	# A plinth band along the wall's foot.
	var pc := _pv_at(f, side, midd, -PV_INFILL_IN + 0.06)
	_box_oriented(st, Vector3(pc.x, ground + 0.25, pc.y), basis, Vector3(0.12, 0.5, s1 - s0), PV_CONCRETE.darkened(0.12))
	# The door (2.4 m by 3.4 m, a round head) and two windows (1.6 m by 2.8 m on a 0.9 m sill) each
	# side of it, the openings' frames 0.08 m proud and their glass 0.04 m.
	var openings: Array[Vector3] = [Vector3(midd, 2.4, 0.0)]   # [s centre, width, sill]
	var room := (s1 - s0) * 0.5 - 2.0
	if room > 2.4:
		for d in [-1.0, 1.0]:
			openings.append(Vector3(midd + d * minf(room * 0.55 + 1.2, 4.6), 1.6, 0.9))
	if room > 6.2:
		for d in [-1.0, 1.0]:
			openings.append(Vector3(midd + d * minf(room * 0.55 + 1.2, 4.6) + d * 2.4, 1.2, 0.9))
	if bar:
		_uv2 = Vector2(M_LAMP_CODE, 0.0)
	for o in openings:
		var hgt := 3.4 if o.z == 0.0 else 2.8
		var x := o.x - (s0 + s1) * 0.5
		var cap := INF
		for i in segs + 1:
			var si := lerpf(s0, s1, float(i) / segs)
			if absf(si - o.x) <= o.y * 0.5 + 0.3:
				cap = minf(cap, under[i])
		var top := minf(ground + o.z + hgt, cap - 0.5)
		if top - (ground + o.z) < 1.2:
			continue
		var g := _pv_at(f, side, o.x, -PV_INFILL_IN + 0.04)
		_box_oriented(st, Vector3(g.x, (ground + o.z + top) * 0.5, g.y), basis, Vector3(0.04, top - ground - o.z, o.y), glass)
		# A round head: a half disc of glass over the opening.
		var hc := Vector3(g.x, top, g.y)
		var r := o.y * 0.5
		for j in 6:
			var a0 := PI * j / 6.0
			var a1 := PI * (j + 1) / 6.0
			var d0 := Vector3(u.x, 0.0, u.y) * cos(a0) * r + Vector3.UP * sin(a0) * r
			var d1 := Vector3(u.x, 0.0, u.y) * cos(a1) * r + Vector3.UP * sin(a1) * r
			_tri(st, hc, hc + d0, hc + d1, out3, glass)
			_tri(st, hc, hc + d1, hc + d0, out3, glass)
	_uv2 = Vector2(0.5, -1.0)
	for o in openings:
		var g := _pv_at(f, side, o.x, -PV_INFILL_IN + 0.08)
		# The frame's sill (doors: a step) and jambs.
		_box_oriented(st, Vector3(g.x, ground + maxf(o.z, 0.1) - 0.05, g.y), basis, Vector3(0.14, 0.1 if o.z > 0.0 else 0.2, o.y + 0.3), PV_CONCRETE.lightened(0.12))
	if not bar:
		return
	# Café tables in front of the bar under its arch: a row of round-ish tables, two chairs each,
	# a cream parasol over each; low, so the car can pass the arcade's face (not solid).
	var tables := maxi(2, floori((s1 - s0 - 2.0) / 3.2))
	for t in tables:
		var s := s0 + 1.6 + (s1 - s0 - 3.2) * (t + 0.5) / tables
		if absf(s - midd) < 1.8:
			continue
		var c := _pv_at(f, side, s, -PV_INFILL_IN + 1.6)
		_prop_room.post(c, 1.2)  # its parasol: no car is parked under it
		var y := terrain_height(c.x, c.y)
		_box_oriented(st, Vector3(c.x, y + 0.37, c.y), basis, Vector3(0.1, 0.74, 0.1), PV_STEEL.darkened(0.4))
		_box_oriented(st, Vector3(c.x, y + 0.76, c.y), basis, Vector3(0.7, 0.04, 0.7), PV_TABLE)
		for d in [-1.0, 1.0]:
			var ch: Vector2 = c + u * float(d) * 0.65
			_box_oriented(st, Vector3(ch.x, y + 0.23, ch.y), basis, Vector3(0.42, 0.46, 0.42), PV_CHAIR)
			var bk: Vector2 = c + u * float(d) * 0.86
			_box_oriented(st, Vector3(bk.x, y + 0.7, bk.y), basis, Vector3(0.42, 0.5, 0.06), PV_CHAIR)
		_box_oriented(st, Vector3(c.x, y + 1.4, c.y), basis, Vector3(0.05, 1.3, 0.05), PV_STEEL.darkened(0.4))
		var umb := _pv_at(f, side, s, -PV_INFILL_IN + 1.6)
		var uy := y + 2.15
		var rim: Array[Vector3] = []
		for j in 8:
			var ang := TAU * j / 8.0
			rim.append(Vector3(umb.x + cos(ang) * 1.2, uy - 0.35, umb.y + sin(ang) * 1.2))
		for j in 8:
			var p0 := rim[j]
			var p1 := rim[(j + 1) % 8]
			var apex := Vector3(umb.x, uy, umb.y)
			_tri(st, apex, p1, p0, ((p1 - apex).cross(p0 - apex)).normalized(), PV_PARASOL)
			_tri(st, apex, p0, p1, ((p0 - apex).cross(p1 - apex)).normalized(), PV_PARASOL.darkened(0.2))


## True when the bay centred at s on side is a bar's (PV_BARS).
func _pv_bar(side: int, s: float) -> bool:
	for b: Vector2 in PV_BARS:
		if int(b.x) == side and absf(b.y - s) < 6.0:
			return true
	return false


## Loop 3b: a garage door at each ramp top where R9 ended a service way (`garage_doors`): a
## concrete frame and a grey roller shutter across the way, solid.
func _build_garage_doors(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	for g: Dictionary in data.get("garage_doors", []):
		var c := Vector2(float(g["c"][0]), float(g["c"][1]))
		# a shutter R9 put half way down a ramp the map now sinks (SUNKEN style "ramp"): its site
		# and GARAGE_MOUTHS draw the mouth at the ramp's foot instead
		if _in_ramp_ring(c) or c.distance_squared_to(Landmarks.GPXZ_GARAGE_AT) < 0.01:
			continue
		var d := Vector2(float(g["d"][0]), float(g["d"][1])).normalized()
		var side := Vector2(-d.y, d.x)
		var w := float(g["w"])
		var y := float(g["y"])
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var at := c + d * 0.6
		_box_oriented(st, Vector3(at.x, y + 1.2, at.y), basis, Vector3(w, 2.4, 0.15), Color("#8e9196"))
		_box_oriented(st, Vector3(at.x, y + 2.65, at.y), basis, Vector3(w + 0.8, 0.5, 0.4), PORTAL_CONCRETE)
		for sgn in [-1.0, 1.0]:
			var p: Vector2 = at + side * sgn * (w * 0.5 + 0.2)
			_box_oriented(st, Vector3(p.x, y + 1.2, p.y), basis, Vector3(0.4, 2.4, 0.4), PORTAL_CONCRETE)
		var a := at - side * (w * 0.5 + 0.4)
		var b := at + side * (w * 0.5 + 0.4)
		_solid(&"garage_door", [Vector3(a.x, y - 0.5, a.y), Vector3(b.x, y - 0.5, b.y), Vector3(b.x, y + 2.9, b.y),
				Vector3(a.x, y - 0.5, a.y), Vector3(b.x, y + 2.9, b.y), Vector3(a.x, y + 2.9, a.y)])
	_uv2 = Vector2.ZERO


## Open car-park ramps whose way OSM maps on, between its walls, to a mouth the map doesn't
## have (F, 2026-11-08: "what is this by the Palace, it looks like a tunnel entrance"). On Plac
## Defilad, next to Metro Centrum's north pavilion, parking aisle 221935338 runs between walls
## 1341260301 down a 3-4 m pit (the GUGiK grid) and stopped at a blank wall: it is the entry ramp
## of the underground car park Plac Defilad 1 (260 spaces, 2.8 m clearance, entry from
## Marszałkowska). Each mouth: "c" the mouth's middle at the ramp's foot, "d" the way in (down
## the ramp), "w" its width between the walls, "top" the ramp's top (the height gauge and the P).
const GARAGE_MOUTHS := [
	# The Plac Defilad ramp's mouth now stands at the foot of its SUNKEN ramp (`defilad_ramp`), in the
	# walls' pink tile (`tile`); the height gauge 4 m down the ramp from its top.
	{"c": Vector2(-993.7, 252.35), "d": Vector2(0.338, 0.941), "w": 5.4, "top": Vector2(-1003.0, 225.8),
		"tile": Color("#c9a69b")},
	# Plac Powstańców Warszawy's car park (SUNKEN `powstancow_ramp`): the mouth in the ramp's south
	# end wall, bare concrete like the walls (its WJAZD board: centralny_ramp.gd).
	{"c": Vector2(-717.6, -161.4), "d": Vector2(0.2835, 0.959), "w": 5.2, "top": Vector2(-723.9, -182.8),
		"tile": Color("#cdcac2")},
]
const MOUTH_DARK := Color("#17181c")
const MOUTH_HAZARD := Color("#e0b22a")
const MOUTH_BLUE := Color("#1d4fa0")
const MOUTH_STEEL := Color("#6e7378")
## The opening's clear height (it shows 2.8 m on the gauge; the 10 m grid leaves the pit shallower).
const MOUTH_OPEN := 2.4
## How far the hood over the ramp's foot runs in from the mouth.
const MOUTH_HOOD := 4.0


## The car park's mouth at each ramp's foot (GARAGE_MOUTHS): a concrete hood over the foot with
## the dark opening, a lit strip and a hazard band on its face, a red and white barrier arm before
## it (solid: the car park itself isn't built), a blue P board on its roof, and at the ramp's
## top a striped "2,8 m" height gauge and a P post.
func _build_garage_mouths(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	for g: Dictionary in GARAGE_MOUTHS:
		var c: Vector2 = g["c"]
		if not _draws(c):
			continue
		var d: Vector2 = (g["d"] as Vector2).normalized()
		var side := Vector2(-d.y, d.x)
		var w := float(g["w"])
		var basis := Basis(Vector3.UP, atan2(-d.x, -d.y))
		var y := terrain_height(c.x, c.y)
		var open := y + MOUTH_OPEN
		# The hood over the ramp's last MOUTH_HOOD metres: a concrete box (its roof a little over the
		# opening, its sides and back standing on the car park, where the 10 m grid sinks the ground
		# towards the pit), the dark mouth on its face up the ramp.
		var mid := c + d * (MOUTH_HOOD * 0.5)
		var roof := open + 0.45
		var tile: Color = g.get("tile", PORTAL_CONCRETE)
		_box_oriented(st, Vector3(mid.x, (y - 0.6 + roof) * 0.5, mid.y), basis,
				Vector3(w + 0.9, roof - y + 0.6, MOUTH_HOOD), tile)
		_box_oriented(st, Vector3(mid.x, roof + 0.05, mid.y), basis, Vector3(w + 1.1, 0.1, MOUTH_HOOD + 0.2), WALL_COPING)
		var l0 := c - side * w * 0.5 - d * 0.02
		var r0 := c + side * w * 0.5 - d * 0.02
		_quad(st, Vector3(l0.x, y - 0.05, l0.y), Vector3(r0.x, y - 0.05, r0.y), Vector3(r0.x, open, r0.y),
				Vector3(l0.x, open, l0.y), Vector3(-d.x, 0.0, -d.y), MOUTH_DARK)
		# A warm lit strip just inside, along the opening's top.
		var lit := c - d * 0.05
		_box_oriented(st, Vector3(lit.x, open - 0.12, lit.y), basis, Vector3(w - 0.6, 0.06, 0.04), Color("#ffe3a6"))
		# The hazard band over the opening: yellow and black blocks.
		var band := c - d * 0.04
		var n := int(round(w / 0.6))
		for k in n:
			var p := band + side * ((k + 0.5) * w / n - w * 0.5)
			_box_oriented(st, Vector3(p.x, open + 0.17, p.y), basis, Vector3(w / n, 0.3, 0.06),
					MOUTH_HAZARD if k % 2 == 0 else MOUTH_DARK)
		# The barrier just before the mouth: a post on the right and its red and white arm across.
		var bar := c - d * 0.6
		var post := bar + side * (w * 0.5 - 0.35)
		_box_oriented(st, Vector3(post.x, y + 0.55, post.y), basis, Vector3(0.3, 1.1, 0.3), Color("#d9822b"))
		for k in 7:
			var p := bar + side * (w * 0.5 - 0.6 - (k + 0.5) * (w - 0.8) / 7.0)
			_box_oriented(st, Vector3(p.x, y + 0.95, p.y), basis, Vector3((w - 0.8) / 7.0, 0.1, 0.08),
					Color("#c23a32") if k % 2 == 0 else Color("#f2f2ee"))
		var a := bar - side * w * 0.5
		var b := bar + side * w * 0.5
		_solid(&"garage_door", [Vector3(a.x, y - 0.5, a.y), Vector3(b.x, y - 0.5, b.y), Vector3(b.x, open, b.y),
				Vector3(a.x, y - 0.5, a.y), Vector3(b.x, open, b.y), Vector3(a.x, open, a.y)])
		# The P board on the hood's roof, read from up the ramp and from over the car park.
		_mouth_p(st, Vector3(mid.x, roof + 0.75, mid.y), basis, 1.1)
		# The ramp's top: the height gauge across the way (a striped bar at 2.8 m), and a P post.
		var t: Vector2 = g["top"]
		var ty := terrain_height(t.x, t.y)
		for sgn in [-1.0, 1.0]:
			var p: Vector2 = t + side * sgn * (w * 0.5 + 0.3)
			_box_oriented(st, Vector3(p.x, ty + 1.6, p.y), basis, Vector3(0.14, 3.2, 0.14), MOUTH_STEEL)
		var m := int(round((w + 0.6) / 0.5))
		for k in m:
			var p := t + side * ((k + 0.5) * (w + 0.6) / m - (w + 0.6) * 0.5)
			_box_oriented(st, Vector3(p.x, ty + 2.95, p.y), basis, Vector3((w + 0.6) / m, 0.22, 0.1),
					MOUTH_HAZARD if k % 2 == 0 else MOUTH_DARK)
		var pp := t - side * (w * 0.5 + 1.1)
		_box_oriented(st, Vector3(pp.x, ty + 1.3, pp.y), basis, Vector3(0.08, 2.6, 0.08), MOUTH_STEEL)
		_mouth_p(st, Vector3(pp.x, ty + 2.6, pp.y), basis, 0.7)
	_uv2 = Vector2.ZERO


## A square blue board `s` metres with a white P on both faces, centred at `at` (basis: local x
## along the board, -z the way in).
func _mouth_p(st, at: Vector3, basis: Basis, s: float) -> void:
	_box_oriented(st, at, basis, Vector3(s, s, 0.08), MOUTH_BLUE)
	var u := s / 7.0
	# The P in a 4 x 5 cell grid: the stem, the bowl's top, right and middle bars.
	for face in [-1.0, 1.0]:
		var f: float = face * 0.05
		var flip: float = face
		var bars := [[-1.0, 0.0, 1.0, 5.0], [-0.5, 2.0, 2.0, 1.0], [1.0, 1.0, 1.0, 1.0], [-0.5, 0.0, 2.0, 1.0]]
		for r: Array in bars:
			var lx: float = float(r[0]) * u * flip
			var ly: float = (2.5 - float(r[1]) - float(r[3]) * 0.5) * u
			_box_oriented(st, at + basis * Vector3(lx, ly, f), basis, Vector3(float(r[2]) * u, float(r[3]) * u, 0.03), Color(1, 1, 1))


## Loop 3b: the aprons and their cell index (`terrain_height` reads them).
func _load_aprons() -> void:
	_aprons.clear()
	_apron_cells.clear()
	for a in data.get("aprons", []):
		var p: Array = a["p"]
		var d := Vector2(float(p[2]) - float(p[0]), float(p[3]) - float(p[1]))
		var length := maxf(d.length(), 0.01)
		d /= length
		var k := _aprons.size()
		_aprons.append(PackedFloat32Array([float(p[0]), float(p[1]), d.x, d.y, length, float(a["h"]), float(a["l"]),
				float(a["r"]), float(a.get("i", APRON_IN))]))
		var reach := maxf(float(a["l"]), float(a["r"])) + APRON_TAPER + length
		for cz in range(floori((float(p[1]) - reach) / FILL_CELL), floori((float(p[1]) + reach) / FILL_CELL) + 1):
			for cx in range(floori((float(p[0]) - reach) / FILL_CELL), floori((float(p[0]) + reach) / FILL_CELL) + 1):
				var key := (cx + 1024) * 4096 + cz + 1024
				var list: PackedInt32Array = _apron_cells.get(key, PackedInt32Array())
				list.append(k)
				_apron_cells[key] = list


## Loop 3a: where an approach stands above the terrain grid (the grid's blur at an abutment),
## a plain concrete face down each side of its corridor, so it doesn't float (a map baked
## before loop 3b; `_build_walls` draws the retaining walls instead).
func _build_fill_sides(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	var concrete := Color("#b8b2a7").darkened(0.1)
	for d in _fills:
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var right := Vector2(-(b - a).y, (b - a).x) / length
			for side in [-1.0, 1.0]:
				var off := float(d["r"]) if side > 0.0 else float(d["l"])
				var p0: Vector2 = a + right * side * off
				var p1: Vector2 = b + right * side * off
				var g0 := _grid_height(p0.x, p0.y)
				var g1 := _grid_height(p1.x, p1.y)
				if hs[i] - g0 < 0.35 and hs[i + 1] - g1 < 0.35:
					continue
				var n := Vector3(right.x * side, 0.0, right.y * side)
				_quad(st, Vector3(p0.x, minf(g0, hs[i]) - 0.3, p0.y), Vector3(p1.x, minf(g1, hs[i + 1]) - 0.3, p1.y),
						Vector3(p1.x, hs[i + 1] - 0.02, p1.y), Vector3(p0.x, hs[i] - 0.02, p0.y), n, concrete)
	_uv2 = Vector2.ZERO


## Loop 3a (R4): the tunnel pieces, for their heights (`tunnel_height`).
func _load_tunnels() -> void:
	_tunnels.clear()
	for piece in data.get("tunnels", {}).get("pieces", []):
		var pts := _pts(piece["p"])
		var cum := PackedFloat32Array([0.0])
		for k in range(1, pts.size()):
			cum.append(cum[k - 1] + pts[k].distance_to(pts[k - 1]))
		var box := Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			box = box.expand(q)
		_tunnels.append({"pts": pts, "cum": cum, "h": PackedFloat32Array(piece["h"]), "l": float(piece["l"]),
				"r": float(piece["r"]), "g": int(piece["g"]), "box": box.grow(maxf(float(piece["l"]), float(piece["r"])) + 1.0)})


## Loop 3a (R4): the height of tunnel t at a point (its nearest piece, projected), or the
## terrain if there is no such tunnel. The lane graph's tunnel edges use it (once per edge).
func tunnel_height(t: int, x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := INF
	var h := terrain_height(x, z)
	for d in _tunnels:
		if int(d["g"]) != t:
			continue
		var hit := _deck_hit(d, p)
		if hit.y < best:
			best = hit.y
			h = hit.x
	return h


## The highest roof over the grid cell holding a point, or NO_ROOF in the open.
func roof_height(x: float, z: float) -> float:
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz:
		return NO_ROOF
	return _roof[j * _roof_nx + i]


## Walk the roof cells crossed by a sightline. In each cell the lower of the two ray heights
## is enough to test its flat roof, even on a short or steep segment.
func roof_line_clear(from: Vector3, to: Vector3) -> bool:
	if _roof.is_empty():
		return true
	var x := (from.x - _roof_x0) / ROOF_CELL
	var z := (from.z - _roof_z0) / ROOF_CELL
	var dx := (to.x - from.x) / ROOF_CELL
	var dz := (to.z - from.z) / ROOF_CELL
	var i := floori(x)
	var j := floori(z)
	var step_x := int(signf(dx))
	var step_z := int(signf(dz))
	var stride_x := 1.0 / absf(dx) if dx != 0.0 else INF
	var stride_z := 1.0 / absf(dz) if dz != 0.0 else INF
	var next_x := absf(i + int(step_x > 0) - x) * stride_x if dx != 0.0 else INF
	var next_z := absf(j + int(step_z > 0) - z) * stride_z if dz != 0.0 else INF
	var enter := 0.0
	while true:
		var leave := minf(next_x, next_z)
		if i >= 0 and i < _roof_nx and j >= 0 and j < _roof_nz:
			var low_t := enter if from.y <= to.y else minf(leave, 1.0)
			if _roof[j * _roof_nx + i] > lerpf(from.y, to.y, low_t):
				return false
		if leave >= 1.0:
			return roof_height(to.x, to.z) <= to.y
		if next_x == leave:
			i += step_x
			next_x += stride_x
		if next_z == leave:
			j += step_z
			next_z += stride_z
		enter = leave
	return true


## Loop 3c: roof_height while the city is built: a sector's own grid during its build.
func _built_roof(x: float, z: float) -> float:
	if not _in_sector:
		return roof_height(x, z)
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz:
		return NO_ROOF
	return _scratch_roof[j * _roof_nx + i]


## The top of whatever stands within `radius` of a point: ground, bridge deck or roof.
## Nine samples, so a radius up to one cell can't slip between them.
func top_height(x: float, z: float, radius := 0.0) -> float:
	var h := ground_height(x, z)
	if radius <= 0.0:
		return maxf(h, roof_height(x, z))
	for sz in _SPREAD:
		for sx in _SPREAD:
			h = maxf(h, roof_height(x + sx * radius, z + sz * radius))
	return h


const _SPREAD := [-1.0, 0.0, 1.0]


## The tallest roof in the square `reach` m round (x, z), read every 8 m of the roof grid (or the
## ground's height there when nothing stands): the helicopter's height cap (heli.gd `ceiling_at`).
func tallest_near(x: float, z: float, reach: float) -> float:
	var top := ground_height(x, z)
	if _roof_nx <= 0 or _roof_nz <= 0:
		return top
	var i0 := clampi(floori((x - reach - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
	var i1 := clampi(floori((x + reach - _roof_x0) / ROOF_CELL), 0, _roof_nx - 1)
	var j0 := clampi(floori((z - reach - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
	var j1 := clampi(floori((z + reach - _roof_z0) / ROOF_CELL), 0, _roof_nz - 1)
	for j in range(j0, j1 + 1, 2):
		var row := j * _roof_nx
		for i in range(i0, i1 + 1, 2):
			top = maxf(top, _roof[row + i])
	return top


## The landmark (an index into landmark_info, or -1) a ray from the camera meets first:
## it walks the ray in 1 m steps against the roof grid (whatever stands in a cell is
## treated as filling it up to its top) and the ground.
func pick_landmark(origin: Vector3, dir: Vector3) -> int:
	if dir.y > -0.01:
		return -1
	var t := maxf(0.0, (origin.y - 340.0) / -dir.y)
	var end := t + 2600.0
	while t < end:
		var p := origin + dir * t
		var top := roof_height(p.x, p.z)
		if top != NO_ROOF and p.y <= top:
			return landmark_at(p.x, p.z)
		if p.y < terrain_height(p.x, p.z) - 0.5:
			return -1
		t += 1.0
	return -1


## The landmark (an index into landmark_info, or -1) whose model covers a point.
func landmark_at(x: float, z: float) -> int:
	if _pick.is_empty():
		return -1
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz:
		return -1
	return _pick.decode_u16((j * _roof_nx + i) * 2) - 1


## Marks the cell holding a point as at least `y` high.
func _roof_mark(x: float, z: float, y: float) -> void:
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz:
		return
	# Loop 3c: a sector's build marks its own grid (merged into _roof for its cells).
	if _in_sector:
		if y > _scratch_roof[j * _roof_nx + i]:
			_scratch_roof[j * _roof_nx + i] = y
	elif y > _roof[j * _roof_nx + i]:
		_roof[j * _roof_nx + i] = y


## A LoD2 triangle into the roof grid. Every corner marks its cell (that catches
## spires, chimneys and wall tops); roof triangles also give each cell centre
## they cover the roof's height there.
func _roof_triangle(a: Vector3, b: Vector3, c: Vector3, is_roof: bool, col := Color(0, 0, 0, 0)) -> void:
	_roof_mark(a.x, a.z, a.y)
	_roof_mark(b.x, b.z, b.y)
	_roof_mark(c.x, c.z, c.y)
	if not is_roof:
		if proxy_colours and col.a > 0.0:
			var m := (a + b + c) / 3.0
			_colour_mark(m.x, m.z, col, true, 0.0)
		return
	var d := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
	if absf(d) < 0.01:
		return
	# Only the cells whose centres lie inside the triangle's bounding box.
	var i0 := maxi(ceili((minf(a.x, minf(b.x, c.x)) - _roof_x0) / ROOF_CELL - 0.5), 0)
	var i1 := mini(floori((maxf(a.x, maxf(b.x, c.x)) - _roof_x0) / ROOF_CELL - 0.5), _roof_nx - 1)
	var j0 := maxi(ceili((minf(a.z, minf(b.z, c.z)) - _roof_z0) / ROOF_CELL - 0.5), 0)
	var j1 := mini(floori((maxf(a.z, maxf(b.z, c.z)) - _roof_z0) / ROOF_CELL - 0.5), _roof_nz - 1)
	for j in range(j0, j1 + 1):
		var z := _roof_z0 + (j + 0.5) * ROOF_CELL
		for i in range(i0, i1 + 1):
			var x := _roof_x0 + (i + 0.5) * ROOF_CELL
			var l1 := ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / d
			var l2 := ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / d
			var l3 := 1.0 - l1 - l2
			if l1 < -0.001 or l2 < -0.001 or l3 < -0.001:
				continue
			var y := l1 * a.y + l2 * b.y + l3 * c.y
			var k := j * _roof_nx + i
			if proxy_colours and col.a > 0.0:
				_colour_mark(x, z, col, false, y)
			if _in_sector:
				if y > _scratch_roof[k]:
					_scratch_roof[k] = y
			elif y > _roof[k]:
				_roof[k] = y


## A flat-roofed OpenStreetMap building into the roof grid.
func _roof_polygon(poly: PackedVector2Array, top: float, roof_col := Color(0, 0, 0, 0), wall_col := Color(0, 0, 0, 0)) -> void:
	var lo := Vector2(INF, INF)
	var hi := -lo
	for q in poly:
		_roof_mark(q.x, q.y, top)
		lo = lo.min(q)
		hi = hi.max(q)
	var i0 := maxi(ceili((lo.x - _roof_x0) / ROOF_CELL - 0.5), 0)
	var i1 := mini(floori((hi.x - _roof_x0) / ROOF_CELL - 0.5), _roof_nx - 1)
	var j0 := maxi(ceili((lo.y - _roof_z0) / ROOF_CELL - 0.5), 0)
	var j1 := mini(floori((hi.y - _roof_z0) / ROOF_CELL - 0.5), _roof_nz - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var p := Vector2(_roof_x0 + (i + 0.5) * ROOF_CELL, _roof_z0 + (j + 0.5) * ROOF_CELL)
			var k := j * _roof_nx + i
			if proxy_colours and roof_col.a > 0.0 and Geometry2D.is_point_in_polygon(p, poly):
				_colour_mark(p.x, p.y, roof_col, false, top)
				_colour_mark(p.x, p.y, wall_col, true, 0.0)
			if _in_sector:
				if top > _scratch_roof[k] and Geometry2D.is_point_in_polygon(p, poly):
					_scratch_roof[k] = top
			elif top > _roof[k] and Geometry2D.is_point_in_polygon(p, poly):
				_roof[k] = top


## The loading fix: the colour grids sized to the roof grid (empty until a build records them).
func _open_colours() -> void:
	if roof_rgba.size() != _roof.size():
		roof_rgba.resize(_roof.size())
		roof_rgba.fill(0)
		wall_rgba.resize(_roof.size())
		wall_rgba.fill(0)


## The loading fix: `col` for the cell holding a point: a wall's (`wall`), or a roof's at height `y`
## when it is the cell's highest so far (within a metre: a wall top or a spire's corner marks
## the height first) or the cell has no roof colour yet.
func _colour_mark(x: float, z: float, col: Color, wall: bool, y: float) -> void:
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz:
		return
	var k := j * _roof_nx + i
	var c := Color(col.r, col.g, col.b, 1.0).to_rgba32()
	if _in_sector:
		if wall:
			_scratch_wall[k] = c
		elif _scratch_rgba[k] == 0 or y >= _scratch_roof[k] - 1.0:
			_scratch_rgba[k] = c
	else:
		_open_colours()
		if wall:
			wall_rgba[k] = c
		elif roof_rgba[k] == 0 or y >= _roof[k] - 1.0:
			roof_rgba[k] = c


## The loading fix (sector_proxies.gd): the roof's and the wall's colour over the cell holding a
## point (alpha 0: none recorded).
func roof_colour(x: float, z: float) -> Color:
	return _grid_colour(roof_rgba, x, z)


func wall_colour(x: float, z: float) -> Color:
	return _grid_colour(wall_rgba, x, z)


func _grid_colour(grid: PackedInt32Array, x: float, z: float) -> Color:
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if grid.is_empty() or i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz or grid[j * _roof_nx + i] == 0:
		return Color(0, 0, 0, 0)
	return Color.hex(grid[j * _roof_nx + i])


var _rail_drape := false


## The surface a flat layer is laid on: the terrain, or the deck it was baked onto.
func _surface_height(x: float, z: float) -> float:
	if _tn >= 0:
		return tunnel_height(_tn, x, z)
	if _rail_drape:
		return rail_height(_dk, x, z)
	return deck_height(_dk, x, z) if _dk >= 0 else terrain_height(x, z)


# --- primitives -------------------------------------------------------------

func _tri(st, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color,
		ua := Vector2(-1, -1), ub := Vector2(-1, -1), uc := Vector2(-1, -1)) -> void:
	if _drape_bias >= 0.0:
		_draped_tri(st, a, b, c, col, 0)
		return
	var facing_viewer := (b - a).cross(c - a).dot(n) > 0.0
	if facing_viewer == CLOCKWISE_FRONT:
		var t := b
		b = c
		c = t
		var tu := ub
		ub = uc
		uc = tu
	for v in [[a, ua], [b, ub], [c, uc]]:
		st.set_color(col)
		st.set_normal(n)
		st.set_uv(v[1])
		st.set_uv2(_uv2)
		st.add_vertex(v[0])


## A flat-layer triangle laid on the ground: split until no edge is longer than
## the terrain grid, then lifted to the surface (its own y is the layer offset).
func _draped_tri(st, a: Vector3, b: Vector3, c: Vector3, col: Color, depth: int) -> void:
	if _in_sector and not _touches(a, b, c, COVER_REACH if _cover_on else 0.01):
		return  # loop 3c: no piece of it can lie in the sector being built
	# Split the longest edge in two until every edge fits the terrain grid; long thin
	# strips (rails, lane lines) then cost a handful of triangles, not thousands.
	var ab := Vector2(a.x - b.x, a.z - b.z).length()
	var bc := Vector2(b.x - c.x, b.z - c.z).length()
	var ca := Vector2(c.x - a.x, c.z - a.z).length()
	if maxf(ab, maxf(bc, ca)) > _drape_edge(a, b, c) and depth < 16 and not _t_h.is_empty():
		if ab >= bc and ab >= ca:
			var m := (a + b) * 0.5
			_draped_tri(st, a, m, c, col, depth + 1)
			_draped_tri(st, m, b, c, col, depth + 1)
		elif bc >= ca:
			var m := (b + c) * 0.5
			_draped_tri(st, a, b, m, col, depth + 1)
			_draped_tri(st, a, m, c, col, depth + 1)
		else:
			var m := (c + a) * 0.5
			_draped_tri(st, a, b, m, col, depth + 1)
			_draped_tri(st, m, b, c, col, depth + 1)
		return
	if depth < 16 and _dk < 0 and _tn < 0 and not _rail_drape and not _t_h.is_empty():
		var sab := _edge_sag(a, b, ab)
		var sbc := _edge_sag(b, c, bc)
		var sca := _edge_sag(c, a, ca)
		if maxf(sab, maxf(sbc, sca)) > DRAPE_SAG:
			if sab >= sbc and sab >= sca:
				_draped_tri(st, a, (a + b) * 0.5, c, col, depth + 1)
				_draped_tri(st, (a + b) * 0.5, b, c, col, depth + 1)
			elif sbc >= sca:
				_draped_tri(st, a, b, (b + c) * 0.5, col, depth + 1)
				_draped_tri(st, a, (b + c) * 0.5, c, col, depth + 1)
			else:
				_draped_tri(st, a, b, (c + a) * 0.5, col, depth + 1)
				_draped_tri(st, (c + a) * 0.5, b, c, col, depth + 1)
			return
	_emit_draped(st, a, b, c, col)


## How far the ground stands off the middle of a draped edge (m). A piece of road follows the ground at its
## corners only, and over the crest of a bank its 10 m lay up to 0.6 m inside the ground, a wedge of pavement
## in the road (Aleja „Solidarności”, 2026-12-31). Judged by the edge alone, so the two triangles
## that share it are cut at the same points and no crack opens between them.
const DRAPE_SAG := 0.06
const DRAPE_SAG_EDGE := 2.0
func _edge_sag(a: Vector3, b: Vector3, length: float) -> float:
	if length < DRAPE_SAG_EDGE:
		return 0.0
	return absf(terrain_height((a.x + b.x) * 0.5, (a.z + b.z) * 0.5) - (terrain_height(a.x, a.z) + terrain_height(b.x, b.z)) * 0.5)


## The longest edge a draped triangle keeps (m): the terrain grid's, or for the railway's ballast
## and gravel (`_exact_strip`) in the cutting's cells, drawn in 2 m sub-cells (rail_cut.gd SUB),
## the sub-cells' own size, so the pieces bend where its banks and floor do. Only in the cutting:
## elsewhere the 10 m pieces sag a few centimetres (their bias covers it), and the aprons' 1 m
## sub-cells map-wide would have cost ~400k triangles. The rails keep their pieces (bias 0.46).
func _drape_edge(a: Vector3, b: Vector3, c: Vector3) -> float:
	if not _exact_strip or _dk >= 0 or _tn >= 0 or _layer == L_RAIL:
		return 12.0
	if not (_cut.has(Vector2(a.x, a.z)) or _cut.has(Vector2(b.x, b.z)) or _cut.has(Vector2(c.x, c.z))):
		return 12.0
	_fine_index()
	if _fine_cells.is_empty():
		return 12.0
	var step := float(_terrain["step"])
	var fine := 0
	for p: Vector3 in [a, b, c]:
		var key := Vector2i(floori((p.x - float(_terrain["x0"])) / step), floori((p.z - float(_terrain["z0"])) / step))
		fine = maxi(fine, int(_fine_cells.get(key, 0)))
	return 12.0 if fine == 0 else maxf(step / fine, step / RailCut.SUB) * 1.2


## One flat-layer triangle lifted onto the surface (each corner's own y is the layer offset),
## wound to face up, with the layer's bias and id and the street axes in the UVs. Loop 3d-2a: true
## when it was noted as covering the ground (`_cover_on`).
func _emit_draped(st, a: Vector3, b: Vector3, c: Vector3, col: Color) -> bool:
	var p := [a, b, c]
	# On a raised floor (SUNKEN `raise`) a fill lies on that floor, over the grid the site's slab hides, when
	# the whole triangle is on it; one reaching past its edge lies on the drawn ground (under the slab, or on
	# the water beyond its wall), never as a slope down the wall.
	var raised := _on_grid and _dk < 0 and _tn < 0 and sunk_raised(a.x, a.z) and sunk_raised(b.x, b.z) \
			and sunk_raised(c.x, c.z)
	for k in 3:
		var v: Vector3 = p[k]
		var h := _surface_height(v.x, v.z)
		if _on_grid and _dk < 0 and _tn < 0:
			# Never under the drawn ground (map round 2: the drawn ground, which follows an
			# apron in its sub-cells).
			# Inside a SUNKEN ring the drawn ground is the ring's floor, under the grid: a fill
			# there lies on that floor (at the Arka's cut the embankment's grass stood up over
			# the floor in spikes along the cheek walls, F 2026-11-21).
			var drawn := _drawn_height(v.x, v.z)
			h = drawn if _in_sunk_grown(v.x, v.z) and not raised else maxf(h, drawn)
		p[k] = Vector3(v.x, h + v.y, v.z)
	if ((p[1] - p[0]).cross(p[2] - p[0]).dot(Vector3.UP) > 0.0) == CLOCKWISE_FRONT:
		p = [p[0], p[2], p[1]]
	var noted := false
	if _cover_on and _layer == L_ROAD and _dk < 0 and _tn < 0:
		_asphalt.add(Vector2(p[0].x, p[0].z), Vector2(p[1].x, p[1].z), Vector2(p[2].x, p[2].z))
	if _cover_on and _dk < 0 and _tn < 0:
		# Loop 3d-2a: a triangle of a layer that hides the ground, noted if it lies at the ground's
		# height (game/tools/check_ground.gd reads the meshes by the same rule).
		var mid: Vector3 = (p[0] + p[1] + p[2]) / 3.0
		var dy := mid.y - _grid_height(mid.x, mid.z)
		if dy >= COVER_GRADE.x and dy <= COVER_GRADE.y:
			_cover_add(PackedVector2Array([Vector2(p[0].x, p[0].z), Vector2(p[1].x, p[1].z), Vector2(p[2].x, p[2].z)]))
			noted = true
		cover_biases[snappedf(_drape_bias, 0.0001)] = true
	elif not _cover_on and _drape_bias >= 0.0:
		other_biases[snappedf(_drape_bias, 0.0001)] = true
	var axis := _axis if _axis != Vector2.ZERO else CITY_GRID
	for v in p:
		st.set_color(col)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(_drape_bias, _layer))
		var local := Vector2(v.x, v.z) - _axis_origin
		st.set_uv2(Vector2(local.dot(axis) - _along0, axis.cross(local) - _across0))
		st.add_vertex(v)
	return noted


func _quad(st, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_tri(st, a, b, c, n, col)
	_tri(st, a, c, d, n, col)


func _pts(flat_list: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat_list.size() - 1, 2):
		out.append(Vector2(flat_list[i], flat_list[i + 1]))
	return out


func _fill(st, poly: PackedVector2Array, y: float, col: Color, level := Callable(), normal := Vector3.UP) -> void:
	if poly.size() < 3:
		return
	if Landmarks.era == 1930 and (col == COL["road"] or col == COL["road_minor"]) and _era_1930_at(poly[0]):
		col = SETTS
	var idx := Geometry2D.triangulate_polygon(poly)
	for i in range(0, idx.size(), 3):
		var a := poly[idx[i]]
		var b := poly[idx[i + 1]]
		var c := poly[idx[i + 2]]
		if level.is_valid():
			_tri(st, Vector3(a.x, y + level.call(a), a.y), Vector3(b.x, y + level.call(b), b.y),
					Vector3(c.x, y + level.call(c), c.y), normal, col)
		else:
			_tri(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), normal, col)


## Loop 3b-2: a polygon laid exactly on the terrain grid's own triangles (the two per cell that
## _build_ground draws), for the areas (water, grass, parks, plazas, sand) and the sandbars.
## The drape's pieces (up to 12 m, each a plane through three terrain points) cut under the
## grid's folds, and there the bare earth poked through as jagged beige patches: the 10 m
## grid holds the river's sandbars and a ridge along Most Poniatowskiego's piers (the "torn
## paper" sandbars in the river), lumps in the parks (game/tools/check_drape.gd). Cells the
## outline doesn't cross go in whole (two triangles), the ones it crosses are clipped. Off
## the grid (a flat world) or when not draping it is `_fill`.
func _fill_on_grid(st, poly: PackedVector2Array, y: float, col: Color) -> void:
	if poly.size() < 3 or _t_h.is_empty() or _drape_bias < 0.0:
		_fill(st, poly, y, col)
		return
	_on_grid = true
	_fill_grid_cells(st, poly, y, col)
	_on_grid = false


## While _fill_on_grid lays a polygon: its corners never go under the drawn ground.
var _on_grid := false


## _fill_on_grid's work: the grid cells under the polygon's box, whole or clipped.
func _fill_grid_cells(st, poly: PackedVector2Array, y: float, col: Color) -> void:
	var step := float(_terrain["step"])
	var gx := float(_terrain["x0"])
	var gz := float(_terrain["z0"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	var lo := poly[0]
	var hi := poly[0]
	for p in poly:
		lo = lo.min(p)
		hi = hi.max(p)
	var i0 := clampi(floori((lo.x - gx) / step), 0, nx - 2)
	var i1 := clampi(floori((hi.x - gx) / step), 0, nx - 2)
	var j0 := clampi(floori((lo.y - gz) / step), 0, nz - 2)
	var j1 := clampi(floori((hi.y - gz) / step), 0, nz - 2)
	if _in_sector:
		# Loop 3c: only the cells that reach into the sector being built (the others' pieces
		# all have their centres outside it).
		i0 = maxi(i0, floori((_sector_rect.position.x - gx) / step) - 1)
		i1 = mini(i1, floori((_sector_rect.end.x - gx) / step) + 1)
		j0 = maxi(j0, floori((_sector_rect.position.y - gz) / step) - 1)
		j1 = mini(j1, floori((_sector_rect.end.y - gz) / step) + 1)
		if i0 > i1 or j0 > j1:
			return
	var w := i1 - i0 + 1
	var h := j1 - j0 + 1
	var crossed := PackedByteArray()
	crossed.resize(w * h)
	var n := poly.size()
	for k in n:
		_mark_cells(crossed, (poly[k] - Vector2(gx, gz)) / step - Vector2(i0, j0),
				(poly[(k + 1) % n] - Vector2(gx, gz)) / step - Vector2(i0, j0), w, h)
	_fine_index()
	for j in h:
		var z := gz + (j0 + j) * step
		for i in w:
			var x := gx + (i0 + i) * step
			var a := Vector2(x, z)
			var b := Vector2(x + step, z)
			var c := Vector2(x + step, z + step)
			var d := Vector2(x, z + step)
			if _fine_cells.has(Vector2i(i0 + i, j0 + j)):
				# Map round 2 (D5): a cell an apron reaches is drawn in sub-cells; lay the
				# polygon on their triangles, each clipped.
				var sub: int = _fine_cells[Vector2i(i0 + i, j0 + j)]
				var s := step / sub
				for sj in sub:
					for si in sub:
						var sa := Vector2(x + si * s, z + sj * s)
						var sb := sa + Vector2(s, 0)
						var sc := sa + Vector2(s, s)
						var sd := sa + Vector2(0, s)
						for tri in [PackedVector2Array([sa, sb, sc]), PackedVector2Array([sa, sc, sd])]:
							for piece in Geometry2D.intersect_polygons(tri, poly):
								var pidx := Geometry2D.triangulate_polygon(piece)
								for t in range(0, pidx.size(), 3):
									var p0 := piece[pidx[t]]
									var p1 := piece[pidx[t + 1]]
									var p2 := piece[pidx[t + 2]]
									if absf((p1 - p0).cross(p2 - p0)) < 0.0002:
										continue
									if _layer == L_GREEN and _in_bare((p0 + p1 + p2) / 3.0):
										continue
									_emit_draped(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), col)
				continue
			if crossed[j * w + i] == 0:
				if Geometry2D.is_point_in_polygon(Vector2(x + step * 0.5, z + step * 0.5), poly):
					var upper := _emit_draped(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), col)
					var lower := _emit_draped(st, Vector3(a.x, y, a.y), Vector3(c.x, y, c.y), Vector3(d.x, y, d.y), col)
					if upper and lower:
						_cover_whole[Vector2i(i0 + i, j0 + j)] = true  # loop 3d-2a
				continue
			# The cell's two triangles (the diagonal _grid_height uses), each clipped.
			for tri in [PackedVector2Array([a, b, c]), PackedVector2Array([a, c, d])]:
				for piece in Geometry2D.intersect_polygons(tri, poly):
					var idx := Geometry2D.triangulate_polygon(piece)
					for t in range(0, idx.size(), 3):
						var p0 := piece[idx[t]]
						var p1 := piece[idx[t + 1]]
						var p2 := piece[idx[t + 2]]
						if absf((p1 - p0).cross(p2 - p0)) < 0.0002:
							continue
						_emit_draped(st, Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), col)


## Marks the cells of a w x h grid (cell units, from its corner) that the segment p-q passes
## through: a grid walk, one cell at a time.
static func _mark_cells(mask: PackedByteArray, p: Vector2, q: Vector2, w: int, h: int) -> void:
	var ci := floori(p.x)
	var cj := floori(p.y)
	var ei := floori(q.x)
	var ej := floori(q.y)
	var d := q - p
	var si := 1 if d.x > 0.0 else -1
	var sj := 1 if d.y > 0.0 else -1
	var tdx := absf(1.0 / d.x) if absf(d.x) > 1e-9 else INF
	var tdz := absf(1.0 / d.y) if absf(d.y) > 1e-9 else INF
	var tmx := ((ci + 1 - p.x) if d.x > 0.0 else (p.x - ci)) * tdx if tdx != INF else INF
	var tmz := ((cj + 1 - p.y) if d.y > 0.0 else (p.y - cj)) * tdz if tdz != INF else INF
	for guard in 100000:
		if ci >= 0 and cj >= 0 and ci < w and cj < h:
			mask[cj * w + ci] = 1
		if ci == ei and cj == ej:
			return
		if tmx < tmz:
			if tmx > 1.0:
				return
			tmx += tdx
			ci += si
		else:
			if tmz > 1.0:
				return
			tmz += tdz
			cj += sj


func _disc(st, p: Vector2, r: float, y: float, col: Color, segments := 8) -> void:
	var centre := Vector3(p.x, y, p.y)
	for i in segments:
		var a0 := TAU * i / segments
		var a1 := TAU * (i + 1) / segments
		_tri(st, centre, Vector3(p.x + cos(a0) * r, y, p.y + sin(a0) * r),
				Vector3(p.x + cos(a1) * r, y, p.y + sin(a1) * r), Vector3.UP, col)


## Loop 3b-2: strips laid at this depth bias or less (footways, cycle paths, steps: just over the
## areas) follow the grid's triangles exactly; the ones higher up (roads 0.3, markings) keep the
## 10 m pieces, their bias covers any sag.
const EXACT_STRIP_BIAS := 0.12
## Flicker fix (F's phone videos, 2026-11-07): the railway's flat layers (the cutting's floor, the
## tracks' gravel shoulders and dark beds, the rails) keep their corners on or over the drawn
## ground, and in the cutting bend with its 2 m sub-cells (`_drape_edge`). In 10 m pieces they
## sagged up to a metre under it (the cutting's banks and floor bend between the grid's points),
## and from the helicopter the beige ground tore through the ballast and cut the rails into
## dashes that crawled as the view moved. check_drape.gd's rail pass counts what it still hides.
var _exact_strip := false


## A polyline as a flat band; square caps overlap at the joints.
func _strip(st, poly: PackedVector2Array, width: float, y: float, col: Color, extend := true, level := Callable(), post_road := false) -> void:
	if Landmarks.era == 1930 and poly.size() > 0 and (col == COL["road"] or col == COL["road_minor"]) and _era_1930_at(poly[0]):
		col = SETTS
	var hw := width * 0.5
	var run := _along_start
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var d := b - a
		if d.length() < 0.01:
			continue
		var dir := d.normalized()
		_axis = dir
		# The ballast's street.y is the offset from the track's centre line, so ground.gdshader
		# draws the two rails along it at any zoom (railway step 3: 0.2 m rail strips under a
		# pixel read as dashes); its street.x the distance run along the track (`_along0`).
		_across0 = (-a.x * dir.y + a.y * dir.x) if _layer == L_BALLAST or _layer == L_TRACK or _layer == L_GUTTER else 0.0
		_along0 = (a.x * dir.x + a.y * dir.y - run) if _layer == L_BALLAST else 0.0
		run += d.length()
		if extend:
			a -= dir * hw
			b += dir * hw
		var side := Vector2(-dir.y, dir.x) * hw
		if post_road:
			_posts.road(PackedVector2Array([a + side, b + side, b - side, a - side]))
		if level.is_valid():
			var n := maxi(1, ceili(a.distance_to(b) / PLATFORM_DECK_STEP))
			for j in n:
				var p := a.lerp(b, float(j) / n)
				var q := a.lerp(b, float(j + 1) / n)
				_fill(st, PackedVector2Array([p + side, q + side, q - side, p - side]), y, col, level)
			continue
		if _drape_bias >= 0.0 and _drape_bias <= EXACT_STRIP_BIAS and _dk < 0 and _tn < 0 and not _t_h.is_empty():
			# Loop 3b-2: a footway, cycle path or flight of steps on the ground follows the grid's
			# own triangles (clipped to them, as the areas are), so it never sags under the area
			# it crosses (the Praga beach's footpath was dashed by its sand; check_drape.gd).
			_on_grid = true
			_fill_grid_cells(st, PackedVector2Array([a + side, b + side, b - side, a - side]), y, col)
			_on_grid = false
			continue
		# Draped: cut into pieces no longer than the terrain grid, so a long thin strip
		# costs two triangles per piece instead of a fan of slivers.
		var pieces := maxi(1, ceili(a.distance_to(b) / 10.0)) if _drape_bias >= 0.0 else 1
		# The railway's layers in the cutting: their corners never under the drawn ground
		# (`_emit_draped`). Only there: the drawn ground's height costs the cut's own lookups, and
		# map-wide it made the build (and check_drape) minutes slower for a few hundred m2.
		_on_grid = _exact_strip and _dk < 0 and _tn < 0 and _cut.touches(Rect2(a, Vector2.ZERO).expand(b).grow(hw))
		# A rail bed piece where the grid bends under it (RAIL_GRID_BENT) takes the grid cells' exact
		# drape: as one straight piece it sagged under the grid's two triangles a cell where the
		# ground falls 1-3 m within one, and the ground covered the sleepers (Powiśle behind the
		# club, F's reel pins 10-11 Dec). Only those pieces: the clipping adds triangles.
		var may_bend := _exact_strip and not _on_grid and _drape_bias >= 0.0 and _dk < 0 and _tn < 0 and not _t_h.is_empty()
		for k in pieces:
			var p := a.lerp(b, float(k) / pieces)
			var q := a.lerp(b, float(k + 1) / pieces)
			if may_bend and _grid_bent(p, q, hw):
				_on_grid = true
				_fill_grid_cells(st, PackedVector2Array([p + side, q + side, q - side, p - side]), y, col)
				_on_grid = false
				continue
			_quad(st, Vector3(p.x + side.x, y, p.y + side.y), Vector3(q.x + side.x, y, q.y + side.y),
					Vector3(q.x - side.x, y, q.y - side.y), Vector3(p.x - side.x, y, p.y - side.y), Vector3.UP, col)
		_on_grid = false
	_axis = Vector2.ZERO
	_across0 = 0.0
	_along0 = 0.0


## Flat triangles in plan, filed under CELL m cells: what the strips of the asphalt's wear are fitted to.
class PlanTris:
	const CELL := 10.0
	var corners := PackedVector2Array()
	var _cells: Dictionary[Vector2i, Array] = {}

	func clear() -> void:
		corners.clear()
		_cells.clear()

	func add(a: Vector2, b: Vector2, c: Vector2) -> void:
		var lo := a.min(b).min(c)
		var hi := a.max(b).max(c)
		for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
			for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
				var key := Vector2i(cx, cz)
				if not _cells.has(key):
					_cells[key] = []
				_cells[key].append(corners.size())
		corners.append(a)
		corners.append(b)
		corners.append(c)

	## The triangles that reach into the strip `hw` m each side of the line from p along dir, in the
	## strip's own frame (metres along, metres across).
	func along(p: Vector2, dir: Vector2, length: float, hw: float) -> PackedVector2Array:
		var side := Vector2(-dir.y, dir.x)
		var q := p + dir * length
		var lo := p.min(q) - Vector2(hw, hw)
		var hi := p.max(q) + Vector2(hw, hw)
		var out := PackedVector2Array()
		var seen := {}
		for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
			for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
				for k: int in _cells.get(Vector2i(cx, cz), []):
					if seen.has(k):
						continue
					seen[k] = true
					var a := corners[k] - p
					var b := corners[k + 1] - p
					var c := corners[k + 2] - p
					a = Vector2(a.dot(dir), a.dot(side))
					b = Vector2(b.dot(dir), b.dot(side))
					c = Vector2(c.dot(dir), c.dot(side))
					var from := a.min(b).min(c)
					var to := a.max(b).max(c)
					if to.x > 0.0 and from.x < length and to.y > -hw and from.y < hw:
						out.append(a)
						out.append(b)
						out.append(c)
		return out


## The asphalt laid on the ground so far (the road layer's triangles, noted by `_emit_draped` while the
## layers that cover the ground are laid), and the gutters' strips (`_note_gutters`).
var _asphalt := PlanTris.new()
var _gutters := PlanTris.new()


## Every gutter's strip, before the first is laid: the wheel tracks end where one begins.
func _note_gutters() -> void:
	_gutters.clear()
	for m in data.get("markings", []):
		if m["k"] != "gutter" or int(m.get("dk", -1)) >= 0:
			continue
		var poly := _pts(m["p"])
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			if a.distance_to(b) < 0.01 or (_in_sector and not _touches(Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y),
					Vector3(a.x, 0, a.y), COVER_REACH + GUTTER_W)):
				continue
			var side := (b - a).normalized().orthogonal() * GUTTER_W * 0.5
			_gutters.add(a + side, b + side, b - side)
			_gutters.add(a + side, b - side, a - side)


## A strip of the asphalt's wear on the ground: road colour that never leaves the asphalt drawn under it.
## Each piece is as wide as `width` and the asphalt round the line allow, on either side by itself, and
## there is none where the line has no asphalt. A gutter runs along the kerb, half of it over the road's
## edge: laid whole it painted the ground there grey wherever the kerb stood back or was missing. With
## `beside` (the wheel tracks) the strip also ends where a gutter begins: laid over each other, the two
## shades fought for the same pixels. Pieces are cut every 10 m from the line's own start, so a sector
## lays the same ones as the whole city.
func _wear_strip(st, poly: PackedVector2Array, width: float, y: float, col: Color, beside: bool) -> void:
	var hw := width * 0.5
	for i in poly.size() - 1:
		var a := poly[i]
		var length := a.distance_to(poly[i + 1])
		if length < 0.01:
			continue
		var dir := (poly[i + 1] - a) / length
		var side := Vector2(-dir.y, dir.x)
		_axis = dir
		_across0 = -a.x * dir.y + a.y * dir.x
		var pieces := maxi(1, ceili(length / 10.0))
		var step := length / pieces
		for k in pieces:
			var p := a + dir * (step * k)
			var q := p + dir * step
			if _in_sector and not _touches(Vector3(p.x, 0, p.y), Vector3(q.x, 0, q.y), Vector3(p.x, 0, p.y), hw + 0.1):
				continue
			var none := PackedVector2Array()
			var rows := _wear_rows(_asphalt.along(p, dir, step, hw), _gutters.along(p, dir, step, hw) if beside else none, step, hw)
			for r in rows.size() - 1:
				var u := rows[r]
				var v := rows[r + 1]
				if u.y >= u.z or v.y >= v.z:
					continue
				var p0 := p + dir * u.x
				var q0 := p + dir * v.x
				var pr := p0 + side * u.z
				var qr := q0 + side * v.z
				var ql := q0 + side * v.y
				var pl := p0 + side * u.y
				_quad(st, Vector3(pr.x, y, pr.y), Vector3(qr.x, y, qr.y), Vector3(ql.x, y, ql.y), Vector3(pl.x, y, pl.y), Vector3.UP, col)
	_axis = Vector2.ZERO
	_across0 = 0.0


## The strip's edges along a piece `length` m long: rows of (metres along, left edge, right edge), left =
## right where there is no strip, as few rows as keep the edges within WEAR_FIT m of the true ones. `on` is
## the asphalt and `off` the gutters it must keep out of, both in the piece's frame.
const WEAR_FIT := 0.02
static func _wear_rows(on: PackedVector2Array, off: PackedVector2Array, length: float, hw: float) -> PackedVector3Array:
	var rows := PackedVector3Array()
	if on.is_empty():
		return rows
	var stops := PackedFloat32Array([0.0, length])
	# A corner by the strip is where its edge turns, or the asphalt starts or ends.
	for list: PackedVector2Array in [on, off]:
		for v in list:
			if absf(v.y) <= hw + 0.3:
				for u: float in [v.x - 0.02, v.x + 0.02]:
					if u > 0.0 and u < length:
						stops.append(u)
	var even := ceili(length / 2.5)
	for k in range(1, even):
		stops.append(length * k / even)
	stops.sort()
	var all := PackedVector3Array()
	for u in stops:
		if all.is_empty() or u - all[-1].x > 0.005:
			all.append(_wear_row(on, off, u, hw))
	# Leave out the rows a straight edge between their neighbours already gives.
	rows.append(all[0])
	var from := 0
	while from < all.size() - 1:
		var to := from + 1
		while to + 1 < all.size() and _straight_rows(all, from, to + 1):
			to += 1
		rows.append(all[to])
		from = to
	return rows


static func _straight_rows(all: PackedVector3Array, from: int, to: int) -> bool:
	var a := all[from]
	var b := all[to]
	for k in range(from + 1, to):
		var at := a.lerp(b, (all[k].x - a.x) / (b.x - a.x))
		if absf(at.y - all[k].y) > WEAR_FIT or absf(at.z - all[k].z) > WEAR_FIT or (all[k].y >= all[k].z) != (a.y >= a.z):
			return false
	return (a.y >= a.z) == (b.y >= b.z)


## The strip across the line at `u` m along it: the asphalt that holds the line, or the nearest to it, up
## to the first gutter on each side.
static func _wear_row(on: PackedVector2Array, off: PackedVector2Array, u: float, hw: float) -> Vector3:
	var spans := _spans_at(on, u, hw)
	if spans.is_empty():
		return Vector3(u, 0.0, 0.0)
	var left := spans[0].x
	var right := spans[0].y
	for s in spans:
		if maxf(s.x, -s.y) < maxf(left, -right):
			left = s.x
			right = s.y
	var grown := true
	while grown:
		grown = false
		for s in spans:
			if s.x <= right + 0.01 and s.y >= left - 0.01 and (s.x < left or s.y > right):
				left = minf(left, s.x)
				right = maxf(right, s.y)
				grown = true
	left = maxf(left, -hw)
	right = minf(right, hw)
	for s in _spans_at(off, u, hw):
		if s.x > 0.0:
			right = minf(right, s.x)
		elif s.y < 0.0:
			left = maxf(left, s.y)
		else:
			right = left
	return Vector3(u, left, right) if right > left else Vector3(u, 0.0, 0.0)


## The stretches (from, to; metres across) of the triangles' cut at `u` m along the strip.
static func _spans_at(tris: PackedVector2Array, u: float, hw: float) -> PackedVector2Array:
	var spans := PackedVector2Array()
	for k in range(0, tris.size(), 3):
		var lo := INF
		var hi := -INF
		for e in 3:
			var a := tris[k + e]
			var b := tris[k + (e + 1) % 3]
			if (a.x <= u) != (b.x <= u):
				var v := lerpf(a.y, b.y, (u - a.x) / (b.x - a.x))
				lo = minf(lo, v)
				hi = maxf(hi, v)
		if lo < hi and hi > -hw and lo < hw:
			spans.append(Vector2(lo, hi))
	return spans


# --- layers -------------------------------------------------------------------

## A rail bed piece over the grid sags under it when the grid bends between its ends by more than this.
const RAIL_GRID_BENT := 0.12


## Whether the grid under strip a-b (half width hw) bends away from the straight line between its ends'
## heights by more than RAIL_GRID_BENT m: sampled every 2.5 m along both edges and the middle.
func _grid_bent(a: Vector2, b: Vector2, hw: float) -> bool:
	if _t_h.is_empty():
		return false
	var d := b - a
	var l := d.length()
	if l < 0.01:
		return false
	var side := Vector2(-d.y, d.x) / l * hw
	for off: Vector2 in [Vector2.ZERO, side, -side]:
		var ha := _grid_height(a.x + off.x, a.y + off.y)
		var hb := _grid_height(b.x + off.x, b.y + off.y)
		var n := maxi(2, ceili(l / 2.5))
		for k in range(1, n):
			var t := float(k) / n
			var p := a.lerp(b, t) + off
			if absf(_grid_height(p.x, p.y) - lerpf(ha, hb, t)) > RAIL_GRID_BENT:
				return true
	return false


## The map ends like a diorama: earth walls drop from the terrain edge.
func _build_edges(st) -> void:
	var step := float(_terrain["step"])
	var x0 := float(_terrain["x0"])
	var z0 := float(_terrain["z0"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	var bottom: float = Array(_t_h).min() - 14.0
	var top_col := Color("#7d6a52")
	var soil := Color("#6a503b")
	var deep := Color("#45342a")
	# Loop 3d-1: the walls stand on the map's edge, not the grid's: the demo box's grid reaches
	# 4 m past its north edge, past the sector grid too (check_streaming: walls in no sector).
	# Where the grid ends on the edge (the first box) this is the same as before.
	# Map north: one wall per side of the map's outline (six with the north extension). Along a
	# side the corners are the grid's columns or rows; at a convex corner of the outline the wall
	# runs on to the grid's next node past it (as the box's four always did), at the inner corner
	# it stops on the corner (past it would stand inside the map).
	var lx1 := x0 + (nx - 1) * step
	var lz1 := z0 + (nz - 1) * step
	var ring := map_outline()
	var sides := []
	for k in ring.size():
		var a := ring[k - 1]
		var c := ring[k]
		var along_x := absf(c.x - a.x) > absf(c.y - a.y)
		var mid := (a + c) * 0.5
		var n := Vector3.ZERO
		if along_x:
			n = Vector3.FORWARD if not in_map(mid + Vector2(0, -1)) else Vector3.BACK
		else:
			n = Vector3.LEFT if not in_map(mid + Vector2(-1, 0)) else Vector3.RIGHT
		var fixed := clampf(a.y if along_x else a.x, z0 if along_x else x0, lz1 if along_x else lx1)
		var lo0 := x0 if along_x else z0
		var lo1 := lx1 if along_x else lz1
		var ends := [a.x if along_x else a.y, c.x if along_x else c.y]
		var convex := [_outline_convex(ring, k - 1), _outline_convex(ring, k)]
		var vals := PackedFloat64Array()
		var u0 := minf(ends[0], ends[1])
		var u1 := maxf(ends[0], ends[1])
		var lo_convex: bool = convex[0] if ends[0] < ends[1] else convex[1]
		var hi_convex: bool = convex[1] if ends[0] < ends[1] else convex[0]
		var first := ceili((u0 - lo0) / step - 1e-6)
		var last := floori((u1 - lo0) / step + 1e-6)
		if lo_convex:
			first = maxi(floori((u0 - lo0) / step + 1e-6), 0)
		else:
			vals.append(u0)
		for q in range(first, last + 1):
			var u := lo0 + q * step
			if u > lo1 + 1e-6:
				break
			if (vals.is_empty() or u > vals[vals.size() - 1] + 1e-6) and (lo_convex or u > u0 + 1e-6) and (hi_convex or u < u1 - 1e-6):
				vals.append(u)
		if hi_convex:
			var past := lo0 + ceili((u1 - lo0) / step - 1e-6) * step
			if past <= lo1 + 1e-6 and (vals.is_empty() or past > vals[vals.size() - 1] + 1e-6):
				vals.append(past)
		else:
			vals.append(u1)
		var pts: Array[Vector3] = []
		for u in vals:
			var px := u if along_x else fixed
			var pz := fixed if along_x else u
			pts.append(Vector3(px, _grid_height(px, pz), pz))
		sides.append([pts, n])
	for side in sides:
		var pts: Array[Vector3] = side[0]
		var n: Vector3 = side[1]
		for k in pts.size() - 1:
			var a: Vector3 = pts[k]
			var b: Vector3 = pts[k + 1]
			var a1 := Vector3(a.x, a.y - 0.8, a.z)
			var b1 := Vector3(b.x, b.y - 0.8, b.z)
			var a2 := Vector3(a.x, bottom, a.z)
			var b2 := Vector3(b.x, bottom, b.z)
			# Layer 0, not the bare ground's -1: the cliff keeps its soil colours (the pavement of the
			# empty ground, ground.gdshader `id < 0`, would smear slabs down its faces).
			var none := Vector2(-1, 0)
			_tri_shaded(st, a, b, b1, n, top_col, top_col, soil, none, none, none)
			_tri_shaded(st, a, b1, a1, n, top_col, soil, soil, none, none, none)
			_tri_shaded(st, a1, b1, b2, n, soil, soil, deep, none, none, none)
			_tri_shaded(st, a1, b2, a2, n, soil, deep, deep, none, none, none)


## Map north: whether the outline's corner k turns the way the outline does (a corner of the map,
## not its inner corner by the part left outside).
func _outline_convex(ring: PackedVector2Array, k: int) -> bool:
	var n := ring.size()
	var a := ring[(k - 1 + n) % n]
	var b := ring[(k + n) % n]
	var c := ring[(k + 1) % n]
	var turn := (b - a).cross(c - b)
	var area := 0.0
	for i in n:
		area += ring[i].cross(ring[(i + 1) % n])
	return turn * area > 0.0


## Smooth normals from the height gradient, so slopes shade softly instead of in facets
## (loop 3c: found once, every sector's ground uses them).
func _ground_normals() -> PackedVector3Array:
	if not _gn.is_empty() or _t_h.is_empty():
		return _gn
	var step := float(_terrain["step"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	_gn.resize(nx * nz)
	for j in nz:
		for i in nx:
			var hl := _t_h[j * nx + maxi(i - 1, 0)]
			var hr := _t_h[j * nx + mini(i + 1, nx - 1)]
			var hu := _t_h[maxi(j - 1, 0) * nx + i]
			var hd := _t_h[mini(j + 1, nz - 1) * nx + i]
			_gn[j * nx + i] = Vector3(hl - hr, 2.0 * step, hu - hd).normalized()
	return _gn


# --- Map round 2 (2026-10-29, D5): the drawn ground follows the aprons ------------------------
# An apron (loop 3b) holds terrain_height under a structure's end below the 10 m grid (the end
# is flat across, the grid on the cross slope isn't), and everything drawn at terrain_height
# there (the road, its carriageway area, kerbs, tram and rail beds) lay under the drawn grid:
# the beige wedge of bare ground across the viaduct's west end (0.65 m), the Wisłostrada and
# abutment-link portals (up to 1 m), the Kruczkowskiego rail viaduct, two ramps' feet
# (check_roads C11). The grid cells an apron reaches are drawn as GROUND_SUB x GROUND_SUB
# sub-cells at min(grid, terrain_height) (`_drawn_height`), with the same diagonal as the grid,
# so where nothing is lowered they are the grid's own planes; the flat layers laid on the grid
# (_fill_grid_cells) use the same sub-cells and never go under them. check_roads `Map.drawn`
# mirrors this.

## The sub-cells per grid cell side under an apron (1 m on the 10 m grid).
const GROUND_SUB := 10
## Loop 3e: a cell only a ground profile reaches (no apron) in SET_SUB x SET_SUB sub-cells (1 m,
## as the aprons': 2 m ones left the drawn ground over the road at a trench's edge, check_roads C11).
const SET_SUB := 10
## Grid cells (Vector2i(i, j)) an apron's corridor reaches, from `_aprons` (built on first use,
## the same for the whole city and each sector); loop 3e: and a lowering ground profile's, each
## with its sub-cells a side (GROUND_SUB, SET_SUB).
@export_storage var _fine_cells := {}
@export_storage var _fine_ready := false


func _fine_index() -> void:
	if _fine_ready:
		return
	_fine_cells.clear()
	_corner_cache.clear()
	if _t_h.is_empty():
		_fine_ready = true
		return
	var step := float(_terrain["step"])
	var gx := float(_terrain["x0"])
	var gz := float(_terrain["z0"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	# Loop 3e: the cells a ground profile reaches (where it lowers the ground, the drawn ground
	# follows it in the 1 m sub-cells; check_roads Map.drawn the same).
	for d in _fills:
		if not bool(d["s"]):
			continue
		var reach := maxf(float(d["l"]), float(d["r"]))
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		for k in pts.size() - 1:
			# Only where it lowers the ground (a raised one stands on the grid, like an approach).
			if not _set_lowers(pts[k], pts[k + 1], minf(hs[k], hs[k + 1]), reach):
				continue
			var lo := pts[k].min(pts[k + 1]) - Vector2.ONE * reach
			var hi := pts[k].max(pts[k + 1]) + Vector2.ONE * reach
			for j in range(clampi(floori((lo.y - gz) / step), 0, nz - 2), clampi(floori((hi.y - gz) / step), 0, nz - 2) + 1):
				for i in range(clampi(floori((lo.x - gx) / step), 0, nx - 2), clampi(floori((hi.x - gx) / step), 0, nx - 2) + 1):
					_fine_cells[Vector2i(i, j)] = maxi(int(_fine_cells.get(Vector2i(i, j), 0)), SET_SUB)
	# The railway cutting: every cell its floor, banks and shoulders reach (rail_cut.gd SUB).
	var cut_cells: Dictionary = _cut.cells(gx, gz, step)
	for c: Vector2i in cut_cells:
		if c.x >= 0 and c.y >= 0 and c.x <= nx - 2 and c.y <= nz - 2:
			_fine_cells[c] = maxi(int(_fine_cells.get(c, 0)), int(cut_cells[c]))
	# Sunken places: every cell their grown ring reaches, in their own sub-cells. Not a raised floor: the
	# grid stays under it. A slab cutting into the hill on its other side also needs fine cells (cut).
	for sk: Dictionary in _sunk:
		# Raised seat bands still need a fine drawn slope under their treads.
		if sk.get("raise", false) and not sk.get("cut", false) and not sk.get("ride", false):
			continue
		var r: Rect2 = (sk["box"] as Rect2).grow(SINK_MARGIN)
		for j in range(clampi(floori((r.position.y - gz) / step), 0, nz - 2), clampi(floori((r.end.y - gz) / step), 0, nz - 2) + 1):
			for i in range(clampi(floori((r.position.x - gx) / step), 0, nx - 2), clampi(floori((r.end.x - gx) / step), 0, nx - 2) + 1):
				# Not every cell of the ring's box: a long slanted ring's box is mostly cells it never reaches, each
				# drawn in up to 800 pieces a layer (2026-12-23: the 240 m steps by the Syrenka, 130,000 triangles).
				var lo := Vector2(gx + i * step, gz + j * step) - Vector2.ONE * SINK_MARGIN
				var hi := lo + Vector2.ONE * (step + 2.0 * SINK_MARGIN)
				if Geometry2D.intersect_polygons(PackedVector2Array([lo, Vector2(hi.x, lo.y), hi, Vector2(lo.x, hi.y)]), sk["grown"]).is_empty():
					continue
				_fine_cells[Vector2i(i, j)] = maxi(int(_fine_cells.get(Vector2i(i, j), 0)), int(sk["sub"]))
	for a in _aprons:
		var o := Vector2(a[0], a[1])
		var u := Vector2(a[2], a[3])
		var n := Vector2(-u.y, u.x)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for along in [0.0, a[4]]:
			for lat in [-a[6] - APRON_TAPER, a[7] + APRON_TAPER]:
				var p: Vector2 = o + u * float(along) + n * float(lat)
				lo = lo.min(p)
				hi = hi.max(p)
		for j in range(clampi(floori((lo.y - gz) / step), 0, nz - 2), clampi(floori((hi.y - gz) / step), 0, nz - 2) + 1):
			for i in range(clampi(floori((lo.x - gx) / step), 0, nx - 2), clampi(floori((hi.x - gx) / step), 0, nx - 2) + 1):
				_fine_cells[Vector2i(i, j)] = GROUND_SUB
	# ...and every cell next to one whose shared edge the two would draw apart: rail_cut.gd's reach
	# misses some of its floor and banks (a floor running on to another track's), and a wall's 1 m
	# sub-cells meet the 2 m ones by it; there the drawn ground cracked up to 3.3 m deep
	# (check_ground's height rule, 2026-11-05 to -08: west of Centralna, -3050..-2090, 810..1200).
	# The coarser side takes the finer one's sub-cells, until every edge in the cutting agrees.
	# The same round each sunken place (2026-11-16): Plac Powstańców's ramp's sub-cells met a plain
	# cell over its east road's lowering ground profile, 0.15 m apart along their shared edge.
	var todo: Array[Vector2i] = []
	# The cut's regions ride in near_sunk (rail_cut.gd `boxes`), not the box spanning them.
	var near_cut := Rect2()
	var near_sunk: Array[Rect2] = []
	for b: Rect2 in _cut.boxes:
		if b.has_area():
			near_sunk.append(b.grow(step))
	for sk: Dictionary in _sunk:
		near_sunk.append((sk["box"] as Rect2).grow(step * 2.0))
	for c: Vector2i in _fine_cells:
		if _near_closure(Vector2(gx + (c.x + 0.5) * step, gz + (c.y + 0.5) * step), near_cut, near_sunk):
			todo.append(c)
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb := c + d
			if nb.x < 0 or nb.y < 0 or nb.x > nx - 2 or nb.y > nz - 2:
				continue
			var sc := int(_fine_cells[c])
			var sn := int(_fine_cells.get(nb, 1))
			if sn >= sc and _fine_cells.has(nb):
				continue  # the finer side checks it when it comes up
			# The shared edge, from the corner both cells share at (ex, ez), along `dir`.
			var ex := gx + (c.x + maxi(d.x, 0)) * step
			var ez := gz + (c.y + maxi(d.y, 0)) * step
			var dir := Vector2(0.0, step) if d.x != 0 else Vector2(step, 0.0)
			if not _near_closure(Vector2(ex, ez) + dir * 0.5, near_cut, near_sunk):
				continue
			if not _edge_splits(Vector2(ex, ez), dir, sc, sn, _fine_cells.has(nb)):
				continue
			_fine_cells[nb] = sc
			todo.append(nb)
	# Ready only once the tables are full: a reader on another thread never sees half of them.
	_fine_ready = true


## Whether point p lies where _fine_index closes the edges between fine and coarse cells: by the
## railway cutting, or by a sunken place.
static func _near_closure(p: Vector2, near_cut: Rect2, near_sunk: Array[Rect2]) -> bool:
	if near_cut.has_point(p):
		return true
	for r: Rect2 in near_sunk:
		if r.has_point(p):
			return true
	return false


## Whether two cells sharing the edge from `o` along `dir` draw it apart: the finer side's
## sub-cell corners (`fine` a side) at the drawn height, the coarser's (`coarse`; the grid's own when
## `coarse_drawn` is false: a plain cell) joined by straight lines between its own (_fine_index).
func _edge_splits(o: Vector2, dir: Vector2, fine: int, coarse: int, coarse_drawn: bool) -> bool:
	for t in fine + 1:
		var p := o + dir * (float(t) / fine)
		var h := _drawn_corner_raw(p.x, p.y)
		var u := float(t) * coarse / fine
		var k := mini(int(u), coarse - 1)
		var pa := o + dir * (float(k) / coarse)
		var pb := o + dir * (float(k + 1) / coarse)
		var ha := _drawn_corner_raw(pa.x, pa.y) if coarse_drawn else _grid_height(pa.x, pa.y)
		var hb := _drawn_corner_raw(pb.x, pb.y) if coarse_drawn else _grid_height(pb.x, pb.y)
		if absf(h - lerpf(ha, hb, u - k)) > 0.001:
			return true
	return false


## Loop 3e: whether a ground profile's segment a-b (its lower end at h) lies under the grid
## anywhere over its corridor (its ends and the corridor's corners, `reach` out).
func _set_lowers(a: Vector2, b: Vector2, h: float, reach: float) -> bool:
	var ab := b - a
	var n := Vector2(-ab.y, ab.x).normalized() * reach if ab.length_squared() > 0.000001 else Vector2.ZERO
	for p: Vector2 in [a, b, a + n, a - n, b + n, b - n]:
		if h < _grid_height(p.x, p.y) - SET_FINE:
			return true
	return false


## The drawn ground's height at a sub-cell corner: the grid, or terrain_height where an apron
## holds the ground under it.
func _drawn_corner(x: float, z: float) -> float:
	# The same sub-cell corners are asked for again and again (every flat layer's vertex in an
	# apron or the cutting, check_drape's samples), and each costs the cut's and aprons' lookups:
	# kept by the centimetre, for the fine index's lifetime (its inputs don't change after it).
	var key := Vector2i(roundi(x * 100.0), roundi(z * 100.0))
	var known: Variant = _corner_cache.get(key)
	if known != null:
		return float(known)
	var h := _drawn_corner_raw(x, z)
	_corner_cache[key] = h
	return h


var _corner_cache := {}


func _drawn_corner_raw(x: float, z: float) -> float:
	var g := _grid_height(x, z)
	var t := _terrain_under_plate(x, z)
	# Loop 3e: under a ground profile that lowers the ground, SET_SINK lower still (the 1 m
	# sub-cells between two profiles' levels or across a corridor's edge stay under the road).
	if t < g - 0.001 and _set_hit_at(x, z):
		t -= SET_SINK
	# Over a sunken place grown by its sub-cell's diagonal: its floor (no sub-cell's slope inside).
	if _sunk_box.has_point(Vector2(x, z)):
		t = minf(t, sunk_floor(x, z, true))
	# The railway cutting's banks and shoulders may stand over the grid (its blurred slope).
	# Not where an approach's fill holds the ground up (the grid's own drawing stays under it).
	if _cut.has(Vector2(x, z)) and _cut.at(x, z, g).y > 1.5:
		var held := _fill_height_base(x, z) > g + 0.05
		if not held:
			return t
	return minf(g, t)


## Loop 3e: the drawn ground's sink under a lowering ground profile (`_drawn_corner`;
## check_roads Map.drawn the same).
const SET_SINK := 0.1
## Loop 3e: a ground profile's segment gets the 1 m sub-cells where it lies this far under the grid
## anywhere (a raised one doesn't; a lowered one left out would meet its sub-celled neighbour in a
## crack at their shared edge: check_ground's height rule).
const SET_FINE := 0.001


## The drawn ground's height at a point (the mesh `_build_ground` draws): the grid's two
## triangles per cell, or in a cell an apron reaches the sub-cells' (GROUND_SUB).
func _drawn_height(x: float, z: float) -> float:
	_fine_index()
	if _fine_cells.is_empty():
		return _grid_height(x, z)
	var step := float(_terrain["step"])
	var fx := clampf((x - float(_terrain["x0"])) / step, 0.0, int(_terrain["nx"]) - 1.0001)
	var fz := clampf((z - float(_terrain["z0"])) / step, 0.0, int(_terrain["nz"]) - 1.0001)
	var i := int(fx)
	var j := int(fz)
	if not _fine_cells.has(Vector2i(i, j)):
		return _grid_height(x, z)
	var sub: int = _fine_cells[Vector2i(i, j)]
	var s := step / sub
	var si := clampi(int((fx - i) * sub), 0, sub - 1)
	var sj := clampi(int((fz - j) * sub), 0, sub - 1)
	var x0 := float(_terrain["x0"]) + i * step + si * s
	var z0 := float(_terrain["z0"]) + j * step + sj * s
	var u := clampf((x - x0) / s, 0.0, 1.0)
	var v := clampf((z - z0) / s, 0.0, 1.0)
	var h00 := _drawn_corner(x0, z0)
	var h10 := _drawn_corner(x0 + s, z0)
	var h01 := _drawn_corner(x0, z0 + s)
	var h11 := _drawn_corner(x0 + s, z0 + s)
	if u >= v:
		return h00 + (h10 - h00) * u + (h11 - h10) * v
	return h00 + (h11 - h01) * u + (h01 - h00) * v


## One grid cell an apron reaches. Map round 2 drew it as GROUND_SUB x GROUND_SUB sub-cells of
## the drawn ground; loop 3d-2a keeps the 1 m sub-cells only where they touch a lowered point (the
## ground under an apron, below the grid by over a millimetre) and draws the rest of each half of
## the cell (the grid's two triangles) in runs along the sub-rows, which lie on the half's own
## plane: a half with no lowered point is the grid's triangle itself. The heights are the same
## (`_drawn_height`, check_roads `Map.drawn`); 339 apron cells, 67,697 triangles before.
func _ground_fine_cell(st, i: int, j: int, normals: PackedVector3Array, colour: Color) -> void:
	var step := float(_terrain["step"])
	var nx := int(_terrain["nx"])
	var cx := float(_terrain["x0"]) + i * step
	var cz := float(_terrain["z0"]) + j * step
	var sub: int = _fine_cells[Vector2i(i, j)]
	var s := step / sub
	var n00 := normals[j * nx + i]
	var n10 := normals[j * nx + i + 1]
	var n01 := normals[(j + 1) * nx + i]
	var n11 := normals[(j + 1) * nx + i + 1]
	var side := sub + 1
	# The lattice: each point's height, normal and whether an apron lowers it.
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var low := PackedByteArray()
	pos.resize(side * side)
	nrm.resize(side * side)
	low.resize(side * side)
	for b in side:
		for a in side:
			var x := cx + a * s
			var z := cz + b * s
			var g := _grid_height(x, z)
			var h := _drawn_corner(x, z)
			var k := b * side + a
			pos[k] = Vector3(x, h, z)
			low[k] = 1 if absf(g - h) > 0.001 or not ground_lean else 0
			var fu := float(a) / sub
			var fv := float(b) / sub
			var n := (n00.lerp(n10, fu)).lerp(n01.lerp(n11, fu), fv).normalized()
			if absf(g - h) > 0.01:
				# Lowered (or a cutting's bank raised): the slope of the drawn ground itself.
				n = Vector3(_drawn_corner(x - s, z) - _drawn_corner(x + s, z), 2.0 * s,
						_drawn_corner(x, z - s) - _drawn_corner(x, z + s)).normalized()
			nrm[k] = n
	for half in 2:
		# Half 0 is the grid's triangle (0,0)-(1,0)-(1,1) (u >= v), half 1 (0,0)-(1,1)-(0,1).
		var lowered := false
		for b in side:
			for a in side:
				if low[b * side + a] == 1 and ((a >= b) if half == 0 else (a <= b)):
					lowered = true
		if not lowered:
			var far := Vector2i(sub, 0) if half == 0 else Vector2i(0, sub)
			_ground_lattice_tri(st, pos, nrm, side, [Vector2i(0, 0), far, Vector2i(sub, sub)], colour)
			continue
		for sj in sub:
			var run := -1
			for si in sub + 1:
				var inside := si < sub and ((si >= sj) if half == 0 else (si <= sj))
				var sub_low := inside and (low[sj * side + si] == 1 or low[sj * side + si + 1] == 1
						or low[(sj + 1) * side + si] == 1 or low[(sj + 1) * side + si + 1] == 1)
				if inside and not sub_low:
					if run < 0:
						run = si
					continue
				if run >= 0:
					_ground_run(st, pos, nrm, side, half, sj, run, si - 1, colour)
					run = -1
				if sub_low:
					# The sub-cell's part of this half at 1 m (both triangles off the diagonal).
					var c00 := Vector2i(si, sj)
					var c10 := Vector2i(si + 1, sj)
					var c11 := Vector2i(si + 1, sj + 1)
					var c01 := Vector2i(si, sj + 1)
					if half == 0 or si != sj:
						_ground_lattice_tri(st, pos, nrm, side, [c00, c10, c11], colour)
					if half == 1 or si != sj:
						_ground_lattice_tri(st, pos, nrm, side, [c00, c11, c01], colour)


## Loop 3d-2a: a run of unlowered sub-cells si0..si1 in sub-row sj of one half of an apron cell,
## as one quad (or a triangle at the diagonal) on the half's plane.
func _ground_run(st, pos: PackedVector3Array, nrm: PackedVector3Array, side: int, half: int, sj: int,
		si0: int, si1: int, colour: Color) -> void:
	var lb := Vector2i(si0, sj)
	var lt := Vector2i(si0, sj + 1)
	var rb := Vector2i(si1 + 1, sj)
	var rt := Vector2i(si1 + 1, sj + 1)
	if half == 0 and si0 == sj:
		lt = Vector2i(sj + 1, sj + 1)  # starts with the diagonal sub-cell's upper triangle
	if half == 1 and si1 == sj:
		rb = Vector2i(sj, sj)  # ends with the diagonal sub-cell's lower triangle
	if lb != rb and rb != rt:
		_ground_lattice_tri(st, pos, nrm, side, [lb, rb, rt], colour)
	if lt != rt and lb != lt:
		_ground_lattice_tri(st, pos, nrm, side, [lb, rt, lt], colour)


## Loop 3d-2a: one ground triangle between three lattice points of an apron cell, wound to face up.
func _ground_lattice_tri(st, pos: PackedVector3Array, nrm: PackedVector3Array, side: int, pts: Array,
		colour: Color) -> void:
	var ks: Array[int] = []
	for p: Vector2i in pts:
		ks.append(p.y * side + p.x)
	var order := [0, 1, 2]
	if ((pos[ks[1]] - pos[ks[0]]).cross(pos[ks[2]] - pos[ks[0]]).dot(Vector3.UP) > 0.0) == CLOCKWISE_FRONT:
		order = [0, 2, 1]
	for o in order:
		st.set_color(colour)
		st.set_normal(nrm[ks[o]])
		st.set_uv(Vector2(-1, -1))
		st.add_vertex(pos[ks[o]])
# --- end of map round 2 (D5) ------------------------------------------------------------------


## Loop 3d-2a: whether the pieces (flat polygons) together cover `poly` whole, to COVER_EPS m2:
## `poly` minus each piece in turn (Clipper). A piece that would cut a hole in what is left (it
## lies inside without touching its edge) is tried again after the others; the answer doesn't
## depend on the pieces' order. game/tools/check_ground.gd uses it too.
const COVER_EPS := 0.01
const COVER_SLIVER := 0.0001
## Loop 3d-2a: whether Clipper's results hold a hole: wound against the biggest one (an outline
## and the hole a piece lying wholly inside it cuts). Slivers under COVER_SLIVER m2 are dropped
## first: their windings and middles say nothing.
static func _has_hole(out: Array[PackedVector2Array]) -> bool:
	if out.size() < 2:
		return false
	var big := 0.0
	for o in out:
		var a := _poly_area(o)
		if absf(a) > absf(big):
			big = a
	for o in out:
		if _poly_area(o) * big < 0.0:
			return true
	return false


## Loop 3d-2a: how far past a ground triangle the flat layers must reach for it to be left out:
## a layer lies up to ~0.3 m over the drawn ground (a road's pieces over the grid's folds), and
## at the camera's 30 degree pitch a sight line under its edge reaches 1.7 times that inwards.
const COVER_MARGIN := 0.5
## Loop 3d-2a: a covering triangle counts when its centre lies this far under / over the grid: a
## road sunk under the ground (a hump the grid has and its pieces cut through) or standing over it
## (an approach) leaves a gap a sight line can reach, so the ground stays there.
const COVER_GRADE := Vector2(-0.25, 0.3)
## Loop 3d-2a: a sector lays the covering layers' pieces this far past its edge too (the ground
## triangles reaching out of it need them), and drops what lies outside by their tiles as before.
const COVER_REACH := 12.0
static func covers(poly: PackedVector2Array, pieces: Array[PackedVector2Array], area_test := true) -> bool:
	if area_test:
		var need := absf(_poly_area(poly)) - COVER_EPS
		var have := 0.0
		for p in pieces:
			have += absf(_poly_area(p))
		if have < need:
			return false
	var left: Array[PackedVector2Array] = [poly]
	var todo := pieces.duplicate()
	# Once no piece is left that cuts without a hole (`loose`), the rest are taken by their
	# outlines alone: what is left can only be overstated, never a gap missed.
	var loose := false
	while not todo.is_empty():
		var later: Array[PackedVector2Array] = []
		for piece: PackedVector2Array in todo:
			var next: Array[PackedVector2Array] = []
			var holed := false
			for r in left:
				var res := Geometry2D.clip_polygons(r, piece)
				if res.size() < 2:
					next.append_array(res)
					continue
				var out: Array[PackedVector2Array] = []
				for o in res:
					if absf(_poly_area(o)) > COVER_SLIVER:
						out.append(o)
				if not _has_hole(out):
					next.append_array(out)
				elif loose:
					next.append_array(_outlines(out))
				else:
					holed = true  # an outline and a hole: keep r whole for now
					next.append(r)
			left = next
			if left.is_empty():
				return true
			if holed:
				later.append(piece)
		if _area_of(left) < COVER_EPS:
			return true
		if later.size() == todo.size():
			loose = true
		todo = later
	return _area_of(left) < COVER_EPS


static func _area_of(list: Array[PackedVector2Array]) -> float:
	var s := 0.0
	for r in list:
		s += absf(_poly_area(r))
	return s


## Loop 3d-2a: Clipper's results without their holes (wound like the biggest).
static func _outlines(out: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var big := 0.0
	for o in out:
		var a := _poly_area(o)
		if absf(a) > absf(big):
			big = a
	var keep: Array[PackedVector2Array] = []
	for o in out:
		if _poly_area(o) * big > 0.0:
			keep.append(o)
	return keep


# --- Loop 3d-2a (2026-10-30): no ground under what covers it ----------------------------------
# The flat layers laid on the ground (the areas: water, grass, parks, plazas, sand; paving,
# footways, steps, rail beds, roads and carriageway areas) are opaque and lie on or over the
# drawn ground, so a ground triangle one of them covers whole is drawn for nothing (Slop New
# York's "no ground under roads"). While those layers are laid (`_cover_on`) they note their
# outlines in plan per 10 m cell of the grid; the ground, built after them, leaves out a 10 m
# triangle they cover whole grown by COVER_MARGIN, so no sight line under a layer's edge reaches
# the gap. Not left out: the apron cells (their own drawing), the cells near an approach or an
# apron (the road there stands over the grid), the grid's outer row (the map's edge walls).
# Only at grade: a layer on a deck or in a tunnel notes nothing. game/tools/check_ground.gd
# counts what is still hidden and that nothing is left open.

## Ground triangles left out by the last build (a sector's, or the whole city's).
var ground_hidden := 0
## False: the ground as before loop 3d-2a (nothing left out, every apron sub-cell drawn), for
## check_ground.gd's before count (`--whole`).
var ground_lean := true
## The depth biases (UV.x, by 0.0001) the flat layers that hide the ground were laid with, and the
## ones every other flat layer was: check_ground.gd reads the cover from the meshes by the first
## set, so a new covering layer's bias can't leave its ground dropped and the check calling it a
## hole (the cutting's floor 0.16, its gravel shoulders 0.18 and minor roads 0.25 did: 516 "holes").
var cover_biases := {}
var other_biases := {}
var _cover_on := false
var _cover: Array[PackedVector2Array] = []
var _cover_box: Array[Rect2] = []
## Grid cell (Vector2i) -> indices into _cover of the outlines whose boxes (grown by COVER_MARGIN)
## meet it.
var _cover_cells := {}
## Grid cells an area covers whole (its two triangles laid as they are).
var _cover_whole := {}
## Grid cell -> the summed area of the outlines filed under it (a quick "can't be covered").
var _cover_area := {}


func _cover_reset() -> void:
	_cover.clear()
	_cover_box.clear()
	_cover_cells.clear()
	_cover_whole.clear()
	_cover_area.clear()
	_asphalt.clear()
	_gutters.clear()


## One outline (plan) of a flat layer on the ground, filed under the grid cells its box meets.
func _cover_add(poly: PackedVector2Array) -> void:
	if _t_h.is_empty() or poly.size() < 3:
		return
	var lo := poly[0]
	var hi := poly[0]
	for p in poly:
		lo = lo.min(p)
		hi = hi.max(p)
	if _in_sector:
		# A sector tests the ground triangles in it: what lies over 24 m off can't cover them.
		var r := _sector_rect.grow(24.0)
		if hi.x < r.position.x or lo.x > r.end.x or hi.y < r.position.y or lo.y > r.end.y:
			return
	var step := float(_terrain["step"])
	var gx := float(_terrain["x0"])
	var gz := float(_terrain["z0"])
	var k := _cover.size()
	_cover.append(poly)
	_cover_box.append(Rect2(lo, hi - lo))
	var area := absf(_poly_area(poly))
	# Filed under every cell its box grown by COVER_MARGIN meets (and a little: the grown outline's
	# square corners reach 0.6 m): a ground triangle's grown outline lies in its cell grown the
	# same, so its cell's list holds all that can cover it.
	var pad := COVER_MARGIN + 0.25
	for j in range(floori((lo.y - pad - gz) / step), floori((hi.y + pad - gz) / step) + 1):
		for i in range(floori((lo.x - pad - gx) / step), floori((hi.x + pad - gx) / step) + 1):
			var key := Vector2i(i, j)
			var list: PackedInt32Array = _cover_cells.get(key, PackedInt32Array())
			list.append(k)
			_cover_cells[key] = list
			_cover_area[key] = float(_cover_area.get(key, 0.0)) + area


## Whether the ground of the 10 m cell (i, j) stays whatever covers it: the grid's outer row (the
## map's edge walls meet it) and the cells near an approach or an apron (the road there stands
## over or under the grid; the apron cells are drawn on their own). check_ground.gd asks too.
func ground_kept(i: int, j: int) -> bool:
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	if i <= 0 or j <= 0 or i >= nx - 2 or j >= nz - 2:
		return true
	var step := float(_terrain["step"])
	var x := float(_terrain["x0"]) + i * step
	var z := float(_terrain["z0"]) + j * step
	for cz in range(floori((z - COVER_MARGIN) / FILL_CELL), floori((z + step + COVER_MARGIN) / FILL_CELL) + 1):
		for cx in range(floori((x - COVER_MARGIN) / FILL_CELL), floori((x + step + COVER_MARGIN) / FILL_CELL) + 1):
			var key := (cx + 1024) * 4096 + cz + 1024
			if _fill_cells.has(key) or _apron_cells.has(key):
				return true
	return false


## Whether the flat layers cover the 10 m cell (i, j)'s triangle whole, grown by COVER_MARGIN
## (`upper`: the u >= v one, (0,0)-(1,0)-(1,1)).
func _ground_hidden(i: int, j: int, upper: bool) -> bool:
	var step := float(_terrain["step"])
	var key := Vector2i(i, j)
	# What lies over the triangle is filed under its cell: less than its area can't cover it.
	if float(_cover_area.get(key, 0.0)) < step * step * 0.5 - COVER_EPS or ground_kept(i, j):
		return false
	# Inside an area (the river, a park): the cell and the eight round it covered whole.
	var whole := true
	for dj in range(-1, 2):
		for di in range(-1, 2):
			if whole and not _cover_whole.has(key + Vector2i(di, dj)):
				whole = false
	if whole:
		return true
	var x := float(_terrain["x0"]) + i * step
	var z := float(_terrain["z0"]) + j * step
	var tri := PackedVector2Array([Vector2(x, z), Vector2(x + step, z), Vector2(x + step, z + step)]) if upper \
			else PackedVector2Array([Vector2(x, z), Vector2(x + step, z + step), Vector2(x, z + step)])
	var list: PackedInt32Array = _cover_cells[key]
	# Quick no: the triangle's middle (nudged off the lines where pieces meet) under no piece.
	var mid := (tri[0] + tri[1] + tri[2]) / 3.0
	if not _cover_point(mid + Vector2(0.0011, 0.0007), list):
		return false
	var grown: PackedVector2Array = Geometry2D.offset_polygon(tri, COVER_MARGIN, Geometry2D.JOIN_SQUARE)[0]
	var lo := grown[0]
	var hi := grown[0]
	for p in grown:
		lo = lo.min(p)
		hi = hi.max(p)
	var pieces: Array[PackedVector2Array] = []
	for k: int in list:
		var box := _cover_box[k]
		if box.position.x < hi.x and box.end.x > lo.x and box.position.y < hi.y and box.end.y > lo.y:
			pieces.append(_cover[k])
	# ...then its grown corners and the middles of its sides.
	var n := grown.size()
	for s in n:
		for p: Vector2 in [grown[s], (grown[s] + grown[(s + 1) % n]) * 0.5]:
			if not _cover_point(p.lerp(mid, 0.013) + Vector2(0.0011, 0.0007), list):
				return false
	return covers(grown, pieces, false)


## Loop 3d-2a: whether a point lies under one of the listed outlines.
func _cover_point(p: Vector2, list: PackedInt32Array) -> bool:
	for k in list:
		if _cover_box[k].has_point(p) and Geometry2D.is_point_in_polygon(p, _cover[k]):
			return true
	return false
# --- end of loop 3d-2a ------------------------------------------------------------------------


func _build_ground(st) -> void:
	if _t_h.is_empty():
		var r := bounds
		_quad(st, Vector3(r.position.x, 0, r.position.y), Vector3(r.end.x, 0, r.position.y),
				Vector3(r.end.x, 0, r.end.y), Vector3(r.position.x, 0, r.end.y), Vector3.UP, COL["ground"])
		return
	_build_edges(st)
	var step := float(_terrain["step"])
	var x0 := float(_terrain["x0"])
	var z0 := float(_terrain["z0"])
	var nx := int(_terrain["nx"])
	var nz := int(_terrain["nz"])
	var normals := _ground_normals()
	var colour: Color = COL["ground"]
	# Loop 3c: one sector builds only the cells that reach into it.
	var ci := Vector2i(0, nx - 1)
	var cj := Vector2i(0, nz - 1)
	if _in_sector:
		ci = Vector2i(clampi(floori((_sector_rect.position.x - x0) / step) - 1, 0, nx - 1),
				clampi(floori((_sector_rect.end.x - x0) / step) + 1, 0, nx - 1))
		cj = Vector2i(clampi(floori((_sector_rect.position.y - z0) / step) - 1, 0, nz - 1),
				clampi(floori((_sector_rect.end.y - z0) / step) + 1, 0, nz - 1))
	_fine_index()
	var hidden := 0
	for j in range(cj.x, cj.y):
		for i in range(ci.x, ci.y):
			if not outside.is_empty() and _cell_outside(x0 + i * step, z0 + j * step, step):
				continue  # map north: no ground where the map isn't
			if _fine_cells.has(Vector2i(i, j)):
				_ground_fine_cell(st, i, j, normals, colour)  # map round 2 (D5), loop 3d-2a
				continue
			var k00 := j * nx + i
			var k10 := k00 + 1
			var k01 := k00 + nx
			var k11 := k01 + 1
			for tri in [[k00, k10, k11], [k00, k11, k01]]:
				# Loop 3d-2a: not under a flat layer that covers it whole (a sector tests only its own:
				# the rest is dropped by its tile anyway).
				var mid := Vector2(x0 + (i + (0.6667 if tri[1] == k10 else 0.3333)) * step,
						z0 + (j + (0.3333 if tri[1] == k10 else 0.6667)) * step)
				if ground_lean and (not _in_sector or _sector_rect.has_point(mid)) and _ground_hidden(i, j, tri[1] == k10):
					hidden += 1
					continue
				var corners: Array[Vector3] = []
				for k in tri:
					corners.append(Vector3(x0 + (int(k) % nx) * step, _t_h[k], z0 + (int(k) / nx) * step))
				var order := [0, 1, 2]
				if ((corners[1] - corners[0]).cross(corners[2] - corners[0]).dot(Vector3.UP) > 0.0) == CLOCKWISE_FRONT:
					order = [0, 2, 1]
				for o in order:
					st.set_color(colour)
					st.set_normal(normals[tri[o]])
					st.set_uv(Vector2(-1, -1))
					st.add_vertex(corners[o])

	ground_hidden += hidden


func _area_skipped(a: Dictionary) -> bool:
	var q := _pts(a["p"])
	if q.is_empty():
		return false
	var c := Vector2.ZERO
	for v in q:
		c += v
	c /= float(q.size())
	for r: Rect2 in AREA_SKIP:
		if r.has_point(c):
			return true
	return false


func _build_areas(st) -> void:
	# Plazas first so parks, sand and water sit on top of them. Loop 3b-2: laid on the
	# terrain grid's own triangles (_fill_on_grid), so the bare earth never pokes through;
	# the beaches' sand (bake_banks.py) goes in under the water, which covers any of it
	# mapped past the edge.
	# Stadion Narodowy's grass embankment (landmarks.gd `embankment`): under every mapped
	# area, a few millimetres over the bare ground, so only the bank's bare slopes turn green.
	if _marks != null:
		_layer = L_GREEN
		for poly: PackedVector2Array in _marks.embankment:
			_fill_on_grid(st, poly, Y_AREA + BANK_Y, COL["grass"])
	for pass_kind in ["plaza", "green", "sand", "water"]:
		if pass_kind == "sand":
			_layer = L_SAND
			# Gap fills (`f`) under the sand, gravel over it: a millimetre apart, so where they
			# overlap the nearer one is always the same.
			for a in data.get("sand", []):
				var y := Y_AREA + (0.006 if a.has("f") else (0.008 if a.has("g") else 0.007))
				_fill_on_grid(st, _pts(a["p"]), y, GRAVEL if a.has("g") else SAND)
			continue
		for a in data["areas"]:
			if _cancelled():
				return  # _build_parts' _flat_cancelled puts the state back
			var k: String = a["k"]
			if k == "water" and _mariensztat_basin_ring(a["p"]):
				continue
			if k != "plaza" and k != "water" and _area_skipped(a):
				continue
			var group := "plaza" if k == "plaza" else ("water" if k == "water" else "green")
			if group != pass_kind:
				continue
			# Green kinds a millimetre apart (park under grass under pitch), like the sand: laid on
			# the same grid triangles since loop 3b-2, a lawn inside a park was exactly coplanar
			# with it, and which colour won depended on the draw order (loop 3c's sectors split
			# the triangles differently, so the streamed park showed darker triangles).
			var green_y: float = GREEN_Y.get(k, 0.005)
			var y := Y_AREA + (green_y if group == "green" else 0.0) + (0.01 if group == "water" else 0.0)
			_layer = L_GREEN if group == "green" else (L_WATER if group == "water" else L_PLAZA)
			var poly := _pts(a["p"])
			if group == "water" and _basin_water(st, poly):
				continue
			# A place's own green (tools/deska_ground.py: a club lawn's mowing stripes).
			var col: Color = Color(a["tone"]) if a.has("tone") else COL[k]
			if group == "green" and traced_box_drops(k) and ground_detail_box.has_area():
				for piece in _outside_ground_details(poly):
					_fill_on_grid(st, piece, y, col)
			else:
				_fill_on_grid(st, poly, y, col)
	_layer = L_GROUND


## The lot bake supplies the complete paint segments, including a single shared
## centre line. The fill and paint follow the same terrain triangles at seams.
func _build_lots(st) -> void:
	for lot: Dictionary in data.get("lots", []):
		if _cancelled():
			break
		var along := Vector2(lot["u"][0], lot["u"][1])
		var across := Vector2(-along.y, along.x)
		var origin := Vector2(lot["o"][0], lot["o"][1])
		_axis = along
		_axis_origin = origin
		var surface: String = lot.get("s", "asphalt")
		var colour := Color("#4f535a")
		_layer = L_LOT
		match surface:
			"gravel":
				_layer = L_GRAVEL
				colour = Color("#b9b2a3")
			"pavers":
				_layer = L_FOOT
				colour = Color("#99958f")
		var outline := _pts(lot["p"])
		var holes: Array = []
		for ring: Array in lot.get("h", []):
			var hole := _pts(ring)
			holes.append([_ground_outline_bounds(hole), hole])
		for ring: Array in lot.get("q", []):
			var cut := _pts(ring)
			holes.append([_ground_outline_bounds(cut), cut])
		for piece in _cut_out(outline, holes):
			_fill_on_grid(st, piece, Y_AREA + 0.003, colour)
		if surface != "asphalt":
			continue
		_layer = L_LOT_BAY
		var frames: Array = lot.get("frames", [])
		var row_index := -1
		var pitch := 2.5
		var depth_scale := 1.0
		for line: Array in lot.get("m", []):
			# Each aisle can have its own heading. Parallel parking exchanges
			# the 2.5 m and 5 m sides of the same closed paint pattern.
			if line.size() == 5 and row_index != int(line[4]):
				row_index = int(line[4])
				var frame: Array = frames[row_index]
				origin = Vector2(frame[0], frame[1])
				along = Vector2(frame[2], frame[3])
				across = Vector2(-along.y, along.x)
				pitch = 5.0 if frame[4] else 2.5
				depth_scale = 0.5 if frame[4] else 1.0
			var a := origin + along * (float(line[0]) * pitch) + across * (float(line[1]) * depth_scale)
			var b := origin + along * (float(line[2]) * pitch) + across * (float(line[3]) * depth_scale)
			var rim: bool = line[1] == line[3]
			_axis = along if rim else across
			_axis_origin = a
			var side := Vector2(-_axis.y, _axis.x) * 0.18
			# The rim covers the divider caps. Keep the shader's AA padding inside
			# the stripe ends so that it cannot leave a visible line past a run.
			if rim:
				a -= _axis * 0.065
				b += _axis * 0.065
			var paint := Color(colour, 1.0 if rim else 0.0)
			_fill_on_grid(st, PackedVector2Array([a + side, b + side, b - side, a - side]),
					Y_AREA + (0.005 if rim else 0.004), paint)
		_layer = L_DIRT
		for bed: Array in lot.get("g", []):
			var centre := Vector2(bed[0], bed[1])
			var ring := PackedVector2Array()
			for i in 8:
				ring.append(centre + Vector2.from_angle(TAU * i / 8.0) * float(bed[2]))
			_fill_on_grid(st, ring, Y_AREA + 0.005, Color("#797260"))
	_axis = Vector2.ZERO
	_axis_origin = Vector2.ZERO
	_layer = L_GROUND


## Hand-traced courtyard surfaces, shared by streaming builds and the city bake.
var ground_detail_box := Rect2()
var _ground_beds: Array[PackedVector2Array] = []
var _ground_walks: Array[Dictionary] = []
var _ground_entries: Array[PackedVector2Array] = []
var _ground_kerb_cuts: Array = []
var _photo_ground: Dictionary = {}


## The pilot bake already clips to authored surfaces and 512 m sectors. Both ground
## meshes read these rings, including the inner rings left by the photo exclusions.
func _load_photo_ground() -> void:
	_photo_ground.clear()
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_CLASSES_FILE))
	if not doc is Dictionary or not doc.get("polygons") is Array:
		push_warning("map: invalid ground_classes.json")
		return
	for row: Dictionary in doc["polygons"]:
		var key := Vector2i(int(row["sector"][0]), int(row["sector"][1]))
		var style: Array = PHOTO_GROUND_STYLE[row["class"]]
		var outline := _pts(row["p"])
		var holes: Array = []
		for ring: Array in row["holes"]:
			var hole := _pts(ring)
			holes.append([_ground_outline_bounds(hole), hole])
		if not _photo_ground.has(key):
			_photo_ground[key] = []
		_photo_ground[key].append([_ground_outline_bounds(outline), outline, holes, style])


## Keep the photo fills between the bare slab and all authored ground, in the flat mesh.
func _build_photo_ground(st) -> void:
	var keys: Array = [_sector] if _in_sector else _photo_ground.keys()
	var axis := _axis
	var origin := _axis_origin
	for key: Vector2i in keys:
		for row: Array in _photo_ground.get(key, []):
			if _cancelled():
				break
			var style: Array = row[3]
			_layer = float(style[0])
			_axis = CITY_GRID
			_axis_origin = Vector2.ZERO
			for piece in _cut_out(row[1], row[2]):
				_fill_on_grid(st, piece, Y_AREA - 0.008, COL[style[1]])
	_axis = axis
	_axis_origin = origin
	_layer = L_GROUND


## Patches narrower than a proxy cell still contribute their share of its colour.
func photo_ground_colour(cell: Rect2, fallback: Color) -> Color:
	var key := Vector2i((cell.get_center() / SECTOR).floor())
	var outline := PackedVector2Array()
	var colour := Color(0, 0, 0, 0)
	var covered := 0.0
	for row: Array in _photo_ground.get(key, []):
		if not cell.intersects(row[0]):
			continue
		if outline.is_empty():
			outline = _rect_polygon(cell)
		var area := _area_of(Geometry2D.intersect_polygons(row[1], outline))
		for hole: Array in row[2]:
			if cell.intersects(hole[0]):
				area -= _area_of(Geometry2D.intersect_polygons(hole[1], outline))
		if area > 0.0:
			colour += (COL[row[3][1]] as Color) * area
			covered += area
	if covered <= 0.0:
		return fallback
	return fallback.lerp(colour / covered, minf(covered / cell.get_area(), 1.0))


func _load_ground_details() -> void:
	ground_detail_box = Rect2()
	_ground_beds.clear()
	_ground_walks.clear()
	_ground_entries.clear()
	_ground_kerb_cuts.clear()
	_append_kerb_cuts(data.get("lot_entries", []))
	if not FileAccess.file_exists(GROUND_POC_FILE):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_POC_FILE))
	if not doc is Dictionary or not doc.get("box") is Array or doc["box"].size() != 4:
		push_warning("map: invalid ground_poc.json box")
		return
	var box: Array = doc["box"]
	ground_detail_box = Rect2(box[0], box[1], box[2] - box[0], box[3] - box[1])
	if not ground_detail_box.has_area():
		push_warning("map: empty ground_poc.json box")
		return
	for bed: Array in doc.get("beds", []):
		var poly := _ground_detail_points(bed)
		if poly.size() >= 3:
			_ground_beds.append(poly)
	for walk: Dictionary in doc.get("walks", []):
		var line := _ground_detail_points(walk["p"])
		if line.size() >= 2 and float(walk["w"]) > 0.0:
			_ground_walks.append({"p": line, "w": float(walk["w"])})
	for entry: Dictionary in doc.get("entries", []):
		var p := Vector2(entry["p"][0], entry["p"][1])
		var dir := Vector2(entry["dir"][0], entry["dir"][1]).normalized()
		var width := float(entry["w"])
		if dir == Vector2.ZERO or width <= 0.0:
			continue
		var side := Vector2(-dir.y, dir.x) * width * 0.5
		# The point is on the street edge and the heading points into the lot. Lap
		# onto the road by 1.5 m and run past the footway to meet the lot's asphalt.
		var a := p - dir * 1.5
		var b := p + dir * (width * 1.5)
		var apron := PackedVector2Array([a + side, b + side, b - side, a - side])
		_ground_entries.append_array(Geometry2D.intersect_polygons(apron, _rect_polygon(ground_detail_box)))
	for apron in _ground_entries:
		_ground_kerb_cuts.append([_ground_outline_bounds(apron), apron])


func _append_kerb_cuts(entries: Array) -> void:
	for entry: Array in entries:
		var poly := _pts(entry)
		if poly.size() >= 3:
			_ground_kerb_cuts.append([_ground_outline_bounds(poly), poly])


static func _ground_detail_points(pairs: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for pair: Array in pairs:
		out.append(Vector2(pair[0], pair[1]))
	return out


static func _rect_polygon(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
			rect.end, Vector2(rect.position.x, rect.end.y)])


static func _ground_outline_bounds(poly: PackedVector2Array) -> Rect2:
	var box := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		box = box.expand(p)
	return box


## Clip mapped green to the four strips outside the box. A large park can
## surround the box, so directly subtracting it could give a ring with a hole.
func _outside_ground_details(poly: PackedVector2Array) -> Array[PackedVector2Array]:
	if poly.size() < 3:
		return []
	var box := _ground_outline_bounds(poly)
	var cut := box.intersection(ground_detail_box)
	if not cut.has_area():
		return [poly]
	var out: Array[PackedVector2Array] = []
	for strip: Rect2 in [
		Rect2(box.position, Vector2(cut.position.x - box.position.x, box.size.y)),
		Rect2(Vector2(cut.end.x, box.position.y), Vector2(box.end.x - cut.end.x, box.size.y)),
		Rect2(Vector2(cut.position.x, box.position.y), Vector2(cut.size.x, cut.position.y - box.position.y)),
		Rect2(Vector2(cut.position.x, cut.end.y), Vector2(cut.size.x, box.end.y - cut.end.y)),
	]:
		if strip.has_area():
			out.append_array(Geometry2D.intersect_polygons(poly, _rect_polygon(strip)))
	return out


## The traced box replaces the patchy lawns with its beds, but keeps a pitch: a real mapped surface
## (Astra review 2026-12-13: the Konopnickiej pitch was paved over). Far proxies ask the same.
func traced_box_drops(kind: String) -> bool:
	return kind != "pitch"


## A far proxy samples the same beds as the full-detail ground.
func traced_bed_at(p: Vector2) -> bool:
	for bed in _ground_beds:
		if Geometry2D.is_point_in_polygon(p, bed):
			return true
	return false


## The same gap trims the drawn kerb and the kerb-feel index.
func _road_kerb_runs(line: PackedVector2Array) -> Array[PackedVector2Array]:
	if line.size() < 2:
		return []
	var runs: Array[PackedVector2Array] = [line]
	if _ground_kerb_cuts.is_empty():
		return runs
	var box := _ground_outline_bounds(line).grow(0.01)
	for cut: Array in _ground_kerb_cuts:
		var cut_box: Rect2 = cut[0]
		if not cut_box.intersects(box):
			continue
		var entry: PackedVector2Array = cut[1]
		var keep: Array[PackedVector2Array] = []
		for run in runs:
			keep.append_array(Geometry2D.clip_polyline_with_polygon(run, entry))
		runs = keep
	return runs


func _build_ground_details(st) -> void:
	if not ground_detail_box.has_area() or (_in_sector and not _sector_rect.intersects(ground_detail_box)):
		return
	var covered := _cover_on
	var bias := _drape_bias
	_cover_on = false
	_drape_bias = 0.112
	_layer = L_FOOT
	for walk in _ground_walks:
		_strip(st, walk["p"], walk["w"], Y_PATH + 0.006, Color("#e9e6dc"))
	_drape_bias = 0.182
	_layer = L_GREEN
	for bed in _ground_beds:
		_fill_on_grid(st, bed, BED_HEIGHT, COL["park"])
	_drape_bias = 0.204
	_layer = L_ISLAND
	for bed in _ground_beds:
		var ring := PackedVector2Array(bed)
		ring.append(bed[0])
		var inside := _inside_sign(bed)
		_band(st, ring, inside, 0.0, BED_KERB_WIDTH, BED_KERB_TOP, BED_HEIGHT)
		for i in ring.size() - 1:
			var dir := (ring[i + 1] - ring[i]).normalized()
			_draped_wall(st, ring[i], ring[i + 1], 0.0, BED_HEIGHT,
					Vector2(dir.y, -dir.x) * inside, KERB_FACE, BAND_PIECE)
	_drape_bias = 0.292
	_layer = L_ROAD
	for entry in _ground_entries:
		var pieces: Array[PackedVector2Array] = [entry]
		# Lap up to the lot boundary so the apron cannot cover the existing paint.
		for lot: Dictionary in data.get("lots", []):
			var outline := _pts(lot["p"])
			if not _ground_outline_bounds(outline).intersects(_ground_outline_bounds(entry)):
				continue
			var keep: Array[PackedVector2Array] = []
			for piece in pieces:
				keep.append_array(Geometry2D.clip_polygons(piece, outline))
			pieces = keep
		for piece in pieces:
			_fill_on_grid(st, piece, Y_ROAD - 0.003, COL["road"])
	_cover_on = covered
	_drape_bias = bias
	_layer = L_GROUND


## Loop 3b-2: sand, wet sand and earth, foam (sRGB). Sand is a little warmer and quieter than
## the bare ground (the art bible's day chroma: the ground is calmer than what you drive).
const SAND := Color("#c8b995")
const GRAVEL := Color("#a8a091")
const WET_GRAVEL := Color("#878071")
const WET_SAND := Color("#9c8c6d")
const DAMP_SAND := Color("#b0a07f")
const WET_EARTH := Color("#5f5f45")
const DAMP_EARTH := Color("#727253")
const FOAM := Color("#dce4e2")
## The natural bank's two wet bands (from the waterline inland) and the foam line (from the
## waterline out), metres; a sandbar's wet rim inside its outline. Pieces at most BAND_PIECE
## long, so the thin strips stay on the ground's folds.
const BAND_W := 0.9
const FOAM_W := 0.22
const RIM_W := 1.1
const BAND_PIECE := 2.0
## The sandbars' rim and foam depth biases (their fill lies on the grid at the caller's).
const SANDBAR_RIM_BIAS := 0.07
const SANDBAR_FOAM_BIAS := 0.09
var _sandbars: Array[PackedVector2Array] = []
var _sandbar_boxes: Array[Rect2] = []


## Loop 3b-2: the sandbars on the river (bake_banks.py: smoothed, no slivers), over the water:
## sand on the grid's triangles, a darker wet rim inside the outline and a foam line round it.
## The water test (water.bin) still counts them as river: the car never gets there.
func _build_sandbars(st) -> void:
	_sandbars.clear()
	_sandbar_boxes.clear()
	var gravel: Array[bool] = []
	for b in data.get("sandbars", []):
		var poly := _pts(b["p"])
		if poly.size() < 3:
			continue
		_sandbars.append(poly)
		gravel.append(b.has("g"))
		var box := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			box = box.expand(p)
		_sandbar_boxes.append(box.grow(0.5))
	var keep := _drape_bias
	for k in _sandbars.size():
		var poly := _sandbars[k]
		_drape_bias = keep
		_layer = L_SAND
		_fill_on_grid(st, poly, Y_AREA + 0.012, GRAVEL if gravel[k] else SAND)
		var ring := PackedVector2Array(poly)
		ring.append(poly[0])
		var inside := _inside_sign(ring)
		_drape_bias = SANDBAR_RIM_BIAS
		_layer = L_WET
		_band(st, ring, inside, 0.0, RIM_W, WET_GRAVEL if gravel[k] else WET_SAND, Y_AREA + 0.03)
		_drape_bias = SANDBAR_FOAM_BIAS
		_layer = L_FOAM
		_band(st, ring, -inside, 0.0, FOAM_W, FOAM, Y_AREA + 0.04)
	_drape_bias = keep
	_layer = L_GROUND


## Which side of a closed ring its inside is on: +1 the side Vector2(-d.y, d.x) points to.
func _inside_sign(ring: PackedVector2Array) -> float:
	return 1.0 if _ring_area(ring) > 0.0 else -1.0


## A band along a polyline between `off0` and `off1` metres out on the side `sign` (+1 the side
## Vector2(-d.y, d.x) points to), mitred at the bends (as the shore stone is), laid on the
## surface (`y` over it) in pieces of at most BAND_PIECE. `skip` (optional) leaves out the
## pieces whose middle it says yes to.
func _band(st, poly: PackedVector2Array, sign: float, off0: float, off1: float, col: Color, y: float, skip := Callable()) -> void:
	var n := poly.size()
	if n < 2:
		return
	var closed := poly[0].distance_to(poly[n - 1]) < 0.05
	var mit := PackedVector2Array()
	mit.resize(n)
	for i in n:
		var prev := i - 1 if i > 0 else (n - 2 if closed else -1)
		var next := i + 1 if i < n - 1 else (1 if closed else -1)
		var na := Vector2.ZERO
		var nb := Vector2.ZERO
		if prev >= 0 and poly[i].distance_to(poly[prev]) > 0.01:
			var d := (poly[i] - poly[prev]).normalized()
			na = Vector2(-d.y, d.x)
		if next >= 0 and poly[next].distance_to(poly[i]) > 0.01:
			var d := (poly[next] - poly[i]).normalized()
			nb = Vector2(-d.y, d.x)
		var m := na + nb
		if m.length() < 0.01:
			m = na if na != Vector2.ZERO else nb
		m = m.normalized()
		var cos_half := maxf(m.dot(nb if nb != Vector2.ZERO else na), 0.5)
		mit[i] = m * (sign / cos_half)
	for i in n - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var seg := a.distance_to(b)
		if seg < 0.02:
			continue
		var pieces := maxi(1, ceili(seg / BAND_PIECE))
		for k in pieces:
			var t0 := float(k) / pieces
			var t1 := float(k + 1) / pieces
			var p0 := a.lerp(b, t0)
			var p1 := a.lerp(b, t1)
			if skip.is_valid() and skip.call((p0 + p1) * 0.5):
				continue
			var m0 := mit[i].lerp(mit[i + 1], t0)
			var m1 := mit[i].lerp(mit[i + 1], t1)
			_quad(st, Vector3(p0.x + m0.x * off0, y, p0.y + m0.y * off0), Vector3(p1.x + m1.x * off0, y, p1.y + m1.y * off0),
					Vector3(p1.x + m1.x * off1, y, p1.y + m1.y * off1), Vector3(p0.x + m0.x * off1, y, p0.y + m0.y * off1),
					Vector3.UP, col)


## Whether a point lies on a sandbar (a natural bank's foam stops where a sandbar meets it).
func _on_sandbar(p: Vector2) -> bool:
	for k in _sandbars.size():
		if _sandbar_boxes[k].has_point(p) and Geometry2D.is_point_in_polygon(p, _sandbars[k]):
			return true
	return false


## Foot paths mostly (70 %) inside this (x, z) rect are under a landmark's paving: the Empik
## pavilion and its square (landmarks/centre.gd _build_square, _build_cepelia).
const FOOT_PAVED_OVER := Rect2(-893.0, 488.0, 75.0, 117.0)  # the whole Empik floor (SQ_AREA), F 2026-12-01: paths crossed the paving
func _mostly_in(flat: Array, r: Rect2) -> bool:
	var n := 0
	var inside := 0
	for i in range(0, flat.size() - 1, 2):
		n += 1
		if r.has_point(Vector2(float(flat[i]), float(flat[i + 1]))):
			inside += 1
	return n > 0 and float(inside) >= 0.7 * float(n)


func _build_paths(st) -> void:
	for p in data["paths"]:
		if p["k"] in ["cyclecross", "zebra"]:
			continue  # these lie on the road; the crossing builder paints them
		if int(p.get("hide", 0)) == 1:
			continue  # a walk over a plaza's own slabs, for the people only (bulwar_syrenka_ground.py)
		if p["k"] == "foot" and _in_pkin_forecourt(p["p"]):
			continue  # Teatr Studio's forecourt is one granite square, its bands drawn with it
		if p["k"] == "foot" and _mostly_in(p["p"], FOOT_PAVED_OVER):
			continue  # F 2026-12-01: the Empik square's own paving; OSM's old walks round the pavilion poked through
		var col: Color = COL["cycle"] if p["k"] == "cycle" else COL["foot"]
		if p.has("tone"):
			col = Color(p["tone"])  # a walk across a place's own paving takes its tone (centralna_ground.py)
		var y := Y_PATH + (0.005 if p["k"] == "cycle" else 0.0)
		_layer = L_CYCLE if p["k"] == "cycle" else (L_PLAZA if p.get("slabs", false) else L_FOOT)
		if p.has("tone") and (p["k"] == "cycle" or int(p.get("flat", 0)) == 1):
			# A toned cycle path (powisle_ground.py: grey asphalt) leaves the cycle layer, which
			# ground.gdshader paints brick red whatever the vertex colour says, for the asphalt's;
			# a `flat` walk (plain asphalt, no paver joints) goes there too.
			_layer = L_ROAD
		_dk = int(p.get("dk", -1))
		_strip(st, _pts(p["p"]), float(p["w"]), y, col)
	_dk = -1
	_layer = L_GROUND


## Street tree pits sit flush with the paving and share its ground mesh.
func _build_tree_pits(st) -> void:
	var pits: Array = data.get("tree_pits", [])
	var bias := _drape_bias
	_drape_bias = 0.115
	_layer = L_DIRT
	for i in range(0, pits.size(), 3):
		var centre := Vector2(pits[i], pits[i + 1])
		var along := Vector2.from_angle(pits[i + 2]) * 0.6
		var across := Vector2(-along.y, along.x)
		_fill_on_grid(st, PackedVector2Array([centre - along - across, centre + along - across,
				centre + along + across, centre - along + across]), Y_AREA + 0.011, Color("#574735"))
	_layer = L_GROUND
	_drape_bias = bias


## Smooth roads loop 2: the depth bias of service roads and living streets (the streets' 0.3).
const MINOR_ROAD_BIAS := 0.25


## Roads as strips `w` wide around their centreline shifted `c` to the right, except
## where a mapped carriageway area already covers them ("hide": metres along the road).
## Service lanes a landmark site has paved over (their ends, x z): the Empik square's old lane up
## the Metropol front (OSM 794's ends; landmarks/centre.gd _build_square), whose asphalt drew
## through the square's paving in dark patches (F, 2026-12-01, the day 1 / day 20 reel).
## The Presidential Palace's forecourt is stone slabs with no asphalt (3D view, 2026-12-22): its
## loop and its two ways out (landmarks/plac.gd _prez_ground paves them).
const PAVED_OVER := [[Vector2(-852.2, 593.2), Vector2(-881.0, 517.6)],
		[Vector2(-572.6, -995.2), Vector2(-558.8, -966.9)], [Vector2(-558.8, -966.9), Vector2(-592.0, -950.8)],
		[Vector2(-607.0, -979.1), Vector2(-572.6, -995.2)]]
func _paved_over(r: Dictionary) -> bool:
	if str(r.get("k", "")) != "service":
		return false
	var p: Array = r["p"]
	if p.size() < 4:
		return false
	var a := Vector2(float(p[0]), float(p[1]))
	var b := Vector2(float(p[p.size() - 2]), float(p[p.size() - 1]))
	for ends: Array in PAVED_OVER:
		if a.distance_to(ends[0]) < 1.0 and b.distance_to(ends[1]) < 1.0:
			return true
	return false


## The stretches of a service lane under a landmark's own paving (landmarks.gd `lane_free`), as `hide`
## runs. A cut end is drawn half a lane's width on (below), so each stretch starts and ends that much
## inside the plan's edge.
func _lane_hide(pts: PackedVector2Array, w: float) -> Array:
	var out := []
	for f: Array in _marks.lane_free:
		if not (f[1] as Rect2).intersects(_marks._box_of([pts]).grow(0.1)):
			continue
		var from := -1.0
		var s := 0.0
		for i in pts.size() - 1:
			var length := pts[i].distance_to(pts[i + 1])
			var n := maxi(1, ceili(length / 0.5))
			for k in n + (1 if i == pts.size() - 2 else 0):
				var at := s + length * k / n
				var inside := Geometry2D.is_point_in_polygon(pts[i].lerp(pts[i + 1], float(k) / n), f[0])
				if inside and from < 0.0:
					from = at
				elif not inside and from >= 0.0:
					out.append([from + (w * 0.5 if from > 0.0 else 0.0), at - w * 0.5])
					from = -1.0
			s += length
		if from >= 0.0:
			out.append([from + (w * 0.5 if from > 0.0 else 0.0), s])
	return out.filter(func(h: Array) -> bool: return h[1] > h[0])


func _build_roads(st) -> void:
	var keep := _drape_bias
	for r in data["roads"]:
		if _paved_over(r):
			continue
		var minor: bool = r["k"] in ["service", "living_street"]
		var finish: String = r.get("s", "")
		_layer = L_PLAZA if finish == "concrete" else L_ROAD
		var col: Color = COL["road_minor"] if minor else COL["road"]
		if r.has("tone"):
			col = Color(r["tone"])  # a car park's aisle in the lot's own asphalt (centralna_ground.py)
		var w := float(r["w"])
		var y := Y_ROAD - (0.005 if minor else 0.0)
		# Smooth roads loop 2 (F's crop by the PKiN driveway): a service road's 10 m pieces sag
		# over the grid's folds unlike the street's they run into, so 5 mm under it was not enough
		# and its paler asphalt poked up through the street in flags cut along the grid lines.
		# A lower depth bias (between the rail beds' and the roads') keeps it under every street.
		_drape_bias = MINOR_ROAD_BIAS if minor and keep >= 0.0 else keep
		_dk = int(r.get("dk", -1))
		var post_road := _dk < 0 and not bool(r.get("bridge", false))
		var full := _pts(r["p"])
		var tapered: bool = r.has("wv")
		var hide: Array = r.get("hide", [])
		if r["k"] == "service" and not _marks.lane_free.is_empty():
			hide = hide + _lane_hide(full, w)
		for run in _visible_runs(full, hide):
			if tapered:
				# Smooth roads (tools/road_smooth.py): a join's width step tapered over 20-30 m,
				# one mitred band whose ends are as wide as the next way's, so the round patches
				# at its ends and bends no longer bulge past the narrower way.
				var prof := _profile(r, full, run[3])
				var rp: PackedVector2Array = run[0]
				# Smooth roads loop 3: where the band goes under a mapped carriageway area, it runs
				# on half its width under the area (as a plain strip's square cap does), so an
				# area whose outline starts at a slant leaves no bare triangle by the kerb.
				var ws: PackedFloat32Array = prof[0]
				var cs: PackedFloat32Array = prof[1]
				if run[1] and rp.size() >= 2:
					rp.insert(0, rp[0] - (rp[1] - rp[0]).normalized() * ws[0] * 0.5)
					ws.insert(0, ws[0])
					cs.insert(0, cs[0])
				if run[2] and rp.size() >= 2:
					var e := rp.size() - 1
					rp.append(rp[e] + (rp[e] - rp[e - 1]).normalized() * ws[e] * 0.5)
					ws.append(ws[e])
					cs.append(cs[e])
				prof = [ws, cs]
				_band_var(st, rp, prof[0], prof[1], y, col, post_road)
				var mid := _offset_var(rp, prof[1])
				for i in rp.size():
					if i > 0 and i < rp.size() - 1:
						if absf((rp[i] - rp[i - 1]).angle_to(rp[i + 1] - rp[i])) <= 0.12:
							continue
					elif (i == 0 and run[1]) or (i == rp.size() - 1 and run[2]):
						continue
					# At a tapered join both ways are this wide: the patch only rounds the joint.
					_disc(st, mid[i], prof[0][i] * 0.5, y, col)
					if post_road:
						_posts.road_disc(mid[i], prof[0][i] * 0.5)
				continue
			var poly := _offset(run[0], float(r.get("c", 0.0)))
			# Smooth roads loop 6 (F's crop at Marszałkowska by Złota): the same half-width run
			# under a mapped carriageway area for a plain strip too, or an area outline that starts
			# at a slant leaves a bare triangle of pavement between the street and the tram bed.
			if run[1] and poly.size() >= 2:
				poly.insert(0, poly[0] - (poly[1] - poly[0]).normalized() * w * 0.5)
			if run[2] and poly.size() >= 2:
				var pe := poly.size() - 1
				poly.append(poly[pe] + (poly[pe] - poly[pe - 1]).normalized() * w * 0.5)
			_strip(st, poly, w, y, col, false, Callable(), post_road)
			# Round patches fill the gaps at the ends and wherever the road bends; not
			# where an area takes over (the area has the exact shape there).
			for i in poly.size():
				var bend := 1.0
				if i > 0 and i < poly.size() - 1:
					bend = absf((poly[i] - poly[i - 1]).angle_to(poly[i + 1] - poly[i]))
				elif (i == 0 and run[1]) or (i == poly.size() - 1 and run[2]):
					continue
				if bend > 0.12:
					_disc(st, poly[i], w * 0.5, y, col)
					if post_road:
						_posts.road_disc(poly[i], w * 0.5)
				else:
					_bend_wedge(st, poly[i - 1], poly[i], poly[i + 1], w * 0.5, y, col)
	_drape_bias = keep
	_dk = -1
	_layer = L_GROUND


## Closes the outside of a gentle bend at `b`, where the two pieces of a street's strip meet square and leave a
## wedge open: from behind the car the pale ground in it was a thin bright line across the street, at about 3,000
## bends of the city (2026-12-31). One triangle on the end edge of the first piece.
func _bend_wedge(st, a: Vector2, b: Vector2, c: Vector2, half: float, y: float, col: Color) -> void:
	var wedge := bend_wedge(a, b, c, half)
	if not wedge.is_empty():
		_tri(st, Vector3(wedge[0].x, y, wedge[0].y), Vector3(wedge[1].x, y, wedge[1].y),
				Vector3(wedge[2].x, y, wedge[2].y), Vector3.UP, col)


## The corners of that triangle: the outer corner of each piece, then the first piece's inner corner; empty when
## the pieces meet within a millimetre.
static func bend_wedge(a: Vector2, b: Vector2, c: Vector2, half: float) -> PackedVector2Array:
	var d0 := (b - a).normalized()
	var d1 := (c - b).normalized()
	var out := (d0 - d1).normalized()
	if d0 == Vector2.ZERO or d1 == Vector2.ZERO or (d0 - d1).length() * half < 0.001:
		return PackedVector2Array()
	var n0 := d0.orthogonal() * signf(d0.orthogonal().dot(out)) * half
	var n1 := d1.orthogonal() * signf(d1.orthogonal().dot(out)) * half
	return PackedVector2Array([b + n0, b + n1, b - n0])


## The tunnels' floor beside their roads (the cutaway shows it): dark concrete.
const TUNNEL_FLOOR := Color("#5f5b55")


## Loop 3b: the tunnels' roads (`tunnels.roads`), on their tunnel's floor, with a centre line and
## (2026-11-08) the floor from wall to wall; under the ground, so seen in the portals' mouths and
## through the tunnel cutaway.
func _build_tunnel_roads(st) -> void:
	_layer = L_ROAD
	for r in data.get("tunnels", {}).get("roads", []):
		_tn = int(r.get("tn", -1))
		if _tn < 0:
			continue
		var poly := _pts(r["p"])
		# F (2026-11-08, the tunnel cutaway): the floor from wall to wall under the road, so the
		# cut over the tunnel never looks past the road's edge into the void under the ground.
		var half := 0.0
		for d in _tunnels:
			if int(d["g"]) == _tn:
				half = maxf(half, maxf(float(d["l"]), float(d["r"])) + 0.3)
		# Wiadukt Markiewicza's passages have the model's own walks from kerb to wall, one lane each
		# (landmarks/karowa.gd): no bare floor over them, no centre line.
		var own_walks := _on_markiewicz(poly)
		if half * 2.0 > float(r["w"]) and not own_walks:
			_layer = L_GROUND
			_strip(st, poly, half * 2.0 + 0.4, Y_GROUND, TUNNEL_FLOOR, false)
			_layer = L_ROAD
		_strip(st, poly, float(r["w"]), Y_ROAD, COL["road"], true)
		if not own_walks:
			_layer = L_MARK
			_dashes(st, poly, 0.0, 3.0, 6.0, 0.15)
		_layer = L_ROAD
	_tn = -1
	_layer = L_GROUND


## The stretches of a polyline outside the hidden [s0, s1] ranges: [points, cut at
## the start, cut at the end] each.
func _visible_runs(poly: PackedVector2Array, hide: Array) -> Array:
	if hide.is_empty():
		var all_s := PackedFloat32Array([0.0])
		for i in range(1, poly.size()):
			all_s.append(all_s[i - 1] + poly[i].distance_to(poly[i - 1]))
		return [[poly, false, false, all_s]]
	var runs := []
	var cur := PackedVector2Array()
	var cur_s := PackedFloat32Array()
	var cut_start := false
	var s := 0.0
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var length := a.distance_to(b)
		var cuts := [0.0, length]
		for h in hide:
			for c in [float(h[0]) - s, float(h[1]) - s]:
				if c > 0.0 and c < length:
					cuts.append(c)
		cuts.sort()
		for k in cuts.size() - 1:
			var c0: float = cuts[k]
			var c1: float = cuts[k + 1]
			if c1 - c0 < 0.001:
				continue
			var mid := s + (c0 + c1) * 0.5
			var hidden := false
			for h in hide:
				if mid >= float(h[0]) and mid <= float(h[1]):
					hidden = true
			var p0 := a.lerp(b, c0 / length) if length > 0.0 else a
			var p1 := a.lerp(b, c1 / length) if length > 0.0 else b
			if hidden:
				if cur.size() >= 2:
					runs.append([cur, cut_start, true, cur_s])
				cur = PackedVector2Array()
				cur_s = PackedFloat32Array()
				cut_start = true
			else:
				if cur.is_empty():
					cur.append(p0)
					cur_s.append(s + c0)
				cur.append(p1)
				cur_s.append(s + c1)
		s += length
	if cur.size() >= 2:
		runs.append([cur, cut_start, false, cur_s])
	return runs


## Smooth roads: a tapered road's (`wv`, `cv`: width and centre offset per point of `p`) width
## and offset at each distance in `along` (metres from its first point), by its cumulative length.
func _profile(r: Dictionary, full: PackedVector2Array, along: PackedFloat32Array) -> Array:
	var wv: Array = r["wv"]
	var cv: Array = r["cv"]
	var ws := PackedFloat32Array()
	var cs := PackedFloat32Array()
	var k := 0
	var s0 := 0.0
	for s in along:
		while k < full.size() - 2 and s0 + full[k].distance_to(full[k + 1]) < s:
			s0 += full[k].distance_to(full[k + 1])
			k += 1
		var ln := full[k].distance_to(full[k + 1]) if k < full.size() - 1 else 0.0
		var t := clampf((s - s0) / ln, 0.0, 1.0) if ln > 0.0 else 0.0
		var k1 := mini(k + 1, wv.size() - 1)
		ws.append(lerpf(float(wv[k]), float(wv[k1]), t))
		cs.append(lerpf(float(cv[k]), float(cv[k1]), t))
	return [ws, cs]


## A polyline moved off[i] metres to its right at point i, mitred at the corners.
static func _offset_var(poly: PackedVector2Array, off: PackedFloat32Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := poly.size()
	for i in n:
		var back := (poly[i] - poly[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var ahead := (poly[i + 1] - poly[i]).normalized() if i < n - 1 else Vector2.ZERO
		if back == Vector2.ZERO:
			back = ahead
		if ahead == Vector2.ZERO:
			ahead = back
		var r0 := Vector2(-back.y, back.x)
		var r1 := Vector2(-ahead.y, ahead.x)
		var m := (r0 + r1).normalized()
		if m == Vector2.ZERO:
			m = r1
		out.append(poly[i] + m * off[i] / maxf(m.dot(r1), 0.5))
	return out


## A band between two offset lines of `poly` (widths and centre offsets per point): one quad per
## piece, shared edges, so its width can change smoothly along it (cut into the 10 m pieces the
## draped strips use).
func _band_var(st, poly: PackedVector2Array, ws: PackedFloat32Array, cs: PackedFloat32Array, y: float, col: Color, post_road := false) -> void:
	var lo := PackedFloat32Array()
	var hi := PackedFloat32Array()
	for i in poly.size():
		lo.append(cs[i] - ws[i] * 0.5)
		hi.append(cs[i] + ws[i] * 0.5)
	var left := _offset_var(poly, lo)
	var right := _offset_var(poly, hi)  # + is to the right, as _strip's `side`
	for i in poly.size() - 1:
		var d := poly[i + 1] - poly[i]
		if d.length() < 0.01:
			continue
		_axis = d.normalized()
		if post_road:
			_posts.road(PackedVector2Array([right[i], right[i + 1], left[i + 1], left[i]]))
		var pieces := maxi(1, ceili(d.length() / 10.0)) if _drape_bias >= 0.0 else 1
		for k in pieces:
			var t0 := float(k) / pieces
			var t1 := float(k + 1) / pieces
			var a := right[i].lerp(right[i + 1], t0)
			var b := right[i].lerp(right[i + 1], t1)
			var c := left[i].lerp(left[i + 1], t1)
			var e := left[i].lerp(left[i + 1], t0)
			_quad(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), Vector3(e.x, y, e.y), Vector3.UP, col)
	_axis = Vector2.ZERO


## A polyline moved `off` metres to its right, mitred at the corners.
static func _offset(poly: PackedVector2Array, off: float) -> PackedVector2Array:
	if absf(off) < 0.001:
		return poly
	var out := PackedVector2Array()
	var n := poly.size()
	for i in n:
		var back := (poly[i] - poly[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var ahead := (poly[i + 1] - poly[i]).normalized() if i < n - 1 else Vector2.ZERO
		if back == Vector2.ZERO:
			back = ahead
		if ahead == Vector2.ZERO:
			ahead = back
		var r0 := Vector2(-back.y, back.x)
		var r1 := Vector2(-ahead.y, ahead.x)
		var m := (r0 + r1).normalized()
		if m == Vector2.ZERO:
			m = r1
		out.append(poly[i] + m * off / maxf(m.dot(r1), 0.5))
	return out


## Mapped carriageway areas (area:highway): the exact road surface, junction boxes
## and bus bays included; hatched areas are asphalt too (the hatching comes later).
func _build_carriageways(st) -> void:
	_layer = L_ROAD
	var keep := _drape_bias
	for c in data.get("carriage", []):
		_dk = int(c.get("dk", -1))
		var minor: bool = c["k"] in ["service", "living_street"]
		_drape_bias = MINOR_ROAD_BIAS if minor and keep >= 0.0 else keep
		var road_col: Color = COL["road_minor"] if minor else COL["road"]
		if c.has("tone"):
			road_col = Color(c["tone"])  # a car park's own aisle tone (centralna_ground.py)
		var poly := _pts(c["p"])
		if _dk < 0 and not bool(c.get("bridge", false)):
			_posts.road(poly)
		_fill(st, poly, Y_ROAD - (0.005 if minor else 0.0), road_col)
	# Round 3 (F: "one clean asphalt surface"): the bare pockets walled in by roads where a
	# driveway leaves a street (`asphalt_fills`, tools/road_smooth.py fill_pockets).
	_drape_bias = MINOR_ROAD_BIAS if keep >= 0.0 else keep
	for f in data.get("asphalt_fills", []):
		var poly := _pts(f["p"])
		if int(f.get("dk", -1)) < 0 and not bool(f.get("bridge", false)):
			_posts.road(poly)
		if f.has("g"):
			# Laid on the terrain grid's own triangles: a wide sheet in a hollow (tools/karowa_road.py).
			_fill_on_grid(st, poly, Y_ROAD - 0.005, COL["road"])
		else:
			_fill(st, poly, Y_ROAD - 0.005, COL["road"])
	_drape_bias = keep
	_dk = -1
	_layer = L_GROUND


const SURFACE_STYLE := {
	"paving": ["#ddd6c8", 4.0],
	# Krajobraz K2 (2026-11-02): Chmielna's new granite slabs (tools/planted_trees.py re-tags its
	# pedestrian areas), a cooler grey than the old concrete setts' warm paving.
	"granite": ["#c9c7c1", 4.0],
	# Plac Pięciu Rogów (2026-11-06, F's photos; tools/car_free.py ZONE_SURFACE): the square's pale
	# fibre-concrete slabs, one level over the old junction and over Chmielna's granite crossing it;
	# the plaza's 2.4 m slab joints (ground.gdshader id 2), the photos' ~2 m slabs.
	"concrete": ["#d8d5cd", 2.0],
	# The square's flush "sadzawka": a round film of water on the slabs, a drain in its middle (the
	# wet band's shading, L_WET, its colour from the vertex).
	"wet": ["#a3adb0", 17.0],
	"ballast": ["#8f887d", 15.0],
	# Old granite setts under parked cars (tools/mlotek_carpark.py, F 2026-12-22): the ballast's
	# stone grain, grey-beige, laid over the car park's asphalt and slabs.
	"setts": ["#a19c92", 15.0],
	"flowerbed": ["#6c9844", 11.0],
	"construction": ["#a48b6a", 12.0],
	# A finished building site's car park (tools/port_bridge.py: the lot north-west of Port
	# Czerniakowski's footbridge): the minor roads' asphalt.
	"parking": ["#55595f", 6.0],
	"playground": ["#c98a64", 13.0],
	"fountain": ["#5ea8d8", 3.0],
	# A dry fountain (DRY_FOUNTAINS): dark wet granite in 2.4 m slabs, walked and driven on.
	"mirror": ["#41474d", 2.0],
}


## Fountains that are a water mirror, not a basin: a film of water on flush granite with mist jets
## (a point inside each ring). Drawn as dark slabs, no shore and no water (tools/bake_water.py
## keeps the same list). The Syrenka's "Fontanna" has jets and lights in syrenka_plaza.gd.
const DRY_FOUNTAINS: Array[Vector2] = [
	Vector2(515.0, -660.5),  # upper Vistula boulevard
	Vector2(1316.55, -2289.18),  # Skwer Markowska pavement fountain
]


## Whether fountain ring `p` (flat x, z pairs) is one of DRY_FOUNTAINS.
func is_dry_fountain(p: Array) -> bool:
	var ring := _pts(p)
	for q in DRY_FOUNTAINS:
		if Geometry2D.is_point_in_polygon(q, ring):
			return true
	return false


## Each surface kind's height over Y_AREA + 0.01, in millimetre steps (Plac Defilad, F 2026-11-09: the
## flowerbeds' speckled patches flickered behind the museum). All kinds were laid at exactly the
## same height, so where a flowerbed, playground or fountain lies inside OSM paving the two were
## coplanar and the depth test picked a winner per pixel, a different one every frame. Now a fixed
## order: paving, ballast, concrete, car parks, granite, building sites and playgrounds,
## beds and gardens, fountains, the wet film. Stays under the paths (Y_PATH 0.04).
const SURFACE_LIFT := {
	"paving": 0.0, "ballast": 0.002, "parking": 0.005, "concrete": 0.004, "granite": 0.006, "setts": 0.008,
	"construction": 0.008, "playground": 0.008, "flowerbed": 0.010, "garden": 0.010,
	"fountain": 0.012, "wet": 0.014,
}


## Paved surfaces that are really lawn (OpenStreetMap tags them `paving`): the Royal Castle's
## Lower Garden's sunken lawn carpet (Ogród Dolny, restored 2019; GUGiK orthophoto and the
## castle's photos, docs/landmarks/specs/zamek.md "Gardens"). Each is the outline's vertex mean.
const LAWN_CARPETS := [Vector2(-484.6, -1614.6)]
const LAWN_CARPET := "#78a84a"


func _is_lawn_carpet(flat: Array) -> bool:
	var c := Vector2.ZERO
	var n := 0
	for i in range(0, flat.size() - 1, 2):
		c += Vector2(flat[i], flat[i + 1])
		n += 1
	if n == 0:
		return false
	c /= n
	for at: Vector2 in LAWN_CARPETS:
		if c.distance_to(at) < 3.0:
			return true
	return false


## Loop 3b-2: a surface the bake put on a bridge deck (`dk`: a bridge's pavement or tram bed,
## bake_roads.py level_surfaces) is laid on the deck; the rest on the ground's own triangles.
func _build_surfaces(st) -> void:
	# The street over a railway mouth has a paved top and the cutting's ground below it.
	# Use the fill's own outline so the drawn top and the driving surface have the same edge.
	_layer = L_PLAZA
	for plate: Dictionary in _street_plates:
		if not _in_sector or _sector_rect.intersects(plate["box"]):
			_fill(st, plate["ring"], Y_AREA + 0.01, COL["plaza"])
	var platforms := _rail_platform_polys()
	for a in data.get("surfaces", []):
		if a["k"] == "construction" and _mostly_in(a["p"], FOOT_PAVED_OVER.grow(40.0)):
			continue  # F 2026-12-01: the old car park's building site, the Empik square now (brown strips)
		var style: Array = SURFACE_STYLE.get(a["k"], ["#cfc7b5", 0.0])
		if a["k"] == "fountain" and is_dry_fountain(a["p"]):
			style = SURFACE_STYLE["mirror"]
		elif a["k"] == "fountain" and _basin_water(st, _pts(a["p"])):
			continue
		if a["k"] == "paving" and _is_lawn_carpet(a["p"]):
			style = [LAWN_CARPET, style[1]]
		_layer = float(style[1])
		_dk = int(a.get("dk", -1))
		var y := Y_AREA + 0.01 + float(SURFACE_LIFT.get(a["k"], 0.0))
		if a.has("tone"):
			# A place's own tone for its kind (tools/centralna_ground.py: the station apron's
			# greys, F 2026-12-03 "no black asphalt next to white ground").
			style = [a["tone"], style[1]]
		if a["k"] == "construction" and _marks != null and not (_marks.site_free as Array).is_empty():
			# A landmark stands on part of this building site (landmarks.gd site_free): its own ground there.
			for part in _cut_out(_pts(a["p"]), _marks.site_free.map(func(f: Array) -> Array: return [f[1], f[0]])):
				_fill_on_grid(st, part, y, Color(style[0]))
			continue
		if a.get("raised_island", 0) == 1:
			# Beds and narrow dividers sit well above the raised island: both are draped in long pieces, and
			# at 1 cm the island's own pieces came through and hid the whole bed (Emilii Plater, 2026-12-26).
			if a["k"] == "garden":
				_layer = L_GREEN
			_fill(st, _pts(a["p"]), KERB_UP + 0.1, Color(style[0]))
		elif _dk >= 0:
			_fill(st, _pts(a["p"]), y, Color(style[0]))
		elif a["k"] == "ballast":
			# Where a carriageway crosses the tracks they lie in the road's own paving, not on
			# stones (F, 2026-11-20, the tracks across Rondo de Gaulle'a): cut those out too.
			var ring := _pts(a["p"])
			var middle := Vector2.ZERO
			for p in ring:
				middle += p / ring.size()
			if green_track(middle):
				_layer = L_GREEN
				style = [COL["grass"], style[1]]
			for part in _cut_out(_pts(a["p"]), platforms + _carriage_polys(a["p"])):
				_fill_on_grid(st, part, y, Color(style[0]))
		else:
			_fill_on_grid(st, _pts(a["p"]), y, Color(style[0]))
	_dk = -1
	_build_pkin_ground(st)
	_layer = L_GROUND


## Lays the water of one of the Palace's basins (palace_basins.gd) level at its own height instead of draped on the
## ground, out to the middle of its rim; false when outline `poly` is no such basin.
func _basin_water(st, poly: PackedVector2Array) -> bool:
	var basin := PalaceBasins.at(_poly_box(poly).get_center())
	if basin.is_empty():
		return false
	var c: Vector2 = basin["c"]
	if not _draws(c):
		return true
	var y := PalaceBasins.water_y(self, basin)
	var r := (float(basin["r"]) + float(basin["r_in"])) * 0.5
	var sides := 32
	for i in sides:
		var a := Vector2.from_angle(TAU * i / sides) * r
		var b := Vector2.from_angle(TAU * (i + 1) / sides) * r
		for v: Vector2 in [c, c + a, c + b]:
			st.set_color(COL["water"])
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(maxf(_drape_bias, 0.0), L_WATER))
			st.set_uv2(v)
			st.add_vertex(Vector3(v.x, y, v.y))
	return true


## The street carriageways (centrum.json `carriage` of a road class; not the service ways, nor the
## emergency and no-entry areas painted over the tracks) that overlap the outline `flat`, as
## [box, polygon] for _cut_out.
const CROSSING_KINDS := ["primary", "primary_link", "secondary", "secondary_link", "tertiary", "tertiary_link",
		"residential", "unclassified"]
func _carriage_polys(flat: Array) -> Array:
	var poly := _pts(flat)
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	var out := []
	for c in data.get("carriage", []):
		if not String(c.get("k", "")) in CROSSING_KINDS:
			continue
		var q := _pts(c["p"])
		if q.size() < 3:
			continue
		var cb := Rect2(q[0], Vector2.ZERO)
		for p in q:
			cb = cb.expand(p)
		if cb.intersects(box):
			out.append([cb, q])
	return out


## OSM's railway platforms (0.9 m) as outlines with their boxes. The ballast (landuse=railway)
## round them is laid on the ground's triangles, which rise onto a platform's top: drawn there it
## covered Stadion's and Wschodnia's platforms in brown stones (2026-11-06), so it is cut away.
func _rail_platform_polys() -> Array:
	var out := []
	for a in data.get("platforms", []):
		if float(a["h"]) < 0.7:
			continue
		var poly := _pts(a["p"])
		if poly.size() < 3:
			continue
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		out.append([box, poly])
	return out


## `poly` without the outlines in `holes` ([box, outline] each): a hole wholly inside is split
## off by a line through its middle first (a polygon fill has no holes).
func _cut_out(poly: PackedVector2Array, holes: Array) -> Array[PackedVector2Array]:
	var parts: Array[PackedVector2Array] = [poly]
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	for h: Array in holes:
		if not box.intersects(h[0]):
			continue
		var hole: PackedVector2Array = h[1]
		var next: Array[PackedVector2Array] = []
		for p in parts:
			var cut := Geometry2D.clip_polygons(p, hole)
			var holed := false
			for c in cut:
				holed = holed or Geometry2D.is_polygon_clockwise(c)
			if not holed:
				next.append_array(cut)
				continue
			var hb: Rect2 = h[0]
			var mid := hb.get_center()
			var big := 1.0e5
			for half: PackedVector2Array in [
					PackedVector2Array([Vector2(-big, -big), Vector2(mid.x, -big), Vector2(mid.x, big), Vector2(-big, big)]),
					PackedVector2Array([Vector2(mid.x, -big), Vector2(big, -big), Vector2(big, big), Vector2(mid.x, big)])]:
				for piece in Geometry2D.intersect_polygons(p, half):
					if Geometry2D.is_polygon_clockwise(piece):
						continue
					for c in Geometry2D.clip_polygons(piece, hole):
						if not Geometry2D.is_polygon_clockwise(c):
							next.append(c)
		parts = next
	return parts


func _build_steps(st) -> void:
	_layer = L_STEPS
	# Smooth roads loop 7 (F's ChatGPT target, 2026-11-05): a flight that ends at a metro
	# entrance (`down`, tools/road_smooth.py metro_steps) goes down into it: its treads darken
	# towards the entrance's deep end.
	for p in data.get("steps", []):
		var poly := _pts(p["p"])
		if _in_trybuna(p["p"]) or in_site_flight(poly):
			# Flights 663, 668 and 1045 continue across the verge above Solec's top walk.
			if poly.size() == 3 and site_flight_at(poly[1]) == "bulwar_solec":
				var outer: Vector2 = poly[2] if site_flight_at(poly[0]) != "" else poly[0]
				_strip(st, PackedVector2Array([poly[1], outer]), 1.9, Y_PATH, Color("#c9c5ba"))
			continue  # the site builds this flight itself (SITE_FLIGHTS)
		if int(p.get("bare", 0)) == 1:
			continue  # a wide flight with its own treads (tools/pkin_ground.py): the painted strip would show at its ends
		var deep := int(p.get("down", -1))
		if deep < 0 or poly.size() != 2:
			_strip(st, poly, 2.4, Y_PATH + 0.01, Color("#d2cabb"))
			continue
		var top := poly[1 - deep]
		var bottom := poly[deep]
		var length := top.distance_to(bottom)
		var n := maxi(2, int(length / 0.34))
		var dir := (bottom - top) / length
		for i in n:
			var k := float(i) / float(n - 1)
			var tone := Color("#d2cabb").lerp(Color("#34363b"), k * k * 0.85 + k * 0.15)
			var a := top + dir * (length * float(i) / float(n))
			var b := top + dir * (length * float(i + 1) / float(n))
			_strip(st, PackedVector2Array([a, b]), 2.4, Y_PATH + 0.01, tone, false)
	_layer = L_GROUND


# --- stairs across the city ----------------------------------------------------

## Stairs across the city (F, 2026-11-07: "look on the map to the places where we have stairs,
## map them and improve"). Every OSM flight was a flat beige strip on the ground with painted
## tread lines (_build_steps), so Kamienne Schodki, the Skarpa's stairs and the stairs off the
## viaducts read as a ramp of paint on a slope. Where the flight drops at least STAIR_MIN_DROP
## (over the drawn ground, or from a deck the flight starts on) it is now a stone flight: flat
## treads and risers of about STAIR_RISER each (a stretch where the ground levels off becomes a
## landing), cheek walls down to the ground on both sides, the handrails OSM maps (`hr`) and
## the pram channels of a ramp (`rp`). The tags come from tools/stairs.py (`n`, `w`, `hr`, `rp`,
## `sf`, `br`). They go into the building meshes (no new draw call) and don't collide: the car
## drives the ground under them as before. Flights in a sunken place (SUNKEN: its site draws the
## treads), escalators (`cv`) and those in STAIR_SKIP (a landmark that builds its own) stay flat.
const STAIR_MIN_DROP := 0.35
const STAIR_RISER := 0.16
## Treads at least this deep (a short steep flight gets taller risers, not paper-thin treads).
const STAIR_MIN_TREAD := 0.26
const STAIR_SAMPLE := 0.25
const STAIR_GRAND_DROP := 0.25   ## a grand flight shows from a lower drop: the highest ground across it hides some
const STAIR_CHEEK_W := 0.28
const STAIR_CHEEK_UP := 0.16
const STAIR_TONE := {"stone": "#c6c0b4", "concrete": "#b7b3aa", "sett": "#a29b91", "metal": "#767b81",
		"wood": "#8d6e50", "": "#c2bcb0"}
const STAIR_CHEEK := Color("#a49e93")
const STAIR_RAIL := Color("#2c3035")
## Places whose stairs a landmark builds itself (centre, half size): Most Poniatowskiego's tower
## stairs (landmarks._pt_ramp).
## F 2026-12-01 ("what is this on the Empik side"): the pavilion's old north-west corner, two short
## OSM flights and a scrap of mapped park under the Empik square (landmarks/centre.gd _build_square);
## its stone plinth is the step now.
const STAIR_SKIP: Array[Rect2] = [Rect2(-861.0, 540.0, 15.0, 12.0)]
## Flights a landmark site builds itself (the facade kit's `kit_stair_flight`), by site key: their
## footprints in plan with the site's parapets. An OSM flight with a point in one is neither built
## (`_stair_flight`) nor painted (`_build_steps`), and city_barriers.gd draws no barrier line in one
## (2026-12-20, Kino Muranów: four builders drew its side flights at once: the site's boxes, the
## bake's flight profiled from the grid's slope, a painted strip and a white balustrade line).
## game/tools/check_site_ground.gd: every OSM flight end in a footprint, and every flight the site
## builds, lies in it.
const SITE_FLIGHTS := {
	"zaglebie_row": [
		[Vector2(-2107.17, -1004.61), Vector2(-2104.80, -1000.19), Vector2(-2105.84, -999.63), Vector2(-2108.21, -1004.06)],
		[Vector2(-2092.78, -977.72), Vector2(-2090.41, -973.30), Vector2(-2091.45, -972.74), Vector2(-2093.82, -977.17)],
	],
	# Ministerstwo Finansów, the five risers in front of the three south portals.
	"mf": [[Vector2(-553.142, -387.467), Vector2(-535.493, -393.013), Vector2(-536.296, -395.569), Vector2(-553.945, -390.024)]],
	# Holy Cross: the two side flights up to the terrace (landmarks/kp_krzyz.gd `_krzyz_terrace`)
	"sw_krzyz": [
		[Vector2(-466.52, -546.13), Vector2(-465.36, -541.96), Vector2(-462.08, -542.87), Vector2(-463.24, -547.04)],
		[Vector2(-458.21, -517.88), Vector2(-456.43, -512.20), Vector2(-453.19, -513.22), Vector2(-454.97, -518.90)],
	],
	# Along the new quay, including both halves of 676 and 678. Flight 672 already
	# belongs to schodki_wisla_w and stays in that band's SCHODKI_FLIGHTS.
	"bulwar_kopernik": [
		[Vector2(261, -1025), Vector2(275, -1033), Vector2(277, -1029), Vector2(263, -1022)],
		[Vector2(312, -977), Vector2(314, -980), Vector2(333, -974), Vector2(331, -969)],
		[Vector2(320, -982), Vector2(328, -986), Vector2(329, -982), Vector2(322, -979)],
		[Vector2(358, -939), Vector2(364, -951), Vector2(367, -948), Vector2(361, -936)],
	],
	# Stone boulevard. Include the surveyed ends as well as the widened and squared-off treads.
	"bulwar_stone_a": [
		[Vector2(-253.3, -1524.7), Vector2(-243.49, -1512.93), Vector2(-247.22, -1509.34), Vector2(-258.03, -1520.17)],
		[Vector2(-231.35, -1498.11), Vector2(-227.41, -1493.57), Vector2(-229.31, -1491.73), Vector2(-233.27, -1496.26)],
		[Vector2(-259.0, -1495.4), Vector2(-260.7, -1486.4), Vector2(-264.6, -1487.0), Vector2(-263.0, -1495.8)],
	],
	"bulwar_stone_b": [
		[Vector2(-140.3, -1395.5), Vector2(-126.0, -1384.5), Vector2(-129.1, -1381.3), Vector2(-143.0, -1393.0)],
		[Vector2(-120.8, -1380.3), Vector2(-115.5, -1376.0), Vector2(-119.1, -1372.3), Vector2(-124.5, -1376.5)],
		[Vector2(-98.7, -1354.7), Vector2(-88.1, -1344.6), Vector2(-91.6, -1341.8), Vector2(-101.7, -1351.7)],
		[Vector2(-147.0, -1366.0), Vector2(-137.8, -1362.1), Vector2(-142.2, -1357.0), Vector2(-149.0, -1363.4)],
	],
	# Solec: nine cross flights. The short spur 1470 ends in open water below the
	# vertical quay wall, so do not paint its generic stair on the river.
	"bulwar_solec": [
		[Vector2(907.4, -282.1), Vector2(908.0, -282.1), Vector2(908.0, -281.6), Vector2(907.4, -281.6)],
		[Vector2(801.77, -425.53), Vector2(795.15, -420.69), Vector2(796.33, -419.07), Vector2(802.95, -423.91)],
		[Vector2(848.20, -360.54), Vector2(841.37, -355.81), Vector2(842.50, -354.16), Vector2(849.33, -358.89)],
		[Vector2(862.28, -340.73), Vector2(855.66, -336.00), Vector2(856.82, -334.37), Vector2(863.44, -339.10)],
		[Vector2(876.78, -320.53), Vector2(870.05, -315.70), Vector2(871.22, -314.07), Vector2(877.95, -318.90)],
		[Vector2(905.68, -280.03), Vector2(898.95, -275.20), Vector2(900.12, -273.57), Vector2(906.85, -278.40)],
		[Vector2(919.19, -258.74), Vector2(913.97, -255.11), Vector2(915.11, -253.46), Vector2(920.33, -257.09)],
		[Vector2(925.29, -249.63), Vector2(919.96, -245.90), Vector2(921.11, -244.27), Vector2(926.44, -248.00)],
		[Vector2(935.72, -233.65), Vector2(930.29, -230.13), Vector2(931.38, -228.45), Vector2(936.81, -231.97)],
		[Vector2(967.59, -179.07), Vector2(961.84, -175.88), Vector2(962.81, -174.13), Vector2(968.56, -177.32)],
	],
	# Młotek's entrance steps (landmarks/srodmiescie.gd `_build_mlotek_foot`): u 30.3..34.1, v 20.0..22.6
	"mlotek": [
		[Vector2(98.98, 38.28), Vector2(102.50, 36.84), Vector2(103.48, 39.24), Vector2(99.97, 40.68)],
		# the broad stair down to the car park (mlotek_yard.gd), OSM 1361 and 1911 (upper run), 1910 (lower)
		[Vector2(100.78, 41.87), Vector2(103.37, 40.80), Vector2(107.24, 50.24), Vector2(104.65, 51.30)],
		[Vector2(99.74, 54.61), Vector2(105.47, 52.26), Vector2(107.67, 57.63), Vector2(101.94, 59.98)],
		# the woods' flights down the escarpment (mlotek_yard.gd WOODS), OSM 1364, 1906, 1913, 1914, 1005
		[Vector2(145.98, 56.01), Vector2(145.19, 56.18), Vector2(144.02, 50.69), Vector2(144.81, 50.52)],
		[Vector2(133.77, 57.04), Vector2(133.06, 56.67), Vector2(136.43, 50.26), Vector2(137.14, 50.63)],
		[Vector2(141.92, 44.17), Vector2(141.33, 43.62), Vector2(152.28, 31.93), Vector2(152.87, 32.48)],
		[Vector2(145.32, 63.28), Vector2(145.02, 64.02), Vector2(140.68, 62.22), Vector2(140.98, 61.48)],
		[Vector2(137.93, 60.29), Vector2(137.61, 61.03), Vector2(135.47, 60.11), Vector2(135.79, 59.37)],
	],
	# Kino Muranów (landmarks/muranow.gd KM_SIDE_N, KM_SIDE_S, KM_MAIN, KM_282), frame KM_O/KM_U/KM_V.
	"kino_muranow": [
		# north side flight, OSM 283: u -23.9..-11.5, v -9.4..-1.5
		[Vector2(-1673.23, -1228.51), Vector2(-1667.27, -1217.65), Vector2(-1660.35, -1221.45), Vector2(-1666.31, -1232.31)],
		# south side flight, OSM 94: u 11.5..23.9, v -10.0..-2.6
		[Vector2(-1656.73, -1197.22), Vector2(-1650.76, -1186.35), Vector2(-1644.28, -1189.91), Vector2(-1650.25, -1200.78)],
		# main flight, OSM 807: u -7.9..7.9, v -11.8..-7.6
		[Vector2(-1667.64, -1213.34), Vector2(-1660.04, -1199.50), Vector2(-1656.36, -1201.52), Vector2(-1663.96, -1215.36)],
		# flight 282: u 20.0..23.4, v -1.2..2.3
		[Vector2(-1644.93, -1194.00), Vector2(-1643.30, -1191.02), Vector2(-1640.23, -1192.71), Vector2(-1641.87, -1195.69)],
	],
}


## The site whose own flight footprint (SITE_FLIGHTS) holds plan point p, or "".
static func site_flight_at(p: Vector2) -> String:
	for site: String in SITE_FLIGHTS:
		for ring: Array in SITE_FLIGHTS[site]:
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(ring)):
				return site
	return ""


## True when any point of a plan line lies in a site's own flight footprint.
static func in_site_flight(pts: PackedVector2Array) -> bool:
	for q in pts:
		if site_flight_at(q) != "":
			return true
	return false


## Green areas under a landmark's paving (their centre in the rect): not drawn.
const AREA_SKIP: Array[Rect2] = [Rect2(-861.0, 540.0, 15.0, 12.0)]


## Every flight's 3D build (see above). Returns how many flights were built.
func _build_stair_flights(st) -> int:
	_uv2 = Vector2(0.5, -1.0)
	var built := 0
	for s in data.get("steps", []):
		if int(s.get("cv", 0)) == 1:
			continue
		var poly := _pts(s["p"])
		if poly.size() < 2 or _stair_skipped(poly):
			continue
		if _stair_flight(st, s, poly):
			built += 1
	_uv2 = Vector2.ZERO
	return built


func _stair_skipped(poly: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon((poly[0] + poly[poly.size() - 1]) * 0.5, PackedVector2Array(TRYBUNA_ZONE)):
		return true
	if in_site_flight(poly):
		return true
	for q in [poly[0], poly[poly.size() - 1]]:
		if not _sunk.is_empty() and _sunk_box.grow(1.0).has_point(q) and not is_inf(sunk_floor(q.x, q.y, true)) \
				and not sunk_raised(q.x, q.y, true):
			return true
		for r: Rect2 in STAIR_SKIP:
			if r.has_point(q):
				return true
	return false


## How far over the ground the flight's end `at` stands: a deck's height when the flight starts
## on one (a stair off a viaduct or a bridge: its step count, or OSM's bridge tag, says it climbs
## that far), else 0.
func _stair_end_lift(s: Dictionary, at: Vector2, other: Vector2) -> float:
	var g := terrain_height(at.x, at.y)
	var want := float(s.get("n", 0)) * STAIR_RISER
	var best := 0.0
	for d in _decks_at(at.x, at.y):
		var lift := d - g
		if lift < 1.2 or lift > 16.0:
			continue
		var fits := absf(lift - want) < maxf(2.0, want * 0.45) if want > 0.0 else int(s.get("br", 0)) == 1
		if not fits:
			continue
		# A flight under the deck (both ends under it) stays on the ground.
		var under := false
		for e in _decks_at(other.x, other.y):
			if absf(e - d) < 0.5:
				under = true
		if not under:
			best = maxf(best, lift)
	return best


## One flight as stone steps; false when it drops too little to show (it stays a painted strip). A grand flight (`bare`,
## the Palace's: tools/pkin_ground.py) has striped treads and a solid stone block at each corner.
func _stair_flight(st, s: Dictionary, poly: PackedVector2Array) -> bool:
	var lengths := PackedFloat32Array([0.0])
	for i in poly.size() - 1:
		lengths.append(lengths[i] + poly[i].distance_to(poly[i + 1]))
	var total := lengths[lengths.size() - 1]
	if total < 0.6:
		return false
	var lift0 := _stair_end_lift(s, poly[0], poly[poly.size() - 1])
	var lift1 := _stair_end_lift(s, poly[poly.size() - 1], poly[0])
	var hw := clampf(float(s.get("w", 2.4)), 1.0, 30.0) * 0.5
	var grand := int(s.get("bare", 0)) == 1
	# The profile: the drawn ground under the line (its highest point across the flight, so no
	# tread sinks into a side slope), plus a deck end's lift blended along it.
	var n_samp := maxi(2, ceili(total / STAIR_SAMPLE) + 1)
	var at: Array[Vector2] = []
	var dirs: Array[Vector2] = []
	var prof := PackedFloat32Array()
	var seg := 0
	for k in n_samp:
		var d := total * float(k) / float(n_samp - 1)
		while seg < poly.size() - 2 and d > lengths[seg + 1]:
			seg += 1
		var a := poly[seg]
		var b := poly[seg + 1]
		var sl := maxf(lengths[seg + 1] - lengths[seg], 0.001)
		var p := a.lerp(b, clampf((d - lengths[seg]) / sl, 0.0, 1.0))
		var dir := (b - a).normalized()
		var side := Vector2(-dir.y, dir.x) * hw
		var g := maxf(terrain_height(p.x, p.y), maxf(terrain_height(p.x + side.x, p.y + side.y),
				terrain_height(p.x - side.x, p.y - side.y)))
		if grand:   # the ground between the middle and an edge can stand over all three
			for m in range(ceili(-hw), ceili(hw)):
				var q := p + side * (float(m) / hw)
				g = maxf(g, terrain_height(q.x, q.y))
			g += 0.06   # over the lawn's own layer and the grid's triangles between the samples
		var t := d / total
		at.append(p)
		dirs.append(dir)
		prof.append(g + lift0 * (1.0 - t) + lift1 * t)
	var low_first := prof[0] <= prof[n_samp - 1]
	var drop := absf(prof[n_samp - 1] - prof[0])
	if drop < (STAIR_GRAND_DROP if grand else STAIR_MIN_DROP):
		return false
	# Monotone from the foot up (a hump in the ground is the flight's own climb), then cut into
	# risers of drop / n: each sample's tread is the level at or over its ground.
	var risers := clampi(roundi(drop / STAIR_RISER), 2, maxi(2, floori(total / STAIR_MIN_TREAD)))
	var rise := drop / float(risers)
	var foot := minf(prof[0], prof[n_samp - 1])
	var level := PackedInt32Array()
	level.resize(n_samp)
	var run_max := -INF
	for j in n_samp:
		var k := j if low_first else n_samp - 1 - j
		run_max = maxf(run_max, prof[k])
		level[k] = clampi(ceili((run_max - foot) / rise - 0.001), 0, risers)
	var tone := Color(str(STAIR_TONE.get(str(s.get("sf", "")), STAIR_TONE[""])))
	var riser_col := tone.darkened(0.22)
	# Treads: the sample pieces at one level along one straight piece of the line are one quad at
	# that level (the step's top), with a riser where the level changes.
	var nosing := PackedVector3Array()   # the line over each tread's front edge, for cheeks and rails
	var run0 := 0
	for k in n_samp - 1:
		var lv := maxi(level[k], level[k + 1])
		var y := foot + rise * float(lv)
		nosing.append(Vector3(at[k].x, y, at[k].y))
		var last := k + 1 >= n_samp - 1
		var lv2 := lv if last else maxi(level[k + 1], level[k + 2])
		if not last and lv2 == lv and dirs[k + 1].is_equal_approx(dirs[k]):
			continue
		var a := at[run0]
		var b := at[k + 1]
		var side := Vector2(-dirs[k].y, dirs[k].x) * hw
		var shade := tone if (lv % 2 == 0) else tone.darkened(0.035)
		# A grand flight reads as a plain slab from above: its treads carry the lines of the real
		# steps, which the coarse ones stand for, in two runs with a landing between.
		var cuts := maxi(1, roundi(a.distance_to(b) / 0.42)) if grand else 1
		for c in cuts:
			var a1 := a.lerp(b, float(c) / cuts)
			var b1 := a.lerp(b, float(c + 1) / cuts)
			if grand:
				var along := at[0].distance_to((a1 + b1) * 0.5) / total
				shade = tone if absf(along - 0.5) < 0.09 or roundi(along * total / 0.42) % 2 == 0 else riser_col
			_quad(st, Vector3(a1.x + side.x, y, a1.y + side.y), Vector3(b1.x + side.x, y, b1.y + side.y),
					Vector3(b1.x - side.x, y, b1.y - side.y), Vector3(a1.x - side.x, y, a1.y - side.y), Vector3.UP, shade)
		run0 = k + 1
		if not last and lv2 != lv:
			var y2 := foot + rise * float(lv2)
			var face := Vector3(dirs[k].x, 0.0, dirs[k].y) * (1.0 if lv2 < lv else -1.0)
			_quad(st, Vector3(b.x + side.x, minf(y, y2), b.y + side.y), Vector3(b.x - side.x, minf(y, y2), b.y - side.y),
					Vector3(b.x - side.x, maxf(y, y2), b.y - side.y), Vector3(b.x + side.x, maxf(y, y2), b.y + side.y), face, riser_col)
	nosing.append(Vector3(at[n_samp - 1].x, foot + rise * float(level[n_samp - 1]), at[n_samp - 1].y))
	# The end risers down to the ground at the foot (a deck end's flight stands on its block).
	for e in [0, n_samp - 1]:
		var p: Vector2 = at[e]
		var dir: Vector2 = dirs[mini(e, n_samp - 2)]
		var side := Vector2(-dir.y, dir.x) * hw
		var y := foot + rise * float(level[e])
		var g := terrain_height(p.x, p.y) - 0.3
		if y - g > 0.35:
			var face := Vector3(dir.x, 0.0, dir.y) * (1.0 if e == n_samp - 1 else -1.0)
			_quad(st, Vector3(p.x + side.x, g, p.y + side.y), Vector3(p.x - side.x, g, p.y - side.y),
					Vector3(p.x - side.x, y, p.y - side.y), Vector3(p.x + side.x, y, p.y + side.y), face, riser_col)
	# Cheeks: a wall each side, its top over the nosings (simplified), its foot in the ground.
	var line := _stair_simplify(nosing, 0.1)
	for sgn in [1.0, -1.0]:
		_stair_cheek(st, line, hw * sgn, sgn)
		if grand:
			_stair_block(st, at[0], dirs[0], (hw + 0.45) * sgn, line[0].y)
			_stair_block(st, at[n_samp - 1], dirs[n_samp - 2], (hw + 0.45) * sgn, line[line.size() - 1].y)
	var hr := int(s.get("hr", 0))
	if hr & 1:
		_stair_rail(st, line, hw - 0.12)
	if hr & 2:
		_stair_rail(st, line, -(hw - 0.12))
	if hr & 4 and hw > 1.6:
		_stair_rail(st, line, 0.0)
	if int(s.get("rp", 0)) == 1 and hw > 0.9:
		_stair_channels(st, line, -(hw - 0.5))
	return true


## Keeps the points of a polyline that bend it by more than `tol` (Douglas-Peucker in 3D).
static func _stair_simplify(pts: PackedVector3Array, tol: float) -> PackedVector3Array:
	if pts.size() <= 2:
		return pts
	var keep := PackedByteArray()
	keep.resize(pts.size())
	keep[0] = 1
	keep[pts.size() - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, pts.size() - 1)]
	while not stack.is_empty():
		var r: Vector2i = stack.pop_back()
		var a := pts[r.x]
		var b := pts[r.y]
		var worst := -1
		var far := tol
		for i in range(r.x + 1, r.y):
			var d := Geometry3D.get_closest_point_to_segment(pts[i], a, b).distance_to(pts[i])
			if d > far:
				far = d
				worst = i
		if worst > 0:
			keep[worst] = 1
			stack.append(Vector2i(r.x, worst))
			stack.append(Vector2i(worst, r.y))
	var out := PackedVector3Array()
	for i in pts.size():
		if keep[i]:
			out.append(pts[i])
	return out


## The plan offset `off` to the left of the line's direction at point i.
static func _stair_off(line: PackedVector3Array, i: int, off: float) -> Vector3:
	var a := line[maxi(i - 1, 0)]
	var b := line[mini(i + 1, line.size() - 1)]
	var dir := Vector2(b.x - a.x, b.z - a.z).normalized()
	return Vector3(-dir.y * off, 0.0, dir.x * off)


## The pale stone block that ends each side of a grand flight, `off` metres beside point `p` of its line; the car stops at it.
func _stair_block(st, p: Vector2, dir: Vector2, off: float, top: float) -> void:
	var u := dir * 0.6
	var v := Vector2(-dir.y, dir.x)
	var c := p + v * off
	v *= 0.6
	var foot := terrain_height(c.x, c.y) - 0.4
	var y := maxf(top, foot + 0.4) + 0.6
	var ring: Array[Vector2] = [c - u - v, c + u - v, c + u + v, c - u + v]
	_quad(st, Vector3(ring[0].x, y, ring[0].y), Vector3(ring[1].x, y, ring[1].y),
			Vector3(ring[2].x, y, ring[2].y), Vector3(ring[3].x, y, ring[3].y), Vector3.UP, STAIR_CHEEK.lightened(0.1))
	for i in 4:
		var a := ring[i]
		var b := ring[(i + 1) % 4]
		var out := ((a + b) * 0.5 - c).normalized()
		_quad(st, Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y),
				Vector3(out.x, 0.0, out.y), STAIR_CHEEK)
		_solid(&"struct_wall", [Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(b.x, y, b.y),
				Vector3(a.x, foot, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y)], {"same": true, "h": 0.6})


func _stair_cheek(st, line: PackedVector3Array, off: float, sgn: float) -> void:
	for i in line.size() - 1:
		var o0 := _stair_off(line, i, off)
		var o1 := _stair_off(line, i + 1, off)
		var w0 := _stair_off(line, i, off + STAIR_CHEEK_W * sgn)
		var w1 := _stair_off(line, i + 1, off + STAIR_CHEEK_W * sgn)
		var a := line[i]
		var b := line[i + 1]
		var ta := a.y + STAIR_CHEEK_UP
		var tb := b.y + STAIR_CHEEK_UP
		var ga := terrain_height(a.x + w0.x, a.z + w0.z) - 0.3
		var gb := terrain_height(b.x + w1.x, b.z + w1.z) - 0.3
		var ia := Vector3(a.x + o0.x, ta, a.z + o0.z)
		var ib := Vector3(b.x + o1.x, tb, b.z + o1.z)
		var oa := Vector3(a.x + w0.x, ta, a.z + w0.z)
		var ob := Vector3(b.x + w1.x, tb, b.z + w1.z)
		var out_n := Vector3(w0.x - o0.x, 0.0, w0.z - o0.z).normalized()
		_quad(st, ia, ib, ob, oa, Vector3.UP, STAIR_CHEEK.lightened(0.06))
		_quad(st, Vector3(oa.x, ga, oa.z), Vector3(ob.x, gb, ob.z), ob, oa, out_n, STAIR_CHEEK)
		_quad(st, Vector3(ia.x, minf(a.y, ga), ia.z), Vector3(ib.x, minf(b.y, gb), ib.z), ib, ia, -out_n, STAIR_CHEEK.darkened(0.05))
	# The cheeks' end faces.
	for e in [0, line.size() - 1]:
		var p := line[e]
		var o := _stair_off(line, e, off)
		var w := _stair_off(line, e, off + STAIR_CHEEK_W * sgn)
		var g := terrain_height(p.x + w.x, p.z + w.z) - 0.3
		var t := p.y + STAIR_CHEEK_UP
		var n := Vector3(line[mini(e + 1, line.size() - 1)] - line[maxi(e - 1, 0)]).normalized() * (-1.0 if e == 0 else 1.0)
		n.y = 0.0
		_quad(st, Vector3(p.x + o.x, g, p.z + o.z), Vector3(p.x + w.x, g, p.z + w.z), Vector3(p.x + w.x, t, p.z + w.z),
				Vector3(p.x + o.x, t, p.z + o.z), n.normalized(), STAIR_CHEEK)


## A steel handrail `off` to the left of the flight's line, 0.9 m over the nosings, on posts.
func _stair_rail(st, line: PackedVector3Array, off: float) -> void:
	var run := 0.0
	var next_post := 0.3
	for i in line.size() - 1:
		var a := line[i] + _stair_off(line, i, off)
		var b := line[i + 1] + _stair_off(line, i + 1, off)
		var length := Vector2(b.x - a.x, b.z - a.z).length()
		if length < 0.05:
			continue
		var up := Vector3(0.0, 0.9, 0.0)
		var dir := (b - a).normalized()
		var basis := Basis.looking_at(dir, Vector3.UP)
		_box_oriented(st, (a + b) * 0.5 + up, basis, Vector3(0.05, 0.05, a.distance_to(b)), STAIR_RAIL)
		while next_post <= run + length:
			var p := a.lerp(b, (next_post - run) / length)
			_box_oriented(st, p + Vector3(0.0, 0.45, 0.0), Basis.IDENTITY, Vector3(0.045, 0.9, 0.045), STAIR_RAIL)
			next_post += 1.8
		run += length


## A pram ramp: two shallow steel channels running down the flight over the treads.
func _stair_channels(st, line: PackedVector3Array, off: float) -> void:
	for d in [-0.28, 0.28]:
		for i in line.size() - 1:
			var a := line[i] + _stair_off(line, i, off + d)
			var b := line[i + 1] + _stair_off(line, i + 1, off + d)
			var s0 := _stair_off(line, i, 0.07)
			var s1 := _stair_off(line, i + 1, 0.07)
			var lift := Vector3(0.0, 0.04, 0.0)
			_quad(st, a + s0 + lift, b + s1 + lift, b - s1 + lift, a - s0 + lift, Vector3.UP, Color("#8a8f94"))


## Kerbs: raised granite strips along the carriageway edges, KERB_UP high.
const KERB_UP := 0.14
const KERB_W := 0.3
const KERB_TOP := Color("#b9b6ae")
const KERB_FACE := Color("#8d8a83")
const BED_KERB_TOP := Color("#d0ccc1")


## Traffic islands, raised to kerb height (their kerb comes with the kerbs).
func _build_islands(st) -> void:
	_layer = L_ISLAND
	for a in data.get("islands", []):
		_dk = int(a.get("dk", -1))
		_fill(st, _pts(a["p"]), KERB_UP, Color("#d3cdc1"))
	_dk = -1
	_layer = L_GROUND


## Loop 3b-2: the tram bed (a median with trams) a concrete track slab, darker than the
## pavements (its pale grey read as pavement, and with dark rails on it as a barcode), and the
## tram rails thinner and closer to it in tone.
const TRAM_BED := Color("#8f887d")
const TRAM_RAIL := Color("#6a6761")
const TRAM_RAIL_W := 0.16
const TRAM_SLEEPER_W := 2.4
const TRAM_GRAVEL := Color("#958e83")
const TRAM_XING := Color("#a9a69f")
## Tram tracks laid in grass: a line along the tracks and how far to each side the bed is green, flush
## with the rails. Prosta from Żelazna to Rondo Daszyńskiego (aerial photos, 2026-12-23).
const GREEN_TRACKS := [[[Vector2(-2169.7, 237.3), Vector2(-2254.6, 267.2), Vector2(-2308.7, 285.2), Vector2(-2362.2, 299.3),
		Vector2(-2430.0, 317.6), Vector2(-2520.3, 347.5), Vector2(-2658.7, 394.2)], 9.0]]
const TRACK_GRASS := Color("#7d9150")  # a strip along the rails, drier than the bed's grass


## Most Świętokrzyski's median (F's photo SW-1, 2026-11-07): the strip between its carriageways,
## where the stays come down, is grey concrete, not grass. Found from the deck piece that starts at
## SW_A; its group's grass medians are drawn as that concrete.
const SW_A := Vector2(876.0, -1002.7)
const SW_MEDIAN := Color("#a29e96")


## Whether a point of a tram bed lies on a stretch laid in grass (GREEN_TRACKS).
static func green_track(p: Vector2) -> bool:
	for g: Array in GREEN_TRACKS:
		var line: Array = g[0]
		for i in line.size() - 1:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])) < float(g[1]):
				# Past an end the closest point is the end itself: the green stops square there.
				var along: Vector2 = line[i + 1] - line[i]
				var t: float = (p - line[i]).dot(along) / along.length_squared()
				if (i > 0 or t >= 0.0) and (i < line.size() - 2 or t <= 1.0):
					return true
	return false


## Dual-carriageway medians: raised grass, or the tram bed at road level where trams run.
func _build_medians(st) -> void:
	var sw := -1
	for d: Dictionary in _decks:
		var pts: PackedVector2Array = d["pts"]
		if d["k"] == "road" and pts[0].distance_to(SW_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			sw = int(d["g"])
	for m in data.get("medians", []):
		_dk = int(m.get("dk", -1))
		var grass: bool = m["k"] == "grass"
		# Smooth roads loop 7 (F's ChatGPT target): the bed is gravel, as the ballast round it.
		_layer = L_GREEN if grass else L_GRAVEL
		var col: Color = COL["grass"] if grass else TRAM_BED
		if grass and sw >= 0 and _dk == sw:
			_layer = L_ISLAND
			col = SW_MEDIAN
		var y := KERB_UP if grass else Y_ROAD + 0.005
		var s4: Array = m["s"]
		for i in range(0, s4.size() - 7, 4):
			var a := Vector3(s4[i], y, s4[i + 1])
			var b := Vector3(s4[i + 2], y, s4[i + 3])
			var c := Vector3(s4[i + 6], y, s4[i + 7])
			var d := Vector3(s4[i + 4], y, s4[i + 5])
			# The street's axes in UV2 (the slab joints run across the bed).
			_axis = Vector2(d.x - a.x, d.z - a.z).normalized() if not grass else Vector2.ZERO
			_quad(st, a, b, c, d, Vector3.UP, col)
	_axis = Vector2.ZERO
	_dk = -1
	_layer = L_GROUND


func _build_kerbs(st) -> void:
	_layer = L_ISLAND
	# Baked edges: the outside (pavement, median) is on the line's right.
	for k in data.get("kerbs", []):
		_dk = int(k.get("dk", -1))
		var line := _pts(k["p"])
		for run in _road_kerb_runs(line) if _dk < 0 else [line]:
			_kerb(st, run, 1.0)
	# Islands: kerbed all round, the face looking out at the road.
	for a in data.get("islands", []):
		_dk = int(a.get("dk", -1))
		var poly := _pts(a["p"])
		if poly.size() < 3:
			continue
		var ring := PackedVector2Array(poly)
		ring.append(poly[0])
		# With +z south, a clockwise ring seen from above has its inside on the right.
		var cw := _ring_area(poly) > 0.0
		_kerb(st, ring, 1.0 if cw else -1.0)
	_dk = -1
	_layer = L_GROUND


## Asphalt under the holes in the road: OSM's streets are ribbons of a set width, so between a kerb and the
## ribbon, or between two ribbons that meet at an angle, bare pavement showed as pale strips and wedges in
## the road from behind the car (some 16 km of kerb, 2026-12-31). From each kerb a line runs out over the
## road, up to GAP_REACH m or the next kerb; where it crosses at most GAP_WIDE m of nothing and then asphalt,
## a sheet is laid there, under every other layer, so a lawn, a walk or a tram bed in the gap still shows.
const GAP_REACH := 8.0
const GAP_WIDE := 4.5
const GAP_STEP := 2.0
func _build_road_gaps(st) -> void:
	var lines: Array[PackedVector2Array] = []
	for k in data.get("kerbs", []):
		if int(k.get("dk", -1)) < 0:
			lines.append_array(_road_kerb_runs(_pts(k["p"])))
	for a in data.get("islands", []):
		var poly := _pts(a["p"])
		if int(a.get("dk", -1)) >= 0 or poly.size() < 3:
			continue
		poly.append(poly[0])
		if _ring_area(poly) <= 0.0:
			poly.reverse()
		lines.append(poly)
	# Every kerb now has its pavement on the right, and the road on the left.
	var kerbs := PlanTris.new()
	var near: Array[PackedVector2Array] = []
	for line in lines:
		for i in line.size() - 1:
			var a := line[i]
			var b := line[i + 1]
			if a.distance_to(b) < 0.05 or (_in_sector and not _touches(Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y),
					Vector3(a.x, 0, a.y), 2.0 * GAP_REACH)):
				continue
			var dir := (b - a).normalized()
			var out := Vector2(-dir.y, dir.x) * KERB_W
			kerbs.add(a, b, b + out)
			kerbs.add(a, b + out, a + out)
			near.append(PackedVector2Array([a, b]))
	_layer = L_ROAD
	for edge in near:
		var length := edge[0].distance_to(edge[1])
		var dir := (edge[1] - edge[0]) / length
		var road := Vector2(dir.y, -dir.x)
		var n := maxi(1, ceili(length / GAP_STEP))
		var last := Vector2.ZERO
		for k in n + 1:
			# A hand's breadth off the ends, where the next kerb stands.
			var at := edge[0] + dir * clampf(length * k / n, minf(0.1, length * 0.5), maxf(length - 0.1, length * 0.5))
			var gap := _road_gap(_asphalt.along(at, road, GAP_REACH, 0.05), kerbs.along(at, road, GAP_REACH, 0.05))
			if k > 0 and (gap.y > gap.x or last.y > last.x):
				var g0 := last if last.y > last.x else gap
				var g1 := gap if gap.y > gap.x else last
				var p := edge[0] + dir * (length * (k - 1) / n)
				var q := edge[0] + dir * (length * k / n)
				var v: Array[Vector2] = [p + road * g0.x, q + road * g1.x, q + road * g1.y, p + road * g0.y]
				_quad(st, Vector3(v[0].x, GAP_Y, v[0].y), Vector3(v[1].x, GAP_Y, v[1].y), Vector3(v[2].x, GAP_Y, v[2].y),
						Vector3(v[3].x, GAP_Y, v[3].y), Vector3.UP, COL["road"])
			last = gap
	_layer = L_GROUND


## From where to where (metres along the line, lapped a little under the asphalt) the ground lies bare:
## (0, 0) when it doesn't, or when no asphalt follows. `road` and `kerbs` are triangles in the line's frame.
const GAP_Y := 0.012
const GAP_LAP := 0.3
static func _road_gap(road: PackedVector2Array, kerbs: PackedVector2Array) -> Vector2:
	var stop := GAP_REACH
	for s in _cuts_on_line(kerbs):
		if s.y > 0.15:
			stop = minf(stop, maxf(s.x, 0.0))
	var spans := _cuts_on_line(road)
	spans.sort()
	var from := -1.0
	var to := 0.0
	var reached := 0.0
	for s in spans:
		if s.x >= stop:
			break
		if s.x - reached > 0.08:
			if s.x - reached > GAP_WIDE:
				break
			if from < 0.0:
				from = reached
			to = s.x
		reached = maxf(reached, s.y)
	return Vector2(maxf(from - GAP_LAP, 0.0), to + GAP_LAP) if from >= 0.0 else Vector2.ZERO


## Where each of the triangles crosses the line y = 0: (from, to) along it.
static func _cuts_on_line(tris: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for t in range(0, tris.size(), 3):
		var lo := INF
		var hi := -INF
		for e in 3:
			var a := tris[t + e]
			var b := tris[t + (e + 1) % 3]
			if (a.y > 0.0) == (b.y > 0.0):
				continue
			var x := a.x + (b.x - a.x) * a.y / (a.y - b.y)
			lo = minf(lo, x)
			hi = maxf(hi, x)
		if hi > lo:
			out.append(Vector2(lo, hi))
	return out


static func _ring_area(poly: PackedVector2Array) -> float:
	var a := 0.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		a += p.x * q.y - q.x * p.y
	return a * 0.5


## A kerb along a polyline: the raised side `side` (1 = right, -1 = left) gets a granite
## top KERB_W wide; the face drops to the road along the line.
func _kerb(st, poly: PackedVector2Array, side: float) -> void:
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var d := b - a
		var length := d.length()
		if length < 0.02:
			continue
		var dir := d / length
		var out := Vector2(-dir.y, dir.x) * side
		# Overlap the next piece a little, so corners don't open up.
		var a2 := a - dir * 0.05
		var b2 := b + dir * 0.05
		var pieces := maxi(1, ceili(length / 10.0))
		for k in pieces:
			var p := a2.lerp(b2, float(k) / pieces)
			var q := a2.lerp(b2, float(k + 1) / pieces)
			var po := p + out * KERB_W
			var qo := q + out * KERB_W
			_quad(st, Vector3(p.x, KERB_UP, p.y), Vector3(q.x, KERB_UP, q.y), Vector3(qo.x, KERB_UP, qo.y),
					Vector3(po.x, KERB_UP, po.y), Vector3.UP, KERB_TOP)
		_draped_wall(st, a2, b2, Y_ROAD - 0.02, KERB_UP, -out, KERB_FACE)


func _line_sags(a: Vector2, b: Vector2, n: int) -> bool:
	var length := a.distance_to(b) / n
	for k in n:
		var p := a.lerp(b, float(k) / n)
		var q := a.lerp(b, float(k + 1) / n)
		if _edge_sag(Vector3(p.x, 0.0, p.y), Vector3(q.x, 0.0, q.y), length) > DRAPE_SAG:
			return true
	return false


## A vertical face laid along the surface from a to b, between heights y0 and y1 above
## it, looking towards `facing` (so it shows from that side only).
func _draped_wall(st, a: Vector2, b: Vector2, y0: float, y1: float, facing: Vector2, col: Color, span := 10.0) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / span))
	# Bent as often as the layers beside it (`_edge_sag`), or a kerb's face leaves its own top.
	while _dk < 0 and _tn < 0 and n < 16 and _line_sags(a, b, n):
		n *= 2
	var normal := Vector3(facing.x, 0.0, facing.y).normalized()
	for k in n:
		var p := a.lerp(b, float(k) / n)
		var q := a.lerp(b, float(k + 1) / n)
		if _in_sector and not _touches(Vector3(p.x, 0.0, p.y), Vector3(q.x, 0.0, q.y), Vector3(p.x, 0.0, p.y)):
			continue  # loop 3c
		var hp := _surface_height(p.x, p.y)
		var hq := _surface_height(q.x, q.y)
		var v := [Vector3(p.x, hp + y0, p.y), Vector3(q.x, hq + y0, q.y), Vector3(q.x, hq + y1, q.y), Vector3(p.x, hp + y1, p.y)]
		for tri in [[0, 1, 2], [0, 2, 3]]:
			var t0: Vector3 = v[tri[0]]
			var t1: Vector3 = v[tri[1]]
			var t2: Vector3 = v[tri[2]]
			var order := [t0, t1, t2]
			if ((t1 - t0).cross(t2 - t0).dot(normal) > 0.0) == CLOCKWISE_FRONT:
				order = [t0, t2, t1]
			for w in order:
				st.set_color(col)
				st.set_normal(normal)
				st.set_uv(Vector2(_drape_bias, _layer))
				st.set_uv2(Vector2.ZERO)
				st.add_vertex(w)


## Railway track bed (L1 of docs/design/railway.md): a pale ballast shoulder 4.6 m wide, and on
## it the dark bed 2.7 m wide that the shader (ground.gdshader, layer 9) cuts into concrete
## sleepers every 0.65 m. Same mesh and material as before: no new draw call.
func _build_rail_beds(st) -> void:
	var bias := _drape_bias
	_exact_strip = true
	_rail_drape = true
	var starts := _rail_starts()
	for r in Trains.trim_rails(data.get("rails", [])):
		_dk = int(r.get("dk", -1))
		var poly := _pts(r["p"])
		_layer = L_GRAVEL
		_drape_bias = bias - 0.02
		_strip(st, poly, 4.6, Y_PATH, Color("#8d8579"))
		_layer = L_BALLAST
		_drape_bias = bias
		_along_start = float(starts.get(_rail_id(r["p"]), 0.0))
		_strip(st, poly, 2.7, Y_PATH, Color("#615b54"))
	_along_start = 0.0
	_drape_bias = bias
	_exact_strip = false
	_rail_drape = false
	_dk = -1
	_layer = L_GROUND


## Each rail polyline's run start (`rail_phases`) by `_rail_id`, from the whole network (the
## index's rails, which a sector's file only holds a share of), so both city paths and every sector
## agree whatever the build order. ~3 ms for 261 polylines, once per map.
var _rail_start_cache := {}


func _rail_starts() -> Dictionary:
	if _rail_start_cache.is_empty():
		var src: Dictionary = index_data if index_data.has("rails") else data
		var rails: Array = Trains.trim_rails(src.get("rails", []))
		var ph := rail_phases(rails)
		for i in rails.size():
			_rail_start_cache[_rail_id(rails[i]["p"])] = ph[i]
	return _rail_start_cache


static func _rail_id(p: Array) -> String:
	return "%.1f,%.1f|%.1f,%.1f|%d" % [p[0], p[1], p[p.size() - 2], p[p.size() - 1], p.size()]


## Where each rail polyline's run starts (`_along_start`), so a track's sleepers run on unbroken
## from one polyline into the next that joins it end to end: a start or end on an end already
## placed takes its run there, the rest start at 0. Where three meet (a switch) the two first
## placed line up.
static func rail_phases(rails: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(rails.size())
	var lens := PackedFloat32Array()
	var ends: Array = []
	for r in rails:
		var p: Array = r["p"]
		var l := 0.0
		for i in range(0, p.size() - 3, 2):
			l += Vector2(float(p[i + 2]) - float(p[i]), float(p[i + 3]) - float(p[i + 1])).length()
		lens.append(l)
		ends.append([_rail_key(p[0], p[1]), _rail_key(p[p.size() - 2], p[p.size() - 1])])
	var placed := {}  # end key -> run there
	var done := PackedByteArray()
	done.resize(rails.size())
	var left := rails.size()
	while left > 0:
		var grew := false
		for i in rails.size():
			if done[i]:
				continue
			var s0: Variant = placed.get(ends[i][0])
			var s1: Variant = placed.get(ends[i][1])
			if s0 == null and s1 == null:
				continue
			out[i] = float(s0) if s0 != null else float(s1) - lens[i]
			placed[ends[i][0]] = out[i]
			placed[ends[i][1]] = out[i] + lens[i]
			done[i] = 1
			left -= 1
			grew = true
		if not grew:
			for i in rails.size():
				if not done[i]:
					out[i] = 0.0
					placed[ends[i][0]] = 0.0
					placed[ends[i][1]] = lens[i]
					done[i] = 1
					left -= 1
					break
	# Only the phase counts: kept under one sleeper step, so street.x stays as small as a polyline's
	# own length (it was a world coordinate before), full precision on a phone.
	for i in out.size():
		out[i] = fposmod(out[i], SLEEPER_STEP)
	return out


## ground.gdshader's sleeper step along street.x (`rail_phases`).
const SLEEPER_STEP := 0.65


static func _rail_key(x: Variant, z: Variant) -> Vector2i:
	return Vector2i(roundi(float(x) * 5.0), roundi(float(z) * 5.0))


func _build_rails(st) -> void:
	_layer = L_RAIL
	_exact_strip = true
	_rail_drape = true
	for r in Trains.trim_rails(data.get("rails", [])):
		_dk = int(r.get("dk", -1))
		var poly := _pts(r["p"])
		for side in [-0.72, 0.72]:
			var rail := PackedVector2Array()
			for i in poly.size():
				var d: Vector2 = (poly[mini(i + 1, poly.size() - 1)] - poly[maxi(i - 1, 0)]).normalized()
				rail.append(poly[i] + Vector2(-d.y, d.x) * side)
			_strip(st, rail, 0.2, Y_MARK + 0.005, Color("#3b3836"))
			# The rail head: a thin worn-steel line along the top, so the pair reads as rails.
			_strip(st, rail, 0.07, Y_MARK + 0.008, Color("#a29d94"))
	_exact_strip = false
	_rail_drape = false
	_dk = -1
	_layer = L_GROUND


## The Palace of Culture's grounds (F, 2026-11-07, "the barriers and the lawns round the Palace"):
## game/data/pkin_grounds.json (tools/bake_pkin_grounds.py from the raw OSM). OSM maps the
## granite planters and the raised lawns' retaining walls round the Palace as `wall` (59 of them
## barrier=retaining_wall, a few tagged 0.5 or 1 m); drawn 1.9 m high they stood round every bed
## and lawn like grey crowd barriers. Mapillary 1174856613029600 (2021-03, the south court) and
## 2909087812705418 (2020-12, Emilii Plater) show them knee high: inside the zone a wall is
## the palette's pkin_wall type, or a 1 m granite balustrade where it rims a flight of steps
## (city_barriers.gd build_barriers). The file also gives the
## lots (asphalt, or grey pavers at the kerbside lots), their bays and the shrub beds, which the
## main bake folds into nothing and into lawn.
const PKIN_FILE := "res://data/pkin_grounds.json"
const PKIN_ASPHALT := Color("#55585d")
const PKIN_PAVERS := Color("#9a968f")
const PKIN_BAY := Color("#eceae3")
const PKIN_SCRUB := Color("#4d7334")
## Teatr Studio's forecourt (F's photos 2026-11-07): light granite slabs, Plac Defilad's dark
## bands every 6 m (0.45 m wide).
const PKIN_GRANITE := Color("#c9c6bf")
const PKIN_GRANITE_BAND := Color("#86837d")
const PKIN_BUSH := [Color("#3f6a2c"), Color("#4b7a33"), Color("#365e27"), Color("#56853a")]
static var _pkin: Dictionary = {}
var _pkin_forecourt := PackedVector2Array()


static func pkin_grounds() -> Dictionary:
	if _pkin.is_empty():
		_pkin = {"zone": [], "parking": [], "bays": [], "scrub": []}
		if FileAccess.file_exists(PKIN_FILE):
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PKIN_FILE))
			if j is Dictionary:
				_pkin = j
	return _pkin


## The tribune on Plac Centralny (F's photos, 2026-11-08): landmarks.gd's `trybuna` builds the
## granite block, its steps, stairs and planters, so OSM's wall lines and flights inside it (the
## planters' rims, the stairs on top) are left out here: drawn on the ground they read as low grey
## walls and a ramp. World corners of its zone (Plac Centralny's frame u -15.2..11.2, v -5.2..10.6).
const TRYBUNA_ZONE: Array[Vector2] = [Vector2(-1080.7, 211.6), Vector2(-1089.9, 186.8),
		Vector2(-1075.1, 181.3), Vector2(-1065.9, 206.1)]


## Whether a line's (or a flight's) centre lies inside the tribune.
func _in_trybuna(flat: Array) -> bool:
	var n := flat.size() / 2
	if n < 1:
		return false
	var c := Vector2.ZERO
	for i in n:
		c += Vector2(flat[i * 2], flat[i * 2 + 1])
	return Geometry2D.is_point_in_polygon(c / n, PackedVector2Array(TRYBUNA_ZONE))


## Whether a barrier line's centre lies on Teatr Studio's open forecourt (pkin_grounds.json
## `forecourt`): OSM still maps the TR Warszawa site's old fence along the Palace there; the
## 2025 photos show the square open, with Bar Studio's tables on it.
func _in_pkin_forecourt(flat: Array) -> bool:
	if _pkin_forecourt.is_empty():
		_pkin_forecourt = _pts(pkin_grounds().get("forecourt", {}).get("p", []))
		if _pkin_forecourt.is_empty():
			return false
	var n := flat.size() / 2
	if n < 1:
		return false
	var c := Vector2.ZERO
	for i in n:
		c += Vector2(flat[i * 2], flat[i * 2 + 1])
	return Geometry2D.is_point_in_polygon(c / n, _pkin_forecourt)


## Whether a feature centred at c is this build's: every one on the whole map, a sector's own.
func _owns(c: Vector2) -> bool:
	return not _in_sector or _sector_rect.has_point(c)


## Files a mast, pole or signal post the car can hit, once: a builder behind `_draws` also runs in the
## neighbouring sectors, so only the sector its foot stands in keeps the post (check_road_posts.gd).
func _file_mast(foot: Vector3, radius: float) -> void:
	if _owns(Vector2(foot.x, foot.z)):
		_posts.add(foot, radius, RoadPosts.SOLID_HIGH, RoadPosts.HOLD_MAST)


## Whether this build draws the thing round `c`: a sector draws every thing up to `reach` m past its
## edge as well, and its surface and colliders then keep the triangles whose middle lies in it
## (chunked_surface.gd `only`, `_file_solids`), so each triangle is kept by exactly one sector.
## Never ask `_owns` for triangles: the sector with the middle dropped what hung over its edge and the
## neighbour never drew it, which took tram poles, portal legs and half walls out of the sectored city
## (2027-01-01, check_sector_seams.gd). `_owns` is for instances, which nothing cuts.
const SEAM_DRAW := 24.0
func _draws(c: Vector2, reach := SEAM_DRAW) -> bool:
	return not _in_sector or _sector_rect.grow(reach).has_point(c)


static func _centre_of(poly: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for q in poly:
		c += q
	return c / maxf(poly.size(), 1)


## The lots (on the ground's grid, so the sector clip is the fill's own) and the shrub beds' soil.
func _build_pkin_ground(st) -> void:
	var g := pkin_grounds()
	_layer = L_ROAD
	for lot: Dictionary in g.get("parking", []):
		var asphalt := str(lot.get("s", "")) == "asphalt"
		_layer = L_ROAD if asphalt else L_PLAZA
		_fill_on_grid(st, _pts(lot["p"]), Y_AREA + 0.008, PKIN_ASPHALT if asphalt else PKIN_PAVERS)
	var court := _pts(g.get("forecourt", {}).get("p", []))
	if court.size() >= 3:
		_layer = L_PLAZA
		_fill_on_grid(st, court, Y_AREA + 0.007, PKIN_GRANITE)
	_layer = L_GREEN
	for bed: Array in g.get("scrub", []):
		_fill_on_grid(st, _pts(bed), Y_AREA + 0.009, PKIN_SCRUB)
	_layer = L_GROUND


## The bays' white lines (0.15 m) round each mapped parking space.
func _build_pkin_bays(st) -> void:
	_layer = L_MARK
	for bay: Array in pkin_grounds().get("bays", []):
		var poly := _pts(bay)
		if poly.size() < 3 or not _draws(_centre_of(poly)):
			continue
		poly.append(poly[0])
		_strip(st, poly, 0.15, Y_MARK, PKIN_BAY, false)
	for b: Array in pkin_grounds().get("forecourt", {}).get("bands", []):
		var a := Vector2(b[0], b[1])
		var c := Vector2(b[2], b[3])
		if _draws((a + c) * 0.5):
			_strip(st, PackedVector2Array([a, c]), 0.45, Y_MARK - 0.01, PKIN_GRANITE_BAND, false)
	_layer = L_GROUND


## The shrub beds' bushes: low domes about 1.1 m high on a 1.6 m grid with a hashed jitter, so
## the beds read as clipped yew and box, not lawn. No collider (the beds lie inside the planters).
func _build_pkin_bushes(st) -> void:
	for bed: Array in pkin_grounds().get("scrub", []):
		var poly := _pts(bed)
		if poly.size() < 3:
			continue
		var box := _box_of_pts(poly)
		if not _draws(box.get_center(), box.size.length()):
			continue
		var x := box.position.x + 0.8
		while x < box.end.x:
			var z := box.position.y + 0.8
			while z < box.end.y:
				var h := absi(hash(Vector2i(roundi(x * 10.0), roundi(z * 10.0))))
				var p := Vector2(x + float(h % 7 - 3) * 0.12, z + float((h / 7) % 7 - 3) * 0.12)
				if Geometry2D.is_point_in_polygon(p, poly):
					var r := 0.75 + float((h / 49) % 5) * 0.08
					_bush(st, p, r, 0.8 + float((h / 245) % 5) * 0.1, PKIN_BUSH[(h / 1225) % PKIN_BUSH.size()])
				z += 1.6
			x += 1.6


## One bush: an eight-sided dome (a ring at the foot, a wider one at 55 %, a top point).
func _bush(st, c: Vector2, r: float, h: float, col: Color) -> void:
	var g := terrain_height(c.x, c.y) + Y_AREA
	var top := Vector3(c.x, g + h, c.y)
	var low: Array[Vector3] = []
	var mid: Array[Vector3] = []
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var d := Vector2(cos(a), sin(a))
		low.append(Vector3(c.x + d.x * r * 0.8, g, c.y + d.y * r * 0.8))
		mid.append(Vector3(c.x + d.x * r, g + h * 0.55, c.y + d.y * r))
	for i in 8:
		var j := (i + 1) % 8
		var out := Vector3((mid[i].x + mid[j].x) * 0.5 - c.x, 0.0, (mid[i].z + mid[j].z) * 0.5 - c.y).normalized()
		_quad(st, low[i], low[j], mid[j], mid[i], out, col.darkened(0.12))
		_tri(st, mid[i], mid[j], top, (out + Vector3.UP).normalized(), col)


static func _box_of_pts(pts: PackedVector2Array) -> Rect2:
	var r := Rect2(pts[0], Vector2.ZERO) if not pts.is_empty() else Rect2()
	for q in pts:
		r = r.expand(q)
	return r


## Under every deck piece: its slab (concrete top, underside) and a parapet girder on the
## sides that face out of the structure; sides that face another piece of the same bridge
## reach over to meet it. Loop 3b (R5): the piers are the bake's (`decks.piers`,
## tools/bake_structures.py: slid along the deck clear of the roads, tracks and kerbs under
## it, portal legs where nothing else fits), drawn into the same tile meshes and solid.
## Loop 3b-2: two pieces of one bridge (its road, tram bed and footways) further apart than the
## bake's 1.2 m look each got an outer parapet and the river showed through the gap between them
## (Most Poniatowskiego). Up to DECK_JOIN apart, the slabs now meet half way across the gap, the
## parapets there go and a low kerb marks each piece's edge (the car still can't cross it: the
## parapet's collider stays where there is a drop under it).
const DECK_JOIN := 6.0
## A deck with its own steel railing (`rail`, tools/port_bridge.py: Port Czerniakowski's
## footbridge, green bars in the Mapillary photos): the railing's height and the bars' spacing.
const DECK_RAIL_H := 1.1
const DECK_RAIL_BARS := 0.2


## Per point of deck piece `di`, how far across the gap on each side another piece of its bridge
## starts (x: left, y: right; -1 none within DECK_JOIN), for the sides the bake made outer.
func _deck_gaps(di: int) -> PackedVector2Array:
	var d: Dictionary = _decks[di]
	var pts: PackedVector2Array = d["pts"]
	var outer: PackedByteArray = d["o"]
	var g := int(d["g"])
	var out := PackedVector2Array()
	out.resize(pts.size())
	if _deck_cells.is_empty():
		_index_decks()
	for i in pts.size():
		var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var right := Vector2(-dir.y, dir.x)
		var gap := Vector2(-1.0, -1.0)
		var bits := int(outer[i]) if i < outer.size() else 3
		for side in [0, 1]:
			if not (bits & (1 << side)):
				continue
			var sgn := -1.0 if side == 0 else 1.0
			var edge := float(d["l"]) if side == 0 else float(d["r"])
			var t := 0.5
			while t <= DECK_JOIN:
				if _other_piece_at(di, g, pts[i] + right * sgn * (edge + t)):
					if side == 0:
						gap.x = t
					else:
						gap.y = t
					break
				t += 0.5
		out[i] = gap
	return out


## Whether a piece of deck group g other than `skip` holds the point in its corridor.
func _other_piece_at(skip: int, g: int, p: Vector2) -> bool:
	for code: int in _deck_cells.get(Vector3i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL), g), PackedInt32Array()):
		var i := code >> 12
		if i == skip:
			continue
		var d: Dictionary = _decks[i]
		if d.get("at_grade", false):
			continue
		var pts: PackedVector2Array = d["pts"]
		var k := code & 4095
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := ab.length_squared()
		if l2 < 0.000001:
			continue
		var u := (p - a).dot(ab) / l2
		if (u < 0.0 and k > 0) or (u > 1.0 and k < pts.size() - 2) or u < -0.02 or u > 1.02:
			continue
		var lat := ab.cross(p - a) / sqrt(l2)
		if lat >= -float(d["l"]) and lat <= float(d["r"]):
			return true
	return false


func _build_bridge_structures(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	var concrete := Color("#b8b2a7")
	var joined := 0.0
	for di in _decks.size():
		var d: Dictionary = _decks[di]
		if d.get("at_grade", false):
			continue
		if _in_sector and not (d["box"] as Rect2).grow(8.0).intersects(_sector_rect):
			continue  # loop 3c: none of this piece reaches the sector being built
		if int(d["kl"]) > 0:
			continue  # Kładka Abakanowicz (tools/kladka.py): the landmark `kladka` draws its deck, railings and girder
		var pts: PackedVector2Array = d["pts"]
		if _on_markiewicz(pts):
			continue  # Wiadukt Markiewicza: the landmark `wiadukt_markiewicza` draws its deck, faces and balustrades
		var hs: PackedFloat32Array = d["h"]
		var outer: PackedByteArray = d["o"]
		var piers: bool = d["k"] in ["road", "rail"]
		var rail: String = d.get("rail", "")
		var l := float(d["l"]) + 0.2
		var r := float(d["r"]) + 0.2
		var gaps := _deck_gaps(di)
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var dir := (b - a) / length
			var right := Vector2(-dir.y, dir.x)
			var ya := hs[i] - 0.08
			var yb := hs[i + 1] - 0.08
			if d["k"] == "path":
				var mid := (a + b) * 0.5
				var slab := platform_top(mid.x, mid.y, true, int(d["g"]))
				if not is_nan(slab) and absf(slab - (ya + yb) * 0.5) < 1.5:
					continue  # the platform is the slab and fascia along this footway
			var bits := outer[i] & outer[i + 1] if outer.size() > i + 1 else 3
			# A side whose gap to its bridge's next piece is bridged at both ends: no parapet,
			# the slab out to half way across, a kerb at the piece's own edge.
			var join := 0
			var lo := l if bits & 1 else l + 1.6
			var ro := r if bits & 2 else r + 1.6
			if bits & 1 and gaps[i].x > 0.0 and gaps[i + 1].x > 0.0:
				join |= 1
				lo = float(d["l"]) + maxf(gaps[i].x, gaps[i + 1].x) * 0.5 + 0.1
			if bits & 2 and gaps[i].y > 0.0 and gaps[i + 1].y > 0.0:
				join |= 2
				ro = float(d["r"]) + maxf(gaps[i].y, gaps[i + 1].y) * 0.5 + 0.1
			if join:
				joined += length * ((join & 1) + (join >> 1))
			bits &= ~join
			var al := a - right * lo
			var bl := b - right * lo
			var ar := a + right * ro
			var br := b + right * ro
			# Slab top (shows between the pieces) and underside.
			# A street's slab over a short rail tunnel (`st`, tools/rail_covers.py: Plac Zawiszy): its
			# top between the ways is the street's paving, not a bridge's bare concrete.
			var top_col: Color = COL["plaza"] if d.get("st", false) else concrete.darkened(0.15)
			_quad(st, Vector3(al.x, ya, al.y), Vector3(bl.x, yb, bl.y), Vector3(br.x, yb, br.y), Vector3(ar.x, ya, ar.y), Vector3.UP, top_col)
			_quad(st, Vector3(al.x, ya - 1.3, al.y), Vector3(bl.x, yb - 1.3, bl.y), Vector3(br.x, yb - 1.3, br.y), Vector3(ar.x, ya - 1.3, ar.y), Vector3.DOWN, concrete.darkened(0.3))
			for side in [-1.0, 1.0]:
				var is_outer := bool(bits & (1 if side < 0.0 else 2))
				var p0 := al if side < 0.0 else ar
				var p1 := bl if side < 0.0 else br
				var n := Vector3(right.x * side, 0.0, right.y * side)
				var top := 0.55 if is_outer else 0.0
				if is_outer and rail != "":
					top = 0.12
				_quad(st, Vector3(p0.x, ya - 1.3, p0.y), Vector3(p1.x, yb - 1.3, p1.y),
						Vector3(p1.x, yb + top, p1.y), Vector3(p0.x, ya + top, p0.y), n, concrete)
				if is_outer and rail != "":
					# A steel railing instead of the parapet (tools/port_bridge.py): a low kerb
					# on the slab's edge, then posts, rails and bars in the deck's paint.
					var r0: Vector2 = p0 - right * side * 0.12
					var r1: Vector2 = p1 - right * side * 0.12
					_quad(st, Vector3(p0.x, ya + top, p0.y), Vector3(p1.x, yb + top, p1.y), Vector3(r1.x, yb + top, r1.y),
							Vector3(r0.x, ya + top, r0.y), Vector3.UP, concrete.lightened(0.1))
					barriers.railing_along(st, PackedVector2Array([r0, r1]), DECK_RAIL_H, 0.0, concrete, Color(rail), false, &"guard_deck",
							DECK_RAIL_BARS, ya + 0.08, yb + 0.08)
				if is_outer and rail != "":
					var drop_r := maxf(ya - terrain_height(p0.x, p0.y), yb - terrain_height(p1.x, p1.y))
					if drop_r > 1.0:
						_solid(&"guard_deck", [Vector3(p0.x, ya - 0.2, p0.y), Vector3(p1.x, yb - 0.2, p1.y), Vector3(p1.x, yb + 1.6, p1.y),
								Vector3(p0.x, ya - 0.2, p0.y), Vector3(p1.x, yb + 1.6, p1.y), Vector3(p0.x, ya + 1.6, p0.y)])
				elif is_outer:
					# The parapet's top and inner face.
					var q0: Vector2 = p0 - right * side * 0.3
					var q1: Vector2 = p1 - right * side * 0.3
					_quad(st, Vector3(p0.x, ya + top, p0.y), Vector3(p1.x, yb + top, p1.y), Vector3(q1.x, yb + top, q1.y),
							Vector3(q0.x, ya + top, q0.y), Vector3.UP, concrete.lightened(0.1))
					_quad(st, Vector3(q0.x, ya, q0.y), Vector3(q1.x, yb, q1.y), Vector3(q1.x, yb + top, q1.y),
							Vector3(q0.x, ya + top, q0.y), -n, concrete.darkened(0.05))
					# Solid where there is a drop beside it (loop 3b: where the deck runs within a
					# metre of the ground beside it, as at its ends, the parapet is a kerb to the car).
					var drop := maxf(ya - terrain_height(p0.x, p0.y), yb - terrain_height(p1.x, p1.y))
					if (piers or d["k"] == "path") and drop > 1.0:
						_solid(&"guard_deck", [Vector3(p0.x, ya - 0.2, p0.y), Vector3(p1.x, yb - 0.2, p1.y), Vector3(p1.x, yb + 1.6, p1.y),
								Vector3(p0.x, ya - 0.2, p0.y), Vector3(p1.x, yb + 1.6, p1.y), Vector3(p0.x, ya + 1.6, p0.y)])
			for side in [-1.0, 1.0]:
				if not (join & (1 if side < 0.0 else 2)):
					continue
				# The joined side: a low kerb on the piece's own edge, and the parapet's collider
				# kept where the deck stands over a drop (the gap between is no road).
				var e := (float(d["l"]) if side < 0.0 else float(d["r"])) + 0.05
				var k0: Vector2 = a + right * side * e
				var k1: Vector2 = b + right * side * e
				var k2: Vector2 = a + right * side * (e + 0.3)
				var k3: Vector2 = b + right * side * (e + 0.3)
				var kn := Vector3(right.x * side, 0.0, right.y * side)
				_quad(st, Vector3(k0.x, ya + 0.08, k0.y), Vector3(k1.x, yb + 0.08, k1.y), Vector3(k3.x, yb + 0.22, k3.y),
						Vector3(k2.x, ya + 0.22, k2.y), Vector3.UP, concrete.lightened(0.05))
				_quad(st, Vector3(k0.x, ya, k0.y), Vector3(k1.x, yb, k1.y), Vector3(k1.x, yb + 0.22, k1.y),
						Vector3(k0.x, ya + 0.22, k0.y), -kn, concrete.darkened(0.08))
				var drop2 := maxf(ya - terrain_height(k0.x, k0.y), yb - terrain_height(k1.x, k1.y))
				if (piers or d["k"] == "path" or d["k"] == "tram") and drop2 > 1.0:
					_solid(&"guard_deck", [Vector3(k0.x, ya - 0.2, k0.y), Vector3(k1.x, yb - 0.2, k1.y), Vector3(k1.x, yb + 1.6, k1.y),
							Vector3(k0.x, ya - 0.2, k0.y), Vector3(k1.x, yb + 1.6, k1.y), Vector3(k0.x, ya + 1.6, k0.y)], R2_DECK_GAP)
	var ms := _srednicowy_frame()
	var pn := _poniatowski_frame()
	var pv := _powisle_frame()
	var lz := _lazienkowski_cycle()
	var sd := _slasko_frame()
	var lf := _lazienkowski_frame()
	for p: Dictionary in data.get("decks", {}).get("piers", []):
		if not lz.is_empty() and _lazienkowski_road_skips(lf, Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # Most Łazienkowski's column pairs stand here (`_build_lazienkowski_piers`)
		if _slasko_skips(sd, Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # Most Śląsko-Dąbrowski's stone piers and plate girders stand here (`_build_slasko`)
		if not lz.is_empty() and _lazienkowski_skips(lz, p):
			continue  # Most Łazienkowski's cycle bridges hang on brackets (`_build_lazienkowski`)
		if _srednicowy_skips(ms, Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # Most Średnicowy's stone piers stand here (`_build_srednicowy`)
		if _poniatowski_skips(pn, Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # Most Poniatowskiego's stone piers and arches stand here (`_build_poniatowski`)
		if _powisle_skips(pv, Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # the Powiśle viaduct's arcade stands here (`_build_powisle`)
		if _kruczk_rail_skips(Vector2(float(p["c"][0]), float(p["c"][1]))):
			continue  # the cross-city line's two masonry arches over Kruczkowskiego (`_build_kruczk_rail`)
		_pier(st, p, concrete.darkened(0.1))
	_build_lazienkowski_piers(st, lz)
	_uv2 = Vector2.ZERO
	if not _in_sector:
		print("decks: %.0f m of deck edges joined across a gap to the bridge's next piece (loop 3b-2)" % joined)


## Loop 3b (R5): one of the bake's pier boxes (a pier, a portal leg or its cap beam): drawn
## and, for the ones that reach the ground, solid from the ground up (one concave shape,
## like the walls).
func _pier(st, p: Dictionary, col: Color) -> void:
	if int(p.get("kl", 0)) > 0:
		return  # one of Kładka Abakanowicz's seven supports: the landmark `kladka` draws it and its collider
	var c := Vector2(float(p["c"][0]), float(p["c"][1]))
	var dir := Vector2(float(p["d"][0]), float(p["d"][1]))
	var y0 := float(p["y"][0])
	var y1 := float(p["y"][1])
	var across := float(p["s"][0])
	var along := float(p["s"][1])
	_box_oriented(st, Vector3(c.x, (y0 + y1) * 0.5, c.y), Basis(Vector3.UP, atan2(-dir.x, -dir.y)),
			Vector3(across, y1 - y0, along), col if p["k"] != "cap" else col.lightened(0.06))
	if p["k"] == "cap":
		return
	var right := Vector2(-dir.y, dir.x)
	var corners: Array[Vector2] = []
	for uv in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		corners.append(c + dir * uv.x * along * 0.5 + right * uv.y * across * 0.5)
	for k in 4:
		var a := corners[k]
		var b := corners[(k + 1) % 4]
		_solid(&"pier", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)])


## Loop 10a: the water's edge, a low granite edge the car can see and can't cross (until
## loop 10a it was an invisible wall along the bake's runs only).
## Where: the bake's `shore` runs (the river's and ponds' edges); the stretches the bake left
## open within 6 m of a bridge deck, wherever the deck over them is at least SHORE_CLEAR up (a
## car on the boulevard under a bridge drove straight into the river there: 9 places, ~210 m),
## plus two short gaps (a road ending at a canal, a seam between two runs); and round every
## fountain (they had no edge at all: 35 places a car drove into). The map's rim stays open:
## the edge walls close it.
## How: the stone is drawn like the kerbs, into the ground's mesh (its material and tiles: no
## draw call, no shadow; under a metre tall), SHORE_UP over the ground on the water's side of
## the line, so the car's bumper meets its face, laid on the ground like the kerbs. The
## collider stands on the line, SHORE_WALL over the ground (under any deck above it), in pieces
## of at most SHORE_PIECE with the ground's height at each end.
const SHORE_W := 0.5
const SHORE_UP := 0.45
const SHORE_WALL := 3.0
const SHORE_PIECE := 2.0
const SHORE_CLEAR := 3.2
## A water area's edge this far out on the water (water.bin) is a seam, not a shore.
const SEAM_WET := 6.0
const SHORE_TOP := Color("#c9c4b8")
const SHORE_FACE := Color("#8d8a83")
## The runs, each [polyline, water side (+1 left, -1 right), natural (0 built, 1 a sandy bank,
## 2 a green one: bake_banks.py), box, quay (a built run at a quay wall's foot, `shore` q from
## tools/quay_water.py: the collider, no stone; the fountains' rings have no 5th entry)], found once for
## the stone, the natural banks and the collider.
var _shore_lines: Array = []
var _shore_baked := 0
var _shore_fountains := 0


## Loop 3b-2: the runs of the water's edge (see above), and the natural ones drawn: a wet band
## and a damper one inland from the waterline (sand or earth, by what the bank is), and a
## 1-px foam line on the water (not where a sandbar meets the bank). Built runs get the stone
## later (_build_shore_stone). Only the built runs get a collider (_build_shore): a natural bank
## has none, so the car drives off the wet sand into the water, sinks and is towed out.
func _build_banks(st) -> void:
	_shore_lines.clear()
	if _in_sector:
		# Loop 3c: the runs found once for the whole map, those near the sector.
		for line in _global_shore:
			if (line[3] as Rect2).intersects(_near):
				_shore_lines.append(line)
	else:
		_shore_lines = _find_shore_lines()
	_shore_fountains = 0
	for s in data.get("surfaces", []):
		if s["k"] != "fountain" or is_dry_fountain(s["p"]):
			continue
		var ring := _pts(s["p"])
		if ring.size() < 3:
			continue
		ring.append(ring[0])
		# The water is inside the ring: on the left of its way round if it runs anticlockwise
		# (a positive area here).
		_shore_lines.append([ring, 1.0 if _ring_area(ring) > 0.0 else -1.0, 0, _poly_box(ring).grow(2.0)])
		_shore_fountains += 1
	var keep := _drape_bias
	for line in _shore_lines:
		var kind: int = line[2]
		if kind == 0:
			continue
		var side: float = line[1]
		_drape_bias = keep
		_layer = L_WET
		_band(st, line[0], -side, 0.0, BAND_W, WET_EARTH if kind == 2 else WET_SAND, Y_AREA + 0.02)
		_band(st, line[0], -side, BAND_W, BAND_W * 2.0, DAMP_EARTH if kind == 2 else DAMP_SAND, Y_AREA + 0.02)
		_drape_bias = keep + 0.02
		_layer = L_FOAM
		_band(st, line[0], side, 0.0, FOAM_W, FOAM, Y_AREA + 0.04, _on_sandbar)
	_drape_bias = keep
	_layer = L_GROUND


## Loop 3c: the water's edge runs (the bake's and the ones by the decks), each [polyline,
## water side, natural kind, box]: over the whole map, so a sector takes the same runs.
func _find_shore_lines() -> Array:
	var lines := []
	var runs: Array[PackedVector2Array] = []
	var kinds: Array[int] = []
	var quays: Array[bool] = []
	for sh in data.get("shore", []):
		if _mariensztat_basin_ring(sh["p"]):
			continue
		runs.append(_pts(sh["p"]))
		kinds.append(int(sh.get("n", 0)))
		quays.append(int(sh.get("q", 0)) == 1)
	_shore_baked = runs.size()
	var extra := _shore_under_decks(runs)
	runs.append_array(extra)
	for k in extra.size():
		kinds.append(0)
		quays.append(false)
	for i in runs.size():
		lines.append([runs[i], _water_side(runs[i]), kinds[i], _poly_box(runs[i]).grow(2.0), quays[i]])
	return lines


## The hand-built Mariensztat fountain takes the mapped water area and its shore loop.
func _mariensztat_basin_ring(flat: Array) -> bool:
	return flat.size() >= 6 and Vector2(flat[0], flat[1]).is_equal_approx(Vector2(-466.1, -1376.3))


## The built runs' granite edge goes into the ground's mesh `st` (see above).
func _build_shore_stone(st) -> void:
	var length := 0.0
	var natural := 0.0
	var layer := _layer
	_layer = L_ISLAND
	for line in _shore_lines:
		if int(line[2]) != 0:
			var poly: PackedVector2Array = line[0]
			for i in poly.size() - 1:
				natural += poly[i].distance_to(poly[i + 1])
			continue
		# A quay wall's foot (`shore` q, tools/quay_water.py): the wall or the steps the site draws stand on the
		# line, straight into the water; a stone there would stand in the water as a ledge.
		if (line as Array).size() > 4 and bool(line[4]):
			continue
		if not PalaceBasins.at((line[3] as Rect2).get_center()).is_empty():
			continue  # palace_fountains.gd builds this rim
		length += _shore_edge(st, line[0], line[1])
	_layer = layer
	if not _in_sector:
		print("shore: %d baked runs, %d more by bridges, %d fountains, %.1f km of stone, %.1f km natural bank" % [_shore_baked,
			_shore_lines.size() - _shore_baked - _shore_fountains, _shore_fountains, length / 1000.0, natural / 1000.0])


## The colliders along the runs _build_shore_stone found: the built ones (the stone, the gaps by
## the decks, the fountains) only. A natural bank (a beach, a green one) gets none since 2026-12-05
## (F: "I want the car to be able to drown and then appear again"): it stood at the foam with
## nothing drawn, an invisible wall on the sand; the water itself stops the car now (car.gd
## `splashed`, main.gd's tow; verify step `beach`).
func _build_shore() -> void:
	for line in _shore_lines:
		if int(line[2]) != 0:
			continue
		var poly: PackedVector2Array = line[0]
		var basin := PalaceBasins.at((line[3] as Rect2).get_center())
		if not basin.is_empty():
			poly = PalaceBasins.rim_ring(basin)   # the stone palace_fountains.gd draws, not the map's outline
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			var pieces := maxi(1, ceili(a.distance_to(b) / SHORE_PIECE))
			for k in pieces:
				var p0 := a.lerp(b, float(k) / pieces)
				var p1 := a.lerp(b, float(k + 1) / pieces)
				var g0 := terrain_height(p0.x, p0.y)
				var g1 := terrain_height(p1.x, p1.y)
				var h0 := _shore_wall_top(p0, g0)
				var h1 := _shore_wall_top(p1, g1)
				_solid(&"struct_wall", [Vector3(p0.x, g0 - 1.0, p0.y), Vector3(p1.x, g1 - 1.0, p1.y), Vector3(p1.x, h1, p1.y),
						Vector3(p0.x, g0 - 1.0, p0.y), Vector3(p1.x, h1, p1.y), Vector3(p0.x, h0, p0.y)])


## Which side of a run the water is on: +1 left (the side Vector2(-d.y, d.x) points to), -1
## right; by the surface map a metre and a half either side of each segment.
func _water_side(poly: PackedVector2Array) -> float:
	var vote := 0.0
	for i in poly.size() - 1:
		var d := poly[i + 1] - poly[i]
		if d.length() < 0.05:
			continue
		var m := (poly[i] + poly[i + 1]) * 0.5
		var left := Vector2(-d.y, d.x).normalized() * 1.5
		vote += (shore_distance(m.x + left.x, m.y + left.y) - shore_distance(m.x - left.x, m.y - left.y)) * d.length()
	return 1.0 if vote >= 0.0 else -1.0


## The edge stone along one run, draped on the ground (the caller sets the drape bias and the
## layer); returns its length.
func _shore_edge(st, poly: PackedVector2Array, side: float) -> float:
	var n := poly.size()
	if n < 2:
		return 0.0
	# Mitred offsets towards the water at every point, so the stone keeps its width round bends.
	var off := PackedVector2Array()
	off.resize(n)
	var closed := poly[0].distance_to(poly[n - 1]) < 0.05
	for i in n:
		var prev := i - 1 if i > 0 else (n - 2 if closed else -1)
		var next := i + 1 if i < n - 1 else (1 if closed else -1)
		var na := Vector2.ZERO
		var nb := Vector2.ZERO
		if prev >= 0 and poly[i].distance_to(poly[prev]) > 0.01:
			var d := (poly[i] - poly[prev]).normalized()
			na = Vector2(-d.y, d.x)
		if next >= 0 and poly[next].distance_to(poly[i]) > 0.01:
			var d := (poly[next] - poly[i]).normalized()
			nb = Vector2(-d.y, d.x)
		var m := na + nb
		if m.length() < 0.01:
			m = na if na != Vector2.ZERO else nb
		m = m.normalized()
		var cos_half := maxf(m.dot(nb if nb != Vector2.ZERO else na), 0.4)
		off[i] = m * (SHORE_W * side / cos_half)
	var length := 0.0
	for i in n - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var seg := a.distance_to(b)
		if seg < 0.05:
			continue
		length += seg
		var dir := (b - a) / seg
		var land := Vector2(-dir.y, dir.x) * -side
		# A raised quay (SUNKEN `raise` with a river floor at its foot) draws its own vertical face and coping.
		# The edge stone would hang down that face, one side on the slab and the other in the water: a ragged
		# pale fringe along the whole wall.
		var wet := (a + b) * 0.5 - land * SHORE_W
		var dry := wet + land * (2.0 * SHORE_W)
		if in_quay_water(wet.x, wet.y) and sunk_raised(dry.x, dry.y):
			continue
		# One piece per segment: the drape lays it on the ground in pieces of the terrain grid.
		var qa := a + off[i]
		var qb := b + off[i + 1]
		_quad(st, Vector3(a.x, SHORE_UP, a.y), Vector3(b.x, SHORE_UP, b.y), Vector3(qb.x, SHORE_UP, qb.y),
				Vector3(qa.x, SHORE_UP, qa.y), Vector3.UP, SHORE_TOP)
		_draped_wall(st, a, b, 0.0, SHORE_UP, land, SHORE_FACE)
		_draped_wall(st, qa, qb, 0.0, SHORE_UP, -land, SHORE_FACE.darkened(0.12))
		if i == 0 and not closed:
			_draped_wall(st, a, a + off[0], 0.0, SHORE_UP, -dir, SHORE_FACE)
		if i == n - 2 and not closed:
			_draped_wall(st, b, b + off[n - 1], 0.0, SHORE_UP, dir, SHORE_FACE)
	return length


## The shore collider's top at a point: SHORE_WALL over the ground, or under the lowest deck
## over it (a car on the deck must never touch it).
func _shore_wall_top(p: Vector2, g: float) -> float:
	var top := g + SHORE_WALL
	for d in _decks_at(p.x, p.y):
		if d > g:
			top = minf(top, d - 1.4)
	return maxf(top, g + 1.6)


## The water's edge the bake left open near bridge decks (and in a few short gaps), where the
## deck over it is high enough to drive under: runs of points a metre apart, each run reaching
## a metre into the baked edge on both ends. Not at the map's rim (the edge walls close it).
func _shore_under_decks(baked: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	const CELL := 8.0
	var grid := {}
	for poly in baked:
		for i in poly.size() - 1:
			var lo := poly[i].min(poly[i + 1]) - Vector2.ONE
			var hi := poly[i].max(poly[i + 1]) + Vector2.ONE
			for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
				for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
					var key := Vector2i(cx, cz)
					var list: PackedVector2Array = grid.get(key, PackedVector2Array())
					list.append_array(PackedVector2Array([poly[i], poly[i + 1]]))
					grid[key] = list
	var out: Array[PackedVector2Array] = []
	for a in data["areas"]:
		if a["k"] != "water":
			continue
		var ring := _pts(a["p"])
		var samples := PackedVector2Array()
		for i in ring.size():
			var p := ring[i]
			var q := ring[(i + 1) % ring.size()]
			var steps := maxi(1, ceili(p.distance_to(q)))
			for k in steps:
				samples.append(p.lerp(q, float(k) / steps))
		# open[k]: wall this sample (not covered, not the rim, nothing low overhead).
		var open := PackedByteArray()
		open.resize(samples.size())
		var start := -1
		for k in samples.size():
			var p := samples[k]
			# Not a seam between two water areas out on the water (the Vistula's polygons meet
			# across the river by Most Śląsko-Dąbrowski: a wall there stopped the boat race).
			var want := in_map(p, -1.0) and not _near_segments(grid, CELL, p, 0.75) \
					and shore_distance(p.x, p.y) < SEAM_WET
			if want:
				var g := terrain_height(p.x, p.y)
				for d in _decks_at(p.x, p.y):
					if d > g - 0.5 and d < g + SHORE_CLEAR:
						want = false
			open[k] = 1 if want else 0
			if not want and start < 0:
				start = k
		if start < 0:
			# Nothing baked round this water at all: the whole ring.
			ring.append(ring[0])
			out.append(ring)
			continue
		var run := PackedVector2Array()
		var count := samples.size()
		for j in count + 1:
			var k := (start + j) % count
			if open[k] == 1:
				if run.is_empty():
					run.append(samples[(k - 1 + count) % count])
				run.append(samples[k])
			elif not run.is_empty():
				run.append(samples[k])
				if run.size() >= 3:
					out.append(run)
				run = PackedVector2Array()
	return out


static func _near_segments(grid: Dictionary, cell: float, p: Vector2, reach: float) -> bool:
	var segs: PackedVector2Array = grid.get(Vector2i(floori(p.x / cell), floori(p.y / cell)), PackedVector2Array())
	for i in range(0, segs.size(), 2):
		var a := segs[i]
		var ab := segs[i + 1] - a
		var l2 := ab.length_squared()
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 0.000001 else 0.0
		if p.distance_to(a + ab * t) < reach:
			return true
	return false


func _box_oriented(st, centre: Vector3, basis: Basis, size: Vector3, col: Color) -> void:
	var h := size * 0.5
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sgn
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = h[(axis + 1) % 3]
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = h[(axis + 2) % 3]
			var c := n * h[axis]
			_quad(st, centre + basis * (c - u - v), centre + basis * (c + u - v), centre + basis * (c + u + v),
					centre + basis * (c - u + v), basis * n, col)


## Tram and bus stop islands and railway platforms: raised concrete slabs.
## PT-1 (2026-11-02): a platform at least SOLID_PLATFORM high (OSM railway=platform: 0.9 m, the
## stations' and some tram stops', like Centrum's on Marszałkowska) is solid at its edges. The car
## used to drive inside the slab (drive_height doesn't lift it 0.9 m) and stop dead on the shelter
## standing on it, boxed in by the fence along the kerb. The low 0.25 m stop islands stay drivable.
const SOLID_PLATFORM := 0.5
## An edge whose ends or middle lie within a road's half width plus this of its centre line is
## left open (check_drive: OSM's tram platforms overlap the outer lanes of Prosta, Niepodległości,
## Okopowa..., where a wall would stop traffic and the car in lane 0). The fence or kerb is there.
const PLATFORM_ROAD_CLEAR := 1.8
const PLATFORM_DECK_REACH := 2.5
const PLATFORM_DECK_STEP := 3.0
const PLATFORM_DECK_UNDERSIDE := 0.35


## Find a deck along the stop's length, including stops that extend beyond the deck onto its
## approach. A transverse flyover or a road over a parallel ground tram stop is not its support.
func _platform_deck(poly: PackedVector2Array, tram: bool, ground_trams: Dictionary) -> Vector2i:
	var longest := Vector2.ZERO
	for i in poly.size():
		var edge := poly[(i + 1) % poly.size()] - poly[i]
		if edge.length_squared() > longest.length_squared():
			longest = edge
	var axis := longest.normalized()
	var lo := INF
	var hi := -INF
	for q in poly:
		lo = minf(lo, q.dot(axis))
		hi = maxf(hi, q.dot(axis))
	var count := maxi(1, ceili((hi - lo) / PLATFORM_DECK_STEP))
	var contacts := {}
	var below := {}
	var box := _poly_box(poly).grow(PLATFORM_DECK_REACH)
	var pieces: Array[Dictionary] = []
	for d in _decks:
		if _lane_piece(d) and box.intersects(d["box"]):
			pieces.append(d)
	if pieces.is_empty():
		return Vector2i(-1, 0)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var steps := maxi(1, ceili(a.distance_to(b) / 1.0))
		for j in steps:
			var p := a.lerp(b, float(j) / steps)
			var bin := clampi(floori((p.dot(axis) - lo) * count / maxf(hi - lo, 0.01)), 0, count - 1)
			var ground := terrain_height(p.x, p.y)
			for d in pieces:
				var hit := _deck_hit(d, p, axis)
				var reach := maxf(d["l"], d["r"]) + PLATFORM_DECK_REACH
				if hit.y <= reach * reach and hit.x - ground > 2.0:
					var key := Vector2i(d["g"], int(d["k"] == "tram"))
					var bins: Dictionary = contacts.get(key, {})
					bins[bin] = true
					contacts[key] = bins
			if _seg_near(ground_trams, p, 0.01, DECK_CELL):
				below[bin] = true
	var best := Vector2i(-1, 0)
	var score := 0
	for key: Vector2i in contacts:
		var bins: int = contacts[key].size()
		if bins < mini(count, maxi(2, ceili(count * 0.2))) or (key.y == 0 and below.size() >= ceili(count * 0.7)):
			continue
		var rank := bins + (count if tram and key.y == 1 else 0)
		if rank > score:
			best = key
			score = rank
	return best


## Ground tracks near a boarding edge, to distinguish a stop under a road deck from one on it.
func _ground_stop_tracks(whole: Dictionary) -> Dictionary:
	var grid := {}
	for track: Dictionary in whole.get("trams", []):
		if int(track.get("dk", -1)) >= 0 or int(track.get("tn", -1)) >= 0:
			continue
		var pts := _pts(track["p"])
		for i in pts.size() - 1:
			_seg_cells(grid, pts[i], pts[i + 1], 5.0, DECK_CELL)
	return grid


## Ground carriageways, by cell. Only a road going through the full width of a slab needs an
## opening. Small overlaps along kerbs still use the usual _by_road rule for side colliders.
func _platform_ground_roads(whole: Dictionary) -> Dictionary:
	var grid := {}
	for r: Dictionary in whole.get("roads", []):
		if int(r.get("dk", -1)) >= 0 or int(r.get("tn", -1)) >= 0:
			continue
		var pts := _pts(r["p"])
		var widths: Array = r.get("wv", [])
		var offsets: Array = r.get("cv", [])
		var half := float(r.get("w", 0.0)) * 0.5
		var shift := float(r.get("c", 0.0))
		for i in pts.size() - 1:
			var axis := (pts[i + 1] - pts[i]).normalized()
			var n := Vector2(-axis.y, axis.x)
			var a := pts[i] + n * (shift if offsets.is_empty() else float(offsets[i]))
			var b := pts[i + 1] + n * (shift if offsets.is_empty() else float(offsets[i + 1]))
			var reach := half if widths.is_empty() else maxf(widths[i], widths[i + 1]) * 0.5
			_seg_cells(grid, a, b, reach, DECK_CELL)
	return grid


func _platform_road_gaps(poly: PackedVector2Array, top: float, roads: Dictionary, profile := PackedFloat32Array()) -> Array[PackedVector2Array]:
	var box := _poly_box(poly)
	var gaps: Array[PackedVector2Array] = []
	var seen := {}
	for z in range(floori(box.position.y / DECK_CELL), floori(box.end.y / DECK_CELL) + 1):
		for x in range(floori(box.position.x / DECK_CELL), floori(box.end.x / DECK_CELL) + 1):
			var segs: PackedVector2Array = roads.get(Vector2i(x, z), PackedVector2Array())
			for i in range(0, segs.size(), 3):
				var a := segs[i]
				var b := segs[i + 1]
				var key := Vector4(a.x, a.y, b.x, b.y)
				if seen.has(key) or not box.grow(segs[i + 2].x).intersects(Rect2(a, Vector2.ZERO).expand(b), true):
					continue
				seen[key] = true
				var dir := (b - a).normalized()
				var side := Vector2(-dir.y, dir.x) * segs[i + 2].x
				var steps := maxi(1, ceili(a.distance_to(b)))
				for j in steps:
					var p := a.lerp(b, (j + 0.5) / steps)
					if not box.has_point(p):
						continue
					if not Geometry2D.is_point_in_polygon(p + side, poly) or not Geometry2D.is_point_in_polygon(p - side, poly):
						continue
					var y := terrain_height(p.x, p.y) + Y_ROAD
					var slab := top + _profile_level(profile, p)
					if y <= slab and slab < y + 1.0:
						var u := a - dir * 0.5
						var v := b + dir * 0.5
						var n := side + side.normalized() * 0.15
						gaps.append(PackedVector2Array([u + n, v + n, v - n, u - n]))
						break
	return gaps


## Nearest traffic piece in the supporting group. The result is (point just inside the slab
## in plan, deck height, signed distance outside its traffic corridor).
func _platform_deck_edge(deck: Vector2i, p: Vector2, along_only := false) -> Vector4:
	var cell := Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL))
	var best := INF
	var out := Vector4(0.0, 0.0, 0.0, INF)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for code: int in _deck_cells.get(Vector3i(cell.x + dx, cell.y + dz, deck.x), PackedInt32Array()):
				var d := _decks[code >> 12]
				if not _lane_piece(d) or (deck.y == 1 and d["k"] != "tram"):
					continue
				var i := code & 4095
				var pts: PackedVector2Array = d["pts"]
				var ab := pts[i + 1] - pts[i]
				var length := ab.length()
				if length < 0.01:
					continue
				var axis := ab / length
				var side := Vector2(-axis.y, axis.x)
				var along := (p - pts[i]).dot(axis)
				var run := clampf(along, 0.0, length)
				var centre := pts[i] + axis * run
				var dist := p.distance_squared_to(centre)
				if dist >= best:
					continue
				best = dist
				var lat := (p - centre).dot(side)
				var edge := centre + side * clampf(lat, -float(d["l"]) + 0.1, float(d["r"]) - 0.1)
				var gap := maxf(lat - float(d["r"]), -lat - float(d["l"]))
				if along_only:
					gap = maxf(-along if i == 0 else 0.0, along - length if i == pts.size() - 2 else 0.0)
				elif (i == 0 and along < 0.0) or (i == pts.size() - 2 and along > length):
					gap = p.distance_to(edge)
				var hs: PackedFloat32Array = d["h"]
				out = Vector4(edge.x, edge.y, lerpf(hs[i], hs[i + 1], run / length), gap)
	return out


func _deck_platform_level(deck: Vector2i, p: Vector2) -> float:
	var hit := _platform_deck_edge(deck, p, true)
	# Past a deck's end, ease onto the approach. Away from the deck the platform follows the
	# same ground profile as the tracks or lanes, rather than projecting the bridge into the street.
	if hit.w <= PLATFORM_DECK_REACH:
		return hit.z
	return lerpf(hit.z, terrain_height(p.x, p.y), clampf((hit.w - PLATFORM_DECK_REACH) / 2.0, 0.0, 1.0))


const POW_PLATFORM_TIPS := [Vector2(364.9, -22.3), Vector2(372.4, -11.9)]


## Shorten Powiśle's two east ends as the map and its sectors are read. The height index,
## canopies, ballast cutouts and slabs all need the same outline before construction starts.
func trim_powisle_platforms(platforms: Array) -> void:
	var east := Vector2(0.814, -0.581).normalized()
	var across := Vector2(-east.y, east.x) * 24.0
	for i in platforms.size():
		var p: Dictionary = platforms[i]
		if float(p["h"]) < 0.7:
			continue
		var ring := _pts(p["p"])
		for tip: Vector2 in POW_PLATFORM_TIPS:
			if not ring.has(tip):
				continue
			var end := tip - east * 6.5
			var west := end - east * 260.0
			var clipped := Geometry2D.intersect_polygons(ring, PackedVector2Array([west - across, end - across, end + across, west + across]))
			if clipped.is_empty():
				continue
			var replacement := p.duplicate()
			var flat: Array = []
			for q: Vector2 in clipped[0]:
				flat.append_array([q.x, q.y])
			# The cut removes several vertices at one end. Keep the mapped stop for Trains
			# before their loss shifts the vertex average west along the track.
			replacement["train_stop"] = _centre_of(ring)
			replacement["p"] = flat
			platforms[i] = replacement
			break


## The road centre-line segments near the high platforms (a, b, reach), for _by_road.
func _platform_roads() -> Array:
	var box := Rect2()
	var any := false
	for a in data.get("platforms", []):
		if float(a["h"]) < SOLID_PLATFORM and not a.has("tram"):
			continue
		for q in _pts(a["p"]):
			if any:
				box = box.expand(q)
			else:
				box = Rect2(q, Vector2.ZERO)
				any = true
	var out := []
	if not any:
		return out
	box = box.grow(30.0)
	for r in data.get("roads", []):
		var pts := _pts(r["p"])
		var reach := float(r.get("w", 6.0)) * 0.5 + PLATFORM_ROAD_CLEAR
		for i in pts.size() - 1:
			var seg := Rect2(pts[i], Vector2.ZERO).expand(pts[i + 1])
			if seg.intersects(box, true):
				out.append([pts[i], pts[i + 1], reach])
	return out


## Whether a platform edge runs along or across a road (see PLATFORM_ROAD_CLEAR; across: Powiśle
## station's platforms are drawn at the ground and reach over Wybrzeże Kościuszkowskie).
func _by_road(p0: Vector2, p1: Vector2, roads: Array) -> bool:
	for r: Array in roads:
		var c := Geometry2D.get_closest_points_between_segments(p0, p1, r[0], r[1])
		if c[0].distance_to(c[1]) < float(r[2]):
			return true
	return false


const PLATFORM_TILES := Color("#b9b8b3")
const PLATFORM_EDGE := Color("#e4e2dc")
const PLATFORM_LINE := Color("#f0c419")
const PLATFORM_TACTILE := Color("#d2cfc6")


## Short cool fixtures on the platform lip outside the Powiśle tunnel. Use the edge left by
## trim_powisle_platforms, which also follows the bank at the west end of the slab.
func _powisle_platform_lights(st, poly: PackedVector2Array, top: float) -> void:
	const STAIR := Vector2(179.0, 77.0)
	var nearest := 7.0
	var edge := PackedVector2Array()
	var start := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := a.distance_to(b)
		if length < 9.0:
			continue
		var p := Geometry2D.get_closest_point_to_segment(STAIR, a, b)
		var distance := p.distance_to(STAIR)
		if distance >= nearest:
			continue
		nearest = distance
		edge = PackedVector2Array([a, b] if a.x < b.x else [b, a])
		start = minf(p.distance_to(edge[0]), length - 8.0)
	if edge.is_empty():
		return
	var inset := _inset_run(edge, poly, 0.24)
	var axis := edge[0].direction_to(edge[1])
	var keep := _uv2
	_uv2 = Vector2(Landmarks.M_LAMP, -1.0)
	for offset: float in [1.5, 4.15, 6.8]:
		var p := inset[0] + axis * (start + offset)
		var edge_y := maxf(top, terrain_height(p.x, p.y)) + 0.12
		_strip(st, PackedVector2Array([p - axis * 0.8, p + axis * 0.8]),
				0.24, edge_y, Landmarks.POW_CUT_LIGHT, false)
	_uv2 = keep


func _build_platforms(st) -> void:
	_uv2 = Vector2(0.5, -1.0)
	var roads := _platform_roads()
	for a in data.get("platforms", []):
		var poly := _pts(a["p"])
		if poly.size() < 3:
			continue
		var cell := Vector2i(floori(poly[0].x / 16.0), floori(poly[0].y / 16.0))
		for k: int in _plat_index.get(cell, PackedInt32Array()):
			if _plat_polys[k] != poly:
				continue
			var deck := Vector2i(_plat_decks[k])
			if deck.x >= 0:
				_build_deck_platform(st, a, poly, deck, roads)
			else:
				for part: PackedVector2Array in _plat_parts.get(k, [poly]):
					_build_ground_platform(st, a, part, _plat_tops[k], roads, _plat_level(k), _plat_profiles[k])
			break
	_uv2 = Vector2.ZERO


func _build_ground_platform(st, a: Dictionary, poly: PackedVector2Array, top: float, roads: Array,
		level := Callable(), profile := PackedFloat32Array()) -> void:
	var h := float(a["h"])
	var col := Color("#d4cfc5")
	var rail := h >= 0.7  # a railway platform (OSM 0.9 m), not a tram or bus island
	if rail:
		col = PLATFORM_TILES
	for part in _profile_parts(profile, poly):
		_fill(st, part, top, col, level)
	if a.has("tram"):
		_tram_island(st, a, poly, top, level, false, profile)
	if rail:
		_rail_platform_bands(st, poly, top)
		if a.has("train_stop"):
			_powisle_platform_lights(st, poly, top)
	var outline := poly.duplicate()
	outline.append(poly[0])
	outline = _profile_run(profile, outline)
	for i in outline.size() - 1:
		var p0 := outline[i]
		var p1 := outline[i + 1]
		var e := p1 - p0
		if e.length() < 0.05:
			continue
		var n := Vector3(e.y, 0.0, -e.x).normalized()
		var t0: float = top + (level.call(p0) if level.is_valid() else 0.0)
		var t1: float = top + (level.call(p1) if level.is_valid() else 0.0)
		_quad(st, Vector3(p0.x, t0 - h - 0.4, p0.y), Vector3(p1.x, t1 - h - 0.4, p1.y),
				Vector3(p1.x, t1, p1.y), Vector3(p0.x, t0, p0.y), n, col.darkened(0.12))
		# Tram stops (2026-11-07): a tram island is 0.3 m now, but keeps its solid sides (PT-1: off
		# the tracks into its side, the car slides along it instead of climbing onto the shelter).
		if (h >= SOLID_PLATFORM or a.has("tram")) and not _by_road(p0, p1, roads):
			var b0 := Vector3(p0.x, terrain_height(p0.x, p0.y) - 0.3, p0.y)
			var b1 := Vector3(p1.x, terrain_height(p1.x, p1.y) - 0.3, p1.y)
			var up := Vector3(0.0, maxf(t0, t1) + 1.5 - minf(b0.y, b1.y), 0.0)
			_solid(&"platform", [b0, b1, b1 + up, b0, b1 + up, b0 + up], {"same": true, "h": minf(t0, t1) - maxf(b0.y, b1.y) - 0.3,
					"kind": "tram" if a.has("tram") else ("rail" if rail else "high")})


## The platform cantilevers off its existing deck. The landing strips anchor it to the deck
## slabs, so the bridge's piers carry it and the road below gets no new obstructions.
func _build_deck_platform(st, a: Dictionary, poly: PackedVector2Array, deck: Vector2i, roads: Array) -> void:
	# A low stop has nothing over its mapped height here: the deck's own joints already step under it.
	var lift := float(a["h"]) + (0.0 if float(a["h"]) < SOLID_PLATFORM else 0.1)
	var level := func(p: Vector2) -> float: return _deck_platform_level(deck, p)
	var box := _poly_box(poly)
	var axis := 0 if box.size.x > box.size.y else 1
	var from := floori(box.position[axis] / PLATFORM_DECK_STEP)
	var to := ceili(box.end[axis] / PLATFORM_DECK_STEP)
	var concrete := Color("#b8b2a7")
	var bottom := -PLATFORM_DECK_UNDERSIDE
	var col := PLATFORM_TILES if float(a["h"]) >= 0.7 else Color("#d4cfc5")
	# Common section planes for the slab caps and the fascia. Sample the deck at each new vertex.
	for s in range(from, to):
		var lo := box.position - Vector2.ONE
		var hi := box.end + Vector2.ONE
		lo[axis] = s * PLATFORM_DECK_STEP
		hi[axis] = (s + 1) * PLATFORM_DECK_STEP
		var clip := PackedVector2Array([lo, Vector2(hi.x, lo.y), hi, Vector2(lo.x, hi.y)])
		for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, clip):
			_fill(st, part, lift, col, level)
			_fill(st, part, bottom, concrete.darkened(0.3), level, Vector3.DOWN)
	var winding := -1.0 if Geometry2D.is_polygon_clockwise(poly) else 1.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		if p.distance_to(q) < 0.01:
			continue
		var side := Vector2(q.y - p.y, p.x - q.x).normalized() * winding
		var n := Vector3(side.x, 0.0, side.y)
		var run := PackedVector2Array([p])
		var diff := q[axis] - p[axis]
		if absf(diff) > 0.001:
			var cuts := PackedFloat32Array()
			for s in range(floori(minf(p[axis], q[axis]) / PLATFORM_DECK_STEP) + 1, ceili(maxf(p[axis], q[axis]) / PLATFORM_DECK_STEP)):
				cuts.append((s * PLATFORM_DECK_STEP - p[axis]) / diff)
			cuts.sort()
			for t in cuts:
				run.append(p.lerp(q, t))
		run.append(q)
		var rail := PackedVector2Array()
		for j in run.size() - 1:
			var p0 := run[j]
			var p1 := run[j + 1]
			var y0: float = level.call(p0)
			var y1: float = level.call(p1)
			var a0 := Vector3(p0.x, y0 + bottom, p0.y)
			var b0 := Vector3(p1.x, y1 + bottom, p1.y)
			var at := Vector3(p0.x, y0 + lift, p0.y)
			var bt := Vector3(p1.x, y1 + lift, p1.y)
			_quad(st, a0, b0, bt, at, n, concrete)
			var high := minf(y0 - terrain_height(p0.x, p0.y), y1 - terrain_height(p1.x, p1.y)) > 2.0
			# A railing the traffic would brush isn't there; every other one stops the car.
			var open_side := not high and _by_road(p0, p1, roads) and not stop_rail_clear(p0, p1, y0)
			if not open_side:
				_solid(&"platform", [a0, b0, bt + Vector3.UP, a0, bt + Vector3.UP, at + Vector3.UP])
			if _platform_landing(st, p0, p1, side, deck.x, a0, b0, concrete) or open_side:
				if rail.size() > 1:
					barriers.railing_along(st, rail, 1.1, 0.0, concrete, TRAM_RAILING_COL, false, &"platform", 2.0, NAN, NAN, level, lift)
				rail.clear()
			else:
				if rail.is_empty():
					rail.append(p0)
				rail.append(p1)
		if rail.size() > 1:
			barriers.railing_along(st, rail, 1.1, 0.0, concrete, TRAM_RAILING_COL, false, &"platform", 2.0, NAN, NAN, level, lift)
	if a.has("tram"):
		_tram_island(st, a, poly, lift, level, true)
	elif float(a["h"]) >= 0.7:
		_rail_platform_bands(st, poly, lift, level)


## Close the strip between a boarding edge and the neighbouring bridge deck.
func _platform_landing(st, p: Vector2, q: Vector2, outward: Vector2, group: int, a: Vector3, b: Vector3, col: Color) -> bool:
	var deck := Vector2i(group, 0)
	var mid := (p + q) * 0.5
	var probe := _platform_deck_edge(deck, mid + outward * 0.25)
	var toward := Vector2(probe.x, probe.y) - mid
	if probe.w > PLATFORM_DECK_REACH or toward.dot(outward) < 0.06:
		return false
	var pa := _platform_deck_edge(deck, p)
	var pb := _platform_deck_edge(deck, q)
	if maxf(pa.w, pb.w) > PLATFORM_DECK_REACH + 0.5:
		return false
	var ca := Vector3(pa.x, pa.z - 0.08, pa.y)
	var cb := Vector3(pb.x, pb.z - 0.08, pb.y)
	var aa := a + Vector3.UP * 0.27
	var bb := b + Vector3.UP * 0.27
	var ca0 := ca - Vector3.UP * 0.27
	var cb0 := cb - Vector3.UP * 0.27
	_quad(st, aa, bb, cb, ca, Vector3.UP, col.darkened(0.15))
	_quad(st, a, b, cb0, ca0, Vector3.DOWN, col.darkened(0.3))
	var end := Vector3(q.x - p.x, 0, q.y - p.y).normalized()
	_quad(st, a, ca0, ca, aa, -end, col)
	_quad(st, b, cb0, cb, bb, end, col)
	return true


## The white edge, the yellow safety line and the tactile strip inside it.
func _rail_platform_bands(st, poly: PackedVector2Array, top: float, level := Callable()) -> void:
	var ring := poly.duplicate()
	ring.append(poly[0])
	_strip(st, ring, 0.35, top + 0.006, PLATFORM_EDGE, false, level)
	for inset: Array in [[-0.9, 0.14, PLATFORM_LINE], [-1.25, 0.4, PLATFORM_TACTILE]]:
		for inner: PackedVector2Array in Geometry2D.offset_polygon(poly, float(inset[0]), Geometry2D.JOIN_MITER):
			if Geometry2D.is_polygon_clockwise(inner):
				continue  # a hole
			inner.append(inner[0])
			_strip(st, inner, float(inset[1]), top + 0.01, inset[2], false, level)


## Tram stops (F, 2026-11-07, tools/tram_stops.py): a tram island (`tram`, 0.3 m high) gets, along
## its boarding edge (`te`), the light kerb band and, TRAM_TACTILE_IN m in, the tactile strip (the
## first scene's look, now on every island), and along the road (`re`) the black tram railing on
## its top (drive-through like the lamps: the island's ends and the lanes it overlaps stay free).
## Flat strips and thin boxes in the walls' mesh: +0 draw calls.
const TRAM_EDGE_BAND := 0.25
const TRAM_TACTILE_IN := 0.5
const TRAM_TACTILE_W := 0.4
const TRAM_EDGE_COL := Color("#e9e7e0")
const TRAM_TACTILE_COL := Color("#c9a640")
const TRAM_RAILING_COL := Color("#22262a")


func _tram_island(st, a: Dictionary, poly: PackedVector2Array, top: float, level := Callable(), on_deck := false,
		profile := PackedFloat32Array()) -> void:
	for flat: Array in a.get("te", []):
		var run := _pts(flat)
		_strip(st, _profile_run(profile, _inset_run(run, poly, TRAM_EDGE_BAND * 0.5)), TRAM_EDGE_BAND, top + 0.006, TRAM_EDGE_COL, false, level)
		_strip(st, _profile_run(profile, _inset_run(run, poly, TRAM_TACTILE_IN + TRAM_TACTILE_W * 0.5)), TRAM_TACTILE_W, top + 0.008,
				TRAM_TACTILE_COL, false, level)
	if on_deck:
		return  # the deck platform's open edges already have railings
	if _marks != null and _marks.platform_railings.has(poly[0]):
		return  # a landmark draws this island's own (ratusz_stops.gd)
	for flat: Array in a.get("re", []):
		var run := _profile_run(profile, _inset_run(_pts(flat), poly, 0.15))
		for part in _rail_beside_lanes(run):
			_prop_room.line(part, "fence")
			if level.is_valid():
				barriers.railing_along(st, part, 1.1, 0.0, TRAM_RAILING_COL, TRAM_RAILING_COL, true, &"platform", 2.0, NAN, NAN, level, top)
			else:
				barriers.railing_along(st, part, 1.1, 0.0, TRAM_RAILING_COL, TRAM_RAILING_COL, true, &"platform", 2.0, top)
			_rail_taper(part[0], part[1].direction_to(part[0]), poly, top, level)
			_rail_taper(part[-1], part[-2].direction_to(part[-1]), poly, top, level)


## A solid railing that begins beside a lane met a car head on and stopped it dead (PT-1, 27 m/s at Centrum's north
## tip), so each end gets a collider-only lead-in over the island, as the wall ends have (`_wall_taper`): the car
## glances back onto the road. `on` is the way past the end.
const RAIL_TAPER_LEN := 4.0
const RAIL_TAPER_IN := 1.0


func _rail_taper(e: Vector2, on: Vector2, poly: PackedVector2Array, top: float, level: Callable) -> void:
	var over := on.orthogonal()
	if not Geometry2D.is_point_in_polygon(e - on * 0.5 + over * 0.5, poly):
		over = -over
	var f := e + on * RAIL_TAPER_LEN + over * RAIL_TAPER_IN
	if not stop_rail_clear(e, f, terrain_height(e.x, e.y)):
		return  # a lane crosses the island's end there (Rondo Dmowskiego)
	var y := top + (float(level.call(e)) if level.is_valid() else 0.0)
	_solid(&"platform", [Vector3(e.x, y - 0.5, e.y), Vector3(f.x, y - 0.5, f.y), Vector3(f.x, y + 1.1, f.y),
			Vector3(e.x, y - 0.5, e.y), Vector3(f.x, y + 1.1, f.y), Vector3(e.x, y + 1.1, e.y)], R2_TAPER)


## A stop's railing on its road side is as solid as it looks, so it keeps this far (m) from every line the
## traffic drives (a bus's half width and a hand): some mapped islands reach into the outer lane.
const STOP_RAIL_CLEAR := 1.6
const STOP_RAIL_STEP := 2.0
const STOP_LANE_CELL := 32.0
## The lanes' own lines by STOP_LANE_CELL cell, [from, to, deck group], made when the first stop asks: a mapped
## road width says little about where a ring's cars go.
var _stop_lanes := {}


## The parts of a stop's railing that stand clear of the traffic.
func _rail_beside_lanes(run: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var part := PackedVector2Array()
	for i in run.size() - 1:
		var steps := maxi(1, ceili(run[i].distance_to(run[i + 1]) / STOP_RAIL_STEP))
		var ends := PackedVector2Array([run[i]])
		var clear := stop_rail_clear(run[i], run[i + 1], terrain_height(run[i].x, run[i].y))
		if not clear:
			for s in range(1, steps):
				ends.append(run[i].lerp(run[i + 1], float(s) / steps))
		ends.append(run[i + 1])
		for k in ends.size() - 1:
			if clear or stop_rail_clear(ends[k], ends[k + 1], terrain_height(ends[k].x, ends[k].y)):
				if part.is_empty():
					part.append(ends[k])
				part.append(ends[k + 1])
			elif not part.is_empty():
				out.append(part)
				part = PackedVector2Array()
	if not part.is_empty():
		out.append(part)
	return out


## Whether a railing from a to b at height y keeps clear of the lanes on its level.
func stop_rail_clear(a: Vector2, b: Vector2, y: float) -> bool:
	if _stop_lanes.is_empty():
		_index_stop_lanes()
	for cell in _cells_of(Rect2(a, Vector2.ZERO).expand(b).grow(STOP_RAIL_CLEAR)):
		for l: Array in _stop_lanes.get(cell, []):
			var c := Geometry2D.get_closest_points_between_segments(a, b, l[0], l[1])
			if c[0].distance_to(c[1]) >= STOP_RAIL_CLEAR:
				continue
			var road := deck_height(l[2], c[1].x, c[1].y) if int(l[2]) >= 0 else _terrain_under_plate(c[1].x, c[1].y)
			if absf(road - y) < 2.5:  # not the street under a viaduct's stop
				return false
	return true


func _index_stop_lanes() -> void:
	var graph: Dictionary = index_data.get("graph", data.get("graph", {}))
	for e: Dictionary in graph.get("edges", []):
		if int(e.get("tn", -1)) >= 0:
			continue
		var p: Array = e["p"]
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			if a.is_equal_approx(b):
				continue
			var right := -a.direction_to(b).orthogonal()  # lane_graph.gd lane_offset counts to the right
			for k in int(e["n"]):
				var off := right * (float(e["o"]) + float(e["lw"]) * k)
				for cell in _cells_of(Rect2(a + off, Vector2.ZERO).expand(b + off)):
					if not _stop_lanes.has(cell):
						_stop_lanes[cell] = []
					(_stop_lanes[cell] as Array).append([a + off, b + off, int(e.get("dk", -1))])


func _cells_of(box: Rect2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(floori(box.position.y / STOP_LANE_CELL), floori(box.end.y / STOP_LANE_CELL) + 1):
		for x in range(floori(box.position.x / STOP_LANE_CELL), floori(box.end.x / STOP_LANE_CELL) + 1):
			out.append(Vector2i(x, z))
	return out


## A run of a polygon's outline moved `d` m into the polygon (each point along its segments' mean
## normal, turned to the inside).
func _inset_run(run: PackedVector2Array, poly: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	if run.size() < 2:
		return out
	for i in run.size():
		var t := Vector2.ZERO
		if i > 0:
			t += (run[i] - run[i - 1]).normalized()
		if i < run.size() - 1:
			t += (run[i + 1] - run[i]).normalized()
		var n := Vector2(-t.y, t.x).normalized()
		var mid := (run[maxi(i - 1, 0)] + run[mini(i + 1, run.size() - 1)]) * 0.5
		if Geometry2D.is_point_in_polygon(mid - n * 0.3, poly) and not Geometry2D.is_point_in_polygon(mid + n * 0.3, poly):
			n = -n
		out.append(run[i] + n * d)
	return out


## Where a platform's top is at (x, z) (its slab's height over the lowest ground of its outline +
## its 0.1 m top, as _build_platforms draws it), NAN off the platforms. The props on a platform
## (the mapped shelters, benches and bins: they stood sunk into the slab) and the stop kits
## (street_details.gd, first_scene.gd) stand on it.
@export_storage var _plat_index := {}
@export_storage var _plat_polys: Array[PackedVector2Array] = []
@export_storage var _plat_tops := PackedFloat32Array()
@export_storage var _plat_decks := PackedVector2Array()
@export_storage var _plat_profiles: Array[PackedFloat32Array] = []
@export_storage var _plat_parts := {}
@export_storage var _plat_ready := false


func platform_top(x: float, z: float, raised_only := false, group := -1) -> float:
	if not _plat_ready:
		_index_platforms()
	var p := Vector2(x, z)
	var best := NAN
	for k: int in _plat_index.get(Vector2i(floori(x / 16.0), floori(z / 16.0)), PackedInt32Array()):
		var deck := Vector2i(_plat_decks[k])
		if (raised_only and deck.x < 0) or (group >= 0 and deck.x != group):
			continue
		var inside := false
		for part: PackedVector2Array in _plat_parts.get(k, [_plat_polys[k]]):
			inside = inside or Geometry2D.is_point_in_polygon(p, part)
		if not inside:
			continue
		var top := _plat_tops[k] + (_deck_platform_level(deck, p) if deck.x >= 0 else _profile_level(_plat_profiles[k], p))
		if is_nan(best) or top > best:
			best = top
	return best


## A mapped shelter can sit at the stop position on the track. Pull it just inside the
## adjacent elevated island so its mesh and its box both have a foot on the slab.
func _shelter_on_platform(p: Vector2) -> Vector2:
	var cell := Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
	var best := 2.5
	var spot := p
	for z in range(-1, 2):
		for x in range(-1, 2):
			for k: int in _plat_index.get(cell + Vector2i(x, z), PackedInt32Array()):
				if _plat_decks[k].x < 0:
					continue
				var poly := _plat_polys[k]
				for i in poly.size():
					var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
					var dist := p.distance_to(q)
					if dist >= best:
						continue
					var inside := q + (q - p).normalized() * 0.8
					if Geometry2D.is_point_in_polygon(inside, poly):
						best = dist
						spot = inside
	return spot


## A corner this far (m) under the platform's usual ground is a stairwell or a pit, not its footing.
const PLATFORM_HOLE := 2.0
## Within PLATFORM_BRINK_REACH m of such a hole the ground counts as its slope from this far (m) off the usual.
const PLATFORM_BRINK := 0.2
const PLATFORM_BRINK_REACH := 8.0


## The ground a platform's slab stands on: the lowest under its outline, leaving out the corners that
## fall into a hole beside it. Ratusz Arsenał's islands touch the metro's stairwell (4.3 m deeper), and
## the plain minimum put both whole islands, with their canopies, under the street.
func _platform_ground(poly: PackedVector2Array, low: bool) -> float:
	var hs := PackedFloat32Array()
	for q in poly:
		hs.append(terrain_height(q.x, q.y))
	var sorted := hs.duplicate()
	sorted.sort()
	var usual := sorted[sorted.size() / 2]
	if not low:
		return sorted[0]  # a railway platform reaches down to its tracks
	var ground := usual
	for h in hs:
		if h > usual - PLATFORM_HOLE:
			ground = minf(ground, h)
	return ground


## A street stop's slab over its mapped height (0.3 m): the top is 0.32 m over the street and a car rolls onto it
## as over a kerb. The bumper meets what stands 0.4 m high (drive_through.gd LOW, less the shape's 4 cm margin);
## the rest is room for the bands painted on the slab and the street's slope under the car.
const STOP_SLAB := 0.02
## A street stop follows its street where a level slab would lie this far (m) deeper in the ground than at its lowest corner.
const PLATFORM_FIT := 0.2
## The metres between the folds of such a slab.
const PLATFORM_FOLD := 5.0


## How a low stop's top follows its street, over `ground`: [axis x, axis z, first fold's place along the axis,
## metres between folds, height at each fold...], empty for a level slab. A flat slab over the lowest corner lay
## up to 1.2 m under the pavement at its other end (Centrum, Trasa W-Z), and one leaning plane stood up to 1 m
## over a dip between the ends (Górczewska), with no wall on the road side: cars drove inside it. Between the
## folds the slab is flat; no point of it stands higher over the ground than the slab is tall.
func _platform_profile(poly: PackedVector2Array, ground: float) -> PackedFloat32Array:
	var a := 0
	var b := 0
	for i in poly.size():
		for j in range(i + 1, poly.size()):
			if poly[i].distance_squared_to(poly[j]) > poly[a].distance_squared_to(poly[b]):
				a = i
				b = j
	var axis := poly[a].direction_to(poly[b])
	var length := 0.0
	var from := INF
	for q in poly:
		from = minf(from, q.dot(axis))
	for q in poly:
		length = maxf(length, q.dot(axis) - from)
	var all := PackedVector2Array()  # (metres along the platform, ground)
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		var steps := maxi(1, ceili(p.distance_to(q) / 1.5))
		for s in steps:
			var spot := p.lerp(q, float(s) / steps)
			all.append(Vector2(spot.dot(axis) - from, terrain_height(spot.x, spot.y) - ground))
	# The ground that falls into a stairwell or a pit beside the stop isn't its footing, nor is the slope into it.
	var usual := PackedFloat32Array()
	var holes := PackedFloat32Array()
	for v in all:
		var near := PackedFloat32Array()
		for w in all:
			if absf(w.x - v.x) < 12.0:
				near.append(w.y)
		near.sort()
		usual.append(near[near.size() / 2])
		if v.y < usual[-1] - PLATFORM_HOLE:
			holes.append(v.x)
	var at := PackedVector2Array()
	for i in all.size():
		var brink := false
		for x in holes:
			brink = brink or absf(x - all[i].x) < PLATFORM_BRINK_REACH
		if absf(all[i].y - usual[i]) < (PLATFORM_BRINK if brink else PLATFORM_HOLE):
			at.append(all[i])
	var fits := true
	for v in at:
		fits = fits and v.y > -0.02 and v.y < PLATFORM_FIT
	if fits:
		return PackedFloat32Array()
	var folds := maxi(1, ceili(length / PLATFORM_FOLD))
	var step := length / folds
	var hs := PackedFloat32Array()
	for k in folds + 1:
		var low := INF
		var reach := step * 0.5
		while low == INF:
			for v in at:
				if absf(v.x - k * step) <= reach:
					low = minf(low, v.y)
			reach += step
		hs.append(low)
	# Each fold comes down until the pieces beside it are over no lower ground.
	for turn in 8:
		for v in at:
			var k := mini(int(v.x / step), folds - 1)
			var t := v.x / step - k
			var over := lerpf(hs[k], hs[k + 1], t) - v.y
			if over > 0.001:
				var share := (1.0 - t) * (1.0 - t) + t * t
				hs[k] -= over * (1.0 - t) / share
				hs[k + 1] -= over * t / share
	var out := PackedFloat32Array([axis.x, axis.y, from, step])
	out.append_array(hs)
	return out


func _profile_level(profile: PackedFloat32Array, p: Vector2) -> float:
	if profile.is_empty():
		return 0.0
	var at := clampf((p.x * profile[0] + p.y * profile[1] - profile[2]) / profile[3], 0.0, profile.size() - 5.0)
	var k := mini(int(at), profile.size() - 6)
	return lerpf(profile[4 + k], profile[5 + k], at - k)


## A run's points with one more wherever it crosses a fold of the slab.
func _profile_run(profile: PackedFloat32Array, run: PackedVector2Array) -> PackedVector2Array:
	if profile.is_empty() or run.size() < 2:
		return run
	var axis := Vector2(profile[0], profile[1])
	var out := PackedVector2Array([run[0]])
	for i in run.size() - 1:
		var from := (run[i].dot(axis) - profile[2]) / profile[3]
		var to := (run[i + 1].dot(axis) - profile[2]) / profile[3]
		var cuts := PackedFloat32Array()
		for k in range(floori(minf(from, to)) + 1, ceili(maxf(from, to))):
			cuts.append((k - from) / (to - from))
		cuts.sort()
		for t in cuts:
			out.append(run[i].lerp(run[i + 1], t))
		out.append(run[i + 1])
	return out


## The slab's outline cut along its folds, so that every piece is flat.
func _profile_parts(profile: PackedFloat32Array, poly: PackedVector2Array) -> Array[PackedVector2Array]:
	if profile.is_empty():
		return [poly]
	var axis := Vector2(profile[0], profile[1])
	var side := axis.orthogonal()
	var middle := poly[0].dot(side)
	var out: Array[PackedVector2Array] = []
	for k in profile.size() - 5:
		var lo := axis * (profile[2] + profile[3] * k - (1.0 if k == 0 else 0.0))
		var hi := axis * (profile[2] + profile[3] * (k + 1) + (1.0 if k == profile.size() - 6 else 0.0))
		var clip := PackedVector2Array([lo + side * (middle - 300.0), hi + side * (middle - 300.0),
				hi + side * (middle + 300.0), lo + side * (middle + 300.0)])
		out.append_array(Geometry2D.intersect_polygons(poly, clip))
	return out


func _plat_level(k: int) -> Callable:
	if _plat_profiles[k].is_empty():
		return Callable()
	return func(p: Vector2) -> float: return _profile_level(_plat_profiles[k], p)


func _index_platforms() -> void:
	_plat_index.clear()
	_plat_polys.clear()
	_plat_tops.clear()
	_plat_decks.clear()
	_plat_profiles.clear()
	_plat_parts.clear()
	# The whole map's platforms (a sector's file holds only its own, and this index is built once, by whichever
	# sector asks first: a platform of another sector would be missing for every later one; the index keeps them all).
	var whole := index_data if index_data.has("platforms") else data
	var ground_trams := _ground_stop_tracks(whole)
	var ground_roads := _platform_ground_roads(whole)
	for a in whole.get("platforms", []):
		var poly := _pts(a["p"])
		if poly.size() < 3:
			continue
		var low := float(a["h"]) < SOLID_PLATFORM
		var ground := _platform_ground(poly, low)
		var box := _poly_box(poly)
		var k := _plat_polys.size()
		var deck := _platform_deck(poly, a.has("tram"), ground_trams)
		var profile := _platform_profile(poly, ground) if deck.x < 0 and low else PackedFloat32Array()
		var top := float(a["h"]) + ((STOP_SLAB if deck.x < 0 else 0.0) if low else 0.1) + (ground if deck.x < 0 else 0.0)
		if deck.x < 0:
			var gaps := []
			for gap in _platform_road_gaps(poly, top, ground_roads, profile):
				gaps.append([_poly_box(gap), gap])
			if not gaps.is_empty():
				_plat_parts[k] = _cut_out(poly, gaps)
		_plat_polys.append(poly)
		_plat_decks.append(Vector2(deck))
		_plat_profiles.append(profile)
		_plat_tops.append(top)
		for cz in range(floori(box.position.y / 16.0), floori(box.end.y / 16.0) + 1):
			for cx in range(floori(box.position.x / 16.0), floori(box.end.x / 16.0) + 1):
				var key := Vector2i(cx, cz)
				var list: PackedInt32Array = _plat_index.get(key, PackedInt32Array())
				list.append(k)
				_plat_index[key] = list
	# Ready only once the index is full (TD-31: a reader on another thread never sees half of it).
	_plat_ready = true


## A cycle crossing's edge squares (P-11): their side in metres, a gap as long between them.
const CROSS_SQ := 0.4
## How far each row of squares lies from the crossing's middle (the red strip is 2.2 m wide).
const CROSS_EDGE := 1.1


## The Pałac Saski reel's 1930 (--era=1930, editor runs only, landmarks.gd `era`): the streets
## round Plac Piłsudskiego as grey-brown setts, with no lines, crossings or signals. Nothing changes
## in any other era (one int compare per strip).
const ERA_1930_STREETS := Rect2(-1150.0, -980.0, 500.0, 440.0)
const SETTS := Color("#5e5852")


func _era_1930_at(p: Vector2) -> bool:
	return Landmarks.era == 1930 and ERA_1930_STREETS.has_point(p)


## Cycle crossings in red across the road, and zebra stripes on pedestrian crossings.
func _build_crossings(st) -> void:
	var keep_bias := _drape_bias
	_layer = L_CYCLE
	_drape_bias = keep_bias - 0.02
	for p in data["paths"]:
		if Landmarks.era == 1930 and _era_1930_at(_pts(p["p"])[0]):
			continue
		if p["k"] == "cyclecross":
			_dk = int(p.get("dk", -1))
			_strip(st, _pts(p["p"]), 2.2, Y_MARK, COL["cycle"])
	_drape_bias = keep_bias
	_layer = L_MARK
	# Idea #9 (2026-11-02): Warsaw's cycle crossings (P-11) are edged by two rows of white
	# squares; a row of CROSS_SQ squares a gap apart down each side of the red strip.
	for p in data["paths"]:
		if Landmarks.era == 1930 and _era_1930_at(_pts(p["p"])[0]):
			continue
		if p["k"] != "cyclecross":
			continue
		_dk = int(p.get("dk", -1))
		var cpoly := _pts(p["p"])
		for i in cpoly.size() - 1:
			var a := cpoly[i]
			var seg := cpoly[i + 1] - a
			var length := seg.length()
			if length < CROSS_SQ:
				continue
			var dir := seg / length
			var side := Vector2(-dir.y, dir.x) * CROSS_EDGE
			var t := CROSS_SQ * 0.5
			while t < length - CROSS_SQ * 0.5:
				var c := a + dir * t
				for s in [side, -side]:
					_strip(st, PackedVector2Array([c + s - dir * CROSS_SQ * 0.5, c + s + dir * CROSS_SQ * 0.5]),
							CROSS_SQ, Y_MARK, COL["mark"], false)
				t += CROSS_SQ * 2.0
	var over := _zebra_index(data["paths"])
	for p in data["paths"]:
		if Landmarks.era == 1930 and _era_1930_at(_pts(p["p"])[0]):
			continue
		if p["k"] != "zebra":
			continue
		_dk = int(p.get("dk", -1))
		var poly := _pts(p["p"])
		# Road design (tools/road_design.py): a zebra may say how wide it is (`w`, 4-10 m in the
		# centre); the bars run 0.2 m short of each edge, at least the old 3.6 m (_zebra_bar).
		var bar := _zebra_bar(p)
		for i in poly.size() - 1:
			var a := poly[i]
			var seg := poly[i + 1] - a
			var length := seg.length()
			if length < 1.0:
				continue
			var dir := seg / length
			var t := 0.6
			while t < length - 0.4:
				var c := a + dir * t
				t += 1.0
				if _zebra_taken(over, p, c, dir, bar):
					continue
				_strip(st, PackedVector2Array([c - dir * 0.25, c + dir * 0.25]), bar, Y_MARK, COL["mark"], false)
	_dk = -1


## OSM draws some crossings twice, or one long walk through a junction over the short crossings at its
## arms, and the bars then lie over each other in a grid (Spiska, 2026-12-31; 78 pairs in the city).
## The shorter crossing is the real one: a longer one leaves its bars out where a shorter one lies.
const ZEBRA_CELL := 48.0
## A crossing this many times as long as two others that lie on it isn't drawn (_zebra_index).
const ZEBRA_LONG := 1.8


## The zebras by cell: {cell: [[a, b, half the bar's length, deck, length, the path], ...]}.
static func _zebra_index(paths: Array) -> Dictionary:
	var out := {}
	for p: Dictionary in paths:
		if p["k"] != "zebra":
			continue
		var flat: Array = p["p"]
		var whole := 0.0
		for i in range(0, flat.size() - 3, 2):
			whole += Vector2(flat[i], flat[i + 1]).distance_to(Vector2(flat[i + 2], flat[i + 3]))
		for i in range(0, flat.size() - 3, 2):
			var a := Vector2(flat[i], flat[i + 1])
			var b := Vector2(flat[i + 2], flat[i + 3])
			if a.distance_to(b) < 1.0:
				continue
			var row := [a, b, _zebra_bar(p) * 0.5, int(p.get("dk", -1)), whole, p, false]
			var box := Rect2(a, Vector2.ZERO).expand(b).grow(8.0)
			for cz in range(floori(box.position.y / ZEBRA_CELL), floori(box.end.y / ZEBRA_CELL) + 1):
				for cx in range(floori(box.position.x / ZEBRA_CELL), floori(box.end.x / ZEBRA_CELL) + 1):
					if not out.has(Vector2i(cx, cz)):
						out[Vector2i(cx, cz)] = []
					out[Vector2i(cx, cz)].append(row)
	# A walk that runs along the junction with two or more real crossings on it is no crossing itself.
	for cell: Vector2i in out:
		for row: Array in out[cell]:
			var on := []
			for other: Array in out[cell]:
				if other[3] == row[3] and row[4] > float(other[4]) * ZEBRA_LONG and not on.any(func(o: Dictionary) -> bool: return is_same(o, other[5])):
					var mid: Vector2 = (other[0] + other[1]) * 0.5
					if Geometry2D.get_closest_point_to_segment(mid, row[0], row[1]).distance_to(mid) < float(row[2]) + 1.5:
						on.append(other[5])
			if on.size() >= 2:
				row[6] = true
	return out


## Whether the bar of zebra `p` at `c` lies on a shorter zebra's bars (of two as long, the first counts).
static func _zebra_taken(index: Dictionary, p: Dictionary, c: Vector2, dir: Vector2, bar: float) -> bool:
	var rows: Array = index.get(Vector2i(floori(c.x / ZEBRA_CELL), floori(c.y / ZEBRA_CELL)), [])
	if rows.size() < 2:
		return false
	var whole := INF
	var mine := rows.size()
	for i in rows.size():
		if is_same(rows[i][5], p):
			if rows[i][6]:
				return true
			whole = rows[i][4]
			mine = i
			break
	var side := Vector2(-dir.y, dir.x) * (bar * 0.5 - 0.3)
	for i in rows.size():
		var row: Array = rows[i]
		if is_same(row[5], p) or row[6] or row[3] != int(p.get("dk", -1)) or row[4] > whole or (row[4] == whole and i > mine):
			continue
		var a: Vector2 = row[0]
		var along: Vector2 = row[1] - a
		var length := along.length()
		along /= length
		for q: Vector2 in [c, c + side, c - side]:
			var t := (q - a).dot(along)
			if t > 0.2 and t < length - 0.2 and absf((q - a).cross(along)) < float(row[2]):
				return true
	return false


## A zebra's bar length across the crossing: its `w` less 0.4 m, never under 3.6 m (TACTILE_WIDE).
## Road design's zebras say how wide they are (4-10 m); every other zebra's `w` is only the bake's
## footway default (bake_osm.py PATHS, 2.2 m), not the crossing's width. Reading it as one drew
## 2,021 of the map's 2,117 zebras with 2.0 m bars from #474 (2026-11-07) to 2026-11-26; Polish
## zebras are at least 4 m across (P-10). check_zebras holds it.
static func _zebra_bar(p: Dictionary) -> float:
	return maxf(TACTILE_WIDE, float(p.get("w", 0.0)) - 0.4)


## First-scene item 5 (2026-11-02): Warsaw's crossings end in a strip of yellow tactile paving
## on the pavement (and on the refuge islands) just past the kerb's granite top. Where a zebra's
## end lies within TACTILE_REACH of a kerb line (the bake's kerbs and the islands' rims, the
## index _index_raised keeps), a pad TACTILE_DEEP deep and as wide as the stripes is laid on the
## far side of that kerb, KERB_W out. Ends with no kerb near (a crossing over a footway, a deck)
## get none. Two triangles a pad in the flat mesh: +0 draw calls.
const TACTILE_DEEP := 0.6
const TACTILE_REACH := 2.6
const TACTILE_WIDE := 3.6
const TACTILE_COL := Color("#c6ad60")


func _build_tactile(st) -> void:
	if _kerb_segs.is_empty():
		_index_raised()
	_layer = L_TACTILE
	var over := _zebra_index(data["paths"])
	for p in data["paths"]:
		if p["k"] != "zebra" or int(p.get("dk", -1)) >= 0:
			continue
		var poly := _pts(p["p"])
		var n := poly.size()
		if n < 2 or poly[0].distance_to(poly[n - 1]) < 1.0:
			continue
		var wide := _zebra_bar(p)
		for e: Array in [[poly[0], poly[1]], [poly[n - 1], poly[n - 2]]]:
			var out: Vector2 = (e[0] - e[1]).normalized()
			if not _zebra_taken(over, p, e[0] - out * 0.6, out, wide):
				_tactile_pad(st, e[0], out, wide)
	_layer = L_GROUND


## The pad at a zebra's end `end`, `out` pointing off the carriageway: on the kerb line nearest
## the end along the zebra's line (from 1.5 m back inside to TACTILE_REACH beyond).
func _tactile_pad(st, end: Vector2, out: Vector2, wide: float = TACTILE_WIDE) -> void:
	var from := end - out * 1.5
	var to := end + out * TACTILE_REACH
	var best := INF
	var hit := Vector2.ZERO
	var c0 := Vector2i(floori(minf(from.x, to.x) / RAISE_CELL), floori(minf(from.y, to.y) / RAISE_CELL))
	var c1 := Vector2i(floori(maxf(from.x, to.x) / RAISE_CELL), floori(maxf(from.y, to.y) / RAISE_CELL))
	for cz in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			for id: int in _kerb_cells.get(Vector2i(cx, cz), PackedInt32Array()):
				var x: Variant = Geometry2D.segment_intersects_segment(from, to, _kerb_segs[id * 2], _kerb_segs[id * 2 + 1])
				if x != null and (x as Vector2).distance_to(end) < best:
					best = (x as Vector2).distance_to(end)
					hit = x
	if best == INF:
		return
	var a := hit + out * KERB_W
	var b := a + out * TACTILE_DEEP
	var mid := (a + b) * 0.5
	_strip(st, PackedVector2Array([a, b]), wide, Y_MARK + raise_at(mid.x, mid.y), TACTILE_COL, false)
	_lowered_kerb(st, hit, out, wide)


## First-scene item 5, lowered kerbs (2026-11-02): a crossing's kerb is dropped. A concrete wedge
## TACTILE_WIDE wide climbs from the road, RAMP_RUN before the kerb line, to the granite top, so
## the kerb's dark face is covered where the zebra meets it and the line of the kerb breaks. It
## lies in front of the face, flat on the granite to the tactile pad. Four triangles a pad in the
## flat mesh: +0 draw calls. Only where a pad is (a kerb line within TACTILE_REACH of the end).
const RAMP_RUN := 0.55
const RAMP_COL := Color("#aeaca5")


func _lowered_kerb(st, hit: Vector2, out: Vector2, wide: float = TACTILE_WIDE) -> void:
	var side := Vector2(-out.y, out.x) * (wide * 0.5)
	var foot := hit - out * RAMP_RUN
	var top := hit + out * KERB_W
	var keep := _layer
	_layer = L_GROUND
	_quad(st, Vector3(foot.x - side.x, Y_ROAD + 0.01, foot.y - side.y), Vector3(foot.x + side.x, Y_ROAD + 0.01, foot.y + side.y),
			Vector3(hit.x + side.x, KERB_UP + 0.01, hit.y + side.y), Vector3(hit.x - side.x, KERB_UP + 0.01, hit.y - side.y),
			Vector3.UP, RAMP_COL)
	_quad(st, Vector3(hit.x - side.x, KERB_UP + 0.01, hit.y - side.y), Vector3(hit.x + side.x, KERB_UP + 0.01, hit.y + side.y),
			Vector3(top.x + side.x, KERB_UP + 0.01, top.y + side.y), Vector3(top.x - side.x, KERB_UP + 0.01, top.y - side.y),
			Vector3.UP, RAMP_COL)
	_layer = keep


## Painted lines (tools/bake_roads.py), already cut where other roads cross: edge
## lines, lane lines (dashed), solid centre lines, stop lines, the bus lanes' wide
## line, cycle lanes (line and red surface), hatching stripes.
const MARK_STYLE := {
	"edge": [0.0, 0.2], "lane": [3.0, 0.22], "centre": [0.0, 0.2], "stop": [0.0, 0.5],
	"bus": [0.0, 0.3], "cycle": [0.0, 0.18], "stripe": [0.0, 0.45],
	"parking_bay": [0.0, 0.12],
}
## The strips the asphalt's wear is drawn on (F, 2026-12-23: the road looked flat), under the lines,
## tram beds and kerbs: a lane's two wheel tracks, and the gutter, which runs partly under the kerb.
const TRACK_W := 2.3
const GUTTER_W := 1.0
const WEAR_BIAS := 0.33
const WEAR_Y := Y_ROAD + 0.003
## The gutter's own depth, nearer than the track's: the two meet edge to edge (`_wear_strip`), and over the
## few millimetres two drapes differ there the gutter wins.
const GUTTER_BIAS := 0.335
const GUTTER_Y := Y_ROAD + 0.005
## The bus stops' paint (tools/bus_stops.py, 2026-11-07, from street photos at our stops): the
## white stop zigzag (P-17) in the kerb lane, a 0.22 m line (the real one is 0.12 m: too thin to read
## from the game's camera), and the yellow line on the kerb along
## the bus's length, laid at the footway's height.
const STOPZZ_W := 0.22
const STOPKERB_W := 0.22
const STOPKERB_COL := Color("#e8c22e")
## A car park's kerb seen from above (tools/centralna_ground.py, F 2026-12-03: the lots looked
## stuck on): a pale concrete line round the asphalt, open at the driveways.
const LOTKERB_W := 0.15
const LOTKERB_COL := Color("#aaa39e")


## Most Śląsko-Dąbrowski (bridges audit, 2026-11-07): its trams run in the middle of the one
## 13 m carriageway, and a solid line on each side keeps the two inner lanes for trams and (since
## 2009) buses; F's photo SD-5 shows those lines white. OpenStreetMap gives it 4 plain lanes, so
## the bake paints dashes over the rails; on this deck the lane lines are drawn solid instead, the
## centre line between the tracks is left out, and BUS is painted between each track's rails
## (`_build_slasko_bus`). Found from the carriageway's deck piece that starts at SD_A.
const SD_A := Vector2(72.7, -1835.4)
const SD_LINE := Color("#f4f1e8")   ## the tram-and-bus lane's solid line (COL["mark"])
const SD_BUS_STEP := 95.0           ## BUS every this many metres along each track
const SD_BUS_END := 45.0            ## and none this close to the bridge's ends


## The bridge's carriageway deck group, or -1 when the bake has no such deck.
func _slasko_group() -> int:
	for d: Dictionary in _decks:
		if d["k"] != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		if pts[0].distance_to(SD_A) < 2.0 and pts[0].distance_to(pts[pts.size() - 1]) > 400.0:
			return int(d["g"])
	return -1


## BUS between the rails of each tram track on Most Śląsko-Dąbrowski, facing the way it runs.
func _build_slasko_bus(st, group: int) -> void:
	if group < 0:
		return
	for t in data["trams"]:
		if int(t.get("dk", -1)) != group:
			continue
		var poly := _pts(t["p"])
		_dk = group
		var s := 0.0
		var total := 0.0
		for i in poly.size() - 1:
			total += poly[i].distance_to(poly[i + 1])
		var next := SD_BUS_END
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			var length := a.distance_to(b)
			while length > 0.01 and next <= s + length and next <= total - SD_BUS_END:
				var at := a.lerp(b, (next - s) / length)
				if _draws(at):
					_pixel_shape(st, BUS_TEXT, at, (b - a) / length, 0.12, 0.8, false)
				next += SD_BUS_STEP
			s += length
	_dk = -1


func _build_markings(st) -> void:
	var keep_bias := _drape_bias
	var slasko := _slasko_group()
	_note_gutters()
	for m in data.get("markings", []):
		var poly := _pts(m["p"])
		if Landmarks.era == 1930 and poly.size() > 0 and _era_1930_at(poly[0]):
			continue
		_dk = int(m.get("dk", -1))
		var kind: String = m["k"]
		if slasko >= 0 and _dk == slasko and (kind == "lane" or kind == "centre"):
			if kind == "lane":
				_layer = L_MARK
				_strip(st, poly, 0.2, Y_MARK, SD_LINE, false)
			continue
		if kind == "cyclefill":
			# Under the white lines: a touch lower in the depth order.
			_layer = L_CYCLE
			_drape_bias = keep_bias - 0.015
			_strip(st, poly, float(m.get("w", 1.4)), Y_MARK - 0.005, COL["cycle"], false)
			for i in range(1, poly.size() - 1):
				_bend_wedge(st, poly[i - 1], poly[i], poly[i + 1], float(m.get("w", 1.4)) * 0.5, Y_MARK - 0.005, COL["cycle"])
			_drape_bias = keep_bias
			continue
		if kind == "track" or kind == "gutter":
			_layer = L_TRACK if kind == "track" else L_GUTTER
			var track := kind == "track"
			var width := TRACK_W if track else GUTTER_W
			var y := WEAR_Y if track else GUTTER_Y
			if keep_bias >= 0.0:
				_drape_bias = WEAR_BIAS if track else GUTTER_BIAS
			var asphalt: Color = Color(m["tone"]) if m.has("tone") else COL["road"]
			if _dk >= 0 or _tn >= 0:
				_strip(st, poly, width, y, asphalt, false)  # a deck is asphalt from side to side
			else:
				_wear_strip(st, poly, width, y, asphalt, track)
			_drape_bias = keep_bias
			continue
		if kind == "road_joint":
			_layer = L_ROAD
			_strip(st, poly, float(m["w"]), Y_MARK - 0.006, Color("#646468"), false)
			continue
		_layer = L_MARK
		if kind == "stopzz":
			# One strip through the corners (extended), so the zigzag's points are closed.
			_strip(st, poly, STOPZZ_W, Y_MARK, COL["mark"], true)
			continue
		if kind == "stopkerb":
			_strip(st, poly, STOPKERB_W, KERB_UP + 0.012, STOPKERB_COL, false)
			continue
		if kind == "lotkerb":
			_strip(st, poly, LOTKERB_W, Y_MARK, LOTKERB_COL, true)
			continue
		var style: Array = MARK_STYLE.get(kind, [0.0, 0.2])
		if float(style[0]) > 0.0:
			_dashes(st, poly, 0.0, float(style[0]), 5.0, float(style[1]))
		else:
			_dashes(st, poly, 0.0, 1000000.0, 0.0, float(style[1]))
	_layer = L_MARK
	_build_slasko_bus(st, slasko)
	_dk = -1
	_build_pkin_bays(st)
	_layer = L_GROUND


## BUS and bike symbols painted on the road, from pixel shapes (the lanes' arrows are _road_arrow): rows of
## "#" (paint) and "." whose top row lies furthest along the direction of travel and
## whose columns run across the lane, left to right as the driver sees them.
const ARROW_T := [
	"..#..", ".###.", "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#..", "..#..",
]
const BIKE := [
	"....##..", "...#..#.", ".###....", "#..#.##.", "#..##..#", "#.#.#..#", ".#...##.",
]
## The sharrow's two chevrons (P-27), pointing the way of travel.
const CHEVRONS := [
	"..##..", ".#..#.", "#....#", "..##..", ".#..#.", "#....#",
]
const BUS_TEXT := [
	"###..#..#..###", "#..#.#..#.#...", "###..#..#..##.", "#..#.#..#....#", "###...##..###.",
]
const TAXI_TEXT := [
	"#####..###..#...#.###",
	"..#...#...#..#.#...#.",
	"..#...#####...#....#.",
	"..#...#...#..#.#...#.",
	"..#...#...#.#...#.###",
]


func _build_symbols(st) -> void:
	_layer = L_MARK
	for m in data.get("symbols", []):
		_dk = int(m.get("dk", -1))
		var at := Vector2(m["x"], m["z"])
		if Landmarks.era == 1930 and _era_1930_at(at):
			continue
		var d: Array = m["d"]
		var fwd := Vector2(d[0], d[1]).normalized()
		match String(m["k"]):
			"arrow":
				_road_arrow(st, String(m["t"]), at, fwd)
			"bike":
				_pixel_shape(st, BIKE, at, fwd, 0.16, 0.2, false)
				# Idea #9 (tools/bike_network.py): a contraflow street's bike has an arrow ahead
				# of it (the riders' way, against the cars), a sharrow (P-27) two chevrons.
				match String(m.get("on", "")):
					"contra":
						_pixel_shape(st, ARROW_T, at + fwd * 1.5, fwd, 0.16, 0.11, false)
					"sharrow":
						_pixel_shape(st, CHEVRONS, at + fwd * 1.4, fwd, 0.2, 0.2, false)
			"bus":
				_pixel_shape(st, BUS_TEXT, at, fwd, 0.19, 0.5, false)
			"taxi":
				_pixel_shape(st, TAXI_TEXT, at, fwd, 0.1, 0.22, false)
	_dk = -1
	_layer = L_GROUND


## A lane's arrow: the real Polish shape, a stem and solid heads drawn long for a low eye, 5 m along the road and at
## most 2.7 m across. The pixel arrows it replaces read as crosses and broken letters from behind the car (F,
## 2026-12-31). `ways` holds T (on), L, R and U (back to the left).
func _road_arrow(st, ways: String, at: Vector2, fwd: Vector2) -> void:
	for part in road_arrow_parts(ways):
		var c: Array[Vector3] = []
		for q: Vector2 in part:
			var g := at + Vector2(-fwd.y, fwd.x) * q.x + fwd * q.y
			c.append(Vector3(g.x, Y_MARK, g.y))
		if c.size() == 3:
			_tri(st, c[0], c[1], c[2], Vector3.UP, COL["mark"])
		else:
			_quad(st, c[0], c[1], c[2], c[3], Vector3.UP, COL["mark"])


## The arrow's pieces (3 or 4 corners each) in metres: x to the driver's right, y along the way of travel.
static func road_arrow_parts(ways: String) -> Array:
	const HALF := 0.15  # of a stem
	var on := ways.contains("T")
	var left := ways.contains("L")
	var right := ways.contains("R")
	var back := ways.contains("U")
	# The stem stands off the middle when all of the arrow lies to one side of it.
	var x := (0.45 if left or back else 0.0) - (0.45 if right else 0.0)
	var turn := -1.0 if on else 0.2  # where the side branches leave the stem
	var out := []
	var top := 0.8 if on else (1.9 if back else turn + 0.25)
	out.append([Vector2(x - HALF, -2.5), Vector2(x + HALF, -2.5), Vector2(x + HALF, top), Vector2(x - HALF, top)])
	if on:
		out.append([Vector2(x - 0.5, 0.8), Vector2(x + 0.5, 0.8), Vector2(x, 2.5)])
	for side: float in ([-1.0] if left else []) + ([1.0] if right else []):
		var neck := x + side * 0.7
		out.append([Vector2(x, turn - 0.3), Vector2(neck, turn + 0.7), Vector2(neck, turn + 1.3), Vector2(x, turn + 0.3)])
		out.append([Vector2(neck, turn + 0.1), Vector2(neck, turn + 1.9), Vector2(x + side * 1.5, turn + 1.1)])
	if back:
		var bar := 0.1 if on else 1.9
		var leg := x - 1.15
		out.append([Vector2(leg - HALF, bar - 0.5), Vector2(x, bar - 0.5), Vector2(x, bar), Vector2(leg - HALF, bar)])
		out.append([Vector2(leg - HALF, bar - 1.0), Vector2(leg + HALF, bar - 1.0), Vector2(leg + HALF, bar - 0.5), Vector2(leg - HALF, bar - 0.5)])
		out.append([Vector2(leg - 0.45, bar - 1.0), Vector2(leg + 0.45, bar - 1.0), Vector2(leg, bar - 2.5)])
	return out


## A pixel shape on the road centred on `at`, its top row towards `fwd`; cells `cw`
## wide (across the road) and `cl` long (along it); `mirror` flips it left to right.
func _pixel_shape(st, rows: Array, at: Vector2, fwd: Vector2, cw: float, cl: float, mirror: bool) -> void:
	var right := Vector2(-fwd.y, fwd.x)
	var h := rows.size()
	var w := String(rows[0]).length()
	for j in h:
		var row := String(rows[j])
		var i := 0
		while i < w:
			if row[i] != "#":
				i += 1
				continue
			# A run of paint in a row becomes one rectangle.
			var i1 := i
			while i1 + 1 < w and row[i1 + 1] == "#":
				i1 += 1
			var x0 := float(i) - w * 0.5
			var x1 := float(i1 + 1) - w * 0.5
			if mirror:
				var t := -x1
				x1 = -x0
				x0 = t
			var y0 := h * 0.5 - float(j + 1)
			var y1 := h * 0.5 - float(j)
			var c: Array[Vector2] = []
			for corner in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]:
				c.append(at + right * (corner.x * cw) + fwd * (corner.y * cl))
			_quad(st, Vector3(c[0].x, Y_MARK, c[0].y), Vector3(c[1].x, Y_MARK, c[1].y),
					Vector3(c[2].x, Y_MARK, c[2].y), Vector3(c[3].x, Y_MARK, c[3].y), Vector3.UP, COL["mark"])
			i = i1 + 1


func _dashes(st, poly: PackedVector2Array, offset: float, on: float, off: float, width: float) -> void:
	var phase := 0.0
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var seg := b - a
		var length := seg.length()
		if length < 0.01:
			continue
		var dir := seg / length
		var side := Vector2(-dir.y, dir.x)
		a += side * offset
		var t := -phase
		while t < length:
			var s0 := maxf(t, 0.0)
			var s1 := minf(t + on, length)
			if s1 > s0:
				var dash := PackedVector2Array([a + dir * s0, a + dir * s1])
				_strip(st, dash, width, Y_MARK, COL["mark"], false)
			t += on + off
		phase = fposmod(phase + length, on + off)


## Smooth roads loop 7 (F's ChatGPT target): where a tram track runs on its own bed
## (`trams[].bed`, metres along it, tools/road_smooth.py tram_beds) a 2.4 m band of gravel under
## it that the shader (ground.gdshader, layer 21) cuts into sleepers every 0.6 m. Same mesh and
## material: no new draw call.
func _build_tram_sleepers(st) -> void:
	_layer = L_SLEEPERS
	for t in data["trams"]:
		if not t.has("bed"):
			continue
		var poly := _pts(t["p"])
		_dk = int(t.get("dk", -1))
		for b in t["bed"]:
			# A stretch laid in grass has no sleepers to show: a strip of drier grass instead.
			for piece: Array in _track_pieces(_sub_poly(poly, float(b[0]), float(b[1]))):
				_layer = L_GREEN if piece[1] else L_SLEEPERS
				_strip(st, piece[0], TRAM_SLEEPER_W, Y_ROAD + 0.008, TRACK_GRASS if piece[1] else TRAM_GRAVEL, false)
	_dk = -1
	_layer = L_GROUND


## A run of track cut where it goes into grass and out of it: [points, green] each, to about a metre.
func _track_pieces(run: PackedVector2Array) -> Array:
	var out: Array = []
	if run.size() < 2:
		return out
	var piece := PackedVector2Array([run[0]])
	var was := green_track(run[0])
	for i in run.size() - 1:
		var steps := maxi(1, ceili(run[i].distance_to(run[i + 1])))
		for k in range(1, steps + 1):
			var p := run[i].lerp(run[i + 1], float(k) / steps)
			var now := green_track(p)
			if now != was:
				piece.append(p)
				out.append([piece, was])
				piece = PackedVector2Array([p])
				was = now
			elif k == steps:
				piece.append(p)
	if piece.size() >= 2:
		out.append([piece, was])
	return out


## Smooth roads loop 7: a road or a footway across a tram bed (`tram_xings`,
## tools/road_smooth.py tram_crossings): one mitred band over the bed and its sleepers, under the
## rails: the road's asphalt, or a footway's pale concrete panels (the road under the bed showed
## only its lines and kerbs, curving across the tracks).
func _build_tram_crossings(st) -> void:
	for x in data.get("tram_xings", []):
		# Round 4 (F): a road's opening through a median is one paved footprint (`foot`), flush,
		# its noses rounded over it (_build_tram_noses).
		# Asphalt like the carriageways it joins, so the opening reads as one flush road.
		if x.has("foot"):
			_layer = L_ROAD
			_fill_quad_fine(st, _pts(x["foot"]), Y_ROAD + 0.01, COL["road"])
			continue
		# A road keeps its asphalt across the tracks; a footway gets the pale panels.
		var road: bool = x.get("k", "") == "road"
		_layer = L_ROAD if road else L_TRAMBED
		var poly := _pts(x["p"])
		var ws := PackedFloat32Array()
		var cs := PackedFloat32Array()
		for i in poly.size():
			ws.append(float(x["w"]))
			cs.append(0.0)
		_band_var(st, poly, ws, cs, Y_ROAD + 0.01, COL["road"] if road else TRAM_XING)
	_axis = Vector2.ZERO
	_layer = L_GROUND


## Round 4: a four-cornered polygon in cells of about a metre, so it follows the ground like
## the bed's sleeper strips under it (one flat 12 m triangle sank under them mid-span).
func _fill_quad_fine(st, q: PackedVector2Array, y: float, col: Color) -> void:
	if q.size() != 4:
		_fill(st, q, y, col)
		return
	var nu := maxi(1, ceili(q[0].distance_to(q[1])))
	var nv := maxi(1, ceili(q[1].distance_to(q[2])))
	for i in nu:
		for j in nv:
			var u0 := float(i) / nu
			var u1 := float(i + 1) / nu
			var v0 := float(j) / nv
			var v1 := float(j + 1) / nv
			var a := _bilerp(q, u0, v0)
			var b := _bilerp(q, u1, v0)
			var c := _bilerp(q, u1, v1)
			var d := _bilerp(q, u0, v1)
			_fill(st, PackedVector2Array([a, b, c, d]), y, col)


func _bilerp(q: PackedVector2Array, u: float, v: float) -> Vector2:
	return q[0].lerp(q[1], u).lerp(q[3].lerp(q[2], u), v)


## Round 4 (F): the rounded ends of a tram median at a road's opening (`tram_noses`,
## tools/road_smooth.py shape_openings): gravel like the bed, over the opening's paving; their
## kerbs come with the kerbs.
func _build_tram_noses(st) -> void:
	_layer = L_GRAVEL
	for n in data.get("tram_noses", []):
		# in rings round the middle, so it follows the ground over the opening's paving
		var ring := _pts(n["p"])
		var mid := Vector2.ZERO
		for q in ring:
			mid += q
		mid /= maxf(1.0, ring.size())
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			for k in 4:
				var t0 := k / 4.0
				var t1 := (k + 1) / 4.0
				_fill(st, PackedVector2Array([mid.lerp(a, t0), mid.lerp(a, t1), mid.lerp(b, t1), mid.lerp(b, t0)]),
					Y_ROAD + 0.03, TRAM_BED)
	_layer = L_GROUND


## The part of a polyline from s0 to s1 metres along it.
func _sub_poly(poly: PackedVector2Array, s0: float, s1: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var s := 0.0
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var length := a.distance_to(b)
		if length > 0.0 and s + length >= s0 and s <= s1:
			var f0 := clampf((s0 - s) / length, 0.0, 1.0)
			var f1 := clampf((s1 - s) / length, 0.0, 1.0)
			if out.is_empty():
				out.append(a.lerp(b, f0))
			out.append(a.lerp(b, f1))
		s += length
	return out


func _build_trams(st) -> void:
	_layer = L_RAIL
	for t in data["trams"]:
		var poly := _pts(t["p"])
		_dk = int(t.get("dk", -1))
		for side in [-0.72, 0.72]:
			var rail := PackedVector2Array()
			for i in poly.size():
				var d: Vector2
				if i < poly.size() - 1:
					d = (poly[i + 1] - poly[i]).normalized()
				else:
					d = (poly[i] - poly[i - 1]).normalized()
				rail.append(poly[i] + Vector2(-d.y, d.x) * side)
			_strip(st, rail, TRAM_RAIL_W, Y_MARK + 0.005, TRAM_RAIL)
	_dk = -1


## Loop 3d-1: whether a wall at p stands in one of `lod2_open`'s boxes (a wall in a lane's
## corridor, tools/bake_structures.py open_lod2: LoD2 and, since loop 3d-1, OSM buildings).
func _open_wall(p: Vector2, open: Array) -> bool:
	for o: Array in open:
		if absf(p.x - float(o[0])) < float(o[2]) and absf(p.y - float(o[1])) < float(o[2]):
			return true
	return false


## The city objects plan, step 1: an OpenStreetMap building's solid class, the road-objects
## census's split (tools/road_objects.py `objects`): one of these kinds, or any outline under
## SMALL_AREA m², is a `small_building`; the rest are `building`s.
const SMALL_KINDS := ["roof", "steps", "column", "kiosk", "carport", "shed", "service", "toilets", "transformer_tower"]
const SMALL_AREA := 30.0
## Map outlines that are no house, so their walls stay plain (the building shader draws windows on the rest).
const PLAIN_KINDS := ["column", "steps", "roof", "carport", "elevator_housing", "transformer_tower", "ruins"]
const PILLAR_SIDE := 2.5  # m: a pillar of an arcade, mapped as a building of its own
const YARD_KINDS := ["outbuilding", "garage", "garages", "service", "shed", "farm_auxiliary", "guardhouse", "warehouse"]


static func building_class(bld: Dictionary, poly: PackedVector2Array) -> StringName:
	if str(bld.get("kind", "")) in SMALL_KINDS or absf(_poly_area(poly)) < SMALL_AREA:
		return &"small_building"
	return &"building"


func _build_buildings(st, keep: Array, marks) -> void:
	var list: Array = data["buildings"]
	var open: Array = data.get("lod2_open", [])
	var drawn: Array[int] = []
	for index in (keep if _has_lod2 else range(list.size())):
		var bld: Dictionary = list[int(index)]
		if (bld["p"] as Array).size() < 6 or bld.has("br") or bld.has("cutd"):
			continue  # a 3D-mapped bridge (the decks draw it), or left out under a deck (loop 3b)
		if bld.get("name", "") == "Baszta Prochowa" and not data.get("citywalls", []).is_empty():
			continue  # Already part of the Podwale curtain, including its collision.
		if not marks.keeps_building(bld):
			continue  # a landmark (landmarks.gd) stands here
		if float(bld["h"]) <= float(bld["mh"]):
			continue
		var use := str(bld.get("u", ""))
		if use == "part" or use == "none":
			continue  # researched: a piece of a bigger building, or nothing there (small_buildings.json)
		drawn.append(int(index))
	var bottoms := _part_bottoms(list, drawn, marks)
	var royal := _royal_segments()
	var walls: Array[OsmWall] = []
	var roofs: Array = []  # [outline, top y, bottom y, colour, UV2] of each flat roof
	for index in drawn:
		if _cancelled():
			return
		var bld: Dictionary = list[index]
		var poly := _pts(bld["p"])
		var h := float(bld["h"])
		var mh := float(bottoms.get(index, bld["mh"]))
		if mh < 0.0:
			continue  # a tiny floating bit (_part_bottoms)
		var cls := building_class(bld, poly)
		var ground := INF
		for q in poly:
			ground = minf(ground, terrain_height(q.x, q.y))
		if bld.has("pil"):
			# Loop 3b: a viaduct's mapped pillar, fitted to the slab it carries.
			h = float(bld["cut"]) - ground
		elif bld.has("cut"):
			# Loop 3b: under a deck, cut to the slab's bottom - 0.5 m (tools/bake_structures.py).
			h = minf(h, float(bld["cut"]) - ground)
		var hsh := absi(int(poly[0].x * 73.0 + poly[0].y * 31.0))
		var use := str(bld.get("u", ""))
		if use != "" and SmallBuildings.draws(use) and not bld.has("pil") and not bld.has("cut") and mh < 0.5:
			# Thin towers (F, 2026-11-07): a researched small building drawn as what it is.
			var stand := SmallBuildings.stand(self, use, poly, ground, h, bld)
			h = stand.y
			SmallBuildings.build(self, st, use, poly, stand.x, h, hsh, bld)
			SmallBuildings.footing(self, st, use, poly, stand.x)
			if SmallBuildings.solid(use):
				for i in poly.size():
					var a := poly[i]
					var b := poly[(i + 1) % poly.size()]
					if not _open_wall((a + b) * 0.5, open):
						var g1 := stand.x + minf(5.0, h)
						_solid(&"small_building", [Vector3(a.x, ground - 1.0, a.y), Vector3(b.x, ground - 1.0, b.y),
								Vector3(b.x, g1, b.y), Vector3(a.x, ground - 1.0, a.y), Vector3(b.x, g1, b.y),
								Vector3(a.x, g1, a.y)], {"same": true, "h": h})
			continue
		var glass := h > 55.0
		var wall := _tall_wall_colour(bld["c"], hsh) if glass \
				else _osm_colour(bld["c"], Color(FACADES[hsh % FACADES.size()]))
		var roof := _osm_colour(bld["rc"], Color(ROOFS[hsh % ROOFS.size()]))
		if glass and str(bld["rc"]) == "":
			roof = _osm_colour(bld["c"], Color(TALL_COLOUR_TINTS[hsh % TALL_COLOUR_TINTS.size()])).darkened(0.25)
		# Alpha tells the building shader which window pattern to draw.
		wall.a = 0.5 if glass else 1.0
		_uv2 = Vector2(fposmod(hsh * 0.6180339887, 1.0), h)
		var plan := HouseTypes.outline_bounds(poly)
		var skin: Dictionary = marks.skin_at(plan)
		var pitched := {}
		var type := 0
		var roles := ""
		if not skin.is_empty():
			wall = skin["wall"]
			roof = skin["roof"]
			_uv2.x = skin["mode"]
		elif not glass and not _historic(plan.get_center(), 0.0):
			var mid := plan.get_center()
			var record := HouseTypes.wall_record(HouseTypes.district_at(mid), poly)
			roles = record[0]
			if not roles.is_empty() and (mh >= 1.0 or not use.is_empty() or bld.has("cut") or bld.has("pil") \
					or _osm_kept_look(bld, poly, mid, hsh)):
				roles = ""
			type = _osm_house_type(bld, poly, h, mid, hsh, marks, roles, bool(record[1]))
			if type == HouseTypes.MODERN_GLASS_OFFICE:
				roles = ""  # a verified glass office keeps its own facade on every wall
			_uv2.x = HouseTypes.encode(type, _uv2.x)
			if type == 0 and (str(bld["kind"]) in PLAIN_KINDS or maxf(plan.size.x, plan.size.y) < PILLAR_SIDE):
				_uv2.x = float(Landmarks.M_STONE)  # a pillar or a flight of steps: no windows and no shop paint
			elif type == 0 and str(bld["kind"]) in YARD_KINDS:
				_uv2.x = HouseTypes.encode(HouseTypes.ROWS, _uv2.x)  # the plain low house: no shops in a yard
			if _osm_house_colour.a > 0.0:
				wall = _osm_house_colour
			if not bld.has("pil") and not bld.has("cut") and mh < 1.0:
				pitched = OsmRoofs.mapped(poly, h, str(bld["kind"]))
		# RF4: a small low house gets a pitched roof in its district's material (the walls stop
		# at the eave, the ridge stands where the flat lid did).
		var rise := float(pitched.get("rise", 0.0))
		var wall_h := h - rise
		if rise > 0.0:
			_uv2.y = wall_h
			if str(bld["rc"]) == "":
				roof = _district_roof(plan.get_center(), hsh, str(bld["kind"]), royal)
		if skin.is_empty() and not glass and _nowy_swiat(plan.get_center()):
			wall = Color(NOWY_PASTELS[(hsh / 7) % NOWY_PASTELS.size()]).lerp(wall, 0.25)
		elif skin.is_empty() and not glass and not _tamka_look(bld, poly, plan.get_center(), hsh).is_empty():
			wall = _tamka_look(bld, poly, plan.get_center(), hsh)["plaster"]
		elif skin.is_empty() and not glass and _powisle_house(bld, poly, plan.get_center()):
			wall = Color(POWISLE_PASTELS[(hsh / 7) % POWISLE_PASTELS.size()]).lerp(wall, 0.25)

		var wall_style := _uv2
		if glass and skin.is_empty():
			# The seeded glass keeps its optical treatment. These offsets carry the
			# schedule for explicitly mapped homes, hotels and service parts.
			match str(bld["kind"]):
				"apartments", "residential":
					wall_style.x = -1.0 - _uv2.x
				"hotel":
					wall_style.x = -2.0 - _uv2.x
				"service":
					wall_style.x = -3.0 - _uv2.x
		var run := 0.0
		var levels := {}
		if mh < 0.5:  # its floors count from the pavement in front of each side (_stand_lod2)
			var feet: Array[PackedVector2Array] = []
			for i in poly.size():
				var side := (poly[(i + 1) % poly.size()] - poly[i]).normalized()
				feet.append(PackedVector2Array([poly[i], poly[(i + 1) % poly.size()], Vector2(side.y, -side.x)]))
			levels = _pavement_levels(feet)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var edge := b - a
			var length := edge.length()
			if length < 0.05:
				continue
			# Polygons are counter-clockwise in x/z, so the outward normal is to the right.
			var n := Vector3(edge.y, 0.0, -edge.x).normalized()
			var bottom := ground + mh - (0.4 if mh < 0.5 else 0.0)
			var p0 := Vector3(a.x, bottom, a.y)
			var p1 := Vector3(b.x, bottom, b.y)
			var p2 := Vector3(b.x, ground + wall_h, b.y)
			var p3 := Vector3(a.x, ground + wall_h, a.y)
			var base_col := wall.darkened(0.12) if mh < 1.0 else wall
			var level := float(levels.get(_facing(Vector2(n.x, n.z)), ground))
			if absf(level - ground) > STAND_MAX:
				level = ground
			var u0 := Vector2(run, bottom - level if mh < 0.5 else mh)
			var u2 := Vector2(run + length, ground + wall_h - level)
			# Drawn after every building's walls are known (_emit_osm_walls): a wall in the plane
			# of a taller part's wall leaves that stretch to it (PT-82, the flicker by Kemal's).
			var face := OsmWall.new(a, b, n, p0.y, p2.y, base_col, wall, u0, u2, wall_style - Vector2(0.0, level - ground))
			if not roles.is_empty():
				face.uv2.x = FacadeKit.district_wall_style(int(roles[i]), face.uv2.x)
			var bay := HouseTypes.bay_width(face.uv2.x)
			if bay > 0.0:
				var fit := _bay_fit(run, length, bay)
				face.uv_lo.x = fit.x
				face.uv_hi.x = fit.x + length * fit.y
				if mh < 0.5 and length >= 4.0:
					_note_sign_line((a + b) * 0.5, Vector2(n.x, n.z), length, level, face.uv2.x)
				if mh < 0.5 and length >= 4.0 and not st.none and _faces_road((a + b) * 0.5, Vector2(n.x, n.z)):
					var extra := HouseEntrances.wall(a, edge / length, length, Vector2(n.x, n.z), level, fit, face.uv2.x,
							ground + wall_h, terrain_height)
					var keep_uv2 := _uv2
					_emit_roof_dress(st, {"pos": PackedVector3Array(extra["pos"]), "nrm": extra["nrm"], "col": extra["col"]})
					_uv2 = keep_uv2
			walls.append(face)
			run += length
			if mh < 2.0 and not _open_wall((a + b) * 0.5, open):
				var g0 := ground - 1.0
				# Loop 3b: never over the building's own top (a viaduct's pillar ends under its slab).
				var g1 := ground + minf(5.0, h)
				_solid(cls, [Vector3(a.x, g0, a.y), Vector3(b.x, g0, b.y), Vector3(b.x, g1, b.y),
						Vector3(a.x, g0, a.y), Vector3(b.x, g1, b.y), Vector3(a.x, g1, a.y)], {"same": true, "h": wall_h})
		if rise > 0.0:
			_pitched_gables(st, pitched, ground + wall_h, wall_h, wall, poly, roles)
		_uv2 = Vector2(_uv2.x, -1.0)
		if rise > 0.0:
			_pitched_roof_slopes(st, pitched, ground + wall_h, roof)
		else:
			# Drawn after every roof is known (_emit_osm_roofs): one at another's height sinks under it.
			roofs.append([poly, ground + h, ground + mh, roof, _uv2])
			if not roles.is_empty() and not st.none:
				(roofs[-1] as Array).append_array([roles, wall, HouseTypes.rhythm(type) == HouseTypes.RHYTHM_TENEMENT])
		_roof_polygon(poly, ground + h, roof, wall)
	_emit_osm_walls(st, walls)
	_emit_osm_roofs(st, roofs)
	_uv2 = Vector2.ZERO


## One OpenStreetMap building's wall, kept until every building's walls are known: edge a to b
## (map x/z), outward normal, bottom and top (world y), the colours at the bottom and the top, the
## UV at the bottom-left and the top-right corners (run along the outline, height in the building)
## and the building's UV2 (its window pattern).
class OsmWall:
	var a: Vector2
	var b: Vector2
	var n: Vector3
	var lo: float
	var hi: float
	var base_col: Color
	var col: Color
	var uv_lo: Vector2
	var uv_hi: Vector2
	var uv2: Vector2
	## Its place in the drawing order (the last tie-break of `wins`).
	var id := 0
	## SHARED_PLANE's, for `wins` (a tie in height within it is a tie).
	const TIE := 0.02

	func _init(a_: Vector2, b_: Vector2, n_: Vector3, lo_: float, hi_: float, base_col_: Color, col_: Color,
			uv_lo_: Vector2, uv_hi_: Vector2, uv2_: Vector2) -> void:
		a = a_
		b = b_
		n = n_
		lo = lo_
		hi = hi_
		base_col = base_col_
		col = col_
		uv_lo = uv_lo_
		uv_hi = uv_hi_
		uv2 = uv2_

	## Whether this wall keeps its face where it meets `o` in one plane: the taller top wins, then
	## the lower bottom, then the place (never an index: a sector numbers its buildings its own way).
	func wins(o: OsmWall) -> bool:
		if absf(hi - o.hi) > TIE:
			return hi > o.hi
		if absf(lo - o.lo) > TIE:
			return lo < o.lo
		var m := (a + b) * 0.5
		var om := (o.a + o.b) * 0.5
		if not is_equal_approx(m.x, om.x):
			return m.x < om.x
		if not is_equal_approx(m.y, om.y):
			return m.y < om.y
		var l := a.distance_squared_to(b)
		var ol := o.a.distance_squared_to(o.b)
		if not is_equal_approx(l, ol):
			return l > ol
		# One outline mapped twice (a part and its copy): the exact heights, then the drawing order
		# (the sector's list keeps the map's order of buildings).
		if hi != o.hi:
			return hi > o.hi
		if lo != o.lo:
			return lo < o.lo
		return id < o.id


## PT-82 (F 2026-12-03, the flicker by KEBAB U KEMALA): OpenStreetMap maps a stepped block as
## parts that each stand from the ground (a 7.6, a 14.2 and a 20.8 m part with one street front),
## so their fronts lay in one plane and the depth test picked a winner per pixel, a different one
## every frame: windows blinked in and out. A wall within SHARED_PLANE of another drawn wall's
## plane, facing the same way, gives the stretch they share (along the edge and in height) to the
## one that `wins`, and draws only the rest. A wall nobody shares is drawn exactly as before.
## Back-to-back walls (party walls) are left alone: they face away from each other and stand
## inside the block. tools/check_city_zfight.gd guards it on the built sectors.
const SHARED_PLANE := 0.02
const SHARED_FACING := 0.9995
const SHARED_CELL := 16.0
## Shared stretches thinner than this are left alone (a stacked part's bottom 2 cm in its base's top
## still counts: 1 mm).
const SHARED_SLIVER := 0.001
## check_city_zfight.gd's record of what `_emit_osm_walls` and `_emit_osm_roofs` drew, when
## `log_osm_faces` is set: walls as [a, b, outward normal (x/z), bottom, top], roofs as [outline, y].
var log_osm_faces := false
## Off only for check_city_zfight.gd's `--old` (every wall and roof drawn whole, as before PT-82),
## which proves the check still catches the flicker.
var share_osm_planes := true
var osm_wall_log: Array = []
var osm_roof_log: Array = []


func _emit_osm_walls(st, walls: Array[OsmWall]) -> void:
	var grid := {}
	for k in walls.size():
		var w := walls[k]
		w.id = k
		var box := Rect2(w.a, Vector2.ZERO).expand(w.b)
		for ix in range(floori(box.position.x / SHARED_CELL), floori(box.end.x / SHARED_CELL) + 1):
			for iz in range(floori(box.position.y / SHARED_CELL), floori(box.end.y / SHARED_CELL) + 1):
				var key := Vector2i(ix, iz)
				if not grid.has(key):
					grid[key] = []
				(grid[key] as Array).append(k)
	for k in walls.size():
		var w := walls[k]
		var edge := w.b - w.a
		var length := edge.length()
		var dir := edge / length
		var nn := Vector2(w.n.x, w.n.z)
		# Covered rectangles on this wall: [s0, s1] along it (metres from a), [y0, y1] in height.
		var covers: Array[Rect2] = []
		var seen := {}
		var box := Rect2(w.a, Vector2.ZERO).expand(w.b)
		for ix in range(floori(box.position.x / SHARED_CELL), floori(box.end.x / SHARED_CELL) + 1):
			for iz in range(floori(box.position.y / SHARED_CELL), floori(box.end.y / SHARED_CELL) + 1):
				for j: int in grid.get(Vector2i(ix, iz), []):
					if j == k or seen.has(j):
						continue
					seen[j] = true
					var o := walls[j]
					if nn.dot(Vector2(o.n.x, o.n.z)) < SHARED_FACING:
						continue
					if absf((o.a - w.a).dot(nn)) > SHARED_PLANE or absf((o.b - w.a).dot(nn)) > SHARED_PLANE:
						continue
					if not o.wins(w):
						continue
					var s0 := clampf(minf((o.a - w.a).dot(dir), (o.b - w.a).dot(dir)), 0.0, length)
					var s1 := clampf(maxf((o.a - w.a).dot(dir), (o.b - w.a).dot(dir)), 0.0, length)
					var y0 := maxf(w.lo, o.lo)
					var y1 := minf(w.hi, o.hi)
					if s1 - s0 > SHARED_SLIVER and y1 - y0 > SHARED_SLIVER:
						covers.append(Rect2(s0, y0, s1 - s0, y1 - y0))
		if covers.is_empty() or not share_osm_planes:
			_osm_wall_piece(st, w, length, 0.0, length, w.lo, w.hi)
			continue
		var cuts: Array[float] = [0.0, length]
		for c in covers:
			cuts.append(c.position.x)
			cuts.append(c.end.x)
		cuts.sort()
		for i in cuts.size() - 1:
			var s0 := cuts[i]
			var s1 := cuts[i + 1]
			if s1 - s0 <= SHARED_SLIVER:
				continue
			var mid := (s0 + s1) * 0.5
			# The free heights in this stretch: [lo, hi] less every cover that spans it.
			var free: Array[Vector2] = [Vector2(w.lo, w.hi)]
			for c in covers:
				if c.position.x > mid or c.end.x < mid:
					continue
				var left: Array[Vector2] = []
				for f in free:
					if c.position.y > f.x:
						left.append(Vector2(f.x, minf(f.y, c.position.y)))
					if c.end.y < f.y:
						left.append(Vector2(maxf(f.x, c.end.y), f.y))
				free = left
			for f in free:
				if f.y - f.x > SHARED_SLIVER:
					_osm_wall_piece(st, w, length, s0, s1, f.x, f.y)


## PT-82's roofs: parts mapped at one height whose outlines overlap (Kemal's block: three 20.8 m
## parts on one lower floor) laid their flat roofs in one plane, the same flicker seen from above.
## Roofs go highest first (then the lower bottom, then the place); each keeps its height unless a
## roof before it that it overlaps is drawn within SHARED_PLANE of it, and then sinks ROOF_SINK m
## at a time until none is, so no two overlapping roofs share a plane. The walls still reach the
## height, so a sunk roof's edge reads as a lip of a few cm. The roof grid keeps the true height (`_roof_polygon`).
const ROOF_SINK := 0.05
## The most steps a roof sinks (a pile of parts mapped at one height is never this deep).
const ROOF_STEPS := 12


func _emit_osm_roofs(st, roofs: Array) -> void:
	var order := range(roofs.size())
	order.sort_custom(func(i: int, j: int) -> bool:
		var a: Array = roofs[i]
		var b: Array = roofs[j]
		if float(a[1]) != float(b[1]):
			return float(a[1]) > float(b[1])
		if float(a[2]) != float(b[2]):
			return float(a[2]) < float(b[2])
		var ca := _poly_box(a[0]).get_center()
		var cb := _poly_box(b[0]).get_center()
		if ca.x != cb.x:
			return ca.x < cb.x
		if ca.y != cb.y:
			return ca.y < cb.y
		return i < j)
	var grid := {}
	var top := {}  # roof index -> the height it is drawn at
	for i: int in order:
		var r: Array = roofs[i]
		var poly: PackedVector2Array = r[0]
		var y := float(r[1])
		var box := _poly_box(poly)
		var cells: Array[Vector2i] = []
		for ix in range(floori(box.position.x / SHARED_CELL), floori(box.end.x / SHARED_CELL) + 1):
			for iz in range(floori(box.position.y / SHARED_CELL), floori(box.end.y / SHARED_CELL) + 1):
				cells.append(Vector2i(ix, iz))
		# The heights already taken over this outline by roofs drawn before it (higher, or first).
		var taken: Array[float] = []
		var seen := {}
		for c in cells:
			for j: int in grid.get(c, []):
				if seen.has(j):
					continue
				seen[j] = true
				var tj := float(top[j])
				if tj > y + SHARED_PLANE or tj < y - ROOF_SINK * ROOF_STEPS - SHARED_PLANE:
					continue
				if not _poly_box(roofs[j][0]).intersects(box):
					continue
				var area := 0.0
				for piece in Geometry2D.intersect_polygons(poly, roofs[j][0]):
					area += absf(_poly_area(piece))
				if area > ROOF_OVERLAP:
					taken.append(tj)
		var k := 0
		while share_osm_planes and k < ROOF_STEPS and taken.any(func(t: float) -> bool: return absf(t - (y - ROOF_SINK * k)) <= SHARED_PLANE):
			k += 1
		top[i] = y - ROOF_SINK * k
		for c in cells:
			if not grid.has(c):
				grid[c] = []
			(grid[c] as Array).append(i)
	for i in roofs.size():
		var r: Array = roofs[i]
		_uv2 = r[4]
		if log_osm_faces:
			osm_roof_log.append([r[0], float(top[i])])
		_fill(st, r[0], float(top[i]), r[3])
		if r.size() > 5:
			_emit_roof_dress(st, RoofDress.district_flat(r[0], r[5], float(top[i]), r[6], r[7]))

## Overlap (m^2) under which two roofs at one height are not counted as sharing it (MeshProbe's ZFIGHT_AREA).
const ROOF_OVERLAP := 0.01


## The piece [s0, s1] x [y0, y1] of an OsmWall, colours and UVs taken where it lies on the whole
## wall (the whole wall gives exactly the two triangles it always had).
func _osm_wall_piece(st, w: OsmWall, length: float, s0: float, s1: float, y0: float, y1: float) -> void:
	var dir := (w.b - w.a) / length
	var qa := w.a if s0 == 0.0 else w.a + dir * s0
	var qb := w.b if s1 == length else w.a + dir * s1
	var t0 := (y0 - w.lo) / maxf(w.hi - w.lo, 0.001)
	var t1 := (y1 - w.lo) / maxf(w.hi - w.lo, 0.001)
	var c0 := w.base_col if y0 == w.lo else w.base_col.lerp(w.col, t0)
	var c1 := w.col if y1 == w.hi else w.base_col.lerp(w.col, t1)
	var ua := lerpf(w.uv_lo.x, w.uv_hi.x, s0 / length)
	var ub := lerpf(w.uv_lo.x, w.uv_hi.x, s1 / length)
	var v0 := w.uv_lo.y if y0 == w.lo else lerpf(w.uv_lo.y, w.uv_hi.y, t0)
	var v1 := w.uv_hi.y if y1 == w.hi else lerpf(w.uv_lo.y, w.uv_hi.y, t1)
	var p0 := Vector3(qa.x, y0, qa.y)
	var p1 := Vector3(qb.x, y0, qb.y)
	var p2 := Vector3(qb.x, y1, qb.y)
	var p3 := Vector3(qa.x, y1, qa.y)
	_uv2 = w.uv2
	if log_osm_faces:
		osm_wall_log.append([qa, qb, Vector2(w.n.x, w.n.z), y0, y1])
	_tri_shaded(st, p0, p1, p2, w.n, c0, c0, c1, Vector2(ua, v0), Vector2(ub, v0), Vector2(ub, v1))
	_tri_shaded(st, p0, p2, p3, w.n, c0, c1, c1, Vector2(ua, v0), Vector2(ub, v1), Vector2(ua, v1))


## RF4: the gable ends of an OsmRoofs.shape standing on the eave at `eave` (wall triangles, so
## they take the building's windows' pattern and the wall colour; `_uv2` is still the wall's).
func _pitched_gables(st, pitched: Dictionary, eave: float, wall_h: float, wall: Color,
		poly: PackedVector2Array, roles: String) -> void:
	var style := _uv2
	for t: Array in pitched["gables"]:
		var a: Vector3 = t[0] + Vector3(0.0, eave, 0.0)
		var b: Vector3 = t[1] + Vector3(0.0, eave, 0.0)
		var c: Vector3 = t[2] + Vector3(0.0, eave, 0.0)
		var n := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()  # outward: to the right of a to b
		_uv2 = style
		if not roles.is_empty():
			var role := HouseTypes.edge_role(poly, roles, Vector2(a.x + b.x, a.z + b.z) * 0.5, Vector2(n.x, n.z))
			_uv2.x = FacadeKit.district_wall_style(role, style.x)
		_tri_shaded(st, a, b, c, n, wall, wall, wall, Vector2(a.x + a.z, wall_h + t[0].y), Vector2(b.x + b.z, wall_h + t[1].y),
				Vector2(c.x + c.z, wall_h + t[2].y))
	_uv2 = style


## RF4: the roof slopes of an OsmRoofs.shape (the roof branch of the building shader, UV2.y < 0).
func _pitched_roof_slopes(st, pitched: Dictionary, eave: float, roof: Color) -> void:
	for t: Array in pitched["roof"]:
		var a: Vector3 = t[0] + Vector3(0.0, eave, 0.0)
		var b: Vector3 = t[1] + Vector3(0.0, eave, 0.0)
		var c: Vector3 = t[2] + Vector3(0.0, eave, 0.0)
		var n := (b - a).cross(c - a)
		if n.length() < 0.001:
			continue
		n = n.normalized()
		if n.y < 0.0:
			n = -n
		_tri(st, a, b, c, n, roof)


## RF4: a pitched roof's colour by district where OpenStreetMap has none: the Royal Route's
## palaces under copper (green with age) or red sheet metal, MDM's blocks under dark red sheet,
## small houses under ceramic tile, the rest under painted sheet in grey or red-brown.
func _district_roof(at: Vector2, hsh: int, kind: String, royal: Array) -> Color:
	var pick := fposmod(hsh * 0.6180339887, 1.0)
	var jitter := 0.92 + 0.16 * fposmod(hsh * 0.3819660113, 1.0)
	var col: Color
	if _on_royal_route(at.x, at.y, royal):
		col = Color(PATINA) if pick < 0.55 else Color(RED_SHEET)
	elif at.distance_to(Landmarks.MDM_SQUARE) < MDM_REACH:
		col = Color(RED_SHEET).darkened(0.1)
	elif kind == "house" or kind == "detached" or kind == "semidetached_house" or kind == "terrace":
		col = Color(TILE_RED)
	elif pick < 0.4:
		col = Color(TILE_RED)
	elif pick < 0.7:
		col = Color(RED_SHEET)
	else:
		col = Color(ROOFS[hsh % ROOFS.size()])
	return Color(col.r * jitter, col.g * jitter, col.b * jitter, 1.0)


## Loop 1: OpenStreetMap building parts that would float. A part is drawn from its
## min_height up; where the parts under it are not mapped (Varso 2's 80-90 m top hung over
## nothing, a "broken lamp post" from the south-west), it hangs in the air. A part that
## starts FLOAT_MIN or more up (lower ones are real: canopies, passages, pilotis) and rests on something under less than half of its
## footprint (another drawn part reaching to within FLOAT_GAP of its bottom, or, within
## FLOAT_SLACK, a LoD2 building or a landmark: those outlines differ a little from
## OpenStreetMap's) is lowered to the highest roof below it that carries at least half of
## it, or to the ground; a tiny one (under FLOAT_TINY m2: a mast's or a sign's bits, the
## spire of a tower that stands off the map) is left out instead. Lowest parts first, so a
## part resting on a left-out one is judged without it. Returns index -> new bottom in
## metres (-1: left out); `floating_parts` / `floating_to_ground` / `floating_dropped` count.
const FLOAT_MIN := 10.0
const FLOAT_GAP := 3.0
const FLOAT_SLACK := 2.5
const FLOAT_TINY := 12.0
const FLOAT_CELL := 32.0
var floating_parts := 0
var floating_to_ground := 0
var floating_dropped := 0


func _part_bottoms(list: Array, drawn: Array[int], marks) -> Dictionary:
	var out := {}
	var polys := {}
	var boxes := {}
	var grid := {}
	for index in drawn:
		var poly := _pts(list[index]["p"])
		var box := _poly_box(poly)
		polys[index] = poly
		boxes[index] = box
		_grid_add(grid, box, index)
	# LoD2 buildings stand on the ground and carry what sits on them: negative keys.
	var lod := {}
	for k in _lod2_footprints.size():
		var poly := _pts(_lod2_footprints[k])
		if poly.size() < 3:
			continue
		var box := _poly_box(poly)
		lod[-1 - k] = poly
		boxes[-1 - k] = box
		_grid_add(grid, box, -1 - k)
	var high: Array[int] = []
	for index in drawn:
		if float(list[index]["mh"]) >= FLOAT_MIN:
			high.append(index)
	high.sort_custom(func(a: int, b: int) -> bool: return float(list[a]["mh"]) < float(list[b]["mh"]))
	for index in high:
		var mh := float(list[index]["mh"])
		var poly: PackedVector2Array = polys[index]
		var box: Rect2 = boxes[index]
		# Up to 8 x 8 points over the footprint.
		var step := maxf(1.0, maxf(box.size.x, box.size.y) / 8.0)
		var samples := PackedVector2Array()
		var y := box.position.y + step * 0.5
		while y < box.end.y:
			var x := box.position.x + step * 0.5
			while x < box.end.x:
				if Geometry2D.is_point_in_polygon(Vector2(x, y), poly):
					samples.append(Vector2(x, y))
				x += step
			y += step
		if samples.is_empty():
			samples.append(box.get_center())
		var under: Array[int] = []
		var seen := {}
		var near := box.grow(FLOAT_SLACK)
		for key in _grid_keys(near):
			for j in grid.get(key, []):
				if j == index or seen.has(j) or not (boxes[j] as Rect2).intersects(near):
					continue
				seen[j] = true
				if j < 0 or (float(list[j]["mh"]) < mh and float(out.get(j, 0.0)) >= 0.0):
					under.append(j)
		if _carried(list, samples, under, polys, lod, marks, mh) >= 0.5:
			continue
		floating_parts += 1
		if absf(_poly_area(poly)) < FLOAT_TINY:
			out[index] = -1.0
			floating_dropped += 1
			continue
		var tops: Array[float] = []
		for j in under:
			if j >= 0 and float(list[j]["h"]) < mh and not tops.has(float(list[j]["h"])):
				tops.append(float(list[j]["h"]))
		tops.sort()
		tops.reverse()
		var bottom := 0.0
		for t in tops:
			if t >= FLOAT_MIN and _carried(list, samples, under, polys, lod, marks, t) >= 0.5:
				bottom = t
				break
		out[index] = bottom
		if bottom == 0.0:
			floating_to_ground += 1
	return out


## The share of `samples` resting on something at `level`: a part that starts below it and
## reaches up to within FLOAT_GAP of it, or (within FLOAT_SLACK) a LoD2 building or a landmark.
func _carried(list: Array, samples: PackedVector2Array, under: Array[int], polys: Dictionary, lod: Dictionary, marks, level: float) -> float:
	var held := 0
	var slack: Array[Vector2] = [Vector2.ZERO, Vector2(FLOAT_SLACK, 0), Vector2(-FLOAT_SLACK, 0), Vector2(0, FLOAT_SLACK), Vector2(0, -FLOAT_SLACK)]
	for q in samples:
		var ok := false
		for j in under:
			if j < 0:
				for o in slack:
					if Geometry2D.is_point_in_polygon(q + o, lod[j]):
						ok = true
						break
			elif float(list[j]["mh"]) < level and float(list[j]["h"]) >= level - FLOAT_GAP \
					and Geometry2D.is_point_in_polygon(q, polys[j]):
				ok = true
			if ok:
				break
		if not ok:
			for o in slack:
				if marks.replaces(q + o):
					ok = true
					break
		if ok:
			held += 1
	return float(held) / float(samples.size())


static func _poly_area(poly: PackedVector2Array) -> float:
	var a := 0.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		a += p.x * q.y - q.x * p.y
	return a * 0.5


static func _poly_box(poly: PackedVector2Array) -> Rect2:
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	return box


static func _grid_keys(box: Rect2) -> Array[Vector2i]:
	var keys: Array[Vector2i] = []
	for i in range(floori(box.position.x / FLOAT_CELL), floori(box.end.x / FLOAT_CELL) + 1):
		for j in range(floori(box.position.y / FLOAT_CELL), floori(box.end.y / FLOAT_CELL) + 1):
			keys.append(Vector2i(i, j))
	return keys


static func _grid_add(grid: Dictionary, box: Rect2, index: int) -> void:
	for key in _grid_keys(box):
		if not grid.has(key):
			grid[key] = []
		grid[key].append(index)


## The step (m) along a block's outline at which its walls' tops are held against its roof.
const EAVE_STEP := 2.0
## A roof sitting less than this under its walls' tops stays (a parapet, m); more than LIFT_MAX
## is another building's roof (a podium under a tower, a LoD2 outline that is not the block's).
const EAVE_GAP := 0.6
const LIFT_MAX := 6.5
## How many kept roofs (LoD2 buildings) _lift_block_roof raised in this build (printed after the LoD2 pass).
var _roof_lifts := 0


## A LoD2 run [t0, t1) whose centre a modelled block replaces (`marks.replaces`): its walls go (and
## its roof, unless the block keeps LoD2's measured roof, which is lifted to the block's eaves),
## except what stands in a skin site's house. Sets `dropped`, recolours the kept house's triangles
## and returns pos. check_front_bodies.gd runs it on every such run.
func _replaced_lod2_run(marks, pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, t0: int, t1: int, box: Rect2, dropped: PackedByteArray) -> PackedVector3Array:
	# A modelled block on a LoD2 roof: only the walls go, the measured roof stays.
	var roofs: bool = marks.keeps_lod2_roof(box.get_center())
	# F 2026-12-14 (Emilii Plater 18 at Hoża): one LoD2 run can hold a whole block's
	# houses, and the block model that replaces it by the run's centre covers only some of
	# them. Whatever of the run stands in a skin site's house (a photo front, which keeps
	# LoD2's mass as its body) and in no model's zone stays, in that house's skin: before,
	# its walls went with the run and the photo front stood alone over a dark gap, under
	# a floating roof.
	var near: Array = marks.skins_near(box)
	var own_tris: Array[int] = []
	for t in range(t0, t1, 3):
		if not near.is_empty():
			var mid := _lod2_inside(pos, nrm, t)
			var own: Dictionary = Landmarks.skin_in(near, mid)
			if not own.is_empty() and not marks.replaces(mid):
				_skin_run(own, pos, nrm, col, uv2, t, t + 3, dropped)
				continue
		if roofs:
			own_tris.append(t)
		else:
			dropped[t / 3] = 1
	if roofs:
		# the block's eaves lift only its own roof, not the kept house's
		pos = _give_block(marks, pos, nrm, own_tris, marks.block_eaves_at(box.get_center()), dropped)
	return pos


## A modelled block that keeps LoD2's measured roof takes a run's triangles `tris`: the roof is
## lifted to the block's lowest walls and stays, LoD2's walls go; both are handed to the block's
## model (block_fit.gd), whose walls come down to that roof or are closed up to it. Returns pos.
func _give_block(marks, pos: PackedVector3Array, nrm: PackedVector3Array, tris: Array[int],
		eaves: Dictionary, dropped: PackedByteArray) -> PackedVector3Array:
	pos = _lift_block_roof(pos, nrm, tris, eaves)
	for t in tris:
		if absf(nrm[t].y) < 0.3:
			marks.block_fit.add_wall(pos[t], pos[t + 1], pos[t + 2], nrm[t])
			dropped[t / 3] = 1
		else:
			marks.block_fit.add_roof(pos[t], pos[t + 1], pos[t + 2], nrm[t])
	return pos


## The share of a block's outline a run's roof covers before the run counts as that block's house
## (less is a neighbour's edge over the line).
const BLOCK_SHARE := 0.25


## F 2026-12-22 (Emilii Plater by Wilcza, seen from the helicopter): a run no model replaces by its
## centre can still BE a modelled block's house: a U or an L round a yard has its centre in the yard,
## and one run can hold several houses. Then the whole LoD2 house stayed under the model, its roof
## never lifted, and the model's taller walls stood round it. The run's triangles that stand in such
## a block go to the block; the rest of the run stays as it is. Returns pos.
func _shared_lod2_run(marks, pos: PackedVector3Array, nrm: PackedVector3Array, t0: int, t1: int,
		box: Rect2, dropped: PackedByteArray) -> PackedVector3Array:
	# Neighbours' grown zones overlap at their shared wall: a triangle goes to one block only, the
	# first that takes it, or its roof would be lifted twice.
	var given := {}
	for b: Dictionary in marks.roof_blocks_near(box):
		var zone: PackedVector2Array = b["zone"]
		var tris: Array[int] = []
		var cover := 0.0
		for t in range(t0, t1, 3):
			if dropped[t / 3] or given.has(t) or not Geometry2D.is_point_in_polygon(_lod2_inside(pos, nrm, t), zone):
				continue
			tris.append(t)
			if absf(nrm[t].y) >= 0.3:
				cover += absf(Vector2(pos[t + 1].x - pos[t].x, pos[t + 1].z - pos[t].z).cross(
						Vector2(pos[t + 2].x - pos[t].x, pos[t + 2].z - pos[t].z))) * 0.5
		if cover > BLOCK_SHARE * float(b["area"]):
			pos = _give_block(marks, pos, nrm, tris, b["eaves"], dropped)
			for t in tris:
				given[t] = true
	return pos


## Where triangle t of a LoD2 run stands in plan: its middle, or for a wall a metre behind it (LoD2's
## measured walls stand up to a metre off OpenStreetMap's outline either way, so a wall's own middle
## can fall just outside the house it bounds).
static func _lod2_inside(pos: PackedVector3Array, nrm: PackedVector3Array, t: int) -> Vector2:
	var mid := Vector2(pos[t].x + pos[t + 1].x + pos[t + 2].x, pos[t].z + pos[t + 1].z + pos[t + 2].z) / 3.0
	var n := Vector2(nrm[t].x, nrm[t].z)
	if absf(nrm[t].y) < 0.3 and n.length() > 0.1:
		mid -= n.normalized() * 1.0
	return mid

## F's shot (2026-11-19, Al. Jerozolimskie by Nowy Świat): a modelled street block that keeps
## LoD2's measured roof (marks.keeps_lod2_roof) has its own walls, from its model, and those
## stood up to a storey over the measured roof in 78 blocks, so the roof sat inside them like
## the floor of an open box. The block's roof (the triangles `tris`) goes up in one piece, by the
## median of how far its walls stand over it along the outline (`eaves`, landmarks.block_eaves_at),
## so a roof keeps its measured shape: lifted vertex by vertex to the lowest wall near each
## (until 2026-12-22) it twisted wherever the walls stepped, and every wall over that lowest one
## still stood out past it (F, Emilii Plater by Wilcza). What the walls are over or under the
## roof after that, block_fit.gd closes. Never lowered; left as it is under EAVE_GAP or past
## LIFT_MAX (another building's roof). Returns pos. Before the tiles, the colliders and the roof
## grid, so the helicopter lands on the roof that is drawn, on both city paths (no new triangle
## or draw call: the measured roof only moves up).
func _lift_block_roof(pos: PackedVector3Array, nrm: PackedVector3Array, tris: Array[int],
		eaves: Dictionary) -> PackedVector3Array:
	if eaves.is_empty():
		return pos
	var roof := BlockFit.Block.new()
	for t in tris:
		if absf(nrm[t].y) >= 0.3:
			roof.add(pos[t], pos[t + 1], pos[t + 2], false)
	var ring: PackedVector2Array = eaves["ring"]
	var tops: PackedFloat32Array = eaves["eaves"]
	var over: Array[float] = []
	for i in ring.size():
		if is_nan(tops[i]):
			continue
		var b := ring[(i + 1) % ring.size()]
		var n := maxi(1, roundi(ring[i].distance_to(b) / EAVE_STEP))
		for k in n:
			var y := roof.roof_at(ring[i].lerp(b, (k + 0.5) / n)).x
			if not is_nan(y):
				over.append(tops[i] - y)
	if over.is_empty():
		return pos
	over.sort()
	var lift: float = over[over.size() / 2]
	if lift <= EAVE_GAP or lift > LIFT_MAX:
		return pos
	for t in tris:
		for k in 3:
			pos[t + k].y += lift
	_roof_lifts += 1
	return pos


## GUGiK LoD2 buildings from the baked mesh. Returns the OpenStreetMap
## buildings that still need drawing (empty when there is no LoD2 bake).
func _build_lod2(walls, marks) -> Array:
	if not FileAccess.file_exists("res://map/lod2.bin"):
		return []
	var meta: Dictionary = {}
	var count := 0
	var f := PackedFloat32Array()
	# Loop 3c: one sector reads only its buildings (the split's `lod2_runs`: vertex ranges of
	# lod2.bin, one per building) and keeps them apart by that table, not by their seeds.
	var runs := PackedInt32Array()
	if _in_sector:
		_lod2_footprints = data.get("lod2_footprints", [])
		var picked := _read_lod2_runs(data.get("lod2_runs", []))
		count = picked[0]
		f = picked[1]
		runs = picked[2]
	else:
		meta = JSON.parse_string(FileAccess.get_file_as_string("res://map/lod2.json"))
		_lod2_footprints = meta.get("footprints", [])
		var bytes := FileAccess.get_file_as_bytes("res://map/lod2.bin")
		count = bytes.decode_u32(0)
		f = bytes.slice(4).to_float32_array()
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	pos.resize(count)
	nrm.resize(count)
	col.resize(count)
	uv.resize(count)
	var uv2 := PackedVector2Array()
	uv2.resize(count)
	var o_n := count * 3
	var o_c := count * 6
	var o_u := count * 10
	var o_u2 := count * 12
	for i in count:
		var k := i * 3
		pos[i] = Vector3(f[k], f[k + 1], f[k + 2])
		nrm[i] = Vector3(f[o_n + k], f[o_n + k + 1], f[o_n + k + 2])
		var c := o_c + i * 4
		col[i] = Color(f[c], f[c + 1], f[c + 2], f[c + 3])
		uv[i] = Vector2(f[o_u + i * 2], f[o_u + i * 2 + 1])
		uv2[i] = Vector2(f[o_u2 + i * 2], f[o_u2 + i * 2 + 1])
	# Loop 3b: LoD2 buildings under a bridge deck, cut to the slab's bottom - 0.5 m or left
	# out (tools/bake_structures.py `lod2_cuts`; the Poniatowski viaduct's arcades).
	var cuts: Array = data.get("lod2_cuts", [])
	if not cuts.is_empty():
		var clipped := _clip_lod2(pos, nrm, col, uv, uv2, cuts, runs)
		pos = clipped[0]
		nrm = clipped[1]
		col = clipped[2]
		uv = clipped[3]
		uv2 = clipped[4]
		runs = clipped[5]
		count = pos.size()
	# F's look check (2026-11-03): kept LoD2 parts a landmark's model replaces above a height
	# (the Royal Castle's Clock Tower under its copper helm).
	if not marks.lod2_tops.is_empty():
		var topped := _top_lod2(pos, nrm, col, uv, uv2, marks.lod2_tops, runs)
		pos = topped[0]
		nrm = topped[1]
		col = topped[2]
		uv = topped[3]
		uv2 = topped[4]
		runs = topped[5]
		count = pos.size()
	# v0.8: whole LoD2 buildings that stand where a landmark is built are left out. The
	# bake writes each building's triangles in one run sharing its style seed (UV2.x).
	var dropped := PackedByteArray()
	dropped.resize(count / 3)
	var small_over := _small_overrides()
	_small_hit.clear()
	small_runs_dropped = {}
	# R4: each kept building's triangle run, typed after the historic districts' pass.
	var building_runs: Array[Vector3i] = []
	var standing: Array[Vector2i] = []  # every building's run, for _stand_lod2
	var t0 := 0
	var ri := 0
	while t0 < count:
		var seed := uv2[t0].x
		var first := Vector2(pos[t0].x, pos[t0].z)
		var lo := first
		var hi := first
		var t1 := t0
		if not runs.is_empty():
			var end := t0 + runs[ri]
			ri += 1
			while t1 < end:
				for k in 3:
					var q := Vector2(pos[t1 + k].x, pos[t1 + k].z)
					lo = lo.min(q)
					hi = hi.max(q)
				t1 += 3
			if t1 == t0:
				continue
		else:
			while t1 < count and uv2[t1].x == seed and Vector2(pos[t1].x, pos[t1].z).distance_to(first) < 300.0:
				for k in 3:
					var q := Vector2(pos[t1 + k].x, pos[t1 + k].z)
					lo = lo.min(q)
					hi = hi.max(q)
				t1 += 3
		if not _solo_skin.is_empty() and not is_same(marks.skin_at(Rect2(lo, hi - lo)), _solo_skin):
			# `--solo=KEY` of a kept skin: every other building goes
			for t in range(t0, t1, 3):
				dropped[t / 3] = 1
		elif _small_override_at(small_over, lo, hi) >= 0:
			# A researched kiosk, pavilion or lift head that LoD2 drew as a plain box: its LoD2
			# run goes, small_buildings.gd draws it from the OSM outline (`_small_hit`).
			var hit := _small_override_at(small_over, lo, hi)
			_small_hit.append(hit)
			small_runs_dropped[hit] = int(small_runs_dropped.get(hit, 0)) + 1
			for t in range(t0, t1, 3):
				dropped[t / 3] = 1
		elif marks.replaces((lo + hi) * 0.5):
			pos = _replaced_lod2_run(marks, pos, nrm, col, uv2, t0, t1, Rect2(lo, hi - lo), dropped)
		else:
			# The landmarks loop: a kept building in a landmark's own stone (Muzeum Narodowe).
			var skin: Dictionary = marks.skin_at(Rect2(lo, hi - lo))
			if not skin.is_empty():
				_skin_run(skin, pos, nrm, col, uv2, t0, t1, dropped)
			else:
				pos = _shared_lod2_run(marks, pos, nrm, t0, t1, Rect2(lo, hi - lo), dropped)
				building_runs.append(Vector3i(t0, t1, 0))
		standing.append(Vector2i(t0, t1))
		t0 = t1
	var facades := _tenement_facades(pos, nrm, col, uv2, dropped)
	col = facades[0]
	uv2 = facades[1]
	var repainted := _repaint_lod2(marks, pos, nrm, col, uv2, dropped, building_runs, facades[3])
	col = repainted[0]
	uv2 = repainted[1]
	var dress: Dictionary = facades[2]
	if not walls.none:
		_roof_dress(pos, nrm, col, uv, uv2, building_runs, dress, repainted[2])
		var stood := _stand_lod2(marks, pos, nrm, uv, uv2, dropped, standing, dress)
		uv = stood[0]
		uv2 = stood[1]
	# Split into tiles by triangle, like the other city meshes (not on the roof pass).
	var tiles := {}
	for t in range(0, count if not walls.none else 0, 3):
		if dropped[t / 3]:
			continue
		var centre := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
		var key := Chunked.tile_of(centre)
		if not tiles.has(key):
			tiles[key] = [[], [], [], [], []]
		var tile: Array = tiles[key]
		for k in 3:
			(tile[0] as Array).append(pos[t + k])
			(tile[1] as Array).append(nrm[t + k])
			(tile[2] as Array).append(col[t + k])
			(tile[3] as Array).append(uv[t + k])
			(tile[4] as Array).append(uv2[t + k])
	# The Old Town's dormers and chimneys: extra triangles in the same tiles (no collision).
	var dress_pos: PackedVector3Array = dress["pos"]
	for t in range(0, dress_pos.size() if not walls.none else 0, 3):
		var key := Chunked.tile_of((dress_pos[t] + dress_pos[t + 1] + dress_pos[t + 2]) / 3.0)
		if not tiles.has(key):
			tiles[key] = [[], [], [], [], []]
		var tile: Array = tiles[key]
		for k in 3:
			(tile[0] as Array).append(dress_pos[t + k])
			(tile[1] as Array).append((dress["nrm"] as PackedVector3Array)[t + k])
			(tile[2] as Array).append((dress["col"] as PackedColorArray)[t + k])
			(tile[3] as Array).append(Vector2(-1.0, -1.0))
			(tile[4] as Array).append(Vector2(0.5, -1.0))
	# Loop 2b: into the walls' tile meshes (same material): one draw call per tile, not two.
	for key in tiles:
		var tile: Array = tiles[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(tile[0])
		arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(tile[1])
		arrays[Mesh.ARRAY_COLOR] = PackedColorArray(tile[2])
		arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(tile[3])
		arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(tile[4])
		walls.add_arrays(key, arrays)
	# Walls are what the car bumps into; roofs (and wall tops) are what the helicopter can't fly through.
	# Loop 3b: not where a wall stands in a lane (`lod2_open`, tools/bake_structures.py).
	var open: Array = data.get("lod2_open", [])
	for t in range(0, count, 3):
		if dropped[t / 3]:
			continue
		var flat_ish := absf(nrm[t].y) >= 0.3
		if not flat_ish:
			var solid := true
			if not open.is_empty():
				# Loop 3d-1: the triangle's edges, not its centre (a long wall's triangle reaches
				# into the lane with its centre metres away: 5 lanes in the demo box).
				var ta := Vector2(pos[t].x, pos[t].z)
				var tb := Vector2(pos[t + 1].x, pos[t + 1].z)
				var tc := Vector2(pos[t + 2].x, pos[t + 2].z)
				for o: Array in open:
					var oc := Vector2(float(o[0]), float(o[1]))
					var r := float(o[2])
					if Geometry2D.get_closest_point_to_segment(oc, ta, tb).distance_to(oc) < r \
							or Geometry2D.get_closest_point_to_segment(oc, tb, tc).distance_to(oc) < r \
							or Geometry2D.get_closest_point_to_segment(oc, tc, ta).distance_to(oc) < r:
						solid = false
						break
			if solid:
				_solid(&"lod2", [pos[t], pos[t + 1], pos[t + 2]], R2_SAME)
		_roof_triangle(pos[t], pos[t + 1], pos[t + 2], flat_ish, col[t])
	_has_lod2 = true
	if _roof_lifts > 0 and not _in_sector:
		print("block roofs: %d kept LoD2 roofs lifted to their walls" % _roof_lifts)
	if not _in_sector:
		var kept: Array = (meta["keep_osm"] as Array).duplicate()
		kept.append_array(_small_hit)
		return kept
	# Loop 3c: the split marks the OpenStreetMap buildings LoD2 keeps (`keep`).
	var keep := []
	var list: Array = data["buildings"]
	for i in list.size():
		if list[i].has("keep") or _small_hit.has(i):
			keep.append(i)
	return keep


## A house's drawn floors stand on the pavement in front of its wall (F, 2026-12-31, Hoża: "the ground floor
## is sunk into the ground"). The shader draws doors and shops up from UV.y = 0, and that line was the
## building's lowest corner, its foot sunk 0.7 m more (tools/bake_gugik.py), so every ground floor lay 0.7 m
## under the pavement and the uphill ones up to 2 m. Now UV.y counts from the pavement: one level for all of a
## building's walls that face one way (`_pavement_levels`), so floors stay level along a front.
## [uv, uv2]; the walls themselves don't move.
func _stand_lod2(marks, pos: PackedVector3Array, nrm: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array,
		dropped: PackedByteArray, runs: Array[Vector2i], dress: Dictionary) -> Array:
	for run in runs:
		var feet: Array[PackedVector2Array] = []
		var line := INF  # the height the bake counted from
		var left := 0.0  # the run's lowest UV.x: a wall under its line with UV.x < 0 would read as a roof
		for t in range(run.x, run.y, 3):
			if dropped[t / 3] or uv[t].x < 0.0 and uv[t].y < -0.5 or absf(nrm[t].y) > 0.2:
				continue
			left = minf(left, minf(uv[t].x, minf(uv[t + 1].x, uv[t + 2].x)))
			var low := [t, t + 1, t + 2]
			low.sort_custom(func(a: int, b: int) -> bool: return pos[a].y < pos[b].y)
			if uv[low[2]].y > 0.5:
				line = minf(line, pos[low[2]].y - uv[low[2]].y)
			if uv[low[1]].y < FOOT_REACH:
				feet.append(PackedVector2Array([Vector2(pos[low[0]].x, pos[low[0]].z), Vector2(pos[low[1]].x, pos[low[1]].z),
						Vector2(nrm[t].x, nrm[t].z)]))
		if line == INF:
			continue
		var levels := _pavement_levels(feet)
		for t in range(run.x, run.y, 3):
			if dropped[t / 3] or uv[t].x < 0.0 and uv[t].y < -0.5 or absf(nrm[t].y) > 0.2:
				continue
			var level := float(levels.get(_facing(Vector2(nrm[t].x, nrm[t].z)), line))
			if absf(level - line) > STAND_MAX:
				level = line  # a construction pit, a building over a cutting: the bake's own line
			for k in range(t, t + 3):
				uv[k] = Vector2(uv[k].x - floorf(left), pos[k].y - level)
				uv2[k].y += line - level
		uv = _fit_lod2_bays(marks, pos, nrm, uv, uv2, dropped, run, dress)
	return [uv, uv2]


## Whole windows on every wall (2026-12-31): the window axes ran on from wherever the bake's UV.x stood, so walls
## began and ended with a sliver of a window at the corner. Each flat stretch of a building's wall gets a whole number of
## axes, set in its middle (`_bay_fit`). Two triangles that meet along a slanted edge are one wall even where the model
## bends it a little: with axes of their own, that edge cut windows and doors into wedges (Filtrowa, 2027-01-01).
func _fit_lod2_bays(marks, pos: PackedVector3Array, nrm: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array,
		dropped: PackedByteArray, run: Vector2i, dress: Dictionary) -> PackedVector2Array:
	var planes: Array = []  # [normal, a point on it, UV2.x, triangles, their spans along it]
	var slants := {}  # the middle of a slanted edge -> the triangles that meet there
	var mids := {}    # triangle -> the middles of its slanted edges; the triangles still to place
	for t in range(run.x, run.y, 3):
		if dropped[t / 3] or uv[t].x < 0.0 and uv[t].y < -0.5 or absf(nrm[t].y) > 0.2:
			continue
		mids[t] = []
		for k in 3:
			var a := pos[t + k]
			var b := pos[t + (k + 1) % 3]
			if absf(a.y - b.y) > 0.5 and Vector2(a.x - b.x, a.z - b.z).length() > 0.5:
				var mid := (a + b).snappedf(0.02)
				(mids[t] as Array).append(mid)
				if not slants.has(mid):
					slants[mid] = []
				(slants[mid] as Array).append(t)
	for first: int in mids.keys():
		var waiting: Array = [[first, []]]  # [triangle, the plane of the one it meets]
		while not waiting.is_empty():
			var next: Array = waiting.pop_back()
			var t: int = next[0]
			if not mids.has(t):
				continue
			var n := Vector2(nrm[t].x, nrm[t].z).normalized()
			var at := Vector2(pos[t].x, pos[t].z)
			var plane: Array = next[1]
			if not plane.is_empty() and (n.dot(plane[0]) < 0.98 or not is_equal_approx(uv2[t].x, plane[2])):
				continue
			for q: Array in (planes if plane.is_empty() else []):
				if n.dot(q[0]) > 0.9995 and absf((at - (q[1] as Vector2)).dot(q[0])) < 0.12 and is_equal_approx(uv2[t].x, q[2]):
					plane = q
					break
			if plane.is_empty():
				plane = [n, at, uv2[t].x, [], []]
				planes.append(plane)
			var tangent := Vector2(-(plane[0] as Vector2).y, (plane[0] as Vector2).x)
			var span := Vector2(INF, -INF)
			for k in range(t, t + 3):
				var s := (Vector2(pos[k].x, pos[k].z) - (plane[1] as Vector2)).dot(tangent)
				span = Vector2(minf(span.x, s), maxf(span.y, s))
			(plane[3] as Array).append(t)
			(plane[4] as Array).append(span)
			for mid: Vector3 in mids[t]:
				for mate: int in slants[mid]:
					waiting.append([mate, plane])
			mids.erase(t)
	for plane: Array in planes:
		var bay := HouseTypes.bay_width(plane[2])
		if bay <= 0.0:
			continue
		var spans: Array = (plane[4] as Array).duplicate()
		spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var walls: Array[Vector2] = []
		for span: Vector2 in spans:
			if walls.is_empty() or span.x > walls[-1].y + 0.3:
				walls.append(span)
			else:
				walls[-1].y = maxf(walls[-1].y, span.y)
		var tangent := Vector2(-(plane[0] as Vector2).y, (plane[0] as Vector2).x)
		var tris: Array = plane[3]
		for i in tris.size():
			var span: Vector2 = plane[4][i]
			for wall in walls:
				if span.x < wall.x or span.y > wall.y:
					continue
				var fit := _bay_fit(absf(wall.x) + absf((plane[1] as Vector2).dot(tangent)), wall.y - wall.x, bay)
				for k in range(int(tris[i]), int(tris[i]) + 3):
					var s := (Vector2(pos[k].x, pos[k].z) - (plane[1] as Vector2)).dot(tangent)
					uv[k].x = fit.x + (s - wall.x) * fit.y
				break
		_wall_entrances(marks, pos, uv, plane, walls, bay, dress)
	return uv


## The steps, canopies and awnings (HouseEntrances) of one plane of a LoD2 building's walls, on the stretches that
## reach the pavement and face a street. Dobra's and Tamka's tenements have their own shop fronts (`_powisle_trim`).
func _wall_entrances(marks, pos: PackedVector3Array, uv: PackedVector2Array, plane: Array, walls: Array[Vector2], bay: float,
		dress: Dictionary) -> void:
	var n: Vector2 = plane[0]
	var origin: Vector2 = plane[1]
	var tangent := Vector2(-n.y, n.x)
	for wall in walls:
		var low := INF
		var top := -INF
		var level := 0.0
		for i in (plane[3] as Array).size():
			var span: Vector2 = plane[4][i]
			if span.x < wall.x or span.y > wall.y:
				continue
			for k in range(int(plane[3][i]), int(plane[3][i]) + 3):
				low = minf(low, uv[k].y)
				top = maxf(top, pos[k].y)
				level = pos[k].y - uv[k].y
		var length := wall.y - wall.x
		var mid := origin + tangent * (wall.x + length * 0.5)
		if low <= 0.3 and length >= 4.0:
			_note_sign_line(mid, n, length, level, plane[2])
		if low > 0.3 or length < 4.0 or not _faces_road(mid, n) or _street_distance(mid) < POWISLE_SHOP_REACH \
				or marks.replaces(mid - n) or not marks.skin_at(Rect2(mid - n, Vector2.ZERO)).is_empty():
			continue  # too high, no street, or a street set's own front stands before this wall
		var fit := _bay_fit(absf(wall.x) + absf(origin.dot(tangent)), length, bay)
		var extra := HouseEntrances.wall(origin + tangent * wall.x, tangent, length, n, level, fit, plane[2], top, terrain_height)
		if not (extra["pos"] as Array).is_empty():
			_add_dress(dress, {"pos": PackedVector3Array(extra["pos"]), "nrm": PackedVector3Array(extra["nrm"]),
					"col": PackedColorArray(extra["col"])})


## True when a carriageway lies up to 22 m in front of a wall at `mid` facing `out` and no house stands between.
func _faces_road(mid: Vector2, out: Vector2) -> bool:
	if not _data_streets.has(&"carriage"):
		var cells := {}
		for r in data.get("roads", []):
			if bool(r.get("bridge", false)) or str(r.get("k", "")) in ["service", "footway", "path"]:
				continue
			var line: Array = r["p"]
			for i in range(0, line.size() - 3, 2):
				var a := Vector2(line[i], line[i + 1])
				var b := Vector2(line[i + 2], line[i + 3])
				var steps := maxi(1, ceili(a.distance_to(b) / 4.0))
				for k in steps + 1:
					var p := a.lerp(b, float(k) / steps)
					var cell := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
					if not cells.has(cell):
						cells[cell] = PackedVector2Array()
					var points: PackedVector2Array = cells[cell]
					points.append(p)
					cells[cell] = points
		_data_streets[&"carriage"] = [cells]
	var near: Dictionary = _data_streets[&"carriage"][0]
	for d: float in [5.0, 9.0, 13.0, 17.0, 21.0]:
		var q := mid + out * d
		var cell := Vector2i(floori(q.x / 8.0), floori(q.y / 8.0))
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for p: Vector2 in near.get(cell + Vector2i(dx, dz), PackedVector2Array()):
					if p.distance_to(q) < 5.0:
						return true
	return false


## Where a wall of `length` metres starts in the shader's UV.x, and the UV.x a metre of it takes: a whole number of
## window axes `bay` wide with its middle on the wall's middle, never stretched by more than a fifth. `seat` picks which
## axes they are (their doors, shops and lit rooms), so neighbours differ. A wall too narrow for an axis stays blank: all
## of it lies on the strip of an axis between its panel joint and its shop front (which ends 0.46 of the axis off its middle). It used to straddle
## two axes, which put the edge of a shop front on each side of a metre-wide return (Wilcza, 2027-01-01).
static func _bay_fit(seat: float, length: float, bay: float) -> Vector2:
	var count := floorf(length / bay + 0.35)
	if count <= 0.0:
		return Vector2((floorf(fposmod(seat, 900.0) / bay) + 1.0) * bay + BLANK_JOINT,
				(BLANK_TO * bay - BLANK_JOINT) / maxf(length, 0.01))
	var scale := clampf(count * bay / length, 0.85, 1.2)
	return Vector2((floorf(fposmod(seat, 900.0) / bay) + 1.0) * bay - (length * scale - count * bay) * 0.5, scale)


const BLANK_TO := 0.036      # how far into an axis nothing is drawn (building.gdshader: a shop front begins at 0.04)
const NEON_SCALE := 0.7     # of Neon.PIXEL's letters: a shop's word fits between its board and the windows over it
const BLANK_JOINT := 0.045   # m left before that strip, where the shader draws a panel joint
const FOOT_REACH := 3.5   # m: a wall that starts this low stands on the ground (UV.y of its foot)
const STAND_MAX := 5.0    # m between a building's lowest corner and its pavement
const FACINGS := 24


## Which of FACINGS directions a wall faces.
static func _facing(n: Vector2) -> int:
	return posmod(roundi(n.angle() / TAU * FACINGS), FACINGS)


## The pavement level each side of a building stands on: {_facing: y} from its walls' feet [a, b, normal]
## (map x/z). 85 % of a side's length lies at that level or under it: a door there is never deep in the
## ground, and where the street falls away under it the plinth shows.
func _pavement_levels(feet: Array[PackedVector2Array]) -> Dictionary:
	var sides := {}
	for foot in feet:
		var length := foot[0].distance_to(foot[1])
		if length < 0.3:
			continue
		var side := _facing(foot[2])
		if not sides.has(side):
			sides[side] = []
		var steps := maxi(1, ceili(length / 4.0))
		for i in steps:
			var p := foot[0].lerp(foot[1], (i + 0.5) / steps) + foot[2] * 1.2
			(sides[side] as Array).append(Vector2(terrain_height(p.x, p.y), length / steps))
	var out := {}
	for side: int in sides:
		var samples: Array = sides[side]
		samples.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var total := 0.0
		for q: Vector2 in samples:
			total += q.y
		var sum := 0.0
		for q: Vector2 in samples:
			sum += q.y
			if sum >= total * 0.85:
				out[side] = q.x
				break
	return out


## Small researched uses that LoD2 covers with a plain box but that small_buildings.gd draws as
## what they are (the kiosk by Park Odkrywców, 441,-729) or, for "none", that are gone:
## [index, outline bounds] of each OSM building with one of these uses, 8 to 71 m2, that LoD2 did not leave to OSM.
const SMALL_OVER_USES := ["kiosk", "kiosk_dark", "kiosk_ruch", "pavilion", "staircase_or_lift_head", "none"]
var _small_hit: Array = []
## `_small_overrides` is read once per map data (a sector build or the whole city), not per run.
var _small_over_cache: Array = []
var _small_over_done := false
var _small_over_data: Dictionary = {}
## LoD2 runs dropped per override building of the last `_build_lod2` ({index: runs}); each must be
## exactly 1 (check_solids): 0 leaves the box standing next to the pavilion, 2 drops a neighbour.
var small_runs_dropped := {}


func _small_overrides() -> Array:
	if _small_over_done and is_same(_small_over_data, data):
		return _small_over_cache
	_small_over_done = true
	_small_over_data = data
	var out: Array = []
	var list: Array = data.get("buildings", [])
	for i in list.size():
		var bld: Dictionary = list[i]
		if bld.has("keep") or not SMALL_OVER_USES.has(str(bld.get("u", ""))):
			continue
		if float(bld["h"]) <= float(bld["mh"]):
			continue
		var poly := _pts(bld["p"])
		var area := absf(_poly_area(poly))
		if area < 8.0 or area > 71.0:
			continue
		var lo := poly[0]
		var hi := poly[0]
		for q in poly:
			lo = lo.min(q)
			hi = hi.max(q)
		out.append([i, Rect2(lo, hi - lo)])
	_small_over_cache = out
	return out


## The index of the small building whose outline is what the LoD2 run spanning lo..hi draws
## (the run is no bigger than the outline plus 2 m), or -1.
func _small_override_at(over: Array, lo: Vector2, hi: Vector2) -> int:
	for o: Array in over:
		var r: Rect2 = (o[1] as Rect2).grow(2.0)
		if r.has_point((lo + hi) * 0.5) and (hi - lo).x <= r.size.x and (hi - lo).y <= r.size.y:
			return int(o[0])
	return -1


## Loop 3c: the LoD2 vertex ranges [t0, t1, ...] read from lod2.bin: [vertex count, the
## floats in lod2.bin's layout (positions, normals, colours, UV, UV2), each range's count].
func _read_lod2_runs(ranges: Array) -> Array:
	var file := FileAccess.open("res://map/lod2.bin", FileAccess.READ)
	var total := file.get_32()
	var runs := PackedInt32Array()
	var count := 0
	for r in range(0, ranges.size() - 1, 2):
		runs.append(int(ranges[r + 1]) - int(ranges[r]))
		count += runs[-1]
	var bytes := PackedByteArray()
	for block: Vector2i in [Vector2i(0, 3), Vector2i(total * 3, 3), Vector2i(total * 6, 4), Vector2i(total * 10, 2),
			Vector2i(total * 12, 2)]:
		for r in range(0, ranges.size() - 1, 2):
			var t0 := int(ranges[r])
			file.seek(4 + (block.x + t0 * block.y) * 4)
			bytes.append_array(file.get_buffer((int(ranges[r + 1]) - t0) * block.y * 4))
	return [count, bytes.to_float32_array(), runs]


## Loop 3b: the LoD2 triangles with the cut buildings clipped. A building is a run of
## triangles sharing its style seed (as `_build_lod2` finds them); a run whose box centre is a
## cut's ([x, z, top, left out]) loses everything over the top: walls are clipped at it, roof
## triangles over it are laid flat at it (they cover the footprint, so the cut is closed).
func _clip_lod2(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, uv: PackedVector2Array,
		uv2: PackedVector2Array, cuts: Array, runs := PackedInt32Array()) -> Array:
	# Loop 3c: `runs` (a sector's table of buildings) comes back with each one's new count.
	var o_runs := PackedInt32Array()
	var ri := 0
	var o_pos := PackedVector3Array()
	var o_nrm := PackedVector3Array()
	var o_col := PackedColorArray()
	var o_uv := PackedVector2Array()
	var o_uv2 := PackedVector2Array()
	var count := pos.size()
	var t0 := 0
	var n_cut := 0
	while t0 < count:
		var seed := uv2[t0].x
		var first := Vector2(pos[t0].x, pos[t0].z)
		var lo := first
		var hi := first
		var t1 := t0
		if not runs.is_empty():
			var end := t0 + runs[ri]
			ri += 1
			while t1 < end:
				for k in 3:
					var q := Vector2(pos[t1 + k].x, pos[t1 + k].z)
					lo = lo.min(q)
					hi = hi.max(q)
				t1 += 3
		else:
			while t1 < count and uv2[t1].x == seed and Vector2(pos[t1].x, pos[t1].z).distance_to(first) < 300.0:
				for k in 3:
					var q := Vector2(pos[t1 + k].x, pos[t1 + k].z)
					lo = lo.min(q)
					hi = hi.max(q)
				t1 += 3
		var before := o_pos.size()
		var centre := (lo + hi) * 0.5
		var cut := INF
		var drop := false
		for c: Array in cuts:
			if absf(float(c[0]) - centre.x) < 0.3 and absf(float(c[1]) - centre.y) < 0.3:
				cut = float(c[2])
				drop = int(c[3]) == 1
				break
		if drop:
			n_cut += 1
		elif cut == INF:
			o_pos.append_array(pos.slice(t0, t1))
			o_nrm.append_array(nrm.slice(t0, t1))
			o_col.append_array(col.slice(t0, t1))
			o_uv.append_array(uv.slice(t0, t1))
			o_uv2.append_array(uv2.slice(t0, t1))
		else:
			n_cut += 1
			for t in range(t0, t1, 3):
				var roof := nrm[t].y >= 0.3
				var below: Array = []   # [pos, colour, uv] corners of the part under the cut
				var above: Array = []
				for k in 3:
					var a := t + k
					var b := t + (k + 1) % 3
					var a_up := pos[a].y > cut
					var b_up := pos[b].y > cut
					(above if a_up else below).append([pos[a], col[a], uv[a]])
					if a_up != b_up:
						var f := (cut - pos[a].y) / (pos[b].y - pos[a].y)
						var corner := [pos[a].lerp(pos[b], f), col[a].lerp(col[b], f), uv[a].lerp(uv[b], f)]
						below.append(corner)
						above.append(corner)
				for pi in (2 if roof else 1):
					var part: Array = below if pi == 0 else above
					var flat := pi == 1
					for k in range(1, part.size() - 1):
						for v: Array in [part[0], part[k], part[k + 1]]:
							var p: Vector3 = v[0]
							o_pos.append(Vector3(p.x, cut, p.z) if flat else p)
							o_nrm.append(Vector3.UP if flat else nrm[t])
							o_col.append(v[1])
							o_uv.append(v[2])
							o_uv2.append(uv2[t])
		o_runs.append(o_pos.size() - before)
		t0 = t1
	if not _in_sector:
		print("lod2: %d buildings cut under a deck (loop 3b)" % n_cut)
	return [o_pos, o_nrm, o_col, o_uv, o_uv2, o_runs if not runs.is_empty() else PackedInt32Array()]


## A kept LoD2 building in a landmark's skin (`skin_at`): its roof colour on faces flatter than
## the skin's `steep` (0.7 unless it says: a steeper LoD2 slope reads as wall), its wall colour on
## the rest, and its `pale` colour on the walls along one front (`pale`: {wall, edges: pairs of
## outline ends, near, drop}: walls whose centre is within `near` m of one of those edges). F's look
## check (2026-11-03): the Royal Castle's steep roof slopes and LoD2's walls standing up to 0.9 m
## proud of the model's Vistula front showed as a salmon band over the pale river front.
static func _skin_run(skin: Dictionary, pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, t0: int, t1: int, dropped: PackedByteArray) -> void:
	var steep: float = skin.get("steep", 0.7)
	var pale: Dictionary = skin.get("pale", {})
	# `upper`: walls higher than `over` m above the building's foot in another colour (a brick tower
	# over a plastered church, the Jesuits on Świętojańska).
	var upper: Dictionary = skin.get("upper", {})
	# `keep`: a plan polygon whose roof faces keep LoD2's own colour and look (Politechnika's
	# main hall: its glass roof under the skin's zinc).
	var keep: PackedVector2Array = skin.get("keep", PackedVector2Array())
	var foot := INF
	if not upper.is_empty():
		for t in range(t0, t1):
			foot = minf(foot, pos[t].y)
	# `tiles` (a photo front, fronts.gd): on Krakowskie Przedmieście its tiled roof slopes (the
	# aerial photo reads them reddish) stay LoD2's, for the Old Town roofs pass's tiles, dormers and
	# firewalls (_tenement_facades); its walls keep the photo front's plaster.
	var tiles: bool = skin.get("tiles", false)
	# `roof_zones`: plan polygons whose roof faces take their own colour (landmarks fronts.gd)
	var roof_zones: Array = skin.get("roof_zones", [])
	for t in range(t0, t1, 3):
		var c: Color = skin["wall"]
		var n := nrm[t]
		if tiles and n.y >= 0.3 and uv2[t].y < -0.5 and col[t].r - maxf(col[t].g, col[t].b) > KP_RED \
				and _krakowskie_roofs(Vector2(pos[t].x + pos[t + 1].x + pos[t + 2].x, pos[t].z + pos[t + 1].z + pos[t + 2].z) / 3.0):
			continue
		if n.y >= steep and not keep.is_empty() and Geometry2D.is_point_in_polygon(
				Vector2(pos[t].x + pos[t + 1].x + pos[t + 2].x, pos[t].z + pos[t + 1].z + pos[t + 2].z) / 3.0, keep):
			continue
		if n.y >= steep:
			c = skin["roof"]
			for z: Dictionary in roof_zones:
				if Geometry2D.is_point_in_polygon(Vector2(pos[t].x + pos[t + 1].x + pos[t + 2].x, pos[t].z + pos[t + 1].z + pos[t + 2].z) / 3.0, z["ring"]):
					c = z["roof"]
					break
		elif not upper.is_empty() and (pos[t].y + pos[t + 1].y + pos[t + 2].y) / 3.0 > foot + float(upper["over"]):
			c = upper["wall"]
		elif not pale.is_empty() and absf(n.y) < 0.3:
			var mid3 := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
			var mid := Vector2(mid3.x, mid3.z)
			var edges: PackedVector2Array = pale["edges"]
			for e in range(0, edges.size() - 1, 2):
				if Geometry2D.get_closest_point_to_segment(mid, edges[e], edges[e + 1]).distance_to(mid) < float(pale["near"]):
					c = pale["wall"]
					# `drop`: a plan polygon where a modelled front stands; the pale walls there go, since
					# they stood proud of the model in places and drew a second row of window slits
					# through its openings (the castle's river front, 2026-11-26)
					var drop: PackedVector2Array = pale.get("drop", PackedVector2Array())
					if not drop.is_empty() and Geometry2D.is_point_in_polygon(mid, drop):
						dropped[t / 3] = 1
					break
		for k in 3:
			col[t + k] = c
			uv2[t + k].x = skin["mode"]


## F's look check (2026-11-03): the triangles of kept LoD2 buildings whose centre stands inside one
## of the landmarks' `lod2_tops` rings ([ring, metres over the ground at `at`, at]) cut at that
## height: the part above it left out, a roof face's part flattened onto it (like the deck cuts
## of `_clip_lod2`, which this mirrors). `runs` comes back with each building's new count.
func _top_lod2(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, uv: PackedVector2Array,
		uv2: PackedVector2Array, tops: Array, runs := PackedInt32Array()) -> Array:
	var rings: Array[PackedVector2Array] = []
	var boxes: Array[Rect2] = []
	var cuts: Array[float] = []
	for e: Array in tops:
		var ring: PackedVector2Array = e[0]
		var box := Rect2(ring[0], Vector2.ZERO)
		for q in ring:
			box = box.expand(q)
		var at: Vector2 = e[2]
		rings.append(ring)
		boxes.append(box)
		cuts.append(terrain_height(at.x, at.y) + float(e[1]))
	var o_pos := PackedVector3Array()
	var o_nrm := PackedVector3Array()
	var o_col := PackedColorArray()
	var o_uv := PackedVector2Array()
	var o_uv2 := PackedVector2Array()
	var o_runs := PackedInt32Array()
	var ends := PackedInt32Array()
	if runs.is_empty():
		ends.append(pos.size())
	else:
		var e := 0
		for r in runs:
			e += r
			ends.append(e)
	var t := 0
	for end in ends:
		var before := o_pos.size()
		while t < end:
			var mid := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
			var cut := INF
			for i in rings.size():
				if boxes[i].has_point(Vector2(mid.x, mid.z)) and Geometry2D.is_point_in_polygon(Vector2(mid.x, mid.z), rings[i]):
					cut = cuts[i]
					break
			if cut == INF or maxf(pos[t].y, maxf(pos[t + 1].y, pos[t + 2].y)) <= cut:
				for k in 3:
					o_pos.append(pos[t + k])
					o_nrm.append(nrm[t + k])
					o_col.append(col[t + k])
					o_uv.append(uv[t + k])
					o_uv2.append(uv2[t + k])
			else:
				var roof := nrm[t].y >= 0.3
				var below: Array = []
				var above: Array = []
				for k in 3:
					var a := t + k
					var b := t + (k + 1) % 3
					var a_up := pos[a].y > cut
					var b_up := pos[b].y > cut
					(above if a_up else below).append([pos[a], col[a], uv[a]])
					if a_up != b_up:
						var f := (cut - pos[a].y) / (pos[b].y - pos[a].y)
						var corner := [pos[a].lerp(pos[b], f), col[a].lerp(col[b], f), uv[a].lerp(uv[b], f)]
						below.append(corner)
						above.append(corner)
				for pi in (2 if roof else 1):
					var part: Array = below if pi == 0 else above
					var flat := pi == 1
					for k in range(1, part.size() - 1):
						for v: Array in [part[0], part[k], part[k + 1]]:
							var p: Vector3 = v[0]
							o_pos.append(Vector3(p.x, cut, p.z) if flat else p)
							o_nrm.append(Vector3.UP if flat else nrm[t])
							o_col.append(v[1])
							o_uv.append(v[2])
							o_uv2.append(uv2[t])
			t += 3
		o_runs.append(o_pos.size() - before)
	return [o_pos, o_nrm, o_col, o_uv, o_uv2, o_runs if not runs.is_empty() else PackedInt32Array()]


## Like _tri, but with a colour per corner (walls darken towards the ground).
func _tri_shaded(st, a: Vector3, b: Vector3, c: Vector3, n: Vector3,
		ca: Color, cb: Color, cc: Color, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	var facing_viewer := (b - a).cross(c - a).dot(n) > 0.0
	var verts := [[a, ca, ua], [b, cb, ub], [c, cc, uc]]
	if facing_viewer == CLOCKWISE_FRONT:
		verts = [verts[0], verts[2], verts[1]]
	for v in verts:
		st.set_color(v[1])
		st.set_normal(n)
		st.set_uv(v[2])
		st.set_uv2(_uv2)
		st.add_vertex(v[0])


## Keep the mapped tint when a tall wall has a colour, even though its fallback is darker.
static func _tall_wall_colour(value: Variant, hsh: int) -> Color:
	return _osm_colour(value, Color(TALL_COLOUR_TINTS[hsh % TALL_COLOUR_TINTS.size()]),
			Color(TALL_WALLS[hsh % TALL_WALLS.size()]))


static func _osm_colour(value: Variant, fallback: Color, unmapped := Color.TRANSPARENT) -> Color:
	var s := str(value).strip_edges().to_lower().replace("grey", "gray")
	var c := Color.from_string(s, Color.TRANSPARENT)
	if c.a == 0.0:
		return unmapped if unmapped.a > 0.0 else fallback
	# Pull mapped colours slightly towards the palette so the city reads as one piece.
	return c.lerp(fallback, 0.3)


## A landmark keeps this spot clear of trees (landmarks.gd tree_free: Powiśle's saucer).
func _tree_blocked(x: float, z: float) -> bool:
	# Not on the railway cutting's floor or at its banks' feet (rail_cut.gd).
	if _cut.has(Vector2(x, z)):
		var c: Vector3 = _cut.at(x, z, _grid_height(x, z))
		if c.y > 0.5 and c.y < 1.5 or (c.y > 1.5 and c.y < 2.5 and c.z < 2.0):
			return true
	if _marks == null:
		return false
	for c: Array in _marks.tree_free:
		# [centre, radius], or [plan, 0, its box] (Towarowa 22's blocks).
		if c.size() > 2:
			if (c[2] as Rect2).has_point(Vector2(x, z)) and Geometry2D.is_point_in_polygon(Vector2(x, z), c[0]):
				return true
		elif Vector2(x, z).distance_to(c[0]) < float(c[1]):
			return true
	return false


## A landmark's re-sized tree at this spot (landmarks.gd tree_set), or [].
func _tree_set_at(x: float, z: float) -> Array:
	if _marks == null:
		return []
	for e: Array in _marks.tree_set:
		if Vector2(x, z).distance_to(e[0]) < float(e[1]):
			return e
	return []


## A landmark keeps this spot clear of parked cars (landmarks.gd parked_free: the Christmas market
## on Plac Defilad's car park).
func _parked_blocked(x: float, z: float) -> bool:
	if _marks == null:
		return false
	for c: Array in _marks.parked_free:
		if (c[1] as Rect2).has_point(Vector2(x, z)) and Geometry2D.is_point_in_polygon(Vector2(x, z), c[0]):
			return true
	return false


## Trees thread (F, 2026-11-15: "all our trees look the same"): the kinds of tree the crowns
## take. Each is a silhouette (foliage.gdshader `crown_shape`, from the same crown mesh: no new
## draw call). The kind rides in the instance's custom data (r = kind / 16, g = a seed); nothing
## seasonal is in the instance data (Fable's review, F1): the season is the shader global
## `tree_season` and each kind's colours and fall are the table below, so the prebuilt sectors
## follow the game's date too. Until the bake names a kind per tree (step T1) `_tree_kind`
## guesses one from the scan's shape and the place.
enum TreeKind { LIME, MAPLE, CHESTNUT, PLANE, ROBINIA, OAK, BIRCH, POPLAR, WILLOW, SPRUCE, PINE }
## Per kind: [summer colour, autumn colour, when its leaves start to fall on the season's fall
## (0-1, tree_season.y), how long they take, the share it keeps through winter (oaks keep brown
## leaves)]. The one source: `_tree_look_texture` writes it for foliage.gdshader (`tree_look`).
const TREE_LOOK := {
	TreeKind.LIME: ["#4e8a3b", "#d8b434", 0.2, 0.5, 0.0],
	TreeKind.MAPLE: ["#5d9a44", "#d6a628", 0.35, 0.5, 0.0],
	TreeKind.CHESTNUT: ["#437c36", "#96602e", 0.0, 0.45, 0.0],
	TreeKind.PLANE: ["#6aa64c", "#b08a3c", 0.45, 0.5, 0.0],
	TreeKind.ROBINIA: ["#7aa64e", "#c4b84c", 0.3, 0.5, 0.0],
	TreeKind.OAK: ["#4a7a34", "#9a5a2c", 0.6, 0.5, 0.4],
	TreeKind.BIRCH: ["#7fae52", "#e0c63e", 0.2, 0.45, 0.0],
	TreeKind.POPLAR: ["#5f9640", "#cbb43a", 0.1, 0.45, 0.0],
	TreeKind.WILLOW: ["#8fb35a", "#b0b048", 0.55, 0.5, 0.0],
	TreeKind.SPRUCE: ["#2f5e3a", "#2f5e3a", 1.0, 1.0, 1.0],
	TreeKind.PINE: ["#3d6b3c", "#3d6b3c", 1.0, 1.0, 1.0],
}
## The broadleaf kinds a part of the city picks from, with their weights (Warsaw's centre: limes
## and Norway maples first, then chestnuts, robinias and honey locusts, planes, oaks).
const TREE_POOL := [[TreeKind.LIME, 30], [TreeKind.MAPLE, 24], [TreeKind.CHESTNUT, 12],
		[TreeKind.ROBINIA, 10], [TreeKind.PLANE, 8], [TreeKind.OAK, 8], [TreeKind.BIRCH, 6], [TreeKind.POPLAR, 3],
		[TreeKind.WILLOW, 2]]


## A tree's kind until the map data names one (step T1). The scan says little: its crown radius
## is nearly always a quarter to a third of the height (check_trees found no tree narrower), so
## the shape picks nothing. A conifer is a pine or a spruce by its hash (two in five pines); a
## broadleaf takes one of its place's three kinds (60 / 25 / 15 %), the place a 40 m cell looked up
## through a smooth wobble of up to 12 m so the kinds do not change along straight grid lines; a
## poplar only on a tree over 18 m (a lime otherwise).
func _tree_kind(x: float, z: float, top: float, _radius: float, _base: float, is_needle: bool) -> int:
	var h := fposmod(sin(x * 3.71 + z * 9.13) * 21753.37, 1.0)
	if is_needle:
		return TreeKind.PINE if fposmod(h * 11.3, 1.0) < 0.4 else TreeKind.SPRUCE
	var wx := x + 12.0 * sin(z * 0.031 + 1.7) * cos(x * 0.017)
	var wz := z + 12.0 * sin(x * 0.029 + 0.4) * cos(z * 0.021)
	var cx := floorf(wx / 40.0)
	var cz := floorf(wz / 40.0)
	var pick := 0 if h < 0.6 else (1 if h < 0.85 else 2)
	var kind := _pool_pick(fposmod(sin(cx * 127.1 + cz * 311.7 + pick * 57.3) * 43758.5453, 1.0))
	if kind == TreeKind.POPLAR and top < 18.0:
		return TreeKind.LIME
	return kind


func _pool_pick(r: float) -> int:
	var total := 0
	for row: Array in TREE_POOL:
		total += int(row[1])
	var at := r * total
	for row: Array in TREE_POOL:
		at -= int(row[1])
		if at < 0.0:
			return int(row[0])
	return TreeKind.LIME


## The instance custom data of a tree of `kind`: r its kind, g its seed (h the tree's hash).
func _tree_custom(kind: int, h: float) -> Color:
	return Color(float(kind) / 16.0, fposmod(h * 7.3, 1.0), 0.0, 0.0)


## The instance colour: only the tree's own (a little lighter or darker, warmer or cooler); the
## shader multiplies its kind's leaf colour for the season by it.
func _tree_colour(h: float) -> Color:
	var j := fposmod(h * 31.1, 1.0) - 0.5
	var warm := fposmod(h * 17.9, 1.0) - 0.5
	var v := 1.0 + j * 0.4
	return Color(v * (1.0 + warm * 0.08), v, v * (1.0 - warm * 0.08))


## TREE_LOOK as the shader's 16 x 4 table (rows: summer, autumn, the fall's numbers, blossom).
## Built with the shared materials, so the prebuilt city saves it with them.
func _tree_look_texture() -> ImageTexture:
	var img := Image.create(16, 4, false, Image.FORMAT_RGBA8)
	for kind: int in TREE_LOOK:
		var row: Array = TREE_LOOK[kind]
		img.set_pixel(kind, 0, Color(row[0]))
		img.set_pixel(kind, 1, Color(row[1]))
		img.set_pixel(kind, 2, Color(float(row[2]), float(row[3]), float(row[4]), 0.0))
		img.set_pixel(kind, 3, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


## A small lean (up to 5 degrees, towards a direction of its own) round the tree's foot.
func _tree_lean(h: float) -> Basis:
	var dir := fposmod(h * 57.3, 1.0) * TAU
	return Basis(Vector3(cos(dir), 0.0, sin(dir)), fposmod(h * 91.7, 1.0) * 0.087)


## One GUGiK tree of `real` (data "trees3d", six numbers from `i`) as the city builds it: [x, z, ground,
## crown base, crown top (both over the ground), crown radius, kind, seed, its landmark's re-size or
## []], or [] where nothing grows (`_tree_blocked`). `_build_trees` draws it and `_mark_crowns` puts it
## in the crown grid, so the see-through gate and the drawn crown are the same tree.
func _real_crown(real: Array, crowns: Array, kinds: Array, i: int) -> Array:
	var x := float(real[i])
	var z := float(real[i + 1])
	if _tree_blocked(x, z):
		return []
	var f := float(crowns[i / 6]) / 100.0 if i / 6 < crowns.size() else 1.0
	var base := minf(float(real[i + 4]), float(real[i + 2]) - 1.5)
	var top := base + (float(real[i + 2]) - base) * f
	var radius := float(real[i + 3]) * f
	var is_needle := int(real[i + 5]) == 1
	var h := fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)
	var ground := terrain_height(x, z) - 0.2
	var kind := int(kinds[i / 6]) if i / 6 < kinds.size() else _tree_kind(x, z, top, radius, base, is_needle)
	var set_one := _tree_set_at(x, z)
	if not set_one.is_empty():
		top = float(set_one[2])
		radius = float(set_one[3])
		base = 4.2  # the trunk shows over the bench, the crown spreads over the people on it
		kind = int(set_one[4])
		h = 0.0  # seed 0: the last of its kind to turn
	var leafy := _leafy_tree_at(x, z)
	if leafy.size() > 1:
		top = float(leafy[1])
		radius = float(leafy[2])
		base = float(leafy[3])
		kind = TreeKind.MAPLE
	# Clear of the houses (tree_room.gd): the crown narrower, the foot a step off the wall, or no tree.
	_use_tree_room(real)
	if _tree_room.twin(i):
		return []
	var lean := Vector3.ZERO if kind == TreeKind.POPLAR or kind == TreeKind.SPRUCE else _tree_lean(h) * Vector3(0, (base + top) * 0.5, 0)
	var fit := _tree_room.fit(Vector2(x, z), base, top, maxf(radius, TreeRoom.LEAST), Vector2(lean.x, lean.z))
	if fit.is_empty():
		return []
	if fit[2] < top or fit[3] < radius:
		top = fit[2]
		radius = fit[3]
	return [fit[0], fit[1], ground, base, top, radius, kind, h, set_one]


func _use_tree_room(trees: Array) -> void:
	_tree_room.use(data.get("buildings", []), _lod2_footprints, data.get("lamps", []), _extra_lamps, trees,
			data.get("lines", []), _tree_pits())


## Where no tree grows whatever the scan says: the stairs down to a passage or a station (a tree there took its height
## from the pit's floor, and its crown came through the glass at Ratusz), and under a stop's shelter.
func _tree_pits() -> Array[PackedVector2Array]:
	if is_same(_pits_of, data):
		return _pits
	_pits_of = data
	_pits = []
	for sk: Dictionary in SUNKEN:
		if sk.has("b") and not sk.get("raise", false) and float(sk.get("drop", 0.0)) > 1.0:
			_pits.append(PackedVector2Array(sk["ring"]))
	var rows: Array = data.get("shelters", [])
	for i in range(0, rows.size() - 2, 3):
		_pits.append(PropRoom.corners(Vector2(rows[i], rows[i + 1]), float(rows[i + 2]), PropRoom.HALF[&"shelter"]))
	return _pits


var _pits: Array[PackedVector2Array] = []
var _pits_of := {}


## The LEAFY_TREES row of the scanned tree at this spot, or [].
func _leafy_tree_at(x: float, z: float) -> Array:
	for row: Array in LEAFY_TREES:
		if Vector2(x, z).distance_squared_to(row[0]) < 0.36:
			return row
	return []


## F 2026-12-19 (a build 20 tester: driving through the Powiśle park, big crowns hide the car): the
## sector's crowns into the crown grid (`crown_covers`, follow_camera.gd `covered`), each cell under a
## crown keeping the lowest crown base and the highest top over it. Marked with the roofs (the runtime
## path's roofs-only pass, the prebuilt bake), so both city paths hold it before a sector is drawn.
## The marked disc is CROWN_REACH of the crown's radius: the crown's ragged rim doesn't hide a car.
## Min and max: a tree two sectors' files both hold marks the same cells the same.
func _mark_crowns() -> void:
	if _crown.size() != _roof_nx * _roof_nz * 2:
		return
	var real: Array = data.get("trees3d", [])
	var crowns: Array = data.get("trees3d_crown", [])
	var kinds: Array = data.get("trees3d_kind", [])
	for i in range(0, real.size() - 5, 6):
		var one := _real_crown(real, crowns, kinds, i)
		if one.is_empty():
			continue
		var reach: float = float(one[5]) * CROWN_REACH
		var lo := clampi(floori((float(one[2]) + float(one[3]) - CROWN_Y0) / CROWN_STEP), 1, 254)
		var hi := clampi(ceili((float(one[2]) + float(one[4]) - CROWN_Y0) / CROWN_STEP), lo + 1, 255)
		var cx: float = one[0]
		var cz: float = one[1]
		var i0 := maxi(floori((cx - reach - _roof_x0) / ROOF_CELL), 0)
		var i1 := mini(floori((cx + reach - _roof_x0) / ROOF_CELL), _roof_nx - 1)
		var j0 := maxi(floori((cz - reach - _roof_z0) / ROOF_CELL), 0)
		var j1 := mini(floori((cz + reach - _roof_z0) / ROOF_CELL), _roof_nz - 1)
		for j in range(j0, j1 + 1):
			for k in range(i0, i1 + 1):
				# the cell's nearest point to the crown's middle within the reach
				var nx := clampf(cx, _roof_x0 + k * ROOF_CELL, _roof_x0 + (k + 1) * ROOF_CELL)
				var nz := clampf(cz, _roof_z0 + j * ROOF_CELL, _roof_z0 + (j + 1) * ROOF_CELL)
				if Vector2(nx - cx, nz - cz).length() > reach:
					continue
				var at := (j * _roof_nx + k) * 2
				var was_lo := _crown[at]
				_crown[at] = lo if was_lo == 0 else mini(was_lo, lo)
				_crown[at + 1] = maxi(_crown[at + 1], hi)


func _crown_cell(x: float, z: float) -> int:
	var i := floori((x - _roof_x0) / ROOF_CELL)
	var j := floori((z - _roof_z0) / ROOF_CELL)
	if i < 0 or j < 0 or i >= _roof_nx or j >= _roof_nz or _crown.is_empty():
		return -1
	return (j * _roof_nx + i) * 2


## Whether a tree crown hangs over this ground point, so its trunk may stand there.
func crown_over(x: float, z: float) -> bool:
	var at := _crown_cell(x, z)
	return at >= 0 and _crown[at] != 0


## Whether a tree crown fills the point (x, y, z) (the crown grid, `_mark_crowns`): its cell lies under
## a crown whose band (base to top) holds y. follow_camera.gd `covered` asks it along the view ray.
func crown_covers(x: float, y: float, z: float) -> bool:
	var at := _crown_cell(x, z)
	if at < 0:
		return false
	var lo := _crown[at]
	return lo != 0 and y >= CROWN_Y0 + lo * CROWN_STEP and y <= CROWN_Y0 + _crown[at + 1] * CROWN_STEP


## Street trees that stand right by the camera (the night reel's Mokotowska, F 2026-12-23): drawn with
## `_leafy_mesh` and `_branching_trunk_mesh` instead of the plain crown and post. [spot] keeps the scanned
## size; [spot, top, radius, crown base] (metres) is a clipped globe maple as in the September 2026 photos.
## Everywhere else the plain crown is right: this one costs about twenty times its triangles.
const LEAFY_TREES := [
	[Vector2(-367.8, 1463.4), 5.6, 1.9, 2.3],
	[Vector2(-366.3, 1476.4), 5.0, 1.7, 2.2],
	[Vector2(-363.0, 1463.5)],
	[Vector2(-355.5, 1451.8)],
	[Vector2(-389.8, 1530.5), 4.8, 1.6, 2.1],
	[Vector2(-446.3, 1587.6)],
	[Vector2(-440.5, 1593.7)],
	[Vector2(-468.8, 1679.5)],
	[Vector2(-476.3, 1697.1)],
	[Vector2(-484.1, 1714.9)],
]


func _build_trees() -> void:
	var stems := PackedInt32Array()
	var broad_posts := PackedInt32Array()
	var needle_posts := PackedInt32Array()
	var leafy_posts := PackedInt32Array()
	var list: Array = data.get("trees", [])
	var all_spots: Array[Transform3D] = []
	var broad: Array[Transform3D] = []
	var broad_col: Array[Color] = []
	var broad_kind: Array[Color] = []
	var needle: Array[Transform3D] = []
	var needle_col: Array[Color] = []
	var needle_kind: Array[Color] = []
	var kinds: Array = data.get("trees3d_kind", [])
	for i in range(0, list.size() - 3, 4):
		var x := float(list[i])
		var z := float(list[i + 1])
		if _tree_blocked(x, z):
			continue
		var s := float(list[i + 2])
		var h := fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)
		var t := Transform3D(Basis(Vector3.UP, h * TAU).scaled(Vector3(s, s * (0.9 + h * 0.3), s)), Vector3(x, terrain_height(x, z) - 0.2, z))
		all_spots.append(t)
		var osm_kind := _tree_kind(x, z, 10.0 * s, 3.0 * s, 3.0 * s, int(list[i + 3]) == 1)
		var sy := t.basis.get_scale().y
		var top := (7.4 if osm_kind >= TreeKind.SPRUCE else 6.51) * sy
		var row := _posts.tree(t.origin, top, s * RoadPosts.trunk_radius(0.3, 0.22, 2.8 * sy), 2.8 * sy) if _owns(Vector2(x, z)) else -1
		stems.append(row)
		if osm_kind >= TreeKind.SPRUCE:
			needle_posts.append(row)
			needle.append(t)
			needle_col.append(_tree_colour(h))
			needle_kind.append(_tree_custom(osm_kind, h))
		else:
			broad.append(t)
			broad_col.append(_tree_colour(h))
			broad_kind.append(_tree_custom(osm_kind, h))
			broad_posts.append(row)

	# GUGiK trees from the 2023 laser scan: each crown is stretched to the tree's real
	# radius and spans its real crown base to its top; the trunk fills the gap below.
	var real: Array = data.get("trees3d", [])
	# Loop 3b-2: each crown's scale in hundredths (bake_osm.py crown_scales: 75 within 12 m of
	# a road, full size in the parks); its radius and depth shrink, its base stays (it still
	# clears a bus).
	var crowns: Array = data.get("trees3d_crown", [])
	var real_trunks: Array[Transform3D] = []
	var leafy: Array[Transform3D] = []
	var leafy_col: Array[Color] = []
	var leafy_kind: Array[Color] = []
	var leafy_trunks: Array[Transform3D] = []
	for i in range(0, real.size() - 5, 6):
		var one := _real_crown(real, crowns, kinds, i)
		if one.is_empty():
			continue
		var x: float = one[0]
		var z: float = one[1]
		var ground: float = one[2]
		var base: float = one[3]
		var top: float = one[4]
		var radius: float = one[5]
		var kind: int = one[6]
		var h: float = one[7]
		var set_one: Array = one[8]
		var is_needle := kind >= TreeKind.SPRUCE
		# Crown meshes in model space: broadleaf spans y 2.09-6.51 at radius 2.3, conifer 1.6-7.4 at 2.2.
		var low := 1.6 if is_needle else 2.09
		var sy := (top - base) / (5.8 if is_needle else 4.42)
		var sxz := clampf(radius / (2.2 if is_needle else 2.3), 0.45, 7.0)

		var lean := _tree_lean(h) if kind != TreeKind.POPLAR and kind != TreeKind.SPRUCE else Basis.IDENTITY
		var foot := Vector3(x, ground, z)
		var t := Transform3D(lean * Basis(Vector3.UP, h * TAU).scaled(Vector3(sxz, sy, sxz)),
				foot + lean * Vector3(0, base - low * sy, 0))
		# a re-sized tree keeps a fresh olive green (F's November photo of the oak), not seed 0's dark
		var colour := _tree_colour(h) if set_one.is_empty() else Color(0.95, 1.12, 0.8)
		var trunk_h := base + (top - base) * 0.3
		var girth := clampf(0.55 + top / 28.0, 0.6, 1.7)
		var radius_at_bumper := girth * RoadPosts.trunk_radius(0.3, 0.22, trunk_h)
		var leafy_tree := not is_needle and not _leafy_tree_at(float(real[i]), float(real[i + 1])).is_empty()
		if leafy_tree:
			trunk_h = base + 0.15
			girth = 0.6 + top / 16.0
			var y := clampf(0.8 * 2.8 / maxf(trunk_h, 0.01), 0.0, 2.8)
			radius_at_bumper = girth * (lerpf(0.2, 0.13, y / 0.22) if y < 0.22 else lerpf(0.13, 0.11, clampf((y - 0.22) / 1.28, 0.0, 1.0)))
		var stem_centre := foot if leafy_tree else foot + lean * Vector3(0, trunk_h * 0.5, 0)
		var drawn := _owns(Vector2(x, z)) and _owns(Vector2(stem_centre.x, stem_centre.z))
		var row := _posts.tree(foot, top, radius_at_bumper, trunk_h) if drawn else -1
		# The mesh follows the kind (the needle flag only when no kind is stored).
		if is_needle:
			needle_posts.append(row)
			needle.append(t)
			needle_col.append(colour)
			needle_kind.append(_tree_custom(kind, h))
		elif leafy_tree:
			leafy_posts.append(row)
			leafy.append(t)
			leafy_col.append(Color(1.13, 1.18, 0.88))  # golden, not the maples' orange
			leafy_kind.append(_tree_custom(kind, h))
			# The branching trunk is 2.8 m to its fork, which stands at the crown's foot.
			var stem := (base + 0.15) / 2.8
			leafy_trunks.append(Transform3D(lean * Basis(Vector3.UP, h * TAU).scaled(Vector3(0.6 + top / 16.0, stem, 0.6 + top / 16.0)),
					foot))
			continue
		else:
			broad.append(t)
			broad_col.append(colour)
			broad_kind.append(_tree_custom(kind, h))
			broad_posts.append(row)
		stems.append(row)
		real_trunks.append(Transform3D(lean * Basis(Vector3.UP, h * TAU).scaled(Vector3(girth, trunk_h / 2.8, girth)),
				stem_centre))

	_make_shared()
	var lifted: Array[Transform3D] = []
	for t in all_spots:
		lifted.append(Transform3D(t.basis, t.origin + Vector3(0, 1.4 * t.basis.get_scale().y, 0)))
	lifted.append_array(real_trunks)
	var no_colours: Array[Color] = []
	_tree_multimesh(_shared["trunk"], _shared["trunk_mat"], lifted, no_colours, [], null, &"", null, [], stems, PackedInt32Array(), &"trunk")
	_tree_multimesh(_shared["broadleaf"], leaf_material, broad, broad_col, broad_kind, null, &"", _shared["broadleaf_shadow"], [], broad_posts, PackedInt32Array(), &"crown")
	_tree_multimesh(_shared["conifer"], leaf_material, needle, needle_col, needle_kind, null, &"", null, [], needle_posts, PackedInt32Array(), &"crown")
	_tree_multimesh(_shared["leafy_trunk"], _shared["trunk_mat"], leafy_trunks, no_colours, [], null, &"", null, [], leafy_posts, PackedInt32Array(), &"trunk")
	_tree_multimesh(_shared["leafy"], leaf_material, leafy, leafy_col, leafy_kind, null, &"", _shared["broadleaf_shadow"], [], leafy_posts, PackedInt32Array(), &"crown")


## Loop 3c: the materials and meshes of the trees, lamps, signals, parked cars, props, lamp
## halos and neon signs, made once for the whole city (every sector's MultiMeshes share them;
## tools/bake_city.gd saves them once under map/shared/). The leaves and the parked cars'
## paint are `fade_materials` (the see-through hole round the car).
func _make_shared() -> void:
	HouseTypes.data()  # warm district records before runtime sector workers read them
	if not _shared.is_empty():
		return
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.22
	trunk.bottom_radius = 0.3
	trunk.height = 2.8
	trunk.radial_segments = 5
	trunk.rings = 1
	_shared["trunk"] = trunk
	leaf_material = ShaderMaterial.new()
	leaf_material.shader = load("res://shaders/foliage.gdshader")
	leaf_material.set_shader_parameter("tree_look", _tree_look_texture())
	# The trunks: the crowns' shader (so the tunnel cutaway takes them too), without the sway and
	# the lumps, in the bark colour.
	var trunk_mat := ShaderMaterial.new()
	trunk_mat.shader = leaf_material.shader
	trunk_mat.set_shader_parameter("sway", 0.0)
	trunk_mat.set_shader_parameter("tint", Vector3(0.369, 0.275, 0.212))  # #5e4636
	_shared["trunk_mat"] = trunk_mat
	_shared["broadleaf"] = _broadleaf_mesh()
	_shared["broadleaf_shadow"] = _broadleaf_mesh(false, false)
	broadleaf_mesh = _shared["broadleaf"]
	_shared["conifer"] = _conifer_mesh()
	_shared["leafy"] = _leafy_mesh()
	_shared["leafy_trunk"] = _branching_trunk_mesh()

	var metal := StandardMaterial3D.new()
	metal.vertex_color_use_as_albedo = true
	metal.vertex_color_is_srgb = true
	metal.roughness = 0.7
	_shared["metal"] = metal
	_shared["lamp"] = FurnitureModels.led_single()
	_shared["lantern"] = FurnitureModels.lantern()
	_shared["candelabra"] = FurnitureModels.candelabra()
	_shared["kp_lamp"] = FurnitureModels.kp_lamp()
	_shared["bent_arm"] = FurnitureModels.bent_arm()
	_shared["single_pendant"] = FurnitureModels.single_pendant()
	_shared["double_pendant"] = FurnitureModels.double_pendant()
	var fixture := FurnitureModels.fixture_material()
	_shared["fixture"] = fixture
	cut_materials = [leaf_material, trunk_mat, fixture]
	var signal_mesh := SurfaceTool.new()
	signal_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := Color("#26282b")
	_box(signal_mesh, Vector3(0, 1.8, 0), Vector3(0.14, 3.6, 0.14), dark)
	_box(signal_mesh, Vector3(0, 3.35, 0.2), Vector3(0.34, 1.0, 0.28), dark)
	_box(signal_mesh, Vector3(0, 3.65, 0.35), Vector3(0.16, 0.16, 0.04), Color("#c8432f"))
	_box(signal_mesh, Vector3(0, 3.05, 0.35), Vector3(0.16, 0.16, 0.04), Color("#4f9a52"))
	_shared["signal"] = signal_mesh.commit()
	_shared["bollard"] = RoadPosts.bollard_mesh()
	_shared["parked"] = Models.parked_mesh()
	var car_paint := leaf_material.duplicate() as ShaderMaterial
	car_paint.set_shader_parameter("sway", 0.0)
	_shared["car_paint"] = car_paint
	cut_materials.append(car_paint)
	fade_materials.clear()
	fade_materials.append(leaf_material)
	fade_materials.append(car_paint)
	# W4 of the walls look: the panels' material (its rows texture made here from the palette's
	# looks, as the trees' look texture is) and box; made under every look, used under panels.
	panel_material = ShaderMaterial.new()
	panel_material.shader = load("res://shaders/panel.gdshader")
	panel_material.set_shader_parameter("rows", PanelRule.rows_texture(CityBarriers.fence_v2))
	_shared["panel"] = panel_material
	# The chain stores' fronts: chain_front.gdshader (lit glass, glowing word and mark at night, cut by
	# the occlusion ghost with the wall they hang on, OP21-F1), its own material so the prebuilt
	# sectors refer to shared/chain_front.res (front_walls.gd skips it); main.gd _update_ghost feeds it.
	chain_front_material = ShaderMaterial.new()
	chain_front_material.shader = GpuQuirks.chain_front_shader()
	_shared["chain_front"] = chain_front_material
	street_ads_material = StreetAds.material()
	_shared["street_ads"] = street_ads_material
	_shared["panel_box"] = panel_box()
	fade_materials.append(panel_material)
	# W9: the walls' slogans and banners: wall_mark.gdshader with the atlas WallMarks draws (only under
	# a look with marks: a classic city has no atlas).
	marks_material = null
	if Solidity.barrier_look() != &"classic":
		marks_material = ShaderMaterial.new()
		marks_material.shader = load("res://shaders/wall_mark.gdshader")
		marks_material.set_shader_parameter("poster", WallMarks.atlas_texture())
		_shared["wall_marks"] = marks_material

	var halo := ShaderMaterial.new()
	halo.shader = load("res://shaders/glow.gdshader")
	halo.set_shader_parameter("billboard", true)
	halo.set_shader_parameter("radial", true)
	halo.set_shader_parameter("lift", 1.5)
	halo.set_shader_parameter("small_px", AVIATION_PX)  # night plan C1: the aviation lamps' least size
	halo.render_priority = 1
	cut_materials.append(halo)
	_shared["halo"] = halo
	_shared["halo_quad"] = halo_quad(4.6)
	var neon := ShaderMaterial.new()
	neon.shader = load("res://shaders/neon.gdshader")
	neon.set_shader_parameter("words", Neon.atlas())
	neon.set_shader_parameter("rows", float(Neon.all_words().size()))
	_shared["neon"] = neon
	_shared["neon_quad"] = Neon.quad()

	# Benches, bins, racks, columns: vertex colours in sRGB, as the lamps (fixture.gdshader, with no
	# lamp head), so the tunnel cutaway takes them too (F, 2026-11-08; was a StandardMaterial3D).
	var prop_metal := ShaderMaterial.new()
	prop_metal.shader = fixture.shader
	_shared["prop_metal"] = prop_metal
	cut_materials.append(prop_metal)
	var bench := SurfaceTool.new()
	bench.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color("#8b6a48")
	_box(bench, Vector3(0, 0.45, 0), Vector3(1.7, 0.08, 0.5), wood)
	_box(bench, Vector3(0, 0.78, 0.22), Vector3(1.7, 0.36, 0.07), wood)
	for x in [-0.7, 0.7]:
		_box(bench, Vector3(x, 0.22, 0), Vector3(0.08, 0.44, 0.45), Color("#2e3033"))
	_shared["bench"] = bench.commit()
	# The Chopin bench: black granite, a plain seat and a low back, the steel button on the arm.
	var chopin := SurfaceTool.new()
	chopin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var granite := Color("#26282b")
	_box(chopin, Vector3(0, 0.3, 0), Vector3(1.8, 0.6, 0.5), granite)
	_box(chopin, Vector3(0, 0.8, 0.22), Vector3(1.8, 0.4, 0.1), granite)
	_box(chopin, Vector3(0.82, 0.64, -0.1), Vector3(0.14, 0.04, 0.14), Color("#c4c8cc"))
	_shared["bench_chopin"] = chopin.commit()
	_shared["bin"] = FurnitureModels.litter_bin()
	var rack := SurfaceTool.new()
	rack.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [-0.9, -0.3, 0.3, 0.9]:
		_box(rack, Vector3(0, 0.45, z), Vector3(0.7, 0.07, 0.07), Color("#8c9096"))
		for x in [-0.33, 0.33]:
			_box(rack, Vector3(x, 0.22, z), Vector3(0.06, 0.45, 0.06), Color("#8c9096"))
	_shared["rack"] = rack.commit()
	# Advertising column: green foot and cap, a poster band tinted per column.
	var column := SurfaceTool.new()
	column.begin(Mesh.PRIMITIVE_TRIANGLES)
	var green := Color("#2f5a46")
	_cylinder(column, Vector3.ZERO, 0.66, 0.5, 10, green)
	_cylinder(column, Vector3(0, 0.5, 0), 0.6, 2.4, 10, Color.WHITE)
	_cylinder(column, Vector3(0, 2.9, 0), 0.7, 0.18, 10, green)
	_cylinder(column, Vector3(0, 3.08, 0), 0.45, 0.35, 8, green)
	_cylinder(column, Vector3(0, 3.43, 0), 0.12, 0.3, 6, Color("#c9a24a"))
	_shared["column"] = column.commit()
	# Bus and tram shelter: Warsaw's standard glass shelter, as street photos at our own stops
	# show it (Mapillary 2021-2026, the buses thread, 2026-11-07; first built 2026-10-30, red frame
	# from the Rondo photos 2026-10-31). A flat pale glass roof on thin silver posts with a red
	# edge all round it; at each end a red loop (front post, roof edge, back post) round the end
	# panel: glass at the -x end, a lit two-sided poster panel (SHELTER_POSTER, glowing at night,
	# fixture.gdshader) at the +x end; a glass back with a bench before it; the stop's name plate
	# hanging under the roof's front edge. The stop's pole stands at the kerb before the -x end:
	# red, the blue D-15 sign on top, the timetable case below. The road is on its -z side. The
	# footprint (4.3 x 1.95 m round the origin) is unchanged: snap_props.py and the collider use it.
	var shelter := SurfaceTool.new()
	shelter.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glass := Color("#b8d3df")
	var silver := Color("#a9aeb4")
	var red := Color("#c8282a")
	# The roof: a glass plate and the red edge round it (thicker along the front).
	_box(shelter, Vector3(0, 2.52, 0.08), Vector3(4.24, 0.05, 1.89), Color("#bccdd5"))
	_box(shelter, Vector3(0, 2.5, -0.88), Vector3(4.3, 0.14, 0.05), red)
	_box(shelter, Vector3(0, 2.52, 1.04), Vector3(4.3, 0.08, 0.05), red)
	for x: float in [-2.13, 2.13]:
		_box(shelter, Vector3(x, 2.52, 0.08), Vector3(0.05, 0.08, 1.95), red)
		# The end's red loop: a front and a back post, a sill, and a bevel at the top corners
		# (the real frame is rounded there).
		_box(shelter, Vector3(x, 1.2, -0.78), Vector3(0.06, 2.3, 0.06), red)
		_box(shelter, Vector3(x, 1.2, 0.94), Vector3(0.06, 2.3, 0.06), red)
		_box(shelter, Vector3(x, 0.06, 0.08), Vector3(0.06, 0.06, 1.72), red)
		_box(shelter, Vector3(x, 2.38, -0.72), Vector3(0.06, 0.12, 0.14), red)
		_box(shelter, Vector3(x, 2.38, 0.88), Vector3(0.06, 0.12, 0.14), red)
	# The back and the -x end are clear glass (31 Dec 2026): from behind the car a pale pane was a
	# white box by the road. What is seen of real glass is its frame and the frosted bands across it,
	# so only those are drawn and the street shows through.
	_box(shelter, Vector3(0, 0.15, 0.92), Vector3(4.2, 0.06, 0.06), silver)
	_box(shelter, Vector3(0, 2.3, 0.92), Vector3(4.2, 0.05, 0.05), silver)
	for y: float in [0.62, 1.42]:
		_box(shelter, Vector3(0, y, 0.92), Vector3(4.2, 0.07, 0.02), glass)
		_box(shelter, Vector3(-2.13, y, 0.08), Vector3(0.02, 0.07, 1.66), glass)
	for x: float in [-0.7, 0.7]:
		_box(shelter, Vector3(x, 1.26, 0.95), Vector3(0.07, 2.5, 0.07), silver)
	# The network map in the back's middle bay, and the lit case at the +x end with a poster on each
	# face (one box through the case, seen on both sides): a dark frame, a sun over a two-tone ground.
	var case := Color("#2b2f34")
	_box(shelter, Vector3(1.36, 1.3, 0.93), Vector3(0.86, 1.24, 0.05), case)
	_box(shelter, Vector3(1.36, 1.3, 0.93), Vector3(0.76, 1.12, 0.12), Color("#e7e4d6"))
	_box(shelter, Vector3(1.36, 1.42, 0.93), Vector3(0.5, 0.05, 0.19), Color("#3f74b5"))
	_box(shelter, Vector3(1.3, 1.36, 0.93), Vector3(0.05, 0.62, 0.19), red)
	_box(shelter, Vector3(2.08, 1.22, 0.1), Vector3(0.14, 1.9, 1.32), case)
	_box(shelter, Vector3(2.08, 1.3, 0.1), Vector3(0.21, 1.6, 1.14), SHELTER_POSTER[0])
	_box(shelter, Vector3(2.08, 0.74, 0.1), Vector3(0.28, 0.44, 1.07), SHELTER_POSTER[2])
	_box(shelter, Vector3(2.08, 1.56, 0.1), Vector3(0.28, 0.52, 0.52), SHELTER_POSTER[1])
	_box(shelter, Vector3(2.08, 0.72, 0.1), Vector3(0.35, 0.1, 0.8), SHELTER_POSTER[1])
	# The bench before the back glass.
	_box(shelter, Vector3(-0.3, 0.46, 0.62), Vector3(2.4, 0.06, 0.38), Color("#5c6168"))
	for x: float in [-1.3, 0.7]:
		_box(shelter, Vector3(x, 0.22, 0.62), Vector3(0.06, 0.44, 0.3), silver)
	# The stop's name plate under the roof's front edge: pale, a dark line of lettering.
	_box(shelter, Vector3(-1.0, 2.3, -0.84), Vector3(1.4, 0.24, 0.04), Color("#eeeeea"))
	_box(shelter, Vector3(-1.05, 2.3, -0.84), Vector3(1.0, 0.07, 0.06), Color("#2b2e33"))
	_box(shelter, Vector3(-0.42, 2.3, -0.84), Vector3(0.14, 0.12, 0.06), Color("#2b2e33"))
	# The stop's pole at the kerb before the -x end: red, the blue D-15 square with a white bus on
	# top, the timetable case (a pale frame round the white sheets) at eye height.
	_box(shelter, Vector3(-2.55, 1.4, -0.72), Vector3(0.08, 2.8, 0.08), red)
	_box(shelter, Vector3(-2.55, 2.55, -0.72), Vector3(0.58, 0.58, 0.05), Color("#1f5fae"))
	_box(shelter, Vector3(-2.55, 2.57, -0.72), Vector3(0.34, 0.2, 0.08), Color("#f2f2ee"))
	_box(shelter, Vector3(-2.55, 2.44, -0.72), Vector3(0.3, 0.05, 0.08), Color("#f2f2ee"))
	_box(shelter, Vector3(-2.55, 1.55, -0.72), Vector3(0.5, 0.72, 0.07), Color("#d2d4d6"))
	_box(shelter, Vector3(-2.55, 1.55, -0.72), Vector3(0.42, 0.62, 0.09), Color("#f6f4ec"))
	_box(shelter, Vector3(-2.55, 1.8, -0.72), Vector3(0.42, 0.06, 0.092), Color("#f2c12e"))
	_shared["shelter"] = FurnitureModels.mark_glow(shelter.commit(), SHELTER_POSTER)


## W4 of the walls look (docs/design/walls-true-to-life.md 6.4): the panels' one mesh, a unit box
## without a bottom (x 0..1 along the line, y 0..1 up, z -0.5..0.5 across; four sides and the
## top, 10 triangles), each face with its own normal.
static func panel_box() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := [
		[Vector3(0, 0, 0.5), Vector3(1, 0, 0.5), Vector3(1, 1, 0.5), Vector3(0, 1, 0.5), Vector3(0, 0, 1)],
		[Vector3(1, 0, -0.5), Vector3(0, 0, -0.5), Vector3(0, 1, -0.5), Vector3(1, 1, -0.5), Vector3(0, 0, -1)],
		[Vector3(0, 0, -0.5), Vector3(0, 0, 0.5), Vector3(0, 1, 0.5), Vector3(0, 1, -0.5), Vector3(-1, 0, 0)],
		[Vector3(1, 0, 0.5), Vector3(1, 0, -0.5), Vector3(1, 1, -0.5), Vector3(1, 1, 0.5), Vector3(1, 0, 0)],
		[Vector3(0, 1, 0.5), Vector3(1, 1, 0.5), Vector3(1, 1, -0.5), Vector3(0, 1, -0.5), Vector3(0, 1, 0)],
	]
	for f: Array in faces:
		st.set_normal(f[4])
		# Godot draws a clockwise triangle as its front: each face is listed counter-clockwise
		# from outside, so it goes 0, 2, 1.
		for k: int in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(f[k])
	return st.commit()


## W4: the panel pieces of the last build_barriers (city_barriers.gd panel_tiles; none unless the
## barrier look is panels) as one MultiMesh per 512 m tile, `Panels`, under the sector's root (or
## `Panels_i_j` under the map, the whole city in one build): the panel box in panel_material, the
## buffer as the builder wrote it (instance_buffers.gd), its bounds stored (a saved MultiMesh does
## not recompute them), no shadow, physics interpolation off (a static node). The tile's
## `panels` meta (per soft line its stable id, first instance and pieces, every instance's panel
## index: soft_things.gd's panels, for W6's broken looks) on the sector's root, and on the node
## itself when the whole city is built at once (`build` makes the shared things later, at the
## trees, so they are made here first when there are pieces; nothing changes under the other looks).
func _build_panels() -> void:
	var tiles: Dictionary = barriers.panel_tiles
	if tiles.is_empty():
		return
	_make_shared()
	for key: Vector2i in tiles:
		var t = tiles[key]
		var n: int = t.buf.size() / CityBarriers.PANEL_FLOATS
		if n == 0:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = _shared["panel_box"]
		mm.instance_count = n
		InstanceBuffers.send(mm.get_rid(), t.buf)
		var bounds := (t.box as AABB).grow(PanelRule.BOUNDS_TOLERANCE)
		mm.custom_aabb = bounds
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Panels" if _in_sector else "Panels_%d_%d" % [key.x, key.y]
		mmi.multimesh = mm
		mmi.material_override = panel_material
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mmi.set_meta(&"panel_pieces", n)
		mmi.set_meta(BarrierCull.META, t.cells.packed(bounds, PanelRule.BOUNDS_TOLERANCE))
		if _in_sector:
			_out.set_meta(&"panels", t.meta())
		else:
			mmi.set_meta(&"panels", t.meta())
		_out.add_child(mmi)


## W9 (walls doc 6.8): the slogan and banner quads of the last build_barriers (city_barriers.gd
## `mark_tiles`; none unless the barrier look is typed or panels) as one MeshInstance3D per 512 m tile,
## `Slogans` under the sector's root (or `Slogans_i_j` under the map, the whole city in one build): one
## surface, wall_mark.gdshader's shared material (`wall_marks`, `marks_material`), no shadow. One draw
## call a sector with any in view; none for a sector without a slogan or banner.
func _build_marks() -> void:
	var tiles: Dictionary = barriers.mark_tiles
	if tiles.is_empty():
		return
	_make_shared()
	for key: Vector2i in tiles:
		var t = tiles[key]
		if t.quads == 0:
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = t.verts
		arrays[Mesh.ARRAY_NORMAL] = t.norms
		arrays[Mesh.ARRAY_TEX_UV] = t.uvs
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mi := MeshInstance3D.new()
		mi.name = "Slogans" if _in_sector else "Slogans_%d_%d" % [key.x, key.y]
		mi.mesh = mesh
		mi.material_override = _shared["wall_marks"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta(&"slogan_quads", t.quads)
		mi.set_meta(BarrierCull.META, t.cells.packed(t.box))
		_out.add_child(mi)


func _tree_multimesh(mesh: Mesh, material: Material, spots: Array[Transform3D], colours: Array[Color],
		custom: Array[Color] = [], parent: Node = null, tag := &"", shadow_mesh: Mesh = null,
		tile_origins: Array[Vector3] = [], post_slots := PackedInt32Array(),
		wet_offsets := PackedInt32Array(), post_kind := &"") -> Array[MultiMeshInstance3D]:
	var made: Array[MultiMeshInstance3D] = []
	# One MultiMesh per tile, so off-screen tiles are skipped.
	var tiles := {}
	for i in spots.size():
		var o := spots[i].origin if tile_origins.is_empty() else tile_origins[i]
		var key := Vector2i(floori(o.x / INSTANCE_TILE), floori(o.z / INSTANCE_TILE))
		if _in_sector and key != _sector and note_reach == 0:
			continue  # loop 3c: another sector's tile (step 4's check keeps the tiles round it)
		if not tiles.has(key):
			tiles[key] = []
		(tiles[key] as Array).append(i)
	# A heavy tile in four (always for the tagged parked cars: `soft_cars` names their cell).
	var per := _triangles_of(mesh)
	var batches: Array = []  # [the tag's key, members]
	for key: Vector2i in tiles:
		if tag == &"" and (tiles[key] as Array).size() * per <= INSTANCE_SPLIT:
			batches.append([key, tiles[key]])
			continue
		var cells := {}
		for i: int in tiles[key]:
			var o := spots[i].origin if tile_origins.is_empty() else tile_origins[i]
			var cell := instance_cell(o)
			if not cells.has(cell):
				cells[cell] = []
			(cells[cell] as Array).append(i)
		for cell: Vector2i in cells:
			batches.append([cell, cells[cell]])
	for batch: Array in batches:
		var key: Vector2i = batch[0]
		var members: Array = batch[1]
		var mm := _tile_multimesh(mesh, spots, colours, custom, members)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = material
		if shadow_mesh != null:
			# Perf thread (2026-11-19): the tile's shadow twin, the same instances with `shadow_mesh`,
			# drawing only into the shadow map; the tile itself stops casting (the note above `set_tree_detail`).
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var twin := MultiMeshInstance3D.new()
			twin.multimesh = _tile_multimesh(shadow_mesh, spots, colours, custom, members)
			twin.material_override = material
			twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			(parent if parent != null else _out).add_child(twin)
			if post_kind != &"":
				twin.set_meta(RoadPosts.KIND_META, post_kind)
			if not post_slots.is_empty():
				_posts.draw(twin, members, post_slots, wet_offsets)
		if tag != &"":
			mmi.set_meta(tag, key)  # step 8a: the parked cars' tile (soft_things.gd moves a pushed one)
		if note_solids:
			# Step 4: the instances for check_colliders.gd (a headless run keeps no MultiMesh data).
			var placed: Array[Transform3D] = []
			for i: int in members:
				placed.append(spots[i])
			mmi.set_meta(&"r2_spots", placed)
		(parent if parent != null else _out).add_child(mmi)
		if post_kind != &"":
			mmi.set_meta(RoadPosts.KIND_META, post_kind)
		if not post_slots.is_empty():
			_posts.draw(mmi, members, post_slots, wet_offsets)
		made.append(mmi)
	return made


## A faceted crown: an icosahedron cut once (an icosphere), stretched a little, flat-shaded.
## Perf thread: `cut` false keeps the 20 faces (the simple crown, `set_tree_detail`); `limbs` false
## leaves the limbs out (with `cut` false: the crowns' shadow twins, `_tree_multimesh`'s shadow_mesh).
func _broadleaf_mesh(cut := true, limbs := true) -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
			Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
			Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var faces := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4],
			[11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
			[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var centre := Vector3(0, 4.3, 0)
	var stretch := Vector3(2.4, 2.6, 2.4)
	# Trees thread: each face cut in four (42 corners, 80 faces), so the shader's silhouettes
	# (foliage.gdshader crown_shape) have corners to bend; the 12 of the old one could not.
	var tris: Array = []
	for f in faces:
		var a: Vector3 = (v[f[0]] as Vector3).normalized()
		var b: Vector3 = (v[f[1]] as Vector3).normalized()
		var c: Vector3 = (v[f[2]] as Vector3).normalized()
		var ab := (a + b).normalized()
		var bc := (b + c).normalized()
		var ca := (c + a).normalized()
		if not cut:
			tris.append([a, b, c])
			continue
		tris.append_array([[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# CUSTOM0: a limb vertex's centre line point and half width in world metres (none on the crown).
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	st.set_custom(0, Color(0, 0, 0, 0))
	for f: Array in tris:
		var a: Vector3 = centre + (f[0] as Vector3) * stretch
		var b: Vector3 = centre + (f[1] as Vector3) * stretch
		var c: Vector3 = centre + (f[2] as Vector3) * stretch
		var n := (b - a).cross(c - a).normalized()
		if n.dot((a + b + c) / 3.0 - centre) < 0.0:
			n = -n
		_tri(st, a, b, c, n, Color.WHITE)
	# Trees thread: the limbs inside the crown (UV 1, 1 marks them for foliage.gdshader): a leader
	# and five limbs from the crown's foot (Fable's review: six rods, 36 triangles). The shader
	# moves their centre lines into the kind's silhouette and gives them a width in world metres;
	# hidden in a full crown, they show as it thins and are the whole of a bare tree.
	if not limbs:
		return st.commit()
	var foot := Vector3(0, 1.7, 0)
	_limb(st, foot - Vector3(0, 0.4, 0), Vector3(0.1, 6.5, -0.05), 0.17, 0.06)
	for k in 5:
		var yaw := TAU * (k / 5.0 + 0.07 * sin(k * 2.3))
		var out := Vector3(cos(yaw), 0, sin(yaw))
		var start := foot + Vector3(0, 0.25 + 0.3 * (k % 3), 0)
		var tip := Vector3(0, 5.0 + 0.5 * (k % 2), 0) + out * 2.1
		_limb(st, start, tip, 0.12, 0.04)
	return st.commit()


## How many leaf clusters a leafy crown wears.
const LEAFY_CLUSTERS := 1900

## The crown of LEAFY_TREES: a small dark core with leaf clusters all over it, in the plain crown's model
## space (`_broadleaf_mesh`), so foliage.gdshader bends, lumps, colours and lights it the same way. Each
## cluster is a pointed leaf folded along its rib, tilted its own way and a little lighter or darker, so
## the outline is ragged and the street lamp catches single leaves instead of big flat facets.
func _leafy_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	st.set_custom(0, Color(0, 0, 0, 0))
	var centre := Vector3(0, 4.3, 0)
	var stretch := Vector3(2.4, 2.6, 2.4)
	# The core, ten by six facets, counted out by hand: a SphereMesh's faces would wait for the render thread.
	for ring in 6:
		for side in 10:
			var corners: Array[Vector3] = []
			for step: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var down := PI * float(ring + step.y) / 6.0
				var turn := TAU * float(side + step.x) / 10.0
				corners.append(centre + Vector3(sin(down) * cos(turn), cos(down), sin(down) * sin(turn)) * stretch * 0.62)
			for part: Array in [[0, 1, 2], [0, 2, 3]]:
				var a := corners[part[0]]
				var b := corners[part[1]]
				var c := corners[part[2]]
				var n := (b - a).cross(c - a).normalized()
				if n.length_squared() < 0.5:
					continue  # the poles' flat triangles
				if n.dot((a + b + c) / 3.0 - centre) < 0.0:
					n = -n
				_tri(st, a, b, c, n, Color(0.42, 0.44, 0.40))
	for k in LEAFY_CLUSTERS:
		# An even spread over the ball (golden angle), pushed off it by a hash.
		var r1 := fposmod(sin(k * 12.9898) * 43758.5453, 1.0)
		var r2 := fposmod(sin(k * 78.233 + 1.3) * 43758.5453, 1.0)
		var r3 := fposmod(sin(k * 39.425 + 2.9) * 43758.5453, 1.0)
		var y := 1.0 - 2.0 * (k + 0.5) / LEAFY_CLUSTERS
		var yaw := k * 2.399963 + r1 * 0.3
		var ring := sqrt(maxf(0.0, 1.0 - y * y))
		var dir := Vector3(cos(yaw) * ring, y, sin(yaw) * ring)
		var lump := _leafy_lump(dir)
		if dir.y < -0.5 - 0.3 * r3 or (lump < 0.8 and r3 < 0.55):
			continue  # open below, where the boughs come in, and thin between the lumps
		var at := centre + dir * stretch * lump * (0.86 + 0.14 * r2)
		var side := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized().rotated(dir, (r3 - 0.5) * 2.2)
		var down := side.cross(dir).normalized()
		# Hang the tip outwards by 10 to 50 degrees, so leaves catch light from below and above by turns.
		down = (down + dir * (0.1 + 0.6 * r1)).normalized()
		var face := side.cross(down).normalized()
		if face.dot(dir) < 0.0:
			face = -face
		var size := 0.17 + 0.09 * r3
		var tip := at + down * size * 1.15
		var stem := at - down * size * 0.75
		var left := at - side * size * 0.62 - face * size * 0.22
		var right := at + side * size * 0.62 - face * size * 0.22
		var shade := 0.78 + 0.42 * r2
		var warm := (r1 - 0.5) * 0.22
		var colour := Color(shade * (1.0 + warm), shade, shade * (1.0 - warm))
		for half: Array in [[stem, tip, left], [stem, right, tip]]:
			var n := ((half[1] as Vector3) - (half[0] as Vector3)).cross((half[2] as Vector3) - (half[0] as Vector3)).normalized()
			_tri(st, half[0], half[1], half[2], n if n.dot(dir) > 0.0 else -n, colour)
	return st.commit()


## How far the leafy crown reaches towards `dir`, 1 for the plain ball: five uneven lumps with dips between.
func _leafy_lump(dir: Vector3) -> float:
	var reach := 0.72
	for lobe: Vector4 in [Vector4(0.8, 0.25, 0.5, 0.36), Vector4(-0.75, 0.05, 0.6, 0.3), Vector4(-0.35, 0.2, -0.9, 0.38),
			Vector4(0.65, -0.1, -0.7, 0.26), Vector4(0.05, 1.0, 0.1, 0.32)]:
		var near := maxf(0.0, dir.dot(Vector3(lobe.x, lobe.y, lobe.z).normalized()))
		reach = maxf(reach, 0.72 + lobe.w * near * near * near)
	return reach


## The trunk of LEAFY_TREES: 2.8 m from the pavement (y 0) to the fork, flared at the foot, then six
## boughs that rise into the crown. Unit scale; `_build_trees` stretches it to the tree.
func _branching_trunk_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[Vector2] = [Vector2(0.0, 0.2), Vector2(0.22, 0.13), Vector2(1.5, 0.11), Vector2(2.8, 0.12)]
	for k in rings.size() - 1:
		_bough(st, Vector3(0.0, rings[k].x, 0.0), Vector3(0.02 * k, rings[k + 1].x, 0.0), rings[k].y, rings[k + 1].y, 8)
	for k in 6:
		var yaw := TAU * k / 6.0 + 0.4 * sin(k * 2.3)
		var out := Vector3(cos(yaw), 0.0, sin(yaw))
		var from := Vector3(0.04, 2.45 + 0.09 * (k % 3), 0.0)
		var elbow := from + out * 0.45 + Vector3.UP * (0.55 + 0.1 * (k % 2))
		_bough(st, from, elbow, 0.065, 0.045, 5)
		_bough(st, elbow, elbow + out * 0.5 + Vector3.UP * 0.75, 0.045, 0.02, 4)
	return st.commit()


## One tapered round piece of a trunk or a bough from `a` to `b`.
func _bough(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float, sides: int) -> void:
	var along := (b - a).normalized()
	var x := along.cross(Vector3.RIGHT if absf(along.y) > 0.8 else Vector3.UP).normalized()
	var y := along.cross(x)
	for k in sides:
		var p := x * cos(TAU * k / sides) + y * sin(TAU * k / sides)
		var q := x * cos(TAU * (k + 1) / sides) + y * sin(TAU * (k + 1) / sides)
		var n := (p + q).normalized()
		_tri(st, a + p * ra, a + q * ra, b + q * rb, n, Color.WHITE)
		_tri(st, a + p * ra, b + q * rb, b + p * rb, n, Color.WHITE)


## One tile's MultiMesh: `members` (indices into the arrays) with their transforms, colours and
## custom data, and its bounds. Only setters: it runs on the streamer's thread too, where a
## RenderingServer getter (MultiMesh.buffer) would wait on the main thread and hang (the perf
## thread's first twins did, 2026-11-20: check_height_threads and the runtime runs timed out).
static func instance_cell(o: Vector3) -> Vector2i:
	return Vector2i(floori(o.x / INSTANCE_CELL), floori(o.z / INSTANCE_CELL))


## An ArrayMesh's triangles (0 for the primitives: a halo's or a sign's quad is never heavy).
static func _triangles_of(mesh: Mesh) -> int:
	var made := mesh as ArrayMesh
	var n := 0
	if made != null:
		for s in made.get_surface_count():
			var indices := made.surface_get_array_index_len(s)
			n += (indices if indices > 0 else made.surface_get_array_len(s)) / 3
	return n


func _tile_multimesh(mesh: Mesh, spots: Array[Transform3D], colours: Array[Color], custom: Array[Color],
		members: Array) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colours.is_empty()
	mm.use_custom_data = not custom.is_empty()
	mm.mesh = mesh
	mm.instance_count = members.size()
	var box := AABB(spots[members[0]].origin, Vector3.ZERO)
	for k in members.size():
		var i: int = members[k]
		mm.set_instance_transform(k, spots[i])
		box = box.expand(spots[i].origin)
		if mm.use_colors:
			mm.set_instance_color(k, colours[i])
		if mm.use_custom_data:
			mm.set_instance_custom_data(k, custom[i])
	# Saved MultiMeshes don't recompute their bounds on load (the prebuilt city
	# would cull every tile), so store them explicitly.
	mm.custom_aabb = box.grow(INSTANCE_PAD)  # trees thread: a 16.8 m crown with its lean
	return mm


## Perf thread (2026-11-19): the crowns' sun shadows from the old 20-face crown with no limbs. The
## cut crown and its six limbs are 116 triangles a tree, a quarter of the frame's triangles at the
## spawn, and on the iPhone 11 the shadow pass alone was 11 fps at Ultra. ArrayMesh.shadow_mesh
## can't do it: Godot uses it only for materials that keep the shared shadow material, and
## foliage.gdshader moves its vertices. So each crown tile gets a twin: the same instances with the
## simple mesh, drawing only into the shadow map, and the tile itself stops casting. Same draw
## calls in each pass; the shadow keeps the kind's silhouette (the shader bends the 12 corners too),
## a little coarser; a bare tree's limbs cast none. iPhone 11, Ultra: 41.8 → 43.8 fps (45.8 with
## the simple crowns of `set_tree_detail`). Built in `_tree_multimesh` (its `shadow_mesh`).


## Perf thread (2026-11-19): the crowns' detail, swapped in the shared mesh so every tile (built or
## prebuilt, loaded now or later) follows: `fine` the cut crown (80 faces) with its limbs, 116
## triangles a tree (the trees thread's); else the 20-face crown with its limbs, 56. The shader's
## kinds, colours and silhouettes stay (it bends the 12 corners too, more coarsely). -1 until set.
var _tree_detail := -1


## Low and Medium share a crown shape, but only Medium submits the limb vertices.
func set_tree_detail(fine: bool, limbs: bool) -> void:
	if leaf_material != null:
		leaf_material.set_shader_parameter("limbs", 1.0 if limbs else 0.0)
	if Tiers.blocks:
		_block_trees()
		return
	var detail := int(fine) * 2 + int(limbs)
	if broadleaf_mesh == null and ResourceLoader.exists(BROADLEAF_RES):
		broadleaf_mesh = load(BROADLEAF_RES) as ArrayMesh  # the prebuilt city's (the sectors share this one)
	if broadleaf_mesh == null or _tree_detail == detail:
		return
	_tree_detail = detail
	var src := _broadleaf_mesh(fine, limbs)
	broadleaf_mesh.clear_surfaces()
	broadleaf_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(0), [], {},
			src.surface_get_format(0) & ~Mesh.ARRAY_FORMAT_VERTEX & ~Mesh.ARRAY_FORMAT_NORMAL & ~Mesh.ARRAY_FORMAT_TEX_UV \
			& ~Mesh.ARRAY_FORMAT_COLOR & ~Mesh.ARRAY_FORMAT_CUSTOM0 & ~Mesh.ARRAY_FORMAT_TANGENT)


## The Blocks level's trees: three cubes for a crown, and the cubes' own shader (block_city.gd).
func _block_trees() -> void:
	if broadleaf_mesh == null and ResourceLoader.exists(BROADLEAF_RES):
		broadleaf_mesh = load(BROADLEAF_RES) as ArrayMesh
	if broadleaf_mesh == null or leaf_material == null or _tree_detail == BLOCK_TREES:
		return
	_tree_detail = BLOCK_TREES
	broadleaf_mesh.clear_surfaces()
	broadleaf_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, BlockCity.crown())
	var shader := load("res://shaders/blocks/foliage.gdshader") as Shader
	leaf_material.shader = shader
	for m: ShaderMaterial in cut_materials:
		if float(m.get_shader_parameter("sway") if m.get_shader_parameter("sway") != null else 1.0) == 0.0 and m.get_shader_parameter("tint") != null:
			m.shader = shader  # the trunks


const BLOCK_TREES := 9


## Trees thread: a three-sided rod from a to b for the crown's limbs, its half width ra at a and rb
## at b in world metres (the shader keeps them so whatever the tree's size). UV 1, 1 marks it; each
## vertex carries its centre line point and half width in CUSTOM0.
func _limb(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float) -> void:
	var axis := (b - a).normalized()
	var u := axis.cross(Vector3.FORWARD if absf(axis.z) < 0.9 else Vector3.RIGHT).normalized()
	var w := axis.cross(u)
	# The mesh's own ring is 0.1 m round its line: only its directions count (the shader sets the width).
	var ring_a: Array[Vector3] = []
	var ring_b: Array[Vector3] = []
	for k in 3:
		var d := u * cos(TAU * k / 3.0) + w * sin(TAU * k / 3.0)
		ring_a.append(a + d * 0.1)
		ring_b.append(b + d * 0.1)
	for k in 3:
		var k2 := (k + 1) % 3
		var n := ((ring_a[k] + ring_a[k2]) * 0.5 - a).normalized()
		for tri: Array in [[ring_a[k], ring_a[k2], ring_b[k2]], [ring_a[k], ring_b[k2], ring_b[k]]]:
			var p0: Vector3 = tri[0]
			var p1: Vector3 = tri[1]
			var p2: Vector3 = tri[2]
			if ((p1 - p0).cross(p2 - p0).dot(n) > 0.0) == CLOCKWISE_FRONT:
				tri = [p0, p2, p1]
			for p: Vector3 in tri:
				var at_b: bool = ring_b.has(p)
				var centre := b if at_b else a
				st.set_custom(0, Color(centre.x, centre.y, centre.z, rb if at_b else ra))
				st.set_color(Color.WHITE)
				st.set_normal(n)
				st.set_uv(Vector2(1, 1))
				st.add_vertex(p)


## A conifer: three stacked six-sided cones, flat-shaded.
func _conifer_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tier in [[1.6, 2.2, 4.4], [3.4, 1.7, 6.0], [5.0, 1.1, 7.4]]:
		var base_y: float = tier[0]
		var radius: float = tier[1]
		var apex := Vector3(0, tier[2], 0)
		for i in 6:
			var a := Vector3(cos(TAU * i / 6.0) * radius, base_y, sin(TAU * i / 6.0) * radius)
			var b := Vector3(cos(TAU * (i + 1) / 6.0) * radius, base_y, sin(TAU * (i + 1) / 6.0) * radius)
			var n := (b - a).cross(apex - a).normalized()
			if n.dot((a + b) * 0.5 - Vector3(0, base_y, 0)) < 0.0:
				n = -n
			_tri(st, a, b, apex, n, Color.WHITE)
	return st.commit()


## A parked car's collider: the four sides of a 1.8 x 4.2 m box, 1.5 m high, round its spot.
const PARKED_FOOT: Array[Vector3] = [Vector3(-0.9, 0, -2.1), Vector3(0.9, 0, -2.1), Vector3(0.9, 0, 2.1), Vector3(-0.9, 0, 2.1)]
const PARKED_HIGH := 1.5
## Step 8a: the meta naming the tile of a parked cars' MultiMesh (soft_things.gd finds a pushed car's
## instance by it), and the numbers per car in `soft_cars`: x, z, yaw, the ground at its spot, own (its
## spot in this sector: drawn and swept here), its INSTANCE_CELL's x and z, its instance in that cell's
## MultiMesh (-1: drawn by another sector).
const PARKED_TILE := &"parked_tile"
const CAR_STRIDE := 8
## Step 8a: the parked cars of the last build (one sector, or the whole map), CAR_STRIDE numbers each.
var _soft_cars := PackedFloat64Array()
## Step 8a: the parked cars of the last build kept hard by the landmark guard (CAR_STRIDE numbers
## each, the "guard" part of `soft_cars_data`), and how many (none with --no-soft).
var _soft_guard := PackedFloat64Array()
var soft_cars_guarded := 0


## A parked car's collider faces at `t` (its four sides, two triangles each, in the order they were
## always filed): the builder's and soft_things.gd's restore (`harden`) are the same faces.
static func parked_faces(t: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	var up := Vector3(0, PARKED_HIGH, 0)
	for k in 4:
		var a: Vector3 = t * PARKED_FOOT[k]
		var b: Vector3 = t * PARKED_FOOT[(k + 1) % 4]
		out.append_array([a, b, b + up, a, b + up, a + up])
	return out


## `t` leaned to the ground under its four wheels, `half` m to each side and `reach` m to the front and back.
func _on_slope(t: Transform3D, half: float, reach: float) -> Transform3D:
	var side := t.basis.x.normalized() * half
	var fore := t.basis.z.normalized() * reach
	var rise := func(d: Vector3) -> float:
		return terrain_height(t.origin.x + d.x, t.origin.z + d.z) - terrain_height(t.origin.x - d.x, t.origin.z - d.z)
	var x := (side * 2.0 + Vector3.UP * clampf(rise.call(side), -half, half)).normalized()
	var z := (fore * 2.0 + Vector3.UP * clampf(rise.call(fore), -reach, reach)).normalized()
	var up := z.cross(x).normalized()
	return Transform3D(Basis(up.cross(z).normalized(), up, z), t.origin)


## Step 8a: the parked cars of the last build for a root's "soft_cars" meta ({} when there are none):
## "cars" the pushed ones, "guard" the ones kept hard by a landmark (each part only when it has any).
func soft_cars_data() -> Dictionary:
	var out := {}
	if not _soft_cars.is_empty():
		out["cars"] = _soft_cars
	if not _soft_guard.is_empty():
		out["guard"] = _soft_guard
	return out


func _box(st, centre: Vector3, size: Vector3, col: Color) -> void:
	var h := size * 0.5
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sgn
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = h[(axis + 1) % 3]
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = h[(axis + 2) % 3]
			var c := centre + n * h[axis]
			_quad(st, c - u - v, c + u - v, c + u + v, c - u + v, n, col)


## Place the same eight-arm fixture in a whole-city run or in the owning baked sector.
func _place_mdm_candelabras(heads: Array[Transform3D], glows: Array[Color], supports: Array[Vector3]) -> void:
	var spots: Array[Transform3D] = []
	var colours: Array[Color] = []
	var empty: Array[Color] = []
	for at: Vector2 in Landmarks.MDM_CANDELABRAS:
		if not _owns(at):
			continue
		var basis := Basis(Vector3.UP, -0.35)
		var t := Transform3D(basis, Vector3(at.x, terrain_height(at.x, at.y), at.y))
		spots.append(t)
		colours.append(CANDELABRA_GLOW)
		for arm in CANDELABRA_ARMS:
			var c := t * FurnitureModels.candelabra_head(arm)
			heads.append(Transform3D(Basis().scaled(Vector3.ONE * 0.6), c))
			glows.append(CANDELABRA_GLOW)
			supports.append(t.origin)
		var up := Vector3(0.0, 0.9, 0.0)
		var faces := PackedVector3Array()
		for i in 8:
			var a := t * FurnitureModels.fixture_rim(i, 8, CANDELABRA_PLINTH, -0.16)
			var b := t * FurnitureModels.fixture_rim(i + 1, 8, CANDELABRA_PLINTH, -0.16)
			faces.append_array([a, b, b + up, a, b + up, a + up])
		_solid(&"landmark", faces)
	for mmi in _tree_multimesh(_shared["candelabra"], _shared["fixture"], spots, empty, colours):
		mmi.add_to_group(SMALL_CASTERS, true)


func _lamp_foot(x: float, z: float, bridge := false) -> float:
	var top := platform_top(x, z, true)
	if not is_nan(top):
		return top
	return ground_height(x, z) if bridge else street_height(x, z)


func _place_styled_lamps(fixtures: Dictionary, heads: Array[Transform3D], glows: Array[Color],
		supports: Array[Vector3]) -> void:
	for kind: String in FurnitureModels.STYLED_LAMP_HEADS:
		var spots: Array[Transform3D] = []
		var lamp_glows: Array[Color] = []
		for at: Vector2 in fixtures:
			var fixture: Array = fixtures[at]
			if fixture[1] != kind:
				continue
			var t := Transform3D(Basis(Vector3.UP, float(fixture[0])), Vector3(at.x, _lamp_foot(at.x, at.y), at.y))
			spots.append(t)
			var first: Vector3 = t * (FurnitureModels.STYLED_LAMP_HEADS[kind][0] as Vector3)
			var glow := WARM_GLOW if _warm_at(first.x, first.z) else LED_GLOW
			lamp_glows.append(glow)
			for head: Vector3 in FurnitureModels.STYLED_LAMP_HEADS[kind]:
				heads.append(Transform3D(Basis(), t * head))
				glows.append(glow)
				supports.append(t.origin)
		_draw_post_lamps(kind, spots, lamp_glows, 0.074 if kind == "bent_arm" else 0.10)


## Add the pilot's owned single LED supports to the existing lamp batch.
func _build_resolved_furniture(spots: Array[Transform3D], glows: Array[Color],
		heads: Array[Transform3D], supports: Array[Vector3]) -> void:
	var layer: Array = data.get("furniture", [])
	if layer.is_empty():
		return
	var head_rows: Array = data.get("furniture_heads", [])
	var channels := {}
	for i in range(0, head_rows.size(), 6):
		channels[int(head_rows[i + 4])] = int(head_rows[i + 3])
	for i in range(0, layer.size(), 7):
		var at := Vector2(layer[i], layer[i + 1])
		if not _owns(at):
			continue
		var kind: String = FURNITURE_KINDS[int(layer[i + 3])]
		var y := _lamp_foot(at.x, at.y)
		var xf := Transform3D(Basis(Vector3.UP, float(layer[i + 2])), Vector3(at.x, y, at.y))
		var glow := WARM_GLOW if channels[int(layer[i + 6])] == 0 else LED_GLOW
		spots.append(xf)
		glows.append(glow)
		_collect_fixture_heads(kind, xf, heads, supports)


## Halos and wet streaks follow the model socket and the tile of the physical support.
func _collect_fixture_heads(kind: String, xf: Transform3D, heads: Array[Transform3D],
		supports: Array[Vector3]) -> void:
	for socket: Vector3 in FurnitureModels.head_sockets(kind):
		heads.append(Transform3D(Basis(), xf * socket))
		supports.append(xf.origin)


func _build_street_furniture() -> void:
	_make_shared()
	var metal: Material = _shared["metal"]
	var spots: Array[Transform3D] = []
	var glows: Array[Color] = []
	var lanterns: Array[Transform3D] = []
	var lantern_glows: Array[Color] = []
	var royal := _royal_segments()
	var kp: Array[Transform3D] = []
	var kp_glows: Array[Color] = []
	var kp_segs := _street_segments(KP_STREET)
	var fixtures := {}
	var styles: Array = data.get("lamp_fixtures", [])
	for i in range(0, styles.size() - 3, 4):
		fixtures[Vector2(styles[i], styles[i + 1])] = [styles[i + 2], styles[i + 3]]
	var suppressed := {}
	var superseded: Array = data.get("furniture_suppressed", [])
	for i in range(0, superseded.size(), 2):
		suppressed[Vector2(superseded[i], superseded[i + 1])] = true
	var list: Array = data.get("lamps", [])
	for i in range(0, list.size() - 1, 2):
		var x := float(list[i])
		var z := float(list[i + 1])
		if fixtures.has(Vector2(x, z)) or suppressed.has(Vector2(x, z)):
			continue
		if _in_shelter(Vector2(x, z)):
			continue  # the stop has its own lit poster; the pole came through its roof
		if FirstScene.on_pasaz(Vector2(x, z)):
			continue  # first_scene.gd's Y mast stands here
		if Landmarks.mk_covers(Vector2(x, z), 1.0):
			continue  # Wiadukt Markiewicza is lit by its own obelisk lamps (landmarks/karowa.gd)
		if Landmarks.jarmark_lift(Vector2(x, z)) > 0.0:
			continue  # Jarmark Warszawski's car park: the market is lit by its strings and counters
		# TD-31 PR 4: on the lid over a tunnel's mouth, not 11 m down in it (a lamp on Plac Zamkowy).
		var t := Transform3D(Basis(Vector3.UP, fposmod(x * 0.37 + z * 0.11, TAU)), Vector3(x, _lamp_foot(x, z), z))
		var kp_dir := _kp_facing(Vector2(x, z), kp_segs)
		if kp_dir != Vector2.ZERO:
			# Krakowskie Przedmieście: the crozier over the carriageway.
			kp.append(Transform3D(Basis(Vector3.UP, atan2(-kp_dir.y, kp_dir.x)), t.origin))
			kp_glows.append(LED_GLOW)  # white LED heads (the night photos), whatever the light map says
			continue
		var karowa := _karowa_fixture(Vector2(x, z))
		if not karowa.is_empty():
			fixtures[Vector2(x, z)] = karowa  # _place_styled_lamps draws it, with its head and halo
			continue
		if _on_royal_route(x, z, royal):
			lanterns.append(t)
			lantern_glows.append(WARM_GLOW if _warm_at(x, z) else LED_GLOW)
			continue
		spots.append(t)
		var head := t * Vector3(1.2, 0.0, 0.0)
		glows.append(WARM_GLOW if _warm_at(head.x, head.z) else LED_GLOW)
	# The bake's own lamps (bridges; map round 2: the streets' unlit stretches too): on the deck or
	# the kerb, arm over the carriageway, warm or neutral white as the light map has them at the head.
	for i in range(0, _extra_lamps.size() - 2, 3):
		var x := _extra_lamps[i]
		var z := _extra_lamps[i + 1]
		if _on_kladka(x, z):
			continue  # Kładka Abakanowicz has no lamp posts: its light is the LED under the handrails
		if Landmarks.mk_covers(Vector2(x, z), 1.0):
			continue  # Wiadukt Markiewicza is lit by its own obelisk lamps
		var karowa := _karowa_fixture(Vector2(x, z))
		if not karowa.is_empty():
			fixtures[Vector2(x, z)] = karowa
			continue
		var t := Transform3D(Basis(Vector3.UP, _extra_lamps[i + 2]), Vector3(x, _lamp_foot(x, z, true), z))
		spots.append(t)
		var head := t * Vector3(1.2, 0.0, 0.0)
		glows.append(WARM_GLOW if _warm_at(head.x, head.z) else LED_GLOW)
	# A railed deck's own lamps (tools/port_bridge.py `lp`: shares of its length), on its left
	# edge, the arm over the deck.
	for d: Dictionary in _decks:
		var lp: PackedFloat32Array = d.get("lp", PackedFloat32Array())
		if lp.is_empty():
			continue
		var pts: PackedVector2Array = d["pts"]
		var cum: PackedFloat32Array = d["cum"]
		var total := cum[cum.size() - 1]
		for share in lp:
			var s := share * total
			var k := 0
			while k < pts.size() - 2 and cum[k + 1] < s:
				k += 1
			var f := clampf((s - cum[k]) / maxf(cum[k + 1] - cum[k], 0.01), 0.0, 1.0)
			var dir := (pts[k + 1] - pts[k]).normalized()
			var right := Vector2(-dir.y, dir.x)
			var at := pts[k].lerp(pts[k + 1], f) - right * (float(d["l"]) - 0.05)
			if not _owns(at):
				continue
			var y := lerpf((d["h"] as PackedFloat32Array)[k], (d["h"] as PackedFloat32Array)[k + 1], f)
			var t := Transform3D(Basis(Vector3.UP, atan2(-right.y, right.x)), Vector3(at.x, y, at.y))
			spots.append(t)
			var head := t * Vector3(1.2, 0.0, 0.0)
			glows.append(WARM_GLOW if _warm_at(head.x, head.z) else LED_GLOW)
	var heads: Array[Transform3D] = []
	var supports: Array[Vector3] = []
	# PR 2's legacy supports retain their visible LED socket and PR 3 adds poles
	# to the same mesh batch with their resolved positions and warm channel.
	for t in spots:
		_collect_fixture_heads("lamp.led.single", t, heads, supports)
	_build_resolved_furniture(spots, glows, heads, supports)
	var none: Array[Color] = []
	_draw_post_lamps("lamp", spots, glows, 0.089)
	_draw_post_lamps("lantern", lanterns, lantern_glows, 0.065)
	_draw_post_lamps("kp_lamp", kp, kp_glows, 0.07)
	for t in lanterns:
		heads.append(Transform3D(Basis(), t * LANTERN_HEAD))
		supports.append(t.origin)
	for t in kp:
		heads.append(Transform3D(Basis(), t * KP_HEAD))
		supports.append(t.origin)
	glows.append_array(lantern_glows)
	glows.append_array(kp_glows)
	_place_styled_lamps(fixtures, heads, glows, supports)
	_place_mdm_candelabras(heads, glows, supports)
	_wet_lamps = _wet_lamp_records(heads, glows, supports)
	var street_heads := heads.size()
	## Use the registered head colour for the stadium crown in the existing lamp batch.
	heads.append_array(_av_heads)
	for t in _av_heads:
		glows.append(_marks.aviation_colours.get(t.origin, AVIATION_GLOW))
		supports.append(t.origin)
	_build_lamp_halos(heads, glows, supports, street_heads)

	spots = []
	list = data.get("signals", [])
	for i in range(0, list.size() - 2, 3):
		var x := float(list[i])
		var z := float(list[i + 1])
		if Landmarks.era == 1930 and _era_1930_at(Vector2(x, z)):
			continue
		var foot := Vector3(x, terrain_height(x, z), z)
		spots.append(Transform3D(Basis(Vector3.UP, float(list[i + 2])), foot))
		if _owns(Vector2(x, z)):
			_posts.add(foot, 0.07, RoadPosts.SOLID_HIGH, RoadPosts.HOLD_MAST)
	for mmi in _tree_multimesh(_shared["signal"], metal, spots, none, [], null, &"", null, [], PackedInt32Array(), PackedInt32Array(), &"signal"):
		mmi.add_to_group(SMALL_CASTERS, true)
	_build_street_posts(metal)


	# Parked cars: one mesh per tile, with sRGB paint and a preset packed into colour alpha.
	spots = []
	var yaws := PackedFloat64Array()
	var paints: Array[Color] = []
	var authored := {}
	var bays: Array = data.get("parked_authored", [])
	for i in range(0, bays.size() - 1, 2):
		authored[Vector2(bays[i], bays[i + 1])] = true
	list = (data.get("parked", []) as Array).duplicate()
	var kerbside := street_seat_rows(_sector_rect.grow(6.0) if _in_sector else Rect2(), "street_cars")
	for i in range(0, kerbside.size() - 2, 3):
		list.append_array([kerbside[i], kerbside[i + 1], kerbside[i + 2], i % 97])
	var posts := _posts_by_cell()
	var fences := _fences_by_cell()
	var near_spots := {}  # cell of 6 m -> places in `spots`, for `_on_other_car`
	for i in range(0, list.size() - 3, 4):
		var x := float(list[i])
		var z := float(list[i + 1])
		var at := Vector2(x, z)
		var yaw := float(list[i + 2])
		var slide := _off_fence(fences, at, yaw)
		if is_nan(slide):
			continue
		var stood := at + Vector2(sin(yaw), cos(yaw)) * slide  # every check below is of the place it stands on
		if _post_in_car(posts, stood, yaw):
			continue
		if _parked_blocked(x, z) or (not authored.has(at) and not HouseTypes.keeps_parked(at)):
			continue  # a landmark's clear spot, or a zone that parks thinner (house types)
		if _prop_room.taken(PropRoom.corners(stood, yaw, Vector2(0.8, 2.0))) \
				or _on_other_car(spots, near_spots, stood, yaw):  # last: it notes the car as standing
			continue
		spots.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(stood.x, terrain_height(stood.x, stood.y), stood.y)))
		_prop_room.box(&"car", stood, yaw)
		yaws.append(yaw)
		var paint := Models.parked_paint(x, z, int(list[i + 3]))
		paint.a = (255.0 - paint.a) / 255.0
		paints.append(paint)
	# Drawn along the slope: level cars on a hill stood with one end in the pavement and the other in the air
	# (Tamka, 2026-12-31). The colliders and the soft things keep the level box.
	var drawn: Array[Transform3D] = []
	for t: Transform3D in spots:
		drawn.append(_on_slope(t, 0.7, 1.35))
	for mmi in _tree_multimesh(_shared["parked"], _shared["car_paint"], drawn, paints, [], null, PARKED_TILE):
		mmi.add_to_group(SMALL_CASTERS, true)
	# Parked cars are obstacles too: their colliders filed as ever (`Solid_parked`), so with the soft
	# things off (the default) the sector is exactly as before step 8a. Step 8a: their boxes also go
	# in `soft_cars` (the root's "soft_cars" meta, saved with the prebuilt scene, so both city paths
	# read the same list): with the soft things on, soft_things.gd turns `Solid_parked` off and pushes
	# them; a car inside or within LANDMARK_GUARD m of a carded landmark site's ring is in the list's
	# "guard" part instead and stays hard (its own body then), as step 7's fences there. None with
	# CityBarriers.soft_off (--no-soft).
	_soft_cars = PackedFloat64Array()
	_soft_guard = PackedFloat64Array()
	soft_cars_guarded = 0
	var tile_count := {}
	for i in spots.size():
		var t := spots[i]
		var faces := parked_faces(t)
		for k in 4:
			_solid(&"parked", faces.slice(k * 6, k * 6 + 6))
		if CityBarriers.soft_off:
			continue
		var tile := Vector2i(floori(t.origin.x / INSTANCE_TILE), floori(t.origin.z / INSTANCE_TILE))
		var cell := instance_cell(t.origin)
		var drawn_here := not _in_sector or tile == _sector or note_reach != 0
		var own := not _in_sector or tile == _sector
		var keep := own
		if _in_sector:
			for k in range(0, faces.size() - 2, 3):
				var c := (faces[k] + faces[k + 1] + faces[k + 2]) / 3.0
				keep = keep or _sector_rect.has_point(Vector2(c.x, c.z))
		var slot := -1
		if drawn_here:
			slot = int(tile_count.get(cell, 0))
			tile_count[cell] = slot + 1
		if not keep:
			continue
		var foot := []
		for k in 5:
			var a := faces[(k % 4) * 6]
			foot.append_array([a.x, a.z])
		var guarded := barriers.near_landmark(foot)
		if guarded:
			soft_cars_guarded += 1
		(_soft_guard if guarded else _soft_cars).append_array([t.origin.x, t.origin.z, yaws[i], t.origin.y,
				1.0 if own else 0.0, float(cell.x), float(cell.y), float(slot)])


## Street shelter roof in the prop's local X/Z plane.
const SHELTER_FOOTPRINT := Rect2(-2.15, -0.90, 4.3, 1.95)
## The landmarks loop: the shelter's poster box faces (an orange poster over a cream band),
## lit at night in SHELTER_GLOW through the street lamps' fixture.gdshader.
const SHELTER_POSTER := [Color("#e8603f"), Color("#f1e7cf"), Color("#27566f")]
const SHELTER_GLOW := Color(0.62, 0.66, 0.72)
## Night plan C2 (2026-11-29): the streets' warm-white LED heads (about 3000 K; sodium orange before).
const WARM_GLOW := NightLook.WARM_GLOW
const LED_GLOW := NightLook.LED_GLOW


## The landmarks loop (street furniture): the historic lantern's glass centre above its spot.
const LANTERN_HEAD := FurnitureModels.LANTERN_HEAD
## Krakowskie Przedmieście's own lamps (F's night photos and Street View, 2026-11-26): a tall
## dark cast-iron post with a crozier at the top and the lamp hanging from it over the street,
## and round the post, from late November, the street's Christmas chandelier: a cone of gold bead
## strands from a collar, a wide drum of green glass panels between gold rims, a smaller drum under
## it and gold tassels below, glowing green-gold at night. KP_HEAD is the lamp's light (local +x
## points over the carriageway).
const KP_STREET := "Krakowskie Przedmieście"
const KP_HEAD := FurnitureModels.KP_HEAD
## Streets whose lamps are the historic lanterns (the Royal Route and round the Old Town),
## within ROYAL_REACH metres of the carriageway's edge; and the Old Town itself, a circle.
const ROYAL_STREETS := ["Krakowskie Przedmieście", "Nowy Świat", "Senatorska", "Miodowa", "Podwale",
		"Kozia", "Brzozowa"]
const ROYAL_REACH := 8.0
const OLD_TOWN := Vector3(-760.0, -1680.0, 190.0)
## Plac Konstytucji: the Radków sandstone plinth and the verdigris iron crown with green lanterns.
const CANDELABRA_PLINTH := FurnitureModels.CANDELABRA_PLINTH
const CANDELABRA_ARMS := FurnitureModels.CANDELABRA_ARMS
## Teal-green, measured on F's night photo (2026-12-18, halo colour about #55ad93).
const CANDELABRA_GLOW := FurnitureModels.CANDELABRA_GLOW

## The landmarks loop (Old Town): the historic districts (x, z, radius), the Old Town and the
## New Town, where GUGiK models a whole block of tenements as one building (Rynek's sides are
## 49 and 84 OpenStreetMap houses in one model), so it stood in one colour like a modern block.
## F (2026-11-08): the rebuilt tenements at Krakowskie Przedmieście's north end that have no
## photo front (Hôtel de Saxe, Kamienica Heyna, Pałac Wesslów's row; the pair by Bednarska)
## take the Old Town dress too.
const HISTORIC := [Vector3(-760.0, -1680.0, 200.0), Vector3(-830.0, -1920.0, 170.0), Vector3(-724.2, -1465.4, 105.0),
		Vector3(-696.0, -1106.0, 26.0), Vector3(-735.0, -1316.0, 16.0)]
## Plac Zamkowy's houses (F, 2026-11-01): OpenStreetMap's colours there are muddy (olive,
## mustard, brown), so within PLAC_PALETTE_R of the column a house takes one of these pastels
## (the rebuilt Old Town's cream, apricot, rose, sage, powder blue, sand), a quarter of the
## mapped colour left in for variety.
const PLAC_PALETTE_R := 110.0
## The market square's fronts (the shader's painted bands): walls within this of its centre that
## face it.
const SQUARE_FRONT_R := 48.0
## The Old Town Market Square's houses (F, 2026-11-09): within RYNEK_PALETTE_R of its centre each
## house is a painted front in one of these (ochre, salmon, sage, powder blue, pale pink, cream,
## terracotta, lilac, straw), unless OSM names its colour; the named houses below have their own,
## by hand (a stand-in until the Mac photo check).
const RYNEK_PALETTE_R := 75.0
const RYNEK_PASTELS := ["#e3b560", "#dd9a85", "#a9c2a0", "#9bbdd0", "#ecc5c0", "#f0e5c8", "#cf7d59", "#bfaed0", "#dfc78c"]
## The unnamed houses behind the square that the reel frame shows, by the middle of their box, in the
## colours of the 3D view (2026-12-23). They win over the hash and over OpenStreetMap's colour.
const RYNEK_ROUND := [
	[Vector2(-813.8, -1828.5), "#d3c8a8"], [Vector2(-822.2, -1836.5), "#b7a59c"],
	[Vector2(-779.0, -1671.8), "#d8bd90"],
]
## Their tiles, weathered towards the square's own roofs (rynek_houses.gd RH_OLD_TILE).
const RYNEK_OLD_TILE := Color("#96584a")
const RYNEK_NAMED := {
	"Kamienica Fukierowska": "#e8c6a3",
	"Kamienica pod św. Anną": "#d99b7c",
	"Kamienica Gizińska": "#c9d4a6",
	"Kamienica Busserowska": "#e9c4b6",
	"Kamienica Balcerowska": "#b6cdd8",
	"Staromiejski Dom Kultury Słowa": "#e6d6b0",
}
const PLAC_PASTELS := ["#ecd9a4", "#e9bda8", "#e3b5b0", "#c6d3b3", "#bfd2e0", "#efe4cf", "#e6cba0", "#d9c6d6"]
## Mariensztat (the Mariensztat review, 2026-11-01): the 1948-49 estate under the escarpment
## (Rynek Mariensztacki, Mariensztat, Sowia, Garbarska, Furmańska and lower Bednarska), small
## pastel houses under steep red tile roofs with dormers, so it takes the Old Town's dress too.
## A polygon, not a circle: its edges run along the streets and the party walls (Kamienica
## Wernera's west wall, the corner of the L block at Bednarska 21-23), so no house is cut in two
## (each of its 47 OpenStreetMap houses is wholly in or out).
const MARIENSZTAT := [Vector2(-546.7, -1395.0), Vector2(-333.3, -1395.0), Vector2(-283.3, -1300.0),
		Vector2(-246.7, -1236.7), Vector2(-270.0, -1223.3), Vector2(-306.7, -1260.0), Vector2(-350.0, -1233.3),
		Vector2(-403.3, -1233.3), Vector2(-403.3, -1205.0), Vector2(-506.8, -1195.9), Vector2(-509.8, -1210.3),
		Vector2(-534.3, -1213.4), Vector2(-544.0, -1236.5), Vector2(-546.7, -1286.7)]
## Nowy Świat (the street-by-street pass 2, 2026-11-02): the street's houses were rebuilt after
## 1945 in a classicist dress and stand in plaster of their own, house by house (ivory, butter,
## ochre, salmon, grey-green, powder blue, sand), not in the one grey the aerial photo gives. Within
## NOWY_REACH metres of the street's centre line (south of NOWY_END_Z, Al. Jerozolimskie) a house
## takes one of these, a quarter of the mapped colour left in. Walls only: no tiles, dormers or
## gables (the roofs stay the flat and hipped roofs the aerial photo shows). A *guess* from
## memory of the street until the Mac photo check (QUESTIONS).
const NOWY_PASTELS := ["#efe3c8", "#e8d49a", "#dcc08a", "#e4b5a2", "#e8c3c0", "#c3cfb4", "#b9cbd8", "#e6d8bd",
		"#d8c7a4", "#cdbfd0"]
const NOWY_REACH := 30.0
const NOWY_END_Z := 262.0
const NOWY_STREET := "Nowy Świat"
## Dobra and Tamka (Powiśle street by street, 2026-11-02): the pre-war tenements along the two
## streets stand in plasters of their own, house by house (sooty cream, ochre, faded rose, sage,
## grey, sand), not in the aerial photo's one grey, with a cornice, a string course and shop
## fronts (TenementTrim). Within POWISLE_REACH metres of a street's centre line, tenements only
## (R4 type 1: slabs, offices and the landmarks keep their own look). A *guess* from memory of the
## streets until the Mac photo check (QUESTIONS).
## Dobra and Tamka first (2026-11-02); the side streets F photographed joined them (2026-11-09).
const POWISLE_STREETS := ["Dobra", "Tamka", "Lipowa", "Radna", "Cicha", "Topiel", "Leszczyńska", "Browarna", "Zajęcza",
		"Dynasy", "Oboźna", "Solec", "Drewniana", "Czerwonego Krzyża", "Wiślana", "Bartoszewicza", "Jaracza"]
const POWISLE_REACH := 24.0
const POWISLE_SHOP_REACH := 15.0
## F's street photos (2026-11-09, Mac powisle/C-*): Powiśle's post-war blocks are white, pale grey,
## cream, beige, light pink and pale yellow, a few in grey-brown render.
const POWISLE_PASTELS := ["#ecebe6", "#d9d9d4", "#e3d7bd", "#e8cfc4", "#e6d27a", "#8f8a82", "#d2c3a5", "#c8c4bc",
		"#e6dfcf", "#b9ad9b"]

## Their tenements' own colours where OpenStreetMap has none (ochre, salmon, cream, terracotta,
## pale yellow, sage, blue-grey, peach, oxblood): the rebuilt Old Town's palette.
const TENEMENTS := ["#d9a441", "#e1968f", "#ebe1d1", "#c8733f", "#efd9a0", "#a9b98a", "#9fb6cf",
		"#f0c1ab", "#9c4a43", "#e8c07a", "#cf8c59", "#dcc9a3"]
## Their pitched roofs' tiles, mixed TILE_MIX into the aerial photo's colour (which reads pale pink).
## The Old Town roofs pass (F, 2026-11-28, against the 3D Tiles views): the real roofs are bright
## orange-red ceramic, nearly all of them, so the half-and-half mix with the photo's pale pink and
## the old brown tiles read as dull salmon. Now saturated terracottas, a few greys (zinc, slate)
## and the odd green copper.
const TILES := ["#b4502e", "#c05a34", "#a8482b", "#c6653c", "#b85a38", "#9c452c", "#cc6e44", "#ae5433",
		"#a24a30", "#93412b", "#7d8288", "#6a6f75", "#6e9a86"]
const TILE_MIX := 0.85
## G7: how often each tile appears (same order): terracotta ones common, slate and zinc grey and
## the odd green copper rare.
const TILE_WEIGHTS := [10, 10, 9, 8, 8, 6, 5, 6, 5, 4, 3, 2, 1]
## Kinds whose walls keep their own colour there (the churches: a skin or brick of their own).
const NOT_TENEMENTS := ["church", "cathedral", "chapel", "monastery", "convent", "religious"]


## R4 of docs/design/start-area-real.md (2026-11-01): an ordinary building's type for the facade
## shader (building.gdshader house_facade, through HouseTypes.FROM_R4), from its OpenStreetMap kind, footprint and height:
## 1 a pre-war tenement (kamienica: 10-26 m, the city's usual block), 2 a 1960s-80s large-panel
## slab or point block (26 m and up, or a long thin bar 14 m and up), 3 a post-war office with
## ribbon windows (offices, shops, hotels, ministries 12 m and up), 0 untyped (the seed's look:
## sheds, schools, low houses and the rest).
const TYPED_HOMES := ["yes", "apartments", "residential", "house", "retail"]
const TYPED_OFFICES := ["office", "commercial", "government", "hotel"]
static func _building_type(kind: String, poly: PackedVector2Array, h: float) -> int:
	if h < 8.0:
		return 0
	if TYPED_OFFICES.has(kind):
		return 3 if h >= 12.0 else 0
	if not TYPED_HOMES.has(kind):
		return 0
	if h >= 26.0:
		return 2
	if h < 10.0:
		return 0
	# The footprint's least-area box along one of its own edges: a long thin bar is a slab.
	var best := Vector2(INF, INF)
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() < 2.0:
			continue
		var d := e.normalized()
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in poly:
			var r := Vector2(q.dot(d), q.dot(Vector2(-d.y, d.x)))
			lo = lo.min(r)
			hi = hi.max(r)
		var size := hi - lo
		if size.x * size.y < best.x * best.y:
			best = size
	var long := maxf(best.x, best.y)
	var short := minf(best.x, best.y)
	if long >= 45.0 and short <= 16.0 and h >= 14.0:
		return 2
	return 1


## Aleja Jana Pawła II's frontage (F, 2026-11-01): the street was laid out after the war and
## rebuilt in the 1950s-70s, so its buildings are not the Old Town's pastel tenements nor the
## default palette: mid-century plasters (cream, grey, ochre, sage, salmon, blue-grey, brown),
## each building its own (a landmark's skin keeps its own: only plain LoD2 buildings are dressed).
const BOULEVARD_NAME := "Aleja Jana Pawła II"
const BOULEVARD_REACH := 42.0
const BOULEVARD_PLASTERS := ["#d8cfb8", "#c9c5b8", "#d4b896", "#bfc7b4", "#d6b8a6", "#c4c9cf", "#e2dccb", "#b9a99a"]


## The boulevard's centreline sampled every ~12 m into a grid of 48 m cells (point lists).
func _boulevard_grid() -> Dictionary:
	var grid := {}
	for road in data.get("roads", []):
		if str(road.get("name", "")) != BOULEVARD_NAME:
			continue
		var line := _pts(road["p"])
		for i in range(line.size() - 1):
			var a := line[i]
			var b := line[i + 1]
			var n := maxi(1, ceili(a.distance_to(b) / 12.0))
			for k in n + 1:
				var q := a.lerp(b, float(k) / n)
				var key := Vector2i(floori(q.x / 48.0), floori(q.y / 48.0))
				if not grid.has(key):
					grid[key] = PackedVector2Array()
				(grid[key] as PackedVector2Array).append(q)
	return grid


func _near_boulevard(grid: Dictionary, at: Vector2) -> bool:
	var cx := floori(at.x / 48.0)
	var cz := floori(at.y / 48.0)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q: Vector2 in grid.get(Vector2i(cx + dx, cz + dz), PackedVector2Array()):
				if q.distance_to(at) <= BOULEVARD_REACH:
					return true
	return false


## Each building run (one building) within BOULEVARD_REACH of the boulevard takes a plaster by
## its position's hash; walls only (roofs and glass towers keep theirs). Returns the colours.
func _boulevard_dress(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		runs: Array[Vector3i]) -> PackedColorArray:
	var grid := _boulevard_grid()
	if grid.is_empty():
		return col
	for run in runs:
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for t in range(run.x, run.y):
			lo = lo.min(pos[t])
			hi = hi.max(pos[t])
		var mid := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		if hi.y - lo.y < 12.0 or _historic(mid, 0.0) or not _near_boulevard(grid, mid):
			continue
		var plaster := Color(BOULEVARD_PLASTERS[absi(int(mid.x * 73.0 + mid.y * 31.0)) % BOULEVARD_PLASTERS.size()])
		for t in range(run.x, run.y):
			if nrm[t].y < 0.7 and col[t].a >= 0.9:
				col[t] = Color(plaster.r, plaster.g, plaster.b, col[t].a)
	return col


## A wall's UV2.x for R4 kind `kind` (1 tenement, 2 slab, 3 office, 4 the Old Town) and seed 0..1,
## as its house type (HouseTypes.FROM_R4, encode); 0 keeps the seed.
static func typed_seed(kind: int, seed: float) -> float:
	return HouseTypes.encode(int(HouseTypes.FROM_R4.get(kind, 0)), seed)


## The palette colour _osm_house_type picked for the house it just typed (alpha 0: none).
var _osm_house_colour := Color(0, 0, 0, 0)


## A selected ordinary office must be clear of every dedicated builder, including skins,
## photo fronts and street blocks that overlap an outline even if they miss its centre.
func _unowned_office(poly: PackedVector2Array, marks) -> bool:
	if marks == null:
		return false
	var box := _box_of_pts(poly)
	if _historic(box.get_center(), 0.0):
		return false
	for site: Dictionary in marks.sites:
		if not box.intersects(site["box"]):
			continue
		for ring: PackedVector2Array in site["zone"]:
			if not Geometry2D.intersect_polygons(poly, ring).is_empty():
				return false
	return true


## The OSM-path house's house type (house types, PR 1; 0 untyped): today's R4 rule says whether it is a
## typed house at all; HouseTypes picks its type from the zone and its shape (no floor height:
## here the wall height is the baked h itself). Sets _osm_house_colour to the type's palette when
## OSM gives no colour or a grey one, else clear.
func _osm_house_type(bld: Dictionary, poly: PackedVector2Array, h: float, centre: Vector2, hsh: int, marks = null,
		roles := "", court_host := false) -> int:
	_osm_house_colour = Color(0, 0, 0, 0)
	var kind := str(bld["kind"])
	var old := _building_type(kind, poly, h)
	if (old > 0 or not roles.is_empty()) and _osm_kept_look(bld, poly, centre, hsh):
		# A kept look (house_types.json keep_look) or a street list's house: its own colour and
		# trims, today's R4 type.
		if old > 0:
			return int(HouseTypes.FROM_R4.get(old, 0))
		roles = ""
	var service := HouseTypes.service_type(bld, roles, h, court_host)
	if service > 0:
		return service
	var zone := HouseTypes.zone_at(centre)
	if old == 0:
		var low := HouseTypes.low_type(zone, kind, h)
		if low > 0 and HouseTypes.replaces_osm(zone, bld.get("c", "")):
			_osm_house_colour = HouseTypes.low_wall(zone, kind, fposmod(hsh * 0.618, 1.0))
		return low
	var seed := HouseTypes.position_seed(centre)
	var type := HouseTypes.osm_pick(TYPED_OFFICES.has(kind), poly, h, centre)
	if not roles.is_empty() and type == 15:
		type = 1
	if not HouseTypes.modern_office(bld, h).is_empty() and _unowned_office(poly, marks):
		type = HouseTypes.MODERN_GLASS_OFFICE
	if HouseTypes.replaces_osm(zone, bld.get("c", "")):
		_osm_house_colour = HouseTypes.wall(type, fposmod(seed * 3.7 + hsh * 0.618, 1.0))
	return type


func _osm_kept_look(bld: Dictionary, poly: PackedVector2Array, centre: Vector2, hsh: int) -> bool:
	return HouseTypes.keeps_look(poly) or _nowy_swiat(centre) or _powisle_distance(centre) <= POWISLE_REACH \
			or not _tamka_look(bld, poly, centre, hsh).is_empty()


## Pour roof detail with its existing solid-colour roof encoding into the wall tiles.
func _emit_roof_dress(st, extra: Dictionary) -> void:
	st.set_uv(Vector2(-1.0, -1.0))
	st.set_uv2(Vector2(0.5, -1.0))
	var pos: PackedVector3Array = extra["pos"]
	for k in pos.size():
		st.set_normal(extra["nrm"][k])
		st.set_color(extra["col"][k])
		st.add_vertex(pos[k])


## R4 for the LoD2 buildings, by house type (docs/design/house-types.md, PR 1): each run (one
## building) finds the OpenStreetMap house it stands on, HouseTypes picks its Warsaw type from the
## zone, its floor height (eave over storeys) and shape, the walls take that type's drawn facade
## and, where OSM gives no colour (or a grey one), the type's palette. Glass walls, landmarks'
## skins, the historic districts and the street lists (Nowy Świat, Powiśle, Tamka, Aleja Jana
## Pawła II) keep theirs. Load time only, both city paths; every seed from a place.
func _typed_lod2(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, uv2: PackedVector2Array,
		runs: Array[Vector3i], painted: PackedByteArray, marks = null) -> Array:
	var cell := 48.0
	var grid := {}
	var polys: Array[PackedVector2Array] = []
	var blds: Array[Dictionary] = []
	var districts: Array[Dictionary] = []
	var role_rows: Array[Array] = []
	var district_roofs := {}
	var pilot_only := {}
	var outside_pilot := {}
	var pilot_boxes := {}
	for bld: Dictionary in data.get("buildings", []):
		var p: Array = bld["p"]
		if p.size() < 6:
			continue
		var kind := str(bld["kind"])
		var ordinary := TYPED_HOMES.has(kind) or TYPED_OFFICES.has(kind) \
				or HouseTypes.low_type(HouseTypes.zone_at(Vector2(p[0], p[1])), kind, 0.0) > 0
		var poly := _pts(p)
		var box := HouseTypes.outline_bounds(poly)
		var district := HouseTypes.district_at(box.get_center())
		var record := HouseTypes.wall_record(district, poly)
		var k := polys.size()
		if not ordinary:
			if HouseTypes.service_type(bld, record[0], float(bld["h"]), bool(record[1])) == 0:
				continue
			pilot_only[k] = true
		if str(record[0]).is_empty():
			outside_pilot[k] = true
		else:
			pilot_boxes[district["box"]] = true
		polys.append(poly)
		blds.append(bld)
		districts.append(district)
		role_rows.append(record)
		for gx in range(floori(box.position.x / cell), floori(box.end.x / cell) + 1):
			for gz in range(floori(box.position.y / cell), floori(box.end.y / cell) + 1):
				var key := Vector2i(gx, gz)
				if not grid.has(key):
					grid[key] = []
				(grid[key] as Array).append(k)
	var courts := _court_centres()
	var avenue := _boulevard_grid()
	var census := {}
	for run in runs:
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for t in range(run.x, run.y):
			lo = lo.min(pos[t])
			hi = hi.max(pos[t])
		var mid := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
		# Only a building centred in the pilot takes its roof rules; a run that merely reaches in keeps
		# the ordinary roof, though its walls inside the boundary take their roles.
		var pilot := not HouseTypes.district_at(mid).is_empty()
		if pilot:
			district_roofs[run.x] = {"pilot": true}
		if _historic(mid, 0.0):
			continue
		var found := _lod2_host(pos, nrm, run, mid, grid, polys, cell, pilot_only, false)
		var legacy_host := found >= 0
		if not legacy_host:
			var run_box := Rect2(Vector2(lo.x, lo.z), Vector2(hi.x - lo.x, hi.z - lo.z)).grow(0.05)
			for box: Rect2 in pilot_boxes:
				if box.intersects(run_box):
					found = _lod2_host(pos, nrm, run, mid, grid, polys, cell, outside_pilot, true)
					break
		if found < 0:
			continue
		var bld := blds[found]
		var kind_s := str(bld["kind"])
		var height := hi.y - lo.y
		var old := _building_type(kind_s, polys[found], height)
		var record := role_rows[found]
		var roles := str(record[0])
		if not roles.is_empty() and marks != null:
			if not marks.keeps_building(bld) or not marks.skin_at(HouseTypes.outline_bounds(polys[found])).is_empty():
				roles = ""
		if not legacy_host and roles.is_empty():
			continue
		var hsh := absi(int(polys[found][0].x * 73.0 + polys[found][0].y * 31.0))
		if old > 0 or not roles.is_empty():
			var kept := HouseTypes.keeps_look(polys[found])
			var street := not kept and (_nowy_swiat(mid) or _powisle_distance(mid) <= POWISLE_REACH \
					or _near_boulevard(avenue, mid) or not _tamka_look(bld, polys[found], mid, hsh).is_empty())
			if kept or street:
				roles = ""
				if old > 0:
					for t in range(run.x, run.y):
						if legacy_host and uv2[t].x < 1.0 and col[t].a >= 0.9:
							uv2[t].x = typed_seed(old, uv2[t].x)
					var label := "kept look" if kept else "street list"
					census[label] = int(census.get(label, 0)) + 1
					continue
		var service := HouseTypes.service_type(bld, roles, height, bool(record[1]))
		var zone := HouseTypes.zone_at(mid)
		var low := HouseTypes.low_type(zone, kind_s, height) if old == 0 and legacy_host else 0
		if old == 0 and low == 0 and service == 0:
			continue
		var seed := fposmod(mid.x * 0.0731 + mid.y * 0.0417, 1.0)
		var picked := low
		if old > 0:
			# Eave: the median wall top (UV2.y, metres over the building's ground; plant boxes -1).
			var tops: Array[float] = []
			for t in range(run.x, run.y, 3):
				if absf(nrm[t].y) < 0.3 and uv2[t].y > 0.0:
					tops.append(uv2[t].y)
			tops.sort()
			var eave := tops[tops.size() / 2] if not tops.is_empty() else height
			var levels := HouseTypes.levels_from_h(float(bld.get("h", 0.0)))
			var floor_h := eave / levels if levels > 0 else 0.0
			var fp := HouseTypes.footprint(polys[found])
			var court := false
			for q: Vector2 in courts.get(Vector2i(floori(mid.x / cell), floori(mid.y / cell)), []):
				if Rect2(Vector2(lo.x, lo.z), Vector2(hi.x - lo.x, hi.z - lo.z)).grow(3.0).has_point(q):
					court = true
					break
			var fam := HouseTypes.family(TYPED_OFFICES.has(kind_s), eave, floor_h, fp.x, fp.y, court, HouseTypes.zone_family(zone))
			picked = HouseTypes.pick(zone, fam, eave, fp.x, fp.y, seed)
		var type := picked if legacy_host else 0
		var office := HouseTypes.modern_office(bld, height) if old > 0 else {}
		var measured: Rect2 = office.get("bounds", Rect2())
		# Match both extents of the surveyed body. The usual centre probe alone can land on an
		# office footprint under a different run (a podium, a neighbour, or a roof structure).
		var modern := legacy_host and measured.has_area() \
				and measured.position.distance_to(Vector2(lo.x, lo.z)) <= 0.08 \
				and measured.end.distance_to(Vector2(hi.x, hi.z)) <= 0.08 \
				and _unowned_office(polys[found], marks)
		var district_type := service if service > 0 else (1 if picked == 15 else picked)
		var plan := polys[found]
		var matches := {}
		# A verified glass office keeps its own facade on every wall, as on the OSM path.
		if not modern and not roles.is_empty() and not bld.has("u") and not bld.has("cut") and not bld.has("pil") \
				and float(bld.get("mh", 0.0)) < 1.0:
			matches = _district_lod2_faces(pos, nrm, col, uv2, run, painted, plan, roles, districts[found])
		var shown_type := HouseTypes.MODERN_GLASS_OFFICE if modern else type
		var type_name := HouseTypes.type_name(shown_type if matches.is_empty() else district_type)
		census[type_name] = int(census.get(type_name, 0)) + 1
		if type > 0:
			for t in range(run.x, run.y):
				if uv2[t].x < 1.0 and col[t].a >= 0.9:
					var wall_type := type
					if modern and absf(nrm[t].y) < 0.3 and uv2[t].y > 0.0 and not painted[t / 3]:
						wall_type = HouseTypes.MODERN_GLASS_OFFICE
					uv2[t].x = HouseTypes.encode(wall_type, uv2[t].x)
		if HouseTypes.replaces_osm(zone, bld.get("c", "")):
			var palette_seed := fposmod(seed * 3.7 + hsh * 0.618, 1.0)
			var paint := HouseTypes.low_wall(zone, kind_s, fposmod(hsh * 0.618, 1.0)) if low > 0 \
					else HouseTypes.wall(type, palette_seed)
			var glass_paint := HouseTypes.wall(HouseTypes.MODERN_GLASS_OFFICE, palette_seed) if modern else paint
			var district_paint := paint if matches.is_empty() or district_type == type \
					else HouseTypes.wall(district_type, palette_seed)
			_paint_run(pos, nrm, col, uv2, painted, run, paint, glass_paint, matches, district_paint)
		if not matches.is_empty():
			district_roofs[run.x] = {"pilot": true, "kind": HouseTypes.rhythm(district_type), "record": [plan, roles]} \
					if pilot else {"kind": _roof_kind(uv2, run)}
			_district_lod2_walls(pos, uv2, matches, district_type)
	if not _in_sector:
		var keys := census.keys()
		keys.sort()
		print("house types: %s" % ", ".join(keys.map(func(k): return "%s %d" % [k, census[k]])))
	return [col, uv2, district_roofs]


## The usual host search uses the box centre, then a metre behind the first wall. A pilot
## host can also turn up farther along a merged run or on the other side of a survey normal.
func _lod2_host(pos: PackedVector3Array, nrm: PackedVector3Array, run: Vector3i, mid: Vector2,
		grid: Dictionary, polys: Array[PackedVector2Array], cell: float, skip: Dictionary, search_run: bool) -> int:
	var found := _house_under(mid, grid, polys, cell, skip)
	if found >= 0:
		return found
	for t in range(run.x, run.y, 3):
		if absf(nrm[t].y) >= 0.3:
			continue
		var c := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
		var at := Vector2(c.x, c.z)
		var n := Vector2(nrm[t].x, nrm[t].z).normalized()
		found = _house_under(at - n, grid, polys, cell, skip)
		if found >= 0 or not search_run:
			return found
		found = _house_under(at + n, grid, polys, cell, skip)
		if found >= 0:
			return found
	return -1


## A merged run can cross the pilot boundary or contain walls from another footprint.
## Require the whole wall segment inside the district and evidence from the selected host.
func _district_lod2_faces(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, run: Vector3i, painted: PackedByteArray,
		plan: PackedVector2Array, roles: String, district: Dictionary) -> Dictionary:
	var boundary: PackedVector2Array = district["p"]
	var courts: Array[PackedVector2Array] = []
	for court: PackedVector2Array in district["courts"]:
		if Geometry2D.is_point_in_polygon(HouseTypes.outline_bounds(court).get_center(), plan):
			courts.append(court)
	var matches := {}
	for t in range(run.x, run.y, 3):
		if absf(nrm[t].y) >= 0.03 or col[t].a < 0.9 or uv2[t].y <= 0.0 or uv2[t].x >= 2.0 or painted[t / 3]:
			continue
		var out := Vector2(nrm[t].x, nrm[t].z).normalized()
		var dir := Vector2(-out.y, out.x)
		var ia := t
		var ib := t
		var itop := t
		var ibottom := t
		for k in range(t + 1, t + 3):
			var q := Vector2(pos[k].x, pos[k].z)
			if q.dot(dir) < Vector2(pos[ia].x, pos[ia].z).dot(dir):
				ia = k
			if q.dot(dir) > Vector2(pos[ib].x, pos[ib].z).dot(dir):
				ib = k
			if pos[k].y < pos[ibottom].y:
				ibottom = k
			if pos[k].y > pos[itop].y:
				itop = k
		var a := Vector2(pos[ia].x, pos[ia].z)
		var b := Vector2(pos[ib].x, pos[ib].z)
		if not HouseTypes.contains_wall(boundary, a, b):
			continue
		var role := HouseTypes.edge_role(plan, roles, a.lerp(b, 0.5), out, a.distance_to(b) * 0.5)
		if Geometry2D.is_point_in_polygon(a, plan) and Geometry2D.is_point_in_polygon(b, plan):
			var court_out := HouseTypes.court_normal(courts, a, b, out)
			if court_out != Vector2.ZERO and (court_out == out or role != HouseTypes.WallRole.PARTY_WALL):
				role = HouseTypes.WallRole.COURTYARD
				out = court_out
		if role != HouseTypes.WallRole.NONE:
			matches[t] = [a, b, out, ibottom, itop, role, ia, ib]
	return matches


## A matched wall's triangles take the role's window style (party walls plain stone, exposed
## courtyard and rear walls the shop-free window grid); street walls keep their own pattern.
func _district_lod2_walls(pos: PackedVector3Array, uv2: PackedVector2Array, matches: Dictionary, type: int) -> void:
	for t: int in matches:
		var role: int = (matches[t] as Array)[5]
		for k in range(t, t + 3):
			var style := uv2[k].x
			if type > 0 and type < HouseTypes.ROWS and type != HouseTypes.decode(style):
				style = HouseTypes.encode(type, HouseTypes.facade_seed(style) if style >= 1.0 else style)
			uv2[k].x = FacadeKit.district_wall_style(role, style)


## Paints a LoD2 run's walls, with separate tints for modern glass and matched pilot walls.
## A tint of alpha 0 keeps the bake's colour. Preserves the shading and the glass flag.
static func _paint_run(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, uv2: PackedVector2Array,
		painted: PackedByteArray, run: Vector3i, paint: Color, glass: Color,
		matches: Dictionary, district_paint: Color) -> void:
	if paint.a <= 0.0 and (matches.is_empty() or district_paint.a <= 0.0):
		return
	var ref := 0.0
	for t in range(run.x, run.y, 3):
		if absf(nrm[t].y) < 0.3 and col[t].a >= 0.9:
			for v in 3:
				ref = maxf(ref, col[t + v].get_luminance())
	if ref <= 0.001:
		return
	for t in range(run.x, run.y, 3):
		if absf(nrm[t].y) < 0.3 and col[t].a >= 0.9 and uv2[t].x < 2.0 and not painted[t / 3]:
			var tint := district_paint if matches.has(t) else paint
			if paint.a > 0.0 and glass.a > 0.0 and HouseTypes.decode(uv2[t].x) == HouseTypes.MODERN_GLASS_OFFICE:
				tint = glass
			if tint.a <= 0.0:
				continue
			for v in 3:
				var k := clampf(col[t + v].get_luminance() / ref, 0.5, 1.0)
				col[t + v] = Color(tint.r * k, tint.g * k, tint.b * k, col[t + v].a)


## The index of the house (in `polys`) a point stands in, or -1.
func _house_under(at: Vector2, grid: Dictionary, polys: Array[PackedVector2Array], cell: float, skip: Dictionary) -> int:
	for k in grid.get(Vector2i(floori(at.x / cell), floori(at.y / cell)), []):
		if not skip.has(k) and Geometry2D.is_point_in_polygon(at, polys[k]):
			return k
	return -1


## courts.json read once per builder (a sector build would parse it per call otherwise).
var _courts_cache := {}


## Courtyard centres (game/data/courts.json) in 48 m cells: a pre-war hint for a house beside one.
func _court_centres() -> Dictionary:
	if not _courts_cache.is_empty():
		return _courts_cache
	var out := _courts_cache
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/courts.json"))
	if not parsed is Dictionary:
		return out
	for c: Array in parsed.get("courts", []):
		var sum := Vector2.ZERO
		var n := 0
		for i in range(0, c.size() - 1, 2):
			sum += Vector2(float(c[i]), float(c[i + 1]))
			n += 1
		if n == 0:
			continue
		var at := sum / n
		var key := Vector2i(floori(at.x / 48.0), floori(at.y / 48.0))
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var k2 := key + Vector2i(dx, dz)
				if not out.has(k2):
					out[k2] = []
				(out[k2] as Array).append(at)
	return out


## A run's roof dress class: that of its first typed wall that has one.
func _roof_kind(uv2: PackedVector2Array, run: Vector3i) -> int:
	for t in range(run.x, run.y, 3):
		if uv2[t].x >= 1.0 and uv2[t].x < 2.0:
			# Modern office walls can stand under a roof still dressed by its legacy type.
			var type := HouseTypes.decode(uv2[t].x)
			if type != HouseTypes.MODERN_GLASS_OFFICE and HouseTypes.rhythm(type) != 0:
				return HouseTypes.rhythm(type)
	return 0


## The roofs lane (docs/design/roofs.md, RF2-RF3): each kept LoD2 building's parapets,
## tenement chimneys (RoofDress) into `dress`, the walls' own tile meshes.
## Its R4 type from the UV2 _typed_lod2 gave its walls. Load time only, both city paths.
func _roof_dress(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv: PackedVector2Array, uv2: PackedVector2Array, runs: Array[Vector3i], dress: Dictionary, district_roofs: Dictionary) -> void:
	var before := RoofDress.triangles
	for run in runs:
		var district: Dictionary = district_roofs.get(run.x, {})
		var kind := int(district["kind"]) if district.has("kind") else _roof_kind(uv2, run)
		var lo := Vector2(INF, INF)
		var hi := -lo
		for t in range(run.x, run.y, 3):
			lo = lo.min(Vector2(pos[t].x, pos[t].z))
			hi = hi.max(Vector2(pos[t].x, pos[t].z))
		var extra := RoofDress.building(pos, nrm, col, uv, run.x, run.y, kind, _historic((lo + hi) * 0.5, 0.0),
				district.has("pilot"), district.get("record", []))
		if not (extra["pos"] as PackedVector3Array).is_empty():
			_add_dress(dress, extra)
	if not _in_sector:
		print("roofs: %d parapet edges, %d chimneys, %d rooms, %d antennas, %d triangles (RF2-RF3)" % [RoofDress.parapets,
				RoofDress.chimneys, RoofDress.rooms, RoofDress.antennas, RoofDress.triangles - before])


## The colours of the plain LoD2 houses, in order: paint zones, house types, boulevard plasters. The last
## two repaint a whole run, so a zone's own colour, read off the real house, goes on again after them.
## Returns [colours, UV2s, pilot roof records].
func _repaint_lod2(marks, pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, dropped: PackedByteArray, runs: Array[Vector3i], painted: PackedByteArray) -> Array:
	var zoned: Dictionary[int, Color] = {}
	col = _paint_zones(marks, pos, nrm, col, uv2, dropped, painted, zoned)
	var typed := _typed_lod2(pos, nrm, col, uv2, runs, painted, marks)
	col = _boulevard_dress(pos, nrm, typed[0], runs)
	for t: int in zoned:
		col[t] = zoned[t]
	return [col, typed[1], typed[2]]


## Single plain LoD2 houses repainted by plan (landmarks shared.gd PAINT_ZONES; F's Krakowskie above
## check, 2026-12-13): their roof faces (steeper than 0.3 or flat) take the zone's roof colour, their
## walls (probed a metre inside) its wall colour. A landmark's triangles (UV2.x >= 1), glass and
## undersides are left alone. Its walls are marked in `painted` (the tenements' list), or the house
## types would paint them again (Mila 6, 2026-12-24). Load time only; the same on both city paths.
func _paint_zones(marks, pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, dropped: PackedByteArray, painted: PackedByteArray,
		zoned: Dictionary[int, Color]) -> PackedColorArray:
	var zones: Array = marks.paint_zones()
	var boxes: Array[Rect2] = []
	for z: Dictionary in zones:
		var ring: Array = z["ring"]
		var box := Rect2(ring[0], Vector2.ZERO)
		for q: Vector2 in ring:
			box = box.expand(q)
		boxes.append(box.grow(2.0))
	var rings: Array[PackedVector2Array] = []
	for z: Dictionary in zones:
		rings.append(PackedVector2Array(z["ring"]))
	for t in range(0, pos.size(), 3):
		if dropped[t / 3] or uv2[t].x >= 1.0 or col[t].a < 0.9 or nrm[t].y < -0.3:
			continue
		var c := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
		var at := Vector2(c.x, c.z)
		for k in zones.size():
			if not boxes[k].has_point(at):
				continue
			var z: Dictionary = zones[k]
			if nrm[t].y >= 0.3:
				if Geometry2D.is_point_in_polygon(at, rings[k]):
					var paint := Color(str(z["roof"]))
					for v in 3:
						col[t + v] = paint
						zoned[t + v] = paint
			elif z.has("wall") and absf(nrm[t].y) < 0.3:
				var probe := at - Vector2(nrm[t].x, nrm[t].z).normalized()
				if Geometry2D.is_point_in_polygon(probe, rings[k]):
					var paint := Color(str(z["wall"]))
					painted[t / 3] = 1
					for v in 3:
						col[t + v] = paint
						zoned[t + v] = paint
			break
	return col


## The historic districts: each LoD2 wall in them takes the colour and window seed of the
## OpenStreetMap house it stands on (its centre a metre inside the wall), so a block reads as
## a row of tenements, each its own colour and window rhythm, under a tiled roof. Load time only, both city paths
## (the house's own data, never which sector it came in). Returns [colours, UV2s] (packed
## arrays are copies).
func _tenement_facades(pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray,
		uv2: PackedVector2Array, dropped: PackedByteArray) -> Array:
	var dress := {"pos": PackedVector3Array(), "nrm": PackedVector3Array(), "col": PackedColorArray()}
	var cell := 24.0
	var grid := {}
	var polys: Array[PackedVector2Array] = []
	var looks: Array[Color] = []
	var seeds: Array[float] = []
	var roofs: Array[Color] = []
	var plain: Array[bool] = []  # Nowy Świat's and Dobra and Tamka's houses: the plaster only
	var roof_only: Array[bool] = []  # Krakowskie Przedmieście's: the roofs only (their fronts are photo_fronts')
	var trim: Array[bool] = []  # Dobra and Tamka's: the cornice and shop fronts too
	var styles: Array = []  # Tamka's photo looks (tamka.gd): balconies, a brick base, an attic
	for bld in data.get("buildings", []):
		var p: Array = bld["p"]
		if p.size() < 6 or NOT_TENEMENTS.has(str(bld.get("kind", ""))):
			continue
		var poly := _pts(p)
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		var nowy := _nowy_swiat(box.get_center())
		var hsh := absi(int(poly[0].x * 73.0 + poly[0].y * 31.0))
		var tk := {} if nowy else _tamka_look(bld, poly, box.get_center(), hsh)
		var powisle := not nowy and (not tk.is_empty() or _powisle_house(bld, poly, box.get_center()))
		# The historic ring's 40 m slack reaches Krakowskie's north end, whose houses' walls never
		# took the Old Town dress (the walls' probe uses no slack): there, the roofs only too.
		var kp := not nowy and not powisle and not _historic(box.get_center(), 0.0) and _krakowskie_roofs(box.get_center())
		if not nowy and not powisle and not kp and not _historic(box.get_center(), 40.0):
			continue
		var k := polys.size()
		polys.append(poly)
		roof_only.append(kp)
		plain.append(nowy or powisle)
		trim.append(powisle)
		styles.append(tk.get("style", {}))
		if not tk.is_empty():
			tamka_houses += 1
		var look := _osm_colour(bld["c"], Color(TENEMENTS[hsh % TENEMENTS.size()]))
		if nowy:
			look = Color(NOWY_PASTELS[(hsh / 7) % NOWY_PASTELS.size()]).lerp(look, 0.25)
		elif not tk.is_empty():
			look = tk["plaster"]
		elif powisle:
			look = Color(POWISLE_PASTELS[(hsh / 7) % POWISLE_PASTELS.size()]).lerp(look, 0.25)
		if box.get_center().distance_to(OldTownRoofs.PLAC) < PLAC_PALETTE_R:
			look = Color(PLAC_PASTELS[hsh % PLAC_PASTELS.size()]).lerp(look, 0.25)
		if box.get_center().distance_to(OldTownRoofs.RYNEK) < RYNEK_PALETTE_R:
			look = _rynek_look(str(bld.get("name", "")), str(bld["c"]), hsh, look)
		var tiles := _tile_colour(hsh)
		for r: Array in RYNEK_ROUND:
			if box.get_center().distance_to(r[0]) < 1.5:
				look = Color(str(r[1]))
				tiles = tiles.lerp(RYNEK_OLD_TILE, 0.45)
		looks.append(look)
		seeds.append(fposmod(hsh * 0.6180339887, 1.0))
		roofs.append(tiles)
		for gx in range(floori(box.position.x / cell), floori(box.end.x / cell) + 1):
			for gz in range(floori(box.position.y / cell), floori(box.end.y / cell) + 1):
				var key := Vector2i(gx, gz)
				if not grid.has(key):
					grid[key] = []
				(grid[key] as Array).append(k)
	var painted := PackedByteArray()
	painted.resize(pos.size() / 3)
	if polys.is_empty():
		return [col, uv2, dress, painted]
	var balc0 := TenementTrim.balconies
	var covered := _gable_ends(pos, nrm)
	var roof_tris := PackedInt32Array()  # the Old Town houses' tiled slopes, for the firewalls
	for t in range(0, pos.size(), 3):
		if dropped[t / 3] or uv2[t].x >= 1.0 or col[t].a < 0.9 or nrm[t].y > 0.95 or nrm[t].y < -0.3:
			continue  # a landmark's, glass, a flat roof or an underside
		# A steep LoD2 roof face (a mansard, UV2.y -1 from the bake) counts as roof too: the Old Town
		# roofs pass (2026-11-28) found them painted in the house's wall colour, a blue "roof".
		var pitched := nrm[t].y >= 0.3 or (nrm[t].y >= 0.1 and uv2[t].y < -0.5)
		var c := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
		# A wall's house is a metre behind it; a roof slope's is under its centre.
		var probe := Vector2(c.x, c.z) if pitched else Vector2(c.x, c.z) - Vector2(nrm[t].x, nrm[t].z).normalized()
		var cands: Array = grid.get(Vector2i(floori(probe.x / cell), floori(probe.y / cell)), [])
		if cands.is_empty():
			continue
		var in_old := _historic(probe, 0.0)
		for k in cands:
			if (in_old or plain[k] or roof_only[k]) and Geometry2D.is_point_in_polygon(probe, polys[k]):
				if roof_only[k]:
					# Krakowskie's tiled roofs (the aerial photo reads them reddish) take the Old
					# Town's tiles, dormers and firewalls; its zinc and copper roofs stay grey and
					# green, and its walls stay the photo fronts' (#1127).
					var reddish := col[t].r - maxf(col[t].g, col[t].b) > KP_RED
					if pitched and reddish:
						roof_tris.append(t)
						for v in 3:
							col[t + v] = col[t + v].lerp(roofs[k], TILE_MIX)
						var kx := OldTownRoofs.dress(pos[t], pos[t + 1], pos[t + 2], nrm[t], looks[k], roofs[k],
								fposmod(seeds[k] + pos[t].x * 0.0731 + pos[t].z * 0.0417, 1.0))
						if not kx.is_empty():
							_add_dress(dress, kx)
					break
				if plain[k]:
					if not pitched:
						painted[t / 3] = 1
						for v in 3:
							col[t + v] = looks[k]
							uv2[t + v].x = seeds[k]
						if trim[k] and absf(nrm[t].y) < 0.05:
							_powisle_trim(pos, nrm, t, looks[k], dress, styles[k])
					break
				# F's photos (2026-11-08): the walls take the shader's Old Town type (portals,
				# casements in cream surrounds, sills, painted bands on the market square's fronts)
				var wall_seed := HouseTypes.encode(HouseTypes.OLD_TOWN, seeds[k] * 0.5 + (0.5 if _faces_square(pos, nrm, t) else 0.0))
				for v in 3:
					if pitched:
						col[t + v] = col[t + v].lerp(roofs[k], TILE_MIX)
					else:
						painted[t / 3] = 1
						col[t + v] = looks[k]
						uv2[t + v].x = wall_seed
				if pitched:
					roof_tris.append(t)
					# Old Town roof detail (OldTownRoofs): a dormer, now and then a chimney. The
					# seed from the slope's place, not its index (a sector's batch numbers its
					# triangles differently from the whole map's: check_streaming's identity).
					var extra := OldTownRoofs.dress(pos[t], pos[t + 1], pos[t + 2], nrm[t], looks[k], roofs[k],
							fposmod(seeds[k] + pos[t].x * 0.0731 + pos[t].z * 0.0417, 1.0))
					if not extra.is_empty():
						_add_dress(dress, extra)
				else:
					_square_gables(pos, nrm, t, polys, grid, cell, looks, seeds, covered, dress)
				break
	var walled: Array[bool] = []
	for k in polys.size():
		walled.append(roof_only[k] or (not plain[k] and _historic(polys[k][0], 0.0)))
	_party_firewalls(pos, roof_tris, polys, walled, seeds, dress)
	if not _in_sector and tamka_houses > 0:
		print("tamka: %d houses in the photos' looks, %d balconies" % [tamka_houses, TenementTrim.balconies - balc0])
	return [col, uv2, dress, painted]


## The Old Town roofs pass (F, 2026-11-28, against the 3D Tiles views): from above, what makes
## the rebuilt Old Town read as a row of separate houses is the firewall between each two of them
## (a plastered wall standing a little over both roofs, following their slopes, with a stack of
## chimneys where it crosses the ridge). GUGiK models a block of tenements as one roof, so these
## stand on the OpenStreetMap houses' shared edges: each edge two historic houses share (not
## Nowy Świat's or Powiśle's plain dress; Krakowskie's tiled ones too) is sampled every FIREWALL_STEP against the LoD2 slopes on
## both sides (`roof_tris`), and OldTownRoofs.firewall builds the wall. A sector's batch holds every
## LoD2 building within its margin, so both sides are there for the walls in its own tiles (the
## same on both city paths). Load time only; triangles into the walls' tiles.
const FIREWALL_STEP := 0.8
const FIREWALL_MIN := 3.0      ## m, a shared edge shorter than this takes none
const FIREWALL_SNAP := 0.45    ## m, how close two houses' edges must lie to count as shared
func _party_firewalls(pos: PackedVector3Array, roof_tris: PackedInt32Array, polys: Array[PackedVector2Array],
		walled: Array[bool], seeds: Array[float], dress: Dictionary) -> void:
	if roof_tris.is_empty():
		return
	var cell := 8.0
	var slopes := {}
	for t in roof_tris:
		var lo := Vector2(minf(pos[t].x, minf(pos[t + 1].x, pos[t + 2].x)), minf(pos[t].z, minf(pos[t + 1].z, pos[t + 2].z)))
		var hi := Vector2(maxf(pos[t].x, maxf(pos[t + 1].x, pos[t + 2].x)), maxf(pos[t].z, maxf(pos[t + 1].z, pos[t + 2].z)))
		for gx in range(floori(lo.x / cell), floori(hi.x / cell) + 1):
			for gz in range(floori(lo.y / cell), floori(hi.y / cell) + 1):
				var key := Vector2i(gx, gz)
				if not slopes.has(key):
					slopes[key] = []
				(slopes[key] as Array).append(t)
	# The houses' edges in a coarse grid, to find each edge's neighbour.
	var ecell := 16.0
	var edges := {}
	for k in polys.size():
		if not walled[k]:
			continue
		var poly := polys[k]
		for i in poly.size():
			var mid := (poly[i] + poly[(i + 1) % poly.size()]) * 0.5
			var key := Vector2i(floori(mid.x / ecell), floori(mid.y / ecell))
			if not edges.has(key):
				edges[key] = []
			(edges[key] as Array).append(Vector2i(k, i))
	var walls := 0
	var before := (dress["pos"] as PackedVector3Array).size()
	for k in polys.size():
		if not walled[k]:
			continue
		var poly := polys[k]
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var length := a.distance_to(b)
			if length < FIREWALL_MIN:
				continue
			var dir := (b - a) / length
			# The stretch of this edge another house shares (its own edge parallel and on it).
			var t0 := INF
			var t1 := -INF
			var mid := (a + b) * 0.5
			var mk := Vector2i(floori(mid.x / ecell), floori(mid.y / ecell))
			for gx in range(mk.x - 1, mk.x + 2):
				for gz in range(mk.y - 1, mk.y + 2):
					for e: Vector2i in edges.get(Vector2i(gx, gz), []):
						if e.x <= k:
							continue  # each shared edge once, from the lower house
						var other := polys[e.x]
						var c := other[e.y]
						var d := other[(e.y + 1) % other.size()]
						if c.distance_to(d) < 0.5 or absf((d - c).normalized().dot(dir)) < 0.98:
							continue
						var nrm2 := Vector2(-dir.y, dir.x)
						if absf((c - a).dot(nrm2)) > FIREWALL_SNAP or absf((d - a).dot(nrm2)) > FIREWALL_SNAP:
							continue
						var u0 := clampf(minf((c - a).dot(dir), (d - a).dot(dir)), 0.0, length)
						var u1 := clampf(maxf((c - a).dot(dir), (d - a).dot(dir)), 0.0, length)
						if u1 - u0 >= FIREWALL_MIN:
							t0 = minf(t0, u0)
							t1 = maxf(t1, u1)
			if t1 - t0 < FIREWALL_MIN:
				continue
			# Sample the roofs either side, a little in from the shared stretch's ends.
			var side := Vector2(-dir.y, dir.x) * 0.6
			var tops: Array[Vector3] = []
			var lows: Array[float] = []
			var n := maxi(2, ceili((t1 - t0 - 0.6) / FIREWALL_STEP) + 1)
			for j in n:
				var at := a + dir * lerpf(t0 + 0.3, t1 - 0.3, float(j) / float(n - 1))
				var y1 := _slope_y(pos, slopes, cell, at + side)
				var y2 := _slope_y(pos, slopes, cell, at - side)
				if is_nan(y1) or is_nan(y2):
					continue  # a courtyard or a flat roof on one side: the wall skips it
				tops.append(Vector3(at.x, maxf(y1, y2), at.y))
				lows.append(minf(y1, y2))
			if tops.size() < 2 or tops.size() * 10 < n * 6:
				continue
			var extra := OldTownRoofs.firewall(tops, lows, seeds[k])
			if not extra.is_empty():
				_add_dress(dress, extra)
				walls += 1
	if not _in_sector:
		print("old town firewalls: %d, %d triangles" % [walls, ((dress["pos"] as PackedVector3Array).size() - before) / 3])


## The height of the highest LoD2 roof slope over `at` among `slopes` (grid of triangle starts,
## `cell` metres), NAN where there is none.
func _slope_y(pos: PackedVector3Array, slopes: Dictionary, cell: float, at: Vector2) -> float:
	var best := NAN
	for t: int in slopes.get(Vector2i(floori(at.x / cell), floori(at.y / cell)), []):
		var p0 := Vector2(pos[t].x, pos[t].z)
		var p1 := Vector2(pos[t + 1].x, pos[t + 1].z)
		var p2 := Vector2(pos[t + 2].x, pos[t + 2].z)
		var den := (p1.y - p2.y) * (p0.x - p2.x) + (p2.x - p1.x) * (p0.y - p2.y)
		if absf(den) < 0.0001:
			continue
		var w0 := ((p1.y - p2.y) * (at.x - p2.x) + (p2.x - p1.x) * (at.y - p2.y)) / den
		var w1 := ((p2.y - p0.y) * (at.x - p2.x) + (p0.x - p2.x) * (at.y - p2.y)) / den
		var w2 := 1.0 - w0 - w1
		if w0 < -0.001 or w1 < -0.001 or w2 < -0.001:
			continue
		var y := w0 * pos[t].y + w1 * pos[t + 1].y + w2 * pos[t + 2].y
		if is_nan(best) or y > best:
			best = y
	return best


## Krakowskie Przedmieście's centre line (OSM, Plac Zamkowy to Świętokrzyska), a constant
## and not the roads: a sector batch's and a chunk's `data` hold no roads, and both city paths
## must pick the same houses.
const KP_LINE: Array[Vector2] = [Vector2(-716.8, -1333.1), Vector2(-710.1, -1326.7), Vector2(-705.5, -1318.1), Vector2(-695.6, -1279), Vector2(-690.3, -1257.8), Vector2(-684.1, -1233.8), Vector2(-682.9, -1227.3), Vector2(-679.7, -1206.2), Vector2(-677.6, -1185.5), Vector2(-668.9, -1113.9), Vector2(-665.5, -1094.9), Vector2(-657.1, -1064.2), Vector2(-649.7, -1040.9), Vector2(-643, -1021.6), Vector2(-620.6, -972.7), Vector2(-608.5, -945), Vector2(-607.8, -943.2), Vector2(-600.3, -922.4), Vector2(-597, -914.5), Vector2(-590.2, -897.6), Vector2(-577.4, -866.8), Vector2(-569.7, -847.9), Vector2(-567.1, -841.5), Vector2(-554.8, -812), Vector2(-536.8, -768.2), Vector2(-530.4, -752), Vector2(-529.7, -750.4), Vector2(-524.1, -736.4), Vector2(-499.5, -673.4), Vector2(-483.5, -632.4), Vector2(-480.3, -623.9), Vector2(-471.2, -599.8), Vector2(-460.7, -572.4), Vector2(-445.9, -533.6), Vector2(-441.6, -520.9), Vector2(-438.3, -508.8), Vector2(-437.3, -503.5), Vector2(-437.1, -502.4), Vector2(-435.9, -493.1), Vector2(-435.3, -482.3), Vector2(-434.6, -470.5), Vector2(-434, -464.8)]

## The Old Town roofs pass, Krakowskie Przedmieście (F, 2026-11-28): its tenements' tiled roofs
## take the Old Town's tiles, dormer rows and firewalls (not their fronts: photo_fronts.json's).
## A house counts within KP_ROOF_REACH of the street's centre line; KP_RED is how much redder
## than green and blue a LoD2 slope's aerial colour must be to count as tiled.
const KP_ROOF_REACH := 45.0
const KP_RED := 0.03


static func _krakowskie_roofs(at: Vector2) -> bool:
	for i in KP_LINE.size() - 1:
		var a: Vector2 = KP_LINE[i]
		if absf(at.x - a.x) > 160.0 or absf(at.y - a.y) > 160.0:
			continue
		if Geometry2D.get_closest_point_to_segment(at, a, KP_LINE[i + 1]).distance_to(at) < KP_ROOF_REACH:
			return true
	return false


## A Market Square house's painted colour: its OSM colour when it has one, the named table's,
## else a pick from RYNEK_PASTELS by the house's hash (neighbours differ: the hash steps by 3).
func _rynek_look(bname: String, osm: String, hsh: int, fallback: Color) -> Color:
	if osm != "":
		return fallback
	if RYNEK_NAMED.has(bname):
		return Color(RYNEK_NAMED[bname])
	return Color(RYNEK_PASTELS[(hsh / 3) % RYNEK_PASTELS.size()])


## Whether wall triangle `t` faces the Old Town market square (within SQUARE_FRONT_R of its
## centre, turned towards it): the shader paints its floor lines in bands.
func _faces_square(pos: PackedVector3Array, nrm: PackedVector3Array, t: int) -> bool:
	var n := Vector2(nrm[t].x, nrm[t].z)
	if n.length() < 0.9:
		return false
	var mid := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
	var to_square := OldTownRoofs.RYNEK - Vector2(mid.x, mid.z)
	return to_square.length() < SQUARE_FRONT_R and n.normalized().dot(to_square.normalized()) > 0.6


## G7: a house's roof colour from its hash: a weighted pick from TILES, then a lightness shift of
## up to +-9 per cent so neighbours of one tile still differ.
func _tile_colour(hsh: int) -> Color:
	var total := 0
	for w: int in TILE_WEIGHTS:
		total += w
	var pick := (hsh * 7) % total
	var i := 0
	while pick >= TILE_WEIGHTS[i]:
		pick -= TILE_WEIGHTS[i]
		i += 1
	var shade := (float((hsh / 11) % 100) / 99.0 - 0.5) * 0.18
	var col := Color(TILES[i])
	return col.lightened(shade) if shade > 0.0 else col.darkened(-shade)


## Appends `extra` ("pos", "nrm", "col") to `dress`. Packed arrays are copies when read out of
## a Dictionary, so they are written back.
func _add_dress(dress: Dictionary, extra: Dictionary) -> void:
	for key: String in ["pos", "nrm", "col"]:
		var merged = dress[key]
		merged.append_array(extra[key])
		dress[key] = merged


## The key of a horizontal edge (both ends at one height), ends in either order.
func _edge_key(p: Vector3, q: Vector3) -> String:
	var a := "%d,%d,%d" % [roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)]
	var b := "%d,%d,%d" % [roundi(q.x * 10.0), roundi(q.y * 10.0), roundi(q.z * 10.0)]
	return a + ">" + b if a < b else b + ">" + a


## The horizontal wall edges round the Old Town square that have a triangle ABOVE them (a real
## LoD2 gable end or a taller storey): those take no stepped gable. Returns {key: true}.
func _gable_ends(pos: PackedVector3Array, nrm: PackedVector3Array) -> Dictionary:
	var covered := {}
	for t in range(0, pos.size(), 3):
		if absf(nrm[t].y) > 0.3 or not _near_square(Vector2(pos[t].x, pos[t].z)):
			continue
		for i in 3:
			var p := pos[t + i]
			var q := pos[t + (i + 1) % 3]
			var o := pos[t + (i + 2) % 3]
			if absf(p.y - q.y) < 0.02 and o.y > p.y + 0.3:
				covered[_edge_key(p, q)] = true
	return covered


func _near_square(at: Vector2) -> bool:
	var d := at.distance_to(OldTownRoofs.RYNEK)
	if d > OldTownRoofs.GABLE_NEAR and d < OldTownRoofs.GABLE_FAR:
		return true
	var p := at.distance_to(OldTownRoofs.PLAC)
	return p > OldTownRoofs.PLAC_NEAR and p < OldTownRoofs.PLAC_FAR


## Stepped gables (OldTownRoofs.gable) on the top edge of a wall triangle `t` of a house round
## the Old Town market square's east side, facing the square: one per house-width bay. Their
## triangles join `dress` (the walls' own tile meshes, so no draw call is added).
func _square_gables(pos: PackedVector3Array, nrm: PackedVector3Array, t: int, polys: Array[PackedVector2Array],
		grid: Dictionary, cell: float, looks: Array[Color], seeds: Array[float], covered: Dictionary,
		dress: Dictionary) -> void:
	var n := Vector3(nrm[t].x, 0.0, nrm[t].z)
	if n.length() < 0.9:
		return  # a sloped wall: not a plain front
	n = n.normalized()
	for i in 3:
		var p := pos[t + i]
		var q := pos[t + (i + 1) % 3]
		var o := pos[t + (i + 2) % 3]
		if absf(p.y - q.y) > 0.02 or o.y > p.y - 0.5:
			continue  # not a top edge
		var mid := (p + q) * 0.5
		var at := Vector2(mid.x, mid.z)
		if covered.has(_edge_key(p, q)) or not _near_square(at):
			continue
		# Rynek: the east side only (right of the square's centre), the front turned towards it.
		# Plac Zamkowy: every front turned towards the column, in a mix of gable kinds.
		var on_plac := at.distance_to(OldTownRoofs.PLAC) < OldTownRoofs.PLAC_FAR
		var centre := OldTownRoofs.PLAC if on_plac else OldTownRoofs.RYNEK
		if not on_plac and at.x < OldTownRoofs.RYNEK.x + 8.0:
			continue
		if n.dot(Vector3(centre.x - mid.x, 0.0, centre.y - mid.z).normalized()) < 0.6:
			continue
		var length := p.distance_to(q)
		var bays := maxi(1, roundi(length / OldTownRoofs.GABLE_BAY))
		for k in bays:
			var a := p.lerp(q, float(k) / bays)
			var b := p.lerp(q, float(k + 1) / bays)
			var bm := (a + b) * 0.5
			var probe := Vector2(bm.x, bm.z) - Vector2(n.x, n.z)
			var wall := Color("#d9c9a8")
			var seed := fposmod(float(k) * 0.37 + bm.x * 0.013, 1.0)
			for h in grid.get(Vector2i(floori(probe.x / cell), floori(probe.y / cell)), []):
				if Geometry2D.is_point_in_polygon(probe, polys[h]):
					wall = looks[h]
					seed = seeds[h]
					break
			var extra := OldTownRoofs.plac_gable(a, b, n, wall, seed) if on_plac else OldTownRoofs.gable(a, b, n, wall, seed)
			if not extra.is_empty():
				_add_dress(dress, extra)


## Whether an OpenStreetMap house is one of Dobra's or Tamka's pre-war tenements: its centre
## within POWISLE_REACH of either street (outside the historic districts) and R4 type 1.
func _powisle_house(bld: Dictionary, poly: PackedVector2Array, centre: Vector2) -> bool:
	if _historic(centre, 0.0) or _powisle_distance(centre) > POWISLE_REACH:
		return false
	var kind := str(bld.get("kind", ""))
	return _building_type(kind, poly, float(bld.get("h", 0.0))) == 1


## Powiśle's photographed houses (powisle_houses.gd) and Tamka's look (tamka.gd `house`): one of the photographed houses, or an
## ordinary home on Tamka (outside the historic districts) in the photos' plasters; {} otherwise.
func _tamka_look(bld: Dictionary, poly: PackedVector2Array, centre: Vector2, hsh: int) -> Dictionary:
	var photo := PowisleHouses.look(poly, centre)
	if not photo.is_empty():
		return photo
	if absf(centre.x - 110.0) > 420.0 or absf(centre.y + 440.0) > 260.0:
		return {}
	var kind := str(bld.get("kind", ""))
	var home := TAMKA_HOMES.has(kind) and float(bld.get("h", 0.0)) >= 8.0 and not _historic(centre, 0.0)
	var on := home and Tamka.distance(centre) < Tamka.REACH
	return Tamka.house(poly, on, hsh)


## Tamka's houses given a photo look in this build (tamka.gd), for the build's report.
var tamka_houses := 0
const TAMKA_HOMES := ["apartments", "yes", "residential", "house"]


## The distance from a point to the nearest Dobra or Tamka centre line (INF beyond 80 m).
func _powisle_distance(at: Vector2) -> float:
	var best := INF
	for sg: Array in _street_lines(&"powisle", POWISLE_STREETS):
		if absf(at.x - sg[0].x) > 80.0 or absf(at.y - sg[0].y) > 80.0:
			continue
		best = minf(best, Geometry2D.get_closest_point_to_segment(at, sg[0], sg[1]).distance_to(at))
	return best


## The centre lines [a, b] of the named streets in `data` (bridges apart), read once and kept under `key`.
## An entry, empty or not, is the only sign that the roads were read: until 2026-12-26 a separate flag said
## so, build_sector emptied the lines but not the flag, and every sector after a builder's first had no
## Dobra, Tamka or Nowy Świat, so their houses lost their fronts in the prebuilt city.
func _street_lines(key: StringName, names: Array) -> Array:
	if _data_streets.has(key):
		return _data_streets[key]
	var lines := []
	for r in data.get("roads", []):
		if not names.has(str(r.get("name", ""))) or bool(r.get("bridge", false)):
			continue
		var p: Array = r["p"]
		for i in range(0, p.size() - 3, 2):
			lines.append([Vector2(float(p[i]), float(p[i + 1])), Vector2(float(p[i + 2]), float(p[i + 3]))])
	_data_streets[key] = lines
	return lines
var _data_streets := {}  # `_street_lines`' cache, for one sector's `data`: build_sector clears it


## One wall triangle `t` of a Dobra or Tamka tenement: its cornice, string course and, when the
## wall faces the street, its shop front (TenementTrim) into `dress`.
func _powisle_trim(pos: PackedVector3Array, nrm: PackedVector3Array, t: int, plaster: Color, dress: Dictionary,
		style := {}) -> void:
	var n := Vector3(nrm[t].x, 0.0, nrm[t].z)
	if n.length() < 0.9:
		return
	n = n.normalized()
	var mid := (pos[t] + pos[t + 1] + pos[t + 2]) / 3.0
	var at := Vector2(mid.x, mid.z)
	# the wall faces the street when a point 8 m out is nearer to it than the wall itself
	var street := _street_distance(at) < POWISLE_SHOP_REACH and \
			_street_distance(at + Vector2(n.x, n.z) * 8.0) < _street_distance(at)
	if style.has("fronts"):
		street = PowisleHouses.faces_front(style, Vector2(n.x, n.z))
	var out := {"pos": [], "nrm": [], "col": []}
	TenementTrim.wall(out, pos[t], pos[t + 1], pos[t + 2], n, plaster, street, style)
	if not (out["pos"] as Array).is_empty():
		_add_dress(dress, {"pos": PackedVector3Array(out["pos"]), "nrm": PackedVector3Array(out["nrm"]),
				"col": PackedColorArray(out["col"])})


## The distance to Dobra's or Tamka's centre line: the sector's own roads, and Tamka's whole line
## (tamka.gd CENTRE) since a sector may hold a house but not the street in front of it.
func _street_distance(at: Vector2) -> float:
	return minf(_powisle_distance(at), Tamka.distance(at))


## Whether a point is within `slack` metres of a historic district (HISTORIC), or inside
## Mariensztat (MARIENSZTAT, whose edges already keep whole houses: no slack there).
func _historic(at: Vector2, slack: float) -> bool:
	for d in HISTORIC:
		if at.distance_to(Vector2(d.x, d.y)) < d.z + slack:
			return true
	if _mariensztat.is_empty():
		_mariensztat = PackedVector2Array(MARIENSZTAT)
	return Geometry2D.is_point_in_polygon(at, _mariensztat)
var _mariensztat := PackedVector2Array()


## Whether a point stands in the houses of Nowy Świat (NOWY_REACH of its centre line, short of
## Al. Jerozolimskie), apart from the historic districts, which keep their own dress.
func _nowy_swiat(at: Vector2) -> bool:
	for sg: Array in _street_lines(&"nowy", [NOWY_STREET]):
		if sg[0].y >= NOWY_END_Z or sg[1].y >= NOWY_END_Z:
			continue
		if absf(at.x - sg[0].x) > 80.0 or absf(at.y - sg[0].y) > 80.0:
			continue
		if Geometry2D.get_closest_point_to_segment(at, sg[0], sg[1]).distance_to(at) < NOWY_REACH:
			return not _historic(at, 0.0)
	return false


## The named Royal Route streets' segments in this map or sector: [a, b, half width + reach].
func _royal_segments() -> Array:
	var out := []
	for r in data.get("roads", []):
		if not ROYAL_STREETS.has(r.get("name", "")):
			continue
		var p: Array = r["p"]
		var reach := float(r.get("w", 6.0)) * 0.5 + ROYAL_REACH
		for i in range(0, p.size() - 3, 2):
			out.append([Vector2(float(p[i]), float(p[i + 1])), Vector2(float(p[i + 2]), float(p[i + 3])), reach])
	return out


## Whether a lamp at (x, z) is one of the historic lanterns.
func _on_royal_route(x: float, z: float, royal: Array) -> bool:
	var at := Vector2(x, z)
	if at.distance_to(Vector2(OLD_TOWN.x, OLD_TOWN.y)) < OLD_TOWN.z:
		return true
	for s in royal:
		if absf(at.x - s[0].x) > 100.0 or absf(at.y - s[0].y) > 100.0:
			continue
		if Geometry2D.get_closest_point_to_segment(at, s[0], s[1]).distance_to(at) < float(s[2]):
			return true
	return false


## One named street's segments: [a, b, half width + ROYAL_REACH].
func _street_segments(street: String) -> Array:
	var out := []
	for r in data.get("roads", []):
		if r.get("name", "") != street:
			continue
		var p: Array = r["p"]
		var reach := float(r.get("w", 6.0)) * 0.5 + ROYAL_REACH
		for i in range(0, p.size() - 3, 2):
			out.append([Vector2(float(p[i]), float(p[i + 1])), Vector2(float(p[i + 2]), float(p[i + 3])), reach])
	return out


## A lamp within reach of one of `segs`: the unit direction from it to the street's centre line
## (where its crozier points); ZERO when it is not on that street.
func _kp_facing(at: Vector2, segs: Array) -> Vector2:
	var best := INF
	var dir := Vector2.ZERO
	for s in segs:
		if absf(at.x - s[0].x) > 150.0 or absf(at.y - s[0].y) > 150.0:
			continue
		var c := Geometry2D.get_closest_point_to_segment(at, s[0], s[1])
		var d := c.distance_to(at)
		if d < float(s[2]) and d < best:
			best = d
			dir = (c - at).normalized() if d > 0.3 else (s[1] - s[0]).normalized().orthogonal()
	return dir


## A soft glow round every lamp head (glow.gdshader, billboards; `heads` in world space),
## under a "LampHalos" node the game shows only when the lights are on. Each halo shares its pole's tile.
func _draw_post_lamps(kind: String, spots: Array[Transform3D], glows: Array[Color], radius: float) -> void:
	var slots := PackedInt32Array()
	for t in spots:
		if _owns(Vector2(t.origin.x, t.origin.z)):
			var row := _posts.add(t.origin, radius, RoadPosts.SOLID_HIGH, RoadPosts.FALL_METAL)
			_posts.lamps[t.origin] = row
			slots.append(row)
		else:
			slots.append(-1)
	for mmi in _tree_multimesh(_shared[kind], _shared["fixture"], spots, [], glows, null, &"", null, [], slots, PackedInt32Array(), &"lamp"):
		mmi.add_to_group(SMALL_CASTERS, true)


## The pavement's low bollards fall like the lamps, so each is an instance of its own: the ones of
## street_details.json (its merged mesh leaves them out) and the ones the street rules place
## (street_bollards.json, [x, z, yaw]). The poles of the stop, parking and D-6 signs are drawn by
## their own scripts in merged meshes, so they can only hold the car.
func _build_street_posts(material: Material) -> void:
	for piece in dressing(DRESSING_ROOM.keys()):
		if not _in_sector or _sector_rect.grow(6.0).has_point(Vector2(piece.x, piece.y)):
			_prop_room.post(Vector2(piece.x, piece.y), piece.z)
	for pole in RoadPosts.plate_poles():
		if not _in_sector or _sector_rect.grow(6.0).has_point(Vector2(pole.x, pole.y)):
			_prop_room.post(Vector2(pole.x, pole.y), pole.z)
	var spots: Array[Transform3D] = []
	var slots := PackedInt32Array()
	for r in range(0, _posts.rows.size(), RoadPosts.STRIDE):
		_prop_room.post(Vector2(_posts.rows[r], _posts.rows[r + 2]), _posts.rows[r + 3])
	_ad_cases = StreetAds.settle(self)
	for at: Vector2 in RoadPosts.bollard_spots():
		if not _owns(at) or _posts.on_road(at) \
				or _prop_room.taken(PropRoom.corners(at, 0.0, Vector2.ONE * RoadPosts.BOLLARD_RADIUS)):
			continue  # in a lane, or in a trunk, a lamp or a fence that already closes the gap
		_prop_room.post(at, RoadPosts.BOLLARD_RADIUS)
		var foot := Vector3(at.x, ground_height(at.x, at.y), at.y)
		spots.append(Transform3D(Basis.IDENTITY, foot))
		slots.append(_posts.add(foot, RoadPosts.BOLLARD_RADIUS, RoadPosts.BOLLARD_HIGH, RoadPosts.FALL_LOW))
	for mmi in _tree_multimesh(_shared["bollard"], material, spots, [], [], null, &"", null, [], slots, PackedInt32Array(), &"bollard"):
		mmi.add_to_group(SMALL_CASTERS, true)
	for pole: Vector3 in RoadPosts.sign_poles():
		var at := Vector2(pole.x, pole.y)
		if not _owns(at):
			continue
		var y := ground_height(at.x, at.y)
		var top := platform_top(at.x, at.y)
		_posts.add(Vector3(at.x, y if is_nan(top) else maxf(y, top), at.y), pole.z, RoadPosts.SOLID_HIGH, RoadPosts.HOLD_MAST)
		_prop_room.post(at, pole.z)
	var signs: Array = data.get("furniture_signs", [])
	for i in range(0, signs.size(), 7):
		var at := Vector2(signs[i], signs[i + 1])
		if _owns(at):
			_posts.add(Vector3(at.x, ground_height(at.x, at.y), at.y), 0.04, RoadPosts.SOLID_HIGH, RoadPosts.HOLD_MAST)
			_prop_room.post(at, 0.04)


func _build_lamp_halos(heads: Array[Transform3D], glows: Array[Color], supports: Array[Vector3],
		street_heads := 0) -> void:
	var holder := Node3D.new()
	holder.name = "LampHalos"
	# Loop 3c: in the group main.gd shows at night, so every sector's halos follow the lights.
	holder.add_to_group("night_lights", true)
	_out.add_child(holder)
	var none: Array[Color] = []
	var slots := PackedInt32Array()
	var wet_offsets := PackedInt32Array()
	var wet := 0
	for i in heads.size():
		var t := supports[i]
		var owned := _owns(Vector2(t.x, t.z))
		slots.append(_posts.lamps.get(t, -1) if i < street_heads and owned else -1)
		wet_offsets.append(wet)
		if owned or note_reach != 0:
			wet += 7  # same order and stride as _wet_lamp_records
	_tree_multimesh(_shared["halo_quad"], _shared["halo"], heads, glows, none, holder, &"", null, supports, slots, wet_offsets)
	for c in holder.get_children():
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## ADR-0036: this build's street-lamp heads for the wet streaks (wet_streaks.gd), 7 floats each:
## head x, y, z, the ground's height under the head, the lamp's colour r, g, b.
## Each record belongs to the support's tile, just like the halo.
## Saved on the root as the "wet_lamps" meta (the whole city's map with --monolithic).
var _wet_lamps := PackedFloat32Array()


func _wet_lamp_records(heads: Array[Transform3D], glows: Array[Color], supports: Array[Vector3]) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in heads.size():
		var support := supports[i]
		if _in_sector and Vector2i(floori(support.x / INSTANCE_TILE), floori(support.z / INSTANCE_TILE)) != _sector and note_reach == 0:
			continue
		var o := heads[i].origin
		var c: Color = glows[i] if i < glows.size() else LED_GLOW
		out.append_array([o.x, o.y, o.z, ground_height(o.x, o.z), c.r, c.g, c.b])
	return out


## Night plan C1 (docs/changes/2026-11-29-aviation-lamps.md): every building of AVIATION_H metres
## or more carries steady red aviation lamps at night, as Warsaw's towers do. Their halos go in
## the street lamps' halo MultiMesh (`_build_lamp_halos`), so they cost no draw call.
const AVIATION_H := 55.0
const AVIATION_GLOW := Color(1.0, 0.06, 0.03, 1.0)
## The share of the street lamps' 4.6 m halo an aviation lamp's takes (glow.gdshader keeps a
## billboard instance's scale): a hard red point from the car, still a dot from the helicopter.
const AVIATION_SIZE := 0.42
## ...and never under this many pixels across (glow.gdshader `small_px`): from the helicopter
## the 1.9 m halo would be a pixel or two.
const AVIATION_PX := 13.0
## A tower's parts closer than this (their boxes grown by it) are one tower: one set of lamps,
## on its tallest part.
const AVIATION_GAP := 6.0
## A tower whose tallest part is narrower than this (its box's short side) has one lamp, on top
## in the middle; a wider one three, at the corners (as landmarks/common.gd `_aviation`).
const AVIATION_ONE := 14.0
## Halo transforms built by `_aviation_lamps` for this build's `_build_street_furniture`.
var _av_heads: Array[Transform3D] = []


## Night plan C1: the aviation lamps of this build. A site's eligible registered lamps
## get a halo each; every other tower (the parts of AVIATION_H
## or more, clustered) gets lamps on its tallest part, at the height the built roof grid holds
## there (LoD2, the map's buildings or a site, whichever stands), never a second set on a site's
## tower. Built after the landmarks, so the roof grid is whole; tiles outside the sector drop
## their lamps in `_tree_multimesh`, as the street lamps' are.
func _aviation_lamps(site_pts: PackedVector3Array) -> void:
	_av_heads.clear()
	for p in site_pts:
		_av_heads.append(_av_transform(p))
	var parts: Array = []  # [poly, box, h]
	for bld: Dictionary in data.get("buildings", []):
		if float(bld["h"]) < AVIATION_H or (bld["p"] as Array).size() < 6 or bld.has("br"):
			continue
		if str(bld.get("u", "")) == "none":
			continue
		var poly := _pts(bld["p"])
		parts.append([poly, _poly_box(poly), float(bld["h"])])
	# Union-find over the boxes grown by AVIATION_GAP: the parts of one tower.
	var up := range(parts.size())
	var find := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for i in parts.size():
		var bi: Rect2 = (parts[i][1] as Rect2).grow(AVIATION_GAP)
		for j in range(i + 1, parts.size()):
			if bi.intersects(parts[j][1] as Rect2):
				var ri: int = find.call(i)
				var rj: int = find.call(j)
				if ri != rj:
					up[maxi(ri, rj)] = mini(ri, rj)
	var tallest := {}  # root -> index of its tallest part (the first of equals, in data order)
	var box := {}  # root -> the tower's whole box
	for i in parts.size():
		var r: int = find.call(i)
		if not tallest.has(r) or float(parts[i][2]) > float(parts[tallest[r]][2]):
			tallest[r] = i
		box[r] = (box[r] as Rect2).merge(parts[i][1]) if box.has(r) else parts[i][1]
	var roots: Array = tallest.keys()
	roots.sort()
	for r: int in roots:
		var reach: Rect2 = (box[r] as Rect2).grow(20.0)
		var lit := false
		for p in site_pts:
			if reach.has_point(Vector2(p.x, p.z)):
				lit = true  # a site models this tower and its lamps
				break
		if lit:
			continue
		var poly: PackedVector2Array = parts[tallest[r]][0]
		var plan: Rect2 = parts[tallest[r]][1]
		var ground := INF
		for q in poly:
			ground = minf(ground, terrain_height(q.x, q.y))
		var top := ground + float(parts[tallest[r]][2])
		var c := plan.get_center()
		var spots := PackedVector2Array()
		if minf(plan.size.x, plan.size.y) < AVIATION_ONE:
			spots.append(c if Geometry2D.is_point_in_polygon(c, poly) else poly[0].lerp(c, 0.2))
		else:
			var lo := plan.position
			var hi := plan.end
			for corner: Vector2 in [Vector2(lo.x, hi.y), hi, Vector2(hi.x, lo.y)]:
				var p := corner
				if not Geometry2D.is_point_in_polygon(p, poly):
					var best := INF
					for i in poly.size():
						var q := Geometry2D.get_closest_point_to_segment(corner, poly[i], poly[(i + 1) % poly.size()])
						if q.distance_to(corner) < best:
							best = q.distance_to(corner)
							p = q
				spots.append(p + (c - p).normalized() * minf(1.0, p.distance_to(c)))
		for p in spots:
			# The roof the city built here (a LoD2 roof can sit a few metres off the map's height;
			# a mast in the same 8 m cell must not lift a corner lamp into the air).
			var y := _built_roof(p.x, p.y)
			y = top if y == NO_ROOF else clampf(y, top - 8.0, top + 3.0)
			_av_heads.append(_av_transform(Vector3(p.x, y + 0.45, p.y)))


func _av_transform(at: Vector3) -> Transform3D:
	return Transform3D(Basis().scaled(Vector3.ONE * AVIATION_SIZE), at)


## A square of `size` metres centred on the origin, UV 0..1, white: a halo sprite.
static func halo_quad(size: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := size * 0.5
	var corners := [Vector3(-h, h, 0), Vector3(h, h, 0), Vector3(h, -h, 0), Vector3(-h, -h, 0)]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_color(Color.WHITE)
		st.set_uv(uvs[k])
		st.add_vertex(corners[k])
	return st.commit()


## Neon shop signs (neon_signs.gd) on the ground floor of about a third of the
## buildings with a street in front: on the longest wall facing it, if the word
## fits. They go under a "Neon" node the game shows only when the lights are on.
## The landmarks loop: the landmarks' own big signs (`marks.signs`: word, the middle of its
## bottom edge, the wall's outward normal, the scale over a shop sign), lit by day and night
## (INSTANCE_CUSTOM.z = 2), so not under the night lights' holder.
## Loop 3e merge: the sectors share one Landmarks, whose `signs` grow with every landmark it
## builds, and a landmark can be built by more than one sector; so each sector takes only the
## signs standing in it, and the list is emptied after each build.
## `xmas`: the Christmas set's own signs, in a holder of their own (XMAS_SET).
func _build_landmark_signs(marks, xmas := false) -> void:
	var from: Array = marks.xmas_signs if xmas else marks.signs
	var list: Array = from.duplicate()
	from.clear()
	if _in_sector:
		list = list.filter(func(s: Array) -> bool: return _sector_rect.has_point(Vector2((s[1] as Vector3).x, (s[1] as Vector3).z)))
	if list.is_empty():
		return
	_make_shared()
	var spots: Array[Transform3D] = []
	var colours: Array[Color] = []
	var custom: Array[Color] = []
	var all := Neon.all_words()
	for sign: Array in list:
		var word: String = sign[0]
		var t := Neon.place(word, sign[1], sign[2])
		var k: float = sign[3]
		var style := float(sign[5]) if sign.size() > 5 else 2.0
		var panel := style == Neon.LANTERN_PANEL
		var width := Neon.ROW_H * Neon.PIXEL if panel else t.basis.x.length()
		var depth := 0.0 if panel else 0.4
		t.basis = Basis(t.basis.x.normalized() * width * k, t.basis.y * k, t.basis.z)
		t.origin = sign[1] + Vector3.UP * (t.basis.y.length() * 0.5) + t.basis.z * depth
		spots.append(t)
		colours.append(sign[4])
		custom.append(Color(all.find(word), float(Neon.word_width(word) + 2 * Neon.PAD) / Neon.ATLAS_W, style, 0.0))
	var holder := Node3D.new()
	holder.name = "LandmarkSignsXmas" if xmas else "LandmarkSigns"
	if xmas:
		holder.add_to_group(XMAS_SET, true)
	_out.add_child(holder)
	_tree_multimesh(_shared["neon_quad"], _shared["neon"], spots, colours, custom, holder)
	for c in holder.get_children():
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Where a shop's neon goes on a painted house wall: its foot over the door covers and across the top of the shop
## board, so the word lights the strip under the first floor's windows. [the wall's middle, normal, length, height], by
## cells of 16 m, noted as the walls are drawn (`_sign_line`).
var _sign_lines := {}


func _note_sign_line(mid: Vector2, n: Vector2, length: float, level: float, style: float) -> void:
	var grid := HouseTypes.facade_grid(HouseTypes.typed_style(style))
	if grid.x <= 0.0:
		return
	var cell := Vector2i((mid / 16.0).floor())
	if not _sign_lines.has(cell):
		_sign_lines[cell] = []
	(_sign_lines[cell] as Array).append([mid, n, length, level + sign_foot(grid.x, HouseEntrances.cover_top(style))])


## The foot of a neon word over the pavement: over the door covers, its letters just over a ground floor `storey` high.
static func sign_foot(storey: float, cover: float) -> float:
	return maxf(storey - Neon.PAD * Neon.PIXEL * NEON_SCALE - 0.05, cover + 0.05)


## The height of the word's foot on the wall at `mid` facing `out`; over a plain ground floor where no wall is noted.
func _sign_line(mid: Vector2, out: Vector2) -> float:
	var home := Vector2i((mid / 16.0).floor())
	var best := INF
	var height := terrain_height(mid.x, mid.y) + 3.5
	for cx in range(-2, 3):
		for cz in range(-2, 3):
			for w: Array in _sign_lines.get(home + Vector2i(cx, cz), []):
				var n: Vector2 = w[1]
				var away := mid - (w[0] as Vector2)
				if n.dot(out) < 0.95 or absf(away.dot(n)) > 1.5 or absf(away.dot(n.orthogonal())) > float(w[2]) * 0.5 + 0.5:
					continue
				if away.length() < best:
					best = away.length()
					height = w[3]
	return height


func _build_neon(keep: Array, marks) -> void:
	var streets := {}
	for r in data["roads"]:
		if String(r["k"]) in ["service", "footway", "path", "track"]:
			continue
		var half := float(r["w"]) * 0.5
		var pts := _pts(r["p"])
		for i in pts.size() - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var steps := maxi(1, ceili(a.distance_to(b) / 5.0))
			for k in steps + 1:
				var q := a.lerp(b, float(k) / steps)
				var key := Vector2i(floori(q.x / 24.0), floori(q.y / 24.0))
				# Packed arrays are values: append to the copy, then put it back.
				var cell: PackedVector3Array = streets.get(key, PackedVector3Array())
				cell.append(Vector3(q.x, q.y, half))
				streets[key] = cell
	var polys: Array[PackedVector2Array] = []
	for f in _lod2_footprints:
		polys.append(_pts(f))
	var list: Array = data["buildings"]
	for index in (keep if _has_lod2 else range(list.size())):
		var bld: Dictionary = list[int(index)]
		if float(bld["mh"]) < 0.5 and not bld.has("br"):
			polys.append(_pts(bld["p"]))

	var spots: Array[Transform3D] = []
	var colours: Array[Color] = []
	var custom: Array[Color] = []
	for poly in polys:
		if poly.size() < 3:
			continue
		var mid_p := Vector2.ZERO
		for q in poly:
			mid_p += q
		if marks.replaces(mid_p / poly.size()):
			continue  # no shop signs on the landmarks
		var pick := fposmod(sin(poly[0].x * 12.9898 + poly[0].y * 78.233) * 43758.5453, 1.0)
		if pick > 0.36:
			continue
		var best := -1.0
		var best_mid := Vector2.ZERO
		var best_out := Vector2.ZERO
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var length := a.distance_to(b)
			if length < 7.0 or length <= best:
				continue
			var mid := (a + b) * 0.5
			var e := (b - a) / length
			var out := Vector2(e.y, -e.x)
			if Geometry2D.is_point_in_polygon(mid + out * 0.3, poly):
				out = -out
			var front := mid + out * 4.5
			if _built_roof(front.x, front.y) != NO_ROOF or not _street_ahead(streets, mid, out):
				continue
			var ground := terrain_height(mid.x, mid.y)
			var inside := mid - out * 2.5
			if _built_roof(inside.x, inside.y) < ground + 6.0:
				continue
			best = length
			best_mid = mid
			best_out = out
		# A folded outline's vertex mean lies in its court, outside the landmark: ask the sign's own wall too.
		if best < 0.0 or marks.replaces(best_mid - best_out):
			continue
		var word := ""
		for attempt in 4:
			var w: String = Neon.WORDS[int(fposmod(pick * 97.0 + attempt * 3.0, 1.0) * Neon.WORDS.size()) % Neon.WORDS.size()]
			if Neon.length_of(w) * NEON_SCALE + 1.5 <= best:
				word = w
				break
		if word == "" or _on_chain_front(best_mid, best_out, Neon.length_of(word) * NEON_SCALE * 0.5):
			continue
		var row := Neon.WORDS.find(word)
		spots.append(Neon.place(word, Vector3(best_mid.x, _sign_line(best_mid, best_out), best_mid.y),
				Vector3(best_out.x, 0.0, best_out.y), NEON_SCALE))
		var tone := fposmod(pick * 53.7, 1.0)
		colours.append(Neon.colour_for(word, tone))
		var width := float(Neon.word_width(word) + 2 * Neon.PAD) / Neon.ATLAS_W
		var plate := 1.0 if fposmod(pick * 19.3, 1.0) < 0.45 else 0.0
		custom.append(Color(row, width, plate, fposmod(pick * 71.9, 1.0)))
	if spots.is_empty():
		return
	_make_shared()
	var holder := Node3D.new()
	holder.name = "Neon"
	holder.add_to_group("night_lights", true)  # loop 3c, as the lamp halos
	_out.add_child(holder)
	_tree_multimesh(_shared["neon_quad"], _shared["neon"], spots, colours, custom, holder)
	for c in holder.get_children():
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if holder.get_child_count() == 0:
		holder.free()  # loop 3c: this sector's signs all stand in its neighbours
	if not _in_sector:
		print("neon signs: ", spots.size())


## True when a neon word `half` m to each side of `mid` on a wall facing `out` would hang across a chain
## store's front (chain_stores.json): the store's own sign has that wall (2026-12-21, seven stores).
func _on_chain_front(mid: Vector2, out: Vector2, half: float) -> bool:
	var along := Vector2(out.y, -out.x) * half
	for r: Dictionary in _chain_stores:
		var pts := Geometry2D.get_closest_points_between_segments(mid - along, mid + along,
				Vector2(r["a"][0], r["a"][1]), Vector2(r["b"][0], r["b"][1]))
		if pts[0].distance_to(pts[1]) < 1.0:
			return true
	return false


## True when a street's carriageway lies 3–16 m in front of a wall.
func _street_ahead(streets: Dictionary, mid: Vector2, out: Vector2) -> bool:
	for d: float in [3.0, 7.0, 11.0, 16.0]:
		var q: Vector2 = mid + out * d
		var key := Vector2i(floori(q.x / 24.0), floori(q.y / 24.0))
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var near: PackedVector3Array = streets.get(key + Vector2i(dx, dz), PackedVector3Array())
				for p in near:
					if Vector2(p.x, p.y).distance_to(q) < p.z + 2.5:
						return true
	return false


const POSTER := ["#e8d36a", "#e07a5f", "#81b29a", "#f2cc8f", "#9db4d8", "#e8a6b8", "#f4f1de"]


func _cylinder(st, centre: Vector3, radius: float, height: float, sides: int, col: Color) -> void:
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var p0 := centre + Vector3(cos(a0) * radius, 0, sin(a0) * radius)
		var p1 := centre + Vector3(cos(a1) * radius, 0, sin(a1) * radius)
		var up := Vector3(0, height, 0)
		var n := Vector3(cos((a0 + a1) * 0.5), 0, sin((a0 + a1) * 0.5))
		_quad(st, p0, p1, p1 + up, p0 + up, n, col)
		_tri(st, centre + up, p1 + up, p0 + up, Vector3.UP, col)


## Benches, bins, bike racks, bus shelters and Warsaw's advertising columns. The easy-driving
## Benches OSM puts down loosely that stand in a straight row: [the row's middle, its direction,
## the point it faces, the radius that takes OSM's benches in]. Kino Muranów's square (F,
## 2026-11-07, a street photo): the four benches by the metro parapet stand in one line, square to
## the fountain; OSM had them on a crooked line, one turned round.
const BENCH_ROWS := [[Vector2(-1623.8, -1213.9), Vector2(-0.49, 0.872), Vector2(-1636.8, -1221.6), 4.5]]
const BENCH_GAP := 2.3


## `list` ([x, z, yaw] flat) with BENCH_ROWS' benches set in their rows.
static func _bench_rows(list: Array) -> Array:
	var out := list.duplicate()
	for row: Array in BENCH_ROWS:
		var mid: Vector2 = row[0]
		var dir: Vector2 = (row[1] as Vector2).normalized()
		var idx: Array[int] = []
		for i in range(0, out.size() - 2, 3):
			if Vector2(float(out[i]), float(out[i + 1])).distance_to(mid) < float(row[3]):
				idx.append(i)
		# In order along the row, evenly spaced about its middle, all facing the point's side.
		idx.sort_custom(func(a: int, b: int) -> bool:
			return Vector2(float(out[a]), float(out[a + 1])).dot(dir) < Vector2(float(out[b]), float(out[b + 1])).dot(dir))
		var f := Vector2(-dir.y, dir.x)
		if f.dot((row[2] as Vector2) - mid) < 0.0:
			f = -f
		for k in idx.size():
			var p := mid + dir * BENCH_GAP * (k - (idx.size() - 1) * 0.5)
			out[idx[k]] = p.x
			out[idx[k] + 1] = p.y
			out[idx[k] + 2] = atan2(-f.x, -f.y)
	return out


## Whether the fine street detail is shown now (storefronts follow it).
func is_fine_shown() -> bool:
	return _fine_shown


func set_city_experiments(experiments: PackedStringArray) -> void:
	_hide_trees = "notrees" in experiments
	_hide_props = "noprops" in experiments
	_no_small_casters = "nosmallcasters" in experiments
	_no_casters = "nocasters" in experiments


## The monolithic batches are already in the tree when Main applies --exp.
func apply_city_experiments(experiments: PackedStringArray) -> void:
	set_city_experiments(experiments)
	if _hide_trees or _hide_props or _no_small_casters or _no_casters:
		for node in get_children():
			if node is GeometryInstance3D:
				_apply_geometry_experiments(node)


func _batch_hidden(batch: MultiMeshInstance3D) -> bool:
	if not (_hide_trees or _hide_props) or batch == null:
		return false
	var leaf := leaf_material != null and batch.material_override == leaf_material
	return _hide_trees if leaf else _hide_props


func _apply_geometry_experiments(node: GeometryInstance3D) -> void:
	var batch := node as MultiMeshInstance3D
	if _batch_hidden(batch):
		node.hide()
	if _no_casters or (_no_small_casters and batch != null):
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Apply the current view and budget after all of the sector's batches have arrived.
func apply_sector_detail(root: Node3D) -> void:
	for node: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if node.is_in_group(FINE_GROUP):
			if node.is_in_group(STREET_GROUPS[0]):
				_track_benches(node as MultiMeshInstance3D)
			apply_fine(node)
		_apply_geometry_experiments(node)


func _track_benches(batch: MultiMeshInstance3D) -> void:
	if batch == null or _bench_bounds.has(batch) or not batch.multimesh.custom_aabb.has_volume():
		return
	# Both city paths store the box of instance origins with tree clearance.
	# Benches only turn about Y. Enclose every yaw using the mesh footprint
	# (under 0.9 m) without reading the renderer's instance buffer.
	var origins := batch.multimesh.custom_aabb.grow(-INSTANCE_PAD)
	var mesh := batch.multimesh.mesh.get_aabb()
	var reach := mesh.position.abs().max(mesh.end.abs())
	var radius := Vector2(reach.x, reach.z).length()
	var bounds := AABB(origins.position + Vector3(-radius, mesh.position.y, -radius),
			origins.size + Vector3(2.0 * radius, mesh.size.y, 2.0 * radius))
	_bench_bounds[batch] = batch.global_transform * bounds
	batch.tree_exiting.connect(_forget_benches.bind(batch), CONNECT_ONE_SHOT)
	if _bench_range > 0.0:
		_range_benches(batch)


func _forget_benches(batch: MultiMeshInstance3D) -> void:
	_bench_bounds.erase(batch)
	_bench_far.erase(batch)


func _range_benches(batch: MultiMeshInstance3D) -> void:
	var box := _bench_bounds[batch]
	var distance := _bench_at.distance_to(_bench_at.clamp(box.position, box.end))
	var far := distance > _bench_range * (0.9 if _bench_far.has(batch) else 1.0)
	if far:
		_bench_far[batch] = true
	else:
		_bench_far.erase(batch)
	_bench_safe = minf(_bench_safe, absf(distance - _bench_range * (0.9 if far else 1.0)))


## The camera in world space. Zero reach restores the view from above. Both streamed paths register
## at arrival. A monolithic city needs just one discovery on lens entry.
func lens_benches(at: Vector3, reach: float) -> void:
	if reach == _bench_range and (reach <= 0.0 or at.distance_squared_to(_bench_at) < _bench_safe * _bench_safe):
		return
	if _bench_range <= 0.0:
		for batch: MultiMeshInstance3D in get_tree().get_nodes_in_group(STREET_GROUPS[0]):
			_track_benches(batch)
	_bench_at = at
	_bench_range = reach
	_bench_safe = INF
	if reach <= 0.0:
		_bench_far.clear()
	for batch: MultiMeshInstance3D in _bench_bounds:
		if reach > 0.0:
			_range_benches(batch)
		apply_fine(batch)


## Apply once on a change of zoom or budget. Keep the old 10% hysteresis on the way back.
func update_fine(width: float, detail := -1) -> void:
	if detail < 0:
		detail = _street_detail
	var show := width < (FINE_VIEW if _fine_shown else FINE_VIEW * 0.9)
	if show == _fine_shown and detail == _street_detail:
		return
	_fine_shown = show
	_street_detail = detail
	for node: Node in get_tree().get_nodes_in_group(FINE_GROUP):
		apply_fine(node as Node3D)


## A newly streamed tile must start with the same visibility as its neighbours.
func apply_fine(node: Node3D) -> void:
	node.visible = _fine_shown and not _batch_hidden(node as MultiMeshInstance3D) and not _bench_far.has(node)
	if node.visible:
		for i in range(_street_detail, STREET_GROUPS.size()):
			if node.is_in_group(STREET_GROUPS[i]):
				node.visible = false
				break


## On a tier change an existing cut has already hidden these groups.
func has_loaded_street_props(before: int, after: int) -> bool:
	if _hide_props:
		return false
	for i in range(after, before):
		if get_tree().has_group(STREET_GROUPS[i]):
			return true
	return false


## Only queried on a missed window. A wide view or an empty group has no draws to remove.
func has_street_props(before: int, after: int) -> bool:
	if not _fine_shown:
		return false
	var camera := get_viewport().get_camera_3d()
	var planes: Array[Plane] = []
	if camera != null:
		planes = camera.get_frustum()
	for i in range(after, before):
		for batch: MultiMeshInstance3D in get_tree().get_nodes_in_group(STREET_GROUPS[i]):
			if not batch.is_visible_in_tree():
				continue
			var box: AABB = batch.global_transform * batch.multimesh.custom_aabb
			var inside := true
			for plane in planes:
				if plane.distance_to(box.get_center()) > plane.normal.abs().dot(box.size * 0.5):
					inside = false
					break
			if inside:
				return true
	return false


## loop (2026-10-30, the user's call): the small ones (benches, bins, bike racks, columns) are not
## obstacles, the car drives through them like the lamps and signal poles; shelters stay solid.
func _build_props() -> void:
	_make_shared()
	var metal: Material = _shared["prop_metal"]
	var none: Array[Color] = []
	var plots: Array = _marks.prop_free if _marks != null else []
	if _in_sector:
		plots = plots.filter(func(plot: Array) -> bool: return _near.intersects(plot[1]))
	var benches: Array = (data.get("benches", []) as Array) + street_seat_rows(_sector_rect if _in_sector else Rect2())
	# What can't move goes in first, then each kind keeps out of all before it (prop_room.gd).
	for kind: StringName in [&"shelter", &"column"]:
		var fixed := _open_prop_rows(data.get("%ss" % kind, []), plots)
		for i in range(0, fixed.size() - 2, 3):
			_prop_room.box(kind, Vector2(fixed[i], fixed[i + 1]), float(fixed[i + 2]))
	for wall: Dictionary in data.get("walls", []):
		_prop_room.line(_pts(wall["p"]), "wall")
	for wall: Dictionary in data.get("citywalls", []):
		_prop_room.line(_pts(wall["p"]), "citywall")
	_station_benches = _free_station(&"bench", _station_benches)
	_station_bins = _free_station(&"bin", _station_bins)
	_use_tree_room(data.get("trees3d", []))  # its outlines of the houses, for `_prop_ground`
	benches = _prop_room.settle(&"bench", _bench_rows(_open_prop_rows(benches, plots)), _prop_ground)
	var split := _split_chopin_benches(benches)
	_props(_shared["bench"], metal, split[0], 0.0, none, true, [], _station_benches, &"prop", 1)
	_props(_shared["bench_chopin"], metal, split[1], 0.0, none, true)
	# The furnished racks at the north end of Garbarska replace this mapped rack.
	var racks: Array = []
	var bikes: Array = _open_prop_rows(data.get("bikes", []), plots)
	for i in range(0, bikes.size() - 2, 3):
		if not Vector2(bikes[i], bikes[i + 1]).is_equal_approx(Vector2(-443.9, -1392.0)):
			racks.append_array([bikes[i], bikes[i + 1], bikes[i + 2]])
	racks = _prop_room.settle(&"rack", racks, _prop_ground)
	_props(_shared["rack"], metal, racks, 0.0, none, true, [], [], &"prop", 2)
	var bins := _prop_room.settle(&"bin", _open_prop_rows(data.get("bins", []), plots), _prop_ground)
	_props(_shared["bin"], metal, bins, 0.0, none, true, [], _station_bins, &"prop", 3)
	var tints: Array[Color] = []
	var list: Array = []
	var columns := _open_prop_rows(data.get("columns", []), plots)
	for i in range(0, columns.size() - 2, 3):
		var at := Vector2(columns[i], columns[i + 1])
		if at == Landmarks.GDANSKA_CLASSIC or at == Landmarks.GDANSKA_MODERN:
			continue  # gdanska.gd builds the two different poster drums here.
		list.append_array([columns[i], columns[i + 1], columns[i + 2]])
		tints.append(Color(POSTER[int(absf(float(columns[i]) * 7.0 + float(columns[i + 1]) * 3.0)) % POSTER.size()]))
	_props(_shared["column"], metal, list, 0.0, tints)
	var shelters := _open_prop_rows(data.get("shelters", []), plots)
	var glows: Array[Color] = []
	glows.resize(shelters.size() / 3)
	glows.fill(SHELTER_GLOW)
	_props(_shared["shelter"], _shared["fixture"], shelters, 4.0, none, false, glows, [], &"shelter")
	StreetAds.build(self, shelters)


## The tram stops' own benches and bins that don't stand in a lamp or a fence, filed so that the map's keep off them.
func _free_station(kind: StringName, spots: Array[Transform3D]) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for t in spots:
		var at := Vector2(t.origin.x, t.origin.z)
		var yaw := atan2(t.basis.z.x, t.basis.z.z)
		if not _prop_room.taken(PropRoom.corners(at, yaw, PropRoom.HALF[kind] - Vector2.ONE * 0.06)):
			_prop_room.box(kind, at, yaw)
			out.append(t)
	return out


## Whether a bench, rack or bin from `from` may stand at `to`: the same sector (its neighbour would not draw it), off
## the carriageway, on the same level (no step onto a platform or into a stairwell) and not at a house's wall.
func _prop_ground(from: Vector2, to: Vector2) -> bool:
	if Vector2i((from / SECTOR).floor()) != Vector2i((to / SECTOR).floor()) or _posts.on_road(to):
		return false
	if absf(_prop_height(from) - _prop_height(to)) > 0.2:
		return false
	return float(_tree_room.wall(to, 0.0, 2.5)[0]) > 0.45


func _prop_height(at: Vector2) -> float:
	var top := platform_top(at.x, at.y)
	var y := terrain_height(at.x, at.y)
	return y if is_nan(top) else maxf(y, top)


func _in_shelter(at: Vector2) -> bool:
	var rows: Array = data.get("shelters", [])
	for i in range(0, rows.size() - 2, 3):
		var mid := Vector2(rows[i], rows[i + 1])
		if mid.distance_squared_to(at) < 6.0 and Geometry2D.is_point_in_polygon(at, PropRoom.corners(mid, float(rows[i + 2]), PropRoom.HALF[&"shelter"])):
			return true
	return false


## Where the map's tree trunks and lamps stand, by cells of 8 m, for `_post_in_car`.
func _posts_by_cell() -> Dictionary:
	var out := {}
	for source: Array in [[data.get("trees3d", []), 6], [data.get("lamps", []), 2], [Array(_extra_lamps), 3], [data.get("bikes", []), 3]]:
		var rows: Array = source[0]
		for i in range(0, rows.size() - 1, int(source[1])):
			var p := Vector2(rows[i], rows[i + 1])
			if _in_sector and not _sector_rect.grow(6.0).has_point(p):
				continue
			var cell := Vector2i((p / 8.0).floor())
			if not out.has(cell):
				out[cell] = []
			(out[cell] as Array).append(p)
	# A bench is longer than a post: its middle and both ends (13 of the map's benches stood inside a car).
	var benches: Array = data.get("benches", [])
	for i in range(0, benches.size() - 2, 3):
		var mid := Vector2(benches[i], benches[i + 1])
		if _in_sector and not _sector_rect.grow(6.0).has_point(mid):
			continue
		for p: Vector2 in _bench_points(mid, float(benches[i + 2])):
			var cell := Vector2i((p / 8.0).floor())
			if not out.has(cell):
				out[cell] = []
			(out[cell] as Array).append(p)
	return out


## Where a bench at `at`, turned by `yaw`, must keep clear of a parked car: its middle and its two ends.
static func _bench_points(at: Vector2, yaw: float) -> Array[Vector2]:
	var along := Vector2(cos(yaw), -sin(yaw)) * 0.8
	return [at, at + along, at - along]


## Whether a trunk, a lamp, a bike rack or a bench stands inside the body of a car parked at `at`: about 160 of the map's own bays lie on
## one, and from behind the car the trunk grew out of a roof (2026-12-31). Such a bay stays empty.
static func _post_in_car(posts: Dictionary, at: Vector2, yaw: float) -> bool:
	var home := Vector2i((at / 8.0).floor())
	for cx in range(-1, 2):
		for cz in range(-1, 2):
			for p: Vector2 in posts.get(home + Vector2i(cx, cz), []):
				var local := (p - at).rotated(yaw)
				if absf(local.x) < 0.95 and absf(local.y) < 2.25:
					return true
	return false


## Whether a car at `at` would stand inside one placed already (the map has 61 such pairs); if not, it takes its place
## in `cells` as the next of `spots`.
static func _on_other_car(spots: Array, cells: Dictionary, at: Vector2, yaw: float) -> bool:
	var home := Vector2i((at / 6.0).floor())
	var mine: Array[Vector2] = [Vector2(sin(yaw), cos(yaw)), Vector2(cos(yaw), -sin(yaw))]
	for cx in range(-1, 2):
		for cz in range(-1, 2):
			for i: int in cells.get(home + Vector2i(cx, cz), []):
				var t: Transform3D = spots[i]
				var away := Vector2(t.origin.x, t.origin.z) - at
				var theirs: Array[Vector2] = [Vector2(t.basis.z.x, t.basis.z.z), Vector2(t.basis.x.x, t.basis.x.z)]
				var gap := -INF
				for axis: Vector2 in [mine[0], mine[1], theirs[0], theirs[1]]:
					gap = maxf(gap, absf(away.dot(axis)) - 2.15 * (absf(mine[0].dot(axis)) + absf(theirs[0].dot(axis)))
							- 0.88 * (absf(mine[1].dot(axis)) + absf(theirs[1].dot(axis))))
				if gap < -0.1:
					return true
	if not cells.has(home):
		cells[home] = []
	(cells[home] as Array).append(spots.size())
	return false


## The map's fences, walls and hedges as pieces [a, b], by cells of 8 m, for `_off_fence`.
func _fences_by_cell() -> Dictionary:
	var out := {}
	for l: Dictionary in data.get("lines", []):
		if str(l["k"]) == "platform":
			continue
		var line: Array = l["p"]
		for i in range(0, line.size() - 3, 2):
			var a := Vector2(line[i], line[i + 1])
			var b := Vector2(line[i + 2], line[i + 3])
			if _in_sector and not _sector_rect.grow(6.0).intersects(Rect2(a, Vector2.ZERO).expand(b).grow(0.1)):
				continue
			var steps := maxi(1, ceili(a.distance_to(b) / 6.0))
			for k in steps:
				var piece := PackedVector2Array([a.lerp(b, float(k) / steps), a.lerp(b, float(k + 1) / steps)])
				var cell := Vector2i(((piece[0] + piece[1]) / 16.0).floor())
				if not out.has(cell):
					out[cell] = []
				(out[cell] as Array).append(piece)
	return out


const FENCE_SLIDE := 0.8   # m a car parked through a fence may be moved; where that isn't enough its bay stays empty


## How far along itself a car parked at `at` moves to stand clear of a fence that cuts its nose or tail, NAN when it
## can't: 170 of the map's bays had a fence through them (Leszczyńska, 2027-01-01).
static func _off_fence(fences: Dictionary, at: Vector2, yaw: float) -> float:
	var home := Vector2i((at / 8.0).floor())
	var slide := 0.0
	for cx in range(-1, 2):
		for cz in range(-1, 2):
			for piece: PackedVector2Array in fences.get(home + Vector2i(cx, cz), []):
				var a := (piece[0] - at).rotated(yaw)
				var b := (piece[1] - at).rotated(yaw)
				if minf(a.x, b.x) > 0.9 or maxf(a.x, b.x) < -0.9:
					continue
				if absf(b.x - a.x) > 0.01:   # only the part beside or in the body
					var from := a
					var d := b - a
					a = from + d * clampf((-0.9 - from.x) / d.x, 0.0, 1.0)
					b = from + d * clampf((0.9 - from.x) / d.x, 0.0, 1.0)
				if minf(a.y, b.y) > 2.15 or maxf(a.y, b.y) < -2.15:
					continue
				var near := minf(absf(a.y), absf(b.y))
				if a.y * b.y <= 0.0 or 2.25 - near > FENCE_SLIDE:
					return NAN
				var move := (near - 2.25) * signf(a.y)
				if slide * move < 0.0:
					return NAN   # a fence at each end
				slide = move if absf(move) > absf(slide) else slide
	return slide


## The benches (or, with `file`, the parked cars) put on streets where the map has none (tools/bake_street_seats.py), [x, z, yaw] flat
## like the map's own; only those in `rect` when it has a size. Drawn with the map's, in the same MultiMesh.
static func street_seat_rows(rect := Rect2(), file := "street_benches") -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
	var rows: Array = parsed["rows"] if parsed is Dictionary else []
	if not rect.has_area():
		return rows
	var out: Array = []
	for i in range(0, rows.size() - 2, 3):
		if rect.has_point(Vector2(rows[i], rows[i + 1])):
			out.append_array(rows.slice(i, i + 3))
	return out


## A landmark missing from the map can own pavement that formerly held a bench or bike rack.
## Apply its exclusion before making instances, colors or colliders from the map's prop triples.
static func _open_prop_rows(rows: Array, plots: Array) -> Array:
	if plots.is_empty():
		return rows
	var out: Array = []
	for i in range(0, rows.size() - 2, 3):
		var at := Vector2(rows[i], rows[i + 1])
		var clear := true
		for plot: Array in plots:
			if (plot[1] as Rect2).has_point(at) and Geometry2D.is_point_in_polygon(at, plot[0]):
				clear = false
				break
		if clear:
			out.append_array([rows[i], rows[i + 1], rows[i + 2]])
	return out


## The chain stores' fronts (chain-shops plan v2, 2026-12-20; ADR-0038's "baked wall slots"): every
## placed row of game/data/chain_stores.json whose front lies in this sector (all of them for the
## whole city), built by front_kit.gd on the wall the table measured (tools/chain_stores.py + front_walls.gd:
## `proud` m off the outline, the sign at the host's glass top or on an arcade's outer face) into one
## mesh, no sun shadow: +1 draw item in a sector with a store. Both city paths run this; the prebuilt
## sectors save it. A kebab shop has a body of its own (`_kebab_solid`); the other chains' fronts are
## a hand's breadth proud of their host's wall and leave the car to that wall's collider.
func _build_chain_fronts() -> void:
	if _chain_stores.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 0
	for r: Dictionary in _chain_stores:
		var sec: Array = r["sector"]
		var mine := not _in_sector or (int(sec[0]) == _sector.x and int(sec[1]) == _sector.y)
		var body: bool = str(r["chain"]) == "kebab" and not bool((r["fit"] as Dictionary).get("arcade", false))
		var a := Vector2(r["a"][0], r["a"][1])
		# A body over the sector's edge is filed by both sectors: each keeps the faces whose centre is in it.
		if not mine and not (body and _sector_rect.grow(FrontKit.KEBAB_REACH).has_point(a)):
			continue
		var b := Vector2(r["b"][0], r["b"][1])
		var n2 := Vector2(r["n"][0], r["n"][1]).normalized()
		var base := (a + b) * 0.5 + n2 * float(r["proud"])
		var n := Vector3(n2.x, 0.0, n2.y)
		var x := Vector3.UP.cross(n).normalized()   # x along the wall, y up, z out to the street
		var foot := base + n2 * CHAIN_FOOT
		var y := ground_height(base.x, base.y)
		var y_street := ground_height(foot.x, foot.y)
		if absf(y - y_street) > 1.0:
			y = y_street   # a house set in a slope or under a viaduct: its wall line is on the upper ground
		var xf := Transform3D(Basis(x, Vector3.UP, n), Vector3(base.x, y, base.y) + n * 0.02)
		var fit: Dictionary = r["fit"]
		if body:
			_kebab_solid(xf, FrontKit.kebab_body(a.distance_to(b), fit))
		if not mine:
			continue
		FrontKit.add_chain_front(st, xf, str(r["chain"]), a.distance_to(b), fit)
		count += 1
	if count == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = "ChainFronts"
	mi.mesh = st.commit()
	mi.material_override = _shared["chain_front"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_out.add_child(mi)


## A kebab shop's body, `box` in its wall frame `xf`: four walls, so the car stops at the serving window's
## ledge also where the host's own collider stands further in than its drawn wall (a recessed ground floor,
## a shop unit built under an overhang). check_colliders.gd kind T found three the car drove into.
func _kebab_solid(xf: Transform3D, box: AABB) -> void:
	var lo := box.position
	var hi := box.end
	var c: Array[Vector3] = [xf * Vector3(lo.x, lo.y, lo.z), xf * Vector3(hi.x, lo.y, lo.z),
			xf * Vector3(hi.x, lo.y, hi.z), xf * Vector3(lo.x, lo.y, hi.z)]
	var up := Vector3(0, box.size.y, 0)
	for k in 4:
		var a := c[k]
		var b := c[(k + 1) % 4]
		_solid(&"building", [a, b, b + up, a, b + up, a + up], {"h": hi.y})


## The store table, on the main thread at setup (the catalogue too: chain_catalogue.gd reads
## chains.json on its first call, and a sector's build may run on the streamer's worker).
func _load_chain_stores() -> void:
	_chain_stores.clear()
	if not FileAccess.file_exists(CHAIN_STORES):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CHAIN_STORES))
	if not parsed is Dictionary:
		push_error("map: %s is broken (re-run tools/chain_stores.py resolve)" % CHAIN_STORES)
		return
	for r: Dictionary in parsed.get("stores", []):
		if str(r.get("state", "")) == "placed" and ChainCatalogue.has(str(r["chain"])):
			_chain_stores.append(r)


## The Royal Route's black granite benches (the Chopin benches, with the button that plays him):
## the benches within CHOPIN_REACH m of Krakowskie Przedmieście or Nowy Świat, split from the
## rest as [other triples, Chopin triples]. A 32 m grid of the two streets' segments keeps it
## to a few thousand lookups at load.
const CHOPIN_REACH := 14.0
const CHOPIN_STREETS := ["Krakowskie Przedmieście", "Nowy Świat"]


func _split_chopin_benches(list: Array) -> Array:
	var cells := {}
	for r: Dictionary in data.get("roads", []):
		if not CHOPIN_STREETS.has(str(r.get("name", ""))):
			continue
		var p: Array = r["p"]
		for i in range(0, p.size() - 3, 2):
			var seg := [float(p[i]), float(p[i + 1]), float(p[i + 2]), float(p[i + 3])]
			var x0 := floori((minf(seg[0], seg[2]) - CHOPIN_REACH) / 32.0)
			var x1 := floori((maxf(seg[0], seg[2]) + CHOPIN_REACH) / 32.0)
			var z0 := floori((minf(seg[1], seg[3]) - CHOPIN_REACH) / 32.0)
			var z1 := floori((maxf(seg[1], seg[3]) + CHOPIN_REACH) / 32.0)
			for cx in range(x0, x1 + 1):
				for cz in range(z0, z1 + 1):
					var key := Vector2i(cx, cz)
					if not cells.has(key):
						cells[key] = []
					(cells[key] as Array).append(seg)
	var rest := []
	var chopin := []
	for i in range(0, list.size() - 2, 3):
		var at := Vector2(float(list[i]), float(list[i + 1]))
		var near := false
		for seg: Array in cells.get(Vector2i(floori(at.x / 32.0), floori(at.y / 32.0)), []):
			var c := Geometry2D.get_closest_point_to_segment(at, Vector2(seg[0], seg[1]), Vector2(seg[2], seg[3]))
			if c.distance_to(at) <= CHOPIN_REACH:
				near = true
				break
		var dest: Array = chopin if near else rest
		dest.append_array([list[i], list[i + 1], list[i + 2]])
	return [rest, chopin]


## Instances of one prop at (x, z, yaw) triples; props bigger than `solid` metres
## across become obstacles (of solid class `cls`, step 1). `fine`: under a metre tall (loop 2b: no
## shadow, FINE_GROUP).
func _props(mesh: Mesh, material: Material, list: Array, solid: float, tints: Array[Color], fine := false,
		custom: Array[Color] = [], extra: Array[Transform3D] = [], cls := &"prop", detail := 0) -> void:
	var spots: Array[Transform3D] = []
	for i in range(0, list.size() - 2, 3):
		var x := float(list[i])
		var z := float(list[i + 1])
		# Tram stops (2026-11-07): a shelter, bench or bin on a platform stands on its top.
		var top := platform_top(x, z)
		if is_nan(top) and cls == &"shelter":
			var at := _shelter_on_platform(Vector2(x, z))
			x = at.x
			z = at.y
			top = platform_top(x, z, true)
		var ground := terrain_height(x, z)
		var y := ground if is_nan(top) else maxf(ground, top)
		spots.append(Transform3D(Basis(Vector3.UP, float(list[i + 2])), Vector3(x, y, z)))
	spots.append_array(extra)
	for mmi in _tree_multimesh(mesh, material, spots, tints, custom):
		if fine:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.add_to_group(FINE_GROUP, true)
			if detail > 0:
				mmi.add_to_group(STREET_GROUPS[detail - 1], true)
		else:
			mmi.add_to_group(SMALL_CASTERS, true)
	if solid < 1.3:
		return
	for t in spots:
		var r := solid * 0.5
		var c := [t * Vector3(-r, 0, -0.5), t * Vector3(r, 0, -0.5), t * Vector3(r, 0, 0.5), t * Vector3(-r, 0, 0.5)]
		for k in 4:
			var a: Vector3 = c[k]
			var b: Vector3 = c[(k + 1) % 4]
			var up := Vector3(0, 2.0, 0)
			_solid(cls, [a, b, b + up, a, b + up, a + up])


## PT-7 (2026-11-02): the car pinned in the dents of a building block's ground outline. Where
## two outlines stand under SLIT * 2 apart (the 0.5 m slit between two LoD2 buildings at Chmielna
## and Bracka) or a block's front has a notch at most POCKET_MOUTH wide and POCKET_DEPTH deep
## (the 3 m notch at its north-west corner, by Zgoda), a car sliding along the wall caught its
## front corner in it, sat pinned and was towed. Each such gap gets a low collider wall across its
## mouth (from under the ground to POCKET_WALL above it; nothing drawn), so the car slides past.
## Not on a road's carriageway, in a `lod2_open` box or near a garage door.
const SLIT := 0.45
const POCKET_MOUTH := 4.5
const POCKET_DEPTH := 3.0
const POCKET_WALL := 2.4
## How far a pocket's walls run beyond its mouth, at least: shorter is a corner, not a notch.
const POCKET_DETOUR := 0.6
## PT-17 (2026-11-03): a long shallow bay in a block's front (Jasna by Plac Dąbrowskiego: 24 m
## long, 2.3 m deep between two rounded piers 2 m proud) took a car whose stick pointed into the
## block: it slid along the bay at 15 m/s into one pier, was turned out along the wall, slid into
## the other pier, back and forth (70 s in the playtest) until the tow. A bay up to BAY_MOUTH
## wide and only BAY_DEPTH deep (less than a car's length: nobody parks in it) gets a wall across
## its mouth too. Deeper recesses stay open (the 9 m x 3 m one on Bracka: a car fits).
const BAY_MOUTH := 30.0
const BAY_DEPTH := 2.5
## A step out of a block's front, STEP_MIN to STEP_MAX proud of the wall before it (the corner of
## the next building, 0.3 m out at Chmielna and Bracka), caught the front corner of a car sliding
## along that wall nose on: a collider wall fairs it in, STEP_TAPER times its height long (~9°).
const STEP_MIN := 0.08
const STEP_MAX := 0.6
const STEP_TAPER := 6.0
## The walls added so far, all builds (check_stuck_spots prints it): ~22,600 for the whole city
## (~15,100 before the PT-17 bays),
## ~300 ms of a sector's build in the cloud (none on the prebuilt path: baked in).
var pocket_walls := 0
## Step 4 (the pocket audit, game/tools/check_colliders.gd): each pair of `walls` in
## _bridge_pockets is a "slit", "notch", "bay" or "fairing" (its rule above), in the same order.
var _pocket_kinds := PackedStringArray()


func _bridge_pockets(keep: Array, marks) -> void:
	var area := _sector_rect.grow(16.0) if _in_sector else Rect2(-1.0e6, -1.0e6, 2.0e6, 2.0e6)
	var polys: Array[PackedVector2Array] = []
	for f in _lod2_footprints:
		var poly := _pts(f)
		if poly.size() < 3:
			continue
		var box := _poly_box(poly)
		if box.intersects(area) and not marks.replaces(box.get_center()):
			polys.append(poly)
	# Landmark models that ask for it (their mapped outline as the car's walls): bridged like a house.
	for poly: PackedVector2Array in marks.pocket_rings:
		if _poly_box(poly).intersects(area):
			polys.append(poly)
	var list: Array = data["buildings"]
	for index in (keep if _has_lod2 else range(list.size())):
		var bld: Dictionary = list[int(index)]
		if (bld["p"] as Array).size() < 6 or bld.has("br") or bld.has("cutd") or float(bld["mh"]) >= 0.5:
			continue
		if float(bld["h"]) <= float(bld["mh"]) or not marks.keeps_building(bld):
			continue
		# Step 4 (R2, check_colliders.gd): the outlines _build_buildings leaves out (a piece of a
		# bigger building, or nothing there) have no walls to bridge: their pockets stood on open
		# ground (a 5.6 m invisible wall at Miodowa).
		if str(bld.get("u", "")) in ["part", "none"]:
			continue
		var poly := _pts(bld["p"])
		if _poly_box(poly).intersects(area):
			polys.append(poly)
	# Grown by SLIT, outlines that overlap are one block: clusters by their grown boxes.
	var grown: Array[PackedVector2Array] = []
	var boxes: Array[Rect2] = []
	var grid := {}
	for poly in polys:
		var g := Geometry2D.offset_polygon(poly, SLIT, Geometry2D.JOIN_MITER)
		if g.is_empty():
			continue
		grown.append(g[0])
		boxes.append(_poly_box(g[0]))
		_grid_add(grid, boxes[-1], grown.size() - 1)
	var parent := PackedInt32Array()
	for i in grown.size():
		parent.append(i)
	for cell in grid:
		var ids: Array = grid[cell]
		for a in ids.size():
			for b in range(a + 1, ids.size()):
				var i: int = ids[a]
				var j: int = ids[b]
				if boxes[i].intersects(boxes[j]):
					var ri := _root(parent, i)
					var rj := _root(parent, j)
					if ri != rj:
						parent[ri] = rj
	var clusters := {}
	for i in grown.size():
		var r := _root(parent, i)
		if not clusters.has(r):
			clusters[r] = []
		clusters[r].append(i)
	var walls: Array[Vector2] = []
	_pocket_kinds.clear()
	for r in clusters:
		var ids: Array = clusters[r]
		var outs: Array[PackedVector2Array] = []
		for i: int in ids:
			var p: PackedVector2Array = grown[i]
			var merged := true
			while merged:
				merged = false
				for k in outs.size():
					if not _poly_box(outs[k]).intersects(_poly_box(p)) or Geometry2D.intersect_polygons(outs[k], p).is_empty():
						continue
					for m in Geometry2D.merge_polygons(outs[k], p):
						if not Geometry2D.is_polygon_clockwise(m):
							p = m
					outs.remove_at(k)
					merged = true
					break
			outs.append(p)
		var originals: Array[PackedVector2Array] = []
		for i: int in ids:
			originals.append(polys[i])
		for o in outs:
			for ring in Geometry2D.offset_polygon(o, -SLIT, Geometry2D.JOIN_MITER):
				if Geometry2D.is_polygon_clockwise(ring):
					continue
				_ring_bridges(ring, originals, walls)
				_ring_fairings(ring, walls)
				ring.reverse()
				_ring_fairings(ring, walls, -1.0)
	var open: Array = data.get("lod2_open", [])
	var doors: Array = data.get("garage_doors", [])
	var roads: Array = data.get("roads", [])
	for w in range(0, walls.size(), 2):
		var a := walls[w]
		var b := walls[w + 1]
		var mid := (a + b) * 0.5
		if not _draws(mid, a.distance_to(b)):
			continue
		if _open_wall(a, open) or _open_wall(b, open) or _open_wall(mid, open):
			continue
		var near_door := false
		for d: Dictionary in doors:
			var c: Array = d["c"]
			near_door = near_door or mid.distance_to(Vector2(c[0], c[1])) < 8.0
		if near_door or _on_road(a, b, roads):
			continue
		var ga := terrain_height(a.x, a.y)
		var gb := terrain_height(b.x, b.y)
		var p0 := Vector3(a.x, ga - 0.5, a.y)
		var p1 := Vector3(b.x, gb - 0.5, b.y)
		var q0 := Vector3(a.x, ga + POCKET_WALL, a.y)
		var q1 := Vector3(b.x, gb + POCKET_WALL, b.y)
		_solid(&"pocket", [p0, p1, q1, p0, q1, q0], {"none": "pocket", "kind": _pocket_kinds[w / 2]})
		pocket_walls += 1


static func _root(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


## A block's closed outline (counter-clockwise): its edges over open ground (a slit it closed) and
## the mouths of its notches, as pairs of points appended to `walls`.
func _ring_bridges(ring: PackedVector2Array, originals: Array[PackedVector2Array], walls: Array[Vector2]) -> void:
	var n := ring.size()
	if n < 3:
		return
	var covered := PackedByteArray()
	covered.resize(n)
	# The notches: from vertex i the furthest j (up to 12 on) whose mouth is short, outside the
	# block, with every vertex between on the block's side within POCKET_DEPTH of it.
	var i := 0
	while i < n:
		var best := -1
		for step in range(12, 1, -1):
			if step < n - 1 and _ring_span(ring, i, step, 0.3, POCKET_MOUTH, POCKET_DEPTH):
				best = (i + step) % n
				break
		if best >= 0:
			walls.append_array([ring[i], ring[best]])
			_pocket_kinds.append("notch")
			var k := i
			while k != best:
				covered[k] = 1
				k = (k + 1) % n
			i = i + ((best - i + n) % n)
		else:
			i += 1
	# PT-17: then the long shallow bays (wider than a notch, at most BAY_DEPTH deep), on their own
	# pass so a notch inside one keeps its own wall.
	i = 0
	while i < n:
		var best := -1
		for step in range(12, 1, -1):
			if step < n - 1 and _ring_span(ring, i, step, POCKET_MOUTH, BAY_MOUTH, BAY_DEPTH):
				best = (i + step) % n
				break
		if best >= 0:
			walls.append_array([ring[i], ring[best]])
			_pocket_kinds.append("bay")
			i = i + ((best - i + n) % n)
		else:
			i += 1
	# The slits it closed: an edge with open ground just inside it (in no original outline).
	for e in n:
		if covered[e]:
			continue
		var a := ring[e]
		var b := ring[(e + 1) % n]
		var length := a.distance_to(b)
		if length < 0.05:
			continue
		var inward := -(b - a).orthogonal() / length  # left of a→b (the block's side)
		# Open ground just inside it anywhere along it (the closed slit's mouth may share the
		# edge with a corner of the wall beside it).
		var open_ground := false
		for t: float in [0.1, 0.3, 0.5, 0.7, 0.9]:
			var probe := a.lerp(b, t) + inward * 0.12
			var solid := false
			for o in originals:
				if Geometry2D.is_point_in_polygon(probe, o):
					solid = true
					break
			if not solid:
				open_ground = true
				break
		if open_ground:
			walls.append_array([a, b])
			_pocket_kinds.append("slit")


## Whether ring[i] to ring[i + step] is the mouth of a dent: the mouth from `lo` to `hi` m long,
## outside the block, every vertex between on the block's side within `depth` of it, and the way
## round longer than the mouth by POCKET_DETOUR.
func _ring_span(ring: PackedVector2Array, i: int, step: int, lo: float, hi: float, depth: float) -> bool:
	var n := ring.size()
	var a := ring[i]
	var b := ring[(i + step) % n]
	var mouth := a.distance_to(b)
	if mouth > hi or mouth < lo:
		return false
	var path := 0.0
	var dir := (b - a) / mouth
	for k in step:
		var p := ring[(i + k) % n]
		var q := ring[(i + k + 1) % n]
		path += p.distance_to(q)
		if k > 0:
			# Counter-clockwise ring: the block lies to the left of a→b; a notch goes in there.
			var side := dir.cross(p - a)
			if side < -0.05 or side > depth:
				return false
	if path < mouth + POCKET_DETOUR:
		return false
	for t: float in [0.25, 0.5, 0.75]:
		if Geometry2D.is_point_in_polygon(a.lerp(b, t), ring):
			return false
	return true


## The steps out of a block's front met by a car sliding along it (the ring's way; `turn` -1 for
## the reversed ring, whose block lies to the right): a wall from the wall before the step,
## STEP_TAPER times the step back, to the step's outermost corner.
func _ring_fairings(ring: PackedVector2Array, walls: Array[Vector2], turn := 1.0) -> void:
	var n := ring.size()
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var length := a.distance_to(b)
		if length < 1.0:
			continue
		var d := (b - a) / length
		var best := -1
		var proud := 0.0
		var path := 0.0
		var prev := b
		for k in range(1, 6):
			var q := ring[(i + 1 + k) % n]
			path += prev.distance_to(q)
			prev = q
			if path > 1.6:
				break
			var out := -turn * d.cross(q - a)  # out of the block
			if out > STEP_MAX:
				best = -1
				break
			var ahead := (q - b).dot(d)
			if out >= STEP_MIN and out > proud and ahead > -0.2 and ahead < 1.5:
				proud = out
				best = (i + 1 + k) % n
		if best < 0:
			continue
		var back := minf(proud * STEP_TAPER, length)
		if back < proud * 3.0:
			continue
		walls.append_array([b - d * back, ring[best]])
		_pocket_kinds.append("fairing")


## Whether a→b crosses a road or comes within its carriageway (`roads`' polylines and widths,
## with a 0.3 m margin): a service way into a yard or a gate is often flush with the walls.
func _on_road(a: Vector2, b: Vector2, roads: Array) -> bool:
	for r: Dictionary in roads:
		var pts: Array = r["p"]
		var half := float(r.get("w", 6.0)) * 0.5 + 0.3
		var box := Rect2(a, Vector2.ZERO).expand(b).grow(half)
		for k in range(0, pts.size() - 3, 2):
			var p := Vector2(pts[k], pts[k + 1])
			var q := Vector2(pts[k + 2], pts[k + 3])
			if not box.intersects(Rect2(p, Vector2.ZERO).expand(q)):
				continue
			if Geometry2D.segment_intersects_segment(a, b, p, q) != null:
				return true
			var gap := minf(minf(Geometry2D.get_closest_point_to_segment(a, p, q).distance_to(a),
					Geometry2D.get_closest_point_to_segment(b, p, q).distance_to(b)),
					minf(Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p),
					Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q)))
			if gap < half:
				return true
	return false


## Step 4: the hints `_solid` sites share (one Dictionary each, nothing made per call).
const R2_SAME := {"same": true}
const R2_TAPER := {"none": "taper"}
const R2_DECK_GAP := {"none": "deck_gap"}


## The city objects plan, step 1: files a collider's faces (three vertices each) under their solid
## class (a class of solidity.gd: `building`, `fence`, `pier`, ...), so a contact can be named and
## a class later given another answer. Every collider face of the city goes through here.
## Step 4 (rule R2): `drawn`, the site's hint about what it draws there, kept only for
## game/tools/check_colliders.gd (`note_solids`); it never changes the faces. Keys, all optional:
##   h     the drawing's height over the collider's foot (m): a hard class under R2_LOW fails;
##   same  true: the collider stands on the drawing's own outline (its walls, its slab's sides,
##         the very triangles), so its plan is the drawing's;
##   none  invisible on purpose, and why: "pocket" (_bridge_pockets; `kind` slit, notch, bay or
##         fairing), "taper" (a collider-only lead-in behind a drawn wall), "join" (the V across
##         a gap between two drawn rails' ends), "deck_gap" (a deck piece's joined side, drawn as a 0.22 m kerb, over the
##         drop to the next piece).
## A site with no hint is held against the drawn meshes alone (the check's plan test).
func _solid(cls: StringName, faces: PackedVector3Array, drawn := {}) -> void:
	var into := _xmas_solids if _xmas_on else _solids
	if not into.has(cls):
		into[cls] = PackedVector3Array()
	into[cls].append_array(faces)
	if note_solids:
		_note_solid(cls, faces, drawn)


## Step 4's note of a collider site (`note_solids`), without filing its faces: `_solid`'s, and step
## 7's soft lines (city_barriers.gd `_soft_seg`, `none: soft`), which are drawn and break instead.
func _note_solid(cls: StringName, faces: PackedVector3Array, drawn: Dictionary) -> void:
	# The ground under each vertex as the build read it (the check holds the drawing against
	# the same heights).
	var ground := PackedFloat32Array()
	for v in faces:
		ground.append(terrain_height(v.x, v.z))
	solid_notes.append([cls, faces, drawn, ground])


## The colliders: one StaticBody3D per solid class, `Solid_<class>` with meta "solid" = the class
## (step 1), in solidity.gd's order; all on layer 1, backface collision on, as the one body was.
## The Christmas set's faces go into bodies of their own, `SolidXmas_<class>` (XMAS_SET).
func _build_collision() -> void:
	_file_solids(_solids)
	_file_solids(_xmas_solids, true)
	if not _in_sector:
		var edge := _solid_body(&"edge")
		_add_edge_walls(edge)
		add_child(edge)


func _file_solids(solids: Dictionary, xmas := false) -> void:
	var order := Solidity.classes()
	var extra: Array = []
	for cls: StringName in solids:
		if not cls in order:
			extra.append(cls)
	if not extra.is_empty():
		extra.sort()
		push_error("map: collider faces under classes solidity.gd doesn't know: %s" % [extra])
		order.append_array(extra)
	for cls: StringName in order:
		if not solids.has(cls):
			continue
		var all: PackedVector3Array = solids[cls]
		var faces := all
		if _in_sector:
			# Loop 3c: the faces whose centre lies in the sector (each face in exactly one).
			faces = PackedVector3Array()
			for i in range(0, all.size() - 2, 3):
				var c := (all[i] + all[i + 1] + all[i + 2]) / 3.0
				if _sector_rect.has_point(Vector2(c.x, c.z)):
					faces.append_array([all[i], all[i + 1], all[i + 2]])
		if faces.is_empty():
			continue
		var body := _solid_body(cls)
		if xmas:
			body.name = XMAS_BODY + String(cls)
			body.add_to_group(XMAS_SET, true)
		if _in_sector:
			# Loop 3d-2b: a sector's faces in shapes of at most COLLIDER_CHUNK faces, sorted by 64 m
			# cell (each shape a compact patch). The physics server builds a shape made on the
			# streamer's worker on the main thread, at once: a sector's 7,000-19,000 faces as one shape
			# stalled the frame its load ended 5-20 ms on the Mac; the prebuilt sector's worker loads
			# these one a frame (tools/bake_city.gd saves each as a piece). The faces are the same.
			# Step 1: each class's faces cut on their own, so every patch holds one class.
			for part in _collider_chunks(faces):
				var cs := CollisionShape3D.new()
				var piece := ConcavePolygonShape3D.new()
				piece.backface_collision = true
				piece.set_faces(part)
				cs.shape = piece
				body.add_child(cs)
			_out.add_child(body)
			continue
		var shape := CollisionShape3D.new()
		var concave := ConcavePolygonShape3D.new()
		concave.backface_collision = true
		concave.set_faces(faces)
		shape.shape = concave
		body.add_child(shape)
		add_child(body)


## TD-26 (docs/architecture/tech-debt.md): the soft lines' colliders as the fences are by default
## (Settings → Łamliwe płoty off): one `SoftHard_<class>` body per class (CityBarriers.SOFT_BODY, the
## class in its "solid" meta, layer 1) under `parent`, with CityBarriers.soft_hard_faces of the soft
## list, cut to the sector as `_build_collision` cuts (in COLLIDER_CHUNK patches in a sector, so the
## prebuilt sector's worker loads them one a frame like the rest). soft_things.gd turns them off
## (collision layer 0) while the fences break, and on again: no faces are made at a sector's load.
func _soft_bodies(parent: Node3D, soft: Dictionary) -> void:
	var by := CityBarriers.soft_hard_faces(soft, _sector_rect if _in_sector else Rect2())
	for cls: StringName in Solidity.classes():
		if not by.has(cls):
			continue
		var body := StaticBody3D.new()
		body.name = CityBarriers.SOFT_BODY + String(cls)
		body.set_meta(&"solid", cls)
		var parts: Array[PackedVector3Array] = []
		if _in_sector:
			parts = _collider_chunks(by[cls])
		else:
			parts.append(by[cls])  # the whole city (--monolithic): one shape, as `_build_collision` files it
		for part in parts:
			var cs := CollisionShape3D.new()
			var piece := ConcavePolygonShape3D.new()
			piece.backface_collision = true
			piece.set_faces(part)
			cs.shape = piece
			body.add_child(cs)
		parent.add_child(body)


## A class's collider body (step 1): named after it, the class in its "solid" meta, layer 1.
static func _solid_body(cls: StringName) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Solid_" + String(cls)
	body.set_meta(&"solid", cls)
	return body


## Loop 3d-2b: a sector's collider faces, at most this many to a shape (_build_collision).
const COLLIDER_CHUNK := 1000


## Loop 3d-2b: the faces (three vertices each) in runs of at most COLLIDER_CHUNK, sorted by the
## 64 m cell of each face's centre (row by row), so each run is a compact patch.
func _collider_chunks(faces: PackedVector3Array) -> Array[PackedVector3Array]:
	var order := []
	for i in range(0, faces.size() - 2, 3):
		var c := (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0
		order.append([floori(c.z / 64.0) * 4096 + floori(c.x / 64.0), i])
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array[PackedVector3Array] = []
	var part := PackedVector3Array()
	for o: Array in order:
		var i: int = o[1]
		part.append_array([faces[i], faces[i + 1], faces[i + 2]])
		if part.size() >= COLLIDER_CHUNK * 3:
			out.append(part)
			part = PackedVector3Array()
	if not part.is_empty():
		out.append(part)
	return out


## Loop 3c: the walls at the map's edge on their own body (the streamed city's index).
func _build_edge_walls() -> void:
	var body := StaticBody3D.new()
	body.name = "Edges"
	body.set_meta(&"solid", &"edge")
	_add_edge_walls(body)
	add_child(body)


## Invisible walls at the edge of the baked area (map north: along the map's outline, 5 m in;
## four walls for a box, six with the north extension).
func _add_edge_walls(body: StaticBody3D) -> void:
	var ring := map_outline(-5.0)
	for k in ring.size():
		var a := ring[k - 1]
		var c := ring[k]
		var mid := (a + c) * 0.5
		var along_x := absf(c.x - a.x) > absf(c.y - a.y)
		var edge := [Vector3(mid.x, 50, mid.y),
				Vector3(absf(c.x - a.x), 200, 1) if along_x else Vector3(1, 200, absf(c.y - a.y))]
		var wall := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = edge[1]
		wall.shape = box
		wall.position = edge[0]
		body.add_child(wall)


## The materials of the city that the occlusion ghost cuts besides the building's, flat, post, neon and
## wall marks (main.gd _update_ghost): the chain stores' fronts (OP21-F1). Empty on an old prebuilt index.
func ghost_extras() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	if chain_front_material != null:
		out.append(chain_front_material)
	if street_ads_material != null:
		out.append(street_ads_material)
	return out
