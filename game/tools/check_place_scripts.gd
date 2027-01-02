extends SceneTree
## The place scripts and their owner (pipeline review item 7, 2026-11-13): builds `Places.TABLE`
## through places.gd itself on the mesh check's flat stub map (tools/mesh_probe.gd, from the
## committed map/centrum.json only, so it runs in CI) and fails when
##   - a row has no `tris` budget, a place builds more triangles than its budget, or builds nothing;
##   - a place adds more draw items of its own (`Place.part` meshes) than its row's `own`, or makes
##     a MeshInstance3D without `pour` or `part`;
##   - the poured dressing ends as more than one mesh per (sector, shadow setting), or the merge
##     loses or adds a triangle;
##   - a script in game/scripts extends place.gd and has no row, or a row's script does not;
##   - main.gd names a table script (a hand hook came back);
##   - a player's place is loaded by its path at build time, or a script that SHARED_BY places or more
##     preload is not preloaded by main.gd: the engine then parses the shared files again for every
##     place (30 times models.gd, props.gd and place.gd at each launch until 2026-12-22);
##   - `--solo=KEY` builds a place that does not name the site;
##   - a place, its owner or the launch's other prop builders read a mesh back from the graphics chip
##     (`append_from`, `surface_get_arrays`): each call stops the renderer, and they were most of what the
##     places cost at launch (2026-12-21); `Models.append_arrays` and `pour(SurfaceTool)` do not;
##   - a place's solid is LOW: its top is over the car box's underside (CAR_UNDER) but under LOW_SOLID, so
##     the shortest way out of a touch is up and the car ends on top of it and stuck (the beds of Plac
##     Powstańców, 2026-12-23); counted against the same KNOWN ratchet;
##   - a mesh defect of the mesh check's kinds (ZFIGHT, DEGENERATE, BADNORMAL, FLOAT) is found
##     beyond the KNOWN ratchet below (per place and kind; below it the check says so: lower it).
##   - the MDM square's parked cars stand on a baked lot's bays or on a baked car, or the pub's walls
##     let a ray in from outside (a place's cars have ONE layout owner: the lot bake, review 2026-12-19);
##   - a place builds other triangles or parts on the phone's map (Fakes.PhoneMap: only the prebuilt
##     city's index, as the iPhone has it) than on the whole map: it reads something the phone's city
##     does not keep, as the Spire's lights and Tamka's bollards did until 2026-11-15 (PHONE_SHORT
##     names a known gap with its reason);
##   - a vehicle that a place stands at a kerb (its script's `static func standing()`: [name, x,z, heading])
##     points against the lane beside it, on a street with no lane its way (the long car at Hotel Warszawa,
##     nose against a one-way street, 2026-12-24), or stands in the lane;
## Prints a line per place, then `check_place_scripts: OK (...)` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_place_scripts.gd

const Places := preload("res://scripts/places.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const Fakes := preload("res://tools/fakes.gd")
const TrasaWz := preload("res://scripts/trasa_wz.gd")
const Weather := preload("res://scripts/weather.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Models := preload("res://scripts/models.gd")
const Towarowa := preload("res://scripts/towarowa22_life.gd")
const Wilenski := preload("res://scripts/wilenski_square.gd")
const Blekitny := preload("res://scripts/blekitny_plaza.gd")
const PLACE_BASE := "extends \"res://scripts/place.gd\""
## A script this many places preload has to be held by main.gd (`_shared_scripts_held`).
const SHARED_BY := 16
## The defect pass cuts a mesh of more than TILE_AT triangles into TILE m tiles (see _tiles).
const TILE := 48.0
const TILE_AT := 4000
## The underside of the player's collision box over the ground, m (car.gd: 1.2 m high, middle at 0.8).
const CAR_UNDER := 0.2
## A solid the car meets has to be at least this high, m, whatever is drawn.
const LOW_SOLID := 0.9
## Known defects per place and kind (counts on the flat stub map, mesh by mesh): the defects that
## exist today are a ratchet. The check fails when a count goes ABOVE it and says so when it went
## below. Measured 2026-11-13.
const KNOWN := {
	"first_scene": {"zfight": 885, "float": 49},  # float 49 since 2027-01-02: five flower tubs stand on the slab of Junior's bus stop, which the flat stub omits; float 24 since 2026-12-31: street plates lie across the 48 m tile edge of this check, which parts them from their poles; 2026-11-19: Widok 26's terrace (3 cafe sets, 3 planters) adds 114, the same coplanar faces as the other cafe sets
	"skwer_zlota": {"zfight": 168, "low": 18},  # low, here and below: 2026-12-23, older than the rule, not yet driven at
	"aleje_mid_life": {"zfight": 168},  # 2026-12-25: its twelve cafe sets, 14 each, the same coplanar faces as first_scene's
	"krakowskie_life": {"zfight": 98},  # Seven shared cafe sets, 14 coplanar pairs each.
	"zbawiciela_square": {"zfight": 48},  # 2026-12-24: its three cafe sets, the same
	"wilenski_square": {"zfight": 40},  # 2026-12-23: its four cafe sets, the same coplanar faces as first_scene's
	"ujazdowski_park": {"zfight": 63},  # 2026-12-24: its cafe sets, the same coplanar faces as first_scene's, and white pitch lines where two meet
	# 2026-12-26: seated guests whose limbs meet their seat, cafe sets as first_scene's; anglers stand on the river landmark's decks.
	"bulwary_life": {"zfight": 451, "float": 19},
	"centralny_ramp": {"zfight": 68, "float": 133},
	# The flat stub omits the raised slabs, and the night faces are tested without their fixtures.
	# The shared stop bench has four near-coplanar pairs at the backrest and seat joints.
	"centralna_north": {"zfight": 24, "float": 244},
	"patelnia": {"zfight": 317, "float": 634},
	"plac_pieciu_rogow": {"zfight": 470, "degenerate": 24, "float": 5, "low": 23},
	"tarasy_screen": {"float": 1},
	"arkadia_screen": {"float": 1},  # the screen hangs on the tower's box (landmarks/skyline.gd), off the ground by design
	"dtc_screen": {"float": 1},  # the screen hangs on Wars's curtain wall over the shop floor (landmarks/centre.gd), off the ground by design
	"spire_motion": {"float": 271},  # 2026-11-15: the night lines and LED band lie on the tower's glass (landmarks.gd), not on this mesh
	"street_details": {"zfight": 8691, "float": 276},  # 2027-01-02: the street kit (street_kit.gd): symbols and letters lie 3 to 9 mm on their own plate, strokes of one colour cross in one plane, and its air conditioners hang on walls that this stub map does not have; 2026-12-27: 12 more cafe sets and 37 planters by the Palace and on Zlota (marszalkowska_ground.py), the same coplanar faces
	"ratusz_hub": {"zfight": 271, "degenerate": 8, "float": 382},
	"park_details": {"zfight": 2357, "float": 3602},
	# 2026-12-23: the undersides of the sitting people (inside the chess stools and the lawn), the cafe sets'
	# and bike stands' feet; the cradle hangs under the hotel's cornice, a landmark's, by design.
	"saska_kepa": {"zfight": 380, "float": 3},  # 2026-12-26: its 27 cafe sets, 14 each, the same coplanar faces as first_scene's; three canopies lie across the defect pass's tile cut, which parts them from their poles
	"plac_powstancow": {"zfight": 77, "float": 35},  # 35 since 2026-12-24: the long car, turned round, has one more part across the defect pass's tile cut, which parts it from its wheels
	"tamka": {"zfight": 254, "float": 54},  # float 54 since 2026-12-31: the wider street plates that lie across the 48 m tile edge of this check, which parts them from their poles
	# 2026-12-23: the undersides of shared props (people's shoes, scooters, benches) that rest on the ground, never seen.
	"radoslawa_square": {"zfight": 137},
	# 2026-12-23: the shared café sets' own joints, and guests who lean over their table's edge on the flat stub
	"mdm_life": {"zfight": 364, "float": 4},
	# 2026-12-23: the shared stop benches' and café sets' own joints; the wedding stands on the church's
	# raised level, which the flat stub omits, and the thrown petals are in the air.
	"krzyzy_square": {"zfight": 138, "float": 91},
	"towarowa22_life": {"zfight": 1983, "float": 2360},  # 2026-12-24, the new quarter has more cafes, benches and people (1206 and 1510 before): props.gd's shared pieces, boxes that meet and stand on their feet, on the flat stub
	"bulwar_food": {"zfight": 9},  # 2026-12-19 remodel: 9 coplanar triangle pairs left where the truck's hidden chassis, floor and wheel-arch boxes meet (under the body, not visible); 12 before
	"norblin_lane": {"zfight": 56, "float": 284, "low": 8},  # 2026-12-22: the bulb strings and the bars' boards hang on the halls' eaves and fronts (landmarks/works.gd), which the flat stub has not; the coplanar ones are inside the stools' and machines' own joints
	"florian_square": {"zfight": 184},  # 2026-12-23: the shared person's own boxes (16 people and the wedding), as at the other places with people
	# Eleven seasonal snow caps rest on furniture in the year-round mesh. Six bracket and lantern
	# parts are mounted on building 819, which the flat stub does not draw.
	# 2026-12-26: three faces at the corners of a parked coach, where its shell's boxes meet
	"mariensztat_life": {"zfight": 3, "float": 17},
	"rynek_square": {"float": 3},  # 2026-12-23: a hat, the hair under it and a sleeve of one shopper, cut off from their body by the 48 m tile edge of this check
	# 2026-12-24: white pitch lines that cross each other in one plane; the benches and chairs over the raised courts
	"legia_courts": {"zfight": 104, "float": 20},
	# 2026-12-24: the same line crossings; every row of seats lies on the bowl's own slope, a landmark's (ujazdow.gd)
	"legia_bowl": {"zfight": 60, "float": 248},
	# 2026-12-25, the four places round the Palace: the undersides of bushes, slabs and people that rest on the
	# ground or on each other, never seen; floats are the things on the raised deck, pads and vents, which the
	# flat stub omits, and Zgoda 12's balconies, which hang on the map's house.
	"music_garden": {"zfight": 64, "float": 594},
	"museum_strip": {"zfight": 35},
	"palace_fountains": {"float": 49},  # 2026-12-26: foam and jets that stand on map_builder.gd's water, which the stub map has not
	"palace_forecourt": {"zfight": 22, "float": 92},
	"skatepark": {"zfight": 46, "float": 92},
	"port_jetty": {"zfight": 32},  # 2026-12-24: the ends of the canvases on the moored boats
	"zamkowy_summer": {"zfight": 113, "float": 12},  # 2026-12-24: the shared person's own boxes (the guests of the café gardens), as at the other places; the oak's leaf balls hang on its limbs, which landmarks/old_town.gd draws
	"stare_miasto_things": {"zfight": 170, "float": 124},  # 2026-12-26: the shared person's own boxes (café guests); the painters' pictures stand on the Barbican's deck, a landmark's, which the flat stub has not
	"light_garden": {"float": 3},  # the dandelion clocks' bulb tips on their spikes (2026-11-15; 7 before the flower rebuild)
	"jarmark_rides": {"float": 274},  # 2026-11-22 (the official-map layout moved the rides; 270 before), 2026-11-21: the turning parts hang on the market's static mast and bases (landmarks/jarmark.gd): the tower's carrier and chairs 20-26 m up, the canopies and sleighs on their poles
	"trasa_wz": {"zfight": 249, "float": 128},  # 2026-11-15: the walls, rails and stairs keep set heights (walls and steps are sector-only data) and the kiosk front hangs on the map's kiosk, so on the flat stub the pilaster feet meet and the rails and the front stand off the ground
}

## Places allowed to differ on the phone's map: the triangles they build there less those on the whole map,
## and why. Any other difference fails, and so does this one when the count changes.
const PHONE_SHORT := {
	# One street name plate more at Zajęcza and Dynasy: plate_spots keeps a plate clear of the houses, and
	# the houses (`buildings`) are sector-only, so both streamed cities place it against no house (BACKLOG).
	"tamka": [316, "the plates' house test has no houses on the streamed cities"],
}

var problems: Array[String] = []
var notes: Array[String] = []
## What a place hands to `ctx["parked"]` (SoftThings.add_parked) in `_mdm_square`.
var grabbed: Array[Transform3D] = []
var _mdm_rows := {}  ## place name: its car rows on the first map, the second map must give the same


func _grab_parked(spots: Array[Transform3D], mesh: Mesh, material: Material, paints: Array[Color], part: String, fixture: String) -> void:
	grabbed.append_array(spots)
	var soft := SoftThings.new()
	soft.add_parked(spots, mesh, material, paints)
	var ids := {}
	var outlines := {}
	var finishes := {}
	var rows := []
	var mm: MultiMesh
	if soft.get_child_count() == 1:
		var group := soft.get_child(0)
		var body := group.get_child(0) as MultiMeshInstance3D
		mm = body.multimesh if body != null else null
	if mm == null or mm.instance_count != spots.size() or paints.size() != spots.size() \
			or not mm.use_custom_data or mm.use_colors != Models.InstanceBuffers.widen \
			or mesh.get_surface_count() != 1 or mesh.surface_get_array_index_len(0) != Models.parked_mesh().surface_get_array_index_len(0):
		problems.append("%s (%s): expected one MultiMesh of the city's own parked car (Models.parked_mesh) and one custom paint per bay" % [part, fixture])
		soft.free()
		return
	var read_slots := not mm.buffer.is_empty()
	for i in spots.size():
		var at := spots[i].origin
		var id := SoftThings.car_id(at.x, at.z)
		var parked := soft.parked(id)
		var paint := paints[i]
		var code := roundi(paint.a)
		if ids.has(id) or parked == null or parked.slot != i or not parked.bay.is_equal_approx(spots[i]) \
				or code < 0 or code > 15 or float(code) != paint.a:
			problems.append("%s (%s): invalid bay, slot or preset for %s" % [part, fixture, id])
		if read_slots:
			var stored := mm.get_instance_custom_data(i)
			if stored.r8 != paint.r8 or stored.g8 != paint.g8 or stored.b8 != paint.b8 or stored.a != paint.a \
					or not mm.get_instance_transform(i).is_equal_approx(spots[i]) \
					or (mm.use_colors and not mm.get_instance_color(i).is_equal_approx(Color.WHITE)):
				problems.append("%s (%s): slot %d did not retain its transform, paint and preset" % [part, fixture, i])
		ids[id] = true
		outlines[code >> 2] = true
		finishes[code & 3] = true
		rows.append([id, Vector2(at.x, at.z), spots[i].basis, paint])
	if outlines.size() != 4 or finishes.size() < 3:
		problems.append("%s (%s): expected four outlines and at least three finishes in its parking rows" % [part, fixture])
	if not _mdm_rows.has(part):
		_mdm_rows[part] = rows
	elif rows != _mdm_rows[part]:
		problems.append("%s: runtime and phone index differ in bay IDs, order, headings or packed looks" % part)
	soft.free()


## Stands in for places.gd while the defect pass builds each place alone: keeps the poured meshes.
class Collector extends Node:
	var meshes: Array[Mesh] = []

	func take(arrays: Array, _shadows: bool, _sector_anchor: Vector2) -> void:
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		meshes.append(mesh)


func _initialize() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_place_scripts: 1 problem\n  map/centrum.json missing or unreadable")
		quit(1)
		return
	# Exercise the Place/index contract away from the other Places.
	data["furniture_kinds"] = {"version": 1, "ids": ["lamp.led.single", "sign.d6"]}
	data["furniture_signs"] = [10240.0, 10240.0, 0.0, 1, 0, -1, 0]
	data["furniture_payloads"] = [{"code": "D-6"}]
	var ctx := {"data": data, "dialogue": null, "clock": Callable(), "focus": Callable(),
			"vehicle": Callable(), "logs": {}}
	_table_and_scripts()
	_main_has_no_hooks()
	_no_readbacks()
	_shared_scripts_held()
	var map := Fakes.BuilderMap.new()
	map.data = data
	_nowy_zjazd_plate(map)
	var places := Places.new()
	places.name = "Places"
	_build_and_count(places, map, ctx)
	_nowy_swiat_solids(places)
	_mdm_square(map, ctx)
	_phone(data, places.facts)
	_solo(map, ctx)
	_standing(data["graph"]["edges"])
	_standing_people(data["roads"])
	_towarowa_seat()
	_defects(map, ctx, MeshProbe.new(data))
	_zbawiciela_patrol(map, ctx, "whole map")
	map.free()
	places.free()
	for n in notes:
		print("  note: " + n)
	if problems.is_empty():
		print("check_place_scripts: OK (%d places)" % Places.TABLE.size())
		quit(0)
	else:
		print("check_place_scripts: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)


## Build the Trasa W-Z sign post at each tier. Its white lettering must cover more of the plate on Low.
func _nowy_zjazd_plate(map: Node3D) -> void:
	var areas: Array[float] = []
	for low: bool in [false, true]:
		var place := TrasaWz.new()
		place.map = map
		place.ctx = {"low": low}
		place._st = SurfaceTool.new()
		place._st.begin(Mesh.PRIMITIVE_TRIANGLES)
		place._plate_post(Vector2(-636.8, -1397.2), TrasaWz.FACE_WEST)
		var arrays := place._st.commit_to_arrays()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var area := 0.0
		for i in range(0, verts.size(), 3):
			if colours[i].is_equal_approx(Color("#f2f2ee")):
				area += (verts[i + 1] - verts[i]).cross(verts[i + 2] - verts[i]).length() * 0.5
		areas.append(area)
		place.free()
	if areas[0] <= 0.0 or areas[1] <= areas[0]:
		problems.append("Nowy Zjazd plate: Low lettering must cover more area (Low %.3f m², upper tier %.3f m²)" % [areas[1], areas[0]])
		print("check_place_scripts: FAIL: " + problems.back())
	else:
		print("check_place_scripts: Nowy Zjazd lettering area %.3f m² on Low, %.3f m² on upper tiers" % [areas[1], areas[0]])


## The hand-placed figures keep their bodies clear of the ground-level road ribbons.
func _standing_people(roads: Array) -> void:
	var people := PackedVector2Array()
	for who: Array in Wilenski.PEOPLE:
		people.append(Vector2(who[0], who[1]))
	for who: Array in Blekitny.COMMUTERS:
		people.append(Blekitny.BL_O + Blekitny.BL_A * float(who[0]) + Blekitny.BL_B * float(who[1]))
	for road: Dictionary in roads:
		if road.has("dk") or road.has("tn") or road.get("bridge", false):
			continue
		var p: Array = road["p"]
		var widths: Array = road.get("wv", [])
		var shifts: Array = road.get("cv", [])
		for i in range(0, p.size() - 2, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			var along := (b - a).normalized()
			var side := along.orthogonal()
			var length := a.distance_to(b)
			if length < 0.01:
				continue
			for at: Vector2 in people:
				var offset := at - a
				var t := offset.dot(along) / length
				if t < 0.0 or t > 1.0:
					continue
				var k := i / 2
				var width := float(road["w"]) if widths.is_empty() else lerpf(widths[k], widths[k + 1], t)
				var shift := float(road.get("c", 0.0)) if shifts.is_empty() else lerpf(shifts[k], shifts[k + 1], t)
				var gap := absf(offset.dot(side) - shift) - width * 0.5
				if gap < 0.4:
					problems.append("standing person at %s: %.2f m from the edge of %s" % [at, gap, road.get("name", "service road")])


## A sitter's thighs rest on the bench. Only the shins should extend below the seat, ahead of it.
func _towarowa_seat() -> void:
	var place := Towarowa.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	place._seated(st, Transform3D.IDENTITY, Vector3(0.0, 0.0, -0.05), 18, false)
	var vertices: PackedVector3Array = st.commit_to_arrays()[Mesh.ARRAY_VERTEX]
	var through_seat := false
	for p: Vector3 in vertices:
		if p.y < 0.479 and p.z > -0.3:
			through_seat = true
	if through_seat:
		problems.append("Towarowa: a sitter's legs go down through the bench seat")
	place.free()


## Every kiosk, shed and garage on Nowy Świat's data rows stops a car: a box of the place's body
## stands on the row (drawn alone until 2026-12-27, a car drove through them).
func _nowy_swiat_solids(places: Node3D) -> void:
	var body := places.get_node_or_null("NowySwiatStreet/NowySwiatSolids") as StaticBody3D
	var at: Array[Vector2] = []
	if body != null:
		for cs: CollisionShape3D in body.get_children():
			at.append(Vector2(cs.position.x, cs.position.z))
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/places/nowy_swiat_street.json"))
	for part: Dictionary in data["parts"]:
		for kind: String in ["kiosk", "shed", "garage"]:
			for group: Array in part.get("fixed", {}).get(kind, {}).values():
				for row: Array in group:
					var p := Vector2(row[0], row[1])
					if not at.any(func(q: Vector2) -> bool: return q.distance_to(p) < 0.1):
						problems.append("nowy_swiat_street: the %s at (%.1f, %.1f) has no collider" % [kind, p.x, p.y])


func _zbawiciela_patrol(map: Node3D, ctx: Dictionary, fixture: String) -> void:
	var place: Node3D = (load("res://scripts/zbawiciela_night.gd") as GDScript).new()
	var col := Collector.new()
	var soft := SoftThings.new()
	var c2 := ctx.duplicate()
	var received: Array[Color] = []
	c2["parked"] = func(spots: Array[Transform3D], mesh: Mesh, mat: Material, paints: Array[Color] = []) -> void:
		if mesh == Models.police_mesh(false):
			received.append_array(paints)
		soft.add_parked(spots, mesh, mat, paints)
	place.map = map
	place.ctx = c2
	place.hub = col
	place.build()
	var at: Vector2 = place.PATROL_AT
	var parked := soft.parked(SoftThings.car_id(at.x, at.y))
	var expected := Color(Models.POLICE_SILVER, 8.0)
	var label := "zbawiciela_night (%s)" % fixture
	if received.size() != 1 or not received[0].is_equal_approx(expected) or parked == null:
		problems.append(label + ": expected a silver patrol with active bar mode at its parked position")
	else:
		var body := parked.root.get_child(0) as MultiMeshInstance3D
		var mm := body.multimesh
		if not mm.use_custom_data or mm.use_colors != Models.InstanceBuffers.widen:
			problems.append(label + ": patrol MultiMesh did not prepare its custom data for this renderer")
		elif DisplayServer.get_name() == "headless" and mm.buffer.is_empty():
			# The dummy RenderingServer discards instance data. Keep a headless guard on
			# the write path and check the stored slot below when a renderer is available.
			var source := FileAccess.get_file_as_string("res://scripts/soft_things.gd")
			var writer := source.get_slice("func add_parked(", 1).get_slice("\nfunc ", 0)
			if not writer.contains("mm.set_instance_custom_data(i, paints[i % paints.size()])") \
					or not writer.contains("InstanceBuffers.whiten(mm)"):
				problems.append(label + ": parked custom-data or Compatibility colour write is missing")
			notes.append(label + ": dummy renderer has no instance colour readback")
		else:
			var stored := mm.get_instance_custom_data(0)
			if stored.r8 != expected.r8 or stored.g8 != expected.g8 or stored.b8 != expected.b8 or stored.a != 8.0:
				problems.append(label + ": slot zero custom data must be silver RGB with alpha 8")
			if mm.use_colors and not mm.get_instance_color(0).is_equal_approx(Color.WHITE):
				problems.append(label + ": Compatibility slot zero instance colour must be white")
	soft.free()
	col.free()
	place.free()


## The vehicles places stand at a kerb, against the lane graph (see the header).
func _standing(edges: Array) -> void:
	var seen := 0
	for row: Dictionary in Places.TABLE:
		var script := load(_script_path(row)) as GDScript
		if script == null or not script.get_script_method_list().any(func(m: Dictionary) -> bool: return m["name"] == "standing"):
			continue
		for car: Array in script.call("standing"):
			seen += 1
			var why := _stands_wrong(car[1], car[2], edges)
			if why != "":
				problems.append("%s: %s %s" % [row["key"], car[0], why])
	if seen == 0:
		problems.append("no place names a standing vehicle: `standing()` is gone from plac_powstancow.gd")
	# The rule itself, on a made-up one-way street that runs east with a lane 3 m wide.
	var street := [{"p": [0.0, 0.0, 40.0, 0.0], "o": 0.0, "n": 1, "lw": 3.0}]
	for t: Array in [[Vector2(20, 3), Vector2.RIGHT, ""], [Vector2(20, 3), Vector2.LEFT, "faces"], [Vector2(20, 0), Vector2.RIGHT, "stands in"]]:
		var got := _stands_wrong(t[0], t[1], street)
		if (t[2] == "") != (got == "") or (t[2] != "" and not got.contains(t[2])):
			problems.append("standing vehicles: the made-up street gave '%s', wanted '%s'" % [got, t[2]])


## What is wrong with a vehicle standing at `at` with its nose along `nose`, or "": the lanes within KERB m beside it
## decide; any one of them running its way will do (a two-way street has one each way).
static func _stands_wrong(at: Vector2, nose: Vector2, edges: Array) -> String:
	const KERB := 6.0
	const HALF_WIDTH := 0.6  # a car half on the pavement may reach this far into the lane
	var against := false
	for e: Dictionary in edges:
		var p: Array = e["p"]
		for i in range(0, p.size() - 2, 2):
			var a := Vector2(p[i], p[i + 1])
			var long := a.distance_to(Vector2(p[i + 2], p[i + 3]))
			if long < 0.1:
				continue
			var u := (Vector2(p[i + 2], p[i + 3]) - a) / long
			var along := (at - a).dot(u)
			if along < 0.0 or along > long or absf(u.dot(nose)) < 0.8:
				continue
			var right := (at - a).dot(Vector2(-u.y, u.x))
			var lo := float(e["o"]) - float(e["lw"]) * 0.5
			var hi := lo + float(e["n"]) * float(e["lw"])
			var gap := maxf(lo - right, right - hi)
			if gap < -HALF_WIDTH:
				return "stands in a lane at (%.1f, %.1f)" % [at.x, at.y]
			if gap > KERB:
				continue
			if u.dot(nose) > 0.0:
				return ""
			against = true
	return "faces against the only lane beside it at (%.1f, %.1f)" % [at.x, at.y] if against else ""


## The launch's prop builders keep their geometry on the CPU until its one commit (see the header).
func _no_readbacks() -> void:
	var paths: Array[String] = ["res://scripts/place.gd", "res://scripts/places.gd", "res://scripts/wellness.gd",
			"res://scripts/fans.gd", "res://scripts/cassettes.gd"]
	for row: Dictionary in Places.TABLE:
		paths.append(_script_path(row))
	for path: String in paths:
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			var code := line.get_slice("#", 0)
			if code.contains(".append_from(") or code.contains(".surface_get_arrays("):
				problems.append("%s reads a mesh back from the graphics chip: %s" % [path.get_file(), code.strip_edges()])


## Every row has a budget and a script that extends place.gd; every script that extends place.gd
## has a row.
func _table_and_scripts() -> void:
	var rows := {}
	for row: Dictionary in Places.TABLE:
		var key := str(row.get("key", ""))
		var script_path := _script_path(row)
		rows[script_path] = key
		if not row.get("script") is GDScript and not row.get("study", false):
			problems.append("%s: its script is a path, loaded at build time: make it a preload" % key)
		if int(row.get("tris", 0)) <= 0:
			problems.append("%s: no tris budget in Places.TABLE" % key)
		if not row.has("own"):
			problems.append("%s: no own count in Places.TABLE" % key)
		if not FileAccess.file_exists(script_path):
			problems.append("%s: script %s not found" % [key, script_path])
		elif not FileAccess.get_file_as_string(script_path).contains(PLACE_BASE):
			problems.append("%s: %s does not extend place.gd" % [key, script_path])
	var dir := DirAccess.open("res://scripts")
	for f in dir.get_files():
		if not f.ends_with(".gd") or f == "place.gd":
			continue
		var path := "res://scripts/" + f
		if FileAccess.get_file_as_string(path).contains(PLACE_BASE) and not rows.has(path):
			problems.append("%s extends place.gd and has no row in Places.TABLE" % path)


## A row's script as a path (a preload, or the path itself on a `study` row).
static func _script_path(row: Dictionary) -> String:
	var script: Variant = row.get("script", "")
	return (script as GDScript).resource_path if script is GDScript else str(script)


## What most places preload, main.gd preloads too, so the engine parses it once (see the header).
func _shared_scripts_held() -> void:
	var find := RegEx.create_from_string("preload\\(\"(res://[^\"]+\\.gd)\"\\)")
	var users := {}
	for row: Dictionary in Places.TABLE:
		var seen := {}
		for m in find.search_all(FileAccess.get_file_as_string(_script_path(row))):
			seen[m.get_string(1)] = true
		for path: String in seen:
			users[path] = int(users.get(path, 0)) + 1
	var held := FileAccess.get_file_as_string("res://scripts/main.gd")
	for path: String in users:
		if users[path] >= SHARED_BY and not held.contains("preload(\"%s\")" % path):
			problems.append("%d places preload %s and main.gd does not: it is parsed again for each" % [users[path], path])


## main.gd wires no place by hand: none of the table's scripts is named there.
func _main_has_no_hooks() -> void:
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	for row: Dictionary in Places.TABLE:
		if main.contains(_script_path(row)):
			problems.append("main.gd names %s: a hand hook came back (put it in Places.TABLE)" % _script_path(row))


## Builds the whole table through places.gd and judges the triangles, the own parts and the merge.
func _build_and_count(places: Node3D, map: Node3D, ctx: Dictionary) -> void:
	places.build(map, ctx, "")
	var poured := 0
	var total := 0
	for row: Dictionary in Places.TABLE:
		var key := str(row["key"])
		if row.get("study", false):
			continue  # a study row (dev flag only) is not built without its flag: Places.build skips it
		if not places.facts.has(key):
			problems.append("%s: a row but nothing built" % key)
			continue
		var f: Dictionary = places.facts[key]
		var tris := int(f["tris"])
		total += tris
		print("check_place_scripts: %-18s %6d tris (budget %d)  own %d (max %d)  %.0f ms" % [
				key, tris, int(row.get("tris", 0)), int(f["own"]), int(row.get("own", 0)), float(f["ms"])])
		if tris == 0:
			problems.append("%s: builds nothing" % key)
		if tris > int(row.get("tris", 0)):
			problems.append("%s: %d triangles (budget %d)" % [key, tris, int(row.get("tris", 0))])
		if int(f["own"]) > int(row.get("own", 0)):
			problems.append("%s: %d own draw items (own %d)" % [key, f["own"], int(row.get("own", 0))])
		var node := places.get_node_or_null(str(row["node"]))
		if node == null:
			problems.append("%s: no node %s under Places" % [key, row["node"]])
			continue
		poured += int(node.get("poured"))
		var meshes := _mesh_nodes(node)
		if meshes != int(f["own"]):
			problems.append("%s: %d MeshInstance3D under the place but %d from Place.part (use pour or part)" % [
					key, meshes, int(f["own"])])
	# One mesh per (sector, shadows), and the merge keeps every triangle.
	var seen := {}
	var merged := 0
	for mi: MeshInstance3D in places.sector_meshes:
		var key := mi.name
		if seen.has(key):
			problems.append("poured dressing in two meshes for %s" % key)
		seen[key] = true
		merged += _tris(mi.mesh)
	# The summer sets (Place.pour_summer): one mesh per (sector, shadows) too, counted in the merge,
	# shown in Lato and hidden in Zima through weather.season_changed (the Map's snowflake).
	for mi: MeshInstance3D in places.summer_meshes:
		if seen.has(mi.name):
			problems.append("summer set in two meshes for %s" % mi.name)
		seen[mi.name] = true
		merged += _tris(mi.mesh)
	if places.summer_meshes.is_empty():
		problems.append("no summer set built (the Plac Bankowy terrace pours one)")
	else:
		var w := Weather.new()
		places.bind_season(w)
		w.season_changed.emit(Weather.SEASON_WINTER)
		for mi: MeshInstance3D in places.summer_meshes:
			if mi.visible:
				problems.append("%s still shown in Zima" % mi.name)
		w.season_changed.emit(Weather.SEASON_SUMMER)
		for mi: MeshInstance3D in places.summer_meshes:
			if not mi.visible:
				problems.append("%s hidden in Lato" % mi.name)
		w.free()
	# The winter sets (Place.pour_winter): the summer sets' opposite.
	if places.winter_meshes.is_empty():
		problems.append("no winter set built (the tennis courts' air domes pour one)")
	for mi: MeshInstance3D in places.winter_meshes:
		if seen.has(mi.name):
			problems.append("winter set in two meshes for %s" % mi.name)
		seen[mi.name] = true
		merged += _tris(mi.mesh)
	var turn := Weather.new()
	places.bind_season(turn)
	for season: int in [Weather.SEASON_WINTER, Weather.SEASON_SUMMER]:
		turn.season_changed.emit(season)
		for mi: MeshInstance3D in places.winter_meshes:
			if mi.visible != (season == Weather.SEASON_WINTER):
				problems.append("%s is wrong in %s" % [mi.name, season])
		var domes := places.find_children("LegiaDomeCollider*", "StaticBody3D", true, false)
		if domes.size() != 3 or domes.any(func(b: StaticBody3D) -> bool: return (b.collision_layer != 0) != (season == Weather.SEASON_WINTER)):
			problems.append("the air domes do not stop a car in winter only (season %d)" % season)
	turn.free()
	# The Christmas sets (Place.pour_xmas) and the places' own Christmas parts, bodies too: up and gone
	# with the map's (map_builder.gd `show_xmas`), as the tree on Plac Zamkowy is (check_solids.gd S7).
	for mi: MeshInstance3D in places.xmas_meshes:
		if seen.has(mi.name):
			problems.append("Christmas set in two meshes for %s" % mi.name)
		seen[mi.name] = true
		merged += _tris(mi.mesh)
	var festive := places.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n.is_in_group(&"xmas_set"))
	var cab := places.get_node_or_null("RynekSquare/RynekCabCollider") as StaticBody3D
	if places.xmas_meshes.is_empty() or cab == null or not festive.has(cab):
		problems.append("the Rynek's market crowd or its horse cab is not in the Christmas set")
	for on: bool in [false, true]:
		map.show_xmas(on)
		for n: Node3D in festive:
			if ((n as StaticBody3D).collision_layer != 0 if n is StaticBody3D else n.visible) != on:
				problems.append("%s %s Christmas" % [n.name, "is gone at" if on else "stays after"])
	for child in places.get_children():
		if child is MeshInstance3D and not places.sector_meshes.has(child) and not places.summer_meshes.has(child) \
				and not places.winter_meshes.has(child) and not places.xmas_meshes.has(child):
			problems.append("Places holds a mesh that is not a sector mesh: %s" % child.name)
	if merged != poured:
		problems.append("the merge kept %d triangles of %d poured" % [merged, poured])
	if places.sector_meshes.is_empty():
		problems.append("no sector mesh built")
	print("check_place_scripts: %d places, %d triangles, %d sector meshes (%d poured triangles)" % [
			Places.TABLE.size(), total, places.sector_meshes.size(), poured])


## The table again on the phone's map (Fakes.PhoneMap: `data` and ctx's "data" are the prebuilt index): every
## place builds what it builds on the whole map, or it reads a key the phone's city does not keep.
func _phone(whole: Dictionary, facts: Dictionary) -> void:
	var phone := Fakes.phone_map(whole)
	if phone.problem != "":
		problems.append("the phone's map: " + phone.problem)
	var ctx := {"data": phone.index_data, "dialogue": null, "clock": Callable(), "focus": Callable(),
			"vehicle": Callable(), "logs": {}}
	var places := Places.new()
	places.build(phone, ctx, "")
	var short := 0
	for row: Dictionary in Places.TABLE:
		var key := str(row["key"])
		var a: Dictionary = facts.get(key, {})
		var b: Dictionary = places.facts.get(key, {})
		var lost := int(a.get("tris", 0)) - int(b.get("tris", 0))
		var parts := int(a.get("own", 0)) - int(b.get("own", 0))
		var known: Array = PHONE_SHORT.get(key, [0, ""])
		if lost == 0 and parts == 0 and int(known[0]) == 0:
			continue
		short += 1
		if parts == 0 and -lost == int(known[0]):
			notes.append("%s: %+d triangles on the phone's map (known: %s)" % [key, -lost, known[1]])
		else:
			problems.append("%s: %d triangles, %d own parts on the phone's map against %d, %d on the whole map: it reads map data the prebuilt city does not keep (sector-only lists such as lamps or steps, or bake_city's BUILDER_ONLY)" % [
					key, int(b.get("tris", 0)), int(b.get("own", 0)), int(a.get("tris", 0)), int(a.get("own", 0))])
	for k: String in PHONE_SHORT:
		if not facts.has(k):
			problems.append("PHONE_SHORT names %s, which is no place in the table" % k)
	print("check_place_scripts: the phone's map (the prebuilt index only, %d keys): %d of %d places differ" % [
			phone.index_data.size(), short, Places.TABLE.size()])
	_zbawiciela_patrol(phone, ctx, "prebuilt index")
	var mdm := _make_mdm(phone, ctx, "prebuilt index")
	if grabbed.is_empty():
		problems.append("mdm_square: the phone index produced no bays")
	mdm[0].free()
	mdm[1].free()
	places.free()
	phone.free()


## With a solo site set only the rows that name it are built.
func _solo(map: Node3D, ctx: Dictionary) -> void:
	var places := Places.new()
	places.build(map, ctx, "spire")
	var want: Array[String] = []
	for row: Dictionary in Places.TABLE:
		if (row.get("solo", []) as Array).has("spire"):
			want.append(str(row["key"]))
	var got: Array[String] = []
	for k: String in places.facts:
		got.append(k)
	if got != want:
		problems.append("--solo=spire built %s, the table says %s" % [str(got), str(want)])
	var none := Places.new()
	none.build(map, ctx, "palace")
	if not none.facts.is_empty():
		problems.append("--solo=palace built %s: only rows that name the site may be built" % str(none.facts.keys()))
	places.free()
	none.free()


## Each place alone, poured meshes kept: the mesh check's defects against the ratchet, mesh by mesh.
func _defects(map: Node3D, ctx: Dictionary, probe: MeshProbe) -> void:
	for row: Dictionary in Places.TABLE:
		var key := str(row["key"])
		if row.get("study", false):
			continue  # study rows are dev-only mock-ups behind a flag, never in the shipped city
		var place := (load(_script_path(row)) as GDScript).new() as Node3D
		var col := Collector.new()
		place.set("map", map)
		place.set("ctx", ctx)
		place.set("hub", col)
		place.call("build")
		# Mesh by mesh (a place pours one mesh per cell of its own, a mover is one mesh): the defects
		# are local, and the examination grows with the square of a mesh's triangles.
		var meshes: Array[Mesh] = []
		meshes.append_array(col.meshes)
		for mi in _mesh_instances(place):
			meshes.append(mi.mesh)
		var t0 := Time.get_ticks_msec()
		var f := {"tris": 0, "zfight": 0, "degenerate": 0, "badnormal": 0, "float": 0,
				"at_zfight": [], "at_degenerate": [], "at_badnormal": [], "at_float": []}
		for m in meshes:
			var whole := MeshProbe.Recorder.new()
			whole.add_mesh(m)
			for rec in _tiles(whole):
				var one := probe.examine(key, rec)
				for k: String in ["tris", "zfight", "degenerate", "badnormal", "float"]:
					f[k] += one[k]
				for k: String in ["at_zfight", "at_degenerate", "at_badnormal", "at_float"]:
					(f[k] as Array).append_array(one[k])
		var took := Time.get_ticks_msec() - t0
		var low := _low_solids(place)
		f["low"] = low.size()
		f["at_low"] = low
		var known: Dictionary = KNOWN.get(key, {})
		print("check_place_scripts: %-18s %6d tris  zfight %d  degenerate %d  badnormal %d  float %d  low %d  (%d ms)" % [
				key, f["tris"], f["zfight"], f["degenerate"], f["badnormal"], f["float"], f["low"], took])
		for kind: String in ["zfight", "degenerate", "badnormal", "float", "low"]:
			var allowed := int(known.get(kind, 0))
			if f[kind] > allowed:
				problems.append("%s: %d %s (known %d)%s" % [key, f[kind], kind, allowed, _where(f, kind)])
			elif f[kind] < allowed:
				notes.append("%s: %s is down to %d (KNOWN says %d): lower it" % [key, kind, f[kind], allowed])
		col.free()
		place.free()


## A big mesh cut into TILE m squares by each triangle's centre (the examination grows with the
## square of the triangles it compares; a defect is between neighbours, and a pair split by a tile
## edge is not seen). A mesh of TILE_AT triangles or fewer is one piece.
func _tiles(rec: MeshProbe.Recorder) -> Array[MeshProbe.Recorder]:
	var out: Array[MeshProbe.Recorder] = []
	var n := rec.pos.size() / 3
	if n <= TILE_AT:
		out.append(rec)
		return out
	var by := {}
	for t in n:
		var c := (rec.pos[t * 3] + rec.pos[t * 3 + 1] + rec.pos[t * 3 + 2]) / 3.0
		var k := Vector2i(floori(c.x / TILE), floori(c.z / TILE))
		if not by.has(k):
			by[k] = MeshProbe.Recorder.new()
		var r: MeshProbe.Recorder = by[k]
		for i in 3:
			r.pos.append(rec.pos[t * 3 + i])
			r.norms.append(rec.norms[t * 3 + i])
			r.codes.append(rec.codes[t * 3 + i])
	for k: Vector2i in by:
		out.append(by[k])
	return out


func _where(f: Dictionary, kind: String) -> String:
	var at: Array = f["at_" + kind]
	if at.is_empty():
		return ""
	var parts: Array[String] = []
	for v: Vector3 in at.slice(0, 3):
		parts.append("(%.1f, %.1f, %.1f)" % [v.x, v.y, v.z])
	return " e.g. at " + ", ".join(parts)


## The tops of a built place's low box and hull solids (the stub map's ground is at 0).
func _low_solids(n: Node, xf := Transform3D.IDENTITY) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var here := xf * (n as Node3D).transform if n is Node3D else xf
	if n is CollisionShape3D:
		var shape := (n as CollisionShape3D).shape
		var pts := PackedVector3Array()
		if shape is BoxShape3D:
			var half := (shape as BoxShape3D).size * 0.5
			for k in 8:
				pts.append(half * Vector3(1 if k & 1 else -1, 1 if k & 2 else -1, 1 if k & 4 else -1))
		elif shape is ConvexPolygonShape3D:
			pts = (shape as ConvexPolygonShape3D).points
		var top := Vector3(0.0, -INF, 0.0)
		for p in pts:
			var w := here * p
			if w.y > top.y:
				top = w
		if top.y > CAR_UNDER + 0.01 and top.y < LOW_SOLID:
			out.append(top)
	for c in n.get_children():
		out.append_array(_low_solids(c, here))
	return out


## MeshInstance3D nodes under a node (itself included).
func _mesh_instances(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_mesh_instances(c))
	return out


func _mesh_nodes(n: Node) -> int:
	return _mesh_instances(n).size()


func _tris(mesh: Mesh) -> int:
	return preload("res://scripts/place.gd").mesh_triangles(mesh)


## A parked car's ground footprint (yaw about Y: its long axis runs along (sin yaw, cos yaw)).
func _car_foot(x: float, z: float, yaw: float) -> PackedVector2Array:
	var along := Vector2(sin(yaw), cos(yaw)) * 2.0
	var across := Vector2(cos(yaw), -sin(yaw)) * 0.85
	var c := Vector2(x, z)
	return PackedVector2Array([c + along + across, c + along - across, c - along - across, c - along + across])


## The MDM square (review 2026-12-19): its cars against the final baked layout and its pub walls
## against rays from outside. The baked layout is centrum.json's `parked` with the lot bake's own
## edits applied (dropped and moved cars, as map_builder.gd `_apply_lot_edits` does), and lots.json's
## polygons: the lots own their bays, so no place car may stand in one.
func _mdm_square(map: Node3D, ctx: Dictionary) -> void:
	var lots_doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/lots.json"))
	if not lots_doc is Dictionary:
		problems.append("mdm_square: map/lots.json missing or unreadable")
		return
	var drops := {}
	var moves := {}
	var polys: Array[PackedVector2Array] = []
	for lot: Dictionary in (lots_doc as Dictionary).get("lots", []):
		for row: Variant in lot.get("c", []):
			drops[int(row)] = true
		for edit: Array in lot.get("cm", []):
			moves[int(edit[0])] = edit
		var flat: Array = lot.get("p", [])
		var ring := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			ring.append(Vector2(float(flat[i]), float(flat[i + 1])))
		polys.append(ring)
	var cars: Array = (ctx["data"] as Dictionary).get("parked", [])
	var baked: Array[PackedVector2Array] = []
	var baked_at: Array[Vector2] = []
	for i in range(0, cars.size() - 3, 4):
		var row := i / 4
		if drops.has(row):
			continue
		var x := float(cars[i])
		var z := float(cars[i + 1])
		var yaw := float(cars[i + 2])
		if moves.has(row):
			var edit: Array = moves[row]
			x = float(edit[1])
			z = float(edit[2])
			yaw = float(edit[3])
		var mdm_box := x >= -700.0 and x <= -360.0 and z >= 1080.0 and z <= 1480.0
		var aleje_box := x >= -720.0 and x <= -540.0 and z >= 320.0 and z <= 480.0
		if not (mdm_box or aleje_box):
			continue
		baked.append(_car_foot(x, z, yaw))
		baked_at.append(Vector2(x, z))
	var mdm := _make_mdm(map, ctx, "whole map")
	var place: Node3D = mdm[0]
	var col: Collector = mdm[1]
	if grabbed.is_empty():
		problems.append("mdm_square: handed no parked cars to ctx[\"parked\"] (the check could not see its layout)")
	var hits := 0
	for t in grabbed:
		var foot := _car_foot(t.origin.x, t.origin.z, t.basis.get_euler().y)
		var here := Vector2(t.origin.x, t.origin.z)
		for ring in polys:
			for p in foot:
				if Geometry2D.is_point_in_polygon(p, ring):
					hits += 1
					problems.append("mdm_square: a car at (%.2f, %.2f) stands in a baked lot (the lot bake owns those bays)" % [here.x, here.y])
					break
		for k in baked.size():
			if baked_at[k].distance_to(here) < 6.0 and not Geometry2D.intersect_polygons(foot, baked[k]).is_empty():
				hits += 1
				problems.append("parked cars: a place car at (%.2f, %.2f) overlaps the baked car at (%.2f, %.2f)" % [
						here.x, here.y, baked_at[k].x, baked_at[k].y])
	for i in grabbed.size():
		var at := grabbed[i].origin
		for j in i:
			var other := grabbed[j].origin
			if at.distance_to(other) < 6.0 and not Geometry2D.intersect_polygons(
					_car_foot(at.x, at.z, grabbed[i].basis.get_euler().y),
					_car_foot(other.x, other.z, grabbed[j].basis.get_euler().y)).is_empty():
				hits += 1
				problems.append("mdm_square: two place cars overlap at (%.2f, %.2f)" % [at.x, at.z])
	# The pub: rays in from 2 m outside every wing wall must hit a face on the wall, and the shape
	# must collide from both sides (the wings are wound opposite ways).
	var body := place.get_node_or_null("MdmPavilionCollider") as StaticBody3D
	if body == null:
		problems.append("mdm_square: no MdmPavilionCollider")
	else:
		var shape := (body.get_child(0) as CollisionShape3D).shape as ConcavePolygonShape3D
		if not shape.backface_collision:
			problems.append("mdm_square: the pub's collider is one-sided (backface_collision off): a car goes through the wall from outside")
		var faces := shape.get_faces()
		var wings: Array = (load("res://scripts/mdm_square.gd") as GDScript).get_script_constant_map()["PAVILION_WINGS"]
		for w: Array in wings:
			var a: Vector2 = (w[1] as Vector2).normalized()
			var b: Vector2 = (w[2] as Vector2).normalized()
			var o: Vector2 = w[0]
			var length: float = w[3]
			var depth: float = w[4]
			# Sides: front (b out, at v=0), back (v=-depth), the two ends.
			var sides := [
				[o + a * (length * 0.5), b], [o + a * (length * 0.5) - b * depth, -b],
				[o - b * (depth * 0.5), -a], [o + a * length - b * (depth * 0.5), a]]
			for side: Array in sides:
				var wall_at: Vector2 = side[0]
				var out: Vector2 = side[1]
				for off: float in [-0.3, 0.0, 0.3]:
					var along: Vector2 = Vector2(-out.y, out.x) * off * (length if absf(out.dot(a)) < 0.5 else depth)
					var start: Vector2 = wall_at + along + out * 2.0
					var from := Vector3(start.x, 1.0, start.y)
					var dir := Vector3(-out.x, 0.0, -out.y)
					var best := INF
					for i in range(0, faces.size() - 2, 3):
						var hit: Variant = Geometry3D.ray_intersects_triangle(from, dir, faces[i], faces[i + 1], faces[i + 2])
						if hit != null:
							best = minf(best, from.distance_to(hit as Vector3))
					if best > 2.15:
						problems.append("mdm_square: a ray in at (%.2f, %.2f) from outside the pub finds no wall" % [start.x, start.y])
	col.free()
	place.free()
	print("check_place_scripts: mdm_square layout: %d place cars, %d baked cars near, %d conflicts" % [
			grabbed.size(), baked.size(), hits])


func _make_mdm(map: Node3D, ctx: Dictionary, fixture: String) -> Array:
	var c2 := ctx.duplicate()
	grabbed.clear()
	var place: Node3D = (load("res://scripts/mdm_square.gd") as GDScript).new()
	var col := Collector.new()
	# mdm_life.gd's cars (the colonnade's row, the yards) keep the same rules, and off each other
	var life: Node3D = (load("res://scripts/mdm_life.gd") as GDScript).new()
	# and Aleje Jerozolimskie's slanted rows (2026-12-25: two of them stood in a baked car)
	var aleje: Node3D = (load("res://scripts/aleje_mid_life.gd") as GDScript).new()
	for one: Node3D in [place, life, aleje]:
		one.set("map", map)
		c2["parked"] = _grab_parked.bind("mdm_square" if one == place else "mdm_life", fixture)
		if one == aleje:  # two rows of one body: MDM's finish rules don't apply, only the footprints
			c2["parked"] = func(spots: Array[Transform3D], _mesh: Mesh, _mat: Material, _paints: Array[Color]) -> void:
				grabbed.append_array(spots)
		one.set("ctx", c2)
		one.set("hub", col)
		one.call("build")
	life.free()
	aleje.free()
	return [place, col]
