extends "res://scripts/landmarks/common.gd"
## The landmarks' shared layer (Android crash fix, 2026-12-06): everything that more than one
## landmark part reads, or that landmarks.gd and the rest of the game read: the constants, the
## static plans and helpers, the static flags (`era`, `palace_flag`) and the instance state the
## parts share. Every part of game/scripts/landmarks/ extends this file and nothing deeper, and
## landmarks.gd loads the parts one at a time and calls into them (`_run`), so no script chain is
## more than four deep (tools/check_architecture.py, rule `landmarks-depth`).
##
## Why: until 2026-12-06 the parts were one 38-deep `extends` chain of ~170k lines. Godot keeps the
## parse tree of every script in a chain alive until the whole chain is compiled (~5 KB a source
## line: ~0.9 GB on the desktop, past 4 GB on Android), so every Android phone ran out of memory
## loading main.tscn (A56, Nothing; crash bisected to #1348). Separate parts loaded one after the
## other free each tree before the next is read.
##
## What goes here: a name a second part, landmarks.gd or another script uses. Moved as it was,
## grouped by the part it came from.

## The mapped Generation Park shutter whose mesh and collision are built by gpxz.
const GPXZ_GARAGE_AT := Vector2(-2641.7, 260.0)

## The backing and the Plac Europejski shopfront use the same Wronia 31 plinth and lobby bay.
func _wronia31_plinth(outline: PackedVector2Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for q in outline:
		if ring.is_empty() or (q.distance_to(ring[-1]) > 1.2 and q.distance_to(ring[0]) > 1.2):
			ring.append(q)
	return ring


func _wronia31_lobby_span(width: float) -> Vector2:
	if _w(0.0, 0.0).x > _w(width, 0.0).x:
		return Vector2(0.06, 5.25)
	return Vector2(width - 5.204, width - 0.06)


## Sample pavement at the current face, independently of the building's roof datum.
func _street_pavement(u: float, depth := 0.5) -> float:
	var at := _w(u, _face + depth)
	return map.terrain_height(at.x, at.y)


## The Marszałkowska 138 shop kit. Set the threshold and display sills from the pavement.
func _street_shop(u: float, hw: float, label: String, frame: Color, letters: Color,
		awning := Color.TRANSPARENT, draw_letters := Callable()) -> void:
	var foot := _street_pavement(u)
	var head := foot + 3.12
	var door_hw := 0.69
	var pane_hw := (hw - door_hw - 0.08) * 0.5
	kit_display_window(u, foot, head, door_hw, frame, PAL_GLASS_DARK, true, true)
	for s: float in [-1.0, 1.0]:
		var centre := u + s * (hw - pane_hw)
		kit_display_window(centre, _street_pavement(centre) + 0.19, head, pane_hw, frame, PAL_GLASS_DARK, true)
	if not label.is_empty():
		_street_fascia(u, hw, head + 0.05, label, frame, letters, draw_letters)
	if awning.a > 0.0:
		kit_shop_awning(u, head + 0.045, hw, awning)


## A projecting sign band and its built letters, sized to clear both ends of the panel.
## The taller transoms at no. 140 allow metre-high panels and larger letters.
func _street_fascia(u: float, hw: float, bottom: float, label: String, panel: Color, letters: Color,
		draw_letters := Callable(), height := 0.56, max_letter_h := 0.35) -> void:
	var face := _face
	_kbox(u - hw - 0.09, u + hw + 0.09, face + 0.01, face + 0.15, bottom, bottom + height, panel)
	kit_face(face + 0.15)
	var letter_h := minf(max_letter_h, (hw * 2.0 - 0.26) * 7.0 / float(PixelFont.width(label)))
	if draw_letters.is_valid():
		draw_letters.call(label, u, bottom + 0.11, letter_h, letters)
	else:
		kit_letters(label, u, bottom + 0.11, letter_h, letters)
	kit_face(face)


## Hotel Warszawa's street frame and porch opening, shared with the Blocks conversion.
const HW_O := Vector2(-770.5, -190.0)
const HW_A := Vector2(-0.33035, -0.94386)  # along the front, south to north
const HW_PORCH := Vector2(-4.35, 5.05)    # the porch, u from and to
const HW_PORCH_DEPTH := 2.2
const HW_PORCH_BACK := 0.12


## Plac Bankowy's copper, wood and glass, shared by the Giełda and Elektoralna 2.
const BANK_ROOF := Color("#74a08d")       # patinated green copper roofs and dome (3D Tiles)
const BANK_BROWN := Color("#4e3629")      # dark oak-brown wooden window frames (Giełda & Wojewodzki)
const BANK_DARK := Color("#28323c")       # dark glass and shadowed recesses
const BANK_WARM := Color("#e4c48a")       # warm amber night illumination inside arcade vaults


## Warszawa Gdańska. The station owns the poster drums at these two map points,
## and the collision for the wedge that StreetProps pours beside its west shops.
const GDANSKA_CLASSIC := Vector2(-1997.5, -2686.6)
const GDANSKA_MODERN := Vector2(-2024.9, -2675.7)
const GDANSKA_ACCESS := Vector2(-2014.8, -2683.6)
const GDANSKA_YAW := -1.20


# --- from landmarks/centre.gd -----------------------------------------------------------------------

## `kit_seamed_pitch`'s spacing for a smooth sheet roof: 8 cm seams break into dots from the city's camera (2026-12-26).
const NO_SEAMS := 100000.0
const COURT_GLASS := Color("#3b4650")


const COURT_STEP := 3.6    # m between the court walls' window bays


const COURT_FLOOR := 3.6   # m per storey


## Where the Palace comes from. Since 2026-11-26 (F's flying-boar reel, close-ups round the Palace) the
## default is "blender" (LOD 0): the glb that tools/blender/pkin.py exports ("blender1" is LOD 1).
## "code" is `_build_palace` below, the fallback when the glb is missing. Set by
## main.gd's `--palace=`; the sector bake (tools/bake_city.gd) reads AW_PALACE instead.
static var palace_flag := ""


static func palace_source() -> String:
	if palace_flag != "":
		return palace_flag
	var env := OS.get_environment("AW_PALACE")
	return env if env != "" else "blender"


## The glb that `palace_source` names (LOD 1 for "blender1", else LOD 0).
static func palace_glb_path() -> String:
	return "res://models/pkin/pkin_lod%d.glb" % (1 if palace_source() == "blender1" else 0)


## The Palace glb's surfaces, read once on the main thread and kept for every sector build after:
## path -> [{"mat": the material's name, "vs", "ns", "uv", "uv2", "idx"}], [] when the file is
## missing. Why (the runtime city's hang, 2026-11-28): `load` and `Mesh.surface_get_arrays` are
## synchronous calls into the RenderingServer, which on the streamer's worker wait for the main
## thread; the main thread blocks joining the worker on a jump or a quit (sector_streamer.gd
## `_join_worker`), so the build of the Palace's sector never ended (since #1100 made the glb the
## default). The Landmarks constructor fills it (`warm_palace_glb`), on the main thread.
static var _glb_surfaces: Dictionary = {}


static var _glb_lock := Mutex.new()


## Reads the glb that the Palace is built from into `_glb_surfaces`. Called by landmarks.gd's
## constructor (the main thread) so no sector build reads the file on the worker.
static func warm_palace_glb() -> void:
	if palace_source() != "code":
		palace_glb_surfaces(palace_glb_path())


## The surfaces of the glb at `path`, from `_glb_surfaces`; read here when not there yet, on the
## main thread only: on another thread an unread glb gives [] (the code model is built, with a
## warning) rather than a read that can wait for a blocked main thread for ever.
static func palace_glb_surfaces(path: String) -> Array:
	_glb_lock.lock()
	var have: Variant = _glb_surfaces.get(path)
	_glb_lock.unlock()
	if have != null:
		return have
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		push_warning("palace: %s not read on the main thread (warm_palace_glb), building the code model" % path)
		return []
	var out: Array = []
	if not ResourceLoader.exists(path):
		push_warning("palace: %s missing, building the code model" % path)
	else:
		var scene: Node = (load(path) as PackedScene).instantiate()
		for node: Node in scene.find_children("*", "MeshInstance3D", true, false):
			var mesh := (node as MeshInstance3D).mesh
			for si in mesh.get_surface_count():
				var mat := mesh.surface_get_material(si)
				var arr := mesh.surface_get_arrays(si)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				if idx.is_empty():
					idx = PackedInt32Array(range(vs.size()))
				out.append({"mat": mat.resource_name if mat else "M3_d8c49c", "vs": vs,
						"ns": arr[Mesh.ARRAY_NORMAL] as PackedVector3Array, "uv": arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array,
						"uv2": arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array, "idx": idx})
		scene.free()
	_glb_lock.lock()
	_glb_surfaces[path] = out
	_glb_lock.unlock()
	return out


# --- The Palace's venues (F, 2026-11-07: "add the entertainment the Palace has, Bar Studio and the others")

## The Palace's frame as _palace_frame's fallback measures it, for the static plans crowds.gd
## reads (the model and the crowd must agree without a built map).
const PKIN_O := Vector2(-1214.25, 247.3)


const PKIN_A := Vector2(0.9403, -0.3404)


const PKIN_B := Vector2(0.3404, 0.9403)


## The umbrella tables on the square: [u, v] in two rows at the steps' foot.
const PKIN_UMBRELLAS := [[94.6, -106.0], [94.6, -100.0], [94.6, -94.0], [94.6, -88.0], [94.6, -82.0],
		[99.6, -103.0], [99.6, -97.0], [99.6, -91.0], [99.6, -85.0]]


## Bar Studio's plan (model and crowds.gd): umbrella tables [p, yaw] (yaw for _umbrella, its
## square on the Palace's grid) and seats [p, sitter's yaw], two per table facing it.
static func pkin_studio_plan() -> Dictionary:
	var tables: Array = []
	var seats: Array = []
	var yaw := atan2(PKIN_A.x, PKIN_A.y)
	var mid := Vector2.ZERO
	for t: Array in PKIN_UMBRELLAS:
		var p := PKIN_O + PKIN_A * float(t[0]) + PKIN_B * float(t[1])
		tables.append([p, yaw])
		seats.append([p + PKIN_B * 0.8, atan2(PKIN_B.x, PKIN_B.y)])
		seats.append([p - PKIN_B * 0.8, atan2(-PKIN_B.x, -PKIN_B.y)])
		mid += p
	return {"tables": tables, "seats": seats, "centre": mid / float(PKIN_UMBRELLAS.size())}


## Where the evening audiences gather (crowds.gd THEATRES reads it): before the doors of Teatr
## Dramatyczny, Teatr Studio (on the square past Bar Studio's tables), the Kinoteka and Sala
## Kongresowa, 2-4 m out of their faces.
static func pkin_theatre_doors() -> Dictionary:
	return {
		"theatre_dramatyczny": PKIN_O + PKIN_A * 68.0 + PKIN_B * 136.0,
		"theatre_studio": PKIN_O + PKIN_A * 103.5 + PKIN_B * -95.0,
		"theatre_kinoteka": PKIN_O + PKIN_A * 0.0 + PKIN_B * 73.0,
		"theatre_kongresowa": PKIN_O + PKIN_A * -72.0 + PKIN_B * 37.0,
	}


# --- Rondo Dmowskiego (F's photos and the city's traffic plan, 2026-11-02) ---------------------

## The roundabout where Marszałkowska crosses Al. Jerozolimskie, over the underpass to Metro
## Centrum (spec docs/landmarks/specs/rondo-dmowskiego.md). The map has the ring, the tram cross through
## the middle, the four lawns between the tracks and twelve walled stairwells; this site dresses
## them like the real place (F's aerials, 2026-11-02):
##  - the island: light granite paving with three wide mid-grey concentric bands round the tram
##    cross, in each quarter a long bent bed of dark planting with a red and a yellow ribbon of
##    flowers and a short inner bed of clipped shrubs, both chevrons with rounded ends in a low
##    granite kerb (F's aerial and Fable's critique, 2026-11-26); no trees (tree_free);
##  - the underpass stairs: open stairwells since the 2020s renovation (F's street views,
##    2026-11-25): a granite coping, a dark steel balustrade, a red M post at the mouth, a glass
##    lift and a planted bed by four of them (the 1990s blue tubes are gone);
##  - (the Patelnia's murals are patelnia.gd's since 2026-11-13).
## The PRASA kiosk, the ice-cream cart and the east tram stop's shelter are street details
## (tools/bake_street_details.py RONDO). The zone is two 0.2 m squares at the corners of it all
## (RONDO_BOX), so nothing mapped is dropped and every sector the pieces reach builds them.
const RONDO_C := Vector2(-836.36, 461.05)


const RONDO_U := Vector2(0.33738, 0.94137)    # along Marszałkowska, south


const RONDO_V := Vector2(0.94258, -0.33399)   # along Al. Jerozolimskie, east


# --- Sunken places: the Patelnia and the Rotunda's stair (F's aerial, 2026-11-05) -------------

## map_builder.gd SUNKEN lowers the ground of each ring (terrain_height and the drawn ground); this
## site builds what makes the drop read (spec docs/landmarks/specs/patelnia.md):
##  - on every ring edge that drops: a concrete retaining face from the floor to just over the
##    street, its coping, a band of paving over the street side (the drawn ground's sunken band
##    lies under it), a dark steel railing and the car's collision (the stair tops stay open);
##  - a stair's treads across its ring (risers ~0.16 m) from the street down to the floor;
##  - the Patelnia: Metro Centrum's two glass barrel vaults over the stairs down to the station
##    (F's aerial: smoky ribbed glass, open to the square, closed against the pavilions; the
##    OpenStreetMap outlines are their plans), dark wells inside;
##  - the Rotunda: the lower floor's glazed doorway at the foot of the stair.
## Zone: the barrels' outlines (their boxes go) and two 0.2 m squares at the corners of it all.
const SUNK_CONCRETE := Color("#bfb9ad")


const SUNK_COPING := Color("#cdc7bb")


const SUNK_RAIL := Color("#3b4046")


## M2's exits (Rondo ONZ, Rondo Daszyńskiego, Nowy Świat-Uniwersytet, Centrum Nauki Kopernik;
## Street View 2015-2021, Google 3D Tiles 2026-11-26): dark polished granite walls, frameless glass.
const M2_GRANITE := Color("#33373b")


const M2_GLASS := Color("#9db5b9")


const M2_STEEL := Color("#b9bec2")


const SUNK_PLANTER := Color("#5f8a3f")


## The Rotunda's stair (F's photos, 2026-11-11): its side walls are living green walls, tall grasses
## in the planters on top, small warm LED lights in the risers along the walking side.
const ROT_GREEN_WALL := [Color("#4a6b37"), Color("#3d5c30"), Color("#56783d")]


## The barrels (`buildings` outlines, 4.5 m): the long side's ends, then the mouth's far corner.
const PATELNIA_BARRELS := [
	[Vector2(-897.4, 378.1), Vector2(-890.6, 392.1), Vector2(-897.8, 395.5), Vector2(-904.6, 381.5)],
	[Vector2(-926.5, 392.0), Vector2(-919.9, 406.0), Vector2(-927.1, 409.4), Vector2(-933.8, 395.4)],
]


## Złote Tarasy's plaza (F's photos 2026-11-11): the curved wall under the upper terrace is red-brown
## brick over a band of lit shopfronts (the electronics store, the restaurants); white café umbrellas
## on the square.
const PLAZA_BRICK := Color("#9c5a46")


const PLAZA_SHOP := Color("#b9b39a")


const PLAZA_SHOP_H := 4.4


## The Plac Defilad car park ramp's walls: pink wall tile (Street View, Aug 2025) under a pale
## granite coping, the ramp's surface a dark ribbed slab.
const RAMP_TILE := Color("#c9a69b")


const RAMP_COPING := Color("#d8cdc4")


## The underpass's entrances (street photos, Mapillary 2020-2026, refs/epl_*): a granite parapet
## round the wells in the lawn and the forecourt, steel canopies over the pavement flights
## (Śródmieście's green ones on the south side, a dark one on the north).
const PARAPET_FACE := Color("#8e8a83")
const SAWA_STAIR_GRANITE := Color("#b6aaa6")
const SAWA_NORTH_STAIR := "mw_cen_1"
const SAWA_SOUTH_STAIR := "mw_cen_3"


const PARAPET_TOP := Color("#a8a49c")


var _sunk_done: Array[PackedVector2Array] = []


## The street's height beside a ring's edge point p (outward `out`): the grid's highest over the
## next 3 m out (the 10 m grid blurs the drop: right at the edge it lies metres low).
func _sunk_upper(p: Vector2, out: Vector2) -> float:
	var u: float = map._grid_height(p.x, p.y)
	for d: float in [0.8, 1.8, 3.0]:
		var q := p + out * d
		u = maxf(u, map._grid_height(q.x, q.y))
	return u


## Each edge of ring `sk` in pieces up to 2 m: where the street side stands over the floor, a
## retaining face, coping, paving band, railing and collision; an edge another ring continues
## (a stair's foot on the square) or a stair's top (no drop) stays open.
func _sunk_edges(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var band := 1.42 * 2.0 * 10.0 / float(sk["sub"]) + 0.2
	var planted: bool = sk["key"] == "rotunda_stair"
	# The edge's top over the street: the coping (a railing on it), a granite parapet, or the
	# low parapet a canopy's frame stands on.
	var style := str(sk.get("style", "rail"))
	var rise := 0.12
	var north_stair: bool = sk["key"] == SAWA_NORTH_STAIR
	var sawa: bool = sk["key"] == SAWA_SOUTH_STAIR or north_stair
	var face_col := SUNK_CONCRETE
	var top_col := SUNK_COPING.lightened(0.05)
	if style == "parapet":
		rise = 0.52 if north_stair else 1.1
		face_col = SAWA_STAIR_GRANITE if sawa else PARAPET_FACE
		top_col = SAWA_STAIR_GRANITE.lightened(0.18) if sawa else PARAPET_TOP
	elif style.begins_with("canopy"):
		rise = 0.9
		face_col = PARAPET_FACE
		top_col = PARAPET_TOP
	elif style == "ramp":
		rise = 0.45
		face_col = RAMP_TILE
		top_col = RAMP_COPING
		# a ramp's own walls (SUNKEN `tile`, `rise`: Plac Powstańców' bare concrete, a metre up)
		if (sk.get("tile", Color(0, 0, 0, 0)) as Color).a > 0.0:
			face_col = sk["tile"]
			top_col = (sk["tile"] as Color).lightened(0.06)
		if float(sk.get("rise", -1.0)) > 0.0:
			rise = float(sk["rise"])
	elif style == "shops":
		face_col = PLAZA_BRICK
	elif style == "glass" or style == "canopy_glass":
		# M2's exits (Street View 2015-2021): a low dark granite upstand, dark granite inside, a
		# frameless glass balustrade on it (or the coloured glass canopy, `_sunk_glass_canopy`).
		rise = 0.3
		face_col = M2_GRANITE
		top_col = M2_GRANITE.lightened(0.1)
	# A well's own inner walls (SUNKEN `tile`: Metro Centrum's pink marble, Politechnika's rough
	# stone); the parapet's street side stays `face_col`.
	var inner_col := face_col
	if not sawa and style != "ramp" and (sk.get("tile", Color(0, 0, 0, 0)) as Color).a > 0.0:
		inner_col = sk["tile"]
	var run := 0.0
	# A stair's band lies over the square's where they meet: 0.1 m higher (no flicker).
	var band_lift := 0.0 if (sk["a"] as Vector2).distance_to(sk["b"]) < 0.1 else 0.1
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 0.05:
			continue
		var d := (b - a) / length
		var out := Vector2(d.y, -d.x)
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.1, ring):
			out = -out
		# Open where the ground past the edge is another ring's at this floor.
		var mid := (a + b) * 0.5
		var past: float = map.sunk_floor(mid.x + out.x * 0.8, mid.y + out.y * 0.8)
		if past < INF and absf(past - map.sunk_level(sk, mid)) < 0.8:
			continue
		var n := maxi(1, ceili(length / 2.0))
		for k in n:
			var p0 := a + d * (length * k / n)
			var p1 := a + d * (length * (k + 1) / n)
			var f0: float = map.sunk_level(sk, p0)
			var f1: float = map.sunk_level(sk, p1)
			# `rim`: the street's height where the 10 m grid's pit dips under it (the car park ramp).
			var u0 := maxf(_sunk_upper(p0, out), float(sk.get("rim", -INF)))
			var u1 := maxf(_sunk_upper(p1, out), float(sk.get("rim", -INF)))
			if u0 - f0 < 0.35 and u1 - f1 < 0.35:
				# A stair's top: level with the street, open to walkers; a metro well's mouth keeps
				# the car out (an unseen 1.2 m wall on it: no car fits down a station's stair). Rondo
				# Dmowskiego's twelve wells too (PT-78, Autopilot 2026-12-02: the car drove down well
				# 1's open mouth and stalled on the stair).
				var key := str(sk["key"])
				if key.begins_with("mw_") or key.begins_with("rondo_w"):
					map._solid(&"landmark", [Vector3(p0.x, u0 - 0.5, p0.y), Vector3(p1.x, u1 - 0.5, p1.y), Vector3(p1.x, u1 + 1.2, p1.y),
							Vector3(p0.x, u0 - 0.5, p0.y), Vector3(p1.x, u1 + 1.2, p1.y), Vector3(p0.x, u0 + 1.2, p0.y)], _r2)
				continue
			var t0 := u0 + rise
			var t1 := u1 + rise
			var nin := Vector3(-out.x, 0.0, -out.y)
			var nout := Vector3(out.x, 0.0, out.y)
			var q0 := p0 + out * 0.3
			var q1 := p1 + out * 0.3
			# The retaining face (the square's side), the coping on top and its street face; by the
			# Rotunda a living green wall, patchy in three greens.
			_mode = M_STONE
			var fc := inner_col
			if planted:
				fc = ROT_GREEN_WALL[(i * 3 + k) % ROT_GREEN_WALL.size()]
			_quad(Vector3(p0.x, f0 - 0.3, p0.y), Vector3(p1.x, f1 - 0.3, p1.y), Vector3(p1.x, t1, p1.y), Vector3(p0.x, t0, p0.y),
					nin, fc)
			# The plaza's shops: a band of glass fronts along the foot of every wall but the one to
			# the station (south), lit warm bay by bay at night, a little proud of the brick.
			if style == "shops" and out.y < 0.5 and minf(t0 - f0, t1 - f1) > PLAZA_SHOP_H + 0.5:
				var s0 := p0 - out * 0.06
				var s1 := p1 - out * 0.06
				var w := p0.distance_to(p1)
				_mode = M_PAVILION
				_quad(Vector3(s0.x, f0, s0.y), Vector3(s1.x, f1, s1.y), Vector3(s1.x, f1 + PLAZA_SHOP_H, s1.y),
						Vector3(s0.x, f0 + PLAZA_SHOP_H, s0.y), nin, PLAZA_SHOP, Vector2(run, 0.0), Vector2(run + w, 0.0),
						Vector2(run + w, PLAZA_SHOP_H), Vector2(run, PLAZA_SHOP_H), PLAZA_SHOP_H)
				run += w
				_mode = M_STONE
			var along := func(v: Vector2) -> float:
				return lerpf(t0, t1, clampf((v - p0).dot(d) / maxf(p0.distance_to(p1), 0.01), 0.0, 1.0))
			_sunk_top(PackedVector2Array([p0, p1, q1, q0]), along, top_col)
			var g0: float = map._grid_height(q0.x, q0.y)
			var g1: float = map._grid_height(q1.x, q1.y)
			_quad(Vector3(q0.x, minf(t0, g0 + 0.05), q0.y), Vector3(q1.x, minf(t1, g1 + 0.05), q1.y),
					Vector3(q1.x, t1, q1.y), Vector3(q0.x, t0, q0.y), nout, face_col.darkened(0.05))
			# The band over the street side's sunken ground: paving (planting by the Rotunda).
			var on_grid := func(v: Vector2) -> float:
				return map._grid_height(v.x, v.y) + 0.05 + band_lift
			# By the Rotunda the first 1.3 m are the planters' planting, the rest paving.
			var split := 1.3 if planted else 0.3
			if planted:
				_sunk_top(PackedVector2Array([q0, q1, p1 + out * split, p0 + out * split]), on_grid, SUNK_PLANTER)
			_sunk_top(PackedVector2Array([p0 + out * split, p1 + out * split, p1 + out * band, p0 + out * band]), on_grid, SUNK_COPING)
			# The railing: a post every piece and a top rail at 1.05 m, thin two-sided bands.
			var w0 := p0 + out * 0.12
			var w1 := p1 + out * 0.12
			if style == "rail" or style == "shops":
				_sunk_band(w0, w1, t0 + 0.99, t1 + 0.99, 0.07, nout)
				_sunk_band(w0 + d * 0.02, w0 + d * 0.08, t0, t0, 0.99, nout)
			elif style == "glass":
				_sunk_glass(w0, w1, t0, t1, nout)
			# The Sawa parapet stops the car up to its coping. Most other wells also
			# have a rail or a taller collision guard above the coping.
			var over := 1.6 if style in ["rail", "shops", "glass", "canopy_glass"] else (0.0 if sawa else 0.6)
			map._solid(&"landmark", [Vector3(p0.x, f0 - 0.5, p0.y), Vector3(p1.x, f1 - 0.5, p1.y), Vector3(p1.x, t1 + over, p1.y),
					Vector3(p0.x, f0 - 0.5, p0.y), Vector3(p1.x, t1 + over, p1.y), Vector3(p0.x, t0 + over, p0.y)], _r2)


## A frameless glass balustrade on a well's upstand from w0 to w1 (tops t0, t1): one pane 0.85 m
## tall, a slim steel cap on it, both faces.
func _sunk_glass(w0: Vector2, w1: Vector2, t0: float, t1: float, n: Vector3) -> void:
	_mode = M_STONE
	var a := Vector3(w0.x, t0, w0.y)
	var b := Vector3(w1.x, t1, w1.y)
	var up := Vector3(0.0, 0.85, 0.0)
	_quad(a, b, b + up, a + up, n, M2_GLASS)
	_quad(b, a, a + up, b + up, -n, M2_GLASS)
	_quad(a + up, b + up, b + up + Vector3(0.0, 0.05, 0.0), a + up + Vector3(0.0, 0.05, 0.0), n, M2_STEEL)
	_quad(b + up, a + up, a + up + Vector3(0.0, 0.05, 0.0), b + up + Vector3(0.0, 0.05, 0.0), -n, M2_STEEL)


## A flat top over plan polygon `poly`, less what this build already covered (neighbouring edges'
## coping and bands overlap at the corners and would flicker), each corner at `height`(corner).
func _sunk_top(poly: PackedVector2Array, height: Callable, col: Color) -> void:
	var parts: Array[PackedVector2Array] = [poly]
	for done: PackedVector2Array in _sunk_done:
		var left: Array[PackedVector2Array] = []
		for part in parts:
			for q in Geometry2D.clip_polygons(part, done):
				if not Geometry2D.is_polygon_clockwise(q) or q.size() < 3:
					left.append(q)
		parts = left
	_sunk_done.append(poly)
	_mode = M_STONE
	for part in parts:
		var idx := Geometry2D.triangulate_polygon(part)
		for t in range(0, idx.size() - 2, 3):
			var a := part[idx[t]]
			var b := part[idx[t + 1]]
			var c := part[idx[t + 2]]
			var pa := Vector3(a.x, float(height.call(a)), a.y)
			var pb := Vector3(b.x, float(height.call(b)), b.y)
			var pc := Vector3(c.x, float(height.call(c)), c.y)
			if (pb - pa).cross(pc - pa).length() < 0.001:
				continue  # a clipped sliver
			_tri(pa, pb, pc, Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A thin vertical band from a to b (plan), bottom y0/y1 at each end, `h` tall, both faces dark steel.
func _sunk_band(a: Vector2, b: Vector2, y0: float, y1: float, h: float, n: Vector3) -> void:
	_mode = M_STONE
	var pa := Vector3(a.x, y0, a.y)
	var pb := Vector3(b.x, y1, b.y)
	var up := Vector3(0.0, h, 0.0)
	_quad(pa, pb, pb + up, pa + up, n, SUNK_RAIL)
	_quad(pb, pa, pa + up, pb + up, -n, SUNK_RAIL)


## The Rotunda's stair for crowds.gd: [[seat point, yaw, tread], ...] on its treads, a row on
## every second tread across the steps east of the walking side (1.9 m along the west wall stays
## free), people facing down the stair to the plaza; `n` the tread count `_sunk_treads` lays
## (tread k's top is lerp(ha, hb, k / n)) and the stair's key, so the sitters take those heights.
static func rotunda_steps_plan(e: Dictionary) -> Dictionary:
	if e.is_empty():
		return {"seats": [], "centre": Vector2.ZERO, "stair": "", "n": 1}
	var ring := PackedVector2Array(e["ring"])
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var length := a.distance_to(b)
	var d := (b - a) / length
	var side := Vector2(-d.y, d.x)
	var yaw := atan2(-d.x, -d.y)
	var n := maxi(3, roundi(float(e.get("drop", 3.6)) / 0.16))
	var tread := length / n
	var seats: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 1966
	for k in range(2, n - 1, 2):
		var s := (k + 0.55) * tread
		var lo := INF
		var hi := -INF
		var strip := PackedVector2Array([a + d * (s - 0.1) - side * 40.0, a + d * (s + 0.1) - side * 40.0,
				a + d * (s + 0.1) + side * 40.0, a + d * (s - 0.1) + side * 40.0])
		for poly in Geometry2D.intersect_polygons(strip, ring):
			for q in poly:
				lo = minf(lo, (q - a).dot(side))
				hi = maxf(hi, (q - a).dot(side))
		var x := lo + 1.9 + rng.randf_range(0.0, 0.4)
		while x < hi - 0.45:
			var p := a + d * s + side * (x + rng.randf_range(-0.1, 0.1))
			seats.append([p, yaw + rng.randf_range(-0.35, 0.35), k])
			x += rng.randf_range(0.7, 1.1)
	return {"seats": seats, "centre": (a + b) * 0.5, "stair": str(e["key"]), "n": n}

# --- from landmarks/churches.gd ---------------------------------------------------------------------

## The rest of the Sisters of Our Lady of Mercy's convent round St Faustina's shrine (Zgromadzenie
## Sióstr Matki Bożej Miłosierdzia, Żytnia 3/9, Wola): the house on the street east of the church
## (OSM 4468), the long wing that runs north from it (4469) and the house north of the church
## (10477), unnamed `religious` buildings. Their roofs are irregular (hips and gables at several
## heights), so the mass stays GUGiK's LoD2 in a skin: white plaster like the church's (photos of
## the shrine, refs/churches/faustina_zytnia, and two Mapillary photos on Żytnia, reference only,
## never shipped) under the church's grey roofs. The church is `church_miloserdzie`, the brick range
## on the street `church_siostry_milosierdzia_zytnia`. Spec docs/landmarks/specs/faustyna_klasztor.md.
const FKL_AT := [Vector2(-2735.0, -713.0), Vector2(-2718.0, -700.0), Vector2(-2760.0, -658.0)]  ## one point inside each outline


const FKL_WALL := Color("#ece9e2")      ## white plaster (the shrine's, photos)


const FKL_ROOF := Color("#606366")      ## grey sheet roofs (the church's, photos)


## The two houses of the Sisters of Charity's grounds north of their convent on Tamka, by Zaułek Ku
## Szarytkom (OSM 2380, the tall one with a steep gable roof, and 2379, the low one east of it;
## unnamed `religious` buildings). No photo shows them: the street photos near them look along Tamka,
## and the convent's Commons photos (refs/churches/szarytki_tamka, reference only, never shipped)
## show the ranges round the courtyard. Provisional: the mass stays GUGiK's LoD2 in the convent's
## white plaster and green copper (`szarytki`'s skin), until a photo of them turns up. Spec
## docs/landmarks/specs/szarytki_zaulek.md.
const SZZ_AT := [Vector2(66.0, -262.0), Vector2(100.0, -278.0)]  ## one point inside each outline


## Dom Parafialny im. Prymasa Tysiąclecia, St Barbara's parish house on Świętej Barbary (OSM
## building 1525, the only named one of these blocks): a pale yellow plastered house along the
## street's west side, its back block taller. Its outline is ragged (18 corners) and its LoD2 has
## two heights, so the mass stays GUGiK's LoD2 in a skin: yellow plaster from three Mapillary
## photos along Świętej Barbary (2020, refs/churches/dom_parafialny_barbara, reference only, never
## shipped), which show it only at a slant behind trees, under a grey roof (a default). Spec
## docs/landmarks/specs/dom_parafialny_barbara.md.
const DPB_AT := Vector2(-1166.0, 740.0)      ## inside the outline


const DPB_WALL := Color("#e6d49e")           ## pale yellow plaster (photos)


const DPB_ROOF := Color("#6c6a66")           ## grey roof, a default


## Dom przy kościele Świętej Trójcy na Solcu (Holy Trinity parish's house, Powiśle): OSM building 1000,
## `religious`, beside Holy Trinity on Solec, Powiśle. Its mass stays the map's block in a skin in the colours of
## Holy Trinity church on Solec (`church_trojca_praga`, SL_*): no open photo within 45 m, so it is provisional.
## Spec docs/landmarks/specs/solec_dom.md.
const SLD_AT := Vector2(1079.7, 297.8)


const SLD_WALL := Color("#e2d6bc")


const SLD_ROOF := Color("#63696e")


## Dom zakonny Księży Misjonarzy (the back wing of the Missionaries' house, Krakowskie Przedmieście): OSM building 5803,
## `monastery`, behind the Missionaries' house by Holy Cross, Krakowskie Przedmieście. Its mass stays the map's block in a skin in the colours of
## the Missionaries' house (`kp_misjonarze_dom`). The aerial view shows green-grey sheet metal on this separate range.
## Spec docs/landmarks/specs/misjonarze_tyl.md.
const MST_AT := Vector2(-519.4, -546.9)


const MST_WALL := Color("#d7c08a")


const MST_ROOF := Color("#77847a")


## Plebania parafii Narodzenia NMP (the presbytery of the Nativity church on Leszno, Wola): OSM building 10100,
## `presbytery`, behind the Nativity church on Leszno, Wola. Its mass stays the map's block in a skin in the colours of
## the Nativity of the Virgin Mary church on Leszno (`church_narodzenia`, NR_*): one Mapillary photo within 45 m faces it at a steep slant from 42 m (2022), too far and too slanted to read, so it is provisional.
## Spec docs/landmarks/specs/plebania_leszno.md.
const PLS_AT := Vector2(-1991.4, -975.4)


const PLS_WALL := Color("#d49885")


const PLS_ROOF := Color("#a3553f")


## The low house east of the Franciscan Sisters of the Family of Mary's convent (OSM building 10482,
## `religious`, unnamed, Wola), at the street corner beside the long banded house
## (`church_rodziny_maryi`, RM_*). Its mass stays the map's block in a skin: the convent's warm peach
## plaster (RM_WALL) under green copper, from Mapillary photos along the street (2020-2021,
## refs/churches/religious_10482, reference only, never shipped), which show a low pavilion with a
## green hipped roof behind the iron railings and gate pavilions. Spec
## docs/landmarks/specs/rodziny_maryi_pawilon.md.
const RMP_AT := Vector2(-2595.0, -765.0)


const RMP_WALL := Color("#e6c2a2")


const RMP_ROOF := Color("#7f9e86")


## The parish house of Our Lady of Częstochowa on Zagórna (OSM building 2197, `presbytery`,
## unnamed, Powiśle): the block joined to the back of the 1960s church (`church_czestochowska`, MC_*).
## Its mass stays the map's block in a skin: the church's grey render (MC_WALL) from two Mapillary
## photos at its south-west corner (2026, refs/churches/plebania_2197, reference only, never shipped),
## which show the grey wall with gold window frames, the gilt Mass-times cross and the stair down;
## the roof is a grey default. Spec docs/landmarks/specs/plebania_zagorna.md.
const PZG_AT := Vector2(1145.0, 846.0)


const PZG_WALL := Color("#c8c5be")


const PZG_ROOF := Color("#6c6a66")


## The Pallottine fathers' house on Skaryszewska (OSM building 3049, `monastery`, unnamed, Praga):
## the tall block at the north corner of the Christ the King church's plot (`church_chrystusa_krola`,
## CK_*). Its mass stays the map's block (17.5 m) in a skin in the parish wings' plaster and grey roof
## (CK_WING, CK_TILE). No open photo faces it (one Mapillary photo within 45 m, looking away), so
## it is provisional. Spec docs/landmarks/specs/pallotyni_dom.md.
const PDM_AT := Vector2(1745.0, -1650.0)


const PDM_WALL := Color("#e6dcc4")


const PDM_ROOF := Color("#8a8a84")


## The presbytery of Christ the King on Skaryszewska (Plebania, OSM building 6054, Praga, the
## Pallottines' parish): a low house at the west corner of the church's block (`church_chrystusa_krola`,
## CK_*), beside the cream chapel on the street. Its mass stays the map's block in a skin in the parish
## wings' plaster and grey roof (CK_WING, CK_TILE), from eight Mapillary photos along Skaryszewska
## (2026, refs/churches/plebania_6054, reference only, never shipped), which show the chapel's front
## and the iron fence and gate beside it; the house itself stands behind the fence. Spec
## docs/landmarks/specs/plebania_pallotynow.md.
const PPL_AT := Vector2(1709.0, -1676.0)


const PPL_WALL := Color("#e6dcc4")


const PPL_ROOF := Color("#8a8a84")


## The presbytery of Our Lady of Victory (Plebania, OSM building 394, Praga, 43 m from the church):
## a two-storey house behind iron railings on a stone wall. Its mass stays the map's block in a skin:
## cream plaster from two Mapillary photos down the street (2015, refs/churches/plebania_394,
## reference only, never shipped), which show its end wall over the railings and trees; the roof is
## a grey default. Spec docs/landmarks/specs/plebania_zwycieskiej.md.
const PZW_AT := Vector2(1928.0, -1366.0)


const PZW_WALL := Color("#e6d9b5")


const PZW_ROOF := Color("#6c6a66")


const SZT_WALL := Color("#e9e7e0")           ## white plaster (photos 01, 03, 11)


const SZT_ROOF := Color("#7c9171")           ## dull green copper (photos 01, 02)


## The Seventh-day Adventist church on Foksal 8 (Kościół Adwentystów Dnia Siódmego; the hall is
## inside a four-storey pale yellow house set back behind a front garden and a fence): the mass
## stays GUGiK's LoD2 (OSM building 5399, unnamed) in its yellow plaster; the street front's
## arched gate at its west end, the two iron balconies at its east end and the white band where
## the church's name runs over the ground floor are ours. From F's 5 Commons photos
## (refs/churches/adwentysci_foksal, reference only, never shipped). Spec
## docs/landmarks/specs/adwentysci.md.
## Frame: origin at the front's east corner, u to the west along Foksal, +v out of the front.
const ADW_AT := Vector2(-82.0, -48.0)        ## inside the outline


## The Elizabethan sisters' provincial house (Dom Prowincjalny Sióstr Elżbietanek, OSM building
## named so, in the block between Piekarska, Piwna and Podwale, behind St Martin's): a two-storey
## range along the Podwale gardens with a taller block at its west end and a rounded east end
## (read as the chapel's apse, a default). No photo shows it (F's 12 Commons photos of Piekarska
## show the street fronts in front of it, not this range), so the colours are defaults, parked in
## docs/QUESTIONS.md. The mass stays GUGiK's LoD2 (eaves about 8.5 m, ridge 11, the west block
## 14) in its skin; LoD2 has nothing over the rounded end, so that is ours: a half drum to the
## eaves under a half cone. Spec docs/landmarks/specs/elzbietanki.md.
const ELZ_AT := Vector2(-830.0, -1578.0)     ## inside the outline (the main range)


const ELZ_WALL := Color("#e2cfa6")           ## pale ochre plaster (a default, the Old Town's tone)


const ELZ_ROOF := Color("#a4553f")           ## red tiles (a default, as the Old Town's roofs)


const ANNA_IRON := Color("#2a2b2c")


const TERESY_BRICK := Color("#e4dbb8")      # the plaster (the name is from the first model)


const FL_BRICK := Color("#7a493d")

# --- from landmarks/fronts.gd -----------------------------------------------------------------------

## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the kept skins (SKINS), the
## street blocks with modelled fronts, the photo fronts and the single houses' fronts. Moved as it
## was from the one big file. landmarks.gd is the class the game makes; every file of
## game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd, then the areas
## in the order of landmarks.gd's `extends` chain), so code here may use this file, common.gd and
## the facade kit, never another area: a helper two areas need goes to common.gd.
# --- the low-rise landmarks (the landmarks loop) -----------------------------------------------
## Plain LoD2 houses that need a paint of their own, not a landmark's skin (a skin covers a whole LoD2
## run, these are single houses inside one): `ring` the house's plan, `roof` the colour of its roof
## faces (red tile, or silver zinc), `wall` (optional) the colour of its walls. F's Krakowskie above
## check, 2026-12-13, against 3D Tiles. map_builder.gd `_paint_zones`.
const PAINT_ZONES := [
	# The slate-blue house beside the Jezuicka passage, retained as a mapped building.
	{"roof": "#b5553c", "wall": "#7f8dab", "ring": [Vector2(-683.7, -1715.6), Vector2(-686.1, -1713.8),
		Vector2(-687.3, -1715.6), Vector2(-688.6, -1717.5), Vector2(-686.0, -1719.2), Vector2(-684.9, -1717.5),
		Vector2(-684.2, -1716.4)]},
	# the courtyard block behind Pałac Wesslów: it was dark navy; cream walls, silver pitched roofs
	{"roof": "#a9b3bf", "wall": "#e6dcc2", "ring": [Vector2(-787.8, -1048.7), Vector2(-785.4, -1050.1), Vector2(-772.8, -1053.9),
		Vector2(-775.1, -1056.3), Vector2(-782.1, -1078.2), Vector2(-769.7, -1081.7), Vector2(-762.8, -1059.8),
		Vector2(-760.0, -1058.2), Vector2(-742.8, -1063.5), Vector2(-741.3, -1066.5), Vector2(-748.3, -1089.3),
		Vector2(-736.0, -1093.4), Vector2(-729.2, -1070.6), Vector2(-729.2, -1068.0), Vector2(-714.4, -1072.5),
		Vector2(-709.6, -1057.1), Vector2(-737.7, -1048.9), Vector2(-755.2, -1042.7), Vector2(-778.0, -1036.3),
		Vector2(-783.0, -1033.9), Vector2(-784.6, -1037.8)]},
	# the long ranges south of it: red tile, cream-ochre walls
	{"roof": "#b5553c", "wall": "#e2d3a8", "ring": [Vector2(-725.5, -1185.2), Vector2(-714.1, -1147.2), Vector2(-707.7, -1121.7),
		Vector2(-701.6, -1106.0), Vector2(-736.0, -1093.4), Vector2(-769.0, -1081.1), Vector2(-774.1, -1086.1),
		Vector2(-718.1, -1105.4), Vector2(-720.4, -1111.6), Vector2(-776.0, -1092.9), Vector2(-780.0, -1105.0),
		Vector2(-717.7, -1126.6), Vector2(-726.3, -1167.7), Vector2(-735.4, -1178.0)]},
	{"roof": "#b5553c", "wall": "#e0d2ac", "ring": [Vector2(-731.9, -1156.3), Vector2(-780.7, -1127.4), Vector2(-787.1, -1137.8),
		Vector2(-738.0, -1167.0)]},
	# The tenements of ul. Sienna by Rondo ONZ: cream plaster under silver and green tin (3D Tiles, 2026-12-24)
	{"roof": "#a7adb3", "wall": "#e2dac6", "ring": [Vector2(-1630.6, 275.4), Vector2(-1599.6, 263.7), Vector2(-1582.8, 257.8),
		Vector2(-1578.6, 271.4), Vector2(-1574.6, 298.0), Vector2(-1574.6, 308.8), Vector2(-1583.7, 312.3), Vector2(-1591.2, 309.4), Vector2(-1615.4, 317.8)]},
	{"roof": "#8aa48c", "wall": "#e2d6ba", "ring": [Vector2(-1583.0, 257.8), Vector2(-1542.0, 242.7), Vector2(-1524.6, 292.6),
		Vector2(-1532.7, 295.7), Vector2(-1548.2, 301.2), Vector2(-1555.4, 303.0), Vector2(-1575.0, 292.0), Vector2(-1578.4, 271.4)]},
	# the school on ul. Grzybowska behind Atrium: cream, not orange
	{"roof": "#8d8a85", "wall": "#d6cab0", "ring": [Vector2(-1994.2, -122.2), Vector2(-1964.4, -144.6), Vector2(-1960.8, -142.7),
		Vector2(-1944.7, -119.4), Vector2(-1940.2, -101.8), Vector2(-1958.7, -96.8), Vector2(-1966.7, -84.9), Vector2(-1982.6, -80.4)]},
	# the white block with green roofs west of the POLIN museum's lawn, by Mila 6 (its reel's frame, 2026-12-24)
	{"roof": "#7c8d86", "wall": "#ecebe8", "ring": [Vector2(-2512.0, -1772.0), Vector2(-2475.0, -1790.0),
		Vector2(-2465.0, -1787.0), Vector2(-2459.0, -1776.0), Vector2(-2453.8, -1766.2), Vector2(-2456.8, -1755.8),
		Vector2(-2479.0, -1744.0), Vector2(-2490.8, -1737.8), Vector2(-2506.8, -1743.8), Vector2(-2515.6, -1761.2)]},
	# Mila 6 itself: white walls, set-back terraces and dark felt roofs
	{"roof": "#66666a", "wall": "#ecebe8", "ring": [Vector2(-2429.7, -1772.4), Vector2(-2440.0, -1791.5),
		Vector2(-2404.2, -1810.8), Vector2(-2394.1, -1792.0), Vector2(-2420.4, -1777.5)]},
	# Plac Zamkowy's frame (2026-12-24, 3D view): the house beside St Anne's nave, the one north of Kozia's
	# tiled row, the white block at the frame's left edge
	{"roof": "#8f9ca6", "wall": "#ecd9c6", "ring": [Vector2(-672.0, -1396.0), Vector2(-636.0, -1396.0), Vector2(-636.0, -1324.0), Vector2(-672.0, -1324.0)]},
	{"roof": "#c1573c", "wall": "#eed2ae", "ring": [Vector2(-784.0, -1338.0), Vector2(-755.8, -1338.0), Vector2(-755.8, -1316.2), Vector2(-784.0, -1312.0)]},
	{"roof": "#d9d6cc", "wall": "#eeeae0", "ring": [Vector2(-806.0, -1170.0), Vector2(-779.6, -1170.0), Vector2(-779.6, -1140.0), Vector2(-806.0, -1140.0)]},
	# The big block south of upper Bednarska (Mariensztat's frame, 2026-12-26, 3D view): white walls under near-black roofs
	{"roof": "#4a484e", "wall": "#ece7dc", "ring": [Vector2(-556.5, -1208.0), Vector2(-492.0, -1208.0), Vector2(-492.0, -1135.0), Vector2(-556.5, -1135.0)]},
]


func paint_zones() -> Array:
	return PAINT_ZONES


## The Aleje offices' wall colours also supply their far skyline proxies.
const ALEJE_OFFICE_WALLS := {
	"wolf_marszalkowska": Color("#5f6b78"),
	"pko_marszalkowska": Color("#c5c6c2"),
}

const SKINS := [
	# The outline takes the opera's LoD2 run and attached parts. The four pedestal parts and
	# two figures on the square stand outside the outline, at these two groups of centroids.
	{"key": "teatr", "osm": "Teatr Wielki", "model": true, "mode": M_STONE, "wall": "#e9e3d3", "roof": "#55585c",
			"runs": [[-996.6, -1067.6], [-909.9, -1128.25]]},
	# F's look check (2026-11-03): LoD2's steep roof slopes in the roof's tile (`steep`), and its
	# walls on the river side of the courtyard in the Vistula front's cream (`pale`), not salmon.
	# The Royal Castle is one model, whole (F, 2026-11-26, pass 3: old_town.gd `_build_zamek`): no LoD2 is left.
	{"key": "zamek", "osm": "Zamek Królewski", "model": true, "mode": M_MONUMENT, "wall": ZAMEK_WALL, "roof": ZAMEK_ROOF},
	{"key": "palac_pod_blacha", "osm": "Pałac Pod Blachą", "model": true, "mode": M_STONE,
			"wall": BLACHA_WALL, "roof": BLACHA_COPPER, "run": [-551.15, -1462.96]},
	{"key": "biblioteka_krolewska", "osm": "Biblioteka Królewska", "model": true, "mode": M_STONE,
			"wall": BLACHA_WALL, "roof": BIBLIOTEKA_ROOF},
	# Only the Dean’s House, tenements, café ranges and east lane wings. The two
	# extra points cover the raised bridge and the café joint’s offset LoD2 centre.
	{"key": "plac_zamkowy_north", "osm": "Dwór Dziekana Kapituły", "model": true,
			"at": [Vector2(-715.0, -1598.0), Vector2(-701.5, -1584.9), Vector2(-670.2, -1594.4),
				Vector2(-660.7, -1609.4), Vector2(-682.0, -1582.0), Vector2(-659.8, -1618.4),
				Vector2(-646.5, -1635.1), Vector2(-663.0, -1655.0), Vector2(-646.3, -1662.3),
				Vector2(-665.9, -1644.0), Vector2(-660.1, -1647.5)],
			"runs": [[-681.97, -1584.56], [-668.18, -1642.77]],
			"mode": M_STONE, "wall": "#c6bcaa", "roof": "#b46247"},
	# The cathedral's roof is green copper (2026-11-14, photo and orthophoto); LoD2 draws it steeper than
	# the default 0.7, so `steep` 0.3 keeps its slopes in the roof colour, not the brick.
	# Floodlit at night like the real one (F, 2026-11-26; M_GOTHIC_LIT).
	{"key": "archikatedra", "osm": "Archikatedra pw. Świętego Jana Chrzciciela", "mode": M_GOTHIC_LIT, "wall": "#bf7259", "roof": "#86a391",
			"steep": 0.3},
	# The Jesuit church (F's Old Town trailer pass, 2026-11-08): LoD2 draws the church with its tower
	# over 55 m, so the bake gave it the office towers' blue glass. Salmon plaster with white
	# pilasters on Świętojańska and the brick tower above the roofs (Mapillary photos, refs/oldtown_jezuici2).
	{"key": "jezuici", "osm": "Sanktuarium Matki Bożej Łaskawej", "model": true, "mode": M_MONUMENT, "wall": "#dd8f82", "roof": "#a85a4a"},
	# St Anne's is a model now, whole (F, 2026-11-26): the church and, by `runs`, the bell tower's two
	# OSM blocks (the square and the octagon on it, both centred there).
	{"key": "sw_anna", "osm": "Kościół pw. Świętej Anny", "model": true, "runs": [[-689.2, -1379.6]], "mode": M_MONUMENT,
			"wall": "#e6dcc4", "roof": "#6f9f8a"},
	{"key": "sw_krzyz", "osm": "Kościół pw. Świętego Krzyża", "model": true, "mode": M_MONUMENT, "wall": "#ebe4d2", "roof": "#6fa892"},
	{"key": "wszystkich", "osm": "Kościół Wszystkich Świętych", "model": true, "mode": M_MONUMENT, "wall": "#c6b186", "roof": "#96b8a4"},
	{"key": "wizytki", "osm": "Kościół Wizytek", "model": true, "mode": M_MONUMENT, "wall": "#ecdfc0", "roof": "#6d8f7f"},
	{"key": "karmelici", "osm": "Kościół Wniebowzięcia Najświętszej Maryi Panny i świętego Józefa Oblubieńca", "model": true, "mode": M_MONUMENT, "wall": "#d9cba6", "roof": "#6b9e8a"},
	{"key": "mikulski55", "osm": "Kamienica Mikulskiego przy Nowym Świecie 55", "model": true, "mode": M_MONUMENT, "wall": "#e3c9a2", "roof": "#6d625a"},
	{"key": "mikulski53", "osm": "Kamienica Mikulskiego przy Nowym Świecie 53", "model": true, "mode": M_MONUMENT, "wall": "#d8cfb6", "roof": "#6d625a"},
	{"key": "burger", "osm": "Kamienica Bürgera", "model": true, "mode": M_MONUMENT, "wall": "#e8d7a8", "roof": "#6f655d"},
	{"key": "jasinski", "osm": "Kamienica Jasińskiego", "model": true, "mode": M_MONUMENT, "wall": "#e5b9a0", "roof": "#6b6059"},
	# The LoD2 run for the whole U is centred in the open court, outside the mapped walls. A map-space
	# point: re-check it after a LoD2 re-bake (the court must show grass, no LoD2 mass, in a city shot).
	{"key": "potocki", "osm": "Pałac Potockich", "model": true, "run": [-669.55, -944.90],
			"mode": M_MONUMENT, "wall": "#ede8dc", "roof": "#d0643a"},
	{"key": "bristol", "osm": "Hotel Bristol", "mode": M_MONUMENT, "wall": "#e9e1c8", "roof": "#a9adb0", "model": true},
	# Plac Bankowy (2026-12-15): Corazzi's west palace ensemble rebuilt as full L3 models
	# (docs/landmarks/specs/bankowy.md): ratusz + wojewodzki replace merged LoD2[3100] (run),
	# gielda replaces LoD2[3646]. Wojewodzki has a dark grey sheet roof, ratusz and gielda green copper.
	{"key": "ratusz", "osm": "Urząd Miasta Stołecznego Warszawy", "model": true, "run": [-1556.2, -987.8],
			"mode": M_MONUMENT, "wall": "#e6d8b8", "roof": "#74a08d"},
	{"key": "wojewodzki", "osm": "Mazowiecki Urząd Wojewódzki", "model": true,
			"mode": M_MONUMENT, "wall": "#e6d8b8", "roof": "#565c62"},
	{"key": "gielda", "osm": "Gmach Giełdy i Banku Polskiego", "model": true, "run": [-1494.35, -892.80],
			"mode": M_MONUMENT, "wall": "#e6d8b8", "roof": "#74a08d"},
	{"key": "arsenal", "osm": "Arsenał", "mode": M_MONUMENT, "wall": "#e8dfc6", "roof": "#8b5a44"},
	{"key": "mniszchow", "osm": "Pałac Mniszchów", "model": true, "wall": "#ded9c9", "roof": "#c45c39"},
	# "Dom Bankowy Landaua" (key landau) had no building of its own: its outline holds the unnamed east block,
	# which is now the bankowy_east site (old_town.gd, 2026-12-16), so that row is gone.
	{"key": "kazimierzowski", "osm": "Pałac Kazimierzowski", "mode": M_MONUMENT, "wall": "#e2c77a", "roof": "#b5503a"},
	# The University's campus (F's photos, 2026-11-15, docs/landmarks/specs/uw_kampus.md): the
	# buildings in their real plaster under their real roofs; the Old Library's and Pałac Uruskich's
	# fronts are models (old_town.gd _build_stara_buw, _build_uruski). OSM names them by faculty.
	# LoD2 draws Uruski, the Tyszkiewicz palace and its annex as one model, centred outside Uruski's
	# outline (`run`): the three take the cream (the Tyszkiewicz palace is pale stone, close enough)
	# and the green copper roof F's photos 8047 and 8049 show behind Uruski's sculpture group.
	{"key": "uruski", "osm": "Wydział Geografii i Studiów Regionalnych UW", "mode": M_MONUMENT, "wall": "#ebdcb6", "roof": "#86a897",
			"run": [-469.4, -712.7],
			# the Oficyna Pałacu Potockich (Archiwum UW) inside the same LoD2 run: red tile, not copper
			"roof_zones": [{"ring": [Vector2(-484.5, -757.5), Vector2(-465.7, -767.0), Vector2(-448.9, -775.5),
				Vector2(-446.1, -769.5), Vector2(-444.7, -766.5), Vector2(-451.8, -763.0), Vector2(-469.9, -753.9),
				Vector2(-480.4, -748.8), Vector2(-484.3, -746.8), Vector2(-488.2, -755.8), Vector2(-486.5, -756.6)],
				"roof": "#b5553c"}]},
	{"key": "uw_mineralogiczny", "osm": "Wydział Polonistyki UW", "mode": M_MONUMENT, "wall": "#e9dcc0", "roof": "#b5553c"},
	{"key": "auditorium_maximum", "osm": "Auditorium Maximum", "model": true, "mode": M_MONUMENT, "wall": "#f0f0eb", "roof": "#9da0a5"},
	{"key": "sejm", "osm": "Sejm RP", "mode": M_MONUMENT, "wall": "#e2e0d8", "roof": "#8d8f8c"},
	# The Mac photo reports (2026-11-02): the masses in their stone; the fronts are models.
	{"key": "filharmonia", "osm": "Filharmonia Narodowa", "mode": M_MONUMENT, "wall": "#e3ded2", "roof": "#8e9392"},
	{"key": "teatr_polski", "osm": "Teatr Polski", "mode": M_MONUMENT, "wall": "#e2ddcd", "roof": "#76a08c"},
	# Poczta Główna (the Mac photo report and F's look check, 2026-11-03): pale warm stone with a
	# pink cast (POCZTA_WALL); its
	# front, corner dome and glazed hall are the site's own model (_build_poczta).
	{"key": "poczta", "osm": "Poczta Główna", "mode": M_MONUMENT, "wall": "#ecd2c2", "roof": "#77706b"},
	# Politechnika's main building (F's photos, 2026-11-15, spec politechnika.md): cream plaster
	# over a grey zinc roof; the main hall's glass roof (`keep`) keeps LoD2's own colour; the
	# columned middle of the front on Plac Politechniki is the site's own model (_build_politechnika).
	{"key": "politechnika", "osm": "Gmach Główny PW", "mode": M_MONUMENT, "wall": "#ece6d8", "roof": "#8b9094",
			"keep": [Vector2(-958.0, 1459.0), Vector2(-914.0, 1459.0), Vector2(-914.0, 1508.0), Vector2(-958.0, 1508.0)]},
	# Miodowa's and Senatorska's palaces from F's photos (2026-11-07, docs/landmarks/specs/miodowa.md):
	# cream and pink plaster under tile-red roofs; Paca's roofs are green copper.
	{"key": "chodkiewicz", "osm": "Pałac Chodkiewiczów", "model": true, "wall": "#ebe6d6"},
	{"key": "arcybiskupi", "osm": "Pałac Arcybiskupi d. Pałac Borchów", "mode": M_MONUMENT, "wall": "#e8dcae", "roof": "#ad6446"},
	{"key": "paca", "osm": "Pałac Paca", "model": true, "wall": "#ece8dc"},
	{"key": "nobilium", "osm": "Collegium Nobilium", "mode": M_MONUMENT, "wall": "#e8dcc2", "roof": "#8c8f86"},

	# Saski Crescent and Senator from F's photos (2026-11-07, docs/landmarks/specs/saski.md): the
	# crescent's green-teal curtain wall (M_GLASS) and Senator's pale cladding with punched windows.
	{"key": "saski", "osm": "Saski Crescent", "hull": true, "mode": M_GLASS, "wall": "#5f948f", "roof": "#7d8589"},
	{"key": "senator", "osm": "Senator", "mode": M_SKIN + float(S_PUNCHED) / 16.0, "wall": "#dbd0bc", "roof": "#a3a7a8"},
	# The office pass from F's photos (2026-11-07, docs/landmarks/specs/offices.md): Brama Zachodnia's apricot
	# cladding.
	{"key": "brama_zach", "osm": "Brama Zachodnia", "hull": true, "mode": M_SKIN + float(S_PUNCHED) / 16.0, "wall": "#d9a27c", "roof": "#878d8f"},
	# Both Proximos and Wronia 31 are whole models since 2026-12-24 (landmarks/daszynski.gd).
	{"key": "proximo1", "osm": "Proximo I", "hull": true, "model": true, "photo_front": "b5886", "mode": M_GLASS, "wall": "#454b50", "roof": "#6d7377"},
	{"key": "proximo2", "osm": "Proximo II", "hull": true, "model": true, "mode": M_GLASS, "wall": "#454b50", "roof": "#596168"},
	# Towarowa 25: the tall office with the round glass end (at) and the low block in front (daszynski.gd, 2026-12-26).
	{"key": "towarowa25a", "at": [Vector2(-2861.0, 345.0)], "model": true, "mode": M_GLASS, "wall": "#dcdedd", "roof": "#8a7f7a"},
	{"key": "towarowa25", "at": [Vector2(-2834.0, 330.0)], "model": true, "mode": M_GLASS, "wall": "#cfcfca", "roof": "#625e5b"},
	{"key": "wronia31", "at": [Vector2(-2627.0, 193.0)], "model": true, "mode": M_GLASS, "wall": "#46535e", "roof": "#7a7b62"},
	# The white homes with balconies behind it (3D Tiles 2026-12-24): off-white plaster, sandy roofs.
	# Kaskada by Rondo ONZ: the whole model takes its street block's place.
	{"key": "kaskada_biuro", "osm": "Kaskada", "model": true, "mode": M_GLASS, "wall": "#b57f71", "roof": "#8f8c86"},
	{"key": "wronia_homes", "at": [Vector2(-2544.0, 153.0)], "hull": true, "mode": M_SKIN + float(S_PUNCHED) / 16.0, "wall": "#e6e5e0", "roof": "#9c9388"},
	# NBP's regional branch on Plac Powstańców from F's photos (2026-11-16, docs/landmarks/specs/nbp.md):
	# the whole building is the site's own model (_build_nbp), dark folded panels over a glass ground floor.
	{"key": "nbp", "osm": "NBP Oddział Okręgowy w Warszawie", "model": true, "mode": M_STONE, "wall": "#4d4446", "roof": "#6f7173"},
	# The low Warecka connector has a separate OSM centre and three separate LoD2 centres.
	{"key": "nbp_centrala", "osm": "Narodowy Bank Polski", "near": Vector2(-603.0, -177.0),
			"model": true, "mode": M_STONE, "wall": "#e3ddcc", "roof": "#c4c6c3",
			"runs": [[-593.1, -129.1], [-607.6, -123.95], [-589.15, -130.6], [-569.55, -134.8]]},
	# The ministry's whole model keeps the named outline as its replacement zone.
	{"key": "min_aktywow", "osm": "Ministerstwo Aktywów Państwowych", "model": true, "mode": M_STONE,
			"wall": "#c5bfb1", "roof": "#535760"},
	## The whole NIK headquarters takes the named Filtrowa 57 outline.
	{"key": "nik", "osm": "Najwyższa Izba Kontroli", "model": true, "mode": M_STONE, "wall": "#d5cbb7", "roof": "#777a7b"},
	{"key": "city_gate", "osm": "City Gate", "model": true, "mode": M_STONE, "wall": "#d8dedd", "roof": "#5c6063"},
	# Both the LoD2 bounds centre and the OSM vertex mean fall in the open court.
	{"key": "meridian", "osm": "Meridian", "model": true, "mode": M_STONE, "wall": "#c8beb0", "roof": "#938780",
			"runs": [[-2657.45, -305.6], [-2661.72, -298.11]]},
	{"key": "oxygen", "osm": "Oxygen", "model": true, "mode": M_STONE, "wall": "#a8a6a2", "roof": "#aaa49a"},
	{"key": "crown_square", "osm": "Crown Square", "model": true, "mode": M_STONE, "wall": "#54738a", "roof": "#72777a", "photo_front": "b4389"},
	{"key": "crown_tower", "osm": "Crown Tower", "model": true, "mode": M_STONE, "wall": "#527a7c", "roof": "#72777a", "photo_front": "b2770"},
	{"key": "crown_point", "osm": "Crown Point", "model": true, "mode": M_STONE, "wall": "#bcbab3", "roof": "#72777a", "photo_front": "b2776"},
	{"key": "wola_center", "osm": "Wola Center", "model": true, "mode": M_STONE, "wall": "#35414c", "roof": "#626956"},
	{"key": "atrium2", "osm": "Atrium 2", "model": true, "mode": M_STONE, "wall": "#e4e7e7", "roof": "#c5c9cd"},
	{"key": "mlt_west", "osm": "Mennica Legacy Tower Budynek Zachodni", "model": true, "mode": M_STONE,
			"wall": "#547582", "roof": "#7e845d"},
	{"key": "pereca", "osm": "Apartamenty Pereca", "model": true, "photo_front": "b5899",
			"run": [-1989, 67], "mode": M_STONE, "wall": "#e6e4df", "roof": "#8a7659"},
	{"key": "v_tower", "osm": "V Tower", "model": true, "mode": M_STONE, "wall": "#253b58", "roof": "#6a6d70"},
	# The named court outline registers the whole model and drops the GUGiK run.
	{"key": "sad_okregowy", "osm": "Sąd Okręgowy w Warszawie", "model": true,
			"mode": M_STONE, "wall": "#dcd6c9", "roof": "#7d7f8c"},
	# The mapped theatre registers here as a whole model, so its LoD2 run is replaced.
	{"key": "powszechny", "osm": "Teatr Powszechny", "model": true, "mode": M_STONE, "wall": "#ebe8df", "roof": "#b9babc"},
	{"key": "mostowski", "osm": "Pałac Mostowskich", "model": true, "mode": M_STONE, "wall": "#eee3c9", "roof": "#9a9ba2"},
	# The unnamed OSM retail partitions include the terrace behind the pavilion roofs.
	{"key": "zaglebie_row", "model": true, "mode": M_STONE, "wall": "#8e4a3a", "roof": "#6f8f7c",
			"photo_front": "b7134",
			# The concave north outline's vertex mean sits outside its own ring.
			"run": [-2117.55, -1032.12],
			"at": [Vector2(-2115.19, -1033.65), Vector2(-2111.33, -1029.83),
				Vector2(-2107.51, -1025.78), Vector2(-2104.30, -1021.81),
				Vector2(-2101.57, -1013.40), Vector2(-2099.30, -1009.20),
				Vector2(-2095.90, -1002.90), Vector2(-2091.43, -994.52),
				Vector2(-2088.05, -988.23), Vector2(-2085.78, -983.95),
				Vector2(-2083.53, -979.73), Vector2(-2081.30, -975.55),
				Vector2(-2079.05, -971.35), Vector2(-2075.36, -966.48)]},
	{"key": "nowolipie17b", "model": true, "mode": M_STONE, "wall": "#d8ccb2", "roof": "#6a727c",
			"at": [Vector2(-2076.95, -994.71)]},
	{"key": "hotel_saski", "osm": "Hotel Saski", "model": true, "mode": M_STONE, "wall": "#f0f0ec", "roof": "#a9b3bf", "photo_front": "b12827"},
	{"key": "palac_blekitny", "osm": "Pałac Błękitny", "model": true, "mode": M_STONE, "wall": "#e2d8c4", "roof": "#88b0a1"},
	{"key": "muzeum_niepodleglosci", "osm": "Muzeum Niepodległości", "model": true, "mode": M_STONE, "wall": "#f3f2ee", "roof": "#c2d1c3"},
	{"key": "muzeum_etnograficzne", "model": true, "mode": M_STONE,
			"at": [Vector2(-830, -446), Vector2(-770, -459), Vector2(-803, -440), Vector2(-787, -443)],
			"run": [-817.14, -430.74], "wall": "#eadac1", "roof": "#888d90"},
	{"key": "radisson_coll", "osm": "Radisson Collection Hotel", "model": true, "mode": M_STONE,
			"wall": "#c6c8c3", "roof": "#c4c7c6", "photo_front": "b784"},
	# Atelier is named in buildings. Its main outline and east core ride in site_parts.
	{"key": "atelier", "at": [Vector2(-1255, -217), Vector2(-1215, -229)],
			"model": true, "mode": M_STONE, "wall": "#e4e4df", "roof": "#cbcdca"},
	{"key": "ethos", "osm": "Ethos", "model": true, "mode": M_STONE,
			"wall": "#d6c6a9", "roof": "#9ba9b0", "photo_front": "b736"},
	{"key": "min_funduszy", "osm": "Ministerstwo Funduszy i Polityki Regionalnej", "model": true,
			"mode": M_STONE, "wall": "#cfd2d2", "roof": "#bcc2c5"},
	# The OSM vertex mean sits in the gap beside the narrow prow.
	{"key": "nautilus", "osm": "Nautilus", "model": true, "mode": M_STONE,
			"wall": "#687079", "roof": "#a6a094", "photo_front": "b441",
			"run": [-416.4, 484.25]},
	{"key": "sienna_center", "osm": "Sienna Center", "model": true, "mode": M_STONE, "wall": "#c5c3b9", "roof": "#60646a"},
	{"key": "klif", "osm": "Klif", "model": true, "mode": M_STONE,
			"at": [Vector2(-2984, -1514), Vector2(-3027, -1513)],
			"wall": "#a4acb4", "roof": "#868c95", "photo_front": "b1095"},
	# The centre of the LoD2 bounds sits in the open elbow.
	{"key": "feniks", "osm": "Feniks", "model": true, "mode": M_STONE, "wall": "#c8c3b5", "roof": "#62666c",
			"run": [-2048.65, 363.95]},
	{"key": "kemal", "at": [Vector2(-1653.07, 815.68)], "model": true, "mode": M_STONE,
			"wall": "#b6ac9b", "roof": "#45474a"},
	{"key": "jer85", "osm": "Kamienica Mikołaja Szelechowa", "at": [Vector2(-1588.93, 785.94)],
			"model": true, "mode": M_STONE, "wall": "#e3cc90", "roof": "#686266", "photo_front": "b12625"},
	# The elevated passage has no ground polygon. Claim its OSM centre beside the office run.
	{"key": "jer87", "at": [Vector2(-1624.99, 779.11)], "runs": [[-1616.57, 761.50]],
			"model": true, "mode": M_STONE, "wall": "#bab7ac", "roof": "#606468", "photo_front": "b10371"},
	{"key": "jer91", "at": [Vector2(-1693.07, 787.39), Vector2(-1680.72, 826.41)],
			"model": true, "mode": M_STONE, "wall": "#cbb795", "roof": "#646267", "photo_front": "b7696"},
	{"key": "prosta_office", "osm": "Prosta Office Center", "model": true, "mode": M_STONE,
			"wall": "#bbc5c7", "roof": "#c6c9c8"},
	{"key": "zegar", "osm": "Kamienica pod Zegarem", "model": true, "mode": M_STONE,
			"wall": "#e4e0d6", "roof": "#836d65"},
	{"key": "sanepid", "osm": "Wojewódzka Stacja Sanitarno-Epidemiologiczna", "model": true, "mode": M_STONE,
			"wall": "#bfb9ab", "roof": "#54565a"},
	{"key": "kai", "osm": "Katolicka Agencja Informacyjna", "model": true, "mode": M_STONE,
			"wall": "#c8c5bd", "roof": "#777875"},
	# The Architecture L leaves both the LoD2 bounds centre and the OSM vertex mean in the garden.
	{"key": "architektura", "osm": "Gmach Architektury", "model": true, "mode": M_STONE,
			"wall": "#d6cbb7", "roof": "#626b78", "runs": [[-744.11, 1322.06], [-747.90, 1304.66]],
			"photo_front": "b1372"},
	{"key": "inz_srodowiska", "osm": "Gmach Inżynierii Środowiska", "model": true, "mode": M_STONE,
			"wall": "#b6b1a6", "roof": "#555a61", "run": [-1099.92, 1479.48]},
	{"key": "ncs", "osm": "Narodowe Centrum Sportu", "at": [Vector2(1378, -791)],
			"model": true, "mode": M_STONE, "wall": "#d2cec0", "roof": "#7b7d87"},
	# The rear projection is drawn from the hall's frame. Claim only its shell centre in the
	# replacement zone so an existing sector index also finds the complete site by name.
	{"key": "wschodnia_podm", "osm": "Warszawa Wschodnia (podmiejski)", "run": [1955.5, -1875.0],
			"model": true, "mode": M_STONE, "wall": "#b8ada0", "roof": "#8c867a"},
	{"key": "torwar2", "osm": "Torwar II", "model": true, "mode": M_STONE,
			"wall": "#c4c2b9", "roof": "#a35f62"},
	{"key": "dosir", "osm": "DOSIR \"Prawy Brzeg\"", "model": true, "mode": M_STONE,
			"wall": "#87888b", "roof": "#e2e2df"},
	{"key": "szpital_praski", "osm": "Budynek A", "near": Vector2(339, -1941),
			"model": true, "mode": M_STONE, "wall": "#e4e0d7", "roof": "#bdc2c8",
			"run": [347.58, -1947.60]},
	{"key": "cyfryzacja", "osm": "Ministerstwo Cyfryzacji", "model": true,
			"mode": M_STONE, "wall": "#d7d6cf", "roof": "#8a9199"},
	# Both centres fall in the yard beside the narrow west range.
	{"key": "krakowiacy", "osm": "Kamienica \"Krakowiacy i Górale\"", "model": true, "mode": M_STONE,
			"wall": "#ddd9d0", "roof": "#686a70", "runs": [[-195.24, 956.99], [-196.48, 959.01]]},
	# The two houses share a LoD2 style run. Its bounds centre is between their plots.
	{"key": "dom_oficerski", "osm": "Dom Oficerski Funduszu Kwaterunku Wojskowego", "model": true,
			"mode": M_STONE, "wall": "#f1f3f0", "roof": "#af6156", "run": [431.71, 1089.91]},
	{"key": "breslauer", "osm": "Kamienica Leona Breslauera", "model": true, "mode": M_STONE,
			"wall": "#b9b4a8", "roof": "#555661"},
]


# --- Kamienica Pod Gigantami (F, 2026-11-06): spec docs/landmarks/specs/gigantami.md ------------

const GG_OUTLINE := [2.6, 757.7, 4.1, 766.2, -3.0, 767.5, -6.0, 768.0, -6.5, 767.5, -15.6, 769.0, -15.0, 773.6, -14.0, 773.5,
		-13.4, 774.2, -13.2, 777.5, -12.7, 778.1, -12.2, 781.6, -12.7, 782.3, -14.0, 782.4, -13.6, 784.8, -11.5, 786.3,
		-9.9, 784.3, -3.9, 783.6, -4.1, 782.3, -0.6, 781.8, 6.5, 780.4, 7.9, 788.7, -27.7, 793.6, -31.8, 764.9, -32.1, 763.1]


const GG_STONE := Color("#b5ae9f")


# --- Szpitalna 5 (F's photos, 2026-11-06): spec docs/landmarks/specs/szpitalna5.md --------------

const SZ_OUTLINE := [-669.3, 128.2, -673.5, 120.4, -673.2, 120.3, -677.4, 112.8, -679.6, 106.5, -644.4, 93.2, -643.4, 92.8,
		-636.4, 105.1, -634.7, 108.2, -627.5, 120.5, -641.8, 126.5, -655.0, 131.9, -665.1, 136.1]


const SZ_WALL := Color("#e8c9a6")


# --- Kamienica Wedla (F's photos, 2026-11-06): spec docs/landmarks/specs/wedel.md ---------------

const WD_OUTLINE := [-635.4, 66.8, -597.4, 53.2, -593.1, 65.7, -592.5, 67.3, -602.6, 71.1, -602.3, 71.9, -607.1, 73.6, -607.4, 72.9,
		-611.9, 74.5, -612.4, 74.3, -613.4, 71.3, -616.5, 72.4, -616.6, 73.3, -616.7, 74.0, -616.1, 74.2, -614.6, 77.0, -615.0, 78.3,
		-614.2, 79.7, -613.6, 80.6, -611.6, 81.5, -603.4, 78.6, -602.7, 78.6, -602.2, 80.8, -599.9, 80.0, -599.3, 80.4, -598.3, 83.3,
		-611.5, 88.0, -622.2, 91.8, -623.7, 92.7, -627.5, 86.4, -636.7, 70.1, -636.4, 70.0, -635.7, 67.9, -635.4, 67.1]


const WD_WHITE := Color("#efe9dc")


const WD_ZINC := Color("#71828a")


# --- Kamienica Ławrynowicza (F's photos, 2026-11-06): spec docs/landmarks/specs/lawrynowicz.md --

const LW_OUTLINE := [-27.4, 795.5, -27.7, 793.6, 7.9, 788.7, 10.8, 788.4, 15.3, 812.6, -23.5, 820.1]


const LW_BRICK := Color("#d8b67a")


# --- Aleje Ujazdowskie 47 (F's photos, 2026-11-06): spec docs/landmarks/specs/ujazdowskie47.md --

const U47_OUTLINE := [-63.4, 769.7, -60.0, 788.5, -78.1, 793.4, -91.9, 797.1, -94.8, 797.9, -95.1, 795.4, -94.1, 794.3, -94.0, 792.9,
		-93.4, 787.1, -89.8, 787.5, -87.5, 788.5, -73.8, 784.7, -75.4, 774.6, -75.8, 774.3, -76.2, 771.6, -75.9, 771.6]


const U47_WALL := Color("#85887f")


# --- The Tides (F's photos, 2026-11-06): spec docs/landmarks/specs/tides.md ---------------------

const TD_OUTLINE := [1073.6, 101.5, 1069.7, 91.6, 1065.0, 83.1, 1049.8, 55.4, 1046.6, 46.0, 1043.7, 38.6, 1044.9, 37.9, 1043.1, 34.6,
		1037.5, 23.9, 1028.1, 7.3, 1043.0, -1.1, 1058.4, 25.7, 1068.7, 43.3, 1075.7, 56.9, 1077.8, 60.6, 1092.7, 83.9, 1101.4, 101.8, 1080.7, 113.3]

# --- from landmarks/jarmark.gd ----------------------------------------------------------------------

const JM_O := Vector2(-1022.4, 100.15)


const JM_AXIS := Vector2(0.3445, 0.9388)


## Hut kinds: white with black trim, white half-timbered (black frame and cross braces), red, the
## small dark food stall with a yellow roof, the big white chalet (a double stand on the map).
enum Hut { WHITE, TIMBER, RED, FOOD, BIG }


## Every chalet of the official map, [u, v, quarter (front turned from -v: 0 faces -v, 2 faces +v,
## 1 faces +u, 3 faces -u), kind (-1 mixed)], row by row (the map's domek numbers in the comments).
## Made from objects.json by a small script (refs/jarmark-2026/official-map; the scratch script
## geo.py + gen.py of 2026-11-21): each hut's box bottom through the homography, half a hut back
## from its front edge; snapped to its row's median v (a column's median u) so the rows run straight
## along the street; a map width over 46 px (two stands in one) a BIG; fronts so that rows face each
## other across the aisles. Moved off what stands there: domki 86-90 1.8 m south of the metro tube,
## 91-94 1.5 m off the vent box, 71 into its row's gap; 126 dropped (inside the tree's bench ring).
const JM_HUT_LIST := [
	# Main market, the Palace side to the street. R1 (domki 1, 3-9) behind the stage's plaza.
	[249.0, 85.5, 0, -1], [245.0, 85.5, 0, -1], [241.1, 85.5, 0, -1], [237.3, 85.5, 0, -1], [233.6, 85.5, 0, -1],
	[229.6, 85.5, 0, -1], [225.8, 85.5, 0, -1], [219.9, 85.5, 0, -1],
	# R2 (2, 10-23) facing the stage's plaza.
	[159.4, 75.0, 2, -1], [151.1, 75.0, 2, Hut.BIG], [165.3, 75.0, 2, -1], [169.2, 75.0, 2, -1],
	[173.4, 75.0, 2, -1], [177.3, 75.0, 2, -1], [181.4, 75.0, 2, -1], [185.4, 75.0, 2, -1], [196.9, 75.0, 2, -1],
	[200.8, 75.0, 2, -1], [204.8, 75.0, 2, -1], [208.5, 75.0, 2, -1], [212.2, 75.0, 2, -1], [216.1, 75.0, 2, -1],
	[221.6, 75.0, 2, -1],
	# R3 (25-43, 186-187) and R4 (45-60) face each other; R3b (24) faces R1 beside Santa's house.
	[249.6, 67.0, 0, -1], [245.6, 67.0, 0, -1], [241.7, 67.0, 0, -1], [237.8, 67.0, 0, -1], [234.1, 67.0, 0, -1],
	[230.0, 67.0, 0, -1], [216.3, 67.0, 0, -1], [211.9, 67.0, 0, -1], [206.6, 67.0, 0, Hut.BIG],
	[201.4, 67.0, 0, -1], [197.1, 67.0, 0, -1], [193.7, 67.0, 0, -1], [188.1, 67.0, 0, -1], [184.4, 67.0, 0, -1],
	[179.3, 67.0, 0, -1], [174.9, 67.0, 0, -1], [170.2, 67.0, 0, -1], [165.7, 67.0, 0, -1], [148.9, 67.0, 0, -1],
	[152.4, 67.0, 0, -1],
	[237.8, 72.0, 2, Hut.BIG],
	[165.8, 53.5, 2, -1], [170.7, 53.5, 2, -1], [175.1, 53.5, 2, -1], [181.3, 53.5, 2, Hut.BIG],
	[186.5, 53.5, 2, -1], [197.0, 53.5, 2, Hut.BIG], [201.6, 53.5, 2, -1], [205.7, 53.5, 2, -1],
	[209.6, 53.5, 2, -1], [222.9, 53.5, 2, -1], [227.2, 53.5, 2, -1], [232.8, 53.5, 2, Hut.BIG],
	[239.8, 53.5, 2, Hut.BIG], [248.9, 53.5, 2, Hut.BIG],
	# R5 (30a, 61-78) and R6 (79-85, 85a-d, 69).
	[162.1, 46.5, 0, -1], [225.8, 46.5, 0, -1], [222.3, 46.5, 0, -1], [217.0, 46.5, 0, -1], [213.4, 46.5, 0, -1],
	[209.4, 46.5, 0, -1], [204.4, 46.5, 0, Hut.BIG], [199.4, 46.5, 0, -1], [194.2, 46.5, 0, -1],
	[190.8, 46.5, 0, -1], [187.3, 46.5, 0, -1], [182.1, 46.5, 0, Hut.BIG], [177.1, 46.5, 0, -1],
	[173.4, 46.5, 0, -1], [169.6, 46.5, 0, -1], [165.5, 46.5, 0, -1],
	[167.3, 33.0, 2, -1], [171.3, 33.0, 2, -1], [176.5, 33.0, 2, Hut.BIG], [181.3, 33.0, 2, -1],
	[185.6, 33.0, 2, -1], [189.2, 33.0, 2, -1],
	[203.2, 35.5, 2, -1], [208.5, 35.5, 2, -1], [221.7, 35.5, 2, -1], [225.7, 35.5, 2, -1], [229.0, 35.5, 2, -1],
	# R7 (95-96), R8 (97-100), R8b (91-94), R8c (86-90) and R9 (101-102) round the tree's north aisle.
	[195.3, 28.5, 0, -1], [189.6, 28.5, 0, -1],
	[179.2, 25.0, 0, -1], [174.8, 25.0, 0, -1], [170.5, 25.0, 0, -1], [165.9, 25.0, 0, -1],
	[209.2, 22.0, 0, Hut.BIG], [203.8, 22.0, 0, -1], [198.3, 22.0, 0, Hut.BIG],
	[245.5, 21.5, 0, -1], [241.8, 21.5, 0, -1], [237.8, 21.5, 0, -1], [233.9, 21.5, 0, -1], [230.5, 21.5, 0, -1],
	[174.8, 16.5, 2, -1], [179.2, 16.5, 2, -1],
	# The yellow-roofed food stalls between the tree and the kurant: R10 (123-125), R11 (127-129), 122.
	[220.3, 11.0, 2, Hut.FOOD], [215.1, 11.0, 2, Hut.FOOD], [210.4, 11.0, 2, Hut.FOOD],
	[210.3, 6.5, 0, Hut.FOOD], [215.4, 6.5, 0, Hut.FOOD], [220.2, 6.5, 0, Hut.FOOD],
	[230.1, 5.0, 0, Hut.FOOD],
	# The two short columns: C1 (103-105) facing the tree, C2 (119-121) facing the kurant.
	[182.0, 12.4, 1, -1], [182.0, 7.4, 1, -1], [182.0, 2.6, 1, -1],
	[255.0, 1.8, 3, -1], [255.0, 7.5, 3, -1], [255.0, 10.9, 3, -1],
	# R12 (106-118): the row along the street fence, facing in.
	[185.7, -5.0, 2, -1], [190.2, -5.0, 2, -1], [195.0, -5.0, 2, -1], [199.5, -5.0, 2, -1], [204.8, -5.0, 2, -1],
	[216.4, -5.0, 2, -1], [221.1, -5.0, 2, -1], [235.0, -5.0, 2, -1], [230.8, -5.0, 2, -1], [239.2, -5.0, 2, -1],
	[243.2, -5.0, 2, -1], [246.8, -5.0, 2, -1], [251.3, -5.0, 2, -1],
	# Plac Centralny: P1 (130-134, 139, 182-183) and P2 (135-141) by the Venetian carousel.
	[115.4, 133.0, 0, -1], [110.4, 133.0, 0, -1], [105.4, 133.0, 0, -1], [94.7, 133.0, 0, -1],
	[99.8, 133.0, 0, -1], [79.9, 133.0, 0, -1], [74.2, 133.0, 0, -1],
	[126.6, 117.0, 2, -1], [121.8, 117.0, 2, -1], [111.7, 117.0, 2, -1], [106.8, 117.0, 2, -1],
	[102.1, 117.0, 2, -1], [96.6, 117.0, 2, -1],
	# The promenade: PC1 (164-172) and PC2 (173-181) back to back, PC3 (142-147) facing PC2.
	[82.0, 49.5, 3, -1], [82.0, 55.6, 3, -1], [82.0, 62.1, 3, -1], [82.0, 68.2, 3, -1], [82.0, 74.6, 3, -1],
	[82.0, 81.2, 3, -1], [82.0, 88.1, 3, -1], [82.0, 94.8, 3, -1],
	[86.5, 49.2, 1, -1], [86.5, 55.4, 1, -1], [86.5, 61.8, 1, -1], [86.5, 68.1, 1, -1], [86.5, 74.5, 1, -1],
	[86.5, 81.0, 1, -1], [86.5, 87.7, 1, -1], [86.5, 94.6, 1, -1],
	[94.5, 75.1, 3, -1], [94.5, 69.4, 3, -1], [94.5, 63.5, 3, -1], [94.5, 57.7, 3, -1], [94.5, 52.2, 3, -1],
	[94.5, 46.3, 3, -1],
	# P3 (148-151) facing the teacups; P4 (158-163) and P5 (152-157) back to back along the museum's
	# south wall (F's photos on site, 2026-11-22: the rows stand beside the wall, a planted walk between;
	# moved 12 m along and 3 m in from the map's spot).
	[99.3, 44.0, 0, -1], [104.3, 44.0, 0, -1], [108.4, 44.0, 0, -1], [113.4, 44.0, 0, -1],
	[41.3, 39.5, 2, -1], [46.1, 39.5, 2, -1], [51.1, 39.5, 2, -1], [55.9, 39.5, 2, -1], [60.9, 39.5, 2, -1],
	[65.8, 39.5, 2, -1],
	[64.8, 35.0, 0, -1], [60.3, 35.0, 0, -1], [55.6, 35.0, 0, -1], [50.7, 35.0, 0, -1], [45.8, 35.0, 0, -1],
	[40.8, 35.0, 0, -1],
]


## The rides and the big pieces (from the official map, nudged where the map's 1-5 m error put them on huts).
const JM_TREE := Vector2(197.0, 9.5)


const JM_CAROUSEL := Vector2(134.8, 124.4)


const JM_TOWER := Vector2(137.7, 63.2)


## The teacups stand 3 m along and 2 m in from the map's spot (101.3, 25.8): there the ride's platform
## and the WESOŁYCH ŚWIĄT sign's rail left a 3.6 m funnel where a car crossing the plaza got pinned
## for a minute (Autopilot PT-60, 2026-11-26); now the gap is about 7 m.
const JM_TEACUPS := Vector2(104.3, 27.8)


## The tree is the tree carousel (the map's karuzela-choinka): its bauble cars go round its foot.
const JM_TREE_RIDE := JM_TREE


const JM_SANTA := Vector2(246.6, 71.5)


## The kurant, the tiered Christmas pyramid (pyramid-real.png, the drone's frames): until the kit's
## model stands here, the red hexagonal bar is its stand-in.
const JM_KURANT := Vector2(243.4, 7.2)


## The castle stage (the map's p1-k, Zamek Krakus) and the red food-zone pavilion beside it.
const JM_STAGE := Vector2(205.6, 88.0)


const JM_FOODZONE := Vector2(192.5, 88.5)


## The main market's part of the crowds (crowds.gd: 0 from here on along u, 1 Plac Centralny).
const JM_SPLIT_U := 147.0


## The strings of bulbs zig-zagging over the aisles: [u0, u1, v_a, v_b, step along u] (v_a, v_b the
## two rows' fronts).
const JM_STRINGS := [[221.0, 250.0, 76.8, 84.0, 5.0], [151.0, 219.0, 76.8, 82.0, 6.0],
		[150.0, 250.0, 55.2, 65.4, 6.0], [163.0, 190.0, 34.6, 45.0, 6.0], [200.0, 230.0, 37.2, 45.0, 6.0],
		[166.0, 186.0, 17.8, 23.4, 5.0], [209.0, 232.0, 12.4, 17.8, 5.0], [96.0, 127.0, 118.6, 131.4, 6.0],
		[41.0, 80.0, 23.0, 33.4, 6.0]]


## The market's ground: the car park's asphalt under the main market (over its lawn islands).
const JM_PAVED := [[147.0, 263.0, -9.5, 93.0]]


const JM_LIFT := 0.28


## How far the carrier comes down to load: the chairs (6 m under it) stop just over the base.
const TOWER_DROP := 18.9


## Every hut: [u, v, quarter, kind, n], JM_HUT_LIST with the mixed kinds dealt (white, half-timbered,
## a red one in seven).
static func _jm_huts() -> Array:
	var out: Array = []
	var n := 0
	for h: Array in JM_HUT_LIST:
		var kind: int = h[3]
		if kind < 0:
			kind = Hut.RED if n % 7 == 3 else (Hut.TIMBER if n % 3 == 0 else Hut.WHITE)
		out.append([float(h[0]), float(h[1]), int(h[2]), kind, n])
		n += 1
	return out


## A market point (u, v) in the world plan, without the instance frame (crowds.gd's plan).
static func _jm_world(u: float, v: float) -> Vector2:
	var a := JM_AXIS.normalized()
	return JM_O + a * u + Vector2(-a.y, a.x) * v


## How far over the terrain the market's ground is at a world point: the asphalt's JM_LIFT on the
## paved parts (over the lawns' own lift), 0 elsewhere (crowds.gd stands the shoppers on it).
static func jarmark_lift(p: Vector2) -> float:
	var a := JM_AXIS.normalized()
	var d := p - JM_O
	var u := d.dot(a)
	var v := d.dot(Vector2(-a.y, a.x))
	for r: Array in JM_PAVED:
		if u >= float(r[0]) and u <= float(r[1]) and v >= float(r[2]) and v <= float(r[3]):
			return JM_LIFT
	return 0.0


## Where the market's shoppers stand (crowds.gd, kind `jarmark`): [plan point, the way they face,
## part (0 the main market, 1 the annex and Plac Centralny)]. Two at most counters, looking at the
## goods; a ring round the tree; queues at the carousel, the tower and the teacups; a few in the
## aisles looking about. Deterministic, so both city paths and every run agree.
static func jarmark_plan() -> Array:
	var out: Array = []
	var a := JM_AXIS.normalized()
	var b := Vector2(-a.y, a.x)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for h: Array in _jm_huts():
		var au := a
		for q in int(h[2]):
			au = Vector2(-au.y, au.x)
		var bv := Vector2(-au.y, au.x)
		var hv := 1.0 if h[3] == Hut.FOOD else 1.15
		var c := _jm_world(h[0], h[1])
		var part := 0 if float(h[0]) >= JM_SPLIT_U else 1
		for k in [0, 1, 2, 3]:
			if k == 3 and int(h[4]) % 2 != 0:
				continue
			var off := rng.randf_range(-1.3, 1.3)
			var p: Vector2 = c - bv * (hv + rng.randf_range(0.75, 1.3)) + au * off
			out.append([p, bv.rotated(rng.randf_range(-0.4, 0.4)), part])
	for k in 26:
		var t := TAU * (float(k) + rng.randf()) / 26.0
		var d := (a * cos(t) + b * sin(t))
		out.append([_jm_world(JM_TREE.x, JM_TREE.y) + d * rng.randf_range(8.3, 11.0), -d, 0])
	for ride: Array in [[JM_CAROUSEL, 7.5, 18, 1], [JM_TOWER, 6.0, 16, 1], [JM_TEACUPS, 6.8, 10, 1], [JM_TREE_RIDE, 8.0, 9, 0]]:
		var rc: Vector2 = ride[0]
		for k in int(ride[2]):
			var t := -PI * 0.5 + rng.randf_range(-1.2, 1.2)
			var d := (a * cos(t) + b * sin(t))
			out.append([_jm_world(rc.x, rc.y) + d * (float(ride[1]) + rng.randf_range(0.0, 2.5)), -d, ride[3]])
	for s: Array in JM_STRINGS:
		var u := float(s[0]) + 2.0
		while u < float(s[1]) - 2.0:
			# To one side of the aisle (the strollers of jarmark_life.gd keep to its middle).
			var f := rng.randf_range(0.28, 0.36)
			var v := lerpf(float(s[2]), float(s[3]), f if rng.randf() < 0.5 else 1.0 - f)
			var t := rng.randf() * TAU
			var at := _jm_world(u, v)
			var part := 0 if u >= JM_SPLIT_U else 1
			out.append([at, Vector2(cos(t), sin(t)), part])
			# Half the time a friend: two who stopped to talk, face to face.
			if rng.randf() < 0.5:
				var d := Vector2(cos(t), sin(t))
				out.append([at + d * 0.8, -d, part])
			u += rng.randf_range(2.2, 4.5)
	return out


## Loop 3c: the box a sector build keeps, its own tiles (landmarks.gd build; empty: the whole map).
var _near := Rect2()

# --- from landmarks/karowa.gd -----------------------------------------------------------------------

## Karowa's serpentine (F, 2026-11-20; spec docs/landmarks/specs/wiadukt_markiewicza.md). One link of
## landmarks.gd's base chain (TD-10): it may use this file, common.gd and the facade kit, never
## another area.
##
## Wiadukt Markiewicza (1902-1904, Stefan Szyller, engineer Karol Sommer; sculpture Jan Woydyga):
## the curved viaduct that carries Karowa over itself on its way down the escarpment. Measured on
## the orthophoto and the map: every part of it is concentric round MK_C. The deck is a ring from
## MK_IN (the face over the pit inside the loop) to MK_OUT (the outer face over the lower road),
## from bearing MK_A0 to MK_A1 (degrees of atan2(z, x) round MK_C), and the two one-way passages
## under it are radial, at MK_ARCH, each MK_ARCH_HW either side of its line: a narrow pier between
## the arches on the inner face, a wide one on the outer face, as the old drawings give (3.76 m and
## 14.98 m). Built here, in the city's building surface (+0 draw calls): the cream sandstone faces
## with a granite plinth, pilasters at the arches, an impost band, the grey spandrels and the cream
## archivolt with its keystone, a frieze and the cornice; the barrel vaults through; the deck's
## paving and kerbs between the map's ribbons; the balustrade on both faces with its double-pitched
## rail; eight obelisk lamp posts with their lanterns (lit at night); Woydyga's Syrena on the inner
## face over the central pier, facing the pit, and the allegorical group (Warsaw with her mural
## crown and the book, Labour with the cogwheel, the Vistula's medallion and the torch over them)
## in the middle of the outer balustrade.
##
## map_builder.gd and city_barriers.gd leave the ring to this model (`mk_covers`): the bake's deck
## slab and parapets, the tunnel portals, the tunnel side walls, the deck's railings and lamps; the
## guard lines along the roadway keep their colliders and are drawn as kerbs here. The colliders
## of the faces, the passages' sides and the balustrades are filed here.
##
## And by the loop, the memorial to Krzysztof "Szaya" Szaykowski (died 2018), the voice of the
## Barbórka rally's Kryterium Asów on Karowa: a granite stone with a plaque (site `szaja`; where it
## stands and how it looks waits for F's photo, docs/QUESTIONS.md).
const MK_C := Vector2(-336.0, -939.0)


const MK_IN := 29.5


const MK_OUT := 50.4


const MK_A0 := 12.0


const MK_A1 := 92.0


const MK_ARCH: Array[float] = [37.9, 68.3]


## How far from the ring the passages' approach walls are taken out (mk_approach).
const MK_APPROACH := 13.0


# --- the plan, shared with map_builder.gd and city_barriers.gd ---------------------------------

## Centralna's green canopies (railway.gd _centralna_vault draws them; map_builder.gd asks here).
## The six stairs of the passage under the avenue: middle, direction down, half length.
const CEN_VAULTS := [
	[Vector2(-1467.3, 672.8), Vector2(-0.9423, 0.3348), 7.0],
	[Vector2(-1463.4, 685.3), Vector2(-0.9423, 0.3348), 7.0],
	[Vector2(-1366.8, 639.5), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1363.8, 648.8), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1357.3, 669.2), Vector2(0.9423, -0.3348), 7.0],
	[Vector2(-1469.4, 652.2), Vector2(-0.9423, 0.3348), 7.0],
]
const CEN_VAULT_W := 2.7  # from a canopy's middle to its walls; the roof reaches CEN_VAULT_OVER past them
const CEN_VAULT_OVER := 0.35


## Whether a point lies under one of the green canopies, or within `room` of it (map_builder.gd keeps
## the tram poles out of them).
static func under_centralna_vault(p: Vector2, room: float) -> bool:
	for row: Array in CEN_VAULTS:
		var d: Vector2 = p - row[0]
		var down: Vector2 = row[1]
		if absf(d.dot(down)) < float(row[2]) + 0.4 + room and absf(d.cross(down)) < CEN_VAULT_W + CEN_VAULT_OVER + room:
			return true
	return false


## Whether plan point p lies on the viaduct's ring (grown by `grow` metres all round): the bake's
## own structures there are left to this model.
static func mk_covers(p: Vector2, grow := 0.0) -> bool:
	var d := p - MK_C
	var r := d.length()
	if r < MK_IN - 1.0 - grow or r > MK_OUT + 1.0 + grow:
		return false
	var a := rad_to_deg(atan2(d.y, d.x))
	var pad := rad_to_deg((1.0 + grow) / r)
	return a >= MK_A0 - pad and a <= MK_A1 + pad


## Whether plan line pts is one of the retaining walls the bake runs out of the passages' mouths
## (into the pit and along the lower road, within MK_APPROACH of the ring): F (2026-11-21) asked
## for them gone on both sides so the drive under the viaduct is easier; the slopes stay.
static func mk_approach(pts: PackedVector2Array) -> bool:
	if pts.is_empty():
		return false
	for p in pts:
		var d := p - MK_C
		var r := d.length()
		if r < MK_IN - MK_APPROACH or r > MK_OUT + MK_APPROACH:
			return false
		var a := rad_to_deg(atan2(d.y, d.x))
		var near := false
		for phi: float in MK_ARCH:
			if absf(a - phi) < 12.0:
				near = true
		if not near:
			return false
	return true

# --- from landmarks/kladka.gd -----------------------------------------------------------------------

## A seat row's rise and the seats' back wall over the top row (height, thickness).
const KL_ROW := 0.42


const KL_BACK := Vector2(0.75, 0.35)


## The share of a bay's width that the seat rows take; the rest is the tall slope of boards behind them.
const KL_TREADS := 0.5


## Seats are built where the bay is at least this much wider than the deck.
const KL_SEAT_MIN := 1.2


static func _kl_triples(flat: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in range(0, flat.size() - 2, 3):
		out.append(Vector3(float(flat[i]), float(flat[i + 2]), float(flat[i + 1])))
	return out


## Position (walk height in y) and unit direction along the line at s.
static func _kl_at(line: PackedVector3Array, cum: PackedFloat32Array, s: float) -> Array:
	s = clampf(s, 0.0, cum[cum.size() - 1])
	var k := 0
	while k < line.size() - 2 and cum[k + 1] < s:
		k += 1
	var t := (s - cum[k]) / maxf(cum[k + 1] - cum[k], 0.001)
	var p := line[k].lerp(line[k + 1], t)
	# The direction over 6 m round s, so a bend's two sides share one normal at its vertex.
	var a := _kl_pos(line, cum, maxf(s - 3.0, 0.0))
	var b := _kl_pos(line, cum, minf(s + 3.0, cum[cum.size() - 1]))
	var d := Vector2(b.x - a.x, b.z - a.z).normalized()
	return [p, d]


static func _kl_pos(line: PackedVector3Array, cum: PackedFloat32Array, s: float) -> Vector3:
	var k := 0
	while k < line.size() - 2 and cum[k + 1] < s:
		k += 1
	return line[k].lerp(line[k + 1], clampf((s - cum[k]) / maxf(cum[k + 1] - cum[k], 0.001), 0.0, 1.0))


static func _kl_cumulate(line: PackedVector3Array) -> PackedFloat32Array:
	var cum := PackedFloat32Array([0.0])
	for i in range(1, line.size()):
		cum.append(cum[i - 1] + Vector2(line[i].x - line[i - 1].x, line[i].z - line[i - 1].z).length())
	return cum


## How much wider than the deck the bay on `side` is at s (0 outside the bays): a lens, full between
## its tapers, smoothly in and out over `taper` m.
static func _kl_extra(bays: Array, taper: float, s: float, side: int) -> float:
	var e := 0.0
	for b: Array in bays:
		if int(b[2]) != side:
			continue
		var s0 := float(b[0])
		var s1 := float(b[1])
		if s <= s0 or s >= s1:
			continue
		var f := minf(clampf((s - s0) / taper, 0.0, 1.0), clampf((s1 - s) / taper, 0.0, 1.0))
		e = maxf(e, float(b[3]) * f * f * (3.0 - 2.0 * f))
	return e


## The people who stay on the bridge (F, 2026-11-20: "people sit there like on the steps"), for
## crowds.gd's `kladka` site: pure, from the map's stamp alone (no node), so a check can read it.
## "seats": [point, yaw, height, group] on the seat rows of the seated bays, in groups of 2-6 facing
## across the deck; on the boardwalks' benches facing the river. "standing": [point, yaw, height] at
## the railing over the water in ones to threes facing out, and a pair on the meridian line (the
## selfie). Yaw as the crowd's: a figure faces (-sin yaw, -cos yaw).
static func kladka_plan(st: Dictionary) -> Dictionary:
	var out := {"seats": [], "standing": [], "centre": Vector2.ZERO}
	if int(st.get("v", 0)) < 1:
		return out
	var line := _kl_triples(st["line"])
	if line.size() < 2:
		return out
	var cum := _kl_cumulate(line)
	var half := float(st["half"])
	var bays: Array = st["bays"]
	var taper := float(st["taper"])
	var total := cum[cum.size() - 1]
	var mid: Array = _kl_at(line, cum, total * 0.5)
	out["centre"] = Vector2((mid[0] as Vector3).x, (mid[0] as Vector3).z)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var seats: Array = []
	var gid := 0
	for b: Array in bays:
		var side := int(b[2])
		var rows := int(b[4])
		var s := float(b[0]) + taper * 0.4
		while s < float(b[1]) - taper * 0.4:
			var e := _kl_extra(bays, taper, s, side)
			var size: int = [2, 2, 3, 3, 4, 5, 6][rng.randi() % 7]
			if rng.randf() < 0.3 or e < (KL_SEAT_MIN if rows > 0 else 2.4):
				s += rng.randf_range(2.0, 5.0)
				continue
			var k := rng.randi() % maxi(rows, 1)
			for i in size:
				var at: Array = _kl_at(line, cum, s + i * 0.62)
				var c: Vector3 = at[0]
				var d: Vector2 = at[1]
				var r := Vector2(-d.y, d.x) * side
				var p: Vector2
				var face: Vector2
				var y := c.y
				if rows > 0:
					var e2 := _kl_extra(bays, taper, s + i * 0.62, side)
					var t := lerpf(half + 0.3, half + e2 - KL_BACK.y, KL_TREADS * (k + 0.6) / rows)
					p = Vector2(c.x, c.z) + r * t
					face = -r
					y += KL_ROW * (k + 1)
				else:
					p = Vector2(c.x, c.z) + r * (half + 0.45)
					face = r
					y += 0.45
				var f := face.rotated(rng.randf_range(-0.35, 0.35))
				seats.append([p, atan2(-f.x, -f.y), y, gid])
			gid += 1
			s += size * 0.62 + rng.randf_range(1.5, 4.0)
	out["seats"] = seats
	# At the railing over the river, off the bays: ones to threes looking out (more on the
	# downstream side, the Old Town's view), and the meridian pair.
	var standing: Array = []
	var s := 40.0
	while s < minf(300.0, total - 20.0):
		var side := 1 if rng.randf() < 0.4 else -1
		if _kl_extra(bays, taper, s, side) > 0.05 or _kl_extra(bays, taper, s, -side) > 0.05:
			s += 6.0
			continue
		var n := rng.randi_range(1, 3)
		for i in n:
			var at: Array = _kl_at(line, cum, s + i * 0.65)
			var c: Vector3 = at[0]
			var d: Vector2 = at[1]
			var r := Vector2(-d.y, d.x) * side
			var p := Vector2(c.x, c.z) + r * (half - 0.45)
			var f := r.rotated(rng.randf_range(-0.3, 0.3))
			standing.append([p, atan2(-f.x, -f.y), c.y])
		s += rng.randf_range(9.0, 22.0)
	var mer := float(st.get("meridian", -1.0))
	if mer > 0.0:
		var at: Array = _kl_at(line, cum, mer)
		var c: Vector3 = at[0]
		var d: Vector2 = at[1]
		var r := Vector2(-d.y, d.x)
		for side: float in [-0.5, 0.5]:
			var p := Vector2(c.x, c.z) + r * side
			var f := -r * signf(side)  # the two face each other across the line
			standing.append([p, atan2(-f.x, -f.y), c.y])
	out["standing"] = standing
	return out

# --- from landmarks/muranow.gd ----------------------------------------------------------------------

func _mon_frame(c: Vector2, a: Vector2) -> void:
	_o = c
	_a = a.normalized()
	_b = Vector2(-_a.y, _a.x)


## A point of the frame at height y.
func _mon_p(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


# --- Biuro Rzecznika Praw Obywatelskich (docs/landmarks/specs/rpo.md) --------------------------

const RPO_NAME := "Biuro Rzecznika Praw Obywatelskich"


const RPO_AT := Vector2(-1269.5, -1481.6)

# --- from landmarks/old_town.gd ---------------------------------------------------------------------

# --- Kolumna Zygmunta (the landmarks loop, Old Town) ---------------------------------------------

## Sigismund's Column on Plac Zamkowy (1644, rebuilt 1949): OpenStreetMap maps it in a dozen
## tiny 3D parts the builder drops as specks, so the square had a dark cube. Built here: the
## stepped granite base, the pedestal, the 12 m shaft, the capital and the king in bronze with
## his cross raised and his sabre. A circle zone round it; the same on both city paths.
const ZYGMUNT := Vector2(-724.2, -1465.4)
## The oak in its round bench by the castle's west wing (old_town.gd `_zamkowy_oak`, leaves in zamkowy_summer.gd).
const ZAMKOWY_OAK := Vector2(-682.4, -1552.2)


## The plaza: radius to the first tread, the arc's two ends (degrees, 0 east, 90 south), the tread
## width and the risers' height; the plaza's top is 0.36 over the setts (the column's
## own steps top out at 0.15, 0.30, 0.45 and 0.60, so no top is coplanar with theirs).
const ZAMKOWY_R := 10.0


const ZAMKOWY_FROM := -65.0


const ZAMKOWY_TO := 150.0


const ZAMKOWY_TREAD := 0.66


## Treads down from the plaza: its top is (this + 1) risers over the setts.
const ZAMKOWY_TREADS := 3


const ZAMKOWY_RISER := 0.09


## The cafe gardens: [x, z, yaw] of each set. The north garden runs along the footway under
## the north houses, the south one along Kamienica Johna's north front.
## (F 2026-12-05: "take away these summer tables": the cafe gardens are packed away for the winter,
## the square open wall to wall for the tree-lighting crowd.)
const ZAMKOWY_SETS := []


## The lowest and highest ground under the plaza and its treads (x, y of the result), INF, -INF
## when the terrain is not there.
static func zamkowy_span(m: Object) -> Vector2:
	var low := INF
	var high := -INF
	for r: float in [4.0, ZAMKOWY_R, ZAMKOWY_R + ZAMKOWY_TREADS * ZAMKOWY_TREAD]:
		for d in range(int(ZAMKOWY_FROM), int(ZAMKOWY_TO) + 1, 15):
			var q := ZYGMUNT + Vector2.from_angle(deg_to_rad(float(d))) * r
			var h: float = m.terrain_height(q.x, q.y)
			low = minf(low, h)
			high = maxf(high, h)
	return Vector2(low, high)


## True when p lies on the plaza or its treads (the people and the pigeons use this to stand on them).
static func zamkowy_on(p: Vector2) -> bool:
	var d := p - ZYGMUNT
	if d.length() > ZAMKOWY_R + ZAMKOWY_TREADS * ZAMKOWY_TREAD:
		return false
	var a := rad_to_deg(d.angle())
	return a >= ZAMKOWY_FROM and a <= ZAMKOWY_TO


## The floor at p: the plaza's top or tread when p is on it (`high` from `zamkowy_span`), else
## the ground.
static func zamkowy_floor(m: Object, p: Vector2, high: float) -> float:
	var g: float = m.ground_height(p.x, p.y)
	if not zamkowy_on(p):
		return g
	var r := p.distance_to(ZYGMUNT)
	var k := ZAMKOWY_TREADS + 1
	if r > ZAMKOWY_R:
		k = maxi(0, ZAMKOWY_TREADS - int((r - ZAMKOWY_R) / ZAMKOWY_TREAD))
	return maxf(g, high + k * ZAMKOWY_RISER)


## The city's Christmas tree (F, 2026-12-05: "put the tree by Plac Zamkowy", 27 m; refs, never shipped:
## /mnt/project-files/refs/choinka-zamkowy-2026/, the opening-night reel and F's photo): a spruce on a
## low blue-lit stage in front of the Clock Tower, dense strings of blue and cool white lights, rows
## of big white drop baubles, a gold star. It stands at Christmas only, with the rest of the set
## (common.gd `_xmas_begin`; weather.gd `xmas_on` says when).
## Cost: +0 draw calls (the city surface); the lights and baubles are M_LAMP, so they glow at night
## and show their colour by day. Cars stop at the stage's edge.
const ZAMKOWY_TREE := Vector2(-692.0, -1522.0)


const ZAMKOWY_STAGE_R := 7.0


# --- Pałac pod Blachą and Biblioteka Królewska --------------------------------------------

const BLACHA_WALL := Color("#e8e4d8")


const BLACHA_COPPER := Color("#8dbfa3")


const BIBLIOTEKA_ROOF := Color("#8a6f5e")


const BARB_STREET := 0.82  # also the footways over the moat (pedestrians.gd)
const BARB_WALL := Color("#c07a5c")


## Pałac Krasińskich (Tylman van Gameren, 1677-1683; spec docs/landmarks/specs/krasinski.md, from
## the Mac's Commons photos and GUGiK ortho, 2026-11-02): the white baroque palace on the square,
## its long axis NNW-SSE, the street front to the ENE, the garden front to Ogród Krasińskich.
## Three storeys over a plinth under a balustrade with vases, a mint-green copper hip roof with
## dormers and chimneys, a central risalit on both fronts under a pediment full of relief with a
## statue on its apex and on its feet, four corner pavilions under pyramid roofs, the loggia arches
## of the street front's wings, the balcony porch over the main door.
## Frame (the OSM outline's minimum rectangle, 77.6 x 29.7 m): u along the axis to the SSE,
## +v to the garden (WSW), so the street front is at v = -13.8.
const KRAS := Vector2(-1374.23, -1687.33)


const KRAS_AXIS := Vector2(0.5592, 0.8290)

# --- from landmarks/plac.gd -------------------------------------------------------------------------

const MUZEUM_STONE := Color("#dbd0b2")  # F's day photo (2026-12-14): pale cream sandstone


## The reel's era (1930, 2026 or 2030), set by dev_flags.gd's --era=YEAR on the runtime
## city path. Prebuilt sectors are baked at 2026 and ignore it. Off for players.
static var era := 2026


## The sites the reel's 1930 leaves unbuilt: monuments and masts of today's square (Smolensk
## 2018, Piłsudski 1995, Kaczyński 2021, the flag masts). Their sites stay found, so the mapped
## lumps under them stay hidden; only the build skips them (landmarks.gd `build`).
const ERA_1930_HIDDEN := ["smolensk", "pilsudski", "kaczynski", "plac_maszty"]


## Whether the current era leaves site `key` unbuilt.
static func era_hides(key: String) -> bool:
	return era == 1930 and ERA_1930_HIDDEN.has(key)


# --- Plac Piłsudskiego, part 2 (2026-10-31) ---------------------------------------------------

## The square's other edges. The Metropolitan (its mapped outline; it wore the towers' fin skin
## since the landmarks loop) and Hotel Wiktoria (the parody name of the 1976 hotel on Królewska,
## mapped as an outline only: GUGiK's LoD2 draws it, OpenStreetMap has no building there) are
## models; the Królewska edge's blocks keep their LoD2 or OpenStreetMap shapes in their own
## stone (`skin_at`). Heights: the Metropolitan's are the mapped parts' (building:levels);
## the hotel's are estimates (docs/DEVELOPMENT.md says which).
##
## The Metropolitan (Foster + Partners, 2003): three seven-storey blocks round a circular
## courtyard, joined over three passages; the curved fronts are glass behind close vertical
## granite fins; the seventh storey stands back; a round fountain in the courtyard's floor.
const METRO_COURT := Vector2(-800.3, -932.0)   # the courtyard's centre (the blocks' inner arcs)

# --- from landmarks/powisle.gd ----------------------------------------------------------------------

const EON_STONE := Color("#c4b9a5")


const ASP_PLASTER := Color("#ecd3b0")


const FLISAC_STONE := Color("#e9e6df")


const BUW_ROOF := 15.0


const BUW_FIELD := [Vector2(9.0, -974.7), Vector2(15.6, -978.8), Vector2(29.3, -951.7),
		Vector2(79.3, -977.5), Vector2(90.1, -956.0), Vector2(40.0, -930.7),
		Vector2(48.8, -913.3), Vector2(42.8, -911.4), Vector2(38.3, -921.8),
		Vector2(29.4, -930.5), Vector2(24.6, -938.5), Vector2(20.9, -951.5),
		Vector2(20.7, -956.0), Vector2(16.8, -964.2)]


const BUW_BAND_W := 6.0     # the sloped band round the roof's edge: its width


const BUW_GLASS := Color("#4f7f74")  # behind the copper: dark green glass (F's photos)


## The roof garden's footways (F, 2026-11-13: people walking up there): a mapped footway wholly
## on the deck (inside the library's outline, clear of the vault round its edge and off the glass
## field) is walked BUW_ROOF m up (pedestrians.gd through map_builder.gd `footway_lift`).
static func garden_lift(line: PackedVector2Array, outline: PackedVector2Array) -> float:
	if outline.size() < 3 or line.size() < 2:
		return 0.0
	var field := PackedVector2Array(BUW_FIELD)
	for p in line:
		if not Geometry2D.is_point_in_polygon(p, outline) or Geometry2D.is_point_in_polygon(p, field):
			return 0.0
		for i in outline.size():
			var q := Geometry2D.get_closest_point_to_segment(p, outline[i], outline[(i + 1) % outline.size()])
			if p.distance_to(q) < BUW_BAND_W - 0.5:
				return 0.0
	# Endpoints can both be on the garden while a long segment crosses the curved glass.
	for i in line.size() - 1:
		for j in field.size():
			if Geometry2D.segment_intersects_segment(line[i], line[i + 1], field[j], field[(j + 1) % field.size()]) != null:
				return 0.0
	return BUW_ROOF


## A steady pseudo-random number in [0, 1) for a plate and a row (the lines' lengths).
## A wall quad that is not kept for the coplanar cut (_wall's): a window, a strip of ivy, a line
## of text, each in its own plane in front of its wall; `_wall`'s list grows with every piece and
## is searched for each new one, too slow for the thousand of these.
func _buw_face(a: Vector2, b: Vector2, y0: float, y1: float, out: Vector2, col: Color, run := 0.0) -> void:
	var l := a.distance_to(b)
	if l < 0.02 or y1 <= y0:
		return
	var n := Vector3(out.x, 0.0, out.y).normalized()
	var h0 := y0 - _g
	var h1 := y1 - _g
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, col,
			Vector2(run, h0), Vector2(run + l, h0), Vector2(run + l, h1), Vector2(run, h1), h1)


func _buw_hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)

# --- from landmarks/powisle2.gd ---------------------------------------------------------------------

const ATE_PINK := Color("#d9b8a4")


## The wall colour the far skyline sees (landmarks.gd).
const ATE_WALL := ATE_PINK


const L1A_WHITE := Color("#e4e1d8")

# --- from landmarks/praga.gd ------------------------------------------------------------------------

## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Praga: Stadion Narodowy and
## Bazar Różyckiego. Moved as it was from the one big file. landmarks.gd is the class the game
## makes; every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd,
## common.gd, then the areas in the order of landmarks.gd's `extends` chain), so code here may use
## this file, common.gd and the facade kit, never another area: a helper two areas need goes to
## common.gd.
## Stadion Narodowy's grass embankment (2026-11-01): the old Stadion Dziesięciolecia's earth
## bank below the promenade, bare ground in the map, in one band per gap between two masts
## (`_find_embankment`). map_builder's _build_areas lays them as grass under every mapped area,
## so the plazas, lawns, steps, paths and roads on the bank stay on top.
var embankment: Array[PackedVector2Array] = []

# --- from landmarks/railway.gd ----------------------------------------------------------------------

const POW_CUT_LIGHT := Color("#ddeeff")   # the stair soffit and platform lip at the upper pavilion
const POW_LOW_C := Vector2(401.3, -8.8)   # the round pavilion's true circle centre (OSM fit r=8.56 m, RMSE 0.08 m, confirmed on 3D Tiles top)

## Selects the filmed terrace layout before the runtime landmark meshes are built.
static var powisle_reel_terrace := false

const POW_DRUM_R := 5.2        # the glass drum's radius (overhang ~3.4 m under the r 8.6 m saucer; street photos & OSM)


const POW_STAGE_DEG := 8.0     # the stage's direction from the saucer's middle (degrees from +x to +z): east, keeping
                               # the stage at (410.0, -7.6) under the canopy's east rim with the dance floor clear of chairs


const POW_STAGE_R := 8.8       # its middle from the saucer's (back tucked under the r 8.6 m rim, front open to the terrace)


const POW_STAGE_HU := 1.45     # half its depth (out) and width (across)


const POW_STAGE_HV := 3.4


const POW_STAGE_H := 0.55


const POW_CROWD_R := 14.0      # the standing audience: out to here, in a fan this wide (degrees)


const POW_CROWD_SPAN := 48.0


const POW_CROWD_MAX := 48


const POW_CHAIR_R := 14.8      # the deck chairs' first arc behind the standing audience, between these directions


const POW_CHAIR_DEG := Vector2(-24.0, 22.0)


## The café tables: direction (degrees), distance from the saucer's middle, chairs round it.
const POW_TABLES := [[-40.0, 12.8, 4], [-52.0, 12.2, 3], [-64.0, 13.6, 4], [-46.0, 15.8, 2], [-58.0, 15.6, 3], [68.0, 11.4, 3]]


## The round pavilion's floor: the lowest ground under its drum (the landmark and the crowds
## stand on it alike).
static func powisle_floor(m: Object) -> float:
	if m == null or not m.has_method("terrain_height"):
		return 0.0
	var g := INF
	for k in 8:
		var p := POW_LOW_C + Vector2.from_angle(TAU * k / 8.0) * POW_DRUM_R
		g = minf(g, float(m.call("terrain_height", p.x, p.y)))
	return g


## The jazz evenings' plan (F, 2026-11-06), the same for the model (the stage, the deck chairs,
## the tables) and crowds.gd (the band on the stage, the audience in front, sitters in the deck
## chairs and at the tables). Angles round the saucer's middle in the map's plan (degrees from
## +x towards +z): the stage under the canopy's edge towards Kruczkowskiego, the standing
## audience out in front of it, the deck chairs facing it on the camera's side, the café tables
## to the south-west. Stage local: u out from the saucer's middle, v across.
static func powisle_jazz_plan() -> Dictionary:
	var c := POW_LOW_C
	var sd := Vector2.from_angle(deg_to_rad(POW_STAGE_DEG))
	var sv := Vector2(-sd.y, sd.x)
	var sc := c + sd * POW_STAGE_R
	var stage := PackedVector2Array([sc - sd * POW_STAGE_HU - sv * POW_STAGE_HV, sc + sd * POW_STAGE_HU - sv * POW_STAGE_HV,
			sc + sd * POW_STAGE_HU + sv * POW_STAGE_HV, sc - sd * POW_STAGE_HU + sv * POW_STAGE_HV])
	var face_out := atan2(-sd.x, -sd.y)   # a figure's yaw facing out from the stage (crowds.gd)
	# The band: bass, piano (sitting at the upright, its back to the saucer), drums (sitting), vibraphone.
	var band: Array = []
	# [u, v, sits, faces in]: the pianist faces the upright behind him, the others the audience.
	for b: Array in [[0.7, -2.2, 0, false], [0.0, -0.4, 1, true], [-0.1, 2.3, 1, false], [0.7, 1.0, 0, false]]:
		band.append([sc + sd * float(b[0]) + sv * float(b[1]), face_out + (PI if bool(b[3]) else 0.0), int(b[2])])
	var front := c + sd * (POW_STAGE_R + POW_STAGE_HU)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1963
	var standing: Array = []
	var rr := POW_STAGE_R + POW_STAGE_HU + 1.4
	while rr < POW_CROWD_R:
		var span := deg_to_rad(POW_CROWD_SPAN) * (0.55 + 0.45 * (rr - POW_STAGE_R) / (POW_CROWD_R - POW_STAGE_R))
		var n := maxi(3, int(span * rr / 0.85))
		for i in n:
			var a := deg_to_rad(POW_STAGE_DEG) + (float(i) / maxf(n - 1, 1) - 0.5) * span + rng.randf_range(-0.03, 0.03)
			var p := c + Vector2.from_angle(a) * (rr + rng.randf_range(-0.25, 0.25))
			var to := front - p
			standing.append([p, atan2(-to.x, -to.y) + rng.randf_range(-0.35, 0.35)])
		rr += 1.0
	standing.resize(mini(standing.size(), POW_CROWD_MAX))
	# The deck chairs, in two arcs facing the stage.
	var chairs: Array = []
	for arc: Array in [[POW_CHAIR_R, 6], [POW_CHAIR_R + 2.2, 7]]:
		var n: int = arc[1]
		for i in n:
			var a := deg_to_rad(lerpf(POW_CHAIR_DEG.x, POW_CHAIR_DEG.y, (float(i) + 0.5 * (n % 2)) / float(n)))
			var p := c + Vector2.from_angle(a) * float(arc[0])
			var to := (front - p).normalized()
			chairs.append([p, to])
	# The café tables, each with two to four folding chairs round it.
	var tables: Array = []
	var seats: Array = []
	for t: Array in POW_TABLES:
		var p := c + Vector2.from_angle(deg_to_rad(float(t[0]))) * float(t[1])
		var spin := rng.randf_range(0.0, PI * 0.5)
		tables.append([p, spin])
		for k in int(t[2]):
			var a := spin + TAU * k / float(t[2])
			var q := p + Vector2.from_angle(a) * 0.62
			var to := p - q
			seats.append([q, atan2(-to.x, -to.y), to.normalized()])
	return {"stage": stage, "centre": sc, "out": sd, "across": sv, "band": band, "standing": standing,
			"chairs": chairs, "tables": tables, "seats": seats}

# --- from landmarks/river.gd ------------------------------------------------------------------------

# --- The Powiśle boulevards: the riverside Syrenka, Dworzec Wodny, Kaskada (2026-11-01) -----------

## The Powiśle Syrenka (spec docs/landmarks/specs/syrenka_powisle.md; rebuilt 2026-12-23 from
## street photos, the GUGiK orthophoto and the monument's record): she stands at the edge of the upper
## boulevard by Centrum Nauki Kopernik, over Tunel Wisłostrady, where the ground drops to the
## lower boulevard by the river, 17 m north-west of the metro's stair. Ludwika Nitschowa's 2.75 m
## bronze kneels on a low pedestal in a sandstone fountain basin (5.1 m in all); the basin's
## front is a rough sandstone wall down to the plaza with three arches of falling water and a
## water strip at its foot, cobbled slopes either side. Measured on the
## orthophoto (52.24027 N, 21.03209 E) and OSM's basin (the mapped `water` ring and its stone
## wall, 10.2 x 4.8 m: the frame below is that ring's centre and axes, so the basin covers the map's
## pond); she looks along the bank to Most Świętokrzyski (street photos, 2026-12-23). Until 2026-11-20 she stood 48 m
## east on the lower promenade, where the bake's guessed point (OSM maps no artwork there) had
## put her egg.
const POWISLE_SYRENKA := Vector2(550.8, -692.0)


## Down the slope (u: to the lower boulevard and the river) and along the edge (v: her right).
const POWISLE_SYRENKA_FWD := Vector2(0.755, -0.656)


const POWISLE_SYRENKA_YAW := -0.855  # atan2(-fwd.x, -fwd.y), as eggs.gd turns her node


## Where the figure stands in her basin (a touch north-west of the middle: the 3D view and a street photo from
## the river side; the aerial leans). Here and not in river.gd, as eggs.gd reads it.
const POWISLE_FIGURE_U := -0.5
const POWISLE_FIGURE_V := -0.3


## The stations whose open wells are SUNKEN entries of their own site (Metro Centrum's north exits
## on Marszałkowska, Rondo ONZ, Rondo Daszyńskiego, Ratusz Arsenał, Nowy Świat-Uniwersytet,
## Politechnika, Centrum Nauki Kopernik): each site's box round its wells. Here and
## not in centre.gd, as storefronts.gd reads it.
const METRO_WELLS_BOXES := {
	"mw_cen": [Vector2(-968.3, 165.2), Vector2(-909.2, 219.1)],
	"mw_onz": [Vector2(-1829.3, 25.4), Vector2(-1681.3, 177.7)],
	"mw_dasz": [Vector2(-2894.8, 409.1), Vector2(-2737.0, 489.7)],
	"mw_ratusz": [Vector2(-1597.8, -1258.1), Vector2(-1499.8, -1115.0)],
	"mw_nsu": [Vector2(-551.9, -310.7), Vector2(-498.8, -274.4)],
	"mw_poli": [Vector2(-601.1, 1576.3), Vector2(-550.9, 1629.8)],
	"mw_cnk": [Vector2(427.7, -649.6), Vector2(486.0, -614.0)],
	"mw_varso": [Vector2(-1601.0, 585.0), Vector2(-1545.0, 694.0)],
}


const BARGE_FREEBOARD := 1.0   # the deck over the water


## An outline's smallest oriented box: [centre, u axis (the long one), v axis, half u, half v].
static func _barge_frame(poly: PackedVector2Array) -> Array:
	var best := INF
	var out: Array = []
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() < 0.5:
			continue
		var a := e.normalized()
		var b := Vector2(-a.y, a.x)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for p in poly:
			var l := Vector2(p.dot(a), p.dot(b))
			lo = Vector2(minf(lo.x, l.x), minf(lo.y, l.y))
			hi = Vector2(maxf(hi.x, l.x), maxf(hi.y, l.y))
		var size := hi - lo
		if size.x * size.y >= best:
			continue
		best = size.x * size.y
		var c := a * (lo.x + hi.x) * 0.5 + b * (lo.y + hi.y) * 0.5
		if size.x >= size.y:
			out = [c, a, b, size.x * 0.5, size.y * 0.5]
		else:
			out = [c, b, -a, size.y * 0.5, size.x * 0.5]
	return out


## Roughly towards the river on the left bank's run past Powiśle (plan).
const BULWAR_RIVER := Vector2(0.747, -0.665)
## Roughly north-west along the boulevard (towards the Wisłostrada tunnel's mouth by BUW).
const PT_NORTH_WEST := Vector2(-0.665, -0.747)


## Pawilon Tańca's frame (the outline's box, v towards the river) with -u at the NORTH-WEST end:
## Palomka's terrace, its sails, the café glazing and the MUZEUM letters stand at the tunnel end
## (Cesium 3D Tiles orbits and face views, 2026-12-10; F's photo looks south-east past them to Most
## Świętokrzyski). The builders draw them at -u, so `a` is turned to the south-east, which mirrors
## the frame (left-handed): every face sets its own normal and `_tri` winds by it, so only the
## lettering has to read the other way (`_build_pawilon_tanca`). Used by the site, its builder and
## the crowd's `palomka_plan`, so the guests sit where the chairs are.
static func pawilon_frame(poly: PackedVector2Array) -> Array:
	var f := _barge_frame(poly)
	if f.is_empty():
		return f
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	if b.dot(BULWAR_RIVER) < 0.0:
		b = -b
	if a.dot(PT_NORTH_WEST) > 0.0:
		a = -a
	return [f[0], a, b, f[3], f[4]]


## Plan E, from path 3233 towards 3774. Both the seats and the cheeks use these centre lines.
const SOLEC_FLIGHTS := [
	[Vector2(802.2, -424.6), Vector2(795.9, -420)],
	[Vector2(848.6, -359.6), Vector2(842.1, -355.1)],
	[Vector2(862.7, -339.8), Vector2(856.4, -335.3)],
	[Vector2(877.2, -319.6), Vector2(870.8, -315)],
	[Vector2(906.1, -279.1), Vector2(899.7, -274.5)],
	[Vector2(919.6, -257.8), Vector2(914.7, -254.4)],
	[Vector2(925.7, -248.7), Vector2(920.7, -245.2)],
	[Vector2(936.1, -232.7), Vector2(931, -229.4)],
	[Vector2(967.9, -178.1), Vector2(962.5, -175.1)],
]


## The OSM walking flights inside the band (centrum.json `steps`, the two ends of each, measured 2026-11-19),
## frozen here so the builder and the crowd's seats plan (static, no map) cut the same gaps.
const SCHODKI_FLIGHTS := [
	[Vector2(475.1, -842.5), Vector2(468.6, -830.2)], [Vector2(382.5, -929.6), Vector2(374.6, -923.1)],
	[Vector2(443.5, -874.5), Vector2(434.2, -865.4)], [Vector2(503.4, -814.0), Vector2(499.4, -808.4)],
	[Vector2(492.8, -824.5), Vector2(488.3, -819.9)], [Vector2(484.1, -833.4), Vector2(473.6, -825.2)],
	[Vector2(463.0, -854.6), Vector2(456.5, -842.7)], [Vector2(452.7, -865.0), Vector2(441.4, -858.1)],
	[Vector2(512.6, -803.6), Vector2(499.4, -798.0)], [Vector2(488.3, -819.9), Vector2(483.3, -815.1)],
	[Vector2(499.4, -808.4), Vector2(495.3, -802.4)], [Vector2(521.2, -794.3), Vector2(510.4, -786.3)],
	# Punkt widokowy (2026-12-11): the walking stairs through its seat flight (OSM's 253.0,-1006.5 to
	# 249.1,-1004.4, squared to the flight) and through its landing's rows.
	[Vector2(252.5, -1007.0), Vector2(249.6, -1003.9)], [Vector2(265.1, -989.9), Vector2(260.9, -987.8)],
	# The Patton quay steps (2026-12-11, SUNKEN `pw_quay_steps`, `pw_quay_low`): the full-height stair along the
	# plaza's north-west wall (F's oblique; frame u -32.7, v 14.6 to 21.7, its 3 m ends reaching the top edge and
	# the quay), and OSM's flight 677 by the barge (u -71.15) from the walkway down the lower rows to the quay.
	[Vector2(255.6, -1032.8), Vector2(260.3, -1038.0)], [Vector2(232.7, -1064.8), Vector2(233.4, -1065.5)],
	# The boulevard by the Syrenka (2026-12-23, SUNKEN `bs_*`): OSM's flights 681 at the west rows' end, 665 + 2008
	# and 666 by the white barge, 667 by Kaskada, squared to the rows.
	[Vector2(602.4, -694.6), Vector2(606.2, -697.9)], [Vector2(671.9, -592.4), Vector2(679.6, -598.0)],
	[Vector2(680.4, -581.0), Vector2(688.1, -586.6)], [Vector2(738.0, -501.9), Vector2(745.7, -507.5)],
]


const SCHODKI_CUT_W := 2.4     # a walking stair's width


## The walking stairs' outlines: each OSM flight a 2.4 m wide strip along its line, 3 m past both ends,
## flights that overlap (a concrete foot and a wooden top) merged into one.
static func schodki_cuts(flights := SCHODKI_FLIGHTS) -> Array[PackedVector2Array]:
	var merged: Array[PackedVector2Array] = []
	for f: Array in flights:
		var p0: Vector2 = f[0]
		var p1: Vector2 = f[1]
		var d := (p1 - p0).normalized()
		var half := Vector2(-d.y, d.x) * SCHODKI_CUT_W * 0.5
		var a := p0 - d * 3.0
		var b := p1 + d * 3.0
		var cur := PackedVector2Array([a - half, b - half, b + half, a + half])
		var rest: Array[PackedVector2Array] = []
		for m: PackedVector2Array in merged:
			var u := Geometry2D.merge_polygons(cur, m)
			if u.size() == 1 and not Geometry2D.is_polygon_clockwise(u[0]):
				cur = u[0]
			else:
				rest.append(m)
		rest.append(cur)
		merged = rest
	return merged


## The band's frame for one SUNKEN entry: a, d (the way down, a to b), side, the ring's lateral reach.
static func _schodki_frame(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Dictionary:
	var d := (b - a).normalized()
	var side := Vector2(-d.y, d.x)
	var lo := INF
	var hi := -INF
	for q in ring:
		lo = minf(lo, (q - a).dot(side))
		hi = maxf(hi, (q - a).dot(side))
	return {"a": a, "d": d, "side": side, "lo": lo - 2.0, "hi": hi + 2.0, "reach": a.distance_to(b)}


## The seats plan for crowds.gd, one SUNKEN entry (`schodki_wisla`, `schodki_wisla_w`): {"seats": [[point, yaw,
## tread k, group]], "standing": [[point, yaw]] on the quay, "centre", "stair": key, "n": rows, "guitar": a seat
## on a middle row}. Groups of 2-7 about 0.6 m apart with 1-3 m between them on every tread row, none within
## 1 m of a walking stair, facing the water; tread k's top is lerp(ha, hb, k / n) (`_schodki_band`).
static func schodki_plan(e: Dictionary) -> Dictionary:
	if e.is_empty():
		return {"seats": [], "standing": [], "centre": Vector2.ZERO, "stair": "", "n": 1, "guitar": Vector2.ZERO}
	var ring := PackedVector2Array(e["ring"])
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var f := _schodki_frame(ring, a, b)
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var length: float = f["reach"]
	var n := int(e["rows"])
	var tread := length / n
	var yaw := atan2(-d.x, -d.y)
	var grown: Array[PackedVector2Array] = []
	for c: PackedVector2Array in schodki_cuts(SOLEC_FLIGHTS if e.get("site") == "bulwar_solec" else SCHODKI_FLIGHTS):
		var g := Geometry2D.offset_polygon(c, 1.0, Geometry2D.JOIN_MITER)
		grown.append(g[0] if not g.is_empty() else c)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1968 + int(absf(a.x))
	var seats: Array = []
	var gid := 0
	for k in n:
		var line := PackedVector2Array([a + d * ((k + 0.62) * tread) + side * float(f["lo"]),
				a + d * ((k + 0.62) * tread) + side * float(f["hi"])])
		for run: Array in _schodki_runs(line, ring, grown):
			var origin: Vector2 = run[0]
			var way: Vector2 = (run[1] as Vector2) - origin
			var reach := way.length()
			way /= maxf(reach, 0.001)
			var x := rng.randf_range(0.3, 1.5)
			while x < reach - 0.6:
				var size := mini([2, 2, 3, 3, 4, 4, 5, 6, 7][rng.randi() % 9], int((reach - x) / 0.6))
				if size < 2:
					break
				if rng.randf() < 0.7:
					for i in size:
						var p := origin + way * (x + i * 0.6) + d * rng.randf_range(-0.08, 0.08)
						seats.append([p, yaw + rng.randf_range(-0.4, 0.4), k, gid])
					gid += 1
				x += size * 0.6 + rng.randf_range(1.0, 3.0)
	# The quay: small standing groups 1.1 m past the foot line.
	var standing: Array = []
	var qline := PackedVector2Array([a + d * (length + 1.1) + side * float(f["lo"]), a + d * (length + 1.1) + side * float(f["hi"])])
	for run: Array in _schodki_runs(qline, ring, grown):
		var origin: Vector2 = run[0]
		var way: Vector2 = (run[1] as Vector2) - origin
		var reach := way.length()
		way /= maxf(reach, 0.001)
		var x := rng.randf_range(0.5, 3.0)
		while x < reach - 0.7:
			var size := mini(rng.randi_range(2, 5), int((reach - x) / 0.7))
			if size < 2:
				break
			for i in size:
				standing.append([origin + way * (x + i * 0.7), yaw + rng.randf_range(-0.4, 0.4)])
			x += size * 0.7 + rng.randf_range(3.0, 8.0)
	# The guitarist: on the fifth row, a few metres along from the axis, clear of a stair.
	var guitar := a + d * (4.62 * tread)
	for x: float in [2.0, 3.0, 4.0, 5.0, 6.0, -3.0, -4.0, -5.0, 8.0, 10.0]:
		var cand := a + d * (4.62 * tread) + side * x
		var clear := Geometry2D.is_point_in_polygon(cand, ring)
		for c: PackedVector2Array in grown:
			if Geometry2D.is_point_in_polygon(cand, c):
				clear = false
		if clear:
			guitar = cand
			break
	return {"seats": seats, "standing": standing, "centre": (a + b) * 0.5, "stair": str(e["key"]), "n": n, "guitar": guitar}


## The parts of `line` inside `ring` and outside every cut, as [from, to] pairs of at least 1 m.
static func _schodki_runs(line: PackedVector2Array, ring: PackedVector2Array, cuts: Array[PackedVector2Array]) -> Array:
	var runs: Array = []
	var inside: Array = Geometry2D.intersect_polyline_with_polygon(line, ring)
	for seg: PackedVector2Array in inside:
		var pieces: Array = [seg]
		for c: PackedVector2Array in cuts:
			var next: Array = []
			for pc: PackedVector2Array in pieces:
				next.append_array(Geometry2D.clip_polyline_with_polygon(pc, c))
			pieces = next
		for pc: PackedVector2Array in pieces:
			if pc.size() >= 2 and pc[0].distance_to(pc[pc.size() - 1]) >= 1.0:
				runs.append([pc[0], pc[pc.size() - 1]])
	return runs


const BBC_SAND := Color("#d9c493")


## The six barge bars. Each: where it lies (snapped to the river's bank), length, width, hull,
## antifouling band, deck, the hall (its span as fractions of the length, height, wall, roof,
## glass), umbrellas, tables, seats, the neon word and tube, the round logo, and flags: sand (a
## floating beach), canopy, stages, pallets (pallet sofas), lez (leżaki), lamps (industrial lamps),
## plants (potted palms).
## Bar barges taken off the river, kept here to bring back: NOWA FALKA was built 2026-11-19 from F's
## aerial of the Pawilon ("a long dark hall, a sand deck full of white umbrellas"), which was the Bella
## Wiślana pavilion and its sand deck on the quay; F's 2026 aerial (refs/bella) and the 3D Tiles show no barge
## off the Patton steps (F 2026-12-11: the dark hull in front of the steps). No site, no plan, no guests.
const BBC_GONE := ["barka_nowa_falka"]
const BBC_BARGES := {
	# F's aerial photo of the Pawilon: a long dark hall under a flat roof, a sand-coloured deck
	# full of white umbrellas and tables (Nowa Fala and Marina's neighbour, here the parody).
	"barka_nowa_falka": {"at": Vector2(231.0, -1089.0), "len": 70.0, "wid": 12.0, "hull": Color("#2d3136"), "band": Color("#6b2a24"),
			"deck": BBC_SAND, "hall": Vector2(0.05, 0.60), "hall_h": 3.4, "wall": Color("#2b2f34"), "roof": Color("#23262a"),
			"glass": Color("#5a7480"), "brella": Color("#f4f2ea"), "top": Color("#4b3a2e"), "seat": Color("#3a3029"),
			"word": "NOWA FALKA", "tube": Color(1.0, 0.8, 0.45), "logo": Color(1.0, 0.82, 0.5), "plants": 6, "sand": true},
	# Barka Wynurzenie: a canopied floating bar by a gangplank, pallet sofas, lanterns.
	"barka_zanurzenie": {"at": Vector2(470.0, -800.0), "len": 22.0, "wid": 7.4, "hull": Color("#3b3027"), "band": Color("#2a2f2a"),
			"deck": Color("#8a6a4c"), "hall": Vector2(0.0, 0.26), "hall_h": 2.8, "wall": Color("#4a3a2e"), "roof": Color("#3a2f27"),
			"glass": Color("#c79a5c"), "brella": Color("#d9d2bd"), "top": Color("#5a4535"), "seat": Color("#8a6a4c"),
			"word": "ZANURZENIE", "tube": Color(0.45, 1.0, 0.75), "logo": Color(0.45, 1.0, 0.75), "canopy": true, "pallets": true, "plants": 2},
	# WIR: a minimal timber platform, pallet furniture, leżaki and industrial lamps.
	"barka_wirek": {"at": Vector2(455.0, -880.0), "len": 26.0, "wid": 8.6, "hull": Color("#4a4f55"), "band": Color("#2f3338"),
			"deck": Color("#a37a52"), "hall": Vector2(0.0, 0.20), "hall_h": 2.7, "wall": Color("#3b3f44"), "roof": Color("#2a2d31"),
			"glass": Color("#d6a35c"), "brella": Color("#c8452f"), "top": Color("#7a5b3e"), "seat": Color("#c8a574"),
			"word": "WIREK", "tube": Color(1.0, 0.6, 0.25), "logo": Color(1.0, 0.6, 0.25), "pallets": true, "lez": true, "lamps": true, "plants": 0},
	# Kalima: a floating beach by Dworzec Wodny, sand underfoot, loungers, a raw whitewashed bar.
	"barka_kalmar": {"at": Vector2(592.0, -712.0), "len": 38.0, "wid": 12.0, "hull": Color("#868b90"), "band": Color("#4a4f55"),
			"deck": Color("#dcc79a"), "hall": Vector2(0.40, 0.58), "hall_h": 2.9, "wall": Color("#e8e1cf"), "roof": Color("#a37a52"),
			"glass": Color("#a8c4cc"), "brella": Color("#2f6fb0"), "top": Color("#a37a52"), "seat": Color("#ece6d4"),
			"word": "KALMAR", "tube": Color(1.0, 0.55, 0.35), "logo": Color(1.0, 0.55, 0.35), "sand": true, "lez": true, "plants": 5},
	# BarKa: the white flat-topped barge with two stages and a lounge, beside Kaskada.
	"barka_barkas": {"at": Vector2(705.0, -562.0), "len": 42.0, "wid": 10.0, "hull": Color("#f1f2ef"), "band": Color("#1d3557"),
			"deck": Color("#cdbb99"), "hall": Vector2(0.30, 0.76), "hall_h": 3.0, "wall": Color("#f4f4f1"), "roof": Color("#f4f4f1"),
			"glass": Color("#7d98a4"), "brella": Color("#f2f0ea"), "top": Color("#5a4535"), "seat": Color("#1d3557"),
			"word": "BARKAS", "tube": Color(0.3, 0.85, 1.0), "logo": Color(0.3, 0.85, 1.0), "stages": true, "plants": 4},
}


var _bbc_lvl := 0


## The largest water area of a map's data (static: the seat plans use it too).
static func bbc_river_of(map_data: Dictionary) -> PackedVector2Array:
	var best := 0
	var ring := PackedVector2Array()
	for ar in map_data.get("areas", []):
		if str(ar.get("k", "")) != "water":
			continue
		var q := PackedVector2Array()
		var flat: Array = ar["p"]
		for i in range(0, flat.size() - 1, 2):
			q.append(Vector2(flat[i], flat[i + 1]))
		if q.size() > best:
			best = q.size()
			ring = q
	return ring


## `_bbc_shore` on a given river ring (static: the seat plans of phase D run it from the map data).
static func bbc_shore_in(ring: PackedVector2Array, at: Vector2) -> Array:
	var n := ring.size()
	if n < 8:
		return []
	var bi := 0
	var bd := INF
	for i in n:
		var d := ring[i].distance_squared_to(at)
		if d < bd:
			bd = d
			bi = i
	var fwd := bi
	var acc := 0.0
	while acc < 20.0:
		var nx := (fwd + 1) % n
		acc += ring[fwd].distance_to(ring[nx])
		fwd = nx
		if fwd == bi:
			break
	var back := bi
	acc = 0.0
	while acc < 20.0:
		var pv := (back - 1 + n) % n
		acc += ring[back].distance_to(ring[pv])
		back = pv
		if back == bi:
			break
	var t := (ring[fwd] - ring[back]).normalized()
	var pt := ring[back] + t * (at - ring[back]).dot(t)
	var nrm := Vector2(-t.y, t.x)
	if not Geometry2D.is_point_in_polygon(pt + nrm * 4.0, ring):
		nrm = -nrm
	return [pt, t, nrm]


# --- Zachodni Brzeżek (a parody of Zachodni Brzeg) -----------------------------------------------

## The bar on the river side of the rowing club's block (Wioślarska; OSM `Warszawskie Towarzystwo
## Wioślarska` is the glass block by The Tides): a grey concrete ground floor with big white letters
## on its fascia, glass doors between concrete piers, a glass balustrade on its roof terrace, a wide
## timber deck before it with dark tables, blue-cushioned benches and palms in wooden barrels (F's
## photo). The place is not sure (the inventory says "ground floor of The Tides"): the block's
## river face is the nearest real wall to the pin, spec docs/landmarks/specs/zachodni_brzezek.md.
const ZBZ_NAME := "Warszawskie Towarzystwo Wioślarskie"


const ZBZ_RIVER := Vector2(0.86, -0.51)


const ZBZ_H := 4.2


const ZBZ_DEPTH := 4.3


# --- Płyta Desantu: the beach bars by Most Poniatowskiego -----------------------------------------

## The sand below the Poniatowski bridge's left bank: three beach bars (the inventory's Pomost 511,
## Fala and Grunt i Woda, here POMOST 411, FALKA and WODNIK): each a timber bar hut with a lit
## hatch and its name in neon, a plank deck, tables under parasols and leżaki on the sand, bulbs;
## the first also has a floating dock. Placed by the inventory's pins, snapped to the river's bank.
const PLYTA_BARS := [[Vector2(1344.0, 559.0), "POMOST 411", true], [Vector2(1330.0, 500.0), "FALKA", false],
		[Vector2(1246.0, 357.0), "WODNIK", false]]


# --- Phase D (2026-11-19): who sits where on the terraces, decks and barges ----------------------------
# One static plan per builder above, for crowds.gd (kind "bar"): the same layout the builder lays, as
# seat points [point, yaw, height] (a sitter on his chair, facing his table), standing guests and the
# bar staff. Static and from the map data alone (the prebuilt city has no builder at run time).

## The seat heights of the Phase C furniture: a café chair's seat, a bench's cushion, a leżak, a pallet sofa.
const BAR_CHAIR_H := 0.46


const BAR_BENCH_H := 0.44


const BAR_LEZAK_H := 0.28


const BAR_SOFA_H := 0.52


## A seat at local (u, v) of frame `f` ([origin, u axis, v axis]) at height `y`, facing local (du, dv).
static func _bar_seat(f: Array, u: float, v: float, y: float, du: float, dv: float) -> Array:
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var face := a * du + b * dv
	return [(f[0] as Vector2) + a * u + b * v, atan2(-face.x, -face.y), y]


## The lowest ground (`ground` Callable (x, z) -> metres) under local points of the frame.
static func _bar_low(f: Array, pts: Array, ground: Callable) -> float:
	var g := INF
	for l: Vector2 in pts:
		var p: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * l.x + (f[2] as Vector2) * l.y
		g = minf(g, float(ground.call(p.x, p.y)))
	return g if g < INF else 0.0


static func _bar_corners(cu: float, cv: float, hu: float, hv: float) -> Array:
	return [Vector2(cu - hu, cv - hv), Vector2(cu + hu, cv - hv), Vector2(cu + hu, cv + hv), Vector2(cu - hu, cv + hv)]


## The four sitters of a table with two cushioned benches (`_bbc_set`): two on each bench facing the table.
static func _bar_bench_seats(f: Array, u: float, v: float, y: float, out: Array) -> void:
	for du: float in [-0.22, 0.22]:
		out.append(_bar_seat(f, u + du, v - 0.78, y + BAR_BENCH_H, 0.0, 1.0))
		out.append(_bar_seat(f, u + du, v + 0.78, y + BAR_BENCH_H, 0.0, -1.0))


## An empty plan: seats, standing guests, staff (each [point, yaw, height]) and the site's centre.
static func _bar_plan(f: Array, seats: Array, standing: Array, staff: Array) -> Dictionary:
	return {"seats": seats, "standing": standing, "staff": staff, "centre": f[0]}


## The leżaki on the lawn past Palomka's end deck (local u, v in `pawilon_frame`, f = [origin, a, b]):
## scattered loosely over the lawn (a fixed hash jitter, so the build and the crowd plan agree), never on a
## mapped path (2 m clear of its centreline) or closer than 1.6 m to another (F, 2026-12-10). Shared by the
## build and the crowd plan.
static func palomka_lezaki(mapped: Dictionary, f: Array, hu: float) -> Array[Vector2]:
	var o: Vector2 = f[0]
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var segs: Array = []
	for pth: Dictionary in mapped.get("paths", []):
		var flat: Array = pth.get("p", [])
		var clear: float = float(pth.get("w", 2.0)) * 0.5 + 1.0
		for i in range(0, flat.size() - 3, 2):
			var p0 := Vector2(flat[i], flat[i + 1])
			var p1 := Vector2(flat[i + 2], flat[i + 3])
			if p0.distance_to(o) < 120.0 or p1.distance_to(o) < 120.0:
				segs.append([p0, p1, clear])
	var out: Array[Vector2] = []
	for k in 60:
		var h1 := fposmod(sin(float(k) * 12.9898) * 43758.5453, 1.0)
		var h2 := fposmod(sin(float(k) * 78.233 + 1.7) * 24634.6345, 1.0)
		var c := Vector2(-hu - 9.5 - h1 * 12.0, -8.0 + h2 * 15.0)
		var w := o + a * c.x + b * c.y
		var ok := true
		for sg: Array in segs:
			if w.distance_to(Geometry2D.get_closest_point_to_segment(w, sg[0], sg[1])) < float(sg[2]):
				ok = false
				break
		if ok:
			for q: Vector2 in out:
				if q.distance_to(c) < 1.6:
					ok = false
					break
		if ok:
			out.append(c)
		if out.size() >= 16:
			break
	return out


## Palomka's plan (`_bbc_palomka`): the 13 café sets (a chair each side of the table), guests at the
## counter, one barman behind it. Frame: the pavilion's box, v towards the river.
static func palomka_plan(data: Dictionary, ground: Callable) -> Dictionary:
	var q := PackedVector2Array()
	for l in data.get("landmarks", []):
		if l["name"] == "Pawilon Tańca":
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				q.append(Vector2(flat[i], flat[i + 1]))
			break
	if q.size() < 3:
		return {}
	var bf := pawilon_frame(q)
	if bf.is_empty():
		return {}
	var a: Vector2 = bf[1]
	var b: Vector2 = bf[2]
	var f: Array = [bf[0], a, b]
	var hu: float = bf[3]
	var hv: float = bf[4]
	var tg := _bar_low(f, _bar_corners(0.0, 0.0, hu, hv), ground)
	for c: Vector2 in [Vector2(-hu - 8.0, -hv + 1.0), Vector2(-hu - 0.4, -hv + 1.0), Vector2(-hu - 0.4, hv + 6.0),
			Vector2(-hu - 8.0, hv + 6.0), Vector2(-hu + 12.0, hv + 0.4), Vector2(-hu + 12.0, hv + 6.0)]:
		var p: Vector2 = (f[0] as Vector2) + a * c.x + b * c.y
		tg = maxf(tg, float(ground.call(p.x, p.y)))
	var y := tg + 0.3
	var seats: Array = []
	var sets: Array[Vector2] = []
	for cu: float in [-hu - 2.2, -hu - 4.7, -hu - 7.0]:
		for cv: float in [-5.0, 0.0, 5.0]:
			if cv == 0.0 and cu > -hu - 3.0:
				continue
			sets.append(Vector2(cu, cv))
	for k in 5:
		sets.append(Vector2(-hu + 1.5 + 2.3 * float(k), hv + 3.0))
	for st: Vector2 in sets:
		seats.append(_bar_seat(f, st.x, st.y - 0.75, y + BAR_CHAIR_H, 0.0, 1.0))
		seats.append(_bar_seat(f, st.x, st.y + 0.75, y + BAR_CHAIR_H, 0.0, -1.0))
	# The bar stands against the end wall (counter u -hu-0.75 to -hu-1.35, v 1.9 to 4.7): guests at its
	# front, the barman between it and the slatted screen.
	var n := 0
	for c: Vector2 in palomka_lezaki(data, f, hu):
		n += 1
		if n % 4 == 0:
			continue
		var gp: Vector2 = (f[0] as Vector2) + a * c.x + b * c.y
		seats.append(_bar_seat(f, c.x, c.y, float(ground.call(gp.x, gp.y)) + BAR_LEZAK_H, 0.0, 1.0))
	var standing: Array = [_bar_seat(f, -hu - 1.75, 2.5, y, 1.0, 0.0), _bar_seat(f, -hu - 1.75, 3.6, y, 1.0, 0.0)]
	var staff: Array = [_bar_seat(f, -hu - 0.48, 3.3, y, -1.0, 0.0)]
	return _bar_plan(f, seats, standing, staff)


## Zachodni Brzeżek's plan (`_build_zachodni_brzezek`): the deck's tables with their benches, the four
## tables of the roof terrace, a waiter on the deck. Frame: the club's river face.
## Boskajola's terrace at BUW's Lipowa corner (powisle.gd `_buw_cafe`; F, 2026-11-20 and 2026-12-10 "enlarge it"):
## BUW_ROUND_* the outline's corner arc, BUW_CAFE_* the Lipowa strip's frame (moved here so the crowd plan reads them).
const BUW_ROUND_C := Vector2(158.2, -945.0)
const BUW_ROUND_R := 4.5
const BUW_ROUND_IN := Vector2(-0.978, -0.207)   # into the building along the corner's bisector
## The stone portal's way out (F, 2026-12-11; powisle.gd `_buw_portal`): the middle of the corner's arc, 33 degrees.
const BUW_PORTAL_DIR := Vector2(0.835, 0.55)
## SYRENKA, the ice-cream café in the ground floor of the north-west white block on Wybrzeże Kościuszkowskie
## (F, 2026-12-11, v4 pin 4; leszczynska.gd `_wk_a_lodziarnia`, crowds.gd WK_LODY_ID): its serving hatch at
## u WK_LODY_U along the block's street front (WK_A_FROM to WK_A_TO there), the hatch's world point, the
## front's direction (u growing north-west) and the way out to the street. The queue runs along -u.
const WK_LODY_U := 112.6
const WK_LODY_GATE := Vector2(186.53, -911.75)
const WK_LODY_ALONG := Vector2(-0.6107, -0.7919)
const WK_LODY_OUT := Vector2(0.7919, -0.6107)
const BUW_CAFE_ALONG := Vector2(-0.892, 0.451)   # along Lipowa, away from the corner
const BUW_CAFE_OUT := Vector2(0.451, 0.892)      # out of the Lipowa front
const BUW_CAFE_FROM := Vector2(157.9, -940.2)    # the arc's end on Lipowa
const BOSK_LIPOWA_LEN := 24.0
## The Wybrzeże side of the corner: along that front away from the corner, and out of it.
const BOSK_WYB_ALONG := Vector2(-0.451, -0.892)
const BOSK_WYB_OUT := Vector2(0.892, -0.451)


## Boskajola's tables: [centre (x, z), along, out, on its own ground]: six under umbrellas on the Lipowa strip,
## three on the Wybrzeże side and one each side of the stone portal, each on its own ground sample (Lipowa slopes).
static func boskajola_tables() -> Array:
	var out: Array = []
	for k in 6:
		out.append([BUW_CAFE_FROM + BUW_CAFE_ALONG * (3.0 + 3.7 * float(k)) + BUW_CAFE_OUT * 2.9, BUW_CAFE_ALONG, BUW_CAFE_OUT, true])
	var w0 := BUW_ROUND_C + BOSK_WYB_OUT * BUW_ROUND_R
	for k in 3:
		out.append([w0 + BOSK_WYB_ALONG * (3.2 + 3.7 * float(k)) + BOSK_WYB_OUT * 2.6, BOSK_WYB_ALONG, BOSK_WYB_OUT, true])
	# one on each side of the stone portal (F, 2026-12-11: tables and umbrellas both sides of it), 8 m out
	out.append([BUW_ROUND_C + BUW_PORTAL_DIR.rotated(0.66) * 8.2, BUW_CAFE_ALONG, BUW_CAFE_OUT, true])
	out.append([BUW_ROUND_C + BUW_PORTAL_DIR.rotated(-0.58) * 8.4, BOSK_WYB_ALONG, BOSK_WYB_OUT, true])
	return out


## Boskajola's guests: two of the three chairs at each table taken (the third, at the table's end, every other
## table), a waiter on the Lipowa strip. A plan in `bulwar_bar_plans`' shape (crowds.gd kind `bar`).
static func boskajola_plan(ground: Callable) -> Dictionary:
	var seats: Array = []
	var cen := Vector2.ZERO
	var n := 0
	for t: Array in boskajola_tables():
		var p: Vector2 = t[0]
		var e: Vector2 = t[1]
		var o: Vector2 = t[2]
		var f: Array = [p + e * 0.6, e, o]
		var y := float(ground.call(p.x, p.y)) + 0.1 + BAR_CHAIR_H
		seats.append(_bar_seat(f, 0.0, 0.75, y, 0.0, -1.0))
		seats.append(_bar_seat(f, 0.0, -0.75, y, 0.0, 1.0))
		if n % 2 == 0:
			seats.append(_bar_seat(f, 0.75, 0.0, y, -1.0, 0.0))
		cen += p
		n += 1
	var mid: Vector2 = BUW_CAFE_FROM + BUW_CAFE_ALONG * 12.0 + BUW_CAFE_OUT * 4.3
	var fw: Array = [mid, BUW_CAFE_ALONG, BUW_CAFE_OUT]
	var staff: Array = [_bar_seat(fw, 0.0, 0.0, float(ground.call(mid.x, mid.y)) + 0.1, 0.0, -1.0)]
	var plan := _bar_plan([cen / float(maxi(n, 1)), BUW_CAFE_ALONG, BUW_CAFE_OUT], seats, [], staff)
	return plan


static func zachodni_plan(data: Dictionary, ground: Callable) -> Dictionary:
	var q := PackedVector2Array()
	for l in data.get("landmarks", []):
		if l["name"] == ZBZ_NAME:
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				q.append(Vector2(flat[i], flat[i + 1]))
			break
	if q.size() < 3:
		return {}
	var best := -1
	var score := -INF
	var cw := Geometry2D.is_polygon_clockwise(q)
	var outs: Array[Vector2] = []
	for i in q.size():
		var p0 := q[i]
		var p1 := q[(i + 1) % q.size()]
		var e := (p1 - p0).normalized()
		var n := Vector2(e.y, -e.x)
		outs.append(-n if cw else n)
		if p0.distance_to(p1) < 15.0:
			continue
		var sc := outs[i].dot(ZBZ_RIVER)
		if sc > score:
			score = sc
			best = i
	if best < 0:
		return {}
	var p0 := q[best]
	var p1 := q[(best + 1) % q.size()]
	var b := outs[best]
	var a := Vector2(b.y, -b.x)
	var hu := p0.distance_to(p1) * 0.5 - 0.3
	var f: Array = [(p0 + p1) * 0.5, a, b]
	var g := _bar_low(f, _bar_corners(0.0, ZBZ_DEPTH * 0.5 + 0.0, hu, ZBZ_DEPTH * 0.5 + 3.0), ground)
	var seats: Array = []
	var y := g + 0.25
	var tu := -hu + 2.5
	while tu <= hu - 2.0:
		for tv: float in [ZBZ_DEPTH + 2.4, ZBZ_DEPTH + 5.6]:
			_bar_bench_seats(f, tu, tv, y, seats)
		tu += 4.4
	for k in 4:
		_bar_bench_seats(f, -hu + 4.0 + float(k) * (2.0 * hu - 8.0) / 3.0, ZBZ_DEPTH * 0.55, g + ZBZ_H, seats)
	var standing: Array = [_bar_seat(f, -hu * 0.4, ZBZ_DEPTH + 1.0, y, 0.0, -1.0), _bar_seat(f, hu * 0.3, ZBZ_DEPTH + 1.0, y, 0.0, -1.0)]
	var staff: Array = [_bar_seat(f, 0.0, ZBZ_DEPTH + 0.8, y, 0.0, 1.0)]
	return _bar_plan(f, seats, standing, staff)


## One bar barge's plan (`_build_bbc_barge`, `_find_bbc_barges`): the barge's frame from the bank, its
## tables' benches, leżaki, pallet sofas, guests at the counter and the barmen behind it. `shore` is a
## Callable (x, z) -> metres to the shore (invalid: the +v side is the bank's).
static func bbc_barge_plan(key: String, ring: PackedVector2Array, ground: Callable, shore: Callable) -> Dictionary:
	var sty: Dictionary = BBC_BARGES[key]
	var sh := bbc_shore_in(ring, sty["at"])
	if sh.is_empty():
		return {}
	var t: Vector2 = sh[1]
	var nrm: Vector2 = sh[2]
	var hu: float = float(sty["len"]) * 0.5
	var hv: float = float(sty["wid"]) * 0.5
	var a := t if t.dot(Vector2(0.665, 0.747)) >= 0.0 else -t
	var b := Vector2(-a.y, a.x)
	var c: Vector2 = (sh[0] as Vector2) + nrm * (hv + 1.5)
	var f: Array = [c, a, b]
	var g := _bar_low(f, [Vector2(0.0, 0.0), Vector2(-hu, -hv), Vector2(hu, -hv), Vector2(hu, hv), Vector2(-hu, hv)], ground)
	var deck := g + BARGE_FREEBOARD
	var s := 1.0
	if shore.is_valid():
		var plus := 0.0
		var minus := 0.0
		for u: float in [-hu * 0.5, 0.0, hu * 0.5]:
			var p := c + a * u + b * (hv + 4.0)
			var m := c + a * u - b * (hv + 4.0)
			plus += float(shore.call(p.x, p.y))
			minus += float(shore.call(m.x, m.y))
		s = 1.0 if plus <= minus else -1.0
	var y := deck + (0.12 if sty.get("sand", false) else 0.0)
	var r := minf(1.6, hv * 0.4)
	var hs: Vector2 = sty["hall"]
	var h0 := maxf(-hu + 2.0 * hu * hs.x, -hu + r + 0.2)
	var h1 := minf(-hu + 2.0 * hu * hs.y, hu - r - 0.2)
	var hh := hv * 0.38
	var uc := (h0 + h1) * 0.5
	var hhu := (h1 - h0) * 0.5
	var left := Vector2(-hu + r + 0.8, h0 - 0.6)
	var right := Vector2(h1 + 0.6, hu - r - 0.8)
	var longer := left if left.y - left.x >= right.y - right.x else right
	var gu := (longer.x + longer.y) * 0.5 if longer.y - longer.x >= 2.5 else hu * 0.3
	var w_max := hv - 0.5
	var w_min := -(hv - 0.5 - 2.0 * hh - 0.6)
	var w1 := w_max - 1.7
	var rows: Array = [w1]
	if w1 - 3.1 - 0.95 >= w_min:
		rows.append(w1 - 3.1)
	var lez: bool = sty.get("lez", false)
	var pallets: bool = sty.get("pallets", false)
	var seats: Array = []
	var u := -hu + r + 1.6
	var ustop := hu - r - 1.6
	if sty.get("stages", false):
		u += 3.5
		ustop -= 3.5
	var k := 0
	while u <= ustop:
		for wr: float in rows:
			if absf(u - gu) < 1.7 and wr == rows[0]:
				continue
			var v := s * wr
			var odd := (k + rows.find(wr)) % 2 == 1
			if lez and odd:
				for du: float in [-0.45, 0.45]:
					seats.append(_bar_seat(f, u + du, v, y + BAR_LEZAK_H, 0.0, -s))
			elif pallets and odd:
				for du: float in [-0.4, 0.4]:
					seats.append(_bar_seat(f, u + du, v + s * 0.1, y + BAR_SOFA_H, 0.0, s))
			else:
				_bar_bench_seats(f, u, v, y, seats)
		u += 3.6
		k += 1
	var cv := -s * (hv - 0.5 - 2.0 * hh) + s * 0.45
	var cw := minf(hhu - 0.6, 3.5)
	var standing: Array = []
	for du: float in [-cw * 0.6, cw * 0.1, cw * 0.7]:
		standing.append(_bar_seat(f, uc + du, cv + s * 1.0, y, 0.0, -s))
	var staff: Array = [_bar_seat(f, uc - cw * 0.3, cv - s * 0.05, y, 0.0, s), _bar_seat(f, uc + cw * 0.4, cv - s * 0.05, y, 0.0, s)]
	return _bar_plan(f, seats, standing, staff)


## The three beach bars of Płyta Desantu (`_find_plyta_desantu`, `_build_plyta_desantu`): [plan, ...], one
## each, leżaki facing the river, the tables' benches, the hatch's barman, and the first one's dock.
static func plyta_plans(ring: PackedVector2Array, ground: Callable) -> Array:
	var out: Array = []
	for e: Array in PLYTA_BARS:
		var sh := bbc_shore_in(ring, e[0])
		if sh.is_empty():
			continue
		var b: Vector2 = sh[2]
		var f: Array = [sh[0], Vector2(b.y, -b.x), b]
		var g := _bar_low(f, _bar_corners(0.0, -11.0, 9.0, 6.0), ground)
		var seats: Array = []
		var hv := -14.0
		var hf := hv + 1.78
		for k in 3:
			_bar_bench_seats(f, -5.0 + 5.0 * float(k), hv + 7.5, g, seats)
		for k in 5:
			seats.append(_bar_seat(f, -6.0 + 3.0 * float(k), hv + 10.5, g + BAR_LEZAK_H, 0.0, 1.0))
		for k in 4:
			seats.append(_bar_seat(f, -4.5 + 3.0 * float(k), hv + 12.3, g + BAR_LEZAK_H, 0.0, 1.0))
		if e[2]:
			var wv := _bar_low(f, _bar_corners(0.0, 9.0, 1.7, 3.0), ground)
			_bar_bench_seats(f, 0.0, 7.5, wv + 0.55, seats)
		var standing: Array = [_bar_seat(f, -1.0, hf + 1.6, g, 0.0, -1.0), _bar_seat(f, 1.2, hf + 1.7, g, 0.0, -1.0)]
		var staff: Array = [_bar_seat(f, 0.0, hf + 0.3, g, 0.0, 1.0)]
		var plan := _bar_plan(f, seats, standing, staff)
		plan["id"] = "plyta_%d" % out.size()
		out.append(plan)
	return out


## Bella Wiślana (OSM `Bella Italia`, spec docs/landmarks/specs/bella_italia.md): the restaurant pavilion on
## the lower boulevard and its sand umbrella deck. Local frame as `_bulwar_set` leaves it: u along the
## pavilion towards the north-west (the pergola is at -u), v towards the river. Used by the builder and by
## `bella_plan`, so the guests sit where the chairs are.
const BELLA_NAME := "Bella Italia"
const BELLA_PERGOLA_D := 7.9           ## the pergola's depth along u, from the south-east end
## The sand deck's run along u and out from the pavilion's axis, v: OSM's sand area (`sand` 262) on the quay
## (2026-12-11; the 3D Tiles top view had it 2 m inboard, u -34.5..26, v 11.5..22.5, but OSM's waterfront
## railing and the water, which the quay's wall must meet, are OSM's too).
const BELLA_DECK_U := Vector2(-35.1, 29.8)
const BELLA_DECK_V := Vector2(13.6, 24.8)
## The sand's top over the quay's floor (SUNKEN `bella_quay_top`, the ground there): OSM's sand area lies
## map_builder Y_AREA + 7 mm over it.
const BELLA_SAND_UP := 0.03
## The white parasols' (u, v): one row, measured on the 3D Tiles top view (18.3 px/m), moved 2 m riverwards
## with the deck onto OSM's sand (2026-12-11).
const BELLA_BRELLAS := [Vector2(16.1, 17.6), Vector2(11.7, 17.8), Vector2(4.9, 18.0), Vector2(-2.4, 18.2),
		Vector2(-8.8, 18.4), Vector2(-15.5, 18.7), Vector2(-23.0, 19.1), Vector2(-30.1, 19.4)]
## Lounge sofas between the parasols, inboard of the row, facing the river: (u, v).
const BELLA_SOFAS := [Vector2(14.0, 14.9), Vector2(8.3, 15.0), Vector2(1.3, 15.2), Vector2(-5.6, 15.3),
		Vector2(-12.2, 15.5), Vector2(-19.3, 15.8), Vector2(-26.6, 16.0)]


## The deck's middle (u, v): the quay's flat floor there is the deck's (the builder and `bella_plan` read it).
static func bella_deck_mid() -> Vector2:
	return Vector2((BELLA_DECK_U.x + BELLA_DECK_U.y) * 0.5, (BELLA_DECK_V.x + BELLA_DECK_V.y) * 0.5)


static func bella_frame(poly: PackedVector2Array) -> Array:
	var f := _barge_frame(poly)
	if f.is_empty():
		return f
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	if b.dot(BULWAR_RIVER) < 0.0:
		a = -a
		b = -b
	return [f[0], a, b, f[3], f[4]]


## The café sets on the paving before the glazed river face and under the pergola: local (u, v) of each
## table, a chair each side along v.
static func bella_terrace(hu: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for k in 6:
		out.append(Vector2(-hu + BELLA_PERGOLA_D + 3.0 + 5.2 * float(k), 5.6))
	return out


static func bella_pergola(hu: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for cu: float in [-hu + 2.2, -hu + 5.6]:
		for cv: float in [-1.9, 1.9]:
			out.append(Vector2(cu, cv))
	return out


## The four chairs round a parasol's table: (du, dv, away) from the table's (u, v).
const BELLA_CHAIRS := [Vector3(-0.45, -0.95, -1.0), Vector3(0.45, -0.95, -1.0), Vector3(-0.45, 0.95, 1.0), Vector3(0.45, 0.95, 1.0)]


static func bella_plan(data: Dictionary, ground: Callable) -> Dictionary:
	var q := PackedVector2Array()
	for l in data.get("landmarks", []):
		if l["name"] == BELLA_NAME:
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				q.append(Vector2(flat[i], flat[i + 1]))
			break
	if q.size() < 3:
		return {}
	var bf := bella_frame(q)
	if bf.is_empty():
		return {}
	var f: Array = [bf[0], bf[1], bf[2]]
	var hu: float = bf[3]
	var hv: float = bf[4]
	var dc: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * bella_deck_mid().x + (f[2] as Vector2) * bella_deck_mid().y
	var deck := float(ground.call(dc.x, dc.y)) + BELLA_SAND_UP
	var seats: Array = []
	for t: Vector2 in BELLA_BRELLAS:
		for c: Vector3 in BELLA_CHAIRS:
			seats.append(_bar_seat(f, t.x + c.x, t.y + c.y, deck + BAR_CHAIR_H, 0.0, -c.z))
	for s: Vector2 in BELLA_SOFAS:
		for du: float in [-0.45, 0.45]:
			seats.append(_bar_seat(f, s.x + du, s.y, deck + BAR_SOFA_H, 0.0, 1.0))
	var sets: Array[Vector2] = bella_terrace(hu)
	sets.append_array(bella_pergola(hu))
	for st: Vector2 in sets:
		var p: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * st.x + (f[2] as Vector2) * st.y
		var y := float(ground.call(p.x, p.y))
		seats.append(_bar_seat(f, st.x, st.y - 0.75, y + BAR_CHAIR_H, 0.0, 1.0))
		seats.append(_bar_seat(f, st.x, st.y + 0.75, y + BAR_CHAIR_H, 0.0, -1.0))
	var sp: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * 2.0 + (f[2] as Vector2) * (hv + 2.6)
	var staff: Array = [_bar_seat(f, 2.0, hv + 2.6, float(ground.call(sp.x, sp.y)), 0.0, -1.0)]
	return _bar_plan(f, seats, [], staff)


## Every terrace, deck and barge plan of the boulevards, by site id: {"palomka", "zachodni_brzezek",
## "barka_*", "plyta_0..2"} -> {"seats", "standing", "staff", "centre"}. `shore` may be an invalid Callable.
static func bulwar_bar_plans(data: Dictionary, ground: Callable, shore: Callable) -> Dictionary:
	var out := {}
	var p := palomka_plan(data, ground)
	if not p.is_empty():
		out["palomka"] = p
	var z := zachodni_plan(data, ground)
	if not z.is_empty():
		out["zachodni_brzezek"] = z
	out["boskajola"] = boskajola_plan(ground)
	var bp0 := bella_plan(data, ground)
	if not bp0.is_empty():
		out["bella_italia"] = bp0
	var ring := bbc_river_of(data)
	if ring.size() >= 8:
		for key: String in BBC_BARGES:
			if key in BBC_GONE:
				continue
			var bp := bbc_barge_plan(key, ring, ground, shore)
			if not bp.is_empty():
				out[key] = bp
		for pp: Dictionary in plyta_plans(ring, ground):
			out[str(pp["id"])] = pp
	return out

# --- from landmarks/skyline.gd ----------------------------------------------------------------------

const WCF_LOW := [Vector2(-1501.6, 41.9), Vector2(-1492.9, 66.5), Vector2(-1542.7, 82.8), Vector2(-1543.1, 81.4),
		Vector2(-1535.8, 78.1), Vector2(-1531.9, 75.7), Vector2(-1528.5, 73.2), Vector2(-1523.3, 69.1),
		Vector2(-1519.1, 65.2), Vector2(-1514.7, 60.7), Vector2(-1510.3, 55.1), Vector2(-1507.3, 50.9),
		Vector2(-1504.5, 46.1), Vector2(-1502.0, 41.0)]


const SPEKTRUM_CLUB_UP := 3.4        ## the raised deck over the drum's roof


## The club's plan on its deck round `c` (radius `rc`), for the model and the crowd (crowds.gd
## sites `spektrum_view` and `spektrum_dj`): six lounge groups [middle, turn, 0 armchairs / 1
## sofa] (the two by the DJ left out), the DJ's spot and the way they face (south, to the bar
## and the camera), the seats [spot, facing] of every armchair and sofa piece, the dancers'
## spots in a crescent before the booth facing it, the palms and the parasols.
static func spektrum_layout(c: Vector2, rc: float) -> Dictionary:
	var north := Vector2(0.0, -1.0)
	var groups: Array = []
	var seats: Array = []
	for k in 8:
		var t := TAU * (float(k) + 0.5) / 8.0
		var dir := Vector2.from_angle(t)
		if dir.dot(north) > 0.7:
			continue  # the DJ's side
		var p := c + dir * (rc * 0.6)
		var sofa := k % 2
		groups.append([p, t, sofa])
		if sofa == 0:
			for s in 4:
				var d := Vector2.from_angle(t + TAU * float(s) / 4.0)
				seats.append([p + d * 0.95, -d])
		else:
			var face := (c - p).normalized()
			for s in 5:
				var ang := face.angle() + PI + (float(s) - 2.0) * 0.45
				var d := Vector2.from_angle(ang)
				seats.append([p + d * 1.25, -d])
	var dj := c + north * (rc * 0.45)
	var dancers: Array = []
	for i in 14:
		var ang := -PI * 0.5 + (float(i) - 6.5) * 0.19
		var at := c + Vector2.from_angle(ang) * (2.9 + 0.55 * float(i % 2))
		dancers.append([at, (dj - at).normalized()])
	var palms: Array = []
	for k in 6:
		palms.append(c + Vector2.from_angle(TAU * float(k) / 6.0 + 0.3) * (rc - 1.4))
	var parasols: Array = []
	for t: float in [0.9, 3.0]:
		parasols.append(c + Vector2.from_angle(t) * (rc * 0.38))
	return {"groups": groups, "seats": seats, "dj": dj, "dj_face": -north, "dancers": dancers,
			"palms": palms, "parasols": parasols}


## The club for the crowd (crowds.gd): the deck's middle, its height over the ground under the
## outline (as the model's), the layout. {} without the tower in `data` (the streamed index has
## the parts as `site_parts`: bake_sectors.py SITE_NAMES has Spektrum Tower).
static func spektrum_plan(data: Dictionary) -> Dictionary:
	var outline := PackedVector2Array()
	for l: Dictionary in data.get("landmarks", []):
		if str(l.get("name", "")) == "Spektrum Tower":
			var flat: Array = l["p"]
			for i in range(0, flat.size() - 1, 2):
				outline.append(Vector2(float(flat[i]), float(flat[i + 1])))
	if outline.size() < 3:
		return {}
	var drum := PackedVector2Array()
	var drum_h := 0.0
	for bld: Dictionary in plan_parts_of(data):  # the prebuilt game's are `plan_parts` (bake_city.gd)
		var flat: Array = bld["p"]
		if flat.size() < 6 or str(bld.get("c", "")).to_lower() != "#637780" or float(bld.get("mh", 0.0)) > 0.5:
			continue
		var q := PackedVector2Array()
		var mid := Vector2.ZERO
		for i in range(0, flat.size() - 1, 2):
			q.append(Vector2(float(flat[i]), float(flat[i + 1])))
			mid += q[q.size() - 1]
		mid /= float(q.size())
		var h := float(bld.get("h", 0.0))
		if h > drum_h and Geometry2D.is_point_in_polygon(mid, outline):
			drum_h = h
			drum = q
	if drum.size() < 3 or drum_h < 40.0:
		return {}
	var c := Vector2.ZERO
	for q in drum:
		c += q
	c /= float(drum.size())
	var r := 0.0
	for q in drum:
		r += q.distance_to(c)
	r /= float(drum.size())
	var rc := r * 0.72
	return {"outline": outline, "centre": c, "rc": rc, "deck_h": drum_h + SPEKTRUM_CLUB_UP,
			"layout": spektrum_layout(c, rc)}


## Emilii Plater 53 at street level, from F's photos (2026-11-08, /mnt/project-files/shisha-lounge/
## photos/07-13): the podium's granite in bands over its glass, with thin sun fins over each glass
## ribbon (photos 7, 8); a black granite base band and granite piers along both street faces
## (photos 12, 13); on the Emilii Plater face the porte-cochère: a steel canopy with a curved front
## on one round steel column, the revolving door's glass drum under it, the black plinth with the
## address in silver, the parody coffee shop's name on the glass beside it and SENATOREK in gold on
## the canopy's fascia (the shisha lounge upstairs, docs/design/shisha-lounge.md).
const WCF_DOOR_T := 0.45       ## where the portico stands along the east face (WCF_LOW's first edge)


const P32_GLASS := Color("#3d6c9c")


## Łucka City (Łucka 15; spec docs/landmarks/specs/lucka.md), from F's photos: a white residential
## block stepping up from Łucka and from Prosta to its 100 m tower, whose top five storeys are clad
## dark grey; white cladding with punched windows in bands all over; on the roof a
## blue board with INTERBRUK (the printer's sign as a parody: paving setts instead of print)
## between two red lattice masts.
const LUCKA_WHITE := Color("#e7e7e3")


const P28_GLASS := Color("#5b8a82")


const GBC_GLASS := Color("#2c4a4d")    # the tower's dark green-teal curtain wall

# --- from landmarks/srodmiescie.gd ------------------------------------------------------------------

## Plan C's square-facing frieze. The storefront renderer uses this straight edge because
## a pavement-level ray hits the columns in front of the recessed door.
const ZBP_PLAN_C_FACE := [Vector2(-367.5, 1550.4), Vector2(-370.2, 1540.5)]
const ZBP_PLAN_C_SIGN_Y := 6.18

## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the streets of Śródmieście:
## MDM and Plac Zbawiciela's colonnades, Nowy Świat and Bracka, Foksal, Świętokrzyska,
## Marszałkowska, Nowogrodzka, Próżna and Plac Grzybowski, the modernism collection, the hotels and
## the rooftop bars. Moved as it was from the one big file. landmarks.gd is the class the game
## makes; every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd,
## common.gd, then the areas in the order of landmarks.gd's `extends` chain), so code here may use
## this file, common.gd and the facade kit, never another area: a helper two areas need goes to
## common.gd.
# --- MDM (the landmarks loop, street furniture) --------------------------------------------------
## The square, its connected returns and the paired Marszałkowska wings. The keys are the
## first OSM vertex of each surveyed outline. The values give the block, eave and roof colour.
const MDM_SQUARE := Vector2(-533.8, 1282.4)


const MDM_CANDELABRAS := [Vector2(-542.10, 1357.49), Vector2(-511.55, 1346.17), Vector2(-480.42, 1334.89)]


const DOM_STONE := Color("#ebe8df")


const NS4A_GLASS := Color("#b4c6ca")


## The street block (game/data/street_blocks, #495) that is this hotel: it stood in the same outline as a
## second model, and its triangles (a white frame round a dark green panel at the roof edge, among others)
## stood in front of the light box's lower half and over the letters, in both city paths (F, 2026-11-19:
## "fixed so many times, still wrong"). This site builds the hotel whole, so `_find_blocks` skips it.
const MP_BLOCK := "28759009"


## The earlier street-block model covered Pałac Zamoyskich, including the lower south roof.
## Keeping it would put its walls and roof grid over the new whole site.
const ZAMOYSKI_BLOCK := "28513101"


## Level 26 (the parody of the real Level 27; F 2026-11-01, rebuilt from F's photos 2026-11-22,
## docs/landmarks/specs/level26.md), the club on the Atlas Tower, Al. Jerozolimskie 123A. Not on
## the crown's top as before: the terrace runs round the round club room (the crown drum, 112 to
## 116 m, the club's indoor part) on the main roof, out to the glass railing at the tower's edge
## and its round end. On it: a timber deck, the glass railing with an orange light strip at its
## foot, festoon strings from the drum's top to posts at the railing with orange paper lanterns
## hung under them, white deck chairs round white cube tables, birches in white planters, the DJ
## stage under an aluminium truss in the round end with its dance floor before it, the bar along
## the drum; the drum dressed in dark glass with a red light band and a white fascia, the
## red-and-white mast on its roof and the name LEVEL 26 in copper on the fascia. `level26_plan`
## is the one layout for the model and for crowds.gd (the loungers in the chairs, the DJ and the
## dancers). Everything is drawn with `_no_roof`: the roof grid stays the tower's own.
const L26_TOWER := "Atlas Tower"


const L26_REACH := 13.5          ## the terrace's reach out from the drum's wall (m)


const L26_DECK_T := 0.12         ## the deck's thickness over the mapped roof


## The tower's round end from the drum (OSM: the arc's centre north-north-west of the drum's):
## the terrace is that half of the main roof (the real one is about 450 m2, the aerial photo's
## white railing runs round the round end), the DJ stands in it; the roof's far half stays plant.
const L26_ROUND_END := Vector2(-0.46, -0.89)


const L26_BACK := 0.3            ## the terrace reaches this many drum radii past the drum's centre


## The terrace's plan, from the map data (the tower's outline and parts, or the streamed index's
## `site_parts`): the drum's centre and radius, the heights over the ground (the roof, the drum's
## top), the deck polygon (the main roof's part round the drum, cut at L26_REACH from its wall),
## its outer edges (where the railing stands) and the layout. {} when the tower is not there.
static func level26_plan(data: Dictionary) -> Dictionary:
	var outline := PackedVector2Array()
	for l: Dictionary in data.get("landmarks", []):
		if str(l.get("name", "")) == L26_TOWER:
			outline = _l26_pts(l["p"])
	if outline.size() < 3:
		return {}
	var parts := plan_parts_of(data)
	var drum := PackedVector2Array()
	var drum_h := 0.0
	var best := 0.0
	var cands: Array = []
	for bld: Dictionary in parts:
		var q := _l26_pts(bld["p"])
		if q.size() < 3:
			continue
		var mid := Vector2.ZERO
		for p in q:
			mid += p
		mid /= float(q.size())
		if not Geometry2D.is_point_in_polygon(mid, outline):
			continue
		var a := absf(_l26_area(q))
		cands.append([q, float(bld.get("h", 0.0)), float(bld.get("mh", 0.0)), a])
		if float(bld.get("mh", 0.0)) >= 60.0 and float(bld.get("h", 0.0)) >= 60.0 and a > best:
			best = a
			drum = q
			drum_h = float(bld.get("h", 0.0))
	if drum.size() < 3 or best < 150.0:
		return {}
	# The main roof: the largest part under the drum's top that rises from low down; the walls:
	# the parts standing as high as the drum (the tower's east block), no deck against them.
	var roof := PackedVector2Array()
	var roof_h := 0.0
	best = 0.0
	var walls: Array = []
	for cd: Array in cands:
		if float(cd[2]) >= 60.0 or float(cd[3]) < 30.0:
			continue
		if float(cd[1]) >= drum_h - 0.5:
			walls.append(cd[0])
		elif float(cd[1]) >= drum_h - 12.0 and float(cd[3]) > best:
			best = float(cd[3])
			roof = cd[0]
			roof_h = float(cd[1])
	if roof.size() < 3:
		return {}
	var c := Vector2.ZERO
	for q in drum:
		c += q
	c /= float(drum.size())
	var r := 0.0  # the outermost point: the dressing goes round the drum, never into it
	for q in drum:
		r = maxf(r, q.distance_to(c))
	var deck := PackedVector2Array()
	var shrunk := Geometry2D.offset_polygon(roof, -0.35, Geometry2D.JOIN_MITER)
	var fwd := L26_ROUND_END.normalized()
	var across := Vector2(-fwd.y, fwd.x)
	var cut := c - fwd * (r * L26_BACK)
	var half := PackedVector2Array([cut - across * 80.0, cut + across * 80.0, cut + across * 80.0 + fwd * 80.0,
			cut - across * 80.0 + fwd * 80.0])
	for s: PackedVector2Array in shrunk:
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(s, _l26_circle(c, r + L26_REACH, 48)):
			for part: PackedVector2Array in Geometry2D.intersect_polygons(piece, half):
				if absf(_l26_area(part)) > absf(_l26_area(deck)):
					deck = part
	if absf(_l26_area(deck)) < 150.0:
		return {}
	# The railing's edges: not along the drum, not along the walls.
	var rail: Array = []
	for i in deck.size():
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		var mid := (a + b) * 0.5
		if mid.distance_to(c) < r + 1.0:
			continue
		var e := (b - a).normalized()
		var n := Vector2(-e.y, e.x)
		if Geometry2D.is_point_in_polygon(mid + n * 0.2, deck):
			n = -n
		var walled := false
		for w: PackedVector2Array in walls:
			if Geometry2D.is_point_in_polygon(mid + n * 0.8, w):
				walled = true
		if not walled:
			rail.append([a, b, n])
	# `outline` is the roof part's: the map stands every part on the lowest ground under itself
	# (map_builder), so the deck's height is its, not the tower outline's.
	return {"outline": roof, "tower": outline, "drum": drum, "centre": c, "r": r, "roof_h": roof_h, "drum_h": drum_h,
			"deck": deck, "rail": rail,
			"deck_h": roof_h + L26_DECK_T, "layout": level26_layout(c, r, deck, rail)}


## Where things stand on the deck (shared by the model and the crowd): the DJ in the deepest part
## (the round end) facing the drum, the dancers between the DJ and the drum facing the DJ, the bar
## along the drum on the far side, lounge groups (a cube table, three deck chairs facing it) round
## the rest, the birches and the string posts along the railing. Seats and dancers are [spot,
## facing].
static func level26_layout(c: Vector2, r: float, deck: PackedVector2Array, rail: Array) -> Dictionary:
	var clear := func(p: Vector2, rad: float) -> bool:
		if not Geometry2D.is_point_in_polygon(p, deck):
			return false
		for i in deck.size():
			var q := Geometry2D.get_closest_point_to_segment(p, deck[i], deck[(i + 1) % deck.size()])
			if q.distance_to(p) < rad:
				return false
		return true
	# How far out the deck goes in each direction (36 rays), from the drum's wall.
	var reach: Array[float] = []
	for k in 36:
		var d := Vector2.from_angle(TAU * float(k) / 36.0)
		var out := 0.0
		var seen := false
		for s in 64:
			var p := c + d * (r + 0.3 + 0.25 * float(s))
			if Geometry2D.is_point_in_polygon(p, deck):
				seen = true
				out = 0.3 + 0.25 * float(s)
			elif seen:
				break
		reach.append(out)
	var deep := posmod(int(roundf(L26_ROUND_END.angle() / TAU * 36.0)), 36)
	var dj_dir := Vector2.from_angle(TAU * float(deep) / 36.0)
	var dj := c + dj_dir * (r + maxf(reach[deep] - 2.4, 3.0))
	var dj_face := -dj_dir
	var side := Vector2(-dj_face.y, dj_face.x)
	var dancers: Array = []
	for row in 4:
		for col in 7:
			var p := dj + dj_face * (2.3 + 0.95 * float(row)) + side * (float(col) - 3.0) * 0.9 \
					+ side * (0.3 if row % 2 == 1 else 0.0)
			if p.distance_to(c) > r + 0.9 and clear.call(p, 0.45):
				dancers.append([p, (dj - p).normalized()])
	# The bar: on the side away from the DJ where the deck is at least 5 m deep.
	var bar_k := -1
	var far := -1.0
	for k in 36:
		var off := absf(angle_difference(TAU * float(k) / 36.0, TAU * float(deep) / 36.0))
		if reach[k] >= 5.0 and reach[(k + 1) % 36] >= 4.0 and reach[(k + 35) % 36] >= 4.0 and off > far:
			far = off
			bar_k = k
	var bar_t := TAU * float(bar_k) / 36.0 if bar_k >= 0 else TAU * float(deep) / 36.0 + PI
	var drinkers: Array = []
	for j in 7:
		var t := bar_t + (float(j) - 3.0) * 0.07
		var p := c + Vector2.from_angle(t) * (r + 2.9 + 0.35 * float(j % 2))
		if clear.call(p, 0.4):
			drinkers.append([p, (c - p).normalized()])
	# The lounge: groups on a 3.4 m grid turned to the round end, wherever one fits clear of the
	# edges, the drum, the dance floor and the bar (the day photo's deck chairs fill the deck).
	var groups: Array = []
	var seats: Array = []
	var bar_at := c + Vector2.from_angle(bar_t) * (r + 1.6)
	var gu := -dj_face
	var gv := Vector2(-gu.y, gu.x)
	for iu in range(-9, 10):
		for iv in range(-9, 10):
			var p := c + gu * (3.4 * float(iu)) + gv * (3.4 * float(iv) + (1.7 if iu % 2 != 0 else 0.0))
			if p.distance_to(c) < r + 2.2 or p.distance_to(dj) < 6.5 or p.distance_to(bar_at) < 3.5:
				continue
			if not clear.call(p, 1.25):
				continue
			var crowded := false
			for st: Array in dancers:
				if (st[0] as Vector2).distance_to(p) < 1.8:
					crowded = true
			if crowded:
				continue
			var t := (p - c).angle()
			groups.append([p, t])
			for k in 3:
				var a := t + PI + (float(k) - 1.0) * 1.15
				var q := p + Vector2.from_angle(a) * 1.0
				seats.append([q, (p - q).normalized()])
	# Along the railing: the string posts every 8 m, a birch half way between.
	var posts: Array = []
	var birches: Array = []
	var walked := 0.0
	var next := 2.0
	for e: Array in rail:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var n: Vector2 = e[2]
		var el := a.distance_to(b)
		while next <= walked + el:
			var p := a.lerp(b, (next - walked) / maxf(el, 0.001)) - n * 0.35
			if posts.size() % 2 == 0:
				posts.append(p)
			else:
				var bp: Vector2 = p - n * 0.6
				if bp.distance_to(dj) > 4.5 and clear.call(bp, 0.4):
					birches.append(bp)
				posts.append(p)
			next += 4.0
		walked += el
	var keep: Array = []
	for k in posts.size():
		if k % 2 == 0:
			keep.append(posts[k])
	return {"dj": dj, "dj_face": dj_face, "dancers": dancers + drinkers, "bar_t": bar_t, "groups": groups,
			"seats": seats, "posts": keep, "birches": birches}


## The building parts a club's plan reads: the whole map's, the streamed index's `site_parts`,
## or in the prebuilt game the few `plan_parts` tools/bake_city.gd keeps (`plan_parts`).
static func plan_parts_of(data: Dictionary) -> Array:
	for key: String in ["buildings", "site_parts", "plan_parts"]:
		var list: Array = data.get(key, [])
		if not list.is_empty():
			return list
	return []


## The parts standing in the rooftop clubs' towers (Level 26's Atlas Tower, THE WJU's Spektrum
## Tower), for the prebuilt index (tools/bake_city.gd drops `site_parts`).
static func plan_parts(data: Dictionary) -> Array:
	var boxes: Array[Rect2] = []
	for l: Dictionary in data.get("landmarks", []):
		if str(l.get("name", "")) in [L26_TOWER, "Spektrum Tower"]:
			var q := _l26_pts(l["p"])
			var box := Rect2(q[0], Vector2.ZERO)
			for p in q:
				box = box.expand(p)
			boxes.append(box.grow(2.0))
	var out: Array = []
	for bld: Dictionary in data.get("site_parts", data.get("buildings", [])):
		var flat: Array = bld["p"]
		if flat.size() < 6:
			continue
		var at := Vector2(float(flat[0]), float(flat[1]))
		for box in boxes:
			if box.has_point(at):
				out.append(bld)
				break
	return out


static func _l26_pts(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		out.append(Vector2(float(flat[i]), float(flat[i + 1])))
	return out


static func _l26_area(q: PackedVector2Array) -> float:
	var a := 0.0
	for i in q.size():
		a += q[i].cross(q[(i + 1) % q.size()])
	return a * 0.5


static func _l26_circle(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		out.append(c + Vector2.from_angle(TAU * float(k) / float(n)) * r)
	return out


const MF_WALL := PAL_CREAM_STONE  # the ministry and its far skyline proxy


const VITKAC_WALL := Color("#4e4f52")   # the speckled dark granite (F's photo, 2026-11-20)


const JAB_WALL := Color("#d9c3a0")


const SHER_WHITE := Color("#ecebe6")


const PASTA_WALL := Color("#877667")   # F's look check (2026-11-03): darker weathered grey-brown


const BGK_STONE := Color("#9a9c99")


## Measured from the 2021 Street View east face in sun, calmed to the palette (near PAL_CREAM_STONE).
const UP_STONE := Color("#d8d4c9")  # cooled a step after the art-director pass (the sunlit model read tan)


## The street block (game/data/street_blocks) that stood in for it: the pilot's first city shot showed
## that block's dome and windows over this model (the turntable builds the site alone and could not), so
## `_find_blocks` skips it and check_sites fails on any new landmark over a block.
const UP_BLOCK := "25911097"


const ML_WALL := Color("#8f877a")


const KZ_WALL := Color("#b8b1a0")


const S38_CREAM := Color("#d6c6a6")


const KR_TAN := Color("#d3b19b")


const CP_RED := Color("#b64a3e")


# --- Aleje Jerozolimskie 89 and Kebab u Kemala ---------------------------------------------------

const KEMAL_CORNER := Vector2(-1659.4, 769.6)


const KEMAL_AXIS := Vector2(0.943, -0.333)


const KEMAL_DOOR := Vector2(-1643.0, 765.2)

# --- from landmarks/ujazdow.gd ----------------------------------------------------------------------

# --- Ujazdowskie approach sculptures (row 213) --------------------------------------------------

## Point, front direction and half extents of the replacement zone around each OSM monument.
const APPROACH_MONUMENTS := {
	"pomnik_reagana": [Vector2(11.16, 1034.21), Vector2(-0.988, 0.153), Vector2(2.3, 2.3)],
	"pomnik_dmowskiego": [Vector2(70.49, 1712.29), Vector2(-0.927, -0.374), Vector2(2.5, 2.5)],
	"pomnik_roweckiego": [Vector2(-17.96, 1242.66), Vector2(0.988, -0.156), Vector2(2.0, 2.0)],
	"pomnik_paderewskiego": [Vector2(86.36, 1319.77), Vector2(-0.988, 0.166), Vector2(2.4, 2.4)],
	"pomnik_korfantego": [Vector2(136.03, 1711.67), Vector2(0.223, -0.975), Vector2(5.4, 6.2)],
	"pomnik_daszynskiego": [Vector2(-15.32, 1703.67), Vector2(-0.376, -0.927), Vector2(2.2, 2.2)],
}

# --- from landmarks/wiecha_swieta.gd ----------------------------------------------------------------

## Pasaż Wiecha's Christmas lights, 2026 (F, 2026-11-22: "model Pasaż Wiecha, improve what is there,
## add people, fly over it with a drone", from F's six night photos and an Instagram carousel of the
## opening night). One link of landmarks.gd's base chain (TD-10): it uses this file, common.gd and
## the facade kit, never another area (the pasaż's frame and lamp masts are read from
## first_scene.gd, which owns them). Refs (never shipped): /mnt/project-files/refs/pasaz-wiecha-2026/.
## Spec docs/landmarks/specs/wiecha_swieta.md.
##
## The frame is the first scene's (first_scene.gd FRAME_*): u = s, metres north along Marszałkowska,
## v = t, metres east of it; the stores' backs stand at v 61-62, the pavilions' fronts at v 72-77.
## What the photos show, south (Aleje Jerozolimskie) to north (Złota):
##  - a pair of shooting stars on every white Y mast: an eight-petalled white LED star with a gold
##    heart, its tail of white strands and warm bulbs falling towards the pole;
##  - by Wars: the big neon fir of crossed fins (yellow tube outside, red inside, pale film between),
##    an orange wire bauble and a gold open bauble the children stand in, a bench, flat yellow
##    zig-zag firs on the glass, a heart and a candy cane in neon further south;
##  - the purple and gold bauble benches, one by Zodiak's square, one on the square at Chmielna;
##  - the WARSIK SAWKA JUNIOREK photo frame (the stores' own sign, parodied as everywhere in the
##    game): white words on a starry navy panel, a purple glitter foot, a rainbow neon border;
##  - the gingerbread-man tunnel: five neon outlines one behind another (blue, green, cream,
##    yellow, red), each smaller, on two grated rails, by the cafés of Złota 11;
##  - the blue tinsel photo frame by Słoik's (here SŁOICZEK's) terrace;
##  - white LED curtains on the stores' back glass.
## Everything is the city's building surface (+0 draw calls); every light is M_LAMP (its colour by
## day, glowing at night). `wiecha_plan` gives crowds.gd its standing people (photo-takers by the
## decorations); wiecha_life.gd walks the strollers up and down the pasaż.
const FirstScene := preload("res://scripts/first_scene.gd")


## Where things stand, (u, v) in the frame. From the photos against the OSM shops (Boardriders on
## Wars' back, the cafés of Złota 11, Słoik, Kiseki) and the masts' own places.
const WX_FRAME_AT := Vector2(-83.0, 65.4)       # the photo frame, just south of the mast at -80


const WX_GINGER_AT := Vector2(-27.5, 68.6)      # the tunnel, opposite WEGE FUD and AUREOLA


const WX_TINSEL_AT := Vector2(13.6, 66.9)       # the blue frame, north of the mast at 10


const WX_TREE_AT := Vector2(-127.0, 68.4)       # the neon fir by Wars


const WX_ORANGE_AT := Vector2(-112.4, 64.9)


const WX_HALF_AT := Vector2(-118.2, 63.9)


## The purple and gold bauble benches: [u, v, which way the opening looks (radians from +u)].
const WX_BAUBLES := [[-97.0, 75.6, -2.2], [-69.6, 83.2, -2.6]]


static func _wx_world(u: float, v: float) -> Vector2:
	var a := FirstScene.FRAME_S.normalized()
	return FirstScene.FRAME_O + a * u + Vector2(-a.y, a.x) * v


# --- people -------------------------------------------------------------------------------------

## Where the pasaż's standing people are (crowds.gd, kind `wiecha`): [plan point, the way they face].
## A few at each decoration taking a photo or posing in it, a pair at each café front, someone on
## each bauble bench; scattered, never a crowd (F: "not overdone"). Deterministic, so both city
## paths and every run agree.
static func wiecha_plan() -> Array:
	var out: Array = []
	var a := FirstScene.FRAME_S.normalized()
	var b := Vector2(-a.y, a.x)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2212
	# [u, v, how many, how far they stand, the side they stand on (radians from +u)].
	var spots := [[WX_FRAME_AT.x, WX_FRAME_AT.y, 3, 2.6, 0.0], [WX_FRAME_AT.x, WX_FRAME_AT.y, 2, 2.4, PI],
			[WX_GINGER_AT.x, WX_GINGER_AT.y, 3, 3.4, PI], [WX_GINGER_AT.x, WX_GINGER_AT.y, 2, 3.2, 0.0],
			[WX_TINSEL_AT.x, WX_TINSEL_AT.y, 2, 2.3, PI], [WX_TREE_AT.x, WX_TREE_AT.y, 3, 3.3, 0.4],
			[WX_ORANGE_AT.x, WX_ORANGE_AT.y, 2, 1.8, 1.4], [WX_HALF_AT.x, WX_HALF_AT.y, 2, 1.6, 1.6],
			[WX_BAUBLES[0][0], WX_BAUBLES[0][1], 3, 3.0, WX_BAUBLES[0][2]],
			[WX_BAUBLES[1][0], WX_BAUBLES[1][1], 2, 2.9, WX_BAUBLES[1][2]]]
	for s: Array in spots:
		var c := _wx_world(s[0], s[1])
		for k in int(s[2]):
			var t := float(s[4]) + rng.randf_range(-0.6, 0.6)
			var d := a * cos(t) + b * sin(t)
			var p := c + d * (float(s[3]) + rng.randf_range(0.0, 1.2))
			out.append([p, -d.rotated(rng.randf_range(-0.3, 0.3))])
	# The café fronts of Złota 11 and the terraces: in twos, talking or reading the menu.
	for u: float in [-31.0, -21.0, -12.0, -1.0, 8.0, 20.0, 92.0, 110.0, -50.0, -140.0]:
		var v := 75.6 if u > -40.0 and u < 40.0 else (71.0 if u > 80.0 else (88.0 if u > -60.0 else 72.5))
		var p := _wx_world(u + rng.randf_range(-1.0, 1.0), v - rng.randf_range(0.4, 1.2))
		var t := rng.randf() * TAU
		var d := Vector2(cos(t), sin(t))
		out.append([p, d])
		if rng.randf() < 0.7:
			out.append([p + d * 0.8, -d])
	return out

# --- from landmarks/wola.gd -------------------------------------------------------------------------

const MPW_BRICK := Color("#a65a46")


# --- Sąd Rejonowy przy Ogrodowej 51A (docs/landmarks/specs/sad_rejonowy_ogrodowa.md) ---------

const SAD_51A_AT := Vector2(-2622.7, -378.4)

# --- from landmarks/works.gd ------------------------------------------------------------------------

## Elektrownia Powiśle, the whole complex (2026-11-13, F: "like in real life, with the fronts", and
## "alive: people, summer bars, small squares"; spec docs/landmarks/specs/elektrownia.md, photos:
## 34 Mapillary frames round the block, refs/elektrownia-*/, never shipped). Every part is placed
## in the turbine hall's frame (u along the hall from the Dobra gable, -40.8, to the cross wing at
## 22.3; v across it, + towards Zajęcza):
## - the turbine hall over the stem: orange brick, zinc gable roof with a glazed ridge, its Dobra
##   gable a glass-and-steel front (big steel-grid windows, the shop glass, an X-braced frieze),
##   festoon bulbs along the gable and the south eave, the glass lift tower with the blue box;
## - the brick halls round the T (the mapped outline): tall round-arched windows in cream
##   surrounds in two rows between brick pilasters, a cream string course and cornice; the arches
##   on the yards and passages are shop windows, lit warm at night; the cross wing under a zinc
##   gable with a long glass lantern;
## - the four aluminium stacks, lit blue at night (the real ones are);
## - the glass-roofed passage south of the hall (the mapped block between the hall and the new
##   office), its plaza front with steel-grid windows and an X-braced frieze;
## - the new office on Zajęcza 2B: a dark glass block on a black-columned arcade of lit shops,
##   brick fins up its plaza face;
## - the low old wing on Wybrzeże Kościuszkowskie 43C: brick, arched windows in pale render
##   surrounds, a taller pavilion at its Leszczyńska end;
## - the life (elektrownia_garden_plan, the same for crowds.gd's sitters): the beer tables under
##   festoons in the passage between the cross wing and the old wing, the summer bar with its
##   umbrellas and deck chairs on the yard by Leszczyńska, café tables on the setts plaza by
##   Dobra, the painted sphere on the lawn; shop and bar names are parodies (warsaw-tone).
const ELEK_C := Vector2(245.0, -740.0)


const ELEK_AXIS := Vector2(0.7885, -0.615)


## The beer tables in the passage (u, v of the table's middle; the table runs along v), the
## yard's umbrella tables and deck chairs (u, v), the plaza's café tables (u, v).
const ELEK_BEER := [Vector2(54.6, -17.0), Vector2(54.6, -10.5), Vector2(54.6, -4.0), Vector2(54.6, 3.0),
		Vector2(54.6, 10.0), Vector2(54.6, 17.0)]


const ELEK_YARD_UMB := [Vector2(-12.0, -25.5), Vector2(-4.5, -25.0), Vector2(3.0, -25.0), Vector2(10.5, -25.5),
		Vector2(-14.0, -33.0), Vector2(11.0, -33.0)]


const ELEK_LEZAK := [Vector2(-34.0, -40.5), Vector2(-31.6, -40.5), Vector2(-29.2, -40.5), Vector2(-26.8, -40.5),
		Vector2(-24.4, -40.5), Vector2(-22.0, -40.5)]


const ELEK_PLAZA_UMB := [Vector2(-35.5, 22.0), Vector2(-29.0, 22.0), Vector2(-22.5, 22.0), Vector2(-16.0, 22.0)]


## The plan of the complex's tables and chairs (the model draws them, crowds.gd sits people on
## the seats): seats [p, sitter's yaw], two a side at each beer table, two at each umbrella, one
## in each deck chair; "centre" the passage's middle.
static func elektrownia_garden_plan() -> Dictionary:
	var a := ELEK_AXIS
	var b := Vector2(-a.y, a.x)
	var at := func(u: float, v: float) -> Vector2: return ELEK_C + a * u + b * v
	var seats: Array = []
	for t: Vector2 in ELEK_BEER:
		for side: float in [-1.0, 1.0]:
			for dv: float in [-0.55, 0.55]:
				var d := a * side
				seats.append([at.call(t.x + side * 0.78, t.y + dv), atan2(d.x, d.y)])
	for t: Vector2 in ELEK_YARD_UMB + ELEK_PLAZA_UMB:
		for side: float in [-1.0, 1.0]:
			var d := b * side
			seats.append([(at.call(t.x, t.y) as Vector2) + d * 0.8, atan2(d.x, d.y)])
	for c: Vector2 in ELEK_LEZAK:
		seats.append([at.call(c.x, c.y), atan2(-b.x, -b.y)])
	return {"seats": seats, "centre": at.call(40.0, -10.0)}


## A flat top over `poly` draped on the terrain `lift` m over it: cut into DRAPE_CELL m cells,
## each piece triangulated with its corners at the ground's height there (a square or a long
## island falls 0.5-1 m across, so one flat cap would sink at one end and float at the other).
const DRAPE_CELL := 3.0
func _drape_cap(poly: PackedVector2Array, lift: float, col: Color) -> void:
	var box := _box_of([poly])
	var x := floorf(box.position.x / DRAPE_CELL) * DRAPE_CELL
	while x < box.end.x:
		var z := floorf(box.position.y / DRAPE_CELL) * DRAPE_CELL
		while z < box.end.y:
			var cell := PackedVector2Array([Vector2(x, z), Vector2(x + DRAPE_CELL, z), Vector2(x + DRAPE_CELL, z + DRAPE_CELL), Vector2(x, z + DRAPE_CELL)])
			for piece in Geometry2D.intersect_polygons(poly, cell):
				if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
					continue
				var idx := Geometry2D.triangulate_polygon(piece)
				for i in range(0, idx.size(), 3):
					var a := piece[idx[i]]
					var b := piece[idx[i + 1]]
					var c := piece[idx[i + 2]]
					if absf((b - a).cross(c - a)) < 0.001:
						continue
					_tri(_dv(a, lift), _dv(b, lift), _dv(c, lift), Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			z += DRAPE_CELL
		x += DRAPE_CELL


## A point on the terrain `lift` m up.
func _dv(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y)


## Oriented rectangle centred at `c` with half-widths `hu` along `u` and `hv` along `v`.
func _oriented_box(c: Vector2, u: Vector2, v: Vector2, hu: float, hv: float) -> PackedVector2Array:
	return PackedVector2Array([
		c - u * hu - v * hv,
		c + u * hu - v * hv,
		c + u * hu + v * hv,
		c - u * hu + v * hv,
	])


## Pale louvre strips round `poly`: one `high` m tall every `step` m from y0 to y1, just proud of the wall.
func _louvres(poly: PackedVector2Array, y0: float, y1: float, step: float, high: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		for k in int((y1 - y0) / step):
			_wall(a + o * 0.08, b + o * 0.08, y0 + step * k, y0 + step * k + high, o, col)
	_mode = keep


const PLANT_STEEL := Color("#b3b8ba")
const PLANT_PALE := Color("#d2d4d2")
const PLANT_DARK := Color("#3c4145")
const PLANT_LOUVRE := Color("#70767a")

## What stands on an office tower's roof (3D Tiles of every tower round Rondo Daszyńskiego and Rondo
## ONZ, 2026-12-24): chillers with their round fans, ducts, louvred plant houses, crates of small
## units, all in greys. From the game's camera the roof is the side of a tower one sees most, and a
## bare lid reads as a toy block. `poly` the roof, `y` its height at a point (Callable: a cut roof
## slopes), `seed` fixes the layout, `edge` the bare walk kept along the rim (m),
## `every` 2 or more fills only one cell in that many (a very wide roof). Boxes only: no new
## material, no light, about 30 triangles for every 37 m2 of roof.
func _roof_plant(poly: PackedVector2Array, y: Callable, seed: int, edge := 2.5, every := 1) -> void:
	const CELL := Vector2(7.2, 5.2)
	var inner := Geometry2D.offset_polygon(poly, -edge)
	if inner.is_empty():
		return
	var ring: PackedVector2Array = inner[0]
	var e := Vector2.RIGHT
	var longest := 0.0
	for i in poly.size():
		var d := poly[(i + 1) % poly.size()] - poly[i]
		if d.length() > longest:
			longest = d.length()
			e = d.normalized()
	var n := Vector2(-e.y, e.x)
	var c := _centre(poly)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in ring:
		var p := Vector2((q - c).dot(e), (q - c).dot(n))
		lo = lo.min(p)
		hi = hi.max(p)
	var fits := func(u: float, v: float, hu: float, hv: float) -> bool:
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			if not Geometry2D.is_point_in_polygon(c + e * (u + s.x * hu) + n * (v + s.y * hv), ring):
				return false
		return true
	var box := func(u: float, v: float, hu: float, hv: float, y0: float, high: float, col: Color, top: Color) -> void:
		if not fits.call(u, v, hu, hv):
			return
		var foot: float = y.call(c + e * u + n * v)
		_prism(_oriented_box(c + e * u + n * v, e, n, hu, hv), foot + y0 - (0.8 if y0 == 0.0 else 0.0), foot + y0 + high, col, top, M_STONE, M_STONE)
	var rows := maxi(1, int((hi.y - lo.y) / CELL.y))
	var cols := maxi(1, int((hi.x - lo.x) / CELL.x))
	var size := Vector2((hi.x - lo.x) / cols, (hi.y - lo.y) / rows)
	for r in rows:
		for k in cols:
			var u := lo.x + size.x * (k + 0.5)
			var v := lo.y + size.y * (r + 0.5)
			if every > 1 and absi(hash(Vector3i(r, k, seed + 5))) % every != 0:
				continue
			match absi(hash(Vector3i(k, r, seed))) % 8:
				0, 1:  # a chiller, two dark fans on top
					box.call(u, v, 2.9, 1.4, 0.0, 2.0, PLANT_STEEL, PLANT_PALE)
					if not fits.call(u, v, 2.9, 1.4):
						continue
					for s: float in [-1.4, 1.4]:
						box.call(u + s, v, 0.95, 0.95, 2.0, 0.25, PLANT_DARK, PLANT_DARK)
				2:  # a plant house behind louvres
					box.call(u, v, 2.6, 2.0, 0.0, 2.9, PLANT_LOUVRE, PLANT_STEEL)
				3, 4, 5:  # a duct along the row and one off it
					box.call(u, v - 1.1, 3.6, 0.5, 0.0, 1.0, PLANT_PALE, PLANT_PALE)
					box.call(u + 1.6, v + 0.7, 0.5, 1.3, 0.0, 0.8, PLANT_STEEL, PLANT_PALE)
				6:  # a row of small units
					for s: float in [-2.2, 0.0, 2.2]:
						box.call(u + s, v, 0.75, 1.0, 0.0, 1.1, PLANT_PALE, PLANT_DARK)
				_:
					pass


## Hand-placed roof furniture, for a roof the player sees so often that it follows its own aerial
## (the first route's stores and bank, 3D Tiles 2026-12-24) instead of `_roof_plant`'s pattern. The frame:
## `o` a corner, `along` and `across` plan units; `y` the deck's height at a point (Callable). Rows are
## [kind, u, v, half length along, half width across, height]:
##   "box" a grey housing; "pale" a white one; "well" a white frame round a dark well;
##   "fans" a long unit with a row of dark fans on it; "sky" a glazed roof light;
##   "patch" a darker field of felt, "seam" a pale welt (both flat; the height is how far they stand off).
## A row that does not fit inside `poly` is left out. Greys only, no new material.
func _roof_rows(poly: PackedVector2Array, o: Vector2, along: Vector2, across: Vector2, y: Callable,
		rows: Array, upper := PackedVector2Array(), lift := 0.0) -> void:
	for r: Array in rows:
		var c := o + along * float(r[1]) + across * float(r[2])
		var hu := float(r[3])
		var hv := float(r[4])
		var high := float(r[5])
		var ring := _oriented_box(c, along, across, hu, hv)
		if not _roof_fits(ring, poly):
			continue
		if Geometry2D.is_polygon_clockwise(ring):
			ring.reverse()
		var foot: float = y.call(c)
		if upper.size() >= 3 and _roof_fits(ring, upper):
			foot += lift
		match str(r[0]):
			"box":
				_prism(ring, foot, foot + high, PLANT_STEEL, PLANT_LOUVRE, M_STONE, M_STONE)
			"pale":
				_prism(ring, foot, foot + high, PLANT_PALE, PLANT_PALE.lightened(0.3), M_STONE, M_STONE)
			"well":
				_prism(ring, foot, foot + high, PLANT_PALE, PLANT_PALE.lightened(0.3), M_STONE, M_STONE)
				_roof_flat(_oriented_box(c, along, across, hu - 0.5, hv - 0.5), foot + high + 0.06, PLANT_DARK)
			"fans":
				_prism(ring, foot, foot + high, PLANT_STEEL, PLANT_PALE, M_STONE, M_STONE)
				var n := maxi(1, int(maxf(hu, hv) / minf(hu, hv)))
				var run := along * (hu - minf(hu, hv)) if hu >= hv else across * (hv - minf(hu, hv))
				for k in n:
					var at := c + run * (2.0 * k / maxf(n - 1, 1.0) - 1.0) if n > 1 else c
					_roof_flat(_circle(at, minf(hu, hv) * 0.72, 6), foot + high + 0.06, PLANT_DARK)
			"sky":
				_prism(ring, foot, foot + high, PLANT_PALE, Color("#cfd8dc"), M_STONE, M_GLASS_ROOF)
			"patch":
				_roof_flat(ring, foot + high, PLANT_DARK.lightened(0.08))
			"seam":
				_roof_flat(ring, foot + high, PLANT_LOUVRE)


## Every corner of a fitting needs a supporting roof.
func _roof_fits(ring: PackedVector2Array, roof: PackedVector2Array) -> bool:
	for q in ring:
		if not Geometry2D.is_point_in_polygon(q, roof):
			return false
	return true


## A flat patch lying on a roof, out of the roof grid (nothing lands on paint).
func _roof_flat(ring: PackedVector2Array, y: float, col: Color) -> void:
	var keep := _mode
	var keep_roof := _no_roof
	_mode = M_STONE
	_no_roof = true
	_cap(kit_ccw(ring), y, col)
	_no_roof = keep_roof
	_mode = keep


## A hanging volume: `poly`'s walls and top, and its underside, which the street sees.
func _hang(poly: PackedVector2Array, y0: float, y1: float, wall: Color, top: Color, under: Color) -> void:
	_prism(poly, y0, y1, wall, top, M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(poly, y0, under)


## A flat roof from above: `poly` in a pale rim, the deck 40 cm inside it and 5 cm over it.
func _rimmed(poly: PackedVector2Array, y: float, rim: Color, deck: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	_cap(poly, y, rim)
	var inner := _largest(Geometry2D.offset_polygon(poly, -0.4, Geometry2D.JOIN_MITER))
	if inner.size() >= 3:
		_prism(inner, y, y + 0.05, deck, deck, M_STONE, M_STONE)
	_mode = keep
