extends "res://scripts/place.gd"
## First scene (docs/design/first-scene.md items 4 and 5, 2026-11-01): the street furniture the
## map data doesn't have, on Marszałkowska's east pavement in the first frame of play (by the
## Eastern Wall's stores, from Junior to the pavilions under the towers): a newspaper kiosk, a
## flower stall, café tables under parasols, an advertising column and concrete planters.
## Built at runtime on both city paths (it isn't in the sector scenes) as one mesh in the actors'
## material (models.gd), with R7's street plates, tram stop, bike dock and bollards, items 4-5's
## tram platform edge lines and Pasaż Wiecha's Y masts, cafés and bollards behind the stores: one draw call in view, no sun shadow below a metre (the planters). The
## kiosk and the stall stop the car; the rest are drive-through like the map's benches.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Solidity := preload("res://scripts/solidity.gd")

## Marszałkowska's frame here: `s` metres north along the street from FRAME_O, `t` metres east
## of it (the east carriageway's middle is t 17, its kerb 21.6, the cycle path 26-28, the stores'
## overhang 32). Fronts face the street (west).
const FRAME_O := Vector2(-937.0, 210.1)
const FRAME_S := Vector2(-0.34917, -0.93706)
const FRAME_T := Vector2(0.93706, -0.34917)
## The reserved kebab pitch on the western pavement north of Świętokrzyska.
const KEBAB_PITCH := Vector2(-1124.5, -272.0)
const KEBAB_PITCH_RADIUS := 6.0
## The passage side of the department stores, shared with the Christmas curtains.
const WIECHA_BACK_GLASS := 60.1
## Half the oblong planter's depth across the passage.
const WIECHA_GARDEN_HALF_DEPTH := 0.365
## [kind, s, t, extra]: extra is a colour for planters, parasols and the column. Each faces the
## street's middle (t 8, the tram tracks). Only where the first frame sees them: the stores'
## own fronts hide behind their 17 m boxes from the game's camera, so the first frame's furniture
## stands on the west pavement in front of the museum (between the tree row at t -14 and the
## museum's edge at t -21.7), and more on the way to Świętokrzyska: in front of the low pavilions
## north of Junior and on the paving north of the museum (clear of the map's lamps and trees).
const ITEMS := [
	# west, in front of the museum (the first frame)
	["planter", 88.5, -20.4, "#e63946"],
	["cafe", 97.5, -20.2, "#2f6b4f"], ["cafe", 104.5, -20.2, "#f4f1de"], ["cafe", 111.5, -20.2, "#2f6b4f"],
	["planter", 127.0, -20.4, "#ffd23f"],
	["kiosk", 140.0, -19.9, ""],
	["stall", 149.5, -20.0, ""],
	["column", 158.0, -19.9, "#e07a5f"],
	["planter", 168.0, -20.4, "#9b5de5"],
	# east, in front of the pavilions under the towers
	["planter", 182.0, 33.6, "#e63946"],
	["cafe", 188.0, 34.2, "#24324a"], ["cafe", 194.5, 34.2, "#c8282a"], ["cafe", 201.0, 34.2, "#24324a"],
	["planter", 208.0, 33.6, "#ffd23f"],
	["column", 215.0, 33.4, "#e8d36a"],
	["planter", 233.0, 33.6, "#9b5de5"],
	# west, the paving north of the museum
	["planter", 188.0, -19.6, "#f4a261"],
	["kiosk", 196.5, -24.0, ""],
	["stall", 208.5, -24.6, ""],
	["column", 199.0, -30.5, "#9db4d8"],
	["planter", 221.0, -19.6, "#e8a6b8"],
	["cafe", 192.0, -31.0, "#2f6b4f"], ["cafe", 186.0, -27.0, "#e07a5f"],
	# The park strip in front of the museum (first-scene item 4, 2026-11-02): larch benches facing
	# the street between the tree row and the museum, and slim park lamps on the same line. The
	# strip's trees, grass and paths are the map's.
	["bench", 82.0, -17.2, ""], ["bench", 118.0, -17.2, ""], ["bench", 133.5, -17.0, ""],
	["bench", 176.0, -17.2, ""],
	["lamp", 92.0, -16.2, ""], ["lamp", 122.0, -16.2, ""], ["lamp", 163.0, -16.2, ""],
	# The start area as real Warsaw (R7, docs/design/start-area-real.md, 2026-11-01): the street
	# name plates at the crossings (Widok by Wars, Fangora by the museum; Sienkiewicza's are street_plates.gd's),
	# the tram stop on Marszałkowska's island north of the museum (the map has its platform but no
	# shelter), a city bike dock and bollard rows on Plac Centralny's edge.
	["plates", -171.0, 23.4, "MARSZAŁKOWSKA|WIDOK"],
	["plates", 192.0, -16.6, "MARSZAŁKOWSKA|FANGORA"],
	["shelter", 272.0, 13.6, ""], ["shelter", 306.0, 13.6, ""],
	["stop", 254.0, 12.3, ""], ["ticket", 288.0, 14.4, ""],
	["bikes", 66.0, -17.6, ""],
	["bollards", 32.0, -7.2, ""], ["bollards", 47.0, -7.2, ""], ["bollards", 75.5, -7.2, ""],
	# Krajobraz K2 (docs/design/krajobraz-places.md, 2026-11-02): Chmielna meets Pasaż Wiecha
	# behind the Eastern Wall, at the square named after August Agbola Browne ("Ali", jazz
	# musician and Uprising fighter, 1 Aug 2024), with his memorial stone (2019) by its bed; the
	# plates at the corner. Both stand on the new granite, clear of the square's tree.
	["plates", -67.5, 68.2, "PASAŻ WIECHA|CHMIELNA"],
	["plates", -60.4, 73.5, "SKWER BROWNE'A"],
	["stone", -63.2, 74.1, ""],
	# Pasaż Wiecha. Keep the café tables against the walls, outside the middle six metres.
	# The eleven low planted boxes share this surface so building cut-away leaves them solid.
	["garden", -160.0, 64.1, "#d87f88"], ["garden", -155.4, 64.1, "#e8b858"],
	["garden", -146.0, 64.1, "#e6d9ca"], ["garden", -139.4, 64.1, "#d87f88"],
	["garden", -130.4, 64.1, "#e8b858"], ["garden", -24.0, 64.1, "#e6d9ca"],
	["garden", -21.0, 64.1, "#d87f88"], ["garden", -14.0, 64.1, "#e8b858"],
	["garden", -9.5, 64.1, "#e6d9ca"], ["garden", -5.5, 64.1, "#d87f88"],
	["garden", 5.0, 64.1, "#e8b858"],
	["planter", 80.5, 74.1, "#e8a6b8"],
	["cafe", 84.0, 74.0, "#f4f2ec"], ["cafe", 90.0, 74.0, "#f4f2ec"], ["cafe", 96.0, 74.0, "#f4f2ec"],
	["planter", 101.0, 74.1, "#ffd23f"],
	["cafe", -16.5, 73.9, "#f4f2ec"], ["cafe", -10.5, 73.9, "#f4f2ec"], ["cafe", -4.5, 73.9, "#f4f2ec"],
	["cafe", -57.0, 89.5, "#f4f2ec"], ["cafe", -51.0, 89.5, "#f4f2ec"], ["cafe", -45.5, 89.5, "#f4f2ec"],
	["planter", -48.0, 85.0, "#9b5de5"],
	["cafe", -136.0, 73.2, "#f4f2ec"], ["cafe", -143.0, 64.1, "#f4f2ec"], ["cafe", -149.0, 64.1, "#f4f2ec"],
	["bollards_x", -167.0, 67.5, ""], ["bollards_x", 113.0, 67.5, ""],
]
## Pasaż Wiecha in the frame above, [s0, s1, t0, t1]: from Aleje Jerozolimskie to the north end
## behind Junior, between the stores' backs and the pavilions. The photos' white Y masts stand on
## it: a single pole splitting into two arms with long lamp blades, about every 25 m (map_builder.gd
## skips the map's own lamps in it).
const PASAZ := [-172.0, 116.0, 63.0, 74.0]
## The masts, [s, t] in the frame: eight at the map's lamps on the pasaż's axis (OSM, as centrum.json
## had them on 2026-11-15) and three in the 74 m gap the map leaves under the slab (-15, 10, 100).
## Written out, not read from the map's `lamps`: the lamps are a sector-only list, which neither
## streamed city keeps once its sectors are built (the phone's city has no sector files at all), so
## eight of the eleven masts were missing on both paths the game plays (found 2026-11-15).
const PASAZ_MASTS := [[-139.53, 66.57], [-115.47, 67.32], [-106.25, 72.35], [-79.97, 68.27],
		[-52.51, 72.75], [-40.61, 67.47], [-15.0, 68.0], [10.0, 68.0], [33.22, 68.94], [76.5, 69.06],
		[100.0, 67.5]]
## First scene item 6 (2026-11-02): Marszałkowska's two pavements from Widok to the tram stop north
## of the museum, [s0, s1, t0, t1] in the frame above: the west one between the museum's edge and the
## tree row, the east one from the kerb to the stores' arcades. Walkers there are denser while the
## view is on the start (pedestrians.gd set_busy).
const BUSY_BANDS := [[-200.0, 330.0, -30.0, -13.0], [-200.0, 330.0, 22.0, 37.0]]
## The round concrete tubs along the east kerb, the street's signature in every photo of 2024-26
## (31 Dec 2026), as `s` in the frame: by Junior and by the towers' pavilions. Left out:
## the crossings, the kebab ring at s 151 with room to drive up to it, the lamps and the stop.
const TUBS := [74.6, 79.2, 83.8, 88.4, 97.2, 101.8, 106.4, 111.0, 115.6, 120.2, 129.8,
		196.0, 200.6, 228.4, 233.0]
const TUB_SIZE := Vector2(1.7, 1.45)
const TUB_FLOWERS := ["#d8475a", "#f2c94c", "#e9e4f0"]
## The kinds that stand on a tram island (centrum.json `platforms`): on its top
## (map_builder.platform_top; 0.3 m since the tram-stops pass, 2026-11-07).
const ON_PLATFORM := ["shelter", "stop", "ticket"]
## The middle of the street (the tram tracks), which every item faces.
const STREET_T := 8.0
## First-scene item 5's platform edges (the light band and the tactile strip) are drawn by
## map_builder.gd on every tram island since the tram-stops pass (2026-11-07, `te`).
## The kiosk's and the stall's footprints for the car (half sizes).
const SOLID := {"kiosk": Vector2(1.45, 1.1), "stall": Vector2(1.2, 0.9), "shelter": Vector2(2.15, 0.98),
		"stone": Vector2(0.6, 0.4)}



## The Sawa shop pavement uses the street datum so its exclusion and kerb meet the map.
static func sawa_pavement() -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in [Vector2(-42.1, 20.95), Vector2(-36.0, 22.68), Vector2(80.45, 22.75),
			Vector2(80.45, 38.6), Vector2(-42.1, 38.6)]:
		ring.append(FRAME_O - FRAME_S * p.x + FRAME_T * p.y)
	return ring


## Granite from the arcade to the street. Follow the curved kerb at the north corner
## and leave a joint at the straight kerb south of it.
static func sawa_granite() -> PackedVector2Array:
	var near := FRAME_O + FRAME_S * 42.1
	var far := FRAME_O - FRAME_S * 80.3
	return PackedVector2Array([near + FRAME_T * 22.0, Vector2(-930.50, 163.865),
			Vector2(-929.93, 164.715), Vector2(-929.39, 165.575),
			Vector2(-928.90, 166.455), Vector2(-928.45, 167.355),
			Vector2(-928.08, 168.275), far + FRAME_T * 22.75,
			far + FRAME_T * 36.5, near + FRAME_T * 36.7])


## Low planting in the two strips of the tram median on the approach to Sawa.
static func sawa_median() -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in [Vector2(102.1, 2.15), Vector2(57.1, 2.15),
			Vector2(57.1, 13.55), Vector2(102.1, 13.55)]:
		ring.append(FRAME_O + FRAME_S * p.x + FRAME_T * p.y)
	return ring


## Builds the mesh and the colliders; `map` gives the ground (map_builder.ground_height).
func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "FirstSceneSolids"
	body.set_meta(&"solid", &"prop")
	var shelter := StaticBody3D.new()
	shelter.name = "FirstSceneShelters"
	shelter.set_meta(&"solid", &"shelter")
	for item: Array in ITEMS:
		var p := FRAME_O + FRAME_S * float(item[1]) + FRAME_T * float(item[2])
		# +z of a prop points away from the street, so its -z front faces it.
		var face := FRAME_T * signf(float(item[2]) - STREET_T)
		var yaw := atan2(face.x, face.y)
		var kind: String = item[0]
		var y: float = map.ground_height(p.x, p.y)
		if kind in ON_PLATFORM:
			var top: float = map.platform_top(p.x, p.y)
			if not is_nan(top):
				y = maxf(y, top)
		var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, y, p.y))
		match kind:
			"kiosk":
				Props.add_kiosk(st, xf)
			"stall":
				Props.add_flower_stall(st, xf)
			"cafe":
				Props.add_cafe_set(st, xf, Color(item[3]))
			"planter":
				Props.add_planter(st, xf, Color(item[3]))
			"garden":
				Props.add_planter(st, xf, Color("#516e38"), true)
				var flower := Color(item[3])
				for u: float in [-0.46, 0.05, 0.47]:
					var top := 0.73 + 0.03 * absf(u)
					Props.obox(st, xf * Vector3(u, top, 0.06 * signf(u)), xf.basis,
							Vector3(0.17, 0.16, 0.18), flower)
			"column":
				Props.add_ad_column(st, xf, Color(item[3]))
			"plates":
				var names: PackedStringArray = String(item[3]).split("|")
				Props.add_street_plates(st, xf, names[0], names[1] if names.size() > 1 else "",
						bool(ctx.get("low", false)))
			"shelter":
				Props.add_tram_shelter(st, xf)
			"stop":
				Props.add_stop_post(st, xf)
			"ticket":
				Props.add_ticket_machine(st, xf)
			"bikes":
				# The row runs along the street: the dock turned a quarter.
				Props.add_bike_dock(st, Transform3D(xf.basis * Basis(Vector3.UP, PI * 0.5), xf.origin))
			"bollards":
				Props.add_bollards(st, xf, 5)
			"bollards_x":
				# Across the pasaż: the row turned a quarter.
				Props.add_bollards(st, Transform3D(xf.basis * Basis(Vector3.UP, PI * 0.5), xf.origin), 5)
			"stone":
				Props.add_memorial_stone(st, xf)
			"bench":
				Props.add_long_bench(st, xf, 2.4)
			"lamp":
				Props.add_park_lamp(st, xf)
		if SOLID.has(kind):
			var half: Vector2 = SOLID[kind]
			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(half.x * 2.0, 2.4, half.y * 2.0)
			shape.shape = box
			shape.transform = Transform3D(xf.basis, xf.origin + Vector3.UP * 1.2)
			if kind == "shelter":
				shelter.add_child(shape)
			else:
				body.add_child(shape)
		count += 1
	_pasaz_masts(st)
	_kerb_tubs(st)
	pour(st, true, "FirstSceneProps")
	part(body)
	part(shelter)


## Whether a point (plan x, z) lies on Pasaż Wiecha (PASAZ). map_builder.gd asks it for each lamp.
static func on_pasaz(p: Vector2) -> bool:
	var d := p - FRAME_O
	var s := d.dot(FRAME_S)
	var t := d.dot(FRAME_T)
	return s > PASAZ[0] and s < PASAZ[1] and t > PASAZ[2] and t < PASAZ[3]


## Pasaż Wiecha's Y masts (PASAZ_MASTS); the arms span the pasaż (they face the street like the rest).
func _pasaz_masts(st: SurfaceTool) -> void:
	var at: Array[Vector2] = []
	for m: Array in PASAZ_MASTS:
		at.append(FRAME_O + FRAME_S * float(m[0]) + FRAME_T * float(m[1]))
	var yaw := atan2(FRAME_T.x, FRAME_T.y)
	for p in at:
		Props.add_y_mast(st, Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y), p.y)))
		count += 1


## The world position of a tub at distance `s` along the street.
static func tub_at(s: float) -> Vector2:
	# The widened asphalt by Junior and the bus bay have different kerb lines.
	# The bus bay also has a yellow stripe on the pavement side of its kerb.
	var t := 23.6
	if s < 150.0:
		t = 24.5
	elif s > 220.0:
		t = 25.3
	return FRAME_O + FRAME_S * s + FRAME_T * t


## How far over the paving a tub stands: five are on the slab of Junior's bus stop (a `platform` line of the map).
static func tub_lift(s: float) -> float:
	return float(Solidity.type_row(&"platform")["height"]) if s > 100.0 and s < 121.0 else 0.0


## The tubs of TUBS: a bowl, a bush over its rim (each turned and sized a little differently) and
## its flowers. Drive-through like the other planters. ~75 triangles each.
func _kerb_tubs(st: SurfaceTool) -> void:
	var yaw := atan2(FRAME_S.x, FRAME_S.y) - PI * 0.5
	for i in TUBS.size():
		var p := tub_at(TUBS[i])
		var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y) + tub_lift(TUBS[i]), p.y))
		Props.add_planter_bowl(st, xf, TUB_SIZE, Color("#a9a398"))
		var turned := xf.rotated_local(Vector3.UP, i * 1.9)
		var high := 0.98 + 0.12 * (i % 3)
		var top := turned * Vector3(0.0, high, 0.0)
		for k in 6:
			var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 6.0)
			var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + 1) / 6.0)
			var ra := 0.74 if k % 2 == 0 else 0.60
			var rb := 0.60 if k % 2 == 0 else 0.74
			var la := turned * (a * ra + Vector3.UP * 0.60)
			var lb := turned * (b * rb + Vector3.UP * 0.60)
			var ha := turned * (a * ra * 0.72 + Vector3.UP * (high - 0.10))
			var hb := turned * (b * rb * 0.72 + Vector3.UP * (high - 0.10))
			var green := Color("#4f7038").lightened(0.07 * (k % 3))
			var n := (ha - la).cross(lb - la).normalized()
			if n.dot(turned.basis * (a + b)) < 0.0:
				n = -n
			Props.tri(st, la, ha, hb, n, green)
			Props.tri(st, la, hb, lb, n, green)
			Props.tri(st, ha, top, hb, Vector3.UP, green.lightened(0.10))
		Props.add_planter_blooms(st, xf.translated(Vector3.UP * (high - 0.68)), TUB_SIZE, Color(TUB_FLOWERS[i % 3]))
		count += 1
